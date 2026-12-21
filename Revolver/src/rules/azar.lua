-- Racha al azar de La Horca (Spec 017 R6 a R10, D-200 a D-205). Reglas puras: sin love.graphics/audio/window.
--
--   local a = Azar.new(seed)          -- racha 0, primer sorteo hecho; el rival ya ha cogido si elige primero
--   a.player, a.rival, a.weapon       -- ids sorteados del duelo que viene (a.weapon es el arma de los dos)
--   a.pool, a.draft                   -- balas que salen y elección por turnos (src/rules/draft.lua)
--   a.opening                         -- eventos draft_pick del rival antes de tu primera elección
--   local ev = a:pick(index)          -- tu elección; después elige el rival (eventos de los dos), o nil y motivo
--   local run = a:start_duel()        -- tras draft_done: Run en modo "azar" (un solo duelo)
--   a:finish(run)                     -- run en fase "over": ganar suma 1 a a.streak y sortea otra vez; perder pone a.over
--   Azar.replay(seed, a.actions)      -- repite la racha desde su registro
--
-- Orden fijo del azar (todo sale de a.rng, en este orden, en cada duelo; R7.4):
--   1. personaje del jugador                (Characters.order, 1 tirada)
--   2. personaje del rival                  (entre los que quedan si distinct_characters; 1 tirada)
--   3. arma de los dos lados                (Weapons.order, 1 tirada)
--   4. balas que salen                      (Draft.roll: una tirada por bala)
--   5. semilla del duelo                    (rng:random(1000000000), al llamar a start_duel)
-- El rival elige con Bot.draft_pick (sin tiradas) y carga con Bot.load.
--
-- Registro a.actions: { t = "pick", index } por cada elección tuya y, al acabar cada duelo,
-- { t = "duel", actions = <run.actions del duelo> }. No sube nada a ningún servidor (R12.2).
local Rng = require("src.rules.rng")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Draft = require("src.rules.draft")
local Bandolier = require("src.rules.bandolier")
local Armeria = require("src.rules.armeria")
local Replay = require("src.rules.replay")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Data = require("src.data.azar")
local Balance = require("src.data.run")

local M = {}
M.__index = M

local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end

-- Pasos 1 a 4: personajes, arma y balas del duelo que viene, y la elección por turnos nueva.
local function roll_duel(self)
    local options = {}
    for i, id in ipairs(Characters.order) do options[i] = id end
    self.player = table.remove(options, self.rng:random(#options))
    if not Data.distinct_characters then
        options = {}
        for i, id in ipairs(Characters.order) do options[i] = id end
    end
    self.rival = table.remove(options, self.rng:random(#options))
    local weapon = Weapons.order[self.rng:random(#Weapons.order)]
    if self.forced_weapon then weapon = self.forced_weapon end -- solo capturas
    self.weapon = weapon
    self.pool = Draft.roll(self.rng, weapon)
    Armeria.note_bullets(self.seen, self.pool) -- las que salen quedan vistas (R2.2)
    self.draft = Draft.new(self.pool, Data.first_pick, Draft.picks_each(Weapons[weapon]))
    self.opening = {}
    self.run = nil
end

-- El rival elige mientras le toque y quede algo. Devuelve sus eventos.
local function rival_picks(self)
    local events = {}
    while not self.draft.done and self.draft.turn == "rival" do
        local index = Bot.draft_pick(self.draft, "rival", self.rival, self.weapon)
        local ev = self.draft:pick("rival", index)
        for _, e in ipairs(ev) do events[#events + 1] = e end
    end
    return events
end

-- opts.weapon (solo capturas): fuerza el arma del sorteo; el azar se gasta igual.
function M.new(seed, opts)
    local self = setmetatable({}, M)
    self.seed = seed
    self.rng = Rng.new(seed)
    self.streak = 0
    self.over = false
    self.actions = {}
    self.seen = Armeria.start(Armeria.empty())
    self.forced_weapon = opts and opts.weapon or nil
    roll_duel(self)
    self.opening = rival_picks(self)
    return self
end

-- Tu elección. Devuelve los eventos (la tuya y las del rival hasta tu turno) o nil y el motivo.
function M:pick(index)
    if self.over then return nil, "la racha ha terminado" end
    local events, why = self.draft:pick("player", index)
    if not events then return nil, why end
    self.actions[#self.actions + 1] = { t = "pick", index = index }
    for _, e in ipairs(rival_picks(self)) do events[#events + 1] = e end
    return events
end

-- Cartuchera de un lado: la base de Plomo y sus balas elegidas, en ese orden.
function M:bandolier_of(side)
    local out = {}
    for _ = 1, Draft.base(Weapons[self.weapon]) do out[#out + 1] = Data.base_bullet end
    for _, id in ipairs(self.draft.picks[side]) do out[#out + 1] = id end
    return out
end

-- Paso 5 y el Run del duelo. Solo con la elección terminada.
function M:start_duel()
    if self.over then error("la racha ha terminado", 2) end
    if not self.draft.done then error("la elección no ha terminado", 2) end
    if self.run then error("el duelo ya ha empezado", 2) end
    local weapon = Weapons[self.weapon]
    local mine, theirs = self:bandolier_of("player"), self:bandolier_of("rival")
    local max = Balance.bandolier_max + (weapon.bandolier_max_mod or 0)
    local rival_char = Characters[self.rival]
    local load = Bot.load(Bandolier.new(theirs, max), rival_char, weapon.capacity, weapon.shots_per_fire, nil,
        weapon.circular, weapon)
    local duel_seed = self.rng:random(1000000000)
    local run = Run.new(self.player, self.weapon, duel_seed, "azar", {
        bandolier = mine,
        rival = { name = rival_char.name, character = self.rival, weapon = self.weapon, load = load },
        streak = self.streak,
    })
    Armeria.merge(run.seen, self.seen)
    run.azar = self -- para las pantallas (no va en to_data, ni en la foto ni en el registro)
    self.run = run
    return run
end

-- Cierra el duelo terminado: lo apunta en el registro y, si ganó el jugador, suma la racha y sortea otra vez.
-- Devuelve "won" o "lost".
function M:finish(run)
    if run ~= self.run then error("no es el duelo en curso", 2) end
    if run.phase ~= "over" then error("el duelo no ha terminado (fase " .. run.phase .. ")", 2) end
    self.actions[#self.actions + 1] = { t = "duel", actions = copy(run.actions) }
    Armeria.merge(self.seen, run.seen)
    if run.result == "won" then
        self.streak = self.streak + 1
        roll_duel(self)
        self.opening = rival_picks(self)
        return "won"
    end
    self.over = true
    self.run = nil
    return "lost"
end

-- Repite una racha desde su registro. Devuelve la racha repetida o nil, el paso que no encaja y el motivo.
-- opts: lo mismo que M.new.
function M.replay(seed, actions, opts)
    if type(actions) ~= "table" then return nil, 0, "registro no válido" end
    local ok, a = pcall(M.new, seed, opts)
    if not ok then return nil, 0, tostring(a) end
    for i, act in ipairs(actions) do
        local done, why = pcall(function()
            if type(act) ~= "table" then error("acción no válida", 0) end
            if act.t == "pick" then
                local ev, motive = a:pick(act.index)
                if not ev then error(motive, 0) end
            elseif act.t == "duel" and type(act.actions) == "table" then
                local run = a:start_duel()
                for _, step in ipairs(act.actions) do Replay.apply_action(run, step) end
                a:finish(run)
            else
                error("acción desconocida", 0)
            end
        end)
        if not done then return nil, i, tostring(why) end
    end
    return a
end

return M
