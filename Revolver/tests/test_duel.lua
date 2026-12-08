local t = require("tests.t")
local Duel = require("src.rules.duel")

local S = {}

local function def(name, hp, bullets)
    return { name = name, hp = hp, bullets = bullets }
end

local EMPTY = { false, false, false, false, false, false }

-- Duelo con tambores dados y puntero colocado en la recámara 1 de ambos.
local function duel(pb, rb, php, rhp)
    local d = Duel.new(def("J", php or 10, pb or EMPTY), def("R", rhp or 10, rb or EMPTY), 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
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

local function find(events, type_, extra)
    for _, ev in ipairs(events) do
        if ev.type == type_ then
            local ok = true
            for k, v in pairs(extra or {}) do
                if ev[k] ~= v then ok = false end
            end
            if ok then return ev end
        end
    end
end

local function raises(fn)
    return not pcall(fn)
end

function S.test_inicio_gira_ambos_y_empieza_el_jugador()
    local d, ev = Duel.new(def("J", 10, EMPTY), def("R", 12, EMPTY), 7)
    t.eq(ev[1].type, "spin"); t.eq(ev[1].who, "player")
    t.eq(ev[2].type, "spin"); t.eq(ev[2].who, "rival")
    t.eq(ev[1].slot, d.player.cylinder.pointer)
    t.eq(ev[2].slot, d.rival.cylinder.pointer)
    t.eq(find(ev, "turn").who, "player")
    t.eq(d.phase, "player")
    t.eq(d.spins_left, 2)
    t.eq(d.rival.max_hp, 12)
end

function S.test_turnos_alternos()
    local d = duel({ "plomo" }, { "plomo" })
    local ev = d:player_fire()
    t.eq(ev[1].type, "fire"); t.eq(ev[1].who, "player"); t.eq(ev[1].slot, 1); t.eq(ev[1].bullet, "plomo")
    t.eq(d.phase, "rival")
    t.truthy(raises(function() d:player_fire() end), "jugador no dispara en turno del rival")
    t.truthy(raises(function() d:player_spin() end), "jugador no gira en turno del rival")
    ev = d:rival_turn()
    t.eq(ev[1].type, "turn"); t.eq(ev[1].who, "rival")
    t.truthy(find(ev, "fire", { who = "rival" }))
    t.eq(ev[#ev].type, "turn"); t.eq(ev[#ev].who, "player")
    t.eq(d.phase, "player")
    t.eq(d.player.hp, 8); t.eq(d.rival.hp, 8)
    t.truthy(raises(function() d:rival_turn() end), "rival no actúa en turno del jugador")
end

function S.test_disparo_avanza_puntero()
    local d = duel()
    d.player.cylinder.pointer = 6
    local ev = d:player_fire()
    t.eq(ev[1].slot, 6)
    t.eq(d.player.cylinder.pointer, 1)
end

function S.test_dos_giros_por_duelo_y_no_pasan_turno()
    local d = duel()
    t.truthy(d:can_spin())
    local ev = d:player_spin()
    t.eq(ev[1].type, "spin"); t.eq(ev[1].spins_left, 1)
    t.eq(d.phase, "player")
    d:player_spin()
    t.eq(d.spins_left, 0)
    t.truthy(not d:can_spin())
    t.truthy(raises(function() d:player_spin() end), "tercer giro")
    t.truthy(d:can_fire())
    -- Los giros no se recuperan en turnos siguientes.
    d:player_fire(); d:rival_turn()
    t.truthy(not d:can_spin())
end

function S.test_giro_conserva_orden()
    local bullets = { "plomo", "fogueo", "rebote", "doble", "fuego", false }
    local d = duel(bullets)
    d:player_spin()
    for i = 1, 6 do t.eq(d.player.cylinder:get(i), bullets[i] or nil) end
end

function S.test_escudo_se_pierde_al_empezar_el_turno_del_que_lo_tiene()
    local d = duel({ "fogueo" }, { "plomo", "plomo" })
    d:player_fire()
    t.eq(d.player.shield, 3)
    local ev = d:rival_turn()
    -- El escudo del jugador absorbe el Plomo del rival y lo que queda se pierde al empezar su turno.
    local dmg = find(ev, "damage", { target = "player" })
    t.eq(dmg.absorbed, 2); t.eq(dmg.amount, 0)
    t.eq(d.player.hp, 10)
    local lost = find(ev, "shield_lost", { target = "player" })
    t.eq(lost.amount, 1)
    t.eq(d.player.shield, 0)
end

function S.test_escudo_del_rival_dura_hasta_su_turno()
    local d = duel({ "plomo", "plomo" }, { "fogueo" })
    d:player_fire(); d:rival_turn()
    t.eq(d.rival.shield, 3)
    d:player_fire() -- 2 absorbidos
    t.eq(d.rival.hp, 8); t.eq(d.rival.shield, 1)
    local ev = d:rival_turn()
    t.eq(find(ev, "shield_lost", { target = "rival" }).amount, 1)
    t.eq(d.rival.shield, 0)
end

function S.test_quemadura_al_inicio_de_dos_turnos_del_quemado()
    local d = duel({ "fuego" }, EMPTY)
    d:player_fire()
    t.eq(d.rival.hp, 9); t.eq(d.rival.burn_turns, 2)
    local ev = d:rival_turn()
    local burn = find(ev, "damage", { cause = "burn" })
    t.eq(burn.target, "rival"); t.eq(burn.source, "player"); t.eq(burn.amount, 1); t.eq(burn.turns_left, 1)
    -- La quemadura va antes del disparo del rival.
    t.eq(ev[2], burn)
    t.eq(d.rival.hp, 8)
    d:player_fire(); ev = d:rival_turn()
    t.eq(count(ev, "damage", { cause = "burn" }), 1)
    t.eq(d.rival.hp, 7); t.eq(d.rival.burn_turns, 0)
    d:player_fire(); ev = d:rival_turn()
    t.eq(count(ev, "damage", { cause = "burn" }), 0)
    t.eq(d.rival.hp, 7)
end

function S.test_mecha_estalla_al_inicio_del_segundo_turno_del_tirador()
    local d = duel({ "dinamita" }, EMPTY)
    d:player_fire()
    t.eq(d.rival.hp, 10)
    local ev = d:rival_turn() -- termina con el inicio del turno 1 del jugador tras encenderla
    local tick = find(ev, "fuse_tick")
    t.eq(tick.source, "player"); t.eq(tick.target, "rival"); t.eq(tick.turns_left, 1)
    t.eq(d.rival.hp, 10)
    d:player_fire()
    ev = d:rival_turn() -- inicio del turno 2 del jugador: estalla
    local boom = find(ev, "damage", { cause = "fuse" })
    t.eq(boom.target, "rival"); t.eq(boom.source, "player"); t.eq(boom.amount, 5)
    t.eq(d.rival.hp, 5)
    t.eq(#d.player.fuses, 0)
end

function S.test_mecha_del_rival_dana_al_jugador()
    local d = duel(EMPTY, { "dinamita" })
    d:player_fire(); d:rival_turn() -- el rival la enciende
    d:player_fire(); d:rival_turn() -- primer turno propio: cuenta 1
    d:player_fire()
    t.eq(d.player.hp, 10)
    local ev = d:rival_turn() -- segundo turno del rival: estalla antes de que dispare
    local boom = find(ev, "damage", { cause = "fuse" })
    t.eq(boom.target, "player"); t.eq(d.player.hp, 5)
    t.truthy(find(ev, "fire", { who = "rival" }))
end

function S.test_orden_inicio_de_turno_quemadura_mecha_escudo()
    local d = duel(EMPTY, EMPTY)
    d.player.burn_turns = 1
    d.player.shield = 3
    d.player.fuses = { { turns = 1, damage = 5 } }
    d:player_fire()
    local ev = d:rival_turn()
    local i_turn, i_burn, i_fuse, i_lost
    for i, e in ipairs(ev) do
        if e.type == "turn" and e.who == "player" then i_turn = i end
        if e.cause == "burn" then i_burn = i end
        if e.cause == "fuse" then i_fuse = i end
        if e.type == "shield_lost" then i_lost = i end
    end
    t.truthy(i_turn < i_burn and i_burn < i_fuse and i_fuse < i_lost, "orden turno, quemadura, mecha, escudo")
    -- D-010: el escudo absorbe la quemadura antes de perderse.
    t.eq(ev[i_burn].absorbed, 1)
    t.eq(d.player.hp, 10)
    t.eq(ev[i_lost].amount, 2)
    t.eq(d.rival.hp, 5)
end

function S.test_fin_cuando_el_rival_llega_a_0()
    local d = duel({ "plomo" }, EMPTY, 10, 2)
    local ev = d:player_fire()
    t.eq(ev[#ev].type, "win"); t.eq(ev[#ev].who, "player")
    t.truthy(d:is_over()); t.eq(d.winner, "player")
    t.truthy(raises(function() d:player_fire() end))
    t.truthy(raises(function() d:rival_turn() end))
end

function S.test_fin_cuando_el_jugador_llega_a_0()
    local d = duel(EMPTY, { "plomo" }, 2, 10)
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(ev[#ev].type, "win"); t.eq(ev[#ev].who, "rival")
    t.eq(d.winner, "rival")
    t.eq(count(ev, "turn", { who = "player" }), 0, "no empieza el turno del jugador")
end

function S.test_quemadura_puede_acabar_el_duelo_antes_del_disparo()
    local d = duel(EMPTY, { "plomo" }, 10, 1)
    d.rival.burn_turns = 1
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(d.winner, "player")
    t.eq(count(ev, "fire", { who = "rival" }), 0, "el rival no llega a disparar")
end

function S.test_empate_gana_el_jugador()
    -- Mecha del jugador estalla en su inicio de turno mientras su quemadura lo deja a 0.
    local d = duel(EMPTY, EMPTY, 1, 5)
    d.player.burn_turns = 1
    d.player.fuses = { { turns = 1, damage = 5 } }
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(d.player.hp, 0); t.eq(d.rival.hp, 0)
    t.eq(d.winner, "player")
    t.eq(count(ev, "win"), 1)
end

function S.test_eventos_con_origen_destino_y_cantidad()
    local d = duel({ "doble" }, EMPTY)
    local ev = d:player_fire()
    t.eq(count(ev, "damage", { source = "player", target = "rival", amount = 1, bullet = "doble" }), 2)
    ev = d:rival_turn()
    t.eq(find(ev, "click").source, "rival")
    -- El historial guarda todas las acciones en orden.
    t.truthy(#d.history >= 8)
end

local function play(seed, choices)
    local p = { "plomo", "fogueo", "rebote", "dinamita", "fuego", false }
    local r = { "fuego", "plomo", "dinamita", false, "doble", "fogueo" }
    local d, first = Duel.new(def("J", 10, p), def("R", 16, r), seed)
    local log = {}
    local function add(evs)
        for _, e in ipairs(evs) do
            local parts = {}
            for _, k in ipairs({ "type", "who", "source", "target", "amount", "absorbed", "slot", "bullet", "cause" }) do
                parts[#parts + 1] = tostring(e[k])
            end
            log[#log + 1] = table.concat(parts, ",")
        end
    end
    add(first)
    local step = 0
    while not d:is_over() and step < 200 do
        step = step + 1
        if d.phase == "player" then
            if choices[step] and d:can_spin() then add(d:player_spin()) end
            add(d:player_fire())
        else
            add(d:rival_turn())
        end
    end
    return table.concat(log, ";"), d
end

function S.test_misma_semilla_mismas_decisiones_mismos_eventos()
    local choices = { true, false, true }
    local a, da = play(42, choices)
    local b = play(42, choices)
    t.eq(a, b)
    t.truthy(da:is_over(), "el duelo de prueba termina")
    local c = play(43, choices)
    t.truthy(a ~= c, "otra semilla da otro duelo")
end

return S
