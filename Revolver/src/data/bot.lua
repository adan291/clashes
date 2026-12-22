-- Valoración situacional del bot (Spec 018 R5, D-213). Es heurística del bot de src/rules/bot.lua,
-- no balance del juego: cambiarla no cambia ninguna regla. Las balas se valoran en la misma escala
-- que Bot.VALUE (el Plomo vale 2). Solo la usa el bot del jugador al cargar y al elegir recompensa;
-- el rival no la lee. Con --sim 300 (Spec 018, tarea 8): per_damage 0.5 y max 4 subían las elecciones
-- de Esquiva y Lazo (24 y 33 %) pero bajaban la llegada al duelo 10 del revólver; con estos números
-- la curva queda como antes y el uso de las tres balas se desperdicia menos.
return {
    pair_bonus = 0.4, -- desempata ofertas que completan una pareja
    reload_guard = 2.25, -- entre Plomo y Doble, si queda salud para un solo golpe
    delayed_dodge = { draft = 2.75, load = 2.1 }, -- cubrir el tiempo de quemadura o mecha
    -- Esquiva: vale por el mayor golpe de una sola recámara que el rival podría hacer (la Esquiva
    -- anula un impacto): base + per_damage * ese daño, hasta max. Una segunda Esquiva en la misma
    -- carga vale `again` veces (no se acumula).
    dodge = { base = 0.5, per_damage = 0.35, max = 3, again = 0.25 },
    -- Whisky: vale por la salud que cura (la que falta, hasta lo que cura la bala) a per_point cada
    -- punto; con la salud en `low` de la máxima o menos suma `urgent`. Al elegir una recompensa (el
    -- Whisky se dispara más tarde) la salud que falta cuenta como mínimo `expect_loss`. Cada Whisky
    -- de la carga cura sobre lo que falta tras los anteriores.
    heal = { per_point = 0.5, low = 0.5, urgent = 1.5, expect_loss = 6 },
    -- Lazo: su daño más lo que niega (per_damage * el mayor golpe de una recámara del rival, hasta
    -- max). Un segundo Lazo en la carga vale `again` veces.
    lasso = { per_damage = 0.35, max = 3, again = 0.25 },
}
