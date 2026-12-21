-- Evento El Armero (Spec 015 tarea 15, R13, D-171): mejora de Plomo o Fogueo con precio, reglas y datos.
local t = require("tests.t")
local Run = require("src.rules.run")
local Events = require("src.rules.events")
local Bullets = require("src.rules.bullets")
local Effects = require("src.rules.effects")
local Bot = require("src.rules.bot")
local Replay = require("src.rules.replay")
local Health = require("src.rules.health")
local Preview = require("src.rules.preview")
local Opponents = require("src.rules.opponents")
local Duel = require("src.rules.duel")
local Photos = require("src.photos")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Balance = require("src.data.run")
local S = {}
local Cfg = Balance.events
local function fighter(side, extra)
    local f = { side = side, hp = 100, max_hp = 100, shield = 0, burn_turns = 0, fuses = {}, next_bonus = 0,
        dodge = false, lassoed = false, damage_mod = 0 }
    for k, v in pairs(extra or {}) do f[k] = v end
    return f
end
local function damage_of(events)
    local total = 0
    for _, ev in ipairs(events) do
        if ev.type == "damage" then total = total + ev.amount + ev.absorbed end
    end
    return total
end
-- Partida de El Chico (real: hp 36, cartuchera de 4 Plomo y 1 Fogueo) en la fase "event" con El Armero.
local function at_armero(extra_bullets)
    local run = Run.new("chico", 1)
    run.event = Events.open("armero", run.rng)
    run.phase = "event"
    run.reward = {}
    run.next_opponent, run.next_rival_id = run.opponent, run.rival_id
    for _, id in ipairs(extra_bullets or {}) do run.bandolier:add(id) end
    return run
end
local function photo_data(run)
    run:set_profile("Forastero", {})
    return run:to_data()
end
local function joined(list) return table.concat(list, ",") end
local function rejected(run, choice, what)
    local hp, list, lost = run.hp, joined(run.bandolier:list()), run.max_hp_lost
    local state = run.rng:get_state()
    local ok, why = run:choose_event(choice)
    t.eq(ok, nil, what)
    t.truthy(type(why) == "string", "motivo: " .. what)
    t.eq(run.hp, hp, "salud intacta: " .. what)
    t.eq(run.max_hp_lost, lost, "salud máxima intacta: " .. what)
    t.eq(joined(run.bandolier:list()), list, "cartuchera intacta: " .. what)
    t.eq(next(run.upgrades), nil, "sin mejora: " .. what)
    t.eq(run.phase, "event", "sigue en el evento: " .. what)
    t.eq(run.rng:get_state(), state, "el generador no avanza: " .. what)
end
-- Datos: el evento sale de la lista y las balas mejorables se nombran en el dato.
function S.test_datos_del_evento()
    local found = false
    for _, id in ipairs(Cfg.list) do if id == "armero" then found = true end end
    t.truthy(found, "armero está en la lista de eventos")
    local c = Cfg.armero
    t.eq(c.upgrades.plomo.effect, "damage"); t.eq(c.upgrades.plomo.amount, 1)
    t.eq(c.upgrades.fogueo.effect, "shield"); t.eq(c.upgrades.fogueo.amount, 1) -- Spec 016 R2.1: +1
    t.eq(c.max_hp_cost, 8)
    t.eq(Events.open("armero", Run.new("chico", 1).rng).offer, nil, "sin oferta")
end
function S.test_abrir_el_armero_no_tira_el_generador()
    local run = Run.new("chico", 3)
    local state = run.rng:get_state()
    t.eq(Events.open("armero", run.rng).id, "armero")
    t.eq(run.rng:get_state(), state)
end
-- Efecto damage: la mejora suma a la base del Plomo, antes del daño por arma, y a nada más.
function S.test_la_mejora_suma_al_dano_del_plomo_y_no_a_otras_balas()
    local shooter, target = fighter("player", { upgrades = { plomo = 1 } }), fighter("rival")
    local ev = Bullets.resolve("plomo", { shooter = shooter, target = target })[1]
    t.eq(ev.amount, 4); t.eq(ev.parts.base, 3); t.eq(ev.parts.upgrade, 1)
    t.eq(damage_of(Bullets.resolve("rebote", { shooter = shooter, target = fighter("rival") })), 2, "Rebote no cambia")
    local plain = Bullets.resolve("plomo", { shooter = fighter("player"), target = fighter("rival") })[1]
    t.eq(plain.amount, 3); t.eq(plain.parts.upgrade, nil, "sin mejora no hay campo")
    -- con la mejora del Fogueo (otro efecto) el Plomo no cambia
    local other = Bullets.resolve("plomo", { shooter = fighter("player", { upgrades = { fogueo = 1 } }), target = fighter("rival") })[1]
    t.eq(other.amount, 3)
