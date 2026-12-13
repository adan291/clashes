-- Pide el nombre del jugador la primera vez que se entra en La Horca (Spec 007 R5.1): de 3 a 16
-- caracteres, letras, números y espacios (la regla es Settings.clean_name). Intro lo guarda y
-- pasa a La Horca; Esc vuelve a la calle sin guardar. El nombre se cambia luego en Opciones.
-- Solo presentación: la validación y el guardado son de src/settings.lua y src/save.lua.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Settings = require("src.settings")
local Save = require("src.save")
local Data = require("src.data.options")

local M = {}

M.music_key = "select"

M.BOX = { x = 170, y = 150, w = 300, h = 30 }
M.OK = { x = 200, y = 244, w = 240, h = 24, label = "[Intro] Guardar y entrar" }
M.BACK = { x = 22, y = 9, w = 96, h = 16, label = "[Esc] Calle" }

function M:enter(seed)
    self.seed = seed or os.time()
    self.buffer = ""
    self.msg = nil
    self.t = 0
    self.mx, self.my = nil, nil
end

-- Siempre se está escribiendo: main.lua no usa Esc, M ni N para otra cosa.
function M:captures_text()
    return true
end

function M:textinput(text)
    -- Los caracteres que el nombre no admite ni entran (letras, números y espacios).
    for _, c in ipairs(Settings.chars(text) or { "!" }) do
        if c ~= " " and Settings.clean_name("xx" .. c) ~= "xx" .. c then return end
    end
    local list = Settings.chars(self.buffer .. text)
    if list and #list <= Data.name.max then
        self.buffer = self.buffer .. text
        self.msg = nil
    end
end

-- Guarda el nombre y entra en La Horca. Devuelve true, o false y el motivo (que también se muestra).
function M:confirm()
    local name, why = Settings.clean_name(self.buffer)
    if not name then
        self.msg = "Nombre no válido: " .. why .. "."
        Sfx.play("click")
        return false, why
    end
    local ok, err = Save.save_name(name)
    if not ok then
        self.msg = "No se pudo guardar: " .. tostring(err)
        return false, err
    end
    require("src.net.online").get():set_name(name)
    Sfx.play("ui")
    Screens.switch(require("src.ui.horca_view"), self.seed)
    return true
end

function M:back()
    Sfx.play("ui")
    Screens.switch(require("src.ui.street_view"), self.seed)
end

function M:keypressed(key)
    if key == "escape" then return self:back() end
    if key == "return" or key == "kpenter" then return self:confirm() end
    if key == "backspace" then
        local list = Settings.chars(self.buffer) or {}
        list[#list] = nil
        self.buffer = table.concat(list)
        self.msg = nil
    end
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local cx, cy = Style.to_canvas(x, y)
    if Style.inside(M.BACK, cx, cy) then return self:back() end
    if Style.inside(M.OK, cx, cy) then return self:confirm() end
end

function M:update(dt)
    self.t = self.t + dt
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()
    Style.stamp("TU NOMBRE", 8, 620, 40, F.title, "sello")
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf("Bienvenido a La Horca. El cartel de Se busca lleva un nombre.", 16, 104, Canvas.W - 32, "center")
    Style.color("tinta_suave")
    love.graphics.printf("Se puede cambiar luego en Opciones.", 16, 120, Canvas.W - 32, "center")

    local B = M.BOX
    Style.card(B, "sello", 2)
    local blink = math.floor(self.t * 2) % 2 == 0 and "_" or " "
    love.graphics.setFont(F.name)
    Style.color("tinta")
    love.graphics.printf(self.buffer .. blink, B.x + 8, B.y + 7, B.w - 16, "left")
    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    local count = #(Settings.chars(self.buffer) or {})
    love.graphics.printf(count .. " / " .. Data.name.max, B.x, B.y - 14, B.w, "right")
    Style.color("tinta_suave")
    love.graphics.printf("De " .. Data.name.min .. " a " .. Data.name.max .. " caracteres: letras, números y espacios.",
        16, B.y + B.h + 4, Canvas.W - 32, "center")
    if self.msg then
        Style.color("sello")
        love.graphics.printf(self.msg, 16, B.y + B.h + 28, Canvas.W - 32, "center")
    end
    Style.button(M.OK, F.body, Style.inside(M.OK, self.mx, self.my))
    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    Style.color("blanco")
    Canvas.finish()
end

return M
