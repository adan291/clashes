-- Hoja de prueba del pistolero (modo --figures, Spec 006, tarea 2): El Chico a x1, x2 y caras
-- a x3 con sus gestos, y una maqueta del duelo con el pistolero x3 junto al tambor x2.
-- Lienzo de 640x360.
local Palette = require("src.data.palette")
local Figures = require("src.data.figures")
local Figure = require("src.ui.figure")
local Sprites = require("src.ui.sprites")
local Fonts = require("src.ui.fonts")

local M = {}
local t = 0

local function color(name)
    local c = Palette[name]
    love.graphics.setColor(c[1], c[2], c[3], 1)
end

-- Tiempo dentro de la pose que cae en el fotograma i.
local function time_of(pose, i)
    local s = 0
    for k = 1, i - 1 do s = s + Figures.poses[pose].frames[k].dur end
    return s + 0.001
end

local function label(text, x, y, c)
    love.graphics.setFont(Fonts.get("small"))
    color(c or "tinta")
    love.graphics.print(text, x, y)
end

local function drum(dx, dy, s)
    Sprites.draw("drum", dx, dy, s)
    local c = (Sprites.DRUM.size - 1) / 2
    local load = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" }
    for i = 1, 6 do
        local ox, oy = Sprites.chamber_offset(i)
        Sprites.draw("chamber_" .. load[i], dx + (c + ox - 9) * s, dy + (c + oy - 9) * s, s)
    end
    Sprites.draw("pointer", dx + (c - 5) * s, dy - 8 * s, s)
end

-- Cara recortada (x 6-33, y 9-30 de la silueta) a escala s.
local function face(pose, frame, x, y, s)
    love.graphics.setScissor(x, y, 28 * s, 22 * s)
    color("papel_claro")
    love.graphics.rectangle("fill", x, y, 28 * s, 22 * s)
    Figure.draw("chico", pose, time_of(pose, frame), x - 5 * s, y - 8 * s, s)
    love.graphics.setScissor()
end

-- Ciclo de la maqueta: quieto, disparar, quieto, daño.
local function cycle(time)
    local c = time % 4
    if c < 1.2 then return "idle", c end
    if c < 2 then return "fire", c - 1.2 end
    if c < 3.2 then return "idle", c - 2 end
    return "hit", c - 3.2
end

function M.update(dt) t = t + dt end

function M.draw()
    color("madera_osc")
    love.graphics.rectangle("fill", 0, 0, 640, 360)
    color("papel")
    love.graphics.rectangle("fill", 8, 8, 328, 344)
    love.graphics.setFont(Fonts.get("name"))
    color("sello")
    love.graphics.print("EL CHICO", 16, 12)

    label("x1: quieto / disparar 1-3 / daño 1-3", 16, 30)
    local x1 = { { "idle", 1 }, { "fire", 1 }, { "fire", 2 }, { "fire", 3 },
        { "hit", 1 }, { "hit", 2 }, { "hit", 3 } }
    for i, p in ipairs(x1) do
        Figure.draw("chico", p[1], time_of(p[1], p[2]), 12 + (i - 1) * 45, 42, 1)
    end

    label("x2: quieto / disparar / daño", 16, 104)
    Figure.draw("chico", "idle", time_of("idle", 1), 12, 116, 2)
    Figure.draw("chico", "fire", time_of("fire", 1), 108, 116, 2)
    Figure.draw("chico", "hit", time_of("hit", 1), 204, 116, 2)

    label("Caras x3: ceño / disparar / daño", 16, 234)
    face("idle", 1, 12, 248, 3)
    face("fire", 1, 108, 248, 3)
    face("hit", 2, 204, 248, 3)

    -- derecha: maqueta del duelo, pistolero x3 junto al tambor x2 sobre madera
    label("Duelo: pistolero x3 junto al tambor x2", 348, 12, "papel")
    local h = Figures.H * Figures.DUEL_SCALE
    label("alto " .. h .. " frente a " .. Sprites.DRUM.size * 2, 348, 26, "papel")
    drum(470, 110, 2)
    local pose, pt = cycle(t)
    Figure.draw("chico", pose, pt, 344, 110 + Sprites.DRUM.size * 2 - h, Figures.DUEL_SCALE)
    color("blanco")
end

return M
