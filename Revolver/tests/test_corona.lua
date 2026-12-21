-- Dibujo de la Trilladora (Spec 014 R3, tarea 9): geometrÃ­a por layout en la carga y el duelo, grupos de la
-- corona y marca de la rÃ¡faga. Sin ventana: solo cÃ¡lculo (src/ui/gatling.lua y las geometrÃ­as de las vistas).
local t = require("tests.t")
local Weapons = require("src.data.weapons")
local Gatling = require("src.ui.gatling")
local LoadView = require("src.ui.load_view")
local DuelView = require("src.ui.duel_view")
local Cylinder = require("src.rules.cylinder")
local Run = require("src.rules.run")
local S = {}

local function near_all(actual, expected, msg)
    t.eq(#actual, #expected, msg .. ": cuÃ¡ntas")
    for i, e in ipairs(expected) do
        t.near(actual[i][1], e[1], 0.001, msg .. " x" .. i)
        t.near(actual[i][2], e[2], 0.001, msg .. " y" .. i)
    end
end

-- Posiciones de siempre (medidas antes de aÃ±adir el layout "gatling"): el revÃ³lver, la recortada y la
-- carabina no se mueven ni un pÃ­xel.
function S.test_con_el_revolver_la_geometria_no_cambia()
    local g = LoadView.geo(Weapons.revolver)
    t.eq(g.kind, "sprite"); t.eq(g.scale, 3); t.eq(g.r, 29)
    near_all(g.centers, { { 161.5, 121.5 }, { 224.5, 157.5 }, { 224.5, 229.5 }, { 161.5, 265.5 }, { 98.5, 229.5 }, { 98.5, 157.5 } }, "carga revÃ³lver")
    local nums = {}
    for i = 1, g.n do nums[i] = { g.num[i].x, g.num[i].y } end
    near_all(nums, { { 161, 62 }, { 271.25, 125 }, { 271.25, 251 }, { 161, 314 }, { 50.75, 251 }, { 50.75, 125 } }, "nÃºmeros revÃ³lver")
    local d = DuelView.drum_geo(Weapons.revolver)
    t.eq(d.kind, "drum6")
    local D, pos = DuelView.L.player.drum, {}
    for i = 1, 6 do pos[i] = { DuelView.chamber_center(D, i, 1, 6, d) } end
    near_all(pos, { { 81, 115 }, { 115, 135 }, { 115, 175 }, { 81, 195 }, { 47, 175 }, { 47, 135 } }, "duelo revÃ³lver rot 1")
    pos = {}
    for i = 1, 6 do pos[i] = { DuelView.chamber_center(D, i, 2.5, 6, d) } end
    near_all(pos, { { 41, 155 }, { 61, 120.359 }, { 101, 120.359 }, { 121, 155 }, { 101, 189.641 }, { 61, 189.641 } }, "duelo revÃ³lver rot 2,5")
    -- las filas tampoco
    local sg = LoadView.geo(Weapons.shotgun)
    t.eq(sg.kind, "row"); near_all(sg.centers, { { 120, 168 }, { 200, 168 } }, "carga recortada")
    local cg = LoadView.geo(Weapons.carbine)
    t.eq(cg.kind, "row"); t.eq(cg.centers[8][1], 269)
    t.eq(DuelView.drum_geo(Weapons.shotgun).kind, "hrow")
    local c = DuelView.drum_geo(Weapons.carbine)
    t.eq(c.kind, "col")
    -- 231 (antes 256): la columna se compactó para acabar antes de los botones (2026-12-21).
    t.eq(select(2, DuelView.chamber_center(D, 8, 1, 8, c)), 231)
end

function S.test_el_layout_manda_y_no_la_capacidad()
    t.eq(Weapons.gatling.layout, "gatling")
    t.eq(Weapons.gatling.capacity, 9)
    t.eq(LoadView.geo(Weapons.gatling).kind, "gatling")
    t.eq(DuelView.drum_geo(Weapons.gatling).kind, "gatling")
    -- un arma circular de 9 con layout "circle" sigue con el disco; la de 6 es el revÃ³lver
    local circle9 = { capacity = 9, layout = "circle", shots_per_fire = 3 }
    t.eq(LoadView.geo(circle9).kind, "disk")
    t.eq(DuelView.drum_geo(circle9).kind, "disk")
    -- y una corona de otra capacidad tambiÃ©n (el dibujo no mira la capacidad)
    local g6 = { capacity = 6, layout = "gatling", shots_per_fire = 3 }
    t.eq(DuelView.drum_geo(g6).kind, "gatling")
    t.eq(LoadView.geo(g6).kind, "gatling")
end

local function dist(a, b)
    return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end

-- 9 recÃ¡maras en 3 grupos de 3: dentro de un grupo van mÃ¡s juntas que entre grupos.
function S.test_la_corona_tiene_9_recamaras_en_3_grupos()
    t.eq(Gatling.groups(9, 3), 3)
    t.eq(Gatling.groups(9, 1), nil)
    t.eq(Gatling.groups(8, 3), nil)
    local geos = {
        carga = LoadView.geo(Weapons.gatling).centers,
        duelo = nil,
    }
    local D, dg, c = DuelView.L.player.drum, DuelView.drum_geo(Weapons.gatling), {}
    for i = 1, 9 do c[i] = { DuelView.chamber_center(D, i, 1, 9, dg) } end
    geos.duelo = c
    for name, centers in pairs(geos) do
        t.eq(#centers, 9, name)
        local inside, between = {}, {}
        for i = 1, 9 do
            local d = dist(centers[i], centers[i % 9 + 1])
            if i % 3 == 0 then between[#between + 1] = d else inside[#inside + 1] = d end
        end
        t.eq(#inside, 6, name); t.eq(#between, 3, name)
        for _, di in ipairs(inside) do
            t.near(di, inside[1], 0.001, name .. ": mismas distancias dentro de un grupo")
            for _, db in ipairs(between) do
                t.truthy(db > di + 6, name .. ": el hueco entre grupos es visible (" .. db .. " frente a " .. di .. ")")
            end
        end
        -- ninguna recÃ¡mara pisa a otra
        for i = 1, 9 do
            for j = i + 1, 9 do t.truthy(dist(centers[i], centers[j]) >= 26, name .. ": " .. i .. " y " .. j) end
        end
    end
    -- el centro de cada recÃ¡mara de la carga acierta en su recÃ¡mara
    local lg = LoadView.geo(Weapons.gatling)
    for i = 1, 9 do
        local x, y = LoadView.chamber_center(i, lg)
        t.eq(LoadView.slot_at(x, y, lg), i)
    end
end

-- La marca cubre las 3 recÃ¡maras de index_ahead(0..2) (y solo esas), desde cualquier puntero.
function S.test_la_marca_de_la_rafaga_cubre_index_ahead_0_a_2()
    for pointer = 1, 9 do
        local cyl = Cylinder.new({ "plomo", "plomo", "plomo", "plomo", "plomo" }, 9, true)
        cyl.pointer = pointer
        local burst = Gatling.burst(cyl, 3)
        t.eq(#burst, 3)
        for k = 0, 2 do t.eq(burst[k + 1], cyl:index_ahead(k), "puntero " .. pointer .. ", index_ahead(" .. k .. ")") end
        -- con el tambor parado en el puntero, y con Ã©l a medias de un giro
        for _, rot in ipairs({ pointer, pointer + 0.5 }) do
            local a0, a1 = Gatling.burst_arc(burst, rot, 9, 3)
            t.truthy(a1 >= a0 and a1 - a0 < math.pi, "arco hacia delante")
            for slot = 1, 9 do
                local a = Gatling.slot_angle(slot, rot, 9, 3)
                local inside = false
                for _, off in ipairs({ -2 * math.pi, 0, 2 * math.pi }) do
                    if a + off >= a0 - 1e-9 and a + off <= a1 + 1e-9 then inside = true end
                end
                local want = false
                for _, b in ipairs(burst) do if b == slot then want = true end end
                t.eq(inside, want, "puntero " .. pointer .. " rot " .. rot .. ": recÃ¡mara " .. slot)
            end
        end
    end
    -- con las reglas de verdad: tambor de la Trilladora reciÃ©n cargado
    local run = Run.new("chico", "gatling", 3)
    require("src.rules.bot").load_and_spin(run)
    local cyl = run.duel.player.cylinder
    local burst = Gatling.burst(cyl, run.duel.player_weapon.shots_per_fire)
    t.eq(#burst, 3)
    for k = 0, 2 do t.eq(burst[k + 1], cyl:index_ahead(k)) end
end

-- La recÃ¡mara del puntero queda arriba y los grupos son de recÃ¡maras fijas (1-3, 4-6, 7-9).
function S.test_el_tambor_gira_entero()
    for rot = 1, 9 do
        t.near(Gatling.slot_angle(rot, rot, 9, 3), 0, 1e-9, "la recÃ¡mara " .. rot .. " arriba")
    end
    -- con el puntero en 4, la 5 sigue a un paso de la 4 (mismo grupo) y la 7 queda al otro lado de la ranura
    t.near(Gatling.slot_angle(5, 4, 9, 3), Gatling.STEP, 1e-9)
    t.near(Gatling.slot_angle(6, 4, 9, 3), 2 * Gatling.STEP, 1e-9)
    t.truthy(Gatling.slot_angle(7, 4, 9, 3) - Gatling.slot_angle(6, 4, 9, 3) > Gatling.STEP * 1.2)
    -- un giro de una rÃ¡faga (de 1 a 4) mueve 120 grados
    t.near(Gatling.slot_angle(4, 1, 9, 3), 2 * math.pi / 3, 1e-9)
    -- 3 ranuras, una entre cada grupo
    local gaps = Gatling.gaps(1, 9, 3)
    t.eq(#gaps, 3)
    for g = 1, 3 do
        t.truthy(gaps[g] > Gatling.slot_angle(g * 3, 1, 9, 3) or g == 3 and gaps[g] > Gatling.slot_angle(9, 1, 9, 3))
    end
    -- cada ranura queda entre la Ãºltima recÃ¡mara de un grupo y la primera del siguiente
    t.truthy(gaps[1] > Gatling.slot_angle(3, 1, 9, 3) and gaps[1] < Gatling.slot_angle(4, 1, 9, 3))
    t.truthy(gaps[2] > Gatling.slot_angle(6, 1, 9, 3) and gaps[2] < Gatling.slot_angle(7, 1, 9, 3))
    t.truthy(gaps[3] > Gatling.slot_angle(9, 1, 9, 3))
end

function S.test_en_el_duelo_la_del_puntero_queda_arriba()
    local D, g = DuelView.L.player.drum, DuelView.drum_geo(Weapons.gatling)
    for rot = 1, 9 do
        local x, y = DuelView.chamber_center(D, rot, rot, 9, g)
        t.near(x, D.x + 63, 0.001, "x de la recÃ¡mara " .. rot)
        t.near(y, D.y + 63 - g.R, 0.001, "y de la recÃ¡mara " .. rot)
    end
end

function S.test_los_arcos_son_puntos_sobre_el_radio()
    local pts = Gatling.arc_points(100, 100, 50, 0, math.pi / 2)
    t.truthy(#pts >= 6 and #pts % 2 == 0)
    for i = 1, #pts, 2 do
        t.near(math.sqrt((pts[i] - 100) ^ 2 + (pts[i + 1] - 100) ^ 2), 50, 1e-6)
    end
    t.near(pts[1], 100, 1e-9); t.near(pts[2], 50, 1e-9) -- arriba
end

-- SelecciÃ³n (R3): la ficha de cada arma dibuja su tambor con el mismo layout. RevÃ³lver: 6 en cÃ­rculo
-- igual repartido; Trilladora: 9 en 3 grupos de 3 con huecos; fila: en lÃ­nea.
function S.test_la_ficha_de_la_seleccion_usa_el_layout()
    local Select = require("src.ui.select")
    local sel = setmetatable({ best = { chico = 10 } }, { __index = Select })
    local tiles = {}
    for _, w in ipairs(sel:tiles()) do tiles[w.id] = w end
    local rev = Select.tile_icon(tiles.revolver, Weapons.revolver)
    t.eq(#rev, 6)
    for i = 1, 6 do t.near(dist(rev[i], rev[i % 6 + 1]), dist(rev[1], rev[2]), 0.001, "revÃ³lver: reparto igual") end
    local gat = Select.tile_icon(tiles.gatling, Weapons.gatling)
    t.eq(#gat, 9)
    local inside, between = {}, {}
    for i = 1, 9 do
        local d = dist(gat[i], gat[i % 9 + 1])
        if i % 3 == 0 then between[#between + 1] = d else inside[#inside + 1] = d end
    end
    t.eq(#inside, 6); t.eq(#between, 3)
    for _, di in ipairs(inside) do
        t.near(di, inside[1], 0.001, "Trilladora: iguales dentro de un grupo")
        for _, db in ipairs(between) do t.truthy(db > di * 1.4, "Trilladora: hueco entre grupos") end
    end
    -- dentro de la ficha y sin pisarse
    for i = 1, 9 do
        t.truthy(gat[i][1] >= tiles.gatling.x and gat[i][1] <= tiles.gatling.x + tiles.gatling.w, "x dentro")
        t.truthy(gat[i][2] >= tiles.gatling.y and gat[i][2] <= tiles.gatling.y + tiles.gatling.h, "y dentro")
        for j = i + 1, 9 do t.truthy(dist(gat[i], gat[j]) >= 3, "sin solapar " .. i .. " y " .. j) end
    end
    -- el dibujo cambia con el layout: mismos 9 con "circle" quedarÃ­an repartidos igual
    local ring = Gatling.icon_points("circle", 9, 3, 0, 0, Select.ICON.r)
    t.truthy(math.abs(dist(ring[1], ring[2]) - dist(ring[3], ring[4])) < 0.001 and
        math.abs(dist(gat[3], gat[4]) - dist(gat[1], gat[2])) > 1, "circle y gatling se distinguen")
    local row = Select.tile_icon(tiles.carbine, Weapons.carbine)
    t.eq(#row, 8)
    for i = 1, 8 do t.near(row[i][2], row[1][2], 1e-9, "fila: misma altura") end
end
return S