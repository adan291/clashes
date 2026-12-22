-- Spec 018 R5 (D-213): el bot valora la Esquiva, el Whisky y el Lazo según la situación al cargar y al
-- elegir recompensa. Heurística del bot (src/rules/bot.lua, números en src/data/bot.lua): no cambia
-- ninguna regla del juego, y el rival, el duelo y la carga sin contexto siguen con el valor fijo.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Sim = require("src.rules.sim")
local Run = require("src.rules.run")
local Bandolier = require("src.rules.bandolier")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local BotData = require("src.data.bot")
local S = {}
local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end
local function count(list, id)
    local n = 0
    for _, b in ipairs(list) do if b == id then n = n + 1 end end
    return n
end
-- Jugador con `load` y salud hp de max_hp; rival con `rival_load` (revólver los dos).
local function duel(load, rival_load, hp, max_hp)
    local d = Duel.new({ name = "J", hp = hp or 30, max_hp = max_hp or 30, bullets = load },
        { name = "R", hp = 1000, bullets = rival_load, behavior = "fixed" },
        1, Weapons.revolver, nil, Weapons.revolver)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end
local WEAK, STRONG = rep("fogueo", 6), rep("punta_hueca", 6) -- el rival no pega / pega 6
local function load(list, ctx, capacity)
    return Bot.load(Bandolier.new(list), nil, capacity or 4, 1, 1, true, Weapons.revolver, ctx)
end

function S.test_golpe_mas_fuerte_del_rival()
    t.eq(Bot.threat({ "plomo", "fogueo", false, "dinamita" }, Weapons.revolver), 6, "la mecha de la Dinamita pega 6")
    t.eq(Bot.threat({ "fogueo", false }, Weapons.revolver), 0, "sin balas que peguen")
    t.eq(Bot.threat({ "punta_hueca" }, Weapons.revolver), 6, "la Punta hueca sin escudo")
    t.eq(Bot.threat({ "plomo" }, Weapons.gatling), 2, "con el daño por arma de la Trilladora (-1)")
end

function S.test_contexto_del_duelo()
    local d = duel(rep("plomo", 6), STRONG, 20, 30)
    local ctx = Bot.context(d)
    t.eq(ctx.hit, 6); t.eq(ctx.hp, 20); t.eq(ctx.max_hp, 30); t.eq(ctx.missing, 10)
    t.eq(Bot.context(duel(rep("plomo", 6), STRONG, 30, 30)).missing, 0, "salud llena: no falta nada")
    t.eq(Bot.context(duel(rep("plomo", 6), STRONG, 30, 30), true).missing, BotData.heal.expect_loss,
        "en una recompensa se espera perder algo")
end

function S.test_contexto_de_la_partida()
    local run = Run.new("chico", "revolver", 3, "practice", { rival = "capitan" })
    local ctx = Bot.run_context(run)
    t.eq(ctx.hit, 6, "El Capitán del Riel lleva Punta hueca")
    t.eq(ctx.hp, run.hp)
    t.eq(Bot.run_context(run, nil, true).missing >= BotData.heal.expect_loss, true)
end

function S.test_sin_la_situacional_no_hay_contexto()
    local d = duel(rep("plomo", 6), STRONG)
    local run = Run.new("chico", "revolver", 3, "practice", { rival = "capitan" })
    local inside
    local ret = Bot.with_static(function()
        inside = { Bot.context(d), Bot.run_context(run) }
        return 7
    end)
    t.eq(ret, 7, "devuelve lo que devuelve fn")
    t.eq(inside[1], nil); t.eq(inside[2], nil)
    t.truthy(Bot.context(d), "y la restaura")
    local ok = pcall(Bot.with_static, function() error("x") end)
    t.eq(ok, false, "el error sigue siendo un error")
    t.truthy(Bot.context(d), "también restaura si fn falla")
end

function S.test_la_carga_mantiene_una_esquiva_si_el_rival_pega_fuerte()
    local list = { "plomo", "plomo", "plomo", "esquiva", "esquiva", "esquiva", "fogueo" }
    local strong = load(list, Bot.context(duel(rep("plomo", 6), STRONG)))
    local weak = load(list, Bot.context(duel(rep("plomo", 6), WEAK)))
    t.eq(count(strong, "esquiva"), 1, "contra un golpe de 6: una Esquiva, la segunda vale menos")
    t.eq(count(weak, "esquiva"), 0, "contra un rival que no pega: ninguna")
    t.eq(count(load(list, nil), "esquiva"), 1, "sin contexto, el valor fijo: una (2, igual que el Plomo)")
end

function S.test_la_carga_lleva_whisky_solo_si_falta_salud()
    local list = { "plomo", "plomo", "plomo", "whisky", "whisky", "fogueo" }
    local function with_hp(hp) return load(list, Bot.context(duel(rep("plomo", 6), rep("plomo", 6), hp, 30))) end
    t.eq(count(with_hp(30), "whisky"), 0, "con la salud llena no carga Whisky")
    t.eq(count(with_hp(10), "whisky"), 1, "con poca salud carga uno; el segundo curaría sobre lo que falta tras el primero")
    t.eq(count(load(list, nil, 5), "whisky"), 2, "sin contexto, el valor fijo (2): con 5 recámaras caben los dos")
end

function S.test_la_carga_lleva_lazo_si_el_golpe_a_negar_es_fuerte()
    local list = { "plomo", "plomo", "plomo", "lazo" }
    local strong = load(list, Bot.context(duel(rep("plomo", 6), STRONG)), 3)
    local weak = load(list, Bot.context(duel(rep("plomo", 6), WEAK)), 3)
    t.eq(count(strong, "lazo"), 1, "niega un golpe de 6")
    t.eq(count(weak, "lazo"), 0, "no hay golpe que negar: vale menos que el Plomo")
