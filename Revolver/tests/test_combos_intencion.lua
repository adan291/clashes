-- Spec 012 R3.5 y R3.9 (tarea 8): combos en la intención (Duel:visible) y parejas en la carga del bot.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Bandolier = require("src.rules.bandolier")
local DuelView = require("src.ui.duel_view")
local Weapons = require("src.data.weapons")
local S = {}

local function def(bullets, hp)
    return { name = "P", hp = hp or 50, bullets = bullets }
end

local FOGUEO = { "fogueo", "fogueo", "fogueo", "fogueo", "fogueo", "fogueo" }

-- Duelo con revólver cuyo giro inicial deja el puntero del rival en `start`.
local function rival_from(start, rbullets, pbullets, condition)
    for seed = 1, 500 do
        local d = Duel.new(def(pbullets or FOGUEO, 50), def(rbullets, 99), seed, nil, condition)
        if d.rival.cylinder.pointer == start then return d end
    end
    error("ninguna semilla deja el puntero del rival en " .. start)
end

local function find(events, pred)
    for _, ev in ipairs(events) do
        if pred(ev) then return ev end
    end
end

local function rival_fire(events)
    return find(events, function(ev) return ev.type == "fire" and ev.who == "rival" end)
end

function S.test_la_intencion_del_rival_anuncia_la_mecha_corta()
    local d = rival_from(2, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    local v = d:visible("rival")
    t.eq(v[1].slot, 2); t.eq(v[1].bullet, "dinamita")
    t.eq(v[1].combo, "mecha_corta", "la intención anuncia el combo")
    t.eq(v[2].slot, 3); t.eq(v[2].combo, nil, "el Plomo no tiene combo")
    d:player_fire()
    local events = d:rival_turn()
    t.eq(rival_fire(events).slot, 2)
    local c = find(events, function(ev) return ev.type == "combo" end)
    t.truthy(c, "el rival hace el combo anunciado")
    t.eq(c.who, "rival"); t.eq(c.combo, "mecha_corta")
    -- Enlazado: la primera entrada será un clic y no anuncia combo.
    local e = rival_from(2, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" })
    e.rival.lassoed = true
    local w = e:visible("rival")
    t.eq(w[1].lassoed, true); t.eq(w[1].combo, nil, "enlazado: sin combo")
end

function S.test_salto_de_plata_la_siguiente_bala_coincide_con_la_real()
    local d = rival_from(1, { "plata", false, "plomo", "plomo", "plomo", "plomo" })
    local v = d:visible("rival")
    t.eq(v[1].slot, 1); t.eq(v[1].combo, "salto_plata")
    t.eq(v[2].slot, 3, "tras el salto la intención muestra la recámara 3, no el hueco")
    t.eq(v[2].bullet, "plomo")
    d:player_fire()
    local first = d:rival_turn()
    t.truthy(find(first, function(ev) return ev.type == "pointer_skip" and ev.to == 3 end), "el puntero salta a la 3")
    d:player_fire()
    local second = rival_fire(d:rival_turn())
    t.eq(second.slot, v[2].slot, "dispara la recámara anunciada")
    t.eq(second.bullet, v[2].bullet, "dispara la bala anunciada")
    -- El hueco puede ser una recámara gastada; salta los huecos seguidos.
    local e = rival_from(1, { "plata", "plomo", false, "plomo", "plomo", "plomo" })
    e.rival.cylinder:spend(2)
    local w = e:visible("rival")
    t.eq(w[1].combo, "salto_plata"); t.eq(w[2].slot, 4)
    e:player_fire(); e:rival_turn(); e:player_fire()
    t.eq(rival_fire(e:rival_turn()).slot, 4)
    -- Sin hueco detrás no hay salto: la siguiente es la de al lado.
    local f = rival_from(1, { "plata", "plomo", "plomo", "plomo", "plomo", "plomo" })
    local x = f:visible("rival")
    t.eq(x[1].combo, nil); t.eq(x[2].slot, 2)
end

-- Duelo con el rival armado con `weapon` y el puntero del rival en `start`.
local function rival_armed(weapon, start, rbullets)
    for seed = 1, 500 do
        local d = Duel.new(def(FOGUEO, 50), def(rbullets, 99), seed, nil, nil, weapon)
        if d.rival.cylinder.pointer == start then return d end
    end
    error("ninguna semilla deja el puntero del rival en " .. start)
end

function S.test_salto_de_plata_con_trilladora_salta_al_acabar_la_rafaga()
    local d = rival_armed(Weapons.gatling, 1, { "plata", false, "plomo", false, "plomo", "plomo", "plomo", "plomo", "plomo" })
    local v = d:visible("rival")
    t.eq(v[1].slot, 1); t.eq(v[1].combo, "salto_plata")
    t.eq(v[2].slot, 2, "la ráfaga sigue por la 2: el salto va al acabar el disparo entero")
    t.eq(v[2].bullet, nil)
    d:player_fire()
    local events = d:rival_turn()
    local fires = {}
    for _, ev in ipairs(events) do
        if ev.type == "fire" and ev.who == "rival" then fires[#fires + 1] = ev end
    end
    t.eq(#fires, 3)
    t.eq(fires[2].slot, v[2].slot, "la segunda recámara resuelta es la anunciada")
    t.eq(fires[2].bullet, v[2].bullet)
    t.truthy(find(events, function(ev) return ev.type == "pointer_skip" and ev.from == 4 and ev.to == 5 end),
        "al acabar la ráfaga el puntero salta el hueco de la 4")
end

function S.test_con_recortada_la_plata_no_anuncia_el_salto()
    local d = rival_armed(Weapons.shotgun, 1, { "plata", false })
    local v = d:visible("rival")
    t.eq(v[1].bullet, "plata")
    t.eq(v[1].combo, nil, "caños independientes: sin Salto de plata")
    d:player_fire()
    t.eq(find(d:rival_turn(), function(ev) return ev.type == "combo" end), nil, "ni en el disparo real")
end

function S.test_el_nudo_se_anuncia_solo_si_hay_escudo()
    local d = rival_from(2, { "lazo", "punta_hueca", "plomo", "plomo", "plomo", "plomo" })
    t.eq(d.player.shield, 0)
    t.eq(d:visible("rival")[1].combo, nil, "sin escudo el Nudo no hace nada")
    d.player.shield = 3
    t.eq(d:visible("rival")[1].combo, "nudo")
    d:player_fire() -- Fogueo: el jugador gana más escudo
    t.eq(d:visible("rival")[1].combo, "nudo")
    local events = d:rival_turn()
    t.truthy(find(events, function(ev) return ev.type == "combo" and ev.combo == "nudo" end))
    t.truthy(find(events, function(ev) return ev.type == "shield_break" and ev.target == "player" end))
end

function S.test_las_entradas_del_jugador_marcan_el_combo()
    for seed = 1, 500 do
        local d = Duel.new(def({ "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }), def(FOGUEO, 99), seed)
        if d.player.cylinder.pointer == 1 then
            local v = d:visible("player")
            t.eq(v[1].combo, nil); t.eq(v[2].slot, 2); t.eq(v[2].combo, "mecha_corta"); t.eq(v[3].combo, nil)
            return
        end
    end
    error("ninguna semilla deja el puntero del jugador en 1")
end

function S.test_con_tormenta_no_se_ve_el_combo()
    local d = rival_from(2, { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }, nil, "tormenta")
    t.eq(d:visible("rival")[1].combo, "mecha_corta", "las reglas siguen calculando la intención")
    local shown = DuelView.shown_rival(d, d:visible("rival"))
    t.eq(#shown, 1)
    t.eq(shown[1].intent, "hidden")
    t.eq(shown[1].combo, nil, "con Tormenta no se ve nada")
end

-- Posición de la recámara de antes en el orden de disparo.
local function before(i, n, circular)
    if circular then return (i - 2) % n + 1 end
    return i - 1
end

local function index_of(load, id)
    for i, b in ipairs(load) do if b == id then return i end end
end

function S.test_el_bot_pone_fuego_justo_antes_de_dinamita()
    local list = { "plomo", "dinamita", "plomo", "fogueo", "fuego", "plomo", "rebote", "plomo" }
    -- Revólver: la Dinamita sigue en la 1 (El Chico) y el Fuego va en la 6, justo antes.
    local load = Bot.load(Bandolier.new(list), nil, 6)
    t.eq(load[1], "dinamita"); t.eq(load[6], "fuego")
    -- Carabina (fila, sin vuelta): justo antes en la fila.
    local row = Bot.load(Bandolier.new(list), nil, 8, 1, nil, false)
    local i = index_of(row, "dinamita")
    t.truthy(i > 1); t.eq(row[i - 1], "fuego")
    -- Trilladora (3 por disparo, circular, desde la recámara 4): justo antes en el orden de disparo.
    local gat = Bot.load(Bandolier.new(list), nil, 9, 3, 4, true)
    local g = index_of(gat, "dinamita")
    t.eq(gat[before(g, 9, true)], "fuego")
    -- Sin Fuego no cambia nada: la mejor en la 1.
    local alone = Bot.load(Bandolier.new({ "plomo", "dinamita", "plomo", "plomo", "plomo", "plomo" }), nil, 6)
    t.eq(alone[1], "dinamita")
end

function S.test_el_bot_junta_las_demas_parejas()
    local list = { "plomo", "punta_hueca", "dinamita", "lazo", "fuego", "plomo", "fuego", "dinamita" }
    local load = Bot.load(Bandolier.new(list), nil, 6)
    t.truthy(index_of(load, "punta_hueca"), "la Punta hueca entra en la carga")
    t.truthy(index_of(load, "lazo"), "el Lazo entra en la carga")
    for i, b in ipairs(load) do
        if b == "dinamita" then t.eq(load[before(i, 6, true)], "fuego", "cada Dinamita con su Fuego") end
        if b == "punta_hueca" then t.eq(load[before(i, 6, true)], "lazo", "Lazo antes de Punta hueca") end
    end
    -- Salto de plata: con recámaras de sobra, la Plata queda delante de un hueco.
    local few = Bot.load(Bandolier.new({ "plomo", "plata", "plomo" }), nil, 6)
    local p = index_of(few, "plata")
    t.eq(few[p + 1], false, "Plata delante de un hueco")
    -- Las balas cargadas son las mismas que sin parejas.
    local count = 0
    for _, b in ipairs(load) do if b then count = count + 1 end end
    t.eq(count, 6)
end

return S
