-- Generador con semilla para las reglas. Envuelve love.math.RandomGenerator (sin love.graphics/audio/window).
local M = {}
M.__index = M

function M.new(seed)
    local self = setmetatable({}, M)
    self.gen = love.math.newRandomGenerator(seed or 0)
    return self
end

-- Entero uniforme en 1..n.
function M:random(n)
    return self.gen:random(n)
end

function M:get_state()
    return self.gen:getState()
end

function M:set_state(state)
    self.gen:setState(state)
end

return M
