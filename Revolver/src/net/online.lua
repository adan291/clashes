-- Conexión del cliente con el servidor (Spec 011 R3 y R6.4): dirección configurada, identidad y
-- nombre. Sin dirección (por defecto) no se abre ninguna conexión y todo el juego sigue en local.
-- `update(dt)` no bloquea. Las pantallas solo leen `label()` y `status`.
--
-- status: "offline" (sin dirección), "connecting", "lost" (cayó o no responde; reintenta cada
--   reconnect_secs), "connected" (hay servidor, falta identidad) y "online" (identificado).
-- problem: último error de nombre del servidor ("name_taken", "name_filtered", "name_invalid").
local Net = require("src.data.net")
local Identity = require("src.net.identity")

local M = {}
M.__index = M

-- deps (todas opcionales): connect(address) -> cliente, load() / save(net) del archivo de red,
-- name() -> nombre local guardado, clock() -> segundos.
function M.new(deps)
    deps = deps or {}
    local self = setmetatable({}, M)
    self.connect = deps.connect or function(address) return require("src.net.client").connect(address) end
    self.load = deps.load or function() return require("src.save").load_net() end
    self.save = deps.save or function(net) return require("src.save").save_net(net) end
    self.local_name = deps.name or function()
        local ok, p = pcall(function() return require("src.save").load_progress() end)
        return ok and p.name or nil
    end
    self.clock = deps.clock or function() return love.timer.getTime() end
    self.net = self.load()
    self.status = self.net.server and "lost" or "offline"
    self.retry_at = 0
    return self
end

local function send(self, msg)
    if not self.client then return false end
    return self.client:send(msg)
end

-- Envía un mensaje si hay identidad en el servidor. Devuelve true si salió.
function M:send(msg)
    if self.status ~= "online" then return false end
    return send(self, msg) == true
end

function M:address()
    return self.net.server
end

-- El id y token guardados, si son de este servidor.
function M:identity()
    local n = self.net
    if n.id and n.token and n["for"] and n["for"] == n.server then return n.id, n.token end
end

local function close(self)
    if self.client then self.client:close() end
    self.client = nil
end

-- Cambia la dirección del servidor y la guarda. "" quita la dirección (sin conexión).
-- Devuelve true, o false y el motivo.
function M:set_address(text)
    local addr, why = Identity.parse_address(text)
    if not addr and why then return false, why end
    local net = self.net
    local old = net.server
    net.server = addr
    local ok, err = self.save(net)
    if not ok then net.server = old; return false, err end
    close(self)
    self.player, self.pending, self.problem, self.retried, self.live = nil, nil, nil, false, nil
    self.status = addr and "lost" or "offline"
    self.retry_at = 0
    return true
end

local function identify(self)
    local id, token = self:identity()
    local name = self.local_name()
    if id then
        self.pending = "login"
        send(self, { t = "login", id = id, token = token })
    elseif name then
        self.pending = "register"
        send(self, { t = "register", name = name })
    else
        self.pending = nil
    end
end

-- Avisa de un nombre nuevo (guardado ya en local): lo registra o lo cambia en el servidor.
function M:set_name(name)
    self.problem = nil
    if self.status == "online" then
        if self.player and self.player.name ~= name then
            self.pending = "rename"
            send(self, { t = "rename", name = name })
        end
    elseif self.status == "connected" then
        identify(self)
    end
end

-- Directo (R5.1) ---------------------------------------------------------------------------------
-- live: nil (sin búsqueda) o { state, since, opponent, code }. state: "searching", "offer" (nadie
-- cerca: elegir entre una foto y seguir esperando), "matched" (opponent = { name, streak }) y
-- "failed" (code). Nunca se pasa a una foto sin que el jugador lo pida.

-- Empieza a buscar rival. Devuelve true si salió la petición.
function M:live_join()
    if self.status ~= "online" then return false end
    local s = self.live and self.live.state
    if s == "searching" or s == "offer" or s == "matched" or s == "reconnecting" then return false end
    if not send(self, { t = "queue_join" }) then return false end
    self.live = { state = "searching", since = self.clock() }
    return true
end

-- Cancela la búsqueda (o descarta un resultado ya terminado).
function M:live_cancel()
    local s = self.live and self.live.state
    if s == "searching" or s == "offer" then send(self, { t = "queue_cancel" }) end
    self.live = nil
end

-- Tras la oferta, seguir esperando en la cola.
function M:live_wait()
    if not self.live or self.live.state ~= "offer" then return false end
    if not send(self, { t = "queue_wait" }) then return false end
    self.live.state = "searching"
    return true
end

-- Abandonar el duelo en directo (R5.5): es derrota. El servidor contesta con `live_over`.
function M:live_leave()
    local s = self.live and self.live.state
    if s ~= "matched" then return false end
    return send(self, { t = "live_leave" }) == true
end

local LIVE_ERRORS = { queue_busy = true, not_queued = true, not_logged = true }

