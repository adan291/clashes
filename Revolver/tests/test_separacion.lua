-- La lógica está separada de los datos (Spec 014 R5.8): src/rules/duel.lua, bullets.lua y combos.lua
-- no nombran entre comillas ningún id de bala, arma ni personaje de src/data/. Los comentarios no cuentan.
local t = require("tests.t")
local Bullets = require("src.data.bullets")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")

local S = {}

local FILES = { "src/rules/duel.lua", "src/rules/bullets.lua", "src/rules/combos.lua" }

-- Código Lua sin comentarios (--, --[[ ]] y --[==[ ]==]); los textos entre comillas se conservan.
local function strip_comments(src)
    local out, i, n = {}, 1, #src
    while i <= n do
        local c = src:sub(i, i)
        if c == '"' or c == "'" then
            local j = i + 1
            while j <= n do
                local d = src:sub(j, j)
                if d == "\\" then j = j + 1 elseif d == c or d == "\n" then break end
                j = j + 1
            end
            out[#out + 1] = src:sub(i, j)
            i = j + 1
        elseif src:sub(i, i + 1) == "--" then
            local eq = src:match("^%[(=*)%[", i + 2)
            if eq then
                local _, e = src:find("]" .. eq .. "]", i + 4 + #eq, true)
                i = (e or n) + 1
            else
                local e = src:find("\n", i, true)
                i = e or n + 1
            end
        elseif c == "[" and src:match("^%[=*%[", i) then
            local eq = src:match("^%[(=*)%[", i)
            local _, e = src:find("]" .. eq .. "]", i + 2 + #eq, true)
            out[#out + 1] = src:sub(i, e or n)
            i = (e or n) + 1
        else
            out[#out + 1] = c
            i = i + 1
        end
    end
    return table.concat(out)
end

local function ids()
    local list = {}
    for id in pairs(Bullets) do list[#list + 1] = id end
    for _, id in ipairs(Weapons.order) do list[#list + 1] = id end
    local seen = {}
    for _, group in ipairs({ Characters.order, Characters.locked or {}, Characters.sim_order }) do
        for _, id in ipairs(group) do
            if not seen[id] then seen[id] = true; list[#list + 1] = id end
        end
    end
    table.sort(list)
    return list
end

-- Ids entre comillas en el código (sin comentarios), como "archivo: id".
local function named(path, code, list)
    local found = {}
    for _, id in ipairs(list) do
        if code:find('"' .. id .. '"', 1, true) or code:find("'" .. id .. "'", 1, true) then
            found[#found + 1] = path .. ": " .. id
        end
    end
    return found
end

function S.test_las_reglas_no_nombran_ids_de_los_datos()
    local list = ids()
    t.truthy(#list >= 20, "ids de balas, armas y personajes")
    local found = {}
    for _, path in ipairs(FILES) do
        local src = love.filesystem.read(path)
        t.truthy(src, "se lee " .. path)
        for _, f in ipairs(named(path, strip_comments(src), list)) do found[#found + 1] = f end
    end
    t.eq(table.concat(found, ", "), "", "ids de src/data/ en las reglas")
end

-- La prueba encuentra un id en el código y no en un comentario.
function S.test_la_busqueda_ve_el_codigo_y_no_los_comentarios()
    local list = { "plomo", "fuego", "gatling" }
    local code = table.concat({
        'local a = "plomo" -- "fuego"',
        "--[[ 'gatling' ]] local b = 1",
        "--[==[ \"gatling\" ]==]",
        'local s = "--" .. x -- no es comentario el texto',
    }, "\n")
    local found = named("x", strip_comments(code), list)
    t.eq(table.concat(found, ","), "x: plomo")
    t.eq(#named("x", strip_comments("local c = 'fuego'"), list), 1, "con comillas simples")
end

return S
