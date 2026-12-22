local t = require("tests.t")
local Run = require("src.rules.run")
local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Characters = require("src.data.characters")
local Balance = require("src.data.run")
local Bot = require("src.rules.bot")
local S = {}

-- Juega el duelo actual con el jugador disparando siempre. Devuelve cuando termina.
local function play_out(run)
    local d = run.duel
    local guard = 0
    while not d:is_over() do
        guard = guard + 1
        if guard > 500 then error("el duelo no termina") end
        if d.phase == "player" and d:must_reload() then
            -- Sin balas (Spec 003 R2.2): recarga con la última carga cerrada.
            assert(d:player_reload_close(d:player_reload_start()))
        elseif d.phase == "player" then
            d:player_fire()
        elseif d.phase == "rival" then
            d:rival_turn()
        elseif d:can_choose_spin() then
            d:player_choose_spin(1) -- El Tahúr elige el giro (R6.2)
        else
            error("fase inesperada " .. d.phase)
        end
    end
end

-- Partida con la carga inicial ya cerrada (duelo 1 empezado).
local function started(char, seed)
    local run = Run.new(char, seed)
    local ev = run:close_and_spin()
    return run, ev
end

-- Busca una semilla en la que el jugador gane el duelo 1 disparando siempre.
local function run_won_first(char, from)
    for seed = from or 1, (from or 1) + 500 do
        local run = started(char, seed)
        play_out(run)
        if run.duel.winner == "player" then
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            return run, seed
        end
    end
    error("no hay semilla con victoria")
end

local function joined(list)
    local out = {}
    for i = 1, 6 do out[i] = tostring(list[i]) end
    return table.concat(out, ",")
end

-- Recorrido del tambor del duelo desde la recámara 1 hasta encontrar el mismo orden que la carga.
local function same_cycle(cyl, load)
    for k = 0, 5 do
        local ok = true
        for i = 1, 6 do
            if (cyl:get((i + k - 1) % 6 + 1) or false) ~= load[i] then ok = false end
        end
        if ok then return true end
    end
    return false
end

