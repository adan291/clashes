-- El Polvorín por dentro (Spec 007 R3.1; D-122): El Camino, La Racha y lo que las rodea. Seis elementos del
-- saloon que son opciones, con tecla directa 1 a 6 o clic: barra (El Camino), ruleta (La Racha), piano (tus
-- números), tablón (desafío del día), mesa (práctica) y pared (trofeos). Izquierda/Derecha mueven
-- la marca e Intro entra; Retroceso vuelve a la calle. Solo presentación: los modos los crea
-- select.lua con Run.new. Dibujo con rectángulos y la paleta, sin assets externos.
-- El piano abre src/ui/stats_view.lua y la pared src/ui/trophies_view.lua (tarea 6).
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

local M = {}

M.music_key = "select"

M.FLOOR = 236 -- donde acaba la pared y empieza el suelo
M.CAPTION = { x = 110, y = 334, w = 420, h = 20 }
M.MSG_TIME = 3.5 -- segundos que dura un aviso en el rótulo

-- Zonas en el orden de las teclas. mode: modo de select.lua; screen: pantalla propia (módulo).
-- D-122: la barra es El Camino (la partida normal, con final) y la ruleta La Racha (sin fin); el
-- piano sustituye a la pizarra.
M.ZONES = {
    { id = "barra", key = "1", name = "EL CAMINO", what = "Partida normal", mode = "camino",
        caption = "El Camino: 10 duelos, un jefe a mitad y El Juez al final",
        rect = { x = 272, y = 40, w = 192, h = 196 } },
    { id = "ruleta", key = "2", name = "LA RACHA", what = "Sin fin", mode = "pve",
        caption = "La Racha: duelos sin fin hasta perder. ¿Hasta dónde llegas?",
        rect = { x = 22, y = 244, w = 132, h = 84 } },
    { id = "piano", key = "3", name = "PIANO", what = "Tus números", screen = "src.ui.stats_view",
        caption = "Piano: la partitura con tus mejores rachas y tus números",
        rect = { x = 22, y = 124, w = 128, h = 118 } }, -- el cuerpo mide 112: su base cae en M.FLOOR (R8)
    { id = "tablon", key = "4", name = "TABLÓN", what = "Desafío del día", mode = "daily",
        caption = "Tablón: el desafío del día, el mismo reto para todo el día",
        rect = { x = 162, y = 40, w = 98, h = 118 } },
    { id = "mesa", key = "5", name = "MESA", what = "Práctica", mode = "practice",
        caption = "Mesa: práctica, un duelo suelto contra el rival que elijas",
        rect = { x = 444, y = 244, w = 176, h = 84 } },
    { id = "pared", key = "6", name = "PARED", what = "Trofeos", screen = "src.ui.trophies_view",
        caption = "Pared: jefes vencidos y aspectos desbloqueados",
        rect = { x = 476, y = 40, w = 144, h = 118 } },
}

-- sel (opcional): zona marcada al entrar (al volver del piano o la pared).
function M:enter(seed, sel)
    self.seed = seed or os.time()
    self.sel = M.ZONES[sel or 1] and sel or 1
    self.t = 0
    self.msg, self.msg_t = nil, 0
    self.mx, self.my = nil, nil
end

function M:zone_at(x, y)
    for i, z in ipairs(M.ZONES) do
        if Style.inside(z.rect, x, y) then return i end
    end
    return nil
end

-- Abre la zona i: la selección en su modo, o el aviso si aún no tiene pantalla.
function M:open(i)
    local z = M.ZONES[i]
    if not z then return end
    self.sel = i
    Sfx.play("ui")
    if z.screen then return Screens.switch(require(z.screen), self.seed) end
    Screens.switch(require("src.ui.select"), self.seed, nil, z.mode)
end

function M:back()
    Sfx.play("ui")
    Screens.switch(require("src.ui.street_view"), self.seed)
end

