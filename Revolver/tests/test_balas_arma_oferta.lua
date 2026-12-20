-- Spec 012 R5.1, R5.3, R5.7 (tarea 13): la bala de cada arma sale solo en la recompensa de su arma
-- (no en el vendedor ni en la diligencia), la oferta no repite balas, la bala de arma no cambia el
-- orden del generador de la partida y sus textos (descripción y registro) salen de src/ui/text.lua.
local t = require("tests.t")
local Run = require("src.rules.run")
local Events = require("src.rules.events")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Balance = require("src.data.run")
local Weapons = require("src.data.weapons")
local BulletData = require("src.data.bullets")
local Text = require("src.ui.text")
local S = {}

local function contains(list, x)
    for _, v in ipairs(list or {}) do if v == x then return true end end
    return false
end

-- Partida de El Chico con 400 de salud (gana siempre) con el arma `weapon`.
local function sturdy(weapon, seed)
    local run = Run.new("chico", weapon, seed)
    local c = {}
    for k, v in pairs(run.character) do c[k] = v end
    c.hp = 400
    run.character, run.hp = c, 400
    return run
end

-- Juega `duels` duelos sin elegir nada (pasa eventos y recompensas) y llama a on_win(run, n) en cada
-- victoria, ya con el evento y la recompensa sacados.
local function play(run, duels, on_win)
    for n = 1, duels do
        Bot.load_and_spin(run)
        Bot.play_duel(run.duel)
        if run.duel.winner ~= "player" then return n - 1 end
        run:finish_duel()
        on_win(run, n)
        if run.phase == "event" then run:skip_event() end
        run:skip_reward()
    end
    return duels
end

