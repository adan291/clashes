-- Escritura segura en disco del servidor (Spec 011 R2.3): se escribe un archivo temporal completo y
-- luego se renombra sobre el definitivo. Si el sistema no deja renombrar sobre un archivo que
-- existe (Windows), se borra el viejo y se renombra; si el proceso muere en medio, queda el
-- temporal completo y `read` lo usa. Los datos están en la carpeta de guardado de LÖVE.
local M = {}

-- dir: subcarpeta de la carpeta de guardado (server.cfg: data_dir).
function M.disk(dir)
    local store = {}

    local function real_path(name)
        return love.filesystem.getSaveDirectory() .. "/" .. dir .. "/" .. name
    end

    -- Contenido de `name`, o el de su temporal si el definitivo falta; nil si no hay nada.
    function store.read(name)
        local rel = dir .. "/" .. name
        if love.filesystem.getInfo(rel, "file") then return love.filesystem.read(rel) end
        if love.filesystem.getInfo(rel .. ".tmp", "file") then return love.filesystem.read(rel .. ".tmp") end
        return nil
    end

    -- true, o false y el motivo.
    function store.write(name, text)
        love.filesystem.createDirectory(dir)
        local path = real_path(name)
        local tmp = path .. ".tmp"
        local f = io.open(tmp, "wb")
        if not f then
            -- Ruta que io no abre (p. ej. caracteres no ASCII en Windows): escritura directa de LÖVE.
            local ok, err = love.filesystem.write(dir .. "/" .. name, text)
            if not ok then return false, tostring(err) end
            return true
        end
        local ok_w = f:write(text)
        f:close()
        if not ok_w then
            os.remove(tmp)
            return false, "no se pudo escribir " .. name
        end
        if not os.rename(tmp, path) then
            os.remove(path)
            local ok_r, err = os.rename(tmp, path)
            if not ok_r then return false, "no se pudo renombrar " .. name .. ": " .. tostring(err) end
        end
        return true
    end

    function store.remove(name)
        love.filesystem.remove(dir .. "/" .. name)
        love.filesystem.remove(dir .. "/" .. name .. ".tmp")
    end

    return store
end

return M
