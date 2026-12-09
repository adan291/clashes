-- Pantalla del duelo en el lienzo (Spec 002 R5.5): botones dentro de 640x360, clic con
-- coordenadas de ventana a escala 2 y ningún color suelto. Sin ventana: no se dibuja.
local t = require("tests.t")
local DuelView = require("src.ui.duel_view")
local Canvas = require("src.ui.canvas")
local Run = require("src.rules.run")

local S = {}

local function open(char, seed)
    local run = Run.new(char, seed)
    local events = run:close_and_spin()
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, seed)
    v:skip()
    return v, run
end

function S.test_botones_dentro_del_lienzo()
    for _, char in ipairs({ "chico", "tahur" }) do
        local v, run = open(char, 3)
        local list = v:buttons()
        t.truthy(#list >= 1, "hay botones en tu turno")
        for _, b in ipairs(list) do
            t.truthy(b.x >= 0 and b.y >= 0 and b.x + b.w <= Canvas.W and b.y + b.h <= Canvas.H, b.label)
        end
        if char == "tahur" then
            v:keypressed("r")
            v:skip()
            t.eq(run.duel.phase, "choose")
            t.eq(#v:buttons(), 2)
        end
    end
end

function S.test_clic_con_coordenadas_de_ventana()
    local v, run = open("chico", 5)
    local b = v:buttons()[1]
    t.eq(b.key, "space")
    local turn = run.duel.turn
    v:mousepressed(b.x * 2 + 3, b.y * 2 + 3, 1)
    t.truthy(run.duel.turn > turn, "el clic dispara")
    t.truthy(v:busy(), "la animación bloquea la entrada")
    t.eq(#v:buttons(), 0)
end

-- R5.2: ningún color suelto en src/ui/ (todos salen de src/data/palette.lua).
function S.test_sin_colores_sueltos_en_ui()
    local files = love.filesystem.getDirectoryItems("src/ui")
    local n = 0
    for _, name in ipairs(files) do
        if name:match("%.lua$") then
            local file = "src/ui/" .. name
            local src = love.filesystem.read(file)
            t.truthy(src, file)
            t.eq(src:find("setColor%(%s*[%d%.]"), nil, file .. ": setColor con números")
            t.eq(src:find("clear%(%s*[%d%.]"), nil, file .. ": clear con números")
            t.eq(src:find("{%s*%d*%.%d+%s*,%s*%d*%.%d+%s*,"), nil, file .. ": tabla de color con decimales")
            n = n + 1
        end
    end
    t.truthy(n >= 10, "se han revisado los archivos de src/ui/ (" .. n .. ")")
end

return S
