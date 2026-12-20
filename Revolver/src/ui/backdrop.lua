-- Fondo de los combates (Spec 015 R10): dibujado con rectángulos a partir de los datos de
-- src/data/backdrops.lua, en un lienzo propio que se crea una vez por duelo (no cada fotograma).
-- Los fondos son apagados para no competir con tambores, balas, HUD ni textos. Animación lenta
-- (nubes, polvo) que se apaga con "Reducir destellos".
local Data = require("src.data.backdrops")
local Palette = require("src.data.palette")
local Rivals = require("src.data.rivals")

local M = {}

-- Devuelve el id del fondo para un rival (o nil). opponent: { id, boss };  si es nil, el default.
function M.id_for(opponent)
    if not opponent then return Data.default end
    if opponent.boss then return Rivals.bosses.backdrop end
    for _, tier in ipairs(Rivals.tiers) do
        for _, rid in ipairs(tier.rivals) do
            if rid == opponent.id then return tier.backdrop end
        end
    end
    return Data.default
end

-- Construye la escena del fondo id (rects fijos y motion). condition (opcional): tine el fondo.
function M.scene(id, condition)
    local theme = Data[id]
    if not theme then error("fondo desconocido: " .. tostring(id)) end
    local A, H = Data.area, Data.horizon
    local scene = { rects = {}, motion = theme.motion or {} }
    
    -- Cielo en bandas.
    local sky = theme.sky or { "cielo_alto", "cielo_medio", "cielo_bajo" }
    local cuts = Data.sky_cuts
    scene.rects[#scene.rects + 1] = { x = A.x, y = A.y, w = A.w, h = cuts[1], color = sky[1], alpha = 1 }
    scene.rects[#scene.rects + 1] = { x = A.x, y = A.y + cuts[1], w = A.w, h = cuts[2] - cuts[1], color = sky[2], alpha = 1 }
    scene.rects[#scene.rects + 1] = { x = A.x, y = A.y + cuts[2], w = A.w, h = H - (A.y + cuts[2]), color = sky[3], alpha = 1 }
    
    -- Capas del fondo (casas, mesas, postes, sol, montes).
    for _, L in ipairs(theme.layers or {}) do
        if L.shape == "casa" then
            scene.rects[#scene.rects + 1] = { x = L.x, y = H - L.h, w = L.w, h = L.h, color = L.color, alpha = 1 }
        elseif L.shape == "mesa" then
            scene.rects[#scene.rects + 1] = { x = L.x, y = H - L.h, w = L.w, h = L.h, color = L.color, alpha = 1 }
            if L.top then
                scene.rects[#scene.rects + 1] = { x = L.x, y = H - L.h, w = L.w, h = 2, color = L.top, alpha = 1 }
            end
        elseif L.shape == "cactus" then
            local w = 8
            scene.rects[#scene.rects + 1] = { x = L.x, y = H - L.h, w = w, h = L.h, color = L.color, alpha = 1 }
            scene.rects[#scene.rects + 1] = { x = L.x - 3, y = H - L.h * 0.7, w = 6, h = L.h * 0.4, color = L.color, alpha = 1 }
            scene.rects[#scene.rects + 1] = { x = L.x + w, y = H - L.h * 0.6, w = 6, h = L.h * 0.5, color = L.color, alpha = 1 }
        elseif L.shape == "poste" then
            scene.rects[#scene.rects + 1] = { x = L.x, y = H - L.h, w = 4, h = L.h, color = L.color, alpha = 1 }
            scene.rects[#scene.rects + 1] = { x = L.x - 10, y = H - L.h + 4, w = 24, h = 1, color = L.color, alpha = 1 }
        elseif L.shape == "sol" then
            -- Círculo del sol: aproximado con rectángulos.
            local cx, cy, r = L.cx, L.cy, L.r
            for dy = -r, r do
                local w = math.floor(math.sqrt(r * r - dy * dy) * 2)
                if w > 0 then
                    scene.rects[#scene.rects + 1] = { x = cx - w / 2, y = cy + dy, w = w, h = 1, color = L.color, alpha = 1 }
                end
            end
        elseif L.shape == "monte" then
            for i, h in ipairs(L.heights or {}) do
                local w = L.w / #L.heights
                scene.rects[#scene.rects + 1] = { x = L.x + (i - 1) * w, y = H - h, w = w, h = h, color = L.color, alpha = 1 }
            end
        end
    end
    
    -- Suelo.
    scene.rects[#scene.rects + 1] = { x = A.x, y = H, w = A.w, h = A.y + A.h - H, color = theme.ground, alpha = 1 }
    
    -- Capas del suelo (vías).
    for _, L in ipairs(theme.ground_layers or {}) do
        if L.shape == "via" then
            -- Traviesas.
            local y = H + 3
            while y + 3 <= A.y + A.h do
                scene.rects[#scene.rects + 1] = { x = A.x, y = y, w = A.w, h = 3, color = L.sleeper, alpha = 1 }
                y = y + 7
            end
            -- Raíles.
            scene.rects[#scene.rects + 1] = { x = 206, y = H, w = 4, h = A.y + A.h - H, color = L.rail, alpha = 1 }
            scene.rects[#scene.rects + 1] = { x = 420, y = H, w = 4, h = A.y + A.h - H, color = L.rail, alpha = 1 }
        end
    end
    
    -- Franjas oscuras detrás de los tambores.
    for _, strip in ipairs(Data.strips) do
        scene.rects[#scene.rects + 1] = { x = strip.x, y = Data.strip_y, w = strip.w, h = Data.strip_h, color = Data.strip_color, alpha = Data.strip_alpha }
    end
    
    -- Velo de la condición.
    if condition and Data.veils[condition] then
        local v = Data.veils[condition]
        scene.rects[#scene.rects + 1] = { x = A.x, y = A.y, w = A.w, h = A.h, color = v.color, alpha = v.alpha }
    end
    
    return scene
end

-- Rectángulos del movimiento m en el tiempo t, recortados al área. m: { x0, y, speed, color, alpha, rects }.
function M.motion_rects(m, t)
    local A = Data.area
    local period = A.w + 100 -- ciclo: sale por la derecha y vuelve por la izquierda
    local x = (m.x0 + m.speed * t) % period - 50
    local out = {}
    for _, r in ipairs(m.rects) do
        local x1 = math.max(x + (r[1] or r.dx or 0), A.x)
        local y1 = math.max(m.y + (r[2] or r.dy or 0), A.y)
        local x2 = math.min(x + (r[1] or r.dx or 0) + (r[3] or r.w or 0), A.x + A.w)
        local y2 = math.min(m.y + (r[2] or r.dy or 0) + (r[4] or r.h or 0), A.y + A.h)
        if x2 > x1 and y2 > y1 then
            out[#out + 1] = { x = x1, y = y1, w = x2 - x1, h = y2 - y1, color = m.color, alpha = m.alpha }
        end
    end
    return out
end
-- Crea una instancia de fondo. opponent: rival del duelo (con id y boss); condition: condición.
-- No usa la ventana: el lienzo se crea en el primer draw.
function M.new(opponent, condition)
    local self = { t = 0, canvas = nil, builds = 0, id = M.id_for(opponent) }
    setmetatable(self, { __index = M })
    self.scene = M.scene(self.id, condition)
    return self
end
-- Pinta la parte fija de la escena en su lienzo propio (del tamaño del área), una sola vez.
function M:build(g)
    local A = Data.area
    self.builds = self.builds + 1
    self.canvas = g.newCanvas(A.w, A.h)
    g.push("all")
    g.origin()
    g.setCanvas(self.canvas)
    g.clear()
    for _, r in ipairs(self.scene.rects) do
        local c = Palette.fondo[r.color]
        g.setColor(c[1], c[2], c[3], r.alpha)
        g.rectangle("fill", r.x - A.x, r.y - A.y, r.w, r.h)
    end
    g.pop()
end
-- Actualiza el tiempo (para animación lenta).
function M:update(dt)
    self.t = self.t + dt
end
-- Dibuja el fondo. g: love.graphics; low_flash: si es true, sin animación (nubes y polvo quietos).
function M:draw(g, low_flash)
    local A = Data.area
    if not self.canvas then self:build(g) end
    g.setColor(Palette.blanco[1], Palette.blanco[2], Palette.blanco[3], 1)
    g.draw(self.canvas, A.x, A.y)
    if not low_flash then
        for _, m in ipairs(self.scene.motion) do
            for _, r in ipairs(M.motion_rects(m, self.t)) do
                local c = Palette.fondo[r.color]
                g.setColor(c[1], c[2], c[3], r.alpha)
                g.rectangle("fill", r.x, r.y, r.w, r.h)
            end
        end
    end
end
return M