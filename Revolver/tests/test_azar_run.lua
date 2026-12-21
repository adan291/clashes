-- Racha al azar de La Horca: sorteo, modo "azar" de Run, mejor marca y repetición (Spec 017 R6 a R10, R12).
local t = require("tests.t")
local Azar = require("src.rules.azar")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Draft = require("src.rules.draft")
local Bandolier = require("src.rules.bandolier")
local Rng = require("src.rules.rng")
local Replay = require("src.rules.replay")
local Session = require("src.session")
local Save = require("src.save")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Data = require("src.data.azar")
local Versions = require("src.data.versions")
local S = {}

-- El jugador elige como el bot.
local function pick_all(a)
    local guard = 0
    while not a.draft.done do
        guard = guard + 1
        assert(guard < 50, "la elección no termina")
        local i = Bot.draft_pick(a.draft, "player", a.player, a.weapon)
        assert(a:pick(i))
    end
end

-- Un duelo entero con el bot en los dos lados. Devuelve el Run terminado.
local function play(a)
    pick_all(a)
    local run = a:start_duel()
    Bot.load_and_spin(run)
    Bot.play_duel(run.duel)
    run:finish_duel()
    a:finish(run)
    return run
end

function S.test_los_personajes_son_distintos_y_de_la_seleccion()
    local order = {}
    for _, id in ipairs(Characters.order) do order[id] = true end
    for seed = 1, 200 do
        local a = Azar.new(seed)
        t.truthy(order[a.player], a.player); t.truthy(order[a.rival], a.rival)
        t.truthy(a.player ~= a.rival, "mismo personaje en los dos lados con la semilla " .. seed)
        t.truthy(a.player ~= "predicador" and a.rival ~= "predicador")
    end
end

function S.test_con_el_tiempo_salen_todas_las_armas_y_todos_los_personajes()
    local weapons, chars = {}, {}
    for seed = 1, 200 do
        local a = Azar.new(seed)
        weapons[a.weapon] = true; chars[a.player] = true; chars[a.rival] = true
    end
    for _, w in ipairs(Weapons.order) do t.truthy(weapons[w], "no sale " .. w) end
    for _, c in ipairs(Characters.order) do t.truthy(chars[c], "no sale " .. c) end
end

function S.test_el_arma_es_la_misma_para_los_dos_y_puede_estar_bloqueada()
    local a = Azar.new(3, { weapon = "gatling" })
    t.eq(a.weapon, "gatling")
    pick_all(a)
    local run = a:start_duel()
    t.eq(run.weapon_id, "gatling")
    t.eq(run.opponent.weapon, "gatling")
    t.eq(run.weapon, Weapons.gatling)
    t.eq(Weapons[run.opponent.weapon], Weapons.gatling)
    Bot.load_and_spin(run)
    t.eq(run.duel.player.cylinder:size(), Weapons.gatling.capacity)
    t.eq(run.duel.rival.cylinder:size(), Weapons.gatling.capacity)
    -- sin ningún desbloqueo guardado (la prueba parte de un guardado vacío) sale igualmente
    t.eq(Save.load_progress().best.chico, nil)
end

