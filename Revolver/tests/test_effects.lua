-- Intérprete de efectos (Spec 014 tarea 3, R5.1, R5.2).
local t = require("tests.t")
local Data = require("src.data.bullets")
local Effects = require("src.rules.effects")
local Bullets = require("src.rules.bullets")
local Duel = require("src.rules.duel")
local Weapons = require("src.data.weapons")

local S = {}

function S.test_cada_efecto_de_las_balas_esta_en_el_catalogo()
    for id, d in pairs(Data) do
        t.truthy(type(d.effects) == "table" and #d.effects > 0, id .. ": sin effects")
        for _, e in ipairs(d.effects) do
            t.truthy(Effects.catalog[e.kind], id .. ": efecto desconocido " .. tostring(e.kind))
        end
    end
end

function S.test_consumes_bonus_sale_de_los_efectos()
    for id in pairs(Data) do
        t.eq(Bullets.consumes_bonus(id), Effects.find(id, "damage") ~= nil, id)
    end
end

-- after_shot: cada efecto actúa una vez por disparo aunque lo lleven varias balas, en el orden del catálogo.
function S.test_after_shot_una_vez_por_efecto_y_en_orden()
    local pushed = {}
    local shooter = { side = "player", spins_left = 0 }
    local target = { side = "rival", burn_turns = 0 }
    Effects.after_shot({ { bullet = "trebol", slot = 1 }, { bullet = "metralla", slot = 2 },
        { bullet = "metralla", slot = 3 } }, {
        shooter = shooter, target = target, count = 3, chambers = 3, hurt = 3, spun = true,
        max_spins = 2, spins_left = 0, set_spins = function(n) shooter.spins_left = n end,
        push = function(ev) pushed[#pushed + 1] = ev end,
    })
    t.eq(#pushed, 3)
    t.eq(pushed[1].effect, "burn"); t.eq(pushed[2].type, "burn"); t.eq(pushed[3].effect, "refund_spin")
    t.eq(shooter.spins_left, 1)
end

-- Cierre (D-162): actúa al terminar su recámara (after_chamber), como antes de la Spec 014.
local function cierre_duel(bullets, weapon)
    local w = Weapons[weapon]
    local mine, theirs = {}, {}
    for i = 1, w.capacity do
        mine[i] = bullets[i] or false
        theirs[i] = "fogueo"
    end
    local d = Duel.new({ name = "J", hp = 20, bullets = mine }, { name = "R", hp = 30, bullets = theirs }, 1, w, nil, w)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
    if d:can_choose_spin() then d:player_choose_spin(1) end
    d.player.cylinder.pointer = 1
    return d
end

local function index_of(events, pred)
    for i, ev in ipairs(events) do
        if pred(ev) then return i end
    end
    return nil
end

function S.test_cierre_actua_al_terminar_su_recamara()
    t.eq(Effects.catalog.free_reload_if_last.moment, "after_chamber")
    -- Ráfaga de 3 (Trilladora): Plomo, Cierre sin balas detrás y un hueco. El evento va justo tras el
    -- "spent" del Cierre y antes del "fire" de la tercera recámara.
    local d = cierre_duel({ "plomo", "cierre" }, "gatling")
    local ev = d:player_fire()
    local fx = index_of(ev, function(e) return e.effect == "free_reload" end)
    t.truthy(fx, "hay recarga gratis")
    t.eq(ev[fx - 1].type, "spent"); t.eq(ev[fx - 1].bullet, "cierre")
    t.eq(ev[fx + 1].type, "fire"); t.eq(ev[fx + 1].volley, 3)
    t.eq(ev[fx].slot, 2); t.eq(ev[fx].already, nil)
    t.eq(d.player.free_reload, true)
end

function S.test_cierre_letal_tambien_da_el_evento()
    local d = cierre_duel({ "plomo", "cierre" }, "carbine")
    d.player.cylinder.pointer = 2
    d.rival.hp = 1
    local ev = d:player_fire()
    local fx = index_of(ev, function(e) return e.effect == "free_reload" end)
    local win = index_of(ev, function(e) return e.type == "win" end)
    t.truthy(fx, "el Cierre que gana el duelo emite free_reload")
    t.truthy(win and win > fx, "antes del win")
    t.eq(ev[fx - 1].type, "spent")
end

return S