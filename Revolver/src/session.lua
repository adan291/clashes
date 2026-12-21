-- Sesión de juego (Spec 011 R1.4): decide qué se guarda al ganar un duelo, al terminar la partida,
-- al abandonar o al salir de La Horca. Las pantallas lo llaman y solo muestran lo que devuelve.
-- Fuera de src/ui/ para que el servidor del hito 6 pueda sustituir el guardado sin tocar pantallas.
-- Fuera de src/rules/ porque usa src/save.lua y src/photos_online.lua (love.filesystem).
--
--   Session.duel_won(run)       foto al ganar un duelo (Spec 007 R4.1); true si la guardó
--   Session.first_load(run)     gasta el intento del desafío del día (Spec 008 R2.3, D-092)
--   Session.run_over(run)       mejor racha, desbloqueos, números y desafío al terminar
--   Session.pvp_best(streak)    mejor racha PvP; true si es nueva y se guardó
--   Session.abandon(run)        al abandonar: en PvP, la mejor racha PvP; en PvE, nada (D-089)
--   Session.leave_horca(run)    al salir de La Horca con racha PvP: su marca
--   Session.azar_best(streak)   mejor racha del modo Al azar (Spec 017 R10); true si es nueva y se guardó
--   Session.leave_azar(azar)    sale del modo Al azar entre duelos: lo visto y la mejor marca
--   Session.save_seen(run)      lo visto en la Armería (Spec 017 R4.5); en todos los modos y al abandonar
local Save = require("src.save")
local PhotosOnline = require("src.photos_online")
local Replay = require("src.rules.replay")
local Stats = require("src.rules.stats")
local Daily = require("src.rules.daily")
local Unlocks = require("src.rules.unlocks")
local Armeria = require("src.rules.armeria")

local M = {}

-- Nombre de la foto sin nombre guardado aún (se pide al entrar en La Horca).
M.DEFAULT_NAME = "Forastero"

-- Lo visto en la partida se une con lo guardado (Spec 017 R4.5, D-197, D-199). No es un registro de progreso:
-- se guarda también en la práctica y al abandonar. Con el duelo a medias, apunta antes lo que ya ha pasado.
-- true si escribió algo nuevo.
function M.save_seen(run)
    if not run or not run.seen then return false end
    if run.duel then Armeria.note_events(run.seen, run.duel.history) end
    local progress = Save.load_progress()
    Armeria.start(progress.seen) -- lo de siempre no cuenta como cambio
    local _, changed = Armeria.merge(progress.seen, run.seen)
    if not changed then return false end
    return Save.save_progress(progress) == true
end

-- Foto al ganar un duelo, en cualquier modo salvo la práctica (no cuenta, como las estadísticas).
function M.duel_won(run)
    M.save_seen(run)
    if not run.duel or run.duel.winner ~= "player" or not run.records then return false end
    local progress = Save.load_progress()
    run:set_profile(progress.name or M.DEFAULT_NAME, progress.equipped[run.character.id] or {})
    -- Con servidor, la foto sube con el registro de la partida para que lo repita (Spec 011 R4.1);
    -- sin él, queda en local como siempre.
    return PhotosOnline.save(run:to_data(), Replay.log(run)) == true
end

-- El intento del desafío del día se gasta al cerrar la primera carga, cuando el tambor gira y el
-- azar del día queda a la vista: abandonar antes no lo gasta; después, sí.
function M.first_load(run)
    if run.mode ~= "daily" or run:duel_number() ~= 1 then return false end
    local progress = Save.load_progress()
    if not Daily.can_play(progress.daily, run.seed) then return false end
    progress.daily = Daily.start(run.seed)
    local ok = Save.save_progress(progress) == true
    PhotosOnline.daily_start(run.seed) -- R4.5: el servidor también gasta el intento (si hay conexión)
    return ok
end

function M.pvp_best(streak)
    local progress = Save.load_progress()
    if streak <= 0 or streak <= (progress.pvp_best or 0) then return false end
    progress.pvp_best = streak
    return Save.save_progress(progress) and true or false
