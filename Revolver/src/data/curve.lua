-- Curva de la racha medida con el bot (Spec 009 R5, R6.2). Números provisionales.
-- Los objetivos (min/max, en %) son los de R5.2: la tarea 7 solo los mide y avisa; la tarea 8 ajusta.
-- "wins" = duelos ganados que hacen falta (run.streak). Los jefes salen cada 5 duelos (rivals.lua):
-- el duelo 5 es El Capitán y el 10 es El Juez, así que llegar al duelo 10 = ganar 9 y pasar a El Juez
-- (vencerle) = ganar 10.
return {
    -- Partidas por personaje con las que se mide la curva (R5.1).
    games = 2000,

    milestones = {
        { key = "d1",    label = "gana duelo 1",    wins = 1,  min = 75, max = 90 },
        { key = "d2",    label = "gana duelo 2",    wins = 2,  min = 75, max = 90 },
        { key = "d3",    label = "gana duelo 3",    wins = 3,  min = 75, max = 90 },
        { key = "boss1", label = "pasa el jefe 1",  wins = 5,  min = 40, max = 60 },
        { key = "d10",   label = "llega al duelo 10", wins = 9, min = 15, max = 30 },
        { key = "juez",  label = "pasa a El Juez",  wins = 10, min = 5,  max = 15 },
    },

    -- R5.3: el check falla solo si un personaje (con el arma por defecto) gana el duelo 1 en menos
    -- de min % o en más de max % de las partidas.
    hard = { key = "d1", min = 50, max = 99 },

    -- R5.4: armas con las que el bot no es fiable, anotadas a mano (arma = motivo). Vacío desde la Spec 018
    -- R5.3: la Trilladora salió al enseñar al bot el calentón. Además el informe de --sim avisa solo (Sim.bot_below_random)
    -- si la mediana del bot queda por debajo de la del bot aleatorio en alguna combinación.
    unreliable_bot = {},

    -- R6.2: el bot de balas variables multiplica el valor de cada bala por un factor entre min y
    -- max, distinto en cada partida (determinista por semilla).
    variable_values = { min = 0.5, max = 1.5 },

    -- R7.1: % de rachas con el arma por defecto (los personajes juntos) que llegan al umbral de
    -- desbloqueo de cada arma (unlock_streak en weapons.lua). Solo la Trilladora tiene objetivo;
    -- las demás armas solo se muestran.
    unlock_targets = {
        gatling = { min = 10, max = 25 },
    },

    -- R7.2: % máximo de rachas PvP de una combinación de personaje y arma que llegan al tope de la
    -- simulación (Sim.PVP_CAP).
    pvp_cap_max = 10,
}
