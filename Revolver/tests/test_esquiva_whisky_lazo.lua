-- Esquiva, Whisky y Lazo en el duelo (Spec 004, R5; casos de D-048): El Chico, recarga,
-- intención, registro, sonido y que están en el grupo de recompensa con sprite, icono y texto.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Text = require("src.ui.text")
local Sfx = require("src.ui.sfx")
local Sprites = require("src.ui.sprites")
local Palette = require("src.data.palette")
local Balance = require("src.data.run")

local S = {}

local NONE = { false, false, false, false, false, false }

local function def(hp, bullets, trait)
    return { name = "X", hp = hp or 20, bullets = bullets or NONE, trait = trait } -- salud x2 (Spec 014)
end

local function duel(pbullets, rbullets, trait, rhp)
    local d = Duel.new(def(20, pbullets, trait), def(rhp or 20, rbullets), 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

local function find(events, typ, fields)
    for _, ev in ipairs(events) do
        if ev.type == typ then
            local ok = true
            for k, v in pairs(fields or {}) do
                if ev[k] ~= v then ok = false end
            end
            if ok then return ev end
        end
    end
end

local function count(events, typ)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == typ then n = n + 1 end
    end
    return n
end

local function has(text, part)
    return text:find(part, 1, true) ~= nil
end

local PLOMOS = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }

-- Lazo -------------------------------------------------------------------------------------

function S.test_lazo_el_siguiente_disparo_del_rival_es_clic_y_gasta_la_bala()
    local d = duel({ "lazo", "plomo", "plomo", "plomo", "plomo", "plomo" }, PLOMOS)
    d:player_fire()
    t.eq(d.rival.hp, 18)
    t.eq(d.rival.lassoed, true)
    t.eq(d:visible("rival")[1].lassoed, true, "la intención avisa del clic")
    local ev = d:rival_turn()
    local fire = find(ev, "fire", { who = "rival" })
    t.eq(fire.lassoed, true); t.eq(fire.bullet, "plomo")
    t.truthy(find(ev, "click", { source = "rival", lasso = true }), "clic por el lazo")
    t.truthy(find(ev, "spent", { who = "rival", slot = 1 }), "la bala se gasta")
    t.eq(count(ev, "damage"), 0)
    t.eq(d.player.hp, 20)
    t.eq(d.rival.lassoed, false, "el lazo se consume")
    t.truthy(d.rival.cylinder:is_spent(1))
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.hp, 16, "el siguiente disparo del rival vuelve a dañar")
end

function S.test_lazo_sobre_recamara_vacia_se_consume_igual()
    local d = duel({ "lazo", "plomo", "plomo", "plomo", "plomo", "plomo" }, { false, "plomo", "plomo", "plomo", "plomo", "plomo" })
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(find(ev, "fire", { who = "rival" }).bullet, nil)
    t.eq(count(ev, "spent"), 0)
    t.eq(d.rival.lassoed, false)
end

function S.test_lazo_espera_a_que_el_rival_recargue()
    local d = duel({ "lazo", "plomo", "plomo", "plomo", "plomo", "plomo" }, { "plomo", false, false, false, false, false })
    d.rival.cylinder:spend(1) -- sin balas vivas: su siguiente turno recarga
    d:player_fire()
    local ev = d:rival_turn()
    t.truthy(find(ev, "reload", { who = "rival" }), "recarga")
    t.eq(count(ev, "fire"), 0)
    t.eq(d.rival.lassoed, true, "la recarga no es un disparo: el lazo sigue")
    t.eq(d:visible("rival")[1].lassoed, true)
    d:player_fire()
    ev = d:rival_turn()
    t.eq(find(ev, "fire", { who = "rival" }).lassoed, true, "el primer disparo tras recargar es clic")
    t.eq(d.player.hp, 20)
end

