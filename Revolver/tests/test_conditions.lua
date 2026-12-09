-- Spec 004 R3: condiciones del duelo (src/rules/conditions.lua y sus ganchos en duel.lua).
local t = require("tests.t")
local Rng = require("src.rules.rng")
local Conditions = require("src.rules.conditions")
local Duel = require("src.rules.duel")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Balance = require("src.data.run")
local S = {}

local function contains(list, x)
    for _, v in ipairs(list) do if v == x then return true end end
    return false
end

-- Texto estable de un valor (claves ordenadas) para comparar historiales.
local function dump(v)
    if type(v) ~= "table" then return tostring(v) end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local out = {}
    for _, k in ipairs(keys) do
        local val = v[k]
        if val == nil then val = v[tonumber(k)] end
        out[#out + 1] = k .. "=" .. dump(val)
    end
    return "{" .. table.concat(out, ",") .. "}"
end

-- R3.1: el duelo 1 no trae condición y no tira.
function S.test_roll_sin_condicion_en_el_duelo_1()
    for seed = 1, 50 do
        local rng = Rng.new(seed)
        local before = rng:get_state()
        t.eq(Conditions.roll(1, false, { id = "forastero" }, rng), nil)
        t.eq(rng:get_state(), before, "el duelo 1 no tira")
    end
end

-- R3.1: los jefes traen siempre la suya, sin tirar.
function S.test_roll_jefes_siempre_la_suya()
    for _, id in ipairs(Rivals.bosses.order) do
        local r = Rivals[id]
        t.truthy(contains(Balance.conditions, r.condition), "condición conocida: " .. id)
        for n = 5, 50, 5 do
            local rng = Rng.new(n)
            local before = rng:get_state()
            t.eq(Conditions.roll(n, true, { id = id, condition = r.condition }, rng), r.condition)
            t.eq(rng:get_state(), before, "un jefe no tira")
        end
    end
end

-- R3.1: desde el duelo 2, probabilidad de Balance.condition_chance; las 3 salen por igual.
function S.test_roll_probabilidad_desde_el_duelo_2()
    local rng = Rng.new(7)
    local total, counts, none = 9000, {}, 0
    for i = 1, total do
        local c = Conditions.roll(2 + i % 20, false, { id = "maton" }, rng)
        if c == nil then
            none = none + 1
        else
            t.truthy(contains(Balance.conditions, c), "condición conocida: " .. tostring(c))
            counts[c] = (counts[c] or 0) + 1
        end
    end
    local p = Balance.condition_chance[1] / Balance.condition_chance[2]
    t.near((total - none) / total, p, 0.03, "frecuencia de condición")
    for _, c in ipairs(Balance.conditions) do
        t.near((counts[c] or 0) / total, p / #Balance.conditions, 0.025, "frecuencia de " .. c)
    end
end

function S.test_roll_determinista()
    local a, b = Rng.new(42), Rng.new(42)
    for n = 1, 200 do
        t.eq(Conditions.roll(n, false, {}, a), Conditions.roll(n, false, {}, b), "duelo " .. n)
    end
end

-- Partida con mucha salud (copia de los datos) para llegar lejos en la racha.
local function sturdy(seed)
    local run = Run.new("chico", seed)
    local c = {}
    for k, v in pairs(run.character) do c[k] = v end
    c.hp = 300
    run.character, run.hp = c, 300
    return run
end

-- R3.1 en la partida: duelo 1 sin condición, jefes con la suya, alguna condición en normales, y
-- el duelo recibe la condición anunciada en la carga.
function S.test_la_partida_pasa_la_condicion_al_duelo()
    local normal_with = 0
    for seed = 1, 6 do
        local run = sturdy(seed)
        t.eq(run.opponent.condition, nil, "duelo 1 sin condición")
        for n = 1, 10 do
            local o = run.opponent
            if o.boss then
                t.eq(o.condition, Rivals[o.id].condition, "jefe del duelo " .. n)
            elseif o.condition then
                normal_with = normal_with + 1
            end
            Bot.load_and_spin(run)
            t.eq(run.duel.condition, o.condition, "el duelo recibe la condición")
            Bot.play_duel(run.duel)
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            if run.phase ~= "reward" then break end
            run:skip_reward()
        end
    end
    t.truthy(normal_with > 0, "algún duelo normal trae condición")
end

-- R3.2 Emboscada: una recámara cargada al azar de cada uno queda gastada, antes del giro inicial.
function S.test_emboscada_gasta_una_recamara_cargada_de_cada_uno()
    local slots = {}
    for seed = 1, 60 do
        local d, ev = Duel.new(Characters.chico, Rivals.cuatrero, seed, nil, "emboscada")
        local seen = {}
        for i, e in ipairs(ev) do
            if e.type == "spent" then
                t.eq(e.ambush, true)
                t.truthy(not seen[e.who], "una por combatiente")
                seen[e.who] = e
                t.eq(d:fighter(e.who).cylinder:get(e.slot), e.bullet, "la bala de esa recámara")
                t.truthy(e.bullet ~= nil, "era una recámara cargada")
                t.truthy(d:fighter(e.who).cylinder:is_spent(e.slot), "queda gastada")
                for j = 1, i - 1 do t.truthy(ev[j].type ~= "spin", "antes del giro") end
            end
        end
        t.truthy(seen.player and seen.rival, "ambos pierden una, semilla " .. seed)
        t.eq(d.player.cylinder:spent_count(), 1)
        t.eq(d.rival.cylinder:spent_count(), 1)
        t.eq(d.player.hp, Characters.chico.hp, "sin efecto")
        t.eq(d.rival.hp, Rivals.cuatrero.hp, "sin efecto")
        slots[seen.player.slot] = true
    end
    local n = 0
    for _ in pairs(slots) do n = n + 1 end
    t.truthy(n >= 3, "la recámara sale al azar")
end

function S.test_emboscada_vuelve_al_recargar()
    for seed = 1, 20 do
        local d = Duel.new(Characters.chico, Rivals.forastero, seed, nil, "emboscada")
        t.eq(d.phase, "player")
        local lo = d:player_reload_start()
        t.truthy(d:player_reload_close(lo), "recarga válida")
        t.eq(d.player.cylinder:spent_count(), 0, "la bala vuelve al recargar")
    end
end

-- Cuenta como gastada para todo: con una sola bala, el rival recarga en su primer turno.
function S.test_emboscada_cuenta_como_gastada()
    local rival = { name = "Prueba", hp = 10, bullets = { "plomo", false, false, false, false, false } }
    local d, ev = Duel.new(Characters.chico, rival, 3, nil, "emboscada")
    t.eq(d.rival.cylinder:live_count(), 0)
    d:player_fire()
    local events = d:rival_turn()
    local reloaded = false
    for _, e in ipairs(events) do
        if e.type == "reload" and e.who == "rival" then reloaded = true end
        t.truthy(not (e.type == "fire" and e.who == "rival"), "no dispara: recarga")
    end
    t.truthy(reloaded, "el rival recarga")
    t.eq(d.rival.cylinder:spent_count(), 0)
end

-- Sin balas no hay nada que gastar (ni tirada).
function S.test_emboscada_sin_balas_no_gasta()
    local empty = { name = "Vacío", hp = 10, bullets = { false, false, false, false, false, false } }
    local d, ev = Duel.new(Characters.chico, empty, 5, nil, "emboscada")
    local n = 0
    for _, e in ipairs(ev) do
        if e.type == "spent" then
            n = n + 1
            t.eq(e.who, "player")
        end
    end
    t.eq(n, 1)
end

-- R3.2 Mediodía: sin giros voluntarios; el giro inicial sigue (y El Tahúr sigue eligiendo).
function S.test_mediodia_rechaza_el_giro_voluntario()
    local d, ev = Duel.new(Characters.chico, Rivals.forastero, 1, nil, "mediodia")
    local spins = 0
    for _, e in ipairs(ev) do if e.type == "spin" and e.who == "player" then spins = spins + 1 end end
    t.eq(spins, 1, "el giro inicial se hace")
    t.eq(d.phase, "player")
    t.eq(d:can_spin(), false)
    t.eq(pcall(d.player_spin, d), false, "player_spin rechazado")
    t.eq(d:can_fire(), true)

    local tahur = Duel.new(Characters.tahur, Rivals.forastero, 1, nil, "mediodia")
    t.eq(tahur.phase, "choose", "El Tahúr elige el giro inicial")
    tahur:player_choose_spin(1)
    t.eq(tahur:can_spin(), false)

    local normal = Duel.new(Characters.chico, Rivals.forastero, 1)
    t.eq(normal:can_spin(), true, "sin condición sí se gira")
end

-- R3.4 Tormenta: no cambia las reglas. Mismo duelo, misma semilla, mismas decisiones = mismo historial.
function S.test_tormenta_no_cambia_el_resultado()
    for seed = 1, 40 do
        for _, char in ipairs({ "chico", "tahur" }) do
            local a = Duel.new(Characters[char], Rivals.cuatrero, seed)
            local b = Duel.new(Characters[char], Rivals.cuatrero, seed, nil, "tormenta")
            t.eq(a:hides_intent(), false)
            t.eq(b:hides_intent(), true)
            Bot.play_duel(a)
            Bot.play_duel(b)
            t.eq(b.winner, a.winner, "mismo ganador, semilla " .. seed)
            t.eq(dump(b.history), dump(a.history), "mismo historial, semilla " .. seed)
        end
    end
end

-- R3.4: el bot del jugador no recibe la intención del rival con Tormenta.
function S.test_tormenta_el_bot_no_ve_la_intencion()
    for seed = 1, 30 do
        local d = Duel.new(Characters.chico, Rivals.cuatrero, seed, nil, "tormenta")
        d.visible = function(self, side)
            if side == "rival" then error("el bot ha leído la intención del rival con Tormenta") end
            return Duel.visible(self, side)
        end
        Bot.play_duel(d)
        t.truthy(d:is_over())
    end
end

function S.test_solo_la_condicion_activa_aplica()
    for _, c in ipairs({ "emboscada", "mediodia", "tormenta" }) do
        local d = { condition = c }
        t.eq(Conditions.spins_allowed(d), c ~= "mediodia", c)
        t.eq(Conditions.hides_intent(d), c == "tormenta", c)
    end
    t.eq(Conditions.spins_allowed({}), true)
    t.eq(Conditions.hides_intent({}), false)
end

return S
