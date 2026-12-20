-- Spec 014 R4.7 (tarea 11): rareza de cada bala en la recompensa, el vendedor y la diligencia.
-- Cada rareza tiene color y texto, y los textos caben en la tarjeta (sin ventana: se mide con el
-- ancho de carácter de Monogram, como las demás pruebas de pantalla).
local t = require("tests.t")
local Text = require("src.ui.text")
local Style = require("src.ui.style")
local Reward = require("src.ui.reward")
local Sprites = require("src.ui.sprites")
local EventView = require("src.ui.event_view")
local DuelView = require("src.ui.duel_view")
local Palette = require("src.data.palette")
local Rarities = require("src.data.rarities")
local BulletData = require("src.data.bullets")
local S = {}

local LINE = 12 -- Style.LINE: separación entre líneas de la descripción
local FONT_H = 16 -- alto de la fuente Monogram: la última línea ocupa esto desde su y

local function ulen(s)
    local _, n = s:gsub("[^\128-\191]", "")
    return n
end

-- Líneas que ocupa un texto en un ancho dado: reparto voraz por palabras, como font:getWrap.
local function lines_of(text, width)
    local per, lines, cur = math.floor(width / DuelView.CHAR_W), 1, 0
    for word in text:gmatch("%S+") do
        local n = ulen(word)
        if cur == 0 then cur = n
        elseif cur + 1 + n <= per then cur = cur + 1 + n
        else lines, cur = lines + 1, n end
    end
    return lines
end

local function offered()
    local list = {}
    for id, b in pairs(BulletData) do
        if b.rarity then list[#list + 1] = id end
    end
    table.sort(list)
    return list
end

local function capital(s)
    return s:sub(1, 1):upper() .. s:sub(2)
end

function S.test_cada_rareza_tiene_color_y_texto()
    t.eq(#Rarities.order, 4)
    local seen = {}
    for _, id in ipairs(Rarities.order) do
        local name = Text.rarity_name(id)
        t.eq(name, Rarities[id].name, id .. ": el nombre sale de los datos")
        t.truthy(#name > 0, id .. ": tiene nombre")
        local c = Palette[Style.rarity_color(id)]
        t.truthy(type(c) == "table" and #c == 3, id .. ": tiene color en la paleta")
        for k = 1, 3 do t.truthy(c[k] >= 0 and c[k] <= 1, id .. ": canal " .. k .. " entre 0 y 1") end
        local key = table.concat(c, ",")
        t.truthy(not seen[key], id .. ": su color no se repite")
        seen[key] = true
        t.truthy(Style.RARITY_WIDTH[id], id .. ": tiene grosor de marco")
    end
end

function S.test_cada_bala_de_las_ofertas_dice_su_rareza_y_plomo_y_fogueo_no()
    local list = offered()
    t.truthy(#list >= 13)
    for _, id in ipairs(list) do
        local r = Text.bullet_rarity(id)
        t.eq(r, BulletData[id].rarity, id)
        t.truthy(Rarities[r], id .. ": rareza que existe")
    end
    t.eq(Text.bullet_rarity("plomo"), nil)
    t.eq(Text.bullet_rarity("fogueo"), nil)
    t.eq(Text.bullet_rarity(nil), nil)
end

function S.test_los_textos_de_la_rareza_y_la_descripcion_caben_en_la_tarjeta()
    -- Tarjeta ancha y estrecha de la recompensa y del evento; el botón empieza en su y.
    local views = {
        { name = "recompensa", rect = Reward.card_rect, button = function(r) return r.y + r.h - 24 end },
        { name = "evento", rect = EventView.card_rect, button = function(r) return r.y + r.h - 19 end },
    }
    for _, v in ipairs(views) do
        for _, n in ipairs({ 3, 4 }) do
            local r = v.rect(1, n)
            local narrow = r.w < 160
            local tx = narrow and 24 or 36
            local dy = narrow and Reward.DESC_DY_NARROW or Reward.DESC_DY
            local desc_w = narrow and (r.w - 16) or (r.w - 46)
            t.truthy(Reward.DESC_DY - Reward.RARITY_DY >= LINE, "la rareza no pisa la descripción")
            for _, id in ipairs(offered()) do
                local where = v.name .. ", " .. n .. " tarjetas, " .. id
                local name = Text.rarity_name(Text.bullet_rarity(id))
                t.truthy(ulen(name) * DuelView.CHAR_W <= r.w - tx - 8, where .. ": la rareza cabe a lo ancho")
                local lines = lines_of(capital(Text.bullet_desc(id)) .. ".", desc_w)
                t.truthy(r.y + dy + (lines - 1) * LINE + FONT_H <= v.button(r),
                    where .. ": la descripción (" .. lines .. " líneas) acaba antes del botón")
            end
        end
    end
end

-- Dibuja con un love.graphics falso que anota el color vigente en cada rectángulo y cada texto.
local function draw_recording(fn)
    local real = love.graphics
    local color, rects, prints = { 0, 0, 0 }, {}, {}
    local font = { getWidth = function() return 0 end, getHeight = function() return 16 end,
        getWrap = function(_, text) return 0, { text } end }
    local fake = setmetatable({
        setColor = function(r, g, b) color = { r, g, b } end,
        rectangle = function(mode, x, y, w, h) rects[#rects + 1] = { mode = mode, c = color, x = x, y = y } end,
        print = function(text) prints[#prints + 1] = { text = text, c = color } end,
        getFont = function() return font end,
    }, { __index = function() return function() end end })
    local real_draw = Sprites.draw
    love.graphics, Sprites.draw = fake, function() end -- sin cargar imágenes en la caché
    local ok, err = pcall(fn, font)
    love.graphics, Sprites.draw = real, real_draw
    if not ok then error(err, 0) end
    return rects, prints
end

local function same(a, b)
    return a[1] == b[1] and a[2] == b[2] and a[3] == b[3]
end

function S.test_la_tarjeta_apagada_conserva_marco_y_nombre_de_su_rareza()
    -- Descarte con la cartuchera llena y bala ya usada del vendedor: la tarjeta se apaga, la rareza no.
    local r = { x = 20, y = 40, w = 180, h = 140 }
    for _, id in ipairs(Rarities.order) do
        local edge = Palette[Style.rarity_color(id)]
        for _, dim in ipairs({ false, true }) do
            local rects, prints = draw_recording(function(font)
                Style.rarity_card(r, id, false)
                Reward.card_text({ name = font, body = font }, r, "rebote", "REBOTE", "Texto.", id, dim)
            end)
            local framed = false
            for _, q in ipairs(rects) do
                if q.mode == "line" and same(q.c, edge) then framed = true end
            end
            t.truthy(framed, id .. (dim and " apagada" or "") .. ": el marco lleva el color de la rareza")
            local named = false
            for _, p in ipairs(prints) do
                if p.text == Text.rarity_name(id) and same(p.c, edge) then named = true end
            end
            t.truthy(named, id .. (dim and " apagada" or "") .. ": el nombre lleva el color de la rareza")
        end
    end
end

function S.test_la_tarjeta_de_la_recompensa_tiene_sitio_sobre_la_cartuchera()
    -- La etiqueta "Tu cartuchera" está en y = 192: las tarjetas (3 o 4) acaban antes.
    for _, n in ipairs({ 3, 4 }) do
        local r = Reward.card_rect(1, n)
        t.truthy(r.y + r.h <= 190, n .. " tarjetas acaban antes de la cartuchera")
        local e = EventView.card_rect(1, n)
        t.truthy(e.y + e.h <= 190, n .. " tarjetas del evento acaban antes de la cartuchera")
    end
end

return S
