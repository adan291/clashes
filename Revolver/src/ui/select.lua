-- Pantalla de selección de personaje en el lienzo de 640x360. Empieza la partida: crea la Run
-- y pasa a la carga. Tarjetas en rejilla 2x2 (D-045). Teclas 1-4 o clic en la tarjeta
-- (coordenadas del lienzo). Abre con el último personaje y arma elegidos (Spec 013 R6.1): la
-- tarjeta del último va marcada e Intro lo vuelve a elegir.
-- Por modo (Spec 007, R3.1): "pve" (barra del Polvorín, como siempre), "pvp" (igual, con su línea
-- de racha), "practice" (además se elige el rival con Izquierda/Derecha) y "daily" (no se elige
-- nada: muestra el reto de la fecha local e Intro lo empieza). Retroceso vuelve al Polvorín (a la
-- calle en "pvp").
local Screens = require("src.ui.screens")
local Run = require("src.rules.run")
local Health = require("src.rules.health")
local Daily = require("src.rules.daily")
local Characters = require("src.data.characters")
local Traits = require("src.rules.traits")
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
local Gatling = require("src.ui.gatling")
local Looks = require("src.ui.looks")
local PhotosOnline = require("src.photos_online")

local M = {}

M.music_key = "select"

-- Rejilla 2x2: columnas xs, filas ys; la tarjeta i va en la fila ceil(i/2), columna 1 o 2.
M.CARD = { w = 300, h = 116, xs = { 18, 322 }, ys = { 74, 194 } }
M.HINT_Y = 312 -- bajo las tarjetas: ventaja e inconveniente del arma
-- Fila de armas (Spec 006 R3.3): una ficha por arma de Weapons.order, teclas Q W E R.
M.WEAPON_KEYS = { "q", "w", "e", "r" }
M.TILE = { w = 148, h = 26, y = 45, x0 = 14, gap = 6 }

-- Resumen de la racha en una línea, con el jefe y la curación de los datos.
function M.run_line(mode)
    local heal = "Hasta +" .. Balance.heal_between_duels .. " de salud"
    if mode == "pvp" then
        return "Racha PvP sin eventos ni jefes. " .. heal .. " y recompensa por victoria."
    end
    local boss = Balance.heal_after_boss_full and " Tras un jefe, salud completa." or ""
    if mode == "camino" then
        return "Jefe en el " .. Rivals.bosses.every .. " y final en el " .. Balance.camino.duels
            .. ". " .. heal .. " entre duelos." .. boss
    end
    return "Jefe cada " .. Rivals.bosses.every .. " duelos. " .. heal .. " entre duelos." .. boss
end

M.MODES = { pve = true, pvp = true, practice = true, daily = true, camino = true }

-- Títulos por modo (el del desafío lleva además la fecha).
M.TITLES = { pve = "LA RACHA", pvp = "RACHA PVP", practice = "PRÁCTICA", daily = "DESAFÍO DEL DÍA",
    camino = "EL CAMINO" }

-- Fecha local de hoy como { año, mes, día } (la pantalla da la fecha; las reglas no leen el reloj).
function M.today()
    local d = os.date("*t")
    return { d.year, d.month, d.day }
end

