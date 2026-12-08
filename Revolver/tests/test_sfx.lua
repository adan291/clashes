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
    t.eq(Sfx.cue({ type = "spin", who = "player", slot = 3, spins_left = 1 }), "spin", "giro")
    t.eq(Sfx.cue({ type = "spin", who = "player", slot = 3, chosen = true }), nil, "giro elegido ya sonó")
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
        local ev = d.phase == "player" and d:player_fire() or d:rival_turn()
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

return S
