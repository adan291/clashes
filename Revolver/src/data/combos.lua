-- Combos por posición (Spec 012 R3, D-127; por arma, Spec 013 R3, D-141). Provisional.
-- Un combo es una pareja de recámaras vecinas en el orden de disparo (src/rules/combos.lua). Se
-- comprueba al resolver la bala `bullet`, mirando la recámara vecina por el lado `side`:
--   side = "before"  la vecina es la de justo antes en el orden de disparo
--   side = "after"   la vecina es la de justo después
--   neighbor         bala cargada en la vecina, aunque esté gastada
--   hollow = true    en lugar de neighbor: la vecina tiene que ser un hueco (vacía o gastada) en ese momento
--   position = "last_loaded"  en lugar de vecina: la bala sale de la última recámara cargada de la
--                    fila (la de mayor número con bala en la carga cerrada, gastada o no)
--   volley_only      la vecina tiene que salir en el mismo disparo (descarga de 2 o más recámaras)
--   effect           "fuse_turns" (la mecha de esa Dinamita dura fuse_turns), "shield_break" (el escudo
--                    del blanco pasa a 0 antes del impacto), "pointer_skip" (al terminar el disparo, el
--                    puntero salta los huecos seguidos hasta la siguiente bala viva), "burn_turns" (si
--                    el blanco está quemado con menos de burn_turns turnos, su quemadura pasa a
--                    burn_turns; no se suman) u "on_reload" (la mecha de esa Dinamita estalla cuando
--                    su tirador recarga, si no ha estallado antes) o "shield_on_reload" (al recargar su
--                    tirador, gana amount de escudo; una vez por recarga)
-- order: combos de todas las armas, en el orden en que se comprueban.
-- weapons (D-141): por id de arma (src/data/weapons.lua), false = el arma lo quita; una tabla = se
--   mezcla sobre el combo (cambia). Como mucho un combo cambiado o quitado por arma; el Salto de plata
--   de la Recortada no cuenta: con caños sin puntero ya no hacía nada (Spec 012, D-148).
-- own: combo propio de cada arma (como mucho uno), comprobado después de los de order.
-- Ningún combo suma daño (regla del usuario, Spec 012). Nombres y textos, en src/ui/text.lua.
return {
    order = { "mecha_corta", "nudo", "salto_plata", "traca" },
    mecha_corta = { bullet = "dinamita", neighbor = "fuego", side = "before", effect = "fuse_turns", fuse_turns = 1,
        weapons = {
            gatling = { effect = "burn_turns", burn_turns = 4 }, -- R3.3: la quemadura dura 4 turnos (3 hasta D-177, con el Fuego a 2)
            shotgun = { volley_only = true }, -- R3.4: solo en descarga doble
        } },
    nudo = { bullet = "punta_hueca", neighbor = "lazo", side = "before", effect = "shield_break" },
    salto_plata = { bullet = "plata", hollow = true, side = "after", effect = "pointer_skip",
        weapons = { shotgun = false } }, -- R3.6
    -- Traca (Spec 016 R6.2, D-185): una Dinamita justo antes del Cierre estalla al recargar. Va después de
    -- Mecha corta: con Fuego antes de esa Dinamita gana la Mecha corta.
    traca = { bullet = "dinamita", neighbor = "cierre", side = "after", effect = "on_reload" },
    own = { carbine = "cuenta_atras", shotgun = "dos_tiempos" }, -- R3.5; Recortada: Spec 018 R2 (D-210)
    cuenta_atras = { bullet = "dinamita", position = "last_loaded", effect = "on_reload" },
    -- Dos tiempos (Spec 018 R2, D-210): un Fogueo en el último caño cargado da mount de escudo a su tirador
    -- cuando recarga la Recortada (no suma daño). Se anuncia al disparar ese Fogueo y se cobra al recargar.
    dos_tiempos = { bullet = "fogueo", position = "last_loaded", effect = "shield_on_reload", amount = 4 },
}
