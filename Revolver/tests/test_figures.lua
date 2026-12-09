-- Pistoleros por capas (Spec 006, tarea 2). Solo la parte pura de figure.lua.
local Sprites = require("src.ui.sprites")
local t = require("tests.t")
local Figures = require("src.data.figures")
local Figure = require("src.ui.figure")
local Palette = require("src.data.palette")
local S = {}
local function raises(fn) t.truthy(not pcall(fn), "se esperaba un error") end
local function falsy(v, msg) t.truthy(not v, msg) end

local function frames(pose) return #Figures.poses[pose].frames end

local function count(g)
    local n = 0
    for y = 1, g.h do for _ in pairs(g.rows[y]) do n = n + 1 end end
    return n
end

function S.test_every_figure_pose_and_frame_composes_at_base_size()
    for id in pairs(Figures.figures) do
        for pose in pairs(Figures.poses) do
            for f = 1, frames(pose) do
                local g = Figure.compose(id, pose, f)
                t.eq(g.w, Figures.W); t.eq(g.h, Figures.H)
                t.truthy(count(g) > 300, id .. " " .. pose .. " " .. f .. " casi vacío")
            end
        end
    end
end

function S.test_chico_has_one_piece_per_layer()
    local def = Figures.figures.chico
    for _, layer in ipairs(Figures.LAYERS) do
        t.truthy(Figures.catalog[layer][def[layer]], "falta " .. layer)
    end
end

