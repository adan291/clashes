-- Progreso guardado con love.filesystem (carpeta de guardado de "revolver"): mejor racha por
-- personaje, aspectos desbloqueados y equipados, opciones, nombre del jugador, estadísticas,
-- desafío del día y mejor racha PvP.
-- Fuera de src/rules/ porque usa love.filesystem. Las reglas del duelo no lo conocen.
--
-- Formato propio de texto, una clave por línea, sin ejecutar nada del archivo.
-- Versión 5 (la que se escribe, Spec 017 R4): como la 4 y además lo visto en la Armería y la mejor racha al azar:
--   version=5
--   seenbullet.plata=1      bala vista (también seenweapon.<arma>=1 y seencombo.<combo>=1)
--   azar.best=3             mejor racha del modo Al azar (solo si es mayor que 0)
--   Un id con formato válido que ya no existe en los datos se conserva; cualquier otra línea no válida
--   invalida el archivo entero, como siempre.
-- Versión 4 (solo se lee y se migra al guardar; la migración de lo visto es Armeria.migrated):
--   version=4
--   best.chico=5            mejor racha del personaje
--   unlocked.hat_bombin=1   aspecto desbloqueado
--   equipped.chico.hat=hat_bombin  aspecto equipado por un personaje en una capa
--   last.character=chico    último personaje elegido en la selección
--   last.weapon=carbine     última arma elegida en la selección
--   name=Billy el Rojo      nombre del jugador (Settings.valid_name)
--   opt.scale=3             opción distinta de su valor por defecto (src/data/options.lua)
--   stats.games=12          estadística (entero; las llena la tarea 6)
--   pvp.best=4              mejor racha PvP (tarea 9)
--   daily.date=20261209     desafío del día: fecha y resultado (enteros; tarea 6)
-- Versión 3 (solo se lee y se migra al guardar): como la 4, con equipped.<capa> común a todos
-- los personajes y sin last.; al leerla, lo equipado se copia a cada personaje.
-- Versión 2 (solo se lee y se migra al guardar): best., unlocked. y equipped. (como en la 3).
-- Versión 1 (solo se lee y se migra al guardar): personaje=racha.
-- Un archivo inexistente, vacío, de otra versión o con cualquier línea no válida se ignora
-- entero y se lee como vacío, sin error. Excepción: una opción desconocida o fuera de rango
-- solo pierde esa opción (toma su valor por defecto), para no perder el progreso por una opción.
-- Las preferencias de silencio (M y N) siguen en su propio archivo (ver más abajo, D-070).
local Settings = require("src.settings")
local Options = require("src.data.options")
local Characters = require("src.data.characters")
local Armeria = require("src.rules.armeria")

local M = {}

M.VERSION = 5
M.DEFAULT_FILE = "best.txt"

local file = M.DEFAULT_FILE

-- Cambia el archivo (las pruebas usan uno temporal). Sin argumento vuelve al de siempre.
function M.set_file(name)
    file = name or M.DEFAULT_FILE
end

function M.get_file()
    return file
end

local ID = "^[%a_][%w_]*$"

local function valid_id(id)
    return type(id) == "string" and id:match(ID) ~= nil and id ~= "version"
end

local function valid_count(n)
    return type(n) == "number" and n >= 0 and n == math.floor(n) and n < 1e9
end

local function empty_progress()
    return { best = {}, unlocked = {}, equipped = {}, last = {}, name = nil, options = Settings.defaults(),
        stats = {}, pvp_best = 0, daily = {}, seen = Armeria.empty(), azar_best = 0 }
end
M.empty_progress = empty_progress

