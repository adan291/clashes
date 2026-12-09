-- Compone pistoleros a partir de src/data/figures.lua (Spec 006, R1). compose(), frame_at() y
-- duration() son puros (se prueban sin ventana); draw() crea cada fotograma como Image una vez.
local Palette = require("src.data.palette")
local Figures = require("src.data.figures")
local Sprites = require("src.ui.sprites")

local M = {}

-- Definición de un pistolero: id de src/data/figures.lua o tabla { body=, outfit=, ... }.
local function resolve(fig)
    if type(fig) == "table" then return fig end
    local def = Figures.figures[fig]
    if not def then error("pistolero desconocido: " .. tostring(fig)) end
    return def
end

local function pose_def(name)
    local p = Figures.poses[name]
    if not p then error("pose desconocida: " .. tostring(name)) end
    return p
end

-- Rejilla compuesta: { w, h, rows = { [y] = { [x] = color } } (1-based), flash, muzzle }.
-- Error si falta una pieza, un color o un píxel cae fuera de la silueta.
function M.compose(fig, pose_name, frame)
    local def = resolve(fig)
    local pose = pose_def(pose_name)
    local fr = pose.frames[frame or 1]
    if not fr then error("fotograma " .. tostring(frame) .. " fuera de la pose " .. pose_name) end
    local W, H = Figures.W, Figures.H
    local face = fr.face or pose.face or "neutral"
    local rows = {}
    for y = 1, H do rows[y] = {} end
    for _, layer in ipairs(Figures.LAYERS) do
        local id = def[layer]
        local item = id and Figures.catalog[layer][id]
        if not item then error("falta la capa " .. layer .. " (" .. tostring(id) .. ")") end
        local recolor = def.recolor and def.recolor[layer] or {} -- acabados de aspecto (R4.1)
        for _, part in ipairs(item.parts) do
            if (not part.arm or part.arm == pose.arm) and (not part.face or part.face == face) then
                local off = fr[part.group] or { 0, 0 }
                for py, row in ipairs(part.rows) do
                    for px = 1, #row do
                        local ch = row:sub(px, px)
                        if ch ~= "." then
                            local name = recolor[ch] or item.colors[ch] or Figures.COMMON[ch]
                            local color = name and Palette[name]
                            if not color then
                                error("carácter sin color '" .. ch .. "' en " .. layer .. " " .. id)
                            end
                            local x = part.x + px + off[1]
                            local y = part.y + py + off[2]
                            if x < 1 or x > W or y < 1 or y > H then
                                error(layer .. " " .. id .. " se sale de la silueta en " .. x .. "," .. y)
                            end
                            rows[y][x] = color
                        end
                    end
                end
            end
        end
    end
    local muzzle = Figures.muzzle[pose.arm]
    if muzzle then
        local off = fr.arm or { 0, 0 }
        muzzle = { muzzle[1] + off[1], muzzle[2] + off[2] }
    end
    return { w = W, h = H, rows = rows, flash = fr.flash == true, hurt = fr.hurt == true,
        face = face, muzzle = muzzle, rot = fr.rot }
end

-- Duración total de una pose.
function M.duration(pose_name)
    local d = 0
    for _, fr in ipairs(pose_def(pose_name).frames) do d = d + fr.dur end
    return d
end

-- Fotograma de la pose a los t segundos: en bucle si la pose lo es, si no se queda en el último.
function M.frame_at(pose_name, t)
    local pose = pose_def(pose_name)
    local total = M.duration(pose_name)
    t = math.max(0, t or 0)
    if pose.loop then t = t % total elseif t >= total then return #pose.frames end
    for i, fr in ipairs(pose.frames) do
        if t < fr.dur then return i end
        t = t - fr.dur
    end
    return #pose.frames
end

local cache = {}

local function key(def, pose_name, frame)
    local k = { pose_name, frame }
    for _, layer in ipairs(Figures.LAYERS) do
        k[#k + 1] = tostring(def[layer])
        local rc = def.recolor and def.recolor[layer]
        if rc then -- otro acabado = otra imagen (se recompone al cambiar de aspecto)
            local chars = {}
            for ch in pairs(rc) do chars[#chars + 1] = ch end
            table.sort(chars)
            for _, ch in ipairs(chars) do k[#k + 1] = ch .. "=" .. rc[ch] end
        end
    end
    return table.concat(k, "|")
end

local function image(def, pose_name, frame)
    local k = key(def, pose_name, frame)
    local hit = cache[k]
    if hit then return hit.img, hit.grid end
    local g = M.compose(def, pose_name, frame)
    local data = love.image.newImageData(g.w, g.h)
    for y = 1, g.h do
        for x, c in pairs(g.rows[y]) do data:setPixel(x - 1, y - 1, c[1], c[2], c[3], 1) end
    end
    local img = love.graphics.newImage(data)
    img:setFilter("nearest", "nearest")
    cache[k] = { img = img, grid = g }
    return img, g
end

-- Dibuja el pistolero con la esquina superior izquierda de su silueta en (x, y). scale entero.
-- flip = true lo voltea (mira a la izquierda) dentro de la misma caja. El fogonazo sale en la
-- boca del cañón en los fotogramas que lo piden.
function M.draw(fig, pose_name, t, x, y, scale, flip)
    scale = scale or 1
    local def = resolve(fig)
    local frame = M.frame_at(pose_name, t)
    local img, g = image(def, pose_name, frame)
    x, y = math.floor(x), math.floor(y)
    local w = g.hurt and Figures.HURT_TINT or Palette.blanco
    love.graphics.setColor(w[1], w[2], w[3], 1)
    if g.rot then
        -- Girado sobre el centro de la imagen, que cae en Figures.FALL (espejado si flip).
        local r, cx, cy = math.rad(g.rot), Figures.FALL[1], Figures.FALL[2]
        local ox, oy = g.w / 2, g.h / 2
        if flip then
            love.graphics.draw(img, x + (g.w - cx) * scale, y + cy * scale, -r, -scale, scale, ox, oy)
        else
            love.graphics.draw(img, x + cx * scale, y + cy * scale, r, scale, scale, ox, oy)
        end
    elseif flip then
        love.graphics.draw(img, x + g.w * scale, y, 0, -scale, scale)
    else
        love.graphics.draw(img, x, y, 0, scale, scale)
    end
    love.graphics.setColor(Palette.blanco[1], Palette.blanco[2], Palette.blanco[3], 1)
    if g.flash and g.muzzle then
        local mx = flip and (g.w - g.muzzle[1]) or g.muzzle[1]
        local fx = x + mx * scale - (flip and 11 or 0) * scale
        Sprites.draw("flash", fx, y + (g.muzzle[2] - 5) * scale, scale)
    end
end

return M
