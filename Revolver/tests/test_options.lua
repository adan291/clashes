-- Opciones, nombre del jugador y guardado v3 (Spec 007 R1.3, R2, R5.1). Archivo de guardado
-- temporal; el real (best.txt) no se toca. Sin ventana ni audio: apply solo cambia el estado.
local t = require("tests.t")
local Save = require("src.save")
local Settings = require("src.settings")
local Data = require("src.data.options")
local Screens = require("src.ui.screens")
local Street = require("src.ui.street_view")
local OptionsView = require("src.ui.options_view")
local Credits = require("src.ui.credits_view")
local Cosmetics = require("src.ui.cosmetics_view")
local Sfx = require("src.ui.sfx")
local Music = require("src.ui.music")

local S = {}

local TMP = "test_options_tmp.txt"

local function with_tmp(content, f)
    love.filesystem.remove(TMP)
    if content then assert(love.filesystem.write(TMP, content)) end
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    Settings.current = nil
    Sfx.volume, Music.volume = 1, 1
    if not ok then error(err, 0) end
end

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

-- Opciones ----------------------------------------------------------------------------------

function S.test_valores_por_defecto_y_rangos_de_los_datos()
    local d = Settings.defaults()
    for _, o in ipairs(Data.list) do
        t.eq(d[o.id], o.default, o.id)
        t.eq(Settings.check(o.id, o.default), o.default, o.id .. " por defecto válido")
    end
    local scale = Data.by_id.scale
    t.eq(scale.min, 1); t.eq(scale.max, 4)
    t.eq(Data.by_id.shake.min, 0); t.eq(Data.by_id.shake.max, 100)
    for _, id in ipairs({ "fullscreen", "vsync", "vol_master", "vol_music", "vol_sfx", "anim", "hints", "low_flash" }) do
        t.truthy(Data.by_id[id], "existe " .. id)
    end
end

function S.test_normalize_corrige_lo_que_no_vale()
    local o = Settings.normalize({ scale = 9, vsync = "si", anim = "fast", shake = 50, extra = 1 })
    t.eq(o.scale, Data.by_id.scale.default, "fuera de rango")
    t.eq(o.vsync, true, "tipo malo")
    t.eq(o.anim, "fast")
    t.eq(o.shake, 50)
    t.eq(o.extra, nil, "desconocida fuera")
    t.eq(Settings.normalize(nil).scale, Data.by_id.scale.default)
end

function S.test_step_limites_y_vueltas()
    t.eq(Settings.step("scale", 4, 1), 4, "no pasa de x4")
    t.eq(Settings.step("scale", 1, -1), 1, "no baja de x1")
    t.eq(Settings.step("scale", 2, 1), 3)
    t.eq(Settings.step("shake", 100, 1), 100)
    t.eq(Settings.step("shake", 0, 1), Data.by_id.shake.step)
    t.eq(Settings.step("fullscreen", false, 1), true)
    t.eq(Settings.step("anim", "fast", 1), "normal", "la lista da la vuelta")
    t.eq(Settings.step("anim", "normal", -1), "fast")
    t.eq(Settings.format("scale", 3), "x3")
    t.eq(Settings.format("hints", false), "No")
    t.eq(Settings.format("anim", "fast"), "Rápida")
end

function S.test_apply_deja_las_opciones_en_uso()
    with_tmp(nil, function()
        Settings.apply({ anim = "fast", shake = 0, low_flash = true, vol_music = 50, vol_sfx = 20, hints = false })
        t.eq(Settings.anim_speed(), Data.anim_speed.fast)
        t.eq(Settings.shake_factor(), 0)
        t.eq(Settings.flash_factor(), Data.low_flash_alpha)
        t.eq(Settings.get("hints"), false)
        t.eq(Music.volume, 0.5, "volumen de la música")
        t.eq(Sfx.volume, 0.2, "volumen de los efectos")
        Settings.apply(nil)
        t.eq(Settings.anim_speed(), 1)
        t.eq(Settings.shake_factor(), 1)
        t.eq(Settings.flash_factor(), 1)
    end)
    t.eq(Settings.window_size(3), 1920)
