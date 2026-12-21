-- Mejor racha guardada (Spec 004, tarea 7, R6). Usa un archivo temporal en la carpeta de
-- guardado y lo borra al terminar; el archivo real (best.txt) no se toca.
local T = require("tests.t")
local Save = require("src.save")

local S = {}

local TMP = "test_save_tmp.txt"

-- Ejecuta f con el archivo temporal limpio y deja todo como estaba aunque f falle.
local function with_tmp(f, content)
    love.filesystem.remove(TMP)
    if content then assert(love.filesystem.write(TMP, content)) end
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

local function count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

function S.test_archivo_inexistente_da_tabla_vacia()
    with_tmp(function()
        local best = Save.load_best()
        T.eq(type(best), "table", "tipo")
        T.eq(count(best), 0, "vacía")
    end)
end

function S.test_guardar_y_cargar()
    with_tmp(function()
        T.eq(Save.save_best("chico", 4), true, "nueva mejor")
        T.eq(Save.load_best().chico, 4, "cargada")
        T.eq(love.filesystem.read(TMP), "version=5\nbest.chico=4\n", "formato")
    end)
end

function S.test_solo_sube_si_es_mayor()
    with_tmp(function()
        T.eq(Save.save_best("tahur", 5), true, "primera")
        T.eq(Save.save_best("tahur", 3), false, "menor")
        T.eq(Save.save_best("tahur", 5), false, "igual")
        T.eq(Save.load_best().tahur, 5, "sigue 5")
        T.eq(Save.save_best("tahur", 6), true, "mayor")
        T.eq(Save.load_best().tahur, 6, "sube a 6")
    end)
end

function S.test_racha_cero_sin_marca_no_es_mejor()
    with_tmp(function()
        T.eq(Save.save_best("viuda", 0), false, "0 no es marca")
        T.eq(Save.load_best().viuda, nil, "sin entrada")
    end)
end

function S.test_varios_personajes()
    with_tmp(function()
        Save.save_best("chico", 2)
        Save.save_best("tahur", 7)
        Save.save_best("predicador", 1)
        Save.save_best("chico", 3)
        local best = Save.load_best()
        T.eq(best.chico, 3, "chico")
        T.eq(best.tahur, 7, "tahur")
        T.eq(best.predicador, 1, "predicador")
        T.eq(count(best), 3, "tres")
    end)
end

function S.test_archivo_danado_se_ignora()
    local bad = {
        "",
        "basura sin sentido \0\1\2",
        "return {chico = 9}",
        "version=6\nbest.chico=4\n",
        "version=4\nequipped.hat=hat_bombin\n",
        "version=3\nequipped.chico.hat=hat_bombin\n",
        "version=4\nequipped.chico.hat=9x\n",
        "version=4\nlast.otro=chico\n",
        "version=3\nlast.character=chico\n",
        "version=2\nchico=4\n",
        "version=2\nopt.scale=3\n",
        "version=2\nname=Billy\n",
        "version=3\nname=ab\n",
        "version=3\nname=Bi-lly\n",
        "version=3\nname=Billy\nname=Otro\n",
        "version=3\nstats.games=-1\n",
        "version=3\npvp.otra=2\n",
        "version=3\ndaily.date=hoy\n",
        "version=2\nbest.chico=2\nbest.chico=5\n",
        "version=2\nunlocked.hat_x=2\n",
        "version=2\nequipped.hat=9x\n",
        "version=2\nextra.hat=1\n",
        "version=1\nbest.chico=2\n",
        "chico=4\nversion=1\n",
        "version=1\nchico=-3\n",
        "version=1\nchico=3.5\n",
        "version=1\nchico=abc\n",
        "version=1\nchico=99999999999\n",
        "version=1\nchico=2\nchico=5\n",
        "version=1\n9x=2\n",
        "version=1\nchico=2\nlinea rota\n",
    }
    for i, content in ipairs(bad) do
        with_tmp(function()
            local ok, best = pcall(Save.load_best)
            T.truthy(ok, "sin error en caso " .. i)
            T.eq(count(best), 0, "vacía en caso " .. i)
        end, content)
    end
end

function S.test_archivo_danado_se_sobrescribe_al_guardar()
    with_tmp(function()
        T.eq(Save.save_best("chico", 2), true, "nueva mejor sobre basura")
        T.eq(Save.load_best().chico, 2, "cargada")
    end, "basura")
end

function S.test_finales_de_linea_windows()
    with_tmp(function()
        T.eq(Save.load_best().chico, 4, "acepta CRLF")
    end, "version=1\r\nchico=4\r\n")
end

function S.test_set_file_vuelve_al_real()
    Save.set_file(TMP)
    T.eq(Save.get_file(), TMP, "temporal")
    Save.set_file()
    T.eq(Save.get_file(), Save.DEFAULT_FILE, "vuelve al real")
end

return S
