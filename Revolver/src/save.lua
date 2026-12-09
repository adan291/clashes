-- Mejor racha por personaje, guardada con love.filesystem (carpeta de guardado de "revolver").
-- Fuera de src/rules/ porque usa love.filesystem. Las reglas no lo conocen.
--
-- Formato propio de texto, una clave por línea, sin ejecutar nada del archivo:
--   version=1
--   chico=5
--   tahur=3
-- Un archivo inexistente, vacío, de otra versión o con cualquier línea no válida se ignora
-- entero: load_best() devuelve una tabla vacía sin error.
local M = {}

M.VERSION = 1
M.DEFAULT_FILE = "best.txt"

local file = M.DEFAULT_FILE

-- Cambia el archivo (las pruebas usan uno temporal). Sin argumento vuelve al de siempre.
function M.set_file(name)
    file = name or M.DEFAULT_FILE
end

function M.get_file()
    return file
end

local function valid_id(id)
    return type(id) == "string" and id:match("^[%a_][%w_]*$") ~= nil and id ~= "version"
end

local function valid_streak(n)
    return type(n) == "number" and n >= 0 and n == math.floor(n) and n < 1e9
end

-- Lee el texto y devuelve {id = racha} o nil si no es válido.
local function parse(text)
    if type(text) ~= "string" or text == "" then return nil end
    local best, version_seen = {}, false
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r$", "")
        if line ~= "" then
            local key, value = line:match("^([%a_][%w_]*)=(%d+)$")
            if not key or #value > 9 then return nil end
            local n = tonumber(value)
            if not version_seen then
                if key ~= "version" or n ~= M.VERSION then return nil end
                version_seen = true
            elseif key == "version" or best[key] ~= nil then
                return nil
            else
                best[key] = n
            end
        end
    end
    if not version_seen then return nil end
    return best
end

local function serialize(best)
    local ids = {}
    for id in pairs(best) do ids[#ids + 1] = id end
    table.sort(ids)
    local lines = { "version=" .. M.VERSION }
    for _, id in ipairs(ids) do
        lines[#lines + 1] = id .. "=" .. string.format("%d", best[id])
    end
    return table.concat(lines, "\n") .. "\n"
end

-- Devuelve {id_personaje = mejor racha}. Nunca lanza error por el contenido del archivo.
function M.load_best()
    if not love.filesystem.getInfo(file, "file") then return {} end
    local ok, text = pcall(love.filesystem.read, file)
    if not ok or not text then return {} end
    return parse(text) or {}
end

-- Guarda la racha si supera la mejor de ese personaje.
-- Devuelve true si es nueva mejor (y se escribió), false si no; en fallo de escritura, false y motivo.
function M.save_best(character, streak)
    assert(valid_id(character), "save_best: personaje no válido: " .. tostring(character))
    assert(valid_streak(streak), "save_best: racha no válida: " .. tostring(streak))
    local best = M.load_best()
    if best[character] ~= nil and streak <= best[character] then return false end
    if best[character] == nil and streak <= 0 then return false end
    best[character] = streak
    local ok, err = love.filesystem.write(file, serialize(best))
    if not ok then return false, tostring(err) end
    return true
end

return M
