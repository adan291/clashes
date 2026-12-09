-- Fuentes pixel (D-021), cargadas una vez con un nombre por uso. Solo tamaños múltiplos
-- enteros del nativo, para que el píxel no se deforme. Licencias en assets/LICENSES.md.
--   Monogram: inventario, descripciones, estadísticas, salud, efectos, registro, botones.
--   Silkscreen: títulos, nombres de personajes y rivales, "TU TURNO", victoria y derrota.
local M = {}

M.FILES = {
    monogram = { path = "assets/fonts/monogram-extended.ttf", native = 16 },
    silkscreen = { path = "assets/fonts/Silkscreen-Regular.ttf", native = 8 },
}

-- uso -> fuente y múltiplo del tamaño nativo. small y body coinciden en tamaño: Monogram no
-- tiene un tamaño nítido menor que el nativo; small se distingue por color.
M.USES = {
    small = { font = "monogram", times = 1 },
    body = { font = "monogram", times = 1 },
    name = { font = "silkscreen", times = 2 },
    title = { font = "silkscreen", times = 3 },
    banner = { font = "silkscreen", times = 4 },
}

-- Caracteres que tienen que estar en ambas fuentes.
M.REQUIRED = "áéíóúÁÉÍÓÚñÑ¿¡x2"

function M.size(use)
    local u = M.USES[use]
    if not u then error("uso de fuente desconocido: " .. tostring(use)) end
    return M.FILES[u.font].native * u.times
end

local loaded

-- Crea las fuentes (una vez). Llamar después de Canvas.init() para el filtro sin suavizado.
function M.load()
    if loaded then return loaded end
    loaded = {}
    for use, u in pairs(M.USES) do
        local f = love.graphics.newFont(M.FILES[u.font].path, M.size(use), "mono")
        f:setFilter("nearest", "nearest")
        loaded[use] = f
    end
    return loaded
end

function M.get(use)
    local f = M.load()[use]
    if not f then error("uso de fuente desconocido: " .. tostring(use)) end
    return f
end

-- Lista de caracteres de REQUIRED que le faltan a la fuente de un uso.
function M.missing(use)
    local f, out = M.get(use), {}
    for ch in M.REQUIRED:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        if not f:hasGlyphs(ch) then out[#out + 1] = ch end
    end
    return out
end

return M
