-- Spec 014 R2.3 a R2.5 (tarea 7): daño por arma (damage_mod en src/data/weapons.lua). Se suma a la
-- base de cada impacto de una bala que hace daño, en el arma de quien dispara, para los dos lados;
-- nunca baja un impacto de 1 y no toca escudo, curación, quemaduras ni mechas. Las armas de hoy van
-- a 0; aquí se prueba con una copia del revólver con -1 (o lo que diga cada prueba).
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Preview = require("src.rules.preview")
local Bot = require("src.rules.bot")
local Text = require("src.ui.text")
local Weapons = require("src.data.weapons")
local Effects = require("src.rules.effects")
local S = {}

local function weapon(mod, base)
    local w = {}
    for k, v in pairs(Weapons[base or "revolver"]) do w[k] = v end
    w.damage_mod, w.damage_mod_name = mod, "punta fina"
    return w
end

local function fill(list, n, with)
    local out = {}
    for i = 1, n do
        local v = list[i]
        if v == nil then v = with or false end
        out[i] = v
    end
    return out
end

-- Duelo con `pw` para el jugador y `rw` para el rival (por defecto, el revólver de los datos).
local function duel(bullets, pw, rw, rival_bullets)
    rw = rw or Weapons.revolver
    local p = { name = "J", hp = 40, bullets = fill(bullets, pw.capacity) }
    local r = { name = "R", hp = 60, bullets = rival_bullets or fill({}, rw.capacity, "fogueo") }
    local d = Duel.new(p, r, 1, pw, nil, rw)
    if d:can_choose_spin() then d:player_choose_spin(1) end
    d.player.cylinder.pointer = 1
    return d
end

local function damage(events, side)
    local out = {}
    for _, ev in ipairs(events) do
        if ev.type == "damage" and (not side or ev.target == side) then out[#out + 1] = ev end
    end
    return out
end

local function of_type(events, ty)
    for _, ev in ipairs(events) do
        if ev.type == ty then return ev end
    end
    return nil
end

local function amount(name)
    return Effects.find(name, "damage").amount
end

function S.test_todas_las_armas_a_cero_salvo_la_trilladora()
    for _, id in ipairs(Weapons.order) do
        -- Spec 014 tarea 8 (D-157): la Trilladora con -1 (punta fina); las demás a 0.
        t.eq(Weapons[id].damage_mod, id == "gatling" and -1 or 0, id)
    end
end

function S.test_plomo_con_menos_uno()
    local d = duel({ "plomo" }, weapon(-1))
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "plomo", 1, 0), "rival")
    t.eq(#ev, 1)
    t.eq(ev[1].amount, amount("plomo") - 1)
    t.eq(ev[1].parts.base, amount("plomo"))
    t.eq(ev[1].parts.weapon, -1)
    t.eq(ev[1].parts.weapon_name, "punta fina")
end

function S.test_sin_modificador_no_hay_parts_weapon()
    local d = duel({ "plomo" }, Weapons.revolver)
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "plomo", 1, 0), "rival")
    t.eq(ev[1].amount, amount("plomo"))
    t.eq(ev[1].parts.weapon, nil)
end

function S.test_doble_por_impacto()
    local d = duel({ "doble" }, weapon(-1))
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "doble", 1, 0), "rival")
    t.eq(#ev, Effects.find("doble", "damage").hits)
    for i, e in ipairs(ev) do
        t.eq(e.amount, math.max(1, amount("doble") - 1), "impacto " .. i)
    end
end

function S.test_plata_a_la_base_no_al_bonus()
    local d = duel({ "plata" }, weapon(-1))
    local e = Effects.find("plata", "damage")
    d.player.shots_since_reload = 2
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "plata", 1), "rival")
    local bonus = math.min(e.per_shot * 2, e.max_bonus)
    t.eq(ev[1].parts.plata, bonus, "el bonus no cambia")
    t.eq(ev[1].amount, math.max(1, e.amount - 1) + bonus)
end

function S.test_punta_hueca_sin_escudo()
    local d = duel({ "punta_hueca" }, weapon(-1))
    local e = Effects.find("punta_hueca", "damage")
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "punta_hueca", 1, 0), "rival")
    t.eq(ev[1].amount, e.no_shield - 1)
    t.eq(ev[1].parts.shielded, false)
end

function S.test_punta_hueca_con_escudo()
    local d = duel({ "punta_hueca" }, weapon(-1))
    local e = Effects.find("punta_hueca", "damage")
    d.rival.shield = 100
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "punta_hueca", 1, 0), "rival")
    t.eq(ev[1].absorbed, math.max(1, e.amount - 1), "la base con escudo, con el modificador")
    t.eq(ev[1].parts.shielded, true)
