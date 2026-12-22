-- Previsión del disparo (Spec 005). Reglas puras: sin love.graphics/audio/window.
--
-- Preview.current(duel, side, slot) calcula qué haría ahora el disparo de `side` sin hacerlo:
-- copia en profundidad los dos combatientes (con su tambor) y llama a Duel.resolve_shot sobre la
-- copia. No toca el duelo, su generador ni su historial.
-- slot (opcional): recámara desde la que se dispararía (opciones de giro de El Tahúr); por
-- defecto, la del puntero.
--
-- Devuelve uno de:
--   { lassoed = true, slot }  el tirador está enlazado: el disparo será un clic
--   { click = true, slot }    recámara vacía o gastada
--   { bullet, slot, hits = { { raw, absorbed, dodged, parts } }, total, twice, chain, saloon,
--     rebote, plata, shots, shielded, shield, heal, fuse, lasso_resist }
-- lasso_resist = true si la bala lleva Lazo y el blanco está suelto (Respiro, Spec 015 R1.3).
-- raw = daño bruto del impacto (amount + absorbed + dodged); total = suma de raw. twice = el doble
-- de El Chico se resuelve dos veces. chain y saloon = lo que suman (nil si no aplican). rebote =
-- bonus de Rebote gastado. weapon y weapon_name = daño por arma del primer impacto que lo lleva y su
-- nombre (Spec 014 R2.4; nil si el arma no cambia nada). plata y shots = bonus de Plata y disparos propios contados desde la recarga (Spec 016 R5). shielded = Punta hueca
-- contra escudo. shield, heal y fuse = suma de los eventos de Fogueo, Whisky y Dinamita (nil si no hay).
-- Los efectos de inicio de turno (quemaduras, mechas) no entran: es el disparo, no el turno.
local Duel = require("src.rules.duel")
local Bullets = require("src.rules.bullets")
local Effects = require("src.rules.effects")
local Weapons = require("src.data.weapons")

local M = {}

-- Copia en profundidad con metatablas (Cylinder, Bandolier) y referencias repetidas.
local function deep_copy(v, seen)
    if type(v) ~= "table" then return v end
    seen = seen or {}
    if seen[v] then return seen[v] end
    local c = {}
    seen[v] = c
    for k, x in pairs(v) do
        c[deep_copy(k, seen)] = deep_copy(x, seen)
    end
    return setmetatable(c, getmetatable(v))
end

M.deep_copy = deep_copy

