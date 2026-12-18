-- Condiciones del duelo (Spec 004 R3). Reglas puras.
--
--   local c = Conditions.roll(n, is_boss, rival, rng, previous, next_fixed)  -- id o nil
--   Duel.new(jugador, rival, semilla, arma, c)         -- el duelo llama a los ganchos:
--     Conditions.on_start(duel)       -- Emboscada: devuelve los eventos de las recámaras gastadas
--     Conditions.spins_allowed(duel)  -- Mediodía: false (sin giros voluntarios)
--     Conditions.hides_intent(duel)   -- Tormenta: true. No cambia ninguna regla; la pantalla y lo
--                                     -- que recibe el bot del jugador no muestran la intención.
--
-- Azar de roll (run.rng): ninguna tirada en el duelo 1 (antes de Balance.condition_from) ni en los
-- de jefe (traen rival.condition); en el resto una tirada para la probabilidad y, si sale
-- condición, otra para elegir cuál. on_start usa el generador del duelo (ver duel.lua).
local Balance = require("src.data.run")

local M = {}

-- n: número del duelo (1, 2, 3...). rival: { condition } (la de Opponents.pick).
-- previous: condición del duelo anterior (nil si no tuvo). next_fixed: la fija del duelo siguiente
-- si es de jefe. Un duelo normal no saca ninguna de las dos, así el jefe conserva siempre la suya
-- (R3.1) y nunca hay dos duelos seguidos con la misma (Spec 009 R4.2).
-- state (opcional, D-154): { gap = duelos normales seguidos sin condición, seen = { [id] = true } }.
-- Con state, la condición elegida es de las que aún no han salido en la vuelta (cuando salen las
-- tres, empieza otra vuelta) y, tras Balance.condition_pity duelos sin condición, el siguiente la trae.
-- Las tiradas del generador son las mismas con y sin state.
function M.roll(n, is_boss, rival, rng, previous, next_fixed, state)
    if is_boss then return rival and rival.condition or nil end
    if n < Balance.condition_from then return nil end
    local chance = Balance.condition_chance
    local hit = rng:random(chance[2]) <= chance[1]
    if state and not hit and Balance.condition_pity and state.gap + 1 >= Balance.condition_pity then hit = true end
    if not hit then
        if state then state.gap = state.gap + 1 end
        return nil
    end
    local list = {}
    for _, id in ipairs(Balance.conditions) do
        if id ~= previous and id ~= next_fixed then list[#list + 1] = id end
    end
    if state then
        local unseen = {}
        for _, id in ipairs(list) do
            if not state.seen[id] then unseen[#unseen + 1] = id end
        end
        if #unseen == 0 then state.seen = {}; unseen = list end
        list = unseen
    end
    local pick = list[rng:random(#list)]
    if state then state.seen[pick] = true; state.gap = 0 end
    return pick
end

-- Emboscada (R3.2): una recámara cargada y sin gastar al azar de cada combatiente (primero el
-- jugador, después el rival) queda gastada sin efecto. Una tirada del generador del duelo por
-- combatiente que tenga alguna; ninguna si no tiene. Devuelve los eventos
-- { type = "spent", who, slot, bullet, ambush = true }. La bala vuelve al recargar (cylinder:reload).
function M.on_start(duel)
    local events = {}
    if duel.condition ~= "emboscada" then return events end
    for _, side in ipairs({ "player", "rival" }) do
        local cyl = duel:fighter(side).cylinder
        local live = {}
        for i = 1, cyl:size() do
            if cyl:live(i) then live[#live + 1] = i end
        end
        if #live > 0 then
            local slot = live[duel.rng:random(#live)]
            cyl:spend(slot)
            events[#events + 1] = { type = "spent", who = side, slot = slot, bullet = cyl:get(slot), ambush = true }
        end
    end
    return events
end

-- Mediodía (R3.2): no hay giros voluntarios. Los giros al empezar y tras recargar no cambian.
function M.spins_allowed(duel)
    return duel.condition ~= "mediodia"
end

-- Tormenta de arena (R3.2, R3.4): la intención del rival no se muestra.
function M.hides_intent(duel)
    return duel.condition == "tormenta"
end

return M
