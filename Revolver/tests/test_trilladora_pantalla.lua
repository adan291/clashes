-- Spec 013 R1.11 y R1.12 (tarea 5): decisión del turno caliente del rival y del bot, intención
-- "Caliente", botones, marca "CALIENTE", líneas de registro y textos de la selección.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Run = require("src.rules.run")
local Weapons = require("src.data.weapons")
local Text = require("src.ui.text")
local DuelView = require("src.ui.duel_view")
local S = {}
local G = Weapons.gatling
local POOL = { "plomo", "fogueo", "fuego", "rebote", "punta_hueca", "doble", "plata", "esquiva", "whisky", false }
local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end
local function of_type(events, ty, who)
    local out = {}
    for _, e in ipairs(events) do
        if e.type == ty and (who == nil or e.who == who) then out[#out + 1] = e end
    end
    return out
end
-- La intención del rival caliente dice lo que hace en su turno: "wait" sin disparar o "reload"
-- con hot = true. Cargas al azar con huecos para que salgan las dos decisiones.
function S.test_intencion_coincide_con_el_turno_caliente()
    local gen = love.math.newRandomGenerator(513)
    local seen = { wait = 0, reload = 0 }
    for case = 1, 120 do
        local load = {}
        for i = 1, G.capacity do load[i] = POOL[gen:random(#POOL)] end
        load[1] = "plomo" -- dispara su primera ráfaga
        local p = { name = "P", hp = 80, bullets = rep("fogueo", 6) }
        local r = { name = "R", hp = 80, bullets = load, behavior = "fixed" }
        local d = Duel.new(p, r, case, Weapons.revolver, nil, G)
        if d.phase == "player" then
            d:player_fire()
            d:rival_turn()
        end
        if d.phase == "player" and d:is_hot("rival") then
            local v = d:visible("rival")[1]
            local action = Duel.rival_action(d)
            t.eq(v.hot, true, "caso " .. case)
            t.eq(v.intent, action, "caso " .. case)
            d:player_fire()
            local ev = d:rival_turn()
            t.eq(#of_type(ev, "fire", "rival"), 0, "caso " .. case .. ": no dispara")
            if action == "wait" then
                t.eq(#of_type(ev, "wait", "rival"), 1, "caso " .. case)
            else
                local rl = of_type(ev, "reload", "rival")
                t.eq(#rl, 1, "caso " .. case); t.eq(rl[1].hot, true)
            end
            seen[action] = seen[action] + 1
        end
    end
    t.truthy(seen.wait > 0 and seen.reload > 0, "salen las dos: " .. seen.wait .. " y " .. seen.reload)
end
-- R1.12: recarga si la ráfaga siguiente tendría un clic aunque queden 3 balas vivas.
function S.test_decision_con_hueco_en_la_rafaga()
    local d = Duel.new({ name = "P", hp = 30, bullets = rep("plomo", 6) }, { name = "R", hp = 60, bullets = {} }, 1, G,
        nil, Weapons.revolver)
    local cyl = d.player.cylinder
    t.eq(Duel.hot_choice(d.player, G, true), "wait", "6 balas: la ráfaga está entera")
    cyl.pointer = 1
    cyl:set(2, false)
    t.eq(cyl:live_count(), 5)
    t.eq(Duel.hot_choice(d.player, G, true), "reload", "hueco en la recámara 2")
    t.eq(Duel.hot_choice(d.player, G, false), "wait", "sin poder recargar, espera")
end
-- El bot del jugador usa la misma decisión: espera con la ráfaga entera y recarga con un hueco.
function S.test_bot_en_turno_caliente()
    local function hot_duel()
        local d = Duel.new({ name = "P", hp = 30, bullets = rep("plomo", 6) }, { name = "R", hp = 60, bullets = {} },
            1, G, nil, Weapons.revolver)
        d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
        d:player_fire(); d:rival_turn()
        t.truthy(d:can_wait())
        return d
    end
    local d = hot_duel()
    t.eq(#of_type(Bot.player_step(d), "wait", "player"), 1, "ráfaga entera: espera")
    d = hot_duel()
    d.player.cylinder:set(5, false)
    local ev = Bot.player_step(d)
    t.eq(#of_type(ev, "wait"), 0)
    local rl = of_type(ev, "reload", "player")
    t.eq(#rl, 1, "con un hueco recarga"); t.eq(rl[1].hot, true)
end
-- Cada evento nuevo tiene su línea de registro, y sale de text.lua.
function S.test_lineas_de_registro()
    local names = { player = "El Chico", rival = "El Molinero" }
    local function one(ev)
        local lines = Text.describe({ ev }, names)
        t.eq(#lines, 1, ev.type .. " " .. ev.who)
        return lines[1]
    end
    t.eq(one({ type = "hot", who = "player" }), Text.HOT_LOG)
    t.eq(one({ type = "hot", who = "rival" }), Text.hot_log("rival", names))
    t.truthy(Text.hot_log("rival", names):find("El Molinero", 1, true))
    t.eq(one({ type = "wait", who = "player" }), Text.WAIT_LOG)
    t.eq(one({ type = "wait", who = "rival" }), Text.wait_log("rival", names))
    t.eq(one({ type = "reload", who = "player", bullets = {}, hot = true }), Text.HOT_RELOAD_LOG)
    t.truthy(one({ type = "reload", who = "rival", bullets = {}, hot = true }):find("turno caliente", 1, true))
    -- En un duelo de verdad, el calentón tras la ráfaga tiene su línea tras la del disparo.
    local d = Duel.new({ name = "P", hp = 30, bullets = rep("plomo", 6) }, { name = "R", hp = 60, bullets = {} }, 1, G,
        nil, Weapons.revolver)
    local lines = Text.describe(d:player_fire(), names)
    t.eq(lines[#lines], Text.HOT_LOG)
end
local function hot_view()
    local run = Run.new("chico", "gatling", 3)
    local events = run:close_and_spin()
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, 3)
    v:skip()
    v:keypressed("space") -- primera ráfaga
    v:skip()
    return v, run.duel
end
-- Pantalla en turno caliente: "Esperar" con Espacio y "Recargar (usa este turno)" con R, la marca
-- "CALIENTE" sobre tu tambor y Espacio que espera.
function S.test_botones_y_marca_en_turno_caliente()
    local v, d = hot_view()
    t.eq(d.phase, "player"); t.truthy(d:can_wait(), "turno caliente")
    local labels = {}
    for _, b in ipairs(v:buttons()) do labels[b.key] = b.label end
    t.eq(labels.space, Text.WAIT_BUTTON)
    t.eq(labels.r, Text.reload_button({ hot = true }))
    t.eq(labels.r, "[R] Recargar (usa este turno)")
    t.eq(DuelView.hot_marks(d, false).player, true)
    t.eq(DuelView.hot_marks(d, true).player, false, "durante la animación no se marca")
    t.eq(Text.HOT_MARK, "CALIENTE")
    v:keypressed("space")
    local waited = false
    for _, e in ipairs(d.history) do if e.type == "wait" and e.who == "player" then waited = true end end
    t.truthy(waited, "Espacio espera")
    v:skip()
    t.eq(d:is_hot("player"), false)
    t.eq(DuelView.hot_marks(d, false).player, false)
end
-- Intención del rival caliente en el panel: "Caliente: espera" o "Caliente: recarga" de text.lua.
function S.test_intencion_caliente_en_el_panel()
    local run = Run.new("chico", 3)
    run:close_and_spin()
    local d = Duel.new({ name = "P", hp = 60, bullets = rep("fogueo", 6) },
        { name = "R", hp = 60, bullets = rep("plomo", 6), behavior = "fixed" }, 2, Weapons.revolver, nil, G)
    run.duel = d
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, {}, 2)
    v:skip()
    if d.phase == "player" then v:keypressed("space"); v:skip() end
    t.truthy(d:is_hot("rival"), "el rival queda caliente")
    t.eq(DuelView.hot_marks(d, false).rival, true)
    local texts = DuelView.panel_texts(v)
    t.eq(texts.intent, Text.hot_intent("wait", true))
    t.truthy(texts.intent:find("^Caliente: espera"), texts.intent)
    t.eq(Text.hot_intent("reload", false), "Caliente: recarga")
end
-- Textos de la selección (D-142, Spec 014 R1.8): 9 recámaras, sin los 3 turnos de recarga, con la
-- punta fina y la salud del arma.
function S.test_textos_de_la_seleccion()
    t.truthy(G.pro:find("9 recámaras", 1, true), G.pro)
    t.truthy(not G.con:find("3 turnos", 1, true), G.con)
    t.truthy(G.con:find("Punta fina: -" .. tostring(-G.damage_mod) .. " por impacto", 1, true), G.con)
    t.truthy(G.con:find("Calienta", 1, true), G.con)
    local preview = require("src.ui.select").start_preview("juana", "gatling")
    t.eq(preview.hp, 22)
    t.eq(preview.horca_hp, 30)
end
return S
