-- Repetición de una partida desde su registro (Spec 011 R1.1, R1.2). Reglas puras: sin
-- love.graphics/audio/window. Lo usará el servidor para verificar fotos y resultados.
--
--   local res, step, why = Replay.replay(run.start, run.actions)
--   res: resumen de la partida repetida (M.summary) y res.run, la partida; o nil, el número del
--   primer paso que no encaja (0 = el inicio no vale) y el motivo.
--   local ok, step, why = Replay.verify(run.start, run.actions, Replay.summary(run))
--   true si la repetición da el mismo resumen; si no, nil, paso y motivo (paso #actions + 1 si
--   todas las acciones encajan pero el resultado es otro).
--
-- start = { character, weapon, seed, mode, extra } (run.start) y actions (run.actions): ver el
-- registro en src/rules/run.lua y src/rules/duel.lua. Un paso no encaja si su acción no existe, no
-- vale en ese momento o la regla la rechaza. El registro viene de fuera (R2.2): cada paso se
-- aplica protegido y un dato raro no lanza error.
--
-- Versiones (R1.3): Replay.log(run) empaqueta el registro con su versión de formato y la de las
-- reglas; Replay.check_versions(datos, "log" | "photo") dice si un registro o una foto son de las
-- versiones de este programa (src/data/versions.lua). Lo usará el servidor para rechazar los de
-- otra versión; el modo local no rechaza nada por versión (D-113).
local Run = require("src.rules.run")
local Versions = require("src.data.versions")

local M = {}

local function deep_copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deep_copy(x) end
    return out
end

-- Registro de la partida para guardar o enviar: { version, rules_version, start, actions } (copias).
function M.log(run)
    return {
        version = Versions.log,
        rules_version = Versions.rules,
        start = deep_copy(run.start),
        actions = deep_copy(run.actions),
    }
end

-- true si data lleva la versión de formato de `kind` ("log" o "photo") y la de reglas de este
-- programa; si no, nil y el motivo. No lanza error con datos raros.
function M.check_versions(data, kind)
    local want = Versions[kind]
    if (kind ~= "log" and kind ~= "photo") or not want then return nil, "tipo desconocido" end
    if type(data) ~= "table" then return nil, "sin datos" end
    if data.version ~= want then
        return nil, "versión de formato " .. tostring(data.version) .. ", se espera " .. want
    end
    if data.rules_version ~= Versions.rules then
        return nil, "versión de reglas " .. tostring(data.rules_version) .. ", se espera " .. Versions.rules
    end
    return true
end

local function duel_of(run)
    if run.phase ~= "duel" or not run.duel then error("no hay duelo en curso (fase " .. run.phase .. ")", 0) end
    return run.duel
end

local function check(ok, why)
    if not ok then error(why or "acción rechazada", 0) end
end

local apply = {}

function apply.load(run, a)
    if type(a.bullets) ~= "table" then error("carga no válida", 0) end
    local lo = run:loadout()
    local n = lo:size()
    for k in pairs(a.bullets) do
        if type(k) ~= "number" or k < 1 or k > n or k % 1 ~= 0 then error("carga no válida", 0) end
    end
    for slot = 1, n do lo:clear(slot) end
    for slot = 1, n do
        local id = a.bullets[slot]
        if id then check(lo:place(slot, id), "carga no válida") end
    end
    -- copia marcada del Saloon (tarea 11); las repeticiones viejas no traen el campo
    if a.mark ~= nil then check(lo:set_marked_slot(a.mark), "carga no válida") end
    check(run:close_and_spin())
end

function apply.spin(run) duel_of(run):player_spin() end
function apply.choose(run, a) duel_of(run):player_choose_spin(a.i) end
function apply.fire(run, a) duel_of(run):player_fire(a.n) end
function apply.barrels(run, a) duel_of(run):player_fire_slots(a.slots) end
function apply.rival(run) duel_of(run):rival_turn() end
function apply.incident(run, a) duel_of(run):player_pay_incident(a.method) end
function apply.wait(run) duel_of(run):player_wait() end -- turno caliente (Spec 013 R1.3)
function apply.lever(run) duel_of(run):player_lever() end -- palanca (Spec 013 R4.7)
function apply.cut(run, a) duel_of(run):player_cut(a.dir) end -- Corte de El Tahúr (Spec 015 R4.2)

function apply.reload(run, a)
    local d = duel_of(run)
    d:player_reload_start()
    check(d:player_reload_close(a.bullets, a.hold == true and { hold = true } or nil))
end

function apply.finish(run) run:finish_duel() end
function apply.event(run, a) check(run:choose_event(a.choice)) end
function apply.skip_event(run) run:skip_event() end
function apply.reward(run, a) run:choose_reward(a.id, a.discard) end
function apply.skip_reward(run) run:skip_reward() end
function apply.challenge(run, a) run:challenge(a.photo, a.most_wanted) end
-- Aplica una acción de la partida (una entrada de run.actions) a `run`; error si no existe o la regla la
-- rechaza. La racha del modo Al azar la usa para repetir cada duelo (src/rules/azar.lua, Azar.replay); su
-- acción propia, { t = "pick", index }, es una elección de balas de la racha y no de una partida, y la
-- aplica Azar.replay.
function M.apply_action(run, a)
    local f = type(a) == "table" and type(a.t) == "string" and apply[a.t]
    if not f then error("acción desconocida", 0) end
    f(run, a)
end

-- Resumen que se compara: fase, resultado, racha, salud, estado del generador de la partida y,
-- con duelo en curso, salud de los dos lados, fase y ganador del duelo.
function M.summary(run)
    local s = {
        phase = run.phase,
        result = run.result,
        streak = run.streak,
        hp = run.hp,
        rng = run.rng:get_state(),
        actions = #run.actions,
    }
    if run.duel then
        s.duel_phase = run.duel.phase
        s.duel_winner = run.duel.winner
        s.player_hp = run.duel.player.hp
        s.rival_hp = run.duel.rival.hp
    end
    return s
end

M.FIELDS = { "phase", "result", "streak", "hp", "rng", "actions", "duel_phase", "duel_winner", "player_hp", "rival_hp" }

function M.replay(start, actions)
    if type(start) ~= "table" or type(actions) ~= "table" then return nil, 0, "registro no válido" end
    local ok, run = pcall(Run.new, start.character, start.weapon, start.seed, start.mode, start.extra)
    if not ok then return nil, 0, tostring(run) end
    for i, a in ipairs(actions) do
        local f = type(a) == "table" and type(a.t) == "string" and apply[a.t]
        if not f then return nil, i, "acción desconocida" end
        local done, why = pcall(f, run, a)
        if not done then return nil, i, tostring(why) end
    end
    local res = M.summary(run)
    res.run = run
    return res
end

function M.verify(start, actions, claimed)
    local res, step, why = M.replay(start, actions)
    if not res then return nil, step, why end
    if type(claimed) ~= "table" then return nil, #actions + 1, "sin resultado que comparar" end
    for _, k in ipairs(M.FIELDS) do
        if res[k] ~= claimed[k] then
            return nil, #actions + 1, "resultado distinto en " .. k .. ": " .. tostring(claimed[k]) .. " frente a " .. tostring(res[k])
        end
    end
    return true
end

return M
