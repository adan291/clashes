# Tareas: 015 Pulido de partidas y pantalla

Estado: aprobadas por el usuario el 2026-12-19 (D-165 a D-172). Requisitos en `requirements.md` y diseño en `design.md`.

Cada tarea termina con:
- `Revolver/tools/check.ps1` en verde.
- Si toca pantalla, captura con `--frames` y `--shot`, leída (abrir el PNG) antes de darla por buena.
- `BITACORA.md` con la entrada de la tarea y `ESTADO.md` al día (cambiar solo lo que deje de ser cierto).
- `rules_version` subido si cambian reglas o números (D-113), con la huella regenerada a propósito (`--golden write`) y dicho en `BITACORA.md`.
- Si toca balance, `--sim 2000` antes y después en `BITACORA.md`.
- El commit propuesto, sin ejecutar.

Cada fallo se reproduce primero con una prueba que falla y después se arregla. **Una tarea cada vez, en serie, y una sola sesión trabajando a la vez en el repositorio.** Las tareas marcadas "pide aprobación" paran y esperan al usuario.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/015-pulido-partidas-y-pantalla/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos, design.md y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | `claude-sonnet-5.5` |
| 2. Simulación que termina | `claude-opus-5.5` |
| 3. Línea base | `claude-sonnet-5.5` |
| 4. Lazo sin bloqueo (pide aprobación si R1.4 cambia la IA) | `claude-opus-5.5` |
| 5. Primer turno | `claude-opus-5.5` |
| 6. El Tahúr con cualquier arma | `claude-opus-5.5` |
| 7. La Viuda | `claude-opus-5.5` |
| 8. Pantalla de las reglas nuevas | `claude-sonnet-5.5` |
| 9. Apariencia por personaje | `claude-sonnet-5.5` |
| 10. HUD del rival con Carabina | `claude-sonnet-5.5` |
| 11. Piano en el suelo | `claude-sonnet-5.5` |
| 12. Ajustes de pantalla | `claude-sonnet-5.5` |
| 13. Fondo de los combates | `claude-sonnet-5.5` |
| 14. Fogueo en las ofertas: medida | `claude-opus-5.5` |
| 15. Evento de mejora: reglas y datos | `claude-opus-5.5` |
| 16. Evento de mejora: pantalla | `claude-sonnet-5.5` |
| 17. Balance de balas y rarezas (pide aprobación si algo queda fuera) | `claude-opus-5.5` |
| 18. Guía de prueba conjunta | `claude-sonnet-5.5` |
| 19. Zip de prueba | `claude-sonnet-5.5` |

Revisión de cada tarea de código (2, 4 a 17) con `revolver-reviewer` en `gpt-5.6-sol`: solo lee y compara con la Spec. Gate de cada tarea con `claude-haiku-4.5`: comprueba que la tarea cumple su cierre (check, captura leída, BITACORA, ESTADO, `rules_version`, `--sim`) y dice pasa o no pasa; **Haiku nunca implementa ni edita**. Una tarea en `claude-sonnet-5.5` que falle dos veces en lo mismo se repite en `claude-opus-5.5`.

Opciones aprobadas que implementan las tareas: Lazo A, Respiro (tarea 4, D-166); primer turno D, un solo disparo (tarea 5, D-167); El Tahúr A, Corte (tarea 6, D-168); La Viuda B, recarga sin giro (tarea 7, D-169); Fogueo C, solo medida (tarea 14, D-170); evento C, mejora con precio (tareas 15 y 16, D-171); rarezas A + C (tarea 17, D-172). El commit de la Spec 014 ya está hecho (e04638a).

## Tareas

- [ ] 1. Diseño al día
  - `DISENO.md`: lo aprobado de esta Spec marcado **(no hecho)**; "El duelo" (quién empieza), Lazo, El Tahúr y La Viuda según la decisión.
  - `ROADMAP.md`: fila de esta Spec.
  - `DECISIONES.md`: ya lleva las decisiones de la aprobación; solo se comprueba que las referencias cuadran.
  - Comprobación: `check.ps1` (no cambia nada del juego).
  - _Todos_

- [ ] 2. Simulación que termina
  - Prueba que falla hoy: 6 Whisky contra El Capitán del Riel (`tests/test_bot_termina.lua`).
  - `Bot.load` con al menos una bala de daño, mecha o quemadura; `Sim.run_bullets` con claves ordenadas; mensaje del corte de seguridad con personaje, arma, rival, semilla y carga.
  - Prueba: `run_bullets` con 20 partidas da la misma salida dos veces.
  - Medida de R3.4 (jugador real sin balas de daño), solo anotada.
  - Comprobación: `check.ps1` y `--sim 2000` dos veces con la misma salida. Sin `rules_version` salvo que cambie el bot normal (si cambia, se sube y se dice).
  - _R3_

