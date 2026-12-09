-- Recarga del jugador (Spec 003 R2, R3, R4.3).
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")

local S = {}

local LOAD = { "plomo", "rebote", "fuego", false, "plomo", "dinamita" }
local BAND = { "plomo", "rebote", "fuego", "plomo", "dinamita", "plata" } -- plata de reserva

local function def(name, hp, bullets, bandolier)
    return { name = name, hp = hp, bullets = bullets, bandolier = bandolier }
end

-- Duelo con el puntero de ambos en la recámara 1. El rival solo tiene Fogueo.
local function duel(seed, load, band, weapon)
    local d = Duel.new(def("J", 10, load or LOAD, band or BAND),
        def("R", 30, { "fogueo", "fogueo", "fogueo", "fogueo", "fogueo", "fogueo" }), seed or 1, weapon)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

local function spend_all(cyl)
    for i = 1, cyl:size() do cyl:spend(i) end
end

local function types(events)
    local out = {}
    for _, e in ipairs(events) do out[#out + 1] = e.type end
    return table.concat(out, ",")
end

-- Estado observable del duelo, para comprobar que una acción rechazada no cambia nada.
local function snapshot(d)
    local p, c = d.player, d.player.cylinder
    local parts = { d.phase, d.spins_left, d.turn, #d.history, p.hp, p.shield, p.burn_turns, #p.fuses,
        p.next_bonus, c.pointer, d.rng:get_state() }
    for i = 1, c:size() do parts[#parts + 1] = tostring(c:get(i)) .. (c:is_spent(i) and "*" or "") end
    for i = 1, c:size() do parts[#parts + 1] = tostring(p.last_load[i]) end
    return table.concat(parts, "|")
end

function S.test_cylinder_reload_sustituye_y_limpia_gasto()
    local Cylinder = require("src.rules.cylinder")
    local c = Cylinder.new({ "plomo", "fuego" })
    c:spend(1); c:spend(2); c.pointer = 4
    c:reload({ false, "plata", "plomo" })
    t.eq(c:get(1), nil); t.eq(c:get(2), "plata"); t.eq(c:get(3), "plomo"); t.eq(c:get(6), nil)
    t.eq(c:spent_count(), 0, "ninguna gastada")
    t.eq(c:live_count(), 2)
    t.eq(c.pointer, 4, "no mueve el puntero")
end

function S.test_recarga_voluntaria_termina_el_turno_sin_disparo()
    local d = duel()
    t.truthy(d:can_reload() and d:can_fire() and not d:must_reload())
    local lo = d:player_reload_start()
    t.eq(d.phase, "reload")
    t.truthy(not d:can_fire() and not d:can_spin() and not d:can_reload(), "en recarga no se dispara ni gira")
    local ev = d:player_reload_close(lo)
    t.eq(types(ev), "reload,spin", "reload seguido del giro y nada más")
    t.eq(ev[1].who, "player"); t.eq(ev[1].forced, false)
    t.eq(ev[2].who, "player"); t.eq(ev[2].reload, true); t.eq(ev[2].spins_left, nil, "el giro no es voluntario")
    t.eq(ev[2].slot, d.player.cylinder.pointer)
    t.eq(d.phase, "rival", "pierde el turno")
    t.eq(d.spins_left, 2, "no gasta giros")
    for i = 1, 6 do t.eq(ev[1].bullets[i], LOAD[i]) end
end

function S.test_recarga_tras_girar_y_los_giros_no_se_recuperan()
    local d = duel()
    d:player_spin(); d:player_spin()
    t.eq(d.spins_left, 0)
    t.truthy(d:can_reload(), "se puede recargar tras girar")
    d:player_reload_close(d:player_reload_start())
    d:rival_turn()
    t.eq(d.phase, "player")
    t.eq(d.spins_left, 0, "recargar no devuelve giros")
    t.truthy(not d:can_spin())
end

function S.test_carga_propuesta_y_toda_la_cartuchera()
    local d = duel()
    d:player_fire() -- gasta la recámara 1
    d:rival_turn()
    local lo = d:player_reload_start()
    for i = 1, 6 do t.eq(lo:bullets()[i], LOAD[i], "propuesta = última carga cerrada, recámara " .. i) end
    local out = lo:left_out()
    t.eq(#out, 1); t.eq(out[1], "plata", "la reserva está disponible")
    t.truthy(lo:place(4, "plata"), "se puede meter la reserva")
    t.truthy(lo:place(1, "plomo"), "la bala gastada vuelve a estar disponible")
    local ev = d:player_reload_close(lo)
    t.truthy(ev)
    local c = d.player.cylinder
    t.eq(c:spent_count(), 0); t.eq(c:live_count(), 6)
    t.eq(c:get(4), "plata")
    t.eq(d.player.last_load[4], "plata", "es la nueva última carga cerrada")
end

function S.test_recarga_obligatoria_solo_permite_recargar()
    local d = duel(1, { "plomo", false, false, false, false, false })
    d:player_fire()
    d:rival_turn()
    t.eq(d.phase, "player")
    t.truthy(d:must_reload(), "sin balas vivas")
    t.truthy(not d:can_fire() and not d:can_spin() and d:can_reload())
    local before = snapshot(d)
    t.truthy(not pcall(d.player_fire, d), "disparar se rechaza")
    t.truthy(not pcall(d.player_spin, d), "girar se rechaza")
    t.eq(snapshot(d), before, "sin cambiar el estado ni el generador")
    local ev = d:player_reload_close(d:player_reload_start())
    t.eq(ev[1].type, "reload"); t.eq(ev[1].forced, true)
    t.eq(d.phase, "rival")
end

function S.test_obligatoria_se_mira_tras_quemaduras_mechas_y_escudo()
    -- Al empezar el turno del jugador hay quemadura y mecha: se aplican y después solo puede recargar.
    local d = duel()
    spend_all(d.player.cylinder)
    d.player.burn_turns = 2
    d.player.fuses = { { turns = 2, damage = 3 } }
    d.player.shield = 2
    d:player_reload_close(d:player_reload_start())
    spend_all(d.player.cylinder)
    local ev = d:rival_turn()
    local seen = types(ev)
    t.truthy(seen:find("damage", 1, true) and seen:find("fuse_tick", 1, true), "quemadura y mecha al empezar")
    t.eq(d.phase, "player")
    t.truthy(d:must_reload() and not d:can_fire())
end

function S.test_carga_no_valida_no_cambia_nada()
    local d = duel()
    d:player_fire(); d:rival_turn()
    d:player_reload_start()
    local before = snapshot(d)
    local cases = {
        { false, false, false, false, false, false },                  -- sin balas
        { "plata", "plata", false, false, false, false },              -- más platas de las que hay
        { "doble", false, false, false, false, false },                -- no está en la cartuchera
        { 3, false, false, false, false, false },                      -- id no válido
    }
    for i, list in ipairs(cases) do
        local ev, why = d:player_reload_close(list)
        t.eq(ev, nil, "caso " .. i)
        t.truthy(type(why) == "string", "motivo del caso " .. i)
        t.eq(snapshot(d), before, "estado y generador sin cambios, caso " .. i)
    end
    t.eq(d.phase, "reload", "sigue recargando")
    t.truthy(d:player_reload_close({ "plata" }), "una sola bala vale")
    t.truthy(not pcall(d.player_reload_close, d, { "plata" }), "fuera de recarga se rechaza")
end

function S.test_rebote_quemaduras_y_mechas_se_conservan()
    local d = duel()
    d.player.next_bonus = 2
    d.player.burn_turns = 1
    d.rival.burn_turns = 2
    d.player.fuses = { { turns = 3, damage = 4 } }
    d.rival.fuses = { { turns = 2, damage = 4 } }
    d:player_reload_close(d:player_reload_start())
    t.eq(d.player.next_bonus, 2, "Rebote")
    t.eq(d.player.burn_turns, 1); t.eq(d.rival.burn_turns, 2)
    t.eq(#d.player.fuses, 1); t.eq(d.player.fuses[1].turns, 3)
    t.eq(#d.rival.fuses, 1); t.eq(d.rival.fuses[1].turns, 2)
end

function S.test_arma_sin_giro_tras_recargar()
    local w = { capacity = 6, spin_on_start = true, spin_on_reload = false, voluntary_spins = 2, reload_turns = 1 }
    local d = duel(1, nil, nil, w)
    d.player.cylinder.pointer = 3
    local state = d.rng:get_state()
    local ev = d:player_reload_close(d:player_reload_start())
    t.eq(types(ev), "reload")
    t.eq(d.player.cylinder.pointer, 3)
    t.eq(d.rng:get_state(), state, "no usa el generador")
end

function S.test_giro_voluntario_puede_caer_en_gastada()
    -- R3.3: tras recargar quedan gastadas al disparar; un giro que cae en una da clic.
    local d = duel(1, { "plomo", "plomo", false, false, false, false })
    d:player_fire(); d:rival_turn()
    for seed = 1, 200 do
        d.rng = Rng.new(seed)
        d:player_spin()
        d.spins_left = 2
        if d.player.cylinder.pointer == 1 then break end
    end
    t.eq(d.player.cylinder.pointer, 1, "el giro cae en la gastada")
    local ev = d:player_fire()
    t.eq(ev[1].was_spent, true)
    t.eq(types(ev), "fire,click")
end

-- Muchas semillas con decisiones al azar (girar, disparar, recargar con o sin la reserva):
-- dos duelos iguales dan los mismos eventos y ninguna bala sale de la cartuchera (R2.5, R4.3).
function S.test_propiedad_recargas_deterministas_y_sin_perder_balas()
    local function play(seed)
        local d = duel(seed)
        local pick = Rng.new(seed * 7 + 1)
        local log = {}
        local function add(evs)
            for _, e in ipairs(evs) do log[#log + 1] = e.type .. ":" .. tostring(e.slot) .. ":" .. tostring(e.amount) end
        end
        local steps = 0
        while not d:is_over() and steps < 300 do
            steps = steps + 1
            if d.phase == "rival" then
                add(d:rival_turn())
            else
                local r = pick:random(4)
                if d:must_reload() or r == 4 then
                    local lo = d:player_reload_start()
                    if pick:random(2) == 1 then lo:place(pick:random(6), "plata") end
                    add(assert(d:player_reload_close(lo)))
                    local c = d.player.cylinder
                    local n = {}
                    for i = 1, 6 do
                        local id = c:get(i)
                        if id then
                            n[id] = (n[id] or 0) + 1
                            t.truthy(n[id] <= d.player.bandolier:count(id), "bala de la cartuchera")
                        end
                    end
                    t.eq(d.player.bandolier:size(), #BAND, "la cartuchera no pierde balas")
                else
                    if r == 3 and d:can_spin() then add(d:player_spin()) end
                    add(d:player_fire())
                end
            end
        end
        t.truthy(d:is_over(), "el duelo termina, semilla " .. seed)
        return table.concat(log, ";")
    end
    for seed = 1, 40 do
        t.eq(play(seed), play(seed), "semilla " .. seed)
    end
end

-- R2.5: la última carga cerrada (aquí la de una recarga) es la propuesta del duelo siguiente.
function S.test_partida_guarda_la_ultima_carga_de_recarga()
    for seed = 1, 10 do
        local run = Run.new("chico", seed)
        run:close_and_spin()
        local d = run.duel
        local lo = d:player_reload_start()
        local band = run.bandolier:list()
        for i = 1, 6 do lo:clear(i) end
        lo:place(6, band[1])
        lo:place(3, band[2])
        local want = lo:bullets()
        assert(d:player_reload_close(lo))
        d:rival_turn()
        -- Si el bot vuelve a recargar (R9.1), la última carga cerrada es la suya.
        for _, e in ipairs(Bot.play_duel(d)) do
            if e.type == "reload" and e.who == "player" then want = e.bullets end
        end
        run:finish_duel()
        Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
        for i = 1, 6 do t.eq(run.bullets[i], want[i], "semilla " .. seed .. ", recámara " .. i) end
        if run.phase == "reward" then
            run:skip_reward()
            for i = 1, 6 do t.eq(run:loadout():bullets()[i], want[i], "propuesta del duelo 2") end
        end
    end
end

return S
