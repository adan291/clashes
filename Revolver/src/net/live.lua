-- Duelo en directo entre dos jugadores (Spec 011 R5.2 a R5.4). Lo ejecuta el servidor con las reglas
-- de siempre (src/rules/duel.lua); los clientes solo envían decisiones y reciben eventos.
-- Puro: sin red ni reloj propio (el tiempo llega en `now`) y sin love.graphics/audio/window.
--
-- Fases: "build" (cada jugador envía su construcción), "load" (carga simultánea, live_load_secs),
-- "turn" (reloj por turno, live_turn_secs) y "over". Al agotarse el reloj de quien debe actuar, el
-- servidor dispara su recámara actual (o recarga si no puede disparar), sin esperar más.
--
-- Una de las dos personas es "player" en las reglas y la otra "rival" (se sortea con la semilla).
-- Cada cliente recibe el duelo desde su lado: él es siempre "player" y el otro "rival". El que es
-- "rival" decide con las acciones que las reglas ya dan al rival (disparar, girar, recargar su última
-- carga) mediante Duel.rival_decider; el "player" tiene las suyas (varias balas, elegir giro...).
-- Lo que ve cada uno es lo que enseña hoy la pantalla (R5.4): su tambor, y del otro su salud y sus
-- próximas recámaras (Duel:visible), no su tambor entero; la recarga del otro no lleva sus balas.
--
-- Mensajes: Live.new no envía nada. Los mensajes salientes se recogen con drain(): { { conn, msg } }.
local Net = require("src.data.net")
local Rng = require("src.rules.rng")
local Duel = require("src.rules.duel")
local Run = require("src.rules.run")
local Photos = require("src.photos")
local Replay = require("src.rules.replay")
local Verify = require("src.net.verify")
local Codec = require("src.net.codec")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Health = require("src.rules.health")
local Conditions = require("src.rules.conditions")

local M = {}
M.__index = M

-- Construcción de un jugador (R5.2) -------------------------------------------------------------

-- Comprueba la construcción que envía un cliente: una foto con el registro de la partida que la
-- produjo (se repite, como en R4.1) o, con el registro vacío, la de la racha 0 (cartuchera inicial
-- del personaje; la carga sí puede ser otra). Devuelve la foto o nil, código y motivo.
function M.check_build(line, log_text, book)
    if log_text ~= "" then return Verify.photo(line, log_text, book) end
    local photo = Photos.decode(line)
    if not photo then return nil, "bad_photo", "no se lee" end
    local ok, why = Replay.check_versions(photo, "photo")
    if not ok then return nil, "bad_version", why end
    if photo.streak ~= 0 then return nil, "bad_photo", "sin registro solo vale la racha 0" end
    local base = Run.new(photo.character, photo.weapon, 1, "pvp"):to_data().bandolier
    local got = photo.bandolier
    local same = base.max == got.max and #base.bullets == #got.bullets
    for i = 1, same and #base.bullets or 0 do
        if base.bullets[i] ~= got.bullets[i] then same = false end
    end
    if not same then return nil, "mismatch", "la cartuchera no es la inicial del personaje" end
    return photo
end

local function copy_list(list)
    local out = {}
    for i, v in ipairs(list) do out[i] = v end
    return out
end

-- "plomo,-,fogueo" -> { "plomo", false, "fogueo" } (con tantas recámaras como `capacity`), o nil.
local function parse_load(text, capacity)
    local list, n = {}, 0
    for part in (text .. ","):gmatch("([^,]*),") do
        n = n + 1
        if n > capacity then return nil end
        list[n] = (part ~= "" and part ~= "-") and part or false
    end
    for i = n + 1, capacity do list[i] = false end
    return list
end

local function load_text(list)
    local parts = {}
    for i, id in ipairs(list) do parts[i] = id or "-" end
    return table.concat(parts, ",")
end
M.load_text = load_text

-- Una carga vale si lleva al menos una bala y ninguna más veces de las que hay en la cartuchera.
local function valid_load(list, bandolier)
    local have, used, n = {}, {}, 0
    for _, id in ipairs(bandolier) do have[id] = (have[id] or 0) + 1 end
    for _, id in ipairs(list) do
        if id then
            used[id] = (used[id] or 0) + 1
            if used[id] > (have[id] or 0) then return false end
            n = n + 1
        end
    end
    return n > 0
end

