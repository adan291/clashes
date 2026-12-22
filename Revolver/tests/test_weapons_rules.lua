-- Armas en las reglas (Spec 006, tarea 7; R3.1, R3.2): tambor no circular, varios disparos, dos caños,
-- recarga de varios turnos y salud máxima. Las reglas leen parámetros, nunca el id del arma.
local t = require("tests.t")
local Weapons = require("src.data.weapons")
local Duel = require("src.rules.duel")
local Cylinder = require("src.rules.cylinder")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Health = require("src.rules.health")

local S = {}

local function raises(fn, msg)
    t.truthy(not pcall(fn), msg or "se esperaba un error")
end

local function def(hp, bullets, trait)
    return { name = "x", hp = hp, bullets = bullets, trait = trait }
end

local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end

local function count(events, type_, who)
    local n = 0
    for _, e in ipairs(events) do
        if e.type == type_ and (who == nil or e.who == who or e.source == who) then n = n + 1 end
    end
    return n
end

-- Rival sin balas que hacer daño: dispara clics, así que nunca toca al jugador.
local function dummy(hp) return def(hp or 100, {}) end

-- Recortada sin giro automático (D-069 lo activa por equilibrio): las pruebas de dos caños parten
-- del caño 1 y comprueban la regla, no el número de balance.
local function fixed(w)
    local c = {}
    for k, v in pairs(w) do c[k] = v end
    c.spin_on_start, c.spin_on_reload = false, false
    return c
end

