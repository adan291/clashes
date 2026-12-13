-- Números, trofeos y desafío del día (Spec 007 tarea 6; R3.2, R3.3, R3.5): estadísticas que se
-- suman al terminar una partida, pizarra y pared, un intento al día guardado y la práctica sin
-- contar. Guardado en un archivo temporal.
local t = require("tests.t")
local Stats = require("src.rules.stats")
local Daily = require("src.rules.daily")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Save = require("src.save")
local Screens = require("src.ui.screens")
local Final = require("src.ui.final")
local DuelView = require("src.ui.duel_view")
local Select = require("src.ui.select")
local Polvorin = require("src.ui.polvorin_view")
local StatsView = require("src.ui.stats_view")
local TrophiesView = require("src.ui.trophies_view")
local LoadView = require("src.ui.load_view")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Cosmetics = require("src.data.cosmetics")

local S = {}

local TMP = "test_numeros_tmp.txt"

local function with_tmp(f)
    love.filesystem.remove(TMP)
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

local function view(mod, ...)
    local v = setmetatable({}, { __index = mod })
    v:enter(...)
    return v
end

local function tally(list)
    local tl = Stats.new()
    for _, p in ipairs(list) do
        Stats.add_damage(tl, { { type = "damage", source = "player", target = "rival", amount = p[2], bullet = p[1] } })
    end
    return tl
end

-- Juega una partida entera con el bot.
local function bot_run(id, weapon, seed, mode, extra)
    local run = Run.new(id, weapon, seed, mode, extra)
    while run.phase ~= "over" do
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase ~= "over" then Bot.pass_event(run); Bot.choose_reward(run) end
    end
    return run
end

