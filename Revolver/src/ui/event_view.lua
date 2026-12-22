-- Pantalla de los eventos del camino (Spec 004 R4.3) en el lienzo de 640x360: el nombre del
-- evento, una frase, sus opciones como tarjetas, la cartuchera y "Seguir". Después, la recompensa.
--
-- Vendedor:   1-4 eligen una bala suya y luego 1-9/0 la tuya que das; hasta Cfg.swaps cambios.
-- Diligencia: 1-3 cogen una bala (con la cartuchera llena, luego 1-9/0 la que sale); 4 asalta.
-- Saloon:     1 cura; 2 paga salud y luego 1-9/0 eligen la bala que hará +1.
-- Enterrador: 1 y luego 1-9/0 eligen la bala que se entierra.
-- Intro confirma lo elegido, Retroceso deshace el último paso, Espacio sigue sin hacer nada.
-- Ratón: clic en tarjetas, cartuchos y botones (coordenadas del lienzo).
--
-- Reglas: solo run:event_info(), run:choose_event(elección) y run:skip_event(). Para saber si una
-- opción vale y cómo queda la salud se aplica la elección a una copia (M.preview) con
-- Events.apply: la pantalla no recalcula reglas.
local Screens = require("src.ui.screens")
local Text = require("src.ui.text")
local Style = require("src.ui.style")
local Canvas = require("src.ui.canvas")
local Fonts = require("src.ui.fonts")
local Sprites = require("src.ui.sprites")
local Sfx = require("src.ui.sfx")
local Reward = require("src.ui.reward")
local Rivals = require("src.data.rivals")
local Palette = require("src.data.palette")
local Balance = require("src.data.run")
local Events = require("src.rules.events")
local Bandolier = require("src.rules.bandolier")
local Health = require("src.rules.health")

local M = {}

M.music_key = "event"

local Cfg = Balance.events

M.L = {
    card_y = 88,
    card_h = 102,
    info = { x = 20, y = 278, w = 600, h = 32 },
    back = { x = 20, y = 318, w = 150, h = 20 },
    confirm = { x = 230, y = 318, w = 180, h = 20 },
    go = { x = 500, y = 318, w = 120, h = 20 },
}

-- Nombre, frase y regla de cada evento (los números salen de src/data/run.lua).
M.TEXT = {
    vendedor = {
        title = "VENDEDOR AMBULANTE",
        phrase = "Un vendedor ambulante abre su maleta junto al camino.",
        rule = function()
            return "Cambia hasta " .. Cfg.vendedor.swaps .. " balas tuyas por " .. Cfg.vendedor.swaps
                .. " de las suyas, o sigue sin cambiar."
        end,
    },
    diligencia = {
        title = "LA DILIGENCIA",
        phrase = "Una diligencia cruza el desfiladero con balas en la baca.",
        rule = function()
            return "Coge 1, o asáltala: pierdes " .. Cfg.diligencia.rob_cost
                .. " de salud (no bajas de 1) y te quedas las " .. Cfg.diligencia.offer .. "."
        end,
    },
    saloon = {
        title = "EL SALOON",
        phrase = "Un saloon a la orilla del camino. El pianista no para.",
        rule = function()
            return "Cura " .. Cfg.saloon.heal .. " de salud, o paga " .. Cfg.saloon.cost
                .. " para que una bala haga +" .. Cfg.saloon.bonus .. " en el duelo siguiente."
        end,
    },
    enterrador = {
        title = "EL ENTERRADOR",
        phrase = "El enterrador te mide de arriba abajo y te ofrece un hoyo.",
        rule = function()
            return "Entierra una bala de tu cartuchera para siempre, o sigue. Nunca baja de "
                .. Cfg.enterrador.min .. "."
        end,
    },
    armero = {
        title = "EL ARMERO",
        phrase = "El armero te ofrece mejorar tus balas hasta el final de la partida.",
        -- Spec 016 R2.2: el precio dice qué se pierde ("Pagas 1 bala o 8 de salud máxima" no se entendía).
        rule = function()
            return M.armero_price()
        end,
    },
}

