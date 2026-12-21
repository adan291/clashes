-- Armería (Spec 017 R1 y R2, D-196 a D-199). Datos de lo visto; las listas de cada pestaña salen de
-- bullets, weapons y combos (src/rules/armeria.lua), no se escriben aquí.
return {
    -- Visto desde la primera partida (R2.2, R2.3).
    start_seen = { bullet = { "plomo", "fogueo" }, weapon = { "revolver" } },
    -- Entradas que no están en combos.lua: la Cuenta larga es una regla entre el Cierre y la Plata
    -- (D-185). Se ve cuando están vistas todas las balas de `seen_with` (R2.4).
    extra_combos = {
        cuenta_larga = { pair = { "cierre", "plata" }, seen_with = { "cierre", "plata" } },
    },
}
