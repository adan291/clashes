-- Lienzo de 640x360 ampliado con escala entera y centrado en la ventana.
-- layout y to_canvas son cálculos puros (se prueban sin ventana); init, begin y finish usan
-- love.graphics.
local Palette = require("src.data.palette")
local Settings = require("src.settings")

local M = {}

M.W, M.H = 640, 360

-- Escala y desplazamiento para centrar el lienzo sin deformarlo (Spec 015 R9.2 y R9.4).
-- pixel (la opción "Píxel exacto", no por defecto desde la petición del 2K): la escala entera más grande que cabe (mínimo 1);
-- si no, la escala libre que cabe, con bandas negras donde sobre.
function M.layout(win_w, win_h, pixel)
    if pixel == nil then pixel = Settings.get("pixel_exact") end
    local fit = math.min(win_w / M.W, win_h / M.H)
    local scale = pixel and math.max(1, math.floor(fit)) or fit
    -- 1e-6: con escala libre, 360 * (768 / 360) puede dar 768.0000000000001 y desplazar el lienzo un píxel.
    local ox = math.floor((win_w - M.W * scale) / 2 + 1e-6)
    local oy = math.floor((win_h - M.H * scale) / 2 + 1e-6)
    return scale, ox, oy
end

-- Coordenadas de ventana (ratón) a píxel del lienzo. inside indica si cae dentro del lienzo.
function M.to_canvas(x, y, win_w, win_h, pixel)
    local scale, ox, oy = M.layout(win_w, win_h, pixel)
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

-- Tamaño de la ventana. Sin gráficos (pruebas) se supone 1280x720, o M.test_window = { w, h }.
M.test_window = nil
function M.window_size()
    if love.graphics and love.graphics.getDimensions then return love.graphics.getDimensions() end
    local tw = M.test_window
    if tw then return tw.w, tw.h end
    return 1280, 720
end

-- Un punto de la ventana en coordenadas del lienzo (x, y, inside).
function M.point(x, y)
    local w, h = M.window_size()
    return M.to_canvas(x, y, w, h)
end

-- Ratón en coordenadas del lienzo.
function M.mouse()
    local x, y = love.mouse.getPosition()
    return M.point(x, y)
end

return M
