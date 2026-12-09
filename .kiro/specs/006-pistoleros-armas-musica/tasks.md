# Tareas: 006 Pistoleros, armas y música

Estado: aprobada (D-057 a D-060). Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). Las tareas con pantalla incluyen revisar la captura. **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.** Las tareas marcadas "pide aprobación" paran y esperan al usuario antes de seguir.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/006-pistoleros-armas-musica/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. Primer pistolero (prueba de estilo) | **Opus** |
| 3. Todos los pistoleros y capas | **Opus** |
| 4. Pistoleros animados en el duelo | **Opus** |
| 5. Música: elegir pistas | Auto |
| 6. Música en el juego | Auto |
| 7. Armas en reglas | **Opus** |
| 8. Armas en pantalla y selección | **Opus** |
| 9. Bot, simulación y equilibrio de armas | Auto |
| 10. Aspectos y desbloqueos | Auto |
| 11. Pantalla de aspectos | **Opus** |
| 12. Prueba del usuario | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [x] 1. Diseño al día
  - Pasar a `DISENO.md` los pistoleros, las 4 armas, los aspectos y la música; a `ROADMAP.md` este hito. Registrar las decisiones. Sin código.
  - _Todos_

- [x] 2. Primer pistolero (prueba de estilo) — pide aprobación
  - `src/data/figures.lua` con la silueta base y las capas de El Chico; `src/ui/figure.lua` que las compone. Poses quieto y disparar.
  - Captura del pistolero a tamaño real y ampliado, junto al tambor. **Parar y enseñarla al usuario**: si no convence, proponer un pack (candidatos en el diseño) con su licencia.
  - _R1.1, R1.2, R1.5, R2_

- [x] 3. Todos los pistoleros y capas
  - Los 4 personajes y todos los rivales y jefes, con capas por defecto. Todas las poses. Pruebas de composición. Captura de todos juntos.
  - _R1.2, R1.3, R1.5_

- [x] 4. Pistoleros animados en el duelo
  - Tambor y pistolero con el mismo tamaño de píxel (D-062): generar el tambor a menor resolución y dibujarlo a x3 como el pistolero.
  - Pistoleros junto a cada tambor en el duelo, en pequeño en selección y carga. Poses según eventos. Reordenar `duel_view.lua` para que todo siga legible. Capturas: inicio, disparo, daño, recarga, fin.
  - _R1.1, R1.3, R1.4_

- [x] 5. Música: elegir pistas — pide aprobación
  - Buscar pistas western instrumentales CC0 o CC-BY para cada pantalla, leer su licencia completa y presentar al usuario la lista con enlaces para escucharlas. **Parar hasta que las apruebe.** Copiar solo las aprobadas a `assets/music/` con licencia en `assets/LICENSES.md`.
  - _R5.2, R5.3_

- [x] 6. Música en el juego
  - `src/data/music.lua`, `src/ui/music.lua`, fundidos, bucle, M para silenciar música y otra tecla para efectos, preferencia guardada. Sin audio en `--test` y `--sim`. Pedir al usuario que lo escuche.
  - _R5.1, R5.4, R5.5, R5.6_

- [x] 7. Armas en reglas
  - Parámetros nuevos en `weapons.lua`; tambor no circular, varios disparos, dos caños, recarga de varios turnos, salud máxima. Rasgos por recámara resuelta. `Run.new` con arma. Pruebas de cada arma y determinismo. Las pruebas del revólver no cambian.
  - _R3.1, R3.2_

- [x] 8. Armas en pantalla y selección
  - Tambor en fila para la carabina y adaptado a 2 y 12 recámaras; elegir arma en la selección con su ventaja e inconveniente; arma en la mano del pistolero. Bloqueo visible de armas no desbloqueadas. Capturas de cada arma en carga y duelo.
  - _R3.3, R3.6 (pantalla)_

- [x] 9. Bot, simulación y equilibrio de armas
  - Bot con las 4 armas; `--sim` por personaje y arma; ajustes hasta cumplir R3.5, con decisión registrada.
  - _R3.4, R3.5_

- [x] 10. Aspectos y desbloqueos
  - `src/data/cosmetics.lua`, `src/rules/unlocks.lua`, guardado versión 2 con migración, desbloqueo de armas por racha. Pruebas, incluida que ninguna regla del duelo lee cosméticos.
  - _R3.6, R4.1 a R4.4_

- [x] 11. Pantalla de aspectos
  - `src/ui/cosmetics_view.lua` desde la selección; equipar y ver la condición de lo bloqueado; aviso de desbloqueo al terminar la partida. Capturas revisadas.
  - _R4.3, R4.5_

- [ ] 12. Prueba del usuario
  - Dos rachas con armas distintas. Registrar respuestas en `ESTADO.md` y proponer ajustes.
  - _Criterio de éxito_