end

function S.test_la_recompensa_valora_esquiva_segun_el_rival_siguiente()
    local strong = Bot.context(duel(rep("plomo", 6), STRONG), true)
    local weak = Bot.context(duel(rep("plomo", 6), WEAK), true)
    local b = Bandolier.new({ "plomo", "plomo", "plomo", "plomo" })
    t.eq(Bot.pick_reward({ "esquiva", "fogueo" }, b, strong), "esquiva", "rival que pega fuerte")
    t.eq(Bot.pick_reward({ "esquiva", "fogueo" }, b, weak), "fogueo", "rival que no pega")
    t.eq(Bot.pick_reward({ "esquiva", "fogueo" }, b), "esquiva", "sin contexto, el valor fijo (2 frente a 1)")
    local con_esquiva = Bandolier.new({ "esquiva", "plomo", "plomo", "plomo" })
    t.eq(Bot.pick_reward({ "esquiva", "fogueo" }, con_esquiva, strong), "fogueo", "ya lleva una Esquiva")
end

function S.test_la_recompensa_cura_si_falta_salud_en_el_duelo_que_viene()
    local ctx = Bot.context(duel(rep("plomo", 6), rep("plomo", 6), 30, 30), true)
    local b = Bandolier.new({ "plomo", "plomo", "plomo", "plomo" })
    -- Con la salud llena cuenta como mínimo lo que se espera perder (data/bot.lua, heal.expect_loss).
    t.eq(Bot.pick_reward({ "whisky", "fogueo" }, b, ctx), "whisky", "se espera perder salud")
    t.eq(Bot.pick_reward({ "whisky", "doble" }, b, ctx), "doble", "pero una bala que pega vale más")
    local full = Bandolier.new({ "whisky", "whisky", "plomo", "plomo" })
    t.eq(Bot.pick_reward({ "whisky", "fogueo" }, full, ctx), "fogueo", "con dos Whisky ya no falta nada que curar")
end

function S.test_en_el_duelo_el_valor_sigue_siendo_el_fijo()
    local strong = duel(rep("esquiva", 6), STRONG, 10, 30)
    for _, id in ipairs({ "esquiva", "whisky", "lazo" }) do
        t.eq(Bot.duel_value(strong, id), Bot.value(id), "en el duelo, número fijo: " .. id)
        t.eq(Bot.duel_value(strong, id, "rival"), Bot.value(id), "y el rival también: " .. id)
    end
end

function S.test_el_informe_avisa_si_el_bot_juega_peor_que_el_aleatorio()
    local function entry(id, weapon, median)
        return { id = id, name = id, weapon = weapon, weapon_name = weapon, median_streak = median }
    end
    local bot = { entry("a", "gatling", 3), entry("b", "gatling", 7), entry("c", "shotgun", 5) }
    local random = { entry("a", "gatling", 4), entry("b", "gatling", 7), entry("c", "shotgun", 2) }
    local below = Sim.bot_below_random(bot, random)
    t.eq(#below, 1, "solo la combinación con la mediana del bot menor")
    t.eq(below[1].name, "a"); t.eq(below[1].median, 3); t.eq(below[1].random_median, 4)
    t.eq(#Sim.bot_below_random({ entry("a", "gatling", 4) }, { entry("a", "gatling", 4) }), 0, "empate: no avisa")
end

function S.test_las_partidas_del_bot_terminan_con_la_situacional()
    for _, weapon in ipairs({ "revolver", "shotgun", "gatling" }) do
        for _, id in ipairs(Characters.sim_order) do
            for seed = 1, 6 do
                local s = Bot.play_run(id, seed, false, weapon)
                t.eq(s.result, "lost", "la racha acaba: " .. id .. " " .. weapon)
            end
        end
    end
end
function S.test_premia_parejas_que_aun_no_tiene()
    local belt = Bandolier.new({ "lazo", "plomo" })
    local ctx = { weapon = Weapons.revolver }
    t.eq(Bot.pick_reward({ "doble", "punta_hueca" }, belt, ctx), "punta_hueca")
    belt:add("punta_hueca")
    t.eq(Bot.pick_reward({ "doble", "punta_hueca" }, belt, ctx), "doble")
end

function S.test_dos_tiempos_si_amenazan_con_matar()
    local belt = Bandolier.new({ "plomo", "plomo", "fogueo" })
    local function plan(hp, foe)
        return Bot.load(belt, nil, 2, 1, nil, false, Weapons.shotgun, { hp = hp, hit = 6, foe_hp = foe })
    end
    t.eq(plan(6, 12)[2], "fogueo")
    t.eq(plan(7, 12)[2], "plomo")
    t.eq(plan(6, 6)[2], "plomo")
end

function S.test_espera_el_dano_diferido_en_al_azar()
    for _, side in ipairs({ "player", "rival" }) do
        local draft = { pool = { "lazo", "esquiva" }, taken = {}, picks = { player = {}, rival = {} } }
        draft.picks[side][1] = "fuego"
        t.eq(Bot.draft_pick(draft, side, "chico", "shotgun"), 2)
        t.eq(Bot.draft_pick(draft, side, "chico", "revolver"), 1)
        local b = Bandolier.new({ "plomo", "dinamita", "esquiva" })
        t.eq(Bot.load(b, nil, 2, 1, nil, false, Weapons.shotgun)[2], "esquiva")
    end
end

function S.test_curva_del_camino()
    local r = require("src.data.rivals")
    t.eq(r.trampero.bullets[1], "lazo")
    t.eq(r.trampero.bullets[2], "punta_hueca")
    t.eq(r.trampero.bullets[3], "plomo")
    t.eq(r.trampero.bullets[4], "plomo")
    t.eq(r.juez.hp, 36)
end

return S
