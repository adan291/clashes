-- Personajes jugables. Números provisionales.
-- bandolier: cartuchera inicial (balas que posee). bullets: carga inicial, recámaras 1 a 6;
-- false = vacía; debe salir de la cartuchera. Las cargas iniciales llenan el tambor y dejan
-- 1 bala de reserva (R5, DISENO.md). trait: gancho explícito en src/rules/duel.lua.
-- trait_text es para la presentación.
return {
    -- Selección: dos chicos y dos chicas (D-074). El Predicador queda bloqueado (locked) hasta que
    -- se decida cómo se desbloquea; sigue en la simulación.
    order = { "chico", "tahur", "viuda", "juana" },
    locked = { "predicador" },
    sim_order = { "chico", "tahur", "viuda", "juana", "predicador" }, -- simulación (R9.2)
    chico = {
        id = "chico",
        name = "El Chico",
        hp = 10,
        bandolier = { "plomo", "plomo", "plomo", "plomo", "rebote", "fogueo", "fogueo" },
        bullets = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" },
        trait = "double_first_slot",
        trait_text = "La recámara 1 dispara dos veces seguidas",
    },
    tahur = {
        id = "tahur",
        name = "El Tahúr",
        hp = 11, -- D-052: 10 -> 11 (R7, el más débil con el bot)
        bandolier = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble", "rebote" },
        bullets = { "plomo", "fogueo", "doble", "plomo", "rebote", "plomo" },
        trait = "choose_spin",
        trait_text = "En cada giro elige entre dos resultados",
    },
    -- La Viuda y El Predicador (Spec 003, R7).
    viuda = {
        id = "viuda",
        name = "La Viuda",
        hp = 9,
        bandolier = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "fuego", "punta_hueca" },
        bullets = { "plomo", "fuego", "plomo", "punta_hueca", "fogueo", "plomo" },
        trait = "free_forced_reload",
        trait_text = "Su recarga obligatoria no le cuesta el turno; no recarga por voluntad",
    },
    predicador = {
        id = "predicador",
        name = "El Predicador",
        hp = 9,
        bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble" },
        bullets = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble" },
        trait = "chain_bonus",
        chain_bonus = 1, -- +N al repetir la bala del disparo anterior (provisional)
        trait_text = "Repetir la bala del disparo anterior le suma +1",
    },
    -- Juana Desastre (D-074): Plomo y Fogueo hacen las dos cosas. Números provisionales.
    juana = {
        id = "juana",
        name = "Juana Desastre",
        hp = 9,
        bandolier = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "fogueo", "rebote" },
        bullets = { "plomo", "fogueo", "plomo", "rebote", "fogueo", "plomo" },
        trait = "cross_rounds",
        cross_shield = 1, -- su Plomo también le da este escudo
        cross_damage = 1, -- su Fogueo también hace este daño al rival
        trait_text = "Su Plomo también da 1 de escudo y su Fogueo también hace 1 de daño",
    },
}
