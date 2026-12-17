-- Combos por posición (Spec 012 R3, D-127). Provisional.
-- Un combo es una pareja de recámaras vecinas en el orden de disparo (src/rules/combos.lua). Se
-- comprueba al resolver la bala `bullet`, mirando la recámara vecina por el lado `side`:
--   side = "before"  la vecina es la de justo antes en el orden de disparo
--   side = "after"   la vecina es la de justo después
--   neighbor         bala cargada en la vecina, aunque esté gastada
--   hollow = true    en lugar de neighbor: la vecina tiene que ser un hueco (vacía o gastada) en ese momento
--   effect           "fuse_turns" (la mecha de esa Dinamita dura fuse_turns), "shield_break" (el escudo
--                    del blanco pasa a 0 antes del impacto) o "pointer_skip" (al terminar el disparo, el
--                    puntero salta los huecos seguidos hasta la siguiente bala viva)
-- order: orden en que se comprueban. Nombres y textos, en src/ui/text.lua (Spec 012 tarea 9).
return {
    order = { "mecha_corta", "nudo", "salto_plata" },
    mecha_corta = { bullet = "dinamita", neighbor = "fuego", side = "before", effect = "fuse_turns", fuse_turns = 1 },
    nudo = { bullet = "punta_hueca", neighbor = "lazo", side = "before", effect = "shield_break" },
    salto_plata = { bullet = "plata", hollow = true, side = "after", effect = "pointer_skip" },
}
