-- Partida completa: personaje, carga, duelo 1, recompensa, carga, duelo 2, final. Reglas puras.
--
--   local run = Run.new("chico", semilla)      -- fase "load" del duelo 1
--   run:loadout():place(6, "plomo")            -- edita la carga (src/rules/loadout.lua)
--   local ev = run:close_and_spin()            -- valida, guarda la carga y empieza run.duel
--   ... se juega run.duel con sus acciones ...
--   run:finish_duel()                          -- cuando run.duel:is_over(); pasa a recompensa o final
--   run:reward_options()                       -- 3 ids de bala distintos (fase "reward")
--   run:choose_reward(bala, descarte)          -- añade a la cartuchera; pasa a "load"
--   run:skip_reward()                          -- pasa a "load" sin cambiar la cartuchera
-- Fases: "load", "duel", "reward", "over". Al final, run.result = "won" o "lost".
-- Al ganar un duelo se recupera Balance.heal_between_duels de salud, sin pasar del máximo
-- (run.healed guarda cuánto); el resto pasa al duelo siguiente (DISENO.md, D-014).
-- run.bandolier es la cartuchera; run.bullets, la última carga cerrada (o la inicial antes
-- del primer duelo). La carga de cada duelo empieza con la anterior (R2.3).
local Rng = require("src.rules.rng")
local Duel = require("src.rules.duel")
local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Balance = require("src.data.run")

local M = {}
M.__index = M

local function check_phase(self, phase, what)
    if self.phase ~= phase then
        error(what .. " (fase " .. self.phase .. ")", 3)
    end
end

-- Abre la fase de carga partiendo de la última carga (las balas que falten quedan vacías).
local function open_load(self)
    self.duel = nil
    self.load = Loadout.new(self.bandolier, self.bullets)
    self.phase = "load"
    self.rival_id = Rivals.order[self.duel_index] -- rival del duelo que se carga
end

function M.new(character_id, seed)
    local c = Characters[character_id]
    if not c or type(c) ~= "table" or not c.bullets or not c.bandolier then
        error("personaje desconocido: " .. tostring(character_id), 2)
    end
    local self = setmetatable({}, M)
    self.rng = Rng.new(seed)
    self.character = c
    self.hp = c.hp
    self.bandolier = Bandolier.new(c.bandolier)
    self.bullets = {}
    for i = 1, Loadout.SLOTS do self.bullets[i] = c.bullets[i] or false end
    self.duel_index = 1
    self.result = nil
    self.reward = nil
    open_load(self)
    return self
end

-- Carga editable del duelo siguiente (solo en fase "load").
function M:loadout()
    check_phase(self, "load", "no se está cargando el tambor")
    return self.load
end

-- Cierra la carga y empieza el duelo (Duel.new hace el giro inicial). Devuelve sus eventos.
-- Si la carga no es válida devuelve nil y el motivo, sin cambiar nada (R2.4).
function M:close_and_spin()
    check_phase(self, "load", "no se está cargando el tambor")
    if not self.load:is_valid() then
        return nil, "carga no válida"
    end
    self.bullets = self.load:bullets()
    self.load = nil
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
    check_phase(self, "reward", "no hay recompensa ahora")
    return { unpack(self.reward) }
end

local function next_load(self)
    self.reward = nil
    self.duel_index = self.duel_index + 1
    open_load(self)
end

-- Añade la bala ofrecida a la cartuchera y pasa a la carga del duelo siguiente.
-- Con la cartuchera llena, discard es la posición (1..tamaño) de la bala que sale; si no está
-- llena, discard debe ser nil. Una llamada no válida lanza error sin cambiar nada (R1.3).
function M:choose_reward(bullet_id, discard)
    check_phase(self, "reward", "no hay recompensa ahora")
    local offered = false
    for _, id in ipairs(self.reward) do
        if id == bullet_id then offered = true end
    end
    if not offered then error("bala no ofrecida: " .. tostring(bullet_id), 2) end
    local b = self.bandolier
    if b:is_full() then
        if type(discard) ~= "number" or discard < 1 or discard > b:size() or discard % 1 ~= 0 then
            error("cartuchera llena: indica qué bala sale (1.." .. b:size() .. ")", 2)
        end
        b:remove(discard)
    elseif discard ~= nil then
        error("la cartuchera no está llena: no hace falta descartar", 2)
    end
    b:add(bullet_id)
    next_load(self)
end

function M:skip_reward()
    check_phase(self, "reward", "no hay recompensa ahora")
    next_load(self)
end

-- Datos simples (R1.4): personaje, cartuchera y carga (la que se edita en fase "load"; si no,
-- la última cerrada).
function M:to_data()
    local load = self.load and self.load:to_data() or {}
    if not self.load then
        for i = 1, Loadout.SLOTS do load[i] = self.bullets[i] end
    end
    return {
        character = self.character.id,
        bandolier = self.bandolier:to_data(),
        load = load,
    }
end

return M
