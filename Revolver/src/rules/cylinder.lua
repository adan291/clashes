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
-- circular: false = el puntero no vuelve de la última recámara a la primera (queda en capacidad + 1).
function M.new(bullets, capacity, circular)
    local self = setmetatable({}, M)
    self.circular = circular ~= false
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
-- Sin tambor circular, nil si cae más allá de la última recámara.
function M:index_ahead(n)
    if self.circular then return wrap(self, self.pointer + (n or 0)) end
    local i = self.pointer + (n or 0)
    return i <= self.capacity and i or nil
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
-- nil = vacía) y deja ninguna recámara gastada. No mueve el puntero (el giro lo decide el duelo),
-- salvo sin tambor circular: vuelve a la recámara 1 (D-067).
function M:reload(bullets)
    if not self.circular then self.pointer = 1 end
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

-- Balas cargadas y sin gastar que quedan por disparar: todas si el tambor es circular; si no, las
-- de la recámara del puntero en adelante. Con 0, el arma necesita recarga.
function M:live_ahead()
    if self.circular then return self:live_count() end
    local n = 0
    for i = self.pointer, self.capacity do
        if self.slots[i] and not self.spent[i] then n = n + 1 end
    end
    return n
end

-- Dispara la recámara del puntero y lo avanza. No la gasta (lo hace el duelo con spend).
-- Devuelve la bala que dispara (nil si vacía o gastada), el índice disparado y si estaba gastada.
function M:fire_advance()
    -- Sin tambor circular y pasado el final (solo un rival sin balas que recargar): clic desde el principio.
    if not self.circular and self.pointer > self.capacity then self.pointer = 1 end
    local fired_index = self.pointer
    local was_spent = self.spent[fired_index] == true
    local bullet = self:live(fired_index)
    self.pointer = self.circular and wrap(self, self.pointer + 1) or self.pointer + 1
    return bullet, fired_index, was_spent
end

-- Dispara una recámara concreta sin mover el puntero. Lo usan armas con caños independientes.
function M:fire_slot(i)
    assert(i >= 1 and i <= self.capacity, "recámara fuera de rango")
    return self:live(i), i, self.spent[i] == true
end

-- Coloca el puntero en una recámara al azar. Devuelve el nuevo índice.
function M:spin(rng)
    self.pointer = rng:random(self.capacity)
    return self.pointer
end

return M
