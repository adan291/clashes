-- Carga: qué bala de la cartuchera va en cada una de las 6 recámaras (false = vacía).
-- Cada bala de la cartuchera solo puede estar en una recámara a la vez: la validación
-- compara recuentos con la cartuchera. Regla pura: sin love.*.
local M = {}
M.__index = M

M.SLOTS = 6

local function valid_slot(slot)
    return type(slot) == "number" and slot >= 1 and slot <= M.SLOTS and slot % 1 == 0
end

local function counts_of(slots)
    local c = {}
    for i = 1, M.SLOTS do
        local id = slots[i]
        if id then c[id] = (c[id] or 0) + 1 end
    end
    return c
end

-- cartuchera: objeto de src.rules.bandolier (se guarda la referencia).
-- previa: lista de 6 (false = vacía) o nil. Se recorre en orden de recámara y cada
-- bala que ya no quede en la cartuchera deja su recámara vacía (R2.3).
function M.new(bandolier, previous)
    local self = setmetatable({}, M)
    self.bandolier = bandolier
    self.slots = {}
    local used = {}
    for i = 1, M.SLOTS do
        local id = previous and previous[i] or false
        if id and (used[id] or 0) < bandolier:count(id) then
            used[id] = (used[id] or 0) + 1
            self.slots[i] = id
        else
            self.slots[i] = false
        end
    end
    return self
end

-- Pone la bala id en la recámara (sustituye la que hubiera). Devuelve true si la carga
-- resultante es válida; si no, false sin cambiar nada (R2.4).
function M:place(slot, id)
    if not valid_slot(slot) or type(id) ~= "string" then return false end
    local old = self.slots[slot]
    self.slots[slot] = id
    if not self:is_valid() then
        self.slots[slot] = old
        return false
    end
    return true
end

-- Vacía la recámara. Devuelve la bala que había (o false), o nil si la recámara no existe.
function M:clear(slot)
    if not valid_slot(slot) then return nil end
    local old = self.slots[slot]
    self.slots[slot] = false
    return old
end

-- Cada bala cargada se posee al menos tantas veces como aparece.
function M:is_valid()
    for id, n in pairs(counts_of(self.slots)) do
        if n > self.bandolier:count(id) then return false end
    end
    return true
end

-- Copia de las 6 recámaras (false = vacía), lista para Duel.new.
function M:bullets()
    local out = {}
    for i = 1, M.SLOTS do out[i] = self.slots[i] end
    return out
end

-- Balas de la cartuchera que no están en el tambor, en el orden de la cartuchera.
function M:left_out()
    local remaining = counts_of(self.slots)
    local out = {}
    for _, id in ipairs(self.bandolier:list()) do
        if (remaining[id] or 0) > 0 then
            remaining[id] = remaining[id] - 1
        else
            out[#out + 1] = id
        end
    end
    return out
end

-- Datos simples (R1.4): las 6 recámaras.
function M:to_data()
    return self:bullets()
end

-- Reconstruye una carga exacta. Error si los datos no son 6 recámaras válidas para la cartuchera.
function M.from_data(bandolier, t)
    if type(t) ~= "table" then error("carga: datos no válidos", 2) end
    local self = setmetatable({ bandolier = bandolier, slots = {} }, M)
    for i = 1, M.SLOTS do
        local id = t[i]
        if id ~= false and type(id) ~= "string" then error("carga: recámara " .. i .. " no válida", 2) end
        self.slots[i] = id
    end
    if not self:is_valid() then error("carga: balas que no están en la cartuchera", 2) end
    return self
end

return M
