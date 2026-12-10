-- La pared de trofeos del Polvorín (Spec 007 R3.5): los jefes vencidos, cada uno en su cartel con
-- las veces que lo has tumbado, y los aspectos desbloqueados (los que faltan, con lo que piden).
-- Datos de Stats.trophies con el guardado; esta pantalla solo los dibuja. Retroceso, Intro o clic
-- en "Volver": al Polvorín con la pared marcada.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Save = require("src.save")
local Stats = require("src.rules.stats")
local Unlocks = require("src.rules.unlocks")
local Rivals = require("src.data.rivals")
local Cosmetics = require("src.data.cosmetics")
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Weapons = require("src.data.weapons")

local M = {}

M.music_key = "select"
M.BACK = { x = 270, y = 334, w = 100, h = 20, label = "[Ret] Volver" }
M.ZONE = 5 -- la pared en el Polvorín
M.POSTER = { y = 34, w = 150, h = 128, xs = { 150, 340 } }
M.LAYER_NAMES = { hat = "Sombreros", outfit = "Ropa", weapon = "Acabados del arma" }

function M:enter(seed)
    self.seed = seed
    self.t = 0
    self.mx, self.my = nil, nil
    local p = Save.load_progress()
    self.trophies = { bosses = Stats.boss_trophies(p.stats), cosmetics = Unlocks.collection(p.unlocked) }
end

-- Texto bajo el cartel de un jefe.
function M.boss_line(b)
    if b.wins == 0 then return "Sin vencer" end
    return "Vencido " .. b.wins .. (b.wins == 1 and " vez" or " veces")
end

-- Texto de un aspecto: su nombre si está desbloqueado, si no lo que pide.
function M.cosmetic_line(c)
    local def = Cosmetics.by_id[c.id]
    if c.unlocked then return def.name end
    return def.name .. ": " .. Unlocks.describe(def.unlock)
end

-- Cuántos aspectos tienes de cuántos.
function M.count_line(list)
    local n = 0
    for _, c in ipairs(list) do if c.unlocked then n = n + 1 end end
    return "Aspectos: " .. n .. " de " .. #list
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

function M:update(dt)
    self.t = self.t + dt
end

local function rect(color, x, y, w, h, a)
    Style.color(color, a)
    love.graphics.rectangle("fill", x, y, w, h)
end

local function draw_poster(b, x, F, t)
    local P = M.POSTER
    local won = b.wins > 0
    rect("sombra", x + 3, P.y + 3, P.w, P.h, 0.6)
    rect(won and "papel_claro" or "papel_osc", x, P.y, P.w, P.h)
    Style.color("tinta")
    love.graphics.setLineStyle("rough")
    love.graphics.rectangle("line", x + 0.5, P.y + 0.5, P.w - 1, P.h - 1)
    rect("acero_claro", x + P.w / 2 - 2, P.y + 3, 4, 4) -- clavo
    love.graphics.setFont(F.small)
    Style.color(won and "sello" or "tinta_suave")
    love.graphics.printf(won and "CAZADO" or "SE BUSCA", x, P.y + 9, P.w, "center")
    -- retrato del jefe (oscuro si aún no lo has vencido)
    -- retrato de medio cuerpo en un marco (se recorta lo que sale)
    local scale = 2
    local frame = { x = x + 30, y = P.y + 22, w = P.w - 60, h = 72 }
    rect("papel_osc", frame.x, frame.y, frame.w, frame.h)
    local fx = math.floor(x + (P.w - Figures.W * scale) / 2)
    love.graphics.setScissor(frame.x, frame.y, frame.w, frame.h)
    Figure.draw(Figures.armed(b.id, Weapons.default), "idle", t, fx, frame.y - 4, scale, true)
    love.graphics.setScissor()
    if not won then rect("sombra", frame.x, frame.y, frame.w, frame.h, 0.75) end
    Style.color("tinta")
    love.graphics.rectangle("line", frame.x + 0.5, frame.y + 0.5, frame.w - 1, frame.h - 1)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(Rivals[b.id].name, x, P.y + P.h - 30, P.w, "center")
    Style.color(won and "sello" or "tinta_suave")
    love.graphics.printf(M.boss_line(b), x, P.y + P.h - 17, P.w, "center")
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local tr = self.trophies
    -- pared de tablas
    rect("madera", 0, 0, Canvas.W, Canvas.H)
    for x = 0, Canvas.W, 20 do rect("madera_osc", x, 0, 1, Canvas.H) end
    love.graphics.setFont(F.title)
    Style.color("sombra")
    love.graphics.printf("TROFEOS", 1, 7, Canvas.W, "center")
    Style.color("laton_claro")
    love.graphics.printf("TROFEOS", 0, 6, Canvas.W, "center")

    for i, b in ipairs(tr.bosses) do
        draw_poster(b, M.POSTER.xs[i] or (M.POSTER.xs[1] + (i - 1) * 190), F, self.t)
    end

    -- aspectos por capa, en tres columnas
    local box = { x = 16, y = 172, w = 608, h = 156 }
    Style.card(box, "laton", 1)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(M.count_line(tr.cosmetics), box.x, box.y + 3, box.w, "center")
    local colw = math.floor(box.w / #Cosmetics.LAYERS)
    for li, layer in ipairs(Cosmetics.LAYERS) do
        local cx = box.x + (li - 1) * colw + 8
        local y = box.y + 20
        Style.color("sello")
        love.graphics.print(M.LAYER_NAMES[layer] or layer, cx, y)
        y = y + 14
        for _, c in ipairs(tr.cosmetics) do
            if Cosmetics.by_id[c.id].layer == layer then
                Style.color(c.unlocked and "tinta" or "tinta_suave")
                local mark = c.unlocked and "* " or "- "
                local n = Style.wrap(mark .. M.cosmetic_line(c), cx, y, colw - 16, "left")
                y = y + n * Style.LINE + 4
            end
        end
    end

    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    Style.color("blanco")
    Canvas.finish()
end

return M