function S.test_record_suma_partidas_jefes_balas_derrotas_y_mejor_racha_por_arma()
    local s0 = {}
    local s1 = Stats.record(s0, { character = "chico", weapon = "revolver", streak = 6,
        bosses = { "capitan" }, lost_to = "cobrador", damage = tally({ { "plomo", 10 }, { "fuego", 3 } }) })
    t.eq(next(s0), nil, "no modifica lo recibido")
    local s2 = Stats.record(s1, { character = "chico", weapon = "revolver", streak = 2,
        bosses = {}, lost_to = "cobrador", damage = tally({ { "fuego", 9 } }) })
    local s3 = Stats.record(s2, { character = "chico", weapon = "shotgun", streak = 11,
        bosses = { "capitan", "juez" }, lost_to = "brasero", damage = Stats.new() })
    t.eq(s3.games, 3)
    t.eq(s3[Stats.best_key("chico", "revolver")], 6, "la mejor no baja")
    t.eq(s3[Stats.best_key("chico", "shotgun")], 11, "por arma")
    t.eq(s3.bosses, 3); t.eq(s3.boss_capitan, 2); t.eq(s3.boss_juez, 1)
    t.eq(s3.dmg_plomo, 10); t.eq(s3.dmg_fuego, 12)
    t.eq(s3.loss_cobrador, 2); t.eq(s3.loss_brasero, 1)
    local b = Stats.board(s3)
    t.eq(b.games, 3); t.eq(b.bosses, 3)
    t.eq(b.bullet, "fuego"); t.eq(b.bullet_damage, 12)
    t.eq(b.nemesis, "cobrador"); t.eq(b.nemesis_wins, 2)
    t.eq(#b.combos, #Characters.order)
    t.eq(b.combos[1].character, "chico")
    t.eq(b.combos[1].streaks.revolver, 6); t.eq(b.combos[1].streaks.shotgun, 11)
    t.eq(b.combos[2].streaks.revolver, 0)
end

function S.test_pizarra_vacia_y_textos()
    local b = Stats.board({})
    t.eq(b.games, 0); t.eq(b.bullet, nil); t.eq(b.nemesis, nil)
    local lines = StatsView.summary(b)
    t.eq(#lines, 4)
    t.truthy(lines[3][2]:find("ninguna", 1, true)); t.truthy(lines[4][2]:find("nadie", 1, true))
    t.eq(StatsView.cell(0), "-"); t.eq(StatsView.cell(nil), "-"); t.eq(StatsView.cell(4), "4")
    lines = StatsView.summary(Stats.board({ games = 2, dmg_plomo = 7, loss_juez = 1 }))
    t.truthy(lines[3][2]:find("Plomo", 1, true) and lines[3][2]:find("7", 1, true), lines[3][2])
    t.truthy(lines[4][2]:find("El Juez", 1, true) and lines[4][2]:find("1 vez", 1, true), lines[4][2])
end

-- Propiedad: con partidas reales del bot, la pizarra cuadra con lo jugado (partidas, jefes,
-- mejor racha de cada combinación y daño total de las balas).
function S.test_pizarra_cuadra_con_partidas_reales()
    local rng = Rng.new(77)
    local s, games, bosses, best, damage, losses = {}, 0, 0, {}, 0, {}
    for seed = 1, 25 do
        local id = Characters.order[rng:random(#Characters.order)]
        local w = Weapons.order[rng:random(#Weapons.order)]
        local run = bot_run(id, w, seed)
        s = Stats.record(s, Final.game_of(run))
        games = games + 1
        bosses = bosses + #run.bosses_beaten
        local key = id .. "/" .. w
        best[key] = math.max(best[key] or 0, run.streak)
        for _, n in pairs(run.damage_by_bullet.by) do damage = damage + n end
        losses[run.rival_id] = (losses[run.rival_id] or 0) + 1
        for _, b in ipairs(run.bosses_beaten) do t.truthy(Rivals[b].boss, "solo jefes: " .. b) end
        t.eq(#run.bosses_beaten, math.floor(run.streak / Rivals.bosses.every), "un jefe cada " .. Rivals.bosses.every)
    end
    local b = Stats.board(s)
    t.eq(b.games, games); t.eq(b.bosses, bosses)
    for _, row in ipairs(b.combos) do
        for w, n in pairs(row.streaks) do t.eq(n, best[row.character .. "/" .. w] or 0, row.character .. "/" .. w) end
    end
    local sum = 0
    for k, n in pairs(s) do if k:match("^dmg_") then sum = sum + n end end
    t.eq(sum, damage, "todo el daño cuenta")
    local most = 0
    for _, n in pairs(losses) do most = math.max(most, n) end
    t.eq(b.nemesis_wins, most)
end

function S.test_trofeos_jefes_y_aspectos()
    local tr = { bosses = Stats.boss_trophies({ boss_capitan = 2 }),
        cosmetics = require("src.rules.unlocks").collection({ hat_bombin = true }) }
    t.eq(#tr.bosses, #Rivals.bosses.order)
    t.eq(tr.bosses[1].id, "capitan"); t.eq(tr.bosses[1].wins, 2); t.eq(tr.bosses[2].wins, 0)
    t.eq(#tr.cosmetics, #Cosmetics.list)
    t.eq(tr.cosmetics[1].id, "hat_bombin"); t.eq(tr.cosmetics[1].unlocked, true)
    t.eq(tr.cosmetics[2].unlocked, false)
    t.eq(TrophiesView.boss_line(tr.bosses[1]), "Vencido 2 veces")
    t.eq(TrophiesView.boss_line(tr.bosses[2]), "Sin vencer")
    t.eq(TrophiesView.cosmetic_line(tr.cosmetics[1]), "Bombín")
    t.truthy(TrophiesView.cosmetic_line(tr.cosmetics[2]):find("jefe", 1, true), "lo que pide")
    t.eq(TrophiesView.count_line(tr.cosmetics), "Aspectos: 1 de " .. #Cosmetics.list)
end

function S.test_intento_diario_reglas()
    local seed = Daily.seed_of(2026, 12, 10)
    t.eq(Daily.can_play(nil, seed), true)
    t.eq(Daily.can_play({}, seed), true)
    local r = Daily.start(seed)
    t.eq(Daily.can_play(r, seed), false, "un intento al día")
    t.eq(Daily.can_play(r, Daily.seed_of(2026, 12, 11)), true, "al día siguiente, otro")
    local done = Daily.finish(r, seed, 4)
    t.eq(done.streak, 4); t.eq(done.done, 1); t.eq(r.done, 0, "no modifica")
    local other = Daily.start(Daily.seed_of(2026, 12, 11))
    t.eq(Daily.finish(other, seed, 9), other, "un resultado de otro día no pisa el de hoy")
end

function S.test_final_guarda_numeros_y_desafio_y_la_practica_no_cuenta()
    with_tmp(function()
        -- práctica ganada: nada se guarda
        local p = Run.new("chico", "revolver", 3, "practice", { rival = "forastero" })
        p.phase, p.result = "over", "won"
        Final:enter(p, 1)
        t.eq(love.filesystem.getInfo(TMP), nil, "la práctica no escribe")
        t.eq(Final:unlock_line(), nil)
        -- racha PvE perdida
        local run = bot_run("tahur", "revolver", 5)
        Final:enter(run, 1)
        local s = Save.load_progress().stats
        t.eq(s.games, 1)
        t.eq(s["loss_" .. run.rival_id], 1)
        t.eq(s[Stats.best_key("tahur", "revolver")] or 0, run.streak)
        -- desafío del día: el intento empieza en la selección y el final guarda el resultado
        local date = { 2026, 12, 10 }
        local sel = view(Select, 1, nil, "daily", { date = date })
        t.eq(sel.daily_open, true)
        local go = capture(function() sel:keypressed("return") end)
        t.eq(go.screen, LoadView)
        local key = Daily.seed_of(2026, 12, 10)
        t.eq(Save.load_progress().daily.date, nil, "empezar no gasta el intento (Spec 008 R2.3)")
        local daily = go.args[1]
        t.eq(daily.seed, key)
        capture(function() view(LoadView, daily, 1):close() end)
        local d = Save.load_progress().daily
        t.eq(d.date, key); t.eq(d.done, 0, "cerrar la primera carga gasta el intento (D-092)")
        Bot.play_duel(daily.duel)
        capture(function() DuelView.continue({ run = daily, seed = 1 }) end)
        daily.phase, daily.result, daily.streak, daily.rival_id = "over", "lost", 3, "cuatrero"
        Final:enter(daily, 1)
        d = Save.load_progress().daily
        t.eq(d.done, 1); t.eq(d.streak, 3)
        t.eq(Save.load_progress().stats.games, 2, "el desafío cuenta en tus números")
        -- el mismo día ya no se puede empezar otro
        sel = view(Select, 1, nil, "daily", { date = date })
        t.eq(sel.daily_open, false)
        t.eq(capture(function() sel:keypressed("return") end), nil, "no empieza otro")
        t.truthy(sel:daily_done_line():find("3 duelos", 1, true), sel:daily_done_line())
        -- al día siguiente sí
        sel = view(Select, 1, nil, "daily", { date = { 2026, 12, 11 } })
        t.eq(sel.daily_open, true)
    end)
end

function S.test_intento_a_medias_cuenta()
    with_tmp(function()
        local sel = view(Select, 1, nil, "daily", { date = { 2026, 1, 2 } })
        local go = capture(function() sel:keypressed("return") end)
        local run = go.args[1]
        capture(function() view(LoadView, run, 1):close() end)
        Bot.play_duel(run.duel)
        capture(function() DuelView.continue({ run = run, seed = 1 }) end)
        sel = view(Select, 1, nil, "daily", { date = { 2026, 1, 2 } })
        t.eq(sel.daily_open, false)
        t.truthy(sel:daily_done_line():find("a medias", 1, true))
    end)
end

function S.test_pizarra_y_pared_se_abren_desde_el_polvorin_y_vuelven()
    with_tmp(function()
        Save.save_progress({ best = {}, unlocked = { hat_bombin = true }, equipped = {},
            stats = { games = 4, boss_capitan = 1, bosses = 1 } })
        for key, mod in pairs({ ["3"] = StatsView, ["6"] = TrophiesView }) do
            local go = capture(function() view(Polvorin, 7):keypressed(key) end)
            t.eq(go and go.screen, mod, "tecla " .. key)
            t.eq(go.args[1], 7, "lleva la semilla")
            local v = view(mod, 7)
            for _, k in ipairs({ "backspace", "return" }) do
                local back = capture(function() v:keypressed(k) end)
                t.eq(back.screen, Polvorin)
                t.eq(back.args[2], mod.ZONE, "vuelve con su zona marcada")
            end
            t.eq(capture(function() v:keypressed("x") end), nil)
            local b = mod.BACK
            t.eq(capture(function() v:mousepressed((b.x + 2) * 2, (b.y + 2) * 2, 1) end).screen, Polvorin)
        end
        t.eq(view(StatsView, 7).board.games, 4, "lee el guardado")
        local tr = view(TrophiesView, 7).trophies
        t.eq(tr.bosses[1].wins, 1); t.eq(tr.cosmetics[1].unlocked, true)
        t.eq(view(Polvorin, 7, 6).sel, 6)
        t.eq(view(Polvorin, 7, 99).sel, 1)
    end)
end

function S.test_guardado_conserva_las_estadisticas()
    with_tmp(function()
        local s = Stats.record({}, { character = "juana", weapon = "gatling", streak = 3, bosses = {},
            lost_to = "maton", damage = tally({ { "punta_hueca", 5 } }) })
        local p = Save.load_progress()
        p.stats = s
        p.daily = Daily.finish(Daily.start(20261210), 20261210, 2)
        t.truthy(Save.save_progress(p))
        local back = Save.load_progress()
        for k, n in pairs(s) do t.eq(back.stats[k], n, k) end
        t.eq(back.daily.date, 20261210); t.eq(back.daily.streak, 2); t.eq(back.daily.done, 1)
    end)
end

return S
