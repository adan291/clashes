-- Daño por bala a lo largo de la partida, a partir de los eventos "damage" del historial de cada
-- duelo. Sin love.*. Lo usa run.lua (run.damage_by_bullet) y lo muestra final.lua (R8.1).
--
-- Cuenta el daño hecho por `side` (por defecto "player") al otro lado. La quemadura cuenta para
-- Fuego y la mecha para Dinamita (sus eventos llevan cause y no bullet). Daño esquivado o
-- absorbido por el escudo no cuenta (amount ya es el daño real).
local M = {}

M.CAUSE_BULLET = { burn = "fuego", fuse = "dinamita" }

function M.new()
    return { by = {}, order = {} }
end

-- Suma al recuento los eventos de `history`. Devuelve el mismo recuento.
function M.add_damage(tally, history, side)
    side = side or "player"
    for _, e in ipairs(history) do
        if e.type == "damage" and e.source == side and e.target ~= side and (e.amount or 0) > 0 then
            local id = e.bullet or M.CAUSE_BULLET[e.cause]
            if id then
                if not tally.by[id] then
                    tally.by[id] = 0
                    tally.order[#tally.order + 1] = id
                end
                tally.by[id] = tally.by[id] + e.amount
            end
        end
    end
    return tally
end

-- Bala que más daño hizo y cuánto. Empate: la que hizo daño antes. Sin daño: nil, 0.
function M.best_bullet(tally)
    local best, most = nil, 0
    for _, id in ipairs(tally.order) do
        if tally.by[id] > most then best, most = id, tally.by[id] end
    end
    return best, most
end

return M
