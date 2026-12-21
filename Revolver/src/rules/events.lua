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
--               { bonus = pos }  paga cost de salud (debe quedar en 1 o más) y la bala de esa posición de
--               la cartuchera hace +bonus en el duelo siguiente (run.bonus_next_duel; Run:bonus_for lo
--               pasa a Duel.new con la recámara). Va a una sola recámara: la primera de la carga con ese
--               tipo de bala (Spec 016 R3.2). La bala no puede estar en saloon.no_bonus.
--   enterrador: { remove = pos }  quita esa bala para siempre si la cartuchera tiene más de min.
--   armero:     { upgrade = bala, pay_bullet = pos } o { upgrade = bala, pay_hp = true }  mejora esa bala
--               (Balance.events.armero.upgrades) hasta el final de la partida y paga una bala de la
--               cartuchera o max_hp_cost de salud máxima (la actual baja igual, sin pasar de 1).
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
-- min_rarity (opcional, id de rareza; Spec 015 R14, D-172): garantía. Si tras las tiradas normales
-- ninguna bala ofrecida es de esa rareza o mejor y quedan en el grupo balas que lo son, la última
-- ofrecida se cambia por una de ellas (1 tirada más, solo en ese caso, con sus pesos). Sin ninguna
-- en el grupo, el sorteo es el normal.
local function rank(rarity)
    for i, r in ipairs(Rarities.order) do
        if r == rarity then return i end
    end
    return 0
end
function M.draw(count, rng, extra, weights, min_rarity)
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
    if min_rarity and #picks > 0 then
        local floor = rank(min_rarity)
        local function good(id) return rank(BulletData[id].rarity) >= floor end
        for _, id in ipairs(picks) do
            if good(id) then return picks end
        end
        local cand, cw, sum = {}, {}, 0
        for k, id in ipairs(pool) do
            if good(id) then cand[#cand + 1], cw[#cand + 1], sum = id, w[k], sum + w[k] end
        end
        if #cand > 0 then
            local r = rng:random(sum)
            local j = #cand
            for k = 1, #cand do
                r = r - cw[k]
                if r <= 0 then j = k; break end
            end
            picks[#picks] = cand[j]
        end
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
    local pos = choice.bonus
    if not is_int(pos, 1, run.bandolier:size()) then return nil, "bala que no está en la cartuchera" end
    local id = run.bandolier:list()[pos]
    for _, no in ipairs(cfg.no_bonus) do
        if id == no then return nil, "esa bala no tiene número al que sumar" end
    end
    if run.hp - cfg.cost < 1 then return nil, "no te queda salud para pagar" end
    run.hp = run.hp - cfg.cost
    -- Copia concreta (tarea 11): la marca va en la cartuchera y sigue a esa copia; bonus_next_duel.copy
    -- avisa de que, si la copia sale de la cartuchera, el bonus se pierde.
    run.bandolier:set_mark(pos)
    run.bonus_next_duel = { bullet_id = id, amount = cfg.bonus, copy = true }
    return true
end

function apply.enterrador(run, ev, choice)
    local b = run.bandolier
    if b:size() <= Cfg.enterrador.min then return nil, "la cartuchera no baja de " .. Cfg.enterrador.min end
    if not is_int(choice.remove, 1, b:size()) then return nil, "posición no válida" end
    b:remove(choice.remove)
    return true
end

-- Armero (Spec 015 R13, D-171): choice = { upgrade = bala, pay_bullet = pos } o { upgrade = bala,
-- pay_hp = true }. Todas las balas de ese tipo ganan la mejora hasta el final de la partida. Una
-- mejora no se repite; hay que tener esa bala en la cartuchera tras pagar.
function apply.armero(run, ev, choice)
    local cfg = Cfg.armero
    local def = type(choice.upgrade) == "string" and cfg.upgrades[choice.upgrade]
    if not def then return nil, "mejora no válida" end
    run.upgrades = run.upgrades or {}
    if run.upgrades[choice.upgrade] then return nil, "esa mejora ya la tienes" end
    local b = run.bandolier
    if choice.pay_hp == true and choice.pay_bullet == nil then
        local max = Health.max(run)
        if max - cfg.max_hp_cost < 1 then return nil, "no te queda salud máxima para pagar" end
        if b:count(choice.upgrade) == 0 then return nil, "no tienes esa bala" end
        run.max_hp_lost = (run.max_hp_lost or 0) + cfg.max_hp_cost
        run.hp = math.min(math.max(1, run.hp - cfg.max_hp_cost), Health.max(run))
    elseif choice.pay_bullet ~= nil and choice.pay_hp == nil then
        local pos = choice.pay_bullet
        if not is_int(pos, 1, b:size()) then return nil, "posición no válida" end
        if b:size() <= cfg.min_size then return nil, "la cartuchera no baja de " .. cfg.min_size end
        local id = b:list()[pos]
        if b:locked(pos) and b:count(id) <= cfg.min_fixed then
            return nil, "esa bala es fija: no baja de " .. cfg.min_fixed
        end
        if b:count(choice.upgrade) - (id == choice.upgrade and 1 or 0) == 0 then return nil, "no tienes esa bala" end
        b:remove(pos)
    else
        return nil, "indica cómo pagas: una bala o salud máxima"
    end
    run.upgrades[choice.upgrade] = def.amount
    return true
end
function M.apply(run, ev, choice)
    local f = ev and apply[ev.id]
    if not f then return nil, "no hay evento" end
    if type(choice) ~= "table" then return nil, "elección no válida" end
    return f(run, ev, choice)
end

return M
