-- Cola de animación del duelo. Reproduce en orden los eventos que devuelven las reglas, con
-- tiempos y efectos (giro del tambor, nombre de la bala, números flotantes, sacudida).
-- No calcula reglas ni toca el duelo (R8.6): lleva un "modelo mostrado" (salud, escudo,
-- quemadura, mechas, puntero) que solo cambia con los datos de cada evento, y al vaciarse la
-- cola se iguala al estado real con sync(). Sin love.*: se prueba en tests/test_anim.lua.
--
-- Uso desde la pantalla:
--   local a = Anim.new(); a:reset(duelo)        -- antes de reproducir los eventos de Duel.new
--   a:push(eventos, lineas, inicios)            -- lineas/inicios de Text.describe
--   a:update(dt); if not a:busy() then a:sync(duelo) end
-- a.on_line(linea) se llama cuando empieza el evento de esa línea del registro.
-- a.on_step(evento) se llama al empezar cada evento (tras sus líneas), también al saltar con finish().
-- a.on_spin(tipo, lado, recámara) se llama durante un giro de ruleta: tipo "tick" por cada
-- recámara que pasa bajo el puntero y "stop" cuando para en la recámara de las reglas.
local Text = require("src.ui.text")
local SpinData = require("src.data.spin")
local Figures = require("src.data.figures")

local M = {}
M.__index = M

-- Pose del pistolero de cada lado (Spec 006, R1.3 y R1.4): sale solo de los eventos. fire al
-- disparar una bala, hit al recibir daño, reload al recargar; win y dead al terminar el duelo.
-- Las poses sin bucle vuelven a idle al acabar, salvo dead y win, que se quedan.
M.POSE_STAYS = { dead = true, win = true }

local function pose_duration(name)
    local d = 0
    for _, fr in ipairs(Figures.poses[name].frames) do d = d + fr.dur end
    return d
end

-- Duración de cada paso de la cola, en segundos. Presentación, no balance.
-- Los giros salen de src/data/spin.lua (duración y vueltas).
M.STEP = {
    spin = SpinData.voluntary.dur,
    spin_start = SpinData.start.dur,
    spin_chosen = SpinData.chosen.dur,
    spin_options = 0.30,
    turn_player = 0.15,
    turn_rival = 0.35,
    fire = 0.45,
    trait = 0.35,
    damage = 0.40,
    damage_big = 0.55,   -- 4 o más de daño: algo más de pausa
    click = 0.45,
    shield = 0.40,
    shield_lost = 0.30,
    burn = 0.35,
    fuse = 0.40,
    fuse_tick = 0.30,
    win = 0.50,
    spent = 0,          -- recámara gastada: se ve el casquillo al llegar el evento, sin pausa
    reload = 0.40,      -- recarga: pausa antes del giro (la animación propia es la tarea 10)
    incident_warn = 0.90, -- suceso (Spec 012 R2.10): pausa para ver el cartel
    incident_choice = 0.20,
    incident_pay = 0.35,
    hp_loss = 0.40,     -- pérdida de salud del suceso (no es daño)
    combo = 0.45,       -- combo (Spec 012 R3.8): pausa para leer su nombre
    shield_break = 0.35,
    pointer_skip = 0.35,
    lever = 0.45,       -- palanca (Spec 013 R4.8): pausa para ver la recámara saltada
    cut = 0.45,         -- Corte de El Tahúr (Spec 015 R4.2): pausa para ver dónde queda el puntero
    lasso_resist = 0.40, -- Respiro (Spec 015 R1.3): pausa para leer que el Lazo no sujeta
    first_turn_limit = 0.40, -- primer turno (Spec 015 R2.3): pausa para leer el rótulo
}
M.BIG_HIT = 4
M.ADVANCE = { delay = 0.15, dur = 0.25 } -- el tambor pasa a la recámara siguiente tras disparar
M.FLOAT_LIFE = 1.1
M.LANDED_LIFE = 1.4 -- segundos que se resalta la recámara donde se para un giro (Spec 009 R4.3)
M.NAME_LIFE = 0.9
M.TRAUMA_DECAY = 1.6 -- por segundo
M.MAX_DT = 1 / 20

local function copy_fuses(list)
    local out = {}
    for i, f in ipairs(list) do out[i] = { turns = f.turns, damage = f.damage } end
    return out
end

