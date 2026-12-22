-- Arranque y modos de ejecución.
--   (sin argumentos)          juego
--   --test                    pruebas, exit 1 si alguna falla
--   --sim N                   simulación con bot
--   --sim N --dos-tiempos     compara cargas fijas de Recortada en El Camino
--   --golden write            regenera tests/golden/huella.txt (Spec 014 R7.1); solo a proposito
--   --determinism N [--out F] N partidas del bot por personaje y arma, una línea por partida, en F
--                             (o determinism.txt en la carpeta de guardado); Spec 011 R1.5
--   --frames N [--shot F]     arranca, captura en el fotograma N y sale con 0
--   --char ID --seed N        salta la selección: pantalla de carga de ese personaje (Espacio la
--                             cierra y empieza el duelo); --seed fija la semilla (1 con --frames)
--   --weapon ID               con --char, el arma (revolver, shotgun, carbine, gatling); sin bloqueo
--   --keys a,b,c              teclas que se pulsan al empezar (para capturas de estados concretos);
--                             "wait" termina la animación pendiente sin pulsar nada
--   --add a,b,c               con --char, añade esas balas a la cartuchera (capturas con la
--                             cartuchera llena)
--   --offer a,b,c             con --reward o --event vendedor/diligencia, cambia las balas ofrecidas
--                             (solo capturas: enseña cada rareza; la partida no cambia; Spec 014 R4.7)
--   --event ID                con --char, abre ese evento del camino (vendedor, diligencia, saloon,
--                             enterrador) tras el duelo 1: busca desde --seed la primera semilla
--                             en la que el bot gana el duelo 1 y sale ese evento (solo capturas)
--   --duel N [--cond ID]      con --char, el bot juega hasta la carga del duelo N (con esa
--                             condición si se pide); busca desde --seed (solo capturas)
--   --reward                  con --duel N, abre la recompensa tras ganar el duelo N-1
--   --incident ID             con --char, el bot juega hasta el duelo --duel N (por defecto el
--                             primero con sucesos), carga y abre el duelo si sale ese suceso
--                             (bandidos, estampida, granero, cazarrecompensas); busca desde --seed
--                             y dice en qué turno tuyo llega el aviso (solo capturas; Spec 012)
--   --final                   con --char, el bot juega la racha entera y abre la pantalla final
--   --board week|day          pantalla de la tabla con datos de ejemplo (solo capturas; Spec 011)
--   --live ESTADO             La Horca con el panel del duelo en directo (searching, offer, matched,
--                             failed) con datos de ejemplo (solo capturas; Spec 011 R5.1)
--   --pvp                     con --char, el bot gana un reto PvP a un Most Wanted y se abre la
--                             recompensa de 4 balas; S la pasa y vuelve a La Horca (solo capturas)
--   --size WxH                 con --frames, ventana de ese tamaño (capturas a 1280x720, 1920x1080, 1366x768;
--                             el modo "Píxel exacto" sale de las opciones guardadas; Spec 015 R9.8)
--   --azar                    abre el sorteo del modo Al azar (solo capturas; Spec 017); --seed fija el sorteo y
--                             --weapon fuerza el arma; con --keys return,wait,... se llega a la elección
--   --horca                   abre La Horca por dentro (solo capturas; Spec 017 R11.1)
--   --armeria                 abre la Armería (solo capturas; Spec 017); con --seen id,id,... marca esas
--                             entradas como vistas solo en memoria, sin guardar
--   --savefile F              usa F (carpeta de guardado) para la mejor racha en vez de best.txt
--                             (capturas sin tocar la marca real)
--   --server                  servidor de red sin ventana ni audio (Spec 011); lee server.cfg de la
--                             carpeta de guardado (lo crea con los valores por defecto)
--   --ping HOST:PUERTO        cliente sin ventana: envía un ping al servidor y muestra la respuesta
--                             Música solo al jugar (no con --test, --sim ni --frames).
--                             M silencia la música y N los efectos (se guarda en prefs.txt).
--   --sprites                 hoja de prueba del estilo pixel (lienzo, paleta, sprites, fuentes)
--   --figures                 hoja de prueba de los pistoleros (Spec 006); Espacio cambia de
--                             página (con --keys space,space se captura la tercera)

