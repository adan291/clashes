-- Armas: parámetros del tambor que leen las reglas (R8). Números provisionales.
--   capacity         recámaras del tambor
--   spin_on_start    el tambor gira solo al empezar el duelo
--   spin_on_reload   el tambor gira solo tras recargar (se usa desde la tarea 4)
--   voluntary_spins  giros que el jugador puede gastar por duelo
--   reload_turns     turnos que cuesta recargar (se usa desde la tarea 4)
-- Solo hay un arma jugable: el revólver.
local M = {}

M.revolver = {
    capacity = 6,
    spin_on_start = true,
    spin_on_reload = true,
    voluntary_spins = 2,
    reload_turns = 1,
}

M.default = "revolver"

return M
