-- Spec 005, tarea 3.3: Preview.current.
-- **Validates: Requirements 2.1, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 2.10, 2.11, 3.4**
local t = require("tests.t")
local Run = require("src.rules.run")
local Rng = require("src.rules.rng")
local Loadout = require("src.rules.loadout")
local Preview = require("src.rules.preview")

local S = {}

local CHARS = { "chico", "tahur", "viuda", "predicador" }

-- Daño bruto de los disparos de `side` (sin quemaduras ni mechas).
local function raw_damage(events, side)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == "damage" and ev.source == side and not ev.cause then
            n = n + ev.amount + (ev.absorbed or 0) + (ev.dodged or 0)
        end
    end
    return n
end

-- Recarga del jugador con la carga propuesta; El Tahúr elige la opción 1 del giro.
local function reload(d)
    local ok = d:player_reload_close(d:player_reload_start())
    if ok and d:can_choose_spin() then d:player_choose_spin(1) end
    return ok
end

-- Estado al azar reconstruible: misma (char, seed, steps) = mismo estado. Juega acciones al
-- azar (disparar, girar, recargar, elegir giro) y para en el turno del jugador tras `steps`
-- acciones. Devuelve el duelo o nil si terminó o no se llegó a un turno utilizable.
local function build(char, seed, steps)
    local run = Run.new(char, seed)
    assert(run:close_and_spin())
    local d = run.duel
    local rng = Rng.new(seed * 31 + steps)
    local n = 0
    while n < steps do
        if d:is_over() then return nil end
        if d.phase == "choose" then
            d:player_choose_spin(rng:random(2))
        elseif d.phase == "rival" then
            d:rival_turn()
        elseif d.phase == "player" then
            local r = rng:random(10)
            if r <= 2 and d:can_spin() then
                d:player_spin()
            elseif (r == 3 or d:must_reload()) and d:can_reload() then
                if not reload(d) then return nil end
            elseif d:can_fire() then
                d:player_fire()
            else
                return nil
            end
            n = n + 1
        else
            return nil
        end
    end
    while d.phase == "rival" do d:rival_turn() end
    if d.phase ~= "player" and d.phase ~= "choose" then return nil end
    return d
end

local function check_player(d, s, events, label)
    local fire
    for _, ev in ipairs(events) do
        if ev.type == "fire" and ev.who == "player" then fire = ev break end
    end
    t.truthy(fire, label .. ": hay disparo")
    t.eq(s.lassoed == true, fire.lassoed == true, label .. ": enlazado")
    t.eq(s.click == true, not fire.bullet and not fire.lassoed, label .. ": clic")
    t.eq(s.slot, fire.slot, label .. ": recámara")
    t.eq(s.total or 0, raw_damage(events, "player"), label .. ": total = daño bruto real")
end

