-- Juana Desastre (D-074; Spec 016 R7, D-186): su Plomo también le da Barril +1 (escudo que dura entre
-- turnos y se pierde al recargar) y su Fogueo también hace 1 de daño.
-- El Predicador queda fuera de la selección (bloqueado) pero sigue en la simulación.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Effects = require("src.rules.effects")
local Combos = require("src.rules.combos")
local Opponents = require("src.rules.opponents")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Townsfolk = require("src.data.townsfolk")
local Weapons = require("src.data.weapons")
local Text = require("src.ui.text")
local S = {}

local J = Characters.juana
local PAIRS = J.trait.pairs
local EMPTY = { false, false, false, false, false, false }

local function fighters(target_shield)
    local shooter = { side = "player", trait = "cross_rounds", hp = J.hp, max_hp = J.hp, shield = 0, next_bonus = 0 }
    local target = { side = "rival", hp = 24, max_hp = 24, shield = target_shield or 0, next_bonus = 0 }
    return shooter, target
end

local function count(events, kind, trait)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == kind and (not trait or ev.trait == trait) then n = n + 1 end
    end
    return n
end

local function of_type(events, ty)
    local out = {}
    for _, e in ipairs(events) do if e.type == ty then out[#out + 1] = e end end
    return out
end

-- Juana (jugador) contra un rival con las balas dadas (EMPTY: solo hace clic); salud de sobra.
local function duel(bullets, rival_bullets, weapon)
    local d = Duel.new({ name = "J", hp = 1000, bullets = bullets, trait = J.trait },
        { name = "R", hp = 1000, bullets = rival_bullets or EMPTY }, 1, weapon)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

function S.test_los_datos_de_juana()
    t.eq(PAIRS.plomo.barrel, 1); t.eq(PAIRS.plomo.shield, nil, "el Plomo ya no da escudo normal")
    t.eq(PAIRS.fogueo.damage, 1); t.eq(PAIRS.fogueo.shield, nil)
end

function S.test_plomo_da_dano_y_barril()
    local p, r = fighters()
    local events = Duel.resolve_shot(p, r, "plomo", 1, 0)
    t.eq(r.hp, 24 - 3, "el Plomo hace su daño")
    t.eq(p.barrel, PAIRS.plomo.barrel, "y le da Barril +1")
    t.eq(p.shield, 0, "sin escudo normal")
    t.eq(count(events, "trait", "cross_rounds"), 1)
    t.eq(count(events, "barrel"), 1)
    t.eq(count(events, "shield"), 0)
    t.eq(of_type(events, "barrel")[1].total, 1)
end

function S.test_el_barril_se_suma_sin_tope()
    local p, r = fighters()
    r.hp, r.max_hp = 1000, 1000
    for n = 1, 12 do Duel.resolve_shot(p, r, "plomo", 1, 0) end
    t.eq(p.barrel, 12)
end

function S.test_fogueo_da_escudo_y_dano()
    local p, r = fighters()
    local events = Duel.resolve_shot(p, r, "fogueo", 2, 0)
    t.eq(p.shield, 6, "el Fogueo da su escudo normal")
    t.eq(p.barrel or 0, 0, "y no da Barril")
    t.eq(r.hp, 24 - PAIRS.fogueo.damage, "y hace 1 de daño")
    t.eq(count(events, "trait", "cross_rounds"), 1)
    t.eq(count(events, "damage"), 1)
end

function S.test_dano_del_fogueo_lo_para_el_escudo_del_rival()
    local p, r = fighters(4)
    Duel.resolve_shot(p, r, "fogueo", 1, 0)
    t.eq(r.hp, 24, "sin daño a la salud")
    t.eq(r.shield, 4 - PAIRS.fogueo.damage)
end

function S.test_el_dano_extra_del_fogueo_no_recibe_rebote_ni_saloon_ni_mejora()
    local p, r = fighters()
    p.next_bonus = 4
    p.upgrades = { fogueo = 1 }
    p.bonus = { bullet_id = "fogueo", amount = 3 }
    local events = Duel.resolve_shot(p, r, "fogueo", 1, 0)
    t.eq(r.hp, 24 - 1, "solo 1 de daño")
    t.eq(of_type(events, "shield")[1].amount, 6 + 1 + 3, "la mejora y el Saloon van al escudo del Fogueo")
end

function S.test_otras_balas_y_otros_personajes_no_cambian()
    local p, r = fighters()
    local events = Duel.resolve_shot(p, r, "rebote", 1, 0)
    t.eq(count(events, "trait", "cross_rounds"), 0)
    t.eq(p.shield, 0); t.eq(p.barrel or 0, 0)
    local q, s = fighters()
    q.trait = nil
    Duel.resolve_shot(q, s, "plomo", 1, 0)
    t.eq(q.barrel or 0, 0, "sin el rasgo, el Plomo no da Barril")
end

function S.test_no_dispara_el_extra_si_el_rival_ya_cayo()
    local p, r = fighters()
    r.hp = 0
    local events = Duel.resolve_shot(p, r, "fogueo", 1, 0)
    t.eq(count(events, "damage"), 0)
end

-- El Barril es escudo: el normal absorbe antes y la Esquiva va antes que los dos (R7.4).
function S.test_el_escudo_normal_absorbe_antes_que_el_barril()
    local target = { side = "player", hp = 20, shield = 2, barrel = 3 }
    local ev = Effects.deal_damage(target, 4)
    t.eq(ev.absorbed, 4); t.eq(ev.barrel_absorbed, 2); t.eq(ev.amount, 0)
    t.eq(target.shield, 0); t.eq(target.barrel, 1)
    local ev2 = Effects.deal_damage(target, 3)
    t.eq(ev2.absorbed, 1); t.eq(ev2.barrel_absorbed, 1); t.eq(ev2.amount, 2)
    t.eq(target.barrel, 0); t.eq(target.hp, 18)
    local ev3 = Effects.deal_damage({ side = "player", hp = 20, shield = 0, barrel = 0 }, 2)
    t.eq(ev3.barrel_absorbed, nil)
end

function S.test_la_esquiva_va_antes_que_el_barril()
    local target = { side = "player", hp = 20, shield = 1, barrel = 3, dodge = true }
    local ev = Effects.deal_damage(target, 4)
    t.eq(ev.dodged, 4); t.eq(ev.amount, 0); t.eq(ev.absorbed, 0)
    t.eq(target.shield, 1); t.eq(target.barrel, 3, "ni el escudo ni el Barril se tocan")
end

function S.test_el_barril_pasa_el_inicio_de_turno_y_el_escudo_normal_no()
    local d = duel({ "plomo", "fogueo", "plomo", false, false, "fogueo" })
    d:player_fire(); d:rival_turn()
    t.eq(d.player.barrel, 1, "el Barril pasa el inicio de su turno")
    d:player_fire()
    t.eq(d.player.shield, 6)
    local ev = d:rival_turn()
    t.eq(d.player.shield, 0, "el escudo normal se pierde al empezar su turno")
    t.eq(d.player.barrel, 1, "el Barril no")
    t.eq(#of_type(ev, "shield_lost"), 1)
end

function S.test_el_barril_absorbe_quemadura_y_mecha()
    local d = duel({ "plomo", "plomo", false, false, false, "fogueo" })
    d:player_fire()
    d.player.barrel = 3
    d.player.burn_turns = 1
    local ev = d:rival_turn()
    local burn
    for _, e in ipairs(ev) do if e.type == "damage" and e.cause == "burn" then burn = e end end
    t.truthy(burn, "quemadura")
    t.eq(burn.barrel_absorbed, 2, "la quemadura (2) la para el Barril")
    t.eq(d.player.barrel, 1)
    d:player_fire()
    d.rival.fuses = { { turns = 1, damage = 5 } }
    local ev2 = d:rival_turn()
    local fuse
    for _, e in ipairs(ev2) do if e.type == "damage" and e.cause == "fuse" then fuse = e end end
    t.truthy(fuse, "mecha")
    t.eq(fuse.barrel_absorbed, 2, "el Plomo de este turno le dio otro Barril"); t.eq(fuse.amount, 3)
    t.eq(d.player.barrel, 0)
end

function S.test_el_barril_cuenta_como_escudo_para_la_punta_hueca_y_el_nudo()
    local p, r = fighters()
    r.barrel = 3
    local ev = Duel.resolve_shot(p, r, "punta_hueca", 1, 0)
    t.eq(of_type(ev, "damage")[1].parts.shielded, true, "tiene escudo: hace la base de escudo")
    t.eq(r.barrel, 1)
    -- Nudo: Lazo justo antes de la Punta hueca pone a 0 escudo y Barril
    local d = Duel.new({ name = "J", hp = 1000, bullets = { "lazo", "punta_hueca", false, false, false, "fogueo" } },
        { name = "R", hp = 1000, bullets = EMPTY, trait = J.trait }, 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    d:player_fire(); d:rival_turn()
    d.rival.barrel = 4; d.rival.shield = 2
    local ev2 = d:player_fire()
    t.truthy(#of_type(ev2, "shield_break") == 1, "Nudo")
    t.eq(of_type(ev2, "shield_break")[1].amount, 6, "escudo + Barril")
    t.eq(d.rival.barrel, 0); t.eq(d.rival.shield, 0)
end

function S.test_el_barril_se_pierde_al_recargar()
    local d = duel({ "plomo", "plomo", "plomo", false, false, "fogueo" })
    d:player_fire(); d:rival_turn()
    d:player_fire(); d:rival_turn()
    t.eq(d.player.barrel, 2)
    local re = d:player_reload_close(d:player_reload_start())
    t.eq(of_type(re, "barrel_lost")[1].amount, 2)
    t.eq(of_type(re, "barrel_lost")[1].target, "player")
    t.eq(d.player.barrel, 0)
    d:rival_turn()
    t.eq(#of_type(d:player_fire(), "barrel"), 1, "vuelve a empezar")
    t.eq(d.player.barrel, 1)
end

function S.test_el_barril_se_pierde_tambien_en_la_recarga_en_caliente()
    local d = duel({ "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }, nil, Weapons.gatling)
    d.turn = 2
    d:player_fire()
    d:rival_turn()
    t.truthy(d.player.barrel >= 3, "tres impactos de ráfaga: Barril " .. d.player.barrel)
    t.eq(d.player.hot, true)
    local re = d:player_reload_close(d:player_reload_start())
    t.eq(of_type(re, "reload")[1].hot, true)
    t.truthy(#of_type(re, "barrel_lost") == 1)
    t.eq(d.player.barrel, 0)
end

function S.test_el_aviso_del_boton_de_recarga()
    local d = duel({ "plomo", "plomo", false, false, false, "fogueo" })
    d:player_fire(); d:rival_turn()
    t.eq(d.player.barrel, 1)
    t.eq(Text.reload_button(d:reload_cost()), "[R] Recargar (pierdes el turno y el Barril)")
    local plain = duel({ "plomo", "plomo", false, false, false, "fogueo" })
    plain.player.trait, plain.player.trait_def = nil, nil
    t.eq(Text.reload_button(plain:reload_cost()), "[R] Recargar (pierdes el turno)")
    t.eq(Text.reload_button({ hot = true, barrel = 2 }), "[R] Recargar (usa este turno; pierdes el Barril)")
    t.eq(Text.reload_button({ free = "cierre", barrel = 2 }), "[R] Recargar (sigue tu turno; pierdes el Barril)")
end

function S.test_una_foto_de_juana_usa_la_misma_regla()
    local photo
    for _, p in ipairs(Townsfolk) do if p.character == "juana" then photo = p break end end
    t.truthy(photo, "hay un pistolero del pueblo de Juana")
    local def = Opponents.definition(Opponents.from_photo(photo))
    local d = Duel.new({ name = "J", hp = 1000, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } }, def, 1)
    d.rival.cylinder.pointer = 1
    t.eq(d.rival.trait, "cross_rounds")
    local before = d.rival.barrel
    t.eq(before, 0)
    d.rival.cylinder:set(1, "plomo")
    d:player_fire()
    local ev = d:rival_turn()
    t.truthy(#of_type(ev, "barrel") >= 1, "el rival de Juana gana Barril")
    t.eq(d.rival.barrel, 1)
end

function S.test_el_registro_explica_el_extra()
    local p, r = fighters()
    local events = { { type = "fire", who = "player", slot = 1, bullet = "plomo" } }
    for _, ev in ipairs(Duel.resolve_shot(p, r, "plomo", 1, 0)) do events[#events + 1] = ev end
    local lines = Text.describe(events, { player = "Juana Desastre", rival = "El Forastero" })
    local all = table.concat(lines, " ")
    t.truthy(all:find("Barril +1 (1)", 1, true), all)
    t.truthy(all:find("(Desastre)", 1, true), all)
    -- la pérdida al recargar y el Barril que para un golpe
    local lost = Text.describe({ { type = "barrel_lost", target = "player", amount = 3 } }, { player = "Juana Desastre", rival = "El Forastero" })
    t.eq(lost[1], "Pierdes el Barril (3) al recargar.")
    local lost_rival = Text.describe({ { type = "barrel_lost", target = "rival", amount = 2 } }, { player = "Juana Desastre", rival = "El Forastero" })
    t.eq(lost_rival[1], "El Forastero pierde el Barril (2) al recargar.")
end

function S.test_el_bot_de_juana_no_cambia_su_regla_de_recarga()
    local d = duel({ "plomo", "plomo", "plomo", false, false, "fogueo" })
    d:player_fire(); d:rival_turn()
    t.eq(Bot.want_reload(d), false, "no recarga por tener Barril")
end

function S.test_seleccion_dos_chicos_dos_chicas_y_predicador_bloqueado()
    t.eq(table.concat(Characters.order, ","), "chico,tahur,viuda,juana")
    t.eq(table.concat(Characters.locked, ","), "predicador")
    local in_sim = false
    for _, id in ipairs(Characters.sim_order) do if id == "predicador" then in_sim = true end end
    t.truthy(in_sim, "El Predicador sigue en la simulación")
end

return S
