-- Spec 013 R1 y R8 (tarea 4): Trilladora con 6 recámaras, recarga de 1 turno, calentón y 1 mecha a la
-- vez; espera y recarga en turno caliente para los dos lados; registro, repetición y fotos.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Replay = require("src.rules.replay")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Townsfolk = require("src.data.townsfolk")
local Characters = require("src.data.characters")
local BulletData = require("src.data.bullets")
local Photos = require("src.photos")
local Verify = require("src.net.verify")
local Codec = require("src.net.codec")
local Book = require("src.net.book")
local S = {}

local G = Weapons.gatling

local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end

local function of_type(events, ty, who)
    local out = {}
    for _, e in ipairs(events) do
        if e.type == ty and (who == nil or e.who == who or e.target == who) then out[#out + 1] = e end
    end
    return out
end

-- Jugador con la Trilladora contra un rival con revólver que solo hace clic.
local function duel(bullets, opts)
    opts = opts or {}
    local p = { name = "P", hp = opts.hp or 30, bullets = bullets, trait = opts.trait, forced_reload_at = opts.forced_reload_at }
    local r = { name = "R", hp = opts.rhp or 60, bullets = opts.rival or {}, behavior = opts.behavior }
    local d, ev = Duel.new(p, r, opts.seed or 1, G, nil, opts.rw or Weapons.revolver)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3; test_primer_turno.lua)
    return d, ev
end

function S.test_datos()
    t.eq(G.capacity, 9); t.eq(G.reload_turns, 1) -- 9 desde la Spec 014 (D-156); t.eq(G.shots_per_fire, 3)
    t.eq(G.overheat, true); t.eq(G.max_fuses, 1); t.eq(G.max_hp_mod, -6) -- -3 x2 (Spec 014)
    t.eq(G.circular, true); t.eq(G.voluntary_spins, 0)
end

