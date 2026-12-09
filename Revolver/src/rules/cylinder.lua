-- Tambor con tantas recámaras como la capacidad del arma (src/data/weapons.lua).
-- Cada recámara guarda un id de bala o false (vacía) en `slots`, y si está gastada en `spent`.
-- Una recámara gastada conserva su bala (para dibujarla y recargarla) pero dispara como vacía.
-- El puntero va de 1 a la capacidad. Disparar avanza el puntero; girar lo coloca al azar sin tocar el orden.
-- Quién marca una recámara como gastada lo decide el duelo (spend), al terminar el disparo completo.
local Weapons = require("src.data.weapons")

local M = {}
M.__index = M

-- bullets: lista de hasta `capacity` ids; false o nil cuentan como vacía. Se copia.
-- capacity: recámaras del tambor; por defecto, las del arma por defecto.
function M.new(bullets, capacity)
    local self = setmetatable({}, M)
    self.capacity = capacity or Weapons[Weapons.default].capacity
    assert(type(self.capacity) == "number" and self.capacity >= 2 and self.capacity % 1 == 0,
        "capacidad de tambor no válida")
    self.slots = {}
    self.spent = {}
    for i = 1, self.capacity do
        self.slots[i] = (bullets and bullets[i]) or false
        self.spent[i] = false
    end
    self.pointer = 1
    return self
end

function M:size()
    return self.capacity
end

local function wrap(self, i)
    return (i - 1) % self.capacity + 1
end

-- Índice de la recámara que está n posiciones por delante del puntero (0 = la actual).
function M:index_ahead(n)
    return wrap(self, self.pointer + (n or 0))
end

-- Bala cargada en la recámara i (1..capacidad), gastada o no; nil si está vacía.
function M:get(i)
    return self.slots[i] or nil
end

function M:is_spent(i)
    return self.spent[i] == true
end

-- Bala que dispararía la recámara i: nil si está vacía o gastada.
function M:live(i)
    if self.spent[i] then return nil end
    return self.slots[i] or nil
end

-- Bala que dispararía la recámara n posiciones por delante del puntero (nil si vacía o gastada).
function M:peek(n)
    return self:live(self:index_ahead(n))
end

function M:current()
    return self:peek(0)
end

-- Pone una bala (o nil para vaciar) en la recámara i. La recámara deja de estar gastada.
function M:set(i, bullet)
    assert(i >= 1 and i <= self.capacity, "recámara fuera de rango")
    self.slots[i] = bullet or false
    self.spent[i] = false
end

-- Recarga (R2): sustituye todo el contenido por `bullets` (lista de hasta `capacity` ids; false o
-- nil = vacía) y deja ninguna recámara gastada. No mueve el puntero: el giro lo decide el duelo.
function M:reload(bullets)
    for i = 1, self.capacity do
        self.slots[i] = (bullets and bullets[i]) or false
        self.spent[i] = false
    end
end

-- Marca como gastada la recámara i si tiene bala. Devuelve true si ha quedado gastada ahora.
function M:spend(i)
    assert(i >= 1 and i <= self.capacity, "recámara fuera de rango")
    if not self.slots[i] or self.spent[i] then return false end
    self.spent[i] = true
    return true
end

-- Recámaras sin bala (no cuenta las gastadas).
function M:empty_count()
    local n = 0
    for i = 1, self.capacity do
        if not self.slots[i] then n = n + 1 end
    end
    return n
end

function M:spent_count()
    local n = 0
    for i = 1, self.capacity do
        if self.spent[i] then n = n + 1 end
    end
    return n
end

-- Balas cargadas y sin gastar.
function M:live_count()
    return self.capacity - self:empty_count() - self:spent_count()
end

-- Dispara la recámara del puntero y lo avanza. No la gasta (lo hace el duelo con spend).
-- Devuelve la bala que dispara (nil si vacía o gastada), el índice disparado y si estaba gastada.
function M:fire_advance()
    local fired_index = self.pointer
    local was_spent = self.spent[fired_index] == true
    local bullet = self:live(fired_index)
    self.pointer = wrap(self, self.pointer + 1)
    return bullet, fired_index, was_spent
end

-- Coloca el puntero en una recámara al azar. Devuelve el nuevo índice.
function M:spin(rng)
    self.pointer = rng:random(self.capacity)
    return self.pointer
end

return M
