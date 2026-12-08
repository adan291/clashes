-- Duelo entre el jugador y un rival. Reglas puras: sin love.graphics/audio/window.
--
-- Flujo:
--   local d, ev = Duel.new(jugador, rival, semilla)  -- ambos tambores giran; empieza el jugador
--   d:player_spin()      -- gasta un giro (2 por duelo); después debe disparar o volver a girar
--   d:player_choose_spin(i)  -- solo El Tahúr: tras player_spin elige una de dos recámaras
--   d:player_fire()      -- dispara la recámara actual; pasa el turno al rival
--   d:rival_turn()       -- inicio de turno del rival, su disparo e inicio de turno del jugador
-- Cada acción devuelve la lista ordenada de eventos que produjo; d.history guarda todos.
-- Una acción no permitida en la fase actual lanza un error (la UI y el bot consultan can_*).
--
-- Inicio de turno del que va a actuar: quemaduras, mechas y después pierde su escudo.
-- El escudo absorbe también quemaduras y mechas (D-010).
-- El fin se comprueba al terminar cada resolución (un disparo o un inicio de turno completo):
-- si el rival está a 0 gana el jugador, aunque él también esté a 0.
--
-- Definición de combatiente para new(): { name, hp, max_hp, bullets = {6 ids o false}, trait }.
local Rng = require("src.rules.rng")
local Cylinder = require("src.rules.cylinder")
local Bullets = require("src.rules.bullets")
local BulletData = require("src.data.bullets")

local M = {}
M.__index = M

M.SPINS_PER_DUEL = 2
M.VISIBLE = { player = 3, rival = 2 }

local function make_fighter(side, def)
    return {
        side = side,
        name = def.name,
        hp = def.hp,
        max_hp = def.max_hp or def.hp,
        shield = 0,
        burn_turns = 0,
        fuses = {},
        next_bonus = 0,
        cylinder = Cylinder.new(def.bullets),
        trait = def.trait,
    }
end

local function other(side)
    return side == "player" and "rival" or "player"
end

function M:fighter(side)
    return side == "player" and self.player or self.rival
end

