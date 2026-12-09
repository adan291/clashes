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
    t.eq(table.concat(v.load:bullets(), ",", 1, 5), table.concat(Characters.chico.bullets, ",", 1, 5))
    t.eq(#v:out_positions(), 2, "7 balas, 5 cargadas")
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
    local v = open("chico")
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
    local v = open("chico")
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
    local v = open("chico")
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
    t.eq(#v:out_positions(), 3)
    t.truthy(consistent(v))
    -- clic en un cartucho que está en el tambor: no hace nada
    local inside = nil
    for p in pairs(v:in_drum()) do inside = p end
    local cx, cy = center(LoadView.loop_rect(inside))
    v:pointer_down(cx, cy)
    v:pointer_up(cx, cy)
    t.eq(#v:out_positions(), 3)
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

return S
