-- Cartuchera: las balas que posee el jugador, en orden, hasta un tope (src/data/run.lua).
-- Lista de ids de bala. Sin estado de duelo. Regla pura: sin love.*.
local RunData = require("src.data.run")

local M = {}
M.__index = M

local function check_id(id)
    if type(id) ~= "string" or id == "" then
        error("cartuchera: id de bala no válido: " .. tostring(id), 3)
    end
end

-- lista: ids de bala (se copia). max: tope opcional; por defecto RunData.bandolier_max.
function M.new(list, max)
    local self = setmetatable({}, M)
    self.max = max or RunData.bandolier_max
    self.items = {}
    list = list or {}
    if #list > self.max then
        error("cartuchera: " .. #list .. " balas superan el tope de " .. self.max, 2)
    end
    for i = 1, #list do
        check_id(list[i])
        self.items[i] = list[i]
    end
    return self
end

-- Marca de copia (Spec 016 R3.2, tarea 11): posición de la copia concreta que lleva el +3 del Saloon.
-- La cartuchera la mantiene al quitar o cambiar balas (si esa copia sale, se pierde). nil = sin marca.
function M:set_mark(i)
    if i == nil then self.mark = nil; return true end
    if type(i) ~= "number" or i < 1 or i > #self.items or i % 1 ~= 0 then return false end
    self.mark = i
    return true
end
function M:size() return #self.items end

function M:is_full() return #self.items >= self.max end

-- Añade al final. Devuelve false sin cambiar nada si está llena.
function M:add(id)
    check_id(id)
    if self:is_full() then return false end
    self.items[#self.items + 1] = id
    return true
end

-- Quita la bala de la posición i. Devuelve su id, o nil sin cambiar nada si i no existe.
function M:remove(i)
    if type(i) ~= "number" or i < 1 or i > #self.items or i % 1 ~= 0 then return nil end
    if self.mark then
        if self.mark == i then self.mark = nil elseif self.mark > i then self.mark = self.mark - 1 end
    end
    return table.remove(self.items, i)
end

-- Cambia la bala de la posición i por id. Devuelve la que sale, o nil sin cambiar nada si i no existe.
function M:replace(i, id)
    check_id(id)
    if type(i) ~= "number" or i < 1 or i > #self.items or i % 1 ~= 0 then return nil end
    local old = self.items[i]
    if self.mark == i then self.mark = nil end
    self.items[i] = id
    return old
end

-- Bala fija (D-123): solo la quita el Enterrador. Por id o por posición.
function M.is_locked_id(id)
    return (RunData.locked_bullets or {})[id] == true
end
function M:locked(i)
    return M.is_locked_id(self.items[i])
end
-- Posiciones de las balas que sí se pueden cambiar o descartar.
function M:free_positions()
    local out = {}
    for i, id in ipairs(self.items) do
        if not M.is_locked_id(id) then out[#out + 1] = i end
    end
    return out
end
function M:count(id)
    local n = 0
    for _, v in ipairs(self.items) do
        if v == id then n = n + 1 end
    end
    return n
end

-- Copia de la lista.
function M:list()
    local out = {}
    for i, v in ipairs(self.items) do out[i] = v end
    return out
end

-- Datos simples para guardar o enviar (R1.4).
function M:to_data()
    return { max = self.max, bullets = self:list(), mark = self.mark }
end

function M.from_data(t)
    if type(t) ~= "table" or type(t.bullets) ~= "table" then
        error("cartuchera: datos no válidos", 2)
    end
    local self = M.new(t.bullets, t.max)
    self:set_mark(t.mark)
    return self
end

return M