local mode = { kind = "game", frames = nil, shot = nil, sims = 0, count = 0, char = nil, seed = nil, keys = {}, add = {} }

local function parse(args)
    for i, a in ipairs(args) do
        if a == "--test" then mode.kind = "test" end
        if a == "--sim" then mode.kind = "sim"; mode.sims = tonumber(args[i + 1]) or 100 end
        if a == "--dos-tiempos" then mode.dos_tiempos = true end
        if a == "--determinism" then mode.kind = "determinism"; mode.sims = tonumber(args[i + 1]) or 200 end
        if a == "--golden" then mode.kind = "golden"; mode.golden = args[i + 1] end
        if a == "--server" then mode.kind = "server" end
        if a == "--ping" then mode.kind = "ping"; mode.address = args[i + 1] end
        if a == "--out" then mode.out = args[i + 1] end
        if a == "--frames" then mode.frames = tonumber(args[i + 1]) end
        if a == "--shot" then mode.shot = args[i + 1] end
        if a == "--char" then mode.char = args[i + 1] end
        if a == "--weapon" then mode.weapon = args[i + 1] end
        if a == "--sprites" then mode.sheet = true end
        if a == "--figures" then mode.sheet = "figures" end
        if a == "--seed" then mode.seed = tonumber(args[i + 1]) end
        if a == "--event" then mode.event = args[i + 1] end
        if a == "--duel" then mode.duel = tonumber(args[i + 1]) end
    if a == "--rival" then mode.rival = args[i + 1] end
        if a == "--cond" then mode.cond = args[i + 1] end
        if a == "--incident" then mode.incident = args[i + 1] end
        if a == "--reward" then mode.reward = true end
        if a == "--final" then mode.final = true end
        if a == "--pvp" then mode.pvp = true end
        if a == "--savefile" then mode.savefile = args[i + 1] end
        if a == "--armeria" then mode.armeria = true end
        if a == "--azar" then mode.azar = true end
        if a == "--horca" then mode.horca = true end
        if a == "--seen" then
            mode.seen = {}
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.seen[#mode.seen + 1] = k end
        end
        if a == "--upgrade" then mode.upgrade = args[i + 1] end  -- Spec 015 R13: forzar mejora para capturas
        if a == "--saloon" then mode.saloon = tonumber(args[i + 1]) end -- Spec 016 R3: bonus del Saloon en esa posición de la cartuchera (capturas)
        if a == "--size" then
            local w, h = (args[i + 1] or ""):match("^(%d+)x(%d+)$")
            if w then mode.size = { tonumber(w), tonumber(h) } end
        end
        if a == "--live" then mode.live = args[i + 1] end
        if a == "--board" then mode.board = args[i + 1] == "day" and "day" or "week" end
        if a == "--add" then
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.add[#mode.add + 1] = k end
        end
        if a == "--offer" then
            mode.offer = {}
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.offer[#mode.offer + 1] = k end
        end
        if a == "--keys" then
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.keys[#mode.keys + 1] = k end
        end
    end
end

local Screens, Music
local Canvas, Sheet
local Server, PingClient
local Confirm
local Settings

function love.load(args)
    parse(args)

    -- Spec 014 R5.7: los datos de src/data/ se comprueban al arrancar, en todos los modos. Al jugar,
    -- los errores salen en la pantalla de error de LÖVE; en los demás modos, en la consola y exit 1.
    local problems = require("src.rules.validate").all()
    if #problems > 0 then
        local text = "Errores en los datos (src/data/):\n" .. table.concat(problems, "\n")
        if mode.kind == "game" and not mode.frames and not mode.sheet then error(text, 0) end
        print(text)
        love.event.quit(1)
        return
    end

    if mode.sheet then
        -- Las pantallas aún no usan el lienzo (tareas 5 a 7); de momento solo la hoja de prueba.
        Canvas = require("src.ui.canvas")
        Canvas.init()
        Sheet = require(mode.sheet == "figures" and "src.ui.figure_sheet" or "src.ui.sprite_sheet")
        if Sheet.report then Sheet.report() end
        if Sheet.keypressed then
            for _, k in ipairs(mode.keys) do Sheet.keypressed(k) end
        end
        return
    end

    if mode.kind == "test" then
        -- Las pruebas de entrada pasan por love.keypressed (tests/test_salir.lua): mismas pantallas
        -- y música que el juego, sin arrancar el audio.
        Screens = require("src.ui.screens")
        Music = require("src.ui.music")
        Confirm = require("src.ui.confirm")
        local failed = require("tests.run").run_all()
        love.event.quit(failed > 0 and 1 or 0)
        return
    end

    if mode.kind == "server" then
        -- Spec 011 R2: sin ventana ni audio (conf.lua). Configuración y registro en la carpeta de
        -- guardado; el registro no lleva datos personales (ni IP).
        local Config = require("src.net.config")
        if not love.filesystem.getInfo("server.cfg") then
            assert(love.filesystem.write("server.cfg", Config.default_text()))
        end
        local cfg, err = Config.parse(love.filesystem.read("server.cfg"))
        if not cfg then
            print("ERROR en server.cfg: " .. err)
            love.event.quit(1)
            return
        end
        love.filesystem.createDirectory(cfg.data_dir)
        local log_file = cfg.data_dir .. "/server.log"
        local function log(text)
            local line = os.date("!%Y-%m-%d %H:%M:%S ") .. text
            print(line)
            love.filesystem.append(log_file, line .. "\n")
        end
        Server = require("src.net.server")
        local ok, e = pcall(Server.start, cfg, log, love.timer.getTime)
        if not ok then
            print("ERROR: " .. tostring(e))
            love.event.quit(1)
        end
        return
    end

    if mode.kind == "ping" then
        PingClient = require("src.net.client").connect(mode.address or "127.0.0.1:24680")
        mode.ping_start = love.timer.getTime()
        return
    end

    if mode.kind == "sim" then
        if mode.dos_tiempos then
            print(require("src.sim_dos_tiempos").report(mode.sims))
            love.event.quit(0)
            return
        end
        local Sim = require("src.rules.sim")
        -- Spec 006 R3.4: por personaje y arma; el bot aleatorio, para comparar, en las 4 también.
        local order = require("src.data.weapons").order
        local report = Sim.run(mode.sims, false, order)
        print(Sim.format(report, Sim.run(mode.sims, true, order)))
        print(Sim.format_matrix(report))
        -- Spec 009 R5.1/R5.3: curva por personaje; R6.2: balas con el bot de valores variables.
        print(Sim.format_curve(report))
        -- Spec 009 R7.1: % de rachas con revólver que llegan al umbral de cada arma.
        print(Sim.format_weapon_gates(report))
        -- Spec 012 R6.1: sucesos, combos, cierres sin girar, balas de arma y La Viuda.
        print(Sim.format_spec012(report))
        -- Spec 013: armas, combos por arma y lado, palanca, giros (R6.2) y salud tras el jefe (R6.4).
        print(Sim.format_spec013(report))
        -- Spec 014: daño por impacto por arma, rarezas por cada 100 ofertas y turnos de la Trilladora.
        print(Sim.format_spec014(report))
        print(Sim.format_bullets(Sim.run_bullets(mode.sims), mode.sims))
        -- Spec 007 R4.7: racha PvP con el bot contra los pistoleros del pueblo.
        print(Sim.format_pvp(Sim.run_pvp(mode.sims, order)))
        -- Spec 017 R9.6: modo Al azar con el bot en los dos lados.
        print(Sim.format_azar(Sim.run_azar(mode.sims)))
        love.event.quit(0)
        return
    end

    if mode.kind == "golden" then
        -- Spec 014 R7.1: regenera tests/golden/huella.txt (solo a proposito, en las tareas que cambian el resultado).
        if mode.golden ~= "write" then
            print("uso: --golden write")
            love.event.quit(2)
            return
        end
        local G = require("tests.golden.golden")
        local text = G.write()
        print(string.format("HUELLA ESCRITA %s (%d lineas)", G.path(), select(2, text:gsub("\n", "\n"))))
        love.event.quit(0)
        return
    end
    if mode.kind == "determinism" then
        -- Spec 011 R1.5: una línea por partida del bot para comparar entre sistemas.
        local D = require("src.determinism")
        local lines = D.lines(mode.sims)
        local text = table.concat(lines, "\n") .. "\n"
        local where
        if mode.out then
            local f = assert(io.open(mode.out, "wb"))
            f:write(text)
            f:close()
            where = mode.out
        else
            assert(love.filesystem.write("determinism.txt", text))
            where = love.filesystem.getSaveDirectory() .. "/determinism.txt"
        end
        print(lines[1])
        print(string.format("DETERMINISMO OK lineas=%d huella=%s archivo=%s", #lines, D.digest(lines), where))
        love.event.quit(0)
        return
    end

    local seed = mode.seed or (mode.frames and 1) or os.time()
    Screens = require("src.ui.screens")
    Music = require("src.ui.music")
    Confirm = require("src.ui.confirm")
    -- Música solo al jugar: no en --test, --sim ni en capturas (--frames).
    if not mode.frames then Music.start() end
    Screens.on_change = Music.on_screen
    if mode.savefile then require("src.save").set_file(mode.savefile) end
    -- Opciones guardadas (Spec 007 R2.5). En capturas no se toca la ventana.
    Settings = require("src.settings")
    Settings.video = not mode.frames
    Settings.apply(require("src.save").load_options())
    -- Solo capturas: ventana de ese tamaño (los de Spec 015 R9.8: 1280x720, 1920x1080, 1366x768).
    if mode.size then
        love.window.setMode(mode.size[1], mode.size[2], { resizable = true, minwidth = 640, minheight = 360 })
    end
    if mode.char and mode.event then
        -- Solo capturas: partida real hasta el evento pedido (el bot juega el duelo 1).
        local Run, Bot = require("src.rules.run"), require("src.rules.bot")
        local run
        for s = seed, seed + 5000 do
            local r = Run.new(mode.char, mode.weapon, s)
            for _, id in ipairs(mode.add) do r.bandolier:add(id) end
            -- Spec 015 R13: aplicar mejora para capturas
            if mode.upgrade then
                r.upgrades = r.upgrades or {}
                local Balance = require("src.data.run")
                local upgrade_def = Balance.events.armero.upgrades[mode.upgrade]
                if upgrade_def then
                    r.upgrades[mode.upgrade] = upgrade_def.amount
                end
            end
            r:close_and_spin()
            Bot.play_duel(r.duel)
            if r.duel.winner == "player" then
                r:finish_duel()
                if r.phase == "event" and r:event_info().id == mode.event then run, seed = r, s break end
            end
        end
        if not run then error("no sale el evento " .. tostring(mode.event) .. " en 5000 semillas") end
        print("evento " .. mode.event .. " con la semilla " .. seed)
        Screens.push(require("src.ui.event_view"), run, seed)
    elseif mode.azar then
        -- Solo capturas (Spec 017): el sorteo del modo Al azar con --seed; --weapon fuerza el arma del sorteo.
        if mode.final then
            -- con --final: el bot juega la racha al azar hasta perder y se abre el final
            local Azar, Bot = require("src.rules.azar"), require("src.rules.bot")
            local a = Azar.new(seed, { weapon = mode.weapon })
            a.best_at_start = 0
            local run
            while not a.over do
                while not a.draft.done do assert(a:pick(Bot.draft_pick(a.draft, "player", a.player, a.weapon))) end
                run = a:start_duel()
                Bot.load_and_spin(run)
                Bot.play_duel(run.duel)
                run:finish_duel()
                a:finish(run)
            end
            print("racha al azar " .. a.streak .. " con la semilla " .. seed)
            Screens.push(require("src.ui.final"), run, seed)
        else
            Screens.push(require("src.ui.azar_view"), seed, { weapon = mode.weapon })
        end
    elseif mode.horca then
        -- Solo capturas (Spec 017 R11.1): La Horca por dentro, sin pasar por la calle ni pedir el nombre.
        Screens.push(require("src.ui.horca_view"), seed)
    elseif mode.armeria then
        -- Solo capturas: la Armería con lo visto del guardado (--savefile) y las entradas de --seen.
        Screens.push(require("src.ui.armeria_view"), seed, { seen_ids = mode.seen })
    elseif mode.board then
        -- Solo capturas (Spec 011 R4.4, R4.5): la pantalla de la tabla con datos de ejemplo
        -- (no hay servidor); --board week|day elige la tabla.
        local function list(names)
            local out = {}
            for i, n in ipairs(names) do out[i] = { rank = i, name = n, streak = 14 - i } end
            return out
        end
        local names = { "Billy el Rojo", "Ana la Zurda", "Forastero", "Doc Holliday", "Maria Cantina",
            "Sundance", "El Mudo", "Calamity", "Tuerto Lopez", "Pepe Colt" }
        local sample = {
            week = { week = 20261207, rank = 14, mine = 3, total = 21, list = list(names) },
            day = { date = 20261211, state = 2, rank = 3, mine = 11, total = 7, list = list(names) },
        }
        Screens.push(require("src.ui.board_view"), seed, mode.board, "horca", nil, sample)
    elseif mode.live then
        -- Solo capturas (Spec 011 R5.1): La Horca con el panel de búsqueda en ese estado.
        local live = { state = mode.live, since = 0, opponent = { name = "Pepe Luis", streak = 5 } }
        local horca = require("src.ui.horca_view")
        Screens.push(horca, seed)
        horca.sample_live, horca.view, horca.search_t = live, "buscar", 7
    elseif mode.char and mode.pvp then
        -- Solo capturas (Spec 007 R4.7, R4.8): el bot gana el primer reto de una racha PvP contra el
        -- pistolero del pueblo de más racha (Most Wanted) y se abre la recompensa.
        local Run, Bot = require("src.rules.run"), require("src.rules.bot")
        local Townsfolk = require("src.data.townsfolk")
        local photo = Townsfolk[#Townsfolk]
        local found
        for s = seed, seed + 5000 do
            local r = Run.new(mode.char, mode.weapon, s, "pvp", { photo = photo, most_wanted = true })
            Bot.load_and_spin(r)
            Bot.play_duel(r.duel)
            if r.duel.winner == "player" then
                r:finish_duel()
                found, seed = r, s
                break
            end
        end
        if not found then error("el bot no gana el reto en 5000 semillas") end
        print("reto PvP ganado con la semilla " .. seed)
        Screens.push(require("src.ui.reward"), found, seed)
    elseif mode.char and mode.final then
        -- Solo capturas: el bot juega la racha hasta perder y se abre el final.
        local Run, Bot = require("src.rules.run"), require("src.rules.bot")
        local r = Run.new(mode.char, mode.weapon, seed)
        while r.phase ~= "over" do
            Bot.load_and_spin(r)
            Bot.play_duel(r.duel)
            r:finish_duel()
            if r.phase ~= "over" then
                Bot.pass_event(r)
                Bot.choose_reward(r)
            end
        end
        print("racha " .. r.streak .. " con la semilla " .. seed)
        Screens.push(require("src.ui.final"), r, seed)
    elseif mode.char and mode.incident then
        -- Solo capturas (Spec 012 R2.10): el bot gana hasta el duelo pedido, carga y empieza; vale
        -- la primera semilla desde --seed en la que ese duelo trae el suceso pedido.
        local Run, Bot = require("src.rules.run"), require("src.rules.bot")
        local Incidents = require("src.data.incidents")
        if not Incidents[mode.incident] then error("suceso desconocido: " .. tostring(mode.incident)) end
        local n = mode.duel or Incidents.from_duel
        local found, events
        for s = seed, seed + 5000 do
            local r = Run.new(mode.char, mode.weapon, s)
            local ok = true
            while r:duel_number() < n do
                Bot.load_and_spin(r)
                Bot.play_duel(r.duel)
                if r.duel.winner ~= "player" then ok = false break end
                r:finish_duel()
                Bot.pass_event(r)
                Bot.choose_reward(r)
            end
            if ok then
                local ev = Bot.load_and_spin(r)
                if r.duel.incident and r.duel.incident.id == mode.incident then
                    found, events, seed = r, ev, s
                    break
                end
            end
        end
        if not found then error("no sale el suceso " .. mode.incident .. " en el duelo " .. n .. " en 5000 semillas") end
        print("suceso " .. mode.incident .. " en el duelo " .. n .. " con la semilla " .. seed
            .. "; aviso al empezar tu turno " .. found.duel.incident.warn_turn)
        Screens.push(require("src.ui.duel_view"), found, events, seed)
    elseif mode.char and mode.duel then
        -- Solo capturas: el bot juega hasta la carga del duelo pedido (con esa condición si se
        -- pide) o, con --reward, hasta la recompensa del duelo anterior (pasa el evento).
        local Run, Bot = require("src.rules.run"), require("src.rules.bot")
        local found
        for s = seed, seed + 5000 do
            local r = Run.new(mode.char, mode.weapon, s)
            -- Spec 015 R13: aplicar mejora para capturas
            if mode.upgrade then
                r.upgrades = r.upgrades or {}
                local Balance = require("src.data.run")
                local upgrade_def = Balance.events.armero.upgrades[mode.upgrade]
                if upgrade_def then
                    r.upgrades[mode.upgrade] = upgrade_def.amount
                end
            end
            local ok = true
            while r:duel_number() < mode.duel do
                Bot.load_and_spin(r)
                Bot.play_duel(r.duel)
                if r.duel.winner ~= "player" then ok = false break end
                r:finish_duel()
                Bot.pass_event(r)
                if mode.reward and r:duel_number() == mode.duel then break end
                Bot.choose_reward(r)
            end
            if ok and (not mode.cond or (r.opponent and r.opponent.condition == mode.cond)
                or (mode.reward and r.next_opponent and r.next_opponent.condition == mode.cond)) then
                found, seed = r, s
                break
            end
        end
        if not found then error("no se llega al duelo " .. mode.duel .. " en 5000 semillas") end
        print("duelo " .. mode.duel .. " con la semilla " .. seed)
        for _, id in ipairs(mode.add) do found.bandolier:add(id) end
        Screens.push(require(mode.reward and "src.ui.reward" or "src.ui.load_view"), found, seed)
    elseif mode.char then
        -- Solo capturas: --rival id enfrenta un duelo suelto con ese rival (modo práctica).
        local Run = require("src.rules.run")
        local run = Run.new(mode.char, mode.weapon, seed, mode.rival and "practice" or nil,
            mode.rival and { rival = mode.rival } or nil)
        for _, id in ipairs(mode.add) do run.bandolier:add(id) end
        -- Spec 015 R13: aplicar mejora para capturas
        if mode.upgrade then
            run.upgrades = run.upgrades or {}
            local Balance = require("src.data.run")
            local upgrade_def = Balance.events.armero.upgrades[mode.upgrade]
            if upgrade_def then
                run.upgrades[mode.upgrade] = upgrade_def.amount
            end
        end
        if mode.saloon and run.bandolier:list()[mode.saloon] then -- solo capturas
            local Balance = require("src.data.run")
            run.bandolier:set_mark(mode.saloon)
            run.bonus_next_duel = { bullet_id = run.bandolier:list()[mode.saloon], amount = Balance.events.saloon.bonus, copy = true }
        end
        Screens.push(require("src.ui.load_view"), run, seed)
    else
        Screens.push(require("src.ui.street_view"), seed)
    end
    -- Solo capturas: balas ofrecidas a elegir (la recompensa, el vendedor o la diligencia).
    if mode.offer then
        local top = Screens.top()
        if top.options then top.options = mode.offer
        elseif top.ev and top.ev.offer then top.ev.offer = mode.offer end
    end
    -- Cada tecla espera a que termine la animación anterior (se salta de golpe); la animación de
    -- la última queda en marcha para poder capturarla a mitad con --frames.
    for _, k in ipairs(mode.keys) do
        local top = Screens.top()
        if top.skip then top:skip() end
        Screens.keypressed(k)
    end
end

function love.update(dt)
    if Server then Server.update() return end
    if PingClient then
        for _, ev in ipairs(PingClient:poll()) do
            if ev.kind == "connect" then
                PingClient:send({ t = "ping", n = 1 })
            elseif ev.kind == "message" then
                print("RESPUESTA t=" .. ev.msg.t .. " n=" .. tostring(ev.msg.n) .. " pv=" .. tostring(ev.msg.pv))
                PingClient:close()
                love.event.quit(0)
                return
            end
        end
        if love.timer.getTime() - mode.ping_start > 5 then
            print("ERROR: sin respuesta del servidor en 5 s")
            love.event.quit(1)
        end
        return
    end
    -- Con --frames el tiempo avanza 1/60 por fotograma: la captura sale siempre en el mismo
    -- momento de la animación, vaya la máquina a los fotogramas que vaya.
    if mode.frames then dt = 1 / 60 end
    -- Tamaño, posición y maximizada de la ventana, para recordarlos al cerrar (Spec 015 R9.5).
    if Settings and not mode.frames then Settings.track_window() end
    -- Conexión con el servidor (Spec 011 R6.4): sin dirección guardada no hace nada. No en capturas.
    if Screens and not mode.frames then require("src.net.online").get():update(dt) end
    if Screens then Screens.update(dt) end
    if Music then Music.update(dt) end
    if Sheet and Sheet.update then Sheet.update(dt) end
    if not mode.frames then return end
    mode.count = mode.count + 1
    if mode.count == mode.frames and mode.shot then
        love.graphics.captureScreenshot(mode.shot)
    elseif mode.count >= mode.frames + 5 then
        print("RUN OK frames=" .. mode.frames .. " save=" .. love.filesystem.getSaveDirectory())
        love.event.quit(0)
    end
end

function love.draw()
    if Sheet then
        Canvas.begin()
        Sheet.draw()
        Canvas.finish()
        return
    end
    if Screens then Screens.draw() end
end

function love.keypressed(key)
    -- F11 alterna la pantalla completa sin bordes en cualquier pantalla, también con la confirmación
    -- Sí/No abierta o escribiendo el nombre (Spec 015 R9.3).
    if key == require("src.data.options").fullscreen_key and Settings and Settings.video then
        require("src.save").save_options(Settings.toggle_fullscreen())
        return
    end
    -- Mientras se escribe (el nombre en Opciones), Esc, M y N son de la pantalla.
    if Screens and Screens.captures_text() then
        Screens.keypressed(key)
        return
    end
    -- Con la confirmación Sí/No abierta, toda tecla es suya: M y N no silencian nada y N es "No"
    -- (Spec 008 R7.1).
    if Screens and Confirm.active() then
        Screens.keypressed(key)
        return
    end
    -- Esc lo gestiona la pantalla (confirmación o volver); solo la calle cierra el juego.
    if key == "escape" then
        if Screens then Screens.keypressed(key) else love.event.quit(0) end
        return
    end
    if Sheet and Sheet.keypressed then Sheet.keypressed(key) end
    if Music and Music.enabled and Music.keypressed(key) then return end
    if Screens then Screens.keypressed(key) end
end

function love.textinput(text)
    if Screens then Screens.textinput(text) end
end

function love.mousepressed(x, y, button)
    if Screens then Screens.mousepressed(x, y, button) end
end

function love.mousereleased(x, y, button)
    if Screens then Screens.mousereleased(x, y, button) end
end

function love.mousemoved(x, y)
    if Screens then Screens.mousemoved(x, y) end
end
-- Al cerrar el juego se guardan modo, tamaño, posición y maximizada de la ventana (Spec 015 R9.5).
-- Solo al jugar: no en --test, --sim ni capturas.
function love.quit()
    if mode.kind == "game" and not mode.frames and Settings and Settings.video and Settings.current then
        Settings.track_window()
        require("src.save").save_options(Settings.current)
    end
end
