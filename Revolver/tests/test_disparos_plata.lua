-- Spec 016 tarea 3 (R4, R5; D-183, D-184): contador de disparos desde la recarga, la Doble cuenta 2
-- y la Plata suma +1 por disparo (tope +4). Los dos lados usan la misma regla.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bullets = require("src.rules.bullets")
local Cylinder = require("src.rules.cylinder")
local Weapons = require("src.data.weapons")
local Bot = require("src.rules.bot")
local Text = require("src.ui.text")
local S = {}

local EMPTY = { false, false, false, false, false, false }

local function of_type(events, ty)
    local out = {}
    for _, e in ipairs(events) do if e.type == ty then out[#out + 1] = e end end
    return out
end

-- Jugador con la carga dada (la 6 lleva un Fogueo para que no sea recarga obligatoria si falta) contra
-- un rival sin balas y con mucha salud; el puntero del jugador, en la 1.
local function duel(bullets, trait, weapon)
    local d = Duel.new({ name = "J", hp = 1000, bullets = bullets, trait = trait },
        { name = "R", hp = 1000, bullets = EMPTY }, 1, weapon)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

-- Dispara n veces seguidas (el rival solo hace clic) y devuelve el daño de cada disparo del jugador.
local function shoot(d, n)
    local out = {}
    for i = 1, n do
        local dmg = 0
        for _, e in ipairs(d:player_fire()) do
            if e.type == "damage" and e.target == "rival" then dmg = dmg + e.amount + e.absorbed end
        end
        out[i] = dmg
        if d.phase == "rival" then d:rival_turn() end
    end
    return out
end

local function plata_after(prefix)
    local load = {}
    for i, id in ipairs(prefix) do load[i] = id end
    load[#prefix + 1] = "plata"
    for i = #load + 1, 5 do load[i] = false end
    load[6] = "fogueo"
    local d = duel(load)
    local got = shoot(d, #prefix + 1)
    return got[#got]
end

function S.test_la_plata_tras_plomo_doble_y_plomo_hace_2_mas_4()
    t.eq(plata_after({ "plomo", "doble", "plomo" }), 2 + 4)
end

function S.test_la_plata_cuenta_cualquier_bala_de_dano()
    t.eq(plata_after({ "rebote", "fuego" }), 2 + 2, "Rebote y Fuego: un disparo cada una")
    t.eq(plata_after({ "lazo" }), 2 + 1, "Lazo")
    t.eq(plata_after({ "punta_hueca" }), 2 + 1, "Punta hueca")
    t.eq(plata_after({ "plata", "plata" }), 2 + 2, "la Plata también cuenta como disparo")
end

function S.test_fogueo_esquiva_whisky_y_dinamita_no_suman()
    t.eq(plata_after({ "fogueo", "esquiva", "whisky" }), 2)
    t.eq(plata_after({ "dinamita" }), 2)
end

function S.test_un_clic_no_suma()
    local d = duel({ "plomo", false, "plata", false, false, "fogueo" })
    local got = shoot(d, 3)
    t.eq(got[2], 0, "vacía: clic")
    t.eq(got[3], 2 + 1, "solo el Plomo cuenta")
    t.eq(d.player.shots_since_reload, 2)
end

function S.test_el_escudo_y_la_esquiva_del_blanco_no_quitan_el_disparo()
    local d = duel({ "plomo", "plata", false, false, false, "fogueo" })
    d.rival.shield = 10
    d:player_fire(); d:rival_turn()
    t.eq(d.player.shots_since_reload, 1, "el Plomo contra escudo cuenta")
    d.rival.shield = 0; d.rival.dodge = true
    local ev = d:player_fire()
    t.eq(of_type(ev, "damage")[1].dodged, 2 + 1, "la Esquiva anula la Plata, que ya sumó +1")
    t.eq(d.player.shots_since_reload, 2)
end

function S.test_el_contador_vuelve_a_0_al_recargar_y_al_empezar()
    local d = duel({ "plomo", "plomo", "plata", false, false, "fogueo" })
    t.eq(d.player.shots_since_reload, 0, "al empezar el duelo")
    shoot(d, 2)
    t.eq(d.player.shots_since_reload, 2)
    local lo = d:player_reload_start()
    t.truthy(d:player_reload_close(lo))
    t.eq(d.player.shots_since_reload, 0, "tras recargar vuelve a 2 de daño")
end

function S.test_el_chico_con_doble_en_la_recamara_1_cuenta_4()
    local d = duel({ "doble", "plata", false, false, false, "fogueo" }, { kind = "double_first_slot", slot = 1 })
    local ev = d:player_fire()
    t.eq(#of_type(ev, "damage"), 4, "dos resoluciones de dos impactos")
    t.eq(d.player.shots_since_reload, 4)
    d:rival_turn()
    t.eq(shoot(d, 1)[1], 2 + 4, "la Plata siguiente suma el tope")
end

function S.test_el_tope_no_se_pasa()
    local load = { "plomo", "plomo", "plomo", "plomo", "plomo", "plata" }
    local d = duel(load)
    local got = shoot(d, 6)
    t.eq(got[6], 2 + 4, "5 disparos antes: +4, no +5")
end

function S.test_el_rival_usa_la_misma_regla()
    local d = Duel.new({ name = "J", hp = 1000, bullets = { false, false, false, false, false, "fogueo" } },
        { name = "R", hp = 1000, bullets = { "plomo", "doble", "plata", false, false, false } }, 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    local hits = {}
    for i = 1, 3 do
        d:player_fire()
        local dmg = 0
        for _, e in ipairs(d:rival_turn()) do
            if e.type == "damage" and e.target == "player" then dmg = dmg + e.amount end
        end
        hits[i] = dmg
    end
    t.eq(hits[3], 2 + 3, "la Plata del rival tras Plomo y Doble (3 disparos)")
    t.eq(d.rival.shots_since_reload, 4)
end

-- R4.2: el Rebote y el Saloon solo van al primer impacto de la Doble.
function S.test_rebote_y_saloon_solo_al_primer_impacto_de_la_doble()
    local shooter = { side = "player", hp = 20, max_hp = 20, shield = 0, burn_turns = 0, fuses = {}, next_bonus = 4,
        cylinder = Cylinder.new({}) }
    local target = { side = "rival", hp = 100, max_hp = 100, shield = 0, burn_turns = 0, fuses = {}, next_bonus = 0 }
    local ev = Bullets.resolve("doble", { shooter = shooter, target = target, extra = 3 })
    t.eq(ev[1].parts.rebote, 4); t.eq(ev[1].parts.extra, 3)
    t.eq(ev[2].parts.rebote, 0); t.eq(ev[2].parts.extra, 0)
    t.eq(ev[1].amount, 2 + 4 + 3); t.eq(ev[2].amount, 2)
end

-- R4.3: en el primer turno la Doble cuenta como una recámara y hace sus dos impactos.
function S.test_la_doble_en_el_primer_turno_es_una_recamara_con_dos_impactos()
    local d = duel({ "doble", "plomo", false, false, false, "fogueo" })
    t.eq(d:first_turn_cap("player"), 1)
    local ev = d:player_fire()
    t.eq(#of_type(ev, "fire"), 1)
    t.eq(#of_type(ev, "damage"), 2)
end

-- R4.4: el Lazo convierte en clic la Doble entera; la ráfaga cuenta recámaras.
function S.test_el_lazo_hace_clic_la_doble_entera_y_no_cuenta()
    local d = Duel.new({ name = "J", hp = 1000, bullets = { "plomo", false, false, false, false, "fogueo" } },
        { name = "R", hp = 1000, bullets = { "doble", "plomo", false, false, false, false } }, 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    d.rival.lassoed = true
    d:player_fire()
    local ev = d:rival_turn()
    t.eq(#of_type(ev, "damage"), 0, "ni un impacto")
    t.eq(#of_type(ev, "click"), 1, "un clic")
    t.eq(d.rival.shots_since_reload, 0)
end

function S.test_la_rafaga_de_la_trilladora_cuenta_la_doble_como_una_recamara()
    local d = Duel.new({ name = "J", hp = 1000, bullets = { "plomo", "doble", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" } },
        { name = "R", hp = 1000, bullets = EMPTY }, 1, Weapons.gatling)
    d.player.cylinder.pointer = 1
    d.turn = 2 -- fuera del primer turno de un solo disparo
    local ev = d:player_fire()
    t.eq(#of_type(ev, "fire"), 3, "tres recámaras")
    t.eq(#of_type(ev, "damage"), 4, "la Doble hace dos impactos")
    t.eq(d.player.shots_since_reload, 4, "y cuenta dos disparos")
end

-- R5.5: el registro de la Plata dice su número y los disparos que cuenta.
function S.test_el_registro_de_la_plata_dice_los_disparos()
    local d = duel({ "plomo", "plomo", "plomo", "plata", false, "fogueo" })
    shoot(d, 3)
    local line = Text.describe(d:player_fire(), { player = "J", rival = "R" })[1]
    t.truthy(line:find("5 de daño", 1, true), line)
    t.truthy(line:find("(2 +3 por 3 disparos desde la recarga)", 1, true), line)
end

-- R5.5: el texto de la Plata y de la Doble.
function S.test_textos_de_la_plata_y_la_doble()
    t.eq(Text.bullet_desc("doble"), "2 impactos de 2; cuenta como dos disparos")
    t.truthy(Text.bullet_desc("plata"):find("+1 por disparo desde la recarga", 1, true), Text.bullet_desc("plata"))
end

-- El valor del bot usa el número de la Plata del momento.
function S.test_el_bot_cuenta_la_plata_con_los_disparos_del_momento()
    local d = duel({ "plata", "plomo", "plomo", false, false, "fogueo" })
    d.rival.shield = 5
    t.eq(Bot.want_reload(d), true, "la Plata hace 2 y el escudo la absorbe")
    d.player.shots_since_reload = 4
    t.eq(Bot.want_reload(d), false, "con 4 disparos hace 6 y rompe el escudo")
end

return S
