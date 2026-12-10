-- Pila de pantallas mínima. Cada pantalla es una tabla con métodos opcionales:
-- enter(...), leave(), update(dt), draw(), keypressed(key), mousepressed(x, y, button),
-- mousereleased(x, y, button), mousemoved(x, y).
-- Solo la pantalla de arriba recibe update y entrada; se dibuja solo la de arriba.
-- `M.on_change(pantalla)` (opcional) avisa de la pantalla activa tras cada cambio (la música).
local M = {}

local stack = {}

M.on_change = nil

local function changed()
    if M.on_change and stack[#stack] then M.on_change(stack[#stack]) end
end

function M.top()
    return stack[#stack]
end

local function push(screen, ...)
    stack[#stack + 1] = screen
    if screen.enter then screen:enter(...) end
end

local function pop()
    local screen = table.remove(stack)
    if screen and screen.leave then screen:leave() end
    return screen
end

function M.push(screen, ...)
    push(screen, ...)
    changed()
end

function M.pop()
    local screen = pop()
    changed()
    return screen
end

-- Sustituye la pantalla de arriba (un solo aviso: la de debajo no llega a anunciarse).
function M.switch(screen, ...)
    pop()
    push(screen, ...)
    changed()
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
function M.textinput(text) forward("textinput", text) end

-- true si la pantalla de arriba está recibiendo texto (no se usan atajos globales).
function M.captures_text()
    local s = stack[#stack]
    return s ~= nil and s.captures_text ~= nil and s:captures_text() == true
end

return M
