local t = require("tests.t")
local Run = require("src.rules.run")
local Characters = require("src.data.characters")
local S = {}

-- Juega el duelo actual con el jugador disparando siempre. Devuelve cuando termina.
local function play_out(run)
    local d = run.duel
    local guard = 0
    while not d:is_over() do
        guard = guard + 1
        if guard > 500 then error("el duelo no termina") end
        if d.phase == "player" then
            d:player_fire()
        elseif d.phase == "rival" then
            d:rival_turn()
        else
            error("fase inesperada " .. d.phase)
        end
    end
end

-- Busca una semilla en la que el jugador gane el duelo 1 disparando siempre.
local function run_won_first(char, from)
    for seed = from or 1, (from or 1) + 500 do
        local run = Run.new(char, seed)
        play_out(run)
        if run.duel.winner == "player" then
            run:finish_duel()
            return run, seed
        end
    end
    error("no hay semilla con victoria")
end

function S.test_empieza_en_duelo_1_con_personaje()
    local run, ev = Run.new("chico", 1)
    t.eq(run.phase, "duel")
    t.eq(run.rival_id, "forastero")
    t.eq(run.duel.player.hp, Characters.chico.hp)
    t.eq(run.duel.player.name, "El Chico")
    t.truthy(#ev > 0, "eventos de inicio")
end

function S.test_personaje_desconocido_falla()
    local ok = pcall(Run.new, "nadie", 1)
    t.eq(ok, false)
end

function S.test_recompensa_tras_ganar_duelo_1()
    local run = run_won_first("chico")
    t.eq(run.phase, "reward")
    local opts = run:reward_options()
    t.eq(#opts, 3)
    t.truthy(opts[1] ~= opts[2] and opts[1] ~= opts[3] and opts[2] ~= opts[3], "distintas")
    for _, id in ipairs(opts) do
        t.truthy(id ~= "plomo" and id ~= "fogueo", "solo del grupo de recompensa: " .. id)
    end
end

function S.test_salud_se_cura_entre_duelos_sin_pasar_del_maximo()
    local run = run_won_first("tahur")
    local before = run.duel.player.hp
    local hp = run.hp
    local heal = require("src.data.run").heal_between_duels
    t.eq(hp, math.min(10, before + heal), "cura al ganar el duelo 1, con tope en el máximo")
    t.eq(run.healed, hp - before)
    run:skip_reward()
    t.eq(run.phase, "duel")
    t.eq(run.rival_id, "cuatrero")
    t.eq(run.duel.player.hp, hp, "el duelo 2 empieza con la salud conservada")
    t.eq(run.duel.player.max_hp, 10)
end

function S.test_elegir_sustituye_recamara_y_pasar_no_cambia()
    local run = run_won_first("chico")
    local before = {}
    for i = 1, 6 do before[i] = run.bullets[i] end
    local pick = run:reward_options()[2]
    run:choose_reward(pick, 6)
    t.eq(run.bullets[6], pick, "recámara 6 sustituida (estaba vacía)")
    for i = 1, 5 do t.eq(run.bullets[i], before[i], "recámara " .. i .. " intacta") end
    t.eq(Characters.chico.bullets[6], false, "los datos no se modifican")
    -- Está en el tambor del duelo 2 (sigue el orden relativo).
    local found = 0
    for i = 1, 6 do
        if run.duel.player.cylinder:get(i) == pick then found = found + 1 end
    end
    t.eq(found, 1, "la bala nueva está en el tambor del duelo 2")

    local run2 = run_won_first("chico")
    local b2 = {}
    for i = 1, 6 do b2[i] = run2.bullets[i] end
    run2:skip_reward()
    for i = 1, 6 do t.eq(run2.bullets[i], b2[i], "pasar no cambia la recámara " .. i) end
end

function S.test_recompensa_invalida_falla()
    local run = run_won_first("chico")
    local opts = run:reward_options()
    t.eq(pcall(run.choose_reward, run, "plomo", 1), false, "bala no ofrecida")
    t.eq(pcall(run.choose_reward, run, opts[1], 0), false, "recámara 0")
    t.eq(pcall(run.choose_reward, run, opts[1], 7), false, "recámara 7")
    t.eq(run.phase, "reward", "sigue en recompensa")
    t.eq(pcall(run.reward_options, Run.new("chico", 1)), false, "sin recompensa en duelo")
end

function S.test_ganar_duelo_2_termina_ganado()
    for seed = 1, 400 do
        local run = Run.new("chico", seed)
        play_out(run)
        if run.duel.winner == "player" then
            run:finish_duel()
            run:skip_reward()
            play_out(run)
            if run.duel.winner == "player" then
                run:finish_duel()
                t.eq(run.phase, "over")
                t.eq(run.result, "won")
                return
            end
        end
    end
    error("ninguna semilla ganó la partida")
end

function S.test_perder_termina_la_partida()
    for seed = 1, 400 do
        local run = Run.new("chico", seed)
        play_out(run)
        if run.duel.winner == "rival" then
            run:finish_duel()
            t.eq(run.phase, "over")
            t.eq(run.result, "lost")
            t.eq(run.hp, 0)
            return
        end
    end
    error("ninguna semilla perdió")
end

function S.test_perder_en_duelo_2()
    for seed = 1, 600 do
        local run = Run.new("tahur", seed)
        play_out(run)
        if run.duel.winner == "player" then
            run:finish_duel()
            run:skip_reward()
            play_out(run)
            if run.duel.winner == "rival" then
                run:finish_duel()
                t.eq(run.result, "lost")
                t.eq(run.phase, "over")
                return
            end
        end
    end
    error("ninguna semilla perdió el duelo 2")
end

function S.test_finish_duel_antes_de_tiempo_falla()
    local run = Run.new("chico", 1)
    t.eq(pcall(run.finish_duel, run), false)
end

function S.test_determinismo()
    local function trace(seed)
        local run = Run.new("tahur", seed)
        play_out(run)
        local out = { run.duel.winner, run.duel.turn, run.duel.player.hp }
        run:finish_duel()
        if run.phase == "reward" then
            local o = run:reward_options()
            out[#out + 1] = table.concat(o, ",")
            run:choose_reward(o[1], 3)
            play_out(run)
            out[#out + 1] = run.duel.turn
            out[#out + 1] = run.duel.player.hp
        end
        return table.concat(out, "|", 1, #out)
    end
    for seed = 1, 30 do
        t.eq(trace(seed), trace(seed), "semilla " .. seed)
    end
end

return S
