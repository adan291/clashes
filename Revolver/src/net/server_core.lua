-- Lógica del servidor sin red (Spec 011 R2.2, R2.4, R2.5): qué responder a cada mensaje y cuándo
-- cortar a un cliente. Puro: el reloj y el registro se pasan desde fuera, así se prueba sin enet.
-- Los clientes se identifican con el número de conexión que reparte `connect`; no se guarda la IP.
local Net = require("src.data.net")
local Protocol = require("src.net.protocol")
local Players = require("src.net.players")
local Book = require("src.net.book")
local Verify = require("src.net.verify")
local Photos = require("src.photos")
local Daily = require("src.rules.daily")
local Queue = require("src.net.queue")
local Live = require("src.net.live")

local M = {}
M.__index = M

-- cfg: configuración de server.cfg. log(texto): registro de actividad.
-- players: jugadores (src/net/players.lua; por defecto, vacío) y save(texto) -> true o false y
-- motivo, que guarda la tabla de jugadores tras cada cambio (por defecto no guarda).
-- extra (opcional): { book = libro de fotos (src/net/book.lua), save_book(fotos, pvp) -> true o
-- false y motivo, wall() = segundos Unix (por defecto os.time), on_match(pareja) = se llama al
-- emparejar en la cola del directo con { a = {conn, player, name, streak}, b = ... } (tarea 12) }.
function M.new(cfg, log, players, save, extra)
    extra = extra or {}
    return setmetatable({
        cfg = cfg, log = log or function() end, clients = {}, count = 0, serial = 0,
        players = players or Players.new(), save = save or function() return true end,
        book = extra.book or Book.new(), save_book = extra.save_book or function() return true end,
        wall = extra.wall or os.time, on_match = extra.on_match,
        queue = Queue.new({ range = Net.queue_range, step_secs = Net.queue_range_step_secs,
            wait_secs = cfg.queue_wait_secs or Net.config.queue_wait_secs.default }),
        outbox = {}, now = 0, lives = {}, live_serial = 0,
        -- Resultado de un duelo que terminó mientras su jugador estaba caído: se le da al volver.
        pending_over = {},
        -- Semilla de cada duelo en directo (el servidor la reparte; las pruebas pasan una fija).
        live_seed = extra.live_seed,
    }, M)
end

-- Registra una conexión nueva. Devuelve su nombre en el registro (c1, c2...) o nil si no cabe.
function M:connect(id, now)
    if self.count >= self.cfg.max_connections then
        self.log("conexion rechazada: servidor lleno")
        return nil
    end
    self.serial = self.serial + 1
    self.clients[id] = { id = id, name = "c" .. self.serial, window = now or 0, msgs = 0, invalid = 0, warned = false }
    self.count = self.count + 1
    self.log(self.clients[id].name .. " conectado (" .. self.count .. " conexiones)")
    return self.clients[id].name
end

function M:disconnect(id)
    local c = self.clients[id]
    if not c then return end
    self.clients[id] = nil
    self.queue:remove(id)
    if c.live then c.live:leave(id, self.now) end
    self.count = self.count - 1
    self.log(c.name .. " desconectado (" .. self.count .. " conexiones)")
end

local function reply(code)
    return Protocol.encode({ t = "err", code = code })
end

-- Procesa un mensaje. Devuelve el texto de respuesta (o nil) y si hay que cortar al cliente.
function M:receive(id, text, now)
    local c = self.clients[id]
    if not c then return nil, true end
    self.now = now

    if now - c.window >= 1 then
        c.window, c.msgs, c.warned = now, 0, false
    end
    c.msgs = c.msgs + 1
    local limit = self.cfg.max_msgs_per_sec
    if c.msgs > limit then
        if not c.warned then
            c.warned = true
            self.log(c.name .. " supera el limite de mensajes por segundo")
        end
        if c.msgs > limit * Net.flood_factor then
            self.log(c.name .. " cortado por exceso de mensajes")
            return nil, true
        end
        return reply("rate_limit"), false
    end

    local msg, why = Protocol.decode(text, "client")
    if not msg then
        c.invalid = c.invalid + 1
        self.log(c.name .. " mensaje rechazado: " .. why)
        if c.invalid >= self.cfg.max_invalid then
            self.log(c.name .. " cortado por mensajes no validos")
            return reply("invalid"), true
        end
        return reply("invalid"), false
    end

    if msg.t == "ping" then
        return Protocol.encode({ t = "pong", n = msg.n, pv = Net.protocol_version }), false
    end
    local handler = self["on_" .. msg.t]
    if handler then return handler(self, c, msg) end
    return reply("unsupported"), false
