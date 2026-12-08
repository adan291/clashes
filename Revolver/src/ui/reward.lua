-- Pantalla de recompensa: 1 de 3 balas en la recámara que elija el jugador, o pasar.
-- Dos pasos: primero la bala (1 a 3), luego la recámara (1 a 6). Retroceso vuelve atrás, S pasa.
local Screens = require("src.ui.screens")
local Text = require("src.ui.text")
local Style = require("src.ui.style")
local Rivals = require("src.data.rivals")

local M = {}

local CARD = { y = 170, w = 360, h = 170, xs = { 80, 460, 840 } }
local SLOT = { y = 480, r = 44, x0 = 250, dx = 156 }
local SKIP = { x = 490, y = 620, w = 300, h = 56 }

function M:enter(run, seed)
    self.run = run
    self.seed = seed
    self.options = run:reward_options()
    self.picked = nil
end

-- Elementos pulsables según el paso. kind = "bullet" (id), "slot" (n) o "skip".
function M:targets()
    local list = {}
    if not self.picked then
        for i, id in ipairs(self.options) do
            list[#list + 1] = { kind = "bullet", id = id, key = tostring(i), x = CARD.xs[i], y = CARD.y, w = CARD.w, h = CARD.h }
        end
    else
        for slot = 1, 6 do
            local cx = SLOT.x0 + (slot - 1) * SLOT.dx
            list[#list + 1] = { kind = "slot", slot = slot, key = tostring(slot),
                x = cx - SLOT.r - 10, y = SLOT.y - SLOT.r - 10, w = SLOT.r * 2 + 20, h = SLOT.r * 2 + 20 }
        end
    end
    list[#list + 1] = { kind = "skip", key = "s", x = SKIP.x, y = SKIP.y, w = SKIP.w, h = SKIP.h,
        label = "[S] Pasar sin cambiar" }
    return list
end

function M:activate(t)
    if t.kind == "bullet" then
        self.picked = t.id
    elseif t.kind == "slot" then
        self:finish(self.run:choose_reward(self.picked, t.slot))
    else
        self:finish(self.run:skip_reward())
    end
end

function M:finish(events)
    Screens.switch(require("src.ui.duel_view"), self.run, events, self.seed)
end

function M:keypressed(key)
    if key == "backspace" and self.picked then
        self.picked = nil
        return
    end
    for _, t in ipairs(self:targets()) do
        if t.key == key then return self:activate(t) end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    for _, t in ipairs(self:targets()) do
        if Style.inside(t, x, y) then return self:activate(t) end
    end
end

function M:draw()
    local C, f = Style.C, Style.fonts()
    local run = self.run
    love.graphics.clear(C.bg[1], C.bg[2], C.bg[3])
    love.graphics.setFont(f.title)
    Style.color(C.pointer)
    love.graphics.printf("HAS GANADO EL DUELO", 0, 24, 1280, "center")
    love.graphics.setFont(f.body)
    Style.color(C.dim)
    love.graphics.printf("Recuperas " .. (run.healed or 0) .. " de salud: " .. run.hp .. " / " .. run.character.hp .. ". Siguiente rival: "
        .. Rivals[Rivals.order[run.duel_index + 1]].name .. ".",
        0, 78, 1280, "center")
    love.graphics.setFont(f.mid)
    Style.color(C.ink)
    love.graphics.printf(self.picked and "Elige la recámara que sustituye" or "Elige una bala nueva", 0, 118, 1280, "center")

    local mx, my = love.mouse.getPosition()

    -- Balas ofrecidas (la elegida queda resaltada; las demás se apagan)
    for i, id in ipairs(self.options) do
        local x = CARD.xs[i]
        local chosen = self.picked == id
        local hover = not self.picked and Style.inside({ x = x, y = CARD.y, w = CARD.w, h = CARD.h }, mx, my)
        Style.color(C.panel, (self.picked and not chosen) and 0.45 or 1)
        love.graphics.rectangle("fill", x, CARD.y, CARD.w, CARD.h, 10)
        Style.color((chosen or hover) and C.pointer or C.button_edge, (self.picked and not chosen) and 0.35 or 1)
        love.graphics.setLineWidth((chosen or hover) and 5 or 2)
        love.graphics.rectangle("line", x, CARD.y, CARD.w, CARD.h, 10)
        love.graphics.setLineWidth(1)
        Style.draw_chamber(x + 60, CARD.y + 62, 36, id)
        love.graphics.setFont(f.mid)
        Style.color(C.ink, (self.picked and not chosen) and 0.45 or 1)
        love.graphics.print(Text.bullet_name(id), x + 112, CARD.y + 30)
        love.graphics.setFont(f.body)
        Style.color(C.dim, (self.picked and not chosen) and 0.45 or 1)
        love.graphics.printf(Text.bullet_desc(id), x + 112, CARD.y + 64, CARD.w - 126, "left")
        if not self.picked then
            love.graphics.setFont(f.mid)
            Style.color(C.pointer)
            love.graphics.printf("[" .. i .. "] Elegir", x, CARD.y + CARD.h - 44, CARD.w, "center")
        end
    end

    -- Tu tambor
    love.graphics.setFont(f.body)
    Style.color(C.dim)
    love.graphics.printf(self.picked
        and ("Colocar " .. Text.bullet_name(self.picked) .. " en:  (Retroceso para cambiar de bala)")
        or "Tu tambor, en orden (gira al empezar cada duelo, el orden se conserva)",
        0, 366, 1280, "center")
    for slot = 1, 6 do
        local cx = SLOT.x0 + (slot - 1) * SLOT.dx
        local bullet = run.bullets[slot] or nil
        local hover = self.picked and Style.inside(
            { x = cx - SLOT.r - 10, y = SLOT.y - SLOT.r - 10, w = SLOT.r * 2 + 20, h = SLOT.r * 2 + 20 }, mx, my)
        Style.draw_chamber(cx, SLOT.y, SLOT.r, bullet, hover and C.pointer or nil)
        love.graphics.setFont(f.body)
        Style.color(C.dim)
        love.graphics.printf(Text.bullet_name(bullet), cx - 70, SLOT.y + SLOT.r + 12, 140, "center")
        if self.picked then
            Style.color(C.pointer)
            love.graphics.printf("[" .. slot .. "]", cx - 40, SLOT.y - SLOT.r - 36, 80, "center")
        else
            love.graphics.setFont(f.small)
            love.graphics.printf(tostring(slot), cx - 40, SLOT.y - SLOT.r - 32, 80, "center")
        end
    end

    local skip = self:targets()[#self:targets()]
    Style.draw_button(skip, false)
    love.graphics.setColor(1, 1, 1, 1)
end

return M
