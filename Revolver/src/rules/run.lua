-- Partida: una racha de duelos hasta la primera derrota (Spec 004 R1). Reglas puras.
--
--   local run = Run.new("chico", id_arma, semilla)  -- fase "load" del duelo 1 (arma opcional)
--   run:loadout():place(6, "plomo")            -- edita la carga (src/rules/loadout.lua)
--   local ev = run:close_and_spin()            -- valida, guarda la carga y empieza run.duel
--   ... se juega run.duel con sus acciones ...
--   run:finish_duel()                          -- cuando run.duel:is_over(); derrota = "over"
--   run:reward_options()                       -- 3 ids de bala distintos (fase "reward")
--   run:choose_reward(bala, descarte)          -- añade a la cartuchera; pasa a "load"
--   run:skip_reward()                          -- pasa a "load" sin cambiar la cartuchera
--   run:event_info()                           -- { id, offer } del evento (fase "event")
--   run:choose_event(elección)                 -- true, o nil y motivo sin cambiar nada; pasa a "reward"
--   run:skip_event()                           -- no hace nada en el evento; pasa a "reward"
--
-- Fases: "load", "duel", "event", "reward", "challenge" (solo en la racha de retos PvP), "over". No hay número fijo de duelos: cada victoria
-- suma 1 a run.streak (duelos ganados) y sigue; la primera derrota pasa a "over" con
-- run.result = "lost". run:duel_number() = run.streak + 1 es el duelo que se carga, se juega o
-- se acaba de perder.
-- Tras cada victoria: curación (Balance.heal_between_duels sin pasar del máximo, run.healed guarda
-- cuánto; D-014), rival del duelo siguiente (run.next_rival_id), evento del camino si sale (fase
-- "event", R4; src/rules/events.lua) y recompensa (fase "reward"). Sin evento, tras finish_duel
-- la fase ya es "reward". run.last_event es el último evento salido (no se repite seguido).
-- El Armero deja run.upgrades (bala -> suma) toda la partida (Duel.new la pasa al combatiente y la foto
-- la guarda) y, si se paga con salud, run.max_hp_lost (lo resta Health.max).
-- El Saloon deja run.bonus_next_duel = { bullet_id, amount, copy } y la marca de la copia en
-- run.bandolier.mark: entra en el duelo siguiente (Duel.new) y se borra al cerrar su carga.
-- Rival de cada duelo: src/rules/opponents.lua (tramos, jefe cada 5 y salud escalada; R2).
-- run.opponent = { id, hp, boss, condition } del duelo que se carga o se juega (run.rival_id = su
-- id); run.next_opponent / run.next_rival_id, el del siguiente mientras dura la recompensa. Tras
-- ganar a un jefe la recompensa ofrece Balance.boss_reward_count balas (R2.2).
--
-- Condición de cada duelo (R3): run.opponent.condition ("emboscada", "mediodia", "tormenta" o nil),
-- ya decidida en la carga para poder cargar distinto; se pasa a Duel.new.
--
-- Orden fijo del azar de la partida (todo sale de run.rng, en este orden; R1.4):
--   Run.new:
--     1. rival del duelo 1                        (Opponents.pick: 1 tirada; 0 si es jefe)
--     2. condición del duelo 1                    (Conditions.roll: 0 tiradas, el duelo 1 no trae)
--   close_and_spin (al cerrar la carga de cada duelo):
--     3. semilla del duelo                        (rng:random(1000000000))
--   finish_duel con victoria:
--     4. rival del duelo siguiente                (Opponents.pick: 1 tirada; 0 si es jefe)
--     5. condición del duelo siguiente            (Conditions.roll: 0 si es jefe; si no, 1 tirada
--                                                  de probabilidad y otra si sale condición)
--     6. evento del camino                        (Events.roll: 0 tras jefe; 1 si es seguro, con
--                                                  run.normal_wins múltiplo de events.every; si no,
--                                                  1 tirada de probabilidad y otra si sale evento)
--        y su oferta                              (Events.open: vendedor 4 tiradas, diligencia 3,
--                                                  saloon, enterrador y armero 0)
--     7. ofertas de la recompensa                 (Events.draw con pesos de rareza: 3 tiradas, 4 tras jefe;
--                                                  jefe y Most Wanted con Rarities.boss_weights)
--        sobre reward_pool y, al final, weapon_pool[arma de la partida] (Spec 012 R5.1). La bala
--        de arma no añade tiradas: sin ella (revólver sin Trébol) el generador saca los mismos
--        números en el mismo orden y solo cambian las balas ofrecidas.
--   Las elecciones del evento no sacan números: las ofertas de la recompensa ya están sacadas.
--   La recarga dentro del duelo usa el generador del duelo, no run.rng. El suceso (Spec 012 R2)
--   también: la partida solo decide si se permite (incident_allowed) y lo pasa a Duel.new.
--
-- run.bandolier es la cartuchera; run.bullets, la última carga cerrada (o la inicial antes
-- del primer duelo), también las de recarga dentro del duelo (Spec 003 R2.5). La carga de cada
-- duelo empieza con la anterior (R2.3).
-- run.damage_by_bullet: daño hecho por cada bala del jugador en toda la partida (src/rules/stats.lua),
-- sumado en finish_duel con el historial del duelo; la pantalla final saca de ahí la mejor bala (R8.1).
local Rng = require("src.rules.rng")
local Stats = require("src.rules.stats")
local Duel = require("src.rules.duel")
local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Characters = require("src.data.characters")
local Opponents = require("src.rules.opponents")
local Conditions = require("src.rules.conditions")
local Events = require("src.rules.events")
local Rarities = require("src.data.rarities")
local Balance = require("src.data.run")
local Weapons = require("src.data.weapons")
local AzarData = require("src.data.azar")
local Health = require("src.rules.health")
local Daily = require("src.rules.daily")
local Versions = require("src.data.versions")
local Incidents = require("src.data.incidents")
local Armeria = require("src.rules.armeria")
local BulletData = require("src.data.bullets")

