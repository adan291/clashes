-- Spec 013 R3.1 a R3.8 (tarea 6): combos por arma en las reglas, la intención y el bot (D-141).
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Bandolier = require("src.rules.bandolier")
local Combos = require("src.rules.combos")
local ComboData = require("src.data.combos")
local Weapons = require("src.data.weapons")
local BulletData = require("src.data.bullets")
local S = {}

local EFFECTS = { fuse_turns = true, shield_break = true, pointer_skip = true, burn_turns = true, on_reload = true,
    shield_on_reload = true }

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
-- Jugador con `pw` contra un rival que no hace nada (revólver vacío), o con `rw` y sus balas.
local function duel(pw, bullets, opts)
    opts = opts or {}
    local p = { name = "P", hp = opts.hp or 60, bullets = bullets }
    local r = { name = "R", hp = opts.rhp or 60, bullets = opts.rival or {} }
    local d, ev = Duel.new(p, r, opts.seed or 1, pw, nil, opts.rw or Weapons.revolver)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3; test_primer_turno.lua)
    return d, ev
end
local function rival_duel(rw, rbullets, opts)
    opts = opts or {}
    -- El jugador dispara Plomo: sin escudo que absorba los daños del rival.
    local p = { name = "P", hp = opts.hp or 60, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } }
    local r = { name = "R", hp = opts.rhp or 60, bullets = rbullets }
    return Duel.new(p, r, opts.seed or 1, Weapons.carbine, nil, rw)
end

-- Límite de D-141: por arma, como mucho un combo cambiado y uno propio. Solo se quita un combo que
-- con ese arma ya no podía hacer nada (el Salto de plata con caños sin puntero, D-148).
function S.test_datos_limite_d141()
    for wid in pairs(ComboData.own or {}) do t.truthy(Weapons[wid], "own de un arma que existe: " .. wid) end
    for _, id in ipairs(ComboData.order) do
        for wid in pairs(ComboData[id].weapons or {}) do t.truthy(Weapons[wid], id .. ": arma " .. wid) end
    end
    for _, wid in ipairs(Weapons.order) do
        local changed = 0
        for _, id in ipairs(ComboData.order) do
            local v = ComboData[id].weapons and ComboData[id].weapons[wid]
            if v == false then
                t.eq(ComboData[id].effect, "pointer_skip", wid .. ": solo se quita lo que no podía funcionar")
                t.truthy(Weapons[wid].independent_barrels, wid .. ": quitado sin caños independientes")
            elseif type(v) == "table" then
                changed = changed + 1
            end
        end
        t.truthy(changed <= 1, wid .. ": como mucho un combo cambiado")
        local own = ComboData.own and ComboData.own[wid]
        if own then
            t.eq(type(own), "string", wid .. ": un solo combo propio")
            local in_order = false
            for _, id in ipairs(ComboData.order) do if id == own then in_order = true end end
            t.truthy(not in_order, wid .. ": el propio no es de todas las armas")
            t.truthy(ComboData[own] and ComboData[own].bullet, wid .. ": el propio existe")
        end
    end
    t.eq(ComboData.own.carbine, "cuenta_atras")
    t.eq(Combos.spec("salto_plata", "shotgun"), nil, "Salto de plata quitado en la Recortada")
    t.eq(Combos.spec("cuenta_atras", "revolver"), nil, "la Cuenta atrás solo vale con la Carabina")
    t.eq(Combos.spec("mecha_corta", "gatling").effect, "burn_turns")
    t.eq(Combos.spec("mecha_corta", "gatling").burn_turns, 4)
    t.eq(Combos.spec("mecha_corta", "shotgun").volley_only, true)
    t.eq(Combos.spec("mecha_corta", "revolver").fuse_turns, 1, "el revólver tiene la base")
    t.eq(Combos.spec("mecha_corta", Weapons.carbine).effect, "fuse_turns", "también con la tabla del arma")
end

