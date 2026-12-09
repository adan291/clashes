-- Progreso guardado con love.filesystem (carpeta de guardado de "revolver"): mejor racha por
-- personaje, aspectos desbloqueados y aspectos equipados.
-- Fuera de src/rules/ porque usa love.filesystem. Las reglas del duelo no lo conocen.
--
-- Formato propio de texto, una clave por línea, sin ejecutar nada del archivo.
-- Versión 2 (la que se escribe):
--   version=2
--   best.chico=5            mejor racha del personaje
--   unlocked.hat_bombin=1   aspecto desbloqueado
--   equipped.hat=hat_bombin aspecto equipado en una capa
-- Versión 1 (solo se lee, se migra al guardar; no pierde la mejor racha):
--   version=1
--   chico=5
-- Un archivo inexistente, vacío, de otra versión o con cualquier línea no válida se ignora
-- entero: load_best() devuelve una tabla vacía sin error.
-- Las preferencias de sonido siguen en su propio archivo (ver más abajo, D-070).
local M = {}

M.VERSION = 2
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

local function valid_streak(n)
    return type(n) == "number" and n >= 0 and n == math.floor(n) and n < 1e9
end

local function empty_progress()
    return { best = {}, unlocked = {}, equipped = {} }
end

-- Lee el texto y devuelve el progreso {best, unlocked, equipped} o nil si no es válido.
local function parse(text)
    if type(text) ~= "string" or text == "" then return nil end
    local progress, version = empty_progress(), nil
    local seen = {}
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r$", "")
        if line ~= "" then
            local key, value = line:match("^([%a_][%w_%.]*)=([%w_]+)$")
            if not key or #value > 40 then return nil end
            if not version then
                if key ~= "version" then return nil end
                version = tonumber(value)
                if version ~= 1 and version ~= 2 then return nil end
            else
                if key == "version" or seen[key] then return nil end
                seen[key] = true
                local group, name
                if version == 1 then
                    group, name = "best", key
                else
                    group, name = key:match("^(%a+)%.([%a_][%w_]*)$")
                end
                if not name or not name:match(ID) then return nil end
                if group == "best" then
                    if not value:match("^%d+$") or #value > 9 then return nil end
                    progress.best[name] = tonumber(value)
                elseif group == "unlocked" and version == 2 then
                    if value ~= "1" then return nil end
                    progress.unlocked[name] = true
                elseif group == "equipped" and version == 2 then
                    if not value:match(ID) then return nil end
                    progress.equipped[name] = value
                else
                    return nil
                end
            end
        end
    end
    if not version then return nil end
    return progress
end

local function sorted_keys(t)
    local ids = {}
    for id in pairs(t) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

local function serialize(progress)
    local lines = { "version=" .. M.VERSION }
    for _, id in ipairs(sorted_keys(progress.best)) do
        lines[#lines + 1] = "best." .. id .. "=" .. string.format("%d", progress.best[id])
    end
    for _, id in ipairs(sorted_keys(progress.unlocked)) do
        lines[#lines + 1] = "unlocked." .. id .. "=1"
    end
    for _, layer in ipairs(sorted_keys(progress.equipped)) do
        lines[#lines + 1] = "equipped." .. layer .. "=" .. progress.equipped[layer]
    end
    return table.concat(lines, "\n") .. "\n"
end

-- Devuelve {best, unlocked, equipped}. Nunca lanza error por el contenido del archivo.
function M.load_progress()
    if not love.filesystem.getInfo(file, "file") then return empty_progress() end
    local ok, text = pcall(love.filesystem.read, file)
    if not ok or not text then return empty_progress() end
    return parse(text) or empty_progress()
end

-- Escribe el progreso completo en versión 2. true si escribió; en fallo, false y motivo.
function M.save_progress(progress)
    local p = empty_progress()
    for id, n in pairs(progress.best or {}) do
        assert(valid_id(id), "save_progress: personaje no válido: " .. tostring(id))
        assert(valid_streak(n), "save_progress: racha no válida: " .. tostring(n))
        p.best[id] = n
    end
    for id, on in pairs(progress.unlocked or {}) do
        assert(valid_id(id), "save_progress: aspecto no válido: " .. tostring(id))
        if on then p.unlocked[id] = true end
    end
    for layer, id in pairs(progress.equipped or {}) do
        assert(valid_id(layer) and valid_id(id), "save_progress: equipado no válido: " .. tostring(layer))
        p.equipped[layer] = id
    end
    local ok, err = love.filesystem.write(file, serialize(p))
    if not ok then return false, tostring(err) end
    return true
end

-- Devuelve {id_personaje = mejor racha}. Nunca lanza error por el contenido del archivo.
function M.load_best()
    return M.load_progress().best
end

-- Guarda la racha si supera la mejor de ese personaje (conserva lo desbloqueado y equipado).
-- Devuelve true si es nueva mejor (y se escribió), false si no; en fallo de escritura, false y motivo.
function M.save_best(character, streak)
    assert(valid_id(character), "save_best: personaje no válido: " .. tostring(character))
    assert(valid_streak(streak), "save_best: racha no válida: " .. tostring(streak))
    local progress = M.load_progress()
    local best = progress.best
    if best[character] ~= nil and streak <= best[character] then return false end
    if best[character] == nil and streak <= 0 then return false end
    best[character] = streak
    return M.save_progress(progress)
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
