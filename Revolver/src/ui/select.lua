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
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Weapons = require("src.data.weapons")
local Looks = require("src.ui.looks")

local M = {}

M.music_key = "select"

-- Rejilla 2x2: columnas xs, filas ys; la tarjeta i va en la fila ceil(i/2), columna 1 o 2.
M.CARD = { w = 300, h = 116, xs = { 18, 322 }, ys = { 74, 194 } }
M.HINT_Y = 312 -- bajo las tarjetas: ventaja e inconveniente del arma
-- Fila de armas (Spec 006 R3.3): una ficha por arma de Weapons.order, teclas Q W E R.
M.WEAPON_KEYS = { "q", "w", "e", "r" }
M.TILE = { w = 148, h = 26, y = 45, x0 = 14, gap = 6 }

-- Resumen de la racha en una línea, con el jefe y la curación de los datos.
function M.run_line()
    return "Racha hasta perder. Jefe cada " .. Rivals.bosses.every .. " duelos. Al ganar, +"
        .. Balance.heal_between_duels .. " salud y recompensa"
end

-- weapon (opcional): el arma que estaba elegida al volver de la pantalla de aspectos.
function M:enter(seed, weapon)
    self.seed = seed or os.time()
    self.mx, self.my = nil, nil
    self.best = Save.load_best()
    self.weapon = Weapons.default
    if weapon and Weapons[weapon] and M.is_unlocked(weapon, self.best) then self.weapon = weapon end
    self.msg = nil
end

-- Botón de la pantalla de aspectos (tecla A, Spec 006 R4.5), arriba a la derecha.
M.LOOKS = { x = 522, y = 9, w = 96, h = 16, label = "[A] Aspectos" }

function M:open_looks()
    Sfx.play("ui")
    Screens.switch(require("src.ui.cosmetics_view"), self.seed, self.weapon)
end

-- Mejor racha entre todos los personajes (desbloquea las armas, R3.6).
function M.top_streak(best)
    local top = 0
    for _, n in pairs(best or {}) do
        if type(n) == "number" and n > top then top = n end
    end
    return top
end

function M.is_unlocked(weapon_id, best)
    return (Weapons[weapon_id].unlock_streak or 0) <= M.top_streak(best)
end

-- Aviso de un arma bloqueada: qué hay que hacer y cuánto llevas.
function M.lock_text(weapon_id, best)
    local w = Weapons[weapon_id]
    return w.name .. " bloqueada: llega a una racha de " .. w.unlock_streak .. " con cualquier personaje (tu mejor: "
        .. M.top_streak(best) .. ")."
end

-- Fichas de armas: { id, key, x, y, w, h, locked } en coordenadas del lienzo.
function M:tiles()
    local T, list = M.TILE, {}
    for i, id in ipairs(Weapons.order) do
        list[i] = { id = id, key = M.WEAPON_KEYS[i], x = T.x0 + (i - 1) * (T.w + T.gap), y = T.y, w = T.w, h = T.h,
            locked = not M.is_unlocked(id, self.best) }
    end
    return list
end

-- Elige arma; una bloqueada no se elige y avisa. true si queda elegida.
function M:set_weapon(id)
    if not M.is_unlocked(id, self.best) then
        self.msg = M.lock_text(id, self.best)
        return false
    end
    self.weapon = id
    self.msg = nil
    Sfx.play("ui")
    return true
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
    local run = Run.new(id, self.weapon, self.seed)
    Screens.switch(require("src.ui.load_view"), run, self.seed)
end

function M:keypressed(key)
    if key == "a" then return self:open_looks() end
    for _, w in ipairs(self:tiles()) do
        if w.key == key then self:set_weapon(w.id) return end
    end
    for _, c in ipairs(self:cards()) do
        if c.key == key then return self:choose(c.id) end
    end
end

function M:pointer_down(x, y)
    if Style.inside(M.LOOKS, x, y) then return self:open_looks() end
    for _, w in ipairs(self:tiles()) do
        if Style.inside(w, x, y) then self:set_weapon(w.id) return end
    end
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

