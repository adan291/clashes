-- Las tablas del servidor (Spec 011 R4.4, R4.5): la semanal de racha PvP y la del desafío del día,
-- con los 10 primeros y tu puesto. Los datos son del servidor (src/photos_online.lua); sin conexión
-- la pantalla lo dice y no enseña nada inventado (R4.6). Solo presentación.
--
-- Semana: se reinicia el lunes a las 00:00 UTC. Día: la fecha es la del servidor (UTC).
-- Teclas: S y D (o Izquierda/Derecha, Tab) cambian de tabla; Retroceso vuelve a donde estabas.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local PhotosOnline = require("src.photos_online")
local Net = require("src.data.net")

local M = {}

M.music_key = "select"
M.BOARD = { x = 24, y = 14, w = 592, h = 304 }
M.BACK = { x = 270, y = 330, w = 100, h = 20, label = "[Ret] Volver" }
M.TABS = {
    week = { x = 60, y = 52, w = 240, h = 18, label = "[S] Semana (racha PvP)" },
    day = { x = 340, y = 52, w = 240, h = 18, label = "[D] Desafío del día" },
}
M.TAB_ORDER = { "week", "day" }
M.ROW_Y, M.ROW_H = 98, 16

-- from: "horca" (con run, la racha PvP en curso, si la había) o "daily" (la pantalla del desafío).
-- sample (solo capturas y pruebas): { week = datos, day = datos } en lugar de los del servidor.
function M:enter(seed, tab, from, run, sample)
    self.seed, self.from, self.run, self.sample = seed, from or "horca", run, sample
    self.tab = tab == "day" and "day" or "week"
    self.mx, self.my = nil, nil
    self.since = 0
    if not sample then
        PhotosOnline.ask("board", true)
        PhotosOnline.ask("daily", true)
    end
end

-- Datos de la tabla elegida: { rank, mine, total, list } o nil si no hay (sin conexión o sin respuesta).
function M:data()
    if self.sample then return self.sample[self.tab] end
    if self.tab == "week" then return PhotosOnline.board() end
    return PhotosOnline.daily()
end

function M:connected()
    return self.sample ~= nil or PhotosOnline.connected()
end

function M:update(dt)
    self.t = (self.t or 0) + dt
    if self.sample then return end
    self.since = self.since + dt
    if self.since >= Net.board_refresh_secs then
        self.since = 0
        PhotosOnline.ask("board", true)
        PhotosOnline.ask("daily", true)
    end
    PhotosOnline.ask(self.tab == "week" and "board" or "daily")
end

function M:set_tab(tab)
    if tab == self.tab then return end
    self.tab = tab
    Sfx.play("ui")
end

function M:next_tab()
    self:set_tab(self.tab == "week" and "day" or "week")
end

function M:back()
    Sfx.play("ui")
    if self.from == "daily" then
        return Screens.switch(require("src.ui.select"), self.seed, nil, "daily")
    end
    Screens.switch(require("src.ui.horca_view"), self.seed, self.run)
end

function M:keypressed(key)
    if key == "backspace" or key == "escape" then return self:back() end
    if key == "s" then return self:set_tab("week") end
    if key == "d" then return self:set_tab("day") end
    if key == "tab" or key == "left" or key == "right" then return self:next_tab() end
end

function M:pointer_down(x, y)
    if Style.inside(M.BACK, x, y) then return self:back() end
    for _, id in ipairs(M.TAB_ORDER) do
        if Style.inside(M.TABS[id], x, y) then return self:set_tab(id) end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(Style.to_canvas(x, y))
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

-- Textos (sin dibujar, para las pruebas) -----------------------------------------------------------

-- Fecha aaaammdd como dd/mm/aaaa.
function M.date_text(seed)
    return ("%02d/%02d/%d"):format(seed % 100, math.floor(seed / 100) % 100, math.floor(seed / 10000))
end

