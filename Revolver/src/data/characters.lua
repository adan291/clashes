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
        hp = 40,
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
        trait = { kind = "choose_spin", options = 2 }, -- resultados entre los que elige
        trait_text = "En cada giro elige entre dos resultados",
    },
    -- La Viuda y El Predicador (Spec 003, R7).
    viuda = {
        id = "viuda",
        name = "La Viuda",
        hp = 38,
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        -- at (Spec 012 R1): recarga obligatoria con esta cantidad de balas vivas o menos (tope
        -- capacidad - 2 del arma; con la Recortada queda en 0). Medido en la tarea 2: con 2 se pasa
        -- (duelo 1 94,6 %); la reserva (hp 22 con 0) rompe la curva. Tarea 15 (D-140): se queda en 1,
        -- sin reserva.
        trait = { kind = "free_forced_reload", at = 1 },
        trait_text = "Recarga gratis con 1 bala o ninguna; nunca por voluntad",
    },
    predicador = {
        id = "predicador",
        name = "El Predicador",
        hp = 38,
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        trait = { kind = "chain_bonus", amount = 2 }, -- +N al repetir la bala del disparo anterior (provisional)
        trait_text = "Repetir la bala del disparo anterior le suma +2",
    },
    -- Juana Desastre (D-074): Plomo y Fogueo hacen las dos cosas. Números provisionales.
    juana = {
        id = "juana",
        name = "Juana Desastre",
        hp = 38,
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
        bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
        -- Su Plomo también le da este escudo y su Fogueo también hace este daño al rival.
        trait = { kind = "cross_rounds", pairs = { plomo = { shield = 2 }, fogueo = { damage = 2 } } },
        trait_text = "Su Plomo también da 2 de escudo y su Fogueo también hace 2 de daño",
    },
}
