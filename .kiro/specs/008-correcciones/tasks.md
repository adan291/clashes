# Tareas: 008 Correcciones de la auditoría

Estado: aprobada por el usuario (2026-12-10). Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). Las tareas con pantalla incluyen revisar la captura. **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.**

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/008-correcciones/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Check con capturas en pleno juego | Auto |
| 2. Los dos caños de la Recortada | Auto |
| 3. Salir sin perder la partida | Auto |
| 4. Legibilidad del duelo | **Opus** |
| 5. Solapes y textos de las demás pantallas | Auto |
| 6. Limpieza | Auto |
| 7. Documentos al día | **Opus** |
| 8. Restos de la segunda auditoría | Auto |
| 9. Prueba del usuario | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [x] 1. Check con capturas en pleno juego
  - Va primero para que las demás tareas lo aprovechen. Arranques con `--keys` hasta disparo, recarga, evento y final; aviso de "FUERA DE RANGO" visible.
  - _R4_

- [x] 2. Los dos caños de la Recortada
  - Botón y tecla D en `duel_view.lua`, texto de qué balas resuelven, pruebas. Captura con la Recortada.
  - _R1_

- [x] 3. Salir sin perder la partida
  - Confirmación con Esc en partida y en la calle, Esc atrás en menús, intento del desafío al terminar el primer duelo. Pruebas y captura de la confirmación.
  - _R2_

- [x] 4. Legibilidad del duelo
  - Flotantes fuera del tambor, números de recámara de las 3 armas sin pisarse, "Ahora" de la Trilladora como un disparo. Capturas de cada arma en pleno disparo revisadas.
  - _R5.1 a R5.3_

- [x] 5. Solapes y textos de las demás pantallas
  - M1 a M4 y M10. Capturas de selección, carga, recarga, eventos, recompensa, final y calle revisadas.
  - _R5.4 a R5.8_

- [x] 6. Limpieza
  - Comprobar con búsqueda que nada usa lo que se quita, quitarlo y añadir `.gitattributes`. **Pide aprobación** con la lista exacta antes de borrar.
  - _R6_

- [x] 7. Documentos al día
  - `DISENO.md`, `DECISIONES.md`, `ROADMAP.md`, `product.md`, `LICENSES.md`, `ESTADO.md` corto y `BITACORA.md`. Presentar al usuario en un bloque las decisiones en "Propuesta" para que las cierre. Va al final para describir el juego ya corregido.
  - _R3_

- [ ] 8. Restos de la segunda auditoría
  - N1 (prioridad del diálogo sobre M y N), N2 (intento del desafío al cerrar la primera carga, con aviso en el diálogo), M-a, M-b, M-g, M-h, y `workflow.md` con `BITACORA.md` (M-l). Pruebas que pasen por `love.keypressed`. Capturas del diálogo, del final y de la recompensa PvP revisadas.
  - Fuera: N3 y N4 (Specs 009 y 010), M-i (decisión del usuario sobre abandonar en PvE), resto de mejoras de la auditoría.
  - _R2.3, R7_

- [ ] 9. Prueba del usuario
  - 3 partidas: una racha en El Polvorín, un desafío del día y una racha en La Horca, con al menos un arma distinta del revólver. Notas literales en `ESTADO.md`. Con esas notas se redactan las Specs 009 (un arma por lado) y 010 (curva de la racha y balas).
  - _Criterio de éxito_