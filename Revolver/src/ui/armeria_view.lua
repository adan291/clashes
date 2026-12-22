-- La Armería (Spec 017 R1, R3 y R5): desde el letrero de la calle, todas las balas, armas y combos con
-- lo que hacen. Lo que el jugador aún no ha visto sale tapado ("???" y su pista), para no adelantar
-- nada. Solo enseña: no cambia ninguna partida ni da ventaja. Las listas salen de los datos
-- (src/rules/armeria.lua) y lo visto, del guardado. Las líneas de cada ficha se arman en M.sheet,
-- sin dibujar, para poder probarlas.
-- Teclas: 1, 2 y 3 (o Q y E) cambian de pestaña, las flechas mueven la marca, Retroceso o Esc vuelven.
local Screens = require("src.ui.screens")
local Canvas = require("src.ui.canvas")
local Style = require("src.ui.style")
local Fonts = require("src.ui.fonts")
local Sfx = require("src.ui.sfx")
local Sprites = require("src.ui.sprites")
local Text = require("src.ui.text")
local Select = require("src.ui.select")
local Save = require("src.save")
local Armeria = require("src.rules.armeria")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Health = require("src.rules.health")
local Combos = require("src.data.combos")
local Palette = require("src.data.palette")

local M = {}

M.music_key = "select"

M.TABS = { "bullet", "weapon", "combo" }
M.TAB_KEYS = { ["1"] = 1, ["2"] = 2, ["3"] = 3 }

M.TAB = { x = 12, y = 10, w = 150, h = 20, gap = 4 }
-- Rejilla de cada pestaña (columnas, tamaño de casilla y separación). Su origen es M.GRID.
M.GRID = { x = 12, y = 38 }
M.CELL = {
    bullet = { cols = 5, w = 52, h = 62, gap = 5 },
    weapon = { cols = 2, w = 140, h = 60, gap = 6 },
    combo = { cols = 2, w = 140, h = 60, gap = 6 },
}
M.SHEET = { x = 312, y = 38, w = 316, h = 280 }
M.BACK = { x = 520, y = 330, w = 108, h = 22, label = "[Ret] Calle" }

function M.tab_rect(i)
    local T = M.TAB
    return { x = T.x + (i - 1) * (T.w + T.gap), y = T.y, w = T.w, h = T.h }
end

function M.cell_rect(kind, i)
    local C = M.CELL[kind]
    local col, row = (i - 1) % C.cols, math.floor((i - 1) / C.cols)
    return { x = M.GRID.x + col * (C.w + C.gap), y = M.GRID.y + row * (C.h + C.gap), w = C.w, h = C.h }
end

-- Fichas: una tabla con las líneas ya escritas, sin dibujar nada --------------------------------

local function top_streak(best)
    local top = 0
    for _, n in pairs(best or {}) do top = math.max(top, n) end
    return top
end

