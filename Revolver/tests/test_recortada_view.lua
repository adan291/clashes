-- Recortada: caños independientes. Cada caño vivo se puede disparar, los dos se descargan en
-- orden de carga y una bala que queda en el otro caño nunca fuerza recarga.
local t = require("tests.t")
local Run = require("src.rules.run")
local DuelView = require("src.ui.duel_view")

local S, SEED = {}, 7

local function view()
    local run = Run.new("chico", "shotgun", SEED)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    local d = run.duel
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, SEED); v:skip()
    d.calls = {}
    local orig = d.player_fire_slots
    d.player_fire_slots = function(self, slots)
        d.calls[#d.calls + 1] = table.concat(slots, ",")
        return orig(self, slots)
    end
    return v, d
end

local function by_key(v, key)
    for _, b in ipairs(v:buttons()) do if b.key == key then return b end end
end

function S.test_dos_canos_muestran_izquierdo_derecho_y_ambos_en_orden_de_carga()
    local v, d = view()
    t.truthy(d:can_fire_all())
    local izq, der, ambos = by_key(v, "space"), by_key(v, "d"), by_key(v, "f")
    t.truthy(izq and der and ambos, "tres decisiones")
    t.truthy(izq.label:find("izquierdo", 1, true), izq.label)
    t.truthy(der.label:find("derecho", 1, true), der.label)
    t.truthy(ambos.label:find("Plomo+Fogueo", 1, true), ambos.label)
end

function S.test_un_cano_que_queda_vivo_se_puede_disparar_y_no_fuerza_recarga()
    local v, d = view()
    d.player.cylinder:spend(1)
    t.eq(d:must_reload(), false)
    t.eq(d:visible("player")[1].slot, 2, "Ahora muestra el caño que aún queda")
    t.truthy(by_key(v, "d"), "el derecho sigue disponible")
    t.eq(by_key(v, "space"), nil, "el izquierdo gastado no se ofrece")
    t.eq(by_key(v, "f"), nil, "no hay descarga doble")
    v:keypressed("d")
    t.eq(d.calls[1], "2")
    t.eq(d.player.cylinder:spent_count(), 2)
end

function S.test_la_descarga_doble_resuelve_los_canos_en_orden_de_carga()
    local v, d = view()
    v:keypressed("f")
    t.eq(d.calls[1], "1,2")
    local fired = {}
    for _, ev in ipairs(d.history) do if ev.type == "fire" and ev.who == "player" then fired[#fired + 1] = ev.slot end end
    t.eq(table.concat(fired, ","), "1,2")
end

function S.test_los_botones_caben_y_las_otras_armas_no_tienen_d_ni_f()
    local v = view()
    for _, b in ipairs(v:buttons()) do t.truthy(b.x >= 0 and b.x + b.w <= 640, b.label) end
    for _, w in ipairs({ "revolver", "carbine", "gatling" }) do
        local run = Run.new("chico", w, SEED)
        run.opponent.condition = nil
        local ev = assert(run:close_and_spin())
        local other = setmetatable({}, { __index = DuelView })
        other:enter(run, ev, SEED); other:skip()
        t.eq(by_key(other, "d"), nil, w)
        t.eq(by_key(other, "f"), nil, w)
    end
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
