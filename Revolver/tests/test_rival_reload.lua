-- Recarga del rival (Spec 003 R4.1, R4.2, R4.3).
local t = require("tests.t")
local Duel = require("src.rules.duel")

local S = {}

local RIVAL = { "plomo", "fuego", false, "dinamita", "plomo", "doble" }
local PLAYER = { "fogueo", "fogueo", "fogueo", "fogueo", "fogueo", "fogueo" }

local function def(name, hp, bullets)
    return { name = name, hp = hp, bullets = bullets }
end

-- Duelo en el que el jugador solo tiene Fogueo y el rival RIVAL; punteros en la recámara 1.
local function duel(seed, weapon)
    local d = Duel.new(def("J", 30, PLAYER), def("R", 30, RIVAL), seed or 1, weapon)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

local function spend_all(cyl)
    for i = 1, cyl:size() do cyl:spend(i) end
end

local function count(events, typ, who)
    local n = 0
    for _, e in ipairs(events) do
        if e.type == typ and (who == nil or e.who == who) then n = n + 1 end
    end
    return n
end

-- Turno del jugador: dispara, o recarga su última carga si es obligatorio.
local function player_act(d)
    if d:must_reload() then
        assert(d:player_reload_close(d:player_reload_start()))
    else
        d:player_fire()
    end
end

local function find(events, typ, who)
    for i, e in ipairs(events) do
        if e.type == typ and (who == nil or e.who == who) then return e, i end
    end
end

function S.test_rival_sin_balas_recarga_sin_disparar_ni_danar()
    local d = duel()
    spend_all(d.rival.cylinder)
    d:player_fire()
    local hp = d.player.hp
    local ev = d:rival_turn()
    t.eq(count(ev, "fire", "rival"), 0, "no dispara")
    t.eq(count(ev, "damage"), 0, "sin daño")
    t.eq(count(ev, "reload", "rival"), 1)
    t.eq(d.player.hp, hp)
    t.eq(d.phase, "player", "turno del jugador")
    local r = find(ev, "reload", "rival")
    t.eq(r.forced, true)
end

function S.test_recarga_mismas_balas_en_el_mismo_orden()
    local d = duel()
    spend_all(d.rival.cylinder)
    d:player_fire()
    local ev = d:rival_turn()
    local r = find(ev, "reload", "rival")
    local c = d.rival.cylinder
    for i = 1, 6 do
        t.eq(c:get(i), RIVAL[i] or nil, "recámara " .. i)
        t.eq(r.bullets[i], RIVAL[i], "evento recámara " .. i)
        t.eq(c:is_spent(i), false)
    end
    t.eq(c:live_count(), 5)
end

function S.test_recarga_y_gira_antes_del_turno_del_jugador()
    local d = duel(7)
    spend_all(d.rival.cylinder)
    d:player_fire()
    local ev = d:rival_turn()
    local _, ir = find(ev, "reload", "rival")
    local s, is = find(ev, "spin", "rival")
    local _, it = find(ev, "turn", "player")
    t.truthy(s and s.reload, "giro tras recargar")
    t.eq(s.spins_left, nil)
    t.truthy(ir < is and is < it, "reload, spin y turno del jugador en orden")
    t.eq(d.rival.cylinder.pointer, s.slot)
end

function S.test_arma_sin_giro_tras_recargar_no_gira()
    local Weapons = require("src.data.weapons")
    local w = {}
    for k, v in pairs(Weapons.revolver) do w[k] = v end
    w.spin_on_reload = false
    local d = duel(1, w)
    spend_all(d.rival.cylinder)
    d.rival.cylinder.pointer = 3
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(count(ev, "spin", "rival"), 0)
    t.eq(d.rival.cylinder.pointer, 3)
end

function S.test_quemadura_y_mecha_antes_de_recargar()
    local d = duel()
    spend_all(d.rival.cylinder)
    d.rival.burn_turns = 2
    d.rival.fuses = { { turns = 1, damage = 3 } }
    d:player_fire()
    local ev = d:rival_turn()
    local _, ib = find(ev, "damage")
    local _, ir = find(ev, "reload", "rival")
    t.truthy(ib and ib < ir, "daños de inicio de turno antes de recargar")
    t.eq(count(ev, "damage"), 2, "quemadura y mecha")
end

function S.test_si_la_quemadura_lo_mata_no_recarga()
    local d = duel()
    spend_all(d.rival.cylinder)
    d.rival.hp = 1
    d.rival.burn_turns = 1
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(count(ev, "reload"), 0)
    t.eq(d.winner, "player")
