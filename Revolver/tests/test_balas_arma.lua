-- Spec 012 R5 (tarea 12): balas de arma en las reglas. Postas, Cierre, Metralla y Trébol se resuelven
-- igual en cualquier tambor; solo la oferta depende del arma (tarea 13).
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local BulletData = require("src.data.bullets")
local S = {}

local function fill(list, n, with)
    local out = {}
    for i = 1, n do
        local v = list[i]
        if v == nil then v = with or false end
        out[i] = v
    end
    return out
end

-- Duelo con el arma `weapon` para los dos lados. El rival tiene 60 de salud y Fogueo (no hace daño).
-- Salud con la escala x2 de la Spec 014.
-- Tras crearlo, el puntero del jugador queda en la recámara 1.
local function duel(bullets, weapon, opts)
    opts = opts or {}
    local w = Weapons[weapon or "revolver"]
    local p = { name = "J", hp = 40, bullets = fill(bullets, w.capacity), trait = opts.trait,
        forced_reload_at = opts.forced_reload_at }
    local r = { name = "R", hp = 60, bullets = opts.rival or fill({}, w.capacity, "fogueo"), behavior = opts.behavior }
    local d = Duel.new(p, r, opts.seed or 1, w, nil, w)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3; test_primer_turno.lua)
    if d:can_choose_spin() then d:player_choose_spin(1) end
    d.player.cylinder.pointer = 1
    return d
end

