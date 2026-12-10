-- Esc en plena partida (Spec 008 R2.1): pide confirmación y, si se acepta, deja la partida sin
-- guardar su resultado (D-089) y vuelve al Polvorín, o a La Horca en una racha PvP (como ya hace
-- salir de La Horca, la mejor racha PvP sí se guarda).
local Screens = require("src.ui.screens")
local Confirm = require("src.ui.confirm")

local M = {}

M.TEXT = "¿Abandonar la partida?"

-- Pantalla a la que se vuelve al abandonar, con sus argumentos: devuelve módulo y semilla.
function M.destination(run, seed)
    if run and run.mode == "pvp" then return require("src.ui.horca_view"), seed + 1 end
    return require("src.ui.polvorin_view"), seed + 1
end

function M.go(run, seed)
    if run and run.mode == "pvp" then require("src.ui.final").save_pvp_best(run.streak) end
    local screen, next_seed = M.destination(run, seed)
    Screens.reset(screen, next_seed)
end

-- Desafío del día (R2.3, D-092): el intento se gasta al cerrar la primera carga. Antes no cuenta;
-- después, el diálogo lo avisa.
M.DAILY_NOTE = "El intento de hoy ya cuenta: no podrás repetirlo."

function M.daily_spent(run)
    if not run or run.mode ~= "daily" then return false end
    return not (run.phase == "load" and run:duel_number() == 1)
end

function M.ask(run, seed)
    Confirm.open(M.TEXT, function() M.go(run, seed) end, M.daily_spent(run) and M.DAILY_NOTE or nil)
end

return M
