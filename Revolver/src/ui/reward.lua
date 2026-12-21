-- Pantalla de recompensa en el lienzo de 640x360: 1 de 3 balas va a la cartuchera, o pasar.
-- Con la cartuchera llena hay un segundo paso: el jugador elige qué bala sale (R1.3) y confirma,
-- vuelve a elegir bala o pasa. Después, la pantalla de carga.
--
-- Teclado: 1-3 eligen la bala, S pasa. Con la cartuchera llena: 1-9/0 marcan la bala que sale,
-- Intro confirma, Retroceso quita la marca o vuelve a elegir bala. Ratón: clic en tarjetas,
-- cartuchos y botones (coordenadas del lienzo).
--
-- Reglas: solo run:reward_options(), run:choose_reward(id, descarte) y run:skip_reward(). Lo que
-- se calcula aquí (qué cartucho está en el tambor, qué recámara se vacía) no cambia la partida.
local Screens = require("src.ui.screens")
local Text = require("src.ui.text")
local Style = require("src.ui.style")
local Canvas = require("src.ui.canvas")
local Fonts = require("src.ui.fonts")
local Sprites = require("src.ui.sprites")
local Sfx = require("src.ui.sfx")
local Rivals = require("src.data.rivals")
local Palette = require("src.data.palette")
local Bandolier = require("src.rules.bandolier")
local Health = require("src.rules.health")
local Loadout = require("src.rules.loadout")

local M = {}

M.music_key = "reward"

M.L = {
    heal = { x = 110, y = 47, w = 180, h = 14 },
    card = { y = 80, w = 188, h = 108, xs = { 20, 226, 432 } },
    card4 = { y = 80, w = 141, h = 108, x0 = 20, dx = 153 }, -- 4 ofertas, tras un jefe (Spec 004 R2.2)
    belt = { x = 159, y = 208, w = 322, h = 52 },
    loop = { x0 = 166, dx = 31, y = 214, w = 18, h = 40 },
    info = { x = 20, y = 278, w = 600, h = 32 },
    skip = { x = 520, y = 318, w = 100, h = 20 },
    back = { x = 20, y = 318, w = 150, h = 20 },
    confirm = { x = 240, y = 318, w = 160, h = 20 },
}

-- opts.after_event: se viene de la pantalla del evento, que ya enseñó la curación entre duelos;
-- la barra sale quieta con la salud actual (el evento puede haberla cambiado).
function M:enter(run, seed, opts)
    self.run = run
    self.seed = seed
    self.after_event = (opts and opts.after_event) or false
    self.options = run:reward_options()
    self.step = "pick" -- "pick": elegir bala; "discard": cartuchera llena, elegir cuál sale
    self.chosen = nil   -- bala elegida (paso "discard")
    self.out = nil      -- posición de la cartuchera marcada para salir
    self.mx, self.my = nil, nil
    self.heal_t = 0     -- segundos desde que se abrió (animación de la barra de salud)
end

function M:update(dt)
    self.heal_t = self.heal_t + dt
end

-- Termina la animación (lo usa --keys).
function M:skip()
    self.heal_t = M.HEAL_DELAY + M.HEAL_TIME
end

-- Curación entre duelos -----------------------------------------------------------------------

M.HEAL_DELAY = 0.4 -- la barra espera un momento con la salud con que acabó el duelo
M.HEAL_TIME = 0.9  -- y sube hasta la salud tras curar

-- Lo que se muestra de la curación, sacado de la partida (run.healed lo calcula la regla).
function M.heal_info(run)
    local gain = run.healed or 0
    return { before = run.hp - gain, after = run.hp, gain = gain, max = Health.max(run) }
end

-- Curación que enseña esta pantalla: la de la regla, o nada si ya la enseñó el evento.
function M:shown_heal()
    if self.after_event then
        local hp = self.run.hp
        return { before = hp, after = hp, gain = 0, max = Health.max(self.run) }
    end
    return M.heal_info(self.run)
