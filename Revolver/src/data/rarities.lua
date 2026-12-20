-- Rarezas de bala (Spec 014 R4, D-159). Números provisionales: se ajustan aquí (R8.2).
-- Pesos medidos en la tarea 13 (D-164): con 55/28/14/3 la Dinamita salía 10 veces menos y la curva
-- del revólver se hundía tras el jefe 1; 40/28/20/12 y 35/28/22/15 aún dejaban la relación de armas en 2,25.
-- order: las rarezas, de la más corriente a la más rara. Cada una lleva su nombre (para la
-- pantalla) y su peso en las ofertas. Cada bala que sale en ofertas lleva `rarity` en
-- src/data/bullets.lua; dentro de una oferta, cada bala pesa lo que pesa su rareza.
-- Un peso 0 quita esa rareza de las ofertas.
-- boss_weights: pesos de la recompensa de jefe y del botín de un Most Wanted (R4.6). El vendedor,
-- la diligencia y la recompensa normal usan los de cada rareza.
return {
    order = { "comun", "poco_comun", "rara", "legendaria" }, -- R4.2, opción B
    comun = { name = "Común", weight = 30 },
    poco_comun = { name = "Poco común", weight = 25 },
    rara = { name = "Rara", weight = 25 },
    legendaria = { name = "Legendaria", weight = 20 },
    boss_weights = { comun = 20, poco_comun = 20, rara = 30, legendaria = 30 }, -- R4.6; D-164
}
