-- Ajustes tras la prueba del usuario (D-152 a D-155): Fuego que suma, curación completa tras un jefe y
-- variedad de condiciones.
local t = require("tests.t")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Health = require("src.rules.health")
local Conditions = require("src.rules.conditions")
local Rng = require("src.rules.rng")
local Balance = require("src.data.run")
local S = {}

function S.test_tras_un_jefe_la_salud_vuelve_al_maximo_y_tras_los_demas_se_cura_lo_de_siempre()
    local boss_seen, normal_seen = false, false
    for seed = 1, 60 do
        local run = Run.new("chico", "revolver", seed)
        Bot.load_and_spin(run)
        local guard = 0
        while run.phase ~= "over" and guard < 30 do
            guard = guard + 1
            Bot.play_duel(run.duel)
            local was_boss = run.opponent.boss
            local before = math.max(run.duel.player.hp, 0)
            run:finish_duel()
            if run.phase == "over" then break end
            if was_boss then
                boss_seen = true
                t.eq(run.hp, Health.max(run), "tras un jefe: salud al máximo")
                t.eq(run.healed, Health.max(run) - before)
            else
                normal_seen = true
                t.eq(run.hp, math.min(Health.max(run), before + Balance.heal_between_duels), "tras un duelo normal: +12")
            end
            Bot.choose_event(run)
            if run.phase == "reward" then Bot.choose_reward(run); Bot.load_and_spin(run) end
        end
        if boss_seen and normal_seen and seed > 20 then break end
    end
    t.eq(boss_seen, true, "alguna partida pasó un jefe")
    t.eq(normal_seen, true)
end

-- Tiradas seguidas de Conditions.roll como las hace la partida: duelos normales 2, 3, 4...
local function rolls(seed, n_duels, with_state)
    local rng = Rng.new(seed)
    local state = with_state and { gap = 0, seen = {} } or nil
    local out, previous = {}, nil
    for n = 2, n_duels + 1 do
        local c = Conditions.roll(n, false, nil, rng, previous, nil, state)
        out[#out + 1] = c or false
        previous = c
    end
    return out
end

function S.test_condiciones_nunca_pasan_tres_duelos_seguidos_sin_salir()
    for seed = 1, 200 do
        local gap, worst = 0, 0
        for _, c in ipairs(rolls(seed, 30, true)) do
            gap = c and 0 or gap + 1
            worst = math.max(worst, gap)
        end
        t.truthy(worst < Balance.condition_pity, "semilla " .. seed .. ": " .. worst .. " duelos seguidos sin condición")
    end
end

function S.test_las_tres_condiciones_salen_antes_de_repetir()
    for seed = 1, 200 do
        local seen, count = {}, 0
        for _, c in ipairs(rolls(seed, 40, true)) do
            if c then
                count = count + 1
                if count <= 3 then
                    t.truthy(not seen[c], "semilla " .. seed .. ": " .. c .. " repetida antes de salir las tres")
                    seen[c] = true
                end
            end
        end
        t.eq(count >= 3, true)
    end
end

function S.test_sin_estado_las_condiciones_son_las_de_antes()
    -- Sin state no hay variedad ni mínimo: lo que usan las pruebas y la repetición de partidas viejas.
    local a, b = rolls(7, 40, false), rolls(7, 40, false)
    for i = 1, #a do t.eq(a[i], b[i]) end
end

return S
