-- Pruebas de identidad (Spec 011 tarea 6, R3 y R6.4): token, filtro y unicidad del nombre,
-- registro e inicio de sesión en el servidor, guardado en disco, dirección y estado "sin conexión".
local Identity = require("src.net.identity")
local Players = require("src.net.players")
local Core = require("src.net.server_core")
local Config = require("src.net.config")
local Protocol = require("src.net.protocol")
local Server = require("src.net.server")
local Client = require("src.net.client")
local Online = require("src.net.online")
local Store = require("src.net.store")
local Save = require("src.save")
local Net = require("src.data.net")

local T = {}

local function eq(a, b, msg)
    if a ~= b then error((msg or "") .. " esperado " .. tostring(b) .. ", obtenido " .. tostring(a), 2) end
end

-- Fuente de bytes determinista para las pruebas: contador.
local function counting_bytes()
    local n = 0
    return function(len)
        n = n + 1
        return string.rep(string.char(n % 256), len)
    end
end

-- ---------------------------------------------------------------- token

function T.test_token_es_hex_de_32_y_no_se_repite()
    local a, b = Identity.new_token(), Identity.new_token()
    eq(#a, Net.token_len); assert(a:find("^%x+$"), "no es hexadecimal")
    assert(a ~= b, "dos tokens iguales")
    assert(Identity.valid_token(a)); assert(not Identity.valid_token("abc")); assert(not Identity.valid_token(nil))
    local bytes, origin = Identity.system_bytes(16)
    eq(#bytes, 16); assert(origin == "urandom" or origin == "windows" or origin == "mezcla")
end

function T.test_token_con_fuente_inyectada()
    eq(Identity.new_token(counting_bytes()), string.rep("01", 16))
end

-- ---------------------------------------------------------------- nombre

function T.test_filtro_de_palabras()
    for _, bad in ipairs({ "Mierda", "MIERDA seca", "Mi3rda", "cabrón", "Miiierda", "Puta", "pu7a", "P u t a", "Nazi Boy",
        "Don Gilipollas" }) do
        eq(Identity.check_name(bad), nil, bad)
    end
    local _, code = Identity.check_name("Nazi Boy")
    eq(code, "name_filtered")
    for _, ok in ipairs({ "Billy el Rojo", "Disputa", "Computo", "Zorro", "Viuda Negra", "Ñandú" }) do
        eq(Identity.check_name(ok), ok, ok)
    end
end

function T.test_nombre_no_valido()
    for _, bad in ipairs({ "ab", "Nombre@raro", string.rep("a", 17), "  Billy", "" }) do
        local name, code = Identity.check_name(bad)
        eq(name, nil, bad); eq(code, "name_invalid", bad)
    end
end

function T.test_clave_de_nombre_ignora_mayusculas_tildes_y_espacios()
    eq(Identity.name_key("Billy el Rojo"), Identity.name_key("billy  EL rojo"))
    eq(Identity.name_key("Íñigo"), Identity.name_key("inigo"))
end

-- ---------------------------------------------------------------- direccion

function T.test_direccion_del_servidor()
    eq(Identity.parse_address("192.168.1.5:24680"), "192.168.1.5:24680")
    eq(Identity.parse_address("  mi-pc.local:9000 "), "mi-pc.local:9000")
    local none, why = Identity.parse_address("")
    eq(none, nil); eq(why, nil, "vacío = ninguna, sin error")
    for _, bad in ipairs({ "sinpuerto", "host:0", "host:70000", "host:abc", ":24680", "a b:1", "-x:1", "x..y:1",
        "host:123456", string.rep("a", 70) .. ":1", "host:1:2" }) do
        local addr, reason = Identity.parse_address(bad)
        eq(addr, nil, bad); eq(type(reason), "string", bad)
    end
end

-- ---------------------------------------------------------------- jugadores

function T.test_registro_unico_y_login()
    local ps = Players.new(counting_bytes())
    local a = assert(ps:register("Billy el Rojo"))
    eq(a.id, 1); eq(#a.token, Net.token_len)
    local dup, code = ps:register("billy EL rojo")
    eq(dup, nil); eq(code, "name_taken")
    local b = assert(ps:register("Juana"))
    assert(a.token ~= b.token and b.id == 2)
    eq(ps:login(1, a.token), a)
    eq(ps:login(1, b.token), nil, "token de otro")
    eq(ps:login(9, a.token), nil, "id desconocido")
    eq(ps:login(1, "zz"), nil)
    -- Cambiar a un nombre ocupado falla; a uno libre, o a una variante del propio, funciona.
    local _, c2 = ps:rename(2, "Billy el Rojo")
    eq(c2, "name_taken")
    eq(ps:rename(2, "Juana la Loca"), "Juana la Loca")
    eq(ps:rename(1, "BILLY EL ROJO"), "BILLY EL ROJO", "su propio nombre con otras mayúsculas")
    assert(ps:register("Juana"), "el nombre liberado se puede usar")
    local _, full = ps:register("Otro Mas", 3)
    eq(full, "full")
end

function T.test_guardado_de_jugadores_ida_y_vuelta_y_archivo_dudoso()
    local ps = Players.new(counting_bytes())
    ps:register("Billy el Rojo"); ps:register("Ñandú")
    local back = assert(Players.from_text(ps:to_text()))
    eq(back.count, 2); eq(back:login(2, ps.by_id[2].token).name, "Ñandú")
    eq(back.next_id, 3)
    assert(not ps:to_text():find("%d+%.%d+%.%d+%.%d+"), "sin direcciones IP")
    for _, bad in ipairs({ "basura", "version=2\n", "version=1\nplayer=1 abc Pepe\n",
        "version=1\nplayer=1 " .. string.rep("a", 32) .. " X\n",
        "version=1\nplayer=1 " .. string.rep("a", 32) .. " Pepe\nplayer=1 " .. string.rep("b", 32) .. " Luis\n" }) do
        eq(Players.from_text(bad), nil, bad)
    end
    assert(Players.from_text("")); assert(Players.from_text(nil))
end

-- ---------------------------------------------------------------- servidor sin red

local function core_with_players()
    local saved = {}
    local cfg = Config.defaults()
    cfg.max_msgs_per_sec = 100
    local ps = Players.new(counting_bytes())
    local core = Core.new(cfg, function() end, ps, function(text) saved[#saved + 1] = text return true end)
    core:connect(1, 0)
    return core, ps, saved
end

local function ask(core, id, msg, now)
    local r = core:receive(id, assert(Protocol.encode(msg)), now or 0)
    return r and Protocol.decode(r, "server")
end

function T.test_servidor_registra_guarda_y_responde()
    local core, ps, saved = core_with_players()
    local r = ask(core, 1, { t = "register", name = "Billy el Rojo" })
    eq(r.t, "registered"); eq(r.id, 1); eq(r.name, "Billy el Rojo"); eq(#r.token, Net.token_len)
    eq(#saved, 1, "guardó los jugadores")
    assert(saved[1]:find(r.token, 1, true))
    eq(ask(core, 1, { t = "register", name = "Otro Mas" }).code, "already")
    core:connect(2, 0)
    eq(ask(core, 2, { t = "register", name = "billy el rojo" }).code, "name_taken")
    eq(ask(core, 2, { t = "register", name = "Mierda Seca" }).code, "name_filtered")
    eq(ask(core, 2, { t = "register", name = "x" }).code, "name_invalid")
    eq(#saved, 1, "los rechazos no guardan")
    eq(ps.count, 1)
    -- Login con el token y con uno falso.
    local w = ask(core, 2, { t = "login", id = r.id, token = r.token })
    eq(w.t, "welcome"); eq(w.name, "Billy el Rojo")
    core:connect(3, 0)
    eq(ask(core, 3, { t = "login", id = r.id, token = string.rep("0", 32) }).code, "bad_login")
    -- Cambiar nombre: hace falta identificarse.
    eq(ask(core, 3, { t = "rename", name = "Pepe Luis" }).code, "not_logged")
    eq(ask(core, 2, { t = "rename", name = "Pepe Luis" }).name, "Pepe Luis")
    eq(#saved, 2)
end

function T.test_servidor_corta_al_adivinar_tokens_y_limita_registros()
    local core = core_with_players()
    local cut
    for i = 1, 10 do
        local _, c = core:receive(1, assert(Protocol.encode({ t = "login", id = 1, token = string.rep("a", 32) })), i * 0.01)
        if c then cut = i break end
    end
    assert(cut and cut <= core.cfg.max_invalid, "corta tras varios logins falsos")
    local core2 = core_with_players()
    local last
    for i = 1, Net.max_register_per_connection + 1 do
        last = ask(core2, 1, { t = "register", name = "x" })
    end
    eq(last.code, "too_many")
end

function T.test_fallo_al_guardar_deshace_el_registro()
    local cfg = Config.defaults()
    local ps = Players.new(counting_bytes())
    local core = Core.new(cfg, function() end, ps, function() return false, "disco lleno" end)
    core:connect(1, 0)
    eq(ask(core, 1, { t = "register", name = "Billy el Rojo" }).code, "server_error")
    eq(ps.count, 0)
end

-- ---------------------------------------------------------------- disco

function T.test_almacen_en_disco_escribe_y_lee_con_reemplazo()
    local dir = "test_store_tmp"
    local store = Store.disk(dir)
    store.remove("a.txt")
    eq(store.read("a.txt"), nil)
    assert(store.write("a.txt", "uno\n"))
    eq(store.read("a.txt"), "uno\n")
    assert(store.write("a.txt", "dos\n"), "reemplaza uno existente")
    eq(store.read("a.txt"), "dos\n")
    assert(not love.filesystem.getInfo(dir .. "/a.txt.tmp"), "no deja temporal")
    -- Si solo queda el temporal (el proceso murió entre borrar y renombrar), se lee ese.
    love.filesystem.remove(dir .. "/a.txt")
    assert(love.filesystem.write(dir .. "/a.txt.tmp", "tres\n"))
    eq(store.read("a.txt"), "tres\n")
    store.remove("a.txt")
    love.filesystem.remove(dir)
end

-- ---------------------------------------------------------------- guardado local de la red

local function with_net_file(f)
    local name = "net_test_identity.txt"
    love.filesystem.remove(name)
    Save.set_net_file(name)
    Online.reset()
    local ok, err = pcall(f)
    Online.reset()
    Save.set_net_file("net_test_run.txt")
    love.filesystem.remove(name)
    if not ok then error(err, 0) end
end

function T.test_red_local_ida_y_vuelta_y_archivo_malo()
    with_net_file(function()
        eq(next(Save.load_net()), nil, "sin archivo: sin dirección")
        local net = { server = "10.0.0.2:24680", id = 4, token = string.rep("ab", 16), ["for"] = "10.0.0.2:24680" }
        assert(Save.save_net(net))
        local back = Save.load_net()
        eq(back.server, net.server); eq(back.id, 4); eq(back.token, net.token); eq(back["for"], net.server)
        assert(love.filesystem.write("net_test_identity.txt", "server=host:99999\n"))
        eq(next(Save.load_net()), nil, "dirección no válida: archivo ignorado")
        assert(love.filesystem.write("net_test_identity.txt", "server=host:1\nclave=1\n"))
        eq(next(Save.load_net()), nil, "clave desconocida: archivo ignorado")
        assert(love.filesystem.write("net_test_identity.txt", "token=corto\n"))
        eq(next(Save.load_net()), nil)
    end)
end

function T.test_por_defecto_sin_servidor_es_sin_conexion()
    with_net_file(function()
        local o = Online.get()
        eq(o.status, "offline"); eq(o:address(), nil); eq(o:label(), "Sin conexión")
        local started = false
        local o2 = Online.new({ connect = function() started = true end })
        for _ = 1, 5 do o2:update(1) end
        eq(started, false, "sin dirección no se abre ninguna conexión")
    end)
end

function T.test_direccion_se_guarda_y_se_quita()
    with_net_file(function()
        local o = Online.get()
        local ok, why = o:set_address("nada")
        eq(ok, false); eq(type(why), "string"); eq(o:address(), nil)
        assert(o:set_address("127.0.0.1:24680"))
        eq(Save.load_net().server, "127.0.0.1:24680"); eq(o.status, "lost")
        eq(o:label(), "Sin conexión (reintentando)")
        assert(o:set_address(""))
        eq(Save.load_net().server, nil); eq(o.status, "offline")
    end)
end

-- ---------------------------------------------------------------- cliente y servidor reales

local function pump(online_list, done, tries)
    for _ = 1, tries or 600 do
        Server.update()
        for _, o in ipairs(online_list) do o:update(0.01) end
        if done() then return true end
        love.timer.sleep(0.005)
    end
    return false
end

local function memory_store()
    local files = {}
    return {
        read = function(name) return files[name] end,
        write = function(name, text) files[name] = text return true end,
        remove = function(name) files[name] = nil end,
        files = files,
    }
end

-- Un cliente `Online` con almacén local en memoria, nombre y reloj propios.
local function make_online(address, mem, name)
    local o = Online.new({
        load = function() return mem.net end,
        save = function(net) mem.net = net return true end,
        name = function() return mem.name end,
        clock = love.timer.getTime,
    })
    mem.name = name
    local ok = o:set_address(address)
    assert(ok)
    return o
end

function T.test_cliente_se_registra_vuelve_a_entrar_y_nombre_ocupado()
    local cfg = Config.defaults()
    cfg.port = 0
    local store = memory_store()
    local address = Server.start(cfg, function() end, love.timer.getTime, store)
    local ok, err = pcall(function()
        local mem_a = { net = {} }
        local a = make_online(address, mem_a, "Billy el Rojo")
        assert(pump({ a }, function() return a.status == "online" end), "no entra: " .. a.status)
        eq(a.player.name, "Billy el Rojo"); eq(a:label(), "En línea como Billy el Rojo")
        assert(mem_a.net.token and mem_a.net.id, "guardó id y token en local")
        eq(mem_a.net["for"], address)
        assert(store.files["players.txt"]:find(mem_a.net.token, 1, true), "el servidor lo guardó en disco")
        assert(not store.files["players.txt"]:find("127%.0%.0%.1"), "sin IP")

        -- Mismo cliente tras reiniciar: entra con el token, sin registrar de nuevo.
        a:set_address(address) -- reconecta
        mem_a.net.server = address
        assert(pump({ a }, function() return a.status == "online" end), "no vuelve a entrar")
        eq(a.player.id, mem_a.net.id)

        -- Otro jugador con el mismo nombre: el servidor lo rechaza y la interfaz lo dice.
        local mem_b = { net = {} }
        local b = make_online(address, mem_b, "billy EL rojo")
        assert(pump({ a, b }, function() return b.problem ~= nil end), "sin respuesta")
        eq(b.problem, "name_taken"); eq(b.status, "connected")
        assert(b:label():find("ocupado", 1, true), b:label())
        -- Elige otro nombre y se registra.
        mem_b.name = "Billy el Azul"
        b:set_name("Billy el Azul")
        assert(pump({ a, b }, function() return b.status == "online" end), "no se registra con el nombre nuevo")
        eq(b.problem, nil)

        -- Un token que el servidor no conoce (servidor nuevo): pide identidad nueva.
        local mem_c = { net = { server = address, id = 99, token = string.rep("c", 32), ["for"] = address }, name = "Pepe Luis" }
        local c = Online.new({ load = function() return mem_c.net end, save = function(n) mem_c.net = n return true end,
            name = function() return mem_c.name end, clock = love.timer.getTime })
        assert(pump({ a, b, c }, function() return c.status == "online" end), "no recupera la identidad")
        assert(mem_c.net.id ~= 99, "identidad nueva")
        a:set_address(""); b:set_address(""); c:set_address("")
    end)
    Server.stop()
    if not ok then error(err, 0) end
end

function T.test_opciones_editan_la_direccion_del_servidor()
    with_net_file(function()
        local OptionsView = require("src.ui.options_view")
        local v = setmetatable({}, { __index = OptionsView })
        v:enter(7)
        for i, r in ipairs(OptionsView.choices()) do if r.id == "server" then v.sel = i end end
        eq(v.server, nil, "por defecto, ninguna")
        v:keypressed("return")
        eq(v:captures_text(), true)
        for _, c in ipairs({ "1", "0", ".", "0", ".", "0", ".", "5", ":", "x" }) do v:textinput(c) end
        v:textinput("ñ") -- no entra
        v:textinput(" ") -- no entra
        eq(v.buffer, "10.0.0.5:x")
        v:keypressed("return")
        assert(v.msg:find("no válida", 1, true), "avisa: " .. tostring(v.msg))
        eq(v:captures_text(), true, "sigue escribiendo")
        v:keypressed("backspace") -- el retroceso de las opciones no toca el servidor
        v.buffer = "10.0.0.5:24680"
        v:keypressed("return")
        eq(v:captures_text(), false)
        eq(Save.load_net().server, "10.0.0.5:24680")
        eq(Online.get().status, "lost")
        -- Vaciarla vuelve a sin conexión.
        v:keypressed("return"); v.buffer = ""; v:keypressed("return")
        eq(Save.load_net().server, nil); eq(Online.get().status, "offline")
    end)
end

function T.test_cliente_sin_servidor_queda_sin_conexion_y_reintenta()
    local now, opened = 0, 0
    local fake = {
        poll = function() return {} end, send = function() return true end, close = function() end,
    }
    local o = Online.new({
        load = function() return { server = "127.0.0.1:1" } end, save = function() return true end,
        name = function() return nil end, clock = function() return now end,
        connect = function() opened = opened + 1 return fake end,
    })
    o:update(0); eq(o.status, "connecting"); eq(opened, 1)
    now = Net.connect_timeout_secs + 1
    o:update(0); eq(o.status, "lost"); eq(o:label(), "Sin conexión (reintentando)")
    o:update(0); eq(opened, 1, "no reintenta antes de tiempo")
    now = now + Net.reconnect_secs + 1
    o:update(0); eq(opened, 2, "reintenta")
end

return T
