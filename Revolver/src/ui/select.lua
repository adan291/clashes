-- Pantalla de selección de personaje en el lienzo de 640x360. Empieza la partida: crea la Run
-- y pasa a la carga. Tarjetas en rejilla 2x2 (D-045). Teclas 1-4 o clic en la tarjeta
-- (coordenadas del lienzo).
local Screens = require("src.ui.screens")
local Run = require("src.rules.run")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Balance = require("src.data.run")
local Text = require("src.ui.text")
local Style = require("src.ui.style")
local Canvas = require("src.ui.canvas")
local Fonts = require("src.ui.fonts")
local Sprites = require("src.ui.sprites")
local Sfx = require("src.ui.sfx")
local Save = require("src.save")

local M = {}

-- Rejilla 2x2: columnas xs, filas ys; la tarjeta i va en la fila ceil(i/2), columna 1 o 2.
M.CARD = { w = 300, h = 122, xs = { 18, 322 }, ys = { 74, 202 } }
M.HINT_Y = 328
M.HINT = "Pulsa 1, 2, 3 o 4, o haz clic en una tarjeta. Qué hace cada bala: en la pantalla de carga."

-- Resumen de la racha en una línea, con el jefe y la curación de los datos.
function M.run_line()
    return "Racha hasta perder. Jefe cada " .. Rivals.bosses.every .. " duelos. Al ganar, +"
        .. Balance.heal_between_duels .. " salud y recompensa"
end

function M:enter(seed)
    self.seed = seed or os.time()
    self.mx, self.my = nil, nil
    self.best = Save.load_best()
end

-- Mejor racha guardada de un personaje (R6.1), en una línea.
function M.best_line(n)
    if not n or n <= 0 then return "Mejor racha: ninguna" end
    return "Mejor racha: " .. n .. (n == 1 and " duelo" or " duelos")
end

-- Tarjetas: una por personaje, en el orden de Characters.order (coordenadas del lienzo).
function M:cards()
    local C, list = M.CARD, {}
    for i, id in ipairs(Characters.order) do
        list[i] = { id = id, key = tostring(i), x = C.xs[(i - 1) % 2 + 1],
            y = C.ys[math.floor((i - 1) / 2) + 1], w = C.w, h = C.h }
    end
    return list
end

function M:choose(id)
    Sfx.play("ui")
    local run = Run.new(id, self.seed)
    Screens.switch(require("src.ui.load_view"), run, self.seed)
end

function M:keypressed(key)
    for _, c in ipairs(self:cards()) do
        if c.key == key then return self:choose(c.id) end
    end
end

function M:pointer_down(x, y)
    for _, c in ipairs(self:cards()) do
        if Style.inside(c, x, y) then return self:choose(c.id) end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(Style.to_canvas(x, y))
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

-- Balas distintas de la cartuchera con cuántas hay, en orden de aparición.
function M.bandolier_summary(list)
    local out, at = {}, {}
    for _, id in ipairs(list) do
        if at[id] then
            out[at[id]].n = out[at[id]].n + 1
        else
            out[#out + 1] = { id = id, n = 1 }
            at[id] = #out
        end
    end
    return out
end

local function draw_card(c, F, hover, best)
    local ch = Characters[c.id]
    local L = Style.LINE
    Style.card(c, hover and "sello" or "tinta", hover and 2 or 1)
    local x0 = c.x + 8

    -- Tecla y nombre a la izquierda, salud a la derecha
    love.graphics.setFont(F.name)
    Style.color("sello")
    love.graphics.print("[" .. c.key .. "]", x0, c.y + 6)
    Style.color("tinta")
    love.graphics.print(ch.name, x0 + 40, c.y + 6)
    love.graphics.setFont(F.body)
    Style.color("sello")
    love.graphics.printf("Salud " .. ch.hp, c.x, c.y + 8, c.w - 8, "right")

    -- Regla propia (hasta dos líneas)
    Style.color("tinta")
    Style.wrap("Regla propia: " .. ch.trait_text .. ".", x0, c.y + 26, c.w - 16, "left")

    -- Carga inicial (izquierda): las 6 recámaras en orden con su número
    local cx, cy = x0, c.y + 54
    Style.color("tinta_suave")
    love.graphics.print("Carga inicial", cx, cy)
    for slot = 1, 6 do
        local x = cx + (slot - 1) * 22
        Style.chamber(x, cy + 14, 1, ch.bullets[slot] or nil)
        local double = slot == 1 and ch.trait == "double_first_slot"
        Style.color(double and "sello" or "tinta_suave")
        love.graphics.printf(double and "1x2" or tostring(slot), x - 2, cy + 34, 23, "center")
    end
    -- Mejor racha guardada, bajo la carga inicial
    Style.color(best and best > 0 and "sello" or "tinta_suave")
    love.graphics.print(M.best_line(best), cx, c.y + c.h - 18)

    -- Cartuchera (derecha): cuántas de cada bala, con su icono
    local bx = c.x + 156
    Style.color("tinta_suave")
    love.graphics.print("Cartuchera: " .. #ch.bandolier .. " de " .. Balance.bandolier_max, bx, cy)
    local y = cy + 14
    for _, e in ipairs(M.bandolier_summary(ch.bandolier)) do
        Sprites.draw("icon_" .. Sprites.ICON_OF[e.id], bx, y + 2, 1)
        Style.color("tinta")
        love.graphics.print(e.n .. " x " .. Text.bullet_name(e.id), bx + 13, y)
        y = y + L
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()

    love.graphics.setFont(F.name)
    Style.color("tinta_suave")
    love.graphics.printf("REVOLVER", 0, 16, Canvas.W, "center")
    love.graphics.setFont(F.title)
    Style.color("sello")
    love.graphics.printf("ELIGE PERSONAJE", 0, 32, Canvas.W, "center")
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(M.run_line(), 16, 58, Canvas.W - 32, "center")

    for _, c in ipairs(self:cards()) do
        draw_card(c, F, Style.inside(c, self.mx, self.my), (self.best or {})[c.id])
    end
    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    love.graphics.printf(M.HINT, 16, M.HINT_Y, Canvas.W - 32, "center")

    Style.color("blanco")
    Canvas.finish()
end

return M
