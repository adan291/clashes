-- Combos por posición (Spec 012 R3; por arma, Spec 013 R3). Reglas puras: sin love.graphics/audio/window.
--
-- Vecindad en el orden de disparo (definiciones de la Spec 012):
--   tambor circular (revólver, Trilladora): la de antes de la 1 es la última, y la de después de la
--   última es la 1.
--   fila (Carabina) y dos caños (Recortada, caño izquierdo antes que el derecho): sin vuelta; la 1 no
--   tiene recámara de antes ni la última de después.
-- Es una relación de posición dentro del tambor, así que se cumple igual con cualquier giro.
-- Los efectos los aplica el duelo (src/rules/duel.lua); aquí solo se decide qué combo activa una bala.
-- Por arma (D-141): cada arma puede quitar o cambiar un combo (weapons en src/data/combos.lua) y
-- tener uno propio (own). Las funciones que reciben `weapon` aceptan un id o una tabla de
-- src/data/weapons.lua; sin arma, los combos de la base.
local Data = require("src.data.combos")
local Weapons = require("src.data.weapons")

local M = {}

-- Recámara vecina de `slot` por el lado `side` ("before" o "after") en el tambor `cyl`, o nil.
function M.neighbor(cyl, slot, side)
    local n = cyl:size()
    local j = side == "before" and slot - 1 or slot + 1
    if cyl.circular then return (j - 1) % n + 1 end
    if j < 1 or j > n then return nil end
    return j
end

-- Id de un arma: weapon es un id o una tabla de src/data/weapons.lua (se busca por identidad). nil
-- si no es ninguna de las de Weapons.order (armas de prueba): combos de la base.
function M.weapon_id(weapon)
    if type(weapon) == "string" then return weapon end
    if type(weapon) ~= "table" then return nil end
    for _, id in ipairs(Weapons.order) do
        if Weapons[id] == weapon then return id end
    end
    return nil
end

local function is_own(id)
    for _, o in pairs(Data.own or {}) do
        if o == id then return true end
    end
    return false
end

-- Combo `id` con la variante del arma: la base, la base mezclada con weapons[arma] o nil si el arma
-- lo quita. Un combo propio (own) solo vale con su arma. Las mezclas se guardan para no crearlas en
-- cada disparo.
local merged = {}
function M.spec(id, weapon)
    local c = Data[id]
    if type(c) ~= "table" or not c.bullet then return nil end
    local wid = M.weapon_id(weapon)
    if is_own(id) and not (wid and Data.own[wid] == id) then return nil end
    local v = wid and c.weapons and c.weapons[wid]
    if v == false then return nil end
    if type(v) ~= "table" then return c end
    local key = id .. "/" .. wid
    if not merged[key] then
        local m = {}
        for k, x in pairs(c) do if k ~= "weapons" then m[k] = x end end
        for k, x in pairs(v) do m[k] = x end
        merged[key] = m
    end
    return merged[key]
end

-- Combos que valen con el arma, en el orden en que se comprueban: los de order que no quita y su
-- combo propio al final.
function M.list(weapon)
    local out = {}
    for _, id in ipairs(Data.order) do
        if M.spec(id, weapon) then out[#out + 1] = id end
    end
    local wid = M.weapon_id(weapon)
    local own = wid and Data.own and Data.own[wid]
    if own then out[#out + 1] = own end
    return out
end

-- Todos los combos de todas las armas (para contar en la simulación): order y después los propios.
function M.all()
    local out, seen = {}, {}
    for _, id in ipairs(Data.order) do out[#out + 1] = id; seen[id] = true end
    for _, wid in ipairs(Weapons.order) do
        local own = Data.own and Data.own[wid]
        if own and not seen[own] then out[#out + 1] = own; seen[own] = true end
    end
    return out
end

-- ¿Es `slot` la última recámara cargada de la fila? La de mayor número con bala en la carga cerrada
-- (cyl:get, gastada o no). Solo en tambores no circulares.
local function last_loaded(cyl, slot)
    if cyl.circular or not cyl:get(slot) then return false end
    for k = slot + 1, cyl:size() do
        if cyl:get(k) then return false end
    end
    return true
end

-- Combo que activa la bala `bullet` al resolverse desde la recámara `slot` del tambor `cyl`.
-- Devuelve id y recámara vecina (nil en los de posición), o nil. La vecina cuenta aunque esté
-- gastada (cyl:get); con hollow, tiene que estar vacía o gastada ahora (cyl:live nil).
-- gone (opcional): { [recámara] = true } de las que se darían por gastadas en una simulación sin
-- tocar el tambor (la intención de Duel:visible).
-- weapon (opcional): arma del tirador. volley (opcional): { [recámara] = true } de las del disparo en
-- curso si tiene 2 o más; con volley_only la vecina tiene que estar en él.
function M.find(cyl, bullet, slot, gone, weapon, volley)
    if not (cyl and bullet and slot) then return nil end
    for _, id in ipairs(M.list(weapon)) do
        local c = M.spec(id, weapon)
        if c.bullet == bullet then
            if c.position == "last_loaded" then
                if last_loaded(cyl, slot) then return id, nil end
            else
                local j = M.neighbor(cyl, slot, c.side)
                local hollow = j and (not cyl:live(j) or (gone and gone[j]))
                local together = not c.volley_only or (j and volley and volley[j])
                if j and together and ((c.hollow and hollow) or (not c.hollow and cyl:get(j) == c.neighbor)) then
                    return id, j
                end
            end
        end
    end
    return nil
end

-- Parejas que forman combo ahora en el tambor `cyl` (para la marca de la pantalla, Spec 012 R3.8):
-- lista de { combo = id, slot = recámara de la bala que lo activa, neighbor = recámara vecina }, en
-- orden de recámara. Solo balas vivas (una gastada ya no activa nada); la vecina, como en find.
-- barrels = true (caños independientes): sin Salto de plata, como en el duelo.
-- weapon (opcional): combos de ese arma; volley_only cuenta como posible (todas en un disparo). Los
-- combos de posición (Cuenta atrás) salen con neighbor nil.
function M.links(cyl, barrels, weapon)
    local out, all = {}, {}
    for slot = 1, cyl:size() do all[slot] = true end
    for slot = 1, cyl:size() do
        local id, j = M.find(cyl, cyl:live(slot), slot, nil, weapon, all)
        if id and not (barrels and Data[id].effect == "pointer_skip") then
            out[#out + 1] = { combo = id, slot = slot, neighbor = j }
        end
    end
    return out
end

-- Recámara a la que salta el puntero con el Salto de plata: desde el puntero, la primera con bala
-- viva. En un tambor circular sin balas vivas no se mueve; sin tambor circular, si no queda bala viva
-- por delante, pasa del final (capacidad + 1: recarga obligatoria).
-- from y gone (opcionales, para simular sin tocar el tambor): recámara desde la que se busca en
-- lugar del puntero y { [recámara] = true } de las que se dan por gastadas.
function M.skip_target(cyl, from, gone)
    local n, p = cyl:size(), from or cyl.pointer
    local function alive(i) return cyl:live(i) and not (gone and gone[i]) end
    if cyl.circular then
        local any = false
        for i = 1, n do
            if alive(i) then any = true end
        end
        if not any then return p end
        while not alive(p) do p = p % n + 1 end
        return p
    end
    while p <= n and not alive(p) do p = p + 1 end
    return p
end

return M
