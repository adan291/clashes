-- Prueba de determinismo entre sistemas (Spec 011 R1.5, tarea 2).
-- Juega partidas del bot (el mismo bucle que Bot.play_run en PvE) y resume cada una en una línea:
-- personaje, arma, semilla, racha, resultado, salud final, disparos, duelos, el estado final del
-- generador de la partida y un md5 de todos los eventos. Añade líneas con salidas crudas de
-- love.math.newRandomGenerator. Las líneas que empiezan por "#" describen el sistema y no se comparan.
-- Usa love.math y love.data (sin love.graphics/audio/window): corre sin pantalla.
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")

local M = {}

-- Números con 17 cifras significativas: un redondeo distinto entre sistemas se nota.
local function num(v)
    if v == math.floor(v) and math.abs(v) < 2 ^ 53 then return string.format("%d", v) end
    return string.format("%.17g", v)
end

-- Serializa un valor con las claves ordenadas (pairs no tiene orden fijo). Las tablas ya vistas se
-- marcan para no entrar en ciclos; las funciones y datos de usuario solo dejan su tipo.
local function ser(v, out, seen)
    local t = type(v)
    if t == "number" then out[#out + 1] = num(v)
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

local function md5(s)
    return love.data.encode("string", "hex", love.data.hash("md5", s))
end

-- Resumen de una partida. El hash se encadena por bloque de eventos: md5(hash anterior .. bloque).
function M.play(character_id, weapon_id, seed)
    local run = Run.new(character_id, weapon_id, seed)
    local hash, shots = "", 0
    local function eat(list)
        local out = {}
        for _, e in ipairs(list) do
            if e.type == "fire" and e.who == "player" then shots = shots + 1 end
            ser(e, out, {})
            out[#out + 1] = "\n"
        end
        hash = md5(hash .. table.concat(out))
    end
    eat(Bot.load_and_spin(run))
    local duels, guard = 1, 0
    while run.phase ~= "over" do
        guard = guard + 1
        if guard > 1000 then error("la partida del bot no termina") end
        eat(Bot.play_duel(run.duel))
        run:finish_duel()
        Bot.choose_event(run)
        if run.phase == "reward" then
            Bot.choose_reward(run)
            duels = duels + 1
            eat(Bot.load_and_spin(run))
        end
    end
    return string.format("partida %s %s %d racha=%d resultado=%s salud=%s disparos=%d duelos=%d rng=%s eventos=%s",
        character_id, weapon_id, seed, run.streak, tostring(run.result), num(run.hp), shots, duels,
        md5(run.rng:get_state()), hash)
end

-- Salidas crudas del generador para unas semillas fijas (incluye semillas grandes y la de un duelo).
M.RAW_SEEDS = { 0, 1, 2, 42, 7919, 123456789, 999999999, 2 ^ 40 + 3 }
function M.raw_lines()
    local lines = {}
    for _, s in ipairs(M.RAW_SEEDS) do
        local g = love.math.newRandomGenerator(s)
        local out = { "generador " .. num(s) .. " estado0=" .. g:getState() }
        for _ = 1, 4 do out[#out + 1] = "r=" .. num(g:random()) end
        for _ = 1, 4 do out[#out + 1] = "r6=" .. num(g:random(6)) end
        for _ = 1, 4 do out[#out + 1] = "r1e9=" .. num(g:random(1000000000)) end
        for _ = 1, 2 do out[#out + 1] = "rr=" .. num(g:random(-50, 50)) end
        out[#out + 1] = "estado=" .. g:getState()
        lines[#lines + 1] = table.concat(out, " ")
        -- randomNormal usa log, sqrt y cos de la biblioteca del sistema: va aparte porque el juego
        -- no lo usa (src/rules/rng.lua solo da random(n)); si solo difiere esta línea, no afecta.
        local normal = { "normal " .. num(s) }
        for _ = 1, 3 do normal[#normal + 1] = "n=" .. num(g:randomNormal()) end
        lines[#lines + 1] = table.concat(normal, " ")
    end
    return lines
end

-- Todas las líneas: cabecera (#), generador y n partidas por personaje y arma (semillas 1..n).
function M.lines(n)
    local major, minor, rev = love.getVersion()
    local lines = {
        string.format("# Revolver determinismo: LOVE %d.%d.%d, %s, %s, %s", major, minor, rev,
            love.system and love.system.getOS() or "?", jit and jit.version or _VERSION, jit and jit.arch or "?"),
        string.format("# %d partidas por personaje y arma", n),
    }
    for _, l in ipairs(M.raw_lines()) do lines[#lines + 1] = l end
    for _, wid in ipairs(Weapons.order) do
        for _, cid in ipairs(Characters.sim_order) do
            for seed = 1, n do lines[#lines + 1] = M.play(cid, wid, seed) end
        end
    end
    return lines
end

-- Huella de todas las líneas que se comparan (sin la cabecera).
function M.digest(lines)
    local body = {}
    for _, l in ipairs(lines) do
        if l:sub(1, 1) ~= "#" then body[#body + 1] = l end
    end
    return md5(table.concat(body, "\n"))
end

return M
