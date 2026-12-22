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
local Health = require("src.rules.health")
local Canvas = require("src.ui.canvas")
local Palette = require("src.data.palette")
local Sprites = require("src.ui.sprites")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Text = require("src.ui.text")
local Preview = require("src.rules.preview")
local Cylinder = require("src.rules.cylinder")
local Combos = require("src.rules.combos")
local Traits = require("src.rules.traits")
local Duel = require("src.rules.duel")
local Rivals = require("src.data.rivals")
local Opponents = require("src.rules.opponents")
local Balance = require("src.data.run")
local Style = require("src.ui.style")
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Weapons = require("src.data.weapons")
local Gatling = require("src.ui.gatling")
local Looks = require("src.ui.looks")
local Session = require("src.session")

local M = {}

-- Música de carga; la recarga en pleno duelo (self.reload) no cambia la del duelo.
M.music_key = function(self)
    return (not self.reload) and "load" or nil
end

-- duel_view.lua también pide este módulo: se carga al usarlo para no hacer un require circular.
local function DuelView() return require("src.ui.duel_view") end

local SLOTS = 6 -- recámaras del revólver (por defecto); cada vista usa self.slots = capacidad del arma

-- Disposición en píxeles del lienzo.
M.L = {
    drum = { x = 40, y = 72, scale = 3 },     -- sprite del tambor (81x81) x3
    chamber_r = 29,                            -- radio para acertar en una recámara
    belt = { x = 300, y = 92, w = 322, h = 52 }, -- correa de la cartuchera
    loop = { x0 = 307, dx = 31, y = 98, w = 18, h = 40 }, -- hueco de cada cartucho (x2)
    info = { x = 300, y = 196, w = 322, h = 56 },
    button = { x = 432, y = 312, w = 190, h = 26 },
    hold_button = { x = 202, y = 312, w = 224, h = 26 }, -- recarga: [G] Cerrar sin girar (Spec 012 R4.1)
    health = { y = 45, w = 140, h = 15 },    -- barra de salud tras "Duelo N contra ..."
    rival = { x = 300, y = 256, w = 322, h = 50 }, -- panel del rival en la recarga (R10.5)
    first_note_y = 60, -- "Primer turno: un solo disparo" (Spec 015 R2.3), entre la salud y el tambor
    help_y = 320, -- ayuda de abajo a la izquierda: más baja que el número de la recámara 4 (M1)
    figure = { x = 252, y = 62 },                   -- pistolero x1 (40x56), arriba a la derecha del tambor
}

-- Corona de la Trilladora: el cuerpo llega a R + body, el arco de la ráfaga va a R + arc y los números
-- de recámara a R + num_out (todo fuera de las recámaras y sin pisarse).
M.GATLING = { body = 18, arc = 25, num_out = 36, hub = 17 }

M.INFO_GROW = 14  -- alto de una línea del panel de la bala (lo que crece con la línea del combo)
M.FX_TIME = 0.3   -- animación de entrada de una bala
M.DROP_TIME = 0.12 -- parte en la que el cartucho baja a la recámara
M.MSG_TIME = 2.5
M.DRAG_MIN = 3    -- píxeles del lienzo para que una pulsación cuente como arrastre

-- Geometría -----------------------------------------------------------------------------------

-- Geometría del tambor según el arma (R3.3): "sprite" = el tambor de 6 recámaras de siempre; "disk" =
-- tambor circular de otra capacidad (disco dibujado); "gatling" = corona de grupos de una ráfaga
-- (Trilladora, Spec 014 R3, M.GATLING); "row" = fila de recámaras (recortada, carabina).
-- g.centers[i] = centro de la recámara; g.num[i] = { x = centro, y = arriba } del número; g.scale = tamaño
-- del sprite de recámara; g.r = radio para acertar; g.side[i] = -1/1 lado de las marcas.
local geo_cache = {}
local function make_geo(weapon)
    local n, layout = weapon.capacity, weapon.layout
    local D = M.L.drum
    local g = { n = n, centers = {}, num = {}, side = {}, tag = {} }
    local mid = (Sprites.DRUM.size - 1) / 2 * D.scale + D.scale / 2
    local cx, cy = D.x + mid, D.y + mid
    g.cx, g.cy = cx, cy
    if layout == "circle" and n == SLOTS then
        g.kind, g.scale, g.r = "sprite", D.scale, M.L.chamber_r
        local c, s = (Sprites.DRUM.size - 1) / 2, D.scale
        for i = 1, n do
            local ox, oy = Sprites.chamber_offset(i)
            g.centers[i] = { D.x + (c + ox) * s + s / 2, D.y + (c + oy) * s + s / 2 }
            g.num[i] = { x = D.x + (c + ox * 1.75) * s - 2 + 3, y = D.y + (c + oy * 1.75) * s - 4 }
            g.side[i] = ox < 0 and -1 or 1
        end
    elseif layout == "gatling" then
        g.kind, g.scale, g.r, g.R = "gatling", 2, 18, 76
        g.per = weapon.shots_per_fire
        for i = 1, n do
            local a = Gatling.slot_angle(i, 1, n, g.per) -- el tambor se carga con la recámara 1 arriba
            g.centers[i] = { Gatling.point(cx, cy, g.R, a) }
            local nx, ny = Gatling.point(cx, cy, g.R + M.GATLING.num_out, a)
            g.num[i] = { x = nx, y = ny - 5 }
            g.side[i] = math.sin(a) < -0.01 and -1 or 1
        end
    elseif layout == "circle" then
        g.kind, g.scale, g.r, g.R = "disk", 2, 18, 76
        for i = 1, n do
            local a = -math.pi / 2 + (i - 1) * 2 * math.pi / n
            g.centers[i] = { cx + g.R * math.cos(a), cy + g.R * math.sin(a) }
            g.num[i] = { x = cx + (g.R + 29) * math.cos(a), y = cy + (g.R + 29) * math.sin(a) - 5 }
            g.side[i] = math.cos(a) < -0.01 and -1 or 1
        end
    else
        g.kind = "row"
        g.scale = n <= 4 and 3 or 2
        g.r = n <= 4 and 29 or 18
        local pitch = n <= 4 and 80 or 33
        local x0 = n <= 4 and (160 - (n * pitch) / 2 + pitch / 2) or 38
        g.y = 168
        g.pitch = pitch
        for i = 1, n do
            local x = x0 + (i - 1) * pitch
            g.centers[i] = { x, g.y }
            g.num[i] = { x = x, y = g.y - (g.scale == 3 and 50 or 31) }
            g.side[i] = 1
        end
    end
    return g
