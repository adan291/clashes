-- Textos de la pantalla: el registro dice en lenguaje claro lo que devuelven las reglas.
local t = require("tests.t")
local Text = require("src.ui.text")
local Duel = require("src.rules.duel")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")

local S = {}
local names = { player = "El Chico", rival = "El Forastero" }

local function fire(who, bullet, slot, ...)
    local ev = { { type = "fire", who = who, slot = slot or 2, bullet = bullet } }
    for _, e in ipairs({ ... }) do
        e.source = e.source or who
        e.bullet = bullet
        ev[#ev + 1] = e
    end
    return ev
end

function S.test_plomo_to_rival()
    local lines = Text.describe(fire("player", "plomo", 2, { type = "damage", target = "rival", amount = 2, absorbed = 0 }), names)
    t.eq(#lines, 1)
    t.eq(lines[1], "Disparas Plomo: 2 de daño al Forastero.")
end

function S.test_rival_hits_player_with_shield()
    local lines = Text.describe(fire("rival", "plomo", 1, { type = "damage", target = "player", amount = 1, absorbed = 1 }), names)
    t.eq(lines[1], "El Forastero dispara Plomo: 1 de daño a ti (tu escudo para 1).")
end

function S.test_click()
    local lines = Text.describe(fire("rival", nil, 2, { type = "click" }), names)
    t.eq(lines[1], "El Forastero dispara: clic, recámara vacía.")
end

function S.test_fogueo_and_doble()
    t.eq(Text.describe(fire("player", "fogueo", 4, { type = "shield", target = "player", amount = 3 }), names)[1],
        "Disparas Fogueo: ganas 3 de escudo.")
    local lines = Text.describe(fire("player", "doble", 3,
        { type = "damage", target = "rival", amount = 1, absorbed = 0 },
        { type = "damage", target = "rival", amount = 1, absorbed = 0 }), names)
    t.eq(lines[1], "Disparas Doble: 2 impactos, 2 de daño al Forastero.")
end

function S.test_chico_double_is_one_line()
    local ev = fire("player", "plomo", 1,
        { type = "damage", target = "rival", amount = 2, absorbed = 0 },
        { type = "trait", who = "player", trait = "double_first_slot", slot = 1 },
        { type = "damage", target = "rival", amount = 2, absorbed = 0 })
    local lines = Text.describe(ev, names)
    t.eq(#lines, 1)
    t.eq(lines[1], "Disparas Plomo: 2 impactos, 4 de daño al Forastero (recámara 1, dos veces).")
end

function S.test_turn_start_damage_and_win()
    local ev = {
        { type = "turn", who = "rival", turn = 4 },
        { type = "damage", target = "rival", amount = 1, absorbed = 0, source = "player", cause = "burn" },
        { type = "damage", target = "player", amount = 5, absorbed = 0, source = "rival", cause = "fuse" },
        { type = "win", who = "rival" },
    }
    local lines = Text.describe(ev, names)
    t.eq(#lines, 3)
    t.eq(lines[1], "Quemadura: 1 de daño al Forastero.")
    t.eq(lines[2], "Estalla la Dinamita: 5 de daño a ti.")
    t.eq(lines[3], "El Forastero te ha ganado.")
end

function S.test_spin_lines()
    t.eq(Text.describe({ { type = "spin", who = "player", slot = 4, spins_left = 1 } }, names)[1],
        "Giras el tambor: recámara 4 (queda 1 giro).")
    t.eq(Text.describe({ { type = "spin", who = "player", slot = 2, spins_left = 0, chosen = 1 } }, names)[1],
        "Eliges recámara 2 (quedan 0 giros).")
    -- El giro inicial del duelo no se cuenta en el registro.
    t.eq(#Text.describe({ { type = "spin", who = "player", slot = 2 } }, names), 0)
end

function S.test_every_bullet_has_text()
    for _, id in ipairs({ "plomo", "fogueo", "rebote", "doble", "fuego", "dinamita", "punta_hueca", "plata" }) do
        t.truthy(#Text.bullet_name(id) > 0, id)
        t.truthy(#Text.bullet_desc(id) > 0, id)
    end
    t.eq(Text.bullet_name(nil), "Vacía")
end

-- Un duelo real de principio a fin: cada disparo da exactamente una línea y nada falla.
function S.test_real_duel_one_line_per_shot()
    local d, ev = Duel.new(Characters.chico, Rivals.cuatrero, 7)
    local n = { player = "El Chico", rival = "El Cuatrero" }
    Text.describe(ev, n)
    local guard = 0
    while not d:is_over() and guard < 100 do
        guard = guard + 1
        local events = d:player_fire()
        if d.phase == "rival" then
            for _, e in ipairs(d:rival_turn()) do events[#events + 1] = e end
        end
        local fires = 0
        for _, e in ipairs(events) do if e.type == "fire" then fires = fires + 1 end end
        local lines = Text.describe(events, n)
        local shot_lines = 0
        for _, l in ipairs(lines) do
            if l:find("^Disparas") or l:find("^El Cuatrero dispara") then shot_lines = shot_lines + 1 end
        end
        t.eq(shot_lines, fires, "una línea por disparo")
    end
    t.truthy(d:is_over(), "el duelo termina")
end

return S
