-- Identidad (Spec 011 R3): token aleatorio, filtro y clave de unicidad del nombre, y dirección del
-- servidor. Puro salvo `system_bytes`, que lee del sistema operativo.
--
-- Aleatoriedad del token (sin math.random, a propósito): los tokens no salen de un generador con
-- semilla del juego, porque la semilla de una partida es conocida y repetible. Se piden bytes al
-- sistema operativo: /dev/urandom en Linux y macOS, RtlGenRandom (SystemFunction036 de advapi32,
-- por FFI de LuaJIT) en Windows. Si ninguna existe, se mezclan relojes, direcciones de memoria y
-- un contador y se pasan por SHA-256: peor, pero no repite entre ejecuciones. Un token no es una
-- contraseña fuerte contra un atacante dedicado; basta para amigos en una red privada (R3).
local Net = require("src.data.net")
local Settings = require("src.settings")

local M = {}

-- Bytes ---------------------------------------------------------------------------------------

local counter = 0

local function from_urandom(n)
    local f = io.open("/dev/urandom", "rb")
    if not f then return nil end
    local s = f:read(n)
    f:close()
    return s and #s == n and s or nil
end

local function from_windows(n)
    local ok, s = pcall(function()
        local ffi = require("ffi")
        if ffi.os ~= "Windows" then return nil end
        ffi.cdef("int __stdcall SystemFunction036(void *buffer, unsigned long length);")
        local adv = ffi.load("advapi32")
        local buf = ffi.new("uint8_t[?]", n)
        if adv.SystemFunction036(buf, n) == 0 then return nil end
        return ffi.string(buf, n)
    end)
    return ok and s or nil
end

local function from_mix(n)
    counter = counter + 1
    local parts = { tostring(os.time()), tostring(os.clock()), tostring({}), tostring({}), tostring(counter) }
    if love and love.timer then parts[#parts + 1] = string.format("%.9f", love.timer.getTime()) end
    parts[#parts + 1] = tostring(os.tmpname and os.tmpname() or "")
    local out = ""
    local seed = table.concat(parts, "|")
    while #out < n do
        seed = love.data.hash("sha256", seed .. "|" .. #out)
        out = out .. seed
    end
    return out:sub(1, n)
end

-- n bytes del sistema operativo (o la mezcla de reserva). Devuelve la cadena y su origen.
function M.system_bytes(n)
    local s = from_urandom(n)
    if s then return s, "urandom" end
    s = from_windows(n)
    if s then return s, "windows" end
    return from_mix(n), "mezcla"
end

local function hex(s)
    return (s:gsub(".", function(c) return string.format("%02x", c:byte()) end))
end
M.hex = hex

-- Token nuevo: token_bytes bytes de `bytes(n)` (por defecto, del sistema) en hexadecimal.
function M.new_token(bytes)
    local s = (bytes or M.system_bytes)(Net.token_bytes)
    assert(type(s) == "string" and #s == Net.token_bytes, "new_token: la fuente no da " .. Net.token_bytes .. " bytes")
    return hex(s)
end

function M.valid_token(token)
    return type(token) == "string" and #token == Net.token_len and token:find("^%x+$") ~= nil
end

-- Nombre -----------------------------------------------------------------------------------------

local ACCENTS = {
    ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
    ["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ü"] = "u", ["Ñ"] = "n",
}

-- Minúsculas y sin tilde (la ñ pasa a n).
local function plain(name)
    local out = name:gsub("[\195][\128-\191]", function(c) return ACCENTS[c] or c end)
    return out:lower()
end

-- Clave de unicidad: "Billy el Rojo", "billy el rojo" y "Bíllý  el Rojo" son el mismo nombre
-- (sin tilde, sin mayúsculas y sin espacios).
function M.name_key(name)
    return (plain(name):gsub("%s", ""))
end

local LEET = { ["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t" }

local function collapse(s)
    -- Un patrón no admite "%1+": se quita un repetido por pasada hasta que no quede ninguno.
    local n
    repeat s, n = s:gsub("(%a)%1", "%1") until n == 0
    return s
end

local function fold(word)
    return collapse((plain(word):gsub("%d", LEET)))
end

local filter_any, filter_word
local function build_filter()
    if filter_any then return end
    filter_any, filter_word = {}, {}
    for _, w in ipairs(Net.name_filter.any) do filter_any[#filter_any + 1] = collapse(w) end
    for _, w in ipairs(Net.name_filter.word) do filter_word[collapse(w)] = true end
end

-- true si el nombre pasa el filtro de palabras.
function M.name_passes_filter(name)
    build_filter()
    local joined = {}
    for word in name:gmatch("%S+") do
        local f = fold(word)
        if filter_word[f] then return false end
        joined[#joined + 1] = f
    end
    local all = table.concat(joined)
    if filter_word[all] then return false end -- "P u t a"
    for _, bad in ipairs(filter_any) do
        if all:find(bad, 1, true) then return false end
    end
    return true
end

-- Comprueba el nombre sin mirar si está ocupado. Devuelve el nombre limpio o nil y el código de
-- error del protocolo: "name_invalid" o "name_filtered".
function M.check_name(raw)
    local name = Settings.clean_name(raw)
    if not name or name ~= raw then return nil, "name_invalid" end
    if not M.name_passes_filter(name) then return nil, "name_filtered" end
    return name
end

-- Dirección del servidor ------------------------------------------------------------------------

-- "host:puerto" (host con letras, números, puntos y guiones). Un texto vacío es válido y quiere
-- decir "ninguna" (sin conexión): devuelve nil sin motivo de error. Devuelve la dirección limpia,
-- o nil y el motivo.
function M.parse_address(text)
    if type(text) ~= "string" then return nil, "sin texto" end
    text = text:match("^%s*(.-)%s*$")
    if text == "" then return nil end
    if #text > Net.address_max_len then return nil, "demasiado larga" end
    local host, port = text:match("^([%w%.%-]+):(%d+)$")
    if not host or host:find("^[%.%-]") or host:find("[%.%-]$") or host:find("%.%.") then
        return nil, "usa host:puerto, por ejemplo 192.168.1.5:24680"
    end
    local n = tonumber(port)
    if #port > 5 or n < 1 or n > 65535 then return nil, "puerto entre 1 y 65535" end
    return host .. ":" .. n
end

return M