function S.test_datos_de_las_cuatro_armas()
    t.eq(#Weapons.order, 4)
    for _, id in ipairs(Weapons.order) do
        local w = Weapons[id]
        for _, k in ipairs({ "capacity", "circular", "shots_per_fire", "can_fire_all", "reload_turns",
            "max_hp_mod", "layout", "unlock_streak", "voluntary_spins", "spin_on_start", "spin_on_reload" }) do
            t.truthy(w[k] ~= nil, id .. " tiene " .. k)
        end
    end
    t.eq(Weapons.shotgun.capacity, 2); t.eq(Weapons.shotgun.can_fire_all, true); t.eq(Weapons.shotgun.independent_barrels, true); t.eq(Weapons.shotgun.voluntary_spins, 0)
    t.eq(Weapons.carbine.capacity, 8); t.eq(Weapons.carbine.circular, false); t.eq(Weapons.carbine.layout, "row")
    -- Spec 013 R1 (D-142) y Spec 014 R1 (D-156): 9 recámaras, recarga de 1 turno, calentón, 1 mecha; salud -3 provisional (-6 con la escala x2).
    t.eq(Weapons.gatling.capacity, 9); t.eq(Weapons.gatling.shots_per_fire, 3)
    t.eq(Weapons.gatling.reload_turns, 1); t.eq(Weapons.gatling.max_hp_mod, -6)
    t.eq(Weapons.gatling.overheat, true); t.eq(Weapons.gatling.max_fuses, 1)
    for _, id in ipairs({ "revolver", "shotgun", "carbine" }) do
        t.truthy(not Weapons[id].overheat, id .. " sin calentón"); t.eq(Weapons[id].max_fuses, nil, id)
    end
    t.eq(Weapons.revolver.unlock_streak, 0)
    for _, id in ipairs({ "shotgun", "carbine", "gatling" }) do t.eq(Weapons[id].voluntary_spins, 0) end
end

function S.test_ninguna_regla_nombra_un_arma()
    for _, name in ipairs(love.filesystem.getDirectoryItems("src/rules")) do
        if name:match("%.lua$") then
            local src = love.filesystem.read("src/rules/" .. name)
            for _, id in ipairs(Weapons.order) do
                t.truthy(not src:find('"' .. id .. '"', 1, true), name .. " nombra " .. id)
                t.truthy(not src:find("Weapons." .. id, 1, true), name .. " usa Weapons." .. id)
            end
        end
    end
end

function S.test_tambor_no_circular()
    local c = Cylinder.new(rep("plomo", 3), 3, false)
    t.eq(c.circular, false)
    t.eq(c:live_ahead(), 3)
    c.pointer = 3
    t.eq(c:index_ahead(1), nil, "no hay recámara tras la última")
    t.eq(c:peek(1), nil)
    local _, i = c:fire_advance()
    t.eq(i, 3); t.eq(c.pointer, 4, "no vuelve a la 1")
    t.eq(c:live_ahead(), 0, "sin balas por delante aunque queden vivas detrás")
    t.eq(c:live_count(), 3, "las no gastadas siguen contando")
    -- Circular (por defecto): igual que antes.
    local r = Cylinder.new(rep("plomo", 3), 3)
    r.pointer = 3
    r:fire_advance()
    t.eq(r.pointer, 1); t.eq(r:live_ahead(), 3)
end

function S.test_carabina_recarga_al_llegar_al_final()
    local d, ev = Duel.new(def(10, rep("plomo", 8)), dummy(), 3, Weapons.carbine)
    t.eq(count(ev, "spin"), 0, "no gira al empezar")
    t.eq(d.player.cylinder.pointer, 1); t.eq(d.spins_left, 0)
    t.truthy(not d:can_spin())
    for k = 1, 8 do
        t.truthy(d:can_fire(), "dispara la " .. k)
        local fev = d:player_fire()
        t.eq(fev[1].slot, k)
        d:rival_turn()
    end
    t.eq(d.player.cylinder.pointer, 9, "pasa de la última")
    t.truthy(d:must_reload(), "recarga obligatoria")
    t.truthy(not d:can_fire())
    t.eq(#d:visible("player"), 0, "no hay recámaras por delante")
    local rev = d:player_reload_close(d:player_reload_start())
    t.eq(count(rev, "spin"), 0, "recargar no gira")
    t.eq(d.player.cylinder.pointer, 1, "vuelve a la recámara 1")
    t.eq(d.phase, "rival")
    d:rival_turn()
    t.truthy(d:can_fire())
end

function S.test_carabina_recarga_si_lo_que_queda_esta_vacio()
    local d = Duel.new(def(10, { "plomo", false, false, false, false, false, false, false }), dummy(), 1, Weapons.carbine)
    t.truthy(not d:must_reload())
    d:player_fire(); d:rival_turn()
    t.truthy(d:must_reload(), "solo quedan recámaras vacías por delante")
end

function S.test_rival_no_circular_recarga_al_final()
    local rival = def(100, rep("plomo", 2))
    local d = Duel.new(def(100, rep("plomo", 2)), rival, 1, fixed(Weapons.shotgun))
    local reloads = 0
    for _ = 1, 6 do
        if d:must_reload() then d:player_reload_close(d:player_reload_start()) else d:player_fire(1) end
        if d.phase == "rival" then reloads = reloads + count(d:rival_turn(), "reload", "rival") end
    end
    t.truthy(reloads >= 1, "el rival recarga al agotar los caños")
end

function S.test_recortada_uno_o_dos_caños()
    local function duel()
        local d = Duel.new(def(10, { "plomo", "plomo" }), dummy(100), 2, fixed(Weapons.shotgun))
        d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
        return d
    end
    local d = duel()
    t.truthy(d:can_fire_all()); t.eq(d:max_shots(), 2)
    local both = d:player_fire_slots({ 1, 2 })
    t.eq(count(both, "fire"), 2); t.eq(both[1].volley, 1); t.eq(both[1].volley_of, 2)
    t.eq(both[1].slot, 1)
    local seen = {}
    for _, e in ipairs(both) do if e.type == "fire" then seen[#seen + 1] = e.slot end end
    t.eq(table.concat(seen, ","), "1,2")
    d:rival_turn()
    t.truthy(d:must_reload(), "con los dos disparados, recarga")
    local loss2 = 100 - d.rival.hp
    -- Un caño cada vez daña lo mismo en total y deja el otro para el turno siguiente.
    local e = duel()
    local one = e:player_fire_slots({ 2 })
    t.eq(count(one, "fire"), 1); t.eq(one[1].volley, nil)
    e:rival_turn()
    t.truthy(not e:must_reload()); t.eq(e:max_shots(), 1); t.truthy(not e:can_fire_all())
    e:player_fire_slots({ 1 })
    t.eq(100 - e.rival.hp, loss2)
    e:rival_turn()
    t.truthy(e:must_reload())
end

function S.test_recortada_no_gira_y_un_cano_detras_sigue_disponible()
    local d, ev = Duel.new(def(10, { "plomo", "plomo" }), dummy(), 3, Weapons.shotgun)
    t.eq(count(ev, "spin", "player"), 0, "no gira al empezar")
    d:player_fire_slots({ 2 })
    d:rival_turn()
    t.truthy(not d:must_reload(), "el caño 1 sigue disponible")
    local one = d:player_fire_slots({ 1 })
    t.eq(one[1].slot, 1)
    t.eq(Health.max(Run.new("chico", "shotgun", 1)), 16, "-4 de salud máxima")
end

function S.test_recortada_numero_de_caños_no_valido()
    local d = Duel.new(def(10, { "plomo", "plomo" }), dummy(), 2, fixed(Weapons.shotgun))
    raises(function() d:player_fire_slots({ 3 }) end)
    raises(function() d:player_fire_slots({}) end)
    raises(function() d:player_fire_slots({ 1, 1 }) end)
    d:player_fire_slots({ 1 }); d:rival_turn()
    raises(function() d:player_fire_slots({ 1 }) end, "el caño ya está gastado")
end

function S.test_trilladora_tres_por_disparo()
    local d, ev = Duel.new(def(10, rep("plomo", 9)), dummy(), 4, Weapons.gatling)
    d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
    t.eq(count(ev, "spin"), 0)
    local fev = d:player_fire()
    local slots = {}
    for _, e in ipairs(fev) do if e.type == "fire" then slots[#slots + 1] = e.slot end end
    t.eq(table.concat(slots, ","), "1,2,3")
    t.eq(count(fev, "spent"), 3)
    t.eq(d.player.cylinder.pointer, 4)
    t.eq(d:max_shots(), 3)
    d:rival_turn()
    raises(function() d:player_fire(3) end, "turno caliente")
    d:player_wait(); d:rival_turn()
    raises(function() d:player_fire(1) end, "n distinto de shots_per_fire")
    t.eq(count(d:player_fire(3), "fire"), 3)
    t.eq(d.player.cylinder.pointer, 7)
    d:rival_turn(); d:player_wait(); d:rival_turn()
    t.eq(count(d:player_fire(3), "fire"), 3)
    t.eq(d.player.cylinder.pointer, 1, "da la vuelta tras 9")
end

function S.test_trilladora_se_corta_si_el_rival_cae()
    local d = Duel.new(def(10, rep("plomo", 6)), dummy(1), 4, Weapons.gatling)
    local ev = d:player_fire()
    t.eq(count(ev, "fire"), 1, "la primera lo deja a 0")
    t.truthy(d:is_over()); t.eq(d.winner, "player")
    t.eq(ev[#ev].type, "win")
end

-- Arma de prueba con 9 recámaras y recarga de 3 turnos (la Trilladora de antes de la Spec 013): la
-- regla genérica de espera se conserva aunque ningún arma de hoy la use (design.md de la Spec 013).
local function long_weapon()
    local w = {}
    for k, v in pairs(Weapons.gatling) do w[k] = v end
    w.capacity, w.reload_turns, w.overheat, w.max_fuses = 9, 3, nil, nil
    return w
end

function S.test_recarga_de_varios_turnos()
    local function after_reload(weapon, bullets)
        local d = Duel.new(def(50, bullets), def(50, rep("plomo", 9)), 6, weapon)
        if d.phase ~= "player" then error("fase " .. d.phase) end
        local rev = d:player_reload_close(d:player_reload_start())
        t.eq(count(rev, "reload"), 1)
        local ev = d:rival_turn()
        return d, ev
    end
    local dg, evg = after_reload(Weapons.gatling, rep("plomo", 6))
    t.eq(count(evg, "turn", "rival"), 1, "la Trilladora recarga en 1 turno")
    t.eq(count(evg, "reload_wait"), 0); t.eq(dg.phase, "player")
    local d, ev = after_reload(long_weapon(), rep("plomo", 9))
    t.eq(count(ev, "turn", "rival"), 3, "el rival juega tres turnos")
    t.eq(count(ev, "reload_wait", "player"), 2)
    t.eq(d.phase, "player"); t.eq(d.player.reload_wait, 0)
    t.eq(ev[#ev].type, "turn"); t.eq(ev[#ev].who, "player")
    local d1, ev1 = after_reload(Weapons.revolver, rep("plomo", 6))
    t.eq(count(ev1, "turn", "rival"), 1, "una recarga de un turno: el rival juega uno")
    t.eq(count(ev1, "reload_wait"), 0)
    t.eq(d1.phase, "player")
end

function S.test_recarga_larga_del_rival_cede_turnos_al_jugador()
    -- Rival sin balas vivas (todas gastadas) recarga y pierde el turno siguiente.
    local d = Duel.new(def(100, rep("plomo", 9)), def(100, { "plomo", "plomo", "plomo" }), 5, long_weapon())
    local waits, reloads, player_turns = 0, 0, 0
    for _ = 1, 3 do -- 3 ráfagas: las 9 recámaras de la trilladora
        d:player_fire()
        local ev = d:rival_turn()
        waits = waits + count(ev, "reload_wait", "rival")
        reloads = reloads + count(ev, "reload", "rival")
        player_turns = player_turns + count(ev, "turn", "player")
    end
    t.eq(reloads, 1); t.eq(waits, 1)
    t.eq(player_turns, 3, "el jugador sigue teniendo su turno cada vez")
end

function S.test_rasgos_por_recamara_resuelta()
    -- El Chico: el doble de la recámara 1 dentro de un disparo de tres.
    -- Sin el primer turno de un solo disparo (Spec 015 R2.3): d.first = nil en los tres duelos.
    local d = Duel.new(def(10, rep("plomo", 9), "double_first_slot"), dummy(), 1, Weapons.gatling)
    d.first = nil
    local ev = d:player_fire()
    t.eq(count(ev, "damage", "player"), 4, "1 doble + 2 sencillas")
    t.eq(count(ev, "trait"), 1)
    -- El Predicador: la cadena suma desde la segunda recámara de la misma bala.
    local p = Duel.new({ name = "p", hp = 10, bullets = rep("plomo", 9), trait = "chain_bonus", chain_bonus = 1 },
        dummy(), 1, Weapons.gatling)
    p.first = nil
    local pev = p:player_fire()
    t.eq(count(pev, "trait"), 2, "recámaras 2 y 3")
    local q = Duel.new(def(10, rep("plomo", 9)), dummy(), 1, Weapons.gatling)
    q.first = nil
    q:player_fire()
    t.truthy(100 - p.rival.hp > 100 - q.rival.hp, "con cadena da más")
end

function S.test_salud_de_la_carabina_por_modo()
    local run = Run.new("viuda", "carbine", 7)
    local hp = run.character.hp
    t.eq(run.hp, hp)
    run:close_and_spin()
    t.eq(run.duel.player.max_hp, hp)
    t.eq(Health.max({ character = run.character, weapon = run.weapon, mode = "pvp" }), hp - 2)
end

function S.test_salud_maxima_y_arma_en_la_partida()
    local g = Run.new("chico", "gatling", 7)
    -- Salud 20 de la carga de antes del bloque D (x2) con el max_hp_mod de la Trilladora (-6).
    local hp = 20 + Weapons.gatling.max_hp_mod
    t.eq(Health.max(g), hp); t.eq(g.hp, hp); t.eq(g.weapon, Weapons.gatling); t.eq(g.weapon_id, "gatling")
    t.eq(g:loadout():size(), 9)
    g:close_and_spin()
    t.eq(g.duel.player.max_hp, hp); t.eq(g.duel.player.hp, hp)
    t.eq(g.duel.weapon, Weapons.gatling)
    t.eq(g:to_data().weapon, "gatling"); t.eq(#g:to_data().load, 9)
    local r = Run.new("chico", "revolver", 7)
    t.eq(Health.max(r), 20); t.eq(r:to_data().weapon, "revolver")
    t.eq(Run.new("chico", "carbine", 1):loadout():size(), 8)
    t.eq(Run.new("chico", "shotgun", 1):loadout():size(), 2)
    raises(function() Run.new("chico", "arco", 1) end)
    raises(function() Run.new("chico", "default", 1) end, "default no es un arma")
end

function S.test_compatibilidad_de_run_new()
    local a, b = Run.new("tahur", 9), Run.new("tahur", "revolver", 9)
    t.eq(a.weapon_id, "revolver")
    local ea, eb = a:close_and_spin(), b:close_and_spin()
    t.eq(#ea, #eb)
    for i = 1, #ea do t.eq(ea[i].type, eb[i].type); t.eq(ea[i].slot, eb[i].slot) end
end

local function serialize(events)
    local out = {}
    for i, e in ipairs(events) do
        local keys = {}
        for k in pairs(e) do keys[#keys + 1] = k end
        table.sort(keys)
        local parts = {}
        for _, k in ipairs(keys) do
            if type(e[k]) ~= "table" then parts[#parts + 1] = k .. "=" .. tostring(e[k]) end
        end
        out[i] = table.concat(parts, ";")
    end
    return table.concat(out, "|")
end

function S.test_determinismo_con_cada_arma()
    for _, wid in ipairs(Weapons.order) do
        for _, cid in ipairs({ "chico", "tahur", "viuda", "predicador" }) do
            for seed = 1, 6 do
                local function play()
                    local run = Run.new(cid, wid, seed)
                    local ev = Bot.load_and_spin(run)
                    local all = {}
                    for _, e in ipairs(ev) do all[#all + 1] = e end
                    for _, e in ipairs(Bot.play_duel(run.duel)) do all[#all + 1] = e end
                    t.truthy(run.duel:is_over(), wid .. " " .. cid .. " termina")
                    return serialize(all)
                end
                t.eq(play(), play(), wid .. " " .. cid .. " semilla " .. seed)
            end
        end
    end
end
-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
