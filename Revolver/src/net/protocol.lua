-- Protocolo de red (Spec 011 R2.2). Puro: sin love ni enet.
-- Un mensaje es texto, una línea "clave=valor" por campo; la primera es siempre t=<tipo>.
-- En el valor se escapan \ (\\), salto de línea (\n) y retorno de carro (\r). Nada se ejecuta ni
-- se carga como código: el texto solo se parte y se comprueba contra la tabla de tipos.
local Net = require("src.data.net")

local M = {}

-- Tipos de mensaje: quién lo envía y sus campos (int con rango, str con longitud y patrón).
M.types = {
    ping = { from = "client", fields = {
        n = { type = "int", min = 0, max = Net.max_int },
    } },
    pong = { from = "server", fields = {
        n = { type = "int", min = 0, max = Net.max_int },
        pv = { type = "int", min = 0, max = 1000 },
    } },
    -- Identidad (R3). El nombre se valida a fondo en el servidor (Identity.check_name).
    register = { from = "client", fields = {
        name = { type = "str", max_len = 48 },
    } },
    login = { from = "client", fields = {
        id = { type = "int", min = 1, max = Net.max_int },
        token = { type = "str", max_len = Net.token_len, pattern = "^%x+$" },
    } },
    rename = { from = "client", fields = {
        name = { type = "str", max_len = 48 },
    } },
    registered = { from = "server", fields = {
        id = { type = "int", min = 1, max = Net.max_int },
        token = { type = "str", max_len = Net.token_len, pattern = "^%x+$" },
        name = { type = "str", max_len = 48 },
    } },
    welcome = { from = "server", fields = {
        id = { type = "int", min = 1, max = Net.max_int },
        name = { type = "str", max_len = 48 },
    } },
    named = { from = "server", fields = {
        name = { type = "str", max_len = 48 },
    } },
    -- Fotos y resultados (R4). La foto va en su línea de texto (src/photos.lua) y el registro en el
    -- formato de src/net/codec.lua; el servidor los lee como datos y los repite (src/net/verify.lua).
    photo_put = { from = "client", max_bytes = Net.max_upload_bytes, fields = {
        photo = { type = "str", max_len = 2000 },
        log = { type = "str", max_len = Net.max_upload_bytes },
    } },
    photo_ok = { from = "server", fields = {
        n = { type = "int", min = 0, max = Net.max_int },
    } },
    photo_get = { from = "client", fields = {} },
    photos = { from = "server", max_bytes = Net.max_upload_bytes, fields = {
        list = { type = "str", max_len = Net.max_upload_bytes },
    } },
    result_put = { from = "client", max_bytes = Net.max_upload_bytes, fields = {
        streak = { type = "int", min = 0, max = 100000 },
        log = { type = "str", max_len = Net.max_upload_bytes },
    } },
    result_ok = { from = "server", fields = {
        best = { type = "int", min = 0, max = Net.max_int },
        wins = { type = "int", min = 0, max = Net.max_int },
        losses = { type = "int", min = 0, max = Net.max_int },
    } },
    -- Tabla semanal y desafío del día (R4.4, R4.5). Las listas son líneas "<racha> <nombre>".
    board_get = { from = "client", fields = {} },
    board = { from = "server", fields = {
        week = { type = "int", min = 0, max = Net.max_int }, -- lunes de la semana, como aaaammdd
        rank = { type = "int", min = 0, max = Net.max_int },  -- tu puesto (0 si no estás)
        mine = { type = "int", min = 0, max = Net.max_int },  -- tu mejor racha de la semana
        total = { type = "int", min = 0, max = Net.max_int },
        list = { type = "str", max_len = 1500 },
    } },
    daily_get = { from = "client", fields = {} },
    daily = { from = "server", fields = {
        date = { type = "int", min = 0, max = Net.max_int }, -- fecha del servidor (UTC), aaaammdd
        state = { type = "int", min = 0, max = 2 },          -- 0 sin jugar, 1 empezado, 2 terminado
        mine = { type = "int", min = 0, max = Net.max_int },
        rank = { type = "int", min = 0, max = Net.max_int },
        total = { type = "int", min = 0, max = Net.max_int },
        list = { type = "str", max_len = 1500 },
    } },
    daily_start = { from = "client", fields = {
        date = { type = "int", min = 0, max = Net.max_int },
    } },
    daily_ok = { from = "server", fields = {
        date = { type = "int", min = 0, max = Net.max_int },
    } },
    daily_put = { from = "client", max_bytes = Net.max_upload_bytes, fields = {
        log = { type = "str", max_len = Net.max_upload_bytes },
    } },
    daily_done = { from = "server", fields = {
        streak = { type = "int", min = 0, max = Net.max_int },
        rank = { type = "int", min = 0, max = Net.max_int },
    } },
    -- Cola del directo (R5.1). El servidor nunca saca a nadie de la cola por su cuenta: tras la
    -- espera ofrece (queue_offer) y el cliente elige seguir (queue_wait) o irse (queue_cancel).
    queue_join = { from = "client", fields = {} },
    queue_cancel = { from = "client", fields = {} },
    queue_wait = { from = "client", fields = {} },
    queued = { from = "server", fields = {
        waiting = { type = "int", min = 0, max = Net.max_int }, -- jugadores en la cola, tú incluido
    } },
    queue_offer = { from = "server", fields = {
        waited = { type = "int", min = 0, max = Net.max_int },  -- segundos esperados
    } },
    queue_left = { from = "server", fields = {} },
    matched = { from = "server", fields = {
        name = { type = "str", max_len = 48 },
        streak = { type = "int", min = 0, max = Net.max_int },  -- mejor racha PvP del rival
    } },
    -- Duelo en directo (R5.2 a R5.4). Tras `matched`, cada cliente envía su construcción (foto con
    -- su registro, o vacío si es la de la racha 0), después su carga y por último sus decisiones.
    -- El servidor responde con `live_start` y con `live_update` (eventos ya filtrados para ese lado
    -- y el estado visible, en el formato de src/net/codec.lua); `live_over` cierra el duelo.
    live_build = { from = "client", max_bytes = Net.max_upload_bytes, fields = {
        photo = { type = "str", max_len = 2000 },
        log = { type = "str", max_len = Net.max_upload_bytes },
    } },
    live_load = { from = "client", fields = {
        bullets = { type = "str", max_len = 200, pattern = "^[%w_,%-]*$" }, -- "plomo,-,fogueo": "-" es vacía
    } },
    live_act = { from = "client", fields = {
        act = { type = "str", max_len = 16, pattern = "^[a-z_]+$" },  -- fire, spin, choose o reload
        n = { type = "int", min = 0, max = 64 },                       -- recámaras (fire) u opción (choose)
        bullets = { type = "str", max_len = 200, pattern = "^[%w_,%-]*$" }, -- carga de reload; vacío = la última
    } },
    -- Abandonar es derrota (R5.5). Si el otro se cae, se le avisa con `live_away` (secs = plazo para
    -- que vuelva; el reloj queda parado) y con `live_back` cuando regresa.
    live_leave = { from = "client", fields = {} },
    live_away = { from = "server", fields = {
        secs = { type = "int", min = 0, max = 100000 },
    } },
    live_back = { from = "server", fields = {} },
    live_ack = { from = "server", fields = {} },
    live_start = { from = "server", max_bytes = Net.live_max_bytes, fields = {
        secs = { type = "int", min = 0, max = 100000 },
        data = { type = "str", max_len = Net.live_max_bytes - 200 },
    } },
    live_update = { from = "server", max_bytes = Net.live_max_bytes, fields = {
        seq = { type = "int", min = 0, max = Net.live_max_seq },
        secs = { type = "int", min = 0, max = 100000 },       -- segundos que quedan en el reloj de quien actúa
        turn = { type = "str", max_len = 8, pattern = "^[a-z]+$" }, -- you, foe, load u over
        data = { type = "str", max_len = Net.live_max_bytes - 200 },
    } },
    live_over = { from = "server", fields = {
        result = { type = "str", max_len = 8, pattern = "^[a-z]+$" },  -- won, lost o void
        reason = { type = "str", max_len = 16, pattern = "^[a-z_]+$" }, -- duel, build...
        wins = { type = "int", min = 0, max = Net.max_int },    -- tus victorias en directo
        losses = { type = "int", min = 0, max = Net.max_int },
    } },
    err = { from = "server", fields = {
        code = { type = "str", max_len = 32, pattern = "^[a-z_]+$" },
    } },
}

