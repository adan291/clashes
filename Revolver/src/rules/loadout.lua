-- Carga: qué bala de la cartuchera va en cada recámara del tambor (false = vacía).
-- El número de recámaras es la capacidad del arma (src/data/weapons.lua).
-- Cada bala de la cartuchera solo puede estar en una recámara a la vez: la validación
-- compara recuentos con la cartuchera. Regla pura: sin love.*.
local Weapons = require("src.data.weapons")

local M = {}
M.__index = M

local function default_capacity()
    return Weapons[Weapons.default].capacity
end

local function valid_slot(self, slot)
    return type(slot) == "number" and slot >= 1 and slot <= self.capacity and slot % 1 == 0
end

local function counts_of(self)
    local c = {}
    for i = 1, self.capacity do
        local id = self.slots[i]
        if id then c[id] = (c[id] or 0) + 1 end
    end
    return c
end

-- cartuchera: objeto de src.rules.bandolier (se guarda la referencia).
-- previa: lista de `capacity` recámaras (false = vacía) o nil. Se recorre en orden de recámara y
-- cada bala que ya no quede en la cartuchera deja su recámara vacía (R2.3).
-- capacity: recámaras del tambor; por defecto, las del arma por defecto.
function M.new(bandolier, previous, capacity)
    local self = setmetatable({}, M)
    self.bandolier = bandolier
    self.capacity = capacity or default_capacity()
    self.slots = {}
    local used = {}
    for i = 1, self.capacity do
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

function M:size()
    return self.capacity
end

-- Pone la bala id en la recámara (sustituye la que hubiera). Devuelve true si la carga
-- resultante es válida; si no, false sin cambiar nada (R2.4).
function M:place(slot, id)
    if not valid_slot(self, slot) or type(id) ~= "string" then return false end
    local old = self.slots[slot]
    self.slots[slot] = id
    if not self:is_valid() then
        self.slots[slot] = old
        return false
    end
    if self.mark_slot == slot then self.mark_slot = false end -- la copia marcada sale de esa recámara
    return true
end

-- Vacía la recámara. Devuelve la bala que había (o false), o nil si la recámara no existe.
function M:clear(slot)
    if not valid_slot(self, slot) then return nil end
    local old = self.slots[slot]
    self.slots[slot] = false
    if self.mark_slot == slot then self.mark_slot = false end
    return old
end
-- Saloon (Spec 016 R3.2, tarea 11): recámara donde está la copia marcada de la cartuchera. Sin
-- elegir (mark_slot nil), la copia marcada va a la primera recámara con esa bala (como antes de la
-- marca). Devuelve la recámara, false si la copia marcada queda fuera del tambor, o nil si no hay
-- copia marcada en la cartuchera.
function M:marked_slot()
    local m = self.bandolier.mark
    local id = m and self.bandolier.items[m]
    if not id then return nil end
    if self.mark_slot ~= nil then return self.mark_slot end
    for i = 1, self.capacity do
        if self.slots[i] == id then return i end
    end
    return false
end
-- Fija dónde está la copia marcada: una recámara con su bala, o false si queda fuera del tambor.
function M:set_marked_slot(slot)
    local m = self.bandolier.mark
    local id = m and self.bandolier.items[m]
    if not id then return false end
    if slot ~= false and not (valid_slot(self, slot) and self.slots[slot] == id) then return false end
    self.mark_slot = slot
    return true
end

-- Cada bala cargada se posee al menos tantas veces como aparece.
function M:is_valid()
    for id, n in pairs(counts_of(self)) do
        if n > self.bandolier:count(id) then return false end
    end
    return true
end

-- Copia de las recámaras (false = vacía), lista para Duel.new.
function M:bullets()
    local out = {}
    for i = 1, self.capacity do out[i] = self.slots[i] end
    return out
end

-- Balas de la cartuchera que no están en el tambor, en el orden de la cartuchera.
function M:left_out()
    local remaining = counts_of(self)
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

-- Datos simples (R1.4): las recámaras.
function M:to_data()
    return self:bullets()
end

-- Reconstruye una carga exacta. Error si los datos no son `capacity` recámaras válidas para la cartuchera.
function M.from_data(bandolier, t, capacity)
    if type(t) ~= "table" then error("carga: datos no válidos", 2) end
    local self = setmetatable({ bandolier = bandolier, capacity = capacity or default_capacity(), slots = {} }, M)
    for i = 1, self.capacity do
        local id = t[i]
        if id ~= false and type(id) ~= "string" then error("carga: recámara " .. i .. " no válida", 2) end
        self.slots[i] = id
    end
    if not self:is_valid() then error("carga: balas que no están en la cartuchera", 2) end
    return self
end

return M
