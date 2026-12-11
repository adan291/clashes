-- Pistoleros por capas (Spec 006, R1). Solo datos: figure.lua los compone.
-- Silueta base de W x H píxeles, mirando a la derecha (el rival se dibuja volteado).
-- Proporciones cabezonas: cabeza de unos 22 píxeles de alto (cráneo bajo el sombrero hasta la
-- barbilla) en 56, unas 2,5 cabezas; sombrero de hasta 34 de ancho sobre una cabeza de 20.
-- Capas en orden fijo (R1.2): body, outfit, face, hat, weapon. Cada pieza del catálogo tiene
-- colors (carácter -> nombre de la paleta; "k" es la tinta común) y parts:
--   { x, y, rows, group = "head"|"torso"|"legs"|"arm", arm = brazo, face = gesto }
-- Una parte con arm solo se dibuja si la pose usa ese brazo (down, aim, load, raise); una con
-- face, solo si el fotograma pone ese gesto (neutral, fire, hit, win, dead). Las poses mueven
-- grupos enteros por fotograma, así que cualquier sombrero o ropa encaja en cualquier cuerpo.
--
-- Zonas de la silueta (para dibujar piezas nuevas):
--   cabeza x 10-29, y 9-27 (y 9-11 quedan bajo el sombrero: todo sombrero las tapa)
--   ojos x 19-20 y 25-26, y 17-19; boca x 21-27, y 22-24; nariz x 29-30, y 19-20
--   tronco x 12-27, y 28-42; piernas x 12-27, y 43-56
local M = {}

M.W, M.H = 40, 56
-- Escala del pistolero en el duelo: 56 x 3 = 168, al menos el alto del tambor (81 x 2 = 162).
M.DUEL_SCALE = 2
M.LAYERS = { "body", "outfit", "face", "hat", "weapon" }
M.COMMON = { k = "tinta" }
-- Tinte del fotograma de daño (multiplica los colores).
M.HURT_TINT = { 1, 0.55, 0.5 }
-- Fotogramas con rot (grados) se dibujan girados: el centro de la imagen cae en este punto de la
-- caja (x, y). Con -90 el pistolero queda tumbado de espaldas, de x -8 a 48 y sin bajar del suelo.
M.FALL = { 20, 40 }

-- Poses: brazo, gesto y fotogramas ({ dur, flash, hurt, face, rot, [grupo] = {dx, dy} }).
-- El gesto del fotograma manda sobre el de la pose.
M.poses = {
    idle = { -- quieto: respira (cabeza y brazo bajan un píxel), ceño fruncido
        arm = "down", face = "neutral", loop = true,
        frames = {
            { dur = 0.7 },
            { dur = 0.7, head = { 0, 1 }, arm = { 0, 1 } },
        },
    },
    fire = { -- disparar: fogonazo, retroceso del brazo y vuelta; ojos entornados y dientes
        arm = "aim", face = "fire", loop = false,
        frames = {
            { dur = 0.08, flash = true },
            { dur = 0.12, arm = { -1, -1 }, head = { -1, 0 } },
            { dur = 0.25 },
        },
    },
    hit = { -- recibir daño: echa la cabeza y el cuerpo atrás, ojos cerrados y boca abierta
        arm = "down", face = "hit", loop = false,
        frames = {
            { dur = 0.08, hurt = true, head = { -2, 0 }, torso = { -1, 0 }, arm = { -1, 0 } },
            { dur = 0.16, head = { -1, 0 }, arm = { -1, 0 } },
            { dur = 0.25, face = "neutral" },
        },
    },
    reload = { -- recargar: el revólver arriba ante el pecho; baja la cabeza a mirar el tambor
        arm = "load", face = "neutral", loop = false,
        frames = {
            { dur = 0.15 },
            { dur = 0.2, head = { 0, 1 }, arm = { 0, 1 } },
            { dur = 0.2, head = { 0, 1 }, arm = { -1, 1 } },
            { dur = 0.15 },
        },
    },
    dead = { -- morir: golpe, se dobla hacia atrás y cae de espaldas con los ojos en X
        arm = "down", face = "hit", loop = false,
        frames = {
            { dur = 0.1, hurt = true, head = { -2, 0 }, torso = { -1, 0 }, arm = { -1, 0 } },
            { dur = 0.25, head = { -3, 3 }, torso = { -1, 2 }, arm = { -2, 3 } },
            { dur = 0.4, face = "dead", rot = -90 },
        },
    },
    win = { -- celebrar: revólver al cielo y sonrisa, sacude el brazo
        arm = "raise", face = "win", loop = true,
        frames = {
            { dur = 0.3 },
            { dur = 0.3, arm = { 0, 2 }, head = { 0, 1 } },
        },
    },
}

-- Boca del cañón por brazo (para el fogonazo), en píxeles de la silueta.
M.muzzle = { aim = { 40, 29 } }
-- Punto de enganche del arma: centro de la mano en cada brazo. Las armas de la tarea 8 se
-- dibujan respecto a este punto.
M.grip = { down = { 26, 39 }, aim = { 35, 31 }, load = { 34, 33 }, raise = { 32, 18 } }

