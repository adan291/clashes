-- Pantalla de selección de personaje. Empieza la partida: crea la Run y pasa al duelo.
local Screens = require("src.ui.screens")
local Run = require("src.rules.run")
local Characters = require("src.data.characters")
local Text = require("src.ui.text")
local Style = require("src.ui.style")

local M = {}

local CARD = { y = 190, w = 520, h = 450, xs = { 100, 660 } }

function M:enter(seed)
    self.seed = seed or os.time()
end

-- Tarjetas: una por personaje, en el orden de Characters.order.
function M:cards()
    local list = {}
    for i, id in ipairs(Characters.order) do
        list[i] = { id = id, key = tostring(i), x = CARD.xs[i], y = CARD.y, w = CARD.w, h = CARD.h }
    end
    return list
end

function M:choose(id)
    local run, events = Run.new(id, self.seed)
    Screens.switch(require("src.ui.duel_view"), run, events, self.seed)
end

function M:keypressed(key)
    for _, c in ipairs(self:cards()) do
        if c.key == key then return self:choose(c.id) end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    for _, c in ipairs(self:cards()) do
        if Style.inside(c, x, y) then return self:choose(c.id) end
    end
end

function M:draw()
    local C, f = Style.C, Style.fonts()
    love.graphics.clear(C.bg[1], C.bg[2], C.bg[3])
    love.graphics.setFont(f.huge)
    Style.color(C.ink)
    love.graphics.printf("REVOLVER", 0, 50, 1280, "center")
    love.graphics.setFont(f.mid)
    Style.color(C.dim)
    love.graphics.printf("Elige a tu pistolero. Dos duelos; entre ellos recuperas " .. require("src.data.run").heal_between_duels .. " de salud.", 0, 122, 1280, "center")

    local mx, my = love.mouse.getPosition()
    for _, c in ipairs(self:cards()) do
        local ch = Characters[c.id]
        local hover = Style.inside(c, mx, my)
        Style.color(C.panel)
        love.graphics.rectangle("fill", c.x, c.y, c.w, c.h, 10)
        Style.color(hover and C.pointer or C.button_edge)
        love.graphics.setLineWidth(hover and 5 or 2)
        love.graphics.rectangle("line", c.x, c.y, c.w, c.h, 10)
        love.graphics.setLineWidth(1)

        love.graphics.setFont(f.big)
        Style.color(C.ink)
        love.graphics.printf(ch.name, c.x, c.y + 18, c.w, "center")
        love.graphics.setFont(f.mid)
        Style.color(C.hp)
        love.graphics.printf("Salud " .. ch.hp, c.x, c.y + 66, c.w, "center")
        love.graphics.setFont(f.body)
        Style.color(C.pointer)
        love.graphics.printf(ch.trait_text, c.x + 30, c.y + 110, c.w - 60, "center")

        -- Tambor: las 6 recámaras en orden, con su nombre debajo.
        love.graphics.setFont(f.small)
        Style.color(C.dim)
        love.graphics.printf("Tambor, recámaras 1 a 6", c.x, c.y + 168, c.w, "center")
        for slot = 1, 6 do
            local x = c.x + 55 + (slot - 1) * 82
            local bullet = ch.bullets[slot]
            Style.draw_chamber(x, c.y + 230, 31, bullet)
            love.graphics.setFont(f.small)
            Style.color(C.dim)
            love.graphics.printf(tostring(slot), x - 20, c.y + 268, 40, "center")
        end

        -- Qué hace cada bala distinta del tambor
        local seen, y = {}, c.y + 300
        love.graphics.setFont(f.small)
        for slot = 1, 6 do
            local b = ch.bullets[slot]
            if b and not seen[b] then
                seen[b] = true
                Style.color(C.ink)
                love.graphics.printf(Text.bullet_name(b) .. ": " .. Text.bullet_desc(b), c.x + 30, y, c.w - 60, "left")
                y = y + 22
            end
        end

        love.graphics.setFont(f.mid)
        Style.color(C.pointer)
        love.graphics.printf("[" .. c.key .. "] Elegir", c.x, c.y + c.h - 40, c.w, "center")
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return M
