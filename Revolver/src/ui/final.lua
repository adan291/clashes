-- Pantalla final de la partida: resultado, resumen y "Otra partida".
local Screens = require("src.ui.screens")
local Style = require("src.ui.style")
local Rivals = require("src.data.rivals")

local M = {}

local BUTTON = { x = 470, y = 560, w = 340, h = 70 }

function M:enter(run, seed)
    self.run = run
    self.seed = seed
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
    return { { key = "return", label = "[Intro] Otra partida", x = BUTTON.x, y = BUTTON.y, w = BUTTON.w, h = BUTTON.h } }
end

function M:again()
    Screens.switch(require("src.ui.select"), self.seed + 1)
end

function M:keypressed(key)
    if key == "kpenter" then key = "return" end
    if key == "return" then self:again() end
end

function M:mousepressed(x, y, button)
    if button == 1 and Style.inside(self:buttons()[1], x, y) then self:again() end
end

function M:draw()
    local C, f = Style.C, Style.fonts()
    local run = self.run
    local headline, detail = self:summary()
    love.graphics.clear(C.bg[1], C.bg[2], C.bg[3])
    love.graphics.setFont(f.huge)
    Style.color(run.result == "won" and C.pointer or C.hp)
    love.graphics.printf(headline, 0, 110, 1280, "center")
    love.graphics.setFont(f.mid)
    Style.color(C.ink)
    love.graphics.printf(detail, 140, 200, 1000, "center")

    love.graphics.setFont(f.body)
    Style.color(C.dim)
    love.graphics.printf(run.character.name .. ": tu tambor al final de la partida", 0, 300, 1280, "center")
    for slot = 1, 6 do
        local x = 260 + (slot - 1) * 152
        Style.draw_chamber(x, 390, 40, run.bullets[slot] or nil)
        love.graphics.setFont(f.small)
        Style.color(C.dim)
        love.graphics.printf(tostring(slot), x - 20, 438, 40, "center")
    end

    Style.draw_button(self:buttons()[1], true)
    love.graphics.setFont(f.small)
    Style.color(C.faint)
    love.graphics.printf("Esc para salir", 0, 650, 1280, "center")
    love.graphics.setColor(1, 1, 1, 1)
end

return M
