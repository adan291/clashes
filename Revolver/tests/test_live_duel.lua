-- Spec 011 tarea 12 (R5.2 a R5.4): duelo en directo. El servidor ejecuta el duelo con las reglas de
-- siempre; los clientes envían decisiones y reciben eventos filtrados; carga simultánea y turnos con
-- reloj; al agotarse el reloj el servidor dispara. Todo sin ventana: Live y server_core sin red, y al
-- final dos clientes reales con enet contra un servidor en el mismo proceso.
local Live = require("src.net.live")
local Book = require("src.net.book")
local Core = require("src.net.server_core")
local Config = require("src.net.config")
local Protocol = require("src.net.protocol")
local Server = require("src.net.server")
local Client = require("src.net.client")
local Photos = require("src.photos")
local Run = require("src.rules.run")
local Net = require("src.data.net")

local T = {}

local function eq(a, b, msg)
    if a ~= b then error((msg or "") .. " esperado " .. tostring(b) .. ", obtenido " .. tostring(a), 2) end
end

local function build_line(char, weapon, name)
    local run = Run.new(char, weapon or "revolver", 1, "pvp")
    run:set_profile(name, {})
    return Photos.encode(assert(Photos.check(run:to_data())))
end

-- ---------------------------------------------------------------- Live sin red

