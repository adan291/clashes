-- Lienzo, paleta, sprites y fuentes (Spec 002, tarea 4). Sin ventana: solo la parte pura.
local t = require("tests.t")
local Canvas = require("src.ui.canvas")
local Palette = require("src.data.palette")
local Sprites = require("src.ui.sprites")
local Fonts = require("src.ui.fonts")
local BulletData = require("src.data.bullets")

local S = {}

function S.test_canvas_layout_integer_scale_centered()
    local sc, ox, oy = Canvas.layout(1280, 720, true)
    t.eq(sc, 2); t.eq(ox, 0); t.eq(oy, 0)
    sc, ox, oy = Canvas.layout(1920, 1080, true)
    t.eq(sc, 3); t.eq(ox, 0); t.eq(oy, 0)
    sc, ox, oy = Canvas.layout(1366, 768, true)
    t.eq(sc, 2); t.eq(ox, 43); t.eq(oy, 24)
    sc, ox, oy = Canvas.layout(2560, 1080, true) -- ultrapanorámica: limita la altura
    t.eq(sc, 3); t.eq(ox, 320); t.eq(oy, 0)
    sc = Canvas.layout(500, 300, true) -- ventana menor que el lienzo: escala mínima 1
    t.eq(sc, 1)
end

function S.test_canvas_mouse_to_canvas()
    local x, y, inside = Canvas.to_canvas(0, 0, 1280, 720, true)
    t.eq(x, 0); t.eq(y, 0); t.truthy(inside)
    x, y, inside = Canvas.to_canvas(1279, 719, 1280, 720, true)
    t.eq(x, 639); t.eq(y, 359); t.truthy(inside)
    x, y = Canvas.to_canvas(641, 361, 1280, 720, true)
    t.eq(x, 320); t.eq(y, 180)
    -- con bandas: 1366x768 deja 43 px a cada lado y 24 arriba
    x, y, inside = Canvas.to_canvas(43, 24, 1366, 768, true)
    t.eq(x, 0); t.eq(y, 0); t.truthy(inside)
    x, y, inside = Canvas.to_canvas(42, 100, 1366, 768, true)
    t.eq(x, -1); t.eq(inside, false)
    x, y, inside = Canvas.to_canvas(1323, 100, 1366, 768, true)
    t.eq(x, 640); t.eq(inside, false)
end

-- Propiedad: todo píxel de ventana dentro del lienzo vuelve al píxel de lienzo que lo contiene.
function S.test_canvas_round_trip_property()
    local rng = love.math.newRandomGenerator(7)
    for _ = 1, 500 do
        local w, h = rng:random(640, 3840), rng:random(360, 2160)
        local sc, ox, oy = Canvas.layout(w, h, true)
        local cx, cy = rng:random(0, 639), rng:random(0, 359)
        local px, py = ox + cx * sc + rng:random(0, sc - 1), oy + cy * sc + rng:random(0, sc - 1)
        local rx, ry, inside = Canvas.to_canvas(px, py, w, h, true)
        t.eq(rx, cx, "x en " .. w .. "x" .. h); t.eq(ry, cy, "y en " .. w .. "x" .. h); t.truthy(inside)
    end
end

local function valid_color(c)
    return type(c) == "table" and #c == 3 and c[1] >= 0 and c[1] <= 1 and c[2] >= 0 and c[2] <= 1
        and c[3] >= 0 and c[3] <= 1
end

function S.test_palette_names_and_one_color_per_bullet()
    for _, n in ipairs({ "papel", "tinta", "sello", "sombra" }) do t.truthy(valid_color(Palette[n]), n) end
    for id in pairs(BulletData) do t.truthy(valid_color(Palette.bala[id]), "bala " .. id) end
    for ch, name in pairs(Sprites.MAP) do t.truthy(valid_color(Palette[name]), "carácter " .. ch) end
end

function S.test_every_grid_parses()
    local count = 0
    for name, g in pairs(Sprites.grids()) do
        local ok, p = pcall(Sprites.parse, g.rows, g.bullet)
        t.truthy(ok, name .. ": " .. tostring(p))
        t.truthy(#p.pixels > 0, name .. " vacío")
        count = count + 1
    end
    t.truthy(count >= 8 * 2 + 1 + 1 + 8 + 4 + 10, "faltan sprites: " .. count)
end

function S.test_every_bullet_has_distinct_cartridge_and_icon()
    t.eq(#Sprites.missing_bullets(), 0, "balas sin sprite")
    local g = Sprites.grids()
    local seen_shape, seen_icon = {}, {}
    for _, id in ipairs(Sprites.BULLETS) do
        t.truthy(BulletData[id], "bala de la hoja que no existe: " .. id)
        local cart = g["cart_" .. id]
        t.eq(#cart.rows, 20); t.eq(#cart.rows[1], 9)
        local shape = table.concat(cart.rows, "/", 1, 7)
        t.truthy(not seen_shape[shape], "forma repetida: " .. id)
        seen_shape[shape] = true
        local icon = Sprites.ICON_OF[id]
        t.truthy(g["icon_" .. icon], "icono " .. icon)
        t.truthy(not seen_icon[icon], "icono repetido: " .. icon)
        seen_icon[icon] = true
        t.truthy(g["chamber_" .. id], "recámara " .. id)
    end
end

function S.test_drum_chambers_fit_inside()
    local D = Sprites.DRUM
    local c = (D.size - 1) / 2
    for i = 1, 6 do
        local dx, dy = Sprites.chamber_offset(i)
        local d = math.sqrt(dx * dx + dy * dy)
        t.truthy(d + D.hole_r < D.radius, "recámara " .. i .. " fuera del tambor")
        t.truthy(c + dx - 9 >= 0 and c + dx + 9 < D.size, "recámara " .. i)
    end
    local x1, y1 = Sprites.chamber_offset(1)
    t.eq(x1, 0); t.truthy(y1 < 0, "la 1 arriba")
    local x2 = Sprites.chamber_offset(2)
    t.truthy(x2 > 0, "la 2 a la derecha (sentido horario)")
end

function S.test_parse_rejects_bad_grids()
    t.truthy(not pcall(Sprites.parse, { "kk", "k" }), "filas desiguales")
    t.truthy(not pcall(Sprites.parse, { "kZ" }), "carácter sin color")
    t.truthy(not pcall(Sprites.parse, { "c" }), "color de bala sin bala")
end

function S.test_fonts_integer_multiples_and_files()
    for use in pairs(Fonts.USES) do
        local u = Fonts.USES[use]
        t.eq(Fonts.size(use) % Fonts.FILES[u.font].native, 0, use)
    end
    for _, use in ipairs({ "body", "small", "title", "name", "banner" }) do t.truthy(Fonts.USES[use], use) end
    for _, f in pairs(Fonts.FILES) do t.truthy(love.filesystem.getInfo(f.path), "falta " .. f.path) end
    t.truthy(love.filesystem.getInfo("assets/LICENSES.md"), "falta assets/LICENSES.md")
end

return S