function S.test_empieza_en_carga_con_la_carga_inicial()
    local run = Run.new("chico", 1)
    t.eq(run.phase, "load")
    t.eq(run.duel, nil, "sin duelo antes de cerrar la carga")
    t.eq(joined(run:loadout():bullets()), joined(Characters.chico.bullets))
    t.eq(run.bandolier:size(), #Characters.chico.bandolier)
    local ev = run:close_and_spin()
    t.eq(run.phase, "duel")
    local tier1 = require("src.data.rivals").tiers[1].rivals
    t.truthy(run.rival_id == tier1[1] or run.rival_id == tier1[2], "rival del tramo 1")
    t.eq(run.duel.player.hp, Characters.chico.hp)
    t.eq(run.duel.player.name, "El Chico")
    t.truthy(#ev > 0, "eventos de inicio (giro inicial)")
    t.eq(pcall(run.loadout, run), false, "sin carga editable durante el duelo")
    t.eq(pcall(run.close_and_spin, run), false, "no se cierra dos veces")
end

function S.test_personaje_desconocido_falla()
    local ok = pcall(Run.new, "nadie", 1)
    t.eq(ok, false)
end

function S.test_la_carga_editada_entra_en_el_duelo()
    local run = Run.new("chico", 3)
    local l = run:loadout()
    l:clear(4)                                 -- fuera el Fogueo
    t.truthy(l:place(6, "plomo"), "cuarto Plomo de la cartuchera")
    local load = l:bullets()
    run:close_and_spin()
    t.eq(joined(run.bullets), joined(load), "la carga cerrada se guarda")
    t.truthy(same_cycle(run.duel.player.cylinder, load), "el duelo usa la carga en el mismo orden")
end

function S.test_carga_invalida_se_rechaza_sin_cambiar_nada()
    local run = Run.new("chico", 5)
    local l = run:loadout()
    l.slots[1] = "plata" -- no está en la cartuchera (se fuerza saltándose place)
    local state = run.rng:get_state()
    local ok, why = run:close_and_spin()
    t.eq(ok, nil)
    t.truthy(type(why) == "string", "motivo")
    t.eq(run.phase, "load")
    t.eq(run.duel, nil)
    t.eq(run.rng:get_state(), state, "el generador no avanza")
    t.eq(run:loadout(), l, "la misma carga sigue editable")
    l.slots[1] = "plomo"
    t.truthy(run:close_and_spin(), "corregida, se cierra")
end

function S.test_recompensa_tras_ganar_duelo_1()
    local run = run_won_first("chico")
    t.eq(run.phase, "reward")
    local opts = run:reward_options()
    t.eq(#opts, 3)
    t.truthy(opts[1] ~= opts[2] and opts[1] ~= opts[3] and opts[2] ~= opts[3], "distintas")
    for _, id in ipairs(opts) do
        t.truthy(id ~= "plomo" and id ~= "fogueo", "solo del grupo de recompensa: " .. id)
    end
end

function S.test_salud_se_cura_entre_duelos_sin_pasar_del_maximo()
    local run = run_won_first("tahur")
    local before = run.duel.player.hp
    local hp = run.hp
    local maximum = run.duel.player.max_hp
    t.eq(maximum, Characters.tahur.hp + 2, "modificador de El Tahúr en El Polvorín")
    t.eq(hp, math.min(maximum, before + Balance.heal_between_duels), "cura al ganar el duelo 1, con tope en el máximo")
    t.eq(run.healed, hp - before)
    local first = run.rival_id
    run:skip_reward()
    t.eq(run.phase, "load")
    run:close_and_spin()
    t.eq(run.phase, "duel")
    t.truthy(run.rival_id ~= first, "el duelo 2 no repite rival")
    t.eq(run.duel.player.hp, hp, "el duelo 2 empieza con la salud conservada")
    t.eq(run.duel.player.max_hp, maximum)
end

function S.test_la_carga_del_duelo_2_parte_de_la_del_1()
    for seed = 1, 500 do
        local run = Run.new("chico", seed)
        local l = run:loadout()
        l:clear(2)
        l:place(6, "fogueo")
        local load = l:bullets()
        run:close_and_spin()
        play_out(run)
        if run.duel.winner == "player" then
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            run:skip_reward()
            t.eq(joined(run:loadout():bullets()), joined(load))
            return
        end
    end
    error("no hay semilla con victoria")
end

function S.test_recompensa_va_a_la_cartuchera()
    local run = run_won_first("chico")
    local load = run.bullets
    local pick = run:reward_options()[2]
    local n = run.bandolier:count(pick)
    run:choose_reward(pick)
    t.eq(run.phase, "load")
    t.eq(run.bandolier:size(), #Characters.chico.bandolier + 1)
    t.eq(run.bandolier:count(pick), n + 1)
    t.eq(joined(run:loadout():bullets()), joined(load), "la carga previa no cambia sola")
    local out = run:loadout():left_out()
    t.eq(out[#out], pick, "la bala nueva queda fuera del tambor")
    t.truthy(run:loadout():place(6, pick), "y se puede cargar")
    run:close_and_spin()
    t.truthy(same_cycle(run.duel.player.cylinder, run.bullets), "duelo 2 con la bala nueva")
    t.eq(#Characters.chico.bandolier, 7, "los datos no se modifican")

    local run2 = run_won_first("chico")
    local before = joined(run2.bandolier:list())
    run2:skip_reward()
    t.eq(joined(run2.bandolier:list()), before, "pasar no cambia la cartuchera")
end

function S.test_cartuchera_llena_pide_descarte()
    local run = run_won_first("chico")
    while not run.bandolier:is_full() do run.bandolier:add("plomo") end
    t.eq(run.bandolier:size(), Balance.bandolier_max)
    local pick
    for _, id in ipairs(run:reward_options()) do
        if id ~= "rebote" then pick = pick or id end
    end
    local before = joined(run.bandolier:list())
    t.eq(pcall(run.choose_reward, run, pick), false, "llena sin descarte")
    t.eq(pcall(run.choose_reward, run, pick, 0), false, "descarte 0")
    t.eq(pcall(run.choose_reward, run, pick, 11), false, "descarte fuera")
    t.eq(run.phase, "reward")
    t.eq(joined(run.bandolier:list()), before, "sin cambios tras los errores")
    -- Sale el único Rebote, que estaba cargado en la recámara 4: queda vacía (R2.3).
    t.eq(run.bullets[4], "rebote")
    local idx
    for i, id in ipairs(run.bandolier:list()) do
        if id == "rebote" then idx = i end
    end
    run:choose_reward(pick, idx)
    t.eq(run.bandolier:size(), Balance.bandolier_max)
    t.eq(run.bandolier:count("rebote"), 0)
    t.eq(run.bandolier:count(pick), 1)
    t.eq(run:loadout():bullets()[4], false, "la recámara del Rebote queda vacía")

    local run2 = run_won_first("chico")
    while not run2.bandolier:is_full() do run2.bandolier:add("plomo") end
    local full = joined(run2.bandolier:list())
    run2:skip_reward()
    t.eq(joined(run2.bandolier:list()), full, "con la cartuchera llena también se puede pasar")
end

function S.test_recompensa_invalida_falla()
    local run = run_won_first("chico")
    local opts = run:reward_options()
    t.eq(pcall(run.choose_reward, run, "plomo"), false, "bala no ofrecida")
    t.eq(pcall(run.choose_reward, run, opts[1], 1), false, "descarte sin cartuchera llena")
    t.eq(run.phase, "reward", "sigue en recompensa")
    t.eq(run.bandolier:size(), #Characters.chico.bandolier, "cartuchera intacta")
    t.eq(pcall(run.reward_options, Run.new("chico", 1)), false, "sin recompensa en carga")
end

function S.test_to_data_reune_personaje_cartuchera_y_carga()
    local run = Run.new("tahur", 2)
    run:loadout():clear(2)
    local d = run:to_data()
    t.eq(d.character, "tahur")
    t.eq(joined(d.bandolier.bullets), joined(Characters.tahur.bandolier))
    t.eq(d.bandolier.max, Balance.bandolier_max)
    t.eq(joined(d.load), joined(run:loadout():bullets()))
    local b = Bandolier.from_data(d.bandolier)
    local l = Loadout.from_data(b, d.load)
    t.eq(joined(b:list()), joined(run.bandolier:list()), "cartuchera ida y vuelta")
    t.eq(joined(l:bullets()), joined(d.load), "carga ida y vuelta")
    d.load[1] = "plata"
    t.eq(run:loadout():bullets()[1], "plomo", "los datos son una copia")
    run:close_and_spin()
    t.eq(joined(run:to_data().load), joined(run.bullets), "en duelo, la última carga cerrada")
end

-- Partida con un personaje de mucha salud (copia de los datos, que no se modifican) para que la
-- racha llegue lejos sin depender de la suerte: prueba la estructura de la partida, no el equilibrio.
local function sturdy(char, seed, hp)
    local run = Run.new(char, seed)
    local c = {}
    for k, v in pairs(run.character) do c[k] = v end
    c.hp = hp
    run.character, run.hp = c, hp
    return run
end

-- Juega con el bot hasta perder o hasta ganar `duels` duelos. Devuelve la traza y la partida.
local function streak_trace(seed, duels)
    local run = sturdy("chico", seed, 300)
    local out = {}
    local guard = 0
    while run.phase ~= "over" and run.streak < duels do
        guard = guard + 1
        if guard > duels + 1 then error("la racha no avanza") end
        out[#out + 1] = run:duel_number() .. ":" .. run.rival_id .. ":" .. tostring(run.opponent.condition)
        Bot.load_and_spin(run)
        out[#out + 1] = joined(run.bullets)
        Bot.play_duel(run.duel)
        out[#out + 1] = run.duel.winner .. "/" .. run.duel.turn .. "/" .. run.duel.player.hp
        run:finish_duel()
        Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
        if run.phase == "reward" then
            out[#out + 1] = run.healed .. "/" .. run.hp .. "/" .. run.next_rival_id
            out[#out + 1] = table.concat(run:reward_options(), ",")
            Bot.choose_reward(run)
            out[#out + 1] = table.concat(run.bandolier:list(), ",")
        end
    end
    return table.concat(out, "|"), run
end

-- R1.1: sin fin fijo. Cada victoria suma 1 a la racha y sigue (los rivales, en test_opponents.lua).
function S.test_la_racha_no_tiene_fin_fijo()
    local Rivals = require("src.data.rivals")
    local run = sturdy("chico", 4, 300)
    t.eq(run.streak, 0)
    t.eq(run:duel_number(), 1)
    local seen = {}
    for n = 1, 12 do
        t.eq(run.phase, "load", "duelo " .. n)
        t.eq(run:duel_number(), n)
        seen[run.rival_id] = true
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        t.eq(run.duel.winner, "player", "con 300 de salud se gana el duelo " .. n)
        run:finish_duel()
        Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
        t.eq(run.streak, n, "cada victoria suma 1")
        t.eq(run.phase, "reward", "tras la victoria " .. n .. " sigue la partida (evento vacío y recompensa)")
        t.eq(run.result, nil)
        t.truthy(Rivals[run.next_rival_id] ~= nil, "rival siguiente, duelo " .. (n + 1))
        t.eq(#run:reward_options(), n % 5 == 0 and Balance.boss_reward_count or Balance.reward_count)
        run:skip_reward()
    end
    local kinds = 0
    for _ in pairs(seen) do kinds = kinds + 1 end
    t.truthy(run.streak > kinds, "más duelos que rivales distintos")
end

-- R1.1: la primera derrota termina la partida, en el duelo que sea; después no se puede seguir.
local function check_over(run, streak)
    t.eq(run.phase, "over")
    t.eq(run.result, "lost")
    t.eq(run.hp, 0)
    t.eq(run.streak, streak, "la derrota no suma racha")
    t.eq(run:duel_number(), streak + 1, "duelo en que se pierde")
    t.eq(pcall(run.finish_duel, run), false, "no se cierra otra vez")
    t.eq(pcall(run.reward_options, run), false, "sin recompensa")
    t.eq(pcall(run.skip_reward, run), false, "sin recompensa que pasar")
    t.eq(pcall(run.loadout, run), false, "sin carga del duelo siguiente")
    t.eq(pcall(run.close_and_spin, run), false, "sin duelo siguiente")
end

function S.test_perder_termina_la_partida()
    for seed = 1, 400 do
        local run = started("chico", seed)
        play_out(run)
        if run.duel.winner == "rival" then
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            check_over(run, 0)
            return
        end
    end
    error("ninguna semilla perdió")
end

function S.test_perder_tras_una_racha_termina_la_partida()
    local found = {}
    for seed = 1, 300 do
        local run = Run.new("tahur", seed)
        while run.phase ~= "over" do
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            if run.phase == "reward" then Bot.choose_reward(run) end
        end
        check_over(run, run.streak)
        found[math.min(run.streak, 3)] = true
    end
    t.truthy(found[1] and found[2] and found[3], "derrotas en el duelo 2, en el 3 y más allá")
end

-- R1.4: una racha de 10 duelos con la misma semilla y las mismas decisiones es idéntica.
function S.test_determinismo_de_una_racha_de_10_duelos()
    local differ = false
    local first
    for seed = 1, 5 do
        local a, run = streak_trace(seed, 10)
        local b = streak_trace(seed, 10)
        t.eq(run.streak, 10, "llega a 10 victorias, semilla " .. seed)
        t.eq(a, b, "semilla " .. seed)
        if first and first ~= a then differ = true end
        first = first or a
    end
    t.truthy(differ, "semillas distintas dan rachas distintas")
end

function S.test_finish_duel_antes_de_tiempo_falla()
    local run = Run.new("chico", 1)
    t.eq(pcall(run.finish_duel, run), false, "en carga")
    run:close_and_spin()
    t.eq(pcall(run.finish_duel, run), false, "duelo sin terminar")
end

-- R2.6: misma semilla y mismas decisiones (incluida la carga) = mismo resultado.
local function trace(seed, edit)
    local run = Run.new("tahur", seed)
    if edit then
        local l = run:loadout()
        l:clear(2)
        l:place(6, "fogueo")
    end
    local out = { joined(run:loadout():bullets()) }
    run:close_and_spin()
    play_out(run)
    out[#out + 1] = run.duel.winner
    out[#out + 1] = run.duel.turn
    out[#out + 1] = run.duel.player.hp
    run:finish_duel()
    Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
    if run.phase == "reward" then
        local o = run:reward_options()
        out[#out + 1] = table.concat(o, ",")
        run:choose_reward(o[1])
        run:loadout():place(3, o[1])
        out[#out + 1] = joined(run:loadout():bullets())
        run:close_and_spin()
        play_out(run)
        out[#out + 1] = run.duel.turn
        out[#out + 1] = run.duel.player.hp
    end
    return table.concat(out, "|", 1, #out)
end

function S.test_determinismo_con_carga()
    local differ = 0
    for seed = 1, 30 do
        t.eq(trace(seed), trace(seed), "semilla " .. seed)
        t.eq(trace(seed, true), trace(seed, true), "semilla " .. seed .. " con carga editada")
        if trace(seed):gsub("^[^|]*|", "") ~= trace(seed, true):gsub("^[^|]*|", "") then
            differ = differ + 1
        end
    end
    t.truthy(differ > 0, "la carga cambia el resultado en alguna semilla")
end

-- D-122: El Camino termina al ganar el duelo Balance.camino.duels (el jefe final), con el mismo
-- azar que la racha hasta ese momento; perder antes es derrota como en la racha.
function S.test_el_camino_termina_ganando_al_jefe_final()
    local run = Run.new("chico", "revolver", 4, "camino")
    local c = {}
    for k, v in pairs(run.character) do c[k] = v end
    c.hp = 300
    run.character, run.hp = c, 300
    local pve = sturdy("chico", 4, 300)
    t.eq(run.rival_id, pve.rival_id, "mismo rival del duelo 1 que la racha")
    local final_boss
    for n = 1, Balance.camino.duels do
        t.eq(run.phase, "load", "duelo " .. n)
        if n == Balance.camino.duels then final_boss = run.opponent end
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        t.eq(run.duel.winner, "player")
        run:finish_duel()
        if n < Balance.camino.duels then
            Bot.pass_event(run)
            t.eq(run.phase, "reward", "sigue tras el duelo " .. n)
            run:skip_reward()
        end
    end
    t.eq(final_boss.boss, true, "el último duelo es de jefe")
    t.eq(run.phase, "over")
    t.eq(run.result, "won")
    t.eq(run.streak, Balance.camino.duels)
    t.eq(run.reward, nil, "sin recompensa al terminar")
end
function S.test_el_camino_se_pierde_como_la_racha()
    local run = Run.new("chico", "revolver", 4, "camino")
    run:close_and_spin()
    run.duel.player.hp = 0
    run.duel.winner, run.duel.phase = "rival", "over"
    run:finish_duel()
    t.eq(run.phase, "over"); t.eq(run.result, "lost")
end
-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