function S.test_el_chico_con_lazo_en_la_1_dana_dos_veces_y_enlaza_una()
    local d = duel({ "lazo", "plomo", "plomo", "plomo", "plomo", "plomo" }, PLOMOS, "double_first_slot")
    local ev = d:player_fire()
    t.eq(d.rival.hp, 16)
    t.eq(count(ev, "lasso"), 2)
    t.truthy(find(ev, "lasso", { already = true }), "el segundo no acumula")
    d:rival_turn()
    t.eq(d.player.hp, 20, "un solo clic del rival")
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.hp, 16)
end

function S.test_el_chico_enlazado_hace_un_solo_clic_en_la_1()
    local d = duel({ "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }, { "lazo", "plomo", "plomo", "plomo", "plomo", "plomo" }, "double_first_slot")
    d.player.cylinder.pointer = 2
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.lassoed, true)
    d.player.cylinder.pointer = 1
    local rhp = d.rival.hp
    local ev = d:player_fire()
    t.eq(find(ev, "fire", { who = "player" }).lassoed, true)
    t.eq(count(ev, "trait"), 0, "sin doble de El Chico")
    t.eq(count(ev, "click"), 1)
    t.eq(d.rival.hp, rhp)
    t.truthy(d.player.cylinder:is_spent(1), "su bala de la 1 se gasta")
end

function S.test_lazo_rompe_la_cadena_del_predicador()
    local d = duel(PLOMOS, { "lazo", "plomo", "plomo", "plomo", "plomo", "plomo" }, "chain_bonus")
    d:player_fire()
    d:rival_turn() -- enlazado
    d:player_fire() -- clic por el lazo
    d:rival_turn()
    local ev = d:player_fire()
    t.eq(count(ev, "trait"), 0, "tras el clic del lazo no hay cadena")
end

-- Esquiva ----------------------------------------------------------------------------------

function S.test_esquiva_anula_el_disparo_del_rival_en_el_duelo()
    local d = duel({ "esquiva", "plomo", "plomo", "plomo", "plomo", "plomo" }, PLOMOS)
    local ev = d:player_fire()
    t.truthy(find(ev, "dodge", { target = "player" }))
    t.eq(d.rival.hp, 20)
    ev = d:rival_turn()
    t.eq(find(ev, "damage", { target = "player" }).dodged, 4)
    t.eq(d.player.hp, 20)
    t.eq(d.player.dodge, false)
end

function S.test_esquiva_dura_el_duelo_y_sobrevive_a_turnos_y_recarga()
    local d = duel({ "esquiva", "plomo", "plomo", "plomo", "plomo", "plomo" }, NONE)
    d:player_fire()
    d:rival_turn() -- el rival sin balas: clic
    t.eq(d.player.dodge, true, "no se pierde al empezar el turno")
    local lo = d:player_reload_start()
    t.truthy(d:player_reload_close(lo))
    t.eq(d.player.dodge, true, "ni al recargar")
end

function S.test_el_chico_con_esquiva_en_la_1_no_acumula()
    local d = duel({ "esquiva", "plomo", "plomo", "plomo", "plomo", "plomo" }, PLOMOS, "double_first_slot")
    local ev = d:player_fire()
    t.eq(count(ev, "dodge"), 2)
    t.truthy(find(ev, "dodge", { already = true }))
    d:rival_turn()
    t.eq(d.player.hp, 20)
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.hp, 16, "solo anula un disparo")
end

