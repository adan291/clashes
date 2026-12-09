-- Pantalla de carga (Spec 002 R4): el tambor abierto y la cartuchera en fila. El jugador mete
-- las balas en las recámaras y pulsa "Cerrar y girar". Se dibuja en el lienzo de 640x360.
--
-- Reglas: solo la API de la carga (run:loadout(): place, clear, bullets, left_out) y
-- run:close_and_spin(). La pantalla guarda además de qué hueco de la cartuchera salió cada
-- recámara (self.from), para que desaparezca de la fila el cartucho que el jugador movió.
--
-- Ratón: arrastrar una bala a una recámara (si estaba cargada, la anterior vuelve a la
-- cartuchera); clic en una bala = primera recámara libre; clic en una recámara cargada = vuelve.
-- Teclado: 1-9/0 eligen bala de la cartuchera y luego 1-6 la recámara; Retroceso cancela la bala
-- elegida o, si no hay, vacía la recámara seleccionada (flechas para moverla); Espacio cierra.
--
-- La lógica trabaja en coordenadas del lienzo (pointer_down/move/up) y no usa love.*: se prueba
-- sin ventana. Solo draw y la conversión del ratón tocan love.graphics.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Palette = require("src.data.palette")
local Sprites = require("src.ui.sprites")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Text = require("src.ui.text")
local Rivals = require("src.data.rivals")
local Balance = require("src.data.run")
local Style = require("src.ui.style")

local M = {}

local SLOTS = 6

-- Disposición en píxeles del lienzo.
M.L = {
    drum = { x = 40, y = 72, scale = 3 },     -- sprite del tambor (81x81) x3
    chamber_r = 29,                            -- radio para acertar en una recámara
    belt = { x = 300, y = 92, w = 322, h = 52 }, -- correa de la cartuchera
    loop = { x0 = 307, dx = 31, y = 98, w = 18, h = 40 }, -- hueco de cada cartucho (x2)
    info = { x = 300, y = 196, w = 322, h = 56 },
    button = { x = 432, y = 312, w = 190, h = 26 },
    health = { y = 45, w = 140, h = 15 },    -- barra de salud tras "Duelo N de M contra ..."
}

M.FX_TIME = 0.3   -- animación de entrada de una bala
M.DROP_TIME = 0.12 -- parte en la que el cartucho baja a la recámara
M.MSG_TIME = 2.5
M.DRAG_MIN = 3    -- píxeles del lienzo para que una pulsación cuente como arrastre

-- Geometría -----------------------------------------------------------------------------------

-- Centro de la recámara i en el lienzo.
function M.chamber_center(i)
    local D, s = M.L.drum, M.L.drum.scale
    local c = (Sprites.DRUM.size - 1) / 2
    local ox, oy = Sprites.chamber_offset(i)
    return D.x + (c + ox) * s + s / 2, D.y + (c + oy) * s + s / 2
end

-- Rectángulo del hueco p de la cartuchera.
function M.loop_rect(p)
    local L = M.L.loop
    return { x = L.x0 + (p - 1) * L.dx, y = L.y, w = L.w, h = L.h }
end

local function inside(r, x, y)
    return x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h
end

function M.slot_at(x, y)
    for i = 1, SLOTS do
        local cx, cy = M.chamber_center(i)
        local dx, dy = x - cx, y - cy
        if dx * dx + dy * dy <= M.L.chamber_r * M.L.chamber_r then return i end
    end
    return nil
end

function M:bullet_at(x, y)
    for p = 1, self.run.bandolier:size() do
        local r = M.loop_rect(p)
        -- un poco de margen arriba y abajo (número incluido)
        if inside({ x = r.x - 2, y = r.y - 4, w = r.w + 4, h = r.h + 20 }, x, y) then return p end
    end
    return nil
end

function M.on_button(x, y)
    return inside(M.L.button, x, y)
end

-- Estado ------------------------------------------------------------------------------------

