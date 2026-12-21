local t = require("tests.t")
local Cylinder = require("src.rules.cylinder")
local Bullets = require("src.rules.bullets")
local Data = require("src.data.bullets")

local S = {}

local function fighter(side, slots)
    return {
        side = side, hp = 20, max_hp = 20, shield = 0, burn_turns = 0, -- salud con la escala x2 (Spec 014)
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
    t.eq(tg.hp, 20)
    t.eq(s.hp, 20)
end

function S.test_plomo_3_de_dano()
    local ctx, _, tg = setup()
    local ev = Bullets.resolve("plomo", ctx)
    t.eq(tg.hp, 17)
    t.eq(#ev, 1)
    t.eq(ev[1].type, "damage")
    t.eq(ev[1].target, "rival")
    t.eq(ev[1].amount, 3)
    t.eq(ev[1].absorbed, 0)
end

function S.test_fogueo_da_6_de_escudo_y_no_dana()
    local ctx, s, tg = setup()
    local ev = Bullets.resolve("fogueo", ctx)
    t.eq(s.shield, 6)
    t.eq(tg.hp, 20)
    t.eq(ev[1].type, "shield")
    t.eq(ev[1].target, "player")
    t.eq(ev[1].amount, 6)
end

function S.test_rebote_2_de_dano_y_bonus_al_siguiente()
    local ctx, s, tg = setup()
    Bullets.resolve("rebote", ctx)
    t.eq(tg.hp, 18)
    t.eq(s.next_bonus, 2)
    Bullets.resolve("plomo", ctx)
    t.eq(tg.hp, 18 - 5, "plomo con bonus hace 3+2")
    t.eq(s.next_bonus, 0, "el bonus se consume")
end

function S.test_rebote_encadenado_usa_bonus_y_deja_otro()
    local ctx, s, tg = setup()
    Bullets.resolve("rebote", ctx)
    Bullets.resolve("rebote", ctx)
    t.eq(tg.hp, 20 - 2 - 4, "segundo rebote: 2+2")
    t.eq(s.next_bonus, 2)
end

function S.test_bonus_no_se_consume_con_fogueo_clic_ni_dinamita()
    local ctx, s = setup()
    s.next_bonus = 4
    Bullets.resolve("fogueo", ctx)
    Bullets.resolve(nil, ctx)
    Bullets.resolve("dinamita", ctx)
    t.eq(s.next_bonus, 4)
end

function S.test_doble_dos_impactos_de_2()
    local ctx, _, tg = setup()
    local ev = Bullets.resolve("doble", ctx)
    t.eq(#ev, 2)
    t.eq(ev[1].amount, 2)
    t.eq(ev[2].amount, 2)
    t.eq(tg.hp, 16)
end

function S.test_doble_el_escudo_se_aplica_a_cada_impacto()
    local ctx, _, tg = setup()
    tg.shield = 2
    local ev = Bullets.resolve("doble", ctx)
    t.eq(ev[1].absorbed, 2)
    t.eq(ev[1].amount, 0)
    t.eq(ev[2].absorbed, 0)
    t.eq(ev[2].amount, 2)
    t.eq(tg.hp, 18)
    t.eq(tg.shield, 0)
end

function S.test_doble_con_bonus_suma_al_primer_impacto()
    local ctx, s, tg = setup()
    s.next_bonus = 4
    Bullets.resolve("doble", ctx)
    t.eq(tg.hp, 20 - 6 - 2)
    t.eq(s.next_bonus, 0)
end

function S.test_fuego_2_de_dano_y_quemadura_3_turnos()
    local ctx, _, tg = setup()
    local ev = Bullets.resolve("fuego", ctx)
    t.eq(tg.hp, 18)
    t.eq(tg.burn_turns, 3)
    t.eq(ev[1].type, "damage")
    t.eq(ev[2].type, "burn")
    t.eq(ev[2].target, "rival")
    t.eq(ev[2].turns, 3)
end

function S.test_fuego_suma_la_quemadura_hasta_el_tope()
    -- D-152: antes se renovaba; ahora suma burn_turns hasta burn_max (4).
    local ctx, _, tg = setup()
    Bullets.resolve("fuego", ctx)
    t.eq(tg.burn_turns, 3)
    tg.burn_turns = 0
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
    t.eq(tg.hp, 20)
    t.eq(#s.fuses, 1)
    t.eq(s.fuses[1].turns, 2)
    t.eq(s.fuses[1].damage, 6)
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
    t.eq(tg.hp, 20)
    -- Cuando una estalla, vuelve a haber hueco.
    table.remove(s.fuses, 1)
    Bullets.resolve("dinamita", ctx)
    t.eq(#s.fuses, max)
end

function S.test_punta_hueca_6_sin_escudo_2_con_escudo()
    local ctx, _, tg = setup()
    Bullets.resolve("punta_hueca", ctx)
    t.eq(tg.hp, 14)
    tg.shield = 6
    local ev = Bullets.resolve("punta_hueca", ctx)
    t.eq(tg.hp, 14, "2 de daño absorbido por el escudo")
    t.eq(tg.shield, 4)
    t.eq(ev[1].absorbed, 2)
end

-- Spec 016 R5: +1 por cada disparo propio desde la recarga (shots_since_reload).
function S.test_plata_suma_1_por_disparo_desde_la_recarga()
    local ctx, s, tg = setup({ "plata", "plomo", "plomo", "plomo", "plomo" })
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 20 - 2, "sin disparos previos")
    t.eq(s.shots_since_reload, 1, "la Plata cuenta su impacto")
    tg.hp = 20
    s.shots_since_reload = 3
    local ev = Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 20 - 5, "con 3 disparos previos")
    t.eq(ev[1].parts.plata, 3); t.eq(ev[1].parts.shots, 3)
    t.eq(s.shots_since_reload, 4)
end

function S.test_plata_tiene_tope_y_ya_no_cuenta_huecos()
    local ctx, s, tg = setup({ "plata", "plomo", "plomo", "plomo", "plomo" }) -- 1 vacía
    ctx.shooter.cylinder:spend(2) -- vacías y gastadas ya no suman
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 20 - 2, "los huecos no cuentan")
    s.shots_since_reload = 4
    tg.hp = 20
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 20 - (2 + Data.plata.max_bonus), "con 4 disparos, tope +4")
    s.shots_since_reload = 9
    tg.hp = 20
    Bullets.resolve("plata", ctx)
    t.eq(tg.hp, 20 - 6, "con 9 disparos, el tope no se pasa")
    t.eq(Data.plata.max_bonus, 4, "Spec 016 R5.2: tope +4")
    t.eq(Data.plata.per_shot, 1, "Spec 016 R5.1: +1 por disparo")
end

function S.test_orden_de_calculo_base_bonus_escudo_salud()
    local ctx, s, tg = setup()
    s.next_bonus = 5
    tg.shield = 6
    local ev = Bullets.resolve("plomo", ctx) -- (3 + 5) - 6 = 2 a la salud
    t.eq(ev[1].absorbed, 6)
    t.eq(ev[1].amount, 2)
    t.eq(tg.hp, 18)
    t.eq(tg.shield, 0)
end

function S.test_punta_hueca_decide_por_escudo_antes_de_aplicar_bonus()
    local ctx, s, tg = setup()
    s.next_bonus = 4
    tg.shield = 2
    local ev = Bullets.resolve("punta_hueca", ctx) -- base 2 (hay escudo) + 4 = 6; 2 absorbido, 4 a salud
    t.eq(ev[1].absorbed, 2)
    t.eq(ev[1].amount, 4)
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
    t.eq(tg.hp, 20, "no dispara")
    t.eq(s.dodge, true)
    local back = { shooter = tg, target = s }
    local hitev = Bullets.resolve("plomo", back)
    t.eq(s.hp, 20, "el Plomo queda anulado")
    t.eq(hitev[1].amount, 0); t.eq(hitev[1].dodged, 3)
    t.eq(s.dodge, false, "se gasta")
    Bullets.resolve("plomo", back)
    t.eq(s.hp, 17, "solo uno")
end

function S.test_esquiva_no_se_acumula()
    local ctx, s, tg = setup()
    Bullets.resolve("esquiva", ctx)
    local ev = Bullets.resolve("esquiva", ctx)
    t.eq(ev[1].already, true)
    local back = { shooter = tg, target = s }
    Bullets.resolve("plomo", back)
    Bullets.resolve("plomo", back)
    t.eq(s.hp, 17, "dos Esquivas anulan un solo impacto")
end

function S.test_esquiva_va_antes_del_escudo()
    local _, s, tg = setup()
    s.dodge = true
    s.shield = 6
    Bullets.resolve("plomo", { shooter = tg, target = s })
    t.eq(s.shield, 6, "el escudo no se toca")
    t.eq(s.hp, 20)
end

function S.test_esquiva_con_doble_anula_solo_el_primer_impacto()
    local _, s, tg = setup()
    s.dodge = true
    local ev = Bullets.resolve("doble", { shooter = tg, target = s })
    t.eq(ev[1].dodged, 2); t.eq(ev[2].dodged, nil); t.eq(ev[2].amount, 2)
    t.eq(s.hp, 18)
end

function S.test_esquiva_anula_tambien_quemadura_o_mecha()
    local _, s = setup()
    s.dodge = true
    local ev = Bullets.deal_damage(s, 10) -- el duelo usa deal_damage para quemaduras y mechas
    t.eq(ev.dodged, 10); t.eq(s.hp, 20); t.eq(s.dodge, false)
end

function S.test_whisky_cura_4_sin_pasar_del_maximo()
    local ctx, s, tg = setup()
    s.hp = 10
    local ev = Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 14); t.eq(ev[1].type, "heal"); t.eq(ev[1].target, "player"); t.eq(ev[1].amount, 4)
    t.eq(tg.hp, 20, "no dispara")
    s.hp = 18
    ev = Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 20, "tope en el máximo"); t.eq(ev[1].amount, 2)
    ev = Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 20); t.eq(ev[1].amount, 0)
    t.eq(Data.whisky.heal, 4)
