-- Fondos de los combates (Spec 015 R10): solo presentación; las reglas no lo leen. src/ui/backdrop.lua
-- los dibuja con rectángulos. Los colores son nombres de Palette.fondo (src/data/palette.lua).
-- Qué fondo lleva cada rival lo dicen src/data/rivals.lua (backdrop de cada tramo y de los jefes).
-- Coordenadas del lienzo de 640x360. La franja del fondo va entre la línea de salud y los botones:
-- area; horizon es el suelo donde pisan los pistoleros. El centro (x 226 a 414) se deja libre de siluetas
-- (el texto del turno y la ayuda están ahí), y los tambores quedan sobre una franja más oscura.
local M = {
    area = { x = 14, y = 68, w = 608, h = 168 },
    horizon = 216,
    default = "pueblo",
    list = { "pueblo", "desierto", "tren", "jefe" },
    -- Franja más oscura detrás de cada tambor (x, ancho) y su altura; color y opacidad.
    strips = { { x = 14, w = 142 }, { x = 484, w = 138 } },
    strip_y = 84, strip_h = 140, strip_color = "franja", strip_alpha = 0.2,
    -- Velo de cada condición del duelo (las que existan en src/data/run.lua): color y opacidad.
    veils = {
        tormenta = { color = "velo_tormenta", alpha = 0.25 },
        emboscada = { color = "velo_emboscada", alpha = 0.22 },
        mediodia = { color = "velo_mediodia", alpha = 0.30 },
    },
}
-- Bandas del cielo: arriba, medio y bajo (de arriba abajo, 40, 48 y el resto hasta el horizonte).
M.sky_cuts = { 40, 88 }
-- Nubes y polvo. rects: { dx, dy, w, h } sueltos relativos a la esquina; speed en píxeles por segundo
-- (0 con "Reducir destellos"); x0 es la posición de partida dentro del recorrido.
local function cloud(x0, y, speed, color, alpha)
    return { x0 = x0, y = y, speed = speed, color = color, alpha = alpha or 1,
        rects = { { 0, 3, 44, 5 }, { 10, 0, 24, 3 } } }
end
local function dust(x0, y, speed, color, alpha)
    return { x0 = x0, y = y, speed = speed, color = color, alpha = alpha or 1,
        rects = { { 0, 0, 6, 1 }, { 3, 2, 4, 1 } } }
end
M.pueblo = {
    sky = { "cielo_alto", "cielo_medio", "cielo_bajo" }, ground = "tierra_pueblo",
    layers = {
        { shape = "casa", x = 18, w = 40, h = 52, color = "casa" }, { shape = "casa", x = 62, w = 34, h = 40, color = "casa" },
        { shape = "casa", x = 100, w = 44, h = 60, color = "casa" }, { shape = "casa", x = 498, w = 44, h = 56, color = "casa" },
        { shape = "casa", x = 546, w = 34, h = 42, color = "casa" }, { shape = "casa", x = 578, w = 40, h = 50, color = "casa" },
    },
    motion = { cloud(40, 76, 3, "nube"), cloud(380, 100, 2, "nube"), dust(60, 206, 9, "polvo", 0.9),
        dust(300, 210, 7, "polvo", 0.9), dust(520, 207, 8, "polvo", 0.9) },
}
M.desierto = {
    sky = { "arena_alto", "arena_medio", "arena_bajo" }, ground = "tierra_desierto",
    layers = {
        { shape = "mesa", x = 18, w = 96, h = 44, color = "mesa", top = "mesa_osc" },
        { shape = "mesa", x = 118, w = 60, h = 30, color = "mesa", top = "mesa_osc" },
        { shape = "mesa", x = 470, w = 110, h = 52, color = "mesa", top = "mesa_osc" },
        { shape = "mesa", x = 562, w = 56, h = 30, color = "mesa", top = "mesa_osc" },
        { shape = "cactus", x = 44, h = 40, color = "cactus" }, { shape = "cactus", x = 150, h = 26, color = "cactus" },
        { shape = "cactus", x = 236, h = 18, color = "cactus" }, { shape = "cactus", x = 400, h = 20, color = "cactus" },
        { shape = "cactus", x = 520, h = 34, color = "cactus" }, { shape = "cactus", x = 600, h = 42, color = "cactus" },
    },
    motion = { cloud(120, 80, 2, "nube", 0.7), cloud(430, 98, 3, "nube", 0.7), dust(200, 208, 8, "polvo", 0.9),
        dust(470, 210, 10, "polvo", 0.9) },
}
M.tren = {
    sky = { "ocaso_alto", "ocaso_medio", "ocaso_bajo" }, ground = "grava",
    layers = {
        { shape = "sol", cx = 320, cy = 212, r = 20, color = "sol_ocaso" },
        { shape = "poste", x = 34, h = 50, color = "poste" }, { shape = "poste", x = 110, h = 44, color = "poste" },
        { shape = "poste", x = 520, h = 44, color = "poste" }, { shape = "poste", x = 596, h = 50, color = "poste" },
    },
    ground_layers = { { shape = "via", sleeper = "durmiente", rail = "riel" } },
    motion = { cloud(70, 78, 2, "nube", 0.5), cloud(400, 102, 3, "nube", 0.5) },
}
M.jefe = {
    sky = { "rojo_alto", "rojo_medio", "rojo_bajo" }, ground = "tierra_jefe",
    layers = {
        { shape = "sol", cx = 320, cy = 210, r = 24, color = "sol_rojo" },
        { shape = "monte", x = 14, w = 22, color = "monte",
            heights = { 44, 58, 36, 62, 48, 30, 20, 12, 8, 6, 8, 6, 8, 6, 8, 6, 8, 6, 8, 12, 24, 46, 60, 38, 56, 42, 50, 34 } },
    },
    motion = { cloud(90, 78, 2, "sol_rojo", 0.4), cloud(420, 100, 2, "sol_rojo", 0.4) },
}
return M
