-- Hoja de prueba del estilo (modo --sprites): cartuchos, tambor, iconos, destellos, números y
-- textos de ambas fuentes. Se dibuja dentro del lienzo de 640x360.
local Palette = require("src.data.palette")
local BulletData = require("src.data.bullets")
local Sprites = require("src.ui.sprites")
local Fonts = require("src.ui.fonts")

local M = {}

local function color(name)
    local c = Palette[name]
    love.graphics.setColor(c[1], c[2], c[3], 1)
end

-- Imprime en consola los caracteres que faltan en cada uso de fuente.
function M.report()
    for _, use in ipairs({ "small", "body", "name", "title", "banner" }) do
        local miss = Fonts.missing(use)
        print("Fuente " .. use .. " (" .. Fonts.size(use) .. " px): "
            .. (#miss == 0 and "todos los caracteres" or ("faltan " .. table.concat(miss, " "))))
    end
end

function M.draw()
    local F = Fonts.load()
    -- fondo de madera y cartel
    color("madera_osc")
    love.graphics.rectangle("fill", 0, 0, 640, 360)
    color("sombra")
    love.graphics.rectangle("fill", 12, 12, 620, 340)
    color("papel")
    love.graphics.rectangle("fill", 8, 8, 620, 340)
    color("papel_osc")
    love.graphics.rectangle("line", 12.5, 12.5, 611, 331)

    -- titulares (Silkscreen)
    love.graphics.setFont(F.banner)
    color("sello")
    love.graphics.print("SE BUSCA", 20, 16)
    love.graphics.setFont(F.title)
    color("tinta")
    love.graphics.print("¡Has ganado!", 240, 20)
    love.graphics.setFont(F.name)
    love.graphics.print("El Tahúr  El Chico  ¿Señor?", 20, 54)

    -- cartuchos x2 con nombre e icono
    for i, id in ipairs(Sprites.BULLETS) do
        local x = 20 + (i - 1) * 46
        Sprites.draw("cart_" .. id, x + 8, 78, 2)
        Sprites.draw("icon_" .. Sprites.ICON_OF[id], x + 12, 122, 1)
        Sprites.draw("chamber_" .. id, x + 3, 136, 1)
        love.graphics.setFont(F.small)
        color("tinta")
        love.graphics.printf(BulletData[id].name, x - 8, 156, 54, "center")
        color("blanco")
    end
    -- también a x1
    for i, id in ipairs(Sprites.BULLETS) do
        Sprites.draw("cart_" .. id, 400 + (i - 1) * 12, 150, 1)
    end

    -- tambor x2 con puntero, cargado con las balas de la hoja y una vacía
    local dx, dy = 452, 168
    local s = 2
    Sprites.draw("drum", dx, dy, s)
    local c = (Sprites.DRUM.size - 1) / 2
    for i = 1, 6 do
        local ox, oy = Sprites.chamber_offset(i)
        local name = i == 4 and "chamber_empty" or ("chamber_" .. Sprites.BULLETS[i])
        Sprites.draw(name, dx + (c + ox - 9) * s, dy + (c + oy - 9) * s, s)
    end
    Sprites.draw("pointer", dx + (c - 5) * s, dy - 16, s)
    -- números de recámara junto al tambor
    for i = 2, 6 do -- la 1 la marca el puntero
        local ox, oy = Sprites.chamber_offset(i)
        Sprites.draw_number(tostring(i), dx + (c + ox * 1.75) * s - 3, dy + (c + oy * 1.75) * s - 5, 2,
            Palette.tinta)
    end

    -- destellos, números, puntero de ratón
    Sprites.draw("flash", 400, 100, 2)
    Sprites.draw("spark", 430, 108, 2)
    Sprites.draw_number("-12", 400, 130, 2, Palette.sello)
    Sprites.draw_number("+3", 440, 130, 2, Palette.acero_osc)
    Sprites.draw_number("x2", 400, 74, 3, Palette.sello)
    Sprites.draw("cursor", 440, 74, 2)

    -- texto de juego (Monogram)
    love.graphics.setFont(F.body)
    color("tinta")
    love.graphics.print("Plomo: 4 de daño. Fogueo: +6 de escudo. Doble: x2.", 20, 180)
    love.graphics.print("Pólvora, señor: á é í ó ú ñ Á É Í Ó Ú Ñ ¿Quién? ¡Bang!", 20, 196)
    love.graphics.print("Salud 12/16  Escudo 3  Quemadura 2  Mecha 1  x2", 20, 212)
    color("tinta_suave")
    love.graphics.setFont(F.small)
    love.graphics.print("small: la recámara 1 dispara dos veces (x2).", 20, 228)
    color("sello")
    love.graphics.setFont(F.name)
    love.graphics.print("TU TURNO", 20, 252)
    love.graphics.setFont(F.title)
    love.graphics.print("HAS PERDIDO", 20, 274)
    love.graphics.setFont(F.body)
    color("tinta")
    love.graphics.print("Nombres de las fuentes: Monogram y Silkscreen.", 20, 310)

    -- muestras de la paleta
    local names = { "papel", "papel_claro", "papel_osc", "papel_quemado", "tinta", "tinta_suave", "sello",
        "sello_claro", "sombra", "madera", "madera_osc", "laton", "laton_claro", "laton_osc", "acero",
        "acero_claro", "acero_osc", "fogonazo" }
    for i, n in ipairs(names) do
        color(n)
        love.graphics.rectangle("fill", 20 + (i - 1) * 12, 330, 10, 10)
    end
    for i, id in ipairs(Sprites.BULLETS) do
        local b = Palette.bala[id]
        love.graphics.setColor(b[1], b[2], b[3], 1)
        love.graphics.rectangle("fill", 240 + (i - 1) * 12, 330, 10, 10)
    end
    color("blanco")
end

return M
