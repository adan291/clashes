-- Rivales del hito 1, en el orden en que aparecen. Tambor fijo; siempre disparan y no giran.
-- bullets: recámaras 1 a 6; false = vacía. Números provisionales.
return {
    order = { "forastero", "cuatrero" },
    forastero = {
        id = "forastero",
        name = "El Forastero",
        hp = 12,
        bullets = { "plomo", false, "plomo", "fogueo", false, "plomo" },
    },
    cuatrero = {
        id = "cuatrero",
        name = "El Cuatrero",
        hp = 14,
        bullets = { "fuego", "plomo", "dinamita", false, "doble", "fogueo" },
    },
}
