-- Salir sin perder la partida (Spec 008 tarea 3, R2): Esc pide confirmación en partida y en la
-- calle, vuelve atrás en los menús, y abandonar antes del primer duelo no gasta el desafío.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local Confirm = require("src.ui.confirm")
local Abandon = require("src.ui.abandon")
local Run = require("src.rules.run")
local Save = require("src.save")
local Select = require("src.ui.select")
local DuelView = require("src.ui.duel_view")
local LoadView = require("src.ui.load_view")
local EventView = require("src.ui.event_view")
local Reward = require("src.ui.reward")
local Street = require("src.ui.street_view")
local Polvorin = require("src.ui.polvorin_view")
local Horca = require("src.ui.horca_view")

local S = {}

local TMP = "test_salir_tmp.txt"

local function with_tmp(f)
    love.filesystem.remove(TMP)
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    while Screens.top() do Screens.pop() end
    Confirm.close()
    if not ok then error(err, 0) end
end

-- Sustituye Screens.reset y devuelve a qué pantalla y con qué argumentos se cambió.
local function capture_reset(f)
    local original = Screens.reset
    local last
    Screens.reset = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.reset = original
    if not ok then error(err, 0) end
    return last
end

-- Una pantalla de partida con el `escape` real de su módulo.
local function game_screen(mod, mode)
    local run = Run.new("chico", "revolver", 3, mode)
    return { run = run, seed = 7, escape = mod.escape }, run
end

function S.test_esc_en_cada_pantalla_de_partida_pide_confirmacion_y_no_cierra()
    with_tmp(function()
        for _, mod in ipairs({ LoadView, DuelView, EventView, Reward }) do
            local v = game_screen(mod)
            Screens.push(v)
            Screens.keypressed("escape")
            t.eq(Confirm.active(), true)
            t.eq(Confirm.text(), "¿Abandonar la partida?")
            t.eq(Confirm.selected(), "no", "queda marcado No")
            t.eq(Screens.top(), v, "la pantalla sigue ahí")
            Screens.keypressed("escape") -- Esc con la confirmación abierta = No
            t.eq(Confirm.active(), false)
            t.eq(Screens.top(), v, "No no cambia nada")
            Screens.pop()
        end
    end)
end

function S.test_la_confirmacion_bloquea_la_pantalla_de_debajo()
    with_tmp(function()
        local pressed, updated = 0, 0
        local v, run = game_screen(DuelView)
        v.keypressed = function() pressed = pressed + 1 end
        v.update = function() updated = updated + 1 end
        v.run = run
        Screens.push(v)
        Screens.keypressed("escape")
        Screens.keypressed("space")
        Screens.update(0.1)
        t.eq(pressed, 0, "la tecla no llega a la pantalla")
        t.eq(updated, 0, "la pantalla se detiene")
        Screens.keypressed("n")
        Screens.update(0.1)
        t.eq(updated, 1)
    end)
end

function S.test_si_abandona_y_vuelve_al_polvorin_sin_guardar_nada()
    with_tmp(function()
        local v = game_screen(DuelView)
        Screens.push(v)
        Screens.keypressed("escape")
        local go = capture_reset(function() Screens.keypressed("s") end)
        t.eq(go.screen, Polvorin)
        t.eq(go.args[1], 8)
        t.eq(Confirm.active(), false)
        t.eq(Save.load_progress().daily.date, nil)
    end)
end

function S.test_sin_tecla_de_si_intro_acepta_la_marca_y_por_defecto_es_no()
    with_tmp(function()
        local v = game_screen(DuelView)
        Screens.push(v)
        Screens.keypressed("escape")
        local go = capture_reset(function() Screens.keypressed("return") end)
        t.eq(go, nil, "Intro con No marcado no abandona")
        Screens.keypressed("escape")
        Screens.keypressed("left")
        t.eq(Confirm.selected(), "yes")
        go = capture_reset(function() Screens.keypressed("return") end)
        t.eq(go.screen, Polvorin)
    end)
end

function S.test_abandonar_una_racha_pvp_vuelve_a_la_horca()
    local run = { mode = "pvp", streak = 0 }
    local screen = Abandon.destination(run, 4)
    t.eq(screen, Horca)
    t.eq((Abandon.destination({ mode = "daily" }, 4)), Polvorin)
end

function S.test_esc_en_la_calle_pregunta_salir_del_juego()
    with_tmp(function()
        local street = setmetatable({}, { __index = Street })
        Screens.push(street)
        Screens.keypressed("escape")
        t.eq(Confirm.active(), true)
        t.eq(Confirm.text(), "¿Salir del juego?")
        Screens.keypressed("escape")
        t.eq(Confirm.active(), false)
        t.eq(Screens.top(), street)
    end)
