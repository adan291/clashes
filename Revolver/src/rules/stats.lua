-- Daño por bala a lo largo de la partida, a partir de los eventos "damage" del historial de cada
-- duelo. Sin love.*. Lo usa run.lua (run.damage_by_bullet) y lo muestra final.lua (R8.1).
--
-- Cuenta el daño hecho por `side` (por defecto "player") al otro lado. La quemadura cuenta para
-- Fuego y la mecha para Dinamita (sus eventos llevan cause y no bullet). Daño esquivado o
-- absorbido por el escudo no cuenta (amount ya es el daño real).
local M = {}

M.CAUSE_BULLET = { burn = "fuego", fuse = "dinamita" }

function M.new()
    return { by = {}, order = {} }
end

-- Suma al recuento los eventos de `history`. Devuelve el mismo recuento.
function M.add_damage(tally, history, side)
    side = side or "player"
    for _, e in ipairs(history) do
        if e.type == "damage" and e.source == side and e.target ~= side and (e.amount or 0) > 0 then
            local id = e.bullet or M.CAUSE_BULLET[e.cause]
            if id then
                if not tally.by[id] then
                    tally.by[id] = 0
                    tally.order[#tally.order + 1] = id
                end
                tally.by[id] = tally.by[id] + e.amount
            end
        end
    end
    return tally
end

-- Bala que más daño hizo y cuánto. Empate: la que hizo daño antes. Sin daño: nil, 0.
function M.best_bullet(tally)
    local best, most = nil, 0
    for _, id in ipairs(tally.order) do
        if tally.by[id] > most then best, most = id, tally.by[id] end
    end
    return best, most
end

-- Tus números (Spec 007 R3.2) y trofeos (R3.5) ---------------------------------------------
-- Se guardan como enteros con nombre en `stats` (src/save.lua, stats.<clave>=N):
--   games                  partidas terminadas (racha PvE y desafío del día; la práctica no cuenta)
--   best_<pj>_<arma>       mejor racha con ese personaje y esa arma
--   bosses                 jefes vencidos en total;  boss_<rival> los de ese jefe
--   dmg_<bala>             daño acumulado de esa bala en todas las partidas
--   loss_<rival>           veces que ese rival te ha ganado
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Bullets = require("src.data.bullets")

function M.best_key(character, weapon)
    return "best_" .. character .. "_" .. weapon
end

local function copy(t)
    local out = {}
    for k, v in pairs(t or {}) do out[k] = v end
    return out
end

-- Suma una partida terminada. game = { character, weapon, streak, bosses = {ids},
-- lost_to = id o nil, damage = recuento de M.new }. Devuelve una copia; no toca `stats`.
function M.record(stats, game)
    assert(type(game.character) == "string" and type(game.weapon) == "string", "record: personaje y arma")
    assert(type(game.streak) == "number" and game.streak >= 0, "record: racha")
    local s = copy(stats)
    local function add(key, n) s[key] = (s[key] or 0) + n end
    add("games", 1)
    local key = M.best_key(game.character, game.weapon)
    if game.streak > (s[key] or 0) then s[key] = game.streak end
    for _, id in ipairs(game.bosses or {}) do
        add("bosses", 1)
        add("boss_" .. id, 1)
    end
    if game.lost_to then add("loss_" .. game.lost_to, 1) end
    local tally = game.damage or M.new()
    for _, id in ipairs(tally.order) do add("dmg_" .. id, tally.by[id]) end
    return s
end

-- Mayor valor de las claves prefijo..id para los ids de `ids`, en ese orden (empate: el primero).
local function top(stats, prefix, ids)
    local best, most = nil, 0
    for _, id in ipairs(ids) do
        local n = stats[prefix .. id] or 0
        if n > most then best, most = id, n end
    end
    return best, most
end

local function bullet_ids()
    local ids = {}
    for id in pairs(Bullets) do ids[#ids + 1] = id end
    table.sort(ids) -- orden fijo para los empates
    return ids
end

-- Lo que enseña la pizarra. combos: una fila por personaje de la selección con la mejor racha
-- de cada arma ({ character, streaks = { [arma] = N } }).
function M.board(stats)
    stats = stats or {}
    local b = { games = stats.games or 0, bosses = stats.bosses or 0, combos = {} }
    b.bullet, b.bullet_damage = top(stats, "dmg_", bullet_ids())
    b.nemesis, b.nemesis_wins = top(stats, "loss_", Rivals.order)
    for _, c in ipairs(Characters.order) do
        local row = { character = c, streaks = {} }
        for _, w in ipairs(Weapons.order) do row.streaks[w] = stats[M.best_key(c, w)] or 0 end
        b.combos[#b.combos + 1] = row
    end
    return b
end

-- Jefes de la pared: cada uno con las veces que lo has vencido, en el orden de los datos. Los
-- aspectos de la pared salen de Unlocks.collection (único módulo de reglas que los conoce).
function M.boss_trophies(stats)
    stats = stats or {}
    local list = {}
    for _, id in ipairs(Rivals.bosses.order) do
        list[#list + 1] = { id = id, wins = stats["boss_" .. id] or 0 }
    end
    return list
end

return M
