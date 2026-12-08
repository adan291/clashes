# Tareas: 001 Primer duelo

Estado: aprobada por el usuario (2026-12-08). Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). Las tareas con pantalla incluyen revisar la captura.

## Cómo lanzar una tarea en una sesión nueva

Una tarea por sesión. Abrir una sesión nueva de Kiro en `D:\FrontierGame`, elegir el modelo de la tabla y pegar:

```
Ejecuta la tarea N de .kiro/specs/001-primer-duelo/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo | Motivo |
| --- | --- | --- |
| 2. Generador y tambor | Auto | Lógica pequeña y bien definida |
| 3. Balas | Auto | Una función y una prueba por bala, con la tabla de `DISENO.md` |
| 4. Duelo | **Opus** | Orden de resolución (inicio de turno, escudo, mechas, empate) y eventos: el núcleo; un error aquí se arrastra a todo |
| 5. Personajes y rivales | Auto | Ganchos acotados sobre el duelo ya probado |
| 6. Partida y recompensa | Auto | Secuencia simple |
| 7. Bot y simulación | Auto | Bot sencillo; leer la tabla la haremos tú y yo |
| 8. Pantalla del duelo | **Opus** | Composición y legibilidad juzgadas mirando la captura; es lo que falló en FrontierGame |
| 9. Animación y efectos | **Opus** | Cola de eventos sincronizada con la entrada y juicio visual de la sensación |
| 10. Sonido | Auto | Síntesis acotada; el juicio final es tuyo al escucharlo |
| 11. Selección, recompensa y final | Auto | Pantallas sencillas reutilizando la tarea 8 |
| 12. Prueba del usuario | **Opus** | Convertir tus comentarios y la simulación en cambios de diseño |

Si una tarea en Auto falla dos veces seguidas en lo mismo, repetirla en Opus en lugar de insistir.

- [x] 1. Esqueleto y comprobaciones
  - `conf.lua`, `main.lua` con modos `--test`, `--frames/--shot` y `--sim` (vacío), `tests/run.lua`, una prueba trivial, `tools/check.ps1`.
  - Verificar: prueba que falla a propósito da exit 1 (no se deja); error de Lua forzado da exit 1 con traza; captura generada.
  - _R1_

- [x] 2. Generador y tambor
  - `rng.lua`, `cylinder.lua` y pruebas: avance de 6 a 1, giro conserva el orden, determinismo, distribución del giro aproximadamente uniforme.
  - _R2_

- [x] 3. Balas
  - `data/bullets.lua`, `rules/bullets.lua`, prueba por bala y del orden de cálculo con escudo.
  - _R4_

- [x] 4. Duelo
  - `duel.lua`: turnos, giros limitados, inicio de turno (quemadura, mecha, escudo), fin y empate, eventos. Rivales siempre disparan.
  - _R3, R5.2_

- [x] 5. Personajes y rivales
  - `data/characters.lua`, `data/rivals.lua`, rasgos de El Chico y El Tahúr, vista de recámaras (R5.3) con pruebas.
  - _R5_

- [x] 6. Partida y recompensa
  - `run.lua`: secuencia completa, salud conservada, recompensa (3 distintas, sustituir recámara, pasar).
  - _R6_

- [x] 7. Bot y simulación
  - `bot.lua` y `--sim N`; informe de tasa de victoria por personaje, turnos y daño. Añadir 200 partidas a `check.ps1`.
  - Entregar al usuario la primera tabla de equilibrio.
  - _R7_

- [x] 8. Pantalla del duelo (estática)
  - `screens.lua`, `duel_view.lua`: tambores, puntero, recámaras visibles, barras, intención, registro, controles. Jugable sin animaciones.
  - Captura revisada.
  - _R8.1, R8.3, R8.4, R8.5_

- [x] 9. Animación y efectos
  - `anim.lua`: giro hasta la recámara, nombre de la bala, daño flotante, sacudida, bloqueo de entrada durante la cola.
  - Capturas en mitad de una animación revisadas.
  - _R8.2, R8.6_

- [x] 10. Sonido
  - `sfx.lua`: disparo, clic de vacía, giro, impacto en escudo. Pedir al usuario que lo escuche.
  - _R8.2_

- [x] 11. Selección, recompensa y final
  - `select.lua`, `reward.lua`, `final.lua`. Partida completa de principio a fin con "Otra partida".
  - _R6, R8_

- [ ] 12. Prueba del usuario
  - El usuario juega dos partidas. Registrar en `ESTADO.md` sus respuestas: qué no entendió, qué le gustó, si quiere otra. `revolver-designer` propone ajustes con la simulación.
  - _Criterio de éxito_
