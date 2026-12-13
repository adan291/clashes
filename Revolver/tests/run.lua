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

    local passed, failed = 0, 0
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
                local ok_case, err = pcall(suite[name])
                if ok_case then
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

    print(string.format("Pruebas: %d correctas, %d fallidas, %d archivos", passed, failed, #files))
    return failed
end

return R
