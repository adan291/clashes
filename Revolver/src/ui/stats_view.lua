-- La partitura del piano del Polvorín (Spec 007 R3.2; antes pizarra, D-122): tus números en tinta. Partidas, jefes
-- vencidos, mejor bala, rival que más te ha ganado y la mejor racha de cada personaje con cada
-- arma. Los números salen del guardado (src/save.lua) a través de Stats.board; esta pantalla solo
-- los dibuja. Retroceso, Intro o clic en "Volver": al Polvorín con el piano marcado.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Text = require("src.ui.text")
local Save = require("src.save")
local Stats = require("src.rules.stats")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")

local M = {}

M.music_key = "select"
M.BOARD = { x = 24, y = 14, w = 592, h = 304 }
M.BACK = { x = 270, y = 330, w = 100, h = 20, label = "[Ret] Volver" }
M.ZONE = 3 -- el piano en el Polvorín

function M:enter(seed)
    self.seed = seed
    self.mx, self.my = nil, nil
    self.board = Stats.board(Save.load_progress().stats)
end

local function times(n, one, many)
    return n .. " " .. (n == 1 and one or many)
end

-- Líneas del resumen (sin dibujar, para las pruebas): { etiqueta, valor }.
function M.summary(b)
    local bullet = b.bullet and (Text.bullet_name(b.bullet) .. " (" .. b.bullet_damage .. " de daño en total)")
        or "ninguna todavía"
    local nemesis = b.nemesis and (Rivals[b.nemesis].name .. " (" .. times(b.nemesis_wins, "vez", "veces") .. ")")
        or "nadie todavía"
    return {
        { "Partidas", tostring(b.games) },
        { "Jefes vencidos", tostring(b.bosses) },
        { "Mejor bala", bullet },
        { "Rival que más te ha ganado", nemesis },
    }
end

-- Celda de la tabla de rachas: "-" si nunca se ha jugado o no ganó ningún duelo.
function M.cell(n)
    return (n and n > 0) and tostring(n) or "-"
end

function M:back()
    Sfx.play("ui")
    Screens.switch(require("src.ui.polvorin_view"), self.seed, M.ZONE)
end

function M:keypressed(key)
    if key == "backspace" or key == "return" or key == "kpenter" or key == "space" then self:back() end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    if Style.inside(M.BACK, Style.to_canvas(x, y)) then self:back() end
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

local function chalk(a)
    Style.color("tinta", a)
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local B, b = M.BOARD, self.board
    -- pared de madera y partitura en el atril
    Style.color("madera")
    love.graphics.rectangle("fill", 0, 0, Canvas.W, Canvas.H)
    Style.color("madera_osc")
    love.graphics.rectangle("fill", B.x - 8, B.y - 8, B.w + 16, B.h + 16)
    Style.color("papel_claro")
    love.graphics.rectangle("fill", B.x, B.y, B.w, B.h)
    -- pentagrama en la franja libre de abajo, con unas notas
    chalk(0.25)
    for i = 0, 4 do love.graphics.rectangle("fill", B.x + 30, B.y + B.h - 44 + i * 6, B.w - 60, 1) end
    for i = 0, 9 do love.graphics.circle("fill", B.x + 70 + i * 52, B.y + B.h - 44 + ((i * 3) % 5) * 6, 3) end

    love.graphics.setFont(F.title)
    chalk()
    love.graphics.printf("TUS NÚMEROS", B.x, B.y + 8, B.w, "center")

    -- resumen
    love.graphics.setFont(F.body)
    local y = B.y + 40
    for _, line in ipairs(M.summary(b)) do
        chalk(0.75)
        love.graphics.print(line[1] .. ":", B.x + 30, y)
        chalk()
        love.graphics.print(line[2], B.x + 220, y)
        y = y + 16
    end
    if b.games == 0 then
        Style.color("sello")
        love.graphics.printf("Aún no hay partidas: juega El Camino en la barra, La Racha en la ruleta o el desafío del día.",
            B.x, y + 2, B.w, "center")
    end

    -- mejor racha por personaje y arma
    local ty = B.y + 128
    chalk(0.75)
    love.graphics.printf("Mejor racha por personaje y arma", B.x, ty, B.w, "center")
    local col0, colw = B.x + 40, 96
    local x0 = col0 + 150
    ty = ty + 18
    for i, w in ipairs(Weapons.order) do
        chalk()
        love.graphics.printf(Weapons[w].name, x0 + (i - 1) * colw, ty, colw, "center")
    end
    chalk(0.6)
    love.graphics.rectangle("fill", col0, ty + 15, x0 + colw * #Weapons.order - col0, 1)
    for r, row in ipairs(b.combos) do
        local ry = ty + 18 + (r - 1) * 18
        chalk()
        love.graphics.print(Characters[row.character].name, col0, ry)
        for i, w in ipairs(Weapons.order) do
            local n = row.streaks[w]
            if n > 0 then Style.color("sello") else chalk(0.5) end
            love.graphics.printf(M.cell(n), x0 + (i - 1) * colw, ry, colw, "center")
        end
    end

    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    Style.color("blanco")
    Canvas.finish()
end

return M