function M:keypressed(key)
    if key == "backspace" then return self:back() end
    if key == "left" or key == "right" then
        local n = #M.ZONES
        self.sel = (self.sel - 1 + (key == "left" and -1 or 1)) % n + 1
        self.msg = nil
        Sfx.play("ui")
        return
    end
    if key == "return" or key == "kpenter" or key == "space" then return self:open(self.sel) end
    for i, z in ipairs(M.ZONES) do
        if z.key == key then return self:open(i) end
    end
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
    local i = self:zone_at(self.mx, self.my)
    if i and i ~= self.sel then
        self.sel = i
        self.msg = nil
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local i = self:zone_at(Style.to_canvas(x, y))
    if i then self:open(i) end
end

function M:update(dt)
    self.t = self.t + dt
    if self.msg then
        self.msg_t = self.msg_t - dt
        if self.msg_t <= 0 then self.msg = nil end
    end
end

-- Texto del rótulo inferior: el aviso si lo hay, si no lo que hace la zona marcada.
function M:caption()
    if self.msg then return self.msg, true end
    return M.ZONES[self.sel].caption, false
end

-- Dibujo -----------------------------------------------------------------------------------

local function rect(color, x, y, w, h, a)
    Style.color(color, a)
    love.graphics.rectangle("fill", x, y, w, h)
end

local function outline(color, x, y, w, h)
    Style.color(color)
    love.graphics.setLineStyle("rough")
    love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)
end

local function draw_room()
    -- pared de tablas y zócalo
    rect("madera", 0, 0, Canvas.W, M.FLOOR)
    for x = 0, Canvas.W, 20 do rect("madera_osc", x, 0, 1, M.FLOOR) end
    rect("madera_osc", 0, 186, Canvas.W, 50)
    rect("laton_osc", 0, 186, Canvas.W, 2)
    for x = 10, Canvas.W, 40 do rect("madera", x, 194, 30, 34) end
    -- suelo
    rect("papel_quemado", 0, M.FLOOR, Canvas.W, Canvas.H - M.FLOOR)
    for y = M.FLOOR + 10, Canvas.H, 14 do rect("madera", 0, y, Canvas.W, 1) end
    for i = 0, 8 do rect("madera", (i * 83 + 30) % Canvas.W, M.FLOOR + 10 + (i % 4) * 14, 1, 14) end
    rect("sombra", 0, M.FLOOR, Canvas.W, 3, 0.5)
end

-- Lámparas colgadas con un halo suave.
local function draw_lamps()
    for _, x in ipairs({ 210, 548 }) do
        rect("acero_osc", x - 1, 0, 2, 16)
        rect("laton_claro", x - 60, 16, 120, 70, 0.06)
        rect("laton_osc", x - 7, 16, 14, 4)
        rect("laton_claro", x - 4, 20, 8, 8)
        rect("laton_osc", x - 6, 28, 12, 2)
    end
end

