-- Modo Al azar de La Horca (Spec 017, D-200 a D-205). Números provisionales; los mide --sim (R9.6).
-- Las reglas (src/rules/draft.lua, src/rules/azar.lua) leen estos campos, nunca ids de arma ni de bala.
return {
    base_bullet = "plomo",       -- R8.1: la bala de la base de cada lado
    base_share = 0.5,            -- base = floor(recámaras * base_share)
    reserve = 1,                 -- cada lado elige recámaras - base + reserve; salen el doble
    max_copies = 2,              -- R8.4: copias de una misma bala en un sorteo
    first_pick = "rival",        -- R9.2 ("rival" o "player"); palanca de R9.6
    distinct_characters = true,  -- R7.1: los dos pistoleros son distintos
    -- Spec 018 R4 (D-212): quién dispara primero en el duelo, por arma ("rival" o "player", por defecto el
    -- jugador). Solo con armas que no dejan elegir el giro inicial. Fuera de este modo empieza siempre el
    -- jugador. Con la Recortada gana quien dispara primero: con el rival descargando los dos caños (D-215),
    -- `shotgun = "rival"` baja al jugador del 68,7 % al 46,7 % (--sim 300; objetivo 45-65 %).
    first_shooter = { shotgun = "rival" },
    -- R9.6 (Hipótesis, D-203): victorias del lado del jugador con el bot en los dos lados, en % de los duelos.
    target = { total = { 50, 60 }, per_weapon = { 45, 65 } },
}
