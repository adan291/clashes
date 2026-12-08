-- Pantalla del duelo. Llama a las acciones de las reglas y reproduce sus eventos con la cola de
-- src/ui/anim.lua; no calcula reglas. Mientras la cola no se vacía, la entrada se ignora y se
-- dibuja el modelo mostrado de la animación; al vaciarse, el estado real.
--
-- Recibe la partida ya creada (por select.lua o reward.lua) y los eventos de inicio del duelo.
-- Al terminar el duelo pasa a reward.lua (si hay otro duelo) o a final.lua.
local Screens = require("src.ui.screens")
local Duel = require("src.rules.duel")
local Cylinder = require("src.rules.cylinder")
local BulletData = require("src.data.bullets")
local Text = require("src.ui.text")
local Anim = require("src.ui.anim")
local Sfx = require("src.ui.sfx")

local M = {}

local LOG_LINES = 3

local C = {
    bg = { 0.16, 0.10, 0.07 },
    panel = { 0.24, 0.16, 0.11 },
    ink = { 0.96, 0.88, 0.70 },
    dim = { 0.70, 0.60, 0.48 },
    faint = { 0.45, 0.37, 0.30 },
    hp = { 0.80, 0.22, 0.20 },
    hp_bg = { 0.32, 0.12, 0.10 },
    shield = { 0.35, 0.60, 0.95 },
    pointer = { 1.00, 0.85, 0.25 },
    option = { 0.95, 0.40, 0.85 },
    empty = { 0.12, 0.08, 0.06 },
    hidden = { 0.33, 0.29, 0.26 },
    dark = { 0.10, 0.07, 0.05 },
    button = { 0.55, 0.32, 0.14 },
    button_edge = { 0.95, 0.75, 0.40 },
    hit = { 1.00, 0.42, 0.35 },
    ghost = { 0.95, 0.75, 0.55 },
}

-- Color de cada tipo de número flotante.
local FLOAT_COLOR = {
    damage = C.hit, absorbed = C.shield, shield = C.shield,
    status = C.ink, click = C.dim, trait = C.pointer,
}

local SHAKE = { x = 14, y = 9 }

local LAYOUT = {
    player = { box = { 40, 20, 420 }, cx = 250, cy = 405, R = 118, r = 44, letter = "big" },
    rival = { box = { 820, 20, 420 }, cx = 1030, cy = 365, R = 88, r = 34, letter = "mid" },
    center = { x = 480, w = 320 },
    log = { x = 40, y = 612, w = 1200 },
}

local fonts

local function load_fonts()
    if fonts then return end
    fonts = {
        small = love.graphics.newFont(16),
        body = love.graphics.newFont(19),
        mid = love.graphics.newFont(24),
        big = love.graphics.newFont(32),
        title = love.graphics.newFont(40),
        huge = love.graphics.newFont(46),
    }
end

local function color(c, a)
    love.graphics.setColor(c[1], c[2], c[3], a or 1)
end

-- Ciclo de vida ------------------------------------------------------------------------------

