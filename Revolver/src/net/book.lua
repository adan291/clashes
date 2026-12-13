-- Libro del servidor (Spec 011 R4.1 a R4.3): las fotos aceptadas con su dueño y el resultado de los
-- retos de cada jugador. Puro: el guardado en disco lo hace quien lo usa con to_text / from_text.
--
-- Fotos (photos.txt): una línea por foto, "<dueño>\t<momento>\t<línea de la foto>" (la línea de la foto
-- es la de src/photos.lua). Resultados (pvp.txt): "version=1" y una línea por jugador
-- "pvp=<id> <mejor> <victorias> <derrotas> <semilla> <racha> <perdida 0/1>" (los tres últimos
-- identifican la última partida contada, para no contarla dos veces).
-- Un archivo con una línea dudosa no se lee a medias: from_text devuelve nil y el motivo.
local Photos = require("src.photos")
local Net = require("src.data.net")

local M = {}
M.__index = M

function M.new()
    return setmetatable({ photos = {}, keys = {}, pvp = {}, live = {}, week = { start = 0, best = {} }, days = {} }, M)
end

-- Apunta un duelo en directo de `owner` (R5.6): ganado o perdido. Devuelve su registro.
function M:live_record(owner, won)
    local r = self.live[owner] or { wins = 0, losses = 0 }
    self.live[owner] = r
    if won then r.wins = r.wins + 1 else r.losses = r.losses + 1 end
    return r
end

-- Clave de una foto para reconocerla: su línea de texto sin el nombre (el nombre del dueño puede
-- cambiar y no afecta a ninguna regla).
function M.key(photo)
    local copy = {}
    for k, v in pairs(photo) do copy[k] = v end
    copy.name = "A"
    return Photos.encode(copy)
end