-- Precio de la mejora del Armero, con lo que se pierde (Spec 016 R2.2).
function M.armero_price()
    return "Precio: entregas 1 bala de tu cartuchera (la pierdes) o bajas " .. Cfg.armero.max_hp_cost
        .. " tu salud máxima (para siempre)."
end

-- Qué hace la mejora del Armero: "Todos tus Plomo hacen +1 de daño" o "Todos tus Fogueo dan +1 de escudo".
function M.armero_effect(up_id)
    local up = Cfg.armero.upgrades[up_id]
    return "Todos tus " .. Text.bullet_name(up_id) .. (up.effect == "damage" and " hacen +" or " dan +") .. up.amount
        .. (up.effect == "damage" and " de daño" or " de escudo")
end

-- Modos en los que 1-9/0 marcan la cartuchera (y no las tarjetas).
local BELT_MODES = { give = true, discard = true, rob = true, bonus = true, remove = true, pay_bullet = true }

function M:enter(run, seed)
    self.run = run
    self.seed = seed
    self.ev = run:event_info()
    self.heal = Reward.heal_info(run) -- curación entre duelos, antes del evento
    self.heal_t = 0
    self.mode = nil  -- nil: elegir tarjeta; give, discard, rob, bonus, remove: elegir en la cartuchera
    self.take = nil  -- bala de la oferta elegida (vendedor y diligencia)
    self.marks = {}  -- posiciones de la cartuchera marcadas
    self.pairs = {}  -- vendedor: { give = pos, take = k } ya hechos
    self.msg = nil   -- motivo si la regla rechazó la elección
    self.mx, self.my = nil, nil
end

function M:update(dt)
    self.heal_t = self.heal_t + dt
end

-- Termina la animación (lo usa --keys).
function M:skip()
    self.heal_t = Reward.HEAL_DELAY + Reward.HEAL_TIME
end

-- Cálculos sin love.* --------------------------------------------------------------------------

-- Aplica la elección a una copia de la partida. Devuelve la copia (hp, bandolier) o nil y motivo.
function M.preview(run, ev, choice)
    local copy = {
        hp = run.hp,
        character = run.character,
        weapon = run.weapon,
        mode = run.mode,
        max_hp_lost = run.max_hp_lost,
        upgrades = {},
        bandolier = Bandolier.from_data(run.bandolier:to_data()),
    }
    for id, amount in pairs(run.upgrades or {}) do copy.upgrades[id] = amount end
    local ok, why = Events.apply(copy, ev, choice)
    if not ok then return nil, why end
    return copy
end

