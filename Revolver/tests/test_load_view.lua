-- Pantalla de carga (Spec 002 R4): soltar en recámara, clic, teclado y cierre, con coordenadas
-- simuladas del lienzo. Sin ventana: no se dibuja ni suena nada.
local t = require("tests.t")
local Screens = require("src.ui.screens")
local LoadView = require("src.ui.load_view")
local DuelView = require("src.ui.duel_view")
local Run = require("src.rules.run")
local Rng = require("src.rules.rng")
local Canvas = require("src.ui.canvas")
local Characters = require("src.data.characters")

local S = {}

local function capture(f)
    local original = Screens.switch
    local last
    Screens.switch = function(screen, ...) last = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = original
    if not ok then error(err, 0) end
    return last
end

local function open(char, seed)
    local run = Run.new(char or "chico", seed or 1)
    local v = setmetatable({}, { __index = LoadView })
    v:enter(run, seed or 1)
    return v, run
end

local function center(r) return r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2) end

-- La carga inicial llena el tambor (Spec 003 R5): vacía la recámara 6 con un clic y olvida su sonido.
local function free6(v)
    local x, y = LoadView.chamber_center(6)
    v:pointer_down(x, y)
    v:pointer_up(x, y)
    assert(v.load:bullets()[6] == false, "recámara 6 vacía")
    v.sounds = {}
    return v
end

local function drag(v, p, slot)
    local x, y = center(LoadView.loop_rect(p))
    local tx, ty = LoadView.chamber_center(slot)
    v:pointer_down(x, y)
    v:pointer_move((x + tx) / 2, (y + ty) / 2)
    v:pointer_up(tx, ty)
end

