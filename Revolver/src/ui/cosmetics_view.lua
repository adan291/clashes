-- Pantalla de aspectos (Spec 006 R4.3, R4.5), desde la selección con la tecla A. A la izquierda
-- el pistolero en grande con lo equipado (y la ficha señalada a prueba); a la derecha una fila
-- por capa (sombrero, ropa, acabado del arma) con el aspecto base y los de src/data/cosmetics.lua.
-- Cada ficha bloqueada dice qué hay que lograr. Solo presentación: equipar no toca ninguna regla.
-- Teclas: flechas mueven la ficha, Intro o Espacio equipa, Tab cambia de personaje, A o
-- Retroceso vuelve. Ratón: clic en una ficha la equipa.
local Screens = require("src.ui.screens")
local Style = require("src.ui.style")
local Canvas = require("src.ui.canvas")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Save = require("src.save")
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Looks = require("src.ui.looks")
local Cosmetics = require("src.data.cosmetics")
local Characters = require("src.data.characters")
local Unlocks = require("src.rules.unlocks")

local M = {}

M.music_key = "select"

M.LAYER_NAME = { hat = "SOMBRERO", outfit = "ROPA", weapon = "ACABADO DEL ARMA" }
M.FIG = { x = 29, y = 68, scale = 4 } -- 40x56 x4 = 160x224
M.PANEL = { x = 14, y = 44, w = 190, h = 266 }
M.TILE = { x0 = 218, w = 97, h = 48, gap = 6, y0 = 58, row = 76 }
M.BACK = { x = 476, y = 330, w = 150, h = 22, label = "[A] Volver" }
-- Flechas para cambiar de personaje con el ratón, a los lados del nombre.
M.PREV = { x = M.PANEL.x + 4, y = M.PANEL.y + 3, w = 18, h = 18, label = "<" }
M.NEXT = { x = M.PANEL.x + M.PANEL.w - 22, y = M.PANEL.y + 3, w = 18, h = 18, label = ">" }

-- Cambia el personaje que se ve: step = 1 (siguiente) o -1 (anterior).
function M:next_character(step)
    local n = #Characters.order
    self.char_i = (self.char_i - 1 + (step or 1)) % n + 1
    Sfx.play("ui")
end

-- seed y weapon vuelven a la selección tal cual. character: el que se ve (por defecto el último
-- elegido en la selección y, si no hay, el primero). Lo equipado es de ese personaje (Spec 013 R6.1).
-- from = "street": se ha abierto desde el letrero de la calle y se vuelve a ella (Spec 007 R1.3).
-- mode: modo de la selección de la que viene (Spec 007 R3.1), para volver a la misma.
function M:enter(seed, weapon, character, from, mode, photo, most_wanted)
    self.photo = photo -- reto de La Horca en marcha: vuelve a la selección con él
    self.most_wanted = most_wanted
    self.seed = seed
    self.from = from
    self.mode = mode
    self.weapon = weapon
    self.row, self.col = 1, 1
    self.mx, self.my = nil, nil
    self.t = 0
    self.msg = nil
    self.progress = Save.load_progress()
    character = character or self.progress.last.character
    self.char_i = 1
    for i, id in ipairs(Characters.order) do
        if id == character then self.char_i = i end
    end
    -- Un guardado antiguo desbloquea con lo ya logrado (mismas mejores rachas).
    local new = Unlocks.check(self.progress).cosmetics
    if #new > 0 then
        for _, id in ipairs(new) do self.progress.unlocked[id] = true end
        Save.save_progress(self.progress)
    end
    Looks.set(self.progress.equipped)
end

