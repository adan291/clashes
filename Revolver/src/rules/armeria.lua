-- Armería (Spec 017 R1 a R4, D-196 a D-199). Reglas puras: sin love.graphics, love.audio ni love.window.
-- Apunta lo que el jugador ha visto (balas, armas y combos) y da las listas de cada pestaña. No cambia
-- ninguna partida: solo lee eventos y estados.
--
--   seen = { bullet = { [id] = true }, weapon = { ... }, combo = { ... } }
--   Armeria.empty() / Armeria.start(seen)      conjuntos vacíos / con lo visto desde el principio
--   Armeria.note_bullets(seen, ids)            balas de la cartuchera, ofertas y sorteos
--   Armeria.note_weapon(seen, id)              arma que lleva cualquiera de los dos lados en un duelo
--   Armeria.note_events(seen, events)          balas resueltas por cualquier lado y eventos `combo`
--   Armeria.note_loadout(seen, bullets, weapon) combos que monta una carga cerrada con esa arma
--   Armeria.derive(seen)                       combos que dependen de balas vistas (Cuenta larga)
--   Armeria.entries(kind) / Armeria.count(seen, kind)   lista ordenada de una pestaña / vistas y total
--   Armeria.merge(into, from)                  une dos conjuntos (cambia `into`; devuelve `into` y si cambió algo)
--   Armeria.migrated(progress)                 lo visto de un guardado anterior a la versión 5 (R4.3)
local Data = require("src.data.armeria")
local Weapons = require("src.data.weapons")
local Combos = require("src.data.combos")
local Balance = require("src.data.run")
local CombosRules = require("src.rules.combos")
local Cylinder = require("src.rules.cylinder")

local M = {}

M.KINDS = { "bullet", "weapon", "combo" }

function M.empty()
    return { bullet = {}, weapon = {}, combo = {} }
end

