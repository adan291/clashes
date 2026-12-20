-- Eventos del camino (Spec 004 R4, D-050). Reglas puras: sin love.*.
--
--   local id = Events.roll(normal_wins, was_boss, previous, rng)  -- nil o "vendedor"/"diligencia"/"saloon"/"enterrador"
--   local ev = Events.open(id, rng)                 -- { id, offer } (offer: ids de bala, o nil)
--   local ok, why = Events.apply(run, ev, choice)   -- true, o nil y motivo sin cambiar nada
--
-- roll: tras una victoria. normal_wins: victorias de la partida contra rivales que no son jefe,
-- contando esta; was_boss: si el rival vencido era jefe. Tras un jefe, nada y sin tirar. Si
-- normal_wins es múltiplo de Balance.events.every, evento seguro: solo la tirada que elige entre
-- los eventos que no son `previous` (Spec 009 R4.1). Si no, 1 tirada de probabilidad
-- (Balance.events.chance) y, si sale, la de elegir. open: el vendedor y la diligencia sacan sus balas distintas de Balance.reward_pool
-- (M.draw: una tirada por bala, con los pesos de rareza normales); el saloon y el enterrador no tiran.
--
-- Elecciones (choice) de cada evento. Las posiciones son de la cartuchera (1..tamaño) antes de
-- aplicar; las de la oferta, 1..#offer. Para no hacer nada, la partida tiene run:skip_event().
--   vendedor:   { swaps = { { give = pos, take = k }, ... } }  hasta Balance.events.vendedor.swaps,
--               posiciones y ofertas sin repetir. Cada par cambia la bala de esa posición por la
--               oferta k, en su sitio.
--   diligencia: { take = k, discard = pos }  coge 1; discard solo (y obligatorio) con la cartuchera llena.
--               { rob = true, discards = { pos, ... } }  pierde rob_cost de salud (sin bajar de 1)
--               y coge las 3; discards = las que salen, exactamente las que no caben (D-025).
--   saloon:     { heal = true }  cura heal sin pasar del máximo.
--               { bonus = bullet_id }  paga cost de salud (debe quedar en 1 o más) y esa bala hace
--               +bonus en el duelo siguiente (run.bonus_next_duel; lo aplica Duel.new). La bala
--               debe estar en la cartuchera y no estar en saloon.no_bonus.
--   enterrador: { remove = pos }  quita esa bala para siempre si la cartuchera tiene más de min.
local Balance = require("src.data.run")
local Health = require("src.rules.health")
local BulletData = require("src.data.bullets")
local Rarities = require("src.data.rarities")

local M = {}

local Cfg = Balance.events

