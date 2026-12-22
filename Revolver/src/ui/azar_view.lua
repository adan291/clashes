-- Modo Al azar de La Horca (Spec 017 R11): el sorteo (los dos pistoleros y el arma de los dos) y la
-- elección de balas por turnos. La carga y el duelo son las pantallas de siempre. Las reglas están en
-- src/rules/azar.lua y src/rules/draft.lua; aquí solo se dibujan y se animan sus eventos (draft_pick).
-- Fases: "draw" (sorteo) y "pick" (elección). La elección del rival se anima (0,4 s resaltada y pasa a su
-- columna) y la entrada se ignora mientras tanto (D-013).
-- Teclas: flechas mueven la marca, Intro o clic cogen, Esc pregunta "¿Abandonar la partida?".
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Sprites = require("src.ui.sprites")
local Text = require("src.ui.text")
local Figure = require("src.ui.figure")
local Looks = require("src.ui.looks")
local Select = require("src.ui.select")
local Settings = require("src.settings")
local Save = require("src.save")
local Session = require("src.session")
local Azar = require("src.rules.azar")
local Draft = require("src.rules.draft")
local Health = require("src.rules.health")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local AzarData = require("src.data.azar")

local M = {}

M.music_key = "select"

M.DRAW_TIME = 0.6   -- duración del sorteo (R11.2: menos de 1 s)
M.RIVAL_TIME = 0.4  -- cuánto se resalta la elección del rival (R11.3)
-- Tarjetas (R11.3, R11.5): en el centro, hasta 6 por fila y dos filas.
M.CARD = { w = 54, h = 76, gap = 4, x = 148, area = 344, y = 50, max_cols = 6 }
M.LEFT = { x = 10, y = 40, w = 132 }
M.RIGHT = { x = 498, y = 40, w = 132 }
M.INFO = { x = 150, y = 214, w = 340, h = 56 }
M.NEXT = { x = 230, y = 282, w = 180, h = 22, label = "[Intro] A cargar" }
M.SETTLE = { x = 232, y = 296, w = 176, h = 22, label = "[Intro] Elegir balas" }

-- Reglas de la pantalla (sin dibujar) ---------------------------------------------------------

-- Columnas de la rejilla de tarjetas para n balas (dos filas como mucho).
function M.columns(n)
    return math.max(1, math.min(M.CARD.max_cols, math.ceil(n / 2)))
end

-- Rectángulo de la tarjeta i entre n; las filas incompletas van centradas.
function M.card_rect(i, n)
    local C = M.CARD
    local cols = M.columns(n)
    local row, col = math.floor((i - 1) / cols), (i - 1) % cols
    local count = math.min(cols, n - row * cols)
    local total = count * C.w + (count - 1) * C.gap
    return { x = C.x + math.floor((C.area - total) / 2) + col * (C.w + C.gap),
        y = C.y + row * (C.h + C.gap), w = C.w, h = C.h }
end

-- Salud de un pistolero con el arma sorteada.
function M.health_of(character_id, weapon_id)
    return Health.max({ character = Characters[character_id], weapon = Weapons[weapon_id] })
end

-- Titular de la fase de elección (R11.3).
function M:headline()
    local d = self.az.draft
    local busy = self:busy()
    return Text.azar_headline(d.done and not busy, busy or d.turn == "rival",
        d:pick_number("player"), d.picks_each)
end

-- Estado -------------------------------------------------------------------------------------

-- opts.azar: racha en curso (el sorteo siguiente tras ganar); opts.weapon: arma forzada (solo capturas).
function M:enter(seed, opts)
    opts = opts or {}
    self.seed = seed or os.time()
    self.mx, self.my = nil, nil
    self.t = 0
    if opts.azar then
        self.az = opts.azar
    else
        self.az = Azar.new(self.seed, { weapon = opts.weapon })
        self.az.best_at_start = Save.load_progress().azar_best or 0
    end
    self.phase = "draw"
    self.queue, self.flash = {}, nil
    self.vis = { taken = {}, picks = { player = {}, rival = {} } }
    self.sel = 1
end

function M:busy()
    return self.flash ~= nil or #self.queue > 0
end

