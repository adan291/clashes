-- Sonido: qué suena para cada evento (sin audio real) y que las muestras sintetizadas son válidas.
local t = require("tests.t")
local Sfx = require("src.ui.sfx")
local Anim = require("src.ui.anim")
local Duel = require("src.rules.duel")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")

local S = {}

function S.test_cue_por_evento()
    t.eq(Sfx.cue({ type = "fire", bullet = "plomo" }), "shot", "disparo con bala")
    t.eq(Sfx.cue({ type = "fire", bullet = nil }), nil, "disparo vacío no suena por sí solo")
    t.eq(Sfx.cue({ type = "click" }), "click", "clic")
    t.eq(Sfx.cue({ type = "spin", who = "player", slot = 3, spins_left = 1 }), nil, "el giro suena por recámara, no por evento")
    t.eq(Sfx.cue({ type = "spin", who = "player", slot = 3, chosen = true }), nil, "giro elegido")
    t.eq(Sfx.spin_cue("tick"), "tick", "clic por recámara")
    t.eq(Sfx.spin_cue("stop"), "stop", "golpe al parar")
    t.eq(Sfx.spin_cue("otro"), nil)
    t.eq(Sfx.cue({ type = "damage", amount = 0, absorbed = 2 }), "shield", "daño absorbido")
    t.eq(Sfx.cue({ type = "damage", amount = 1, absorbed = 1 }), "shield", "daño parcial absorbido")
    t.eq(Sfx.cue({ type = "damage", amount = 2, absorbed = 0 }), nil, "daño sin escudo")
    t.eq(Sfx.cue({ type = "turn" }), nil, "turno")
end

function S.test_muestras_validas()
    for _, name in ipairs(Sfx.NAMES) do
        local s = Sfx.samples(name)
        t.truthy(#s > Sfx.RATE * 0.05, name .. " dura algo")
        local peak = 0
        for _, v in ipairs(s) do
            t.truthy(v >= -1 and v <= 1, name .. " dentro de rango")
            peak = math.max(peak, math.abs(v))
        end
        t.truthy(peak > 0.2, name .. " no está en silencio (pico " .. peak .. ")")
        t.truthy(math.abs(s[#s]) < 0.05, name .. " termina casi en silencio (sin chasquido final)")
        local again = Sfx.samples(name)
        t.eq(#again, #s, name .. " determinista (largo)")
        t.eq(again[math.floor(#s / 2)], s[math.floor(#s / 2)], name .. " determinista (muestra)")
    end
end

function S.test_clic_distinto_de_disparo()
    t.truthy(#Sfx.samples("click") < #Sfx.samples("shot"), "el clic es más corto que el disparo")
    t.truthy(#Sfx.samples("tick") < #Sfx.samples("stop"), "el clic del giro es más corto que el golpe")
end

-- Un duelo real: cada evento suena como dice cue, y las recámaras vacías dan un solo sonido (clic).
local function play_duel()
    local d, events = Duel.new(Characters.chico, Rivals.forastero, 7)
    local a = Anim.new()
    a:reset(d)
    local heard = {}
    a.on_event = function(ev) heard[#heard + 1] = Sfx.cue(ev) end
    a:push(events, {}, {})
    return d, a, heard
end

function S.test_animacion_emite_un_sonido_por_evento()
    local d, a, heard = play_duel()
    local all = {}
    local n = 0
    while not d:is_over() and n < 40 do
        n = n + 1
        local ev
        if d.phase == "player" then
            -- Sin balas (Spec 003 R2.2) recarga con la última carga cerrada.
            ev = d:must_reload() and d:player_reload_close(d:player_reload_start()) or d:player_fire()
        else
            ev = d:rival_turn()
        end
        for _, e in ipairs(ev) do all[#all + 1] = e end
        a:push(ev, {}, {})
    end
    while a:busy() do a:update(1 / 60) end
    local expected = {}
    -- Los eventos de la partida inicial también se reprodujeron: se cuentan aparte.
    local fires, clicks = 0, 0
    for _, e in ipairs(all) do
        local c = Sfx.cue(e)
        if c then expected[#expected + 1] = c end
        if e.type == "click" then clicks = clicks + 1 end
        if e.type == "fire" and not e.bullet then fires = fires + 1 end
    end
    t.eq(fires, clicks, "cada recámara vacía da un clic")
    local tail = {}
    for i = #heard - #expected + 1, #heard do tail[#tail + 1] = heard[i] end
    t.eq(#tail, #expected, "mismos sonidos que los eventos")
    for i, c in ipairs(expected) do t.eq(tail[i], c, "sonido " .. i) end
end

function S.test_saltar_animacion_no_suena()
    local d, a, heard = play_duel()
    local before = #heard
    local ev = d:player_fire()
    a:push(ev, {}, {})
    a:finish()
    t.eq(#heard, before, "finish() no reproduce sonidos")
    t.truthy(a.silent == false, "finish() deja el sonido activo")
end

-- Archivos (R7) ---------------------------------------------------------------------------

function S.test_archivo_ogg_antes_que_wav()
    local have = { ["assets/sfx/a.ogg"] = true, ["assets/sfx/a.wav"] = true, ["assets/sfx/b.wav"] = true }
    local function exists(p) return have[p] == true end
    t.eq(Sfx.file_for("a", exists), "assets/sfx/a.ogg", ".ogg primero")
    t.eq(Sfx.file_for("b", exists), "assets/sfx/b.wav", ".wav si no hay .ogg")
    t.eq(Sfx.file_for("c", exists), nil, "sin archivo: síntesis")
end

function S.test_recorte_desde_el_golpe()
    -- 0,1 s de silencio, golpe de 1 y luego 0,5 constante; a 1000 muestras/s.
    local rate, n = 1000, 1000
    local function get(i)
        if i <= 100 then return 0 elseif i == 101 then return 1 end
        return 0.5
    end
    local out = Sfx.trim_samples(get, n, rate, { seconds = 0.3, fade = 0.1 })
    t.eq(#out, 300, "largo del recorte")
    t.eq(out[1], 0, "empieza PREROLL antes del golpe")
    t.eq(out[3], 1, "el golpe entra entero")
    t.eq(out[#out], 0, "termina en silencio (fundido)")
    t.truthy(math.abs(out[200] - 0.5) < 1e-9, "sin fundido antes de los últimos 0,1 s")
    local short = Sfx.trim_samples(get, 150, rate, { seconds = 0.3, fade = 0.01 })
    t.eq(#short, 150 - 99 + 1, "no pasa del final del archivo")
end

-- Cada sonido tiene archivo en assets/sfx/ y está anotado en assets/LICENSES.md.
function S.test_archivos_presentes_y_con_licencia()
    local f = assert(love.filesystem.read("assets/LICENSES.md"), "falta assets/LICENSES.md")
    for _, name in ipairs(Sfx.NAMES) do
        local path = Sfx.file_for(name, function(p) return love.filesystem.getInfo(p, "file") ~= nil end)
        t.truthy(path, name .. " tiene archivo")
        if path then
            local rel = path:gsub("^assets/", "")
            t.truthy(f:find(rel, 1, true), rel .. " está en LICENSES.md")
        end
    end
end

return S
