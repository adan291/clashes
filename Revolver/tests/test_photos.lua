-- Fotos, pistoleros del pueblo y mesas (Spec 007, tarea 7; R4.1, R4.2, R4.9).
-- Usa un archivo temporal de fotos y de guardado; los reales no se tocan.
local T = require("tests.t")
local Photos = require("src.photos")
local Save = require("src.save")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Matchmaking = require("src.rules.matchmaking")
local Townsfolk = require("src.data.townsfolk")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Bullets = require("src.data.bullets")
local Cosmetics = require("src.data.cosmetics")
local Balance = require("src.data.run")
local Settings = require("src.settings")
local DuelView = require("src.ui.duel_view")

local S = {}

local PHOTOS_TMP = "test_photos_tmp.txt"
local SAVE_TMP = "test_photos_save_tmp.txt"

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

local function photo(streak, name)
    return {
        version = Photos.VERSION,
        name = name or "Billy", character = "chico", weapon = "revolver", streak = streak,
        look = { hat = "hat_bombin" },
        bandolier = { max = 10, bullets = Characters.chico.bandolier },
        load = Characters.chico.bullets,
    }
end

local function saved_only() return Photos.list({ town = false }) end

function S.test_pistoleros_del_pueblo_son_validos()
    T.eq(#Townsfolk, 20, "provisional 20")
    local names, streaks = {}, {}
    for i, p in ipairs(Townsfolk) do
        T.truthy(Settings.valid_name(p.name), "nombre " .. i)
        T.truthy(not names[p.name], "nombre repetido " .. p.name)
        names[p.name] = true
        streaks[p.streak] = true
        T.eq(p.town, true, "marcado del pueblo " .. p.name)
        T.truthy(Characters[p.character], "personaje " .. p.name)
        local cap = Weapons[p.weapon].capacity
        T.eq(#p.load, cap, "recámaras " .. p.name)
        T.truthy(#p.bandolier.bullets <= p.bandolier.max, "cartuchera " .. p.name)
        local left = {}
        for _, id in ipairs(p.bandolier.bullets) do
            T.truthy(Bullets[id], "bala " .. id)
            left[id] = (left[id] or 0) + 1
        end
        for s = 1, cap do
            local id = p.load[s]
            if id then
                T.truthy((left[id] or 0) > 0, "carga fuera de la cartuchera " .. p.name)
                left[id] = left[id] - 1
            end
        end
        for layer, id in pairs(p.look) do
            T.eq(Cosmetics.by_id[id].layer, layer, "capa del aspecto " .. id)
        end
    end
    local n = 0
    for _ in pairs(streaks) do n = n + 1 end
    T.truthy(n >= 10, "rachas variadas")
end

function S.test_list_sin_fotos_guardadas_da_el_pueblo()
    with_tmp(function()
        local all = Photos.list()
        T.eq(#all, 20)
        for _, p in ipairs(all) do T.eq(p.town, true) end
        T.eq(#saved_only(), 0)
    end)
end

function S.test_guardar_y_listar_ida_y_vuelta()
    with_tmp(function()
        local p = photo(3)
        p.look = { hat = "hat_bombin", weapon = "weapon_laton" }
        p.load = { "plomo", false, "plomo", "rebote", "fogueo", "plomo" }
        T.eq(Photos.save(p), true)
        local l = saved_only()
        T.eq(#l, 1)
        T.eq(l[1].name, "Billy")
        T.eq(l[1].streak, 3)
        T.eq(l[1].town, false)
        T.eq(l[1].look.weapon, "weapon_laton")
        T.eq(l[1].load[2], false, "recámara vacía")
        T.eq(l[1].load[4], "rebote")
        T.eq(#l[1].bandolier.bullets, 7)
        T.eq(l[1].bandolier.max, 10)
    end)
end

function S.test_guardar_rechaza_fotos_no_validas()
    with_tmp(function()
        local bad = photo(2); bad.name = "ab"
        T.eq(Photos.save(bad), false, "nombre corto")
        bad = photo(2); bad.character = "nadie"
        T.eq(Photos.save(bad), false, "personaje")
        bad = photo(2); bad.load = { "dinamita", false, false, false, false, false }
        T.eq(Photos.save(bad), false, "carga fuera de la cartuchera")
        bad = photo(2); bad.look = { hat = "outfit_verde" }
        T.eq(Photos.save(bad), false, "aspecto en otra capa")
        bad = photo(2); bad.streak = -1
        T.eq(Photos.save(bad), false, "racha")
        bad = photo(2); bad.town = true
        T.eq(Photos.save(bad), false, "las del pueblo no se guardan")
        T.eq(Photos.save(nil), false, "nil")
        T.eq(#saved_only(), 0, "no se guardó ninguna")
    end)
end

function S.test_limite_descarta_las_mas_antiguas()
    with_tmp(function()
        local limit = Balance.photo_limit
        T.eq(limit, 200)
        for i = 1, limit + 5 do T.eq(Photos.save(photo(i)), true) end
        local l = saved_only()
        T.eq(#l, limit)
        T.eq(l[1].streak, 6, "las 5 más antiguas se fueron")
        T.eq(l[#l].streak, limit + 5, "la última se conserva")
    end)
end

function S.test_filtros_orden_y_limite()
    with_tmp(function()
        Photos.save(photo(2, "Ana"))
        Photos.save(photo(9, "Beto"))
        Photos.save(photo(5, "Cira"))
        local top = Photos.list({ sort = "streak", limit = 3 })
        T.eq(#top, 3)
        T.truthy(top[1].streak >= top[2].streak and top[2].streak >= top[3].streak, "descendente")
        local mine = Photos.list({ town = false, min_streak = 3, max_streak = 9 })
        T.eq(#mine, 2)
        for _, p in ipairs(Photos.list({ character = "viuda" })) do T.eq(p.character, "viuda") end
        T.eq(#Photos.list({ town = true }), 20)
    end)
end

function S.test_las_copias_no_tocan_los_datos()
    with_tmp(function()
        local l = Photos.list()
        l[1].name = "Cambiado"
        l[1].load[1] = "dinamita"
        local again = Photos.list()
        T.truthy(again[1].name ~= "Cambiado")
        T.truthy(Townsfolk[1].name ~= "Cambiado")
        T.truthy(Townsfolk[1].load[1] ~= "dinamita")
    end)
end

function S.test_lineas_danadas_se_ignoran()
    with_tmp(function()
        Photos.save(photo(4))
        local text = love.filesystem.read(PHOTOS_TMP)
        assert(love.filesystem.write(PHOTOS_TMP, "basura\n\t\t\n" .. text .. "a\tb\tc\n"))
        T.eq(#saved_only(), 1)
    end)
end

function S.test_to_data_lleva_nombre_aspecto_y_racha()
    local run = Run.new("chico", Weapons.default, 1)
    run:set_profile("Billy el Rojo", { hat = "hat_bombin" })
    local d = run:to_data()
    T.eq(d.version, Photos.VERSION)
    T.eq(d.name, "Billy el Rojo")
    T.eq(d.look.hat, "hat_bombin")
    T.eq(d.streak, 0)
    d.look.hat = "otro"
    T.eq(run:to_data().look.hat, "hat_bombin", "copia")
end

function S.test_foto_sin_version_se_descarta_al_leer()
    with_tmp(function()
        -- Formato v1: ocho campos, sin versión. D-095 lo descarta en vez de reinterpretarlo.
        love.filesystem.write(PHOTOS_TMP,
            "Billy\tchico\trevolver\t3\t-\t10\tplomo,plomo\tplomo,plomo,-,-,-,-\n")
        T.eq(#Photos.list({ town = false }), 0)
    end)
end

-- Juega el duelo 1 de una partida de El Chico con el bot; devuelve la partida si ganó.
local function won_run(seed, mode, extra)
    local run = Run.new("chico", Weapons.default, seed, mode, extra)
    Bot.load_and_spin(run)
    Bot.play_duel(run.duel)
    run:finish_duel()
    return run.duel.winner == "player" and run or nil
end

local function find_win(mode, extra)
    for seed = 1, 60 do
        local run = won_run(seed, mode, extra)
        if run then return run end
    end
    error("el bot no ganó ningún duelo 1")
end

function S.test_foto_al_ganar_en_cada_modo()
    for _, mode in ipairs({ "pve", "pvp", "daily" }) do
        with_tmp(function()
            Save.save_name("Billy el Rojo")
            Save.save_progress({ best = {}, unlocked = {}, equipped = { chico = { hat = "hat_bombin" } } })
            local run = find_win(mode)
            DuelView.save_photo(run)
            local l = saved_only()
            T.eq(#l, 1, mode)
            T.eq(l[1].name, "Billy el Rojo", mode)
            T.eq(l[1].character, "chico", mode)
            T.eq(l[1].weapon, "revolver", mode)
            T.eq(l[1].look.hat, "hat_bombin", mode)
            T.eq(l[1].streak, 1, mode)
            T.eq(#l[1].load, 6, mode)
            T.eq(#l[1].bandolier.bullets, 7, mode)
        end)
    end
end

function S.test_foto_sin_nombre_guardado_usa_forastero()
    with_tmp(function()
        DuelView.save_photo(find_win("pve"))
        T.eq(saved_only()[1].name, DuelView.DEFAULT_NAME)
    end)
end

function S.test_no_hay_foto_si_pierdes_ni_en_la_practica()
    with_tmp(function()
        -- derrota: la partida de un duelo a vida y muerte con el jugador a 1 de salud
        local lost
        for seed = 1, 200 do
            local run = Run.new("chico", Weapons.default, seed)
            run.hp = 1
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            run:finish_duel()
            if run.duel.winner ~= "player" then lost = run break end
        end
        T.truthy(lost, "alguna derrota")
        DuelView.save_photo(lost)
        T.eq(#saved_only(), 0, "derrota")
        local practice
        for seed = 1, 60 do
            local run = Run.new("chico", Weapons.default, seed, "practice", { rival = "forastero" })
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            run:finish_duel()
            if run.result == "won" then practice = run break end
        end
        T.truthy(practice, "alguna victoria en práctica")
        DuelView.save_photo(practice)
        T.eq(#saved_only(), 0, "práctica")
    end)
end

-- Mesas -------------------------------------------------------------------------------------

local function ids(list)
    local out = {}
    for i, p in ipairs(list) do out[i] = p.name end
    return table.concat(out, ",")
end

function S.test_mesas_cantidad_sin_repetir_y_con_uno_por_encima_y_por_debajo()
    local all = Photos.list({ town = true })
    for seed = 1, 100 do
        for _, streak in ipairs({ 0, 1, 4, 8, 12, 16, 30 }) do
            local tables = Matchmaking.pick(all, streak, Rng.new(seed))
            T.truthy(#tables >= Balance.tables_min and #tables <= Balance.tables_max, "4 a 6")
            local seen, above, below = {}, false, false
            for _, p in ipairs(tables) do
                T.truthy(not seen[p], "repetida")
                seen[p] = true
                if p.streak > streak then above = true end
                if p.streak < streak then below = true end
            end
            local has_above, has_below = false, false
            for _, p in ipairs(all) do
                if p.streak > streak then has_above = true end
                if p.streak < streak then has_below = true end
            end
            T.eq(above, has_above, "uno por encima, racha " .. streak)
            T.eq(below, has_below, "uno por debajo, racha " .. streak)
        end
    end
end

function S.test_mesas_eligen_rachas_cercanas()
    local all = Photos.list({ town = true })
    local tables = Matchmaking.pick(all, 8, Rng.new(7))
    for _, p in ipairs(tables) do
        T.truthy(math.abs(p.streak - 8) <= 4, "lejana: " .. p.name .. " " .. p.streak)
    end
end

function S.test_mesas_deterministas_y_la_semilla_cambia_la_sala()
    local all = Photos.list({ town = true })
    T.eq(ids(Matchmaking.pick(all, 5, Rng.new(3))), ids(Matchmaking.pick(all, 5, Rng.new(3))))
    local distinct = {}
    for seed = 1, 20 do distinct[ids(Matchmaking.pick(all, 5, Rng.new(seed)))] = true end
    local n = 0
    for _ in pairs(distinct) do n = n + 1 end
    T.truthy(n > 1, "la semilla cambia la sala")
end

function S.test_mesas_con_pocas_fotos()
    local few = { photo(2, "Ana"), photo(2, "Beto") }
    T.eq(#Matchmaking.pick(few, 9, Rng.new(1)), 2, "todas, sin repetir")
    T.eq(#Matchmaking.pick({}, 3, Rng.new(1)), 0, "sin fotos")
    local list = Matchmaking.pick({ photo(1, "Ana"), photo(9, "Beto"), photo(5, "Cira") }, 5, Rng.new(1))
    T.eq(#list, 3)
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
