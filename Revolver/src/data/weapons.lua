-- Armas: parámetros del tambor que leen las reglas (R8; Spec 006 R3). Números provisionales.
-- Las reglas leen estos campos, nunca el id del arma. Un campo que falta vale su valor por defecto.
--   capacity         recámaras del tambor
--   spin_on_start    el tambor gira solo al empezar el duelo
--   spin_on_reload   el tambor gira solo tras recargar; si no, el puntero vuelve a la recámara 1
--   voluntary_spins  giros que el jugador puede gastar por duelo
--   hold_spin_cost   (nil) giros que cuesta cerrar la recarga sin girar (Spec 012 R4.1); solo en
--                    armas con spin_on_reload; sin él no se puede
--   reload_turns     turnos que cuesta recargar (el turno de recargar y los siguientes en que el
--                    otro lado dispara sin que el recargador actúe)
--   circular         (true) tras la última recámara el puntero vuelve a la primera; si es false,
--                    pasa de la última y sin balas por delante la recarga es obligatoria
--   shots_per_fire   (1) recámaras que resuelve cada disparo, seguidas
--   can_fire_all     (false) el jugador puede disparar 1 hasta todas las recámaras que le quedan
--                    por delante en un mismo disparo (player_fire(n)); el rival dispara shots_per_fire
--   independent_barrels (false) los caños no siguen el puntero: el jugador puede disparar cualquiera
--                    que siga cargado, y ambos se resuelven en el orden de carga
--   max_hp_mod       (0) suma a la salud máxima del jugador en la partida (negativo = menos)
--   layout           "circle" | "row": cómo se dibuja el tambor (solo presentación)
--   unlock_streak    mejor racha necesaria para desbloquearla (0 = desde el principio)
--   name, pro, con   textos de la selección (solo presentación): nombre, ventaja e inconveniente
local M = {}

M.revolver = {
    capacity = 6,
    spin_on_start = true,
    spin_on_reload = true,
    voluntary_spins = 2,
    hold_spin_cost = 1,
    reload_turns = 1,
    circular = true,
    shots_per_fire = 1,
    can_fire_all = false,
    max_hp_mod = 0,
    layout = "circle",
    unlock_streak = 0,
    name = "Revólver",
    pro = "Equilibrado: 6 recámaras, 2 giros y recarga de 1 turno.",
    con = "Ninguno en especial.",
}

-- Recortada: dos caños independientes. Se dispara uno o los dos; una bala cargada nunca queda
-- detrás del puntero. El orden de los dos al disparar sale de la carga (izquierdo, derecho).
M.shotgun = {
    capacity = 2,
    spin_on_start = false,
    spin_on_reload = false,
    voluntary_spins = 0,
    reload_turns = 1,
    circular = false,
    shots_per_fire = 1,
    can_fire_all = true,
    independent_barrels = true,
    max_hp_mod = -2,
    layout = "row",
    unlock_streak = 3,
    name = "Recortada",
    pro = "Dos caños: eliges uno o descargas ambos en el orden de carga.",
    con = "Solo 2 balas y 2 de salud menos.",
}

-- Carabina: 8 recámaras en fila que no giran ni vuelven al principio.
M.carbine = {
    capacity = 8,
    spin_on_start = false,
    spin_on_reload = false,
    voluntary_spins = 0,
    reload_turns = 1,
    circular = false,
    shots_per_fire = 1,
    can_fire_all = false,
    max_hp_mod = 0,
    layout = "row",
    unlock_streak = 6,
    name = "Carabina",
    pro = "8 recámaras en fila que no giran: tú mandas en el orden.",
    con = "No vuelve a la primera: al llegar al final hay que recargar.",
}

-- Trilladora: 9 recámaras (3 ráfagas), 3 por disparo, recarga de 3 turnos (D-103) y -9 de salud máxima
-- (D-140; antes -2).
M.gatling = {
    capacity = 9,
    spin_on_start = false,
    spin_on_reload = false,
    voluntary_spins = 0,
    reload_turns = 3,
    circular = true,
    shots_per_fire = 3,
    can_fire_all = false,
    max_hp_mod = -9,
    layout = "circle",
    unlock_streak = 10,
    name = "Trilladora",
    pro = "9 recámaras y cada disparo resuelve 3 balas seguidas.",
    con = "Recargar cuesta 3 turnos, no gira y tienes 9 de salud menos.",
}

M.default = "revolver"
M.order = { "revolver", "shotgun", "carbine", "gatling" } -- selección y simulación

return M