end

function S.test_postas_por_impacto_en_descarga_doble()
    local d = duel({ "postas" }, weapon(-1))
    local e = Effects.find("postas", "damage")
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "postas", 1, 0, 2), "rival")
    t.eq(#ev, e.volley_hits)
    for i, h in ipairs(ev) do t.eq(h.amount, math.max(1, e.amount - 1), "impacto " .. i) end
end

function S.test_nunca_menos_de_uno()
    local d = duel({ "plomo" }, weapon(-50))
    local ev = damage(Duel.resolve_shot(d.player, d.rival, "plomo", 1, 0), "rival")
    t.eq(ev[1].amount, 1)
    t.eq(ev[1].parts.weapon, 1 - amount("plomo"), "weapon = lo que cambia de verdad")
end

function S.test_no_toca_quemadura_mecha_escudo_ni_curacion()
    local d = duel({ "fuego" }, weapon(-1))
    local burn = of_type(Duel.resolve_shot(d.player, d.rival, "fuego", 1, 0), "burn")
    t.eq(burn.amount, Effects.find("fuego", "burn").amount)
    local fuse = of_type(Duel.resolve_shot(d.player, d.rival, "dinamita", 1, 0), "fuse")
    t.eq(fuse.amount, Effects.find("dinamita", "fuse").amount)
    local shield = of_type(Duel.resolve_shot(d.player, d.rival, "fogueo", 1, 0), "shield")
    t.eq(shield.amount, Effects.find("fogueo", "shield").amount)
    d.player.hp = 1
    local heal = of_type(Duel.resolve_shot(d.player, d.rival, "whisky", 1, 0), "heal")
    t.eq(heal.amount, Effects.find("whisky", "heal").amount)
end

function S.test_vale_para_el_rival()
    local d = duel({ "fogueo" }, Weapons.revolver, weapon(-1))
    t.eq(d.rival.damage_mod, -1)
    t.eq(d.player.damage_mod, 0)
    local ev = damage(Duel.resolve_shot(d.rival, d.player, "plomo", 1, 0), "player")
    t.eq(ev[1].amount, amount("plomo") - 1)
    t.eq(ev[1].parts.weapon, -1)
end

function S.test_la_prevision_coincide_con_el_disparo()
    for _, id in ipairs({ "plomo", "doble", "plata", "punta_hueca", "rebote" }) do
        local d = duel({ id, "plomo", false, "plomo" }, weapon(-1))
        local s = Preview.current(d, "player")
        local total = 0
        for _, ev in ipairs(damage(d:player_fire(), "rival")) do total = total + ev.amount + ev.absorbed end
        t.eq(s.total, total, id)
        t.eq(s.weapon, -1, id)
    end
end

function S.test_prevision_del_rival_y_plan()
    local d = duel({ "fogueo" }, Weapons.revolver, weapon(-1), fill({ "plomo" }, 6, "plomo"))
    t.eq(Preview.current(d, "rival").total, amount("plomo") - 1)
    local plan = Preview.plan({ "plomo", false }, { weapon = weapon(-1) })
    t.eq(plan[1].nominal.total, amount("plomo") - 1)
    t.eq(plan[1].weapon, -1)
    plan = Preview.plan({ "plomo", false }, { damage_mod = -1, damage_mod_name = "punta fina" })
    t.eq(plan[1].nominal.total, amount("plomo") - 1)
end

function S.test_texto_de_la_prevision_y_del_registro()
    local d = duel({ "plomo" }, weapon(-1))
    local p = amount("plomo")
    t.eq(Text.shot_desc(Preview.current(d, "player")),
        "Plomo: " .. (p - 1) .. " de daño (" .. p .. " -1 punta fina)")
    local lines = Text.describe(d:player_fire(), { player = "J", rival = "R" })
    local found = false
    for _, l in ipairs(lines) do
        local s = type(l) == "table" and (l.text or l[1]) or l
        if type(s) == "string" and s:find((p - 1) .. " de daño", 1, true)
            and s:find("(" .. p .. " -1 punta fina)", 1, true) then found = true end
    end
    t.truthy(found, "el registro dice la base y el modificador")
end

function S.test_valor_del_bot_con_el_arma()
    t.eq(Bot.value("plomo", weapon(0)), Bot.value("plomo"))
    t.truthy(Bot.value("plomo", weapon(-1)) < Bot.value("plomo"))
    t.eq(Bot.value("fogueo", weapon(-1)), Bot.value("fogueo"), "sin daño, sin cambio")
    t.eq(Bot.value("plomo", "revolver"), Bot.value("plomo"))
end

return S