local function unescape(s)
    local bad = false
    local out = s:gsub("\\(.?)", function(c)
        if c == "\\" then return "\\" end
        if c == "n" then return "\n" end
        if c == "r" then return "\r" end
        bad = true
        return ""
    end)
    if bad then return nil end
    return out
end

local function escape(s)
    return (s:gsub("[\\\n\r]", { ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r" }))
end

local function check_field(name, spec, v)
    if spec.type == "int" then
        if type(v) ~= "number" or v ~= math.floor(v) then return nil, name .. ": no es entero" end
        if v < spec.min or v > spec.max then return nil, name .. ": fuera de rango" end
        return v
    end
    if type(v) ~= "string" then return nil, name .. ": no es texto" end
    if #v > (spec.max_len or Net.max_string) then return nil, name .. ": demasiado largo" end
    if v:find("[%z\1-\8\11\12\14-\31\127]") then return nil, name .. ": caracteres no permitidos" end
    if spec.pattern and not v:find(spec.pattern) then return nil, name .. ": formato no válido" end
    return v
end

-- Decodifica un mensaje. `from` = "client" o "server": quién se supone que lo ha enviado.
-- Devuelve la tabla (con t y los campos) o nil y el motivo.
function M.decode(text, from)
    if type(text) ~= "string" then return nil, "no es texto" end
    if #text == 0 then return nil, "vacío" end
    if #text > Net.max_upload_bytes then return nil, "demasiado grande" end
    if text:find("[%z\1-\8\11-\31\127]") then return nil, "caracteres no permitidos" end
    if text:sub(-1) == "\n" then text = text:sub(1, -2) end

    local raw, order = {}, 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        local key, value = line:match("^([a-z][a-z0-9_]*)=(.*)$")
        if not key then return nil, "línea mal formada" end
        if raw[key] ~= nil then return nil, "clave repetida: " .. key end
        raw[key] = value
        order = order + 1
        if order == 1 and key ~= "t" then return nil, "falta t como primera línea" end
    end

    local def = M.types[raw.t]
    if not def then return nil, "tipo desconocido" end
    if from and def.from ~= from then return nil, "tipo no permitido en este sentido" end
    if #text > (def.max_bytes or Net.max_message_bytes) then return nil, "demasiado grande" end

    local msg = { t = raw.t }
    for key, value in pairs(raw) do
        if key ~= "t" then
            local spec = def.fields[key]
            if not spec then return nil, "campo desconocido: " .. key end
            local v
            if spec.type == "int" then
                if #value > 10 or not value:find("^%d+$") then return nil, key .. ": no es entero" end
                v = tonumber(value)
            else
                v = unescape(value)
                if not v then return nil, key .. ": escape no válido" end
            end
            local checked, err = check_field(key, spec, v)
            if checked == nil then return nil, err end
            msg[key] = checked
        end
    end
    for key in pairs(def.fields) do
        if msg[key] == nil then return nil, "falta el campo " .. key end
    end
    return msg
end

-- Codifica un mensaje comprobando lo mismo que al decodificar. Devuelve texto o nil y el motivo.
function M.encode(msg)
    if type(msg) ~= "table" then return nil, "no es una tabla" end
    local def = M.types[msg.t]
    if not def then return nil, "tipo desconocido" end
    local keys = {}
    for key in pairs(def.fields) do keys[#keys + 1] = key end
    table.sort(keys)
    for key in pairs(msg) do
        if key ~= "t" and not def.fields[key] then return nil, "campo desconocido: " .. tostring(key) end
    end
    local lines = { "t=" .. msg.t }
    for _, key in ipairs(keys) do
        local spec = def.fields[key]
        if msg[key] == nil then return nil, "falta el campo " .. key end
        local v, err = check_field(key, spec, msg[key])
        if v == nil then return nil, err end
        lines[#lines + 1] = key .. "=" .. (spec.type == "int" and string.format("%d", v) or escape(v))
    end
    local text = table.concat(lines, "\n")
    if #text > (def.max_bytes or Net.max_message_bytes) then return nil, "demasiado grande" end
    return text
end

return M
