-- Música de fondo. Cada pantalla declara su clave (`music_key`, texto o función(self) que puede
-- devolver nil para no cambiar nada); Screens avisa de la pantalla activa (`on_screen`) y aquí se
-- elige la pista de src/data/music.lua. Fundido entre pistas, bucle y silencio con M.
-- Sin audio por defecto: solo `start()` (lo llama main.lua en modo juego) crea fuentes.
-- --test y --sim no lo llaman, así que no cargan audio (R5.6).
local Data = require("src.data.music")
local Save = require("src.save")
local Sfx = require("src.ui.sfx")

local M = {}

M.enabled = false
M.muted = false        -- música silenciada
M.wanted = nil         -- id de la pista que debe sonar (se anota aunque no haya audio)
M.factory = nil        -- function(ruta, pista) -> fuente; en pruebas se sustituye

local voices = {}      -- { id, src, level (0..1), goal (0 o 1), track }

local function default_factory(path)
    return love.audio.newSource(path, "stream")
end

-- Pista de una clave de pantalla, o nil.
function M.track_for(key)
    return Data.screens[key]
end

-- Clave de una pantalla (puede ser nil).
function M.key_of(screen)
    local k = screen and screen.music_key
    if type(k) == "function" then k = k(screen) end
    return k
end

local function apply_volume(v)
    if v.src then v.src:setVolume(M.muted and 0 or v.level * v.track.volume * M.volume) end
end

-- Volumen de la música de las opciones (0 a 1), encima del de cada pista (Spec 007 R2.2).
M.volume = 1

function M.set_volume(x)
    M.volume = math.max(0, math.min(1, x))
    for _, v in ipairs(voices) do apply_volume(v) end
end

local function open(id)
    local track = Data.tracks[id]
    local ok, src = pcall(M.factory, Data.DIR .. track.file, track)
    if not ok or not src then
        print("Música " .. id .. ": no se pudo cargar (" .. tostring(src) .. ")")
        return nil
    end
    src:setLooping(track.loop ~= false)
    local v = { id = id, src = src, level = 0, goal = 1, track = track }
    apply_volume(v)
    src:play()
    return v
end

-- Pide la pista `id` (nil = silencio). La anterior baja y la nueva sube a la vez.
function M.set_track(id)
    if id == M.wanted then return end
    assert(id == nil or Data.tracks[id], "pista desconocida: " .. tostring(id))
    M.wanted = id
    if not M.enabled then return end
    for _, v in ipairs(voices) do v.goal = 0 end
    if id then
        local v = open(id)
        if v then voices[#voices + 1] = v end
    end
end

-- Aviso de Screens: pantalla activa. Sin clave no cambia nada (p. ej. la recarga sobre el duelo).
function M.on_screen(screen)
    local key = M.key_of(screen)
    if not key then return end
    local id = Data.screens[key]
    assert(id, "clave de música desconocida: " .. tostring(key))
    M.set_track(id)
end

function M.update(dt)
    for i = #voices, 1, -1 do
        local v = voices[i]
        local secs = (v.goal == 1 and v.track.fade) or Data.fade
        local step = dt / math.max(secs, 0.001)
        if v.level < v.goal then v.level = math.min(v.goal, v.level + step)
        elseif v.level > v.goal then v.level = math.max(v.goal, v.level - step) end
        apply_volume(v)
        if (v.goal == 0 and v.level <= 0) or not v.src:isPlaying() then
            v.src:stop()
            table.remove(voices, i)
        end
    end
end

-- Volumen efectivo de la pista que suena ahora (para pruebas); 0 si no hay.
function M.level()
    local top = voices[#voices]
    return top and top.level * top.track.volume or 0
end

function M.voice_count() return #voices end

local function save_prefs()
    Save.save_prefs({ mute_music = M.muted, mute_sfx = Sfx.muted })
end

function M.set_muted(on)
    M.muted = on and true or false
    for _, v in ipairs(voices) do apply_volume(v) end
    save_prefs()
end

function M.set_sfx_muted(on)
    Sfx.muted = on and true or false
    save_prefs()
end

-- Devuelve true si la tecla era de silencio (y la consume).
function M.keypressed(key)
    if key == Data.keys.music then
        M.set_muted(not M.muted)
        return true
    elseif key == Data.keys.sfx then
        M.set_sfx_muted(not Sfx.muted)
        return true
    end
    return false
end

-- Activa el audio y lee la preferencia guardada. Solo en modo juego.
function M.start(factory)
    M.factory = factory or default_factory
    local p = Save.load_prefs()
    M.muted = p.mute_music
    Sfx.muted = p.mute_sfx
    M.enabled = true
end

-- Para pruebas: vuelve al estado sin audio.
function M.reset()
    for _, v in ipairs(voices) do v.src:stop() end
    voices = {}
    M.enabled, M.muted, M.wanted, M.factory = false, false, nil, nil
    M.volume = 1
    Sfx.muted = false
end

return M
