-- Spec 011 tarea 7 (R4.1 a R4.3, R4.6, R4.7): fotos y resultados con el servidor. El servidor repite
-- la partida: se prueban fotos válidas, alteradas y de otra versión, sin red (server_core) y la
-- interfaz del cliente (photos_online) con una conexión de mentira que cae y vuelve.
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Replay = require("src.rules.replay")
local Weapons = require("src.data.weapons")
local Townsfolk = require("src.data.townsfolk")
local Photos = require("src.photos")
local PhotosOnline = require("src.photos_online")
local Protocol = require("src.net.protocol")
local Codec = require("src.net.codec")
local Config = require("src.net.config")
local Core = require("src.net.server_core")
local Book = require("src.net.book")
local Versions = require("src.data.versions")
local Net = require("src.data.net")

local T = {}

local function eq(a, b, msg)
    if a ~= b then error((msg or "") .. " esperado " .. tostring(b) .. ", obtenido " .. tostring(a), 2) end
end

local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end

local NOW = 1700000000 -- martes 14-11-2023 UTC

-- Servidor sin red con un jugador registrado. Devuelve el servidor, `send` y la lista del registro.
local function server()
    local cfg = Config.defaults()
    cfg.max_msgs_per_sec = 100
    local lines, saved = {}, { n = 0 }
    local core = Core.new(cfg, function(t) lines[#lines + 1] = t end, nil, nil, {
        wall = function() return NOW end,
        save_book = function(photos, pvp) saved.n = saved.n + 1; saved.photos, saved.pvp = photos, pvp; return true end,
    })
    core:connect(1, 0)
    local function send(msg)
        local text = assert(Protocol.encode(msg))
        local reply = core:receive(1, text, 0)
        return reply and Protocol.decode(reply, "server")
    end
    return core, send, lines, saved
end

local function login(send, name)
    local r = send({ t = "register", name = name or "Billy" })
    eq(r.t, "registered")
    return r
end

-- Una partida de El Chico que gana el duelo 1: devuelve la partida con nombre y aspectos puestos.
local function won_run(mode)
    for seed = 1, 80 do
        local run = Run.new("chico", Weapons.default, seed, mode)
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.duel.winner == "player" then
            run:set_profile("Billy", { hat = "hat_bombin" })
            return run
        end
    end
    error("ningún duelo ganado")
end

-- El mensaje de subida de una foto, con las alteraciones que se pidan.
local function upload(run, alter)
    local photo, log = run:to_data(), Replay.log(run)
    if alter then alter(photo, log) end
    local p = Photos.check(photo)
    local line = p and Photos.encode(p) or "basura"
    return { t = "photo_put", photo = line, log = assert(Codec.encode(log)) }
end

-- ---------------------------------------------------------------- codec y protocolo

function T.test_codec_ida_y_vuelta_y_rechazos()
    local v = { a = 1, [1] = "x\ny", [3] = false, deep = { { true, "ñ" } }, neg = -5 }
    local text = assert(Codec.encode(v))
    local back = assert(Codec.decode(text))
    eq(back.a, 1); eq(back[1], "x\ny"); eq(back[3], false); eq(back.deep[1][2], "ñ"); eq(back.neg, -5)
    eq(Codec.encode(v), text, "mismo dato, mismo texto")
    for _, bad in ipairs({ "", "{", "{}x", "i1;", "{s1:ai1;", "{i1;}", "{s5:ab}", "return 1",
        "{s1:ai1;s1:ai2;}", "{i-;i1;}", "{T F}" }) do
        if Codec.decode(bad) then error("se aceptó: " .. bad) end
    end
    eq(Codec.encode({ f = print }), nil)
    eq(Codec.encode({ x = 1.5 }), nil)
    local deep = {}
    local cur = deep
    for _ = 1, 20 do cur.n = {}; cur = cur.n end
    eq(Codec.encode(deep), nil, "demasiado profundo")
end

