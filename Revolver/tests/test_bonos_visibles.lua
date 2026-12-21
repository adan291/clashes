-- Spec 005, tarea 1: prueba de exploración de la condición del fallo (Property 1).
-- El texto que muestra la pantalla debe llevar el daño real del disparo y el origen de cada
-- modificador (Rebote, x2 de El Chico, Plata, Punta hueca, cadena, Saloon).
--
-- **Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 1.10, 2.11**
--
-- En el código sin arreglar estas pruebas fallaban (tarea 1, guardadas sin ejecutar). Desde la
-- tarea 3.8 son test_* y pasan con el arreglo.
--
-- El daño real sale de reconstruir el mismo estado (misma semilla y mismas acciones) y disparar.
-- Daño bruto = amount + absorbed + (dodged or 0) de los eventos damage del disparo.
local t = require("tests.t")
local Run = require("src.rules.run")
local Loadout = require("src.rules.loadout")
local DuelView = require("src.ui.duel_view")
local LoadView = require("src.ui.load_view")

local S = {}

local SEED = 7

-- Partida en el duelo 1 con la carga `bullets` (6 recámaras) y ajustes de estado:
-- o = { add = balas extra en la cartuchera, bonus = Saloon, pointer, spent = {recámaras},
--       rival_hp, rival_shield, next_bonus, rival_next_bonus, set = {[slot] = bala},
--       rival_set_current = bala, actions = function(run) }
local function make(char, bullets, o)
    o = o or {}
    local run = Run.new(char, o.seed or SEED)
    for _, id in ipairs(o.add or {}) do assert(run.bandolier:add(id), "cartuchera llena") end
    run.load = Loadout.new(run.bandolier, bullets, 6)
    for i = 1, 6 do assert(run.load:bullets()[i] == (bullets[i] or false), "carga " .. i) end
    run.opponent.condition = nil -- sin Tormenta ni Mediodía: no es lo que se prueba
    run.bonus_next_duel = o.bonus
    local events = assert(run:close_and_spin())
    local d = run.duel
    if d.phase == "player" or d.phase == "choose" then
        if o.pointer then d.player.cylinder.pointer = o.pointer end
        for slot, id in pairs(o.set or {}) do d.player.cylinder:set(slot, id) end
        for _, s in ipairs(o.spent or {}) do d.player.cylinder:spend(s) end
        if o.rival_hp then d.rival.hp = o.rival_hp end
        if o.rival_shield then d.rival.shield = o.rival_shield end
        if o.next_bonus then d.player.next_bonus = o.next_bonus end
        if o.shots then d.player.shots_since_reload = o.shots end -- disparos desde la recarga (Plata)
        if o.rival_next_bonus then d.rival.next_bonus = o.rival_next_bonus end
        if o.rival_set_current then
            d.rival.cylinder:set(d.rival.cylinder:index_ahead(0), o.rival_set_current)
        end
    end
    if o.actions then o.actions(run) end
    return run, events
end

local function view_of(run, events)
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, SEED)
    v:skip()
    return v
end

local function raw_damage(events, side)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == "damage" and ev.source == side and not ev.cause then
            n = n + ev.amount + (ev.absorbed or 0) + (ev.dodged or 0)
        end
    end
    return n
end

-- ¿Aparece el número n como número entero suelto en el texto?
local function has_number(text, n)
    for num in tostring(text):gmatch("%d+") do
        if tonumber(num) == n then return true end
    end
    return false
end

local function has(text, piece)
    return tostring(text):find(piece, 1, true) ~= nil
end

local function check(text, real, pieces, label)
    t.truthy(has_number(text, real), label .. ": el texto debe tener el daño real " .. real .. " (texto: \"" .. tostring(text) .. "\")")
    for _, p in ipairs(pieces or {}) do
        t.truthy(has(text, p), label .. ": el texto debe nombrar \"" .. p .. "\" (texto: \"" .. tostring(text) .. "\"; disparo real " .. real .. ")")
    end
