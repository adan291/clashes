-- Cola de animación: reproduce los eventos de las reglas sin cambiar el resultado (R8.6),
-- bloquea mientras tiene pasos y termina en reposo.
local t = require("tests.t")
local Anim = require("src.ui.anim")
local Text = require("src.ui.text")
local Duel = require("src.rules.duel")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")

local S = {}

local DT = 1 / 60

-- Avanza a 60 fps hasta que la cola termina. Devuelve los segundos simulados.
local function drain(a)
    local time = 0
    while a:busy() do
        a:update(DT)
        time = time + DT
        if time > 120 then error("la animación no termina") end
    end
    return time
end

local function same_as_rules(a, d, msg)
    for _, side in ipairs({ "player", "rival" }) do
        local s, f = a.shown[side], d[side]
        t.eq(s.hp, f.hp, msg .. " " .. side .. " salud")
        t.eq(s.shield, f.shield, msg .. " " .. side .. " escudo")
        t.eq(s.burn_turns, f.burn_turns, msg .. " " .. side .. " quemadura")
        t.eq(#s.fuses, #f.fuses, msg .. " " .. side .. " mechas")
        for i, fuse in ipairs(f.fuses) do
            t.eq(s.fuses[i].turns, fuse.turns, msg .. " " .. side .. " turnos de mecha " .. i)
        end
        t.eq(s.pointer, f.cylinder.pointer, msg .. " " .. side .. " puntero")
        t.eq(a.rot[side], f.cylinder.pointer, msg .. " " .. side .. " tambor en reposo")
    end
end

-- Duelos enteros de ambos personajes contra ambos rivales: tras cada acción, al vaciarse la cola
-- y antes de sync(), lo mostrado coincide con las reglas solo a partir de los eventos.
function S.test_replay_matches_rules()
    local checks = 0
    for _, cid in ipairs(Characters.order) do
        for _, rid in ipairs(Rivals.order) do
            for seed = 1, 15 do
                local d, ev = Duel.new(Characters[cid], Rivals[rid], seed)
                local a = Anim.new()
                a:reset(d)
                a:push(ev)
                a:finish()
                same_as_rules(a, d, cid .. "/" .. rid .. "/" .. seed .. " inicio")
                local guard = 0
                while not d:is_over() do
                    guard = guard + 1
                    if guard > 200 then error("duelo sin fin") end
                    if d.phase == "player" then a:push(Bot.player_step(d)) else a:push(d:rival_turn()) end
                    drain(a)
                    same_as_rules(a, d, cid .. "/" .. rid .. "/" .. seed .. " paso " .. guard)
                    checks = checks + 1
                end
            end
        end
    end
    t.truthy(checks > 100, "se han comprobado pocos pasos: " .. checks)
end

function S.test_blocks_until_queue_is_played()
    local d, ev = Duel.new(Characters.chico, Rivals.forastero, 3)
    local a = Anim.new()
    a:reset(d)
    a:push(ev)
    t.truthy(a:busy(), "con eventos en cola está ocupada")
    local expected = a:remaining()
    local time = drain(a)
    t.truthy(time >= expected - DT, "termina antes de tiempo: " .. time .. " < " .. expected)
    t.truthy(time <= expected + 0.5, "tarda demasiado: " .. time)
    t.truthy(not a:busy(), "vacía")
end

function S.test_exchange_takes_a_readable_time()
    -- Un disparo del jugador y la respuesta del rival: ni instantáneo ni pesado.
    local d, ev = Duel.new(Characters.chico, Rivals.forastero, 5)
    local a = Anim.new()
    a:reset(d)
    a:push(ev)
    a:finish()
    a:push(d:player_fire())
    a:push(d:rival_turn())
    local time = a:remaining()
    t.truthy(time >= 1.0 and time <= 3.5, "intercambio de " .. time .. " s")
end

function S.test_log_lines_arrive_in_order_with_their_event()
    local run, ev = Run.new("chico", 7)
    local d = run.duel
    local names = { player = run.character.name, rival = d.rival.name }
    local a = Anim.new()
    local log = {}
    a.on_line = function(line) log[#log + 1] = line end
    a:reset(d)
    a:push(ev, Text.describe(ev, names))
    a:finish()
    local fire_ev = d:player_fire()
    local lines, starts = Text.describe(fire_ev, names)
    t.eq(#lines, 1)
    a:push(fire_ev, lines, starts)
    t.eq(#log, 0, "nada antes de reproducir")
    a:update(DT)
    t.eq(#log, 1, "la línea del disparo sale con el evento fire")
    t.eq(log[1], lines[1])

    local all = {}
    local expected = {}
    while not d:is_over() do
        local step = d.phase == "player" and Bot.player_step(d) or d:rival_turn()
        local l, s = Text.describe(step, names)
        for _, line in ipairs(l) do expected[#expected + 1] = line end
        a:push(step, l, s)
        for _, e in ipairs(step) do all[#all + 1] = e end
    end
    log = {}
    a.on_line = function(line) log[#log + 1] = line end
    drain(a)
    t.eq(#log, #expected, "todas las líneas")
    for i = 1, #expected do t.eq(log[i], expected[i], "línea " .. i) end
    t.eq(a.winner, d.winner, "la animación anuncia el mismo ganador")
end

function S.test_animation_does_not_touch_the_duel()
    local d, ev = Duel.new(Characters.tahur, Rivals.cuatrero, 11)
    local a = Anim.new()
    a:reset(d)
    a:push(ev)
    local before = { d.player.hp, d.rival.hp, d.player.cylinder.pointer, d.rival.cylinder.pointer, #d.history, d.phase }
    drain(a)
    a:sync(d)
    local after = { d.player.hp, d.rival.hp, d.player.cylinder.pointer, d.rival.cylinder.pointer, #d.history, d.phase }
    for i = 1, #before do t.eq(after[i], before[i], "campo " .. i) end
end

function S.test_effects_return_to_rest()
    local d, ev = Duel.new(Characters.chico, Rivals.cuatrero, 2)
    local a = Anim.new()
    a:reset(d)
    a:push(ev)
    a:finish()
    for _ = 1, 3 do
        if d:is_over() then break end
        a:push(d:player_fire())
        if d.phase == "rival" then a:push(d:rival_turn()) end
    end
    drain(a)
    for _ = 1, math.ceil(1 / Anim.TRAUMA_DECAY / DT) + 1 do a:update(DT) end
    t.eq(a.trauma, 0, "la sacudida se apaga")
    local x, y = a:shake(10, 10)
    t.eq(x, 0)
    t.eq(y, 0)
    for _ = 1, 120 do a:update(DT) end
    t.eq(#a.floaters, 0, "los textos flotantes desaparecen")
    for _, side in ipairs({ "player", "rival" }) do
        t.eq(a.bar[side], a.shown[side].hp, side .. " barra en su valor")
        t.eq(a.ghost[side], a.shown[side].hp, side .. " rastro en su valor")
        t.eq(a.flash[side], 0)
        t.eq(a.muzzle[side], 0)
    end
end

function S.test_spin_turns_forward_and_hides_until_it_stops()
    local d, ev = Duel.new(Characters.chico, Rivals.forastero, 4)
    local a = Anim.new()
    a:reset(d)
    a:push(ev)
    a:finish()
    local from = a.rot.player
    a:push(d:player_spin())
    a:update(DT)
    t.truthy(a.spinning.player, "girando")
    t.eq(a:view_pointer("player"), from, "mientras gira se usa el puntero anterior")
    local prev = a.rot.player
    for _ = 1, 20 do
        a:update(DT)
        t.truthy(a.rot.player >= prev, "el tambor no retrocede")
        prev = a.rot.player
    end
    drain(a)
    t.truthy(not a.spinning.player, "parado")
    t.eq(a.rot.player, d.player.cylinder.pointer)
end

return S