-- Ningún combo ni variante suma daño: solo efectos de la lista y sin campos de daño.
function S.test_datos_ninguna_variante_suma_dano()
    local function check(name, c)
        if c.effect then t.truthy(EFFECTS[c.effect], name .. ": efecto conocido") end
        for k in pairs(c) do
            t.truthy(not tostring(k):find("damage") and k ~= "extra" and k ~= "bonus", name .. ": sin daño (" .. tostring(k) .. ")")
        end
    end
    for _, id in ipairs(Combos.all()) do
        check(id, ComboData[id])
        for wid, v in pairs(ComboData[id].weapons or {}) do
            if type(v) == "table" then check(id .. "/" .. wid, v) end
        end
    end
end

-- Trilladora: Fuego justo antes de Dinamita en la ráfaga. La quemadura pasa a 4 (no 3 + 4) y la
-- mecha dura lo de siempre. El daño del disparo es el mismo que sin combo.
function S.test_trilladora_mecha_corta_alarga_la_quemadura()
    local d = duel(Weapons.gatling, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    local ev = d:player_fire()
    local c = combo_ev(ev, "mecha_corta")
    t.truthy(c, "sale el combo"); t.eq(c.slot, 2); t.eq(c.neighbor_slot, 1)
    local burns = of_type(ev, "burn")
    t.eq(#burns, 2, "la del Fuego y la del combo")
    t.eq(burns[2].combo, "mecha_corta"); t.eq(burns[2].turns, 4)
    t.eq(burns[2].amount, BulletData.fuego.burn_damage, "la quemadura hace lo de siempre")
    t.eq(d.rival.burn_turns, 4, "se fija en 4, no se suma")
    local fuse = of_type(ev, "fuse")[1]
    t.eq(fuse.turns, BulletData.dinamita.fuse_turns, "no acelera la mecha")
    t.eq(fuse.amount, BulletData.dinamita.fuse_damage)
    local dmg = 0
    for _, e in ipairs(of_type(ev, "damage")) do dmg = dmg + e.amount end
    local base = duel(Weapons.gatling, { "fuego", "plomo", "dinamita", "plomo", "plomo", "plomo" })
    local ev2 = base:player_fire()
    t.eq(combo_ev(ev2), nil, "sin pareja no hay combo")
    local dmg2 = 0
    for _, e in ipairs(of_type(ev2, "damage")) do dmg2 = dmg2 + e.amount end
    t.eq(dmg, dmg2, "el combo no suma daño")
end

function S.test_trilladora_sin_quemadura_no_hay_combo()
    -- La Dinamita de la 1 tiene el Fuego (la 9) detrás, pero el blanco no está quemado.
    local d = duel(Weapons.gatling, { "dinamita", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "fuego" })
    local ev = d:player_fire()
    t.eq(combo_ev(ev), nil)
    t.eq(d.rival.burn_turns, 0)
    t.eq(of_type(ev, "fuse")[1].turns, BulletData.dinamita.fuse_turns)
end

-- Con el blanco ya quemado (Fuego vecino de una ráfaga anterior), la quemadura pasa a 4; con 4 o
-- más no cambia ni sale el combo (no la acorta ni la suma).
function S.test_trilladora_quemadura_se_fija_en_4()
    local d = duel(Weapons.gatling, { "dinamita", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "fuego" })
    d.rival.burn_turns = 1
    local ev = d:player_fire()
    t.truthy(combo_ev(ev, "mecha_corta"))
    t.eq(d.rival.burn_turns, 4, "de 1 a 4, no 1 + 4")
    local e = duel(Weapons.gatling, { "dinamita", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "fuego" })
    e.rival.burn_turns = 4
    t.eq(combo_ev(e:player_fire()), nil, "ya en 4: sin combo")
    t.eq(e.rival.burn_turns, 4)
end

-- Con otra arma (Carabina, sin variante) la Mecha corta sigue acelerando la mecha.
function S.test_mecha_corta_sin_variante_en_la_carabina()
    local d = duel(Weapons.carbine, { "fuego", "dinamita", "plomo" })
    d:player_fire(); d:rival_turn()
    local ev = d:player_fire()
    t.truthy(combo_ev(ev, "mecha_corta"))
    t.eq(of_type(ev, "fuse")[1].turns, ComboData.mecha_corta.fuse_turns)
    t.eq(#of_type(ev, "burn"), 0, "no toca la quemadura")
end

-- Recortada: solo en descarga doble. Por separado, no salta.
function S.test_recortada_mecha_corta_solo_en_descarga_doble()
    local d = duel(Weapons.shotgun, { "fuego", "dinamita" })
    local ev = d:player_fire(2)
    local c = combo_ev(ev, "mecha_corta")
    t.truthy(c, "descarga doble: combo")
    t.eq(of_type(ev, "fuse")[1].turns, ComboData.mecha_corta.fuse_turns)
    local s = duel(Weapons.shotgun, { "fuego", "dinamita" })
    local e1 = s:player_fire_slots({ 1 })
    s:rival_turn()
    local e2 = s:player_fire_slots({ 2 })
    t.eq(combo_ev(e1), nil); t.eq(combo_ev(e2), nil, "caños por separado: sin combo")
    t.eq(of_type(e2, "fuse")[1].turns, BulletData.dinamita.fuse_turns)
    -- Descarga doble eligiendo el orden: la pareja sigue siendo de posición.
    local o = duel(Weapons.shotgun, { "fuego", "dinamita" })
    t.truthy(combo_ev(o:player_fire_slots({ 2, 1 }), "mecha_corta"), "descarga doble en otro orden")
end

-- La Carabina (sin variante) mantiene la pareja aunque se disparen en turnos distintos.
function S.test_recortada_frente_a_otra_arma_por_separado()
    local d = duel(Weapons.carbine, { "fuego", "dinamita", "plomo" })
    d:player_fire(); d:rival_turn()
    t.truthy(combo_ev(d:player_fire(), "mecha_corta"), "en la Carabina sí")
end

-- Salto de plata quitado en la Recortada; en la Carabina sigue.
function S.test_salto_de_plata_quitado_en_la_recortada()
    local d = duel(Weapons.shotgun, { "plata", false })
    local ev = d:player_fire()
    t.eq(combo_ev(ev), nil)
    t.eq(#of_type(ev, "pointer_skip"), 0)
    local c = duel(Weapons.carbine, { "plata", false, false, "plomo" })
    local ev2 = c:player_fire()
    t.truthy(combo_ev(ev2, "salto_plata"))
    t.eq(c.player.cylinder.pointer, 4)
end

-- Cuenta atrás (Carabina): la Dinamita de la última recámara cargada estalla al recargar, una vez.
function S.test_cuenta_atras_estalla_al_recargar_y_no_dos_veces()
    local d = duel(Weapons.carbine, { "plomo", "dinamita" })
    d:player_fire(); d:rival_turn()
    local ev = d:player_fire()
    local c = combo_ev(ev, "cuenta_atras")
    t.truthy(c, "sale el combo"); t.eq(c.slot, 2); t.eq(c.neighbor_slot, nil)
    t.eq(of_type(ev, "fuse")[1].countdown, true)
    t.eq(of_type(ev, "fuse")[1].turns, BulletData.dinamita.fuse_turns, "la mecha no cambia de turnos")
    d:rival_turn()
    t.truthy(d:must_reload(), "fin de la fila")
    local hp = d.rival.hp
    local lo = d:player_reload_start()
    local re = d:player_reload_close(lo)
    local burst = of_type(re, "damage")
    t.eq(#burst, 1); t.eq(burst[1].cause, "fuse"); t.eq(burst[1].combo, "cuenta_atras")
    t.eq(burst[1].amount, BulletData.dinamita.fuse_damage, "su daño normal, sin sumar")
    t.eq(burst[1].target, "rival")
    local ri
    for i, e in ipairs(re) do if e.type == "reload" then ri = i end end
    t.truthy(ri and ri > 1, "estalla antes de cerrar la carga")
    t.eq(d.rival.hp, hp - BulletData.dinamita.fuse_damage)
    t.eq(#d.player.fuses, 0)
    -- Los turnos siguientes ya no estalla.
    local rv = d:rival_turn()
    rv[#rv + 1] = d:player_fire()[1] -- Plomo de la 1
    for _, e in ipairs(d:rival_turn()) do rv[#rv + 1] = e end
    for _, e in ipairs(rv) do t.truthy(not (e.type == "damage" and e.cause == "fuse"), "no dos veces") end
end

function S.test_cuenta_atras_que_estalla_antes_no_hace_nada_mas()
    local d = duel(Weapons.carbine, { "plomo", "dinamita" })
    d:player_fire(); d:rival_turn()
    d:player_fire()
    d.player.fuses[1].turns = 1 -- estalla al empezar el turno siguiente
    local ev = d:rival_turn()
    local exploded = 0
    for _, e in ipairs(ev) do if e.type == "damage" and e.cause == "fuse" then exploded = exploded + 1 end end
    t.eq(exploded, 1, "estalla por sus turnos")
    local re = d:player_reload_close(d:player_reload_start())
    t.eq(#of_type(re, "damage"), 0, "al recargar ya no pasa nada")
end

function S.test_cuenta_atras_solo_en_la_carabina()
    local s = duel(Weapons.shotgun, { "plomo", "dinamita" })
    t.eq(combo_ev(s:player_fire_slots({ 2 })), nil, "Recortada: sin Cuenta atrás")
    local c = duel(Weapons.carbine, { "plomo", "dinamita", "plomo" })
    c:player_fire(); c:rival_turn()
    t.eq(combo_ev(c:player_fire()), nil, "no es la última cargada")
end

function S.test_cuenta_atras_y_la_recarga_que_gana_el_duelo()
    local d = duel(Weapons.carbine, { "plomo", "dinamita" }, { rhp = BulletData.plomo.damage + BulletData.dinamita.fuse_damage })
    d:player_fire(); d:rival_turn()
    d:player_fire(); d:rival_turn()
    local re = d:player_reload_close(d:player_reload_start())
    t.eq(re[#re].type, "win"); t.eq(d.winner, "player")
    t.eq(#of_type(re, "reload"), 0, "el duelo acaba antes de cerrar la carga")
end

-- Los rivales usan los combos de su arma.
function S.test_rival_trilladora_alarga_la_quemadura()
    local d = rival_duel(Weapons.gatling, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    local v = d:visible("rival")
    t.eq(v[2].combo, "mecha_corta", "la intención lo anuncia (su Fuego va antes en la ráfaga)")
    d:player_fire()
    local ev = d:rival_turn()
    t.truthy(combo_ev(ev, "mecha_corta"))
    t.eq(d.player.burn_turns >= 2, true)
    local b = of_type(ev, "burn")
    t.eq(b[#b].combo, "mecha_corta"); t.eq(b[#b].turns, 4)
end

function S.test_rival_carabina_cuenta_atras()
    local d = rival_duel(Weapons.carbine, { "plomo", "dinamita" })
    d:player_fire(); d:rival_turn()
    d:player_fire()
    local v = d:visible("rival")
    t.eq(v[1].slot, 2); t.eq(v[1].combo, "cuenta_atras", "la intención del rival lo anuncia")
    local ev = d:rival_turn()
    t.truthy(combo_ev(ev, "cuenta_atras"))
    d:player_fire()
    local hp = d.player.hp
    local re = d:rival_turn()
    local burst
    for _, e in ipairs(re) do if e.type == "damage" and e.combo == "cuenta_atras" then burst = e end end
    t.truthy(burst, "estalla al recargar el rival"); t.eq(burst.target, "player")
    t.truthy(#of_type(re, "reload", "rival") == 1)
    t.eq(d.player.hp, hp - BulletData.dinamita.fuse_damage)
end

function S.test_rival_recortada_sin_salto_de_plata()
    local d = rival_duel(Weapons.shotgun, { "plata", false })
    t.eq(d:visible("rival")[1].combo, nil)
    d:player_fire()
    t.eq(combo_ev(d:rival_turn()), nil)
end

-- Intención del jugador: solo los combos que valen con su arma.
function S.test_intencion_del_jugador_por_arma()
    local s = duel(Weapons.shotgun, { "fuego", "dinamita" })
    local v = s:visible("player")
    t.eq(v[2].combo, "mecha_corta", "con los dos caños cargados se pueden descargar juntos")
    s:player_fire_slots({ 1 }); s:rival_turn()
    t.eq(s:visible("player")[1].combo, nil, "con un caño ya no")
    local c = duel(Weapons.carbine, { "plomo", "dinamita" })
    t.eq(c:visible("player")[2].combo, "cuenta_atras")
    local r = duel(Weapons.revolver, { "plomo", "dinamita", false, false, false, false })
    for _, e in ipairs(r:visible("player")) do t.truthy(e.combo ~= "cuenta_atras") end
    local g = duel(Weapons.gatling, { "dinamita", "plomo", "plomo", "plomo", "plomo", "fuego" })
    t.eq(g:visible("player")[1].combo, nil, "Trilladora sin quemadura: sin combo")
    local g2 = duel(Weapons.gatling, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    t.eq(g2:visible("player")[2].combo, "mecha_corta")
end

-- Carga del bot con el arma.
function S.test_bot_carga_por_arma()
    local list = { "dinamita", "plomo", "plomo", "punta_hueca" }
    local carb = Bot.load(Bandolier.new(list), nil, 8, 1, nil, false, Weapons.carbine)
    local last = 0
    for i = 1, 8 do if carb[i] then last = i end end
    t.eq(carb[last], "dinamita", "Carabina: Dinamita en la última cargada")
    local plain = Bot.load(Bandolier.new(list), nil, 8, 1, nil, false)
    t.eq(plain[4] == "dinamita", false, "sin arma no la mueve")
    local pair = Bot.load(Bandolier.new({ "dinamita", "fuego", "plomo", "plomo" }), nil, 8, 1, nil, false, "carbine")
    local lp = 0
    for i = 1, 8 do if pair[i] then lp = i end end
    t.eq(pair[lp], "dinamita"); t.eq(pair[lp - 1], "fuego", "con su Fuego delante")
    local gat = Bot.load(Bandolier.new({ "dinamita", "fuego", "plomo", "plomo", "plomo", "plomo" }), nil, 6, 3, nil, true, "gatling")
    local ok = false
    for i = 1, 6 do
        if gat[i] == "dinamita" and gat[(i - 2) % 6 + 1] == "fuego" then ok = true end
    end
    t.truthy(ok, "Trilladora: junta Fuego y Dinamita")
    local sg = Bot.load(Bandolier.new({ "plata", "plomo" }), nil, 2, 1, nil, false, "shotgun")
    t.eq(#sg, 2)
end

-- Determinismo: la misma semilla da la misma partida con cada arma.
function S.test_determinismo_por_arma()
    for _, wid in ipairs({ "carbine", "gatling", "shotgun", "revolver" }) do
        for seed = 1, 6 do
            local a = Bot.play_run("chico", seed, false, wid)
            local b = Bot.play_run("chico", seed, false, wid)
            t.eq(a.duels_won, b.duels_won, wid .. " " .. seed)
            t.eq(a.damage_dealt, b.damage_dealt, wid .. " " .. seed)
            t.eq(a.player_turns, b.player_turns, wid .. " " .. seed)
            for _, id in ipairs(Combos.all()) do
                t.eq(a.combos[id].player, b.combos[id].player, wid .. " " .. id)
                t.eq(a.combos[id].rival, b.combos[id].rival, wid .. " " .. id)
            end
        end
    end
end

-- Dos tiempos (Spec 018 R2, D-210): Fogueo en el último caño cargado de la Recortada; al recargar, escudo.
function S.test_dos_tiempos_datos_y_efecto()
    local Effects = require("src.rules.effects")
    t.eq(ComboData.own.shotgun, "dos_tiempos")
    local c = Combos.spec("dos_tiempos", "shotgun")
    t.eq(c.effect, "shield_on_reload"); t.eq(c.bullet, "fogueo"); t.eq(c.position, "last_loaded"); t.eq(c.amount, 1)
    t.eq(Combos.spec("dos_tiempos", "revolver"), nil, "solo con la Recortada")
    t.eq(Combos.spec("dos_tiempos", "carbine"), nil)
    t.eq(Effects.combo_catalog.shield_on_reload.moment, "resolve")
    t.eq(Effects.combo_catalog.shield_on_reload.fields[1], "amount")
    -- Cobra una sola vez y solo si hay escudo pendiente.
    local f = { side = "player", shield = 2, reload_shield = { amount = 4, combo = "dos_tiempos" } }
    local ev = Effects.take_reload_shield(f)
    t.eq(ev.type, "shield"); t.eq(ev.target, "player"); t.eq(ev.amount, 4); t.eq(ev.combo, "dos_tiempos"); t.eq(ev.reload, true)
    t.eq(f.shield, 6); t.eq(f.reload_shield, nil)
    t.eq(Effects.take_reload_shield(f), nil, "una vez por recarga")
    t.eq(Effects.take_reload_shield({ side = "rival", shield = 0 }), nil, "sin combo no hay nada")
end

function S.test_dos_tiempos_da_escudo_al_recargar_una_vez()
    local d = duel(Weapons.shotgun, { "plomo", "fogueo" })
    local ev = d:player_fire(2)
    local c = combo_ev(ev, "dos_tiempos")
    t.truthy(c, "sale el combo al disparar el Fogueo del último caño")
    t.eq(c.slot, 2); t.eq(c.neighbor_slot, nil)
    t.eq(d.player.reload_shield.amount, 1, "queda pendiente")
    d:rival_turn()
    t.eq(d.player.shield, 0, "el escudo del Fogueo ya se perdió al empezar tu turno")
    local re = d:player_reload_close(d:player_reload_start())
    local sh = of_type(re, "shield")
    t.eq(#sh, 1, "un solo escudo")
    t.eq(sh[1].amount, 1); t.eq(sh[1].combo, "dos_tiempos"); t.eq(sh[1].target, "player"); t.eq(sh[1].reload, true)
    local ri, si
    for i, e in ipairs(re) do
        if e.type == "reload" then ri = i end
        if e.type == "shield" then si = i end
    end
    t.truthy(ri and si and ri < si, "el escudo llega con el cierre de la recarga")
    t.eq(d.player.shield, 1); t.eq(d.player.reload_shield, nil)
    -- Sin volver a disparar el Fogueo del último caño, la siguiente recarga no da nada.
    d:rival_turn()
    d:player_fire_slots({ 1 }); d:rival_turn()
    d:player_fire_slots({ 2 }) -- el Fogueo, otra vez
    d:rival_turn()
    local again = d:player_reload_close(d:player_reload_start())
    t.eq(#of_type(again, "shield"), 1, "el Fogueo disparado otra vez da su escudo otra vez")
end

function S.test_dos_tiempos_no_da_nada_sin_el_fogueo_disparado_en_el_ultimo_cano()
    local a = duel(Weapons.shotgun, { "fogueo", "plomo" })
    t.eq(combo_ev(a:player_fire(2), "dos_tiempos"), nil, "el Fogueo en el primer caño no vale")
    a:rival_turn()
    t.eq(#of_type(a:player_reload_close(a:player_reload_start()), "shield"), 0)
    local b = duel(Weapons.shotgun, { "plomo", "fogueo" })
    b:player_fire_slots({ 1 }); b:rival_turn()
    t.eq(#of_type(b:player_reload_close(b:player_reload_start()), "shield"), 0, "recargar sin disparar el Fogueo no da escudo")
    local single = duel(Weapons.shotgun, { "fogueo", false })
    t.truthy(combo_ev(single:player_fire_slots({ 1 }), "dos_tiempos"), "con un solo caño cargado, ese es el último")
    for _, w in ipairs({ "revolver", "carbine", "gatling" }) do
        local o = duel(Weapons[w], { "fogueo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "fogueo", "plomo" })
        for _, e in ipairs(o:player_fire()) do t.truthy(not (e.type == "combo" and e.combo == "dos_tiempos"), w) end
    end
end

function S.test_fogueo_escudo_segun_descarga()
    local d = duel(Weapons.shotgun, { "plomo", "fogueo" })
    local sh = of_type(d:player_fire(2), "shield")
    t.eq(sh[1].parts.base, 1)
    t.eq(d.player.shield, 1)
    local first = duel(Weapons.shotgun, { "fogueo", "plomo" })
    first:player_fire(2)
    t.eq(first.player.shield, 1)
    t.eq(first.player.reload_shield, nil)
    local single = duel(Weapons.shotgun, { "plomo", "fogueo" })
    single:player_fire_slots({ 2 })
    t.eq(single.player.shield, 6)
    t.eq(single.player.reload_shield.amount, 1)
end

function S.test_dos_tiempos_no_suma_dano()
    local d = duel(Weapons.shotgun, { "plomo", "fogueo" })
    d:player_fire(2); d:rival_turn()
    local hp = d.rival.hp
    local re = d:player_reload_close(d:player_reload_start())
    t.eq(#of_type(re, "damage"), 0)
    t.eq(d.rival.hp, hp)
end

function S.test_intencion_del_jugador_anuncia_dos_tiempos()
    local s = duel(Weapons.shotgun, { "plomo", "fogueo" })
    local v = s:visible("player")
    t.eq(v[1].combo, nil); t.eq(v[2].combo, "dos_tiempos")
end

function S.test_rival_recortada_dos_tiempos()
    local d = rival_duel(Weapons.shotgun, { "plomo", "fogueo" })
    t.eq(d:visible("rival")[2].combo, "dos_tiempos", "la intención del rival lo anuncia")
    local combo, shield
    for _ = 1, 6 do
        d:player_fire()
        local ev = d:rival_turn()
        combo = combo or combo_ev(ev, "dos_tiempos")
        for _, e in ipairs(ev) do if e.type == "shield" and e.reload then shield = e end end
        if shield then break end
    end
    t.truthy(combo, "el rival dispara su Fogueo del último caño")
    t.truthy(shield, "y al recargar gana el escudo")
    t.eq(shield.target, "rival"); t.eq(shield.amount, 1); t.eq(shield.combo, "dos_tiempos")
end
-- El rival con la Recortada descarga todos sus caños cargados en un turno, como el jugador con "ambos"
-- (Spec 018, D-215); con uno solo cargado dispara ese.
function S.test_rival_recortada_descarga_los_dos_canos()
    local d = rival_duel(Weapons.shotgun, { "plomo", "plomo" })
    t.eq(d.rival_weapon.can_fire_all, true)
    t.eq(d:rival_volley(), 2)
    d:player_fire()
    local ev = d:rival_turn()
    local fires = of_type(ev, "fire", "rival")
    t.eq(#fires, 2, "los dos caños en el mismo turno")
    t.eq(fires[1].slot, 1); t.eq(fires[2].slot, 2)
    t.eq(fires[1].volley_of, 2)
    t.eq(d.rival.cylinder:live_count(), 0)
    t.eq(d:rival_volley(), 1, "sin caños cargados, el del arma")
    -- Los dos golpes, sumados.
    t.eq(d.player.hp, 60 - 2 * (BulletData.plomo.effects[1].amount + (Weapons.shotgun.damage_mod or 0)))
    -- El turno siguiente recarga.
    d:player_fire()
    local re = d:rival_turn()
    t.eq(#of_type(re, "reload", "rival"), 1)
end

function S.test_rival_recortada_con_un_cano_dispara_ese()
    local d = rival_duel(Weapons.shotgun, { "plomo", false })
    t.eq(d:rival_volley(), 1)
    d:player_fire()
    local fires = of_type(d:rival_turn(), "fire", "rival")
    t.eq(#fires, 1)
    t.eq(fires[1].volley_of, nil)
end

function S.test_la_intencion_del_rival_con_recortada_son_los_dos_canos_y_su_mecha_corta()
    local d = rival_duel(Weapons.shotgun, { "fuego", "dinamita" })
    local v = d:visible("rival")
    t.eq(v[1].slot, 1); t.eq(v[2].slot, 2)
    t.eq(v[2].combo, "mecha_corta", "descargados juntos hay Mecha corta")
    d:player_fire()
    local ev = d:rival_turn()
    t.truthy(combo_ev(ev, "mecha_corta"), "y sale al disparar")
    -- Otras armas: el rival sigue disparando lo suyo.
    local c = rival_duel(Weapons.carbine, { "plomo", "plomo", "plomo" })
    t.eq(c:rival_volley(), 1)
    local g = rival_duel(Weapons.gatling, { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" })
    t.eq(g:rival_volley(), Weapons.gatling.shots_per_fire)
end
return S
