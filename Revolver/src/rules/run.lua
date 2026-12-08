-- Partida completa: personaje, duelo 1, recompensa, duelo 2, final. Reglas puras.
--
--   local run, ev = Run.new("chico", semilla)  -- empieza el duelo 1 (run.duel)
--   ... se juega run.duel con sus acciones ...
--   run:finish_duel()                          -- cuando run.duel:is_over(); pasa a recompensa o final
--   run:reward_options()                       -- 3 ids de bala distintos (fase "reward")
--   run:choose_reward(bala, recamara)          -- sustituye la recámara 1..6 y empieza el duelo siguiente
--   run:skip_reward()                          -- pasa y empieza el duelo siguiente
-- Fases: "duel", "reward", "over". Al final, run.result = "won" o "lost".
-- Al ganar un duelo se recupera Balance.heal_between_duels de salud, sin pasar del máximo
-- (run.healed guarda cuánto); el resto pasa al duelo siguiente (DISENO.md, D-014).
-- El tambor del jugador se conserva como orden base; cada duelo lo gira de nuevo.
local Rng = require("src.rules.rng")
local Duel = require("src.rules.duel")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Balance = require("src.data.run")

local M = {}
M.__index = M

local function start_duel(self)
    local rival_id = Rivals.order[self.duel_index]
    local c = self.character
    local def = {
        name = c.name,
        hp = self.hp,
        max_hp = c.hp,
        bullets = self.bullets,
        trait = c.trait,
    }
    local d, events = Duel.new(def, Rivals[rival_id], self.rng:random(1000000000))
    self.duel = d
    self.phase = "duel"
    self.rival_id = rival_id
    return events
end

function M.new(character_id, seed)
    local c = Characters[character_id]
    if not c or type(c) ~= "table" or not c.bullets then
        error("personaje desconocido: " .. tostring(character_id), 2)
    end
    local self = setmetatable({}, M)
    self.rng = Rng.new(seed)
    self.character = c
    self.hp = c.hp
    self.bullets = {}
    for i = 1, #c.bullets do self.bullets[i] = c.bullets[i] end
    for i = 1, 6 do
        if self.bullets[i] == nil then self.bullets[i] = false end
    end
    self.duel_index = 1
    self.result = nil
    self.reward = nil
    local events = start_duel(self)
    return self, events
end

-- Cierra el duelo terminado: derrota o último duelo ganado = final; si no, recompensa.
function M:finish_duel()
    if self.phase ~= "duel" or not self.duel:is_over() then
        error("el duelo no ha terminado (fase " .. self.phase .. ")", 2)
    end
    self.hp = math.max(self.duel.player.hp, 0)
    if self.duel.winner ~= "player" then
        self.phase = "over"
        self.result = "lost"
    elseif self.duel_index >= #Rivals.order then
        self.phase = "over"
        self.result = "won"
    else
        self.healed = math.min(self.character.hp, self.hp + Balance.heal_between_duels) - self.hp
        self.hp = self.hp + self.healed
        self.phase = "reward"
        -- 3 distintas al azar (Fisher-Yates parcial sobre una copia del grupo).
        local pool = {}
        for i, id in ipairs(Balance.reward_pool) do pool[i] = id end
        local picks = {}
        for n = 1, math.min(Balance.reward_count, #pool) do
            local j = n + self.rng:random(#pool - n + 1) - 1
            pool[n], pool[j] = pool[j], pool[n]
            picks[n] = pool[n]
        end
        self.reward = picks
    end
end

function M:reward_options()
    if self.phase ~= "reward" then error("no hay recompensa ahora (fase " .. self.phase .. ")", 2) end
    return { unpack(self.reward) }
end

local function next_duel(self)
    self.reward = nil
    self.duel_index = self.duel_index + 1
    return start_duel(self)
end

function M:choose_reward(bullet_id, slot)
    if self.phase ~= "reward" then error("no hay recompensa ahora (fase " .. self.phase .. ")", 2) end
    local offered = false
    for _, id in ipairs(self.reward) do
        if id == bullet_id then offered = true end
    end
    if not offered then error("bala no ofrecida: " .. tostring(bullet_id), 2) end
    if type(slot) ~= "number" or slot < 1 or slot > 6 or slot % 1 ~= 0 then
        error("recámara no válida: " .. tostring(slot), 2)
    end
    self.bullets[slot] = bullet_id
    return next_duel(self)
end

function M:skip_reward()
    if self.phase ~= "reward" then error("no hay recompensa ahora (fase " .. self.phase .. ")", 2) end
    return next_duel(self)
end

return M
