-- Duelo entre el jugador y un rival. Reglas puras: sin love.graphics/audio/window.
--
-- Flujo:
--   local d, ev = Duel.new(jugador, rival, semilla)  -- ambos tambores giran; empieza el jugador
--   d:player_spin()      -- gasta un giro (voluntary_spins del arma); después debe disparar o volver a girar
--   d:player_choose_spin(i)  -- solo El Tahúr: en fase "choose" (al empezar, tras recargar o tras
--                            -- player_spin) elige una de dos recámaras
--   d:player_fire()      -- dispara la recámara actual; pasa el turno al rival
--   local lo = d:player_reload_start()  -- en lugar de disparar: fase "reload"; carga editable
--   d:player_reload_close(lo)           -- valida, recarga, gira (spin_on_reload) y pasa el turno
--   d:player_reload_close(lo, { hold = true })  -- igual pero sin girar: gasta hold_spin_cost giros
--   d:rival_turn()       -- inicio de turno del rival, su disparo (o recarga) e inicio del jugador
-- Cada acción devuelve la lista ordenada de eventos que produjo; d.history guarda todos.
-- Una acción no permitida en la fase actual lanza un error (la UI y el bot consultan can_*).
--
-- Registro de acciones (Spec 011 R1.1): d.actions es la lista de acciones aplicadas, en orden, solo
-- las válidas: { t = "spin" }, { t = "choose", i }, { t = "fire", n } (n puede faltar),
-- { t = "barrels", slots } (dos caños), { t = "reload", bullets, hold } (hold = true: cerrar sin girar), { t = "incident", method }
-- (pago del suceso) y { t = "rival" } (rival_turn).
-- Con la semilla, las definiciones y este registro el duelo se repite igual (src/rules/replay.lua).
-- Run sustituye d.actions por su propio registro para que el de la partida lo tenga todo.
--
-- Inicio de turno del que va a actuar: quemaduras, mechas y después pierde su escudo.
-- El escudo absorbe también quemaduras y mechas (D-010).
--
-- Sucesos (Spec 012 R2, src/data/incidents.lua). Duel.new(..., incident): con incident = true la
-- partida permite un suceso en este duelo; sin él no se saca ningún número. Orden fijo del azar
-- del duelo en Duel.new (R7.2): Emboscada (Conditions.on_start), giro inicial del jugador (o las
-- dos opciones del Tahúr), giro inicial del rival y, si el suceso está permitido, 1 tirada de
-- probabilidad (chance) y, si sale, 1 para cuál (uniforme en list) y 1 para el turno del aviso
-- (de warn_turn_from a warn_turn_to). Después empieza el turno 1 del jugador.
-- d.incident = { id, warn_turn } o nil. fighter.turns cuenta los turnos reales de cada lado (los de
-- reload_wait no cuentan). Al empezar el turno propio warn_turn del jugador, tras quemaduras,
-- mechas y escudo y si el duelo sigue, sale { type = "incident_warn", id, due = { player, rival } }:
-- due es el turno propio (fighter.turns) en que paga cada lado, el siguiente de cada uno; queda
-- también en d.incident.due, y d.incident.paid[side] guarda cómo pagó cada lado.
-- Pago (R2.4 a R2.9): al empezar el turno propio due[side] de cada lado, tras quemaduras, mechas y
-- escudo y si el duelo sigue. Como turns no cuenta los turnos de reload_wait, quien espera una
-- recarga paga en su siguiente turno real. Recámaras con que se paga (d:incident_slots(side)):
-- balas vivas válidas (pay.bullet, pay.not_bullet o pay.any = N), las que dispararían más tarde en
-- el orden de disparo desde el puntero (con caños independientes, el de número mayor primero). Si
-- no hay bastantes, castigo directo. Si las hay: el rival paga con bala (R2.8) y el jugador pasa a
-- la fase "incident" (evento incident_choice { who, id, slots, penalty }), donde solo vale
-- d:player_pay_incident("bullet" | "penalty"), que se apunta { t = "incident", method } y vuelve a
-- la fase "player". El pago emite incident_pay { who, id, method, slots, amount } y después: con
-- bala, un spent { who, slot, bullet, incident = true } por recámara (el puntero no se mueve; si es
-- la actual, el siguiente disparo es clic); con castigo hp, hp_loss { who, amount } (no es daño:
-- ni escudo ni Esquiva, y nunca baja de 1; amount es lo perdido de verdad); con burn_turns, burn
-- { target, turns, amount, incident = true }, una quemadura normal. amount de incident_pay: balas
-- gastadas, salud perdida o turnos de quemadura. El pago no saca números del generador.
-- Combos (Spec 012 R3, src/data/combos.lua y src/rules/combos.lua): al resolver cada recámara (las
-- dos resoluciones de El Chico y cada recámara de una ráfaga), justo tras su "fire"; ver apply_combo
-- y fire. Valen igual para los dos lados y no sacan números del generador.
-- El fin se comprueba al terminar cada resolución (un disparo o un inicio de turno completo):
-- si el rival está a 0 gana el jugador, aunque él también esté a 0.
--
-- Definición de combatiente para new(): { name, hp, max_hp, bullets = {capacidad ids o false}, trait,
-- bandolier = {ids} }. bandolier es la cartuchera con la que se recarga; si falta, son las balas
-- cargadas. fighter.last_load guarda la última carga cerrada (la inicial o la de la última recarga).
--
-- Recarga del jugador (R2, R3): en su turno puede recargar en lugar de disparar, también tras
-- girar. Si al empezar su turno no le queda ninguna bala sin gastar (must_reload), solo puede
-- recargar: can_fire y can_spin son falsos. Al cerrar la recarga emite "reload" y, si el arma
-- gira tras recargar, un "spin" sin spins_left (no gasta giros) y el turno pasa al rival.
-- Rebote, quemaduras y mechas no se tocan.
local Rng = require("src.rules.rng")
local Cylinder = require("src.rules.cylinder")
local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Bullets = require("src.rules.bullets")
local BulletData = require("src.data.bullets")
local Weapons = require("src.data.weapons")
local CharData = require("src.data.characters")
local Conditions = require("src.rules.conditions")
local Incidents = require("src.data.incidents")
local Combos = require("src.rules.combos")
local ComboData = require("src.data.combos")

local M = {}
M.__index = M

M.VISIBLE = { player = 3, rival = 2 }

