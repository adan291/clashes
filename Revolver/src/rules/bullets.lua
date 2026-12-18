-- Resolución de balas. Reglas puras: sin love.graphics/audio/window.
--
-- resolve(id, ctx) -> lista de eventos. ctx = { shooter = c, target = c }, donde cada
-- combatiente es una tabla { side, hp, max_hp, shield, burn_turns, fuses, next_bonus, cylinder,
-- dodge, lassoed }. dodge = Esquiva pendiente; lassoed = su siguiente disparo es clic (Lazo).
-- Muta shooter y target. No emite "fire" (lo emite el duelo) ni decide el fin del duelo.
-- ctx.volley_of: recámaras del disparo en curso (1 por defecto); lo lee Postas.
--
-- Orden de cálculo del daño: base, más bonificaciones (Rebote), menos escudo, a la salud.
-- El bonus de Rebote lo consumen solo las balas que hacen daño en el momento del disparo.
local Data = require("src.data.bullets")

local M = {}

-- Aplica un golpe: el escudo absorbe primero, el resto va a la salud. Devuelve el evento.
-- Esquiva pendiente (target.dodge, D-048): anula el golpe entero antes del escudo, sea de bala,
-- quemadura o mecha; el evento lleva amount = 0, absorbed = 0 y dodged = daño anulado.
function M.deal_damage(target, amount)
    if target.dodge and amount > 0 then
        target.dodge = false
        return { type = "damage", target = target.side, amount = 0, absorbed = 0, dodged = amount }
    end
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

-- ctx.extra: suma al número de la bala (cadena de El Predicador, D-041). Por defecto 0.
local function extra(ctx)
    return ctx.extra or 0
end