end

function S.test_esc_en_un_menu_vuelve_a_la_pantalla_anterior()
    with_tmp(function()
        local backs = 0
        Screens.push({ back = function() backs = backs + 1 end })
        Screens.keypressed("escape")
        t.eq(backs, 1)
        t.eq(Confirm.active(), false)
        -- mientras se escribe, Esc es de la pantalla (cancela la edición), no vuelve atrás
        local keys = {}
        Screens.pop()
        Screens.push({ captures_text = function() return true end, back = function() backs = backs + 1 end,
            keypressed = function(_, k) keys[#keys + 1] = k end })
        Screens.keypressed("escape")
        t.eq(backs, 1)
        t.eq(keys[1], "escape")
    end)
end

function S.test_abandonar_antes_del_primer_duelo_no_gasta_el_desafio()
    with_tmp(function()
        local sel = setmetatable({}, { __index = Select })
        sel:enter(1, nil, "daily", { date = { 2026, 3, 4 } })
        local original = Screens.switch
        local run
        Screens.switch = function(_, r) run = r end
        sel:keypressed("return")
        Screens.switch = original
        t.eq(run.mode, "daily")
        -- el jugador abandona en la carga
        Screens.push({ run = run, seed = 1, escape = LoadView.escape })
        Screens.keypressed("escape")
        capture_reset(function() Screens.keypressed("s") end)
        t.eq(Save.load_progress().daily.date, nil, "no hay intento gastado")
        sel = setmetatable({}, { __index = Select })
        sel:enter(1, nil, "daily", { date = { 2026, 3, 4 } })
        t.eq(sel.daily_open, true, "el desafío sigue disponible")
    end)
end

-- Spec 008 R7 (segunda auditoría) ------------------------------------------------------------

local Music = require("src.ui.music")
local Sfx = require("src.ui.sfx")
local Final = require("src.ui.final")
local Bot = require("src.rules.bot")
local Options = require("src.data.options")

-- Música simulada y preferencias en un archivo temporal (como tests/test_music.lua).
local function with_music(f)
    local PREFS = "test_salir_prefs_tmp.txt"
    love.filesystem.remove(PREFS)
    Save.set_prefs_file(PREFS)
    Music.reset()
    Music.start(function()
        local s = {}
        function s:setVolume() end
        function s:setLooping() end
        function s:play() end
        function s:stop() end
        function s:isPlaying() return false end
        return s
    end)
    local ok, err = pcall(f)
    Music.reset()
    Save.set_prefs_file()
    love.filesystem.remove(PREFS)
    if not ok then error(err, 0) end
end

-- N1: la entrada real (love.keypressed de main.lua) da la N y la M al diálogo, no a la música.
function S.test_n_y_m_con_el_dialogo_abierto_no_silencian_y_n_es_no()
    with_tmp(function()
        with_music(function()
            local v = game_screen(DuelView)
            Screens.push(v)
            love.keypressed("escape")
            t.eq(Confirm.active(), true)
            love.keypressed("m")
            t.eq(Music.muted, false, "M no silencia la música con el diálogo abierto")
            t.eq(Confirm.active(), true, "M no cierra el diálogo")
            love.keypressed("n")
            t.eq(Sfx.muted, false, "N no silencia los efectos con el diálogo abierto")
            t.eq(Confirm.active(), false, "N responde No")
            t.eq(Screens.top(), v)
            -- sin diálogo, M y N siguen silenciando
            love.keypressed("n")
            t.eq(Sfx.muted, true)
            love.keypressed("m")
            t.eq(Music.muted, true)
        end)
    end)
end

-- Un desafío del día recién empezado desde la selección (mismo camino que el jugador).
local function start_daily()
    local sel = setmetatable({}, { __index = Select })
    sel:enter(1, nil, "daily", { date = { 2026, 3, 4 } })
    local original = Screens.switch
    local run
    Screens.switch = function(_, r) run = r end
    sel:keypressed("return")
    Screens.switch = original
    return run
end

local function daily_open()
    local sel = setmetatable({}, { __index = Select })
    sel:enter(1, nil, "daily", { date = { 2026, 3, 4 } })
    return sel.daily_open
end

-- N2 (R2.3, D-092): en la carga no hay aviso; tras cerrarla, el intento cuenta y el diálogo lo dice.
function S.test_el_desafio_se_gasta_al_cerrar_la_primera_carga()
    with_tmp(function()
        local run = start_daily()
        Screens.push({ run = run, seed = 1, escape = LoadView.escape })
        Screens.keypressed("escape")
        t.eq(Confirm.note(), nil, "en la primera carga no avisa: aún no cuenta")
        Screens.keypressed("n")
        Screens.pop()
        local lv = setmetatable({}, { __index = LoadView })
        lv:enter(run, 1)
        local original = Screens.switch
        Screens.switch = function() end
        lv:close()
        Screens.switch = original
        t.eq(run.phase, "duel")
        t.eq(Save.load_progress().daily.done, 0, "cerrar la primera carga gasta el intento")
        t.eq(daily_open(), false)
    end)
end

function S.test_terminar_el_duelo_1_y_abandonar_gasta_el_desafio()
    with_tmp(function()
        local run = start_daily()
        local lv = setmetatable({}, { __index = LoadView })
        lv:enter(run, 1)
        local original = Screens.switch
        Screens.switch = function() end
        lv:close()
        Screens.switch = original
        Bot.play_duel(run.duel)
        t.eq(run.duel:is_over(), true)
        -- en el resultado del duelo 1, antes de Continuar: Esc y Sí
        Screens.push({ run = run, seed = 1, escape = DuelView.escape })
        love.keypressed("escape")
        t.eq(Confirm.note(), Abandon.DAILY_NOTE, "el diálogo avisa de que el intento ya cuenta")
        local go = capture_reset(function() love.keypressed("s") end)
        t.eq(go.screen, Polvorin)
        t.eq(daily_open(), false, "no se puede repetir el desafío")
    end)
end

function S.test_aviso_del_desafio_solo_en_el_desafio_y_tras_la_primera_carga()
    local pve = Run.new("chico", "revolver", 3)
    t.eq(Abandon.daily_spent(pve), false)
    local d = Run.new("chico", "revolver", 3, "daily")
    t.eq(Abandon.daily_spent(d), false, "carga del duelo 1")
    d:close_and_spin()
    t.eq(Abandon.daily_spent(d), true, "duelo 1")
    d.phase, d.streak = "load", 1
    t.eq(Abandon.daily_spent(d), true, "carga del duelo 2")
end

-- M-a: el final no promete salir con Esc.
function S.test_el_final_describe_lo_que_hace_esc()
    t.eq(Final.ESC_LINE:find("salir", 1, true), nil, Final.ESC_LINE)
    t.truthy(Final.ESC_LINE:find("Esc", 1, true))
end

-- M-b: en La Horca, Esc con racha PvP en curso pregunta con el diálogo Sí/No.
function S.test_esc_en_la_horca_con_racha_pvp_usa_el_dialogo()
    with_tmp(function()
        local h = setmetatable({}, { __index = Horca })
        Screens.push(h, 5, { mode = "pvp", streak = 2 })
        Screens.keypressed("escape")
        t.eq(Confirm.active(), true)
        t.eq(Confirm.text(), Abandon.TEXT)
        Screens.keypressed("n")
        t.eq(Confirm.active(), false)
        t.eq(Screens.top(), h, "No deja la racha como estaba")
        Screens.keypressed("escape")
        local original = Screens.switch
        local to
        Screens.switch = function(screen) to = screen end
        Screens.keypressed("s")
        Screens.switch = original
        t.eq(to, Street)
        t.eq(Save.load_progress().pvp_best, 2, "se guarda la mejor racha PvP")
        -- sin racha, Esc vuelve a la calle sin preguntar
        Screens.pop()
        local h2 = setmetatable({}, { __index = Horca })
        Screens.push(h2, 5)
        Screens.switch = function(screen) to = screen end
        to = nil
        Screens.keypressed("escape")
        Screens.switch = original
        t.eq(Confirm.active(), false)
        t.eq(to, Street)
    end)
end

-- M-g: la recompensa PvP dice que lo siguiente es La Horca.
function S.test_la_recompensa_pvp_tiene_texto_propio()
    t.truthy(Reward.info_text({ mode = "pvp" }):find("La Horca", 1, true))
    t.eq(Reward.info_text({}):find("La Horca", 1, true), nil)
end

-- M-h: la lista de teclas de Opciones está al día.
function S.test_la_lista_de_teclas_esta_al_dia()
    local by = {}
    for _, k in ipairs(Options.keys) do by[k[1] .. "|" .. k[2]] = k[3] end
    t.eq(by["Duelo|G / R"], "girar / recargar")
    t.eq(by["Duelo|Espacio / D / F"], "caño izquierdo / derecho / ambos")
    t.eq(by["Siempre|Esc"], "abandonar o volver")
end

return S
