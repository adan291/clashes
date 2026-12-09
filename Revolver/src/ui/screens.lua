-- Pila de pantallas mínima. Cada pantalla es una tabla con métodos opcionales:
-- enter(...), leave(), update(dt), draw(), keypressed(key), mousepressed(x, y, button),
-- mousereleased(x, y, button), mousemoved(x, y).
-- Solo la pantalla de arriba recibe update y entrada; se dibuja solo la de arriba.
local M = {}

local stack = {}

function M.top()
    return stack[#stack]
end

function M.push(screen, ...)
    stack[#stack + 1] = screen
    if screen.enter then screen:enter(...) end
end

function M.pop()
    local screen = table.remove(stack)
    if screen and screen.leave then screen:leave() end
    return screen
end

-- Sustituye la pantalla de arriba.
function M.switch(screen, ...)
    M.pop()
    M.push(screen, ...)
end

local function forward(name, ...)
    local s = stack[#stack]
    if s and s[name] then s[name](s, ...) end
end

function M.update(dt) forward("update", dt) end
function M.draw() forward("draw") end
function M.keypressed(key) forward("keypressed", key) end
function M.mousepressed(x, y, button) forward("mousepressed", x, y, button) end
function M.mousereleased(x, y, button) forward("mousereleased", x, y, button) end
function M.mousemoved(x, y) forward("mousemoved", x, y) end

return M
