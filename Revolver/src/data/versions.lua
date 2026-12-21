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
    rules = 42, -- 2: bloque D de las notas de juego (D-123). 3: La Viuda recarga con 1 bala (Spec 012 R1).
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
               -- 28: Plomo a 3 y Armero +1 (Spec 016 R1 y R2, D-180, D-181)
               -- 29: Saloon +3 a una sola recámara, elegida por posición de la cartuchera (Spec 016 R3, D-182)
               -- 30: contador de disparos, la Doble cuenta 2 y Plata +1 por disparo hasta +4 (Spec 016 R4 y R5, D-183, D-184)
               -- 31: Cierre a 1 con Cuenta larga y Traca; el bot carga el Cierre el último en armas no circulares (Spec 016 R6, D-185)
               -- 32: Juana y el Barril: su Plomo da Barril +1 y su Fogueo 1 de daño (Spec 016 R7, D-186)
               -- 33: Trilladora con start_extra (3 Plomo más) y cartuchera de 13 (Spec 016 R8, D-187; el número lo mide la tarea 8)
               -- 34: balance de la Spec 016 (R9): salud de personajes, Carabina -4, tramo 1 con 24, El Capitán 44 y El Juez 40
               -- 35: el +3 del Saloon sigue a la copia marcada de la cartuchera; la acción de carga lleva mark (Spec 016 tarea 11)
               -- 36: La Viuda no recarga por el umbral con menos balas vivas que shots_per_fire, y Trilladora con unlock_streak 9 (Spec 016 tareas 12 y 13)
               -- 37: corrige la tarea 12 (con ráfaga el umbral de La Viuda sube a shots_per_fire - 1, en vez de saltarse)
               --     y mecha de la Dinamita de 8 a 6 (Spec 016 tarea 14, D-194)
               -- 38: modo Al azar de La Horca: modo "azar" de Run y acción pick del registro de la racha (Spec 017, D-200 a D-205)
               -- 39: la Trilladora no tiene el límite del primer turno (D-208): ráfaga entera
               -- 40: la Recortada tampoco tiene el límite del primer turno (D-209): descarga los dos caños desde el turno 1
               -- 41: efecto de combo shield_on_reload y combo Dos tiempos de la Recortada (Spec 018 R2, D-210)
               -- 42: el rival con la Recortada descarga todos sus caños cargados en un turno, como el jugador (Spec 018, D-215); modo Al azar: con la Recortada empieza el rival (first_shooter, D-212)
}