local function summarize(events, shooter_side, bullet, slot)
    local s = { bullet = bullet, slot = slot, hits = {}, total = 0 }
    for _, ev in ipairs(events) do
        if ev.cross then
            -- Juana (cross_rounds): su extra va aparte, en s.cross, para no mezclarlo con la bala
        elseif ev.type == "damage" and ev.source == shooter_side then
            local raw = ev.amount + (ev.absorbed or 0) + (ev.dodged or 0)
            s.hits[#s.hits + 1] = { raw = raw, absorbed = ev.absorbed or 0, dodged = ev.dodged, parts = ev.parts }
            s.total = s.total + raw
            local p = ev.parts
            if p then
                if p.rebote and p.rebote > 0 then s.rebote = (s.rebote or 0) + p.rebote end
                if p.weapon and s.weapon == nil then s.weapon, s.weapon_name = p.weapon, p.weapon_name end
                if p.upgrade and s.upgrade == nil then s.upgrade = p.upgrade end -- mejora del Armero (Spec 016 R10)
                if p.plata and p.plata > 0 and s.plata == nil then s.plata, s.shots = p.plata, p.shots end
                if p.shielded ~= nil and s.shielded == nil then s.shielded = p.shielded end
            end
        elseif ev.type == "lasso_resist" then
            s.lasso_resist = true -- Respiro (Spec 015 R1.3): el blanco está suelto, el Lazo no sujeta
        elseif ev.type == "trait" and ev.trait == "double_first_slot" then
            s.twice = true
        elseif ev.type == "trait" and ev.trait == "chain_bonus" then
            s.chain = ev.amount
        elseif ev.type == "trait" and ev.trait == "cross_rounds" then
            -- { kind = "shield", "barrel" o "damage", amount }: lo que suma el rasgo de Juana (una vez por resolución)
            s.cross = { kind = ev.kind, amount = (s.cross and s.cross.amount or 0) + ev.amount }
        elseif ev.type == "shield" or ev.type == "heal" or ev.type == "fuse" then
            s[ev.type] = (s[ev.type] or 0) + ev.amount
            if ev.type == "shield" and ev.parts and ev.parts.upgrade and s.upgrade == nil then s.upgrade = ev.parts.upgrade end
            -- turnos de la mecha (1 con la Mecha corta, Spec 012 R3.8)
            if ev.type == "fuse" and not ev.capped then s.fuse_turns = ev.turns end
        end
    end
    return s
end

function M.current(duel, side, slot)
    local shooter = deep_copy(duel:fighter(side))
    local target = deep_copy(duel:fighter(side == "player" and "rival" or "player"))
    local cyl = shooter.cylinder
    if slot then cyl.pointer = slot end
    slot = cyl.pointer
    if shooter.lassoed then return { lassoed = true, slot = slot } end
    local bullet = cyl:live(slot)
    if not bullet then return { click = true, slot = slot } end
    local saloon = Duel.saloon_amount(shooter.bonus, bullet, slot)
    local events = Duel.resolve_shot(shooter, target, bullet, slot)
    local s = summarize(events, shooter.side, bullet, slot)
    s.saloon = saloon
    return s
end

-- Preview.volley(duel, side, n): qué haría ahora un disparo de `n` recámaras seguidas de `side`
-- (Trilladora, Spec 009 R8), sin hacerlo. Resuelve cada recámara con Duel.shot_events sobre copias
-- de los dos combatientes, en orden, con lo que deja la anterior (escudo, Rebote, lazo, gasto).
-- n se recorta como en el duelo (Duel.volley_count) y se corta si un lado cae a 0.
-- Devuelve { count, shots = { { slot, bullet, spent, lassoed, total } }, total, absorbed, dodged,
-- shield, heal }: total = daño bruto de todas (como Preview.current); absorbed y dodged = lo que
-- paran el escudo y la Esquiva del blanco; shield y heal = lo que gana el tirador (nil si nada).
function M.volley(duel, side, n)
    local shooter = deep_copy(duel:fighter(side))
    local target = deep_copy(duel:fighter(side == "player" and "rival" or "player"))
    n = Duel.volley_count(shooter.cylinder, n or 1)
    local cap = duel:first_turn_cap(side) -- primer turno (Spec 015 R2.3): se recorta como el disparo
    if cap then n = math.min(n, cap) end
    local out = { count = n, shots = {}, total = 0, absorbed = 0, dodged = 0 }
    for k = 1, n do
        local events = Duel.shot_events(shooter, target, k, n)
        local fire = events[1]
        local s = summarize(events, shooter.side, fire.bullet, fire.slot)
        out.shots[k] = { slot = fire.slot, bullet = fire.bullet, spent = fire.was_spent or false,
            lassoed = fire.lassoed or false, total = s.total, lasso_resist = s.lasso_resist }
        out.total = out.total + s.total
        for _, h in ipairs(s.hits) do
            out.absorbed = out.absorbed + (h.absorbed or 0)
            out.dodged = out.dodged + (h.dodged or 0)
        end
        if s.shield then out.shield = (out.shield or 0) + s.shield end
        if s.heal then out.heal = (out.heal or 0) + s.heal end
        if shooter.hp <= 0 or target.hp <= 0 then break end
    end
    return out
end

-- Preview.plan(bullets, opts): modificadores por orden del tambor y nominal de cada recámara, para
-- la carga y para "Luego"/"Después". No es un pronóstico del duelo: supone una vuelta en orden.
-- bullets: lista de recámaras (id o false). opts = { trait, chain_bonus, bonus = {bullet_id, amount, slot}, upgrades = { bala = suma } (Armero),
-- spent = { [i] = true }, target_shield } (todo opcional; target_shield 0 por defecto).
-- Devuelve una lista del tamaño del tambor: false en recámaras vacías o gastadas; en las demás
--   { slot, bullet, rebote_from, rebote, chain, saloon, twice, weapon, gives_to, nominal }
-- weapon: daño por arma que lleva la bala con opts.weapon (Spec 014 R2.4; nil si no cambia nada).
-- rebote_from/rebote: recámara del Rebote que le da su bonus y cuánto (nil si no recibe).
-- gives_to (solo Rebote): receptora de su bonus = primera recámara posterior, dando la vuelta, con
-- bala viva que gasta el bonus (Bullets.consumes_bonus); puede ser el mismo Rebote.
-- chain: +N de El Predicador si la recámara anterior tiene viva la misma bala (un clic rompe la
-- cadena). saloon: lo que suma Saloon. twice: recámara 1 de El Chico. La Plata del plan cuenta los
-- disparos de las recámaras anteriores de la vuelta en orden (no se sabe el giro). nominal: resumen como el de current, con Duel.resolve_shot sobre un tirador hipotético
-- (next_bonus = el Rebote que recibe, last_fired = la bala anterior si es igual) y un blanco con
-- target_shield y salud de sobra.
-- opts.cylinder (opcional): tambor de la carga (Cylinder) para que el tirador hipotético vea los
-- combos como en el duelo (Combos.find en Duel.resolve_shot). Sin él no hay combos (D-134).
-- opts.weapon (opcional): arma del tirador (id o tabla de src/data/weapons.lua) para los combos de
-- ese arma (Spec 013 R3); sin ella, los de la base. También da el daño por arma (damage_mod); sin
-- arma, opts.damage_mod y opts.damage_mod_name (los del combatiente) hacen lo mismo.
-- fuse_turns: turnos de la mecha si un combo los cambia (Mecha corta, Spec 012 R3); nil si no.
local BIG_HP = 1000

function M.plan(bullets, opts)
    opts = opts or {}
    local spent = opts.spent or {}
    local n = #bullets
    local live = {}
    for i = 1, n do
        live[i] = bullets[i] and not spent[i] and bullets[i] or nil
    end
    local function ahead(i, k) return (i - 1 + k) % n + 1 end
    local w = type(opts.weapon) == "string" and Weapons[opts.weapon] or opts.weapon

    local plan, from = {}, {}
    for i = 1, n do
        if live[i] == "rebote" then
            for k = 1, n do
                local j = ahead(i, k)
                if live[j] and Bullets.consumes_bonus(live[j]) then
                    from[j] = i
                    break
                end
            end
        end
    end
    local shots = 0 -- disparos propios de la vuelta en orden hasta la recámara anterior (Plata, Spec 016 R5)
    for i = 1, n do
        local id = live[i]
        if not id then
            plan[i] = false
        else
            local prev = live[ahead(i, n - 1)]
            local shooter = {
                side = "player", hp = 1, max_hp = BIG_HP, shield = 0, burn_turns = 0, fuses = {},
                next_bonus = from[i] and Effects.find("rebote", "next_bonus").amount or 0,
                trait = opts.trait, chain_bonus = opts.chain_bonus, bonus = opts.bonus,
                upgrades = opts.upgrades, -- mejoras del Armero (Spec 015 R13)
                last_fired = prev == id and id or nil, dodge = false, lassoed = false,
                cylinder = opts.cylinder, weapon_id = opts.weapon,
                damage_mod = opts.damage_mod or (w and w.damage_mod) or 0,
                damage_mod_name = opts.damage_mod_name or (w and w.damage_mod_name),
                shots_since_reload = shots,
            }
            local target = {
                side = "rival", hp = BIG_HP, max_hp = BIG_HP, shield = opts.target_shield or 0,
                burn_turns = 0, fuses = {}, next_bonus = 0, dodge = false, lassoed = false,
            }
            local volley_shield
            if id == "fogueo" and w and w.volley_shield then
                local both = deep_copy(shooter)
                both.volley_shield = w.volley_shield
                Duel.resolve_shot(both, deep_copy(target), id, i, nil, 2)
                volley_shield = both.shield
            end
            local events = Duel.resolve_shot(shooter, target, id, i)
            shots = shooter.shots_since_reload
            local s = summarize(events, "player", id, i)
            s.volley_shield = volley_shield
            s.saloon = Duel.saloon_amount(opts.bonus, id, i)
            plan[i] = {
                slot = i, bullet = id,
                rebote_from = from[i], rebote = from[i] and Effects.find("rebote", "next_bonus").amount or nil,
                chain = s.chain, saloon = s.saloon, twice = s.twice, weapon = s.weapon,
                fuse_turns = s.fuse_turns ~= Effects.find("dinamita", "fuse").turns and s.fuse_turns or nil,
                nominal = s,
            }
        end
    end
    for j, i in pairs(from) do plan[i].gives_to = j end
    return plan
end

return M
