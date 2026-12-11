-- La Horca por dentro y el nombre del jugador (Spec 007, tarea 8; R1.4, R4.3 a R4.6, R5).
-- Usa un archivo temporal de fotos y de guardado; los reales no se tocan. Sin ventana.
local T = require("tests.t")
local Screens = require("src.ui.screens")
local Horca = require("src.ui.horca_view")
local NameView = require("src.ui.name_view")
local Select = require("src.ui.select")
local Street = require("src.ui.street_view")
local Photos = require("src.photos")
local Save = require("src.save")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Opponents = require("src.rules.opponents")
local Townsfolk = require("src.data.townsfolk")
local Weapons = require("src.data.weapons")
local Balance = require("src.data.run")

local S = {}

local PHOTOS_TMP = "test_horca_photos_tmp.txt"
local SAVE_TMP = "test_horca_save_tmp.txt"

local function with_tmp(f)
    love.filesystem.remove(PHOTOS_TMP)
    love.filesystem.remove(SAVE_TMP)
    local prev = Photos.get_file()
    Photos.set_file(PHOTOS_TMP)
    Save.set_file(SAVE_TMP)
    local ok, err = pcall(f)
    Photos.set_file(prev ~= Photos.DEFAULT_FILE and prev or nil)
    Save.set_file()
    love.filesystem.remove(PHOTOS_TMP)
    love.filesystem.remove(SAVE_TMP)
    if not ok then error(err, 0) end
end

-- Sustituye Screens.switch y devuelve a qué pantalla y con qué argumentos se cambió.
local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

local function open_horca(seed)
    local v = setmetatable({}, { __index = Horca })
    v:enter(seed or 7)
    return v
end

local function all_photos()
    return Photos.list({ sort = "streak" })
end