end

-- Texto de "Ahora" y daño real del disparo del jugador en el mismo estado.
local function now_and_real(char, bullets, o)
    local run, events = make(char, bullets, o)
    t.eq(run.duel.phase, "player", "es tu turno")
    local text = DuelView.panel_texts(view_of(run, events)).now
    local run2 = make(char, bullets, o)
    return text, raw_damage(run2.duel:player_fire(), "player"), run
end

local CHICO = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" }
local VIUDA = { "plomo", "fuego", "plomo", "punta_hueca", "fogueo", "plomo" }
local PREDICADOR = { "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble" }

-- 1.1: bonus de Rebote pendiente y Plomo actual.
function S.test_rebote_pendiente_en_ahora()
    local o = { pointer = 4, actions = function(run)
        run.duel:player_fire()
        run.duel:rival_turn()
    end }
    local text, real, run = now_and_real("chico", CHICO, o)
    t.eq(run.duel.player.next_bonus, 2, "Rebote pendiente")
    t.eq(real, 5, "disparo real")
    check(text, real, { "Rebote" }, "Ahora con Rebote pendiente")
end

-- 1.5: Plomo en la recámara 1 de El Chico.
function S.test_doble_de_el_chico_en_ahora()
    local text, real = now_and_real("chico", CHICO, { pointer = 1 })
    t.eq(real, 6, "disparo real")
    check(text, real, { "dos veces" }, "Ahora en la recámara 1 de El Chico")
end

-- Caso límite (D-011): el rival a 1 de salud; El Chico solo resuelve una vez.
function S.test_doble_de_el_chico_con_rival_a_1()
    local text, real = now_and_real("chico", CHICO, { pointer = 1, rival_hp = 1 })
    t.eq(real, 3, "disparo real")
    check(text, real, {}, "Ahora con el rival a 1")
    t.truthy(not has_number(text, 6), "no debe prometer 6: " .. tostring(text))
end

-- 1.4: Plata con 3 disparos desde la recarga (Spec 016 R5.5).
function S.test_plata_con_disparos_desde_la_recarga()
    local bullets = { "plomo", "fuego", "plata", "punta_hueca", "fogueo", "plomo" }
    local text, real = now_and_real("viuda", bullets, { add = { "plata" }, pointer = 3, spent = { 1, 2 }, shots = 3 })
    t.eq(real, 5, "disparo real")
    check(text, real, { "3 disparos desde la recarga" }, "Ahora con Plata")
end

-- 1.6: Punta hueca con el rival con escudo.
function S.test_punta_hueca_con_escudo()
    local text, real = now_and_real("viuda", VIUDA, { pointer = 4, rival_shield = 6 })
    t.eq(real, 2, "disparo real")
    check(text, real, { ": 2 de daño", "con escudo" }, "Ahora con Punta hueca")
end

-- 1.7: El Predicador repite Plomo.
function S.test_cadena_de_el_predicador()
    local o = { pointer = 1, actions = function(run)
        run.duel:player_fire()
        run.duel:rival_turn()
    end }
    local text, real, run = now_and_real("predicador", PREDICADOR, o)
    t.eq(run.duel.player.last_fired, "plomo", "cadena abierta")
    t.eq(real, 5, "disparo real")
    check(text, real, { "+2", "cadena" }, "Ahora con la cadena")
end

-- 1.8: Saloon en Plomo.
function S.test_saloon_en_ahora()
    local load = { "fogueo", false, "plomo", "plomo", "plomo", "plomo" } -- la primera con Plomo es la 3
    local text, real = now_and_real("chico", load, { pointer = 3, bonus = { pos = 1, bullet_id = "plomo", amount = 3 } })
    t.eq(real, 6, "disparo real")
    check(text, real, { "+3", "Saloon" }, "Ahora con Saloon")
end

