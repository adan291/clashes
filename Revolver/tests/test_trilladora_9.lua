-- Spec 014 R1 y R9 (tarea 8): Trilladora con 9 recámaras. Una ráfaga es un turno (R1.3), la
-- secuencia con la cartuchera inicial sin regla nueva (R1.4, opción A), fotos de 6 recámaras (R1.7),
-- determinismo y repetición.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Replay = require("src.rules.replay")
local Run = require("src.rules.run")
local Opponents = require("src.rules.opponents")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Characters = require("src.data.characters")
local Townsfolk = require("src.data.townsfolk")
local Photos = require("src.photos")
local S = {}
local G = Weapons.gatling
local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end
local function of_type(events, ty, who)
    local out = {}
    for _, e in ipairs(events) do
        if e.type == ty and (who == nil or e.who == who or e.target == who) then out[#out + 1] = e end
    end
    return out
end
local function join(a, b)
    local out = {}
    for _, e in ipairs(a) do out[#out + 1] = e end
    for _, e in ipairs(b) do out[#out + 1] = e end
    return out
end
-- Rival con revólver vacío: solo hace clic o recarga.
local function duel(bullets, seed)
    local d, ev = Duel.new({ name = "P", hp = 60, bullets = bullets }, { name = "R", hp = 200, bullets = {} },
        seed or 1, G, nil, Weapons.revolver)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3; test_primer_turno.lua)
    return d, ev
end
-- R1.3: tras una ráfaga de 3 con el rival quemado 2 turnos y una mecha de 2, la quemadura del rival
-- baja a 1 al empezar su turno y la mecha baja a 1 al empezar el del tirador: 1 por ráfaga, no 3.
function S.test_una_rafaga_es_un_turno()
    local d = duel(rep("plomo", 9))
    d.rival.burn_turns = 2
    d.player.fuses = { { turns = 2, damage = 6 } }
    local turns = d.player.turns
    local fev = d:player_fire()
    t.eq(#of_type(fev, "fire", "player"), 3, "ráfaga de 3")
    local ev = join(fev, d:rival_turn())
    local burns = 0
    for _, e in ipairs(ev) do
        if e.type == "damage" and e.cause == "burn" and e.target == "rival" then burns = burns + 1 end
    end
    t.eq(burns, 1, "una quemadura por la ráfaga entera"); t.eq(d.rival.burn_turns, 1)
    t.eq(#of_type(ev, "fuse_tick"), 1, "la mecha avanza una vez"); t.eq(d.player.fuses[1].turns, 1)
    t.eq(d.player.turns, turns + 1, "turns sube 1 por ráfaga")
    t.eq(d.phase, "player")
end
-- R1.4 (opción A): con la cartuchera de antes (5 balas en 9 recámaras), ráfaga, turno caliente
-- (espera), ráfaga con un clic y recarga obligatoria en el turno caliente, sin espera extra.
function S.test_secuencia_con_la_cartuchera_inicial()
    local run = Run.new("chico", "gatling", 3)
    local live = 0
    for i = 1, G.capacity do if run.bullets[i] then live = live + 1 end end
    t.eq(#run.bullets, 9); t.eq(live, 8, "8 balas en 9 recámaras (Spec 016 R8)")
    -- La secuencia se comprueba con las 5 de antes de start_extra (recámaras 6 a 8 vacías).
    local five = {}
    for i = 1, G.capacity do five[i] = i <= 5 and run.bullets[i] or false end
    local d = duel(five)
    local seq = {}
    -- 1: ráfaga.
    local ev = d:player_fire()
    t.eq(#of_type(ev, "fire", "player"), 3); t.eq(#of_type(ev, "click"), 0)
    t.eq(#of_type(ev, "hot", "player"), 1)
    seq[#seq + 1] = "rafaga"
    d:rival_turn()
    -- 2: turno caliente con balas por delante: espera.
    t.truthy(d:is_hot("player")); t.truthy(not d:must_reload()); t.truthy(d:can_wait())
    d:player_wait(); seq[#seq + 1] = "espera"
    d:rival_turn()
    -- 3: ráfaga con las balas 4 y 5 y un hueco.
    t.truthy(d:can_fire())
    ev = d:player_fire()
    t.eq(#of_type(ev, "fire", "player"), 3); t.eq(#of_type(ev, "click"), 1, "un clic")
    t.eq(#of_type(ev, "hot", "player"), 1)
    seq[#seq + 1] = "rafaga"
    d:rival_turn()
    -- 4: sin balas vivas y en caliente: recarga obligatoria, que usa ese turno y no cuesta otro.
    t.truthy(d:is_hot("player")); t.truthy(d:must_reload(), "recarga obligatoria")
    t.truthy(not d:can_wait(), "no se puede esperar"); t.truthy(not d:can_fire())
    t.eq(d:reload_cost().hot, true)
    ev = assert(d:player_reload_close(d:player_reload_start()))
    local reload = of_type(ev, "reload", "player")[1]
    t.truthy(reload, "recarga"); t.eq(reload.hot, true); t.eq(reload.forced, true)
    t.eq(d.player.reload_wait, 0, "sin turnos de espera")
    seq[#seq + 1] = "recarga"
    t.eq(d.phase, "rival")
    ev = d:rival_turn()
    t.eq(#of_type(ev, "turn", "rival"), 1, "el rival juega un solo turno")
    t.eq(#of_type(ev, "reload_wait"), 0)
    -- 5: frío otra vez, dispara.
    t.eq(d.phase, "player"); t.truthy(not d:is_hot("player")); t.truthy(d:can_fire())
    t.eq(table.concat(seq, ","), "rafaga,espera,rafaga,recarga")
    local waits = 0
    for _, a in ipairs(d.actions) do if a.t == "wait" then waits = waits + 1 end end
    t.eq(waits, 1, "una sola espera en el registro")
end
-- R1.7: una foto de la Trilladora con 6 recámaras se lee y se juega (las 7 a 9 quedan vacías).
function S.test_foto_de_6_recamaras_se_lee_y_se_juega()
    local c = Characters.predicador
    local bullets = {}
    for _, id in ipairs(c.bandolier) do bullets[#bullets + 1] = id end
    bullets[#bullets + 1] = "plomo"
    local load = { "plomo", "plomo", "fogueo", "plomo", "plomo", "plomo" }
    local photo = { version = Photos.VERSION, rules_version = 1, name = "Billy", character = "predicador",
        weapon = "gatling", streak = 3, look = {}, bandolier = { max = 10, bullets = bullets }, load = load }
    local checked = assert(Photos.check(photo))
    local read = assert(Photos.decode(Photos.encode(checked)), "la línea guardada se lee")
    t.eq(read.weapon, "gatling")
    local o = Opponents.from_photo(read)
    t.eq(#o.bullets, 9)
    for i = 1, 6 do t.eq(o.bullets[i], load[i], "recámara " .. i) end
    for i = 7, 9 do t.eq(o.bullets[i], false, "recámara " .. i .. " vacía") end
    for seed = 1, 10 do
        local d = Duel.new(Characters.chico, Opponents.definition(o), seed, Weapons.revolver, nil, G)
        Bot.play_duel(d)
        t.truthy(d.phase == "over" or d.winner ~= nil, "el duelo acaba (semilla " .. seed .. ")")
    end
end
-- R9.1: misma semilla y mismas decisiones, mismo duelo, con 9 recámaras en los dos lados.
function S.test_determinismo_con_9()
    local function play(seed, random)
        local d = Duel.new({ name = "P", hp = 40, bullets = { "plomo", "fuego", "dinamita", "plomo", "doble",
            "rebote", "plomo", "punta_hueca", "plomo" } },
            { name = "M", hp = 60, bullets = Rivals.molinero.bullets, behavior = Rivals.molinero.behavior }, seed, G, nil, G)
        Bot.play_duel(d, random and Rng.new(seed) or nil)
        return d
    end
    for seed = 1, 20 do
        for _, random in ipairs({ false, true }) do
            local a, b = play(seed, random), play(seed, random)
            t.eq(#a.history, #b.history, "semilla " .. seed)
            for i, e in ipairs(a.history) do
                local f = b.history[i]
                t.eq(e.type .. tostring(e.who) .. tostring(e.amount) .. tostring(e.slot),
                    f.type .. tostring(f.who) .. tostring(f.amount) .. tostring(f.slot))
            end
        end
    end
end
-- R9.3: las partidas con la Trilladora de 9 se repiten iguales desde su registro.
function S.test_repeticion_con_9()
    for seed = 1, 6 do
        local _, run = Bot.play_run("chico", seed, seed % 2 == 0, "gatling", Townsfolk, 6)
        local ok, step, why = Replay.verify(run.start, run.actions, Replay.summary(run))
        t.truthy(ok, "semilla " .. seed .. ", paso " .. tostring(step) .. ": " .. tostring(why))
    end
end
return S