local function sorted_ids(v, positions)
    local ids = {}
    for _, p in ipairs(positions) do ids[#ids + 1] = v.list[p] end
    table.sort(ids)
    return table.concat(ids, ",")
end

local function sorted(list)
    local c = { unpack(list) }
    table.sort(c)
    return table.concat(c, ",")
end

-- Lo que la pantalla enseña fuera del tambor es lo mismo que dicen las reglas.
local function consistent(v)
    local b = v.load:bullets()
    for slot = 1, 6 do
        local p = v.from[slot]
        if b[slot] then
            if not p or v.list[p] ~= b[slot] then return false, "recámara " .. slot end
        elseif p then
            return false, "recámara " .. slot .. " vacía con hueco"
        end
    end
    if sorted_ids(v, v:out_positions()) ~= sorted(v.load:left_out()) then return false, "fuera del tambor" end
    return v.load:is_valid(), "carga válida"
end

function S.test_empieza_con_la_carga_previa_y_una_bala_fuera()
    local v = open("chico")
    t.eq(table.concat(v.load:bullets(), ","), table.concat(Characters.chico.bullets, ","))
    t.eq(#v:out_positions(), 1, "7 balas, 6 cargadas")
    t.truthy(consistent(v))
end

function S.test_geometria_recamaras_y_cartuchera_dentro_del_lienzo_y_sin_solaparse()
    for i = 1, 6 do
        local x, y = LoadView.chamber_center(i)
        t.truthy(x > 0 and x < Canvas.W and y > 0 and y < Canvas.H, "recámara " .. i .. " en el lienzo")
        t.eq(LoadView.slot_at(x, y), i, "el centro acierta en su recámara")
    end
    for p = 1, 10 do
        local r = LoadView.loop_rect(p)
        t.truthy(r.x + r.w < Canvas.W, "hueco " .. p .. " en el lienzo")
        t.eq(LoadView.slot_at(center(r)), nil, "la cartuchera no pisa el tambor")
    end
    t.eq(LoadView.slot_at(5, 5), nil)
end

function S.test_arrastrar_a_recamara_vacia_la_carga()
    local v = free6(open("chico"))
    local p = v:out_positions()[1]
    local id = v.list[p]
    drag(v, p, 6)
    t.eq(v.load:bullets()[6], id)
    t.eq(v.from[6], p)
    t.eq(v.sounds[#v.sounds], "load", "suena la carga")
    t.truthy(v.fx[6], "animación de entrada")
    t.eq(v.drag, nil)
    t.truthy(consistent(v))
end

function S.test_arrastrar_a_recamara_cargada_sustituye_y_la_anterior_vuelve()
    local v = open("chico")
    local old = v.load:bullets()[4]
    local p = v:out_positions()[1]
    drag(v, p, 4)
    t.eq(v.load:bullets()[4], v.list[p])
    local back = false
    for _, q in ipairs(v:out_positions()) do if v.list[q] == old then back = true end end
    t.truthy(back, "la bala sustituida queda fuera del tambor")
    t.truthy(consistent(v))
end

function S.test_soltar_fuera_no_cambia_nada()
    local v = free6(open("chico"))
    local before = table.concat({ unpack(v.load:bullets()) }, ",", 1, 5)
    local x, y = center(LoadView.loop_rect(v:out_positions()[1]))
    v:pointer_down(x, y)
    v:pointer_move(x, y + 100)
    v:pointer_up(x, y + 100)
    t.eq(table.concat({ unpack(v.load:bullets()) }, ",", 1, 5), before)
    t.eq(v.load:bullets()[6], false)
    t.eq(#v.sounds, 0)
end

function S.test_clic_en_bala_va_a_la_primera_libre_y_con_tambor_lleno_avisa()
    local v = free6(open("chico"))
    local outs = v:out_positions()
    local x, y = center(LoadView.loop_rect(outs[1]))
    v:pointer_down(x, y)
    v:pointer_up(x, y)
    t.eq(v.load:bullets()[6], v.list[outs[1]], "primera libre: la 6")
    x, y = center(LoadView.loop_rect(outs[2]))
    v:pointer_down(x, y)
    v:pointer_up(x, y)
    t.eq(#v:out_positions(), 1, "tambor lleno: no entra")
    t.truthy(v.msg, "aviso")
    t.truthy(consistent(v))
end

function S.test_clic_en_recamara_cargada_la_devuelve()
    local v = open("chico")
    local x, y = LoadView.chamber_center(2)
    v:pointer_down(x, y)
    v:pointer_up(x, y)
    t.eq(v.load:bullets()[2], false)
    t.eq(#v:out_positions(), 2)
    t.truthy(consistent(v))
    -- clic en un cartucho que está en el tambor: no hace nada
    local inside = nil
    for p in pairs(v:in_drum()) do inside = p end
    local cx, cy = center(LoadView.loop_rect(inside))
    v:pointer_down(cx, cy)
    v:pointer_up(cx, cy)
    t.eq(#v:out_positions(), 2, "no cambia")
end

function S.test_con_coordenadas_de_ventana_a_escala_2()
    local v = open("chico")
    local p = v:out_positions()[1]
    local x, y = center(LoadView.loop_rect(p))
    local tx, ty = LoadView.chamber_center(6)
    v:mousepressed(x * 2 + 1, y * 2 + 1, 1)
    v:mousemoved(tx * 2, ty * 2)
    v:mousereleased(tx * 2, ty * 2, 1)
    t.eq(v.load:bullets()[6], v.list[p])
end

function S.test_teclado_elige_bala_y_recamara_y_retroceso_vacia()
    local v = open("chico")
    local p = v:out_positions()[1]
    v:keypressed(tostring(p % 10))
    t.eq(v.pick, p)
    v:keypressed("6")
    t.eq(v.pick, nil)
    t.eq(v.load:bullets()[6], v.list[p])
    t.eq(v.sel, 6)
    v:keypressed("backspace")
    t.eq(v.load:bullets()[6], false, "Retroceso vacía la recámara seleccionada")
    -- elegir una bala que ya está en el tambor no hace nada
    local inside = v.from[1]
    v:keypressed(tostring(inside))
    t.eq(v.pick, nil)
    -- Retroceso con bala elegida la cancela sin vaciar
    v:keypressed(tostring(p % 10))
    v:keypressed("backspace")
    t.eq(v.pick, nil)
    t.eq(v.load:bullets()[1], Characters.chico.bullets[1])
    -- flechas mueven la recámara seleccionada
    v.sel = 1
    v:keypressed("left")
    t.eq(v.sel, 6)
    v:keypressed("right")
    t.eq(v.sel, 1)
end

function S.test_espacio_cierra_y_empieza_el_duelo_con_la_carga()
    local v, run = open("chico", 3)
    local p = v:out_positions()[1]
    drag(v, p, 6)
    local load = { unpack(v.load:bullets()) }
    local go = capture(function() v:keypressed("space") end)
    t.eq(go.screen, DuelView)
    t.eq(go.args[1], run)
    t.truthy(#go.args[2] > 0, "eventos del giro inicial")
    t.eq(run.phase, "duel")
    t.eq(table.concat(run.bullets, ",", 1, 6), table.concat(load, ",", 1, 6))
end

function S.test_boton_cerrar_con_raton()
    local v, run = open("tahur", 2)
    local B = LoadView.L.button
    local go = capture(function() v:pointer_down(B.x + 5, B.y + 5) end)
    t.eq(go.screen, DuelView)
    t.eq(run.phase, "duel")
end

function S.test_animacion_termina()
    local v = open("chico")
    drag(v, v:out_positions()[1], 6)
    for _ = 1, 30 do v:update(1 / 60) end
    t.eq(v.fx[6], nil)
end

-- Propiedad: con cualquier secuencia de pulsaciones, arrastres y teclas la carga sigue válida y
-- lo que se ve fuera del tambor coincide con left_out().
function S.test_propiedad_entrada_al_azar_mantiene_la_carga_coherente()
    for seed = 1, 60 do
        local rng = Rng.new(seed)
        local v = open(seed % 2 == 0 and "chico" or "tahur", seed)
        local keys = { "1", "2", "3", "4", "5", "6", "7", "0", "backspace", "left", "right" }
        for _ = 1, 40 do
            local k = rng:random(4)
            if k == 1 then
                drag(v, rng:random(#v.list), rng:random(6))
            elseif k == 2 then
                local x, y = LoadView.chamber_center(rng:random(6))
                v:pointer_down(x, y)
                v:pointer_up(x, y)
            elseif k == 3 then
                local x, y = center(LoadView.loop_rect(rng:random(#v.list)))
                v:pointer_down(x, y)
                v:pointer_up(x, y)
            else
                v:keypressed(keys[rng:random(#keys)])
            end
            local ok, why = consistent(v)
            if not ok then t.truthy(false, "semilla " .. seed .. ": " .. why) end
        end
    end
end

-- Recarga (Spec 003 R10.5, R10.6) ---------------------------------------------------------------

-- Duelo en el turno del jugador; prep(run) prepara el estado; pulsa R y abre la pantalla que la
-- vista del duelo apila. Devuelve la vista del duelo, la de recarga, la partida y la pantalla.
local function open_reload(char, seed, prep)
    local run = Run.new(char, seed)
    local dv = setmetatable({}, { __index = DuelView })
    dv:enter(run, run:close_and_spin(), seed)
    dv:skip()
    if run.duel:can_choose_spin() then dv:choose(1); dv:skip() end -- giro inicial de El Tahúr
    if prep then prep(run) end
    local original, pushed = Screens.push, nil
    Screens.push = function(screen, ...) pushed = { screen = screen, args = { ... } } end
    local ok, err = pcall(dv.keypressed, dv, "r")
    Screens.push = original
    if not ok then error(err, 0) end
    assert(pushed, "R abre una pantalla")
    local lv = setmetatable({}, { __index = pushed.screen })
    lv:enter(unpack(pushed.args))
    return dv, lv, run, pushed.screen
end

-- Pulsa una tecla en la recarga; devuelve si la pantalla se quitó de la pila.
local function press(lv, key)
    local original, popped = Screens.pop, false
    Screens.pop = function() popped = true end
    local ok, err = pcall(lv.keypressed, lv, key)
    Screens.pop = original
    if not ok then error(err, 0) end
    return popped
end

local function spend_all(run)
    local cyl = run.duel.player.cylinder
    for i = 1, cyl:size() do cyl:spend(i) end
end

function S.test_recarga_abre_la_carga_con_la_ultima_cerrada()
    local before
    local _, lv, run, screen = open_reload("chico", 3, function(r)
        spend_all(r)
        before = { unpack(r.duel.player.last_load) }
    end)
    t.eq(screen, LoadView, "la R abre la pantalla de carga")
    t.truthy(lv.reload, "modo recarga")
    t.eq(run.duel.phase, "reload")
    t.eq(table.concat(lv.load:bullets(), ","), table.concat(before, ","), "propuesta = última carga cerrada")
    t.eq(#lv.list, run.bandolier:size(), "toda la cartuchera disponible, también las gastadas")
    t.eq(#lv:out_positions(), run.bandolier:size() - 6, "fuera del tambor solo la reserva")
end

-- Spec 012 R4.1: G cierra sin girar; sin giros avisa y no cierra.
function S.test_g_cierra_sin_girar()
    local _, lv, run = open_reload("chico", 3)
    t.truthy(lv:shows_hold())
    t.truthy(press(lv, "g"), "G cierra la recarga")
    t.eq(run.duel.player.cylinder.pointer, 1)
    t.eq(run.duel.spins_left, 1)
end

function S.test_g_sin_giros_avisa_y_no_cierra()
    local _, lv, run = open_reload("chico", 3, function(r) r.duel.spins_left = 0 end)
    t.truthy(not press(lv, "g"), "no cierra")
    t.eq(run.duel.phase, "reload")
    t.eq(lv.msg, "No puedes cerrar sin girar: no te quedan giros.")
end

function S.test_espacio_cierra_y_gira_sin_cambiar_nada()
    local dv, lv, run = open_reload("chico", 3)
    local load = table.concat(run.duel.player.last_load, ",")
    local log = #dv.log
    t.truthy(press(lv, "space"), "Espacio cierra la recarga")
    t.eq(table.concat(run.duel.player.last_load, ","), load, "misma carga")
    t.truthy(dv:busy(), "la vista del duelo anima la recarga y el giro")
    t.eq(dv.anim.queue[1].ev.type, "reload", "primero la recarga")
    t.eq(dv.anim.queue[2].ev.type, "spin", "después el giro")
    t.truthy(dv.anim.queue[2].ev.reload, "giro tras recargar")
    dv:skip()
    t.truthy(#dv.log > log, "el registro sigue y añade la recarga")
    t.truthy(run.duel.phase == "player" or run.duel.phase == "over", "jugó el rival")
end

function S.test_recarga_sin_balas_rechazada()
    local _, lv, run = open_reload("chico", 3)
    for slot = 1, 6 do lv:take(slot) end
    t.eq(press(lv, "space"), false, "no se cierra")
    t.eq(run.duel.phase, "reload", "sin cambios")
    t.truthy(lv.msg and lv.msg:find("al menos una bala", 1, true), tostring(lv.msg))
end

function S.test_cada_bala_entra_con_sonido_de_carga()
    local _, lv = open_reload("chico", 3)
    lv:take(2)
    lv.sounds = {}
    t.truthy(lv:quick_put(lv:out_positions()[1]), "la bala entra")
    t.eq(table.concat(lv.sounds, ","), "load")
end

function S.test_viuda_obligatoria_sigue_su_turno()
    local dv, lv, run = open_reload("viuda", 3, spend_all)
    t.truthy(lv:reload_note():find("sigue tu turno", 1, true), lv:reload_note())
    t.truthy(press(lv, "space"))
    t.eq(run.duel.phase, "player", "La Viuda sigue su turno")
    dv:skip()
    t.truthy(run.duel:can_fire(), "puede disparar")
end

function S.test_tahur_elige_el_giro_tras_recargar()
    local dv, lv, run = open_reload("tahur", 3)
    t.truthy(press(lv, "space"))
    t.eq(run.duel.phase, "choose")
    dv:skip()
    t.eq(#dv:buttons(), 2, "dos opciones de giro")
end

function S.test_panel_del_rival()
    local _, lv = open_reload("chico", 3, function(r)
        r.duel.rival.shield = 2
        r.duel.rival.fuses = { { damage = 3, turns = 1 } }
    end)
    t.truthy(lv:reload_note():find("pierdes el turno", 1, true), lv:reload_note())
    local lines = lv:rival_lines()
    t.truthy(lines[1]:find("Escudo 2", 1, true), lines[1])
    t.truthy(lines[1]:find("su Dinamita: 3 a ti en 1 turno", 1, true), lines[1])
    t.truthy(lines[2]:find("^Intención: "), lines[2])
    local R = LoadView.L.rival
    t.truthy(R.x >= 0 and R.y >= 0 and R.x + R.w <= Canvas.W and R.y + R.h <= LoadView.L.button.y,
        "panel dentro del lienzo y sobre el botón")
end

-- Spec 005 (bonos visibles): el panel y las marcas del tambor salen de Preview.plan.

local function hover(v, slot)
    local x, y = LoadView.chamber_center(slot)
    v:pointer_move(x, y)
    return v:info_texts()
end

local function has(s, sub) return s ~= nil and s:find(sub, 1, true) ~= nil end

-- Carga inicial de El Chico: Plomo, Fogueo, Plomo, Rebote, Plomo, Plomo.
function S.test_bonos_recamara_tras_rebote_da_mas_2_y_nombra_el_rebote()
    local v = open("chico")
    local info = hover(v, 5)
    t.eq(info.id, "plomo")
    t.truthy(has(info.desc, "+2") and has(info.desc, "recámara 4"), info.desc)
    local tags = v:drum_tags()
    t.eq(tags[5], "+2")
    -- la x2 de la recámara 1 ya se dibuja aparte: no se repite
    t.eq(tags[1], nil)
    for _, i in ipairs({ 2, 3, 4, 6 }) do t.eq(tags[i], nil, "recámara " .. i) end
end

function S.test_bonos_rebote_nombra_su_receptora()
    local v = open("chico")
    local info = hover(v, 4)
    t.eq(info.id, "rebote")
    t.truthy(has(info.desc, "da +2 a Plomo (recámara 5)"), info.desc)
    -- con el teclado (sin ratón), la recámara seleccionada da el mismo texto
    local k = open("chico")
    k:keypressed("right"); k:keypressed("right"); k:keypressed("right")
    t.eq(k.sel, 4)
    t.eq(k:info_texts().desc, info.desc)
    -- la bala de la cartuchera que ya está cargada también
    local p
    for q, id in ipairs(k.list) do if id == "rebote" then p = q end end
    local r = open("chico")
    local x, y = center(LoadView.loop_rect(p))
    r:pointer_move(x, y)
    t.eq(r:info_texts().desc, info.desc)
end

function S.test_bonos_cambiar_el_orden_mueve_la_marca()
    local v = open("chico")
    v:take(4)
    t.eq(v:drum_tags()[5], nil, "sin Rebote no hay marca")
    local p
    for _, q in ipairs(v:out_positions()) do if v.list[q] == "rebote" then p = q end end
    t.truthy(p, "el Rebote está fuera")
    t.truthy(v:put(2, p), "Rebote en la 2 (sustituye al Fogueo)")
    local tags = v:drum_tags()
    t.eq(tags[3], "+2")
    t.eq(tags[5], nil)
    t.truthy(has(hover(v, 2).desc, "Plomo (recámara 3)"), hover(v, 2).desc)
end

function S.test_bonos_recarga_avisa_del_rebote_pendiente()
    local _, lv = open_reload("chico", 3, function(r) r.duel.player.next_bonus = 2 end)
    local info = lv:info_texts()
    t.truthy(has(info.note, "+2"), tostring(info.note))
    local _, quiet = open_reload("chico", 3)
    t.eq(quiet:info_texts().note, nil)
    t.eq(quiet:rebote_note(), nil)
end

-- En el juego la pantalla es el propio módulo (Screens.push(LoadView)): enter no puede pisar sus
-- funciones, o la segunda carga de la partida falla ("attempt to call field 'geo'").
function S.test_entrar_dos_veces_con_el_modulo_como_pantalla()
    local before = {}
    for k, v in pairs(LoadView) do before[k] = v end
    local ok, err = pcall(function()
        for _ = 1, 2 do LoadView:enter(Run.new("chico", 1), 1) end
    end)
    local clobbered = {}
    for k, v in pairs(before) do
        if type(v) == "function" and LoadView[k] ~= v then clobbered[#clobbered + 1] = k end
    end
    for k in pairs(LoadView) do if before[k] == nil then LoadView[k] = nil end end
    for k, v in pairs(before) do LoadView[k] = v end
    t.truthy(ok, tostring(err))
    t.eq(table.concat(clobbered, ","), "", "funciones pisadas por enter")
end
-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
-- Spec 016 tarea 11: el +3 del Saloon sigue a la copia marcada de la cartuchera al moverla en la carga.
function S.test_el_saloon_marca_la_copia_en_la_carga()
    local run = Run.new("chico", 1)
    local list = run.bandolier:list()
    local plomos = {}
    for p, id in ipairs(list) do if id == "plomo" then plomos[#plomos + 1] = p end end
    assert(#plomos >= 2, "hacen falta dos Plomo")
    local pos = plomos[2]
    run.bandolier:set_mark(pos)
    run.bonus_next_duel = { bullet_id = "plomo", amount = 3, copy = true }
    local v = setmetatable({}, { __index = LoadView })
    v:enter(run, 1)
    t.eq(v:mark_pos(), pos)
    -- la carga inicial pone la copia marcada en la primera recámara con Plomo
    local first
    for s, id in ipairs(v.load:bullets()) do if id == "plomo" then first = s; break end end
    t.eq(v.from[first], pos, "la copia marcada ocupa esa recámara")
    t.eq(v:drum_tags()[first], "+3")
    -- se la saca y entra la otra copia: el +3 desaparece del tambor
    v:take(first)
    t.eq(v.load:marked_slot(), false)
    v:put(first, plomos[1] == pos and plomos[2] or plomos[1])
    t.truthy(not v:drum_tags()[first], "la otra copia no lleva el +3")
    -- la copia marcada entra en otra recámara: el +3 va con ella
    v:take(first)
    local other = v:first_free()
    v:put(other, pos)
    t.eq(v:drum_tags()[other], "+3", "el +3 sigue a la copia")
    t.eq(v.load:marked_slot(), other)
end
return S
