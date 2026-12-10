-- Mesas de La Horca (Spec 007 R4.3). Regla pura: sin love.*; el azar viene de un generador con semilla.
--
--   Matchmaking.pick(fotos, racha, rng) -> lista de fotos (las mismas tablas, sin repetir)
--
-- Elige entre tables_min y tables_max fotos (src/data/run.lua): siempre una por encima de tu
-- racha y una por debajo si las hay (las más cercanas), y el resto por cercanía de racha. Los
-- empates de cercanía se resuelven con el generador. Orden del azar: 1 tirada para el número de
-- mesas y 1 por foto, en el orden de la lista. La lista sale ordenada por racha ascendente.
local Balance = require("src.data.run")

local M = {}

function M.pick(photos, streak, rng)
    local n = Balance.tables_min + rng:random(Balance.tables_max - Balance.tables_min + 1) - 1
    local items = {}
    for i, photo in ipairs(photos) do
        items[i] = { photo = photo, index = i, dist = math.abs(photo.streak - streak), tie = rng:random(1000000) }
    end
    table.sort(items, function(a, b)
        if a.dist ~= b.dist then return a.dist < b.dist end
        if a.tie ~= b.tie then return a.tie < b.tie end
        return a.index < b.index
    end)

    local chosen, taken = {}, {}
    local function take(item)
        if item and #chosen < n and not taken[item] then
            taken[item] = true
            chosen[#chosen + 1] = item
        end
    end
    local above, below
    for _, item in ipairs(items) do
        if not above and item.photo.streak > streak then above = item end
        if not below and item.photo.streak < streak then below = item end
    end
    take(above)
    take(below)
    for _, item in ipairs(items) do take(item) end

    table.sort(chosen, function(a, b)
        if a.photo.streak ~= b.photo.streak then return a.photo.streak < b.photo.streak end
        return a.index < b.index
    end)
    local out = {}
    for i, item in ipairs(chosen) do out[i] = item.photo end
    return out
end

-- Muro "Se busca" (R4.4, R4.8): las Balance.wanted_size fotos de más racha de una lista ya ordenada
-- por racha descendente (Photos.list con sort = "streak"). Son los Most Wanted.
function M.wall(sorted)
    local wall = {}
    for i = 1, math.min(Balance.wanted_size, #sorted) do wall[i] = sorted[i] end
    return wall
end

-- Lista ordenada por racha descendente (a igualdad, la de más atrás en la lista primero, como
-- Photos.list), sin modificar la original. Para quien no tenga Photos.list (el bot y la simulación).
function M.by_streak(photos)
    local items = {}
    for i, p in ipairs(photos) do items[i] = { photo = p, index = i } end
    table.sort(items, function(a, b)
        if a.photo.streak ~= b.photo.streak then return a.photo.streak > b.photo.streak end
        return a.index > b.index
    end)
    local out = {}
    for i, item in ipairs(items) do out[i] = item.photo end
    return out
end

return M
