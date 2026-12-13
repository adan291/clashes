-- Pruebas de la red (Spec 011 tarea 5, R2): protocolo, configuración, límites y un servidor con
-- dos clientes sin ventana en el mismo proceso (enet por el bucle local).
local Protocol = require("src.net.protocol")
local Config = require("src.net.config")
local Core = require("src.net.server_core")
local Server = require("src.net.server")
local Client = require("src.net.client")
local Net = require("src.data.net")

local T = {}

local function eq(a, b, msg)
    if a ~= b then error((msg or "") .. " esperado " .. tostring(b) .. ", obtenido " .. tostring(a), 2) end
end

-- ---------------------------------------------------------------- protocolo

function T.test_protocolo_ida_y_vuelta()
    local text = assert(Protocol.encode({ t = "ping", n = 42 }))
    eq(text, "t=ping\nn=42")
    local msg = assert(Protocol.decode(text, "client"))
    eq(msg.t, "ping"); eq(msg.n, 42)
    local pong = assert(Protocol.decode(assert(Protocol.encode({ t = "pong", n = 0, pv = 1 })), "server"))
    eq(pong.pv, 1)
end

function T.test_protocolo_escape_de_texto()
    -- Un valor con salto de línea, retorno y barra viaja en una sola línea y vuelve igual.
    -- (Se quita el patrón del campo solo durante la prueba: el texto libre llegará con el nombre.)
    local nasty = "a\\b\nc\r=d"
    local spec = Protocol.types.err.fields.code
    local saved = spec.pattern
    spec.pattern = nil
    local enc = Protocol.encode({ t = "err", code = nasty })
    local back = enc and Protocol.decode(enc, "server")
    spec.pattern = saved
    assert(enc, "no codifica")
    eq(select(2, enc:gsub("\n", "")), 1, "un solo salto: el que separa t y code")
    eq(back and back.code, nasty)
end

function T.test_protocolo_rechaza_mensajes_malformados()
    local bad = {
        "", "hola", "t=ping", "n=1\nt=ping", "t=ping\nn=1\nn=2", "t=ping\nn=1\nx=2",
        "t=ping\nn=-1", "t=ping\nn=1.5", "t=ping\nn=abc", "t=ping\nn=99999999999",
        "t=ping\nn=2000000001", "t=ping\nn=", "t=nada", "t=ping\nn=1\n\nn=2", "T=ping\nn=1",
        "t=ping\nn=1\0", "t=ping\r\nn=1", "t=ping\nn=1\tx", "t=ping\nn=1 ", "t=ping\n=1",
        "t=pong\nn=1\npv=1", -- un mensaje del servidor enviado por el cliente
    }
    for _, text in ipairs(bad) do
        local msg, why = Protocol.decode(text, "client")
        if msg then error("se aceptó un mensaje malformado: " .. string.format("%q", text)) end
        eq(type(why), "string")
    end
    eq(Protocol.decode(nil, "client"), nil)
    eq(Protocol.decode(42, "client"), nil)
end

function T.test_protocolo_tamano_maximo_y_escape_invalido()
    eq(Protocol.decode("t=ping\nn=1\n" .. string.rep("x", Net.max_message_bytes), "client"), nil)
    local msg = Protocol.decode("t=err\ncode=ab\\x", "server")
    eq(msg, nil, "escape desconocido")
    eq(Protocol.decode("t=err\ncode=" .. string.rep("a", 33), "server"), nil, "texto demasiado largo")
    eq(Protocol.decode("t=err\ncode=Mal Formato", "server"), nil, "patrón")
end

function T.test_protocolo_no_ejecuta_nada()
    -- El texto de un cliente es dato: aunque parezca código, solo falla por no cumplir el formato.
    eq(Protocol.decode("t=ping\nn=os.exit(1)", "client"), nil)
    eq(Protocol.decode("t=ping\nn=1\nx=return function() end", "client"), nil)
    eq(Protocol.decode("t=err\ncode=os_exit", "server").code, "os_exit")
end

function T.test_protocolo_encode_valida()
    eq(Protocol.encode({ t = "ping", n = 1.5 }), nil)
    eq(Protocol.encode({ t = "ping" }), nil)
    eq(Protocol.encode({ t = "ping", n = 1, extra = 1 }), nil)
    eq(Protocol.encode({ t = "nada" }), nil)
    eq(Protocol.encode("t=ping"), nil)
end

-- ---------------------------------------------------------------- configuración

function T.test_config_valores_por_defecto_y_cambios()
    local cfg = assert(Config.parse(""))
    eq(cfg.port, Net.config.port.default)
    eq(cfg.bind, "127.0.0.1")
    local cfg2 = assert(Config.parse("# comentario\nport = 9000  # fin\r\nmax_connections=4\ndata_dir = datos\n"))
    eq(cfg2.port, 9000); eq(cfg2.max_connections, 4); eq(cfg2.data_dir, "datos")
    local round = assert(Config.parse(Config.default_text()))
    eq(round.port, cfg.port, "el texto por defecto se lee igual")
end

function T.test_config_rechaza_valores_dudosos()
    local bad = { "port = 70000", "port = abc", "max_connections = 0", "max_msgs_per_sec = 1000",
        "puerto = 1", "data_dir = ../fuera", "bind = a b", "sin igual" }
    for _, text in ipairs(bad) do
        local cfg, err = Config.parse(text)
        if cfg then error("se aceptó la configuración: " .. text) end
        eq(type(err), "string")
    end
