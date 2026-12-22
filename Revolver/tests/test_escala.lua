-- Spec 014 R2.1 (tarea 6): escala x2 de salud y daño. Los números de salud, daño, escudo, curación,
-- quemadura y mecha de src/data/ quedan escritos ya multiplicados; esta prueba comprueba que todos
-- son múltiplos de la escala. Turnos, impactos, topes de mechas y giros no se multiplican.
local t = require("tests.t")
local Bullets = require("src.data.bullets")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Weapons = require("src.data.weapons")
local Run = require("src.data.run")
local Incidents = require("src.data.incidents")
local S = {}

local SCALE = 2 -- escala aprobada (D-157, Spec 014 R2.1)

-- Spec 016 (D-180, D-182, D-185, D-186): números que rompen a propósito la escala par (Plomo 3, Cierre 1,
-- Saloon +3, el Barril y el Fogueo de Juana de 1). Se listan por su etiqueta.
local EXCEPTIONS = {
    ["bullets.lua, plomo, damage.amount"] = true,
    ["bullets.lua, cierre, damage.amount"] = true,
    ["juana, plomo.barrel"] = true,
    ["juana, fogueo.damage"] = true,
    ["run.lua, saloon.bonus"] = true,
}
local function multiple(n, label)
    if EXCEPTIONS[label] then return end
    t.truthy(type(n) == "number" and n % SCALE == 0, label .. ": " .. tostring(n) .. " no es múltiplo de " .. SCALE)
end

-- Campos de cada efecto que son salud o daño (los demás son turnos, impactos, topes o giros).
local SCALED = {
    damage = { "amount", "no_shield", "per_dead", "max_bonus" },
    shield = { "amount" },
    next_bonus = { "amount" },
    burn = { "amount" },
    fuse = { "amount" },
    heal = { "amount" },
    burn_if_volley_hits = { "amount" },
}

function S.test_salud_de_cada_personaje_es_multiplo()
    for _, id in ipairs(Characters.sim_order) do
        multiple(Characters[id].hp, "characters.lua, " .. id)
    end
end

function S.test_dano_de_cada_bala_es_multiplo()
    local checked = 0
    for id, b in pairs(Bullets) do
        for _, e in ipairs(b.effects) do
            for _, field in ipairs(SCALED[e.kind] or {}) do
                if e[field] ~= nil then
                    multiple(e[field], "bullets.lua, " .. id .. ", " .. e.kind .. "." .. field)
                    checked = checked + 1
                end
            end
        end
    end
    t.truthy(checked > 0)
end

function S.test_resto_de_numeros_de_salud_y_dano()
    for _, id in ipairs(Characters.sim_order) do
        local tr = Characters[id].trait
        if tr.kind == "chain_bonus" then multiple(tr.amount, id .. ", cadena") end
        if tr.kind == "cross_rounds" then
            for bullet, p in pairs(tr.pairs) do
                for k, v in pairs(p) do multiple(v, id .. ", " .. bullet .. "." .. k) end
            end
        end
    end
    for id, r in pairs(Rivals) do
        if type(r) == "table" and r.hp then multiple(r.hp, "rivals.lua, " .. id) end
    end
    multiple(Rivals.scaling.amount, "rivals.lua, escalado")
    for _, id in ipairs(Weapons.order) do
        multiple(Weapons[id].max_hp_mod or 0, "weapons.lua, " .. id)
        for cid, mod in pairs(Weapons[id].pve_hp_mod or {}) do multiple(mod, "weapons.lua, " .. id .. "/" .. cid) end
    end
    multiple(Run.heal_between_duels, "run.lua, heal_between_duels")
    multiple(Run.events.diligencia.rob_cost, "run.lua, diligencia")
    multiple(Run.events.diligencia.bot_rob_above, "run.lua, diligencia.bot_rob_above")
    multiple(Run.events.saloon.bot_heal_below, "run.lua, saloon.bot_heal_below")
    for _, k in ipairs({ "heal", "cost", "bonus" }) do multiple(Run.events.saloon[k], "run.lua, saloon." .. k) end
    for _, id in ipairs(Incidents.list) do
        local hp = Incidents[id].penalty.hp
        if hp then multiple(hp, "incidents.lua, " .. id) end
    end
end

return S
