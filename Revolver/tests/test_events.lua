-- Eventos del camino (Spec 004 R4, D-050): src/rules/events.lua y su paso por la partida.
local t = require("tests.t")
local Run = require("src.rules.run")
local Events = require("src.rules.events")
local Duel = require("src.rules.duel")
local Rng = require("src.rules.rng")
local Bot = require("src.rules.bot")
local Balance = require("src.data.run")
local S = {}

local Cfg = Balance.events

local function joined(list) return table.concat(list, ",") end

local function contains(list, x)
    for _, v in ipairs(list) do if v == x then return true end end
    return false
end

-- Partida real de El Chico en la fase "event" con el evento `id` abierto con su generador.
local function at_event(id, seed)
    local run = Run.new("chico", seed or 1)
    run.event = Events.open(id, run.rng)
    run.phase = "event"
    -- Lo que finish_duel deja para después del evento: ofertas y rival del duelo siguiente.
    run.reward = {}
    run.next_opponent, run.next_rival_id = run.opponent, run.rival_id
    return run
end

-- Elección no válida: devuelve nil y motivo, y no cambia salud, cartuchera, bonus, fase ni generador.
local function rejected(run, choice, what)
    local hp, list, state = run.hp, joined(run.bandolier:list()), run.rng:get_state()
    local ok, why = run:choose_event(choice)
    t.eq(ok, nil, what)
    t.truthy(type(why) == "string", "motivo: " .. what)
    t.eq(run.hp, hp, "salud intacta: " .. what)
    t.eq(joined(run.bandolier:list()), list, "cartuchera intacta: " .. what)
    t.eq(run.bonus_next_duel, nil, "sin bonus: " .. what)
    t.eq(run.phase, "event", "sigue en el evento: " .. what)
    t.eq(run.rng:get_state(), state, "el generador no avanza: " .. what)
end