local function make_fighter(side, def, weapon)
    local load, owned = {}, {}
    for i = 1, weapon.capacity do
        load[i] = (def.bullets and def.bullets[i]) or false
        if load[i] then owned[#owned + 1] = load[i] end
    end
    return {
        bandolier = Bandolier.new(def.bandolier or owned, math.max(#(def.bandolier or owned), 1)),
        last_load = load,
        side = side,
        name = def.name,
        hp = def.hp,
        max_hp = def.max_hp or def.hp,
        shield = 0,
        burn_turns = 0,
        fuses = {},
        next_bonus = 0,
        cylinder = Cylinder.new(def.bullets, weapon.capacity, weapon.circular),
        barrels = weapon.independent_barrels or nil, -- caños sin puntero: el Salto de plata no hace nada
        reload_wait = 0, -- turnos propios que aún pierde tras recargar (reload_turns - 1)
        turns = 0, -- turnos reales empezados (start_turn); los de reload_wait no cuentan (sucesos)
        trait = def.trait,
        behavior = def.behavior or "fixed", -- IA del rival: fixed, steady o tactical (Spec 009 R3)
        spins_left = weapon.voluntary_spins or 0,
        chain_bonus = def.chain_bonus,
        forced_reload_at = def.forced_reload_at, -- La Viuda (Spec 012 R1): umbral de recarga obligatoria
        threshold_reloaded = false, -- ya recargó por el umbral en este turno (solo una vez por turno)
        cross_shield = def.cross_shield, -- Juana Desastre (cross_rounds): escudo extra de su Plomo
        cross_damage = def.cross_damage, -- y daño extra de su Fogueo
        last_fired = nil, -- id de la bala del disparo anterior (nil tras clic o recarga); chain_bonus
        dodge = false, -- Esquiva pendiente: anula el siguiente daño (D-048)
        lassoed = false, -- Lazo: su siguiente disparo es clic y gasta la bala (D-048)
        bonus = def.bonus, -- Saloon (Spec 004 R4, D-050): { bullet_id, amount } o nil
        free_reload = false, -- Cierre (Spec 012 R5): la siguiente recarga no cuesta el turno
        spun = false, -- giró de forma voluntaria en este turno y aún no ha disparado (Trébol)
    }
end

local function other(side)
    return side == "player" and "rival" or "player"
end

-- Apunta una acción ya validada en el registro (R1.1).
local function record(self, entry)
    local a = self.actions
    a[#a + 1] = entry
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

-- Recámaras de `side` en orden de disparo desde el puntero (R2.4). Con caños independientes, de la
-- 1 a la última; sin tambor circular, solo las del puntero en adelante.
local function fire_order(self, side)
    local cyl = self:fighter(side).cylinder
    local w = side == "player" and self.player_weapon or self.rival_weapon
    local out = {}
    if w.independent_barrels then
        for i = 1, cyl:size() do out[i] = i end
        return out
    end
    for n = 0, cyl:size() - 1 do
        local slot = cyl:index_ahead(n)
        if not slot then break end
        out[#out + 1] = slot
    end
    return out
end

-- Recámaras con que `side` pagaría ahora el suceso del duelo con bala: las válidas que dispararían
-- más tarde, de la más lejana a la más cercana. nil si no hay suceso o no le llegan las balas.
function M:incident_slots(side)
    local inc = self.incident
    if not inc then return nil end
    local pay = Incidents[inc.id].pay
    local need = pay.any or 1
    local cyl = self:fighter(side).cylinder
    local order = fire_order(self, side)
    local slots = {}
    for k = #order, 1, -1 do
        local b = cyl:live(order[k])
        if b and (pay.any or b == pay.bullet or (pay.not_bullet and b ~= pay.not_bullet)) then
            slots[#slots + 1] = order[k]
            if #slots == need then return slots end
        end
    end
    return nil
end

local function copy_list(list)
    local out = {}
    for k, v in pairs(list) do out[k] = v end
    return out
end

-- Cobra el suceso a `side` con method ("bullet" o "penalty"). Ver "Sucesos" arriba.
local function pay_incident(self, events, side, method)
    local inc = self.incident
    local f = self:fighter(side)
    inc.paid[side] = method
    if method == "bullet" then
        local slots = self:incident_slots(side)
        push(self, events, { type = "incident_pay", who = side, id = inc.id, method = method,
            slots = copy_list(slots), amount = #slots })
        for _, slot in ipairs(slots) do
            local bullet = f.cylinder:get(slot)
            f.cylinder:spend(slot)
            push(self, events, { type = "spent", who = side, slot = slot, bullet = bullet, incident = true })
        end
        return
    end
    local penalty = Incidents[inc.id].penalty
    if penalty.hp then
        local loss = math.min(penalty.hp, math.max(f.hp - 1, 0))
        f.hp = f.hp - loss
        push(self, events, { type = "incident_pay", who = side, id = inc.id, method = method, amount = loss })
        push(self, events, { type = "hp_loss", who = side, amount = loss })
    else
        f.burn_turns = penalty.burn_turns -- como la bala de Fuego: se renueva, no se acumula
        push(self, events, { type = "incident_pay", who = side, id = inc.id, method = method, amount = penalty.burn_turns })
        push(self, events, { type = "burn", target = side, turns = penalty.burn_turns,
            amount = BulletData.fuego.burn_damage, incident = true })
    end
end

-- Cobro del suceso al empezar el turno propio due[side] (R2.3 a R2.8).
local function collect_incident(self, events, side)
    local inc = self.incident
    if not (inc and inc.due) or inc.paid[side] or self:fighter(side).turns ~= inc.due[side] then return end
    local slots = self:incident_slots(side)
    if not slots then
        pay_incident(self, events, side, "penalty")
    elseif side == "rival" then
        pay_incident(self, events, side, "bullet")
    else
        self.phase = "incident"
        push(self, events, { type = "incident_choice", who = side, id = inc.id, slots = copy_list(slots),
            penalty = copy_list(Incidents[inc.id].penalty) })
    end
end

-- Inicio de turno de `side`: quemaduras, mechas y pérdida de escudo. Devuelve true si el duelo termina.
local function start_turn(self, events, side)
    local actor = self:fighter(side)
    local foe = self:fighter(other(side))
    self.turn = self.turn + 1
    actor.turns = actor.turns + 1
    self.phase = side
    actor.threshold_reloaded = false
    actor.spun = false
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

    if check_end(self, events) then return true end
    -- Aviso del suceso (Spec 012 R2.3): en el turno propio warn_turn del jugador, tras lo anterior.
    local inc = self.incident
    if inc and side == "player" and actor.turns == inc.warn_turn then
        inc.due = { player = actor.turns + 1, rival = foe.turns + 1 }
        inc.paid = {}
        push(self, events, { type = "incident_warn", id = inc.id, due = copy_list(inc.due) })
    end
    collect_incident(self, events, side)
    return false
end

-- Sorteo del suceso (R2.2), con el generador del duelo: probabilidad, cuál y turno del aviso.
local function roll_incident(self)
    local chance = Incidents.chance
    if self.rng:random(chance[2]) > chance[1] then return nil end
    local list = Incidents.list
    local id = list[self.rng:random(#list)]
    local from, to = Incidents.warn_turn_from, Incidents.warn_turn_to
    local warn_turn = from + self.rng:random(to - from + 1) - 1
    return { id = id, warn_turn = warn_turn }
end

-- Resolución de una bala: añade a `out` sus eventos con source y bullet puestos.
-- dead_slots: recámaras vacías y gastadas del tirador en el momento del disparo, sin contar
-- la que dispara (aún no está gastada). La usa Plata (R1.3).
-- extra: suma al número de la bala (cadena de El Predicador). fuse_turns: mecha de un combo o nil.
-- volley_of: recámaras del disparo en curso (Postas, Spec 012 R5).
local function resolve_bullet(out, bullet, shooter, target, dead_slots, extra, fuse_turns, volley_of)
    local ctx = { shooter = shooter, target = target, dead_slots = dead_slots, extra = extra, fuse_turns = fuse_turns,
        volley_of = volley_of }
    for _, ev in ipairs(Bullets.resolve(bullet, ctx)) do
        ev.source = shooter.side
        ev.bullet = bullet
        out[#out + 1] = ev
    end
end

-- Rasgo cross_rounds (Juana Desastre, D-074): tras resolver su Plomo gana además escudo, y tras su
-- Fogueo hace además daño al rival (si sigue en pie). Emite un "trait" y el efecto extra, con source
-- y bullet como los de la bala, así que el registro y la vista previa lo suman a la misma línea.
-- Los números (cross_shield, cross_damage) están en src/data/characters.lua.
local function cross_rounds(events, bullet, shooter, target, slot)
    if shooter.trait ~= "cross_rounds" then return end
    local def = CharData.juana
    local side = shooter.side
    if bullet == "plomo" then
        local amount = shooter.cross_shield or def.cross_shield
        shooter.shield = shooter.shield + amount
        events[#events + 1] = { type = "trait", who = side, trait = "cross_rounds", slot = slot, bullet = bullet, amount = amount }
        events[#events + 1] = { type = "shield", target = side, amount = amount, source = side, bullet = bullet, cross = true,
            parts = { base = amount, extra = 0 } }
    elseif bullet == "fogueo" and target.hp > 0 then
        local amount = shooter.cross_damage or def.cross_damage
        events[#events + 1] = { type = "trait", who = side, trait = "cross_rounds", slot = slot, bullet = bullet, amount = amount }
        local ev = Bullets.deal_damage(target, amount)
        ev.parts = { base = amount, rebote = 0, extra = 0 }
        ev.source, ev.bullet, ev.cross = side, bullet, true
        events[#events + 1] = ev
    end
end

-- Resolución de un disparo, del evento "fire" (no incluido) al gasto (no incluido): cadena de
-- El Predicador con su "trait", last_fired, Saloon, resolución de la bala y doble de El Chico con
-- su "trait". Devuelve la lista ordenada de eventos (los de la bala con source y bullet).
-- Muta solo shooter y target; no usa el duelo, su generador ni su historial, así que vale sobre
-- copias de los combatientes (Preview). shooter y target son combatientes como los de make_fighter
-- (side, trait, chain_bonus, last_fired, bonus, next_bonus, shield, hp...). bullet: id o nil (clic).
-- slot: recámara que dispara (el doble de El Chico solo en la 1). dead_slots: como en resolve_bullet;
-- lo pasa quien llama porque depende del tambor antes de disparar.
-- No trata el Lazo ni el gasto de la recámara: eso queda en fire.
-- Combos (Spec 012 R3): cada resolución (también la segunda de El Chico) mira con Combos.find si la
-- bala activa un combo y, si lo hace, emite { type = "combo", who, combo, slot, neighbor_slot } y su
-- efecto: Mecha corta pasa fuse_turns a la Dinamita (su "fuse" lleva turns = 1); Nudo emite
-- { type = "shield_break", who, target, amount } y deja el escudo del blanco a 0 antes del impacto
-- (sin escudo no hay combo ni evento); Salto de plata no hace nada aquí: el puntero salta al terminar
-- el disparo entero (ver fire) y con caños independientes no hay combo. who es el tirador.
-- Sin tambor (Preview.plan) no hay combos. Devuelve el fuse_turns del combo o nil.
local function apply_combo(events, shooter, target, bullet, slot)
    local id, neighbor = Combos.find(shooter.cylinder, bullet, slot)
    if not id then return nil end
    local c = ComboData[id]
    if c.effect == "shield_break" and target.shield <= 0 then return nil end
    if c.effect == "pointer_skip" and shooter.barrels then return nil end
    local side = shooter.side
    events[#events + 1] = { type = "combo", who = side, combo = id, slot = slot, neighbor_slot = neighbor }
    if c.effect == "shield_break" then
        events[#events + 1] = { type = "shield_break", who = side, target = target.side, amount = target.shield }
        target.shield = 0
    end
    return c.effect == "fuse_turns" and c.fuse_turns or nil
end

-- volley_of (opcional, 1 por defecto): recámaras del disparo del que forma parte; Postas hace sus 3
-- impactos con 2 o más, también en cada resolución de El Chico (Spec 012 R5.4).
function M.resolve_shot(shooter, target, bullet, slot, dead_slots, volley_of)
    local events = {}
    local side = shooter.side
    local fuse_turns = apply_combo(events, shooter, target, bullet, slot)
    -- Rasgo chain_bonus (El Predicador, R7.2): misma bala que en su disparo anterior = +N, sin
    -- acumular. Un clic (vacía o gastada) rompe la cadena; la recarga también (ver reloads).
    local extra
    if bullet and shooter.trait == "chain_bonus" and bullet == shooter.last_fired then
        extra = shooter.chain_bonus or CharData.predicador.chain_bonus
        events[#events + 1] = { type = "trait", who = side, trait = "chain_bonus", slot = slot, bullet = bullet, amount = extra }
    end
    shooter.last_fired = bullet
    -- Saloon (D-050): la bala elegida suma bonus.amount a su número en cada resolución, como la
    -- cadena (ctx.extra), también en la segunda de El Chico.
    local saloon = bullet and shooter.bonus and shooter.bonus.bullet_id == bullet and shooter.bonus.amount or nil
    if saloon then extra = (extra or 0) + saloon end
    resolve_bullet(events, bullet, shooter, target, dead_slots, extra, fuse_turns, volley_of)
    cross_rounds(events, bullet, shooter, target, slot)
    if bullet and shooter.trait == "double_first_slot" and slot == 1 and target.hp > 0 then
        events[#events + 1] = { type = "trait", who = side, trait = "double_first_slot", slot = slot, bullet = bullet }
        fuse_turns = apply_combo(events, shooter, target, bullet, slot)
        resolve_bullet(events, bullet, shooter, target, dead_slots, saloon, fuse_turns, volley_of)
        cross_rounds(events, bullet, shooter, target, slot)
    end
    return events
end

-- Dispara la recámara actual de `side` contra el otro. Devuelve true si el duelo termina.
-- Rasgo double_first_slot (El Chico): la recámara 1 se resuelve dos veces en el mismo disparo,
-- salvo que el blanco ya esté a 0 tras la primera (D-011). Con la 1 gastada o vacía, un solo clic (R6.1).
-- Gasto (R1): una recámara gastada dispara como vacía (clic). Al terminar el disparo completo
-- (los dos impactos de Doble, las dos resoluciones de El Chico) la recámara queda gastada y se
-- emite { type = "spent", who, slot, bullet }, después de los efectos y antes de "win".
-- El evento "fire" lleva was_spent = true si la recámara ya estaba gastada.
-- Un disparo de varias recámaras (shots_per_fire, can_fire_all) resuelve cada una entera, en orden,
-- con su "fire" (con volley = k y volley_of = n), sus efectos y su "spent"; los rasgos del personaje
-- se aplican por recámara resuelta. Se corta si algún lado cae a 0. El "win" va al final (D-067).
-- Duel.shot_events(shooter, target, volley, volley_of, selected_slot): resuelve una recámara del
-- disparo sobre los dos combatientes que se pasan (avanza el tambor, gasta la recámara, aplica los
-- efectos) y devuelve sus eventos. No usa el generador ni el historial: Preview.volley la llama
-- sobre copias para prever un disparo de varias balas con la misma regla.
function M.shot_events(shooter, target, volley, volley_of, selected_slot)
    local events = {}
    local side = shooter.side
    local cyl = shooter.cylinder
    local dead_slots = cyl:empty_count() + cyl:spent_count()
    local bullet, slot, was_spent
    if selected_slot then
        bullet, slot, was_spent = cyl:fire_slot(selected_slot)
    else
        bullet, slot, was_spent = cyl:fire_advance()
    end
    local v, vn = volley_of > 1 and volley or nil, volley_of > 1 and volley_of or nil
    -- Lazo (D-048): la resolución entera es un clic (sin doble de El Chico ni cadena), la bala viva
    -- queda gastada y el lazo se consume, aunque la recámara ya fuera vacía o gastada.
    if shooter.lassoed then
        shooter.lassoed = false
        shooter.last_fired = nil
        events[#events + 1] = { type = "fire", who = side, slot = slot, bullet = bullet, was_spent = was_spent or nil, lassoed = true, volley = v, volley_of = vn }
        events[#events + 1] = { type = "click", source = side, lasso = true }
        if bullet and cyl:spend(slot) then
            events[#events + 1] = { type = "spent", who = side, slot = slot, bullet = bullet }
        end
        return events
    end
    events[#events + 1] = { type = "fire", who = side, slot = slot, bullet = bullet, was_spent = was_spent or nil, volley = v, volley_of = vn }
    for _, ev in ipairs(M.resolve_shot(shooter, target, bullet, slot, dead_slots, volley_of)) do
        events[#events + 1] = ev
    end
    if bullet and cyl:spend(slot) then
        events[#events + 1] = { type = "spent", who = side, slot = slot, bullet = bullet }
    end
    -- Cierre (Spec 012 R5): si tras dispararla no queda ninguna bala viva por delante (con caños
    -- independientes, ninguna cargada), la siguiente recarga del tirador no le cuesta el turno.
    -- No se acumula: con una pendiente, el evento lleva already = true.
    if bullet == "cierre" then
        local live = shooter.barrels and cyl:live_count() or cyl:live_ahead()
        if live == 0 then
            events[#events + 1] = { type = "bullet_effect", who = side, bullet = bullet, effect = "free_reload",
                slot = slot, already = shooter.free_reload and true or nil }
            shooter.free_reload = true
        end
    end
    return events
end

local function fire_one(self, events, side, volley, volley_of, selected_slot)
    local list = M.shot_events(self:fighter(side), self:fighter(other(side)), volley, volley_of, selected_slot)
    for _, ev in ipairs(list) do push(self, events, ev) end
end

-- Recámaras que resuelve un disparo de `n` (D-067): sin tambor circular no pasa de la última; con
-- el puntero pasado el final (rival sin balas que recargar) es un clic.
local function volley_size(cyl, n)
    local most = cyl.circular and cyl:size() or math.max(cyl:size() - cyl.pointer + 1, 1)
    return math.max(1, math.min(n, most))
end
M.volley_count = volley_size

local function weapon_for(self, side)
    return side == "player" and self.player_weapon or self.rival_weapon
end

-- Efectos de las balas de arma que dependen del disparo entero (Spec 012 R5), al terminarlo y si
-- nadie ha caído. events[first..] son los eventos de este disparo de `count` recámaras.
-- Metralla: si el disparo tiene 2 o más recámaras, alguna es una Metralla que dispara de verdad (no
-- enlazada) y todas hacen daño al blanco (damage del tirador con amount > 0, tras escudo y
-- Esquiva), el blanco queda quemado burn_turns (renueva, no acumula): bullet_effect
-- { who, bullet, effect = "burn", turns } y burn { target, turns, amount, source, bullet }.
-- Trébol: si el tirador giró de forma voluntaria en este turno antes de este disparo y en él dispara
-- un Trébol, recupera refund_spins giros sin pasar de los del arma: bullet_effect
-- { who, bullet, effect = "refund_spin", amount, spins_left } (solo si recupera alguno).
local function weapon_bullet_effects(self, events, side, first, count)
    local shooter, target = self:fighter(side), self:fighter(other(side))
    local chambers, hurt, metralla, trebol = 0, 0, false, false
    local hurt_now = false
    for i = first, #events do
        local ev = events[i]
        if ev.type == "fire" and ev.who == side then
            if hurt_now then hurt = hurt + 1 end
            chambers, hurt_now = chambers + 1, false
            if ev.bullet == "metralla" and not ev.lassoed then metralla = true end
            if ev.bullet == "trebol" and not ev.lassoed then trebol = true end
        elseif ev.type == "damage" and ev.source == side and ev.target == target.side and ev.amount > 0 then
            hurt_now = true
        end
    end
    if hurt_now then hurt = hurt + 1 end
    if metralla and count >= 2 and chambers == count and hurt == count then
        local d = BulletData.metralla
        target.burn_turns = d.burn_turns
        push(self, events, { type = "bullet_effect", who = side, bullet = "metralla", effect = "burn", turns = d.burn_turns })
        push(self, events, { type = "burn", target = target.side, turns = d.burn_turns, amount = d.burn_damage,
            source = side, bullet = "metralla" })
    end
    if trebol and shooter.spun then
        local max = weapon_for(self, side).voluntary_spins or 0
        local now = side == "player" and self.spins_left or shooter.spins_left
        local back = math.min(BulletData.trebol.refund_spins, math.max(max - now, 0))
        if back > 0 then
            now = now + back
            if side == "player" then self.spins_left = now else shooter.spins_left = now end
            push(self, events, { type = "bullet_effect", who = side, bullet = "trebol", effect = "refund_spin",
                amount = back, spins_left = now })
        end
    end
end

local function fire(self, events, side, n, slots)
    local shooter = self:fighter(side)
    local target = self:fighter(other(side))
    local weapon = weapon_for(self, side)
    local count = slots and #slots or volley_size(shooter.cylinder, n or weapon.shots_per_fire or 1)
    local first = #events + 1
    for k = 1, count do
        fire_one(self, events, side, k, count, slots and slots[k] or nil)
        if shooter.hp <= 0 or target.hp <= 0 then break end
    end
    -- Salto de plata (Spec 012 R3.4): si en este disparo se activó, al terminarlo entero el puntero
    -- salta desde donde quede hasta la siguiente bala viva (Combos.skip_target). Evento
    -- { type = "pointer_skip", who, from, to } solo si se mueve.
    if shooter.hp > 0 and target.hp > 0 then
        for i = first, #events do
            local ev = events[i]
            if ev.type == "combo" and ComboData[ev.combo].effect == "pointer_skip" then
                local cyl = shooter.cylinder
                local from, to = cyl.pointer, Combos.skip_target(cyl)
                if to ~= from then
                    cyl.pointer = to
                    push(self, events, { type = "pointer_skip", who = side, from = from, to = to })
                end
                break
            end
        end
    end
    if shooter.hp > 0 and target.hp > 0 then
        weapon_bullet_effects(self, events, side, first, count)
    end
    shooter.spun = false -- el Trébol solo cuenta en el disparo que sigue al giro
    return check_end(self, events)
end
-- Rasgo choose_spin (El Tahúr, R6.2): en lugar de girar, saca dos recámaras distintas al azar y
-- espera player_choose_spin(i). kind: "start" (giro al empezar el duelo), "reload" (tras recargar)
-- o "voluntary" (gasta giro). Tras elegir, la fase pasa a then_phase. No toca self.phase.
local function offer_spin(self, events, kind, then_phase)
    local size = self.player.cylinder:size()
    local a = self.rng:random(size)
    local b = self.rng:random(size - 1)
    if b >= a then b = b + 1 end
    self.spin_options = { a, b }
    self.choose_kind = kind
    self.choose_then = then_phase
    push(self, events, {
        type = "spin_options", who = "player", options = { a, b },
        spins_left = kind == "voluntary" and self.spins_left or nil,
        start = kind == "start" or nil,
        reload = kind == "reload" or nil,
    })
end

-- player_weapon y rival_weapon: tablas de src/data/weapons.lua (por defecto el revólver). El quinto
-- argumento sigue siendo condition por compatibilidad; rival_weapon va al final.
-- condition: id de la condición del duelo (Spec 004 R3; src/rules/conditions.lua) o nil.
-- Con Emboscada, antes del giro inicial (y de sus tiradas) se emiten los "spent" con ambush = true.
-- incident: true si la partida permite un suceso en este duelo (Spec 012 R2.1); se sortea tras los
-- giros iniciales (ver "Sucesos" arriba).
function M.new(player_def, rival_def, seed, player_weapon, condition, rival_weapon, incident)
    local self = setmetatable({}, M)
    self.player_weapon = player_weapon or Weapons[Weapons.default]
    self.rival_weapon = rival_weapon or self.player_weapon
    self.weapon = self.player_weapon -- alias público: UI y bot del jugador existentes
    self.condition = condition
    self.rng = Rng.new(seed)
    self.player = make_fighter("player", player_def, self.player_weapon)
    self.rival = make_fighter("rival", rival_def, self.rival_weapon)
    self.spins_left = self.player_weapon.voluntary_spins
    self.turn = 0
    self.phase = "start"
    self.winner = nil
    self.history = {}
    self.actions = {}

    local events = {}
    for _, ev in ipairs(Conditions.on_start(self)) do push(self, events, ev) end
    local choosing = false
    if self.player_weapon.spin_on_start then
        if self.player.trait == "choose_spin" then
            offer_spin(self, events, "start", "player")
            choosing = true
        else
            push(self, events, { type = "spin", who = "player", slot = self.player.cylinder:spin(self.rng) })
        end
    end
    if self.rival_weapon.spin_on_start then
        push(self, events, { type = "spin", who = "rival", slot = self.rival.cylinder:spin(self.rng) })
    end
    self.incident = incident and roll_incident(self) or nil
    -- El Tahúr elige su giro inicial ya en su turno (tras el evento "turn").
    if not start_turn(self, events, "player") and choosing then
        self.phase = "choose"
    end
    return self, events
end

-- Recarga obligatoria (R2.2): es el turno del jugador y no le queda ninguna bala sin gastar.
-- Durante el turno el número de balas vivas solo cambia al disparar, que lo termina, así que
-- equivale a comprobarlo al empezar el turno (tras quemaduras, mechas y escudo).
-- Spec 012 R1: con forced_reload_at (La Viuda) también es obligatoria con esa cantidad de balas
-- vivas o menos, con el tope capacidad - 2 del arma. El umbral vale una vez por turno: tras una
-- recarga gratis que deja pocas balas (carga corta) puede disparar.
local function player_live(self)
    local cyl = self.player.cylinder
    return self.player_weapon.independent_barrels and cyl:live_count() or cyl:live_ahead()
end

function M:forced_reload_threshold()
    local p = self.player
    local cap = math.max(p.cylinder:size() - 2, 0)
    return math.min(p.forced_reload_at or 0, cap)
end

-- Balas vivas del jugador que cuentan para la recarga obligatoria (las mismas de must_reload).
function M:player_live_left()
    return player_live(self)
end

function M:must_reload()
    if self.phase ~= "player" then return false end
    local live = player_live(self)
    if live == 0 then return true end
    return not self.player.threshold_reloaded and live <= self:forced_reload_threshold()
end

-- Giro voluntario. Mediodía (Conditions.spins_allowed) los prohíbe; no cambia spins_left.
function M:can_spin()
    return self.phase == "player" and self.spins_left > 0 and not self:must_reload()
        and Conditions.spins_allowed(self)
end

-- Tormenta (R3.4): la pantalla y el bot del jugador no deben mostrar ni usar d:visible("rival").
-- Las reglas no cambian.
function M:hides_intent()
    return Conditions.hides_intent(self)
end

function M:can_fire()
    return self.phase == "player" and not self:must_reload()
end

-- Recargar en lugar de disparar (R2.1): en el turno del jugador, con cualquier estado del tambor.
-- La Viuda (free_forced_reload, R7.1) no tiene recarga voluntaria: solo la obligatoria.
function M:can_reload()
    if self.phase ~= "player" then return false end
    return self.player.trait ~= "free_forced_reload" or self:must_reload()
end

function M:is_reloading()
    return self.phase == "reload"
end

-- Abre la recarga (R2.3): fase "reload". Devuelve una carga editable (src/rules/loadout.lua) con
-- toda la cartuchera disponible y la última carga cerrada como propuesta. No usa el generador.
function M:player_reload_start()
    if not self:can_reload() then error("no se puede recargar ahora (fase " .. self.phase .. ")", 2) end
    self.reload_forced = self:must_reload()
    self.phase = "reload"
    local p = self.player
    return Loadout.new(p.bandolier, p.last_load, p.cylinder:size())
end

-- Normaliza y valida una carga de recarga: la misma regla que la carga inicial (cada bala está en
-- la cartuchera tantas veces como aparece) y al menos una bala (R2.4). Devuelve la lista o nil, motivo.
local function check_reload(self, load)
    if type(load) ~= "table" then return nil, "carga no válida" end
    local list = type(load.bullets) == "function" and load:bullets() or load
    local p = self.player
    local out, counts, n = {}, {}, 0
    for i = 1, p.cylinder:size() do
        local id = list[i]
        if id == nil then id = false end
        if id ~= false then
            if type(id) ~= "string" then return nil, "carga no válida" end
            counts[id] = (counts[id] or 0) + 1
            if counts[id] > p.bandolier:count(id) then return nil, "balas que no están en la cartuchera" end
            n = n + 1
        end
        out[i] = id
    end
    if n == 0 then return nil, "hace falta al menos una bala" end
    return out
end

-- Cerrar sin girar (Spec 012 R4.1): en la recarga, con un arma que gira al recargar y tiene
-- hold_spin_cost, con giros suficientes y si la condición del duelo deja girar. Devuelve nil si se
-- puede o el motivo si no. No cambia nada.
function M:hold_spin_refusal()
    if not self:is_reloading() then return "no se está recargando" end
    local cost = self.player_weapon.hold_spin_cost
    if not self.player_weapon.spin_on_reload or not cost then return "este arma no gira al recargar" end
    if not Conditions.spins_allowed(self) then return "la condición del duelo no deja girar" end
    if self.spins_left < cost then return "no te quedan giros" end
    return nil
end

function M:can_hold_spin()
    return self:hold_spin_refusal() == nil
end

-- Cierra la recarga con `load` (la carga de player_reload_start o una lista de recámaras).
-- Si no es válida devuelve nil y el motivo sin cambiar nada (ni fase ni generador).
-- Si lo es: recarga el tambor, emite { type = "reload", who, bullets, forced }, gira si el arma
-- gira tras recargar ({ type = "spin", who, slot, reload = true }, sin gastar giros) y el turno
-- pasa al rival. Devuelve los eventos.
-- opts.hold = true (Spec 012 R4.1): cierra sin girar. Gasta hold_spin_cost giros, el puntero queda
-- en la recámara 1 y emite { type = "spin", who, slot = 1, reload = true, held = true, spins_left }
-- sin sacar números del generador; también con El Tahúr (sustituye a su elección). Si no se puede
-- (hold_spin_refusal), devuelve nil y el motivo sin cambiar nada. Se apunta { t = "reload", bullets,
-- hold = true }.
-- Con una recarga gratis del Cierre pendiente (Spec 012 R5), el "reload" lleva free = true y el turno
-- sigue siendo del jugador (fase "player", o la elección del Tahúr y después "player").
function M:player_reload_close(load, opts)
    if not self:is_reloading() then error("no se está recargando (fase " .. self.phase .. ")", 2) end
    local hold = opts and opts.hold == true
    if hold then
        local refusal = self:hold_spin_refusal()
        if refusal then return nil, refusal end
    end
    local list, why = check_reload(self, load)
    if not list then return nil, why end
    local p = self.player
    -- Spec 012 R1.3 y R1.6: las balas vivas que quedaban vuelven a la cartuchera (la carga sale
    -- siempre de la cartuchera entera) y el evento dice cuántas eran.
    local live_left = self.reload_forced and player_live(self) or 0
    p.cylinder:reload(list)
    local copy, logged = {}, {}
    for i, id in ipairs(list) do copy[i] = id; logged[i] = id end
    record(self, { t = "reload", bullets = logged, hold = hold or nil })
    p.last_load = list
    p.last_fired = nil -- la recarga rompe la cadena de El Predicador (R7.2)
    p.spun = false -- el giro de antes de recargar ya no cuenta para el Trébol
    -- La Viuda (R7.1): con recarga obligatoria sigue su turno tras recargar y girar.
    local keep = self.reload_forced and p.trait == "free_forced_reload"
    -- Cierre (Spec 012 R5): la recarga pendiente se gasta en esta, aunque La Viuda ya no pierda el
    -- turno (entonces no añade nada y el evento no lleva free).
    local free = p.free_reload and not keep
    p.free_reload = false
    local next_phase = (keep or free) and "player" or "rival"
    -- Recarga de varios turnos (D-067): el rival actúa los siguientes sin que el jugador pueda hacerlo.
    -- La Viuda recargando de forma obligatoria sigue su turno y no pierde ninguno.
    p.reload_wait = (keep or free) and 0 or math.max((self.player_weapon.reload_turns or 1) - 1, 0)
    if keep then p.threshold_reloaded = true end
    local events = {}
    push(self, events, { type = "reload", who = "player", bullets = copy, forced = self.reload_forced,
        live_left = live_left > 0 and live_left or nil, free = free or nil })
    self.reload_forced = nil
    self.phase = next_phase
    if hold then
        self.spins_left = self.spins_left - self.player_weapon.hold_spin_cost
        p.cylinder.pointer = 1
        push(self, events, { type = "spin", who = "player", slot = 1, reload = true, held = true,
            spins_left = self.spins_left })
    elseif self.player_weapon.spin_on_reload then
        if p.trait == "choose_spin" then
            -- El Tahúr elige el giro tras recargar; después pasa el turno al rival.
            offer_spin(self, events, "reload", next_phase)
            self.phase = "choose"
        else
            push(self, events, { type = "spin", who = "player", slot = p.cylinder:spin(self.rng), reload = true })
        end
    end
    if keep then
        push(self, events, { type = "trait", who = "player", trait = "free_forced_reload" })
    end
    return events
end

function M:is_over()
    return self.phase == "over"
end

-- Gasta un giro. Con el rasgo choose_spin (El Tahúr) no mueve el puntero: saca dos recámaras
-- distintas al azar (evento spin_options), pasa a la fase "choose" y espera player_choose_spin(i).
-- El Tahúr elige también en el giro inicial y en el de la recarga, que no gastan giro (R6.2, D-011).
function M:player_spin()
    if not self:can_spin() then error("no se puede girar ahora (fase " .. self.phase .. ")", 2) end
    self.spins_left = self.spins_left - 1
    self.player.spun = true -- Trébol (Spec 012 R5)
    record(self, { t = "spin" })
    local events = {}
    if self.player.trait == "choose_spin" then
        offer_spin(self, events, "voluntary", "player")
        self.phase = "choose"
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
-- Evento { type = "spin", who, slot, chosen = i } con spins_left solo en el voluntario,
-- start = true en el inicial y reload = true tras recargar (entonces el turno pasa al rival).
function M:player_choose_spin(i)
    if not self:can_choose_spin() then error("no hay giro que elegir (fase " .. self.phase .. ")", 2) end
    local slot = self.spin_options[i]
    if not slot then error("opción de giro no válida: " .. tostring(i), 2) end
    record(self, { t = "choose", i = i })
    local kind = self.choose_kind
    self.player.cylinder.pointer = slot
    self.spin_options = nil
    self.phase = self.choose_then or "player"
    self.choose_kind, self.choose_then = nil, nil
    local events = {}
    push(self, events, {
        type = "spin", who = "player", slot = slot, chosen = i,
        spins_left = kind == "voluntary" and self.spins_left or nil,
        start = kind == "start" or nil,
        reload = kind == "reload" or nil,
    })
    return events
end

-- Fase "incident" (R2.5): el jugador elige cómo paga el suceso al empezar su turno.
function M:can_pay_incident()
    return self.phase == "incident"
end

-- Paga el suceso con "bullet" (las recámaras de incident_slots) o "penalty" (el castigo) y sigue el
-- turno del jugador (fase "player"). Fuera de la fase "incident" o con otro método, error sin
-- cambiar nada.
function M:player_pay_incident(method)
    if not self:can_pay_incident() then error("no hay suceso que pagar (fase " .. self.phase .. ")", 2) end
    if method ~= "bullet" and method ~= "penalty" then error("pago no válido: " .. tostring(method), 2) end
    record(self, { t = "incident", method = method })
    local events = {}
    self.phase = "player"
    pay_incident(self, events, "player", method)
    return events
end

-- El rival recarga (R4.1) si no le queda ninguna bala sin gastar y su última carga tiene alguna
-- bala. Un rival sin ninguna bala cargada no tiene nada que recargar y sigue haciendo clic (D-039).
local function has_load(fighter)
    for i = 1, fighter.cylinder:size() do
        if fighter.last_load[i] then return true end
    end
    return false
end

local function rival_must_reload(self)
    local cyl = self.rival.cylinder
    local live = self.rival_weapon.independent_barrels and cyl:live_count() or cyl:live_ahead()
    return live == 0 and has_load(self.rival)
end

-- ¿El disparo actual del rival no quitaría salud solo porque el escudo del jugador lo absorbe?
-- Se resuelve sobre copias planas: no toca el duelo, el tambor ni el generador.
local function rival_blocked_by_shield(self)
    local r, p = {}, {}
    for k, v in pairs(self.rival) do r[k] = v end
    for k, v in pairs(self.player) do p[k] = v end
    -- Dinamita añade a shooter.fuses: listas propias para no dejar mechas fantasma en el duelo.
    r.fuses, p.fuses = {}, {}
    for i, f in ipairs(self.rival.fuses) do r.fuses[i] = { turns = f.turns, damage = f.damage } end
    for i, f in ipairs(self.player.fuses) do p.fuses[i] = { turns = f.turns, damage = f.damage } end
    local slot = r.cylinder.pointer
    local bullet = r.cylinder:live(slot)
    if not bullet then return false end
    local dead = r.cylinder:empty_count() + r.cylinder:spent_count()
    local blocked, health_damage = false, false
    for _, ev in ipairs(M.resolve_shot(r, p, bullet, slot, dead)) do
        if ev.type == "damage" and ev.source == "rival" then
            blocked = blocked or (ev.absorbed or 0) > 0
            health_damage = health_damage or ev.amount > 0
        end
    end
    return blocked and not health_damage
end

-- Decisión única del rival: la vista previa y el turno real llaman a esta función.
function M.rival_action(self)
    local r, cyl, w = self.rival, self.rival.cylinder, self.rival_weapon
    local live = w.independent_barrels and cyl:live_count() or cyl:live_ahead()
    if live == 0 and has_load(r) then return "reload" end
    if r.behavior == "fixed" then return "fire" end
    if live <= 1 and has_load(r) then return "reload" end -- steady y tactical
    if r.behavior == "tactical" then
        if (cyl:is_spent(cyl.pointer) or not cyl:peek(0)) and r.spins_left > 0 and Conditions.spins_allowed(self) then
            return "spin"
        end
        if rival_blocked_by_shield(self) and has_load(r) then return "reload" end
    end
    return "fire"
end

-- Recámaras que se ven de un lado (R5.3): del jugador la actual y las dos siguientes; del rival la
-- actual y la siguiente (su intención). Lista ordenada de { slot = índice, bullet = id o nil, intent }.
-- intent: "fire" (dispara esa recámara; bullet nil = clic), "reload" (ese turno recarga) o
-- "unknown" (tras una recarga: el giro aún no se conoce). Con "reload" y "unknown", slot y bullet
-- son nil. Del jugador siempre "fire". Del rival (R4.2): "reload" si le toca recargar; si la actual
-- es su última bala viva, la siguiente es "reload"; tras "reload", "unknown".
-- Si ese lado está enlazado (Lazo), su primera entrada "fire" lleva lassoed = true: será un clic.
function M:visible(side)
    local list = self:_visible(side)
    if self:fighter(side).lassoed then
        for _, v in ipairs(list) do
            if v.intent == "fire" then v.lassoed = true break end
        end
    end
    return list
end

-- Combos en la intención (Spec 012 R3.5): una entrada "fire" con bala que activará un combo lleva
-- combo = id (Combos.find, con las recámaras ya disparadas en la simulación como huecos). Nudo solo
-- si el blanco tiene escudo ahora; Salto de plata no con caños independientes; la entrada enlazada
-- (será un clic) no lleva combo. En la intención del rival, tras un Salto de plata la entrada que
-- sigue al final de ese disparo (con ráfagas, tras la última recámara) es la recámara a la que salta
-- el puntero (Combos.skip_target).
local function entry_combo(self, side, slot, bullet, gone, lassoed)
    if not bullet or lassoed then return nil end
    local f = self:fighter(side)
    local id = Combos.find(f.cylinder, bullet, slot, gone)
    if not id then return nil end
    local effect = ComboData[id].effect
    if effect == "shield_break" and self:fighter(other(side)).shield <= 0 then return nil end
    if effect == "pointer_skip" and f.barrels then return nil end
    return id
end

function M:_visible(side)
    local cyl = self:fighter(side).cylinder
    local lasso = self:fighter(side).lassoed
    local list = {}
    -- La Recortada no sigue el puntero: sus caños son elecciones independientes. Mostrar solo
    -- los que siguen vivos evita que "Ahora" anuncie un caño ya gastado cuando el otro aún se puede usar.
    if side == "player" and self.player_weapon.independent_barrels then
        for slot = 1, cyl:size() do
            if cyl:live(slot) then
                local b = cyl:get(slot)
                list[#list + 1] = { slot = slot, bullet = b, intent = "fire",
                    combo = entry_combo(self, side, slot, b, nil, lasso and #list == 0) }
            end
        end
        return list
    end
    if side == "rival" then
        -- Simula sus turnos siguientes sin tocar el estado: el jugador no cambia el tambor del rival.
        local rw = self.rival_weapon
        local live = rw.independent_barrels and cyl:live_count() or cyl:live_ahead()
        local loaded, reloaded, fired = has_load(self.rival), false, {}
        local action = M.rival_action(self)
        local nxt = cyl:index_ahead(0) -- recámara que dispararía en la siguiente entrada "fire"
        local first_fire = true
        local volley_left, skip_pending = 0, false -- recámaras que quedan del disparo en curso
        for n = 0, M.VISIBLE[side] - 1 do
            if reloaded then
                list[#list + 1] = { intent = "unknown" }
            elseif n == 0 and action == "spin" then
                list[#list + 1] = { intent = "spin" }
            elseif action == "spin" then
                list[#list + 1] = { intent = "unknown" }
            elseif (n == 0 and action == "reload") or (live == 0 and loaded) then
                list[#list + 1] = { intent = "reload" }
                reloaded = true
            else
                local slot = nxt
                if slot then -- sin tambor circular no hay recámara más allá de la última
                    local b = not fired[slot] and cyl:live(slot) or nil
                    local combo = entry_combo(self, side, slot, b, fired, lasso and first_fire)
                    first_fire = false
                    list[#list + 1] = { slot = slot, bullet = b, intent = "fire", combo = combo }
                    fired[slot] = true
                    if b then live = live - 1 end
                    if volley_left == 0 then -- empieza un disparo: tantas recámaras como volley_count
                        local most = cyl.circular and cyl:size() or math.max(cyl:size() - slot + 1, 1)
                        volley_left = math.max(1, math.min(rw.shots_per_fire or 1, most))
                    end
                    volley_left = volley_left - 1
                    if combo and ComboData[combo].effect == "pointer_skip" then skip_pending = true end
                    local after = slot + 1
                    if cyl.circular then after = (after - 1) % cyl:size() + 1 end
                    -- El salto va al terminar el disparo entero (R3.4), no a mitad de ráfaga.
                    if skip_pending and volley_left == 0 then
                        after = Combos.skip_target(cyl, after, fired)
                        skip_pending = false
                    end
                    nxt = after <= cyl:size() and after or nil
                end
            end
        end
        return list
    end
    local gone = {}
    for n = 0, M.VISIBLE[side] - 1 do
        local slot = cyl:index_ahead(n)
        if slot then
            local b = cyl:peek(n)
            list[#list + 1] = { slot = slot, bullet = b, intent = "fire",
                combo = entry_combo(self, side, slot, b, gone, lasso and n == 0) }
            gone[slot] = true
        end
    end
    return list
end

-- Recámaras que puede disparar el jugador de una vez: las del arma, o con can_fire_all todas las
-- que le quedan por delante.
function M:max_shots()
    if not self.player_weapon.can_fire_all then return self.player_weapon.shots_per_fire or 1 end
    local cyl = self.player.cylinder
    if self.player_weapon.independent_barrels then return cyl:live_count() end
    return cyl.circular and cyl:size() or math.max(cyl:size() - cyl.pointer + 1, 1)
end

-- El arma permite elegir cuántas recámaras disparar y ahora quedan al menos dos.
function M:can_fire_all()
    return self:can_fire() and self.player_weapon.can_fire_all == true and self:max_shots() >= 2
end

-- Dispara n recámaras seguidas (D-067). Sin n, las del arma (shots_per_fire). Con can_fire_all, n va
-- de 1 a max_shots(); sin él, n solo puede ser shots_per_fire.
function M:player_fire(n)
    if not self:can_fire() then error("no se puede disparar ahora (fase " .. self.phase .. ")", 2) end
    local per = self.player_weapon.shots_per_fire or 1
    if n ~= nil then
        if type(n) ~= "number" or n < 1 or n % 1 ~= 0 then error("número de disparos no válido: " .. tostring(n), 2) end
        if self.player_weapon.can_fire_all then
            if n > self:max_shots() then error("no quedan " .. n .. " recámaras por delante", 2) end
        elseif n ~= per then
            error("el arma dispara " .. per .. " por disparo, no " .. n, 2)
        end
    end
    local slots
    if self.player_weapon.independent_barrels then
        local count = n or 1
        slots = {}
        for i = 1, self.player.cylinder:size() do
            if self.player.cylinder:live(i) then slots[#slots + 1] = i end
            if #slots == count then break end
        end
        if #slots ~= count then error("no quedan " .. count .. " caños cargados", 2) end
    end
    record(self, { t = "fire", n = n })
    local events = {}
    if not fire(self, events, "player", n, slots) then
        self.phase = "rival"
    end
    return events
end

-- Dispara los caños indicados en ese orden. Solo vale para armas con caños independientes y
-- cada caño debe seguir cargado; permite elegir un caño o descargar ambos sin usar el puntero.
function M:player_fire_slots(slots)
    if not self:can_fire() then error("no se puede disparar ahora (fase " .. self.phase .. ")", 2) end
    if not self.player_weapon.independent_barrels then error("el arma no tiene caños independientes", 2) end
    if type(slots) ~= "table" or #slots < 1 or #slots > self:max_shots() then error("caños no válidos", 2) end
    local seen = {}
    for _, slot in ipairs(slots) do
        if type(slot) ~= "number" or slot % 1 ~= 0 or seen[slot] or not self.player.cylinder:live(slot) then
            error("caños no válidos", 2)
        end
        seen[slot] = true
    end
    local logged = {}
    for k, slot in ipairs(slots) do logged[k] = slot end
    record(self, { t = "barrels", slots = logged })
    local events = {}
    if not fire(self, events, "player", nil, slots) then self.phase = "rival" end
    return events
end

-- Recarga del rival (R4.1): vuelve a cargar su última carga (sus mismas balas en el mismo orden),
-- emite { type = "reload", who = "rival", bullets, forced = true } y, si el arma gira tras
-- recargar, { type = "spin", who = "rival", slot, reload = true }. No dispara.
-- Con una recarga gratis del Cierre pendiente (Spec 012 R5), el "reload" lleva free = true, no pierde
-- turnos y devuelve true: rival_turn dispara a continuación en el mismo turno.
local function rival_reload(self, events)
    local r = self.rival
    local copy = {}
    for i = 1, r.cylinder:size() do copy[i] = r.last_load[i] or false end
    r.cylinder:reload(copy)
    r.last_fired = nil
    r.spun = false
    local free = r.free_reload
    r.free_reload = false
    r.reload_wait = free and 0 or math.max((self.rival_weapon.reload_turns or 1) - 1, 0)
    local ev_bullets = {}
    for i, id in ipairs(copy) do ev_bullets[i] = id end
    push(self, events, { type = "reload", who = "rival", bullets = ev_bullets, forced = true, free = free or nil })
    if self.rival_weapon.spin_on_reload then
        push(self, events, { type = "spin", who = "rival", slot = r.cylinder:spin(self.rng), reload = true })
    end
    return free
end

-- Turno completo del rival y comienzo del turno del jugador. El rival dispara, salvo que al
-- empezar su turno (tras quemaduras, mechas y escudo) no le quede ninguna bala sin gastar:
-- entonces recarga y no dispara (R4.1).
function M:rival_turn()
    if self.phase ~= "rival" then error("no es el turno del rival (fase " .. self.phase .. ")", 2) end
    record(self, { t = "rival" })
    local events = {}
    -- Con reload_turns > 1 quien recargó pierde los turnos siguientes (evento "reload_wait"): el otro
    -- lado actúa sin que él lo haga ni se le apliquen quemaduras, mechas o pérdida de escudo.
    repeat
        local again = false
        if self.rival.reload_wait > 0 then
            self.rival.reload_wait = self.rival.reload_wait - 1
            push(self, events, { type = "reload_wait", who = "rival", turns_left = self.rival.reload_wait })
        else
            if start_turn(self, events, "rival") then return events end
            -- rival_decider (opcional, directo de la Spec 011): lo decide una persona en vez de la IA.
            local action = self.rival_decider and self.rival_decider(self) or M.rival_action(self)
            if action == "reload" then
                if rival_reload(self, events) and fire(self, events, "rival") then
                    return events
                end
            else
                if action == "spin" then
                    self.rival.spins_left = self.rival.spins_left - 1
                    self.rival.spun = true -- Trébol (Spec 012 R5)
                    local slot = self.rival.cylinder:spin(self.rng)
                    push(self, events, { type = "spin", who = "rival", slot = slot,
                        spins_left = self.rival.spins_left, voluntary = true })
                end
                if fire(self, events, "rival") then
                return events
                end
            end
        end
        if self.player.reload_wait > 0 then
            self.player.reload_wait = self.player.reload_wait - 1
            push(self, events, { type = "reload_wait", who = "player", turns_left = self.player.reload_wait })
            again = true
        end
    until not again
    start_turn(self, events, "player")
    return events
end

return M