local function of_type(events, ty, bullet)
    local out = {}
    for _, ev in ipairs(events) do
        if ev.type == ty and (not bullet or ev.bullet == bullet) then out[#out + 1] = ev end
    end
    return out
end

local function effects(events, effect)
    local out = {}
    for _, ev in ipairs(events) do
        if ev.type == "bullet_effect" and (not effect or ev.effect == effect) then out[#out + 1] = ev end
    end
    return out
end

function S.test_datos()
    t.eq(BulletData.postas.damage, 2); t.eq(BulletData.postas.hits_double, 2)
    t.eq(BulletData.cierre.damage, 1) -- Spec 016 R6.1
    t.eq(BulletData.metralla.damage, 2); t.eq(BulletData.metralla.burn_turns, 2); t.eq(BulletData.metralla.burn_damage, 2)
    t.eq(BulletData.trebol.damage, 4); t.eq(BulletData.trebol.refund_spins, 1)
end

-- Postas --------------------------------------------------------------------------------------------
function S.test_postas_con_un_cano_un_impacto()
    local d = duel({ "postas", "plomo" }, "shotgun")
    local ev = d:player_fire_slots({ 1 })
    local hits = of_type(ev, "damage", "postas")
    t.eq(#hits, 1); t.eq(hits[1].amount, 2)
    t.eq(#effects(ev), 0)
    t.eq(d.rival.hp, 58)
end

function S.test_postas_en_descarga_doble_dos_impactos_con_escudo_por_impacto()
    local d = duel({ "postas", "plomo" }, "shotgun")
    d.rival.shield = 4
    local ev = d:player_fire_slots({ 1, 2 })
    local fx = effects(ev, "triple")
    t.eq(#fx, 1); t.eq(fx[1].who, "player"); t.eq(fx[1].bullet, "postas"); t.eq(fx[1].hits, 2)
    local hits = of_type(ev, "damage", "postas")
    t.eq(#hits, 2)
    t.eq(hits[1].absorbed, 2); t.eq(hits[1].amount, 0)
    t.eq(hits[2].absorbed, 2); t.eq(hits[2].amount, 0)
    t.eq(d.rival.hp, 60 - 3, "las Postas, en el escudo; 3 del Plomo")
end

function S.test_postas_con_el_chico_cada_resolucion_mira_la_descarga()
    local d = duel({ "postas", "plomo" }, "shotgun", { trait = "double_first_slot" })
    local ev = d:player_fire_slots({ 1 })
    t.eq(#of_type(ev, "damage", "postas"), 2, "un caño: dos resoluciones de 1 impacto")
    t.eq(#effects(ev, "triple"), 0)
    d = duel({ "postas", "plomo" }, "shotgun", { trait = "double_first_slot" })
    ev = d:player_fire_slots({ 1, 2 })
    t.eq(#effects(ev, "triple"), 2, "descarga doble: cada resolución hace sus 2 impactos")
    t.eq(#of_type(ev, "damage", "postas"), 4)
end

function S.test_postas_en_otro_tambor()
    local d = duel({ "postas" }, "revolver")
    local ev = d:player_fire()
    t.eq(#of_type(ev, "damage", "postas"), 1, "revólver: disparo de 1 recámara")
    d = duel({ "postas", "plomo", "plomo" }, "gatling")
    ev = d:player_fire()
    t.eq(#effects(ev, "triple"), 1, "ráfaga de 3 recámaras: descarga de varias")
    t.eq(#of_type(ev, "damage", "postas"), 2)
end

-- Cierre --------------------------------------------------------------------------------------------
function S.test_cierre_ultima_de_la_fila_recarga_sin_perder_el_turno()
    local d = duel({ "plomo", "cierre" }, "carbine")
    d:player_fire()
    d:rival_turn()
    local ev = d:player_fire()
    local fx = effects(ev, "free_reload")
    t.eq(#fx, 1); t.eq(fx[1].who, "player"); t.eq(fx[1].bullet, "cierre"); t.eq(fx[1].slot, 2)
    t.eq(fx[1].already, nil)
    t.eq(d.player.free_reload, true)
    d:rival_turn()
    t.truthy(d:must_reload())
    ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].type, "reload"); t.eq(ev[1].free, true)
    t.eq(d.phase, "player", "sigue su turno")
    t.eq(d.player.reload_wait, 0)
    t.eq(d.player.free_reload, false, "se gasta en esta recarga")
    t.truthy(d:can_fire())
end

function S.test_cierre_no_ultima_no_hace_nada()
    local d = duel({ "cierre", "plomo" }, "carbine")
    local ev = d:player_fire()
    t.eq(#effects(ev), 0)
    t.eq(d.player.free_reload, false)
    t.eq(#of_type(ev, "damage", "cierre"), 1)
end

function S.test_cierre_no_se_acumula()
    local d = duel({ "cierre" }, "carbine")
    d.player.free_reload = true
    local ev = d:player_fire()
    t.eq(effects(ev, "free_reload")[1].already, true)
    d:rival_turn()
    ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].free, true); t.eq(d.phase, "player")
    ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].free, nil, "la segunda recarga ya cuesta el turno")
    t.eq(d.phase, "rival")
end

function S.test_cierre_con_la_viuda_no_anade_nada()
    local d = duel({ "cierre" }, "revolver", { trait = "free_forced_reload",
        forced_reload_at = Characters.viuda.forced_reload_at })
    t.truthy(d:must_reload(), "con 1 bala viva recarga gratis")
    assert(d:player_reload_close(d:player_reload_start()))
    d.player.cylinder.pointer = 1
    d:player_fire()
    t.eq(d.player.free_reload, true)
    d:rival_turn()
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].free, nil)
    t.eq(d.player.free_reload, false)
    t.eq(of_type(ev, "trait")[1].trait, "free_forced_reload")
end

function S.test_cierre_en_otro_tambor_y_para_el_rival()
    -- Trilladora (Spec 013 R1.5): tras la ráfaga del Cierre el turno es caliente; la recarga gratis
    -- se gasta, no cuesta el siguiente turno y el turno termina (no se puede disparar).
    local d = duel({ "plomo", "plomo", "cierre" }, "gatling")
    local ev = d:player_fire()
    t.eq(#effects(ev, "free_reload"), 1)
    d:rival_turn()
    t.eq(d:reload_cost().hot, true)
    ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].hot, true); t.eq(ev[1].free, nil); t.eq(d.player.free_reload, false)
    t.eq(d.player.reload_wait, 0); t.eq(d.phase, "rival")
    d:rival_turn()
    t.eq(d.phase, "player"); t.truthy(d:can_fire(), "el turno siguiente dispara")
    -- Rival con Carabina: tras su Cierre recarga gratis y dispara en el mismo turno.
    d = duel({ "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }, "carbine",
        { rival = fill({ "cierre" }, 8) })
    d:player_fire()
    ev = d:rival_turn()
    t.eq(#effects(ev, "free_reload"), 1); t.eq(d.rival.free_reload, true)
    d:player_fire()
    ev = d:rival_turn()
    local reload = of_type(ev, "reload")[1]
    t.eq(reload.who, "rival"); t.eq(reload.free, true)
    local fires = of_type(ev, "fire")
    t.eq(#fires, 1, "dispara tras la recarga gratis"); t.eq(fires[1].bullet, "cierre")
    t.eq(d.rival.reload_wait, 0)
    t.eq(d.phase, "player")
end

-- Metralla ------------------------------------------------------------------------------------------
function S.test_metralla_rafaga_entera_con_dano_quema()
    local d = duel({ "metralla", "plomo", "plomo" }, "gatling")
    d.rival.burn_turns = 1
    local ev = d:player_fire()
    local fx = effects(ev, "burn")
    t.eq(#fx, 1); t.eq(fx[1].who, "player"); t.eq(fx[1].bullet, "metralla"); t.eq(fx[1].turns, 2)
    local burn = of_type(ev, "burn", "metralla")[1]
    t.eq(burn.target, "rival"); t.eq(burn.turns, 2); t.eq(burn.amount, 2)
    t.eq(d.rival.burn_turns, 2, "renueva, no acumula")
end

function S.test_metralla_un_impacto_parado_por_escudo_no_quema()
    local d = duel({ "metralla", "plomo", "plomo" }, "gatling")
    d.rival.shield = 2
    local ev = d:player_fire()
    t.eq(#effects(ev), 0)
    t.eq(d.rival.burn_turns, 0)
    d = duel({ "plomo", "metralla", false }, "gatling")
    ev = d:player_fire()
    t.eq(#effects(ev), 0, "una recámara vacía en la ráfaga")
    d = duel({ "metralla", "plomo", "plomo" }, "gatling")
    d.rival.dodge = true
    ev = d:player_fire()
    t.eq(#effects(ev), 0, "la Esquiva anula un impacto")
end

function S.test_metralla_en_otro_tambor()
    local d = duel({ "metralla" }, "revolver")
    local ev = d:player_fire()
    t.eq(#effects(ev), 0, "disparo de 1 recámara: no es ráfaga")
    t.eq(d.rival.burn_turns, 0)
    d = duel({ "metralla", "plomo" }, "shotgun")
    ev = d:player_fire_slots({ 1, 2 })
    t.eq(#effects(ev, "burn"), 1, "descarga de los dos caños con daño")
    t.eq(d.rival.burn_turns, 2)
end

-- Trébol --------------------------------------------------------------------------------------------
local TREBOLES = { "trebol", "trebol", "trebol", "trebol", "trebol", "trebol" }

function S.test_trebol_tras_giro_voluntario_recupera_el_giro()
    local d = duel(TREBOLES, "revolver")
    d:player_spin()
    t.eq(d.spins_left, 1)
    local ev = d:player_fire()
    local fx = effects(ev, "refund_spin")
    t.eq(#fx, 1); t.eq(fx[1].who, "player"); t.eq(fx[1].bullet, "trebol"); t.eq(fx[1].amount, 1)
    t.eq(fx[1].spins_left, 2)
    t.eq(d.spins_left, 2)
    t.eq(of_type(ev, "damage", "trebol")[1].amount, 4)
end

function S.test_trebol_sin_giro_o_tras_giro_de_recarga_no_devuelve()
    local d = duel(TREBOLES, "revolver")
    d.spins_left = 1
    local ev = d:player_fire()
    t.eq(#effects(ev), 0, "sin giro")
    d:rival_turn()
    assert(d:player_reload_close(d:player_reload_start())) -- gira al recargar: no es voluntario
    d:rival_turn()
    ev = d:player_fire()
    t.eq(#effects(ev), 0, "tras el giro de recarga")
    t.eq(d.spins_left, 1)
end

function S.test_trebol_el_giro_de_un_turno_anterior_no_cuenta()
    local d = duel(TREBOLES, "revolver")
    d:player_spin()
    assert(d:player_reload_close(d:player_reload_start())) -- gira, recarga y pasa el turno
    d:rival_turn()
    local ev = d:player_fire()
    t.eq(#effects(ev), 0)
    t.eq(d.spins_left, 1)
end

function S.test_trebol_nunca_supera_los_giros_del_arma()
    local d = duel(TREBOLES, "revolver")
    d.player.spun = true
    local ev = d:player_fire()
    t.eq(#effects(ev), 0)
    t.eq(d.spins_left, Weapons.revolver.voluntary_spins)
end

function S.test_trebol_en_otro_tambor_solo_dano()
    local d = duel({ "trebol" }, "carbine")
    local ev = d:player_fire()
    t.eq(#effects(ev), 0)
    t.eq(of_type(ev, "damage", "trebol")[1].amount, 4)
    t.eq(d.spins_left, 0)
end

function S.test_trebol_vale_para_el_rival()
    local seen = 0
    for seed = 1, 30 do
        local d = duel({ "plomo" }, "revolver", { seed = seed, behavior = "tactical",
            rival = { false, "trebol", "trebol", "trebol", "trebol", "trebol" } })
        d:player_fire()
        d.rival.cylinder.pointer = 1 -- recámara vacía: el rival táctico gira
        local ev = d:rival_turn()
        local spin = of_type(ev, "spin")[1]
        t.truthy(spin and spin.voluntary, "gira")
        local fire = of_type(ev, "fire")[1]
        local fx = effects(ev, "refund_spin")
        if fire.bullet == "trebol" then
            seen = seen + 1
            t.eq(#fx, 1); t.eq(fx[1].who, "rival"); t.eq(d.rival.spins_left, 2)
        else
            t.eq(#fx, 0); t.eq(d.rival.spins_left, 1)
        end
    end
    t.truthy(seen > 0, "algún giro cae en un Trébol")
end

-- Determinismo --------------------------------------------------------------------------------------
local function play(weapon, bullets, seed)
    local d = duel(bullets, weapon, { seed = seed, rival = fill({ "plomo", "cierre", "trebol", "metralla" },
        Weapons[weapon].capacity, "postas") })
    for _ = 1, 40 do
        if d:is_over() then break end
        if d.phase == "player" then
            if d:must_reload() then
                assert(d:player_reload_close(d:player_reload_start()))
            elseif d:can_wait() then -- turno caliente de la Trilladora (Spec 013)
                d:player_wait()
            elseif d:can_spin() and d.turn % 3 == 1 then
                d:player_spin()
            elseif Weapons[weapon].independent_barrels then
                local slots = {}
                for i = 1, d.player.cylinder:size() do if d.player.cylinder:live(i) then slots[#slots + 1] = i end end
                d:player_fire_slots(slots)
            else
                d:player_fire()
            end
        elseif d.phase == "choose" then
            d:player_choose_spin(1)
        elseif d.phase == "incident" then
            d:player_pay_incident("penalty")
        else
            d:rival_turn()
        end
    end
    local parts = {}
    for _, ev in ipairs(d.history) do
        parts[#parts + 1] = table.concat({ ev.type, tostring(ev.who or ev.target), tostring(ev.bullet),
            tostring(ev.effect), tostring(ev.amount), tostring(ev.slot), tostring(ev.free) }, ",")
    end
    return table.concat(parts, ";")
end

function S.test_determinismo()
    local cases = {
        { "revolver", { "trebol", "cierre", "postas", "metralla", "trebol", "plomo" } },
        { "shotgun", { "postas", "metralla" } },
        { "carbine", { "plomo", "trebol", "postas", "cierre" } },
        { "gatling", { "metralla", "plomo", "plomo", "postas", "cierre", "trebol" } },
    }
    for _, c in ipairs(cases) do
        local a = play(c[1], c[2], 5)
        t.eq(play(c[1], c[2], 5), a, c[1] .. ": misma semilla, mismos eventos")
        t.truthy(a:find("bullet_effect", 1, true), c[1] .. ": alguna bala de arma hace su efecto")
    end
end

return S
