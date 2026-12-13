-- Spec 011 tarea 8 (R4.4, R4.5, R4.6): tabla semanal con reinicio el lunes 00:00 UTC y desafío del
-- día con la fecha y el control del servidor. Se prueba sin red: el libro, el servidor
-- (server_core), el cliente (photos_online con una conexión de mentira) y las pantallas.
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Replay = require("src.rules.replay")
local Daily = require("src.rules.daily")
local Weapons = require("src.data.weapons")
local Townsfolk = require("src.data.townsfolk")
local PhotosOnline = require("src.photos_online")
local Protocol = require("src.net.protocol")
local Codec = require("src.net.codec")
local Config = require("src.net.config")
local Core = require("src.net.server_core")
local Book = require("src.net.book")
local Net = require("src.data.net")
local BoardView = require("src.ui.board_view")
local Select = require("src.ui.select")

local T = {}

local function eq(a, b, msg)
    if a ~= b then error((msg or "") .. " esperado " .. tostring(b) .. ", obtenido " .. tostring(a), 2) end
end

local NOW = 1700000000                 -- martes 14-11-2023 22:13:20 UTC
local MONDAY = 1699833600              -- lunes 13-11-2023 00:00 UTC
local WEEK = 7 * 86400
local TODAY = 20231114

-- ---------------------------------------------------------------- libro: semana y desafío

function T.test_semana_empieza_el_lunes_a_las_00_utc()
    eq(Book.week_start(NOW), MONDAY)
    eq(Book.week_start(MONDAY), MONDAY, "el lunes a las 00:00 ya es la semana nueva")
    eq(Book.week_start(MONDAY - 1), MONDAY - WEEK, "el domingo 23:59:59 es la anterior")
    eq(Book.week_start(MONDAY + WEEK - 1), MONDAY)
    eq(Book.week_start(MONDAY + WEEK), MONDAY + WEEK)
end

function T.test_tabla_semanal_se_reinicia_y_ordena()
    local b = Book.new()
    local names = { [1] = "Ana", [2] = "Beto", [3] = "Cleo" }
    local function name(id) return names[id] end
    b:weekly_record(1, 4, MONDAY + 100)
    b:weekly_record(2, 6, MONDAY + 200)
    b:weekly_record(3, 4, MONDAY + 50)   -- empata con Ana y llegó antes
    b:weekly_record(2, 3, MONDAY + 300)  -- una racha peor no baja la mejor
    local t = b:weekly_board(NOW, 1, name, 10)
    eq(t.total, 3); eq(t.rank, 3, "Ana, tercera: empata con Cleo y llegó después"); eq(t.mine, 4)
    eq(t.top[1].name, "Beto"); eq(t.top[1].streak, 6); eq(t.top[2].name, "Cleo"); eq(t.top[3].name, "Ana")
    eq(b:weekly_board(NOW, 99, name, 10).rank, 0, "quien no puntuó no tiene puesto")
    -- La semana siguiente la tabla está vacía aunque no haya llegado ningún resultado.
    eq(b:weekly_board(MONDAY + WEEK, 1, name, 10).total, 0)
    -- Y el primer resultado de la semana nueva borra la vieja.
    b:weekly_record(1, 2, MONDAY + WEEK + 5)
    eq(b:weekly_board(MONDAY + WEEK + 10, 1, name, 10).total, 1)
    eq(b:weekly_board(NOW, 1, name, 10).total, 0, "la semana pasada ya no se guarda")
end

