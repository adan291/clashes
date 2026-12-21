-- Spec 012 R3.1 a R3.4, R3.6 y R3.7 (tarea 7): combos por posición en las reglas.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Combos = require("src.rules.combos")
local ComboData = require("src.data.combos")
local Cylinder = require("src.rules.cylinder")
local Weapons = require("src.data.weapons")
local BulletData = require("src.data.bullets")

local S = {}

local function def(bullets, hp, extra)
    local d = { name = "P", hp = hp or 50, bullets = bullets }
    for k, v in pairs(extra or {}) do d[k] = v end
    return d
end

local EMPTY = { false, false, false, false, false, false }

local function serial(v)
    if type(v) ~= "table" then return tostring(v) end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local out = {}
    for _, k in ipairs(keys) do
        local val = v[k]
        if val == nil then val = v[tonumber(k)] end
        out[#out + 1] = k .. "=" .. serial(val)
    end
    return "{" .. table.concat(out, ",") .. "}"
end

local function find(events, pred)
    for i, ev in ipairs(events) do
        if pred(ev) then return ev, i end
    end
end

local function of_type(events, ty)
    local list = {}
    for _, ev in ipairs(events) do
        if ev.type == ty then list[#list + 1] = ev end
    end
    return list
end

-- Duelo con revólver cuyo giro inicial deja el puntero del jugador en `start`.
local function duel_from(start, pbullets, rbullets, pextra)
    for seed = 1, 500 do
        local d = Duel.new(def(pbullets, 50, pextra), def(rbullets or EMPTY, 99), seed)
        if d.player.cylinder.pointer == start then return d end
    end
    error("ninguna semilla deja el puntero en " .. start)
end

-- Dispara el jugador (con el turno del rival en medio) hasta que dispara la recámara `slot`.
-- before: función opcional que se llama antes de cada disparo. Devuelve los eventos de ese disparo.
local function fire_until(d, slot, before)
    for _ = 1, 12 do
        local at = d.player.cylinder.pointer
        if before then before(d) end
        local events = d:player_fire()
        if at == slot then return events end
        if d.phase == "rival" then d:rival_turn() end
    end
    error("no llegó a disparar la recámara " .. slot)
end

function S.test_datos_de_los_combos()
    t.eq(serial(ComboData.order), "{1=mecha_corta,2=nudo,3=salto_plata,4=traca}")
    t.eq(ComboData.mecha_corta.bullet, "dinamita")
    t.eq(ComboData.mecha_corta.neighbor, "fuego")
    t.eq(ComboData.mecha_corta.side, "before")
    t.eq(ComboData.mecha_corta.fuse_turns, 1)
    t.eq(ComboData.nudo.bullet, "punta_hueca")
    t.eq(ComboData.nudo.neighbor, "lazo")
    t.eq(ComboData.nudo.side, "before")
    t.eq(ComboData.salto_plata.bullet, "plata")
    t.eq(ComboData.salto_plata.hollow, true)
    t.eq(ComboData.salto_plata.side, "after")
    t.eq(ComboData.traca.bullet, "dinamita") -- Spec 016 R6.2 (D-185)
    t.eq(ComboData.traca.neighbor, "cierre")
    t.eq(ComboData.traca.side, "after")
    t.eq(ComboData.traca.effect, "on_reload")
end

function S.test_vecindad_circular_fila_y_dos_canos()
    local rev = Cylinder.new(nil, 6, true)
    t.eq(Combos.neighbor(rev, 1, "before"), 6, "revólver: la 1 tiene a la 6 detrás")
    t.eq(Combos.neighbor(rev, 6, "after"), 1, "revólver: tras la 6, la 1")
    t.eq(Combos.neighbor(rev, 3, "before"), 2)
    t.eq(Combos.neighbor(rev, 3, "after"), 4)
    local gat = Cylinder.new(nil, 9, true)
    t.eq(Combos.neighbor(gat, 1, "before"), 9, "Trilladora circular")
    local carb = Cylinder.new(nil, 8, false)
    t.eq(Combos.neighbor(carb, 1, "before"), nil, "Carabina: la 1 no tiene a nadie")
    t.eq(Combos.neighbor(carb, 8, "after"), nil, "Carabina: tras la 8, nadie")
    t.eq(Combos.neighbor(carb, 5, "before"), 4)
    local sg = Cylinder.new(nil, 2, false)
    t.eq(Combos.neighbor(sg, 2, "before"), 1, "Recortada: el izquierdo va antes que el derecho")
    t.eq(Combos.neighbor(sg, 1, "before"), nil)
    t.eq(Combos.neighbor(sg, 2, "after"), nil)
end

function S.test_mecha_corta_con_los_6_giros_iniciales()
    local load = { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }
    for start = 1, 6 do
        local d = duel_from(start, load)
        local events = fire_until(d, 2)
        local combo, ci = find(events, function(ev) return ev.type == "combo" end)
        t.truthy(combo, "combo con el giro " .. start)
        t.eq(combo.who, "player")
        t.eq(combo.combo, "mecha_corta")
        t.eq(combo.slot, 2)
        t.eq(combo.neighbor_slot, 1)
        local _, fi = find(events, function(ev) return ev.type == "fire" end)
        t.eq(ci, fi + 1, "combo justo tras el fire")
        local fuse = find(events, function(ev) return ev.type == "fuse" end)
        t.eq(fuse.turns, 1, "mecha de 1 turno")
        t.eq(d.player.fuses[#d.player.fuses].turns, 1)
    end
end

function S.test_mecha_corta_estalla_en_el_siguiente_turno_propio()
    local d = duel_from(2, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    d:player_fire()
    local hp = d.rival.hp
    local events = d:rival_turn()
    local boom = find(events, function(ev) return ev.type == "damage" and ev.cause == "fuse" end)
    t.truthy(boom, "la mecha estalla al empezar el turno siguiente del jugador")
    t.eq(boom.amount, BulletData.dinamita.fuse_damage)
    t.eq(d.rival.hp, hp - BulletData.dinamita.fuse_damage)
    t.eq(#d.player.fuses, 0)
end

function S.test_sin_fuego_antes_la_mecha_dura_lo_normal()
    local d = duel_from(2, { "plomo", "dinamita", "fuego", "plomo", "plomo", "plomo" })
    local events = d:player_fire()
    t.eq(find(events, function(ev) return ev.type == "combo" end), nil, "Fuego después no cuenta")
    t.eq(find(events, function(ev) return ev.type == "fuse" end).turns, BulletData.dinamita.fuse_turns)
end

function S.test_mecha_corta_con_el_fuego_gastado()
    local d = duel_from(2, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    d.player.cylinder:spend(1)
    local events = d:player_fire()
    local combo = find(events, function(ev) return ev.type == "combo" end)
    t.truthy(combo, "la vecina gastada cuenta")
    t.eq(combo.neighbor_slot, 1)
    t.eq(find(events, function(ev) return ev.type == "fuse" end).turns, 1)
end

function S.test_recamara_1_del_revolver_tiene_a_la_6_y_la_de_la_carabina_a_nadie()
    local load = { "dinamita", "plomo", "plomo", "plomo", "plomo", "fuego" }
    local d = duel_from(1, load)
    local combo = find(d:player_fire(), function(ev) return ev.type == "combo" end)
    t.truthy(combo, "revólver: Fuego en la 6 antes de Dinamita en la 1")
    t.eq(combo.neighbor_slot, 6)

    local carb = Weapons.carbine
    local d2 = Duel.new(def({ "dinamita", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "fuego" }),
        def({ false, false, false, false, false, false, false, false }, 99), 1, carb)
    t.eq(d2.player.cylinder.pointer, 1)
    local events = d2:player_fire()
    t.eq(find(events, function(ev) return ev.type == "combo" end), nil, "Carabina: la 1 no tiene a nadie detrás")
    t.eq(find(events, function(ev) return ev.type == "fuse" end).turns, BulletData.dinamita.fuse_turns)
end

function S.test_mecha_corta_en_los_dos_canos()
    local d = Duel.new(def({ "fuego", "dinamita" }), def({ false, false }, 99), 1, Weapons.shotgun)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
    local events = d:player_fire_slots({ 1, 2 })
    local combo = find(events, function(ev) return ev.type == "combo" end)
    t.truthy(combo, "el caño izquierdo va justo antes del derecho")
    t.eq(combo.slot, 2)
    t.eq(combo.neighbor_slot, 1)
end

function S.test_nudo_con_los_6_giros_iniciales()
    local load = { "lazo", "punta_hueca", "plomo", "plomo", "plomo", "plomo" }
    for start = 1, 6 do
        local d = duel_from(start, load)
        local events = fire_until(d, 2, function(x) x.rival.shield = 3 end)
        local combo, ci = find(events, function(ev) return ev.type == "combo" end)
        t.truthy(combo, "combo con el giro " .. start)
        t.eq(combo.combo, "nudo")
        t.eq(combo.neighbor_slot, 1)
        local brk, bi = find(events, function(ev) return ev.type == "shield_break" end)
        t.eq(bi, ci + 1, "shield_break tras el combo")
        t.eq(brk.who, "player")
        t.eq(brk.target, "rival")
        t.eq(brk.amount, 3)
        local hit, hi = find(events, function(ev) return ev.type == "damage" and ev.bullet == "punta_hueca" end)
        t.truthy(hi > bi, "el escudo cae antes del impacto")
        t.eq(hit.amount, BulletData.punta_hueca.damage_no_shield, "daño sin escudo")
        t.eq(hit.absorbed, 0)
    end
end

function S.test_nudo_con_el_lazo_gastado()
    local d = duel_from(2, { "lazo", "punta_hueca", "plomo", "plomo", "plomo", "plomo" })
    d.player.cylinder:spend(1)
    d.rival.shield = 2
    local events = d:player_fire()
    t.truthy(find(events, function(ev) return ev.type == "shield_break" and ev.amount == 2 end), "la vecina gastada cuenta")
    t.eq(d.rival.shield, 0)
end

function S.test_nudo_sin_escudo_no_hace_nada()
    local d = duel_from(2, { "lazo", "punta_hueca", "plomo", "plomo", "plomo", "plomo" })
    d.rival.shield = 0
    local events = d:player_fire()
    t.eq(find(events, function(ev) return ev.type == "combo" end), nil, "sin combo")
    t.eq(find(events, function(ev) return ev.type == "shield_break" end), nil, "sin shield_break")
    t.eq(find(events, function(ev) return ev.type == "damage" end).amount, BulletData.punta_hueca.damage_no_shield)
end

function S.test_la_esquiva_sigue_anulando_el_nudo()
    local d = duel_from(2, { "lazo", "punta_hueca", "plomo", "plomo", "plomo", "plomo" })
    d.rival.shield = 3
    d.rival.dodge = true
    local hp = d.rival.hp
    local events = d:player_fire()
    t.truthy(find(events, function(ev) return ev.type == "shield_break" end), "el escudo cae")
    local hit = find(events, function(ev) return ev.type == "damage" end)
    t.eq(hit.amount, 0)
    t.eq(hit.dodged, BulletData.punta_hueca.damage_no_shield, "la Esquiva anula el impacto entero")
    t.eq(d.rival.hp, hp)
    t.eq(d.rival.shield, 0)
end

function S.test_salto_de_plata_con_los_6_giros_iniciales()
    local load = { "plata", false, false, "plomo", "plomo", "plomo" }
    for start = 1, 6 do
        local d = duel_from(start, load)
        -- Antes de la Plata, las 4 a 6 vuelven a estar vivas: con algunos giros ya se habían disparado.
        local events = fire_until(d, 1, function(x)
            if x.player.cylinder.pointer == 1 then
                for i = 4, 6 do x.player.cylinder:set(i, "plomo") end
            end
        end)
        local combo = find(events, function(ev) return ev.type == "combo" end)
        t.truthy(combo, "combo con el giro " .. start)
        t.eq(combo.combo, "salto_plata")
        t.eq(combo.slot, 1)
        t.eq(combo.neighbor_slot, 2)
        local skip, si = find(events, function(ev) return ev.type == "pointer_skip" end)
        local _, spi = find(events, function(ev) return ev.type == "spent" end)
        t.truthy(si > spi, "el salto va al terminar el disparo")
        t.eq(skip.who, "player")
        t.eq(skip.from, 2)
        t.eq(skip.to, 4)
        t.eq(d.player.cylinder.pointer, 4)
    end
end

function S.test_salto_de_plata_pide_hueco_en_el_momento()
    local d = duel_from(1, { "plata", "plomo", "plomo", "plomo", "plomo", "plomo" })
    local events = d:player_fire()
    t.eq(find(events, function(ev) return ev.type == "combo" end), nil, "vecina viva: sin combo")
    t.eq(d.player.cylinder.pointer, 2)

    local d2 = duel_from(1, { "plata", "plomo", false, "plomo", "plomo", "plomo" })
    d2.player.cylinder:spend(2)
    local ev2 = d2:player_fire()
    t.truthy(find(ev2, function(ev) return ev.type == "combo" and ev.neighbor_slot == 2 end), "vecina gastada: hueco")
    local skip = find(ev2, function(ev) return ev.type == "pointer_skip" end)
    t.eq(skip.from, 2)
    t.eq(skip.to, 4, "salta los huecos seguidos")
end

function S.test_salto_de_plata_sin_balas_vivas_no_mueve_el_puntero()
    local d = duel_from(1, { "plata", false, false, false, false, false })
    local events = d:player_fire()
    t.truthy(find(events, function(ev) return ev.type == "combo" end), "el combo se activa")
    t.eq(find(events, function(ev) return ev.type == "pointer_skip" end), nil, "circular sin balas: no se mueve")
    t.eq(d.player.cylinder.pointer, 2)
end

function S.test_salto_en_la_carabina_sin_balas_por_delante_lleva_a_recarga()
    local load = { "plomo", "plomo", "plomo", "plomo", "plomo", "plata", false, false }
    local d = Duel.new(def(load), def({ false, false, false, false, false, false, false, false }, 99), 1, Weapons.carbine)
    d.player.cylinder.pointer = 6
    local events = d:player_fire()
    local skip = find(events, function(ev) return ev.type == "pointer_skip" end)
    t.truthy(skip, "salta")
    t.eq(skip.from, 7)
    t.eq(skip.to, 9, "pasa del final")
    d:rival_turn()
    t.eq(d:must_reload(), true, "recarga obligatoria")
    t.eq(d:can_fire(), false)
end

function S.test_salto_en_la_recortada_no_hace_nada()
    local d = Duel.new(def({ "plata", false }), def({ false, false }, 99), 1, Weapons.shotgun)
    local events = d:player_fire_slots({ 1 })
    t.eq(find(events, function(ev) return ev.type == "combo" end), nil, "sin puntero no hay salto")
    t.eq(find(events, function(ev) return ev.type == "pointer_skip" end), nil)
end

function S.test_el_tope_de_2_mechas_se_mantiene()
    local load = { "dinamita", "plomo", "plomo", "plomo", "plomo", "fuego" }
    -- El Chico: la recámara 1 se resuelve dos veces y cada una mira el combo.
    local d = duel_from(1, load, nil, { trait = "double_first_slot" })
    d.player.fuses = { { turns = 2, damage = 5 } }
    local events = d:player_fire()
    t.eq(#of_type(events, "combo"), 2, "combo en las dos resoluciones")
    local fuses = of_type(events, "fuse")
    t.eq(#fuses, 2)
    t.eq(fuses[1].turns, 1)
    t.eq(fuses[1].capped, nil, "la primera prende")
    t.eq(fuses[2].capped, true, "la segunda choca con el tope")
    t.eq(#d.player.fuses, BulletData.dinamita.max_fuses)
end

function S.test_el_chico_saca_dos_mechas_cortas()
    local d = duel_from(1, { "dinamita", "plomo", "plomo", "plomo", "plomo", "fuego" }, nil, { trait = "double_first_slot" })
    local events = d:player_fire()
    local combos = of_type(events, "combo")
    t.eq(#combos, 2)
    t.eq(combos[2].neighbor_slot, 6)
    t.eq(#d.player.fuses, 2)
    t.eq(d.player.fuses[1].turns, 1)
    t.eq(d.player.fuses[2].turns, 1)
end

function S.test_combos_en_la_rafaga_de_la_trilladora()
    local load = { "fuego", "dinamita", "plata", false, false, "plomo", "plomo", "plomo", "plomo" }
    local d = Duel.new(def(load), def({ false, false, false, false, false, false, false, false, false }, 99), 1, Weapons.gatling)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
    t.eq(d.player.cylinder.pointer, 1)
    local events = d:player_fire()
    local combos = of_type(events, "combo")
    t.eq(#combos, 2, "cada recámara de la ráfaga mira su combo")
    t.eq(combos[1].combo, "mecha_corta")
    t.eq(combos[2].combo, "salto_plata")
    local skip, si = find(events, function(ev) return ev.type == "pointer_skip" end)
    local spents = 0
    for i, ev in ipairs(events) do
        if ev.type == "spent" then spents = spents + 1; t.truthy(i < si, "el salto va tras la ráfaga entera") end
    end
    t.eq(spents, 3)
    t.eq(skip.from, 4)
    t.eq(skip.to, 6)
end

function S.test_los_combos_valen_para_el_rival()
    local rload = { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }
    local d
    for seed = 1, 500 do
        d = Duel.new(def({ "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }), def(rload, 99), seed)
        if d.rival.cylinder.pointer == 2 then break end
    end
    t.eq(d.rival.cylinder.pointer, 2)
    d:player_fire()
    local events = d:rival_turn()
    local combo = find(events, function(ev) return ev.type == "combo" end)
    t.truthy(combo, "el rival activa la Mecha corta")
    t.eq(combo.who, "rival")
    t.eq(combo.neighbor_slot, 1)
    t.eq(find(events, function(ev) return ev.type == "fuse" end).turns, 1)

    -- Nudo del rival contra el escudo del jugador.
    local d2
    for seed = 1, 500 do
        d2 = Duel.new(def({ "fogueo", "fogueo", "fogueo", "fogueo", "fogueo", "fogueo" }),
            def({ "lazo", "punta_hueca", "plomo", "plomo", "plomo", "plomo" }, 99), seed)
        if d2.rival.cylinder.pointer == 2 then break end
    end
    d2:player_fire()
    local ev2 = d2:rival_turn()
    local brk = find(ev2, function(ev) return ev.type == "shield_break" end)
    t.truthy(brk, "el rival rompe el escudo del jugador")
    t.eq(brk.who, "rival")
    t.eq(brk.target, "player")
end

function S.test_determinismo()
    local pload = { "fuego", "dinamita", "plata", false, "lazo", "punta_hueca" }
    local rload = { "lazo", "punta_hueca", "fuego", "dinamita", "plata", false }
    local function play(seed)
        local d = Duel.new(def(pload, 60), def(rload, 60), seed)
        for _ = 1, 20 do
            if d:is_over() then break end
            if d:must_reload() then
                d:player_reload_close(d:player_reload_start())
            else
                d:player_fire()
            end
            if d.phase == "rival" then d:rival_turn() end
        end
        return d
    end
    local found = false
    for seed = 1, 20 do
        local a, b = play(seed), play(seed)
        t.eq(serial(a.history), serial(b.history), "misma semilla, mismos eventos " .. seed)
        if find(a.history, function(ev) return ev.type == "combo" end) then found = true end
    end
    t.truthy(found, "hay combos en los duelos repetidos")
end

return S