-- weapon (opcional): el arma que estaba elegida al volver de la pantalla de aspectos.
-- mode (opcional, por defecto "pve"). opts.date = { año, mes, día } fija el desafío (pruebas).
function M:enter(seed, weapon, mode, opts)
    opts = opts or {}
    self.seed = seed or os.time()
    self.mode = mode or "pve"
    if not M.MODES[self.mode] then error("modo desconocido: " .. tostring(self.mode), 2) end
    self.mx, self.my = nil, nil
    -- Reto de La Horca (Spec 007 R4.6): foto del rival del duelo 1 (solo en el modo pvp).
    self.challenge = self.mode == "pvp" and opts.photo or nil
    self.challenge_mw = self.challenge ~= nil and opts.most_wanted == true -- está en el muro (R4.8)
    local progress = Save.load_progress()
    self.best = progress.best
    -- Spec 013 R6.1: abre con el último personaje y arma elegidos. Un arma guardada que ya no
    -- existe o está bloqueada vuelve a la de por defecto (el revólver).
    weapon = weapon or progress.last.weapon
    self.weapon = Weapons.default
    if weapon and Weapons[weapon] and self:weapon_open(weapon) then self.weapon = weapon end
    self.character = nil
    for _, id in ipairs(Characters.order) do
        if id == progress.last.character then self.character = id end
    end
    self.msg = nil
    self.rival_i = 1
    self.daily = nil
    if self.mode == "daily" then
        -- Con servidor (Spec 011 R4.5) la fecha es la suya y el intento lo controla él; sin él, o
        -- con opts.date (pruebas), la fecha local de siempre.
        self.fixed_date = opts.date ~= nil
        self:set_daily(opts.date or M.today())
        if not self.fixed_date then PhotosOnline.ask("daily", true) end
    end
end

-- Fija el reto de una fecha { año, mes, día } y recalcula si se puede jugar.
function M:set_daily(date)
    self.daily = Daily.from_date(date[1], date[2], date[3])
    -- Un intento al día (R3.3): el registro guardado dice si ya se jugó y con qué racha.
    self.daily_record = Save.load_progress().daily
    self.server_info = nil
    self.daily_waiting = false
    self.daily_open = Daily.can_play(self.daily_record, self.daily.seed)
    if not self.fixed_date then self:sync_server() end
end

-- Pone al día el reto con lo que dice el servidor (R4.5): su fecha manda y, si ya gastaste el
-- intento allí, no se puede jugar aunque este PC no lo sepa. Sin conexión no cambia nada (R4.6).
function M:sync_server()
    if not PhotosOnline.connected() then
        self.server_info, self.daily_waiting = nil, false
        return
    end
    local info = PhotosOnline.daily()
    if not info then
        self.daily_waiting = true
        return
    end
    self.daily_waiting = false
    local s = info.date
    local date = { math.floor(s / 10000), math.floor(s / 100) % 100, s % 100 }
    if s ~= self.daily.seed then
        local ok, d = pcall(Daily.from_date, date[1], date[2], date[3])
        if not ok then return end
        self.daily = d
        self.daily_record = Save.load_progress().daily
    end
    self.server_info = info
    self.daily_open = Daily.can_play(self.daily_record, self.daily.seed) and info.state == 0
end

-- Botón de la pantalla de aspectos (tecla A, Spec 006 R4.5), arriba a la derecha.
M.LOOKS = { x = 522, y = 9, w = 96, h = 16, label = "[A] Aspectos" }
-- Volver (Retroceso), arriba a la izquierda.
M.BACK = { x = 22, y = 9, w = 96, h = 16, label = "[Ret] Volver" }

function M:open_looks()
    Sfx.play("ui")
    Screens.switch(require("src.ui.cosmetics_view"), self.seed, self.weapon, self.character, nil, self.mode, self.challenge,
        self.challenge_mw)
end

function M:back()
    Sfx.play("ui")
    if self.challenge then return Screens.switch(require("src.ui.horca_view"), self.seed) end
    if self.mode == "pvp" then return Screens.switch(require("src.ui.street_view"), self.seed) end
    Screens.switch(require("src.ui.polvorin_view"), self.seed)
end

-- Práctica: rival elegido (de Rivals.order) y selector con flechas bajo el título.
M.RIVAL = { x = 150, y = 27, w = 340, h = 16 }
M.RIVAL_PREV = { x = 150, y = 27, w = 44, h = 16, label = "< Izq" }
M.RIVAL_NEXT = { x = 446, y = 27, w = 44, h = 16, label = "Der >" }

function M:rival_id()
    return Rivals.order[self.rival_i]
end

