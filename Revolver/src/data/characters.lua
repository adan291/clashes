-- Personajes jugables. Números provisionales.
-- bandolier: cartuchera inicial (balas que posee). bullets: carga inicial, recámaras 1 a 6;
-- false = vacía; debe salir de la cartuchera. trait: gancho explícito en src/rules/duel.lua.
-- trait_text es para la presentación.
return {
    order = { "chico", "tahur" },
    chico = {
        id = "chico",
        name = "El Chico",
        hp = 10,
        bandolier = { "plomo", "plomo", "plomo", "plomo", "rebote", "fogueo", "fogueo" },
        bullets = { "plomo", "plomo", "rebote", "fogueo", "plomo", false },
        trait = "double_first_slot",
        trait_text = "La recámara 1 dispara dos veces seguidas",
    },
    tahur = {
        id = "tahur",
        name = "El Tahúr",
        hp = 10,
        bandolier = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble", "rebote" },
        bullets = { "plomo", "fogueo", "doble", "plomo", "rebote", false },
        trait = "choose_spin",
        trait_text = "Al girar, ve dos resultados y elige uno",
    },
}
