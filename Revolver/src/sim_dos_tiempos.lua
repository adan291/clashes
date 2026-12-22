-- Herramienta de medida D-219. El bot habitual rara vez monta Dos tiempos. Repetir la misma carga
-- permite detectar una estrategia dominante incluso con la cartuchera inicial.
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local M = {}

local function fixed(run, plan)
    local load = run:loadout()
    load:clear(1)
    load:clear(2)
    assert(load:place(1, plan == "FP" and "fogueo" or "plomo"))
    assert(load:place(2, plan == "FP" and "plomo" or "fogueo"))
    assert(run:close_and_spin())
    local duel = run.duel
    while not duel:is_over() do
        if duel.phase == "rival" then
            duel:rival_turn()
        elseif duel:can_pay_incident() then
            duel:player_pay_incident(Bot.incident_method(duel))
        elseif duel:must_reload() then
            assert(duel:player_reload_close(duel:player_reload_start()))
        else
            duel:player_fire(plan == "separados" and 1 or Bot.shots(duel))
        end
    end
end

local function play(id, seed, plan)
    local r = Run.new(id, "shotgun", seed, "camino")
    local ties = 0
    while r.phase ~= "over" do
        local n = r:duel_number()
        local boss = plan == "capitán"
        local repeat_load = plan ~= "bot" and not boss
        if repeat_load or (boss and n == 5) then
            fixed(r, plan)
        else
            Bot.load_and_spin(r)
            Bot.play_duel(r.duel)
        end
        if r.duel.tiebreak then ties = ties + 1 end
        r:finish_duel()
        -- Conservar las dos balas hasta su último uso previsto.
        local keep = repeat_load or (boss and n < 5)
        if r.phase == "event" then
            if keep then r:skip_event() else Bot.choose_event(r) end
        end
        if r.phase == "reward" then
            if keep and r.bandolier:is_full() then r:skip_reward() else Bot.choose_reward(r) end
        end
    end
    return r.streak, ties
end

function M.report(count)
    local lines = { "Personaje / plan / partidas / vence al Capitán / vence al Juez / duelos con desempate" }
    for _, id in ipairs(Characters.order) do
        for _, plan in ipairs({ "PF", "FP", "separados", "bot", "capitán" }) do
            local cap, wins, ties = 0, 0, 0
            for seed = 1, count do
                local streak, t = play(id, seed, plan)
                if streak >= 5 then cap = cap + 1 end
                if streak >= 10 then wins = wins + 1 end
                ties = ties + t
            end
            lines[#lines + 1] = table.concat({ id, plan, count, cap, wins, ties }, " / ")
        end
    end
    return table.concat(lines, "\n")
end

return M
