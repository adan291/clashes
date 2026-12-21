-- Simulación: juega N partidas con el bot por personaje y resume. Reglas puras (sin love.*).
-- Cada partida es una racha hasta la primera derrota (Spec 004 R7). El bot elige en los eventos.
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Traits = require("src.rules.traits")
local Weapons = require("src.data.weapons")
local Townsfolk = require("src.data.townsfolk")
local Curve = require("src.data.curve")
local Rng = require("src.rules.rng")
local Incidents = require("src.data.incidents")
local ComboData = require("src.data.combos")
local Combos = require("src.rules.combos")
local BulletData = require("src.data.bullets")
local Rarities = require("src.data.rarities")
local WeaponPool = require("src.data.run").weapon_pool
local AzarData = require("src.data.azar")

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

-- Suma en dst los números de src, también en tablas anidadas (lo demás se ignora).
local function add_into(dst, src)
    for k, v in pairs(src) do
        if type(v) == "number" then dst[k] = (dst[k] or 0) + v
        elseif type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            add_into(dst[k], v)
        end
    end
    return dst
end

-- weapons (Spec 006 R3.4): lista de ids de arma; por defecto solo el arma por defecto. El informe
-- recorre arma a arma y, dentro, los personajes; cada entrada lleva weapon y weapon_name.
-- detail (Spec 012 R6.1): sumas de las partidas de la entrada, con los campos de Bot.play_run
-- incidents, combos, bullets, holds, live1_reloads, free_reloads, effects, reloads y duels; y (Spec 013)
-- player_turns, damage_dealt, hot, waits, hot_reloads, levers, spins, combos_by, rival_duels y after_boss;
-- y (Spec 014) offers, impacts, impact_damage, impact_modded, impact_weapon, fire_turns, reload_hot,
-- reload_forced, reload_forced_hot y reload_cold.
function M.run(n, random, weapons)
    local report = {}
    for _, wid in ipairs(weapons or { Weapons.default }) do
    for _, id in ipairs(Characters.sim_order) do
        local streaks, max_streak, turns, dealt, taken, d1, d2 = 0, 0, 0, 0, 0, 0, 0
        local duels, reloads, max_shot, max_bullet, max_seed = 0, 0, 0, nil, nil
        local all, boss1, over20, lost_at = {}, 0, 0, {}
        local detail = {}
        for seed = 1, n do
            local s = Bot.play_run(id, seed, random, wid)
            add_into(detail, { incidents = s.incidents, combos = s.combos, bullets = s.bullets, holds = s.holds,
                live1_reloads = s.live1_reloads, free_reloads = s.free_reloads, effects = s.effects,
                reloads = s.reloads, duels = s.duels,
                player_turns = s.player_turns, damage_dealt = s.damage_dealt, hot = s.hot, waits = s.waits,
                hot_reloads = s.hot_reloads, levers = s.levers, spins = s.spins, combos_by = s.combos_by,
                rival_duels = s.rival_duels, after_boss = s.after_boss,
                offers = s.offers, impacts = s.impacts, impact_damage = s.impact_damage,
                impact_modded = s.impact_modded, impact_weapon = s.impact_weapon, fire_turns = s.fire_turns,
                reload_hot = s.reload_hot, reload_forced = s.reload_forced,
                reload_forced_hot = s.reload_forced_hot, reload_cold = s.reload_cold })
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
            streaks = all,
            median_streak = median(all),
            past_boss1 = boss1,
            over20 = over20,
            deadliest_duel = worst,
            deadliest_count = worst_count,
            id = id,
            name = Characters[id].name,
            weapon = wid,
            weapon_name = Weapons[wid].name,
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
            detail = detail,
        }
    end
    end
    return report
end

-- Spec 018 R5.3: combinaciones del informe del bot en las que el bot saca menos racha mediana que el
-- bot aleatorio con las mismas semillas (informe del bot aleatorio). Lista de { name, weapon_name, median,
-- random_median }; vacía si el bot juega al menos tan bien en todas.
function M.bot_below_random(report, random_report)
    local by, out = {}, {}
    for _, a in ipairs(random_report) do by[a.id .. "/" .. a.weapon] = a end
    for _, r in ipairs(report) do
        local a = by[r.id .. "/" .. r.weapon]
        if a and r.median_streak < a.median_streak then
            out[#out + 1] = { name = r.name, weapon_name = r.weapon_name, median = r.median_streak,
                random_median = a.median_streak }
        end
    end
    return out
end
-- Equilibrio de armas (Spec 006 R3.5): mejor y peor racha mediana del informe y su relación.
-- Devuelve { best, worst, ratio, ok } (best/worst = entradas del informe; ok = ratio <= MAX_RATIO).
-- Con la peor mediana 0, ratio = math.huge salvo que la mejor también sea 0.
M.MAX_RATIO = 2
function M.balance(report)
    local best, worst
    for _, r in ipairs(report) do
        if not best or r.median_streak > best.median_streak then best = r end
        if not worst or r.median_streak < worst.median_streak then worst = r end
    end
    if not best then return nil end
    local ratio
    if worst.median_streak > 0 then ratio = best.median_streak / worst.median_streak
    elseif best.median_streak == 0 then ratio = 1
    else ratio = math.huge end
    return { best = best, worst = worst, ratio = ratio, ok = ratio <= M.MAX_RATIO }
end

