-- Sorteo de balas y elección por turnos del modo Al azar (Spec 017 R7.4, R8, R9.1 a R9.5).
local t = require("tests.t")
local Draft = require("src.rules.draft")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Azar = require("src.data.azar")
local Balance = require("src.data.run")
local Bullets = require("src.data.bullets")
local Rarities = require("src.data.rarities")
local Weapons = require("src.data.weapons")
local Validate = require("src.rules.validate")
local S = {}

local function allowed(weapon_id)
    local ok = {}
    for _, id in ipairs(Draft.candidates(weapon_id)) do ok[id] = true end
    return ok
end

function S.test_el_numero_de_balas_sale_de_los_datos_y_las_recamaras()
    for _, wid in ipairs(Weapons.order) do
        local w = Weapons[wid]
        local base = math.floor(w.capacity * Azar.base_share)
        local each = w.capacity - base + Azar.reserve
        t.eq(Draft.base(w), base, wid)
        t.eq(Draft.picks_each(w), each, wid)
        local pool = Draft.roll(Rng.new(5), wid)
        t.eq(#pool, 2 * each, wid)
    end
end

function S.test_las_cifras_de_cada_arma_de_hoy()
    -- Tabla de D-202; si se cambian los datos, esta prueba avisa de que cambia lo que ve el jugador.
    local want = { revolver = { 3, 4, 8 }, shotgun = { 1, 2, 4 }, carbine = { 4, 5, 10 }, gatling = { 4, 6, 12 } }
    for wid, v in pairs(want) do
        t.eq(Draft.base(wid), v[1], wid); t.eq(Draft.picks_each(wid), v[2], wid); t.eq(Draft.pool_size(wid), v[3], wid)
    end
end

function S.test_solo_salen_balas_con_rareza_del_grupo_y_la_del_arma_sorteada()
    for _, wid in ipairs(Weapons.order) do
        local ok = allowed(wid)
        t.eq(ok.plomo, nil); t.eq(ok.fogueo, nil)
        for seed = 1, 60 do
            local copies = {}
            for _, id in ipairs(Draft.roll(Rng.new(seed), wid)) do
                t.truthy(ok[id], wid .. " no puede sacar " .. id)
                copies[id] = (copies[id] or 0) + 1
                t.truthy(copies[id] <= Azar.max_copies, "demasiadas copias de " .. id)
            end
        end
    end
    -- la bala de otra arma no sale
    t.eq(allowed("revolver").postas, nil); t.eq(allowed("shotgun").trebol, nil)
    t.truthy(allowed("gatling").metralla)
end

function S.test_el_reparto_por_rareza_sigue_los_pesos()
    local rng = Rng.new(11)
    local cand = Draft.candidates("revolver")
    local count, total_w, n = {}, 0, 20000
    for _, id in ipairs(cand) do total_w = total_w + Rarities[Bullets[id].rarity].weight end
    for _ = 1, n do
        local r = Bullets[Draft.draw_one(rng, cand)].rarity
        count[r] = (count[r] or 0) + 1
    end
    for _, r in ipairs(Rarities.order) do
        local expected = 0
        for _, id in ipairs(cand) do
            if Bullets[id].rarity == r then expected = expected + Rarities[r].weight end
        end
        t.near((count[r] or 0) / n * 100, expected / total_w * 100, 2, r)
    end
end

function S.test_la_lista_sale_ordenada_por_rareza_y_por_el_grupo()
    local order_of = {}
    for i, id in ipairs(Draft.candidates("revolver")) do order_of[id] = i end
    local rank = {}
    for i, r in ipairs(Rarities.order) do rank[r] = i end
    for seed = 1, 30 do
        local pool = Draft.roll(Rng.new(seed), "revolver")
        for i = 2, #pool do
            local a, b = pool[i - 1], pool[i]
            local ra, rb = rank[Bullets[a].rarity], rank[Bullets[b].rarity]
            t.truthy(ra > rb or (ra == rb and order_of[a] <= order_of[b]), "orden roto en " .. a .. ", " .. b)
        end
    end
end

function S.test_misma_semilla_misma_lista_y_otra_semilla_otra()
    local a = table.concat(Draft.roll(Rng.new(3), "gatling"), ",")
    t.eq(table.concat(Draft.roll(Rng.new(3), "gatling"), ","), a)
    local different = false
    for seed = 4, 30 do
        if table.concat(Draft.roll(Rng.new(seed), "gatling"), ",") ~= a then different = true end
    end
    t.truthy(different, "otras semillas dan otras listas")
end

function S.test_el_tope_de_copias_se_respeta_con_pocos_candidatos()
    -- con una sola bala candidata solo puede salir max_copies veces y el sorteo se para
    local saved = Balance.reward_pool
    local saved_w = Balance.weapon_pool
    Balance.reward_pool = { "rebote" }
    Balance.weapon_pool = {}
    local ok, pool = pcall(Draft.roll, Rng.new(1), "revolver")
    Balance.reward_pool, Balance.weapon_pool = saved, saved_w
    t.truthy(ok, tostring(pool))
    t.eq(#pool, Azar.max_copies)
end

local function new_draft(first)
    return Draft.new({ "a", "b", "c", "d" }, first or "rival", 2)
end

function S.test_elige_primero_el_lado_indicado_y_los_turnos_alternan()
    local d = new_draft("rival")
    t.eq(d.turn, "rival")
    t.truthy(d:pick("rival", 3))
    t.eq(d.turn, "player")
    t.truthy(d:pick("player", 1))
    t.eq(d.turn, "rival")
    t.eq(new_draft("player").turn, "player")
end

function S.test_cada_lado_acaba_con_su_numero_y_draft_done_sale_con_la_ultima()
    local d = new_draft("rival")
    local last
    for i, side in ipairs({ "rival", "player", "rival", "player" }) do
        local ev = d:pick(side, i)
        t.truthy(ev)
        last = ev
        t.eq(ev[1].type, "draft_pick"); t.eq(ev[1].side, side); t.eq(ev[1].bullet, ({ "a", "b", "c", "d" })[i])
        t.eq(ev[2] ~= nil, i == 4)
    end
    t.eq(last[2].type, "draft_done")
    t.eq(#d.picks.player, 2); t.eq(#d.picks.rival, 2)
    t.truthy(d.done)
    local ev, why = d:pick("player", 1)
    t.eq(ev, nil); t.truthy(why)
end

function S.test_una_eleccion_no_valida_se_rechaza_sin_cambiar_nada()
    local d = new_draft("rival")
    local function untouched(side, index)
        local ev, why = d:pick(side, index)
        t.eq(ev, nil); t.truthy(why)
        t.eq(d.turn, "rival"); t.eq(#d.picks.player + #d.picks.rival, 0)
        for i = 1, 4 do t.eq(d.taken[i], nil) end
    end
    untouched("player", 1)  -- fuera de turno
    untouched("rival", 9)   -- fuera de la lista
    untouched("rival", 0)
    untouched("rival", 1.5)
    untouched("nadie", 1)
    t.truthy(d:pick("rival", 2))
    local ev, why = d:pick("player", 2) -- bala ya cogida
    t.eq(ev, nil); t.truthy(why)
    t.eq(d.turn, "player"); t.eq(#d.picks.player, 0)
end

function S.test_el_bot_coge_la_de_mas_valor_y_en_empate_la_de_menor_indice()
    local d = Draft.new({ "esquiva", "fuego", "rebote", "fuego", "dinamita" }, "rival", 2)
    t.eq(Bot.draft_pick(d, "rival", "chico", "revolver"), 5) -- Dinamita vale más
    d:pick("rival", 5)
    t.eq(Bot.draft_pick(d, "player", "chico", "revolver"), 2) -- dos Fuego: la de menor índice
    d:pick("player", 2)
    t.eq(Bot.draft_pick(d, "rival", "chico", "revolver"), 4)
    d:pick("rival", 4); d:pick("player", 3); d:pick("rival", 1)
    t.eq(Bot.draft_pick(d, "rival", "chico", "revolver"), nil)
end

function S.test_el_bot_elige_siempre_igual_con_los_mismos_datos()
    local pool = Draft.roll(Rng.new(8), "carbine")
    local a = Bot.draft_pick(Draft.new(pool, "rival", 5), "rival", "viuda", "carbine")
    for _ = 1, 5 do
        t.eq(Bot.draft_pick(Draft.new(pool, "rival", 5), "rival", "viuda", "carbine"), a)
    end
end

function S.test_los_datos_de_azar_se_validan_con_mensaje_en_espanol()
    t.eq(#Validate.all(), 0)
    local function errs(patch)
        local a = {}
        for k, v in pairs(Azar) do a[k] = v end
        for k, v in pairs(patch) do a[k] = v end
        return Validate.all({ azar = a })
    end
    local e = errs({ base_share = 1 })
    t.eq(#e, 1); t.truthy(e[1]:find("base_share", 1, true))
    e = errs({ first_pick = "nadie" }); t.eq(#e, 1); t.truthy(e[1]:find("first_pick", 1, true))
    e = errs({ max_copies = 0 }); t.eq(#e, 1)
    e = errs({ reserve = -1 }); t.eq(#e, 1)
    e = errs({ base_bullet = "no_existe" }); t.eq(#e, 1)
    e = errs({ distinct_characters = "si" }); t.eq(#e, 1)
end

return S