-- 1.9: "Luego" en el duelo, la bala que recibe el +2 del Rebote actual.
function S.test_luego_tras_rebote()
    local run, events = make("chico", CHICO, { pointer = 4 })
    local texts = DuelView.panel_texts(view_of(run, events))
    t.truthy(has(texts.later, "+2"), "Luego debe marcar +2 (texto: \"" .. tostring(texts.later) .. "\")")
end

-- 1.9: intención del rival con bonus de Rebote pendiente.
function S.test_intencion_con_rebote_pendiente()
    local o = { rival_next_bonus = 4, rival_set_current = "plomo" }
    local run, events = make("chico", CHICO, o)
    local text = DuelView.panel_texts(view_of(run, events)).intent
    -- real: en el mismo estado el jugador dispara una recámara vacía y juega el rival
    local run2 = make("chico", CHICO, o)
    local d = run2.duel
    d.player.cylinder:set(d.player.cylinder:index_ahead(0), false)
    d:player_fire()
    local real = raw_damage(d:rival_turn(), "rival")
    t.eq(real, 7, "disparo real del rival")
    check(text, real, { "Rebote" }, "Intención con Rebote pendiente")
end

-- 1.10: opciones de El Tahúr con bonus de Rebote pendiente.
function S.test_opciones_de_el_tahur()
    local TAHUR = { "plomo", "fogueo", "doble", "plomo", "rebote", "plomo" }
    local run, events = make("tahur", TAHUR, { next_bonus = 4 })
    local d = run.duel
    t.eq(d.phase, "choose", "El Tahúr elige el giro inicial")
    local texts = DuelView.panel_texts(view_of(run, events))
    for i = 1, 2 do
        local run2 = make("tahur", TAHUR, { next_bonus = 4 })
        run2.duel:player_choose_spin(i)
        local real = raw_damage(run2.duel:player_fire(), "player")
        if real > 0 then
            check(texts.options[i], real, {}, "Opción " .. i .. " de El Tahúr")
        end
    end
end

-- Propiedad con un bucle corto de semillas: con un bonus de Rebote pendiente, "Ahora" muestra el
-- daño real de cualquier recámara con daño.
function S.test_propiedad_ahora_muestra_dano_real()
    local checked = 0
    for seed = 1, 12 do
        local o = { seed = seed, pointer = (seed - 1) % 6 + 1, next_bonus = 4 }
        local text, real = now_and_real("chico", CHICO, o)
        if real > 0 then
            check(text, real, {}, "semilla " .. seed .. ", recámara " .. o.pointer)
            checked = checked + 1
        end
    end
    t.truthy(checked > 0, "se ha comprobado algún disparo con daño")
end

-- Carga: panel de una recámara del tambor de El Chico (carga inicial).
local function load_info(slot)
    local run = Run.new("chico", SEED)
    local v = setmetatable({}, { __index = LoadView })
    v:enter(run, SEED)
    v.banner = false
    local x, y = LoadView.chamber_center(slot)
    v:pointer_move(x, y)
    return v:info_texts()
end

-- 1.2: la recámara 5 va tras el Rebote de la 4.
function S.test_carga_bala_tras_rebote()
    local info = load_info(5)
    t.eq(info.id, "plomo")
    t.truthy(has(info.desc, "+2"), "carga, recámara 5: debe decir +2 (texto: \"" .. tostring(info.desc) .. "\")")
    t.truthy(has(info.desc, "recámara 4"), "carga, recámara 5: debe nombrar la recámara 4 (texto: \"" .. tostring(info.desc) .. "\")")
end

-- 1.3: el Rebote dice quién recibe su +4.
function S.test_carga_rebote_nombra_receptora()
    local info = load_info(4)
    t.eq(info.id, "rebote")
    t.truthy(has(info.desc, "Plomo") and has(info.desc, "recámara 5"),
        "carga, Rebote: debe nombrar Plomo (recámara 5) (texto: \"" .. tostring(info.desc) .. "\")")
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
