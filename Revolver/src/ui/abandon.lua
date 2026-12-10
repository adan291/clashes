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

function M.ask(run, seed)
    Confirm.open(M.TEXT, function() M.go(run, seed) end)
end

return M