end
function S.test_la_mejora_va_antes_del_dano_por_arma()
    local shooter = fighter("player", { upgrades = { plomo = 1 }, damage_mod = -1, damage_mod_name = "punta fina" })
    local ev = Bullets.resolve("plomo", { shooter = shooter, target = fighter("rival") })[1]
    t.eq(ev.amount, 3, "3 + 1 - 1")
    t.eq(ev.parts.base, 3); t.eq(ev.parts.upgrade, 1); t.eq(ev.parts.weapon, -1)
end
-- No suma a la cadena, al Saloon ni al Rebote: esos números se suman aparte y la mejora no los toca.
function S.test_la_mejora_no_cambia_extra_ni_rebote()
    local shooter = fighter("player", { upgrades = { plomo = 1 }, next_bonus = 4 })
    local ev = Bullets.resolve("plomo", { shooter = shooter, target = fighter("rival"), extra = 3 })[1]
    t.eq(ev.amount, 3 + 1 + 4 + 3); t.eq(ev.parts.rebote, 4); t.eq(ev.parts.extra, 3)
    t.eq(shooter.next_bonus, 0, "el Rebote se gasta como siempre")
end
function S.test_la_mejora_suma_al_escudo_del_fogueo()
    local shooter = fighter("player", { upgrades = { fogueo = 1 } })
    local ev = Bullets.resolve("fogueo", { shooter = shooter, target = fighter("rival") })[1]
    t.eq(ev.amount, 7); t.eq(ev.parts.base, 6); t.eq(ev.parts.upgrade, 1)
    t.eq(shooter.shield, 7)
    local plain = fighter("player", { upgrades = { plomo = 1 } })
    t.eq(Bullets.resolve("fogueo", { shooter = plain, target = fighter("rival") })[1].amount, 6, "la del Plomo no es del Fogueo")
end
-- Las balas mejorables se nombran en el dato: con otra entrada en el dato, la regla la aplica sin cambios.
function S.test_la_regla_no_nombra_balas()
    local up = Cfg.armero.upgrades
    up.doble = { effect = "damage", amount = 1 }
    local ok, err = pcall(function()
        local shooter = fighter("player", { upgrades = { doble = 1 } })
        local evs = Bullets.resolve("doble", { shooter = shooter, target = fighter("rival") })
        t.eq(evs[1].amount, 3); t.eq(evs[2].amount, 3, "los dos impactos")
    end)
    up.doble = nil
    if not ok then error(err, 0) end
    t.eq(Effects.upgrade_amount(fighter("player", { upgrades = { doble = 1 } }), "doble", "damage"), 0, "sin dato no suma")
end
-- En el duelo: la partida pasa sus mejoras al jugador y no al rival.
function S.test_el_duelo_lleva_la_mejora_de_la_partida()
    local run = Run.new("chico", 5)
    run.upgrades.plomo = 2
    Bot.load_and_spin(run)
    t.eq(run.duel.player.upgrades.plomo, 2)
    t.eq(run.duel.rival.upgrades, nil)
    local base = Run.new("chico", 5)
    Bot.load_and_spin(base)
    local slot
    for i = 1, run.duel.player.cylinder:size() do
        if i > 1 and run.duel.player.cylinder:live(i) == "plomo" then slot = i; break end
    end
    t.truthy(slot, "hay un Plomo cargado")
    t.eq(Preview.current(run.duel, "player", slot).total - Preview.current(base.duel, "player", slot).total, 2,
        "la previsión cuenta la mejora")
end
-- Dura toda la partida: sigue en el duelo siguiente.
function S.test_la_mejora_dura_toda_la_partida()
    local run = at_armero({ "lazo" })
    t.truthy(run:choose_event({ upgrade = "plomo", pay_bullet = 6 }))
    run:skip_reward()
    Bot.load_and_spin(run)
    t.eq(run.duel.player.upgrades.plomo, 1)
    local d = run:to_data()
    t.eq(d.upgrades.plomo, 1)
    t.eq(run.upgrades.plomo, 1)
end
function S.test_elecciones_validas_y_precio_en_bala()
    local run = at_armero()
    t.eq(run.bandolier:size(), 5)
    t.truthy(run:choose_event({ upgrade = "plomo", pay_bullet = 5 }), "paga con el Fogueo")
    t.eq(joined(run.bandolier:list()), "plomo,plomo,plomo,plomo")
    t.eq(run.upgrades.plomo, 1)
    t.eq(run.phase, "reward")
    t.eq(run.hp, 36); t.eq(Health.max(run), 36, "pagar con una bala no toca la salud")
