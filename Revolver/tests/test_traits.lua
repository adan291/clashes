-- Spec 014 tarea 4 (R5.3): rasgos como tabla en src/data/characters.lua y sus manejadores en
-- src/rules/traits.lua. El formato viejo (trait en texto con sus números sueltos) se convierte al
-- cargar y se juega igual.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Traits = require("src.rules.traits")
local Opponents = require("src.rules.opponents")
local Photos = require("src.photos")
local Characters = require("src.data.characters")
local Townsfolk = require("src.data.townsfolk")
local Weapons = require("src.data.weapons")
local Rng = require("src.rules.rng")

local S = {}

-- Formato viejo de cada personaje, como lo guardaban las definiciones antes de esta Spec (con los
-- números de hoy: escala x2 de la tarea 6).
local OLD = {
    chico = { trait = "double_first_slot" },
    tahur = { trait = "choose_spin" },
    viuda = { trait = "free_forced_reload", forced_reload_at = 1 },
    predicador = { trait = "chain_bonus", chain_bonus = 2 },
    juana = { trait = "cross_rounds", cross_damage = 1 }, -- Spec 016: el Plomo da Barril (del dato), el Fogueo 1 de daño
}

local function copy(src)
    local out = {}
    for k, v in pairs(src) do out[k] = v end
    return out
end

local function old_def(def, id)
    local out = copy(def)
    for k, v in pairs(OLD[id]) do out[k] = v end
    return out
end