function S.test_cada_lado_lleva_la_base_mas_lo_que_eligio()
    for _, wid in ipairs(Weapons.order) do
        local w = Weapons[wid]
        local a = Azar.new(7, { weapon = wid })
        t.eq(#a.draft.picks.rival > 0, Data.first_pick == "rival")
        pick_all(a)
        local base, each = Draft.base(w), Draft.picks_each(w)
        local mine, theirs = a:bandolier_of("player"), a:bandolier_of("rival")
        t.eq(#mine, base + each, wid); t.eq(#theirs, base + each, wid)
        for i = 1, base do t.eq(mine[i], Data.base_bullet); t.eq(theirs[i], Data.base_bullet) end
        for i = 1, each do
            t.eq(mine[base + i], a.draft.picks.player[i])
            t.eq(theirs[base + i], a.draft.picks.rival[i])
        end
        local run = a:start_duel()
        t.eq(table.concat(run.bandolier:list(), ","), table.concat(mine, ","), "cartuchera del jugador " .. wid)
        -- la carga propuesta: la cartuchera en orden en las primeras recámaras
        for i = 1, w.capacity do t.eq(run.bullets[i], mine[i] or false, wid .. " recámara " .. i) end
    end
end

function S.test_salud_del_personaje_mas_la_del_arma_y_sin_extras_de_la_trilladora()
    local a = Azar.new(5, { weapon = "gatling" })
    pick_all(a)
    local run = a:start_duel()
    local w = Weapons.gatling
    t.eq(run.hp, Characters[a.player].hp + w.max_hp_mod)
    t.eq(run.opponent.hp, Characters[a.rival].hp + w.max_hp_mod)
    t.eq(run.bandolier:size(), Draft.base(w) + Draft.picks_each(w), "sin los start_extra de la Trilladora")
    t.eq(run.start.mode, "azar")
end

function S.test_el_rival_tiene_el_rasgo_de_su_personaje_y_carga_con_el_bot()
    local a = Azar.new(9, { weapon = "carbine" })
    pick_all(a)
    local w = Weapons.carbine
    local run = a:start_duel()
    t.eq(run.opponent.trait, Characters[a.rival].trait)
    t.eq(run.opponent.name, Characters[a.rival].name)
    t.eq(Characters[a.rival].trait ~= nil, true)
    local belt = Bandolier.new(a:bandolier_of("rival"), 13)
    local want = Bot.load(belt, Characters[a.rival], w.capacity, w.shots_per_fire, nil, w.circular, w)
    for i = 1, w.capacity do t.eq(run.opponent.bullets[i], want[i], "recámara " .. i) end
end

function S.test_sin_condicion_suceso_evento_ni_recompensa_y_el_generador_no_se_toca()
    for _, wid in ipairs(Weapons.order) do
        local a = Azar.new(12, { weapon = wid })
        pick_all(a)
        local run = a:start_duel()
        t.eq(run.opponent.condition, nil)
        t.eq(run.opponent.boss, false)
        t.eq(run:incident_allowed(), false)
        t.eq(run.rng:get_state(), Rng.new(run.seed):get_state(), "Run.new no saca números del generador")
        Bot.load_and_spin(run)
        t.eq(run.duel.incident, nil)
        Bot.play_duel(run.duel)
        run:finish_duel()
        t.eq(run.phase, "over"); t.eq(run.reward, nil); t.eq(run.event, nil)
        t.eq(run.streak, 0)
        t.truthy(run.result == "won" or run.result == "lost")
        t.eq(run.records, false)
    end
end

function S.test_ganar_suma_la_racha_y_sortea_otra_vez_y_perder_termina()
    local a = Azar.new(21)
    local first = { a.player, a.rival, a.weapon, table.concat(a.pool, ",") }
    local guard = 0
    while not a.over and guard < 60 do
        guard = guard + 1
        local before = a.streak
        local run = play(a)
        if run.result == "won" then
            t.eq(a.streak, before + 1)
            t.eq(a.over, false)
            t.eq(a.draft.done, false, "sorteo y elección nuevos")
            t.eq(#a.draft.picks.player, 0)
        else
            t.eq(a.over, true); t.eq(a.streak, before)
        end
    end
    t.truthy(a.over, "una racha con el bot acaba")
    t.truthy(a.streak >= 0)
    local err = select(2, pcall(a.start_duel, a))
    t.truthy(tostring(err):find("terminado", 1, true))
    t.truthy(first[1] ~= nil)
end

function S.test_start_duel_antes_de_acabar_la_eleccion_o_con_otro_run_falla()
    local a = Azar.new(2)
    t.eq(pcall(a.start_duel, a), false)
    pick_all(a)
    local run = a:start_duel()
    t.eq(pcall(a.start_duel, a), false, "ya ha empezado")
    t.eq(pcall(a.finish, a, run), false, "el duelo no ha terminado")
end

function S.test_lo_que_sale_queda_visto_para_la_armeria()
    local a = Azar.new(4)
    for _, id in ipairs(a.pool) do t.truthy(a.seen.bullet[id], id) end
    pick_all(a)
    local run = a:start_duel()
    for _, id in ipairs(a.pool) do t.truthy(run.seen.bullet[id], id) end
    Bot.load_and_spin(run)
    t.truthy(run.seen.weapon[a.weapon]) -- el arma queda vista al empezar el duelo (R2.3)
end

function S.test_la_mejor_marca_al_azar_se_guarda_aparte()
    local before = Save.load_progress()
    t.eq(before.azar_best or 0, 0)
    t.eq(Session.azar_best(0), false)
    t.eq(Session.azar_best(3), true)
    t.eq(Session.azar_best(2), false, "no baja")
    local p = Save.load_progress()
    t.eq(p.azar_best, 3)
    t.eq(p.pvp_best, before.pvp_best); t.eq(next(p.best), nil, "ninguna mejor racha de personaje")
    t.eq(next(p.unlocked), nil)
    t.eq(p.stats.games or 0, 0)
    -- fin de una partida al azar: ni estadísticas ni marcas de los modos de hoy
    local a = Azar.new(6)
    pick_all(a)
    local run = a:start_duel()
    Bot.load_and_spin(run)
    Bot.play_duel(run.duel)
    run:finish_duel()
    local out = Session.run_over(run)
    t.eq(out.new_best, false)
    p = Save.load_progress()
    t.eq(p.stats.games or 0, 0); t.eq(next(p.best), nil); t.eq(p.pvp_best, before.pvp_best)
    t.eq(Session.duel_won(run), false, "no guarda foto")
    -- abandonar guarda la racha que llevaba
    run.azar_streak = 5
    Session.abandon(run)
    t.eq(Save.load_progress().azar_best, 5)
end

function S.test_misma_semilla_y_mismas_acciones_dan_la_misma_racha()
    local a = Azar.new(33)
    for _ = 1, 3 do
        if not a.over then play(a) end
    end
    local b, step, why = Azar.replay(33, a.actions)
    t.truthy(b, tostring(step) .. " " .. tostring(why))
    t.eq(b.streak, a.streak); t.eq(b.over, a.over)
    t.eq(b.player, a.player); t.eq(b.rival, a.rival); t.eq(b.weapon, a.weapon)
    t.eq(table.concat(b.pool, ","), table.concat(a.pool, ","))
    t.eq(#b.actions, #a.actions)
    t.eq(b.rng:get_state(), a.rng:get_state())
    -- otra semilla no repite lo mismo
    local c = Azar.new(34)
    t.truthy(c.player ~= a.player or c.weapon ~= a.weapon or table.concat(c.pool, ",") ~= table.concat(a.pool, ","))
end

function S.test_una_accion_que_no_encaja_se_rechaza_con_su_paso()
    local a = Azar.new(41)
    pick_all(a)
    local actions = { { t = "pick", index = 99 } }
    local b, step = Azar.replay(41, actions)
    t.eq(b, nil); t.eq(step, 1)
    b, step = Azar.replay(41, { { t = "volar" } })
    t.eq(b, nil); t.eq(step, 1)
    b, step = Azar.replay(41, { { t = "duel", actions = {} } })
    t.eq(b, nil); t.eq(step, 1, "el duelo no puede empezar sin elegir")
end

function S.test_el_registro_de_un_duelo_se_repite_con_replay()
    local a = Azar.new(14)
    local run = play(a)
    local res, step, why = Replay.replay(run.start, run.actions)
    t.truthy(res, tostring(step) .. " " .. tostring(why))
    t.eq(res.phase, "over"); t.eq(res.result, run.result)
    t.eq(res.player_hp, run.duel.player.hp); t.eq(res.rival_hp, run.duel.rival.hp)
end

function S.test_con_el_bot_en_los_dos_lados_terminan_200_duelos_por_arma()
    for _, wid in ipairs(Weapons.order) do
        local done = 0
        for seed = 1, 200 do
            local a = Azar.new(seed, { weapon = wid })
            pick_all(a)
            local run = a:start_duel()
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            run:finish_duel()
            t.eq(run.phase, "over", wid .. " semilla " .. seed)
            done = done + 1
        end
        t.eq(done, 200)
    end
end

function S.test_las_reglas_suben_a_38_y_un_run_de_azar_entra_en_el_registro()
    t.truthy(Versions.rules >= 38)
    local a = Azar.new(1)
    pick_all(a)
    local run = a:start_duel()
    local log = Replay.log(run)
    t.eq(log.start.mode, "azar")
    t.truthy(Replay.check_versions(log, "log"))
end

-- Spec 018 R4 (D-212): palanca first_shooter del modo Al azar (src/data/azar.lua): vacía, empieza siempre el
-- jugador; con `shotgun = "rival"` (los datos de hoy) empieza el rival solo con la Recortada y solo aquí.
local function with_first_shooter(levers, f)
    local saved = Data.first_shooter
    Data.first_shooter = levers
    local ok, err = pcall(f)
    Data.first_shooter = saved
    if not ok then error(err, 0) end
end

local function first_turn_of(d)
    for _, e in ipairs(d.history) do
        if e.type == "turn" then return e end
    end
end

function S.test_first_shooter_de_los_datos_y_vacio()
    t.eq(Data.first_shooter.shotgun, "rival", "los datos de hoy: con la Recortada empieza el rival (D-212)")
    t.eq(Data.first_shooter.revolver, nil); t.eq(Data.first_shooter.carbine, nil); t.eq(Data.first_shooter.gatling, nil)
    with_first_shooter({}, function()
        for _, wid in ipairs(Weapons.order) do
            local a = Azar.new(5, { weapon = wid })
            pick_all(a)
            local run = a:start_duel()
            Bot.load_and_spin(run)
            t.eq(run.duel.first, "player", wid)
            t.eq(first_turn_of(run.duel).who, "player", wid)
        end
    end)
end
function S.test_en_al_azar_con_first_shooter_rival_empieza_el_rival_solo_con_esa_arma()
    with_first_shooter({ shotgun = "rival" }, function()
        for _, wid in ipairs(Weapons.order) do
            local a = Azar.new(5, { weapon = wid })
            pick_all(a)
            local run = a:start_duel()
            Bot.load_and_spin(run)
            local d = run.duel
            local expected = Data.first_shooter[wid] or "player"
            t.eq(d.first, expected, wid)
            t.eq(first_turn_of(d).who, expected, wid .. ": el primer turno")
            t.eq(d.phase, "player", wid)
            if expected == "rival" then
                t.eq(first_turn_of(d).turn, 1)
                t.eq(d.turn, 2, "tras el turno del rival, el del jugador")
                for _, act in ipairs(run.actions) do t.truthy(act.t ~= "rival", "el turno de apertura no va al registro") end
            else
                t.eq(d.turn, 1)
            end
        end
    end)
end

function S.test_en_los_otros_modos_la_recortada_la_empieza_el_jugador()
    with_first_shooter({ shotgun = "rival" }, function()
        for _, mode in ipairs({ "pve", "camino" }) do
            local run = Run.new("chico", "shotgun", 7, mode)
            assert(run:close_and_spin())
            t.eq(run.duel.first, "player", mode)
            t.eq(run.duel.turn, 1, mode)
        end
    end)
end

function S.test_el_duelo_al_azar_con_el_rival_primero_se_repite_igual()
    with_first_shooter({ shotgun = "rival" }, function()
        local a = Azar.new(14, { weapon = "shotgun" })
        local run = play(a)
        local res, step, why = Replay.replay(run.start, run.actions)
        t.truthy(res, tostring(step) .. " " .. tostring(why))
        t.eq(res.result, run.result); t.eq(res.player_hp, run.duel.player.hp); t.eq(res.rival_hp, run.duel.rival.hp)
        local b, bstep, bwhy = Azar.replay(14, a.actions, { weapon = "shotgun" })
        t.truthy(b, tostring(bstep) .. " " .. tostring(bwhy))
        t.eq(b.streak, a.streak)
    end)
end
function S.test_first_shooter_se_valida()
    local Validate = require("src.rules.validate")
    local function errors(first_shooter)
        local azar = {}
        for k, v in pairs(Data) do azar[k] = v end
        azar.first_shooter = first_shooter
        return table.concat(Validate.all({ azar = azar }), "\n")
    end
    t.eq(errors({ shotgun = "rival" }), "")
    t.truthy(errors({ shotgun = "nadie" }):find("first_shooter de 'shotgun'", 1, true))
    t.truthy(errors({ lanza = "rival" }):find("first_shooter nombra el arma 'lanza'", 1, true))
    t.truthy(errors("rival"):find("first_shooter debe ser una tabla", 1, true))
end
return S
