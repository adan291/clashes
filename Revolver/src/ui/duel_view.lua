-- Pantalla del duelo. Llama a las acciones de las reglas y reproduce sus eventos con la cola de
-- src/ui/anim.lua; no calcula reglas. Mientras la cola no se vacía, la entrada se ignora y se
-- dibuja el modelo mostrado de la animación; al vaciarse, el estado real.
--
-- Recibe la partida ya creada (por load_view.lua) y los eventos de inicio del duelo. Al terminar
-- el duelo pasa a event_view.lua (si sale evento), a reward.lua o a final.lua.
--
-- Se dibuja en el lienzo de 640x360 (src/ui/canvas.lua) con la paleta de src/data/palette.lua,
-- los sprites de src/ui/sprites.lua y las fuentes de src/ui/fonts.lua. Los botones y el ratón
-- trabajan en coordenadas del lienzo.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Palette = require("src.data.palette")
local Sprites = require("src.ui.sprites")
local Fonts = require("src.ui.fonts")
local Duel = require("src.rules.duel")
local Preview = require("src.rules.preview")
local BulletData = require("src.data.bullets")
local Rivals = require("src.data.rivals")
local Text = require("src.ui.text")
local Anim = require("src.ui.anim")
local Sfx = require("src.ui.sfx")

local M = {}

M.FORCED_TEXT = "SIN BALAS: RECARGA"

local LOG_LINES = 3
local LINE = 12          -- separación entre líneas de Monogram
local S = 2              -- escala del tambor (81x81 -> 162x162)
local DRUM_C = (Sprites.DRUM.size - 1) / 2
local DRUM_HALF = Sprites.DRUM.size * S / 2

-- Disposición en píxeles del lienzo.
M.L = {
    -- count: contador "Balas: N de M" bajo el tambor; rows: filas de balas debajo.
    player = { head = { x = 16, y = 14, w = 300 }, drum = { x = 16, y = 100 }, count = { y = 260 }, rows = { x = 16, y = 272, w = 300 } },
    rival = { head = { x = 324, y = 14, w = 300 }, drum = { x = 462, y = 100 }, count = { y = 260 }, rows = { x = 324, y = 272, w = 300 } },
    center = { x = 186, w = 272 },
    button = { x = 202, y = 212, w = 240, h = 20, gap = 6 },
    button3 = { y = 194, h = 18, gap = 4 }, -- tres botones: hasta y = 256, sobre las filas
    log = { x = 16, y = 309, w = 608, h = 39 },
}

local SHAKE = { x = 7, y = 4 }

-- Color de cada tipo de texto flotante (nombres de la paleta).
local FLOAT_COLOR = {
    damage = "sello", absorbed = "acero_osc", shield = "acero_osc",
    status = "tinta", click = "tinta_suave", trait = "sello", heal = "cura",
}

-- Ciclo de vida ------------------------------------------------------------------------------

