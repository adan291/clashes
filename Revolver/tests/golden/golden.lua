-- Huella de la linea base (Spec 014 R7.1). Juega K partidas del bot por cada combinacion
-- personaje-arma con semillas fijas y guarda, por duelo, una suma de comprobacion de cada evento.
-- La huella vive en tests/golden/huella.txt. Se regenera solo a proposito: `--golden write`.
-- Duelo n de una partida = los eventos de su carga y giro inicial (Bot.load_and_spin) mas los de
-- su juego (Bot.play_duel). Los eventos que dependen de las reglas son los unicos que cuentan:
-- la eleccion de recompensas y eventos del camino influye porque cambia el azar y las balas.
-- Usa solo reglas (sin love.graphics/audio/window).
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local M = {}
M.SEEDS = 5 -- K partidas por combinacion (semillas 1..K)
M.FILE = "tests/golden/huella.txt"
local MOD = 4294967296
-- Serializa un valor con las claves ordenadas (pairs no tiene orden fijo).
local function ser(v, out, seen)
    local t = type(v)
    if t == "number" then
        if v == math.floor(v) and math.abs(v) < 2 ^ 53 then out[#out + 1] = string.format("%d", v)
        else out[#out + 1] = string.format("%.17g", v) end
    elseif t == "string" then out[#out + 1] = string.format("%q", v)
    elseif t == "boolean" or t == "nil" then out[#out + 1] = tostring(v)
    elseif t == "table" then
        if seen[v] then out[#out + 1] = "<ciclo>" return end
        seen[v] = true
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b)
            local ta, tb = type(a), type(b)
            if ta ~= tb then return ta < tb end
            if ta == "number" or ta == "string" then return a < b end
            return false
        end)
        out[#out + 1] = "{"
        for _, k in ipairs(keys) do
            ser(k, out, seen)
            out[#out + 1] = "="
            ser(v[k], out, seen)
            out[#out + 1] = ","
        end
        out[#out + 1] = "}"
        seen[v] = nil
    else
        out[#out + 1] = "<" .. t .. ">"
    end
end
function M.dump(event)
    local out = {}
    ser(event, out, {})
    return table.concat(out)
end
-- Suma de comprobacion sencilla en Lua puro (polinomial mod 2^32; h * 31 no pasa de 2^37).
local function sum(s)
    local h = 7
    for i = 1, #s do h = (h * 31 + s:byte(i)) % MOD end
    return h
end
local function hex6(n) return string.format("%06x", n % 16777216) end
-- Juega una partida y devuelve { id, duels = { { n, sums = {hex6...}, sum, dumps = {...} } }, final }.
function M.play(character_id, weapon_id, seed)
    local run = Run.new(character_id, weapon_id, seed)
    local game = { id = string.format("%s %s %d", character_id, weapon_id, seed), duels = {} }
    local cur
    local function open()
        cur = { sums = {}, dumps = {}, total = 7 }
        game.duels[#game.duels + 1] = cur
    end
    local function eat(list)
        for _, e in ipairs(list) do
            local d = M.dump(e)
            local s = sum(d)
            cur.sums[#cur.sums + 1] = hex6(s)
            cur.dumps[#cur.dumps + 1] = d
            cur.total = (cur.total * 31 + s) % MOD
        end
    end
    open()
    eat(Bot.load_and_spin(run))
    local guard = 0
    while run.phase ~= "over" do
        guard = guard + 1
        if guard > 1000 then error("la partida del bot no termina") end
        eat(Bot.play_duel(run.duel))
        run:finish_duel()
        Bot.choose_event(run)
        if run.phase == "reward" then
            Bot.choose_reward(run)
            open()
            eat(Bot.load_and_spin(run))
        end
    end
    game.final = string.format("racha=%d resultado=%s salud=%s", run.streak, tostring(run.result), tostring(run.hp))
    return game
end
-- Racha del modo Al azar (Spec 017, D-205): el bot elige y juega los dos lados con la semilla y el arma
-- dadas, hasta perder o hasta M.AZAR_CAP victorias. Cada duelo cuenta sus eventos de elección (del rival y
-- del jugador), de carga y de juego. Id: "azar <arma> <semilla>".
M.AZAR_SEEDS = 1 -- una racha por arma
M.AZAR_CAP = 4
function M.play_azar(weapon_id, seed)
    local Azar = require("src.rules.azar")
    local a = Azar.new(seed, { weapon = weapon_id })
    local game = { id = string.format("azar %s %d", weapon_id, seed), duels = {} }
    local cur
    local function open()
        cur = { sums = {}, dumps = {}, total = 7 }
        game.duels[#game.duels + 1] = cur
    end
    local function eat(list)
        for _, e in ipairs(list) do
            local d = M.dump(e)
            local s = sum(d)
            cur.sums[#cur.sums + 1] = hex6(s)
            cur.dumps[#cur.dumps + 1] = d
            cur.total = (cur.total * 31 + s) % MOD
        end
    end
    while not a.over and a.streak < M.AZAR_CAP do
        open()
        eat(a.opening)
        while not a.draft.done do
            eat(assert(a:pick(Bot.draft_pick(a.draft, "player", a.player, a.weapon))))
        end
        local run = a:start_duel()
        eat(Bot.load_and_spin(run))
        eat(Bot.play_duel(run.duel))
        run:finish_duel()
        a:finish(run)
    end
    game.final = string.format("racha=%d resultado=%s", a.streak, a.over and "lost" or "cap")
    return game
end
-- Todas las partidas, en el orden de Weapons.order y Characters.sim_order, y al final las rachas al azar.
function M.play_all(k)
    local games = {}
    for _, wid in ipairs(Weapons.order) do
        for _, cid in ipairs(Characters.sim_order) do
            for seed = 1, k or M.SEEDS do games[#games + 1] = M.play(cid, wid, seed) end
        end
    end
    for _, wid in ipairs(Weapons.order) do
        for seed = 1, M.AZAR_SEEDS do games[#games + 1] = M.play_azar(wid, seed) end
    end
    return games
end
-- Texto de la huella: por partida una linea "partida" (resumen) y una "duelo" por duelo con la suma
-- de cada evento. Las lineas que empiezan por "#" son comentarios.
function M.format(games)
    local lines = {
        "# Huella de la linea base (Spec 014 R7.1). No editar a mano: usar --golden write.",
        string.format("# %d partidas del bot (%d por combinacion personaje-arma)", #games, M.SEEDS),
    }
    for _, g in ipairs(games) do
        local n = 0
        for _, d in ipairs(g.duels) do n = n + #d.sums end
        lines[#lines + 1] = string.format("partida %s duelos=%d eventos=%d %s", g.id, #g.duels, n, g.final)
        for i, d in ipairs(g.duels) do
            lines[#lines + 1] = string.format("duelo %d n=%d suma=%08x %s", i, #d.sums, d.total, table.concat(d.sums, ","))
        end
    end
    return table.concat(lines, "\n") .. "\n"
end
-- Lee el texto de una huella a { partidas = { {id, header, duels = { {n, total, sums} } } } }.
function M.parse(text)
    local games, cur = {}, nil
    for line in text:gmatch("[^\r\n]+") do
        if line:sub(1, 1) ~= "#" then
            local id, rest = line:match("^partida (%S+ %S+ %d+) (.*)$")
            if id then
                cur = { id = id, header = rest, duels = {} }
                games[#games + 1] = cur
            else
                local i, n, total, sums = line:match("^duelo (%d+) n=(%d+) suma=(%x+) ?(.*)$")
                assert(i and cur, "linea de huella no valida: " .. line)
                local list = {}
                for s in sums:gmatch("[^,]+") do list[#list + 1] = s end
                cur.duels[#cur.duels + 1] = { n = tonumber(n), total = total, sums = list }
            end
        end
    end
    return games
end
-- Compara partidas jugadas con la huella guardada. Devuelve nil si son iguales o un mensaje con la
-- primera diferencia: partida, duelo y evento (con el volcado completo del evento obtenido).
function M.compare(games, expected)
    if #games ~= #expected then
        return string.format("hay %d partidas y la huella guarda %d", #games, #expected)
    end
    for gi, g in ipairs(games) do
        local x = expected[gi]
        if g.id ~= x.id then return string.format("partida %d: es %q y la huella tiene %q", gi, g.id, x.id) end
        for di = 1, math.max(#g.duels, #x.duels) do
            local d, xd = g.duels[di], x.duels[di]
            if not d then return string.format("partida %s, duelo %d: la huella lo tiene y ahora no existe", g.id, di) end
            if not xd then return string.format("partida %s, duelo %d: ahora existe y la huella no lo tiene", g.id, di) end
            for ei = 1, math.max(#d.sums, #xd.sums) do
                if d.sums[ei] ~= xd.sums[ei] then
                    local what = d.dumps[ei] and ("evento obtenido: " .. d.dumps[ei]) or "ya no hay mas eventos"
                    return string.format("partida %s, duelo %d, evento %d: suma esperada %s, obtenida %s; %s",
                        g.id, di, ei, tostring(xd.sums[ei]), tostring(d.sums[ei]), what)
                end
            end
        end
        local n = 0
        for _, d in ipairs(g.duels) do n = n + #d.sums end
        local header = string.format("duelos=%d eventos=%d %s", #g.duels, n, g.final)
        if header ~= x.header then
            return string.format("partida %s: el resultado final cambia: esperado %q, obtenido %q", g.id, x.header, header)
        end
    end
    return nil
end
function M.path()
    return love.filesystem.getSource() .. "/" .. M.FILE
end
-- Escribe la huella en el repositorio (io.open: love.filesystem solo escribe en la carpeta de guardado).
function M.write()
    local text = M.format(M.play_all())
    local f = assert(io.open(M.path(), "wb"))
    f:write(text)
    f:close()
    return text
end
function M.read()
    local text = love.filesystem.read(M.FILE)
    assert(text, "falta " .. M.FILE .. ": generala con --golden write")
    return M.parse(text)
end
return M
