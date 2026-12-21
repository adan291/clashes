local t = require("tests.t")
local Duel = require("src.rules.duel")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")

local S = {}

local EMPTY = { false, false, false, false, false, false }

local function def(hp, bullets, trait)
    return { name = "X", hp = hp or 10, bullets = bullets or EMPTY, trait = trait }
end

local function count(events, type_, extra)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == type_ then
            local ok = true
            for k, v in pairs(extra or {}) do
                if ev[k] ~= v then ok = false end
            end
            if ok then n = n + 1 end
        end
    end
    return n
end

local function raises(fn)
    return not pcall(fn)
end

local function same_list(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do
        if (a[i] or false) ~= (b[i] or false) then return false end
    end
    return true
end

local function bullets_of(d, side)
    local list = {}
    for i = 1, 6 do list[i] = d:fighter(side).cylinder:get(i) or false end
    return list
end

-- Datos de DISENO.md

function S.test_personajes_segun_diseno()
    local chico, tahur = Characters.chico, Characters.tahur
    t.eq(chico.name, "El Chico"); t.eq(chico.hp, 36); t.eq(chico.trait.kind, "double_first_slot") -- D-123; x2 Spec 014; Spec 016 R9: 40 -> 36
    t.truthy(same_list(chico.bullets, { "plomo", "plomo", "fogueo", "plomo", "plomo", false }), "tambor del Chico")
    t.truthy(same_list(chico.bandolier, { "plomo", "plomo", "plomo", "plomo", "fogueo" }), "cartuchera del Chico")
    t.eq(tahur.name, "El Tahúr"); t.eq(tahur.hp, 42); t.eq(tahur.trait.kind, "choose_spin") -- D-052, D-123; x2 Spec 014
    t.truthy(same_list(tahur.bullets, { "plomo", "plomo", "fogueo", "plomo", "plomo", false }), "tambor del Tahúr")
    t.truthy(same_list(tahur.bandolier, { "plomo", "plomo", "plomo", "plomo", "fogueo" }), "cartuchera del Tahúr")
    t.eq(#Characters.order, 4)
end

-- D-123: las 5 balas de la cartuchera cargadas y la recámara 6 vacía, sin reserva.
function S.test_cargas_iniciales_con_toda_la_cartuchera()
    for _, id in ipairs(Characters.order) do
        local ch = Characters[id]
        local left = {}
        for _, b in ipairs(ch.bandolier) do left[b] = (left[b] or 0) + 1 end
        for slot = 1, 6 do
            local b = ch.bullets[slot]
            t.truthy(slot == 6 and b == false or b, id .. ": recámara " .. slot)
            if b then
                left[b] = (left[b] or 0) - 1
                t.truthy(left[b] >= 0, id .. ": " .. tostring(b) .. " sale de la cartuchera")
            end
        end
        local reserve = 0
        for _, n in pairs(left) do reserve = reserve + n end
        t.eq(reserve, 0, id .. ": sin reserva")
        t.eq(#ch.bandolier, 5, id .. ": cartuchera de 5 (D-123)")
    end
end

function S.test_rivales_segun_diseno()
    local f, c = Rivals.forastero, Rivals.cuatrero
    t.eq(f.name, "El Forastero"); t.eq(f.hp, 24); t.eq(f.trait, nil)
    t.truthy(same_list(f.bullets, { "plomo", false, "plomo", "fogueo", false, "plomo" }), "tambor del Forastero")
    t.eq(c.name, "El Cuatrero"); t.eq(c.hp, 22); t.eq(c.trait, nil) -- D-052; x2 Spec 014
    t.truthy(same_list(c.bullets, { "fuego", "plomo", "dinamita", false, "doble", "fogueo" }), "tambor del Cuatrero")
    t.eq(Rivals.order[1], "cobrador"); t.eq(Rivals.order[2], "farolero")
end

-- Mientras le quedan balas sin gastar; sin ninguna recarga (test_rival_reload.lua).
function S.test_rivales_siempre_disparan_y_no_giran()
    local d = Duel.new(Characters.chico, Rivals.cuatrero, 5)
    local before = bullets_of(d, "rival")
    for _ = 1, 6 do
        local p = d.rival.cylinder.pointer
        d:player_fire()
        if d:is_over() or d.rival.cylinder:live_count() == 0 then break end
        local ev = d:rival_turn()
        t.eq(count(ev, "fire", { who = "rival", slot = p }), 1, "el rival dispara su recámara actual")
        t.eq(count(ev, "spin", { who = "rival" }), 0, "el rival no gira")
        if d:is_over() then break end
    end
    t.truthy(same_list(bullets_of(d, "rival"), before), "el tambor del rival no cambia")
end

function S.test_duelo_no_modifica_los_datos()
    local d = Duel.new(Characters.chico, Rivals.forastero, 1)
    d.player.cylinder:set(1, "plata")
    t.eq(Characters.chico.bullets[1], "plomo")
end

-- El Chico

local function chico_duel(bullets, rival_bullets, rival_hp)
    local d = Duel.new(def(10, bullets, "double_first_slot"), def(rival_hp or 20, rival_bullets), 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

function S.test_chico_recamara_1_dispara_dos_veces()
    local d = chico_duel({ "plomo", "plomo" })
    local ev = d:player_fire()
    t.eq(count(ev, "fire"), 1, "un solo disparo")
    t.eq(count(ev, "trait", { who = "player", trait = "double_first_slot", slot = 1 }), 1)
    t.eq(count(ev, "damage", { target = "rival", amount = 3, bullet = "plomo" }), 2)
    t.eq(d.rival.hp, 14)
    t.eq(d.player.cylinder.pointer, 2, "el puntero avanza una sola vez")
    -- El evento del rasgo va entre las dos resoluciones.
    t.eq(ev[2].type, "damage"); t.eq(ev[3].type, "trait"); t.eq(ev[4].type, "damage")
end

function S.test_chico_otras_recamaras_disparan_una_vez()
    local d = chico_duel({ false, "plomo" })
    d.player.cylinder.pointer = 2
    local ev = d:player_fire()
    t.eq(count(ev, "trait"), 0)
    t.eq(d.rival.hp, 17)
end

function S.test_chico_rebote_en_recamara_1_aprovecha_su_propio_bonus()
    local d = chico_duel({ "rebote" })
    d:player_fire()
    -- 2 de daño, después 2 + 2 de bonus, y deja otro bonus.
    t.eq(d.rival.hp, 14)
    t.eq(d.player.next_bonus, 2)
end

function S.test_chico_fogueo_en_recamara_1_suma_escudo()
    local d = chico_duel({ "fogueo" })
    d:player_fire()
    t.eq(d.player.shield, 12)
end

function S.test_chico_vacia_en_recamara_1_da_un_clic()
    -- Con el tambor vacío del todo la recarga sería obligatoria (Spec 003 R2.2): una bala en la 2.
    local d = chico_duel({ false, "plomo" })
    local ev = d:player_fire()
    t.eq(count(ev, "click"), 1)
    t.eq(count(ev, "trait"), 0)
end

-- R6.1: la 1 resuelve dos veces y queda gastada; en la vuelta siguiente, gastada, un solo clic.
function S.test_chico_recamara_1_gastada_da_un_clic()
    local d = chico_duel({ "plomo", "plomo" })
    d:player_fire()
    t.truthy(d.player.cylinder:is_spent(1))
    d.phase = "player"; d.player.cylinder.pointer = 1
    local hp = d.rival.hp
    local ev = d:player_fire()
    t.eq(count(ev, "fire", { slot = 1, was_spent = true }), 1)
    t.eq(count(ev, "click"), 1, "un solo clic")
    t.eq(count(ev, "trait"), 0, "sin rasgo")
    t.eq(count(ev, "spent"), 0, "no se gasta otra vez")
    t.eq(d.rival.hp, hp)
    t.eq(d.player.cylinder.pointer, 2)
end

function S.test_chico_las_dos_resoluciones_salen_de_una_bala()
    local d = chico_duel({ "plomo", "plomo" })
    local ev = d:player_fire()
    t.eq(count(ev, "damage"), 2, "resuelve dos veces")
    t.eq(count(ev, "spent", { who = "player", slot = 1 }), 1, "una sola recámara gastada")
    t.eq(ev[#ev].type, "spent", "se gasta al terminar el disparo completo")
    t.truthy(d.player.cylinder:is_spent(1))
    t.truthy(not d.player.cylinder:is_spent(2))
end

function S.test_chico_plata_en_recamara_1_la_segunda_resolucion_cuenta_la_primera()
    -- Spec 016 R5: la primera resolución hace 2 (0 disparos) y cuenta 1; la segunda hace 2 +1.
    local d = chico_duel({ "plata", "plomo", "plomo", "plomo", "plomo" })
    d:player_fire()
    t.eq(d.rival.hp, 20 - 2 - 3)
    t.eq(d.player.shots_since_reload, 2)
    t.truthy(d.player.cylinder:is_spent(1))
end

function S.test_chico_no_resuelve_la_segunda_si_el_rival_cae()
    local d = chico_duel({ "plomo" }, EMPTY, 3)
    local ev = d:player_fire()
    t.eq(count(ev, "damage"), 1)
    t.eq(count(ev, "trait"), 0)
    t.eq(d.winner, "player")
end

function S.test_rasgo_del_chico_es_solo_suyo()
    -- Una bala en la 6 para que no sea recarga obligatoria (Spec 003 R2.2); se dispara la 1, vacía.
    local d = Duel.new(def(20, { false, false, false, false, false, "plomo" }), def(20, { "plomo" }), 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.hp, 17, "un rival sin rasgo dispara una vez")
end

-- El Tahúr

-- Duelo del Tahúr ya con su giro inicial elegido (opción 1).
local function tahur_duel(seed)
    local bullets = { "plomo", "fogueo", "doble", "plomo", "rebote", false }
    local d = Duel.new(def(10, bullets, "choose_spin"), def(20, { "plomo" }), seed or 1)
    d:player_choose_spin(1)
    return d
end

-- R6.2: giro inicial con elección, sin gastar giro y ya en su turno.
function S.test_tahur_elige_el_giro_inicial()
    local bullets = { "plomo", "fogueo", "doble", "plomo", "rebote", false }
    local d, ev = Duel.new(def(10, bullets, "choose_spin"), def(20, { "plomo" }), 7)
    t.eq(ev[1].type, "spin_options"); t.eq(ev[1].who, "player"); t.eq(ev[1].start, true)
    t.eq(ev[1].spins_left, nil)
    t.truthy(ev[1].options[1] ~= ev[1].options[2], "opciones distintas")
    t.eq(count(ev, "spin", { who = "player" }), 0, "no gira solo")
    t.eq(count(ev, "spin", { who = "rival" }), 1, "el rival sí")
    t.eq(count(ev, "turn", { who = "player" }), 1)
    t.eq(d.phase, "choose")
    t.truthy(not d:can_fire() and not d:can_spin() and not d:can_reload())
    local b = ev[1].options[2]
    local sev = d:player_choose_spin(2)
    t.eq(#sev, 1); t.eq(sev[1].type, "spin"); t.eq(sev[1].slot, b); t.eq(sev[1].chosen, 2)
    t.eq(sev[1].start, true); t.eq(sev[1].spins_left, nil)
    t.eq(d.player.cylinder.pointer, b)
    t.eq(d.phase, "player")
    t.eq(d.spins_left, 2, "el giro inicial no gasta giro")
end

-- R6.2: tras recargar también elige; no gasta giro y después juega el rival.
function S.test_tahur_elige_el_giro_tras_recargar()
    local d = tahur_duel(5)
    d:player_spin(); d:player_choose_spin(1)
    local left = d.spins_left
    local lo = d:player_reload_start()
    local ev = d:player_reload_close(lo)
    t.eq(ev[1].type, "reload")
    t.eq(ev[2].type, "spin_options"); t.eq(ev[2].reload, true); t.eq(ev[2].spins_left, nil)
    t.eq(count(ev, "spin"), 0)
    t.eq(d.phase, "choose")
    t.truthy(raises(function() d:rival_turn() end), "el rival espera a la elección")
    local a = ev[2].options[1]
    local sev = d:player_choose_spin(1)
    t.eq(sev[1].type, "spin"); t.eq(sev[1].slot, a); t.eq(sev[1].reload, true); t.eq(sev[1].spins_left, nil)
    t.eq(d.player.cylinder.pointer, a)
    t.eq(d.spins_left, left, "recargar no gasta giro")
    t.eq(d.phase, "rival")
    d:rival_turn()
end

-- Sin rasgo, el giro inicial y el de recarga siguen siendo directos.
function S.test_sin_rasgo_giro_inicial_y_de_recarga_directos()
    local d, ev = Duel.new(def(10, { "plomo", "plomo" }), def(20, { "plomo" }), 3)
    t.eq(ev[1].type, "spin"); t.eq(d.phase, "player")
    local rev = d:player_reload_close(d:player_reload_start())
    t.eq(rev[2].type, "spin"); t.eq(d.phase, "rival")
end

-- Determinismo con los giros elegidos de inicio y recarga.
function S.test_tahur_giros_de_inicio_y_recarga_deterministas()
    local function run(seed)
        local d, ev = Duel.new(Characters.tahur, Rivals.forastero, seed)
        local out = { ev[1].options[1] .. "-" .. ev[1].options[2] }
        d:player_choose_spin(2)
        local rev = d:player_reload_close(d:player_reload_start())
        out[#out + 1] = rev[2].options[1] .. "-" .. rev[2].options[2]
        d:player_choose_spin(1)
        return table.concat(out, ",") .. "|" .. d.player.cylinder.pointer
    end
    for seed = 1, 20 do t.eq(run(seed), run(seed)) end
end

function S.test_tahur_ve_dos_opciones_distintas_y_elige()
    local d = tahur_duel(3)
    local pointer = d.player.cylinder.pointer
    local ev = d:player_spin()
    t.eq(#ev, 1); t.eq(ev[1].type, "spin_options"); t.eq(ev[1].who, "player")
    local a, b = ev[1].options[1], ev[1].options[2]
    t.truthy(a >= 1 and a <= 6 and b >= 1 and b <= 6, "opciones en rango")
    t.truthy(a ~= b, "opciones distintas")
    t.eq(ev[1].spins_left, 1)
    t.eq(d.spins_left, 1, "gasta un giro al girar")
    t.eq(d.player.cylinder.pointer, pointer, "el puntero no se mueve hasta elegir")
    t.eq(d.phase, "choose")
    t.truthy(not d:can_fire(), "no dispara mientras elige")
    t.truthy(not d:can_spin(), "no gira mientras elige")
    t.truthy(raises(function() d:player_fire() end))
    t.truthy(raises(function() d:player_spin() end))
    t.truthy(raises(function() d:player_choose_spin(3) end), "opción fuera de rango")

    ev = d:player_choose_spin(2)
    t.eq(ev[1].type, "spin"); t.eq(ev[1].slot, b); t.eq(ev[1].chosen, 2); t.eq(ev[1].spins_left, 1)
    t.eq(d.player.cylinder.pointer, b)
    t.eq(d.spins_left, 1, "elegir no gasta otro giro")
    t.eq(d.phase, "player")
    t.truthy(not d:can_choose_spin())
    t.truthy(raises(function() d:player_choose_spin(1) end), "no hay nada que elegir")
end

function S.test_tahur_dos_giros_por_duelo()
    local d = tahur_duel(9)
    d:player_spin(); d:player_choose_spin(1)
    d:player_spin(); d:player_choose_spin(1)
    t.eq(d.spins_left, 0)
    t.truthy(not d:can_spin())
    t.truthy(d:can_fire())
end

function S.test_tahur_giro_conserva_orden()
    local d = tahur_duel(4)
    local before = bullets_of(d, "player")
    d:player_spin(); d:player_choose_spin(1)
    t.truthy(same_list(bullets_of(d, "player"), before))
end

function S.test_tahur_opciones_cubren_todas_las_recamaras()
    local seen = {}
    local d = tahur_duel(11)
    for _ = 1, 300 do
        d.phase = "player"; d.spins_left = 2
        local ev = d:player_spin()
        seen[ev[1].options[1]] = true
        seen[ev[1].options[2]] = true
        t.truthy(ev[1].options[1] ~= ev[1].options[2])
    end
    for i = 1, 6 do t.truthy(seen[i], "aparece la recámara " .. i) end
end

function S.test_tahur_determinista()
    local function run(seed)
        local d = tahur_duel(seed)
        local out = {}
        for _ = 1, 2 do
            local o = d:player_spin()[1].options
            out[#out + 1] = o[1] .. "-" .. o[2]
            d:player_choose_spin(1)
        end
        return table.concat(out, ",")
    end
    t.eq(run(21), run(21))
end

function S.test_sin_rasgo_el_giro_es_directo()
    local d = Duel.new(def(10, { "plomo" }), def(20, EMPTY), 2) -- con balas: sin recarga obligatoria
    local ev = d:player_spin()
    t.eq(ev[1].type, "spin")
    t.eq(d.phase, "player")
end

-- Vista de recámaras (R5.3)

function S.test_vista_jugador_actual_y_dos_siguientes()
    local d = Duel.new(def(10, { "plomo", "fogueo", "doble", "plomo", "rebote", false }), def(20, EMPTY), 1)
    d.player.cylinder.pointer = 5
    local v = d:visible("player")
    t.eq(#v, 3)
    t.eq(v[1].slot, 5); t.eq(v[1].bullet, "rebote")
    t.eq(v[2].slot, 6); t.eq(v[2].bullet, nil)
    t.eq(v[3].slot, 1); t.eq(v[3].bullet, "plomo")
end

function S.test_vista_rival_actual_y_siguiente()
    local d = Duel.new(def(10, EMPTY), def(20, { "fuego", "plomo", "dinamita", false, "doble", "fogueo" }), 1)
    d.rival.cylinder.pointer = 6
    local v = d:visible("rival")
    t.eq(#v, 2)
    t.eq(v[1].slot, 6); t.eq(v[1].bullet, "fogueo")
    t.eq(v[2].slot, 1); t.eq(v[2].bullet, "fuego")
end

function S.test_vista_coincide_con_el_disparo_del_rival()
    local d = Duel.new(Characters.tahur, Rivals.forastero, 8)
    d:player_choose_spin(1)
    d:player_fire()
    if d:is_over() then return end
    local intent = d:visible("rival")[1]
    local ev = d:rival_turn()
    t.eq(count(ev, "fire", { who = "rival", slot = intent.slot }), 1, "la intención mostrada es la que dispara")
end

return S
