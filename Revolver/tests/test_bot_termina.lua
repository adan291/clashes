-- Spec 015 R3: el duelo del bot siempre termina y la simulación da la misma salida.
local t = require("tests.t")
local Bot = require("src.rules.bot")
local Duel = require("src.rules.duel")
local rule = require("src.data.run").tiebreak
local shotgun = require("src.data.weapons").shotgun
local Sim = require("src.rules.sim")
local Run = require("src.rules.run")
local Bandolier = require("src.rules.bandolier")
local S = {}

local function carga_6_whisky()
    local run = Run.new("chico", "revolver", 3, "practice", { rival = "capitan" })
    local b = run.bandolier -- 4 Plomo y 1 Fogueo: queda con 4 Plomo y 6 Whisky (tope 10)
    for i = 1, b:size() do if b:list()[i] == "fogueo" then b:replace(i, "whisky") end end
    while not b:is_full() do b:add("whisky") end
    t.eq(b:count("whisky"), 6, "cartuchera de la prueba")
    return run
end

-- R3.1: caso de la Spec 014, tarea 13. Con el Whisky valorado por encima de todo, el bot cargaba
-- 6 Whisky contra El Capitán del Riel y nadie ganaba (corte de seguridad de bot.lua).
function S.test_bot_no_carga_seis_whisky_y_el_duelo_termina()
    local values = { whisky = 10 }
    Bot.with_values(values, function()
        local run = carga_6_whisky()
        Bot.load_and_spin(run)
        local plomo = 0
        for slot = 1, #run.bullets do if run.bullets[slot] == "plomo" then plomo = plomo + 1 end end
        -- Con la valoración situacional (Spec 018 R5) un segundo Whisky cura sobre lo que falta tras el primero,
        -- así que el bot carga menos Whisky todavía: basta que cambie alguno por una bala que hace daño.
        t.truthy(plomo >= 1, "cambia el Whisky de menor valor por la bala de más daño")
        local ok, err = pcall(Bot.play_duel, run.duel)
        t.truthy(ok, "el duelo termina: " .. tostring(err))
        t.truthy(run.duel:is_over(), "duelo acabado")
    end)
end

-- R3.2 (c): el corte de seguridad sigue siendo un error y dice dónde pasó.
function S.test_corte_de_seguridad_dice_personaje_arma_rival_semilla_y_carga()
    local run = Run.new("chico", "revolver", 3, "practice", { rival = "capitan" })
    run:close_and_spin() -- carga inicial de El Chico, con Plomo
    -- Duelo que nunca acaba: el rival pasa turno sin hacer nada.
    local stuck = { phase = "rival", player = run.duel.player,
        is_over = function() return false end, rival_turn = function() return {} end }
    local ok, err = pcall(Bot.play_duel, stuck, nil,
        { character = "chico", weapon = "revolver", rival = "capitan", seed = 3 })
    t.eq(ok, false, "sigue siendo un error")
    for _, part in ipairs({ "no termina", "chico", "revolver", "capitan", "semilla 3", "plomo" }) do
        t.truthy(tostring(err):find(part, 1, true), "el mensaje dice " .. part .. ": " .. tostring(err))
    end
end

