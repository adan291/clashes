-- Tambor de 6 recámaras. Cada recámara guarda un id de bala o nil (vacía).
-- El puntero va de 1 a 6. Disparar avanza el puntero; girar lo coloca al azar sin tocar el orden.
local M = {}
M.__index = M

M.SIZE = 6

-- bullets: lista de hasta 6 ids; false o nil cuentan como vacía. Se copia.
function M.new(bullets)
    local self = setmetatable({}, M)
    self.slots = {}
    for i = 1, M.SIZE do
        self.slots[i] = (bullets and bullets[i]) or false
    end
    self.pointer = 1
    return self
end

local function wrap(i)
    return (i - 1) % M.SIZE + 1
end

-- Índice de la recámara que está n posiciones por delante del puntero (0 = la actual).
function M:index_ahead(n)
    return wrap(self.pointer + (n or 0))
end

-- Bala de la recámara n posiciones por delante del puntero, o nil si está vacía.
function M:peek(n)
    return self.slots[self:index_ahead(n)] or nil
end

function M:current()
    return self:peek(0)
end

-- Bala de la recámara i (1..6), o nil si está vacía.
function M:get(i)
    return self.slots[i] or nil
end

-- Pone una bala (o nil para vaciar) en la recámara i.
function M:set(i, bullet)
    assert(i >= 1 and i <= M.SIZE, "recámara fuera de rango")
    self.slots[i] = bullet or false
end

function M:empty_count()
    local n = 0
    for i = 1, M.SIZE do
        if not self.slots[i] then n = n + 1 end
    end
    return n
end

-- Dispara la recámara del puntero y lo avanza. Devuelve la bala (o nil) y el índice disparado.
function M:fire_advance()
    local fired_index = self.pointer
    local bullet = self.slots[fired_index] or nil
    self.pointer = wrap(self.pointer + 1)
    return bullet, fired_index
end

-- Coloca el puntero en una recámara al azar. Devuelve el nuevo índice.
function M:spin(rng)
    self.pointer = rng:random(M.SIZE)
    return self.pointer
end

return M
