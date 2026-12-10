-- Pantalla final de la partida en el lienzo de 640x360: sello de resultado, rival que te ganó,
-- racha, mejor racha (o "nueva mejor"), mejor bala de la partida, tu tambor y "Otra partida"
-- (Espacio, Intro o clic).
local Screens = require("src.ui.screens")
local Style = require("src.ui.style")
local Canvas = require("src.ui.canvas")
local Fonts = require("src.ui.fonts")
local Text = require("src.ui.text")
local Opponents = require("src.rules.opponents")
local Sfx = require("src.ui.sfx")
local Sprites = require("src.ui.sprites")
local Save = require("src.save")
local Stats = require("src.rules.stats")
local Daily = require("src.rules.daily")
local Unlocks = require("src.rules.unlocks")
local Weapons = require("src.data.weapons")
local Cosmetics = require("src.data.cosmetics")

local M = {}

-- La racha siempre termina en derrota (ver summary): remate de derrota.
M.music_key = "lose"

M.BUTTON = { x = 220, y = 294, w = 200, h = 22 }

-- Al entrar guarda la racha si es la mejor de ese personaje (src/save.lua, R6.1) y recuerda la
-- mejor anterior para decir si es nueva.
function M:enter(run, seed)
    self.run = run
    self.seed = seed
    self.mx, self.my = nil, nil
    local id = run.character.id
    local progress = Save.load_progress()
    self.prev_best = progress.best[id]
    -- La práctica no cuenta: ni mejor racha, ni números, ni desbloqueos (Spec 007 R3.4).
    if run.records == false then
        self.new_best = false
        self.unlocked = nil
        self.best = self.prev_best or 0
        return
    end
    -- Racha PvP (Spec 007 R4.7, D-077): su mejor marca va aparte; no toca la mejor racha del
    -- personaje, ni la pizarra, ni los desbloqueos.
    if run.mode == "pvp" then
        self.prev_best = progress.pvp_best
        self.new_best = M.save_pvp_best(run.streak)
        self.unlocked = nil
        self.best = self.new_best and run.streak or (self.prev_best or 0)
        return
    end
    -- Mejor racha, desbloqueos, números y desafío del día en un solo guardado (Spec 006 R4.3,
    -- R3.6; Spec 007 R3.2, R3.3).
    local res = Unlocks.check(progress, { character = id, streak = run.streak })
    self.new_best = run.streak > 0 and run.streak > (self.prev_best or 0)
    self.unlocked = { cosmetics = res.cosmetics, weapons = res.weapons }
    progress.best = res.best
    for _, c in ipairs(res.cosmetics) do progress.unlocked[c] = true end
    if run.mode == "pve" or run.mode == "daily" then
        progress.stats = Stats.record(progress.stats, M.game_of(run))
    end
    if run.mode == "daily" then
        progress.daily = Daily.finish(progress.daily, run.seed, run.streak) or progress.daily
    end
    if not Save.save_progress(progress) then self.new_best = false end
    self.best = self.new_best and run.streak or (self.prev_best or 0)
end

-- Guarda la racha PvP si supera la mejor guardada (también al dejar la racha en La Horca).
-- true si es nueva mejor y se guardó.
function M.save_pvp_best(streak)
    local progress = Save.load_progress()
    if streak <= 0 or streak <= (progress.pvp_best or 0) then return false end
    progress.pvp_best = streak
    return Save.save_progress(progress) and true or false
end

-- La partida terminada tal como la suma Stats.record.
function M.game_of(run)
    return { character = run.character.id, weapon = run.weapon_id, streak = run.streak,
        bosses = run.bosses_beaten, lost_to = run.result == "lost" and run.rival_id or nil,
        damage = run.damage_by_bullet }
end

