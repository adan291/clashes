-- Spec 013 R2: el texto del botón de recarga sale de Duel:reload_cost(), que dice lo que cuesta
-- de verdad la recarga (turnos del arma, La Viuda, Cierre). La pantalla no calcula reglas.
local t = require("tests.t")
local Run = require("src.rules.run")
local DuelView = require("src.ui.duel_view")
local Text = require("src.ui.text")
local S, SEED = {}, 3
local function view(char, weapon)
    local run = Run.new(char, weapon, SEED)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, SEED); v:skip()
    return v, run.duel
end
local function reload_label(v)
    for _, b in ipairs(v:buttons()) do if b.key == "r" then return b.label end end
end
local function spend_all(cyl)
    for i = 1, cyl:size() do cyl:spend(i) end
end
-- Cierra la recarga y devuelve la fase siguiente y los turnos que aún pierde.
local function close(d)
    assert(d:player_reload_close(d:player_reload_start()))
    return d.phase, d.player.reload_wait
end
function S.test_un_turno_con_el_revolver()
    local v, d = view("chico", "revolver")
    t.eq(d:reload_cost().turns, 1)
    t.eq(reload_label(v), "[R] Recargar (pierdes el turno)")
    local phase, wait = close(d)
    t.eq(phase, "rival"); t.eq(wait, 0)
end
-- Ningún arma de hoy recarga en más de 1 turno (Spec 013: la Trilladora pasa de 3 a 1); la regla
-- genérica se comprueba con un arma de prueba de 3 turnos.
function S.test_varios_turnos_con_un_arma_de_prueba()
    local Duel = require("src.rules.duel")
    local Weapons = require("src.data.weapons")
    local w = {}
    for k, v in pairs(Weapons.gatling) do w[k] = v end
    w.reload_turns, w.overheat = 3, nil
    local plomo = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }
    local d = Duel.new({ name = "P", hp = 30, bullets = plomo }, { name = "R", hp = 30, bullets = plomo }, SEED, w)
    t.eq(d:reload_cost().turns, 3)
    t.eq(Text.reload_button(d:reload_cost()), "[R] Recargar (pierdes 3 turnos)")
    local phase, wait = close(d)
    t.eq(phase, "rival"); t.eq(wait, 2)
end
function S.test_trilladora_un_turno_y_turno_caliente()
    local v, d = view("chico", "gatling")
    t.eq(d:reload_cost().turns, 1)
    t.eq(reload_label(v), "[R] Recargar (pierdes el turno)")
    d:player_fire(); d:rival_turn()
    t.eq(d:reload_cost().hot, true, "turno caliente")
    t.eq(Text.reload_button(d:reload_cost()), "[R] Recargar (usa este turno)")
    local phase, wait = close(d)
    t.eq(phase, "rival"); t.eq(wait, 0)
end
function S.test_gratis_por_el_rasgo_de_la_viuda()
    local v, d = view("viuda", "revolver")
    t.eq(reload_label(v), nil, "sin recarga voluntaria")
    spend_all(d.player.cylinder)
    t.eq(d:reload_cost().free, "trait")
    t.eq(reload_label(v), "[R] Recargar (sigue tu turno)")
    local phase, wait = close(d)
    t.eq(phase, "player"); t.eq(wait, 0)
end
function S.test_gratis_por_el_cierre()
    local v, d = view("chico", "gatling")
    d.player.free_reload = true -- lo deja el Cierre (Spec 012 R5)
    t.eq(d:reload_cost().free, "cierre")
    t.eq(reload_label(v), "[R] Recargar (sigue tu turno)")
    local phase, wait = close(d)
    t.eq(phase, "player"); t.eq(wait, 0)
end
function S.test_recortada_con_botones_largos()
    local v, d = view("chico", "shotgun")
    t.truthy(d:can_fire_all())
    t.eq(reload_label(v), "[R] Recargar")
end
function S.test_textos_por_coste()
    t.eq(Text.reload_button({ turns = 1 }), "[R] Recargar (pierdes el turno)")
    t.eq(Text.reload_button({ turns = 2 }), "[R] Recargar (pierdes 2 turnos)")
    t.eq(Text.reload_button({ free = "trait" }), "[R] Recargar (sigue tu turno)")
    t.eq(Text.reload_button({ free = "cierre" }), "[R] Recargar (sigue tu turno)")
    t.eq(Text.reload_button({ hot = true }), "[R] Recargar (usa este turno)")
    t.eq(Text.reload_button({ turns = 3 }, true), "[R] Recargar")
end
-- La pantalla solo lee el coste: si las reglas dicen otro, el botón dice otro.
function S.test_la_pantalla_no_calcula_el_coste()
    local v, d = view("chico", "revolver")
    d.reload_cost = function() return { turns = 5 } end
    t.eq(reload_label(v), "[R] Recargar (pierdes 5 turnos)")
end
return S
