-- Salud máxima de una partida: la del personaje más el modificador del arma (weapon.max_hp_mod, D-067).
-- Se calcula cada vez a partir de run.character y run.weapon; sirve también para copias parciales de
-- una partida (sin arma = sin modificador).
local M = {}

function M.max(run)
    local mod = run.weapon and run.weapon.max_hp_mod or 0
    return math.max(run.character.hp + mod, 1)
end

return M
