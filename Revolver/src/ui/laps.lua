-- Recámaras ya disparadas en la vuelta actual de cada lado, deducidas solo de los eventos que
-- devuelven las reglas (fire y spin). No calcula reglas: las balas nunca se gastan, esto solo
-- sirve para marcarlas en pantalla.
--
-- Una vuelta termina al disparar la última recámara (el puntero pasa a la 1): las marcas se borran.
-- Un giro también las borra, porque el puntero salta a otra recámara (D-028).
local Weapons = require("src.data.weapons")

local M = {}

-- size: recámaras del tambor (capacidad del arma); por defecto, las del arma por defecto.
function M.new(size)
    return { player = {}, rival = {}, size = size or Weapons[Weapons.default].capacity }
end

-- Aplica un evento. Devuelve true si con él se completa la vuelta de ese lado.
function M.apply(state, ev)
    if ev.type == "spin" then
        state[ev.who] = {}
    elseif ev.type == "fire" then
        if ev.slot == state.size then
            state[ev.who] = {}
            return true
        end
        state[ev.who][ev.slot] = true
    end
    return false
end

return M
