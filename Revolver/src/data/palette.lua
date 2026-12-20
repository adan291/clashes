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
