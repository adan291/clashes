-- Piezas de dibujo compartidas por selección, recompensa y final, en el lienzo de 640x360.
-- Colores solo de src/data/palette.lua (por nombre), fuentes de src/ui/fonts.lua.
-- inside y to_canvas no usan love.graphics: las pantallas se prueban sin ventana.
local Canvas = require("src.ui.canvas")
local Palette = require("src.data.palette")
local Sprites = require("src.ui.sprites")

local M = {}

M.LINE = 12 -- separación entre líneas de Monogram

function M.inside(b, x, y)
    return x ~= nil and x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h
end

-- Ventana -> lienzo. Sin gráficos (pruebas) se supone la ventana de 1280x720.
function M.to_canvas(x, y)
    local w, h = 1280, 720
    if love.graphics then w, h = love.graphics.getDimensions() end
    return Canvas.to_canvas(x, y, w, h)
end

function M.color(name, a)
    local c = Palette[name]
    if not c then error("color desconocido: " .. tostring(name)) end
    love.graphics.setColor(c[1], c[2], c[3], a or 1)
end

-- Fondo de madera y cartel de papel, como la carga y el duelo.
function M.poster()
    M.color("madera_osc")
    love.graphics.rectangle("fill", 0, 0, Canvas.W, Canvas.H)
    M.color("sombra")
    love.graphics.rectangle("fill", 12, 12, 620, 340)
    M.color("papel")
    love.graphics.rectangle("fill", 8, 8, 620, 340)
    love.graphics.setLineStyle("rough")
    M.color("papel_osc")
    love.graphics.rectangle("line", 12.5, 12.5, 611, 331)
end

-- Tarjeta de papel claro con borde. edge = nombre de color del borde; width 1 o 2.
function M.card(r, edge, width)
    M.color("papel_osc")
    love.graphics.rectangle("fill", r.x + 2, r.y + 2, r.w, r.h)
    M.color("papel_claro")
    love.graphics.rectangle("fill", r.x, r.y, r.w, r.h)
    love.graphics.setLineStyle("rough")
    M.color(edge or "tinta")
    love.graphics.setLineWidth(width or 1)
    local o = (width or 1) / 2
    love.graphics.rectangle("line", r.x + o, r.y + o, r.w - 2 * o, r.h - 2 * o)
    love.graphics.setLineWidth(1)
end

-- Color de la rareza (nombre en src/data/palette.lua: rareza_<id>) y grosor de su marco (R4.7).
M.RARITY_WIDTH = { comun = 1, poco_comun = 2, rara = 2, legendaria = 3 }
function M.rarity_color(rarity)
    return "rareza_" .. rarity
end

-- Tarjeta de una bala con el marco de su rareza. Con lit (elegida o con el ratón encima) el borde es
-- el de sello y la rareza queda en una línea fina por dentro. Una tarjeta apagada (descarte, bala ya
-- usada) conserva el marco de su rareza: se apaga el texto y el botón, no la rareza (R4.7).
function M.rarity_card(r, rarity, lit)
    if not lit then return M.card(r, M.rarity_color(rarity), M.RARITY_WIDTH[rarity] or 2) end
    M.card(r, "sello", 2)
    M.color(M.rarity_color(rarity))
    love.graphics.setLineStyle("rough")
    love.graphics.rectangle("line", r.x + 2.5, r.y + 2.5, r.w - 5, r.h - 5)
end

-- Botón como el del duelo: rojo de sello, texto de papel. enabled = false lo apaga.
function M.button(b, font, hover, enabled)
    if enabled == nil then enabled = true end
    M.color("sombra")
    love.graphics.rectangle("fill", b.x + 2, b.y + 2, b.w, b.h)
    M.color(enabled and (hover and "sello_claro" or "sello") or "papel_osc")
    love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
    love.graphics.setFont(font)
    M.color(enabled and "papel_claro" or "papel_quemado")
    love.graphics.printf(b.label, b.x, b.y + math.floor((b.h - font:getHeight()) / 2), b.w, "center")
end

-- Barra de salud como la del duelo: rojo de sello sobre tinta y "Salud hp / max" encima.
-- hp puede ser decimal mientras se anima (el texto lo redondea). from (opcional): salud antes
-- de curar; el tramo de from a hp se pinta con el color de cura.
function M.health_bar(r, hp, max, font, from)
    M.color("sombra")
    love.graphics.rectangle("fill", r.x + 2, r.y + 2, r.w, r.h)
    M.color("tinta")
    love.graphics.rectangle("fill", r.x, r.y, r.w, r.h)
    local inner = r.w - 2
    local function px(v) return math.floor(inner * math.max(0, math.min(1, v / max))) end
    local base = from and math.min(from, hp) or hp
    if base > 0.05 then
        M.color("sello")
        love.graphics.rectangle("fill", r.x + 1, r.y + 1, math.max(1, px(base)), r.h - 2)
    end
    if from and px(hp) > px(base) then
        M.color("cura")
        love.graphics.rectangle("fill", r.x + 1 + px(base), r.y + 1, px(hp) - px(base), r.h - 2)
    end
    love.graphics.setFont(font)
    local text = "Salud " .. math.floor(hp + 0.5) .. " / " .. max
    local ty = r.y + math.floor((r.h - font:getHeight()) / 2)
    M.color("sombra")
    love.graphics.printf(text, r.x + 1, ty + 1, r.w, "center")
    M.color("papel_claro")
    love.graphics.printf(text, r.x, ty, r.w, "center")
end

-- Recámara (19x19 de arte) con la bala o vacía, a escala s.
function M.chamber(x, y, s, bullet)
    Sprites.draw(bullet and ("chamber_" .. bullet) or "chamber_empty", x, y, s)
end

-- Texto con salto de línea a M.LINE. Devuelve el número de líneas.
function M.wrap(text, x, y, w, align)
    local font = love.graphics.getFont()
    local _, lines = font:getWrap(text, w)
    for i, line in ipairs(lines) do
        love.graphics.printf(line, x, y + (i - 1) * M.LINE, w, align or "left")
    end
    return #lines
end

-- Sello con Silkscreen: texto en un recuadro de papel con borde de color ink, centrado en
-- [x, x + w]. Devuelve la y de debajo del sello.
function M.stamp(text, x, w, y, font, ink)
    love.graphics.setFont(font)
    local tw, th = font:getWidth(text) + 16, font:getHeight() + 6
    local bx = math.floor(x + (w - tw) / 2)
    M.color("papel_claro")
    love.graphics.rectangle("fill", bx, y, tw, th)
    M.color(ink)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", bx + 1, y + 1, tw - 2, th - 2)
    love.graphics.setLineWidth(1)
    love.graphics.printf(text, bx, y + 4, tw, "center")
    return y + th
end

return M
