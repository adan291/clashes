-- Pantallas del modo Al azar (Spec 017 R10.3, R11). Sin ventana: se prueban la entrada y el texto.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local Confirm = require("src.ui.confirm")
local Horca = require("src.ui.horca_view")
local View = require("src.ui.azar_view")
local Final = require("src.ui.final")
local Text = require("src.ui.text")
local Save = require("src.save")
local Bot = require("src.rules.bot")
local Draft = require("src.rules.draft")
local Weapons = require("src.data.weapons")
local S = {}

local function capture(f)
    local sw, rs = Screens.switch, Screens.reset
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    Screens.reset = Screens.switch
    local ok, err = pcall(f)
    Screens.switch, Screens.reset = sw, rs
    if not ok then error(err, 0) end
    return last
end

local function open(seed, weapon)
    local v = setmetatable({}, { __index = View })
    v:enter(seed or 3, { weapon = weapon })
    return v
end

local function to_pick(v)
    v:keypressed("return") -- el sorteo ya está asentado en la prueba si pasa el tiempo
    if v.phase == "draw" then v:skip(); v:keypressed("return") end
    v:skip()
end

function S.test_el_boton_esta_dentro_de_la_pantalla_y_no_pisa_buscar()
    local b, l = Horca.BTN_AZAR, Horca.BTN_LIVE
    t.truthy(b.x >= 0 and b.y >= 0 and b.x + b.w <= 640 and b.y + b.h <= 360)
    t.truthy(b.x >= l.x + l.w or l.x >= b.x + b.w, "no se solapan en horizontal")
end

function S.test_z_en_la_sala_abre_el_sorteo_y_el_texto_lleva_la_mejor_marca()
    local h = setmetatable({}, { __index = Horca })
    h:enter(5)
    t.eq(Text.azar_button(0), "[Z] Al azar   Mejor: 0")
    local go = capture(function() h:keypressed("z") end)
    t.eq(go.screen, View)
    -- con una racha PvP en curso no hay botón
    h.run = {}
    t.eq(h:can_azar(), false)
end

function S.test_el_titular_dice_de_quien_es_el_turno()
    local v = open(3)
    to_pick(v)
    t.eq(v.phase, "pick")
    local total = Draft.picks_each(Weapons[v.az.weapon])
    t.eq(v:headline(), "Te toca elegir (1 de " .. total .. ")")
    t.eq(Text.azar_headline(false, true, 1, 2), "Elige el rival...")
    -- el rival elige primero: tras abrir, hay una elección suya que se anima
    t.eq(#v.az.draft.picks.rival, 1)
end

function S.test_mientras_anima_la_eleccion_del_rival_intro_no_coge_nada()
    local v = open(3)
    v:keypressed("return"); v:skip(); v:keypressed("return")
    t.eq(v.phase, "pick")
    t.truthy(v:busy(), "la elección del rival se anima")
    local before = #v.az.draft.picks.player
    v:keypressed("return")
    t.eq(#v.az.draft.picks.player, before)
    v:skip()
    t.eq(v:busy(), false)
    t.eq(v:headline():sub(1, 7), "Te toca")
    v:keypressed("return")
    t.eq(#v.az.draft.picks.player, before + 1)
    t.truthy(v:busy(), "ahora anima la del rival")
end

function S.test_tras_la_ultima_eleccion_intro_abre_la_carga_con_la_cartuchera()
    local v = open(3, "shotgun")
    v:keypressed("return"); v:skip(); v:keypressed("return"); v:skip()
    local guard = 0
    while not v.az.draft.done and guard < 20 do
        guard = guard + 1
        v:keypressed("return"); v:skip()
    end
    t.truthy(v.az.draft.done)
    local mine = v.az:bandolier_of("player")
    local go = capture(function() v:keypressed("return") end)
    t.eq(go.screen, require("src.ui.load_view"))
    local run = go.args[1]
    t.eq(run.mode, "azar")
    t.eq(table.concat(run.bandolier:list(), ","), table.concat(mine, ","))
    t.eq(Text.progress(run), "Al azar: racha 0")
end

function S.test_esc_pregunta_y_si_guarda_la_marca_y_vuelve_a_la_horca()
    local v = open(3)
    v.az.streak = 4
    v:escape()
    t.truthy(Confirm.active())
    t.eq(Confirm.text(), require("src.ui.abandon").TEXT)
    local go = capture(function() Confirm.keypressed("y") end)
    t.eq(go.screen, Horca)
    t.eq(Save.load_progress().azar_best, 4)
    t.eq(Save.load_progress().pvp_best or 0, 0)
end

function S.test_el_duelo_y_el_final_hablan_de_la_racha_al_azar()
    local v = open(6)
    while not v.az.draft.done do
        v.az:pick(Bot.draft_pick(v.az.draft, "player", v.az.player, v.az.weapon))
    end
    local run = v.az:start_duel()
    Bot.load_and_spin(run)
    Bot.play_duel(run.duel)
    run:finish_duel()
    local DuelView = require("src.ui.duel_view")
    t.eq(DuelView.center_info(run).head, "Al azar: racha 0.")
    v.az:finish(run)
    run.result = "lost"
    local f = setmetatable({}, { __index = Final })
    f:enter(run, 6)
    local streak, best = f:stats_lines()
    t.eq(streak, "Racha al azar: 0 duelos ganados.")
    t.truthy(best:find("racha al azar", 1, true))
    t.eq(Final.AGAIN.azar, "[Espacio] Otra racha al azar")
    local go = capture(function() f:again() end)
    t.eq(go.screen, View)
end

function S.test_las_tarjetas_caben_sin_solaparse_con_12()
    local C = View.CARD
    for _, n in ipairs({ 4, 8, 10, 12 }) do
        local rects = {}
        for i = 1, n do
            local r = View.card_rect(i, n)
            t.truthy(r.x >= C.x and r.x + r.w <= C.x + C.area, "dentro del centro")
            t.truthy(r.y + r.h <= View.INFO.y, "sobre la descripción")
            for _, o in ipairs(rects) do
                t.truthy(r.x >= o.x + o.w or o.x >= r.x + r.w or r.y >= o.y + o.h or o.y >= r.y + r.h, "solapadas")
            end
            rects[#rects + 1] = r
        end
    end
end

function S.test_ayuda_distingue_eleccion_y_primer_disparo()
    for _, weapon in ipairs(Weapons.order) do
        local help = Text.azar_help_pick(weapon)
        t.truthy(help:find("El rival elige primero", 1, true))
        local expected = weapon == "shotgun" and "El rival dispara primero" or "Tú disparas primero"
        t.truthy(help:find(expected, 1, true), help)
    end
end

return S