end

function S.test_con_una_bala_viva_dispara()
    local d = duel()
    local c = d.rival.cylinder
    for i = 2, 6 do c:spend(i) end
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(count(ev, "fire", "rival"), 1)
    t.eq(count(ev, "reload"), 0)
    t.eq(c:live_count(), 0)
end

function S.test_intencion_recarga_y_desconocida()
    local d = duel()
    spend_all(d.rival.cylinder)
    local v = d:visible("rival")
    t.eq(#v, 2)
    t.eq(v[1].intent, "reload"); t.eq(v[1].slot, nil); t.eq(v[1].bullet, nil)
    t.eq(v[2].intent, "unknown"); t.eq(v[2].slot, nil); t.eq(v[2].bullet, nil)
end

function S.test_intencion_despues_recarga_con_la_ultima_bala()
    local d = duel()
    local c = d.rival.cylinder
    for i = 2, 6 do c:spend(i) end
    local v = d:visible("rival")
    t.eq(v[1].intent, "fire"); t.eq(v[1].slot, 1); t.eq(v[1].bullet, "plomo")
    t.eq(v[2].intent, "reload")
end

function S.test_intencion_normal_y_clic_de_gastada()
    local d = duel()
    local c = d.rival.cylinder
    c:spend(2) -- la siguiente está gastada: clic, no recarga (quedan otras vivas)
    local v = d:visible("rival")
    t.eq(v[1].intent, "fire"); t.eq(v[1].bullet, "plomo")
    t.eq(v[2].intent, "fire"); t.eq(v[2].slot, 2); t.eq(v[2].bullet, nil)
    -- La última viva está más adelante: la actual es clic y la siguiente dispara.
    local d2 = duel()
    local c2 = d2.rival.cylinder
    for i = 1, 6 do if i ~= 2 then c2:spend(i) end end
    v = d2:visible("rival")
    t.eq(v[1].intent, "fire"); t.eq(v[1].bullet, nil)
    t.eq(v[2].intent, "fire"); t.eq(v[2].bullet, "fuego")
end

-- La intención mostrada coincide con lo que hace el rival, en duelos largos con recargas.
function S.test_intencion_coincide_con_el_turno_en_muchos_duelos()
    local reloads = 0
    for seed = 1, 40 do
        local d = Duel.new(def("J", 200, PLAYER), def("R", 200, RIVAL), seed)
        local prev_next
        for _ = 1, 60 do
            if d:is_over() then break end
            player_act(d)
            if d:is_over() then break end
            local v = d:visible("rival")
            if prev_next and prev_next.intent ~= "unknown" then
                t.eq(v[1].intent, prev_next.intent, "la siguiente pasa a ser la actual")
                t.eq(v[1].slot, prev_next.slot)
                t.eq(v[1].bullet, prev_next.bullet)
            end
            local ev = d:rival_turn()
            if v[1].intent == "reload" then
                t.eq(count(ev, "reload", "rival"), 1, "anunció recarga")
                t.eq(count(ev, "fire", "rival"), 0)
                reloads = reloads + 1
            else
                local f = find(ev, "fire", "rival")
                if f then
                    t.eq(f.slot, v[1].slot, "dispara la anunciada")
                    t.eq(f.bullet, v[1].bullet)
                end
            end
            prev_next = v[2]
        end
    end
    t.truthy(reloads > 0, "hubo recargas del rival")
end

function S.test_rival_sin_ninguna_bala_no_recarga()
    local d = Duel.new(def("J", 30, PLAYER), def("R", 30, { false, false, false, false, false, false }), 1)
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(count(ev, "reload"), 0)
    t.eq(count(ev, "fire", "rival"), 1, "clic")
    t.eq(d:visible("rival")[1].intent, "fire")
end

function S.test_determinismo_con_recargas_del_rival()
    local function trace(seed)
        local d = Duel.new(def("J", 200, PLAYER), def("R", 200, RIVAL), seed)
        for _ = 1, 40 do
            if d:is_over() then break end
            player_act(d)
            if d:is_over() then break end
            d:rival_turn()
        end
        local out = {}
        for _, e in ipairs(d.history) do
            out[#out + 1] = e.type .. ":" .. tostring(e.who) .. ":" .. tostring(e.slot) .. ":" .. tostring(e.amount)
        end
        return table.concat(out, ",")
    end
    for seed = 1, 10 do
        local a = trace(seed)
        t.eq(a, trace(seed), "semilla " .. seed)
        t.truthy(a:find("reload:rival", 1, true), "hay recarga del rival")
    end
end

return S
