-- Spec 015 R4 (D-168): Corte de El Tahúr con armas sin giro (Recortada, Carabina, Trilladora).
-- Reglas, bot, rival de las fotos, registro, repetición, texto y tecla C.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Rng = require("src.rules.rng")
local Replay = require("src.rules.replay")
local Traits = require("src.rules.traits")
local Run = require("src.rules.run")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Townsfolk = require("src.data.townsfolk")
local DuelView = require("src.ui.duel_view")
local Text = require("src.ui.text")
local S = {}

local TAHUR = Characters.tahur
local NO_SPIN = { "shotgun", "carbine", "gatling" }

local function of_type(events, ty, who)
    local out = {}
    for _, e in ipairs(events) do
        if e.type == ty and (who == nil or e.who == who) then out[#out + 1] = e end
    end
    return out
end

-- El Tahúr con `weapon` contra un rival con revólver sin balas (solo clic).
local function duel(weapon, bullets, rival)
    local p = { name = "T", hp = 40, bullets = bullets, trait = TAHUR.trait }
    local r = rival or { name = "R", hp = 80, bullets = {} }
    return Duel.new(p, r, 1, Weapons[weapon], nil, Weapons.revolver)
end

function S.test_el_dato_y_el_arma_deciden()
    t.eq(TAHUR.trait.no_spin.kind, "cut")
    t.eq(Traits.cut_per_reload(TAHUR, Weapons.revolver), nil, "con el revólver, su giro de siempre")
    for _, id in ipairs(NO_SPIN) do
        t.truthy(not Traits.weapon_spins(Weapons[id]), id .. " no gira")
        t.eq(Traits.cut_per_reload(TAHUR, Weapons[id]), TAHUR.trait.no_spin.per_reload, id)
    end
    for _, id in ipairs(Characters.sim_order) do
        if id ~= "tahur" then t.eq(Traits.cut_per_reload(Characters[id], Weapons.carbine), nil, id .. " sin Corte") end
    end
    -- El formato viejo (texto) lleva el Corte del dato.
    t.eq(Traits.cut_per_reload({ trait = "choose_spin" }, Weapons.carbine), 1)
end

function S.test_con_el_revolver_no_hay_corte()
    local d = duel("revolver", { "plomo", "plomo", "plomo" })
    if d:can_choose_spin() then d:player_choose_spin(1) end
    t.eq(d.player.cuts_left, 0)
    t.truthy(not d:can_cut()); t.truthy(not pcall(function() d:player_cut(1) end))
    -- Partidas del bot con el revólver: ni un Corte (la huella de esas partidas no cambia).
    for seed = 1, 6 do
        local _, run = Bot.play_run("tahur", seed, seed % 2 == 0, "revolver")
        for _, a in ipairs(run.actions) do t.truthy(a.t ~= "cut", "semilla " .. seed) end
    end
end

function S.test_carabina_adelante_y_atras_una_vez_por_recarga()
    local d = duel("carbine", { false, "plomo", "doble", "plomo" })
    t.eq(d.phase, "player")
    t.truthy(d:can_cut()); t.truthy(d:can_cut(1)); t.truthy(not d:can_cut(-1), "no hay recámara 0")
    t.eq(d:cut_target(1), 2)
    local ev = d:player_cut(1)
    t.eq(#ev, 1); t.eq(ev[1].type, "cut"); t.eq(ev[1].who, "player")
    t.eq(ev[1].from, 1); t.eq(ev[1].to, 2); t.eq(ev[1].bullet, "plomo")
    t.eq(d.player.cylinder.pointer, 2)
    t.truthy(not d.player.cylinder:is_spent(1), "no gasta nada")
    t.eq(d.phase, "player", "el turno sigue")
    t.truthy(not d:can_cut(), "una vez por recarga")
    t.truthy(not pcall(function() d:player_cut(-1) end), "el segundo da error")
    t.eq(d.player.cylinder.pointer, 2, "el error no cambia nada")
    t.eq(#d.actions, 1); t.eq(d.actions[1].t, "cut"); t.eq(d.actions[1].dir, 1)
    t.eq(of_type(d:player_fire(), "fire")[1].slot, 2)
    d:rival_turn()
    t.truthy(not d:can_cut(), "no vuelve con el turno, solo con la recarga")
    t.truthy(d:can_lever(), "la Palanca sigue a lo suyo")
    -- Tras recargar vuelve; atrás también vale.
    d:player_fire(); d:rival_turn()
    assert(d:player_reload_close(d:player_reload_start()))
    d:rival_turn()
    t.eq(d.player.cuts_left, 1)
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.cylinder.pointer, 2)
    t.truthy(d:can_cut(-1))
    local back = d:player_cut(-1)
    t.eq(back[1].from, 2); t.eq(back[1].to, 1); t.eq(back[1].bullet, nil, "vuelve a la recámara 1, vacía")
end

function S.test_no_es_un_disparo()
    local d = duel("carbine", { "plomo", "plomo", "plomo" })
    d.player.last_fired = "plomo"
    d.player.lassoed = true
    d:player_cut(1)
    t.eq(d.player.last_fired, "plomo", "no rompe la cadena de El Predicador")
    t.eq(d.player.lassoed, true, "no consume el Lazo")
end

function S.test_trilladora_da_la_vuelta_y_no_en_caliente()
    local load = { "plomo", "plomo", "plomo", "fuego", "plomo", "plomo", "plomo", "plomo", "doble" }
    local d = duel("gatling", load)
    t.truthy(d:can_cut(-1), "circular: de la 1 a la 9")
    local ev = d:player_cut(-1)
    t.eq(ev[1].to, 9); t.eq(ev[1].bullet, "doble")
    local shot = of_type(d:player_fire(), "fire")
    t.eq(shot[1].slot, 9, "la ráfaga empieza donde cortó")
    d:rival_turn()
    t.truthy(d:is_hot("player"))
    t.truthy(not d:can_cut(), "en turno caliente no")
end

function S.test_recortada_invierte_la_descarga_doble()
    local d = duel("shotgun", { "fuego", "dinamita" })
    -- Primer turno de un solo disparo (D-167): no hay descarga doble, así que no hay Corte ni se gasta.
    t.truthy(d:first_turn_cap() ~= nil)
    t.truthy(not d:can_cut(), "primer turno: sin descarga doble")
    t.truthy(not pcall(function() d:player_cut(1) end))
    t.eq(d.player.cuts_left, 1, "el Corte no se gasta")
    local fires = of_type(d:player_fire_slots({ 1, 2 }), "fire")
    t.eq(#fires, 1); t.eq(fires[1].slot, 1, "sin Corte sale el primero pedido")
    d:rival_turn()
    -- Recarga y descarga doble entera, al revés.
    d:player_fire_slots({ 2 }); d:rival_turn()
    assert(d:player_reload_close(d:player_reload_start()))
    d:rival_turn()
    t.eq(d.player.cuts_left, 1, "vuelve con la recarga")
    t.truthy(d:can_cut(1))
    t.eq(d:cut_target(1), nil, "la Recortada no mueve el puntero")
    local ev = d:player_cut(-1)
    t.eq(ev[1].swap, true); t.eq(ev[1].reversed, true)
    t.eq(d.player.cylinder.pointer, 1)
    t.eq(d.phase, "player")
    local both = of_type(d:player_fire(2), "fire")
    t.eq(#both, 2); t.eq(both[1].slot, 2); t.eq(both[2].slot, 1)
    -- Sin Corte, en el orden de carga.
    local e = duel("shotgun", { "fuego", "dinamita" })
    e:player_fire_slots({ 1 }); e:rival_turn()
    assert(e:player_reload_close(e:player_reload_start())); e:rival_turn()
    local plain = of_type(e:player_fire(2), "fire")
    t.eq(plain[1].slot, 1); t.eq(plain[2].slot, 2)
end

function S.test_recortada_con_un_caño_no_hay_corte()
    local d = duel("shotgun", { "plomo", false })
    t.truthy(not d:can_cut(), "sin descarga doble no hace nada")
end

-- El rival de las fotos (R4.2): corta con la lógica de valor de la Palanca (Bot.pointer_cut), y
-- su intención ya lo dice.
function S.test_el_rival_corta_y_su_intencion_lo_muestra()
    local p = { name = "P", hp = 60, bullets = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } }
    local r = { name = "T", hp = 60, bullets = { false, "doble", "plomo" }, trait = TAHUR.trait }
    local d = Duel.new(p, r, 1, Weapons.revolver, nil, Weapons.carbine)
    t.eq(d.rival.cuts_left, 1)
    t.eq(Duel.rival_cut(d), 1)
    t.eq(d:visible("rival")[1].slot, 2, "la intención dispara la recámara 2")
    t.eq(d:visible("rival")[1].bullet, "doble")
    d:player_fire()
    local ev = d:rival_turn()
    local cut = of_type(ev, "cut", "rival")
    t.eq(#cut, 1); t.eq(cut[1].from, 1); t.eq(cut[1].to, 2)
    t.eq(of_type(ev, "fire", "rival")[1].bullet, "doble")
    t.eq(d.rival.cuts_left, 0)
    for _, a in ipairs(d.actions) do t.truthy(a.t ~= "cut", "el registro solo guarda las acciones del jugador") end
    -- Con bala viva, la lógica de la Palanca: corta si la de al lado vale LEVER_GAIN más.
    local function rival_with(bullets)
        return Duel.new(p, { name = "T", hp = 60, bullets = bullets, trait = TAHUR.trait }, 1,
            Weapons.revolver, nil, Weapons.carbine)
    end
    t.eq(Duel.rival_cut(rival_with({ "plomo", "doble" })), nil, "Doble vale 1 más que Plomo: no corta")
    local f = rival_with({ "fogueo", "doble" })
    t.eq(Duel.rival_cut(f), 1, "Fogueo -> Doble: corta")
    t.eq(Bot.pointer_cut(f, "rival", { [1] = 2 }), 1, "la misma regla que el bot")
    t.eq(f:visible("rival")[1].bullet, "doble")
end

function S.test_el_bot_lo_usa_con_las_tres_armas()
    for _, id in ipairs(NO_SPIN) do
        local cuts = 0
        for seed = 1, 12 do
            local _, run = Bot.play_run("tahur", seed, false, id)
            for _, a in ipairs(run.actions) do if a.t == "cut" then cuts = cuts + 1 end end
        end
        t.truthy(cuts > 0, id .. ": el bot usa el Corte")
    end
    -- Regla del bot: hueco bajo el puntero y bala al lado.
    local d = duel("carbine", { false, "plomo" })
    t.eq(Bot.want_cut(d), 1)
    d = duel("carbine", { "plomo", "plomo" })
    t.eq(Bot.want_cut(d), nil)
end

function S.test_determinismo_y_repeticion()
    for _, id in ipairs(NO_SPIN) do
        local found
        for seed = 1, 20 do
            for _, random in ipairs({ false, true }) do
                local _, a = Bot.play_run("tahur", seed, random, id, Townsfolk, 8)
                local _, b = Bot.play_run("tahur", seed, random, id, Townsfolk, 8)
                t.eq(#a.actions, #b.actions, id .. " semilla " .. seed)
                t.eq(a.streak, b.streak)
                t.eq(Replay.summary(a).rng, Replay.summary(b).rng)
                for _, act in ipairs(a.actions) do if act.t == "cut" and not found then found = a end end
            end
            if found then break end
        end
        t.truthy(found, id .. ": alguna partida con Corte")
        local ok, step, why = Replay.verify(found.start, found.actions, Replay.summary(found))
        t.truthy(ok, id .. ": paso " .. tostring(step) .. ": " .. tostring(why))
        -- Un Corte de más en el registro no encaja.
        local bad, added = {}, false
        for _, a in ipairs(found.actions) do
            bad[#bad + 1] = a
            if a.t == "cut" and not added then bad[#bad + 1] = { t = "cut", dir = a.dir }; added = true end
        end
        local res = Replay.replay(found.start, bad)
        t.eq(res, nil, id .. ": dos Cortes en la misma recarga no valen")
    end
end

-- Pantalla: botón [C], elección de dirección con 1 y 2, y ninguna otra tecla C en el duelo.
local function view(weapon)
    local run = Run.new("tahur", weapon, 3)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, 3); v:skip()
    if run.duel:can_choose_spin() then v:keypressed("1"); v:skip() end
    return v, run.duel
end

local function keys_unique(v, tag)
    local seen = {}
    for _, b in ipairs(v:buttons()) do
        t.truthy(not seen[b.key], tag .. ": tecla " .. b.key .. " repetida")
        seen[b.key] = true
    end
    return seen
end

function S.test_tecla_c_sin_choques()
    for _, id in ipairs(Weapons.order) do
        local v, d = view(id)
        local seen = keys_unique(v, id)
        t.eq(seen.c == true, d:can_cut(), id .. ": C solo con el Corte")
    end
    local v, d = view("carbine")
    t.truthy(d:can_cut())
    v:keypressed("c")
    local seen = keys_unique(v, "carabina eligiendo")
    t.truthy(seen.c and not seen.space and not seen.g and not seen.r, "solo la elección y cancelar")
    local labels = {}
    for _, b in ipairs(v:buttons()) do labels[#labels + 1] = b.label end
    t.truthy(table.concat(labels, "|"):find("Adelante", 1, true), "botón adelante")
    t.truthy(Text.CUT_PICK_SUB:find("1 o 2", 1, true) and not Text.CUT_PICK_SUB:find("Espacio", 1, true),
        "la ayuda no anuncia el disparo mientras se elige")
    v:keypressed("c")
    t.truthy(keys_unique(v, "cancelado").space, "cancelar vuelve a los botones")
    t.truthy(d:can_cut(1))
    v:keypressed("c"); v:keypressed("2"); v:skip() -- [2] Adelante
    t.eq(#of_type(d.history, "cut"), 1, "C y luego la dirección cortan")
    t.truthy(not d:can_cut())
    local lines = Text.describe({ { type = "cut", who = "player", dir = 1, from = 3, to = 4, bullet = "plomo" } }, { rival = "R" })
    t.eq(lines[1], "Cortas: el puntero pasa de la recámara 3 a la 4 (Plomo).")
    -- Recortada: un solo botón que invierte.
    local s, sd = view("shotgun")
    if sd:can_cut() then
        s:keypressed("c"); s:skip()
        t.eq(sd.player.barrels_swapped, true)
    end
end

return S
