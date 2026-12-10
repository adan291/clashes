-- Arranque y modos de ejecución.
--   (sin argumentos)          juego
--   --test                    pruebas, exit 1 si alguna falla
--   --sim N                   simulación con bot
--   --frames N [--shot F]     arranca, captura en el fotograma N y sale con 0
--   --char ID --seed N        salta la selección: pantalla de carga de ese personaje (Espacio la
--                             cierra y empieza el duelo); --seed fija la semilla (1 con --frames)
--   --weapon ID               con --char, el arma (revolver, shotgun, carbine, gatling); sin bloqueo
--   --keys a,b,c              teclas que se pulsan al empezar (para capturas de estados concretos);
--                             "wait" termina la animación pendiente sin pulsar nada
--   --add a,b,c               con --char, añade esas balas a la cartuchera (capturas con la
--                             cartuchera llena)
--   --event ID                con --char, abre ese evento del camino (vendedor, diligencia, saloon,
--                             enterrador) tras el duelo 1: busca desde --seed la primera semilla
--                             en la que el bot gana el duelo 1 y sale ese evento (solo capturas)
--   --duel N [--cond ID]      con --char, el bot juega hasta la carga del duelo N (con esa
--                             condición si se pide); busca desde --seed (solo capturas)
--   --reward                  con --duel N, abre la recompensa tras ganar el duelo N-1
--   --final                   con --char, el bot juega la racha entera y abre la pantalla final
--   --pvp                     con --char, el bot gana un reto PvP a un Most Wanted y se abre la
--                             recompensa de 4 balas; S la pasa y vuelve a La Horca (solo capturas)
--   --savefile F              usa F (carpeta de guardado) para la mejor racha en vez de best.txt
--                             (capturas sin tocar la marca real)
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
        if a == "--frames" then mode.frames = tonumber(args[i + 1]) end
        if a == "--shot" then mode.shot = args[i + 1] end
        if a == "--char" then mode.char = args[i + 1] end
        if a == "--weapon" then mode.weapon = args[i + 1] end
        if a == "--sprites" then mode.sheet = true end
        if a == "--figures" then mode.sheet = "figures" end
        if a == "--seed" then mode.seed = tonumber(args[i + 1]) end
        if a == "--event" then mode.event = args[i + 1] end
        if a == "--duel" then mode.duel = tonumber(args[i + 1]) end
        if a == "--cond" then mode.cond = args[i + 1] end
        if a == "--reward" then mode.reward = true end
        if a == "--final" then mode.final = true end
        if a == "--pvp" then mode.pvp = true end
        if a == "--savefile" then mode.savefile = args[i + 1] end
        if a == "--add" then
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.add[#mode.add + 1] = k end
        end
        if a == "--keys" then
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.keys[#mode.keys + 1] = k end
        end
    end
end

local Screens, Music
local Canvas, Sheet
local Confirm

function love.load(args)
    parse(args)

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

    if mode.kind == "sim" then
        local Sim = require("src.rules.sim")
        -- Spec 006 R3.4: por personaje y arma; el bot aleatorio, para comparar, en las 4 también.
        local order = require("src.data.weapons").order
        local report = Sim.run(mode.sims, false, order)
        print(Sim.format(report, Sim.run(mode.sims, true, order)))
        print(Sim.format_matrix(report))
        -- Spec 007 R4.7: racha PvP con el bot contra los pistoleros del pueblo.
        print(Sim.format_pvp(Sim.run_pvp(mode.sims, order)))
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
    local Settings = require("src.settings")
    Settings.video = not mode.frames
    Settings.apply(require("src.save").load_options())
    if mode.char and mode.event then
        -- Solo capturas: partida real hasta el evento pedido (el bot juega el duelo 1).
        local Run, Bot = require("src.rules.run"), require("src.rules.bot")
        local run
        for s = seed, seed + 5000 do
            local r = Run.new(mode.char, mode.weapon, s)
            for _, id in ipairs(mode.add) do r.bandolier:add(id) end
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
    elseif mode.char and mode.duel then
        -- Solo capturas: el bot juega hasta la carga del duelo pedido (con esa condición si se
        -- pide) o, con --reward, hasta la recompensa del duelo anterior (pasa el evento).
        local Run, Bot = require("src.rules.run"), require("src.rules.bot")
        local found
        for s = seed, seed + 5000 do
            local r = Run.new(mode.char, mode.weapon, s)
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
        Screens.push(require(mode.reward and "src.ui.reward" or "src.ui.load_view"), found, seed)
    elseif mode.char then
        local run = require("src.rules.run").new(mode.char, mode.weapon, seed)
        for _, id in ipairs(mode.add) do run.bandolier:add(id) end
        Screens.push(require("src.ui.load_view"), run, seed)
    else
        Screens.push(require("src.ui.street_view"), seed)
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
    -- Con --frames el tiempo avanza 1/60 por fotograma: la captura sale siempre en el mismo
    -- momento de la animación, vaya la máquina a los fotogramas que vaya.
    if mode.frames then dt = 1 / 60 end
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