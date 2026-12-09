-- Simulación: juega N partidas con el bot por personaje y resume. Reglas puras (sin love.*).
-- Cada partida es una racha hasta la primera derrota (Spec 004 R7). El bot elige en los eventos.
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")

local M = {}

-- Devuelve una lista (en el orden de Characters.sim_order, los 4 personajes) de
-- { id, name, games, avg_streak, max_streak, avg_turns, avg_damage_per_turn, avg_damage_taken,
--   duel1_wins, duel2_wins, duels, avg_duel_turns, reloads_per_duel, max_shot, max_shot_bullet,
--   max_shot_seed }.
-- avg_streak/max_streak: duelos ganados por partida. duel1_wins/duel2_wins: partidas que ganan el
-- duelo 1 / el 2. avg_duel_turns: turnos propios del jugador por duelo. reloads_per_duel: recargas
-- del jugador por duelo. max_shot: mayor daño al rival en un solo disparo (R9.4), con su bala y la
-- semilla. La partida i de cada personaje usa la semilla i, así que el resultado es reproducible.
--
-- Estadísticas de rachas (Spec 004 R7.1): median_streak (mediana de duelos ganados), past_boss1
-- (partidas que ganan el duelo FIRST_BOSS, el primer jefe), over20 (rachas de más de 20),
-- deadliest_duel / deadliest_count (duelo en el que más partidas se pierden y cuántas; empate =
-- el más temprano).
-- random: true = bot aleatorio (Bot.random), para comparar con el bot (riesgo de la tarea 8).
M.FIRST_BOSS = 5
M.LONG_STREAK = 20

local function median(list)
    local s = { unpack(list) }
    table.sort(s)
    local k = #s
    if k == 0 then return 0 end
    if k % 2 == 1 then return s[(k + 1) / 2] end
    return (s[k / 2] + s[k / 2 + 1]) / 2
end

function M.run(n, random)
    local report = {}
    for _, id in ipairs(Characters.sim_order) do
        local streaks, max_streak, turns, dealt, taken, d1, d2 = 0, 0, 0, 0, 0, 0, 0
        local duels, reloads, max_shot, max_bullet, max_seed = 0, 0, 0, nil, nil
        local all, boss1, over20, lost_at = {}, 0, 0, {}
        for seed = 1, n do
            local s = Bot.play_run(id, seed, random)
            all[#all + 1] = s.duels_won
            if s.duels_won >= M.FIRST_BOSS then boss1 = boss1 + 1 end
            if s.duels_won > M.LONG_STREAK then over20 = over20 + 1 end
            lost_at[s.duels_won + 1] = (lost_at[s.duels_won + 1] or 0) + 1
            streaks = streaks + s.duels_won
            if s.duels_won > max_streak then max_streak = s.duels_won end
            if s.duels_won >= 1 then d1 = d1 + 1 end
            if s.duels_won >= 2 then d2 = d2 + 1 end
            turns = turns + s.player_turns
            dealt = dealt + s.damage_dealt
            taken = taken + s.damage_taken
            duels = duels + s.duels
            reloads = reloads + s.reloads
            if s.max_shot > max_shot then max_shot, max_bullet, max_seed = s.max_shot, s.max_shot_bullet, seed end
        end
        local worst, worst_count = nil, 0
        for duel = 1, max_streak + 1 do
            local c = lost_at[duel] or 0
            if c > worst_count then worst, worst_count = duel, c end
        end
        report[#report + 1] = {
            median_streak = median(all),
            past_boss1 = boss1,
            over20 = over20,
            deadliest_duel = worst,
            deadliest_count = worst_count,
            id = id,
            name = Characters[id].name,
            games = n,
            avg_streak = n > 0 and streaks / n or 0,
            max_streak = max_streak,
            avg_turns = n > 0 and turns / n or 0,
            avg_damage_per_turn = turns > 0 and dealt / turns or 0,
            avg_damage_taken = n > 0 and taken / n or 0,
            duel1_wins = d1,
            duel2_wins = d2,
            duels = duels,
            avg_duel_turns = duels > 0 and turns / duels or 0,
            reloads_per_duel = duels > 0 and reloads / duels or 0,
            max_shot = max_shot,
            max_shot_bullet = max_bullet,
            max_shot_seed = max_seed,
        }
    end
    return report
end

local function pct(a, b) return b > 0 and a / b * 100 or 0 end

-- random_report (opcional): informe del bot aleatorio (M.run(n, true)) para la comparación.
function M.format(report, random_report)
    local lines = {}
    lines[#lines + 1] = string.format("%-14s %7s %11s %11s %12s %14s %12s", "Personaje", "Partidas", "Racha media", "Racha máx.", "Turnos/part.", "Daño/turno", "Daño recib.")
    for _, r in ipairs(report) do
        lines[#lines + 1] = string.format("%-14s %7d %11.2f %11d %12.1f %14.2f %12.1f",
            r.name, r.games, r.avg_streak, r.max_streak, r.avg_turns, r.avg_damage_per_turn, r.avg_damage_taken)
        lines[#lines + 1] = string.format("  gana duelo 1: %.1f%%   gana duelo 2: %.1f%%",
            r.games > 0 and r.duel1_wins / r.games * 100 or 0, r.games > 0 and r.duel2_wins / r.games * 100 or 0)
        lines[#lines + 1] = string.format("  turnos/duelo: %.1f   recargas/duelo: %.2f   mayor daño en un disparo: %d (%s, semilla %s)",
            r.avg_duel_turns, r.reloads_per_duel, r.max_shot, tostring(r.max_shot_bullet), tostring(r.max_shot_seed))
        lines[#lines + 1] = string.format("  racha mediana: %.1f   pasa del primer jefe (duelo %d): %.1f%%   rachas de más de %d: %.1f%%   más derrotas en el duelo %s (%d)",
            r.median_streak, M.FIRST_BOSS, pct(r.past_boss1, r.games), M.LONG_STREAK, pct(r.over20, r.games),
            tostring(r.deadliest_duel), r.deadliest_count)
    end
    if random_report then
        lines[#lines + 1] = "Comparación con el bot aleatorio (mismas semillas):"
        lines[#lines + 1] = string.format("  %-14s %14s %14s %16s %16s", "Personaje", "Media bot", "Media azar", "Mediana bot", "Mediana azar")
        for i, r in ipairs(report) do
            local a = random_report[i]
            lines[#lines + 1] = string.format("  %-14s %14.2f %14.2f %16.1f %16.1f",
                r.name, r.avg_streak, a.avg_streak, r.median_streak, a.median_streak)
        end
    end
    return table.concat(lines, "\n")
end

return M
