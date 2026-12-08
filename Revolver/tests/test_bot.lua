local t = require("tests.t")
local Bot = require("src.rules.bot")
local Sim = require("src.rules.sim")
local Characters = require("src.data.characters")
local S = {}

function S.test_bot_termina_partidas_de_cada_personaje()
    for _, id in ipairs(Characters.order) do
        for seed = 1, 30 do
            local s = Bot.play_run(id, seed)
            t.truthy(s.result == "won" or s.result == "lost", "resultado " .. id)
            t.truthy(s.player_turns > 0, "turnos")
            t.truthy(s.duels_won >= 0 and s.duels_won <= 2, "duelos ganados")
            if s.result == "won" then t.eq(s.duels_won, 2, "ganar = 2 duelos") end
        end
    end
end

function S.test_bot_es_determinista()
    local a = Bot.play_run("tahur", 7)
    local b = Bot.play_run("tahur", 7)
    t.eq(a.result, b.result)
    t.eq(a.player_turns, b.player_turns)
    t.eq(a.damage_dealt, b.damage_dealt)
    t.eq(a.damage_taken, b.damage_taken)
end

function S.test_bot_gira_con_recamara_vacia_y_no_con_buena()
    local Duel = require("src.rules.duel")
    local def = { name = "x", hp = 10, max_hp = 10, bullets = { false, "plomo", "plomo", "plomo", "plomo", "plomo" } }
    local rival = { name = "r", hp = 10, max_hp = 10, bullets = { "fogueo", "fogueo", "fogueo", "fogueo", "fogueo", "fogueo" } }
    local d = Duel.new(def, rival, 3)
    d.player.cylinder.pointer = 1 -- vacía
    Bot.player_step(d)
    t.eq(d.spins_left, Duel.SPINS_PER_DUEL - 1, "gira con vacía")
    local d2 = Duel.new(def, rival, 3)
    d2.player.cylinder.pointer = 2 -- plomo
    Bot.player_step(d2)
    t.eq(d2.spins_left, Duel.SPINS_PER_DUEL, "no gira con plomo")
end

function S.test_sim_informe()
    local report = Sim.run(20)
    t.eq(#report, #Characters.order)
    for _, r in ipairs(report) do
        t.eq(r.games, 20)
        t.truthy(r.win_rate >= 0 and r.win_rate <= 1, "tasa")
        t.truthy(r.avg_turns > 0, "turnos medios")
        t.truthy(r.avg_damage_per_turn >= 0, "daño por turno")
    end
    t.truthy(#Sim.format(report) > 0, "formato")
    local again = Sim.run(20)
    t.eq(again[1].wins, report[1].wins, "reproducible")
end

return S
