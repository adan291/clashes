-- Pantalla de los eventos del camino (Spec 004 R4.3). Sin ventana: se sustituye Screens.switch
-- para anotar a qué pantalla se pasa, y no se dibuja nada.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local EventView = require("src.ui.event_view")
local Reward = require("src.ui.reward")
local DuelView = require("src.ui.duel_view")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Balance = require("src.data.run")
local S = {}

local Cfg = Balance.events

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

-- Partida real en fase "event" con ese evento tras ganar el duelo 1 (desde la semilla from).
-- fill: balas que se añaden a la cartuchera antes de empezar.
local function run_with(id, from, fill)
    for seed = from or 1, (from or 1) + 3000 do
        local run = Run.new("chico", seed)
        for _, b in ipairs(fill or {}) do run.bandolier:add(b) end
        run:close_and_spin()
        Bot.play_duel(run.duel)
        if run.duel.winner == "player" then
            run:finish_duel()
            if run.phase == "event" and run:event_info().id == id then return run, seed end
        end
    end
    error("no sale " .. id)
end

local function open(id, from, fill)
    local run, seed = run_with(id, from, fill)
    EventView:enter(run, seed)
    return run, seed
end

local function press(key)
    return capture(function() EventView:keypressed(key) end)
end

local function find(list, kind)
    for _, x in ipairs(list) do if x.kind == kind then return x end end
end

local FULL = { "fogueo", "fogueo", "fogueo" } -- El Chico tiene 7: con 3 más, 10 de 10 (1-4 Plomo, fijos)

