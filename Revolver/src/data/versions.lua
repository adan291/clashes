-- Versiones de los datos que salen de la partida (Spec 011 R1.3).
--   photo  formato de la foto (run:to_data(), src/photos.lua y src/data/townsfolk.lua).
--          2: sin rules_version (Spec 009). 3: con rules_version (Spec 011).
--   log    formato del registro de la partida (Replay.log: start y actions).
--   rules  versión de las reglas y del equilibrio. Subirla en cada cambio de reglas o de números
--          de src/data/ que cambie el resultado de una partida: el servidor rechaza fotos y
--          registros de otra versión (Replay.check_versions).
-- El guardado del progreso (src/save.lua) tiene su propia versión de formato y no lleva rules.
return {
    photo = 3,
    log = 1,
    rules = 27, -- 2: bloque D de las notas de juego (D-123). 3: La Viuda recarga con 1 bala (Spec 012 R1).
               -- 4: sorteo del suceso en el duelo (Spec 012 R2). 5: pago del suceso (Spec 012 R2.4 a R2.9).
               -- 6: combos por posición (Spec 012 R3). 7: cerrar sin girar (Spec 012 R4.1)
               -- 8: balas de arma en las reglas (Spec 012 R5). 9: balas de arma en la recompensa (R5.1)
               -- 10: Trilladora con -9 de salud máxima (Spec 012 R6, D-140)
               -- 11: La Viuda con umbral 0 en armas no circulares (Spec 013 R5, D-143)
               -- 12: Trilladora con 6 recámaras, recarga 1, calentón y 1 mecha (Spec 013 R1, D-142)
               -- 13: el rival caliente recarga también si su ráfaga siguiente tendría un clic (R1.12)
               -- 14: combos por arma: Mecha corta de Trilladora y Recortada, Cuenta atrás (Spec 013 R3)
               -- 15: palanca de la Carabina (Spec 013 R4, D-144)
               -- 16: El Molinero con 15 de salud (Spec 013 R7, D-151)
               -- 17: Fuego que suma, curación completa tras jefe y variedad de condiciones (D-152 a D-154)
               -- 18: escala x2 de salud y daño (Spec 014 R2.1)
               -- 19: Trilladora de 9 con punta fina (-1); El Molinero y Hilario Hierro con 9 (Spec 014 R1)
               -- 20: rarezas de bala y sorteo con pesos (Spec 014 R4)
               -- 21: pesos de rareza 30/25/25/20 (jefe 20/20/30/30) y El Molinero con 40 (Spec 014 R8, D-164)
               -- 22: Respiro del Lazo y steady de 2 recámaras que dispara su última bala (Spec 015 R1, D-166)
               -- 23: primer turno de un solo disparo para quien empieza (Spec 015 R2.3, D-167)
               -- 24: Corte de El Tahúr con armas sin giro (Spec 015 R4.2, D-168)
               -- 25: la recarga gratis de La Viuda cierra sin girar (Spec 015 R5.2, D-169)
               -- 26: evento El Armero, mejora de Plomo o Fogueo con precio, y campo upgrades (Spec 015 R13, D-171)
               -- 27: balance de balas, rarezas 40/30/20/10, garantía de Rara en el jefe y La Viuda con 34 (Spec 015 R11 y R14, D-177)
}
