-- Spec 016 tarea 4 (R6; D-185): Cierre a 1 de daño y sus combos Cuenta larga y Traca; el bot lo carga el último.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Bandolier = require("src.rules.bandolier")
local Combos = require("src.rules.combos")
local Cylinder = require("src.rules.cylinder")
local Weapons = require("src.data.weapons")
local BulletData = require("src.data.bullets")
local Text = require("src.ui.text")
local S = {}

local function of_type(events, ty, who)
    local out = {}
    for _, e in ipairs(events) do
        if e.type == ty and (who == nil or e.who == who) then out[#out + 1] = e end
    end
    return out
end
local function combo_ev(events, id)
    for _, e in ipairs(events) do
        if e.type == "combo" and (id == nil or e.combo == id) then return e end
    end
end
-- Jugador con `pw` contra un rival que solo hace clic.
local function duel(pw, bullets, bandolier)
    local p = { name = "P", hp = 100, bullets = bullets, bandolier = bandolier }
    local r = { name = "R", hp = 100, bullets = {} }
    local d = Duel.new(p, r, 1, pw, nil, Weapons.revolver)
    d.first = nil -- sin el primer turno de un solo disparo
    return d
end

function S.test_el_cierre_hace_1_y_conserva_su_recarga_gratis()
    t.eq(BulletData.cierre.damage, 1)
    local d = duel(Weapons.carbine, { "plomo", "cierre" })
    d:player_fire(); d:rival_turn()
    local ev = d:player_fire()
    t.eq(of_type(ev, "damage")[1].amount, 1)
    t.truthy(d.player.free_reload, "última de la fila: recarga gratis")
    d:rival_turn()
    local re = d:player_reload_close(d:player_reload_start())
    t.eq(of_type(re, "reload")[1].free, true)
    t.eq(d.phase, "player", "no pierde el turno")
end

function S.test_con_la_trilladora_el_cierre_sigue_haciendo_1()
    local d = duel(Weapons.gatling, { "cierre", false, false, false, false, false, false, false, "plomo" })
    t.eq(Weapons.gatling.damage_mod, -1)
    t.eq(of_type(d:player_fire(), "damage")[1].amount, 1, "el mínimo de 1 por impacto")
end

-- Traca: Dinamita justo antes del Cierre.
function S.test_la_traca_sale_con_su_pareja_y_no_sin_ella()
    local pair = Cylinder.new({ "dinamita", "cierre", false, false, false, false, false, false }, 8, false)
    local id, j = Combos.find(pair, "dinamita", 1, nil, "carbine")
    t.eq(id, "traca"); t.eq(j, 2)
    local links = Combos.links(pair, nil, "carbine")
    t.eq(#links, 1); t.eq(links[1].combo, "traca")
    local apart = Cylinder.new({ "dinamita", "plomo", "cierre", false, false, false, false, false }, 8, false)
    t.eq((Combos.find(apart, "dinamita", 1, nil, "carbine")), nil)
    local before = Cylinder.new({ "cierre", "dinamita", "plomo", false, false, false, false, false }, 8, false)
    t.eq((Combos.find(before, "dinamita", 2, nil, "carbine")), nil, "el Cierre tiene que ir detrás")
    -- también con el revólver y la Trilladora (circulares)
    local rev = Cylinder.new({ "dinamita", "cierre", false, false, false, false }, 6, true)
    t.eq((Combos.find(rev, "dinamita", 1, nil, "revolver")), "traca")
end

function S.test_la_traca_estalla_al_recargar_y_no_dos_veces()
    local d = duel(Weapons.carbine, { "dinamita", "cierre" })
    local ev = d:player_fire()
    t.truthy(combo_ev(ev, "traca"), "sale el combo")
    t.eq(of_type(ev, "fuse")[1].countdown, true)
    d:rival_turn()
    -- recarga con la mecha aún sin estallar (le quedaba un turno): estalla al recargar
    local hp = d.rival.hp
    local re = d:player_reload_close(d:player_reload_start())
    local burst = of_type(re, "damage")
    t.eq(#burst, 1); t.eq(burst[1].cause, "fuse"); t.eq(burst[1].combo, "traca")
    t.eq(burst[1].amount, BulletData.dinamita.fuse_damage, "su daño normal")
    t.eq(d.rival.hp, hp - BulletData.dinamita.fuse_damage)
    t.eq(#d.player.fuses, 0)
    local lines = table.concat(Text.describe(re, { player = "J", rival = "R" }), "\n")
    t.truthy(lines:find("Traca: tu Dinamita estalla al recargar", 1, true), lines)
end

function S.test_con_mecha_corta_en_la_misma_dinamita_gana_la_mecha_corta()
    local d = duel(Weapons.carbine, { "fuego", "dinamita", "cierre" })
    d:player_fire(); d:rival_turn()
    local ev = d:player_fire()
    t.truthy(combo_ev(ev, "mecha_corta"))
    t.eq(combo_ev(ev, "traca"), nil, "la Traca pierde")
    t.eq(of_type(ev, "fuse")[1].countdown, nil, "no estalla al recargar")
end

function S.test_el_rival_tambien_usa_la_traca()
    local p = { name = "P", hp = 100, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } }
    local r = { name = "R", hp = 100, bullets = { "dinamita", "cierre" } }
    local d = Duel.new(p, r, 1, Weapons.carbine, nil, Weapons.carbine)
    d:player_fire()
    local v = d:visible("rival")
    t.eq(v[1].slot, 1); t.eq(v[1].combo, "traca", "la intención lo anuncia")
    t.truthy(combo_ev(d:rival_turn(), "traca"))
    t.eq(d.rival.fuses[1].countdown, true, "su mecha estalla al recargar")
end

-- Cuenta larga: la recarga gratis del Cierre no reinicia la cuenta de la Plata.
function S.test_cuenta_larga_la_recarga_gratis_conserva_los_disparos()
    local d = duel(Weapons.carbine, { "plomo", "plomo", "cierre" }, { "plomo", "plomo", "cierre", "plata" })
    for _ = 1, 3 do d:player_fire(); d:rival_turn() end
    t.eq(d.player.shots_since_reload, 3)
    local lo = d:player_reload_start()
    for slot = 1, 8 do lo:clear(slot) end
    lo:place(1, "plata")
    local re = d:player_reload_close(lo)
    t.eq(of_type(re, "reload")[1].free, true)
    t.eq(of_type(re, "reload")[1].kept_shots, 3)
    t.eq(d.player.shots_since_reload, 3)
    local ev = d:player_fire()
    t.eq(of_type(ev, "damage")[1].amount, 2 + 3, "la Plata cuenta los 3 de antes")
    local log = Text.describe(re, { player = "J", rival = "R" })
    t.truthy(table.concat(log, "\n"):find("Cuenta larga", 1, true), table.concat(log, "\n"))
end

function S.test_una_recarga_de_pago_vuelve_a_2()
    local d = duel(Weapons.carbine, { "cierre", "plomo", false }, { "cierre", "plomo", "plata" })
    d:player_fire(); d:rival_turn()
    t.eq(d.player.free_reload, false, "el Cierre no era el último: no hay recarga gratis")
    local re = d:player_reload_close(d:player_reload_start())
    t.eq(of_type(re, "reload")[1].free, nil)
    t.eq(d.player.shots_since_reload, 0)
end

function S.test_una_recarga_gratis_de_otra_bala_tampoco_conserva()
    -- el Cierre ya gastado y una recarga en caliente (Trilladora) no conservan: solo la gratis del Cierre
    local d = duel(Weapons.carbine, { "plomo", "cierre" })
    d:player_fire(); d:rival_turn()
    d:player_fire(); d:rival_turn()
    d.player.free_keeps_shots = nil -- sin la marca de la Cuenta larga, la recarga reinicia
    d:player_reload_close(d:player_reload_start())
    t.eq(d.player.shots_since_reload, 0)
end

-- Bot: con armas no circulares el Cierre va el último y, con Dinamita, justo detrás de ella.
function S.test_el_bot_carga_el_cierre_el_ultimo_con_armas_no_circulares()
    local list = Bandolier.new({ "plomo", "cierre", "plomo", "plomo", "fogueo" })
    local carb = Bot.load(list, nil, 8, 1, nil, false, Weapons.carbine)
    local last = 0
    for i = 1, 8 do if carb[i] then last = i end end
    t.eq(carb[last], "cierre")
    local with_tnt = Bot.load(Bandolier.new({ "plomo", "cierre", "dinamita", "plomo", "plomo" }), nil, 8, 1, nil, false, Weapons.carbine)
    last = 0
    for i = 1, 8 do if with_tnt[i] then last = i end end
    t.eq(with_tnt[last], "cierre"); t.eq(with_tnt[last - 1], "dinamita", "Dinamita justo antes: Traca")
    local pair = Bot.load(Bandolier.new({ "cierre", "fuego", "dinamita", "plomo" }), nil, 8, 1, nil, false, Weapons.carbine)
    last = 0
    for i = 1, 8 do if pair[i] then last = i end end
    t.eq(pair[last], "cierre"); t.eq(pair[last - 1], "dinamita"); t.eq(pair[last - 2], "fuego", "no separa Fuego y Dinamita")
    local sg = Bot.load(Bandolier.new({ "plomo", "cierre" }), nil, 2, 1, nil, false, Weapons.shotgun)
    t.eq(sg[2], "cierre", "Recortada: el caño derecho")
end

function S.test_los_textos_de_la_traca_y_el_cierre()
    t.eq(Text.combo_name("traca"), "Traca")
    t.eq(Text.combo_line("traca"), "Traca: estalla al recargar.")
    t.eq(Text.bullet_desc("cierre"), "1 de daño; última de la fila: recargas sin perder el turno")
end

return S
