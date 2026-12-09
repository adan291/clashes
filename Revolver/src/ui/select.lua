-- Pantalla de selección de personaje en el lienzo de 640x360. Empieza la partida: crea la Run
-- y pasa a la carga. Teclas 1/2 o clic en la tarjeta (coordenadas del lienzo).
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

local M = {}

M.CARD = { y = 76, w = 294, h = 264, xs = { 20, 326 } }

-- Resumen de la partida en una línea, con los rivales y la curación de los datos.
function M.run_line()
    local r1 = Rivals[Rivals.order[1]].name
    local r2 = Rivals[Rivals.order[2]].name
    return "Partida: carga tu tambor > duelo con " .. r1 .. " > recompensa (+"
        .. Balance.heal_between_duels .. " salud) > duelo con " .. r2
end

function M:enter(seed)
    self.seed = seed or os.time()
    self.mx, self.my = nil, nil
end

-- Tarjetas: una por personaje, en el orden de Characters.order (coordenadas del lienzo).
function M:cards()
    local C, list = M.CARD, {}
    for i, id in ipairs(Characters.order) do
        list[i] = { id = id, key = tostring(i), x = C.xs[i], y = C.y, w = C.w, h = C.h }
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

local function draw_card(c, F, hover)
    local ch = Characters[c.id]
    local L = Style.LINE
    Style.card(c, hover and "sello" or "tinta", hover and 2 or 1)

    love.graphics.setFont(F.name)
    Style.color("tinta")
    love.graphics.printf(ch.name, c.x, c.y + 6, c.w, "center")
    love.graphics.setFont(F.body)
    Style.color("sello")
    love.graphics.printf("Salud " .. ch.hp, c.x, c.y + 24, c.w, "center")
    Style.color("tinta")
    love.graphics.print("Regla propia:", c.x + 10, c.y + 38)
    Style.color("tinta_suave")
    Style.wrap(ch.trait_text .. ".", c.x + 10, c.y + 50, c.w - 20, "left")

    -- Carga inicial: las 6 recámaras en orden con su número
    Style.color("tinta")
    love.graphics.print("Carga inicial (tu tambor)", c.x + 10, c.y + 66)
    for slot = 1, 6 do
        local x = c.x + 10 + (slot - 1) * 46
        Style.chamber(x, c.y + 80, 2, ch.bullets[slot] or nil)
        Style.color(slot == 1 and ch.trait == "double_first_slot" and "sello" or "tinta_suave")
        local label = tostring(slot)
        if slot == 1 and ch.trait == "double_first_slot" then label = "1 x2" end
        love.graphics.printf(label, x - 4, c.y + 118, 46, "center")
    end

    -- Cartuchera: cuántas de cada bala y qué hace
    Style.color("tinta")
    love.graphics.print("Cartuchera (todas tus balas): " .. #ch.bandolier .. " de " .. Balance.bandolier_max,
        c.x + 10, c.y + 134)
    local y = c.y + 148
    for _, e in ipairs(M.bandolier_summary(ch.bandolier)) do
        Sprites.draw("icon_" .. Sprites.ICON_OF[e.id], c.x + 10, y + 2, 1)
        Style.color("tinta")
        y = y + Style.wrap(e.n .. " x " .. Text.bullet_name(e.id) .. ": " .. Text.bullet_desc(e.id),
            c.x + 24, y, c.w - 34, "left") * L
    end

    local b = { label = "[" .. c.key .. "] Jugar con " .. ch.name, x = c.x + (c.w - 180) / 2,
        y = c.y + c.h - 28, w = 180, h = 20 }
    Style.button(b, F.body, hover)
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
        draw_card(c, F, Style.inside(c, self.mx, self.my))
    end

    Style.color("blanco")
    Canvas.finish()
end

return M
