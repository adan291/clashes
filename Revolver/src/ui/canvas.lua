-- Lienzo de 640x360 ampliado con escala entera y centrado en la ventana.
-- layout y to_canvas son cálculos puros (se prueban sin ventana); init, begin y finish usan
-- love.graphics.
local Palette = require("src.data.palette")

local M = {}

M.W, M.H = 640, 360

-- Escala entera más grande que cabe (mínimo 1) y desplazamiento para centrar.
function M.layout(win_w, win_h)
    local scale = math.max(1, math.floor(math.min(win_w / M.W, win_h / M.H)))
    local ox = math.floor((win_w - M.W * scale) / 2)
    local oy = math.floor((win_h - M.H * scale) / 2)
    return scale, ox, oy
end

-- Coordenadas de ventana (ratón) a píxel del lienzo. inside indica si cae dentro del lienzo.
function M.to_canvas(x, y, win_w, win_h)
    local scale, ox, oy = M.layout(win_w, win_h)
    local cx = math.floor((x - ox) / scale)
    local cy = math.floor((y - oy) / scale)
    local inside = cx >= 0 and cy >= 0 and cx < M.W and cy < M.H
    return cx, cy, inside
end

local canvas

-- Filtro sin suavizado para todo lo que se cree después (imágenes, fuentes, el lienzo).
function M.init()
    if canvas then return end -- una vez: las pantallas lo llaman al dibujar
    love.graphics.setDefaultFilter("nearest", "nearest")
    canvas = love.graphics.newCanvas(M.W, M.H)
    canvas:setFilter("nearest", "nearest")
end

local function clear_black()
    local k = Palette.negro
    love.graphics.clear(k[1], k[2], k[3], 1)
end

function M.begin()
    love.graphics.setCanvas(canvas)
    clear_black()
end

-- M.overlay (opcional): función que dibuja encima de la pantalla, aún dentro del lienzo.
function M.finish()
    if M.overlay then M.overlay() end
    love.graphics.setCanvas()
    local scale, ox, oy = M.layout(love.graphics.getDimensions())
    clear_black()
    local w = Palette.blanco
    love.graphics.setColor(w[1], w[2], w[3], 1)
    love.graphics.draw(canvas, ox, oy, 0, scale, scale)
end

-- Ratón en coordenadas del lienzo.
function M.mouse()
    local x, y = love.mouse.getPosition()
    local w, h = love.graphics.getDimensions()
    return M.to_canvas(x, y, w, h)
end

return M
