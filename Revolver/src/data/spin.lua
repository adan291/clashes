-- Giro de ruleta del tambor (presentación, no balance). Lo usa src/ui/anim.lua.
-- dur: segundos que tarda en parar. laps: vueltas completas además de llegar a la recámara.
-- La recámara final la deciden siempre las reglas (evento "spin"); esto solo cambia cómo se ve.
local M = {
    start = { dur = 1.0, laps = 1 },      -- giro automático al empezar el duelo
    voluntary = { dur = 1.3, laps = 2 },  -- giro pedido por el jugador
    chosen = { dur = 0.9, laps = 1 },     -- El Tahúr: el tambor rueda hasta la opción elegida
    -- Curva de frenado: posición = 1 - (1 - t)^ease_power. Arranca con velocidad
    -- ease_power veces la media y llega a cero al parar.
    ease_power = 3,
    -- El puntero salta al pasar cada recámara y se asienta a esta velocidad (por segundo).
    kick_decay = 14,
}

return M