-- Personajes a los que se copia lo equipado en común de las versiones 2 y 3.
local function all_characters()
    local out, seen = {}, {}
    for _, list in ipairs({ Characters.order, Characters.sim_order or {} }) do
        for _, id in ipairs(list) do
            if not seen[id] then seen[id] = true; out[#out + 1] = id end
        end
    end
    return out
end

local function parse_count(value)
    if not value:match("^%d+$") or #value > 9 then return nil end
    return tonumber(value)
end

-- Valor de una opción tal como se escribe ("1"/"0", número o identificador).
local function parse_option(id, value)
    local o = Options.by_id[id]
    local kind = o and o.kind
    if kind == "bool" then
        if value == "1" then return true elseif value == "0" then return false end
        return nil
    elseif kind == "int" then
        return Settings.check(id, parse_count(value))
    elseif kind == "choice" then
        return Settings.check(id, value)
    end
    return nil
end

local function option_text(v)
    if v == true then return "1" elseif v == false then return "0" end
    return tostring(v)
end

-- Lee el texto y devuelve el progreso o nil si no es válido.
local function parse(text)
    if type(text) ~= "string" or text == "" then return nil end
    local progress, version = empty_progress(), nil
    local seen = {}
    local common = {} -- equipped.<capa> de las versiones 2 y 3
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r$", "")
        if line ~= "" then
            local name_value = version and version >= 3 and line:match("^name=(.*)$")
            if name_value then
                if seen.name or not Settings.valid_name(name_value) then return nil end
                seen.name = true
                progress.name = name_value
            else
                local key, value = line:match("^([%a_][%w_%.]*)=([%w_]+)$")
                if not key or #value > 40 then return nil end
                if not version then
                    if key ~= "version" then return nil end
                    version = tonumber(value)
                    if version ~= 1 and version ~= 2 and version ~= 3 and version ~= 4 and version ~= 5 then return nil end
                else
                    if key == "version" or seen[key] then return nil end
                    seen[key] = true
                    local group, name, layer
                    if version == 1 then
                        group, name = "best", key
                    elseif version >= 4 and key:match("^equipped%.") then
                        group, name, layer = key:match("^(equipped)%.([%a_][%w_]*)%.([%a_][%w_]*)$")
                        if not layer then return nil end
                    else
                        group, name = key:match("^(%a+)%.([%a_][%w_]*)$")
                    end
                    if not name or not name:match(ID) then return nil end
                    if group == "best" then
                        local n = parse_count(value)
                        if not n then return nil end
                        progress.best[name] = n
                    elseif group == "unlocked" and version >= 2 then
                        if value ~= "1" then return nil end
                        progress.unlocked[name] = true
                    elseif group == "equipped" and version >= 2 then
                        if not value:match(ID) then return nil end
                        if layer then
                            progress.equipped[name] = progress.equipped[name] or {}
                            progress.equipped[name][layer] = value
                        else
                            common[name] = value
                        end
                    elseif group == "last" and version >= 4 and (name == "character" or name == "weapon") then
                        if not value:match(ID) then return nil end
                        progress.last[name] = value
                    elseif group == "opt" and version >= 3 then
                        local v = parse_option(name, value)
                        if v ~= nil then progress.options[name] = v end -- si no, por defecto
                    elseif (group == "stats" or group == "daily") and version >= 3 then
                        local n = parse_count(value)
                        if not n then return nil end
                        progress[group][name] = n
                    elseif (group == "seenbullet" or group == "seenweapon" or group == "seencombo") and version >= 5 then
                        if value ~= "1" then return nil end
                        progress.seen[group:sub(5)][name] = true -- bullet, weapon o combo
                    elseif group == "azar" and name == "best" and version >= 5 then
                        local n = parse_count(value)
                        if not n then return nil end
                        progress.azar_best = n
                    elseif group == "pvp" and name == "best" and version >= 3 then
                        local n = parse_count(value)
                        if not n then return nil end
                        progress.pvp_best = n
                    else
                        return nil
                    end
                end
            end
        end
    end
    if not version then return nil end
    -- Spec 017 R4.3: quien ya jugó antes de la Armería no la encuentra vacía.
    if version < 5 then progress.seen = Armeria.migrated(progress) end
    if next(common) then
        for _, id in ipairs(all_characters()) do
            local t = {}
            for layer, value in pairs(common) do t[layer] = value end
            progress.equipped[id] = t
        end
    end
    return progress
end

local function sorted_keys(t)
    local ids = {}
    for id in pairs(t) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

local function serialize(p)
    local lines = { "version=" .. M.VERSION }
    local function add(s) lines[#lines + 1] = s end
    for _, id in ipairs(sorted_keys(p.best)) do add("best." .. id .. "=" .. string.format("%d", p.best[id])) end
    for _, id in ipairs(sorted_keys(p.unlocked)) do add("unlocked." .. id .. "=1") end
    for _, id in ipairs(sorted_keys(p.equipped)) do
        local layers = p.equipped[id]
        for _, layer in ipairs(sorted_keys(layers)) do add("equipped." .. id .. "." .. layer .. "=" .. layers[layer]) end
    end
    if p.last.character then add("last.character=" .. p.last.character) end
    if p.last.weapon then add("last.weapon=" .. p.last.weapon) end
    if p.name then add("name=" .. p.name) end
    local def = Settings.defaults()
    for _, id in ipairs(sorted_keys(p.options)) do
        if p.options[id] ~= def[id] then add("opt." .. id .. "=" .. option_text(p.options[id])) end
    end
    for _, id in ipairs(sorted_keys(p.stats)) do add("stats." .. id .. "=" .. string.format("%d", p.stats[id])) end
    if p.pvp_best > 0 then add("pvp.best=" .. string.format("%d", p.pvp_best)) end
    for _, id in ipairs(sorted_keys(p.daily)) do add("daily." .. id .. "=" .. string.format("%d", p.daily[id])) end
    for _, kind in ipairs(Armeria.KINDS) do
        for _, id in ipairs(sorted_keys(p.seen[kind])) do add("seen" .. kind .. "." .. id .. "=1") end
    end
    if p.azar_best > 0 then add("azar.best=" .. string.format("%d", p.azar_best)) end
    return table.concat(lines, "\n") .. "\n"
end

-- Devuelve el progreso completo. Nunca lanza error por el contenido del archivo.
function M.load_progress()
    if not love.filesystem.getInfo(file, "file") then return empty_progress() end
    local ok, text = pcall(love.filesystem.read, file)
    if not ok or not text then return empty_progress() end
    return parse(text) or empty_progress()
end

local function check_counts(t, what)
    local out = {}
    for id, n in pairs(t or {}) do
        assert(valid_id(id), "save_progress: " .. what .. " no válido: " .. tostring(id))
        assert(valid_count(n), "save_progress: valor no válido en " .. what .. ": " .. tostring(n))
        out[id] = n
    end
    return out
end

-- Escribe el progreso completo en versión 5. Los campos que faltan en `progress` (nil) se toman
-- del archivo actual, así que nadie borra sin querer el nombre o las opciones.
-- true si escribió; en fallo, false y motivo.
function M.save_progress(progress)
    local disk
    local function from(field)
        if progress[field] ~= nil then return progress[field] end
        disk = disk or M.load_progress()
        return disk[field]
    end
    local p = empty_progress()
    p.best = check_counts(progress.best, "personaje")
    for id, on in pairs(progress.unlocked or {}) do
        assert(valid_id(id), "save_progress: aspecto no válido: " .. tostring(id))
        if on then p.unlocked[id] = true end
    end
    for char, layers in pairs(progress.equipped or {}) do
        assert(valid_id(char) and type(layers) == "table", "save_progress: equipado no válido: " .. tostring(char))
        local t = {}
        for layer, id in pairs(layers) do
            assert(valid_id(layer) and valid_id(id), "save_progress: equipado no válido: " .. tostring(layer))
            t[layer] = id
        end
        p.equipped[char] = t
    end
    for field, id in pairs(from("last") or {}) do
        assert((field == "character" or field == "weapon") and valid_id(id),
            "save_progress: última elección no válida: " .. tostring(field))
        p.last[field] = id
    end
    local name = from("name")
    assert(name == nil or Settings.valid_name(name), "save_progress: nombre no válido: " .. tostring(name))
    p.name = name
    p.options = Settings.normalize(from("options"))
    p.stats = check_counts(from("stats"), "estadística")
    p.daily = check_counts(from("daily"), "desafío")
    p.pvp_best = from("pvp_best") or 0
    assert(valid_count(p.pvp_best), "save_progress: racha PvP no válida: " .. tostring(p.pvp_best))
    for _, kind in ipairs(Armeria.KINDS) do
        for id, on in pairs((from("seen") or {})[kind] or {}) do
            assert(valid_id(id), "save_progress: entrada vista no válida: " .. tostring(id))
            if on then p.seen[kind][id] = true end
        end
    end
    p.azar_best = from("azar_best") or 0
    assert(valid_count(p.azar_best), "save_progress: racha al azar no válida: " .. tostring(p.azar_best))
    local ok, err = love.filesystem.write(file, serialize(p))
    if not ok then return false, tostring(err) end
    return true
end

-- Devuelve {id_personaje = mejor racha}. Nunca lanza error por el contenido del archivo.
function M.load_best()
    return M.load_progress().best
end

-- Guarda la racha si supera la mejor de ese personaje (conserva todo lo demás).
-- Devuelve true si es nueva mejor (y se escribió), false si no; en fallo de escritura, false y motivo.
function M.save_best(character, streak)
    assert(valid_id(character), "save_best: personaje no válido: " .. tostring(character))
    assert(valid_count(streak), "save_best: racha no válida: " .. tostring(streak))
    local progress = M.load_progress()
    local best = progress.best
    if best[character] ~= nil and streak <= best[character] then return false end
    if best[character] == nil and streak <= 0 then return false end
    best[character] = streak
    return M.save_progress(progress)
end

-- Guarda el último personaje y arma elegidos en la selección (R6.1), sin tocar el resto.
function M.save_last(character, weapon)
    local p = M.load_progress()
    p.last = { character = character, weapon = weapon }
    return M.save_progress(p)
end

-- Opciones guardadas (normalizadas).
function M.load_options()
    return M.load_progress().options
end

-- Guarda las opciones sin tocar el resto del progreso.
function M.save_options(opts)
    local p = M.load_progress()
    p.options = Settings.normalize(opts)
    return M.save_progress(p)
end

-- Guarda el nombre (lo limpia antes). true o false y motivo.
function M.save_name(raw)
    local name, why = Settings.clean_name(raw)
    if not name then return false, why end
    local p = M.load_progress()
    p.name = name
    return M.save_progress(p)
end

-- Red (Spec 011 R3 y R6.4), en su propio archivo para no tocar el formato del progreso. Una clave
-- por línea:
--   server=host:puerto   dirección del servidor; sin la línea, ninguna (sin conexión)
--   id=7                 identificador de jugador que dio el servidor
--   token=<32 hex>       token aleatorio de ese jugador (sin contraseña; perderlo es perder la identidad)
--   for=host:puerto      servidor al que pertenecen id y token; con otro servidor no se usan
-- Un archivo inexistente o con cualquier línea no válida se lee como vacío (sin conexión).
M.NET_FILE = "net.txt"
local net_file = M.NET_FILE

function M.set_net_file(name)
    net_file = name or M.NET_FILE
end

function M.load_net()
    local net = {}
    if not love.filesystem.getInfo(net_file, "file") then return net end
    local ok, text = pcall(love.filesystem.read, net_file)
    if not ok or type(text) ~= "string" then return {} end
    local Identity = require("src.net.identity")
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r$", "")
        if line ~= "" then
            local key, value = line:match("^(%a+)=(.+)$")
            if key == "server" or key == "for" then
                local addr = Identity.parse_address(value)
                if not addr or addr ~= value then return {} end
                net[key] = addr
            elseif key == "id" then
                local n = parse_count(value)
                if not n or n < 1 then return {} end
                net.id = n
            elseif key == "token" then
                if not Identity.valid_token(value) then return {} end
                net.token = value
            else
                return {}
            end
        end
    end
    return net
end

-- Escribe la configuración de red completa. true, o false y el motivo.
function M.save_net(net)
    local lines = {}
    if net.server then lines[#lines + 1] = "server=" .. net.server end
    if net.id and net.token and net["for"] then
        lines[#lines + 1] = "id=" .. string.format("%d", net.id)
        lines[#lines + 1] = "token=" .. net.token
        lines[#lines + 1] = "for=" .. net["for"]
    end
    local ok, err = love.filesystem.write(net_file, table.concat(lines, "\n") .. (#lines > 0 and "\n" or ""))
    if not ok then return false, tostring(err) end
    return true
end

-- Preferencias de sonido (Spec 006 tarea 6), en su propio archivo para no tocar el formato de las
-- progreso (D-070: se quedan aparte; unirlos obligaría a tocar música sin ganar nada). Una clave por línea:
--   mute_music=1
--   mute_sfx=0
-- Cualquier archivo inexistente o no válido da el valor por defecto (todo con sonido).
M.PREFS_FILE = "prefs.txt"
local prefs_file = M.PREFS_FILE

function M.set_prefs_file(name)
    prefs_file = name or M.PREFS_FILE
end

function M.load_prefs()
    local prefs = { mute_music = false, mute_sfx = false }
    if not love.filesystem.getInfo(prefs_file, "file") then return prefs end
    local ok, text = pcall(love.filesystem.read, prefs_file)
    if not ok or type(text) ~= "string" then return prefs end
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        local key, value = line:gsub("\r$", ""):match("^(mute_%a+)=([01])$")
        if key and prefs[key] ~= nil then prefs[key] = value == "1" end
    end
    return prefs
end

-- Devuelve true si escribió; en fallo, false y motivo.
function M.save_prefs(prefs)
    local text = string.format("mute_music=%d\nmute_sfx=%d\n", prefs.mute_music and 1 or 0,
        prefs.mute_sfx and 1 or 0)
    local ok, err = love.filesystem.write(prefs_file, text)
    if not ok then return false, tostring(err) end
    return true
end

return M