-- R3.2 (b): dos ejecuciones de run_bullets dan la misma salida. La segunda recorre una copia de
-- Bot.VALUE construida en otro orden y con otro tamaño de tabla (claves de relleno que luego se
-- quitan): con pairs el factor de cada bala dependía de ese orden interno y la salida cambiaba.
function S.test_run_bullets_da_la_misma_salida_dos_veces()
    local a = Sim.format_bullets(Sim.run_bullets(20), 20)
    local original = Bot.VALUE
    local keys = {}
    for bullet in pairs(original) do keys[#keys + 1] = bullet end
    table.sort(keys, function(x, y) return x > y end)
    local copy = {}
    for i = 1, 64 do copy["relleno" .. i] = 0 end
    for _, bullet in ipairs(keys) do copy[bullet] = original[bullet] end
    for i = 1, 64 do copy["relleno" .. i] = nil end
    Bot.VALUE = copy
    local ok, out = pcall(function() return Sim.format_bullets(Sim.run_bullets(20), 20) end)
    Bot.VALUE = original
    if not ok then error(out, 0) end
    t.eq(a, out, "misma salida")
end

-- Plomo y Esquiva se anulan en ambos lados (El Tahúr contra Juana).
function S.test_run_azar_desempata_la_semilla_538()
    local before = Sim.run_azar(537, { "shotgun" })[1]
    local report = Sim.run_azar(538, { "shotgun" })
    t.eq(report[1].duels, 538, "juega las 538 partidas")
    t.eq(report[1].tiebreaks, before.tiebreaks + 1)
    t.eq(report[1].wins, before.wins, "Juana conserva el 100 % y El Tahúr solo 35/38")
    t.truthy(Sim.format_azar(report):find("Desempates", 1, true))
end

function S.test_desempate_se_repite_con_las_mismas_acciones()
    local a = require("src.rules.azar").new(538, { weapon = "shotgun" })
    while not a.draft.done do
        assert(a:pick(Bot.draft_pick(a.draft, "player", a.player, a.weapon)))
    end
    local run = a:start_duel()
    Bot.with_static(function()
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
    end)
    run:finish_duel()
    local replay = assert(require("src.rules.replay").replay(run.start, run.actions))
    t.eq(replay.run.result, "lost")
    t.eq(replay.run.duel.tiebreak, "health")
    t.eq(replay.run.duel.rounds, rule.stagnant + 1)
    t.eq(replay.run.duel.winner, run.duel.winner)
end

local function defensive(first)
    local p = { name = "P", hp = 40, bullets = { "fogueo", "fogueo" } }
    local r = { name = "R", hp = 20, bullets = { "fogueo", "fogueo" } }
    return Duel.new(p, r, 1, shotgun, nil, shotgun, nil, first)
end

function S.test_desempate_simetrico_tras_rondas_completas()
    for _, first in ipairs({ "player", "rival" }) do
        local d = defensive(first)
        local events = Bot.play_duel(d)
        t.eq(d.rounds, rule.stagnant)
        t.eq(d.player.turns, rule.stagnant)
        t.eq(d.rival.turns, rule.stagnant)
        t.eq(d.winner, first == "player" and "rival" or "player")
        t.eq(events[#events].type, "win")
        t.eq(events[#events].tiebreak, "second")
        t.eq(d.player.hp, 40)
        t.eq(d.rival.hp, 20)
    end
end

function S.test_minimo_nuevo_reinicia_pero_curar_y_repetir_no()
    local d = defensive("player")
    d.stagnant = rule.stagnant - 1
    d.player.hp = 30
    d:player_fire()
    d:rival_turn()
    t.eq(d.stagnant, 0)
    d.player.hp = 40
    d:player_fire()
    d:rival_turn()
    t.eq(d.stagnant, 1)
    d.player.hp = 30
    Bot.play_duel(d)
    t.eq(d.rounds, 1 + rule.stagnant)
    t.eq(d.winner, "rival")
    t.eq(d.tiebreak, "health")
end

function S.test_limite_absoluto_incluso_con_progreso_y_baja_prioritaria()
    local d = defensive("player")
    d.rounds = rule.limit - 1
    d.rival.hp = 19
    d:player_fire()
    d:rival_turn()
    t.eq(d.winner, "player")
    t.eq(d.tiebreak, "health")
    local lethal = Duel.new({name="P", hp=1, bullets={"plomo"}}, {name="R", hp=1}, 1, shotgun)
    lethal.rounds = rule.limit - 1
    lethal:player_fire()
    t.eq(lethal.winner, "player")
    t.eq(lethal.tiebreak, nil)
end
local function cuenta(load, id)
    local n = 0
    for slot = 1, #load do if load[slot] == id then n = n + 1 end end
    return n
end

-- R3.2 (a): una carga cuya única bala ofensiva hace mecha (Dinamita) o quemadura (Fuego) ya vale.
function S.test_carga_con_solo_mecha_o_quemadura_no_se_cambia()
    for _, id in ipairs({ "dinamita", "fuego" }) do
        Bot.with_values({ whisky = 10, [id] = 5, plomo = 1 }, function()
            local b = Bandolier.new({ "whisky", "whisky", "whisky", "whisky", "whisky", id, "plomo" }, 10)
            local load = Bot.load(b, "chico", 6)
            t.eq(cuenta(load, id), 1, id .. " sigue cargada")
            t.eq(cuenta(load, "plomo"), 0, "con " .. id .. " no entra el Plomo")
            t.eq(cuenta(load, "whisky"), 5, "con " .. id .. " siguen los 5 Whisky")
        end)
    end
end

-- R3.2 (a): sin ninguna bala de daño, mecha o quemadura en la cartuchera, la carga queda igual.
function S.test_carga_sin_balas_ofensivas_queda_igual()
    Bot.with_values({ whisky = 10, esquiva = 5, fogueo = 1 }, function()
        local b = Bandolier.new({ "whisky", "whisky", "whisky", "esquiva", "esquiva", "esquiva",
            "fogueo", "fogueo" }, 10)
        local load = Bot.load(b, "chico", 6)
        t.eq(cuenta(load, "whisky"), 3, "3 Whisky")
        t.eq(cuenta(load, "esquiva"), 3, "3 Esquiva")
        t.eq(cuenta(load, "fogueo"), 0, "el Fogueo no entra")
    end)
end

return S
