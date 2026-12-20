-- Resolución de balas. Reglas puras: sin love.graphics/audio/window.
--
-- resolve(id, ctx) -> lista de eventos. ctx = { shooter = c, target = c }, donde cada
-- combatiente es una tabla { side, hp, max_hp, shield, burn_turns, fuses, next_bonus, cylinder,
-- dodge, lassoed }. dodge = Esquiva pendiente; lassoed = su siguiente disparo es clic (Lazo).
-- Muta shooter y target. No emite "fire" (lo emite el duelo) ni decide el fin del duelo.
-- ctx.volley_of: recámaras del disparo en curso (1 por defecto); lo lee volley_hits (Postas).
--
-- Lo que hace cada bala está en sus `effects` (src/data/bullets.lua) y lo ejecuta
-- src/rules/effects.lua (Spec 014 R5). Aquí solo los efectos del momento "resolve".
local Data = require("src.data.bullets")
local Effects = require("src.rules.effects")

local M = {}

M.deal_damage = Effects.deal_damage

-- Gasta el bonus de Rebote la bala que lleva un efecto damage (Spec 014: sale de los efectos).
M.consumes_bonus = Effects.consumes_bonus

-- id nil o false = recámara vacía.
function M.resolve(id, ctx)
    local events = {}
    if not id then
        events[1] = { type = "click" }
        return events
    end
    local d = Data[id]
    if not d then error("bala desconocida: " .. tostring(id), 2) end
    ctx.bullet = id -- la mejora del Armero se busca por bala (Effects.upgrade_amount)
    Effects.run("resolve", d.effects, ctx, events)
    return events
end

return M
