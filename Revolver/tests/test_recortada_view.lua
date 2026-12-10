-- Spec 008, tarea 2 (R1): los dos caños de la Recortada en la pantalla del duelo.
-- Botón "Disparar uno" (Espacio) y "Disparar los dos" (D) con dos balas por delante; con una sola,
-- solo el primero. Cada botón dice qué balas resuelve. Con otras armas no existe la tecla D.
local t = require("tests.t")
local Run = require("src.rules.run")
local DuelView = require("src.ui.duel_view")

local S = {}
local SEED = 7

-- Duelo 1 en el turno del jugador con el arma dada, sin condición y con el tambor colocado.
local function view(weapon, pointer)
    local run = Run.new("chico", weapon, SEED)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    local d = run.duel
    if pointer then d.player.cylinder.pointer = pointer end
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, SEED)
    v:skip()
    -- Anota con qué argumento llama la pantalla a las reglas.
    d.calls = {}
    local orig = d.player_fire
    d.player_fire = function(self, n)
        d.calls[#d.calls + 1] = n == nil and "nil" or n
        return orig(self, n)
    end
    return v, d
end

local function by_key(v, key)
    for _, b in ipairs(v:buttons()) do
        if b.key == key then return b end
    end
end

function S.test_con_dos_balas_hay_uno_y_los_dos_con_sus_balas()
    local v, d = view("shotgun", 1)
    t.eq(d:can_fire_all(), true)
    local uno, dos = by_key(v, "space"), by_key(v, "d")
    t.truthy(uno and dos, "los dos botones")
    local first = DuelView.shot_names(d, 1)
    local both = DuelView.shot_names(d, 2)
    t.truthy(uno.label:find("Disparar uno", 1, true), uno.label)
    t.truthy(uno.label:find(first, 1, true), "dice su bala: " .. uno.label)
    t.truthy(dos.label:find("Disparar los dos", 1, true), dos.label)
    t.truthy(dos.label:find(both, 1, true), "dice sus dos balas: " .. dos.label)
    t.truthy(both:find("+", 1, true), both)
end

function S.test_los_botones_caben_en_el_lienzo()
    local v = view("shotgun", 1)
    local last
    for _, b in ipairs(v:buttons()) do
        t.truthy(b.x >= 0 and b.x + b.w <= 640, b.label)
        last = b
    end
    t.truthy(last)
end

function S.test_con_una_bala_solo_disparar_uno()
    local v, d = view("shotgun", 2)
    t.eq(d:can_fire_all(), false)
    t.truthy(by_key(v, "space"), "Disparar uno")
    t.truthy(by_key(v, "space").label:find("Disparar uno", 1, true))
    t.eq(by_key(v, "d"), nil, "sin los dos")
    v:keypressed("d")
    t.eq(#d.calls, 0, "la tecla D no hace nada")
end

function S.test_la_pantalla_llama_a_las_reglas_con_1_y_con_2()
    local v, d = view("shotgun", 1)
    v:keypressed("d")
    t.eq(d.calls[1], 2, "D dispara los dos")
    t.eq(d.player.cylinder:spent_count(), 2, "las dos recámaras quedan gastadas")

    local v2, d2 = view("shotgun", 1)
    v2:keypressed("space")
    t.eq(d2.calls[1], 1, "Espacio dispara uno")
    t.eq(d2.player.cylinder:spent_count(), 1)
end

function S.test_el_clic_en_el_boton_de_los_dos_dispara_dos()
    local v, d = view("shotgun", 1)
    local b = by_key(v, "d")
    v:pointer_down(b.x + 2, b.y + 2)
    t.eq(d.calls[1], 2)
end

function S.test_con_otras_armas_no_existe_la_tecla_d()
    for _, w in ipairs({ "revolver", "carbine", "gatling" }) do
        local v, d = view(w)
        t.eq(by_key(v, "d"), nil, w)
        t.eq(by_key(v, "space").label, "[Espacio] Disparar", w)
        v:keypressed("d")
        t.eq(#d.calls, 0, w .. ": D no dispara")
        v:keypressed("space")
        t.eq(d.calls[1], "nil", w .. ": se dispara sin elegir cuántas")
    end
end

return S
