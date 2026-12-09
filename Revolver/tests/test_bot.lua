local t = require("tests.t")
local Bot = require("src.rules.bot")
local Sim = require("src.rules.sim")
local Characters = require("src.data.characters")
local S = {}

function S.test_bot_termina_partidas_de_cada_personaje()
    for _, id in ipairs(Characters.sim_order) do
        for seed = 1, 30 do
            local s = Bot.play_run(id, seed)
            t.eq(s.result, "lost", "la racha acaba en derrota: " .. id)
            t.truthy(s.player_turns > 0, "turnos")
            t.truthy(s.duels_won >= 0, "duelos ganados")
            t.eq(s.duels, s.duels_won + 1, "duelos jugados = racha + el perdido")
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
    t.eq(d.spins_left, d.weapon.voluntary_spins - 1, "gira con vacía")
    local d2 = Duel.new(def, rival, 3)
    d2.player.cylinder.pointer = 2 -- plomo
    Bot.player_step(d2)
    t.eq(d2.spins_left, d2.weapon.voluntary_spins, "no gira con plomo")
end

local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Run = require("src.rules.run")

function S.test_bot_carga_valida_de_cada_personaje()
    for _, id in ipairs(Characters.sim_order) do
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
        Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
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
    for _, id in ipairs(Characters.sim_order) do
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
    t.eq(#report, #Characters.sim_order, "todos los personajes, también los bloqueados (R9.2)")
    for i, r in ipairs(report) do
        t.eq(r.id, Characters.sim_order[i])
        t.eq(r.games, 20)
        t.truthy(r.avg_streak >= 0 and r.avg_streak <= r.max_streak, "racha media y máxima")
        t.truthy(r.avg_turns > 0, "turnos medios")
        t.truthy(r.avg_damage_per_turn >= 0, "daño por turno")
        t.eq(r.duels, 20 + math.floor(r.avg_streak * 20 + 0.5), "duelos jugados = rachas + una derrota por partida")
        t.truthy(r.avg_duel_turns > 0, "turnos por duelo")
        t.truthy(r.reloads_per_duel > 0, "recargas por duelo " .. r.id)
        t.truthy(r.max_shot > 0 and r.max_shot_bullet and r.max_shot_seed, "mayor daño en un disparo")
    end
    t.truthy(#Sim.format(report) > 0, "formato")
    local again = Sim.run(20)
    for i = 1, #report do
        t.eq(again[i].avg_streak, report[i].avg_streak, "reproducible")
        t.eq(again[i].max_shot, report[i].max_shot, "mayor daño reproducible")
    end
end

-- R9.1: recarga voluntaria del bot cuando el escudo del rival absorbería la bala actual.
local Duel = require("src.rules.duel")
local Rivals = require("src.data.rivals")

local function plain_duel(trait, bandolier)
    local def = { name = "x", hp = 10, trait = trait,
        bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" },
        bandolier = bandolier or { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "fogueo" } }
    local d = Duel.new(def, Rivals.forastero, 4)
    if d:can_choose_spin() then d:player_choose_spin(1) end
    return d
end

function S.test_bot_quiere_recargar_si_el_escudo_absorbe_la_bala()
    local d = plain_duel()
    t.eq(Bot.want_reload(d), false, "sin escudo dispara")
    d.rival.shield = 1
    t.eq(Bot.want_reload(d), false, "Plomo (2) supera escudo 1")
    d.rival.shield = 2
    t.eq(Bot.want_reload(d), true, "Plomo (2) contra escudo 2")
    d.player.next_bonus = 2
    t.eq(Bot.want_reload(d), false, "con bonus de Rebote sí hace daño")
    d.player.next_bonus = 0
    -- Solo una bala útil en la cartuchera: no recarga.
    local d2 = plain_duel(nil, { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" })
    d2.rival.shield = 3
    t.eq(Bot.want_reload(d2), true, "seis Plomos")
    local d3 = Duel.new({ name = "x", hp = 10, bullets = { "plomo", false, false, false, false, false },
        bandolier = { "plomo", "fogueo", "fogueo" } }, Rivals.forastero, 4)
    d3.player.cylinder.pointer = 1
    d3.rival.shield = 3
    t.eq(Bot.want_reload(d3), false, "una sola bala útil")
    -- Fuego y Rebote siempre hacen algo.
    local d4 = Duel.new({ name = "x", hp = 10, bullets = { "fuego", "rebote", "plomo", "plomo", "plomo", "plomo" } },
        Rivals.forastero, 4)
    d4.rival.shield = 5
    d4.player.cylinder.pointer = 1
    t.eq(Bot.want_reload(d4), false, "Fuego")
    d4.player.cylinder.pointer = 2
    t.eq(Bot.want_reload(d4), false, "Rebote")
end

function S.test_bot_recarga_con_la_regla_de_carga_y_pierde_el_turno()
    local d = plain_duel()
    d.rival.shield = 3
    local ev = Bot.player_step(d)
    local reload
    for _, e in ipairs(ev) do if e.type == "reload" then reload = e end end
    t.truthy(reload, "recarga")
    t.eq(reload.forced, false, "voluntaria")
    local want = Bot.load(d.player.bandolier, nil, 6)
    for slot = 1, 6 do t.eq(reload.bullets[slot], want[slot], "carga del bot " .. slot) end
    t.eq(d.phase, "rival", "pierde el turno")
    t.eq(d.player.cylinder:live_count(), 6, "tambor lleno")
end

function S.test_bot_tahur_elige_tras_recargar()
    local d = plain_duel("choose_spin")
    d.rival.shield = 3
    local ev = Bot.player_step(d)
    local kinds = {}
    for _, e in ipairs(ev) do kinds[#kinds + 1] = e.type end
    local s = table.concat(kinds, ",")
    t.truthy(s:find("reload,spin_options,spin", 1, true), "recarga, opciones y elección: " .. s)
    t.eq(d.phase, "rival")
end

function S.test_bot_viuda_solo_recarga_obligatoria_y_sigue_jugando()
    local forced = 0
    for seed = 1, 30 do
        local run = Run.new("viuda", seed)
        Bot.load_and_spin(run)
        local ev = Bot.play_duel(run.duel)
        for i, e in ipairs(ev) do
            if e.type == "reload" and e.who == "player" then
                t.eq(e.forced, true, "La Viuda no recarga por voluntad")
                forced = forced + 1
            end
        end
        local d = plain_duel("free_forced_reload")
        d.rival.shield = 3
        t.eq(Bot.want_reload(d), false, "con escudo tampoco")
    end
    t.truthy(forced > 0, "alguna recarga obligatoria")
end

function S.test_bot_recarga_tambien_por_voluntad_en_partidas()
    local voluntary = 0
    for seed = 1, 40 do
        local run = Run.new("chico", seed)
        Bot.load_and_spin(run)
        for _, e in ipairs(Bot.play_duel(run.duel)) do
            if e.type == "reload" and e.who == "player" and not e.forced then voluntary = voluntary + 1 end
        end
    end
    t.truthy(voluntary > 0, "alguna recarga voluntaria")
end

-- Spec 004, tarea 8: decisiones del bot en cada evento. La partida se pone en fase "event" a mano
-- con el evento que se quiere probar (las elecciones pasan por run:choose_event de verdad).
local function event_run(id, offer, bandolier, hp)
    local run = Run.new("chico", 1)
    run.bandolier = Bandolier.new(bandolier)
    run.hp = hp or run.hp
    run.phase = "event"
    run.event = { id = id, offer = offer }
    return run
end

function S.test_bot_vendedor_cambia_si_mejora()
    local run = event_run("vendedor", { "dinamita", "fuego", "esquiva", "plata" },
        { "plomo", "plomo", "plomo", "plomo", "fogueo", "fogueo", "rebote" })
    local c = Bot.event_choice(run)
    t.eq(#c.swaps, 2, "hasta 2 cambios")
    t.eq(c.swaps[1].give, 6); t.eq(c.swaps[1].take, 1, "la mejor oferta por el último Fogueo")
    t.eq(c.swaps[2].give, 5); t.eq(c.swaps[2].take, 2)
    Bot.choose_event(run)
    t.eq(run.phase, "reward")
    t.eq(run.bandolier:count("fogueo"), 0, "salen los Fogueos")
    t.eq(run.bandolier:list()[6], "dinamita", "en su sitio")
    -- Nada mejora: pasa sin tocar la cartuchera.
    local strong = { "dinamita", "dinamita", "dinamita", "dinamita", "dinamita", "dinamita" }
    local run2 = event_run("vendedor", { "plomo", "esquiva", "whisky", "rebote" }, strong)
    t.eq(Bot.event_choice(run2), nil, "pasa")
    Bot.choose_event(run2)
    t.eq(run2.phase, "reward"); t.eq(run2.bandolier:count("dinamita"), 6)
end

function S.test_bot_diligencia_asalta_con_salud_y_si_no_coge_una()
    local list = { "plomo", "plomo", "plomo", "plomo", "fogueo", "fogueo", "rebote", "plomo", "plomo" }
    local run = event_run("diligencia", { "dinamita", "fuego", "plata" }, list, Bot.ROB_ABOVE + 1)
    local c = Bot.event_choice(run)
    t.eq(c.rob, true, "asalta con salud > 6")
    t.eq(#c.discards, 2, "9 + 3 - 10 = 2 salen")
    Bot.choose_event(run)
    t.eq(run.hp, Bot.ROB_ABOVE + 1 - 3, "paga 3")
    t.eq(run.bandolier:size(), 10); t.eq(run.bandolier:count("fogueo"), 0, "salen los Fogueos")
    local run2 = event_run("diligencia", { "rebote", "dinamita", "plata" }, list, Bot.ROB_ABOVE)
    local c2 = Bot.event_choice(run2)
    t.eq(c2.rob, nil, "con 6 no asalta")
    t.eq(c2.take, 2, "coge la mejor"); t.eq(c2.discard, nil, "no está llena")
    Bot.choose_event(run2)
    t.eq(run2.hp, Bot.ROB_ABOVE); t.eq(run2.bandolier:count("dinamita"), 1)
end

function S.test_bot_saloon_cura_con_poca_salud_y_si_no_bonus()
    local list = { "esquiva", "plomo", "dinamita", "plomo", "fogueo", "plomo" }
    local run = event_run("saloon", nil, list, Bot.HEAL_BELOW - 1)
    t.eq(Bot.event_choice(run).heal, true, "cura con salud < 6")
    Bot.choose_event(run)
    t.eq(run.hp, Bot.HEAL_BELOW - 1 + 3, "cura 3")
    local run2 = event_run("saloon", nil, list, Bot.HEAL_BELOW)
    t.eq(Bot.event_choice(run2).bonus, "dinamita", "+1 a su mejor bala")
    Bot.choose_event(run2)
    t.eq(run2.hp, Bot.HEAL_BELOW - 2, "paga 2")
    t.eq(run2.bonus_next_duel.bullet_id, "dinamita")
    -- Esquiva no admite +1: con solo Esquiva y Plomo elige Plomo.
    local run3 = event_run("saloon", nil, { "esquiva", "plomo", "plomo", "plomo", "plomo", "plomo" }, 8)
    t.eq(Bot.event_choice(run3).bonus, "plomo")
end

function S.test_bot_enterrador_quita_la_peor_con_mas_de_7()
    local run = event_run("enterrador", nil, { "plomo", "fogueo", "plomo", "rebote", "fogueo", "plomo", "plomo", "plomo" })
    t.eq(Bot.event_choice(run).remove, 5, "la peor (último Fogueo)")
    Bot.choose_event(run)
    t.eq(run.bandolier:size(), 7); t.eq(run.bandolier:count("fogueo"), 1)
    local run2 = event_run("enterrador", nil, { "plomo", "fogueo", "plomo", "rebote", "fogueo", "plomo", "plomo" })
    t.eq(Bot.event_choice(run2), nil, "con 7 no quita")
    Bot.choose_event(run2)
    t.eq(run2.phase, "reward"); t.eq(run2.bandolier:size(), 7)
end

-- En partidas reales el bot elige en eventos de los 4 tipos y nunca hace una elección no válida
-- (Bot.choose_event usa assert).
function S.test_bot_elige_en_eventos_de_partidas()
    local seen, chosen = {}, 0
    for seed = 1, 40 do
        local run = Run.new("chico", seed)
        local guard = 0
        while run.phase ~= "over" and guard < 30 do
            guard = guard + 1
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            run:finish_duel()
            if run.phase == "event" then
                seen[run:event_info().id] = true
                if Bot.event_choice(run) then chosen = chosen + 1 end
                Bot.choose_event(run)
                t.eq(run.phase, "reward")
            end
            if run.phase == "reward" then Bot.choose_reward(run) end
        end
    end
    for _, id in ipairs({ "vendedor", "diligencia", "saloon", "enterrador" }) do t.truthy(seen[id], "evento " .. id) end
    t.truthy(chosen > 0, "alguna elección real")
end

-- R7.1: estadísticas de rachas con pocas partidas, comprobadas contra las partidas sueltas.
function S.test_sim_estadisticas_de_rachas()
    local n = 9
    local report = Sim.run(n)
    for _, r in ipairs(report) do
        local list, boss, over, lost = {}, 0, 0, {}
        for seed = 1, n do
            local s = Bot.play_run(r.id, seed).duels_won
            list[#list + 1] = s
            if s >= 5 then boss = boss + 1 end
            if s > 20 then over = over + 1 end
            lost[s + 1] = (lost[s + 1] or 0) + 1
        end
        table.sort(list)
        t.eq(r.median_streak, list[5], "mediana de 9 = la 5ª " .. r.id)
        t.eq(r.max_streak, list[n], "máxima")
        t.eq(r.past_boss1, boss, "pasan del duelo 5")
        t.eq(r.over20, over, "más de 20")
        t.eq(r.deadliest_count, lost[r.deadliest_duel], "duelo con más derrotas")
        for duel, c in pairs(lost) do
            t.truthy(c < r.deadliest_count or (c == r.deadliest_count and duel >= r.deadliest_duel), "es el máximo")
        end
    end
    -- Número par: media de las dos centrales.
    local even = Sim.run(2)
    for _, r in ipairs(even) do
        local a, b = Bot.play_run(r.id, 1).duels_won, Bot.play_run(r.id, 2).duels_won
        t.eq(r.median_streak, (a + b) / 2, "mediana de 2")
    end
    local text = Sim.format(report, Sim.run(n, true))
    t.truthy(text:find("racha mediana", 1, true), "informa la mediana")
    t.truthy(text:find("bot aleatorio", 1, true), "y la comparación")
end

-- Bot aleatorio: termina, es determinista y juega distinto que el bot.
function S.test_bot_aleatorio()
    local differs = false
    for _, id in ipairs(Characters.sim_order) do
        for seed = 1, 15 do
            local a = Bot.play_run(id, seed, true)
            local b = Bot.play_run(id, seed, true)
            t.eq(a.result, "lost"); t.eq(a.duels, a.duels_won + 1)
            t.eq(a.duels_won, b.duels_won, "determinista"); t.eq(a.damage_dealt, b.damage_dealt)
            t.eq(a.player_turns, b.player_turns)
            local c = Bot.play_run(id, seed)
            if c.damage_dealt ~= a.damage_dealt or c.player_turns ~= a.player_turns then differs = true end
        end
    end
    t.truthy(differs, "el aleatorio juega distinto")
    local r1, r2 = Sim.run(10, true), Sim.run(10, true)
    for i = 1, #r1 do t.eq(r1[i].avg_streak, r2[i].avg_streak, "sim aleatoria reproducible") end
end

-- R9.4: el mayor daño en un disparo nunca supera el daño total y viene de una bala.
function S.test_mayor_dano_en_un_disparo()
    for _, id in ipairs(Characters.sim_order) do
        for seed = 1, 20 do
            local s = Bot.play_run(id, seed)
            t.truthy(s.max_shot <= s.damage_dealt, "no supera el total")
            if s.max_shot > 0 then t.truthy(Bot.VALUE[s.max_shot_bullet], "bala conocida") end
        end
    end
end

-- Spec 006, tarea 9 (R3.4): el bot juega las 4 armas y la simulación informa por personaje y arma.
local Weapons = require("src.data.weapons")

local function S_extend(name, fn) S[name] = fn end

S_extend("test_bot_juega_las_4_armas_con_cada_personaje", function()
    for _, wid in ipairs(Weapons.order) do
        for _, id in ipairs(Characters.sim_order) do
            for seed = 1, 8 do
                local a = Bot.play_run(id, seed, false, wid)
                t.eq(a.result, "lost", wid .. " " .. id)
                t.eq(a.duels, a.duels_won + 1, "duelos " .. wid)
                t.truthy(a.player_turns > 0, "turnos " .. wid)
                local b = Bot.play_run(id, seed, false, wid)
                t.eq(a.duels_won, b.duels_won, "determinista " .. wid .. " " .. id)
                t.eq(a.damage_dealt, b.damage_dealt); t.eq(a.player_turns, b.player_turns)
                local r = Bot.play_run(id, seed, true, wid) -- el aleatorio también termina
                t.eq(r.result, "lost", "aleatorio " .. wid)
            end
        end
    end
    -- Sin arma, la del revólver: los mismos números que antes.
    local a, b = Bot.play_run("chico", 3), Bot.play_run("chico", 3, false, "revolver")
    t.eq(a.duels_won, b.duels_won); t.eq(a.damage_dealt, b.damage_dealt)
end)

S_extend("test_bot_dispara_los_dos_canos", function()
    local def = { name = "x", hp = 10, bullets = { "plomo", "plomo" }, bandolier = { "plomo", "plomo", "plomo" } }
    local seen2 = false
    for seed = 1, 20 do
        local d = Duel.new(def, { name = "r", hp = 100, bullets = {} }, seed, Weapons.shotgun)
        local ahead = d.player.cylinder:live_ahead()
        local ev = Bot.player_step(d)
        local fires = 0
        for _, e in ipairs(ev) do if e.type == "fire" and e.who == "player" then fires = fires + 1 end end
        t.eq(fires, ahead, "dispara todos los caños que tiene por delante")
        if fires == 2 then seen2 = true end
    end
    t.truthy(seen2, "alguna vez los dos")
    -- Con armas sin elección, el disparo del arma.
    local d = Duel.new({ name = "x", hp = 10, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } },
        Rivals.forastero, 1)
    t.eq(Bot.shots(d), nil)
end)

S_extend("test_bot_no_recarga_por_voluntad_si_cuesta_mas_de_un_turno_o_dispara_varias", function()
    local def = { name = "x", hp = 10, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" },
        bandolier = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "fogueo" } }
    for _, wid in ipairs({ "gatling", "shotgun" }) do
        local d = Duel.new(def, Rivals.forastero, 4, Weapons[wid])
        d.rival.shield = 5
        t.eq(Bot.want_reload(d), false, wid .. ": con escudo no recarga por voluntad")
    end
    local d = Duel.new(def, Rivals.forastero, 4, Weapons.carbine)
    d.rival.shield = 5
    t.eq(Bot.want_reload(d), true, "carabina: una bala y un turno, sí")
end)

S_extend("test_bot_carga_repartida_por_rafagas", function()
    local b = Bandolier.new({ "dinamita", "fuego", "rebote", "plomo", "plomo", "fogueo", "fogueo" })
    local load = Bot.load(b, nil, 12, 3)
    t.eq(#load, 12)
    -- 7 balas en 3 ráfagas: la mejor de cada ráfaga primero y las vacías al final.
    t.eq(table.concat({ tostring(load[1]), tostring(load[4]), tostring(load[7]) }, ","), "dinamita,fuego,rebote")
    -- Empezando en la recámara 11 (recarga sin giro): la misma secuencia, desde la 11.
    local rot = Bot.load(b, nil, 12, 3, 11)
    t.eq(rot[11], "dinamita"); t.eq(rot[2], "fuego"); t.eq(rot[5], "rebote"); t.eq(rot[6], false)
    local fog = 0
    for v = 0, 2 do
        for j = 1, 3 do if load[v * 3 + j] == "fogueo" then fog = fog + 1 end end
    end
    t.eq(fog, 2)
    for slot = 8, 12 do t.eq(load[slot], false, "vacía " .. slot) end
    t.truthy(Loadout.from_data(b, load):is_valid(), "válida")
    -- Con una recámara por disparo, la carga de siempre.
    local one = Bot.load(b, nil, 6, 1)
    local base = Bot.load(b, nil, 6)
    for slot = 1, 6 do t.eq(one[slot], base[slot]) end
end)

S_extend("test_sim_por_personaje_y_arma", function()
    local report = Sim.run(6, false, Weapons.order)
    t.eq(#report, #Weapons.order * #Characters.sim_order, "una entrada por personaje y arma")
    local seen = {}
    for _, r in ipairs(report) do
        t.truthy(Weapons[r.weapon] and r.weapon_name == Weapons[r.weapon].name, "arma en la entrada")
        seen[r.id .. "/" .. r.weapon] = true
        local list = {}
        for seed = 1, 6 do list[seed] = Bot.play_run(r.id, seed, false, r.weapon).duels_won end
        table.sort(list)
        t.eq(r.median_streak, (list[3] + list[4]) / 2, "mediana " .. r.id .. " " .. r.weapon)
    end
    for _, w in ipairs(Weapons.order) do
        for _, id in ipairs(Characters.sim_order) do t.truthy(seen[id .. "/" .. w], id .. "/" .. w) end
    end
    local text = Sim.format_matrix(report)
    for _, w in ipairs(Weapons.order) do t.truthy(text:find(Weapons[w].name, 1, true), "columna " .. w) end
    t.truthy(text:find("relación", 1, true), "relación mejor/peor")
    t.truthy(#Sim.format(report, Sim.run(6, true, Weapons.order)) > 0, "formato con comparación")
    -- Por defecto, solo el revólver (informe de siempre).
    local def = Sim.run(3)
    t.eq(#def, #Characters.sim_order); t.eq(def[1].weapon, Weapons.default)
end)

S_extend("test_sim_relacion_mejor_peor", function()
    local function rep(...)
        local out = {}
        for i, m in ipairs({ ... }) do out[i] = { median_streak = m, name = "p" .. i, weapon_name = "w" } end
        return out
    end
    local b = Sim.balance(rep(4, 8, 5))
    t.eq(b.ratio, 2); t.eq(b.ok, true); t.eq(b.best.median_streak, 8); t.eq(b.worst.median_streak, 4)
    t.eq(Sim.balance(rep(4, 8.5)).ok, false, "más del doble")
    t.eq(Sim.balance(rep(0, 1)).ok, false, "peor 0 y mejor > 0")
    t.eq(Sim.balance(rep(0, 0)).ok, true)
    t.eq(Sim.balance({}), nil)
end)

return S
