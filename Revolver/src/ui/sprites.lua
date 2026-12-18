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
    "esquiva", "whisky", "lazo", "postas", "cierre", "metralla", "trebol" }

-- Icono de efecto de cada bala.
M.ICON_OF = {
    plomo = "damage", fogueo = "shield", rebote = "bonus", doble = "hits",
    fuego = "burn", dinamita = "fuse", punta_hueca = "no_shield", plata = "per_empty",
    esquiva = "dodge", whisky = "heal", lazo = "lasso",
    -- Balas de arma (Spec 012 R5): provisionales, la tarea 13 las revisa en pantalla.
    postas = "pellets", cierre = "free_reload", metralla = "shrapnel", trebol = "refund_spin",
}

-- Icono de cada condición del duelo (Spec 004 R3.3).
M.CONDITION_ICON = { emboscada = "ambush", mediodia = "noon", tormenta = "storm" }
-- Icono de cada suceso (Spec 012 R2.10): el de lo que pide pagar (Plomo, Fogueo, Fuego, dos balas).
M.INCIDENT_ICON = { bandidos = "damage", estampida = "shield", granero = "burn", cazarrecompensas = "hits" }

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
    postas = { -- perdigones asomando
        ".........",
        "..k.k.k..",
        ".kckckck.",
        "..k.k.k..",
        ".kkkkkkk.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    cierre = { -- punta corta con cerrojo
        "...kkk...",
        "..kwcck..",
        ".kkkkkkk.",
        ".kwcccck.",
        ".kwcccck.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    metralla = { -- punta mellada
        ".k.k.k.k.",
        ".kckckck.",
        ".kcwcwck.",
        ".kwcccck.",
        ".kwcccck.",
        ".kwcccck.",
        ".kkkkkkk.",
    },
    trebol = { -- punta en trébol
        "...kkk...",
        "..kcwck..",
        ".kkkckkk.",
        "kcwkckcwk",
        ".kkcccck.",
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
    pellets = { -- perdigones (Postas)
        ".........",
        "..kk.....",
        ".kAak....",
        ".kaek.kk.",
        "..kk.kAak",
        "..kk.kaek",
        ".kAak.kk.",
        ".kaek....",
        "..kk.....",
    },
    free_reload = { -- rayo: recarga sin perder el turno (Cierre)
        "....kkkk.",
        "...kyyk..",
        "..kyyk...",
        ".kyyykkk.",
        ".kkkyyyk.",
        "...kyyk..",
        "..kyyk...",
        ".kyk.....",
        ".kk......",
    },
    shrapnel = { -- estallido de esquirlas (Metralla)
        "k.......k",
        ".k.k.k.k.",
        "..kaAak..",
        ".kaRRRak.",
        "kkARyRAkk",
        ".kaRRRak.",
        "..kaAak..",
        ".k.k.k.k.",
        "k.......k",
    },
    refund_spin = { -- trébol de cuatro hojas (Trébol)
        ".kk...kk.",
        "kggk.kggk",
        "kgggkgggk",
        ".kgggggk.",
        "..kgggk..",
        ".kgggggk.",
        "kgggkgggk",
        "kggk.kggk",
        ".kk.k.kk.",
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

local POINTER_S = { -- puntero del tambor del duelo
    "kkkkkkk",
    "kHHHHnk",
    ".kHhnk.",
    "..kHk..",
    "...k...",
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

-- Tambor pequeño del duelo (Spec 006, D-062): 45x45 dibujado x3 (135 px), con el mismo tamaño de
-- píxel que el pistolero. Recámaras de 13x13 (chamber = tamaño del sprite de recámara).
-- k: proporción respecto al grande para los detalles (estrías, brillo, eje).
M.DRUM_S = { size = 63, radius = 31, chamber_r = 20, hole_r = 5, chamber = 19, k = 31 / 38 }
-- Recámara pequeña de las armas con muchas recámaras en el duelo (carabina en columna, trilladora).
M.DRUM_T = { chamber = 13 }
M.DRUM.chamber, M.DRUM.k = 19, 1

-- Desplazamiento de la recámara i en el tambor D (por defecto el grande).
function M.chamber_offset(i, D)
    D = D or M.DRUM
    local ang = -math.pi / 2 + (i - 1) * math.pi / 3
    return math.floor(D.chamber_r * math.cos(ang) + 0.5), math.floor(D.chamber_r * math.sin(ang) + 0.5)
end

local function drum_grid(D)
    local c = (D.size - 1) / 2
    local k = D.k
    local holes, flutes = {}, {}
    for i = 1, 6 do
        local dx, dy = M.chamber_offset(i, D)
        holes[i] = { c + dx, c + dy }
        local ang = -math.pi / 2 + (i - 0.5) * math.pi / 3
        flutes[i] = { c + (D.radius + 2 * k) * math.cos(ang), c + (D.radius + 2 * k) * math.sin(ang) }
    end
    return generate(D.size, D.size, function(x, y)
        local dx, dy = x - c, y - c
        local d = math.sqrt(dx * dx + dy * dy)
        if d > D.radius + 0.5 then return "." end
        for _, f in ipairs(flutes) do
            local fd = math.sqrt((x - f[1]) ^ 2 + (y - f[2]) ^ 2)
            if fd <= 5 * k then return "." end
            if fd <= 5 * k + 1.2 then return "k" end
        end
        if d > D.radius - 1 then return "k" end
        for _, hc in ipairs(holes) do
            local hd = math.sqrt((x - hc[1]) ^ 2 + (y - hc[2]) ^ 2)
            if hd <= D.hole_r - 1 then return (x - hc[1] + y - hc[2] > 3 * k) and "e" or "s" end
            if hd <= D.hole_r + 0.5 then return "k" end
        end
        if d <= 3 * k then return "e" end
        if d <= 3 * k + 1.5 then return "k" end
        if d > D.radius - 5 * k then
            if dx + dy < -10 * k then return "A" end
            if dx + dy > 10 * k then return "e" end
        end
        return "a"
    end)
end

-- Radios de los anillos de cada tamaño de recámara: borde, aro del culote, culote, pistón.
local CHAMBER_RINGS = {
    [19] = { edge = 8.5, rim = 6.5, ring = 5.5, cap = 2.5, pin = 1.5 },
    [13] = { edge = 5.5, rim = 4.3, ring = 3.5, cap = 1.6, pin = 0.8 },
}

-- Recámara vista desde atrás (n x n): vacía o con el culote del cartucho ("c" = color de la bala).
local function chamber_grid(loaded, n)
    n = n or 19
    local R, m = CHAMBER_RINGS[n], (n - 1) / 2
    return generate(n, n, function(x, y)
        local dx, dy = x - m, y - m
        local d = math.sqrt(dx * dx + dy * dy)
        if d > R.edge + 1 then return "." end
        if d > R.edge then return "k" end
        if not loaded then return (dx + dy > 2) and "e" or "s" end
        if d > R.rim then return (dx + dy < -4 * m / 9) and "H" or "h" end
        if d > R.ring then return "k" end
        if d > R.cap then return (dx + dy < -3 * m / 9) and "w" or "c" end
        if d > R.pin then return "n" end
        return "H"
    end)
end

-- Recámara gastada (n x n): casquillo de latón oscuro con el pistón hundido, sin color de bala.
-- Se distingue de la vacía (hueco limpio de acero) y de la cargada (culote con el color de la bala).
local function spent_grid(n)
    n = n or 19
    local R, m = CHAMBER_RINGS[n], (n - 1) / 2
    return generate(n, n, function(x, y)
        local dx, dy = x - m, y - m
        local d = math.sqrt(dx * dx + dy * dy)
        if d > R.edge + 1 then return "." end
        if d > R.edge then return "k" end
        if d > R.rim then return (dx + dy < -4 * m / 9) and "n" or "s" end
        if d > R.ring then return "k" end
        if d > R.cap then return (dx + dy < -3 * m / 9) and "n" or "s" end
        if d > R.pin then return "k" end
        return "s"
    end)
end

-- Recámara oculta del rival (n x n): cargada o no, no se sabe. Culote de acero sin color de bala,
-- para que no se confunda con un hueco vacío (parecía que el rival solo tenía las balas a la vista).
local function hidden_grid(n)
    n = n or 19
    local R, m = CHAMBER_RINGS[n], (n - 1) / 2
    return generate(n, n, function(x, y)
        local dx, dy = x - m, y - m
        local d = math.sqrt(dx * dx + dy * dy)
        if d > R.edge + 1 then return "." end
        if d > R.edge then return "k" end
        if d > R.rim then return (dx + dy < -4 * m / 9) and "A" or "a" end
        if d > R.ring then return "k" end
        return "e"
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
        g["schamber_" .. id] = { rows = chamber_grid(true, M.DRUM_S.chamber), bullet = id }
        g["tchamber_" .. id] = { rows = chamber_grid(true, M.DRUM_T.chamber), bullet = id }
    end
    g.chamber_empty = { rows = chamber_grid(false) }
    g.chamber_spent = { rows = spent_grid() }
    g.drum = { rows = drum_grid(M.DRUM) }
    -- Versión del duelo (D-062, D-075), x2; la "t" es la recámara pequeña de las armas de muchas recámaras.
    g.schamber_empty = { rows = chamber_grid(false, M.DRUM_S.chamber) }
    g.schamber_spent = { rows = spent_grid(M.DRUM_S.chamber) }
    g.tchamber_empty = { rows = chamber_grid(false, M.DRUM_T.chamber) }
    g.tchamber_spent = { rows = spent_grid(M.DRUM_T.chamber) }
    g.schamber_hidden = { rows = hidden_grid(M.DRUM_S.chamber) }
    g.tchamber_hidden = { rows = hidden_grid(M.DRUM_T.chamber) }
    g.drum_s = { rows = drum_grid(M.DRUM_S) }
    for name, rows in pairs(ICONS) do g["icon_" .. name] = { rows = rows } end
    g.pointer = { rows = POINTER }
    g.pointer_s = { rows = POINTER_S }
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
