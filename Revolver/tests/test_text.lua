-- Textos de la pantalla: el registro dice en lenguaje claro lo que devuelven las reglas.
local t = require("tests.t")
local Text = require("src.ui.text")
local Duel = require("src.rules.duel")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")

local S = {}
local names = { player = "El Chico", rival = "El Forastero" }

local function fire(who, bullet, slot, ...)
    local ev = { { type = "fire", who = who, slot = slot or 2, bullet = bullet } }
    for _, e in ipairs({ ... }) do
        e.source = e.source or who
        e.bullet = bullet
        ev[#ev + 1] = e
    end
    return ev
end

function S.test_plomo_to_rival()
    local lines = Text.describe(fire("player", "plomo", 2, { type = "damage", target = "rival", amount = 2, absorbed = 0 }), names)
    t.eq(#lines, 1)
    t.eq(lines[1], "Disparas Plomo: 2 de daño al Forastero.")
end

function S.test_rival_hits_player_with_shield()
    local lines = Text.describe(fire("rival", "plomo", 1, { type = "damage", target = "player", amount = 1, absorbed = 1 }), names)
    t.eq(lines[1], "El Forastero dispara Plomo: 1 de daño a ti (tu escudo para 1).")
end

function S.test_click()
    local lines = Text.describe(fire("rival", nil, 2, { type = "click" }), names)
    t.eq(lines[1], "El Forastero dispara: clic, recámara vacía.")
end

function S.test_fogueo_and_doble()
    t.eq(Text.describe(fire("player", "fogueo", 4, { type = "shield", target = "player", amount = 3 }), names)[1],
        "Disparas Fogueo: ganas 3 de escudo.")
    local lines = Text.describe(fire("player", "doble", 3,
        { type = "damage", target = "rival", amount = 1, absorbed = 0 },
        { type = "damage", target = "rival", amount = 1, absorbed = 0 }), names)
    t.eq(lines[1], "Disparas Doble: 2 impactos, 2 de daño al Forastero.")
end

function S.test_chico_double_is_one_line()
    local ev = fire("player", "plomo", 1,
        { type = "damage", target = "rival", amount = 2, absorbed = 0 },
        { type = "trait", who = "player", trait = "double_first_slot", slot = 1 },
        { type = "damage", target = "rival", amount = 2, absorbed = 0 })
    local lines = Text.describe(ev, names)
    t.eq(#lines, 1)
    t.eq(lines[1], "Disparas Plomo: 2 impactos, 4 de daño al Forastero (recámara 1, dos veces).")
end

function S.test_turn_start_damage_and_win()
    local ev = {
        { type = "turn", who = "rival", turn = 4 },
        { type = "damage", target = "rival", amount = 1, absorbed = 0, source = "player", cause = "burn" },
        { type = "damage", target = "player", amount = 5, absorbed = 0, source = "rival", cause = "fuse" },
        { type = "win", who = "rival" },
    }
    local lines = Text.describe(ev, names)
    t.eq(#lines, 3)
    t.eq(lines[1], "Quemadura: 1 de daño al Forastero.")
    t.eq(lines[2], "Estalla la Dinamita: 5 de daño a ti.")
    t.eq(lines[3], "El Forastero te ha ganado.")
end

function S.test_spin_lines()
    t.eq(Text.describe({ { type = "spin", who = "player", slot = 4, spins_left = 1 } }, names)[1],
        "Giras el tambor: recámara 4 (queda 1 giro).")
    t.eq(Text.describe({ { type = "spin", who = "player", slot = 2, spins_left = 0, chosen = 1 } }, names)[1],
        "Eliges recámara 2 (quedan 0 giros).")
end

-- Spec 009 R4.3: el registro dice dónde se para el giro inicial de cada tambor; con El Tahúr, que
-- elige él; el giro del rival y su recarga dicen dónde se paran.
function S.test_giro_inicial_y_del_rival()
    local l = Text.describe({ { type = "spin", who = "player", slot = 4 }, { type = "spin", who = "rival", slot = 2 } }, names)
    t.eq(l[1], "El tambor se para en la recámara 4.")
    t.eq(l[2], "El tambor de El Forastero se para en la recámara 2.")
    t.eq(Text.describe({ { type = "spin_options", who = "player", options = { 3, 5 }, start = true } }, names)[1],
        "Eliges tú dónde se para el tambor: recámara 3 o 5.")
    t.eq(Text.describe({ { type = "spin", who = "player", slot = 5, chosen = 2, start = true } }, names)[1],
        "Eliges la recámara 5.")
    t.eq(Text.describe({ { type = "spin", who = "rival", slot = 3, spins_left = 0, voluntary = true } }, names)[1],
        "El Forastero gira el tambor: se para en la recámara 3 (quedan 0 giros).")
    l = Text.describe({ { type = "reload", who = "rival", bullets = {}, forced = true },
        { type = "spin", who = "rival", slot = 6, reload = true } }, names)
    t.eq(#l, 1)
    t.eq(l[1], "El Forastero recarga el tambor. Se para en la recámara 6.")
    -- Tu giro tras recargar no lleva línea: ya lo cuentan el tambor y "Ahora".
    t.eq(#Text.describe({ { type = "spin", who = "player", slot = 2, reload = true } }, names), 0)
end

-- Recarga de varios turnos (Trilladora): cada turno perdido tiene su línea.
function S.test_sigue_recargando()
    t.eq(Text.describe({ { type = "reload_wait", who = "rival", turns_left = 1 } }, names)[1],
        "El Forastero sigue recargando (le queda 1 turno).")
    t.eq(Text.describe({ { type = "reload_wait", who = "player", turns_left = 0 } }, names)[1],
        "Sigues recargando (último turno).")
end

-- Spec 009 R8: un disparo de varias balas con su daño total.
function S.test_volley_desc()
    local vol = { count = 3, total = 7, absorbed = 2, dodged = 0, shots = {
        { bullet = "plomo" }, { bullet = "fuego" }, { spent = true, bullet = nil } } }
    t.eq(Text.volley_desc(vol, { target = "player" }), "Un disparo de 3: Plomo + Fuego + gastada; 7 de daño en total (tu escudo para 2)")
    vol = { count = 2, total = 0, absorbed = 0, dodged = 0, shield = 3, shots = { { bullet = "fogueo" }, {} } }
    t.eq(Text.volley_desc(vol), "Un disparo de 2: Fogueo + vacía; sin daño; +3 de escudo")
end

function S.test_every_bullet_has_text()
    for _, id in ipairs({ "plomo", "fogueo", "rebote", "doble", "fuego", "dinamita", "punta_hueca", "plata" }) do
        t.truthy(#Text.bullet_name(id) > 0, id)
        t.truthy(#Text.bullet_desc(id) > 0, id)
    end
    t.eq(Text.bullet_name(nil), "Vacía")
end

-- Un duelo real de principio a fin: cada disparo da exactamente una línea y nada falla.
function S.test_real_duel_one_line_per_shot()
    local d, ev = Duel.new(Characters.chico, Rivals.cuatrero, 7)
    local n = { player = "El Chico", rival = "El Cuatrero" }
    Text.describe(ev, n)
    local guard = 0
    while not d:is_over() and guard < 100 do
        guard = guard + 1
        -- Sin balas (Spec 003 R2.2) recarga con la última carga cerrada.
        local events = d:must_reload() and d:player_reload_close(d:player_reload_start()) or d:player_fire()
        if d.phase == "rival" then
            for _, e in ipairs(d:rival_turn()) do events[#events + 1] = e end
        end
        local fires = 0
        for _, e in ipairs(events) do if e.type == "fire" then fires = fires + 1 end end
        local lines = Text.describe(events, n)
        local shot_lines = 0
        for _, l in ipairs(lines) do
            if l:find("^Disparas") or l:find("^El Cuatrero dispara") then shot_lines = shot_lines + 1 end
        end
        t.eq(shot_lines, fires, "una línea por disparo")
    end
    t.truthy(d:is_over(), "el duelo termina")
end

-- Textos de la previsión (Spec 005, tarea 3.5). Resúmenes fijos con el formato de Preview.
local Preview = require("src.rules.preview")

local function hit(base, more)
    local p = { base = base, rebote = 0, extra = 0 }
    for k, v in pairs(more or {}) do p[k] = v end
    local raw = p.base + p.rebote + p.extra + (p.plata or 0)
    return { raw = raw, absorbed = 0, parts = p }
end

local function shot(bullet, hits, fields)
    local s = { bullet = bullet, slot = 2, hits = hits, total = 0 }
    for _, h in ipairs(hits) do s.total = s.total + h.raw end
    for k, v in pairs(fields or {}) do s[k] = v end
    return s
end

function S.test_shot_desc_examples()
    -- Números con la escala x2 de la Spec 014 (R2.1).
    t.eq(Text.shot_desc(shot("plomo", { hit(4, { rebote = 4 }) }, { rebote = 4 })), "Plomo: 8 de daño (4 +4 Rebote)")
    t.eq(Text.shot_desc(shot("plomo", { hit(4), hit(4) }, { twice = true, slot = 1 })),
        "Plomo: 8 de daño (4 y 4, dos veces)")
    t.eq(Text.shot_desc(shot("rebote", { hit(2), hit(2, { rebote = 4 }) }, { twice = true, slot = 1, rebote = 4 })),
        "Rebote: 8 de daño (2 y 2 +4 Rebote, dos veces); tu siguiente disparo +2")
    t.eq(Text.shot_desc(shot("plata", { hit(2, { plata = 4, shots = 4 }) }, { plata = 4, shots = 4 })),
        "Plata: 6 de daño (2 +4 por 4 disparos desde la recarga, tope +4)")
    t.eq(Text.shot_desc(shot("plata", { hit(2, { plata = 1, shots = 1 }) }, { plata = 1, shots = 1 })),
        "Plata: 3 de daño (2 +1 por 1 disparo desde la recarga, tope +4)")
    local ph = hit(2, { shielded = true })
    ph.absorbed = 2
    t.eq(Text.shot_desc(shot("punta_hueca", { ph }, { shielded = true })),
        "Punta hueca: 2 de daño (rival con escudo; su escudo para 2)")
    t.eq(Text.shot_desc(shot("punta_hueca", { hit(8, { shielded = false }) }, { shielded = false })),
        "Punta hueca: 8 de daño (rival sin escudo)")
    t.eq(Text.shot_desc(shot("plomo", { hit(4, { extra = 2 }) }, { chain = 2 })), "Plomo: 6 de daño (4 +2 cadena)")
    t.eq(Text.shot_desc(shot("plomo", { hit(4, { extra = 2 }) }, { saloon = 2 })), "Plomo: 6 de daño (4 +2 Saloon)")
    t.eq(Text.shot_desc(shot("fuego", { hit(2, { rebote = 4 }) }, { rebote = 4 })),
        "Fuego: 6 de daño (2 +4 Rebote) y quema 3 turnos")
    t.eq(Text.shot_desc(shot("fogueo", {}, { shield = 8, saloon = 2 })), "Fogueo: 8 de escudo (+2 Saloon)")
end

function S.test_shot_desc_without_modifiers_is_bullet_desc()
    for _, id in ipairs({ "plomo", "fuego", "doble", "lazo", "rebote" }) do
        local hits = id == "doble" and { hit(2), hit(2) } or { hit(id == "plomo" and 4 or 2) }
        t.eq(Text.shot_desc(shot(id, hits)), Text.bullet_name(id) .. ": " .. Text.bullet_desc(id), id)
    end
    t.eq(Text.shot_desc(shot("fogueo", {}, { shield = 6 })), "Fogueo: " .. Text.bullet_desc("fogueo"))
    t.eq(Text.shot_desc(shot("dinamita", {}, { fuse = 10 })), "Dinamita: " .. Text.bullet_desc("dinamita"))
    t.eq(Text.shot_desc(shot("whisky", {}, { heal = 4 })), "Whisky: " .. Text.bullet_desc("whisky"))
    t.eq(Text.shot_desc(shot("esquiva", {})), "Esquiva: " .. Text.bullet_desc("esquiva"))
    t.eq(Text.shot_desc({ click = true, slot = 3 }), nil)
    t.eq(Text.shot_desc({ lassoed = true, slot = 3 }), nil)
end

function S.test_shot_desc_numbers_come_from_summary()
    -- total y desglose inventados: el texto los repite tal cual, no los recalcula
    local s = shot("plomo", { hit(97, { rebote = 2 }) }, { rebote = 2 })
    s.total = 99
    t.eq(Text.shot_desc(s), "Plomo: 99 de daño (97 +2 Rebote)")
    local p = shot("plata", { hit(7, { plata = 5, shots = 9 }) }, { plata = 5, shots = 9 })
    t.eq(Text.shot_desc(p), "Plata: 12 de daño (7 +5 por 9 disparos desde la recarga, tope +4)")
end

function S.test_shot_desc_both_values()
    local ph = hit(2, { shielded = true })
    ph.absorbed = 2
    t.eq(Text.shot_desc(shot("punta_hueca", { ph }, { shielded = true }), { target = "player", both_values = true }),
        "Punta hueca: 6 sin escudo, 2 con escudo (ahora 2, tienes escudo)")
    t.eq(Text.shot_desc(shot("punta_hueca", { hit(6, { rebote = 2, shielded = false }) }, { shielded = false, rebote = 2 }),
        { target = "player", both_values = true }),
        "Punta hueca: 6 sin escudo, 2 con escudo (ahora 8: 6 +2 Rebote, no tienes escudo)")
    t.eq(Text.shot_desc(shot("rebote", { hit(2, { rebote = 4 }) }, { rebote = 4 }), { target = "player" }),
        "Rebote: 6 de daño (2 +4 Rebote); su siguiente disparo +2")
end

local CHICO = { "plomo", "fogueo", "plomo", "rebote", "plomo", "plomo" }

function S.test_plan_desc_chico_load()
    local plan = Preview.plan(CHICO, { trait = "double_first_slot" })
    t.eq(Text.plan_desc(plan[5], plan), "5 de daño tras el Rebote de la recámara 4 (3 +2)")
    t.eq(Text.plan_desc(plan[4], plan), "2 de daño; da +2 a Plomo (recámara 5)")
    t.eq(Text.plan_desc(plan[1], plan), "6 de daño (3 y 3, dos veces)")
    t.eq(Text.plan_desc(plan[3], plan), Text.bullet_desc("plomo"))
    t.eq(Text.plan_desc(plan[2], plan), Text.bullet_desc("fogueo"))
    t.eq(Text.plan_tag(plan[5]), "+2")
    t.eq(Text.plan_tag(plan[1]), "x2")
    t.eq(Text.plan_tag(plan[3]), nil)
    t.eq(Text.plan_tag(plan[4]), nil)
end

function S.test_plan_desc_rebote_cases()
    local only = Preview.plan({ "rebote", "fogueo", false, "whisky", false, false })
    t.eq(Text.plan_desc(only[1], only), "2 de daño; da +2 a sí mismo en la vuelta siguiente")
    -- sin receptora: entrada fija (Preview.plan siempre encuentra al propio Rebote)
    local e = { slot = 2, bullet = "rebote", nominal = shot("rebote", { hit(2) }) }
    t.eq(Text.plan_desc(e), "2 de daño; ninguna bala con daño recibe su +2")
    local first = Preview.plan({ "rebote", "plomo" }, { trait = "double_first_slot" })
    t.eq(Text.plan_desc(first[1], first), "6 de daño (2 y 2 +2 Rebote, dos veces); da +2 a Plomo (recámara 2)")
end

function S.test_plan_desc_chain_saloon_plata_punta()
    local chain = Preview.plan({ "plomo", "plomo", false, false, false, false }, { trait = "chain_bonus", chain_bonus = 2 })
    t.eq(Text.plan_desc(chain[2], chain), "5 de daño (3 +2 cadena)")
    t.eq(Text.plan_tag(chain[2]), "+2")
    local saloon = Preview.plan({ "plomo", "fogueo", false, false, false, false }, { bonus = { bullet_id = "plomo", amount = 2 } })
    t.eq(Text.plan_desc(saloon[1], saloon), "5 de daño (3 +2 Saloon)")
    t.eq(Text.plan_tag(saloon[1]), "+2")
    local plata = Preview.plan({ "plata", "plomo", false, false, "plomo", "plomo" }, { spent = { [6] = true } })
    t.eq(Text.plan_desc(plata[1], plata), "2 de daño; sube con cada disparo tuyo desde la recarga")
    local late = Preview.plan({ "plomo", "plomo", "plata", false, false, false })
    t.eq(Text.plan_desc(late[3], late),
        "4 de daño (2 +2 por 2 disparos desde la recarga, tope +4); sube con cada disparo tuyo desde la recarga")
    local ph = Preview.plan({ "punta_hueca", "fogueo", "plomo", "plomo", "plomo", "plomo" })
    t.eq(Text.plan_desc(ph[1], ph), Text.bullet_desc("punta_hueca"))
    local ph2 = Preview.plan({ "rebote", "punta_hueca", "fogueo", "plomo", "plomo", "plomo" })
    t.eq(Text.plan_desc(ph2[2], ph2), "8 de daño tras el Rebote de la recámara 1 (6 +2); con escudo la base es 2 en vez de 6")
    t.eq(Text.plan_desc(false), nil)
    t.eq(Text.plan_tag(false), nil)
end

function S.test_plan_desc_numbers_come_from_entry()
    local e = { slot = 3, bullet = "plomo", rebote_from = 9, rebote = 7,
        nominal = shot("plomo", { hit(50, { rebote = 7 }) }, { rebote = 7 }) }
    e.nominal.total = 123
    t.eq(Text.plan_desc(e), "123 de daño tras el Rebote de la recámara 9 (50 +7)")
    t.eq(Text.plan_tag(e), "+7")
end

-- Spec 008 R5.5: la Plata dice que cuentan también las gastadas y su tope (números de datos).
function S.test_texto_de_plata_con_gastadas_y_tope()
    t.eq(Text.bullet_desc("plata"), "2 de daño +1 por disparo desde la recarga (máx. +4)")
end
-- El escudo que se pierde al empezar el turno tiene línea en el registro (antes pasaba sin explicar).
function S.test_escudo_perdido_tiene_linea()
    local lines = Text.describe({ { type = "shield_lost", target = "player", amount = 3 } }, names)
    t.eq(lines[1], "Tu escudo (3) se pierde al empezar tu turno.")
    lines = Text.describe({ { type = "shield_lost", target = "rival", amount = 1 } }, names)
    t.eq(lines[1], "El Forastero pierde su escudo (1) al empezar su turno.")
end
-- La regla propia se dice para el arma: caño izquierdo con la Recortada; Tahúr sin efecto si no gira.
function S.test_rasgo_segun_arma()
    local Weapons = require("src.data.weapons")
    t.eq(Text.trait_text(Characters.chico, Weapons.revolver), Characters.chico.trait_text)
    t.eq(Text.trait_text(Characters.chico, Weapons.shotgun), "El caño izquierdo dispara dos veces seguidas")
    t.eq(Text.trait_text(Characters.tahur, Weapons.revolver), Characters.tahur.trait_text)
    -- Spec 015 R4.3 (D-168): con un arma sin giro, su Corte.
    t.eq(Text.trait_text(Characters.tahur, Weapons.carbine),
        "Corte: una vez por recarga mueve el puntero 1 recámara, sin disparar")
    t.eq(Text.trait_text(Characters.tahur, Weapons.gatling), Text.trait_text(Characters.tahur, Weapons.carbine))
    t.eq(Text.trait_text(Characters.tahur, Weapons.shotgun),
        "Corte: una vez por recarga invierte los caños en la descarga doble")
    t.eq(Text.trait_text(Characters.viuda, nil), Characters.viuda.trait_text)
    t.eq(Text.trait_text(Characters.viuda, Weapons.revolver), Characters.viuda.trait_text)
    t.truthy(Text.trait_text(Characters.viuda, Weapons.shotgun):find('sin balas', 1, true), 'Recortada: umbral 0')
    -- Spec 013 R5: el mismo texto con la Carabina (arma no circular).
    t.eq(Text.trait_text(Characters.viuda, Weapons.carbine), "Recarga gratis sin balas; nunca por voluntad")
    t.eq(Text.trait_text(Characters.viuda, Weapons.shotgun), "Recarga gratis sin balas; nunca por voluntad")
    t.eq(Text.trait_text(Characters.viuda, Weapons.gatling), "Con 2 balas o menos, recarga obligatoria y gratis salvo en caliente",
        "Spec 016 tarea 12: ráfaga de 3")
end

-- Spec 012 R1.7: cartel de recarga obligatoria diferenciado según balas que quedan.
function S.test_forced_headline_segun_live_left()
    t.eq(Text.forced_headline(0), Text.FORCED_HEADLINE,  "0 balas: cartel genérico")
    t.eq(Text.forced_headline(nil), Text.FORCED_HEADLINE, "nil: cartel genérico")
    t.eq(Text.forced_headline(1), Text.LAST_BULLET_HEADLINE, "1 bala: cartel de última")
    t.eq(Text.LAST_BULLET_HEADLINE, "ÚLTIMA BALA: RECARGA")
    t.eq(Text.FORCED_HEADLINE, "SIN BALAS: RECARGA")
end

-- Spec 012 R1.7: la línea del registro de recarga de La Viuda con live_left usa VIUDA_RELOAD_LOG.
function S.test_registro_viuda_recarga_con_bala_viva()
    local ev = {
        { type = "reload", who = "player", forced = true, live_left = 1, bullets = {} },
        { type = "trait", trait = "free_forced_reload", who = "player" },
    }
    local lines = Text.describe(ev, names)
    t.eq(lines[1], Text.VIUDA_RELOAD_LOG, "usa la constante de text.lua")
    -- Sin live_left: no es la línea de La Viuda aunque siga el turno.
    local ev2 = {
        { type = "reload", who = "player", forced = true, bullets = {} },
        { type = "trait", trait = "free_forced_reload", who = "player" },
    }
    local lines2 = Text.describe(ev2, names)
    t.truthy(lines2[1] ~= Text.VIUDA_RELOAD_LOG, "sin live_left no es el texto de La Viuda")
end

-- Subtítulo del cartel: el número de balas sale de live_left, no está fijo en la UI.
function S.test_forced_sub_cuenta_balas()
    t.eq(Text.forced_sub(0, false), "No te queda ninguna bala sin gastar. Pulsa R para recargar.")
    t.eq(Text.forced_sub(1, true), "Te queda 1 bala sin gastar. Pulsa R: recargas y sigue tu turno.")
    t.eq(Text.forced_sub(2, true), "Te quedan 2 balas sin gastar. Pulsa R: recargas y sigue tu turno.")
end

-- Spec 012 R2.7 y R2.10: frases del aviso, recordatorio y botones; los números salen de
-- src/data/incidents.lua.
function S.test_textos_de_los_sucesos()
    t.eq(Text.incident_warn("bandidos"), "Bandidos en la cresta: gasta un Plomo o pierde 4 de salud.")
    t.eq(Text.incident_warn("estampida"), "Estampida: gasta un Fogueo para cubrirte o pierde 6 de salud.")
    t.eq(Text.incident_warn("granero"), "Fuego en el granero: gasta una bala que no sea Plomo o te quemas 2 turnos.")
    t.eq(Text.incident_warn("cazarrecompensas"), "Cazarrecompensas: gasta dos balas o pierde 8 de salud.")
    t.eq(Text.incident_short("bandidos"), "Bandidos: 1 Plomo o 4 de salud")
    t.eq(Text.incident_short("granero"), "Granero: 1 bala (no Plomo) o quemado 2 turnos")
    t.eq(Text.incident_short("cazarrecompensas"), "Cazarrecompensas: 2 balas o 8 de salud")
    t.eq(Text.incident_bullet_button({ "plomo" }, { 5 }), "[1] Gastar Plomo (recámara 5)")
    t.eq(Text.incident_bullet_button({ "fuego", "plomo" }, { 5, 4 }), "[1] Gastar 2 balas (recámaras 5 y 4)")
    t.eq(Text.incident_penalty_button("bandidos"), "[2] Perder 4 de salud")
    t.eq(Text.incident_penalty_button("granero"), "[2] Quemarte 2 turnos")
    for _, id in ipairs(require("src.data.incidents").list) do
        t.truthy(Text.incident_name(id), "nombre de " .. id)
        t.truthy(require("src.ui.sprites").INCIDENT_ICON[id], "icono de " .. id)
    end
end

-- R2.10: líneas del pago de los dos lados.
function S.test_registro_del_pago_del_suceso()
    local cob = { player = "El Chico", rival = "El Cobrador" }
    local mine = Text.describe({
        { type = "incident_pay", who = "player", id = "bandidos", method = "bullet", slots = { 5 }, amount = 1 },
        { type = "spent", who = "player", slot = 5, bullet = "plomo", incident = true },
    }, cob)
    t.eq(#mine, 1, "el gasto va en la línea del pago")
    t.eq(mine[1], "Gastas el Plomo de la recámara 5 contra los bandidos.")
    local two = Text.describe({
        { type = "incident_pay", who = "player", id = "cazarrecompensas", method = "bullet", slots = { 5, 4 }, amount = 2 },
        { type = "spent", who = "player", slot = 5, bullet = "dinamita", incident = true },
        { type = "spent", who = "player", slot = 4, bullet = "plomo", incident = true },
    }, cob)
    t.eq(two[1], "Gastas la Dinamita de la recámara 5 y el Plomo de la 4 contra el cazarrecompensas.")
    local rival = Text.describe({
        { type = "turn", who = "rival", turn = 4 },
        { type = "incident_pay", who = "rival", id = "bandidos", method = "bullet", slots = { 6 }, amount = 1 },
        { type = "spent", who = "rival", slot = 6, bullet = "plomo", incident = true },
    }, cob)
    t.eq(rival[1], "El Cobrador gasta un Plomo contra los bandidos.")
    -- Sin balas válidas: castigo al empezar el turno (el evento turn va antes).
    local lack = Text.describe({
        { type = "turn", who = "player", turn = 5 },
        { type = "incident_pay", who = "player", id = "bandidos", method = "penalty", amount = 4 },
        { type = "hp_loss", who = "player", amount = 4 },
    }, cob)
    t.eq(#lack, 1, "la pérdida de salud va en la línea del pago")
    t.eq(lack[1], "No tienes Plomo: pierdes 4 de salud.")
    local low = Text.describe({
        { type = "turn", who = "rival", turn = 4 },
        { type = "incident_pay", who = "rival", id = "estampida", method = "penalty", amount = 1 },
        { type = "hp_loss", who = "rival", amount = 1 },
    }, cob)
    t.eq(low[1], "El Cobrador no tiene Fogueo: pierde 1 de salud (la salud no baja de 1).")
    -- Elegido con [2]: el pago llega solo.
    local chosen = Text.describe({
        { type = "incident_pay", who = "player", id = "bandidos", method = "penalty", amount = 4 },
        { type = "hp_loss", who = "player", amount = 4 },
    }, cob)
    t.eq(chosen[1], "Pierdes 4 de salud por los bandidos.")
    local burn = Text.describe({
        { type = "incident_pay", who = "player", id = "granero", method = "penalty", amount = 2 },
        { type = "burn", target = "player", turns = 2, amount = 2, incident = true },
    }, cob)
    t.eq(#burn, 1, "la quemadura va en la línea del pago")
    t.eq(burn[1], "Te quemas 2 turnos por el fuego del granero.")
end

-- R2.10: en duelos reales, cada aviso, elección y pago de los 4 sucesos (con bala, con castigo
-- elegido y sin balas válidas) tiene su línea, que empieza en ese evento y cabe en el registro.
function S.test_cada_evento_de_suceso_tiene_linea()
    local Weapons = require("src.data.weapons")
    local pay_with = { bandidos = "plomo", estampida = "fogueo", granero = "fuego", cazarrecompensas = "plomo" }
    local INCIDENT = { incident_warn = true, incident_choice = true, incident_pay = true }
    local max_chars = math.floor((608 - 12) / 6) -- ancho del registro en caracteres de Monogram
    for id, bullet in pairs(pay_with) do
        for _, case in ipairs({ "bullet", "penalty", "none" }) do
            -- Sin balas válidas: Fogueo contra los bandidos, Plomo contra la estampida y el granero, y
            -- una sola bala contra el cazarrecompensas.
            local none = { bandidos = "fogueo", estampida = "plomo", granero = "plomo", cazarrecompensas = false }
            local b = bullet
            if case == "none" then b = none[id] end
            local load = { b, b, b, b, b, b }
            if load[1] == false then load[1] = "plomo" end
            local d = Duel.new({ name = "P", hp = 50, bullets = load }, { name = "R", hp = 50, bullets = load },
                1, nil, nil, Weapons.revolver)
            d.incident = { id = id, warn_turn = 2 }
            -- Con una sola bala (Cazarrecompensas sin balas válidas), que no se dispare antes del pago.
            d.player.cylinder.pointer, d.rival.cylinder.pointer = 2, 2
            local seen = {}
            local function check(events)
                local lines, starts = Text.describe(events, names)
                local at = {}
                for k, i in ipairs(starts) do
                    at[i] = true
                    local n = select(2, lines[k]:gsub("[^\128-\191]", ""))
                    t.truthy(n <= max_chars, "cabe en el registro: " .. lines[k])
                end
                for i, ev in ipairs(events) do
                    if INCIDENT[ev.type] then
                        t.truthy(at[i], id .. " " .. case .. ": " .. ev.type .. " tiene línea")
                        seen[ev.type] = (seen[ev.type] or 0) + 1
                    end
                end
            end
            for _ = 1, 4 do
                if d:is_over() then break end
                if d:can_pay_incident() then check(d:player_pay_incident(case == "penalty" and "penalty" or "bullet")) end
                if d:must_reload() then
                    check(d:player_reload_close(d:player_reload_start()))
                else
                    check(d:player_fire())
                end
                if d.phase == "rival" then check(d:rival_turn()) end
            end
            t.eq(seen.incident_warn, 1, id .. " " .. case .. ": aviso")
            t.eq(seen.incident_pay, 2, id .. " " .. case .. ": pagan los dos")
            t.eq(seen.incident_choice or 0, case == "none" and 0 or 1, id .. " " .. case .. ": elección")
        end
    end
end
return S