-- Línea de tu puesto bajo la tabla.
function M.mine_line(data)
    if not data then return "" end
    if (data.rank or 0) == 0 then return "Aún no estás en esta tabla." end
    return "Tu puesto: " .. data.rank .. " de " .. data.total .. " (racha " .. data.mine .. ")"
end

function M.heading(tab, data)
    if tab == "week" then
        return data and ("Semana del " .. M.date_text(data.week) .. ". Se reinicia el lunes a las 00:00 UTC.")
            or "Se reinicia el lunes a las 00:00 UTC."
    end
    return data and ("Desafío del " .. M.date_text(data.date) .. " (fecha del servidor, UTC).")
        or "Fecha del servidor (UTC)."
end

-- Qué decir si no hay datos que enseñar: nil si los hay.
function M:notice()
    if not self:connected() then
        return "Sin conexión con el servidor. Las tablas son del servidor; en local no hay tabla."
    end
    local d = self:data()
    if not d then return "Consultando al servidor..." end
    if #d.list == 0 then
        return self.tab == "week" and "Nadie ha puntuado esta semana." or "Nadie ha terminado el desafío de hoy."
    end
    return nil
end

-- Dibujo --------------------------------------------------------------------------------------

local function chalk(a)
    Style.color("canas", a)
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local B = M.BOARD
    Style.color("madera")
    love.graphics.rectangle("fill", 0, 0, Canvas.W, Canvas.H)
    Style.color("madera_osc")
    love.graphics.rectangle("fill", B.x - 8, B.y - 8, B.w + 16, B.h + 16)
    Style.color("tela_negra")
    love.graphics.rectangle("fill", B.x, B.y, B.w, B.h)

    love.graphics.setFont(F.title)
    chalk()
    love.graphics.printf(self.tab == "week" and "TABLA SEMANAL" or "TABLA DEL DÍA", B.x, B.y + 8, B.w, "center")

    for _, id in ipairs(M.TAB_ORDER) do
        local r = M.TABS[id]
        Style.button(r, F.body, id == self.tab or Style.inside(r, self.mx, self.my))
    end

    local data = self:data()
    love.graphics.setFont(F.body)
    chalk(0.75)
    love.graphics.printf(M.heading(self.tab, self:connected() and data or nil), B.x, B.y + 62, B.w, "center")

    local note = self:notice()
    if note then
        Style.color("laton_claro")
        love.graphics.printf(note, B.x + 20, B.y + 140, B.w - 40, "center")
    else
        local top = Net.board_size
        for i, e in ipairs(data.list) do
            if i > top then break end
            local y = M.ROW_Y + 12 + (i - 1) * M.ROW_H
            local mine = i == data.rank
            if mine then
                Style.color("laton_claro", 0.2)
                love.graphics.rectangle("fill", B.x + 60, y - 2, B.w - 120, M.ROW_H - 1)
            end
            if mine then Style.color("laton_claro") else chalk() end
            love.graphics.print("#" .. i, B.x + 70, y)
            love.graphics.print(e.name, B.x + 120, y)
            love.graphics.printf(tostring(e.streak), B.x + B.w - 180, y, 110, "right")
        end
        local y = M.ROW_Y + 12 + math.min(#data.list, top) * M.ROW_H
        if (data.rank or 0) > top then
            chalk(0.5)
            love.graphics.print("...", B.x + 70, y - 2)
            Style.color("laton_claro")
            love.graphics.print("#" .. data.rank, B.x + 70, y + 10)
            love.graphics.print("Tú", B.x + 120, y + 10)
            love.graphics.printf(tostring(data.mine), B.x + B.w - 180, y + 10, 110, "right")
        end
        Style.color("laton_claro")
        love.graphics.printf(M.mine_line(data), B.x, B.y + B.h - 22, B.w, "center")
    end

    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    Style.color("blanco")
    Canvas.finish()
end

return M
