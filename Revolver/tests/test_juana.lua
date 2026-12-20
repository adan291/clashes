-- Juana Desastre (D-074): su Plomo también le da escudo y su Fogueo también hace daño.
-- El Predicador queda fuera de la selección (bloqueado) pero sigue en la simulación.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Characters = require("src.data.characters")
local Text = require("src.ui.text")

local S = {}

local J = Characters.juana

local function fighters(target_shield)
    local shooter = { side = "player", trait = "cross_rounds", hp = J.hp, max_hp = J.hp, shield = 0, next_bonus = 0 }
    local target = { side = "rival", hp = 24, max_hp = 24, shield = target_shield or 0, next_bonus = 0 }
    return shooter, target
end

local function count(events, kind, trait)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == kind and (not trait or ev.trait == trait) then n = n + 1 end
    end
    return n
end

function S.test_plomo_da_dano_y_escudo()
    local p, r = fighters()
    local events = Duel.resolve_shot(p, r, "plomo", 1, 0)
    t.eq(r.hp, 24 - 4, "el Plomo hace su daño")
    t.eq(p.shield, J.cross_shield, "y le da escudo")
    t.eq(count(events, "trait", "cross_rounds"), 1)
    t.eq(count(events, "shield"), 1)
end

function S.test_fogueo_da_escudo_y_dano()
    local p, r = fighters()
    local events = Duel.resolve_shot(p, r, "fogueo", 2, 0)
    t.eq(p.shield, 6, "el Fogueo da su escudo")
    t.eq(r.hp, 24 - J.cross_damage, "y hace daño")
    t.eq(count(events, "trait", "cross_rounds"), 1)
    t.eq(count(events, "damage"), 1)
end

function S.test_dano_del_fogueo_lo_para_el_escudo_del_rival()
    local p, r = fighters(4)
    Duel.resolve_shot(p, r, "fogueo", 1, 0)
    t.eq(r.hp, 24, "sin daño a la salud")
    t.eq(r.shield, 4 - J.cross_damage)
end

function S.test_otras_balas_y_otros_personajes_no_cambian()
    local p, r = fighters()
    local events = Duel.resolve_shot(p, r, "rebote", 1, 0)
    t.eq(count(events, "trait", "cross_rounds"), 0)
    t.eq(p.shield, 0)
    local q, s = fighters()
    q.trait = nil
    Duel.resolve_shot(q, s, "plomo", 1, 0)
    t.eq(q.shield, 0, "sin el rasgo, el Plomo no da escudo")
end

function S.test_no_dispara_el_extra_si_el_rival_ya_cayo()
    local p, r = fighters()
    r.hp = 0
    local events = Duel.resolve_shot(p, r, "fogueo", 1, 0)
    t.eq(count(events, "damage"), 0)
end

function S.test_el_registro_explica_el_extra()
    local p, r = fighters()
    local events = { { type = "fire", who = "player", slot = 1, bullet = "plomo" } }
    for _, ev in ipairs(Duel.resolve_shot(p, r, "plomo", 1, 0)) do events[#events + 1] = ev end
    local lines = Text.describe(events, { player = "Juana Desastre", rival = "El Forastero" })
    local all = table.concat(lines, " ")
    t.truthy(all:find("ganas 2 de escudo", 1, true), all)
    t.truthy(all:find("(Desastre)", 1, true), all)
end

function S.test_seleccion_dos_chicos_dos_chicas_y_predicador_bloqueado()
    t.eq(table.concat(Characters.order, ","), "chico,tahur,viuda,juana")
    t.eq(table.concat(Characters.locked, ","), "predicador")
    local in_sim = false
    for _, id in ipairs(Characters.sim_order) do if id == "predicador" then in_sim = true end end
    t.truthy(in_sim, "El Predicador sigue en la simulación")
end

return S
