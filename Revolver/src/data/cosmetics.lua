-- Aspectos (Spec 006 R4). Solo cambian el dibujo: ninguna regla del duelo los lee.
-- Capas con aspectos: hat, outfit y weapon (el acabado del arma). El aspecto base de cada capa es
-- el propio del personaje y no está en esta lista (equipped.<capa> vacío = base).
-- Cada aspecto:
--   id, layer, name   identificador, capa y nombre para la pantalla
--   piece             pieza del catálogo de figures.lua (hat/outfit/weapon) que se dibuja
--   recolor           (solo acabados de arma) carácter de la rejilla -> color de la paleta
--   unlock            condición, siempre visible en pantalla (R4.3):
--     { type = "streak", value = N }          mejor racha de N con cualquier personaje
--     { type = "boss" }                       derrotar a un jefe con cualquier personaje
--     { type = "win_with", character = id }   derrotar al primer jefe con ese personaje
local M = {}

M.LAYERS = { "hat", "outfit", "weapon" }

M.list = {
    { id = "hat_bombin", layer = "hat", name = "Bombín", piece = "maton",
        unlock = { type = "streak", value = 2 } },
    { id = "hat_chistera", layer = "hat", name = "Chistera", piece = "juez",
        unlock = { type = "boss" } },
    { id = "hat_mapache", layer = "hat", name = "Gorro de mapache", piece = "cazador",
        unlock = { type = "win_with", character = "juana" } },

    { id = "outfit_verde", layer = "outfit", name = "Chaleco verde", piece = "cuatrero",
        unlock = { type = "streak", value = 4 } },
    { id = "outfit_vino", layer = "outfit", name = "Traje vino", piece = "maton",
        unlock = { type = "win_with", character = "tahur" } },
    { id = "outfit_coronel", layer = "outfit", name = "Casaca de coronel", piece = "coronel",
        unlock = { type = "streak", value = 7 } },

    { id = "weapon_laton", layer = "weapon", name = "Acabado latón", piece = "revolver",
        recolor = { a = "laton", A = "laton_claro", e = "laton_osc" },
        unlock = { type = "streak", value = 3 } },
    { id = "weapon_plata", layer = "weapon", name = "Acabado plata", piece = "revolver",
        recolor = { a = "plata", A = "blanco", e = "acero" },
        unlock = { type = "win_with", character = "viuda" } },
    { id = "weapon_negro", layer = "weapon", name = "Acabado negro", piece = "revolver",
        recolor = { a = "tinta_suave", A = "acero_osc", e = "tinta" },
        unlock = { type = "streak", value = 8 } },
}

M.by_id = {}
for _, c in ipairs(M.list) do M.by_id[c.id] = c end

return M
