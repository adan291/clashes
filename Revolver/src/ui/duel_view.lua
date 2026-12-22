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
local Cylinder = require("src.rules.cylinder")
local Gatling = require("src.ui.gatling")
local Combos = require("src.rules.combos")
local Effects = require("src.rules.effects")
local Traits = require("src.rules.traits")
local Rivals = require("src.data.rivals")
local Text = require("src.ui.text")
local Anim = require("src.ui.anim")
local Backdrop = require("src.ui.backdrop")
local Sfx = require("src.ui.sfx")
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Looks = require("src.ui.looks")
local Settings = require("src.settings")
local Session = require("src.session")

local Balance = require("src.data.run")
local Health = require("src.rules.health")
local M = {}

-- Música: la del jefe si el rival lo es, la del duelo si no.
M.music_key = function(self)
    local o = self.run and self.run.opponent
    return (o and o.boss) and "boss" or "duel"
end

M.FORCED_TEXT = Text.FORCED_HEADLINE

local LOG_LINES = 3
local LINE = 12          -- separación entre líneas de Monogram
-- Tambor (63x63) x2 = 126 px, con el mismo tamaño de píxel que el pistolero (D-062, D-075).
local DS = Sprites.DRUM_S
local S = Figures.DUEL_SCALE
local DRUM_C = (DS.size - 1) / 2
local DRUM_HALF = DS.size * S / 2
local CH_HALF = DS.chamber * S / 2 -- media recámara en el lienzo
local TS = Sprites.DRUM_T -- recámara pequeña (carabina en columna, trilladora)
M.DRUM_SIZE = DS.size * S
M.CHAR_W = 6 -- ancho de un carácter de Monogram (monoespaciada) para medir botones sin ventana

-- Disposición en píxeles del lienzo (D-064). Cada lado: tambor por fuera y pistolero por dentro,
-- mirándose; la columna central queda entre los dos pistoleros. fig: esquina de la silueta x2
-- (80x112), junto al tambor y con los pies a la altura de su base (D-075).
-- count: contador "Balas: N de M" bajo el tambor; rows: filas de balas debajo.
M.L = {
    player = { head = { x = 16, y = 14, w = 300 }, drum = { x = 18, y = 92 }, fig = { x = 146, y = 120 },
        plate = { y = 220 }, count = { y = 233 }, rows = { x = 16, y = 272, w = 300 } },
    rival = { head = { x = 324, y = 14, w = 300 }, drum = { x = 494, y = 92 }, fig = { x = 414, y = 120 },
        plate = { y = 220 }, count = { y = 233 }, rows = { x = 324, y = 272, w = 300 } },
    center = { x = 248, y = 80, w = 144 },
    button = { y = 250, h = 18, gap = 8, pad = 8 }, -- fila de botones bajo los pistoleros
    log = { x = 16, y = 311, w = 608, h = 37 },
    -- Desplazamiento del pistolero tumbado (último fotograma de dead): hacia el centro y abajo,
    -- con los pies en el suelo y sin pisar su tambor.
    fall = { x = 32, y = 14 },
}

local SHAKE = { x = 7, y = 4 }

-- Textos del disparo (Spec 008, tarea 10): el nombre de la bala encima de quien dispara y los
-- números encima de quien los recibe. Zona de cada lado: entre su tambor y la columna central (no
-- pisa tambor, titular, botones ni registro), desde bajo su cabecera hasta el sombrero.
-- drum: separación del tambor (el de la Trilladora sobresale unos píxeles de DRUM_SIZE).
M.FLOAT = { top = 66, hat = 0, fig_w = 80, margin = 2, drum = 6, gap = 2 }

-- Zona { x, y, w, h, cx } de los textos de un lado. head_bottom: borde inferior de su cabecera
-- (crece con los estados); la zona empieza por debajo. Sin love.*: se prueba.
function M.float_zone(side, head_bottom)
    local L, Fl = M.L, M.FLOAT
    local P = L[side].fig
    local x0, x1
    if side == "player" then
        x0, x1 = L.player.drum.x + M.DRUM_SIZE + Fl.drum, L.center.x - Fl.margin
    else
        x0, x1 = L.center.x + L.center.w + Fl.margin, L.rival.drum.x - Fl.drum
    end
    local top = math.max(Fl.top, (head_bottom or 0) + Fl.margin)
    local bottom = P.y + Fl.hat
    return { x = x0, y = top, w = x1 - x0, h = math.max(0, bottom - top), cx = P.x + Fl.fig_w / 2 }
end

-- Coloca cajas { w, h } en la zona, de la más nueva (primera de la lista, abajo) a la más vieja
-- (arriba): cada texto nuevo empuja hacia arriba a los anteriores. Centradas en zone.cx y
-- recolocadas para no salir por los lados. Las que ya no caben por arriba no se dibujan (nil).
-- Devuelve una lista con el mismo índice: { x, y, w, h } o nil. Sin love.*: se prueba.
function M.place_floats(sizes, zone, gap)
    gap = gap or M.FLOAT.gap
    local out, bottom = {}, zone.y + zone.h
    for i, s in ipairs(sizes) do
        local w, h = math.min(s.w, zone.w), s.h
        local y = bottom - h
        if y < zone.y then break end
        local x = math.floor(zone.cx - w / 2)
        x = math.max(zone.x, math.min(zone.x + zone.w - w, x))
        out[i] = { x = x, y = y, w = w, h = h }
        bottom = y - gap
    end
    return out
end