function S.test_esquiva_anula_la_quemadura_al_empezar_el_turno()
    local d = duel({ "esquiva", "plomo", "plomo", "plomo", "plomo", "plomo" }, { "fuego", "plomo", "plomo", "plomo", "plomo", "plomo" })
    d.player.dodge = true -- ya preparada: el Fuego del rival la gasta en su impacto
    d.player.cylinder.pointer = 2
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(find(ev, "damage", { target = "player", cause = nil }).dodged, 2, "el impacto del Fuego anulado")
    t.eq(find(ev, "damage", { cause = "burn" }).amount, 2, "la quemadura se pone igual y hace su tick")
    t.eq(d.player.hp, 18)
    t.eq(d.player.burn_turns, 2)
    -- con una Esquiva pendiente, la quemadura del inicio de turno también la gasta
    local d2 = duel(PLOMOS, NONE)
    d2.player.dodge = true
    d2.player.burn_turns = 1
    d2:player_fire()
    ev = d2:rival_turn()
    t.eq(find(ev, "damage", { cause = "burn" }).dodged, 2)
    t.eq(d2.player.hp, 20)
end

-- Whisky -----------------------------------------------------------------------------------

function S.test_whisky_cura_en_el_duelo_y_el_chico_cura_dos_veces()
    local d = duel({ "whisky", "plomo", "plomo", "plomo", "plomo", "plomo" }, NONE, "double_first_slot")
    d.player.hp = 8
    local ev = d:player_fire()
    t.eq(count(ev, "heal"), 2)
    t.eq(d.player.hp, 16)
    t.eq(d.rival.hp, 20)
    local d2 = duel({ "whisky", "plomo", "plomo", "plomo", "plomo", "plomo" }, NONE, "double_first_slot")
    d2.player.hp = 18
    d2:player_fire()
    t.eq(d2.player.hp, 20, "sin pasar del máximo")
end

-- Presentación -----------------------------------------------------------------------------

function S.test_estan_en_la_recompensa_con_sprite_icono_color_y_texto()
    local pool = {}
    for _, id in ipairs(Balance.reward_pool) do pool[id] = true end
    local icons = {}
    for _, id in ipairs({ "esquiva", "whisky", "lazo" }) do
        t.truthy(pool[id], id .. " en el grupo de recompensa")
        t.truthy(Palette.bala[id], id .. " color")
        local icon = Sprites.ICON_OF[id]
        t.truthy(icon and not icons[icon], id .. " icono propio")
        icons[icon] = true
        local g = Sprites.grids()
        t.truthy(g["cart_" .. id] and g["chamber_" .. id] and g["icon_" .. icon], id .. " sprites")
        t.truthy(#Text.bullet_desc(id) > 0, id .. " texto")
    end
    t.eq(#Sprites.missing_bullets(), 0)
end

local NAMES = { player = "El Chico", rival = "El Forastero" }

function S.test_registro_explica_cada_bala()
    local d = duel({ "esquiva", "whisky", "lazo", "plomo", "plomo", "plomo" }, { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" })
    d.player.hp = 10
    local lines = {}
    local function add(ev) for _, l in ipairs((Text.describe(ev, NAMES))) do lines[#lines + 1] = l end end
    add(d:player_fire()) -- Esquiva
    add(d:rival_turn()) -- anulado
    add(d:player_fire()) -- Whisky
    add(d:rival_turn())
    add(d:player_fire()) -- Lazo
    add(d:rival_turn()) -- clic por el lazo
    local all = table.concat(lines, "\n")
    t.truthy(has(all, "Disparas Esquiva: esquivarás el siguiente daño."), all)
    t.truthy(has(all, "El Forastero dispara Plomo: lo esquivas (4 de daño anulado)."), all)
    t.truthy(has(all, "Disparas Whisky: te curas 4."), all)
    t.truthy(has(all, "Disparas Lazo: 2 de daño al Forastero, lo enlazas."), all)
    t.truthy(has(all, "El Forastero dispara Plomo: el lazo se lo impide, clic y la bala se gasta."), all)
end

function S.test_disparo_enlazado_no_suena_a_disparo()
    t.eq(Sfx.cue({ type = "fire", who = "rival", bullet = "plomo", lassoed = true }), nil)
    t.eq(Sfx.cue({ type = "click", source = "rival", lasso = true }), "click")
    t.eq(Sfx.cue({ type = "fire", who = "rival", bullet = "plomo" }), "shot")
end

return S
