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
local Weapons = require("src.data.weapons")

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
        -- Spec 003 R10.1/R10.2: gastadas, contenido tras recargar y balas sin gastar.
        for i = 1, f.cylinder:size() do
            t.eq(s.slots[i], f.cylinder:get(i) or false, msg .. " " .. side .. " recámara " .. i)
            t.eq(s.spent[i], f.cylinder:is_spent(i), msg .. " " .. side .. " gastada " .. i)
        end
        t.eq(a:live_count(side), f.cylinder:live_count(), msg .. " " .. side .. " balas sin gastar")
    end
end

-- Duelos enteros de ambos personajes contra ambos rivales: tras cada acción, al vaciarse la cola
-- y antes de sync(), lo mostrado coincide con las reglas solo a partir de los eventos.
function S.test_replay_matches_rules()
    local checks, reloads = 0, 0
    for _, cid in ipairs(Characters.sim_order) do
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
                    local step = (d.phase == "player" or d.phase == "choose") and Bot.player_step(d) or d:rival_turn()
                    for _, e in ipairs(step) do if e.type == "reload" then reloads = reloads + 1 end end
                    a:push(step)
                    drain(a)
                    same_as_rules(a, d, cid .. "/" .. rid .. "/" .. seed .. " paso " .. guard)
                    checks = checks + 1
                end
            end
        end
    end
    t.truthy(checks > 100, "se han comprobado pocos pasos: " .. checks)
    t.truthy(reloads > 0, "ningún duelo tuvo recarga")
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
    local run = Run.new("chico", 7)
    local ev = run:close_and_spin()
    local d = run.duel
    local names = { player = run.character.name, rival = d.rival.name }
    local a = Anim.new()
    local log = {}
    a.on_line = function(line) log[#log + 1] = line end
    a:reset(d)
    a:push(ev, Text.describe(ev, names))
    a:finish()
    t.truthy(#log >= 1, "el giro inicial tiene su línea (Spec 009 R4.3)")
    log = {}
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
    local guard = 0
    while not d:is_over() do
        guard = guard + 1
        if guard > 200 then error("duelo sin fin") end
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

-- Giro de ruleta (Spec 002 R6) ------------------------------------------------------------------

local SpinData = require("src.data.spin")

function S.test_curva_de_frenado_monotona()
    t.eq(Anim.ease_out(0), 0)
    t.eq(Anim.ease_out(1), 1)
    local N = 200
    local prev, prev_v = 0, math.huge
    for i = 1, N do
        local y = Anim.ease_out(i / N)
        local v = y - prev
        t.truthy(v >= 0, "la curva no retrocede en " .. i)
        t.truthy(v <= prev_v + 1e-12, "la velocidad no crece en " .. i)
        prev, prev_v = y, v
    end
    local v0 = Anim.ease_out(1 / N) * N
    t.truthy(v0 > 2, "arranca rápido: " .. v0 .. " veces la velocidad media")
    t.truthy((1 - Anim.ease_out(1 - 1 / N)) * N < 0.01, "llega casi parado")
end

-- Reproduce frame a frame y registra los avisos del giro de cada lado.
local function record(a)
    local log = { player = {}, rival = {} }
    a.on_spin = function(kind, side, slot) table.insert(log[side], { kind = kind, slot = slot }) end
    return log
end

-- Comprueba un giro: n-1 clics por las recámaras que pasan (en orden) y un golpe en ev.slot.
local function check_spin(log, from, ev, laps, msg)
    local n = Weapons.revolver.capacity
    local delta = (ev.slot - from) % n + n * laps
    t.eq(#log, delta, msg .. " avisos")
    for k = 1, delta - 1 do
        t.eq(log[k].kind, "tick", msg .. " clic " .. k)
        t.eq(log[k].slot, (from + k - 1) % n + 1, msg .. " recámara del clic " .. k)
    end
    t.eq(log[delta].kind, "stop", msg .. " golpe al final")
    t.eq(log[delta].slot, ev.slot, msg .. " para en la recámara de las reglas")
end

function S.test_ruleta_termina_en_la_recamara_de_las_reglas_con_un_clic_por_recamara()
    local spins = 0
    for _, cid in ipairs(Characters.order) do
        for seed = 1, 30 do
            local d, ev = Duel.new(Characters[cid], Rivals.forastero, seed)
            local a = Anim.new()
            a:reset(d)
            local log = record(a)
            a:push(ev)
            if d:can_choose_spin() then
                -- El Tahúr elige su giro inicial (R6.2): el tambor rueda hasta la opción elegida.
                local cev = d:player_choose_spin(1 + seed % 2)
                a:push(cev)
                drain(a)
                check_spin(log.player, 1, cev[1], SpinData.chosen.laps, cid .. "/" .. seed .. " inicio elegido")
            else
                drain(a)
                check_spin(log.player, 1, ev[1], SpinData.start.laps, cid .. "/" .. seed .. " inicio jugador")
            end
            check_spin(log.rival, 1, ev[2], SpinData.start.laps, cid .. "/" .. seed .. " inicio rival")
            t.eq(a.rot.player, d.player.cylinder.pointer, "tambor del jugador en la recámara de las reglas")
            t.eq(a.rot.rival, d.rival.cylinder.pointer, "tambor del rival en la recámara de las reglas")
            spins = spins + 2

            -- Giro voluntario (El Chico) o elegido (El Tahúr).
            local from = d.player.cylinder.pointer
            log = record(a)
            local sev = d:player_spin()
            local kind = "voluntary"
            if d:can_choose_spin() then
                a:push(sev)
                sev = d:player_choose_spin(1 + seed % 2)
                kind = "chosen"
            end
            a:push(sev)
            drain(a)
            local spin_ev
            for _, e in ipairs(sev) do if e.type == "spin" then spin_ev = e end end
            check_spin(log.player, from, spin_ev, SpinData[kind].laps, cid .. "/" .. seed .. " " .. kind)
            t.eq(#log.rival, 0, "el rival no gira")
            t.eq(a.rot.player, d.player.cylinder.pointer, "para donde dicen las reglas tras " .. kind)
            spins = spins + 1
        end
    end
    t.truthy(spins >= 180, "giros comprobados: " .. spins)
end

function S.test_ruleta_frena_frame_a_frame()
    local d, ev = Duel.new(Characters.chico, Rivals.forastero, 9)
    local a = Anim.new()
    a:reset(d)
    a:push(ev)
    a:finish()
    a:push(d:player_spin())
    a:update(DT) -- empieza el paso del giro
    local prev, prev_v = a.rot.player, math.huge
    local frames = 0
    while a.spinning.player do
        a:update(DT)
        local v = a.rot.player - prev
        if a.spinning.player then
            t.truthy(v >= 0, "no retrocede")
            t.truthy(v <= prev_v + 1e-9, "frena: " .. v .. " > " .. prev_v)
            prev_v = v
        end
        prev = a.rot.player
        frames = frames + 1
        if frames > 600 then error("el giro no para") end
    end
    t.truthy(frames >= SpinData.voluntary.dur * 60 - 2, "dura lo configurado: " .. frames .. " frames")
end

function S.test_ruleta_no_cambia_el_resultado_y_saltar_no_suena()
    local d, ev = Duel.new(Characters.chico, Rivals.cuatrero, 13)
    local a = Anim.new()
    a:reset(d)
    local log = record(a)
    a:push(ev)
    a:finish()
    t.eq(#log.player + #log.rival, 0, "finish() no emite clics")
    local pointer, hp = d.player.cylinder.pointer, d.player.hp
    a:push(d:player_spin())
    pointer = d.player.cylinder.pointer
    drain(a)
    t.eq(d.player.cylinder.pointer, pointer, "la animación no mueve el tambor real")
    t.eq(d.player.hp, hp)
    t.eq(a.ticks.player, #log.player - 1, "contador de clics")
end

-- Poses de los pistoleros (Spec 006, R1.3 y R1.4): salen solo de los eventos.
local function new_anim()
    local d = Duel.new(Characters.chico, Rivals.forastero, 1)
    local a = Anim.new()
    a:reset(d)
    return a, d
end

function S.test_pose_por_evento()
    local a = new_anim()
    t.eq(a.pose.player.name, "idle")
    a:apply({ type = "fire", who = "player", slot = 1, bullet = "plomo" })
    t.eq(a.pose.player.name, "fire", "disparar una bala")
    a:apply({ type = "damage", target = "rival", amount = 2, absorbed = 0 })
    t.eq(a.pose.rival.name, "hit", "recibir daño")
    a:apply({ type = "damage", target = "player", amount = 0, absorbed = 1 })
    t.eq(a.pose.player.name, "fire", "el escudo lo para todo: sin pose de daño")
    a:apply({ type = "reload", who = "rival", bullets = { "plomo" } })
    t.eq(a.pose.rival.name, "reload", "recargar")
    a:apply({ type = "fire", who = "player", slot = 2, bullet = nil })
    t.eq(a.pose.player.name, "fire", "la recámara vacía no cambia la pose")
    a:apply({ type = "win", who = "player" })
    t.eq(a.pose.player.name, "win")
    t.eq(a.pose.rival.name, "dead")
    a:apply({ type = "damage", target = "rival", amount = 1, absorbed = 0 })
    t.eq(a.pose.rival.name, "dead", "muerto no vuelve a moverse")
end

function S.test_pose_vuelve_a_quieto_y_final_se_queda()
    local a = new_anim()
    a:apply({ type = "fire", who = "player", slot = 1, bullet = "plomo" })
    for _ = 1, 120 do a:update(DT) end
    t.eq(a.pose.player.name, "idle", "tras disparar vuelve a quieto")
    a:apply({ type = "win", who = "rival" })
    for _ = 1, 600 do a:update(DT) end
    t.eq(a.pose.player.name, "dead")
    t.eq(a.pose.rival.name, "win")
end

-- Un duelo entero saltado con finish(): las poses finales son las del ganador real, y las poses
-- no cambian el duelo.
function S.test_poses_al_final_del_duelo()
    for seed = 1, 20 do
        local run = Run.new("chico", seed)
        local ev = assert(run:close_and_spin())
        local a = Anim.new()
        a:reset(run.duel)
        a:push(ev)
        a:finish()
        local evs = Bot.play_duel(run.duel)
        local winner = run.duel.winner
        if type(evs) == "table" then a:push(evs) end
        a:finish()
        a:sync(run.duel)
        t.eq(run.duel.winner, winner, "la animación no cambia el ganador")
        t.eq(a.pose[winner].name, "win", "semilla " .. seed)
        t.eq(a.pose[winner == "player" and "rival" or "player"].name, "dead", "semilla " .. seed)
    end
end

return S
