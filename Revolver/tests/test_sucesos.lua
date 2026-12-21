-- Spec 012 R2.1 a R2.3, R2.11 y R7.2 (tarea 4): sorteo y aviso del suceso.
-- Spec 012 R2.4 a R2.9 (tarea 5): pago del jugador, del rival y de los bots.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Weapons = require("src.data.weapons")
local BulletData = require("src.data.bullets")
local Run = require("src.rules.run")
local Rng = require("src.rules.rng")
local Opponents = require("src.rules.opponents")
local Incidents = require("src.data.incidents")
local S = {}

-- Arma de prueba con 9 recámaras y recarga de 3 turnos (la Trilladora de antes de la Spec 013): la
-- regla genérica de espera de la recarga se conserva aunque ningún arma de hoy la use.
local function long_weapon()
    local w = {}
    for k, v in pairs(Weapons.gatling) do w[k] = v end
    w.capacity, w.reload_turns, w.overheat, w.max_fuses = 9, 3, nil, nil
    return w
end

local function def(bullet, hp)
    local b = {}
    for i = 1, 6 do b[i] = bullet or false end
    return { name = bullet and "P" or "R", hp = hp or 50, bullets = b }
end

local function serial(v)
    if type(v) ~= "table" then return tostring(v) end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local out = {}
    for _, k in ipairs(keys) do
        local val = v[k]
        if val == nil then val = v[tonumber(k)] end
        out[#out + 1] = k .. "=" .. serial(val)
    end
    return "{" .. table.concat(out, ",") .. "}"
end

-- Juega `turns` turnos del jugador (dispara o recarga si es obligatorio) con su rival.
local function play(d, turns)
    for _ = 1, turns do
        if d:is_over() then return end
        if d:can_pay_incident() then d:player_pay_incident("bullet") end
        if d:must_reload() then
            d:player_reload_close(d:player_reload_start())
        else
            d:player_fire()
        end
        if d.phase == "rival" then d:rival_turn() end
    end
end

local function warns(d)
    local list = {}
    for i, ev in ipairs(d.history) do
        if ev.type == "incident_warn" then list[#list + 1] = i end
    end
    return list
end

local function seed_with(pred)
    for seed = 1, 500 do
        local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        if d.incident and pred(d.incident) then return seed end
    end
    error("ninguna semilla cumple")
end

-- Partida en el duelo n (racha n - 1) contra un rival fijo, con o sin jefe y condición.
local function run_at(n, mode, opponent, extra)
    local r = Run.new("chico", "revolver", 7, mode, extra)
    r.streak = n - 1
    r.opponent = opponent or Opponents.fixed("cobrador")
    return r
end

function S.test_datos_de_los_sucesos()
    t.eq(Incidents.from_duel, 3)
    t.eq(serial(Incidents.chance), "{1=1,2=2}")
    t.eq(Incidents.warn_turn_from, 2)
    t.eq(Incidents.warn_turn_to, 4)
    t.eq(#Incidents.list, 4)
    t.eq(Incidents.bandidos.pay.bullet, "plomo")
    t.eq(Incidents.bandidos.penalty.hp, 4) -- x2 (Spec 014)
    t.eq(Incidents.estampida.pay.bullet, "fogueo")
    t.eq(Incidents.estampida.penalty.hp, 6)
    t.eq(Incidents.granero.pay.not_bullet, "plomo")
    t.eq(Incidents.granero.penalty.burn_turns, 2)
    t.eq(Incidents.cazarrecompensas.pay.any, 2)
    t.eq(Incidents.cazarrecompensas.penalty.hp, 8)
end

function S.test_la_partida_solo_permite_suceso_desde_el_duelo_3_sin_jefe_ni_condicion()
    t.eq(run_at(1):incident_allowed(), false, "duelo 1")
    t.eq(run_at(2):incident_allowed(), false, "duelo 2")
    t.eq(run_at(3):incident_allowed(), true, "duelo 3")
    t.eq(run_at(4, "pvp"):incident_allowed(), true, "pvp")
    t.eq(run_at(4, "camino"):incident_allowed(), true, "camino")
    t.eq(run_at(5, "pve", Opponents.fixed("capitan")):incident_allowed(), false, "jefe")
    t.eq(run_at(4, "pve", Opponents.fixed("cobrador", "mediodia")):incident_allowed(), false, "condición")
    t.eq(run_at(4, "practice", nil, { rival = "cobrador" }):incident_allowed(), false, "práctica")
end

function S.test_nunca_hay_suceso_en_el_duelo_1_ni_en_practica()
    for seed = 1, 40 do
        local r = Run.new("chico", "revolver", seed)
        r:close_and_spin()
        t.eq(r.duel.incident, nil, "duelo 1, semilla " .. seed)
        local p = Run.new("chico", "revolver", seed, "practice", { rival = "cobrador" })
        p.streak = 5
        p:close_and_spin()
        t.eq(p.duel.incident, nil, "práctica, semilla " .. seed)
    end
end

function S.test_la_partida_pasa_el_permiso_al_duelo()
    local with, boss, cond = 0, 0, 0
    for seed = 1, 40 do
        local r = run_at(3)
        r.rng = Rng.new(seed)
        r:close_and_spin()
        if r.duel.incident then with = with + 1 end
        local b = run_at(5, "pve", Opponents.fixed("capitan"))
        b.rng = Rng.new(seed)
        b:close_and_spin()
        if b.duel.incident then boss = boss + 1 end
        local c = run_at(4, "pve", Opponents.fixed("cobrador", "mediodia"))
        c.rng = Rng.new(seed)
        c:close_and_spin()
        if c.duel.incident then cond = cond + 1 end
    end
    t.truthy(with > 0, "el duelo 3 saca algún suceso")
    t.eq(boss, 0, "con jefe")
    t.eq(cond, 0, "con condición")
end

function S.test_frecuencia_cerca_de_1_de_2_en_2000_duelos()
    local count, ids, turns = 0, {}, {}
    for seed = 1, 2000 do
        local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        if d.incident then
            count = count + 1
            ids[d.incident.id] = true
            turns[d.incident.warn_turn] = true
            t.truthy(d.incident.warn_turn >= 2 and d.incident.warn_turn <= 4, "turno del aviso")
        end
    end
    t.near(count / 2000, 0.5, 0.05, "frecuencia")
    for _, id in ipairs(Incidents.list) do t.truthy(ids[id], "sale " .. id) end
    t.truthy(turns[2] and turns[3] and turns[4], "salen los turnos 2, 3 y 4")
end

function S.test_sin_permiso_no_saca_numeros_de_mas()
    for seed = 1, 50 do
        local d = Duel.new(def("plomo"), def(), seed)
        local g = Rng.new(seed)
        g:random(6); g:random(6) -- los dos giros iniciales
        t.eq(d.rng:get_state(), g:get_state(), "solo los giros iniciales, semilla " .. seed)
        t.eq(d.incident, nil)
        local f = Duel.new(def("plomo"), def(), seed, nil, nil, nil, false)
        t.eq(serial(f.history), serial(d.history), "false igual que sin argumento")
        play(d, 10)
        play(f, 10)
        t.eq(serial(f.history), serial(d.history), "mismo duelo entero")
        t.eq(#warns(d), 0, "sin aviso")
    end
    -- Con permiso sí saca la tirada de probabilidad.
    local a = Duel.new(def("plomo"), def(), 3)
    local b = Duel.new(def("plomo"), def(), 3, nil, nil, nil, true)
    t.truthy(a.rng:get_state() ~= b.rng:get_state(), "con permiso hay tirada")
    t.eq(serial(a.history), serial(b.history), "los giros iniciales no cambian")
end

function S.test_misma_semilla_mismo_suceso_en_el_mismo_turno()
    for seed = 1, 60 do
        local a = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        local b = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        t.eq(serial(a.incident), serial(b.incident), "mismo sorteo")
        play(a, 6)
        play(b, 6)
        t.eq(serial(a.history), serial(b.history), "mismos eventos")
    end
end

function S.test_el_aviso_sale_una_vez_en_su_turno_con_el_pago_de_cada_lado()
    for _, turn in ipairs({ 2, 3, 4 }) do
        local seed = seed_with(function(inc) return inc.warn_turn == turn end)
        local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
        play(d, 6)
        local list = warns(d)
        t.eq(#list, 1, "un solo aviso")
        local ev = d.history[list[1]]
        t.eq(ev.id, d.incident.id)
        t.eq(ev.due.player, turn + 1, "el jugador paga en su turno siguiente")
        t.eq(ev.due.rival, turn, "el rival paga en su turno siguiente")
        -- Va justo tras el inicio del turno warn_turn del jugador.
        local n = 0
        for i = 1, list[1] do
            local e = d.history[i]
            if e.type == "turn" and e.who == "player" then n = n + 1 end
        end
        t.eq(n, turn, "en el turno " .. turn .. " del jugador")
    end
end

function S.test_el_aviso_sale_tras_quemaduras_mechas_y_perdida_de_escudo()
    local seed = seed_with(function(inc) return inc.warn_turn == 2 end)
    local d = Duel.new(def("plomo"), def(), seed, nil, nil, nil, true)
    d:player_fire()
    d.player.burn_turns = 1
    d.player.shield = 3
    -- Dos mechas del jugador: una estalla y otra avanza al empezar su turno.
    d.player.fuses = { { turns = 1, damage = 1 }, { turns = 2, damage = 1 } }
    local ev = d:rival_turn()
    local turn, burn, fuse, tick, lost, warn
    for i, e in ipairs(ev) do
        if e.type == "turn" and e.who == "player" then turn = i end
        if e.type == "damage" and e.cause == "burn" then burn = i end
        if e.type == "damage" and e.cause == "fuse" then fuse = i end
        if e.type == "fuse_tick" then tick = i end
        if e.type == "shield_lost" and e.target == "player" then lost = i end
        if e.type == "incident_warn" then warn = i end
    end
    t.truthy(turn and burn and fuse and tick and lost and warn, "salen los seis eventos")
    t.truthy(turn < burn and burn < fuse and fuse < tick and tick < lost and lost < warn,
        "orden: turno, quemadura, mechas, escudo, aviso")
end

function S.test_sin_aviso_si_el_duelo_acaba_al_empezar_el_turno()
    local seed = seed_with(function(inc) return inc.warn_turn == 2 end)
    local d = Duel.new(def("plomo", 1), def(), seed, nil, nil, nil, true)
    d:player_fire()
    d.player.burn_turns = 1
    d:rival_turn()
    t.truthy(d:is_over(), "la quemadura lo mata")
    t.eq(#warns(d), 0, "sin aviso")
end

-- Pago (tarea 5, R2.4 a R2.9) -----------------------------------------------------------------

-- Duelo con el suceso `id` avisado en el turno opts.warn (2) del jugador y los punteros en la 1.
-- opts: php, rhp, pw, rw (por defecto el revólver para los dos), warn.
local function forced(id, pbul, rbul, opts)
    opts = opts or {}
    local d = Duel.new({ name = "P", hp = opts.php or 50, bullets = pbul },
        { name = "R", hp = opts.rhp or 50, bullets = rbul }, 1, opts.pw, nil, opts.rw or Weapons.revolver)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    d.incident = { id = id, warn_turn = opts.warn or 2 }
    return d
end

local function none() return { false, false, false, false, false, false } end
local function all(id) return { id, id, id, id, id, id } end

-- Dispara los turnos 1 y 2 del jugador: el rival paga en su turno 2 y el jugador empieza el 3.
local function to_due(d)
    d:player_fire()
    d:rival_turn()
    d:player_fire()
    return d:rival_turn()
end

local function find(list, pred)
    for i, e in ipairs(list) do
        if pred(e) then return e, i end
    end
end

local function pay_of(list, who)
    return find(list, function(e) return e.type == "incident_pay" and e.who == who end)
end

local function spent_of(list, who)
    local out = {}
    for _, e in ipairs(list) do
        if e.type == "spent" and e.who == who and e.incident then out[#out + 1] = e.slot end
    end
    return table.concat(out, ",")
end

function S.test_bandidos_con_bala_gasta_la_recamara_mas_lejana_y_no_mueve_el_puntero()
    local d = forced("bandidos", { "plomo", "plomo", "plomo", "fogueo", "plomo", "fogueo" }, all("plomo"))
    local ev = to_due(d)
    -- El rival (puntero en la 2) paga con bala: la recámara 6, antes de disparar.
    local rp, ri = pay_of(ev, "rival")
    t.eq(rp.method, "bullet", "el rival paga con bala")
    t.eq(serial(rp.slots), "{1=6}")
    t.eq(spent_of(ev, "rival"), "6")
    local _, rf = find(ev, function(e) return e.type == "fire" and e.who == "rival" end)
    t.truthy(ri < rf, "paga al empezar su turno, antes de disparar")
    -- El jugador (puntero en la 3) elige: la recámara 5, la última Plomo en el orden 3,4,5,6,1,2.
    t.eq(d.phase, "incident")
    local choice = find(ev, function(e) return e.type == "incident_choice" end)
    t.eq(choice.who, "player")
    t.eq(choice.id, "bandidos")
    t.eq(serial(choice.slots), "{1=5}")
    t.eq(choice.penalty.hp, 4)
    t.eq(d:incident_slots("player")[1], 5)
    local pay = d:player_pay_incident("bullet")
    local p = pay_of(pay, "player")
    t.eq(p.method, "bullet")
    t.eq(p.amount, 1)
    t.eq(serial(p.slots), "{1=5}")
    t.eq(spent_of(pay, "player"), "5")
    t.truthy(d.player.cylinder:is_spent(5), "la 5 queda gastada")
    t.eq(d.player.cylinder.pointer, 3, "el puntero no se mueve")
    t.eq(d.phase, "player", "sigue su turno")
    t.eq(d.incident.paid.player, "bullet")
    t.eq(serial(d.actions[#d.actions]), "{method=bullet,t=incident}", "se apunta la acción")
    t.truthy(d:can_fire(), "puede disparar")
end

function S.test_bandidos_con_castigo_pierde_4_de_salud()
    local d = forced("bandidos", all("plomo"), none())
    local ev = to_due(d)
    local rp = pay_of(ev, "rival")
    t.eq(rp.method, "penalty", "el rival sin Plomo paga castigo")
    t.eq(d.rival.hp, 50 - 6 - 4, "dos Plomos y el castigo")
    local hp = d.player.hp
    local pay = d:player_pay_incident("penalty")
    local p = pay_of(pay, "player")
    t.eq(p.method, "penalty")
    t.eq(p.amount, 4)
    local loss = find(pay, function(e) return e.type == "hp_loss" end)
    t.eq(loss.who, "player")
    t.eq(loss.amount, 4)
    t.eq(d.player.hp, hp - 4)
    t.eq(spent_of(pay, "player"), "", "no gasta balas")
    t.eq(d.player.cylinder:live_count(), 4, "las 4 balas siguen vivas")
end

function S.test_estampida_con_bala_y_con_castigo()
    local d = forced("estampida", { "plomo", "plomo", "plomo", "fogueo", "plomo", "fogueo" }, all("plomo"))
    local ev = to_due(d)
    local rp = pay_of(ev, "rival")
    t.eq(rp.method, "penalty", "el rival sin Fogueo")
    t.eq(rp.amount, 6)
    t.eq(serial(d:incident_slots("player")), "{1=6}", "el último Fogueo en el orden")
    local pay = d:player_pay_incident("bullet")
    t.eq(spent_of(pay, "player"), "6")
    -- Sin Fogueo, castigo directo: sin elección y sigue en "player".
    local e = forced("estampida", all("plomo"), all("plomo"))
    local ev2 = to_due(e)
    t.eq(find(ev2, function(x) return x.type == "incident_choice" end), nil, "sin elección")
    t.eq(e.phase, "player")
    local p = pay_of(ev2, "player")
    t.eq(p.method, "penalty")
    t.eq(p.amount, 6)
    t.eq(e.player.hp, 50 - 6 - 6, "dos Plomos del rival y el castigo")
end

function S.test_granero_con_bala_y_con_quemadura()
    local d = forced("granero", { "plomo", "plomo", "plomo", "fogueo", "plomo", "plomo" }, all("plomo"))
    local ev = to_due(d)
    local rp = pay_of(ev, "rival")
    t.eq(rp.method, "penalty", "el rival solo tiene Plomo")
    t.eq(rp.amount, 2)
    local burn = find(ev, function(e) return e.type == "burn" and e.incident end)
    t.eq(burn.target, "rival")
    t.eq(burn.turns, 2)
    t.eq(d.rival.burn_turns, 2)
    t.eq(serial(d:incident_slots("player")), "{1=4}", "una bala que no es Plomo")
    t.eq(spent_of(d:player_pay_incident("bullet"), "player"), "4")
    -- La quemadura del rival es normal: le quita salud en su turno siguiente.
    d:player_fire()
    local nxt = d:rival_turn()
    local dmg = find(nxt, function(e) return e.type == "damage" and e.cause == "burn" and e.target == "rival" end)
    t.truthy(dmg and dmg.amount == BulletData.fuego.burn_damage, "quema en su turno")
end

function S.test_la_quemadura_del_granero_la_para_el_escudo()
    local d = forced("granero", { "plomo", "plomo", "fogueo", "plomo", "plomo", "plomo" }, none())
    to_due(d)
    d:player_pay_incident("penalty")
    t.eq(d.player.burn_turns, 2)
    d:player_fire() -- Fogueo de la recámara 3: escudo
    t.truthy(d.player.shield >= BulletData.fuego.burn_damage, "con escudo")
    local hp = d.player.hp
    local ev = d:rival_turn()
    local dmg = find(ev, function(e) return e.type == "damage" and e.cause == "burn" and e.target == "player" end)
    t.eq(dmg.amount, 0, "el escudo para la quemadura")
    t.eq(dmg.absorbed, BulletData.fuego.burn_damage)
    t.eq(d.player.hp, hp)
end

function S.test_cazarrecompensas_con_dos_balas_y_con_una_sola_bala_viva()
    local d = forced("cazarrecompensas", all("plomo"), { "plomo", "plomo", false, false, false, false })
    local ev = to_due(d)
    local rp = pay_of(ev, "rival")
    t.eq(rp.method, "penalty", "el rival con 1 bala viva paga castigo")
    t.eq(rp.amount, 8)
    t.eq(serial(d:incident_slots("player")), "{1=6,2=5}", "las dos más lejanas")
    local pay = d:player_pay_incident("bullet")
    t.eq(pay_of(pay, "player").amount, 2)
    t.eq(spent_of(pay, "player"), "6,5")
    -- El jugador con 1 sola bala viva: castigo directo.
    local e = forced("cazarrecompensas", { "plomo", "plomo", "plomo", false, false, false }, none())
    local ev2 = to_due(e)
    t.eq(e.phase, "player")
    t.eq(pay_of(ev2, "player").method, "penalty")
    t.eq(e.player.hp, 50 - 8)
end

function S.test_el_castigo_no_mata_ni_lo_paran_escudo_ni_esquiva()
    local d = forced("bandidos", all("plomo"), none())
    to_due(d)
    d.player.hp, d.player.shield, d.player.dodge = 2, 5, true
    local pay = d:player_pay_incident("penalty")
    t.eq(d.player.hp, 1, "no baja de 1")
    t.eq(find(pay, function(e) return e.type == "hp_loss" end).amount, 1, "pierde lo que puede")
    t.eq(d.player.shield, 5, "el escudo no lo para")
    t.eq(d.player.dodge, true, "la Esquiva no se gasta")
    t.eq(d:is_over(), false)
    -- Con 1 de salud no pierde nada y el duelo sigue.
    local e = forced("bandidos", all("plomo"), none())
    e:player_fire()
    e:rival_turn()
    e:player_fire()
    e.rival.hp = 1
    local ev = e:rival_turn()
    t.eq(pay_of(ev, "rival").amount, 0)
    t.eq(e.rival.hp, 1)
    t.eq(e:is_over(), false, "un suceso nunca mata")
end

function S.test_si_se_gasta_la_recamara_actual_el_siguiente_disparo_es_clic()
    local d = forced("bandidos", { "fogueo", "fogueo", "plomo", "fogueo", "fogueo", "fogueo" }, none())
    to_due(d)
    t.eq(serial(d:incident_slots("player")), "{1=3}", "el único Plomo es el actual")
    d:player_pay_incident("bullet")
    local ev = d:player_fire()
    local fire = find(ev, function(e) return e.type == "fire" end)
    t.eq(fire.slot, 3)
    t.eq(fire.was_spent, true)
    t.truthy(find(ev, function(e) return e.type == "click" end), "clic")
end

function S.test_con_la_recortada_paga_antes_el_cano_derecho()
    local d = forced("bandidos", { "plomo", "plomo" }, all("plomo"), { pw = Weapons.shotgun })
    d:player_fire() -- caño izquierdo
    d:rival_turn()
    d:player_reload_start() -- turno 2 (aviso): recarga los dos caños
    d:player_reload_close({ "plomo", "plomo" })
    d:rival_turn()
    t.eq(d.phase, "incident")
    t.eq(serial(d:incident_slots("player")), "{1=2}", "el derecho")
    local pay = d:player_pay_incident("bullet")
    t.eq(spent_of(pay, "player"), "2")
    t.truthy(d.player.cylinder:live(1), "el izquierdo sigue cargado")
end

function S.test_quien_espera_una_recarga_paga_en_su_turno_real()
    local nine = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }
    local d = forced("bandidos", nine, none(), { pw = long_weapon() })
    d:player_fire()
    d:rival_turn()
    d:player_reload_close(d:player_reload_start()) -- turno 2 (aviso): recarga de 3 turnos
    t.eq(d.player.reload_wait, 2)
    local ev = d:rival_turn()
    local rp, ri = pay_of(ev, "rival")
    t.eq(rp.method, "penalty", "el rival paga en su turno 2")
    local choice, ci = find(ev, function(e) return e.type == "incident_choice" end)
    t.truthy(choice, "el jugador elige al volver")
    local last_wait = 0
    for i, e in ipairs(ev) do
        if e.type == "reload_wait" and e.who == "player" then last_wait = i end
    end
    t.truthy(ri < last_wait and last_wait < ci, "tras los turnos de espera")
    t.eq(d.player.turns, 3, "en su turno real 3")
    t.eq(d.phase, "incident")
end

function S.test_due_y_pago_con_el_rival_en_espera_de_recarga()
    local rbul = { "plomo", "plomo", "plomo", false, false, false, false, false, false }
    local d = forced("bandidos", all("plomo"), rbul, { rw = long_weapon(), warn = 4 })
    d:player_fire(); d:rival_turn() -- R1: dispara sus 3 balas
    d:player_fire(); d:rival_turn() -- R2: recarga (espera 2)
    d:player_fire()
    local ev = d:rival_turn() -- espera 1; turno 4 del jugador: aviso
    local warn = find(ev, function(e) return e.type == "incident_warn" end)
    t.truthy(warn, "aviso en el turno 4")
    t.eq(d.rival.turns, 2)
    t.eq(warn.due.player, 5)
    t.eq(warn.due.rival, 3, "el siguiente turno real del rival")
    d:player_fire()
    ev = d:rival_turn() -- espera 0; turno 5 del jugador: paga
    t.eq(pay_of(ev, "rival"), nil, "el rival aún espera")
    t.eq(d.phase, "incident")
    d:player_pay_incident("bullet")
    d:player_fire()
    ev = d:rival_turn() -- turno real 3 del rival
    local rp = pay_of(ev, "rival")
    t.truthy(rp, "paga en su turno real")
    t.eq(rp.method, "bullet")
    t.eq(d.rival.turns, 3)
end

function S.test_accion_no_valida_en_fase_incident_lanza_error_sin_tocar_nada()
    local d = forced("bandidos", all("plomo"), all("plomo"))
    to_due(d)
    t.eq(d.phase, "incident")
    t.eq(d:can_fire(), false)
    t.eq(d:can_spin(), false)
    t.eq(d:can_reload(), false)
    t.eq(d:must_reload(), false)
    local function snap()
        return serial({ h = #d.history, a = #d.actions, phase = d.phase, rng = d.rng:get_state(),
            p = d.player, r = d.rival.hp, spins = d.spins_left })
    end
    local before = snap()
    local tries = {
        function() d:player_fire() end,
        function() d:player_fire_slots({ 1 }) end,
        function() d:player_spin() end,
        function() d:player_reload_start() end,
        function() d:player_choose_spin(1) end,
        function() d:rival_turn() end,
        function() d:player_pay_incident("otra") end,
        function() d:player_pay_incident() end,
    }
    for i, f in ipairs(tries) do
        t.eq(pcall(f), false, "acción " .. i .. " rechazada")
        t.eq(snap(), before, "acción " .. i .. " no cambia nada")
    end
    -- Fuera de la fase "incident" tampoco vale pagar.
    d:player_pay_incident("penalty")
    t.eq(pcall(function() d:player_pay_incident("penalty") end), false, "ya pagado")
end

function S.test_el_duelo_que_acaba_antes_no_cobra()
    local d = forced("bandidos", all("plomo"), all("plomo"))
    d:player_fire()
    d:rival_turn() -- turno 2: aviso
    d.rival.hp = 1
    d:player_fire()
    t.truthy(d:is_over(), "gana antes de cobrar")
    t.eq(pay_of(d.history, "rival"), nil)
    t.eq(pay_of(d.history, "player"), nil)
    -- El jugador cae por la quemadura al empezar su turno de pago: el rival ya pagó, él no.
    local e = forced("bandidos", all("plomo"), none())
    e:player_fire()
    e:rival_turn()
    e:player_fire()
    e.player.hp, e.player.burn_turns = 1, 1
    e:rival_turn()
    t.truthy(e:is_over(), "cae al empezar su turno")
    t.truthy(pay_of(e.history, "rival"), "el rival pagó en su turno")
    t.eq(pay_of(e.history, "player"), nil, "el jugador no paga")
    t.eq(e.incident.paid.player, nil)
end

function S.test_el_bot_paga_segun_r2_8()
    local function at_choice(id, pbul, hp)
        local d = forced(id, pbul, none())
        to_due(d)
        t.eq(d.phase, "incident", id)
        d.player.hp = hp
        return d
    end
    t.eq(Bot.incident_method(at_choice("bandidos", all("plomo"), 50)), "bullet", "Plomo: con bala")
    t.eq(Bot.incident_method(at_choice("estampida", all("fogueo"), 50)), "bullet", "Fogueo: con bala")
    local fuego = { "plomo", "plomo", "fuego", "plomo", "plomo", "plomo" }
    t.eq(Bot.incident_method(at_choice("granero", fuego, 14)), "penalty", "salud 14 > 3 x 4")
    t.eq(Bot.incident_method(at_choice("granero", fuego, 12)), "bullet", "salud 12, no más del triple")
    local two = { "plomo", "plomo", "plomo", "plomo", "rebote", "fuego" }
    t.eq(Bot.incident_method(at_choice("cazarrecompensas", two, 26)), "penalty", "salud 26 > 3 x 8")
    t.eq(Bot.incident_method(at_choice("cazarrecompensas", two, 24)), "bullet", "salud 24")
    local with_plomo = { "plomo", "plomo", "plomo", "plomo", "fuego", "plomo" }
    t.eq(Bot.incident_method(at_choice("cazarrecompensas", with_plomo, 50)), "bullet", "perdería un Plomo")
    -- El bot juega la fase "incident" y el duelo termina.
    local d = at_choice("granero", fuego, 50)
    Bot.play_duel(d)
    t.truthy(d:is_over())
    t.eq(d.incident.paid.player, "penalty")
    local r = at_choice("bandidos", all("plomo"), 50)
    Bot.play_duel(r, Rng.new(5))
    t.truthy(r:is_over(), "el bot aleatorio también")
    t.truthy(r.incident.paid.player, "y paga")
end

function S.test_mismo_duelo_con_suceso_mismos_eventos()
    local paid = 0
    for seed = 1, 60 do
        local a = Duel.new(def("plomo"), def("plomo"), seed, nil, nil, nil, true)
        local b = Duel.new(def("plomo"), def("plomo"), seed, nil, nil, nil, true)
        Bot.play_duel(a)
        Bot.play_duel(b)
        t.eq(serial(a.history), serial(b.history), "semilla " .. seed)
        t.eq(serial(a.actions), serial(b.actions))
        if pay_of(a.history, "player") then paid = paid + 1 end
        -- Repetir las acciones apuntadas da el mismo duelo.
        local c = Duel.new(def("plomo"), def("plomo"), seed, nil, nil, nil, true)
        for _, act in ipairs(a.actions) do
            if act.t == "fire" then c:player_fire(act.n)
            elseif act.t == "spin" then c:player_spin()
            elseif act.t == "reload" then c:player_reload_start(); assert(c:player_reload_close(act.bullets, act.hold and { hold = true } or nil))
            elseif act.t == "incident" then c:player_pay_incident(act.method)
            elseif act.t == "rival" then c:rival_turn()
            else error("acción " .. act.t) end
        end
        t.eq(serial(c.history), serial(a.history), "repetido, semilla " .. seed)
    end
    t.truthy(paid > 10, "hay pagos del jugador")
end

return S
