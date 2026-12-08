-- Aserciones mínimas para las pruebas. Cada fallo lanza un error con mensaje claro.
local T = {}

local function fmt(v)
    if type(v) == "string" then return string.format("%q", v) end
    return tostring(v)
end

function T.eq(actual, expected, msg)
    if actual ~= expected then
        error((msg or "eq") .. ": esperado " .. fmt(expected) .. ", obtenido " .. fmt(actual), 2)
    end
end

function T.truthy(value, msg)
    if not value then error((msg or "truthy") .. ": se esperaba verdadero", 2) end
end

function T.near(actual, expected, tolerance, msg)
    if math.abs(actual - expected) > tolerance then
        error((msg or "near") .. ": esperado " .. fmt(expected) .. " +-" .. fmt(tolerance) .. ", obtenido " .. fmt(actual), 2)
    end
end

return T