- [ ] 3. Línea base
  - `--sim 2000` copiado en `BITACORA.md` (el "antes" de la Spec, ya con la simulación fiable).
  - Reproducciones que faltan, como pruebas marcadas para fallar (se activan en su tarea): Recortada y Lazo con sus variantes (R1.1, R1.2) y primer turno de la Recortada (R2.2). Sin arreglar nada.
  - Comprobación: `check.ps1`. Sin `rules_version`.
  - _R1.1, R1.2, R2.2, R16_

- [ ] 4. Lazo sin bloqueo (pide aprobación si R1.4 cambia la IA)
  - Regla aprobada en R1.3 (propuesta A, Respiro, o la alternativa elegida), en `effects.lua` y el combatiente, para los dos lados; evento y línea de registro; previsión, intención y valor del bot.
  - Medida de R1.4 (rival `steady` con Recortada); si pide cambiar la IA, parar y proponer.
  - Pruebas: las de la tarea 3 pasan; un lado nunca pierde por Lazo dos disparos seguidos; el Lazo sigue funcionando una vez contra cada arma; determinismo y repetición.
  - Comprobación: `check.ps1`, `--sim 2000` antes y después. Sube `rules_version`.
  - _R1, R16_

- [ ] 5. Primer turno
  - Regla elegida en R2.3, con su tirada (si la hay) en un punto fijo de `Duel.new`; dato en `src/data/`; quién empieza expuesto por `Duel` para la carga y el cartel.
  - Pruebas: la de R2.2 pasa; misma semilla, mismo primer turno; fotos y repetición (`replay.lua`, `verify.lua`) siguen pasando.
  - Comprobación: `check.ps1`, `--sim 2000` antes y después (curva, relación de armas, tope PvP). Sube `rules_version`.
  - _R2, R16_

- [ ] 6. El Tahúr con cualquier arma
  - `kind` nuevo en `src/rules/traits.lua` y su dato en `characters.lua`, activado por los campos del arma; acción en el duelo y en el registro de acciones si la opción la tiene; bot.
  - Pruebas: actúa con Recortada, Carabina y Trilladora; con el revólver la huella de sus partidas no cambia; determinismo y repetición.
  - Comprobación: `check.ps1`, `--sim 2000` antes y después (mediana de El Tahúr por arma, relación de armas). Sube `rules_version`.
  - _R4_

- [ ] 7. La Viuda
  - Regla elegida en R5.2 en `traits.lua` y su dato; bot.
  - Pruebas: las de su rasgo puestas al día con la regla nueva; los casos de D-143 (Carabina y Recortada) siguen.
  - Comprobación: `check.ps1`, `--sim 2000` antes y después (curva de La Viuda). Sube `rules_version`.
  - _R5_

- [ ] 8. Pantalla de las reglas nuevas
  - Textos en `src/ui/text.lua` y dibujo de: el respiro del Lazo, el primer turno de un solo disparo (carga, botón de disparo y registro), el rasgo de El Tahúr por arma (selección y duelo, con su botón si lo tiene) y el de La Viuda. Ayuda de teclas en `options.keys` si hay tecla nueva.
  - Prueba: los textos caben; cada evento nuevo tiene línea de registro.
  - Comprobación: `check.ps1` y capturas (Recortada con Lazo, carga con "Primer turno: un solo disparo", El Tahúr con Carabina y Trilladora, La Viuda con revólver), leídas. Sin `rules_version`.
  - _R1.3, R2.3, R4.3, R5_

- [ ] 9. Apariencia por personaje
  - Prueba de R6.2 desde la calle, la selección y el Polvorín, con reinicio.
  - Arreglo si falla; si pasa, captura de la pantalla de aspectos y nombre del personaje si falta.
  - Comprobación: `check.ps1` y captura de aspectos de La Viuda y El Chico. Sin `rules_version`.
  - _R6_

- [ ] 10. HUD del rival con Carabina
  - Prueba de geometría de R7.2 que falla hoy; arreglo en `src/ui/`.
  - Comprobación: `check.ps1` y capturas con La Riflera, La Correcaminos y el jugador con Carabina. Sin `rules_version`.
  - _R7_

- [ ] 11. Piano en el suelo
  - Posición del piano en el Polvorín.
  - Comprobación: `check.ps1` y captura del Polvorín antes y después. Sin `rules_version`.
  - _R8_