-- Propiedad: 200 estados al azar; el total previsto del jugador es el daño bruto del disparo real.
function S.test_total_del_jugador_igual_al_disparo_real()
    local checked, tries = 0, 0
    while checked < 200 and tries < 1000 do
        tries = tries + 1
        local char = CHARS[(tries - 1) % #CHARS + 1]
        local seed, steps = 100 + tries, tries % 7
        local d = build(char, seed, steps)
        if d and d.phase == "choose" then
            local opts = { d.spin_options[1], d.spin_options[2] }
            for i = 1, 2 do
                local s = Preview.current(d, "player", opts[i])
                local d2 = build(char, seed, steps)
                d2:player_choose_spin(i)
                if d2:can_fire() then
                    check_player(d2, s, d2:player_fire(), char .. " semilla " .. seed .. " opción " .. i)
                end
            end
            checked = checked + 1
        elseif d and d:can_fire() then
            local s = Preview.current(d, "player")
            local d2 = build(char, seed, steps)
            check_player(d2, s, d2:player_fire(), char .. " semilla " .. seed .. " pasos " .. steps)
            checked = checked + 1
        end
    end
    t.eq(checked, 200, "estados comprobados")
end

-- Propiedad: lo mismo para el rival cuando el jugador recarga (no cambia nada del disparo del
-- rival). Sin La Viuda (no recarga a voluntad). Se descartan los turnos en que el rival no dispara
-- (recarga o muere por quemadura) y los que estalla una mecha antes (cambia el escudo del jugador).
function S.test_total_del_rival_igual_al_disparo_real_tras_recargar()
    local chars = { "chico", "tahur", "predicador" }
    local checked, tries = 0, 0
    while checked < 100 and tries < 1000 do
        tries = tries + 1
        local char = chars[(tries - 1) % #chars + 1]
        local seed, steps = 500 + tries, tries % 6
        local d = build(char, seed, steps)
        if d and d.phase == "player" and d:can_reload() then
            local s = Preview.current(d, "rival")
            local d2 = build(char, seed, steps)
            assert(reload(d2))
            local events = d2:rival_turn()
            local fire, fuse_first = nil, false
            for _, ev in ipairs(events) do
                if ev.type == "fire" and ev.who == "rival" then fire = ev break end
                if ev.type == "damage" and ev.cause == "fuse" then fuse_first = true end
            end
            if fire and not fuse_first then
                local label = char .. " semilla " .. seed .. " pasos " .. steps .. " (rival)"
                t.eq(s.lassoed == true, fire.lassoed == true, label .. ": enlazado")
                t.eq(s.click == true, not fire.bullet and not fire.lassoed, label .. ": clic")
                t.eq(s.slot, fire.slot, label .. ": recámara")
                t.eq(s.total or 0, raw_damage(events, "rival"), label .. ": total = daño bruto real")
                checked = checked + 1
            end
        end
    end
    t.eq(checked, 100, "estados del rival comprobados")
end

-- El Chico en la 1 con la carga dada, puntero en 1 y ajustes del rival.
local function chico_slot1(bullets, rival_hp)
    local run = Run.new("chico", 7)
    run.load = Loadout.new(run.bandolier, bullets, 6)
    run.opponent.condition = nil
    assert(run:close_and_spin())
    local d = run.duel
    d.player.cylinder.pointer = 1
    if rival_hp then d.rival.hp = rival_hp end
    return d
end

local CHICO_REBOTE_1 = { "rebote", "fogueo", "plomo", "plomo", "plomo", "plomo" }

-- Rebote en la recámara 1 de El Chico: 2 y 4 (la segunda gasta el +2 de la primera).
function S.test_rebote_en_la_1_de_el_chico()
    local d = chico_slot1(CHICO_REBOTE_1)
    t.eq(d.phase, "player")
    t.eq(d.player.next_bonus, 0)
    local s = Preview.current(d, "player")
    t.eq(s.bullet, "rebote")
    t.eq(s.twice, true, "dos veces")
    t.eq(#s.hits, 2, "dos impactos")
    t.eq(s.hits[1].raw, 2, "primer impacto")
    t.eq(s.hits[2].raw, 4, "segundo impacto")
    t.eq(s.hits[2].parts.rebote, 2, "el segundo lleva el +2")
    t.eq(s.rebote, 2)
    t.eq(s.total, 6)
    local d2 = chico_slot1(CHICO_REBOTE_1)
    t.eq(raw_damage(d2:player_fire(), "player"), 6, "disparo real")
end

-- D-011: con el rival a 1 de salud, Plomo en la 1 de El Chico se resuelve una vez.
function S.test_el_chico_con_rival_a_1_resuelve_una_vez()
    local bullets = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" }
    local d = chico_slot1(bullets, 1)
    local s = Preview.current(d, "player")
    t.eq(s.twice, nil, "sin segunda resolución")
    t.eq(#s.hits, 1)
    t.eq(s.total, 3)
    local d2 = chico_slot1(bullets, 1)
    t.eq(raw_damage(d2:player_fire(), "player"), 3, "disparo real")
    -- Rebote en la 1 con el rival a 1: un solo impacto de 2.
    local s2 = Preview.current(chico_slot1(CHICO_REBOTE_1, 1), "player")
    t.eq(#s2.hits, 1)
    t.eq(s2.total, 2)
end

-- Huella del estado que la previsión no debe tocar.
local function snapshot(d)
    local parts = { #d.history, d.phase, d.spins_left, d.turn }
    for _, side in ipairs({ "player", "rival" }) do
        local f = d:fighter(side)
        local cyl = f.cylinder
        parts[#parts + 1] = table.concat({ side, f.hp, f.shield, f.next_bonus, tostring(f.last_fired),
            tostring(f.dodge), tostring(f.lassoed), f.burn_turns, #f.fuses, cyl.pointer }, ",")
        for i = 1, cyl:size() do
            parts[#parts + 1] = tostring(cyl:get(i)) .. (cyl:is_spent(i) and "*" or "")
        end
    end
    return table.concat(parts, "|")
end

-- Tras la previsión (de los dos lados y de cada opción de El Tahúr) el duelo no cambia: historial,
-- salud, escudos, puntero, tambor y la siguiente tirada del generador.
function S.test_la_prevision_no_cambia_el_duelo()
    local checked = 0
    for i = 1, 80 do
        local char = CHARS[(i - 1) % #CHARS + 1]
        local d = build(char, 900 + i, i % 5)
        if d then
            local before, last = snapshot(d), d.history[#d.history]
            Preview.current(d, "player")
            Preview.current(d, "rival")
            if d.spin_options then
                Preview.current(d, "player", d.spin_options[1])
                Preview.current(d, "player", d.spin_options[2])
            end
            t.eq(snapshot(d), before, char .. " " .. i .. ": estado")
            t.eq(d.history[#d.history], last, char .. " " .. i .. ": último evento")
            local twin = build(char, 900 + i, i % 5)
            t.eq(d.rng:random(1000000), twin.rng:random(1000000), char .. " " .. i .. ": siguiente tirada")
            checked = checked + 1
        end
    end
    t.truthy(checked >= 40, "estados comprobados: " .. checked)
end

-- Enlazado y recámara vacía.
function S.test_enlazado_y_clic()
    local d = chico_slot1({ false, "plomo", "plomo", "rebote", "plomo", "plomo" })
    local s = Preview.current(d, "player")
    t.eq(s.click, true)
    t.eq(s.slot, 1)
    d.player.lassoed = true
    t.eq(Preview.current(d, "player", 2).lassoed, true)
    t.eq(d.player.cylinder.pointer, 1, "el puntero opcional no mueve el del duelo")
end

-- Tarea 3.4: Preview.plan.
-- **Validates: Requirements 2.2, 2.3, 2.4, 2.5, 2.7, 2.8**
local Chars = require("src.data.characters")
local BD = require("src.data.bullets")
local Duel = require("src.rules.duel")
local Bullets = require("src.rules.bullets")

local function char_opts(id)
    local c = Chars[id]
    return { trait = c.trait, chain_bonus = c.chain_bonus, bonus = c.bonus }
end

local REB = BD.rebote.next_bonus

-- Ejemplo del diseño: El Chico, Plomo, Fogueo, Plomo, Rebote, Plomo, Plomo.
function S.test_plan_carga_inicial_de_el_chico()
    local p = Preview.plan(Chars.chico.bullets, char_opts("chico"))
    t.eq(#p, 6)
    t.eq(p[4].bullet, "rebote")
    t.eq(p[4].gives_to, 5, "el Rebote da a la 5")
    t.eq(p[5].rebote_from, 4, "la 5 recibe de la 4")
    t.eq(p[5].rebote, REB)
    t.eq(p[5].nominal.total, BD.plomo.damage + REB, "nominal de la 5")
    t.eq(p[5].nominal.total, 5, "ejemplo del diseño (Plomo 3 + Rebote 2, Spec 016)")
    t.eq(p[1].twice, true, "x2 en la 1")
    t.eq(p[1].nominal.total, 2 * BD.plomo.damage)
    t.eq(p[1].rebote_from, nil)
    t.eq(p[3].rebote_from, nil)
    t.eq(p[4].rebote_from, nil, "el Rebote no recibe de nadie")
    t.eq(p[4].nominal.total, BD.rebote.damage)
    t.eq(p[2].nominal.shield, BD.fogueo.shield)
    for i = 1, 6 do
        if i ~= 4 then t.eq(p[i].gives_to, nil, "solo el Rebote da: " .. i) end
    end
end

function S.test_plan_cargas_iniciales_del_resto()
    -- El Tahúr: plomo, fogueo, doble, plomo, rebote, plomo.
    local p = Preview.plan(Chars.tahur.bullets, char_opts("tahur"))
    t.eq(p[5].gives_to, 6)
    t.eq(p[6].rebote_from, 5)
    t.eq(p[6].nominal.total, BD.plomo.damage + REB)
    t.eq(p[3].nominal.total, BD.doble.hits * BD.doble.damage)
    t.eq(p[1].twice, nil, "sin x2 fuera de El Chico")
    -- La Viuda: sin Rebote; Punta hueca contra rival sin escudo y con escudo.
    p = Preview.plan(Chars.viuda.bullets, char_opts("viuda"))
    for i = 1, 6 do
        t.eq(p[i].rebote_from, nil)
        t.eq(p[i].gives_to, nil)
    end
    t.eq(p[4].bullet, "punta_hueca")
    t.eq(p[4].nominal.total, BD.punta_hueca.damage_no_shield)
    t.eq(p[4].nominal.shielded, false)
    local o = char_opts("viuda")
    o.target_shield = 3
    p = Preview.plan(Chars.viuda.bullets, o)
    t.eq(p[4].nominal.total, BD.punta_hueca.damage)
    t.eq(p[4].nominal.shielded, true)
end

-- El Predicador: plomo, plomo, plomo, fogueo, fogueo, doble.
function S.test_plan_cadena_de_el_predicador()
    local c = Chars.predicador.chain_bonus
    local p = Preview.plan(Chars.predicador.bullets, char_opts("predicador"))
    t.eq(p[1].chain, nil, "la 1 viene tras Doble")
    t.eq(p[2].chain, c)
    t.eq(p[3].chain, c)
    t.eq(p[2].nominal.total, BD.plomo.damage + c)
    t.eq(p[4].chain, nil)
    t.eq(p[5].chain, c)
    t.eq(p[5].nominal.shield, BD.fogueo.shield + c)
    t.eq(p[6].chain, nil)
    -- Una vacía o gastada rompe la cadena.
    p = Preview.plan({ "plomo", false, "plomo", "plomo", "fogueo", "doble" }, { trait = "chain_bonus", chain_bonus = c, spent = { [4] = true } })
    t.eq(p[2], false)
    t.eq(p[3].chain, nil, "tras vacía")
    t.eq(p[4], false, "gastada")
    t.eq(p[5].chain, nil)
    -- Sin el rasgo no hay cadena.
    p = Preview.plan(Chars.predicador.bullets, {})
    t.eq(p[2].chain, nil)
end

function S.test_plan_saloon()
    local o = { bonus = { bullet_id = "plomo", amount = 1 } }
    local p = Preview.plan({ "plomo", "fogueo", "plomo", false, false, false }, o)
    t.eq(p[1].saloon, 1)
    t.eq(p[1].nominal.total, BD.plomo.damage + 1)
    t.eq(p[2].saloon, nil)
    t.eq(p[3].saloon, 1)
    -- En la 1 de El Chico suma en las dos resoluciones.
    o.trait = "double_first_slot"
    p = Preview.plan({ "plomo", false, false, false, false, false }, o)
    t.eq(p[1].twice, true)
    t.eq(p[1].nominal.total, 2 * (BD.plomo.damage + 1))
end

function S.test_plan_receptora_salta_fogueo_vacias_y_gastadas()
    local p = Preview.plan({ "plomo", "rebote", "fogueo", false, "plomo", "plomo" }, { spent = { [5] = true } })
    t.eq(p[2].gives_to, 6)
    t.eq(p[6].rebote_from, 2)
    t.eq(p[6].nominal.total, BD.plomo.damage + REB)
    t.eq(p[3].rebote_from, nil, "Fogueo no gasta el bonus")
    t.eq(p[1].rebote_from, nil)
    -- Dando la vuelta.
    p = Preview.plan({ "plomo", "fogueo", false, false, "fogueo", "rebote" })
    t.eq(p[6].gives_to, 1)
    t.eq(p[1].rebote_from, 6)
end

function S.test_plan_rebote_unico_se_da_a_si_mismo()
    local p = Preview.plan({ "fogueo", false, "rebote", "whisky", "esquiva", "dinamita" })
    t.eq(p[3].gives_to, 3)
    t.eq(p[3].rebote_from, 3)
    t.eq(p[3].nominal.total, BD.rebote.damage + REB)
    -- Dos Rebotes: cada uno da al siguiente.
    p = Preview.plan({ "rebote", "fogueo", "rebote", false, false, false })
    t.eq(p[1].gives_to, 3)
    t.eq(p[3].gives_to, 1)
end

function S.test_plan_sin_receptora()
    local p = Preview.plan({ "fogueo", "whisky", false, "esquiva", "dinamita", "fogueo" })
    for i, e in ipairs(p) do
        if e then
            t.eq(e.rebote_from, nil, "recámara " .. i)
            t.eq(e.gives_to, nil, "recámara " .. i)
            t.eq(e.nominal.total, 0, "recámara " .. i)
        end
    end
    t.eq(p[2].nominal.heal, BD.whisky.heal)
    t.eq(p[5].nominal.fuse, BD.dinamita.fuse_damage)
    -- Plata cuenta los disparos de las recámaras anteriores de la vuelta (Spec 016 R5).
    p = Preview.plan({ "plomo", "doble", "plata", false, "plomo", "plomo" })
    t.eq(p[3].nominal.total, BD.plata.damage + 3)
    t.eq(p[3].nominal.plata, 3); t.eq(p[3].nominal.shots, 3)
    t.eq(p[5].nominal.plata, nil)
    p = Preview.plan({ "plata", false, "plomo", "plomo", false, "plomo" })
    t.eq(p[1].nominal.total, BD.plata.damage, "la primera, sin disparos previos")
end

-- Propiedad: para cargas al azar, disparar dos vueltas en orden con Duel.resolve_shot (tirador que
-- conserva next_bonus y last_fired) da, en la segunda vuelta, la receptora de cada Rebote igual a
-- gives_to y el total y el escudo iguales al nominal.
function S.test_plan_igual_a_disparar_la_vuelta_en_orden()
    local ids = {}
    for id in pairs(BD) do ids[#ids + 1] = id end
    table.sort(ids)
    local rng = Rng.new(4242)
    local traits = { "chico", "tahur", "viuda", "predicador" }
    for case = 1, 300 do
        local bullets, spent = {}, {}
        for i = 1, 6 do
            local r = rng:random(#ids + 2)
            bullets[i] = r <= #ids and ids[r] or false
            if bullets[i] and rng:random(5) == 1 then spent[i] = true end
        end
        local opts = char_opts(traits[rng:random(4)])
        if rng:random(4) == 1 then opts.bonus = { bullet_id = ids[rng:random(#ids)], amount = 1 } end
        opts.target_shield = rng:random(3) - 1
        opts.spent = spent
        local p = Preview.plan(bullets, opts)
        local shooter = { side = "player", hp = 1, max_hp = 1000, shield = 0, burn_turns = 0, fuses = {},
            next_bonus = 0, trait = opts.trait, chain_bonus = opts.chain_bonus, bonus = opts.bonus,
            dodge = false, lassoed = false }
        local from
        for lap = 1, 2 do
            if lap == 2 then shooter.shots_since_reload = 0 end -- el plan cuenta una sola vuelta (Plata)
            for i = 1, 6 do
                local id = (bullets[i] and not spent[i]) and bullets[i] or nil
                local had = shooter.next_bonus > 0
                shooter.hp = 1
                local target = { side = "rival", hp = 1000, max_hp = 1000, shield = opts.target_shield,
                    burn_turns = 0, fuses = {}, next_bonus = 0, dodge = false, lassoed = false }
                local ev = Duel.resolve_shot(shooter, target, id, i)
                if lap == 2 then
                    local label = "caso " .. case .. " recámara " .. i
                    if not id then
                        t.eq(p[i], false, label)
                    else
                        local got = (had and Bullets.consumes_bonus(id)) and from or nil
                        t.eq(p[i].rebote_from, got, label .. ": receptora")
                        if got then t.eq(p[got].gives_to, i, label .. ": gives_to") end
                        local total, shield = 0, 0
                        for _, e in ipairs(ev) do
                            if e.type == "damage" then total = total + e.amount + (e.absorbed or 0) + (e.dodged or 0) end
                            if e.type == "shield" then shield = shield + e.amount end
                        end
                        t.eq(p[i].nominal.total, total, label .. ": total")
                        t.eq(p[i].nominal.shield or 0, shield, label .. ": escudo")
                    end
                end
                if id == "rebote" then from = i end
            end
        end
    end
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
