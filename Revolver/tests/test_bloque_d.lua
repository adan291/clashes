-- Bloque D de las notas de juego (D-123): cartuchera inicial de 4 Plomo y 1 Fogueo para todos,
-- +10 de salud, Plomo fijo (solo el Enterrador lo quita), escalado de los rivales desde el duelo 2
-- y pistoleros del pueblo con cargas válidas. Datos reales (sin fixture).
local t = require("tests.t")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local RunData = require("src.data.run")
local Townsfolk = require("src.data.townsfolk")
local Bandolier = require("src.rules.bandolier")
local Opponents = require("src.rules.opponents")
local Events = require("src.rules.events")
local Run = require("src.rules.run")
local Health = require("src.rules.health")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local S = {}

local function counts(list)
    local c = {}
    for _, id in ipairs(list) do if id then c[id] = (c[id] or 0) + 1 end end
    return c
end

function S.test_cartuchera_inicial_4_plomo_1_fogueo_para_todos()
    for _, id in ipairs(Characters.sim_order) do
        local c = Characters[id]
        local n = counts(c.bandolier)
        t.eq(#c.bandolier, 5, id)
        t.eq(n.plomo, 4, id .. " plomo"); t.eq(n.fogueo, 1, id .. " fogueo")
        -- la carga inicial usa las 5 y deja la recámara 6 vacía
        local l = counts(c.bullets)
        t.eq(l.plomo, 4, id .. " carga plomo"); t.eq(l.fogueo, 1, id .. " carga fogueo")
        t.eq(c.bullets[6], false, id .. " recámara 6 vacía")
    end
end

function S.test_salud_subida_10()
    local base = { chico = 10, tahur = 11, viuda = 9, juana = 9, predicador = 9 }
    -- Spec 015 tarea 17 (D-177): La Viuda baja de 38 a 34. Spec 016 R9: El Chico 40 -> 36, La Viuda 34 -> 36,
    -- Juana y El Predicador 38 -> 36.
    local cut = { chico = 4, viuda = 2, juana = 2, predicador = 2 }
    for id, hp in pairs(base) do t.eq(Characters[id].hp, (hp + 10) * 2 - (cut[id] or 0), id .. " (D-123; x2, Spec 014)") end
end
function S.test_salud_real_con_la_trilladora()
    for _, id in ipairs(Characters.sim_order) do
        local g = Run.new(id, "gatling", 1)
        local want = ({ chico = 30, tahur = 32, viuda = 30, juana = 22, predicador = 30 })[id]
        t.eq(Health.max(g), want, id); t.eq(g.hp, want, id .. " empieza llena")
    end
end

function S.test_salud_por_arma_separa_polvorin_de_horca()
    local W = require("src.data.weapons")
    for _, row in ipairs({
        { "revolver", "juana", 40, 36 }, { "revolver", "tahur", 44, 42 },
        { "revolver", "viuda", 34, 36 },
        { "carbine", "juana", 38, 34 },
        { "shotgun", "viuda", 24, 32 }, { "shotgun", "juana", 38, 32 },
        { "carbine", "viuda", 36, 34 }, { "carbine", "tahur", 40, 40 },
        { "gatling", "juana", 22, 30 }, { "gatling", "tahur", 32, 36 },
    }) do
        local wid, id = row[1], row[2]
        for _, mode in ipairs({ "pve", "camino", "daily", "practice" }) do
            local r = Run.new(id, wid, 7, mode, { rival = "capitan" })
            t.eq(r.hp, row[3], mode)
            r:close_and_spin()
            t.eq(r.duel.player.max_hp, row[3])
        end
        for _, mode in ipairs({ "pvp", "azar" }) do
            t.eq(Health.max({ mode = mode, character = Characters[id], weapon = W[wid] }), row[4])
        end
    end
end

function S.test_balance_jefes_y_prevision_del_armero()
    t.eq(Rivals.capitan.bullets[1], "dinamita")
    t.eq(Rivals.capitan.hp + Opponents.bonus_hp(5), 44)
    t.eq(Rivals.juez.hp + Opponents.bonus_hp(10), 46)
    local r = Run.new("juana", "gatling", 7, "camino")
    local after = assert(require("src.ui.event_view").preview(r, { id = "armero" }, { upgrade = "plomo", pay_hp = true }))
    t.eq(Health.max(after), 22 - RunData.events.armero.max_hp_cost)
    t.eq(Health.max(r), 22)
    t.eq(r.upgrades.plomo, nil)
end

function S.test_rivales_escalan_desde_el_duelo_2()
    t.eq(Opponents.bonus_hp(1), 0)
    t.eq(Opponents.bonus_hp(2), 2); t.eq(Opponents.bonus_hp(3), 2)
    t.eq(Opponents.bonus_hp(4), 4); t.eq(Opponents.bonus_hp(10), 10)
    t.truthy(Rivals.juez.hp + Opponents.bonus_hp(10) > Rivals.capitan.hp + Opponents.bonus_hp(5),
        "el jefe final tiene más salud que el primero")
end

function S.test_plomo_fijo_en_recompensa()
    local run = Run.new("chico", "revolver", 1)
    for _ = 1, 5 do run.bandolier:add("rebote") end -- llena: 4 plomo, fogueo y 5 rebote
    run.phase, run.reward = "reward", { "doble", "fuego", "lazo" }
    t.eq(pcall(run.choose_reward, run, "doble", 1), false, "el Plomo de la posición 1 no sale")
    t.eq(run.bandolier:count("plomo"), 4)
    t.truthy(pcall(run.choose_reward, run, "doble", 5), "el Fogueo sí sale")
    t.eq(run.bandolier:count("doble"), 1)
end

function S.test_plomo_fijo_en_vendedor_y_diligencia_pero_no_en_enterrador()
    local function with_event(id, offer)
        local run = Run.new("chico", "revolver", 1)
        run.phase = "event"
        run.event = { id = id, offer = offer }
        return run
    end
    local run = with_event("vendedor", { "doble", "fuego", "lazo", "plata" })
    local ok, why = Events.apply(run, run.event, { swaps = { { give = 1, take = 1 } } })
    t.eq(ok, nil); t.truthy(why:find("Enterrador", 1, true), why)
    t.truthy(Events.apply(run, run.event, { swaps = { { give = 5, take = 1 } } }), "el Fogueo sí se cambia")
    run = with_event("diligencia", { "doble", "fuego", "lazo" })
    for _ = 1, 5 do run.bandolier:add("rebote") end
    t.eq((Events.apply(run, run.event, { take = 1, discard = 2 })), nil, "no sale un Plomo")
    t.eq((Events.apply(run, run.event, { rob = true, discards = { 1, 6, 7 } })), nil, "asaltar tampoco tira Plomo")
    t.truthy(Events.apply(run, run.event, { rob = true, discards = { 6, 7, 8 } }))
    run = with_event("enterrador")
    t.truthy(Events.apply(run, run.event, { remove = 1 }), "el Enterrador sí quita un Plomo")
    t.eq(run.bandolier:count("plomo"), 3)
    t.eq(RunData.events.enterrador.min, 4)
end

-- Bot y bot al azar nunca intentan tirar un Plomo: partidas enteras sin error.
function S.test_los_bots_respetan_el_plomo_fijo()
    for seed = 1, 30 do
        local ok, err = pcall(Bot.play_run, "tahur", seed, false, "revolver")
        t.truthy(ok, "bot, semilla " .. seed .. ": " .. tostring(err))
        ok, err = pcall(Bot.play_run, "juana", seed, true, "revolver")
        t.truthy(ok, "azar, semilla " .. seed .. ": " .. tostring(err))
    end
end

-- Pistoleros del pueblo: carga hecha con su cartuchera; los de racha 9 o más, con carga propia.
function S.test_pistoleros_del_pueblo_con_carga_valida()
    for _, p in ipairs(Townsfolk) do
        local left = counts(p.bandolier.bullets)
        for _, id in ipairs(p.load) do
            if id then
                left[id] = (left[id] or 0) - 1
                t.truthy(left[id] >= 0, p.name .. ": " .. id .. " sale de su cartuchera")
            end
        end
        local c = Characters[p.character]
        if p.streak >= 9 then
            local same = true
            for s = 1, #c.bullets do if p.load[s] ~= c.bullets[s] then same = false end end
            t.truthy(not same, "carga propia " .. p.name)
        end
    end
    t.eq(Townsfolk[#Townsfolk].load[3], "punta_hueca", "Reina del Polvo")
end
return S
