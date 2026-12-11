-- Spec 008, tarea 10: textos del disparo encima de los pistoleros. La zona de cada lado y la
-- colocación de las cajas son funciones puras de duel_view.lua: dentro del cartel, sin pisar
-- tambores, cabeceras, titular (columna central), botones ni registro, y apiladas sin montarse.
local t = require("tests.t")
local DuelView = require("src.ui.duel_view")

local S = {}
local L = DuelView.L
local SIDES = { "player", "rival" }

local function overlap(a, b)
    return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

-- Zonas que los textos no pueden pisar.
local function reserved(side)
    local out = {
        { name = "columna central", x = L.center.x, y = L.center.y, w = L.center.w, h = L.button.y - L.center.y },
        { name = "botones", x = 0, y = L.button.y, w = 640, h = L.button.h },
        { name = "registro", x = L.log.x, y = L.log.y, w = L.log.w, h = L.log.h },
    }
    for _, s in ipairs(SIDES) do
        local D, H = L[s].drum, L[s].head
        -- El tambor de la Trilladora sobresale unos píxeles: se reservan 4 más por cada lado.
        out[#out + 1] = { name = "tambor " .. s, x = D.x - 4, y = D.y, w = DuelView.DRUM_SIZE + 8, h = DuelView.DRUM_SIZE }
        out[#out + 1] = { name = "cabecera " .. s, x = H.x, y = H.y, w = H.w, h = 50 }
    end
    return out
end

local function inside(b, z)
    return b.x >= z.x and b.y >= z.y and b.x + b.w <= z.x + z.w and b.y + b.h <= z.y + z.h
end

function S.test_la_zona_esta_encima_del_pistolero_y_no_pisa_nada()
    for _, side in ipairs(SIDES) do
        local z = DuelView.float_zone(side, 64)
        local P = L[side].fig
        t.truthy(z.w >= 94 and z.h >= 54, side .. ": zona con sitio para nombre y número")
        t.truthy(z.cx >= z.x and z.cx <= z.x + z.w, side .. ": centrada sobre el pistolero")
        t.truthy(z.y + z.h <= P.y + 30, side .. ": termina en el sombrero")
        t.truthy(inside(z, { x = 8, y = 8, w = 620, h = 340 }), side .. ": dentro del cartel")
        for _, r in ipairs(reserved(side)) do
            t.eq(overlap(z, r), false, side .. ": no pisa " .. r.name)
        end
    end
end

function S.test_la_zona_baja_con_los_estados_de_la_cabecera()
    local z1, z2 = DuelView.float_zone("player", 64), DuelView.float_zone("player", 88)
    t.eq(z2.y, 90)
    t.eq(z1.y + z1.h, z2.y + z2.h, "el pie de la zona no se mueve")
end

function S.test_la_caja_nueva_sale_abajo_y_empuja_a_las_anteriores()
    local z = DuelView.float_zone("rival", 64)
    local b = DuelView.place_floats({ { w = 40, h = 26 }, { w = 72, h = 22 } }, z, 2)
    t.eq(b[1].y + b[1].h, z.y + z.h, "la nueva, pegada al pie")
    t.eq(b[2].y + b[2].h, b[1].y - 2, "la anterior, justo encima")
    t.eq(b[1].x, math.floor(z.cx - 20), "centrada")
end

function S.test_una_caja_ancha_se_recoloca_y_las_que_no_caben_no_salen()
    local z = DuelView.float_zone("player", 64)
    local b = DuelView.place_floats({ { w = z.w + 30, h = 20 }, { w = 10, h = z.h } }, z, 2)
    t.eq(b[1].x, z.x)
    t.eq(b[1].w, z.w)
    t.eq(b[2], nil, "la vieja no cabe y no se dibuja")
end

-- Propiedad: con cualquier lista de cajas y cabecera, las que se dibujan quedan dentro de la
-- zona, no se montan, la más nueva va más abajo y ninguna pisa una zona reservada.
function S.test_propiedad_cajas_dentro_y_sin_montarse()
    local rng = love.math.newRandomGenerator(1012)
    for _ = 1, 300 do
        local side = SIDES[rng:random(1, 2)]
        local z = DuelView.float_zone(side, rng:random(40, 100))
        local sizes = {}
        for i = 1, rng:random(1, 8) do sizes[i] = { w = rng:random(10, 150), h = rng:random(10, 40) } end
        local b = DuelView.place_floats(sizes, z, 2)
        local last
        for i = 1, #sizes do
            if b[i] then
                t.eq(i == 1 or b[i - 1] ~= nil, true, "solo se quitan las más viejas")
                t.truthy(inside(b[i], z), "dentro de la zona")
                if sizes[i].w <= z.w then
                    local cx = math.floor(z.cx - sizes[i].w / 2)
                    t.truthy(b[i].x == cx or b[i].x == z.x or b[i].x + b[i].w == z.x + z.w, "centrada o pegada al borde")
                end
                for j = 1, i - 1 do t.eq(overlap(b[i], b[j]), false, "sin montarse") end
                for _, r in ipairs(reserved(side)) do t.eq(overlap(b[i], r), false, "no pisa " .. r.name) end
                if last then t.truthy(b[i].y < last.y, "la más vieja, más arriba") end
                last = b[i]
            end
        end
    end
end

return S
