-- Desbloqueos (Spec 006 R3.6, R4.3). Puro: recibe el progreso y devuelve lo nuevo, sin guardar.
-- Es el único módulo de reglas que conoce los aspectos; ninguna regla del duelo lo usa.
--   progreso  = { best = { [personaje] = racha }, unlocked = { [aspecto] = true }, ... }
--   resultado = { character = id, streak = duelos ganados }   (nil = solo revisar el progreso)
-- Todas las condiciones salen de las mejores rachas, así que un guardado antiguo desbloquea con
-- lo que ya había logrado. "Derrotar a un jefe" = racha de al menos Rivals.bosses.every (el
-- primer jefe es el duelo `every`).
local Weapons = require("src.data.weapons")
local Cosmetics = require("src.data.cosmetics")
local Rivals = require("src.data.rivals")
local Characters = require("src.data.characters")

local M = {}

-- Mayor mejor racha de cualquier personaje.
function M.top_streak(best)
    local top = 0
    for _, n in pairs(best or {}) do
        if n > top then top = n end
    end
    return top
end

function M.weapon_unlocked(weapon_id, best)
    local w = Weapons[weapon_id]
    assert(w, "arma desconocida: " .. tostring(weapon_id))
    return (w.unlock_streak or 0) <= M.top_streak(best)
end

-- Copia de las mejores rachas con el resultado aplicado (solo sube).
function M.apply_result(best, result)
    local out = {}
    for id, n in pairs(best or {}) do out[id] = n end
    if result and (out[result.character] or 0) < result.streak then
        out[result.character] = result.streak
    end
    return out
end

-- ¿Se cumple la condición con estas mejores rachas?
function M.met(cond, best)
    local every = Rivals.bosses.every
    if cond.type == "streak" then
        return M.top_streak(best) >= cond.value
    elseif cond.type == "boss" then
        return M.top_streak(best) >= every
    elseif cond.type == "win_with" then
        return ((best or {})[cond.character] or 0) >= every
    end
    error("condición desconocida: " .. tostring(cond.type))
end

-- Texto de la condición para la pantalla de aspectos (R4.3).
function M.describe(cond)
    if cond.type == "streak" then
        return "Llega a una racha de " .. cond.value
    elseif cond.type == "boss" then
        return "Derrota a un jefe (racha " .. Rivals.bosses.every .. ")"
    elseif cond.type == "win_with" then
        local ch = Characters[cond.character]
        return "Derrota al primer jefe con " .. (ch and ch.name or cond.character)
    end
    error("condición desconocida: " .. tostring(cond.type))
end

-- Colección para la pared de trofeos (Spec 007 R3.5): cada aspecto con si está desbloqueado, en
-- el orden de los datos.
function M.collection(unlocked)
    unlocked = unlocked or {}
    local list = {}
    for _, c in ipairs(Cosmetics.list) do
        list[#list + 1] = { id = c.id, unlocked = unlocked[c.id] == true }
    end
    return list
end

-- Devuelve { cosmetics = {ids nuevos}, weapons = {ids nuevos}, best = mejores rachas con el
-- resultado }. No modifica lo recibido. Lo nuevo sale en el orden de los datos.
function M.check(progress, result)
    local old_best = progress.best or {}
    local best = M.apply_result(old_best, result)
    local unlocked = progress.unlocked or {}
    local out = { cosmetics = {}, weapons = {}, best = best }
    for _, c in ipairs(Cosmetics.list) do
        if not unlocked[c.id] and M.met(c.unlock, best) then
            out.cosmetics[#out.cosmetics + 1] = c.id
        end
    end
    for _, id in ipairs(Weapons.order) do
        if M.weapon_unlocked(id, best) and not M.weapon_unlocked(id, old_best) then
            out.weapons[#out.weapons + 1] = id
        end
    end
    return out
end

return M