end
function S.test_precio_en_salud_maxima()
    local run = at_armero()
    t.truthy(run:choose_event({ upgrade = "fogueo", pay_hp = true }))
    t.eq(Health.max(run), 28); t.eq(run.hp, 28, "la salud actual baja lo mismo"); t.eq(run.upgrades.fogueo, 1)
    t.eq(run.bandolier:size(), 5, "la cartuchera no cambia")
    local hurt = at_armero()
    hurt.hp = 5
    t.truthy(hurt:choose_event({ upgrade = "plomo", pay_hp = true }))
    t.eq(hurt.hp, 1, "la salud actual no baja de 1")
    t.eq(Health.max(hurt), 28)
    -- el duelo siguiente sale con la salud máxima nueva
    hurt:skip_reward()
    Bot.load_and_spin(hurt)
    t.eq(hurt.duel.player.max_hp, 28)
end
function S.test_elecciones_no_validas_no_cambian_nada()
    local run = at_armero({ "lazo" })
    rejected(run, {}, "sin elegir")
    rejected(run, { upgrade = "plomo" }, "sin pagar")
    rejected(run, { upgrade = "rebote", pay_hp = true }, "mejora que no existe")
    rejected(run, { upgrade = "plomo", pay_hp = true, pay_bullet = 6 }, "paga dos veces")
    rejected(run, { upgrade = "plomo", pay_bullet = 0 }, "posición 0")
    rejected(run, { upgrade = "plomo", pay_bullet = 7 }, "posición fuera")
    rejected(run, { upgrade = "plomo", pay_bullet = 1.5 }, "posición con decimales")
    rejected(run, { upgrade = "plomo", pay_bullet = 1 }, "Plomo fijo: no baja de 4")
    rejected(run, { upgrade = "plomo", pay_hp = false }, "pay_hp falso")
    rejected(run, 5, "no es una tabla")
end
function S.test_no_baja_la_cartuchera_de_su_minimo_ni_sin_la_bala()
    local run = at_armero()
    t.truthy(run:choose_event({ upgrade = "plomo", pay_bullet = 5 }))
    local small = Run.new("chico", 2)
    small.event, small.phase, small.reward = Events.open("armero", small.rng), "event", {}
    small.bandolier:remove(5) -- 4 balas: es el mínimo
    rejected(small, { upgrade = "plomo", pay_bullet = 4 }, "cartuchera en el mínimo")
    -- mejorar el Fogueo pagando con el único Fogueo: no queda bala que mejorar
    local one = at_armero({ "lazo" })
    rejected(one, { upgrade = "fogueo", pay_bullet = 5 }, "pagar con la única bala mejorada")
    t.truthy(one:choose_event({ upgrade = "fogueo", pay_bullet = 6 }), "pagar con otra")
    -- sin esa bala en la cartuchera
    local none = at_armero()
    none.bandolier:remove(5)
    none.bandolier:add("lazo")
    rejected(none, { upgrade = "fogueo", pay_hp = true }, "sin Fogueo en la cartuchera")
end
function S.test_la_salud_maxima_no_baja_de_1()
    local run = at_armero()
    run.max_hp_lost = 33 -- queda 7
    rejected(run, { upgrade = "plomo", pay_hp = true }, "sin salud máxima para pagar")
end
-- Una segunda vez no repite la misma mejora, pero puede sumar la otra.
function S.test_segunda_vez_suma_la_otra_y_no_la_misma()
    local run = at_armero({ "lazo", "lazo" })
    t.truthy(run:choose_event({ upgrade = "plomo", pay_bullet = 6 }))
    run.event, run.phase = Events.open("armero", run.rng), "event"
    local ok, why = run:choose_event({ upgrade = "plomo", pay_bullet = 6 })
    t.eq(ok, nil); t.truthy(why)
    t.eq(run.bandolier:size(), 6, "no se pagó")
    t.truthy(run:choose_event({ upgrade = "fogueo", pay_bullet = 6 }))
    t.eq(run.upgrades.plomo, 1); t.eq(run.upgrades.fogueo, 1)
end
-- La foto lleva la mejora y se lee de vuelta; las fotos sin el campo no tienen mejora.
function S.test_la_foto_guarda_y_lee_las_mejoras()
    local run = Run.new("chico", 4)
    run.upgrades.plomo = 2
    run.upgrades.fogueo = 2
    run:set_profile("Forastero", {})
    local data = run:to_data()
    t.eq(data.upgrades.plomo, 2); t.eq(data.upgrades.fogueo, 2)
    local p = Photos.check(data)
    t.truthy(p, "la foto es válida")
    local line = Photos.encode(p)
    t.truthy(line:find("\tfogueo=2,plomo=2$"), line)
    local back = Photos.decode(line)
    t.eq(back.upgrades.plomo, 2); t.eq(back.upgrades.fogueo, 2)
    t.eq(Photos.encode(back), line, "ida y vuelta")
    -- sin mejoras: último campo "-"
    local none = Photos.check(photo_data(Run.new("chico", 4)))
    t.truthy(Photos.encode(none):find("\t%-$"))
    t.eq(next(Photos.decode(Photos.encode(none)).upgrades), nil)
