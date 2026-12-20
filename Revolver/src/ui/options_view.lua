-- Opciones (Spec 007 R2 y R5.1), desde el letrero de la calle. A la izquierda, las opciones por
-- grupos y el nombre del jugador; a la derecha, la lista de teclas (solo consulta).
-- Arriba/Abajo eligen, Izquierda/Derecha (o clic en el valor) cambian, Intro en "Nombre" lo edita.
-- Cada cambio se aplica y se guarda al momento (src/settings.lua y src/save.lua).
-- Retroceso u O vuelven a la calle (mientras se escribe el nombre, Retroceso borra y Esc cancela).
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Save = require("src.save")
local Settings = require("src.settings")
local Data = require("src.data.options")
local Net = require("src.data.net")
local Online = require("src.net.online")

local M = {}

M.music_key = "select"

M.LIST = { x = 24, y = 62, w = 300, row = 12, value_x = 210 } -- row: 12 con la fila de Píxel exacto (Spec 015)
M.KEYS = { x = 344, y = 62, w = 272, col = 134, h = 264 } -- h: alto de la tarjeta (Spec 015: filas del Corte y de F11)
M.BACK = { x = 476, y = 322, w = 140, h = 22, label = "[O] Volver" }

-- Filas: cabeceras de grupo (sin id) y opciones; al final el nombre.
function M.rows()
    local rows = {}
    for _, g in ipairs(Data.GROUPS) do
        rows[#rows + 1] = { header = g.name }
        for _, o in ipairs(Data.list) do
            if o.group == g.id and not o.hidden then rows[#rows + 1] = { id = o.id, label = o.label } end
        end
    end
    rows[#rows + 1] = { header = "Jugador" }
    rows[#rows + 1] = { id = "name", label = "Nombre" }
    rows[#rows + 1] = { id = "server", label = "Servidor" }
    local y = M.LIST.y
    for _, r in ipairs(rows) do
        if r.header and y > M.LIST.y then y = y + 4 end
        r.y = y
        y = y + M.LIST.row
    end
    return rows
end

-- Solo las filas que se pueden elegir.
function M.choices()
    local out = {}
    for _, r in ipairs(M.rows()) do
        if r.id then out[#out + 1] = r end
    end
    return out
end

function M:enter(seed)
    self.seed = seed
    local p = Save.load_progress()
    self.opts = Settings.normalize(p.options)
    self.name = p.name
    self.server = Online.get():address()
    self.sel = 1
    self.editing = false
    self.buffer = ""
    self.msg = nil
end

-- true mientras se escribe el nombre: main.lua no usa M, N ni Esc para otra cosa.
function M:captures_text()
    return self.editing and true or false
end

function M:current()
    return M.choices()[self.sel]
end

-- Cambia una opción, la aplica y la guarda.
function M:change(id, dir)
    self.opts[id] = Settings.step(id, self.opts[id], dir)
    -- Se guarda lo aplicado: trae también el estado de la ventana que Opciones no conoce (Spec 015 R9.5).
    Save.save_options(Settings.apply(self.opts))
    Sfx.play("ui")
end

-- field: "name" (por defecto) o "server".
function M:start_edit(field)
    self.editing = field or "name"
    self.buffer = (self.editing == "server" and self.server or self.name) or ""
    self.msg = nil
    Sfx.play("ui")
end

function M:confirm_name()
    local name, why = Settings.clean_name(self.buffer)
    if not name then
        self.msg = "Nombre no válido: " .. why .. "."
        return false
    end
    local ok, err = Save.save_name(name)
    if not ok then
        self.msg = "No se pudo guardar: " .. tostring(err)
        return false
    end
    self.name = name
    self.editing = false
    self.msg = "Nombre guardado."
    Online.get():set_name(name)
    Sfx.play("ui")
    return true
end

-- Guarda la dirección del servidor (vacía: ninguna, sin conexión). R6.4.
function M:confirm_server()
    local ok, why = Online.get():set_address(self.buffer)
    if not ok then
        self.msg = "Dirección no válida: " .. tostring(why) .. "."
        return false
    end
    self.server = Online.get():address()
    self.editing = false
    self.msg = self.server and "Servidor guardado." or "Sin servidor: juego sin conexión."
    Sfx.play("ui")
    return true
end

function M:back()
    Sfx.play("ui")
    Screens.switch(require("src.ui.street_view"), self.seed)
end

function M:textinput(text)
    if not self.editing then return end
    if self.editing == "server" then
        if text:find("^[%w%.%-:]+$") and #self.buffer + #text <= Net.address_max_len then
            self.buffer = self.buffer .. text
        end
        return
    end
    local list = Settings.chars(self.buffer .. text)
    if list and #list <= Data.name.max then self.buffer = self.buffer .. text end
end

function M:keypressed(key)
    if self.editing then
        if key == "return" or key == "kpenter" then
            if self.editing == "server" then self:confirm_server() else self:confirm_name() end
        elseif key == "escape" then self.editing, self.msg = false, nil
        elseif key == "backspace" then
            local list = Settings.chars(self.buffer) or {}
            list[#list] = nil
            self.buffer = table.concat(list)
        end
        return
    end
    local n = #M.choices()
    if key == "backspace" or key == "o" then return self:back() end
    if key == "up" then self.sel = (self.sel - 2) % n + 1
    elseif key == "down" then self.sel = self.sel % n + 1
    elseif key == "left" or key == "right" then
        local r = self:current()
        if r.id ~= "name" and r.id ~= "server" then self:change(r.id, key == "right" and 1 or -1) end
    elseif key == "return" or key == "kpenter" or key == "space" then
        local r = self:current()
        if r.id == "name" or r.id == "server" then self:start_edit(r.id)
        else self:change(r.id, 1) end
    end
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

-- Clic en una fila: la elige; en el valor, lo cambia (mitad izquierda baja, derecha sube).
function M:pointer_down(x, y)
    if Style.inside(M.BACK, x, y) then return self:back() end
    if self.editing then return end
    for i, r in ipairs(M.choices()) do
        local box = { x = M.LIST.x, y = r.y, w = M.LIST.w, h = M.LIST.row }
        if Style.inside(box, x, y) then
            self.sel = i
            if r.id == "name" or r.id == "server" then return self:start_edit(r.id) end
            if x >= M.LIST.value_x then
                local mid = M.LIST.value_x + (M.LIST.x + M.LIST.w - M.LIST.value_x) / 2
                self:change(r.id, x < mid and -1 or 1)
            end
            return
        end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local cx, cy = Style.to_canvas(x, y)
    self:pointer_down(cx, cy)
end

-- Dibujo -----------------------------------------------------------------------------------

local function draw_list(self, F)
    local L = M.LIST
    local cur = self:current()
    for _, r in ipairs(M.rows()) do
        if r.header then
            love.graphics.setFont(F.body)
            Style.color("sello")
            love.graphics.print(r.header:upper(), L.x, r.y)
        else
            local on = r.id == cur.id
            if on then
                Style.color("laton", 0.45)
                love.graphics.rectangle("fill", L.x + 6, r.y, L.w - 6, L.row)
            end
            love.graphics.setFont(F.body)
            Style.color("tinta")
            love.graphics.print(r.label, L.x + 12, r.y)
            local value
            if r.id == "name" or r.id == "server" then
                if self.editing == r.id then
                    local blink = math.floor((self.t or 0) * 2) % 2 == 0 and "_" or " "
                    value = self.buffer .. blink
                else
                    local own = r.id == "name" and self.name or self.server
                    value = own or (r.id == "name" and "(sin nombre)" or "(ninguno: sin conexión)")
                end
            else
                value = Settings.format(r.id, self.opts[r.id])
                if on then value = "< " .. value .. " >" end
            end
            Style.color(on and "sello" or "tinta_suave")
            love.graphics.printf(value, L.value_x - 40, r.y, L.x + L.w - L.value_x + 40, "right")
        end
    end
end

local function draw_keys(F)
    local K = M.KEYS
    Style.card({ x = K.x - 8, y = K.y - 6, w = K.w + 8, h = K.h }, "papel_osc", 1)
    love.graphics.setFont(F.body)
    Style.color("sello")
    love.graphics.print("TECLAS", K.x, K.y)
    local y, place = K.y + 14, nil
    for _, k in ipairs(Data.keys) do
        if k[1] ~= place then
            place = k[1]
            Style.color("tinta_suave")
            love.graphics.print(place, K.x, y)
            y = y + Style.LINE
        end
        Style.color("tinta")
        love.graphics.print(k[2], K.x + 8, y)
        Style.color("tinta_suave")
        y = y + Style.wrap(k[3], K.x + K.col, y, K.w - K.col) * Style.LINE
    end
end

function M:update(dt)
    self.t = (self.t or 0) + dt
    -- F11 cambia la pantalla completa fuera de esta pantalla.
    if Settings.current then self.opts.fullscreen = Settings.current.fullscreen end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()
    Style.stamp("OPCIONES", 8, 620, 20, F.title, "sello")
    draw_list(self, F)
    draw_keys(F)
    love.graphics.setFont(F.body)
    if self.msg then
        Style.color("sello")
        love.graphics.print(self.msg, 24, 302)
    else
        Style.color("tinta_suave")
        love.graphics.print("Conexión: " .. Online.get():label(), 24, 302)
    end
    Style.color("tinta_suave")
    local help = self.editing
        and (self.editing == "server" and "[Intro] guardar  [Esc] cancelar  (host:puerto; vacío = sin conexión)"
            or "[Intro] guardar  [Esc] cancelar  (3 a 16: letras, números, espacios)")
        or "[Arriba/Abajo] elegir  [Izq/Der] cambiar  [Intro] editar nombre o servidor"
    love.graphics.print(help, 24, 322)
    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    Style.color("blanco")
    Canvas.finish()
end

return M
