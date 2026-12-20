-- Nombres de antes de la Spec 014 para los números de los rasgos, solo en las pruebas (tarea 4).
-- Las pruebas de cada rasgo siguen leyendo, por ejemplo, Characters.viuda.forced_reload_at o
-- Characters.juana.cross_damage. Aquí cada nombre viejo apunta al número de `trait` en
-- src/data/characters.lua (solo lectura). El juego no usa estos nombres; las reglas leen `trait`
-- con src/rules/traits.lua.
local Data = require("src.data.characters")

local M = {}

-- nombre viejo = función que lo saca del rasgo en tabla (nil si el rasgo no es de ese kind)
M.ALIASES = {
    forced_reload_at = function(t) return t.kind == "free_forced_reload" and t.at or nil end,
    chain_bonus = function(t) return t.kind == "chain_bonus" and t.amount or nil end,
    cross_shield = function(t)
        if t.kind ~= "cross_rounds" then return nil end
        for _, p in pairs(t.pairs) do if p.shield then return p.shield end end
    end,
    cross_damage = function(t)
        if t.kind ~= "cross_rounds" then return nil end
        for _, p in pairs(t.pairs) do if p.damage then return p.damage end end
    end,
}

local mt = {
    __index = function(character, key)
        local alias = M.ALIASES[key]
        local t = rawget(character, "trait")
        if alias and type(t) == "table" then return alias(t) end
        return nil
    end,
}

-- Pone los nombres viejos en cada personaje (una vez).
function M.install()
    for _, c in pairs(Data) do
        if type(c) == "table" and type(rawget(c, "trait")) == "table" and getmetatable(c) == nil then
            setmetatable(c, mt)
        end
    end
end

return M
