-- La Horca por dentro (Spec 007 R4.3 a R4.6): de 4 a 6 pistoleros en mesas (los que elige
-- src/rules/matchmaking.lua según tu mejor racha PvP), "Renovar" con tiempo de espera, el muro
-- "Se busca" con las 10 fotos de más racha y la ficha de un pistolero con su botón Retar.
-- Todo el acceso a fotos pasa por src/photos.lua (list); aquí no se leen archivos de fotos.
-- Retar abre la selección en modo pvp con esa foto como rival del duelo 1 (select.lua).
-- Pantallas internas: "sala" (mesas), "muro" y "ficha". Solo presentación: dibujo con
-- rectángulos y la paleta, sin assets externos.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Sprites = require("src.ui.sprites")
local Figure = require("src.ui.figure")
local Looks = require("src.ui.looks")
local Text = require("src.ui.text")
local Photos = require("src.photos_online") -- misma interfaz que src/photos.lua (R4.7)
local Save = require("src.save")
local Matchmaking = require("src.rules.matchmaking")
local Rng = require("src.rules.rng")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Balance = require("src.data.run")
local Palette = require("src.data.palette")

local M = {}

M.music_key = "select"

-- Rejillas (coordenadas del lienzo): mesas 3x2 y muro 5x2.
M.COLS = 3
M.CARD = { w = 196, h = 116, xs = { 14, 222, 430 }, ys = { 44, 166 } }
M.WALL_COLS = 5
M.POSTER = { w = 116, h = 112, xs = { 12, 136, 260, 384, 508 }, ys = { 44, 162 } }
M.BTN_RENEW = { x = 14, y = 296, w = 146, h = 22 }
M.BTN_WALL = { x = 170, y = 296, w = 146, h = 22 }
M.BTN_BOARD = { x = 326, y = 296, w = 146, h = 22, label = "[T] Tabla semanal" }
M.BTN_BACK = { x = 482, y = 296, w = 144, h = 22, label = "[Ret] Calle" }
M.BTN_LIVE = { x = 14, y = 320, w = 210, h = 20, label = "[B] Buscar duelo en directo" }
M.BTN_AZAR = { x = 234, y = 320, w = 200, h = 20 } -- Spec 017 R11.1; su texto sale de Text.azar_button
M.SEARCH = { x = 120, y = 70, w = 400, h = 190 }
M.BTN_PHOTO = { x = 140, y = 220, w = 170, h = 24, label = "[F] Retar a una foto" }
M.BTN_KEEP = { x = 330, y = 220, w = 170, h = 24, label = "[Intro] Seguir esperando" }
M.BTN_ONE = { x = 235, y = 220, w = 170, h = 24 }
M.SHEET = { x = 120, y = 40, w = 400, h = 250 }
M.BTN_CHALLENGE = { x = 140, y = 252, w = 170, h = 24, label = "[Intro] Retar" }
M.BTN_CLOSE = { x = 330, y = 252, w = 170, h = 24, label = "[Ret] Volver" }

-- Reglas de la sala (sin dibujar) ----------------------------------------------------------

