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
--   d:player_wait()      -- solo en turno caliente (arma con overheat, Spec 013 R1.3): espera y pasa el turno
--   d:player_lever()     -- arma con lever (Spec 013 R4): salta la recámara actual; el turno sigue
--   d:player_cut(dir)    -- Corte de El Tahúr con un arma sin giro (Spec 015 R4.2): mueve el puntero
--                        -- 1 recámara (dir = 1 o -1) o invierte los caños; el turno sigue
--   d:rival_turn()       -- inicio de turno del rival, su disparo (o recarga) e inicio del jugador
-- Cada acción devuelve la lista ordenada de eventos que produjo; d.history guarda todos.
-- Una acción no permitida en la fase actual lanza un error (la UI y el bot consultan can_*).
--
-- Registro de acciones (Spec 011 R1.1): d.actions es la lista de acciones aplicadas, en orden, solo
-- las válidas: { t = "spin" }, { t = "choose", i }, { t = "fire", n } (n puede faltar),
-- { t = "barrels", slots } (dos caños), { t = "reload", bullets, hold } (hold = true: cerrar sin girar), { t = "incident", method }
-- (pago del suceso), { t = "wait" } (esperar en turno caliente), { t = "lever" } (palanca),
-- { t = "cut", dir } (Corte de El Tahúr) y { t = "rival" } (rival_turn).
-- Calentón (Spec 013 R1.3 a R1.5): tras un disparo con un arma con overheat, el tirador queda
-- caliente (evento hot { who }). Su turno siguiente empieza como siempre (quemaduras, mechas, escudo
-- y suceso), pero no dispara ni gira: espera (wait { who }) o recarga (reload con hot = true, que
-- usa ese turno, no cuesta el siguiente y termina el turno aunque fuera gratis). Después vuelve a
-- estar frío.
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
local Effects = require("src.rules.effects")
local Weapons = require("src.data.weapons")
local Traits = require("src.rules.traits")
local Conditions = require("src.rules.conditions")
local Incidents = require("src.data.incidents")
local Combos = require("src.rules.combos")
local ComboData = require("src.data.combos")
local RivalData = require("src.data.rivals")
local RunData = require("src.data.run")

local M = {}
M.__index = M

-- Primer turno (Spec 015 R2.3, D-167): empieza siempre el jugador (M.FIRST, también d.first) y, en
-- su primer turno, un disparo resuelve como mucho RunData.first_turn_limit recámaras. Sin tirada del
-- generador. player_fire(n) y player_fire_slots no rechazan la petición: la recortan (los primeros
-- caños pedidos; con la Trilladora 1 recámara, el puntero avanza 1 y el calentón se aplica igual) y
-- emiten { type = "first_turn_limit", who, asked, fired } antes del primer "fire". El registro de
-- acciones guarda la petición, así que la repetición recorta igual.
-- Excepción (Spec 018 R4, D-212): en el modo "Al azar", Duel.new(..., first = "rival") hace que empiece el
-- rival; Duel.new juega su primer turno y devuelve sus eventos tras los de la preparación.
M.FIRST = "player"

M.VISIBLE = { player = 3, rival = 2 }

local function make_fighter(side, def, weapon)
    local trait = Traits.normalize(def) -- tabla de src/data/characters.lua; el texto viejo se convierte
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
        -- El combatiente conserva su forma de antes: trait es el kind en texto (el del evento "trait")
        -- y forced_reload_at el umbral; la tabla con sus números va en trait_def (src/rules/traits.lua).
        trait = trait and trait.kind,
        trait_def = trait,
        forced_reload_at = trait and trait.at, -- solo free_forced_reload lleva `at`
        behavior = def.behavior or "fixed", -- IA del rival: fixed, steady o tactical (Spec 009 R3)
        spins_left = weapon.voluntary_spins or 0,
        threshold_reloaded = false, -- ya recargó por el umbral en este turno (solo una vez por turno)
        last_fired = nil, -- id de la bala del disparo anterior (nil tras clic o recarga); chain_bonus
        dodge = false, -- Esquiva pendiente: anula el siguiente daño (D-048)
        lassoed = false, -- Lazo: su siguiente disparo es clic y gasta la bala (D-048)
        lasso_free = false, -- Respiro (Spec 015 R1.3, D-166): un Lazo le hizo clic; el siguiente no le sujeta
        bonus = def.bonus, -- Saloon (Spec 004 R4, D-050): { bullet_id, amount, slot } o nil (slot: una recámara, Spec 016 R3)
        upgrades = def.upgrades, -- Armero (Spec 015 R13): bala -> suma a su daño o escudo, o nil
        free_reload = false, -- Cierre (Spec 012 R5): la siguiente recarga no cuesta el turno
        barrel = 0, -- Barril de Juana (Spec 016 R7): escudo que dura entre turnos y se pierde al recargar
        reload_shield = nil, -- Dos tiempos (Spec 018 R2): { amount, combo } que cobra al recargar
        shots_since_reload = 0, -- impactos propios desde la última recarga (Plata, Spec 016 R5); a 0 al cerrar una recarga
        spun = false, -- giró de forma voluntaria en este turno y aún no ha disparado (Trébol)
        hot = false, -- calentón (Spec 013 R1.3): su turno propio siguiente es caliente
        lever_used = false, -- ya usó la palanca en este turno (Spec 013 R4.1)
        -- Corte de El Tahúr con un arma sin giro (Spec 015 R4.2, D-168): usos por recarga (nil sin
        -- Corte), los que le quedan desde la última recarga y si la próxima descarga doble va al revés.
        cut_per_reload = Traits.cut_per_reload(def, weapon),
        cuts_left = Traits.cut_per_reload(def, weapon) or 0,
        barrels_swapped = false,
        max_fuses = weapon.max_fuses, -- tope de mechas del arma (R1.6); nil = el de la Dinamita
        damage_mod = weapon.damage_mod or 0, -- daño por impacto del arma (Spec 014 R2.3)
        volley_shield = weapon.volley_shield,
        damage_mod_name = weapon.damage_mod_name,
        weapon_id = Combos.weapon_id(weapon), -- combos de su arma (Spec 013 R3); nil = los de la base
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

local function finish(self, events, winner, tiebreak)
    self.phase = "over"
    self.winner = winner
    self.tiebreak = tiebreak
    push(self, events, { type = "win", who = winner, tiebreak = tiebreak })
    return true
end

-- Solo se comparan los cierres de ronda. Curarse y volver al mismo mínimo
-- no reinicia el contador. Una baja en la última acción siempre tiene prioridad.
function M:rounds_left()
    local rule = RunData.tiebreak
    return math.min(rule.limit - self.rounds, rule.stagnant - self.stagnant)
