-- Pistoleros por capas (Spec 006, R1). Solo datos: figure.lua los compone.
-- Silueta base de W x H píxeles, mirando a la derecha (el rival se dibuja volteado).
-- Proporciones cabezonas: cabeza de unos 22 píxeles de alto (cráneo bajo el sombrero hasta la
-- barbilla) en 56, unas 2,5 cabezas; sombrero de 34 de ancho sobre una cabeza de 20.
-- Capas en orden fijo (R1.2): body, outfit, face, hat, weapon. Cada pieza del catálogo tiene
-- colors (carácter -> nombre de la paleta; "k" es la tinta común) y parts:
--   { x, y, rows, group = "head"|"torso"|"legs"|"arm", arm = "down"|"aim", face = gesto }
-- Una parte con arm solo se dibuja si la pose usa ese brazo; una con face, solo si el fotograma
-- pone ese gesto (neutral, fire, hit). Las poses mueven grupos enteros por fotograma, así que
-- cualquier sombrero o ropa encaja en cualquier cuerpo.
local M = {}

M.W, M.H = 40, 56
-- Escala del pistolero en el duelo: 56 x 3 = 168, al menos el alto del tambor (81 x 2 = 162).
M.DUEL_SCALE = 3
M.LAYERS = { "body", "outfit", "face", "hat", "weapon" }
M.COMMON = { k = "tinta" }
-- Tinte del fotograma de daño (multiplica los colores).
M.HURT_TINT = { 1, 0.55, 0.5 }

-- Poses: brazo, gesto y fotogramas ({ dur, flash, hurt, face, [grupo] = {dx, dy} }).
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
}

-- Boca del cañón por brazo (para el fogonazo), en píxeles de la silueta.
M.muzzle = { aim = { 40, 29 } }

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
            { x = 11, y = 42, group = "legs", rows = {
                ".kbbbbbbbbbbbbk.",
                ".kbbbbbkkbbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbk..kbbbbk.",
                ".kbbbbbk.kbbbbbk",
                ".kkkkkkk.kkkkkkk",
            } },
            -- brazo caído (x 25-28, y 29-37) y mano
            { x = 24, y = 28, group = "arm", arm = "down", rows = {
                "kkk.", "kbbk", "kbbk", "kbbk", "kbbk", "kbbk", "kbbk", "kbbk", "kbbk",
            } },
            { x = 24, y = 37, group = "arm", arm = "down", rows = { "kppk", "kppk", ".kk." } },
            -- brazo extendido (x 25-33, y 30-33) y mano
            { x = 24, y = 29, group = "arm", arm = "aim", rows = {
                "kkkkkkkkk", "kbbbbbbbb", "kbbbbbbbb", "kkkkkkkkk",
            } },
            { x = 33, y = 29, group = "arm", arm = "aim", rows = { "kk.", "ppk", "ppk", "kk." } },
        },
    },
}

M.outfits = {
    chico = { -- camisa azul, chaleco de cuero, pañuelo rojo, cinturón, vaqueros y botas
        colors = { s = "tela_azul", v = "madera", r = "sello", n = "tinta_suave", h = "laton",
            c = "tela_azul_osc", d = "madera_osc" },
        parts = {
            { x = 11, y = 27, group = "torso", rows = {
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
            } },
            { x = 11, y = 42, group = "legs", rows = {
                ".kcccccccccccck.",
                ".kccccckkccccck.",
                ".kcccck..kcccck.",
                ".kcccck..kcccck.",
                ".kcccck..kcccck.",
                ".kcccck..kcccck.",
                ".kcccck..kcccck.",
                ".kcccck..kcccck.",
                ".kddddk..kddddk.",
                ".kddddk..kddddk.",
                ".kddddk..kddddk.",
                ".kddddk..kddddk.",
                ".kdddddk.kdddddk",
                ".kkkkkkk.kkkkkkk",
            } },
            { x = 24, y = 28, group = "arm", arm = "down", rows = {
                "kkk.", "kssk", "kssk", "kssk", "kssk", "kssk", "kssk", "kssk", "kkkk",
            } },
            { x = 24, y = 29, group = "arm", arm = "aim", rows = {
                "kkkkkkkkk", "kssssssss", "kssssssss", "kkkkkkkkk",
            } },
        },
    },
}

-- Caras: pelo, oreja y sombra del ala siempre; cejas, ojos, nariz y boca según el gesto.
-- Todas las partes en coordenadas de la cabeza (x 10-29).
M.faces = {
    chico = {
        colors = { h = "madera", p = "piel", q = "piel_osc", w = "papel_claro", o = "tinta_suave" },
        parts = {
            { x = 9, y = 11, group = "head", rows = {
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
            -- ceño: cejas bajas hacia el centro, ojos con brillo, boca apretada hacia abajo
            { x = 9, y = 14, group = "head", face = "neutral", rows = {
                "........kk......kk..",
                "..........kk..kk....",
                ".........kw....kw...",
                ".........kk....kk...",
                ".........kk....kk..pk",
                "...................qk",
                "....................",
                "....................",
                ".............kkkk...",
                "............k....k..",
            } },
            -- disparar: cejas más bajas, ojos entornados, dientes apretados
            { x = 9, y = 14, group = "head", face = "fire", rows = {
                "....................",
                "........kk......kk..",
                "..........kk..kk....",
                ".........kk....kk...",
                ".........kk....kk..pk",
                "...................qk",
                "....................",
                "............kkkkkk..",
                "............kwwwwk..",
                "............kkkkkk..",
            } },
            -- daño: cejas de dolor, ojos cerrados (> <) y boca abierta
            { x = 9, y = 14, group = "head", face = "hit", rows = {
                "..........kk..kk....",
                "........kk......kk..",
                ".........k......k...",
                "..........k....k....",
                ".........k......k..pk",
                "...................qk",
                "....................",
                "..............kkk...",
                ".............koook..",
                "..............kkk...",
            } },
        },
    },
}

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
        },
    },
}

-- Pistoleros: una pieza de cada capa. De momento solo El Chico (Spec 006, tarea 2).
M.figures = {
    chico = { body = "base", outfit = "chico", face = "chico", hat = "chico", weapon = "revolver" },
}

-- Catálogo de cada capa.
M.catalog = { body = M.bodies, outfit = M.outfits, face = M.faces, hat = M.hats, weapon = M.weapons }

return M
