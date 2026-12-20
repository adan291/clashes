-- Datos fijos para pruebas de mecánica (D-123). Muchas pruebas comprueban reglas (Rebote, la
-- recámara 1 de El Chico, la cadena del Predicador, el descarte...) con las cargas de personaje que
-- había antes del bloque D. Esas cargas ya no son las del juego, pero siguen siendo un buen
-- escenario para la mecánica. Un archivo de pruebas que devuelve FIXTURE = "legacy_characters"
-- corre con estos datos y el ejecutor restaura los reales al acabar. Las pruebas de datos
-- (tests/test_characters.lua, test_loadout.lua...) no lo usan y miran los números reales.
-- Salud con la escala x2 de la Spec 014 (R2.1).
local M = {}
M.legacy_characters = {
    chico = { hp = 20, bandolier = { "plomo", "plomo", "plomo", "plomo", "rebote", "fogueo", "fogueo" },
        bullets = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" } },
    tahur = { hp = 22, bandolier = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble", "rebote" },
        bullets = { "plomo", "fogueo", "doble", "plomo", "rebote", "plomo" } },
    viuda = { hp = 18, bandolier = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "fuego", "punta_hueca" },
        bullets = { "plomo", "fuego", "plomo", "punta_hueca", "fogueo", "plomo" } },
    predicador = { hp = 18, bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble" },
        bullets = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble" } },
    juana = { hp = 18, bandolier = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "fogueo", "rebote" },
        bullets = { "plomo", "fogueo", "plomo", "rebote", "fogueo", "plomo" } },
}
-- Aplica la fixture y devuelve una función que deja los datos reales como estaban.
function M.apply(name)
    if name ~= "legacy_characters" then return function() end end
    local Characters = require("src.data.characters")
    local saved = {}
    for id, data in pairs(M.legacy_characters) do
        local c = Characters[id]
        saved[id] = { hp = c.hp, bandolier = c.bandolier, bullets = c.bullets }
        c.hp, c.bandolier, c.bullets = data.hp, data.bandolier, data.bullets
    end
    return function()
        for id, s in pairs(saved) do
            local c = Characters[id]
            c.hp, c.bandolier, c.bullets = s.hp, s.bandolier, s.bullets
        end
    end
end
return M
