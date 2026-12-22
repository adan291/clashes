-- Racha, jefe y condición en pantalla (Spec 004, tarea 10: R1.3, R2.5, R3.3, R3.4). Modelos de
-- vista sin ventana: no se dibuja nada.
local t = require("tests.t")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local LoadView = require("src.ui.load_view")
local DuelView = require("src.ui.duel_view")
local Reward = require("src.ui.reward")
local Text = require("src.ui.text")
local Sprites = require("src.ui.sprites")
local Screens = require("src.ui.screens")
local Balance = require("src.data.run")
local Rivals = require("src.data.rivals")

local S = {}

-- Partida en la carga con el rival y la condición dados (estado de partida, no de reglas).
local function run_with(char, seed, opponent, streak)
    local run = Run.new(char or "chico", seed or 1)
    run.opponent = opponent
    run.rival_id = opponent.id
    run.streak = streak or 0
    return run
end

local function load_view(run)
    local v = setmetatable({}, { __index = LoadView })
    v:enter(run, 1)
    return v
end

local function duel_view(run)
    local events = run:close_and_spin()
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, 1)
    v:skip()
    return v
end

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen) last = screen end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

local function storm(id)
    return { id = id or "cuatrero", hp = Rivals[id or "cuatrero"].hp, boss = false, condition = "tormenta" }
end

-- Cada condición de los datos tiene nombre, frases e icono dibujable.
function S.test_cada_condicion_tiene_texto_e_icono()
    local grids = Sprites.grids()
    for _, id in ipairs(Balance.conditions) do
        t.truthy(Text.condition_name(id), id .. ": nombre")
        t.truthy(Text.condition_desc(id), id .. ": frase")
        t.truthy(Text.condition_short(id), id .. ": frase corta")
        local icon = Sprites.CONDITION_ICON[id]
        t.truthy(icon and grids["icon_" .. icon], id .. ": icono")
        local g = Sprites.parse(grids["icon_" .. icon].rows)
        t.eq(g.w, 9, id .. ": ancho del icono")
        t.eq(g.h, 9, id .. ": alto del icono")
    end
    t.eq(Text.condition_name(nil), nil)
end

-- R1.3: la racha se ve en la carga, en el duelo y en la recompensa.
function S.test_racha_en_carga_duelo_y_recompensa()
    t.eq(Text.streak(3), "Racha 3")
    local run = run_with("chico", 2, { id = "cuatrero", hp = 11, boss = false }, 3)
    local v = load_view(run)
    t.eq(v.banner, false, "sin jefe no hay cartel")
    t.eq(v:condition_info(), nil, "sin condición")
    duel_view(run)
    local info = DuelView.center_info(run)
    t.eq(info.head, "Duelo 4. Racha 3.")
    t.eq(info.condition, nil)

    -- recompensa real tras ganar el duelo 1 con el bot
    for seed = 1, 50 do
        local r = Run.new("chico", seed)
        Bot.load_and_spin(r)
        Bot.play_duel(r.duel)
        if r.duel.winner == "player" then
            r:finish_duel()
            Bot.pass_event(r)
            t.eq(Reward.streak_label(r), "Racha 1")
            t.truthy(Reward.next_rival_label(r):find(Rivals[r.next_rival_id].name, 1, true))
            return
        end
    end
    error("el bot no gana el duelo 1 en 50 semillas")
end

-- R2.5: "Siguiente rival" avisa del jefe en la recompensa.
function S.test_recompensa_avisa_del_jefe()
    local run = Run.new("chico", 1)
    run.next_opponent = { id = "coronel", hp = 15, boss = true, condition = "mediodia" }
    run.next_rival_id = "coronel"
    t.eq(Reward.next_rival_label(run), "Siguiente rival: El Coronel, jefe.")
    run.next_opponent = { id = "cuatrero", hp = 11, boss = false }
    run.next_rival_id = "cuatrero"
    t.eq(Reward.next_rival_label(run), "Siguiente rival: El Cuatrero.")
end

