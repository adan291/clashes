-- Cliente mínimo con `enet` (Spec 011 R2). Sin ventana. Nunca bloquea: `poll` devuelve lo que haya.
local enet = require("enet")
local Protocol = require("src.net.protocol")

local M = {}
M.__index = M

function M.connect(address)
    local host = enet.host_create()
    local peer = host:connect(address, 1)
    return setmetatable({ host = host, peer = peer, connected = false, closed = false }, M)
end

-- Eventos pendientes: { kind = "connect" } | { kind = "message", msg = tabla } |
-- { kind = "invalid", why = motivo } | { kind = "disconnect" }.
function M:poll()
    local out = {}
    if self.closed then return out end
    for _ = 1, 100 do
        local event = self.host:service(0)
        if not event then break end
        if event.type == "connect" then
            self.connected = true
            out[#out + 1] = { kind = "connect" }
        elseif event.type == "receive" then
            local msg, why = Protocol.decode(event.data, "server")
            out[#out + 1] = msg and { kind = "message", msg = msg } or { kind = "invalid", why = why }
        elseif event.type == "disconnect" then
            self.connected = false
            out[#out + 1] = { kind = "disconnect" }
        end
    end
    return out
end

function M:send(msg)
    local text, why = Protocol.encode(msg)
    if not text then return false, why end
    self.peer:send(text)
    return true
end

-- Envía texto tal cual, sin comprobar (para probar el rechazo de mensajes no válidos).
function M:send_raw(text)
    self.peer:send(text)
end

function M:close()
    if self.closed then return end
    self.closed = true
    self.peer:disconnect_now()
    self.host:flush()
    self.host:destroy()
end

return M
