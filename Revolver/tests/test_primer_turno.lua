-- Spec 015 R2.3 (D-167): primer turno de un solo disparo. Reglas, previsión, registro, determinismo
-- y repetición. La reproducción de R2.2 está en tests/test_repro_015.lua.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Preview = require("src.rules.preview")
local Replay = require("src.rules.replay")
local Text = require("src.ui.text")
local Weapons = require("src.data.weapons")
local RunData = require("src.data.run")
local Townsfolk = require("src.data.townsfolk")
local S = {}
local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end
local function of_type(events, ty, who)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == ty and (who == nil or ev.who == who) then n = n + 1 end
    end
    return n
end
-- Jugador con `weapon` y Plomo en todo; rival con revólver y Plomo, salud de sobra.
local function duel(weapon)
    local d = Duel.new({ name = "J", hp = 1000, bullets = rep("plomo", weapon.capacity) },
        { name = "R", hp = 1000, bullets = rep("plomo", 6), behavior = "fixed" },
        1, weapon, nil, Weapons.revolver)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

function S.test_el_dato_y_quien_empieza()
    t.eq(RunData.first_turn_limit, 1, "un solo disparo (D-167)")
    t.eq(Duel.FIRST, "player")
    local d = duel(Weapons.revolver)
    t.eq(d.first, "player", "empieza el jugador")
    t.eq(d.phase, "player")
end

function S.test_a_que_armas_afecta()
    t.eq(Duel.first_turn_applies(Weapons.revolver), false)
    t.eq(Duel.first_turn_applies(Weapons.carbine), false)
    t.eq(Duel.first_turn_applies(Weapons.shotgun), true, "can_fire_all")
    t.eq(Duel.first_turn_applies(Weapons.gatling), true, "shots_per_fire 3")
end

function S.test_la_recortada_dispara_un_cano_en_el_primer_turno()
    local d = duel(Weapons.shotgun)
    t.eq(d:first_turn_limited(), true, "lo dice antes de disparar")
    local ev = d:player_fire(2)
    t.eq(of_type(ev, "first_turn_limit", "player"), 1, "evento first_turn_limit")
    t.eq(of_type(ev, "fire", "player"), 1, "un solo caño")
    t.eq(d.player.cylinder:live(1) and true or false, false, "dispara el izquierdo")
    t.eq(d.player.cylinder:live(2) and true or false, true, "el derecho sigue cargado")
    t.eq(d.phase, "rival")
    t.eq(d:first_turn_limited(), false, "acabado su primer turno")
end

function S.test_con_canos_elegidos_dispara_el_primero_pedido()
    local d = duel(Weapons.shotgun)
    local ev = d:player_fire_slots({ 2, 1 })
    t.eq(of_type(ev, "fire", "player"), 1)
    t.eq(d.player.cylinder:live(2) and true or false, false, "el caño elegido primero")
    t.eq(d.player.cylinder:live(1) and true or false, true)
    t.eq(d.actions[#d.actions].slots[2], 1, "el registro guarda la petición")
end

function S.test_un_cano_en_el_primer_turno_no_avisa()
    local d = duel(Weapons.shotgun)
    local ev = d:player_fire(1)
    t.eq(of_type(ev, "first_turn_limit"), 0, "no recorta nada")
    t.eq(of_type(ev, "fire", "player"), 1)
end

function S.test_despues_del_primer_turno_descarga_doble()
    local d = duel(Weapons.shotgun)
    d:player_fire(1)
    d:rival_turn()
    t.eq(d:first_turn_limited(), false, "segundo turno sin límite")
    d.player.cylinder:reload({ "plomo", "plomo" })
    local ev = d:player_fire(2)
    t.eq(of_type(ev, "first_turn_limit"), 0)
    t.eq(of_type(ev, "fire", "player"), 2, "los dos caños")
end

function S.test_la_trilladora_dispara_1_y_se_calienta()
    local d = duel(Weapons.gatling)
    local ev = d:player_fire()
    t.eq(of_type(ev, "first_turn_limit", "player"), 1)
    t.eq(of_type(ev, "fire", "player"), 1, "1 recámara de la ráfaga")
    t.eq(d.player.cylinder.pointer, 2, "el puntero avanza 1")
    t.eq(of_type(ev, "hot", "player"), 1, "el calentón se aplica igual")
    t.eq(d.player.hot, true)
    t.eq(1000 - d.rival.hp, 4 + (Weapons.gatling.damage_mod or 0), "el daño de una bala")
end

function S.test_el_revolver_no_cambia()
    local d = duel(Weapons.revolver)
    t.eq(d:first_turn_limited(), false)
    local ev = d:player_fire()
    t.eq(of_type(ev, "first_turn_limit"), 0)
    t.eq(of_type(ev, "fire", "player"), 1)
end

function S.test_la_prevision_se_recorta_igual()
    local d = duel(Weapons.gatling)
    local vol = Preview.volley(d, "player", 3)
    t.eq(vol.count, 1, "previsión de 1 recámara")
    local hp = d.rival.hp
    d:player_fire()
    t.eq(hp - d.rival.hp, vol.total, "la previsión cuadra con el disparo")
end

function S.test_linea_de_registro()
    local d = duel(Weapons.shotgun)
    local lines = Text.describe(d:player_fire(2), { player = "J", rival = "R" })
    t.eq(lines[1], Text.FIRST_TURN_LOG)
    t.eq(Text.FIRST_TURN_LOG, "Primer turno: un solo disparo.")
end

-- Determinismo (R16.1): misma semilla, mismo primer turno y mismos eventos.
function S.test_misma_semilla_mismo_primer_turno()
    local function play(weapon)
        local d, ev0 = Duel.new({ name = "J", hp = 40, bullets = rep("plomo", weapon.capacity) },
            { name = "R", hp = 40, bullets = rep("plomo", 6) }, 11, weapon, nil, Weapons.revolver)
        local out = { d.first }
        for _, e in ipairs(ev0) do out[#out + 1] = e.type .. ":" .. tostring(e.who) .. ":" .. tostring(e.slot) end
        for _, e in ipairs(d:player_fire(weapon.can_fire_all and d:max_shots() or nil)) do
            out[#out + 1] = e.type .. ":" .. tostring(e.who) .. ":" .. tostring(e.slot)
        end
        return table.concat(out, ","), d.rival.hp
    end
    for _, w in ipairs({ Weapons.shotgun, Weapons.gatling }) do
        local a, hp = play(w)
        local b, hp2 = play(w)
        t.eq(a, b); t.eq(hp, hp2)
        t.truthy(a:find("first_turn_limit", 1, true), "pasa por el recorte")
    end
end

-- Repetición (R16.3): rachas del bot con la Recortada y la Trilladora se repiten iguales.
function S.test_la_repeticion_sigue_pasando()
    for _, w in ipairs({ "shotgun", "gatling" }) do
        for seed = 1, 3 do
            local _, run = Bot.play_run("chico", seed, false, w, Townsfolk, 4)
            local ok, step, why = Replay.verify(run.start, run.actions, Replay.summary(run))
            t.truthy(ok, w .. ", semilla " .. seed .. ", paso " .. tostring(step) .. ": " .. tostring(why))
        end
    end
end
return S
