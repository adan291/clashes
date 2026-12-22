-- Validación de los datos de src/data/ (Spec 014 R5.7). Reglas puras: sin love.graphics/audio/window.
--
-- Comprueba cada bala, rasgo, combo, arma, rival y pistolero del pueblo contra la lista de efectos y
-- campos que entienden las reglas. Cada error es una línea en español que dice el archivo, la entrada
-- y qué falta ("bullets.lua, fuego: el efecto 'burn' necesita 'turns'"). Se llama al arrancar
-- (main.lua, en todos los modos) y en --test (tests/test_validacion.lua).
-- También las rarezas (src/data/rarities.lua, Spec 014 R4): cada bala de las ofertas lleva una que existe.
local Effects = require("src.rules.effects")
local Traits = require("src.rules.traits")
local Duel = require("src.rules.duel")

local M = {}

-- Campos de un arma y su tipo (los documentados en src/data/weapons.lua). required: obligatorios.
M.WEAPON_FIELDS = {
    pve_hp_mod = "table",
    volley_shield = "number",
    capacity = "number", spin_on_start = "boolean", spin_on_reload = "boolean", voluntary_spins = "number",
    hold_spin_cost = "number", reload_turns = "number", circular = "boolean", shots_per_fire = "number",
    can_fire_all = "boolean", independent_barrels = "boolean", max_hp_mod = "number", overheat = "boolean", first_turn_free = "boolean",
    max_fuses = "number", lever = "boolean", layout = "string", unlock_streak = "number",
    damage_mod = "number", damage_mod_name = "string", start_extra = "table", bandolier_max_mod = "number",
    name = "string", pro = "string", con = "string",
}
M.WEAPON_REQUIRED = { "capacity", "reload_turns", "layout", "name" }
M.LAYOUTS = { circle = true, row = true, gatling = true }

-- Campos de un combo, además de los de su efecto (Effects.combo_catalog).
-- Tipo de cada campo de rasgo (Traits.catalog); los que no están aquí son números.
local TRAIT_FIELD_TYPES = { pairs = "table", hold = "boolean" }

local COMBO_FIELDS = { bullet = true, neighbor = true, side = true, hollow = true, position = true,
    volley_only = true, effect = true, weapons = true }

-- Campos de una bala (los documentados en src/data/bullets.lua).
local BULLET_FIELDS = { name = true, letter = true, color = true, effects = true, rarity = true }

local function defaults()
    return {
        bullets = require("src.data.bullets"),
        characters = require("src.data.characters"),
        combos = require("src.data.combos"),
        weapons = require("src.data.weapons"),
        rivals = require("src.data.rivals"),
        townsfolk = require("src.data.townsfolk"),
        run = require("src.data.run"),
        rarities = require("src.data.rarities"),
        azar = require("src.data.azar"),
    }
end

