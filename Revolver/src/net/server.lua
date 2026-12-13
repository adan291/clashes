-- Servidor con el `enet` de LÖVE 11.5 (Spec 011 R2.1). Une la red con server_core.
-- Sin ventana ni audio: se arranca con --server.
local enet = require("enet")
local Core = require("src.net.server_core")
local Players = require("src.net.players")
local Identity = require("src.net.identity")
local Store = require("src.net.store")
local Book = require("src.net.book")
local Net = require("src.data.net")

local M = {}

local host, core
local peers = {}

-- Arranca el servidor. cfg: configuración; log(texto): registro; clock(): segundos; store:
-- almacén de datos (por defecto, la carpeta cfg.data_dir; las pruebas pasan uno propio);
-- wall(): segundos Unix (por defecto os.time).
function M.start(cfg, log, clock, store, wall)
    assert(not host, "el servidor ya está en marcha")
    local address = cfg.bind .. ":" .. cfg.port
    local ok, h = pcall(enet.host_create, address, cfg.max_connections, 1)
    if not ok or not h then error("no se puede abrir " .. address .. " (¿puerto en uso?)") end
    -- Jugadores guardados (R2.3, R3). Un archivo dudoso no se pisa: el servidor no arranca.
    local store = store or Store.disk(cfg.data_dir)
    local players, why = Players.from_text(store.read(Net.players_file), Identity.system_bytes)
    if not players then
        h:destroy()
        error("players.txt no se puede leer (" .. why .. "); revísalo o bórralo para empezar de cero")
    end
    -- Fotos y resultados (R4): lo mismo, un archivo dudoso no se pisa.
    local book, bwhy = Book.from_text(store.read(Net.photos_file), store.read(Net.pvp_file), store.read(Net.board_file))
    if not book then
        h:destroy()
        error(Net.photos_file .. ", " .. Net.pvp_file .. " o " .. Net.board_file .. " no se pueden leer (" .. bwhy
            .. "); revísalos o bórralos para empezar de cero")
    end
    host = h
    core = Core.new(cfg, log, players, function(text) return store.write(Net.players_file, text) end, {
        book = book,
        wall = wall,
        save_book = function(photos_text, pvp_text, board_text)
            local ok, err = store.write(Net.photos_file, photos_text)
            if not ok then return false, err end
            ok, err = store.write(Net.pvp_file, pvp_text)
            if not ok then return false, err end
            return store.write(Net.board_file, board_text)
        end,
    })
    log(players.count .. " jugadores cargados, " .. #book.photos .. " fotos")
    M.clock = clock
    log("servidor escuchando en " .. host:get_socket_address())
    return host:get_socket_address()
end

function M.address()
    return host and host:get_socket_address()
end

-- Envía lo que el servidor avisa sin petición previa (emparejamientos y ofertas de la cola).
local function flush_outbox()
    for _, m in ipairs(core:drain()) do
        local peer = peers[m.id]
        if peer then peer:send(m.text) end
    end
end

-- Cola del directo (R5.1): paso periódico.
local function tick()
    local ok, err = pcall(core.tick, core, M.clock())
    if not ok then core.log("error interno en la cola: " .. tostring(err)) end
    flush_outbox()
end

-- Atiende los eventos pendientes. Un error al tratar un mensaje no tumba el servidor.
function M.update()
    if not host then return end
    tick()
    for _ = 1, 200 do
        local ok, event = pcall(host.service, host, 0)
        if not ok or not event then return end
        local peer = event.peer
        local id = peer:index()
        if event.type == "connect" then
            if core:connect(id, M.clock()) then
                peers[id] = peer
            else
                peer:disconnect_now()
            end
        elseif event.type == "receive" then
            local ok_msg, text, cut = pcall(core.receive, core, id, event.data, M.clock())
            if not ok_msg then
                core.log("error interno al tratar un mensaje: " .. tostring(text))
                text, cut = nil, false
            end
            if text then peer:send(text) end
            if cut then peer:disconnect_later() end
            flush_outbox()
        elseif event.type == "disconnect" then
            core:disconnect(id)
            peers[id] = nil
        end
    end
end

function M.stop()
    if not host then return end
    host:flush()
    host:destroy()
    host, core, peers = nil, nil, {}
end

return M
