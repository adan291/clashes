-- La Mesa de práctica abre todas las armas (D-179): es para probar. Los otros modos siguen
-- pidiendo la racha. Guardado temporal: no toca el progreso real.
local t = require("tests.t")
local Save = require("src.save")
local Select = require("src.ui.select")
local Weapons = require("src.data.weapons")

local S = {}

local TMP = "test_practica_sin_bloqueos_tmp.txt"

local function with_tmp(content, f)
    love.filesystem.remove(TMP)
    if content then assert(love.filesystem.write(TMP, content)) end
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

function S.test_practica_sin_racha_abre_todas_las_armas()
    with_tmp(nil, function()
        Select:enter(1, nil, "practice")
        for _, x in ipairs(Select:tiles()) do t.eq(x.locked, false, x.id) end
        for _, id in ipairs(Weapons.order) do t.truthy(Select:set_weapon(id), id) end
        t.eq(Select.weapon, Weapons.order[#Weapons.order])
    end)
end

function S.test_racha_sin_mejor_racha_sigue_bloqueada()
    with_tmp(nil, function()
        Select:enter(1, nil, "pve")
        local locked = 0
        for _, x in ipairs(Select:tiles()) do
            if x.locked then locked = locked + 1 end
        end
        t.truthy(locked > 0, "hay armas bloqueadas fuera de la práctica")
        for _, id in ipairs(Weapons.order) do
            if (Weapons[id].unlock_streak or 0) > 0 then t.eq(Select:set_weapon(id), false, id) end
        end
    end)
end

-- Un arma elegida en la práctica no se cuela bloqueada en la racha.
function S.test_arma_de_practica_no_abre_la_racha()
    with_tmp(nil, function()
        local locked_id
        for _, id in ipairs(Weapons.order) do
            if (Weapons[id].unlock_streak or 0) > 0 then locked_id = id end
        end
        Select:enter(1, locked_id, "pve")
        t.eq(Select.weapon, Weapons.default)
    end)
end

return S
