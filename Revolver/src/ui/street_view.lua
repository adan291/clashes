-- La calle (Spec 007, R1.1 y R1.2): primera pantalla. Dos fachadas (El Polvorín y La Horca), el
-- pistolero del jugador con su aspecto, izquierda/derecha o ratón eligen saloon, Intro o clic lo
-- hace caminar hasta la puerta, las puertas batientes se abren y se entra. Solo presentación: no
-- hay reglas. El Polvorín lleva a su interior (polvorin_view.lua) y La Horca al suyo
-- (horca_view.lua, o name_view.lua la primera vez); su fachada lleva carteles con las mejores
-- fotos locales (R1.4). Todo el dibujo sale de la paleta y de rectángulos: sin assets externos.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Looks = require("src.ui.looks")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Settings = require("src.settings")
local Photos = require("src.photos_online") -- misma interfaz que src/photos.lua (R4.7)
local Balance = require("src.data.run")
local Horca = require("src.ui.horca_view")

local M = {}

M.music_key = "select"

-- Tiempos y distancias de la animación (datos, no código): píxeles por segundo, segundos.
M.TIMING = { speed = 110, step_every = 0.3, open = 0.4, enter = 0.6 }

M.FIGURE_SCALE = 2
M.START_X = 320       -- centro de la calle, donde espera el pistolero
M.FEET_STREET = 322   -- y de los pies caminando por la calle
M.FEET_DOOR = 306     -- y de los pies al cruzar la puerta
M.GROUND = 300        -- base de las fachadas

-- Fachadas: x, ancho y puerta (centro) de cada saloon, en el orden de la selección.
M.BUILDINGS = {
    { id = "polvorin", name = "EL POLVORÍN", caption = "El Polvorín: El Camino, racha y práctica", x = 20, w = 264 },
    { id = "horca", name = "LA HORCA", caption = "La Horca: retos a pistoleros", x = 356, w = 264 },
}
for _, b in ipairs(M.BUILDINGS) do b.cx = b.x + b.w / 2 end

M.DOOR = { w = 88, h = 112 } -- hueco de la puerta; la figura (112 de alto a escala 2) cabe justo
M.TOP = 100                  -- y desde la que un clic cuenta como la fachada

function M.door_x(i) return M.BUILDINGS[i].cx end

-- Letrero colgado sobre el callejón (R1.3): cada entrada con su tecla directa.
M.SIGN = { x = 264, y = 22, w = 112, h = 77 } -- 5 entradas; acaba en y 99, sobre la zona de clic de las fachadas (M.TOP)
M.MENU = {
    { id = "options", key = "o", label = "[O] Opciones" },
    { id = "looks", key = "a", label = "[A] Aspectos" },
    { id = "armeria", key = "r", label = "[R] Armería" }, -- Spec 017 R1.2
    { id = "credits", key = "c", label = "[C] Créditos" },
    { id = "quit", key = "s", label = "[S] Salir" },
}

function M.menu_rect(i)
    local S = M.SIGN
    return { x = S.x + 6, y = S.y + 5 + (i - 1) * 13, w = S.w - 12, h = 13 }
end

function M:menu_at(x, y)
    for i = 1, #M.MENU do
        if Style.inside(M.menu_rect(i), x, y) then return i end
    end
    return nil
end

-- Abre una entrada del letrero (solo con el pistolero parado).
function M:open_menu(id)
    if self.phase ~= "idle" then return end
    Sfx.play("ui")
    if id == "options" then
        Screens.switch(require("src.ui.options_view"), self.seed)
    elseif id == "looks" then
        Screens.switch(require("src.ui.cosmetics_view"), self.seed, Weapons.default, nil, "street")
    elseif id == "armeria" then
        Screens.switch(require("src.ui.armeria_view"), self.seed)
    elseif id == "credits" then
        Screens.switch(require("src.ui.credits_view"), self.seed)
    elseif id == "quit" then
        self.quit = true
        if love.event and love.event.quit then love.event.quit(0) end
    end
end

-- Pistolero: el primero de la lista con el arma por defecto y los aspectos equipados.
local function look()
    return Looks.dress(Characters.order[1], Weapons.default, Looks.get(Characters.order[1]))
end