-- R2.5: cartel "JEFE" antes de la carga; la primera tecla solo lo quita, la segunda cierra.
function S.test_cartel_de_jefe()
    local run = run_with("chico", 1, { id = "coronel", hp = 15, boss = true, condition = "mediodia" }, 4)
    local v = load_view(run)
    t.eq(v.banner, true)
    local b = v:banner_lines()
    t.eq(b.title, "JEFE")
    t.eq(b.rival, "El Coronel")
    t.truthy(b.info:find("Duelo 5", 1, true) and b.info:find("Racha 4", 1, true) and b.info:find("15", 1, true), b.info)
    t.truthy(b.condition:find("Mediodía", 1, true), b.condition)
    t.truthy(b.condition:find("giros voluntarios", 1, true), b.condition)
    t.truthy(b.hint:find("Espacio", 1, true))
    local shown = capture(function() v:keypressed("space") end)
    t.eq(shown, nil, "la primera Espacio no cierra la carga")
    t.eq(v.banner, false)
    t.eq(run.phase, "load")
    shown = capture(function() v:keypressed("space") end)
    t.eq(shown, DuelView, "la segunda Espacio empieza el duelo")
    t.eq(run.phase, "duel")
end

-- El clic también quita el cartel sin tocar la carga.
function S.test_clic_quita_el_cartel()
    local run = run_with("chico", 1, { id = "juez", hp = 22, boss = true, condition = "emboscada" }, 9)
    local v = load_view(run)
    local function key()
        local out = {}
        for i, b in ipairs(v.load:bullets()) do out[i] = tostring(b) end
        return table.concat(out, ",")
    end
    local before = key()
    local x, y = LoadView.chamber_center(1)
    v:pointer_down(x, y)
    v:pointer_up(x, y)
    t.eq(v.banner, false)
    t.eq(key(), before, "el clic no vació la recámara")
end

-- R3.3: la condición se anuncia en la carga y se ve en la columna central del duelo.
function S.test_condicion_en_carga_y_duelo()
    for _, id in ipairs(Balance.conditions) do
        local run = run_with("chico", 3, { id = "cuatrero", hp = 11, boss = false, condition = id }, 1)
        local c = load_view(run):condition_info()
        t.eq(c.id, id)
        t.eq(c.name, Text.condition_name(id))
        t.eq(c.icon, Sprites.CONDITION_ICON[id])
        duel_view(run)
        local info = DuelView.center_info(run)
        t.eq(info.condition, Text.condition_name(id) .. ": " .. Text.condition_short(id) .. ".")
        t.eq(info.icon, Sprites.CONDITION_ICON[id])
    end
end

-- R3.4: con Tormenta la intención mostrada es "?", en el duelo y en la recarga, sin cambiar reglas.
function S.test_tormenta_oculta_la_intencion()
    local run = run_with("chico", 4, storm(), 1)
    local v = duel_view(run)
    local d = run.duel
    local real = d:visible("rival")
    t.truthy(#real >= 1)
    local shown = DuelView.shown_rival(d, real)
    t.eq(#shown, 1)
    t.eq(shown[1].intent, "hidden")
    t.eq(shown[1].slot, nil, "no se ve ninguna recámara del rival")
    t.eq(shown[1].bullet, nil)
    t.eq(#d:visible("rival"), #real, "las reglas siguen devolviendo la intención")
    -- en la recarga (panel del rival)
    local lv = setmetatable({}, { __index = LoadView })
    lv:enter(run, 1, { load = d:player_reload_start(), on_close = function() end })
    local line = lv:rival_lines()[2]
    t.truthy(line:find("Intención: ?", 1, true), line)
    t.truthy(line:find("Tormenta", 1, true), line)
    t.eq(lv.banner, false, "la recarga no saca cartel")
    local _ = v
    -- sin tormenta la lista no cambia
    local run2 = run_with("chico", 4, { id = "cuatrero", hp = 11, boss = false }, 1)
    duel_view(run2)
    local list = run2.duel:visible("rival")
    t.eq(DuelView.shown_rival(run2.duel, list), list)
end

-- La Emboscada tiene su línea en el registro.
function S.test_linea_de_emboscada()
    local lines = Text.describe({
        { type = "spent", who = "player", slot = 3, bullet = "plomo", ambush = true },
        { type = "spent", who = "rival", slot = 5, bullet = "plata", ambush = true },
    }, { player = "El Chico", rival = "El Juez" })
    t.eq(lines[1], "Emboscada: tu recámara 3 (Plomo) empieza gastada.")
    t.eq(lines[2], "Emboscada: El Juez empieza con la recámara 5 gastada.")
    -- un duelo real con Emboscada empieza con esas dos líneas en el registro de la pantalla
    local run = run_with("chico", 5, { id = "juez", hp = 22, boss = true, condition = "emboscada" }, 9)
    local v = duel_view(run)
    local n = 0
    for _, l in ipairs(v.log) do
        if l:find("^Emboscada:") then n = n + 1 end
    end
    t.eq(n, 2, "dos líneas de Emboscada")
end

return S