end

-- Racha junto al título (R1.3) y siguiente rival, con "jefe" si lo es (R2.5).
function M.streak_label(run)
    return Text.progress(run)
end

function M.next_rival_label(run)
    if run.challenges then return "Siguiente: en La Horca." end
    local o = run.next_opponent
    return "Siguiente rival: " .. Rivals[run.next_rival_id].name .. ((o and o.boss) and ", jefe." or ".")
end

function M.heal_label(h)
    if h.gain > 0 then return "+" .. h.gain end
    if h.after >= h.max then return "+0, salud al máximo" end
    return "+0"
end

-- Salud mostrada t segundos después de abrir la pantalla: de before a after con frenado.
function M.heal_shown(h, t)
    local k = math.max(0, math.min(1, (t - M.HEAL_DELAY) / M.HEAL_TIME))
    k = 1 - (1 - k) * (1 - k)
    return h.before + h.gain * k
end

-- Geometría y cálculos sin love.* ------------------------------------------------------------

-- max: huecos de la cartuchera (10 por defecto). Con más (la Trilladora, Spec 016 R8) los huecos se juntan
-- para que quepan en la correa.
function M.loop_rect(p, max)
    local L = M.L.loop
    local dx = L.dx
    if max and max > 10 then dx = math.floor(9 * L.dx / (max - 1)) end
    return { x = L.x0 + (p - 1) * dx, y = L.y, w = L.w, h = L.h }
end

-- Posiciones de la cartuchera que ocupan el tambor (bullets = 6 recámaras, false = vacía):
-- t[posición] = recámara. Cada recámara toma el primer hueco libre con su bala.
function M.in_drum(list, bullets)
    local t, used = {}, {}
    for slot = 1, #bullets do
        local id = bullets[slot]
        if id then
            for p, b in ipairs(list) do
                if b == id and not used[p] then
                    used[p] = true
                    t[p] = slot
                    break
                end
            end
        end
    end
    return t
end

-- Si sale la bala de la posición pos y entra new_id, qué recámara de la carga siguiente queda
-- vacía (nil si el tambor no cambia). Usa la misma regla que la carga (Loadout.new) sobre copias.
function M.discard_effect(run, new_id, pos)
    local b = Bandolier.from_data(run.bandolier:to_data())
    if not b:remove(pos) then return nil end
    b:add(new_id)
    local after = Loadout.new(b, run.bullets):bullets()
    for slot = 1, 6 do
        if run.bullets[slot] and not after[slot] then return slot end
    end
    return nil
end

-- Rectángulo de la tarjeta i de n ofertas (3 o 4).
function M.card_rect(i, n)
    if n >= 4 then
        local C = M.L.card4
        return { x = C.x0 + (i - 1) * C.dx, y = C.y, w = C.w, h = C.h }
    end
    local C = M.L.card
    return { x = C.xs[i], y = C.y, w = C.w, h = C.h }
end

