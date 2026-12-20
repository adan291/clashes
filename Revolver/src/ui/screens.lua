-- Pila de pantallas mínima. Cada pantalla es una tabla con métodos opcionales:
-- enter(...), leave(), update(dt), draw(), keypressed(key), mousepressed(x, y, button),
-- mousereleased(x, y, button), mousemoved(x, y).
-- Solo la pantalla de arriba recibe update y entrada; se dibuja solo la de arriba.
-- `M.on_change(pantalla)` (opcional) avisa de la pantalla activa tras cada cambio (la música).
local Confirm = require("src.ui.confirm")
local Canvas = require("src.ui.canvas")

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

-- Quita toda la pila y deja solo esta pantalla (salir de una partida con pantallas apiladas).
function M.reset(screen, ...)
    while #stack > 0 do pop() end
    push(screen, ...)
    changed()
end

-- Esc (Spec 008 R2): con una confirmación abierta es "No"; si no, la pantalla decide con su
-- `escape` (pide confirmación) o, si no lo tiene, vuelve atrás con su `back`.
function M.escape()
    local s = stack[#stack]
    if not s then return end
    if s.escape then s:escape() elseif s.back then s:back() end
end

local function forward(name, ...)
    local s = stack[#stack]
    if s and s[name] then s[name](s, ...) end
end

-- Con una confirmación abierta, ella recibe la entrada y la pantalla de debajo se detiene.
function M.update(dt)
    if not Confirm.active() then forward("update", dt) end
end
function M.draw() forward("draw") end
function M.keypressed(key)
    if Confirm.keypressed(key) then return end
    if key == "escape" and not M.captures_text() then return M.escape() end
    forward("keypressed", key)
end
function M.mousepressed(x, y, button)
    -- Las bandas negras de la ventana no hacen nada (Spec 015 R9.6).
    local _, _, inside = Canvas.point(x, y)
    if not inside then return end
    if Confirm.mousepressed(x, y, button) then return end
    forward("mousepressed", x, y, button)
end
function M.mousereleased(x, y, button)
    if Confirm.active() then return end
    forward("mousereleased", x, y, button)
end
function M.mousemoved(x, y)
    if Confirm.mousemoved(x, y) then return end
    forward("mousemoved", x, y)
end
function M.textinput(text) forward("textinput", text) end

-- true si la pantalla de arriba está recibiendo texto (no se usan atajos globales).
function M.captures_text()
    local s = stack[#stack]
    return s ~= nil and s.captures_text ~= nil and s:captures_text() == true
end

return M