-- R4.1: tras jefe no hay evento ni tirada; con victorias normales impares, chance y sin repetir
-- el anterior (el evento seguro de las pares se prueba en test_ritmo_camino.lua).
function S.test_roll_probabilidad_jefe_y_sin_repetir()
    local rng = Rng.new(7)
    local state = rng:get_state()
    t.eq(Events.roll(4, true, nil, rng), nil, "tras el jefe del duelo 5")
    t.eq(Events.roll(8, true, "saloon", rng), nil, "tras el jefe del duelo 10")
    t.eq(rng:get_state(), state, "tras un jefe no se tira")
    local hits, n, count = 0, 10000, {}
    for i = 1, n do
        local prev = Cfg.list[i % #Cfg.list + 1]
        local id = Events.roll(1, false, prev, rng)
        if id then
            hits = hits + 1
            t.truthy(id ~= prev, "no repite el anterior")
            count[id] = (count[id] or 0) + 1
        end
    end
    local want = n * Cfg.chance[1] / Cfg.chance[2]
    t.truthy(math.abs(hits - want) < n * 0.03, "frecuencia del evento: " .. hits .. " de " .. n)
    for _, id in ipairs(Cfg.list) do t.truthy((count[id] or 0) > want / #Cfg.list * 0.6, "sale " .. id) end
    local a, b = Rng.new(3), Rng.new(3)
    for s = 1, 50 do
        t.eq(Events.roll(s, false, "vendedor", a), Events.roll(s, false, "vendedor", b), "determinista")
    end
end

function S.test_open_ofertas_del_grupo_de_recompensa()
    for seed = 1, 30 do
        local rng = Rng.new(seed)
        for id, size in pairs({ vendedor = Cfg.vendedor.offer, diligencia = Cfg.diligencia.offer }) do
            local ev = Events.open(id, rng)
            t.eq(ev.id, id)
            t.eq(#ev.offer, size, id)
            local seen = {}
            for _, b in ipairs(ev.offer) do
                t.truthy(contains(Balance.reward_pool, b) and not seen[b], "distintas y del grupo")
                seen[b] = true
            end
        end
        local state = rng:get_state()
        t.eq(Events.open("saloon", rng).offer, nil)
        t.eq(Events.open("enterrador", rng).offer, nil)
        t.eq(rng:get_state(), state, "saloon y enterrador no tiran")
    end
    t.eq(pcall(Events.open, "nada", Rng.new(1)), false, "evento desconocido")
end

function S.test_vendedor_cambia_hasta_dos()
    local run = at_event("vendedor")
    local offer = run:event_info().offer
    local size = run.bandolier:size()
    rejected(run, { swaps = { { give = 1, take = 1 }, { give = 2, take = 2 }, { give = 3, take = 3 } } }, "tres cambios")
    rejected(run, { swaps = { { give = 1, take = 1 }, { give = 1, take = 2 } } }, "misma posición")
    rejected(run, { swaps = { { give = 1, take = 2 }, { give = 2, take = 2 } } }, "misma oferta")
    rejected(run, { swaps = { { give = size + 1, take = 1 } } }, "posición fuera")
    rejected(run, { swaps = { { give = 1, take = 5 } } }, "oferta fuera")
    rejected(run, { swaps = { { give = 1.5, take = 1 } } }, "posición no entera")
    rejected(run, { }, "sin swaps")
    rejected(run, "vende", "elección que no es tabla")
    local list = run.bandolier:list()
    rejected(run, { swaps = { { give = 2, take = 4 } } }, "el Plomo es fijo (D-123)")
    t.truthy(run:choose_event({ swaps = { { give = 5, take = 4 }, { give = 7, take = 1 } } }))
    t.eq(run.phase, "reward")
    list[5], list[7] = offer[4], offer[1]
    t.eq(joined(run.bandolier:list()), joined(list), "cambiadas en su sitio")
    t.eq(run.bandolier:size(), size, "mismo tamaño")

    local run2 = at_event("vendedor")
    local before = joined(run2.bandolier:list())
    t.truthy(run2:choose_event({ swaps = {} }), "no cambiar nada es válido")
    t.eq(joined(run2.bandolier:list()), before)
end

function S.test_diligencia_coger_una()
    local run = at_event("diligencia")
    local offer = run:event_info().offer
    rejected(run, { take = 4 }, "oferta fuera")
    rejected(run, { take = 1, discard = 1 }, "descarte sin cartuchera llena")
    t.truthy(run:choose_event({ take = 2 }))
    local list = run.bandolier:list()
    t.eq(list[#list], offer[2], "entra al final")
    t.eq(#list, 8)

    local full = at_event("diligencia")
    while not full.bandolier:is_full() do full.bandolier:add("lazo") end
    rejected(full, { take = 1 }, "llena sin descarte")
    rejected(full, { take = 1, discard = 11 }, "descarte fuera")
    rejected(full, { take = 1, discard = 1 }, "el Plomo es fijo (D-123)")
    local list = full.bandolier:list()
    t.truthy(full:choose_event({ take = 3, discard = 5 }))
    table.remove(list, 5)
    list[#list + 1] = offer[3] -- misma semilla que `run`: misma oferta
    t.eq(joined(full.bandolier:list()), joined(list), "sale la 1 y entra la elegida")
end

function S.test_diligencia_asalto()
    local run = at_event("diligencia")
    local offer = run:event_info().offer
    local hp = run.hp
    rejected(run, { rob = true, discards = { 1 } }, "descarte sin hacer falta")
    t.truthy(run:choose_event({ rob = true }))
    t.eq(run.hp, hp - Cfg.diligencia.rob_cost)
    t.eq(joined({ unpack(run.bandolier:list(), 8, 10) }), joined(offer), "las 3 al final")

    local weak = at_event("diligencia")
    weak.hp = 2
    t.truthy(weak:choose_event({ rob = true }))
    t.eq(weak.hp, 1, "no baja de 1")

    -- Cartuchera de 8: no cabe 1; llena (10): no caben las 3.
    local eight = at_event("diligencia")
    eight.bandolier:add("plata")
    rejected(eight, { rob = true }, "falta el descarte")
    rejected(eight, { rob = true, discards = { 1, 2 } }, "sobra un descarte")
    t.truthy(eight:choose_event({ rob = true, discards = { 8 } }))
    t.eq(eight.bandolier:size(), Balance.bandolier_max)
    t.eq(joined({ unpack(eight.bandolier:list(), 8, 10) }), joined(offer), "sale la Plata añadida y entran las 3")

    local full = at_event("diligencia", 2)
    local o2 = full:event_info().offer
    while not full.bandolier:is_full() do full.bandolier:add("lazo") end
    rejected(full, { rob = true, discards = { 5, 5, 6 } }, "descarte repetido")
    rejected(full, { rob = true, discards = { 5, 6, 11 } }, "descarte fuera")
    rejected(full, { rob = true, discards = { 10, 1, 5 } }, "el Plomo es fijo (D-123)")
    local list = full.bandolier:list()
    t.truthy(full:choose_event({ rob = true, discards = { 10, 6, 5 } }))
    local want = {}
    for i, id in ipairs(list) do if i ~= 6 and i ~= 5 and i ~= 10 then want[#want + 1] = id end end
    for _, id in ipairs(o2) do want[#want + 1] = id end
    t.eq(joined(full.bandolier:list()), joined(want), "salen las 3 elegidas y entran las 3")
end

function S.test_saloon_curar_o_bonus()
    local run = at_event("saloon")
    run.hp = run.character.hp - 1
    t.truthy(run:choose_event({ heal = true }))
    t.eq(run.hp, run.character.hp, "cura sin pasar del máximo")
    local low = at_event("saloon")
    low.hp = 3
    t.truthy(low:choose_event({ heal = true }))
    t.eq(low.hp, 3 + Cfg.saloon.heal)

    local b = at_event("saloon")
    b.hp = 8
    rejected(b, { bonus = "plata" }, "bala que no tiene")
    b.bandolier:add("esquiva")
    rejected(b, { bonus = "esquiva" }, "Esquiva no tiene número")
    rejected(b, { bonus = 3 }, "id no válido")
    t.truthy(b:choose_event({ bonus = "plomo" }))
    t.eq(b.hp, 8 - Cfg.saloon.cost)
    t.eq(b.bonus_next_duel.bullet_id, "plomo")
    t.eq(b.bonus_next_duel.amount, Cfg.saloon.bonus)

    local poor = at_event("saloon")
    poor.hp = Cfg.saloon.cost
    rejected(poor, { bonus = "plomo" }, "el pago dejaría la salud en 0")
    poor.hp = Cfg.saloon.cost + 1
    t.truthy(poor:choose_event({ bonus = "plomo" }), "queda en 1")
    t.eq(poor.hp, 1)
end

-- El bonus entra en el duelo siguiente (Duel.new) y solo en ese.
function S.test_bonus_del_saloon_en_el_duelo_siguiente()
    local plomos = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }
    local rival = { name = "R", hp = 60, bullets = { false, false, false, false, false, false } }
    local function first_hit(bonus)
        local d = Duel.new({ name = "J", hp = 20, bullets = plomos, bonus = bonus }, rival, 1)
        for _, e in ipairs(d:player_fire()) do
            if e.type == "damage" and e.target == "rival" then return e.amount end
        end
    end
    t.eq(first_hit(nil), 4)
    t.eq(first_hit({ bullet_id = "plomo", amount = 2 }), 6, "+2 a la bala elegida")
    t.eq(first_hit({ bullet_id = "fuego", amount = 2 }), 4, "otra bala no cambia")

    local run = at_event("saloon")
    t.truthy(run:choose_event({ bonus = "plomo" }))
    run:skip_reward()
    run:close_and_spin()
    t.eq(run.duel.player.bonus.bullet_id, "plomo", "el duelo recibe el bonus")
    t.eq(run.bonus_next_duel, nil, "se gasta en ese duelo")
end

function S.test_enterrador()
    local run = at_event("enterrador")
    local size = run.bandolier:size()
    rejected(run, { remove = 0 }, "posición 0")
    rejected(run, { remove = size + 1 }, "posición fuera")
    local list = run.bandolier:list()
    t.truthy(run:choose_event({ remove = 3 }))
    table.remove(list, 3)
    t.eq(joined(run.bandolier:list()), joined(list))
    t.eq(run.bandolier:size(), size - 1)

    local six = at_event("enterrador")
    while six.bandolier:size() > Cfg.enterrador.min do six.bandolier:remove(1) end
    rejected(six, { remove = 1 }, "la cartuchera no baja del mínimo")
    six:skip_event()
    t.eq(six.phase, "reward", "no hacer nada pasa a la recompensa")
end

-- R4.1 y R1.4 en la partida: el evento sale antes de la recompensa, nunca tras un jefe ni dos
-- iguales seguidos, y la misma semilla con las mismas decisiones da la misma racha.
local function trace(seed)
    local run = Run.new("chico", seed)
    local c = {}
    for k, v in pairs(run.character) do c[k] = v end
    c.hp = 300
    run.character, run.hp = c, 300
    local out, events, last = {}, 0, nil
    for n = 1, 15 do
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase == "event" then
            local ev = run:event_info()
            events = events + 1
            t.truthy(n % 5 ~= 0, "sin evento tras jefe")
            t.truthy(ev.id ~= last, "no repite el anterior")
            t.eq(pcall(run.reward_options, run), false, "el evento va antes de la recompensa")
            last = ev.id
            out[#out + 1] = ev.id .. ":" .. joined(ev.offer or {})
            local ok
            if ev.id == "enterrador" then
                ok = run:choose_event({ remove = 1 })
            elseif ev.id == "saloon" then
                ok = run:choose_event({ heal = true })
            elseif ev.id == "vendedor" then
                ok = run:choose_event({ swaps = { { give = 1, take = 1 } } })
            else
                ok = run:choose_event({ take = 1, discard = run.bandolier:is_full() and 1 or nil })
            end
            if not ok then run:skip_event() end -- el enterrador con 6 balas
            t.eq(run.phase, "reward")
        end
        out[#out + 1] = joined(run:reward_options()) .. "/" .. run.hp .. "/" .. joined(run.bandolier:list())
        Bot.choose_reward(run)
    end
    return table.concat(out, "|"), events
end

function S.test_eventos_en_la_partida_y_determinismo()
    local total, differ, first = 0, false, nil
    for seed = 1, 6 do
        local a, n = trace(seed)
        t.eq(a, (trace(seed)), "semilla " .. seed)
        total = total + n
        if first and first ~= a then differ = true end
        first = first or a
    end
    t.truthy(total > 0, "salen eventos")
    t.truthy(differ, "semillas distintas, partidas distintas")
end

function S.test_sin_evento_no_hay_fase_event()
    local run = Run.new("chico", 1)
    t.eq(pcall(run.event_info, run), false)
    t.eq(pcall(run.skip_event, run), false)
    t.eq(pcall(run.choose_event, run, { heal = true }), false)
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