function S.test_las_mesas_son_de_4_a_6_distintas_con_una_por_encima_y_otra_por_debajo()
    local all = all_photos()
    for seed = 1, 40 do
        local tables = Horca.build_room(all, 6, Rng.new(seed))
        T.truthy(#tables >= Balance.tables_min and #tables <= Balance.tables_max, "4 a 6 mesas")
        local seen, above, below = {}, false, false
        for _, p in ipairs(tables) do
            T.truthy(not seen[p], "sin repetir")
            seen[p] = true
            above = above or p.streak > 6
            below = below or p.streak < 6
        end
        T.truthy(above and below, "una por encima y otra por debajo")
    end
end

function S.test_renovar_no_repite_las_mesas_mientras_haya_otras()
    local all = all_photos()
    local first = Horca.build_room(all, 6, Rng.new(1))
    local second = Horca.build_room(all, 6, Rng.new(2), first)
    local in_first = {}
    for _, p in ipairs(first) do in_first[p] = true end
    for _, p in ipairs(second) do T.truthy(not in_first[p], "otra sala distinta") end
    -- Con pocas fotos no se queda sin sala: ignora la exclusión.
    local few = { all[1], all[2], all[3], all[4] }
    T.eq(#Horca.build_room(few, 2, Rng.new(1), few), 4)
end

function S.test_el_muro_son_las_10_de_mas_racha_en_orden()
    local wall = Horca.build_wall(all_photos())
    T.eq(#wall, Balance.wanted_size)
    for i = 2, #wall do T.truthy(wall[i - 1].streak >= wall[i].streak, "de más a menos") end
    local top = 0
    for _, p in ipairs(Townsfolk) do top = math.max(top, p.streak) end
    T.eq(wall[1].streak, top)
    T.eq(#Horca.build_wall({ wall[1], wall[2] }), 2, "con menos fotos, las que haya")
end

function S.test_la_recompensa_dice_si_es_most_wanted()
    T.truthy(Horca.reward_text(true):find(tostring(Balance.most_wanted_reward_count)), "4 balas")
    T.truthy(Horca.reward_text(true):find("Most Wanted"))
    T.truthy(Horca.reward_text(false):find(tostring(Balance.reward_count)), "3 balas")
end

function S.test_la_sala_sale_de_photos_list_y_marca_los_most_wanted()
    with_tmp(function()
        local v = open_horca()
        T.truthy(#v.tables >= 4 and #v.tables <= 6)
        T.eq(#v.wall, 10)
        for _, p in ipairs(v.wall) do T.truthy(v.most[p], "las del muro son Most Wanted") end
        for _, p in ipairs(v.tables) do T.truthy(p.town ~= nil, "foto completa") end
    end)
end

function S.test_renovar_tiene_tiempo_de_espera()
    with_tmp(function()
        local v = open_horca()
        local before = v.tables
        T.truthy(v:renew(), "la primera vez se puede")
        T.truthy(v.tables ~= before)
        T.truthy(not v:renew(), "justo después no")
        T.truthy(v.msg:find("se renueva"), "avisa de la espera")
        v:update(Balance.horca_refresh_seconds - 1)
        T.truthy(not v:renew(), "aún no")
        v:update(1.1)
        T.truthy(v:renew(), "pasada la espera sí")
    end)
end

function S.test_la_ficha_se_abre_con_intro_y_se_cierra_con_retroceso()
    with_tmp(function()
        local v = open_horca()
        v:keypressed("right")
        T.eq(v.sel, 2)
        v:keypressed("return")
        T.eq(v.view, "ficha")
        T.eq(v.open_photo, v.tables[2])
        v:keypressed("backspace")
        T.eq(v.view, "sala")
        v:keypressed("w")
        T.eq(v.view, "muro")
        v:keypressed("3")
        T.eq(v.view, "ficha")
        T.eq(v.open_photo, v.wall[3])
        v:keypressed("backspace")
        T.eq(v.view, "muro", "vuelve al muro")
        v:keypressed("w")
        T.eq(v.view, "sala")
    end)
end

function S.test_retroceso_en_la_sala_vuelve_a_la_calle()
    with_tmp(function()
        local v = open_horca()
        local go = capture(function() v:keypressed("backspace") end)
        T.eq(go.screen, Street)
    end)
end

function S.test_la_ficha_muestra_las_dos_primeras_recamaras()
    with_tmp(function()
        local v = open_horca()
        v:open(1)
        local photo = v.open_photo
        T.truthy(photo.load[1] ~= nil and photo.load[2] ~= nil, "la foto trae su carga")
        T.eq(#photo.load >= 2, true)
    end)
end

function S.test_retar_abre_la_seleccion_pvp_con_esa_foto()
    with_tmp(function()
        local v = open_horca()
        v:open(2)
        local go = capture(function() v:keypressed("return") end)
        T.eq(go.screen, Select)
        T.eq(go.args[1], 7, "semilla")
        T.eq(go.args[3], "pvp")
        T.eq(go.args[4].photo, v.tables[2])
    end)
end

function S.test_retar_con_clic_y_clic_fuera_cierra_la_ficha()
    with_tmp(function()
        local v = open_horca()
        v:open(1)
        local B = Horca.BTN_CHALLENGE
        local go = capture(function() v:pointer_down(B.x + 2, B.y + 2) end)
        T.eq(go.screen, Select)
        v:enter(7)
        v:open(1)
        v:pointer_down(2, 2) -- fuera de la ficha
        T.eq(v.view, "sala")
    end)
end

function S.test_el_reto_empieza_un_duelo_pvp_contra_la_foto_con_su_carga()
    with_tmp(function()
        local photo = Photos.list({ town = true, min_streak = 8, limit = 1 })[1]
        local sel = setmetatable({}, { __index = Select })
        sel:enter(5, nil, "pvp", { photo = photo })
        local go = capture(function() sel:keypressed("1") end)
        local run = go.args[1]
        T.eq(run.mode, "pvp")
        T.eq(run.opponent.photo, photo)
        T.eq(run.rival_id, "photo")
        T.eq(Opponents.run_name(run), photo.name)
        T.truthy(not run.opponent.boss and run.opponent.condition == nil, "sin jefe ni condición")
        local cap = Weapons[run.weapon_id].capacity
        T.eq(#run.opponent.bullets, cap)
        for i = 1, cap do T.eq(run.opponent.bullets[i], photo.load[i] or false) end
        run:close_and_spin()
        T.eq(run.duel.rival.name, photo.name)
        for i = 1, cap do T.eq(run.duel.rival.last_load[i], photo.load[i] or false, "su carga guardada") end
        T.truthy(run.duel.rival.hp > 0)
        Bot.play_duel(run.duel)
        T.truthy(run.duel:is_over(), "el bot juega el duelo hasta el final")
    end)
end

function S.test_la_foto_como_rival_solo_vale_en_pvp_y_sin_azar_extra()
    local photo = Photos.list({ town = true, limit = 1 })[1]
    local ok = pcall(Run.new, "chico", "revolver", 3, "pve", { photo = photo })
    T.truthy(not ok, "en pve se rechaza")
    local ok2 = pcall(Opponents.from_photo, { name = "X" }, 6)
    T.truthy(not ok2, "una foto incompleta se rechaza")
    local a = Run.new("chico", "revolver", 3, "pvp", { photo = photo })
    local b = Run.new("chico", "revolver", 3, "pvp", { photo = photo })
    a:close_and_spin()
    b:close_and_spin()
    T.eq(a.duel.seed, b.duel.seed, "misma semilla y mismo reto: mismo duelo")
end

function S.test_la_seleccion_con_reto_vuelve_a_la_horca()
    with_tmp(function()
        local photo = Photos.list({ town = true, limit = 1 })[1]
        local sel = setmetatable({}, { __index = Select })
        sel:enter(5, nil, "pvp", { photo = photo })
        local go = capture(function() sel:keypressed("backspace") end)
        T.eq(go.screen, Horca)
        local plain = setmetatable({}, { __index = Select })
        plain:enter(5, nil, "pvp")
        T.eq(capture(function() plain:keypressed("backspace") end).screen, Street)
    end)
end

-- Nombre (R5) ---------------------------------------------------------------------------------

function S.test_la_primera_vez_se_pide_el_nombre_y_despues_se_entra()
    with_tmp(function()
        T.eq(Horca.entry_screen(), NameView)
        T.truthy(Save.save_name("Pepe Polvo"))
        T.eq(Horca.entry_screen(), Horca)
        T.eq(open_horca().name, "Pepe Polvo")
    end)
end

function S.test_el_nombre_valido_se_guarda_y_lleva_a_la_horca()
    with_tmp(function()
        local v = setmetatable({}, { __index = NameView })
        v:enter(9)
        for ch in ("Rosa Mecha 2"):gmatch(".") do v:textinput(ch) end
        local go = capture(function() v:keypressed("return") end)
        T.eq(go.screen, Horca)
        T.eq(go.args[1], 9)
        T.eq(Save.load_progress().name, "Rosa Mecha 2")
    end)
end

function S.test_el_nombre_no_valido_no_se_guarda()
    with_tmp(function()
        local v = setmetatable({}, { __index = NameView })
        v:enter(9)
        v:textinput("a")
        v:textinput("b")
        local go = capture(function() T.eq(v:confirm(), false) end)
        T.eq(go, nil, "no cambia de pantalla")
        T.truthy(v.msg:find("no válido"), "dice por qué")
        T.eq(Save.load_progress().name, nil)
        v:textinput("!")
        T.eq(v.buffer, "ab", "los símbolos no entran")
    end)
end

function S.test_el_nombre_tiene_tope_de_16_y_se_borra_con_retroceso()
    local v = setmetatable({}, { __index = NameView })
    v:enter(9)
    for _ = 1, 30 do v:textinput("x") end
    T.eq(#v.buffer, 16)
    v:keypressed("backspace")
    T.eq(#v.buffer, 15)
    T.truthy(v:captures_text(), "Esc y M son de la pantalla mientras se escribe")
end

function S.test_escape_en_el_nombre_vuelve_a_la_calle_sin_guardar()
    with_tmp(function()
        local v = setmetatable({}, { __index = NameView })
        v:enter(9)
        v:textinput("a")
        local go = capture(function() v:keypressed("escape") end)
        T.eq(go.screen, Street)
        T.eq(Save.load_progress().name, nil)
    end)
end

-- Calle: puerta y carteles (R1.4) ------------------------------------------------------------

function S.test_la_puerta_de_la_horca_lleva_al_nombre_o_a_la_sala()
    with_tmp(function()
        local v = setmetatable({}, { __index = Street })
        v:enter(4)
        v.sel = 2
        T.eq(capture(function() v:finish() end).screen, NameView)
        Save.save_name("Abel Cenizas")
        T.eq(capture(function() v:finish() end).screen, Horca)
    end)
end

function S.test_la_fachada_lleva_los_carteles_de_las_mejores_fotos()
    with_tmp(function()
        local v = setmetatable({}, { __index = Street })
        v:enter(4)
        T.eq(#v.wanted, Balance.street_posters)
        T.eq(v.wanted[1].streak, Horca.build_wall(all_photos())[1].streak, "la primera es la de más racha")
        for i = 2, #v.wanted do T.truthy(v.wanted[i - 1].streak >= v.wanted[i].streak) end
        -- Una foto local mejor que las del pueblo pasa a ser el primer cartel.
        local best = Townsfolk[#Townsfolk]
        T.truthy(Photos.save({ version = Photos.VERSION, name = "Campeon", character = best.character, weapon = best.weapon, streak = 99,
            look = {}, bandolier = { max = best.bandolier.max, bullets = best.bandolier.bullets },
            load = best.load }))
        v:enter(4)
        T.eq(v.wanted[1].name, "Campeon")
    end)
end

function S.test_las_pantallas_de_la_horca_solo_usan_photos_list_y_save()
    for _, path in ipairs({ "src/ui/horca_view.lua", "src/ui/street_view.lua", "src/ui/name_view.lua" }) do
        local text = love.filesystem.read(path)
        T.truthy(text, path)
        T.truthy(not text:find("photos%.txt"), path .. " no lee el archivo de fotos")
        T.truthy(not text:find("src%.data%.townsfolk"), path .. " no toca los datos del pueblo")
        T.truthy(not text:find("love%.filesystem"), path .. " no usa love.filesystem")
    end
    T.truthy(love.filesystem.read("src/ui/horca_view.lua"):find("Photos%.list"), "pide las fotos con list")
end

return S
