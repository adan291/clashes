-- Armería: lo visto y su guardado (Spec 017 R2 y R4, D-196 a D-199). Reglas puras y guardado.
local t = require("tests.t")
local Armeria = require("src.rules.armeria")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Save = require("src.save")
local Session = require("src.session")
local Weapons = require("src.data.weapons")

local S = {}

local TMP = "test_armeria_visto_tmp.txt"

local function with_tmp(content, f)
    love.filesystem.remove(TMP)
    if content then assert(love.filesystem.write(TMP, content)) end
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

local function keys(set)
    local out = {}
    for id in pairs(set) do out[#out + 1] = id end
    table.sort(out)
    return table.concat(out, ",")
end

-- Pestañas ----------------------------------------------------------------------------------

function S.test_las_pestanas_salen_de_los_datos()
    local _, bullets = Armeria.count(Armeria.empty(), "bullet")
    local _, weapons = Armeria.count(Armeria.empty(), "weapon")
    local _, combos = Armeria.count(Armeria.empty(), "combo")
    t.eq(bullets, 15); t.eq(weapons, #Weapons.order); t.eq(combos, 7)
    t.eq(Armeria.entries("bullet")[1], "plomo"); t.eq(Armeria.entries("bullet")[2], "fogueo")
    t.eq(Armeria.entries("combo")[#Armeria.entries("combo")], "cuenta_larga")
end

function S.test_ningun_id_se_repite_entre_las_tres_listas()
    local all = {}
    for _, kind in ipairs(Armeria.KINDS) do
        for _, id in ipairs(Armeria.entries(kind)) do
            t.eq(all[id], nil, "repetido: " .. id)
            all[id] = kind
        end
    end
end

function S.test_los_ids_de_los_datos_de_la_armeria_existen()
    local Data = require("src.data.armeria")
    local Bullets = require("src.data.bullets")
    for _, kind in ipairs({ "bullet", "weapon" }) do
        for _, id in ipairs(Data.start_seen[kind]) do
            t.truthy((kind == "bullet" and Bullets[id]) or Weapons[id], id)
        end
    end
    for id, c in pairs(Data.extra_combos) do
        for _, b in ipairs(c.seen_with) do t.truthy(Bullets[b], id .. ": " .. b) end
    end
end

-- Qué cuenta como visto ---------------------------------------------------------------------

function S.test_partida_nueva_solo_equipo_inicial()
    local run = Run.new("chico", "revolver", 5)
    t.eq(keys(run.seen.weapon), "revolver")
    t.eq(keys(run.seen.combo), "")
    t.eq(keys(run.seen.bullet), "fogueo,plomo")
    t.eq(run.seen.bullet.dinamita, nil)
end

function S.test_el_estado_visto_no_va_a_la_foto_ni_al_registro()
    local run = Run.new("chico", "revolver", 5)
    t.eq(run:to_data().seen, nil)
    t.eq(run.start.extra.seen, nil)
end

function S.test_una_oferta_marca_sus_balas()
    for seed = 1, 60 do
        local run = Run.new("chico", "revolver", seed)
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        if run.duel.winner == "player" then
            run:finish_duel()
            local offered = run.reward or {}
            t.truthy(#offered > 0, "hay oferta")
            for _, id in ipairs(offered) do t.eq(run.seen.bullet[id], true, "ofrecida: " .. id) end
            return
        end
    end
    error("ningún duelo ganado en 60 semillas")
end

function S.test_una_bala_que_dispara_cualquier_lado_queda_vista()
    local seen = Armeria.start(Armeria.empty())
    Armeria.note_events(seen, {
        { type = "fire", who = "rival", slot = 1, bullet = "dinamita" },
        { type = "fire", who = "player", slot = 2, bullet = "doble" },
    })
    t.eq(seen.bullet.dinamita, true); t.eq(seen.bullet.doble, true)
end

function S.test_un_clic_de_hueco_o_de_lazo_no_marca_nada()
    local seen = Armeria.start(Armeria.empty())
    Armeria.note_events(seen, {
        { type = "fire", who = "rival", slot = 1, bullet = nil },
        { type = "fire", who = "rival", slot = 2, bullet = "plata", lassoed = true },
        { type = "click", source = "rival", lasso = true },
    })
    t.eq(keys(seen.bullet), "fogueo,plomo")
end

function S.test_un_combo_del_rival_marca_el_combo()
    local seen = Armeria.start(Armeria.empty())
    Armeria.note_events(seen, { { type = "combo", who = "rival", combo = "nudo", slot = 3, neighbor_slot = 2 } })
    t.eq(seen.combo.nudo, true)
end

function S.test_una_carga_cerrada_marca_los_combos_que_monta()
    local seen = Armeria.start(Armeria.empty())
    Armeria.note_loadout(seen, { "fuego", "dinamita", false, false, false, false }, "revolver")
    t.eq(seen.combo.mecha_corta, true, "Fuego justo antes de Dinamita")
    -- Salto de plata: con el revólver sí; con la Recortada está quitado
    local a = Armeria.note_loadout(Armeria.empty(), { "plata", false, false, false, false, false }, "revolver")
    t.eq(a.combo.salto_plata, true)
    local b = Armeria.note_loadout(Armeria.empty(), { "plata", false }, "shotgun")
    t.eq(b.combo.salto_plata, nil, "la Recortada no tiene Salto de plata")
    -- combo propio: Cuenta atrás solo con la Carabina
    local c = Armeria.note_loadout(Armeria.empty(), { "dinamita", false, false, false, false, false, false, false }, "carbine")
    t.eq(c.combo.cuenta_atras, true)
    local d = Armeria.note_loadout(Armeria.empty(), { "dinamita", false, false, false, false, false }, "revolver")
    t.eq(d.combo.cuenta_atras, nil)
end

function S.test_cerrar_la_carga_en_una_partida_marca_el_combo()
    local run = Run.new("chico", "revolver", 5)
    run.bandolier:add("fuego"); run.bandolier:add("dinamita")
    local l = run:loadout()
    l:place(1, "fuego"); l:place(2, "dinamita")
    t.truthy(run:close_and_spin())
    t.eq(run.seen.combo.mecha_corta, true)
end

function S.test_la_cuenta_larga_aparece_al_ver_cierre_y_plata()
    local seen = Armeria.start(Armeria.empty())
    Armeria.note_bullets(seen, { "cierre" })
    t.eq(seen.combo.cuenta_larga, nil)
    Armeria.note_bullets(seen, { "plata" })
    t.eq(seen.combo.cuenta_larga, true)
end

function S.test_el_arma_del_rival_queda_vista_al_empezar_el_duelo()
    local run = Run.new("chico", "revolver", 5, "practice", { rival = "riflera" })
    t.eq(run.seen.weapon.carbine, nil, "antes de empezar")
    t.truthy(run:close_and_spin())
    t.eq(run.seen.weapon.carbine, true, "arma del rival")
    t.eq(run.seen.weapon.revolver, true)
end

function S.test_ver_algo_no_cambia_la_partida()
    local function play(seed)
        local run = Run.new("chico", "revolver", seed)
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        return run.duel.winner, #run.duel.history, #run.actions
    end
    local a1, a2, a3 = play(9)
    local b1, b2, b3 = play(9)
    t.eq(a1, b1); t.eq(a2, b2); t.eq(a3, b3)
end

-- Sesión y guardado --------------------------------------------------------------------------

function S.test_la_practica_apunta_lo_visto_y_nada_mas()
    with_tmp(nil, function()
        local run = Run.new("chico", "revolver", 5, "practice", { rival = "riflera" })
        run:close_and_spin()
        Bot.play_duel(run.duel)
        run:finish_duel()
        Session.duel_won(run)
        Session.run_over(run)
        local p = Save.load_progress()
        t.eq(p.seen.weapon.carbine, true, "lo visto se guarda")
        t.eq(next(p.best), nil, "sin mejor racha")
        t.eq(next(p.stats), nil, "sin números")
        t.eq(next(p.unlocked), nil, "sin desbloqueos")
    end)
end

function S.test_una_practica_sin_novedades_no_escribe()
    with_tmp(nil, function()
        local run = Run.new("chico", "revolver", 5, "practice", { rival = "forastero" })
        Session.run_over(run)
        t.eq(love.filesystem.getInfo(TMP), nil)
    end)
end

function S.test_abandonar_a_medias_guarda_lo_visto_del_duelo()
    with_tmp(nil, function()
        local run = Run.new("chico", "revolver", 5)
        Bot.load_and_spin(run)
        -- el historial lleva las balas resueltas por los dos lados
        local fired
        Bot.play_duel(run.duel)
        for _, e in ipairs(run.duel.history) do
            if e.type == "fire" and e.bullet and not e.lassoed then fired = e.bullet break end
        end
        t.truthy(fired, "se disparó alguna bala")
        -- el duelo no ha pasado por finish_duel: solo abandonar lo apunta
        t.eq(run.phase, "duel")
        t.eq(Session.abandon(run), false, "PvE no guarda resultado")
        t.eq(Save.load_progress().seen.bullet[fired], true)
        t.eq(next(Save.load_progress().best), nil)
    end)
end

function S.test_guardado_version_5_ida_y_vuelta()
    with_tmp(nil, function()
        local p = Save.load_progress()
        p.seen.bullet.plata = true; p.seen.weapon.carbine = true; p.seen.combo.mecha_corta = true
        p.azar_best = 3
        t.eq(Save.save_progress(p), true)
        local text = love.filesystem.read(TMP)
        t.truthy(text:find("^version=5\n"), text)
        t.truthy(text:find("\nseenbullet.plata=1\n", 1, true), text)
        t.truthy(text:find("\nseenweapon.carbine=1\n", 1, true), text)
        t.truthy(text:find("\nseencombo.mecha_corta=1\n", 1, true), text)
        t.truthy(text:find("\nazar.best=3\n", 1, true), text)
        local q = Save.load_progress()
        t.eq(q.seen.bullet.plata, true); t.eq(q.seen.weapon.carbine, true); t.eq(q.seen.combo.mecha_corta, true)
        t.eq(q.azar_best, 3)
        t.eq(q.seen.bullet.dinamita, nil)
    end)
end

function S.test_un_guardado_v4_con_partidas_migra_con_todo_visto_salvo_lo_bloqueado()
    local v4 = "version=4\nbest.chico=7\nstats.games=3\nname=Billy\n"
    with_tmp(v4, function()
        local p = Save.load_progress()
        t.eq(p.best.chico, 7, "no pierde nada")
        t.eq(p.name, "Billy"); t.eq(p.stats.games, 3)
        t.eq(love.filesystem.read(TMP), v4, "leer no reescribe")
        -- racha 7: Recortada (3) y Carabina (6) abiertas; la Trilladora (9) no
        t.eq(p.seen.weapon.shotgun, true); t.eq(p.seen.weapon.carbine, true)
        t.eq(p.seen.weapon.gatling, nil, "la Trilladora sigue bloqueada")
        t.eq(p.seen.bullet.cierre, true); t.eq(p.seen.bullet.dinamita, true)
        t.eq(p.seen.bullet.metralla, nil, "bala de arma de un arma bloqueada")
        t.eq(p.seen.combo.mecha_corta, true); t.eq(p.seen.combo.cuenta_atras, true)
        -- guardar escribe la versión 5 con todo
        t.eq(Save.save_name("Pepe"), true)
        t.truthy(love.filesystem.read(TMP):find("^version=5\n"))
        local q = Save.load_progress()
        t.eq(q.seen.bullet.cierre, true); t.eq(q.seen.bullet.metralla, nil); t.eq(q.name, "Pepe")
    end)
end

function S.test_un_guardado_v4_con_el_ultimo_arma_abierta_ve_sus_balas()
    with_tmp("version=4\nbest.viuda=9\n", function()
        local p = Save.load_progress()
        t.eq(p.seen.weapon.gatling, true); t.eq(p.seen.bullet.metralla, true)
    end)
end

function S.test_un_guardado_v4_sin_partidas_migra_solo_al_equipo_inicial()
    with_tmp("version=4\nname=Billy\nopt.scale=3\n", function()
        local p = Save.load_progress()
        t.eq(keys(p.seen.bullet), "fogueo,plomo")
        t.eq(keys(p.seen.weapon), "revolver")
        t.eq(keys(p.seen.combo), "")
    end)
end

function S.test_un_id_desconocido_con_formato_valido_no_invalida_el_archivo()
    with_tmp("version=5\nbest.chico=2\nseenbullet.bala_vieja=1\nseenweapon.lanza=1\n", function()
        local p = Save.load_progress()
        t.eq(p.best.chico, 2, "el archivo vale")
        t.eq(p.seen.bullet.bala_vieja, true)
        Save.save_name("Pepe")
        t.eq(Save.load_progress().seen.bullet.bala_vieja, true, "se conserva al guardar")
        t.eq(select(1, Armeria.count(p.seen, "bullet")), 0, "la pantalla la ignora")
    end)
end

function S.test_una_linea_rota_invalida_el_archivo_como_hoy()
    for _, bad in ipairs({
        "version=5\nbest.chico=2\nseenbullet.plata=2\n",
        "version=5\nbest.chico=2\nseenbullet.9x=1\n",
        "version=5\nbest.chico=2\nseenbullet.plata=1\nseenbullet.plata=1\n",
        "version=5\nbest.chico=2\nazar.best=-1\n",
        "version=5\nbest.chico=2\nazar.otra=1\n",
        "version=4\nbest.chico=2\nseenbullet.plata=1\n",
        "version=5\nbest.chico=2\nlinea rota\n",
    }) do
        with_tmp(bad, function()
            t.eq(next(Save.load_progress().best), nil, bad)
        end)
    end
end

function S.test_session_une_lo_visto_con_lo_guardado()
    with_tmp("version=5\nbest.chico=2\nseenbullet.plata=1\n", function()
        local run = Run.new("chico", "revolver", 5)
        run.seen.bullet.lazo = true
        t.eq(Session.save_seen(run), true)
        local p = Save.load_progress()
        t.eq(p.seen.bullet.plata, true, "lo de antes")
        t.eq(p.seen.bullet.lazo, true, "lo nuevo")
        t.eq(p.best.chico, 2)
        t.eq(Session.save_seen(run), false, "sin novedades no escribe")
    end)
end

return S