end
function S.test_fotos_sin_el_campo_no_tienen_mejora()
    local p = Photos.check(photo_data(Run.new("chico", 4)))
    p.upgrades = nil
    t.eq(next(Photos.check(p).upgrades), nil, "sin campo")
    local line = Photos.encode(Photos.check(photo_data(Run.new("chico", 4))))
    local ten = line:gsub("\t%-$", "")
    local old = Photos.decode(ten)
    t.truthy(old, "la línea de 10 campos se lee")
    t.eq(next(old.upgrades), nil)
end
function S.test_fotos_con_mejoras_no_validas_se_descartan()
    local base = photo_data(Run.new("chico", 4))
    for _, bad in ipairs({ { rebote = 2 }, { plomo = 0 }, { plomo = 2.5 }, { plomo = 100 }, { plomo = "2" }, { [1] = 2 } }) do
        local d = photo_data(Run.new("chico", 4))
        d.upgrades = bad
        t.eq((Photos.check(d)), nil, "mejora no válida")
    end
    base.upgrades = "x"
    t.eq((Photos.check(base)), nil, "no es una tabla")
    local line = Photos.encode(Photos.check(photo_data(Run.new("chico", 4)))):gsub("\t%-$", "\trebote=2")
    t.eq(Photos.decode(line), nil, "bala sin mejora en los datos")
    t.eq(Photos.decode((Photos.encode(Photos.check(photo_data(Run.new("chico", 4)))):gsub("\t%-$", "\tplomo=2,plomo=2"))), nil, "repetida")
end
-- El rival de una foto juega con la mejora de la foto.
function S.test_la_foto_rival_juega_con_su_mejora()
    local src = Run.new("chico", 4)
    src.upgrades.plomo = 2
    src:set_profile("Forastero", {})
    local photo = Photos.check(src:to_data())
    local o = Opponents.from_photo(photo)
    t.eq(Opponents.definition(o).upgrades.plomo, 2)
    local d = Duel.new({ name = "yo", hp = 40, max_hp = 40, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } },
        Opponents.definition(o), 9, Weapons.revolver)
    t.eq(d.rival.upgrades.plomo, 2)
    t.eq(d.player.upgrades, nil)
    local plain = Opponents.definition(Opponents.from_photo(Photos.check(photo_data(Run.new("chico", 4)))))
    t.eq(next(plain.upgrades), nil, "foto sin mejora")
end
-- Misma semilla y mismas decisiones: misma partida; el bot lo elige y la repetición coincide.
function S.test_el_bot_lo_elige_y_se_repite_igual()
    local found = { smart = 0, random = 0 }
    for seed = 1, 80 do
        for _, smart in ipairs({ true, false }) do
            local _, run = Bot.play_run("chico", seed, not smart, "revolver")
            local ok, step, why = Replay.verify(run.start, run.actions, Replay.summary(run))
            t.truthy(ok, "paso " .. tostring(step) .. ": " .. tostring(why))
            for _, a in ipairs(run.actions) do
                if a.t == "event" and a.choice.upgrade then
                    found[smart and "smart" or "random"] = found[smart and "smart" or "random"] + 1
                    t.truthy(run.upgrades[a.choice.upgrade], "la mejora queda en la partida")
                end
            end
        end
    end
    t.truthy(found.smart > 0, "el bot elige la mejora")
    t.truthy(found.random > 0, "el bot aleatorio la elige")
    local _, a = Bot.play_run("chico", 7, false, "revolver")
    local _, b = Bot.play_run("chico", 7, false, "revolver")
    t.eq(a.rng:get_state(), b.rng:get_state(), "misma semilla, misma partida")
end
function S.test_el_bot_no_paga_con_salud_y_no_repite()
    for seed = 1, 60 do
        local _, run = Bot.play_run("chico", seed, false, "revolver")
        t.eq(run.max_hp_lost, 0, "el bot no paga con salud")
        local taken = 0
        for _, a in ipairs(run.actions) do
            if a.t == "event" and a.choice.upgrade then taken = taken + 1 end
        end
        t.truthy(taken <= 1, "el bot elige solo la mejora del Plomo")
    end
end
return S