function T.test_tabla_ensena_solo_los_10_primeros_y_tu_puesto()
    local b = Book.new()
    for id = 1, 14 do b:weekly_record(id, 20 - id, MONDAY + id) end
    local t = b:weekly_board(NOW, 13, function(id) return "J" .. id end, Net.board_size)
    eq(#t.top, 10); eq(t.top[10].name, "J10"); eq(t.rank, 13); eq(t.mine, 7); eq(t.total, 14)
end

function T.test_libro_guarda_y_lee_la_tabla_y_el_desafio()
    local b = Book.new()
    b:weekly_record(7, 5, NOW)
    b:daily_start(TODAY, 7, NOW, 3)
    b:daily_finish(TODAY, 7, 9, NOW + 5, 3)
    b:daily_start(TODAY, 8, NOW, 3)
    local text = b:board_text()
    local back = assert(Book.from_text(nil, nil, text))
    eq(back:board_text(), text)
    eq(back:weekly_board(NOW, 7, function() return "x" end, 10).mine, 5)
    eq(back:daily_entry(TODAY, 7).streak, 9); eq(back:daily_entry(TODAY, 7).done, 1)
    eq(back:daily_entry(TODAY, 8).done, 0)
    for _, bad in ipairs({ "version=2\n", "version=1\nwk=1 2\n", "version=1\nday=1 2 3 4\n", "wk=1 2 3\n",
        "version=1\nwk=1 99999999999999 3\n", "version=1\nbasura\n" }) do
        eq(Book.from_text(nil, nil, bad), nil, "se aceptó: " .. bad)
    end
end

function T.test_desafio_un_intento_y_olvida_fechas_viejas()
    local b = Book.new()
    eq(b:daily_start(TODAY, 1, NOW, 3), true)
    eq(b:daily_start(TODAY, 1, NOW, 3), nil, "un intento por jugador y fecha")
    eq(b:daily_finish(TODAY, 1, 4, NOW, 3), true)
    eq(b:daily_finish(TODAY, 1, 9, NOW, 3), nil, "terminado no se pisa")
    eq(b:daily_entry(TODAY, 1).streak, 4)
    eq(b:daily_board(TODAY, 1, function() return "a" end, 10).total, 1)
    b:daily_start(TODAY + 1, 2, NOW, 3); b:daily_start(TODAY + 2, 2, NOW, 3); b:daily_start(TODAY + 3, 2, NOW, 3)
    eq(b:daily_entry(TODAY, 1), nil, "la fecha más vieja se olvida")
end

-- ---------------------------------------------------------------- servidor sin red

local function server()
    local cfg = Config.defaults()
    cfg.max_msgs_per_sec = 100
    local t = { now = NOW, lines = {}, saved = {} }
    t.core = Core.new(cfg, function(x) t.lines[#t.lines + 1] = x end, nil, nil, {
        wall = function() return t.now end,
        save_book = function(photos, pvp, board)
            t.saved.photos, t.saved.pvp, t.saved.board = photos, pvp, board
            return true
        end,
    })
    function t.client(id, name)
        t.core:connect(id, 0)
        local function send(msg)
            local reply = t.core:receive(id, assert(Protocol.encode(msg)), 0)
            return reply and Protocol.decode(reply, "server")
        end
        if name then eq(send({ t = "register", name = name }).t, "registered") end
        return send
    end
    return t
end

-- Racha PvP del bot, con victorias y derrota.
local function pvp_run(seed)
    local _, run = Bot.play_run("chico", seed, false, Weapons.default, Townsfolk, 8)
    return run
end

local function pvp_with_wins()
    for seed = 1, 60 do
        local run = pvp_run(seed)
        if run.streak >= 1 and run.result == "lost" then return run end
    end
    error("no hay racha PvP con victorias")
end

local function result_msg(run)
    return { t = "result_put", streak = run.streak, log = assert(Codec.encode(Replay.log(run))) }
end

function T.test_servidor_tabla_semanal_con_tu_puesto()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    eq(s.client(3)({ t = "board_get" }).code, "not_logged")
    local empty = ana({ t = "board_get" })
    eq(empty.t, "board"); eq(empty.total, 0); eq(empty.rank, 0); eq(empty.list, "")
    eq(empty.week, 20231113, "lunes de la semana en la fecha del servidor")

    local run = pvp_with_wins()
    eq(ana(result_msg(run)).t, "result_ok")
    local t = ana({ t = "board_get" })
    eq(t.rank, 1); eq(t.mine, run.streak); eq(t.total, 1)
    eq(PhotosOnline.parse_list(t.list)[1].name, "Ana")
    eq(PhotosOnline.parse_list(t.list)[1].streak, run.streak)
    eq(beto({ t = "board_get" }).rank, 0, "Beto aún no tiene puesto")
    assert(s.saved.board:find("wk=", 1, true), "la tabla se guarda en disco")

    -- El lunes siguiente a las 00:00 UTC la tabla vuelve a empezar.
    s.now = MONDAY + WEEK - 1
    eq(ana({ t = "board_get" }).total, 1)
    s.now = MONDAY + WEEK
    local fresh = ana({ t = "board_get" })
    eq(fresh.total, 0); eq(fresh.week, 20231120)
end

-- Una racha del desafío del día jugada por el bot hasta perder.
local function daily_run(seed)
    local d = Daily.from_seed(seed)
    local run = Run.new(d.character, d.weapon, seed, "daily")
    for _ = 1, 80 do
        if run.phase == "over" then return run end
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase ~= "over" then
            Bot.pass_event(run)
            Bot.choose_reward(run)
        end
    end
    error("la racha del desafío no termina")
end

local function put_msg(run)
    return { t = "daily_put", log = assert(Codec.encode(Replay.log(run))) }
end

function T.test_servidor_desafio_fecha_y_un_intento_por_jugador()
    local s = server()
    local ana, beto = s.client(1, "Ana"), s.client(2, "Beto")
    local info = ana({ t = "daily_get" })
    eq(info.t, "daily"); eq(info.date, TODAY); eq(info.state, 0)

    eq(ana({ t = "daily_start", date = TODAY - 1 }).code, "daily_date", "solo la fecha del servidor")
    eq(ana({ t = "daily_start", date = TODAY }).t, "daily_ok")
    eq(ana({ t = "daily_get" }).state, 1)
    eq(ana({ t = "daily_start", date = TODAY }).code, "daily_used", "un intento por día")
    eq(beto({ t = "daily_start", date = TODAY }).t, "daily_ok", "cada jugador tiene el suyo")

    local run = daily_run(TODAY)
    local done = ana(put_msg(run))
    eq(done.t, "daily_done"); eq(done.streak, run.streak); eq(done.rank, 1)
    eq(ana(put_msg(run)).code, "daily_used", "el resultado se apunta una vez")
    local after = ana({ t = "daily_get" })
    eq(after.state, 2); eq(after.mine, run.streak); eq(after.rank, 1); eq(after.total, 1)
    eq(PhotosOnline.parse_list(after.list)[1].name, "Ana")
    eq(ana({ t = "daily_start", date = TODAY }).code, "daily_used")
    assert(s.saved.board:find("day=" .. TODAY, 1, true))

    -- Beto, que empezó pero no ha terminado, no sale en la tabla.
    eq(beto({ t = "daily_get" }).total, 1)
    -- Al día siguiente hay intento nuevo y la tabla del día empieza vacía.
    s.now = NOW + 86400
    local next_day = ana({ t = "daily_get" })
    eq(next_day.date, TODAY + 1); eq(next_day.state, 0); eq(next_day.total, 0)
end

function T.test_servidor_desafio_rechaza_registros_dudosos()
    local s = server()
    local ana = s.client(1, "Ana")
    local run = daily_run(TODAY)
    -- Fecha vieja (más de un día).
    eq(ana(put_msg(daily_run(TODAY - 3))).code, "daily_date")
    -- Otro modo.
    eq(ana(result_msg(pvp_with_wins())).t, "result_ok")
    eq(ana({ t = "daily_put", log = assert(Codec.encode(Replay.log(pvp_with_wins()))) }).code, "bad_log")
    -- Personaje que no es el de la fecha.
    local log = Replay.log(run)
    log.start.character = log.start.character == "chico" and "tahur" or "chico"
    eq(ana({ t = "daily_put", log = assert(Codec.encode(log)) }).code, "mismatch")
    -- Racha sin terminar: no vale (abandonar a medias no cuenta como resultado).
    local d = Daily.from_seed(TODAY)
    local half = Run.new(d.character, d.weapon, TODAY, "daily")
    Bot.load_and_spin(half)
    Bot.play_duel(half.duel)
    half:finish_duel()
    if half.phase ~= "over" then
        eq(ana(put_msg(half)).code, "mismatch")
    end
    -- Registro de otra versión.
    local old = Replay.log(run)
    old.rules_version = old.rules_version + 1
    eq(ana({ t = "daily_put", log = assert(Codec.encode(old)) }).code, "bad_version")
    -- Nada de lo anterior gastó el intento.
    eq(ana({ t = "daily_get" }).state, 0)
    eq(ana(put_msg(run)).t, "daily_done")
end

function T.test_desafio_de_ayer_vale_pasada_la_medianoche()
    local s = server()
    local ana = s.client(1, "Ana")
    local run = daily_run(TODAY)
    s.now = NOW + 86400 -- una racha larga cruzó la medianoche UTC
    eq(ana(put_msg(run)).t, "daily_done")
end

function T.test_protocolo_de_las_tablas()
    eq(Protocol.decode("t=board_get", "client").t, "board_get")
    eq(Protocol.decode("t=board\nweek=1\nrank=1\nmine=1\ntotal=1\nlist=", "client"), nil, "es del servidor")
    eq(Protocol.decode("t=daily_start\ndate=-3", "client"), nil)
    eq(Protocol.decode("t=daily_start\ndate=abc", "client"), nil)
    eq(Protocol.decode("t=daily_put", "client"), nil, "falta el registro")
    assert(Protocol.encode({ t = "board", week = 1, rank = 0, mine = 0, total = 0, list = "" }))
end

-- ---------------------------------------------------------------- cliente

local function fake_online()
    local o = { status = "offline", sent = {} }
    function o:send(msg)
        if self.status ~= "online" then return false end
        assert(Protocol.encode(msg))
        self.sent[#self.sent + 1] = msg
        return true
    end
    return o
end

function T.test_cliente_pide_las_tablas_sin_duplicar_y_las_guarda()
    local online = fake_online()
    local po = PhotosOnline.new(online, function() return 0 end)
    eq(po:ask("board"), false, "sin conexión no pide nada")
    eq(po:board(), nil)
    online.status = "online"
    eq(po:ask("board"), true)
    eq(po:ask("board"), false, "ya hay una petición en vuelo")
    eq(online.sent[1].t, "board_get")
    assert(po:on_message({ t = "board", week = 20231113, rank = 12, mine = 3, total = 20, list = "9 Ana\n7 Beto Pérez" }))
    local b = po:board()
    eq(b.rank, 12); eq(#b.list, 2); eq(b.list[2].name, "Beto Pérez"); eq(b.list[2].streak, 7)
    eq(po:ask("board"), false, "ya está guardada")
    eq(po:ask("board", true), true, "forzar la renueva")
    eq(po:board(), nil)
    online.status = "lost"
    eq(po:board(), nil, "sin conexión no se enseña la tabla vieja")
end

function T.test_cliente_desafio_empieza_y_termina_en_el_servidor()
    local online = fake_online()
    online.status = "online"
    local po = PhotosOnline.new(online, function() return 0 end)
    eq(po:daily_start(TODAY), true)
    eq(online.sent[1].t, "daily_start"); eq(online.sent[1].date, TODAY)
    assert(po:on_message({ t = "daily_ok", date = TODAY }))
    eq(po:report_daily(pvp_run(5)), false, "solo el modo del desafío")
    local run = daily_run(TODAY)
    eq(po:report_daily(run), true)
    eq(online.sent[2].t, "daily_put")
    assert(po:on_message({ t = "daily_done", streak = run.streak, rank = 2 }))
    eq(po.daily_result.rank, 2)
    -- Un rechazo no rompe nada y se cuenta.
    po:report_daily(run)
    assert(po:on_message({ t = "err", code = "daily_used" }, nil))
    eq(po.last_error, "daily_used")
    -- Sin conexión, el envío espera.
    online.status = "lost"
    po:report_daily(run)
    eq(#po.queue, 1)
end

-- ---------------------------------------------------------------- pantallas

-- Cambia por un momento lo que la pantalla del desafío sabe del servidor.
local function with_server(info, fn)
    local connected, daily, ask = PhotosOnline.connected, PhotosOnline.daily, PhotosOnline.ask
    PhotosOnline.connected = function() return info ~= false end
    PhotosOnline.daily = function() return info or nil end
    PhotosOnline.ask = function() return false end
    local ok, err = pcall(fn)
    PhotosOnline.connected, PhotosOnline.daily, PhotosOnline.ask = connected, daily, ask
    if not ok then error(err, 0) end
end

function T.test_pantalla_del_desafio_usa_la_fecha_y_el_intento_del_servidor()
    -- Sin servidor: la fecha local de siempre y el intento es suyo (R4.6).
    with_server(false, function()
        Select:enter(1, nil, "daily")
        eq(Select.today()[1], Select.daily.date[1])
        eq(Select.daily_waiting, false)
    end)
    -- Con servidor que no ha contestado: espera.
    with_server(nil, function()
        PhotosOnline.connected = function() return true end
        Select:enter(1, nil, "daily")
        eq(Select.daily_waiting, true)
        Select:start_daily()
        eq(Select.msg, "Consultando al servidor...")
    end)
    -- Con la respuesta: manda la fecha del servidor y el intento gastado allí.
    with_server({ date = TODAY, state = 2, mine = 5, rank = 1, total = 1, list = {} }, function()
        Select:enter(1, nil, "daily")
        eq(Select.daily.seed, TODAY); eq(Select.daily_open, false); eq(Select.daily_waiting, false)
        assert(Select:daily_done_line():find("racha de 5 duelos", 1, true), Select:daily_done_line())
    end)
    with_server({ date = TODAY, state = 1, mine = 0, rank = 0, total = 0, list = {} }, function()
        Select:enter(1, nil, "daily")
        eq(Select.daily_open, false)
        assert(Select:daily_done_line():find("a medias", 1, true))
    end)
    with_server({ date = TODAY, state = 0, mine = 0, rank = 0, total = 0, list = {} }, function()
        Select:enter(1, nil, "daily")
        eq(Select.daily_open, true, "sin intento gastado se puede jugar")
        eq(Select:daily_done_line(), nil)
    end)
    -- Con fecha fijada (pruebas), el servidor no cambia nada.
    with_server({ date = TODAY, state = 2, mine = 5, rank = 1, total = 1, list = {} }, function()
        Select:enter(1, nil, "daily", { date = { 2030, 1, 2 } })
        eq(Select.daily.seed, 20300102)
    end)
end

function T.test_pantalla_de_la_tabla_dice_la_verdad_sin_conexion()
    local sample = {
        week = { week = 20231113, rank = 14, mine = 3, total = 21, list = { { rank = 1, name = "Ana", streak = 9 } } },
        day = { date = TODAY, state = 2, rank = 0, mine = 0, total = 0, list = {} },
    }
    BoardView:enter(1, "week", "horca", nil, sample)
    eq(BoardView:notice(), nil)
    eq(BoardView.mine_line(sample.week), "Tu puesto: 14 de 21 (racha 3)")
    eq(BoardView.mine_line(sample.day), "Aún no estás en esta tabla.")
    eq(BoardView.date_text(20231113), "13/11/2023")
    BoardView:keypressed("d")
    eq(BoardView.tab, "day")
    eq(BoardView:notice(), "Nadie ha terminado el desafío de hoy.")
    BoardView:keypressed("tab")
    eq(BoardView.tab, "week")
    -- Sin datos de ejemplo y sin servidor (como en las pruebas): lo dice y no inventa nada.
    BoardView:enter(1, "week", "horca")
    assert(BoardView:notice():find("Sin conexión", 1, true))
    eq(BoardView:data(), nil)
end

return T
