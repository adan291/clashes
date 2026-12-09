-- Pantalla final de la partida en el lienzo de 640x360: sello de resultado, resumen, tu tambor y
-- "Otra partida" (Intro o clic).
local Screens = require("src.ui.screens")
local Style = require("src.ui.style")
local Canvas = require("src.ui.canvas")
local Fonts = require("src.ui.fonts")
local Text = require("src.ui.text")
local Rivals = require("src.data.rivals")
local Sfx = require("src.ui.sfx")

local M = {}

M.BUTTON = { x = 220, y = 294, w = 200, h = 22 }

function M:enter(run, seed)
    self.run = run
    self.seed = seed
    self.mx, self.my = nil, nil
end

-- Texto del resultado, sin dibujar (se prueba en tests/test_flow.lua).
function M:summary()
    local run = self.run
    local rival = Rivals[run.rival_id].name
    if run.result == "won" then
        return "HAS GANADO LA PARTIDA",
            "Has vencido a " .. rival .. " en el duelo " .. run.duel_index .. " de " .. #Rivals.order
            .. " y terminas con " .. run.hp .. " de " .. run.character.hp .. " de salud."
    end
    return "HAS PERDIDO",
        rival .. " te ha ganado en el duelo " .. run.duel_index .. " de " .. #Rivals.order .. "."
end

function M:buttons()
    local B = M.BUTTON
    return { { key = "return", label = "[Intro] Otra partida", x = B.x, y = B.y, w = B.w, h = B.h } }
end

function M:again()
    Sfx.play("ui")
    Screens.switch(require("src.ui.select"), self.seed + 1)
end

function M:keypressed(key)
    if key == "kpenter" then key = "return" end
    if key == "return" then self:again() end
end

function M:pointer_down(x, y)
    if Style.inside(self:buttons()[1], x, y) then self:again() end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(Style.to_canvas(x, y))
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local run = self.run
    local headline, detail = self:summary()
    Style.poster()

    -- Sello: Silkscreen x4 si cabe, si no x3.
    local font = F.banner:getWidth(headline) + 16 <= 600 and F.banner or F.title
    local y = Style.stamp(headline, 20, 600, 28, font, run.result == "won" and "sello" or "tinta")
    love.graphics.setFont(F.body)
    Style.color("tinta")
    local n = Style.wrap(detail, 60, y + 12, 520, "center")

    -- Tu tambor al final
    love.graphics.setFont(F.name)
    Style.color("tinta")
    local ty = math.max(y + 12 + n * Style.LINE + 14, 132)
    love.graphics.printf(run.character.name, 0, ty, Canvas.W, "center")
    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    love.graphics.printf("Tu tambor al final de la partida", 0, ty + 20, Canvas.W, "center")
    local cy = ty + 38
    for slot = 1, 6 do
        local x = 114 + (slot - 1) * 71
        local bullet = run.bullets[slot] or nil
        Style.chamber(x, cy, 3, bullet)
        Style.color("tinta_suave")
        love.graphics.printf(slot .. ". " .. Text.bullet_name(bullet), x - 14, cy + 60, 85, "center")
    end
    Style.color("tinta_suave")
    love.graphics.printf("Cartuchera: " .. run.bandolier:size() .. " balas.", 0, cy + 76, Canvas.W, "center")

    local b = self:buttons()[1]
    Style.button(b, F.body, Style.inside(b, self.mx, self.my))
    Style.color("tinta_suave")
    love.graphics.printf("Esc para salir", 0, 326, Canvas.W, "center")

    Style.color("blanco")
    Canvas.finish()
end

return M
