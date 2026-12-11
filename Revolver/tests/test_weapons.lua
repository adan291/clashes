-- Arma como datos (R8): capacidad y giros salen de src/data/weapons.lua, no del código.
local t = require("tests.t")
local Weapons = require("src.data.weapons")
local Duel = require("src.rules.duel")
local Cylinder = require("src.rules.cylinder")
local Loadout = require("src.rules.loadout")
local Bandolier = require("src.rules.bandolier")
local Bot = require("src.rules.bot")
local Run = require("src.rules.run")
local Rng = require("src.rules.rng")

local S = {}

-- Arma de prueba (no jugable): 4 recámaras y 3 giros voluntarios.
local FOUR = { capacity = 4, spin_on_start = true, spin_on_reload = true, voluntary_spins = 3, reload_turns = 1 }

local function def(hp, bullets, trait)
    return { name = "x", hp = hp, bullets = bullets, trait = trait }
end

function S.test_revolver_en_datos_y_cuatro_armas()
    local r = Weapons.revolver
    t.eq(r.capacity, 6); t.eq(r.spin_on_start, true); t.eq(r.spin_on_reload, true)
    t.eq(r.voluntary_spins, 2); t.eq(r.reload_turns, 1)
    t.eq(Weapons.default, "revolver")
    local n = 0
    for _, v in pairs(Weapons) do if type(v) == "table" and v.capacity then n = n + 1 end end
    t.eq(n, 4, "revólver y las tres armas de la Spec 006")
end

function S.test_por_defecto_el_revolver()
    t.eq(Cylinder.new({}):size(), 6)
    local d = Duel.new(def(10, {}), def(10, {}), 1)
    t.eq(d.weapon, Weapons.revolver)
    t.eq(d.player.cylinder:size(), 6); t.eq(d.rival.cylinder:size(), 6)
    t.eq(d.spins_left, 2)
    t.eq(Loadout.new(Bandolier.new({ "plomo" })):size(), 6)
    t.eq(Run.new("chico", 1).weapon, Weapons.revolver)
end

function S.test_tambor_de_4_avanza_y_gira_en_4()
    local c = Cylinder.new({ "plomo", "fogueo", "doble", "rebote", "plata" }, 4)
    t.eq(c:size(), 4)
    t.eq(c:get(5), nil, "la quinta no existe")
    t.eq(c:empty_count(), 0)
    t.eq(c:peek(4), "plomo", "da la vuelta en 4")
    c.pointer = 4
    local _, i = c:fire_advance()
    t.eq(i, 4); t.eq(c.pointer, 1)
    local rng, seen = Rng.new(3), {}
    for _ = 1, 400 do
        local p = c:spin(rng)
        t.truthy(p >= 1 and p <= 4, "giro dentro del tambor")
        seen[p] = true
    end
    for p = 1, 4 do t.truthy(seen[p], "sale la recámara " .. p) end
end

function S.test_duelo_con_arma_de_4()
    local bullets = { "plomo", "plomo", "plomo", "plomo" }
    for seed = 1, 40 do
        local d, ev = Duel.new(def(10, bullets), def(30, bullets), seed, FOUR)
        t.eq(d.player.cylinder:size(), 4); t.eq(d.rival.cylinder:size(), 4)
        t.truthy(ev[1].slot >= 1 and ev[1].slot <= 4)
        t.eq(d.spins_left, 3, "giros del arma")
        for k = 1, 3 do
            t.truthy(d:can_spin(), "giro " .. k)
            local sev = d:player_spin()
            t.truthy(sev[1].slot >= 1 and sev[1].slot <= 4)
        end
        t.truthy(not d:can_spin(), "sin giros tras 3")
        -- Una vuelta completa de 4 disparos vuelve a la misma recámara.
        local start = d.player.cylinder.pointer
        for _ = 1, 4 do
            local fev = d:player_fire()
            t.truthy(fev[1].slot >= 1 and fev[1].slot <= 4)
            if d:is_over() then break end
            d:rival_turn()
            if d:is_over() then break end
        end
        if not d:is_over() then t.eq(d.player.cylinder.pointer, start, "vuelta de 4") end
    end
end

function S.test_tahur_con_arma_de_4()
    local seen = {}
    for seed = 1, 200 do
        local d = Duel.new(def(10, { "plomo" }, "choose_spin"), def(10, {}), seed, FOUR) -- con balas: sin recarga obligatoria
        d:player_choose_spin(1) -- giro inicial (R6.2)
        local ev = d:player_spin()
        local a, b = ev[1].options[1], ev[1].options[2]
        t.truthy(a ~= b)
        t.truthy(a >= 1 and a <= 4 and b >= 1 and b <= 4, "opciones dentro del tambor")
        seen[a], seen[b] = true, true
    end
    for p = 1, 4 do t.truthy(seen[p], "opción " .. p) end
end

function S.test_sin_giro_inicial_si_el_arma_no_gira()
    local w = { capacity = 4, spin_on_start = false, spin_on_reload = true, voluntary_spins = 0, reload_turns = 1 }
    local d, ev = Duel.new(def(10, {}), def(10, {}), 5, w)
    t.eq(ev[1].type, "turn", "empieza sin girar")
    t.eq(d.player.cylinder.pointer, 1); t.eq(d.rival.cylinder.pointer, 1)
    t.truthy(not d:can_spin(), "sin giros voluntarios")
end

function S.test_recortada_tiene_canos_independientes_sin_giro()
    local w = Weapons.shotgun
    t.eq(w.independent_barrels, true)
    t.eq(w.spin_on_start, false); t.eq(w.spin_on_reload, false)
    local d, ev = Duel.new(def(10, { "plomo", "fogueo" }), def(20, { "plomo", "fogueo" }), 5, w)
    t.eq(ev[1].type, "turn")
    d:player_fire_slots({ 2 })
    t.eq(d.player.cylinder:spent_count(), 1)
    d.phase = "player"
    t.truthy(not d:must_reload(), "el caño izquierdo sigue vivo")
    d:player_fire_slots({ 1 })
    t.eq(d.player.cylinder:spent_count(), 2)
end

function S.test_carga_y_bot_con_4()
    local b = Bandolier.new({ "fogueo", "plomo", "dinamita", "plomo", "fuego", "rebote" })
    local lo = Loadout.new(b, { "plomo", "plomo", "fogueo", "fuego", "dinamita" }, 4)
    t.eq(#lo:bullets(), 4)
    t.eq(lo:place(5, "rebote"), false, "no hay recámara 5")
    t.truthy(lo:is_valid())
    t.eq(#lo:left_out(), 2)
    local back = Loadout.from_data(b, lo:to_data(), 4)
    t.eq(table.concat(back:bullets(), ","), table.concat(lo:bullets(), ","))
    local want = Bot.load(b, nil, 4)
    t.eq(#want, 4); t.eq(want[1], "dinamita")
end

return S