-- Añade una foto ya comprobada. Descarta las más antiguas del jugador y, si se pasa, las del libro.
function M:add(owner, photo, at)
    local list = self.photos
    list[#list + 1] = { owner = owner, at = at, photo = photo }
    local k = M.key(photo)
    self.keys[k] = (self.keys[k] or 0) + 1
    local function drop(i)
        local key = M.key(list[i].photo)
        self.keys[key] = self.keys[key] - 1
        if self.keys[key] <= 0 then self.keys[key] = nil end
        table.remove(list, i)
    end
    local mine = {}
    for i, e in ipairs(list) do if e.owner == owner then mine[#mine + 1] = i end end
    if #mine > Net.photos_per_player then drop(mine[1]) end
    if #list > Net.max_photos then drop(1) end
end

-- true si esta foto (sin tener en cuenta el nombre) está en el libro.
function M:has(photo)
    return self.keys[M.key(photo)] ~= nil
end

-- Las fotos desde `since` (segundos Unix), de más racha a menos y a igualdad la más nueva, hasta
-- `max`. name(id) -> nombre actual del dueño. Devuelve fotos nuevas con ese nombre.
function M:recent(since, name, max)
    local items = {}
    for i, e in ipairs(self.photos) do
        if e.at >= since then items[#items + 1] = { e = e, i = i } end
    end
    table.sort(items, function(a, b)
        if a.e.photo.streak ~= b.e.photo.streak then return a.e.photo.streak > b.e.photo.streak end
        return a.i > b.i
    end)
    local out = {}
    for n, item in ipairs(items) do
        if n > max then break end
        local p = {}
        for k, v in pairs(item.e.photo) do p[k] = v end
        p.name = name(item.e.owner) or p.name
        out[#out + 1] = p
    end
    return out
end

-- Apunta el resultado de una partida PvP de `owner`: racha (duelos ganados), si terminó en derrota y
-- semilla. Una partida ya contada solo suma lo nuevo. Devuelve el registro del jugador.
function M:record(owner, seed, streak, lost, at)
    if at then self:weekly_record(owner, streak, at) end
    local r = self.pvp[owner] or { best = 0, wins = 0, losses = 0, seed = -1, streak = 0, lost = false }
    self.pvp[owner] = r
    if r.seed == seed then
        if streak > r.streak then r.wins = r.wins + (streak - r.streak); r.streak = streak end
        if lost and not r.lost then r.losses = r.losses + 1; r.lost = true end
    else
        r.seed, r.streak, r.lost = seed, streak, lost
        r.wins = r.wins + streak
        if lost then r.losses = r.losses + 1 end
    end
    if streak > r.best then r.best = streak end
    return r
end

-- Inicio de la semana (lunes 00:00 UTC) de un momento en segundos Unix. El 1-1-1970 fue jueves.
function M.week_start(t)
    local days = math.floor(t / 86400)
    return (days - (days + 3) % 7) * 86400
end

-- Tabla semanal (R4.4) -------------------------------------------------------------------------

-- Apunta la mejor racha PvP de `owner` en la semana de `at` (segundos Unix). Si la semana es otra
-- que la guardada, la tabla empieza de cero: el reinicio es el lunes 00:00 UTC.
function M:weekly_record(owner, streak, at)
    local start = M.week_start(at)
    if self.week.start ~= start then self.week = { start = start, best = {} } end
    local e = self.week.best[owner]
    if streak > 0 and (not e or streak > e.n) then self.week.best[owner] = { n = streak, at = at } end
end

-- Ordena `list` ({ id, n, at }) de más racha a menos y, a igualdad, el que llegó antes. Devuelve
-- { top = { { name, streak, rank } hasta max }, rank = tu puesto o 0, mine, total }.
function M.ranking(list, me, name, max)
    table.sort(list, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        if a.at ~= b.at then return a.at < b.at end
        return a.id < b.id
    end)
    local out = { top = {}, rank = 0, mine = 0, total = #list }
    for i, e in ipairs(list) do
        if i <= max then out.top[i] = { name = name(e.id) or "?", streak = e.n, rank = i } end
        if e.id == me then out.rank, out.mine = i, e.n end
    end
    return out
end

-- La tabla de la semana de `now`. Una semana guardada que ya pasó no cuenta.
function M:weekly_board(now, me, name, max)
    local list = {}
    if self.week.start == M.week_start(now) then
        for id, e in pairs(self.week.best) do list[#list + 1] = { id = id, n = e.n, at = e.at } end
    end
    return M.ranking(list, me, name, max)
end

-- Desafío del día (R4.5) -----------------------------------------------------------------------
-- Por fecha (semilla aaaammdd) y jugador: { streak, done 0/1, at }. Un intento por jugador y fecha.

function M:daily_entry(seed, owner)
    local day = self.days[seed]
    return day and day[owner]
end

-- Gasta el intento. Devuelve true, o nil si ya estaba gastado.
function M:daily_start(seed, owner, at, keep)
    if self:daily_entry(seed, owner) then return nil end
    self.days[seed] = self.days[seed] or {}
    self.days[seed][owner] = { streak = 0, done = 0, at = at }
    self:daily_prune(keep)
    return true
end

-- Apunta el resultado. Devuelve true, o nil si ya estaba terminado.
function M:daily_finish(seed, owner, streak, at, keep)
    local e = self:daily_entry(seed, owner)
    if e and e.done == 1 then return nil end
    self.days[seed] = self.days[seed] or {}
    self.days[seed][owner] = { streak = streak, done = 1, at = at }
    self:daily_prune(keep)
    return true
end

-- Olvida las fechas más antiguas y deja `keep`.
function M:daily_prune(keep)
    local seeds = {}
    for s in pairs(self.days) do seeds[#seeds + 1] = s end
    table.sort(seeds, function(a, b) return a > b end)
    for i = (keep or 3) + 1, #seeds do self.days[seeds[i]] = nil end
end

-- La tabla del día `seed`: solo cuentan los intentos terminados.
function M:daily_board(seed, me, name, max)
    local list = {}
    for id, e in pairs(self.days[seed] or {}) do
        if e.done == 1 then list[#list + 1] = { id = id, n = e.streak, at = e.at } end
    end
    return M.ranking(list, me, name, max)
end

-- board.txt: "version=1", "week=<inicio en segundos Unix>", "wk=<id> <racha> <momento>" y
-- "day=<fecha> <id> <racha> <terminado 0/1> <momento>".
function M:board_text()
    local lines = { "version=1", "week=" .. string.format("%d", self.week.start) }
    local ids = {}
    for id in pairs(self.week.best) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local e = self.week.best[id]
        lines[#lines + 1] = string.format("wk=%d %d %d", id, e.n, e.at)
    end
    local seeds = {}
    for s in pairs(self.days) do seeds[#seeds + 1] = s end
    table.sort(seeds)
    for _, s in ipairs(seeds) do
        local owners = {}
        for id in pairs(self.days[s]) do owners[#owners + 1] = id end
        table.sort(owners)
        for _, id in ipairs(owners) do
            local e = self.days[s][id]
            lines[#lines + 1] = string.format("day=%d %d %d %d %d", s, id, e.streak, e.done, e.at)
        end
    end
    return table.concat(lines, "\n") .. "\n"
end

local function read_board(self, text)
    local first = true
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r$", "")
        if line ~= "" then
            if first then
                if line ~= "version=1" then return nil, "versión de la tabla no reconocida" end
                first = false
            else
                local w = line:match("^week=(%d+)$")
                local f = { line:match("^wk=(%d+) (%d+) (%d+)$") }
                local g = { line:match("^day=(%d+) (%d+) (%d+) ([01]) (%d+)$") }
                if w then
                    if #w > 12 then return nil, "número demasiado grande" end
                    self.week.start = tonumber(w)
                elseif #f == 3 then
                    for _, s in ipairs(f) do if #s > 12 then return nil, "número demasiado grande" end end
                    self.week.best[tonumber(f[1])] = { n = tonumber(f[2]), at = tonumber(f[3]) }
                elseif #g == 5 then
                    for _, s in ipairs(g) do if #s > 12 then return nil, "número demasiado grande" end end
                    local seed, id = tonumber(g[1]), tonumber(g[2])
                    self.days[seed] = self.days[seed] or {}
                    self.days[seed][id] = { streak = tonumber(g[3]), done = tonumber(g[4]), at = tonumber(g[5]) }
                else
                    return nil, "línea de la tabla no válida: " .. line:sub(1, 20)
                end
            end
        end
    end
    if first then return nil, "tabla sin versión" end
    return true
end

function M:photos_text()
    local lines = {}
    for i, e in ipairs(self.photos) do
        lines[i] = string.format("%d\t%d\t%s", e.owner, e.at, Photos.encode(e.photo))
    end
    return table.concat(lines, "\n") .. (#lines > 0 and "\n" or "")
end

function M:pvp_text()
    local ids = {}
    for id in pairs(self.pvp) do ids[#ids + 1] = id end
    table.sort(ids)
    local lines = { "version=1" }
    for _, id in ipairs(ids) do
        local r = self.pvp[id]
        lines[#lines + 1] = string.format("pvp=%d %d %d %d %d %d %d", id, r.best, r.wins, r.losses, r.seed,
            r.streak, r.lost and 1 or 0)
    end
    -- Duelos en directo (R5.6): victorias y derrotas por jugador.
    local live_ids = {}
    for id in pairs(self.live) do live_ids[#live_ids + 1] = id end
    table.sort(live_ids)
    for _, id in ipairs(live_ids) do
        lines[#lines + 1] = string.format("live=%d %d %d", id, self.live[id].wins, self.live[id].losses)
    end
    return table.concat(lines, "\n") .. "\n"
end

-- Lee los dos textos guardados (nil o vacío = sin datos). Devuelve el libro o nil y el motivo.
function M.from_text(photos_text, pvp_text, board_text)
    local self = M.new()
    if board_text and board_text ~= "" then
        local ok, why = read_board(self, board_text)
        if not ok then return nil, why end
    end
    if photos_text and photos_text ~= "" then
        for line in (photos_text .. "\n"):gmatch("([^\n]*)\n") do
            line = line:gsub("\r$", "")
            if line ~= "" then
                local owner, at, rest = line:match("^(%d+)\t(%d+)\t(.+)$")
                local photo = rest and #owner <= 9 and #at <= 12 and Photos.decode(rest)
                if not photo then return nil, "foto no válida: " .. line:sub(1, 20) end
                local list = self.photos
                list[#list + 1] = { owner = tonumber(owner), at = tonumber(at), photo = photo }
                local k = M.key(photo)
                self.keys[k] = (self.keys[k] or 0) + 1
            end
        end
    end
    if pvp_text and pvp_text ~= "" then
        local first = true
        for line in (pvp_text .. "\n"):gmatch("([^\n]*)\n") do
            line = line:gsub("\r$", "")
            if line ~= "" then
                if first then
                    if line ~= "version=1" then return nil, "versión de pvp no reconocida" end
                    first = false
                elseif line:find("^live=") then
                    local g = { line:match("^live=(%d+) (%d+) (%d+)$") }
                    if #g ~= 3 then return nil, "línea de directo no válida: " .. line:sub(1, 20) end
                    for _, s in ipairs(g) do if #s > 12 then return nil, "número demasiado grande" end end
                    self.live[tonumber(g[1])] = { wins = tonumber(g[2]), losses = tonumber(g[3]) }
                else
                    local f = { line:match("^pvp=(%d+) (%d+) (%d+) (%d+) (%-?%d+) (%d+) ([01])$") }
                    if #f ~= 7 then return nil, "línea de pvp no válida: " .. line:sub(1, 20) end
                    for _, s in ipairs(f) do if #s > 12 then return nil, "número demasiado grande" end end
                    self.pvp[tonumber(f[1])] = { best = tonumber(f[2]), wins = tonumber(f[3]), losses = tonumber(f[4]),
                        seed = tonumber(f[5]), streak = tonumber(f[6]), lost = f[7] == "1" }
                end
            end
        end
        if first then return nil, "pvp sin versión" end
    end
    return self
end

return M
