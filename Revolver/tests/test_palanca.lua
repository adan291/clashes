-- Spec 013 R4 (D-144): palanca de la Carabina, reglas, bot, registro y repetición.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Combos = require("src.rules.combos")
local Replay = require("src.rules.replay")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Townsfolk = require("src.data.townsfolk")
local Verify = require("src.net.verify")
local Codec = require("src.net.codec")
local Book = require("src.net.book")
local S = {}

local C = Weapons.carbine

local function of_type(events, ty, who)
    local out = {}
    for _, e in ipairs(events) do
        if e.type == ty and (who == nil or e.who == who) then out[#out + 1] = e end
    end
    return out
end

-- Jugador con la Carabina contra un rival con revólver que solo hace clic.
local function duel(bullets, opts)
    opts = opts or {}
    local p = { name = "P", hp = 30, bullets = bullets }
    local r = { name = "R", hp = opts.rhp or 60, bullets = {} }
    return Duel.new(p, r, opts.seed or 1, opts.weapon or C, opts.condition, Weapons.revolver)
end

function S.test_solo_la_carabina_tiene_palanca()
    t.eq(C.lever, true)
    for _, id in ipairs(Weapons.order) do
        if id ~= "carbine" then t.truthy(not Weapons[id].lever, id .. " sin palanca") end
    end
    local d = duel({ "plomo", "plomo" }, { weapon = Weapons.revolver })
    t.truthy(not d:can_lever(), "el revólver no la tiene")
    t.truthy(not pcall(function() d:player_lever() end))
end

function S.test_una_por_turno_y_el_turno_sigue()
    local d = duel({ "plomo", "doble", "plomo" })
    t.truthy(d:can_lever())
    local ev = d:player_lever()
    t.eq(#ev, 1); t.eq(ev[1].type, "lever"); t.eq(ev[1].who, "player")
    t.eq(ev[1].slot, 1); t.eq(ev[1].bullet, "plomo")
    t.eq(d.player.cylinder.pointer, 2, "el puntero avanza")
    t.truthy(d.player.cylinder:is_spent(1), "la recámara saltada queda gastada")
    t.eq(d.phase, "player", "el turno sigue")
    t.truthy(d:can_fire()); t.truthy(d:can_reload())
    t.truthy(not d:can_lever(), "una por turno")
    t.truthy(not pcall(function() d:player_lever() end), "la segunda da error")
    t.eq(d.player.cylinder.pointer, 2, "el error no cambia nada")
    t.eq(#d.actions, 1); t.eq(d.actions[1].t, "lever")
    local fire = of_type(d:player_fire(), "fire")[1]
    t.eq(fire.slot, 2); t.eq(fire.bullet, "doble")
    d:rival_turn()
    t.truthy(d:can_lever(), "vuelve en el turno siguiente")
end

function S.test_vale_sobre_un_hueco()
    local d = duel({ false, "doble" })
    t.truthy(d:can_lever(), "con un hueco bajo el puntero")
    local ev = d:player_lever()
    t.eq(ev[1].slot, 1); t.eq(ev[1].bullet, nil)
    local fire = d:player_fire()
    t.eq(#of_type(fire, "click"), 0, "se evita el clic")
    t.eq(of_type(fire, "fire")[1].bullet, "doble")
end

function S.test_la_saltada_no_cuenta_como_disparo_para_la_plata()
    local full = { "plomo", "plata", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }
    local d = duel(full)
    d:player_lever()
    local dmg = of_type(d:player_fire(), "damage")[1]
    t.eq(dmg.amount, 2, "la saltada no es un impacto: la Plata no suma (Spec 016)")
    -- Sin palanca, la Plata con el tambor lleno hace 2.
    local e = duel({ "plata", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" })
    t.eq(of_type(e:player_fire(), "damage")[1].amount, 2)
    -- Salto de plata: la saltada no es una bala viva.
    local s = duel({ "plomo", "plomo" })
    s:player_lever()
    t.eq(Combos.skip_target(s.player.cylinder, 1), 2)
    -- Pago del suceso: la saltada no paga.
    t.eq(s.player.cylinder:live(1), nil)
end

function S.test_sin_balas_por_delante_la_recarga_es_obligatoria()
    local d = duel({ "plomo", false, false })
    t.truthy(not d:must_reload())
    d:player_lever()
    t.truthy(d:must_reload(), "recarga obligatoria")
    t.truthy(not d:can_fire()); t.truthy(not d:can_lever()); t.truthy(d:can_reload())
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(of_type(ev, "reload")[1].forced, true)
    t.eq(d.phase, "rival")
    t.eq(d.player.cylinder.pointer, 1)
    t.truthy(not d.player.cylinder:is_spent(1), "la bala saltada vuelve al recargar")
end

function S.test_con_mediodia_se_puede()
    local d = duel({ "plomo", "doble" }, { condition = "mediodia" })
    t.eq(d.condition, "mediodia")
    t.truthy(d:can_lever())
    t.eq(d:player_lever()[1].type, "lever")
end

function S.test_el_rival_no_la_usa()
    local levers = 0
    for seed = 1, 40 do
        local d = Duel.new({ name = "P", hp = 25, bullets = { "plomo", false, "fuego", "plomo", false, "doble", "plomo", "dinamita" } },
            { name = "R", hp = 25, bullets = Rivals.molinero.bullets, behavior = "tactical" }, seed, C, nil, C)
        Bot.play_duel(d, seed % 2 == 0 and Rng.new(seed) or nil)
        for _, e in ipairs(d.history) do
            if e.type == "lever" then
                t.eq(e.who, "player", "el rival no usa la palanca")
                levers = levers + 1
            end
        end
    end
    t.truthy(levers > 0, "los bots del jugador sí la usan")
end

function S.test_regla_del_bot()
    -- Hueco bajo el puntero: palanca.
    local d = duel({ false, "plomo" })
    t.truthy(Bot.want_lever(d))
    -- Plomo y luego Plomo: no.
    d = duel({ "plomo", "plomo" })
    t.truthy(not Bot.want_lever(d))
    -- Punta hueca con escudo del rival y Fuego detrás: la salta.
    d = duel({ "punta_hueca", "fuego" })
    t.truthy(not Bot.want_lever(d), "sin escudo la Punta hueca hace 4")
    d.rival.shield = 3
    t.truthy(Bot.want_lever(d), "con escudo la Punta hueca no hace nada")
    -- El bot la usa y el turno sigue con un disparo.
    local ev = Bot.player_step(d)
    t.eq(#of_type(ev, "lever"), 1); t.eq(of_type(ev, "fire")[1].bullet, "fuego")
    t.eq(d.phase, "rival")
end

function S.test_determinismo()
    local function play(seed, random)
        local d = Duel.new({ name = "P", hp = 25, bullets = { "plomo", false, "fuego", "punta_hueca", false, "doble", "plomo", "dinamita" } },
            { name = "R", hp = 30, bullets = { "fogueo", "plomo", "plomo", "fogueo", "plomo", "doble" }, behavior = "tactical" },
            seed, C, nil, Weapons.revolver)
        Bot.play_duel(d, random and Rng.new(seed) or nil)
        return d
    end
    local levers = 0
    for seed = 1, 30 do
        for _, random in ipairs({ false, true }) do
            local a, b = play(seed, random), play(seed, random)
            t.eq(#a.history, #b.history, "semilla " .. seed)
            for i, e in ipairs(a.history) do
                local f = b.history[i]
                t.eq(e.type .. tostring(e.who) .. tostring(e.amount) .. tostring(e.slot),
                    f.type .. tostring(f.who) .. tostring(f.amount) .. tostring(f.slot))
            end
            for _, act in ipairs(a.actions) do if act.t == "lever" then levers = levers + 1 end end
        end
    end
    t.truthy(levers > 0, "los bots usan la palanca alguna vez")
end

function S.test_la_repeticion_y_la_verificacion_admiten_la_palanca()
    local found
    for seed = 1, 40 do
        local _, run = Bot.play_run("chico", seed, false, "carbine", Townsfolk, 8)
        for _, a in ipairs(run.actions) do if a.t == "lever" then found = run end end
        if found then break end
    end
    t.truthy(found, "alguna racha PvP con la Carabina usa la palanca")
    local ok, step, why = Replay.verify(found.start, found.actions, Replay.summary(found))
    t.truthy(ok, "paso " .. tostring(step) .. ": " .. tostring(why))
    local res, code, vwhy = Verify.result(assert(Codec.encode(Replay.log(found))), found.streak, Book.new())
    t.truthy(res, tostring(code) .. ": " .. tostring(vwhy))
    t.eq(res.streak, found.streak)
    -- Una palanca de más en el registro no encaja.
    local bad, added = {}, false
    for _, a in ipairs(found.actions) do
        bad[#bad + 1] = a
        if a.t == "lever" and not added then bad[#bad + 1] = { t = "lever" }; added = true end
    end
    local res2, step2 = Replay.replay(found.start, bad)
    t.eq(res2, nil, "dos palancas seguidas no valen")
    t.truthy(step2 and step2 > 0)
end

return S
