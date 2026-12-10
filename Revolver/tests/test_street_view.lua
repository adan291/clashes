-- La calle (Spec 007 R1.1 y R1.2): elegir saloon con teclado y ratón, caminar, abrir las puertas
-- y entrar. Sin ventana: no se dibuja; el sonido no suena (Sfx.play sin audio no hace nada).
local t = require("tests.t")
local Screens = require("src.ui.screens")
local Street = require("src.ui.street_view")
local Sfx = require("src.ui.sfx")
local Music = require("src.data.music")

local S = {}

local function open()
    local v = setmetatable({}, { __index = Street })
    v:enter(7)
    return v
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

local function run_until_done(v)
    for _ = 1, 60 * 20 do
        if v.phase == "done" then return end
        v:update(1 / 60)
    end
end

function S.test_empieza_quieta_con_el_primer_saloon()
    local v = open()
    t.eq(v.sel, 1)
    t.eq(v.phase, "idle")
    t.eq(v.px, Street.START_X)
end

function S.test_izquierda_y_derecha_eligen_saloon_sin_salirse()
    local v = open()
    v:keypressed("right")
    t.eq(v.sel, 2)
    v:keypressed("right")
    t.eq(v.sel, 2)
    v:keypressed("left")
    t.eq(v.sel, 1)
    v:keypressed("left")
    t.eq(v.sel, 1)
end

function S.test_el_raton_elige_y_un_clic_hace_caminar()
    local v = open()
    -- Ventana de 1280x720 (escala 2): el centro de La Horca en el lienzo es (488, 200).
    local b = Street.BUILDINGS[2]
    v:mousemoved(b.cx * 2, 200 * 2)
    t.eq(v.sel, 2)
    t.eq(v.phase, "idle")
    v:mousepressed(b.cx * 2, 200 * 2, 1)
    t.eq(v.phase, "walk")
    v:mousepressed(0, 0, 1) -- fuera de las fachadas no cambia nada
    t.eq(v.sel, 2)
end

function S.test_clic_fuera_de_las_fachadas_no_hace_nada()
    local v = open()
    v:mousepressed(Street.START_X * 2, 200 * 2, 1) -- el callejón
    t.eq(v.phase, "idle")
end

function S.test_intro_camina_abre_las_puertas_y_entra()
    local v = open()
    v:keypressed("right")
    v:keypressed("return")
    t.eq(v.phase, "walk")
    local seen = { walk = true }
    local last = capture(function()
        for _ = 1, 60 * 20 do
            if v.phase == "done" then return end
            v:update(1 / 60)
            seen[v.phase] = true
        end
    end)
    t.truthy(seen.walk and seen.open and seen.enter, "pasa por caminar, abrir y entrar")
    t.eq(v.door, 1, "las puertas acaban abiertas")
    t.truthy(last, "cambia de pantalla")
    -- Sin nombre guardado, la puerta de La Horca lleva a pedirlo (Spec 007 R5.1).
    t.eq(last.screen, require("src.ui.horca_view").entry_screen())
    t.eq(last.args[1], 7, "lleva la semilla")
end

function S.test_camina_hasta_la_puerta_y_con_la_velocidad_de_los_datos()
    local v = open()
    v:keypressed("return") -- Polvorín, a la izquierda
    local target = Street.door_x(1)
    local frames = 0
    capture(function()
        while v.phase == "walk" do
            v:update(1 / 60)
            frames = frames + 1
        end
    end)
    t.eq(v.px, target)
    local expected = (Street.START_X - target) / Street.TIMING.speed
    t.truthy(math.abs(frames / 60 - expected) < 0.05, "tarda distancia / velocidad")
    t.truthy(v:flip(), "mira a la izquierda")
end

function S.test_sin_entrada_mientras_camina()
    local v = open()
    v:keypressed("return")
    v:keypressed("right")
    t.eq(v.sel, 1, "no cambia de saloon andando")
    v:update(0.1)
    local x = v.px
    v:keypressed("return")
    v:update(0.1)
    t.truthy(v.px < x, "sigue andando hacia la puerta")
end

function S.test_sonidos_y_musica()
    t.truthy(Street.music_key and Music.screens[Street.music_key], "pista de la pantalla")
    for _, name in ipairs(Sfx.SYNTH) do
        local s = Sfx.samples(name)
        t.truthy(#s > Sfx.RATE * 0.05, name .. " dura algo")
        local peak = 0
        for _, v in ipairs(s) do
            t.truthy(v >= -1 and v <= 1, name .. " fuera de rango")
            peak = math.max(peak, math.abs(v))
        end
        t.truthy(peak > 0.05, name .. " suena")
    end
end

return S
