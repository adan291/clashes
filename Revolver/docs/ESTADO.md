# Estado (Spec 018)

Última actualización: 2026-12-21. Historial completo movido a `BITACORA.md` (sección "ESTADO.md").

## Fase actual

**Spec 018 (Recortada y cambios de balance), partes 1 y 2 implementadas y medidas con `--sim 2000`.**

- Recortada con descarga doble desde turno 1 (D-209), combo Dos tiempos (Fogueo en último caño: +4 escudo al recargar, D-210).
- Rival con Recortada descarga los dos caños en todos los modos (D-215).
- En "Al azar" empieza el rival con Recortada (D-212, `first_shooter` encendido).
- Bot valora Esquiva, Whisky y Lazo al cargar y elegir recompensa (D-216).
- `rules_version` 42, sin commit. Huella regenerada.

**Medida final `--sim 2000` (2026-12-21):**
- Recortada medianas: 8, 8, 9, 7, 8 (mejora en todos vs `--sim 300`).
- "Al azar" total: 58,1 % (corrida completa tras la corrección); Recortada 44,6 %, 0,4 puntos bajo el objetivo 45-65 %.
- Dos tiempos: 0,0 % (bot no la valora).
- Relación de armas: 2,25 (máx. 2, fuera de rango; La Viuda/Recortada 9 vs Carabina 4).

**Fuera de rango (nuevo):** Al azar con la Recortada, 44,6 % (objetivo 45-65 %). Mantienen salida:
- Revólver: El Chico pasa jefe 1 en 62,5 % (obj. 40-60 %), llega duelo 10 en 34,6 % (obj. 15-30 %), pasa a El Juez en 8,0 % (obj. 5-15 %).
- Revólver: El Tahúr pasa jefe 1 en 60,7 % (obj. 40-60 %).
- Revólver: La Viuda gana duelo 1 en 94,6 % (obj. 75-90 %), pasa jefe 1 en 60,9 % (obj. 40-60 %), pasa a El Juez en 4,0 % (obj. 5-15 %).
- Revólver: Juana y Predicador bajo límite de El Juez (1,9 % y 2,5 %; mín. 5 %).

**Error resuelto:** el empate sin final de Al azar (Tahúr/Recortada vs Juana, semilla 538, Plomo y Esquiva) ya no aborta `--sim 2000`: se cuenta y se avisa. `check.ps1` completo en verde (1446 pruebas, TODO CORRECTO).

## Siguiente paso

**Tarea 12 (Parte 3 de Spec 018):** 
- Recortar este documento a una pantalla (ya hecho).
- Actualizar `PRUEBA-JUGADORES.md` con cambios visibles (Recortada: primer turno doble, descarga doble, combos, recarga; "Al azar": rival dispara primero).
- Verificar `DECISIONES.md`: D-209 a D-216 como "Aprobada por delegación del usuario".
- Resultado final de `--sim 2000` en este documento.

Después: prueba del usuario con la Recortada.

## Riesgos de balance

- Relación 2,25 sin cambiar (Recortada no la mueve); necesita revisión tras prueba del usuario.
- El Chico/Revólver sigue subiendo pase del jefe 1 y llegada a duelo 10: requiere análisis (es acumulativo de sesiones).
- Dos tiempos no medida efectivamente por el bot (0,0 %); valor real en juego.
- Al azar con la Recortada: 44,6 % de victorias del bot (objetivo 45-65 %) y 2 duelos sin final por empate de Plomo y Esquiva; revisar tras la prueba del usuario.

## Decisiones sin cambiar

- Fogueo vale 0,21 daño/disp. (Spec 013, sin cambio).
- Primera simulación cargada al 100 % en duelo 1 (Recortada).
- Rival con Recortada descarga en todos los modos.
