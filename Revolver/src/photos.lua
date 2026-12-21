-- Fotos de pistoleros (Spec 007 R4.1, R4.2, R4.9). Todo el acceso a fotos pasa por estas dos
-- funciones, para que el servidor del hito 6 pueda sustituir este módulo sin tocar las pantallas:
--
--   Photos.list(filtro)  -> lista de fotos (copias)
--   Photos.save(foto)    -> true, o false y el motivo
--
-- Foto: { version, rules_version, name, character, weapon, streak, look = { capa = id_aspecto }, bandolier = { max,
-- bullets }, load = { 6 o más recámaras, false = vacía }, town } (es la forma de run:to_data()).
-- town = true marca a los pistoleros del pueblo (src/data/townsfolk.lua), que no se guardan.
--
-- Filtro (todos los campos opcionales): character, weapon, min_streak, max_streak, town (true: solo
-- del pueblo; false: solo las guardadas), sort = "streak" (racha descendente; a igualdad, la más
-- nueva primero) y limit. Sin filtro: las guardadas, de la más antigua a la más nueva, y luego las
-- del pueblo.
--
-- Fuera de src/rules/ porque usa love.filesystem. Formato propio de texto, una foto por línea con
-- campos separados por tabulador; una línea no válida se ignora sin error.
local Settings = require("src.settings")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Bullets = require("src.data.bullets")
local Cosmetics = require("src.data.cosmetics")
local Townsfolk = require("src.data.townsfolk")
local Balance = require("src.data.run")
local Versions = require("src.data.versions")

local M = {}

M.DEFAULT_FILE = "photos.txt"
-- Versión de formato que se escribe (src/data/versions.lua). En local también se leen las fotos v2
-- (sin rules_version, que queda en nil) y las de otra versión de reglas (D-113): el rechazo por
-- versión es del servidor (Replay.check_versions). Las v1, sin versión, se descartan (D-095).
M.VERSION = Versions.photo
M.READS = { [2] = true, [Versions.photo] = true }
local file = M.DEFAULT_FILE

-- Cambia el archivo (las pruebas usan uno temporal). Sin argumento vuelve al de siempre.
function M.set_file(name)
    file = name or M.DEFAULT_FILE
end

function M.get_file()
    return file
end

local function is_count(n)
    return type(n) == "number" and n >= 0 and n == math.floor(n) and n < 1e9
end

local function bullet_ok(id)
    return type(id) == "string" and type(Bullets[id]) == "table"
end

