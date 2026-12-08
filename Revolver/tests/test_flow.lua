-- Flujo entre pantallas: selección, duelo, recompensa, final y otra partida. Sin ventana: se
-- sustituye Screens.switch para anotar a qué pantalla se pasa, y no se dibuja nada.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local Select = require("src.ui.select")
local Reward = require("src.ui.reward")
local Final = require("src.ui.final")
local DuelView = require("src.ui.duel_view")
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
        Bot.play_duel(run.duel)
        if run.duel.winner == "player" then
            run:finish_duel()
            return run, seed
        end
    end
    error("no hay semilla con victoria en el duelo 1")
end

function S.test_seleccion_ofrece_los_dos_personajes_y_empieza_la_partida()
    Select:enter(7)
    local cards = Select:cards()
    t.eq(#cards, 2)
    t.eq(cards[1].id, "chico")
    t.eq(cards[2].id, "tahur")
    local go = capture(function() Select:keypressed("2") end)
    t.eq(go.screen, DuelView)
    local run, events, seed = go.args[1], go.args[2], go.args[3]
    t.eq(run.character.id, "tahur")
    t.eq(seed, 7)
    t.truthy(#events > 0, "eventos de inicio del duelo")
end

function S.test_seleccion_con_raton_y_tecla_no_valida()
    Select:enter(3)
    local c = Select:cards()[1]
    local go = capture(function() Select:mousepressed(c.x + 10, c.y + 10, 1) end)
    t.eq(go.args[1].character.id, "chico")
    t.eq(capture(function() Select:keypressed("9") end), nil)
    t.eq(capture(function() Select:mousepressed(5, 5, 1) end), nil)
    t.eq(capture(function() Select:mousepressed(c.x + 10, c.y + 10, 2) end), nil)
end

function S.test_recompensa_elige_bala_y_recamara()
    local run, seed = run_in_reward("chico")
    Reward:enter(run, seed)
    local opts = run:reward_options()
    t.eq(#Reward:targets(), 4, "3 balas y pasar")
    t.eq(capture(function() Reward:keypressed("2") end), nil, "elegir bala no empieza el duelo")
    t.eq(Reward.picked, opts[2])
    t.eq(#Reward:targets(), 7, "6 recámaras y pasar")
    local go = capture(function() Reward:keypressed("4") end)
    t.eq(run.bullets[4], opts[2])
    t.eq(run.phase, "duel")
    t.eq(run.duel_index, 2)
    t.eq(go.screen, DuelView)
    t.eq(go.args[1], run)
    t.truthy(#go.args[2] > 0, "eventos del duelo 2")
end

function S.test_recompensa_retroceso_vuelve_a_las_balas()
    local run, seed = run_in_reward("tahur")
    Reward:enter(run, seed)
    Reward:keypressed("1")
    t.truthy(Reward.picked, "bala elegida")
    Reward:keypressed("backspace")
    t.eq(Reward.picked, nil)
    t.eq(run.phase, "reward", "retroceder no gasta la recompensa")
end

function S.test_recompensa_pasar_deja_el_tambor_igual()
    local run, seed = run_in_reward("chico")
    local before = table.concat({ unpack(run.bullets) }, ",", 1, 5)
    Reward:enter(run, seed)
    local go = capture(function() Reward:keypressed("s") end)
    t.eq(run.duel_index, 2)
    t.eq(table.concat({ unpack(run.bullets) }, ",", 1, 5), before)
    t.eq(go.screen, DuelView)
end

function S.test_recompensa_con_raton()
    local run, seed = run_in_reward("chico")
    Reward:enter(run, seed)
    local first = Reward:targets()[1]
    capture(function() Reward:mousepressed(first.x + 5, first.y + 5, 1) end)
    t.eq(Reward.picked, run:reward_options()[1])
    local picked = Reward.picked
    local slot6 = Reward:targets()[6]
    local go = capture(function() Reward:mousepressed(slot6.x + 5, slot6.y + 5, 1) end)
    t.eq(run.bullets[6], picked)
    t.eq(go.screen, DuelView)
end

function S.test_el_duelo_ganado_lleva_a_recompensa_y_el_perdido_al_final()
    local won, lost = false, false
    for seed = 1, 300 do
        local r = Run.new("chico", seed)
        Bot.play_duel(r.duel)
        if r.duel.winner == "player" then
            local go = capture(function() DuelView.continue({ run = r, seed = seed }) end)
            t.eq(go.screen, Reward)
            t.eq(r.phase, "reward")
            won = true
            break
        end
    end
    for seed = 1, 300 do
        local r = Run.new("chico", seed)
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
    local won = Run.new("chico", 1)
    won.result, won.phase, won.duel_index, won.hp = "won", "over", 2, 4
    won.rival_id = "cuatrero"
    Final:enter(won, 10)
    local head, detail = Final:summary()
    t.eq(head, "HAS GANADO LA PARTIDA")
    t.truthy(detail:find("4 de " .. Characters.chico.hp, 1, true), "salud final: " .. detail)

    local lost = Run.new("tahur", 1)
    lost.result, lost.phase, lost.hp = "lost", "over", 0
    Final:enter(lost, 10)
    head = Final:summary()
    t.eq(head, "HAS PERDIDO")

    local go = capture(function() Final:keypressed("return") end)
    t.eq(go.screen, Select)
    t.eq(go.args[1], 11, "otra partida usa otra semilla")
    t.eq(capture(function() Final:keypressed("space") end), nil)
end

return S
