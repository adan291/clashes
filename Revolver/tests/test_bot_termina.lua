-- Spec 015 R3: el duelo del bot siempre termina y la simulación da la misma salida.
local t = require("tests.t")
local Bot = require("src.rules.bot")
local Sim = require("src.rules.sim")
local Run = require("src.rules.run")
local Bandolier = require("src.rules.bandolier")
local S = {}

local function carga_6_whisky()
    local run = Run.new("chico", "revolver", 3, "practice", { rival = "capitan" })
    local b = run.bandolier -- 4 Plomo y 1 Fogueo: queda con 4 Plomo y 6 Whisky (tope 10)
    for i = 1, b:size() do if b:list()[i] == "fogueo" then b:replace(i, "whisky") end end
    while not b:is_full() do b:add("whisky") end
    t.eq(b:count("whisky"), 6, "cartuchera de la prueba")
    return run
end

-- R3.1: caso de la Spec 014, tarea 13. Con el Whisky valorado por encima de todo, el bot cargaba
-- 6 Whisky contra El Capitán del Riel y nadie ganaba (corte de seguridad de bot.lua).
function S.test_bot_no_carga_seis_whisky_y_el_duelo_termina()
    local values = { whisky = 10 }
    Bot.with_values(values, function()
        local run = carga_6_whisky()
        Bot.load_and_spin(run)
        local plomo = 0
        for slot = 1, #run.bullets do if run.bullets[slot] == "plomo" then plomo = plomo + 1 end end
        -- Con la valoración situacional (Spec 018 R5) un segundo Whisky cura sobre lo que falta tras el primero,
        -- así que el bot carga menos Whisky todavía: basta que cambie alguno por una bala que hace daño.
        t.truthy(plomo >= 1, "cambia el Whisky de menor valor por la bala de más daño")
        local ok, err = pcall(Bot.play_duel, run.duel)
        t.truthy(ok, "el duelo termina: " .. tostring(err))
        t.truthy(run.duel:is_over(), "duelo acabado")
    end)
end

-- R3.2 (c): el corte de seguridad sigue siendo un error y dice dónde pasó.
function S.test_corte_de_seguridad_dice_personaje_arma_rival_semilla_y_carga()
    local run = Run.new("chico", "revolver", 3, "practice", { rival = "capitan" })
    run:close_and_spin() -- carga inicial de El Chico, con Plomo
    -- Duelo que nunca acaba: el rival pasa turno sin hacer nada.
    local stuck = { phase = "rival", player = run.duel.player,
        is_over = function() return false end, rival_turn = function() return {} end }
    local ok, err = pcall(Bot.play_duel, stuck, nil,
        { character = "chico", weapon = "revolver", rival = "capitan", seed = 3 })
    t.eq(ok, false, "sigue siendo un error")
    for _, part in ipairs({ "no termina", "chico", "revolver", "capitan", "semilla 3", "plomo" }) do
        t.truthy(tostring(err):find(part, 1, true), "el mensaje dice " .. part .. ": " .. tostring(err))
    end
end

-- R3.2 (b): dos ejecuciones de run_bullets dan la misma salida. La segunda recorre una copia de
-- Bot.VALUE construida en otro orden y con otro tamaño de tabla (claves de relleno que luego se
-- quitan): con pairs el factor de cada bala dependía de ese orden interno y la salida cambiaba.
function S.test_run_bullets_da_la_misma_salida_dos_veces()
    local a = Sim.format_bullets(Sim.run_bullets(20), 20)
    local original = Bot.VALUE
    local keys = {}
    for bullet in pairs(original) do keys[#keys + 1] = bullet end
    table.sort(keys, function(x, y) return x > y end)
    local copy = {}
    for i = 1, 64 do copy["relleno" .. i] = 0 end
    for _, bullet in ipairs(keys) do copy[bullet] = original[bullet] end
    for i = 1, 64 do copy["relleno" .. i] = nil end
    Bot.VALUE = copy
    local ok, out = pcall(function() return Sim.format_bullets(Sim.run_bullets(20), 20) end)
    Bot.VALUE = original
    if not ok then error(out, 0) end
    t.eq(a, out, "misma salida")
end

-- Spec 018 (revisión): Al azar con la semilla 538 y la Recortada (El Tahúr contra Juana, los dos con
-- Plomo y Esquiva) es un empate sin final. La simulación lo cuenta y avisa; no aborta la corrida.
function S.test_run_azar_cuenta_el_empate_sin_final_y_sigue()
    local report = Sim.run_azar(538, { "shotgun" })
    t.eq(report[1].duels, 538, "juega las 538 partidas")
    t.truthy(report[1].stalled >= 1, "cuenta el duelo sin final de la semilla 538")
    t.truthy(Sim.format_azar(report):find("sin final", 1, true), "el informe lo avisa")
end
local function cuenta(load, id)
    local n = 0
    for slot = 1, #load do if load[slot] == id then n = n + 1 end end
    return n
end

-- R3.2 (a): una carga cuya única bala ofensiva hace mecha (Dinamita) o quemadura (Fuego) ya vale.
function S.test_carga_con_solo_mecha_o_quemadura_no_se_cambia()
    for _, id in ipairs({ "dinamita", "fuego" }) do
        Bot.with_values({ whisky = 10, [id] = 5, plomo = 1 }, function()
            local b = Bandolier.new({ "whisky", "whisky", "whisky", "whisky", "whisky", id, "plomo" }, 10)
            local load = Bot.load(b, "chico", 6)
            t.eq(cuenta(load, id), 1, id .. " sigue cargada")
            t.eq(cuenta(load, "plomo"), 0, "con " .. id .. " no entra el Plomo")
            t.eq(cuenta(load, "whisky"), 5, "con " .. id .. " siguen los 5 Whisky")
        end)
    end
end

-- R3.2 (a): sin ninguna bala de daño, mecha o quemadura en la cartuchera, la carga queda igual.
function S.test_carga_sin_balas_ofensivas_queda_igual()
    Bot.with_values({ whisky = 10, esquiva = 5, fogueo = 1 }, function()
        local b = Bandolier.new({ "whisky", "whisky", "whisky", "esquiva", "esquiva", "esquiva",
            "fogueo", "fogueo" }, 10)
        local load = Bot.load(b, "chico", 6)
        t.eq(cuenta(load, "whisky"), 3, "3 Whisky")
        t.eq(cuenta(load, "esquiva"), 3, "3 Esquiva")
        t.eq(cuenta(load, "fogueo"), 0, "el Fogueo no entra")
    end)
end

return S
