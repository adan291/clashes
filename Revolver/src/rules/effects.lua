-- Catálogo de efectos y su intérprete (Spec 014 R5, D-160). Reglas puras: sin love.graphics/audio/window.
--
-- Una bala de src/data/bullets.lua lleva `effects`, una lista de { kind = "...", campos }. Los datos
-- eligen los efectos y sus números; el momento en que actúa cada efecto lo fija el catálogo (R5.2,
-- opción A, catálogo cerrado). Un efecto nuevo = una entrada en `catalog`, su función aquí y su prueba.
--
-- Momentos (los llama el duelo, siempre en el mismo sitio):
--   resolve        al resolver una recámara (ctx de Bullets.resolve).
--   after_chamber  al terminar una recámara, tras gastarla, aunque alguien haya caído (ctx de
--                  Duel.shot_events; no actúa si la recámara fue un clic por el Lazo).
--   after_shot     al terminar el disparo entero, si nadie ha caído (ctx de weapon_bullet_effects).
-- Los efectos de los combos (src/data/combos.lua) tienen su propio catálogo, combo_catalog, más abajo.
local Data = require("src.data.bullets")
local Combos = require("src.rules.combos")
local UpgradeData = require("src.data.run").events.armero.upgrades

local M = {}

-- Mejora del Armero (Spec 015 R13): lo que suma al efecto `kind` ("damage" o "shield") de la bala
-- `bullet` el tirador (shooter.upgrades: bala -> suma). Sale de src/data/run.lua: la regla no nombra
-- balas. 0 si no hay mejora o si esa mejora es de otro efecto.
function M.upgrade_amount(shooter, bullet, kind)
    local up = bullet and shooter.upgrades and shooter.upgrades[bullet]
    local d = up and UpgradeData[bullet]
    if d and d.effect == kind then return up end
    return 0
end
-- fields: obligatorios; optional: opcionales. Una línea de la guía por efecto (R6.2).
M.catalog = {
    -- Daño al rival: amount por impacto. hits: impactos (1). no_shield: base si el rival no tiene
    -- escudo. per_shot y max_bonus: +per_shot por cada impacto del tirador desde su última recarga
    -- (shooter.shots_since_reload, Spec 016 R5), hasta max_bonus. Todo efecto damage suma sus impactos
    -- a ese contador, hagan daño o no. volley_hits: impactos en un disparo de 2 o más recámaras.
    -- Gasta el bonus de Rebote.
    damage = { moment = "resolve", fields = { "amount" },
        optional = { "hits", "no_shield", "per_shot", "max_bonus", "volley_hits" } },
    -- Escudo propio: amount.
    shield = { moment = "resolve", fields = { "amount" } },
    -- El siguiente disparo con daño del tirador suma amount.
    next_bonus = { moment = "resolve", fields = { "amount" } },
    -- Quema al rival turns turnos (se suman hasta max), amount de daño por turno.
    burn = { moment = "resolve", fields = { "turns", "amount" }, optional = { "max" } },
    -- Mecha: amount de daño al rival a los turns turnos del tirador; como mucho max encendidas.
    fuse = { moment = "resolve", fields = { "turns", "amount" }, optional = { "max" } },
    -- Anula el siguiente daño que reciba el tirador (no se acumula).
    dodge = { moment = "resolve", fields = {} },
    -- Cura amount sin pasar del máximo.
    heal = { moment = "resolve", fields = { "amount" } },
    -- El siguiente disparo del rival es clic (no se acumula).
    lasso = { moment = "resolve", fields = {} },
    -- Si al dispararla no queda bala viva por delante, la siguiente recarga no cuesta el turno.
    -- Mira las balas vivas que le quedan justo tras su recámara (D-162: al terminar la recámara, como
    -- antes de la Spec 014, para no cambiar los eventos).
    -- keep_shots: esa recarga no pone a 0 los disparos de la Plata (Cuenta larga, Spec 016 R6.2).
    free_reload_if_last = { moment = "after_chamber", fields = {}, optional = { "keep_shots" } },
    -- Si todas las recámaras de su disparo (2 o más) hacen daño, quema turns turnos (renueva).
    burn_if_volley_hits = { moment = "after_shot", fields = { "turns", "amount" } },
    -- Si sale en el disparo que sigue a un giro voluntario del turno, devuelve amount giros.
    refund_spin = { moment = "after_shot", fields = { "amount" } },
}

