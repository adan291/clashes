-- Spec 015, tarea 12 (R9): ajustes de pantalla. Escala entera y libre del lienzo, ratón traducido
-- (también en las bandas), opciones nuevas en el archivo de opciones, tamaño guardado que no cabe y
-- lo que se pone en la ventana (con una love.window falsa: en --test no hay ventana).
local t = require("tests.t")
local Canvas = require("src.ui.canvas")
local Screen = require("src.ui.screen")
local Screens = require("src.ui.screens")
local Settings = require("src.settings")
local Save = require("src.save")
local Data = require("src.data.options")
local S = {}

-- Escala del lienzo ------------------------------------------------------------------------------

function S.test_escala_entera_en_los_tres_tamanos()
    local sc, ox, oy = Canvas.layout(1280, 720, true)
    t.eq(sc, 2); t.eq(ox, 0); t.eq(oy, 0)
    sc, ox, oy = Canvas.layout(1920, 1080, true)
    t.eq(sc, 3); t.eq(ox, 0); t.eq(oy, 0)
    sc, ox, oy = Canvas.layout(1366, 768, true)
    t.eq(sc, 2); t.eq(ox, 43); t.eq(oy, 24)
end

function S.test_escala_libre_en_los_tres_tamanos()
    local sc, ox, oy = Canvas.layout(1280, 720, false)
    t.eq(sc, 2); t.eq(ox, 0); t.eq(oy, 0)
    sc, ox, oy = Canvas.layout(1920, 1080, false)
    t.eq(sc, 3); t.eq(ox, 0); t.eq(oy, 0)
    -- 1366x768 no es entero: sube a 768/360 (la altura manda) y solo sobra ancho
    sc, ox, oy = Canvas.layout(1366, 768, false)
    t.near(sc, 768 / 360, 1e-9)
    t.eq(ox, math.floor((1366 - 640 * sc) / 2)); t.eq(oy, 0)
    t.truthy(640 * sc <= 1366 and 360 * sc <= 768 + 1e-9, "cabe")
    -- misma proporción que el lienzo: nunca se deforma
    t.near(640 * sc / (360 * sc), 640 / 360, 1e-9)
end

function S.test_la_opcion_decide_la_escala_por_defecto()
    Settings.current = nil
    local sc = Canvas.layout(1366, 768)
    t.truthy(sc > 2 and sc < 2.2, "libre por defecto: " .. sc)
    Settings.current = Settings.normalize({ pixel_exact = true })
    sc = Canvas.layout(1366, 768)
    Settings.current = nil
    t.eq(sc, 2, "Píxel exacto: escala entera")
end

-- Ratón -------------------------------------------------------------------------------------------

function S.test_to_canvas_bordes_y_bandas_con_escala_entera()
    -- 1366x768 con escala 2: 43 px de banda a cada lado y 24 arriba y abajo
    local x, y, inside = Canvas.to_canvas(43, 24, 1366, 768, true)
    t.eq(x, 0); t.eq(y, 0); t.truthy(inside)
    x, y, inside = Canvas.to_canvas(43 + 1279, 24 + 719, 1366, 768, true)
    t.eq(x, 639); t.eq(y, 359); t.truthy(inside)
    x, y, inside = Canvas.to_canvas(42, 100, 1366, 768, true)
    t.eq(x, -1); t.eq(inside, false)
    x, y, inside = Canvas.to_canvas(43 + 1280, 100, 1366, 768, true)
    t.eq(x, 640); t.eq(inside, false)
    x, y, inside = Canvas.to_canvas(100, 23, 1366, 768, true)
    t.eq(y, -1); t.eq(inside, false)
    x, y, inside = Canvas.to_canvas(100, 24 + 720, 1366, 768, true)
    t.eq(y, 360); t.eq(inside, false)
end

