-- Versiones de fotos y registros (Spec 011 R1.3) y módulo de sesión (R1.4).
-- Usa archivos temporales de fotos y de guardado; los reales no se tocan.
local T = require("tests.t")
local Versions = require("src.data.versions")
local Photos = require("src.photos")
local Save = require("src.save")
local Session = require("src.session")
local Run = require("src.rules.run")
local Replay = require("src.rules.replay")
local Bot = require("src.rules.bot")
local Townsfolk = require("src.data.townsfolk")
local Weapons = require("src.data.weapons")

local S = {}

local PHOTOS_TMP = "test_versions_photos_tmp.txt"
local SAVE_TMP = "test_versions_save_tmp.txt"

local function with_tmp(f)
    love.filesystem.remove(PHOTOS_TMP)
    love.filesystem.remove(SAVE_TMP)
    local prev = Photos.get_file()
    Photos.set_file(PHOTOS_TMP)
    Save.set_file(SAVE_TMP)
    local ok, err = pcall(f)
    Photos.set_file(prev ~= Photos.DEFAULT_FILE and prev or nil)
    Save.set_file()
    love.filesystem.remove(PHOTOS_TMP)
    love.filesystem.remove(SAVE_TMP)
    if not ok then error(err, 0) end
end

local function saved_only() return Photos.list({ town = false }) end

-- Partida de El Chico que ha ganado el duelo 1 con el bot (o nil).
local function won_run(mode)
    for seed = 1, 60 do
        local run = Run.new("chico", Weapons.default, seed, mode)
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.duel.winner == "player" then return run end
    end
    error("el bot no ganó ningún duelo 1")
end

function S.test_versiones_son_enteros_en_data()
    for _, k in ipairs({ "photo", "log", "rules" }) do
        T.truthy(type(Versions[k]) == "number" and Versions[k] >= 1 and Versions[k] % 1 == 0, k)
    end
    T.eq(Photos.VERSION, Versions.photo)
end

function S.test_to_data_lleva_versiones()
    local d = Run.new("chico", Weapons.default, 1):to_data()
    T.eq(d.version, Versions.photo)
    T.eq(d.rules_version, Versions.rules)
    T.truthy(Replay.check_versions(d, "photo"))
end

function S.test_pistoleros_del_pueblo_llevan_versiones()
    for _, p in ipairs(Townsfolk) do
        T.eq(p.version, Versions.photo, p.name)
        T.eq(p.rules_version, Versions.rules, p.name)
    end
    for _, p in ipairs(Photos.list({ town = true })) do
        T.eq(p.rules_version, Versions.rules, "lista " .. p.name)
    end
end

