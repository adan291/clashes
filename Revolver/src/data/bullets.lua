-- Balas. Números de balance provisionales: se ajustan aquí, no en las reglas.
-- name es para la presentación. letter y color están reservados: hoy no los lee nadie (M6 de
-- la auditoría, Spec 008 tarea 6); las balas se dibujan con sprites y la paleta.
--
-- effects: lo que hace la bala, en orden. Cada efecto es { kind = "...", números }. Los efectos que
-- existen y sus campos están en src/rules/effects.lua (catálogo cerrado, Spec 014 R5.2); el momento
-- en que actúa cada uno lo fija el catálogo, no este archivo.
--   damage     amount de daño. hits = impactos; no_shield = daño si el rival no tiene escudo;
--              per_shot y max_bonus = +per_shot por cada impacto propio desde la última recarga (de
--              cualquier bala de daño; la Doble cuenta 2), hasta max_bonus (Spec 016 R5);
--              volley_hits = impactos en un disparo de 2 o más recámaras.
--   shield     amount de escudo propio.
--   next_bonus el siguiente disparo con daño suma amount.
--   burn       quema turns turnos (se suman hasta max), amount de daño por turno.
--   fuse       mecha: amount de daño a los turns turnos; como mucho max encendidas.
--   dodge      anula el siguiente daño que recibas en el duelo (uno, no se acumula; D-048).
--   heal       cura amount.
--   lasso      el siguiente disparo del rival es clic.
--   free_reload_if_last  si no queda bala viva por delante, la siguiente recarga no cuesta el turno.
--              keep_shots (1 = sí; los campos de efecto son números) = esa recarga gratis no pone a 0 los disparos que cuenta la Plata (Cuenta larga).
--   burn_if_volley_hits  si todas las recámaras de su disparo (2 o más) hacen daño, quema turns turnos.
--   refund_spin          si sale en el disparo que sigue a tu giro, devuelve amount giros.
--
-- rarity: rareza de la bala en las ofertas (id de src/data/rarities.lua; Spec 014 R4.3). Plomo y
-- Fogueo no salen en ofertas y no la llevan.
return {
    plomo = { name = "Plomo", letter = "P", color = { 0.75, 0.75, 0.78 },
        effects = { { kind = "damage", amount = 3 } } }, -- Spec 016 R1: 3 (hoy 4 -> 3; D-180)
    fogueo = { name = "Fogueo", letter = "F", color = { 0.35, 0.6, 0.95 },
        effects = { { kind = "shield", amount = 6 } } },
    rebote = { name = "Rebote", rarity = "comun", letter = "R", color = { 0.4, 0.85, 0.5 },
        effects = { { kind = "damage", amount = 2 }, { kind = "next_bonus", amount = 2 } } },
    doble = { name = "Doble", rarity = "comun", letter = "D", color = { 0.95, 0.8, 0.3 },
        effects = { { kind = "damage", amount = 2, hits = 2 } } },
    fuego = { name = "Fuego", rarity = "comun", letter = "U", color = { 0.95, 0.45, 0.2 },
        effects = { { kind = "damage", amount = 2 }, { kind = "burn", turns = 3, amount = 2, max = 4 } } }, -- max: D-152
    dinamita = { name = "Dinamita", rarity = "legendaria", letter = "N", color = { 0.85, 0.2, 0.25 },
        -- amount: Spec 016 tarea 14 (D-194): 8 -> 6 (R3.9, como mucho 2 veces el Plomo; con 5 se hunde el final de la curva)
        effects = { { kind = "fuse", turns = 2, amount = 6, max = 2 } } }, -- max: Spec 009 R6.1
    punta_hueca = { name = "Punta hueca", rarity = "rara", letter = "H", color = { 0.7, 0.45, 0.85 },
        effects = { { kind = "damage", amount = 2, no_shield = 6 } } },
    plata = { name = "Plata", rarity = "poco_comun", letter = "A", color = { 0.9, 0.92, 1.0 },
        effects = { { kind = "damage", amount = 2, per_shot = 1, max_bonus = 4 } } }, -- Spec 016 R5 (D-184): +1 por disparo desde la recarga, tope +4
    esquiva = { name = "Esquiva", rarity = "comun", letter = "E", color = { 0.85, 0.85, 0.6 },
        effects = { { kind = "dodge" } } },
    whisky = { name = "Whisky", rarity = "comun", letter = "W", color = { 0.75, 0.5, 0.2 },
        effects = { { kind = "heal", amount = 4 } } },
    lazo = { name = "Lazo", rarity = "poco_comun", letter = "L", color = { 0.6, 0.45, 0.3 },
        effects = { { kind = "damage", amount = 2 }, { kind = "lasso" } } },
    -- Balas de arma (Spec 012 R5, D-130): solo salen en las recompensas de su arma (weapon_pool),
    -- pero las reglas las resuelven igual en cualquier tambor.
    postas = { name = "Postas", rarity = "rara", letter = "S", color = { 0.55, 0.5, 0.45 },
        effects = { { kind = "damage", amount = 2, volley_hits = 2 } } },
    cierre = { name = "Cierre", rarity = "rara", letter = "C", color = { 0.5, 0.6, 0.7 },
        -- Spec 016 R6 (D-185): 1 de daño; keep_shots = Cuenta larga, su recarga gratis no reinicia la cuenta de la Plata.
        effects = { { kind = "damage", amount = 1 }, { kind = "free_reload_if_last", keep_shots = 1 } } },
    metralla = { name = "Metralla", rarity = "rara", letter = "M", color = { 0.6, 0.55, 0.35 },
        effects = { { kind = "damage", amount = 2 }, { kind = "burn_if_volley_hits", turns = 2, amount = 2 } } },
    trebol = { name = "Trébol", rarity = "rara", letter = "T", color = { 0.35, 0.7, 0.4 },
        effects = { { kind = "damage", amount = 4 }, { kind = "refund_spin", amount = 1 } } },
}