local function new_live(char_a, char_b, seed)
    local t = { over = nil, got = { [1] = {}, [2] = {} } }
    t.live = Live.new({ conn = 1, player = 11, name = "Ana", streak = 0 },
        { conn = 2, player = 22, name = "Beto", streak = 0 }, {
            seed = seed or 7, now = 0, build_secs = 15, load_secs = 45, turn_secs = 20,
            check = function(line, log) return Live.check_build(line, log, Book.new()) end,
            on_over = function(r) t.over = r end,
        })
    t.lines = { [1] = build_line(char_a, "revolver", "Ana"), [2] = build_line(char_b, "revolver", "Beto") }
    -- Mensajes nuevos por conexión, con `data` ya leído.
    function t.drain()
        for _, o in ipairs(t.live:drain()) do
            local m = o.msg
            if m.data then m.body = assert(Live.read(m.data)) end
            local list = t.got[o.conn]
            list[#list + 1] = m
        end
    end
    function t.last(conn) return t.got[conn][#t.got[conn]] end
    function t.start(now)
        eq(t.live:build(1, t.lines[1], "", now or 0), true)
        eq(t.live:build(2, t.lines[2], "", now or 0), true)
        t.drain()
    end
    -- Quién es "player" en las reglas: la conexión 1 o la 2.
    function t.player_conn() return t.live.sides.player.conn end
    function t.rival_conn() return t.live.sides.rival.conn end
    return t
end

function T.test_sin_construccion_a_tiempo_se_anula()
    local t = new_live("chico", "tahur")
    eq(t.live:build(1, t.lines[1], "", 1), true)
    t.live:tick(14); eq(t.over, nil)
    t.live:tick(15)
    assert(t.over and t.over.void and t.over.reason == "build", "se anula por falta de construcción")
end

function T.test_construccion_no_valida_se_rechaza()
    local t = new_live("chico", "tahur")
    local ok, code = t.live:build(1, "esto no es una foto", "", 0)
    eq(ok, nil); eq(code, "bad_photo")
    -- Sin registro solo vale la racha 0.
    local run = Run.new("chico", "revolver", 1, "pvp"); run:set_profile("Ana", {})
    local data = run:to_data(); data.streak = 3
    ok, code = t.live:build(1, Photos.encode(assert(Photos.check(data))), "", 0)
    eq(ok, nil); eq(code, "bad_photo")
    -- Cartuchera que no es la del personaje.
    data = run:to_data(); data.streak = 0
    data.load = {}
    data.bandolier.bullets[1] = "dinamita"
    ok, code = t.live:build(1, Photos.encode(assert(Photos.check(data))), "", 0)
    eq(ok, nil); eq(code, "mismatch")
    eq(t.live:build(9, t.lines[1], "", 0), nil, "una conexión ajena no cuenta")
    eq(t.live:build(1, t.lines[1], "", 0), true)
    eq(select(2, t.live:build(1, t.lines[1], "", 0)), "bad_phase", "no se envía dos veces")
end

function T.test_inicio_cada_uno_ve_lo_suyo_y_del_rival_solo_lo_publico()
    local t = new_live("chico", "tahur")
    t.start(2)
    for conn = 1, 2 do
        local m = t.last(conn)
        eq(m.t, "live_start"); eq(m.secs, 45)
        eq(m.body.load_secs, 45); eq(m.body.turn_secs, 20)
        assert(#m.body.you.bandolier > 0 and #m.body.you.load == m.body.you.size, "ve su cartuchera y su carga")
        assert(m.body.foe.load == nil and m.body.foe.bandolier == nil, "no ve la carga ni la cartuchera del rival")
        assert(m.body.foe.hp and m.body.foe.character, "ve su personaje y su salud")
    end
    -- Exactamente uno de los dos empieza.
    assert(t.last(1).body.first ~= t.last(2).body.first)
    eq(t.last(t.player_conn()).body.first, true)
end

function T.test_carga_invalida_se_rechaza_y_la_valida_se_cambia()
    local t = new_live("chico", "chico")
    t.start()
    local bullets = t.last(1).body.you.bandolier
    eq(select(2, t.live:load(1, "no_existe,-,-,-,-,-", 3)), "bad_load", "bala fuera de la cartuchera")
    eq(select(2, t.live:load(1, "-,-,-,-,-,-", 3)), "bad_load", "sin ninguna bala")
    eq(select(2, t.live:load(1, "plomo,plomo,plomo,plomo,plomo,plomo,plomo", 3)), "bad_load", "demasiadas recámaras")
    local many = {}
    for i = 1, 6 do many[i] = bullets[1] end
    eq(select(2, t.live:load(1, table.concat(many, ","), 3)), "bad_load", "más balas de las que tiene")
    eq(t.live:load(1, Live.load_text({ bullets[1], false, false, false, false, false }), 3), true)
    eq(t.live:load(1, Live.load_text({ false, bullets[1], false, false, false, false }), 4), true, "puede cambiarla")
    eq(#t.got[1], 1, "no empieza hasta que los dos cargan")
    eq(t.live.phase, "load")
    eq(t.live:load(2, "", 5), nil, "una carga vacía no vale")
    eq(t.live:load(2, Live.load_text({ bullets[1], false, false, false, false, false }), 5), true)
    t.drain()
    eq(t.live.phase, "turn")
    eq(t.last(1).t, "live_update"); eq(t.last(2).t, "live_update")
    eq(t.live.sides.player.load[2] or t.live.sides.rival.load[2], bullets[1], "usó la última carga enviada")
end

function T.test_la_carga_se_cierra_sola_con_el_reloj()
    local t = new_live("chico", "tahur")
    t.start(0)
    t.live:tick(44.9); eq(t.live.phase, "load")
    t.live:tick(45)
    eq(t.live.phase, "turn", "a los 45 s empieza con la carga de la foto")
    t.drain()
    assert(t.last(1).body.state and t.last(2).body.state)
end

function T.test_cada_lado_ve_el_duelo_desde_si_mismo()
    local t = new_live("chico", "chico")
    t.start(); t.live:tick(45); t.drain()
    local p, r = t.player_conn(), t.rival_conn()
    local mp, mr = t.last(p), t.last(r)
    eq(mp.seq, mr.seq)
    eq(mp.turn, "you"); eq(mr.turn, "foe")
    eq(mp.body.state.you.hp, mr.body.state.foe.hp); eq(mp.body.state.foe.hp, mr.body.state.you.hp)
    -- El primer evento "turn" lo protagoniza quien empieza: siempre "player" en su propia vista de
    -- quien lo ve como suyo, "rival" en la del otro.
    local function turn_who(m)
        for _, ev in ipairs(m.body.events) do if ev.type == "turn" then return ev.who end end
    end
    eq(turn_who(mp), "player"); eq(turn_who(mr), "rival")
    -- Del tambor propio se ve todo; del rival, solo sus recámaras siguientes.
    eq(#mp.body.state.you.slots, 6); eq(mp.body.state.foe.slots, nil)
    eq(#mp.body.state.you.visible, 3); eq(#mr.body.state.you.visible, 2)
    eq(#mp.body.state.foe.visible, 2); eq(#mr.body.state.foe.visible, 2)
    assert(mp.body.state.you.can.fire, "quien empieza puede disparar")
    eq(next(mr.body.state.you.can), nil, "el otro no puede hacer nada aún")
end

function T.test_solo_actua_quien_tiene_el_turno_y_lo_demas_se_rechaza()
    local t = new_live("chico", "chico")
    t.start(); t.live:tick(45); t.drain()
    local p, r = t.player_conn(), t.rival_conn()
    eq(select(2, t.live:act(r, { act = "fire", n = 0, bullets = "" }, 50)), "not_your_turn")
    eq(select(2, t.live:act(p, { act = "baila", n = 0, bullets = "" }, 50)), "bad_act")
    eq(select(2, t.live:act(p, { act = "choose", n = 1, bullets = "" }, 50)), "bad_act", "sin giro que elegir")
    eq(select(2, t.live:act(p, { act = "fire", n = 40, bullets = "" }, 50)), "bad_act", "más recámaras de las que hay")
    eq(select(2, t.live:act(p, { act = "reload", n = 0, bullets = "dinamita" }, 50)), "bad_load")
    eq(t.live:act(p, { act = "fire", n = 0, bullets = "" }, 50), true)
    t.drain()
    eq(select(2, t.live:act(p, { act = "fire", n = 0, bullets = "" }, 51)), "not_your_turn", "ya disparó: turno del rival")
    eq(t.last(r).turn, "you"); eq(t.last(p).turn, "foe")
end

function T.test_el_rival_decide_con_lo_que_las_reglas_le_dan()
    local t = new_live("chico", "chico")
    t.start(); t.live:tick(45); t.drain()
    local p, r = t.player_conn(), t.rival_conn()
    t.live:act(p, { act = "fire", n = 0, bullets = "" }, 50)
    t.drain()
    local d = t.live.duel
    -- Si el duelo no ha terminado, le toca al rival humano.
    if d.phase ~= "rival" then return end
    local can = t.last(r).body.state.you.can
    eq(can.fire, true)
    eq(select(2, t.live:act(r, { act = "choose", n = 1, bullets = "" }, 51)), "bad_act", "el rival no elige giro")
    local hp_before = d.player.hp
    eq(t.live:act(r, { act = "fire", n = 0, bullets = "" }, 52), true)
    t.drain()
    assert(d.phase == "player" or d:is_over())
    assert(d.player.hp <= hp_before)
end

function T.test_la_recarga_del_otro_no_enseña_sus_balas()
    local t = new_live("chico", "chico")
    t.start(); t.live:tick(45); t.drain()
    local p, r = t.player_conn(), t.rival_conn()
    eq(t.live:act(p, { act = "reload", n = 0, bullets = "" }, 50), true)
    t.drain()
    local function reload_of(m)
        for _, ev in ipairs(m.body.events) do if ev.type == "reload" then return ev end end
    end
    local mine, theirs = reload_of(t.last(p)), reload_of(t.last(r))
    assert(mine and mine.bullets and #mine.bullets == 6, "ve su propia recarga")
    assert(theirs and theirs.bullets == nil, "la del otro llega sin el orden de sus balas")
    eq(mine.who, "player"); eq(theirs.who, "rival")
end

function T.test_el_tahur_elige_giro_y_el_otro_no_lo_ve()
    local t = new_live("tahur", "tahur")
    t.start(); t.live:tick(45); t.drain()
    local p, r = t.player_conn(), t.rival_conn()
    local function options(m)
        for _, ev in ipairs(m.body.events) do if ev.type == "spin_options" then return ev end end
    end
    assert(options(t.last(p)), "quien elige ve las dos opciones")
    eq(options(t.last(r)), nil, "el otro no las ve")
    eq(t.last(p).body.state.you.can.choose ~= nil, true)
    eq(t.live:act(p, { act = "choose", n = 2, bullets = "" }, 50), true)
end

function T.test_reloj_agotado_dispara_solo_hasta_el_final()
    local t = new_live("chico", "tahur", 3)
    t.start(); t.live:tick(45); t.drain()
    local now, last_seq = 45, t.last(1).seq
    local fired = 0
    for _ = 1, 600 do
        if t.over then break end
        t.live:tick(now + 19.9)
        eq(t.last(1).seq, last_seq, "antes de los 20 s no pasa nada")
        now = now + 20
        t.live:tick(now)
        t.drain()
        assert(t.last(1).seq > last_seq, "al agotarse el reloj el servidor actúa")
        last_seq = t.last(1).seq
        fired = fired + 1
    end
    assert(t.over and t.over.winner and t.over.loser and not t.over.void, "el duelo termina con ganador")
    assert(fired >= 2)
    local final = t.last(t.over.winner)
    eq(final.turn, "over")
    eq(t.live.phase, "over")
    -- Con el duelo cerrado ya no se acepta nada ni se vuelve a avisar.
    eq(select(2, t.live:act(1, { act = "fire", n = 0, bullets = "" }, now)), "bad_phase")
    local n = #t.got[1]
    t.live:tick(now + 100); t.drain()
    eq(#t.got[1], n)
end

function T.test_el_mismo_duelo_sale_igual_con_la_misma_semilla()
    local function play(seed)
        local t = new_live("chico", "chico", seed)
        t.start(); t.live:tick(45)
        local now = 45
        while not t.over do now = now + 20; t.live:tick(now) end
        t.drain()
        return t.over.winner, #t.got[1], t.live.sides.player.conn
    end
    local w1, n1, p1 = play(11)
    local w2, n2, p2 = play(11)
    eq(w1, w2); eq(n1, n2); eq(p1, p2)
end

function T.test_tiempos_configurables_en_server_cfg()
    local d = Config.defaults()
    eq(d.live_load_secs, 45); eq(d.live_turn_secs, 20); eq(d.live_build_secs, 15)
    local cfg = assert(Config.parse("live_load_secs = 30\nlive_turn_secs = 8\nlive_build_secs = 10\n"))
    eq(cfg.live_load_secs, 30); eq(cfg.live_turn_secs, 8); eq(cfg.live_build_secs, 10)
    eq(Config.parse("live_turn_secs = 1\n"), nil, "fuera de rango")
    eq(Config.parse("live_load_secs = 301\n"), nil)
end

function T.test_protocolo_del_directo()
    local act = Protocol.decode(assert(Protocol.encode({ t = "live_act", act = "fire", n = 2, bullets = "" })), "client")
    eq(act.act, "fire"); eq(act.n, 2)
    eq(Protocol.decode("t=live_act\nact=fire\nn=1", "client"), nil, "falta bullets")
    eq(Protocol.decode("t=live_act\nact=Fire!\nn=1\nbullets=", "client"), nil, "acción mal formada")
    eq(Protocol.decode("t=live_load\nbullets=a;b", "client"), nil, "carácter no permitido")
    for _, t in ipairs({ "live_update", "live_start", "live_over", "live_ack" }) do
        eq(Protocol.decode("t=" .. t, "client"), nil, t .. " solo lo envía el servidor")
    end
    local big = string.rep("x", 5000)
    assert(Protocol.encode({ t = "live_update", seq = 1, secs = 3, turn = "you", data = big }), "una ráfaga larga cabe")
end

-- ---------------------------------------------------------------- servidor sin red

local function server()
    local cfg = Config.defaults()
    cfg.max_msgs_per_sec = 100
    local t = { now = 0, lines = {}, inbox = {}, saved = {} }
    t.core = Core.new(cfg, function(x) t.lines[#t.lines + 1] = x end, nil, nil, {
        live_seed = function() return 5 end,
        save_book = function(a, b, c) t.saved = { a, b, c } return true end,
    })
    function t.client(id, name)
        t.core:connect(id, 0)
        t.inbox[id] = {}
        local function send(msg)
            local reply = t.core:receive(id, assert(Protocol.encode(msg)), t.now)
            local m = reply and Protocol.decode(reply, "server")
            if m then t.inbox[id][#t.inbox[id] + 1] = m end
            t.pump()
            return m
        end
        eq(send({ t = "register", name = name }).t, "registered")
        return send
    end
    function t.pump()
        for _, m in ipairs(t.core:drain()) do
            local msg = assert(Protocol.decode(m.text, "server"))
            if msg.data then msg.body = assert(Live.read(msg.data)) end
            local box = t.inbox[m.id]
            box[#box + 1] = msg
        end
    end
    function t.last(id, kind)
        for i = #t.inbox[id], 1, -1 do
            if not kind or t.inbox[id][i].t == kind then return t.inbox[id][i] end
        end
    end
    return t
end

function T.test_servidor_lleva_el_duelo_de_dos_clientes_hasta_el_final()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    local line1, line2 = build_line("chico", "revolver", "Ana"), build_line("viuda", "revolver", "Beto")
    ana({ t = "queue_join" }); beto({ t = "queue_join" })
    eq(s.last(1, "matched").name, "Beto"); eq(s.last(2, "matched").name, "Ana")
    eq(ana({ t = "queue_join" }).code, "in_duel", "en duelo no se vuelve a la cola")
    eq(ana({ t = "live_act", act = "fire", n = 0, bullets = "" }).code, "bad_phase")
    eq(ana({ t = "live_build", photo = line1, log = "" }).t, "live_ack")
    eq(beto({ t = "live_load", bullets = "" }).code, "bad_phase", "sin construcción no hay carga")
    eq(ana({ t = "live_build", photo = "basura", log = "" }).code, "bad_phase")
    eq(beto({ t = "live_build", photo = line2, log = "" }).t, "live_ack")
    eq(s.last(1, "live_start").secs, 45); eq(s.last(2, "live_start").secs, 45)
    local load1 = s.last(1, "live_start").body.you.load
    eq(ana({ t = "live_load", bullets = Live.load_text(load1) }).t, "live_ack")
    eq(s.last(1, "live_update"), nil, "espera al otro")
    local load2 = s.last(2, "live_start").body.you.load
    eq(beto({ t = "live_load", bullets = Live.load_text(load2) }).t, "live_ack")
    assert(s.last(1, "live_update") and s.last(2, "live_update"), "empieza para los dos")

    -- Los clientes juegan lo que les toca; el reloj nunca interviene.
    local guard = 0
    while not s.last(1, "live_over") and guard < 400 do
        guard = guard + 1
        for id, send in pairs({ [1] = ana, [2] = beto }) do
            local u = s.last(id, "live_update")
            if u.turn == "you" then
                local can = u.body.state.you.can
                send({ t = "live_act", act = can.must_reload and "reload" or "fire", n = 0, bullets = "" })
            end
        end
    end
    local over1, over2 = s.last(1, "live_over"), s.last(2, "live_over")
    assert(over1 and over2, "los dos reciben el fin")
    assert(over1.result ~= over2.result and (over1.result == "won" or over1.result == "lost"))
    eq(over1.reason, "duel")
    -- La ficha cuenta el directo (R5.6) y se guarda.
    local winner = over1.result == "won" and 1 or 2
    local wp = s.core.clients[winner].player
    eq(s.core.book.live[wp].wins, 1)
    assert(s.saved[2] and s.saved[2]:find("live=" .. wp .. " 1 0", 1, true), "se guarda en pvp.txt: " .. tostring(s.saved[2]))
    local again = assert(Book.from_text("", s.saved[2], ""))
    eq(again.live[wp].wins, 1)
    -- Cada cliente recibió la última actualización antes del aviso de fin.
    local box = s.inbox[1]
    eq(box[#box].t, "live_over"); eq(box[#box - 1].t, "live_update"); eq(box[#box - 1].turn, "over")
    -- Y puede volver a la cola.
    eq(s.core.clients[1].live, nil)
    eq(ana({ t = "queue_join" }).t, "queued")
end

function T.test_servidor_anula_si_falta_la_construccion()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    ana({ t = "queue_join" }); beto({ t = "queue_join" })
    eq(ana({ t = "live_build", photo = build_line("chico", "revolver", "Ana"), log = "" }).t, "live_ack")
    s.core:tick(14); s.pump()
    eq(s.last(1, "live_over"), nil)
    s.core:tick(15); s.pump()
    eq(s.last(1, "live_over").result, "void"); eq(s.last(2, "live_over").result, "void")
    eq(s.last(1, "live_over").reason, "build")
    eq(next(s.core.book.live), nil, "un duelo anulado no cuenta")
end

function T.test_servidor_el_reloj_corre_con_tick()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    ana({ t = "queue_join" }); beto({ t = "queue_join" })
    ana({ t = "live_build", photo = build_line("chico", "revolver", "Ana"), log = "" })
    beto({ t = "live_build", photo = build_line("chico", "revolver", "Beto"), log = "" })
    s.core:tick(44.9); s.pump()
    eq(s.last(1, "live_update"), nil)
    s.core:tick(45); s.pump()
    assert(s.last(1, "live_update"), "a los 45 s de la carga empieza con la carga de la foto")
    local seq = s.last(1, "live_update").seq
    s.core:tick(64.9); s.pump()
    eq(s.last(1, "live_update").seq, seq)
    s.core:tick(65); s.pump()
    assert(s.last(1, "live_update").seq > seq, "a los 20 s dispara el servidor")
end

-- ---------------------------------------------------------------- desconexión y abandono (R5.5)

-- Duelo en marcha (turno 1 a los 45 s). Devuelve el servidor y los dos clientes.
local function duel_started()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    s.reg = { s.inbox[1][1], s.inbox[2][1] }
    ana({ t = "queue_join" }); beto({ t = "queue_join" })
    ana({ t = "live_build", photo = build_line("chico", "revolver", "Ana"), log = "" })
    beto({ t = "live_build", photo = build_line("tahur", "revolver", "Beto"), log = "" })
    s.core:tick(45); s.pump()
    assert(s.last(1, "live_update") and s.last(2, "live_update"), "el duelo empieza")
    return s, ana, beto
end

-- Entra una conexión nueva con el login del jugador `reg` (el mensaje `registered` de la prueba).
local function relogin(s, id, reg, now)
    s.inbox[id] = {}
    s.core:connect(id, now)
    s.now = now
    local reply = s.core:receive(id, assert(Protocol.encode({ t = "login", id = reg.id, token = reg.token })), now)
    s.inbox[id][1] = assert(Protocol.decode(reply, "server"))
    s.pump()
    return s.inbox[id]
end

local function kinds(list)
    local out = {}
    for i, m in ipairs(list) do out[i] = m.t end
    return table.concat(out, ",")
end

function T.test_caida_para_el_reloj_y_volver_a_tiempo_reanuda()
    local s = duel_started()
    local seq = s.last(2, "live_update").seq
    local n1 = #s.inbox[1]
    s.core:tick(50); s.core:disconnect(1); s.core:tick(51); s.pump()
    eq(s.last(2).t, "live_away"); eq(s.last(2).secs, 30)
    -- El turno original vencía a los 65 s: con el rival caído el reloj no corre.
    s.core:tick(70); s.pump()
    eq(s.last(2, "live_update").seq, seq, "el servidor no dispara por el caído")
    eq(s.last(2).t, "live_away")
    -- Vuelve a los 20 s con otra conexión: recupera su lado y el reloj sigue donde se paró.
    local box = relogin(s, 3, s.reg[1], 70)
    eq(kinds(box), "welcome,matched,live_update")
    eq(box[2].name, "Beto"); eq(box[3].seq, seq); eq(box[3].secs, 15)
    local state = box[3].body.state
    assert(state.you and state.foe and state.you.slots, "recibe su estado completo")
    eq(s.last(2).t, "live_back")
    eq(#s.inbox[1], n1, "nada sale hacia la conexión caída")
    -- Y el duelo sigue: el que tiene el turno puede jugar con la conexión nueva.
    local mine = box[3].turn == "you" and 3 or 2
    local send = mine == 3 and function(m) return s.core:receive(3, assert(Protocol.encode(m)), 71) end
        or function(m) return s.core:receive(2, assert(Protocol.encode(m)), 71) end
    s.now = 71
    local can = (mine == 3 and box[3] or s.last(2, "live_update")).body.state.you.can
    local act = can.choose and "choose" or (can.must_reload and "reload" or "fire")
    local answer = send({ t = "live_act", act = act, n = can.choose and 1 or 0, bullets = "" })
    assert(answer == nil, "la acción se acepta: " .. tostring(answer))
    s.pump()
    assert(s.last(2, "live_update").seq > seq, "se publica la jugada")
    eq(s.core.clients[3].live, s.core.clients[2].live)
end

function T.test_caida_sin_volver_en_30_s_es_derrota_y_se_le_avisa_al_volver()
    local s = duel_started()
    local n1 = #s.inbox[1]
    s.core:tick(50); s.core:disconnect(1)
    s.core:tick(79); s.pump()
    eq(s.last(2, "live_over"), nil, "a los 29 s aún puede volver")
    s.core:tick(80); s.pump()
    local over = s.last(2, "live_over")
    eq(over.result, "won"); eq(over.reason, "disconnect"); eq(over.wins, 1)
    eq(s.core.clients[2].live, nil); eq(#s.core.lives, 0)
    eq(#s.inbox[1], n1, "nada sale hacia la conexión caída")
    local p1, p2 = s.reg[1].id, s.reg[2].id
    eq(s.core.book.live[p2].wins, 1); eq(s.core.book.live[p1].losses, 1)
    assert(s.saved[2]:find("live=" .. p1 .. " 0 1", 1, true), "la derrota se guarda")
    -- Al volver, recibe el resultado en vez de un duelo.
    local box = relogin(s, 3, s.reg[1], 120)
    eq(kinds(box), "welcome,live_over")
    eq(box[2].result, "lost"); eq(box[2].reason, "disconnect")
    eq(s.core.clients[3].live, nil)
    eq(#s.core.lives, 0)
    local again = relogin(s, 4, s.reg[1], 121)
    eq(kinds(again), "welcome", "el aviso se da una sola vez")
end

function T.test_el_plazo_de_vuelta_se_configura()
    eq(Config.defaults().live_reconnect_secs, 30)
    eq(assert(Config.parse("live_reconnect_secs = 5\n")).live_reconnect_secs, 5)
    eq(Config.parse("live_reconnect_secs = 0\n"), nil, "fuera de rango")
    local cfg = Config.defaults(); cfg.max_msgs_per_sec = 100; cfg.live_reconnect_secs = 5
    local s = { lines = {} }
    s.core = Core.new(cfg, function() end, nil, nil, { live_seed = function() return 5 end,
        save_book = function() return true end })
    eq(s.core.cfg.live_reconnect_secs, 5)
end

function T.test_caida_durante_la_carga_y_vuelta_reenvia_la_carga()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    local reg = s.inbox[1][1]
    ana({ t = "queue_join" }); beto({ t = "queue_join" })
    ana({ t = "live_build", photo = build_line("chico", "revolver", "Ana"), log = "" })
    beto({ t = "live_build", photo = build_line("tahur", "revolver", "Beto"), log = "" })
    s.core:tick(10); s.core:disconnect(1); s.core:tick(20)
    local box = relogin(s, 3, reg, 20)
    eq(kinds(box), "welcome,matched,live_start")
    eq(box[3].secs, 35, "la carga conserva su tiempo restante (45 s menos los 10 usados)")
    assert(#box[3].body.you.load == box[3].body.you.size, "recibe su carga")
end

function T.test_abandonar_es_derrota_y_el_otro_gana()
    local s, ana, beto = duel_started()
    local r = ana({ t = "live_leave" })
    eq(r, nil, "la respuesta sale por el aviso de fin")
    eq(s.last(1, "live_over").result, "lost"); eq(s.last(1, "live_over").reason, "abandon")
    eq(s.last(2, "live_over").result, "won"); eq(s.last(2, "live_over").reason, "abandon")
    eq(s.core.book.live[s.reg[1].id].losses, 1); eq(s.core.book.live[s.reg[2].id].wins, 1)
    eq(s.core.clients[1].live, nil)
    eq(ana({ t = "live_leave" }).code, "no_duel", "sin duelo no hay nada que abandonar")
    eq(beto({ t = "queue_join" }).t, "queued")
end

function T.test_abandonar_antes_de_empezar_tambien_es_derrota()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    ana({ t = "queue_join" }); beto({ t = "queue_join" })
    ana({ t = "live_build", photo = build_line("chico", "revolver", "Ana"), log = "" })
    beto({ t = "live_leave" })
    eq(s.last(2, "live_over").result, "lost"); eq(s.last(1, "live_over").result, "won")
end

function T.test_si_se_caen_los_dos_el_duelo_se_anula_sin_contar()
    local s = duel_started()
    s.core:tick(50); s.core:disconnect(1)
    s.core:tick(55); s.core:disconnect(2)
    s.core:tick(80); s.pump()
    eq(#s.core.lives, 0)
    eq(next(s.core.book.live), nil, "un duelo anulado no cuenta")
    local box = relogin(s, 3, s.reg[2], 90)
    eq(kinds(box), "welcome,live_over"); eq(box[2].result, "void"); eq(box[2].reason, "disconnect")
end

function T.test_otro_que_toma_el_numero_de_conexion_de_un_caido_no_entra_en_su_duelo()
    local s = duel_started()
    s.core:tick(50); s.core:disconnect(1)
    s.inbox[1] = {}
    s.core:connect(1, 55) -- enet reutiliza el número
    s.now = 55
    local reply = s.core:receive(1, assert(Protocol.encode({ t = "live_act", act = "fire", n = 0, bullets = "" })), 55)
    eq(Protocol.decode(reply, "server").code, "no_duel")
    s.core:tick(80); s.pump()
    eq(#s.inbox[1], 0, "ni el aviso de fin llega al intruso")
    eq(s.last(2, "live_over").result, "won")
end

function T.test_protocolo_de_desconexion()
    assert(Protocol.decode(assert(Protocol.encode({ t = "live_leave" })), "client"))
    eq(Protocol.decode("t=live_away\nsecs=30", "client"), nil, "solo lo envía el servidor")
    eq(Protocol.decode("t=live_back", "client"), nil)
    eq(Protocol.decode(assert(Protocol.encode({ t = "live_away", secs = 30 })), "server").secs, 30)
    assert(Protocol.decode(assert(Protocol.encode({ t = "live_back" })), "server"))
end

-- ---------------------------------------------------------------- dos clientes con enet

local function memory_store()
    local files = {}
    return {
        read = function(name) return files[name] end,
        write = function(name, text) files[name] = text return true end,
        remove = function(name) files[name] = nil end,
        files = files,
    }
end

local function pump(clients, done, tries)
    for _ = 1, tries or 800 do
        Server.update()
        for _, c in ipairs(clients) do
            for _, ev in ipairs(c:poll()) do c.inbox[#c.inbox + 1] = ev end
        end
        if done() then return true end
        love.timer.sleep(0.003)
    end
    return false
end

local function find(c, kind, from)
    for i = #c.inbox, from or 1, -1 do
        local ev = c.inbox[i]
        if ev.kind == "message" and ev.msg.t == kind then return ev.msg, i end
    end
end

function T.test_dos_clientes_sin_ventana_juegan_un_duelo_con_reloj()
    local cfg = Config.defaults()
    cfg.port = 0
    cfg.max_msgs_per_sec = 100
    cfg.live_turn_secs = 2
    local store = memory_store()
    local address = Server.start(cfg, function() end, love.timer.getTime, store)
    local a, b = Client.connect(address), Client.connect(address)
    a.inbox, b.inbox = {}, {}
    local ok, err = pcall(function()
        assert(pump({ a, b }, function() return a.connected and b.connected end), "no conectan")
        a:send({ t = "register", name = "Ana" }); b:send({ t = "register", name = "Beto" })
        assert(pump({ a, b }, function() return find(a, "registered") and find(b, "registered") end), "sin registro")
        a:send({ t = "queue_join" }); b:send({ t = "queue_join" })
        assert(pump({ a, b }, function() return find(a, "matched") and find(b, "matched") end), "sin pareja")
        a:send({ t = "live_build", photo = build_line("chico", "revolver", "Ana"), log = "" })
        b:send({ t = "live_build", photo = build_line("tahur", "revolver", "Beto"), log = "" })
        assert(pump({ a, b }, function() return find(a, "live_start") and find(b, "live_start") end), "sin inicio")
        for _, c in ipairs({ a, b }) do
            local body = assert(Live.read(find(c, "live_start").data))
            c:send({ t = "live_load", bullets = Live.load_text(body.you.load) })
        end
        assert(pump({ a, b }, function() return find(a, "live_update") and find(b, "live_update") end), "sin duelo")

        -- Nadie actúa: a los 2 s el servidor dispara por quien tenga el turno.
        local first = find(a, "live_update")
        assert(pump({ a, b }, function()
            local u = find(a, "live_update")
            return u and u.seq > first.seq
        end, 1500), "el reloj no disparó")

        -- Después juegan los dos clientes, cada uno con sus decisiones, hasta el final.
        local guard = 0
        while not (find(a, "live_over") and find(b, "live_over")) and guard < 300 do
            guard = guard + 1
            for _, c in ipairs({ a, b }) do
                local u = find(c, "live_update")
                if u and u.turn == "you" and u.seq ~= c.answered then
                    c.answered = u.seq
                    local state = assert(Live.read(u.data)).state
                    c:send({ t = "live_act", act = state.you.can.must_reload and "reload" or "fire", n = 0, bullets = "" })
                end
            end
            pump({ a, b }, function() return find(a, "live_over") and find(b, "live_over") end, 30)
        end
        local oa, ob = find(a, "live_over"), find(b, "live_over")
        assert(oa and ob, "no terminó")
        assert(oa.result ~= ob.result, "uno gana y el otro pierde")
        assert(store.files["pvp.txt"]:find("live=", 1, true), "el servidor guardó el resultado del directo")
    end)
    a:close(); b:close()
    Server.stop()
    if not ok then error(err, 0) end
end

function T.test_cortar_un_cliente_real_da_la_derrota_pasado_el_plazo()
    local cfg = Config.defaults()
    cfg.port = 0
    cfg.max_msgs_per_sec = 100
    cfg.live_reconnect_secs = 1
    local store = memory_store()
    local address = Server.start(cfg, function() end, love.timer.getTime, store)
    local a, b = Client.connect(address), Client.connect(address)
    a.inbox, b.inbox = {}, {}
    local ok, err = pcall(function()
        assert(pump({ a, b }, function() return a.connected and b.connected end), "no conectan")
        a:send({ t = "register", name = "Ana" }); b:send({ t = "register", name = "Beto" })
        assert(pump({ a, b }, function() return find(a, "registered") and find(b, "registered") end), "sin registro")
        a:send({ t = "queue_join" }); b:send({ t = "queue_join" })
        assert(pump({ a, b }, function() return find(a, "matched") and find(b, "matched") end), "sin pareja")
        a:send({ t = "live_build", photo = build_line("chico", "revolver", "Ana"), log = "" })
        b:send({ t = "live_build", photo = build_line("tahur", "revolver", "Beto"), log = "" })
        assert(pump({ a, b }, function() return find(a, "live_start") and find(b, "live_start") end), "sin inicio")
        -- Ana corta la conexión sin avisar.
        a:close()
        assert(pump({ b }, function() return find(b, "live_away") end, 1500), "Beto no recibe el aviso de caída")
        assert(not find(b, "live_over"), "aún está dentro del plazo")
        assert(pump({ b }, function() return find(b, "live_over") end, 2500), "no llega la derrota por desconexión")
        local over = find(b, "live_over")
        eq(over.result, "won"); eq(over.reason, "disconnect"); eq(over.wins, 1)
        assert(store.files["pvp.txt"]:find("live=", 1, true), "el servidor guardó el resultado")
    end)
    a:close(); b:close()
    Server.stop()
    if not ok then error(err, 0) end
end

return T
