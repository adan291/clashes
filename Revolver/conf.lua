-- Configuración de LÖVE 11.5. Se ejecuta antes que main.lua.

local cli = arg and table.concat(arg, " ") or ""
local function has(flag)
    return cli:find(flag, 1, true) ~= nil
end

local headless = has("--test") or has("--sim") or has("--determinism") or has("--server") or has("--ping")
local scripted = headless or has("--frames")

function love.conf(t)
    t.version = "11.5"
    t.identity = "revolver"
    t.console = false
    t.window.title = "Revolver"
    t.window.width = 1280
    t.window.height = 720
    t.window.vsync = 1
    -- Spec 015 R9.2: redimensionable y maximizable; no baja del lienzo de 640x360.
    t.window.resizable = true
    t.window.minwidth = 640
    t.window.minheight = 360

    if headless then
        t.window = false
        t.modules.window = false
        t.modules.graphics = false
        t.modules.audio = false
        t.modules.sound = false
        t.modules.joystick = false
        t.modules.physics = false
    end
end

-- En modos automáticos, un error imprime la traza y sale con 1 en lugar de la pantalla azul.
-- conf.lua corre antes que main.lua, así que también cubre errores de sintaxis en main.lua.
if scripted then
    function love.errorhandler(msg)
        print("ERROR: " .. tostring(msg) .. debug.traceback("", 2))
        return function() return 1 end
    end
end