end

-- Nombre ------------------------------------------------------------------------------------

function S.test_nombre_valido_e_invalido()
    t.eq(Settings.clean_name("Billy"), "Billy")
    t.eq(Settings.clean_name("  Juan   el  Bueno "), "Juan el Bueno", "espacios")
    t.eq(Settings.clean_name("Ñoño 77"), "Ñoño 77", "eñe y números")
    t.eq(Settings.clean_name("Íñigo"), "Íñigo", "tildes")
    t.eq(Settings.clean_name("Ana"), "Ana", "3 es el mínimo")
    t.eq(Settings.clean_name("áéíóúáéíóúáéíóúá"), "áéíóúáéíóúáéíóúá", "16 caracteres aunque sean 32 bytes")
    local bad = { "ab", " ab ", "", "abcdefghijklmnopq", "Bi-lly", "Billy!", "Bob_1", "a\tb c", "\255\254ab",
        "Jo\nse", nil, 42 }
    for i = 1, 12 do
        t.eq(Settings.clean_name(bad[i]), nil, "inválido " .. i .. ": " .. tostring(bad[i]))
    end
    t.eq(Settings.valid_name("Billy"), true)
    t.eq(Settings.valid_name(" Billy"), false, "sin limpiar no vale tal cual")
end

-- Propiedad: con cualquier texto, el nombre limpio (si sale) es válido, tiene 3 a 16 caracteres
-- y limpiarlo otra vez no lo cambia.
function S.test_nombre_limpio_es_siempre_valido()
    local rng = love.math.newRandomGenerator(2026)
    local alphabet = { "a", "Z", "7", " ", " ", "ñ", "É", "-", "!", "_", "ü" }
    local seen_ok = 0
    for _ = 1, 500 do
        local parts = {}
        for _ = 1, rng:random(0, 20) do parts[#parts + 1] = alphabet[rng:random(1, #alphabet)] end
        local name = Settings.clean_name(table.concat(parts))
        if name then
            seen_ok = seen_ok + 1
            local n = #Settings.chars(name)
            t.truthy(n >= Data.name.min and n <= Data.name.max, "longitud " .. name)
            t.eq(Settings.clean_name(name), name, "idempotente")
            t.truthy(not name:find("  ", 1, true) and name:sub(1, 1) ~= " " and name:sub(-1) ~= " ", name)
        end
    end
    t.truthy(seen_ok > 20, "salen nombres válidos")
end

-- Guardado v3 -------------------------------------------------------------------------------

function S.test_v3_ida_y_vuelta()
    with_tmp(nil, function()
        local p = Save.empty_progress()
        p.best.chico = 5
        p.unlocked.hat_bombin = true
        p.equipped.chico = { hat = "hat_bombin" }
        p.name = "Billy el Rojo"
        p.options.scale, p.options.vsync, p.options.anim = 3, false, "fast"
        p.stats.games = 12
        p.pvp_best = 4
        p.daily.date = 20261209
        t.eq(Save.save_progress(p), true)
        local text = love.filesystem.read(TMP)
        t.truthy(text:find("^version=5\n"), text)
        t.truthy(text:find("\nname=Billy el Rojo\n", 1, true), "nombre")
        t.truthy(text:find("\nopt.scale=3\n", 1, true) and text:find("\nopt.vsync=0\n", 1, true), "opciones")
        t.eq(text:find("opt.hints", 1, true), nil, "lo que está por defecto no se escribe")
        local q = Save.load_progress()
        t.eq(q.best.chico, 5); t.eq(q.unlocked.hat_bombin, true); t.eq(q.equipped.chico.hat, "hat_bombin")
        t.eq(q.name, "Billy el Rojo")
        t.eq(q.options.scale, 3); t.eq(q.options.vsync, false); t.eq(q.options.anim, "fast")
        t.eq(q.options.hints, true)
        t.eq(q.stats.games, 12); t.eq(q.pvp_best, 4); t.eq(q.daily.date, 20261209)
    end)
end

function S.test_migracion_desde_v2()
    local v2 = "version=2\nbest.chico=7\nbest.tahur=3\nunlocked.hat_bombin=1\nequipped.hat=hat_bombin\n"
    with_tmp(v2, function()
        local p = Save.load_progress()
        t.eq(p.best.chico, 7); t.eq(p.best.tahur, 3)
        t.eq(p.unlocked.hat_bombin, true); t.eq(p.equipped.chico.hat, "hat_bombin")
        t.eq(p.name, nil, "sin nombre")
        t.eq(p.options.scale, Data.by_id.scale.default, "opciones por defecto")
        t.eq(p.pvp_best, 0); t.eq(next(p.stats), nil); t.eq(next(p.daily), nil)
        t.eq(love.filesystem.read(TMP), v2, "leer no reescribe")
        -- el primer guardado (cambiar el nombre) migra a v4 sin perder nada
        t.eq(Save.save_name("Billy"), true)
        local text = love.filesystem.read(TMP)
        t.truthy(text:find("^version=5\n"), text)
        local q = Save.load_progress()
        t.eq(q.best.chico, 7); t.eq(q.best.tahur, 3)
        t.eq(q.unlocked.hat_bombin, true); t.eq(q.equipped.chico.hat, "hat_bombin")
        t.eq(q.name, "Billy")
    end)
end

function S.test_opcion_desconocida_o_mala_solo_pierde_esa_opcion()
    with_tmp("version=3\nbest.chico=4\nopt.scale=9\nopt.zoom=2\nopt.anim=fast\nopt.hints=7\n", function()
        local p = Save.load_progress()
        t.eq(p.best.chico, 4, "el progreso se conserva")
        t.eq(p.options.scale, Data.by_id.scale.default)
        t.eq(p.options.anim, "fast")
        t.eq(p.options.hints, true)
        t.eq(p.options.zoom, nil)
    end)
end

function S.test_guardar_sin_campos_conserva_nombre_y_opciones()
    with_tmp(nil, function()
        Save.save_name("Billy")
        Save.save_options({ scale = 4 })
        -- las pantallas antiguas guardan solo best, unlocked y equipped
        t.eq(Save.save_progress({ best = { chico = 2 }, unlocked = {}, equipped = {} }), true)
        t.eq(Save.save_best("chico", 3), true)
        local p = Save.load_progress()
        t.eq(p.name, "Billy"); t.eq(p.options.scale, 4); t.eq(p.best.chico, 3)
        t.eq(Save.save_name("x"), false, "nombre inválido no se guarda")
        t.eq(Save.load_progress().name, "Billy")
        t.eq(pcall(Save.save_progress, { name = "a!" }), false, "save_progress rechaza el nombre")
    end)
end

-- Pantalla de opciones ----------------------------------------------------------------------

local function open_options()
    local v = setmetatable({}, { __index = OptionsView })
    v:enter(7)
    return v
end

local function select_row(v, id)
    for i, r in ipairs(OptionsView.choices()) do
        if r.id == id then v.sel = i return end
    end
    error("sin fila " .. id)
end

function S.test_opciones_cambian_se_aplican_y_se_guardan()
    with_tmp(nil, function()
        local v = open_options()
        local visible = 0
        for _, o in ipairs(Data.list) do
            if not o.hidden then visible = visible + 1 end -- el estado de la ventana no sale (Spec 015 R9.5)
        end
        t.eq(#OptionsView.choices(), visible + 2, "todas las opciones, el nombre y el servidor")
        select_row(v, "scale")
        v:keypressed("right")
        t.eq(v.opts.scale, 3)
        t.eq(Save.load_options().scale, 3, "guardada al momento")
        select_row(v, "anim")
        v:keypressed("return")
        t.eq(Settings.anim_speed(), Data.anim_speed.fast, "aplicada")
        select_row(v, "shake")
        for _ = 1, 10 do v:keypressed("left") end
        t.eq(Settings.shake_factor(), 0)
        -- al arrancar se leen las guardadas
        Settings.current = nil
        Settings.apply(Save.load_options())
        t.eq(Settings.get("scale"), 3); t.eq(Settings.get("anim"), "fast"); t.eq(Settings.get("shake"), 0)
        -- con el ratón: clic en la mitad derecha del valor sube
        select_row(v, "vol_sfx")
        local r = OptionsView.choices()[v.sel]
        v:keypressed("left")
        v:pointer_down(OptionsView.LIST.x + OptionsView.LIST.w - 2, r.y + 2)
        t.eq(v.opts.vol_sfx, 100)
    end)
end

function S.test_cambiar_el_nombre_en_opciones()
    with_tmp(nil, function()
        local v = open_options()
        select_row(v, "name")
        v:keypressed("return")
        t.eq(v:captures_text(), true, "escribiendo")
        v:textinput("Bi")
        v:textinput("-")
        v:keypressed("return")
        t.truthy(v.msg and v.msg:find("no válido", 1, true), "avisa: " .. tostring(v.msg))
        t.eq(v:captures_text(), true, "sigue escribiendo")
        v:keypressed("backspace")
        v:textinput("lly ñ")
        v:keypressed("return")
        t.eq(v:captures_text(), false)
        t.eq(Save.load_progress().name, "Billy ñ")
        -- Esc cancela sin guardar
        v:keypressed("return")
        v:textinput("zz")
        v:keypressed("escape")
        t.eq(v:captures_text(), false)
        t.eq(Save.load_progress().name, "Billy ñ")
        -- no se puede pasar del máximo
        v:start_edit()
        v.buffer = ""
        for _ = 1, 30 do v:textinput("a") end
        t.eq(#v.buffer, Data.name.max)
    end)
end

-- Letrero de la calle -----------------------------------------------------------------------

function S.test_letrero_con_teclas_directas()
    local ids = {}
    for _, m in ipairs(Street.MENU) do ids[m.id] = m.key end
    t.eq(ids.options, "o"); t.eq(ids.looks, "a"); t.eq(ids.armeria, "r"); t.eq(ids.credits, "c"); t.eq(ids.quit, "s")
    local expect = { o = OptionsView, a = Cosmetics, c = Credits }
    for key, screen in pairs(expect) do
        local v = setmetatable({}, { __index = Street })
        v:enter(7)
        local last = capture(function() v:keypressed(key) end)
        t.truthy(last and last.screen == screen, "tecla " .. key)
        t.eq(last.args[1], 7, "lleva la semilla")
    end
    -- Salir: sin cerrar el ejecutor de pruebas
    local quit = love.event.quit
    local asked
    love.event.quit = function(code) asked = code end
    local v = setmetatable({}, { __index = Street })
    v:enter(7)
    local ok, err = pcall(function() v:keypressed("s") end)
    love.event.quit = quit
    if not ok then error(err, 0) end
    t.eq(asked, 0, "sale")
    -- con el ratón y nunca mientras camina
    v = setmetatable({}, { __index = Street })
    v:enter(7)
    local r = Street.menu_rect(4)
    local last = capture(function() v:mousepressed((r.x + 2) * 2, (r.y + 2) * 2, 1) end)
    t.truthy(last and last.screen == Credits, "clic en Créditos")
    v:keypressed("return")
    last = capture(function() v:keypressed("o") end)
    t.eq(last, nil, "andando no abre el menú")
end

function S.test_las_pantallas_del_letrero_vuelven_a_la_calle()
    with_tmp(nil, function()
        local o = open_options()
        local last = capture(function() o:keypressed("backspace") end)
        t.eq(last.screen, Street); t.eq(last.args[1], 7)
        local c = setmetatable({}, { __index = Credits })
        c:enter(7)
        last = capture(function() c:keypressed("c") end)
        t.eq(last.screen, Street)
        local a = setmetatable({}, { __index = Cosmetics })
        a:enter(7, "revolver", nil, "street")
        last = capture(function() a:keypressed("a") end)
        t.eq(last.screen, Street, "aspectos desde la calle vuelve a la calle")
        a:enter(7, "revolver")
        last = capture(function() a:keypressed("a") end)
        t.eq(last.screen, require("src.ui.select"), "desde la selección sigue volviendo a ella")
    end)
end

return S