end

function S.test_whisky_con_cadena_cura_mas()
    local ctx, s = setup()
    s.hp = 4
    ctx.extra = 2
    Bullets.resolve("whisky", ctx)
    t.eq(s.hp, 10)
end

function S.test_lazo_2_de_dano_y_enlaza_al_blanco()
    local ctx, s, tg = setup()
    s.next_bonus = 4
    local ev = Bullets.resolve("lazo", ctx)
    t.eq(tg.hp, 14, "2 + bonus de Rebote")
    t.eq(ev[1].type, "damage"); t.eq(ev[2].type, "lasso"); t.eq(ev[2].target, "rival")
    t.eq(tg.lassoed, true)
    ev = Bullets.resolve("lazo", ctx)
    t.eq(ev[2].already, true, "no se acumula")
end

function S.test_lazo_con_escudo_y_con_esquiva_enlaza_igual()
    local ctx, _, tg = setup()
    tg.shield = 6
    local ev = Bullets.resolve("lazo", ctx)
    t.eq(ev[1].absorbed, 2); t.eq(tg.hp, 20); t.eq(tg.lassoed, true)
    tg.lassoed, tg.shield, tg.dodge = false, 0, true
    ev = Bullets.resolve("lazo", ctx)
    t.eq(ev[1].dodged, 2); t.eq(tg.hp, 20); t.eq(tg.lassoed, true, "la Esquiva anula el daño, no el lazo")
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
                            s.next_bonus, s.hp, s.shots_since_reload = bonus, 5, dead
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
                                t.eq(ev[1].parts.shots, dead)
                                t.eq(ev[1].parts.plata, math.min(Data.plata.per_shot * dead, Data.plata.max_bonus))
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
    s.next_bonus = 4
    local ev = Bullets.resolve("plomo", ctx)
    t.eq(ev[1].parts.base, 3); t.eq(ev[1].parts.rebote, 4); t.eq(ev[1].parts.extra, 0)
    ctx, s = setup()
    s.next_bonus = 4
    ev = Bullets.resolve("doble", ctx)
    t.eq(ev[1].parts.rebote, 4); t.eq(ev[2].parts.rebote, 0); t.eq(ev[2].parts.base, 2)
end

return S