-- Aspectos de una capa: el base (id nil) y los de los datos, en orden.
function M.options(layer)
    local list = { { id = nil, layer = layer, name = "Base" } }
    for _, c in ipairs(Cosmetics.list) do
        if c.layer == layer then list[#list + 1] = c end
    end
    return list
end

-- Lo equipado por el personaje que se ve ({ [capa] = id }).
function M:equipped()
    return self.progress.equipped[Characters.order[self.char_i]] or {}
end

function M:is_unlocked(opt)
    return opt.id == nil or self.progress.unlocked[opt.id] == true
end

-- Fichas: { opt, row, col, x, y, w, h, locked, equipped } en coordenadas del lienzo.
function M:tiles()
    local T, out = M.TILE, {}
    for r, layer in ipairs(Cosmetics.LAYERS) do
        for c, opt in ipairs(M.options(layer)) do
            out[#out + 1] = { opt = opt, row = r, col = c, x = T.x0 + (c - 1) * (T.w + T.gap),
                y = T.y0 + (r - 1) * T.row, w = T.w, h = T.h, locked = not self:is_unlocked(opt),
                equipped = self:equipped()[layer] == opt.id }
        end
    end
    return out
end

function M:current()
    for _, tile in ipairs(self:tiles()) do
        if tile.row == self.row and tile.col == self.col then return tile end
    end
end

-- Equipa la ficha (o avisa si está bloqueada). true si quedó equipada.
function M:equip(tile)
    local opt = tile.opt
    if tile.locked then
        self.msg = opt.name .. " sigue bloqueado."
        return false
    end
    local id = Characters.order[self.char_i]
    self.progress.equipped[id] = self.progress.equipped[id] or {}
    self.progress.equipped[id][opt.layer] = opt.id
    Save.save_progress(self.progress)
    Looks.set(self.progress.equipped)
    self.msg = nil
    Sfx.play("ui")
    return true
end

-- Lo que se ve: lo equipado con la ficha señalada a prueba.
function M:preview()
    local eq = {}
    for k, v in pairs(self:equipped()) do eq[k] = v end
    local tile = self:current()
    if tile then eq[tile.opt.layer] = tile.opt.id end
    return Looks.dress(Characters.order[self.char_i], self.weapon, eq), tile
end

-- Texto bajo las fichas: estado de la señalada y, si está bloqueada, su condición (R4.3).
function M:detail()
    local tile = self:current()
    local opt = tile.opt
    if tile.locked then
        local best = Unlocks.top_streak(self.progress.best)
        return opt.name .. ": BLOQUEADO. " .. Unlocks.describe(opt.unlock) .. ". Tu mejor racha: " .. best .. ".", true
    end
    local what = opt.id and opt.name or ("Base: el " .. (opt.layer == "weapon" and "acabado" or "aspecto")
        .. " propio de cada personaje")
    if tile.equipped then return what .. ". Equipado.", false end
    return what .. ". [Intro] para equipar.", false
end

function M:back()
    Sfx.play("ui")
    if self.from == "street" then
        return Screens.switch(require("src.ui.street_view"), self.seed)
    end
    Screens.switch(require("src.ui.select"), self.seed, self.weapon, self.mode, { photo = self.photo, most_wanted = self.most_wanted })
end

function M:keypressed(key)
    local rows = #Cosmetics.LAYERS
    if key == "a" or key == "backspace" then return self:back() end
    if key == "up" then self.row = (self.row - 2) % rows + 1
    elseif key == "down" then self.row = self.row % rows + 1
    elseif key == "left" or key == "right" then
        local n = #M.options(Cosmetics.LAYERS[self.row])
        self.col = (self.col - 1 + (key == "left" and -1 or 1)) % n + 1
    elseif key == "tab" then
        self:next_character(love.keyboard and love.keyboard.isDown and love.keyboard.isDown("lshift", "rshift") and -1 or 1)
    elseif key == "q" or key == "e" then
        self:next_character(key == "q" and -1 or 1)
    elseif key == "return" or key == "kpenter" or key == "space" then
        self:equip(self:current())
        return
    else
        return
    end
    self.msg = nil
end

function M:pointer_down(x, y)
    if Style.inside(M.BACK, x, y) then return self:back() end
    if Style.inside(M.PREV, x, y) then return self:next_character(-1) end
    if Style.inside(M.NEXT, x, y) then return self:next_character(1) end
    for _, tile in ipairs(self:tiles()) do
        if Style.inside(tile, x, y) then
            self.row, self.col = tile.row, tile.col
            self:equip(tile)
            return
        end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(Style.to_canvas(x, y))
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

function M:update(dt)
    self.t = (self.t or 0) + dt
end

local function draw_tile(tile, F, cursor, hover)
    Style.card(tile, cursor and "sello" or "tinta", cursor and 2 or 1)
    if tile.locked then
        Style.color("sombra", 0.35)
        love.graphics.rectangle("fill", tile.x + 1, tile.y + 1, tile.w - 2, tile.h - 2)
    elseif hover and not cursor then
        Style.color("laton_claro", 0.35)
        love.graphics.rectangle("fill", tile.x + 1, tile.y + 1, tile.w - 2, tile.h - 2)
    end
    love.graphics.setFont(F.body)
    Style.color(tile.locked and "tinta_suave" or "tinta")
    Style.wrap(tile.opt.name, tile.x + 5, tile.y + 2, tile.w - 10, "left")
    if tile.equipped then
        Style.color("sello")
        love.graphics.print("EQUIPADO", tile.x + 5, tile.y + tile.h - 15)
    elseif tile.locked then
        Style.color("sello")
        love.graphics.print("BLOQUEADO", tile.x + 5, tile.y + tile.h - 15)
    else
        Style.color("tinta_suave")
        love.graphics.print("disponible", tile.x + 5, tile.y + tile.h - 15)
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()

    love.graphics.setFont(F.title)
    Style.color("sello")
    love.graphics.printf("ASPECTOS", 0, 6, Canvas.W, "center")
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf("Solo cambian el dibujo. Se ganan con logros de racha y jefes.", 16, 28, Canvas.W - 32, "center")

    -- Pistolero en grande (R4.5). Con la ficha en el acabado, apuntando para que se vea el arma.
    local P = M.PANEL
    Style.card(P, "tinta", 1)
    local id = Characters.order[self.char_i]
    local name = Characters[id].name
    love.graphics.setFont(F.name:getWidth(name:upper()) <= P.w - 52 and F.name or F.body)
    Style.color("tinta")
    love.graphics.printf(name, P.x + 24, P.y + 5, P.w - 48, "center")
    Style.button(M.PREV, F.body, Style.inside(M.PREV, self.mx, self.my))
    Style.button(M.NEXT, F.body, Style.inside(M.NEXT, self.mx, self.my))
    local def, tile = self:preview()
    local aim = tile and tile.opt.layer == "weapon"
    Figure.draw(def, aim and "fire" or "idle", aim and 10 or self.t, M.FIG.x, M.FIG.y, M.FIG.scale)
    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    love.graphics.printf("[Q] [E] o < >: otro personaje", P.x, P.y + P.h - 13, P.w, "center")

    -- Fichas por capa
    for r, layer in ipairs(Cosmetics.LAYERS) do
        love.graphics.setFont(F.body)
        Style.color("tinta")
        love.graphics.print(M.LAYER_NAME[layer], M.TILE.x0, M.TILE.y0 + (r - 1) * M.TILE.row - 13)
    end
    for _, t in ipairs(self:tiles()) do
        draw_tile(t, F, t.row == self.row and t.col == self.col, Style.inside(t, self.mx, self.my))
    end

    -- Estado de la ficha señalada y su condición
    local text, locked = self:detail()
    love.graphics.setFont(F.body)
    Style.color(locked and "sello" or "tinta")
    Style.wrap(self.msg and (self.msg .. " " .. text) or text, M.TILE.x0, 286, Canvas.W - M.TILE.x0 - 14, "left")

    Style.color("tinta_suave")
    love.graphics.print("[Flechas] elegir   [Intro] equipar", 16, 334)
    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))

    Style.color("blanco")
    Canvas.finish()
end

return M
