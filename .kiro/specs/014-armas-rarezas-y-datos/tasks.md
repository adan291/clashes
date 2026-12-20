# Tareas: 014 Trilladora de 9, daño por arma, rarezas y efectos en datos

Estado: aprobadas por el usuario el 2026-12-18 (D-156 a D-161). Requisitos en `requirements.md` y diseño en `design.md`.

Cada tarea termina con:
- `Revolver/tools/check.ps1` en verde.
- `BITACORA.md` y `ESTADO.md` al día.
- El commit propuesto, sin ejecutar.

Si la tarea toca pantalla, lleva captura con `--frames` y `--shot`, mirada antes de darla por buena. Cada tarea que cambia reglas o números sube `rules_version` (D-113); las de la reorganización no, porque la huella debe salir igual. **Una tarea cada vez, y una sola sesión trabajando a la vez en el repositorio.** Las tareas marcadas "pide aprobación" paran y esperan al usuario.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/014-armas-rarezas-y-datos/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos, design.md y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | `claude-sonnet-5.5` |
| 2. Línea base y huella | `claude-sonnet-5.5` |
| 3. Intérprete de efectos: balas (pide aprobación) | `claude-opus-5.5` |
| 4. Intérprete: rasgos de personaje | `claude-opus-5.5` |
| 5. Intérprete: combos, armas, rivales y validación | `claude-opus-5.5` |
| 6. Escala de salud y daño | `claude-opus-5.5` |
| 7. Daño por arma | `claude-opus-5.5` |
| 8. Trilladora de 9: reglas y datos | `claude-opus-5.5` |
| 9. Trilladora: dibujo propio | `claude-sonnet-5.5` |
| 10. Rarezas: datos y sorteo | `claude-opus-5.5` |
| 11. Rarezas: pantalla | `claude-sonnet-5.5` |
| 12. Simulación: informe nuevo | `claude-sonnet-5.5` |
| 13. Medida y ajuste (pide aprobación si algo queda fuera) | `claude-opus-5.5` |
| 14. Guía "Cómo cambiar" | `claude-sonnet-5.5` |
| 15. Prueba del usuario (pide aprobación) | `claude-sonnet-5.5` |

La revisión de cada tarea de código (2 a 13) la hace `revolver-reviewer` con `gpt-5.6-sol`, distinto de los dos modelos que implementan; solo lee y compara con la Spec. Una tarea en `claude-sonnet-5.5` que falle dos veces en lo mismo se repite en `claude-opus-5.5`.

## Tareas

- [ ] 1. Diseño al día
  - `DISENO.md`: Trilladora de 9 con calentón (marcado **(no hecho)**), escala, daño por arma, rarezas y efectos en datos, según lo aprobado.
  - `ROADMAP.md`: fila de esta Spec.
  - `DECISIONES.md`: ya lleva las decisiones del usuario de la aprobación; solo se comprueba que las referencias cuadran.
  - Comprobación: `check.ps1` (no cambia nada del juego).
  - _Todos_

- [ ] 2. Línea base y huella
  - `tests/golden/` con la huella de las partidas de `design.md` y `tests/test_huella.lua`. Modo `--golden write` para regenerarla.
  - `--sim 2000` de la línea base copiado en `BITACORA.md` (es el "antes" de toda la Spec).
  - Pruebas: la huella sale igual dos veces seguidas; cambiar a mano un número de una bala en una copia hace fallar la prueba y dice la partida, el duelo y el evento.
  - Comprobación: `check.ps1` (incluye la prueba nueva). Sin `rules_version`.
  - _R7.1_

