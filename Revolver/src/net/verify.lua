-- Verificación de fotos y resultados en el servidor (Spec 011 R4.1, R4.3). Todo lo que llega del
-- cliente es dato dudoso: se lee con src/net/codec.lua, se comprueba la versión, se repite la
-- partida con src/rules/replay.lua y solo se acepta si lo repetido coincide con lo enviado.
-- Cada rechazo devuelve nil, un código (el del mensaje err) y el motivo para el registro:
--   bad_photo (foto mal formada), bad_version (otra versión de formato o de reglas),
--   bad_log (registro mal formado o que no se repite), mismatch (la repetición da otra cosa).
local Net = require("src.data.net")
local Codec = require("src.net.codec")
local Photos = require("src.photos")
local Replay = require("src.rules.replay")
local Book = require("src.net.book")
local Daily = require("src.rules.daily")

local M = {}

local function count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

-- Lee y comprueba un registro: formato, versiones y tamaño. Devuelve el registro o nil, código, motivo.
local function read_log(text)
    local log, why = Codec.decode(text)
    if not log then return nil, "bad_log", why end
    local ok, vwhy = Replay.check_versions(log, "log")
    if not ok then return nil, "bad_version", vwhy end
    if type(log.start) ~= "table" or type(log.actions) ~= "table" then return nil, "bad_log", "faltan start o actions" end
    local n = #log.actions
    if n == 0 or n > Net.max_actions or count(log.actions) ~= n then return nil, "bad_log", "acciones no válidas" end
    local s = log.start
    if type(s.character) ~= "string" or type(s.weapon) ~= "string" or type(s.seed) ~= "number"
        or s.seed % 1 ~= 0 or s.seed < 0 or type(s.mode) ~= "string" then
        return nil, "bad_log", "inicio no válido"
    end
    if s.mode ~= "pve" and s.mode ~= "pvp" and s.mode ~= "daily" and s.mode ~= "camino" then
        return nil, "bad_log", "modo no admitido: " .. s.mode
    end
    return log
end

local townsfolk_keys
local function known(photo, book)
    local p = Photos.check(photo)
    if not p then return false end
    if not townsfolk_keys then
        townsfolk_keys = {}
        for _, t in ipairs(Photos.townsfolk()) do townsfolk_keys[Book.key(t)] = true end
    end
    return townsfolk_keys[Book.key(p)] or book:has(p)
end

-- Los rivales de una racha de retos tienen que ser fotos que el servidor conoce (o del pueblo):
-- si no, el cliente podría retarse a una foto inventada, y más débil de lo que fue.
local function check_rivals(log, book)
    local s = log.start
    local extra = s.extra
    if s.mode ~= "pvp" then
        if extra ~= nil and next(extra) ~= nil then return nil, "extra solo vale en el modo pvp" end
    elseif extra ~= nil then
        for k in pairs(extra) do
            if k ~= "photo" and k ~= "most_wanted" then return nil, "extra no admitido: " .. tostring(k) end
        end
        if extra.photo ~= nil and not known(extra.photo, book) then return nil, "rival desconocido" end
    end
    for i, a in ipairs(log.actions) do
        if type(a) == "table" and a.t == "challenge" and not known(a.photo, book) then
            return nil, "rival desconocido en la acción " .. i
        end
    end
    return true
end

-- Repite un registro. Devuelve el resumen (con res.run) o nil, código, motivo.
local function replay(log, book)
    local ok, why = check_rivals(log, book)
    if not ok then return nil, "bad_log", why end
    local res, step, rwhy = Replay.replay(log.start, log.actions)
    if not res then return nil, "bad_log", "paso " .. tostring(step) .. ": " .. tostring(rwhy) end
    return res
end

-- Foto + registro de una victoria (R4.1). Devuelve la foto comprobada o nil, código, motivo.
function M.photo(line, log_text, book)
    local photo = Photos.decode(line)
    if not photo then return nil, "bad_photo", "no se lee" end
    local ok, vwhy = Replay.check_versions(photo, "photo")
    if not ok then return nil, "bad_version", vwhy end
    local log, code, why = read_log(log_text)
    if not log then return nil, code, why end
    local res, code2, why2 = replay(log, book)
    if not res then return nil, code2, why2 end

    local run = res.run
    local last = log.actions[#log.actions]
    if run.mode == "practice" or not run.duel or run.duel.winner ~= "player" or last.t ~= "finish" then
        return nil, "mismatch", "el registro no termina en un duelo ganado"
    end
    run:set_profile(photo.name, photo.look)
    local expected = Photos.check(run:to_data())
    if not expected or Photos.encode(expected) ~= Photos.encode(photo) then
        return nil, "mismatch", "la foto no coincide con la partida repetida"
    end
    return photo
end

-- Resultado de una racha PvP (R4.3): el registro y la racha que dice el cliente. Devuelve
-- { seed, streak, lost } o nil, código, motivo.
function M.result(log_text, streak, book)
    local log, code, why = read_log(log_text)
    if not log then return nil, code, why end
    if log.start.mode ~= "pvp" then return nil, "bad_log", "no es una racha PvP" end
    local res, code2, why2 = replay(log, book)
    if not res then return nil, code2, why2 end
    if res.streak ~= streak then return nil, "mismatch", "racha repetida " .. res.streak .. ", dicha " .. streak end
    return { seed = log.start.seed, streak = res.streak, lost = res.result == "lost" }
end

-- Resultado del desafío del día (R4.5): el registro tiene que ser del modo "daily", con el
-- personaje y el arma que da su fecha, y haber terminado en derrota (la racha entera). Devuelve
-- { seed, streak } o nil, código, motivo. Que la fecha sea la de hoy lo comprueba el servidor.
function M.daily(log_text, book)
    local log, code, why = read_log(log_text)
    if not log then return nil, code, why end
    local s = log.start
    if s.mode ~= "daily" then return nil, "bad_log", "no es el desafío del día" end
    local want = Daily.from_seed(s.seed)
    if s.character ~= want.character or s.weapon ~= want.weapon then
        return nil, "mismatch", "personaje o arma distintos de los de la fecha"
    end
    local res, code2, why2 = replay(log, book)
    if not res then return nil, code2, why2 end
    if res.result ~= "lost" then return nil, "mismatch", "la racha no ha terminado" end
    return { seed = s.seed, streak = res.streak }
end

return M