function M.roll(normal_wins, was_boss, previous, rng)
    if was_boss then return nil end
    local forced = normal_wins > 0 and normal_wins % Cfg.every == 0
    if not forced and rng:random(Cfg.chance[2]) > Cfg.chance[1] then return nil end
    local options = {}
    for _, id in ipairs(Cfg.list) do
        if id ~= previous then options[#options + 1] = id end
    end
    return options[rng:random(#options)]
end

-- Pesos normales de cada rareza (rareza -> peso), sacados de src/data/rarities.lua.
function M.normal_weights()
    local w = {}
    for _, r in ipairs(Rarities.order) do w[r] = Rarities[r].weight end
    return w
end
-- `count` balas distintas al azar de Balance.reward_pool (mismo método que la recompensa).
-- extra (opcional): ids que se suman al final del grupo (la recompensa pasa las del arma,
-- Balance.weapon_pool; Spec 012 R5.1). weights (opcional): peso de cada rareza (rareza -> peso);
-- por defecto, los normales; la recompensa de jefe y el botín de Most Wanted pasan
-- Rarities.boss_weights (Spec 014 R4.6). Cada bala pesa lo que pesa su rareza (R4.4); una bala con
-- peso 0 no entra en el grupo. Una tirada por bala ofrecida, rng:random(suma de los pesos que
-- quedan), y se quita la elegida: min(count, tamaño del grupo) tiradas, como antes de las rarezas;
-- con el grupo de 9 o más balas, siempre count. Solo cambia qué balas salen.
function M.draw(count, rng, extra, weights)
    weights = weights or M.normal_weights()
    local pool, w = {}, {}
    local function add(id)
        local rarity = BulletData[id] and BulletData[id].rarity
        local wt = rarity and weights[rarity] or 0
        if wt > 0 then pool[#pool + 1], w[#pool + 1] = id, wt end
    end
    for _, id in ipairs(Balance.reward_pool) do add(id) end
    for _, id in ipairs(extra or {}) do add(id) end
    local total = 0
    for _, x in ipairs(w) do total = total + x end
    local picks = {}
    for n = 1, math.min(count, #pool) do
        local r = rng:random(total)
        local j = #pool
        for k = 1, #pool do
            r = r - w[k]
            if r <= 0 then j = k; break end
        end
        picks[n] = pool[j]
        total = total - w[j]
        table.remove(pool, j)
        table.remove(w, j)
    end
    return picks
end

function M.open(id, rng)
    local cfg = Cfg[id]
    if not cfg then error("evento desconocido: " .. tostring(id), 2) end
    local offer
    if cfg.offer then offer = M.draw(cfg.offer, rng) end
    return { id = id, offer = offer }
end

local function is_int(x, lo, hi)
    return type(x) == "number" and x % 1 == 0 and x >= lo and x <= hi
end

-- Lista de posiciones distintas válidas de la cartuchera, de tamaño exacto n.
local function check_positions(list, size, n)
    if type(list) ~= "table" or #list ~= n then return false end
    local seen = {}
    for _, p in ipairs(list) do
        if not is_int(p, 1, size) or seen[p] then return false end
        seen[p] = true
    end
    return true
end

-- Quita las posiciones (de mayor a menor, para no mover las demás).
local function remove_positions(bandolier, list)
    local sorted = { unpack(list) }
    table.sort(sorted, function(a, b) return a > b end)
    for _, p in ipairs(sorted) do bandolier:remove(p) end
end

local LOCKED = "esa bala es fija: solo la quita el Enterrador" -- D-123
local function any_locked(b, list)
    for _, p in ipairs(list) do if b:locked(p) then return true end end
    return false
end
local apply = {}

function apply.vendedor(run, ev, choice)
    local swaps = choice.swaps
    if type(swaps) ~= "table" or #swaps > Cfg.vendedor.swaps then
        return nil, "cambia hasta " .. Cfg.vendedor.swaps .. " balas"
    end
    local b = run.bandolier
    local gives, takes = {}, {}
    for _, s in ipairs(swaps) do
        if type(s) ~= "table" or not is_int(s.give, 1, b:size()) or not is_int(s.take, 1, #ev.offer) then
            return nil, "cambio no válido"
        end
        if gives[s.give] or takes[s.take] then return nil, "cambio repetido" end
        if b:locked(s.give) then return nil, LOCKED end
        gives[s.give], takes[s.take] = true, true
    end
    for _, s in ipairs(swaps) do b:replace(s.give, ev.offer[s.take]) end
    return true
end

-- Balas que tienen que salir de la cartuchera para asaltar la diligencia (las que no caben).
function M.rob_discards(run, ev)
    local b = run.bandolier
    return math.max(0, b:size() + #ev.offer - b.max)
end

function apply.diligencia(run, ev, choice)
    local b = run.bandolier
    if choice.rob then
        local over = M.rob_discards(run, ev)
        if not check_positions(choice.discards or {}, b:size(), over) then
            return nil, "indica las " .. over .. " balas que salen"
        end
        if any_locked(b, choice.discards or {}) then return nil, LOCKED end
        run.hp = math.max(1, run.hp - Cfg.diligencia.rob_cost)
        remove_positions(b, choice.discards or {})
        for _, id in ipairs(ev.offer) do b:add(id) end
        return true
    end
    if not is_int(choice.take, 1, #ev.offer) then return nil, "bala no ofrecida" end
    if b:is_full() then
        if not is_int(choice.discard, 1, b:size()) then return nil, "cartuchera llena: indica qué bala sale" end
        if b:locked(choice.discard) then return nil, LOCKED end
        b:remove(choice.discard)
    elseif choice.discard ~= nil then
        return nil, "la cartuchera no está llena: no hace falta descartar"
    end
    b:add(ev.offer[choice.take])
    return true
end

function apply.saloon(run, ev, choice)
    local cfg = Cfg.saloon
    if choice.heal == true and choice.bonus == nil then
        run.hp = math.min(Health.max(run), run.hp + cfg.heal)
        return true
    end
    local id = choice.bonus
    if type(id) ~= "string" or run.bandolier:count(id) == 0 then return nil, "bala que no está en la cartuchera" end
    for _, no in ipairs(cfg.no_bonus) do
        if id == no then return nil, "esa bala no tiene número al que sumar" end
    end
    if run.hp - cfg.cost < 1 then return nil, "no te queda salud para pagar" end
    run.hp = run.hp - cfg.cost
    run.bonus_next_duel = { bullet_id = id, amount = cfg.bonus }
    return true
end

function apply.enterrador(run, ev, choice)
    local b = run.bandolier
    if b:size() <= Cfg.enterrador.min then return nil, "la cartuchera no baja de " .. Cfg.enterrador.min end
    if not is_int(choice.remove, 1, b:size()) then return nil, "posición no válida" end
    b:remove(choice.remove)
    return true
end

function M.apply(run, ev, choice)
    local f = ev and apply[ev.id]
    if not f then return nil, "no hay evento" end
    if type(choice) ~= "table" then return nil, "elección no válida" end
    return f(run, ev, choice)
end

return M
