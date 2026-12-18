-- Spec 011 R1.1 y R1.2 (tarea 3): registro de acciones y repetición de partidas.
local T = require("tests.t")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Replay = require("src.rules.replay")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Townsfolk = require("src.data.townsfolk")

local M = {}

local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end

local function verify_run(run, label)
    local ok, step, why = Replay.verify(run.start, run.actions, Replay.summary(run))
    T.truthy(ok, label .. ": paso " .. tostring(step) .. ": " .. tostring(why))
end

local function first(actions, t)
    for i, a in ipairs(actions) do
        if a.t == t then return i end
    end
end

-- R1.2: 200 partidas del bot (los personajes y armas, bot normal y aleatorio, y rachas PvP contra
-- el pueblo con tope) se repiten desde su registro con el mismo resumen.
function M.test_200_partidas_del_bot_se_repiten_igual()
    local chars, weapons = Characters.sim_order, Weapons.order
    local kinds = {}
    for i = 1, 200 do
        local cid = chars[(i - 1) % #chars + 1]
        local wid = weapons[math.floor((i - 1) / #chars) % #weapons + 1]
        local variant = i % 4
        local s, run
        if variant == 1 then
            s, run = Bot.play_run(cid, i, true, wid)
        elseif variant == 2 then
            s, run = Bot.play_run(cid, i, false, wid, Townsfolk, 8)
        else
            s, run = Bot.play_run(cid, i, false, wid)
        end
        T.truthy(s and run and #run.actions > 0, "partida con registro " .. i)
        for _, a in ipairs(run.actions) do kinds[a.t] = true end
        verify_run(run, string.format("partida %d %s %s", i, cid, wid))
    end
    for _, t in ipairs({ "load", "fire", "rival", "finish", "reload", "spin", "choose",
        "reward", "skip_reward", "event", "challenge", "incident", "wait" }) do
        T.truthy(kinds[t], "las 200 partidas incluyen la acción " .. t)
    end
end

function M.test_repetir_da_la_misma_partida()
    local _, run = Bot.play_run("tahur", 11, false, "revolver")
    local res = Replay.replay(run.start, run.actions)
    T.truthy(res, "se repite")
    T.eq(res.streak, run.streak)
    T.eq(res.result, "lost")
    T.eq(res.rng, run.rng:get_state())
    T.eq(#res.run.actions, #run.actions, "la repetición apunta las mismas acciones")
end

-- Dos caños de la Recortada (player_fire_slots) también quedan en el registro.
function M.test_dos_canos_se_registran_y_se_repiten()
    local run = Run.new("viuda", "shotgun", 5)
    Bot.load_and_spin(run)
    local d = run.duel
    T.eq(d.phase, "player")
    local slots = {}
    for slot = d.player.cylinder:size(), 1, -1 do
        if d.player.cylinder:live(slot) then slots[#slots + 1] = slot end
    end
    d:player_fire_slots(slots)
    T.eq(run.actions[#run.actions].t, "barrels")
    T.eq(#run.actions[#run.actions].slots, #slots)
    Bot.play_duel(d)
    run:finish_duel()
    verify_run(run, "recortada")
end

-- Las acciones no válidas no se apuntan.
function M.test_acciones_no_validas_no_se_registran()
    local run = Run.new("chico", "revolver", 3)
    local lo = run:loadout()
    for slot = 1, lo:size() do lo:clear(slot) end
    lo.slots[1] = "no_existe" -- no está en la cartuchera: carga no válida
    local ok = run:close_and_spin()
    T.eq(ok, nil, "carga rechazada")
    T.eq(#run.actions, 0, "nada apuntado")
    lo.slots[1] = false
    Bot.load_and_spin(run)
    local n = #run.actions
    T.truthy(not pcall(run.duel.rival_turn, run.duel), "no es el turno del rival")
    T.truthy(not pcall(run.duel.player_fire, run.duel, 7), "disparo no válido")
    T.eq(#run.actions, n, "los errores no se apuntan")
end

-- Registros alterados: replay devuelve el primer paso que no encaja.
function M.test_registro_alterado_se_detecta()
    local _, run = Bot.play_run("chico", 4, false, "revolver")
    local start, actions = run.start, run.actions
    local claimed = Replay.summary(run)

    -- Recompensa cambiada por una bala no ofrecida.
    local k = first(actions, "reward")
    T.truthy(k, "hay recompensa")
    local bad = copy(actions)
    bad[k].id = "no_existe"
    local res, step = Replay.replay(start, bad)
    T.eq(res, nil); T.eq(step, k, "paso de la recompensa")

    -- Carga con una bala que no está en la cartuchera.
    bad = copy(actions)
    bad[1].bullets = { "no_existe" }
    res, step = Replay.replay(start, bad)
    T.eq(res, nil); T.eq(step, 1, "paso de la carga")

    -- Acción desconocida y acción fuera de su fase.
    bad = copy(actions)
    table.insert(bad, 3, { t = "trampa" })
    res, step = Replay.replay(start, bad)
    T.eq(res, nil); T.eq(step, 3)
    bad = copy(actions)
    table.insert(bad, 2, { t = "finish" })
    res, step = Replay.replay(start, bad)
    T.eq(res, nil); T.eq(step, 2, "terminar un duelo en curso")

    -- Otra semilla: no encaja en algún paso o da otro resultado.
    local other = copy(start)
    other.seed = start.seed + 1000
    T.eq(Replay.verify(other, actions, claimed), nil, "otra semilla")

    -- Resultado inventado: la repetición encaja pero el resumen no.
    local fake = copy(claimed)
    fake.streak = claimed.streak + 5
    local ok, s2, why = Replay.verify(start, actions, fake)
    T.eq(ok, nil); T.eq(s2, #actions + 1)
    T.truthy(why:find("streak"), "dice qué no coincide: " .. tostring(why))

    -- Datos raros no lanzan error.
    T.eq(Replay.replay(nil, actions), nil)
    T.eq(Replay.replay(start, { 42 }), nil)
    T.eq(select(2, Replay.replay({ character = "nadie" }, {})), 0, "inicio no válido")
end

return M
