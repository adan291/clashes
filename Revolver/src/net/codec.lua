-- Datos simples a texto y de vuelta (Spec 011 R2.2, R4.1): para enviar el registro de una partida.
-- Puro. Nada se ejecuta ni se carga como código: el texto solo se recorre carácter a carácter.
-- Admite números enteros, booleanos, textos y tablas (con claves numéricas o de texto).
--
--   entero  i<dígitos>;      booleano  T / F      texto  s<longitud>:<bytes>
--   tabla   { clave valor clave valor ... }   (claves ordenadas: el mismo dato da el mismo texto)
--
-- decode(text, limits) -> valor, o nil y el motivo. limits = { depth, nodes }; un texto que no
-- encaja, que sobra o que pasa los límites se rechaza entero.
local Net = require("src.data.net")

local M = {}

local function key_less(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then return ta == "number" end
    return a < b
end

local function enc(v, out, depth)
    local t = type(v)
    if t == "number" then
        if v ~= math.floor(v) or math.abs(v) > 2 ^ 52 then error("número no admitido", 0) end
        out[#out + 1] = "i" .. string.format("%d", v) .. ";"
    elseif t == "boolean" then
        out[#out + 1] = v and "T" or "F"
    elseif t == "string" then
        out[#out + 1] = "s" .. #v .. ":" .. v
    elseif t == "table" then
        if depth > Net.max_log_depth then error("demasiado profundo", 0) end
        local keys = {}
        for k in pairs(v) do
            if type(k) ~= "number" and type(k) ~= "string" then error("clave no admitida", 0) end
            keys[#keys + 1] = k
        end
        table.sort(keys, key_less)
        out[#out + 1] = "{"
        for _, k in ipairs(keys) do
            enc(k, out, depth + 1)
            enc(v[k], out, depth + 1)
        end
        out[#out + 1] = "}"
    else
        error("tipo no admitido: " .. t, 0)
    end
end

function M.encode(value)
    local out = {}
    local ok, err = pcall(enc, value, out, 1)
    if not ok then return nil, tostring(err) end
    return table.concat(out)
end

function M.decode(text, limits)
    if type(text) ~= "string" then return nil, "no es texto" end
    limits = limits or {}
    local max_depth = limits.depth or Net.max_log_depth
    local max_nodes = limits.nodes or Net.max_log_nodes
    local pos, nodes = 1, 0

    local function value(depth)
        nodes = nodes + 1
        if nodes > max_nodes then error("demasiados valores", 0) end
        local c = text:sub(pos, pos)
        if c == "T" then pos = pos + 1; return true end
        if c == "F" then pos = pos + 1; return false end
        if c == "i" then
            local digits, e = text:match("^(%-?%d+);()", pos + 1)
            if not digits or #digits > 16 then error("entero mal formado", 0) end
            pos = e
            return tonumber(digits)
        end
        if c == "s" then
            local len, e = text:match("^(%d+):()", pos + 1)
            if not len or #len > 7 then error("texto mal formado", 0) end
            len = tonumber(len)
            if e + len - 1 > #text then error("texto cortado", 0) end
            pos = e + len
            return text:sub(e, e + len - 1)
        end
        if c == "{" then
            if depth > max_depth then error("demasiado profundo", 0) end
            pos = pos + 1
            local t = {}
            while text:sub(pos, pos) ~= "}" do
                if pos > #text then error("tabla sin cerrar", 0) end
                local k = value(depth + 1)
                if type(k) ~= "number" and type(k) ~= "string" then error("clave no válida", 0) end
                if t[k] ~= nil then error("clave repetida", 0) end
                t[k] = value(depth + 1)
                if t[k] == nil then error("valor vacío", 0) end
            end
            pos = pos + 1
            return t
        end
        error("carácter inesperado en " .. pos, 0)
    end

    local ok, v = pcall(value, 1)
    if not ok then return nil, tostring(v) end
    if pos <= #text then return nil, "sobra texto" end
    if type(v) ~= "table" then return nil, "se esperaba una tabla" end
    return v
end

return M
