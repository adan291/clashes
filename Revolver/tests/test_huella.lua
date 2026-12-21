-- Huella de la linea base (Spec 014 R7.1, tarea 2): repite las partidas del bot de tests/golden/
-- y compara con tests/golden/huella.txt. Falla diciendo partida, duelo y primer evento distinto.
-- Si una tarea cambia el resultado a proposito: `lovec Revolver --golden write` y anotarlo en BITACORA.md.
local T = require("tests.t")
local G = require("tests.golden.golden")
local BulletData = require("src.data.bullets")
local M = {}
function M.test_huella_igual_a_la_guardada()
    local msg = G.compare(G.play_all(), G.read())
    T.eq(msg, nil, "la huella ha cambiado (si es a proposito, --golden write)")
end
function M.test_huella_igual_dos_veces()
    local a = G.format(G.play_all(1))
    local b = G.format(G.play_all(1))
    T.eq(a, b, "la misma semilla da la misma huella")
    T.eq(G.format(G.play_all()), G.format(G.play_all()), "100 partidas: dos pasadas iguales")
end
function M.test_cubre_las_combinaciones()
    local games = G.read()
    local Weapons = require("src.data.weapons")
    local Characters = require("src.data.characters")
    T.eq(#games, #Weapons.order * (#Characters.sim_order * G.SEEDS + G.AZAR_SEEDS), "partidas en la huella (con las rachas al azar)")
end
-- Cambiar a mano un numero de una bala (en memoria, se restaura) debe hacer fallar la comparacion
-- y decir la partida, el duelo y el evento.
function M.test_cambiar_una_bala_hace_fallar()
    local expected = G.read()
    local saved = BulletData.plomo.damage
    BulletData.plomo.damage = saved + 1
    local ok, msg = pcall(function() return G.compare({ G.play("chico", "revolver", 1) }, { expected[1] }) end)
    BulletData.plomo.damage = saved
    T.truthy(ok, "la comparacion no debe lanzar error: " .. tostring(msg))
    T.truthy(msg, "cambiar el dano de Plomo debe cambiar la huella")
    T.truthy(msg:match("partida chico revolver 1, duelo %d+, evento %d+"), "dice partida, duelo y evento: " .. msg)
    T.eq(G.compare({ G.play("chico", "revolver", 1) }, { expected[1] }), nil, "restaurado, vuelve a coincidir")
end
return M
