-- Flujo entre pantallas: selección, carga, duelo, recompensa, carga, final y otra partida. Sin
-- ventana: se sustituye Screens.switch para anotar a qué pantalla se pasa, y no se dibuja nada.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local Select = require("src.ui.select")
local Reward = require("src.ui.reward")
local Final = require("src.ui.final")
local DuelView = require("src.ui.duel_view")
local LoadView = require("src.ui.load_view")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local S = {}

-- Ejecuta f con Screens.switch anotando las llamadas; devuelve la última { screen, args }.
local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

-- Partida en la que el jugador gana el duelo 1 (el bot juega); devuelve la partida en recompensa.
local function run_in_reward(char)
    for seed = 1, 300 do
        local run = Run.new(char, seed)
        run:close_and_spin()
        Bot.play_duel(run.duel)
        if run.duel.winner == "player" then
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            return run, seed
        end
    end
    error("no hay semilla con victoria en el duelo 1")
end

-- Tarea 13: la barra de la recompensa va de la salud con que acabó el duelo a la salud tras
-- curar, y el "+N" es la curación que aplicó la regla (con tope en el máximo).
function S.test_curacion_mostrada_sale_de_la_partida()
    local Balance = require("src.data.run")
    for seed = 1, 300 do
        local run = Run.new("chico", seed)
        run:close_and_spin()
        Bot.play_duel(run.duel)
        if run.duel.winner == "player" then
            local ended = math.max(run.duel.player.hp, 0)
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            local h = Reward.heal_info(run)
            t.eq(h.before, ended, "empieza en la salud del final del duelo")
            t.eq(h.after, run.hp, "acaba en la salud de la partida")
            t.eq(h.gain, math.min(Balance.heal_between_duels, run.character.hp - ended))
            t.eq(Reward.heal_shown(h, 0), h.before)
            t.eq(Reward.heal_shown(h, Reward.HEAL_DELAY + Reward.HEAL_TIME), h.after)
            if h.gain > 0 then t.eq(Reward.heal_label(h), "+" .. h.gain) end
        end
    end
    t.eq(Reward.heal_label({ before = 20, after = 20, gain = 0, max = 20 }), "+0, salud al máximo")
end