end

-- Cola del directo (R5.1) -----------------------------------------------------------------------

local function push(self, id, msg)
    local text, why = Protocol.encode(msg)
    if text then
        self.outbox[#self.outbox + 1] = { id = id, text = text }
    else
        self.log("mensaje " .. tostring(msg.t) .. " no enviado: " .. tostring(why))
    end
end

-- Duelos en directo (R5.2 a R5.4) -----------------------------------------------------------------

local function cfg_secs(self, key)
    return self.cfg[key] or Net.config[key].default
end

-- Envía lo que el duelo tiene pendiente a sus dos jugadores.
local function pump_live(self, live)
    for _, o in ipairs(live:drain()) do push(self, o.conn, o.msg) end
end

local finish_live -- definido tras persist_book

local function start_live(self, a, b)
    self.live_serial = self.live_serial + 1
    local seed = self.live_seed and self.live_seed()
        or ((self.wall() % 1000000) * 1000 + self.live_serial % 1000)
    local live
    live = Live.new(a, b, {
        seed = seed, now = self.now,
        build_secs = cfg_secs(self, "live_build_secs"), load_secs = cfg_secs(self, "live_load_secs"),
        turn_secs = cfg_secs(self, "live_turn_secs"), reconnect_secs = cfg_secs(self, "live_reconnect_secs"),
        check = function(line, log)
            local ok, photo, code, why = pcall(Live.check_build, line, log, self.book)
            if not ok then return nil, "bad_log", photo end
            return photo, code, why
        end,
        on_over = function(res) finish_live(self, live, res) end,
    })
    self.lives[#self.lives + 1] = live
    for _, e in ipairs({ a, b }) do
        if self.clients[e.conn] then self.clients[e.conn].live = live end
    end
    self.log(a.name .. " y " .. b.name .. " tienen duelo en directo")
end

-- Mensajes pendientes para los clientes: { { id, text } }. Se vacía al llamar.
function M:drain()
    local out = self.outbox
    self.outbox = {}
    return out
end

local function entry_info(self, e)
    local p = self.players.by_id[e.group]
    return { conn = e.key, player = e.group, name = p and p.name or "?", streak = e.rating }
end

-- Empareja lo que se pueda y avisa a ambos clientes de quién es su rival (el duelo, tarea 12).
local function run_matches(self)
    for _, pair in ipairs(self.queue:match(self.now)) do
        local a, b = entry_info(self, pair.a), entry_info(self, pair.b)
        self.log(a.name .. " y " .. b.name .. " emparejados (rachas " .. a.streak .. " y " .. b.streak .. ")")
        push(self, a.conn, { t = "matched", name = b.name, streak = b.streak })
        push(self, b.conn, { t = "matched", name = a.name, streak = a.streak })
        if self.on_match then self.on_match({ a = a, b = b }) end
        start_live(self, a, b)
    end
end

-- Paso periódico (el servidor lo llama a menudo): la tolerancia crece con la espera y, pasado
-- queue_wait_secs sin rival, se ofrece retar a una foto. Nadie sale de la cola sin pedirlo.
function M:tick(now)
    self.now = now
    run_matches(self)
    for _, o in ipairs(self.queue:due_offers(now)) do
        push(self, o.key, { t = "queue_offer", waited = o.waited })
    end
    local lives = {}
    for i, live in ipairs(self.lives) do lives[i] = live end
    for _, live in ipairs(lives) do
        local ok, err = pcall(live.tick, live, now)
        if not ok then
            self.log("error interno en un duelo en directo: " .. tostring(err))
            live:abort("server_error")
        end
        pump_live(self, live)
    end
end

function M:on_queue_join(c)
    if not c.player then return reply("not_logged"), false end
    if c.live then return reply("in_duel"), false end
    if self.queue:has(c.id) then return reply("queue_busy"), false end
    local r = self.book.pvp[c.player]
    self.queue:add(c.id, c.player, r and r.best or 0, self.now)
    self.log(c.name .. " busca duelo en directo")
    local text = Protocol.encode({ t = "queued", waiting = self.queue:size() })
    run_matches(self)
    return text, false
end

function M:on_queue_cancel(c)
    if self.queue:remove(c.id) then self.log(c.name .. " deja la cola") end
    return Protocol.encode({ t = "queue_left" }), false
end

function M:on_queue_wait(c)
    if not self.queue:wait(c.id, self.now) then return reply("not_queued"), false end
    return Protocol.encode({ t = "queued", waiting = self.queue:size() }), false
end

-- Identidad (R3) -------------------------------------------------------------------------------

-- Fotos y resultados (R4) -----------------------------------------------------------------------

local function persist_book(self)
    local ok, err = self.save_book(self.book:photos_text(), self.book:pvp_text(), self.book:board_text())
    if not ok then self.log("error al guardar las fotos: " .. tostring(err)) end
    return ok
end

-- Fin de un duelo en directo (R5.6): se apunta en la ficha de los dos y se les avisa.
function finish_live(self, live, res)
    for i, l in ipairs(self.lives) do
        if l == live then table.remove(self.lives, i) break end
    end
    for _, conn in ipairs(live:conns()) do
        local c = self.clients[conn]
        if c and c.live == live then c.live = nil end
    end
    pump_live(self, live) -- la última actualización va antes que el aviso de fin
    -- A un jugador caído no se le escribe (su número de conexión puede ser de otro): el aviso queda
    -- guardado hasta que vuelva a entrar.
    local function tell(conn, msg)
        if live:is_gone(conn) then
            self.pending_over[res.players[conn]] = msg
        else
            push(self, conn, msg)
        end
    end
    if res.void then
        self.log("duelo en directo anulado (" .. tostring(res.reason) .. ")")
        for _, conn in ipairs(live:conns()) do
            tell(conn, { t = "live_over", result = "void", reason = res.reason, wins = 0, losses = 0 })
        end
        return
    end
    local won = self.book:live_record(res.players[res.winner], true)
    local lost = self.book:live_record(res.players[res.loser], false)
    persist_book(self)
    self.log("duelo en directo terminado (" .. tostring(res.reason) .. ")")
    tell(res.winner, { t = "live_over", result = "won", reason = res.reason, wins = won.wins, losses = won.losses })
    tell(res.loser, { t = "live_over", result = "lost", reason = res.reason, wins = lost.wins, losses = lost.losses })
end

-- Un jugador vuelve a entrar (login): si tenía un duelo en directo esperándole, lo recupera; si el
-- duelo acabó mientras estaba caído, recibe su resultado.
local function resume_live(self, c)
    local pending = self.pending_over[c.player]
    if pending then
        self.pending_over[c.player] = nil
        push(self, c.id, pending)
        return
    end
    if c.live then return end
    for _, live in ipairs(self.lives) do
        if live:rejoin(c.player, c.id, self.now) then
            c.live = live
            local foe = live:foe_info(c.id)
            if foe then push(self, c.id, { t = "matched", name = foe.name, streak = foe.streak }) end
            self.log(c.name .. " vuelve a su duelo en directo")
            pump_live(self, live)
            return
        end
    end
end

-- Abandonar es derrota (R5.5).
function M:on_live_leave(c)
    local live = c.live
    if not live then return reply("no_duel"), false end
    live:forfeit(c.id)
    return nil, false
end

-- Duelo en directo: construcción, carga y decisiones (R5.2, R5.3). Las respuestas del duelo
-- (actualizaciones a los dos) salen por la cola de envío; aquí solo se contesta lo inmediato.
local function live_reply(self, c, ok, code, text)
    pump_live(self, c.live or { drain = function() return {} end })
    if ok then return text, false end
    self.log(c.name .. " duelo en directo: " .. tostring(code))
    return reply(code), false
end

function M:on_live_build(c, msg)
    local live = c.live
    if not live then return reply("no_duel"), false end
    local ok, code = live:build(c.id, msg.photo, msg.log, self.now)
    return live_reply(self, c, ok, code, Protocol.encode({ t = "live_ack" }))
end

function M:on_live_load(c, msg)
    local live = c.live
    if not live then return reply("no_duel"), false end
    local ok, code = live:load(c.id, msg.bullets, self.now)
    return live_reply(self, c, ok, code, Protocol.encode({ t = "live_ack" }))
end

function M:on_live_act(c, msg)
    local live = c.live
    if not live then return reply("no_duel"), false end
    local ok, code = live:act(c.id, msg, self.now)
    return live_reply(self, c, ok, code, nil)
end

function M:on_photo_put(c, msg)
    if not c.player then return reply("not_logged"), false end
    local photo, code, why = Verify.photo(msg.photo, msg.log, self.book)
    if not photo then
        self.log(c.name .. " foto rechazada (" .. code .. "): " .. tostring(why))
        return reply(code), false
    end
    self.book:add(c.player, photo, self.wall())
    if not persist_book(self) then return reply("server_error"), false end
    self.log(c.name .. " foto aceptada (racha " .. photo.streak .. ")")
    return Protocol.encode({ t = "photo_ok", n = photo.streak }), false
end

function M:on_photo_get(c)
    if not c.player then return reply("not_logged"), false end
    local players = self.players
    local list = self.book:recent(Book.week_start(self.wall()), function(id)
        local p = players.by_id[id]
        return p and p.name
    end, Net.photo_list_max)
    local lines = {}
    for i, p in ipairs(list) do lines[i] = Photos.encode(p) end
    local text = Protocol.encode({ t = "photos", list = table.concat(lines, "\n") })
    if not text then return reply("server_error"), false end
    return text, false
end

function M:on_result_put(c, msg)
    if not c.player then return reply("not_logged"), false end
    local res, code, why = Verify.result(msg.log, msg.streak, self.book)
    if not res then
        self.log(c.name .. " resultado rechazado (" .. code .. "): " .. tostring(why))
        return reply(code), false
    end
    local r = self.book:record(c.player, res.seed, res.streak, res.lost, self.wall())
    if not persist_book(self) then return reply("server_error"), false end
    self.log(c.name .. " resultado aceptado (racha " .. res.streak .. (res.lost and ", derrota)" or ")"))
    return Protocol.encode({ t = "result_ok", best = r.best, wins = r.wins, losses = r.losses }), false
end

-- Tabla semanal y desafío del día (R4.4, R4.5) ----------------------------------------------------

-- Texto de las listas: una línea "<racha> <nombre>" por puesto.
local function lines_of(top)
    local lines = {}
    for i, e in ipairs(top) do lines[i] = e.streak .. " " .. e.name end
    return table.concat(lines, "\n")
end

local function name_of(self)
    local players = self.players
    return function(id)
        local p = players.by_id[id]
        return p and p.name
    end
end

-- Fecha UTC del servidor como aaaammdd, de `at` segundos Unix (por defecto, ahora).
function M:date_seed(at)
    local t = os.date("!*t", at or self.wall())
    return Daily.seed_of(t.year, t.month, t.day)
end

-- Lunes de la semana en curso como aaaammdd.
local function week_seed(self)
    local t = os.date("!*t", Book.week_start(self.wall()))
    return Daily.seed_of(t.year, t.month, t.day)
end

function M:on_board_get(c)
    if not c.player then return reply("not_logged"), false end
    local ok, board = pcall(self.book.weekly_board, self.book, self.wall(), c.player, name_of(self), Net.board_size)
    local okw, week = pcall(week_seed, self)
    if not ok or not okw then return reply("server_error"), false end
    return Protocol.encode({ t = "board", week = week, rank = board.rank, mine = board.mine,
        total = board.total, list = lines_of(board.top) }) or reply("server_error"), false
end

function M:on_daily_get(c)
    if not c.player then return reply("not_logged"), false end
    local ok, today = pcall(self.date_seed, self)
    if not ok then return reply("server_error"), false end
    local e = self.book:daily_entry(today, c.player)
    local board = self.book:daily_board(today, c.player, name_of(self), Net.board_size)
    return Protocol.encode({ t = "daily", date = today, state = e and (e.done == 1 and 2 or 1) or 0,
        mine = e and e.streak or 0, rank = board.rank, total = board.total, list = lines_of(board.top) })
        or reply("server_error"), false
end

-- Gasta el intento de hoy (el cliente lo envía al cerrar la primera carga, como en local).
function M:on_daily_start(c, msg)
    if not c.player then return reply("not_logged"), false end
    local ok, today = pcall(self.date_seed, self)
    if not ok then return reply("server_error"), false end
    if msg.date ~= today then return reply("daily_date"), false end
    if not self.book:daily_start(today, c.player, self.wall(), Net.daily_keep_days) then
        return reply("daily_used"), false
    end
    if not persist_book(self) then return reply("server_error"), false end
    self.log(c.name .. " empieza el desafío del día")
    return Protocol.encode({ t = "daily_ok", date = today }), false
end

-- Resultado del desafío: el servidor repite la partida. Vale la fecha de hoy o la de ayer (una
-- racha larga puede cruzar la medianoche UTC) y solo una vez por jugador y fecha.
function M:on_daily_put(c, msg)
    if not c.player then return reply("not_logged"), false end
    local ok, today = pcall(self.date_seed, self)
    local ok2, yesterday = pcall(self.date_seed, self, self.wall() - 86400)
    if not ok or not ok2 then return reply("server_error"), false end
    local res, code, why = Verify.daily(msg.log, self.book)
    if not res then
        self.log(c.name .. " desafio rechazado (" .. code .. "): " .. tostring(why))
        return reply(code), false
    end
    if res.seed ~= today and res.seed ~= yesterday then
        self.log(c.name .. " desafio rechazado (daily_date): fecha " .. res.seed)
        return reply("daily_date"), false
    end
    if not self.book:daily_finish(res.seed, c.player, res.streak, self.wall(), Net.daily_keep_days) then
        self.log(c.name .. " desafio rechazado (daily_used)")
        return reply("daily_used"), false
    end
    if not persist_book(self) then return reply("server_error"), false end
    local board = self.book:daily_board(res.seed, c.player, name_of(self), Net.board_size)
    self.log(c.name .. " desafio aceptado (racha " .. res.streak .. ")")
    return Protocol.encode({ t = "daily_done", streak = res.streak, rank = board.rank }), false
end

-- Guarda la tabla de jugadores; si falla, lo apunta y devuelve false.
local function persist(self)
    local ok, err = self.save(self.players:to_text())
    if not ok then self.log("error al guardar los jugadores: " .. tostring(err)) end
    return ok
end

function M:on_register(c, msg)
    if c.player then return reply("already"), false end
    c.registers = (c.registers or 0) + 1
    if c.registers > Net.max_register_per_connection then
        self.log(c.name .. " registra demasiados nombres")
        return reply("too_many"), c.registers > Net.max_register_per_connection * 2
    end
    local player, code = self.players:register(msg.name, self.cfg.max_players)
    if not player then return reply(code), false end
    if not persist(self) then
        self.players:remove(player.id)
        return reply("server_error"), false
    end
    c.player = player.id
    self.log(c.name .. " registrado como jugador " .. player.id)
    return Protocol.encode({ t = "registered", id = player.id, token = player.token, name = player.name }), false
end

function M:on_login(c, msg)
    local player = self.players:login(msg.id, msg.token)
    if not player then
        -- Un login que falla cuenta como mensaje no válido: no se puede adivinar un token a golpes.
        c.invalid = c.invalid + 1
        self.log(c.name .. " login rechazado")
        return reply("bad_login"), c.invalid >= self.cfg.max_invalid
    end
    c.player = player.id
    self.log(c.name .. " entra como jugador " .. player.id)
    resume_live(self, c)
    return Protocol.encode({ t = "welcome", id = player.id, name = player.name }), false
end

function M:on_rename(c, msg)
    if not c.player then return reply("not_logged"), false end
    local name, code = self.players:rename(c.player, msg.name)
    if not name then return reply(code), false end
    if not persist(self) then return reply("server_error"), false end
    return Protocol.encode({ t = "named", name = name }), false
end

return M