-- Orden fijo de los efectos de after_shot, siempre este. Cada uno actúa una vez por disparo aunque
-- lo lleven varias balas (no se acumula).
M.after_shot_order = { "burn_if_volley_hits", "refund_spin" }

-- Lista de efectos de la bala `id` (vacía si no tiene).
function M.of(id)
    local d = id and Data[id]
    return d and d.effects or {}
end

-- Primer efecto de tipo `kind` de la bala `id`, o nil.
function M.find(id, kind)
    for _, e in ipairs(M.of(id)) do
        if e.kind == kind then return e end
    end
    return nil
end

-- Aplica un golpe: el escudo absorbe primero, el resto va a la salud. Devuelve el evento.
-- Esquiva pendiente (target.dodge, D-048): anula el golpe entero antes del escudo, sea de bala,
-- quemadura o mecha; el evento lleva amount = 0, absorbed = 0 y dodged = daño anulado.
function M.deal_damage(target, amount)
    if target.dodge and amount > 0 then
        target.dodge = false
        return { type = "damage", target = target.side, amount = 0, absorbed = 0, dodged = amount }
    end
    -- El escudo normal absorbe antes que el Barril de Juana (Spec 016 R7.4); absorbed es el total y
    -- barrel_absorbed lo que pagó el Barril.
    local absorbed = math.min(target.shield, amount)
    target.shield = target.shield - absorbed
    local barrel = math.min(target.barrel or 0, amount - absorbed)
    if barrel > 0 then target.barrel = target.barrel - barrel end
    absorbed = absorbed + barrel
    local dealt = amount - absorbed
    target.hp = math.max(0, target.hp - dealt)
    return { type = "damage", target = target.side, amount = dealt, absorbed = absorbed, barrel_absorbed = barrel > 0 and barrel or nil }
end

-- ctx.extra: suma al número de la bala (cadena de El Predicador, D-041; Saloon). Por defecto 0.
local function extra(ctx)
    return ctx.extra or 0
end

local run = {}