function S.test_to_canvas_bordes_y_bandas_con_escala_libre()
    local sc, ox, oy = Canvas.layout(1366, 768, false)
    local x, y, inside = Canvas.to_canvas(ox, oy, 1366, 768, false)
    t.eq(x, 0); t.eq(y, 0); t.truthy(inside)
    x, y, inside = Canvas.to_canvas(1365, 767, 1366, 768, false)
    t.eq(y, 359); t.truthy(x <= 639 and inside, "último píxel de la ventana")
    x, y, inside = Canvas.to_canvas(ox - 1, 100, 1366, 768, false)
    t.eq(inside, false, "un píxel a la izquierda del lienzo")
    -- 1920x1080 es entero también en libre
    x, y, inside = Canvas.to_canvas(1919, 1079, 1920, 1080, false)
    t.eq(x, 639); t.eq(y, 359); t.truthy(inside)
    -- una ventana más ancha deja bandas a los lados también en libre
    x, y, inside = Canvas.to_canvas(10, 100, 2560, 1080, false)
    t.eq(inside, false)
    x, y, inside = Canvas.to_canvas(2560 - 10, 100, 2560, 1080, false)
    t.eq(inside, false)
end

-- Todo píxel de ventana dentro del lienzo vuelve al píxel de lienzo que lo contiene, con escala libre.
function S.test_to_canvas_ida_y_vuelta_con_escala_libre()
    local rng = love.math.newRandomGenerator(15)
    for _ = 1, 500 do
        local w, h = rng:random(640, 3840), rng:random(360, 2160)
        local sc, ox, oy = Canvas.layout(w, h, false)
        local cx, cy = rng:random(0, 639), rng:random(0, 359)
        local px, py = ox + (cx + 0.5) * sc, oy + (cy + 0.5) * sc -- el centro del píxel del lienzo
        local rx, ry, inside = Canvas.to_canvas(px, py, w, h, false)
        t.eq(rx, cx, "x en " .. w .. "x" .. h); t.eq(ry, cy, "y en " .. w .. "x" .. h); t.truthy(inside)
    end
end

