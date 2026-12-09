-- Rivales. Tambor fijo; siempre disparan, no giran y recargan cuando se quedan sin balas.
-- bullets: recámaras 1 a 6; false = vacía. Números provisionales (D-047).
-- Spec 004 R2: tramos por número de duelo, jefe cada `bosses.every` duelos y escalado de salud.
return {
    -- Todos los rivales, para recorrerlos (pruebas, simulación). Los dos primeros, los del hito 1.
    order = { "forastero", "cuatrero", "buscador", "maton", "cazador", "coronel", "juez" },

    -- Tramos (R2.1): from = primer duelo del tramo; el último tramo sigue sin fin. Un mismo rival
    -- puede estar en más de un tramo. Cada tramo necesita al menos 2 para no repetir rival.
    tiers = {
        { from = 1, rivals = { "forastero", "buscador" } },
        { from = 4, rivals = { "cuatrero", "maton" } },
        { from = 8, rivals = { "cuatrero", "maton", "cazador" } },
    },

    -- Jefes (R2.2): duelos every, 2*every... por turno en este orden (sin azar). La recompensa
    -- tras un jefe ofrece Balance.boss_reward_count balas (src/data/run.lua).
    bosses = { every = 5, order = { "coronel", "juez" } },

    -- Escalado (R2.3): desde el duelo from_duel, +amount de salud por cada `every` duelos
    -- (duelos 8 y 9: +1; 10 y 11: +2...). Se aplica también a los jefes.
    scaling = { from_duel = 8, every = 2, amount = 1 },

    forastero = {
        id = "forastero",
        name = "El Forastero",
        hp = 12,
        bullets = { "plomo", false, "plomo", "fogueo", false, "plomo" },
    },
    cuatrero = {
        id = "cuatrero",
        name = "El Cuatrero",
        hp = 11, -- D-042: 14 -> 12; D-052: 12 -> 11 (R7, muro del duelo 4)
        bullets = { "fuego", "plomo", "dinamita", false, "doble", "fogueo" },
    },
    buscador = {
        id = "buscador",
        name = "El Buscador",
        hp = 10,
        bullets = { "plomo", "fogueo", false, "rebote", "plomo", false },
    },
    maton = {
        id = "maton",
        name = "El Matón",
        hp = 12, -- D-052: 14 -> 12 (R7, muro del duelo 4)
        bullets = { "plomo", "plomo", "punta_hueca", false, "plomo", "fogueo" },
    },
    cazador = {
        id = "cazador",
        name = "La Cazadora",
        hp = 16,
        bullets = { "plata", false, "punta_hueca", "rebote", "plomo", "dinamita" },
    },
    coronel = {
        id = "coronel",
        name = "El Coronel",
        hp = 15, -- D-052: 18 -> 15 (R7, muro del primer jefe)
        boss = true,
        condition = "mediodia", -- fija (R2.2, R3.1); src/rules/conditions.lua
        bullets = { "dinamita", "plomo", "fogueo", "doble", "plomo", "fuego" },
    },
    juez = {
        id = "juez",
        name = "El Juez",
        hp = 22,
        boss = true,
        condition = "emboscada", -- fija (R2.2, R3.1); src/rules/conditions.lua
        bullets = { "punta_hueca", "fogueo", "plomo", "dinamita", "rebote", "plata" },
    },
}
