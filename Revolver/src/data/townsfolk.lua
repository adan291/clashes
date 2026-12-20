-- Pistoleros del pueblo (Spec 007 R4.2): fotos fijas que siempre están en La Horca, marcadas
-- como del pueblo (town = true). Provisional: 20 pistoleros con rachas de 0 a 16.
-- Cada entrada: name, character, weapon, streak, look (aspectos por capa, opcional) y extra
-- (balas que suma a la cartuchera inicial de su personaje, en orden).
-- La cartuchera sale de la del personaje más extra; la carga, de la carga inicial del personaje
-- seguida de las demás balas de la cartuchera, hasta llenar las recámaras del arma.
-- load (opcional, Spec 009 R7.2): carga explícita, con balas de la cartuchera. La llevan los de
-- racha 9 o más: sin ella, un pistolero de racha 16 con Revólver tenía la carga inicial de su
-- personaje (las balas extra no cabían) y la racha PvP de la simulación no acababa.
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Run = require("src.data.run")
local Versions = require("src.data.versions")

local DEFS = {
    { name = "Pepe Polvo", character = "chico", weapon = "revolver", streak = 0 },
    { name = "Rosa la Mecha", character = "viuda", weapon = "revolver", streak = 1, extra = { "fuego" } },
    { name = "Tobias Tuerto", character = "tahur", weapon = "revolver", streak = 1 },
    { name = "Mula Mariana", character = "juana", weapon = "revolver", streak = 2, extra = { "whisky" } },
    { name = "Abel Cenizas", character = "chico", weapon = "shotgun", streak = 2, extra = { "doble" } },
    { name = "Clara Cascabel", character = "viuda", weapon = "revolver", streak = 3,
        look = { hat = "hat_bombin" }, extra = { "punta_hueca", "esquiva" } },
    { name = "Gus el Mudo", character = "predicador", weapon = "revolver", streak = 3 },
    { name = "Nico Latigo", character = "tahur", weapon = "carbine", streak = 4, extra = { "lazo", "plomo" } },
    { name = "Doña Remedios", character = "juana", weapon = "revolver", streak = 4,
        look = { outfit = "outfit_verde" }, extra = { "rebote", "whisky" } },
    { name = "Santi Sombra", character = "chico", weapon = "revolver", streak = 5,
        look = { weapon = "weapon_laton" }, extra = { "dinamita" } },
    { name = "Marga Tres Dedos", character = "tahur", weapon = "revolver", streak = 6,
        look = { hat = "hat_chistera" }, extra = { "doble", "plata" } },
    { name = "Hilario Hierro", character = "predicador", weapon = "gatling", streak = 7,
        extra = { "plomo", "plomo", "plomo", "fogueo" } }, -- Spec 014 R1.6: 9 balas para las 9 recámaras
    { name = "La Zurda", character = "viuda", weapon = "revolver", streak = 8,
        look = { weapon = "weapon_plata" }, extra = { "fuego", "punta_hueca", "esquiva" } },
    { name = "Bruno Barril", character = "chico", weapon = "carbine", streak = 9,
        look = { outfit = "outfit_vino" }, extra = { "doble", "rebote", "rebote", "whisky" },
        load = { "doble", "plomo", "rebote", "plomo", "rebote", "plomo", "plomo", "fogueo" } },
    { name = "Juana la Larga", character = "juana", weapon = "revolver", streak = 10,
        look = { hat = "hat_mapache" }, extra = { "plata", "dinamita", "lazo", "rebote" },
        load = { "plata", "plomo", "dinamita", "plomo", "rebote", "plomo" } },
    { name = "Fermin Fuego", character = "viuda", weapon = "shotgun", streak = 11,
        look = { hat = "hat_bombin", weapon = "weapon_negro" }, extra = { "fuego", "fuego", "dinamita", "punta_hueca" },
        load = { "dinamita", "punta_hueca" } },
    { name = "El Coronel Mora", character = "tahur", weapon = "revolver", streak = 12,
        look = { outfit = "outfit_coronel", hat = "hat_chistera" }, extra = { "doble", "doble", "plata", "rebote", "esquiva" },
        load = { "plata", "doble", "plomo", "doble", "plomo", "rebote" } },
    { name = "Salma Sin Miedo", character = "juana", weapon = "revolver", streak = 13,
        look = { outfit = "outfit_coronel", weapon = "weapon_laton" },
        extra = { "plata", "punta_hueca", "dinamita", "rebote" },
        load = { "punta_hueca", "plomo", "dinamita", "plata", "plomo", "rebote" } },
    { name = "Viejo Ezequiel", character = "predicador", weapon = "revolver", streak = 15,
        look = { hat = "hat_chistera", weapon = "weapon_negro" },
        extra = { "doble", "doble", "plata", "esquiva" },
        load = { "plata", "plomo", "plomo", "plomo", "doble", "doble" } },
    { name = "Reina del Polvo", character = "viuda", weapon = "revolver", streak = 16,
        look = { hat = "hat_mapache", outfit = "outfit_coronel", weapon = "weapon_plata" },
        extra = { "fuego", "fuego", "plata", "dinamita", "punta_hueca" },
        load = { "fuego", "plomo", "punta_hueca", "dinamita", "fuego", "plata" } },
}

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

local function build(def)
    local c = Characters[def.character]
    local capacity = Weapons[def.weapon].capacity
    local list, left = {}, {}
    for _, id in ipairs(c.bandolier) do list[#list + 1] = id end
    for _, id in ipairs(def.extra or {}) do list[#list + 1] = id end
    for _, id in ipairs(list) do left[id] = (left[id] or 0) + 1 end
    local order = {}
    for _, id in ipairs(def.load or c.bullets) do if id then order[#order + 1] = id end end
    if not def.load then
        for _, id in ipairs(list) do order[#order + 1] = id end
    end
    local load = {}
    for _, id in ipairs(order) do
        if def.load then
            assert((left[id] or 0) > 0, "townsfolk: carga fuera de la cartuchera en " .. def.name)
        end
        if #load < capacity and left[id] > 0 then
            left[id] = left[id] - 1
            load[#load + 1] = id
        end
    end
    for i = #load + 1, capacity do load[i] = false end
    return {
        version = Versions.photo,
        rules_version = Versions.rules,
        name = def.name,
        character = def.character,
        weapon = def.weapon,
        streak = def.streak,
        look = copy(def.look or {}),
        bandolier = { max = Run.bandolier_max, bullets = list },
        load = load,
        town = true,
    }
end

local M = {}
for i, def in ipairs(DEFS) do M[i] = build(def) end
return M