-- R7.5: los 4 personajes, cada uno con su tecla 1-4.
function S.test_seleccion_ofrece_los_cuatro_personajes_y_pasa_a_la_carga()
    Select:enter(7)
    local cards = Select:cards()
    local ids = { "chico", "tahur", "viuda", "juana" } -- D-074: El Predicador bloqueado
    t.eq(#cards, 4)
    for i, id in ipairs(ids) do
        t.eq(cards[i].id, id)
        t.truthy(Characters[id].trait_text ~= nil, "regla propia de " .. id)
        local go = capture(function() Select:keypressed(tostring(i)) end)
        t.eq(go.screen, LoadView)
        local run, seed = go.args[1], go.args[2]
        t.eq(run.character.id, id)
        t.eq(seed, 7)
        t.eq(run.phase, "load", "la carga la hace el jugador")
    end
end

function S.test_seleccion_con_raton_y_tecla_no_valida()
    Select:enter(3)
    -- Tarjetas en el lienzo de 640x360, sin solaparse; el ratón llega en coordenadas de ventana (x2).
    local cards = Select:cards()
    for i, c in ipairs(cards) do
        t.truthy(c.x >= 0 and c.y >= 0 and c.x + c.w <= 640 and c.y + c.h <= Select.HINT_Y, "tarjeta dentro del lienzo")
        for j = i + 1, #cards do
            local o = cards[j]
            t.truthy(c.x + c.w <= o.x or o.x + o.w <= c.x or c.y + c.h <= o.y or o.y + o.h <= c.y,
                "tarjetas " .. i .. " y " .. j .. " sin solaparse")
        end
        local go = capture(function() Select:mousepressed((c.x + c.w - 5) * 2, (c.y + c.h - 5) * 2, 1) end)
        t.eq(go.args[1].character.id, c.id)
    end
    local c = cards[1]
    t.eq(capture(function() Select:keypressed("9") end), nil)
    t.eq(capture(function() Select:keypressed("5") end), nil)
    t.eq(capture(function() Select:mousepressed(5, 5, 1) end), nil)
    t.eq(capture(function() Select:mousepressed((c.x + 10) * 2, (c.y + 10) * 2, 2) end), nil)
end

function S.test_resumen_de_la_cartuchera_en_la_seleccion()
    local s = Select.bandolier_summary(Characters.tahur.bandolier)
    local total = 0
    for _, e in ipairs(s) do total = total + e.n end
    t.eq(total, #Characters.tahur.bandolier)
    t.eq(s[1].id, "plomo")
    t.eq(s[1].n, 3)
end

function S.test_linea_de_partida_en_la_seleccion()
    local line = Select.run_line()
    local Rivals = require("src.data.rivals")
    local Balance = require("src.data.run")
    t.truthy(line:find("Jefe cada " .. Rivals.bosses.every .. " duelos", 1, true), "jefe de los datos")
    t.truthy(line:find("+" .. Balance.heal_between_duels, 1, true), "curación de los datos")
end

-- Spec 004 R2.2: tras un jefe la recompensa ofrece 4; las 4 tarjetas caben y no se pisan.
function S.test_recompensa_de_jefe_con_4_tarjetas()
    local run, seed = run_in_reward("chico")
    run.reward = { "rebote", "doble", "fuego", "plata" } -- ofertas como tras un jefe
    Reward:enter(run, seed)
    local cards = {}
    for _, tg in ipairs(Reward:targets()) do
        if tg.kind == "bullet" then cards[#cards + 1] = tg end
    end
    t.eq(#cards, 4)
    for i, c in ipairs(cards) do
        t.truthy(c.x >= 0 and c.x + c.w <= 640, "tarjeta " .. i .. " dentro del lienzo")
        if i > 1 then t.truthy(cards[i - 1].x + cards[i - 1].w < c.x, "sin pisarse " .. i) end
    end
    local go = capture(function() Reward:keypressed("4") end)
    t.eq(go.screen, LoadView)
    t.eq(run.bandolier:count("plata"), 1, "la cuarta se elige con 4")
end

function S.test_recompensa_va_a_la_cartuchera_y_pasa_a_la_carga()
    local run, seed = run_in_reward("chico")
    Reward:enter(run, seed)
    local opts = run:reward_options()
    t.eq(#Reward:targets(), 4, "3 balas y pasar")
    local n = run.bandolier:count(opts[2])
    local go = capture(function() Reward:keypressed("2") end)
    t.eq(run.bandolier:count(opts[2]), n + 1, "la bala va a la cartuchera")
    t.eq(run.phase, "load")
    t.eq(run.streak, 1)
    t.eq(go.screen, LoadView)
    t.eq(go.args[1], run)
    local out = run:loadout():left_out()
    t.eq(out[#out], opts[2], "la bala nueva espera fuera del tambor")
end

function S.test_recompensa_pasar_deja_la_cartuchera_igual()
    local run, seed = run_in_reward("chico")
    local before = table.concat(run.bandolier:list(), ",")
    Reward:enter(run, seed)
    local go = capture(function() Reward:keypressed("s") end)
    t.eq(run.streak, 1)
    t.eq(table.concat(run.bandolier:list(), ","), before)
    t.eq(go.screen, LoadView)
end

-- Partida en recompensa con la cartuchera llena (se rellena con Fogueo, fuera del tambor).
local function full_reward(char)
    local run, seed = run_in_reward(char)
    while not run.bandolier:is_full() do run.bandolier:add("fogueo") end
    Reward:enter(run, seed)
    return run, seed
end

local function find(list, kind, field, value)
    for _, x in ipairs(list) do
        if x.kind == kind and (field == nil or x[field] == value) then return x end
    end
end

-- R1.3: con la cartuchera llena el jugador elige qué bala sale.
function S.test_recompensa_con_cartuchera_llena_el_jugador_elige_cual_sale()
    local run = full_reward("chico")
    local max = require("src.data.run").bandolier_max
    local picked = run:reward_options()[1]
    local before = run.bandolier:list()
    t.eq(capture(function() Reward:keypressed("1") end), nil, "no cambia de pantalla: falta el descarte")
    t.eq(Reward.step, "discard")
    t.eq(Reward.chosen, picked)
    t.eq(run.phase, "reward", "aún no se ha aplicado")
    t.eq(find(Reward:targets(), "confirm"), nil, "sin marca no hay confirmar")
    t.eq(capture(function() Reward:keypressed("return") end), nil)
    -- 2 es Plomo, fijo (D-123): no se marca; 5 marca la posición 5 (no una tarjeta)
    Reward:keypressed("2")
    t.eq(Reward.out, nil, "el Plomo no sale")
    Reward:keypressed("5")
    t.eq(Reward.out, 5)
    t.eq(Reward.chosen, picked, "el número no cambia la bala elegida")
    Reward:keypressed("0")
    t.eq(Reward.out, 10)
    local go = capture(function() Reward:keypressed("return") end)
    t.eq(go.screen, LoadView)
    t.eq(run.bandolier:size(), max)
    local expect = {}
    for i = 1, max - 1 do expect[i] = before[i] end
    expect[max] = picked
    t.eq(table.concat(run.bandolier:list(), ","), table.concat(expect, ","), "sale la 10 y entra la nueva al final")
end

function S.test_recompensa_llena_retroceso_y_pasar()
    local run = full_reward("tahur")
    local before = table.concat(run.bandolier:list(), ",")
    Reward:keypressed("2")
    Reward:keypressed("4")
    t.eq(Reward.out, 4)
    Reward:keypressed("backspace")
    t.eq(Reward.out, nil, "Retroceso quita la marca")
    t.eq(Reward.step, "discard")
    Reward:keypressed("backspace")
    t.eq(Reward.step, "pick", "Retroceso vuelve a elegir bala")
    Reward:keypressed("3")
    t.eq(Reward.chosen, run:reward_options()[3])
    local go = capture(function() Reward:keypressed("s") end)
    t.eq(go.screen, LoadView)
    t.eq(run.streak, 1)
    t.eq(table.concat(run.bandolier:list(), ","), before, "pasar no cambia la cartuchera")
end

function S.test_recompensa_llena_con_raton()
    local run = full_reward("chico")
    local card = find(Reward:targets(), "bullet", "key", "2")
    capture(function() Reward:mousepressed((card.x + 5) * 2, (card.y + 5) * 2, 1) end)
    t.eq(Reward.step, "discard")
    local loop = find(Reward:targets(), "loop", "pos", 6)
    Reward:mousepressed((loop.x + 3) * 2, (loop.y + 10) * 2, 1)
    t.eq(Reward.out, 6)
    local removed = run.bandolier:list()[6]
    local fogs = run.bandolier:count(removed)
    local ok = find(Reward:targets(), "confirm")
    local go = capture(function() Reward:mousepressed((ok.x + 3) * 2, (ok.y + 3) * 2, 1) end)
    t.eq(go.screen, LoadView)
    local picked = Reward.chosen
    t.eq(run.bandolier:count(removed), fogs - (picked == removed and 0 or 1))
    for _, x in ipairs(Reward:targets()) do
        t.truthy(x.x >= 0 and x.y >= 0 and x.x + x.w <= 640 and x.y + x.h <= 360, x.kind .. " dentro del lienzo")
    end
end

-- Qué recámara se vacía al descartar: igual que lo que hace luego la carga real.
function S.test_efecto_del_descarte_coincide_con_la_carga()
    local run = full_reward("chico")
    -- una bala distinta de Rebote (la única que El Chico tiene sola, y por tanto vacía recámara)
    local picked
    for _, id in ipairs(run:reward_options()) do
        if id ~= "rebote" then picked = picked or id end
    end
    local saw_empty, saw_same = false, false
    for _, pos in ipairs(run.bandolier:free_positions()) do -- el Plomo no sale (D-123)
        local predicted = Reward.discard_effect(run, picked, pos)
        if predicted then saw_empty = true else saw_same = true end
        -- comprobar contra una copia de la partida aplicando la regla de verdad
        local copy = Run.new("chico", 1)
        copy.phase, copy.reward = "reward", { picked }
        copy.bandolier = require("src.rules.bandolier").from_data(run.bandolier:to_data())
        copy.bullets = { unpack(run.bullets) }
        copy.streak, copy.next_rival_id = run.streak, run.next_rival_id
        copy:choose_reward(picked, pos)
        local after = copy:loadout():bullets()
        local emptied
        for slot = 1, 6 do
            if run.bullets[slot] and not after[slot] then emptied = slot end
        end
        t.eq(predicted, emptied, "posición " .. pos)
    end
    t.truthy(saw_empty and saw_same, "hay descartes que vacían recámara y otros que no")
    -- marcas de "en el tambor": tantas como recámaras cargadas
    local marks, loaded = 0, 0
    for _ in pairs(Reward.in_drum(run.bandolier:list(), run.bullets)) do marks = marks + 1 end
    for slot = 1, 6 do if run.bullets[slot] then loaded = loaded + 1 end end
    t.eq(marks, loaded)
end

function S.test_recompensa_con_raton()
    local run, seed = run_in_reward("chico")
    Reward:enter(run, seed)
    local first = Reward:targets()[1]
    local n = run.bandolier:size()
    local go = capture(function() Reward:mousepressed((first.x + 5) * 2, (first.y + 5) * 2, 1) end)
    t.eq(run.bandolier:size(), n + 1)
    t.eq(go.screen, LoadView)
end

-- De la recompensa a la carga del duelo 2: se mete la bala nueva y se cierra.
function S.test_carga_del_duelo_2_con_la_bala_nueva()
    local run, seed = run_in_reward("tahur")
    Reward:enter(run, seed)
    local pick = run:reward_options()[3]
    local go = capture(function() Reward:keypressed("3") end)
    local v = setmetatable({}, { __index = LoadView })
    v:enter(go.args[1], go.args[2])
    local outs = v:out_positions()
    local p = outs[#outs]
    t.eq(v.list[p], pick)
    v:keypressed(tostring(p % 10))
    v:keypressed("2")
    go = capture(function() v:keypressed("space") end)
    t.eq(go.screen, DuelView)
    t.eq(run.bullets[2], pick)
    t.eq(run.duel.rival.name, require("src.data.rivals")[run.rival_id].name, "duelo 2 contra el rival elegido")
end

function S.test_el_duelo_ganado_lleva_a_recompensa_y_el_perdido_al_final()
    local won, lost = false, false
    for seed = 1, 300 do
        local r = Run.new("chico", seed)
        r:close_and_spin()
        Bot.play_duel(r.duel)
        if r.duel.winner == "player" then
            local go = capture(function() DuelView.continue({ run = r, seed = seed }) end)
            -- con evento del camino pasa antes por su pantalla (tests/test_event_view.lua)
            if r.phase == "event" then
                t.eq(go.screen, require("src.ui.event_view"))
            else
                t.eq(go.screen, Reward)
                t.eq(r.phase, "reward")
                won = true
                break
            end
        end
    end
    for seed = 1, 300 do
        local r = Run.new("chico", seed)
        r:close_and_spin()
        Bot.play_duel(r.duel)
        if r.duel.winner ~= "player" then
            local go = capture(function() DuelView.continue({ run = r, seed = seed }) end)
            t.eq(go.screen, Final)
            t.eq(r.result, "lost")
            lost = true
            break
        end
    end
    t.truthy(won and lost, "hay victoria y derrota entre 300 semillas")
end

function S.test_final_resume_y_otra_partida_vuelve_a_seleccion()
    -- Final:enter guarda la mejor racha: archivo temporal para no tocar best.txt.
    local Save = require("src.save")
    local TMP = "test_flow_best_tmp.txt"
    love.filesystem.remove(TMP)
    Save.set_file(TMP)
    local ok, err = pcall(function()
        local long = Run.new("chico", 1)
        long.result, long.phase, long.streak, long.hp = "lost", "over", 7, 0
        long.rival_id = "cuatrero"
        Final:enter(long, 10)
        local head, detail = Final:summary()
        t.eq(head, "HAS PERDIDO", "la racha siempre termina en derrota")
        t.truthy(detail:find("duelo 8", 1, true), "duelo en que se pierde: " .. detail)
        t.truthy(detail:find("El Cuatrero", 1, true) or detail:find("Cuatrero", 1, true), "rival: " .. detail)
        local streak = Final:stats_lines()
        t.truthy(streak:find("7 duelos ganados", 1, true), "racha: " .. streak)

        local lost = Run.new("tahur", 1)
        lost.result, lost.phase, lost.hp = "lost", "over", 0
        Final:enter(lost, 10)
        head, detail = Final:summary()
        t.eq(head, "HAS PERDIDO")
        t.truthy(detail:find("duelo 1", 1, true), detail)
        t.truthy(Final:stats_lines():find("0 duelos ganados", 1, true))

        local go = capture(function() Final:keypressed("return") end)
        t.eq(go.screen, Select)
        t.eq(go.args[1], 11, "otra partida usa otra semilla")
        go = capture(function() Final:keypressed("space") end)
        t.eq(go and go.screen, Select, "Espacio también cierra el final")
    end)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
