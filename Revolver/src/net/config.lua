-- Lectura de server.cfg (Spec 011 R2.6). Puro: recibe el texto, devuelve la configuración.
-- Formato: "clave = valor" por línea; "#" empieza un comentario. Un valor no válido o una clave
-- desconocida (una errata) es un error: el servidor no arranca con una configuración dudosa.
local Net = require("src.data.net")

local M = {}

function M.defaults()
    local cfg = {}
    for key, spec in pairs(Net.config) do cfg[key] = spec.default end
    return cfg
end

function M.parse(text)
    local cfg = M.defaults()
    local n = 0
    for line in ((text or "") .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        line = line:gsub("\r", ""):gsub("#.*$", ""):match("^%s*(.-)%s*$")
        if line ~= "" then
            local key, value = line:match("^([%w_]+)%s*=%s*(.-)$")
            if not key then return nil, "línea " .. n .. ": mal formada" end
            local spec = Net.config[key]
            if not spec then return nil, "línea " .. n .. ": opción desconocida " .. key end
            if spec.type == "int" then
                if not value:find("^%d+$") or #value > 9 then return nil, key .. ": no es un entero" end
                local v = tonumber(value)
                if v < spec.min or v > spec.max then
                    return nil, key .. ": fuera de rango (" .. spec.min .. " a " .. spec.max .. ")"
                end
                cfg[key] = v
            else
                if #value == 0 or #value > spec.max_len or not value:find(spec.pattern) then
                    return nil, key .. ": valor no válido"
                end
                cfg[key] = value
            end
        end
    end
    return cfg
end

-- Texto de un server.cfg con los valores por defecto, para crearlo la primera vez.
function M.default_text()
    local keys = {}
    for key in pairs(Net.config) do keys[#keys + 1] = key end
    table.sort(keys)
    local lines = { "# Configuración del servidor de Revolver. Cambia los valores y reinicia." }
    for _, key in ipairs(keys) do lines[#lines + 1] = key .. " = " .. tostring(Net.config[key].default) end
    return table.concat(lines, "\n") .. "\n"
end

return M
