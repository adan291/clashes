-- Créditos (Spec 007 R1.3), desde el letrero de la calle. Retroceso, C, Intro o clic en Volver
-- devuelven a la calle.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Credits = require("src.data.credits")

local M = {}

M.music_key = "select"
M.BACK = { x = 476, y = 318, w = 140, h = 22, label = "[C] Volver" }

function M:enter(seed)
    self.seed = seed
end

function M:back()
    Sfx.play("ui")
    Screens.switch(require("src.ui.street_view"), self.seed)
end

function M:keypressed(key)
    if key == "backspace" or key == "c" or key == "return" or key == "kpenter" then self:back() end
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local cx, cy = Style.to_canvas(x, y)
    if Style.inside(M.BACK, cx, cy) then self:back() end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()
    Style.stamp("CRÉDITOS", 8, 620, 20, F.title, "sello")
    local y = 58
    for _, b in ipairs(Credits.blocks) do
        love.graphics.setFont(F.name)
        Style.color("sello")
        love.graphics.print(b[1]:upper(), 32, y)
        y = y + 18
        love.graphics.setFont(F.body)
        Style.color("tinta")
        for _, line in ipairs(b[2]) do
            y = y + Style.wrap(line, 40, y, 568) * Style.LINE
        end
        y = y + 8
    end
    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    Style.color("blanco")
    Canvas.finish()
end

return M
