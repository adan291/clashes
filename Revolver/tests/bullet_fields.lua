-- Nombres de antes de la Spec 014 para los números de las balas, solo en las pruebas (tarea 3).
-- Las pruebas de cada bala siguen sin tocar y leen, por ejemplo, BulletData.plomo.damage o
-- BulletData.dinamita.fuse_damage. Aquí cada nombre viejo apunta al campo de su efecto en
-- src/data/bullets.lua: leerlo da el número del efecto y escribirlo cambia el efecto (test_huella
-- sube en memoria el daño del Plomo). El juego no usa estos nombres; las reglas leen `effects`.
local Data = require("src.data.bullets")

local M = {}

-- nombre viejo = { tipos de efecto donde buscar, en orden; campo del efecto }
M.ALIASES = {
    damage = { { "damage" }, "amount" },
    hits = { { "damage" }, "hits" },
    damage_no_shield = { { "damage" }, "no_shield" },
    per_empty = { { "damage" }, "per_dead" },
    max_bonus = { { "damage" }, "max_bonus" },
    hits_double = { { "damage" }, "volley_hits" },
    shield = { { "shield" }, "amount" },
    next_bonus = { { "next_bonus" }, "amount" },
    burn_turns = { { "burn", "burn_if_volley_hits" }, "turns" },
    burn_damage = { { "burn", "burn_if_volley_hits" }, "amount" },
    burn_max = { { "burn" }, "max" },
    fuse_turns = { { "fuse" }, "turns" },
    fuse_damage = { { "fuse" }, "amount" },
    max_fuses = { { "fuse" }, "max" },
    heal = { { "heal" }, "amount" },
    refund_spins = { { "refund_spin" }, "amount" },
}

local function effect_for(bullet, kinds)
    for _, kind in ipairs(kinds) do
        for _, e in ipairs(rawget(bullet, "effects") or {}) do
            if e.kind == kind then return e end
        end
    end
    return nil
end

local mt = {
    __index = function(bullet, key)
        local a = M.ALIASES[key]
        local e = a and effect_for(bullet, a[1])
        return e and e[a[2]] or nil
    end,
    __newindex = function(bullet, key, value)
        local a = M.ALIASES[key]
        local e = a and effect_for(bullet, a[1])
        if e then e[a[2]] = value else rawset(bullet, key, value) end
    end,
}

-- Pone los nombres viejos en cada bala (una vez).
function M.install()
    for _, bullet in pairs(Data) do
        if getmetatable(bullet) == nil then setmetatable(bullet, mt) end
    end
end

return M