- [ ] 3. Intérprete de efectos: balas (pide aprobación)
  - `src/rules/effects.lua` con el catálogo y el intérprete. `effects` en cada bala de `src/data/bullets.lua`. `src/rules/bullets.lua` pasa a llamar al intérprete; los efectos del disparo entero (Cierre, Metralla, Trébol) salen de `duel.lua` al momento `after_shot`.
  - Catálogo cerrado (R5.2, opción A): los datos eligen efectos y números; el momento de cada efecto lo fija el catálogo.
  - Pruebas: las de hoy de cada bala sin tocar; la huella igual; `consumes_bonus` sale de los efectos.
  - **Parada:** enseñar al usuario `src/data/bullets.lua` tal como queda y preguntar si lo entiende y lo tocaría así. Si pide cambios de formato, hacerlos antes de la tarea 4.
  - Comprobación: `check.ps1` con la huella igual. Sin `rules_version`.
  - _R5.1, R5.2, R5.6_

- [ ] 4. Intérprete: rasgos de personaje
  - `trait` como tabla en `src/data/characters.lua` y sus manejadores. Fuera de `duel.lua`: `cross_rounds` (y su lectura de `CharData.juana`), el doble de El Chico, la cadena de El Predicador, el umbral de La Viuda y la elección del Tahúr (las tiradas del generador, en el mismo orden).
  - Fotos y pistoleros del pueblo con el formato viejo de `trait` se leen igual (conversión al cargar), para no invalidar fotos locales.
  - Pruebas: las de cada rasgo sin tocar; la huella igual; una foto con `trait` en texto se juega igual.
  - Comprobación: `check.ps1` con la huella igual. Sin `rules_version`.
  - _R5.3, R5.6_

- [ ] 5. Intérprete: combos, armas, rivales y validación
  - Efectos de combo con el intérprete (`apply_combo` y el Salto de plata de `fire`).
  - Validación de datos (R5.7) al arrancar y en `--test`, con mensajes en español.
  - `tests/test_separacion.lua` (R5.8).
  - Pruebas: un error de cada tipo en una copia de los datos da su mensaje; la huella igual.
  - Comprobación: `check.ps1` con la huella igual. Sin `rules_version`.
  - _R5.4, R5.5, R5.7, R5.8_

- [ ] 6. Escala de salud y daño
  - Multiplicar por la escala aprobada los números de `design.md` ("Escala y daño por arma"). Bot con los umbrales de salud escalados.
  - Pruebas: las que comprueban números concretos se ponen al día con la escala; una prueba nueva comprueba que la salud de cada personaje y el daño de cada bala son múltiplos de la escala.
  - Comprobación: `check.ps1`, `--sim 2000` frente a la línea base (R2.2, diferencia anotada) y huella regenerada a propósito. Sube `rules_version`.
  - _R2.1, R2.2_

- [ ] 7. Daño por arma
  - `damage_mod` y `damage_mod_name` en `weapons.lua` (todas a 0 salvo lo aprobado para la Trilladora, que entra en la tarea 8), regla en el efecto `damage`, `parts.weapon`, previsión, intención, registro y valor del bot.
  - Pruebas: con -1, Plomo, Doble (por impacto), Plata (a la base), Punta hueca (con y sin escudo) y Postas; nunca menos de 1; no toca quemadura, mecha, escudo ni curación; vale para el rival; la previsión coincide con el disparo.
  - Comprobación: `check.ps1` y `--sim 2000` (igual que tras la tarea 6 con todo a 0). Sube `rules_version` solo si cambia algún número.
  - _R2.3 a R2.5_

- [ ] 8. Trilladora de 9: reglas y datos
  - `capacity` 9, `damage_mod` aprobado, textos `pro` y `con`. El Molinero con tambor de 9 y Hilario Hierro con carga de 9.
  - Sin regla nueva para la ráfaga vacía (R1.4, opción A).
  - Pruebas:
    - Una ráfaga es un turno: quemadura y mecha bajan 1 por ráfaga (R1.3).
    - Secuencia con la cartuchera inicial: ráfaga, turno caliente, ráfaga con un clic y recarga obligatoria en el turno caliente, sin turno de espera extra (R1.4).
    - El calentón sigue igual con 9 (las pruebas de la Spec 013 sin tocar).
    - Fotos de la Trilladora con 6 recámaras se leen y se juegan (R1.7).
    - Determinismo y repetición.
  - Comprobación: `check.ps1` y `--sim 2000` anotado (sin ajustar). Sube `rules_version`.
  - _R1, R9_

