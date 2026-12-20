-- Ejecutor de pruebas: carga tests/test_*.lua y ejecuta cada función test_* en orden alfabético.
-- Un archivo que no carga o no devuelve una tabla cuenta como fallo.
local R = {}

local function sorted_keys(tbl)
    local keys = {}
    for k, v in pairs(tbl) do
        if type(k) == "string" and k:sub(1, 5) == "test_" and type(v) == "function" then
            keys[#keys + 1] = k
        end
    end
    table.sort(keys)
    return keys
end

function R.run_all()
    local files = {}
    for _, name in ipairs(love.filesystem.getDirectoryItems("tests")) do
        if name:match("^test_.+%.lua$") then files[#files + 1] = name end
    end
    table.sort(files)
    -- Spec 014 tarea 3: las pruebas de cada bala leen los números con los nombres de antes.
    require("tests.bullet_fields").install()
    -- Spec 014 tarea 4: las pruebas de cada rasgo leen sus números con los nombres de antes.
    require("tests.trait_fields").install()

    -- Las pantallas guardan fotos al ganar: que las pruebas no ensucien las del jugador.
    local Photos = require("src.photos")
    local photos_tmp = "photos_test_run.txt"
    love.filesystem.remove(photos_tmp)
    Photos.set_file(photos_tmp)
    -- Lo mismo con la red local (dirección, id y token del jugador).
    local Save = require("src.save")
    local net_tmp = "net_test_run.txt"
    love.filesystem.remove(net_tmp)
    Save.set_net_file(net_tmp)
    require("src.net.online").reset()
    -- Y con el progreso (la selección guarda la última elección, Spec 013 R6.1): cada prueba
    -- empieza con un guardado vacío propio, salvo que ella misma elija otro archivo.
    local save_tmp = "best_test_run.txt"

    local passed, failed, waiting = 0, 0, 0
    for _, file in ipairs(files) do
        local module = "tests." .. file:gsub("%.lua$", "")
        local ok, suite = pcall(require, module)
        if not ok or type(suite) ~= "table" then
            failed = failed + 1
            print("FALLO " .. file .. ": no carga: " .. tostring(suite))
        else
            -- Datos fijos de mecánica (tests/fixtures.lua): se aplican por archivo y se restauran.
            local restore = require("tests.fixtures").apply(suite.FIXTURE)
            for _, name in ipairs(sorted_keys(suite)) do
                love.filesystem.remove(save_tmp)
                Save.set_file(save_tmp)
                local ok_case, err = pcall(suite[name])
                -- Spec 015 tarea 3: una prueba en PENDIENTE reproduce un fallo conocido. Debe fallar con
                -- el mensaje que indica su entrada ({ tarea, mensaje }) hasta la tarea que lo arregla; si
                -- pasa, hay que quitarla de la lista (activarla); si falla por otra causa, es un fallo.
                local pending = suite.PENDIENTE and suite.PENDIENTE[name]
                if pending then
                    if ok_case then
                        failed = failed + 1
                        print("FALLO " .. file .. " " .. name .. ": ya pasa; quitarla de PENDIENTE (" .. pending.tarea .. ")")
                    elseif not tostring(err):find(pending.mensaje, 1, true) then
                        failed = failed + 1
                        print("FALLO " .. file .. " " .. name .. ": falla por otra causa que la esperada (" .. pending.mensaje .. "): " .. tostring(err))
                    else
                        waiting = waiting + 1
                    end                elseif ok_case then
                    passed = passed + 1
                else
                    failed = failed + 1
                    print("FALLO " .. file .. " " .. name .. ": " .. tostring(err))
                end
            end
            restore()
        end
    end

    Photos.set_file()
    love.filesystem.remove(photos_tmp)
    require("src.net.online").reset()
    Save.set_net_file()
    love.filesystem.remove(net_tmp)
    Save.set_file()
    love.filesystem.remove(save_tmp)

    if waiting > 0 then print(string.format("Pendientes (fallan a propósito hasta su tarea): %d", waiting)) end
    print(string.format("Pruebas: %d correctas, %d fallidas, %d archivos", passed, failed, #files))
    return failed
end

return R
