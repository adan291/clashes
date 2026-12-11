-- Racha PvP de retos y botín Most Wanted (Spec 007, tarea 9; R4.6 a R4.8).
-- Usa archivos temporales de fotos y de guardado; los reales no se tocan. Sin ventana.
local T = require("tests.t")
local Screens = require("src.ui.screens")
local Horca = require("src.ui.horca_view")
local Reward = require("src.ui.reward")
local Final = require("src.ui.final")
local LoadView = require("src.ui.load_view")
local Street = require("src.ui.street_view")
local Photos = require("src.photos")
local Save = require("src.save")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Sim = require("src.rules.sim")
local Matchmaking = require("src.rules.matchmaking")
local Townsfolk = require("src.data.townsfolk")
local Balance = require("src.data.run")

local S = {}

local PHOTOS_TMP = "test_pvp_photos_tmp.txt"
local SAVE_TMP = "test_pvp_save_tmp.txt"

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

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

local function weakest() return Townsfolk[1] end -- Pepe Polvo, racha 0
local function strongest() return Townsfolk[#Townsfolk] end

-- Primera semilla en la que el bot gana el duelo 1 del reto a `photo`. Devuelve la partida ya en
-- la fase siguiente a finish_duel.
local function won_challenge(photo, most_wanted)
    for seed = 1, 300 do
        local run = Run.new("chico", "revolver", seed, "pvp", { photo = photo, most_wanted = most_wanted })
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase ~= "over" then return run, seed end
    end
    error("el bot no gana ningún reto en 300 semillas")
end

local function lost_challenge(photo)
    for seed = 1, 300 do
        local run = Run.new("chico", "revolver", seed, "pvp", { photo = photo })
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        run:finish_duel()
        if run.phase == "over" then return run end
    end
    error("el bot no pierde ningún reto en 300 semillas")
end

function S.test_tras_ganar_un_reto_la_racha_espera_el_reto_siguiente()
    local run = won_challenge(weakest())
    T.eq(run.phase, "reward", "sin eventos en PvP")
    T.eq(run.streak, 1)
    T.eq(#run:reward_options(), Balance.reward_count, "un rival normal da 3 balas")
    run:skip_reward()
    T.eq(run.phase, "challenge")
    T.truthy(not pcall(run.loadout, run), "sin carga hasta elegir reto")
    local next_photo = Townsfolk[5]
    run:challenge(next_photo, false)
    T.eq(run.phase, "load")
    T.eq(run.opponent.photo, next_photo, "el rival siguiente es la foto elegida")
    T.eq(run.rival_id, "photo")
    T.eq(run:duel_number(), 2)
end

function S.test_la_racha_de_retos_conserva_la_cartuchera_y_la_derrota_la_termina()
    local run = won_challenge(weakest())
    local id = run:reward_options()[1]
    local before = run.bandolier:size()
    run:choose_reward(id, nil)
    T.eq(run.phase, "challenge")
    T.eq(run.bandolier:size(), before + 1, "la bala ganada sigue en la cartuchera")
    local lost = lost_challenge(strongest())
    T.eq(lost.phase, "over")
    T.eq(lost.result, "lost")
    T.eq(lost.streak, 0)
    -- Una racha nueva empieza con la cartuchera inicial del personaje.
    local fresh = Run.new("chico", "revolver", 1, "pvp", { photo = weakest() })
    T.eq(fresh.bandolier:size(), #require("src.data.characters").chico.bandolier)
end

function S.test_ganar_a_un_most_wanted_da_4_balas_distintas()
    local run = won_challenge(weakest(), true)
    T.truthy(run.opponent.most_wanted)
    local opts = run:reward_options()
    T.eq(#opts, Balance.most_wanted_reward_count)
    local seen = {}
    for _, id in ipairs(opts) do
        T.truthy(not seen[id], "sin repetir")
        seen[id] = true
    end
    -- El reto siguiente vuelve a 3 si no es Most Wanted, y a 4 si lo es.
    run:skip_reward()
    run:challenge(weakest(), true)
    T.truthy(run.opponent.most_wanted)
    run:close_and_spin()
end

function S.test_el_reto_no_cambia_la_racha_pve_ni_la_pvp_sin_foto()
    local pve = Run.new("chico", "revolver", 4)
    T.truthy(not pve.challenges)
    T.truthy(not pcall(pve.challenge, pve, weakest()), "solo en fase challenge")
    local plain = Run.new("chico", "revolver", 4, "pvp")
    T.truthy(not plain.challenges, "pvp sin foto: rivales de siempre")
end

function S.test_el_rival_foto_recarga_con_su_carga_guardada()
    local photo = Townsfolk[5] -- Recortada: el rival recarga pronto y conserva sus dos caños.
    local found = false
    for seed = 1, 200 do
        local run = Run.new("chico", "revolver", seed, "pvp", { photo = photo })
        local events = Bot.load_and_spin(run)
        for _, e in ipairs(Bot.play_duel(run.duel)) do events[#events + 1] = e end
        for _, e in ipairs(events) do
            if e.type == "reload" and e.who == "rival" then
                found = true
                for i = 1, #photo.load do
                    T.eq(e.bullets[i] or false, photo.load[i] or false, "recámara " .. i)
                end
            end
        end
        if found then break end
    end
    T.truthy(found, "algún duelo con recarga del rival")
end

function S.test_el_reto_es_determinista()
    local a = won_challenge(weakest())
    local b = won_challenge(weakest())
    T.eq(table.concat(a:reward_options(), ","), table.concat(b:reward_options(), ","))
end

function S.test_el_bot_juega_rachas_pvp_contra_el_pueblo_y_es_determinista()
    for seed = 1, 15 do
        local s = Bot.play_run("tahur", seed, false, "revolver", Townsfolk, Sim.PVP_CAP)
        local again = Bot.play_run("tahur", seed, false, "revolver", Townsfolk, Sim.PVP_CAP)
        T.truthy(s.result == "lost" or (s.capped and s.duels_won == Sim.PVP_CAP), "acaba o llega al tope")
        T.eq(s.duels_won, again.duels_won)
        T.eq(s.wanted_fought, again.wanted_fought)
        T.truthy(s.wanted_won <= s.wanted_fought)
    end
    local report = Sim.run_pvp(5)
    T.eq(#report, #require("src.data.characters").sim_order)
    for _, r in ipairs(report) do T.eq(r.games, 5) end
    T.truthy(Sim.format_pvp(report):find("Most Wanted"), "informe")
end

function S.test_el_muro_de_reglas_coincide_con_el_de_la_horca()
    with_tmp(function()
        local all = Photos.list({ sort = "streak" })
        local wall = Matchmaking.wall(Matchmaking.by_streak(Townsfolk))
        local horca = Horca.build_wall(all)
        T.eq(#wall, Balance.wanted_size)
        for i = 1, #wall do T.eq(wall[i].name, horca[i].name, "puesto " .. i) end
    end)
end

-- Pantallas ------------------------------------------------------------------------------------

function S.test_tras_la_recompensa_se_vuelve_a_la_horca_con_la_racha()
    with_tmp(function()
        local run = won_challenge(weakest())
        local r = setmetatable({}, { __index = Reward })
        r:enter(run, 9)
        T.truthy(Reward.next_rival_label(run):find("La Horca"))
        local go = capture(function() r:keypressed("s") end)
        T.eq(go.screen, Horca)
        T.eq(go.args[2], run)
        local h = setmetatable({}, { __index = Horca })
        h:enter(go.args[1], run)
        T.eq(h.streak, 1, "las mesas usan la racha en curso")
        T.truthy(Horca.header_streak(h):find("Racha PvP: 1"))
        h:open(1)
        local photo = h.open_photo
        local load = capture(function() h:keypressed("return") end)
        T.eq(load.screen, LoadView)
        T.eq(load.args[1], run)
        T.eq(run.phase, "load")
        T.eq(run.opponent.photo, photo)
        T.eq(run.opponent.most_wanted, h.most[photo] == true)
    end)
end

function S.test_retar_desde_el_muro_marca_most_wanted()
    with_tmp(function()
        local h = setmetatable({}, { __index = Horca })
        h:enter(3)
        h:show_wall(true)
        h:open(1)
        local go = capture(function() h:keypressed("return") end)
        T.eq(go.args[4].most_wanted, true)
        T.eq(go.args[4].photo, h.wall[1])
    end)
end

function S.test_dejar_la_racha_pide_dos_pulsaciones_y_guarda_la_mejor_pvp()
    with_tmp(function()
        local run = won_challenge(weakest())
        run:skip_reward()
        local h = setmetatable({}, { __index = Horca })
        h:enter(2, run)
        T.eq(capture(function() h:keypressed("backspace") end), nil, "la primera solo avisa")
        T.truthy(h.msg:find("dejas"))
        local go = capture(function() h:keypressed("backspace") end)
        T.eq(go.screen, Street)
        T.eq(Save.load_progress().pvp_best, 1)
    end)
end

function S.test_el_final_pvp_guarda_la_mejor_racha_pvp_aparte()
    with_tmp(function()
        local run = lost_challenge(strongest())
        run.streak = 3 -- racha alcanzada antes de perder (solo para la prueba del guardado)
        local f = setmetatable({}, { __index = Final })
        f:enter(run, 1)
        local p = Save.load_progress()
        T.eq(p.pvp_best, 3)
        T.eq(p.best.chico, nil, "no toca la mejor racha del personaje")
        T.eq(p.stats.games, nil, "no suma a la pizarra")
        T.truthy(f.new_best)
        local _, best = f:stats_lines()
        T.truthy(best:find("PvP"))
        -- Una racha peor no baja la marca.
        run.streak = 1
        local g = setmetatable({}, { __index = Final })
        g:enter(run, 1)
        T.eq(Save.load_progress().pvp_best, 3)
        T.truthy(not g.new_best)
        T.eq(capture(function() g:keypressed("space") end).screen, Horca, "vuelve a La Horca")
    end)
end

return S
