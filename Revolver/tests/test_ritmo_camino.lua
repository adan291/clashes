-- Ritmo del camino (Spec 009 R4.1, R4.2; D-099): evento seguro cada events.every victorias contra
-- rivales que no son jefe, probabilidad en las demás, sin repetir el evento anterior, y
-- condiciones del duelo que no se repiten en dos duelos seguidos.
local t = require("tests.t")
local Run = require("src.rules.run")
local Events = require("src.rules.events")
local Conditions = require("src.rules.conditions")
local Rng = require("src.rules.rng")
local Balance = require("src.data.run")
local S = {}

local Cfg = Balance.events

-- Gana el duelo cargado sin jugarlo (lo que se prueba es el camino, no el duelo) y lo cierra.
local function win(run)
    assert(run:close_and_spin())
    run.duel.phase, run.duel.winner = "over", "player"
    run:finish_duel()
end

-- Recorre `wins` victorias con la semilla dada. Devuelve, por cada victoria, { boss, normal,
-- event, condition } (condition: la del duelo jugado).
local function path(seed, wins, mode)
    local run = Run.new("chico", "revolver", seed, mode)
    local out = {}
    for _ = 1, wins do
        local boss, cond = run.opponent.boss and true or false, run.opponent.condition
        win(run)
        out[#out + 1] = { boss = boss, normal = run.normal_wins, event = run.event and run.event.id, condition = cond }
        if run.phase == "event" then run:skip_event() end
        run:skip_reward()
    end
    return out, run
end

function S.test_roll_seguro_en_victorias_normales_pares()
    local rng = Rng.new(11)
    for _, n in ipairs({ 2, 4, 6, 8, 10, 12 }) do
        for _, prev in ipairs({ "vendedor", "diligencia", "saloon", "enterrador" }) do
            local before = rng:get_state()
            local id = Events.roll(n, false, prev, rng)
            t.truthy(id ~= nil, "evento seguro con " .. n .. " victorias normales")
            t.truthy(id ~= prev, "no repite " .. prev)
            -- Seguro: solo la tirada que elige, no la de probabilidad.
            local again = Rng.new(1)
            again:set_state(before)
            again:random(#Cfg.list - 1)
            t.eq(again:get_state(), rng:get_state(), "una sola tirada")
        end
        t.eq(Events.roll(n, true, nil, rng), nil, "tras un jefe nunca, aunque sea par")
    end
end

function S.test_partida_evento_tras_cada_par_de_victorias_normales()
    for seed = 1, 40 do
        local out = path(seed, 14)
        local prev
        for i, w in ipairs(out) do
            if w.boss then
                t.eq(w.event, nil, "sin evento tras el jefe del duelo " .. i)
                t.eq(w.normal, out[i - 1] and out[i - 1].normal or 0, "el jefe no cuenta como victoria normal")
            else
                t.eq(w.normal, (out[i - 1] and out[i - 1].normal or 0) + 1, "victoria normal " .. i)
                if w.normal % Cfg.every == 0 then
                    t.truthy(w.event ~= nil, "semilla " .. seed .. ": evento seguro tras el duelo " .. i)
                end
            end
            if w.event then
                t.truthy(w.event ~= prev, "semilla " .. seed .. ": no repite el evento anterior")
                prev = w.event
            end
        end
        -- Con jefes en los duelos 5 y 10, las victorias normales pares son los duelos 2, 4, 7, 9, 12, 14.
        t.eq(out[5].boss and out[10].boss, true, "jefes en 5 y 10")
        for _, d in ipairs({ 2, 4, 7, 9, 12, 14 }) do t.truthy(out[d].event ~= nil, "evento tras el duelo " .. d) end
    end
end

function S.test_probabilidad_en_las_victorias_normales_impares()
    local hits, n = 0, 0
    for seed = 1, 400 do
        local out = path(seed, 4)
        for _, i in ipairs({ 1, 3 }) do
            n = n + 1
            if out[i].event then hits = hits + 1 end
        end
    end
    local want = n * Cfg.chance[1] / Cfg.chance[2]
    t.truthy(math.abs(hits - want) < n * 0.06, "frecuencia en impares: " .. hits .. " de " .. n)
end

function S.test_pvp_sin_eventos()
    local out = path(5, 6, "pvp")
    for i, w in ipairs(out) do t.eq(w.event, nil, "PvP sin evento tras el duelo " .. i) end
end

function S.test_condiciones_sin_repetir_seguidas()
    local seen = 0
    for seed = 1, 80 do
        local out = path(seed, 14)
        for i = 2, #out do
            local a, b = out[i - 1].condition, out[i].condition
            if a and b then t.truthy(a ~= b, "semilla " .. seed .. ": " .. a .. " seguida en los duelos " .. (i - 1) .. " y " .. i) end
            if b then seen = seen + 1 end
        end
    end
    t.truthy(seen > 0, "salen condiciones")
end

-- El jefe conserva siempre la suya (Spec 004 R3.1): es el duelo anterior el que la evita.
function S.test_el_duelo_antes_del_jefe_no_saca_su_condicion()
    local rng = Rng.new(1)
    local state = rng:get_state()
    t.eq(Conditions.roll(5, true, { condition = "mediodia" }, rng, "tormenta"), "mediodia", "el jefe trae la suya")
    t.eq(rng:get_state(), state, "los jefes no tiran")
    for _ = 1, 3000 do
        local c = Conditions.roll(4, false, nil, rng, "tormenta", "mediodia")
        t.truthy(c == nil or c == "emboscada", "ni la anterior ni la del jefe: " .. tostring(c))
    end
end

function S.test_condicion_tras_duelo_sin_condicion_puede_volver()
    -- La anterior es la del duelo inmediatamente anterior: sin condición, vale cualquiera.
    local rng = Rng.new(2)
    local got = {}
    for _ = 1, 3000 do
        local c = Conditions.roll(3, false, nil, rng, nil)
        if c then got[c] = true end
    end
    for _, id in ipairs(Balance.conditions) do t.truthy(got[id], "sale " .. id .. " sin anterior") end
end

function S.test_desafio_del_dia_no_repite_su_condicion_en_el_duelo_2()
    for seed = 1, 60 do
        local run = Run.new("chico", "revolver", seed, "daily")
        local first = run.opponent.condition
        win(run)
        if first then t.truthy(run.next_opponent.condition ~= first, "semilla " .. seed .. ": repite " .. first) end
    end
end

function S.test_determinista_con_semilla()
    for seed = 1, 10 do
        local a, b = path(seed, 12), path(seed, 12)
        for i = 1, #a do
            t.eq(a[i].event, b[i].event, "evento " .. i)
            t.eq(a[i].condition, b[i].condition, "condición " .. i)
        end
    end
end

return S