function S.test_datos_del_grupo_de_arma()
    for _, w in ipairs(Weapons.order) do
        local list = Balance.weapon_pool[w]
        t.eq(type(list), "table", "weapon_pool de " .. w)
        t.eq(#list, 1, "una bala por arma: " .. w)
        t.truthy(BulletData[list[1]], "bala de los datos: " .. list[1])
        t.truthy(not contains(Balance.reward_pool, list[1]), "no está en el grupo común")
    end
    t.eq(Balance.weapon_pool.revolver[1], "trebol")
    t.eq(Balance.weapon_pool.shotgun[1], "postas")
    t.eq(Balance.weapon_pool.carbine[1], "cierre")
    t.eq(Balance.weapon_pool.gatling[1], "metralla")
end

-- Cada bala de arma sale solo en la recompensa de su arma; el vendedor y la diligencia nunca la traen.
function S.test_cada_bala_solo_sale_con_su_arma()
    for _, w in ipairs(Weapons.order) do
        local own = Balance.weapon_pool[w][1]
        local seen = false
        for seed = 1, 4 do
            local won = play(sturdy(w, seed), 8, function(run, n)
                for _, id in ipairs(run.reward) do -- ya sacada, aunque la fase sea "event"
                    if id == own then seen = true end
                    t.truthy(contains(Balance.reward_pool, id) or id == own,
                        w .. ": " .. id .. " en la recompensa del duelo " .. n)
                end
                local ev = run.event and run:event_info()
                for _, id in ipairs(ev and ev.offer or {}) do
                    t.truthy(contains(Balance.reward_pool, id), w .. ": " .. ev.id .. " ofrece " .. id)
                end
            end)
            t.eq(won, 8, w .. ", semilla " .. seed .. ": gana los 8 duelos")
        end
        t.truthy(seen, w .. ": su bala sale alguna vez")
    end
    -- Vendedor y diligencia con muchas semillas: solo el grupo común.
    for seed = 1, 200 do
        for _, id in ipairs({ "vendedor", "diligencia" }) do
            for _, b in ipairs(Events.open(id, Rng.new(seed)).offer) do
                t.truthy(contains(Balance.reward_pool, b), id .. " ofrece " .. b)
            end
        end
    end
end

-- La oferta sigue sin repetir balas, con la del arma sumada y también si se pide todo el grupo.
function S.test_la_oferta_no_repite_balas()
    for _, w in ipairs(Weapons.order) do
        local extra = Balance.weapon_pool[w]
        for seed = 1, 300 do
            for _, count in ipairs({ Balance.reward_count, Balance.boss_reward_count, 99 }) do
                local picks = Events.draw(count, Rng.new(seed), extra)
                t.eq(#picks, math.min(count, #Balance.reward_pool + #extra))
                local set = {}
                for _, id in ipairs(picks) do
                    t.truthy(not set[id], w .. ": oferta repetida " .. id)
                    t.truthy(contains(Balance.reward_pool, id) or contains(extra, id))
                    set[id] = true
                end
            end
        end
    end
end

-- Orden del generador (R7.2, src/rules/run.lua paso 7): la bala de arma no añade tiradas. Con el
-- revólver sin Trébol (weapon_pool.revolver = {}, R5.3) el generador queda igual tras cada oferta.
function S.test_sin_trebol_el_generador_saca_lo_mismo()
    for seed = 1, 50 do
        local a, b = Rng.new(seed), Rng.new(seed)
        local pa = Events.draw(Balance.reward_count, a, { "trebol" })
        local pb = Events.draw(Balance.reward_count, b, nil)
        t.eq(#pa, #pb)
        t.eq(a:random(1000000000), b:random(1000000000), "mismo estado tras la oferta, semilla " .. seed)
    end
    local function trace(seed)
        local out = {}
        play(sturdy("revolver", seed), 6, function(run, n)
            out[#out + 1] = table.concat({ n, run.next_rival_id, tostring(run.next_opponent.condition),
                tostring(run.event and run.event.id), #run.reward, run.rng:get_state() }, "/")
        end)
        return table.concat(out, "\n")
    end
    local with = trace(3)
    local saved = Balance.weapon_pool.revolver
    Balance.weapon_pool.revolver = {}
    local ok, without = pcall(trace, 3)
    Balance.weapon_pool.revolver = saved
    t.truthy(ok, tostring(without))
    t.eq(with, without, "rivales, condiciones, eventos y estado del generador iguales sin Trébol")
end

-- Descripción en la carga y la recompensa (R5.2, R5.7), con los números de src/data/bullets.lua.
function S.test_descripciones()
    t.eq(Text.bullet_desc("postas"), "2 de daño; en una descarga doble, 2 impactos de 2")
    t.eq(Text.bullet_desc("cierre"), "2 de daño; última de la fila: recargas sin perder el turno")
    t.eq(Text.bullet_desc("metralla"), "2 de daño; si toda su ráfaga hace daño, quema 2 turnos")
    t.eq(Text.bullet_desc("trebol"), "4 de daño; si sale tras tu giro, recuperas el giro")
end

local NAMES = { player = "El Chico", rival = "El Forastero" }

-- Líneas de registro de cada bullet_effect y de la recarga gratis del Cierre (R5.7).
function S.test_registro_de_las_balas_de_arma()
    local lines = Text.describe({
        { type = "fire", who = "player", slot = 1, bullet = "postas", volley = 1, volley_of = 2 },
        { type = "bullet_effect", who = "player", effect = "triple", hits = 3 },
        { type = "damage", source = "player", target = "rival", amount = 1, absorbed = 0 },
        { type = "damage", source = "player", target = "rival", amount = 1, absorbed = 0 },
        { type = "damage", source = "player", target = "rival", amount = 1, absorbed = 0 },
        { type = "spent", who = "player", slot = 1, bullet = "postas" },
    }, NAMES)
    t.eq(#lines, 2)
    t.eq(lines[1], "Disparas Postas: 3 impactos, 3 de daño al Forastero.")
    t.eq(lines[2], "Postas: descarga doble, 3 impactos.")

    lines = Text.describe({
        { type = "bullet_effect", who = "player", bullet = "cierre", effect = "free_reload", slot = 8 },
        { type = "bullet_effect", who = "rival", bullet = "cierre", effect = "free_reload", slot = 8, already = true },
        { type = "bullet_effect", who = "player", bullet = "metralla", effect = "burn", turns = 2 },
        { type = "burn", target = "rival", turns = 2, amount = 1, source = "player", bullet = "metralla" },
        { type = "bullet_effect", who = "rival", bullet = "metralla", effect = "burn", turns = 2 },
        { type = "burn", target = "player", turns = 2, amount = 1, source = "rival", bullet = "metralla" },
        { type = "bullet_effect", who = "player", bullet = "trebol", effect = "refund_spin", amount = 1, spins_left = 2 },
        { type = "bullet_effect", who = "rival", bullet = "trebol", effect = "refund_spin", amount = 1, spins_left = 1 },
        { type = "reload", who = "player", bullets = {}, forced = true, free = true },
        { type = "reload", who = "rival", bullets = {}, forced = true, free = true },
    }, NAMES)
    t.eq(lines[1], "Cierre: última de la fila; tu siguiente recarga no te cuesta el turno.")
    t.eq(lines[2], "Cierre (El Forastero): ya tenía una recarga gratis; no se acumula.")
    t.eq(lines[3], "Metralla: toda la ráfaga hace daño; lo quema 2 turnos.")
    t.eq(lines[4], "Metralla (El Forastero): toda la ráfaga hace daño; te quema 2 turnos.")
    t.eq(lines[5], "Trébol: sale tras tu giro; recuperas 1 giro (quedan 2 giros).")
    t.eq(lines[6], "Trébol (El Forastero): sale tras su giro; recupera 1 giro.")
    t.eq(lines[7], Text.FREE_RELOAD_LOG)
    t.eq(lines[8], "El Forastero recarga el tambor sin perder el turno (Cierre).")
    t.eq(#lines, 8, "la quemadura de la Metralla no lleva línea propia")
end

-- Cada bullet_effect de un duelo real tiene línea de registro (las cuatro armas, los dos lados).
function S.test_cada_efecto_real_tiene_linea()
    local Duel = require("src.rules.duel")
    local cases = {
        { "shotgun", { "postas", "postas" } },
        { "carbine", { "cierre" } },
        { "gatling", { "metralla", "metralla", "metralla" } },
    }
    for _, c in ipairs(cases) do
        local w = Weapons[c[1]]
        local list = {}
        for i = 1, w.capacity do list[i] = c[2][i] or false end
        local d = Duel.new({ name = "J", hp = 20, bullets = list }, { name = "R", hp = 30, bullets = list }, 1, w, nil, w)
        d.first = nil -- sin el primer turno de un solo disparo (Spec 015 R2.3)
        if d:can_choose_spin() then d:player_choose_spin(1) end
        d.player.cylinder.pointer = 1
        local ev = w.independent_barrels and d:player_fire_slots({ 1, 2 }) or d:player_fire()
        local n = 0
        for _, e in ipairs(ev) do if e.type == "bullet_effect" then n = n + 1 end end
        t.truthy(n >= 1, c[1] .. ": hay efecto de bala de arma")
        local lines = Text.describe(ev, NAMES)
        local found = 0
        for _, l in ipairs(lines) do
            for _, id in ipairs(c[2]) do
                if l:sub(1, #Text.bullet_name(id) + 1) == Text.bullet_name(id) .. ":"
                    or l:sub(1, #Text.bullet_name(id) + 2) == Text.bullet_name(id) .. " (" then
                    found = found + 1
                    break
                end
            end
        end
        t.eq(found, n, c[1] .. ": una línea por efecto")
    end
end

-- Valor para el bot (D-139): las cuatro tienen valor propio y el bot puede elegirlas.
function S.test_valor_para_el_bot()
    for _, w in ipairs(Weapons.order) do
        local id = Balance.weapon_pool[w][1]
        t.truthy(Bot.VALUE[id], "valor de " .. id)
        t.truthy(Bot.VALUE[id] > Bot.VALUE.fogueo, id .. " vale más que el Fogueo")
    end
end

return S
