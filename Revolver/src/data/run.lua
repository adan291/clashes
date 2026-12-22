-- Balance de la partida. Provisional.
return {
    -- Rondas completas, incluidas las esperas por recarga (D-218).
    tiebreak = { stagnant = 12, limit = 40 },
    -- Balas que pueden salir de recompensa (DISENO.md).
    -- El vendedor y la diligencia (Spec 004 R4) sacan sus balas de este mismo grupo.
    reward_pool = { "rebote", "doble", "fuego", "dinamita", "punta_hueca", "plata", "esquiva", "whisky", "lazo" },
    -- Balas de arma (Spec 012 R5.1, D-130): la recompensa (también la de jefe y el botín de un Most
    -- Wanted) suma al final de reward_pool las del arma de la partida. El vendedor y la diligencia no.
    -- Quitar el Trébol: dejar revolver = {} (R5.3).
    weapon_pool = { revolver = { "trebol" }, shotgun = { "postas" }, carbine = { "cierre" }, gatling = { "metralla" } },
    reward_count = 3,
    -- Balas que ofrece la recompensa tras ganar a un jefe (Spec 004 R2.2).
    boss_reward_count = 4,
    -- Salud que se recupera al ganar un duelo, sin pasar del máximo (D-014; D-052: 4 -> 6 por R7;
    -- D-100: 6 -> 9, Spec 009 tarea 8; D-123: 9 -> 12, con la salud de los personajes +10; Spec 014 R2.1: x2, 24).
    heal_between_duels = 24,
    -- D-153: tras ganar a un jefe la salud vuelve al máximo (en lugar de heal_between_duels).
    heal_after_boss_full = true,
    -- El Camino (D-122): partida con final. duels: duelos que hay que ganar; el último es el del
    -- jefe final (con jefes cada 5, el duelo 10 es El Juez).
    camino = { duels = 10 },
    -- Primer turno (Spec 015 R2.3, D-167): quien empieza el duelo (hoy siempre el jugador) dispara
    -- como mucho estas recámaras en su primer turno (la Recortada un caño, la Trilladora 1 de 3).
    first_turn_limit = 1,
    -- Balas que caben en la cartuchera (DISENO.md, hito 2).
    bandolier_max = 10,
    -- Balas fijas (D-123): no salen de la cartuchera al cambiar ni al descartar (recompensa,
    -- vendedor, diligencia). Solo el Enterrador las quita.
    locked_bullets = { plomo = true },
    -- Fotos de La Horca (Spec 007 R4.1, R4.3). Provisional. photo_limit: fotos locales guardadas
    -- (se descartan las más antiguas). Mesas de la sala: de tables_min a tables_max pistoleros,
    -- con uno por encima y uno por debajo de tu racha si los hay.
    photo_limit = 200,
    tables_min = 4,
    tables_max = 6,
    -- La Horca por dentro (Spec 007 R4.3, R4.4, R4.8). horca_refresh_seconds: espera entre dos
    -- "Renovar". wanted_size: fotos del muro "Se busca" (las de más racha; son los Most Wanted).
    -- street_posters: carteles en la fachada de la calle (R1.4). most_wanted_reward_count: balas
    -- que ofrece el botín de un Most Wanted (el botín en sí es de la tarea 9).
    horca_refresh_seconds = 15,
    wanted_size = 10,
    street_posters = 4,
    most_wanted_reward_count = 4,
    -- Condiciones del duelo (Spec 004 R3). Desde el duelo condition_from, un duelo que no es de
    -- jefe trae condición con probabilidad condition_chance[1] de condition_chance[2]; entonces
    -- sale una de conditions al azar. Los jefes traen siempre la suya (src/data/rivals.lua).
    conditions = { "emboscada", "mediodia", "tormenta" },
    condition_from = 2,
    condition_chance = { 1, 3 },
    -- D-154: variedad. Entre las condiciones posibles sale antes la que menos ha salido (no repite hasta
    -- haber salido las tres) y, tras condition_pity duelos normales seguidos sin condición, el
    -- siguiente la trae seguro. No cambia el número de tiradas del generador.
    condition_pity = 3,
    -- Eventos del camino (Spec 004 R4, D-050; Spec 009 R4.1, D-099). Tras ganar a un rival que no
    -- es jefe: evento seguro si las victorias contra no jefes de la partida son múltiplo de every;
    -- en las demás, con probabilidad chance[1] de chance[2] (25 %). Sale uno de list al azar sin
    -- repetir el anterior. Tras un jefe, nunca.
    events = {
        every = 2,
        chance = { 1, 4 },
        list = { "vendedor", "diligencia", "saloon", "enterrador", "armero" },
        vendedor = { offer = 4, swaps = 2 },        -- ofrece 4; cambias hasta 2
        -- bot_rob_above / bot_heal_below: umbrales de salud del bot de --sim; se escalan como la salud.
        diligencia = { offer = 3, rob_cost = 6, bot_rob_above = 12 }, -- trae 3; asaltarla cuesta 6 (sin bajar de 1)
        -- Curar 6, o pagar 4 para que una bala (la copia que eliges, una sola recámara) haga +3 el duelo
        -- siguiente (Spec 016 R3, D-182). no_bonus: balas sin número al que sumar (no se pueden elegir).
        saloon = { heal = 6, cost = 4, bonus = 3, no_bonus = { "esquiva" }, bot_heal_below = 12 },
        enterrador = { min = 4 },                   -- la cartuchera nunca baja de 4 (D-123)
        -- El Armero (Spec 015 R13, D-171): mejora de tipo hasta el final de la partida. upgrades: bala ->
        -- { effect = "damage" | "shield", amount }; el efecto de esa bala suma amount a su base (no a
        -- combos ni a bonos). Se paga con una bala de la cartuchera (que no baja de min_size, ni una bala
        -- fija de min_fixed) o con max_hp_cost de salud máxima. order: el de la pantalla y el bot.
        armero = {
            upgrades = { plomo = { effect = "damage", amount = 1 }, fogueo = { effect = "shield", amount = 1 } },
            order = { "plomo", "fogueo" },
            max_hp_cost = 8,
            min_size = 4,
            min_fixed = 4,
        },
    },
}