function S.test_clic_en_las_bandas_no_llega_a_la_pantalla()
    local hits = {}
    local screen = { mousepressed = function(_, x, y, b) hits[#hits + 1] = { x, y, b } end }
    Screens.push(screen)
    Canvas.test_window = { w = 1366, h = 768 }
    Settings.current = Settings.normalize({ pixel_exact = true }) -- con bandas en los cuatro lados
    local ok, err = pcall(function()
        Screens.mousepressed(10, 300, 1)  -- banda izquierda
        Screens.mousepressed(1360, 300, 1) -- banda derecha
        Screens.mousepressed(300, 5, 1)   -- banda de arriba
        Screens.mousepressed(300, 760, 1) -- banda de abajo
        t.eq(#hits, 0, "las bandas no hacen nada")
        Screens.mousepressed(700, 400, 1) -- dentro del lienzo
        t.eq(#hits, 1)
    end)
    Canvas.test_window = nil
    Settings.current = nil
    Screens.pop()
    if not ok then error(err, 0) end
end

-- Ventana -----------------------------------------------------------------------------------------

function S.test_tamano_guardado_que_cabe_se_usa()
    local o = Settings.normalize({ win_w = 1000, win_h = 600, win_x = 200, win_y = 100, win_max = true })
    local p = Screen.pick(o, 1920, 1080)
    t.eq(p.w, 1000); t.eq(p.h, 600); t.eq(p.x, 200); t.eq(p.y, 100); t.eq(p.maximized, true)
end

function S.test_tamano_guardado_que_no_cabe_vuelve_al_de_la_escala()
    -- más grande que el escritorio: el de la escala por defecto (x2)
    local o = Settings.normalize({ win_w = 3000, win_h = 2000, win_x = 10, win_y = 10 })
    local p = Screen.pick(o, 1920, 1080)
    t.eq(p.w, 1280); t.eq(p.h, 720); t.eq(p.x, nil, "centrada")
    -- el monitor es más pequeño que antes
    p = Screen.pick(Settings.normalize({ win_w = 1920, win_h = 1080 }), 1366, 768)
    t.eq(p.w, 1280); t.eq(p.h, 720)
    -- sin tamaño guardado
    p = Screen.pick(Settings.normalize({ scale = 3 }), 1920, 1080)
    t.eq(p.w, 1920); t.eq(p.h, 1080)
    -- la escala por defecto tampoco cabe: la mayor que cabe
    p = Screen.pick(Settings.normalize({ scale = 4 }), 1920, 1080)
    t.eq(p.w, 1920); t.eq(p.h, 1080)
    p = Screen.pick(Settings.normalize({ scale = 3 }), 1366, 768)
    t.eq(p.w, 1280); t.eq(p.h, 720)
    -- menos que el lienzo no vale
    t.eq(Screen.fits(639, 360, 1920, 1080), false)
end

function S.test_posicion_que_no_cabe_se_centra_pero_el_tamano_se_guarda()
    local o = Settings.normalize({ win_w = 1000, win_h = 600, win_x = 1500, win_y = 100 })
    local p = Screen.pick(o, 1920, 1080)
    t.eq(p.w, 1000); t.eq(p.h, 600); t.eq(p.x, nil); t.eq(p.y, nil)
end

local function fake_window(desktop_w, desktop_h)
    local w = { calls = {}, mode = { 1280, 720, { fullscreen = false } }, maximized = false, pos = { 100, 50, 1 } }
    local function log(...) w.calls[#w.calls + 1] = { ... } end
    function w.getDisplayCount() return 1 end
    function w.getDesktopDimensions() return desktop_w, desktop_h end
    function w.setMode(width, height, flags)
        log("setMode", width, height, flags)
        w.mode = { width, height, { fullscreen = flags.fullscreen } }
        w.maximized = false
        return true
    end
    function w.setFullscreen(on, kind) log("setFullscreen", on, kind); w.mode[3].fullscreen = on; return true end
    function w.setVSync(v) log("setVSync", v) end
    function w.maximize() log("maximize"); w.maximized = true end
    function w.isMaximized() return w.maximized end
    function w.getMode() return w.mode[1], w.mode[2], w.mode[3] end
    function w.getPosition() return w.pos[1], w.pos[2], w.pos[3] end
    return w
end

local function with_window(win, f)
    local old = love.window
    love.window = win
    Screen.reset()
    Settings.current = nil
    local ok, err = pcall(f)
    love.window = old
    Screen.reset()
    Settings.current = nil
    if not ok then error(err, 0) end
end

function S.test_arranque_pone_la_ventana_guardada_redimensionable()
    local win = fake_window(1920, 1080)
    with_window(win, function()
        Settings.apply({ win_w = 1000, win_h = 600, win_x = 200, win_y = 100, win_max = true, vsync = false })
        local c = win.calls[1]
        t.eq(c[1], "setMode"); t.eq(c[2], 1000); t.eq(c[3], 600)
        t.eq(c[4].resizable, true); t.eq(c[4].minwidth, 640); t.eq(c[4].minheight, 360)
        t.eq(c[4].fullscreen, false); t.eq(c[4].fullscreentype, "desktop"); t.eq(c[4].vsync, 0)
        t.eq(c[4].x, 200); t.eq(c[4].y, 100); t.eq(c[4].centered, false)
        t.eq(win.calls[2][1], "maximize")
        t.eq(#win.calls, 2)
    end)
end

function S.test_arranque_con_tamano_que_no_cabe_usa_la_escala()
    local win = fake_window(1366, 768)
    with_window(win, function()
        Settings.apply({ win_w = 1920, win_h = 1080, win_x = 0, win_y = 0, scale = 2 })
        local c = win.calls[1]
        t.eq(c[2], 1280); t.eq(c[3], 720); t.eq(c[4].centered, true); t.eq(c[4].x, nil)
    end)
end

function S.test_cambiar_otra_opcion_no_toca_la_ventana()
    local win = fake_window(1920, 1080)
    with_window(win, function()
        Settings.apply({ win_w = 1000, win_h = 600 })
        local n = #win.calls
        -- quien llama (Opciones) trae su copia con el tamaño de ventana viejo
        Settings.current.win_w, Settings.current.win_h = 1200, 700 -- lo que apuntó track
        Settings.apply({ vol_music = 50, pixel_exact = false, win_w = 1000, win_h = 600 })
        t.eq(#win.calls, n, "ni setMode ni nada")
        t.eq(Settings.current.win_w, 1200, "el estado de la ventana manda sobre la copia")
        t.eq(Settings.current.pixel_exact, false)
    end)
end

function S.test_sincronia_y_escala_cambian_la_ventana()
    local win = fake_window(1920, 1080)
    with_window(win, function()
        Settings.apply({})
        local n = #win.calls
        Settings.apply({ vsync = false })
        t.eq(#win.calls, n + 1); t.eq(win.calls[n + 1][1], "setVSync"); t.eq(win.calls[n + 1][2], 0)
        Settings.apply({ vsync = false, scale = 3 })
        local c = win.calls[n + 2]
        t.eq(c[1], "setMode"); t.eq(c[2], 1920); t.eq(c[3], 1080); t.eq(c[4].resizable, true)
        t.eq(#win.calls, n + 2)
    end)
end

function S.test_f11_alterna_pantalla_completa_y_vuelve_la_ventana_de_antes()
    local win = fake_window(1920, 1080)
    with_window(win, function()
        Settings.apply({ win_w = 1000, win_h = 600, win_x = 200, win_y = 100 })
        win.pos = { 200, 100, 1 }
        Settings.track_window()
        t.eq(Settings.current.win_w, 1000)
        local n = #win.calls
        local o = Settings.toggle_fullscreen()
        t.eq(o.fullscreen, true)
        t.eq(win.calls[n + 1][1], "setFullscreen"); t.eq(win.calls[n + 1][2], true); t.eq(win.calls[n + 1][3], "desktop")
        -- en pantalla completa la ventana mide como el escritorio: no se apunta como tamaño de ventana
        win.mode = { 1920, 1080, { fullscreen = true } }
        Settings.track_window()
        t.eq(Settings.current.win_w, 1000); t.eq(Settings.current.fullscreen, true)
        o = Settings.toggle_fullscreen()
        t.eq(o.fullscreen, false)
        local c = win.calls[n + 2]
        t.eq(c[1], "setMode"); t.eq(c[2], 1000); t.eq(c[3], 600); t.eq(c[4].fullscreen, false)
        t.eq(c[4].x, 200); t.eq(c[4].y, 100)
        t.eq(#win.calls, n + 2)
    end)
end

function S.test_la_pantalla_completa_de_opciones_usa_el_mismo_camino()
    local win = fake_window(1920, 1080)
    with_window(win, function()
        Settings.apply({})
        local n = #win.calls
        Settings.apply({ fullscreen = true })
        t.eq(win.calls[n + 1][1], "setFullscreen"); t.eq(win.calls[n + 1][2], true)
        Settings.apply({ fullscreen = true, vol_sfx = 20 })
        t.eq(#win.calls, n + 1, "sin cambios no hay llamadas")
    end)
end

function S.test_track_apunta_tamano_posicion_y_maximizada()
    local win = fake_window(1920, 1080)
    with_window(win, function()
        Settings.apply({})
        win.mode = { 1100, 650, { fullscreen = false } }
        win.pos = { -5, 40, 2 }
        Settings.track_window()
        local o = Settings.current
        t.eq(o.win_w, 1100); t.eq(o.win_h, 650); t.eq(o.win_x, 0, "sin negativos"); t.eq(o.win_y, 40)
        t.eq(o.win_display, 2); t.eq(o.win_max, false)
        -- maximizada: se recuerda que lo está, pero el tamaño de antes se conserva
        win.maximized = true
        win.mode = { 1920, 1040, { fullscreen = false } }
        Settings.track_window()
        t.eq(o.win_max, true); t.eq(o.win_w, 1100); t.eq(o.win_h, 650)
    end)
end

-- Opciones ----------------------------------------------------------------------------------------

local TMP = "test_ajustes_pantalla_tmp.txt"
local function with_tmp(content, f)
    love.filesystem.remove(TMP)
    if content then assert(love.filesystem.write(TMP, content)) end
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

function S.test_opciones_nuevas_valores_por_defecto()
    local d = Settings.defaults()
    t.eq(d.pixel_exact, false, "Píxel exacto no por defecto: el juego llena la pantalla")
    t.eq(d.win_w, 0); t.eq(d.win_h, 0); t.eq(d.win_max, false); t.eq(d.win_display, 1)
    t.eq(Data.by_id.pixel_exact.hidden, nil)
    for _, id in ipairs(Data.window_ids) do t.eq(Data.by_id[id].hidden, true, id) end
end

function S.test_opciones_nuevas_se_escriben_y_se_leen()
    with_tmp(nil, function()
        local p = Save.empty_progress()
        p.options.pixel_exact = true
        p.options.fullscreen = true
        p.options.win_w, p.options.win_h, p.options.win_x, p.options.win_y = 1366, 700, 12, 34
        p.options.win_display, p.options.win_max = 2, true
        t.eq(Save.save_progress(p), true)
        local text = love.filesystem.read(TMP)
        for _, line in ipairs({ "opt.pixel_exact=1", "opt.fullscreen=1", "opt.win_w=1366", "opt.win_h=700",
            "opt.win_x=12", "opt.win_y=34", "opt.win_display=2", "opt.win_max=1" }) do
            t.truthy(text:find("\n" .. line .. "\n", 1, true), line .. " en " .. text)
        end
        local q = Save.load_options()
        t.eq(q.pixel_exact, true); t.eq(q.fullscreen, true)
        t.eq(q.win_w, 1366); t.eq(q.win_h, 700); t.eq(q.win_x, 12); t.eq(q.win_y, 34)
        t.eq(q.win_display, 2); t.eq(q.win_max, true)
        -- lo que está por defecto no se escribe
        p.options = Settings.defaults()
        Save.save_progress(p)
        t.eq(love.filesystem.read(TMP):find("opt.win", 1, true), nil)
        t.eq(love.filesystem.read(TMP):find("opt.pixel_exact", 1, true), nil)
    end)
end

function S.test_opciones_de_ventana_no_validas_toman_el_valor_por_defecto()
    with_tmp("version=4\nopt.win_w=99999\nopt.win_display=0\nopt.pixel_exact=2\nopt.win_max=1\n", function()
        local q = Save.load_options()
        t.eq(q.win_w, 0, "fuera de rango"); t.eq(q.win_display, 1); t.eq(q.pixel_exact, false)
        t.eq(q.win_max, true, "lo válido se conserva")
    end)
end

function S.test_f11_no_choca_con_ninguna_tecla_de_la_lista()
    t.eq(Data.fullscreen_key, "f11")
    local count = 0
    for _, k in ipairs(Data.keys) do
        if k[2]:lower():find("f11", 1, true) then
            count = count + 1
            t.eq(k[3], "pantalla completa", "la única fila con F11")
        end
    end
    t.eq(count, 1)
end

function S.test_las_opciones_ocultas_no_salen_en_la_pantalla()
    local OptionsView = require("src.ui.options_view")
    local visible = 0
    for _, o in ipairs(Data.list) do
        if not o.hidden then visible = visible + 1 end
    end
    t.eq(#OptionsView.choices(), visible + 2, "las visibles, el nombre y el servidor")
    local seen = {}
    for _, r in ipairs(OptionsView.choices()) do seen[r.id] = true end
    t.truthy(seen.pixel_exact, "Píxel exacto sale")
    t.eq(seen.win_w, nil)
end

return S