-- Nombres de los combos vistos de una lista y cuántos faltan (R3.3): { names, hidden }.
local function combo_names(list, seen)
    local names, hidden = {}, 0
    for _, cid in ipairs(list) do
        if seen.combo[cid] then names[#names + 1] = Text.armeria_combo_name(cid) else hidden = hidden + 1 end
    end
    return names, hidden
end

local function combos_line(label, list, seen)
    local names, hidden = combo_names(list, seen)
    local parts = {}
    if #names > 0 then parts[#parts + 1] = table.concat(names, ", ") end
    if hidden > 0 then parts[#parts + 1] = Text.unseen_combos(hidden) end
    if #parts == 0 then return nil end
    return label .. ": " .. table.concat(parts, "; ") .. "."
end

local function bullet_sheet(id, seen)
    local rarity = Text.bullet_rarity(id)
    local out = { title = Text.bullet_name(id), rarity = rarity, sub = rarity and Text.rarity_name(rarity) or "De serie",
        lines = { Text.bullet_desc(id) .. "." } }
    local wid = Armeria.weapon_of_bullet(id)
    if wid then
        out.lines[#out.lines + 1] = seen.weapon[wid] and ("Solo sale con " .. Text.with_article(Weapons[wid].name) .. ".")
            or (Text.ARMERIA_ONLY_UNSEEN_WEAPON .. ".")
    end
    local line = combos_line("Combos", Armeria.combos_of_bullet(id), seen)
    if line then out.lines[#out.lines + 1] = line end
    return out
end

local function weapon_sheet(id, seen, best)
    local W = Weapons[id]
    local out = { title = W.name, sub = "", lines = {} }
    local function add(s) out.lines[#out.lines + 1] = s end
    local shots = W.shots_per_fire or 1
    add(W.capacity .. " recámaras" .. (shots > 1 and (", " .. shots .. " balas por disparo") or "") .. ".")
    add("Giros: " .. ((W.voluntary_spins or 0) > 0 and W.voluntary_spins or "ninguno") .. ".")
    local hp = W.max_hp_mod or 0
    if W.pve_hp_mod then
        local values = {}
        for _, cid in ipairs(Characters.order) do
            local c = Characters[cid]
            values[#values + 1] = c.name .. " " .. Health.max({ character = c, weapon = W, mode = "pve" })
        end
        add("Salud en El Polvorín: " .. table.concat(values, ", ") .. ".")
        add("La Horca: " .. string.format("%+d", hp) .. " de salud.")
    else
        add("Salud: " .. (hp == 0 and "normal" or string.format("%+d", hp)) .. ".")
    end
    local dm = W.damage_mod or 0
    if dm ~= 0 then add("Daño por impacto: " .. (dm > 0 and "+" or "") .. dm .. (W.damage_mod_name and (" (" .. W.damage_mod_name .. ")") or "") .. ".") end
    add("Ventaja: " .. W.pro)
    add("Inconveniente: " .. W.con)
    if (W.unlock_streak or 0) > top_streak(best) then
        add("Bloqueada: llega a una racha de " .. W.unlock_streak .. ".")
    end
    local Balance = require("src.data.run")
    for _, bid in ipairs(Balance.weapon_pool[id] or {}) do
        add("Su bala: " .. (seen.bullet[bid] and Text.bullet_name(bid) or "sin descubrir") .. ".")
    end
    local changes = {}
    for _, cid in ipairs(Armeria.entries("combo")) do
        for _, w in ipairs(Armeria.weapons_of_combo(cid)) do
            if w.weapon == id then changes[#changes + 1] = cid end
        end
    end
    local line = combos_line("Cambia los combos", changes, seen)
    if line then add(line) end
    return out
end

-- Qué cambia un arma en un combo, o nil si no lo cambia ni lo tiene como propio (R1.5, R3.3).
local function combo_weapon_line(cid, w, seen)
    if not seen.weapon[w.weapon] then
        return w.own and (Text.ARMERIA_ONLY_UNSEEN_WEAPON .. ".") or (Text.ARMERIA_UNSEEN_WEAPON .. ".")
    end
    local who = Text.with_article(Weapons[w.weapon].name)
    if w.own then return "Solo sale con " .. who .. "." end
    local line = Text.combo_line(cid, w.weapon)
    if not line then return "Con " .. who .. ": no vale." end
    local name = Text.armeria_combo_name(cid)
    return "Con " .. who .. ": " .. line:gsub("^" .. name .. ": ", "")
end

local function combo_sheet(id, seen)
    local out = { title = Text.armeria_combo_name(id), sub = "Combo", lines = {}, link = true, bullets = {} }
    local b1, b2 = Armeria.pair_of(id)
    for _, b in ipairs({ b1, b2 }) do
        out.bullets[#out.bullets + 1] = { id = b, seen = seen.bullet[b] == true }
    end
    local owner = Combos.own and (function()
        for _, wid in ipairs(Weapons.order) do if Combos.own[wid] == id then return wid end end
    end)()
    out.lines[1] = Text.armeria_combo_line(id, owner) or ""
    local c = Combos[id]
    if c and c.hollow then out.hollow = true end
    for _, w in ipairs(Armeria.weapons_of_combo(id)) do
        out.lines[#out.lines + 1] = combo_weapon_line(id, w, seen)
    end
    return out
end

-- Ficha de una entrada: { masked, title, sub, rarity, lines, bullets, link }. Una entrada tapada solo
-- lleva "???" y la pista de cómo se descubre (R3.2).
function M.sheet(kind, id, seen, best)
    if not seen[kind][id] then
        return { masked = true, title = Text.ARMERIA_MASKED, sub = "", lines = { Text.ARMERIA_HINTS[kind] } }
    end
    local out
    if kind == "bullet" then out = bullet_sheet(id, seen)
    elseif kind == "weapon" then out = weapon_sheet(id, seen, best)
    else out = combo_sheet(id, seen) end
    out.masked = false
    return out
end

-- Estado -------------------------------------------------------------------------------------

-- opts.seen_ids (solo capturas): ids que se marcan como vistos solo en memoria.
function M:enter(seed, opts)
    self.seed = seed
    self.t = 0
    self.mx, self.my = nil, nil
    local progress = Save.load_progress()
    self.seen = progress.seen
    self.best = progress.best
    Armeria.start(self.seen)
    for _, id in ipairs((opts or {}).seen_ids or {}) do
        for _, kind in ipairs(Armeria.KINDS) do
            for _, e in ipairs(Armeria.entries(kind)) do
                if e == id then self.seen[kind][id] = true end
            end
        end
    end
    Armeria.derive(self.seen)
    self.tab, self.sel = 1, 1
    self:refresh()
end

function M:kind() return M.TABS[self.tab] end

function M:refresh()
    local kind = self:kind()
    self.list = Armeria.entries(kind)
    self.sel = math.max(1, math.min(#self.list, self.sel))
    self.card = M.sheet(kind, self.list[self.sel], self.seen, self.best)
end

function M:set_tab(i)
    if i < 1 or i > #M.TABS or i == self.tab then return end
    self.tab, self.sel = i, 1
    Sfx.play("ui")
    self:refresh()
end

function M:move(dx, dy)
    local C = M.CELL[self:kind()]
    local n = self.sel + dx + dy * C.cols
    if n < 1 or n > #self.list then return end
    if dx ~= 0 and math.floor((n - 1) / C.cols) ~= math.floor((self.sel - 1) / C.cols) then return end
    self.sel = n
    Sfx.play("ui")
    self:refresh()
end

function M:back()
    Sfx.play("ui")
    Screens.switch(require("src.ui.street_view"), self.seed)
end

function M:keypressed(key)
    if M.TAB_KEYS[key] then return self:set_tab(M.TAB_KEYS[key]) end
    if key == "q" then return self:set_tab(self.tab - 1) end
    if key == "e" then return self:set_tab(self.tab + 1) end
    if key == "left" then return self:move(-1, 0) end
    if key == "right" then return self:move(1, 0) end
    if key == "up" then return self:move(0, -1) end
    if key == "down" then return self:move(0, 1) end
    if key == "backspace" then return self:back() end
end

function M:cell_at(x, y)
    local kind = self:kind()
    for i = 1, #self.list do
        if Style.inside(M.cell_rect(kind, i), x, y) then return i end
    end
    return nil
end

function M:mousemoved(x, y)
    self.mx, self.my = Style.to_canvas(x, y)
    local i = self:cell_at(self.mx, self.my)
    if i and i ~= self.sel then
        self.sel = i
        self:refresh()
    end
end

function M:mousepressed(x, y, button)
    if button ~= 1 then return end
    local cx, cy = Style.to_canvas(x, y)
    for i = 1, #M.TABS do
        if Style.inside(M.tab_rect(i), cx, cy) then return self:set_tab(i) end
    end
    if Style.inside(M.BACK, cx, cy) then return self:back() end
    local i = self:cell_at(cx, cy)
    if i then self.sel = i; self:refresh() end
end

function M:update(dt)
    self.t = self.t + dt
end

-- Dibujo -------------------------------------------------------------------------------------

local function rect(color, x, y, w, h, a)
    Style.color(color, a)
    love.graphics.rectangle("fill", x, y, w, h)
end

-- Cartucho de una bala; tapado, solo su silueta oscura con "?" encima.
local function draw_cart(F, id, seen, x, y, scale)
    if seen then
        Sprites.draw("cart_" .. id, x, y, scale)
        return
    end
    Sprites.draw("cart_plomo", x, y, scale, Palette.tinta)
    love.graphics.setFont(F.body)
    Style.color("papel_claro")
    love.graphics.printf("?", x - 8, y + math.floor((20 * scale - 12) / 2), 9 * scale + 16, "center")
end

local function draw_weapon_icon(F, id, box, color)
    local W = Weapons[id]
    Style.color(color)
    if W.layout == "gatling" then
        love.graphics.circle("fill", box.x + box.w - 8 - Select.ICON.r, box.y + box.h / 2, 2)
    end
    for _, p in ipairs(Select.tile_icon(box, W)) do love.graphics.circle("fill", p[1], p[2], Select.ICON.dot) end
end

local function draw_cell(self, F, kind, i, id)
    local r = M.cell_rect(kind, i)
    local seen = self.seen[kind][id]
    local selected = i == self.sel
    local edge, width = "tinta", 1
    if seen and kind == "bullet" then
        local rarity = Text.bullet_rarity(id)
        if rarity then edge, width = Style.rarity_color(rarity), Style.RARITY_WIDTH[rarity] or 2 end
    elseif not seen then
        edge = "tinta_suave"
    end
    if selected then edge, width = "sello", 2 end
    Style.card(r, edge, width)
    if not seen then rect("sombra", r.x + 1, r.y + 1, r.w - 2, r.h - 2, 0.12) end
    if kind == "bullet" then
        draw_cart(F, id, seen, r.x + math.floor((r.w - 18) / 2), r.y + 11, 2)
    elseif kind == "weapon" then
        love.graphics.setFont(F.body)
        Style.color(seen and (selected and "sello" or "tinta") or "tinta_suave")
        love.graphics.print(seen and Weapons[id].name or Text.ARMERIA_MASKED, r.x + 6, r.y + 6)
        if seen then
            Style.color("tinta_suave")
            love.graphics.print(Weapons[id].capacity .. " recámaras", r.x + 6, r.y + 22)
            draw_weapon_icon(F, id, { x = r.x, y = r.y + 4, w = r.w, h = r.h - 8 }, selected and "sello" or "tinta")
        else
            Style.color("tinta_suave")
            love.graphics.print("?", r.x + r.w - 20, r.y + 22)
        end
    else
        love.graphics.setFont(F.body)
        Style.color(seen and (selected and "sello" or "tinta") or "tinta_suave")
        love.graphics.print(seen and Text.armeria_combo_name(id) or Text.ARMERIA_MASKED, r.x + 6, r.y + 6)
        local b1, b2 = Armeria.pair_of(id)
        local x = r.x + 8
        for k, b in ipairs({ b1, b2 }) do
            if k == 2 then
                Style.color("tinta_suave")
                love.graphics.rectangle("fill", x - 5, r.y + 40, 5, 2)
            end
            draw_cart(F, b, seen and self.seen.bullet[b], x, r.y + 28, 1)
            x = x + 14
        end
    end
end

local function draw_sheet(self, F)
    local S, c = M.SHEET, self.card
    Style.card(S, c.masked and "tinta_suave" or "tinta", 1)
    local x, w = S.x + 10, S.w - 20
    local y = S.y + 10
    local kind = self:kind()
    if c.masked then
        love.graphics.setFont(F.title)
        Style.color("tinta_suave")
        love.graphics.print("?", x + 6, y - 2)
        love.graphics.setFont(F.name)
        love.graphics.print(c.title, x + 44, y + 4)
        y = y + 40
    elseif kind == "bullet" then
        draw_cart(F, self.list[self.sel], true, x + 2, y, 2)
        love.graphics.setFont(F.name)
        Style.color("tinta")
        love.graphics.print(c.title:upper(), x + 30, y + 2)
        love.graphics.setFont(F.body)
        Style.color(c.rarity and Style.rarity_color(c.rarity) or "tinta_suave")
        love.graphics.print(c.sub, x + 30, y + 22)
        y = y + 46
    elseif kind == "weapon" then
        love.graphics.setFont(F.name)
        Style.color("tinta")
        love.graphics.print(c.title:upper(), x, y + 4)
        draw_weapon_icon(F, self.list[self.sel], { x = S.x, y = y, w = S.w - 2, h = 28 }, "tinta")
        y = y + 34
    else
        love.graphics.setFont(F.name)
        Style.color("tinta")
        love.graphics.print(c.title:upper(), x, y + 2)
        love.graphics.setFont(F.body)
        Style.color("tinta_suave")
        love.graphics.print(c.sub, x, y + 22)
        local bx = x + 4
        for k, b in ipairs(c.bullets) do
            if k == 2 then
                Style.color("laton_osc")
                love.graphics.rectangle("fill", bx - 12, y + 62, 12, 3)
            end
            draw_cart(F, b.id, b.seen, bx, y + 44, 2)
            bx = bx + 30
        end
        if c.hollow then
            Style.color("tinta_suave")
            love.graphics.setLineStyle("rough")
            love.graphics.rectangle("line", bx + 0.5, y + 54.5, 17, 19)
            love.graphics.print("hueco", bx + 24, y + 58)
        end
        y = y + 92
    end
    love.graphics.setFont(F.body)
    for _, line in ipairs(c.lines) do
        Style.color(c.masked and "tinta_suave" or "tinta")
        y = y + Style.wrap(line, x, y, w, "left") * Style.LINE + 4
    end
end

function M:draw()
    Canvas.init()
    local F = Fonts.load()
    Canvas.begin()
    Style.poster()
    for i, kind in ipairs(M.TABS) do
        local r = M.tab_rect(i)
        local n, total = Armeria.count(self.seen, kind)
        local on = i == self.tab
        local hover = Style.inside(r, self.mx, self.my)
        Style.card(r, on and "sello" or "tinta", on and 2 or 1)
        if hover and not on then rect("laton_claro", r.x + 1, r.y + 1, r.w - 2, r.h - 2, 0.35) end
        love.graphics.setFont(F.body)
        Style.color(on and "sello" or "tinta")
        love.graphics.printf("[" .. i .. "] " .. Text.armeria_tab(kind, n, total), r.x, r.y + 4, r.w, "center")
    end
    love.graphics.setFont(F.name)
    Style.color("sello")
    love.graphics.printf(Text.ARMERIA_TITLE, 480, 12, 144, "right")

    local kind = self:kind()
    for i, id in ipairs(self.list) do draw_cell(self, F, kind, i, id) end
    draw_sheet(self, F)

    love.graphics.setFont(F.body)
    Style.color("tinta_suave")
    love.graphics.print(Text.ARMERIA_KEYS, 14, 334)
    Style.button(M.BACK, F.body, Style.inside(M.BACK, self.mx, self.my))
    Style.color("blanco")
    Canvas.finish()
end

return M
