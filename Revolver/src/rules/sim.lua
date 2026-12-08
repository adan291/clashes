-- Simulación: juega N partidas con el bot por personaje y resume. Reglas puras (sin love.*).
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")

local M = {}

-- Devuelve una lista (en el orden de Characters.order) de
-- { id, name, games, wins, win_rate, avg_turns, avg_damage_per_turn, avg_damage_taken, duel1_wins, duel2_wins }.
-- La partida i de cada personaje usa la semilla i, así que el resultado es reproducible.
function M.run(n)
    local report = {}
    for _, id in ipairs(Characters.order) do
        local wins, turns, dealt, taken, d1, d2 = 0, 0, 0, 0, 0, 0
        for seed = 1, n do
            local s = Bot.play_run(id, seed)
            if s.result == "won" then wins = wins + 1 end
            if s.duels_won >= 1 then d1 = d1 + 1 end
            if s.duels_won >= 2 then d2 = d2 + 1 end
            turns = turns + s.player_turns
            dealt = dealt + s.damage_dealt
            taken = taken + s.damage_taken
        end
        report[#report + 1] = {
            id = id,
            name = Characters[id].name,
            games = n,
            wins = wins,
            win_rate = n > 0 and wins / n or 0,
            avg_turns = n > 0 and turns / n or 0,
            avg_damage_per_turn = turns > 0 and dealt / turns or 0,
            avg_damage_taken = n > 0 and taken / n or 0,
            duel1_wins = d1,
            duel2_wins = d2,
        }
    end
    return report
end

function M.format(report)
    local lines = {}
    lines[#lines + 1] = string.format("%-10s %7s %9s %12s %14s %12s", "Personaje", "Partidas", "Victorias", "Turnos/part.", "Daño/turno", "Daño recib.")
    for _, r in ipairs(report) do
        lines[#lines + 1] = string.format("%-10s %7d %8.1f%% %12.1f %14.2f %12.1f",
            r.name, r.games, r.win_rate * 100, r.avg_turns, r.avg_damage_per_turn, r.avg_damage_taken)
        lines[#lines + 1] = string.format("  gana duelo 1: %.1f%%   gana duelo 2: %.1f%%",
            r.games > 0 and r.duel1_wins / r.games * 100 or 0, r.games > 0 and r.duel2_wins / r.games * 100 or 0)
    end
    return table.concat(lines, "\n")
end

return M
