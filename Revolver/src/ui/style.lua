-- Colores, fuentes y piezas de dibujo compartidas por las pantallas de selección, recompensa y
-- final. Las fuentes se crean al primer dibujo: el resto del módulo no usa love.graphics, así
-- que las pantallas se pueden crear en pruebas sin ventana.
local BulletData = require("src.data.bullets")

local M = {}

M.C = {
    bg = { 0.16, 0.10, 0.07 },
    panel = { 0.24, 0.16, 0.11 },
    ink = { 0.96, 0.88, 0.70 },
    dim = { 0.70, 0.60, 0.48 },
    faint = { 0.45, 0.37, 0.30 },
    pointer = { 1.00, 0.85, 0.25 },
    dark = { 0.10, 0.07, 0.05 },
    empty = { 0.12, 0.08, 0.06 },
    button = { 0.55, 0.32, 0.14 },
    button_edge = { 0.95, 0.75, 0.40 },
    hp = { 0.80, 0.22, 0.20 },
}

local fonts
function M.fonts()
    if not fonts then
        fonts = {
            small = love.graphics.newFont(16),
            body = love.graphics.newFont(19),
            mid = love.graphics.newFont(24),
            big = love.graphics.newFont(32),
            title = love.graphics.newFont(40),
            huge = love.graphics.newFont(56),
        }
    end
    return fonts
end

function M.color(c, a)
    love.graphics.setColor(c[1], c[2], c[3], a or 1)
end

function M.inside(b, x, y)
    return x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h
end

-- Botón o tarjeta pulsable: { label, x, y, w, h }. selected la resalta.
function M.draw_button(b, selected)
    local C, f = M.C, M.fonts()
    M.color(C.button)
    love.graphics.rectangle("fill", b.x, b.y, b.w, b.h, 8)
    M.color(selected and C.pointer or C.button_edge)
    love.graphics.setLineWidth(selected and 5 or 2)
    love.graphics.rectangle("line", b.x, b.y, b.w, b.h, 8)
    love.graphics.setLineWidth(1)
    love.graphics.setFont(f.mid)
    M.color(C.ink)
    love.graphics.printf(b.label, b.x, b.y + (b.h - f.mid:getHeight()) / 2, b.w, "center")
end

-- Recámara como círculo con la letra de la bala (o hueco si está vacía).
function M.draw_chamber(x, y, r, bullet, ring)
    local C, f = M.C, M.fonts()
    if bullet then
        M.color(BulletData[bullet].color)
        love.graphics.circle("fill", x, y, r)
        love.graphics.setFont(f.mid)
        M.color(C.dark)
        love.graphics.printf(BulletData[bullet].letter, x - r, y - f.mid:getHeight() / 2, r * 2, "center")
    else
        M.color(C.empty)
        love.graphics.circle("fill", x, y, r)
        M.color(C.faint)
        love.graphics.setLineWidth(2)
        love.graphics.circle("line", x, y, r)
        love.graphics.setFont(f.small)
        love.graphics.printf("vacía", x - r, y - f.small:getHeight() / 2, r * 2, "center")
    end
    if ring then
        M.color(ring)
        love.graphics.setLineWidth(5)
        love.graphics.circle("line", x, y, r + 5)
    end
    love.graphics.setLineWidth(1)
end

return M