function S.test_no_dispara_en_turno_caliente()
    local d = duel(rep("plomo", 6))
    t.truthy(not d:is_hot("player"))
    local ev = d:player_fire()
    local hot = of_type(ev, "hot")
    t.eq(#hot, 1); t.eq(hot[1].who, "player")
    t.truthy(ev[#ev].type == "hot", "el calentón va tras la ráfaga entera")
    t.truthy(d:is_hot("player"))
    d:rival_turn()
    t.eq(d.phase, "player")
    t.truthy(not d:can_fire(), "no dispara"); t.truthy(not d:can_spin()); t.truthy(d:can_wait())
    t.truthy(d:can_reload(), "puede recargar")
    t.truthy(not pcall(function() d:player_fire() end), "player_fire da error")
    t.eq(d.player.cylinder.pointer, 4, "el error no cambia nada")
end

function S.test_recargar_en_caliente_no_cuesta_el_turno_siguiente()
    local d = duel(rep("plomo", 6))
    d:player_fire(); d:rival_turn()
    t.eq(d:reload_cost().hot, true)
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    local reload = of_type(ev, "reload")[1]
    t.eq(reload.hot, true); t.eq(reload.free, nil)
    t.eq(d.phase, "rival"); t.eq(d.player.reload_wait, 0)
    t.truthy(not d:is_hot("player"), "se enfría")
    local rev = d:rival_turn()
    t.eq(#of_type(rev, "turn", "rival"), 1, "el rival juega un solo turno")
    t.eq(#of_type(rev, "reload_wait"), 0)
    t.eq(d.phase, "player"); t.truthy(d:can_fire(), "dispara en el turno siguiente")
    t.eq(#of_type(d:player_fire(), "fire"), 3, "ráfaga, recarga, ráfaga")
end

function S.test_esperar_enfria()
    local d = duel(rep("plomo", 6))
    d:player_fire(); d:rival_turn()
    local n = #d.actions
    local ev = d:player_wait()
    t.eq(#ev, 1); t.eq(ev[1].type, "wait"); t.eq(ev[1].who, "player")
    t.eq(d.actions[n + 1].t, "wait", "se apunta en el registro")
    t.eq(d.phase, "rival"); t.truthy(not d:is_hot("player"))
    t.truthy(not pcall(function() d:player_wait() end), "fuera del turno caliente no se espera")
    d:rival_turn()
    t.truthy(d:can_fire()); t.truthy(not d:can_wait())
    t.truthy(not pcall(function() d:player_wait() end), "turno frío: no se espera")
end

function S.test_turno_caliente_es_un_turno_normal()
    local d = duel(rep("plomo", 6))
    d:player_fire()
    -- Antes de que empiece el turno caliente: quemadura, mecha, escudo y suceso pendientes.
    d.player.burn_turns = 2
    d.player.fuses = { { turns = 2, damage = 5 } }
    d.player.shield = 3
    d.incident = { id = "bandidos", warn_turn = 99, due = { player = d.player.turns + 1, rival = 99 }, paid = {} }
    local ev = d:rival_turn()
    local burn
    for _, e in ipairs(ev) do if e.type == "damage" and e.cause == "burn" and e.target == "player" then burn = e end end
    t.truthy(burn, "avanza la quemadura"); t.eq(d.player.burn_turns, 1)
    t.eq(#of_type(ev, "fuse_tick"), 1, "avanza la mecha"); t.eq(d.player.fuses[1].turns, 1)
    t.eq(#of_type(ev, "shield_lost", "player"), 1, "se pierde el escudo"); t.eq(d.player.shield, 0)
    t.eq(#of_type(ev, "incident_choice"), 1, "se cobra el suceso")
    t.eq(d.phase, "incident")
    d:player_pay_incident("bullet")
    t.eq(d.phase, "player"); t.truthy(d:is_hot("player"), "sigue caliente tras pagar")
    t.truthy(not d:can_fire()); t.truthy(d:can_wait())
end

function S.test_la_viuda_con_1_bala_en_turno_caliente()
    local v = Characters.viuda
    local d = duel({ "plomo", "plomo", "plomo", "plomo", false, false },
        { trait = v.trait, forced_reload_at = v.forced_reload_at })
    -- Spec 016 tarea 12: con ráfaga de 3 el umbral es 2 (menos balas vivas que shots_per_fire)
    t.eq(d:forced_reload_threshold(), 2)
    d:player_fire(); d:rival_turn()
    t.eq(d:player_live_left(), 1)
    t.truthy(d:must_reload(), "recarga obligatoria con 1 bala"); t.truthy(not d:can_wait())
    t.eq(d:reload_cost().hot, true)
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    local reload = of_type(ev, "reload")[1]
    t.eq(reload.hot, true); t.eq(reload.free, nil)
    t.eq(#of_type(ev, "trait"), 0, "no sigue su turno")
    t.eq(d.phase, "rival", "el turno termina"); t.eq(d.player.reload_wait, 0)
end

function S.test_cierre_en_turno_caliente_se_gasta()
    local d = duel({ "plomo", "plomo", "cierre", false, false, false })
    d:player_fire()
    t.eq(d.player.free_reload, true)
    d:rival_turn()
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(of_type(ev, "reload")[1].hot, true)
    t.eq(d.player.free_reload, false); t.eq(d.phase, "rival")
end

function S.test_con_1_mecha_encendida_no_prende_otra()
    local d = duel({ "dinamita", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    local fuses = of_type(d:player_fire(), "fuse")
    t.eq(#fuses, 2)
    t.eq(fuses[1].capped, nil, "la primera prende")
    t.eq(fuses[2].capped, true); t.eq(fuses[2].max, 1)
    t.eq(#d.player.fuses, 1)
    -- Con otra arma vale el tope de la Dinamita (2).
    local r = Duel.new({ name = "P", hp = 30, bullets = { "dinamita", "dinamita", "plomo", "plomo", "plomo", "plomo" } },
        { name = "R", hp = 60, bullets = {} }, 1, Weapons.carbine)
    r:player_fire(); r:rival_turn(); r:player_fire()
    t.eq(#r.player.fuses, BulletData.dinamita.max_fuses)
end

function S.test_el_rival_con_la_trilladora_espera_o_recarga()
    local d = Duel.new({ name = "P", hp = 60, bullets = rep("plomo", 6) },
        { name = "R", hp = 60, bullets = { "plomo", "plomo", "plomo", false, false, false }, behavior = "fixed" },
        1, Weapons.revolver, nil, G)
    d:player_fire()
    local ev = d:rival_turn() -- dispara su ráfaga
    t.eq(#of_type(ev, "fire", "rival"), 3); t.eq(#of_type(ev, "hot", "rival"), 1)
    d:player_fire()
    -- Turno caliente sin balas por delante: recarga, sin disparar y sin perder el siguiente.
    t.eq(Duel.rival_action(d), "reload")
    ev = d:rival_turn()
    local reload = of_type(ev, "reload", "rival")[1]
    t.truthy(reload, "recarga"); t.eq(reload.hot, true)
    t.eq(#of_type(ev, "fire", "rival"), 0, "no dispara"); t.eq(d.rival.reload_wait, 0)
    d:player_fire()
    ev = d:rival_turn()
    t.eq(#of_type(ev, "fire", "rival"), 3, "dispara en el turno siguiente")
    -- Con una ráfaga entera por delante espera.
    local w = Duel.new({ name = "P", hp = 60, bullets = rep("plomo", 6) },
        { name = "R", hp = 60, bullets = rep("plomo", 6), behavior = "steady" }, 1, Weapons.revolver, nil, G)
    w:player_fire(); w:rival_turn(); w:player_fire()
    t.eq(Duel.rival_action(w), "wait")
    ev = w:rival_turn()
    t.eq(#of_type(ev, "wait", "rival"), 1); t.eq(#of_type(ev, "fire", "rival"), 0)
    t.truthy(not w:is_hot("rival"))
    w:player_fire()
    t.eq(#of_type(w:rival_turn(), "fire", "rival"), 3)
end

function S.test_quien_decida_el_rival_en_caliente_no_dispara()
    local d = Duel.new({ name = "P", hp = 60, bullets = rep("plomo", 6) },
        { name = "R", hp = 60, bullets = rep("plomo", 6) }, 1, Weapons.revolver, nil, G)
    d.rival_decider = function() return "fire" end
    d:player_fire(); d:rival_turn(); d:player_fire()
    local ev = d:rival_turn()
    t.eq(#of_type(ev, "wait", "rival"), 1); t.eq(#of_type(ev, "fire", "rival"), 0)
end

-- Spec 014 R1.5 y R1.6: El Molinero con las 6 de la Spec 013 más Plomo, Fogueo y Plomo; Hilario
-- Hierro con 9 balas de su cartuchera.
function S.test_el_molinero_y_hilario_hierro_con_9_recamaras()
    t.eq(Rivals.molinero.weapon, "gatling")
    t.eq(table.concat(Rivals.molinero.bullets, ","), "plomo,rebote,punta_hueca,fuego,plomo,doble,plomo,fogueo,plomo")
    local hilario
    for _, p in ipairs(Townsfolk) do if p.name == "Hilario Hierro" then hilario = p end end
    t.eq(hilario.weapon, "gatling"); t.eq(#hilario.load, G.capacity)
    local left = {}
    for _, id in ipairs(hilario.bandolier.bullets) do left[id] = (left[id] or 0) + 1 end
    for i, id in ipairs(hilario.load) do
        t.truthy(id, "recámara " .. i .. " cargada")
        t.truthy((left[id] or 0) > 0, "bala de su cartuchera"); left[id] = left[id] - 1
    end
    t.truthy(Photos.check(hilario), "la foto del pueblo es válida")
end

function S.test_fotos_de_la_trilladora_que_no_caben_se_descartan()
    local c = Characters.predicador
    local bullets = {}
    for _, id in ipairs(c.bandolier) do bullets[#bullets + 1] = id end
    for _, id in ipairs({ "plomo", "plomo", "plomo", "plomo", "fogueo" }) do bullets[#bullets + 1] = id end
    local function photo(load)
        return { version = Photos.VERSION, rules_version = 1, name = "Billy", character = "predicador",
            weapon = "gatling", streak = 3, look = {}, bandolier = { max = 10, bullets = bullets }, load = load }
    end
    -- Spec 014: con 9 recámaras la que no cabe es la de 10 (la regla de D-146 punto 5 no cambia).
    t.truthy(#bullets >= 10, "cartuchera de 10 o más")
    local nine = {}
    for i = 1, 10 do nine[i] = bullets[i] end
    local p, why = Photos.check(photo(nine))
    t.eq(p, nil, "la carga de 10 no cabe"); t.truthy(why)
    local six = {}
    for i = 1, 6 do six[i] = bullets[i] end
    t.truthy(Photos.check(photo(six)), "la de 6 vale")
    local line = Photos.encode(Photos.check(photo(six))):gsub("\t([^\t]*)\t([^\t]*)$", function(_, rules)
        return "\t" .. table.concat(nine, ",") .. "\t" .. rules
    end)
    t.eq(Photos.decode(line), nil, "una línea guardada con 10 balas se descarta al leerla")
end

function S.test_determinismo()
    local function play(seed, random)
        local d = Duel.new({ name = "P", hp = 20, bullets = { "plomo", "fuego", "dinamita", "plomo", "doble", "rebote" } },
            { name = "M", hp = 40, bullets = Rivals.molinero.bullets, behavior = Rivals.molinero.behavior }, seed, G, nil, G)
        Bot.play_duel(d, random and Rng.new(seed) or nil)
        return d
    end
    local waits = 0
    for seed = 1, 30 do
        for _, random in ipairs({ false, true }) do
            local a, b = play(seed, random), play(seed, random)
            t.eq(#a.history, #b.history, "semilla " .. seed)
            for i, e in ipairs(a.history) do
                t.eq(e.type .. tostring(e.who) .. tostring(e.amount), b.history[i].type .. tostring(b.history[i].who)
                    .. tostring(b.history[i].amount))
            end
            for _, act in ipairs(a.actions) do if act.t == "wait" then waits = waits + 1 end end
        end
    end
    t.truthy(waits > 0, "los bots esperan alguna vez")
end

function S.test_la_repeticion_y_la_verificacion_admiten_esperar()
    local found
    for seed = 1, 40 do
        local _, run = Bot.play_run("chico", seed, false, "gatling", Townsfolk, 8)
        for _, a in ipairs(run.actions) do if a.t == "wait" then found = run end end
        if found then break end
    end
    t.truthy(found, "alguna racha PvP con la Trilladora espera")
    local ok, step, why = Replay.verify(found.start, found.actions, Replay.summary(found))
    t.truthy(ok, "paso " .. tostring(step) .. ": " .. tostring(why))
    local res, code, vwhy = Verify.result(assert(Codec.encode(Replay.log(found))), found.streak, Book.new())
    t.truthy(res, tostring(code) .. ": " .. tostring(vwhy))
    t.eq(res.streak, found.streak)
end

return S