function T.test_protocolo_tamano_por_tipo()
    local big = string.rep("a", 5000)
    eq(Protocol.encode({ t = "ping", n = 1 }) ~= nil, true)
    -- Un ping sigue limitado a 2048 bytes aunque la foto y el registro admitan más.
    eq(Protocol.decode("t=ping\nn=1\n" .. string.rep("x", Net.max_message_bytes), "client"), nil)
    local text = assert(Protocol.encode({ t = "photo_put", photo = "x", log = big }))
    assert(#text > Net.max_message_bytes)
    eq(Protocol.decode(text, "client").log, big)
    eq(Protocol.decode(text .. string.rep("a", Net.max_upload_bytes), "client"), nil)
    eq(Protocol.decode("t=photo_get", "client").t, "photo_get")
    eq(Protocol.decode("t=photo_ok\nn=1", "client"), nil, "tipo del servidor")
end

-- ---------------------------------------------------------------- servidor: fotos

function T.test_foto_valida_se_acepta_y_sale_en_la_lista()
    local core, send, lines, saved = server()
    login(send, "Billy el Rojo")
    local run = won_run("pve")
    local r = send(upload(run))
    eq(r.t, "photo_ok"); eq(r.n, run.streak)
    eq(#core.book.photos, 1); eq(saved.n, 1)
    assert(saved.photos:find("hat_bombin", 1, true))
    local listed = send({ t = "photo_get" })
    eq(listed.t, "photos")
    local p = assert(Photos.decode(listed.list))
    eq(p.name, "Billy el Rojo", "la foto lleva el nombre registrado")
    eq(p.streak, run.streak)
    local log = table.concat(lines, "\n")
    assert(log:find("foto aceptada", 1, true))
    assert(not log:find("hat_bombin", 1, true), "el registro no lleva la foto")
end

function T.test_foto_en_pvp_tambien_vale()
    local _, send = server()
    login(send)
    eq(send(upload(won_run("pvp"))).t, "photo_ok")
end

function T.test_foto_alterada_se_rechaza()
    local core, send = server()
    login(send)
    local run = won_run("pve")
    local cases = {
        racha = function(p) p.streak = p.streak + 5 end,
        cartuchera = function(p) p.bandolier.bullets[#p.bandolier.bullets + 1] = "plomo" end,
        carga = function(p) p.load = { false, false, false, false, false, false } end,
        arma = function(p) p.weapon = "shotgun" end,
        personaje = function(p) p.character = "tahur" end,
        modo = function(_, l) l.start.mode = "practice" end,
        sin_finish = function(_, l) l.actions[#l.actions] = nil end,
        accion_cambiada = function(_, l) l.actions[1] = { t = "spin" } end,
        accion_extra = function(_, l) l.actions[#l.actions + 1] = { t = "spin" } end,
    }
    local n = 0
    for name, alter in pairs(cases) do
        local r = send(upload(run, alter))
        eq(r.t, "err", name)
        assert(r.code == "mismatch" or r.code == "bad_log" or r.code == "bad_photo", name .. ": " .. tostring(r.code))
        n = n + 1
    end
    assert(n >= 9)
    eq(#core.book.photos, 0, "ninguna foto alterada entra en el libro")
    eq(send(upload(run)).t, "photo_ok", "la buena sigue entrando")
end

function T.test_foto_de_otra_version_se_rechaza()
    local core, send = server()
    login(send)
    local run = won_run("pve")
    eq(send(upload(run, function(_, l) l.rules_version = Versions.rules + 1 end)).code, "bad_version", "registro")
    eq(send(upload(run, function(_, l) l.version = Versions.log + 1 end)).code, "bad_version", "formato del registro")
    eq(send(upload(run, function(p) p.rules_version = Versions.rules + 1 end)).code, "bad_version", "foto")
    eq(send(upload(run, function(p) p.rules_version = nil end)).code, "bad_version", "foto sin versión de reglas")
    eq(#core.book.photos, 0)
end

function T.test_subida_mal_formada_o_sin_identidad()
    local core, send = server()
    local run = won_run("pve")
    eq(send(upload(run)).code, "not_logged")
    eq(send({ t = "photo_get" }).code, "not_logged")
    login(send)
    local msg = upload(run)
    eq(send({ t = "photo_put", photo = "basura", log = msg.log }).code, "bad_photo")
    eq(send({ t = "photo_put", photo = msg.photo, log = "return 1" }).code, "bad_log")
    eq(send({ t = "photo_put", photo = msg.photo, log = "{}" }).code, "bad_version")
    -- Registro con demasiadas acciones.
    local many = Replay.log(run)
    for i = 1, 61 do many.actions[i] = { t = "spin" } end
    local saved_max = Net.max_actions
    Net.max_actions = 60
    local reply = send({ t = "photo_put", photo = msg.photo, log = assert(Codec.encode(many)) })
    Net.max_actions = saved_max
    eq(reply.code, "bad_log", "demasiadas acciones")
    eq(#core.book.photos, 0)
end

function T.test_libro_se_guarda_y_se_lee()
    local core, send = server()
    login(send)
    eq(send(upload(won_run("pve"))).t, "photo_ok")
    core.book:record(1, 7, 3, true)
    local back = assert(Book.from_text(core.book:photos_text(), core.book:pvp_text()))
    eq(#back.photos, 1); eq(back.pvp[1].best, 3); eq(back.pvp[1].losses, 1); eq(back.photos[1].photo.character, "chico")
    assert(back:has(core.book.photos[1].photo))
    eq(Book.from_text("basura\n", nil), nil)
    eq(Book.from_text(nil, "version=2\n"), nil)
    eq(Book.from_text(nil, "version=1\npvp=1 2\n"), nil)
    -- Semana: lunes 00:00 UTC.
    eq(Book.week_start(NOW), 19674 * 86400)
    eq(Book.week_start(19674 * 86400), 19674 * 86400)
    eq(Book.week_start(19674 * 86400 - 1), 19667 * 86400)
end

function T.test_lista_solo_trae_la_semana_y_limita()
    local core, send = server()
    login(send)
    local run = won_run("pve")
    core.book:add(1, assert(Photos.check(run:to_data())), Book.week_start(NOW) - 10) -- semana pasada
    eq(send({ t = "photo_get" }).list, "", "nada de esta semana")
    eq(send(upload(run)).t, "photo_ok")
    local n = 0
    for _ in send({ t = "photo_get" }).list:gmatch("[^\n]+") do n = n + 1 end
    eq(n, 1)
    for _ = 1, Net.photos_per_player + 3 do core.book:add(1, assert(Photos.check(run:to_data())), NOW) end
    local mine = 0
    for _, e in ipairs(core.book.photos) do if e.owner == 1 then mine = mine + 1 end end
    eq(mine, Net.photos_per_player, "las más antiguas de cada jugador se descartan")
end

-- ---------------------------------------------------------------- servidor: resultados (R4.3)

local function pvp_run(seed, cap)
    local _, run = Bot.play_run("chico", seed, false, Weapons.default, Townsfolk, cap or 8)
    return run
end

local function result_msg(run, streak)
    return { t = "result_put", streak = streak or run.streak, log = assert(Codec.encode(Replay.log(run))) }
end

function T.test_resultado_pvp_se_repite_y_se_apunta_una_vez()
    local core, send = server()
    login(send)
    local run
    for seed = 1, 40 do
        run = pvp_run(seed)
        if run.streak >= 1 and run.result == "lost" then break end
    end
    assert(run.streak >= 1 and run.result == "lost", "una racha con victorias y derrota")
    local r = send(result_msg(run))
    eq(r.t, "result_ok"); eq(r.best, run.streak); eq(r.wins, run.streak); eq(r.losses, 1)
    local again = send(result_msg(run))
    eq(again.wins, run.streak, "la misma racha no cuenta dos veces"); eq(again.losses, 1)
    -- Una racha de otra semilla suma.
    local other = pvp_run(run.start.seed + 100)
    local r2 = send(result_msg(other))
    eq(r2.wins, run.streak + other.streak)
end

function T.test_resultado_alterado_o_de_otra_version_se_rechaza()
    local core, send = server()
    login(send)
    local run = pvp_run(5)
    eq(send(result_msg(run, run.streak + 1)).code, "mismatch", "racha inflada")
    local log = Replay.log(run)
    log.rules_version = Versions.rules + 1
    eq(send({ t = "result_put", streak = run.streak, log = assert(Codec.encode(log)) }).code, "bad_version")
    log = Replay.log(run)
    log.start.extra.photo = copy(log.start.extra.photo)
    log.start.extra.photo.streak = 0 -- un rival inventado
    eq(send({ t = "result_put", streak = run.streak, log = assert(Codec.encode(log)) }).code, "bad_log")
    log = Replay.log(run)
    log.start.extra.rival = "juez"
    eq(send({ t = "result_put", streak = run.streak, log = assert(Codec.encode(log)) }).code, "bad_log")
    -- Sin ser PvP no vale.
    eq(send(result_msg(won_run("pve"))).code, "bad_log")
    eq(core.book.pvp[1], nil, "nada apuntado")
end

function T.test_reto_a_foto_de_otro_jugador_del_libro()
    -- Un jugador sube una foto y otro se reta a ella: el rival tiene que estar en el libro.
    local core, send = server()
    login(send, "Ana")
    eq(send(upload(won_run("pve"))).t, "photo_ok")
    local photo = core.book.photos[1].photo
    local run = Run.new("chico", Weapons.default, 9, "pvp", { photo = photo })
    Bot.load_and_spin(run)
    Bot.play_duel(run.duel)
    eq(send(result_msg(run, run.streak)).t, "result_ok")
end

-- ---------------------------------------------------------------- por la red (enet)

function T.test_por_la_red_un_mensaje_grande_y_el_guardado()
    local Server = require("src.net.server")
    local Client = require("src.net.client")
    local files = {}
    local store = {
        read = function(name) return files[name] end,
        write = function(name, text) files[name] = text; return true end,
    }
    local cfg = Config.defaults()
    cfg.port = 0
    cfg.max_msgs_per_sec = 50
    local address = Server.start(cfg, function() end, love.timer.getTime, store, function() return NOW end)
    local c = Client.connect(address)
    local inbox = {}
    local function wait(n)
        for _ = 1, 600 do
            Server.update()
            for _, ev in ipairs(c:poll()) do if ev.kind == "message" then inbox[#inbox + 1] = ev.msg end end
            if #inbox >= n then return true end
            love.timer.sleep(0.005)
        end
        return false
    end
    local ok, err = pcall(function()
        for _ = 1, 200 do
            Server.update(); c:poll()
            if c.connected then break end
            love.timer.sleep(0.005)
        end
        c:send({ t = "register", name = "Billy" })
        assert(wait(1), "sin registro")
        local msg = upload(won_run("pve"))
        assert(#msg.log > 200)
        c:send(msg)
        assert(wait(2), "sin respuesta a la foto")
        eq(inbox[2].t, "photo_ok")
        assert(files["photos.txt"]:find("chico", 1, true), "la foto se guardó")
        c:send({ t = "photo_get" })
        assert(wait(3), "sin lista")
        eq(inbox[3].t, "photos")
        eq(Photos.decode(inbox[3].list).name, "Billy")
    end)
    c:close()
    Server.stop()
    if not ok then error(err, 0) end
end

-- ---------------------------------------------------------------- cliente: interfaz y caída a local

-- Conexión de mentira: guarda lo que se envía y deja poner el estado.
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

local function with_local_photos(fn)
    local old = Photos.get_file()
    Photos.set_file("photos_online_test.txt")
    love.filesystem.remove("photos_online_test.txt")
    local ok, err = pcall(fn)
    love.filesystem.remove("photos_online_test.txt")
    Photos.set_file(old)
    if not ok then error(err, 0) end
end

function T.test_cliente_sin_conexion_usa_solo_fotos_locales()
    with_local_photos(function()
        local online = fake_online()
        local po = PhotosOnline.new(online, function() return 0 end)
        local run = won_run("pve")
        eq(po:save(run:to_data(), Replay.log(run)), true)
        po:tick()
        eq(#online.sent, 0, "sin conexión no se envía nada")
        local local_list, listed = Photos.list({ sort = "streak" }), po:list({ sort = "streak" })
        eq(#listed, #local_list)
        eq(#Photos.list({ town = false }), 1, "la foto está en local")
        eq(#po.queue, 1, "espera a que haya conexión")
    end)
end

function T.test_cliente_con_conexion_sube_pide_y_cae_a_local()
    with_local_photos(function()
        local online = fake_online()
        local now = 0
        local po = PhotosOnline.new(online, function() return now end)
        local run = won_run("pve")
        po:save(run:to_data(), Replay.log(run))
        -- Llega la conexión: sale lo que esperaba y se pide la lista.
        online.status = "online"
        po:list()
        po:tick()
        eq(online.sent[1].t, "photo_put"); eq(online.sent[2].t, "photo_get")
        eq(#po.queue, 0)

        -- El servidor acepta la foto y envía una lista con un rival de otro jugador.
        local rival = assert(Photos.check(run:to_data()))
        rival.name = "Ana la Zurda"; rival.streak = 9
        assert(po:on_message({ t = "photo_ok", n = 1 }))
        assert(po:on_message({ t = "photos", list = Photos.encode(rival) }))
        eq(po.accepted, 1)
        local list = po:list({ sort = "streak" })
        eq(po:list({ sort = "streak", town = false })[1].name, "Ana la Zurda", "la mesa sale del servidor")
        local town = false
        for _, p in ipairs(list) do if p.town then town = true end end
        eq(town, true, "los del pueblo siguen")
        eq(#po:list({ town = false }), 1, "solo la de otro jugador, no las locales")

        -- Una foto rechazada se cuenta y no rompe nada.
        online.status = "online"
        po:save(run:to_data(), Replay.log(run))
        assert(po:on_message({ t = "err", code = "mismatch" }, nil))
        eq(po.rejected, 1); eq(po.last_error, "mismatch")
        assert(not po:on_message({ t = "err", code = "name_taken" }, nil), "el error de nombre no es suyo")

        -- Cae la conexión: vuelve a lo local.
        online.status = "lost"
        po:tick()
        eq(#po:list({ town = false }), 2, "las dos fotos locales")
        -- Y al volver, la lista se pide de nuevo pasado el tiempo.
        online.status = "online"
        now = Net.photo_refresh_secs + 1
        local before = #online.sent
        po:tick()
        eq(online.sent[#online.sent].t, "photo_get"); assert(#online.sent > before)
    end)
end

function T.test_cliente_reporta_solo_rachas_pvp()
    local online = fake_online()
    online.status = "online"
    local po = PhotosOnline.new(online, function() return 0 end)
    eq(po:report(won_run("pve")), false)
    eq(po:report(pvp_run(5)), true)
    eq(online.sent[1].t, "result_put")
    eq(po:report({ mode = "pvp" }), false, "sin registro")
    assert(po:on_message({ t = "result_ok", best = 3, wins = 4, losses = 1 }))
    eq(po.pvp.wins, 4)
end

return T
