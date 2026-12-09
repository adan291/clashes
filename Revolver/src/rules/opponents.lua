-- Rival de cada duelo de la racha (Spec 004 R2). Reglas puras.
--
--   local o = Opponents.pick(n, previous_id, rng)
--   -- o = { id, hp, boss, condition }: rival del duelo n (1, 2, 3...), su salud ya escalada,
--   -- si es jefe y su condición fija (nil si no es jefe).
--
-- Jefe en los duelos múltiplos de Rivals.bosses.every, por turno (sin azar). Si no, uno al azar
-- del tramo del duelo, sin repetir previous_id. Azar: exactamente una tirada (rng:random) en los
-- duelos normales y ninguna en los de jefe.
local Rivals = require("src.data.rivals")

local M = {}

-- Tramo (tabla de Rivals.tiers) del duelo n: el último cuyo `from` es <= n.
function M.tier(n)
    local found = Rivals.tiers[1]
    for _, tier in ipairs(Rivals.tiers) do
        if n >= tier.from then found = tier end
    end
    return found
end

function M.is_boss(n)
    return n % Rivals.bosses.every == 0
end

-- Salud extra del rival en el duelo n (R2.3).
function M.bonus_hp(n)
    local s = Rivals.scaling
    if n < s.from_duel then return 0 end
    return (math.floor((n - s.from_duel) / s.every) + 1) * s.amount
end

function M.pick(n, previous_id, rng)
    if type(n) ~= "number" or n < 1 or n % 1 ~= 0 then
        error("número de duelo no válido: " .. tostring(n), 2)
    end
    local id
    if M.is_boss(n) then
        local order = Rivals.bosses.order
        id = order[(n / Rivals.bosses.every - 1) % #order + 1]
    else
        local options = {}
        for _, rid in ipairs(M.tier(n).rivals) do
            if rid ~= previous_id then options[#options + 1] = rid end
        end
        id = options[rng:random(#options)]
    end
    local r = Rivals[id]
    return { id = id, hp = r.hp + M.bonus_hp(n), boss = r.boss == true, condition = r.condition }
end

-- Definición para Duel.new: copia del rival con la salud escalada (los datos no se modifican).
function M.definition(o)
    local def = {}
    for k, v in pairs(Rivals[o.id]) do def[k] = v end
    def.hp, def.max_hp = o.hp, o.hp
    return def
end

return M