function M:move_rival(dir)
    local n = #Rivals.order
    self.rival_i = (self.rival_i - 1 + dir) % n + 1
    Sfx.play("ui")
end

function M.rival_line(id)
    local r = Rivals[id]
    return "Rival: " .. r.name .. ", salud " .. r.hp .. (r.boss and " (jefe)" or "")
end

-- Desafío del día: botón de empezar.
M.START = { x = 200, y = 296, w = 240, h = 22, label = "[Intro] Empezar el desafío" }

-- Texto del intento de hoy ya gastado (nil si aún se puede jugar).
function M:daily_done_line()
    if self.daily_open then return nil end
    local r = self.daily_record
    local info = self.server_info
    if not (r and r.date == self.daily.seed) and info and info.state ~= 0 then
        r = { done = info.state == 2 and 1 or 0, streak = info.mine } -- gastado en otro PC
    end
    if r.done ~= 1 then return "Ya has usado el intento de hoy (lo dejaste a medias). Vuelve mañana." end
    local n = r.streak or 0
    return "Intento de hoy gastado: racha de " .. n .. (n == 1 and " duelo" or " duelos") .. ". Vuelve mañana."
end

function M:start_daily()
    local d = self.daily
    if self.daily_waiting then
        Sfx.play("click")
        self.msg = "Consultando al servidor..."
        return
    end
    if not self.daily_open then
        Sfx.play("click")
        self.msg = self:daily_done_line()
        return
    end
    Sfx.play("ui")
    -- El intento no se gasta aquí sino al cerrar la primera carga (load_view.spend_daily, R2.3).
    local run = Run.new(d.character, d.weapon, d.seed, "daily")
    Screens.switch(require("src.ui.load_view"), run, self.seed)
end

-- Línea del desafío: fecha y condición del duelo 1.
function M.daily_lines(d)
    local date = ("%02d/%02d/%d"):format(d.date[3], d.date[2], d.date[1])
    return "Reto del " .. date .. ": personaje, arma y primer duelo fijos. Racha hasta perder.",
        "Duelo 1: " .. Text.condition_name(d.condition) .. ": " .. Text.condition_desc(d.condition) .. "."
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

-- En la Mesa de práctica todas las armas están abiertas: es para probar (D-179).
function M:weapon_open(weapon_id)
    return self.mode == "practice" or M.is_unlocked(weapon_id, self.best)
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
            locked = not self:weapon_open(id) }
    end
    return list
end

-- Elige arma; una bloqueada no se elige y avisa. true si queda elegida.
function M:set_weapon(id)
    if not self:weapon_open(id) then
        self.msg = M.lock_text(id, self.best)
        return false
    end
    self.weapon = id
    self.msg = nil
    Sfx.play("ui")
    return true
end

-- Marca de la tarjeta del último personaje elegido (Spec 013 R6.1); Intro lo vuelve a elegir.
M.LAST_LABEL = "[Intro] El último"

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
    self.character = id
    Save.save_last(id, self.weapon)
    local run
    if self.mode == "pve" then
        run = Run.new(id, self.weapon, self.seed)
    elseif self.mode == "practice" then
        run = Run.new(id, self.weapon, self.seed, "practice", { rival = self:rival_id() })
    elseif self.challenge then
        run = Run.new(id, self.weapon, self.seed, "pvp", { photo = self.challenge, most_wanted = self.challenge_mw })
    else
        run = Run.new(id, self.weapon, self.seed, self.mode)
    end
    Screens.switch(require("src.ui.load_view"), run, self.seed)
end