-- Aviso de lo desbloqueado en esta partida (nil si nada): una línea con los nombres.
function M:unlock_line()
    local u, names = self.unlocked, {}
    if not u then return nil end
    for _, id in ipairs(u.weapons) do names[#names + 1] = Weapons[id].name .. " (arma)" end
    for _, id in ipairs(u.cosmetics) do names[#names + 1] = Cosmetics.by_id[id].name end
    if #names == 0 then return nil end
    local where = #u.cosmetics > 0 and "Equípalo en la selección con [A] Aspectos."
        or "Elígela en la selección."
    return "DESBLOQUEADO: " .. table.concat(names, ", ") .. ". " .. where
end

local function duels(n)
    return n == 1 and "1 duelo ganado" or (n .. " duelos ganados")
end

-- Texto del resultado, sin dibujar (se prueba en tests/test_final.lua y test_flow.lua).
-- La racha no tiene fin fijo: la partida siempre termina en derrota (Spec 004 R1.1).
function M:summary()
    local run = self.run
    local rival = Opponents.run_name(run)
    -- La práctica (Spec 007 R3.4) es un duelo suelto: también se puede ganar.
    if run.mode == "practice" and run.result == "won" then
        return "HAS GANADO", "Has vencido a " .. rival .. " en la práctica."
    end
    return "HAS PERDIDO", rival .. " te ha ganado en el duelo " .. run:duel_number() .. "."
end

-- Líneas de la racha y de la mejor bala (R8.1). Devuelve streak_line, best_line, bullet_line y
-- la bala (id o nil) para su icono.
function M:stats_lines()
    local run = self.run
    local streak = "Racha: " .. duels(run.streak) .. "."
    local best
    if run.mode == "pvp" then
        best = self.new_best and "NUEVA MEJOR RACHA PvP." or ("Mejor racha PvP: " .. duels(self.best) .. ".")
    elseif self.new_best then
        best = "NUEVA MEJOR RACHA de " .. run.character.name .. "."
    else
        best = "Mejor racha de " .. run.character.name .. ": " .. duels(self.best) .. "."
    end
    local id, amount = Stats.best_bullet(run.damage_by_bullet or Stats.new())
    local bullet = id and ("Mejor bala: " .. Text.bullet_name(id) .. ", " .. amount .. " de daño en la partida.")
        or "Mejor bala: ninguna hizo daño."
    return streak, best, bullet, id
end

function M:buttons()
    local B = M.BUTTON
    local y = self:unlock_line() and B.y + 12 or B.y -- con aviso de desbloqueo, un poco más abajo
    local label = M.AGAIN[self.run.mode] or M.AGAIN.pve
    return { { key = "space", label = label, x = B.x, y = y, w = B.w, h = B.h } }
end

M.AGAIN = { pve = "[Espacio] Otra partida", pvp = "[Espacio] Volver a La Horca",
    practice = "[Espacio] Otra práctica", daily = "[Espacio] Volver al Polvorín" }

-- Otra partida en el mismo modo (Spec 007 R3.1); el desafío del día vuelve al Polvorín.
function M:again()
    Sfx.play("ui")
    local mode = self.run.mode or "pve"
    if mode == "daily" then
        return Screens.switch(require("src.ui.polvorin_view"), self.seed + 1)
    end
    if mode == "pvp" then -- la derrota reinicia la racha PvP: se vuelve a la sala sin partida
        return Screens.switch(require("src.ui.horca_view"), self.seed + 1)
    end
    Screens.switch(require("src.ui.select"), self.seed + 1, nil, mode ~= "pve" and mode or nil)
end

-- Esc en el final: la partida ya está guardada, así que sale como el botón (Spec 008 R7.3).
M.ESC_LINE = "Esc hace lo mismo que el botón"
function M:escape() self:again() end

function M:keypressed(key)
    if key == "space" or key == "return" or key == "kpenter" then self:again() end
end

function M:pointer_down(x, y)
    if Style.inside(self:buttons()[1], x, y) then self:again() end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(Style.to_canvas(x, y))
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local run = self.run
    local headline, detail = self:summary()
    Style.poster()

    -- Sello: Silkscreen x4 si cabe, si no x3.
    local font = F.banner:getWidth(headline) + 16 <= 600 and F.banner or F.title
    local y = Style.stamp(headline, 20, 600, 28, font, "tinta")
    love.graphics.setFont(F.body)
    Style.color("tinta")
    local n = Style.wrap(detail, 60, y + 12, 520, "center")

    -- Racha, mejor racha y mejor bala (R8.1)
    local streak, best, bullet_line, bullet_id = self:stats_lines()
    local sy = y + 12 + n * Style.LINE + 6
    love.graphics.setFont(F.name)
    Style.color("tinta")
    love.graphics.printf(streak, 0, sy, Canvas.W, "center")
    love.graphics.setFont(F.body)
    Style.color(self.new_best and "sello" or "tinta_suave")
    love.graphics.printf(best, 0, sy + 18, Canvas.W, "center")
    Style.color("tinta")
    local bw = F.body:getWidth(bullet_line)
    local bx = math.floor((Canvas.W - bw) / 2)
    if bullet_id then
        Sprites.draw("icon_" .. Sprites.ICON_OF[bullet_id], bx - 13, sy + 36, 1)
    end
    Style.color("tinta") -- Sprites.draw deja el color en blanco
    love.graphics.print(bullet_line, bx, sy + 34)

    -- Tu tambor al final
    local ty = sy + 56
    Style.color("tinta_suave")
    love.graphics.printf("Tu tambor al final de la partida", 0, ty, Canvas.W, "center")
    local cy = ty + 16
    -- Separación de 92: con 71 las etiquetas se tocaban ("1. Dinamita2. Dinamita", M1).
    for slot = 1, 6 do
        local x = 62 + (slot - 1) * 92
        local bullet = run.bullets[slot] or nil
        Style.chamber(x, cy, 3, bullet)
        Style.color("tinta_suave")
        love.graphics.printf(slot .. ". " .. Text.bullet_name(bullet), x - 17, cy + 60, 91, "center")
    end
    Style.color("tinta_suave")
    love.graphics.printf("Cartuchera: " .. run.bandolier:size() .. " balas.", 0, cy + 76, Canvas.W, "center")

    -- Aviso de desbloqueo (Spec 006 R4.3): recuadro de sello entre el tambor y el botón.
    local unlock = self:unlock_line()
    if unlock then
        local _, lines = F.body:getWrap(unlock, 560)
        local box = { x = 30, y = cy + 90, w = 580, h = #lines * Style.LINE + 6 }
        Style.card(box, "sello", 2)
        love.graphics.setFont(F.body)
        Style.color("sello")
        Style.wrap(unlock, box.x + 10, box.y + 2, box.w - 20, "center")
    end

    local b = self:buttons()[1]
    Style.button(b, F.body, Style.inside(b, self.mx, self.my))
    Style.color("tinta_suave")
    love.graphics.printf(M.ESC_LINE, 0, b.y + (unlock and 25 or 32), Canvas.W, "center")

    Style.color("blanco")
    Canvas.finish()
end

return M
