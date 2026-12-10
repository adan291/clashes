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

return S
