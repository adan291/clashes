-- Sprites propios como rejillas de texto: cada carácter es un color de la paleta y "." es
-- transparente. "c" es el color de la bala del sprite. Las rejillas y parse() son puros (se
-- prueban sin ventana); load() las convierte a Image una sola vez.
local Palette = require("src.data.palette")
local BulletData = require("src.data.bullets")

local M = {}

-- Carácter -> nombre de color de la paleta.
M.MAP = {
    k = "tinta", s = "sombra", p = "papel", w = "papel_claro",
    h = "laton", H = "laton_claro", n = "laton_osc",
    a = "acero", A = "acero_claro", e = "acero_osc",
    r = "sello", R = "sello_claro", y = "fogonazo", W = "blanco", g = "cura",
}

-- Orden fijo de las balas para recorrerlas (hoja de prueba, pruebas).
M.BULLETS = { "plomo", "fogueo", "rebote", "doble", "fuego", "dinamita", "punta_hueca", "plata",
    "esquiva", "whisky", "lazo" }

-- Icono de efecto de cada bala.
M.ICON_OF = {
    plomo = "damage", fogueo = "shield", rebote = "bonus", doble = "hits",
    fuego = "burn", dinamita = "fuse", punta_hueca = "no_shield", plata = "per_empty",
    esquiva = "dodge", whisky = "heal", lazo = "lasso",
}

-- Icono de cada condición del duelo (Spec 004 R3.3).
M.CONDITION_ICON = { emboscada = "ambush", mediodia = "noon", tormenta = "storm" }