local function same(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

local function serial(v)
    if type(v) ~= "table" then return tostring(v) end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do
        local val = v[k]
        if val == nil then val = v[tonumber(k)] end
        parts[#parts + 1] = k .. "=" .. serial(val)
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

function S.test_texto_viejo_da_la_tabla_del_dato()
    for _, id in ipairs(Characters.sim_order) do
        local c = Characters[id]
        t.truthy(type(c.trait) == "table" and c.trait.kind, id .. ": rasgo en tabla con kind")
        t.truthy(same(Traits.normalize(old_def({}, id)), c.trait), id .. ": conversión del texto viejo")
        -- Sin los números sueltos se toman los del dato (como hacía duel.lua), salvo el umbral de
        -- La Viuda, que antes era 0 sin forced_reload_at.
        local bare = Traits.normalize({ trait = OLD[id].trait })
        t.eq(bare.kind, c.trait.kind)
    end
    t.eq(Traits.normalize({ trait = "free_forced_reload" }).at, 0)
    t.eq(Traits.normalize({ trait = "chain_bonus" }).amount, Characters.predicador.trait.amount)
    t.eq(Traits.normalize({}), nil)
end

function S.test_manejadores_leen_el_dato()
    local c = Characters
    t.truthy(Traits.repeats(c.chico, 1) and not Traits.repeats(c.chico, 2))
    t.truthy(Traits.chooses_spin(c.tahur) and not Traits.chooses_spin(c.chico))
    t.eq(Traits.forced_reload_at(c.viuda), 1); t.eq(Traits.forced_reload_at(c.chico), 0)
    t.eq(Traits.chain({ trait = c.predicador.trait, last_fired = "plomo" }, "plomo"), 2)
    t.eq(Traits.chain({ trait = c.predicador.trait, last_fired = "fogueo" }, "plomo"), nil)
    t.eq(Traits.chain({ trait = c.chico.trait, last_fired = "plomo" }, "plomo"), nil)
    -- Sin el número en el dato no hay valor por defecto en las reglas.
    t.truthy(not pcall(Traits.spin_options, { trait = { kind = "choose_spin" } }, Rng.new(1), 6), "choose_spin sin options")
    t.eq(Traits.repeat_slot({ trait = { kind = "double_first_slot" } }), nil)
end

-- Las tiradas del giro del Tahúr, en el mismo orden que antes: random(size), random(size - 1).
function S.test_giro_del_tahur_mismas_tiradas()
    for seed = 1, 50 do
        local a_rng, b_rng = Rng.new(seed), Rng.new(seed)
        local got = Traits.spin_options(Characters.tahur, a_rng, 6)
        local a = b_rng:random(6)
        local b = b_rng:random(5)
        if b >= a then b = b + 1 end
        t.eq(got[1], a); t.eq(got[2], b)
        t.eq(a_rng:random(1000000), b_rng:random(1000000), "el generador queda igual")
    end
end

-- Una foto (y su jugador) con el trait en texto se juega igual que con la tabla: mismos eventos.
-- El formato de foto (src/photos.lua) no guarda el rasgo: sale del personaje, como antes de esta
-- Spec. Una foto con un trait en texto pasa por el cargador (Photos.check, Opponents.from_photo,
-- Opponents.definition) y ese campo no llega al duelo. El texto viejo que sí llega a Duel.new es el
-- de la definición de un rival o un jugador con el formato viejo, que se convierte al cargar.
function S.test_foto_con_trait_en_texto_se_juega_igual()
    local by_char = {}
    for _, p in ipairs(Townsfolk) do
        if not by_char[p.character] then by_char[p.character] = p end
    end
    for _, id in ipairs(Characters.sim_order) do
        local photo = by_char[id]
        t.truthy(photo, id .. ": pistolero del pueblo")
        local o = Opponents.from_photo(photo)
        local rival_new = Opponents.definition(o)
        -- Foto con un trait en texto que no es el de su personaje: el cargador lo descarta.
        local stray = old_def(photo, id)
        stray.trait = id == "tahur" and "double_first_slot" or "choose_spin"
        local checked = Photos.check(stray)
        t.truthy(checked and checked.trait == nil, id .. ": Photos.check no guarda el trait")
        local o_old = Opponents.from_photo(checked)
        t.truthy(Opponents.from_photo(stray).trait == Characters[id].trait, id .. ": from_photo usa el rasgo del personaje")
        -- Rival guardado con el formato viejo: su trait en texto es el que llega a Duel.new.
        local def_old = Opponents.definition(old_def(o_old, id))
        t.eq(def_old.trait, OLD[id].trait, id .. ": la definición vieja lleva el trait en texto")
        local rivals_old = { Opponents.definition(o_old), def_old }
        local c = Characters[id]
        local player_new = { name = c.name, hp = c.hp, bullets = c.bullets, bandolier = c.bandolier, trait = c.trait }
        local player_old = old_def(player_new, id)
        local weapon, rweapon = Weapons.revolver, Weapons[o.weapon]
        for seed = 1, 4 do
            for _, rival_old in ipairs(rivals_old) do
                local d1, e1 = Duel.new(player_new, rival_new, seed, weapon, nil, rweapon)
                local d2, e2 = Duel.new(player_old, rival_old, seed, weapon, nil, rweapon)
                local r1 = Bot.play_duel(d1, Rng.new(seed))
                local r2 = Bot.play_duel(d2, Rng.new(seed))
                t.eq(serial(e2) .. serial(r2), serial(e1) .. serial(r1), id .. " semilla " .. seed)
                t.eq(d2.winner, d1.winner)
                -- (el rival viejo de La Viuda no guardaba su umbral, que el rival no usa: solo el kind)
                t.eq(d2.rival.trait_def.kind, c.trait.kind, id .. ": rival convertido a tabla")
            end
        end
    end
end

-- Los números sueltos del formato viejo son los que llegan al duelo (no los del dato).
function S.test_numeros_del_formato_viejo_llegan_al_duelo()
    local c = Characters.predicador
    local def = { name = c.name, hp = c.hp, bullets = c.bullets, trait = "chain_bonus", chain_bonus = 3 }
    local d = Duel.new(def, def, 1, Weapons.revolver)
    t.eq(d.player.trait, "chain_bonus")
    t.eq(d.player.trait_def.amount, 3)
    t.eq(Traits.chain({ trait = d.player.trait_def, last_fired = "plomo" }, "plomo"), 3)
    local v = Characters.viuda
    local dv = Duel.new({ name = v.name, hp = v.hp, bullets = v.bullets, trait = "free_forced_reload", forced_reload_at = 2 },
        def, 1, Weapons.revolver)
    t.eq(dv.player.forced_reload_at, 2)
end

return S
