-- Spec 016 tarea 1 (R1, R2; D-180, D-181): Plomo a 3, Armero a +1 y su texto del precio.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Weapons = require("src.data.weapons")
local BulletData = require("src.data.bullets")
local Balance = require("src.data.run")
local EventView = require("src.ui.event_view")
local S = {}

local PLOMOS = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }

local function first_hit(weapon, upgrades)
    local me = { name = "J", hp = 40, bullets = PLOMOS, upgrades = upgrades }
    local other = { name = "R", hp = 100, bullets = PLOMOS }
    local d = Duel.new(me, other, 1, weapon)
    for _, e in ipairs(d:player_fire()) do
        if e.type == "damage" and e.target == "rival" then return e.amount end
    end
end

function S.test_el_plomo_hace_3_en_el_dato_y_en_el_duelo()
    t.eq(BulletData.plomo.effects[1].amount, 3)
    t.eq(first_hit(Weapons.revolver), 3)
end

function S.test_con_la_trilladora_el_plomo_hace_2()
    t.eq(Weapons.gatling.damage_mod, -1)
    t.eq(first_hit(Weapons.gatling), 2, "3 con la punta fina")
end

function S.test_con_la_mejora_del_armero_el_plomo_hace_4_en_el_revolver_y_3_en_la_trilladora()
    t.eq(first_hit(Weapons.revolver, { plomo = 1 }), 4)
    t.eq(first_hit(Weapons.gatling, { plomo = 1 }), 3)
end

function S.test_la_mejora_del_armero_es_1()
    local up = Balance.events.armero.upgrades
    t.eq(up.plomo.amount, 1); t.eq(up.fogueo.amount, 1)
end

-- R2.2: el texto dice qué se paga y qué se pierde.
function S.test_texto_del_precio_del_armero()
    local price = EventView.armero_price()
    t.truthy(price:find("entregas 1 bala de tu cartuchera (la pierdes)", 1, true), price)
    t.truthy(price:find("bajas " .. Balance.events.armero.max_hp_cost .. " tu salud máxima (para siempre)", 1, true), price)
    t.eq(EventView.armero_effect("plomo"), "Todos tus Plomo hacen +1 de daño")
    t.eq(EventView.armero_effect("fogueo"), "Todos tus Fogueo dan +1 de escudo")
end

return S