local M = {}
M.__index = M

local MODES = { pve = true, pvp = true, practice = true, daily = true, camino = true, azar = true }

-- Registro de acciones (Spec 011 R1.1). run.start = { character, weapon, seed, mode, extra } son los
-- argumentos de Run.new (copiados) y run.actions la lista de acciones válidas aplicadas, en orden:
--   { t = "load", bullets, mark }         close_and_spin con esa carga; mark = recámara de la copia marcada
--                                         por el Saloon (false = fuera del tambor; sin campo = la primera)
--   acciones del duelo                    las de src/rules/duel.lua (d.actions es este registro)
--   { t = "finish" }                      finish_duel
--   { t = "event", choice } / { t = "skip_event" }
--   { t = "reward", id, discard } / { t = "skip_reward" }
--   { t = "challenge", photo, most_wanted }
-- Con run.start y run.actions, src/rules/replay.lua repite la partida. Las acciones no válidas
-- (error o nil y motivo) no se apuntan. set_profile no es una acción: no cambia ninguna regla.
local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end

local function record(self, entry)
    local a = self.actions
    a[#a + 1] = entry
end

local function check_phase(self, phase, what)
    if self.phase ~= phase then
        error(what .. " (fase " .. self.phase .. ")", 3)
    end
end

-- Pasos 1-2 y 4-5 del orden del azar: rival y condición del duelo n, sin repetir el rival del
-- duelo anterior. La condición queda en next_opponent.condition (la de un jefe es la suya).
local function roll_duel(self, n)
    self.seen_rivals = self.seen_rivals or {}
    local tier = Opponents.tier(n)
    local seen = self.seen_rivals and self.seen_rivals[tier.from]
    if not seen and self.mode ~= "pvp" then seen = {}; self.seen_rivals[tier.from] = seen end
    local o = Opponents.pick(n, self.rival_id, self.rng, self.mode == "pvp", seen)
    if not o.boss and seen then seen[o.id] = true end
    -- R4.2 (Spec 009): la condición no repite la del duelo anterior (si no hubo, cualquiera vale)
    -- ni la fija del jefe que venga justo después.
    o.condition = Conditions.roll(n, o.boss, o, self.rng, self.last_condition,
        Opponents.boss_condition(n + 1, self.mode == "pvp"), self.condition_state)
    self.last_condition = o.condition
    self.next_opponent = o
    self.next_rival_id = o.id
end

-- Abre la fase de carga partiendo de la última carga (las balas que falten quedan vacías).
local function open_load(self)
    self.duel = nil
    self.reward = nil
    self.load = Loadout.new(self.bandolier, self.bullets, self.weapon.capacity)
    self.phase = "load"
    self.opponent, self.rival_id = self.next_opponent, self.next_rival_id -- rival del duelo que se carga
    self.next_opponent, self.next_rival_id = nil, nil
end

-- Pasos 6 y 7: evento (si sale) y ofertas de la recompensa, las dos cosas al ganar, para que las
-- ofertas no dependan de lo que se elija en el evento. Con evento la fase es "event"; si no, "reward".
local function open_event_and_reward(self, count)
    -- PvP (R4.7): sin eventos, y sin tirar el generador para decidirlo.
    local id = self.mode ~= "pvp"
        and Events.roll(self.normal_wins, self.opponent.boss, self.last_event, self.rng) or nil
    self.event = id and Events.open(id, self.rng) or nil
    if id then self.last_event = id end
    -- Recompensa de jefe y botín de Most Wanted con sus pesos de rareza (Spec 014 R4.6).
    local weights = (self.opponent.boss or self.opponent.most_wanted) and Rarities.boss_weights or nil
    self.reward = Events.draw(count, self.rng, Balance.weapon_pool[self.weapon_id], weights,
        weights and "rara" or nil) -- jefe y Most Wanted: al menos una Rara o mejor (R14, D-172)
    Armeria.note_bullets(self.seen, self.reward) -- ofrecidas = vistas (Spec 017 R2.2)
    if self.event then Armeria.note_bullets(self.seen, self.event.offer) end
    self.phase = self.event and "event" or "reward"
end

-- Run.new(personaje, arma, semilla, modo, extra). Compatibilidad: Run.new(personaje, semilla) usa el
-- arma por defecto (si el segundo argumento no es un texto y no hay tercero, es la semilla).
-- Modos (Spec 007; D-079, D-082), por defecto "pve", que no cambia nada:
--   "pve"      racha normal.
--   "pvp"      racha PvP (R4.7): cartuchera inicial del personaje, sin eventos ni jefes, recompensa
--              tras cada victoria; la derrota termina la partida (la siguiente empieza de cero).
--   "practice" un solo duelo contra extra.rival (id de src/data/rivals.lua), con extra.condition
--              opcional (R3.4). Al terminarlo, fase "over" con run.result "won" o "lost"; no hay
--              racha (run.streak queda en 0).
--              Con extra.photo (una foto de src/photos.lua; extra.most_wanted si está en el muro)
--              es una racha de retos (run.challenges): el rival del duelo 1 es esa foto
--              (Opponents.from_photo) y, tras cada recompensa, la fase es "challenge" hasta que
--              run:challenge(foto, most_wanted) fija el rival siguiente. Ganar a un Most Wanted
--              ofrece Balance.most_wanted_reward_count balas en vez de Balance.reward_count (R4.8).
--   "daily"    desafío del día (R3.3): racha PvE cuyo duelo 1 trae la condición que sale de la
--              semilla (Daily.from_seed). Personaje y arma los pasa quien llama (Daily.from_date).
--   "azar"     un duelo del modo Al azar de La Horca (Spec 017, src/rules/azar.lua): extra = { bandolier, rival =
--              { name, character, weapon, load }, streak }. Como la práctica (un solo duelo, run.records false), con
--              la cartuchera de extra.bandolier y el rival armado como una foto. Sin condición, suceso ni recompensa.
--   "camino"   partida con final (D-122): como "pve", pero al ganar el duelo Balance.camino.duels
--              (el del jefe final) termina con run.result = "won". Mismo azar que "pve".
-- run.mode es el modo; run.records es false en la práctica (sin estadísticas ni desbloqueos).
function M.new(character_id, weapon_id, seed, mode, extra)
    if seed == nil and type(weapon_id) ~= "string" then weapon_id, seed = nil, weapon_id end
    mode = mode or "pve"
    if not MODES[mode] then error("modo desconocido: " .. tostring(mode), 2) end
    extra = extra or {}
    weapon_id = weapon_id or Weapons.default
    local w = Weapons[weapon_id]
    if type(w) ~= "table" or not w.capacity then error("arma desconocida: " .. tostring(weapon_id), 2) end
    local c = Characters[character_id]
    if not c or type(c) ~= "table" or not c.bullets or not c.bandolier then
        error("personaje desconocido: " .. tostring(character_id), 2)
    end
    local self = setmetatable({}, M)
    self.start = { character = character_id, weapon = weapon_id, seed = seed, mode = mode, extra = copy(extra) }
    self.actions = {}
    self.rng = Rng.new(seed)
    self.character = c
    self.weapon_id = weapon_id
    self.weapon = w
    self.hp = Health.max(self) -- salud máxima: la del personaje más el modificador del arma (D-067)
    -- Spec 016 R8.2: las balas extra del arma (start_extra) van a la cartuchera y a las primeras recámaras
    -- vacías de la carga; bandolier_max_mod sube el tope para que no falten huecos.
    local belt = copy(c.bandolier)
    for _, id in ipairs(w.start_extra or {}) do belt[#belt + 1] = id end
    if mode == "azar" then
        -- Modo Al azar (Spec 017 R6): la cartuchera es la base y las balas elegidas, sin start_extra del arma.
        local list = extra.bandolier
        if type(list) ~= "table" or #list == 0 then error("modo azar: falta extra.bandolier", 2) end
        for _, id in ipairs(list) do
            if type(id) ~= "string" or not BulletData[id] then error("modo azar: bala desconocida " .. tostring(id), 2) end
        end
        belt = copy(list)
    end
    self.bandolier = Bandolier.new(belt, Balance.bandolier_max + (w.bandolier_max_mod or 0))
    -- Lo visto para la Armería (Spec 017 R2): no va en to_data, ni en la foto ni en el registro.
    self.seen = Armeria.start(Armeria.empty())
    Armeria.note_bullets(self.seen, self.bandolier:list())
    self.bullets = {}
    for i = 1, self.weapon.capacity do self.bullets[i] = c.bullets[i] or false end
    for _, id in ipairs(w.start_extra or {}) do
        for i = 1, self.weapon.capacity do
            if not self.bullets[i] then self.bullets[i] = id break end
        end
    end
    if mode == "azar" then -- carga propuesta: la cartuchera en orden, en las primeras recámaras
        for i = 1, self.weapon.capacity do self.bullets[i] = belt[i] or false end
    end
    self.streak = 0
    self.normal_wins = 0 -- victorias contra rivales que no son jefe (evento seguro, Spec 009 R4.1)
    self.seed = seed -- el desafío del día la usa como clave de la fecha (Spec 007 R3.3)
    self.player_name = nil -- nombre y aspectos para la foto (set_profile)
    self.look = {}
    self.bosses_beaten = {} -- ids de los jefes vencidos en esta partida, en orden (R3.2, R3.5)
    self.seen_rivals = {}
    self.damage_by_bullet = Stats.new()
    self.result = nil
    self.reward = nil
    self.event = nil
    self.last_event = nil
    self.last_condition = nil
    self.condition_state = { gap = 0, seen = {} } -- variedad de condiciones (D-154)
    self.bonus_next_duel = nil
    self.bandolier:set_mark(nil)
    self.upgrades = {} -- mejoras del Armero (Spec 015 R13): bala -> suma a su daño o escudo, toda la partida
    self.max_hp_lost = 0 -- salud máxima pagada al Armero (Health.max la resta)
    self.mode = mode
    self.records = mode ~= "practice" and mode ~= "azar"
    self.azar_streak = mode == "azar" and (extra.streak or 0) or nil -- racha al azar que se muestra (Spec 017)
    if mode == "practice" then
        local cond = extra.condition
        if cond ~= nil and not Daily.is_condition(cond) then error("condición desconocida: " .. tostring(cond), 2) end
        self.next_opponent = Opponents.fixed(extra.rival, cond)
        self.next_rival_id = self.next_opponent.id
    elseif mode == "azar" then
        -- Modo Al azar (Spec 017 R6): un solo duelo contra el pistolero sorteado, armado como una foto en
        -- memoria (extra.rival = { name, character, weapon, load }). Sin condición, suceso, evento ni recompensa,
        -- y sin tirar el generador para decidirlos.
        self.next_opponent = Opponents.from_photo(extra.rival)
        self.next_rival_id = self.next_opponent.id
    elseif extra.photo ~= nil then
        -- Reto de La Horca (R4.6): el rival del duelo 1 es la foto elegida; sin tiradas del generador.
        -- Tras cada victoria la racha espera el reto siguiente (fase "challenge", run:challenge).
        if mode ~= "pvp" then error("extra.photo solo vale en el modo pvp", 2) end
        self.challenges = true
        self.next_opponent = Opponents.from_photo(extra.photo, extra.most_wanted)
        self.next_rival_id = self.next_opponent.id
    else
        roll_duel(self, 1)
        if mode == "daily" then
            self.next_opponent.condition = Daily.from_seed(seed).condition
            self.last_condition = self.next_opponent.condition
        end
    end
    open_load(self)
    return self
end

-- Número del duelo que se carga, se juega o se acaba de perder (1, 2, 3...).
function M:duel_number()
    return self.streak + 1
end

-- Carga editable del duelo siguiente (solo en fase "load").
function M:loadout()
    check_phase(self, "load", "no se está cargando el tambor")
    return self.load
end

-- ¿El duelo que se carga permite suceso? (Spec 012 R2.1): desde el duelo Incidents.from_duel, sin
-- jefe, sin condición y fuera de práctica. No saca números de run.rng: el sorteo es del duelo.
function M:incident_allowed()
    return self.mode ~= "practice" and self.mode ~= "azar" and self:duel_number() >= Incidents.from_duel
        and not self.opponent.boss and not self.opponent.condition
end

-- Saloon (Spec 016 R3.2, tarea 11): el bonus va a una sola recámara, la de la copia marcada en la
-- cartuchera. mark_slot (de Loadout:marked_slot) = esa recámara, false si la copia queda fuera del
-- tambor; slot = false, y el bonus no hace nada. Sin mark_slot: si el bonus es de una copia
-- (b.copy) y ya no está, false; si no (datos viejos y pruebas), la primera recámara de `bullets`
-- con esa bala. nil si no hay bonus.
function M:bonus_for(bullets, mark_slot)
    local b = self.bonus_next_duel
    if not b then return nil end
    local slot = false
    if mark_slot ~= nil then
        slot = mark_slot
    elseif not b.copy then
        for i = 1, self.weapon.capacity do
            if bullets[i] == b.bullet_id then slot = i; break end
        end
    end
    return { pos = self.bandolier.mark, bullet_id = b.bullet_id, amount = b.amount, slot = slot }
end

-- Cierra la carga y empieza el duelo (Duel.new hace el giro inicial). Devuelve sus eventos.
-- Si la carga no es válida devuelve nil y el motivo, sin cambiar nada (R2.4).
function M:close_and_spin()
    check_phase(self, "load", "no se está cargando el tambor")
    if not self.load:is_valid() then
        return nil, "carga no válida"
    end
    self.bullets = self.load:bullets()
    local mark_slot = self.load:marked_slot()
    self.load = nil
    -- mark: recámara de la copia marcada del Saloon (solo con marca; sin el campo, la primera)
    record(self, { t = "load", bullets = copy(self.bullets), mark = mark_slot })
    local c = self.character
    local def = {
        name = c.name,
        hp = self.hp,
        max_hp = Health.max(self),
        bullets = self.bullets,
        bandolier = self.bandolier:list(),
        trait = c.trait, -- con sus números (src/rules/traits.lua)
        bonus = self:bonus_for(self.bullets, mark_slot), -- Saloon: { bullet_id, amount, slot } solo en este duelo
        upgrades = copy(self.upgrades), -- Armero: toda la partida
    }
    self.bonus_next_duel = nil
    self.bandolier:set_mark(nil)
    -- Paso 3 del orden del azar.
    local rival_weapon = Weapons[self.opponent.weapon or Weapons.default]
    -- Spec 018 R4 (D-212): en el modo "Al azar", quién dispara primero lo dice el arma (src/data/azar.lua).
    local first = self.mode == "azar" and AzarData.first_shooter and AzarData.first_shooter[self.weapon_id] or nil
    local d, events = Duel.new(def, Opponents.definition(self.opponent), self.rng:random(1000000000),
        self.weapon, self.opponent.condition, rival_weapon, self:incident_allowed(), first)
    d.actions = self.actions -- las acciones del duelo van al registro de la partida
    -- Spec 017 R2.3, R2.4: las armas de los dos lados y los combos de la carga cerrada quedan vistos.
    Armeria.note_weapon(self.seen, self.weapon_id)
    Armeria.note_weapon(self.seen, self.opponent.weapon or Weapons.default)
    Armeria.note_loadout(self.seen, self.bullets, self.weapon)
    self.duel = d
    self.phase = "duel"
    return events
end

-- Cierra el duelo terminado: derrota = final; victoria = racha + 1, curación, rival siguiente,
-- evento (si sale) y recompensa.
function M:finish_duel()
    if self.phase ~= "duel" or not self.duel:is_over() then
        error("el duelo no ha terminado (fase " .. self.phase .. ")", 2)
    end
    record(self, { t = "finish" })
    Armeria.note_events(self.seen, self.duel.history) -- Spec 017 R2.2: balas y combos de los dos lados
    self.hp = math.max(self.duel.player.hp, 0)
    Stats.add_damage(self.damage_by_bullet, self.duel.history, "player")
    -- La última carga cerrada del duelo (inicial o de recarga) es la propuesta del siguiente (R2.5).
    local last = {}
    for i = 1, self.weapon.capacity do last[i] = self.duel.player.last_load[i] or false end
    self.bullets = last
    if self.duel.winner ~= "player" then
        self.phase = "over"
        self.result = "lost"
        return
    end
    if self.mode == "practice" or self.mode == "azar" then -- un solo duelo: sin racha, curación, evento ni recompensa
        self.phase = "over"
        self.result = "won"
        return
    end
    if self.opponent.boss then
        self.bosses_beaten[#self.bosses_beaten + 1] = self.opponent.id
    else
        self.normal_wins = self.normal_wins + 1 -- cuenta para el evento seguro (R4.1)
    end
    self.streak = self.streak + 1
    if self.mode == "camino" and self.streak >= Balance.camino.duels then
        -- El Camino completado (D-122): sin curación, rival siguiente, evento ni recompensa.
        self.phase = "over"
        self.result = "won"
        return
    end
    local heal = Balance.heal_between_duels
    if self.opponent.boss and Balance.heal_after_boss_full then heal = Health.max(self) end -- D-153
    self.healed = math.min(Health.max(self), self.hp + heal) - self.hp
    self.hp = self.hp + self.healed
    if self.challenges then
        -- Racha de retos (R4.7, R4.8): el rival siguiente lo elige el jugador (run:challenge); ganar a
        -- un Most Wanted ofrece Balance.most_wanted_reward_count balas. Sin tirada de rival.
        open_event_and_reward(self, self.opponent.most_wanted and Balance.most_wanted_reward_count
            or Balance.reward_count)
        return
    end
    roll_duel(self, self.streak + 1)
    open_event_and_reward(self, self.opponent.boss and Balance.boss_reward_count or Balance.reward_count)
end

-- Tras la recompensa: carga del duelo siguiente o, en la racha de retos, espera del reto siguiente.
local function after_reward(self)
    if self.challenges then
        self.duel, self.reward, self.load = nil, nil, nil
        self.phase = "challenge"
        return
    end
    open_load(self)
end

-- Reto siguiente de la racha PvP (fase "challenge", R4.6): la foto que elige el jugador en La Horca,
-- Most Wanted o no (R4.8). Pasa a la carga. Sin azar.
function M:challenge(photo, most_wanted)
    check_phase(self, "challenge", "no se espera ningún reto")
    local logged = { t = "challenge", photo = copy(photo), most_wanted = most_wanted }
    self.next_opponent = Opponents.from_photo(photo, most_wanted)
    record(self, logged)
    self.next_rival_id = self.next_opponent.id
    open_load(self)
end

-- Evento del camino en curso (fase "event"): { id, offer }. Copia.
function M:event_info()
    check_phase(self, "event", "no hay evento ahora")
    local offer = self.event.offer and { unpack(self.event.offer) } or nil
    return { id = self.event.id, offer = offer }
end

-- Aplica una opción del evento (src/rules/events.lua) y pasa a la recompensa. Si no es válida
-- devuelve nil y el motivo sin cambiar nada y la partida sigue en el evento (R4).
function M:choose_event(choice)
    check_phase(self, "event", "no hay evento ahora")
    local logged = { t = "event", choice = copy(choice) }
    local ok, why = Events.apply(self, self.event, choice)
    if not ok then return nil, why end
    record(self, logged)
    Armeria.note_bullets(self.seen, self.bandolier:list()) -- la cartuchera pudo cambiar (Spec 017 R2.2)
    self.event = nil
    self.phase = "reward"
    return true
end

-- No hace nada en el evento y pasa a la recompensa.
function M:skip_event()
    check_phase(self, "event", "no hay evento ahora")
    record(self, { t = "skip_event" })
    self.event = nil
    self.phase = "reward"
end

function M:reward_options()
    check_phase(self, "reward", "no hay recompensa ahora")
    return { unpack(self.reward) }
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
        if b:locked(discard) then error("esa bala es fija: solo la quita el Enterrador", 2) end
        b:remove(discard)
    elseif discard ~= nil then
        error("la cartuchera no está llena: no hace falta descartar", 2)
    end
    b:add(bullet_id)
    Armeria.note_bullets(self.seen, { bullet_id })
    record(self, { t = "reward", id = bullet_id, discard = discard })
    after_reward(self)
end

function M:skip_reward()
    check_phase(self, "reward", "no hay recompensa ahora")
    record(self, { t = "skip_reward" })
    after_reward(self)
end

-- Datos simples (R1.4): personaje, arma, cartuchera, carga (la que se edita en fase "load"; si no,
-- la última cerrada), nombre y aspectos (set_profile) y racha (duelos ganados). Es la foto de R4.1.
-- Lleva la versión de formato de la foto y la de las reglas (Spec 011 R1.3, src/data/versions.lua).
function M:to_data()
    local load = self.load and self.load:to_data() or {}
    if not self.load then
        for i = 1, self.weapon.capacity do load[i] = self.bullets[i] end
    end
    local look = {}
    for layer, id in pairs(self.look) do look[layer] = id end
    return {
        version = Versions.photo,
        rules_version = Versions.rules,
        character = self.character.id,
        weapon = self.weapon_id,
        bandolier = self.bandolier:to_data(),
        load = load,
        name = self.player_name,
        look = look,
        streak = self.streak,
        upgrades = copy(self.upgrades), -- Armero (Spec 015 R13); las fotos sin el campo no tienen mejora
    }
end

-- Nombre del jugador y aspectos equipados por capa (Spec 007 R4.1), para la foto de to_data().
-- La partida no los usa en ninguna regla; los pone quien la crea (la pantalla, con el guardado).
function M:set_profile(name, look)
    self.player_name = name
    self.look = {}
    for layer, id in pairs(look or {}) do self.look[layer] = id end
end

return M