-- Tabla de rachas medianas: una fila por personaje y una columna por arma, más la relación.
function M.format_matrix(report)
    local weapons, seen, rows, cell = {}, {}, {}, {}
    for _, r in ipairs(report) do
        if not seen[r.weapon] then seen[r.weapon] = true; weapons[#weapons + 1] = r.weapon end
        if not cell[r.id] then cell[r.id] = { name = r.name }; rows[#rows + 1] = r.id end
        cell[r.id][r.weapon] = r
    end
    local lines = { "Racha mediana por personaje y arma:" }
    local head = string.format("  %-14s", "Personaje")
    for _, w in ipairs(weapons) do head = head .. string.format(" %11s", Weapons[w].name) end
    lines[#lines + 1] = head
    for _, id in ipairs(rows) do
        local line = string.format("  %-14s", cell[id].name)
        for _, w in ipairs(weapons) do
            local r = cell[id][w]
            line = line .. (r and string.format(" %11.1f", r.median_streak) or string.format(" %11s", "-"))
        end
        lines[#lines + 1] = line
    end
    for _, w in ipairs(weapons) do
        if Curve.unreliable_bot[w] then
            lines[#lines + 1] = string.format("  Bot no fiable con %s: %s.", Weapons[w].name, Curve.unreliable_bot[w])
        end
    end
    local b = M.balance(report)
    if b then
        lines[#lines + 1] = string.format("  mejor: %s con %s (%.1f)   peor: %s con %s (%.1f)   relación: %.2f (máx. %d) %s",
            b.best.name, b.best.weapon_name, b.best.median_streak, b.worst.name, b.worst.weapon_name,
            b.worst.median_streak, b.ratio, M.MAX_RATIO, b.ok and "OK" or "FUERA DE RANGO")
    end
    return table.concat(lines, "\n")
end

local function pct(a, b) return b > 0 and a / b * 100 or 0 end

-- Curva de la racha (Spec 009 R5.1): para cada hito de Curve.milestones, el % de partidas del
-- informe `r` que ganan al menos `wins` duelos. Devuelve una lista { key, label, pct, min, max, ok }
-- (ok = dentro del objetivo de R5.2).
function M.curve(r)
    local out = {}
    for _, m in ipairs(Curve.milestones) do
        local n = 0
        for _, s in ipairs(r.streaks) do if s >= m.wins then n = n + 1 end end
        local p = pct(n, #r.streaks)
        out[#out + 1] = { key = m.key, label = m.label, pct = p, min = m.min, max = m.max,
            ok = p >= m.min and p <= m.max }
    end
    return out
end

-- R5.3: entradas del informe con el arma por defecto cuyo duelo 1 queda fuera de Curve.hard.
-- Devuelve una lista de { entry, pct }; vacía si todo está bien.
function M.hard_failures(report)
    local fails = {}
    for _, r in ipairs(report) do
        if r.weapon == Weapons.default then
            for _, c in ipairs(M.curve(r)) do
                if c.key == Curve.hard.key and (c.pct < Curve.hard.min or c.pct > Curve.hard.max) then
                    fails[#fails + 1] = { entry = r, pct = c.pct }
                end
            end
        end
    end
    return fails
end

-- Texto de la curva de todas las entradas. Los objetivos de R5.2 se juzgan solo con el arma por
-- defecto (FUERA DE RANGO); las demás armas solo muestran sus números. Las líneas "FALLO DE CURVA"
-- hacen fallar el check. El arma con bot no fiable (R5.4) lo dice.
function M.format_curve(report)
    local lines = { string.format("Curva de la racha (%d partidas por personaje y arma; objetivos de R5.2 solo con %s):",
        report[1] and report[1].games or 0, Weapons[Weapons.default].name) }
    for _, r in ipairs(report) do
        local judged = r.weapon == Weapons.default
        local parts, bad = {}, {}
        for _, c in ipairs(M.curve(r)) do
            parts[#parts + 1] = string.format("%s %.1f%%", c.label, c.pct)
            if judged and not c.ok then bad[#bad + 1] = string.format("%s (objetivo %d-%d%%)", c.label, c.min, c.max) end
        end
        local line = string.format("  %-27s %s", r.name .. " / " .. r.weapon_name, table.concat(parts, "; "))
        if #bad > 0 then line = line .. "  FUERA DE RANGO: " .. table.concat(bad, ", ") end
        if Curve.unreliable_bot[r.weapon] then line = line .. "  [bot no fiable: " .. Curve.unreliable_bot[r.weapon] .. "]" end
        lines[#lines + 1] = line
    end
    for _, f in ipairs(M.hard_failures(report)) do
        lines[#lines + 1] = string.format("FALLO DE CURVA: %s gana el duelo 1 en el %.1f%% de las partidas (debe estar entre %d%% y %d%%)",
            f.entry.name, f.pct, Curve.hard.min, Curve.hard.max)
    end
    return table.concat(lines, "\n")
end

-- Bot con valores de bala variables (Spec 009 R6.2): cada partida multiplica el valor de cada bala
-- por un factor entre Curve.variable_values.min y .max (generador propio, semilla de la partida).
-- Juega n partidas con cada personaje y el arma por defecto y suma por bala: disparos (apariciones),
-- daño al rival, veces ofrecida y veces elegida en las recompensas. Devuelve una lista ordenada por
-- daño total descendente de { id, shots, damage, per_shot, offered, picked }.
function M.run_bullets(n, weapon_id)
    local Bot = require("src.rules.bot")
    local V = Curve.variable_values
    local total = {}
    -- Spec 015 R3.2 (b): claves ordenadas, no pairs, para que el factor de cada bala no dependa
    -- del orden interno de la tabla.
    local keys = {}
    for bullet in pairs(Bot.VALUE) do keys[#keys + 1] = bullet end
    table.sort(keys)
    for _, bullet in ipairs(keys) do -- todas salen en el informe, aunque no se disparen
        total[bullet] = { id = bullet, shots = 0, damage = 0, offered = 0, picked = 0 }
    end
    for _, id in ipairs(Characters.sim_order) do
        for seed = 1, n do
            local rng = Rng.new(seed + 7919)
            local values = {}
            for _, bullet in ipairs(keys) do
                values[bullet] = Bot.VALUE[bullet] * (V.min + (V.max - V.min) * (rng:random(1001) - 1) / 1000)
            end
            local s = Bot.with_values(values, function() return Bot.play_run(id, seed, false, weapon_id) end)
            for bullet, b in pairs(s.bullets) do
                local t = total[bullet]
                if not t then t = { id = bullet, shots = 0, damage = 0, offered = 0, picked = 0 }; total[bullet] = t end
                t.shots, t.damage = t.shots + b.shots, t.damage + b.damage
                t.offered, t.picked = t.offered + b.offered, t.picked + b.picked
            end
        end
    end
    local list = {}
    for _, t in pairs(total) do
        t.per_shot = t.shots > 0 and t.damage / t.shots or 0
        list[#list + 1] = t
    end
    table.sort(list, function(a, b)
        if a.damage ~= b.damage then return a.damage > b.damage end
        return a.id < b.id
    end)
    return list
end

function M.format_bullets(list, n, weapon_id)
    local base
    for _, t in ipairs(list) do if t.id == "plomo" then base = t.per_shot end end
    local lines = { string.format("Balas con el bot de valores variables (%d partidas por personaje, %s; sumado de los %d personajes):",
        n, Weapons[weapon_id or Weapons.default].name, #Characters.sim_order) }
    lines[#lines + 1] = string.format("  %-12s %9s %12s %10s %9s %9s %10s %9s", "Bala", "Disparos", "Daño total",
        "Daño/disp.", "x Plomo", "Ofrecida", "Elegida", "% elegida")
    for _, t in ipairs(list) do
        lines[#lines + 1] = string.format("  %-12s %9d %12d %10.2f %9s %9d %10d %8.1f%%", t.id, t.shots, t.damage,
            t.per_shot, (base and base > 0 and t.shots > 0) and string.format("%.2f", t.per_shot / base) or "-",
            t.offered, t.picked, pct(t.picked, t.offered))
    end
    return table.concat(lines, "\n")
end

-- Desbloqueo de armas (Spec 009 R7.1): para cada arma con unlock_streak > 0, el % de rachas del
-- informe con el arma por defecto que llegan a ese umbral, con los personajes juntos (total) y por
-- personaje. Devuelve una lista en el orden de Weapons.order de
-- { weapon, name, threshold, pct, per = { { name, pct } }, min, max, ok } (min/max/ok solo si el
-- arma tiene objetivo en Curve.unlock_targets; ok = nil si no lo tiene).
function M.weapon_gates(report)
    local out = {}
    for _, wid in ipairs(Weapons.order) do
        local th = Weapons[wid].unlock_streak or 0
        if th > 0 then
            local hit, total, per = 0, 0, {}
            for _, r in ipairs(report) do
                if r.weapon == Weapons.default then
                    local n = 0
                    for _, s in ipairs(r.streaks) do if s >= th then n = n + 1 end end
                    hit, total = hit + n, total + #r.streaks
                    per[#per + 1] = { name = r.name, pct = pct(n, #r.streaks) }
                end
            end
            local t = Curve.unlock_targets[wid]
            local p = pct(hit, total)
            local ok = nil
            if t then ok = p >= t.min and p <= t.max end
            out[#out + 1] = { weapon = wid, name = Weapons[wid].name, threshold = th, pct = p, per = per,
                min = t and t.min, max = t and t.max, ok = ok }
        end
    end
    return out
end

function M.format_weapon_gates(report)
    local lines = { string.format("Desbloqueo de armas: rachas con %s que llegan al umbral (personajes juntos y por personaje):",
        Weapons[Weapons.default].name) }
    for _, u in ipairs(M.weapon_gates(report)) do
        local per = {}
        for _, p in ipairs(u.per) do per[#per + 1] = string.format("%s %.1f%%", p.name, p.pct) end
        local verdict = u.ok == nil and "sin objetivo"
            or string.format("objetivo %d-%d%% %s", u.min, u.max, u.ok and "OK" or "FUERA DE RANGO")
        lines[#lines + 1] = string.format("  %-11s racha %2d: %5.1f%% (%s)  %s", u.name, u.threshold, u.pct,
            verdict, table.concat(per, "; "))
    end
    return table.concat(lines, "\n")
end

-- Racha PvP (Spec 007 R4.6 a R4.8): n rachas de retos por personaje y arma contra `photos` (por
-- defecto los pistoleros del pueblo). Partida i = semilla i. Devuelve una lista de
-- { id, name, weapon, weapon_name, games, avg_streak, median_streak, max_streak, wanted_fought,
--   wanted_won, capped } (retos a Most Wanted en total y cuántos se ganaron; capped: rachas
-- cortadas al llegar a M.PVP_CAP, porque contra fotos fijas una racha puede no acabar).
M.PVP_CAP = 50
function M.run_pvp(n, weapons, photos)
    photos = photos or Townsfolk
    local report = {}
    for _, wid in ipairs(weapons or { Weapons.default }) do
        for _, id in ipairs(Characters.sim_order) do
            local all, total, best, fought, won, capped = {}, 0, 0, 0, 0, 0
            for seed = 1, n do
                local s = Bot.play_run(id, seed, false, wid, photos, M.PVP_CAP)
                if s.capped then capped = capped + 1 end
                all[#all + 1] = s.duels_won
                total = total + s.duels_won
                if s.duels_won > best then best = s.duels_won end
                fought, won = fought + s.wanted_fought, won + s.wanted_won
            end
            report[#report + 1] = { id = id, name = Characters[id].name, weapon = wid,
                weapon_name = Weapons[wid].name, games = n, avg_streak = n > 0 and total / n or 0,
                median_streak = median(all), max_streak = best, wanted_fought = fought, wanted_won = won,
                capped = capped }
        end
    end
    return report
end

-- R7.2: la entrada del informe PvP llega al tope en más de Curve.pvp_cap_max % de sus rachas.
function M.pvp_capped_too_often(r)
    return pct(r.capped, r.games) > Curve.pvp_cap_max
end

function M.format_pvp(report)
    local lines = { "Racha PvP contra los pistoleros del pueblo (retos elegidos al azar entre las mesas):" }
    lines[#lines + 1] = string.format("  %-27s %8s %11s %9s %9s %18s %14s", "Personaje / arma", "Partidas",
        "Racha media", "Mediana", "Máxima", "Most Wanted ganados", "Llegan a " .. M.PVP_CAP)
    for _, r in ipairs(report) do
        local line = string.format("  %-27s %8d %11.2f %9.1f %9d %10d de %-5d %13.1f%%",
            r.name .. " / " .. r.weapon_name, r.games, r.avg_streak, r.median_streak, r.max_streak,
            r.wanted_won, r.wanted_fought, pct(r.capped, r.games))
        -- R7.2 (Spec 009): ninguna combinación llega al tope más de Curve.pvp_cap_max %.
        if M.pvp_capped_too_often(r) then
            line = line .. string.format("  FUERA DE RANGO (máx. %d%%)", Curve.pvp_cap_max)
        end
        lines[#lines + 1] = line
    end
    return table.concat(lines, "\n")
end

-- Modo Al azar (Spec 017 R9.6): n duelos por arma con el bot en los dos lados. Elige las balas con
-- Bot.draft_pick, carga con Bot.load y juega con Bot.play_duel. La semilla i da el sorteo i; devuelve
-- { { weapon, name, duels, wins, turns, picks = { player = {rareza = n}, rival = {rareza = n} }, first = { bala = n } } }.
function M.run_azar(n, weapons)
    local Azar = require("src.rules.azar")
    local report = {}
    for _, wid in ipairs(weapons or Weapons.order) do
        local r = { weapon = wid, name = Weapons[wid].name, duels = 0, wins = 0, turns = 0, stalled = 0,
            picks = { player = {}, rival = {} }, first = {} }
        for seed = 1, n do
            local a = Azar.new(seed, { weapon = wid })
            if a.opening[1] then
                local b = a.opening[1].bullet
                r.first[b] = (r.first[b] or 0) + 1
            end
            while not a.draft.done do
                assert(a:pick(Bot.draft_pick(a.draft, "player", a.player, a.weapon)))
            end
            for _, side in ipairs({ "player", "rival" }) do
                for _, id in ipairs(a.draft.picks[side]) do
                    local rar = BulletData[id].rarity
                    r.picks[side][rar] = (r.picks[side][rar] or 0) + 1
                end
            end
            local run = a:start_duel()
            -- Con el mismo bot a los dos lados: sin la valoración situacional del jugador (Spec 018 R5); el
            -- rival carga con el valor fijo y, si el jugador cargara mejor, el % de victorias mediría al bot.
            local ok, events = pcall(Bot.with_static, function()
                Bot.load_and_spin(run)
                return Bot.play_duel(run.duel, nil, { character = a.player, weapon = wid, rival = a.rival, seed = seed })
            end)
            r.duels = r.duels + 1
            if ok then
                for _, e in ipairs(events) do
                    if e.type == "turn" and e.who == "player" then r.turns = r.turns + 1 end
                end
                run:finish_duel()
                if run.result == "won" then r.wins = r.wins + 1 end
            elseif tostring(events):find("no termina", 1, true) then
                -- Empate sin final (Spec 018): los dos lados cargan Plomo y Esquiva y cada Esquiva anula
                -- el Plomo del otro. No lo rompe ninguna regla del juego; el duelo cuenta como no ganado
                -- y se avisa en el informe en vez de abortar la corrida.
                r.stalled = r.stalled + 1
            else
                error(events, 0)
            end
        end
        report[#report + 1] = r
    end
    return report
end
-- R9.6: el % de victorias del jugador está fuera del rango objetivo.
function M.azar_out_of_range(wins, duels, range)
    local p = pct(wins, duels)
    return p < range[1] or p > range[2]
end
function M.format_azar(report)
    local lines = { "Al azar (Spec 017): el bot elige y juega en los dos lados; el rival elige primero (" .. AzarData.first_pick .. "):" }
    lines[#lines + 1] = string.format("  %-12s %7s %9s %14s  %s", "Arma", "Duelos", "Gana tú", "Turnos/duelo", "Balas elegidas por rareza (tú / rival) y 1.ª del rival")
    local duels, wins = 0, 0
    for _, r in ipairs(report) do
        duels, wins = duels + r.duels, wins + r.wins
        local rar = {}
        for _, name in ipairs(Rarities.order) do
            rar[#rar + 1] = string.format("%s %d/%d", Rarities[name].name, r.picks.player[name] or 0, r.picks.rival[name] or 0)
        end
        local top, top_n = "-", 0
        for id, c in pairs(r.first) do
            if c > top_n or (c == top_n and id < top) then top, top_n = id, c end
        end
        local line = string.format("  %-12s %7d %8.1f%% %14.2f  %s; 1.ª: %s (%d)", r.name, r.duels, pct(r.wins, r.duels),
            r.duels > 0 and r.turns / r.duels or 0, table.concat(rar, ", "), top, top_n)
        if M.azar_out_of_range(r.wins, r.duels, AzarData.target.per_weapon) then
            line = line .. string.format("  FUERA DE RANGO (%d-%d%%)", AzarData.target.per_weapon[1], AzarData.target.per_weapon[2])
        end
        lines[#lines + 1] = line
    end
    local total = string.format("  %-12s %7d %8.1f%%", "Total", duels, pct(wins, duels))
    if M.azar_out_of_range(wins, duels, AzarData.target.total) then
        total = total .. string.format("  FUERA DE RANGO (%d-%d%%)", AzarData.target.total[1], AzarData.target.total[2])
    end
    lines[#lines + 1] = total
    for _, r in ipairs(report) do
        if (r.stalled or 0) > 0 then
            lines[#lines + 1] = string.format("  AVISO %s: %d duelos sin final (empate de Plomo y Esquiva); cuentan como no ganados", r.name, r.stalled)
        end
    end
    return table.concat(lines, "\n")
end
-- Spec 012 R6.1: detail de las entradas del informe sumado por arma, en el orden del informe.
-- Devuelve una lista de { weapon, name, detail, entries }.
function M.by_weapon(report)
    local out, at = {}, {}
    for _, r in ipairs(report) do
        local w = at[r.weapon]
        if not w then
            w = { weapon = r.weapon, name = r.weapon_name, detail = {}, entries = {} }
            at[r.weapon] = w
            out[#out + 1] = w
        end
        add_into(w.detail, r.detail)
        w.entries[#w.entries + 1] = r
    end
    return out
end

local function per_shot(b)
    return b and b.shots > 0 and b.damage / b.shots or 0
end

local function times(x, base)
    return base > 0 and string.format("%.2f", x / base) or "-"
end

-- Informe de la Spec 012 (R6.1): sucesos (R2.12), combos (R3.9), cierres sin girar (R4.3), balas
-- de arma (R5.8) y recargas del personaje con forced_reload_at (La Viuda). Lo del jugador salvo
-- donde dice "rival". "Daño/disp." y "x Plomo" como en el informe de balas, con la misma arma.
function M.format_spec012(report)
    local weapons = M.by_weapon(report)
    local lines = { string.format("Sucesos (Spec 012 R2.12, %d partidas por personaje y arma):",
        report[1] and report[1].games or 0) }
    local all = {}
    for _, w in ipairs(weapons) do
        local inc, duels = w.detail.incidents, w.detail.duels
        lines[#lines + 1] = string.format("  %-11s duelos con suceso: %5.1f%% (%d de %d)", w.name,
            pct(inc.warned, duels), inc.warned, duels)
        add_into(all, inc)
    end
    lines[#lines + 1] = string.format("  %-17s %7s %12s %9s %11s %11s %9s %16s", "Suceso (todas)", "Avisos",
        "Jugador bala", "castigo", "sin cobrar", "Rival bala", "castigo", "Salud perd./aviso")
    for _, id in ipairs(Incidents.list) do
        local b = all.by[id]
        local paid = b.player.bullet + b.player.penalty
        lines[#lines + 1] = string.format("  %-17s %7d %12d %9d %11d %11d %9d %16.2f", id, b.warned,
            b.player.bullet, b.player.penalty, b.warned - paid, b.rival.bullet, b.rival.penalty,
            b.warned > 0 and b.hp_lost.player / b.warned or 0)
    end
    lines[#lines + 1] = "  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)"

    lines[#lines + 1] = "Combos (R3.9) por cada 100 duelos, jugador / rival:"
    for _, w in ipairs(weapons) do
        local parts, duels = {}, w.detail.duels
        for _, id in ipairs(Combos.all()) do
            local c = w.detail.combos[id] or { player = 0, rival = 0 }
            parts[#parts + 1] = string.format("%s %.1f / %.1f", id, pct(c.player, duels), pct(c.rival, duels))
        end
        lines[#lines + 1] = string.format("  %-11s %s", w.name, table.concat(parts, "   "))
    end
    lines[#lines + 1] = "  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):"
    lines[#lines + 1] = string.format("  %-11s %-12s %9s %10s %8s %9s %10s %8s", "Arma", "Bala", "Con combo",
        "Daño/disp.", "x Plomo", "Sin combo", "Daño/disp.", "x Plomo")
    for _, w in ipairs(weapons) do
        local base = per_shot(w.detail.bullets.plomo)
        local seen = {}
        for _, id in ipairs(Combos.all()) do
            local bullet = ComboData[id].bullet
            if not seen[bullet] then -- la Dinamita de la Cuenta atrás va en la misma fila
                seen[bullet] = true
                local b = w.detail.bullets[bullet] or { shots = 0, damage = 0, shots_combo = 0, damage_combo = 0 }
                local wc = b.shots_combo > 0 and b.damage_combo / b.shots_combo or 0
                local ns = b.shots - b.shots_combo
                local nc = ns > 0 and (b.damage - b.damage_combo) / ns or 0
                lines[#lines + 1] = string.format("  %-11s %-12s %9d %10.2f %8s %9d %10.2f %8s", w.name,
                    BulletData[bullet].name, b.shots_combo, wc, b.shots_combo > 0 and times(wc, base) or "-",
                    ns, nc, ns > 0 and times(nc, base) or "-")
            end
        end
    end

    lines[#lines + 1] = "Cierres sin girar (R4.3) por duelo:"
    for _, w in ipairs(weapons) do
        local parts = {}
        for _, r in ipairs(w.entries) do
            parts[#parts + 1] = string.format("%s %.2f", r.name, r.detail.duels > 0 and r.detail.holds / r.detail.duels or 0)
        end
        lines[#lines + 1] = string.format("  %-11s %s", w.name, table.concat(parts, "; "))
    end

    lines[#lines + 1] = "Balas de arma (R5.8):"
    lines[#lines + 1] = string.format("  %-11s %-9s %9s %8s %10s %9s %10s %8s  %s", "Arma", "Bala", "Ofrecida",
        "Elegida", "% elegida", "Disparos", "Daño/disp.", "x Plomo", "Efectos")
    for _, w in ipairs(weapons) do
        local base = per_shot(w.detail.bullets.plomo)
        for _, bullet in ipairs(WeaponPool[w.weapon] or {}) do
            local b = w.detail.bullets[bullet] or { shots = 0, damage = 0, offered = 0, picked = 0 }
            local fx = {}
            for k, v in pairs(w.detail.effects) do
                local bid, effect = k:match("^(.-)/(.+)$")
                if bid == bullet then fx[#fx + 1] = string.format("%s %d", effect, v) end
            end
            table.sort(fx)
            if bullet == "cierre" then fx[#fx + 1] = string.format("recargas gratis usadas %d", w.detail.free_reloads) end
            lines[#lines + 1] = string.format("  %-11s %-9s %9d %8d %9.1f%% %9d %10.2f %8s  %s", w.name,
                BulletData[bullet].name, b.offered, b.picked, pct(b.picked, b.offered), b.shots, per_shot(b),
                b.shots > 0 and times(per_shot(b), base) or "-", #fx > 0 and table.concat(fx, ", ") or "-")
        end
    end

    lines[#lines + 1] = "Recarga en la última bala (R6.1), personajes con forced_reload_at:"
    for _, w in ipairs(weapons) do
        for _, r in ipairs(w.entries) do
            if Traits.forced_reload_at(Characters[r.id]) > 0 then
                local d = r.detail
                lines[#lines + 1] = string.format("  %-27s recargas/duelo: %.2f   con 1 bala viva: %d (%.2f por duelo, %.1f%% de las recargas)",
                    r.name .. " / " .. r.weapon_name, d.duels > 0 and d.reloads / d.duels or 0, d.live1_reloads,
                    d.duels > 0 and d.live1_reloads / d.duels or 0, pct(d.live1_reloads, d.reloads))
            end
        end
    end
    return table.concat(lines, "\n")
end

-- Desviación de lo observado frente a lo esperado, en desviaciones típicas (binomial con la
-- varianza sumada de cada giro). "-" sin varianza.
local function z(obs, exp, var)
    return var > 0 and string.format("%+.1f", (obs - exp) / math.sqrt(var)) or "-"
end

-- Informe de la Spec 013 (design.md, "Simulación"): daño por turno de cada arma frente al revólver,
-- turnos por duelo y turnos calientes (R7.1); combos por arma y lado con sus variantes (R3.10);
-- palancas y Cierres con recarga gratis por duelo (R4.10); giros voluntarios frente a lo esperado
-- (R6.2) y salud al empezar el duelo que sigue a un jefe (R6.4). Lo del jugador salvo en los combos
-- del rival, que van por el arma del rival.
function M.format_spec013(report)
    local weapons = M.by_weapon(report)
    local lines = { string.format("Armas (Spec 013 R7.1, %d partidas por personaje y arma; turnos del jugador):",
        report[1] and report[1].games or 0) }
    local base
    for _, w in ipairs(weapons) do
        if w.weapon == Weapons.default then
            base = w.detail.player_turns > 0 and w.detail.damage_dealt / w.detail.player_turns or 0
        end
    end
    for _, w in ipairs(weapons) do
        local d = w.detail
        local dpt = d.player_turns > 0 and d.damage_dealt / d.player_turns or 0
        local played = d.waits + d.hot_reloads
        lines[#lines + 1] = string.format("  %-11s daño/turno %.2f (x %s del %s)   turnos/duelo %.1f   calentones %d: recarga %d (%.1f%%), espera %d (%.1f%%)",
            w.name, dpt, base and times(dpt, base) or "-", Weapons[Weapons.default].name,
            d.duels > 0 and d.player_turns / d.duels or 0, d.hot, d.hot_reloads, pct(d.hot_reloads, played),
            d.waits, pct(d.waits, played))
    end
    lines[#lines + 1] = "  (R7.1: Trilladora como mucho 1,5 veces el daño por turno del revólver y 4 turnos o más por duelo)"

    -- Combos de cada lado por su arma, por cada 100 duelos con ese arma en ese lado.
    local rival_by, rival_duels = {}, {}
    for _, r in ipairs(report) do
        add_into(rival_by, r.detail.combos_by.rival)
        add_into(rival_duels, r.detail.rival_duels)
    end
    local function combo_line(side, wid, by, duels)
        local parts = {}
        for _, id in ipairs(Combos.list(wid)) do
            local tag = ""
            if ComboData.own and ComboData.own[wid] == id then tag = " (propio)"
            elseif Combos.spec(id, wid) ~= ComboData[id] then tag = " (variante)" end
            parts[#parts + 1] = string.format("%s%s %.1f", id, tag, pct((by or {})[id] or 0, duels))
        end
        return string.format("  %-7s %-11s %6d duelos: %s", side, Weapons[wid].name, duels, table.concat(parts, "   "))
    end
    lines[#lines + 1] = "Combos por arma y lado (R3.10) por cada 100 duelos con ese arma en ese lado; solo los que valen con el arma:"
    for _, w in ipairs(weapons) do
        lines[#lines + 1] = combo_line("jugador", w.weapon, w.detail.combos_by.player[w.weapon], w.detail.duels)
    end
    for _, wid in ipairs(Weapons.order) do
        if (rival_duels[wid] or 0) > 0 then
            lines[#lines + 1] = combo_line("rival", wid, rival_by[wid], rival_duels[wid])
        end
    end

    lines[#lines + 1] = "Palanca y Cierre (R4.10) por duelo (objetivo del Cierre: más de 0,2 con la Carabina):"
    for _, w in ipairs(weapons) do
        local d = w.detail
        local parts = {}
        for _, r in ipairs(w.entries) do parts[#parts + 1] = string.format("%s %.1f", r.name, r.median_streak) end
        lines[#lines + 1] = string.format("  %-11s palancas %.2f   Cierres con recarga gratis %.2f   medianas: %s", w.name,
            d.duels > 0 and d.levers / d.duels or 0, d.duels > 0 and d.free_reloads / d.duels or 0,
            table.concat(parts, "; "))
    end

    lines[#lines + 1] = "Giros voluntarios (R6.2), sin El Tahúr: observado frente a lo esperado con un giro al azar y la carga de ese momento:"
    local all = { n = 0, same_slot = 0, exp_slot = 0, var_slot = 0, same_bullet = 0, exp_bullet = 0, var_bullet = 0 }
    local function spin_line(name, s)
        return string.format("  %-11s giros %6d   misma recámara %5.1f%% (esperado %5.1f%%, z %s)   misma bala %5.1f%% (esperado %5.1f%%, z %s)",
            name, s.n, pct(s.same_slot, s.n), pct(s.exp_slot, s.n), z(s.same_slot, s.exp_slot, s.var_slot),
            pct(s.same_bullet, s.n), pct(s.exp_bullet, s.n), z(s.same_bullet, s.exp_bullet, s.var_bullet))
    end
    for _, w in ipairs(weapons) do
        lines[#lines + 1] = spin_line(w.name, w.detail.spins)
        add_into(all, w.detail.spins)
    end
    lines[#lines + 1] = spin_line("Todas", all)
    lines[#lines + 1] = "  (misma bala: la recámara nueva tiene el mismo tipo de bala que la de antes, o las dos son hueco; z entre -3 y +3 = dentro del azar)"

    lines[#lines + 1] = "Salud al empezar el duelo que sigue a un jefe (R6.4), media de salud / salud máxima:"
    for _, w in ipairs(weapons) do
        local parts = {}
        for _, r in ipairs(w.entries) do
            local a = r.detail.after_boss
            parts[#parts + 1] = a.n > 0 and string.format("%s %.1f / %.1f (%d)", r.name, a.hp / a.n, a.max / a.n, a.n)
                or string.format("%s - (0)", r.name)
        end
        lines[#lines + 1] = string.format("  %-11s %s", w.name, table.concat(parts, "; "))
    end
    return table.concat(lines, "\n")
end

-- Informe de la Spec 014 (design.md, "Bot y simulación"): daño por impacto de cada arma (para ver
-- la punta fina, R2.3), ofertas y elecciones por rareza por cada 100 ofertas (R4.8) y el reparto de
-- los turnos de las armas con calentón (R1.4). Lo del jugador; solo cuenta lo que hace el bot.
function M.format_spec014(report)
    local weapons = M.by_weapon(report)
    local lines = { string.format("Daño por impacto (Spec 014 R2.3, %d partidas por personaje y arma; balas del jugador, sin mecha ni quemadura):",
        report[1] and report[1].games or 0) }
    lines[#lines + 1] = string.format("  %-11s %9s %12s %9s %17s %17s", "Arma", "Impactos", "Daño/impacto",
        "x " .. Weapons[Weapons.default].name, "Con modificador", "Modificador medio")
    local base
    for _, w in ipairs(weapons) do
        if w.weapon == Weapons.default and w.detail.impacts > 0 then base = w.detail.impact_damage / w.detail.impacts end
    end
    for _, w in ipairs(weapons) do
        local d = w.detail
        local avg = d.impacts > 0 and d.impact_damage / d.impacts or 0
        lines[#lines + 1] = string.format("  %-11s %9d %12.2f %9s %16.1f%% %17.2f", w.name, d.impacts, avg,
            (base and d.impacts > 0) and times(avg, base) or "-", pct(d.impact_modded, d.impacts),
            d.impact_modded > 0 and d.impact_weapon / d.impact_modded or 0)
    end
    lines[#lines + 1] = "  (daño bruto: lo que hace la bala antes del escudo; modificador medio: el de damage_mod en los impactos que lo llevan)"

    lines[#lines + 1] = "Rarezas en las ofertas (R4.8: recompensas, Vendedor y Diligencia), por cada 100 ofertas del bot (ofrecida / elegida):"
    local weights = {}
    for _, rid in ipairs(Rarities.order) do weights[#weights + 1] = string.format("%s %d", Rarities[rid].name, Rarities[rid].weight) end
    lines[#lines + 1] = "  pesos: " .. table.concat(weights, ", ")
    local total = { offers = 0, by = {} }
    local function rarity_line(name, offers, by)
        local parts = {}
        for _, rid in ipairs(Rarities.order) do
            local r = by[rid] or { offered = 0, picked = 0 }
            parts[#parts + 1] = string.format("%s %5.1f / %5.1f (%4.1f%%)", Rarities[rid].name, pct(r.offered, offers),
                pct(r.picked, offers), pct(r.picked, r.offered))
        end
        return string.format("  %-11s %6d ofertas  %s", name, offers, table.concat(parts, "   "))
    end
    for _, w in ipairs(weapons) do
        local by = {}
        for bullet, b in pairs(w.detail.bullets) do
            local rid = BulletData[bullet] and BulletData[bullet].rarity
            if rid and (b.offered > 0 or b.picked > 0) then
                add_into(by, { [rid] = { offered = b.offered, picked = b.picked } })
            end
        end
        lines[#lines + 1] = rarity_line(w.name, w.detail.offers, by)
        add_into(total.by, by)
        total.offers = total.offers + w.detail.offers
    end
    lines[#lines + 1] = rarity_line("Todas", total.offers, total.by)
    lines[#lines + 1] = "  (entre paréntesis, el % de las ofrecidas de esa rareza que el bot elige; por oferta salen varias balas)"

    lines[#lines + 1] = "Turnos con arma de calentón (R1.4): ráfaga, espera, recarga en caliente (voluntaria), recarga obligatoria y recarga en frío:"
    for _, w in ipairs(weapons) do
        if Weapons[w.weapon].overheat then
            local d = w.detail
            local sum = d.fire_turns + d.waits + d.reload_hot + d.reload_forced + d.reload_cold
            lines[#lines + 1] = string.format("  %-11s turnos %6d: ráfaga %d (%.1f%%), espera %d (%.1f%%), recarga en caliente %d (%.1f%%), recarga obligatoria %d (%.1f%%, %d en caliente), recarga en frío %d (%.1f%%)",
                w.name, sum, d.fire_turns, pct(d.fire_turns, sum), d.waits, pct(d.waits, sum), d.reload_hot,
                pct(d.reload_hot, sum), d.reload_forced, pct(d.reload_forced, sum), d.reload_forced_hot,
                d.reload_cold, pct(d.reload_cold, sum))
        end
    end
    return table.concat(lines, "\n")
end

-- random_report (opcional): informe del bot aleatorio (M.run(n, true)) para la comparación.
function M.format(report, random_report)
    local lines = {}
    lines[#lines + 1] = string.format("%-27s %7s %11s %11s %12s %14s %12s", "Personaje / arma", "Partidas", "Racha media", "Racha máx.", "Turnos/part.", "Daño/turno", "Daño recib.")
    for _, r in ipairs(report) do
        lines[#lines + 1] = string.format("%-27s %7d %11.2f %11d %12.1f %14.2f %12.1f",
            r.name .. " / " .. r.weapon_name, r.games, r.avg_streak, r.max_streak, r.avg_turns, r.avg_damage_per_turn, r.avg_damage_taken)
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
        lines[#lines + 1] = string.format("  %-27s %14s %14s %16s %16s", "Personaje / arma", "Media bot", "Media azar", "Mediana bot", "Mediana azar")
        local by = {}
        for _, a in ipairs(random_report) do by[a.id .. "/" .. a.weapon] = a end
        for _, r in ipairs(report) do
            local a = by[r.id .. "/" .. r.weapon]
            if a then
                lines[#lines + 1] = string.format("  %-27s %14.2f %14.2f %16.1f %16.1f",
                    r.name .. " / " .. r.weapon_name, r.avg_streak, a.avg_streak, r.median_streak, a.median_streak)
            end
        end
        -- Spec 018 R5.3: el bot juega peor que el aleatorio (mediana) con estas combinaciones.
        for _, r in ipairs(M.bot_below_random(report, random_report)) do
            lines[#lines + 1] = string.format("  Bot no fiable con %s: su mediana (%.1f) es menor que la del bot aleatorio (%.1f).",
                r.name .. " / " .. r.weapon_name, r.median, r.random_median)
        end
    end
    return table.concat(lines, "\n")
end

return M
