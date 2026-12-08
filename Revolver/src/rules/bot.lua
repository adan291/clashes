-- Bot sencillo para la simulación. Reglas puras: solo usa la API pública de Duel y Run.
--
-- Heurística (provisional, no es balance del juego):
--   * Gira si queda algún giro y la recámara actual vale poco (vacía o Fogueo).
--   * Con el rasgo choose_spin elige la opción cuya bala vale más.
--   * Recompensa: coge la mejor bala ofrecida si supera a la peor recámara; si no, pasa.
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

-- Elige la recompensa. Devuelve los eventos del duelo siguiente.
function M.choose_reward(run)
    local best, best_value = nil, -1
    for _, id in ipairs(run:reward_options()) do
        local v = M.value(id)
        if v > best_value then best, best_value = id, v end
    end
    local worst_slot, worst_value = 1, math.huge
    for slot = 1, 6 do
        local v = M.value(run.bullets[slot])
        if v < worst_value then worst_slot, worst_value = slot, v end
    end
    if best_value > worst_value then
        return run:choose_reward(best, worst_slot)
    end
    return run:skip_reward()
end

-- Juega una partida entera. Devuelve estadísticas:
-- { result, duels_won, player_turns, damage_dealt, damage_taken }
function M.play_run(character_id, seed)
    local run, events = Run.new(character_id, seed)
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
            count(M.choose_reward(run))
        elseif run.result == "won" then
            stats.duels_won = stats.duels_won + 1
        end
    end
    stats.result = run.result
    return stats
end

return M