-- slots[i] = bala cargada (false = vacía) y spent[i] = true si está gastada, como en el tambor.
local function snapshot(f)
    local cyl = f.cylinder
    local slots, spent = {}, {}
    for i = 1, cyl:size() do
        slots[i] = cyl:get(i) or false
        spent[i] = cyl:is_spent(i)
    end
    return {
        slots = slots,
        spent = spent,
        hp = f.hp,
        max_hp = f.max_hp,
        shield = f.shield,
        barrel = f.barrel or 0, -- Barril de Juana (Spec 016 R7)
        burn_turns = f.burn_turns,
        fuses = copy_fuses(f.fuses),
        next_bonus = f.next_bonus,
        dodge = f.dodge or false,
        lassoed = f.lassoed or false,
        lasso_free = f.lasso_free or false, -- Respiro (Spec 015 R1.3): el Lazo que le llegue no le sujeta
        pointer = f.cylinder.pointer,
    }
end

-- self.sizes[side]: recámaras del tambor de cada lado (capacidad de su arma), fijadas en reset().
-- Cada lado puede llevar un arma distinta (Spec 009 R1).
local function wrap(self, i, side)
    return (i - 1) % self.sizes[side] + 1
end

-- Curva de frenado de la ruleta: 0 -> 0, 1 -> 1, creciente y con velocidad decreciente.
function M.ease_out(x)
    if x <= 0 then return 0 elseif x >= 1 then return 1 end
    return 1 - (1 - x) ^ SpinData.ease_power
end

function M.new()
    local self = setmetatable({}, M)
    self.queue = {}
    self.step = nil
    self.time = 0
    self.trauma = 0
    self.floaters = {}
    self.on_line = nil
    return self
end

-- Empieza un duelo nuevo. Los tambores se muestran en la recámara 1 (como los crea Cylinder.new)
-- y los eventos de giro iniciales los llevan a su sitio.
function M:reset(duel)
    self.queue, self.step, self.floaters, self.trauma = {}, nil, {}, 0
    self.sizes = { player = duel.player.cylinder:size(), rival = duel.rival.cylinder:size() }
    self.landed = {} -- [side] = { slot, t }: dónde acaba de pararse un giro (Spec 009 R4.3)
    self.shown = { player = snapshot(duel.player), rival = snapshot(duel.rival) }
    self.rot, self.tween, self.spinning, self.flash, self.muzzle = {}, {}, {}, {}, {}
    self.bar, self.ghost, self.ghost_hold, self.fuse_cursor = {}, {}, {}, {}
    self.kick, self.ticks = {}, {}
    self.pose = {}
    for _, side in ipairs({ "player", "rival" }) do
        self.pose[side] = { name = "idle", t = 0 }
        self.shown[side].pointer = 1
        self.rot[side] = 1
        self.kick[side], self.ticks[side] = 0, 0
        self.flash[side], self.muzzle[side] = 0, 0
        self.bar[side] = self.shown[side].hp
        self.ghost[side] = self.shown[side].hp
        self.ghost_hold[side] = 0
        self.fuse_cursor[side] = 1
    end
    self.actor = "player"
    self.winner = nil
    -- Suceso mostrado (Spec 012 R2.10): { id, fresh, paid = { [side] = true } } desde su aviso;
    -- fresh mientras dura el turno del aviso. Solo cambia con los eventos.
    self.incident = nil
end