local function sorted_keys(t)
    local out = {}
    for k in pairs(t) do out[#out + 1] = k end
    table.sort(out)
    return out
end

-- Listas de cada pestaña, sacadas de los datos (R1.4). Se guardan: los datos no cambian en la partida.
local cache = {}

local function build(kind)
    local out, seen = {}, {}
    local function add(id)
        if id and not seen[id] then seen[id] = true; out[#out + 1] = id end
    end
    if kind == "bullet" then
        for _, id in ipairs(Data.start_seen.bullet) do add(id) end
        for _, id in ipairs(Balance.reward_pool) do add(id) end
        for _, wid in ipairs(Weapons.order) do
            for _, id in ipairs(Balance.weapon_pool[wid] or {}) do add(id) end
        end
    elseif kind == "weapon" then
        for _, id in ipairs(Weapons.order) do add(id) end
    elseif kind == "combo" then
        for _, id in ipairs(Combos.order) do add(id) end
        for _, wid in ipairs(Weapons.order) do add(Combos.own and Combos.own[wid]) end
        for _, id in ipairs(sorted_keys(Data.extra_combos)) do add(id) end
    else
        error("pestaña desconocida: " .. tostring(kind), 2)
    end
    return out
end

-- Copia de la lista ordenada de la pestaña: "bullet", "weapon" o "combo".
function M.entries(kind)
    cache[kind] = cache[kind] or build(kind)
    local out = {}
    for i, id in ipairs(cache[kind]) do out[i] = id end
    return out
end

function M.count(seen, kind)
    local n, total = 0, 0
    for _, id in ipairs(M.entries(kind)) do
        total = total + 1
        if seen[kind][id] then n = n + 1 end
    end
    return n, total
end

-- Combos de la regla fuera de combos.lua: se ven cuando están vistas todas sus balas (R2.4).
function M.derive(seen)
    for id, c in pairs(Data.extra_combos) do
        local all = true
        for _, b in ipairs(c.seen_with) do
            if not seen.bullet[b] then all = false end
        end
        if all then seen.combo[id] = true end
    end
    return seen
end

function M.start(seen)
    for _, kind in ipairs(M.KINDS) do
        for _, id in ipairs(Data.start_seen[kind] or {}) do seen[kind][id] = true end
    end
    return M.derive(seen)
end

function M.note_bullets(seen, ids)
    for _, id in ipairs(ids or {}) do
        if id then seen.bullet[id] = true end
    end
    return M.derive(seen)
end

function M.note_weapon(seen, id)
    if id then seen.weapon[id] = true end
    return seen
end

-- Una bala cuenta al resolverse (evento `fire` con bala), de cualquier lado. El clic de un tirador
-- con Lazo (`fire` con lassoed) y las recámaras vacías (bullet nil) no cuentan.
function M.note_events(seen, events)
    for _, e in ipairs(events or {}) do
        if e.type == "fire" and e.bullet and not e.lassoed then
            seen.bullet[e.bullet] = true
        elseif e.type == "combo" and e.combo then
            seen.combo[e.combo] = true
        end
    end
    return M.derive(seen)
end

-- Combos que monta una carga cerrada (R2.4): los mismos que dibuja la carga (Combos.links).
-- weapon: id o tabla de src/data/weapons.lua.
function M.note_loadout(seen, bullets, weapon)
    local w = type(weapon) == "string" and Weapons[weapon] or weapon
    if type(w) ~= "table" or not w.capacity then return seen end
    local cyl = Cylinder.new(bullets, w.capacity, w.circular)
    for _, l in ipairs(CombosRules.links(cyl, w.independent_barrels, w)) do
        seen.combo[l.combo] = true
    end
    return seen
end

-- Une `from` en `into` (conjuntos). Un id que ya no existe en los datos se conserva (R4.4).
function M.merge(into, from)
    local changed = false
    for _, kind in ipairs(M.KINDS) do
        for id, on in pairs((from or {})[kind] or {}) do
            if on and not into[kind][id] then into[kind][id] = true; changed = true end
        end
    end
    return M.derive(into), changed
end

local function top_of(best)
    local top = 0
    for _, n in pairs(best or {}) do top = math.max(top, n) end
    return top
end

-- Balas de arma de un arma bloqueada y combos propios de armas bloqueadas, según las mejores rachas.
local function locked_ids(best)
    local top = top_of(best)
    local bullets, combos, weapons = {}, {}, {}
    for _, wid in ipairs(Weapons.order) do
        if (Weapons[wid].unlock_streak or 0) > top then
            weapons[wid] = true
            for _, id in ipairs(Balance.weapon_pool[wid] or {}) do bullets[id] = true end
            local own = Combos.own and Combos.own[wid]
            if own then combos[own] = true end
        end
    end
    return { bullet = bullets, weapon = weapons, combo = combos }
end

-- Lo visto de un guardado de versión 1 a 4 (R4.3). Con alguna partida (stats.games o alguna mejor
-- racha mayor que 0): todo salvo las armas aún bloqueadas, sus balas y sus combos propios. Sin
-- ninguna: solo el equipo inicial. `progress` lleva best y stats.
function M.migrated(progress)
    local seen = M.start(M.empty())
    local best = progress.best or {}
    local played = ((progress.stats or {}).games or 0) > 0 or top_of(best) > 0
    if not played then return seen end
    local locked = locked_ids(best)
    for _, kind in ipairs(M.KINDS) do
        for _, id in ipairs(M.entries(kind)) do
            if not locked[kind][id] then seen[kind][id] = true end
        end
    end
    return M.derive(seen)
end

-- Arma de la que es una bala de arma, o nil.
function M.weapon_of_bullet(id)
    for _, wid in ipairs(Weapons.order) do
        for _, b in ipairs(Balance.weapon_pool[wid] or {}) do
            if b == id then return wid end
        end
    end
    return nil
end

-- Combos en los que entra una bala, en el orden de la pestaña (R1.5).
function M.combos_of_bullet(id)
    local out = {}
    for _, cid in ipairs(M.entries("combo")) do
        local c = Combos[cid]
        local extra = Data.extra_combos[cid]
        if c and (c.bullet == id or c.neighbor == id) then
            out[#out + 1] = cid
        elseif extra then
            for _, b in ipairs(extra.pair) do
                if b == id then out[#out + 1] = cid; break end
            end
        end
    end
    return out
end

-- Las dos balas de la pareja de un combo (la segunda es nil en los de posición o con hueco).
function M.pair_of(cid)
    local c = Combos[cid]
    if c then return c.bullet, c.neighbor end
    local extra = Data.extra_combos[cid]
    if extra then return extra.pair[1], extra.pair[2] end
    return nil
end

-- Armas que cambian, quitan o tienen como propio un combo, en el orden de las armas, con su efecto:
-- { weapon = id, own = true } | { weapon = id } (con variante o quitado).
function M.weapons_of_combo(cid)
    local out = {}
    local c = Combos[cid]
    if not c then return out end
    for _, wid in ipairs(Weapons.order) do
        if Combos.own and Combos.own[wid] == cid then
            out[#out + 1] = { weapon = wid, own = true }
        elseif c.weapons and c.weapons[wid] ~= nil then
            out[#out + 1] = { weapon = wid }
        end
    end
    return out
end

return M