-- Carga de la foto si vale; si no, la primera bala de la cartuchera en la recámara 1.
local function default_load(photo, capacity)
    local list = {}
    for i = 1, capacity do list[i] = photo.load[i] or false end
    if valid_load(list, photo.bandolier.bullets) then return list end
    list = {}
    for i = 1, capacity do list[i] = false end
    list[1] = photo.bandolier.bullets[1]
    return list
end

local function fighter_def(side, load)
    local photo = side.photo
    local c, w = Characters[photo.character], Weapons[photo.weapon]
    local hp = Health.max({ character = c, weapon = w })
    return { name = side.name, hp = hp, max_hp = hp, bullets = load, bandolier = copy_list(photo.bandolier.bullets),
        trait = c.trait, -- con sus números (src/rules/traits.lua)
        upgrades = photo.upgrades } -- mejora del Armero de la foto (Spec 015 R13)
end

-- Creación ----------------------------------------------------------------------------------------

-- a y b: { conn, player, name, streak } (como las entradas de la cola). opts: seed, now, build_secs,
-- load_secs, turn_secs, check(linea, registro) -> foto o nil y código, on_over(resultado).
-- resultado: { winner = conn o nil, loser = conn o nil, void = true si no hubo duelo, reason,
-- players = { [conn] = id de jugador } }.
function M.new(a, b, opts)
    local rng = Rng.new(opts.seed)
    local swap = rng:random(2) == 2
    local self = setmetatable({}, M)
    self.opts = opts
    self.phase = "build"
    self.deadline = opts.now + opts.build_secs
    self.duel_seed = rng:random(1000000000)
    self.seq = 0
    self.reconnect_secs = opts.reconnect_secs or Net.config.live_reconnect_secs.default
    self.out = {}
    self.sides = {
        player = { conn = (swap and b or a).conn, player = (swap and b or a).player, name = (swap and b or a).name,
            streak = (swap and b or a).streak, role = "player" },
        rival = { conn = (swap and a or b).conn, player = (swap and a or b).player, name = (swap and a or b).name,
            streak = (swap and a or b).streak, role = "rival" },
    }
    self.by_conn = { [self.sides.player.conn] = self.sides.player, [self.sides.rival.conn] = self.sides.rival }
    return self
end

function M:conns()
    return { self.sides.player.conn, self.sides.rival.conn }
end

function M:drain()
    local out = self.out
    self.out = {}
    return out
end

