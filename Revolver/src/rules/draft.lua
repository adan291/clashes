-- Sorteo de balas y elección por turnos del modo Al azar (Spec 017 R8 y R9). Reglas puras: sin
-- love.graphics/audio/window. Números en src/data/azar.lua; ningún id de arma ni de bala.
--
--   local pool = Draft.roll(rng, weapon_id)        -- balas que salen, ordenadas para la pantalla
--   local d = Draft.new(pool, "rival", Draft.picks_each(weapon))
--   local ev, why = d:pick(side, index)           -- eventos draft_pick (y draft_done al acabar), o nil y motivo
--
-- Azar del sorteo: una tirada por bala que sale. Una bala que llega al tope de copias sale de los
-- candidatos antes de la tirada siguiente.
local Azar = require("src.data.azar")
local Balance = require("src.data.run")
local Bullets = require("src.data.bullets")
local Rarities = require("src.data.rarities")
local Weapons = require("src.data.weapons")
local M = {}

local function weapon_of(w)
    local t = type(w) == "string" and Weapons[w] or w
    if type(t) ~= "table" or not t.capacity then error("arma desconocida: " .. tostring(w), 3) end
    return t
end

-- Plomo de base de cada lado: la parte de las recámaras de src/data/azar.lua, hacia abajo.
function M.base(weapon)
    return math.floor(weapon_of(weapon).capacity * Azar.base_share)
end

-- Balas que elige cada lado: las que faltan para llenar el tambor más la reserva.
function M.picks_each(weapon)
    return weapon_of(weapon).capacity - M.base(weapon) + Azar.reserve
end

-- Balas que salen en el sorteo (el doble de lo que elige cada lado).
function M.pool_size(weapon)
    return 2 * M.picks_each(weapon)
end

-- Candidatos del sorteo: el grupo de la recompensa más la bala del arma, solo con rareza de peso > 0.
function M.candidates(weapon_id)
    local out = {}
    local function add(id)
        local r = Bullets[id] and Bullets[id].rarity
        if r and Rarities[r] and Rarities[r].weight > 0 then out[#out + 1] = id end
    end
    for _, id in ipairs(Balance.reward_pool) do add(id) end
    for _, id in ipairs(Balance.weapon_pool[weapon_id] or {}) do add(id) end
    return out
end

-- Una tirada con el peso de la rareza de cada candidato. Devuelve el id.
function M.draw_one(rng, candidates)
    local total = 0
    for _, id in ipairs(candidates) do total = total + Rarities[Bullets[id].rarity].weight end
    local r = rng:random(total)
    for _, id in ipairs(candidates) do
        r = r - Rarities[Bullets[id].rarity].weight
        if r <= 0 then return id end
    end
    return candidates[#candidates]
end

-- Rango de una rareza para ordenar: la más rara primero.
local function rank(id)
    local r = Bullets[id].rarity
    for i, name in ipairs(Rarities.order) do
        if name == r then return i end
    end
    return 0
end

-- Balas que salen con esa arma, ya ordenadas por rareza (de la más rara a la más común) y, dentro de la
-- rareza, en el orden de los candidatos (R8.5).
function M.roll(rng, weapon_id)
    local weapon = weapon_of(weapon_id)
    local cand = M.candidates(weapon_id)
    local order = {}
    for i, id in ipairs(cand) do order[id] = i end
    local copies, picked = {}, {}
    local available = {}
    for i, id in ipairs(cand) do available[i] = id end
    for _ = 1, M.pool_size(weapon) do
        if #available == 0 then break end -- no pasa con los datos de hoy
        local id = M.draw_one(rng, available)
        picked[#picked + 1] = id
        copies[id] = (copies[id] or 0) + 1
        if copies[id] >= Azar.max_copies then
            for i, a in ipairs(available) do
                if a == id then table.remove(available, i) break end
            end
        end
    end
    table.sort(picked, function(a, b)
        local ra, rb = rank(a), rank(b)
        if ra ~= rb then return ra > rb end
        return order[a] < order[b]
    end)
    return picked
end

local D = {}
D.__index = D

-- pool: lista de balas que salieron (se copia); first: "player" o "rival"; picks_each: balas de cada lado.
function M.new(pool, first, picks_each)
    if first ~= "player" and first ~= "rival" then error("lado no válido: " .. tostring(first), 2) end
    local self = setmetatable({}, D)
    self.pool = {}
    for i, id in ipairs(pool) do self.pool[i] = id end
    self.taken = {}
    self.turn = first
    self.picks_each = picks_each
    self.picks = { player = {}, rival = {} }
    self.done = #self.pool == 0
    return self
end

local function other(side) return side == "player" and "rival" or "player" end

-- Número de la elección que le toca a `side` (1 = la primera).
function D:pick_number(side)
    return #self.picks[side] + 1
end

-- Elige la bala `index` de la lista para `side`. Devuelve los eventos o nil y el motivo, sin cambiar nada.
function D:pick(side, index)
    if self.done then return nil, "la elección ha terminado" end
    if side ~= "player" and side ~= "rival" then return nil, "lado no válido" end
    if side ~= self.turn then return nil, "no es su turno" end
    if type(index) ~= "number" or index < 1 or index > #self.pool or index % 1 ~= 0 then
        return nil, "bala fuera de la lista"
    end
    if self.taken[index] then return nil, "bala ya cogida" end
    self.taken[index] = side
    local list = self.picks[side]
    list[#list + 1] = self.pool[index]
    local events = { { type = "draft_pick", side = side, index = index, bullet = self.pool[index] } }
    local left = 0
    for i = 1, #self.pool do if not self.taken[i] then left = left + 1 end end
    if left == 0 then
        self.done = true
        events[#events + 1] = { type = "draft_done" }
    else
        self.turn = other(side)
    end
    return events
end

-- Índices libres, en orden.
function D:free()
    local out = {}
    for i = 1, #self.pool do
        if not self.taken[i] then out[#out + 1] = i end
    end
    return out
end

return M