-- Mesas para tu racha. exclude: fotos (las mismas tablas) que no deben repetirse, como las de la
-- sala que se renueva; si quedan menos de tables_min se ignora. Devuelve la lista de Matchmaking.
function M.build_room(all, streak, rng, exclude)
    local pool = all
    if exclude and #exclude > 0 then
        local skip = {}
        for _, p in ipairs(exclude) do skip[p] = true end
        pool = {}
        for _, p in ipairs(all) do
            if not skip[p] then pool[#pool + 1] = p end
        end
        if #pool < Balance.tables_min then pool = all end
    end
    return Matchmaking.pick(pool, streak, rng)
end

-- Las fotos del muro "Se busca": las `wanted_size` de más racha (orden de `all`, ya ordenada por racha).
function M.build_wall(all)
    return Matchmaking.wall(all)
end

-- Recompensa de retar a esa foto, en una línea (R4.3). Los Most Wanted son las del muro (R4.8).
function M.reward_text(most_wanted)
    if most_wanted then
        return "Most Wanted: eliges 1 de " .. Balance.most_wanted_reward_count .. " balas"
    end
    return "Botín: eliges 1 de " .. Balance.reward_count .. " balas"
end

function M.origin_text(photo)
    return photo.town and "Del pueblo" or "Foto local"
end

-- Texto de una racha.
function M.streak_text(n)
    return "Racha " .. n
end

-- Cabecera de la sala: la racha en curso (con la mejor) o, sin racha, la mejor guardada.
function M.header_streak(self)
    if self.run then return "Racha PvP: " .. self.run.streak .. " (mejor " .. self.best .. ")" end
    return "Tu mejor racha PvP: " .. self.best
end

-- Una pantalla ----------------------------------------------------------------------------------

-- Pantalla a la que entra la puerta de La Horca: pide el nombre la primera vez (R5.1).
function M.entry_screen()
    local ok, p = pcall(Save.load_progress)
    if ok and p.name then return M end
    return require("src.ui.name_view")
end

-- run (opcional): racha de retos PvP en curso, en fase "challenge" (Spec 007 R4.7). Las mesas se
-- eligen con su racha; Retar sigue la racha con tu cartuchera; salir a la calle la deja.
function M:enter(seed, run)
    self.seed = seed or os.time()
    self.t = 0
    self.mx, self.my = nil, nil
    self.msg, self.msg_t = nil, 0
    self.run = run
    self.quit_armed = false
    local p = Save.load_progress()
    self.name = p.name
    self.best = p.pvp_best or 0
    self.azar_best = p.azar_best or 0
    -- Tu racha de referencia: la de la racha en curso o, sin racha, la mejor racha PvP guardada.
    self.streak = run and run.streak or self.best
    self.all = Photos.list({ sort = "streak" })
    self.wall = M.build_wall(self.all)
    self.most = {}
    for _, ph in ipairs(self.wall) do self.most[ph] = true end
    self.rolls = 0
    self.cool = 0
    self.tables = M.build_room(self.all, self.streak, Rng.new(self.seed))
    self.view = "sala"
    self.sel = 1
    self.open_photo, self.came_from = nil, nil
    self.sample_live, self.search_t = nil, 0
end

-- Renueva la sala si ha pasado la espera. true si lo hizo.
function M:renew()
    if self.view ~= "sala" then return false end
    if self.cool > 0 then
        self.msg = "La sala se renueva dentro de " .. math.ceil(self.cool) .. " s."
        self.msg_t = 2.5
        Sfx.play("click")
        return false
    end
    self.rolls = self.rolls + 1
    self.tables = M.build_room(self.all, self.streak, Rng.new(self.seed + 7919 * self.rolls), self.tables)
    self.cool = Balance.horca_refresh_seconds
    self.sel = 1
    self.msg, self.msg_t = "Sala renovada.", 2.5
    Sfx.play("ui")
    return true
end

function M:list()
    return self.view == "muro" and self.wall or self.tables
end

function M:cols()
    return self.view == "muro" and M.WALL_COLS or M.COLS
end

function M:show_wall(on)
    local to = on and "muro" or "sala"
    if self.view == to then return end
    self.view, self.sel = to, 1
    Sfx.play("ui")
end

-- Abre la ficha del pistolero i de la lista actual.
function M:open(i)
    local photo = self:list()[i]
    if not photo or self.view == "ficha" then return end
    self.sel = i
    self.came_from = self.view
    self.view = "ficha"
    self.open_photo = photo
    Sfx.play("ui")
end

function M:close_sheet()
    if self.view ~= "ficha" then return end
    self.view = self.came_from or "sala"
    self.open_photo = nil
    Sfx.play("ui")
end

-- Retar (R4.6): selección en modo pvp con esta foto como rival del duelo 1.
-- Con una racha en curso, el reto sigue la racha (run:challenge) y pasa a la carga.
function M:challenge()
    if self.view ~= "ficha" or not self.open_photo then return end
    Sfx.play("ui")
    local mw = self.most[self.open_photo] == true
    if self.run then
        self.run:challenge(self.open_photo, mw)
        return Screens.switch(require("src.ui.load_view"), self.run, self.seed)
    end
    Screens.switch(require("src.ui.select"), self.seed, nil, "pvp", { photo = self.open_photo, most_wanted = mw })
end

-- A la calle. Con una racha en curso pide pulsar dos veces: salir la deja (se guarda su marca).
function M:back()
    Sfx.play("ui")
    if self.run and not self.quit_armed then
        self.quit_armed = true
        self.msg = "Otra vez Retroceso: dejas tu racha PvP de " .. self.run.streak .. "."
        self.msg_t = 3
        return
    end
    self:leave()
end

-- Duelo en directo (Spec 011 R5.1) ------------------------------------------------------------

local function online() return require("src.net.online").get() end

-- Estado de la búsqueda: el de la conexión (o el de ejemplo de las capturas).
function M:live()
    return self.sample_live or online().live
end

-- El botón de buscar solo existe con conexión identificada y sin racha PvP en curso.
function M:can_search()
    return not self.run and online().status == "online"
end

function M:search()
    if self.view ~= "sala" or not self:can_search() then return false end
    if not online():live_join() then return false end
    self.view, self.search_t = "buscar", 0
    Sfx.play("ui")
    return true
end

-- Cierra el panel: cancela la búsqueda si seguía en marcha.
function M:stop_search()
    if self.view ~= "buscar" then return end
    online():live_cancel()
    self.sample_live = nil
    self.view = "sala"
    Sfx.play("ui")
end

-- Modo Al azar (Spec 017 R11.1): solo desde la sala y sin racha PvP en curso.
function M:can_azar()
    return self.view == "sala" and not self.run
end
function M:open_azar()
    if not self:can_azar() then return false end
    Sfx.play("ui")
    Screens.switch(require("src.ui.azar_view"), self.seed)
    return true
end
-- Tras la oferta: retar a una foto. Solo ocurre porque el jugador lo pide.
function M:take_photo()
    local live = self:live()
    if self.view ~= "buscar" or not live or live.state ~= "offer" then return false end
    self:stop_search()
    self.msg, self.msg_t = "Búsqueda cancelada. Elige a quién retar.", 4
    return true
end

function M:keep_waiting()
    local live = self:live()
    if self.view ~= "buscar" or not live or live.state ~= "offer" then return false end
    if self.sample_live then
        live.state = "searching"
    elseif not online():live_wait() then
        return false
    end
    self.search_t = 0
    Sfx.play("ui")
    return true
end

-- Tabla semanal del servidor (Spec 011 R4.4). Vuelve aquí con la misma racha en curso.
function M:open_board()
    Sfx.play("ui")
    Screens.switch(require("src.ui.board_view"), self.seed, "week", "horca", self.run)
end

-- Sale a la calle; si había racha PvP, guarda su marca.
function M:leave()
    require("src.session").leave_horca(self.run)
    Screens.switch(require("src.ui.street_view"), self.seed)
end

-- Mueve la marca por la rejilla (dx, dy en celdas), sin salirse.
function M:move(dx, dy)
    local list, cols = self:list(), self:cols()
    local n = #list
    if n == 0 then return end
    local row, col = math.floor((self.sel - 1) / cols), (self.sel - 1) % cols
    col = math.max(0, math.min(cols - 1, col + dx))
    row = math.max(0, row + dy)
    local i = row * cols + col + 1
    if i > n then i = (dy ~= 0) and self.sel or n end
    if i ~= self.sel then
        self.sel = i
        Sfx.play("ui")
    end
end

-- Esc: cierra la ficha abierta o vuelve atrás (a la calle). Con una racha PvP en curso pregunta
-- con el mismo diálogo Sí/No que el resto de la partida (Spec 008 R7.4); Sí la deja como back().
function M:escape()
    if self.view == "buscar" then return self:stop_search() end
    if self.view == "ficha" then return self:close_sheet() end
    if self.run then
        self.quit_armed = false
        return require("src.ui.confirm").open(require("src.ui.abandon").TEXT, function() self:leave() end)
    end
    self:back()
end

function M:keypressed(key)
    if self.view == "buscar" then
        local live = self:live()
        local offer = live and live.state == "offer"
        if key == "backspace" then return self:stop_search() end
        if offer and key == "f" then return self:take_photo() end
        if key == "return" or key == "kpenter" or key == "space" then
            if offer then return self:keep_waiting() end
            if not live or live.state ~= "searching" then return self:stop_search() end
        end
        return
    end
    if key == "b" then return self:search() end
    if key == "z" and self:can_azar() then return self:open_azar() end
    if self.view == "ficha" then
        if key == "return" or key == "kpenter" or key == "space" then return self:challenge() end
        if key == "backspace" then return self:close_sheet() end
        return
    end
    if key == "backspace" then return self:back() end
    self.quit_armed = false
    if key == "w" then return self:show_wall(self.view == "sala") end
    if key == "t" then return self:open_board() end
    if key == "r" then return self:renew() end
    if key == "left" then return self:move(-1, 0) end
    if key == "right" then return self:move(1, 0) end
    if key == "up" then return self:move(0, -1) end
    if key == "down" then return self:move(0, 1) end
    if key == "return" or key == "kpenter" or key == "space" then return self:open(self.sel) end
    local n = tonumber(key)
    if n and n >= 1 and n <= #self:list() then return self:open(n) end
end

-- Rectángulo de la celda i de la lista actual.
function M:cell_rect(i)
    local cols = self:cols()
    local row, col = math.floor((i - 1) / cols) + 1, (i - 1) % cols + 1
    local R = self.view == "muro" and M.POSTER or M.CARD
    return { x = R.xs[col], y = R.ys[row], w = R.w, h = R.h }
end

function M:cell_at(x, y)
    for i = 1, #self:list() do
        if Style.inside(self:cell_rect(i), x, y) then return i end
    end
    return nil
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
    if self.view ~= "ficha" then
        local i = self:cell_at(self.mx, self.my)
        if i then self.sel = i end
    end
end

function M:pointer_down(x, y)
    if self.view == "buscar" then
        local live = self:live()
        if live and live.state == "offer" then
            if Style.inside(M.BTN_PHOTO, x, y) then return self:take_photo() end
            if Style.inside(M.BTN_KEEP, x, y) then return self:keep_waiting() end
        elseif Style.inside(M.BTN_ONE, x, y) then
            return self:stop_search()
        end
        return
    end
    if self.view == "sala" and self:can_search() and Style.inside(M.BTN_LIVE, x, y) then return self:search() end
    if self:can_azar() and Style.inside(M.BTN_AZAR, x, y) then return self:open_azar() end
    if self.view == "ficha" then
        if Style.inside(M.BTN_CHALLENGE, x, y) then return self:challenge() end
        if Style.inside(M.BTN_CLOSE, x, y) or not Style.inside(M.SHEET, x, y) then return self:close_sheet() end
        return
    end
    if Style.inside(M.BTN_BACK, x, y) then return self:back() end
    if Style.inside(M.BTN_WALL, x, y) then return self:show_wall(self.view == "sala") end
    if Style.inside(M.BTN_BOARD, x, y) then return self:open_board() end
    if self.view == "sala" and Style.inside(M.BTN_RENEW, x, y) then return self:renew() end
    local i = self:cell_at(x, y)
    if i then self:open(i) end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(Style.to_canvas(x, y))
end

function M:update(dt)
    self.t = self.t + dt
    if self.view == "buscar" then self.search_t = (self.search_t or 0) + dt end
    if self.cool > 0 then self.cool = math.max(0, self.cool - dt) end
    if self.msg then
        self.msg_t = self.msg_t - dt
        if self.msg_t <= 0 then self.msg = nil end
    end
end

-- Dibujo --------------------------------------------------------------------------------------

local function rect(color, x, y, w, h, a)
    Style.color(color, a)
    love.graphics.rectangle("fill", x, y, w, h)
end

-- Texto recortado con un punto final para que quepa en w píxeles con la fuente actual.
local function fit(text, w)
    local font = love.graphics.getFont()
    if font:getWidth(text) <= w then return text end
    while #text > 1 and font:getWidth(text .. ".") > w do
        local cut = #text
        repeat cut = cut - 1 until cut <= 1 or text:byte(cut) < 128 or text:byte(cut) >= 192
        text = text:sub(1, cut)
    end
    return text .. "."
end

-- Pistolero de la foto, con su arma y sus aspectos.
local function figure_of(photo)
    return Looks.dress(photo.character, photo.weapon, photo.look)
end

-- Los retratos de La Horca son fotos: siempre en el mismo instante de la pose, sin moverse.
local STILL = 0

-- Cartel "Se busca" con la foto, para la fachada de la calle (compact) y el muro. compact: cartel
-- pequeño sin texto, con el retrato recortado de medio cuerpo y la racha debajo.
function M.draw_poster(photo, r, t, F, compact, rank)
    rect("tinta", r.x - 1, r.y - 1, r.w + 2, r.h + 2)
    rect("papel_claro", r.x, r.y, r.w, r.h)
    local fx = math.floor(r.x + (r.w - 40) / 2)
    if compact then
        rect("sello", r.x, r.y, r.w, 6)
        local py, ph = r.y + 8, 30
        rect("papel_quemado", r.x + 2, py, r.w - 4, ph)
        love.graphics.setScissor(r.x + 2, py, r.w - 4, ph)
        Figure.draw(figure_of(photo), "idle", STILL, fx, py, 1)
        love.graphics.setScissor()
        rect("laton_claro", r.x + 2, py, r.w - 4, ph, 0.18)
        local text = tostring(photo.streak)
        local tw = #text * 8 - 2
        Sprites.draw_number(text, math.floor(r.x + (r.w - tw) / 2), r.y + r.h - 9, 2, Palette.tinta)
        return
    end
    rect("sello", r.x, r.y, r.w, 14)
    love.graphics.setFont(F.body)
    Style.color("papel_claro")
    love.graphics.printf("SE BUSCA", r.x, r.y, r.w, "center")
    if rank then
        Style.color("laton_claro")
        love.graphics.print("#" .. rank, r.x + 3, r.y)
    end
    local py = r.y + 18
    rect("papel_quemado", r.x + 28, py, r.w - 56, 58)
    Figure.draw(figure_of(photo), "idle", STILL, fx, py + 1, 1)
    rect("laton_claro", r.x + 28, py, r.w - 56, 58, 0.15)
    Style.color("tinta")
    love.graphics.setFont(F.body)
    love.graphics.printf(fit(photo.name, r.w - 8), r.x + 4, r.y + 78, r.w - 8, "center")
    Style.color("sello")
    love.graphics.printf(M.streak_text(photo.streak), r.x + 4, r.y + 92, r.w - 8, "center")
end

local function draw_room(t)
    rect("madera_osc", 0, 0, Canvas.W, 300)
    for x = 0, Canvas.W, 20 do rect("madera", x, 0, 1, 300) end
    rect("sombra", 0, 0, Canvas.W, 300, 0.25)
    -- suelo
    rect("madera", 0, 300, Canvas.W, 60)
    for x = 0, Canvas.W, 30 do rect("madera_osc", x, 300, 1, 60) end
    rect("madera_osc", 0, 300, Canvas.W, 2)
    -- soga con nudo corredizo colgada a la derecha
    rect("tinta", 600, 0, 3, 30)
    Style.color("tinta")
    love.graphics.setLineWidth(2)
    love.graphics.circle("line", 601, 38, 8, 16)
    love.graphics.setLineWidth(1)
    -- lámparas
    for _, x in ipairs({ 70, 570 }) do
        rect("tinta_suave", x, 0, 2, 12)
        rect("laton_osc", x - 7, 12, 16, 7)
        rect("fogonazo", x - 6, 19, 14, 3, 0.6 + 0.2 * math.sin(t * 3 + x))
    end
end

local function draw_title(F, text)
    rect("tinta", 150, 4, 340, 32)
    rect("laton_osc", 150, 4, 340, 2)
    rect("laton_osc", 150, 34, 340, 2)
    love.graphics.setFont(F.title)
    Style.color("sombra")
    love.graphics.printf(text, 150, 10 + 2, 340, "center")
    Style.color("papel_claro")
    love.graphics.printf(text, 150, 10, 340, "center")
end

local function draw_table_card(self, i, photo, F)
    local r = self:cell_rect(i)
    local on = self.sel == i
    local mw = self.most[photo]
    Style.card(r, mw and "sello" or "tinta", (on or mw) and 2 or 1)
    if on then
        Style.color("laton_claro", 0.4)
        love.graphics.rectangle("fill", r.x + 2, r.y + 2, r.w - 4, r.h - 4)
    end
    love.graphics.setFont(F.body)
    Style.color("sello")
    love.graphics.print("[" .. i .. "]", r.x + 6, r.y + 4)
    Style.color("tinta")
    love.graphics.print(fit(photo.name, r.w - 40), r.x + 30, r.y + 4)
    -- mesita bajo el pistolero
    rect("madera", r.x + 6, r.y + 74, 46, 8)
    rect("madera_osc", r.x + 6, r.y + 82, 46, 2)
    Figure.draw(figure_of(photo), "idle", STILL, r.x + 9, r.y + 20, 1)
    local tx = r.x + 58
    Style.color("tinta")
    love.graphics.print(fit(Characters[photo.character].name, r.w - 64), tx, r.y + 22)
    love.graphics.print(fit(Weapons[photo.weapon].name, r.w - 64), tx, r.y + 34)
    Style.color("sello")
    love.graphics.print(M.streak_text(photo.streak), tx, r.y + 48)
    Style.color(mw and "sello" or "tinta_suave")
    Style.wrap(M.reward_text(mw), tx, r.y + 62, r.w - 64)
    Style.color("tinta_suave")
    love.graphics.print(M.origin_text(photo), r.x + 8, r.y + r.h - 16)
end

local function draw_sheet(self, F)
    local S, photo = M.SHEET, self.open_photo
    rect("sombra", 0, 0, Canvas.W, Canvas.H, 0.6)
    Style.card(S, self.most[photo] and "sello" or "tinta", 2)
    love.graphics.setFont(F.name)
    Style.color("sello")
    love.graphics.printf(fit(photo.name:upper(), S.w - 24), S.x + 12, S.y + 10, S.w - 24, "center")
    rect("papel_quemado", S.x + 16, S.y + 40, 88, 118)
    Figure.draw(figure_of(photo), "idle", STILL, S.x + 20, S.y + 43, 2)
    rect("laton_claro", S.x + 16, S.y + 40, 88, 118, 0.12)
    love.graphics.setFont(F.body)
    local tx, y = S.x + 120, S.y + 44
    local function line(label, value, ink)
        Style.color("tinta_suave")
        love.graphics.print(label, tx, y)
        Style.color(ink or "tinta")
        love.graphics.print(value, tx + 80, y)
        y = y + 14
    end
    line("Personaje", Characters[photo.character].name)
    line("Arma", Weapons[photo.weapon].name)
    line("Racha", tostring(photo.streak), "sello")
    line("Foto", M.origin_text(photo))
    y = y + 6
    Style.color("tinta")
    love.graphics.print("Sus primeras recámaras:", tx, y)
    y = y + 16
    for slot = 1, 2 do
        local id = photo.load[slot] or nil
        Style.color("tinta_suave")
        love.graphics.print(tostring(slot), tx, y + 3)
        Style.chamber(tx + 14, y - 1, 1, id)
        Style.color("tinta")
        love.graphics.print(id and Text.bullet_name(id) or "Vacía", tx + 38, y + 3)
        y = y + 22
    end
    Style.color(self.most[photo] and "sello" or "tinta_suave")
    Style.wrap(M.reward_text(self.most[photo]) .. " si le ganas.", S.x + 16, S.y + 168, S.w - 32, "center")
    Style.color("tinta_suave")
    Style.wrap(self.run and "Retar: sigues tu racha con tu cartuchera; el duelo es normal."
        or "Retar: eliges tu pistolero; el duelo es normal.", S.x + 16, S.y + 196, S.w - 32, "center")
    Style.button(M.BTN_CHALLENGE, F.body, Style.inside(M.BTN_CHALLENGE, self.mx, self.my))
    Style.button(M.BTN_CLOSE, F.body, Style.inside(M.BTN_CLOSE, self.mx, self.my))
end

-- Texto del panel de búsqueda según el estado (sin dibujar, para las pruebas).
function M.search_text(live, secs)
    local s = live and live.state
    if s == "offer" then
        return "Nadie de racha parecida por ahora.",
            "Puedes retar a una foto o seguir esperando. No cambiamos de rival sin que lo elijas."
    elseif s == "matched" then
        return "Emparejado con " .. live.opponent.name .. " (mejor racha " .. live.opponent.streak .. ").",
            "El duelo en directo llega en la próxima versión."
    elseif s == "failed" then
        return "No se pudo buscar rival.", live.code == "lost" and "Se perdió la conexión con el servidor."
            or "El servidor no aceptó la búsqueda."
    end
    return "Buscando rival de racha parecida... " .. math.floor(secs or 0) .. " s",
        "Retroceso cancela la búsqueda."
end

local function draw_search(self, F)
    local S, live = M.SEARCH, self:live()
    rect("sombra", 0, 0, Canvas.W, Canvas.H, 0.6)
    Style.card(S, "tinta", 2)
    love.graphics.setFont(F.name)
    Style.color("sello")
    love.graphics.printf("DUELO EN DIRECTO", S.x + 12, S.y + 10, S.w - 24, "center")
    local head, sub = M.search_text(live, self.search_t)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    Style.wrap(head, S.x + 20, S.y + 56, S.w - 40, "center")
    Style.color("tinta_suave")
    Style.wrap(sub, S.x + 20, S.y + 96, S.w - 40, "center")
    local state = live and live.state
    if state == "offer" then
        Style.button(M.BTN_PHOTO, F.body, Style.inside(M.BTN_PHOTO, self.mx, self.my))
        Style.button(M.BTN_KEEP, F.body, Style.inside(M.BTN_KEEP, self.mx, self.my))
    else
        local label = (state == "searching" or not state) and "[Ret] Cancelar" or "[Intro] Cerrar"
        Style.button({ x = M.BTN_ONE.x, y = M.BTN_ONE.y, w = M.BTN_ONE.w, h = M.BTN_ONE.h, label = label },
            F.body, Style.inside(M.BTN_ONE, self.mx, self.my))
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    draw_room(self.t)
    local wall = self.view == "muro" or (self.view == "ficha" and self.came_from == "muro")
    draw_title(F, wall and "SE BUSCA" or "LA HORCA")
    love.graphics.setFont(F.body)
    Style.color("papel_claro")
    love.graphics.print(wall and "Los 10 de más racha" or "Elige a quién retar", 14, 14)
    Style.color("laton_claro")
    love.graphics.printf(M.header_streak(self), 360, 14, 266, "right")
    -- R4.6: la interfaz dice si hay servidor; sin conexión todo sigue con fotos locales.
    Style.color("papel_claro")
    love.graphics.printf(require("src.net.online").get():label(), 300, 27, 326, "right")

    if wall then
        for i, photo in ipairs(self.wall) do
            M.draw_poster(photo, self:cell_rect_for("muro", i), self.t, F, false, i)
            if self.view == "muro" and self.sel == i then
                local r = self:cell_rect_for("muro", i)
                Style.color("laton_claro")
                love.graphics.setLineWidth(2)
                love.graphics.rectangle("line", r.x - 3, r.y - 3, r.w + 6, r.h + 6)
                love.graphics.setLineWidth(1)
            end
        end
    else
        for i, photo in ipairs(self.tables) do draw_table_card(self, i, photo, F) end
    end

    -- botones y aviso
    local sala = not wall
    if sala then
        local label = self.cool > 0 and ("Renovar (" .. math.ceil(self.cool) .. " s)") or "[R] Renovar la sala"
        Style.button({ x = M.BTN_RENEW.x, y = M.BTN_RENEW.y, w = M.BTN_RENEW.w, h = M.BTN_RENEW.h, label = label },
            F.body, Style.inside(M.BTN_RENEW, self.mx, self.my), self.cool <= 0)
    end
    Style.button({ x = M.BTN_WALL.x, y = M.BTN_WALL.y, w = M.BTN_WALL.w, h = M.BTN_WALL.h,
        label = sala and "[W] Muro Se busca" or "[W] Volver a las mesas" },
        F.body, Style.inside(M.BTN_WALL, self.mx, self.my))
    Style.button(M.BTN_BOARD, F.body, Style.inside(M.BTN_BOARD, self.mx, self.my))
    local back = self.run and { x = M.BTN_BACK.x, y = M.BTN_BACK.y, w = M.BTN_BACK.w, h = M.BTN_BACK.h,
        label = "[Ret] Dejar la racha" } or M.BTN_BACK
    Style.button(back, F.body, Style.inside(M.BTN_BACK, self.mx, self.my))
    if sala and self:can_search() then
        Style.button(M.BTN_LIVE, F.body, Style.inside(M.BTN_LIVE, self.mx, self.my))
    end
    if sala and self:can_azar() then
        Style.button({ x = M.BTN_AZAR.x, y = M.BTN_AZAR.y, w = M.BTN_AZAR.w, h = M.BTN_AZAR.h,
            label = Text.azar_button(self.azar_best) }, F.body, Style.inside(M.BTN_AZAR, self.mx, self.my))
    end
    love.graphics.setFont(F.body)
    local hint = self.msg
        or "Flechas: elegir   Intro o clic: ver la ficha   1 a " .. #self:list() .. ": ficha directa"
    Style.color(self.msg and "laton_claro" or "papel_claro")
    love.graphics.printf(hint, 14, 344, Canvas.W - 28, "center")

    if self.view == "ficha" then draw_sheet(self, F) end
    if self.view == "buscar" then draw_search(self, F) end
    Style.color("blanco")
    Canvas.finish()
end

-- Rectángulo de la celda i en una vista concreta (el muro se dibuja también bajo la ficha).
function M:cell_rect_for(view, i)
    local saved = self.view
    self.view = view
    local r = self:cell_rect(i)
    self.view = saved
    return r
end

return M
