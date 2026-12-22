-- Salud máxima de una partida: la del personaje más el modificador del arma (weapon.max_hp_mod, D-067).
-- Se calcula cada vez a partir de run.character y run.weapon; sirve también para copias parciales de
-- una partida (sin arma = sin modificador).
local M = {}

function M.weapon_mod(run)
    local w = run.weapon
    if not w then return 0 end
    if w.pve_hp_mod and (run.mode == "pve" or run.mode == "camino" or run.mode == "daily" or run.mode == "practice") then
        local mod = w.pve_hp_mod[run.character.id]
        if mod ~= nil then return mod end
    end
    return w.max_hp_mod or 0
end

function M.max(run)
    local mod = M.weapon_mod(run)
    return math.max(run.character.hp + mod - (run.max_hp_lost or 0), 1) -- max_hp_lost: Armero (Spec 015 R13)
end

return M
