-- Jugadores del servidor (Spec 011 R3): id, token y nombre único. Puro: el guardado en disco lo
-- hace quien lo usa con to_text / from_text. No guarda IP ni ningún otro dato personal.
--
-- Formato (una línea por jugador, sin ejecutar nada):
--   version=1
--   player=<id> <token de 32 hex> <nombre>
local Net = require("src.data.net")
local Identity = require("src.net.identity")
local Settings = require("src.settings")

local M = {}
M.__index = M

-- bytes(n): fuente de bytes para los tokens (por defecto, la del sistema).
function M.new(bytes)
    return setmetatable({ bytes = bytes, by_id = {}, keys = {}, count = 0, next_id = 1 }, M)
end

-- Comprueba un nombre para el jugador `owner` (o nil si es nuevo). Devuelve el nombre o nil y el código.
function M:check_name(raw, owner)
    local name, code = Identity.check_name(raw)
    if not name then return nil, code end
    local holder = self.keys[Identity.name_key(name)]
    if holder and holder ~= owner then return nil, "name_taken" end
    return name
end

local function add(self, player)
    self.by_id[player.id] = player
    self.keys[Identity.name_key(player.name)] = player.id
    self.count = self.count + 1
    if player.id >= self.next_id then self.next_id = player.id + 1 end
end

-- Registra un jugador nuevo. Devuelve { id, token, name } o nil y el código de error.
function M:register(raw_name, max_players)
    if self.count >= (max_players or math.huge) then return nil, "full" end
    local name, code = self:check_name(raw_name, nil)
    if not name then return nil, code end
    local player = { id = self.next_id, token = Identity.new_token(self.bytes), name = name }
    add(self, player)
    return player
end

-- Quita un jugador (si no se pudo guardar el registro).
function M:remove(id)
    local p = self.by_id[id]
    if not p then return end
    self.by_id[id] = nil
    self.keys[Identity.name_key(p.name)] = nil
    self.count = self.count - 1
end

-- El jugador de ese id si el token coincide; si no, nil.
function M:login(id, token)
    local p = self.by_id[id]
    if p and Identity.valid_token(token) and p.token == token then return p end
    return nil
end

-- Cambia el nombre de un jugador. Devuelve el nombre nuevo o nil y el código de error.
function M:rename(id, raw_name)
    local p = self.by_id[id]
    if not p then return nil, "not_logged" end
    local name, code = self:check_name(raw_name, id)
    if not name then return nil, code end
    self.keys[Identity.name_key(p.name)] = nil
    p.name = name
    self.keys[Identity.name_key(name)] = id
    return name
end

function M:to_text()
    local ids = {}
    for id in pairs(self.by_id) do ids[#ids + 1] = id end
    table.sort(ids)
    local lines = { "version=1" }
    for _, id in ipairs(ids) do
        local p = self.by_id[id]
        lines[#lines + 1] = string.format("player=%d %s %s", p.id, p.token, p.name)
    end
    return table.concat(lines, "\n") .. "\n"
end

-- Lee el texto guardado. Devuelve el objeto o nil y el motivo: un archivo dudoso no se lee a
-- medias (el servidor no arranca y no lo pisa).
function M.from_text(text, bytes)
    local self = M.new(bytes)
    if text == nil or text == "" then return self end
    local first = true
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r$", "")
        if line ~= "" then
            if first then
                if line ~= "version=1" then return nil, "versión no reconocida" end
                first = false
            else
                local id, token, name = line:match("^player=(%d+) (%x+) (.+)$")
                if not id or #id > 9 or #token ~= Net.token_len or not Settings.valid_name(name) then
                    return nil, "línea no válida: " .. line:sub(1, 20)
                end
                id = tonumber(id)
                if self.by_id[id] or self.keys[Identity.name_key(name)] then return nil, "jugador repetido" end
                add(self, { id = id, token = token, name = name })
            end
        end
    end
    if first then return nil, "sin versión" end
    return self
end

return M
