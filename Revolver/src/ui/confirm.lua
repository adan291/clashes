-- Confirmación Sí/No que se dibuja sobre la pantalla activa (Spec 008 R2). Mientras está abierta
-- recibe toda la entrada (lo gestiona src/ui/screens.lua). Por defecto queda marcado "No".
-- Teclas: S o Y = Sí; N o Esc = No; izquierda/derecha cambian la marca e Intro la acepta.
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")

local M = {}

M.BOX = { x = 160, y = 120, w = 320, h = 110 }
M.YES = { x = 190, y = 190, w = 120, h = 24, label = "[S] Sí" }
M.NO = { x = 330, y = 190, w = 120, h = 24, label = "[N] No" }

local state = nil -- { text, note, on_yes, sel = "yes"|"no", mx, my }

-- note (opcional): una línea pequeña bajo la pregunta, p. ej. el aviso del desafío del día.
function M.open(text, on_yes, note)
    state = { text = text, note = note, on_yes = on_yes, sel = "no" }
    Sfx.play("ui")
end

function M.active() return state ~= nil end
function M.text() return state and state.text end
function M.note() return state and state.note end
function M.selected() return state and state.sel end
function M.close() state = nil end

local function answer(yes)
    local s = state
    state = nil
    Sfx.play("ui")
    if yes and s.on_yes then s.on_yes() end
end

-- Devuelve true: mientras esté abierta consume cualquier tecla.
function M.keypressed(key)
    if not state then return false end
    if key == "s" or key == "y" then answer(true)
    elseif key == "n" or key == "escape" then answer(false)
    elseif key == "left" or key == "right" then state.sel = state.sel == "yes" and "no" or "yes"
    elseif key == "return" or key == "kpenter" then answer(state.sel == "yes")
    end
    return true
end

function M.mousemoved(x, y)
    if not state then return false end
    state.mx, state.my = Style.to_canvas(x, y)
    return true
end

function M.mousepressed(x, y, button)
    if not state then return false end
    if button == 1 then
        local cx, cy = Style.to_canvas(x, y)
        if Style.inside(M.YES, cx, cy) then answer(true)
        elseif Style.inside(M.NO, cx, cy) then answer(false) end
    end
    return true
end

-- Se dibuja desde Canvas.finish, aún dentro del lienzo.
function M.draw()
    if not state then return end
    local F = Fonts.load()
    local B = M.BOX
    Style.color("negro", 0.6)
    love.graphics.rectangle("fill", 0, 0, Canvas.W, Canvas.H)
    Style.card(B, "sello", 2)
    love.graphics.setFont(F.name)
    Style.color("sello")
    love.graphics.printf(state.text, B.x, B.y + (state.note and 18 or 24), B.w, "center")
    if state.note then
        love.graphics.setFont(F.body)
        Style.color("tinta")
        love.graphics.printf(state.note, B.x + 10, B.y + 44, B.w - 20, "center")
    end
    Style.button(M.YES, F.body, state.sel == "yes" or Style.inside(M.YES, state.mx, state.my))
    Style.button(M.NO, F.body, state.sel == "no" or Style.inside(M.NO, state.mx, state.my))
    Style.color("blanco")
end

Canvas.overlay = M.draw

return M