local function names(list)
    local out = {}
    for i, id in ipairs(list) do out[i] = Text.bullet_name(id) end
    if #out <= 1 then return out[1] or "" end
    return table.concat(out, ", ", 1, #out - 1) .. " y " .. out[#out]
end

local function capital(s)
    return s:sub(1, 1):upper() .. s:sub(2)
end

-- Rectángulo de la tarjeta i de n.
function M.card_rect(i, n)
    local w = n >= 4 and 141 or (n == 3 and 188 or 240)
    local gap = n >= 4 and 12 or 18
    local x0 = math.floor(20 + (600 - (n * w + (n - 1) * gap)) / 2)
    return { x = x0 + (i - 1) * (w + gap), y = M.L.card_y, w = w, h = M.L.card_h }
end

-- Elección de asalto válida con las primeras posiciones como descarte (solo para ver la salud).
local function rob_sample(self)
    local d = {}
    -- Solo balas que pueden salir: el Plomo es fijo (D-123).
    local free = self.run.bandolier:free_positions()
    for p = 1, Events.rob_discards(self.run, self.ev) do d[p] = free[p] end
    return { rob = true, discards = d }
end

-- Primera bala de la cartuchera que admite el bonus del saloon (para ver si se puede pagar).
local function bonus_sample(self)
    local why
    for pos = 1, self.run.bandolier:size() do
        local copy, w = M.preview(self.run, self.ev, { bonus = pos })
        if copy then return copy end
        why = w
    end
    return nil, why
end

-- Primera bala de la cartuchera que admite la mejora del armero, con pago de bala (para ver si se puede pagar).
local function upgrade_sample(self, up_id)
    local b = self.run.bandolier
    local free = b:free_positions()
    if #free == 0 then return nil, "no tienes balas para pagar" end
    local copy, why = M.preview(self.run, self.ev, { upgrade = up_id, pay_bullet = free[1] })
    return copy, why
end

-- Tarjetas del evento: { kind, i, key, id | icon, title, text, enabled, state, label }.
-- state: "picked" (elegida, falta completar) o "used" (vendedor: ya cambiada).
function M:cards()
    local run, ev, list = self.run, self.ev, {}
    local hp = run.hp
    local function add(c)
        c.i = #list + 1
        c.key = tostring(c.i)
        if c.enabled == nil then c.enabled = true end
        list[#list + 1] = c
    end
    if ev.id == "vendedor" then
        for k, id in ipairs(ev.offer) do
            local used
            for _, p in ipairs(self.pairs) do if p.take == k then used = true end end
            local picked = self.take == k
            add({ kind = "offer", k = k, id = id, rarity = Text.bullet_rarity(id), title = Text.bullet_name(id):upper(),
                text = capital(Text.bullet_desc(id)) .. ".",
                enabled = used or picked or #self.pairs < Cfg.vendedor.swaps,
                state = used and "used" or (picked and "picked" or nil),
                label = used and "Cambiada" or (picked and "Elegida" or ("[" .. k .. "] Elegir")) })
        end
    elseif ev.id == "diligencia" then
        for k, id in ipairs(ev.offer) do
            local picked = self.mode == "discard" and self.take == k
            add({ kind = "take", k = k, id = id, rarity = Text.bullet_rarity(id), title = Text.bullet_name(id):upper(),
                text = capital(Text.bullet_desc(id)) .. ".", state = picked and "picked" or nil,
                label = picked and "Elegida" or ("[" .. k .. "] Coger") })
        end
        local copy = M.preview(run, ev, rob_sample(self))
        local i = #list + 1
        add({ kind = "rob", icon = "damage", title = "ASALTARLA",
            text = "Salud " .. hp .. " -> " .. (copy and copy.hp or hp) .. ". Te quedas las "
                .. #ev.offer .. " balas.",
            enabled = copy ~= nil, state = self.mode == "rob" and "picked" or nil,
            label = self.mode == "rob" and "Elegida" or ("[" .. i .. "] Asaltar") })
    elseif ev.id == "saloon" then
        local healed = M.preview(run, ev, { heal = true })
        add({ kind = "heal", icon = "heal", title = "CURARTE",
            text = (healed and healed.hp > hp)
                and ("Cura " .. Cfg.saloon.heal .. " de salud: " .. hp .. " -> " .. healed.hp .. ".")
                or "Ya tienes la salud al máximo: no cura nada.",
            label = "[1] Curar" })
        local copy, why = bonus_sample(self)
        add({ kind = "bonus", icon = "bonus", title = "PAGAR " .. Cfg.saloon.cost,
            text = copy and ("Pagas " .. Cfg.saloon.cost .. " de salud (" .. hp .. " -> " .. copy.hp .. "). La bala que elijas hará +"
                .. Cfg.saloon.bonus .. " en el duelo siguiente.") or (capital(why or "no se puede") .. "."),
            enabled = copy ~= nil, state = self.mode == "bonus" and "picked" or nil,
            label = self.mode == "bonus" and "Elegida" or "[2] Pagar" })
    elseif ev.id == "enterrador" then
        local copy, why = M.preview(run, ev, { remove = 1 })
        add({ kind = "bury", icon = "per_empty", title = "ENTERRAR",
            text = copy and "Quita una bala de tu cartuchera para siempre. No vuelve."
                or (capital(why) .. ": no puedes enterrar ninguna."),
            enabled = copy ~= nil, state = self.mode == "remove" and "picked" or nil,
            label = self.mode == "remove" and "Elegida" or "[1] Enterrar" })
    elseif ev.id == "armero" then
        local cfg = Cfg.armero
        for i, up_id in ipairs(cfg.order) do
            local up = cfg.upgrades[up_id]
            local already = run.upgrades[up_id]
            local copy_bullet, why_bullet = upgrade_sample(self, up_id)
            local copy_hp, why_hp = M.preview(run, ev, { upgrade = up_id, pay_hp = true })
            local can_pick = not already and (copy_bullet or copy_hp)
            local picked = self.mode == "pay_bullet" or self.mode == "pay_hp"
            add({ kind = "upgrade", upgrade = up_id, icon = up.effect == "damage" and "damage" or "shield",
                title = Text.bullet_name(up_id):upper() .. " +" .. up.amount,
                text = M.armero_effect(up_id) .. " hasta el final de la partida. Precio: 1 bala (la pierdes) u "
                    .. Cfg.armero.max_hp_cost .. " de salud máxima.",
                enabled = can_pick, state = picked and self.take == up_id and "picked" or (already and "used" or nil),
                label = already and "Ya tienes" or (picked and self.take == up_id and "Elegida" or ("[" .. i .. "] Elegir")) })
        end
    end
    return list
end

-- ¿Se puede marcar la posición p de la cartuchera en el modo actual?
function M:pickable(p)
    local id = self.run.bandolier:list()[p]
    if not id or not BELT_MODES[self.mode] then return false end
    -- D-123: el Plomo no se cambia ni se descarta; solo el Enterrador lo quita.
    if (self.mode == "give" or self.mode == "discard" or self.mode == "rob") and Bandolier.is_locked_id(id) then
        return false
    end
    if self.mode == "give" then
        for _, s in ipairs(self.pairs) do if s.give == p then return false end end
    elseif self.mode == "bonus" then
        return M.preview(self.run, self.ev, { bonus = p }) ~= nil
    elseif self.mode == "pay_bullet" then
        return M.preview(self.run, self.ev, { upgrade = self.take, pay_bullet = p }) ~= nil
    end
    return true
end

local function marked(self, p)
    for _, m in ipairs(self.marks) do if m == p then return true end end
    return false
end

-- Elección completa lista para confirmar, o nil.
function M:choice()
    local m, list = self.mode, self.run.bandolier:list()
    local c
    if self.ev.id == "vendedor" then
        if m ~= nil or #self.pairs == 0 then return nil end
        c = { swaps = {} }
        for i, p in ipairs(self.pairs) do c.swaps[i] = { give = p.give, take = p.take } end
    elseif m == "discard" and #self.marks == 1 then
        c = { take = self.take, discard = self.marks[1] }
    elseif m == "rob" then
        c = { rob = true, discards = { unpack(self.marks) } }
    elseif m == "bonus" and #self.marks == 1 then
        c = { bonus = self.marks[1] }
    elseif m == "remove" and #self.marks == 1 then
        c = { remove = self.marks[1] }
    elseif m == "pay_bullet" and #self.marks == 1 then
        c = { upgrade = self.take, pay_bullet = self.marks[1] }
    elseif m == "pay_hp" then
        c = { upgrade = self.take, pay_hp = true }
    end
    if c and M.preview(self.run, self.ev, c) then return c end
    return nil
end

local CONFIRM = {
    vendedor = "[Intro] Cambiar", discard = "[Intro] Coger", rob = "[Intro] Asaltar",
    bonus = "[Intro] Pagar", remove = "[Intro] Enterrar",
    pay_bullet = "[Intro] Pagar con bala", pay_hp = "[Intro] Pagar con salud",
}

-- Elementos pulsables: tarjetas, cartuchos (en un modo de cartuchera) y botones.
function M:targets()
    local L, out = M.L, {}
    local cards = self:cards()
    for _, c in ipairs(cards) do
        local r = M.card_rect(c.i, #cards)
        out[#out + 1] = { kind = "card", card = c, key = c.key, x = r.x, y = r.y, w = r.w, h = r.h }
    end
    if BELT_MODES[self.mode] then
        for p = 1, self.run.bandolier:size() do
            local r = Reward.loop_rect(p, self.run.bandolier.max)
            out[#out + 1] = { kind = "loop", pos = p, key = p <= 10 and tostring(p % 10) or nil,
                x = r.x - 2, y = r.y - 4, w = r.w + 4, h = r.h + 20 }
        end
    end
    if self.mode or #self.pairs > 0 then
        out[#out + 1] = { kind = "back", key = "backspace", label = "[Retroceso] Volver",
            x = L.back.x, y = L.back.y, w = L.back.w, h = L.back.h }
    end
    -- Botón especial para pagar con salud (armero)
    if self.mode == "pay_bullet" and M.preview(self.run, self.ev, { upgrade = self.take, pay_hp = true }) then
        out[#out + 1] = { kind = "pay_hp_switch", key = "h",
            label = "[H] Pagar con salud",
            x = L.confirm.x, y = L.confirm.y, w = L.confirm.w, h = L.confirm.h }
    end
    if self:choice() then
        out[#out + 1] = { kind = "confirm", key = "return",
            label = CONFIRM[self.ev.id == "vendedor" and "vendedor" or self.mode],
            x = L.confirm.x, y = L.confirm.y, w = L.confirm.w, h = L.confirm.h }
    end
    out[#out + 1] = { kind = "go", key = "space", label = "[Espacio] Seguir",
        x = L.go.x, y = L.go.y, w = L.go.w, h = L.go.h }
    return out
end

-- Acciones ---------------------------------------------------------------------------------------

local function go_reward(self)
    Screens.switch(Reward, self.run, self.seed, { after_event = true })
end

function M:apply(choice)
    local ok, why = self.run:choose_event(choice)
    if not ok then
        self.msg = why
        return
    end
    go_reward(self)
end

function M:go()
    self.run:skip_event()
    go_reward(self)
end

local function set_mode(self, mode, take)
    self.mode, self.take, self.marks, self.msg = mode, take, {}, nil
end

function M:press_card(c)
    if not c.enabled then return end
    local kind = c.kind
    if kind == "offer" then
        if c.state == "used" then return end
        if c.state == "picked" then return set_mode(self, nil, nil) end
        return set_mode(self, "give", c.k)
    elseif kind == "take" then
        if M.preview(self.run, self.ev, { take = c.k }) then return self:apply({ take = c.k }) end
        return set_mode(self, "discard", c.k) -- cartuchera llena: falta la que sale
    elseif kind == "rob" then
        return set_mode(self, "rob", nil)
    elseif kind == "heal" then
        return self:apply({ heal = true })
    elseif kind == "bonus" then
        return set_mode(self, "bonus", nil)
    elseif kind == "bury" then
        return set_mode(self, "remove", nil)
    elseif kind == "upgrade" then
        if c.state == "used" then return end
        if c.state == "picked" then return set_mode(self, nil, nil) end
        -- Ofrecer pago con bala o salud; por defecto pago con bala
        return set_mode(self, "pay_bullet", c.upgrade)
    end
end

function M:press_loop(p)
    if not self:pickable(p) then return end
    self.msg = nil
    if self.mode == "give" then
        self.pairs[#self.pairs + 1] = { give = p, take = self.take }
        self.mode, self.take = nil, nil
    elseif self.mode == "rob" then
        for i, m in ipairs(self.marks) do
            if m == p then return table.remove(self.marks, i) end
        end
        local need = Events.rob_discards(self.run, self.ev)
        if need == 0 then return end
        if #self.marks >= need then table.remove(self.marks, 1) end
        self.marks[#self.marks + 1] = p
    elseif self.mode == "pay_bullet" then
        self.marks = { p }
    else
        self.marks = { p }
    end
end

function M:back()
    self.msg = nil
    if self.mode == "give" then
        self.mode, self.take = nil, nil
    elseif self.mode == "pay_hp" then
        set_mode(self, "pay_bullet", self.take)
    elseif self.mode and #self.marks > 0 then
        table.remove(self.marks)
    elseif self.mode then
        set_mode(self, nil, nil)
    elseif #self.pairs > 0 then
        table.remove(self.pairs)
    end
end

function M:activate(t)
    Sfx.play("ui")
    if t.kind == "card" then
        self:press_card(t.card)
    elseif t.kind == "loop" then
        self:press_loop(t.pos)
    elseif t.kind == "back" then
        self:back()
    elseif t.kind == "pay_hp_switch" then
        set_mode(self, "pay_hp", self.take)
    elseif t.kind == "confirm" then
        self:apply(self:choice())
    elseif t.kind == "go" then
        self:go()
    end
end

function M:escape()
    require("src.ui.abandon").ask(self.run, self.seed)
end

function M:keypressed(key)
    if key == "kpenter" then key = "return" end
    -- En un modo de cartuchera los números marcan cartuchos, no tarjetas.
    local belt = BELT_MODES[self.mode]
    for _, t in ipairs(self:targets()) do
        if t.key == key and not (belt and t.kind == "card") then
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

-- Texto del recuadro de abajo: qué falta o qué va a pasar.
function M:info()
    if self.msg then return capital(self.msg) .. ".", "sello" end
    local run, ev, list = self.run, self.ev, self.run.bandolier:list()
    local m = self.mode
    local c = self:choice()
    local after = c and M.preview(run, ev, c)
    if ev.id == "vendedor" then
        if m == "give" then
            return "Elige qué bala tuya das a cambio de " .. Text.bullet_name(ev.offer[self.take])
                .. ": 1-9 y 0, o clic en un cartucho.", "sello"
        end
        if #self.pairs == 0 then
            return "Elige una bala del vendedor (1-" .. #ev.offer .. ") y después la tuya que das a cambio.", "tinta_suave"
        end
        local parts = {}
        for i, p in ipairs(self.pairs) do
            parts[i] = "das " .. Text.bullet_name(list[p.give]) .. " por " .. Text.bullet_name(ev.offer[p.take])
        end
        local more = #self.pairs < Cfg.vendedor.swaps and " Puedes cambiar otra." or ""
        return capital(table.concat(parts, "; ")) .. "." .. more, "tinta"
    elseif m == "discard" then
        if #self.marks == 0 then
            return "Cartuchera llena: elige qué bala sale para coger " .. Text.bullet_name(ev.offer[self.take]) .. ".", "sello"
        end
        return "Sale " .. Text.bullet_name(list[self.marks[1]]) .. " y entra "
            .. Text.bullet_name(ev.offer[self.take]) .. ".", "tinta"
    elseif m == "rob" then
        local need = Events.rob_discards(run, ev)
        if after then
            local out = {}
            for i, p in ipairs(self.marks) do out[i] = list[p] end
            return "Salud " .. run.hp .. " -> " .. after.hp .. ". Te quedas " .. names(ev.offer) .. "."
                .. (#out > 0 and (" Salen " .. names(out) .. ".") or ""), "tinta"
        end
        return "No caben las " .. #ev.offer .. ": marca " .. need .. " balas que salen ("
            .. #self.marks .. " de " .. need .. ").", "sello"
    elseif m == "bonus" then
        if after then
            return Text.bullet_name(list[c.bonus]) .. " (bala " .. c.bonus .. "): +" .. Cfg.saloon.bonus
                .. " en el duelo siguiente, solo en esta copia, esté donde esté en el tambor. Salud " .. run.hp .. " -> " .. after.hp .. ".", "tinta"
        end
        return "Elige la bala que hará +" .. Cfg.saloon.bonus .. " en el duelo siguiente. Las grises no tienen número que subir.", "sello"
    elseif m == "remove" then
        if after then
            return "Enterrarás " .. Text.bullet_name(list[self.marks[1]]) .. ". No vuelve.", "tinta"
        end
        return "Elige la bala que se entierra: 1-9 y 0, o clic en un cartucho.", "sello"
    elseif m == "pay_bullet" then
        if after then
            local up = Cfg.armero.upgrades[self.take]
            return "Entregas " .. Text.bullet_name(list[self.marks[1]]) .. " (la pierdes). " .. M.armero_effect(self.take)
                .. " hasta el final de la partida.", "tinta"
        end
        return "Elige la bala que entregas: 1-9 y 0, o clic. O pulsa H para bajar tu salud máxima " .. Cfg.armero.max_hp_cost .. ".", "sello"
    elseif m == "pay_hp" then
        if after then
            local up = Cfg.armero.upgrades[self.take]
            return "Salud máxima " .. Health.max(run) .. " -> " .. Health.max(after) .. " (para siempre). "
                .. M.armero_effect(self.take) .. " hasta el final de la partida.", "tinta"
        end
        return "Bajas tu salud máxima " .. Cfg.armero.max_hp_cost .. ". Pulsa Intro para confirmar o Retroceso para volver.", "sello"
    end
    return "Elige una opción, o pulsa Espacio para seguir sin hacer nada.", "tinta_suave"
end

-- Dibujo ----------------------------------------------------------------------------------------

local function draw_card(self, F, c, n)
    local r = M.card_rect(c.i, n)
    local hover = Style.inside(r, self.mx, self.my)
    local picked = c.state == "picked"
    local dim = not c.enabled or c.state == "used"
    local lit = picked or (hover and not dim)
    local bullet = c.id and c.rarity
    if bullet then
        -- Bala del vendedor o de la diligencia: marco y nombre de su rareza (Spec 014 R4.7).
        Style.rarity_card(r, c.rarity, lit)
    else
        Style.card(r, lit and "sello" or (dim and "papel_quemado" or "tinta"), lit and 2 or 1)
    end
    local tint = dim and Palette.papel_osc or nil
    -- Tarjetas estrechas (4): icono pequeño y texto a todo el ancho bajo el título, para que una
    -- frase de 3 líneas no quede bajo el botón (M1).
    local narrow = r.w < 160
    local s, tx = narrow and 1 or 2, narrow and 24 or 36
    if bullet then
        Reward.card_text(F, r, c.id, c.title, c.text, c.rarity, dim)
    elseif c.id then
        Sprites.draw("cart_" .. c.id, r.x + 10, r.y + 10, s, tint)
    else
        Sprites.draw("icon_" .. c.icon, r.x + 9, r.y + 12, s, tint)
    end
    if not bullet then
        local font = F.name:getWidth(c.title) <= r.w - tx - 10 and F.name or F.body
        love.graphics.setFont(font)
        Style.color(dim and "papel_quemado" or "tinta")
        love.graphics.print(c.title, r.x + tx, r.y + 10)
        love.graphics.setFont(F.body)
        Style.color(dim and "papel_quemado" or "tinta_suave")
        if narrow then
            Style.wrap(c.text, r.x + 8, r.y + 32, r.w - 16, "left")
        else
            Style.wrap(c.text, r.x + 36, r.y + 30, r.w - 46, "left")
        end
    end
    -- botón bajo: deja 4 líneas de texto (las tarjetas de 4 son estrechas)
    local b = { label = c.label, x = r.x + (r.w - 110) / 2, y = r.y + r.h - 19, w = 110, h = 17 }
    Style.button(b, F.body, hover and not dim and not picked, not dim and not picked)
end

local function draw_belt(self, F)
    local run, B = self.run, Reward.L.belt
    local list = run.bandolier:list()
    local in_drum = Reward.in_drum(list, run.bullets)
    local given = {}
    for _, p in ipairs(self.pairs) do given[p.give] = p.take end
    love.graphics.setFont(F.body)
    Style.color("tinta")
    love.graphics.print("Tu cartuchera: " .. #list .. " de " .. run.bandolier.max .. " balas", 20, 192)
    Style.color("tinta_suave")
    love.graphics.printf("Número gris y subrayado: está en el tambor", 20, 192, 600, "right")

    Style.color("madera_osc")
    love.graphics.rectangle("fill", B.x + 2, B.y + 2, B.w, B.h)
    Style.color("madera")
    love.graphics.rectangle("fill", B.x, B.y, B.w, B.h)
    local belt = BELT_MODES[self.mode]
    local hover
    if belt and self.mx then
        for p = 1, #list do
            local r = Reward.loop_rect(p, run.bandolier.max)
            if Style.inside({ x = r.x - 2, y = r.y - 4, w = r.w + 4, h = r.h + 20 }, self.mx, self.my) then hover = p end
        end
    end
    for p = 1, run.bandolier.max do
        local r = Reward.loop_rect(p, run.bandolier.max)
        Style.color("madera_osc")
        love.graphics.rectangle("fill", r.x - 1, r.y - 1, r.w + 2, r.h + 2)
        local id = list[p]
        if id then
            local off = belt and not self:pickable(p) and not marked(self, p)
            if given[p] then
                -- vendedor: se ve ya la bala que entra
                Sprites.draw("cart_" .. self.ev.offer[given[p]], r.x, r.y, 2)
            else
                Sprites.draw("cart_" .. id, r.x, r.y, 2, off and Palette.papel_quemado or nil)
            end
            local sel = marked(self, p) or given[p]
            if self.mode == "bonus" and marked(self, p) then -- Spec 016 R3.2: la copia elegida lleva su marca
                Sprites.draw_number("+" .. Cfg.saloon.bonus, r.x + 8, B.y - 11, 2, Palette.sello)
            end
            if sel or (hover == p and not off) then
                Style.color(sel and "sello" or "laton_claro")
                love.graphics.setLineStyle("rough")
                love.graphics.setLineWidth(2)
                love.graphics.rectangle("line", r.x - 3, r.y - 3, r.w + 6, r.h + 6)
                love.graphics.setLineWidth(1)
            end
            love.graphics.setFont(F.body)
            Style.color(sel and "sello" or (in_drum[p] and "papel_quemado" or "tinta"))
            love.graphics.printf(p <= 10 and tostring(p % 10) or "", r.x - 6, B.y + B.h + 2, r.w + 12, "center")
            -- M3: además del gris, subrayado (el gris solo casi no se distingue del negro).
            if in_drum[p] then
                Style.color("tinta_suave")
                love.graphics.rectangle("fill", r.x + r.w / 2 - 5, B.y + B.h + 14, 10, 2)
            end
        end
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    local run, T = self.run, M.TEXT[self.ev.id]
    Style.poster()

    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    love.graphics.print("Evento del camino: sale tras cada 2 victorias y, a veces, entre medias.", 20, 326)
    love.graphics.setFont(F.title)
    Style.color("sello")
    love.graphics.printf(T.title, 0, 16, Canvas.W, "center")

    -- salud: la curación entre duelos se ve aquí (la recompensa ya no la repite)
    local h, bar = self.heal, Reward.L.heal
    bar = { x = bar.x, y = 44, w = bar.w, h = bar.h }
    Style.health_bar(bar, Reward.heal_shown(h, self.heal_t), h.max, F.body, h.before)
    local label = Reward.heal_label(h)
    local gain_font = h.gain > 0 and F.name or F.body
    love.graphics.setFont(gain_font)
    Style.color(h.gain > 0 and "cura" or "tinta_suave")
    love.graphics.print(label, bar.x + bar.w + 8, bar.y + math.floor((bar.h - gain_font:getHeight()) / 2))
    love.graphics.setFont(F.body)
    Style.color("tinta")
    -- Alineado a la derecha: los nombres largos ("El Capitán del Riel") se salían del cartel.
    love.graphics.printf(Reward.next_rival_label(run), 340, 44, Canvas.W - 24 - 340, "right")

    Style.color("tinta")
    love.graphics.printf(T.phrase, 0, 61, Canvas.W, "center")
    Style.color("tinta_suave")
    love.graphics.printf(T.rule(), 0, 73, Canvas.W, "center")

    local cards = self:cards()
    for _, c in ipairs(cards) do draw_card(self, F, c, #cards) end
    draw_belt(self, F)

    local I = M.L.info
    local text, ink = self:info()
    Style.card(I, "tinta", 1)
    love.graphics.setFont(F.body)
    Style.color(ink)
    Style.wrap(text, I.x + 8, I.y + 4, I.w - 16, "left")

    for _, t in ipairs(self:targets()) do
        if t.kind == "back" or t.kind == "confirm" or t.kind == "go" or t.kind == "pay_hp_switch" then
            Style.button(t, F.body, Style.inside(t, self.mx, self.my))
        end
    end

    Style.color("blanco")
    Canvas.finish()
end

return M
