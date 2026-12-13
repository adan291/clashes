-- El Polvorín (Spec 007 R3.1) y la selección por modo: zonas con teclas 1 a 5 y clic, cada una
-- lleva a su modo; el desafío del día no deja elegir nada; la práctica elige rival. Sin ventana.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local Polvorin = require("src.ui.polvorin_view")
local Select = require("src.ui.select")
local Street = require("src.ui.street_view")
local LoadView = require("src.ui.load_view")
local Final = require("src.ui.final")
local Daily = require("src.rules.daily")
local Run = require("src.rules.run")
local Rivals = require("src.data.rivals")

local S = {}

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

local function open()
    local v = setmetatable({}, { __index = Polvorin })
    v:enter(7)
    return v
end

local function select_in(mode, opts)
    local v = setmetatable({}, { __index = Select })
    v:enter(7, nil, mode, opts)
    return v
end

function S.test_seis_zonas_en_orden_dentro_del_lienzo_y_sin_solaparse()
    local ids = { "barra", "ruleta", "piano", "tablon", "mesa", "pared" }
    t.eq(#Polvorin.ZONES, 6)
    for i, z in ipairs(Polvorin.ZONES) do
        t.eq(z.id, ids[i]); t.eq(z.key, tostring(i))
        local r = z.rect
        t.truthy(r.x >= 0 and r.y >= 18 and r.x + r.w <= 640 and r.y + r.h <= Polvorin.CAPTION.y, z.id .. " dentro")
        for j = i + 1, #Polvorin.ZONES do
            local o = Polvorin.ZONES[j].rect
            t.truthy(r.x + r.w <= o.x or o.x + o.w <= r.x or r.y + r.h <= o.y or o.y + o.h <= r.y,
                z.id .. " y " .. Polvorin.ZONES[j].id .. " sin solaparse")
        end
    end
end

function S.test_teclas_de_modo_abren_la_seleccion_en_su_modo()
    for key, mode in pairs({ ["1"] = "camino", ["2"] = "pve", ["4"] = "daily", ["5"] = "practice" }) do
        local go = capture(function() open():keypressed(key) end)
        t.eq(go and go.screen, Select, "tecla " .. key)
        t.eq(go.args[1], 7, "lleva la semilla")
        t.eq(go.args[3], mode)
    end
end

-- El piano (3) y la pared (6) abren su pantalla: tests/test_numeros.lua (tarea 6).
function S.test_rotulo_describe_la_zona_marcada()
    local v = open()
    v:keypressed("right"); v:keypressed("right")
    local text, warn = v:caption()
    t.eq(warn, false)
    t.truthy(text:find("Piano", 1, true), text)
end

function S.test_raton_flechas_intro_y_retroceso()
    local v = open()
    local mesa = Polvorin.ZONES[5].rect
    v:mousemoved((mesa.x + 5) * 2, (mesa.y + 5) * 2)
    t.eq(v.sel, 5)
    local go = capture(function() v:mousepressed((mesa.x + 5) * 2, (mesa.y + 5) * 2, 1) end)
    t.eq(go.args[3], "practice")
    t.eq(capture(function() v:mousepressed(2, 2, 1) end), nil, "fuera de las zonas no hace nada")
    v:keypressed("right") -- de la mesa (5) a la pared (6) y vuelta a la barra (1)
    v:keypressed("right")
    t.eq(v.sel, 1)
    v:keypressed("left")
    t.eq(v.sel, 6)
    go = capture(function() v:keypressed("left"); v:keypressed("return") end)
    t.eq(go.args[3], "practice")
    go = capture(function() v:keypressed("backspace") end)
    t.eq(go.screen, Street)
    t.eq(capture(function() v:keypressed("9") end), nil)
end

function S.test_la_puerta_del_polvorin_lleva_dentro()
    local v = setmetatable({}, { __index = Street })
    v:enter(7)
    v:keypressed("return")
    local go = capture(function() v:skip() end)
    t.eq(go and go.screen, Polvorin)
    t.eq(go.args[1], 7)
end

function S.test_seleccion_pve_y_pvp_crean_la_partida_en_su_modo()
    for _, mode in ipairs({ "pve", "pvp" }) do
        local go = capture(function() select_in(mode):keypressed("1") end)
        t.eq(go.screen, LoadView)
        t.eq(go.args[1].mode, mode)
        t.eq(go.args[1].character.id, "chico")
    end
    t.eq(pcall(select_in, "torneo"), false, "modo desconocido")
end

function S.test_practica_elige_rival_y_empieza_contra_el()
    local v = select_in("practice")
    t.eq(v:rival_id(), Rivals.order[1])
    v:keypressed("right"); v:keypressed("right")
    t.eq(v:rival_id(), Rivals.order[3])
    v:keypressed("left"); v:keypressed("left"); v:keypressed("left")
    t.eq(v:rival_id(), Rivals.order[#Rivals.order], "da la vuelta")
    v:mousepressed((Select.RIVAL_NEXT.x + 2) * 2, (Select.RIVAL_NEXT.y + 2) * 2, 1)
    t.eq(v:rival_id(), Rivals.order[1])
    local go = capture(function() v:keypressed("2") end)
    local run = go.args[1]
    t.eq(run.mode, "practice")
    t.eq(run.character.id, "tahur")
    t.eq(run.rival_id, Rivals.order[1])
end

function S.test_desafio_del_dia_no_deja_elegir_y_empieza_el_reto_de_la_fecha()
    -- Empezar gasta el intento del día en el guardado (tarea 6): archivo temporal.
    local Save = require("src.save")
    local TMP = "test_polvorin_tmp.txt"
    love.filesystem.remove(TMP)
    Save.set_file(TMP)
    local ok, err = pcall(S.daily_body)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

function S.daily_body()
    local date = { 2026, 12, 10 }
    local v = select_in("daily", { date = date })
    local d = Daily.from_date(2026, 12, 10)
    t.eq(v.daily.seed, d.seed)
    for _, key in ipairs({ "1", "2", "q", "e", "a", "left" }) do
        t.eq(capture(function() v:keypressed(key) end), nil, "tecla " .. key .. " no hace nada")
    end
    local go = capture(function() v:keypressed("return") end)
    t.eq(go.screen, LoadView)
    local run = go.args[1]
    t.eq(run.mode, "daily")
    t.eq(run.character.id, d.character)
    t.eq(run.weapon_id, d.weapon)
    local same = Run.new(d.character, d.weapon, d.seed, "daily")
    t.truthy(run.rival_id ~= nil)
    t.eq(run.rival_id, same.rival_id, "mismo reto que las reglas")
    t.eq(run.opponent.condition, d.condition, "el duelo 1 trae la condición del día")
    local l1, l2 = Select.daily_lines(d)
    t.truthy(l1:find("10/12/2026", 1, true), l1)
    t.truthy(#l2 > 10)
end

function S.test_retroceso_vuelve_al_polvorin_o_a_la_calle_en_pvp()
    for mode, screen in pairs({ pve = Polvorin, practice = Polvorin, daily = Polvorin, pvp = Street }) do
        local go = capture(function() select_in(mode, { date = { 2026, 1, 1 } }):keypressed("backspace") end)
        t.eq(go and go.screen, screen, mode)
    end
end

function S.test_final_segun_el_modo()
    local function over(mode, extra, result)
        local run = Run.new("chico", "revolver", 3, mode, extra)
        run.phase, run.result, run.hp = "over", result or "lost", 0
        local f = setmetatable({}, { __index = Final })
        f.run, f.seed = run, 10
        return f
    end
    local f = over("practice", { rival = "forastero" }, "won")
    t.eq((f:summary()), "HAS GANADO")
    local go = capture(function() f:keypressed("space") end)
    t.eq(go.screen, Select); t.eq(go.args[3], "practice")
    f = over("daily")
    t.eq(capture(function() f:keypressed("space") end).screen, Polvorin)
    f = over("pve")
    go = capture(function() f:keypressed("space") end)
    t.eq(go.screen, Select); t.eq(go.args[3], nil)
end

return S