-- Mangas (o brazo desnudo) con el mismo trazo para todas las ropas; c = carácter de relleno.
local function sleeves(c)
    local f2, f7, f8 = c:rep(2), c:rep(7), c:rep(8)
    local up = { "......kkkk" }
    for _ = 1, 8 do up[#up + 1] = "......k" .. f2 .. "k" end
    up[#up + 1] = "kkkkkkk" .. f2 .. "k"
    up[#up + 1] = "k" .. f8 .. "k"
    up[#up + 1] = "k" .. f8 .. "k"
    up[#up + 1] = "kkkkkkkkkk"
    local down = { "kkk." }
    for _ = 1, 7 do down[#down + 1] = "k" .. f2 .. "k" end
    down[#down + 1] = "kkkk"
    return {
        { x = 24, y = 28, group = "arm", arm = "down", rows = down },
        { x = 24, y = 29, group = "arm", arm = "aim", rows = {
            "kkkkkkkkk", "k" .. f8, "k" .. f8, "kkkkkkkkk",
        } },
        { x = 24, y = 28, group = "arm", arm = "load", rows = {
            "kkk.....", "k" .. f2 .. "k....", "k" .. f2 .. "k....", "k" .. f2 .. "kkkkk",
            "k" .. f7, "k" .. f7, "kkkkkkkk",
        } },
        { x = 24, y = 19, group = "arm", arm = "raise", rows = up },
    }
end

-- Piernas con el trazo de la silueta: t relleno de arriba, leg patrón de 4 de cada pernera,
-- boot carácter de la bota desde la fila from (3 a 12).
local function legs(t, leg, boot, from)
    local rows = { ".k" .. t:rep(12) .. "k.", ".k" .. t:rep(5) .. "kk" .. t:rep(5) .. "k." }
    for r = 3, 12 do
        local x = r >= from and boot:rep(4) or leg
        rows[r] = ".k" .. x .. "k..k" .. x .. "k."
    end
    rows[13] = ".k" .. boot:rep(5) .. "k.k" .. boot:rep(5) .. "k"
    rows[14] = ".kkkkkkk.kkkkkkk"
    return rows
end

-- Ropa: tronco (x 12-27, 15 filas), piernas (14 filas) y mangas.
local function outfit(colors, torso, leg_rows, sleeve)
    local parts = {
        { x = 11, y = 27, group = "torso", rows = torso },
        { x = 11, y = 42, group = "legs", rows = leg_rows },
    }
    for _, p in ipairs(sleeves(sleeve)) do parts[#parts + 1] = p end
    return { colors = colors, parts = parts }
end

-- Catálogo de capas.
M.bodies = {
    base = {
        colors = { p = "piel", q = "piel_osc", b = "tinta_suave" },
        parts = {
            -- cabeza: x 10-29, y 9-27 (lo de arriba queda bajo el sombrero)
            { x = 9, y = 8, group = "head", rows = {
                "...kkkkkkkkkkkkkk...",
                "..kppppppppppppppk..",
                ".kppppppppppppppppk.",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                "kppppppppppppppppppk",
                ".kqppppppppppppppppk",
                "..kqpppppppppppppppk",
                "...kqqppppppppppppk.",
                "....kkqqqqqqqqqqkk..",
                "......kkkkkkkkkk....",
            } },
            -- tronco: x 12-27, y 28-42
            { x = 11, y = 27, group = "torso", rows = {
                "...kkkkkkkkkk...",
                ".kkbbbbbbbbbbkk.",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
                "kbbbbbbbbbbbbbbk",
            } },
            -- piernas: y 43-56
            { x = 11, y = 42, group = "legs", rows = legs("b", "bbbb", "b", 13) },
            -- manos: caída (x 25-28, y 38-40), extendida (x 34-36, y 30-33), ante el pecho
            -- (x 33-35, y 32-35) y en alto (x 31-34, y 17-19)
            { x = 24, y = 37, group = "arm", arm = "down", rows = { "kppk", "kppk", ".kk." } },
            { x = 33, y = 29, group = "arm", arm = "aim", rows = { "kk.", "ppk", "ppk", "kk." } },
            { x = 32, y = 31, group = "arm", arm = "load", rows = { "kk.", "ppk", "ppk", "kk." } },
            { x = 30, y = 16, group = "arm", arm = "raise", rows = { ".kk.", "kppk", "kppk" } },
        },
    },
}
-- Brazos del cuerpo: el mismo trazo que las mangas, antes de las manos.
for i, p in ipairs(sleeves("b")) do table.insert(M.bodies.base.parts, 3 + i, p) end

M.outfits = {
    chico = outfit({ s = "tela_azul", v = "madera", r = "sello", n = "tinta_suave", h = "laton",
        c = "tela_azul_osc", d = "madera_osc" }, { -- camisa azul, chaleco, pañuelo rojo, vaqueros
        "...krrrrrrrrk...",
        ".kkvrrrrrrrrvkk.",
        "kvvvsrrrrrrsvvvk",
        "kvvvssrrrrssvvvk",
        "kvvvsssrrsssvvvk",
        "kvvvssssssssvvvk",
        "kvvvssssssssvvvk",
        "kvvvssssssssvvvk",
        "kvvvssssssssvvvk",
        "kvvvssssssssvvvk",
        "kvvvssssssssvvvk",
        "kvvvssssssssvvvk",
        "knnnnnnhhnnnnnnk",
        "knnnnnnhhnnnnnnk",
        "kcccccccccccccck",
    }, legs("c", "cccc", "d", 9), "s"),

    tahur = outfit({ w = "papel_claro", v = "tela_negra_claro", r = "sello", h = "laton",
        c = "acero_osc", n = "tela_negra" }, { -- camisa blanca, chaleco negro, lazo y leontina
        "...kwwwwwwwwk...",
        ".kkvwwwrrwwwvkk.",
        "kvvvwwwrrwwwvvvk",
        "kvvvvwwrrwwvvvvk",
        "kvvvvvwrrwvvvvvk",
        "kvvvvvvrrvvvvvvk",
        "kvvvvvvrrvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvhhhvvvvvvvvvvk",
        "kvvvhvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kcccccccccccccck",
        "kcccccccccccccck",
        "kcccccccccccccck",
    }, legs("c", "cccc", "n", 11), "w"),

    viuda = outfit({ l = "papel_claro", v = "tela_negra", V = "tela_negra_claro", r = "tela_vino",
        d = "madera_osc" }, { -- vestido negro de cuello alto con encaje, broche y faja
        "...kllllllllk...",
        ".kkVvvvrrvvvVkk.",
        "kVVvvvvvvvvvvVVk",
        "kVvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvVk",
        "kvvvvvvvvvvvvvvk",
        "krrrrrrrrrrrrrrk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
    }, { -- falda acampanada hasta los tobillos, con faja y puntilla en el bajo
        "..kvvvvvvvvvvvvvvk..",
        "..kvvvvvvvvvvvvvvk..",
        "..kVvvvvvvvvvvvvVk..",
        ".kVvvvvvvvvvvvvvvVk.",
        ".kVvvvvvvvvvvvvvvVk.",
        ".kVvvvvvvvvvvvvvvVk.",
        "kVvvvvvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvvvvvVk",
        "kVvvvvvvvvvvvvvvvvVk",
        "krrrrrrrrrrrrrrrrrrk",
        "klvlvlvlvlvlvlvlvlvk",
        "kkkkkkkkkkkkkkkkkkkk",
        "...kdddddk.kdddddk..",
        "...kkkkkkk.kkkkkkk..",
    }, "v"),

    juana = outfit({ w = "papel_claro", v = "tela_vino", n = "madera_osc", h = "laton", c = "tela_azul",
        C = "tela_azul_osc", d = "madera_osc" }, { -- blusa blanca, corsé granate y cinturón con hebilla
        "...kwwwwwwwwk...",
        ".kkwwwwwwwwwwkk.",
        "kwwwwwwwwwwwwwwk",
        "kwwwwwwwwwwwwwwk",
        "kwwwvvvvvvvvwwwk",
        "kwwvvvvvvvvvvwwk",
        "kwwvvwvvvvwvvwwk",
        "kwwvvvvvvvvvvwwk",
        "kwwvvwvvvvwvvwwk",
        "kwwvvvvvvvvvvwwk",
        "kwwvvvvvvvvvvwwk",
        "kwwwvvvvvvvvwwwk",
        "knnnnnnhhnnnnnnk",
        "knnnnnnhhnnnnnnk",
        "kcccccccccccccck",
    }, { -- falda vaquera por la rodilla y botas altas
        "..kcccccccccccccck..",
        "..kcccccccccccccck..",
        ".kcccccccccccccccck.",
        ".kcccccccccccccccck.",
        "kCccccccccccccccccCk",
        "kCccccccccccccccccCk",
        "kkkkkkkkkkkkkkkkkkkk",
        "...kdddddk.kdddddk..",
        "...kdddddk.kdddddk..",
        "...kdddddk.kdddddk..",
        "...kdddddk.kdddddk..",
        "...kdddddk.kdddddk..",
        "...kdddddk.kdddddk..",
        "...kkkkkkk.kkkkkkk..",
    }, "w"),

    predicador = outfit({ l = "papel_claro", v = "tela_negra_claro", d = "tela_negra",
        n = "madera_osc" }, { -- levita negra larga y alzacuellos blanco
        "...kvvvllvvvk...",
        ".kkvvvvllvvvvkk.",
        "kvvvvdvvvvdvvvvk",
        "kvvvvvdvvdvvvvvk",
        "kvvvvvvddvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
    }, { -- faldones de la levita
        "kvvvvvvdvvvvvvvk",
        "kvvvvvvdvvvvvvvk",
        "kvvvvvvdvvvvvvvk",
        "kvvvvvvdvvvvvvvk",
        "kvvvvvvdvvvvvvvk",
        "kvvvvvvdvvvvvvvk",
        "kkkkkkkkkkkkkkkk",
        ".kddddk..kddddk.",
        ".kddddk..kddddk.",
        ".kddddk..kddddk.",
        ".kddddk..kddddk.",
        ".kddddk..kddddk.",
        ".knnnnnk.knnnnnk",
        ".kkkkkkk.kkkkkkk",
    }, "v"),

    forastero = outfit({ p = "papel_quemado", r = "sello", y = "laton", c = "tinta_suave",
        d = "madera", a = "acero_claro" }, { -- poncho a rayas
        "...kppppppppk...",
        ".kkppppppppppkk.",
        "kppppppppppppppk",
        "krrrrrrrrrrrrrrk",
        "kppppppppppppppk",
        "kyyyyyyyyyyyyyyk",
        "kppppppppppppppk",
        "kprprprprprprprk",
        "kppppppppppppppk",
        "krrrrrrrrrrrrrrk",
        "kppppppppppppppk",
        "kyyyyyyyyyyyyyyk",
        "kppppppppppppppk",
        "kkkkkkkkkkkkkkkk",
        "kcccccccccccccck",
    }, (function() -- pantalón oscuro, botas y espuelas
        local l = legs("c", "cccc", "d", 9)
        l[13] = "akdddddkakdddddk"
        return l
    end)(), "p"),

    cuatrero = outfit({ s = "tela_verde", S = "tela_verde_osc", v = "madera", n = "tinta_suave",
        h = "laton", c = "papel_quemado", d = "madera_osc" }, { -- camisa de cuadros y canana
        "...kssssssssk...",
        ".kkvssssssssvkk.",
        "kvvvsSsSsSsSvvvk",
        "kvvvSsSsSsSsvvvk",
        "kvvvsSsSsSsSvvvk",
        "kvvvSsSsSsSsvvvk",
        "kvvvsSsSsSsSvvvk",
        "kvvvSsSsSsSsvvvk",
        "kvvvsSsSsSsSvvvk",
        "kvvvSsSsSsSsvvvk",
        "kvvvsSsSsSsSvvvk",
        "knnnhnnnhnnnhnnk",
        "knnnhnnnhnnnhnnk",
        "kcccccccccccccck",
        "kcccccccccccccck",
    }, legs("c", "cccc", "d", 9), "s"),

    buscador = outfit({ r = "sello", w = "papel_claro", m = "madera", h = "laton", c = "papel_osc",
        d = "madera_osc", P = "papel_quemado" }, { -- camiseta roja, tirantes, pantalón remendado
        "...krrrrrrrrk...",
        ".kkrrrrwrrrrrkk.",
        "krmmrrrwrrrrmmrk",
        "krmmrrrrrrrrmmrk",
        "krmmrrrwrrrrmmrk",
        "krmmrrrrrrrrmmrk",
        "krmmrrrwrrrrmmrk",
        "krmmrrrrrrrrmmrk",
        "krmmrrrrrrrrmmrk",
        "krmmrrrrrrrrmmrk",
        "kchhcccccccchhck",
        "kcccccccccccccck",
        "kcccccccccccccck",
        "kcccccccccccccck",
        "kcccccccccccccck",
    }, (function()
        local l = legs("c", "cccc", "d", 11)
        l[5], l[6] = ".kcccck..kPPcck.", ".kcccck..kPPcck."
        return l
    end)(), "r"),

    maton = outfit({ r = "tela_vino", v = "tela_negra_claro", n = "tela_negra", h = "laton",
        c = "acero_osc", C = "acero", d = "tela_negra" }, { -- camisa granate, chaleco, hebilla
        "...krrrrrrrrk...",
        ".kkvrrrrrrrrvkk.",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "kvvvvrrrrrrvvvvk",
        "knnnnnnhhnnnnnnk",
        "knnnnnhhhhnnnnnk",
        "kcccccccccccccck",
        "kcccccccccccccck",
    }, legs("c", "cCcc", "d", 11), "r"),

    cazador = outfit({ j = "papel_quemado", f = "papel_osc", o = "madera_osc", n = "madera_osc",
        g = "tela_verde", d = "madera" }, { -- chaqueta de ante con flecos, botas altas
        "...kjjjjjjjjk...",
        ".kkjjjjjjjjjjkk.",
        "kjjjjjjjjjjjjjjk",
        "kjfjfjfjfjfjfjjk",
        "kjjjjjjjjjjjjjjk",
        "kjjjjjjojjjjjjjk",
        "kjjjjjjojjjjjjjk",
        "kjjjjjjojjjjjjjk",
        "kjjjjjjojjjjjjjk",
        "kjjjjjjojjjjjjjk",
        "kjjjjjjojjjjjjjk",
        "knnnnnnnnnnnnnnk",
        "kfjfjfjfjfjfjfjk",
        "kggggggggggggggk",
        "kggggggggggggggk",
    }, legs("g", "gggg", "d", 6), "j"),

    coronel = outfit({ c = "acero_osc", h = "laton", a = "acero", r = "sello",
        b = "tela_azul_osc", n = "tela_negra" }, { -- guerrera gris con charreteras y fajín
        "...kcccccccck...",
        ".kkhhhaaaahhhkk.",
        "khhaaaaahaaaahhk",
        "kaaaaaaahaaaaaak",
        "kaaaaaaaaaaaaaak",
        "kaaaaaaahaaaaaak",
        "kaaaaaaaaaaaaaak",
        "kaaaaaaahaaaaaak",
        "krrrrrrrrrrrrrrk",
        "krrrrrrrrrrrrrrk",
        "kaaaaaaahaaaaaak",
        "kaaaaaaaaaaaaaak",
        "kaaaaaaaaaaaaaak",
        "kaaaaaaaaaaaaaak",
        "kaaaaaaaaaaaaaak",
    }, { -- faldones, pantalón con franja y botas altas
        "kaaaaaaakaaaaaak",
        "kaaaaaaakaaaaaak",
        "kaaaaaaakaaaaaak",
        "kaaaaaaakaaaaaak",
        "kkkkkkkkkkkkkkkk",
        ".khbbbk..khbbbk.",
        ".khbbbk..khbbbk.",
        ".khbbbk..khbbbk.",
        ".knnnnk..knnnnk.",
        ".knnnnk..knnnnk.",
        ".knnnnk..knnnnk.",
        ".knnnnk..knnnnk.",
        ".knnnnnk.knnnnnk",
        ".kkkkkkk.kkkkkkk",
    }, "a"),

    juez = outfit({ w = "papel_claro", v = "tela_vino", a = "acero", h = "laton", c = "acero_osc",
        n = "tela_negra" }, { -- levita granate, chaleco gris y chorrera blanca
        "...kwwwwwwwwk...",
        ".kkvvwwwwwwvvkk.",
        "kvvvvawwwwavvvvk",
        "kvvvvaawwaavvvvk",
        "kvvvvaaaaaavvvvk",
        "kvvvvaahaaavvvvk",
        "kvvvvaaaaaavvvvk",
        "kvvvvaahaaavvvvk",
        "kvvvvaaaaaavvvvk",
        "kvvvvaahaaavvvvk",
        "kvvvvaaaaaavvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
        "kvvvvvvvvvvvvvvk",
    }, {
        "kvvvvvvkvvvvvvvk",
        "kvvvvvvkvvvvvvvk",
        "kvvvvvvkvvvvvvvk",
        "kvvvvvvkvvvvvvvk",
        "kvvvvvvkvvvvvvvk",
        "kvvvvvvkvvvvvvvk",
        "kkkkkkkkkkkkkkkk",
        ".kcccck..kcccck.",
        ".kcccck..kcccck.",
        ".kcccck..kcccck.",
        ".kcccck..kcccck.",
        ".kcccck..kcccck.",
        ".knnnnnk.knnnnnk",
        ".kkkkkkk.kkkkkkk",
    }, "v"),
}
-- La falda de La Viuda es más ancha que las perneras: empieza 2 píxeles más a la izquierda.
M.outfits.viuda.parts[2].x = 9
M.outfits.juana.parts[2].x = 9 -- su falda también

-- Gestos comunes a todas las caras (cejas, ojos, nariz y boca), x 10-30, y 15-24. Las piezas de
-- cara (pelo, barba, bigote...) se dibujan encima, así que un bigote tapa parte de la boca.
M.GESTURES = { "neutral", "fire", "hit", "win", "dead" }
local GESTURE_COLORS = { w = "papel_claro", o = "tinta_suave", p = "piel", q = "piel_osc" }
local GESTURE_ROWS = {
    neutral = { -- ceño: cejas bajas hacia el centro, ojos con brillo, boca apretada hacia abajo
        "........kk......kk...",
        "..........kk..kk.....",
        ".........kw....kw....",
        ".........kk....kk....",
        ".........kk....kk..pk",
        "...................qk",
        ".....................",
        ".....................",
        ".............kkkk....",
        "............k....k...",
    },
    fire = { -- cejas más bajas, ojos entornados, dientes apretados
        ".....................",
        "........kk......kk...",
        "..........kk..kk.....",
        ".........kk....kk....",
        ".........kk....kk..pk",
        "...................qk",
        ".....................",
        "............kkkkkk...",
        "............kwwwwk...",
        "............kkkkkk...",
    },
    hit = { -- cejas de dolor, ojos cerrados (> <) y boca abierta
        "..........kk..kk.....",
        "........kk......kk...",
        ".........k......k....",
        "..........k....k.....",
        ".........k......k..pk",
        "...................qk",
        ".....................",
        "..............kkk....",
        ".............koook...",
        "..............kkk....",
    },
    win = { -- cejas altas, ojos alegres (^ ^) y sonrisa con dientes
        ".........kk.....kk...",
        ".....................",
        "..........k.....k....",
        ".........k.k...k.k...",
        "...................pk",
        "...................qk",
        ".....................",
        "...........kkkkkkk...",
        "...........kwwwwwk...",
        "............kkkkk....",
    },
    dead = { -- ojos en X y boca recta
        ".....................",
        ".....................",
        ".........k.k...k.k...",
        "..........k.....k....",
        ".........k.k...k.k.pk",
        "...................qk",
        ".....................",
        ".....................",
        "............kkkkk....",
        ".....................",
    },
}

-- Cara: gestos comunes y luego las piezas propias (todas en el grupo de la cabeza).
local function face(colors, parts)
    local c = {}
    for k, v in pairs(GESTURE_COLORS) do c[k] = v end
    for k, v in pairs(colors) do c[k] = v end
    local all = {}
    for _, g in ipairs(M.GESTURES) do
        all[#all + 1] = { x = 9, y = 14, group = "head", face = g, rows = GESTURE_ROWS[g] }
    end
    for _, p in ipairs(parts) do
        p.group = "head"
        all[#all + 1] = p
    end
    return { colors = c, parts = all }
end

M.faces = {
    chico = face({ h = "madera" }, { -- pelo castaño
        { x = 9, y = 11, rows = {
            ".hhhhhhqqqqqqqqqqqq.",
            ".hhhhhhhhh..........",
            ".hhhhh..............",
            ".hhh................",
            ".hhqq...............",
            ".hhqqq..............",
            ".hhqqq..............",
            ".hhqq...............",
            ".hh.................",
            "..h.................",
        } },
    }),
    tahur = face({ h = "tela_negra", m = "tela_negra" }, { -- pelo engominado y bigote fino
        { x = 9, y = 11, rows = {
            ".hhhhhhqqqqqqqqqqqq.",
            ".hhhhhhhh...........",
            ".hhhh...............",
            ".hhh................",
            ".hhqq...............",
            ".hhqqq..............",
            ".hhqqq..............",
            ".hhqq...............",
            ".h..................",
        } },
        { x = 9, y = 21, rows = {
            "...........mmmmmmmm.",
            "...........m......m.",
        } },
    }),
    viuda = face({ h = "madera_osc", H = "madera", R = "sello" }, { -- melena castaña larga con flequillo
        { x = 9, y = 11, rows = {
            ".hhhhhhqqqqqqqqqqqq.",
            "hhhhhhhhhhh.........",
            "hhHhhhh.............",
            "hhHhhh..............",
            "hhHqq...............",
            "hhHqqq..............",
            "hhHqqq..............",
            "hhHqq...............",
            "hhHh................",
            "hhHh................",
            "hhHhh...............",
            "hhHhh...............",
            "hhHhhh..............",
            "khHhhk..............",
            "khHhhk..............",
            "khHhhk..............",
            "khhHhk..............",
            "kkhHhk..............",
            ".khHhk..............",
            ".khhhk..............",
            "..khk...............",
            "...k................",
        } },
        -- cejas finas, pestañas y labios rojos: tapan el ceño y la boca de los gestos comunes
        { x = 9, y = 14, face = "neutral", rows = {
            "........pkkk..kkkp...",
            "..........pp..pp.....",
            "........k........k...",
            ".....................",
            ".....................",
            ".....................",
            ".....................",
            ".....................",
            ".............RRRR....",
            "............p.RR.p...",
        } },
        { x = 9, y = 14, face = "fire", rows = {
            ".....................",
            ".....................",
            ".....................",
            "........k........k...",
            ".....................",
            ".....................",
            ".....................",
            "............RRRRRR...",
            ".....................",
            "............RRRRRR...",
        } },
        { x = 9, y = 14, face = "win", rows = {
            ".....................",
            ".....................",
            ".....................",
            ".....................",
            ".....................",
            ".....................",
            ".....................",
            "...........RRRRRRR...",
            ".....................",
            "............RRRRR....",
        } },
    }),
    predicador = face({ c = "canas", C = "acero_claro" }, { -- canas y barba gris
        { x = 9, y = 11, rows = {
            ".cccccqqqqqqqqqqqqq.",
            ".cccccc.............",
            ".cccc...............",
            ".ccc................",
            ".ccqq...............",
            ".ccqqq..............",
            ".ccqqq..............",
            ".cccq...............",
            ".cccc...............",
            "..cccc..............",
            "..ccccc.............",
            "...ccccc............",
        } },
        { x = 9, y = 24, rows = {
            "....cccccccccccccc..",
            ".....ccccCccccccc...",
            ".....kccccccccck....",
            "......kcccccck......",
            ".......kkkkkk.......",
        } },
    }),
    forastero = face({ h = "madera_osc", c = "papel_claro", E = "sello_claro" }, {
        { x = 9, y = 11, rows = { -- pelo corto, barba de días y cigarrillo
            ".hhhhhhqqqqqqqqqqqq.",
            ".hhhhhhh............",
            ".hhhh...............",
            ".hhh................",
            ".hhqq...............",
            ".hhqqq..............",
            ".hhqqq..............",
            ".hhqq...............",
            ".hh.................",
            ".hho................",
            "..hoo...............",
        } },
        { x = 9, y = 24, rows = {
            ".....o.o.o.o.o.o.o..",
            "......o.o.o.o.o.o...",
        } },
        { x = 9, y = 22, rows = { ".................cccE" } },
    }),
    cuatrero = face({ h = "tinta_suave", r = "sello" }, { -- pelo revuelto y pañuelo de bandido
        { x = 9, y = 11, rows = {
            ".hhhhhhqqqqqqqqqqqq.",
            "hhhhhhhhh...........",
            ".hhhhh..............",
            "hhhh................",
            ".hhqq...............",
            ".hhqqq..............",
            ".hhqqq..............",
            ".hhqq...............",
            ".hh.................",
        } },
        { x = 9, y = 19, rows = {
            "......kkkkkkkkkkkkkkk",
            "......krrrrrrrrrrrrrk",
            "......krrwrrrrrwrrrrk",
            ".......krrrrrrrrrrrk.",
            "........krrrwrrrrrk..",
            ".........krrrrrrrk...",
            "..........krrrrrk....",
            "...........kkkkk.....",
        } },
        { x = 9, y = 20, rows = { "..krrk", "..krk." } },
    }),
    buscador = face({ c = "canas", C = "acero_claro" }, { -- greñas y barbaza blanca
        { x = 9, y = 11, rows = {
            ".cccccqqqqqqqqqqqqq.",
            "cccccccc............",
            ".ccccc..............",
            "cccc................",
            ".ccqq...............",
            ".ccqqq..............",
            ".ccqqq..............",
            ".ccqq...............",
            ".ccc................",
        } },
        { x = 9, y = 20, rows = {
            "..cccc..............",
            "..ccccc.............",
            "..cccccc............",
            "..ccccccccc.........",
            "..cccccccccccccccccc",
            "..cccccccccccccccccc",
            "..ccccccCcccccccccc.",
            "...cccccccCccccccc..",
            "...ccccccccccccccc..",
            "....cccccCcccccccc..",
            ".....kccccccccccck..",
            "......kccccccccck...",
            ".......kkkkkkkkk....",
        } },
    }),
    maton = face({ h = "tela_negra", m = "tela_negra", s = "sello_claro" }, {
        { x = 9, y = 11, rows = { -- pelo al rape, bigote de herradura y cicatriz
            ".hhhhhhqqqqqqqqqqqq.",
            ".hhhhhh.............",
            ".hhh................",
            ".hh.................",
            ".hhqq...............",
            ".hqqq...............",
            ".hqqq...............",
            ".hqq................",
        } },
        { x = 9, y = 21, rows = {
            "...........mmmmmmmm.",
            "...........mm....mm.",
            "...........m......m.",
        } },
        { x = 9, y = 17, rows = { ".......s", "......s.", ".....s.." } },
    }),
    cazador = face({ h = "papel_quemado", H = "papel_osc", r = "sello", f = "piel_osc" }, {
        { x = 9, y = 11, rows = { -- pelo rubio oscuro, trenza con lazo y pecas
            ".hhhhhhqqqqqqqqqqqq.",
            ".hhhhhhhhh..........",
            ".hhhhH..............",
            ".hhh................",
            ".hhqq...............",
            ".hhqqq..............",
            ".hhqqq..............",
            ".hhqq...............",
            ".hh.................",
            ".hh.................",
        } },
        { x = 9, y = 21, rows = {
            ".hhh.", ".hHh.", ".hhh.", ".hHh.", ".hhh.", ".hHh.", ".hhh.", ".hHh.",
            ".krk.", ".rrr.", "..k..",
        } },
        { x = 9, y = 19, rows = {
            "............f.f.....",
            "...........f.f......",
        } },
    }),
    coronel = face({ c = "canas" }, { -- canas, bigotazo y perilla blancos
        { x = 9, y = 11, rows = {
            ".cccccqqqqqqqqqqqqq.",
            ".cccccc.............",
            ".cccc...............",
            ".ccc................",
            ".ccqq...............",
            ".ccqqq..............",
            ".ccqqq..............",
            ".ccqq...............",
            ".cc.................",
            ".c..................",
        } },
        { x = 9, y = 21, rows = {
            "...........cccccccc.",
            "..........cc......cc",
        } },
        { x = 9, y = 24, rows = {
            "..............ccc...",
            "..............ccc...",
            "...............c....",
        } },
    }),
    juez = face({ c = "canas" }, { -- canas y patillas de hacha blancas
        { x = 9, y = 11, rows = {
            ".cccccqqqqqqqqqqqqq.",
            ".ccccccc............",
            ".cccc...............",
            ".ccc................",
            ".ccqq...............",
            ".ccqqqc.............",
            ".ccqqqcc............",
            ".cccqccc............",
            ".ccccccccc..........",
            "..cccccccc..........",
            "..ccccccccc.........",
            "...cccccccc.........",
            "....ccccccc.........",
            ".....cccccc.........",
            "......kkkk..........",
        } },
    }),
}

-- Juana Desastre: cejas, pestañas y labios de La Viuda (piezas por gesto) y melena rubia propia,
-- con flequillo hasta las cejas para que no se vea frente pelada bajo el sombrero.
do
    local colors = {}
    for k, v in pairs(M.faces.viuda.colors) do colors[k] = v end
    colors.h, colors.H = "laton_osc", "laton"
    local parts = {
        { x = 9, y = 11, group = "head", rows = {
            "hhhhhhhhhhhhhhhhhhh.",
            "hhHhhhhHhhhHhhhHhhh.",
            "hhHhhhHhhhhHhhhhHh..",
            "hhHhhh.hh...h....h..",
            "hhHqq...............",
            "hhHqqq..............",
            "hhHqqq..............",
            "hhHqq...............",
            "hhHh................",
            "hhHh................",
            "hhHhh...............",
            "hhHhh...............",
            "hhHhhh..............",
            "khHhhk..............",
            "khHhhk..............",
            "khHhhk..............",
            "khhHhk..............",
            "kkhHhk..............",
            ".khHhk..............",
            ".khhhk..............",
            "..khk...............",
            "...k................",
        } },
    }
    for _, p in ipairs(M.faces.viuda.parts) do
        if p.face then parts[#parts + 1] = p end
    end
    M.faces.juana = { colors = colors, parts = parts }
end

M.hats = {
    chico = { -- sombrero grande de ala ancha color arena con cinta: x 4-37, y 1-11
        colors = { t = "papel_quemado", T = "papel_osc", b = "laton_osc" },
        parts = {
            { x = 3, y = 0, group = "head", rows = {
                "..........kkkkkkkkkkkkkkkk........",
                ".........kTTtttttttttttttk........",
                ".........kTttttttttttttttk........",
                ".........kTttttttttttttttk........",
                ".........kTttttttttttttttk........",
                ".........kbbbbbbbbbbbbbbbk........",
                ".........kbbbbbbbbbbbbbbbk........",
                "...kkkkkkTttttttttttttttttkkkkkk..",
                ".kkTTttttttttttttttttttttttttttkk.",
                "kTTtttttttttttttttttttttttttttttTk",
                ".kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.",
            } },
        },
    },
    juana = { -- sombrero vaquero granate, pelo castaño visible bajo el ala: x 3-37, y 0-23
        colors = { t = "tela_vino", T = "sello", b = "laton", c = "madera_osc" },
        parts = {
            { x = 3, y = 0, group = "head", rows = {
                "..........kkkkkkkkkkkkkkkk........",
                ".........kTTtttttttttttttk........",
                ".........kTttttttttttttttk........",
                ".........kTttttttttttttttk........",
                ".........kTttttttttttttttk........",
                ".........kbbbbbbbbbbbbbbbk........",
                "...kkkkkkTttttttttttttttttkkkkkk..",
                ".kkTTttttttttttttttttttttttttttkk.",
                "kTTtttttttttttttttttttttttttttttTk",
                ".kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.",
            } },
            { x = 6, y = 9, group = "head", rows = {
                "..cccc................cccc..",
                ".ccccc................ccccc.",
                ".ccccc................ccccc.",
                "..cccc................cccc..",
            } },
        },
    },
    tahur = { -- copa baja y plana, negro con cinta roja: x 6-35, y 4-11
        colors = { n = "tela_negra", N = "tela_negra_claro", r = "sello" },
        parts = {
            { x = 5, y = 3, group = "head", rows = {
                "........kkkkkkkkkkkkkk........",
                "........kNnnnnnnnnnnnk........",
                "........kNnnnnnnnnnnnk........",
                "........krrrrrrrrrrrrk........",
                "..kkkkkkknnnnnnnnnnnnkkkkkkk..",
                ".kNNnnnnnnnnnnnnnnnnnnnnnnnnk.",
                "kNnnnnnnnnnnnnnnnnnnnnnnnnnnnk",
                ".kkkkkkkkkkkkkkkkkkkkkkkkkkkk.",
            } },
        },
    },
    viuda = { -- ala ancha negra, cinta granate con flor roja y pluma: x 4-37, y 1-11
        colors = { f = "tela_vino", r = "tela_vino_osc", R = "sello", n = "tela_negra",
            N = "tela_negra_claro" },
        parts = {
            { x = 3, y = 0, group = "head", rows = {
                ".....fff..........................",
                "...fffff..........................",
                "..fff....kkkkkkkkkkkkkkk..........",
                "..ff....kNnnnnnnnnnnnnnnk.........",
                "...fffffkNnnnnnnnnnnnnnnk.........",
                "........krrrrrrrRRRrrrrrk.........",
                "........knnnnnnnnnnnnnnnk.........",
                ".kkkkkkknnnnnnnnnnnnnnnnnkkkkkkkk.",
                "kNNnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnk",
                "knnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnk",
                ".kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.",
            } },
        },
    },
    predicador = { -- copa redonda y ala plana muy ancha, todo negro: x 4-37, y 3-11
        colors = { n = "tela_negra", N = "tela_negra_claro" },
        parts = {
            { x = 3, y = 2, group = "head", rows = {
                "..........kkkkkkkkkkkk............",
                ".........kNNnnnnnnnnnnk...........",
                "........kNnnnnnnnnnnnnnk..........",
                "........knnnnnnnnnnnnnnk..........",
                "........knnnnnnnnnnnnnnk..........",
                "........knnnnnnnnnnnnnnk..........",
                "kkkkkkkkknnnnnnnnnnnnnnkkkkkkkkkkk",
                "kNNNnnnnnnnnnnnnnnnnnnnnnnnnnnnnnk",
                "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk",
            } },
        },
    },
    forastero = { -- marrón con la copa hundida y el ala caída: x 4-36, y 2-12
        colors = { t = "madera", T = "papel_quemado", b = "tinta_suave" },
        parts = {
            { x = 3, y = 1, group = "head", rows = {
                "..........kkkkkk.kkkkkkk..........",
                ".........kTttttkkTtttttk..........",
                ".........kTttttttttttttk..........",
                ".........kTttttttttttttk..........",
                ".........kbbbbbbbbbbbbbk..........",
                ".........kTttttttttttttk..........",
                "...kkkkkkTttttttttttttttkkkkkkk...",
                ".kkTTtttttttttttttttttttttttttkk..",
                "kTTtttttttttttttttttttttttttttttk.",
                "kttkkkkkkkkkkkkkkkkkkkkkkkkkkkttk.",
                "kk.............................kk.",
            } },
        },
    },
    cuatrero = { -- gris oscuro, chafado, con conchas y el ala levantada delante: x 5-36, y 3-11
        colors = { t = "acero_osc", T = "acero", a = "tinta_suave", h = "laton" },
        parts = {
            { x = 4, y = 2, group = "head", rows = {
                "..........kkkkkkkkkkkk..........",
                ".........kTtttttttttttk.........",
                ".........kttttttttttttk.........",
                ".........kahahahahahahk.........",
                ".........kttttttttttttk.....kkk.",
                "..kkkkkkkttttttttttttttkkkkkTtk.",
                ".kTTtttttttttttttttttttttttttk..",
                "kTttttttttttttttttttttttttttk...",
                ".kkkkkkkkkkkkkkkkkkkkkkkkkkk....",
            } },
        },
    },
    buscador = { -- de fieltro gastado, remendado y con el ala caída: x 6-35, y 2-13
        colors = { t = "papel_osc", P = "papel_quemado" },
        parts = {
            { x = 5, y = 1, group = "head", rows = {
                "...........kkkkkkkk...........",
                ".........kkttttttttkk.........",
                "........kttttttttttttk........",
                "........ktttttPPPttttk........",
                "........ktttttPPPttttk........",
                "........kttttttttttttk........",
                "....kkkkttttttttttttttkkkk....",
                "..kkttttttttttttttttttttttkk..",
                ".kttttttttttttttttttttttttttk.",
                "kttkkkkkkkkkkkkkkkkkkkkkkkkttk",
                "kttk......................kttk",
                ".kk........................kk.",
            } },
        },
    },
    maton = { -- bombín negro con cinta granate: x 7-34, y 3-12
        colors = { n = "tela_negra", N = "tela_negra_claro", a = "tela_vino" },
        parts = {
            { x = 6, y = 2, group = "head", rows = {
                "..........kkkkkkkk..........",
                "........kkNNnnnnnnkk........",
                ".......kNNnnnnnnnnnnk.......",
                "......kNnnnnnnnnnnnnnk......",
                "......knnnnnnnnnnnnnnk......",
                "......knnnnnnnnnnnnnnk......",
                "......kaaaaaaaaaaaaaak......",
                "..kkkknnnnnnnnnnnnnnnnkkkk..",
                ".kNnnnnnnnnnnnnnnnnnnnnnnnk.",
                ".kkkkkkkkkkkkkkkkkkkkkkkkkk.",
            } },
        },
    },
    cazador = { -- gorro de mapache con la cola colgando detrás: x 6-30, y 3-19
        colors = { f = "madera", F = "papel_quemado", l = "papel_quemado", s = "madera_osc" },
        parts = {
            { x = 9, y = 2, group = "head", rows = {
                ".......kkkkkkk.......",
                ".....kkfffffffkk.....",
                "....kffFfffffFffk....",
                "...kfffffFfffffffk...",
                "..kFffffffffFfffffk..",
                ".kffffffFffffffffffk.",
                "kfffffffffffffffffffk",
                "kfFfffffffffffffFfffk",
                "kfffffffffffffffffffk",
                ".kkkkkkkkkkkkkkkkkkk.",
            } },
            { x = 5, y = 8, group = "head", rows = {
                ".kk.", "kllk", "kssk", "kllk", "kssk", "kllk", "kssk", "kllk", "kssk", "kllk",
                ".kk.",
            } },
        },
    },
    coronel = { -- de caballería azul oscuro con cordón dorado y bellota: x 4-37, y 1-11
        colors = { t = "tela_azul_osc", T = "tela_azul", h = "laton", H = "laton_claro" },
        parts = {
            { x = 3, y = 0, group = "head", rows = {
                "...........kkkkkkkkkkkk...........",
                "..........kTttttkkttttk...........",
                "..........kTttttttttttk...........",
                "..........kTttttttttttk...........",
                "..........kTttttttttttk...........",
                "..........khhhhhhhhhhhk...........",
                "..........kttttttttthHk...........",
                "....kkkkkkktttttttttttkkkkkkkk....",
                "..kkTtttttttttttttttttttttttttkk..",
                ".kTttttttttttttttttttttttttttttTk.",
                "..kkkkkkkkkkkkkkkkkkkkkkkkkkkkkk..",
            } },
        },
    },
    juez = { -- chistera negra con cinta granate: x 8-31, y 1-11
        colors = { n = "tela_negra", N = "tela_negra_claro", r = "tela_vino" },
        parts = {
            { x = 7, y = 0, group = "head", rows = {
                ".....kkkkkkkkkkkkkk.....",
                ".....kNnnnnnnnnnnnk.....",
                ".....kNnnnnnnnnnnnk.....",
                ".....kNnnnnnnnnnnnk.....",
                ".....kNnnnnnnnnnnnk.....",
                ".....krrrrrrrrrrrrk.....",
                ".....kNnnnnnnnnnnnk.....",
                ".....kNnnnnnnnnnnnk.....",
                "..kkkkNnnnnnnnnnnnkkkk..",
                ".kNnnnnnnnnnnnnnnnnnnnk.",
                ".kkkkkkkkkkkkkkkkkkkkkk.",
            } },
        },
    },
}

M.weapons = {
    revolver = {
        colors = { a = "acero", A = "acero_claro", e = "acero_osc", n = "madera" },
        parts = {
            -- caído en la mano, apuntando al suelo (y 40-46)
            { x = 24, y = 39, group = "arm", arm = "down", rows = {
                "knnk", "kaak", "keak", ".kak", ".kak", ".kAk", ".kk.",
            } },
            -- apuntando (x 34-40, y 27-32)
            { x = 33, y = 26, group = "arm", arm = "aim", rows = {
                ".kk....", "kkkkkkk", "keaaaaA", "kekkkkk", "knk....", "knk....",
            } },
            -- ante el pecho, cañón arriba, para recargar (x 33-36, y 24-31)
            { x = 32, y = 23, group = "arm", arm = "load", rows = {
                ".kk.", ".kAk", ".kak", ".kak", "kkek", "keak", "keek", "kknk",
            } },
            -- en alto, al cielo (x 31-34, y 10-16)
            { x = 30, y = 9, group = "arm", arm = "raise", rows = {
                ".kk.", ".kAk", ".kak", ".kak", "kkek", "keak", "kknk",
            } },
        },
    },
}

-- Resto de armas (Spec 006 R3.3). Mismos puntos de agarre y boca (M.grip, M.muzzle): al apuntar la
-- boca queda en (40, 29) y la culata detrás de la mano; el arma no se sale de la silueta.
local STEEL = { a = "acero", A = "acero_claro", e = "acero_osc", n = "madera" }
M.weapons.carbine = { -- rifle largo: culata de madera y un cañón
    colors = STEEL,
    parts = {
        { x = 24, y = 36, group = "arm", arm = "down", rows = {
            ".kk.", "knnk", "knnk", "kkek", ".kak", ".kak", ".kak", ".kak", ".kAk", ".kk.",
        } },
        { x = 28, y = 26, group = "arm", arm = "aim", rows = {
            "............", "kkkkkkkkkkkk", "knnkeaaaaaaA", "knnkkkkkkkkk", ".....knk....", ".....knk....",
        } },
        { x = 32, y = 19, group = "arm", arm = "load", rows = {
            ".kk.", ".kAk", ".kak", ".kak", ".kak", ".kak", ".kak", "kkek", "knnk", "knnk", "knnk", "kkkk",
        } },
        { x = 30, y = 6, group = "arm", arm = "raise", rows = {
            ".kk.", ".kAk", ".kak", ".kak", ".kak", ".kak", "kkek", "knnk", "knnk", "knnk", "kkkk",
        } },
    },
}
M.weapons.shotgun = { -- recortada: dos caños paralelos
    colors = STEEL,
    parts = {
        { x = 23, y = 36, group = "arm", arm = "down", rows = {
            "knnk..", "knnk..", "kkkkkk", "kaakak", "kaakak", "kaakak", "kaakak", "kAAkAk", "kkkkkk",
        } },
        { x = 28, y = 26, group = "arm", arm = "aim", rows = {
            "............", "kkkkkkkkkkkk", "knnkeaaaaaaA", "kkkkkkkkkkkk", "knnkeaaaaaaA", "kkkkkkkkkkkk",
            ".....knk....", ".....knk....",
        } },
        { x = 31, y = 20, group = "arm", arm = "load", rows = {
            ".kkkk.", "kaakak", "kaakak", "kaakak", "kaakak", "kaakak", "kaakak", "kkkkkk", "knnk..", "knnk..", "kkk...",
        } },
        { x = 30, y = 8, group = "arm", arm = "raise", rows = {
            ".kkkk.", "kaakak", "kaakak", "kaakak", "kaakak", "kkkkkk", "knnk..", "knnk..", "kkk...",
        } },
    },
}
M.weapons.gatling = { -- trilladora: haz de cañones grueso
    colors = STEEL,
    parts = {
        { x = 23, y = 37, group = "arm", arm = "down", rows = {
            ".knnk.", ".knnk.", "kkkkkk", "kaAeak", "kaAeak", "kaAeak", "kaAeak", "kkkkkk",
        } },
        { x = 26, y = 26, group = "arm", arm = "aim", rows = {
            "..............", "kkkkkkkkkkkkkk", "kaAkeaaaaaaaaA", "kkkkkkkkkkkkkk", "kaAkeaaaaaaaaA", "kkkkkkkkkkkkkk",
            ".......knk....", ".......knk....",
        } },
        { x = 30, y = 20, group = "arm", arm = "load", rows = {
            ".kkkkk.", "kaAeaAk", "kaAeaAk", "kaAeaAk", "kaAeaAk", "kaAeaAk", "kaAeaAk", "kkkkkkk", "knnnnk.", "knnnnk.", "kkkkkk.",
        } },
        { x = 29, y = 8, group = "arm", arm = "raise", rows = {
            ".kkkkk.", "kaAeaAk", "kaAeaAk", "kaAeaAk", "kaAeaAk", "kkkkkkk", "knnnnk.", "knnnnk.", "kkkkkk.",
        } },
    },
}

-- Id de pistolero con el arma en la mano: el id sin más si es el revólver (o no hay arma); si no,
-- una definición con la capa weapon cambiada. Solo presentación (R4.1).
function M.armed(id, weapon_id)
    local def = M.figures[id]
    if not def or not weapon_id or weapon_id == "revolver" then return id end
    local t = {}
    for k, v in pairs(def) do t[k] = v end
    t.weapon = weapon_id
    return t
end

-- Pistoleros: una pieza de cada capa. Mismos id que src/data/characters.lua y rivals.lua.
local function fig(id) -- cada pistolero con su ropa, cara y sombrero del mismo nombre
    return { body = "base", outfit = id, face = id, hat = id, weapon = "revolver" }
end
M.figures = {}
for _, id in ipairs({ "chico", "tahur", "viuda", "juana", "predicador", "forastero", "cuatrero",
    "buscador", "maton", "cazador", "coronel", "juez" }) do
    M.figures[id] = fig(id)
end
-- Los rivales de la Spec 009 reutilizan por ahora las siluetas existentes indicadas en sus datos.
local Rivals = require("src.data.rivals")
for _, id in ipairs(Rivals.order) do
    M.figures[id] = M.figures[Rivals[id].figure]
end

-- Catálogo de cada capa.
M.catalog = { body = M.bodies, outfit = M.outfits, face = M.faces, hat = M.hats, weapon = M.weapons }

return M
