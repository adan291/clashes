-- Spec 007 tarea 4: modos de partida (pve, pvp, practice, daily) y desafío del día.
local t = require("tests.t")
local Run = require("src.rules.run")
local Daily = require("src.rules.daily")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Balance = require("src.data.run")
local S = {}

-- Partida con mucha salud para recorrer la racha (copia de los datos del personaje).
local function sturdy(char, weapon, seed, mode, extra)
    local run = Run.new(char, weapon, seed, mode, extra)
    local c = {}
    for k, v in pairs(run.character) do c[k] = v end
    c.hp = 400
    run.character, run.hp = c, 400
    return run
end

-- Juega n duelos con el bot y devuelve, por duelo, el rival, la condición, si era jefe, el evento
-- que salió (id o nil) y las ofertas de la recompensa.
local function trace(run, n)
    local out = {}
    for i = 1, n do
        if run.phase == "over" then break end
        local row = { rival = run.opponent.id, cond = run.opponent.condition, boss = run.opponent.boss }
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase == "event" then row.event = run:event_info().id end
        Bot.pass_event(run)
        if run.phase == "reward" then
            row.offers = table.concat(run:reward_options(), ",")
            run:skip_reward()
        end
        out[#out + 1] = row
    end
    return out
end

local function same(a, b)
    t.eq(#a, #b)
    for i = 1, #a do
        for _, k in ipairs({ "rival", "cond", "boss", "event", "offers" }) do
            t.eq(a[i][k], b[i][k], k .. " duelo " .. i)
        end
    end
end

-- pve no cambia: sin modo, "pve" y la forma antigua de dos argumentos dan la misma racha.
function S.test_pve_no_cambia()
    for seed = 1, 6 do
        local a = trace(sturdy("chico", "revolver", seed), 12)
        local b = trace(sturdy("chico", "revolver", seed, "pve"), 12)
        same(a, b)
        t.eq(Run.new("chico", seed).mode, "pve")
        t.eq(Run.new("chico", seed).records, true)
        local x, y = Run.new("chico", seed), Run.new("chico", "revolver", seed, "pve")
        t.eq(x.opponent.id, y.opponent.id)
        t.eq(x.rng:random(1000000), y.rng:random(1000000))
    end
    -- La racha PvE sigue con jefes en el 5 y eventos en alguna semilla.
    local saw_boss, saw_event = false, false
    for seed = 1, 6 do
        for _, row in ipairs(trace(sturdy("chico", "revolver", seed), 10)) do
            saw_boss = saw_boss or row.boss
            saw_event = saw_event or row.event ~= nil
        end
    end
    t.truthy(saw_boss and saw_event, "pve sigue con jefes y eventos")
end

function S.test_modo_desconocido_da_error()
    t.eq(pcall(Run.new, "chico", "revolver", 1, "ranked"), false)
end

-- R4.7: sin eventos ni jefes, cartuchera inicial, recompensa tras cada victoria.
function S.test_pvp_sin_eventos_ni_jefes_con_recompensa()
    for seed = 1, 6 do
        local run = sturdy("chico", "revolver", seed, "pvp")
        t.eq(run.mode, "pvp")
        t.eq(table.concat(run.bandolier:to_data().bullets, ","), table.concat(Characters.chico.bandolier, ","), "cartuchera inicial")
        for n = 1, 11 do
            t.eq(run:duel_number(), n)
            t.eq(run.opponent.boss, false, "sin jefe en el duelo " .. n)
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            t.eq(run.duel.winner, "player")
            run:finish_duel()
            t.eq(run.phase, "reward", "sin evento tras el duelo " .. n)
            t.eq(#run:reward_options(), Balance.reward_count, "3 ofertas aun tras el duelo 5 y 10")
            Bot.choose_reward(run)
        end
        t.eq(run.streak, 11)
    end
end

-- R4.7: la derrota termina la racha PvP; la siguiente empieza de cero con la cartuchera inicial.
function S.test_pvp_derrota_reinicia()
    local run = Run.new("chico", "revolver", 3, "pvp")
    run.hp = 1
    local guard = 0
    while run.phase ~= "over" and guard < 40 do
        guard = guard + 1
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase == "reward" then Bot.choose_reward(run) end
    end
    t.eq(run.phase, "over")
    t.eq(run.result, "lost")
    local fresh = Run.new("chico", "revolver", 4, "pvp")
    t.eq(fresh.streak, 0)
    t.eq(table.concat(fresh.bandolier:to_data().bullets, ","), table.concat(Characters.chico.bandolier, ","))
    t.eq(fresh.hp, Characters.chico.hp)
end

-- R3.4: un duelo contra el rival elegido, sin escalar, sin racha y sin registrar estadísticas.
function S.test_practice_un_duelo_contra_el_rival_elegido()
    for _, id in ipairs(Rivals.order) do
        local run = Run.new("chico", "revolver", 5, "practice", { rival = id })
        t.eq(run.mode, "practice")
        t.eq(run.records, false)
        t.eq(run.rival_id, id)
        t.eq(run.opponent.hp, Rivals[id].hp, "sin escalado")
        t.eq(run.opponent.condition, Rivals[id].condition, "solo la fija del jefe")
        t.eq(run:duel_number(), 1)
        Bot.load_and_spin(run)
        t.eq(run.duel.rival.name, Rivals[id].name)
    end
end

function S.test_practice_termina_tras_el_duelo_sin_racha()
    local won, lost = false, false
    for seed = 1, 40 do
        local run = Run.new("chico", "revolver", seed, "practice", { rival = "cuatrero" })
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        t.eq(run.phase, "over")
        t.eq(run.streak, 0, "sin racha")
        t.eq(run.result, run.duel.winner == "player" and "won" or "lost")
        t.eq(pcall(run.reward_options, run), false, "sin recompensa")
        won = won or run.result == "won"
        lost = lost or run.result == "lost"
    end
    t.truthy(won and lost, "se ven las dos salidas")
end

function S.test_practice_pide_rival_y_condicion_validos()
    t.eq(pcall(Run.new, "chico", "revolver", 1, "practice"), false, "sin rival")
    t.eq(pcall(Run.new, "chico", "revolver", 1, "practice", { rival = "nadie" }), false)
    t.eq(pcall(Run.new, "chico", "revolver", 1, "practice", { rival = "forastero", condition = "lluvia" }), false)
    local run = Run.new("chico", "revolver", 1, "practice", { rival = "forastero", condition = "mediodia" })
    t.eq(run.opponent.condition, "mediodia")
    Bot.load_and_spin(run)
    t.eq(run.duel.condition, "mediodia")
end

-- R3.3: la misma fecha da lo mismo, fechas distintas dan semillas distintas y datos válidos.
function S.test_daily_misma_fecha_igual_y_fechas_distintas_distintas()
    local a, b = Daily.from_date(2026, 12, 10), Daily.from_date(2026, 12, 10)
    t.eq(a.seed, b.seed)
    t.eq(a.character, b.character)
    t.eq(a.weapon, b.weapon)
    t.eq(a.condition, b.condition)
    t.eq(a.seed, 20261210)
    local seeds, combos, n = {}, {}, 0
    for month = 1, 12 do
        for day = 1, 28 do
            local d = Daily.from_date(2027, month, day)
            t.truthy(not seeds[d.seed], "semilla repetida")
            seeds[d.seed] = true
            t.truthy(Characters[d.character] and Weapons[d.weapon], "personaje y arma existen")
            t.truthy(Daily.is_condition(d.condition), "condición válida")
            local key = d.character .. d.weapon .. d.condition
            if not combos[key] then combos[key] = true; n = n + 1 end
        end
    end
    t.truthy(n > 20, "los días no salen todos iguales: " .. n)
end

function S.test_daily_fechas_invalidas()
    t.eq(pcall(Daily.from_date, 2026, 2, 30), false)
    t.eq(pcall(Daily.from_date, 2026, 13, 1), false)
    t.eq(pcall(Daily.from_date, 2026, 0, 1), false)
    t.eq(pcall(Daily.from_date, 1999, 1, 1), false)
    t.eq(pcall(Daily.from_date, "2026", 1, 1), false)
    t.eq(pcall(Daily.from_date, 2028, 2, 29), true, "2028 es bisiesto")
    t.eq(pcall(Daily.from_date, 2027, 2, 29), false)
end

-- R3.3: la partida del desafío trae en el duelo 1 la condición del día y lo demás es la racha PvE.
function S.test_daily_condicion_del_duelo_1_y_misma_partida_misma_racha()
    for day = 1, 12 do
        local d = Daily.from_date(2026, 12, day)
        local run = sturdy(d.character, d.weapon, d.seed, "daily")
        t.eq(run.mode, "daily")
        t.eq(run.records, true)
        t.eq(run.weapon_id, d.weapon)
        t.eq(run.character.id, d.character)
        t.eq(run.opponent.condition, d.condition)
        Bot.load_and_spin(run)
        t.eq(run.duel.condition, d.condition)
        local a = trace(sturdy(d.character, d.weapon, d.seed, "daily"), 7)
        local b = trace(sturdy(d.character, d.weapon, d.seed, "daily"), 7)
        same(a, b)
        t.eq(a[1].cond, d.condition)
    end
end

-- Las reglas no usan el azar global ni la pantalla.
function S.test_daily_es_puro()
    local src = assert(love.filesystem.read("src/rules/daily.lua"))
    for _, bad in ipairs({ "math%.random", "os%.date", "os%.time", "love%.graphics", "love%.audio", "love%.window" }) do
        t.truthy(not src:find(bad), "daily.lua no debe usar " .. bad)
    end
end

return S
