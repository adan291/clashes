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
    t.eq(chico.name, "El Chico"); t.eq(chico.hp, 10); t.eq(chico.trait, "double_first_slot")
    t.truthy(same_list(chico.bullets, { "plomo", "plomo", "rebote", "fogueo", "plomo", false }), "tambor del Chico")
    t.eq(tahur.name, "El Tahúr"); t.eq(tahur.hp, 10); t.eq(tahur.trait, "choose_spin")
    t.truthy(same_list(tahur.bullets, { "plomo", "fogueo", "doble", "plomo", "rebote", false }), "tambor del Tahúr")
    t.eq(#Characters.order, 2)
end

function S.test_rivales_segun_diseno()
    local f, c = Rivals.forastero, Rivals.cuatrero
    t.eq(f.name, "El Forastero"); t.eq(f.hp, 12); t.eq(f.trait, nil)
    t.truthy(same_list(f.bullets, { "plomo", false, "plomo", "fogueo", false, "plomo" }), "tambor del Forastero")
    t.eq(c.name, "El Cuatrero"); t.eq(c.hp, 14); t.eq(c.trait, nil)
    t.truthy(same_list(c.bullets, { "fuego", "plomo", "dinamita", false, "doble", "fogueo" }), "tambor del Cuatrero")
    t.eq(Rivals.order[1], "forastero"); t.eq(Rivals.order[2], "cuatrero")
end

function S.test_rivales_siempre_disparan_y_no_giran()
    local d = Duel.new(Characters.chico, Rivals.cuatrero, 5)
    local before = bullets_of(d, "rival")
    for _ = 1, 6 do
        local p = d.rival.cylinder.pointer
        d:player_fire()
        if d:is_over() then break end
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
    t.eq(count(ev, "damage", { target = "rival", amount = 2, bullet = "plomo" }), 2)
    t.eq(d.rival.hp, 16)
    t.eq(d.player.cylinder.pointer, 2, "el puntero avanza una sola vez")
    -- El evento del rasgo va entre las dos resoluciones.
    t.eq(ev[2].type, "damage"); t.eq(ev[3].type, "trait"); t.eq(ev[4].type, "damage")
end

function S.test_chico_otras_recamaras_disparan_una_vez()
    local d = chico_duel({ false, "plomo" })
    d.player.cylinder.pointer = 2
    local ev = d:player_fire()
    t.eq(count(ev, "trait"), 0)
    t.eq(d.rival.hp, 18)
end

function S.test_chico_rebote_en_recamara_1_aprovecha_su_propio_bonus()
    local d = chico_duel({ "rebote" })
    d:player_fire()
    -- 1 de daño, después 1 + 2 de bonus, y deja otro bonus.
    t.eq(d.rival.hp, 16)
    t.eq(d.player.next_bonus, 2)
end

function S.test_chico_fogueo_en_recamara_1_suma_escudo()
    local d = chico_duel({ "fogueo" })
    d:player_fire()
    t.eq(d.player.shield, 6)
end

function S.test_chico_vacia_en_recamara_1_da_dos_clics()
    local d = chico_duel(EMPTY)
    local ev = d:player_fire()
    t.eq(count(ev, "click"), 2)
end

function S.test_chico_no_resuelve_la_segunda_si_el_rival_cae()
    local d = chico_duel({ "plomo" }, EMPTY, 2)
    local ev = d:player_fire()
    t.eq(count(ev, "damage"), 1)
    t.eq(count(ev, "trait"), 0)
    t.eq(d.winner, "player")
end

function S.test_rasgo_del_chico_es_solo_suyo()
    local d = Duel.new(def(10, EMPTY), def(20, { "plomo" }), 1)
    d.rival.cylinder.pointer = 1
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.hp, 8, "un rival sin rasgo dispara una vez")
end

-- El Tahúr

local function tahur_duel(seed)
    local bullets = { "plomo", "fogueo", "doble", "plomo", "rebote", false }
    return Duel.new(def(10, bullets, "choose_spin"), def(20, EMPTY), seed or 1)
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
    local d = Duel.new(def(10, EMPTY), def(20, EMPTY), 2)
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
    d:player_fire()
    if d:is_over() then return end
    local intent = d:visible("rival")[1]
    local ev = d:rival_turn()
    t.eq(count(ev, "fire", { who = "rival", slot = intent.slot }), 1, "la intención mostrada es la que dispara")
end

return S