-- Devuelve una copia limpia de la foto o nil y el motivo.
local function check(p)
    if type(p) ~= "table" then return nil, "no es una foto" end
    if not M.READS[p.version] then return nil, "versión de foto no compatible" end
    if p.rules_version ~= nil and not is_count(p.rules_version) then return nil, "versión de reglas no válida" end
    if not Settings.valid_name(p.name) then return nil, "nombre no válido" end
    local c = type(p.character) == "string" and Characters[p.character]
    if type(c) ~= "table" or not c.bullets then return nil, "personaje desconocido" end
    local w = type(p.weapon) == "string" and Weapons[p.weapon]
    if type(w) ~= "table" or not w.capacity then return nil, "arma desconocida" end
    if not is_count(p.streak) then return nil, "racha no válida" end

    local look = {}
    for layer, id in pairs(type(p.look) == "table" and p.look or {}) do
        local cos = type(id) == "string" and Cosmetics.by_id[id]
        if not cos or cos.layer ~= layer then return nil, "aspecto no válido" end
        look[layer] = id
    end

    local b = p.bandolier
    if type(b) ~= "table" or type(b.bullets) ~= "table" or not is_count(b.max) or b.max < 1
        or b.max > Balance.bandolier_max + (w.bandolier_max_mod or 0) or #b.bullets > b.max then
        return nil, "cartuchera no válida"
    end
    local left, bullets = {}, {}
    for i, id in ipairs(b.bullets) do
        if not bullet_ok(id) then return nil, "bala desconocida" end
        bullets[i] = id
        left[id] = (left[id] or 0) + 1
    end

    if type(p.load) ~= "table" then return nil, "carga no válida" end
    -- Spec 013 R8.3: una carga con balas más allá de las recámaras del arma (fotos de la Trilladora
    -- de 9) no cabe: se descarta, no se recorta.
    for i, id in pairs(p.load) do
        if id and (type(i) ~= "number" or i > w.capacity) then return nil, "la carga no cabe en el arma" end
    end
    local load = {}
    for i = 1, w.capacity do
        local id = p.load[i]
        if id then
            if not bullet_ok(id) or (left[id] or 0) < 1 then return nil, "carga no válida" end
            left[id] = left[id] - 1
            load[i] = id
        else
            load[i] = false
        end
    end
    -- Mejoras del Armero (Spec 015 R13): bala -> suma. Sin el campo, sin mejora.
    local upgrades = {}
    if p.upgrades ~= nil and type(p.upgrades) ~= "table" then return nil, "mejora no válida" end
    for id, n in pairs(p.upgrades or {}) do
        if type(id) ~= "string" or not Balance.events.armero.upgrades[id] or type(n) ~= "number"
            or n % 1 ~= 0 or n < 1 or n > 99 then
            return nil, "mejora no válida"
        end
        upgrades[id] = n
    end
    return { version = M.VERSION, rules_version = p.rules_version, name = p.name, character = p.character, weapon = p.weapon, streak = p.streak, look = look,
        bandolier = { max = b.max, bullets = bullets }, load = load, upgrades = upgrades, town = p.town == true }
end

