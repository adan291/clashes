-- Pantalla del duelo en el lienzo (Spec 002 R5.5): botones dentro de 640x360, clic con
-- coordenadas de ventana a escala 2 y ningún color suelto. Sin ventana: no se dibuja.
local t = require("tests.t")
local DuelView = require("src.ui.duel_view")
local Canvas = require("src.ui.canvas")
local Run = require("src.rules.run")

local S = {}

-- Cada geometria de tambor tiene su silueta de arma con todas las filas del mismo ancho.
function S.test_siluetas_de_arma()
    for _, kind in ipairs({ "drum6", "disk", "hrow", "col" }) do
        local art = DuelView.GUN_ART[kind]
        t.truthy(art, "silueta de " .. kind)
        for i, row in ipairs(art) do t.eq(#row, #art[1], kind .. " fila " .. i) end
        t.truthy(#art <= 12, kind .. " cabe en una linea de texto")
    end
end
local function open(char, seed)
    local run = Run.new(char, seed)
    local events = run:close_and_spin()
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, seed)
    v:skip()
    return v, run
end

function S.test_botones_dentro_del_lienzo()
    for _, char in ipairs({ "chico", "tahur" }) do
        local v, run = open(char, 3)
        local list = v:buttons()
        t.truthy(#list >= 1, "hay botones en tu turno")
        for _, b in ipairs(list) do
            t.truthy(b.x >= 0 and b.y >= 0 and b.x + b.w <= Canvas.W and b.y + b.h <= Canvas.H, b.label)
        end
        if char == "tahur" then
            v:keypressed("g") -- Girar pasa a la G (D-031); la R recarga (Spec 003 tarea 4)
            v:skip()
            t.eq(run.duel.phase, "choose")
            t.eq(#v:buttons(), 2)
        end
    end
end

function S.test_clic_con_coordenadas_de_ventana()
    local v, run = open("chico", 5)
    local b = v:buttons()[1]
    t.eq(b.key, "space")
    local turn = run.duel.turn
    v:mousepressed(b.x * 2 + 3, b.y * 2 + 3, 1)
    t.truthy(run.duel.turn > turn, "el clic dispara")
    t.truthy(v:busy(), "la animación bloquea la entrada")
    t.eq(#v:buttons(), 0)
end

local function keys(list)
    local out = {}
    for _, b in ipairs(list) do out[#out + 1] = b.key end
    return table.concat(out, ",")
end

local function spend_all(cyl)
    for i = 1, cyl:size() do cyl:spend(i) end
end

-- Spec 003 R10.3: Disparar (Espacio), Girar (G) y Recargar (R) con "pierdes el turno".
function S.test_botones_disparar_girar_recargar()
    local v = open("chico", 3)
    local list = v:buttons()
    t.eq(keys(list), "space,g,r")
    t.truthy(list[3].label:find("pierdes el turno", 1, true), list[3].label)
    -- Spec 006 (D-064): en fila bajo los pistoleros, sobre las filas de balas y dentro del cartel.
    local L, prev = DuelView.L, nil
    local fig_bottom = L.player.fig.y + require("src.data.figures").H * require("src.data.figures").DUEL_SCALE
    for _, b in ipairs(list) do
        t.truthy(b.y >= fig_bottom and b.y + b.h <= L.player.rows.y, "el botón no pisa pistoleros ni filas: " .. b.label)
        t.truthy(b.x >= 12 and b.x + b.w <= 628, "dentro del cartel: " .. b.label)
        if prev then t.truthy(b.x >= prev.x + prev.w, "sin solaparse: " .. b.label) end
        prev = b
    end
end

-- R10.3 y R7.1: La Viuda no tiene botón de recarga voluntaria; R no hace nada.
function S.test_viuda_sin_recarga_voluntaria()
    local v, run = open("viuda", 3)
    t.eq(keys(v:buttons()), "space,g")
    local turn = run.duel.turn
    v:keypressed("r")
    t.eq(run.duel.turn, turn, "R no cambia nada")
    t.eq(run.duel.phase, "player")
end

-- R10.4: recarga obligatoria, solo el botón de recargar; La Viuda sigue su turno.
function S.test_recarga_obligatoria_solo_recargar()
    for _, char in ipairs({ "chico", "viuda" }) do
        local v, run = open(char, 3)
        spend_all(run.duel.player.cylinder)
        t.truthy(run.duel:must_reload(), char .. " debe recargar")
        local list = v:buttons()
        t.eq(keys(list), "r", char)
        local want = char == "viuda" and "sigue tu turno" or "pierdes el turno"
        t.truthy(list[1].label:find(want, 1, true), list[1].label)
    end
    t.eq(DuelView.FORCED_TEXT, "SIN BALAS: RECARGA")
end

-- Spec 012 R1.7: La Viuda con 1 bala viva muestra "ÚLTIMA BALA: RECARGA" (no "SIN BALAS: RECARGA").
-- La UI lee must_reload() y player_live_left(); no recalcula: el texto sale de Text.forced_headline.
function S.test_viuda_ultima_bala_cartel()
    local Text = require("src.ui.text")
    local Duel = require("src.rules.duel")
    local Characters = require("src.data.characters")
    -- Con 1 bala viva la recarga es obligatoria y el cartel debe ser el de "última bala".
    local v, run = open("viuda", 3)
    local cyl = run.duel.player.cylinder
    -- Dejar exactamente 1 bala viva.
    local left = cyl:live_count()
    for i = 1, cyl:size() do
        if left <= 1 then break end
        if cyl:spend(i) then left = left - 1 end
    end
    t.eq(cyl:live_count(), 1, "queda 1 bala viva")
    t.truthy(run.duel:must_reload())
    t.eq(run.duel:player_live_left(), 1)
    -- El cartel que elige la UI es ÚLTIMA BALA: RECARGA.
    t.eq(Text.forced_headline(run.duel:player_live_left()), Text.LAST_BULLET_HEADLINE)
    t.eq(Text.LAST_BULLET_HEADLINE, "ÚLTIMA BALA: RECARGA")
end

-- R10.7: fuera los textos de D-028.
function S.test_sin_textos_de_balas_que_no_se_gastan()
    for _, file in ipairs({ "src/ui/duel_view.lua", "src/ui/load_view.lua" }) do
        local src = love.filesystem.read(file)
        t.eq(src:find("Vuelta completa", 1, true), nil, file)
        t.eq(src:find("no se gastan", 1, true), nil, file)
    end
end

-- Spec 005, tarea 3.6 -------------------------------------------------------------------------
local Loadout = require("src.rules.loadout")
local Text = require("src.ui.text")

local CHICO = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" }

-- El Chico con CHICO y el puntero en el Rebote (recámara 4); sin condición del duelo.
local function rebote_state(seed)
    local run = Run.new("chico", seed)
    run.load = Loadout.new(run.bandolier, CHICO, 6)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    run.duel.player.cylinder.pointer = 4
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, seed)
    v:skip()
    return v, run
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

-- R2.1, R2.4, R2.5: con el Rebote disparado, "Ahora" (Plomo) da el total real y nombra el Rebote;
-- antes de dispararlo, "Luego" lleva la marca "+2".
function S.test_rebote_pendiente_en_panel()
    local v, run = rebote_state(7)
    local before = DuelView.panel_texts(v)
    t.truthy(before.now:find("^Rebote: "), before.now)
    t.eq(before.later, "Plomo +" .. require("src.data.bullets").rebote.next_bonus)
    v:keypressed("space")
    v:skip()
    local d = run.duel
    t.eq(d.phase, "player", "vuelve tu turno")
    t.eq(d.player.next_bonus, 2, "Rebote pendiente")
    t.eq(d.player.cylinder.pointer, 5)
    local text = DuelView.panel_texts(v).now
    t.eq(text, "Plomo: 4 de daño (2 +2 Rebote)")
    -- el número es el del disparo real
    local Preview = require("src.rules.preview")
    local copy = Preview.deep_copy(d.player)
    local target = Preview.deep_copy(d.rival)
    local Duel = require("src.rules.duel")
    t.eq(raw_damage(Duel.resolve_shot(copy, target, "plomo", 5, 0), "player"), 4)
end

-- R3.5: mientras se anima el intercambio, el panel sale del modelo animado y sin previsión.
function S.test_sin_prevision_durante_la_animacion()
    local v, run = rebote_state(7)
    v:keypressed("space")
    t.truthy(v:busy(), "animación en curso")
    local seen = false
    for _ = 1, 600 do
        if not v:busy() then break end
        if not v.anim.spinning.player and v.anim:view_pointer("player") == 5 then
            local texts = DuelView.panel_texts(v)
            t.eq(texts.now, "Plomo: " .. Text.bullet_desc("plomo"), "sin previsión durante la animación")
            seen = true
        end
        v:update(1 / 60)
    end
    t.truthy(seen, "se ha visto el Plomo actual durante la animación")
    t.truthy(not v:busy(), "la animación termina")
    t.eq(DuelView.panel_texts(v).now, "Plomo: 4 de daño (2 +2 Rebote)", "con la animación parada, la previsión")
    t.eq(run.duel.player.next_bonus, 2)
end

-- R2.10: cada opción de El Tahúr da la previsión de esa recámara (Rebote pendiente: +2).
function S.test_opciones_del_tahur_con_prevision()
    local run = Run.new("tahur", 3)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, 3)
    v:skip()
    run.duel.player.next_bonus = 2
    v:keypressed("g")
    v:skip()
    t.eq(run.duel.phase, "choose")
    local Preview = require("src.rules.preview")
    local texts = DuelView.panel_texts(v)
    for i, slot in ipairs(run.duel.spin_options) do
        local want = Text.shot_desc(Preview.current(run.duel, "player", slot), { target = "rival" })
        if want then t.eq(texts.options[i], want, "opción " .. i) end
    end
end

-- R2.9: la intención del rival con Rebote pendiente da su total real.
function S.test_intencion_con_prevision()
    local v, run = rebote_state(7)
    local d = run.duel
    d.rival.next_bonus = 2
    local Preview = require("src.rules.preview")
    local s = Preview.current(d, "rival")
    local text = DuelView.panel_texts(v).intent
    if s.bullet and Text.shot_desc(s, { target = "player", both_values = true }) then
        t.eq(text, Text.shot_desc(s, { target = "player", both_values = true }))
        if require("src.rules.bullets").consumes_bonus(s.bullet) then
            t.truthy(text:find("Rebote", 1, true), text)
        end
    end
end

-- R5.2: ningún color suelto en src/ui/ (todos salen de src/data/palette.lua).
function S.test_sin_colores_sueltos_en_ui()
    local files = love.filesystem.getDirectoryItems("src/ui")
    local n = 0
    for _, name in ipairs(files) do
        if name:match("%.lua$") then
            local file = "src/ui/" .. name
            local src = love.filesystem.read(file)
            t.truthy(src, file)
            t.eq(src:find("setColor%(%s*[%d%.]"), nil, file .. ": setColor con números")
            t.eq(src:find("clear%(%s*[%d%.]"), nil, file .. ": clear con números")
            t.eq(src:find("{%s*%d*%.%d+%s*,%s*%d*%.%d+%s*,"), nil, file .. ": tabla de color con decimales")
            n = n + 1
        end
    end
    t.truthy(n >= 10, "se han revisado los archivos de src/ui/ (" .. n .. ")")
end

-- R5.3: con la Trilladora, "Ahora" describe las 3 balas como un solo disparo; sin Luego/Después.
function S.test_ahora_de_la_trilladora_es_un_disparo()
    local run = Run.new("chico", "gatling", 3)
    run:close_and_spin()
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, {}, 3)
    v:skip()
    local d = run.duel
    t.eq(DuelView.volley_size(d), 3)
    local texts = DuelView.panel_texts(v)
    t.truthy(texts.now:find("^Un disparo de 3: .+ %+ .+ %+ .+$"), texts.now)
    t.eq(texts.later, nil)
    t.eq(texts.after, nil)
end

function S.test_ahora_del_revolver_sigue_igual()
    local v = open("chico", 3)
    t.eq(DuelView.volley_size(v.run.duel), 1)
    local texts = DuelView.panel_texts(v)
    t.truthy(not texts.now:find("^Un disparo"), texts.now)
    t.truthy(texts.later ~= nil)
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
