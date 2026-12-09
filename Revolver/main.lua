-- Arranque y modos de ejecución.
--   (sin argumentos)          juego
--   --test                    pruebas, exit 1 si alguna falla
--   --sim N                   simulación con bot
--   --frames N [--shot F]     arranca, captura en el fotograma N y sale con 0
--   --char ID --seed N        salta la selección: pantalla de carga de ese personaje (Espacio la
--                             cierra y empieza el duelo); --seed fija la semilla (1 con --frames)
--   --keys a,b,c              teclas que se pulsan al empezar (para capturas de estados concretos);
--                             "wait" termina la animación pendiente sin pulsar nada
--   --add a,b,c               con --char, añade esas balas a la cartuchera (capturas con la
--                             cartuchera llena)
--   --sprites                 hoja de prueba del estilo pixel (lienzo, paleta, sprites, fuentes)

local mode = { kind = "game", frames = nil, shot = nil, sims = 0, count = 0, char = nil, seed = nil, keys = {}, add = {} }

local function parse(args)
    for i, a in ipairs(args) do
        if a == "--test" then mode.kind = "test" end
        if a == "--sim" then mode.kind = "sim"; mode.sims = tonumber(args[i + 1]) or 100 end
        if a == "--frames" then mode.frames = tonumber(args[i + 1]) end
        if a == "--shot" then mode.shot = args[i + 1] end
        if a == "--char" then mode.char = args[i + 1] end
        if a == "--sprites" then mode.sheet = true end
        if a == "--seed" then mode.seed = tonumber(args[i + 1]) end
        if a == "--add" then
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.add[#mode.add + 1] = k end
        end
        if a == "--keys" then
            for k in (args[i + 1] or ""):gmatch("[^,]+") do mode.keys[#mode.keys + 1] = k end
        end
    end
end

local Screens
local Canvas, Sheet

function love.load(args)
    parse(args)

    if mode.sheet then
        -- Las pantallas aún no usan el lienzo (tareas 5 a 7); de momento solo la hoja de prueba.
        Canvas = require("src.ui.canvas")
        Canvas.init()
        Sheet = require("src.ui.sprite_sheet")
        Sheet.report()
        return
    end

    if mode.kind == "test" then
        local failed = require("tests.run").run_all()
        love.event.quit(failed > 0 and 1 or 0)
        return
    end

    if mode.kind == "sim" then
        print(require("src.rules.sim").format(require("src.rules.sim").run(mode.sims)))
        love.event.quit(0)
        return
    end

    local seed = mode.seed or (mode.frames and 1) or os.time()
    Screens = require("src.ui.screens")
    if mode.char then
        local run = require("src.rules.run").new(mode.char, seed)
        for _, id in ipairs(mode.add) do run.bandolier:add(id) end
        Screens.push(require("src.ui.load_view"), run, seed)
    else
        Screens.push(require("src.ui.select"), seed)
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
    if key == "escape" then love.event.quit(0) return end
    if Screens then Screens.keypressed(key) end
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