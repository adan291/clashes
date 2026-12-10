-- Música: pista de cada pantalla, volumen y fundido. Números provisionales (sin escuchar):
-- la música va por debajo de los efectos (volumen de los efectos = 1).
local M = {}

M.DIR = "assets/music/"

-- Segundos del fundido al cambiar de pista (la que sale baja y la que entra sube a la vez).
M.fade = 1.0

-- Pistas: archivo, volumen (0 a 1) y bucle (por defecto sí). `fade` propio opcional: los remates
-- cortos entran rápido. Las pistas con pico 1,00 (carga, duelo, jefe) van más bajas.
M.tracks = {
    seleccion  = { file = "seleccion.ogg",  volume = 0.35 },
    carga      = { file = "carga.ogg",      volume = 0.25 },
    duelo      = { file = "duelo.mp3",      volume = 0.22 },
    jefe       = { file = "jefe.mp3",       volume = 0.25 },
    recompensa = { file = "recompensa.wav", volume = 0.35 },
    eventos    = { file = "eventos.ogg",    volume = 0.35 },
    -- Reservada (D-066): ninguna pantalla declara music_key = "win"; hoy no suena.
    victoria   = { file = "victoria.wav",   volume = 0.40, loop = false, fade = 0.2 },
    derrota    = { file = "derrota.mp3",    volume = 0.35, loop = false, fade = 0.3 },
}

-- Clave de pantalla -> pista. Cada pantalla declara su clave en `music_key`.
M.screens = {
    select = "seleccion",
    load   = "carga",
    duel   = "duelo",
    boss   = "jefe",
    reward = "recompensa",
    event  = "eventos",
    win    = "victoria", -- reservada, sin uso hoy (D-066)
    lose   = "derrota",
}

-- Teclas de silencio (D-066): M música, N efectos.
M.keys = { music = "m", sfx = "n" }

return M