local function draw_bar(z, F)
    local r = z.rect
    -- estantes con botellas
    local sx, sw = r.x + 16, r.w - 32
    rect("madera_osc", sx, r.y, sw, 112)
    outline("tinta", sx, r.y, sw, 112)
    local bottles = { "tela_verde", "laton", "tela_vino", "acero_claro", "tela_verde_osc", "laton_claro", "tela_vino_osc" }
    for row = 0, 2 do
        local y = r.y + 34 + row * 34
        rect("madera", sx, y, sw, 4)
        for i = 0, 6 do
            local c = bottles[(i + row * 3) % #bottles + 1]
            local bx = sx + 8 + i * 21
            local h = 18 + ((i + row) % 3) * 4
            rect(c, bx, y - h, 9, h)
            rect(c, bx + 3, y - h - 6, 3, 6)
            rect("blanco", bx + 1, y - h + 3, 1, h - 6, 0.35)
        end
    end
    rect("tela_vino", sx + sw / 2 - 30, r.y + 4, 60, 10) -- letrero "BAR"
    love.graphics.setFont(F.small)
    Style.color("laton_claro")
    love.graphics.printf("WHISKY", sx + sw / 2 - 30, r.y + 2, 60, "center")
    -- mostrador
    local cy = r.y + 128
    rect("laton_osc", r.x, cy, r.w, 6)
    rect("madera", r.x + 4, cy + 6, r.w - 8, r.y + r.h - cy - 6)
    for px = r.x + 20, r.x + r.w - 20, 38 do rect("madera_osc", px, cy + 14, 30, r.y + r.h - cy - 22) end
    rect("tinta", r.x, cy, r.w, 1)
    rect("laton", r.x + 24, cy - 10, 6, 10) -- vaso sobre la barra
    rect("laton_claro", r.x + 25, cy - 7, 4, 3)
end

-- Piano de pie, con la base en la línea del suelo y la partitura de tus números en el atril (D-122, R8).
local function draw_piano(z)
    local r = z.rect
    local x, w = r.x + 4, r.w - 8
    -- caja alta, con su sombra en la pared y en el suelo
    rect("sombra", x + 3, r.y + 3, w, 112, 0.4)
    rect("sombra", x - 2, r.y + 112, w + 8, 4, 0.5)
    rect("madera_osc", x, r.y, w, 112)
    outline("tinta", x, r.y, w, 112)
    rect("tela_vino_osc", x + 6, r.y + 6, w - 12, 34) -- paño del frente
    for i = 0, 3 do rect("tela_vino", x + 12 + i * 28, r.y + 10, 20, 26) end
    -- candelabros
    for _, cx in ipairs({ x + 8, x + w - 12 }) do
        rect("laton", cx, r.y - 10, 4, 10)
        rect("papel_claro", cx + 1, r.y - 16, 2, 6)
        rect("fogonazo", cx + 1, r.y - 19, 2, 3)
    end
    -- atril con la partitura
    rect("laton_osc", x + 30, r.y + 44, w - 60, 3)
    rect("papel_claro", x + 34, r.y + 24, w - 68, 22)
    for i = 0, 4 do rect("tinta_suave", x + 37, r.y + 28 + i * 3, w - 74, 1) end
    for i = 0, 4 do rect("tinta", x + 42 + i * 9, r.y + 28 + (i * 2) % 5 * 3, 3, 2) end
    -- teclado
    local ky = r.y + 56
    rect("madera", x - 2, ky - 2, w + 4, 4)
    rect("papel_claro", x, ky + 2, w, 12)
    for kx = x + 5, x + w - 4, 6 do rect("papel_osc", kx, ky + 2, 1, 12) end

    local n = 0
    for kx = x + 3, x + w - 6, 6 do
        n = n + 1
        if n % 7 ~= 3 and n % 7 ~= 0 then rect("tinta", kx, ky + 2, 4, 7) end
    end
    -- frente bajo y patas
    rect("madera_osc", x, ky + 14, w, 42)
    outline("tinta", x, ky + 14, w, 42)
    rect("laton_osc", x + w / 2 - 12, ky + 44, 6, 3) -- pedales
    rect("laton_osc", x + w / 2 + 6, ky + 44, 6, 3)
end
-- Ruleta sobre una mesita: La Racha, girar hasta perder (D-122).
local function draw_roulette(z)
    local r = z.rect
    local cx, cy = r.x + r.w / 2, r.y + 22
    Style.color("sombra", 0.4)
    love.graphics.ellipse("fill", cx, cy + 20, 52, 6)
    rect("madera_osc", cx - 4, cy + 8, 8, 14)
    Style.color("madera_osc")
    love.graphics.ellipse("fill", cx, cy + 3, 50, 16)
    Style.color("tela_verde")
    love.graphics.ellipse("fill", cx, cy, 48, 14)
    -- rueda (vista inclinada): casillas rojas y negras
    local segs = 12
    for i = 0, segs - 1 do
        local a1, a2 = i * 2 * math.pi / segs, (i + 1) * 2 * math.pi / segs
        Style.color(i % 2 == 0 and "sello" or "tinta")
        love.graphics.polygon("fill", cx, cy, cx + 26 * math.cos(a1), cy + 9 * math.sin(a1),
            cx + 26 * math.cos(a2), cy + 9 * math.sin(a2))
    end
    Style.color("laton")
    love.graphics.ellipse("fill", cx, cy, 7, 3)
    Style.color("laton_osc")
    love.graphics.setLineStyle("rough")
    love.graphics.ellipse("line", cx, cy, 27, 10)
    rect("papel_claro", cx + 14, cy - 3, 3, 2) -- bola
end

local function draw_board(z, F)
    local r = z.rect
    local b = { x = r.x + 6, y = r.y + 2, w = r.w - 12, h = 84 }
    rect("madera_osc", b.x - 3, b.y - 3, b.w + 6, b.h + 6)
    rect("papel_quemado", b.x, b.y, b.w, b.h)
    -- papel grande del desafío y dos notas
    rect("sombra", b.x + 12, b.y + 10, 56, 50, 0.3)
    rect("papel_claro", b.x + 10, b.y + 8, 56, 50)
    love.graphics.setFont(F.small)
    Style.color("sello")
    love.graphics.printf("HOY", b.x + 10, b.y + 10, 56, "center")
    rect("tinta_suave", b.x + 16, b.y + 28, 44, 2)
    rect("tinta_suave", b.x + 16, b.y + 36, 36, 2)
    rect("tinta_suave", b.x + 16, b.y + 44, 40, 2)
    rect("sello", b.x + 36, b.y + 6, 4, 4)
    rect("papel", b.x + 50, b.y + 52, 30, 26)
    rect("tinta_suave", b.x + 54, b.y + 60, 22, 2)
    rect("papel_osc", b.x + 6, b.y + 62, 26, 18)
    rect("acero_claro", b.x + 64, b.y + 50, 3, 3)
end

local function draw_wall(z)
    local r = z.rect
    -- placa con cráneo de res y cuernos
    local cx = r.x + r.w / 2
    rect("madera_osc", cx - 22, r.y + 4, 44, 30)
    outline("tinta", cx - 22, r.y + 4, 44, 30)
    rect("canas", cx - 50, r.y + 10, 30, 4)
    rect("canas", cx - 54, r.y + 4, 6, 8)
    rect("canas", cx + 20, r.y + 10, 30, 4)
    rect("canas", cx + 48, r.y + 4, 6, 8)
    rect("papel_claro", cx - 9, r.y + 8, 18, 22)
    rect("sombra", cx - 6, r.y + 14, 4, 4)
    rect("sombra", cx + 2, r.y + 14, 4, 4)
    rect("papel_osc", cx - 4, r.y + 24, 8, 6)
    -- estrellas de sheriff y una herradura
    for i, x in ipairs({ r.x + 14, r.x + 58, r.x + 102 }) do
        local y = r.y + 46
        rect("madera_osc", x, y, 28, 28)
        Style.color(i == 2 and "acero_claro" or "laton_claro")
        love.graphics.polygon("fill", x + 14, y + 4, x + 18, y + 12, x + 25, y + 13, x + 19, y + 18,
            x + 21, y + 25, x + 14, y + 21, x + 7, y + 25, x + 9, y + 18, x + 3, y + 13, x + 10, y + 12)
    end
    Style.color("acero")
    love.graphics.setLineWidth(3)
    love.graphics.arc("line", "open", cx, r.y + 6, 9, 0.2, math.pi - 0.2, 10)
    love.graphics.setLineWidth(1)
end

local function draw_table(z)
    local r = z.rect
    local cx, cy = r.x + r.w / 2, r.y + 30
    -- sillas
    rect("madera_osc", r.x + 10, r.y + 6, 12, 46)
    rect("madera_osc", r.x + r.w - 22, r.y + 6, 12, 46)
    -- tablero y pata
    rect("madera_osc", cx - 6, cy + 10, 12, 32)
    rect("madera_osc", cx - 22, cy + 40, 44, 4)
    Style.color("sombra", 0.4)
    love.graphics.ellipse("fill", cx, cy + 46, 46, 5)
    Style.color("madera_osc")
    love.graphics.ellipse("fill", cx, cy + 3, 62, 15)
    Style.color("tela_verde")
    love.graphics.ellipse("fill", cx, cy, 60, 13)
    -- naipes y un revólver de práctica
    rect("papel_claro", cx - 30, cy - 6, 9, 12)
    rect("papel_claro", cx - 18, cy - 7, 9, 12)
    rect("sello", cx - 15, cy - 3, 3, 3)
    rect("acero_osc", cx + 8, cy - 2, 22, 4)
    rect("madera", cx + 24, cy + 2, 6, 6)
    rect("laton", cx - 4, cy - 12, 6, 10)
end

-- Placa con la tecla y el nombre de la zona, centrada bajo (o dentro de) su recuadro.
local function draw_label(z, F, selected)
    local r = z.rect
    local text = "[" .. z.key .. "] " .. z.name
    local w = math.max(F.body:getWidth(text), F.small:getWidth(z.what)) + 14
    local x = math.floor(r.x + (r.w - w) / 2)
    local y = r.y + r.h - 28
    if z.id == "barra" then y = r.y + 150 end
    rect("sombra", x + 2, y + 2, w, 26, 0.6)
    rect(selected and "laton" or "papel", x, y, w, 26)
    outline(selected and "sello" or "tinta", x, y, w, 26)
    love.graphics.setFont(F.body)
    Style.color(selected and "sello" or "tinta")
    love.graphics.printf(text, x, y + 1, w, "center")
    love.graphics.setFont(F.small)
    Style.color("tinta_suave")
    love.graphics.printf(z.what, x, y + 12, w, "center")
end

local DRAW = { barra = draw_bar, ruleta = draw_roulette, piano = draw_piano, tablon = draw_board, mesa = draw_table, pared = draw_wall }

local function look()
    return Looks.dress(Characters.order[1], Weapons.default, Looks.get(Characters.order[1]))
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    draw_room()
    draw_lamps()
    for _, z in ipairs(M.ZONES) do DRAW[z.id](z, F) end

    -- marca de la zona elegida: marco de latón que parpadea suave
    local r = M.ZONES[self.sel].rect
    local a = 0.75 + 0.25 * math.sin(self.t * 5)
    Style.color("laton_claro", a)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", r.x - 2, r.y - 2, r.w + 4, r.h + 4)
    love.graphics.setLineWidth(1)

    -- el pistolero del jugador, de pie frente a la barra
    local scale, feet, px = 2, 330, 196
    Style.color("sombra", 0.35)
    love.graphics.ellipse("fill", px, feet + 1, 26, 4)
    Figure.draw(look(), "idle", self.t, math.floor(px - Figures.W * scale / 2), feet - Figures.H * scale, scale, false)

    for i, z in ipairs(M.ZONES) do draw_label(z, F, i == self.sel) end

    -- título del saloon y ayuda
    if Settings.get("hints") then
        rect("sombra", 0, 0, Canvas.W, 18, 0.55)
        love.graphics.setFont(F.body)
        Style.color("papel_claro")
        love.graphics.printf("1 a 6 o clic: elegir     Izquierda / Derecha e Intro     Retroceso: a la calle",
            0, 2, Canvas.W, "center")
    end
    local text, warn = self:caption()
    Style.card(M.CAPTION, warn and "sello" or "laton", warn and 2 or 1)
    love.graphics.setFont(F.body)
    Style.color(warn and "sello" or "tinta")
    love.graphics.printf(text, M.CAPTION.x, M.CAPTION.y + 4, M.CAPTION.w, "center")

    Style.color("blanco")
    Canvas.finish()
end

return M