end

local function end_round(self, events)
    local p, r = self.player, self.rival
    self.rounds = self.rounds + 1
    if p.hp < self.low_player or r.hp < self.low_rival then
        self.low_player = math.min(self.low_player, p.hp)
        self.low_rival = math.min(self.low_rival, r.hp)
        self.stagnant = 0
    else
        self.stagnant = self.stagnant + 1
    end
    if self:rounds_left() > 0 then return false end
    local diff = p.hp * r.max_hp - r.hp * p.max_hp
    if diff == 0 then return finish(self, events, other(self.first), "second") end
    return finish(self, events, diff > 0 and "player" or "rival", "health")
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
    return finish(self, events, winner)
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
        f.burn_turns = penalty.burn_turns -- quemadura normal: se renueva, no se acumula
        f.burn_amount = Effects.default_burn()
        push(self, events, { type = "incident_pay", who = side, id = inc.id, method = method, amount = penalty.burn_turns })
        push(self, events, { type = "burn", target = side, turns = penalty.burn_turns,
            amount = f.burn_amount, incident = true })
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
    actor.lever_used = false
    push(self, events, { type = "turn", who = side, turn = self.turn })

    if actor.burn_turns > 0 then
        actor.burn_turns = actor.burn_turns - 1
        local ev = Bullets.deal_damage(actor, Effects.burn_amount(actor))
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

