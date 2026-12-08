-- Resolución de balas. Reglas puras: sin love.graphics/audio/window.
--
-- resolve(id, ctx) -> lista de eventos. ctx = { shooter = c, target = c }, donde cada
-- combatiente es una tabla { side, hp, shield, burn_turns, fuses, next_bonus, cylinder }.
-- Muta shooter y target. No emite "fire" (lo emite el duelo) ni decide el fin del duelo.
--
-- Orden de cálculo del daño: base, más bonificaciones (Rebote), menos escudo, a la salud.
-- El bonus de Rebote lo consumen solo las balas que hacen daño en el momento del disparo.
local Data = require("src.data.bullets")

local M = {}

-- Aplica un golpe: el escudo absorbe primero, el resto va a la salud. Devuelve el evento.
function M.deal_damage(target, amount)
    local absorbed = math.min(target.shield, amount)
    target.shield = target.shield - absorbed
    local dealt = amount - absorbed
    target.hp = math.max(0, target.hp - dealt)
    return { type = "damage", target = target.side, amount = dealt, absorbed = absorbed }
end

-- Toma y consume el bonus pendiente del tirador.
local function take_bonus(shooter)
    local bonus = shooter.next_bonus or 0
    shooter.next_bonus = 0
    return bonus
end

local function hit(ctx, events, base)
    local amount = base + take_bonus(ctx.shooter)
    events[#events + 1] = M.deal_damage(ctx.target, amount)
end

local resolvers = {}

function resolvers.plomo(ctx, events, d)
    hit(ctx, events, d.damage)
end

function resolvers.fogueo(ctx, events, d)
    ctx.shooter.shield = ctx.shooter.shield + d.shield
    events[#events + 1] = { type = "shield", target = ctx.shooter.side, amount = d.shield }
end

function resolvers.rebote(ctx, events, d)
    hit(ctx, events, d.damage) -- consume el bonus anterior antes de dejar el nuevo
    ctx.shooter.next_bonus = d.next_bonus
end

function resolvers.doble(ctx, events, d)
    local bonus = take_bonus(ctx.shooter) -- el bonus se suma al primer impacto
    for i = 1, d.hits do
        local amount = d.damage + (i == 1 and bonus or 0)
        events[#events + 1] = M.deal_damage(ctx.target, amount)
    end
end

function resolvers.fuego(ctx, events, d)
    hit(ctx, events, d.damage)
    ctx.target.burn_turns = d.burn_turns -- se renueva, no se acumula
    events[#events + 1] = { type = "burn", target = ctx.target.side, turns = d.burn_turns, amount = d.burn_damage }
end

function resolvers.dinamita(ctx, events, d)
    -- La mecha vive en el tirador (cuenta sus turnos); al agotarse daña al rival.
    local fuses = ctx.shooter.fuses
    fuses[#fuses + 1] = { turns = d.fuse_turns, damage = d.fuse_damage }
    events[#events + 1] = { type = "fuse", target = ctx.target.side, turns = d.fuse_turns, amount = d.fuse_damage }
end

function resolvers.punta_hueca(ctx, events, d)
    local base = ctx.target.shield > 0 and d.damage or d.damage_no_shield
    hit(ctx, events, base)
end

function resolvers.plata(ctx, events, d)
    hit(ctx, events, d.damage + d.per_empty * ctx.shooter.cylinder:empty_count())
end

-- id nil o false = recámara vacía.
function M.resolve(id, ctx)
    local events = {}
    if not id then
        events[1] = { type = "click" }
        return events
    end
    local resolver = resolvers[id]
    if not resolver then error("bala desconocida: " .. tostring(id), 2) end
    resolver(ctx, events, Data[id])
    return events
end

return M
