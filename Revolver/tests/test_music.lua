-- Música (Spec 006, tarea 6): datos válidos por pantalla, fundido, silencio y preferencia.
-- Usa fuentes falsas: en las pruebas no se carga audio real (R5.6).
local t = require("tests.t")
local Data = require("src.data.music")
local Music = require("src.ui.music")
local Sfx = require("src.ui.sfx")
local Save = require("src.save")
local Screens = require("src.ui.screens")

local S = {}

local PREFS = "test_prefs_tmp.txt"

local function fake_source()
    local s = { volume = 0, playing = false, looping = false }
    function s:setVolume(v) self.volume = v end
    function s:setLooping(b) self.looping = b end
    function s:play() self.playing = true end
    function s:stop() self.playing = false end
    function s:isPlaying() return self.playing end
    return s
end

-- Ejecuta f con música simulada y archivo de preferencias temporal; deja todo como estaba.
local function with_music(f)
    love.filesystem.remove(PREFS)
    Save.set_prefs_file(PREFS)
    local made = {}
    Music.reset()
    Music.start(function(path)
        local s = fake_source()
        s.path = path
        made[#made + 1] = s
        return s
    end)
    local ok, err = pcall(f, made)
    Music.reset()
    Save.set_prefs_file()
    love.filesystem.remove(PREFS)
    if not ok then error(err, 0) end
end

function S.test_cada_pantalla_tiene_pista_valida()
    local n = 0
    for key, id in pairs(Data.screens) do
        local track = Data.tracks[id]
        t.truthy(track ~= nil, "la pantalla " .. key .. " apunta a una pista que no existe: " .. tostring(id))
        t.truthy(love.filesystem.getInfo(Data.DIR .. track.file, "file") ~= nil, "falta el archivo de " .. id)
        t.truthy(track.volume > 0 and track.volume <= 0.5, "volumen de " .. id .. " fuera de (0, 0,5]: por debajo de los efectos")
        n = n + 1
    end
    for _, key in ipairs({ "select", "load", "duel", "boss", "reward", "event", "win", "lose" }) do
        t.truthy(Data.screens[key] ~= nil, "pantalla sin pista: " .. key)
    end
    t.truthy(Data.fade > 0, "fundido")
    t.eq(n, 8, "pantallas con pista")
end

function S.test_las_pantallas_declaran_clave_valida()
    local mods = { "select", "load_view", "duel_view", "event_view", "reward", "final" }
    for _, name in ipairs(mods) do
        local m = require("src.ui." .. name)
        t.truthy(m.music_key ~= nil, name .. " sin music_key")
        if type(m.music_key) == "string" then
            t.truthy(Data.screens[m.music_key] ~= nil, name .. ": clave desconocida")
        end
    end
    t.eq(require("src.ui.duel_view").music_key({ run = { opponent = { boss = true } } }), "boss")
    t.eq(require("src.ui.duel_view").music_key({ run = { opponent = {} } }), "duel")
    t.eq(require("src.ui.load_view").music_key({ reload = true }), nil, "la recarga no cambia la música")
    t.eq(require("src.ui.load_view").music_key({}), "load")
end

function S.test_sin_start_no_se_carga_audio()
    Music.reset()
    local called = false
    Music.factory = function() called = true end
    Music.set_track("duelo")
    t.eq(called, false, "no debe abrir fuentes sin start()")
    t.eq(Music.wanted, "duelo", "pero anota la pista")
    Music.reset()
end

function S.test_fundido_entre_pistas_y_bucle()
    with_music(function(made)
        Music.set_track("seleccion")
        t.eq(#made, 1)
        t.eq(made[1].looping, true, "bucle")
        t.eq(made[1].volume, 0, "entra desde silencio")
        Music.update(Data.fade / 2)
        t.near(made[1].volume, Data.tracks.seleccion.volume / 2, 1e-6, "a mitad del fundido")
        Music.update(Data.fade)
        t.near(made[1].volume, Data.tracks.seleccion.volume, 1e-6, "volumen completo")
        Music.set_track("duelo")
        t.eq(#made, 2)
        Music.update(Data.fade / 2)
        t.truthy(made[1].volume < Data.tracks.seleccion.volume and made[1].volume > 0, "la anterior baja")
        t.truthy(made[2].volume > 0, "la nueva sube")
        Music.update(Data.fade * 2)
        t.eq(made[1].playing, false, "la anterior se detiene")
        t.eq(Music.voice_count(), 1)
        Music.set_track("duelo")
        t.eq(#made, 2, "misma pista: no se reinicia")
    end)
end

function S.test_remates_sin_bucle()
    with_music(function(made)
        Music.set_track("derrota")
        t.eq(made[1].looping, false)
    end)
end

function S.test_pantallas_avisan_a_la_musica()
    with_music(function(made)
        local old = Screens.on_change
        Screens.on_change = Music.on_screen
        local a = { music_key = "select" }
        local b = { music_key = "duel" }
        local reload = { music_key = function() return nil end }
        Screens.push(a)
        t.eq(Music.wanted, "seleccion")
        Screens.switch(b)
        t.eq(Music.wanted, "duelo")
        Screens.push(reload)
        t.eq(Music.wanted, "duelo", "sin clave no cambia")
        Screens.pop()
        Screens.pop()
        Screens.on_change = old
    end)
end

function S.test_tecla_m_silencia_y_se_guarda()
    with_music(function(made)
        Music.set_track("seleccion")
        Music.update(Data.fade * 2)
        t.truthy(made[1].volume > 0)
        t.eq(Music.keypressed("m"), true)
        t.eq(made[1].volume, 0, "silenciada")
        t.eq(Sfx.muted, false, "los efectos siguen")
        t.eq(Save.load_prefs().mute_music, true, "guardada")
        t.eq(Save.load_prefs().mute_sfx, false)
        Music.keypressed("m")
        t.truthy(made[1].volume > 0, "vuelve")
        t.eq(Save.load_prefs().mute_music, false)
    end)
end

function S.test_tecla_n_silencia_efectos_y_se_guarda()
    with_music(function()
        t.eq(Music.keypressed("n"), true)
        t.eq(Sfx.muted, true)
        t.eq(Music.muted, false, "la música sigue")
        t.eq(Save.load_prefs().mute_sfx, true)
        t.eq(Music.keypressed("x"), false, "otras teclas no se consumen")
        -- start() lee la preferencia guardada
        Music.reset()
        Music.start(function() return fake_source() end)
        t.eq(Sfx.muted, true, "preferencia leída al arrancar")
    end)
end

function S.test_preferencias_malas_dan_valores_por_defecto()
    love.filesystem.remove(PREFS)
    Save.set_prefs_file(PREFS)
    local ok, err = pcall(function()
        local p = Save.load_prefs()
        t.eq(p.mute_music, false)
        t.eq(p.mute_sfx, false)
        assert(love.filesystem.write(PREFS, "basura\nmute_music=7\n=\nmute_sfx=1\n"))
        p = Save.load_prefs()
        t.eq(p.mute_music, false, "valor no válido ignorado")
        t.eq(p.mute_sfx, true, "línea válida leída")
    end)
    Save.set_prefs_file()
    love.filesystem.remove(PREFS)
    if not ok then error(err, 0) end
end

return S
