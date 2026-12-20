-- Spec 015, tarea 13 (R10): fondo de los combates. Cada rival tiene un fondo válido, los fondos
-- caben en su área y no se alejan del papel (la tinta se lee encima), el lienzo se crea una vez por
-- duelo y la animación se apaga con "Reducir destellos". Sin ventana: gráficos falsos.
local t = require("tests.t")
local Backdrop = require("src.ui.backdrop")
local Data = require("src.data.backdrops")
local Palette = require("src.data.palette")
local Rivals = require("src.data.rivals")
local Opponents = require("src.rules.opponents")
local DuelView = require("src.ui.duel_view")
local Run = require("src.rules.run")
local S = {}
local function is_theme(id)
    for _, k in ipairs(Data.list) do if k == id then return true end end
    return false
end
local function luma(c) return 0.2126 * c[1] + 0.7152 * c[2] + 0.0722 * c[3] end
-- Gráficos falsos: cuentan los lienzos creados y guardan los rectángulos que se pintan con cada color.
local function fake_gfx()
    local g = { canvases = 0, drawn = 0, rects = {}, stack = 0 }
    function g.newCanvas(w, h) g.canvases = g.canvases + 1; return { w = w, h = h } end
    function g.push(kind)
        t.eq(kind, "all", "push guarda también el lienzo")
        g.saved = g.saved or {}
        g.saved[#g.saved + 1] = { canvas = g.current }
        g.stack = g.stack + 1
    end
    function g.pop()
        g.current = table.remove(g.saved).canvas
        g.stack = g.stack - 1
    end
    function g.origin() end
    function g.setCanvas(c) g.current = c end
    function g.clear() end
    function g.setColor(r, gg, b, a) g.color = { r, gg, b, a } end
    function g.rectangle(mode, x, y, w, h) g.rects[#g.rects + 1] = { x = x, y = y, w = w, h = h, color = g.color, canvas = g.current } end
    function g.draw(c) g.drawn = g.drawn + 1; g.last_drawn = c end
    return g
end
-- Rivales y fondos ---------------------------------------------------------------------------------
function S.test_cada_rival_tiene_un_fondo_valido()
    local count = 0
    for id, r in pairs(Rivals) do
        if type(r) == "table" and r.bullets then
            local bid = Backdrop.id_for({ id = id, boss = r.boss })
            t.truthy(is_theme(bid), id .. ": fondo " .. tostring(bid))
            t.truthy(Backdrop.scene(bid, r.condition), id)
            count = count + 1
        end
    end
    t.truthy(count >= 13, "se recorren los rivales")
end
function S.test_tramos_y_jefes()
    local seen = {}
    for i, tier in ipairs(Rivals.tiers) do
        t.truthy(is_theme(tier.backdrop), "tramo " .. i)
        t.truthy(not seen[tier.backdrop], "cada tramo se ve distinto")
        seen[tier.backdrop] = true
        for _, rid in ipairs(tier.rivals) do
            t.eq(Backdrop.id_for({ id = rid, boss = false }), tier.backdrop, rid)
        end
    end
    t.truthy(is_theme(Rivals.bosses.backdrop) and not seen[Rivals.bosses.backdrop], "los jefes tienen el suyo")
    for _, bid in ipairs(Rivals.bosses.order) do t.eq(Backdrop.id_for({ id = bid, boss = true }), Rivals.bosses.backdrop, bid) end
    -- Sin rival conocido (foto de La Horca, nada) se usa el de por defecto; uno con jefe, el de jefes.
    t.eq(Backdrop.id_for({ id = "photo", boss = false }), Data.default)
    t.eq(Backdrop.id_for(nil), Data.default)
    t.eq(Backdrop.id_for({ id = "photo", boss = true }), Rivals.bosses.backdrop)
    -- Los rivales de cada duelo de la racha salen de los mismos datos.
    for n = 1, 15 do
        local o = Opponents.pick(n, nil, love.math.newRandomGenerator(n))
        t.truthy(is_theme(Backdrop.id_for(o)), "duelo " .. n)
    end
end
function S.test_la_escena_cabe_en_su_area_y_usa_la_paleta()
    local A = Data.area
    for _, id in ipairs(Data.list) do
        for _, cond in ipairs({ "none", "tormenta", "emboscada", "mediodia" }) do
            local scene = Backdrop.scene(id, cond ~= "none" and cond or nil)
            t.truthy(#scene.rects > 5, id)
            for i, r in ipairs(scene.rects) do
                local where = id .. " rect " .. i
                t.truthy(Palette.fondo[r.color], where .. " color " .. tostring(r.color))
                t.truthy(r.w > 0 and r.h > 0, where .. " vacío")
                t.truthy(r.x >= A.x and r.y >= A.y and r.x + r.w <= A.x + A.w and r.y + r.h <= A.y + A.h,
                    where .. " fuera del área")
                t.truthy(r.alpha > 0 and r.alpha <= 1, where .. " opacidad")
            end
            for _, m in ipairs(scene.motion) do
                t.truthy(Palette.fondo[m.color], id .. " color de nube")
                for _, tm in ipairs({ 0, 7, 100, 12345.5 }) do
                    for _, r in ipairs(Backdrop.motion_rects(m, tm)) do
                        t.truthy(r.x >= A.x and r.x + r.w <= A.x + A.w and r.y >= A.y and r.y + r.h <= A.y + A.h,
                            id .. " movimiento fuera del área en t=" .. tm)
                    end
                end
            end
        end
    end
end
-- Legibilidad (R10.3): contraste bajo con el papel; la franja y los velos, poco opacos.
function S.test_contraste_bajo_con_el_papel()
    local paper = luma(Palette.papel)
    for name, c in pairs(Palette.fondo) do
        if name ~= "franja" and not name:match("^velo_") then
            t.truthy(math.abs(luma(c) - paper) <= 0.45, name .. " se aleja demasiado del papel")
        end
    end
    t.truthy(Data.strip_alpha <= 0.3, "franja de los tambores")
    t.truthy(Palette.fondo[Data.strip_color], "color de la franja")
    for cond, v in pairs(Data.veils) do
        t.truthy(v.alpha <= 0.4, "velo " .. cond)
        t.truthy(Palette.fondo[v.color], "color del velo " .. cond)
    end
    -- El centro (el texto del turno y la ayuda) no lleva siluetas altas.
    for _, id in ipairs(Data.list) do
        for _, L in ipairs(Data[id].layers) do
            if L.shape == "casa" or L.shape == "mesa" or L.shape == "poste" then
                t.truthy(L.x + (L.w or 0) <= 226 or L.x >= 414, id .. " " .. L.shape .. " en el centro")
            end
        end
    end
end
function S.test_las_condiciones_tinen_el_fondo()
    local plain = Backdrop.scene("pueblo")
    local storm = Backdrop.scene("pueblo", "tormenta")
    t.eq(#storm.rects, #plain.rects + 1)
    t.eq(storm.rects[#storm.rects].color, Data.veils.tormenta.color)
    t.eq(#Backdrop.scene("pueblo", "no_existe").rects, #plain.rects, "condición sin velo: igual")
end
-- Lienzo una vez por duelo ---------------------------------------------------------------------------
function S.test_el_lienzo_se_crea_una_vez()
    local g = fake_gfx()
    local b = Backdrop.new({ id = "cobrador", boss = false }, nil)
    t.eq(g.canvases, 0, "crear el fondo no crea lienzo (no hace falta ventana)")
    for i = 1, 30 do
        b:update(1 / 60)
        b:draw(g, false)
    end
    t.eq(g.canvases, 1, "un solo lienzo en 30 fotogramas")
    t.eq(b.builds, 1)
    t.eq(g.drawn, 30, "cada fotograma copia el lienzo")
    t.eq(g.stack, 0, "push y pop equilibrados")
    t.eq(g.last_drawn, b.canvas)
    -- Los rectángulos de la escena se pintan en el lienzo propio, una sola vez.
    local in_canvas = 0
    for _, r in ipairs(g.rects) do if r.canvas == b.canvas then in_canvas = in_canvas + 1 end end
    t.eq(in_canvas, #b.scene.rects)
    -- Otro duelo, otro fondo y otro lienzo.
    local b2 = Backdrop.new({ id = "juez", boss = true }, "emboscada")
    b2:draw(g, false)
    t.eq(g.canvases, 2)
end
function S.test_la_pantalla_del_duelo_crea_un_fondo_por_duelo()
    local function open(seed)
        local run = Run.new("chico", seed)
        local events = run:close_and_spin()
        local v = setmetatable({}, { __index = DuelView })
        v:enter(run, events, seed)
        v:skip()
        return v, run
    end
    local v, run = open(3)
    t.truthy(v.backdrop, "el duelo tiene fondo")
    t.eq(v.backdrop.id, Backdrop.id_for(run.opponent))
    local first = v.backdrop
    v:update(0.5)
    t.eq(v.backdrop, first, "el mismo fondo durante el duelo")
    t.near(v.backdrop.t, 0.5, 1e-9, "el tiempo del fondo avanza con update")
    local v2 = open(3)
    t.truthy(v2.backdrop ~= first, "un duelo nuevo, un fondo nuevo")
end
-- Animación (R10.3) ---------------------------------------------------------------------------------
local function motion_snapshot(b, still)
    local g = fake_gfx()
    b:draw(g, still)
    local out = {}
    for _, r in ipairs(g.rects) do
        if r.canvas == nil then out[#out + 1] = r.x .. "," .. r.y .. "," .. r.w end
    end
    return table.concat(out, ";")
end
function S.test_la_animacion_se_apaga_con_reducir_destellos()
    for _, id in ipairs(Data.list) do
        local b = Backdrop.new({ id = Rivals.tiers[1].rivals[1], boss = id == "jefe" }, nil)
        b.t = 0
        local still0 = motion_snapshot(b, true)
        b.t = 400
        t.eq(motion_snapshot(b, true), still0, id .. ": quieto con Reducir destellos")
        t.truthy(motion_snapshot(b, false) ~= still0, id .. ": se mueve sin la opción")
        t.truthy(#Data[id].motion >= 1, id .. " tiene algo que mover")
    end
end
function S.test_el_movimiento_es_lento()
    for _, id in ipairs(Data.list) do
        for _, m in ipairs(Data[id].motion) do
            t.truthy(m.speed > 0 and m.speed <= 12, id .. ": velocidad lenta")
        end
    end
end
return S
