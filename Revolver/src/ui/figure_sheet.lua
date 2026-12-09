-- Hoja de prueba de los pistoleros (modo --figures, Spec 006, tareas 2 y 3). Lienzo de 640x360.
-- Páginas (Espacio o flechas para cambiar; con --keys space se captura la siguiente):
--   1 todos: personajes mirando a la derecha y rivales volteados, x2, y fila x1 celebrando
--   2 poses: las seis poses de los once a x1
--   3 poses x2: El Chico y El Coronel en las seis poses
--   4 El Chico: fotogramas, caras x3 y maqueta del duelo (tarea 2)
local Palette = require("src.data.palette")
local Figures = require("src.data.figures")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Figure = require("src.ui.figure")
local Sprites = require("src.ui.sprites")
local Fonts = require("src.ui.fonts")

local M = {}
local t = 0
local page = 1
local PAGES = 4

-- Personajes a la izquierda del duelo (mirando a la derecha); rivales volteados.
local HEROES = Characters.order
local BOSSES = Rivals.bosses.order
local RIVALS = {}
for _, id in ipairs(Rivals.order) do
    local boss = false
    for _, b in ipairs(BOSSES) do if b == id then boss = true end end
    if not boss then RIVALS[#RIVALS + 1] = id end
end
local IS_HERO = {}
for _, id in ipairs(HEROES) do IS_HERO[id] = true end
local ALL = {}
for _, id in ipairs(HEROES) do ALL[#ALL + 1] = id end
for _, id in ipairs(RIVALS) do ALL[#ALL + 1] = id end
for _, id in ipairs(BOSSES) do ALL[#ALL + 1] = id end

-- Pose y fotograma clave de cada pose para las hojas fijas.
local POSES = {
    { "idle", 1, "QUIETO" }, { "fire", 1, "DISPARA" }, { "hit", 1, "DAÑO" },
    { "reload", 2, "RECARGA" }, { "dead", 3, "MUERE" }, { "win", 1, "GANA" },
}

local function color(name)
    local c = Palette[name]
    love.graphics.setColor(c[1], c[2], c[3], 1)
end

local function name_of(id)
    local d = Characters[id] or Rivals[id]
    return d and d.name or id
end

-- Tiempo dentro de la pose que cae en el fotograma i.
local function time_of(pose, i)
    local s = 0
    for k = 1, i - 1 do s = s + Figures.poses[pose].frames[k].dur end
    return s + 0.001
end

local function label(text, x, y, c)
    love.graphics.setFont(Fonts.get("small"))
    color(c or "tinta")
    love.graphics.print(text, x, y)
end

local function centered(text, x, y, w, c)
    love.graphics.setFont(Fonts.get("small"))
    color(c or "tinta")
    love.graphics.printf(text, x, y, w, "center")
end

local function header(title)
    color("madera_osc")
    love.graphics.rectangle("fill", 0, 0, 640, 360)
    color("papel")
    love.graphics.rectangle("fill", 4, 4, 632, 352)
    label(title, 10, 7, "sello")
    label("Pág. " .. page .. "/" .. PAGES .. "  Espacio: siguiente", 456, 7, "tinta_suave")
end

local function draw_fig(id, pose, time, x, y, s)
    Figure.draw(id, pose, time, x, y, s, not IS_HERO[id])
end

-- Página 1: todos juntos.
local function page_all()
    header("TODOS x2 (abajo x1 celebrando)")
    local row1 = {}
    for _, id in ipairs(HEROES) do row1[#row1 + 1] = id end
    for _, id in ipairs(BOSSES) do row1[#row1 + 1] = id end
    for i, id in ipairs(row1) do
        local x = 12 + (i - 1) * 104
        draw_fig(id, "idle", t, x, 22, 2)
        centered(name_of(id):upper() .. (IS_HERO[id] and "" or " (JEFE)"), x - 12, 136, 104)
    end
    for i, id in ipairs(RIVALS) do
        local x = 12 + (i - 1) * 104
        draw_fig(id, "idle", t + i * 0.3, x, 150, 2)
        centered(name_of(id):upper(), x - 12, 264, 104)
    end
    for i, id in ipairs(ALL) do
        draw_fig(id, "win", t + i * 0.15, 16 + (i - 1) * 56, 286, 1)
    end
end

-- Página 2: las seis poses de los once a x1.
local function page_poses()
    header("POSES x1: QUIETO / DISPARA / DAÑO / RECARGA / MUERE / GANA")
    for r, p in ipairs(POSES) do
        local y = 20 + (r - 1) * 56
        label(p[3], 8, y + 24)
        for i, id in ipairs(ALL) do
            draw_fig(id, p[1], time_of(p[1], p[2]), 58 + (i - 1) * 52, y, 1)
        end
    end
end

-- Página 3: dos pistoleros en las seis poses a x2.
local function page_poses_x2()
    header("POSES x2: EL CHICO Y EL CORONEL (VOLTEADO)")
    for r, id in ipairs({ "chico", "coronel" }) do
        local y = 26 + (r - 1) * 166
        for i, p in ipairs(POSES) do
            local x = 20 + (i - 1) * 104
            draw_fig(id, p[1], time_of(p[1], p[2]), x, y, 2)
            centered(p[3], x - 12, y + 118, 104)
        end
    end
end

-- Página 4 (tarea 2): El Chico a x1 y x2, caras x3 y maqueta del duelo.
local function drum(dx, dy, s)
    Sprites.draw("drum", dx, dy, s)
    local c = (Sprites.DRUM.size - 1) / 2
    local load = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" }
    for i = 1, 6 do
        local ox, oy = Sprites.chamber_offset(i)
        Sprites.draw("chamber_" .. load[i], dx + (c + ox - 9) * s, dy + (c + oy - 9) * s, s)
    end
    Sprites.draw("pointer", dx + (c - 5) * s, dy - 8 * s, s)
end

-- Cara recortada (x 6-33, y 9-30 de la silueta) a escala s.
local function face(pose, frame, x, y, s)
    love.graphics.setScissor(x, y, 28 * s, 22 * s)
    color("papel_claro")
    love.graphics.rectangle("fill", x, y, 28 * s, 22 * s)
    Figure.draw("chico", pose, time_of(pose, frame), x - 5 * s, y - 8 * s, s)
    love.graphics.setScissor()
end

-- Ciclo de la maqueta: quieto, disparar, quieto, daño.
local function cycle(time)
    local c = time % 4
    if c < 1.2 then return "idle", c end
    if c < 2 then return "fire", c - 1.2 end
    if c < 3.2 then return "idle", c - 2 end
    return "hit", c - 3.2
end

local function page_chico()
    color("madera_osc")
    love.graphics.rectangle("fill", 0, 0, 640, 360)
    color("papel")
    love.graphics.rectangle("fill", 8, 8, 328, 344)
    love.graphics.setFont(Fonts.get("name"))
    color("sello")
    love.graphics.print("EL CHICO", 16, 12)

    label("x1: quieto / disparar 1-3 / daño 1-3", 16, 30)
    local x1 = { { "idle", 1 }, { "fire", 1 }, { "fire", 2 }, { "fire", 3 },
        { "hit", 1 }, { "hit", 2 }, { "hit", 3 } }
    for i, p in ipairs(x1) do
        Figure.draw("chico", p[1], time_of(p[1], p[2]), 12 + (i - 1) * 45, 42, 1)
    end

    label("x2: quieto / disparar / daño", 16, 104)
    Figure.draw("chico", "idle", time_of("idle", 1), 12, 116, 2)
    Figure.draw("chico", "fire", time_of("fire", 1), 108, 116, 2)
    Figure.draw("chico", "hit", time_of("hit", 1), 204, 116, 2)

    label("Caras x3: ceño / disparar / daño", 16, 234)
    face("idle", 1, 12, 248, 3)
    face("fire", 1, 108, 248, 3)
    face("hit", 2, 204, 248, 3)

    label("Duelo: pistolero x3 junto al tambor x2", 348, 12, "papel")
    local h = Figures.H * Figures.DUEL_SCALE
    label("alto " .. h .. " frente a " .. Sprites.DRUM.size * 2, 348, 26, "papel")
    drum(470, 110, 2)
    local pose, pt = cycle(t)
    Figure.draw("chico", pose, pt, 344, 110 + Sprites.DRUM.size * 2 - h, Figures.DUEL_SCALE)
end

local DRAW = { page_all, page_poses, page_poses_x2, page_chico }

function M.update(dt) t = t + dt end

function M.keypressed(key)
    if key == "space" or key == "right" then page = page % PAGES + 1 end
    if key == "left" then page = (page - 2) % PAGES + 1 end
    local n = tonumber(key)
    if n and DRAW[n] then page = n end
end

function M.draw()
    DRAW[page]()
    color("blanco")
end

return M