function M:enter(seed)
    self.seed = seed or os.time()
    self.sel = 1
    self.phase = "idle" -- idle, walk, open, enter, done
    self.px = M.START_X
    self.feet = M.FEET_STREET
    self.t, self.pt = 0, 0
    self.door = 0       -- 0 cerrada, 1 abierta
    self.dark = 0       -- cuánto se ha tragado la oscuridad al pistolero (0 a 1)
    self.step_t = 0
    self.facing_left = false
    self.mx, self.my = nil, nil
    -- Carteles de la fachada de La Horca (R1.4): las mejores fotos locales.
    self.wanted = Photos.list({ sort = "streak", limit = Balance.street_posters })
end

-- Elige saloon (solo parado). dir = -1 izquierda, 1 derecha.
function M:move(dir)
    if self.phase ~= "idle" then return end
    local n = math.max(1, math.min(#M.BUILDINGS, self.sel + dir))
    if n ~= self.sel then
        self.sel = n
        Sfx.play("ui")
    end
end

function M:select(i)
    if self.phase ~= "idle" or i == self.sel then return end
    self.sel = i
    Sfx.play("ui")
end

-- El pistolero echa a andar hacia la puerta elegida.
function M:go()
    if self.phase ~= "idle" then return end
    self.phase, self.pt = "walk", 0
    self.facing_left = M.door_x(self.sel) < self.px
    Sfx.play("ui")
end

-- Hacia dónde mira (true = izquierda).
function M:flip()
    if self.phase == "idle" then return M.door_x(self.sel) < M.START_X end
    return self.facing_left
end

-- Pasa a la pantalla de la puerta: El Polvorín, o La Horca (que pide el nombre la primera vez).
function M:finish()
    self.phase = "done"
    if M.BUILDINGS[self.sel].id == "polvorin" then
        return Screens.switch(require("src.ui.polvorin_view"), self.seed)
    end
    Screens.switch(require("src.ui.horca_view").entry_screen(), self.seed)
end

-- Termina de golpe la caminata en marcha (lo usa --keys antes de cada tecla, para capturas).
function M:skip()
    local guard = 0
    while (self.phase == "walk" or self.phase == "open" or self.phase == "enter") and guard < 60 * 30 do
        self:update(1 / 60)
        guard = guard + 1
    end
end

function M:update(dt)
    self.t = self.t + dt
    local T = M.TIMING
    if self.phase == "walk" then
        local target = M.door_x(self.sel)
        local dir = target < self.px and -1 or 1
        self.px = self.px + dir * T.speed * dt
        self.step_t = self.step_t + dt
        if self.step_t >= T.step_every then
            self.step_t = self.step_t - T.step_every
            Sfx.play("step")
        end
        if (dir == -1 and self.px <= target) or (dir == 1 and self.px >= target) then
            self.px = target
            self.phase, self.pt = "open", 0
            Sfx.play("door")
        end
    elseif self.phase == "open" then
        self.pt = self.pt + dt
        self.door = math.min(1, self.pt / T.open)
        if self.pt >= T.open then self.phase, self.pt = "enter", 0 end
    elseif self.phase == "enter" then
        self.pt = self.pt + dt
        local k = math.min(1, self.pt / T.enter)
        self.feet = M.FEET_STREET + (M.FEET_DOOR - M.FEET_STREET) * k
        self.dark = k
        if self.pt >= T.enter then self:finish() end
    end
end

-- Recuadro de una fachada para el ratón (coordenadas del lienzo).
function M.building_rect(i)
    local b = M.BUILDINGS[i]
    return { x = b.x, y = M.TOP, w = b.w, h = M.GROUND - M.TOP }
end

function M:building_at(x, y)
    for i = 1, #M.BUILDINGS do
        if Style.inside(M.building_rect(i), x, y) then return i end
    end
    return nil
end

-- Esc en la calle (Spec 008 R2.2): pregunta antes de cerrar el juego.
M.QUIT_TEXT = "¿Salir del juego?"
function M:escape()
    require("src.ui.confirm").open(M.QUIT_TEXT, function() love.event.quit(0) end)
end

function M:keypressed(key)
    if key == "left" then self:move(-1)
    elseif key == "right" then self:move(1)
    elseif key == "return" or key == "kpenter" or key == "space" then self:go()
    else
        for _, m in ipairs(M.MENU) do
            if m.key == key then return self:open_menu(m.id) end
        end
    end
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
    local i = self:building_at(self.mx, self.my)
    if i then self:select(i) end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local cx, cy = Style.to_canvas(x, y)
    local m = self:menu_at(cx, cy)
    if m then return self:open_menu(M.MENU[m].id) end
    local i = self:building_at(cx, cy)
    if i then
        self:select(i)
        self:go()
    end
end

-- Dibujo -----------------------------------------------------------------------------------

local function rect(color, x, y, w, h, a)
    Style.color(color, a)
    love.graphics.rectangle("fill", x, y, w, h)
end

local function draw_sky()
    local bands = { { "tela_azul_osc", 0, 50 }, { "tela_azul", 50, 50 }, { "papel_osc", 100, 50 },
        { "laton", 150, 50 }, { "papel_quemado", 200, 100 } }
    for _, b in ipairs(bands) do rect(b[1], 0, b[2], Canvas.W, b[3]) end
    Style.color("laton_claro") -- sol bajo, visible por el callejón
    love.graphics.circle("fill", M.START_X, 168, 26, 24)
    -- mesetas lejanas
    Style.color("madera")
    love.graphics.polygon("fill", 0, 300, 0, 250, 40, 246, 60, 232, 120, 232, 140, 250, 200, 252, 240, 300)
    love.graphics.polygon("fill", 400, 300, 430, 254, 470, 246, 500, 226, 560, 226, 580, 248, 640, 250, 640, 300)
    Style.color("madera_osc")
    love.graphics.polygon("fill", 250, 300, 280, 268, 330, 262, 372, 270, 400, 300)
end

local function draw_street()
    rect("papel_osc", 0, 314, Canvas.W, 46)
    for _, y in ipairs({ 330, 346 }) do
        for x = ((y == 330) and 8 or 40), Canvas.W, 80 do rect("papel_quemado", x, y, 36, 2) end
    end
    rect("sombra", 0, 313, Canvas.W, 1)
    -- tablones de la acera
    rect("madera", 0, M.GROUND, Canvas.W, 14)
    for x = 0, Canvas.W, 24 do rect("madera_osc", x, M.GROUND, 1, 14) end
    rect("madera_osc", 0, M.GROUND + 7, Canvas.W, 1)
end

-- Persiana de la puerta: dos hojas de madera que giran hacia dentro (se ven cada vez más finas).
local function draw_doors(cx, k)
    local D = M.DOOR
    local x0, y0 = cx - D.w / 2, M.GROUND - D.h
    local leaf_h = 62
    local leaf_w = math.max(4, math.floor((D.w / 2) * (1 - 0.86 * k)))
    for _, side in ipairs({ -1, 1 }) do
        local x = side == -1 and x0 or (x0 + D.w - leaf_w)
        local y = M.GROUND - leaf_h
        rect("madera", x, y, leaf_w, leaf_h)
        rect("madera_osc", x, y, leaf_w, 3)
        rect("laton_osc", x, y + 3, leaf_w, 1)
        if leaf_w > 12 then
            for sx = x + 6, x + leaf_w - 3, 7 do rect("madera_osc", sx, y + 6, 1, leaf_h - 8) end
        end
        Style.color("tinta")
        love.graphics.setLineStyle("rough")
        love.graphics.rectangle("line", x + 0.5, y + 0.5, leaf_w - 1, leaf_h - 1)
    end
end

local function draw_window(x, y, w, h)
    rect("laton_osc", x - 3, y - 3, w + 6, h + 6)
    rect("sombra", x, y, w, h)
    rect("laton_claro", x + 2, y + 2, w - 4, h - 4, 0.55) -- luz de dentro
    rect("laton_osc", x + w / 2 - 1, y, 2, h)
    rect("laton_osc", x, y + h / 2 - 1, w, 2)
end

local function draw_building(i, F, open, t, wanted)
    local b = M.BUILDINGS[i]
    local x, w, cx = b.x, b.w, b.cx
    local wall, wall_dark = "papel_quemado", "madera"
    if b.id == "horca" then wall, wall_dark = "madera", "madera_osc" end
    local top = 112

    if b.id == "horca" then -- la horca asoma sobre el tejado
        rect("tinta", x + w - 52, 66, 8, top - 66)
        rect("tinta", x + w - 108, 66, 64, 7)
        rect("tinta", x + w - 108, 66, 4, 24)
        rect("tinta_suave", x + w - 80, 73, 2, 18)
        Style.color("tinta_suave")
        love.graphics.circle("line", x + w - 79, 95, 5, 12)
        rect("tinta", x + w - 60, top - 12, 24, 12)
    else -- cartel de dinamita sobre el tejado
        Style.color("tinta")
        love.graphics.circle("fill", cx, 86, 13, 16)
        rect("laton_osc", cx - 2, 70, 4, 6)
        rect("tinta_suave", cx + 2, 66, 8, 2)
        local flick = (math.floor(t * 8) % 2 == 0) and "fogonazo" or "sello_claro"
        rect(flick, cx + 10, 62, 4, 4)
        rect("acero_claro", cx - 7, 80, 4, 4)
    end

    -- fachada con frontón escalonado
    rect(wall, x + 40, top, w - 80, 16)
    rect(wall, x, top + 16, w, M.GROUND - top - 16)
    rect(wall_dark, x + 40, top + 14, w - 80, 4)
    rect("tinta", x + 40, top, w - 80, 1)
    rect("tinta", x, top + 16, 40, 1)
    rect("tinta", x + w - 40, top + 16, 40, 1)
    for px = x + 8, x + w - 8, 16 do rect(wall_dark, px, top + 20, 1, M.GROUND - top - 20) end -- tablas

    -- rótulo
    rect("tinta", x + 20, 134, w - 40, 40)
    rect("laton_osc", x + 20, 134, w - 40, 2)
    rect("laton_osc", x + 20, 172, w - 40, 2)
    love.graphics.setFont(F.title)
    Style.color("sombra")
    love.graphics.printf(b.name, x + 20, 144 + 2, w - 40, "center")
    Style.color(b.id == "horca" and "papel_claro" or "laton_claro")
    love.graphics.printf(b.name, x + 20, 144, w - 40, "center")

    -- toldo a rayas con sombra
    for sx = x, x + w - 16, 16 do
        rect(((sx - x) / 16) % 2 == 0 and "sello" or "papel_claro", sx, 178, 16, 10)
    end
    rect("sombra", x, 188, w, 3, 0.4)

    -- pilares
    rect("madera_osc", x + 4, 188, 6, M.GROUND - 188)
    rect("madera_osc", x + w - 10, 188, 6, M.GROUND - 188)

    -- ventanas o carteles de "Se busca" con las mejores fotos locales (R1.4)
    if b.id == "horca" then
        -- Dos carteles a cada lado de la puerta: de la mejor foto (junto a la puerta, a la izquierda) a la cuarta.
        local slots = { x + 49, x + 10, x + 181, x + 217 }
        for k, photo in ipairs(wanted) do
            local tilt = ((k * 3) % 4) - 1 -- algo torcidos, como clavados a mano
            Horca.draw_poster(photo, { x = slots[k], y = 208 + tilt, w = 34, h = 50 }, t, F, true)
        end
        -- M10: bajo cada par de carteles, si son pistoleros del pueblo (de prueba) se dice; si solo
        -- lo es uno, se marca ese.
        love.graphics.setFont(F.body)
        for _, pair in ipairs({ { 2, 1 }, { 3, 4 } }) do
            local a, b = wanted[pair[1]], wanted[pair[2]]
            local function plate(x0, x1, label)
                rect("madera_osc", x0, 263, x1 - x0, 12)
                Style.color("papel_claro")
                love.graphics.printf(label, x0, 261, x1 - x0, "center")
            end
            if a and a.town and (not b or b.town) then
                plate(slots[pair[1]], slots[b and pair[2] or pair[1]] + 34, b and "Del pueblo" or "Pueblo")
            else
                for _, k in ipairs(pair) do
                    if wanted[k] and wanted[k].town then plate(slots[k] - 2, slots[k] + 36, "Pueblo") end
                end
            end
        end
    else
        draw_window(cx + 62, 204, 36, 48)
        draw_window(cx - 98, 204, 36, 48)
    end

    -- hueco de la puerta y su interior
    local D = M.DOOR
    local dx, dy = cx - D.w / 2, M.GROUND - D.h
    rect("madera_osc", dx - 5, dy - 4, D.w + 10, D.h + 4)
    rect("sombra", dx, dy, D.w, D.h)
    if open > 0 then
        rect("laton_osc", dx, M.GROUND - 70, D.w, 70, 0.45 * open)
        rect("laton_claro", dx + 18, M.GROUND - 40, D.w - 36, 40, 0.18 * open)
    end
    draw_doors(cx, open)

    -- barriles o cajas junto a la puerta
    if b.id == "polvorin" then
        for _, bx in ipairs({ cx - 126, cx - 106 }) do
            rect("laton_osc", bx, 270, 18, 30)
            rect("acero_osc", bx, 276, 18, 2)
            rect("acero_osc", bx, 290, 18, 2)
            rect("tinta", bx, 270, 18, 1)
        end
        rect("laton", cx + 66, 272, 34, 28)
        rect("tinta", cx + 66, 272, 34, 1)
        rect("tinta", cx + 66, 272, 1, 28)
        rect("laton_osc", cx + 66, 285, 34, 2)
        love.graphics.setFont(F.small)
        Style.color("tinta")
        love.graphics.printf("TNT", cx + 66, 273, 34, "center")
    else
        rect("madera_osc", cx + 66, 282, 34, 18)
        rect("tinta", cx + 66, 282, 34, 1)
        rect("laton_osc", cx + 70, 286, 26, 2)
    end
end

-- Letrero de madera colgado de dos cadenas, con las entradas del menú.
function M:draw_sign(F)
    local S = M.SIGN
    for _, cx in ipairs({ S.x + 14, S.x + S.w - 14 }) do
        for y = 0, S.y - 2, 4 do rect("acero_osc", cx - 1, y, 2, 3) end
    end
    rect("sombra", S.x + 2, S.y + 2, S.w, S.h, 0.6)
    rect("madera", S.x, S.y, S.w, S.h)
    rect("madera_osc", S.x, S.y + S.h - 3, S.w, 3)
    Style.color("tinta")
    love.graphics.setLineStyle("rough")
    love.graphics.rectangle("line", S.x + 0.5, S.y + 0.5, S.w - 1, S.h - 1)
    love.graphics.setFont(F.body)
    local hover = self.mx and self:menu_at(self.mx, self.my)
    for i, m in ipairs(M.MENU) do
        local r = M.menu_rect(i)
        if hover == i then rect("laton_osc", r.x, r.y, r.w, r.h) end
        Style.color("sombra")
        love.graphics.print(m.label, r.x + 5, r.y + 1)
        Style.color(hover == i and "papel_claro" or "laton_claro")
        love.graphics.print(m.label, r.x + 4, r.y)
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    draw_sky()
    for i = 1, #M.BUILDINGS do
        draw_building(i, F, i == self.sel and self.door or 0, self.t, self.wanted or {})
        if i ~= self.sel then
            rect("sombra", M.BUILDINGS[i].x, 112, M.BUILDINGS[i].w, M.GROUND - 112, 0.28)
        end
    end
    draw_street()

    -- marcador sobre el saloon elegido
    if self.phase == "idle" then
        local b = M.BUILDINGS[self.sel]
        local bob = math.floor(math.sin(self.t * 5) * 2 + 0.5)
        Style.color("laton_claro")
        love.graphics.polygon("fill", b.cx - 9, 36 + bob, b.cx + 9, 36 + bob, b.cx, 48 + bob)
        Style.color("tinta")
        love.graphics.setLineStyle("rough")
        love.graphics.polygon("line", b.cx - 9, 36 + bob, b.cx + 9, 36 + bob, b.cx, 48 + bob)
    end

    -- pistolero: sombra, balanceo al andar y oscuridad al cruzar la puerta
    local scale = M.FIGURE_SCALE
    local bob = 0
    if self.phase == "walk" then bob = -(math.floor(self.t * 8) % 2) * scale end
    local fx = math.floor(self.px - Figures.W * scale / 2)
    local fy = self.feet - Figures.H * scale + bob
    Style.color("sombra", 0.35)
    love.graphics.ellipse("fill", self.px, self.feet + 1, 26, 4)
    Figure.draw(look(), "idle", self.t, fx, fy, scale, self:flip())
    if self.dark > 0 then
        local D = M.DOOR
        local cx = M.BUILDINGS[self.sel].cx
        love.graphics.setScissor(cx - D.w / 2, M.GROUND - D.h, D.w, D.h)
        rect("sombra", cx - D.w / 2, M.GROUND - D.h, D.w, D.h, self.dark)
        love.graphics.setScissor()
    end

    self:draw_sign(F)

    -- ayuda (se quita con "Ayudas en pantalla" en Opciones) y rótulo inferior
    if Settings.get("hints") then
        rect("sombra", 0, 0, Canvas.W, 18, 0.55)
        love.graphics.setFont(F.body)
        Style.color("papel_claro")
        love.graphics.printf("Izquierda / Derecha: elegir saloon     Intro o clic: entrar", 0, 2, Canvas.W, "center")
    end
    local b = M.BUILDINGS[self.sel]
    Style.card({ x = 150, y = 332, w = 340, h = 22 }, "laton", 1)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(b.caption, 150, 337, 340, "center")

    Style.color("blanco")
    Canvas.finish()
end

return M
