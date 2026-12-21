-- Paleta de cartel de "Se busca": papel envejecido, tinta parda, sello rojo, latón y acero.
-- Todas las pantallas sacan sus colores de aquí (R5.2). Valores 0-1 para love.graphics.setColor.
local M = {
    -- cartel
    papel = { 0.91, 0.82, 0.62 },
    papel_claro = { 0.98, 0.93, 0.78 },
    papel_osc = { 0.78, 0.65, 0.45 },
    papel_quemado = { 0.58, 0.43, 0.27 },
    tinta = { 0.17, 0.11, 0.07 },
    tinta_suave = { 0.38, 0.27, 0.17 },
    sello = { 0.68, 0.15, 0.12 },
    sello_claro = { 0.87, 0.34, 0.22 },
    sello_osc = { 0.45, 0.13, 0.09 }, -- rojo apagado: el eje de la Trilladora en el turno caliente
    brasa = { 0.78, 0.30, 0.16 },
    sombra = { 0.08, 0.05, 0.04 },
    cura = { 0.36, 0.62, 0.30 }, -- salud recuperada entre duelos
    -- fondo de madera
    madera = { 0.33, 0.20, 0.11 },
    madera_osc = { 0.20, 0.12, 0.07 },
    -- metales del revólver y los cartuchos
    laton = { 0.78, 0.58, 0.24 },
    laton_claro = { 0.96, 0.82, 0.45 },
    laton_osc = { 0.50, 0.34, 0.13 },
    acero = { 0.46, 0.47, 0.50 },
    acero_claro = { 0.72, 0.73, 0.74 },
    acero_osc = { 0.25, 0.25, 0.28 },
    barril = { 0.55, 0.30, 0.12 }, -- Barril de Juana (Spec 016 R7.6)
    plata = { 0.88, 0.91, 0.98 }, -- acabado plata del arma (aspecto weapon_plata)
    -- marco y nombre de cada rareza de bala (Spec 014 R4.7): una por id de src/data/rarities.lua
    rareza_comun = { 0.42, 0.37, 0.32 },
    rareza_poco_comun = { 0.22, 0.52, 0.26 },
    rareza_rara = { 0.18, 0.38, 0.76 },
    rareza_legendaria = { 0.88, 0.48, 0.04 },
    -- pistoleros (Spec 006): piel y telas
    piel = { 0.87, 0.64, 0.46 },
    piel_osc = { 0.66, 0.43, 0.29 },
    tela_azul = { 0.38, 0.49, 0.64 },
    tela_azul_osc = { 0.23, 0.29, 0.43 },
    tela_negra = { 0.24, 0.22, 0.25 },
    tela_negra_claro = { 0.40, 0.37, 0.42 },
    tela_verde = { 0.40, 0.50, 0.31 },
    tela_verde_osc = { 0.25, 0.33, 0.20 },
    tela_vino = { 0.50, 0.18, 0.24 },
    tela_vino_osc = { 0.32, 0.11, 0.16 },
    canas = { 0.88, 0.87, 0.84 },
    -- destellos
    fogonazo = { 1.00, 0.84, 0.30 },
    blanco = { 1.00, 1.00, 1.00 },
    -- bandas de la ventana fuera del lienzo
    negro = { 0.00, 0.00, 0.00 },
}

-- Fondo de los combates (Spec 015 R10): colores apagados y cercanos al papel para que la tinta se
-- lea encima. src/data/backdrops.lua los nombra; tests/test_fondo.lua vigila que no se alejen.
M.fondo = {
    -- pueblo
    cielo_alto = { 0.76, 0.82, 0.79 },
    cielo_medio = { 0.82, 0.86, 0.80 },
    cielo_bajo = { 0.90, 0.88, 0.76 },
    nube = { 0.94, 0.93, 0.86 },
    polvo = { 0.88, 0.80, 0.62 },
    casa = { 0.66, 0.54, 0.41 },
    casa_osc = { 0.55, 0.44, 0.34 },
    tierra_pueblo = { 0.80, 0.68, 0.48 },
    -- desierto
    arena_alto = { 0.92, 0.80, 0.60 },
    arena_medio = { 0.94, 0.84, 0.66 },
    arena_bajo = { 0.95, 0.88, 0.72 },
    mesa = { 0.76, 0.52, 0.36 },
    mesa_osc = { 0.68, 0.45, 0.32 },
    cactus = { 0.50, 0.58, 0.38 },
    tierra_desierto = { 0.84, 0.70, 0.48 },
    -- vía del tren al atardecer
    ocaso_alto = { 0.86, 0.66, 0.54 },
    ocaso_medio = { 0.90, 0.70, 0.50 },
    ocaso_bajo = { 0.94, 0.80, 0.58 },
    sol_ocaso = { 0.96, 0.84, 0.56 },
    poste = { 0.47, 0.37, 0.30 },
    grava = { 0.80, 0.70, 0.56 },
    durmiente = { 0.68, 0.56, 0.44 },
    riel = { 0.58, 0.56, 0.57 },
    -- jefes: cielo rojo
    rojo_alto = { 0.88, 0.63, 0.53 },
    rojo_medio = { 0.91, 0.71, 0.57 },
    rojo_bajo = { 0.94, 0.79, 0.61 },
    sol_rojo = { 0.94, 0.76, 0.52 },
    monte = { 0.64, 0.47, 0.39 },
    tierra_jefe = { 0.78, 0.60, 0.48 },
    -- franja bajo los tambores y velo de cada condición
    franja = { 0.30, 0.22, 0.15 },
    velo_tormenta = { 0.58, 0.61, 0.66 },
    velo_emboscada = { 0.62, 0.52, 0.60 },
    velo_mediodia = { 1.00, 0.97, 0.80 },
}
-- Un color por bala (punta del cartucho y culote en el tambor).
M.bala = {
    plomo = { 0.56, 0.57, 0.60 },
    fogueo = { 0.30, 0.52, 0.86 },
    rebote = { 0.33, 0.70, 0.36 },
    doble = { 0.95, 0.75, 0.20 },
    fuego = { 0.95, 0.47, 0.15 },
    dinamita = { 0.80, 0.16, 0.20 },
    punta_hueca = { 0.62, 0.38, 0.80 },
    plata = { 0.88, 0.91, 0.98 },
    esquiva = { 0.20, 0.72, 0.70 },
    whisky = { 0.62, 0.36, 0.12 },
    lazo = { 0.82, 0.68, 0.40 },
    -- balas de arma (Spec 012 R5), provisionales hasta la tarea 13
    postas = { 0.40, 0.36, 0.33 },
    cierre = { 0.42, 0.56, 0.72 },
    metralla = { 0.58, 0.52, 0.28 },
    trebol = { 0.16, 0.50, 0.30 },
}

return M