local function draw_card(c, F, hover, best, t, weapon)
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
    local cx, cy = x0, c.y + 51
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
    love.graphics.print(M.best_line(best), cx, c.y + c.h - 17)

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

    -- Pistolero en pequeño (x1) abajo a la derecha (Spec 006, R1.1); celebra con el ratón encima.
    local P = M.figure_rect(c)
    Figure.draw(Looks.dress(c.id, weapon, Looks.get()), hover and "win" or "idle", t, P.x, P.y, 1)
end

-- Caja del pistolero x1 dentro de la tarjeta.
function M.figure_rect(c)
    -- Bajo el título "Cartuchera" (hasta y + 66) y con los pies en el borde de la tarjeta.
    return { x = c.x + c.w - 44, y = c.y + c.h - 56, w = Figures.W, h = Figures.H }
end

function M:update(dt)
    self.t = (self.t or 0) + dt
end

-- Ficha de un arma: nombre con su tecla y capacidad o, si está bloqueada, la racha que pide.
local function draw_tile(w, F, selected, hover)
    local W = Weapons[w.id]
    Style.card(w, selected and "sello" or "tinta", selected and 2 or 1)
    if w.locked then
        Style.color("sombra", 0.35)
        love.graphics.rectangle("fill", w.x + 1, w.y + 1, w.w - 2, w.h - 2)
    elseif hover and not selected then
        Style.color("laton_claro", 0.35)
        love.graphics.rectangle("fill", w.x + 1, w.y + 1, w.w - 2, w.h - 2)
    end
    love.graphics.setFont(F.body)
    Style.color(w.locked and "tinta_suave" or (selected and "sello" or "tinta"))
    love.graphics.print("[" .. w.key:upper() .. "] " .. W.name, w.x + 6, w.y + 1)
    if w.locked then
        Style.color("sello")
        love.graphics.print("BLOQUEADA: racha " .. W.unlock_streak, w.x + 6, w.y + 12)
    else
        Style.color("tinta_suave")
        love.graphics.print(W.capacity .. " recámaras" .. (W.layout == "row" and ", en fila" or ""), w.x + 6, w.y + 12)
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()

    love.graphics.setFont(F.title)
    Style.color("sello")
    love.graphics.printf("ELIGE PERSONAJE Y ARMA", 0, 6, Canvas.W, "center")
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(M.run_line(), 16, 28, Canvas.W - 32, "center")
    Style.button(M.LOOKS, F.body, Style.inside(M.LOOKS, self.mx, self.my))

    local shown, hover_w = self.weapon, nil
    for _, w in ipairs(self:tiles()) do
        local over = Style.inside(w, self.mx, self.my)
        if over then hover_w = w.id end
        draw_tile(w, F, w.id == self.weapon, over)
    end
    for _, c in ipairs(self:cards()) do
        draw_card(c, F, Style.inside(c, self.mx, self.my), (self.best or {})[c.id], self.t or 0, self.weapon)
    end

    -- Ventaja e inconveniente del arma señalada (o de la elegida); aviso si está bloqueada.
    local W = Weapons[hover_w or shown]
    love.graphics.setFont(F.body)
    local y = M.HINT_Y + 4
    if self.msg and not hover_w then
        Style.color("sello")
        love.graphics.printf(self.msg, 16, y + 6, Canvas.W - 32, "center")
    elseif hover_w and not M.is_unlocked(hover_w, self.best) then
        Style.color("sello")
        love.graphics.printf(M.lock_text(hover_w, self.best), 16, y + 6, Canvas.W - 32, "center")
    else
        Style.color("tinta")
        love.graphics.print(W.name .. ". Ventaja: " .. W.pro, 16, y)
        Style.color("sello")
        love.graphics.print("Inconveniente: " .. W.con, 16, y + 12)
    end

    Style.color("blanco")
    Canvas.finish()
end

return M