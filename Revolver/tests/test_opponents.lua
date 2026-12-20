-- Spec 004 R2: rivales por tramos, jefes y escalado (src/rules/opponents.lua, src/data/rivals.lua).
local t = require("tests.t")
local Rng = require("src.rules.rng")
local Opponents = require("src.rules.opponents")
local Rivals = require("src.data.rivals")
local Bullets = require("src.data.bullets")
local Balance = require("src.data.run")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local S = {}

local function contains(list, x)
    for _, v in ipairs(list) do if v == x then return true end end
    return false
end

-- R2.4: 7 rivales (2 del hito 1, 3 normales y 2 jefes nuevos) con nombre, salud y tambor fijo
-- de balas existentes. Los jefes declaran su condición fija.
function S.test_datos_de_rivales_validos()
    t.eq(#Rivals.order, 13)
    local names, bosses, normal = {}, 0, 0
    for _, id in ipairs(Rivals.order) do
        local r = Rivals[id]
        t.eq(r.id, id)
        t.truthy(type(r.name) == "string" and r.name ~= "" and not names[r.name], "nombre único: " .. id)
        names[r.name] = true
        t.truthy(type(r.hp) == "number" and r.hp > 0, "salud: " .. id)
        t.eq(#r.bullets, require("src.data.weapons")[r.weapon].capacity, "capacidad: " .. id)
        local loaded = 0
        for i = 1, #r.bullets do
            local b = r.bullets[i]
            t.truthy(b == false or Bullets[b] ~= nil, "bala existente en " .. id .. " recámara " .. i)
            if b then loaded = loaded + 1 end
        end
        t.truthy(loaded > 0, "al menos una bala: " .. id)
        if r.boss then
            bosses = bosses + 1
            t.truthy(contains({ "emboscada", "mediodia", "tormenta" }, r.condition), "condición fija: " .. id)
            t.truthy(contains(Rivals.bosses.order, id), "jefe en bosses.order: " .. id)
        else
            normal = normal + 1
            t.eq(r.condition, nil, "un rival normal no trae condición fija: " .. id)
        end
    end
    t.eq(bosses, 2)
    t.eq(normal, 11)
end

-- R2.1: tramos 1-3, 4-7 y 8+, cada uno con al menos 2 rivales normales.
function S.test_tramos()
    t.eq(#Rivals.tiers, 3)
    t.eq(Rivals.tiers[1].from, 1); t.eq(Rivals.tiers[2].from, 4); t.eq(Rivals.tiers[3].from, 8)
    for i, tier in ipairs(Rivals.tiers) do
        t.truthy(#tier.rivals >= 3, "tramo " .. i .. " con 3 o más")
        for _, id in ipairs(tier.rivals) do
            t.truthy(Rivals[id] and not Rivals[id].boss, "rival normal en el tramo " .. i .. ": " .. id)
        end
    end
    for n, want in pairs({ [1] = 1, [3] = 1, [4] = 2, [7] = 2, [8] = 3, [30] = 3 }) do
        t.eq(Opponents.tier(n), Rivals.tiers[want], "duelo " .. n)
    end
end

-- R2.1 y R2.2, propiedad: en 200 rachas de 40 duelos con el generador, los duelos 5, 10, 15...
-- son de jefe (por turno, con su condición); el resto, un rival de su tramo distinto del anterior.
-- Una tirada por duelo normal, ninguna por jefe.
function S.test_eleccion_por_tramo_sin_repetir_y_jefes()
    local seen = {}
    for seed = 1, 200 do
        local rng = Rng.new(seed)
        local prev
        for n = 1, 40 do
            local probe = Rng.new(seed); probe:set_state(rng:get_state())
            local o = Opponents.pick(n, prev, rng)
            local after = rng:get_state()
            if n % 5 == 0 then
                t.eq(o.boss, true, "jefe en el duelo " .. n)
                t.eq(o.id, Rivals.bosses.order[(n / 5 - 1) % 2 + 1], "jefes por turno")
                t.eq(o.condition, Rivals[o.id].condition)
                t.eq(after, probe:get_state(), "un jefe no tira")
            else
                t.eq(o.boss, false)
                t.eq(o.condition, nil)
                t.truthy(contains(Opponents.tier(n).rivals, o.id), "duelo " .. n .. " del tramo: " .. o.id)
                t.truthy(o.id ~= prev, "no repite el anterior en el duelo " .. n)
                probe:random(2)
                t.eq(after, probe:get_state(), "una tirada por duelo normal")
            end
            t.eq(o.hp, Rivals[o.id].hp + Opponents.bonus_hp(n), "salud escalada, duelo " .. n)
            seen[o.id] = true
            prev = o.id
        end
    end
    for _, id in ipairs(Rivals.order) do t.truthy(seen[id], "sale alguna vez: " .. id) end
end

-- R2.3: sin escalado antes de scaling.from_duel (2 desde D-123); luego +amount cada every duelos
-- (también a los jefes).
function S.test_escalado_de_salud()
    local s = Rivals.scaling
    t.eq(s.from_duel, 2); t.eq(s.every, 2); t.eq(s.amount, 2) -- x2 (Spec 014)
    t.eq(Opponents.bonus_hp(1), 0, "duelo 1")
    t.eq(Opponents.bonus_hp(2), 2); t.eq(Opponents.bonus_hp(3), 2)
    t.eq(Opponents.bonus_hp(4), 4); t.eq(Opponents.bonus_hp(20), 20)
    local boss = Opponents.pick(20, nil, Rng.new(1))
    t.eq(boss.hp, Rivals[boss.id].hp + 20, "el jefe del duelo 20 también escala")
    local def = Opponents.definition(boss)
    t.eq(def.hp, boss.hp); t.eq(def.max_hp, boss.hp); t.eq(def.name, Rivals[boss.id].name)
    t.eq(Rivals[boss.id].hp, Rivals.juez.hp, "los datos no se modifican")
    t.eq(Rivals.juez.max_hp, nil)
end

function S.test_duelo_no_valido_falla()
    t.eq(pcall(Opponents.pick, 0, nil, Rng.new(1)), false)
    t.eq(pcall(Opponents.pick, 2.5, nil, Rng.new(1)), false)
end

-- Partida con mucha salud para recorrer la racha (copia de los datos).
local function sturdy(seed)
    local run = Run.new("chico", seed)
    local c = {}
    for k, v in pairs(run.character) do c[k] = v end
    c.hp = 400
    run.character, run.hp = c, 400
    return run
end

-- En la partida: rival de su tramo sin repetir, jefe en el 5 y el 10 con 4 ofertas distintas
-- (3 tras los demás) y salud escalada dentro del duelo.
function S.test_la_partida_usa_tramos_jefes_y_escalado()
    for seed = 1, 3 do
        local run = sturdy(seed)
        local prev
        for n = 1, 12 do
            t.eq(run:duel_number(), n)
            t.eq(run.opponent.id, run.rival_id)
            t.truthy(run.rival_id ~= prev, "no repite rival, duelo " .. n)
            t.eq(run.opponent.boss, n % 5 == 0, "jefe, duelo " .. n)
            Bot.load_and_spin(run)
            t.eq(run.duel.rival.name, Rivals[run.rival_id].name)
            t.eq(run.duel.rival.hp, Rivals[run.rival_id].hp + Opponents.bonus_hp(n), "salud del rival, duelo " .. n)
            t.eq(run.duel.rival.max_hp, run.duel.rival.hp)
            Bot.play_duel(run.duel)
            t.eq(run.duel.winner, "player", "duelo " .. n)
            run:finish_duel()
            Bot.pass_event(run) -- evento del camino: se pasa (Spec 004 R4)
            local opts = run:reward_options()
            local want = n % 5 == 0 and Balance.boss_reward_count or Balance.reward_count
            t.eq(#opts, want, "ofertas tras el duelo " .. n)
            local set = {}
            for _, id in ipairs(opts) do
                t.truthy(not set[id] and (contains(Balance.reward_pool, id)
                    or contains(Balance.weapon_pool[run.weapon_id], id)), "oferta distinta y del grupo")
                set[id] = true
            end
            t.eq(run.next_rival_id, run.next_opponent.id)
            prev = run.rival_id
            run:skip_reward()
        end
    end
end

return S
