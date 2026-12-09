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

local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Run = require("src.rules.run")

function S.test_bot_carga_valida_de_cada_personaje()
    for _, id in ipairs(Characters.order) do
        local c = Characters[id]
        local b = Bandolier.new(c.bandolier)
        local load = Bot.load(b, c)
        t.eq(#load, 6, "6 recámaras")
        local lo = Loadout.from_data(b, load) -- error si no es válida
        t.truthy(lo:is_valid(), "válida " .. id)
        for slot = 1, 6 do t.truthy(load[slot], "llena " .. id .. " " .. slot) end
        t.eq(#b:list(), #c.bandolier, "no toca la cartuchera")
    end
    -- Menos de 6 balas: el resto vacío.
    local load = Bot.load(Bandolier.new({ "plomo", "fogueo" }), Characters.chico)
    t.eq(load[1], "plomo"); t.eq(load[2], "fogueo"); t.eq(load[3], false); t.eq(load[6], false)
end

function S.test_bot_chico_pone_la_mejor_en_la_recamara_1()
    local c = Characters.chico
    local b = Bandolier.new({ "plomo", "fogueo", "plomo", "dinamita", "rebote", "plomo", "fogueo", "fuego" })
    local load = Bot.load(b, c)
    t.eq(load[1], "dinamita", "mejor en la 1")
    for slot = 2, 6 do
        t.truthy(Bot.value(load[slot]) <= Bot.value(load[1]), "ninguna mejor que la 1")
    end
    -- Las que quedan fuera valen menos o igual que cualquiera cargada.
    local lo = Loadout.from_data(b, load)
    for _, out in ipairs(lo:left_out()) do
        for slot = 1, 6 do t.truthy(Bot.value(out) <= Bot.value(load[slot]), "fuera vale menos") end
    end
    -- En la partida: la carga cerrada es la del bot.
    local run = Run.new("chico", 5)
    Bot.load_and_spin(run)
    t.eq(run.phase, "duel")
    local want = Bot.load(run.bandolier, c)
    for slot = 1, 6 do t.eq(run.bullets[slot], want[slot], "recámara " .. slot) end
end

function S.test_bot_recompensa_con_cartuchera_llena()
    local full = Bandolier.new({ "plomo", "plomo", "fogueo", "plomo", "rebote", "fogueo", "plomo", "doble", "plomo", "plomo" })
    t.truthy(full:is_full(), "llena")
    local id, discard = Bot.pick_reward({ "rebote", "dinamita", "plata" }, full)
    t.eq(id, "dinamita")
    t.eq(discard, 6, "descarta la peor (último Fogueo)")
    -- Nada mejor que la peor: pasa.
    local strong = Bandolier.new({ "dinamita", "dinamita", "dinamita", "dinamita", "dinamita",
        "dinamita", "dinamita", "dinamita", "dinamita", "dinamita" })
    t.eq(Bot.pick_reward({ "rebote", "plata", "doble" }, strong), nil, "pasa")
    -- No llena: coge la mejor sin descarte.
    local id2, d2 = Bot.pick_reward({ "rebote", "fuego", "plata" }, Bandolier.new({ "plomo" }))
    t.eq(id2, "fuego"); t.eq(d2, nil)
    -- En una partida real con la cartuchera llena: la bala entra y sale la peor.
    for seed = 1, 60 do
        local run = Run.new("chico", seed)
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase == "reward" then
            while not run.bandolier:is_full() do run.bandolier:add("plomo") end
            local opts = run:reward_options()
            local pick, disc = Bot.pick_reward(opts, run.bandolier)
            local fog_before = run.bandolier:count("fogueo")
            Bot.choose_reward(run)
            t.eq(run.phase, "load")
            t.eq(run.bandolier:size(), 10, "sigue llena")
            t.truthy(pick and disc, "descarta")
            t.eq(run.bandolier:count("fogueo"), fog_before - 1, "sale un Fogueo")
            t.truthy(run.bandolier:count(pick) >= 1, "la nueva está en la cartuchera")
            Bot.load_and_spin(run)
            t.eq(run.phase, "duel")
            return
        end
    end
    error("ninguna semilla llegó a la recompensa")
end

function S.test_bot_carga_es_determinista()
    for _, id in ipairs(Characters.order) do
        for seed = 1, 20 do
            local a = Bot.play_run(id, seed)
            local b = Bot.play_run(id, seed)
            t.eq(a.result, b.result); t.eq(a.damage_dealt, b.damage_dealt); t.eq(a.damage_taken, b.damage_taken)
        end
        local b1 = Bandolier.new(Characters[id].bandolier)
        local l1, l2 = Bot.load(b1, Characters[id]), Bot.load(b1, Characters[id])
        for slot = 1, 6 do t.eq(l1[slot], l2[slot]) end
    end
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
