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

function S.test_fuego_suma_la_quemadura_hasta_el_tope()
    -- D-152: antes se renovaba; ahora suma burn_turns hasta burn_max (4).
    local ctx, _, tg = setup()
    Bullets.resolve("fuego", ctx)
    t.eq(tg.burn_turns, 2)
    tg.burn_turns = 1
    local ev = Bullets.resolve("fuego", ctx)
    t.eq(tg.burn_turns, 3)
    t.eq(ev[2].turns, 3) -- el evento dice el total, no lo que suma
    Bullets.resolve("fuego", ctx)
    t.eq(tg.burn_turns, 4)
    Bullets.resolve("fuego", ctx)
    t.eq(tg.burn_turns, 4) -- tope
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

-- Spec 009 R6.1: con max_fuses mechas activas, la siguiente Dinamita no prende.
function S.test_dinamita_respeta_tope_de_mechas()
    local ctx, s, tg = setup()
    local max = Data.dinamita.max_fuses
    t.eq(max, 2)
    for _ = 1, max do Bullets.resolve("dinamita", ctx) end
    t.eq(#s.fuses, max)
    local ev = Bullets.resolve("dinamita", ctx)
    t.eq(#s.fuses, max)
    t.eq(ev[1].type, "fuse")
    t.eq(ev[1].capped, true)
    t.eq(ev[1].amount, 0)
    t.eq(tg.hp, 10)
    -- Cuando una estalla, vuelve a haber hueco.
    table.remove(s.fuses, 1)
    Bullets.resolve("dinamita", ctx)
    t.eq(#s.fuses, max)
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
    local ctx, _, tg = setup({ "plata", "plomo", "plomo", "plomo", "plomo" }) -- 1 vacía
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 10 - 2)
    ctx.shooter.cylinder:set(3, nil)
    tg.hp = 10
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 10 - 3, "con 2 vacías")
end

function S.test_plata_cuenta_gastadas_y_tiene_tope()
    local ctx, _, tg = setup({ "plata", "plomo", "plomo", "plomo", "plomo" }) -- 1 vacía
    local cyl = ctx.shooter.cylinder
    cyl:spend(2)
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 10 - 3, "1 vacía + 1 gastada = +2")
    cyl:spend(3); cyl:spend(4); cyl:spend(5) -- 1 vacía + 4 gastadas
    tg.hp = 10
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 10 - (1 + Data.plata.max_bonus), "con 5 muertas, tope +3")
    t.eq(Data.plata.max_bonus, 3, "tope provisional D-030")
    tg.hp = 10
    ctx.dead_slots = 1 -- el duelo pasa la cuenta
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 10 - 2, "usa la cuenta del contexto")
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

-- Spec 004, R5 (D-048) ---------------------------------------------------------------------

function S.test_esquiva_no_dana_y_anula_el_siguiente_dano()
    local ctx, s, tg = setup()
    local ev = Bullets.resolve("esquiva", ctx)
    t.eq(#ev, 1); t.eq(ev[1].type, "dodge"); t.eq(ev[1].target, "player"); t.eq(ev[1].already, nil)
    t.eq(tg.hp, 10, "no dispara")
    t.eq(s.dodge, true)
    local back = { shooter = tg, target = s }
    local hitev = Bullets.resolve("plomo", back)
    t.eq(s.hp, 10, "el Plomo queda anulado")
    t.eq(hitev[1].amount, 0); t.eq(hitev[1].dodged, 2)
    t.eq(s.dodge, false, "se gasta")
    Bullets.resolve("plomo", back)
    t.eq(s.hp, 8, "solo uno")
end

function S.test_esquiva_no_se_acumula()
    local ctx, s, tg = setup()
    Bullets.resolve("esquiva", ctx)
    local ev = Bullets.resolve("esquiva", ctx)
    t.eq(ev[1].already, true)
    local back = { shooter = tg, target = s }
    Bullets.resolve("plomo", back)
    Bullets.resolve("plomo", back)
    t.eq(s.hp, 8, "dos Esquivas anulan un solo impacto")
end

function S.test_esquiva_va_antes_del_escudo()
    local _, s, tg = setup()
    s.dodge = true
    s.shield = 3
    Bullets.resolve("plomo", { shooter = tg, target = s })
    t.eq(s.shield, 3, "el escudo no se toca")
    t.eq(s.hp, 10)
end

function S.test_esquiva_con_doble_anula_solo_el_primer_impacto()
    local _, s, tg = setup()
    s.dodge = true
    local ev = Bullets.resolve("doble", { shooter = tg, target = s })
    t.eq(ev[1].dodged, 1); t.eq(ev[2].dodged, nil); t.eq(ev[2].amount, 1)
    t.eq(s.hp, 9)
end

function S.test_esquiva_anula_tambien_quemadura_o_mecha()
    local _, s = setup()
    s.dodge = true
    local ev = Bullets.deal_damage(s, 5) -- el duelo usa deal_damage para quemaduras y mechas
    t.eq(ev.dodged, 5); t.eq(s.hp, 10); t.eq(s.dodge, false)
end

function S.test_whisky_cura_2_sin_pasar_del_maximo()
    local ctx, s, tg = setup()
    s.hp = 5
    local ev = Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 7); t.eq(ev[1].type, "heal"); t.eq(ev[1].target, "player"); t.eq(ev[1].amount, 2)
    t.eq(tg.hp, 10, "no dispara")
    s.hp = 9
    ev = Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 10, "tope en el máximo"); t.eq(ev[1].amount, 1)
    ev = Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 10); t.eq(ev[1].amount, 0)
    t.eq(Data.whisky.heal, 2)