- [ ] 9. Trilladora: dibujo propio
  - `layout = "gatling"`, geometría por `layout` en la carga, el duelo y la selección, marca de la ráfaga, aspecto en turno caliente.
  - Prueba: con el revólver la geometría no cambia (mismas posiciones que hoy); con la Trilladora salen 9 recámaras en 3 grupos y la marca cubre las 3 de `index_ahead(0..2)`.
  - Comprobación: `check.ps1` y capturas de `--char chico --weapon gatling` en la carga, en el duelo frío, en el turno caliente y con El Molinero de rival (leídas antes de darla por buena). Sin `rules_version`.
  - _R3_

- [ ] 10. Rarezas: datos y sorteo
  - `src/data/rarities.lua` con 4 rarezas (Común 55, Poco común 28, Rara 14, Legendaria 3; R4.2), `rarity` en cada bala, `Events.draw` con pesos y `boss_weights` en jefe y Most Wanted.
  - Pruebas: mismo número de tiradas que hoy; balas distintas en una oferta; con 100 000 sorteos los porcentajes quedan a menos de 1 punto de los pesos; peso 0 quita la rareza; las balas de arma solo con su arma; vendedor y diligencia sin balas de arma.
  - Comprobación: `check.ps1` y `--sim 2000` anotado. Sube `rules_version`.
  - _R4.1 a R4.6_

- [ ] 11. Rarezas: pantalla
  - Marco y nombre de la rareza en la recompensa, el vendedor y la diligencia. Textos en `text.lua`.
  - Prueba: cada rareza tiene color y texto; los textos caben en la tarjeta.
  - Comprobación: `check.ps1` y capturas de una recompensa con una de cada rareza y de la de jefe. Sin `rules_version`.
  - _R4.7_

- [ ] 12. Simulación: informe nuevo
  - Secciones de `design.md` ("Bot y simulación"). Sin cambiar reglas ni números.
  - Prueba: con 20 partidas el informe sale sin errores ni divisiones por cero.
  - Comprobación: `check.ps1` y salida de `--sim 2000` en `BITACORA.md`.
  - _R4.8, R7.2, R8_

- [ ] 13. Medida y ajuste (pide aprobación si algo queda fuera)
  - Ajustar solo las palancas de R8.2 hasta los objetivos de R8.1, en copias temporales fuera del repositorio. Dos rondas como mucho. Cada cambio en `DECISIONES.md` con la medida antes y después.
  - Si tras dos rondas algo sigue fuera, parar y proponer.
  - Comprobación: `check.ps1` y `--sim 2000` final en `BITACORA.md` junto a la línea base de la tarea 2. Sube `rules_version` si cambia algún número.
  - _R8_

- [ ] 14. Guía "Cómo cambiar"
  - `Revolver/docs/COMO-CAMBIAR.md` según R6, con ejemplos copiados de los datos finales.
  - Comprobación: seguir la guía en una copia temporal para cambiar el daño del Plomo y el `damage_mod` de un arma; `check.ps1` en esa copia da el fallo o el aviso que la guía dice. El repositorio no cambia salvo la guía.
  - _R6_

- [ ] 15. Prueba del usuario (pide aprobación)
  - Ejecutable y guía corta (`docs/PRUEBA-014.md`) con las preguntas del criterio de éxito: una partida con la Trilladora, una con el revólver mirando las rarezas, y cambiar una bala con `COMO-CAMBIAR.md`.
  - Recoger las respuestas en `BITACORA.md` y convertirlas en propuestas. Sin código.
  - _Criterio de éxito_