-- Color de cada tipo de texto flotante (nombres de la paleta).
local FLOAT_COLOR = {
    damage = "sello", absorbed = "acero_osc", shield = "acero_osc",
    status = "tinta", click = "tinta_suave", trait = "sello", heal = "cura", loss = "sello",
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
    self.cutting = nil -- eligiendo la dirección del Corte (Spec 015 R4.2)
    self.log = {}
    self.mx, self.my = nil, nil
    if run.streak > 0 then
        self.log[1] = "Empieza el duelo contra " .. run.duel.rival.name .. ". Tu salud sigue en " .. run.duel.player.hp .. "."
    else
        -- Primer duelo: decir el coste del arma, que si no pasa sin explicar.
        local w = run.duel.player_weapon
        local mod = Health.weapon_mod(run)
        if mod ~= 0 then
            self.log[1] = w.name .. ": " .. (mod < 0 and "" or "+") .. mod .. " de salud máxima en toda la partida ("
                .. run.duel.player.max_hp .. ")."
        elseif w and w.lever then
            self.log[1] = Text.LEVER_HINT -- la Palanca no se descubre sola (prueba del usuario, D-155)
        end
    end
    -- Cartel de la condición al empezar el duelo (D-155): unos segundos, sin bloquear nada.
    self.cond_t = run.duel.condition and 3.5 or 0
    -- Fondo del duelo (Spec 015 R10): se crea aquí y su lienzo, en el primer dibujo; una vez por duelo.
    self.backdrop = Backdrop.new(run.opponent, run.duel.condition)
    self.hot_age = { player = 0, rival = 0 }
    self.anim:reset(run.duel)
    self:absorb(events)
end

function M:names()
    local d = self.run.duel
    -- sizes: capacidad de cada tambor (línea del Salto de plata que pasa del final, Text.describe)
    return { player = self.run.character.name, rival = d.rival.name,
        sizes = { player = d.player.cylinder:size(), rival = d.rival.cylinder:size() } }
end

-- Marca "CALIENTE" (Spec 013 R1.11): { player, rival } con true en el lado cuyo turno propio
-- siguiente (o el de ahora) es caliente, según las reglas (Duel:is_hot). Durante la animación no se
-- marca: el estado de las reglas va por delante de lo mostrado. Sin love.*: se prueba.
function M.hot_marks(duel, busy)
    if busy or duel:is_over() then return { player = false, rival = false } end
    return { player = duel:is_hot("player"), rival = duel:is_hot("rival") }
end
-- Intención del rival que se muestra (R3.4): con Tormenta, una sola entrada { intent = "hidden" }
-- en lugar de la lista de Duel:visible; las reglas no cambian. Sin love.*: se prueba.
function M.shown_rival(duel, list)
    if duel:hides_intent() then return { { intent = "hidden" } } end
    return list
end

-- Columna central sobre el titular (R1.3, R3.3): head = "Duelo N. Racha M."; condition (frase
-- corta con nombre) e icon, o nil sin condición. iv (opcional): M.incident_view; mientras el
-- suceso está pendiente, su frase corta e icono (Spec 012 R2.10) van en condition e icon (un duelo
-- con suceso no tiene condición). En el turno del aviso no: lo dice el cartel.
function M.center_info(run, iv)
    local c = run.duel and run.duel.condition
    local info = {
        head = run.mode == "azar" and (Text.progress(run) .. ".") or ("Duelo " .. run:duel_number() .. ". " .. Text.progress(run) .. "."),
        condition = c and (Text.condition_name(c) .. ": " .. Text.condition_short(c) .. ".") or nil,
        icon = c and Sprites.CONDITION_ICON[c] or nil,
    }
    if not c and iv and iv.stage ~= "warned" then
        info.condition = Text.incident_short(iv.id) .. "."
        info.icon = Sprites.INCIDENT_ICON[iv.id]
    end
    return info
end

-- Suceso en pantalla (Spec 012 R2.10). Sale de lo que ya mostró la animación (el aviso y los pagos,
-- Anim.incident) y de las reglas (fase "incident" y Duel:incident_slots); no recalcula nada.
-- nil si no hay suceso avisado o ya han pagado los dos. stage: "choice" (eliges cómo pagas, con
-- slots: las recámaras que gastaría [1]), "warned" (turno del aviso) o "pending".
function M.incident_view(view)
    local a, d = view.anim, view.run.duel
    local inc = a.incident
    if not inc or (inc.paid.player and inc.paid.rival) then return nil end
    local busy = a:busy()
    if not busy and d:can_pay_incident() then
        return { id = inc.id, stage = "choice", slots = d:incident_slots("player") or {} }
    end
    if inc.fresh and not busy and d.phase == "player" then return { id = inc.id, stage = "warned" } end
    return { id = inc.id, stage = "pending" }
end

-- Pistolero de cada lado (id de src/data/figures.lua): el del personaje y el del rival del duelo.
-- equipped (opcional): aspectos del jugador ({ [capa] = id }); el rival va siempre con los suyos.
function M.figure_ids(run, equipped)
    local w = run.weapon_id
    local photo = run.opponent and run.opponent.photo
    local rw = run.opponent and run.opponent.weapon or w
    local def = run.rival_id and Rivals[run.rival_id]
    local rival = photo and Looks.dress(photo.character, rw, photo.look) or Figures.armed((def and def.figure) or run.rival_id, rw)
    return { player = Looks.dress(run.character.id, w, equipped), rival = rival }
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
    if self.backdrop then self.backdrop:update(dt) end
    if (self.cond_t or 0) > 0 then self.cond_t = self.cond_t - dt end
    self.anim:update(dt * Settings.anim_speed())
    -- Tiempo que lleva caliente cada lado (el tinte y el humo de la corona entran poco a poco).
    local hot = M.hot_marks(self.run.duel, self.anim:busy())
    self.hot_age = self.hot_age or { player = 0, rival = 0 }
    for _, side in ipairs({ "player", "rival" }) do
        self.hot_age[side] = hot[side] and self.hot_age[side] + dt or 0
    end
    if not self.anim:busy() then self.anim:sync(self.run.duel) end
end

-- Termina la animación pendiente de golpe (lo usa --keys para llegar a un estado concreto).
function M:skip()
    self.anim:finish()
    self.anim:sync(self.run.duel)
end

-- Acciones -----------------------------------------------------------------------------------

-- n: recámaras que se disparan. Solo se pasa con un arma que deja elegir (can_fire_all); con las
-- demás se dispara como siempre (las del arma).
function M:fire(n)
    local d = self.run.duel
    if not d:can_fire() then return end
    self:absorb(d:player_fire(n))
    if d.phase == "rival" then self:absorb(d:rival_turn()) end
end

function M:fire_slots(slots)
    local d = self.run.duel
    if not d:can_fire() then return end
    self:absorb(d:player_fire_slots(slots))
    if d.phase == "rival" then self:absorb(d:rival_turn()) end
end

-- Nombres de las k recámaras que resolvería un disparo (las k siguientes al puntero), para los
-- botones de arma con can_fire_all: "Plomo", "gastada" o "vacía".
function M.shot_names(d, k)
    local cyl = d.player.cylinder
    local names = {}
    for i = 0, k - 1 do
        local slot = cyl:index_ahead(i)
        if slot and cyl:is_spent(slot) then names[#names + 1] = "gastada"
        elseif slot and cyl:get(slot) then names[#names + 1] = Text.bullet_name(cyl:get(slot))
        else names[#names + 1] = "vacía" end
    end
    return table.concat(names, " + ")
end

function M.barrel_name(d, slot)
    local cyl = d.player.cylinder
    if cyl:is_spent(slot) then return "gastada" end
    return Text.bullet_name(cyl:get(slot))
end

-- Balas que resuelve un disparo del arma cuando no se elige cuántas (Trilladora: 3); 1 en el resto.
-- side: "player" (por defecto) o "rival". El rival no elige: dispara shots_per_fire o, con la Recortada, todos
-- sus caños cargados (Duel.rival_volley, D-215).
function M.volley_size(d, side)
    if side == "rival" then return d:rival_volley() end
    local w = d.weapon
    if w.can_fire_all then return 1 end
    -- Primer turno (Spec 015 R2.3): la ráfaga resuelve una sola recámara.
    local cap = d:first_turn_cap("player")
    if cap then return math.min(w.shots_per_fire or 1, cap) end
    return w.shots_per_fire or 1
end

-- "Un disparo de N: A + B + C" con las N primeras entradas visibles (gastada/vacía incluidas).
function M.volley_text(pvis, per, upgrades)
    local names = {}
    for i = 1, math.min(per, #pvis) do
        names[#names + 1] = Text.volley_name(pvis[i], upgrades)
    end
    return "Un disparo de " .. per .. ": " .. table.concat(names, " + ")
end

function M:spin()
    local d = self.run.duel
    if d:can_spin() then self:absorb(d:player_spin()) end
end

-- Palanca (Spec 013 R4): salta la recámara actual; el turno sigue.
function M:lever()
    local d = self.run.duel
    if d:can_lever() then self:absorb(d:player_lever()) end
end

-- Corte de El Tahúr (Spec 015 R4.2): con caños independientes invierte la descarga doble; si no,
-- C abre la elección de dirección (self.cutting) y 1 / 2 la confirman. El turno sigue.
function M:cut(dir)
    local d = self.run.duel
    self.cutting = nil
    if d:can_cut(dir) then self:absorb(d:player_cut(dir)) end
end

-- Esperar en el turno caliente (Spec 013 R1.3): pasa el turno al rival.
function M:wait()
    local d = self.run.duel
    if not d:can_wait() then return end
    self:absorb(d:player_wait())
    if d.phase == "rival" then self:absorb(d:rival_turn()) end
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

-- Pago del suceso (Spec 012 R2.5): "bullet" o "penalty"; después sigue el turno del jugador.
function M:pay_incident(method)
    local d = self.run.duel
    if not d:can_pay_incident() then return end
    self:absorb(d:player_pay_incident(method))
end

-- Foto al ganar un duelo (Spec 007 R4.1): la decide src/session.lua.
M.DEFAULT_NAME = Session.DEFAULT_NAME
M.save_photo = Session.duel_won

function M:escape()
    require("src.ui.abandon").ask(self.run, self.seed)
end

function M:continue()
    local run = self.run
    if not run.duel:is_over() then return end
    Sfx.play("ui")
    run:finish_duel()
    M.save_photo(run)
    if run.mode == "azar" then -- Spec 017 R11.4: sorteo siguiente o final de la racha al azar
        return require("src.ui.azar_view").after_duel(run, self.seed)
    end
    if run.phase == "event" then
        Screens.switch(require("src.ui.event_view"), run, self.seed)
    elseif run.phase == "reward" then
        Screens.switch(require("src.ui.reward"), run, self.seed)
    else
        Screens.switch(require("src.ui.final"), run, self.seed)
    end
end

function M.continue_label(run)
    if run.duel.winner ~= "player" or run.mode == "practice"
        or (run.mode == "camino" and run:duel_number() >= Balance.camino.duels) then
        return "[Intro] Ver resultado"
    end
    return run.mode == "azar" and "[Intro] Siguiente sorteo" or "[Intro] Continuar"
end

function M.heal_message(run)
    local p = run.duel.player
    local missing = p.max_hp - p.hp
    if missing <= 0 then return "Ya tienes toda la salud." end
    if run.opponent and run.opponent.boss and Balance.heal_after_boss_full then
        return "Recuperarás toda la salud para el siguiente duelo."
    end
    return "Recuperarás " .. math.min(missing, Balance.heal_between_duels) .. " de salud."
end

-- Botones útiles en este momento: { label, key, action, x, y, w, h } en coordenadas del lienzo.
-- Durante la animación no hay botones: la entrada se ignora (se dibujan los últimos, apagados).
function M:buttons()
    local d = self.run.duel
    local B = M.L.button
    local list = {}
    if self:busy() then return list end
    local function add(label, key, action)
        local chars = select(2, label:gsub("[^\128-\191]", ""))
        list[#list + 1] = { label = label, key = key, action = action, y = B.y, h = B.h,
            w = chars * M.CHAR_W + B.pad * 2 }
    end
    if d:can_choose_spin() then
        local cyl = d.player.cylinder
        for i, slot in ipairs(d.spin_options) do
            local name = cyl:is_spent(slot) and "gastada" or Text.bullet_name(cyl:get(slot))
            add("[" .. i .. "] Recámara " .. slot .. ": " .. name, tostring(i), function() self:choose(i) end)
        end
    elseif d.phase == "player" and self.cutting and d:can_cut() then
        -- Corte (Spec 015 R4.2): elegir la dirección; C de nuevo cancela.
        local cyl = d.player.cylinder
        for i, dir in ipairs({ -1, 1 }) do
            local slot = d:cut_target(dir)
            if slot then
                local name = cyl:is_spent(slot) and "gastada" or (cyl:get(slot) and Text.bullet_name(cyl:get(slot)) or "vacía")
                add(Text.cut_option(tostring(i), dir, slot, name), tostring(i), function() self:cut(dir) end)
            end
        end
        add(Text.CUT_CANCEL, "c", function() self.cutting = nil end)
    elseif d.phase == "player" then
        local multi = d.weapon.can_fire_all and d:can_fire()
        -- Primer turno (Spec 015 R2.3): un solo disparo; no se ofrece la descarga de varios.
        local limited = d:first_turn_limited()
        if d.weapon.independent_barrels and multi then
            local cyl = d.player.cylinder
            for slot = 1, cyl:size() do
                if cyl:live(slot) then
                    local chosen = slot
                    local side = slot == 1 and "izquierdo" or "derecho"
                    add("[" .. (slot == 1 and "Esp" or "D") .. "] " .. side .. ": " .. M.barrel_name(d, slot)
                        .. (limited and Text.FIRST_TURN_BARREL_SUFFIX or ""),
                        slot == 1 and "space" or "d", function() self:fire_slots({ chosen }) end)
                end
            end
            if d:can_fire_all() and not limited then
                -- Con el Corte de El Tahúr (Spec 015 R4.2) la descarga sale al revés.
                local a, b = 1, 2
                if d.player.barrels_swapped then a, b = 2, 1 end
                add("[F] Ambos: " .. M.barrel_name(d, a) .. "+" .. M.barrel_name(d, b), "f",
                    function() self:fire_slots({ 1, 2 }) end)
            end
            if d:can_cut() then
                add(Text.CUT_SWAP_BUTTON, "c", function() self:cut(1) end)
            end
        elseif multi then
            -- Arma de varios caños: uno o todos los que quedan (los dos con la Recortada).
            add("[Espacio] Disparar uno: " .. M.shot_names(d, 1), "space", function() self:fire(1) end)
            if d:can_fire_all() and not limited then
                local n = d:max_shots()
                add("[D] Disparar " .. (n == 2 and "los dos" or "los " .. n) .. ": " .. M.shot_names(d, n),
                    "d", function() self:fire(n) end)
            end
        elseif d:can_fire() then
            add(limited and Text.FIRST_TURN_SHOT_BUTTON or "[Espacio] Disparar", "space", function() self:fire() end)
        elseif d:can_wait() then
            -- Turno caliente (Spec 013 R1.11): esperar o recargar (el botón de recarga, abajo).
            add(Text.WAIT_BUTTON, "space", function() self:wait() end)
        end
        if d:can_spin() then
            local n = d.spins_left
            add("[G] Girar (" .. n .. (n == 1 and " giro" or " giros") .. ")", "g", function() self:spin() end)
        elseif d:can_lever() then
            -- Palanca (Spec 013 R4.3): la Carabina no gira, así que G queda libre para ella.
            add(Text.lever_button(M.shot_names(d, 1)), "g", function() self:lever() end)
        end
        if d:can_cut() and not d.player.barrels then
            add(Text.CUT_BUTTON, "c", function() self.cutting = true end)
        end
        -- La Viuda no tiene recarga voluntaria: el botón solo sale cuando es obligatoria (R7.1).
        if d:can_reload() then
            -- El coste sale de las reglas (Spec 013 R2); con los botones de disparo largos no cabe el resto.
            add(Text.reload_button(d:reload_cost(), multi), "r", function() self:reload() end)
        end
    elseif d:can_pay_incident() then
        -- Suceso (Spec 012 R2.10): [1] con las recámaras que se gastarían (Duel:incident_slots) y
        -- [2] con el castigo de src/data/incidents.lua.
        local slots = d:incident_slots("player") or {}
        local bullets = {}
        for i, slot in ipairs(slots) do bullets[i] = d.player.cylinder:get(slot) end
        add(Text.incident_bullet_button(bullets, slots), "1", function() self:pay_incident("bullet") end)
        add(Text.incident_penalty_button(d.incident.id), "2", function() self:pay_incident("penalty") end)
    elseif d:is_over() then
        add(M.continue_label(self.run), "return", function() self:continue() end)
    end
    -- En una fila centrada en el lienzo.
    local total = (#list - 1) * B.gap
    for _, b in ipairs(list) do total = total + b.w end
    local x = math.floor((Canvas.W - total) / 2)
    for _, b in ipairs(list) do
        b.x = x
        x = x + b.w + B.gap
    end
    return list
end

local function on(b, x, y)
    return x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h
end

function M:keypressed(key)
    if key == "kpenter" then key = "return" end
    -- El cartel de la condición se ve al menos 1,5 s (dura 3,5): antes cualquier tecla lo quitaba.
    if (self.cond_t or 0) <= 2 then self.cond_t = 0 end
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

-- Geometría del tambor según el arma (R3.3): "drum6" = el tambor de 6 recámaras con su sprite;
-- "disk" = circular de otra capacidad, recámaras más pequeñas sobre un disco; "gatling" = la corona de la
-- Trilladora (Spec 014 R3, src/ui/gatling.lua): 9 recámaras en grupos de una ráfaga; "hrow" = fila corta
-- horizontal (2 caños); "col" = fila larga (8) en columna junto al borde del cartel, porque en horizontal
-- no cabe entre el tambor y el pistolero. s = tamaño de píxel de la recámara.
M.COL_MARGIN = 40 -- ancho que se quita a los textos de debajo cuando hay columna
M.COL_NUM = 11 -- distancia del número de recámara al borde de la recámara (fuera de la caja de madera)
M.COL_MARK = 16 -- ancho reservado a la marca "+2" del Armero junto al número
local function drum_geo(weapon)
    local n = weapon.capacity
    if weapon.layout == "row" then
        if n <= 4 then return { kind = "hrow", n = n, s = S, pitch = 44 } end
        -- pitch 22 y arranque más alto: las 8 recámaras acaban antes de la fila de botones (y = 250).
        return { kind = "col", n = n, s = 2, pitch = 22, small = true }
    end
    if weapon.layout == "gatling" then
        return { kind = "gatling", n = n, s = 2, R = 47, small = true, per = weapon.shots_per_fire, body = 60 }
    end
    if n == 6 then return { kind = "drum6", n = n, s = S } end
    return { kind = "disk", n = n, s = 2, R = 48, small = true }
end
M.drum_geo = drum_geo
M.GATLING_ARC = 63 -- radio del arco de la ráfaga (justo por fuera de las recámaras)

-- Centro de la recámara `slot` con el tambor en la posición `rot` (decimal mientras gira).
-- n: recámaras del tambor (capacidad del arma). El sprite del tambor solo dibuja 6.
local function chamber_center(D, slot, rot, n, geo)
    geo = geo or drum_geo({ capacity = n, layout = "circle" })
    local cx, cy = D.x + DRUM_HALF, D.y + DRUM_HALF
    if geo.kind == "hrow" then
        return cx - n * geo.pitch / 2 + (slot - 0.5) * geo.pitch, cy
    elseif geo.kind == "col" then
        local x = D.x < Canvas.W / 2 and (D.x + 15) or (D.x + 2 * DRUM_HALF - 15)
        return x, D.y - 26 + (slot - 0.5) * geo.pitch
    elseif geo.kind == "disk" then
        local a = -math.pi / 2 + (slot - rot) * 2 * math.pi / n
        return cx + geo.R * math.cos(a), cy + geo.R * math.sin(a)
    elseif geo.kind == "gatling" then
        return Gatling.point(cx, cy, geo.R, Gatling.slot_angle(slot, rot, n, geo.per))
    end
    local k = slot - rot
    local ox, oy
    if k == math.floor(k) then
        ox, oy = Sprites.chamber_offset(k % n + 1, DS)
    else
        local a = -math.pi / 2 + k * 2 * math.pi / n
        ox, oy = DS.chamber_r * math.cos(a), DS.chamber_r * math.sin(a)
    end
    return D.x + (DRUM_C + ox) * S + S / 2, D.y + (DRUM_C + oy) * S + S / 2
end
M.chamber_center = chamber_center

-- HUD alrededor del tambor (Spec 015 R7). La Carabina pone su fila de recámaras en columna junto al
-- borde exterior del cartel (a la izquierda la tuya, a la derecha la del rival): esa columna, con la
-- caja de madera y sus números, no puede cruzarse con la placa del arma ni el contador, y en el rival tampoco con sus estados ni
-- sus filas de balas (el HUD del jugador no cambia, R7.3). Todo en píxeles del lienzo y sin love.*: se prueba sin ventana.
M.COL_GAP = 2 -- hueco mínimo entre la columna y lo que la rodea
local function col_rect(D, geo)
    local x, y1 = chamber_center(D, 1, 0, geo.n, geo)
    local _, y2 = chamber_center(D, geo.n, 0, geo.n, geo)
    local h = TS.chamber * geo.s / 2
    local left, right = x - h - 5, x + h + 7 -- caja de madera con su sombra
    -- números hacia el centro, con su marca "+2"
    local num = M.COL_NUM + 5 + M.COL_MARK
    if D.x < Canvas.W / 2 then right = x + h + num else left = x - h - num end
    local top, bottom = y1 - h - 9, y2 + h + 3 -- de la boca del cañón a la culata
    return { x = left, y = top, w = right - left, h = bottom - top }
end

-- Huecos de un lado con el arma `weapon`: { col, region, plate, count, status, shield, rows }, cada uno
-- { x, y, w, h } salvo region ({ x, w }: franja donde se centran placa y contador). col es nil sin columna.
function M.hud(side, weapon)
    local Ls = M.L[side]
    local D, H = Ls.drum, Ls.head
    local geo = drum_geo(weapon)
    local col = geo.kind == "col" and col_rect(D, geo) or nil
    local rx, rw = D.x - 20, 2 * DRUM_HALF + 40
    local sx, sw = H.x, H.w
    if col then
        if D.x < Canvas.W / 2 then
            -- Columna a la izquierda (tú): placa, contador, escudo y estados arrancan pasada la columna
            -- (antes los estados la pisaban: "Siguiente disparo +2" encima de las recámaras).
            local cr = col.x + col.w + M.COL_GAP
            local shift = math.max(M.COL_MARGIN, cr - rx)
            rx, rw = rx + shift, rw - shift
            sw = sx + sw - cr
            sx = cr
        else
            -- Columna a la derecha (rival): placa y contador y los estados terminan antes de ella.
            rw = col.x - M.COL_GAP - rx
            sw = col.x - M.COL_GAP - sx
        end
    end
    local art = M.GUN_ART[geo.kind]
    local tw = (art and #art[1] or 0) + 4 + #(weapon.name or "") * M.CHAR_W
    local ctext = "Balas: " .. weapon.capacity .. " de " .. weapon.capacity
    local cw = #ctext * M.CHAR_W
    local sy = H.y + 38 -- línea del escudo; los estados van debajo
    return {
        col = col, region = { x = rx, w = rw },
        plate = { x = math.floor(rx + (rw - tw) / 2), y = Ls.plate.y, w = tw, h = LINE },
        count = { x = math.floor(rx + (rw - cw) / 2), y = Ls.count.y, w = cw, h = LINE },
        status = { x = sx, y = sy + LINE, w = sw, h = 4 * LINE },
        shield = { x = sx, y = sy, w = sw, h = LINE },
        rows = { x = Ls.rows.x, y = Ls.rows.y, w = Ls.rows.w, h = 2 * LINE },
    }
end
-- Parejas de combo del modelo mostrado f (slots y spent) de un arma (Combos.links, Spec 012 R3.8),
-- para el cordón entre recámaras. Solo los combos de ese arma (Spec 013 R3.9). Sin love.*: se
-- prueba sin ventana.
function M.drum_links(f, weapon)
    local cyl = Cylinder.new(f.slots, #f.slots, weapon.circular)
    for i = 1, #f.slots do cyl.spent[i] = f.spent[i] and true or false end
    return Combos.links(cyl, weapon.independent_barrels, weapon)
end

-- Cabecera de un lado: nombre, barra de salud, escudo y estados.
-- f: modelo mostrado de la animación (hp, max_hp, shield, burn_turns, fuses, next_bonus).
local function draw_head(name, f, H, is_player, a, side, status)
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
    local shx = status and status.x or x -- con la Carabina del jugador, pasada su columna
    local barrel, bx = f.barrel or 0, shx -- Barril de Juana (Spec 016 R7.6): junto al escudo
    if f.shield > 0 then
        for i = 1, f.shield do sprite("icon_shield", shx + (i - 1) * 11, sy + 2) end
        color("acero_osc")
        local label = "Escudo " .. f.shield
        love.graphics.print(label, shx + f.shield * 11 + 3, sy)
        bx = shx + f.shield * 11 + 3 + F.body:getWidth(label) + 12
    elseif barrel == 0 then
        color("papel_quemado")
        love.graphics.print("Sin escudo", shx, sy)
    end
    if barrel > 0 then
        color("barril")
        love.graphics.print("Barril " .. barrel, bx, sy)
    end

    -- Estados
    local st = {}
    if f.burn_turns > 0 then
        st[#st + 1] = "Quemado: " .. Effects.find("fuego", "burn").amount .. " de daño en " .. plural(f.burn_turns, "turno", "turnos")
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
    if f.lasso_free then
        -- Respiro (Spec 015 R1.3, D-166): el siguiente Lazo que le llegue solo hace su daño.
        st[#st + 1] = Text.lasso_free_status(is_player)
    end
    color("tinta")
    -- status: franja de los estados (M.hud), que esquiva la columna de la Carabina de ese lado.
    local lines = #st > 0 and wrap(table.concat(st, ". "), status.x, sy + LINE, status.w) or 0

    -- Destello rojo al recibir daño
    if a.flash[side] > 0 then
        color("sello", 0.35 * a.flash[side] * Settings.flash_factor())
        love.graphics.rectangle("fill", x - 4, y - 2, w + 8, 52)
    end
    return sy + LINE + lines * LINE -- borde inferior (los textos del disparo van debajo)
end

-- seen[slot] = true si la recámara se ve. marks[slot] = { ring = nombre de color, width, badge }.
-- kick (0-1): el puntero salta hacia arriba cuando pasa una recámara durante el giro.
-- f: modelo mostrado de ese lado (slots y spent); una recámara gastada se dibuja como casquillo
-- oscuro y una vacía como hueco limpio (R10.1).
-- links (opcional): parejas de combo (M.drum_links); se dibujan solo si se ven las dos recámaras.
-- hot (opcional, solo la corona): { on = turno caliente, age = segundos desde que se calentó }; tiñe el cubo
-- de rojo apagado y suelta humo por las ranuras entre grupos.
-- upgrades (opcional): mejoras del Armero (Spec 015 R13); marca "+2" junto a los números de recámara.
local function draw_drum(f, D, rot, seen, marks, show_x2, muzzle, kick, geo, links, hot, upgrades)
    local n = #f.slots
    geo = geo or drum_geo({ capacity = n, layout = "circle" })
    local kind = geo.kind
    local gs = geo.s
    local cx, cy = D.x + DRUM_HALF, D.y + DRUM_HALF
    local cs = geo.small and "tchamber_" or "schamber_" -- sprite de recámara
    local h = (geo.small and TS or DS).chamber * gs / 2 -- media recámara en el lienzo
    local circular = kind == "drum6" or kind == "disk" or kind == "gatling"
    local heat = (hot and hot.on) and math.min(1, hot.age / 0.35) or 0 -- 0 a 1: el tinte entra en un momento

    if circular then
        color("sombra", 0.35)
        love.graphics.circle("fill", cx + 4, cy + 4, kind == "gatling" and geo.body + 3 or (DS.radius + 1) * S)
    end
    if kind == "drum6" then
        -- Cuerpo: simétrico cada sexto de vuelta, así que solo se gira la parte decimal.
        local frac = rot - math.floor(rot)
        if frac < 1e-4 then
            sprite("drum_s", D.x, D.y, S)
        else
            color("blanco")
            love.graphics.draw(Sprites.get("drum_s"), cx, cy, -frac * 2 * math.pi / n, S, S, DRUM_C + 0.5, DRUM_C + 0.5)
        end
    elseif kind == "disk" then
        color("acero_osc")
        love.graphics.circle("fill", cx, cy, DS.radius * S)
        color("acero")
        love.graphics.circle("fill", cx, cy, DS.radius * S - 3)
        color("acero_osc")
        love.graphics.circle("fill", cx, cy, 14)
        color("acero_claro")
        love.graphics.circle("fill", cx, cy, 4)
        love.graphics.setLineStyle("rough")
        color("tinta")
        love.graphics.circle("line", cx, cy, DS.radius * S)
    elseif kind == "gatling" then
        -- Trilladora: corona de 9 cañones en 3 grupos de una ráfaga, con un cubo en el eje.
        local rb = geo.body
        color("acero_osc")
        love.graphics.circle("fill", cx, cy, rb)
        color("acero")
        love.graphics.circle("fill", cx, cy, rb - 2)
        if heat > 0 then
            color("sello_osc", 0.5 * heat)
            love.graphics.circle("fill", cx, cy, rb - 2)
        end
        love.graphics.setLineStyle("rough")
        for _, ga in ipairs(Gatling.gaps(rot, n, geo.per)) do -- ranuras entre grupos
            local x0, y0 = Gatling.point(cx, cy, 12, ga)
            local x1, y1 = Gatling.point(cx, cy, rb - 2, ga)
            color("acero_osc")
            love.graphics.setLineWidth(6)
            love.graphics.line(x0, y0, x1, y1)
            color("tinta")
            love.graphics.setLineWidth(1)
            love.graphics.line(x0, y0, x1, y1)
        end
        color("acero_osc")
        love.graphics.setLineWidth(4)
        for slot = 1, n do -- un cañón del eje a cada recámara
            local x, y = chamber_center(D, slot, rot, n, geo)
            love.graphics.line(cx, cy, x, y)
        end
        love.graphics.setLineWidth(1)
        color("tinta")
        love.graphics.rectangle("fill", cx - 11, cy - 11, 22, 22)
        if heat > 0 then
            color("sello_osc")
        else
            color("acero_osc")
        end
        love.graphics.rectangle("fill", cx - 9, cy - 9, 18, 18)
        if heat > 0 then
            color("brasa")
        else
            color("acero_claro")
        end
        love.graphics.rectangle("fill", cx - 4, cy - 4, 8, 8)
        color("laton_osc")
        love.graphics.setLineWidth(3)
        love.graphics.circle("line", cx, cy, rb - 1)
        love.graphics.setLineWidth(1)
        color("tinta")
        love.graphics.circle("line", cx, cy, rb + 1)
    elseif kind == "hrow" then
        -- Recortada vista de frente: un cañón redondo por recámara, unidos por la banda de arriba.
        love.graphics.setLineStyle("rough")
        local x1, y1 = chamber_center(D, 1, rot, n, geo)
        local x2 = chamber_center(D, n, rot, n, geo)
        local r = h + 5
        color("sombra", 0.35)
        for slot = 1, n do
            local x, y = chamber_center(D, slot, rot, n, geo)
            love.graphics.circle("fill", x + 3, y + 3, r)
        end
        color("acero_osc")
        love.graphics.rectangle("fill", math.floor(x1), math.floor(y1 - r), math.floor(x2 - x1), 2 * r)
        for slot = 1, n do
            local x, y = chamber_center(D, slot, rot, n, geo)
            color("acero_osc")
            love.graphics.circle("fill", x, y, r)
            color("acero")
            love.graphics.circle("fill", x, y, r - 2)
            color("tinta")
            love.graphics.circle("line", x, y, r)
        end
        -- banda (ventilada) entre los dos cañones
        color("acero_claro")
        love.graphics.rectangle("fill", math.floor((x1 + x2) / 2 - 3), math.floor(y1 - r), 6, 2 * r)
        color("tinta")
        love.graphics.rectangle("line", math.floor((x1 + x2) / 2 - 3) + 0.5, math.floor(y1 - r) + 0.5, 5, 2 * r - 1)
    else
        -- Carabina: tubo de acero del cargador dentro de la caja de madera del fusil, con la boca
        -- del cañón arriba y la culata abajo.
        local x1, y1 = chamber_center(D, 1, rot, n, geo)
        local x2, y2 = chamber_center(D, n, rot, n, geo)
        local bx, by = math.floor(math.min(x1, x2) - h - 3), math.floor(math.min(y1, y2) - h - 3)
        local bw, bh = math.floor(math.abs(x2 - x1) + 2 * h + 6), math.floor(math.abs(y2 - y1) + 2 * h + 6)
        love.graphics.setLineStyle("rough")
        color("sombra", 0.35)
        love.graphics.rectangle("fill", bx + 3, by + 3, bw, bh)
        color("madera")
        love.graphics.rectangle("fill", bx - 2, by + 6, bw + 6, bh - 6)
        color("tinta")
        love.graphics.rectangle("line", bx - 1.5, by + 6.5, bw + 5, bh - 7)
        color("acero_osc")
        love.graphics.rectangle("fill", bx + 1, by, bw - 2, bh - 2)
        color("acero")
        love.graphics.rectangle("fill", bx + 3, by + 2, bw - 6, bh - 6)
        -- boca del cañón
        color("acero_osc")
        love.graphics.rectangle("fill", math.floor(bx + bw / 2 - 3), by - 6, 6, 7)
        color("tinta")
        love.graphics.rectangle("line", math.floor(bx + bw / 2 - 3) + 0.5, by - 5.5, 5, 6)
    end
    if kind == "disk" then
        -- Trilladora: aro de latón que sujeta los cañones.
        color("laton_osc")
        love.graphics.setLineWidth(3)
        love.graphics.circle("line", cx, cy, DS.radius * S - 2)
        love.graphics.setLineWidth(1)
        color("tinta")
        love.graphics.circle("line", cx, cy, DS.radius * S)
    end

    love.graphics.setLineStyle("rough")
    -- Combos (Spec 012 R3.8): cordón entre las dos recámaras, por debajo de ellas; la chispa, después.
    local sparks = {}
    for _, l in ipairs(links or {}) do
        if not l.neighbor then
            -- Cuenta atrás (Spec 013 R3.9): sin pareja, la chispa en la esquina de su recámara.
            if seen[l.slot] then
                local x, y = chamber_center(D, l.slot, rot, n, geo)
                sparks[#sparks + 1] = { x + h * 0.8, y - h * 0.8 }
            end
        elseif seen[l.slot] and seen[l.neighbor] then
            local x1, y1 = chamber_center(D, l.slot, rot, n, geo)
            local x2, y2 = chamber_center(D, l.neighbor, rot, n, geo)
            local mx, my = (x1 + x2) / 2, (y1 + y2) / 2
            if circular then
                -- hacia fuera del eje, para que la chispa no quede tapada entre las dos recámaras
                local dx, dy = mx - cx, my - cy
                local len = math.max(1, math.sqrt(dx * dx + dy * dy))
                local out = math.max(0, math.sqrt((x1 - cx) ^ 2 + (y1 - cy) ^ 2) - len) + h * 0.6
                mx, my = mx + dx / len * out, my + dy / len * out
            end
            color("tinta")
            love.graphics.setLineWidth(4)
            love.graphics.line(x1, y1, mx, my, x2, y2)
            color("laton_claro")
            love.graphics.setLineWidth(2)
            love.graphics.line(x1, y1, mx, my, x2, y2)
            love.graphics.setLineWidth(1)
            sparks[#sparks + 1] = { mx, my }
        end
    end
    love.graphics.setFont(F.body)
    local fh = F.body:getHeight()
    local inward = D.x < Canvas.W / 2 and 1 or -1 -- hacia dónde queda el centro del cartel respecto a la columna
    for slot = 1, n do
        local x, y = chamber_center(D, slot, rot, n, geo)
        local bullet = f.slots[slot]
        if not seen[slot] then
            -- Oculta: culote de acero con "?" (no es un hueco vacío; puede llevar bala).
            sprite(cs .. "hidden", x - h, y - h, gs)
            color("papel_claro")
            love.graphics.printf("?", math.floor(x) - 19, math.floor(y - fh / 2), 38, "center")
        elseif bullet and f.spent[slot] then
            sprite(cs .. "spent", x - h, y - h, gs)
        elseif bullet then
            sprite(cs .. bullet, x - h, y - h, gs)
            sprite("icon_" .. Sprites.ICON_OF[bullet], x - 4, y - 4)
        else
            sprite(cs .. "empty", x - h, y - h, gs)
            if not geo.small then
                color("papel_osc")
                love.graphics.printf("vacía", math.floor(x) - 19, math.floor(y - fh / 2), 38, "center")
            end
        end

        local m = marks[slot]
        if m then
            color(m.ring)
            love.graphics.setLineWidth(m.width)
            love.graphics.circle("line", x, y, h + 1 + m.width / 2)
            love.graphics.setLineWidth(1)
        end
    end

    if kind == "gatling" then
        -- Humo del turno caliente: motas que salen del eje por las ranuras entre grupos.
        if heat > 0 then
            for gi, ga in ipairs(Gatling.gaps(rot, n, geo.per)) do
                for j = 0, 3 do
                    local life = (hot.age * 0.8 + j / 4 + gi * 0.17) % 1
                    local px, py = Gatling.point(cx, cy, 13 + life * (geo.body - 19), ga)
                    local wob = math.sin(hot.age * 6 + j * 2 + gi) * 3
                    local size = 3 + math.floor(life * 4)
                    color("papel_claro", math.min(1, (1.3 - life) * heat))
                    love.graphics.rectangle("fill", math.floor(px + wob * math.cos(ga) - size / 2),
                        math.floor(py + wob * math.sin(ga) - size / 2), size, size)
                end
            end
        end
        -- Marca de la ráfaga: arco común por fuera de las recámaras de index_ahead(0..per-1). Solo si se
        -- ven todas (en el rival, las de su intención).
        local cyl = Cylinder.new(f.slots, n, true)
        cyl.pointer = f.pointer or 1
        local burst = Gatling.burst(cyl, geo.per)
        local all = #burst > 0
        for _, s in ipairs(burst) do
            if not seen[s] then all = false end
        end
        if all then
            local a0, a1 = Gatling.burst_arc(burst, rot, n, geo.per)
            local pad = math.rad(11)
            local pts = Gatling.arc_points(cx, cy, M.GATLING_ARC, a0 - pad, a1 + pad)
            color("tinta")
            love.graphics.setLineWidth(5)
            love.graphics.line(pts)
            color("fogonazo")
            love.graphics.setLineWidth(3)
            love.graphics.line(pts)
            love.graphics.setLineWidth(1)
        end
    end

    for _, p in ipairs(sparks) do
        local sx, sy = math.floor(p[1] + 0.5), math.floor(p[2] + 0.5)
        color("tinta")
        love.graphics.rectangle("fill", sx - 3, sy - 3, 7, 7)
        color("fogonazo")
        love.graphics.rectangle("fill", sx - 2, sy - 2, 5, 5)
        color("sello")
        love.graphics.rectangle("fill", sx - 1, sy - 1, 3, 3)
    end

    -- Números de recámara, después de recámaras y anillos para que nada los tape: entre el eje y
    -- la recámara sobre un disco oscuro (circular), encima (fila) o al lado de la columna.
    for slot = 1, n do
        local x, y = chamber_center(D, slot, rot, n, geo)
        local text = tostring(slot)
        local nx, ny
        local ink = Palette.papel_claro -- sobre el acero del tambor
        local disc
        if kind == "drum6" then
            nx, ny = cx + (x - cx) * 0.36, cy + (y - cy) * 0.36
            disc = 6
        elseif kind == "disk" or kind == "gatling" then
            -- Radios alternos (0,44 y 0,56 del de la recámara) para que los de dos cifras no se pisen
            -- entre sí ni toquen las recámaras ni el eje.
            local k = (slot % 2 == 0) and 0.56 or 0.44
            nx, ny = cx + (x - cx) * k, cy + (y - cy) * k
        elseif kind == "hrow" then
            nx, ny = x, y - h - 10
            ink = Palette.tinta -- sobre el papel, no sobre el acero
        elseif kind == "col" then
            nx, ny = x + inward * (h + M.COL_NUM), y
            ink = Palette.tinta
        end
        if disc then
            color("acero_osc")
            love.graphics.circle("fill", math.floor(nx + 0.5), math.floor(ny + 0.5), disc)
        end
        number(text, nx - number_width(text, 2) / 2, ny - 5, 2, ink)
    end

    -- Mejoras del Armero (Spec 015 R13): marca "+2" junto a los números de recámara.
    if upgrades then
        local inward = D.x < Canvas.W / 2 and 1 or -1 -- hacia dónde queda el centro del cartel respecto a la columna
        for slot = 1, n do
            local id = f.slots[slot]
            if id then  -- Solo necesita que haya una bala, no que esté vista
                local mark = Text.upgrade_mark(id, upgrades)
                if mark then
                    local x, y = chamber_center(D, slot, rot, n, geo)
                    local text = tostring(slot)
                    local nx, ny
                    if kind == "drum6" then
                        nx, ny = cx + (x - cx) * 0.36, cy + (y - cy) * 0.36
                    elseif kind == "disk" or kind == "gatling" then
                        local k = (slot % 2 == 0) and 0.56 or 0.44
                        nx, ny = cx + (x - cx) * k, cy + (y - cy) * k
                    elseif kind == "hrow" then
                        nx, ny = x, y - h - 10
                    elseif kind == "col" then
                        nx, ny = x + inward * (h + M.COL_NUM), y
                    end
                    -- Marca a la derecha del número
                    local mark_x = nx + number_width(text, 2) / 2 + 2
                    if kind == "col" and inward < 0 then
                        -- Columna del rival (a la derecha): la marca va hacia el centro, no encima de la columna.
                        mark_x = nx - number_width(text, 2) / 2 - 2 - number_width(mark, 2)
                    end
                    local mark_y = ny - 5
                    if kind == "drum6" or kind == "disk" or kind == "gatling" then
                        -- Los números del eje están muy juntos: la marca va en una etiqueta sobre la
                        -- esquina inferior de la propia recámara (prueba del usuario, 2026-12-21).
                        local mw = number_width(mark, 2)
                        mark_x, mark_y = math.floor(x + 2), math.floor(y + 3)
                        color("papel_claro")
                        love.graphics.rectangle("fill", mark_x - 1, mark_y - 1, mw + 2, 12)
                    end
                    number(mark, mark_x, mark_y, 2, Palette.sello)
                end
            end
        end
    end

    -- Distintivos encima de todas las recámaras (si no, el anillo de la vecina los tapa).
    for slot = 1, n do
        local x, y = chamber_center(D, slot, rot, n, geo)
        local m = marks[slot]
        if show_x2 and slot == 1 then
            local qx, qy = math.floor(x + h - 11), math.floor(y - h - 6)
            if kind == "hrow" then qy = math.floor(y + h - 2) end
            if kind == "col" then qx, qy = math.floor(x + inward * (h + 16) - (inward < 0 and 18 or 0)), math.floor(y - 7) end
            color("papel_claro")
            love.graphics.rectangle("fill", qx, qy, 18, 14)
            color("sello")
            love.graphics.rectangle("line", qx + 0.5, qy + 0.5, 17, 13)
            number("x2", qx + 2, qy + 2, 2, Palette.sello)
        end
        if m and m.badge then
            color(m.ring)
            love.graphics.rectangle("fill", math.floor(x - h - 6), math.floor(y - h - 6), 12, 14)
            number(m.badge, math.floor(x - h - 3), math.floor(y - h - 4), 2, Palette.papel_claro)
        end
    end

    -- Puntero fijo arriba (tambores circulares): marca la recámara que dispara
    if circular then
        sprite("pointer_s", math.floor(cx - 7 * S / 2), D.y - 10 - math.floor((kick or 0) * 3 + 0.5), S)
    end

    -- Fogonazo en la recámara que dispara: la de arriba o, en fila, la del puntero.
    muzzle = muzzle * Settings.flash_factor()
    if muzzle > 0 then
        local fx, fy = cx, cy - DS.chamber_r * S
        if kind == "disk" or kind == "gatling" then fy = cy - geo.R end
        if not circular then
            local cur = math.max(1, math.min(n, math.floor(rot + 0.5)))
            fx, fy = chamber_center(D, cur, rot, n, geo)
        end
        color("fogonazo", muzzle)
        love.graphics.setLineWidth(3)
        love.graphics.circle("line", fx, fy, 22 + (1 - muzzle) * 18)
        love.graphics.setLineWidth(1)
        sprite("flash", fx - 16, fy - 16, 3, nil, muzzle)
    end
end
-- Silueta lateral de cada arma (1 carácter = 1 píxel del lienzo), mirando a la derecha. Va junto al
-- nombre del arma bajo el tambor para que cada arma se reconozca (no solo por su tambor).
-- k tinta, a acero, A acero claro, m madera, h latón. Se elige por la geometría del tambor.
M.GUN_ART = {
    drum6 = { -- revólver
        "......kk..................",
        ".....kaakkkkkkkkkkkkkkkkk.",
        ".....kaAAaaaaaaaaaaaaaaaak",
        ".....kaaaakkkkkkkkkkkkkkk.",
        "....kmmaaak...............",
        "...kmmmkkk................",
        "..kmmmk...................",
        ".kmmmk....................",
        ".kkkk.....................",
    },
    col = { -- carabina
        "...............................k",
        "kkkk.......kkkkkkkkkkkkkkkkkkkkk",
        "kmmmkkkkkkkaaaaaaaaaaaaaaaaaaaak",
        "kmmmmmmmmmkaAAkkkkkkkkkkkkkkkkkk",
        "kmmmmmmmmmmkkmmmmmmmmmmmmmk.....",
        "kmmmkkkkkk.k.kkkkkkkkkkkkkk.....",
        "kkkk.......kk...................",
    },
    hrow = { -- recortada
        "kkkk.......kkkkkkkkkkkkkk",
        "kmmmkkkkkkkaaaaaaaaaaaaak",
        "kmmmmmmmmmkkkkkkkkkkkkkkk",
        "kmmmmmmmmmkaaaaaaaaaaaaak",
        "kmmmkkkkkk.kkkkkkkkkkkkkk",
        "kkkk......kk.............",
    },
    disk = { -- trilladora
        "......kkkkkkkkkkkkkkkkkkkkkk",
        "..k..khhhaaaaaaaaaaaaaaaaaak",
        ".kak.khhhkkkkkkkkkkkkkkkkkkk",
        "..k.kkhhhaaaaaaaaaaaaaaaaaak",
        "..kk.khhhkkkkkkkkkkkkkkkkkkk",
        "....kkhhhaaaaaaaaaaaaaaaaaak",
        ".....kkkkkkkkkkkkkkkkkkkkkkk",
        "......kk...........kk.......",
    },
}
M.GUN_ART.gatling = M.GUN_ART.disk -- la Trilladora usa su silueta (el kind "disk" ya no lo usa ningún arma)
local GUN_INK = { k = "tinta", a = "acero", A = "acero_claro", m = "madera", h = "laton" }
-- Dibuja la silueta con la esquina superior izquierda en (x, y); flip = mirando a la izquierda.
local function draw_gun(kind, x, y, flip)
    local art = M.GUN_ART[kind]
    if not art then return 0 end
    local w = #art[1]
    for r, row in ipairs(art) do
        for c = 1, w do
            local ink = GUN_INK[row:sub(c, c)]
            if ink then
                color(ink)
                love.graphics.rectangle("fill", x + (flip and (w - c) or (c - 1)), y + r - 1, 1, 1)
            end
        end
    end
    return w
end

-- Medida de la caja de un texto del disparo en una zona de ancho zw: { w, h } más lo que hace
-- falta para dibujarlo (líneas, número y resto).
local function float_box(f, zw)
    local pop = f.age < 0.1 and 2 or 0 -- un par de píxeles más grande al salir
    if f.kind == "name" then
        local _, lines = F.name:getWrap(f.text, zw - 8)
        local tw = 0
        for _, l in ipairs(lines) do tw = math.max(tw, F.name:getWidth(l)) end
        return { w = tw + 8 + pop * 2, h = #lines * F.name:getHeight() + 6 + pop * 2, lines = lines, pop = pop }
    end
    local num, rest = f.text:match("^([%+%-]%d+)(.*)$")
    if num then
        local s = f.kind == "damage" and 4 or 3
        if f.kind == "damage" and pop > 0 then s = 5 end
        rest = rest:gsub("^%s+", "")
        local nw = number_width(num, s)
        local rw = rest ~= "" and (F.body:getWidth(rest) + 4) or 0
        return { w = nw + rw + 8, h = 5 * s + 6, num = num, rest = rest, s = s, nw = nw }
    end
    local _, lines = F.body:getWrap(f.text, zw - 8)
    local tw = 0
    for _, l in ipairs(lines) do tw = math.max(tw, F.body:getWidth(l)) end
    return { w = tw + 8, h = 14 + (#lines - 1) * LINE, lines = lines }
end

-- Textos del disparo encima de cada pistolero (Spec 008, tarea 10): el nombre de la bala sobre
-- quien dispara; daño, escudo, curación y estados sobre quien los recibe. Cada texto nuevo sale
-- abajo y empuja a los anteriores hacia arriba; se apagan al final de su vida.
-- head_bottom[side]: borde inferior de la cabecera de ese lado.
local function draw_floaters(a, head_bottom)
    for _, side in ipairs({ "player", "rival" }) do
        local zone = M.float_zone(side, head_bottom[side])
        local list, sizes = {}, {}
        for i = #a.floaters, 1, -1 do -- de la más nueva a la más vieja
            local f = a.floaters[i]
            if f.side == side then
                list[#list + 1] = f
                sizes[#sizes + 1] = float_box(f, zone.w)
            end
        end
        local boxes = M.place_floats(sizes, zone)
        for i, f in ipairs(list) do
            local b, m = boxes[i], sizes[i]
            if b then
                local fade = math.min(1, (f.life - f.age) / 0.3)
                local ink = FLOAT_COLOR[f.kind] or "tinta"
                color("papel_claro", fade)
                love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
                if f.kind == "name" then
                    local edge = f.bullet and Palette.bala[f.bullet] or Palette.tinta_suave
                    love.graphics.setColor(edge[1], edge[2], edge[3], fade)
                    love.graphics.setLineWidth(2)
                    love.graphics.rectangle("line", b.x + 1, b.y + 1, b.w - 2, b.h - 2)
                    love.graphics.setLineWidth(1)
                    love.graphics.setFont(F.name)
                    color("tinta", fade)
                    local lh = F.name:getHeight()
                    for k, l in ipairs(m.lines) do
                        love.graphics.printf(l, b.x, b.y + 4 + m.pop + (k - 1) * lh, b.w, "center")
                    end
                elseif m.num then
                    color(ink, fade)
                    love.graphics.rectangle("line", b.x + 0.5, b.y + 0.5, b.w - 1, b.h - 1)
                    number(m.num, b.x + 4, b.y + 3, m.s, Palette[ink], fade)
                    if m.rest ~= "" then
                        love.graphics.setFont(F.body)
                        love.graphics.print(m.rest, b.x + 4 + m.nw + 4, b.y + 3 + math.floor((5 * m.s - 14) / 2))
                    end
                else
                    color(ink, fade)
                    love.graphics.rectangle("line", b.x + 0.5, b.y + 0.5, b.w - 1, b.h - 1)
                    love.graphics.setFont(F.body)
                    for k, l in ipairs(m.lines) do
                        love.graphics.printf(l, b.x, b.y - 1 + (k - 1) * LINE, b.w, "center")
                    end
                end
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
    if v.hot then
        return Text.hot_intent(v.intent, with_desc) -- turno caliente del rival (Spec 013 R1.11)
    elseif v.intent == "reload" then
        return with_desc and "Recarga: no dispara este turno" or "Recarga"
    elseif v.intent == "spin" then
        return with_desc and "Gira: la bala siguiente no se conoce" or "Gira"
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
        if not busy and d.weapon.independent_barrels then
            -- Caños independientes (Recortada): sin puntero que seguir. Con la cola vacía, los caños que
            -- siguen vivos según las reglas (Duel:visible), para que "Ahora" no anuncie un caño gastado
            -- cuando el otro aún se puede disparar (Spec 015 R2.3, tarea 8).
            e.pvis = {}
            for i, v in ipairs(d:visible("player")) do
                if i > Duel.VISIBLE.player then break end
                e.pvis[i] = v
            end
        else
            e.pvis = visible_from(ps, a:view_pointer("player"), Duel.VISIBLE.player)
        end
        -- Combos (Spec 012 R3.8) y Respiro del Lazo (Spec 015 R1.3): con la cola vacía, las marcas
        -- combo y lasso_resist de Duel:visible por recámara.
        if not busy then
            local combo, resist = {}, {}
            for _, v in ipairs(d:visible("player")) do
                if v.slot and v.combo and not combo[v.slot] then combo[v.slot] = v.combo end
                if v.slot and v.lasso_resist then resist[v.slot] = true end
            end
            for _, v in ipairs(e.pvis) do
                v.combo = combo[v.slot]
                v.lasso_resist = resist[v.slot]
            end
        end
    end
    -- Rival: con la cola vacía su intención sale de las reglas (Duel:visible, con "Recarga" y
    -- "Desconocida"); mientras se anima, del modelo mostrado.
    if not a.spinning.rival then
        e.rvis = M.shown_rival(d, busy and visible_from(rs, a:view_pointer("rival"), Duel.VISIBLE.rival) or d:visible("rival"))
    end
    -- Rival con un arma de varias balas por disparo (Spec 009 R8): si va a disparar, las recámaras
    -- de ese disparo. Parado, de las reglas (Preview.volley, con el daño total); animando, del
    -- modelo mostrado (solo nombres).
    local rper = M.volley_size(d, "rival")
    if rper > 1 and e.rvis[1] and e.rvis[1].intent == "fire" then
        if busy then
            e.rvolley = { list = visible_from(rs, a:view_pointer("rival"), rper), count = rper }
        else
            local vol = Preview.volley(d, "rival", rper)
            e.rvolley = { list = vol.shots, count = vol.count, preview = vol }
        end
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
    local text = item_text(v, true)
    -- Respiro del Lazo (Spec 015 R1.3) también durante la animación: opts.lasso_free viene del modelo
    -- mostrado (el blanco está suelto); el texto estático del Lazo no puede decir que enlaza.
    if busy and opts and opts.lasso_free and v.bullet == "lazo" and live_entry(v) then
        text = Text.with_lasso_resist(text, opts.target)
    end
    return text
end

-- Plan del tambor vivo de un combatiente (nominal por orden, D-056).
local function live_plan(f)
    local cyl = f.cylinder
    return Preview.plan(cyl.slots, { trait = f.trait_def, chain_bonus = f.chain_bonus, bonus = f.bonus, spent = cyl.spent,
        damage_mod = f.damage_mod, damage_mod_name = f.damage_mod_name })
end

-- Texto corto ("Luego", "Después") con la marca de Text.plan_tag si la recámara recibe un bonus.
local function short_text(v, plan)
    local text = item_text(v, false)
    if plan and live_entry(v) then
        local tag = Text.plan_tag(plan[v.slot])
        if tag then text = text .. " " .. tag end
    end
    -- Respiro del Lazo (Spec 015 R1.3): el blanco está suelto, el Lazo solo hará su daño.
    if v.lasso_resist then text = text .. " " .. Text.LASSO_RESIST_TAG end
    return text
end

-- Añade a text las marcas de combo (Text.combo_tag, Spec 012 R3.8) de las n primeras entradas de
-- list (las de Duel:visible llevan combo = id), sin repetir. Sin texto o sin combos, text tal cual.
local function combo_tags(text, list, n)
    if not text then return text end
    local seen = {}
    for k = 1, math.min(n, #list) do
        local id = list[k].combo
        if id and not seen[id] then
            seen[id] = true
            text = text .. " " .. Text.combo_tag(id)
        end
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
    local shown = view.anim.shown
    local player = { target = "rival", lasso_free = shown.rival and shown.rival.lasso_free }
    if e.choosing then
        for i, v in ipairs(e.options) do t.options[i] = shot_text(d, "player", v, busy, player) end
    elseif not view.anim.spinning.player and not e.winner and #e.pvis > 0 then
        local plan = not busy and live_plan(d.player) or nil
        local per = M.volley_size(d)
        if per > 1 then
            -- Un disparo de varias balas (Trilladora): "Ahora" las describe juntas; sin Luego/Después,
            -- que repetirían las mismas recámaras.
            -- Parada la animación, con el daño total (Spec 009 R8).
            t.now = busy and M.volley_text(e.pvis, per, d.player.upgrades)
                or Text.volley_desc(Preview.volley(d, "player", per), { target = "rival", upgrades = d.player.upgrades })
            t.now = combo_tags(t.now, e.pvis, per)
        else
            t.now = combo_tags(shot_text(d, "player", e.pvis[1], busy, player), e.pvis, 1)
            if e.pvis[2] then t.later = combo_tags(short_text(e.pvis[2], plan), { e.pvis[2] }, 1) end
            if e.pvis[3] then t.after = short_text(e.pvis[3], plan) end
        end
    end
    if #e.rvis > 0 and not e.winner then
        if e.rvolley then
            -- Varias balas en un disparo: todas en la intención; sin "Después", que repetiría las mismas.
            local rv = e.rvolley
            t.intent = rv.preview and Text.volley_desc(rv.preview, { target = "player", upgrades = d.rival.upgrades })
                or M.volley_text(rv.list, rv.count, d.rival.upgrades)
            t.intent = combo_tags(t.intent, e.rvis, rv.count)
        else
            t.intent = combo_tags(shot_text(d, "rival", e.rvis[1], busy,
                { target = "player", both_values = true, lasso_free = shown.player and shown.player.lasso_free }), e.rvis, 1)
            if e.rvis[2] then t.rival_after = short_text(e.rvis[2], not busy and live_plan(d.rival) or nil) end
        end
    end
    return t
end

-- "Etiqueta [icono] Nombre[: efecto]" en una o dos líneas. v: entrada de visible (o una bala).
-- text: la cadena ya calculada (panel_texts); si falta, item_text. upgrades (opcional): mejoras del
-- Armero (Spec 015 R13); marca "+2" junto al nombre de la bala. Devuelve la x final y las líneas.
local function bullet_item(x, y, w, label, v, with_desc, text, upgrades)
    if type(v) ~= "table" then v = { bullet = v, intent = "fire" } end
    local bullet = v.bullet
    love.graphics.setFont(F.body)
    color("tinta_suave")
    love.graphics.print(label, x, y)
    local ix = x + F.body:getWidth(label) + 4
    if v.intent == "reload" then
        sprite("icon_reload", ix, y + 4)
    elseif v.intent == "spin" then
        love.graphics.print("G", ix + 2, y)
    elseif v.intent == "wait" then
        color("sello")
        love.graphics.print("-", ix + 2, y)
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
    -- Mejora del Armero (Spec 015 R13): marca junto al nombre de la bala, no al final (Spec 016 R10).
    if bullet and upgrades then text = Text.with_upgrade_mark(text, bullet, upgrades) end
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
    local shake_k = Settings.shake_factor()
    local sx, sy = a:shake(SHAKE.x * shake_k, SHAKE.y * shake_k)
    love.graphics.translate(math.floor(sx + 0.5), math.floor(sy + 0.5))
    color("sombra")
    love.graphics.rectangle("fill", 12, 12, 620, 340)
    color("papel")
    love.graphics.rectangle("fill", 8, 8, 620, 340)
    love.graphics.setLineStyle("rough")
    color("papel_osc")
    love.graphics.rectangle("line", 12.5, 12.5, 611, 331)
    if self.backdrop then self.backdrop:draw(love.graphics, Settings.get("low_flash")) end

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
    -- Suceso (R2.10): las recámaras que gastaría [1], resaltadas.
    local iv = M.incident_view(self)
    if iv and iv.stage == "choice" then
        for _, slot in ipairs(iv.slots) do pmarks[slot] = { ring = "sello", width = 3 } end
    end
    local rseen, rmarks, rvis = {}, {}, entries.rvis
    -- Lo que el rival ya disparó se ve gastado; el resto de su tambor queda oculto.
    for slot = 1, #rs.slots do
        if rs.spent[slot] then rseen[slot] = true end
    end
    if not a.spinning.rival then
        for _, v in ipairs(rvis) do
            if v.slot then rseen[v.slot] = true end
        end
        if rvis[1] and rvis[1].slot then rmarks[rvis[1].slot] = { ring = "fogonazo", width = 3 } end
        -- Disparo de varias balas del rival (R8): se ven y se marcan todas las de su intención.
        for _, v in ipairs(entries.rvolley and entries.rvolley.list or {}) do
            if v.slot then
                rseen[v.slot] = true
                rmarks[v.slot] = { ring = "fogonazo", width = 3 }
            end
        end
    end
    -- Recámara donde acaba de pararse un giro (Spec 009 R4.3): anillo grueso que parpadea un momento.
    for _, side in ipairs({ "player", "rival" }) do
        local l = a.landed[side]
        if l and not a.spinning[side] and math.floor(l.t / 0.2) % 2 == 0 then
            local marks = side == "player" and pmarks or rmarks
            marks[l.slot] = { ring = "sello", width = 5 }
        end
    end

    local geo = { player = drum_geo(d.player_weapon), rival = drum_geo(d.rival_weapon) }
    local hud = { player = M.hud("player", d.player_weapon), rival = M.hud("rival", d.rival_weapon) }
    -- Calentón (Spec 013 R1.11): quién tiene el turno caliente; la corona se tiñe y humea (Spec 014 R3.4).
    local hot = M.hot_marks(d, a:busy())
    local hot_age = self.hot_age or { player = 0, rival = 0 }
    draw_drum(ps, L.player.drum, a.rot.player, pseen, pmarks, Traits.has(d.player, "double_first_slot"), a.muzzle.player, a.kick.player, geo.player,
        M.drum_links(ps, d.player_weapon), { on = hot.player, age = hot_age.player }, d.player.upgrades)
    draw_drum(rs, L.rival.drum, a.rot.rival, rseen, rmarks, false, a.muzzle.rival, a.kick.rival, geo.rival,
        M.drum_links(rs, d.rival_weapon), { on = hot.rival, age = hot_age.rival }, nil)
    -- Sello "CALIENTE" sobre el tambor de quien tiene el turno caliente.
    for _, side in ipairs({ "player", "rival" }) do
        if hot[side] then
            local D = L[side].drum
            love.graphics.setFont(F.body)
            local hf = fitting(Text.HOT_MARK, 2 * DRUM_HALF - 16, { "name", "body" })
            love.graphics.setFont(hf)
            local tw = hf:getWidth(Text.HOT_MARK)
            -- En la esquina de arriba hacia fuera, donde no tapa recámaras ni el puntero.
            local hx = side == "player" and math.floor(D.x + 8) or math.floor(D.x + 2 * DRUM_HALF - tw - 8)
            local hy = math.floor(D.y - hf:getHeight() - 6) -- encima del tambor: no tapa el puntero ni las recámaras
            color("sello")
            love.graphics.rectangle("fill", hx - 4, hy - 1, tw + 8, hf:getHeight() + 2)
            color("papel_claro")
            love.graphics.print(Text.HOT_MARK, hx, hy)
        end
    end
    -- Pistoleros mirándose, con la pose que pone la animación según los eventos (R1.3, R1.4).
    local figs = M.figure_ids(run, Looks.get(run.character.id))
    for _, side in ipairs({ "player", "rival" }) do
        local P, p = L[side].fig, a.pose[side]
        local x, y = P.x, P.y
        local fr = Figures.poses[p.name].frames[Figure.frame_at(p.name, p.t)]
        if fr.rot then
            -- Tumbado: hacia el centro, para no tapar su tambor, y en el suelo.
            x = x + (side == "player" and L.fall.x or -L.fall.x)
            y = y + L.fall.y
        end
        Figure.draw(figs[side], p.name, p.t, x, y, S, side == "rival")
    end
    local head_bottom = {
        player = draw_head(d.player.name, ps, L.player.head, true, a, "player", hud.player.status),
        rival = draw_head(d.rival.name, rs, L.rival.head, false, a, "rival", hud.rival.status),
    }

    -- Contador de balas sin gastar bajo cada tambor (R10.2); M es la capacidad del arma.
    love.graphics.setFont(F.body)
    for _, side in ipairs({ "player", "rival" }) do
        local D = L[side].drum
        local live = a:live_count(side)
        color(live == 0 and "sello" or "tinta")
        local weapon = side == "player" and d.player_weapon or d.rival_weapon
        local region = hud[side].region -- la columna de la Carabina queda fuera de esta franja
        -- Placa del arma: silueta y nombre, encima del contador.
        local kind = geo[side].kind
        local art = M.GUN_ART[kind]
        local name = weapon.name or ""
        local gw = art and #art[1] or 0
        local tw = gw + 4 + F.body:getWidth(name)
        local gx = math.floor(region.x + (region.w - tw) / 2)
        local gy = L[side].plate.y
        -- El arma del rival apunta hacia ti (a la izquierda).
        draw_gun(kind, gx, gy + 6 - math.floor((art and #art or 0) / 2), side == "rival")
        color("tinta_suave")
        love.graphics.print(name, gx + gw + 4, gy)
        color(live == 0 and "sello" or "tinta")
        love.graphics.printf("Balas: " .. live .. " de " .. weapon.capacity, region.x, L[side].count.y, region.w, "center")
    end

    -- Debajo de tu tambor: lo que vas a disparar (o las opciones del Tahúr).
    local winner = a.winner or (over and d.winner)
    -- La columna de la Carabina acaba por encima de estas filas: tienen todo el ancho.
    local R = { x = L.player.rows.x, y = L.player.rows.y, w = L.player.rows.w }
    if choosing then
        local y = R.y
        for i, v in ipairs(entries.options) do
            local _, n = bullet_item(R.x, y, R.w, "Opción " .. i .. ":", v, true, texts.options[i], d.player.upgrades)
            y = y + n * LINE
        end
    elseif a.spinning.player then
        love.graphics.setFont(F.body)
        color("tinta_suave")
        love.graphics.print("El tambor gira...", R.x, R.y)
    elseif not winner and #pvis > 0 then
        local label = (hot.player or d:must_reload()) and "Carga:" or "Ahora:"
        local _, n = bullet_item(R.x, R.y, R.w, label, pvis[1], true, texts.now, d.player.upgrades)
        local y = R.y + n * LINE
        local x2 = R.x - 12
        if texts.later then x2 = bullet_item(R.x, y, R.w, "Luego:", pvis[2], false, texts.later, d.player.upgrades) end
        if texts.after and pvis[3] then bullet_item(x2 + 12, y, R.w - (x2 + 12 - R.x), "Después:", pvis[3], false, texts.after, d.player.upgrades) end
    end

    -- Debajo del tambor rival: su intención y la siguiente.
    if #rvis > 0 and not winner then
        local RR = { x = L.rival.rows.x, y = L.rival.rows.y, w = L.rival.rows.w }
        local _, n = bullet_item(RR.x, RR.y, RR.w, "Intención:", rvis[1], true, texts.intent, d.rival.upgrades)
        if rvis[2] and texts.rival_after then bullet_item(RR.x, RR.y + n * LINE, RR.w, "Después:", rvis[2], false, texts.rival_after, d.rival.upgrades) end
    end

    -- Columna central
    local C = L.center
    local info = M.center_info(run, not winner and iv or nil)
    love.graphics.setFont(F.body)
    color("tinta_suave")
    local left = not winner and not busy and d:rounds_left()
    if left and left <= 3 then
        color("sello")
        love.graphics.printf(left == 1 and "Última ronda" or ("Desempate en " .. left .. " rondas"), C.x, C.y, C.w, "center")
    else
        love.graphics.printf(info.head, C.x, C.y, C.w, "center")
    end
    local ty = C.y + LINE
    if info.condition then
        -- Condición del duelo (R3.3): icono y frase en una línea, en rojo.
        local tw = F.body:getWidth(info.condition)
        local ix = math.floor(C.x + (C.w - tw - 12) / 2)
        if tw + 12 <= C.w then
            sprite("icon_" .. info.icon, ix, ty + 4)
            color("sello")
            love.graphics.print(info.condition, ix + 12, ty)
            ty = ty + LINE
        else
            -- No cabe en una línea: icono centrado y la frase debajo.
            sprite("icon_" .. info.icon, math.floor(C.x + C.w / 2 - 4), ty + 2)
            color("sello")
            ty = ty + LINE + wrap(info.condition, C.x, ty + LINE, C.w, "center") * LINE
        end
    end
    local trait = Text.trait_text(run.character, d.player_weapon) .. "."
    if winner and d.tiebreak then
        trait = string.format("Tú %.1f%% / Rival %.1f%%", 100 * d.player.hp / d.player.max_hp,
            100 * d.rival.hp / d.rival.max_hp):gsub("%.", ",")
    elseif left and left <= 3 then
        trait = "Gana el mayor % de salud. Si empatan, " .. (d.first == "rival" and "ganas tú." or "gana el rival.")
    end

    local headline, sub
    local forced_flag = false
    if winner then
        headline = winner == "player" and "HAS GANADO" or "HAS PERDIDO"
        if d.tiebreak then
            sub = Text.tiebreak_reason(d.tiebreak)
        elseif winner == "player" and run.mode == "camino" and run:duel_number() >= Balance.camino.duels then
            sub = "Has completado El Camino."
        elseif winner == "player" and run.mode == "azar" then
            sub = Text.azar_win((run.azar_streak or 0) + 1)
        elseif winner == "player" and run.mode ~= "practice" then
            sub = M.heal_message(run)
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
        headline = (a.step and a.step.ev.type == "reload") and "RECARGAS" or "DISPARAS"
    elseif iv and iv.stage == "choice" then
        -- Suceso (Spec 012 R2.10): eliges cómo pagas.
        headline = Text.INCIDENT_HEADLINE
        forced_flag = true
        sub = Text.INCIDENT_CHOICE_SUB
    elseif d:must_reload() then
        -- Recarga obligatoria (R10.4): cartel antes de recargar.
        local live = d:player_live_left()
        headline = Text.forced_headline(live)
        forced_flag = true
        sub = Text.forced_sub(live, d:reload_cost().free)
    elseif iv and iv.stage == "warned" then
        -- Turno del aviso: el cartel con la frase; se paga al empezar el turno siguiente.
        headline = Text.INCIDENT_HEADLINE
        forced_flag = true
        sub = Text.incident_warn(iv.id) .. " " .. Text.INCIDENT_BOTH
    elseif d:can_wait() then
        -- Turno caliente (D-155): cartel como el de la recarga obligatoria, que no se pasa por alto.
        headline = Text.HOT_HEADLINE
        forced_flag = true
        sub = Text.hot_sub(d:can_reload())
    elseif self.cutting and d:can_cut() then
        -- Eligiendo la dirección del Corte: solo valen esos botones.
        headline = "TU TURNO"
        sub = Text.CUT_PICK_SUB
    else
        headline = "TU TURNO"
        -- Primer turno (Spec 015 R2.3): se dice antes de disparar y no se ofrece la descarga de varios.
        local limited = d:first_turn_limited()
        local keys = { d.weapon.independent_barrels and (limited and "Espacio o D dispara un caño"
                or "Espacio o D dispara un caño, F ambos")
            or ((d:can_fire_all() and not limited) and "Espacio dispara uno, D los dos" or "Espacio dispara") }
        if d:can_spin() then keys[#keys + 1] = "G gira"
        elseif d:can_lever() then keys[#keys + 1] = "G palanca (salta la bala)" end
        if d:can_cut() then keys[#keys + 1] = "C corte" end
        if d:can_reload() then keys[#keys + 1] = "R recarga" end
        sub = (limited and (Text.FIRST_TURN_LOG .. " ") or "") .. table.concat(keys, ", ") .. "."
    end
    -- Con Mediodía no se repite: la columna central ya dice que no se puede girar.
    -- Con el cartel del suceso tampoco: no cabría.
    if not busy and not winner and not choosing and not forced_flag and d:can_fire() and not d:can_spin()
        and d.condition ~= "mediodia" then
        sub = (sub and (sub .. " ") or "") .. "No quedan giros en este duelo."
    end
    local forced = forced_flag
    -- Alto del titular (sello o texto) y de la ayuda, para que nada baje a la fila de botones.
    local head_font, head_lines, head_h
    if winner or forced then
        head_font = fitting(headline, C.w - 12, { "banner", "title", "name" })
        local _, lines = head_font:getWrap(headline, C.w - 12)
        head_lines = lines
        head_h = #lines * head_font:getHeight() + 6 + 4
    else
        head_font = fitting(headline, C.w, { "title", "name" })
        head_h = head_font:getHeight() + 6
    end
    local sub_h = 0
    if sub then
        local _, sl = F.body:getWrap(sub, C.w)
        sub_h = #sl * LINE
    end
    local bottom = L.button.y - 2
    -- El rasgo va si cabe; si no, se omite (ya sale en la carga y en la selección).
    local _, tl = F.body:getWrap(trait, C.w)
    if ty + #tl * LINE + 8 + head_h + sub_h <= bottom then
        color("tinta_suave")
        ty = ty + wrap(trait, C.x, ty, C.w, "center") * LINE
    end
    local head_y = math.max(ty + 8, 128)
    head_y = math.max(ty + 2, math.min(head_y, bottom - sub_h - head_h))
    local sub_y
    if winner or forced then
        -- Sello de victoria o derrota; si no cabe en una línea, en dos.
        local font = head_font
        love.graphics.setFont(font)
        local lines = head_lines
        local lh = font:getHeight()
        local tw = 0
        for _, l in ipairs(lines) do tw = math.max(tw, font:getWidth(l)) end
        tw = tw + 12
        local th = #lines * lh + 6
        local bx, by = math.floor(C.x + (C.w - tw) / 2), head_y
        sub_y = by + th + 4
        local ink = (forced or winner == "player") and "sello" or "tinta"
        color("papel_claro")
        love.graphics.rectangle("fill", bx, by, tw, th)
        color(ink)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", bx + 1, by + 1, tw - 2, th - 2)
        love.graphics.setLineWidth(1)
        for i, l in ipairs(lines) do
            love.graphics.printf(l, bx, by + 4 + (i - 1) * lh, tw, "center")
        end
    else
        local font = head_font
        love.graphics.setFont(font)
        color(headline == "TURNO RIVAL" and "sello" or "tinta")
        love.graphics.printf(headline, C.x, head_y, C.w, "center")
        sub_y = head_y + font:getHeight() + 6
    end
    if sub then
        love.graphics.setFont(F.body)
        color("tinta_suave")
        wrap(sub, C.x, sub_y, C.w, "center")
    end

    -- Botones: durante la animación, los últimos apagados (no responden).
    if busy then
        for _, b in ipairs(self.last_buttons) do draw_button(b, false) end
    else
        self.last_buttons = self:buttons()
        for _, b in ipairs(self.last_buttons) do
            draw_button(b, true, self.mx and on(b, self.mx, self.my))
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

    -- Cartel de la condición del duelo (D-155): nombre grande y su frase, unos segundos al empezar.
    if (self.cond_t or 0) > 0 and d.condition and not winner then
        local nm = Text.condition_name(d.condition):upper()
        local desc = Text.condition_desc(d.condition) or ""
        local bw, bx, by = C.w + 40, math.floor(C.x - 20), 130
        local nf = fitting(nm, bw - 16, { "banner", "title", "name" })
        love.graphics.setFont(F.body)
        local _, dl = F.body:getWrap(desc, bw - 16)
        local bh = nf:getHeight() + #dl * LINE + 24
        color("papel_claro")
        love.graphics.rectangle("fill", bx, by, bw, bh)
        color("sello")
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", bx + 1, by + 1, bw - 2, bh - 2)
        love.graphics.setLineWidth(1)
        love.graphics.setFont(nf)
        love.graphics.printf(nm, bx, by + 6, bw, "center")
        love.graphics.setFont(F.body)
        color("tinta")
        love.graphics.printf(desc, bx + 8, by + 12 + nf:getHeight(), bw - 16, "center")
    end
    draw_floaters(a, head_bottom)
    love.graphics.pop()
    color("blanco")
    Canvas.finish()
end

return M
