-- Fotos con servidor (Spec 011 R4.1 a R4.3, R4.6, R4.7). Sustituye a src/photos.lua detrás de la
-- misma interfaz que usan las pantallas:
--
--   PhotosOnline.list(filtro)   igual que Photos.list; con servidor, las fotos de la semana del
--                               servidor (con el nombre de su dueño) más las del pueblo
--   PhotosOnline.save(foto, registro)
--                               guarda la foto en local (siempre) y, con servidor, la sube con el
--                               registro de la partida (Replay.log) para que lo repita
--   PhotosOnline.report(run)    al terminar o dejar una racha PvP: sube su registro; el servidor la
--                               repite y apunta victorias y derrotas
--
-- Sin servidor, o con la conexión caída, todo es local (Photos): no se espera nada ni se promete
-- nada online (R4.6). Los envíos que no pueden salir esperan en memoria (hasta MAX_QUEUE) y salen
-- cuando haya conexión; si se cierra el juego antes, se pierden y la foto queda solo en local.
-- El servidor contesta en orden, así que cada respuesta es la del envío más antiguo sin contestar.
local Photos = require("src.photos")
local Replay = require("src.rules.replay")
local Codec = require("src.net.codec")
local Protocol = require("src.net.protocol")
local Net = require("src.data.net")

local M = {}
local C = {}
C.__index = C

M.MAX_QUEUE = 5

-- Códigos de err que pueden ser respuesta a un envío de fotos o resultados.
local OWN_ERRORS = { bad_photo = true, bad_version = true, bad_log = true, mismatch = true,
    not_logged = true, rate_limit = true, server_error = true, invalid = true,
    daily_used = true, daily_date = true }

-- online: conexión (src/net/online.lua). clock(): segundos.
function M.new(online, clock)
    local self = setmetatable({
        online = online, clock = clock or function() return love.timer.getTime() end,
        queue = {}, inflight = {}, cache = nil, asked_at = nil, used = false,
        sent = 0, accepted = 0, rejected = 0, last_error = nil, pvp = nil,
        data = {}, -- última respuesta de "board" y "daily"
        daily_result = nil,
    }, C)
    online.listener = function(msg, pending) return self:on_message(msg, pending) end
    online.tick = function() self:tick() end
    return self
end

function C:connected()
    return self.online.status == "online"
end

