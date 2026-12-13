-- Spec 009, tarea 3 (R3): la intención del rival y su acción real salen de la misma decisión.
local T = require("tests.t")
local Duel = require("src.rules.duel")
local Weapons = require("src.data.weapons")
local Text = require("src.ui.text")

local S = {}
local PLAYER = { name = "P", hp = 100, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } }

local function rival(behavior, bullets)
    return { name = "R", hp = 100, behavior = behavior, bullets = bullets }
end

local function duel(behavior, bullets)
    local d = Duel.new(PLAYER, rival(behavior, bullets), 17, Weapons.revolver, nil, Weapons.revolver)
    d.player.cylinder.pointer, d.rival.cylinder.pointer = 1, 1
    return d
end

local function has(events, typ)
    for _, e in ipairs(events) do if e.type == typ and e.who == "rival" then return e end end
end

local function log_contains(events, needle)
    local lines = Text.describe(events, { player = "P", rival = "R" })
    for _, line in ipairs(lines) do
        if line:find(needle, 1, true) then return true end
    end
    return false
end

function S.test_fixed_dispara_su_ultima_bala_y_la_intencion_lo_anuncia()
    local d = duel("fixed", { "plomo", false, false, false, false, false })
    T.eq(d:visible("rival")[1].intent, "fire")
    d:player_fire()
    local ev = d:rival_turn()
    T.truthy(has(ev, "fire"))
    T.eq(has(ev, "reload"), nil)
end

function S.test_steady_recarga_antes_de_gastar_la_ultima_bala()
    local d = duel("steady", { "plomo", false, false, false, false, false })
    T.eq(d:visible("rival")[1].intent, "reload")
    d:player_fire()
    local ev = d:rival_turn()
    T.truthy(has(ev, "reload"))
    T.eq(has(ev, "fire"), nil)
    T.truthy(log_contains(ev, "R recarga el tambor."))
end

function S.test_tactical_gira_si_la_recámara_actual_esta_vacia()
    local d = duel("tactical", { false, "plomo", "plomo", false, false, false })
    local v = d:visible("rival")
    T.eq(v[1].intent, "spin"); T.eq(v[2].intent, "unknown")
    d:player_fire()
    local ev = d:rival_turn()
    T.truthy(has(ev, "spin"))
    T.truthy(has(ev, "fire"))
    T.truthy(log_contains(ev, "R gira el tambor"))
end

function S.test_tactical_recarga_si_el_escudo_absorberia_todo_el_daño()
    local d = duel("tactical", { "plomo", "plomo", "plomo", false, false, false })
    d.player.shield = 10
    T.eq(d:visible("rival")[1].intent, "reload")
    d:player_fire()
    local ev = d:rival_turn()
    T.truthy(has(ev, "reload"))
    T.eq(has(ev, "fire"), nil)
end

-- Decidir no deja rastro: consultar la acción del tactical antes de una Dinamita no le añade
-- mechas fantasma (fallo visto con El Juez: dos mechas en reglas, una en pantalla).
function S.test_tactical_decidir_no_enciende_mechas()
    local d = duel("tactical", { "dinamita", "plomo", "plomo", false, false, false })
    d:visible("rival")
    T.eq(#d.rival.fuses, 0)
    d:player_fire()
    local ev = d:rival_turn()
    T.truthy(has(ev, "fire"))
    T.eq(#d.rival.fuses, 1)
end

return S