end

function M.geo(weapon)
    weapon = weapon or Weapons[Weapons.default]
    local g = geo_cache[weapon]
    if not g then
        g = make_geo(weapon)
        geo_cache[weapon] = g
    end
    return g
end

-- Centro de la recámara i en el lienzo (por defecto, la del revólver).
function M.chamber_center(i, geo)
    local c = (geo or M.geo()).centers[i]
    return c[1], c[2]
end
-- Rectángulo del hueco p de la cartuchera.
-- max: huecos de la cartuchera (10 por defecto); con más se juntan (Spec 016 R8).
function M.loop_rect(p, max)
    local L = M.L.loop
    local dx = L.dx
    if max and max > 10 then dx = math.floor(9 * L.dx / (max - 1)) end
    return { x = L.x0 + (p - 1) * dx, y = L.y, w = L.w, h = L.h }
end

local function inside(r, x, y)
    return x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h
end

function M.slot_at(x, y, geo)
    geo = geo or M.geo()
    for i = 1, geo.n do
        local cx, cy = M.chamber_center(i, geo)
        local dx, dy = x - cx, y - cy
        if dx * dx + dy * dy <= geo.r * geo.r then return i end
    end
    return nil
end

function M:bullet_at(x, y)
    for p = 1, self.run.bandolier:size() do
        local r = M.loop_rect(p, self.run.bandolier.max)
        -- un poco de margen arriba y abajo (número incluido)
        if inside({ x = r.x - 2, y = r.y - 4, w = r.w + 4, h = r.h + 20 }, x, y) then return p end
    end
    return nil
end