-- Encola eventos. lines/starts (opcionales) vienen de Text.describe(events): la línea k se
-- anuncia cuando empieza el evento starts[k].
function M:push(events, lines, starts)
    local by_event = {}
    for k, line in ipairs(lines or {}) do
        local i = starts[k]
        by_event[i] = by_event[i] or {}
        table.insert(by_event[i], line)
    end
    for i, ev in ipairs(events) do
        self.queue[#self.queue + 1] = { ev = ev, lines = by_event[i] }
    end
end

function M:busy()
    if self.step or #self.queue > 0 then return true end
    for _, tw in pairs(self.tween) do
        if tw then return true end
    end
    return false
end

-- Duración que falta, sin contar los efectos que siguen tras el último paso.
function M:remaining()
    local total = self.step and (self.step.dur - self.step.t) or 0
    for _, item in ipairs(self.queue) do total = total + M.step_duration(item.ev) end
    return total
end

function M.step_duration(ev)
    local S = M.STEP
    local t = ev.type
    if t == "spin" then
        if ev.chosen or ev.held then return S.spin_chosen end
        return ev.spins_left and S.spin or S.spin_start
    elseif t == "turn" then
        return ev.who == "rival" and S.turn_rival or S.turn_player
    elseif t == "damage" then
        return ev.amount >= M.BIG_HIT and S.damage_big or S.damage
    end
    return S[t] or 0.3
end

-- Efectos ---------------------------------------------------------------------------------------

-- kind: "name", "damage", "absorbed", "shield", "click", "status", "trait".
-- Se guardan por orden de llegada; duel_view.lua los apila encima del pistolero de su lado.
function M:float(side, kind, text, bullet)
    self.floaters[#self.floaters + 1] = {
        side = side, kind = kind, text = text, bullet = bullet, age = 0,
        life = kind == "name" and M.NAME_LIFE or M.FLOAT_LIFE,
    }
end

function M:add_trauma(x)
    self.trauma = math.min(1, self.trauma + x)
end

-- Desplazamiento de la sacudida (trauma al cuadrado, senos de frecuencias distintas).
function M:shake(max_x, max_y)
    local s = self.trauma * self.trauma
    return max_x * s * math.sin(self.time * 51), max_y * s * math.sin(self.time * 69 + 1.3)
end

-- Gira el tambor de `side` hasta `slot`; laps vueltas completas extra. roulette = true para los
-- giros de ruleta: avisan por on_spin de cada recámara que pasa y de la parada.
function M:rotate(side, slot, dur, laps, delay, roulette)
    local old = self.tween[side]
    if old then self.rot[side] = old.to end -- termina el giro anterior
    local from = self.rot[side]
    local size = self.sizes[side]
    local delta = (slot - wrap(self, from, side)) % size + size * (laps or 0)
    self.tween[side] = {
        from = from, to = from + delta, t = 0, dur = dur, delay = delay or 0,
        spin = (laps or 0) > 0, roulette = roulette, passed = math.floor(from),
    }
    self.spinning[side] = (laps or 0) > 0
end

-- Giro de ruleta hasta `slot` con la duración y las vueltas de src/data/spin.lua.
function M:roulette(side, slot, kind)
    local cfg = SpinData[kind]
    self:rotate(side, slot, cfg.dur, cfg.laps, 0, true)
end

local function spin_signal(self, kind, side, slot)
    if kind == "tick" then
        self.ticks[side] = self.ticks[side] + 1
        self.kick[side] = 1
    end
    if self.on_spin and not self.silent then self.on_spin(kind, side, slot) end
end

-- Avisa de las recámaras que han pasado bajo el puntero hasta `upto` (sin contar la final).
local function emit_ticks(self, side, tw, upto)
    local last = math.min(upto, tw.to - 1)
    while tw.passed < last do
        tw.passed = tw.passed + 1
        spin_signal(self, "tick", side, wrap(self, tw.passed, side))
    end
end

-- Balas cargadas y sin gastar en el modelo mostrado de `side` (contador "Balas: N de M").
function M:live_count(side)
    local f, n = self.shown[side], 0
    for i = 1, self.sizes[side] do
        if f.slots[i] and not f.spent[i] then n = n + 1 end
    end
    return n
end

-- Puntero que decide qué recámaras se ven: el anterior mientras el tambor se mueve.
function M:view_pointer(side)
    local tw = self.tween[side]
    if tw then return wrap(self, tw.from, side) end
    return self.shown[side].pointer
end

-- Paso de un evento ------------------------------------------------------------------------------

local function other(side)
    return side == "player" and "rival" or "player"
end

-- Pone la pose de un lado desde el principio. Un pistolero muerto no cambia de pose.
function M:set_pose(side, name)
    local p = self.pose[side]
    if p.name == "dead" and name ~= "dead" then return end
    p.name, p.t = name, 0
end

function M:apply(ev)
    local t = ev.type
    local sh = self.shown
    if t == "spin" then
        sh[ev.who].pointer = ev.slot
        if ev.chosen or ev.held then -- elegido o sin girar (Spec 012 R4.1): no hay ruleta
            self:roulette(ev.who, ev.slot, "chosen")
        else
            self:roulette(ev.who, ev.slot, ev.spins_left and "voluntary" or "start")
        end
    elseif t == "turn" then
        self.actor = ev.who
        self.fuse_cursor[ev.who] = 1
        if self.incident then self.incident.fresh = false end
    elseif t == "spent" then
        sh[ev.who].spent[ev.slot] = true
        if ev.incident then self:float(ev.who, "status", "gastada") end
    elseif t == "incident_warn" then
        self.incident = { id = ev.id, fresh = true, paid = {} }
        self:float("player", "status", "suceso")
        self:float("rival", "status", "suceso")
    elseif t == "incident_pay" then
        if self.incident then self.incident.paid[ev.who] = true end
    elseif t == "hp_loss" then
        -- No es daño: sin pose de impacto; la barra baja con su rastro y un destello.
        local f = sh[ev.who]
        f.hp = math.max(0, f.hp - ev.amount)
        self:float(ev.who, "loss", "-" .. ev.amount .. " salud")
        if ev.amount > 0 then
            self.flash[ev.who] = 1
            self.ghost_hold[ev.who] = 0.35
            self:add_trauma(0.15)
        end
    elseif t == "reload" then
        local f = sh[ev.who]
        for i = 1, self.sizes[ev.who] do
            f.slots[i] = ev.bullets[i] or false
            f.spent[i] = false
        end
        f.lasso_free = false -- la recarga acaba el respiro del Lazo
        self:float(ev.who, "status", "recarga")
        self:set_pose(ev.who, "reload")
    elseif t == "fire" then
        sh[ev.who].pointer = wrap(self, ev.slot + 1, ev.who)
        self:float(ev.who, "name", Text.bullet_name(ev.bullet), ev.bullet)
        if ev.lassoed then sh[ev.who].lassoed = false else sh[ev.who].lasso_free = false end
        if ev.bullet and not ev.lassoed then -- vacía o enlazada: sin fogonazo ni sacudida, solo el clic
            self.muzzle[ev.who] = 1
            self:add_trauma(0.12)
            self:set_pose(ev.who, "fire")
        end
        self:rotate(ev.who, wrap(self, ev.slot + 1, ev.who), M.ADVANCE.dur, 0, M.ADVANCE.delay)
    elseif t == "trait" then
        local label = "x2: otra vez"
        if ev.trait == "chain_bonus" then
            label = "Cadena +" .. tostring(ev.amount)
        elseif ev.trait == "free_forced_reload" then
            label = "Sigue tu turno"
        elseif ev.trait == "cross_rounds" then
            if ev.kind == "barrel" then label = "Barril +" .. tostring(ev.amount)
            elseif ev.kind == "shield" then label = "Desastre: +" .. tostring(ev.amount) .. " escudo"
            else label = "Desastre: +" .. tostring(ev.amount) .. " daño" end
        end
        self:float(ev.who, "trait", label)
    elseif t == "damage" then
        local f = sh[ev.target]
        local barrel = ev.barrel_absorbed or 0
        f.shield = math.max(0, f.shield - (ev.absorbed - barrel))
        f.barrel = math.max(0, (f.barrel or 0) - barrel)
        f.hp = math.max(0, f.hp - ev.amount)
        if ev.dodged then
            f.dodge = false
            self:float(ev.target, "status", "esquiva")
        end
        if ev.absorbed > 0 then
            self:float(ev.target, "absorbed", "-" .. ev.absorbed .. (barrel > 0 and (ev.absorbed == barrel and " Barril" or " escudo y Barril") or " escudo"))
        end
        if not ev.dodged and (ev.amount > 0 or ev.absorbed == 0) then
            self:float(ev.target, "damage", "-" .. ev.amount)
        end
        if ev.amount > 0 then
            self:set_pose(ev.target, "hit")
            self.flash[ev.target] = 1
            self.ghost_hold[ev.target] = 0.35
            local base = ev.target == "player" and 0.30 or 0.20
            self:add_trauma(base + 0.08 * ev.amount)
        end
        if ev.cause == "burn" then
            f.burn_turns = ev.turns_left or math.max(0, f.burn_turns - 1)
        elseif ev.cause == "fuse" then
            local src = ev.source or other(ev.target)
            table.remove(sh[src].fuses, self.fuse_cursor[src])
        end
    elseif t == "click" then
        local who = ev.source or self.actor
        self:float(who, "click", ev.lasso and "clic: lazo" or "clic")
        if ev.lasso then sh[who].lasso_free = true end -- suelto hasta su siguiente disparo real
    elseif t == "shield" then
        sh[ev.target].shield = sh[ev.target].shield + ev.amount
        self:float(ev.target, "shield", "+" .. ev.amount .. " escudo")
    elseif t == "barrel" then
        -- Barril de Juana (Spec 016 R7): sube con su Plomo.
        sh[ev.target].barrel = (sh[ev.target].barrel or 0) + ev.amount
    elseif t == "barrel_lost" then
        sh[ev.target].barrel = 0
        self:float(ev.target, "status", "pierde el Barril")
    elseif t == "dodge" then
        sh[ev.target].dodge = true
        self:float(ev.target, "status", ev.already and "ya esquiva" or "esquiva lista")
    elseif t == "heal" then
        local f = sh[ev.target]
        f.hp = math.min(f.max_hp, f.hp + ev.amount)
        self:float(ev.target, "heal", "+" .. ev.amount .. " salud")
    elseif t == "lasso" then
        sh[ev.target].lassoed = true
        self:float(ev.target, "status", "enlazado")
    elseif t == "lasso_resist" then
        -- Respiro (Spec 015 R1.3, D-166): el Lazo hace su daño pero no sujeta.
        self:float(ev.target, "status", "se suelta")
    elseif t == "first_turn_limit" then
        -- Primer turno (Spec 015 R2.3, D-167): quien empieza solo dispara una recámara.
        self:float(ev.who, "status", "un solo disparo")
    elseif t == "shield_lost" then
        sh[ev.target].shield = 0
        self:float(ev.target, "status", "pierde el escudo")
    elseif t == "combo" then
        -- Combo (Spec 012 R3.8): su nombre sobre el tirador.
        self:float(ev.who, "trait", Text.combo_name(ev.combo))
    elseif t == "shield_break" then
        sh[ev.target].shield = 0
        sh[ev.target].barrel = 0 -- el Nudo quita también el Barril (Spec 016 R7.4)
        self:float(ev.target, "absorbed", "-" .. ev.amount .. " escudo")
    elseif t == "pointer_skip" then
        -- Salto de plata: el tambor avanza hasta la recámara a la que salta el puntero.
        sh[ev.who].pointer = wrap(self, ev.to, ev.who)
        self:rotate(ev.who, wrap(self, ev.to, ev.who), M.ADVANCE.dur, 0, 0)
    elseif t == "lever" then
        -- Palanca (Spec 013 R4.8): la recámara saltada queda gastada (si tenía bala), parpadea como
        -- la de un giro y el tambor pasa a la siguiente.
        local f = sh[ev.who]
        if ev.bullet then f.spent[ev.slot] = true end
        f.pointer = wrap(self, ev.slot + 1, ev.who)
        self.landed[ev.who] = { slot = ev.slot, t = 0 }
        self:float(ev.who, "status", "palanca")
        self:rotate(ev.who, wrap(self, ev.slot + 1, ev.who), M.ADVANCE.dur, 0, M.ADVANCE.delay)
    elseif t == "cut" then
        -- Corte de El Tahúr (Spec 015 R4.2): el tambor pasa a la recámara elegida sin disparar; con
        -- caños independientes solo el rótulo.
        if not ev.swap then
            sh[ev.who].pointer = wrap(self, ev.to, ev.who)
            self.landed[ev.who] = { slot = ev.to, t = 0 }
            self:rotate(ev.who, wrap(self, ev.to, ev.who), M.ADVANCE.dur, 0, M.ADVANCE.delay)
        end
        self:float(ev.who, "status", "corte")
    elseif t == "burn" then
        sh[ev.target].burn_turns = ev.turns
        self:float(ev.target, "status", "quemado")
    elseif t == "fuse" then
        local src = ev.source or other(ev.target)
        if ev.capped then
            self:float(src, "status", "no prende")
        else
            table.insert(sh[src].fuses, { turns = ev.turns, damage = ev.amount })
            self:float(src, "status", "mecha encendida")
        end
    elseif t == "fuse_tick" then
        local list = sh[ev.source].fuses
        local i = self.fuse_cursor[ev.source]
        if list[i] then list[i].turns = ev.turns_left end
        self.fuse_cursor[ev.source] = i + 1
    elseif t == "win" then
        self.winner = ev.who
        self:set_pose(ev.who, "win")
        self:set_pose(other(ev.who), ev.tiebreak and "idle" or "dead")
    end
end

local function start_next(self)
    local item = table.remove(self.queue, 1)
    if not item then
        self.step = nil
        return
    end
    self.step = { ev = item.ev, t = 0, dur = M.step_duration(item.ev) }
    self:apply(item.ev)
    if self.on_event and not self.silent then self.on_event(item.ev) end
    if item.lines and self.on_line then
        for _, line in ipairs(item.lines) do self.on_line(line) end
    end
    if self.on_step then self.on_step(item.ev) end -- también al saltar la animación
end

-- Avanza efectos y cola.
function M:update(dt)
    dt = math.min(dt, M.MAX_DT)
    self.time = self.time + dt
    self.trauma = math.max(0, self.trauma - M.TRAUMA_DECAY * dt)

    for side, tw in pairs(self.tween) do
        if tw then
            if tw.delay > 0 then
                tw.delay = tw.delay - dt
            else
                tw.t = tw.t + dt
                if tw.t >= tw.dur then
                    self.rot[side] = wrap(self, tw.to, side)
                    self.tween[side] = false
                    self.spinning[side] = false
                    if tw.roulette then
                        emit_ticks(self, side, tw, tw.to)
                        spin_signal(self, "stop", side, wrap(self, tw.to, side))
                        self.landed[side] = { slot = wrap(self, tw.to, side), t = 0 }
                    end
                else
                    self.rot[side] = tw.from + (tw.to - tw.from) * M.ease_out(tw.t / tw.dur)
                    if tw.roulette then emit_ticks(self, side, tw, math.floor(self.rot[side])) end
                end
            end
        end
    end

    for _, side in ipairs({ "player", "rival" }) do
        local p = self.pose[side]
        p.t = p.t + dt
        if not M.POSE_STAYS[p.name] and not Figures.poses[p.name].loop and p.t >= pose_duration(p.name) then
            p.name, p.t = "idle", 0
        end
        self.kick[side] = math.max(0, self.kick[side] - dt * SpinData.kick_decay)
        self.flash[side] = math.max(0, self.flash[side] - dt * 4)
        self.muzzle[side] = math.max(0, self.muzzle[side] - dt * 5)
        local l = self.landed[side]
        if l then
            l.t = l.t + dt
            if l.t >= M.LANDED_LIFE then self.landed[side] = nil end
        end
        local target = self.shown[side].hp
        self.bar[side] = self.bar[side] + (target - self.bar[side]) * math.min(1, dt * 12)
        if math.abs(self.bar[side] - target) < 0.01 then self.bar[side] = target end
        if self.ghost_hold[side] > 0 then
            self.ghost_hold[side] = self.ghost_hold[side] - dt
        else
            self.ghost[side] = math.max(target, self.ghost[side] - dt * 8)
            if self.ghost[side] < target then self.ghost[side] = target end
        end
    end

    local alive = {}
    for _, f in ipairs(self.floaters) do
        f.age = f.age + dt
        if f.age < f.life then alive[#alive + 1] = f end
    end
    self.floaters = alive

    if not self.step then start_next(self) end
    local guard = 0
    while self.step do
        if self.step.t + dt < self.step.dur then
            self.step.t = self.step.t + dt
            break
        end
        dt = math.max(0, dt - (self.step.dur - self.step.t))
        start_next(self)
        guard = guard + 1
        if guard > 1000 then error("la cola de animación no avanza") end
        if dt <= 0 then break end
    end
end

-- Reproduce de golpe lo que queda (para --keys y pruebas). Los efectos visuales se descartan.
function M:finish()
    self.silent = true -- saltar la animación no hace sonar todo de golpe
    while self.step or #self.queue > 0 do start_next(self) end
    self.silent = false
    for side, tw in pairs(self.tween) do
        if tw then self.rot[side] = wrap(self, tw.to, side) end
        self.tween[side] = false
        self.spinning[side] = false
    end
    for _, side in ipairs({ "player", "rival" }) do
        self.bar[side] = self.shown[side].hp
        self.ghost[side] = self.shown[side].hp
        self.flash[side], self.muzzle[side], self.kick[side] = 0, 0, 0
        -- Poses: las pasajeras vuelven a idle; dead y win quedan en su último fotograma.
        local p = self.pose[side]
        if M.POSE_STAYS[p.name] then p.t = pose_duration(p.name) else p.name, p.t = "idle", 0 end
    end
    self.floaters = {}
    self.trauma = 0
end

-- Iguala el modelo mostrado al estado real (con la cola vacía). Solo lee el duelo.
function M:sync(duel)
    for _, side in ipairs({ "player", "rival" }) do
        local s = snapshot(duel[side])
        self.shown[side] = s
        if not self.tween[side] then self.rot[side] = s.pointer end
    end
    -- Duelo terminado sin haber visto su evento win (no debería pasar): poses finales.
    if duel.winner and self.pose.player.name ~= "dead" and self.pose.rival.name ~= "dead" then
        local w = duel.winner
        self.pose[w] = { name = "win", t = pose_duration("win") }
        self.pose[other(w)] = duel.tiebreak and { name = "idle", t = 0 }
            or { name = "dead", t = pose_duration("dead") }
    end
end

return M