-- Añade los eventos a la lista de la acción y al historial.
local function push(self, events, ev)
    events[#events + 1] = ev
    self.history[#self.history + 1] = ev
end

-- Comprueba el fin tras una resolución completa. Devuelve true si el duelo ha terminado.
local function check_end(self, events)
    local winner
    if self.rival.hp <= 0 then
        winner = "player" -- también si el jugador ha caído en la misma resolución
    elseif self.player.hp <= 0 then
        winner = "rival"
    end
    if not winner then return false end
    self.phase = "over"
    self.winner = winner
    push(self, events, { type = "win", who = winner })
    return true
end

-- Inicio de turno de `side`: quemaduras, mechas y pérdida de escudo. Devuelve true si el duelo termina.
local function start_turn(self, events, side)
    local actor = self:fighter(side)
    local foe = self:fighter(other(side))
    self.turn = self.turn + 1
    self.phase = side
    push(self, events, { type = "turn", who = side, turn = self.turn })

    if actor.burn_turns > 0 then
        actor.burn_turns = actor.burn_turns - 1
        local ev = Bullets.deal_damage(actor, BulletData.fuego.burn_damage)
        ev.source = other(side)
        ev.cause = "burn"
        ev.turns_left = actor.burn_turns
        push(self, events, ev)
    end

    local remaining = {}
    for _, fuse in ipairs(actor.fuses) do
        fuse.turns = fuse.turns - 1
        if fuse.turns <= 0 then
            local ev = Bullets.deal_damage(foe, fuse.damage)
            ev.source = side
            ev.cause = "fuse"
            push(self, events, ev)
        else
            push(self, events, { type = "fuse_tick", source = side, target = foe.side, turns_left = fuse.turns })
            remaining[#remaining + 1] = fuse
        end
    end
    actor.fuses = remaining

    if actor.shield > 0 then
        push(self, events, { type = "shield_lost", target = side, amount = actor.shield })
        actor.shield = 0
    end

    return check_end(self, events)
end

local function resolve_bullet(self, events, side, bullet, shooter, target)
    for _, ev in ipairs(Bullets.resolve(bullet, { shooter = shooter, target = target })) do
        ev.source = side
        ev.bullet = bullet
        push(self, events, ev)
    end
end

-- Dispara la recámara actual de `side` contra el otro. Devuelve true si el duelo termina.
-- Rasgo double_first_slot (El Chico): la recámara 1 se resuelve dos veces en el mismo disparo,
-- salvo que el blanco ya esté a 0 tras la primera (D-011).
local function fire(self, events, side)
    local shooter = self:fighter(side)
    local target = self:fighter(other(side))
    local bullet, slot = shooter.cylinder:fire_advance()
    push(self, events, { type = "fire", who = side, slot = slot, bullet = bullet })
    resolve_bullet(self, events, side, bullet, shooter, target)
    if shooter.trait == "double_first_slot" and slot == 1 and target.hp > 0 then
        push(self, events, { type = "trait", who = side, trait = "double_first_slot", slot = slot, bullet = bullet })
        resolve_bullet(self, events, side, bullet, shooter, target)
    end
    return check_end(self, events)
end

function M.new(player_def, rival_def, seed)
    local self = setmetatable({}, M)
    self.rng = Rng.new(seed)
    self.player = make_fighter("player", player_def)
    self.rival = make_fighter("rival", rival_def)
    self.spins_left = M.SPINS_PER_DUEL
    self.turn = 0
    self.phase = "start"
    self.winner = nil
    self.history = {}

    local events = {}
    push(self, events, { type = "spin", who = "player", slot = self.player.cylinder:spin(self.rng) })
    push(self, events, { type = "spin", who = "rival", slot = self.rival.cylinder:spin(self.rng) })
    start_turn(self, events, "player")
    return self, events
end

function M:can_spin()
    return self.phase == "player" and self.spins_left > 0
end

function M:can_fire()
    return self.phase == "player"
end

function M:is_over()
    return self.phase == "over"
end

-- Gasta un giro. Con el rasgo choose_spin (El Tahúr) no mueve el puntero: saca dos recámaras
-- distintas al azar (evento spin_options), pasa a la fase "choose" y espera player_choose_spin(i).
-- El giro automático del inicio del duelo no usa el rasgo (D-011).
function M:player_spin()
    if not self:can_spin() then error("no se puede girar ahora (fase " .. self.phase .. ")", 2) end
    self.spins_left = self.spins_left - 1
    local events = {}
    if self.player.trait == "choose_spin" then
        local size = Cylinder.SIZE
        local a = self.rng:random(size)
        local b = self.rng:random(size - 1)
        if b >= a then b = b + 1 end
        self.spin_options = { a, b }
        self.phase = "choose"
        push(self, events, { type = "spin_options", who = "player", options = { a, b }, spins_left = self.spins_left })
        return events
    end
    local slot = self.player.cylinder:spin(self.rng)
    push(self, events, { type = "spin", who = "player", slot = slot, spins_left = self.spins_left })
    return events
end

function M:can_choose_spin()
    return self.phase == "choose"
end

-- Confirma la opción i (1 o 2) del giro del Tahúr. No gasta otro giro.
function M:player_choose_spin(i)
    if not self:can_choose_spin() then error("no hay giro que elegir (fase " .. self.phase .. ")", 2) end
    local slot = self.spin_options[i]
    if not slot then error("opción de giro no válida: " .. tostring(i), 2) end
    self.player.cylinder.pointer = slot
    self.spin_options = nil
    self.phase = "player"
    local events = {}
    push(self, events, { type = "spin", who = "player", slot = slot, spins_left = self.spins_left, chosen = i })
    return events
end

-- Recámaras que se ven de un lado (R5.3): del jugador la actual y las dos siguientes; del rival la
-- actual y la siguiente (su intención). Lista ordenada de { slot = índice, bullet = id o nil }.
function M:visible(side)
    local cyl = self:fighter(side).cylinder
    local list = {}
    for n = 0, M.VISIBLE[side] - 1 do
        list[#list + 1] = { slot = cyl:index_ahead(n), bullet = cyl:peek(n) }
    end
    return list
end

function M:player_fire()
    if not self:can_fire() then error("no se puede disparar ahora (fase " .. self.phase .. ")", 2) end
    local events = {}
    if not fire(self, events, "player") then
        self.phase = "rival"
    end
    return events
end

-- Turno completo del rival (siempre dispara) y comienzo del turno del jugador.
function M:rival_turn()
    if self.phase ~= "rival" then error("no es el turno del rival (fase " .. self.phase .. ")", 2) end
    local events = {}
    if start_turn(self, events, "rival") then return events end
    if fire(self, events, "rival") then return events end
    start_turn(self, events, "player")
    return events
end

return M
