-- Opciones en uso (Spec 007 R2) y nombre del jugador (R5).
-- Todo es cálculo puro salvo `apply`, que es lo único que toca love.window y love.audio (y solo si
-- existen: en --test no hay ventana ni audio). Los rangos y valores por defecto están en
-- src/data/options.lua; el guardado, en src/save.lua (versión 3).
local Data = require("src.data.options")

local M = {}

M.current = nil -- opciones activas; las pantallas las leen con M.get(id)

function M.defaults()
    local t = {}
    for _, o in ipairs(Data.list) do t[o.id] = o.default end
    return t
end

-- Valor válido para la opción id, o nil.
function M.check(id, value)
    local o = Data.by_id[id]
    if not o then return nil end
    if o.kind == "bool" then
        if type(value) == "boolean" then return value end
        return nil
    elseif o.kind == "int" then
        if type(value) ~= "number" or value ~= math.floor(value) then return nil end
        if value < o.min or value > o.max then return nil end
        return value
    elseif o.kind == "choice" then
        for _, v in ipairs(o.values) do
            if v == value then return v end
        end
    end
    return nil
end

-- Copia completa: cada opción que falta o no es válida toma su valor por defecto.
function M.normalize(opts)
    local t = M.defaults()
    for id in pairs(t) do
        local v = M.check(id, opts and opts[id])
        if v ~= nil then t[id] = v end
    end
    return t
end

-- Valor siguiente (dir = 1) o anterior (dir = -1): los números se quedan en sus límites, sí/no y
-- las listas dan la vuelta.
function M.step(id, value, dir)
    local o = assert(Data.by_id[id], "opción desconocida: " .. tostring(id))
    if o.kind == "bool" then return not value end
    if o.kind == "int" then
        return math.max(o.min, math.min(o.max, (value or o.default) + dir * o.step))
    end
    local n, at = #o.values, 1
    for i, v in ipairs(o.values) do if v == value then at = i end end
    return o.values[(at - 1 + dir) % n + 1]
end

-- Texto del valor para la pantalla.
function M.format(id, value)
    local o = assert(Data.by_id[id], "opción desconocida: " .. tostring(id))
    if o.kind == "bool" then return value and "Sí" or "No" end
    if o.kind == "int" then return string.format(o.fmt or "%d", value) end
    return o.names[value] or tostring(value)
end

function M.get(id)
    local cur = M.current or M.defaults()
    local v = cur[id]
    if v == nil then return Data.by_id[id] and Data.by_id[id].default end
    return v
end

-- Nombre del jugador ----------------------------------------------------------------------------

-- Letras con tilde, diéresis y eñe que se aceptan además de a-z, A-Z y 0-9 (UTF-8).
local EXTRA = {}
for _, c in ipairs({ "á", "é", "í", "ó", "ú", "ü", "ñ", "Á", "É", "Í", "Ó", "Ú", "Ü", "Ñ" }) do EXTRA[c] = true end

-- Parte un texto UTF-8 en caracteres; nil si la secuencia no es válida.
local function chars(s)
    local out, i, n = {}, 1, #s
    while i <= n do
        local b = s:byte(i)
        local len = (b < 0x80 and 1) or (b >= 0xC2 and b < 0xE0 and 2) or (b >= 0xE0 and b < 0xF0 and 3)
            or (b >= 0xF0 and b < 0xF5 and 4) or nil
        if not len or i + len - 1 > n then return nil end
        for k = i + 1, i + len - 1 do
            local c = s:byte(k)
            if c < 0x80 or c > 0xBF then return nil end
        end
        out[#out + 1] = s:sub(i, i + len - 1)
        i = i + len
    end
    return out
end
M.chars = chars

local function allowed(c)
    return c:match("^[%w ]$") ~= nil or EXTRA[c] == true
end

-- Nombre limpio (sin espacios en los extremos ni repetidos) o nil y el motivo.
function M.clean_name(s)
    if type(s) ~= "string" then return nil, "sin nombre" end
    local list = chars(s)
    if not list then return nil, "caracteres no válidos" end
    local out, prev_space = {}, true
    for _, c in ipairs(list) do
        if not allowed(c) then return nil, "solo letras, números y espacios" end
        if c == " " then
            if not prev_space then out[#out + 1] = c end
            prev_space = true
        else
            out[#out + 1] = c
            prev_space = false
        end
    end
    if out[#out] == " " then out[#out] = nil end
    local lim = Data.name
    if #out < lim.min then return nil, "mínimo " .. lim.min .. " caracteres" end
    if #out > lim.max then return nil, "máximo " .. lim.max .. " caracteres" end
    return table.concat(out)
end

-- true si el nombre ya está limpio y es válido.
function M.valid_name(s)
    return M.clean_name(s) == s
end

-- Aplicar ------------------------------------------------------------------------------------

-- Tamaño de ventana de una escala (el lienzo es 640x360).
function M.window_size(scale)
    return 640 * scale, 360 * scale
end

-- false: apply no toca la ventana (main.lua lo pone en las capturas con --frames).
M.video = true

-- Pone las opciones en uso. Devuelve las opciones normalizadas.
function M.apply(opts)
    local o = M.normalize(opts)
    -- El estado de la ventana (tamaño, posición, maximizada) no se edita en Opciones: lo que se
    -- está siguiendo (src/ui/screen.lua) manda sobre la copia que traiga quien llama.
    if M.current then
        for _, id in ipairs(Data.window_ids) do o[id] = M.current[id] end
    end
    M.current = o
    -- Solo toca la ventana lo que cambió desde la última vez (Spec 015 R9.1): cambiar el volumen
    -- no devuelve la ventana al tamaño de la escala.
    if M.video and love.window and love.window.setMode then
        require("src.ui.screen").apply(o)
    end
    if love.audio and love.audio.setVolume then love.audio.setVolume(o.vol_master / 100) end
    local Music = package.loaded["src.ui.music"]
    if Music and Music.set_volume then Music.set_volume(o.vol_music / 100) end
    local Sfx = package.loaded["src.ui.sfx"]
    if Sfx then Sfx.volume = o.vol_sfx / 100 end
    return o
end

-- F11 (R9.3): alterna la pantalla completa sin bordes. Devuelve las opciones para guardarlas.
function M.toggle_fullscreen()
    local o = M.normalize(M.current)
    o.fullscreen = not o.fullscreen
    return M.apply(o)
end
-- Cada fotograma: apunta tamaño, posición y maximizada de la ventana en las opciones en uso.
function M.track_window()
    if M.video and love.window and love.window.getMode and M.current then
        require("src.ui.screen").track(M.current)
    end
end
-- Multiplicadores que leen las pantallas.
function M.anim_speed() return Data.anim_speed[M.get("anim")] or 1 end
function M.shake_factor() return M.get("shake") / 100 end
function M.flash_factor() return M.get("low_flash") and Data.low_flash_alpha or 1 end

return M