function C:on_message(msg, pending)
    local head = self.inflight[1]
    if msg.t == "photos" then
        if head ~= "list" then return false end
        table.remove(self.inflight, 1)
        local list = {}
        for line in (msg.list .. "\n"):gmatch("([^\n]*)\n") do
            if line ~= "" then
                local p = Photos.decode(line)
                if p then list[#list + 1] = p end
            end
        end
        self.cache = list
        return true
    elseif msg.t == "photo_ok" and head == "photo" then
        table.remove(self.inflight, 1)
        self.accepted = self.accepted + 1
        self.last_error = nil
        return true
    elseif msg.t == "result_ok" and head == "result" then
        table.remove(self.inflight, 1)
        self.pvp = { best = msg.best, wins = msg.wins, losses = msg.losses }
        return true
    elseif msg.t == "board" and head == "board" then
        table.remove(self.inflight, 1)
        self.data.board = { week = msg.week, rank = msg.rank, mine = msg.mine, total = msg.total,
            list = M.parse_list(msg.list) }
        return true
    elseif msg.t == "daily" and head == "daily" then
        table.remove(self.inflight, 1)
        self.data.daily = { date = msg.date, state = msg.state, mine = msg.mine, rank = msg.rank,
            total = msg.total, list = M.parse_list(msg.list) }
        return true
    elseif msg.t == "daily_ok" and head == "daily_start" then
        table.remove(self.inflight, 1)
        self.data.daily = nil -- el estado de hoy cambió: se vuelve a pedir
        return true
    elseif msg.t == "daily_done" and head == "daily_put" then
        table.remove(self.inflight, 1)
        self.daily_result = { streak = msg.streak, rank = msg.rank }
        self.data.daily, self.data.board = nil, nil
        return true
    elseif msg.t == "err" and head and pending == nil and OWN_ERRORS[msg.code] then
        table.remove(self.inflight, 1)
        if head ~= "list" and head ~= "board" and head ~= "daily" then self.rejected = self.rejected + 1 end
        if head == "daily_start" or head == "daily_put" then self.data.daily = nil end
        self.last_error = msg.code
        return true
    end
    return false
end

-- Las líneas "<racha> <nombre>" de una tabla: { { rank, streak, name } }.
function M.parse_list(text)
    local out = {}
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        local n, name = line:match("^(%d+) (.+)$")
        if n then out[#out + 1] = { rank = #out + 1, streak = tonumber(n), name = name } end
    end
    return out
end

-- Pide "board" o "daily" si hay conexión, no hay una petición igual en vuelo y (sin `force`) no
-- hay ya una respuesta guardada. Devuelve true si salió la petición.
function C:ask(kind, force)
    if not self:connected() then return false end
    for _, k in ipairs(self.inflight) do if k == kind then return false end end
    if self.data[kind] and not force then return false end
    if force then self.data[kind] = nil end
    local msg = { t = kind == "board" and "board_get" or "daily_get" }
    local ok = self.online:send(msg)
    if ok then
        self.inflight[#self.inflight + 1] = kind
        self.sent = self.sent + 1
    end
    return ok
end

-- Última tabla recibida del servidor (nil sin conexión o sin respuesta aún).
function C:board()
    return self:connected() and self.data.board or nil
end

-- Estado del desafío de hoy según el servidor: { date, state, mine, rank, total, list } o nil.
function C:daily()
    return self:connected() and self.data.daily or nil
end


local function submit(self, kind, msg)
    local ok = self.online:send(msg)
    if ok then
        self.inflight[#self.inflight + 1] = kind
        self.sent = self.sent + 1
    end
    return ok
end

-- Se llama tras cada update de la conexión: envía lo que espera y renueva la lista.
function C:tick()
    if not self:connected() then
        -- Sin conexión, lo que estaba en vuelo ya no tendrá respuesta.
        if #self.inflight > 0 then self.inflight = {} end
        self.asked_at = nil
        return
    end
    while #self.queue > 0 do
        local item = table.remove(self.queue, 1)
        if not submit(self, item.kind, item.msg) then
            self.last_error = "too_big"
        end
    end
    if self.used then
        local now = self.clock()
        local waiting = false
        for _, k in ipairs(self.inflight) do if k == "list" then waiting = true end end
        if not waiting and (not self.asked_at or now - self.asked_at >= Net.photo_refresh_secs) then
            self.asked_at = now
            submit(self, "list", { t = "photo_get" })
        end
    end
end

local function enqueue(self, kind, msg)
    self.queue[#self.queue + 1] = { kind = kind, msg = msg }
    while #self.queue > M.MAX_QUEUE do table.remove(self.queue, 1) end
    if self:connected() then self:tick() end
end

function C:list(filter)
    self.used = true
    if self:connected() and self.cache then
        local all = {}
        for _, p in ipairs(self.cache) do all[#all + 1] = p end
        for _, p in ipairs(Photos.townsfolk()) do all[#all + 1] = p end
        return Photos.select(all, filter)
    end
    return Photos.list(filter)
end

function C:save(photo, log)
    local ok, why = Photos.save(photo)
    if not ok or not log then return ok, why end
    local p = Photos.check(photo)
    local text = p and Codec.encode(log)
    if text then
        local msg = { t = "photo_put", photo = Photos.encode(p), log = text }
        if Protocol.encode(msg) then
            enqueue(self, "photo", msg)
        else
            self.last_error = "too_big"
        end
    end
    return ok, why
end

function C:report(run)
    if type(run) ~= "table" or run.mode ~= "pvp" or run.records == false
        or type(run.actions) ~= "table" or #run.actions == 0 then return false end
    local text = Codec.encode(Replay.log(run))
    local msg = text and { t = "result_put", streak = run.streak, log = text }
    if not msg or not Protocol.encode(msg) then
        self.last_error = "too_big"
        return false
    end
    enqueue(self, "result", msg)
    return true
end

-- Gasta el intento de hoy en el servidor (al cerrar la primera carga). Espera si no hay conexión.
function C:daily_start(seed)
    if type(seed) ~= "number" then return false end
    enqueue(self, "daily_start", { t = "daily_start", date = seed })
    return true
end

-- Al terminar el desafío: sube el registro para que el servidor lo repita y apunte la racha.
function C:report_daily(run)
    if type(run) ~= "table" or run.mode ~= "daily" or run.records == false
        or type(run.actions) ~= "table" or #run.actions == 0 then return false end
    local text = Codec.encode(Replay.log(run))
    local msg = text and { t = "daily_put", log = text }
    if not msg or not Protocol.encode(msg) then
        self.last_error = "too_big"
        return false
    end
    enqueue(self, "daily_put", msg)
    return true
end

-- Instancia única, ligada a la conexión del juego (se rehace si cambia, p. ej. en las pruebas).
local current

function M.get()
    local online = require("src.net.online").get()
    if not current or current.online ~= online then current = M.new(online) end
    return current
end

function M.list(filter) return M.get():list(filter) end
function M.save(photo, log) return M.get():save(photo, log) end
function M.report(run) return M.get():report(run) end
function M.report_daily(run) return M.get():report_daily(run) end
function M.daily_start(seed) return M.get():daily_start(seed) end
function M.ask(kind, force) return M.get():ask(kind, force) end
function M.board() return M.get():board() end
function M.daily() return M.get():daily() end
function M.connected() return M.get():connected() end

return M