-- Cartuchos (9x20): punta distinta por bala (7 filas) sobre la misma vaina de latón.
local TIPS = {
    plomo = {
        "...kkk...",
        "..kwcck..",
        ".kwcccck.",
        ".kwcccck.",
        ".kwcccck.",
        ".kccccck.",
        ".kkkkkkk.",
    },
    fogueo = { -- cartucho de fogueo: vaina cerrada en estrella con taco azul
        ".........",
        ".........",
        "....k....",
        "...kck...",
        "..kcwck..",
        ".kHcccnk.",
        ".kkkkkkk.",
    },
    rebote = { -- punta plana con anillo
        ".........",
        "..kkkkk..",
        ".kwcccck.",
        ".kkkkkkk.",
        ".kwcccck.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    doble = { -- dos puntas
        ".........",
        ".kk...kk.",
        "kwck.kwck",
        "kwck.kwck",
        "kcck.kcck",
        "kcckkkcck",
        ".kkkkkkk.",
    },
    fuego = { -- punta en llama
        "....k....",
        "...kck...",
        "..kcwk...",
        "..kcwck..",
        ".kccwcck.",
        ".kcwwcck.",
        ".kkkkkkk.",
    },
    dinamita = { -- cartucho con mecha y chispa
        ".....y.y.",
        "......y..",
        ".....k...",
        "....k....",
        ".kkkkkkk.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    punta_hueca = { -- punta con hueco
        ".........",
        ".kk...kk.",
        ".kwk.kck.",
        ".kwckcck.",
        ".kwcccck.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    plata = { -- punta afilada
        "....k....",
        "....k....",
        "...kwk...",
        "..kwcck..",
        "..kwcck..",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    esquiva = { -- punta corta y roma con banda blanca
        ".........",
        ".........",
        "...kkk...",
        "..kwcck..",
        ".kWWWWWk.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    whisky = { -- cuello de botella con tapón
        "...knk...",
        "...kck...",
        "...kck...",
        "..kwcck..",
        ".kwcccck.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    lazo = { -- punta con lazada de cuerda
        "..kkkkk..",
        ".kc...ck.",
        ".kc...ck.",
        "..kcwck..",
        ".kwcccck.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
}
local CASING = {
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    ".kHhhhnk.",
    "kkkkkkkkk",
    "kHHhhhhnk",
    "kkkkkkkkk",
}

local ICONS = {
    damage = {
        "....k....",
        ".k..k..k.",
        "..k.k.k..",
        "...kkk...",
        "kkkkrkkkk",
        "...kkk...",
        "..k.k.k..",
        ".k..k..k.",
        "....k....",
    },
    shield = {
        "kkkkkkkkk",
        "kAAAAAaek",
        "kAaaaaaek",
        "kAaaaaaek",
        ".kaaaaek.",
        ".kaaaaek.",
        "..kaaek..",
        "...kek...",
        "....k....",
    },
    bonus = {
        "....k....",
        "...kRk...",
        "..kRRRk..",
        ".kRRRRRk.",
        "kkkRRRkkk",
        "..kRRRk..",
        "..kRRRk..",
        "..kRRRk..",
        "..kkkkk..",
    },
    hits = {
        ".kk...kk.",
        "kHHk.kHHk",
        "kHhk.kHhk",
        "kHhk.kHhk",
        "khhk.khhk",
        "khhk.khhk",
        "khnk.khnk",
        "kkkk.kkkk",
        ".........",
    },
    burn = {
        "....k....",
        "...kyk...",
        "..kyyyk..",
        ".kyyRyyk.",
        ".kyRRRyk.",
        "kyRRrRRyk",
        "kyRrrrRyk",
        ".kRrrrRk.",
        "..kkkkk..",
    },
    fuse = {
        "......y.y",
        ".....k.y.",
        "....k....",
        "..kkkkk..",
        ".keeeeek.",
        "keAeeeeek",
        "keeeeeeek",
        ".keeeeek.",
        "..kkkkk..",
    },
    no_shield = {
        "kkkk.kkkk",
        "kAAk.kaek",
        "kAak.kaek",
        "kAaak.aek",
        ".kaak.ek.",
        ".kaa.kek.",
        "..ka.kk..",
        "...k.k...",
        ".........",
    },
    per_empty = {
        "..kkkkk..",
        ".ks...sk.",
        "ks..W..sk",
        "k...W...k",
        "k.WWWWW.k",
        "k...W...k",
        "ks..W..sk",
        ".ks...sk.",
        "..kkkkk..",
    },
    dodge = { -- líneas de movimiento y flecha: se aparta
        "....kk...",
        "....kWk..",
        "kkk.kWWk.",
        "....kWWWk",
        "kkkkkWWWk",
        "....kWWWk",
        "kkk.kWWk.",
        "....kWk..",
        "....kk...",
    },
    heal = { -- cruz verde
        "..kkkkk..",
        "..kgggk..",
        "kkkgggkkk",
        "kgggggggk",
        "kgggggggk",
        "kkkgggkkk",
        "..kgggk..",
        "..kkkkk..",
        ".........",
    },
    lasso = { -- lazada de cuerda
        "..kkkkk..",
        ".kHHHHHk.",
        "kHk...kHk",
        "kHk...kHk",
        ".kHk.kHk.",
        "..kHkHk..",
        "...kHk...",
        "....kHk..",
        ".....kk..",
    },
    ambush = { -- Emboscada: ojo entre matorrales
        ".........",
        "..kkkkk..",
        ".kwwwwwk.",
        "kwwkkkwwk",
        "kwwkrkwwk",
        ".kwwwwwk.",
        "..kkkkk..",
        "k.k.k.k.k",
        "kkkkkkkkk",
    },
    noon = { -- Mediodía: sol en lo alto
        "....y....",
        ".y..y..y.",
        "...kkk...",
        "..kyyyk..",
        "yykyWykyy",
        "..kyyyk..",
        "...kkk...",
        ".y..y..y.",
        "....y....",
    },
    storm = { -- Tormenta de arena: rachas de viento
        ".........",
        "nnnnn....",
        "....hn...",
        ".hhhhhhn.",
        "........n",
        "..nnnnnn.",
        ".h.......",
        "..hhhhn..",
        ".........",
    },
    reload = { -- flecha en círculo: el rival recarga
        "...kkkk..",
        "..kHHHHkk",
        ".kHk..kHk",
        "kHk...kkk",
        "kHk......",
        "kHk...k..",
        ".kHk.kHk.",
        "..kHHHk..",
        "...kkk...",
    },
}

local POINTER = { -- puntero fijo del tambor, apunta hacia abajo
    "kkkkkkkkkkk",
    "kHHHHHHHHnk",
    ".kHhhhhhnk.",
    "..kHhhhnk..",
    "...kHhnk...",
    "....kHk....",
    ".....k.....",
}

local CURSOR = { -- puntero del ratón
    "k.......",
    "kk......",
    "kWk.....",
    "kWWk....",
    "kWWWk...",
    "kWWWWk..",
    "kWWWWWk.",
    "kWWWkkkk",
    "kWkWk...",
    "kk.kWk..",
    "....kk..",
}

local FLASH = { -- fogonazo
    ".....W.....",
    ".....y.....",
    "..y..W..y..",
    "...yWWWy...",
    "....WWW....",
    "WyWWWWWWWyW",
    "....WWW....",
    "...yWWWy...",
    "..y..W..y..",
    ".....y.....",
    ".....W.....",
}

local SPARK = {
    "..W..",
    ".WyW.",
    "WyWyW",
    ".WyW.",
    "..W..",
}

-- Números 3x5 en blanco (se tiñen con setColor al dibujar).
local DIGITS = {
    ["0"] = { "WWW", "W.W", "W.W", "W.W", "WWW" },
    ["1"] = { ".W.", "WW.", ".W.", ".W.", "WWW" },
    ["2"] = { "WWW", "..W", "WWW", "W..", "WWW" },
    ["3"] = { "WWW", "..W", ".WW", "..W", "WWW" },
    ["4"] = { "W.W", "W.W", "WWW", "..W", "..W" },
    ["5"] = { "WWW", "W..", "WWW", "..W", "WWW" },
    ["6"] = { "WWW", "W..", "WWW", "W.W", "WWW" },
    ["7"] = { "WWW", "..W", ".W.", ".W.", ".W." },
    ["8"] = { "WWW", "W.W", "WWW", "W.W", "WWW" },
    ["9"] = { "WWW", "W.W", "WWW", "..W", "WWW" },
    ["+"] = { "...", ".W.", "WWW", ".W.", "..." },
    ["-"] = { "...", "...", "WWW", "...", "..." },
    ["x"] = { "...", "W.W", ".W.", "W.W", "..." },
}

-- Rejilla a partir de una función (x, y) -> carácter, para formas redondas.
local function generate(w, h, fn)
    local rows = {}
    for y = 0, h - 1 do
        local line = {}
        for x = 0, w - 1 do line[#line + 1] = fn(x, y) end
        rows[#rows + 1] = table.concat(line)
    end
    return rows
end

-- Tambor visto de frente: 6 recámaras, la 1 arriba y en sentido horario.
M.DRUM = { size = 81, radius = 38, chamber_r = 24, hole_r = 9 }

function M.chamber_offset(i)
    local ang = -math.pi / 2 + (i - 1) * math.pi / 3
    return math.floor(M.DRUM.chamber_r * math.cos(ang) + 0.5), math.floor(M.DRUM.chamber_r * math.sin(ang) + 0.5)
end

local function drum_grid()
    local D = M.DRUM
    local c = (D.size - 1) / 2
    local holes, flutes = {}, {}
    for i = 1, 6 do
        local dx, dy = M.chamber_offset(i)
        holes[i] = { c + dx, c + dy }
        local ang = -math.pi / 2 + (i - 0.5) * math.pi / 3
        flutes[i] = { c + (D.radius + 2) * math.cos(ang), c + (D.radius + 2) * math.sin(ang) }
    end
    return generate(D.size, D.size, function(x, y)
        local dx, dy = x - c, y - c
        local d = math.sqrt(dx * dx + dy * dy)
        if d > D.radius + 0.5 then return "." end
        for _, f in ipairs(flutes) do
            local fd = math.sqrt((x - f[1]) ^ 2 + (y - f[2]) ^ 2)
            if fd <= 5 then return "." end
            if fd <= 6.2 then return "k" end
        end
        if d > D.radius - 1 then return "k" end
        for _, hc in ipairs(holes) do
            local hd = math.sqrt((x - hc[1]) ^ 2 + (y - hc[2]) ^ 2)
            if hd <= D.hole_r - 1 then return (x - hc[1] + y - hc[2] > 3) and "e" or "s" end
            if hd <= D.hole_r + 0.5 then return "k" end
        end
        if d <= 3 then return "e" end
        if d <= 4.5 then return "k" end
        if d > D.radius - 5 then
            if dx + dy < -10 then return "A" end
            if dx + dy > 10 then return "e" end
        end
        return "a"
    end)
end

-- Recámara vista desde atrás (19x19): vacía o con el culote del cartucho ("c" = color de la bala).
local function chamber_grid(loaded)
    return generate(19, 19, function(x, y)
        local dx, dy = x - 9, y - 9
        local d = math.sqrt(dx * dx + dy * dy)
        if d > 9.5 then return "." end
        if d > 8.5 then return "k" end
        if not loaded then return (dx + dy > 2) and "e" or "s" end
        if d > 6.5 then return (dx + dy < -4) and "H" or "h" end
        if d > 5.5 then return "k" end
        if d > 2.5 then return (dx + dy < -3) and "w" or "c" end
        if d > 1.5 then return "n" end
        return "H"
    end)
end

-- Recámara gastada (19x19): casquillo de latón oscuro con el pistón hundido, sin color de bala.
-- Se distingue de la vacía (hueco limpio de acero) y de la cargada (culote con el color de la bala).
local function spent_grid()
    return generate(19, 19, function(x, y)
        local dx, dy = x - 9, y - 9
        local d = math.sqrt(dx * dx + dy * dy)
        if d > 9.5 then return "." end
        if d > 8.5 then return "k" end
        if d > 6.5 then return (dx + dy < -4) and "n" or "s" end
        if d > 5.5 then return "k" end
        if d > 2.5 then return (dx + dy < -3) and "n" or "s" end
        if d > 1.5 then return "k" end
        return "s"
    end)
end

-- Todas las rejillas: nombre -> { rows = {...}, bullet = id o nil }.
function M.grids()
    local g = {}
    for _, id in ipairs(M.BULLETS) do
        local rows = {}
        for _, r in ipairs(TIPS[id]) do rows[#rows + 1] = r end
        for _, r in ipairs(CASING) do rows[#rows + 1] = r end
        g["cart_" .. id] = { rows = rows, bullet = id }
        g["chamber_" .. id] = { rows = chamber_grid(true), bullet = id }
    end
    g.chamber_empty = { rows = chamber_grid(false) }
    g.chamber_spent = { rows = spent_grid() }
    g.drum = { rows = drum_grid() }
    for name, rows in pairs(ICONS) do g["icon_" .. name] = { rows = rows } end
    g.pointer = { rows = POINTER }
    g.cursor = { rows = CURSOR }
    g.flash = { rows = FLASH }
    g.spark = { rows = SPARK }
    for ch, rows in pairs(DIGITS) do g["digit_" .. ch] = { rows = rows } end
    return g
end

-- Rejilla -> { w, h, pixels = { {x, y, color}, ... } }. Error si las filas no miden lo mismo o
-- hay un carácter sin color.
function M.parse(rows, bullet)
    local w, h = #rows[1], #rows
    local pixels = {}
    for y, row in ipairs(rows) do
        if #row ~= w then error("fila " .. y .. " mide " .. #row .. ", se esperaba " .. w) end
        for x = 1, w do
            local ch = row:sub(x, x)
            if ch ~= "." then
                local color
                if ch == "c" then
                    color = bullet and Palette.bala[bullet]
                else
                    color = M.MAP[ch] and Palette[M.MAP[ch]]
                end
                if not color then error("carácter sin color '" .. ch .. "' en fila " .. y) end
                pixels[#pixels + 1] = { x - 1, y - 1, color }
            end
        end
    end
    return { w = w, h = h, pixels = pixels }
end

local images

-- Crea todas las imágenes (una vez). Llamar después de Canvas.init() para el filtro sin suavizado.
function M.load()
    if images then return images end
    images = {}
    for name, g in pairs(M.grids()) do
        local p = M.parse(g.rows, g.bullet)
        local data = love.image.newImageData(p.w, p.h)
        for _, px in ipairs(p.pixels) do
            local c = px[3]
            data:setPixel(px[1], px[2], c[1], c[2], c[3], 1)
        end
        local img = love.graphics.newImage(data)
        img:setFilter("nearest", "nearest")
        images[name] = img
    end
    return images
end

function M.get(name)
    local img = M.load()[name]
    if not img then error("sprite desconocido: " .. tostring(name)) end
    return img
end

-- Dibuja un sprite en píxeles enteros. scale entero (1 por defecto). tint es un color de la
-- paleta (sin tint, colores propios del sprite). Deja el color en blanco.
function M.draw(name, x, y, scale, tint)
    scale = scale or 1
    local c = tint or Palette.blanco
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.draw(M.get(name), math.floor(x), math.floor(y), 0, scale, scale)
    local w = Palette.blanco
    love.graphics.setColor(w[1], w[2], w[3], 1)
end

-- Número con los dígitos 3x5 ("+3", "-12", "x2"). color de la paleta; 1 píxel entre dígitos.
function M.draw_number(text, x, y, scale, color)
    scale = scale or 1
    for i = 1, #text do
        M.draw("digit_" .. text:sub(i, i), x + (i - 1) * 4 * scale, y, scale, color)
    end
end

-- Comprueba que cada bala de los datos tiene cartucho e icono (para las pruebas).
function M.missing_bullets()
    local missing = {}
    for id in pairs(BulletData) do
        if not TIPS[id] or not M.ICON_OF[id] then missing[#missing + 1] = id end
    end
    return missing
end

return M
