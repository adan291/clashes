-- Spec 012 R3.8 (tarea 9): combos en pantalla. Textos en src/ui/text.lua que caben en una línea del
-- panel de la carga, cordón entre las recámaras que forman pareja, línea del combo en la
-- descripción, registro y texto flotante al activarse y etiqueta en "Ahora", "Luego" e "Intención".
local t = require("tests.t")
local Text = require("src.ui.text")
local Anim = require("src.ui.anim")
local DuelView = require("src.ui.duel_view")
local LoadView = require("src.ui.load_view")
local Combos = require("src.rules.combos")
local ComboData = require("src.data.combos")
local Cylinder = require("src.rules.cylinder")
local Duel = require("src.rules.duel")
local Run = require("src.rules.run")
local Weapons = require("src.data.weapons")

local S = {}

local NAMES = { player = "El Chico", rival = "El Forastero", sizes = { player = 6, rival = 6 } }

local function ulen(s)
    local _, n = s:gsub("[^\128-\191]", "")
    return n
end

local function has(lines, text)
    for _, l in ipairs(lines) do
        if l == text then return true end
    end
    return false
end

function S.test_los_textos_de_los_4_combos_salen_de_text_y_caben_en_una_linea_del_panel()
    local width = LoadView.L.info.w - 16 -- ancho de texto del panel de la bala (draw_info)
    t.eq(#ComboData.order, 4)
    for _, id in ipairs(ComboData.order) do
        local name, tag, line = Text.combo_name(id), Text.combo_tag(id), Text.combo_line(id)
        t.truthy(name and tag and line, id .. ": nombre, etiqueta y línea")
        t.eq(line:sub(1, #name + 2), name .. ": ", id .. ": la línea empieza por el nombre")
        t.truthy(ulen(line) * DuelView.CHAR_W <= width, id .. ": cabe en una línea (" .. ulen(line) .. " letras)")
    end
    t.eq(Text.combo_tag("nudo"), "(Nudo)")
    t.eq(Text.combo_tag("mecha_corta"), "(Mecha corta)")
    t.eq(Text.combo_tag("salto_plata"), "(Salto)")
    t.eq(Text.combo_line("mecha_corta"), "Mecha corta: la Dinamita estalla en 1 turno.")
    t.eq(Text.combo_tag("traca"), "(Traca)")
    t.eq(Text.combo_line("traca"), "Traca: estalla al recargar.")
end

function S.test_parejas_para_el_cordon()
    local cyl = Cylinder.new({ "fuego", "dinamita", "lazo", "punta_hueca", "plata", false }, 6, true)
    local links = Combos.links(cyl)
    t.eq(#links, 3)
    t.eq(links[1].combo, "mecha_corta"); t.eq(links[1].slot, 2); t.eq(links[1].neighbor, 1)
    t.eq(links[2].combo, "nudo"); t.eq(links[2].slot, 4); t.eq(links[2].neighbor, 3)
    t.eq(links[3].combo, "salto_plata"); t.eq(links[3].slot, 5); t.eq(links[3].neighbor, 6)
    -- Circular: la Dinamita de la 1 tiene detrás el Fuego de la 6; en fila, no.
    t.eq(#Combos.links(Cylinder.new({ "dinamita", false, false, false, false, "fuego" }, 6, true)), 1)
    t.eq(#Combos.links(Cylinder.new({ "dinamita", false, false, false, false, "fuego" }, 6, false)), 0)
    -- La bala gastada ya no marca pareja; la vecina gastada sí cuenta.
    local spent = Cylinder.new({ "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }, 6, true)
    spent:spend(1)
    t.eq(#Combos.links(spent), 1, "Fuego gastado: la pareja sigue")
    spent:spend(2)
    t.eq(#Combos.links(spent), 0, "Dinamita gastada: sin marca")
    -- Caños independientes: sin Salto de plata.
    t.eq(#Combos.links(Cylinder.new({ "plata", false }, 2, false), true), 0)
    -- El modelo mostrado del duelo da lo mismo.
    local f = { slots = { "fuego", "dinamita", false, false, false, false }, spent = {} }
    t.eq(#DuelView.drum_links(f, Weapons[Weapons.default]), 1)
end

local function load_view(bullets, sel)
    local run = Run.new("chico", 1)
    local v = setmetatable({}, { __index = LoadView })
    v:enter(run, 1)
    v.load = { bullets = function() return bullets end, marked_slot = function() return nil end }
    v.kb, v.sel = true, sel
    return v
end

function S.test_la_descripcion_de_la_bala_en_la_carga_lleva_la_linea_del_combo()
    local bullets = { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }
    for _, slot in ipairs({ 1, 2 }) do
        local info = load_view(bullets, slot):info_texts()
        t.eq(info.combo, Text.combo_line("mecha_corta"), "recámara " .. slot)
    end
    t.eq(load_view(bullets, 3):info_texts().combo, nil, "el Plomo no forma pareja")
    t.eq(load_view({ "dinamita", "fuego", "plomo", "plomo", "plomo", "plomo" }, 1):info_texts().combo, nil,
        "Fuego detrás de la Dinamita no es combo")
    local salto = load_view({ "plata", false, "plomo", "plomo", "plomo", "plomo" }, 1):info_texts()
    t.eq(salto.combo, Text.combo_line("salto_plata"))
end

-- Cierre de la Spec 012 (trabajo A): con la Mecha corta montada, la descripción dice los mismos
-- turnos que la línea del combo; sin combo, los de la bala.
function S.test_la_descripcion_de_la_dinamita_con_mecha_corta_dice_1_turno()
    local d = require("src.data.bullets").dinamita
    local turns = ComboData.mecha_corta.fuse_turns
    local one = "mecha: " .. d.fuse_damage .. " de daño en " .. turns .. " turno"
    local info = load_view({ "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }, 2):info_texts()
    t.eq(info.desc, one)
    t.eq(info.combo, Text.combo_line("mecha_corta"))
    -- recámara 1 de El Chico: dos veces y las dos con la mecha corta
    info = load_view({ "dinamita", "plomo", "plomo", "plomo", "plomo", "fuego" }, 1):info_texts()
    t.eq(info.desc, "mecha: " .. 2 * d.fuse_damage .. " de daño en " .. turns .. " turno (dos veces)")
    -- sin combo: la mecha de la bala
    info = load_view({ "plomo", "dinamita", "fuego", "plomo", "plomo", "plomo" }, 2):info_texts()
    t.eq(info.desc, Text.bullet_desc("dinamita"))
    t.eq(load_view({ "dinamita", "fuego", "plomo", "plomo", "plomo", "plomo" }, 1):info_texts().desc,
        "mecha: " .. 2 * d.fuse_damage .. " de daño en " .. d.fuse_turns .. " turnos (dos veces)")
end

-- Revisión del cierre A, menor 1: en la recarga del duelo (rama self.reload de M:plan) la
-- descripción también sale con la Mecha corta.
function S.test_la_descripcion_en_la_recarga_tambien_dice_1_turno()
    local d = require("src.data.bullets").dinamita
    local v = load_view({ "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }, 2)
    local ch = v.run.character
    v.reload = true
    v.run.duel = { player = { trait = ch.trait, chain_bonus = ch.chain_bonus, bonus = nil, next_bonus = 0 } }
    local info = v:info_texts()
    t.eq(info.desc, "mecha: " .. d.fuse_damage .. " de daño en " .. ComboData.mecha_corta.fuse_turns .. " turno")
    t.eq(info.combo, Text.combo_line("mecha_corta"))
end

-- Revisión del cierre A, menor 2: con el tambor, el Nudo y el Salto de plata no cambian la
-- descripción de la carga (solo la Mecha corta cambia sus turnos).
function S.test_nudo_y_salto_no_cambian_la_descripcion_de_la_carga()
    local Preview = require("src.rules.preview")
    local cases = {
        { bullets = { "plomo", "plomo", "lazo", "punta_hueca", "plomo", "plomo" }, slots = { 3, 4 } },
        { bullets = { "plomo", "plomo", "plomo", "plomo", "plata", false }, slots = { 5 } },
    }
    for _, c in ipairs(cases) do
        local v = load_view(c.bullets, c.slots[1])
        t.truthy(#v:links() > 0, "hay combo montado")
        local ch = v.run.character
        local plain = Preview.plan(c.bullets, { trait = ch.trait, chain_bonus = ch.chain_bonus,
            bonus = v.run.bonus_next_duel })
        local with = v:plan()
        for _, slot in ipairs(c.slots) do
            t.eq(with[slot].fuse_turns, nil, "recámara " .. slot)
            t.eq(with[slot].nominal.total, plain[slot].nominal.total, "recámara " .. slot)
            t.eq(Text.plan_desc(with[slot], with), Text.plan_desc(plain[slot], plain), "recámara " .. slot)
        end
    end
end
function S.test_registro_del_combo_al_activarse()
    local mecha = {
        { type = "fire", who = "player", slot = 2, bullet = "dinamita" },
        { type = "combo", who = "player", combo = "mecha_corta", slot = 2, neighbor_slot = 1 },
        { type = "fuse", target = "rival", source = "player", bullet = "dinamita", amount = 4, turns = 1 },
    }
    local lines, starts = Text.describe(mecha, NAMES)
    t.eq(#lines, 2, table.concat(lines, " | "))
    t.truthy(lines[1]:find("enciende una mecha", 1, true), "la línea del disparo sigue con su efecto: " .. lines[1])
    t.eq(lines[2], "Mecha corta: la Dinamita estalla en 1 turno.")
    t.eq(starts[2], 2, "se anuncia con el evento combo")
    local nudo = {
        { type = "fire", who = "rival", slot = 4, bullet = "punta_hueca" },
        { type = "combo", who = "rival", combo = "nudo", slot = 4, neighbor_slot = 3 },
        { type = "shield_break", who = "rival", target = "player", amount = 2 },
        { type = "damage", target = "player", source = "rival", bullet = "punta_hueca", amount = 5, absorbed = 0 },
    }
    lines = Text.describe(nudo, NAMES)
    t.eq(lines[2], "Nudo (El Forastero): su Lazo te quita el escudo (2) antes del impacto.")
    local salto = {
        { type = "fire", who = "player", slot = 1, bullet = "plata" },
        { type = "combo", who = "player", combo = "salto_plata", slot = 1, neighbor_slot = 2 },
        { type = "damage", target = "rival", source = "player", bullet = "plata", amount = 3, absorbed = 0 },
        { type = "spent", who = "player", slot = 1 },
        { type = "pointer_skip", who = "player", from = 2, to = 4 },
    }
    lines = Text.describe(salto, NAMES)
    t.eq(lines[2], "Salto de plata: el puntero salta a la recámara 4.")
    salto[5].to = 7
    t.eq(Text.describe(salto, NAMES)[2], "Salto de plata: el puntero salta los huecos y pasa del final.")
end

-- Spec 013 R3.9 (tarea 7): combos por arma en pantalla.
local function weapon_load_view(weapon, bullets, sel)
    local v = load_view(bullets, sel)
    v.weapon, v.slots = Weapons[weapon], Weapons[weapon].capacity
    return v
end

function S.test_lineas_de_las_variantes_por_arma()
    local width = LoadView.L.info.w - 16
    t.eq(Text.combo_line("mecha_corta", "gatling"), "Mecha corta: sin mecha; el Fuego quema 4 turnos.")
    t.eq(Text.combo_line("mecha_corta", "shotgun"), "Mecha corta: solo si salen en la descarga doble.")
    t.eq(Text.combo_line("mecha_corta", "carbine"), Text.combo_line("mecha_corta"))
    t.eq(Text.combo_line("salto_plata", "shotgun"), nil, "la Recortada quita el Salto de plata")
    t.eq(Text.combo_line("cuenta_atras", "carbine"), "Cuenta atrás: estalla al recargar.")
    t.eq(Text.combo_line("cuenta_atras"), nil, "solo con la Carabina")
    t.eq(Text.combo_line("cuenta_atras", "gatling"), nil)
    for _, line in ipairs({ Text.combo_line("mecha_corta", "gatling"), Text.combo_line("mecha_corta", "shotgun"),
        Text.combo_line("cuenta_atras", "carbine") }) do
        t.truthy(ulen(line) * DuelView.CHAR_W <= width, "cabe en una línea: " .. line)
    end
end

function S.test_la_descripcion_de_la_carga_dice_la_variante_del_arma()
    local fd = { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }
    local d = require("src.data.bullets").dinamita
    local info = weapon_load_view("gatling", fd, 2):info_texts()
    t.eq(info.combo, "Mecha corta: sin mecha; el Fuego quema 4 turnos.")
    t.eq(info.desc, Text.bullet_desc("dinamita"), "la Trilladora no acorta la mecha")
    info = weapon_load_view("shotgun", { "fuego", "dinamita" }, 2):info_texts()
    t.eq(info.combo, "Mecha corta: solo si salen en la descarga doble.")
    t.eq(#weapon_load_view("shotgun", { "plata", false }, 1):links(), 0, "sin Salto de plata en la Recortada")
    -- Carabina: la Dinamita de la última recámara cargada, marca sin pareja.
    local row = { "plomo", "plomo", "dinamita", false, false, false, false, false }
    local v = weapon_load_view("carbine", row, 3)
    local links = v:links()
    t.eq(#links, 1)
    t.eq(links[1].combo, "cuenta_atras"); t.eq(links[1].slot, 3); t.eq(links[1].neighbor, nil)
    info = v:info_texts()
    t.eq(info.combo, "Cuenta atrás: estalla al recargar.")
    t.eq(info.desc, "mecha: " .. d.fuse_damage .. " de daño en " .. d.fuse_turns .. " turnos", "la mecha no cambia")
    t.eq(weapon_load_view("carbine", { "dinamita", "plomo", false, false, false, false, false, false }, 1)
        :info_texts().combo, nil, "no es la última cargada")
    t.eq(weapon_load_view("revolver", { "plomo", "plomo", "plomo", "plomo", "plomo", "dinamita" }, 6)
        :info_texts().combo, nil, "con el revólver no hay Cuenta atrás")
    -- El duelo dibuja lo mismo.
    local f = { slots = row, spent = {} }
    t.eq(DuelView.drum_links(f, Weapons.carbine)[1].combo, "cuenta_atras")
    t.eq(#DuelView.drum_links(f, Weapons[Weapons.default]), 0)
end

function S.test_registro_de_las_variantes_por_arma()
    local trilla = {
        { type = "fire", who = "player", slot = 2, bullet = "dinamita" },
        { type = "combo", who = "player", combo = "mecha_corta", slot = 2, neighbor_slot = 1 },
        { type = "burn", target = "rival", turns = 3, amount = 1, source = "player", bullet = "fuego", combo = "mecha_corta" },
        { type = "fuse", target = "rival", source = "player", bullet = "dinamita", amount = 4, turns = 2 },
    }
    local lines = Text.describe(trilla, NAMES)
    t.eq(#lines, 2, table.concat(lines, " | "))
    t.eq(lines[1]:find("quema", 1, true), nil, "la quemadura del combo no va en la línea del disparo: " .. lines[1])
    t.eq(lines[2], "Mecha corta: esta arma dispara demasiado rápido para una mecha corta; el Fuego quema 3 turnos.")
    local cuenta = {
        { type = "fire", who = "rival", slot = 3, bullet = "dinamita" },
        { type = "combo", who = "rival", combo = "cuenta_atras", slot = 3 },
        { type = "fuse", target = "player", source = "rival", bullet = "dinamita", amount = 4, turns = 2 },
    }
    lines = Text.describe(cuenta, NAMES)
    t.eq(lines[2], "Cuenta atrás (El Forastero): estalla al recargar.")
    local burst = { { type = "damage", target = "rival", source = "player", amount = 4, absorbed = 0, cause = "fuse",
        combo = "cuenta_atras" } }
    t.eq(Text.describe(burst, NAMES)[1], "Cuenta atrás: tu Dinamita estalla al recargar, 4 de daño al Forastero.")
end

function S.test_texto_flotante_y_modelo_mostrado()
    local d = Duel.new({ name = "P", hp = 30, bullets = { "plomo" } }, { name = "R", hp = 30, bullets = { "plomo" } }, 1)
    local a = Anim.new()
    a:reset(d)
    a.shown.rival.shield = 3
    a:push({
        { type = "combo", who = "player", combo = "nudo", slot = 4, neighbor_slot = 3 },
        { type = "shield_break", who = "player", target = "rival", amount = 3 },
        { type = "pointer_skip", who = "player", from = 2, to = 4 },
    })
    a:update(1 / 60)
    local found = false
    for _, fl in ipairs(a.floaters) do
        if fl.side == "player" and fl.text == "Nudo" then found = true end
    end
    t.truthy(found, "nombre del combo sobre el tirador")
    for _ = 1, 120 do a:update(1 / 20) end
    t.eq(a:busy(), false)
    t.eq(a.shown.rival.shield, 0, "el Nudo deja el escudo mostrado a 0")
    t.eq(a.shown.player.pointer, 4, "el Salto mueve el puntero mostrado")
end

-- Vista del duelo con el tambor del jugador puesto a mano y la animación parada.
local function duel_view(pbullets, pointer, rbullets, rpointer)
    local run = Run.new("chico", 2)
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, run:close_and_spin(), 2)
    v:skip()
    local d = run.duel
    for i = 1, 6 do d.player.cylinder:set(i, pbullets[i]) end
    d.player.cylinder.pointer = pointer
    if rbullets then
        for i = 1, 6 do d.rival.cylinder:set(i, rbullets[i]) end
        d.rival.cylinder.pointer = rpointer
    end
    v.anim:reset(d)
    v.anim.shown.player.pointer = pointer
    v.anim.shown.rival.pointer = rpointer or 1
    return v, d
end

function S.test_etiqueta_en_ahora_luego_e_intencion()
    local pb = { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }
    local v = duel_view(pb, 2)
    local texts = DuelView.panel_texts(v)
    t.truthy(texts.now:find("(Mecha corta)", 1, true), "Ahora: " .. texts.now)
    t.truthy(texts.now:find("en 1 turno", 1, true), "la previsión ya cuenta la Mecha corta: " .. texts.now)
    v = duel_view(pb, 1)
    texts = DuelView.panel_texts(v)
    t.eq(texts.now:find("(", 1, true) and texts.now:find("Mecha", 1, true), nil, "el Fuego no lleva etiqueta: " .. texts.now)
    t.eq(texts.later, "Dinamita (Mecha corta)")
    local rb = { "fuego", "dinamita", "plomo", "plomo", "plomo", "plomo" }
    local d
    v, d = duel_view(pb, 3, rb, 2)
    if d:hides_intent() then return end
    texts = DuelView.panel_texts(v)
    t.truthy(texts.intent:find("(Mecha corta)", 1, true), "Intención: " .. texts.intent)
end

-- Dos tiempos (Spec 018 R2): nombre, línea de la carga, intención y registro.
function S.test_dos_tiempos_textos()
    t.eq(Text.combo_name("dos_tiempos"), "Dos tiempos")
    t.eq(Text.combo_tag("dos_tiempos"), "(Dos tiempos)")
    t.eq(Text.combo_line("dos_tiempos", "shotgun"), "Dos tiempos: dispara y recarga para +1 de escudo.")
    t.eq(Text.combo_line("dos_tiempos", "revolver"), nil, "solo con la Recortada")
    t.eq(Text.combo_line("dos_tiempos"), nil)
    local width = LoadView.L.info.w - 16
    t.truthy(ulen(Text.combo_line("dos_tiempos", "shotgun")) * DuelView.CHAR_W <= width, "cabe en una línea")
    local v = weapon_load_view("shotgun", { "plomo", "fogueo" }, 2)
    t.eq(#v:links(), 1); t.eq(v:links()[1].combo, "dos_tiempos"); t.eq(v:links()[1].slot, 2)
    t.eq(v:info_texts().desc, "6 de escudo solo, 1 en descarga doble")
    v.run.upgrades = { fogueo = 1 }
    t.eq(v:info_texts().desc, "7 de escudo solo, 2 en descarga doble")
    local chico = weapon_load_view("shotgun", { "fogueo", "plomo" }, 1)
    t.eq(chico:info_texts().desc, "12 de escudo solo, 2 en descarga doble")
    t.eq(v:info_texts().combo, "Dos tiempos: dispara y recarga para +1 de escudo.", "el cartel de la carga lo dice")
    t.eq(#weapon_load_view("shotgun", { "fogueo", "plomo" }, 1):links(), 0, "el Fogueo en el primer caño no es combo")
end

function S.test_dos_tiempos_registro()
    local mine = {
        { type = "fire", who = "player", slot = 2, bullet = "fogueo" },
        { type = "combo", who = "player", combo = "dos_tiempos", slot = 2 },
        { type = "shield", target = "player", amount = 6, source = "player", bullet = "fogueo" },
    }
    local lines = Text.describe(mine, NAMES)
    t.eq(lines[2], "Dos tiempos: al recargar ganas 1 de escudo.")
    local his = {
        { type = "fire", who = "rival", slot = 2, bullet = "fogueo" },
        { type = "combo", who = "rival", combo = "dos_tiempos", slot = 2 },
    }
    t.eq(Text.describe(his, NAMES)[2], "Dos tiempos (El Forastero): al recargar gana 1 de escudo.")
    local reload = {
        { type = "reload", who = "player", bullets = { "plomo", "fogueo" } },
        { type = "shield", target = "player", amount = 4, combo = "dos_tiempos", reload = true },
    }
    lines = Text.describe(reload, NAMES)
    t.eq(lines[#lines], "Dos tiempos: +4 de escudo al recargar.")
    reload[1].who = "rival"; reload[2].target = "rival"
    lines = Text.describe(reload, NAMES)
    t.eq(lines[#lines], "Dos tiempos (El Forastero): +4 de escudo al recargar.")
end
return S
