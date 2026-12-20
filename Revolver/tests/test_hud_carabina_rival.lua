-- Spec 015 R7 (tarea 10): con la Carabina en el lado rival, su fila de recámaras en columna no se cruza
-- con su placa del arma, su contador, sus estados ni sus filas de balas. Geometría pura (DuelView.hud),
-- sin dibujar. Con el jugador el HUD queda como estaba.
local t = require("tests.t")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Run = require("src.rules.run")
local DuelView = require("src.ui.duel_view")
local S = {}

local function overlap(a, b)
    return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end
local function box(r) return string.format("{x=%s,y=%s,w=%s,h=%s}", r.x, r.y, r.w, r.h) end

-- Nada del HUD de ese lado toca la columna, con `gap` píxeles de aire en horizontal.
local function assert_clear(side, weapon, who, gap)
    local h = DuelView.hud(side, weapon)
    t.truthy(h.col, who .. ": la Carabina dibuja columna")
    local fat = { x = h.col.x - gap, y = h.col.y, w = h.col.w + 2 * gap, h = h.col.h }
    for _, name in ipairs({ "plate", "count", "status", "shield", "rows" }) do
        t.truthy(not overlap(fat, h[name]), who .. ": la columna " .. box(h.col) .. " pisa " .. name .. " " .. box(h[name]))
    end
    -- La columna cabe en el cartel (papel: x 8 a 628).
    t.truthy(h.col.x >= 8 and h.col.x + h.col.w <= 628, who .. ": columna dentro del cartel " .. box(h.col))
end

function S.test_columna_del_rival_no_pisa_su_hud_con_la_riflera_y_la_correcaminos()
    for _, id in ipairs({ "riflera", "correcaminos" }) do
        t.eq(Rivals[id].weapon, "carbine", id)
        assert_clear("rival", Weapons[Rivals[id].weapon], Rivals[id].name, DuelView.COL_GAP)
    end
end

function S.test_columna_del_jugador_no_cambia()
    local h = DuelView.hud("player", Weapons.carbine)
    t.truthy(h.col, "jugador: la Carabina dibuja columna")
    -- Placa, contador, escudo y filas de balas no se cruzan con la columna, como antes de la tarea 10.
    for _, name in ipairs({ "plate", "count", "shield", "rows" }) do
        t.truthy(not overlap(h.col, h[name]), "jugador: la columna " .. box(h.col) .. " pisa " .. name .. " " .. box(h[name]))
    end
    t.truthy(h.col.x >= 8 and h.col.x + h.col.w <= 628, "jugador: columna dentro del cartel " .. box(h.col))
    -- Como antes de la tarea 10: franja de 126 px que arranca 40 px a la derecha de x = 18 - 20.
    t.eq(h.region.x, 18 - 20 + DuelView.COL_MARGIN)
    t.eq(h.region.w, 126)
    -- R7.3: los estados del jugador (Quemado, Dinamita...) siguen donde estaban, con todo el ancho de la cabecera.
    t.eq(h.status.x, 16)
    t.eq(h.status.w, 300)
end

function S.test_sin_columna_el_hud_no_cambia()
    for _, id in ipairs({ "revolver", "shotgun", "gatling" }) do
        for _, side in ipairs({ "player", "rival" }) do
            local h = DuelView.hud(side, Weapons[id])
            t.eq(h.col, nil, id .. " " .. side)
            local D = DuelView.L[side].drum
            t.eq(h.region.x, D.x - 20, id .. " " .. side)
            t.eq(h.region.w, 166, id .. " " .. side)
            t.eq(h.status.w, 300, id .. " " .. side)
        end
    end
end

-- En pantalla: los botones del jugador (centrados bajo los pistoleros) no llegan a la columna del rival.
function S.test_botones_no_llegan_a_la_columna_del_rival()
    local run = Run.new("chico", "carbine", 3, "practice", { rival = "riflera" })
    local ev = assert(run:close_and_spin())
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, ev, 3); v:skip()
    local col = DuelView.hud("rival", Weapons.carbine).col
    for _, b in ipairs(v:buttons()) do
        t.truthy(not overlap(col, { x = b.x, y = b.y, w = b.w, h = b.h }), "botón " .. b.label)
    end
end
return S
