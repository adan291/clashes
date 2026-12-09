-- Bot sencillo para la simulación. Reglas puras: solo usa la API pública de Duel y Run.
--
-- Heurística (provisional, no es balance del juego):
--   * Gira si queda algún giro y la recámara actual vale poco (vacía o Fogueo).
--   * Con el rasgo choose_spin elige la opción cuya bala vale más.
--   * Carga: las 6 mejores balas de la cartuchera, de más a menos valor (M.load).
--   * Recompensa: coge la mejor bala ofrecida; con la cartuchera llena descarta la peor si la
--     nueva vale más, si no pasa (M.pick_reward).
local Run = require("src.rules.run")

local M = {}

-- Valor aproximado de cada bala para el bot.
M.VALUE = {
    plomo = 2,
    fogueo = 1,
    rebote = 3,
    doble = 3,
    fuego = 3.5,
    dinamita = 4,
    punta_hueca = 3,
    plata = 3,
}
M.SPIN_BELOW = 2 -- gira si la bala actual vale menos que esto

function M.value(bullet)
    if not bullet then return 0 end
    return M.VALUE[bullet] or 2
end

local function current_value(duel)
    return M.value(duel.player.cylinder:peek(0))
end

-- Juega una acción del jugador en el duelo. Devuelve la lista de eventos.
function M.player_step(duel)
    local events = {}
    local function add(list)
        for _, e in ipairs(list) do events[#events + 1] = e end
    end
    if duel:can_spin() and current_value(duel) < M.SPIN_BELOW then
        add(duel:player_spin())
        if duel:can_choose_spin() then
            local a, b = duel.spin_options[1], duel.spin_options[2]
            local cyl = duel.player.cylinder
            local va, vb = M.value(cyl:get(a)), M.value(cyl:get(b))
            add(duel:player_choose_spin(vb > va and 2 or 1))
        end
        if duel:is_over() then return events end
    end
    add(duel:player_fire())
    return events
end

-- Juega el duelo actual de la partida hasta el final. Devuelve los eventos.
function M.play_duel(duel)
    local all = {}
    local guard = 0
    while not duel:is_over() do
        guard = guard + 1
        if guard > 1000 then error("el duelo del bot no termina") end
        local ev
        if duel.phase == "player" then
            ev = M.player_step(duel)
        elseif duel.phase == "rival" then
            ev = duel:rival_turn()
        else
            error("fase inesperada " .. tostring(duel.phase))
        end
        for _, e in ipairs(ev) do all[#all + 1] = e end
    end
    return all
end

-- Decide la recompensa sin tocar la partida. Devuelve (id, descarte) o nil para pasar.
-- Coge la mejor bala ofrecida. Con la cartuchera llena descarta la peor bala de la cartuchera
-- (la última si hay empate) solo si la nueva vale más; si no, pasa.
function M.pick_reward(options, bandolier)
    local best, best_value = nil, -1
    for _, id in ipairs(options) do
        local v = M.value(id)
        if v > best_value then best, best_value = id, v end
    end
    if not best then return nil end
    if not bandolier:is_full() then return best, nil end
    local list = bandolier:list()
    local worst_i, worst_value = nil, math.huge
    for i, id in ipairs(list) do
        local v = M.value(id)
        if v <= worst_value then worst_i, worst_value = i, v end
    end
    if worst_i and best_value > worst_value then return best, worst_i end
    return nil
end

-- Elige la recompensa para la cartuchera; la partida queda en fase "load".
function M.choose_reward(run)
    local id, discard = M.pick_reward(run:reward_options(), run.bandolier)
    if id then
        run:choose_reward(id, discard)
    else
        run:skip_reward()
    end
end

-- Carga del bot (R3.1): las mejores balas de la cartuchera, de más a menos valor en las
-- recámaras 1 a 6 (empates en el orden de la cartuchera). Así la mejor queda en la recámara 1,
-- la que El Chico dispara dos veces. Si hay menos de 6 balas, el resto queda vacío.
-- Devuelve una lista de 6 (false = vacía). No modifica la cartuchera.
function M.load(bandolier, character)
    local _ = character -- la regla vale igual para todos; con El Chico importa la recámara 1
    local list = bandolier:list()
    local idx = {}
    for i = 1, #list do idx[i] = i end
    table.sort(idx, function(a, b)
        local va, vb = M.value(list[a]), M.value(list[b])
        if va ~= vb then return va > vb end
        return a < b
    end)
    local out = {}
    for slot = 1, 6 do
        local i = idx[slot]
        out[slot] = i and list[i] or false
    end
    return out
end

-- Pone la carga del bot en la partida (fase "load") y cierra. Devuelve los eventos del duelo.
function M.load_and_spin(run)
    local lo = run:loadout()
    local want = M.load(run.bandolier, run.character)
    for slot = 1, 6 do lo:clear(slot) end
    for slot = 1, 6 do
        if want[slot] then
            assert(lo:place(slot, want[slot]), "carga del bot no válida")
        end
    end
    local events, why = run:close_and_spin()
    assert(events, why)
    return events
end

-- Juega una partida entera. Devuelve estadísticas:
-- { result, duels_won, player_turns, damage_dealt, damage_taken }
function M.play_run(character_id, seed)
    local run = Run.new(character_id, seed)
    local events = M.load_and_spin(run)
    local stats = { result = nil, duels_won = 0, player_turns = 0, damage_dealt = 0, damage_taken = 0 }
    local function count(list)
        for _, e in ipairs(list) do
            if e.type == "turn" and e.who == "player" then stats.player_turns = stats.player_turns + 1 end
            if e.type == "damage" then
                if e.target == "rival" then
                    stats.damage_dealt = stats.damage_dealt + e.amount
                else
                    stats.damage_taken = stats.damage_taken + e.amount
                end
            end
        end
    end
    count(events)
    local guard = 0
    while run.phase ~= "over" do
        guard = guard + 1
        if guard > 20 then error("la partida del bot no termina") end
        count(M.play_duel(run.duel))
        -- play_duel devuelve eventos de las acciones; los de Duel.new ya se contaron.
        run:finish_duel()
        if run.phase == "reward" then
            stats.duels_won = stats.duels_won + 1
            M.choose_reward(run)
            count(M.load_and_spin(run))
        elseif run.result == "won" then
            stats.duels_won = stats.duels_won + 1
        end
    end
    stats.result = run.result
    return stats
end

return M