-- Cualquier pieza de cada capa encaja con cualquier otra (R1.2).
function S.test_any_combination_of_pieces_composes()
    local function ids(tbl) local r = {} for k in pairs(tbl) do r[#r + 1] = k end return r end
    local n = 0
    for _, b in ipairs(ids(Figures.bodies)) do
        for _, o in ipairs(ids(Figures.outfits)) do
            for _, f in ipairs(ids(Figures.faces)) do
                for _, h in ipairs(ids(Figures.hats)) do
                    for _, w in ipairs(ids(Figures.weapons)) do
                        local def = { body = b, outfit = o, face = f, hat = h, weapon = w }
                        for pose in pairs(Figures.poses) do
                            for fr = 1, frames(pose) do Figure.compose(def, pose, fr); n = n + 1 end
                        end
                    end
                end
            end
        end
    end
    t.truthy(n > 0)
end

function S.test_layers_draw_in_fixed_order()
    -- La cara va encima del cuerpo: el ojo (tinta) tapa la piel de la cabeza.
    local g = Figure.compose("chico", "idle", 1)
    t.eq(g.rows[18][19], Palette.tinta)
    -- Sin sombrero, ahí no hay nada (la cabeza empieza más abajo).
    local def = { body = "base", outfit = "chico", face = "chico", hat = nil, weapon = "revolver" }
    raises(function() Figure.compose(def, "idle", 1) end)
end

function S.test_poses_use_their_arm()
    local idle = Figure.compose("chico", "idle", 1)
    local fire = Figure.compose("chico", "fire", 1)
    -- El cañón extendido (x 38, y 29) solo existe al disparar.
    t.eq(idle.rows[29][38], nil)
    t.truthy(fire.rows[29][38])
    t.truthy(fire.flash); falsy(idle.flash)
    t.eq(fire.muzzle[1], Figures.muzzle.aim[1])
end

function S.test_breathing_moves_head_one_pixel()
    local a = Figure.compose("chico", "idle", 1)
    local b = Figure.compose("chico", "idle", 2)
    -- La fila superior del sombrero baja un píxel.
    t.truthy(a.rows[1][20]); t.eq(b.rows[1][20], nil); t.truthy(b.rows[2][20])
    -- Las botas no se mueven.
    t.eq(a.rows[56][14], b.rows[56][14])
end

function S.test_recoil_moves_arm_and_muzzle()
    local g = Figure.compose("chico", "fire", 2)
    t.eq(g.muzzle[1], Figures.muzzle.aim[1] - 1)
    t.eq(g.muzzle[2], Figures.muzzle.aim[2] - 1)
    falsy(g.flash)
end

function S.test_frame_at_loops_idle_and_clamps_fire()
    local idle = Figures.poses.idle.frames
    t.eq(Figure.frame_at("idle", 0), 1)
    t.eq(Figure.frame_at("idle", idle[1].dur + 0.01), 2)
    t.eq(Figure.frame_at("idle", Figure.duration("idle") + 0.01), 1)
    t.eq(Figure.frame_at("fire", 0), 1)
    t.eq(Figure.frame_at("fire", 100), frames("fire"))
end

function S.test_bad_data_is_rejected()
    raises(function() Figure.compose("nadie", "idle", 1) end)
    raises(function() Figure.compose("chico", "bailar", 1) end)
    raises(function() Figure.compose("chico", "idle", 99) end)
    local def = { body = "base", outfit = "chico", face = "chico", hat = "chico", weapon = "revolver" }
    Figures.hats._fuera = { colors = {}, parts = { { x = 38, y = 0, group = "head", rows = { "kkk" } } } }
    Figures.hats._color = { colors = {}, parts = { { x = 0, y = 0, group = "head", rows = { "z" } } } }
    local ok1 = pcall(Figure.compose, { body = "base", outfit = "chico", face = "chico", hat = "_fuera", weapon = "revolver" }, "idle", 1)
    local ok2 = pcall(Figure.compose, { body = "base", outfit = "chico", face = "chico", hat = "_color", weapon = "revolver" }, "idle", 1)
    Figures.hats._fuera, Figures.hats._color = nil, nil
    falsy(ok1); falsy(ok2)
    Figure.compose(def, "idle", 1)
end

-- Píxeles distintos entre dos rejillas en la zona de la cara (x 15-30, y 14-25).
local function face_diff(a, b)
    local n = 0
    for y = 14, 25 do for x = 15, 30 do if a.rows[y][x] ~= b.rows[y][x] then n = n + 1 end end end
    return n
end

-- Cada pose pone su gesto: ceño quieto, dientes al disparar, ojos cerrados y boca abierta al recibir.
function S.test_each_pose_has_its_own_face()
    local idle = Figure.compose("chico", "idle", 1)
    local fire = Figure.compose("chico", "fire", 1)
    local hit = Figure.compose("chico", "hit", 2)
    t.eq(idle.face, "neutral"); t.eq(fire.face, "fire"); t.eq(hit.face, "hit")
    t.eq(fire.rows[23][24], Palette.papel_claro, "dientes")
    t.eq(hit.rows[23][24], Palette.tinta_suave, "boca abierta")
    t.eq(idle.rows[23][24], Palette.tinta, "boca cerrada")
    t.truthy(face_diff(idle, fire) > 5); t.truthy(face_diff(idle, hit) > 5)
    t.truthy(face_diff(fire, hit) > 5)
end

function S.test_hit_pose_flashes_leans_back_and_recovers()
    local f1 = Figure.compose("chico", "hit", 1)
    local f3 = Figure.compose("chico", "hit", 3)
    t.truthy(f1.hurt); falsy(f3.hurt)
    t.eq(f3.face, "neutral")
    -- La copa del sombrero (y 1, desde x 14) se echa atrás 2 píxeles; las botas no se mueven.
    t.truthy(f1.rows[1][12]); t.eq(f3.rows[1][12], nil)
    t.eq(f1.rows[56][14], f3.rows[56][14])
    falsy(f1.flash)
end

-- En el duelo el pistolero es al menos tan alto como el tambor (dibujado x2).
function S.test_duel_figure_at_least_as_tall_as_drum()
    t.truthy(Figures.H * Figures.DUEL_SCALE >= Sprites.DRUM.size * 2)
end

return S