function M:keypressed(key)
    if key == "backspace" then return self:back() end
    if self.mode == "daily" then
        if key == "return" or key == "kpenter" or key == "space" then return self:start_daily() end
        if key == "t" then return self:open_board() end
        return
    end
    if self.mode == "practice" and (key == "left" or key == "right") then
        return self:move_rival(key == "left" and -1 or 1)
    end
    if key == "a" then return self:open_looks() end
    if (key == "return" or key == "kpenter") and self.character then return self:choose(self.character) end
    for _, w in ipairs(self:tiles()) do
        if w.key == key then self:set_weapon(w.id) return end
    end
    for _, c in ipairs(self:cards()) do
        if c.key == key then return self:choose(c.id) end
    end
end

function M:pointer_down(x, y)
    if Style.inside(M.BACK, x, y) then return self:back() end
    if self.mode == "daily" then
        if Style.inside(M.START, x, y) then return self:start_daily() end
        if Style.inside(M.BOARD, x, y) then return self:open_board() end
        return
    end
    if self.mode == "practice" then
        if Style.inside(M.RIVAL_PREV, x, y) then return self:move_rival(-1) end
        if Style.inside(M.RIVAL_NEXT, x, y) then return self:move_rival(1) end
    end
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

-- La carga y la salud salen de la misma inicialización que una partida.
-- La semilla local no toca la del jugador. Solo se guardan datos de presentación.
local previews = {}
function M.start_preview(id, weapon)
    previews[weapon] = previews[weapon] or {}
    if not previews[weapon][id] then
        local run = Run.new(id, weapon, 1)
        previews[weapon][id] = { hp = run.hp, horca_hp = Health.max({ character = run.character, weapon = run.weapon }), bullets = run.bullets,
            belt = run.bandolier:list(), max = run.bandolier.max }
    end
    return previews[weapon][id]
end

