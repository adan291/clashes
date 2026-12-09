# Tareas: 004 Racha y eventos

Estado: aprobada por el usuario (2026-12-08). Empieza cuando la Spec 003 esté cerrada. Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.**

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/004-racha-y-eventos/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. Racha | **Opus** |
| 3. Rivales por tramos y jefes | Auto |
| 4. Balas Esquiva, Whisky y Lazo | Auto |
| 5. Condiciones del duelo | **Opus** |
| 6. Eventos del camino (reglas) | Auto |
| 7. Mejor racha guardada | Auto |
| 8. Bot y simulación de rachas | Auto |
| 9. Pantalla de eventos | **Opus** |
| 10. Racha, jefe y condición en pantalla | Auto |
| 11. Final de racha y selección | Auto |
| 12. Prueba del usuario | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [ ] 1. Diseño al día
  - Pasar a `DISENO.md` la racha, los rivales por tramos, las 3 condiciones, los 4 eventos y las 3 balas, y a `ROADMAP.md` que el hito 3 es esta Spec. Sin código.
  - _Todos_

- [ ] 2. Racha
  - `run.lua` sin fin fijo, `run.streak`, fase `event` (vacía por ahora), orden fijo del azar. Reescribir las pruebas que asumían 2 duelos. Determinismo de 10 duelos.
  - Provisional: con los 2 rivales actuales alternando, hasta la tarea 3.
  - _R1.1, R1.2, R1.4_

- [ ] 3. Rivales por tramos y jefes
  - `opponents.lua`, datos de 3 rivales y 2 jefes nuevos, escalado, recompensa de 4 para jefes. Pruebas.
  - _R2.1 a R2.4_

- [ ] 4. Balas Esquiva, Whisky y Lazo
  - Reglas, datos, sprites, iconos y textos. Una prueba por bala y sus casos con escudo, Doble, El Chico y recarga.
  - _R5_

- [ ] 5. Condiciones del duelo
  - `conditions.lua` y ganchos en `duel.lua`: Emboscada, Mediodía, Tormenta. Probabilidad en datos; jefes con la suya. Pruebas, incluida que la Tormenta no cambia el resultado.
  - _R3.1, R3.2, R3.4_

- [ ] 6. Eventos del camino (reglas)
  - `events.lua` con vendedor, diligencia, saloon y enterrador; conectado a la fase `event`. Pruebas de cada opción válida e inválida.
  - Provisional hasta la tarea 9: la pantalla salta el evento sin elegir.
  - _R4.1, R4.2_

- [ ] 7. Mejor racha guardada
  - `src/save.lua` con versión; archivo dañado ignorado. Pruebas con directorio temporal.
  - _R6_

- [ ] 8. Bot y simulación de rachas
  - Decisiones del bot en eventos; `--sim` por rachas con las estadísticas de R7. Ajustar datos hasta el objetivo y registrar la decisión. Comparar con un bot aleatorio.
  - _R7_

- [ ] 9. Pantalla de eventos
  - `event_view.lua` para los 4 eventos. Quita el atajo de la tarea 6. Capturas de cada evento revisadas.
  - _R4.3_

- [ ] 10. Racha, jefe y condición en pantalla
  - Racha en carga, duelo y recompensa; cartel "JEFE"; condición con icono y frase en carga y duelo; Tormenta oculta la intención. Capturas revisadas.
  - _R1.3, R2.5, R3.3_

- [ ] 11. Final de racha y selección
  - `final.lua` con racha, mejor racha, rival y mejor bala; mejor racha en `select.lua`. Capturas revisadas.
  - _R6.1, R8_

- [ ] 12. Prueba del usuario
  - Tres rachas. Registrar en `ESTADO.md` si quiere superar su mejor racha, si eventos y condiciones cambiaron su carga y si algo pareció injusto. Proponer ajustes.
  - _Criterio de éxito_