-- Orden de cálculo: base (con no_shield y per_shot), más Rebote y extra en el primer impacto,
-- menos escudo, a la salud. parts = { base, rebote, extra } (+ weapon y weapon_name, + shielded,
-- + plata y shots), con base + weapon + rebote + extra (+ plata) = daño bruto. base es el número de
-- la bala; weapon, lo que le suma el arma del tirador (solo si no es 0).
function run.damage(e, ctx, events)
    local shooter, target = ctx.shooter, ctx.target
    local hits = e.hits or 1
    if e.volley_hits and (ctx.volley_of or 1) >= 2 then
        events[#events + 1] = { type = "bullet_effect", who = shooter.side, effect = "triple", hits = e.volley_hits }
        hits = e.volley_hits
    end
    local base, shielded = e.amount, nil
    if e.no_shield then
        shielded = target.shield + (target.barrel or 0) > 0 -- el Barril cuenta como escudo (Spec 016 R7.2)
        if not shielded then base = e.no_shield end
    end
    -- Daño por arma (Spec 014 R2.3): shooter.damage_mod va a la base que toque, por impacto y antes
    -- del Rebote, la Plata, la cadena y el Saloon; nunca deja la base por debajo de 1. weapon = lo
    -- que cambia de verdad la base (nil si nada).
    -- Mejora del Armero (Spec 015 R13): se suma a la base de la bala, antes del daño por arma. No pasa
    -- a combos, Rebote, cadena ni Juana (esos van aparte).
    local plain = base
    local upgrade = M.upgrade_amount(shooter, ctx.bullet, "damage")
    base = base + upgrade
    local nominal, weapon = base, nil
    local mod = shooter.damage_mod or 0
    if mod ~= 0 then
        base = math.max(1, base + mod)
        if base ~= nominal then weapon = base - nominal end
    end
    -- Disparos del tirador desde su última recarga, antes de los de esta bala (Spec 016 R5.1).
    local shots = shooter.shots_since_reload or 0
    local plata
    if e.per_shot then plata = math.min(e.per_shot * shots, e.max_bonus or math.huge) end
    local rebote, ex = shooter.next_bonus or 0, extra(ctx)
    shooter.next_bonus = 0
    for i = 1, hits do
        local r, x = (i == 1 and rebote or 0), (i == 1 and ex or 0)
        local ev = M.deal_damage(target, base + (plata or 0) + r + x)
        ev.parts = { base = plain, rebote = r, extra = x }
        if upgrade ~= 0 then ev.parts.upgrade = upgrade end
        if weapon then ev.parts.weapon, ev.parts.weapon_name = weapon, shooter.damage_mod_name end
        if e.no_shield then ev.parts.shielded = shielded end
        if plata then ev.parts.plata, ev.parts.shots = plata, shots end
        events[#events + 1] = ev
    end
    -- Cada impacto cuenta como un disparo, haga daño o no (escudo, Esquiva); la Doble son 2 (R4.1).
    shooter.shots_since_reload = shots + hits
end

function run.shield(e, ctx, events)
    local upgrade = M.upgrade_amount(ctx.shooter, ctx.bullet, "shield") -- Armero (Spec 015 R13)
    local base = (ctx.volley_of or 1) > 1 and ctx.shooter.volley_shield or e.amount
    local amount = base + upgrade + extra(ctx)
    ctx.shooter.shield = ctx.shooter.shield + amount
    local ev = { type = "shield", target = ctx.shooter.side, amount = amount,
        parts = { base = base, extra = extra(ctx) } }
    if upgrade ~= 0 then ev.parts.upgrade = upgrade end
    events[#events + 1] = ev
end

function run.next_bonus(e, ctx)
    ctx.shooter.next_bonus = e.amount
end

-- D-152: las quemaduras se suman hasta max turnos. El combatiente guarda el daño por turno
-- (burn_amount), que es el que hace al empezar cada turno suyo (Spec 014, diseño).
function run.burn(e, ctx, events)
    local tg = ctx.target
    tg.burn_turns = math.min(e.max or e.turns, tg.burn_turns + e.turns)
    tg.burn_amount = e.amount
    events[#events + 1] = { type = "burn", target = tg.side, turns = tg.burn_turns, amount = e.amount }
end

-- La mecha vive en el tirador (cuenta sus turnos); al agotarse daña al rival.
-- Tope de mechas activas (Spec 009 R6.1): con max encendidas, la nueva no prende (evento capped).
-- El tope del arma del tirador (shooter.max_fuses, Spec 013 R1.6) manda sobre el del efecto.
-- ctx.fuse_turns: duración si un combo la cambia (Mecha corta). ctx.countdown: id del combo que la
-- hace estallar al recargar (Cuenta atrás); el evento lleva countdown = true y la mecha guarda el id.
function run.fuse(e, ctx, events)
    local fuses = ctx.shooter.fuses
    local turns = ctx.fuse_turns or e.turns
    local max = ctx.shooter.max_fuses or e.max
    if max and #fuses >= max then
        events[#events + 1] = { type = "fuse", target = ctx.target.side, turns = turns, amount = 0,
            capped = true, max = max }
        return
    end
    local amount = e.amount + extra(ctx)
    local countdown = ctx.countdown and true or nil
    fuses[#fuses + 1] = { turns = turns, damage = amount, countdown = countdown, combo = ctx.countdown or nil }
    events[#events + 1] = { type = "fuse", target = ctx.target.side, turns = turns, amount = amount,
        parts = { base = e.amount, extra = extra(ctx) }, countdown = countdown }
end

-- Sin acumular: con una pendiente, already = true. La cadena no le suma nada.
function run.dodge(_, ctx, events)
    local s = ctx.shooter
    events[#events + 1] = { type = "dodge", target = s.side, already = s.dodge and true or nil }
    s.dodge = true
end

-- amount (+ extra) sin pasar del máximo; el evento lleva lo curado de verdad.
function run.heal(e, ctx, events)
    local s = ctx.shooter
    local healed = math.max(0, math.min(e.amount + extra(ctx), (s.max_hp or s.hp) - s.hp))
    s.hp = s.hp + healed
    events[#events + 1] = { type = "heal", target = s.side, amount = healed,
        parts = { base = e.amount, extra = extra(ctx) } }
end

-- El lazo se pone aunque una Esquiva anule el daño. Sin acumular (already = true).
-- Respiro (Spec 015 R1.3, D-166): con el blanco suelto (lasso_free) no enlaza; evento lasso_resist.
function run.lasso(_, ctx, events)
    local tg = ctx.target
    if tg.lasso_free then
        events[#events + 1] = { type = "lasso_resist", target = tg.side }
        return
    end
    events[#events + 1] = { type = "lasso", target = tg.side, already = tg.lassoed and true or nil }
    tg.lassoed = true
end

-- ctx de after_chamber = { shooter, bullet, slot, live }: live = balas vivas que le quedan al
-- tirador por delante tras la recámara (con caños independientes, las cargadas).
-- No se acumula: con una pendiente, el evento lleva already = true.
function run.free_reload_if_last(e, ctx, events)
    if ctx.live ~= 0 then return end
    local shooter = ctx.shooter
    shooter.free_keeps_shots = (e.keep_shots or 0) > 0 or nil
    events[#events + 1] = { type = "bullet_effect", who = shooter.side, bullet = ctx.bullet, effect = "free_reload",
        slot = ctx.slot, already = shooter.free_reload and true or nil }
    shooter.free_reload = true
end

-- ctx de after_shot = { shooter, target, bullet, slot, count, chambers, hurt, spun, max_spins,
-- spins_left, set_spins(n), push(ev) }. chambers: recámaras resueltas; hurt: las que hicieron daño
-- al blanco. bullet y slot: la recámara con la que actúa el efecto.
function run.burn_if_volley_hits(e, ctx)
    if not (ctx.count >= 2 and ctx.chambers == ctx.count and ctx.hurt == ctx.count) then return end
    local side, target = ctx.shooter.side, ctx.target
    target.burn_turns = e.turns
    target.burn_amount = e.amount
    ctx.push({ type = "bullet_effect", who = side, bullet = ctx.bullet, effect = "burn", turns = e.turns })
    ctx.push({ type = "burn", target = target.side, turns = e.turns, amount = e.amount,
        source = side, bullet = ctx.bullet })
end

function run.refund_spin(e, ctx)
    if not ctx.spun then return end
    local now = ctx.spins_left
    local back = math.min(e.amount, math.max(ctx.max_spins - now, 0))
    if back > 0 then
        now = now + back
        ctx.set_spins(now)
        ctx.push({ type = "bullet_effect", who = ctx.shooter.side, bullet = ctx.bullet, effect = "refund_spin",
            amount = back, spins_left = now })
    end
end

-- Ejecuta en orden los efectos de `effects` que actúan en `moment`. Añade eventos a `events`.
function M.run(moment, effects, ctx, events)
    for _, e in ipairs(effects) do
        local def = M.catalog[e.kind]
        if not def then error("efecto desconocido: " .. tostring(e.kind), 2) end
        if def.moment == moment then run[e.kind](e, ctx, events) end
    end
end

-- Momento after_shot: `fired` son las recámaras que dispararon de verdad en el disparo (sin las
-- enlazadas), en orden, cada una { bullet, slot }. Cada efecto de after_shot_order actúa con la
-- primera recámara que lo lleva.
function M.after_shot(fired, ctx)
    for _, kind in ipairs(M.after_shot_order) do
        for _, ch in ipairs(fired) do
            local e = M.find(ch.bullet, kind)
            if e then
                ctx.bullet, ctx.slot = ch.bullet, ch.slot
                run[kind](e, ctx)
                break
            end
        end
    end
end

-- true si la bala gasta el bonus de Rebote: la que lleva un efecto damage.
function M.consumes_bonus(id)
    return M.find(id, "damage") ~= nil
end

-- Primera bala (por orden de id) que lleva un efecto de tipo `kind`, o nil.
local function first_with(kind)
    local ids = {}
    for id in pairs(Data) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        if M.find(id, kind) then return id end
    end
    return nil
end
M.bullet_with = first_with

-- Daño por turno de una quemadura que no viene de una bala (castigo de un suceso) y el de partida
-- de cada combatiente: el del primer efecto burn de las balas. Hoy solo lo lleva el Fuego (1).
function M.default_burn()
    local e = M.find(first_with("burn"), "burn")
    return e and e.amount or 0
end

-- Daño por turno de la quemadura del combatiente `f`.
function M.burn_amount(f)
    return f.burn_amount or M.default_burn()
end

-- Combos (src/data/combos.lua, Spec 014 R5). Cada combo lleva `effect`, uno de esta lista, con sus
-- campos en el propio combo. El momento lo fija el catálogo: "resolve" actúa al resolver la bala que
-- lo activa, justo antes de su efecto (puede cambiar cómo se resuelve); "after_shot", al terminar el
-- disparo entero si nadie ha caído. Un combo que no está listo (ready) no actúa ni da evento "combo".
M.combo_catalog = {
    -- La mecha de esa bala dura fuse_turns turnos.
    fuse_turns = { moment = "resolve", fields = { "fuse_turns" } },
    -- El escudo del blanco pasa a 0 antes del impacto. Sin escudo no actúa.
    shield_break = { moment = "resolve", fields = {} },
    -- Si el blanco está quemado con menos de burn_turns turnos, su quemadura pasa a burn_turns (no se suman).
    burn_turns = { moment = "resolve", fields = { "burn_turns" } },
    -- La mecha de esa bala estalla cuando su tirador recarga. Solo si la mecha va a prender (tope).
    on_reload = { moment = "resolve", fields = {} },
    -- Spec 018 R2 (D-210): al resolver esa bala el tirador queda con `amount` de escudo pendiente, que cobra
    -- al recargar (M.take_reload_shield). Una sola vez por recarga.
    shield_on_reload = { moment = "resolve", fields = { "amount" } },
    -- El puntero salta los huecos seguidos hasta la siguiente bala viva. Con caños independientes no actúa.
    pointer_skip = { moment = "after_shot", fields = {} },
}

-- ctx = { shooter, target, bullet } (+ burn_pending: en la intención, el Fuego vecino dispara antes).
local ready = {}
function ready.shield_break(_, ctx) return ctx.target.shield + (ctx.target.barrel or 0) > 0 end
function ready.pointer_skip(_, ctx) return not ctx.shooter.barrels end
function ready.burn_turns(c, ctx)
    local b = ctx.target.burn_turns
    return (b > 0 and b < c.burn_turns) or ctx.burn_pending or false
end
function ready.on_reload(_, ctx)
    local s = ctx.shooter
    local max = s.max_fuses or (M.find(ctx.bullet, "fuse") or {}).max
    return not (max and #s.fuses >= max)
end

local function combo_def(c)
    local def = M.combo_catalog[c.effect]
    if not def then error("efecto de combo desconocido: " .. tostring(c.effect), 3) end
    return def
end

-- true si el combo `c` (la variante del arma, Combos.spec) actúa ahora.
function M.combo_ready(c, ctx)
    combo_def(c)
    local f = ready[c.effect]
    return not f or f(c, ctx) and true or false
end

-- Momento resolve del combo `id` (c = su variante del arma): añade sus eventos a `events` y devuelve
-- lo que cambia en la resolución de la bala (fuse_turns y countdown, o nil).
local on_resolve = {}
function on_resolve.fuse_turns(c) return c.fuse_turns, nil end
function on_resolve.on_reload(_, id) return nil, id end
function on_resolve.shield_on_reload(c, id, ctx)
    ctx.shooter.reload_shield = { amount = c.amount, combo = id }
end
-- Recarga de `actor`: si un combo le dejó escudo pendiente (shield_on_reload), se lo da y devuelve el
-- evento { type = "shield", target, amount, combo, reload = true }; si no, nil. Lo cobra una vez.
function M.take_reload_shield(actor)
    local pending = actor.reload_shield
    if not pending then return nil end
    actor.reload_shield = nil
    actor.shield = actor.shield + pending.amount
    return { type = "shield", target = actor.side, amount = pending.amount, combo = pending.combo, reload = true }
end
function on_resolve.shield_break(_, _, ctx, events)
    events[#events + 1] = { type = "shield_break", who = ctx.shooter.side, target = ctx.target.side,
        amount = ctx.target.shield + (ctx.target.barrel or 0) }
    ctx.target.shield = 0
    ctx.target.barrel = 0 -- el Nudo pone a 0 los dos (Spec 016 R7.4)
end
function on_resolve.burn_turns(c, id, ctx, events)
    local tg = ctx.target
    tg.burn_turns = c.burn_turns
    events[#events + 1] = { type = "burn", target = tg.side, turns = c.burn_turns, amount = M.burn_amount(tg),
        source = ctx.shooter.side, bullet = c.neighbor, combo = id }
end

function M.run_combo(id, c, ctx, events)
    if combo_def(c).moment ~= "resolve" then return nil end
    return on_resolve[c.effect](c, id, ctx, events)
end

-- Momento after_shot de los combos: events[first..] son los eventos del disparo; actúa el primer
-- combo de after_shot que se activó en él. ctx = { shooter, push(ev) }.
local on_after_shot = {}
function on_after_shot.pointer_skip(_, ctx)
    local cyl = ctx.shooter.cylinder
    local from, to = cyl.pointer, Combos.skip_target(cyl)
    if to ~= from then
        cyl.pointer = to
        ctx.push({ type = "pointer_skip", who = ctx.shooter.side, from = from, to = to })
    end
end

function M.combo_after_shot(events, first, ctx)
    for i = first, #events do
        local ev = events[i]
        if ev.type == "combo" then
            local c = Combos.spec(ev.combo, ctx.shooter.weapon_id)
            if c and combo_def(c).moment == "after_shot" then
                on_after_shot[c.effect](c, ctx)
                return
            end
        end
    end
end

-- Validación (R5.7): nil si la lista de efectos `effects` es correcta, o el primer error en español.
-- where: archivo y entrada ("bullets.lua, fuego").
function M.validate(where, effects)
    if type(effects) ~= "table" or #effects == 0 then
        return where .. ": falta 'effects' (lista de efectos)"
    end
    for i, e in ipairs(effects) do
        if type(e) ~= "table" or e.kind == nil then
            return string.format("%s: el efecto %d no tiene 'kind'", where, i)
        end
        local def = M.catalog[e.kind]
        if not def then return string.format("%s: efecto desconocido '%s'", where, tostring(e.kind)) end
        local known = { kind = true }
        for _, f in ipairs(def.fields) do
            known[f] = true
            if e[f] == nil then return string.format("%s: el efecto '%s' necesita '%s'", where, e.kind, f) end
        end
        for _, f in ipairs(def.optional or {}) do known[f] = true end
        for k, v in pairs(e) do
            if not known[k] then
                return string.format("%s: el efecto '%s' no tiene el campo '%s'", where, e.kind, tostring(k))
            end
            if k ~= "kind" and type(v) ~= "number" then
                return string.format("%s: en el efecto '%s', '%s' tiene que ser un número", where, e.kind, k)
            end
        end
    end
    return nil
end

return M
