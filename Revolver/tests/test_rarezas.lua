-- Spec 014 R4.1 a R4.6 (tarea 10): rarezas de bala en src/data/rarities.lua, rareza de cada bala,
-- sorteo con pesos en Events.draw (mismo número de tiradas que antes) y pesos de jefe y Most Wanted.
local t = require("tests.t")
local Run = require("src.rules.run")
local Events = require("src.rules.events")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Validate = require("src.rules.validate")
local Balance = require("src.data.run")
local Weapons = require("src.data.weapons")
local BulletData = require("src.data.bullets")
local Rarities = require("src.data.rarities")
local Townsfolk = require("src.data.townsfolk")
local S = {}
local function contains(list, x)
    for _, v in ipairs(list or {}) do if v == x then return true end end
    return false
end
-- Generador que cuenta las tiradas.
local function counting(seed)
    local real = Rng.new(seed)
    local c = { calls = 0 }
    function c:random(n) self.calls = self.calls + 1; return real:random(n) end
    return c
end
-- Grupo de una oferta (reward_pool y extra) con el peso de cada bala, como lo arma Events.draw.
local function weighted_pool(extra, weights)
    local ids, total = {}, 0
    for _, list in ipairs({ Balance.reward_pool, extra or {} }) do
        for _, id in ipairs(list) do
            local w = weights[BulletData[id].rarity] or 0
            if w > 0 then ids[#ids + 1] = { id = id, w = w }; total = total + w end
        end
    end
    return ids, total
end

function S.test_datos_de_las_rarezas()
    t.eq(table.concat(Rarities.order, ","), "comun,poco_comun,rara,legendaria")
    local names = { comun = "Común", poco_comun = "Poco común", rara = "Rara", legendaria = "Legendaria" }
    local weights = { comun = 40, poco_comun = 30, rara = 20, legendaria = 10 } -- D-177
    for _, r in ipairs(Rarities.order) do
        t.eq(Rarities[r].name, names[r], "nombre de " .. r)
        t.eq(Rarities[r].weight, weights[r], "peso de " .. r)
    end
    local boss = { comun = 20, poco_comun = 20, rara = 30, legendaria = 30 } -- D-164
    for _, r in ipairs(Rarities.order) do t.eq(Rarities.boss_weights[r], boss[r], "peso de jefe de " .. r) end
    t.eq(#Validate.all(), 0, "los datos validan")
end

-- Reparto de R4.3; Plomo y Fogueo sin rareza, y toda bala de las ofertas con una.
function S.test_reparto_de_las_balas()
    local want = {
        rebote = "comun", doble = "comun", fuego = "comun", esquiva = "comun", whisky = "comun",
        lazo = "poco_comun", plata = "poco_comun",
        punta_hueca = "rara", postas = "rara", cierre = "rara", metralla = "rara", trebol = "rara",
        dinamita = "legendaria",
    }
    for id, r in pairs(want) do t.eq(BulletData[id].rarity, r, "rareza de " .. id) end
    t.eq(BulletData.plomo.rarity, nil)
    t.eq(BulletData.fogueo.rarity, nil)
    for _, id in ipairs(Balance.reward_pool) do t.truthy(BulletData[id].rarity, id .. " lleva rareza") end
    for _, w in ipairs(Weapons.order) do
        for _, id in ipairs(Balance.weapon_pool[w]) do t.truthy(BulletData[id].rarity, id .. " lleva rareza") end
    end
end

-- R4.4: una tirada por bala ofrecida, min(count, tamaño del grupo), con pesos normales o de jefe.
function S.test_mismo_numero_de_tiradas()
    for _, w in ipairs(Weapons.order) do
        local extra = Balance.weapon_pool[w]
        for _, weights in ipairs({ Events.normal_weights(), Rarities.boss_weights }) do
            for _, count in ipairs({ 1, Balance.reward_count, Balance.boss_reward_count, 99 }) do
                for seed = 1, 20 do
                    local rng = counting(seed)
                    local picks = Events.draw(count, rng, extra, weights)
                    local n = math.min(count, #Balance.reward_pool + #extra)
                    t.eq(rng.calls, n, w .. ": tiradas con " .. count)
                    t.eq(#picks, n)
                end
            end
        end
    end
    for _, id in ipairs({ "vendedor", "diligencia" }) do
        local rng = counting(1)
        Events.open(id, rng)
        t.eq(rng.calls, Balance.events[id].offer, id .. ": una tirada por bala")
    end
end

function S.test_balas_distintas_en_una_oferta()
    for _, w in ipairs(Weapons.order) do
        local extra = Balance.weapon_pool[w]
        for _, weights in ipairs({ Events.normal_weights(), Rarities.boss_weights }) do
            for seed = 1, 300 do
                for _, count in ipairs({ Balance.boss_reward_count, 99 }) do
                    local set = {}
                    for _, id in ipairs(Events.draw(count, Rng.new(seed), extra, weights)) do
                        t.truthy(not set[id], w .. ": oferta repetida " .. id)
                        set[id] = true
                    end
                end
            end
        end
    end
end

-- Con 100 000 sorteos, el porcentaje de cada bala y de cada rareza queda a menos de 1 punto de su
-- peso en el grupo (peso / suma de los pesos del grupo).
function S.test_los_porcentajes_siguen_los_pesos()
    local N = 100000
    for _, weights in ipairs({ Events.normal_weights(), Rarities.boss_weights }) do
        local extra = Balance.weapon_pool.revolver
        local ids, total = weighted_pool(extra, weights)
        local got = {}
        local rng = Rng.new(14)
        for _ = 1, N do
            local id = Events.draw(1, rng, extra, weights)[1]
            got[id] = (got[id] or 0) + 1
        end
        local by_rarity, want_rarity = {}, {}
        for _, b in ipairs(ids) do
            local r = BulletData[b.id].rarity
            local pct, want = 100 * (got[b.id] or 0) / N, 100 * b.w / total
            t.truthy(math.abs(pct - want) < 1, string.format("%s: %.2f %% frente a %.2f %%", b.id, pct, want))
            by_rarity[r] = (by_rarity[r] or 0) + pct
            want_rarity[r] = (want_rarity[r] or 0) + want
        end
        for _, r in ipairs(Rarities.order) do
            t.truthy(math.abs((by_rarity[r] or 0) - (want_rarity[r] or 0)) < 1,
                string.format("%s: %.2f %% frente a %.2f %%", r, by_rarity[r] or 0, want_rarity[r] or 0))
        end
    end
end

-- Un peso 0 quita la rareza: sus balas no salen y el grupo es más pequeño.
function S.test_peso_cero_quita_la_rareza()
    local weights = Events.normal_weights()
    weights.legendaria = 0
    for seed = 1, 500 do
        local picks = Events.draw(Balance.boss_reward_count, Rng.new(seed), nil, weights)
        t.eq(#picks, Balance.boss_reward_count)
        t.truthy(not contains(picks, "dinamita"), "sin Dinamita, semilla " .. seed)
    end
    t.eq(#Events.draw(99, Rng.new(1), nil, weights), #Balance.reward_pool - 1, "el grupo pierde la Dinamita")
    local only = { comun = 0, poco_comun = 0, rara = 0, legendaria = 5 }
    t.eq(table.concat(Events.draw(3, Rng.new(1), nil, only), ","), "dinamita", "solo queda la legendaria")
end

-- R4.5: las balas de arma solo con su arma (también con pesos de jefe); vendedor y diligencia sin ellas.
function S.test_balas_de_arma_solo_con_su_arma()
    local all = {}
    for _, w in ipairs(Weapons.order) do
        for _, id in ipairs(Balance.weapon_pool[w]) do all[id] = w end
    end
    for _, w in ipairs(Weapons.order) do
        for _, weights in ipairs({ Events.normal_weights(), Rarities.boss_weights }) do
            for seed = 1, 300 do
                for _, id in ipairs(Events.draw(99, Rng.new(seed), Balance.weapon_pool[w], weights)) do
                    t.truthy(not all[id] or all[id] == w, w .. " ofrece " .. id)
                end
            end
        end
    end
    for seed = 1, 500 do
        for _, id in ipairs({ "vendedor", "diligencia" }) do
            for _, b in ipairs(Events.open(id, Rng.new(seed)).offer) do
                t.truthy(not all[b], id .. " ofrece la bala de arma " .. b)
                t.truthy(contains(Balance.reward_pool, b), id .. " ofrece " .. b)
            end
        end
    end
end

-- Captura los pesos con que la partida llama a Events.draw para la recompensa (las que pasan extra).
local function capture_reward_weights(f)
    local original = Events.draw
    local calls = {}
    Events.draw = function(count, rng, extra, weights)
        if extra ~= nil then calls[#calls + 1] = weights or false end
        return original(count, rng, extra, weights)
    end
    local ok, err = pcall(f, calls)
    Events.draw = original
    if not ok then error(err, 0) end
    return calls
end

-- R4.6: la recompensa de jefe usa boss_weights; las demás, los normales.
function S.test_el_jefe_usa_boss_weights()
    local bosses = 0
    capture_reward_weights(function(calls)
        local run = Run.new("chico", "revolver", 3)
        local c = {}
        for k, v in pairs(run.character) do c[k] = v end
        c.hp = 400
        run.character, run.hp = c, 400
        for n = 1, 6 do
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            t.eq(run.duel.winner, "player", "duelo " .. n)
            local boss = run.opponent.boss
            run:finish_duel()
            local w = calls[#calls]
            t.eq(#calls, n, "una recompensa por victoria")
            if boss then
                bosses = bosses + 1
                t.truthy(w == Rarities.boss_weights, "pesos de jefe, duelo " .. n)
            else
                t.eq(w, false, "pesos normales, duelo " .. n)
            end
            Bot.pass_event(run)
            run:skip_reward()
        end
    end)
    t.eq(bosses, 1, "el duelo 5 es de jefe")
end

-- R4.6: el botín de un Most Wanted usa boss_weights; un reto normal, los normales.
function S.test_el_most_wanted_usa_boss_weights()
    for _, mw in ipairs({ true, false }) do
        local done = false
        local calls = capture_reward_weights(function(calls)
            for seed = 1, 300 do
                local run = Run.new("chico", "revolver", seed, "pvp", { photo = Townsfolk[1], most_wanted = mw })
                Bot.load_and_spin(run)
                Bot.play_duel(run.duel)
                run:finish_duel()
                if run.phase ~= "over" then done = true; return end
            end
        end)
        t.truthy(done, "el bot gana algún reto")
        if mw then
            t.truthy(calls[#calls] == Rarities.boss_weights, "Most Wanted con pesos de jefe")
        else
            t.eq(calls[#calls], false, "reto normal con pesos normales")
        end
    end
end

-- R5.7: una rareza que no existe o una bala de las ofertas sin rareza dan su mensaje.
function S.test_validacion_de_rarezas()
    local bullets = {}
    for id, b in pairs(BulletData) do
        local copy = {}
        for k, v in pairs(b) do copy[k] = v end
        bullets[id] = copy
    end
    bullets.lazo.rarity = "epica"
    bullets.doble.rarity = nil
    local errs = table.concat(Validate.all({ bullets = bullets }), "\n")
    t.truthy(errs:find("bullets.lua, lazo: rareza desconocida 'epica'", 1, true), errs)
    t.truthy(errs:find("bullets.lua, doble: sale en reward_pool y le falta 'rarity'", 1, true), errs)
end

-- Spec 015 R14, D-172: garantía de una Rara o mejor en la recompensa de jefe y Most Wanted.
local function rara_o_mejor(id)
    local r = BulletData[id] and BulletData[id].rarity
    return r == "rara" or r == "legendaria"
end
function S.test_garantia_de_rara_en_el_jefe()
    local weights = Rarities.boss_weights
    local triggered = 0
    for seed = 1, 1500 do
        local plain = Events.draw(Balance.boss_reward_count, Rng.new(seed), nil, weights)
        local picks = Events.draw(Balance.boss_reward_count, Rng.new(seed), nil, weights, "rara")
        t.eq(#picks, #plain, "mismo tamaño, semilla " .. seed)
        local any = false
        for _, id in ipairs(picks) do if rara_o_mejor(id) then any = true end end
        t.truthy(any, "al menos una Rara o mejor, semilla " .. seed)
        for i = 1, #plain - 1 do t.eq(picks[i], plain[i], "mismas tiradas, semilla " .. seed) end
        if picks[#picks] ~= plain[#plain] then triggered = triggered + 1 end
        local seen = {}
        for _, id in ipairs(picks) do t.truthy(not seen[id], "sin repetidas, semilla " .. seed); seen[id] = true end
    end
    t.truthy(triggered > 0, "la garantía llega a actuar con estos pesos")
end
-- Sin Rara ni mejor en el grupo, el sorteo es el normal (y no gasta tiradas de más).
function S.test_garantia_sin_rara_en_el_grupo_es_sorteo_normal()
    local weights = { comun = 5, poco_comun = 5, rara = 0, legendaria = 0 }
    for seed = 1, 200 do
        local a, b = counting(seed), counting(seed)
        local plain = Events.draw(3, a, nil, weights)
        local picks = Events.draw(3, b, nil, weights, "rara")
        t.eq(table.concat(picks, ","), table.concat(plain, ","), "mismo grupo, semilla " .. seed)
        t.eq(b.calls, a.calls, "mismas tiradas, semilla " .. seed)
    end
end
-- Si ya sale una Rara, no hay tirada de más.
function S.test_garantia_no_gasta_tirada_si_ya_hay_rara()
    local weights = { comun = 0, poco_comun = 0, rara = 5, legendaria = 5 }
    local a, b = counting(7), counting(7)
    local plain = Events.draw(3, a, nil, weights)
    local picks = Events.draw(3, b, nil, weights, "rara")
    t.eq(table.concat(picks, ","), table.concat(plain, ","))
    t.eq(b.calls, a.calls, "mismas tiradas")
end
-- La partida pide la garantía solo en jefe y Most Wanted (los pesos de jefe van con ella).
function S.test_la_partida_pide_garantia_con_los_pesos_de_jefe()
    local original = Events.draw
    local calls = {}
    Events.draw = function(count, rng, extra, weights, min_rarity)
        if extra ~= nil then calls[#calls + 1] = { weights = weights, min = min_rarity } end
        return original(count, rng, extra, weights, min_rarity)
    end
    local ok, err = pcall(function()
        local run = Run.new("chico", "revolver", 3)
        local c = {}
        for k, v in pairs(run.character) do c[k] = v end
        c.hp = 400
        run.character, run.hp = c, 400
        for n = 1, 6 do
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            run:finish_duel()
            local call = calls[#calls]
            if call.weights == Rarities.boss_weights then t.eq(call.min, "rara", "jefe con garantía, duelo " .. n)
            else t.eq(call.min, nil, "sin garantía, duelo " .. n) end
            Bot.pass_event(run)
            run:skip_reward()
        end
    end)
    Events.draw = original
    t.truthy(ok, tostring(err))
end
return S
