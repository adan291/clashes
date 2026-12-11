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

function S.test_every_figure_has_one_piece_per_layer()
    for id, def in pairs(Figures.figures) do
        for _, layer in ipairs(Figures.LAYERS) do
            t.truthy(Figures.catalog[layer][def[layer]], id .. ": falta " .. layer)
        end
    end
end

-- Spec 006, tarea 3: los 4 personajes y todos los rivales y jefes tienen pistolero.
function S.test_every_character_and_rival_has_a_figure()
    local Characters = require("src.data.characters")
    local Rivals = require("src.data.rivals")
    for _, id in ipairs(Characters.order) do t.truthy(Figures.figures[id], "personaje " .. id) end
    for _, id in ipairs(Rivals.order) do t.truthy(Figures.figures[id], "rival " .. id) end
end

local function ids(tbl) local r = {} for k in pairs(tbl) do r[#r + 1] = k end table.sort(r) return r end

-- Cualquier pieza de cada capa encaja con cualquier otra (R1.2): cada pieza, puesta en El Chico,
-- compone en todas las poses y fotogramas (las poses mueven grupos, no piezas); y todas las
-- combinaciones de ropa, cara y sombrero componen al tamaño base.
function S.test_any_combination_of_pieces_composes()
    local n = 0
    for _, layer in ipairs(Figures.LAYERS) do
        for _, id in ipairs(ids(Figures.catalog[layer])) do
            local def = {}
            for k, v in pairs(Figures.figures.chico) do def[k] = v end
            def[layer] = id
            for pose in pairs(Figures.poses) do
                for fr = 1, frames(pose) do
                    local g = Figure.compose(def, pose, fr)
                    t.eq(g.w, Figures.W); t.eq(g.h, Figures.H)
                    n = n + 1
                end
            end
        end
    end
    for _, o in ipairs(ids(Figures.outfits)) do
        for _, f in ipairs(ids(Figures.faces)) do
            for _, h in ipairs(ids(Figures.hats)) do
                local def = { body = "base", outfit = o, face = f, hat = h, weapon = "revolver" }
                local g = Figure.compose(def, "dead", 2)
                t.eq(g.w, Figures.W); t.eq(g.h, Figures.H)
                n = n + 1
            end
        end
    end
    t.truthy(n > 1000)
end

-- Las filas de cada parte tienen el mismo ancho (si no, la pieza sale torcida).
function S.test_rows_of_each_part_have_the_same_width()
    local bad = {}
    for _, layer in ipairs(Figures.LAYERS) do
        for id, item in pairs(Figures.catalog[layer]) do
            for i, part in ipairs(item.parts) do
                for r, row in ipairs(part.rows) do
                    if #row ~= #part.rows[1] then
                        bad[#bad + 1] = layer .. " " .. id .. " parte " .. i .. " fila " .. r
                            .. " (" .. #row .. " de " .. #part.rows[1] .. ")"
                    end
                end
            end
        end
    end
    t.eq(#bad, 0, table.concat(bad, "; "))
end

-- Cada pistolero se distingue de los demás: al menos 150 píxeles distintos quieto.
function S.test_figures_look_different_from_each_other()
    local Rivals = require("src.data.rivals")
    local list = {}
    for _, id in ipairs(ids(Figures.figures)) do if not Rivals[id] then list[#list + 1] = id end end
    local grids = {}
    for _, id in ipairs(list) do grids[id] = Figure.compose(id, "idle", 1) end
    for i = 1, #list do
        for j = i + 1, #list do
            local a, b, n = grids[list[i]], grids[list[j]], 0
            for y = 1, Figures.H do
                for x = 1, Figures.W do if a.rows[y][x] ~= b.rows[y][x] then n = n + 1 end end
            end
            t.truthy(n >= 150, list[i] .. " y " .. list[j] .. " se parecen (" .. n .. ")")
        end
    end
end

-- R1.3: las seis poses, de 2 a 4 fotogramas.
function S.test_all_poses_with_two_to_four_frames()
    for _, p in ipairs({ "idle", "fire", "hit", "reload", "dead", "win" }) do
        t.truthy(Figures.poses[p], "falta la pose " .. p)
        t.truthy(frames(p) >= 2 and frames(p) <= 4, p .. ": " .. frames(p) .. " fotogramas")
    end
end

-- Recargar sube el revólver ante el pecho; celebrar lo levanta al cielo con sonrisa.
function S.test_reload_and_win_use_their_arm()
    local idle = Figure.compose("tahur", "idle", 1)
    local reload = Figure.compose("tahur", "reload", 1)
    local win = Figure.compose("tahur", "win", 1)
    -- Cañón arriba ante el pecho (x 34, y 25) y en alto (x 33, y 12).
    t.eq(idle.rows[25][34], nil); t.truthy(reload.rows[25][34])
    t.eq(idle.rows[12][33], nil); t.truthy(win.rows[12][33])
    t.eq(win.face, "win"); t.eq(reload.face, "neutral")
    t.eq(win.rows[23][24], Palette.papel_claro, "sonrisa con dientes")
    t.truthy(Figures.poses.win.loop); falsy(Figures.poses.reload.loop)
end

-- Morir: golpe con destello, se dobla y queda tumbado (girado -90) con los ojos en X.
function S.test_dead_pose_falls_and_stays()
    local n = frames("dead")
    local f1, last = Figure.compose("viuda", "dead", 1), Figure.compose("viuda", "dead", n)
    t.truthy(f1.hurt); t.eq(f1.rot, nil)
    t.eq(last.rot, -90); t.eq(last.face, "dead")
    falsy(Figures.poses.dead.loop)
    t.eq(Figure.frame_at("dead", 100), n)
end

-- El arma tiene un punto de enganche en la mano de cada brazo que usan las poses (para R3).
function S.test_grip_point_for_every_arm()
    for name, pose in pairs(Figures.poses) do
        local gp = Figures.grip[pose.arm]
        t.truthy(gp, name .. ": sin enganche para " .. pose.arm)
        local g = Figure.compose("chico", name, 1)
        t.truthy(g.rows[gp[2]][gp[1]], name .. ": enganche fuera de la mano")
    end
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

-- En el duelo el pistolero y el tambor van a la misma escala (D-062), x2 desde D-075; el
-- pistolero no pasa de 1,5 veces el tambor, para que no le quite sitio.
function S.test_duel_figure_and_drum_same_scale()
    t.eq(Figures.DUEL_SCALE, 2)
    t.truthy(Figures.H <= Sprites.DRUM_S.size * 1.5)
    local DuelView = require("src.ui.duel_view")
    t.eq(DuelView.DRUM_SIZE, Sprites.DRUM_S.size * Figures.DUEL_SCALE)
    local g = Sprites.grids()
    t.eq(#g.drum_s.rows, Sprites.DRUM_S.size)
    t.eq(#g.schamber_plomo.rows, Sprites.DRUM_S.chamber)
    t.eq(#g.drum.rows, Sprites.DRUM.size, "el tambor grande de la carga no cambia")
end

-- Recámaras del tambor pequeño dentro del tambor y sin pisarse.
function S.test_small_drum_chambers_fit()
    local D = Sprites.DRUM_S
    local half = (D.chamber - 1) / 2
    for i = 1, 6 do
        local ox, oy = Sprites.chamber_offset(i, D)
        t.truthy(math.sqrt(ox * ox + oy * oy) + half + 1 <= D.radius, "recámara " .. i .. " dentro")
        local nx, ny = Sprites.chamber_offset(i % 6 + 1, D)
        t.truthy(math.sqrt((ox - nx) ^ 2 + (oy - ny) ^ 2) >= D.chamber, "recámaras " .. i .. " separadas")
    end
end

return S