-- Elementos pulsables del paso actual: { kind, key, x, y, w, h, id | pos, label }.
function M:targets()
    local L, list = M.L, {}
    for i, id in ipairs(self.options) do
        local r = M.card_rect(i, #self.options)
        list[#list + 1] = { kind = "bullet", id = id, key = tostring(i), x = r.x, y = r.y, w = r.w, h = r.h }
    end
    if self.step == "discard" then
        for p = 1, self.run.bandolier:size() do
            local r = M.loop_rect(p, self.run.bandolier.max)
            list[#list + 1] = { kind = "loop", pos = p, key = p <= 10 and tostring(p % 10) or nil,
                x = r.x - 2, y = r.y - 4, w = r.w + 4, h = r.h + 20 }
        end
        list[#list + 1] = { kind = "back", key = "backspace", label = "[Retroceso] Volver",
            x = L.back.x, y = L.back.y, w = L.back.w, h = L.back.h }
        if self.out then
            list[#list + 1] = { kind = "confirm", key = "return", label = "[Intro] Cambiar",
                x = L.confirm.x, y = L.confirm.y, w = L.confirm.w, h = L.confirm.h }
        end
    end
    list[#list + 1] = { kind = "skip", key = "s", label = "[S] Pasar",
        x = L.skip.x, y = L.skip.y, w = L.skip.w, h = L.skip.h }
    return list
end

-- Acciones ------------------------------------------------------------------------------------

-- Tras elegir: la carga del duelo siguiente o, en la racha de retos PvP, La Horca con la racha en curso.
local function go_load(self)
    if self.run.phase == "challenge" then
        return Screens.switch(require("src.ui.horca_view"), self.seed, self.run)
    end
    Screens.switch(require("src.ui.load_view"), self.run, self.seed)
end

function M:choose(id)
    if self.run.bandolier:is_full() then
        self.step, self.chosen, self.out = "discard", id, nil
        return
    end
    self.run:choose_reward(id, nil)
    go_load(self)
end

function M:confirm()
    if self.step ~= "discard" or not self.out then return end
    self.run:choose_reward(self.chosen, self.out)
    go_load(self)
end

function M:back()
    if self.out then
        self.out = nil
    else
        self.step, self.chosen = "pick", nil
    end
end

function M:skip_reward()
    self.run:skip_reward()
    go_load(self)
end

function M:activate(t)
    Sfx.play("ui")
    if t.kind == "bullet" then
        if self.step == "pick" or t.id ~= self.chosen then return self:choose(t.id) end
    elseif t.kind == "loop" then
        -- D-123: el Plomo es fijo; no se marca para salir.
        if not self.run.bandolier:locked(t.pos) then self.out = t.pos end
    elseif t.kind == "confirm" then
        self:confirm()
    elseif t.kind == "back" then
        self:back()
    elseif t.kind == "skip" then
        self:skip_reward()
    end
end

function M:escape()
    require("src.ui.abandon").ask(self.run, self.seed)
end

function M:keypressed(key)
    if key == "kpenter" then key = "return" end
    -- En el paso de descarte los números marcan cartuchos, no tarjetas.
    for _, t in ipairs(self:targets()) do
        if t.key == key and not (self.step == "discard" and t.kind == "bullet") then
            return self:activate(t)
        end
    end
end

function M:pointer_down(x, y)
    for _, t in ipairs(self:targets()) do
        if Style.inside(t, x, y) then return self:activate(t) end
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    self:pointer_down(Style.to_canvas(x, y))
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
end

-- Dibujo -------------------------------------------------------------------------------------

-- Texto de una tarjeta de bala (recompensa, vendedor y diligencia): cartucho, nombre, rareza en su
-- color bajo el nombre (Spec 014 R4.7) y la descripción. Mide en r (tarjeta ancha o estrecha, M1).
-- La descripción de 3 líneas acaba antes del botón: lo comprueba tests/test_rarezas_pantalla.lua.
M.RARITY_DY = 26   -- línea de la rareza, bajo el nombre
M.DESC_DY = 40     -- descripción en tarjeta ancha
M.DESC_DY_NARROW = 42
function M.card_text(F, r, id, title, text, rarity, dim)
    local narrow = r.w < 160
    local tx = narrow and 24 or 36
    Sprites.draw("cart_" .. id, r.x + 10, r.y + 10, narrow and 1 or 2, dim and Palette.papel_osc or nil)
    local font = F.name:getWidth(title) <= r.w - tx - 10 and F.name or F.body
    love.graphics.setFont(font)
    Style.color(dim and "papel_quemado" or "tinta")
    love.graphics.print(title, r.x + tx, r.y + 10)
    love.graphics.setFont(F.body)
    Style.color(Style.rarity_color(rarity))
    love.graphics.print(Text.rarity_name(rarity), r.x + tx, r.y + M.RARITY_DY)
    Style.color(dim and "papel_quemado" or "tinta_suave")
    if narrow then
        Style.wrap(text, r.x + 8, r.y + M.DESC_DY_NARROW, r.w - 16, "left")
    else
        Style.wrap(text, r.x + 36, r.y + M.DESC_DY, r.w - 46, "left")
    end
end

local function draw_card(self, F, i, id)
    local r = M.card_rect(i, #self.options)
    local picked = self.step == "discard" and self.chosen == id
    local dim = self.step == "discard" and not picked
    local hover = Style.inside(r, self.mx, self.my)
    Style.rarity_card(r, Text.bullet_rarity(id), picked or (hover and not dim))
    M.card_text(F, r, id, Text.bullet_name(id):upper(), Text.bullet_desc(id) .. ".", Text.bullet_rarity(id), dim)
    local b = { label = picked and "Elegida" or ("[" .. i .. "] Elegir"), x = r.x + (r.w - 110) / 2,
        y = r.y + r.h - 24, w = 110, h = 20 }
    Style.button(b, F.body, hover and not picked, not dim and not picked)
end

local function draw_belt(self, F)
    local run, B = self.run, M.L.belt
    local list = run.bandolier:list()
    local in_drum = M.in_drum(list, run.bullets)
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.print("Tu cartuchera: " .. #list .. " de " .. run.bandolier.max .. " balas", 20, 192)
    Style.color("tinta_suave")
    love.graphics.printf("Número gris y subrayado: está en el tambor", 20, 192, 600, "right")

    Style.color("madera_osc")
    love.graphics.rectangle("fill", B.x + 2, B.y + 2, B.w, B.h)
    Style.color("madera")
    love.graphics.rectangle("fill", B.x, B.y, B.w, B.h)
    local hover
    if self.step == "discard" and self.mx then
        for p = 1, #list do
            local r = M.loop_rect(p, run.bandolier.max)
            if Style.inside({ x = r.x - 2, y = r.y - 4, w = r.w + 4, h = r.h + 20 }, self.mx, self.my) then hover = p end
        end
    end
    for p = 1, run.bandolier.max do
        local r = M.loop_rect(p, run.bandolier.max)
        Style.color("madera_osc")
        love.graphics.rectangle("fill", r.x - 1, r.y - 1, r.w + 2, r.h + 2)
        local id = list[p]
        if id then
            Sprites.draw("cart_" .. id, r.x, r.y, 2)
            if self.step == "discard" and Bandolier.is_locked_id(id) then
                -- Fija (D-123): candado pequeño encima y sin marca al pasar.
                Style.color("sombra", 0.45)
                love.graphics.rectangle("fill", r.x, r.y, r.w, r.h)
                Style.color("laton_claro")
                love.graphics.rectangle("fill", r.x + r.w / 2 - 4, r.y + r.h / 2 - 1, 8, 6)
                love.graphics.setLineStyle("rough")
                love.graphics.rectangle("line", r.x + r.w / 2 - 2.5, r.y + r.h / 2 - 5.5, 5, 5)
                if hover == p then hover = nil end
            end
            if self.out == p or hover == p then
                Style.color(self.out == p and "sello" or "laton_claro")
                love.graphics.setLineStyle("rough")
                love.graphics.setLineWidth(2)
                love.graphics.rectangle("line", r.x - 3, r.y - 3, r.w + 6, r.h + 6)
                love.graphics.setLineWidth(1)
            end
            love.graphics.setFont(F.body)
            Style.color(self.out == p and "sello" or (in_drum[p] and "papel_quemado" or "tinta"))
            love.graphics.printf(p <= 10 and tostring(p % 10) or "", r.x - 6, B.y + B.h + 2, r.w + 12, "center")
            -- M3: además del gris, subrayado (el gris solo casi no se distingue del negro).
            if in_drum[p] then
                Style.color("tinta_suave")
                love.graphics.rectangle("fill", r.x + r.w / 2 - 5, B.y + B.h + 14, 10, 2)
            end
        end
    end
end

-- Línea de ayuda al elegir. En PvP lo siguiente es La Horca, no la carga (D-087, Spec 008 R7.5).
function M.info_text(run)
    if run.mode == "pvp" then
        return "La bala nueva va a la cartuchera. Vuelves a La Horca; al cargar el próximo reto decides si entra en el tambor."
    end
    return "La bala nueva va a la cartuchera. En la pantalla siguiente decides si entra en el tambor."
end

local function draw_info(self, F)
    local I = M.L.info
    local text, ink
    if self.step == "discard" then
        if self.out then
            local id = self.run.bandolier:list()[self.out]
            local slot = M.discard_effect(self.run, self.chosen, self.out)
            text = "Sale " .. Text.bullet_name(id) .. " y entra " .. Text.bullet_name(self.chosen) .. ". "
                .. (slot and ("La recámara " .. slot .. " quedará vacía; podrás recargarla.") or "Tu tambor no cambia.")
            ink = "tinta"
        else
            text = "Elige qué bala sale de la cartuchera: 1-9 y 0, o clic en un cartucho. El Plomo es fijo: solo lo quita el Enterrador."
            ink = "sello"
        end
    else
        text = M.info_text(self.run)
        ink = "tinta_suave"
    end
    Style.card(I, "tinta", 1)
    love.graphics.setFont(F.body)
    Style.color(ink)
    Style.wrap(text, I.x + 8, I.y + 4, I.w - 16, "left")
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local run = self.run
    Style.poster()

    love.graphics.setFont(F.title)
    Style.color("sello")
    love.graphics.printf("HAS GANADO EL DUELO", 0, 18, Canvas.W, "center")
    -- racha junto al título (R1.3)
    love.graphics.setFont(F.name)
    Style.color("tinta")
    love.graphics.printf(M.streak_label(run), 0, 18 + math.floor((F.title:getHeight() - F.name:getHeight()) / 2),
        Canvas.W - 20, "right")
    -- salud: la barra sube de la salud con que acabó el duelo a la salud tras curar
    local h = self:shown_heal()
    local bar = M.L.heal
    Style.health_bar(bar, M.heal_shown(h, self.heal_t), h.max, F.body, h.before)
    local label = self.after_event and "" or M.heal_label(h)
    local gain_font = h.gain > 0 and F.name or F.body
    love.graphics.setFont(gain_font)
    Style.color(h.gain > 0 and "cura" or "tinta_suave")
    love.graphics.print(label, bar.x + bar.w + 8, bar.y + math.floor((bar.h - gain_font:getHeight()) / 2))
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.print(M.next_rival_label(run), 424, 47)
    Style.color("tinta_suave")
    local hint
    if self.step == "discard" then
        hint = "Cartuchera llena: elige qué bala sale para meter " .. Text.bullet_name(self.chosen) .. "."
    elseif run.bandolier:is_full() then
        hint = "Elige una bala o pasa. Tu cartuchera está llena: después eliges cuál sale."
    else
        hint = "Elige una bala para tu cartuchera o pasa."
    end
    if self.step ~= "discard" and run.opponent and run.opponent.most_wanted then
        hint = "Botín de Most Wanted: " .. #self.options .. " balas. " .. hint
    end
    love.graphics.printf(hint, 0, 64, Canvas.W, "center")

    for i, id in ipairs(self.options) do draw_card(self, F, i, id) end
    draw_belt(self, F)
    draw_info(self, F)

    for _, t in ipairs(self:targets()) do
        if t.kind == "skip" or t.kind == "back" or t.kind == "confirm" then
            Style.button(t, F.body, Style.inside(t, self.mx, self.my))
        end
    end

    Style.color("blanco")
    Canvas.finish()
end

return M
