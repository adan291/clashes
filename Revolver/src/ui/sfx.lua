-- Sonido sintetizado. `cue` decide qué suena para cada evento de las reglas (sin love.*, se prueba);
-- `generate` crea las muestras (love.sound) y `play` las reproduce (love.audio).
local M = {}

M.RATE = 44100
M.NAMES = { "shot", "click", "spin", "shield" }

-- Qué sonido corresponde a un evento, o nil si no suena. La recámara vacía solo suena por su
-- evento "click" (el "fire" sin bala no suena); un daño absorbido por el escudo suena a escudo.
function M.cue(ev)
    local t = ev.type
    if t == "fire" then
        if ev.bullet then return "shot" end
        return nil
    elseif t == "click" then
        return "click"
    elseif t == "spin" then
        if ev.chosen then return nil end
        return "spin"
    elseif t == "damage" then
        if (ev.absorbed or 0) > 0 then return "shield" end
    end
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

-- Giro: matraca que se frena (los chasquidos se separan cada vez más).
function recipes.spin()
    local rnd = noise_source()
    local dur = 0.8
    local ticks, at, gap = {}, 0, 0.025
    while at < dur - 0.05 do
        ticks[#ticks + 1] = at
        at = at + gap
        gap = gap * 1.16
    end
    return render(dur, function(t)
        local v = 0
        for _, a in ipairs(ticks) do
            local x = t - a
            if x >= 0 and x < 0.04 then
                v = v + (rnd() * 0.4 + math.sin(2 * math.pi * 1200 * x) * 0.6) * math.exp(-x * 150)
            end
        end
        return 0.5 * v * (1 - 0.5 * t / dur)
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

-- Reproducción -----------------------------------------------------------------------------

local sources = nil

function M.generate()
    sources = {}
    for _, name in ipairs(M.NAMES) do
        local samples = recipes[name]()
        local data = love.sound.newSoundData(#samples, M.RATE, 16, 1)
        for i, v in ipairs(samples) do data:setSample(i - 1, v) end
        sources[name] = love.audio.newSource(data)
    end
end

function M.play(name)
    if not name then return end
    if not sources then M.generate() end
    local src = sources[name]
    src:stop()
    src:play()
end

-- Expuesto para pruebas: muestras de una receta.
function M.samples(name)
    return recipes[name]()
end

return M
