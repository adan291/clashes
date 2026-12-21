-- Personajes jugables. Números provisionales.
-- bandolier: cartuchera inicial (balas que posee). bullets: carga inicial, recámaras 1 a 6;
-- false = vacía; debe salir de la cartuchera. Las cargas iniciales llenan el tambor y dejan
-- 1 bala de reserva (R5, DISENO.md). trait: regla propia, { kind = "...", números } (Spec 014 R5.3);
-- cada kind y sus números están explicados en src/rules/traits.lua. trait_text es para la presentación.
return {
    -- Selección: dos chicos y dos chicas (D-074). El Predicador queda bloqueado (locked) hasta que
    -- se decida cómo se desbloquea; sigue en la simulación.
    order = { "chico", "tahur", "viuda", "juana" },
    locked = { "predicador" },
    sim_order = { "chico", "tahur", "viuda", "juana", "predicador" }, -- simulación (R9.2)
    chico = {
        id = "chico",
        name = "El Chico",
        hp = 36, -- Spec 016 R9: 40 -> 36 (con 40 pasaba el jefe 1 el 77 %; con 34 el duelo 2 baja al 74 %)
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        trait = { kind = "double_first_slot", slot = 1 }, -- recámara que dispara dos veces
        trait_text = "La recámara 1 dispara dos veces seguidas",
    },
    tahur = {
        id = "tahur",
        name = "El Tahúr",
        hp = 42, -- D-052: 10 -> 11 (R7, el más débil con el bot); Spec 014 R2.1: x2
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        -- options: resultados entre los que elige. no_spin: con un arma sin giro (Recortada,
        -- Carabina, Trilladora), el Corte (Spec 015 R4.2, D-168); per_reload: usos por recarga
        -- (provisional, se mide).
        trait = { kind = "choose_spin", options = 2, no_spin = { kind = "cut", per_reload = 1 } },
        trait_text = "En cada giro elige entre dos resultados",
    },
    -- La Viuda y El Predicador (Spec 003, R7).
    viuda = {
        id = "viuda",
        name = "La Viuda",
        hp = 36, -- Spec 015 tarea 17 (D-177): 38 -> 34. Spec 016 R9: 34 -> 36, por el duelo 2 con el Plomo a 3 y la Trilladora
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        -- at (Spec 012 R1): recarga obligatoria con esta cantidad de balas vivas o menos (tope
        -- capacidad - 2 del arma; con la Recortada queda en 0). Medido en la tarea 2: con 2 se pasa
        -- (duelo 1 94,6 %); la reserva (hp 22 con 0) rompe la curva. Tarea 15 (D-140): se queda en 1,
        -- sin reserva. hold (Spec 015 R5.2, D-169): su recarga gratis cierra sin girar y sin gastar
        -- giros; el puntero queda en la recámara 1.
        trait = { kind = "free_forced_reload", at = 1, hold = true },
        trait_text = "Recarga gratis con 1 bala o ninguna, sin girar; nunca por voluntad",
    },
    predicador = {
        id = "predicador",
        name = "El Predicador",
        hp = 36, -- Spec 016 R9: 38 -> 36 (jefe 1 al 66 % con 38)
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        trait = { kind = "chain_bonus", amount = 2 }, -- +N al repetir la bala del disparo anterior (provisional)
        trait_text = "Repetir la bala del disparo anterior le suma +2",
    },
    -- Juana Desastre (D-074): Plomo y Fogueo hacen las dos cosas. Números provisionales.
    juana = {
        id = "juana",
        name = "Juana Desastre",
        hp = 36, -- Spec 016 R9: 38 -> 36, con el Barril (jefe 1 al 72 % con 38)
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        -- Su Plomo también le da este Barril (escudo que dura entre turnos y se pierde al recargar; Spec 016
        -- R7, D-186) y su Fogueo también hace este daño al rival.
        trait = { kind = "cross_rounds", pairs = { plomo = { barrel = 1 }, fogueo = { damage = 1 } } },
        trait_text = "Su Plomo da Barril +1 (escudo hasta recargar); su Fogueo hace 1 de daño más",
    },
}
