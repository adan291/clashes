-- Números de balance de las balas. Provisionales: se ajustan aquí, no en las reglas.
-- name es para la presentación. letter y color están reservados: hoy no los lee nadie (M6 de
-- la auditoría, Spec 008 tarea 6); las balas se dibujan con sprites y la paleta.
return {
    plomo = { name = "Plomo", letter = "P", color = { 0.75, 0.75, 0.78 }, damage = 2 },
    fogueo = { name = "Fogueo", letter = "F", color = { 0.35, 0.6, 0.95 }, shield = 3 },
    rebote = { name = "Rebote", letter = "R", color = { 0.4, 0.85, 0.5 }, damage = 1, next_bonus = 2 },
    doble = { name = "Doble", letter = "D", color = { 0.95, 0.8, 0.3 }, hits = 2, damage = 1 },
    fuego = { name = "Fuego", letter = "U", color = { 0.95, 0.45, 0.2 }, damage = 1, burn_turns = 2, burn_damage = 1, burn_max = 4 }, -- burn_max: tope de turnos al sumar quemaduras (D-152)
    dinamita = { name = "Dinamita", letter = "N", color = { 0.85, 0.2, 0.25 }, fuse_turns = 2, fuse_damage = 5, max_fuses = 2 }, -- max_fuses: mechas activas por tirador (Spec 009 R6.1)
    punta_hueca = { name = "Punta hueca", letter = "H", color = { 0.7, 0.45, 0.85 }, damage = 1, damage_no_shield = 4 },
    plata = { name = "Plata", letter = "A", color = { 0.9, 0.92, 1.0 }, damage = 1, per_empty = 1, max_bonus = 3 }, -- tope D-030
    -- Spec 004 (R5, D-048): sin daño; anula el siguiente daño que recibas en el duelo (uno, no se acumula).
    esquiva = { name = "Esquiva", letter = "E", color = { 0.85, 0.85, 0.6 } },
    whisky = { name = "Whisky", letter = "W", color = { 0.75, 0.5, 0.2 }, heal = 2 },
    -- La siguiente bala del rival se gasta sin efecto (clic).
    lazo = { name = "Lazo", letter = "L", color = { 0.6, 0.45, 0.3 }, damage = 1 },
    -- Balas de arma (Spec 012 R5, D-130): solo salen en las recompensas de su arma (weapon_pool, tarea
    -- 13), pero las reglas las resuelven igual en cualquier tambor.
    -- Postas: en un disparo de 2 o más recámaras, hits_double impactos de damage.
    postas = { name = "Postas", letter = "S", color = { 0.55, 0.5, 0.45 }, damage = 1, hits_double = 3 },
    -- Cierre: si al dispararla no queda bala viva por delante, la siguiente recarga no cuesta el turno.
    cierre = { name = "Cierre", letter = "C", color = { 0.5, 0.6, 0.7 }, damage = 1 },
    -- Metralla: si todas las recámaras de su disparo (2 o más) hacen daño, quema burn_turns turnos.
    metralla = { name = "Metralla", letter = "M", color = { 0.6, 0.55, 0.35 }, damage = 1, burn_turns = 2, burn_damage = 1 },
    -- Trébol: si dispara en el disparo que sigue a un giro voluntario del mismo turno, devuelve
    -- refund_spins giros (sin pasar de los del arma).
    trebol = { name = "Trébol", letter = "T", color = { 0.35, 0.7, 0.4 }, damage = 2, refund_spins = 1 },
}
