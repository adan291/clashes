-- Sonido. `cue` decide qué suena para cada evento de las reglas (sin love.*, se prueba).
-- `generate` prepara cada sonido: si existe assets/sfx/<nombre>.ogg (o .wav) lo carga
-- (packs CC0, origen en assets/LICENSES.md); si no, o si falla, usa la síntesis de abajo.
-- `play` los reproduce. Sin audio (--test, --sim) no hace nada.
local M = {}

M.RATE = 44100
M.NAMES = { "shot", "click", "tick", "stop", "shield", "load", "ui" }
-- Copias de cada sonido que pueden sonar a la vez (los clics del giro se pisan al arrancar).
M.VOICES = { tick = 4, step = 2 }

M.DIR = "assets/sfx/"
M.EXTS = { ".ogg", ".wav" }
-- Archivos largos que se recortan al cargar: segundos desde que empieza el golpe y fundido
-- final. shot.wav trae dos disparos y 9 s de silencio; se usa solo el primero.
M.CLIP = { shot = { seconds = 1.1, fade = 0.4 } }
M.ONSET = 0.05      -- amplitud que marca el inicio del golpe
M.PREROLL = 0.002   -- segundos que se dejan antes del golpe

-- Efectos silenciados (tecla N, preferencia guardada por src/ui/music.lua).
M.muted = false

-- Volumen de los efectos de las opciones (0 a 1, Spec 007 R2.2; lo pone src/settings.lua).
M.volume = 1

-- Origen de cada sonido tras generate(): ruta del archivo o "síntesis".
M.origin = {}

-- Ruta del archivo de un sonido, o nil. exists(ruta) dice si el archivo existe.
function M.file_for(name, exists)
    for _, ext in ipairs(M.EXTS) do
        local path = M.DIR .. name .. ext
        if exists(path) then return path end
    end
    return nil
end

-- Primera muestra (1..n) con |get(i)| >= umbral, o nil.
function M.onset(get, n, threshold)
    for i = 1, n do
        if math.abs(get(i)) >= threshold then return i end
    end
    return nil
end

-- Recorte: lista de muestras desde el golpe (menos PREROLL), clip.seconds de largo, con fundido
-- lineal en los últimos clip.fade segundos. get(i) da la muestra i (1..n) en mono.
function M.trim_samples(get, n, rate, clip)
    local first = M.onset(get, n, M.ONSET) or 1
    first = math.max(1, first - math.floor(M.PREROLL * rate))
    local len = math.min(math.floor(clip.seconds * rate), n - first + 1)
    local fade = math.max(1, math.floor(clip.fade * rate))
    local out = {}
    for k = 1, len do
        local g = 1
        local left = len - k
        if left < fade then g = left / fade end
        out[k] = get(first + k - 1) * g
    end
    return out
end

-- Qué sonido corresponde a un evento, o nil si no suena. La recámara vacía solo suena por su
-- evento "click" (el "fire" sin bala no suena); un daño absorbido por el escudo suena a escudo.
-- El giro ("spin") no suena por su evento: la animación avisa de cada recámara que pasa y de la
-- parada (Anim.on_spin) y esos avisos se convierten en sonido con spin_cue.
function M.cue(ev)
    local t = ev.type
    if t == "fire" then
        if ev.bullet and not ev.lassoed then return "shot" end
        return nil -- vacía o enlazada (Lazo): suena solo su "click"
    elseif t == "click" then
        return "click"
    elseif t == "damage" then
        if (ev.absorbed or 0) > 0 then return "shield" end
    end
    return nil
end

-- Sonido de un aviso del giro de ruleta: "tick" (pasa una recámara) o "stop" (para).
function M.spin_cue(kind)
    if kind == "tick" or kind == "stop" then return kind end
    return nil
end

-- Síntesis ----------------------------------------------------------------------------------
-- Cada receta devuelve una lista de muestras en [-1, 1]. El ruido sale de un congruencial propio:
-- el mismo sonido siempre, sin math.random.