function M:apply(ev)
    if ev.type ~= "draft_pick" then return end
    self.vis.taken[ev.index] = ev.side
    local list = self.vis.picks[ev.side]
    list[#list + 1] = ev.bullet
    self:ensure_sel()
end

-- Que la marca esté sobre una tarjeta libre (la más cercana por delante, o por detrás).
function M:ensure_sel()
    local n = #self.az.pool
    if n == 0 then return end
    self.sel = math.max(1, math.min(n, self.sel))
    if not self.vis.taken[self.sel] then return end
    for i = self.sel + 1, n do if not self.vis.taken[i] then self.sel = i return end end
    for i = self.sel - 1, 1, -1 do if not self.vis.taken[i] then self.sel = i return end end
end

-- Termina de golpe lo que se anima (las capturas y las pruebas lo usan; "wait" en --keys).
function M:skip()
    if self.phase == "draw" then self.t = math.max(self.t, M.DRAW_TIME) end
    if self.flash then self:apply(self.flash.ev); self.flash = nil end
    while #self.queue > 0 do self:apply(table.remove(self.queue, 1)) end
end

function M:settled()
    return Settings.get("low_flash") or self.t >= M.DRAW_TIME
end

-- Del sorteo a la elección: el rival ya ha cogido si elige primero; esas elecciones se animan.
function M:start_pick()
    self.phase = "pick"
    self.queue = {}
    for _, ev in ipairs(self.az.opening) do self.queue[#self.queue + 1] = ev end
    self.sel = 1
    self:ensure_sel()
    Sfx.play("ui")
end

function M:update(dt)
    if self.phase == "draw" then
        self.t = self.t + dt
    elseif self.flash then
        self.flash.t = self.flash.t + dt
        if self.flash.t >= M.RIVAL_TIME then self:apply(self.flash.ev); self.flash = nil end
    elseif #self.queue > 0 then
        self.flash = { ev = table.remove(self.queue, 1), t = 0 }
        Sfx.play("ui")
    end
end

-- Tu elección: la tarjeta marcada. Devuelve true si se cogió.
function M:take()
    if self:busy() or self.phase ~= "pick" then return false end
    local d = self.az.draft
    if d.done or d.turn ~= "player" then return false end
    local events = self.az:pick(self.sel)
    if not events then return false end
    Sfx.play("ui")
    for _, ev in ipairs(events) do
        if ev.side == "player" then self:apply(ev)
        elseif ev.type == "draft_pick" then self.queue[#self.queue + 1] = ev end
    end
    return true
end

-- A la carga del duelo (elección terminada).
function M:go_load()
    local d = self.az.draft
    if self.phase ~= "pick" or not d.done or self:busy() then return false end
    Sfx.play("ui")
    local run = self.az:start_duel()
    Screens.switch(require("src.ui.load_view"), run, self.seed)
    return true
end

function M:advance()
    if self.phase == "draw" then
        if not self:settled() then return self:skip() end
        return self:start_pick()
    end
    if self.az.draft.done then return self:go_load() end
    return self:take()
end

-- Tras el duelo (lo llama duel_view): victoria = sorteo siguiente; derrota = final de la racha.
function M.after_duel(run, seed)
    local az = run.azar
    local result = az:finish(run)
    require("src.session").azar_best(az.streak)
    if result == "won" then
        return Screens.switch(M, seed, { azar = az })
    end
    return Screens.switch(require("src.ui.final"), run, seed)
end

function M:escape()
    local Abandon = require("src.ui.abandon")
    require("src.ui.confirm").open(Abandon.TEXT, function()
        Session.leave_azar(self.az)
        Screens.reset(require("src.ui.horca_view"), self.seed + 1)
    end)
end

function M:move(dx, dy)
    if self.phase ~= "pick" or self:busy() then return end
    local n = #self.az.pool
    local step = dx + dy * M.columns(n)
    local i = self.sel + step
    while i >= 1 and i <= n and self.vis.taken[i] do i = i + step end
    if i >= 1 and i <= n and i ~= self.sel then
        self.sel = i
        Sfx.play("ui")
    end
end

function M:keypressed(key)
    if key == "return" or key == "kpenter" or key == "space" then return self:advance() end
    if key == "left" then return self:move(-1, 0) end
    if key == "right" then return self:move(1, 0) end
    if key == "up" then return self:move(0, -1) end
    if key == "down" then return self:move(0, 1) end
end

function M:card_at(x, y)
    local n = #self.az.pool
    for i = 1, n do
        if not self.vis.taken[i] and Style.inside(M.card_rect(i, n), x, y) then return i end
    end
    return nil
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
    if self.phase == "pick" and not self:busy() then
        local i = self:card_at(self.mx, self.my)
        if i then self.sel = i end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local cx, cy = Style.to_canvas(x, y)
    if self.phase == "draw" then return self:advance() end
    if self.az.draft.done then
        if Style.inside(M.NEXT, cx, cy) then return self:go_load() end
        return
    end
    local i = self:card_at(cx, cy)
    if i and not self:busy() then
        self.sel = i
        self:take()
    end
end

-- Dibujo -------------------------------------------------------------------------------------

local function rect(color, x, y, w, h, a)
    Style.color(color, a)
    love.graphics.rectangle("fill", x, y, w, h)
end

-- Cartucho de una bala (los sprites que usa la Armería).
local function draw_cart(id, x, y, scale)
    Sprites.draw("cart_" .. id, x, y, scale)
end

local function figure_of(id, weapon_id, mine)
    return Looks.dress(id, weapon_id, mine and Looks.get(id) or nil)
end

-- Un pistolero del sorteo: figura, nombre, salud y rasgo. shown: el id que se enseña (cambia mientras gira).
local function draw_fighter(self, F, id, shown, weapon_id, x, label, cx)
    rect("papel_quemado", x, 62, 150, 150)
    Style.card({ x = x, y = 62, w = 150, h = 150 }, "tinta", 1)
    Figure.draw(figure_of(shown, weapon_id, label == Text.AZAR_YOU), "idle", self.t, x + 35, 76, 2)
    love.graphics.setFont(F.body)
    Style.color("sello")
    love.graphics.printf(label, x, 66, 150, "center")
    local real = shown == id
    love.graphics.setFont(F.name)
    Style.color("tinta")
    love.graphics.printf(Characters[shown].name, cx - 90, 218, 180, "center")
    love.graphics.setFont(F.body)
    if real then
        Style.color("tinta")
        love.graphics.printf("Salud " .. M.health_of(id, weapon_id), cx - 90, 238, 180, "center")
        Style.color("tinta_suave")
        Style.wrap(Text.trait_text(Characters[id], Weapons[weapon_id]) .. ".", cx - 90, 252, 180, "center")
    end
end

local function draw_sorteo(self, F)
    local az = self.az
    local settled = self:settled()
    local order = Characters.order
    local function cycle(real, offset)
        if settled then return real end
        return order[(math.floor(self.t * 16) + offset) % #order + 1]
    end
    draw_fighter(self, F, az.player, cycle(az.player, 0), az.weapon, 20, Text.AZAR_YOU, 95)
    draw_fighter(self, F, az.rival, cycle(az.rival, 2), az.weapon, 470, Text.AZAR_RIVAL, 545)
    -- el arma, la misma para los dos, en el centro
    local W = Weapons[settled and az.weapon or Weapons.order[(math.floor(self.t * 16) + 1) % #Weapons.order + 1]]
    local box = { x = 200, y = 92, w = 240, h = 100 }
    Style.card(box, "tinta", 2)
    rect("papel_claro", box.x + 2, box.y + 2, box.w - 4, box.h - 4)
    love.graphics.setFont(F.name)
    Style.color("tinta")
    love.graphics.printf(W.name, box.x, box.y + 10, box.w, "center")
    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    love.graphics.printf(W.capacity .. " recámaras", box.x, box.y + 30, box.w, "center")
    Style.color("tinta")
    local pts = Select.tile_icon({ x = 0, y = box.y + 14, w = 300, h = box.h - 14 }, W)
    local lo, hi = math.huge, -math.huge
    for _, p in ipairs(pts) do lo, hi = math.min(lo, p[1]), math.max(hi, p[1]) end
    local shift = box.x + box.w / 2 - (lo + hi) / 2
    for _, p in ipairs(pts) do love.graphics.circle("fill", p[1] + shift, p[2], Select.ICON.dot) end
    if settled then
        Style.color("sello")
        love.graphics.printf(Text.AZAR_SAME_WEAPON, box.x, box.y + box.h + 6, box.w, "center")
    end
    if settled then
        Style.button(M.SETTLE, F.body, Style.inside(M.SETTLE, self.mx, self.my))
    end
end

-- Columna de la cartuchera de un lado: base de Plomo y balas elegidas (R11.3).
local function draw_column(self, F, side, C)
    local az = self.az
    local id = side == "player" and az.player or az.rival
    local base = Draft.base(Weapons[az.weapon])
    local picks = self.vis.picks[side]
    love.graphics.setFont(F.name)
    Style.color(side == "player" and "sello" or "tinta")
    love.graphics.printf(side == "player" and Text.AZAR_YOU or Text.AZAR_RIVAL, C.x, C.y - 2, C.w, "center")
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(Characters[id].name, C.x, C.y + 16, C.w, "center")
    Style.color("tinta_suave")
    love.graphics.printf(Text.azar_cartridge(base + #picks, side), C.x, C.y + 30, C.w, "center")
    local y = C.y + 48
    local function row(bullet, label)
        Sprites.draw("icon_" .. Sprites.ICON_OF[bullet], C.x + 8, y + 1, 1)
        love.graphics.setFont(F.body)
        Style.color("tinta")
        love.graphics.print(label, C.x + 22, y)
        y = y + 14
    end
    if base > 0 then row(AzarData.base_bullet, Text.bullet_name(AzarData.base_bullet) .. " x" .. base) end
    for _, b in ipairs(picks) do row(b, Text.bullet_name(b)) end
end

local function draw_card(self, F, i, id)
    local n = #self.az.pool
    local r = M.card_rect(i, n)
    local taken = self.vis.taken[i]
    local rarity = Text.bullet_rarity(id)
    local flash = self.flash and self.flash.ev.index == i
    local lit = (i == self.sel and not taken and not self:busy() and self.az.draft.turn == "player") or flash
    rect("papel_claro", r.x, r.y, r.w, r.h)
    Style.rarity_card(r, rarity, lit)
    draw_cart(id, r.x + math.floor((r.w - 18) / 2), r.y + 4, 2)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    Style.wrap(Text.bullet_name(id), r.x + 1, r.y + 44, r.w - 2, "center")
    if taken then rect("sombra", r.x + 1, r.y + 1, r.w - 2, r.h - 2, 0.5) end
    if flash then rect("laton_claro", r.x + 1, r.y + 1, r.w - 2, r.h - 2, 0.35) end
end

local function draw_pick(self, F)
    local az = self.az
    -- titular y arma
    love.graphics.setFont(F.name)
    Style.color(self:busy() and "tinta" or "sello")
    love.graphics.printf(self:headline(), M.CARD.x - 20, 10, M.CARD.area + 40, "center")
    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    love.graphics.printf(Weapons[az.weapon].name .. ": cada uno elige " .. az.draft.picks_each
        .. " y empieza con " .. Draft.base(Weapons[az.weapon]) .. " de Plomo.", M.CARD.x - 10, 32, M.CARD.area + 20, "center")
    for i, id in ipairs(az.pool) do draw_card(self, F, i, id) end
    draw_column(self, F, "player", M.LEFT)
    draw_column(self, F, "rival", M.RIGHT)
    -- la tarjeta marcada
    local I = M.INFO
    Style.card(I, "tinta", 1)
    local id = az.pool[self.sel]
    if id and not az.draft.done then
        love.graphics.setFont(F.name)
        Style.color("tinta")
        love.graphics.print(Text.bullet_name(id), I.x + 8, I.y + 6)
        local rarity = Text.bullet_rarity(id)
        love.graphics.setFont(F.body)
        Style.color(Style.rarity_color(rarity))
        love.graphics.printf(Text.rarity_name(rarity), I.x, I.y + 8, I.w - 8, "right")
        Style.color("tinta")
        Style.wrap(Text.bullet_desc(id) .. ".", I.x + 8, I.y + 26, I.w - 16, "left")
    elseif az.draft.done then
        love.graphics.setFont(F.body)
        Style.color("tinta")
        Style.wrap("Las balas están repartidas. Cada lado lleva su base de Plomo y lo que ha elegido.",
            I.x + 8, I.y + 8, I.w - 16, "left")
    end
    if az.draft.done and not self:busy() then
        Style.button(M.NEXT, F.body, Style.inside(M.NEXT, self.mx, self.my))
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()
    if self.phase == "draw" then
        love.graphics.setFont(F.title)
        Style.color("sello")
        love.graphics.printf(Text.AZAR_TITLE, 0, 8, Canvas.W, "center")
        love.graphics.setFont(F.body)
        Style.color("tinta_suave")
        love.graphics.printf(Text.azar_streak(self.az.streak) .. "   Mejor: " .. (self.az.best_at_start or 0), 0, 34, Canvas.W, "center")
        draw_sorteo(self, F)
    else
        draw_pick(self, F)
    end
    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    local help = self.phase == "draw" and Text.AZAR_HELP_DRAW
        or (self.az.draft.done and Text.AZAR_HELP_DONE or Text.azar_help_pick(self.az.weapon))
    love.graphics.printf(help, 10, 322, Canvas.W - 20, "center")
    Style.color("blanco")
    Canvas.finish()
end

return M