-- Nada sale hacia una conexión caída: enet reutiliza los números de conexión.
local function say(self, side, msg)
    if side.gone then return end
    self.out[#self.out + 1] = { conn = side.conn, msg = msg }
end

local function foe_of(self, side)
    return side.role == "player" and self.sides.rival or self.sides.player
end

local function encode_data(value)
    return assert(Codec.encode(value))
end

-- Lee el campo `data` de un mensaje del servidor (live_start, live_update). nil y el motivo si falla.
function M.read(text)
    return Codec.decode(text, { depth = Net.max_log_depth, nodes = Net.max_log_nodes })
end

local function finish(self, result)
    if self.phase == "over" then return end
    self.phase = "over"
    result.players = { [self.sides.player.conn] = self.sides.player.player, [self.sides.rival.conn] = self.sides.rival.player }
    self.result = result
    if self.opts.on_over then self.opts.on_over(result) end
end

-- Construcción -------------------------------------------------------------------------------------

-- Anuncia a `side` la carga simultánea (con `secs` de reloj). Si ya envió su carga, es la suya.
local function announce_load(self, side, secs)
    local foe = foe_of(self, side)
    local w = Weapons[side.photo.weapon]
    local c = Characters[side.photo.character]
    say(self, side, { t = "live_start", secs = secs, data = encode_data({
        role = side.role, first = side.role == "player",
        load_secs = self.opts.load_secs, turn_secs = self.opts.turn_secs,
        you = { name = side.name, character = side.photo.character, weapon = side.photo.weapon,
            hp = Health.max({ character = c, weapon = w }), size = w.capacity,
            bandolier = copy_list(side.photo.bandolier.bullets),
            load = side.load or default_load(side.photo, w.capacity) },
        foe = { name = foe.name, character = foe.photo.character, weapon = foe.photo.weapon,
            hp = Health.max({ character = Characters[foe.photo.character], weapon = Weapons[foe.photo.weapon] }),
            size = Weapons[foe.photo.weapon].capacity, streak = foe.streak },
    }) })
end

-- Los dos tienen construcción: abre la carga simultánea y la anuncia a cada uno.
local function open_load(self, now)
    self.phase, self.deadline = "load", now + self.opts.load_secs
    for _, side in pairs(self.sides) do announce_load(self, side, self.opts.load_secs) end
end

-- Un cliente envía su construcción. Devuelve true o nil y el código del error.
function M:build(conn, line, log_text, now)
    local side = self.by_conn[conn]
    if not side then return nil, "no_duel" end
    if self.phase ~= "build" or side.photo then return nil, "bad_phase" end
    local photo, code = self.opts.check(line, log_text)
    if not photo then return nil, code end
    if #photo.bandolier.bullets == 0 then return nil, "bad_photo" end
    side.photo = photo
    if self.sides.player.photo and self.sides.rival.photo then open_load(self, now) end
    return true
end

-- Carga simultánea: cada uno envía su carga (puede cambiarla hasta que se cierre la fase).
-- Devuelve true o nil y el código del error.
function M:load(conn, text, now)
    local side = self.by_conn[conn]
    if not side then return nil, "no_duel" end
    if self.phase ~= "load" then return nil, "bad_phase" end
    local w = Weapons[side.photo.weapon]
    local list = parse_load(text, w.capacity)
    if not list or not valid_load(list, side.photo.bandolier.bullets) then return nil, "bad_load" end
    side.load = list
    side.ready = true
    if self.sides.player.ready and self.sides.rival.ready then self:begin(now) end
    return true
end

-- Vista de una lista de eventos desde el lado `viewer` ---------------------------------------------

local function swap_label(label)
    if label == "player" then return "rival" end
    if label == "rival" then return "player" end
    return label
end

local function copy_plain(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy_plain(x) end
    return out
end

-- Evento filtrado para `viewer` ("player" o "rival" en las reglas). nil si no es para él.
local function view_event(ev, viewer)
    if ev.type == "spin_options" and ev.who ~= viewer then return nil end
    local out = copy_plain(ev)
    -- La recarga del otro no enseña el orden de sus balas.
    if ev.type == "reload" and ev.who ~= viewer then out.bullets = nil end
    if viewer == "rival" then
        out.who, out.source, out.target = swap_label(out.who), swap_label(out.source), swap_label(out.target)
    end
    return out
end

local function has_load(fighter)
    for i = 1, fighter.cylinder:size() do
        if fighter.last_load[i] then return true end
    end
    return false
end

local function fighter_state(f)
    return { hp = f.hp, max_hp = f.max_hp, shield = f.shield, barrel = f.barrel, burn = f.burn_turns, fuses = #f.fuses,
        dodge = f.dodge, lassoed = f.lassoed, size = f.cylinder:size(), wait = f.reload_wait }
end

local function truncate(list, n)
    local out = {}
    for i = 1, math.min(n, #list) do out[i] = copy_plain(list[i]) end
    return out
end

-- Quién debe actuar ahora: "player", "rival" o nil.
local function actor_of(d)
    if d.phase == "player" or d.phase == "choose" or d.phase == "reload" then return "player" end
    if d.phase == "rival" then return "rival" end
end

-- Qué puede hacer `viewer` ahora (solo si le toca).
local function can_of(d, viewer)
    if actor_of(d) ~= viewer then return {} end
    if viewer == "player" then
        if d.phase == "choose" then return { choose = copy_plain(d.spin_options) } end
        return { fire = d:can_fire(), spin = d:can_spin(), reload = d:can_reload(), fire_all = d:can_fire_all(),
            max = d:max_shots(), must_reload = d:must_reload() }
    end
    local forced = Duel.rival_action(d) == "reload"
    local r = d.rival
    return { fire = not forced, must_reload = forced, reload = not forced and has_load(r),
        spin = not forced and r.spins_left > 0 and Conditions.spins_allowed(d) }
end

local function state_for(d, viewer)
    local mine, other = viewer, swap_label(viewer)
    local me, foe = d:fighter(mine), d:fighter(other)
    local you = fighter_state(me)
    you.spins = me.spins_left
    you.pointer = me.cylinder.pointer
    you.slots, you.spent = {}, {}
    for i = 1, me.cylinder:size() do
        you.slots[i] = me.cylinder:get(i) or false
        you.spent[i] = me.cylinder:is_spent(i)
    end
    you.visible = copy_plain(d:visible(mine))
    if viewer == "rival" then you.visible = truncate(you.visible, Duel.VISIBLE.rival) end
    you.can = can_of(d, viewer)
    local them = fighter_state(foe)
    them.visible = truncate(d:visible(other), Duel.VISIBLE.rival)
    return { you = you, foe = them, phase = d.phase == "over" and "over" or (actor_of(d) == viewer and "you" or "foe") }
end

-- Envío de actualizaciones ---------------------------------------------------------------------------

local function send_update(self, side, raw, now)
    local d = self.duel
    local events = {}
    for _, ev in ipairs(raw) do
        local v = view_event(ev, side.role)
        if v then events[#events + 1] = v end
    end
    say(self, side, { t = "live_update", seq = self.seq, secs = math.max(0, math.ceil(self.deadline - now)),
        turn = d.phase == "over" and "over" or (actor_of(d) == side.role and "you" or "foe"),
        data = encode_data({ events = events, state = state_for(d, side.role) }) })
end

local function publish(self, raw, now)
    self.seq = math.min(self.seq + 1, Net.live_max_seq)
    for _, side in pairs(self.sides) do send_update(self, side, raw, now) end
end

local function append(list, more)
    for _, ev in ipairs(more) do list[#list + 1] = ev end
end

-- Si el duelo ha terminado, cierra con su resultado.
local function check_over(self)
    local d = self.duel
    if not d:is_over() then return false end
    local w = self.sides[d.winner]
    local l = self.sides[swap_label(d.winner)]
    finish(self, { winner = w.conn, loser = l.conn, reason = "duel" })
    return true
end

-- Turnos del rival que no necesitan decisión (recarga obligatoria o turnos perdidos tras recargar).
local function settle(self, raw)
    local d = self.duel
    while d.phase == "rival" do
        if d.rival.reload_wait > 0 or Duel.rival_action(d) == "reload" then
            self.pending = nil
            append(raw, d:rival_turn())
        else
            break
        end
    end
end

-- Cierra una acción: publica los eventos, comprueba el final y rearma el reloj.
local function after(self, raw, now)
    settle(self, raw)
    self.deadline = now + self.opts.turn_secs
    publish(self, raw, now)
    check_over(self)
end

-- Empieza el duelo con las cargas (las que faltan, por defecto). Lo llama load() al cerrarse la
-- carga y tick() al agotarse el reloj.
function M:begin(now)
    for _, side in pairs(self.sides) do
        local w = Weapons[side.photo.weapon]
        side.load = side.load or default_load(side.photo, w.capacity)
    end
    local p, r = self.sides.player, self.sides.rival
    local d, events = Duel.new(fighter_def(p, p.load), fighter_def(r, r.load), self.duel_seed,
        Weapons[p.photo.weapon], nil, Weapons[r.photo.weapon])
    self.duel = d
    self.phase = "turn"
    d.rival_decider = function(duel)
        local default = Duel.rival_action(duel)
        if default == "reload" then return "reload" end
        local want = self.pending
        self.pending = nil
        if want == "spin" and duel.rival.spins_left > 0 and Conditions.spins_allowed(duel) then return "spin" end
        if want == "reload" and has_load(duel.rival) then return "reload" end
        return default
    end
    local raw = copy_list(events)
    after(self, raw, now)
end

-- Decisiones --------------------------------------------------------------------------------------

local function player_act(self, msg)
    local d = self.duel
    if msg.act == "fire" then
        return d:player_fire(msg.n > 0 and msg.n or nil)
    elseif msg.act == "spin" then
        return d:player_spin()
    elseif msg.act == "choose" then
        return d:player_choose_spin(msg.n)
    elseif msg.act == "reload" then
        local list
        if msg.bullets == "" then
            list = copy_list(d.player.last_load)
        else
            list = parse_load(msg.bullets, d.player.cylinder:size())
        end
        if not list or not valid_load(list, d.player.bandolier:list()) then return nil, "bad_load" end
        if not d:can_reload() then return nil, "bad_act" end
        d:player_reload_start()
        local events = d:player_reload_close(list)
        if not events then return nil, "bad_load" end
        return events
    end
    return nil, "bad_act"
end

-- Una decisión de `conn`. Devuelve true o nil y el código del error (not_your_turn, bad_act, bad_load).
function M:act(conn, msg, now)
    local side = self.by_conn[conn]
    if not side then return nil, "no_duel" end
    if self.phase ~= "turn" then return nil, "bad_phase" end
    local d = self.duel
    if actor_of(d) ~= side.role then return nil, "not_your_turn" end
    local raw = {}
    if side.role == "player" then
        local ok, events, code = pcall(player_act, self, msg)
        if not ok or not events then return nil, code or "bad_act" end
        append(raw, events)
    else
        local can = can_of(d, "rival")
        if not (msg.act == "fire" or msg.act == "spin" or msg.act == "reload") or (msg.act ~= "fire" and not can[msg.act])
            or can.must_reload then
            return nil, "bad_act"
        end
        self.pending = msg.act
        append(raw, d:rival_turn())
        self.pending = nil
    end
    after(self, raw, now)
    return true
end

-- Reloj agotado de quien debe actuar: dispara la recámara actual (R5.3). Si no puede disparar,
-- recarga con su última carga; con un giro por elegir, la primera opción.
local function auto_act(self, now)
    local d = self.duel
    local raw = {}
    if actor_of(d) == "player" then
        if d.phase == "choose" then append(raw, d:player_choose_spin(1)) end
        if d.phase == "player" then
            if d:can_fire() then
                append(raw, d:player_fire())
            else
                d:player_reload_start()
                append(raw, assert(d:player_reload_close(copy_list(d.player.last_load))))
            end
        end
    else
        self.pending = nil
        append(raw, d:rival_turn())
    end
    after(self, raw, now)
end

-- Paso periódico: cierra las fases cuyo reloj ha vencido. Con un jugador caído el reloj de la fase
-- se para y corre el plazo de vuelta (R5.5): si se agota, pierde el caído; si los dos están caídos,
-- el duelo se anula.
function M:tick(now)
    local dt = math.max(0, now - (self.last_now or now))
    self.last_now = now
    if self.phase == "over" then return end
    local a, b = self.sides.player, self.sides.rival
    if a.gone or b.gone then
        self.deadline = self.deadline + dt
        for _, side in ipairs({ a, b }) do
            if side.gone and now - side.gone_at >= self.reconnect_secs then
                local foe = foe_of(self, side)
                if foe.gone then return finish(self, { void = true, reason = "disconnect" }) end
                return finish(self, { winner = foe.conn, loser = side.conn, reason = "disconnect" })
            end
        end
        return
    end
    if now < self.deadline then return end
    if self.phase == "build" then
        finish(self, { void = true, reason = "build" })
    elseif self.phase == "load" then
        self:begin(now)
    elseif self.phase == "turn" then
        auto_act(self, now)
    end
end

-- Anula el duelo sin ganador (fallo del servidor).
function M:abort(reason)
    finish(self, { void = true, reason = reason })
end

-- ¿`conn` es un lado caído que aún no ha vuelto?
function M:is_gone(conn)
    local side = self.by_conn[conn]
    return side ~= nil and side.gone == true
end

-- Se ha cortado `conn` (R5.5): el reloj se para y tiene `reconnect_secs` para volver. Al otro se le avisa.
function M:leave(conn, now)
    local side = self.by_conn[conn]
    if not side or side.gone or self.phase == "over" then return end
    side.gone, side.gone_at = true, now
    self.last_now = now
    local foe = foe_of(self, side)
    say(self, foe, { t = "live_away", secs = self.reconnect_secs })
end

-- Datos del rival de `conn` para volver a anunciarlo: nombre y racha.
function M:foe_info(conn)
    local side = self.by_conn[conn]
    if not side then return nil end
    local foe = foe_of(self, side)
    return { name = foe.name, streak = foe.streak }
end

-- El jugador `player` vuelve con la conexión `conn`: recupera su lado y recibe el estado actual.
-- Devuelve true si tenía un lado caído en este duelo.
function M:rejoin(player, conn, now)
    if self.phase == "over" then return nil end
    local side
    for _, s in pairs(self.sides) do
        if s.player == player and s.gone then side = s end
    end
    if not side then return nil end
    self.by_conn[side.conn] = nil
    side.conn, side.gone, side.gone_at = conn, nil, nil
    self.by_conn[conn] = side
    self.last_now = now
    if self.phase == "load" then
        announce_load(self, side, math.max(0, math.ceil(self.deadline - now)))
    elseif self.phase == "turn" then
        send_update(self, side, {}, now)
    end
    local foe = foe_of(self, side)
    say(self, foe, { t = "live_back" })
    return true
end

-- `conn` abandona: derrota para él (R5.5), victoria para el otro aunque esté caído.
function M:forfeit(conn)
    local side = self.by_conn[conn]
    if not side or self.phase == "over" then return nil, "no_duel" end
    local foe = foe_of(self, side)
    finish(self, { winner = foe.conn, loser = side.conn, reason = "abandon" })
    return true
end

return M
