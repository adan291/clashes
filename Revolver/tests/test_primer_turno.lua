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
-- Una Recortada con el límite del primer turno (D-167): sin first_turn_free. Ya ninguna arma de los datos
-- lo lleva (D-208, D-209); sirve para probar que la regla sigue ahí para armas nuevas.
local function limited_shotgun()
    local w = {}
    for k, v in pairs(Weapons.shotgun) do w[k] = v end
    w.first_turn_free = nil
    return w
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
    t.eq(Duel.first_turn_applies(Weapons.shotgun), false, "D-209: la Recortada descarga los dos caños")
    t.eq(Duel.first_turn_applies(Weapons.gatling), false, "D-208: la Trilladora dispara su ráfaga entera")
    t.eq(Duel.first_turn_applies(limited_shotgun()), true, "can_fire_all sin first_turn_free")
end

-- D-209: la Recortada descarga los dos caños en el primer turno; su freno es la recarga obligatoria.
function S.test_la_recortada_descarga_los_dos_canos_en_el_primer_turno()
    local d = duel(Weapons.shotgun)
    t.eq(d:first_turn_limited(), false)
    t.eq(d:first_turn_cap(), nil)
    t.truthy(d:can_fire_all(), "el botón de ambos caños desde el turno 1")
    local ev = d:player_fire(2)
    t.eq(of_type(ev, "first_turn_limit"), 0, "sin aviso de límite")
    t.eq(of_type(ev, "fire", "player"), 2, "los dos caños")
    t.eq(1000 - d.rival.hp, 2 * (require("src.data.bullets").plomo.effects[1].amount + (Weapons.shotgun.damage_mod or 0)), "el daño de dos Plomos")
    t.eq(d.player.cylinder:live_count(), 0, "los dos caños gastados: el turno siguiente es recarga")
    t.eq(d.phase, "rival", "el rival juega entre la descarga y la recarga")
end

function S.test_un_arma_sin_first_turn_free_sigue_recortando()
    local d = duel(limited_shotgun())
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
    local d = duel(limited_shotgun())
    local ev = d:player_fire_slots({ 2, 1 })
    t.eq(of_type(ev, "fire", "player"), 1)
    t.eq(d.player.cylinder:live(2) and true or false, false, "el caño elegido primero")
    t.eq(d.player.cylinder:live(1) and true or false, true)
    t.eq(d.actions[#d.actions].slots[2], 1, "el registro guarda la petición")
end

function S.test_un_cano_en_el_primer_turno_no_avisa()
    local d = duel(limited_shotgun())
    local ev = d:player_fire(1)
    t.eq(of_type(ev, "first_turn_limit"), 0, "no recorta nada")
    t.eq(of_type(ev, "fire", "player"), 1)
end

function S.test_despues_del_primer_turno_descarga_doble()
    local d = duel(limited_shotgun())
    d:player_fire(1)
    d:rival_turn()
    t.eq(d:first_turn_limited(), false, "segundo turno sin límite")
    d.player.cylinder:reload({ "plomo", "plomo" })
    local ev = d:player_fire(2)
    t.eq(of_type(ev, "first_turn_limit"), 0)
    t.eq(of_type(ev, "fire", "player"), 2, "los dos caños")
end

-- D-208: la Trilladora no tiene límite en el primer turno: ráfaga de 3 y calentón.
function S.test_la_trilladora_dispara_la_rafaga_entera_y_se_calienta()
    local d = duel(Weapons.gatling)
    t.eq(d:first_turn_limited(), false)
    local ev = d:player_fire()
    t.eq(of_type(ev, "first_turn_limit", "player"), 0)
    t.eq(of_type(ev, "fire", "player"), 3, "las 3 recámaras de la ráfaga")
    t.eq(d.player.cylinder.pointer, 4, "el puntero avanza 3")
    t.eq(of_type(ev, "hot", "player"), 1)
    t.eq(d.player.hot, true)
    t.eq(1000 - d.rival.hp, 3 * (3 + (Weapons.gatling.damage_mod or 0)), "el daño de tres balas")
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
    t.eq(vol.count, 3, "previsión de la ráfaga entera (D-208)")
    local hp = d.rival.hp
    d:player_fire()
    t.eq(hp - d.rival.hp, vol.total, "la previsión cuadra con el disparo")
end

function S.test_linea_de_registro()
    local d = duel(limited_shotgun())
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
    local limited = limited_shotgun()
    for _, w in ipairs({ Weapons.shotgun, Weapons.gatling, limited }) do
        local a, hp = play(w)
        local b, hp2 = play(w)
        t.eq(a, b); t.eq(hp, hp2)
        -- Solo pasa por el recorte un arma sin first_turn_free (la Recortada y la Trilladora ya no: D-209, D-208).
        t.eq(a:find("first_turn_limit", 1, true) ~= nil, w == limited, "recorte")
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