function S.test_registro_lleva_versiones_y_es_copia()
    local run = won_run("pve")
    local log = Replay.log(run)
    T.eq(log.version, Versions.log)
    T.eq(log.rules_version, Versions.rules)
    T.eq(#log.actions, #run.actions)
    T.truthy(Replay.check_versions(log, "log"))
    log.actions[1].t = "otra"
    log.start.seed = -1
    T.truthy(run.actions[1].t ~= "otra" and run.start.seed ~= -1, "copia")
    -- el registro empaquetado se repite igual
    T.truthy(Replay.verify(Replay.log(run).start, Replay.log(run).actions, Replay.summary(run)))
end

function S.test_check_versions_rechaza_otras_versiones()
    local ok = { version = Versions.log, rules_version = Versions.rules }
    T.truthy(Replay.check_versions(ok, "log"))
    local bad = {
        { version = Versions.log + 1, rules_version = Versions.rules },
        { version = Versions.log, rules_version = Versions.rules + 1 },
        { version = Versions.log },
        { rules_version = Versions.rules },
        { version = tostring(Versions.log), rules_version = Versions.rules },
    }
    for i, d in ipairs(bad) do
        local r, why = Replay.check_versions(d, "log")
        T.eq(r, nil, "caso " .. i)
        T.truthy(type(why) == "string", "motivo " .. i)
    end
    T.eq((Replay.check_versions(nil, "log")), nil, "sin datos")
    T.eq((Replay.check_versions("x", "photo")), nil, "no es tabla")
    T.eq((Replay.check_versions(ok, "otra")), nil, "tipo desconocido")
    T.eq((Replay.check_versions(ok, "rules")), nil, "rules no es un formato")
    -- una foto no vale como registro si los formatos difieren
    local photo = Run.new("chico", Weapons.default, 1):to_data()
    if Versions.photo ~= Versions.log then T.eq((Replay.check_versions(photo, "log")), nil) end
end

function S.test_foto_guardada_conserva_la_version_de_reglas()
    with_tmp(function()
        T.truthy(Session.duel_won(won_run("pve")))
        local text = love.filesystem.read(PHOTOS_TMP)
        T.truthy(text:find("^" .. Versions.photo .. "\t"), text)
        T.truthy(text:find("\t" .. Versions.rules .. "\t%-\n$"), "reglas y mejoras al final: " .. text)
        local p = saved_only()[1]
        T.eq(p.version, Versions.photo)
        T.eq(p.rules_version, Versions.rules)
        T.truthy(Replay.check_versions(p, "photo"))
    end)
end

function S.test_fotos_locales_v2_y_de_otras_reglas_se_cargan()
    with_tmp(function()
        -- v2: 9 campos, sin versión de reglas (D-113: en local no se rechaza).
        local v2 = "2\tBilly\tchico\trevolver\t3\t-\t10\tplomo,plomo\tplomo,plomo,-,-,-,-\n"
        -- v3 de otras reglas y v3 con reglas desconocidas.
        local other = Versions.photo .. "\tRosa\tchico\trevolver\t4\t-\t10\tplomo\tplomo,-,-,-,-,-\t"
            .. (Versions.rules + 7) .. "\n"
        local unknown = Versions.photo .. "\tAbel\tchico\trevolver\t5\t-\t10\tplomo\tplomo,-,-,-,-,-\t-\n"
        assert(love.filesystem.write(PHOTOS_TMP, v2 .. other .. unknown))
        local l = saved_only()
        T.eq(#l, 3)
        T.eq(l[1].name, "Billy"); T.eq(l[1].rules_version, nil); T.eq(l[1].version, Versions.photo)
        T.eq(l[2].rules_version, Versions.rules + 7)
        T.eq(l[3].rules_version, nil)
        -- el servidor sí las rechazaría
        T.eq((Replay.check_versions(l[1], "photo")), nil)
        T.eq((Replay.check_versions(l[2], "photo")), nil)
        -- guardar otra reescribe el archivo en el formato actual sin perderlas
        T.truthy(Session.duel_won(won_run("pve")))
        T.eq(#saved_only(), 4)
        T.eq(saved_only()[1].name, "Billy")
    end)
end

function S.test_fotos_con_version_mala_se_descartan()
    with_tmp(function()
        local bad = {
            "9\tBilly\tchico\trevolver\t3\t-\t10\tplomo\tplomo,-,-,-,-,-\t1\n", -- formato desconocido
            "2\tBilly\tchico\trevolver\t3\t-\t10\tplomo\tplomo,-,-,-,-,-\t1\n", -- v2 con 10 campos
            Versions.photo .. "\tBilly\tchico\trevolver\t3\t-\t10\tplomo\tplomo,-,-,-,-,-\n", -- v3 con 9
            Versions.photo .. "\tBilly\tchico\trevolver\t3\t-\t10\tplomo\tplomo,-,-,-,-,-\tx\n",
        }
        assert(love.filesystem.write(PHOTOS_TMP, table.concat(bad)))
        T.eq(#saved_only(), 0)
        T.eq(Photos.save({ version = Versions.photo, rules_version = -1, name = "Billy", character = "chico",
            weapon = "revolver", streak = 1, look = {}, bandolier = { max = 10, bullets = { "plomo" } },
            load = { "plomo" } }), false, "reglas negativas")
    end)
end

-- Sesión -------------------------------------------------------------------------------------

function S.test_sesion_foto_solo_al_ganar_y_no_en_practica()
    with_tmp(function()
        local run = Run.new("chico", Weapons.default, 1)
        T.eq(Session.duel_won(run), false, "sin duelo terminado")
        T.eq(#saved_only(), 0)
        local practice
        for seed = 1, 60 do
            local r = Run.new("chico", Weapons.default, seed, "practice", { rival = "forastero" })
            Bot.load_and_spin(r)
            Bot.play_duel(r.duel)
            r:finish_duel()
            if r.duel.winner == "player" then practice = r break end
        end
        T.truthy(practice, "alguna victoria en práctica")
        T.eq(Session.duel_won(practice), false)
        T.eq(#saved_only(), 0)
        T.eq(Session.duel_won(won_run("pvp")), true)
        T.eq(saved_only()[1].name, Session.DEFAULT_NAME)
    end)
end

function S.test_sesion_desafio_se_gasta_una_vez()
    with_tmp(function()
        local run = Run.new("chico", Weapons.default, 20261211, "daily")
        T.eq(Session.first_load(run), true, "primer cierre")
        T.eq(Save.load_progress().daily.date, 20261211)
        T.eq(Session.first_load(run), false, "ya gastado")
        T.eq(Session.first_load(Run.new("chico", Weapons.default, 3)), false, "no es el desafío")
    end)
end

function S.test_sesion_abandonar_solo_guarda_la_marca_pvp()
    with_tmp(function()
        local pve = Run.new("chico", Weapons.default, 1)
        pve.streak = 5
        T.eq(Session.abandon(pve), false)
        T.eq(Save.load_progress().best.chico, nil, "abandonar en PvE no guarda nada")
        local pvp = Run.new("chico", Weapons.default, 1, "pvp")
        pvp.streak = 3
        T.eq(Session.abandon(pvp), true)
        T.eq(Save.load_progress().pvp_best, 3)
        pvp.streak = 2
        T.eq(Session.leave_horca(pvp), false, "no baja")
        T.eq(Save.load_progress().pvp_best, 3)
        T.eq(Session.leave_horca(nil), false, "sin racha")
        T.eq(Session.abandon(nil), false)
    end)
end

function S.test_sesion_fin_de_partida()
    with_tmp(function()
        local run = Run.new("tahur", Weapons.default, 1)
        run.streak = 3
        run.result = "lost"
        local out = Session.run_over(run)
        T.eq(out.prev_best, nil)
        T.eq(out.new_best, true)
        T.eq(out.best, 3)
        T.truthy(out.unlocked and out.unlocked.cosmetics and out.unlocked.weapons, "desbloqueos")
        local p = Save.load_progress()
        T.eq(p.best.tahur, 3)
        T.eq(p.stats.games, 1, "números")
        run.streak = 2
        out = Session.run_over(run)
        T.eq(out.new_best, false); T.eq(out.prev_best, 3); T.eq(out.best, 3)
        -- la práctica no cuenta
        local practice = Run.new("tahur", Weapons.default, 1, "practice", { rival = "forastero" })
        practice.streak = 9
        out = Session.run_over(practice)
        T.eq(out.new_best, false); T.eq(out.unlocked, nil)
        T.eq(Save.load_progress().best.tahur, 3)
        -- PvP: marca aparte, sin desbloqueos
        local pvp = Run.new("tahur", Weapons.default, 1, "pvp")
        pvp.streak = 4
        out = Session.run_over(pvp)
        T.eq(out.new_best, true); T.eq(out.best, 4); T.eq(out.unlocked, nil)
        T.eq(Save.load_progress().pvp_best, 4)
        T.eq(Save.load_progress().best.tahur, 3)
    end)
end

return S
