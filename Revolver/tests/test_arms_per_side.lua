-- Spec 009, tarea 2 (R1): cada lado del duelo conserva su arma y capacidad propias.
local T = require("tests.t")
local Duel = require("src.rules.duel")
local Weapons = require("src.data.weapons")
local Opponents = require("src.rules.opponents")
local Townsfolk = require("src.data.townsfolk")

local S = {}

local function def(name, hp, bullets)
    return { name = name, hp = hp, bullets = bullets }
end

local function events_key(events)
    local out = {}
    for i, e in ipairs(events) do out[i] = e.type .. ":" .. tostring(e.who) .. ":" .. tostring(e.slot) end
    return table.concat(out, ",")
end

function S.test_duel_usa_capacidades_distintas_sin_recortar_al_rival()
    local p = def("P", 10, { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" })
    local r = def("R", 10, { "plomo", "fogueo", "plomo", "rebote", "plomo", "fuego" })
    local d, ev = Duel.new(p, r, 44, Weapons.gatling, nil, Weapons.revolver)
    T.eq(d.player.cylinder:size(), 12)
    T.eq(d.rival.cylinder:size(), 6)
    T.eq(d.player_weapon, Weapons.gatling)
    T.eq(d.rival_weapon, Weapons.revolver)
    T.eq(d.weapon, Weapons.gatling, "compatibilidad del arma del jugador")
    T.truthy(#ev > 0)
end

function S.test_dos_armas_mantienen_el_duelo_determinista()
    local p = def("P", 10, { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" })
    local r = def("R", 10, { "plomo", "fogueo", "plomo", "rebote", "plomo", "fuego" })
    local a, ea = Duel.new(p, r, 99, Weapons.carbine, nil, Weapons.revolver)
    local b, eb = Duel.new(p, r, 99, Weapons.carbine, nil, Weapons.revolver)
    T.eq(events_key(ea), events_key(eb))
    T.eq(a.player.cylinder.pointer, b.player.cylinder.pointer)
    T.eq(a.rival.cylinder.pointer, b.rival.cylinder.pointer)
end

function S.test_foto_conserva_arma_y_rasgo_de_su_personaje()
    local photo = Townsfolk[8] -- El Tahúr con Carabina.
    local o = Opponents.from_photo(photo)
    T.eq(o.weapon, "carbine")
    T.eq(#o.bullets, Weapons.carbine.capacity)
    local d = Duel.new(def("P", 10, { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }),
        Opponents.definition(o), 7, Weapons.revolver, nil, Weapons[o.weapon])
    T.eq(d.rival.trait, "choose_spin")
    T.eq(d.rival.cylinder:size(), Weapons.carbine.capacity)
end

return S
