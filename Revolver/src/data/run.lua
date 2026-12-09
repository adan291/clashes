-- Balance de la partida. Provisional.
return {
    -- Balas que pueden salir de recompensa (DISENO.md).
    reward_pool = { "rebote", "doble", "fuego", "dinamita", "punta_hueca", "plata" },
    reward_count = 3,
    -- Salud que se recupera al ganar un duelo, sin pasar del máximo (D-014).
    heal_between_duels = 4,
    -- Balas que caben en la cartuchera (DISENO.md, hito 2).
    bandolier_max = 10,
}
