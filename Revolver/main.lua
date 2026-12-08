-- Arranque y modos de ejecución.
--   (sin argumentos)          juego
--   --test                    pruebas, exit 1 si alguna falla
--   --sim N                   simulación con bot (tarea 7)
--   --frames N [--shot F]     arranca, captura en el fotograma N y sale con 0

local mode = { kind = "game", frames = nil, shot = nil, sims = 0, count = 0 }

local function parse(args)
    for i, a in ipairs(args) do
        if a == "--test" then mode.kind = "test" end
        if a == "--sim" then mode.kind = "sim"; mode.sims = tonumber(args[i + 1]) or 100 end
        if a == "--frames" then mode.frames = tonumber(args[i + 1]) end
        if a == "--shot" then mode.shot = args[i + 1] end
    end
end

local title_font, body_font

function love.load(args)
    parse(args)

    if mode.kind == "test" then
        local failed = require("tests.run").run_all()
        love.event.quit(failed > 0 and 1 or 0)
        return
    end

    if mode.kind == "sim" then
        print("Simulación: sin implementar (tarea 7).")
        love.event.quit(0)
        return
    end

    title_font = love.graphics.newFont(64)
    body_font = love.graphics.newFont(20)
end

function love.update(dt)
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
    if not title_font then return end
    local w, h = love.graphics.getDimensions()
    love.graphics.clear(0.18, 0.11, 0.08)
    love.graphics.setColor(0.95, 0.85, 0.6)
    love.graphics.setFont(title_font)
    love.graphics.printf("REVOLVER", 0, h / 2 - 60, w, "center")
    love.graphics.setFont(body_font)
    love.graphics.printf("Esqueleto (tarea 1). Esc para salir.", 0, h / 2 + 30, w, "center")
    love.graphics.setColor(1, 1, 1)
end

function love.keypressed(key)
    if key == "escape" then love.event.quit(0) end
end