-- Golpe con desglose: el evento lleva parts = { base, rebote, extra } (spec 005), con
-- base + rebote + extra = daño bruto (amount + absorbed + dodged). Devuelve el evento.
local function hit(ctx, events, base)
    local rebote, ex = take_bonus(ctx.shooter), extra(ctx)
    local ev = M.deal_damage(ctx.target, base + rebote + ex)
    ev.parts = { base = base, rebote = rebote, extra = ex }
    events[#events + 1] = ev
    return ev
end

local resolvers = {}

function resolvers.plomo(ctx, events, d)
    hit(ctx, events, d.damage)
end

function resolvers.fogueo(ctx, events, d)
    local amount = d.shield + extra(ctx)
    ctx.shooter.shield = ctx.shooter.shield + amount
    events[#events + 1] = { type = "shield", target = ctx.shooter.side, amount = amount,
        parts = { base = d.shield, extra = extra(ctx) } }
end

function resolvers.rebote(ctx, events, d)
    hit(ctx, events, d.damage) -- consume el bonus anterior antes de dejar el nuevo
    ctx.shooter.next_bonus = d.next_bonus
end

function resolvers.doble(ctx, events, d)
    local rebote, ex = take_bonus(ctx.shooter), extra(ctx) -- bonus y cadena, al primer impacto
    for i = 1, d.hits do
        local r, e = (i == 1 and rebote or 0), (i == 1 and ex or 0)
        local ev = M.deal_damage(ctx.target, d.damage + r + e)
        ev.parts = { base = d.damage, rebote = r, extra = e }
        events[#events + 1] = ev
    end
end

function resolvers.fuego(ctx, events, d)
    hit(ctx, events, d.damage)
    -- D-152: las quemaduras de Fuego se suman hasta burn_max turnos (antes se renovaba).
    ctx.target.burn_turns = math.min(d.burn_max or d.burn_turns, ctx.target.burn_turns + d.burn_turns)
    events[#events + 1] = { type = "burn", target = ctx.target.side, turns = ctx.target.burn_turns, amount = d.burn_damage }
end

function resolvers.dinamita(ctx, events, d)
    -- La mecha vive en el tirador (cuenta sus turnos); al agotarse daña al rival.
    -- Tope de mechas activas (R6.1): con max_fuses encendidas, la nueva no prende (evento capped).
    -- ctx.fuse_turns: duración de la mecha si un combo la cambia (Mecha corta, Spec 012 R3).
    -- El tope del arma del tirador (shooter.max_fuses, Spec 013 R1.6) manda sobre el de la bala.
    local fuses = ctx.shooter.fuses
    local turns = ctx.fuse_turns or d.fuse_turns
    local max = ctx.shooter.max_fuses or d.max_fuses
    if max and #fuses >= max then
        events[#events + 1] = { type = "fuse", target = ctx.target.side, turns = turns, amount = 0,
            capped = true, max = max }
        return
    end
    -- ctx.countdown (Cuenta atrás, Spec 013 R3.5): la mecha estalla cuando su tirador recarga.
    local amount = d.fuse_damage + extra(ctx)
    fuses[#fuses + 1] = { turns = turns, damage = amount, countdown = ctx.countdown or nil }
    events[#events + 1] = { type = "fuse", target = ctx.target.side, turns = turns, amount = amount,
        parts = { base = d.fuse_damage, extra = extra(ctx) }, countdown = ctx.countdown or nil }
end

function resolvers.punta_hueca(ctx, events, d)
    local shielded = ctx.target.shield > 0
    local ev = hit(ctx, events, shielded and d.damage or d.damage_no_shield)
    ev.parts.shielded = shielded
end

-- Suma per_empty por cada recámara vacía o gastada del tirador (sin la que dispara), hasta
-- max_bonus (D-030). La cadena (ctx.extra) va fuera del tope (D-041). El duelo pasa la cuenta en ctx.dead_slots; si falta, se cuenta en el tambor.
function resolvers.plata(ctx, events, d)
    local dead = ctx.dead_slots
    if not dead then
        local cyl = ctx.shooter.cylinder
        dead = cyl:empty_count() + cyl:spent_count()
    end
    local plata = math.min(d.per_empty * dead, d.max_bonus)
    local ev = hit(ctx, events, d.damage + plata)
    ev.parts.base = d.damage -- el bonus de recámaras va aparte: base + rebote + extra + plata
    ev.parts.plata = plata
    ev.parts.dead = dead
end

-- Esquiva: deja una esquiva pendiente en el tirador. No se acumula: con una pendiente, el evento
-- lleva already = true y no cambia nada. La cadena de El Predicador no le suma nada.
function resolvers.esquiva(ctx, events)
    local s = ctx.shooter
    events[#events + 1] = { type = "dodge", target = s.side, already = s.dodge and true or nil }
    s.dodge = true
end

-- Whisky: cura heal (+ cadena) sin pasar del máximo. amount = lo curado de verdad.
function resolvers.whisky(ctx, events, d)
    local s = ctx.shooter
    local healed = math.max(0, math.min(d.heal + extra(ctx), (s.max_hp or s.hp) - s.hp))
    s.hp = s.hp + healed
    events[#events + 1] = { type = "heal", target = s.side, amount = healed,
        parts = { base = d.heal, extra = extra(ctx) } }
end

-- Lazo: daño y el blanco queda enlazado: su siguiente disparo es clic (lo aplica el duelo).
-- El lazo se pone aunque una Esquiva anule el daño. No se acumula (already = true).
function resolvers.lazo(ctx, events, d)
    hit(ctx, events, d.damage)
    local tg = ctx.target
    events[#events + 1] = { type = "lasso", target = tg.side, already = tg.lassoed and true or nil }
    tg.lassoed = true
end

-- Balas de arma (Spec 012 R5). Lo que depende del disparo entero o del tambor (recarga gratis del
-- Cierre, quemadura de la Metralla, giro devuelto del Trébol) lo aplica el duelo; aquí solo el impacto.
-- Postas: en un disparo de 2 o más recámaras (ctx.volley_of, "descarga doble") emite
-- { type = "bullet_effect", who, effect = "triple", hits } y hace hits_double impactos de damage,
-- cada uno contra el escudo que quede; el bonus de Rebote y la cadena, al primero (como Doble).
function resolvers.postas(ctx, events, d)
    if (ctx.volley_of or 1) < 2 then
        hit(ctx, events, d.damage)
        return
    end
    events[#events + 1] = { type = "bullet_effect", who = ctx.shooter.side, effect = "triple", hits = d.hits_double }
    local rebote, ex = take_bonus(ctx.shooter), extra(ctx)
    for i = 1, d.hits_double do
        local r, e = (i == 1 and rebote or 0), (i == 1 and ex or 0)
        local ev = M.deal_damage(ctx.target, d.damage + r + e)
        ev.parts = { base = d.damage, rebote = r, extra = e }
        events[#events + 1] = ev
    end
end

function resolvers.cierre(ctx, events, d)
    hit(ctx, events, d.damage)
end

function resolvers.metralla(ctx, events, d)
    hit(ctx, events, d.damage)
end

function resolvers.trebol(ctx, events, d)
    hit(ctx, events, d.damage)
end

-- Balas cuyo resolutor gasta el bonus de Rebote (las que hacen daño al disparar). Una prueba
-- lo contrasta con cada resolutor: si se añade una bala, hay que ponerla aquí si lo gasta.
local CONSUMES = { plomo = true, rebote = true, doble = true, fuego = true, punta_hueca = true, plata = true, lazo = true,
    postas = true, cierre = true, metralla = true, trebol = true }

function M.consumes_bonus(id)
    return CONSUMES[id] == true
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
