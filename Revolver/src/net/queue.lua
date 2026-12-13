-- Cola de emparejamiento del directo (Spec 011 R5.1). Pura: sin red ni reloj propio.
-- Cada entrada tiene una clave (la conexión), un grupo (el jugador: no se empareja contigo
-- mismo), una puntuación (mejor racha PvP) y el momento en que entró.
-- La tolerancia crece con la espera: range + una por cada step_secs. Una pareja vale si la
-- diferencia cabe en la tolerancia de cualquiera de los dos.
-- Nadie sale de la cola por tiempo: `due_offers` solo avisa de quién lleva wait_secs esperando
-- para que se le ofrezca una foto; seguir esperando (`wait`) reinicia ese aviso.
local M = {}
M.__index = M

-- opts: range, step_secs, wait_secs.
function M.new(opts)
    return setmetatable({ opts = opts, list = {} }, M)
end

function M:index(key)
    for i, e in ipairs(self.list) do
        if e.key == key then return i end
    end
end

function M:has(key) return self:index(key) ~= nil end
function M:size() return #self.list end

-- Devuelve false si la clave ya estaba.
function M:add(key, group, rating, now)
    if self:has(key) then return false end
    self.list[#self.list + 1] = { key = key, group = group, rating = rating, since = now, offer_at = now,
        offered = false }
    return true
end

function M:remove(key)
    local i = self:index(key)
    if i then table.remove(self.list, i) end
    return i ~= nil
end

function M:tolerance(e, now)
    return self.opts.range + math.floor(math.max(0, now - e.since) / self.opts.step_secs)
end

-- Seguir esperando tras la oferta. Devuelve false si no estaba en la cola.
function M:wait(key, now)
    local i = self:index(key)
    if not i then return false end
    local e = self.list[i]
    e.offer_at, e.offered = now, false
    return true
end

-- Empareja lo que se pueda: de más antiguo a más nuevo, cada uno con el rival de puntuación más
-- cercana (a igualdad, el más antiguo). Quita a los emparejados y devuelve { { a, b } } con las
-- entradas completas.
function M:match(now)
    local pairs_out = {}
    local i = 1
    while i <= #self.list do
        local a = self.list[i]
        local best, best_j, best_diff
        for j = i + 1, #self.list do
            local b = self.list[j]
            if b.group ~= a.group then
                local diff = math.abs(a.rating - b.rating)
                if diff <= math.max(self:tolerance(a, now), self:tolerance(b, now))
                    and (not best_diff or diff < best_diff) then
                    best, best_j, best_diff = b, j, diff
                end
            end
        end
        if best then
            table.remove(self.list, best_j)
            table.remove(self.list, i)
            pairs_out[#pairs_out + 1] = { a = a, b = best }
        else
            i = i + 1
        end
    end
    return pairs_out
end

-- Claves a las que toca ofrecer una foto (llevan wait_secs sin oferta). Cada una se avisa una vez
-- hasta que vuelva a esperar. Devuelve { { key, waited } }.
function M:due_offers(now)
    local out = {}
    for _, e in ipairs(self.list) do
        if not e.offered and now - e.offer_at >= self.opts.wait_secs then
            e.offered = true
            out[#out + 1] = { key = e.key, waited = math.floor(now - e.since) }
        end
    end
    return out
end

return M
