-- Spec 009, tarea 10 (R4.3, R8): intención con varias balas y daño total, giro inicial y giros del
-- rival en pantalla. Preview.volley prevé el disparo con la misma regla que el duelo.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Preview = require("src.rules.preview")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Run = require("src.rules.run")
local DuelView = require("src.ui.duel_view")
local Anim = require("src.ui.anim")

local S = {}

local POOL = { "plomo", "fogueo", "fuego", "rebote", "punta_hueca", "doble", "plata", "dinamita", "esquiva", "whisky", "lazo", false }

local function random_load(gen, n)
    local l = {}
    for i = 1, n do l[i] = POOL[gen:random(#POOL)] end
    return l
end

local function damage_by(events, side)
    local n = 0
    for _, e in ipairs(events) do
        if e.type == "damage" and e.source == side and not e.cause and not e.cross then
            n = n + e.amount + (e.absorbed or 0) + (e.dodged or 0)
        end
    end
    return n
end

-- Propiedad (R8): para cargas al azar, el total de Preview.volley es el daño bruto que hace el
-- disparo de verdad, y prever no cambia el duelo. Jugador y rival con la Trilladora.
-- **Validates: Requirements 8.1**
function S.test_volley_es_honesta()
    local gen = love.math.newRandomGenerator(2026)
    for case = 1, 60 do
        local g = Weapons.gatling
        local pdef = { name = "P", hp = 30, bullets = random_load(gen, g.capacity) }
        local rdef = { name = "R", hp = 30, bullets = random_load(gen, g.capacity), behavior = "fixed" }
        local d = Duel.new(pdef, rdef, case, g, nil, g)
        d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3; test_primer_turno.lua)
        if d.phase == "player" then
            d.rival.shield = gen:random(0, 3)
            local hist, php, rhp, ptr = #d.history, d.player.hp, d.rival.hp, d.player.cylinder.pointer
            local vol = Preview.volley(d, "player", 3)
            t.eq(#d.history, hist, "prever no añade eventos")
            t.eq(d.player.hp, php); t.eq(d.rival.hp, rhp); t.eq(d.player.cylinder.pointer, ptr)
            t.eq(vol.count, 3)
            local ev = d:player_fire()
            local fired = {}
            for _, e in ipairs(ev) do if e.type == "fire" and e.who == "player" then fired[#fired + 1] = e end end
            for k, s in ipairs(vol.shots) do t.eq(s.slot, fired[k].slot, "caso " .. case .. ": recámara " .. k) end
            t.eq(vol.total, damage_by(ev, "player"), "caso " .. case .. ": daño total")
        end
    end
end

-- Rival con la Trilladora: su intención nombra las 3 balas y el daño total; sin "Después".
function S.test_intencion_del_rival_con_varias_balas()
    local run = Run.new("chico", 3)
    run:close_and_spin()
    local rdef = {}
    for k, v in pairs(Rivals.molinero) do rdef[k] = v end
    rdef.behavior = "fixed"
    local d, events = Duel.new(Characters.chico, rdef, 4, Weapons.revolver, nil, Weapons.gatling)
    run.duel = d
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, 4)
    v:skip()
    t.eq(DuelView.volley_size(d, "rival"), 3)
    local texts = DuelView.panel_texts(v)
    t.truthy(texts.intent:find("^Un disparo de 3: .+ %+ .+ %+ .+; "), texts.intent)
    t.truthy(texts.intent:find("de daño en total", 1, true) or texts.intent:find("sin daño", 1, true), texts.intent)
    t.eq(texts.rival_after, nil)
    -- Tu revólver sigue con su "Ahora" de una bala.
    t.truthy(not texts.now:find("^Un disparo"), texts.now)
end

-- "Ahora" de la Trilladora del jugador, parada la animación, con el daño total.
function S.test_ahora_de_la_trilladora_con_total()
    local run = Run.new("chico", "gatling", 3)
    local events = run:close_and_spin()
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, 3)
    v:skip()
    run.duel.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3): prueba la ráfaga de 3
    local now = DuelView.panel_texts(v).now
    t.truthy(now:find("de daño en total", 1, true) or now:find("sin daño", 1, true), now)
end

-- Cada lado con su tamaño de tambor en la animación: el jugador de 8 (Carabina) pasa de la 6 a la 7
-- y el rival de 9 (Trilladora, Spec 014) vuelve a la 1 tras la 9.
function S.test_animacion_con_tambores_distintos()
    local d = Duel.new(Characters.chico, Rivals.molinero, 4, Weapons.carbine, nil, Weapons.gatling)
    local a = Anim.new()
    a:reset(d)
    t.eq(a.sizes.player, 8)
    t.eq(a.sizes.rival, 9)
    a:apply({ type = "fire", who = "rival", slot = 4 })
    t.eq(a.shown.rival.pointer, 5)
    a:apply({ type = "fire", who = "rival", slot = 6 })
    t.eq(a.shown.rival.pointer, 7)
    a:apply({ type = "fire", who = "rival", slot = 9 })
    t.eq(a.shown.rival.pointer, 1)
    a:apply({ type = "fire", who = "player", slot = 6 })
    t.eq(a.shown.player.pointer, 7)
end

-- R4.3: al pararse un giro, su recámara queda resaltada un momento y luego se apaga.
function S.test_resaltado_del_giro()
    local d = Duel.new(Characters.chico, Rivals.cobrador, 4)
    local a = Anim.new()
    a:reset(d)
    a:apply({ type = "spin", who = "player", slot = 4 })
    for _ = 1, 200 do
        a:update(1 / 60)
        if a.landed.player then break end
    end
    t.truthy(a.landed.player, "resaltado al pararse")
    t.eq(a.landed.player.slot, 4)
    for _ = 1, 200 do a:update(1 / 60) end
    t.eq(a.landed.player, nil, "el resaltado se apaga")
end

return S
