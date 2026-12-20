-- Corona de la Trilladora (Spec 014 R3, layout = "gatling"): cálculo puro (sin love.*) del ángulo
-- de cada recámara y de la marca de la ráfaga. Lo usan la carga (load_view) y el duelo (duel_view);
-- cada vista pone el radio y el dibujo. Con 9 recámaras y ráfagas de 3 salen 3 grupos de 3: las
-- recámaras de un grupo van más juntas (STEP) y entre grupos queda un hueco más ancho. Los grupos
-- son de recámaras fijas (1-3, 4-6, 7-9): el tambor gira entero, con la recámara del puntero arriba.
-- Ángulos en radianes, 0 = arriba y creciendo hacia la derecha (sentido del reloj).
local M = {}

local TAU = 2 * math.pi

M.STEP = math.rad(34) -- separación entre dos recámaras de un mismo grupo

-- Grupos de la corona: n / per, o nil si no salen grupos enteros (entonces va todo repartido igual).
function M.groups(n, per)
    if per and per >= 2 and n % per == 0 then return math.floor(n / per) end
    return nil
end

-- Ángulo fijo de la posición j (0 a n; decimales vale: va a medias entre las dos recámaras vecinas).
local function base(j, n, per)
    local G = M.groups(n, per)
    local r = j % n
    local i = math.floor(r)
    local frac = r - i
    local function vertex(v) -- ángulo de la posición entera v (0..n)
        if not G then return v * TAU / n end
        if v >= n then return TAU end
        return math.floor(v / per) * TAU / G + (v % per) * M.STEP
    end
    return vertex(i) + (vertex(i + 1) - vertex(i)) * frac
end

local function norm(a)
    return a - math.floor(a / TAU) * TAU
end

-- Ángulo de la recámara `slot` (1..n) con el tambor en la posición `rot` (decimal mientras gira):
-- la recámara `rot` queda arriba (0) y las demás giran con ella. Va de 0 a menos de 2π.
function M.slot_angle(slot, rot, n, per)
    return norm(base(slot - 1, n, per) - base(rot - 1, n, per))
end

-- Recámaras de la ráfaga: las de index_ahead(0..per-1) de un tambor (src/rules/cylinder.lua).
-- Con un tambor sin vuelta pueden ser menos (index_ahead da nil).
function M.burst(cyl, per)
    local list = {}
    for k = 0, (per or 1) - 1 do
        local slot = cyl:index_ahead(k)
        if slot then list[#list + 1] = slot end
    end
    return list
end

-- Arco común de una ráfaga (lista de recámaras en orden de disparo, M.burst): de la primera a la
-- última, con el tambor en `rot`. Devuelve a0, a1 con a1 >= a0 (el arco sigue hacia delante).
function M.burst_arc(burst, rot, n, per)
    local a0 = M.slot_angle(burst[1], rot, n, per)
    local a1 = M.slot_angle(burst[#burst], rot, n, per)
    if a1 < a0 then a1 = a1 + TAU end
    return a0, a1
end

-- Ángulos de las ranuras entre grupos con el tambor en `rot`: a medias entre la última recámara de
-- cada grupo y la primera del siguiente. Vacío si no hay grupos.
function M.gaps(rot, n, per)
    local G = M.groups(n, per)
    local list = {}
    if not G then return list end
    for g = 1, G do
        local last = g * per - 1 -- posición (0..n-1) de la última del grupo g
        local a = base(last, n, per)
        local b = last + 1 >= n and TAU or base(last + 1, n, per)
        list[#list + 1] = norm((a + b) / 2 - base(rot - 1, n, per))
    end
    return list
end

-- Puntos (lista plana x1, y1, x2, y2...) de un arco de radio r entre dos ángulos, para love.graphics.line.
function M.arc_points(cx, cy, r, a0, a1, step)
    local pts = {}
    local steps = math.max(2, math.ceil((a1 - a0) / (step or math.rad(4))))
    for i = 0, steps do
        local a = a0 + (a1 - a0) * i / steps
        pts[#pts + 1] = cx + r * math.sin(a)
        pts[#pts + 1] = cy - r * math.cos(a)
    end
    return pts
end

-- Posición (x, y) a radio r y ángulo a.
function M.point(cx, cy, r, a)
    return cx + r * math.sin(a), cy - r * math.cos(a)
end

-- Centros de las recámaras de un tambor pequeño según su `layout` (la ficha del arma en la selección):
-- lista de {x, y} con la recámara 1 arriba (círculo y corona) o a la izquierda (fila). "gatling" usa
-- los mismos ángulos que la carga y el duelo (grupos de `per`); "circle", el reparto igual de siempre.
function M.icon_points(layout, n, per, cx, cy, r)
    local list = {}
    for i = 1, n do
        if layout == "row" then
            list[i] = { cx + (i - (n + 1) / 2) * r, cy }
        else
            local a = layout == "gatling" and M.slot_angle(i, 1, n, per) or (i - 1) * TAU / n
            local x, y = M.point(cx, cy, r, a)
            list[i] = { x, y }
        end
    end
    return list
end
return M