-- Spec 016 tarea 6 (R8; D-187): la Trilladora empieza con más balas (start_extra) y su cartuchera tiene
-- más sitio (bandolier_max_mod). Las otras armas, sin cambio.
local t = require("tests.t")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Replay = require("src.rules.replay")
local Photos = require("src.photos")
local Validate = require("src.rules.validate")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Balance = require("src.data.run")
local S = {}

local G = Weapons.gatling

local function live(list)
    local n = 0
    for i = 1, #list do if list[i] then n = n + 1 end end
    return n
end

function S.test_el_dato_de_la_trilladora()
    t.eq(#G.start_extra, 3, "provisional hasta la tarea 8: 3 Plomo más")
    for _, id in ipairs(G.start_extra) do t.eq(id, "plomo") end
    t.eq(G.bandolier_max_mod, 3)
    t.truthy(#G.start_extra <= G.bandolier_max_mod, "tantos huecos extra como balas extra")
    for _, id in ipairs({ "revolver", "shotgun", "carbine" }) do
        t.eq(Weapons[id].start_extra, nil, id)
        t.eq(Weapons[id].bandolier_max_mod, nil, id)
    end
end

function S.test_partida_nueva_con_la_trilladora_8_balas_la_9_vacia_y_tope_13()
    for _, id in ipairs(Characters.order) do
        local run = Run.new(id, "gatling", 1)
        t.eq(run.bandolier:size(), 8, id .. ": cartuchera de 8")
        t.eq(run.bandolier.max, 13, id .. ": tope 13")
        t.eq(#run.bullets, 9)
        t.eq(live(run.bullets), 8, id .. ": 8 balas en 9 recámaras")
        t.eq(run.bullets[9], false, id .. ": la 9 vacía")
        -- las extra van a las primeras recámaras vacías (6, 7 y 8) y son Plomo
        for slot = 6, 8 do t.eq(run.bullets[slot], "plomo", id .. ": recámara " .. slot) end
        local own = 0
        for _, b in ipairs(Characters[id].bandolier) do if b == "plomo" then own = own + 1 end end
        t.eq(run.bandolier:count("plomo"), own + 3, id .. ": 3 Plomo más")
    end
end

function S.test_las_otras_armas_no_cambian()
    for _, wid in ipairs({ "revolver", "shotgun", "carbine" }) do
        local run = Run.new("chico", wid, 1)
        t.eq(run.bandolier:size(), 5, wid)
        t.eq(run.bandolier.max, Balance.bandolier_max, wid)
        t.eq(run.bullets[1], Characters.chico.bullets[1], wid)
        local n = live(run.bullets)
        local want = 0
        for i = 1, run.weapon.capacity do if Characters.chico.bullets[i] then want = want + 1 end end
        t.eq(n, want, wid .. ": la misma carga")
    end
end

function S.test_todos_los_modos_empiezan_igual()
    local extras = { practice = { rival = "cobrador" } }
    for _, mode in ipairs({ "pve", "pvp", "practice", "daily", "camino" }) do
        local run = Run.new("viuda", "gatling", 7, mode, extras[mode])
        t.eq(run.bandolier:size(), 8, mode)
        t.eq(run.bandolier.max, 13, mode)
        t.eq(live(run.bullets), 8, mode)
    end
end

function S.test_el_tope_de_la_cartuchera_es_el_del_arma_en_recompensa_y_eventos()
    local run = Run.new("chico", "gatling", 1)
    for _ = 1, 5 do t.truthy(run.bandolier:add("rebote")) end
    t.eq(run.bandolier:size(), 13)
    t.truthy(run.bandolier:is_full())
    t.eq(run.bandolier:add("rebote"), false, "la 14 no cabe")
    local rev = Run.new("chico", "revolver", 1)
    for _ = 1, 5 do t.truthy(rev.bandolier:add("rebote")) end
    t.truthy(rev.bandolier:is_full(), "el revólver sigue en 10")
end

local function photo_of(run)
    run:set_profile("Forastero", {})
    return run:to_data()
end

function S.test_una_foto_con_13_balas_y_trilladora_se_acepta_y_con_revolver_se_rechaza()
    local run = Run.new("chico", "gatling", 4)
    for _ = 1, 5 do run.bandolier:add("rebote") end
    local data = photo_of(run)
    t.eq(data.bandolier.max, 13)
    t.truthy(Photos.check(data), "con la Trilladora vale")
    local rev = photo_of(Run.new("chico", "revolver", 4))
    rev.bandolier = data.bandolier
    t.eq((Photos.check(rev)), nil, "con el revólver, no")
    -- ni con 11 balas de tope en una Recortada
    local sg = photo_of(Run.new("chico", "shotgun", 4))
    sg.bandolier = { max = 11, bullets = sg.bandolier.bullets }
    t.eq((Photos.check(sg)), nil)
end

function S.test_la_partida_con_trilladora_se_repite_igual()
    for seed = 1, 6 do
        local _, run = Bot.play_run("juana", seed, false, "gatling")
        local ok, step, why = Replay.verify(run.start, run.actions, Replay.summary(run))
        t.truthy(ok, "paso " .. tostring(step) .. ": " .. tostring(why))
    end
end

function S.test_la_validacion_de_los_datos_del_arma()
    local function errors_with(change)
        local d = {
            bullets = require("src.data.bullets"), characters = require("src.data.characters"),
            combos = require("src.data.combos"), weapons = {}, rivals = require("src.data.rivals"),
            townsfolk = require("src.data.townsfolk"), run = require("src.data.run"),
        }
        for k, v in pairs(Weapons) do
            if type(v) == "table" then
                local c = {}
                for kk, vv in pairs(v) do c[kk] = vv end
                d.weapons[k] = c
            else
                d.weapons[k] = v
            end
        end
        d.weapons.gatling.start_extra = { "plomo", "plomo", "plomo" }
        change(d)
        return table.concat(Validate.all(d), " | ")
    end
    t.eq(errors_with(function() end), "")
    t.truthy(errors_with(function(d) d.weapons.gatling.start_extra = { "noexiste" } end)
        :find("start_extra[1] nombra la bala 'noexiste'", 1, true))
    t.truthy(errors_with(function(d) d.weapons.gatling.bandolier_max_mod = 1 end)
        :find("más balas que bandolier_max_mod", 1, true))
end

-- Los 13 huecos caben en la correa de la recompensa, el evento y la carga, sin pisarse.
function S.test_los_13_huecos_caben_en_la_correa()
    local Reward = require("src.ui.reward")
    local LoadView = require("src.ui.load_view")
    for _, v in ipairs({ { Reward, Reward.L.belt }, { LoadView, LoadView.L.belt } }) do
        local view, belt = v[1], v[2]
        local first, last = view.loop_rect(1, 13), view.loop_rect(13, 13)
        t.truthy(first.x >= belt.x and last.x + last.w <= belt.x + belt.w, "dentro de la correa")
        for p = 1, 12 do
            local a, b = view.loop_rect(p, 13), view.loop_rect(p + 1, 13)
            t.truthy(a.x + a.w < b.x, "hueco " .. p .. " sin pisar el siguiente")
        end
        t.eq(view.loop_rect(5).x, view.loop_rect(5, 10).x, "con 10 huecos, igual que antes")
    end
end

function S.test_la_ficha_de_la_seleccion_dice_cuantas_balas_trae()
    t.truthy(G.pro:find("empieza con 8 balas", 1, true), G.pro)
    t.truthy(#G.pro <= 70, "cabe en la ficha")
end

return S
