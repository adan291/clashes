-- Spec 012 R4.1: cerrar la recarga sin girar. Gasta hold_spin_cost giros y el puntero queda en la
-- recámara 1 de la carga.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Text = require("src.ui.text")
local S = {}
local LOAD = { "plomo", "rebote", "fuego", false, "plomo", "dinamita" }
local function def(trait, bullets)
    return { name = "J", hp = 10, bullets = bullets or LOAD, trait = trait }
end
local function rival()
    return { name = "R", hp = 30, bullets = { "fogueo", "fogueo", "fogueo", "fogueo", "fogueo", "fogueo" } }
end
local function duel(seed, weapon, condition, trait)
    local d = Duel.new(def(trait), rival(), seed or 1, weapon, condition)
    if d:can_choose_spin() then d:player_choose_spin(1) end
    d.player.cylinder.pointer = 3
    return d
end
-- Estado observable, para comprobar que un rechazo no cambia nada.
local function snapshot(d)
    local p, c = d.player, d.player.cylinder
    local parts = { d.phase, d.spins_left, d.turn, #d.history, #d.actions, p.hp, c.pointer, d.rng:get_state(),
        tostring(d.reload_forced) }
    for i = 1, c:size() do parts[#parts + 1] = tostring(c:get(i)) .. (c:is_spent(i) and "*" or "") end
    for i = 1, c:size() do parts[#parts + 1] = tostring(p.last_load[i]) end
    return table.concat(parts, "|")
end
function S.test_datos()
    t.eq(Weapons.revolver.hold_spin_cost, 1)
    for _, id in ipairs({ "shotgun", "carbine", "gatling" }) do
        t.eq(Weapons[id].hold_spin_cost, nil, id .. " no gira al recargar: no lo lleva")
    end
end
function S.test_deja_el_puntero_en_la_1_y_gasta_1_giro()
    for seed = 1, 6 do
        local d = duel(seed)
        local lo = d:player_reload_start()
        t.truthy(d:can_hold_spin())
        local state = d.rng:get_state()
        local ev = assert(d:player_reload_close(lo, { hold = true }))
        t.eq(#ev, 2)
        t.eq(ev[1].type, "reload")
        local s = ev[2]
        t.eq(s.type, "spin"); t.eq(s.who, "player"); t.eq(s.slot, 1); t.eq(s.reload, true); t.eq(s.held, true)
        t.eq(s.spins_left, 1)
        t.eq(d.player.cylinder.pointer, 1)
        t.eq(d.spins_left, 1, "gasta 1 giro")
        t.eq(d.rng:get_state(), state, "no saca números del generador")
        t.eq(d.phase, "rival", "pierde el turno igual")
        local a = d.actions[#d.actions]
        t.eq(a.t, "reload"); t.eq(a.hold, true)
    end
end
function S.test_sin_hold_sigue_girando_y_no_se_apunta()
    local d = duel(2)
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[2].held, nil); t.eq(ev[2].spins_left, nil)
    t.eq(d.spins_left, 2)
    t.eq(d.actions[#d.actions].hold, nil)
end
local function refused(d, lo)
    local before = snapshot(d)
    local ev, why = d:player_reload_close(lo, { hold = true })
    t.eq(ev, nil)
    t.truthy(type(why) == "string" and why ~= "", "da el motivo")
    t.eq(snapshot(d), before, "no cambia nada")
    t.eq(d.phase, "reload", "sigue en la recarga")
    return why
end
function S.test_sin_giros_se_rechaza()
    local d = duel()
    d.spins_left = 0
    local lo = d:player_reload_start()
    t.truthy(not d:can_hold_spin())
    t.eq(refused(d, lo), "no te quedan giros")
    t.truthy(d:player_reload_close(lo), "cerrar girando sigue valiendo")
end
function S.test_con_mediodia_se_rechaza()
    local d = duel(1, nil, "mediodia")
    local lo = d:player_reload_start()
    t.eq(d.spins_left, 2)
    t.truthy(not d:can_hold_spin())
    refused(d, lo)
end
function S.test_arma_que_no_gira_se_rechaza()
    for _, id in ipairs({ "carbine", "gatling" }) do
        local w = Weapons[id]
        local d = Duel.new(def(nil, { "plomo", "plomo" }), { name = "R", hp = 30, bullets = { "fogueo" } }, 1, w)
        d.spins_left = 2 -- ni con giros
        local lo = d:player_reload_start()
        t.truthy(not d:can_hold_spin())
        t.eq(refused(d, lo), "este arma no gira al recargar")
    end
    -- Un arma que gira pero sin hold_spin_cost tampoco.
    local w = {}
    for k, v in pairs(Weapons.revolver) do w[k] = v end
    w.hold_spin_cost = nil
    local d = duel(1, w)
    refused(d, d:player_reload_start())
end
function S.test_fuera_de_la_recarga_error()
    local d = duel()
    t.truthy(not d:can_hold_spin())
    t.truthy(not pcall(d.player_reload_close, d, LOAD, { hold = true }))
end
-- Spec 015 R5.2 (D-169): su recarga gratis ya cierra sin girar; pedirlo no gasta giros.
function S.test_vale_en_la_recarga_gratis_de_la_viuda()
    local c = Characters.viuda
    local vdef = { name = c.name, hp = c.hp, trait = c.trait, forced_reload_at = c.forced_reload_at,
        bullets = c.bullets, bandolier = c.bandolier }
    local d = Duel.new(vdef, rival(), 1)
    local cyl = d.player.cylinder
    local live = cyl:live_count()
    for i = 1, cyl:size() do
        if live <= 1 then break end
        if cyl:spend(i) then live = live - 1 end
    end
    t.truthy(d:must_reload())
    local turn = d.turn
    local ev = assert(d:player_reload_close(d:player_reload_start(), { hold = true }))
    t.eq(ev[1].type, "reload"); t.eq(ev[1].forced, true)
    t.eq(ev[2].type, "spin"); t.eq(ev[2].held, true); t.eq(ev[2].slot, 1)
    t.eq(ev[3].type, "trait"); t.eq(ev[3].trait, "free_forced_reload")
    t.eq(d.phase, "player", "sigue su turno"); t.eq(d.turn, turn)
    t.eq(cyl.pointer, 1); t.eq(d.spins_left, 2, "sin gastar giro"); t.eq(ev[2].free, true)
end
function S.test_con_el_tahur_no_hay_eleccion_de_giro()
    local d = duel(4, nil, nil, "choose_spin")
    local state = d.rng:get_state()
    local ev = assert(d:player_reload_close(d:player_reload_start(), { hold = true }))
    for _, e in ipairs(ev) do t.truthy(e.type ~= "spin_options", "sin opciones") end
    t.eq(ev[2].held, true); t.eq(ev[2].chosen, nil)
    t.truthy(not d:can_choose_spin())
    t.eq(d.phase, "rival")
    t.eq(d.player.cylinder.pointer, 1); t.eq(d.spins_left, 1)
    t.eq(d.rng:get_state(), state)
end
function S.test_la_repeticion_aplica_el_hold()
    local Replay = require("src.rules.replay")
    local Run = require("src.rules.run")
    local run = Run.new("chico", 5)
    Bot.load_and_spin(run)
    local d = run.duel
    while d.phase ~= "player" do
        if d:can_choose_spin() then d:player_choose_spin(1) elseif d.phase == "rival" then d:rival_turn() else break end
    end
    if d:can_pay_incident() then d:player_pay_incident("penalty") end
    assert(d:player_reload_close(d:player_reload_start(), { hold = true }))
    t.eq(run.actions[#run.actions].hold, true)
    t.truthy(Replay.verify(run.start, run.actions, Replay.summary(run)), "se repite igual")
end
function S.test_bot_cierra_sin_girar_con_su_mejor_bala_en_la_1()
    local d = duel()
    d:player_reload_start()
    t.truthy(Bot.want_hold(d, { "dinamita", "plomo", false, false, false, false }))
    t.truthy(not Bot.want_hold(d, { "plomo", "dinamita", false, false, false, false }), "su mejor bala no está en la 1")
    t.truthy(Bot.want_hold(d, { "plomo", "plomo", false, false, false, false }), "empate: la 1 es de las mejores")
    d.spins_left = 0
    t.truthy(not Bot.want_hold(d, { "dinamita", "plomo", false, false, false, false }), "sin giros no")
end
function S.test_bot_reload_usa_hold()
    local d = Duel.new(def(nil, { "dinamita", "plomo", "plomo", false, false, false }), rival(), 3)
    d.player.cylinder.pointer = 2
    local ev = Bot.reload(d)
    local held = false
    for _, e in ipairs(ev) do if e.type == "spin" and e.held then held = true end end
    t.eq(d.player.cylinder:get(1), "dinamita")
    t.truthy(held, "con la Dinamita en la 1 cierra sin girar")
    t.eq(d.player.cylinder.pointer, 1)
end
function S.test_textos()
    t.eq(Text.CLOSE_SPIN_BUTTON, "[Espacio] Cerrar y girar")
    t.eq(Text.hold_button(1), "[G] Cerrar sin girar (gasta 1 giro): empiezas en la recámara 1")
    t.eq(Text.hold_log(1), "Cierras sin girar: empiezas en la recámara 1 (te queda 1 giro).")
    t.eq(Text.hold_log(0), "Cierras sin girar: empiezas en la recámara 1 (no te quedan giros).")
    local d = duel()
    local ev = assert(d:player_reload_close(d:player_reload_start(), { hold = true }))
    local lines = Text.describe(ev, { player = "J", rival = "R" })
    t.eq(lines[1], "Recargas el tambor y pierdes el turno.")
    t.eq(lines[2], "Cierras sin girar: empiezas en la recámara 1 (te queda 1 giro).")
end
function S.test_determinismo()
    local function play()
        local d = duel(9)
        local out = {}
        for _, e in ipairs(assert(d:player_reload_close(d:player_reload_start(), { hold = true }))) do
            out[#out + 1] = e.type .. ":" .. tostring(e.slot)
        end
        for _, e in ipairs(d:rival_turn()) do out[#out + 1] = e.type .. ":" .. tostring(e.slot) end
        return table.concat(out, ",")
    end
    t.eq(play(), play())
end
return S
