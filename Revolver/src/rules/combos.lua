-- Combos por posición (Spec 012 R3). Reglas puras: sin love.graphics/audio/window.
--
-- Vecindad en el orden de disparo (definiciones de la Spec 012):
--   tambor circular (revólver, Trilladora): la de antes de la 1 es la última, y la de después de la
--   última es la 1.
--   fila (Carabina) y dos caños (Recortada, caño izquierdo antes que el derecho): sin vuelta; la 1 no
--   tiene recámara de antes ni la última de después.
-- Es una relación de posición dentro del tambor, así que se cumple igual con cualquier giro.
-- Los efectos los aplica el duelo (src/rules/duel.lua); aquí solo se decide qué combo activa una bala.
local Data = require("src.data.combos")

local M = {}

-- Recámara vecina de `slot` por el lado `side` ("before" o "after") en el tambor `cyl`, o nil.
function M.neighbor(cyl, slot, side)
    local n = cyl:size()
    local j = side == "before" and slot - 1 or slot + 1
    if cyl.circular then return (j - 1) % n + 1 end
    if j < 1 or j > n then return nil end
    return j
end

-- Combo que activa la bala `bullet` al resolverse desde la recámara `slot` del tambor `cyl`.
-- Devuelve id y recámara vecina, o nil. La vecina cuenta aunque esté gastada (cyl:get); con
-- hollow, tiene que estar vacía o gastada ahora (cyl:live nil).
function M.find(cyl, bullet, slot)
    if not (cyl and bullet and slot) then return nil end
    for _, id in ipairs(Data.order) do
        local c = Data[id]
        if c.bullet == bullet then
            local j = M.neighbor(cyl, slot, c.side)
            if j and ((c.hollow and not cyl:live(j)) or (not c.hollow and cyl:get(j) == c.neighbor)) then
                return id, j
            end
        end
    end
    return nil
end

-- Recámara a la que salta el puntero con el Salto de plata: desde el puntero, la primera con bala
-- viva. En un tambor circular sin balas vivas no se mueve; sin tambor circular, si no queda bala viva
-- por delante, pasa del final (capacidad + 1: recarga obligatoria).
function M.skip_target(cyl)
    local n, p = cyl:size(), cyl.pointer
    if cyl.circular then
        if cyl:live_count() == 0 then return p end
        while not cyl:live(p) do p = p % n + 1 end
        return p
    end
    while p <= n and not cyl:live(p) do p = p + 1 end
    return p
end

return M
