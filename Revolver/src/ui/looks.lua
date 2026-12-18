-- Aspectos equipados aplicados al dibujo del pistolero del jugador (Spec 006 R4.1). Solo
-- presentación: ninguna regla lo usa. dress() es puro; get() lee el guardado una vez.
local Cosmetics = require("src.data.cosmetics")
local Figures = require("src.data.figures")

local M = {}

local cache = nil

-- Aspectos equipados por un personaje ({ [capa] = id }), leídos del guardado la primera vez
-- (Spec 013 R6.1: cada personaje lleva los suyos).
function M.get(character)
    if not cache then
        local ok, p = pcall(function() return require("src.save").load_progress() end)
        cache = ok and p.equipped or {}
    end
    return cache[character] or {}
end

-- La pantalla de aspectos avisa al equipar con todo lo equipado ({ [personaje] = { [capa] = id } });
-- las pruebas lo vacían con nil.
function M.set(equipped)
    cache = equipped
end

-- Definición del pistolero `id` con el arma y los aspectos equipados. Sin aspectos válidos
-- devuelve lo mismo que Figures.armed (el id tal cual con el revólver). Un aspecto desconocido
-- o de otra capa se ignora.
function M.dress(id, weapon_id, equipped)
    local base = Figures.figures[id]
    if not base then return Figures.armed(id, weapon_id) end
    local t, any = nil, false
    for _, layer in ipairs(Cosmetics.LAYERS) do
        local c = Cosmetics.by_id[(equipped or {})[layer] or ""]
        if c and c.layer == layer then
            if not t then
                t = {}
                for k, v in pairs(base) do t[k] = v end
                if weapon_id then t.weapon = weapon_id end
            end
            if layer == "weapon" then
                t.recolor = { weapon = c.recolor }
            else
                t[layer] = c.piece
            end
            any = true
        end
    end
    if not any then return Figures.armed(id, weapon_id) end
    return t
end

return M