local function sorted_layers(look)
    local layers = {}
    for layer in pairs(look) do layers[#layers + 1] = layer end
    table.sort(layers)
    return layers
end

local function encode(p)
    local look = {}
    for _, layer in ipairs(sorted_layers(p.look)) do look[#look + 1] = layer .. "=" .. p.look[layer] end
    local load = {}
    for i, id in ipairs(p.load) do load[i] = id or "-" end
    local ups = {}
    for id, n in pairs(p.upgrades or {}) do ups[#ups + 1] = id .. "=" .. string.format("%d", n) end
    table.sort(ups)
    return table.concat({ tostring(p.version), p.name, p.character, p.weapon, string.format("%d", p.streak),
        #look > 0 and table.concat(look, ",") or "-", string.format("%d", p.bandolier.max),
        #p.bandolier.bullets > 0 and table.concat(p.bandolier.bullets, ",") or "-",
        table.concat(load, ","),
        p.rules_version and string.format("%d", p.rules_version) or "-",
        #ups > 0 and table.concat(ups, ",") or "-" }, "\t")
end

local function split(s, sep)
    local out = {}
    for part in (s .. sep):gmatch("([^" .. sep .. "]*)" .. sep) do out[#out + 1] = part end
    return out
end

local function decode(line)
    local f = split(line, "\t")
    -- Las líneas sin versión son fotos antiguas: se descartan deliberadamente (D-095).
    -- v2: 9 campos. v3: 10 (el décimo, la versión de reglas; "-" si no se sabe) u 11 (el undécimo, las
    -- mejoras del Armero, "bala=suma,..." o "-"; Spec 015 R13). Sin él, sin mejora.
    local version = tonumber(f[1])
    local rules
    local upgrades = {}
    if version == 2 and #f == 9 then
        rules = nil
    elseif version == M.VERSION and (#f == 10 or #f == 11) then
        if f[11] and f[11] ~= "-" then
            for _, pair in ipairs(split(f[11], ",")) do
                local id, n = pair:match("^([%a_][%w_]*)=(%d+)$")
                if not id or #n > 2 or upgrades[id] then return nil end
                upgrades[id] = tonumber(n)
            end
        end
        if f[10] ~= "-" then
            if not f[10]:match("^%d+$") or #f[10] > 9 then return nil end
            rules = tonumber(f[10])
        end
    else
        return nil
    end
    local look = {}
    if f[6] ~= "-" then
        for _, pair in ipairs(split(f[6], ",")) do
            local layer, id = pair:match("^([%a_][%w_]*)=([%a_][%w_]*)$")
            if not layer then return nil end
            look[layer] = id
        end
    end
    local bullets = {}
    if f[8] ~= "-" then bullets = split(f[8], ",") end
    local load = {}
    for i, id in ipairs(split(f[9], ",")) do load[i] = id ~= "-" and id or false end
    local streak, max = f[5]:match("^%d+$") and #f[5] <= 9 and tonumber(f[5]), f[7]:match("^%d+$") and #f[7] <= 2 and tonumber(f[7])
    return check({ version = version, rules_version = rules, name = f[2], character = f[3], weapon = f[4], streak = streak, look = look,
        bandolier = { max = max, bullets = bullets }, load = load, upgrades = upgrades })
end

-- Fotos guardadas, de la más antigua a la más nueva.
local function read_saved()
    local out = {}
    if not love.filesystem.getInfo(file, "file") then return out end
    local ok, text = pcall(love.filesystem.read, file)
    if not ok or type(text) ~= "string" then return out end
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r$", "")
        if line ~= "" then
            local p = decode(line)
            if p then out[#out + 1] = p end
        end
    end
    return out
end

local function write_saved(list)
    local lines = {}
    for i, p in ipairs(list) do lines[i] = encode(p) end
    local ok, err = love.filesystem.write(file, table.concat(lines, "\n") .. (#lines > 0 and "\n" or ""))
    if not ok then return false, tostring(err) end
    return true
end

-- Guarda una foto del jugador y descarta las más antiguas si se pasa del límite.
-- Las fotos del pueblo (town = true) no se guardan.
function M.save(photo)
    if type(photo) == "table" and photo.town == true then return false, "las del pueblo no se guardan" end
    local p, why = check(photo)
    if not p then return false, why end
    local list = read_saved()
    list[#list + 1] = p
    while #list > Balance.photo_limit do table.remove(list, 1) end
    return write_saved(list)
end

local function matches(p, f)
    if f.character and p.character ~= f.character then return false end
    if f.weapon and p.weapon ~= f.weapon then return false end
    if f.min_streak and p.streak < f.min_streak then return false end
    if f.max_streak and p.streak > f.max_streak then return false end
    if f.town ~= nil and p.town ~= f.town then return false end
    return true
end

-- Piezas que usa también el servidor (src/net/): comprobar una foto, pasarla a su línea de texto y
-- leerla de vuelta. No tocan archivos.
M.check, M.encode = check, encode
function M.decode(line)
    if type(line) ~= "string" or line:find("[\r\n]") then return nil end
    return decode(line)
end

-- Los pistoleros del pueblo (town = true), ya comprobados.
function M.townsfolk()
    local out = {}
    for _, p in ipairs(Townsfolk) do
        local copy = check(p)
        if copy then out[#out + 1] = copy end
    end
    return out
end

-- Aplica el filtro de M.list (character, weapon, min_streak, max_streak, town, sort, limit) a una
-- lista de fotos ya comprobadas. Devuelve la lista nueva; las fotos son las mismas.
function M.select(all, filter)
    local f = filter or {}
    local items = {}
    for i, p in ipairs(all) do
        if matches(p, f) then items[#items + 1] = { photo = p, index = i } end
    end
    if f.sort == "streak" then
        table.sort(items, function(a, b)
            if a.photo.streak ~= b.photo.streak then return a.photo.streak > b.photo.streak end
            return a.index > b.index
        end)
    end
    local out = {}
    for i, item in ipairs(items) do
        if f.limit and i > f.limit then break end
        out[#out + 1] = item.photo
    end
    return out
end

function M.list(filter)
    local all = read_saved()
    for _, p in ipairs(M.townsfolk()) do all[#all + 1] = p end
    return M.select(all, filter)
end

return M