- [ ] 12. Ajustes de pantalla
  - Comprobar y anotar lo que hay (R9.1). Ventana redimensionable y maximizable, escalado con bandas, "Píxel exacto", F11 y opción de pantalla completa sin bordes, ratón traducido al lienzo, y recordar modo, tamaño, posición y maximizada.
  - Pruebas: `to_canvas` en los bordes y en las bandas; escala entera y libre con 1280x720, 1920x1080 y 1366x768; lectura y escritura de las opciones nuevas; tamaño guardado que no cabe vuelve al de por defecto.
  - Comprobación: `check.ps1` y capturas a los tres tamaños y de Opciones, leídas. Sin `rules_version`.
  - _R9_

- [ ] 13. Fondo de los combates
  - `backdrop.lua`, dato de presentación por tramo y jefe, colores en `palette.lua`, animación lenta que se apaga con "Reducir destellos".
  - Prueba: cada rival tiene un fondo válido; el lienzo del fondo se crea una vez por duelo.
  - Comprobación: `check.ps1` y capturas de cada fondo con el revólver y la Trilladora, leídas. Sin `rules_version`.
  - _R10_

- [ ] 14. Fogueo en las ofertas: medida
  - Solo medida (D-170): en una copia temporal fuera del repositorio, Fogueo Común en `reward_pool`; `--sim 2000` frente al repositorio (elecciones del Fogueo, relación de armas, curva). Tabla en `BITACORA.md`.
  - Pregunta para `PRUEBA-015.md` (la escribe la tarea 18): qué quería decir "Fogueo deberían salir".
  - Sin cambiar código ni datos del repositorio. Comprobación: `check.ps1` del repositorio igual que antes. Sin `rules_version`.
  - _R12_

- [ ] 15. Evento de mejora: reglas y datos
  - Opción C (D-171): Plomo +2 de daño o Fogueo +2 de escudo, pagando 1 bala u 8 de salud máxima. Datos del evento y de la mejora en `src/data/`, regla en el efecto que toca, guardado en `run:to_data()` y en la foto, verificación del servidor, bot que lo elige.
  - Pruebas: la mejora se aplica a las balas que debe y no a otras; dura toda la partida; la foto juega con ella; misma semilla, misma partida.
  - Comprobación: `check.ps1`, `--sim 2000` antes y después. Sube `rules_version`.
  - _R13, R16_

- [ ] 16. Evento de mejora: pantalla
  - Pantalla del evento con sus opciones, marca en las balas mejoradas en la carga, el duelo y la cartuchera; textos.
  - Comprobación: `check.ps1` y capturas del evento y de una carga con una bala mejorada, leídas (`--event` o la opción de captura que exista). Sin `rules_version`.
  - _R13_

- [ ] 17. Balance de balas y rarezas (pide aprobación si algo queda fuera)
  - Tabla de parejas en `--sim` (sin cambiar reglas). Ajuste de R11 en copias temporales fuera del repositorio, después R14 con A + C (D-172): pesos desde 45 / 30 / 17 / 8 y garantía de una Rara o mejor en la recompensa de jefe y Most Wanted (regla de sorteo con prueba: mismas tiradas; sin Rara en el grupo, sorteo normal). Dos rondas como mucho; la tercera solo con aprobación.
  - Cada cambio en `DECISIONES.md` con la medida antes y después; los pendientes de D-164 en la tabla final.
  - Comprobación: `check.ps1` y `--sim 2000` final en `BITACORA.md` junto a la línea base de la tarea 3. Sube `rules_version`.
  - _R11, R14_

- [ ] 18. Guía de prueba conjunta
  - `Revolver/docs/PRUEBA-015.md`: lo de esta Spec y lo pendiente de `docs/PRUEBA-014.md` (sus tres partes y sus preguntas), con las preguntas del criterio de éxito de las dos Specs y la pregunta de la tarea 14 (qué quería decir "Fogueo deberían salir"). Sin código.
  - Comprobación: cada orden de la guía se ejecuta una vez y arranca (`--frames 5`, `RUN OK`).
  - _R15_

- [ ] 19. Zip de prueba (pide aprobación para entregarlo)
  - `tools\build.ps1`: `Revolver\build\Revolver-windows.zip` con el `rules_version` final, comprobado en una copia temporal con `--frames 5`.
  - Tras la prueba, recoger las respuestas en `BITACORA.md` y convertirlas en propuestas, sin código. Con esto se cierran también la tarea 15 de la Spec 014 y esta.
  - _R15_
