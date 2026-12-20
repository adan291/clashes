-- La ventana del juego (Spec 015 R9): tamaño de partida, redimensionable y maximizable, pantalla
-- completa sin bordes (F11) y recordar modo, tamaño, posición y maximizada.
-- default_size, fits y pick son cálculos puros (se prueban sin ventana); apply y track usan
-- love.window y solo hacen algo si existe. Las opciones salen de src/settings.lua; el escalado del
-- lienzo y el ratón, de src/ui/canvas.lua.
local Canvas = require("src.ui.canvas")
local M = {}

M.MIN_W, M.MIN_H = Canvas.W, Canvas.H

-- Tamaño de ventana de una escala (x1 a x4). Con el escritorio (dw, dh) baja a la mayor escala
-- que cabe, mínimo x1: una ventana más grande que el monitor no se puede usar.
function M.default_size(scale, dw, dh)
    scale = scale or 2
    if dw and dh then
        while scale > 1 and (Canvas.W * scale > dw or Canvas.H * scale > dh) do scale = scale - 1 end
    end
    return Canvas.W * scale, Canvas.H * scale
end

-- true si una ventana de w x h cabe en el escritorio y no baja del mínimo.
function M.fits(w, h, dw, dh)
    return w >= M.MIN_W and h >= M.MIN_H and w <= dw and h <= dh
end

-- Ventana al arrancar (R9.5): { w, h, x, y, maximized }. Con tamaño guardado que cabe en el
-- escritorio dw x dh, el guardado (y su posición si también cabe; si no, x e y vacíos: centrada);
-- si no, el de la escala por defecto. prefer_saved = false fuerza la escala (cambio de escala).
function M.pick(o, dw, dh, prefer_saved)
    local out = { maximized = o.win_max and prefer_saved ~= false }
    if prefer_saved ~= false and o.win_w > 0 and M.fits(o.win_w, o.win_h, dw, dh) then
        out.w, out.h = o.win_w, o.win_h
        if o.win_x + out.w <= dw and o.win_y + out.h <= dh then out.x, out.y = o.win_x, o.win_y end
    else
        out.w, out.h = M.default_size(o.scale, dw, dh)
    end
    return out
end

local applied -- lo último que se puso en la ventana: { fullscreen, vsync, scale }

function M.reset()
    applied = nil
end

-- Crea la ventana: guardada o de la escala (prefer_saved), con los flags de siempre.
local function open(o, prefer_saved, display)
    local lw = love.window
    display = math.max(1, math.min(display or o.win_display, lw.getDisplayCount()))
    local dw, dh = lw.getDesktopDimensions(display)
    local p = M.pick(o, dw, dh, prefer_saved)
    lw.setMode(p.w, p.h, { fullscreen = false, vsync = o.vsync and 1 or 0, resizable = true,
        minwidth = M.MIN_W, minheight = M.MIN_H, display = display, x = p.x, y = p.y,
        centered = p.x == nil })
    if p.maximized then lw.maximize() end
end

-- Pone en la ventana lo que han cambiado las opciones o, la primera vez, la ventana de arranque.
function M.apply(o)
    local lw = love.window
    if not (lw and lw.setMode) then return end
    if not applied then
        applied = { fullscreen = o.fullscreen, vsync = o.vsync, scale = o.scale }
        local display = math.max(1, math.min(o.win_display, lw.getDisplayCount()))
        local dw, dh = lw.getDesktopDimensions(display)
        local p = M.pick(o, dw, dh, true)
        lw.setMode(p.w, p.h, { fullscreen = o.fullscreen, fullscreentype = "desktop",
            vsync = o.vsync and 1 or 0, resizable = true, minwidth = M.MIN_W, minheight = M.MIN_H,
            display = display, x = p.x, y = p.y, centered = p.x == nil })
        if p.maximized and not o.fullscreen then lw.maximize() end
        return
    end
    if o.vsync ~= applied.vsync then
        lw.setVSync(o.vsync and 1 or 0)
        applied.vsync = o.vsync
    end
    if o.fullscreen then
        if not applied.fullscreen then
            lw.setFullscreen(true, "desktop") -- sin bordes, al tamaño del escritorio
            applied.fullscreen = true
        end
    elseif o.scale ~= applied.scale then
        -- La escala nueva es el tamaño de partida (también si se cambió en pantalla completa).
        local _, _, display = lw.getPosition()
        open(o, false, display)
        o.win_max = false
        applied.fullscreen, applied.scale = false, o.scale
    elseif applied.fullscreen then
        -- Vuelve la ventana de antes (tamaño, posición y maximizada tomados antes de salir).
        open(o, true)
        applied.fullscreen = false
    end
end

-- Cada fotograma, con la ventana a la vista (ni maximizada ni en pantalla completa): guarda en o
-- tamaño y posición; maximizada, solo lo apunta. Así, al cerrar, o ya tiene lo que hay que recordar.
function M.track(o)
    local lw = love.window
    if not (o and lw and lw.getMode) then return end
    local w, h, flags = lw.getMode()
    if flags and flags.fullscreen then return end
    if lw.isMaximized() then
        o.win_max = true
        return
    end
    o.win_max = false
    local x, y, display = lw.getPosition()
    o.win_w, o.win_h = math.min(w, 16384), math.min(h, 16384)
    o.win_x, o.win_y = math.max(0, math.min(x, 16384)), math.max(0, math.min(y, 16384))
    o.win_display = display
end

return M
