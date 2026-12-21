-- Opciones (Spec 007 R2): grupos, rangos y valores por defecto. Provisionales.
-- Tipos: "bool" (sí/no), "int" (min, max, step; fmt para mostrarlo) y "choice" (values, names).
-- El lienzo sigue siendo 640x360: la escala solo decide el tamaño de partida de la ventana (Spec 015 R9).
local M = {}

M.GROUPS = {
    { id = "video", name = "Vídeo" },
    { id = "audio", name = "Audio" },
    { id = "game", name = "Juego" },
    { id = "access", name = "Accesibilidad" },
}

M.list = {
    { id = "fullscreen", group = "video", label = "Pantalla completa", kind = "bool", default = false },
    { id = "scale", group = "video", label = "Escala de la ventana", kind = "int", min = 1, max = 4, step = 1,
        default = 2, fmt = "x%d" },
    { id = "vsync", group = "video", label = "Sincronía vertical", kind = "bool", default = true },
    -- Spec 015 R9.4: "Sí" amplía el lienzo al mayor entero que cabe en la ventana (bandas negras donde
    -- sobre); "No", a la escala libre que cabe, con filtro nearest.
    { id = "pixel_exact", group = "video", label = "Píxel exacto", kind = "bool", default = false },
    -- Spec 015 R9.5: estado de la ventana que se recuerda. No salen en Opciones; los pone
    -- src/ui/screen.lua. win_w = 0 significa "sin tamaño guardado": se usa la escala por defecto.
    { id = "win_w", group = "video", hidden = true, kind = "int", min = 0, max = 16384, step = 1, default = 0 },
    { id = "win_h", group = "video", hidden = true, kind = "int", min = 0, max = 16384, step = 1, default = 0 },
    { id = "win_x", group = "video", hidden = true, kind = "int", min = 0, max = 16384, step = 1, default = 0 },
    { id = "win_y", group = "video", hidden = true, kind = "int", min = 0, max = 16384, step = 1, default = 0 },
    { id = "win_display", group = "video", hidden = true, kind = "int", min = 1, max = 16, step = 1, default = 1 },
    { id = "win_max", group = "video", hidden = true, kind = "bool", default = false },
    { id = "vol_master", group = "audio", label = "Volumen general", kind = "int", min = 0, max = 100,
        step = 10, default = 100, fmt = "%d %%" },
    { id = "vol_music", group = "audio", label = "Música", kind = "int", min = 0, max = 100, step = 10,
        default = 100, fmt = "%d %%" },
    { id = "vol_sfx", group = "audio", label = "Efectos", kind = "int", min = 0, max = 100, step = 10,
        default = 100, fmt = "%d %%" },
    { id = "anim", group = "game", label = "Velocidad de animación", kind = "choice",
        values = { "normal", "fast" }, names = { normal = "Normal", fast = "Rápida" }, default = "normal" },
    { id = "shake", group = "game", label = "Sacudida de pantalla", kind = "int", min = 0, max = 100, step = 25,
        default = 100, fmt = "%d %%" },
    { id = "hints", group = "game", label = "Ayudas en pantalla", kind = "bool", default = true },
    { id = "low_flash", group = "access", label = "Reducir destellos", kind = "bool", default = false },
}

M.by_id = {}
for _, o in ipairs(M.list) do M.by_id[o.id] = o end
-- Los de estado de ventana (Settings.apply los conserva al cambiar otra opción).
M.window_ids = { "win_w", "win_h", "win_x", "win_y", "win_display", "win_max" }
-- Tecla de pantalla completa (R9.3): en cualquier pantalla; ninguna tecla de M.keys la usa.
M.fullscreen_key = "f11"

-- Multiplicador del tiempo de la animación del duelo por velocidad.
M.anim_speed = { normal = 1, fast = 1.75 }

-- Con "Reducir destellos", intensidad de los destellos que quedan (0 a 1).
M.low_flash_alpha = 0.3

-- Nombre del jugador (R5): longitud en caracteres; letras (también con tilde, ü y ñ), números y
-- espacios. Los espacios de los extremos se quitan y los repetidos se dejan en uno.
M.name = { min = 3, max = 16 }

-- Lista de teclas (solo consulta, R2.4): { dónde, teclas, qué hace }.
M.keys = {
    { "Calle", "Izquierda / Derecha", "elegir saloon" },
    { "Calle", "Intro, Espacio, clic", "entrar" },
    { "Calle", "O / A / C / S", "opciones, aspectos, créditos, salir" },
    { "Carga", "1 a 9, clic", "elegir bala y recámara" },
    { "Carga", "Retroceso", "vaciar la recámara" },
    { "Carga", "Espacio o Intro", "cerrar y girar" },
    { "Duelo", "Espacio", "disparar" },
    { "Duelo", "Espacio / D / F", "caño izquierdo / derecho / ambos" },
    { "Duelo", "G / R", "girar / recargar" },
    { "Duelo", "1 / 2", "elegir giro (El Tahúr)" },
    { "Duelo", "C", "corte (El Tahúr)" }, -- Spec 015 R4.2: arma sin giro
    { "Siempre", "M / N", "sin música / efectos" },
    { "Siempre", "F11", "pantalla completa" }, -- Spec 015 R9.3
    -- Esc pregunta antes de salir del juego o de abandonar una partida (Spec 008 R2).
    { "Siempre", "Esc", "abandonar o volver" },
}

return M
