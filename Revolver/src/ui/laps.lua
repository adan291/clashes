-- Recámaras ya disparadas en la vuelta actual de cada lado, deducidas solo de los eventos que
-- devuelven las reglas (fire y spin). No calcula reglas: las balas nunca se gastan, esto solo
-- sirve para marcarlas en pantalla.
--
-- Una vuelta termina al disparar la recámara 6 (el puntero pasa a la 1): las marcas se borran.
-- Un giro también las borra, porque el puntero salta a otra recámara (D-028).
local Cylinder = require("src.rules.cylinder")

local M = {}

function M.new()
    return { player = {}, rival = {} }
end

-- Aplica un evento. Devuelve true si con él se completa la vuelta de ese lado.
function M.apply(state, ev)
    if ev.type == "spin" then
        state[ev.who] = {}
    elseif ev.type == "fire" then
        if ev.slot == Cylinder.SIZE then
            state[ev.who] = {}
            return true
        end
        state[ev.who][ev.slot] = true
    end
    return false
end

return M