end

function S.test_whisky_con_cadena_cura_mas()
    local ctx, s = setup()
    s.hp = 2
    ctx.extra = 1
    Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 5)
end

function S.test_lazo_1_de_dano_y_enlaza_al_blanco()
    local ctx, s, tg = setup()
    s.next_bonus = 2
    local ev = Bullets.resolve("lazo", ctx)
    t.eq(tg.hp, 7, "1 + bonus de Rebote")
    t.eq(ev[1].type, "damage"); t.eq(ev[2].type, "lasso"); t.eq(ev[2].target, "rival")
    t.eq(tg.lassoed, true)
    ev = Bullets.resolve("lazo", ctx)
    t.eq(ev[2].already, true, "no se acumula")
end

function S.test_lazo_con_escudo_y_con_esquiva_enlaza_igual()
    local ctx, _, tg = setup()
    tg.shield = 3
    local ev = Bullets.resolve("lazo", ctx)
    t.eq(ev[1].absorbed, 1); t.eq(tg.hp, 10); t.eq(tg.lassoed, true)
    tg.lassoed, tg.shield, tg.dodge = false, 0, true
    ev = Bullets.resolve("lazo", ctx)
    t.eq(ev[1].dodged, 1); t.eq(tg.hp, 10); t.eq(tg.lassoed, true, "la Esquiva anula el daño, no el lazo")
end

function S.test_todas_las_balas_tienen_datos_y_resolver()
    for id in pairs(Data) do
        local ctx = setup()
        local ok, err = pcall(Bullets.resolve, id, ctx)
        t.truthy(ok, id .. ": " .. tostring(err))
    end
end

-- Spec 005, tarea 3.1: consumes_bonus dice lo mismo que hace cada resolutor.
function S.test_consumes_bonus_coincide_con_cada_resolutor()
    for id in pairs(Data) do
        local ctx, s = setup()
        s.next_bonus = 5
        Bullets.resolve(id, ctx)
        t.eq(Bullets.consumes_bonus(id), s.next_bonus ~= 5, id)
    end
    t.eq(Bullets.consumes_bonus(nil), false, "vacía")
end

-- Spec 005, tarea 3.1: el desglose suma el daño bruto de cada impacto en muchos contextos.
function S.test_parts_suman_el_dano_bruto()
    local checked = 0
    for id in pairs(Data) do
        for _, bonus in ipairs({ 0, 2 }) do
            for _, ex in ipairs({ 0, 1 }) do
                for _, shield in ipairs({ 0, 2 }) do
                    for _, dodge in ipairs({ false, true }) do
                        for _, dead in ipairs({ 0, 2, 5 }) do
                            local ctx, s, tg = setup()
                            s.next_bonus, s.hp = bonus, 5
                            tg.shield, tg.dodge = shield, dodge
                            ctx.extra, ctx.dead_slots = ex, dead
                            local ev = Bullets.resolve(id, ctx)
                            local rebote_total, first = 0, true
                            for _, e in ipairs(ev) do
                                local p = e.parts
                                if e.type == "damage" then
                                    t.truthy(p, id .. ": damage sin parts")
                                    local raw = e.amount + e.absorbed + (e.dodged or 0)
                                    t.eq(p.base + p.rebote + p.extra + (p.plata or 0), raw, id)
                                    rebote_total = rebote_total + p.rebote
                                    if not first then t.eq(p.rebote + p.extra, 0, id .. ": bonus fuera del 1er impacto") end
                                    first = false
                                    checked = checked + 1
                                elseif e.type == "shield" or e.type == "fuse" or e.type == "heal" then
                                    t.truthy(p, id .. ": " .. e.type .. " sin parts")
                                    t.eq(p.base + p.extra, e.amount, id)
                                    checked = checked + 1
                                end
                            end
                            if Bullets.consumes_bonus(id) then t.eq(rebote_total, bonus, id .. ": rebote gastado") end
                            if id == "punta_hueca" then t.eq(ev[1].parts.shielded, shield > 0) end
                            if id == "plata" then
                                t.eq(ev[1].parts.dead, dead)
                                t.eq(ev[1].parts.plata, math.min(Data.plata.per_empty * dead, Data.plata.max_bonus))
                            end
                        end
                    end
                end
            end
        end
    end
    t.truthy(checked > 0)
end

function S.test_parts_ejemplos()
    local ctx, s = setup()
    s.next_bonus = 2
    local ev = Bullets.resolve("plomo", ctx)
    t.eq(ev[1].parts.base, 2); t.eq(ev[1].parts.rebote, 2); t.eq(ev[1].parts.extra, 0)
    ctx, s = setup()
    s.next_bonus = 2
    ev = Bullets.resolve("doble", ctx)
    t.eq(ev[1].parts.rebote, 2); t.eq(ev[2].parts.rebote, 0); t.eq(ev[2].parts.base, 1)
end

return S
