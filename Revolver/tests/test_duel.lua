local t = require("tests.t")
local Duel = require("src.rules.duel")

local S = {}

local function def(name, hp, bullets)
    return { name = name, hp = hp, bullets = bullets }
end

local EMPTY = { false, false, false, false, false, false }

-- Tambor del jugador que "pasa" con clics: sin ninguna bala la recarga sería obligatoria
-- (Spec 003 R2.2), así que lleva un Fogueo en la 6, que estas pruebas no llegan a disparar.
local IDLE = { false, false, false, false, false, "fogueo" }

-- Duelo con tambores dados y puntero colocado en la recámara 1 de ambos.
-- Sin tambor del jugador, o con EMPTY, el jugador usa IDLE. Salud por defecto 20 (escala x2, Spec 014).
local function duel(pb, rb, php, rhp)
    if pb == nil or pb == EMPTY then pb = IDLE end
    local d = Duel.new(def("J", php or 20, pb), def("R", rhp or 20, rb or EMPTY), 1)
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

-- Gasto de balas (Spec 003, R1)

function S.test_disparar_gasta_la_recamara_con_evento()
    local d = duel({ "plomo", "plomo" })
    local ev = d:player_fire()
    local spent = find(ev, "spent")
    t.truthy(spent, "evento de recámara gastada")
    t.eq(spent.who, "player"); t.eq(spent.slot, 1); t.eq(spent.bullet, "plomo")
    t.eq(ev[#ev].type, "spent", "tras los efectos del disparo")
    t.truthy(d.player.cylinder:is_spent(1))
    t.eq(d.player.cylinder:get(1), "plomo", "la bala sigue en el tambor")
    t.eq(d.player.cylinder:live_count(), 1)
end

function S.test_doble_da_dos_impactos_y_gasta_una_recamara()
    local d = duel({ "doble" })
    local ev = d:player_fire()
    t.eq(count(ev, "damage", { bullet = "doble" }), 2)
    t.eq(count(ev, "spent"), 1)
    local spent_at, last_damage
    for i, e in ipairs(ev) do
        if e.type == "spent" then spent_at = i end
        if e.type == "damage" then last_damage = i end
    end
    t.truthy(spent_at > last_damage, "se gasta tras el segundo impacto")
end

function S.test_gastada_hace_clic_avanza_y_pasa_el_turno()
    local d = duel({ "plomo", "plomo" }) -- la 2 queda viva: no es recarga obligatoria
    d:player_fire(); d:rival_turn()
    d.player.cylinder.pointer = 1
    local hp = d.rival.hp
    local ev = d:player_fire()
    t.eq(ev[1].type, "fire"); t.eq(ev[1].bullet, nil); t.truthy(ev[1].was_spent)
    t.eq(count(ev, "click"), 1)
    t.eq(count(ev, "spent"), 0, "no se gasta dos veces")
    t.eq(d.rival.hp, hp)
    t.eq(d.player.cylinder.pointer, 2, "el puntero avanza")
    t.eq(d.phase, "rival", "termina el turno")
end

function S.test_vacia_no_se_marca_gastada()
    local d = duel(EMPTY)
    local ev = d:player_fire()
    t.eq(count(ev, "spent"), 0)
    t.eq(ev[1].was_spent, nil)
    t.eq(d.player.cylinder:spent_count(), 0)
end

function S.test_rival_tambien_gasta()
    local d = duel(EMPTY, { "plomo" })
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(count(ev, "spent", { who = "rival", slot = 1 }), 1)
    t.truthy(d.rival.cylinder:is_spent(1))
    t.eq(d:visible("rival")[1].bullet, nil, "intención: la gastada es clic")
end

function S.test_plata_cuenta_vacias_y_gastadas_sin_la_que_dispara()
    -- plomo, plomo, plata, plomo, plomo, vacía. Se gastan la 1 y la 2: 1 vacía + 2 gastadas = +6.
    local d = duel({ "plomo", "plomo", "plata", "plomo", "plomo" }, EMPTY, 20, 60)
    d:player_fire(); d:rival_turn()
    d:player_fire(); d:rival_turn()
    local hp = d.rival.hp
    d:player_fire()
    t.eq(hp - d.rival.hp, 2 + 6)
    -- Con 4 gastadas y 1 vacía la bonificación sigue en el tope.
    local d2 = duel({ "plomo", "plomo", "plomo", "plomo", "plata" }, EMPTY, 20, 60)
    for _ = 1, 4 do d2:player_fire(); d2:rival_turn() end
    hp = d2.rival.hp
    d2:player_fire()
    t.eq(hp - d2.rival.hp, 2 + 6, "tope +6")
end

function S.test_gana_tras_gastar_evento_spent_antes_de_win()
    local d = duel({ "plomo" }, EMPTY, 20, 4)
    local ev = d:player_fire()
    t.eq(ev[#ev - 1].type, "spent"); t.eq(ev[#ev].type, "win")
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
    t.eq(d.player.hp, 16); t.eq(d.rival.hp, 16)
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
    t.eq(d.player.shield, 6)
    local ev = d:rival_turn()
    -- El escudo del jugador absorbe el Plomo del rival y lo que queda se pierde al empezar su turno.
    local dmg = find(ev, "damage", { target = "player" })
    t.eq(dmg.absorbed, 4); t.eq(dmg.amount, 0)
    t.eq(d.player.hp, 20)
    local lost = find(ev, "shield_lost", { target = "player" })
    t.eq(lost.amount, 2)
    t.eq(d.player.shield, 0)
end

function S.test_escudo_del_rival_dura_hasta_su_turno()
    local d = duel({ "plomo", "plomo" }, { "fogueo" })
    d:player_fire(); d:rival_turn()
    t.eq(d.rival.shield, 6)
    d:player_fire() -- 4 absorbidos
    t.eq(d.rival.hp, 16); t.eq(d.rival.shield, 2)
    local ev = d:rival_turn()
    t.eq(find(ev, "shield_lost", { target = "rival" }).amount, 2)
    t.eq(d.rival.shield, 0)
end

function S.test_quemadura_al_inicio_de_tres_turnos_del_quemado()
    local d = duel({ "fuego", false, false, false, false, "fogueo" }, EMPTY) -- la 6 evita la recarga obligatoria
    d:player_fire()
    t.eq(d.rival.hp, 18); t.eq(d.rival.burn_turns, 3)
    local ev = d:rival_turn()
    local burn = find(ev, "damage", { cause = "burn" })
    t.eq(burn.target, "rival"); t.eq(burn.source, "player"); t.eq(burn.amount, 2); t.eq(burn.turns_left, 2)
    -- La quemadura va antes del disparo del rival.
    t.eq(ev[2], burn)
    t.eq(d.rival.hp, 16)
    d:player_fire(); ev = d:rival_turn()
    t.eq(count(ev, "damage", { cause = "burn" }), 1)
    t.eq(d.rival.hp, 14); t.eq(d.rival.burn_turns, 1)
    d:player_fire(); ev = d:rival_turn()
    t.eq(count(ev, "damage", { cause = "burn" }), 1)
    t.eq(d.rival.hp, 12); t.eq(d.rival.burn_turns, 0)
    d:player_fire(); ev = d:rival_turn()
    t.eq(count(ev, "damage", { cause = "burn" }), 0)
    t.eq(d.rival.hp, 12)
end

function S.test_mecha_estalla_al_inicio_del_segundo_turno_del_tirador()
    local d = duel({ "dinamita", false, false, false, false, "fogueo" }, EMPTY) -- la 6 evita la recarga obligatoria
    d:player_fire()
    t.eq(d.rival.hp, 20)
    local ev = d:rival_turn() -- termina con el inicio del turno 1 del jugador tras encenderla
    local tick = find(ev, "fuse_tick")
    t.eq(tick.source, "player"); t.eq(tick.target, "rival"); t.eq(tick.turns_left, 1)
    t.eq(d.rival.hp, 20)
    d:player_fire()
    ev = d:rival_turn() -- inicio del turno 2 del jugador: estalla
    local boom = find(ev, "damage", { cause = "fuse" })
    t.eq(boom.target, "rival"); t.eq(boom.source, "player"); t.eq(boom.amount, 8)
    t.eq(d.rival.hp, 12)
    t.eq(#d.player.fuses, 0)
end

function S.test_mecha_del_rival_dana_al_jugador()
    local d = duel(EMPTY, { "dinamita" })
    d:player_fire(); d:rival_turn() -- el rival la enciende
    d:player_fire(); d:rival_turn() -- primer turno propio: cuenta 1
    d:player_fire()
    t.eq(d.player.hp, 20)
    local ev = d:rival_turn() -- segundo turno del rival: estalla antes de que dispare
    local boom = find(ev, "damage", { cause = "fuse" })
    t.eq(boom.target, "player"); t.eq(d.player.hp, 12)
    t.truthy(find(ev, "fire", { who = "rival" }))
end

function S.test_orden_inicio_de_turno_quemadura_mecha_escudo()
    local d = duel(EMPTY, EMPTY)
    d.player.burn_turns = 1
    d.player.shield = 6
    d.player.fuses = { { turns = 1, damage = 10 } }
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
    t.eq(ev[i_burn].absorbed, 2)
    t.eq(d.player.hp, 20)
    t.eq(ev[i_lost].amount, 4)
    t.eq(d.rival.hp, 10)
end

function S.test_fin_cuando_el_rival_llega_a_0()
    local d = duel({ "plomo" }, EMPTY, 20, 4)
    local ev = d:player_fire()
    t.eq(ev[#ev].type, "win"); t.eq(ev[#ev].who, "player")
    t.truthy(d:is_over()); t.eq(d.winner, "player")
    t.truthy(raises(function() d:player_fire() end))
    t.truthy(raises(function() d:rival_turn() end))
end

function S.test_fin_cuando_el_jugador_llega_a_0()
    local d = duel(EMPTY, { "plomo" }, 4, 20)
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(ev[#ev].type, "win"); t.eq(ev[#ev].who, "rival")
    t.eq(d.winner, "rival")
    t.eq(count(ev, "turn", { who = "player" }), 0, "no empieza el turno del jugador")
end

function S.test_quemadura_puede_acabar_el_duelo_antes_del_disparo()
    local d = duel(EMPTY, { "plomo" }, 20, 2)
    d.rival.burn_turns = 1
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(d.winner, "player")
    t.eq(count(ev, "fire", { who = "rival" }), 0, "el rival no llega a disparar")
end

function S.test_empate_gana_el_jugador()
    -- Mecha del jugador estalla en su inicio de turno mientras su quemadura lo deja a 0.
    local d = duel(EMPTY, EMPTY, 2, 10)
    d.player.burn_turns = 1
    d.player.fuses = { { turns = 1, damage = 10 } }
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(d.player.hp, 0); t.eq(d.rival.hp, 0)
    t.eq(d.winner, "player")
    t.eq(count(ev, "win"), 1)
end

function S.test_eventos_con_origen_destino_y_cantidad()
    local d = duel({ "doble" }, EMPTY)
    local ev = d:player_fire()
    t.eq(count(ev, "damage", { source = "player", target = "rival", amount = 2, bullet = "doble" }), 2)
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
            -- choices[step]: true = girar y disparar, "reload" = recargar; sin balas, recarga (R2.2).
            if choices[step] == "reload" or d:must_reload() then
                add(d:player_reload_close(d:player_reload_start()))
            else
                if choices[step] and d:can_spin() then add(d:player_spin()) end
                add(d:player_fire())
            end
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

-- R4.3: también con recargas voluntarias y obligatorias.
function S.test_determinismo_con_recargas()
    -- Los pasos impares son del jugador y los pares del rival.
    local choices = { true, false, "reload", false, false, false, "reload" }
    local a, da = play(42, choices)
    local b = play(42, choices)
    t.eq(a, b)
    t.truthy(da:is_over(), "el duelo de prueba termina")
    t.truthy(a:find("reload", 1, true), "hubo recarga")
    t.truthy(a ~= play(42, { true }), "recargar cambia el duelo")
end

-- Duel.resolve_shot (Spec 005, tarea 3.2): sobre copias sueltas de los combatientes, sin duelo,
-- da los mismos eventos que el disparo real entre "fire" y "spent", y no toca el duelo.
local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return setmetatable(out, getmetatable(v))
end

local function shot_events(ev)
    local out = {}
    for _, e in ipairs(ev) do
        if e.type == "fire" or e.type == "spent" or e.type == "win" or e.type == "turn" then break end
        out[#out + 1] = e.type .. ":" .. tostring(e.amount) .. ":" .. tostring(e.absorbed)
            .. ":" .. tostring(e.source) .. ":" .. tostring(e.bullet) .. ":" .. tostring(e.trait)
    end
    return table.concat(out, ",")
end

function S.test_resolve_shot_igual_al_disparo_sin_tocar_el_duelo()
    local cases = {
        { trait = "double_first_slot", bullets = { "plomo", "rebote" } },
        { trait = "chain_bonus", bullets = { "plomo", "plomo" }, fire_first = true },
        { bonus = { bullet_id = "plomo", amount = 1 }, bullets = { "plomo" } },
    }
    for _, c in ipairs(cases) do
        local pdef = def("J", 10, c.bullets)
        pdef.trait, pdef.bonus = c.trait, c.bonus
        local d = Duel.new(pdef, def("R", 30, EMPTY), 1)
        d.player.cylinder.pointer = 1
        if c.fire_first then d:player_fire(); d:rival_turn() end
        local p, r = copy(d.player), copy(d.rival)
        local cyl = p.cylinder
        local slot = cyl.pointer
        local hist, hp = #d.history, d.rival.hp
        local ev = Duel.resolve_shot(p, r, cyl:get(slot), slot, cyl:empty_count() + cyl:spent_count())
        t.eq(#d.history, hist, "no añade al historial")
        t.eq(d.rival.hp, hp, "no toca el duelo")
        t.truthy(#ev > 0, "hay eventos")
        local real = d:player_fire()
        table.remove(real, 1) -- "fire"
        t.eq(shot_events(ev), shot_events(real))
        t.eq(r.hp, d.rival.hp, "misma salud en la copia")
    end
end
return S
