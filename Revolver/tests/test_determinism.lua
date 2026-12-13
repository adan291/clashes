-- Spec 011 R1.5 (tarea 2): herramienta de determinismo entre sistemas.
local T = require("tests.t")
local D = require("src.determinism")

local M = {}

function M.test_misma_partida_misma_linea()
    local a = D.play("chico", "revolver", 7)
    local b = D.play("chico", "revolver", 7)
    T.eq(a, b, "la misma semilla da el mismo resumen")
    T.truthy(a:match("^partida chico revolver 7 racha=%d+ resultado=lost salud=%d+ disparos=%d+ duelos=%d+ rng=%x+ eventos=%x+$"),
        "formato de la línea: " .. a)
end

function M.test_semillas_distintas_eventos_distintos()
    local a = D.play("viuda", "shotgun", 1):match("eventos=(%x+)")
    local b = D.play("viuda", "shotgun", 2):match("eventos=(%x+)")
    T.truthy(a ~= b, "dos semillas dan eventos distintos")
end

-- Valores de love.math.newRandomGenerator(42) medidos con LÖVE 11.5 en Windows (x64). En otro
-- sistema, `--test` falla aquí si el generador no da lo mismo.
function M.test_generador_semilla_42()
    local g = love.math.newRandomGenerator(42)
    T.eq(g:getState(), "0x0f3db82f1e7b6f7a", "estado inicial")
    T.eq(string.format("%.17g", g:random()), "0.62370653666911746", "random()")
    T.eq(string.format("%.17g", g:random()), "0.82570806956551257", "random() 2")
    g:random(); g:random()
    T.eq(g:random(6), 3, "random(6)")
    T.eq(g:random(6), 3, "random(6) 2")
    T.eq(g:random(6), 6, "random(6) 3")
    T.eq(g:random(6), 1, "random(6) 4")
    T.eq(g:random(1000000000), 740231932, "random(1e9)")
end

function M.test_huella_ignora_cabecera()
    local body = { "generador 1 r=1", "partida x" }
    T.eq(D.digest({ "# Windows", body[1], body[2] }), D.digest({ "# Linux", "# otra", body[1], body[2] }),
        "las líneas # no cuentan")
    T.truthy(D.digest(body) ~= D.digest({ body[1], "partida y" }), "una línea distinta cambia la huella")
end

return M