local function sorted_keys(t, skip)
    local out = {}
    for k in pairs(t) do
        if not (skip and skip[k]) then out[#out + 1] = k end
    end
    table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
    return out
end

local function set_of(list)
    local s = {}
    for _, v in ipairs(list or {}) do s[v] = true end
    return s
end

-- Lista de balas (cartuchera o carga): cada una tiene que existir; con allow_empty, false = vacía.
local function check_bullets(errs, where, what, list, data, allow_empty)
    if type(list) ~= "table" then
        errs[#errs + 1] = string.format("%s: falta '%s' (lista de balas)", where, what)
        return
    end
    for i, b in ipairs(list) do
        if not (allow_empty and b == false) and not (type(b) == "string" and type(data.bullets[b]) == "table") then
            errs[#errs + 1] = string.format("%s: en '%s', la bala %d ('%s') no existe en bullets.lua",
                where, what, i, tostring(b))
        end
    end
end

local function check_bullet_file(errs, data)
    for _, id in ipairs(sorted_keys(data.bullets)) do
        local b = data.bullets[id]
        local where = "bullets.lua, " .. tostring(id)
        if type(b) ~= "table" then
            errs[#errs + 1] = where .. ": tiene que ser una tabla"
        else
            if type(b.name) ~= "string" then errs[#errs + 1] = where .. ": falta 'name' (texto)" end
            if type(b.letter) ~= "string" then errs[#errs + 1] = where .. ": falta 'letter' (texto)" end
            local c = b.color
            if type(c) ~= "table" or type(c[1]) ~= "number" or type(c[2]) ~= "number" or type(c[3]) ~= "number" then
                errs[#errs + 1] = where .. ": falta 'color' ({ r, g, b }, tres números)"
            end
            if b.rarity ~= nil and type(data.rarities[b.rarity]) ~= "table" then
                errs[#errs + 1] = string.format("%s: rareza desconocida '%s' (rarities.lua)", where, tostring(b.rarity))
            end
            local msg = Effects.validate(where, b.effects)
            if msg then errs[#errs + 1] = msg end
            for _, k in ipairs(sorted_keys(b)) do
                if not BULLET_FIELDS[k] then
                    errs[#errs + 1] = string.format("%s: campo desconocido '%s'", where, tostring(k))
                end
            end
        end
    end
end

-- Rarezas (Spec 014 R4): nombre y peso de cada una, pesos de jefe y rareza de las balas de las ofertas.
local function check_rarities(errs, data)
    local R = data.rarities
    for _, id in ipairs(R.order or {}) do
        local r = R[id]
        local where = "rarities.lua, " .. tostring(id)
        if type(r) ~= "table" then
            errs[#errs + 1] = where .. ": está en order pero no existe"
        else
            if type(r.name) ~= "string" then errs[#errs + 1] = where .. ": falta 'name' (texto)" end
            if type(r.weight) ~= "number" or r.weight < 0 then
                errs[#errs + 1] = where .. ": 'weight' tiene que ser un número de 0 o más"
            end
        end
    end
    for _, id in ipairs(sorted_keys(R.boss_weights or {})) do
        local v = R.boss_weights[id]
        if type(R[id]) ~= "table" then
            errs[#errs + 1] = string.format("rarities.lua, boss_weights: la rareza '%s' no existe", tostring(id))
        elseif type(v) ~= "number" or v < 0 then
            errs[#errs + 1] = string.format("rarities.lua, boss_weights: '%s' tiene que ser un número de 0 o más", tostring(id))
        end
    end
    local pools = { { "reward_pool", data.run.reward_pool or {} } }
    for _, w in ipairs(sorted_keys(data.run.weapon_pool or {})) do
        pools[#pools + 1] = { "weapon_pool." .. tostring(w), data.run.weapon_pool[w] }
    end
    for _, p in ipairs(pools) do
        for _, id in ipairs(p[2]) do
            local b = data.bullets[id]
            if type(b) ~= "table" then
                errs[#errs + 1] = string.format("run.lua, %s: la bala '%s' no existe en bullets.lua", p[1], tostring(id))
            elseif b.rarity == nil then
                errs[#errs + 1] = string.format("bullets.lua, %s: sale en %s y le falta 'rarity'", tostring(id), p[1])
            end
        end
    end
end

local check_trait
function check_trait(errs, where, trait, data)
    if type(trait) ~= "table" then
        errs[#errs + 1] = where .. ": falta 'trait' ({ kind = ..., números })"
        return
    end
    local def = Traits.catalog[trait.kind]
    if not def then
        errs[#errs + 1] = string.format("%s: rasgo desconocido '%s'", where, tostring(trait.kind))
        return
    end
    local known = { kind = true }
    for _, f in ipairs(def.fields) do
        known[f] = true
        local want = TRAIT_FIELD_TYPES[f] or "number"
        if trait[f] == nil then
            errs[#errs + 1] = string.format("%s: el rasgo '%s' necesita '%s'", where, trait.kind, f)
        elseif type(trait[f]) ~= want then
            errs[#errs + 1] = string.format("%s: en el rasgo '%s', '%s' tiene que ser %s", where, trait.kind, f,
                want == "number" and "un número" or "una tabla")
        end
    end
    -- Campos opcionales (Traits.catalog[kind].optional): no_spin es otro rasgo, el que actúa con
    -- un arma sin giro (Spec 015 R4, D-168); se valida igual, sin otro no_spin dentro.
    for _, f in ipairs(def.optional or {}) do
        known[f] = true
        local v = trait[f]
        if v ~= nil and TRAIT_FIELD_TYPES[f] == "boolean" then
            -- hold de La Viuda (Spec 015 R5.2, D-169)
            if type(v) ~= "boolean" then
                errs[#errs + 1] = string.format("%s: en el rasgo '%s', '%s' tiene que ser true o false", where, trait.kind, f)
            end
        elseif v ~= nil then
            if type(v) ~= "table" then
                errs[#errs + 1] = string.format("%s: en el rasgo '%s', '%s' tiene que ser una tabla", where, trait.kind, f)
            elseif v.no_spin ~= nil then
                errs[#errs + 1] = string.format("%s: '%s' no puede llevar otro 'no_spin'", where, f)
            else
                check_trait(errs, where .. " (" .. f .. ")", v, data)
            end
        end
    end
    for _, k in ipairs(sorted_keys(trait)) do
        if not known[k] then
            errs[#errs + 1] = string.format("%s: el rasgo '%s' no tiene el campo '%s'", where, trait.kind, tostring(k))
        end
    end
    if trait.kind == "cross_rounds" and type(trait.pairs) == "table" then
        for _, b in ipairs(sorted_keys(trait.pairs)) do
            if type(data.bullets[b]) ~= "table" then
                errs[#errs + 1] = string.format("%s: el rasgo 'cross_rounds' nombra la bala '%s', que no existe",
                    where, tostring(b))
            end
            local p = trait.pairs[b]
            if type(p) ~= "table" or not (p.shield or p.barrel or p.damage) then
                errs[#errs + 1] = string.format("%s: en 'cross_rounds', '%s' necesita 'shield', 'barrel' o 'damage'",
                    where, tostring(b))
            else
                for _, k in ipairs(sorted_keys(p)) do
                    if k ~= "shield" and k ~= "barrel" and k ~= "damage" then
                        errs[#errs + 1] = string.format("%s: en 'cross_rounds', '%s' no tiene el campo '%s'",
                            where, tostring(b), tostring(k))
                    elseif type(p[k]) ~= "number" then
                        errs[#errs + 1] = string.format("%s: en 'cross_rounds', '%s.%s' tiene que ser un número",
                            where, tostring(b), k)
                    end
                end
            end
        end
    end
end

local function check_characters(errs, data)
    local C = data.characters
    local ids, seen = {}, {}
    for _, list in ipairs({ C.order or {}, C.locked or {}, C.sim_order or {} }) do
        for _, id in ipairs(list) do
            if not seen[id] then seen[id] = true; ids[#ids + 1] = id end
        end
    end
    for _, id in ipairs(ids) do
        local c = C[id]
        local where = "characters.lua, " .. tostring(id)
        if type(c) ~= "table" then
            errs[#errs + 1] = where .. ": está en order, locked o sim_order pero no existe"
        else
            if type(c.hp) ~= "number" then errs[#errs + 1] = where .. ": 'hp' tiene que ser un número" end
            check_bullets(errs, where, "bandolier", c.bandolier, data)
            check_bullets(errs, where, "bullets", c.bullets, data, true)
            check_trait(errs, where, c.trait, data)
        end
    end
end

local function check_weapons(errs, data)
    local W = data.weapons
    for _, id in ipairs(W.order or {}) do
        if type(W[id]) ~= "table" then errs[#errs + 1] = "weapons.lua: '" .. tostring(id) .. "' está en order pero no existe" end
    end
    if W.default and type(W[W.default]) ~= "table" then
        errs[#errs + 1] = "weapons.lua: default '" .. tostring(W.default) .. "' no existe"
    end
    for _, id in ipairs(sorted_keys(W, { order = true, default = true })) do
        local w = W[id]
        local where = "weapons.lua, " .. tostring(id)
        if type(w) ~= "table" then
            errs[#errs + 1] = where .. ": tiene que ser una tabla"
        else
            for _, f in ipairs(M.WEAPON_REQUIRED) do
                if w[f] == nil then errs[#errs + 1] = string.format("%s: falta '%s'", where, f) end
            end
            for _, k in ipairs(sorted_keys(w)) do
                local want = M.WEAPON_FIELDS[k]
                if not want then
                    errs[#errs + 1] = string.format("%s: campo desconocido '%s'", where, tostring(k))
                elseif type(w[k]) ~= want then
                    errs[#errs + 1] = string.format("%s: '%s' tiene que ser %s", where, k,
                        want == "number" and "un número" or want == "boolean" and "true o false" or "un texto")
                end
            end
            if type(w.pve_hp_mod) == "table" then
                for _, cid in ipairs(sorted_keys(w.pve_hp_mod)) do
                    local c, mod = data.characters[cid], w.pve_hp_mod[cid]
                    if type(c) ~= "table" or type(c.hp) ~= "number" or type(mod) ~= "number"
                        or mod % 1 ~= 0 or c.hp + mod < 1 then
                        errs[#errs + 1] = where .. ": pve_hp_mod no válido para " .. tostring(cid)
                    end
                end
            end
            if type(w.capacity) == "number" and (w.capacity < 1 or w.capacity % 1 ~= 0) then
                errs[#errs + 1] = where .. ": 'capacity' tiene que ser un entero de 1 o más"
            end
            if type(w.layout) == "string" and not M.LAYOUTS[w.layout] then
                errs[#errs + 1] = string.format("%s: 'layout' desconocido '%s'", where, w.layout)
            end
            -- Spec 016 R8.2: las balas extra existen y no hay más que huecos extra en la cartuchera.
            if type(w.start_extra) == "table" then
                for i, b in ipairs(w.start_extra) do
                    if type(data.bullets[b]) ~= "table" then
                        errs[#errs + 1] = string.format("%s: start_extra[%d] nombra la bala '%s', que no existe", where, i, tostring(b))
                    end
                end
                if #w.start_extra > (w.bandolier_max_mod or 0) then
                    errs[#errs + 1] = where .. ": start_extra tiene más balas que bandolier_max_mod (la cartuchera no cabría)"
                end
                if type(w.capacity) == "number" and #w.start_extra > w.capacity then
                    errs[#errs + 1] = where .. ": start_extra tiene más balas que recámaras"
                end
            end
            if type(w.bandolier_max_mod) == "number" and (w.bandolier_max_mod < 0 or w.bandolier_max_mod % 1 ~= 0) then
                errs[#errs + 1] = where .. ": 'bandolier_max_mod' tiene que ser un entero de 0 o más"
            end
        end
    end
end

local function check_combo_effect(errs, where, c)
    local def = Effects.combo_catalog[c.effect]
    if not def then
        errs[#errs + 1] = string.format("%s: efecto de combo desconocido '%s'", where, tostring(c.effect))
        return
    end
    for _, f in ipairs(def.fields) do
        if type(c[f]) ~= "number" then
            errs[#errs + 1] = string.format("%s: el efecto '%s' necesita '%s' (número)", where, c.effect, f)
        end
    end
end

-- Campos que no entiende un combo (o una variante por arma, que no puede llevar 'weapons').
local function check_unknown_combo_fields(errs, where, c, allow_weapons)
    local known = {}
    for k in pairs(COMBO_FIELDS) do known[k] = true end
    known.weapons = allow_weapons or nil
    for _, def in pairs(Effects.combo_catalog) do
        for _, f in ipairs(def.fields) do known[f] = true end
    end
    for _, k in ipairs(sorted_keys(c)) do
        if not known[k] then errs[#errs + 1] = string.format("%s: campo desconocido '%s'", where, tostring(k)) end
    end
end

-- Bala, vecina o posición, y efecto de un combo; con check_unknown, también sus campos desconocidos.
local function check_combo_body(errs, where, c, data, check_unknown)
    if type(data.bullets[c.bullet]) ~= "table" then
        errs[#errs + 1] = string.format("%s: la bala '%s' no existe en bullets.lua", where, tostring(c.bullet))
    end
    if c.position ~= nil then
        if c.position ~= "last_loaded" then
            errs[#errs + 1] = string.format("%s: 'position' desconocida '%s'", where, tostring(c.position))
        end
    else
        if c.side ~= "before" and c.side ~= "after" then
            errs[#errs + 1] = where .. ": 'side' tiene que ser \"before\" o \"after\""
        end
        if not c.hollow and type(data.bullets[c.neighbor]) ~= "table" then
            errs[#errs + 1] = string.format("%s: la vecina '%s' no existe en bullets.lua", where, tostring(c.neighbor))
        end
    end
    if check_unknown then check_unknown_combo_fields(errs, where, c, true) end
    check_combo_effect(errs, where, c)
end

local function check_combos(errs, data)
    local K, W = data.combos, data.weapons
    for _, id in ipairs(K.order or {}) do
        if type(K[id]) ~= "table" then errs[#errs + 1] = "combos.lua: '" .. tostring(id) .. "' está en order pero no existe" end
    end
    for _, wid in ipairs(sorted_keys(K.own or {})) do
        if type(W[wid]) ~= "table" then
            errs[#errs + 1] = string.format("combos.lua, own: el arma '%s' no existe en weapons.lua", tostring(wid))
        end
        if type(K[K.own[wid]]) ~= "table" then
            errs[#errs + 1] = string.format("combos.lua, own: el combo '%s' no existe", tostring(K.own[wid]))
        end
    end
    for _, id in ipairs(sorted_keys(K, { order = true, own = true })) do
        local c = K[id]
        local where = "combos.lua, " .. tostring(id)
        if type(c) ~= "table" then
            errs[#errs + 1] = where .. ": tiene que ser una tabla"
        else
            local before = #errs
            check_combo_body(errs, where, c, data, true)
            local base_ok = #errs == before
            for _, wid in ipairs(sorted_keys(c.weapons or {})) do
                local v = c.weapons[wid]
                local w_where = where .. " (" .. tostring(wid) .. ")"
                if type(W[wid]) ~= "table" then
                    errs[#errs + 1] = string.format("%s: en 'weapons', el arma '%s' no existe en weapons.lua", where, tostring(wid))
                elseif v ~= false and type(v) ~= "table" then
                    errs[#errs + 1] = w_where .. ": tiene que ser false (lo quita) o una tabla (lo cambia)"
                elseif type(v) == "table" then
                    -- Campos propios de la variante; el combo ya mezclado solo se revisa si el base está
                    -- bien, para no repetir sus errores con el nombre del arma.
                    check_unknown_combo_fields(errs, w_where, v, false)
                    if base_ok then
                        local merged = {}
                        for k, x in pairs(c) do merged[k] = x end
                        for k, x in pairs(v) do merged[k] = x end
                        merged.weapons = nil
                        check_combo_body(errs, w_where, merged, data, false)
                    end
                end
            end
        end
    end
end

local function check_rivals(errs, data)
    local R, W = data.rivals, data.weapons
    local behaviors = set_of(Duel.BEHAVIORS)
    local conditions = set_of(data.run.conditions)
    local function exists(id, what)
        if type(R[id]) ~= "table" then
            errs[#errs + 1] = string.format("rivals.lua: el rival '%s' de %s no existe", tostring(id), what)
        end
    end
    for _, id in ipairs(R.order or {}) do exists(id, "order") end
    for i, tier in ipairs(R.tiers or {}) do
        for _, id in ipairs(tier.rivals or {}) do exists(id, "tiers[" .. i .. "]") end
    end
    for _, id in ipairs((R.bosses or {}).order or {}) do exists(id, "bosses") end
    local ai = R.ai and R.ai.steady_fire_last_capacity
    if type(ai) ~= "number" or ai < 0 then
        errs[#errs + 1] = "rivals.lua, ai: 'steady_fire_last_capacity' tiene que ser un número de 0 o más"
    end
    for _, id in ipairs(sorted_keys(R, { order = true, tiers = true, bosses = true, scaling = true, ai = true })) do
        local r = R[id]
        local where = "rivals.lua, " .. tostring(id)
        if type(r) ~= "table" then
            errs[#errs + 1] = where .. ": tiene que ser una tabla"
        else
            if type(r.hp) ~= "number" then errs[#errs + 1] = where .. ": 'hp' tiene que ser un número" end
            local w = W[r.weapon]
            if type(w) ~= "table" then
                errs[#errs + 1] = string.format("%s: el arma '%s' no existe en weapons.lua", where, tostring(r.weapon))
            end
            if not behaviors[r.behavior] then
                errs[#errs + 1] = string.format("%s: comportamiento desconocido '%s' (fixed, steady o tactical)",
                    where, tostring(r.behavior))
            end
            check_bullets(errs, where, "bullets", r.bullets, data, true)
            if type(w) == "table" and type(w.capacity) == "number" and type(r.bullets) == "table"
                and #r.bullets > w.capacity then
                errs[#errs + 1] = string.format("%s: %d balas no caben en las %d recámaras de '%s'",
                    where, #r.bullets, w.capacity, r.weapon)
            end
            if r.condition ~= nil and not conditions[r.condition] then
                errs[#errs + 1] = string.format("%s: condición desconocida '%s' (run.lua, conditions)",
                    where, tostring(r.condition))
            end
        end
    end
end

local function check_townsfolk(errs, data)
    for i, p in ipairs(data.townsfolk) do
        local where = string.format("townsfolk.lua, %s", tostring(p.name or i))
        if type(data.characters[p.character]) ~= "table" then
            errs[#errs + 1] = string.format("%s: el personaje '%s' no existe en characters.lua", where, tostring(p.character))
        end
        if type(data.weapons[p.weapon]) ~= "table" then
            errs[#errs + 1] = string.format("%s: el arma '%s' no existe en weapons.lua", where, tostring(p.weapon))
        end
        check_bullets(errs, where, "bandolier", p.bandolier and p.bandolier.bullets, data)
        check_bullets(errs, where, "load", p.load, data, true)
    end
end

-- Modo Al azar (Spec 017 R8.6): azar.lua.
local function check_azar(errs, data)
    local a = data.azar
    if type(a) ~= "table" then errs[#errs + 1] = "azar.lua: falta la tabla de datos"; return end
    if type(data.bullets[a.base_bullet]) ~= "table" then
        errs[#errs + 1] = string.format("azar.lua: base_bullet '%s' no existe en bullets.lua", tostring(a.base_bullet))
    end
    if type(a.base_share) ~= "number" or a.base_share <= 0 or a.base_share >= 1 then
        errs[#errs + 1] = "azar.lua: base_share debe ser un número entre 0 y 1 (sin incluirlos)"
    end
    if type(a.reserve) ~= "number" or a.reserve < 0 or a.reserve % 1 ~= 0 then
        errs[#errs + 1] = "azar.lua: reserve debe ser un entero de 0 o más"
    end
    if type(a.max_copies) ~= "number" or a.max_copies < 1 or a.max_copies % 1 ~= 0 then
        errs[#errs + 1] = "azar.lua: max_copies debe ser un entero de 1 o más"
    end
    if a.first_pick ~= "rival" and a.first_pick ~= "player" then
        errs[#errs + 1] = "azar.lua: first_pick debe ser \"rival\" o \"player\""
    end
    if type(a.distinct_characters) ~= "boolean" then
        errs[#errs + 1] = "azar.lua: distinct_characters debe ser true o false"
    end
    if a.first_shooter ~= nil then
        if type(a.first_shooter) ~= "table" then
            errs[#errs + 1] = "azar.lua: first_shooter debe ser una tabla arma -> \"rival\" o \"player\""
        else
            for _, id in ipairs(sorted_keys(a.first_shooter)) do
                local v = a.first_shooter[id]
                if type((data.weapons or {})[id]) ~= "table" then
                    errs[#errs + 1] = string.format("azar.lua: first_shooter nombra el arma '%s', que no existe", tostring(id))
                elseif v ~= "rival" and v ~= "player" then
                    errs[#errs + 1] = string.format("azar.lua: first_shooter de '%s' debe ser \"rival\" o \"player\"", tostring(id))
                end
            end
        end
    end
end
-- Lista de errores (vacía si todo está bien). data (opcional, para las pruebas): tablas que
-- sustituyen a las de src/data/ ({ bullets, characters, combos, weapons, rivals, townsfolk, run, rarities });
-- las que falten se toman de src/data/.
function M.all(data)
    local d = defaults()
    for k, v in pairs(data or {}) do d[k] = v end
    local errs = {}
    check_bullet_file(errs, d)
    check_rarities(errs, d)
    check_characters(errs, d)
    check_weapons(errs, d)
    check_combos(errs, d)
    check_rivals(errs, d)
    check_townsfolk(errs, d)
    check_azar(errs, d)
    return errs
end

return M