-- Cuenta atrás (Spec 013 R3.5): cuando `side` recarga, antes de cerrar la carga, cada mecha suya
-- con countdown estalla ya, con su daño normal: damage { cause = "fuse", combo = id del combo que la
-- puso (fuse.combo), source }. Después sale de la lista (una que ya estalló por sus turnos no hace nada más). Devuelve
-- true si el duelo termina.
local function countdown_burst(self, events, side)
    local actor, foe = self:fighter(side), self:fighter(other(side))
    local remaining, burst = {}, false
    for _, fuse in ipairs(actor.fuses) do
        if fuse.countdown then
            local ev = Bullets.deal_damage(foe, fuse.damage)
            ev.source = side
            ev.cause = "fuse"
            ev.combo = fuse.combo
            push(self, events, ev)
            burst = true
        else
            remaining[#remaining + 1] = fuse
        end
    end
    actor.fuses = remaining
    return burst and check_end(self, events)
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
-- countdown: la mecha de esta Dinamita estalla al recargar (Cuenta atrás, Spec 013 R3.5).
local function resolve_bullet(out, bullet, shooter, target, dead_slots, extra, fuse_turns, volley_of, countdown)
    local ctx = { shooter = shooter, target = target, dead_slots = dead_slots, extra = extra, fuse_turns = fuse_turns,
        volley_of = volley_of, countdown = countdown }
    for _, ev in ipairs(Bullets.resolve(bullet, ctx)) do
        ev.source = shooter.side
        ev.bullet = bullet
        out[#out + 1] = ev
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
-- Sin tambor (Preview.plan) no hay combos. Devuelve el fuse_turns del combo (o nil) y true si la
-- mecha de la Dinamita lleva Cuenta atrás.
-- Por arma (Spec 013 R3, D-141): Combos.find con shooter.weapon_id. Variantes: Trilladora, la Mecha
-- corta con effect "burn_turns": solo si el blanco está quemado con menos de burn_turns turnos, su
-- quemadura pasa a burn_turns (se fija, no se suma) y sale { type = "burn", target, turns, amount,
-- source, bullet = la vecina del combo, combo }; la mecha dura lo de siempre. Recortada, volley_only: la vecina
-- tiene que estar en `volley` (recámaras del disparo en curso, si tiene 2 o más). Carabina, Cuenta
-- atrás ("on_reload"): solo si la mecha va a prender (por debajo del tope); esa mecha lleva
-- countdown = true y estalla cuando su tirador recarga (countdown_burst).
-- Spec 014 R5: qué hace cada efecto de combo y cuándo actúa lo ejecuta src/rules/effects.lua
-- (combo_ready y run_combo); aquí solo se busca el combo y se emite su evento "combo". Devuelve el
-- fuse_turns del combo y el id del combo de la Cuenta atrás (o nil).
local function apply_combo(events, shooter, target, bullet, slot, volley)
    local id, neighbor = Combos.find(shooter.cylinder, bullet, slot, nil, shooter.weapon_id, volley)
    if not id then return nil end
    local c = Combos.spec(id, shooter.weapon_id)
    local ctx = { shooter = shooter, target = target, bullet = bullet }
    if not Effects.combo_ready(c, ctx) then return nil end
    events[#events + 1] = { type = "combo", who = shooter.side, combo = id, slot = slot, neighbor_slot = neighbor }
    return Effects.run_combo(id, c, ctx, events)
end

-- Saloon (Spec 016 R3.2): lo que suma el bonus a la bala de esa recámara, o nil. Con slot (una recámara)
-- solo la suya; sin slot (datos viejos y pruebas), todas las de esa bala.
function M.saloon_amount(bonus, bullet, slot)
    if not (bullet and bonus and bonus.bullet_id == bullet) then return nil end
    if bonus.slot ~= nil and bonus.slot ~= slot then return nil end
    return bonus.amount
end

-- volley_of (opcional, 1 por defecto): recámaras del disparo del que forma parte; Postas hace sus 3
-- impactos con 2 o más, también en cada resolución de El Chico (Spec 012 R5.4).
-- volley (opcional): { [recámara] = true } de las del disparo en curso si tiene 2 o más (Mecha
-- corta de la Recortada, Spec 013 R3.4).
function M.resolve_shot(shooter, target, bullet, slot, dead_slots, volley_of, volley)
    local events = {}
    local side = shooter.side
    local fuse_turns, countdown = apply_combo(events, shooter, target, bullet, slot, volley)
    -- Rasgo chain_bonus (El Predicador, R7.2): misma bala que en su disparo anterior = +N, sin
    -- acumular. Un clic (vacía o gastada) rompe la cadena; la recarga también (ver reloads).
    local extra = Traits.chain(shooter, bullet)
    if extra then
        events[#events + 1] = { type = "trait", who = side, trait = "chain_bonus", slot = slot, bullet = bullet, amount = extra }
    end
    shooter.last_fired = bullet
    -- Saloon (D-050): la bala elegida suma bonus.amount a su número en cada resolución, como la
    -- cadena (ctx.extra), también en la segunda de El Chico.
    local saloon = M.saloon_amount(shooter.bonus, bullet, slot)
    if saloon then extra = (extra or 0) + saloon end
    resolve_bullet(events, bullet, shooter, target, dead_slots, extra, fuse_turns, volley_of, countdown)
    Traits.cross(events, bullet, shooter, target, slot)
    if bullet and Traits.repeats(shooter, slot) and target.hp > 0 then
        events[#events + 1] = { type = "trait", who = side, trait = "double_first_slot", slot = slot, bullet = bullet }
        fuse_turns, countdown = apply_combo(events, shooter, target, bullet, slot, volley)
        resolve_bullet(events, bullet, shooter, target, dead_slots, saloon, fuse_turns, volley_of, countdown)
        Traits.cross(events, bullet, shooter, target, slot)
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
-- together (opcional): { [recámara] = true } de las del disparo entero (ver resolve_shot).
function M.shot_events(shooter, target, volley, volley_of, selected_slot, together)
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
    -- Respiro (Spec 015 R1.3, D-166): tras ese clic el tirador queda suelto (lasso_free) hasta que
    -- resuelva una recámara sin Lazo (también un clic de hueco) o recargue; mientras, el Lazo que le
    -- llegue solo hace su daño (Effects, run.lasso).
    if shooter.lassoed then
        shooter.lassoed = false
        shooter.lasso_free = true
        shooter.last_fired = nil
        events[#events + 1] = { type = "fire", who = side, slot = slot, bullet = bullet, was_spent = was_spent or nil, lassoed = true, volley = v, volley_of = vn }
        events[#events + 1] = { type = "click", source = side, lasso = true }
        if bullet and cyl:spend(slot) then
            events[#events + 1] = { type = "spent", who = side, slot = slot, bullet = bullet }
        end
        return events
    end
    shooter.lasso_free = false
    events[#events + 1] = { type = "fire", who = side, slot = slot, bullet = bullet, was_spent = was_spent or nil, volley = v, volley_of = vn }
    for _, ev in ipairs(M.resolve_shot(shooter, target, bullet, slot, dead_slots, volley_of, together)) do
        events[#events + 1] = ev
    end
    if bullet and cyl:spend(slot) then
        events[#events + 1] = { type = "spent", who = side, slot = slot, bullet = bullet }
    end
    -- Momento after_chamber (Cierre, D-162): con las balas vivas que le quedan al tirador por delante
    -- (con caños independientes, las cargadas).
    if bullet then
        Effects.run("after_chamber", Effects.of(bullet), { shooter = shooter, bullet = bullet, slot = slot,
            live = shooter.barrels and cyl:live_count() or cyl:live_ahead() }, events)
    end
    return events
end

local function fire_one(self, events, side, volley, volley_of, selected_slot, together)
    local list = M.shot_events(self:fighter(side), self:fighter(other(side)), volley, volley_of, selected_slot,
        together)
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

-- Efectos del disparo entero (Spec 012 R5; Spec 014, momento after_shot de src/rules/effects.lua),
-- al terminarlo y si nadie ha caído. events[first..] son los eventos de este disparo de `count`
-- recámaras. Aquí solo se cuentan las recámaras resueltas, las que hicieron daño al blanco (damage
-- del tirador con amount > 0, tras escudo y Esquiva) y las balas que dispararon de verdad (no
-- enlazadas), con su recámara; qué hace cada una lo dicen sus efectos (Metralla:
-- burn_if_volley_hits; Trébol: refund_spin, sin pasar de los giros del arma). El Cierre actúa
-- antes, al terminar su recámara (after_chamber, en shot_events).
local function weapon_bullet_effects(self, events, side, first, count)
    local shooter, target = self:fighter(side), self:fighter(other(side))
    local chambers, hurt, fired = 0, 0, {}
    local hurt_now = false
    for i = first, #events do
        local ev = events[i]
        if ev.type == "fire" and ev.who == side then
            if hurt_now then hurt = hurt + 1 end
            chambers, hurt_now = chambers + 1, false
            if ev.bullet and not ev.lassoed then
                fired[#fired + 1] = { bullet = ev.bullet, slot = ev.slot }
            end
        elseif ev.type == "damage" and ev.source == side and ev.target == target.side and ev.amount > 0 then
            hurt_now = true
        end
    end
    if hurt_now then hurt = hurt + 1 end
    Effects.after_shot(fired, {
        shooter = shooter, target = target, count = count, chambers = chambers, hurt = hurt,
        spun = shooter.spun, max_spins = weapon_for(self, side).voluntary_spins or 0,
        spins_left = side == "player" and self.spins_left or shooter.spins_left,
        set_spins = function(n) if side == "player" then self.spins_left = n else shooter.spins_left = n end end,
        push = function(ev) push(self, events, ev) end,
    })
end

local function fire(self, events, side, n, slots, announce)
    local shooter = self:fighter(side)
    local target = self:fighter(other(side))
    local weapon = weapon_for(self, side)
    local count = slots and #slots or volley_size(shooter.cylinder, n or weapon.shots_per_fire or 1)
    -- Primer turno (Spec 015 R2.3): recorta el disparo de quien empieza.
    local limit = (not weapon.first_turn_free) and RunData.first_turn_limit or nil
    -- player_fire_slots (el botón de cada caño de la Recortada) pasa announce: el evento sale también si
    -- ya pide un solo disparo con un arma afectada, para que el registro anuncie la regla en el primer
    -- disparo real. player_fire(n), que usa el bot, no lo emite si no recorta (la huella no cambia).
    if side == self.first and self.turn == 1 and limit and (count > limit or (announce and M.first_turn_applies(weapon))) then
        push(self, events, { type = "first_turn_limit", who = side, asked = count, fired = limit })
        if count > limit then
            if slots then
                local kept = {}
                for k = 1, limit do kept[k] = slots[k] end
                slots = kept
            end
            count = limit
        end
    end
    local first = #events + 1
    -- Recámaras del disparo entero, si tiene 2 o más (Mecha corta de la Recortada, Spec 013 R3.4).
    local together
    if count >= 2 then
        together = {}
        for k = 1, count do
            local s = slots and slots[k] or shooter.cylinder:index_ahead(k - 1)
            if s then together[s] = true end
        end
    end
    for k = 1, count do
        fire_one(self, events, side, k, count, slots and slots[k] or nil, together)
        if shooter.hp <= 0 or target.hp <= 0 then break end
    end
    -- Salto de plata (Spec 012 R3.4): si en este disparo se activó, al terminarlo entero el puntero
    -- salta desde donde quede hasta la siguiente bala viva (Combos.skip_target). Evento
    -- { type = "pointer_skip", who, from, to } solo si se mueve. Lo ejecuta el intérprete (momento
    -- after_shot de los combos, src/rules/effects.lua).
    if shooter.hp > 0 and target.hp > 0 then
        Effects.combo_after_shot(events, first, { shooter = shooter,
            push = function(ev) push(self, events, ev) end })
    end
    if shooter.hp > 0 and target.hp > 0 then
        weapon_bullet_effects(self, events, side, first, count)
    end
    shooter.spun = false -- el Trébol solo cuenta en el disparo que sigue al giro
    -- Calentón (Spec 013 R1.3): tras el disparo entero, si nadie ha caído, el siguiente turno propio
    -- del tirador es caliente. Evento { type = "hot", who }.
    if weapon.overheat and shooter.hp > 0 and target.hp > 0 then
        shooter.hot = true
        push(self, events, { type = "hot", who = side })
    end
    return check_end(self, events)
end
-- Rasgo choose_spin (El Tahúr, R6.2): en lugar de girar, saca dos recámaras distintas al azar y
-- espera player_choose_spin(i). kind: "start" (giro al empezar el duelo), "reload" (tras recargar)
-- o "voluntary" (gasta giro). Tras elegir, la fase pasa a then_phase. No toca self.phase.
local function offer_spin(self, events, kind, then_phase)
    local options = Traits.spin_options(self.player, self.rng, self.player.cylinder:size())
    self.spin_options = options
    self.choose_kind = kind
    self.choose_then = then_phase
    local copy = {}
    for i, v in ipairs(options) do copy[i] = v end
    push(self, events, {
        type = "spin_options", who = "player", options = copy,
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
local rival_play -- turno del rival sin registro de acción (más abajo); lo usa M.new si empieza el rival
function M.new(player_def, rival_def, seed, player_weapon, condition, rival_weapon, incident, first)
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
    self.rounds, self.stagnant = 0, 0
    self.low_player, self.low_rival = self.player.hp, self.rival.hp
    self.first = first or M.FIRST -- quien empieza (Spec 015 R2.3): sin tirada, el jugador salvo first = "rival" (Spec 018 R4)
    self.phase = "start"
    self.winner = nil
    self.history = {}
    self.actions = {}

    local events = {}
    for _, ev in ipairs(Conditions.on_start(self)) do push(self, events, ev) end
    local choosing = false
    if self.player_weapon.spin_on_start then
        if Traits.chooses_spin(self.player) then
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
    if self.first == "rival" then
        -- Spec 018 R4 (D-212): empieza el rival. Su turno no va al registro de acciones: Duel.new lo repite igual.
        if choosing then error("empieza el rival: el jugador no puede elegir el giro inicial", 2) end
        self.phase = "rival"
        for _, ev in ipairs(rival_play(self)) do events[#events + 1] = ev end
        return self, events
    end
    -- El Tahúr elige su giro inicial ya en su turno (tras el evento "turn").
    if not start_turn(self, events, "player") and choosing then
        self.phase = "choose"
    end
    return self, events
end

-- Recarga obligatoria (R2.2): es el turno del jugador y no le queda ninguna bala sin gastar.
-- Durante el turno el número de balas vivas solo cambia al disparar, que lo termina, así que
-- equivale a comprobarlo al empezar el turno (tras quemaduras, mechas y escudo). La palanca
-- (Spec 013 R4.1) también lo cambia sin terminar el turno: sin balas por delante, recarga obligatoria.
-- Spec 012 R1: con forced_reload_at (La Viuda) también es obligatoria con esa cantidad de balas
-- vivas o menos, con el tope capacidad - 2 del arma. El umbral vale una vez por turno: tras una
-- recarga gratis que deja pocas balas (carga corta) puede disparar.
local function player_live(self)
    local cyl = self.player.cylinder
    return self.player_weapon.independent_barrels and cyl:live_count() or cyl:live_ahead()
end

-- Spec 013 R5 (D-143): en armas no circulares (Carabina y Recortada) el umbral es 0.
function M:forced_reload_threshold()
    local p = self.player
    if not p.cylinder.circular then return 0 end
    local cap = math.max(p.cylinder:size() - 2, 0)
    local at = Traits.forced_reload_at(p)
    -- Spec 016 tarea 12 (D-193, propuesta 1): con un arma de ráfaga también salta con menos balas
    -- vivas que las que dispara cada disparo (shots_per_fire - 1 o menos). Con 1 por disparo, igual.
    if at > 0 then at = math.max(at, (self.player_weapon.shots_per_fire or 1) - 1) end
    return math.min(at, cap)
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
        and not self.player.hot and Conditions.spins_allowed(self)
end

-- Tormenta (R3.4): la pantalla y el bot del jugador no deben mostrar ni usar d:visible("rival").
-- Las reglas no cambian.
function M:hides_intent()
    return Conditions.hides_intent(self)
end

-- Turno caliente (Spec 013 R1.3): no se dispara ni se gira; se espera o se recarga.
function M:can_fire()
    return self.phase == "player" and not self:must_reload() and not self.player.hot
end

-- ¿Es caliente el turno de `side` (o, fuera de su turno, lo será el siguiente)?
function M:is_hot(side)
    return self:fighter(side or "player").hot == true
end

-- Esperar (R1.3): solo en el turno caliente del jugador y si no tiene que recargar.
function M:can_wait()
    return self.phase == "player" and self.player.hot and not self:must_reload()
end

-- Espera a que se enfríe: emite { type = "wait", who = "player" }, apunta { t = "wait" }, el arma
-- queda fría y el turno pasa al rival. Fuera del turno caliente, error sin cambiar nada.
function M:player_wait()
    if not self:can_wait() then error("no se puede esperar ahora (fase " .. self.phase .. ")", 2) end
    record(self, { t = "wait" })
    local events = {}
    self.player.hot = false
    push(self, events, { type = "wait", who = "player" })
    self.phase = "rival"
    return events
end

-- Palanca (Spec 013 R4.1, R4.2, R4.4): en el turno del jugador, con un arma con lever, una vez por
-- turno, con una recámara bajo el puntero (también un hueco) y si no tiene que recargar. Mediodía
-- no la prohíbe: no es un giro. El rival no la usa (R4.5).
function M:can_lever()
    local p = self.player
    return self.phase == "player" and self.player_weapon.lever == true and not p.lever_used and not p.hot
        and p.cylinder:index_ahead(0) ~= nil and not self:must_reload()
end

-- Salta la recámara actual sin dispararla: si tenía bala viva queda gastada sin efecto hasta la
-- siguiente recarga (cuenta como hueco para la Plata y el Salto de plata y como gastada para el
-- pago del suceso, R4.6), el puntero avanza, emite { type = "lever", who = "player", slot, bullet }
-- (bullet nil si era un hueco o ya estaba gastada) y apunta { t = "lever" }. El turno sigue:
-- dispara, recarga o, sin balas por delante, recarga obligatoria. No usa el generador.
function M:player_lever()
    if not self:can_lever() then error("no se puede usar la palanca ahora (fase " .. self.phase .. ")", 2) end
    record(self, { t = "lever" })
    local p = self.player
    local cyl = p.cylinder
    local slot = cyl:index_ahead(0)
    local bullet = cyl:live(slot)
    cyl:spend(slot)
    cyl.pointer = cyl.circular and cyl:index_ahead(1) or cyl.pointer + 1
    p.lever_used = true
    local events = {}
    push(self, events, { type = "lever", who = "player", slot = slot, bullet = bullet })
    return events
end

-- Corte de El Tahúr (Spec 015 R4.2, D-168): con un arma sin giro (Traits.cut_per_reload), en su
-- turno, cut_per_reload veces por recarga (también la carga inicial). Recámara a la que iría el
-- puntero de `f` con dir (1 adelante, -1 atrás); sin tambor circular, nil fuera del tambor.
local function cut_to(f, dir)
    local cyl = f.cylinder
    if cyl.circular then return (cyl.pointer - 1 + dir) % cyl:size() + 1 end
    local to = cyl.pointer + dir
    if to < 1 or to > cyl:size() then return nil end
    return to
end

-- Aplica el Corte a `f`: con caños independientes invierte el orden de la próxima descarga doble
-- (evento { type = "cut", who, dir, swap = true, reversed }); si no, mueve el puntero sin disparar
-- ni gastar la bala ({ type = "cut", who, dir, from, to, bullet }, bullet nil si "to" es un hueco).
-- No usa el generador. No es un disparo: no toca la cadena de El Predicador ni el Lazo.
local function apply_cut(self, events, f, dir)
    f.cuts_left = f.cuts_left - 1
    if f.barrels then
        f.barrels_swapped = not f.barrels_swapped
        push(self, events, { type = "cut", who = f.side, dir = dir, swap = true, reversed = f.barrels_swapped })
        return
    end
    local from, to = f.cylinder.pointer, cut_to(f, dir)
    f.cylinder.pointer = to
    push(self, events, { type = "cut", who = f.side, dir = dir, from = from, to = to, bullet = f.cylinder:live(to) })
end

-- ¿Puede el jugador usar el Corte ahora (con dir, en esa dirección)? En su turno, con usos, sin
-- turno caliente ni recarga obligatoria (la fase del suceso y la elección no son "player"). Con
-- caños independientes, si le quedan dos cargados y puede descargarlos juntos este turno (en el
-- primer turno de un solo disparo, D-167, no hay descarga doble y el Corte no se gasta); si no, si
-- el puntero cabe.
function M:can_cut(dir)
    local p = self.player
    if self.phase ~= "player" or p.cuts_left < 1 or p.hot or self:must_reload() then return false end
    if dir ~= nil and dir ~= 1 and dir ~= -1 then return false end
    if p.barrels then
        local cap = self:first_turn_cap("player")
        return p.cylinder:live_count() >= 2 and (cap == nil or cap >= 2)
    end
    if dir then return cut_to(p, dir) ~= nil end
    return cut_to(p, 1) ~= nil or cut_to(p, -1) ~= nil
end

-- Usa el Corte en la dirección dir (1 o -1) y apunta { t = "cut", dir }. El turno sigue. Si no se
-- puede, error sin cambiar nada.
function M:player_cut(dir)
    if dir == nil or not self:can_cut(dir) then
        error("no se puede usar el Corte ahora (fase " .. self.phase .. ", dir " .. tostring(dir) .. ")", 2)
    end
    record(self, { t = "cut", dir = dir })
    local events = {}
    apply_cut(self, events, self.player, dir)
    return events
end

-- Recámara a la que irá el puntero del jugador con el Corte en dir (para los botones), o nil.
function M:cut_target(dir)
    if not self:can_cut(dir) or self.player.barrels then return nil end
    return cut_to(self.player, dir)
end

-- Corte del rival (IA de las fotos, R4.2): si va a disparar, con la misma lógica de valor que la
-- Palanca del bot (Bot.pointer_cut: hueco bajo el puntero, o la recámara de al lado vale al menos
-- LEVER_GAIN más). Con caños independientes no (el rival descarga los caños juntos, D-215), ni caliente
-- ni enlazado. Devuelve dir o nil. Bot se carga aquí porque bot.lua carga este módulo.
function M.rival_cut(self)
    local r = self.rival
    if self.rival_decider or r.cuts_left < 1 or r.barrels or r.hot or r.lassoed then return nil end
    if r.cylinder:index_ahead(0) == nil then return nil end
    return require("src.rules.bot").pointer_cut(self, "rival", { [1] = cut_to(r, 1), [-1] = cut_to(r, -1) })
end

-- Orden de la descarga doble de `f` (caños independientes): al revés si el Corte lo pidió; el
-- Corte se gasta en ella.
local function barrel_order(f, slots)
    if not (f.barrels_swapped and #slots >= 2) then return slots end
    f.barrels_swapped = false
    local out = {}
    for k = #slots, 1, -1 do out[#out + 1] = slots[k] end
    return out
end

-- Recargar en lugar de disparar (R2.1): en el turno del jugador, con cualquier estado del tambor.
-- La Viuda (free_forced_reload, R7.1) no tiene recarga voluntaria: solo la obligatoria.
function M:can_reload()
    if self.phase ~= "player" then return false end
    return not Traits.free_forced_reload(self.player) or self:must_reload()
end

-- Coste de la recarga del jugador ahora (Spec 013 R2), con las mismas reglas que
-- player_reload_close: { free = "trait" } (La Viuda, recarga obligatoria), { free = id de la bala con
-- free_reload_if_last } (Cierre pendiente) o { turns = N } (turnos propios que pierde: reload_turns del arma, mínimo 1).
function M:reload_cost()
    local p = self.player
    local cost
    if p.hot then cost = { hot = true } -- usa el turno caliente y no cuesta el siguiente (R1.3)
    elseif Traits.free_forced_reload(p) and self:must_reload() then cost = { free = "trait" }
    elseif p.free_reload then cost = { free = Effects.bullet_with("free_reload_if_last") }
    else cost = { turns = math.max(self.player_weapon.reload_turns or 1, 1) } end
    -- Barril de Juana (Spec 016 R7.6): recargar lo pierde; el botón avisa.
    if (p.barrel or 0) > 0 then cost.barrel = p.barrel end
    return cost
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
    if self:trait_holds_reload() then return "esta recarga ya cierra sin girar" end
    local cost = self.player_weapon.hold_spin_cost
    if not self.player_weapon.spin_on_reload or not cost then return "este arma no gira al recargar" end
    if not Conditions.spins_allowed(self) then return "la condición del duelo no deja girar" end
    if self.spins_left < cost then return "no te quedan giros" end
    return nil
end

function M:can_hold_spin()
    return self:hold_spin_refusal() == nil
end

-- La Viuda con hold (Spec 015 R5.2, D-169): true si la recarga en curso es su recarga gratis y el
-- arma giraría al recargar; entonces cierra sin girar, sin gastar giros ni sacar números.
function M:trait_holds_reload()
    local p = self.player
    return self:is_reloading() and self.reload_forced == true and Traits.free_forced_reload(p)
        and Traits.holds_reload(p) and not p.hot and self.player_weapon.spin_on_reload == true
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
-- La recarga gratis de La Viuda con hold (Spec 015 R5.2, D-169, trait_holds_reload) cierra igual sin
-- girar, pero sin gastar giros ni pedirlo: el "spin" lleva además free = true.
-- Con una recarga gratis del Cierre pendiente (Spec 012 R5), el "reload" lleva free = true y el turno
-- sigue siendo del jugador (fase "player", o la elección del Tahúr y después "player").
function M:player_reload_close(load, opts)
    if not self:is_reloading() then error("no se está recargando (fase " .. self.phase .. ")", 2) end
    local hold = opts and opts.hold == true
    -- La Viuda (Spec 015 R5.2): su recarga gratis cierra sin girar sola; si además se pide hold, no
    -- cuesta nada.
    local trait_hold = self:trait_holds_reload()
    if hold and not trait_hold then
        local refusal = self:hold_spin_refusal()
        if refusal then return nil, refusal end
    end
    local list, why = check_reload(self, load)
    if not list then return nil, why end
    local p = self.player
    -- Spec 012 R1.3 y R1.6: las balas vivas que quedaban vuelven a la cartuchera (la carga sale
    -- siempre de la cartuchera entera) y el evento dice cuántas eran.
    local live_left = self.reload_forced and player_live(self) or 0
    local copy, logged = {}, {}
    for i, id in ipairs(list) do copy[i] = id; logged[i] = id end
    record(self, { t = "reload", bullets = logged, hold = hold or nil })
    local events = {}
    -- Cuenta atrás (Spec 013 R3.5): sus mechas estallan antes de cerrar la carga; si el rival cae,
    -- el duelo acaba ahí.
    if countdown_burst(self, events, "player") then
        self.reload_forced = nil
        return events
    end
    p.cylinder:reload(list)
    p.last_load = list
    local reload_shield = Effects.take_reload_shield(p) -- Dos tiempos (Spec 018 R2): escudo al recargar
    p.last_fired = nil -- la recarga rompe la cadena de El Predicador (R7.2)
    p.lasso_free = false -- la recarga acaba el respiro del Lazo (Spec 015 R1.3)
    p.spun = false -- el giro de antes de recargar ya no cuenta para el Trébol
    p.cuts_left = p.cut_per_reload or 0 -- el Corte vuelve con cada recarga (Spec 015 R4.2)
    p.barrels_swapped = false
    -- La Viuda (R7.1): con recarga obligatoria sigue su turno tras recargar y girar.
    -- Turno caliente (Spec 013 R1.3, R1.5): la recarga usa este turno, no cuesta el siguiente y el
    -- turno termina siempre, también si era gratis (La Viuda o el Cierre, que se gasta igual).
    local hot = p.hot
    p.hot = false
    local keep = self.reload_forced and Traits.free_forced_reload(p) and not hot
    -- Cierre (Spec 012 R5): la recarga pendiente se gasta en esta, aunque La Viuda ya no pierda el
    -- turno (entonces no añade nada y el evento no lleva free).
    local free = p.free_reload and not keep and not hot
    -- Spec 016 R5.4: la recarga pone a 0 los disparos de la Plata, salvo la gratis del Cierre (Cuenta larga, R6.2).
    local kept_shots
    if free and p.free_keeps_shots then
        kept_shots = p.shots_since_reload > 0 and p.shots_since_reload or nil
    else
        p.shots_since_reload = 0
    end
    p.free_reload = false
    p.free_keeps_shots = nil
    local next_phase = (keep or free) and "player" or "rival"
    -- Recarga de varios turnos (D-067): el rival actúa los siguientes sin que el jugador pueda hacerlo.
    -- La Viuda recargando de forma obligatoria sigue su turno y no pierde ninguno.
    p.reload_wait = (keep or free or hot) and 0 or math.max((self.player_weapon.reload_turns or 1) - 1, 0)
    if keep then p.threshold_reloaded = true end
    push(self, events, { type = "reload", who = "player", bullets = copy, forced = self.reload_forced,
        live_left = live_left > 0 and live_left or nil, free = free or nil, hot = hot or nil, kept_shots = kept_shots })
    if reload_shield then push(self, events, reload_shield) end
    -- Barril de Juana (Spec 016 R7.2): se pierde entero al cerrar cualquier recarga.
    if p.barrel > 0 then
        push(self, events, { type = "barrel_lost", target = "player", amount = p.barrel })
        p.barrel = 0
    end
    self.reload_forced = nil
    self.phase = next_phase
    if trait_hold then
        p.cylinder.pointer = 1
        push(self, events, { type = "spin", who = "player", slot = 1, reload = true, held = true, free = true,
            spins_left = self.spins_left })
    elseif hold then
        self.spins_left = self.spins_left - self.player_weapon.hold_spin_cost
        p.cylinder.pointer = 1
        push(self, events, { type = "spin", who = "player", slot = 1, reload = true, held = true,
            spins_left = self.spins_left })
    elseif self.player_weapon.spin_on_reload then
        if Traits.chooses_spin(p) then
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
    if Traits.chooses_spin(self.player) then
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

-- Decisión del turno caliente (Spec 013 R1.12), la misma para el rival, su intención y el bot del
-- jugador: "reload" si puede recargar y su siguiente ráfaga tendría algún clic (le quedan menos
-- balas vivas que shots_per_fire, o alguna de las recámaras de esa ráfaga está vacía o gastada);
-- si no, "wait". No toca el duelo.
function M.hot_choice(fighter, weapon, can_reload)
    if not can_reload then return "wait" end
    local cyl, per = fighter.cylinder, weapon.shots_per_fire or 1
    local live = weapon.independent_barrels and cyl:live_count() or cyl:live_ahead()
    if live < per then return "reload" end
    for n = 0, math.min(per, cyl:size()) - 1 do
        if not cyl:peek(n) then return "reload" end
    end
    return "wait"
end

-- IA de los rivales que existe (behavior de src/data/rivals.lua); la validación de datos la lee.
M.BEHAVIORS = { "fixed", "steady", "tactical" }

-- Decisión única del rival: la vista previa y el turno real llaman a esta función.
function M.rival_action(self)
    local r, cyl, w = self.rival, self.rival.cylinder, self.rival_weapon
    local live = w.independent_barrels and cyl:live_count() or cyl:live_ahead()
    if r.hot then return M.hot_choice(r, w, has_load(r)) end
    if live == 0 and has_load(r) then return "reload" end
    if r.behavior == "fixed" then return "fire" end
    -- steady y tactical recargan antes de gastar su última bala viva; steady con un arma de pocas
    -- recámaras (RivalData.ai.steady_fire_last_capacity, Spec 015 R1.4) la dispara.
    local fire_last = r.behavior == "steady" and cyl:size() <= RivalData.ai.steady_fire_last_capacity
    if live <= 1 and has_load(r) and not fire_last then return "reload" end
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
-- es su última bala viva, la siguiente es "reload"; tras "reload", "unknown". En su turno caliente
-- (Spec 013) la primera entrada es "wait" o "reload", las dos con hot = true.
-- Si ese lado está enlazado (Lazo), su primera entrada "fire" lleva lassoed = true: será un clic.
function M:visible(side)
    local list = self:_visible(side)
    if self:fighter(side).lassoed then
        for _, v in ipairs(list) do
            if v.intent == "fire" then v.lassoed = true break end
        end
    end
    -- Respiro (Spec 015 R1.3): con el otro lado suelto, sus entradas de Lazo llevan lasso_resist = true
    -- (el Lazo solo hará su daño), salvo la que será un clic.
    if self:fighter(other(side)).lasso_free then
        for _, v in ipairs(list) do
            if v.intent == "fire" and v.bullet and not v.lassoed and Effects.find(v.bullet, "lasso") then
                v.lasso_resist = true
            end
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
-- Por arma (Spec 013 R3.8): solo los combos que valen con el arma de ese lado. Mecha corta de la
-- Trilladora: si el blanco está quemado ahora con menos turnos que los del combo o si su Fuego
-- vecino dispara antes en la simulación (gone). Recortada: con volley, las recámaras que puede
-- descargar juntas. Cuenta atrás: si la mecha prendería ahora (por debajo del tope).
local function entry_combo(self, side, slot, bullet, gone, lassoed, volley)
    if not bullet or lassoed then return nil end
    local f = self:fighter(side)
    local id, j = Combos.find(f.cylinder, bullet, slot, gone, f.weapon_id, volley)
    if not id then return nil end
    local c = Combos.spec(id, f.weapon_id)
    -- Las mismas condiciones que en el disparo (Effects.combo_ready), más el Fuego vecino que
    -- dispara antes en la simulación para la Mecha corta de la Trilladora.
    local ready = Effects.combo_ready(c, { shooter = f, target = self:fighter(other(side)), bullet = bullet,
        burn_pending = (j and gone and gone[j]) or nil })
    if not ready then return nil end
    return id
end

function M:_visible(side)
    local cyl = self:fighter(side).cylinder
    local lasso = self:fighter(side).lassoed
    local list = {}
    -- La Recortada no sigue el puntero: sus caños son elecciones independientes. Mostrar solo
    -- los que siguen vivos evita que "Ahora" anuncie un caño ya gastado cuando el otro aún se puede usar.
    if side == "player" and self.player_weapon.independent_barrels then
        -- Los caños vivos se pueden descargar juntos si son 2 o más (Mecha corta, Spec 013 R3.4).
        local volley = cyl:live_count() >= 2 and {} or nil
        for slot = 1, cyl:size() do
            if volley and cyl:live(slot) then volley[slot] = true end
        end
        for slot = 1, cyl:size() do
            if cyl:live(slot) then
                local b = cyl:get(slot)
                list[#list + 1] = { slot = slot, bullet = b, intent = "fire",
                    combo = entry_combo(self, side, slot, b, nil, lasso and #list == 0, volley) }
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
        -- Corte del rival (Spec 015 R4.2): su disparo sale de la recámara a la que cortará.
        local cut_dir = action == "fire" and M.rival_cut(self) or nil
        if cut_dir then nxt = cut_to(self.rival, cut_dir) end
        local first_fire = true
        local volley_left, skip_pending = 0, false -- recámaras que quedan del disparo en curso
        -- Recortada del rival (D-215): descarga todos sus caños cargados juntos (Mecha corta de dos caños).
        local rper = M.rival_volley(self)
        local together
        if rw.independent_barrels and rper >= 2 then
            together = {}
            for s = 1, cyl:size() do if cyl:live(s) then together[s] = true end end
        end
        for n = 0, M.VISIBLE[side] - 1 do
            if reloaded then
                list[#list + 1] = { intent = "unknown" }
            elseif n == 0 and action == "spin" then
                list[#list + 1] = { intent = "spin" }
            elseif action == "spin" then
                list[#list + 1] = { intent = "unknown" }
            elseif n == 0 and action == "wait" then
                -- Turno caliente (Spec 013 R1.11): espera; luego dispara desde la misma recámara.
                list[#list + 1] = { intent = "wait", hot = true }
            elseif (n == 0 and action == "reload") or (live == 0 and loaded) then
                list[#list + 1] = { intent = "reload", hot = (n == 0 and self.rival.hot) or nil }
                reloaded = true
            else
                local slot = nxt
                if slot then -- sin tambor circular no hay recámara más allá de la última
                    local b = not fired[slot] and cyl:live(slot) or nil
                    local combo = entry_combo(self, side, slot, b, fired, lasso and first_fire, together)
                    first_fire = false
                    list[#list + 1] = { slot = slot, bullet = b, intent = "fire", combo = combo }
                    fired[slot] = true
                    if b then live = live - 1 end
                    if volley_left == 0 then -- empieza un disparo: tantas recámaras como volley_count
                        local most = cyl.circular and cyl:size() or math.max(cyl:size() - slot + 1, 1)
                        volley_left = math.max(1, math.min(rper, most))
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

-- Primer turno (Spec 015 R2.3). first_turn_cap(side): recámaras que puede resolver como mucho un
-- disparo de `side` (por defecto el jugador) ahora, en el primer turno de quien empieza; nil si no
-- hay límite. Duel.first_turn_applies(weapon): el arma dispara más de esas recámaras de una vez
-- (can_fire_all o shots_per_fire), leído de sus campos; sirve para la carga, antes de crear el duelo.
-- first_turn_limited(side): las dos cosas, para el botón de disparo y la ayuda.
function M:first_turn_cap(side)
    side = side or "player"
    local limit = RunData.first_turn_limit
    if not limit or weapon_for(self, side).first_turn_free or side ~= self.first or self.turn ~= 1 or self.phase == other(side) or self:is_over() then
        return nil
    end
    return limit
end

function M.first_turn_applies(weapon)
    local limit = RunData.first_turn_limit
    return limit ~= nil and not weapon.first_turn_free and (weapon.can_fire_all == true or (weapon.shots_per_fire or 1) > limit)
end

function M:first_turn_limited(side)
    side = side or "player"
    return self:first_turn_cap(side) ~= nil and M.first_turn_applies(weapon_for(self, side))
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
        slots = barrel_order(self.player, slots) -- Corte de El Tahúr (Spec 015 R4.2)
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
    slots = barrel_order(self.player, logged) -- Corte de El Tahúr (Spec 015 R4.2); el registro guarda la petición
    if not fire(self, events, "player", nil, slots, true) then self.phase = "rival" end
    return events
end

-- Recarga del rival (R4.1): vuelve a cargar su última carga (sus mismas balas en el mismo orden),
-- emite { type = "reload", who = "rival", bullets, forced = true } y, si el arma gira tras
-- recargar, { type = "spin", who = "rival", slot, reload = true }. No dispara.
-- Con una recarga gratis del Cierre pendiente (Spec 012 R5), el "reload" lleva free = true, no pierde
-- turnos y devuelve true: rival_turn dispara a continuación en el mismo turno.
-- En turno caliente (Spec 013 R1.3, R1.5) usa ese turno, no pierde el siguiente, el Cierre pendiente
-- se gasta, el "reload" lleva hot = true y devuelve false: no dispara.
local function rival_reload(self, events)
    local r = self.rival
    local copy = {}
    for i = 1, r.cylinder:size() do copy[i] = r.last_load[i] or false end
    r.cylinder:reload(copy)
    local reload_shield = Effects.take_reload_shield(r)
    r.last_fired = nil
    r.lasso_free = false -- la recarga acaba el respiro del Lazo (Spec 015 R1.3)
    r.spun = false
    r.cuts_left = r.cut_per_reload or 0 -- Corte (Spec 015 R4.2)
    r.barrels_swapped = false
    local hot = r.hot
    r.hot = false
    local free = r.free_reload and not hot
    local kept_shots -- Spec 016 R5.4 y R6.2: como el jugador
    if free and r.free_keeps_shots then
        kept_shots = r.shots_since_reload > 0 and r.shots_since_reload or nil
    else
        r.shots_since_reload = 0
    end
    r.free_reload = false
    r.free_keeps_shots = nil
    r.reload_wait = (free or hot) and 0 or math.max((self.rival_weapon.reload_turns or 1) - 1, 0)
    local ev_bullets = {}
    for i, id in ipairs(copy) do ev_bullets[i] = id end
    push(self, events, { type = "reload", who = "rival", bullets = ev_bullets, forced = true, free = free or nil,
        hot = hot or nil, kept_shots = kept_shots })
    if reload_shield then push(self, events, reload_shield) end -- Dos tiempos (Spec 018 R2)
    if r.barrel > 0 then -- Barril (Spec 016 R7.2)
        push(self, events, { type = "barrel_lost", target = "rival", amount = r.barrel })
        r.barrel = 0
    end
    if self.rival_weapon.spin_on_reload then
        push(self, events, { type = "spin", who = "rival", slot = r.cylinder:spin(self.rng), reload = true })
    end
    return free
end

-- Turno completo del rival y comienzo del turno del jugador. El rival dispara, salvo que al
-- empezar su turno (tras quemaduras, mechas y escudo) no le quede ninguna bala sin gastar:
-- entonces recarga y no dispara (R4.1).
-- Recámaras que dispara el rival de una vez (Spec 018, D-215): las del arma (shots_per_fire) y, con un arma
-- que deja elegir (can_fire_all) y caños independientes, todos los caños cargados si quedan dos o más,
-- como el jugador con "ambos".
local function rival_volley(self)
    local w, cyl = self.rival_weapon, self.rival.cylinder
    if w.can_fire_all and w.independent_barrels and cyl:live_count() >= 2 then return cyl:live_count() end
    return w.shots_per_fire or 1
end
M.rival_volley = rival_volley

function rival_play(self)
    local events = {}
    -- Con reload_turns > 1 quien recargó pierde los turnos siguientes (evento "reload_wait"): el otro
    -- lado actúa sin que él lo haga ni se le apliquen quemaduras, mechas o pérdida de escudo.
    repeat
        local again = false
        -- Con apertura rival, el segundo turno termina justo antes de volver
        -- aquí. La primera llamada desde Duel.new aún no completa una ronda.
        if self.first == "rival" and self.turn > 0 and end_round(self, events) then return events end
        if self.rival.reload_wait > 0 then
            self.rival.reload_wait = self.rival.reload_wait - 1
            push(self, events, { type = "reload_wait", who = "rival", turns_left = self.rival.reload_wait })
        else
            if start_turn(self, events, "rival") then return events end
            -- rival_decider (opcional, directo de la Spec 011): lo decide una persona en vez de la IA.
            local action = self.rival_decider and self.rival_decider(self) or M.rival_action(self)
            -- Turno caliente (Spec 013 R1.3): solo recargar o esperar, decida quien decida.
            if self.rival.hot and action ~= "reload" then action = "wait" end
            if action == "wait" and self.rival.hot then
                self.rival.hot = false
                push(self, events, { type = "wait", who = "rival" })
            elseif action == "reload" then
                if countdown_burst(self, events, "rival") then return events end -- Cuenta atrás (R3.5)
                if rival_reload(self, events) and fire(self, events, "rival", rival_volley(self)) then
                    return events
                end
            else
                if action == "spin" then
                    self.rival.spins_left = self.rival.spins_left - 1
                    self.rival.spun = true -- Trébol (Spec 012 R5)
                    local slot = self.rival.cylinder:spin(self.rng)
                    push(self, events, { type = "spin", who = "rival", slot = slot,
                        spins_left = self.rival.spins_left, voluntary = true })
                else
                    -- Corte de El Tahúr rival (Spec 015 R4.2): antes de disparar, como en su intención.
                    local dir = M.rival_cut(self)
                    if dir then apply_cut(self, events, self.rival, dir) end
                end
                if fire(self, events, "rival", rival_volley(self)) then
                return events
                end
            end
        end
        if self.first == "player" and end_round(self, events) then return events end
        if self.player.reload_wait > 0 then
            self.player.reload_wait = self.player.reload_wait - 1
            push(self, events, { type = "reload_wait", who = "player", turns_left = self.player.reload_wait })
            again = true
        end
    until not again
    start_turn(self, events, "player")
    return events
end

function M:rival_turn()
    if self.phase ~= "rival" then error("no es el turno del rival (fase " .. self.phase .. ")", 2) end
    record(self, { t = "rival" })
    return rival_play(self)
end

return M
