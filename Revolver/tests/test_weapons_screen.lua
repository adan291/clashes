-- Armas en pantalla (Spec 006 R3.3, R3.6): selección con bloqueo, geometría de los tambores en la
-- carga y el duelo, y arma en la mano de los pistoleros. Sin ventana: solo lógica y composición.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local Select = require("src.ui.select")
local LoadView = require("src.ui.load_view")
local DuelView = require("src.ui.duel_view")
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Weapons = require("src.data.weapons")
local Run = require("src.rules.run")
local S = {}

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

function S.test_armas_bloqueadas_segun_la_mejor_racha_de_cualquier_personaje()
    t.eq(Select.top_streak({}), 0)
    t.eq(Select.top_streak({ chico = 2, viuda = 7 }), 7)
    t.truthy(Select.is_unlocked("revolver", {}))
    t.eq(Select.is_unlocked("shotgun", { chico = 2 }), false)
    t.truthy(Select.is_unlocked("shotgun", { chico = 3 }))
    t.eq(Select.is_unlocked("carbine", { chico = 5 }), false)
    t.truthy(Select.is_unlocked("gatling", { tahur = 10 }))
    t.truthy(Select.lock_text("carbine", { chico = 1 }):find("6", 1, true))
end

function S.test_seleccion_de_arma_con_tecla_y_clic_y_bloqueo()
    Select:enter(4)
    Select.best = { chico = 6 }
    local tiles = Select:tiles()
    t.eq(#tiles, 4)
    t.eq(tiles[1].locked, false)
    t.eq(tiles[3].locked, false)
    t.eq(tiles[4].locked, true)
    t.eq(Select.weapon, "revolver")
    -- una bloqueada no se elige y avisa
    Select:keypressed("r")
    t.eq(Select.weapon, "revolver")
    t.truthy(Select.msg ~= nil)
    -- una libre sí, por tecla y por clic (el ratón llega en coordenadas de ventana, x2)
    Select:keypressed("e")
    t.eq(Select.weapon, "carbine")
    Select:mousepressed((tiles[2].x + 5) * 2, (tiles[2].y + 5) * 2, 1)
    t.eq(Select.weapon, "shotgun")
    t.eq(Select.is_unlocked("shotgun", {}), false)
end

function S.test_la_partida_empieza_con_el_arma_elegida()
    Select:enter(9)
    Select.best = { chico = 10 }
    for _, id in ipairs(Weapons.order) do
        Select:keypressed(Select.WEAPON_KEYS[({ revolver = 1, shotgun = 2, carbine = 3, gatling = 4 })[id]])
        local go = capture(function() Select:keypressed("2") end)
        t.eq(go.args[1].weapon_id, id)
        t.eq(go.args[1].character.id, "tahur")
    end
end

function S.test_fichas_de_armas_dentro_del_lienzo_y_sin_pisar_las_tarjetas()
    Select:enter(1)
    local tiles = Select:tiles()
    local first = Select:cards()[1]
    for i, w in ipairs(tiles) do
        t.truthy(w.x >= 8 and w.x + w.w <= 628 and w.y + w.h <= first.y, "ficha " .. i)
        if tiles[i + 1] then t.truthy(w.x + w.w <= tiles[i + 1].x) end
    end
    for _, id in ipairs(Weapons.order) do
        t.truthy(Weapons[id].name and Weapons[id].pro and Weapons[id].con, "textos de " .. id)
    end
end

-- Cada arma: el centro de cada recámara acierta en su recámara, están dentro de la zona del tambor y
-- no pisan la cartuchera.
function S.test_geometria_de_la_carga_por_arma()
    for _, id in ipairs(Weapons.order) do
        local w = Weapons[id]
        local g = LoadView.geo(w)
        t.eq(g.n, w.capacity)
        for i = 1, g.n do
            local x, y = LoadView.chamber_center(i, g)
            t.eq(LoadView.slot_at(x, y, g), i, id .. ": el centro acierta en su recámara " .. i)
            t.truthy(x - g.r >= 10 and x + g.r <= LoadView.L.belt.x and y - g.r >= 60 and y + g.r <= 320,
                id .. ": recámara " .. i .. " dentro de su zona")
        end
        t.eq(LoadView.slot_at(5, 5, g), nil)
    end
end

function S.test_carga_con_cada_arma_se_edita_y_se_cierra()
    for _, id in ipairs(Weapons.order) do
        local run = Run.new("chico", id, 3)
        local v = setmetatable({}, { __index = LoadView })
        v:enter(run, 3)
        t.eq(v.slots, Weapons[id].capacity)
        t.eq(#v.load:bullets(), Weapons[id].capacity)
        -- vaciar todo y volver a meter la primera bala de la cartuchera en la última recámara
        for i = 1, v.slots do v:take(i) end
        t.truthy(v:put(v.slots, 1), id .. ": cargar la última recámara")
        t.truthy(v.load:bullets()[v.slots])
        t.truthy(v:info_texts() ~= nil)
        v:drum_tags()
    end
end

function S.test_textos_de_giro_y_recarga_segun_el_arma()
    local run = Run.new("chico", "carbine", 3)
    local v = setmetatable({}, { __index = LoadView })
    v:enter(run, 3)
    t.eq(v.hint_slots, "1-8")
    local g = Run.new("chico", "gatling", 3)
    local v2 = setmetatable({}, { __index = LoadView })
    v2:enter(g, 3)
    t.eq(v2.hint_slots, "1-9", "la trilladora tiene 9 recámaras (Spec 014): todas con tecla")
    -- con una bala elegida, Intro la deja en la recámara seleccionada (recámara 9 de la trilladora)
    v2:take(v2:in_drum()[5]) -- la bala 5 sale del tambor
    v2.sel = 1
    v2:keypressed("left") -- de la 1 a la 9
    v2:keypressed("5") -- bala 5 de la cartuchera (fuera del tambor: no está en ninguna recámara)
    t.eq(v2.pick, 5)
    v2:keypressed("return")
    t.eq(v2.pick, nil)
    t.truthy(v2.load:bullets()[9], "la bala entra en la recámara 9 con Intro")
end

function S.test_geometria_del_duelo_por_arma()
    -- La Trilladora de 9 se dibuja con su corona (Spec 014 R3, tarea 9): se elige por layout, no por capacidad.
    local expected = { revolver = "drum6", shotgun = "hrow", carbine = "col", gatling = "gatling" }
    for _, id in ipairs(Weapons.order) do
        t.eq(DuelView.drum_geo(Weapons[id]).kind, expected[id], id)
    end
end

function S.test_pistoleros_con_su_arma_real()
    local ids = DuelView.figure_ids(Run.new("chico", 1))
    t.eq(ids.player, "chico", "con el revólver el id es el de siempre")
    t.eq(ids.rival, "forastero") -- figura reutilizada por El Cobrador
    local armed = DuelView.figure_ids(Run.new("viuda", "gatling", 1))
    t.eq(armed.player.weapon, "gatling")
    t.eq(armed.rival, "forastero")
    t.eq(armed.player.hat, "viuda")
end

-- Todas las armas en todas las poses y con todos los pistoleros caben en la silueta.
function S.test_armas_en_la_mano_se_componen_en_todas_las_poses()
    for _, wid in ipairs(Weapons.order) do
        t.truthy(Figures.weapons[wid], "pieza de arma " .. wid)
        for fid in pairs(Figures.figures) do
            for pose in pairs(Figures.poses) do
                local def = Figures.armed(fid, wid)
                for fr = 1, #Figures.poses[pose].frames do
                    local g = Figure.compose(def, pose, fr)
                    t.eq(g.w, Figures.W)
                end
            end
        end
    end
end

return S