function M:enter(run, events, seed)
    self.run = run
    self.seed = seed
    self.anim = Anim.new()
    self.anim.on_line = function(line) self.log[#self.log + 1] = line end
    self.anim.on_event = function(ev) Sfx.play(Sfx.cue(ev)) end
    self.anim.on_spin = function(kind) Sfx.play(Sfx.spin_cue(kind)) end
    self.last_buttons = {}
    self.log = {}
    self.mx, self.my = nil, nil
    if run.streak > 0 then
        self.log[1] = "Empieza el duelo contra " .. run.duel.rival.name .. ". Tu salud sigue en " .. run.duel.player.hp .. "."
    end
    self.anim:reset(run.duel)
    self:absorb(events)
end

function M:names()
    return { player = self.run.character.name, rival = self.run.duel.rival.name }
end

-- Intención del rival que se muestra (R3.4): con Tormenta, una sola entrada { intent = "hidden" }
-- en lugar de la lista de Duel:visible; las reglas no cambian. Sin love.*: se prueba.
function M.shown_rival(duel, list)
    if duel:hides_intent() then return { { intent = "hidden" } } end
    return list
end

-- Columna central sobre el titular (R1.3, R3.3): head = "Duelo N. Racha M."; condition (frase
-- corta con nombre) e icon, o nil sin condición.
function M.center_info(run)
    local c = run.duel and run.duel.condition
    return {
        head = "Duelo " .. run:duel_number() .. ". " .. Text.streak(run.streak) .. ".",
        condition = c and (Text.condition_name(c) .. ": " .. Text.condition_short(c) .. ".") or nil,
        icon = c and Sprites.CONDITION_ICON[c] or nil,
    }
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

-- Recargar (Spec 003 R10.5): abre la pantalla de carga en modo recarga encima del duelo. Esta
-- pantalla sigue en la pila con su cola de animación, registro y modelo mostrado; al cerrar la
-- carga, after_reload anima la recarga y el giro de ruleta.
function M:reload()
    local d = self.run.duel
    if not d:can_reload() then return end
    local lo = d:player_reload_start()
    Sfx.play("ui")
    Screens.push(require("src.ui.load_view"), self.run, self.seed, {
        load = lo,
        on_close = function(events) self:after_reload(events) end,
    })
end

-- Eventos de player_reload_close: recarga y giro; después juega el rival, salvo La Viuda en
-- recarga obligatoria (sigue en "player") o El Tahúr eligiendo el giro ("choose").
function M:after_reload(events)
    local d = self.run.duel
    self:absorb(events)
    if d.phase == "rival" then self:absorb(d:rival_turn()) end
end

function M:choose(i)
    local d = self.run.duel
    if not d:can_choose_spin() then return end
    self:absorb(d:player_choose_spin(i))
    -- tras el giro elegido de una recarga, el turno pasa al rival
    if d.phase == "rival" then self:absorb(d:rival_turn()) end
end

function M:continue()
    local run = self.run
    if not run.duel:is_over() then return end
    Sfx.play("ui")
    run:finish_duel()
    if run.phase == "event" then
        Screens.switch(require("src.ui.event_view"), run, self.seed)
    elseif run.phase == "reward" then
        Screens.switch(require("src.ui.reward"), run, self.seed)
    else
        Screens.switch(require("src.ui.final"), run, self.seed)
    end
end

-- Botones útiles en este momento: { label, key, action, x, y, w, h } en coordenadas del lienzo.
-- Durante la animación no hay botones: la entrada se ignora (se dibujan los últimos, apagados).
function M:buttons()
    local d = self.run.duel
    local B = M.L.button
    local list = {}
    if self:busy() then return list end
    local y = B.y
    local function add(label, key, action)
        list[#list + 1] = { label = label, key = key, action = action, x = B.x, y = y, w = B.w, h = B.h }
        y = y + B.h + B.gap
    end
    if d:can_choose_spin() then
        local cyl = d.player.cylinder
        for i, slot in ipairs(d.spin_options) do
            local name = cyl:is_spent(slot) and "gastada" or Text.bullet_name(cyl:get(slot))
            add("[" .. i .. "] Recámara " .. slot .. ": " .. name, tostring(i), function() self:choose(i) end)
        end
    elseif d.phase == "player" then
        if d:can_fire() then
            add("[Espacio] Disparar", "space", function() self:fire() end)
        end
        if d:can_spin() then
            local n = d.spins_left
            add("[G] Girar (" .. n .. (n == 1 and " giro" or " giros") .. ")", "g", function() self:spin() end)
        end
        -- La Viuda no tiene recarga voluntaria: el botón solo sale cuando es obligatoria (R7.1).
        if d:can_reload() then
            local keeps = d.player.trait == "free_forced_reload"
            add(keeps and "[R] Recargar (sigue tu turno)" or "[R] Recargar (pierdes el turno)", "r", function() self:reload() end)
        end
    elseif d:is_over() then
        local more = d.winner == "player" -- la racha sigue tras cada victoria
        add(more and "[Intro] Recompensa" or "[Intro] Ver resultado", "return", function() self:continue() end)
    end
    -- Con tres botones (Disparar, Girar y Recargar) se compactan para no tapar las filas de balas.
    if #list > 2 then
        local C3 = M.L.button3
        for i, b in ipairs(list) do
            b.y = C3.y + (i - 1) * (C3.h + C3.gap)
            b.h = C3.h
        end
    end
    return list
end

local function on(b, x, y)
    return x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h
end

function M:keypressed(key)
    if key == "kpenter" then key = "return" end
    for _, b in ipairs(self:buttons()) do
        if b.key == key then return b.action() end
    end
end

-- Clic en coordenadas del lienzo.
function M:pointer_down(x, y)
    self.mx, self.my = x, y
    for _, b in ipairs(self:buttons()) do
        if on(b, x, y) then return b.action() end
    end
end

-- Ventana -> lienzo. Sin gráficos (pruebas) se supone la ventana de 1280x720.
local function to_canvas(x, y)
    local w, h = 1280, 720
    if love.graphics then w, h = love.graphics.getDimensions() end
    return Canvas.to_canvas(x, y, w, h)
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local cx, cy = to_canvas(x, y)
    self:pointer_down(cx, cy)
end

function M:mousemoved(x, y)
    self.mx, self.my = to_canvas(x, y)
end

-- Dibujo -------------------------------------------------------------------------------------

local F -- fuentes, al dibujar

local function color(name, a)
    local c = Palette[name]
    love.graphics.setColor(c[1], c[2], c[3], a or 1)
end

-- Sprite con transparencia (Sprites.draw siempre dibuja opaco).
local function sprite(name, x, y, s, tint, alpha)
    local c = tint or Palette.blanco
    love.graphics.setColor(c[1], c[2], c[3], alpha or 1)
    love.graphics.draw(Sprites.get(name), math.floor(x), math.floor(y), 0, s or 1, s or 1)
end

local function number(text, x, y, s, tint, alpha)
    for i = 1, #text do sprite("digit_" .. text:sub(i, i), x + (i - 1) * 4 * s, y, s, tint, alpha) end
end

local function number_width(text, s)
    return #text * 4 * s - s
end

-- Texto con salto de línea a mano (LINE entre líneas). Devuelve el número de líneas.
local function wrap(text, x, y, w, align)
    local font = love.graphics.getFont()
    local _, lines = font:getWrap(text, w)
    for i, line in ipairs(lines) do
        love.graphics.printf(line, x, y + (i - 1) * LINE, w, align or "left")
    end
    return #lines
end

local function plural(n, one, many)
    return n .. " " .. (n == 1 and one or many)
end

-- Centro de la recámara `slot` con el tambor en la posición `rot` (decimal mientras gira).
-- n: recámaras del tambor (capacidad del arma). El sprite del tambor solo dibuja 6.
local function chamber_center(D, slot, rot, n)
    local k = slot - rot
    local ox, oy
    if k == math.floor(k) then
        ox, oy = Sprites.chamber_offset(k % n + 1)
    else
        local a = -math.pi / 2 + k * 2 * math.pi / n
        ox, oy = Sprites.DRUM.chamber_r * math.cos(a), Sprites.DRUM.chamber_r * math.sin(a)
    end
    return D.x + (DRUM_C + ox) * S + S / 2, D.y + (DRUM_C + oy) * S + S / 2
end

-- Cabecera de un lado: nombre, barra de salud, escudo y estados.
-- f: modelo mostrado de la animación (hp, max_hp, shield, burn_turns, fuses, next_bonus).
local function draw_head(name, f, H, is_player, a, side)
    local x, y, w = H.x, H.y, H.w
    love.graphics.setFont(F.name)
    color(is_player and "tinta" or "sello")
    love.graphics.print(name .. (is_player and " (tú)" or ""), x, y)

    -- Salud: la barra baja rápido y deja detrás un rastro claro que la sigue.
    local by, bh = y + 18, 16
    color("sombra")
    love.graphics.rectangle("fill", x + 2, by + 2, w, bh)
    color("tinta")
    love.graphics.rectangle("fill", x, by, w, bh)
    local ghost, bar = a.ghost[side], a.bar[side]
    local inner = w - 2
    if ghost > bar then
        color("sello_claro")
        love.graphics.rectangle("fill", x + 1, by + 1, math.floor(inner * math.min(1, ghost / f.max_hp)), bh - 2)
    end
    if bar > 0.05 then
        color("sello")
        love.graphics.rectangle("fill", x + 1, by + 1, math.max(1, math.floor(inner * math.min(1, bar / f.max_hp))), bh - 2)
    end
    love.graphics.setFont(F.body)
    local hp = "Salud " .. f.hp .. " / " .. f.max_hp
    color("sombra")
    love.graphics.printf(hp, x + 1, by + 1, w, "center")
    color("papel_claro")
    love.graphics.printf(hp, x, by, w, "center")

    -- Escudo: un icono por punto
    local sy = by + bh + 4
    if f.shield > 0 then
        for i = 1, f.shield do sprite("icon_shield", x + (i - 1) * 11, sy + 2) end
        color("acero_osc")
        love.graphics.print("Escudo " .. f.shield, x + f.shield * 11 + 3, sy)
    else
        color("papel_quemado")
        love.graphics.print("Sin escudo", x, sy)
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
    if f.dodge then
        st[#st + 1] = "Esquiva lista: anula el siguiente daño"
    end
    if f.lassoed then
        st[#st + 1] = "Enlazado: " .. (is_player and "tu" or "su") .. " siguiente disparo será clic"
    end
    color("tinta")
    wrap(table.concat(st, ". "), x, sy + LINE, w)

    -- Destello rojo al recibir daño
    if a.flash[side] > 0 then
        color("sello", 0.35 * a.flash[side])
        love.graphics.rectangle("fill", x - 4, y - 2, w + 8, 52)
    end
end

-- seen[slot] = true si la recámara se ve. marks[slot] = { ring = nombre de color, width, badge }.
-- kick (0-1): el puntero salta hacia arriba cuando pasa una recámara durante el giro.
-- f: modelo mostrado de ese lado (slots y spent); una recámara gastada se dibuja como casquillo
-- oscuro y una vacía como hueco limpio (R10.1).
local function draw_drum(f, D, rot, seen, marks, show_x2, muzzle, kick)
    local n = #f.slots
    local cx, cy = D.x + DRUM_HALF, D.y + DRUM_HALF
    color("sombra", 0.35)
    love.graphics.circle("fill", cx + 4, cy + 4, 39 * S)

    -- Cuerpo: simétrico cada sexto de vuelta, así que solo se gira la parte decimal.
    local frac = rot - math.floor(rot)
    if frac < 1e-4 then
        sprite("drum", D.x, D.y, S)
    else
        color("blanco")
        love.graphics.draw(Sprites.get("drum"), cx, cy, -frac * 2 * math.pi / n, S, S, DRUM_C + 0.5, DRUM_C + 0.5)
    end

    love.graphics.setLineStyle("rough")
    love.graphics.setFont(F.body)
    local fh = F.body:getHeight()
    for slot = 1, n do
        local x, y = chamber_center(D, slot, rot, n)
        local bullet = f.slots[slot]
        if not seen[slot] then
            sprite("chamber_empty", x - 19, y - 19, S)
            color("papel_osc")
            love.graphics.printf("?", math.floor(x) - 19, math.floor(y - fh / 2), 38, "center")
        elseif bullet and f.spent[slot] then
            sprite("chamber_spent", x - 19, y - 19, S)
        elseif bullet then
            sprite("chamber_" .. bullet, x - 19, y - 19, S)
            sprite("icon_" .. Sprites.ICON_OF[bullet], x - 4, y - 4)
        else
            sprite("chamber_empty", x - 19, y - 19, S)
            color("papel_osc")
            love.graphics.printf("vacía", math.floor(x) - 19, math.floor(y - fh / 2), 38, "center")
        end

        local m = marks[slot]
        if m then
            color(m.ring)
            love.graphics.setLineWidth(m.width)
            love.graphics.circle("line", x, y, 20 + m.width / 2)
            love.graphics.setLineWidth(1)
        end

        -- Número de recámara hacia el centro del tambor
        local nx = cx + (x - cx) * 21 / 48
        local ny = cy + (y - cy) * 21 / 48
        number(tostring(slot), nx - 3, ny - 5, 2, Palette.papel_claro)

    end

    -- Distintivos encima de todas las recámaras (si no, el anillo de la vecina los tapa).
    for slot = 1, n do
        local x, y = chamber_center(D, slot, rot, n)
        local m = marks[slot]
        if show_x2 and slot == 1 then
            color("papel_claro")
            love.graphics.rectangle("fill", math.floor(x) + 8, math.floor(y) - 26, 18, 14)
            color("sello")
            love.graphics.rectangle("line", math.floor(x) + 8.5, math.floor(y) - 25.5, 17, 13)
            number("x2", math.floor(x) + 10, math.floor(y) - 24, 2, Palette.sello)
        end
        if m and m.badge then
            color(m.ring)
            love.graphics.rectangle("fill", math.floor(x) - 26, math.floor(y) - 26, 12, 14)
            number(m.badge, math.floor(x) - 23, math.floor(y) - 24, 2, Palette.papel_claro)
        end
    end

    -- Puntero fijo arriba: marca la recámara que dispara
    sprite("pointer", cx - 11, D.y - 12 - math.floor((kick or 0) * 3 + 0.5), S)

    -- Fogonazo en la recámara de arriba al disparar
    if muzzle > 0 then
        local fy = cy - Sprites.DRUM.chamber_r * S
        color("fogonazo", muzzle)
        love.graphics.setLineWidth(3)
        love.graphics.circle("line", cx, fy, 22 + (1 - muzzle) * 18)
        love.graphics.setLineWidth(1)
        sprite("flash", cx - 16, fy - 16, 3, nil, muzzle)
    end
end

-- Cartelito de texto con fondo de papel, centrado en x.
local function tag(text, x, y, ink, alpha, edge)
    local font = love.graphics.getFont()
    local tw = font:getWidth(text) + 8
    local left = math.floor(x - tw / 2)
    color("papel_claro", alpha)
    love.graphics.rectangle("fill", left, y, tw, 14)
    if edge then love.graphics.setColor(edge[1], edge[2], edge[3], alpha) else color("tinta", alpha) end
    love.graphics.setLineWidth(edge and 2 or 1)
    love.graphics.rectangle("line", left + 0.5, y + 0.5, tw - 1, 13)
    love.graphics.setLineWidth(1)
    color(ink, alpha)
    love.graphics.printf(text, left, y - 1, tw, "center")
end

-- Textos flotantes sobre el tambor de cada lado: el nombre de la bala en el centro del tambor de
-- quien dispara; daño, escudo y estados subiendo y apagándose.
local function draw_floaters(a)
    for _, f in ipairs(a.floaters) do
        local D = M.L[f.side].drum
        local cx, cy = D.x + DRUM_HALF, D.y + DRUM_HALF
        local fade = math.min(1, (f.life - f.age) / 0.3)
        if f.kind == "name" then
            love.graphics.setFont(F.name)
            local edge = f.bullet and Palette.bala[f.bullet] or Palette.tinta_suave
            local font = F.name
            local tw = font:getWidth(f.text) + 12
            local pop = f.age < 0.1 and 2 or 0 -- un par de píxeles más grande al salir
            local left = math.floor(cx - tw / 2) - pop
            color("papel_claro", fade)
            love.graphics.rectangle("fill", left, cy - 11 - pop, tw + pop * 2, 22 + pop * 2)
            love.graphics.setColor(edge[1], edge[2], edge[3], fade)
            love.graphics.setLineWidth(2)
            love.graphics.rectangle("line", left + 1, cy - 10 - pop, tw + pop * 2 - 2, 20 + pop * 2)
            love.graphics.setLineWidth(1)
            color("tinta", fade)
            love.graphics.printf(f.text, left + pop, cy - 7, tw, "center")
        else
            local rise = math.floor(14 * (1 - (1 - math.min(1, f.age / 0.6)) ^ 2))
            local base = f.under_name and (cy + 30) or (cy - 8)
            local y = base + f.stack * 30 - rise
            local ink = FLOAT_COLOR[f.kind] or "tinta"
            local num, rest = f.text:match("^([%+%-]%d+)(.*)$")
            love.graphics.setFont(F.body)
            if num then
                local s = f.kind == "damage" and 4 or 3
                if f.kind == "damage" and f.age < 0.1 then s = 5 end
                local nw = number_width(num, s)
                local rw = rest ~= "" and (F.body:getWidth(rest) + 4) or 0
                local left = math.floor(cx - (nw + rw) / 2)
                local top = y + 7 - math.floor(5 * s / 2)
                -- Fondo de papel: el número se lee igual sobre el acero del tambor.
                color("papel_claro", fade)
                love.graphics.rectangle("fill", left - 4, top - 3, nw + rw + 8, 5 * s + 6)
                color(ink, fade)
                love.graphics.rectangle("line", left - 3.5, top - 2.5, nw + rw + 7, 5 * s + 5)
                number(num, left, top, s, Palette[ink], fade)
                if rw > 0 then
                    love.graphics.print((rest:gsub("^%s+", "")), left + nw + 4, top + math.floor((5 * s - 14) / 2))
                end
            else
                tag(f.text, cx, y, ink, fade)
            end
        end
    end
end

-- Recámaras visibles a partir del puntero mostrado, según el modelo mostrado f:
-- { slot, bullet (nil si vacía o gastada), spent, intent = "fire" }.
local function visible_from(f, pointer, count)
    local list = {}
    local n = #f.slots
    for k = 0, count - 1 do
        local slot = (pointer - 1 + k) % n + 1
        local spent = f.slots[slot] and f.spent[slot] or false
        list[#list + 1] = { slot = slot, bullet = not spent and f.slots[slot] or nil, spent = spent, intent = "fire" }
    end
    if f.lassoed and list[1] then list[1].lassoed = true end -- Lazo: el siguiente disparo es clic
    return list
end

-- Texto de una entrada de visible: nombre y efecto según su intención.
local function item_text(v, with_desc)
    if v.intent == "reload" then
        return with_desc and "Recarga: no dispara este turno" or "Recarga"
    elseif v.intent == "unknown" then
        return with_desc and "Desconocida: gira al recargar" or "Desconocida"
    elseif v.intent == "hidden" then
        return with_desc and "no se ve por la tormenta" or "?"
    elseif v.spent then
        return with_desc and "Gastada: clic, no pasa nada" or "Gastada"
    end
    local text = Text.bullet_name(v.bullet)
    if v.lassoed then
        return text .. (with_desc and ": enlazado, será clic" or " (lazo: clic)")
    end
    if with_desc then text = text .. ": " .. Text.bullet_desc(v.bullet) end
    return text
end

-- Entradas del panel bajo los tambores, con el mismo criterio que draw: pvis (tu actual y las
-- siguientes), rvis (intención del rival y la siguiente), options (giro de El Tahúr), winner.
-- Sin love.*: se prueba sin ventana.
local function panel_entries(self)
    local d, a = self.run.duel, self.anim
    local busy = a:busy()
    local choosing = not busy and d:can_choose_spin()
    local over = not busy and d:is_over()
    local ps, rs = a.shown.player, a.shown.rival
    local e = { busy = busy, choosing = choosing, pvis = {}, rvis = {}, options = {} }
    if choosing then
        for i, slot in ipairs(d.spin_options) do
            local spent = ps.slots[slot] and ps.spent[slot] or false
            e.options[i] = { slot = slot, bullet = not spent and ps.slots[slot] or nil, spent = spent, intent = "fire" }
        end
    elseif not a.spinning.player then
        e.pvis = visible_from(ps, a:view_pointer("player"), Duel.VISIBLE.player)
    end
    -- Rival: con la cola vacía su intención sale de las reglas (Duel:visible, con "Recarga" y
    -- "Desconocida"); mientras se anima, del modelo mostrado.
    if not a.spinning.rival then
        e.rvis = M.shown_rival(d, busy and visible_from(rs, a:view_pointer("rival"), Duel.VISIBLE.rival) or d:visible("rival"))
    end
    e.winner = a.winner or (over and d.winner)
    return e
end

-- ¿La entrada es una bala viva que se dispararía? (no lazo, recarga, desconocida, Tormenta ni gastada)
local function live_entry(v)
    return v.intent == "fire" and v.bullet and not v.spent and not v.lassoed
end

-- Texto largo con la previsión (Spec 005, D-056): Preview.current y Text.shot_desc. Solo con la
-- animación parada (R3.5); si no aplica, el texto de siempre.
local function shot_text(d, side, v, busy, opts)
    if not busy and live_entry(v) then
        local s = Text.shot_desc(Preview.current(d, side, v.slot), opts)
        if s then return s end
    end
    return item_text(v, true)
end

-- Plan del tambor vivo de un combatiente (nominal por orden, D-056).
local function live_plan(f)
    local cyl = f.cylinder
    return Preview.plan(cyl.slots, { trait = f.trait, chain_bonus = f.chain_bonus, bonus = f.bonus, spent = cyl.spent })
end

-- Texto corto ("Luego", "Después") con la marca de Text.plan_tag si la recámara recibe un bonus.
local function short_text(v, plan)
    local text = item_text(v, false)
    if plan and live_entry(v) then
        local tag = Text.plan_tag(plan[v.slot])
        if tag then text = text .. " " .. tag end
    end
    return text
end

-- Cadenas que dibuja el panel: now, later, after (bajo tu tambor), intent, rival_after (bajo el
-- del rival) y options (opciones del giro de El Tahúr). nil si esa línea no se dibuja.
-- Con la animación parada, las balas vivas llevan la previsión; durante la animación, el modelo
-- animado sin previsión (R3.5).
-- e: entradas de panel_entries (si no se pasan, se calculan). Sin love.*.
function M.panel_texts(view, e)
    e = e or panel_entries(view)
    local d, busy = view.run.duel, e.busy
    local t = { options = {} }
    local player = { target = "rival" }
    if e.choosing then
        for i, v in ipairs(e.options) do t.options[i] = shot_text(d, "player", v, busy, player) end
    elseif not view.anim.spinning.player and not e.winner and #e.pvis > 0 then
        local plan = not busy and live_plan(d.player) or nil
        t.now = shot_text(d, "player", e.pvis[1], busy, player)
        if e.pvis[2] then t.later = short_text(e.pvis[2], plan) end
        if e.pvis[3] then t.after = short_text(e.pvis[3], plan) end
    end
    if #e.rvis > 0 and not e.winner then
        t.intent = shot_text(d, "rival", e.rvis[1], busy, { target = "player", both_values = true })
        if e.rvis[2] then t.rival_after = short_text(e.rvis[2], not busy and live_plan(d.rival) or nil) end
    end
    return t
end

-- "Etiqueta [icono] Nombre[: efecto]" en una o dos líneas. v: entrada de visible (o una bala).
-- text: la cadena ya calculada (panel_texts); si falta, item_text. Devuelve la x final y las líneas.
local function bullet_item(x, y, w, label, v, with_desc, text)
    if type(v) ~= "table" then v = { bullet = v, intent = "fire" } end
    local bullet = v.bullet
    love.graphics.setFont(F.body)
    color("tinta_suave")
    love.graphics.print(label, x, y)
    local ix = x + F.body:getWidth(label) + 4
    if v.intent == "reload" then
        sprite("icon_reload", ix, y + 4)
    elseif v.intent == "unknown" or v.intent == "hidden" then
        color(v.intent == "hidden" and "sello" or "tinta_suave")
        love.graphics.print("?", ix + 2, y)
    elseif bullet then
        sprite("icon_" .. Sprites.ICON_OF[bullet], ix, y + 4)
    elseif v.spent then
        color("laton_osc")
        love.graphics.rectangle("fill", ix, y + 4, 9, 9)
        color("tinta")
        love.graphics.rectangle("line", ix + 0.5, y + 4.5, 8, 8)
    else
        color("tinta_suave")
        love.graphics.rectangle("line", ix + 0.5, y + 4.5, 8, 8)
    end
    local tx = ix + 12
    text = text or item_text(v, with_desc)
    color("tinta")
    local n = wrap(text, tx, y, w - (tx - x))
    return tx + F.body:getWidth(text), n
end

local function draw_button(b, enabled, hover)
    color("sombra")
    love.graphics.rectangle("fill", b.x + 2, b.y + 2, b.w, b.h)
    color(enabled and (hover and "sello_claro" or "sello") or "papel_osc")
    love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
    love.graphics.setFont(F.body)
    color(enabled and "papel_claro" or "papel_quemado")
    love.graphics.printf(b.label, b.x, b.y + 1, b.w, "center")
end

-- Fuente de Silkscreen más grande de la lista en la que cabe el texto.
local function fitting(text, w, uses)
    for _, use in ipairs(uses) do
        if F[use]:getWidth(text) <= w then return F[use] end
    end
    return F[uses[#uses]]
end

function M:draw()
    Canvas.init()
    F = Fonts.load()
    Canvas.begin()
    local run, d, a = self.run, self.run.duel, self.anim
    local busy = a:busy()
    local choosing = not busy and d:can_choose_spin()
    local over = not busy and d:is_over()
    local L = M.L

    -- Fondo de madera; el cartel tiembla con la sacudida.
    color("madera_osc")
    love.graphics.rectangle("fill", 0, 0, Canvas.W, Canvas.H)
    love.graphics.push()
    local sx, sy = a:shake(SHAKE.x, SHAKE.y)
    love.graphics.translate(math.floor(sx + 0.5), math.floor(sy + 0.5))
    color("sombra")
    love.graphics.rectangle("fill", 12, 12, 620, 340)
    color("papel")
    love.graphics.rectangle("fill", 8, 8, 620, 340)
    love.graphics.setLineStyle("rough")
    color("papel_osc")
    love.graphics.rectangle("line", 12.5, 12.5, 611, 331)

    -- Recámaras visibles y marcas. Tu tambor se ve entero salvo mientras gira (D-015).
    local ps, rs = a.shown.player, a.shown.rival
    local entries = panel_entries(self)
    local texts = M.panel_texts(self, entries)
    local pseen, pmarks, pvis = {}, {}, entries.pvis
    if not a.spinning.player then
        for slot = 1, #ps.slots do pseen[slot] = true end
    end
    if choosing then
        for i, slot in ipairs(d.spin_options) do
            pmarks[slot] = { ring = "sello", width = 3, badge = tostring(i) }
        end
    else
        for n, v in ipairs(pvis) do
            pmarks[v.slot] = { ring = n == 1 and "fogonazo" or "papel_claro", width = n == 1 and 3 or 1 }
        end
    end
    local rseen, rmarks, rvis = {}, {}, entries.rvis
    if not a.spinning.rival then
        for _, v in ipairs(rvis) do
            if v.slot then rseen[v.slot] = true end
        end
        if rvis[1] and rvis[1].slot then rmarks[rvis[1].slot] = { ring = "fogonazo", width = 3 } end
    end

    draw_head(d.player.name, ps, L.player.head, true, a, "player")
    draw_head(d.rival.name, rs, L.rival.head, false, a, "rival")
    draw_drum(ps, L.player.drum, a.rot.player, pseen, pmarks, d.player.trait == "double_first_slot", a.muzzle.player, a.kick.player)
    draw_drum(rs, L.rival.drum, a.rot.rival, rseen, rmarks, false, a.muzzle.rival, a.kick.rival)

    -- Contador de balas sin gastar bajo cada tambor (R10.2); M es la capacidad del arma.
    love.graphics.setFont(F.body)
    for _, side in ipairs({ "player", "rival" }) do
        local D = L[side].drum
        local live = a:live_count(side)
        color(live == 0 and "sello" or "tinta")
        love.graphics.printf("Balas: " .. live .. " de " .. d.weapon.capacity, D.x - 20, L[side].count.y, DRUM_HALF * 2 + 40, "center")
    end

    -- Debajo de tu tambor: lo que vas a disparar (o las opciones del Tahúr).
    local winner = a.winner or (over and d.winner)
    local R = L.player.rows
    if choosing then
        local y = R.y
        for i, v in ipairs(entries.options) do
            local _, n = bullet_item(R.x, y, R.w, "Opción " .. i .. ":", v, true, texts.options[i])
            y = y + n * LINE
        end
    elseif a.spinning.player then
        love.graphics.setFont(F.body)
        color("tinta_suave")
        love.graphics.print("El tambor gira...", R.x, R.y)
    elseif not winner and #pvis > 0 then
        local _, n = bullet_item(R.x, R.y, R.w, "Ahora:", pvis[1], true, texts.now)
        local y = R.y + n * LINE
        local x2 = bullet_item(R.x, y, R.w, "Luego:", pvis[2], false, texts.later)
        if pvis[3] then bullet_item(x2 + 12, y, R.w - (x2 + 12 - R.x), "Después:", pvis[3], false, texts.after) end
    end

    -- Debajo del tambor rival: su intención y la siguiente.
    if #rvis > 0 and not winner then
        local RR = L.rival.rows
        local _, n = bullet_item(RR.x, RR.y, RR.w, "Intención:", rvis[1], true, texts.intent)
        if rvis[2] then bullet_item(RR.x, RR.y + n * LINE, RR.w, "Después:", rvis[2], false, texts.rival_after) end
    end

    -- Columna central
    local C = L.center
    local info = M.center_info(run)
    love.graphics.setFont(F.body)
    color("tinta_suave")
    love.graphics.printf(info.head, C.x, 96, C.w, "center")
    local ty = 96 + LINE
    if info.condition then
        -- Condición del duelo (R3.3): icono y frase en una línea, en rojo.
        local tw = F.body:getWidth(info.condition)
        local ix = math.floor(C.x + (C.w - tw - 12) / 2)
        sprite("icon_" .. info.icon, ix, ty + 4)
        color("sello")
        love.graphics.print(info.condition, ix + 12, ty)
        ty = ty + LINE
    end
    color("tinta_suave")
    wrap(run.character.trait_text .. ".", C.x + 8, ty, C.w - 16, "center")

    local headline, sub
    if winner then
        headline = winner == "player" and "HAS GANADO" or "HAS PERDIDO"
        if winner == "player" then
            sub = "Recuperarás " .. require("src.data.run").heal_between_duels .. " de salud para el siguiente duelo."
        end
    elseif choosing then
        headline = "ELIGE EL GIRO"
        sub = "Pulsa 1 o 2: el tambor se coloca en esa recámara."
    elseif a.spinning.player or a.spinning.rival then
        headline = "GIRANDO"
    elseif busy and a.actor == "rival" then
        headline = "TURNO RIVAL"
        local reloading = a.step and a.step.ev.type == "reload"
        sub = d.rival.name .. (reloading and " recarga el tambor." or " dispara.")
    elseif busy then
        headline = "DISPARAS"
    elseif d:must_reload() then
        -- Recarga obligatoria (R10.4): cartel antes de recargar.
        headline = M.FORCED_TEXT
        sub = d.player.trait == "free_forced_reload"
            and "No te queda ninguna bala sin gastar. Pulsa R: recargas y sigue tu turno."
            or "No te queda ninguna bala sin gastar. Pulsa R para recargar."
    else
        headline = "TU TURNO"
        local keys = { "Espacio dispara" }
        if d:can_spin() then keys[#keys + 1] = "G gira" end
        if d:can_reload() then keys[#keys + 1] = "R recarga" end
        sub = table.concat(keys, ", ") .. "."
    end
    local sub_y = 176
    local forced = headline == M.FORCED_TEXT
    if winner or forced then
        -- Sello de victoria o derrota
        local font = fitting(headline, C.w - 16, { "banner", "title", "name" })
        love.graphics.setFont(font)
        local tw, th = font:getWidth(headline) + 16, font:getHeight() + 6
        local bx, by = math.floor(C.x + (C.w - tw) / 2), 128
        sub_y = by + th + 4
        local ink = (forced or winner == "player") and "sello" or "tinta"
        color("papel_claro")
        love.graphics.rectangle("fill", bx, by, tw, th)
        color(ink)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", bx + 1, by + 1, tw - 2, th - 2)
        love.graphics.setLineWidth(1)
        love.graphics.printf(headline, bx, by + 4, tw, "center")
    else
        local font = fitting(headline, C.w, { "title", "name" })
        love.graphics.setFont(font)
        color(headline == "TURNO RIVAL" and "sello" or "tinta")
        love.graphics.printf(headline, C.x, 142, C.w, "center")
    end
    if sub then
        love.graphics.setFont(F.body)
        color("tinta_suave")
        wrap(sub, C.x + 8, sub_y, C.w - 16, "center")
    end

    -- Botones: durante la animación, los últimos apagados (no responden).
    if busy then
        for _, b in ipairs(self.last_buttons) do draw_button(b, false) end
    else
        self.last_buttons = self:buttons()
        for _, b in ipairs(self.last_buttons) do
            draw_button(b, true, self.mx and on(b, self.mx, self.my))
        end
        -- Con Mediodía no se repite: la columna central ya dice que no se puede girar.
        if d:can_fire() and not d:can_spin() and d.condition ~= "mediodia" then
            love.graphics.setFont(F.body)
            color("papel_quemado")
            local n = #self.last_buttons
            love.graphics.printf("No quedan giros en este duelo.", C.x, L.button.y + n * (L.button.h + L.button.gap), C.w, "center")
        end
    end

    -- Registro
    local G = L.log
    color("papel_claro")
    love.graphics.rectangle("fill", G.x, G.y, G.w, G.h)
    color("papel_quemado")
    love.graphics.rectangle("line", G.x + 0.5, G.y + 0.5, G.w - 1, G.h - 1)
    love.graphics.setFont(F.body)
    local first = math.max(1, #self.log - LOG_LINES + 1)
    local y = G.y - 1
    for i = first, #self.log do
        color(i == #self.log and "tinta" or "tinta_suave")
        love.graphics.print(self.log[i], G.x + 6, y)
        y = y + LINE
    end
    if #self.log == 0 then
        color("papel_quemado")
        love.graphics.print("Aquí aparecerá lo que pase en cada disparo.", G.x + 6, y)
    end

    draw_floaters(a)
    love.graphics.pop()
    color("blanco")
    Canvas.finish()
end

return M