end

-- Mejor racha del modo Al azar (Spec 017 R10.1): aparte de la racha PvP y de las mejores de los personajes.
function M.azar_best(streak)
    local progress = Save.load_progress()
    if streak <= 0 or streak <= (progress.azar_best or 0) then return false end
    progress.azar_best = streak
    return Save.save_progress(progress) and true or false
end
-- Salir del modo Al azar entre duelos (sorteo o elección): guarda lo visto y la marca de la racha (R10.3).
function M.leave_azar(az)
    if not az then return false end
    M.save_seen({ seen = az.seen })
    return M.azar_best(az.streak)
end
-- La partida terminada tal como la suma Stats.record.
function M.game_of(run)
    return { character = run.character.id, weapon = run.weapon_id, streak = run.streak,
        bosses = run.bosses_beaten, lost_to = run.result == "lost" and run.rival_id or nil,
        damage = run.damage_by_bullet }
end

-- Guarda el final de la partida y devuelve lo que enseña la pantalla final:
-- { prev_best, new_best, best, unlocked = { cosmetics, weapons } o nil }.
-- La práctica no cuenta (Spec 007 R3.4). La racha PvP va aparte (R4.7, D-077): no toca la mejor
-- racha del personaje, ni la pizarra, ni los desbloqueos.
function M.run_over(run)
    M.save_seen(run)
    local id = run.character.id
    local progress = Save.load_progress()
    local out = { prev_best = progress.best[id] }
    if run.mode == "azar" then
        -- Spec 017 R10: la mejor marca al azar va aparte; no toca ninguna otra marca ni estadística.
        local streak = run.azar_streak or 0
        local prev = run.azar and run.azar.best_at_start or progress.azar_best or 0
        out.prev_best = prev
        M.azar_best(streak)
        out.new_best = streak > 0 and streak > prev
        out.best = out.new_best and streak or prev
        return out
    end
    if run.records == false then
        out.new_best = false
        out.best = out.prev_best or 0
        return out
    end
    if run.mode == "pvp" then
        PhotosOnline.report(run) -- R4.3: el servidor repite la racha y apunta victorias y derrotas
        out.prev_best = progress.pvp_best
        out.new_best = M.pvp_best(run.streak)
        out.best = out.new_best and run.streak or (out.prev_best or 0)
        return out
    end
    -- Mejor racha, desbloqueos, números y desafío del día en un solo guardado.
    local res = Unlocks.check(progress, { character = id, streak = run.streak })
    out.new_best = run.streak > 0 and run.streak > (out.prev_best or 0)
    out.unlocked = { cosmetics = res.cosmetics, weapons = res.weapons }
    progress.best = res.best
    for _, c in ipairs(res.cosmetics) do progress.unlocked[c] = true end
    if run.mode == "pve" or run.mode == "daily" or run.mode == "camino" then
        progress.stats = Stats.record(progress.stats, M.game_of(run))
    end
    if run.mode == "daily" then
        progress.daily = Daily.finish(progress.daily, run.seed, run.streak) or progress.daily
    end
    if not Save.save_progress(progress) then out.new_best = false end
    if run.mode == "daily" then PhotosOnline.report_daily(run) end -- R4.5: el servidor repite la racha
    out.best = out.new_best and run.streak or (out.prev_best or 0)
    return out
end

-- Abandonar deja la partida sin guardar su resultado (D-089), salvo la marca PvP.
function M.abandon(run)
    M.save_seen(run)
    if run and run.mode == "azar" then return M.azar_best(run.azar_streak or 0) end -- Spec 017 R10.3
    if run and run.mode == "pvp" then
        PhotosOnline.report(run)
        return M.pvp_best(run.streak)
    end
    return false
end

function M.leave_horca(run)
    M.save_seen(run)
    if run then
        PhotosOnline.report(run)
        return M.pvp_best(run.streak)
    end
    return false
end

return M
