local t = require("tests.t")
local Run = require("src.rules.run")
local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Characters = require("src.data.characters")
local Balance = require("src.data.run")
local S = {}

-- Juega el duelo actual con el jugador disparando siempre. Devuelve cuando termina.
local function play_out(run)
    local d = run.duel
    local guard = 0
    while not d:is_over() do
        guard = guard + 1
        if guard > 500 then error("el duelo no termina") end
        if d.phase == "player" then
            d:player_fire()
        elseif d.phase == "rival" then
            d:rival_turn()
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
    t.eq(run.rival_id, "forastero")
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
    t.eq(hp, math.min(10, before + Balance.heal_between_duels), "cura al ganar el duelo 1, con tope en el máximo")
    t.eq(run.healed, hp - before)
    run:skip_reward()
    t.eq(run.phase, "load")
    run:close_and_spin()
    t.eq(run.phase, "duel")
    t.eq(run.rival_id, "cuatrero")
    t.eq(run.duel.player.hp, hp, "el duelo 2 empieza con la salud conservada")
    t.eq(run.duel.player.max_hp, 10)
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
    -- Sale el único Rebote, que estaba cargado en la recámara 3: queda vacía (R2.3).
    t.eq(run.bullets[3], "rebote")
    local idx
    for i, id in ipairs(run.bandolier:list()) do
        if id == "rebote" then idx = i end
    end
    run:choose_reward(pick, idx)
    t.eq(run.bandolier:size(), Balance.bandolier_max)
    t.eq(run.bandolier:count("rebote"), 0)
    t.eq(run.bandolier:count(pick), 1)
    t.eq(run:loadout():bullets()[3], false, "la recámara del Rebote queda vacía")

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

function S.test_ganar_duelo_2_termina_ganado()
    for seed = 1, 400 do
        local run = started("chico", seed)
        play_out(run)
        if run.duel.winner == "player" then
            run:finish_duel()
            run:skip_reward()
            run:close_and_spin()
            play_out(run)
            if run.duel.winner == "player" then
                run:finish_duel()
                t.eq(run.phase, "over")
                t.eq(run.result, "won")
                return
            end
        end
    end
    error("ninguna semilla ganó la partida")
end

function S.test_perder_termina_la_partida()
    for seed = 1, 400 do
        local run = started("chico", seed)
        play_out(run)
        if run.duel.winner == "rival" then
            run:finish_duel()
            t.eq(run.phase, "over")
            t.eq(run.result, "lost")
            t.eq(run.hp, 0)
            return
        end
    end
    error("ninguna semilla perdió")
end

function S.test_perder_en_duelo_2()
    for seed = 1, 600 do
        local run = started("tahur", seed)
        play_out(run)
        if run.duel.winner == "player" then
            run:finish_duel()
            run:skip_reward()
            run:close_and_spin()
            play_out(run)
            if run.duel.winner == "rival" then
                run:finish_duel()
                t.eq(run.result, "lost")
                t.eq(run.phase, "over")
                return
            end
        end
    end
    error("ninguna semilla perdió el duelo 2")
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

return S
