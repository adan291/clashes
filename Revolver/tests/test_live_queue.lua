-- Spec 011 tarea 11 (R5.1): cola del directo. Emparejamiento por racha PvP cercana, espera
-- configurable, oferta de foto sin cambiar nunca de rival por su cuenta y cancelar la búsqueda.
-- Todo sin red: la cola (queue.lua), el servidor (server_core), el cliente (online) y el panel.
local Queue = require("src.net.queue")
local Protocol = require("src.net.protocol")
local Config = require("src.net.config")
local Core = require("src.net.server_core")
local Online = require("src.net.online")
local Net = require("src.data.net")
local Horca = require("src.ui.horca_view")

local T = {}

local function eq(a, b, msg)
    if a ~= b then error((msg or "") .. " esperado " .. tostring(b) .. ", obtenido " .. tostring(a), 2) end
end

local function new_queue(wait)
    return Queue.new({ range = 2, step_secs = 5, wait_secs = wait or 20 })
end

-- ---------------------------------------------------------------- cola pura

function T.test_cola_empareja_rachas_cercanas_y_no_lejanas()
    local q = new_queue()
    q:add(1, 1, 3, 0)
    q:add(2, 2, 9, 0)
    eq(#q:match(0), 0, "3 y 9 no están cerca")
    q:add(3, 3, 4, 0)
    local pairs_ = q:match(0)
    eq(#pairs_, 1); eq(pairs_[1].a.key, 1); eq(pairs_[1].b.key, 3, "elige al más cercano")
    eq(q:size(), 1); eq(q:has(2), true); eq(q:has(1), false, "los emparejados salen de la cola")
end

function T.test_cola_la_tolerancia_crece_con_la_espera()
    local q = new_queue()
    q:add(1, 1, 0, 0)
    q:add(2, 2, 5, 0)
    eq(#q:match(4), 0, "diferencia 5, tolerancia 2")
    eq(#q:match(10), 0, "tolerancia 4")
    eq(#q:match(15), 1, "tolerancia 5")
end

function T.test_cola_no_empareja_a_un_jugador_consigo_mismo()
    local q = new_queue()
    q:add(1, 7, 3, 0)
    q:add(2, 7, 3, 0)
    eq(#q:match(100), 0)
    eq(q:add(1, 7, 3, 0), false, "una clave solo una vez")
end

function T.test_cola_ofrece_una_vez_y_seguir_esperando_reinicia_el_aviso()
    local q = new_queue(20)
    q:add(1, 1, 0, 0)
    eq(#q:due_offers(19), 0)
    local due = q:due_offers(20)
    eq(#due, 1); eq(due[1].key, 1); eq(due[1].waited, 20)
    eq(#q:due_offers(21), 0, "se avisa una sola vez")
    eq(q:has(1), true, "la oferta no saca a nadie de la cola")
    eq(q:wait(1, 25), true)
    eq(#q:due_offers(44), 0)
    eq(#q:due_offers(45), 1, "otra espera completa desde que siguió esperando")
    eq(q:wait(99, 0), false)
end

function T.test_cola_quitar()
    local q = new_queue()
    q:add(1, 1, 0, 0)
    eq(q:remove(1), true); eq(q:remove(1), false); eq(q:size(), 0)
end

-- ---------------------------------------------------------------- protocolo y configuración

function T.test_protocolo_de_la_cola()
    for _, msg in ipairs({ { t = "queue_join" }, { t = "queue_cancel" }, { t = "queue_wait" } }) do
        eq(Protocol.decode(assert(Protocol.encode(msg)), "client").t, msg.t)
        eq(Protocol.decode(assert(Protocol.encode(msg)), "server"), nil, "solo el cliente lo envía")
    end
    local m = Protocol.decode(assert(Protocol.encode({ t = "matched", name = "Ana", streak = 4 })), "server")
    eq(m.name, "Ana"); eq(m.streak, 4)
    eq(Protocol.encode({ t = "matched", name = "Ana" }), nil, "falta la racha")
    eq(Protocol.decode("t=queue_join\nx=1", "client"), nil, "campos de más")
end

function T.test_espera_configurable_en_server_cfg()
    eq(Config.defaults().queue_wait_secs, 20, "20 s por defecto")
    eq(Config.parse("queue_wait_secs = 7\n").queue_wait_secs, 7)
    eq(Config.parse("queue_wait_secs = 0\n"), nil, "fuera de rango")
    eq(Config.parse("queue_wait_secs = 301\n"), nil)
end

-- ---------------------------------------------------------------- servidor

local function server(wait)
    local cfg = Config.defaults()
    cfg.max_msgs_per_sec = 100
    if wait then cfg.queue_wait_secs = wait end
    local t = { now = 0, lines = {}, matches = {} }
    t.core = Core.new(cfg, function(x) t.lines[#t.lines + 1] = x end, nil, nil, {
        on_match = function(p) t.matches[#t.matches + 1] = p end,
    })
    -- Un cliente registrado con su mejor racha PvP en el servidor. send(msg) -> respuesta o nil.
    function t.client(id, name, best)
        t.core:connect(id, 0)
        local function send(msg)
            local reply = t.core:receive(id, assert(Protocol.encode(msg)), t.now)
            return reply and Protocol.decode(reply, "server")
        end
        local r = send({ t = "register", name = name })
        eq(r.t, "registered")
        if best then t.core.book.pvp[r.id] = { best = best, wins = 0, losses = 0, seed = -1, streak = 0, lost = false } end
        return send
    end
    -- Mensajes sin petición pendientes, decodificados y por conexión.
    function t.pushed()
        local by = {}
        for _, m in ipairs(t.core:drain()) do
            by[m.id] = by[m.id] or {}
            by[m.id][#by[m.id] + 1] = Protocol.decode(m.text, "server")
        end
        return by
    end
    return t
end

function T.test_servidor_empareja_rachas_cercanas_y_avisa_a_los_dos()
    local s = server()
    local ana, beto = s.client(1, "Ana", 5), s.client(2, "Beto", 6)
    local r = ana({ t = "queue_join" })
    eq(r.t, "queued"); eq(r.waiting, 1)
    eq(next(s.pushed()), nil, "solo uno: nadie a quien avisar")
    r = beto({ t = "queue_join" })
    eq(r.t, "queued")
    local p = s.pushed()
    eq(p[1][1].t, "matched"); eq(p[1][1].name, "Beto"); eq(p[1][1].streak, 6)
    eq(p[2][1].t, "matched"); eq(p[2][1].name, "Ana"); eq(p[2][1].streak, 5)
    eq(#s.matches, 1); eq(s.core.queue:size(), 0, "ambos salen de la cola")
end

function T.test_servidor_no_empareja_rachas_lejanas_hasta_que_la_espera_las_acerca()
    local s = server(1000)
    local ana, beto = s.client(1, "Ana", 0), s.client(2, "Beto", 8)
    ana({ t = "queue_join" }); beto({ t = "queue_join" })
    eq(next(s.pushed()), nil)
    s.core:tick(10); eq(next(s.pushed()), nil, "tolerancia 4")
    s.core:tick(25); eq(next(s.pushed()), nil, "tolerancia 7")
    s.core:tick(30)
    local p = s.pushed()
    eq(p[1][1].t, "matched"); eq(p[2][1].t, "matched")
end

function T.test_servidor_ofrece_la_foto_tras_la_espera_y_no_cambia_solo()
    local s = server() -- 20 s
    local ana = s.client(1, "Ana", 0)
    ana({ t = "queue_join" })
    s.core:tick(19); eq(next(s.pushed()), nil)
    s.core:tick(20)
    local p = s.pushed()
    eq(#p[1], 1); eq(p[1][1].t, "queue_offer"); eq(p[1][1].waited, 20)
    s.core:tick(200)
    eq(next(s.pushed()), nil, "sin respuesta no se repite la oferta ni se le saca de la cola")
    eq(s.core.queue:has(1), true)
    -- Seguir esperando: otra espera completa y de nuevo oferta.
    s.now = 200
    eq(ana({ t = "queue_wait" }).t, "queued")
    s.core:tick(219); eq(next(s.pushed()), nil)
    s.core:tick(220); eq(s.pushed()[1][1].t, "queue_offer")
end

function T.test_servidor_la_espera_sale_de_server_cfg()
    local s = server(3)
    local ana = s.client(1, "Ana", 0)
    ana({ t = "queue_join" })
    s.core:tick(2); eq(next(s.pushed()), nil)
    s.core:tick(3); eq(s.pushed()[1][1].t, "queue_offer")
end

function T.test_servidor_tras_la_oferta_sigue_en_cola_y_empareja_si_llega_alguien()
    local s = server()
    local ana = s.client(1, "Ana", 3)
    ana({ t = "queue_join" })
    s.core:tick(20); s.core:drain()
    s.now = 25
    local beto = s.client(2, "Beto", 3)
    beto({ t = "queue_join" })
    local p = s.pushed()
    eq(p[1][1].t, "matched"); eq(p[1][1].name, "Beto")
end

function T.test_servidor_cancelar_y_desconectar_sacan_de_la_cola()
    local s = server()
    local ana, beto = s.client(1, "Ana", 3), s.client(2, "Beto", 3)
    ana({ t = "queue_join" })
    eq(ana({ t = "queue_cancel" }).t, "queue_left")
    eq(s.core.queue:size(), 0)
    eq(ana({ t = "queue_cancel" }).t, "queue_left", "cancelar sin cola no falla")
    eq(ana({ t = "queue_wait" }).code, "not_queued")
    ana({ t = "queue_join" })
    s.core:disconnect(1)
    eq(s.core.queue:size(), 0)
    beto({ t = "queue_join" })
    s.core:tick(5)
    eq(next(s.pushed()), nil, "Beto no se empareja con un desconectado")
end

function T.test_servidor_exige_identidad_y_una_sola_cola_por_conexion()
    local s = server()
    s.core:connect(9, 0)
    local reply = s.core:receive(9, assert(Protocol.encode({ t = "queue_join" })), 0)
    eq(Protocol.decode(reply, "server").code, "not_logged")
    local ana = s.client(1, "Ana", 3)
    ana({ t = "queue_join" })
    eq(ana({ t = "queue_join" }).code, "queue_busy")
    eq(s.core.queue:size(), 1)
end

-- ---------------------------------------------------------------- cliente

local function online_client()
    local sent, inbox = {}, {}
    local fake = {
        poll = function() local e = inbox; inbox = {}; return e end,
        send = function(_, msg) sent[#sent + 1] = msg.t; return true end,
        close = function() end,
    }
    local o = Online.new({ load = function() return { server = "x:1" } end, save = function() return true end,
        name = function() return nil end, clock = function() return 0 end, connect = function() return fake end })
    o.client, o.status = fake, "online"
    o.player = { id = 1, name = "Ana" }
    local function feed(msg) inbox[#inbox + 1] = { kind = "message", msg = msg }; o:update(0) end
    return o, sent, feed, function() inbox[#inbox + 1] = { kind = "disconnect" }; o:update(0) end
end

function T.test_cliente_busca_ofrece_sigue_y_se_empareja()
    local o, sent, feed = online_client()
    eq(o:live_join(), true); eq(o.live.state, "searching"); eq(sent[1], "queue_join")
    eq(o:live_join(), false, "no se busca dos veces")
    feed({ t = "queued", waiting = 1 }); eq(o.live.waiting, 1)
    feed({ t = "queue_offer", waited = 20 }); eq(o.live.state, "offer")
    eq(o:live_wait(), true); eq(o.live.state, "searching"); eq(sent[2], "queue_wait")
    feed({ t = "queue_offer", waited = 20 })
    feed({ t = "matched", name = "Beto", streak = 4 })
    eq(o.live.state, "matched"); eq(o.live.opponent.name, "Beto")
end

function T.test_cliente_cancelar_avisa_al_servidor_y_limpia()
    local o, sent, feed = online_client()
    o:live_join(); feed({ t = "queue_offer", waited = 20 })
    o:live_cancel()
    eq(o.live, nil); eq(sent[#sent], "queue_cancel")
    feed({ t = "queue_left" }) -- la confirmación no rompe nada
    eq(o.live, nil)
    o:live_join(); feed({ t = "matched", name = "B", streak = 1 })
    local n = #sent
    o:live_cancel()
    eq(#sent, n, "una pareja ya hecha no manda cancelar")
end

function T.test_cliente_sin_identidad_no_busca_y_si_cae_la_conexion_falla_sin_cambiar_a_foto()
    local o, _, _, cut = online_client()
    o.status = "connected"
    eq(o:live_join(), false); eq(o.live, nil)
    o.status = "online"
    o:live_join(); cut()
    eq(o.live.state, "failed"); eq(o.live.code, "lost")
end

-- ---------------------------------------------------------------- pantalla

function T.test_textos_del_panel_de_busqueda()
    local head = Horca.search_text({ state = "searching" }, 7.9)
    eq(head:find("7 s", 1, true) ~= nil, true)
    local h2, sub = Horca.search_text({ state = "offer" })
    eq(h2:find("Nadie", 1, true) ~= nil, true)
    eq(sub:find("sin que lo elijas", 1, true) ~= nil, true, "avisa de que no se cambia sola")
    local h3 = Horca.search_text({ state = "matched", opponent = { name = "Beto", streak = 4 } })
    eq(h3:find("Beto", 1, true) ~= nil, true)
end

function T.test_panel_oferta_de_foto_solo_cambia_si_el_jugador_lo_pide()
    Horca:enter(1)
    Horca.view, Horca.sample_live = "buscar", { state = "offer" }
    Horca:update(1)
    eq(Horca.view, "buscar", "con el tiempo no cambia sola")
    Horca:keypressed("f")
    eq(Horca.view, "sala"); eq(Horca.sample_live, nil)

    Horca.view, Horca.sample_live = "buscar", { state = "offer" }
    Horca:keypressed("return")
    eq(Horca.view, "buscar"); eq(Horca.sample_live.state, "searching", "Intro sigue esperando")
    Horca:keypressed("backspace")
    eq(Horca.view, "sala", "Retroceso cancela la búsqueda")
end

function T.test_buscar_solo_con_conexion_identificada()
    Horca:enter(1)
    eq(Horca:can_search(), false, "sin servidor no hay botón")
    eq(Horca:search(), false)
    eq(Horca.view, "sala")
end

return T
