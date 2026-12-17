-- Spec 012 R2.1 a R2.3, R2.11 y R7.2 (tarea 4): sorteo y aviso del suceso. Sin pago (tarea 5).
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Run = require("src.rules.run")
local Rng = require("src.rules.rng")
local Opponents = require("src.rules.opponents")
local Incidents = require("src.data.incidents")
local S = {}

local function def(bullet, hp)
    local b = {}
    for i = 1, 6 do b[i] = bullet or false end
    return { name = bullet and "P" or "R", hp = hp or 50, bullets = b }
end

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

-- Juega `turns` turnos del jugador (dispara o recarga si es obligatorio) con su rival.
local function play(d, turns)
    for _ = 1, turns do
        if d:is_over() then return end
        if d:must_reload() then
            d:player_reload_close(d:player_reload_start())
        else
            d:player_fire()
        end
        if d.phase == "rival" then d:rival_turn() end
    end
end

local function warns(d)
    local list = {}
    for i, ev in ipairs(d.history) do
        if ev.type == "incident_warn" then list[#list + 1] = i end
    end
    return list
end

local function seed_with(pred)
    for seed = 1, 500 do
        local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        if d.incident and pred(d.incident) then return seed end
    end
    error("ninguna semilla cumple")
end

-- Partida en el duelo n (racha n - 1) contra un rival fijo, con o sin jefe y condición.
local function run_at(n, mode, opponent, extra)
    local r = Run.new("chico", "revolver", 7, mode, extra)
    r.streak = n - 1
    r.opponent = opponent or Opponents.fixed("cobrador")
    return r
end

function S.test_datos_de_los_sucesos()
    t.eq(Incidents.from_duel, 3)
    t.eq(serial(Incidents.chance), "{1=1,2=2}")
    t.eq(Incidents.warn_turn_from, 2)
    t.eq(Incidents.warn_turn_to, 4)
    t.eq(#Incidents.list, 4)
    t.eq(Incidents.bandidos.pay.bullet, "plomo")
    t.eq(Incidents.bandidos.penalty.hp, 2)
    t.eq(Incidents.estampida.pay.bullet, "fogueo")
    t.eq(Incidents.estampida.penalty.hp, 3)
    t.eq(Incidents.granero.pay.not_bullet, "plomo")
    t.eq(Incidents.granero.penalty.burn_turns, 2)
    t.eq(Incidents.cazarrecompensas.pay.any, 2)
    t.eq(Incidents.cazarrecompensas.penalty.hp, 4)
end

function S.test_la_partida_solo_permite_suceso_desde_el_duelo_3_sin_jefe_ni_condicion()
    t.eq(run_at(1):incident_allowed(), false, "duelo 1")
    t.eq(run_at(2):incident_allowed(), false, "duelo 2")
    t.eq(run_at(3):incident_allowed(), true, "duelo 3")
    t.eq(run_at(4, "pvp"):incident_allowed(), true, "pvp")
    t.eq(run_at(4, "camino"):incident_allowed(), true, "camino")
    t.eq(run_at(5, "pve", Opponents.fixed("capitan")):incident_allowed(), false, "jefe")
    t.eq(run_at(4, "pve", Opponents.fixed("cobrador", "mediodia")):incident_allowed(), false, "condición")
    t.eq(run_at(4, "practice", nil, { rival = "cobrador" }):incident_allowed(), false, "práctica")
end

function S.test_nunca_hay_suceso_en_el_duelo_1_ni_en_practica()
    for seed = 1, 40 do
        local r = Run.new("chico", "revolver", seed)
        r:close_and_spin()
        t.eq(r.duel.incident, nil, "duelo 1, semilla " .. seed)
        local p = Run.new("chico", "revolver", seed, "practice", { rival = "cobrador" })
        p.streak = 5
        p:close_and_spin()
        t.eq(p.duel.incident, nil, "práctica, semilla " .. seed)
    end
end

function S.test_la_partida_pasa_el_permiso_al_duelo()
    local with, boss, cond = 0, 0, 0
    for seed = 1, 40 do
        local r = run_at(3)
        r.rng = Rng.new(seed)
        r:close_and_spin()
        if r.duel.incident then with = with + 1 end
        local b = run_at(5, "pve", Opponents.fixed("capitan"))
        b.rng = Rng.new(seed)
        b:close_and_spin()
        if b.duel.incident then boss = boss + 1 end
        local c = run_at(4, "pve", Opponents.fixed("cobrador", "mediodia"))
        c.rng = Rng.new(seed)
        c:close_and_spin()
        if c.duel.incident then cond = cond + 1 end
    end
    t.truthy(with > 0, "el duelo 3 saca algún suceso")
    t.eq(boss, 0, "con jefe")
    t.eq(cond, 0, "con condición")
end

function S.test_frecuencia_cerca_de_1_de_2_en_2000_duelos()
    local count, ids, turns = 0, {}, {}
    for seed = 1, 2000 do
        local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        if d.incident then
            count = count + 1
            ids[d.incident.id] = true
            turns[d.incident.warn_turn] = true
            t.truthy(d.incident.warn_turn >= 2 and d.incident.warn_turn <= 4, "turno del aviso")
        end
    end
    t.near(count / 2000, 0.5, 0.05, "frecuencia")
    for _, id in ipairs(Incidents.list) do t.truthy(ids[id], "sale " .. id) end
    t.truthy(turns[2] and turns[3] and turns[4], "salen los turnos 2, 3 y 4")
end

function S.test_sin_permiso_no_saca_numeros_de_mas()
    for seed = 1, 50 do
        local d = Duel.new(def("plomo"), def(), seed)
        local g = Rng.new(seed)
        g:random(6); g:random(6) -- los dos giros iniciales
        t.eq(d.rng:get_state(), g:get_state(), "solo los giros iniciales, semilla " .. seed)
        t.eq(d.incident, nil)
        local f = Duel.new(def("plomo"), def(), seed, nil, nil, nil, false)
        t.eq(serial(f.history), serial(d.history), "false igual que sin argumento")
        play(d, 10)
        play(f, 10)
        t.eq(serial(f.history), serial(d.history), "mismo duelo entero")
        t.eq(#warns(d), 0, "sin aviso")
    end
    -- Con permiso sí saca la tirada de probabilidad.
    local a = Duel.new(def("plomo"), def(), 3)
    local b = Duel.new(def("plomo"), def(), 3, nil, nil, nil, true)
    t.truthy(a.rng:get_state() ~= b.rng:get_state(), "con permiso hay tirada")
    t.eq(serial(a.history), serial(b.history), "los giros iniciales no cambian")
end

function S.test_misma_semilla_mismo_suceso_en_el_mismo_turno()
    for seed = 1, 60 do
        local a = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        local b = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        t.eq(serial(a.incident), serial(b.incident), "mismo sorteo")
        play(a, 6)
        play(b, 6)
        t.eq(serial(a.history), serial(b.history), "mismos eventos")
    end
end

function S.test_el_aviso_sale_una_vez_en_su_turno_con_el_pago_de_cada_lado()
    for _, turn in ipairs({ 2, 3, 4 }) do
        local seed = seed_with(function(inc) return inc.warn_turn == turn end)
        local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        play(d, 6)
        local list = warns(d)
        t.eq(#list, 1, "un solo aviso")
        local ev = d.history[list[1]]
        t.eq(ev.id, d.incident.id)
        t.eq(ev.due.player, turn + 1, "el jugador paga en su turno siguiente")
        t.eq(ev.due.rival, turn, "el rival paga en su turno siguiente")
        -- Va justo tras el inicio del turno warn_turn del jugador.
        local n = 0
        for i = 1, list[1] do
            local e = d.history[i]
            if e.type == "turn" and e.who == "player" then n = n + 1 end
        end
        t.eq(n, turn, "en el turno " .. turn .. " del jugador")
    end
end

function S.test_el_aviso_sale_tras_quemaduras_y_perdida_de_escudo()
    local seed = seed_with(function(inc) return inc.warn_turn == 2 end)
    local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
    d:player_fire()
    d.player.burn_turns = 1
    d.player.shield = 3
    d.player.fuses = {}
    local ev = d:rival_turn()
    local turn, burn, lost, warn
    for i, e in ipairs(ev) do
        if e.type == "turn" and e.who == "player" then turn = i end
        if e.type == "damage" and e.cause == "burn" then burn = i end
        if e.type == "shield_lost" and e.target == "player" then lost = i end
        if e.type == "incident_warn" then warn = i end
    end
    t.truthy(turn and burn and lost and warn, "salen los cuatro eventos")
    t.truthy(turn < burn and burn < lost and lost < warn, "orden: turno, quemadura, escudo, aviso")
end

function S.test_sin_aviso_si_el_duelo_acaba_al_empezar_el_turno()
    local seed = seed_with(function(inc) return inc.warn_turn == 2 end)
    local d = Duel.new(def("plomo", 1), def(), seed, nil, nil, nil, true)
    d:player_fire()
    d.player.burn_turns = 1
    d:rival_turn()
    t.truthy(d:is_over(), "la quemadura lo mata")
    t.eq(#warns(d), 0, "sin aviso")
end

return S
