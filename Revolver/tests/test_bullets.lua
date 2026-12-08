local t = require("tests.t")
local Cylinder = require("src.rules.cylinder")
local Bullets = require("src.rules.bullets")
local Data = require("src.data.bullets")

local S = {}

local function fighter(side, slots)
    return {
        side = side, hp = 10, max_hp = 10, shield = 0, burn_turns = 0,
        fuses = {}, next_bonus = 0, cylinder = Cylinder.new(slots or {}),
    }
end

local function setup(slots)
    local shooter, target = fighter("player", slots), fighter("rival")
    return { shooter = shooter, target = target }, shooter, target
end

function S.test_vacia_hace_clic_y_nada_mas()
    local ctx, s, tg = setup()
    local ev = Bullets.resolve(nil, ctx)
    t.eq(#ev, 1)
    t.eq(ev[1].type, "click")
    t.eq(tg.hp, 10)
    t.eq(s.hp, 10)
end

function S.test_plomo_2_de_dano()
    local ctx, _, tg = setup()
    local ev = Bullets.resolve("plomo", ctx)
    t.eq(tg.hp, 8)
    t.eq(#ev, 1)
    t.eq(ev[1].type, "damage")
    t.eq(ev[1].target, "rival")
    t.eq(ev[1].amount, 2)
    t.eq(ev[1].absorbed, 0)
end

function S.test_fogueo_da_3_de_escudo_y_no_dana()
    local ctx, s, tg = setup()
    local ev = Bullets.resolve("fogueo", ctx)
    t.eq(s.shield, 3)
    t.eq(tg.hp, 10)
    t.eq(ev[1].type, "shield")
    t.eq(ev[1].target, "player")
    t.eq(ev[1].amount, 3)
end

function S.test_rebote_1_de_dano_y_bonus_al_siguiente()
    local ctx, s, tg = setup()
    Bullets.resolve("rebote", ctx)
    t.eq(tg.hp, 9)
    t.eq(s.next_bonus, 2)
    Bullets.resolve("plomo", ctx)
    t.eq(tg.hp, 9 - 4, "plomo con bonus hace 2+2")
    t.eq(s.next_bonus, 0, "el bonus se consume")
end

function S.test_rebote_encadenado_usa_bonus_y_deja_otro()
    local ctx, s, tg = setup()
    Bullets.resolve("rebote", ctx)
    Bullets.resolve("rebote", ctx)
    t.eq(tg.hp, 10 - 1 - 3, "segundo rebote: 1+2")
    t.eq(s.next_bonus, 2)
end

function S.test_bonus_no_se_consume_con_fogueo_clic_ni_dinamita()
    local ctx, s = setup()
    s.next_bonus = 2
    Bullets.resolve("fogueo", ctx)
    Bullets.resolve(nil, ctx)
    Bullets.resolve("dinamita", ctx)
    t.eq(s.next_bonus, 2)
end

function S.test_doble_dos_impactos_de_1()
    local ctx, _, tg = setup()
    local ev = Bullets.resolve("doble", ctx)
    t.eq(#ev, 2)
    t.eq(ev[1].amount, 1)
    t.eq(ev[2].amount, 1)
    t.eq(tg.hp, 8)
end

function S.test_doble_el_escudo_se_aplica_a_cada_impacto()
    local ctx, _, tg = setup()
    tg.shield = 1
    local ev = Bullets.resolve("doble", ctx)
    t.eq(ev[1].absorbed, 1)
    t.eq(ev[1].amount, 0)
    t.eq(ev[2].absorbed, 0)
    t.eq(ev[2].amount, 1)
    t.eq(tg.hp, 9)
    t.eq(tg.shield, 0)
end

function S.test_doble_con_bonus_suma_al_primer_impacto()
    local ctx, s, tg = setup()
    s.next_bonus = 2
    Bullets.resolve("doble", ctx)
    t.eq(tg.hp, 10 - 3 - 1)
    t.eq(s.next_bonus, 0)
end

function S.test_fuego_1_de_dano_y_quemadura_2_turnos()
    local ctx, _, tg = setup()
    local ev = Bullets.resolve("fuego", ctx)
    t.eq(tg.hp, 9)
    t.eq(tg.burn_turns, 2)
    t.eq(ev[1].type, "damage")
    t.eq(ev[2].type, "burn")
    t.eq(ev[2].target, "rival")
    t.eq(ev[2].turns, 2)
end

function S.test_fuego_renueva_la_quemadura_sin_acumular()
    local ctx, _, tg = setup()
    Bullets.resolve("fuego", ctx)
    tg.burn_turns = 1
    Bullets.resolve("fuego", ctx)
    t.eq(tg.burn_turns, 2)
end

function S.test_dinamita_enciende_mecha_sin_dano()
    local ctx, s, tg = setup()
    local ev = Bullets.resolve("dinamita", ctx)
    t.eq(tg.hp, 10)
    t.eq(#s.fuses, 1)
    t.eq(s.fuses[1].turns, 2)
    t.eq(s.fuses[1].damage, 5)
    t.eq(ev[1].type, "fuse")
end

function S.test_punta_hueca_4_sin_escudo_1_con_escudo()
    local ctx, _, tg = setup()
    Bullets.resolve("punta_hueca", ctx)
    t.eq(tg.hp, 6)
    tg.shield = 3
    local ev = Bullets.resolve("punta_hueca", ctx)
    t.eq(tg.hp, 6, "1 de daño absorbido por el escudo")
    t.eq(tg.shield, 2)
    t.eq(ev[1].absorbed, 1)
end

function S.test_plata_suma_1_por_recamara_vacia()
    local ctx, _, tg = setup({ "plata", "plomo" }) -- 4 vacías
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 10 - 5)
    ctx.shooter.cylinder:set(3, "plomo")
    tg.hp = 10
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 10 - 4, "con 3 vacías")
end

function S.test_orden_de_calculo_base_bonus_escudo_salud()
    local ctx, s, tg = setup()
    s.next_bonus = 2
    tg.shield = 3
    local ev = Bullets.resolve("plomo", ctx) -- (2 + 2) - 3 = 1 a la salud
    t.eq(ev[1].absorbed, 3)
    t.eq(ev[1].amount, 1)
    t.eq(tg.hp, 9)
    t.eq(tg.shield, 0)
end

function S.test_punta_hueca_decide_por_escudo_antes_de_aplicar_bonus()
    local ctx, s, tg = setup()
    s.next_bonus = 2
    tg.shield = 1
    local ev = Bullets.resolve("punta_hueca", ctx) -- base 1 (hay escudo) + 2 = 3; 1 absorbido, 2 a salud
    t.eq(ev[1].absorbed, 1)
    t.eq(ev[1].amount, 2)
end

function S.test_la_salud_no_baja_de_cero()
    local ctx, _, tg = setup()
    tg.hp = 1
    Bullets.resolve("plomo", ctx)
    t.eq(tg.hp, 0)
end

function S.test_bala_desconocida_da_error()
    local ctx = setup()
    local ok = pcall(Bullets.resolve, "inventada", ctx)
    t.eq(ok, false)
end

function S.test_todas_las_balas_tienen_datos_y_resolver()
    for id in pairs(Data) do
        local ctx = setup()
        local ok, err = pcall(Bullets.resolve, id, ctx)
        t.truthy(ok, id .. ": " .. tostring(err))
    end
end

return S
