-- Desafío del día (Spec 007 R3.3). Reglas puras: la fecha la pasa quien llama (no lee el reloj).
--
--   local d = Daily.from_date(año, mes, día)
--   -- d = { seed, character, weapon, condition, date = { año, mes, día } }
--   local run = Run.new(d.character, d.weapon, d.seed, "daily")
--
-- La misma fecha da siempre lo mismo; fechas distintas dan semillas distintas. Personaje, arma y
-- condición del duelo 1 salen de un generador con esa semilla (Daily.from_seed), así que Run.new
-- en modo "daily" puede recalcular la condición solo con la semilla. Datos en src/data/daily.lua.
local Rng = require("src.rules.rng")
local Data = require("src.data.daily")

local M = {}

local function days_in(year, month)
    local days = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
    local leap = (year % 4 == 0 and year % 100 ~= 0) or year % 400 == 0
    return (month == 2 and leap) and 29 or days[month]
end

-- Semilla de una fecha: año*10000 + mes*100 + día (20261210). Error si la fecha no existe.
function M.seed_of(year, month, day)
    for _, v in ipairs({ year, month, day }) do
        if type(v) ~= "number" or v % 1 ~= 0 then error("fecha no válida", 2) end
    end
    if year < Data.year_min or year > Data.year_max or month < 1 or month > 12
        or day < 1 or day > days_in(year, month) then
        error(("fecha no válida: %d-%d-%d"):format(year, month, day), 2)
    end
    return year * 10000 + month * 100 + day
end

-- Personaje, arma y condición del duelo 1 que salen de una semilla (tres tiradas, en ese orden).
function M.from_seed(seed)
    local rng = Rng.new(seed)
    return {
        seed = seed,
        character = Data.characters[rng:random(#Data.characters)],
        weapon = Data.weapons[rng:random(#Data.weapons)],
        condition = Data.conditions[rng:random(#Data.conditions)],
    }
end

function M.is_condition(id)
    for _, c in ipairs(Data.conditions) do
        if c == id then return true end
    end
    return false
end

function M.from_date(year, month, day)
    local d = M.from_seed(M.seed_of(year, month, day))
    d.date = { year, month, day }
    return d
end

-- Un intento al día (R3.3). El registro guardado (src/save.lua, daily.<clave>=N) es
--   { date = semilla de la fecha, streak = racha lograda, done = 1 si terminó }
-- El intento cuenta al terminar el primer duelo (Spec 008 R2.3): abandonar antes no lo gasta;
-- dejarlo después lo gasta (si no, bastaría con salir para repetir). Funciones puras: devuelven un
-- registro nuevo.

-- ¿Se puede jugar hoy? (no hay intento con esa fecha)
function M.can_play(record, seed)
    return not record or record.date ~= seed
end

function M.start(seed)
    return { date = seed, streak = 0, done = 0 }
end

-- Resultado al terminar. Si el registro es de otra fecha (otro día empezado después), no cambia.
function M.finish(record, seed, streak)
    if not record or record.date ~= seed then return record end
    return { date = seed, streak = streak, done = 1 }
end

return M