-- last: es el último personaje elegido (Spec 013 R6.1): borde marcado y "[Intro] Último".
local function draw_card(c, F, hover, best, t, weapon, last, mode)
    local ch = Characters[c.id]
    local start = M.start_preview(c.id, weapon)
    local L = Style.LINE
    Style.card(c, (hover or last) and "sello" or "tinta", (hover or last) and 2 or 1)
    local x0 = c.x + 8

    -- Tecla y nombre a la izquierda, salud a la derecha
    love.graphics.setFont(F.name)
    local nx = x0
    if c.key then -- el desafío del día no lleva tecla: no se elige
        Style.color("sello")
        love.graphics.print("[" .. c.key .. "]", x0, c.y + 6)
        nx = x0 + 40
    end
    Style.color("tinta")
    love.graphics.print(ch.name, nx, c.y + 6)
    love.graphics.setFont(F.body)
    Style.color("sello")
    love.graphics.printf("Salud " .. (mode == "pvp" and start.horca_hp or start.hp), c.x, c.y + 8, c.w - 8, "right")


    -- Regla propia (hasta dos líneas)
    Style.color("tinta")
    Style.wrap("Regla propia: " .. Text.trait_text(ch, Weapons[weapon]) .. ".", x0, c.y + 26, c.w - 16, "left")

    -- Las armas largas usan las mismas recámaras pequeñas que el duelo.
    local cx, cy = x0, c.y + 51
    Style.color("tinta_suave")
    love.graphics.print("Carga inicial", cx, cy)
    local compact = #start.bullets > 6
    for slot, bullet in ipairs(start.bullets) do
        local x = cx + (slot - 1) * (compact and 16 or 22)
        if compact then Sprites.draw("tchamber_" .. (bullet or "empty"), x, cy + 17, 1)
        else Style.chamber(x, cy + 14, 1, bullet or nil) end
        local double = Traits.repeats(ch, slot)
        Style.color(double and "sello" or "tinta_suave")
        love.graphics.printf(double and "1x2" or tostring(slot), x - (compact and 5 or 2), cy + 34, 23, "center")
    end
    -- Mejor racha guardada, bajo la carga inicial
    Style.color(best and best > 0 and "sello" or "tinta_suave")
    love.graphics.print(M.best_line(best), cx, c.y + c.h - 17)
    if last then -- último elegido: en la columna de la cartuchera, antes del pistolero
        Style.color("sello")
        love.graphics.print(M.LAST_LABEL, c.x + 156, c.y + c.h - 17)
    end

    -- Cartuchera (derecha): cuántas de cada bala, con su icono
    local bx = c.x + 156
    Style.color("tinta_suave")
    -- Corto: con "7 de 10" el final quedaba bajo el sombrero del pistolero (M1).
    love.graphics.print("Cartuchera " .. #start.belt .. "/" .. start.max, bx, cy)
    local y = cy + 14
    for _, e in ipairs(M.bandolier_summary(start.belt)) do
        Sprites.draw("icon_" .. Sprites.ICON_OF[e.id], bx, y + 2, 1)
        Style.color("tinta")
        love.graphics.print(e.n .. " x " .. Text.bullet_name(e.id), bx + 13, y)
        y = y + L
    end

    -- Pistolero en pequeño (x1) abajo a la derecha (Spec 006, R1.1); celebra con el ratón encima.
    local P = M.figure_rect(c)
    Figure.draw(Looks.dress(c.id, weapon, Looks.get(c.id)), hover and "win" or "idle", t, P.x, P.y, 1)
end

-- Caja del pistolero x1 dentro de la tarjeta.
function M.figure_rect(c)
    -- Bajo el título "Cartuchera" (hasta y + 66) y con los pies en el borde de la tarjeta.
    return { x = c.x + c.w - 44, y = c.y + c.h - 56, w = Figures.W, h = Figures.H }
end

function M:update(dt)
    self.t = (self.t or 0) + dt
    if self.mode == "daily" and not self.fixed_date then
        PhotosOnline.ask("daily")
        self:sync_server()
    end
end

-- Tabla del día (Spec 011 R4.5), arriba a la derecha en el desafío.
M.BOARD = { x = 522, y = 9, w = 96, h = 16, label = "[T] Tabla" }

function M:open_board()
    Sfx.play("ui")
    Screens.switch(require("src.ui.board_view"), self.seed, "day", "daily")
end

-- Dibujo pequeño del tambor de la ficha (Spec 014 R3): el mismo `layout` que la carga y el duelo.
-- Círculo: recámaras repartidas igual; corona ("gatling"): grupos de `shots_per_fire` con huecos
-- entre ellos y un cubo en el centro; fila: en línea.
M.ICON = { r = 11, dot = 1.5, row_step = 4 }
function M.tile_icon(w, W)
    local I = M.ICON
    if W.layout == "row" then
        return Gatling.icon_points("row", W.capacity, nil, w.x + w.w - 8 - I.row_step * W.capacity / 2, w.y + w.h / 2, I.row_step)
    end
    return Gatling.icon_points(W.layout, W.capacity, W.shots_per_fire, w.x + w.w - 8 - I.r, w.y + w.h / 2, I.r)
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
        local slots = W.independent_barrels and " caños" or (W.layout == "row" and " recámaras en fila" or " recámaras")
        love.graphics.print(W.capacity .. slots, w.x + 6, w.y + 12)
        Style.color(selected and "sello" or "tinta")
        if W.layout == "gatling" then love.graphics.circle("fill", w.x + w.w - 8 - M.ICON.r, w.y + w.h / 2, 2) end
        for _, p in ipairs(M.tile_icon(w, W)) do love.graphics.circle("fill", p[1], p[2], M.ICON.dot) end
    end
end

-- Desafío del día: el reto entero a la vista, sin nada que elegir.
function M:draw_daily(F)
    local d = self.daily
    local line1, line2 = M.daily_lines(d)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(line1, 16, 30, Canvas.W - 32, "center")
    local c = { id = d.character, x = 170, y = 50, w = M.CARD.w, h = M.CARD.h }
    draw_card(c, F, false, (self.best or {})[d.character], self.t or 0, d.weapon)
    -- arma del reto
    local W = Weapons[d.weapon]
    local wy = c.y + c.h + 10
    Style.card({ x = 60, y = wy, w = 520, h = 42 }, "tinta", 1)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.print("Arma: " .. W.name .. " (" .. W.capacity .. " recámaras)", 70, wy + 3)
    love.graphics.print("Ventaja: " .. W.pro, 70, wy + 15)
    Style.color("sello")
    love.graphics.print("Inconveniente: " .. W.con, 70, wy + 27)
    -- condición del duelo 1
    local cy = wy + 52
    Style.card({ x = 60, y = cy, w = 520, h = 30 }, "sello", 2)
    love.graphics.setFont(F.body)
    Style.color("sello")
    Style.wrap(line2, 70, cy + 6, 500, "center")
    Style.button(M.BOARD, F.body, Style.inside(M.BOARD, self.mx, self.my))
    local done = self:daily_done_line()
    if self.daily_waiting then
        Style.button({ x = M.START.x, y = M.START.y, w = M.START.w, h = M.START.h, label = "Consultando al servidor..." },
            F.body, false, false)
    elseif done then
        -- Intento gastado: botón apagado y el resultado guardado debajo.
        Style.button({ x = M.START.x, y = M.START.y, w = M.START.w, h = M.START.h, label = "Intento de hoy gastado" },
            F.body, false, false)
        love.graphics.setFont(F.body)
        Style.color("sello")
        love.graphics.printf(done, 16, M.START.y + 26, Canvas.W - 32, "center")
    else
        Style.button(M.START, F.body, Style.inside(M.START, self.mx, self.my))
    end
end

-- Práctica: selector del rival con flechas.
function M:draw_rival(F)
    local r = M.RIVAL
    Style.card(r, "sello", 1)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.printf(M.rival_line(self:rival_id()), r.x, r.y + 2, r.w, "center")
    Style.button(M.RIVAL_PREV, F.body, Style.inside(M.RIVAL_PREV, self.mx, self.my))
    Style.button(M.RIVAL_NEXT, F.body, Style.inside(M.RIVAL_NEXT, self.mx, self.my))
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()

    -- En la práctica el título va más pequeño: debajo cabe el selector del rival.
    love.graphics.setFont(self.mode == "practice" and F.name or F.title)
    Style.color("sello")
    love.graphics.printf(M.TITLES[self.mode], 0, self.mode == "practice" and 9 or 6, Canvas.W, "center")
    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    if self.mode == "daily" then
        self:draw_daily(F)
        Style.color("blanco")
        Canvas.finish()
        return
    end
    if self.mode == "practice" then
        self:draw_rival(F)
    else
        love.graphics.setFont(F.body)
        Style.color("tinta")
        local line = M.run_line(self.mode)
        if self.challenge then line = "Reto a " .. self.challenge.name .. ". Racha PvP: sin eventos ni jefes." end
        love.graphics.printf(line, 16, 28, Canvas.W - 32, "center")
    end
    Style.button(M.LOOKS, F.body, Style.inside(M.LOOKS, self.mx, self.my))

    local shown, hover_w = self.weapon, nil
    for _, w in ipairs(self:tiles()) do
        local over = Style.inside(w, self.mx, self.my)
        if over then hover_w = w.id end
        draw_tile(w, F, w.id == self.weapon, over)
    end
    for _, c in ipairs(self:cards()) do
        draw_card(c, F, Style.inside(c, self.mx, self.my), (self.best or {})[c.id], self.t or 0, self.weapon,
            c.id == self.character, self.mode)
    end

    -- Ventaja e inconveniente del arma señalada (o de la elegida); aviso si está bloqueada.
    local W = Weapons[hover_w or shown]
    love.graphics.setFont(F.body)
    local y = M.HINT_Y + 4
    if self.msg and not hover_w then
        Style.color("sello")
        love.graphics.printf(self.msg, 16, y + 6, Canvas.W - 32, "center")
    elseif hover_w and not self:weapon_open(hover_w) then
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
