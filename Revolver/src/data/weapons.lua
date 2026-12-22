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
--   pve_hp_mod       sustituye max_hp_mod por personaje en El Polvorín (D-219)
--   start_extra      ({}) balas (ids) que se suman a la cartuchera inicial y, en las primeras recámaras
--                    vacías, a la carga inicial (Spec 016 R8.2, D-187)
--   bandolier_max_mod (0) suma al tope de la cartuchera (Balance.bandolier_max) en la partida; con
--                    start_extra evita que el Plomo fijo se coma los huecos (como mucho tantos como balas extra)
--   damage_mod       (0) suma a la base de cada impacto de las balas que hacen daño con este arma,
--                    para quien la lleve, jugador o rival (Spec 014 R2.3); un impacto nunca baja de 1
--                    por él. No toca escudo, curación, quemaduras ni mechas
--   damage_mod_name  nombre del modificador en la previsión y el registro ("-1 punta fina")
--   overheat         (false) calentón (Spec 013 R1.3): tras un disparo, el turno propio siguiente
--                    de quien la lleva es caliente: no dispara; espera o recarga (la recarga usa
--                    ese turno y no cuesta el siguiente)
--   first_turn_free  (false) no le afecta el límite del primer turno (D-167): dispara su ráfaga entera
--   max_fuses        (nil) mechas activas por tirador con este arma; manda sobre el de la Dinamita
--                    (Spec 013 R1.6). Sin él vale el de src/data/bullets.lua
--   lever            (false) palanca (Spec 013 R4.1): una vez por turno el jugador puede saltar la
--                    recámara actual sin dispararla (queda gastada) y el turno sigue
--   layout           "circle" | "row" | "gatling": cómo se dibuja el tambor (solo presentación). "circle" de 6
--                    recámaras es el revólver; "gatling", la corona de 3 grupos (Spec 014 R3)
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
    pve_hp_mod = { juana = 4, tahur = 2, viuda = -2 },
    damage_mod = 0,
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
    first_turn_free = true, -- D-209: descarga los dos caños desde el primer turno (su freno es la recarga obligatoria)
    max_hp_mod = -4,
    pve_hp_mod = { viuda = -12, juana = 2 },
    volley_shield = 1, -- escudo base de Fogueo al descargar ambos caños (D-219)
    damage_mod = 0,
    layout = "row",
    unlock_streak = 3,
    name = "Recortada",
    pro = "Dos caños: eliges uno o descargas ambos en el orden de carga.",
    con = "Solo 2 balas. La salud depende del personaje y el modo.",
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
    lever = true, -- Spec 013 R4 (D-144): hipótesis que se mide
    max_hp_mod = -2,
    pve_hp_mod = { chico = 0, viuda = 0, juana = 2 },
    damage_mod = 0,
    layout = "row",
    unlock_streak = 6,
    name = "Carabina",
    pro = "8 recámaras en fila que no giran: tú mandas en el orden.",
    con = "Al final hay que recargar. La salud depende del personaje y el modo.",
}

-- Trilladora (Spec 013 R1, D-142; Spec 014 R1, D-156): 9 recámaras (3 ráfagas), 3 por disparo, recarga de 1 turno,
-- calentón y 1 mecha a la vez. max_hp_mod -3, medido en la tarea 12 (D-151); -6 con la escala x2 (Spec 014 R2.1).
-- damage_mod -1, punta fina (Spec 014 R2.3, D-157; provisional hasta la medida de la tarea 13).
M.gatling = {
    capacity = 9,
    spin_on_start = false,
    spin_on_reload = false,
    voluntary_spins = 0,
    reload_turns = 1,
    circular = true,
    shots_per_fire = 3,
    can_fire_all = false,
    overheat = true,
    first_turn_free = true, -- D-208: su primer turno dispara la ráfaga entera (el calentón ya es su freno)
    max_fuses = 1,
    max_hp_mod = -6,
    pve_hp_mod = { tahur = -10, juana = -14 },
    damage_mod = -1,
    damage_mod_name = "punta fina",
    -- Spec 016 R8 (D-187): empieza con 3 Plomo más (8 balas en 9 recámaras) y cartuchera de 13. Medido en
    -- la tarea 8 (--sim 300): La Viuda gana el duelo 1 el 76,0 / 73,3 / 52,0 % con 7, 8 y 9 balas, y con el
    -- bot aleatorio su racha media es 0,65 / 1,12 / 1,38. Con 9 llena las 9 recámaras y pierde turnos.
    start_extra = { "plomo", "plomo", "plomo" },
    bandolier_max_mod = 3,
    layout = "gatling",
    unlock_streak = 9, -- Spec 016 tarea 13: era 10
    name = "Trilladora",
    pro = "9 recámaras, 3 balas por disparo; empieza con 8 balas.",
    con = "Calienta: al turno siguiente esperas o recargas. Punta fina: -1 por impacto.",
}

M.default = "revolver"
M.order = { "revolver", "shotgun", "carbine", "gatling" } -- selección y simulación

return M
