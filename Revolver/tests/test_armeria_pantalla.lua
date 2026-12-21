-- Pantalla de la Armería y su entrada en la calle (Spec 017 R1, R3 y R5). Sin ventana: las fichas se
-- arman en M.sheet sin dibujar; el dibujo se comprueba con las capturas de la tarea.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local View = require("src.ui.armeria_view")
local Street = require("src.ui.street_view")
local Text = require("src.ui.text")
local Armeria = require("src.rules.armeria")
local Weapons = require("src.data.weapons")
local Bullets = require("src.data.bullets")

local S = {}

local function open(opts)
    local v = setmetatable({}, { __index = View })
    v:enter(7, opts)
    return v
end

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

local function seen_with(ids)
    local seen = Armeria.start(Armeria.empty())
    for _, id in ipairs(ids) do
        for _, kind in ipairs(Armeria.KINDS) do seen[kind][id] = true end
    end
    return Armeria.derive(seen)
end

local function joined(card)
    return card.title .. "|" .. (card.sub or "") .. "|" .. table.concat(card.lines, "|")
end

function S.test_las_pestanas_salen_de_los_datos_y_dicen_cuantas_llevan()
    local v = open()
    local n, total = Armeria.count(v.seen, "bullet")
    t.eq(total, 15); t.eq(n, 2)
    t.eq(Text.armeria_tab("bullet", n, total), "Balas: 2 de 15")
    local w, wt = Armeria.count(v.seen, "weapon")
    t.eq(Text.armeria_tab("weapon", w, wt), "Armas: 1 de " .. #Weapons.order)
    local c, ct = Armeria.count(v.seen, "combo")
    t.eq(ct, 6); t.eq(c, 0)
    t.eq(#v.list, 15, "la pestaña de balas lista todas las balas de los datos")
end

function S.test_una_entrada_tapada_no_deja_ver_nada_en_ninguna_linea()
    local seen = Armeria.start(Armeria.empty())
    for _, kind in ipairs(Armeria.KINDS) do
        for _, id in ipairs(Armeria.entries(kind)) do
            if not seen[kind][id] then
                local card = View.sheet(kind, id, seen, {})
                t.eq(card.masked, true, id)
                t.eq(card.title, "???", id)
                t.eq(#card.lines, 1, id)
                t.eq(card.lines[1], Text.ARMERIA_HINTS[kind], id)
                local text = joined(card)
                local forbidden = {}
                if kind == "bullet" then
                    forbidden = { Text.bullet_name(id), Text.bullet_desc(id) }
                    if Text.bullet_rarity(id) then forbidden[#forbidden + 1] = Text.rarity_name(Text.bullet_rarity(id)) end
                elseif kind == "weapon" then
                    forbidden = { Weapons[id].name, Weapons[id].pro }
                else
                    forbidden = { Text.armeria_combo_name(id) }
                end
                for _, word in ipairs(forbidden) do
                    t.eq(text:find(word, 1, true), nil, id .. " no enseña " .. word)
                end
            end
        end
    end
end

function S.test_una_bala_vista_lleva_nombre_rareza_y_descripcion()
    local card = View.sheet("bullet", "plata", seen_with({ "plata" }), {})
    t.eq(card.masked, false)
    t.eq(card.title, "Plata"); t.eq(card.sub, "Poco común")
    t.eq(card.lines[1], Text.bullet_desc("plata") .. ".")
end

function S.test_el_combo_visto_tapa_la_linea_de_un_arma_no_vista()
    local seen = seen_with({ "mecha_corta", "dinamita", "fuego" })
    local card = View.sheet("combo", "mecha_corta", seen, {})
    local text = joined(card)
    t.truthy(text:find("Con un arma que no has visto", 1, true), text)
    t.eq(text:find("Trilladora", 1, true), nil, "no nombra el arma")
    t.eq(text:find("Recortada", 1, true), nil, "no nombra el arma")
    t.eq(text:find("quema", 1, true), nil, "no dice el efecto")
    -- con las dos armas vistas sí dice qué cambia
    local both = View.sheet("combo", "mecha_corta", seen_with({ "mecha_corta", "gatling", "shotgun" }), {})
    local full = joined(both)
    t.truthy(full:find("la Trilladora: ", 1, true) and full:find("quema 4 turnos", 1, true), full)
    t.truthy(full:find("la Recortada: ", 1, true), full)
end

function S.test_el_combo_con_una_bala_no_vista_la_dibuja_tapada()
    local card = View.sheet("combo", "mecha_corta", seen_with({ "mecha_corta", "dinamita" }), {})
    t.eq(card.bullets[1].seen, true); t.eq(card.bullets[2].seen, false)
    t.eq(card.bullets[2].id, "fuego", "el id sirve para dibujar la silueta, no se escribe")
    t.eq(joined(card):find("Fuego", 1, true), nil)
end

function S.test_el_combo_propio_nombra_su_arma_solo_si_la_has_visto()
    local no = joined(View.sheet("combo", "cuenta_atras", seen_with({ "cuenta_atras" }), {}))
    t.truthy(no:find(Text.ARMERIA_ONLY_UNSEEN_WEAPON, 1, true), no)
    t.eq(no:find("Carabina", 1, true), nil)
    local yes = joined(View.sheet("combo", "cuenta_atras", seen_with({ "cuenta_atras", "carbine" }), {}))
    t.truthy(yes:find("Solo sale con la Carabina", 1, true), yes)
end

function S.test_la_bala_de_arma_con_el_arma_no_vista_no_nombra_el_arma()
    local text = joined(View.sheet("bullet", "cierre", seen_with({ "cierre" }), {}))
    t.truthy(text:find("Solo sale con un arma que no has visto", 1, true), text)
    t.eq(text:find("Carabina", 1, true), nil)
    local yes = joined(View.sheet("bullet", "cierre", seen_with({ "cierre", "carbine" }), {}))
    t.truthy(yes:find("Solo sale con la Carabina", 1, true), yes)
end

function S.test_la_lista_de_combos_de_una_bala_cuenta_los_no_descubiertos()
    local a = joined(View.sheet("bullet", "plata", seen_with({ "plata" }), {}))
    t.truthy(a:find("2 combos sin descubrir", 1, true), a)
    t.eq(a:find("Salto de plata", 1, true), nil)
    local b = joined(View.sheet("bullet", "plata", seen_with({ "plata", "salto_plata" }), {}))
    t.truthy(b:find("Salto de plata; 1 combo sin descubrir", 1, true), b)
end

function S.test_la_cuenta_larga_sale_al_ver_cierre_y_plata()
    local seen = seen_with({ "cierre", "plata" })
    local card = View.sheet("combo", "cuenta_larga", seen, {})
    t.eq(card.masked, false)
    t.eq(card.title, "Cuenta larga")
    t.eq(card.bullets[1].id, "cierre"); t.eq(card.bullets[2].id, "plata")
end

function S.test_la_ficha_de_un_arma_dice_lo_que_cambia_y_si_esta_bloqueada()
    local seen = seen_with({ "gatling", "metralla", "mecha_corta" })
    local card = View.sheet("weapon", "gatling", seen, { chico = 2 })
    local text = joined(card)
    t.truthy(text:find("9 recámaras, 3 balas por disparo", 1, true), text)
    t.truthy(text:find("Bloqueada: llega a una racha de 9", 1, true), text)
    t.truthy(text:find("Su bala: Metralla", 1, true), text)
    t.truthy(text:find("Mecha corta", 1, true), text)
    local open_card = joined(View.sheet("weapon", "gatling", seen, { chico = 9 }))
    t.eq(open_card:find("Bloqueada", 1, true), nil)
    local hidden = joined(View.sheet("weapon", "gatling", seen_with({ "gatling" }), { chico = 9 }))
    t.truthy(hidden:find("Su bala: sin descubrir", 1, true), hidden)
end

function S.test_cada_bala_vista_tiene_ficha_con_sprite()
    local Sprites = require("src.ui.sprites")
    for _, id in ipairs(Armeria.entries("bullet")) do
        t.truthy(Bullets[id], id)
        t.truthy(Sprites.BULLETS and (function()
            for _, b in ipairs(Sprites.BULLETS) do if b == id then return true end end
        end)(), "cartucho de " .. id)
        local card = View.sheet("bullet", id, seen_with({ id }), {})
        t.eq(card.title, Text.bullet_name(id))
    end
end

function S.test_teclas_de_pestana_y_marca()
    local v = open()
    t.eq(v.tab, 1)
    v:keypressed("2"); t.eq(v.tab, 2); t.eq(#v.list, #Weapons.order)
    v:keypressed("3"); t.eq(v.tab, 3); t.eq(#v.list, 6)
    v:keypressed("q"); t.eq(v.tab, 2)
    v:keypressed("e"); t.eq(v.tab, 3)
    v:keypressed("e"); t.eq(v.tab, 3, "no pasa del final")
    v:keypressed("1"); t.eq(v.tab, 1); t.eq(v.sel, 1)
    v:keypressed("right"); t.eq(v.sel, 2)
    v:keypressed("down"); t.eq(v.sel, 7)
    v:keypressed("left"); t.eq(v.sel, 6, "salta de fila con la flecha")
    v:keypressed("left"); t.eq(v.sel, 6)
    v:keypressed("up"); t.eq(v.sel, 1)
    v:keypressed("up"); t.eq(v.sel, 1)
    v:keypressed("2"); v:keypressed("down"); t.eq(v.sel, 3)
    v:keypressed("down"); t.eq(v.sel, 3, "no se sale de la rejilla")
end

function S.test_la_marca_sigue_el_raton_y_el_clic_abre_la_pestana()
    local v = open()
    local r = View.cell_rect("bullet", 4)
    v:mousemoved((r.x + 3) * 2, (r.y + 3) * 2)
    t.eq(v.sel, 4)
    local tab = View.tab_rect(3)
    v:mousepressed((tab.x + 3) * 2, (tab.y + 3) * 2, 1)
    t.eq(v.tab, 3)
end

function S.test_retroceso_y_esc_vuelven_a_la_calle()
    local v = open()
    local last = capture(function() v:keypressed("backspace") end)
    t.eq(last.screen, Street)
    t.eq(last.args[1], 7, "lleva la semilla")
    -- Esc: Screens.escape llama a `back` de una pantalla sin `escape` propio (src/ui/screens.lua)
    t.eq(v.escape, nil, "Esc usa back")
    t.eq(type(v.back), "function")
end

function S.test_solo_capturas_marca_ids_en_memoria_sin_guardar()
    local v = open({ seen_ids = { "plata", "carbine", "mecha_corta" } })
    t.eq(v.seen.bullet.plata, true); t.eq(v.seen.weapon.carbine, true); t.eq(v.seen.combo.mecha_corta, true)
    t.eq(require("src.save").load_progress().seen.bullet.plata, nil)
end

-- Calle: el letrero ---------------------------------------------------------------------------

function S.test_el_letrero_tiene_cinco_entradas_dentro_y_sin_pisar_las_fachadas()
    t.eq(#Street.MENU, 5)
    local sign = Street.SIGN
    for i = 1, #Street.MENU do
        local r = Street.menu_rect(i)
        t.truthy(r.x >= sign.x and r.x + r.w <= sign.x + sign.w, "entrada " .. i .. " dentro en x")
        t.truthy(r.y >= sign.y and r.y + r.h <= sign.y + sign.h, "entrada " .. i .. " dentro en y")
    end
    t.truthy(sign.y + sign.h <= Street.TOP, "el letrero acaba sobre la zona de clic de las fachadas")
    local ids = {}
    for _, m in ipairs(Street.MENU) do ids[#ids + 1] = m.id end
    t.eq(table.concat(ids, ","), "options,looks,armeria,credits,quit", "Armería entre Aspectos y Créditos")
end

function S.test_la_tecla_r_y_el_clic_abren_la_armeria()
    local v = setmetatable({}, { __index = Street })
    v:enter(7)
    local last = capture(function() v:keypressed("r") end)
    t.eq(last.screen, View)
    t.eq(last.args[1], 7)
    local r = Street.menu_rect(3)
    last = capture(function() v:mousepressed((r.x + 2) * 2, (r.y + 2) * 2, 1) end)
    t.eq(last.screen, View, "clic en la entrada")
end

return S