end

-- ---------------------------------------------------------------- límites (sin red)

local function core_with(cfg_changes)
    local cfg = Config.defaults()
    for k, v in pairs(cfg_changes or {}) do cfg[k] = v end
    local lines = {}
    local core = Core.new(cfg, function(t) lines[#lines + 1] = t end)
    return core, lines
end

function T.test_limite_de_conexiones()
    local core, lines = core_with({ max_connections = 2 })
    assert(core:connect(1, 0)); assert(core:connect(2, 0))
    eq(core:connect(3, 0), nil)
    core:disconnect(1)
    assert(core:connect(3, 0), "al liberar un hueco vuelve a caber")
    eq(core.count, 2)
    for _, l in ipairs(lines) do
        if l:find("%d+%.%d+%.%d+%.%d+") then error("el registro lleva una dirección: " .. l) end
    end
end

function T.test_limite_de_mensajes_por_segundo()
    local core = core_with({ max_msgs_per_sec = 3 })
    core:connect(1, 0)
    local ping = Protocol.encode({ t = "ping", n = 1 })
    for _ = 1, 3 do
        local r = core:receive(1, ping, 0.1)
        eq(Protocol.decode(r, "server").t, "pong")
    end
    local r, cut = core:receive(1, ping, 0.2)
    eq(Protocol.decode(r, "server").code, "rate_limit"); eq(cut, false)
    -- En otra ventana de un segundo vuelve a contestar.
    eq(Protocol.decode((core:receive(1, ping, 1.5)), "server").t, "pong")
    -- Un diluvio corta la conexión.
    local cut_at
    for i = 1, 20 do
        local _, c = core:receive(1, ping, 1.6)
        if c then cut_at = i break end
    end
    assert(cut_at, "un diluvio de mensajes debe cortar al cliente")
end

function T.test_mensajes_no_validos_cortan_al_acumularse()
    local core = core_with({ max_invalid = 3, max_msgs_per_sec = 100 })
    core:connect(1, 0)
    for i = 1, 2 do
        local r, cut = core:receive(1, "basura", i)
        eq(Protocol.decode(r, "server").code, "invalid"); eq(cut, false)
    end
    local _, cut = core:receive(1, "basura", 3)
    eq(cut, true)
end

-- ---------------------------------------------------------------- servidor y dos clientes

local function pump(clients, done, tries)
    for _ = 1, tries or 400 do
        Server.update()
        for _, c in ipairs(clients) do
            for _, ev in ipairs(c:poll()) do c.inbox[#c.inbox + 1] = ev end
        end
        if done() then return true end
        love.timer.sleep(0.005)
    end
    return false
end

local function new_client(address)
    local c = Client.connect(address)
    c.inbox = {}
    return c
end

local function messages(c)
    local out = {}
    for _, ev in ipairs(c.inbox) do if ev.kind == "message" then out[#out + 1] = ev.msg end end
    return out
end

function T.test_servidor_con_dos_clientes_y_mensaje_malo()
    local cfg = Config.defaults()
    cfg.port = 0
    cfg.max_msgs_per_sec = 50
    local lines = {}
    local address = Server.start(cfg, function(t) lines[#lines + 1] = t end, love.timer.getTime)
    local a, b = new_client(address), new_client(address)
    local ok, err = pcall(function()
        assert(pump({ a, b }, function() return a.connected and b.connected end), "no conectan")

        a:send({ t = "ping", n = 7 })
        b:send({ t = "ping", n = 99 })
        assert(pump({ a, b }, function() return #messages(a) >= 1 and #messages(b) >= 1 end), "sin pong")
        eq(messages(a)[1].t, "pong"); eq(messages(a)[1].n, 7); eq(messages(a)[1].pv, Net.protocol_version)
        eq(messages(b)[1].n, 99)

        -- Mensajes no válidos (texto roto, tipo del servidor, datos binarios): se rechazan y el
        -- servidor sigue vivo para los dos.
        a:send_raw("esto no es un mensaje")
        a:send_raw("t=pong\nn=1\npv=1")
        b:send_raw("t=ping\nn=1\0x")
        assert(pump({ a, b }, function() return #messages(a) >= 3 and #messages(b) >= 2 end), "sin rechazo")
        eq(messages(a)[2].code, "invalid"); eq(messages(a)[3].code, "invalid"); eq(messages(b)[2].code, "invalid")

        b:send({ t = "ping", n = 100 })
        assert(pump({ a, b }, function() return #messages(b) >= 3 end), "el servidor dejó de responder")
        eq(messages(b)[3].t, "pong"); eq(messages(b)[3].n, 100)

        -- Un cliente se va y el otro sigue.
        a:close()
        assert(pump({ b }, function()
            for _, l in ipairs(lines) do if l:find("c1 desconectado") then return true end end
        end), "no se registró la desconexión")
        b:send({ t = "ping", n = 5 })
        assert(pump({ b }, function() return #messages(b) >= 4 end), "sin pong tras irse el otro")
    end)
    a:close(); b:close()
    Server.stop()
    if not ok then error(err, 0) end
    for _, l in ipairs(lines) do
        if l:find("%d+%.%d+%.%d+%.%d+:%d+") and not l:find("escuchando") then
            error("el registro lleva una dirección de cliente: " .. l)
        end
    end
end

return T