local function noise_source()
    local s = 12345
    return function()
        s = (s * 1103515245 + 12345) % 2147483648
        return s / 1073741824 - 1
    end
end

local function render(seconds, fn)
    local n = math.floor(seconds * M.RATE)
    local out = {}
    for i = 0, n - 1 do
        local v = fn(i / M.RATE, i)
        if v > 1 then v = 1 elseif v < -1 then v = -1 end
        out[i + 1] = v
    end
    return out
end

local recipes = {}

-- Disparo: estallido de ruido con caída rápida más un golpe grave.
function recipes.shot()
    local rnd = noise_source()
    local lp = 0
    return render(0.45, function(t)
        local white = rnd()
        lp = lp + (white - lp) * 0.35
        local crack = lp * math.exp(-t * 14)
        local thump = math.sin(2 * math.pi * (110 - 70 * t) * t) * math.exp(-t * 9)
        return 0.7 * crack + 0.6 * thump
    end)
end

-- Clic de recámara vacía: dos chasquidos secos y agudos.
function recipes.click()
    local rnd = noise_source()
    return render(0.14, function(t)
        local function tick(at)
            local x = t - at
            if x < 0 then return 0 end
            return (rnd() * 0.5 + math.sin(2 * math.pi * 1900 * x) * 0.5) * math.exp(-x * 220)
        end
        return 0.6 * tick(0) + 0.4 * tick(0.07)
    end)
end

-- Clic de giro: una recámara pasa bajo el puntero. Chasquido muy corto y agudo.
function recipes.tick()
    local rnd = noise_source()
    return render(0.06, function(t)
        local tone = math.sin(2 * math.pi * 2300 * t) * 0.7 + math.sin(2 * math.pi * 3700 * t) * 0.3
        return (rnd() * 0.35 + tone * 0.65) * math.exp(-t * 240) * 0.75
    end)
end

-- Golpe al parar el giro: el tambor encaja. Golpe grave y seco con un chasquido metálico.
function recipes.stop()
    local rnd = noise_source()
    local lp = 0
    return render(0.22, function(t)
        lp = lp + (rnd() - lp) * 0.3
        local thump = math.sin(2 * math.pi * 95 * t) * math.exp(-t * 30)
        local clack = math.sin(2 * math.pi * 1500 * t) * math.exp(-t * 90)
        return 0.8 * thump + 0.35 * clack + 0.5 * lp * math.exp(-t * 110)
    end)
end

-- Impacto en escudo: golpe metálico con parciales no armónicos.
function recipes.shield()
    local parts = { 520, 1090, 1730, 2410 }
    return render(0.4, function(t)
        local v = 0
        for i, f in ipairs(parts) do
            v = v + math.sin(2 * math.pi * f * t) * math.exp(-t * (8 + 6 * i)) / i
        end
        return 0.55 * v
    end)
end

-- Carga de bala (pantalla de carga, no sale de un evento de las reglas): roce metálico corto
-- y un golpe seco cuando el cartucho asienta en la recámara.
function recipes.load()
    local rnd = noise_source()
    local lp = 0
    return render(0.2, function(t)
        local white = rnd()
        lp = lp + (white - lp) * 0.5
        local slide = t < 0.06 and lp * 0.35 * (t / 0.06) or 0
        local x = t - 0.06
        local seat = 0
        if x >= 0 then
            seat = (math.sin(2 * math.pi * 2600 * x) * 0.5 + math.sin(2 * math.pi * 180 * x) * 0.7
                + lp * 0.3) * math.exp(-x * 60)
        end
        return 0.7 * (slide + seat)
    end)
end

-- Botón de interfaz: tono corto y suave.
function recipes.ui()
    return render(0.08, function(t)
        return (math.sin(2 * math.pi * 880 * t) * 0.6 + math.sin(2 * math.pi * 1760 * t) * 0.2)
            * math.exp(-t * 60) * (t < 0.003 and t / 0.003 or 1)
    end)
end