-- Ancho en el lienzo de Sprites.draw_number (dígitos de 3 píxeles y 1 de separación).
function M.number_width(text, scale)
    return (#text * 4 - 1) * scale
end

function M.on_button(x, y)
    return inside(M.L.button, x, y)
end

-- Estado ------------------------------------------------------------------------------------

-- Modo recarga (Spec 003 R10.5): opts = { load = carga de duel:player_reload_start(),
-- on_close = function(eventos) }. La pantalla se apila sobre la del duelo (Screens.push), que
-- conserva su cola de animación y su registro; al cerrar se quita (Screens.pop) y entrega los
-- eventos de player_reload_close a on_close.
function M:enter(run, seed, opts)
    self.run = run
    self.seed = seed
    self.weapon = run.weapon or Weapons[Weapons.default]
    self.slots = self.weapon.capacity
    self.hint_slots = self.slots <= 9 and ("1-" .. self.slots) or "flechas e Intro"
    self.drum_g = M.geo(self.weapon) -- no "self.geo": self es M y pisaría M.geo
    self.reload = opts ~= nil
    self.on_close = opts and opts.on_close
    self.load = opts and opts.load or run:loadout()
    self.list = run.bandolier:list()
    self.pick = nil  -- hueco de la cartuchera elegido con el teclado
    self.sel = 1     -- recámara seleccionada (teclado)
    self.kb = false  -- se ha usado el teclado: se marca la recámara seleccionada
    self.drag = nil
    self.fx = {}     -- fx[recámara] = segundos desde que entró la bala
    self.msg, self.msg_t = nil, 0
    self.mx, self.my = nil, nil
    self.sounds = {} -- sonidos pedidos (para pruebas)
    -- Cartel "JEFE" antes de la carga de un jefe (R2.5): tapa la pantalla hasta pulsar una tecla
    -- o hacer clic; esa pulsación solo lo quita.
    self.banner = (not self.reload and run.opponent and run.opponent.boss) and true or false
    -- Cada recámara cargada toma el primer hueco libre de la cartuchera con su bala.
    self.from = {}
    local used = {}
    local bullets = self.load:bullets()
    -- Saloon (tarea 11): la copia marcada ocupa la primera recámara con su bala, como Loadout:marked_slot.
    local mark = self:mark_pos()
    local mark_done = false
    for i = 1, self.slots do
        local id = bullets[i]
        if id and mark and not mark_done and id == self.list[mark] then
            mark_done = true
            used[mark] = true
            self.from[i] = mark
        elseif id then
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

-- Saloon (Spec 016 R3.2, tarea 11): hueco de la cartuchera con la copia marcada (+3 en el duelo
-- siguiente), o nil. No en la recarga: ahí el bonus ya está fijado en el duelo.
function M:mark_pos()
    if self.reload or not self.run.bonus_next_duel then return nil end
    local m = self.run.bandolier.mark
    return m and self.list[m] == self.run.bonus_next_duel.bullet_id and m or nil
end
-- Dice a la carga dónde está la copia marcada (recámara o fuera del tambor).
function M:sync_mark()
    local m = self:mark_pos()
    if not m then return end
    local at = false
    for slot, p in pairs(self.from) do
        if p == m then at = slot end
    end
    self.load:set_marked_slot(at)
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
    self:sync_mark()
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
    self:sync_mark()
    self.fx[slot] = nil
    self.sel = slot
    return true
end

function M:first_free()
    local b = self.load:bullets()
    for i = 1, self.slots do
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

-- El intento del desafío del día se gasta al cerrar la primera carga, cuando el tambor gira y el
-- azar del día queda a la vista (Spec 008 R2.3, D-092): abandonar antes no lo gasta; después, sí.
-- El resultado final se guarda al terminar. Lo decide src/session.lua.
M.spend_daily = Session.first_load

-- Cerrar sin girar (Spec 012 R4.1): el botón sale en la recarga si el arma gira al recargar y tiene
-- hold_spin_cost; si las reglas no lo dejan ahora (sin giros, Mediodía) sale apagado.
-- No sale en la recarga gratis de La Viuda (Spec 015 R5.2): esa ya cierra sin girar (holds_close).
function M:shows_hold()
    return self.reload and self.weapon.spin_on_reload and self.weapon.hold_spin_cost ~= nil
        and not self:holds_close() or false
end
-- La recarga en curso es la gratis de La Viuda, que cierra sin girar y sin gastar giros (D-169).
function M:holds_close()
    return self.reload and self.run.duel and self.run.duel:trait_holds_reload() or false
end

function M:close_label()
    if self:holds_close() then return Text.CLOSE_HOLD_BUTTON end
    local spins = self.weapon.spin_on_start
    if self.reload then spins = self.weapon.spin_on_reload end
    return spins and Text.CLOSE_SPIN_BUTTON or "[Espacio] Cerrar"
end
-- Primer turno (Spec 015 R2.3, D-167): en la primera carga, si el arma dispara varias recámaras a la
-- vez y empieza el jugador, el aviso antes de cerrar. nil en la recarga y con armas de un disparo.
function M:first_turn_note()
    if self.reload or Duel.FIRST ~= "player" or not Duel.first_turn_applies(self.weapon) then return nil end
    return Text.FIRST_TURN_NOTICE
end

function M:hold()
    if not self:shows_hold() then return end
    local why = self.run.duel:hold_spin_refusal()
    if why then
        self:say("No puedes cerrar sin girar: " .. why .. ".")
        return
    end
    return self:close(true)
end

function M:close(hold)
    if self.reload then
        local events, why = self.run.duel:player_reload_close(self.load, hold and { hold = true } or nil)
        if not events then
            self:say("No se puede cerrar: " .. tostring(why) .. ".")
            return
        end
        Sfx.play("ui")
        Screens.pop()
        if self.on_close then self.on_close(events) end
        return
    end
    local events, why = self.run:close_and_spin()
    if not events then
        self:say("No se puede cerrar: " .. tostring(why) .. ".")
        return
    end
    Sfx.play("ui")
    M.spend_daily(self.run)
    Screens.switch(require("src.ui.duel_view"), self.run, events, self.seed)
end

-- Entrada en coordenadas del lienzo ----------------------------------------------------------

function M:pointer_down(x, y)
    self.mx, self.my = x, y
    if self.banner then
        self.banner = false
        return
    end
    if M.on_button(x, y) then return self:close() end
    if self:shows_hold() and inside(M.L.hold_button, x, y) then return self:hold() end
    local slot = M.slot_at(x, y, self.drum_g)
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
        local slot = M.slot_at(x, y, self.drum_g)
        if slot then self:put(slot, d.pos) end
    else
        self:quick_put(d.pos)
    end
end

-- Teclado -----------------------------------------------------------------------------------

function M:escape()
    require("src.ui.abandon").ask(self.run, self.seed)
end

function M:keypressed(key)
    if self.banner then
        self.banner = false
        Sfx.play("ui")
        return
    end
    -- Con una bala elegida, Intro la deja en la recámara seleccionada (para tambores de más de 10).
    if self.pick and (key == "return" or key == "kpenter") then
        local p = self.pick
        self.pick = nil
        self.kb = true
        self:put(self.sel, p)
        return
    end
    if key == "space" or key == "return" or key == "kpenter" then return self:close() end
    if key == "g" and self:shows_hold() then return self:hold() end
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
        self.sel = (self.sel - 1 + (key == "right" and 1 or -1)) % self.slots + 1
        return
    end
    local d = tonumber(key)
    if not d or #key ~= 1 then return end
    self.kb = true
    if self.pick and d <= self.slots and (d >= 1 or self.slots >= 10) then
        local p = self.pick
        self.pick = nil
        self:put(d == 0 and 10 or d, p)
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
    self.t = (self.t or 0) + dt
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

-- Bala sobre la que está el ratón, la arrastrada o la elegida con teclado: id, de dónde y, si está
-- en el tambor, su recámara.
function M:focus()
    if self.drag then return self.list[self.drag.pos], "drag" end
    if self.pick then return self.list[self.pick], "pick" end
    local bullets = self.load:bullets()
    if self.mx then
        local slot = M.slot_at(self.mx, self.my, self.drum_g)
        if slot and bullets[slot] then return bullets[slot], "slot", slot end
        local p = self:bullet_at(self.mx, self.my)
        if p then
            local s = self:in_drum()[p]
            return self.list[p], s and "loaded" or "belt", s
        end
    end
    if self.kb and bullets[self.sel] then return bullets[self.sel], "sel", self.sel end
    return nil
end

local HINTS = {
    pick = "Elige recámara con su número (Retroceso cancela).",
    slot = "Clic: vuelve a la cartuchera.",
    sel = "Retroceso: vuelve a la cartuchera.",
    belt = "Arrástrala a una recámara o haz clic.",
    loaded = "Ya está en el tambor.",
    drag = "Suéltala sobre una recámara.",
}

-- Modificadores por orden de la carga en edición (Preview.plan, D-056). En la recarga no hay
-- gastadas (todas las recámaras se cargan de nuevo) y valen el rasgo y el Saloon del duelo.
function M:plan()
    local opts
    if self.reload then
        local f = self.run.duel.player
        opts = { trait = f.trait_def, chain_bonus = f.chain_bonus, bonus = f.bonus, upgrades = f.upgrades, spent = {} }
    else
        local ch = self.run.character
        opts = { trait = ch.trait, chain_bonus = ch.chain_bonus, bonus = self.run:bonus_for(self.load:bullets(), self.load:marked_slot()), upgrades = self.run.upgrades }
    end
    -- con el tambor, la mecha de la descripción sale ya con la Mecha corta (Spec 012 R3.8)
    opts.cylinder = Cylinder.new(self.load:bullets(), self.slots, self.weapon.circular)
    opts.weapon = self.weapon -- combos de su arma (Spec 013 R3)
    return Preview.plan(self.load:bullets(), opts)
end

-- Aviso del bonus de Rebote pendiente del jugador en la recarga, o nil.
function M:rebote_note()
    if not self.reload then return nil end
    local n = self.run.duel.player.next_bonus or 0
    if n <= 0 then return nil end
    return "Rebote pendiente: tu siguiente disparo con daño +" .. n .. "."
end

-- Textos del panel de la bala (sin el aviso self.msg, que lo tapa): { id, name, desc, hint, note }
-- de la bala en foco, o { empty = ayuda, note } si no hay ninguna. Una bala en una recámara se
-- describe con su lugar en la carga (Text.plan_desc). Sin love.*: se prueba sin ventana.
function M:info_texts()
    local note = self:rebote_note()
    local id, where, slot = self:focus()
    if not id then return { empty = "Pasa el ratón por una bala para ver qué hace.", note = note } end
    local desc
    if slot then
        local plan = self:plan()
        desc = plan[slot] and Text.plan_desc(plan[slot], plan)
    end
    -- Combo (Spec 012 R3.8): la bala en una recámara que forma pareja lleva la línea del combo.
    local combo
    if slot then
        for _, l in ipairs(self:links()) do
            if l.slot == slot or l.neighbor == slot then combo = Text.combo_line(l.combo, self.weapon) break end
        end
    end
    if not desc and id == "fogueo" and self.weapon and self.weapon.volley_shield then
        desc = Text.fogueo_desc(self.weapon, self.run.upgrades)
    end
    return { id = id, name = Text.bullet_name(id), desc = desc or Text.bullet_desc(id), hint = HINTS[where] or "",
        note = note, combo = combo }
end

-- Parejas de combo de la carga en edición (Combos.links): el cordón entre recámaras y la línea de
-- la descripción. En la carga no hay gastadas: un hueco es una recámara vacía. Solo los combos de
-- su arma (Spec 013 R3.9); la Cuenta atrás sale con neighbor nil (marca en la recámara).
function M:links()
    local cyl = Cylinder.new(self.load:bullets(), self.slots, self.weapon.circular)
    return Combos.links(cyl, self.weapon.independent_barrels, self.weapon)
end

-- Marcas por recámara para el dibujo del tambor: tags[i] = "+2", "x2"... (Text.plan_tag). La "x2"
-- de El Chico ya se dibuja aparte en la recámara 1: aquí solo queda la parte "+N".
function M:drum_tags()
    local tags = {}
    for i, e in ipairs(self:plan()) do
        local tag = e and Text.plan_tag(e)
        if tag and e.twice then
            tag = tag:gsub("^x2%s*", "")
            if tag == "" then tag = nil end
        end
        tags[i] = tag
    end
    return tags
end

-- Cuerpo del tambor bajo las recámaras: sprite (6 recámaras), disco (otras circulares) o barra (fila).
local function draw_body(self, g)
    local D = M.L.drum
    if g.kind == "sprite" then
        local s = D.scale
        local c = (Sprites.DRUM.size - 1) / 2
        color("sombra", 0.35)
        love.graphics.circle("fill", D.x + (c + 1) * s + 6, D.y + (c + 1) * s + 6, 39 * s)
        Sprites.draw("drum", D.x, D.y, s)
    elseif g.kind == "gatling" then
        local G = M.GATLING
        local rb = g.R + G.body
        color("sombra", 0.35)
        love.graphics.circle("fill", g.cx + 5, g.cy + 5, rb)
        color("acero_osc")
        love.graphics.circle("fill", g.cx, g.cy, rb)
        color("acero")
        love.graphics.circle("fill", g.cx, g.cy, rb - 3)
        love.graphics.setLineStyle("rough")
        -- ranuras entre grupos: separan las tres ráfagas
        for _, a in ipairs(Gatling.gaps(1, g.n, g.per)) do
            local x0, y0 = Gatling.point(g.cx, g.cy, G.hub, a)
            local x1, y1 = Gatling.point(g.cx, g.cy, rb - 3, a)
            color("acero_osc")
            love.graphics.setLineWidth(9)
            love.graphics.line(x0, y0, x1, y1)
            color("tinta")
            love.graphics.setLineWidth(1)
            love.graphics.line(x0, y0, x1, y1)
        end
        -- cañones: una varilla del eje a cada recámara
        for i = 1, g.n do
            color("acero_osc")
            love.graphics.setLineWidth(6)
            love.graphics.line(g.cx, g.cy, g.centers[i][1], g.centers[i][2])
        end
        love.graphics.setLineWidth(1)
        -- cubo del eje
        color("tinta")
        love.graphics.rectangle("fill", g.cx - G.hub - 2, g.cy - G.hub - 2, 2 * G.hub + 4, 2 * G.hub + 4)
        color("acero_osc")
        love.graphics.rectangle("fill", g.cx - G.hub, g.cy - G.hub, 2 * G.hub, 2 * G.hub)
        color("acero_claro")
        love.graphics.rectangle("fill", g.cx - 6, g.cy - 6, 12, 12)
        color("tinta")
        love.graphics.circle("line", g.cx, g.cy, rb)
        -- marca de la ráfaga: arco común por fuera de las tres recámaras que dispararán primero
        local burst = Gatling.burst(Cylinder.new(self.load:bullets(), self.slots, true), g.per)
        local a0, a1 = Gatling.burst_arc(burst, 1, g.n, g.per)
        local pad = math.rad(14)
        local pts = Gatling.arc_points(g.cx, g.cy, g.R + G.arc, a0 - pad, a1 + pad)
        color("tinta")
        love.graphics.setLineWidth(7)
        love.graphics.line(pts)
        color("fogonazo")
        love.graphics.setLineWidth(3)
        love.graphics.line(pts)
        love.graphics.setLineWidth(1)
    elseif g.kind == "disk" then
        color("sombra", 0.35)
        love.graphics.circle("fill", g.cx + 5, g.cy + 5, g.R + 22)
        color("acero_osc")
        love.graphics.circle("fill", g.cx, g.cy, g.R + 22)
        color("acero")
        love.graphics.circle("fill", g.cx, g.cy, g.R + 19)
        color("acero_osc")
        love.graphics.circle("fill", g.cx, g.cy, 22)
        color("acero_claro")
        love.graphics.circle("fill", g.cx, g.cy, 6)
        love.graphics.setLineStyle("rough")
        color("tinta")
        love.graphics.circle("line", g.cx, g.cy, g.R + 22)
    else
        local first, last = g.centers[1], g.centers[g.n]
        local h = g.r + 4
        local x, y, w = first[1] - h - 4, g.y - h - 3, last[1] - first[1] + 2 * h + 8
        color("sombra", 0.35)
        love.graphics.rectangle("fill", x + 4, y + 4, w, 2 * h + 6)
        color("acero_osc")
        love.graphics.rectangle("fill", x, y, w, 2 * h + 6)
        color("acero")
        love.graphics.rectangle("fill", x + 2, y + 2, w - 4, 2 * h + 2)
        love.graphics.setLineStyle("rough")
        color("tinta")
        love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, 2 * h + 5)
    end