local function handle_live(self, msg)
    local live = self.live
    if not live then return false end
    if msg.t == "queued" and live.state == "searching" then
        live.waiting = msg.waiting
    elseif msg.t == "queue_offer" and live.state == "searching" then
        live.state = "offer"
    elseif msg.t == "matched" and (live.state == "searching" or live.state == "offer" or live.state == "reconnecting") then
        live.state, live.opponent = "matched", { name = msg.name, streak = msg.streak }
    elseif msg.t == "live_away" and live.state == "matched" then
        live.away = msg.secs -- el rival se cayó: tiene este plazo para volver y el reloj está parado
    elseif msg.t == "live_back" and live.state == "matched" then
        live.away = nil
    elseif msg.t == "live_over" and (live.state == "matched" or live.state == "reconnecting") then
        self.live = { state = "over", opponent = live.opponent, result = msg.result, reason = msg.reason,
            wins = msg.wins, losses = msg.losses }
    elseif msg.t == "queue_left" then
        return true
    elseif msg.t == "err" and LIVE_ERRORS[msg.code] and (live.state == "searching" or live.state == "offer") then
        live.state, live.code = "failed", msg.code
    else
        return false
    end
    return true
end

local function drop(self)
    close(self)
    if self.live and self.live.state == "matched" then
        -- En duelo: al volver (login) el servidor lo reanuda si aún estamos a tiempo (R5.5).
        self.live = { state = "reconnecting", opponent = self.live.opponent, since = self.clock() }
    elseif self.live then
        self.live = { state = "failed", code = "lost" }
    end
    self.player, self.pending = nil, nil
    self.status = self.net.server and "lost" or "offline"
    self.retry_at = self.clock() + Net.reconnect_secs
end

local function handle(self, msg)
    -- Fotos y resultados (src/photos_online.lua) leen sus propias respuestas.
    if handle_live(self, msg) then return end
    if self.listener and self.listener(msg, self.pending) then return end
    if msg.t == "welcome" then
        self.player = { id = msg.id, name = msg.name }
        self.status, self.pending = "online", nil
        local want = self.local_name()
        if want and want ~= msg.name then self:set_name(want) end
    elseif msg.t == "registered" then
        local n = self.net
        n.id, n.token, n["for"] = msg.id, msg.token, n.server
        self.save(n)
        self.player = { id = msg.id, name = msg.name }
        self.status, self.pending, self.problem = "online", nil, nil
    elseif msg.t == "named" then
        if self.player then self.player.name = msg.name end
        self.pending, self.problem = nil, nil
    elseif msg.t == "err" then
        local pending = self.pending
        self.pending = nil
        if pending == "login" and msg.code == "bad_login" then
            -- El servidor no conoce ese token (servidor nuevo o datos borrados): se pide una identidad nueva.
            local n = self.net
            n.id, n.token, n["for"] = nil, nil, nil
            self.save(n)
            if not self.retried then
                self.retried = true
                identify(self)
            end
        elseif pending == "register" or pending == "rename" then
            self.problem = msg.code
        end
    end
end

function M:update(dt)
    local now = self.clock()
    if not self.client then
        if self.net.server and now >= self.retry_at then
            local ok, client = pcall(self.connect, self.net.server)
            if ok and client then
                self.client, self.status, self.started, self.retried = client, "connecting", now, false
            else
                self.status, self.retry_at = "lost", now + Net.reconnect_secs
            end
        end
        return
    end
    for _, ev in ipairs(self.client:poll()) do
        if ev.kind == "connect" then
            self.status = "connected"
            identify(self)
        elseif ev.kind == "message" then
            handle(self, ev.msg)
        elseif ev.kind == "disconnect" then
            return drop(self)
        end
    end
    if self.status == "connecting" and now - self.started > Net.connect_timeout_secs then drop(self) end
end

-- `tick` (opcional) se llama tras cada update: es el gancho de src/photos_online.lua.
local base_update = M.update
function M:update(dt)
    base_update(self, dt)
    if self.tick then self.tick() end
end

-- Texto corto del estado para las pantallas.
function M:label()
    local s = self.status
    if s == "offline" then return "Sin conexión" end
    if s == "connecting" then return "Conectando..." end
    if s == "lost" then return "Sin conexión (reintentando)" end
    local p = self.problem
    if p == "name_taken" then return "Nombre ocupado en el servidor: cámbialo en Opciones" end
    if p == "name_filtered" then return "Nombre no admitido en el servidor: cámbialo en Opciones" end
    if p == "name_invalid" then return "Nombre no válido en el servidor: cámbialo en Opciones" end
    if s == "online" then return "En línea como " .. self.player.name end
    return "Conectado, sin nombre registrado"
end

-- Instancia única del juego ---------------------------------------------------------------------

local current

function M.get()
    current = current or M.new()
    return current
end

-- Cierra y olvida la instancia única (pruebas y cambio de archivo de red).
function M.reset()
    if current then close(current) end
    current = nil
end

return M