function S.test_cada_evento_tiene_frase_opciones_y_seguir_dentro_del_lienzo()
    local expected = { vendedor = 4, diligencia = 4, saloon = 2, enterrador = 1 }
    for id, n in pairs(expected) do
        open(id)
        local T = EventView.TEXT[id]
        t.truthy(T and T.title ~= "" and T.phrase ~= "" and T.rule() ~= "", "textos de " .. id)
        local cards = EventView:cards()
        t.eq(#cards, n, "opciones de " .. id)
        for i, c in ipairs(cards) do
            local r = EventView.card_rect(i, n)
            t.truthy(r.x >= 8 and r.x + r.w <= 628 and r.y >= 80 and r.y + r.h <= 190, "tarjeta dentro de " .. id)
            if i > 1 then
                local o = EventView.card_rect(i - 1, n)
                t.truthy(o.x + o.w < r.x, "tarjetas sin pisarse en " .. id)
            end
            t.eq(c.key, tostring(i))
        end
        local go = find(EventView:targets(), "go")
        t.eq(go.label, "[Espacio] Seguir")
    end
end

function S.test_espacio_sigue_sin_cambiar_nada_en_los_cuatro()
    for _, id in ipairs(Cfg.list) do
        local run, seed = open(id)
        local hp, list = run.hp, run.bandolier:list()
        local go = press("space")
        t.eq(go.screen, Reward, id)
        t.eq(go.args[1], run)
        t.eq(go.args[2], seed)
        t.truthy(go.args[3].after_event, "la recompensa no repite la curación")
        t.eq(run.phase, "reward")
        t.eq(run.hp, hp)
        t.eq(table.concat(run.bandolier:list(), ","), table.concat(list, ","))
    end
end

function S.test_espacio_sigue_tambien_a_mitad_de_eleccion()
    local run = open("vendedor")
    local list = run.bandolier:list()
    press("1")
    t.eq(EventView:pickable(2), false, "el Plomo no se da (D-123)")
    press("5")
    t.eq(#EventView.pairs, 1)
    t.eq(press("space").screen, Reward)
    t.eq(table.concat(run.bandolier:list(), ","), table.concat(list, ","), "sin confirmar no cambia")
end

function S.test_vendedor_cambia_dos_y_no_deja_un_tercero()
    local run = open("vendedor")
    local ev, list = run:event_info(), run.bandolier:list()
    t.eq(press("1"), nil)
    t.eq(EventView.mode, "give")
    t.eq(press("5"), nil) -- la 5 de la cartuchera (las 1-4 son Plomo, fijo)
    t.eq(EventView.mode, nil)
    t.eq(EventView:choice() ~= nil, true, "un cambio ya se puede confirmar")
    press("3")
    press("6")
    t.eq(#EventView.pairs, 2)
    -- un tercero no: la tarjeta 4 está apagada
    press("4")
    t.eq(EventView.mode, nil)
    t.eq(EventView:cards()[4].enabled, false)
    -- Retroceso deshace el último cambio y se puede rehacer
    press("backspace")
    t.eq(#EventView.pairs, 1)
    press("3")
    press("6")
    local go = press("return")
    t.eq(go.screen, Reward)
    local now = run.bandolier:list()
    t.eq(now[5], ev.offer[1])
    t.eq(now[6], ev.offer[3])
    for p = 1, #list do
        if p ~= 5 and p ~= 6 then t.eq(now[p], list[p]) end
    end
end

function S.test_vendedor_no_da_dos_veces_la_misma_bala()
    open("vendedor")
    press("1")
    press("5")
    press("3")
    t.eq(EventView:pickable(5), false, "la 5 ya se dio")
    press("5")
    t.eq(EventView.mode, "give", "sigue esperando otra bala")
    t.eq(#EventView.pairs, 1)
end

function S.test_diligencia_coger_con_hueco_y_con_cartuchera_llena()
    local run = open("diligencia")
    local ev, size = run:event_info(), run.bandolier:size()
    local go = press("2")
    t.eq(go.screen, Reward, "con hueco se coge sin más")
    t.eq(run.bandolier:size(), size + 1)
    t.eq(run.bandolier:list()[size + 1], ev.offer[2])

    run = open("diligencia", 1, FULL)
    ev = run:event_info()
    t.eq(run.bandolier:size(), run.bandolier.max)
    t.eq(press("1"), nil)
    t.eq(EventView.mode, "discard")
    t.eq(press("return"), nil, "sin marcar la que sale no se confirma")
    press("3")
    t.eq(EventView.marks[1], nil, "el Plomo no sale (D-123)")
    press("6")
    go = press("return")
    t.eq(go.screen, Reward)
    t.eq(run.bandolier:size(), run.bandolier.max)
    t.eq(run.bandolier:list()[run.bandolier.max], ev.offer[1])
end

function S.test_diligencia_asalto_cuesta_salud_y_pide_las_que_no_caben()
    local run = open("diligencia")
    local hp, size = run.hp, run.bandolier:size()
    press("4")
    t.eq(EventView.mode, "rob")
    local go = press("return")
    t.eq(go.screen, Reward)
    t.eq(run.hp, math.max(1, hp - Cfg.diligencia.rob_cost))
    t.eq(run.bandolier:size(), size + Cfg.diligencia.offer)

    run = open("diligencia", 1, FULL)
    run.hp = 9 -- con salud de sobra para asaltar, sea cual sea la semilla que encuentre
    hp = run.hp
    press("4")
    t.eq(EventView.mode, "rob")
    t.eq(press("return"), nil)
    press("1") -- Plomo: no se marca (D-123)
    press("5")
    press("6")
    t.eq(EventView:choice(), nil, "faltan descartes")
    press("7")
    press("8") -- una más que las que hacen falta: sustituye a la más antigua
    t.eq(#EventView.marks, Cfg.diligencia.offer)
    go = press("return")
    t.eq(go.screen, Reward)
    t.eq(run.hp, math.max(1, hp - Cfg.diligencia.rob_cost))
    t.eq(run.bandolier:size(), run.bandolier.max)
end

function S.test_saloon_cura_o_paga_por_una_bala_que_admite_bonus()
    local run = open("saloon")
    local hp = run.hp
    t.eq(press("1").screen, Reward)
    t.eq(run.hp, math.min(run.character.hp, hp + Cfg.saloon.heal))

    run = open("saloon", 1, { "esquiva" })
    hp = run.hp
    t.truthy(hp - Cfg.saloon.cost >= 1, "hay salud para pagar")
    press("2")
    t.eq(EventView.mode, "bonus")
    local pos = run.bandolier:size() -- la Esquiva añadida
    t.eq(EventView:pickable(pos), false, "Esquiva no admite +1")
    press(tostring(pos % 10))
    t.eq(EventView:choice(), nil)
    press("1")
    local id = run.bandolier:list()[1]
    t.eq(press("return").screen, Reward)
    t.eq(run.hp, hp - Cfg.saloon.cost)
    t.eq(run.bonus_next_duel.bullet_id, id)
    t.eq(run.bonus_next_duel.amount, Cfg.saloon.bonus)
end

function S.test_saloon_sin_salud_para_pagar_apaga_la_opcion()
    local run = open("saloon")
    run.hp = Cfg.saloon.cost -- pagar dejaría 0
    EventView:enter(run, 1)
    local c = EventView:cards()[2]
    t.eq(c.enabled, false)
    t.truthy(c.text:find("salud", 1, true), c.text)
    press("2")
    t.eq(EventView.mode, nil)
end

function S.test_enterrador_quita_una_y_no_baja_del_minimo()
    local run = open("enterrador")
    local list = run.bandolier:list()
    press("1")
    t.eq(EventView.mode, "remove")
    press("3")
    t.eq(press("return").screen, Reward)
    t.eq(run.bandolier:size(), #list - 1)
    table.remove(list, 3)
    t.eq(table.concat(run.bandolier:list(), ","), table.concat(list, ","))

    run = open("enterrador")
    while run.bandolier:size() > Cfg.enterrador.min do run.bandolier:remove(1) end
    EventView:enter(run, 1)
    t.eq(EventView:cards()[1].enabled, false)
    press("1")
    t.eq(EventView.mode, nil)
    t.eq(press("space").screen, Reward, "solo queda seguir")
end

function S.test_raton_en_coordenadas_de_ventana()
    local run = open("saloon")
    local hp = run.hp
    local r = EventView.card_rect(1, 2)
    local go = capture(function() EventView:mousepressed((r.x + 5) * 2, (r.y + 5) * 2, 1) end)
    t.eq(go.screen, Reward)
    t.eq(run.hp, math.min(run.character.hp, hp + Cfg.saloon.heal))

    open("enterrador")
    local G = EventView.L.go
    go = capture(function() EventView:mousepressed((G.x + 5) * 2, (G.y + 5) * 2, 1) end)
    t.eq(go.screen, Reward)
end

function S.test_el_duelo_ganado_con_evento_abre_la_pantalla_del_evento()
    local run, seed = run_with("vendedor")
    -- rehacer la misma partida hasta antes de finish_duel
    local r = Run.new("chico", seed)
    r:close_and_spin()
    Bot.play_duel(r.duel)
    local go = capture(function() DuelView.continue({ run = r, seed = seed }) end)
    t.eq(go.screen, EventView)
    t.eq(r.phase, "event")
    t.eq(r:event_info().id, run:event_info().id)
end

function S.test_recompensa_tras_evento_no_repite_la_curacion()
    local run = open("saloon")
    press("1")
    Reward:enter(run, 1, { after_event = true })
    local h = Reward.shown_heal(Reward)
    t.eq(h.before, run.hp)
    t.eq(h.after, run.hp)
    t.eq(h.gain, 0)
    Reward:enter(run, 1)
    t.eq(Reward.shown_heal(Reward).gain, run.healed, "sin evento, la de la regla")
end

-- Propiedad: con cualquier secuencia de teclas y clics, la pantalla no cambia la partida mientras
-- sigue en el evento, y al salir la partida está en la recompensa con una cartuchera y salud válidas.
function S.test_propiedad_entradas_al_azar()
    local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "return", "backspace", "space", "x" }
    local rng = Rng.new(99)
    local from = 1
    for round = 1, 40 do
        local id = Cfg.list[(round - 1) % #Cfg.list + 1]
        local fill = (round % 3 == 0) and FULL or nil
        local run, seed = run_with(id, from, fill)
        from = seed + 1
        EventView:enter(run, seed)
        local hp, list = run.hp, table.concat(run.bandolier:list(), ",")
        local left = false
        for _ = 1, 30 do
            local go
            if rng:random(4) == 1 then
                local x, y = rng:random(640) - 1, rng:random(360) - 1
                go = capture(function() EventView:pointer_down(x, y) end)
            else
                local k = keys[rng:random(#keys)]
                go = capture(function() EventView:keypressed(k) end)
            end
            if go then
                t.eq(go.screen, Reward)
                left = true
                break
            end
            t.eq(run.phase, "event", "sigue en el evento")
            t.eq(run.hp, hp, "la salud no cambia sin confirmar")
            t.eq(table.concat(run.bandolier:list(), ","), list, "la cartuchera no cambia sin confirmar")
        end
        if left then
            t.eq(run.phase, "reward")
            t.truthy(run.hp >= 1 and run.hp <= run.character.hp, "salud válida")
            local n = run.bandolier:size()
            t.truthy(n >= Cfg.enterrador.min and n <= run.bandolier.max, "cartuchera válida: " .. n)
        end
    end
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