end

local function draw_drum(self, F)
    local g = self.drum_g
    local s = g.scale
    local half = 9 * s -- media recámara (sprite de 19 px)
    draw_body(self, g)
    local bullets = self.load:bullets()
    local hover = self.mx and M.slot_at(self.mx, self.my, g)
    local target = self.drag and self.drag.moved and hover
    -- Combos (Spec 012 R3.8): cordón entre las dos recámaras, por debajo; la chispa, encima.
    local sparks = {}
    love.graphics.setLineStyle("rough")
    for _, l in ipairs(self:links()) do
      if not l.neighbor then
        -- Cuenta atrás (Spec 013 R3.9): sin pareja, la chispa en la esquina de su recámara.
        sparks[#sparks + 1] = { g.centers[l.slot][1] + half * 0.8, g.centers[l.slot][2] - half * 0.8 }
      else
        local x1, y1 = g.centers[l.slot][1], g.centers[l.slot][2]
        local x2, y2 = g.centers[l.neighbor][1], g.centers[l.neighbor][2]
        local mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        if g.kind ~= "row" then
            -- hacia fuera del eje, para que la chispa no quede tapada entre las dos recámaras
            local dx, dy = mx - g.cx, my - g.cy
            local len = math.max(1, math.sqrt(dx * dx + dy * dy))
            local out = math.max(0, math.sqrt((x1 - g.cx) ^ 2 + (y1 - g.cy) ^ 2) - len) + half * 0.6
            mx, my = mx + dx / len * out, my + dy / len * out
        end
        color("tinta")
        love.graphics.setLineWidth(5)
        love.graphics.line(x1, y1, mx, my, x2, y2)
        color("laton_claro")
        love.graphics.setLineWidth(3)
        love.graphics.line(x1, y1, mx, my, x2, y2)
        love.graphics.setLineWidth(1)
        sparks[#sparks + 1] = { mx, my }
      end
    end
    for i = 1, self.slots do
        local cx, cy = g.centers[i][1], g.centers[i][2]
        local x, y = cx - half, cy - half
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
        local num = tostring(i)
        local nx, ny = g.num[i].x - M.number_width(num, 2) / 2, g.num[i].y
        Sprites.draw_number(num, nx, ny, 2, (self.kb and self.sel == i) and Palette.sello or Palette.tinta)
        -- anillos: destino del arrastre, ratón encima, seleccionada con teclado
        love.graphics.setLineStyle("rough")
        if target == i then
            color("sello")
            love.graphics.setLineWidth(3)
            love.graphics.circle("line", cx, cy, g.r)
        elseif hover == i and not self.drag then
            color("laton_claro")
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", cx, cy, g.r)
        elseif self.kb and self.sel == i then
            color("sello")
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", cx, cy, g.r)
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
            love.graphics.circle("line", cx, cy, g.r - 4 + k * 14)
            love.graphics.setLineWidth(1)
        end
    end
    for _, p in ipairs(sparks) do
        local sx, sy = math.floor(p[1] + 0.5), math.floor(p[2] + 0.5)
        color("tinta")
        love.graphics.rectangle("fill", sx - 4, sy - 4, 9, 9)
        color("fogonazo")
        love.graphics.rectangle("fill", sx - 3, sy - 3, 7, 7)
        color("sello")
        love.graphics.rectangle("fill", sx - 1, sy - 1, 3, 3)
    end
    -- rasgo de El Chico: la recámara 1 dispara dos veces
    local chico = Traits.has(self.run.character, "double_first_slot")
    local function num_right(i) -- x justo a la derecha del número de la recámara i
        return g.num[i].x + M.number_width(tostring(i), 2) / 2 + 6
    end
    if chico then
        if g.kind == "row" then -- sobre el número: a su derecha pisaría el de la recámara 2
            Sprites.draw_number("x2", g.num[1].x - M.number_width("x2", 2) / 2, g.num[1].y - 12, 2, Palette.sello)
        else
            Sprites.draw_number("x2", num_right(1) + 2, g.num[1].y, 2, Palette.sello)
        end
    end
    -- bonus fijo por orden (Rebote, cadena, Saloon): marca junto al número, hacia fuera del tambor
    -- (en fila, debajo de la recámara)
    for i, tag in pairs(self:drum_tags()) do
      if tag then
        local w = M.number_width(tag, 2)
        local x, y
        if g.kind == "row" then
            x, y = g.centers[i][1] - w / 2, g.centers[i][2] + half + 3
        elseif g.side[i] < 0 then
            x, y = g.num[i].x - M.number_width(tostring(i), 2) / 2 - 6 - w, g.num[i].y
        else
            x, y = num_right(i) + ((chico and i == 1) and (M.number_width("x2", 2) + 6) or 0), g.num[i].y
        end
        Sprites.draw_number(tag, x, y, 2, Palette.sello)
      end
    end
    -- Mejora del Armero (Spec 015 R13): marca de mejora junto al número de la recámara
    local upgrades = self.run.upgrades or (self.run.duel and self.run.duel.player.upgrades)
    if upgrades then
        for i, id in pairs(bullets) do
            local mark = Text.upgrade_mark(id, upgrades)
            if mark then
                local w = M.number_width(mark, 2)
                local x, y
                local tag_offset = self:drum_tags()[i] and (M.number_width(self:drum_tags()[i], 2) + 6) or 0
                if g.kind == "row" then
                    x, y = g.centers[i][1] - w / 2, g.centers[i][2] + half + 3 + (tag_offset > 0 and 12 or 0)
                elseif g.side[i] < 0 then
                    x = g.num[i].x - M.number_width(tostring(i), 2) / 2 - 6 - w - tag_offset
                    y = g.num[i].y
                else
                    local chico_offset = (chico and i == 1) and (M.number_width("x2", 2) + 6) or 0
                    x, y = num_right(i) + chico_offset + tag_offset, g.num[i].y
                end
                Sprites.draw_number(mark, x, y, 2, Palette.sello)
            end
        end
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
    -- Mejoras del Armero (Spec 015 R13): desde la partida o desde el duelo (recarga).
    local upgrades = self.run.upgrades or (self.run.duel and self.run.duel.player.upgrades)
    for p = 1, max do
        local r = M.loop_rect(p, max)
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
            -- Mejora del Armero (Spec 015 R13): marca junto al número, en la misma línea (debajo
            -- pisaba "Fuera del tambor", prueba del usuario 2026-12-21).
            local num = p <= 10 and tostring(p % 10) or ""
            local mark = Text.upgrade_mark(id, upgrades)
            if p == self:mark_pos() then -- Saloon: la copia marcada lleva el bonus
                mark = (mark or "") .. "+" .. Balance.events.saloon.bonus
            end
            if mark then
                local nw, mw = F.body:getWidth(num), F.body:getWidth(mark)
                local nx = math.floor(r.x + r.w / 2 - (nw + mw) / 2)
                love.graphics.print(num, nx, B.y + B.h + 2)
                color("sello")
                love.graphics.print(mark, nx + nw, B.y + B.h + 2)
            else
                love.graphics.printf(num, r.x - 6, B.y + B.h + 2, r.w + 12, "center")
            end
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
    local info = not self.msg and self:info_texts() or nil
    -- Línea del combo (Spec 012 R3.8): con una descripción de dos líneas, o de una y la ayuda debajo
    -- (no cabe en la fila del nombre), el panel crece una línea hacia arriba, en el hueco bajo
    -- "Fuera del tambor".
    if info and info.id and info.combo then
        local _, l = F.body:getWrap(info.desc, I.w - 16)
        local side = info.note or info.hint
        local below = #l == 1 and F.body:getWidth(side) > I.w - 40 - F.name:getWidth(info.name) - 8
        if #l > 1 or below then I = { x = I.x, y = I.y - M.INFO_GROW, w = I.w, h = I.h + M.INFO_GROW } end
    end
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
    if not info.id then
        love.graphics.setFont(F.body)
        color("tinta_suave")
        love.graphics.printf(info.empty, I.x + 8, info.note and I.y + 12 or I.y + 20, I.w - 16, "left")
        if info.note then
            color("sello")
            love.graphics.printf(info.note, I.x + 8, I.y + 30, I.w - 16, "left")
        end
        return
    end
    Sprites.draw("icon_" .. Sprites.ICON_OF[info.id], I.x + 8, I.y + 8, 2)
    love.graphics.setFont(F.name)
    color("tinta")
    love.graphics.print(info.name, I.x + 32, I.y + 8)
    love.graphics.setFont(F.body)
    -- La descripción puede ocupar dos líneas: entonces la ayuda (o el aviso de Rebote) sube a la
    -- línea del nombre, alineada a la derecha.
    local _, lines = F.body:getWrap(info.desc, I.w - 16)
    local side = info.note or info.hint
    local side_color = info.note and "sello" or "tinta_suave"
    if info.combo then
        -- Con combo: descripción, línea del combo y, si en la fila del nombre no cabe en una línea,
        -- la ayuda debajo (solo si queda sitio; el aviso de Rebote se queda en la fila del nombre).
        love.graphics.printf(info.desc, I.x + 8, I.y + 24, I.w - 16, "left")
        color("sello")
        love.graphics.print(info.combo, I.x + 8, I.y + 24 + #lines * M.INFO_GROW)
        local avail = I.w - 40 - F.name:getWidth(info.name) - 8
        color(side_color)
        if F.body:getWidth(side) <= avail then
            love.graphics.printf(side, I.x + 32 + F.name:getWidth(info.name) + 8, I.y + 9, avail, "right")
        elseif #lines == 1 then
            love.graphics.print(side, I.x + 8, I.y + 24 + 2 * M.INFO_GROW)
        elseif info.note then
            love.graphics.printf(side, I.x + 32 + F.name:getWidth(info.name) + 8, I.y + 9, avail, "right")
        end
    elseif #lines > 1 then
        love.graphics.printf(info.desc, I.x + 8, I.y + 24, I.w - 16, "left")
        color(side_color)
        love.graphics.printf(side, I.x + 32 + F.name:getWidth(info.name) + 8, I.y + 9,
            I.w - 40 - F.name:getWidth(info.name) - 8, "right")
    else
        love.graphics.print(info.desc, I.x + 8, I.y + 26)
        color(side_color)
        love.graphics.print(side, I.x + 8, I.y + 40)
    end
end

local function plural(n, one, many)
    return n .. " " .. (n == 1 and one or many)
end

-- Estado del rival en la recarga (R10.5): salud, escudo, quemadura, mechas e intención.
-- Textos sin love.*: se prueban sin ventana. Devuelve { escudo/estados, intención }.
function M:rival_lines()
    local d = self.run.duel
    local r, p = d.rival, d.player
    local st = { r.shield > 0 and ("Escudo " .. r.shield) or "Sin escudo" }
    if r.burn_turns > 0 then
        st[#st + 1] = "quemado " .. plural(r.burn_turns, "turno", "turnos")
    end
    for _, f in ipairs(r.fuses) do
        st[#st + 1] = "su Dinamita: " .. f.damage .. " a ti en " .. plural(f.turns, "turno", "turnos")
    end
    for _, f in ipairs(p.fuses) do
        st[#st + 1] = "tu Dinamita: " .. f.damage .. " a él en " .. plural(f.turns, "turno", "turnos")
    end
    if r.lassoed then st[#st + 1] = "enlazado: su siguiente disparo será clic" end
    -- Respiro del Lazo (Spec 015 R1.3): el siguiente Lazo que le llegue solo hace su daño.
    if r.lasso_free then st[#st + 1] = Text.lasso_free_status(false):lower() end
    if p.lasso_free then st[#st + 1] = "tú: " .. Text.lasso_free_status(true):lower() end
    if p.dodge then st[#st + 1] = "tienes una Esquiva lista" end
    local v = DuelView().shown_rival(d, d:visible("rival"))[1]
    local intent
    if v.intent == "hidden" then
        intent = "? (" .. Text.condition_name(d.condition) .. ": " .. Text.condition_desc(d.condition) .. ")"
    elseif v.lassoed then
        intent = "clic por el lazo"
    elseif v.hot then
        intent = Text.hot_intent(v.intent, true)
    elseif v.intent == "reload" then
        intent = "Recarga: no dispara este turno"
    elseif v.intent == "unknown" then
        intent = "Desconocida"
    elseif v.bullet then
        intent = Text.bullet_name(v.bullet) .. ": " .. Text.bullet_desc(v.bullet)
    else
        intent = "clic, no pasa nada"
    end
    if v.combo and not v.lassoed then intent = intent .. " " .. Text.combo_tag(v.combo) end
    return { table.concat(st, ", ") .. ".", "Intención: " .. intent .. "." }
end

-- Condición del duelo que se carga o se juega (R3.3): { id, icon, name, desc } o nil.
function M:condition_info()
    local run = self.run
    local id
    if self.reload then
        id = run.duel and run.duel.condition
    else
        id = run.opponent and run.opponent.condition
    end
    if not id then return nil end
    return { id = id, icon = Sprites.CONDITION_ICON[id], name = Text.condition_name(id), desc = Text.condition_desc(id) }
end

-- Textos del cartel de jefe (R2.5): { título, rival, duelo y salud, condición o nil, ayuda }.
function M:banner_lines()
    local run, o = self.run, self.run.opponent
    local c = self:condition_info()
    return {
        title = (run.mode == "camino" and run:duel_number() >= Balance.camino.duels) and "JEFE FINAL" or "JEFE",
        rival = Rivals[o.id].name,
        info = "Duelo " .. run:duel_number() .. ". " .. Text.progress(run) .. ". Salud del jefe: " .. o.hp .. ".",
        condition = c and (c.name .. ": " .. c.desc .. ".") or nil,
        icon = c and c.icon,
        hint = "[Espacio] Seguir a la carga",
    }
end

-- Qué pasa al cerrar la recarga: gira y pierde el turno, salvo La Viuda en recarga obligatoria.
function M:reload_note()
    local p = self.run.duel.player
    if p.hot then return "Recargas en el turno caliente." end
    local keeps = p.free_reload or (self.run.duel.reload_forced and Traits.free_forced_reload(p))
    local w = self.weapon
    local spins = w.spin_on_reload ~= false and "gira al azar" or "no gira"
    if self:holds_close() then spins = "no gira" end -- La Viuda (Spec 015 R5.2): empieza en la recámara 1
    if keeps then return "Al cerrar " .. spins .. " y sigue tu turno." end
    local turns = (w.reload_turns or 1) > 1 and (w.reload_turns .. " turnos") or "el turno"
    return "Al cerrar " .. spins .. " y pierdes " .. turns .. "."
end

-- Con el botón de cerrar sin girar la ayuda deja sitio: sin la del teclado y en dos líneas cortas
-- (el giro ya lo dicen los botones).
function M:reload_note_short()
    local p = self.run.duel.player
    if p.free_reload or (self.run.duel.reload_forced and Traits.free_forced_reload(p)) then
        return { "Al cerrar sigue tu turno.", "El orden se conserva." }
    end
    local w = self.weapon
    local turns = (w.reload_turns or 1) > 1 and (w.reload_turns .. " turnos") or "el turno"
    return { "Al cerrar pierdes " .. turns .. ".", "El orden se conserva." }
end

local function draw_rival(self, F)
    local R = M.L.rival
    local d = self.run.duel
    color("papel_osc")
    love.graphics.rectangle("fill", R.x + 2, R.y + 2, R.w, R.h)
    color("papel_claro")
    love.graphics.rectangle("fill", R.x, R.y, R.w, R.h)
    color("tinta")
    love.graphics.setLineStyle("rough")
    love.graphics.rectangle("line", R.x + 0.5, R.y + 0.5, R.w - 1, R.h - 1)
    love.graphics.setFont(F.name)
    color("sello")
    love.graphics.print(d.rival.name, R.x + 8, R.y + 6)
    Style.health_bar({ x = R.x + R.w - 8 - M.L.health.w, y = R.y + 5, w = M.L.health.w, h = M.L.health.h },
        d.rival.hp, d.rival.max_hp, F.body)
    local lines = self:rival_lines()
    love.graphics.setFont(F.body)
    color("tinta")
    love.graphics.printf(lines[1], R.x + 8, R.y + 24, R.w - 16, "left")
    love.graphics.printf(lines[2], R.x + 8, R.y + 36, R.w - 16, "left")
end

-- Recuadro de la condición en la carga (R3.3): icono, nombre y frase. Ocupa el sitio de la ayuda.
local function draw_condition(self, F, c)
    local R = M.L.rival
    color("papel_osc")
    love.graphics.rectangle("fill", R.x + 2, R.y + 2, R.w, R.h)
    color("papel_claro")
    love.graphics.rectangle("fill", R.x, R.y, R.w, R.h)
    color("sello")
    love.graphics.setLineStyle("rough")
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", R.x + 1, R.y + 1, R.w - 2, R.h - 2)
    love.graphics.setLineWidth(1)
    Sprites.draw("icon_" .. c.icon, R.x + 8, R.y + 7, 2)
    love.graphics.setFont(F.name)
    color("sello")
    local name = c.name:upper()
    if F.name:getWidth(name) > R.w - 40 - F.body:getWidth("condición del duelo") - 8 then love.graphics.setFont(F.body) end
    love.graphics.print(name, R.x + 32, R.y + 5)
    love.graphics.setFont(F.body)
    -- "Condición del duelo" va en la fila del nombre para que la frase quepa en una línea (M1).
    color("tinta_suave")
    love.graphics.printf("condición del duelo", R.x + 8, R.y + 8, R.w - 16, "right")
    color("tinta")
    love.graphics.printf(c.desc:sub(1, 1):upper() .. c.desc:sub(2) .. ".", R.x + 8, R.y + 28, R.w - 16, "left")
end

-- Cartel de jefe (R2.5) sobre la pantalla de carga.
local function draw_banner(self, F)
    local b = self:banner_lines()
    color("sombra", 0.7)
    love.graphics.rectangle("fill", 0, 0, 640, 360)
    local x, y, w, h = 120, 70, 400, 220
    color("sombra")
    love.graphics.rectangle("fill", x + 4, y + 4, w, h)
    color("papel_claro")
    love.graphics.rectangle("fill", x, y, w, h)
    color("sello")
    love.graphics.setLineStyle("rough")
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", x + 4, y + 4, w - 8, h - 8)
    love.graphics.setLineWidth(1)
    love.graphics.setFont(F.banner)
    love.graphics.printf(b.title, x, y + 18, w, "center")
    love.graphics.setFont(F.title)
    color("tinta")
    love.graphics.printf(b.rival:upper(), x, y + 18 + F.banner:getHeight() + 6, w, "center")
    love.graphics.setFont(F.body)
    local ly = y + 18 + F.banner:getHeight() + 6 + F.title:getHeight() + 10
    love.graphics.printf(b.info, x + 16, ly, w - 32, "center")
    if b.condition then
        Sprites.draw("icon_" .. b.icon, math.floor(x + w / 2 - 9), ly + 16, 2)
        color("sello")
        love.graphics.printf(b.condition, x + 16, ly + 38, w - 32, "center")
    end
    local Bt = { x = x + (w - 220) / 2, y = y + h - 38, w = 220, h = 22 }
    color("sombra")
    love.graphics.rectangle("fill", Bt.x + 2, Bt.y + 2, Bt.w, Bt.h)
    color("sello")
    love.graphics.rectangle("fill", Bt.x, Bt.y, Bt.w, Bt.h)
    color("papel_claro")
    love.graphics.printf(b.hint, Bt.x, Bt.y + 3, Bt.w, "center")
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
    local title = self.reload and "RECARGA EL TAMBOR" or "CARGA EL TAMBOR"
    love.graphics.print(title, 20, 18)
    -- racha junto al título (R1.3)
    love.graphics.setFont(F.name)
    color("tinta")
    local streak = Text.progress(run)
    local streak_x = 20 + F.title:getWidth(title) + 12
    love.graphics.print(streak, streak_x, 18 + math.floor((F.title:getHeight() - F.name:getHeight()) / 2))
    -- personaje y arma a la derecha, en el hueco que deja la racha (si no cabe, letra pequeña)
    local head_x = streak_x + F.name:getWidth(streak) + 16
    local head_w = 620 - head_x
    love.graphics.setFont(F.body)
    color("tinta")
    local rival = { name = Opponents.run_name(run) }
    local duel_text = "Duelo " .. run:duel_number() .. " contra " .. rival.name .. "."
    if self.reload then duel_text = "Tu salud en el duelo " .. run:duel_number() .. ":" end
    love.graphics.print(duel_text, 20, 46)
    local HB = M.L.health
    local hp, max_hp = run.hp, Health.max(run)
    if self.reload then hp, max_hp = run.duel.player.hp, run.duel.player.max_hp end
    Style.health_bar({ x = 20 + F.body:getWidth(duel_text) + 12, y = HB.y, w = HB.w, h = HB.h },
        hp, max_hp, F.body)
    love.graphics.setFont(F.name)
    color("tinta")
    local who = run.character.name .. " con " .. self.weapon.name:lower()
    if F.name:getWidth(who) > head_w then love.graphics.setFont(F.body) end
    love.graphics.printf(who, head_x, 18, head_w, "right")
    love.graphics.setFont(F.body)
    color("tinta_suave")
    love.graphics.printf(Text.trait_text(run.character, self.weapon) .. ".", head_x, 34, head_w, "right")

    -- Primer turno de un solo disparo (Spec 015 R2.3): a la izquierda, bajo "Duelo N contra ...", sobre el tambor.
    local first_note = self:first_turn_note()
    if first_note then
        love.graphics.setFont(F.body)
        color("sello")
        love.graphics.print(first_note, 20, M.L.first_note_y)
    end
    draw_drum(self, F)
    -- Pistolero en pequeño (x1) junto al tambor, mirando a la cartuchera (Spec 006, R1.1).
    local P = M.L.figure
    Figure.draw(Looks.dress(run.character.id, run.weapon_id, Looks.get(run.character.id)), "idle", self.t or 0, P.x, P.y, 1)
    draw_belt(self, F)
    draw_info(self, F)

    -- ayuda
    love.graphics.setFont(F.body)
    color("tinta_suave")
    if self.reload then
        -- En la recarga, el panel del rival ocupa el sitio de la ayuda larga.
        draw_rival(self, F)
        if self:shows_hold() then
            local note = self:reload_note_short()
            color("tinta")
            love.graphics.print(note[1], 20, M.L.help_y)
            love.graphics.print(note[2], 20, M.L.help_y + 12)
        else
            love.graphics.print("Teclado: 1-9/0 bala, " .. self.hint_slots .. " recámara, Retroceso vacía.", 20, M.L.help_y)
            color("tinta")
            love.graphics.print(self:reload_note() .. " El orden se conserva.", 20, M.L.help_y + 12)
        end
    else
        local c = self:condition_info()
        if c then
            -- La condición ocupa el sitio de la ayuda larga; la del teclado baja como en la recarga.
            draw_condition(self, F, c)
            color("tinta_suave")
            love.graphics.print("Teclado: 1-9/0 bala, " .. self.hint_slots .. " recámara, Retroceso vacía.", 20, M.L.help_y)
        else
            love.graphics.printf("Arrastra una bala a una recámara o haz clic en ella. Clic en una recámara cargada: vuelve a la cartuchera.",
                304, 256, 318, "left")
            love.graphics.printf("Teclado: 1-9/0 bala, " .. self.hint_slots .. " recámara, Retroceso vacía.", 304, 290, 318, "left")
        end
        color("tinta_suave")
        local help = self.weapon.independent_barrels and "Dos caños independientes: uno o ambos, en orden de carga."
            or (self.weapon.spin_on_start and "Al empezar gira al azar; el orden se conserva."
                or "Esta arma no gira. Dispara en el orden que cargues.")
        love.graphics.print(help, 20, M.L.help_y + 12)
    end

    -- botón
    local Bt = M.L.button
    local over = self.mx and M.on_button(self.mx, self.my)
    color("sombra")
    love.graphics.rectangle("fill", Bt.x + 2, Bt.y + 2, Bt.w, Bt.h)
    color(over and "sello_claro" or "sello")
    love.graphics.rectangle("fill", Bt.x, Bt.y, Bt.w, Bt.h)
    love.graphics.setFont(F.body)
    color("papel_claro")
    love.graphics.printf(self:close_label(),
        Bt.x, Bt.y + 5, Bt.w, "center")
    if self:shows_hold() then
        -- [G] Cerrar sin girar: apagado si las reglas no lo dejan ahora (sin giros, Mediodía).
        local H = M.L.hold_button
        local ok = self.run.duel:can_hold_spin()
        local hover = ok and self.mx and inside(H, self.mx, self.my)
        color("sombra")
        love.graphics.rectangle("fill", H.x + 2, H.y + 2, H.w, H.h)
        color(not ok and "papel_osc" or (hover and "sello_claro" or "sello"))
        love.graphics.rectangle("fill", H.x, H.y, H.w, H.h)
        color(ok and "papel_claro" or "tinta_suave")
        love.graphics.printf(Text.hold_button(self.weapon.hold_spin_cost), H.x + 4, H.y + 2, H.w - 8, "center")
    end

    -- cartucho arrastrado, siguiendo al ratón
    if self.drag and self.drag.moved then
        Sprites.draw("cart_" .. self.list[self.drag.pos], self.drag.x - 9, self.drag.y - 20, 2)
    end

    if self.banner then draw_banner(self, F) end

    color("blanco")
    Canvas.finish()
end

return M
