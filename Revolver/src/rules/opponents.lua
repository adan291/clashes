-- Rival de cada duelo de la racha (Spec 004 R2). Reglas puras.
--
--   local o = Opponents.pick(n, previous_id, rng)
--   -- o = { id, hp, boss, condition }: rival del duelo n (1, 2, 3...), su salud ya escalada,
--   -- si es jefe y su condición fija (nil si no es jefe).
--
-- Jefe en los duelos múltiplos de Rivals.bosses.every, por turno (sin azar). Si no, uno al azar
-- del tramo del duelo, sin repetir previous_id. Azar: exactamente una tirada (rng:random) en los
-- duelos normales y ninguna en los de jefe.
local Rivals = require("src.data.rivals")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Health = require("src.rules.health")

local M = {}

-- Tramo (tabla de Rivals.tiers) del duelo n: el último cuyo `from` es <= n.
function M.tier(n)
    local found = Rivals.tiers[1]
    for _, tier in ipairs(Rivals.tiers) do
        if n >= tier.from then found = tier end
    end
    return found
end

function M.is_boss(n)
    return n % Rivals.bosses.every == 0
end

-- Salud extra del rival en el duelo n (R2.3).
function M.bonus_hp(n)
    local s = Rivals.scaling
    if n < s.from_duel then return 0 end
    return (math.floor((n - s.from_duel) / s.every) + 1) * s.amount
end

-- Condición fija del duelo n si es de jefe (sin azar); nil si no lo es o si no hay jefes (PvP).
function M.boss_condition(n, no_boss)
    if no_boss or not M.is_boss(n) then return nil end
    local order = Rivals.bosses.order
    return Rivals[order[(n / Rivals.bosses.every - 1) % #order + 1]].condition
end

-- no_boss (modo PvP, Spec 007 R4.7): ningún duelo es de jefe; el rival sale del tramo con una tirada.
function M.pick(n, previous_id, rng, no_boss, seen)
    if type(n) ~= "number" or n < 1 or n % 1 ~= 0 then
        error("número de duelo no válido: " .. tostring(n), 2)
    end
    local id
    if M.is_boss(n) and not no_boss then
        local order = Rivals.bosses.order
        id = order[(n / Rivals.bosses.every - 1) % #order + 1]
    else
        local options = {}
        for _, rid in ipairs(M.tier(n).rivals) do
            if rid ~= previous_id and not (seen and seen[rid]) then options[#options + 1] = rid end
        end
        if #options == 0 and seen then
            for rid in pairs(seen) do seen[rid] = nil end
            for _, rid in ipairs(M.tier(n).rivals) do if rid ~= previous_id then options[#options + 1] = rid end end
        end
        id = options[rng:random(#options)]
    end
    local r = Rivals[id]
    return { id = id, hp = r.hp + M.bonus_hp(n), boss = r.boss == true, condition = r.condition,
        weapon = r.weapon or Weapons.default }
end

-- Rival elegido (práctica, Spec 007 R3.4): salud sin escalar y sin tirar el generador. La condición
-- es la que se pida o, si no, la fija del rival (los jefes).
function M.fixed(id, condition)
    local r = Rivals[id]
    if type(id) ~= "string" or type(r) ~= "table" or not r.bullets then
        error("rival desconocido: " .. tostring(id), 2)
    end
    return { id = id, hp = r.hp, boss = r.boss == true, condition = condition or r.condition,
        weapon = r.weapon or Weapons.default }
end

-- Rival que es la foto de un pistolero (La Horca, Spec 007 R4.6): su carga guardada recortada o
-- completada con recámaras vacías a `capacity` (el duelo usa el arma del jugador en los dos
-- tambores), y la salud de su personaje con el modificador de su arma. Sin azar, sin jefe ni
-- condición. id = "photo"; el nombre es el de la foto.
function M.from_photo(photo, most_wanted)
    local c = type(photo) == "table" and Characters[photo.character]
    local w = type(photo) == "table" and Weapons[photo.weapon]
    if not c or not c.hp or not w or type(photo.load) ~= "table" or type(photo.name) ~= "string" then
        error("foto no válida para ser rival", 2)
    end
    local bullets = {}
    for i = 1, w.capacity do bullets[i] = photo.load[i] or false end
    local hp = Health.max({ character = c, weapon = w })
    -- El rasgo sale del personaje (tabla de src/data/characters.lua); la foto no lo guarda y un
    -- photo.trait suelto no se lee.
    -- most_wanted (R4.8): la foto está en el muro "Se busca"; ganarle da el botín especial.
    return { id = "photo", name = photo.name, hp = hp, boss = false, condition = nil, photo = photo,
        bullets = bullets, weapon = photo.weapon, trait = c.trait, most_wanted = most_wanted == true }
end

-- Nombre para mostrar del rival de la partida: el de la foto o el de su ficha en rivals.lua.
function M.run_name(run)
    if run.opponent and run.opponent.photo then return run.opponent.name end
    return Rivals[run.rival_id].name
end

-- Definición para Duel.new: copia del rival con la salud escalada (los datos no se modifican).
function M.definition(o)
    if o.photo then
        -- trait en tabla; un rival guardado con el formato viejo (texto y números sueltos) lo
        -- convierte Duel.new (src/rules/traits.lua).
        return { name = o.name, hp = o.hp, max_hp = o.hp, bullets = o.bullets, trait = o.trait,
            chain_bonus = o.chain_bonus, cross_shield = o.cross_shield, cross_damage = o.cross_damage,
            upgrades = o.photo.upgrades } -- la foto juega con la mejora del Armero (Spec 015 R13)
    end
    local def = {}
    for k, v in pairs(Rivals[o.id]) do def[k] = v end
    def.hp, def.max_hp = o.hp, o.hp
    return def
end

return M