function M:enter(run, seed)
    self.run = run
    self.seed = seed
    self.load = run:loadout()
    self.list = run.bandolier:list()
    self.pick = nil  -- hueco de la cartuchera elegido con el teclado
    self.sel = 1     -- recámara seleccionada (teclado)
    self.kb = false  -- se ha usado el teclado: se marca la recámara seleccionada
    self.drag = nil
    self.fx = {}     -- fx[recámara] = segundos desde que entró la bala
    self.msg, self.msg_t = nil, 0
    self.mx, self.my = nil, nil
    self.sounds = {} -- sonidos pedidos (para pruebas)
    -- Cada recámara cargada toma el primer hueco libre de la cartuchera con su bala.
    self.from = {}
    local used = {}
    local bullets = self.load:bullets()
    for i = 1, SLOTS do
        local id = bullets[i]
        if id then
            for p, b in ipairs(self.list) do
                if b == id and not used[p] then
                    used[p] = true
                    self.from[i] = p
                    break
                end
            end
        end
    end
end

-- Huecos de la cartuchera que están en el tambor: in_drum[p] = recámara.
function M:in_drum()
    local t = {}
    for slot, p in pairs(self.from) do t[p] = slot end
    return t
end

-- Huecos fuera del tambor, en orden de la cartuchera.
function M:out_positions()
    local used, out = self:in_drum(), {}
    for p = 1, #self.list do
        if not used[p] then out[#out + 1] = p end
    end
    return out
end

function M:say(text)
    self.msg, self.msg_t = text, M.MSG_TIME
end

function M:sound(name)
    self.sounds[#self.sounds + 1] = name
    Sfx.play(name)
end

-- Mete la bala del hueco p en la recámara (sustituye la que hubiera). true si entra.
function M:put(slot, p)
    local id = self.list[p]
    if not id or self:in_drum()[p] then return false end
    if not self.load:place(slot, id) then
        self:say("Esa bala no se puede cargar.")
        return false
    end
    self.from[slot] = p
    self.fx[slot] = 0
    self.sel = slot
    self.msg = nil
    self:sound("load")
    return true
end

-- Vacía la recámara: su bala vuelve a la cartuchera.
function M:take(slot)
    if not self.load:bullets()[slot] then return false end
    self.load:clear(slot)
    self.from[slot] = nil
    self.fx[slot] = nil
    self.sel = slot
    return true
end

function M:first_free()
    local b = self.load:bullets()
    for i = 1, SLOTS do
        if not b[i] then return i end
    end
    return nil
end

-- Bala a la primera recámara libre.
function M:quick_put(p)
    local slot = self:first_free()
    if not slot then
        self:say("El tambor está lleno: saca una bala antes (clic en una recámara).")
        return false
    end
    return self:put(slot, p)
end

function M:close()
    local events, why = self.run:close_and_spin()
    if not events then
        self:say("No se puede cerrar: " .. tostring(why) .. ".")
        return
    end
    Sfx.play("ui")
    Screens.switch(require("src.ui.duel_view"), self.run, events, self.seed)
end

-- Entrada en coordenadas del lienzo ----------------------------------------------------------

function M:pointer_down(x, y)
    self.mx, self.my = x, y
    if M.on_button(x, y) then return self:close() end
    local slot = M.slot_at(x, y)
    if slot then
        self.kb = false
        if not self:take(slot) then self:say("La recámara " .. slot .. " está vacía: arrastra una bala aquí.") end
        return
    end
    local p = self:bullet_at(x, y)
    if p then
        if self:in_drum()[p] then
            self:say("Esa bala ya está en el tambor.")
            return
        end
        self.pick = nil
        self.drag = { pos = p, x0 = x, y0 = y, x = x, y = y, moved = false }
    end
end

function M:pointer_move(x, y)
    self.mx, self.my = x, y
    local d = self.drag
    if not d then return end
    d.x, d.y = x, y
    if math.abs(x - d.x0) + math.abs(y - d.y0) >= M.DRAG_MIN then d.moved = true end
end

function M:pointer_up(x, y)
    self:pointer_move(x, y)
    local d = self.drag
    if not d then return end
    self.drag = nil
    if d.moved then
        local slot = M.slot_at(x, y)
        if slot then self:put(slot, d.pos) end
    else
        self:quick_put(d.pos)
    end
end

-- Teclado -----------------------------------------------------------------------------------

function M:keypressed(key)
    if key == "space" or key == "return" or key == "kpenter" then return self:close() end
    if key == "backspace" then
        self.kb = true
        if self.pick then
            self.pick = nil
        elseif not self:take(self.sel) then
            self:say("La recámara " .. self.sel .. " ya está vacía.")
        end
        return
    end
    if key == "left" or key == "right" then
        self.kb = true
        self.sel = (self.sel - 1 + (key == "right" and 1 or -1)) % SLOTS + 1
        return
    end
    local d = tonumber(key)
    if not d or #key ~= 1 then return end
    self.kb = true
    if self.pick and d >= 1 and d <= SLOTS then
        local p = self.pick
        self.pick = nil
        self:put(d, p)
        return
    end
    local p = d == 0 and 10 or d
    if p > #self.list then return end
    if self:in_drum()[p] then
        self:say("Esa bala ya está en la recámara " .. self:in_drum()[p] .. ".")
        return
    end
    self.pick = p
end

-- Ventana -> lienzo. Sin gráficos (pruebas) se supone la ventana de 1280x720.
local function to_canvas(x, y)
    local w, h = 1280, 720
    if love.graphics then w, h = love.graphics.getDimensions() end
    return Canvas.to_canvas(x, y, w, h)
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(to_canvas(x, y))
end

function M:mousereleased(x, y, button)
    if button ~= 1 then return end
    local cx, cy = to_canvas(x, y)
    self:pointer_up(cx, cy)
end

function M:mousemoved(x, y)
    local cx, cy = to_canvas(x, y)
    self:pointer_move(cx, cy)
end

function M:update(dt)
    for slot, t in pairs(self.fx) do
        t = t + dt
        self.fx[slot] = t < M.FX_TIME and t or nil
    end
    if self.msg then
        self.msg_t = self.msg_t - dt
        if self.msg_t <= 0 then self.msg = nil end
    end
end

-- Termina las animaciones (lo usa --keys).
function M:skip()
    self.fx = {}
end

-- Dibujo -------------------------------------------------------------------------------------

local function color(name, a)
    local c = Palette[name]
    love.graphics.setColor(c[1], c[2], c[3], a or 1)
end

-- Bala sobre la que está el ratón, la arrastrada o la elegida con teclado: id y de dónde.
function M:focus()
    if self.drag then return self.list[self.drag.pos], "drag" end
    if self.pick then return self.list[self.pick], "pick" end
    if self.mx then
        local slot = M.slot_at(self.mx, self.my)
        if slot and self.load:bullets()[slot] then return self.load:bullets()[slot], "slot" end
        local p = self:bullet_at(self.mx, self.my)
        if p then return self.list[p], self:in_drum()[p] and "loaded" or "belt" end
    end
    return nil
end

local function draw_drum(self, F)
    local D, s = M.L.drum, M.L.drum.scale
    local c = (Sprites.DRUM.size - 1) / 2
    color("sombra", 0.35)
    love.graphics.circle("fill", D.x + (c + 1) * s + 6, D.y + (c + 1) * s + 6, 39 * s)
    Sprites.draw("drum", D.x, D.y, s)
    local bullets = self.load:bullets()
    local hover = self.mx and M.slot_at(self.mx, self.my)
    local target = self.drag and self.drag.moved and hover
    for i = 1, SLOTS do
        local ox, oy = Sprites.chamber_offset(i)
        local x, y = D.x + (c + ox - 9) * s, D.y + (c + oy - 9) * s
        local cx, cy = M.chamber_center(i)
        local t = self.fx[i]
        local seated = not t or t >= M.DROP_TIME
        if bullets[i] and seated then
            -- al asentarse baja un píxel de arte un momento
            local bump = (t and t < M.DROP_TIME + 0.06) and s or 0
            Sprites.draw("chamber_" .. bullets[i], x, y + bump, s)
        else
            Sprites.draw("chamber_empty", x, y, s)
        end
        -- número de recámara fuera del tambor
        local nx = D.x + (c + ox * 1.75) * s - 2
        local ny = D.y + (c + oy * 1.75) * s - 4
        Sprites.draw_number(tostring(i), nx, ny, 2, (self.kb and self.sel == i) and Palette.sello or Palette.tinta)
        -- anillos: destino del arrastre, ratón encima, seleccionada con teclado
        love.graphics.setLineStyle("rough")
        if target == i then
            color("sello")
            love.graphics.setLineWidth(3)
            love.graphics.circle("line", cx, cy, M.L.chamber_r)
        elseif hover == i and not self.drag then
            color("laton_claro")
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", cx, cy, M.L.chamber_r)
        elseif self.kb and self.sel == i then
            color("sello")
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", cx, cy, M.L.chamber_r)
        end
        love.graphics.setLineWidth(1)
        -- animación de entrada: el cartucho baja y, al asentarse, un destello
        if t and t < M.DROP_TIME then
            local k = t / M.DROP_TIME
            Sprites.draw("cart_" .. bullets[i], cx - 9, cy - 20 - math.floor((1 - k) * 30), 2)
        elseif t then
            local k = (t - M.DROP_TIME) / (M.FX_TIME - M.DROP_TIME)
            color("fogonazo", 1 - k)
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", cx, cy, M.L.chamber_r - 4 + k * 14)
            love.graphics.setLineWidth(1)
        end
    end
    -- rasgo de El Chico: la recámara 1 dispara dos veces
    if self.run.character.trait == "double_first_slot" then
        local ox, oy = Sprites.chamber_offset(1)
        Sprites.draw_number("x2", D.x + (c + ox * 1.75) * s + 12, D.y + (c + oy * 1.75) * s - 4, 2, Palette.sello)
    end
end

local function draw_belt(self, F)
    local B = M.L.belt
    local max = self.run.bandolier.max or Balance.bandolier_max
    love.graphics.setFont(F.name)
    color("tinta")
    love.graphics.print("CARTUCHERA", B.x + 4, 70)
    love.graphics.setFont(F.body)
    color("tinta_suave")
    love.graphics.printf(#self.list .. " de " .. max .. " balas", B.x, 72, B.w - 4, "right")

    color("madera_osc")
    love.graphics.rectangle("fill", B.x + 2, B.y + 2, B.w, B.h)
    color("madera")
    love.graphics.rectangle("fill", B.x, B.y, B.w, B.h)
    local in_drum = self:in_drum()
    local hover = self.mx and not self.drag and self:bullet_at(self.mx, self.my)
    for p = 1, max do
        local r = M.loop_rect(p)
        color("madera_osc")
        love.graphics.rectangle("fill", r.x - 1, r.y - 1, r.w + 2, r.h + 2)
        local id = self.list[p]
        if id then
            local away = in_drum[p] or (self.drag and self.drag.pos == p)
            if away then
                Sprites.draw("cart_" .. id, r.x, r.y, 2, Palette.madera)
            else
                Sprites.draw("cart_" .. id, r.x, r.y, 2)
            end
            if self.pick == p or (hover == p and not in_drum[p]) then
                color(self.pick == p and "sello" or "laton_claro")
                love.graphics.setLineStyle("rough")
                love.graphics.setLineWidth(2)
                love.graphics.rectangle("line", r.x - 3, r.y - 3, r.w + 6, r.h + 6)
                love.graphics.setLineWidth(1)
            end
            love.graphics.setFont(F.body)
            color(self.pick == p and "sello" or (in_drum[p] and "papel_quemado" or "tinta"))
            love.graphics.printf(tostring(p % 10), r.x - 6, B.y + B.h + 2, r.w + 12, "center")
        end
    end

    -- qué queda fuera del tambor
    local names = {}
    for _, p in ipairs(self:out_positions()) do names[#names + 1] = Text.bullet_name(self.list[p]) end
    love.graphics.setFont(F.body)
    color("tinta")
    love.graphics.printf("Fuera del tambor: " .. (#names > 0 and table.concat(names, ", ") or "ninguna"),
        B.x + 4, 162, B.w - 4, "left")
end

local function draw_info(self, F)
    local I = M.L.info
    color("papel_osc")
    love.graphics.rectangle("fill", I.x + 2, I.y + 2, I.w, I.h)
    color("papel_claro")
    love.graphics.rectangle("fill", I.x, I.y, I.w, I.h)
    color("tinta")
    love.graphics.setLineStyle("rough")
    love.graphics.rectangle("line", I.x + 0.5, I.y + 0.5, I.w - 1, I.h - 1)
    if self.msg then
        love.graphics.setFont(F.body)
        color("sello")
        love.graphics.printf(self.msg, I.x + 8, I.y + 12, I.w - 16, "left")
        return
    end
    local id, where = self:focus()
    if not id then
        love.graphics.setFont(F.body)
        color("tinta_suave")
        love.graphics.printf("Pasa el ratón por una bala para ver qué hace.", I.x + 8, I.y + 20, I.w - 16, "left")
        return
    end
    Sprites.draw("icon_" .. Sprites.ICON_OF[id], I.x + 8, I.y + 8, 2)
    love.graphics.setFont(F.name)
    color("tinta")
    love.graphics.print(Text.bullet_name(id), I.x + 32, I.y + 8)
    love.graphics.setFont(F.body)
    love.graphics.print(Text.bullet_desc(id), I.x + 8, I.y + 26)
    local hint = ({
        pick = "Pulsa 1-6 para elegir recámara (Retroceso cancela).",
        slot = "Clic: vuelve a la cartuchera.",
        belt = "Arrástrala a una recámara o haz clic.",
        loaded = "Ya está en el tambor.",
        drag = "Suéltala sobre una recámara.",
    })[where]
    color("tinta_suave")
    love.graphics.print(hint or "", I.x + 8, I.y + 40)
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local run = self.run

    -- fondo de madera y cartel
    color("madera_osc")
    love.graphics.rectangle("fill", 0, 0, 640, 360)
    color("sombra")
    love.graphics.rectangle("fill", 12, 12, 620, 340)
    color("papel")
    love.graphics.rectangle("fill", 8, 8, 620, 340)
    color("papel_osc")
    love.graphics.setLineStyle("rough")
    love.graphics.rectangle("line", 12.5, 12.5, 611, 331)

    love.graphics.setFont(F.title)
    color("sello")
    love.graphics.print("CARGA EL TAMBOR", 20, 18)
    love.graphics.setFont(F.body)
    color("tinta")
    local rival = Rivals[run.rival_id]
    local duel_text = "Duelo " .. run.duel_index .. " de " .. #Rivals.order .. " contra " .. rival.name .. "."
    love.graphics.print(duel_text, 20, 46)
    local HB = M.L.health
    Style.health_bar({ x = 20 + F.body:getWidth(duel_text) + 12, y = HB.y, w = HB.w, h = HB.h },
        run.hp, run.character.hp, F.body)
    love.graphics.setFont(F.name)
    love.graphics.printf(run.character.name, 300, 18, 320, "right")
    love.graphics.setFont(F.body)
    color("tinta_suave")
    love.graphics.printf(run.character.trait_text .. ".", 300, 34, 320, "right")

    draw_drum(self, F)
    draw_belt(self, F)
    draw_info(self, F)

    -- ayuda
    love.graphics.setFont(F.body)
    color("tinta_suave")
    love.graphics.printf("Arrastra una bala a una recámara o haz clic en ella. Clic en una recámara cargada: vuelve a la cartuchera.",
        304, 256, 318, "left")
    love.graphics.printf("Teclado: 1-9/0 bala, 1-6 recámara, Retroceso vacía.", 304, 290, 318, "left")
    love.graphics.print("Al empezar gira al azar; el orden se conserva.", 20, 322)
    love.graphics.print("Las balas no se gastan: tras la 6 vuelve a disparar la 1.", 20, 332)

    -- botón
    local Bt = M.L.button
    local over = self.mx and M.on_button(self.mx, self.my)
    color("sombra")
    love.graphics.rectangle("fill", Bt.x + 2, Bt.y + 2, Bt.w, Bt.h)
    color(over and "sello_claro" or "sello")
    love.graphics.rectangle("fill", Bt.x, Bt.y, Bt.w, Bt.h)
    love.graphics.setFont(F.body)
    color("papel_claro")
    love.graphics.printf("[Espacio] Cerrar y girar", Bt.x, Bt.y + 5, Bt.w, "center")

    -- cartucho arrastrado, siguiendo al ratón
    if self.drag and self.drag.moved then
        Sprites.draw("cart_" .. self.list[self.drag.pos], self.drag.x - 9, self.drag.y - 20, 2)
    end

    color("blanco")
    Canvas.finish()
end

return M