function M:enter(run, events, seed)
    load_fonts()
    self.run = run
    self.seed = seed
    self.anim = Anim.new()
    self.anim.on_line = function(line) self.log[#self.log + 1] = line end
    self.anim.on_event = function(ev) Sfx.play(Sfx.cue(ev)) end
    self.last_buttons = {}
    self.log = {}
    if run.duel_index > 1 then
        self.log[1] = "Empieza el duelo contra " .. run.duel.rival.name .. ". Tu salud sigue en " .. run.duel.player.hp .. "."
    end
    self.anim:reset(run.duel)
    self:absorb(events)
end

function M:names()
    return { player = self.run.character.name, rival = self.run.duel.rival.name }
end

-- Encola los eventos; las líneas del registro salen cuando la animación llega a ellas.
function M:absorb(events)
    local lines, starts = Text.describe(events, self:names())
    self.anim:push(events, lines, starts)
end

function M:busy()
    return self.anim:busy()
end

function M:update(dt)
    self.anim:update(dt)
    if not self.anim:busy() then self.anim:sync(self.run.duel) end
end

-- Termina la animación pendiente de golpe (lo usa --keys para llegar a un estado concreto).
function M:skip()
    self.anim:finish()
    self.anim:sync(self.run.duel)
end

-- Acciones -----------------------------------------------------------------------------------

function M:fire()
    local d = self.run.duel
    if not d:can_fire() then return end
    self:absorb(d:player_fire())
    if d.phase == "rival" then self:absorb(d:rival_turn()) end
end

function M:spin()
    local d = self.run.duel
    if d:can_spin() then self:absorb(d:player_spin()) end
end

function M:choose(i)
    local d = self.run.duel
    if d:can_choose_spin() then self:absorb(d:player_choose_spin(i)) end
end

function M:continue()
    local run = self.run
    if not run.duel:is_over() then return end
    run:finish_duel()
    if run.phase == "reward" then
        Screens.switch(require("src.ui.reward"), run, self.seed)
    else
        Screens.switch(require("src.ui.final"), run, self.seed)
    end
end

-- Botones útiles en este momento: { label, key, action, x, y, w, h }.
-- Durante la animación no hay botones: la entrada se ignora (se dibujan los últimos, apagados).
function M:buttons()
    local d = self.run.duel
    local cx, w = LAYOUT.center.x + 10, LAYOUT.center.w - 20
    local list = {}
    if self:busy() then return list end
    local y = 420
    local function add(label, key, action, h)
        list[#list + 1] = { label = label, key = key, action = action, x = cx, y = y, w = w, h = h or 58 }
        y = y + (h or 58) + 14
    end
    if d:can_choose_spin() then
        for i, slot in ipairs(d.spin_options) do
            local b = d.player.cylinder:get(slot)
            add("[" .. i .. "] Recámara " .. slot .. ": " .. Text.bullet_name(b), tostring(i), function() self:choose(i) end)
        end
    elseif d:can_fire() then
        add("[Espacio] Disparar", "space", function() self:fire() end)
        if d:can_spin() then
            local n = d.spins_left
            add("[R] Girar (" .. n .. (n == 1 and " giro" or " giros") .. ")", "r", function() self:spin() end)
        end
    elseif d:is_over() then
        local more = self.run.duel_index < 2 and d.winner == "player"
        add(more and "[Intro] Recompensa" or "[Intro] Ver resultado", "return", function() self:continue() end)
    end
    return list
end

function M:keypressed(key)
    if key == "kpenter" then key = "return" end
    for _, b in ipairs(self:buttons()) do
        if b.key == key then return b.action() end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    for _, b in ipairs(self:buttons()) do
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then return b.action() end
    end
end

-- Dibujo -------------------------------------------------------------------------------------

local function plural(n, one, many)
    return n .. " " .. (n == 1 and one or many)
end

-- f: modelo mostrado de la animación (hp, max_hp, shield, burn_turns, fuses, next_bonus).
local function draw_bars(name, f, L, is_player, a, side)
    local x, y, w = L.box[1], L.box[2], L.box[3]
    color(C.panel)
    love.graphics.rectangle("fill", x, y, w, 168, 8)

    love.graphics.setFont(fonts.mid)
    color(C.ink)
    love.graphics.print(name .. (is_player and " (tú)" or ""), x + 14, y + 8)

    -- Salud: la barra baja rápido y deja detrás un rastro claro que la sigue.
    local bx, by, bw, bh = x + 14, y + 44, w - 28, 36
    color(C.hp_bg)
    love.graphics.rectangle("fill", bx, by, bw, bh, 4)
    local ghost, bar = a.ghost[side], a.bar[side]
    if ghost > bar then
        color(C.ghost)
        love.graphics.rectangle("fill", bx, by, bw * math.min(1, ghost / f.max_hp), bh, 4)
    end
    if bar > 0.05 then
        color(C.hp)
        love.graphics.rectangle("fill", bx, by, bw * math.min(1, bar / f.max_hp), bh, 4)
    end
    love.graphics.setFont(fonts.mid)
    color(C.dark, 0.8) -- sombra: el rastro claro de la barra queda debajo del texto
    love.graphics.printf("Salud " .. f.hp .. " / " .. f.max_hp, bx + 2, by + 6, bw, "center")
    color(C.ink)
    love.graphics.printf("Salud " .. f.hp .. " / " .. f.max_hp, bx, by + 4, bw, "center")

    -- Escudo: un bloque por punto
    local sy = by + bh + 8
    love.graphics.setFont(fonts.body)
    if f.shield > 0 then
        color(C.shield)
        for i = 1, f.shield do
            love.graphics.rectangle("fill", bx + (i - 1) * 30, sy, 26, 22, 3)
        end
        love.graphics.print("Escudo " .. f.shield, bx + f.shield * 30 + 8, sy)
    else
        color(C.faint)
        love.graphics.print("Sin escudo", bx, sy)
    end

    -- Estados
    local st = {}
    if f.burn_turns > 0 then
        st[#st + 1] = "Quemado: " .. BulletData.fuego.burn_damage .. " de daño en " .. plural(f.burn_turns, "turno", "turnos")
    end
    for _, fuse in ipairs(f.fuses) do
        if is_player then
            st[#st + 1] = "Tu Dinamita: " .. fuse.damage .. " al rival en " .. plural(fuse.turns, "turno tuyo", "turnos tuyos")
        else
            st[#st + 1] = "Su Dinamita: " .. fuse.damage .. " a ti en " .. plural(fuse.turns, "turno suyo", "turnos suyos")
        end
    end
    if f.next_bonus > 0 then
        st[#st + 1] = "Siguiente disparo +" .. f.next_bonus
    end
    love.graphics.setFont(fonts.small)
    color(C.ink)
    love.graphics.printf(table.concat(st, "   "), bx, sy + 30, bw, "left")

    -- Destello rojo al recibir daño
    if a.flash[side] > 0 then
        love.graphics.setColor(C.hit[1], C.hit[2], C.hit[3], 0.45 * a.flash[side])
        love.graphics.rectangle("fill", x, y, w, 168, 8)
    end
end

-- rot: posición del tambor en recámaras (decimal mientras gira).
local function chamber_pos(L, slot, rot)
    local a = -math.pi / 2 + (slot - rot) * 2 * math.pi / Cylinder.SIZE
    return L.cx + math.cos(a) * L.R, L.cy + math.sin(a) * L.R, a
end

-- marks[slot] = { ring = color, width, badge = texto }
local function draw_cylinder(f, L, rot, visible, marks, show_x2, muzzle)
    local cyl = f.cylinder
    color(C.panel)
    love.graphics.circle("fill", L.cx, L.cy, L.R + L.r + 14)
    color(C.dark)
    love.graphics.circle("fill", L.cx, L.cy, L.R - L.r - 6)

    -- visible = true: todas las recámaras a la vista (tu tambor, D-015); si no, lista de { slot }.
    local seen = {}
    if visible == true then
        for slot = 1, Cylinder.SIZE do seen[slot] = true end
    else
        for _, v in ipairs(visible) do seen[v.slot] = true end
    end

    for slot = 1, Cylinder.SIZE do
        local x, y, a = chamber_pos(L, slot, rot)
        local bullet = cyl:get(slot)
        if not seen[slot] then
            color(C.hidden)
            love.graphics.circle("fill", x, y, L.r)
            love.graphics.setFont(fonts[L.letter])
            color(C.dark)
            love.graphics.printf("?", x - L.r, y - fonts[L.letter]:getHeight() / 2, L.r * 2, "center")
        elseif bullet then
            color(BulletData[bullet].color)
            love.graphics.circle("fill", x, y, L.r)
            love.graphics.setFont(fonts[L.letter])
            color(C.dark)
            love.graphics.printf(BulletData[bullet].letter, x - L.r, y - fonts[L.letter]:getHeight() / 2, L.r * 2, "center")
        else
            color(C.empty)
            love.graphics.circle("fill", x, y, L.r)
            color(C.faint)
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", x, y, L.r)
            love.graphics.setFont(fonts.small)
            love.graphics.printf("vacía", x - L.r, y - fonts.small:getHeight() / 2, L.r * 2, "center")
        end

        local m = marks[slot]
        if m then
            color(m.ring)
            love.graphics.setLineWidth(m.width)
            love.graphics.circle("line", x, y, L.r + m.width / 2 + 2)
        end

        -- Número de recámara en la parte baja de la propia recámara: el centro del tambor queda
        -- libre para el nombre de la bala y los números flotantes.
        love.graphics.setFont(fonts.small)
        color(C.dark, 0.75)
        love.graphics.printf(tostring(slot), x - 12, y + L.r - fonts.small:getHeight() - 2, 24, "center")

        if show_x2 and slot == 1 then
            color(C.pointer)
            love.graphics.circle("fill", x + L.r * 0.75, y - L.r * 0.75, 15)
            color(C.dark)
            love.graphics.printf("x2", x + L.r * 0.75 - 15, y - L.r * 0.75 - 9, 30, "center")
        end
        if m and m.badge then
            color(m.ring)
            love.graphics.circle("fill", x - L.r * 0.8, y - L.r * 0.8, 15)
            color(C.dark)
            love.graphics.setFont(fonts.body)
            love.graphics.printf(m.badge, x - L.r * 0.8 - 15, y - L.r * 0.8 - 11, 30, "center")
        end
    end
    love.graphics.setLineWidth(1)

    -- Puntero fijo arriba: marca la recámara que dispara
    local top = L.cy - L.R - L.r - 10
    color(C.pointer)
    love.graphics.polygon("fill", L.cx - 16, top - 22, L.cx + 16, top - 22, L.cx, top)

    -- Fogonazo en la recámara de arriba al disparar
    if muzzle > 0 then
        love.graphics.setColor(1, 0.95, 0.7, muzzle)
        love.graphics.setLineWidth(6)
        love.graphics.circle("line", L.cx, L.cy - L.R, L.r + 8 + (1 - muzzle) * 34)
        love.graphics.setColor(1, 0.95, 0.7, muzzle * 0.5)
        love.graphics.circle("fill", L.cx, L.cy - L.R, L.r)
        love.graphics.setLineWidth(1)
    end
end

-- Números y textos flotantes: el nombre de la bala sobre el centro del tambor de quien dispara;
-- el resto sobre la barra de salud de quien lo recibe, subiendo y apagándose.
local function draw_floaters(a)
    for _, f in ipairs(a.floaters) do
        local L = LAYOUT[f.side]
        local fade = math.min(1, (f.life - f.age) / 0.3)
        if f.kind == "name" then
            local pop = f.age < 0.15 and (1.5 - f.age / 0.15 * 0.5) or 1
            local font = fonts.title
            local tw = font:getWidth(f.text) + 28
            local th = font:getHeight() + 8
            love.graphics.push()
            love.graphics.translate(L.cx, L.cy)
            love.graphics.scale(pop)
            love.graphics.setColor(C.dark[1], C.dark[2], C.dark[3], 0.85 * fade)
            love.graphics.rectangle("fill", -tw / 2, -th / 2, tw, th, 8)
            local c = f.bullet and BulletData[f.bullet].color or C.dim
            love.graphics.setColor(c[1], c[2], c[3], fade)
            love.graphics.setLineWidth(3)
            love.graphics.rectangle("line", -tw / 2, -th / 2, tw, th, 8)
            love.graphics.setLineWidth(1)
            love.graphics.setFont(font)
            love.graphics.printf(f.text, -tw / 2, -font:getHeight() / 2, tw, "center")
            love.graphics.pop()
        else
            local font = (f.kind == "damage") and fonts.huge or fonts.mid
            local rise = 46 * (1 - (1 - math.min(1, f.age / 0.6)) ^ 2)
            -- En el centro del tambor de ese lado; si allí está el nombre de la bala, debajo.
            local base = f.under_name and (L.cy + 64) or L.cy
            local x = L.cx
            local y = base + f.stack * 52 - rise
            local pop = (f.kind == "damage" and f.age < 0.12) and (1.6 - f.age / 0.12 * 0.6) or 1
            local c = FLOAT_COLOR[f.kind] or C.ink
            love.graphics.push()
            love.graphics.translate(x, y)
            love.graphics.scale(pop)
            love.graphics.setFont(font)
            love.graphics.setColor(0, 0, 0, 0.7 * fade)
            love.graphics.printf(f.text, -200 + 2, -font:getHeight() / 2 + 2, 400, "center")
            love.graphics.setColor(c[1], c[2], c[3], fade)
            love.graphics.printf(f.text, -200, -font:getHeight() / 2, 400, "center")
            love.graphics.pop()
        end
    end
end

-- Recámaras visibles a partir del puntero mostrado: { slot, bullet }.
local function visible_from(cyl, pointer, count)
    local list = {}
    for n = 0, count - 1 do
        local slot = (pointer - 1 + n) % Cylinder.SIZE + 1
        list[#list + 1] = { slot = slot, bullet = cyl:get(slot) }
    end
    return list
end

-- Bala como fila de texto: chip de color con letra, nombre y efecto.
local function bullet_row(x, y, w, label, bullet, font)
    font = font or fonts.body
    love.graphics.setFont(font)
    color(C.dim)
    love.graphics.print(label, x, y)
    local lx = x + font:getWidth(label) + 8
    local chip = 24
    if bullet then
        color(BulletData[bullet].color)
        love.graphics.rectangle("fill", lx, y, chip, chip, 4)
        color(C.dark)
        love.graphics.setFont(fonts.small)
        love.graphics.printf(BulletData[bullet].letter, lx, y + 3, chip, "center")
    else
        color(C.faint)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", lx, y, chip, chip, 4)
        love.graphics.setLineWidth(1)
    end
    love.graphics.setFont(font)
    color(C.ink)
    local tx = lx + chip + 8
    local text = Text.bullet_name(bullet) .. ": " .. Text.bullet_desc(bullet)
    love.graphics.printf(text, tx, y, w - (tx - x), "left")
    local _, lines = font:getWrap(text, w - (tx - x))
    return y + math.max(chip, #lines * font:getHeight()) -- y de la fila siguiente
end

local function draw_button(b, enabled)
    color(C.button, enabled and 1 or 0.35)
    love.graphics.rectangle("fill", b.x, b.y, b.w, b.h, 8)
    color(C.button_edge, enabled and 1 or 0.3)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", b.x, b.y, b.w, b.h, 8)
    love.graphics.setLineWidth(1)
    love.graphics.setFont(fonts.mid)
    color(C.ink, enabled and 1 or 0.35)
    love.graphics.printf(b.label, b.x, b.y + (b.h - fonts.mid:getHeight()) / 2, b.w, "center")
end

function M:draw()
    local run, d, a = self.run, self.run.duel, self.anim
    local busy = a:busy()
    local choosing = not busy and d:can_choose_spin()
    local over = not busy and d:is_over()
    love.graphics.clear(C.bg[1], C.bg[2], C.bg[3])

    love.graphics.push()
    love.graphics.translate(a:shake(SHAKE.x, SHAKE.y))

    -- Recámaras visibles y marcas del tambor del jugador. Mientras gira, todas ocultas.
    local pmarks = {}
    local pvis = {}
    if choosing then
        for i, slot in ipairs(d.spin_options) do
            pmarks[slot] = { ring = C.option, width = 6, badge = tostring(i) }
        end
        -- En la elección se ven las opciones (y las dos siguientes a cada una), no el puntero viejo.
        for _, slot in ipairs(d.spin_options) do
            for n = 0, 2 do pvis[#pvis + 1] = { slot = (slot - 1 + n) % Cylinder.SIZE + 1 } end
        end
    elseif not a.spinning.player then
        pvis = visible_from(d.player.cylinder, a:view_pointer("player"), Duel.VISIBLE.player)
        for n, v in ipairs(pvis) do
            pmarks[v.slot] = { ring = n == 1 and C.pointer or C.dim, width = n == 1 and 6 or 2 }
        end
    end
    local rvis, rmarks = {}, {}
    if not a.spinning.rival then
        rvis = visible_from(d.rival.cylinder, a:view_pointer("rival"), Duel.VISIBLE.rival)
        rmarks[rvis[1].slot] = { ring = C.pointer, width = 5 }
    end

    draw_bars(d.player.name, a.shown.player, LAYOUT.player, true, a, "player")
    draw_bars(d.rival.name, a.shown.rival, LAYOUT.rival, false, a, "rival")
    -- Tu tambor se ve entero salvo mientras gira; las 3 próximas llevan anillo (D-015).
    local pall = a.spinning.player and pvis or true
    draw_cylinder(d.player, LAYOUT.player, a.rot.player, pall, pmarks, d.player.trait == "double_first_slot", a.muzzle.player)
    draw_cylinder(d.rival, LAYOUT.rival, a.rot.rival, rvis, rmarks, false, a.muzzle.rival)

    -- Columna central
    local cx, cw = LAYOUT.center.x, LAYOUT.center.w
    love.graphics.setFont(fonts.body)
    color(C.dim)
    love.graphics.printf("Duelo " .. run.duel_index .. " de 2", cx, 26, cw, "center")
    love.graphics.setFont(fonts.small)
    love.graphics.printf(run.character.trait_text, cx, 54, cw, "center")

    local headline, sub
    local winner = a.winner or (over and d.winner)
    if winner then
        headline = winner == "player" and "HAS GANADO" or "HAS PERDIDO"
        if winner == "player" and run.duel_index < 2 then
            sub = "Recuperarás " .. require("src.data.run").heal_between_duels .. " de salud para el siguiente duelo."
        end
    elseif choosing then
        headline = "ELIGE EL GIRO"
        sub = "Pulsa 1 o 2: el tambor se coloca en esa recámara."
    elseif busy and a.actor == "rival" then
        headline = "TURNO RIVAL"
        sub = d.rival.name .. " dispara."
    elseif busy then
        headline = "DISPARAS"
        sub = " "
    else
        headline = "TU TURNO"
        sub = busy and " " or "Dispara la recámara marcada o gira el tambor."
    end
    love.graphics.setFont(fonts.title)
    color(winner and C.pointer or (headline == "TURNO RIVAL" and C.hit or C.ink))
    love.graphics.printf(headline, cx, 104, cw, "center")
    if sub then
        love.graphics.setFont(fonts.small)
        color(C.dim)
        love.graphics.printf(sub, cx, 156, cw, "center")
    end

    -- Tus próximas balas (o las opciones del Tahúr)
    local ly = 214
    if choosing then
        for i, slot in ipairs(d.spin_options) do
            ly = bullet_row(cx, ly, cw, "Opción " .. i .. ":", d.player.cylinder:get(slot), fonts.body) + 24
        end
    elseif a.spinning.player then
        love.graphics.setFont(fonts.mid)
        color(C.dim)
        love.graphics.printf("El tambor gira...", cx, ly + 20, cw, "center")
    elseif not winner then
        local labels = { "Ahora:", "Luego:", "Después:" }
        for n, v in ipairs(pvis) do
            ly = bullet_row(cx, ly, cw, labels[n] or "", v.bullet, n == 1 and fonts.body or fonts.small) + 18
        end
    end

    -- Botones: durante la animación, los últimos apagados (no responden).
    if busy then
        for _, b in ipairs(self.last_buttons) do draw_button(b, false) end
    else
        self.last_buttons = self:buttons()
        for _, b in ipairs(self.last_buttons) do draw_button(b, true) end
        if d:can_fire() and not d:can_spin() then
            love.graphics.setFont(fonts.small)
            color(C.faint)
            love.graphics.printf("No quedan giros en este duelo.", cx, 500, cw, "center")
        end
    end

    -- Intención del rival
    if #rvis > 0 then
        local rL = LAYOUT.rival
        local ry = rL.cy + rL.R + rL.r + 26
        ry = bullet_row(rL.box[1], ry, rL.box[3], "Intención:", rvis[1].bullet, fonts.body) + 8
        bullet_row(rL.box[1], ry, rL.box[3], "Después:", rvis[2].bullet, fonts.small)
    end

    -- Registro
    local L = LAYOUT.log
    color(C.panel)
    love.graphics.rectangle("fill", L.x, L.y, L.w, 96, 8)
    local first = math.max(1, #self.log - LOG_LINES + 1)
    local y = L.y + 8
    for i = first, #self.log do
        love.graphics.setFont(fonts.body)
        if i == #self.log then color(C.ink) else color(C.dim) end
        love.graphics.print(self.log[i], L.x + 14, y)
        y = y + 27
    end
    if #self.log == 0 then
        love.graphics.setFont(fonts.body)
        color(C.faint)
        love.graphics.print("Aquí aparecerá lo que pase en cada disparo.", L.x + 14, y)
    end

    draw_floaters(a)
    love.graphics.pop()
    love.graphics.setColor(1, 1, 1, 1)
end

return M