-- Puertas batientes (la calle, Spec 007): chirrido de bisagra que sube y un golpe seco de madera.
function recipes.door()
    local rnd = noise_source()
    local lp = 0
    return render(0.55, function(t)
        lp = lp + (rnd() - lp) * 0.12
        local f = 210 + 90 * math.min(1, t / 0.3)
        local phase = (f * t) % 1
        local saw = (phase * 2 - 1) * 0.35
        local creak = (saw * 0.6 + lp * 0.5) * math.min(1, t / 0.03) * math.max(0, 1 - t / 0.34) * (t < 0.34 and 1 or 0)
        local x = t - 0.36
        local knock = 0
        if x >= 0 then
            knock = (math.sin(2 * math.pi * 120 * x) * 0.8 + lp * 0.6) * math.exp(-x * 26)
        end
        return 0.6 * creak + 0.6 * knock
    end)
end

-- Paso de bota sobre tablas: golpe grave corto con un poco de ruido.
function recipes.step()
    local rnd = noise_source()
    local lp = 0
    return render(0.09, function(t)
        lp = lp + (rnd() - lp) * 0.25
        return (math.sin(2 * math.pi * 140 * t) * 0.7 + lp * 0.5) * math.exp(-t * 55) * 0.6
    end)
end

-- Reproducción -----------------------------------------------------------------------------

local sources = nil

local function from_samples(samples, rate)
    local data = love.sound.newSoundData(#samples, rate, 16, 1)
    for i, v in ipairs(samples) do data:setSample(i - 1, v) end
    return love.audio.newSource(data)
end

local function exists(path)
    return love.filesystem.getInfo(path, "file") ~= nil
end

-- Fuente desde archivo, o nil si no hay archivo. Lanza error si el archivo no se puede leer.
local function from_file(name)
    local path = M.file_for(name, exists)
    if not path then return nil end
    local clip = M.CLIP[name]
    if not clip then return love.audio.newSource(path, "static"), path end
    local sd = love.sound.newSoundData(path)
    local ch = sd:getChannelCount()
    local function get(i)
        local v = 0
        for c = 1, ch do v = v + sd:getSample(i - 1, c) end
        return v / ch
    end
    local samples = M.trim_samples(get, sd:getSampleCount(), sd:getSampleRate(), clip)
    return from_samples(samples, sd:getSampleRate()), path .. " (recortado)"
end

local function make(name)
    local ok, src, path = pcall(from_file, name)
    if ok and src then return src, path end
    if not ok then print("Sonido " .. name .. ": no se pudo cargar el archivo (" .. tostring(src) .. "), se usa síntesis") end
    return from_samples(recipes[name](), M.RATE), "síntesis"
end

-- Sonidos solo de síntesis (sin archivo ni licencia que anotar).
M.SYNTH = { "door", "step" }

function M.generate()
    sources = {}
    local all = {}
    for _, name in ipairs(M.NAMES) do all[#all + 1] = name end
    for _, name in ipairs(M.SYNTH) do all[#all + 1] = name end
    for _, name in ipairs(all) do
        local first, origin = make(name)
        M.origin[name] = origin
        local pool = { first, next = 1 }
        for i = 2, M.VOICES[name] or 1 do pool[i] = first:clone() end
        sources[name] = pool
    end
    local list = {}
    for _, name in ipairs(all) do list[#list + 1] = name .. " = " .. M.origin[name] end
    print("Sonidos: " .. table.concat(list, "; "))
end

function M.play(name)
    if not name or M.muted or not love.audio or not love.sound then return end
    if not sources then
        local ok, err = pcall(M.generate)
        if not ok then
            print("Sonido desactivado: " .. tostring(err))
            sources = {}
        end
    end
    local pool = sources[name]
    if not pool then return end
    local src = pool[pool.next]
    pool.next = pool.next % #pool + 1
    src:stop()
    src:setVolume(M.volume)
    src:play()
end

-- Expuesto para pruebas: muestras de una receta.
function M.samples(name)
    return recipes[name]()
end

return M
