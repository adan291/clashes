# Tareas: 012 Combos y sucesos

Estado: borrador, pendiente de aprobación. Empieza tras el bloque D de las notas de juego (D-123). Cada tarea termina con `Revolver/tools/check.ps1` en verde, `BITACORA.md` y `ESTADO.md` al día y commit propuesto (no ejecutado). Si la tarea toca pantalla, captura con `--frames` y `--shot`, mirada antes de darla por buena. Cada tarea que cambia reglas o números sube `rules_version` (D-113). **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.** Las tareas marcadas "pide aprobación" paran y esperan al usuario.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/012-combos-y-sucesos/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. La Viuda: reglas y bot | Auto |
| 3. La Viuda: pantalla | Auto |
| 4. Sucesos: sorteo y aviso | **Opus** |
| 5. Sucesos: pago, rival y bot | **Opus** |
| 6. Sucesos: pantalla | Auto |
| 7. Combos: reglas | **Opus** |
| 8. Combos: intención y bot | Auto |
| 9. Combos: pantalla | Auto |
| 10. Cerrar sin girar | Auto |
| 11. Vistazo (hipótesis) | Auto |
| 12. Balas de arma: reglas | **Opus** |
| 13. Balas de arma: oferta y pantalla | Auto |
| 14. Simulación: informe nuevo | Auto |
| 15. Medida y ajuste | **Opus** |
| 16. Prueba del usuario | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [x] 1. Diseño al día
  - Pasar a `DISENO.md` lo aprobado de esta Spec, marcado **(no hecho)**: rasgo nuevo de La Viuda, sucesos, combos, cerrar sin girar, Vistazo como hipótesis y balas de arma. Añadir la Spec a `ROADMAP.md`. Registrar en `DECISIONES.md` una decisión por punto con lo que el usuario apruebe o cambie. Sin código.
  - Comprobación: `check.ps1` en verde (no cambia nada del juego).
  - _Todos_

- [x] 2. La Viuda: reglas y bot
  - `forced_reload_at` en `src/data/characters.lua`; `must_reload()` lo lee con el tope `capacidad - 2`. `live_left` en el evento `reload`. Texto del rasgo en datos. El bot no cambia: ya recarga cuando es obligatorio.
  - Pruebas: con 1 bala viva la recarga es obligatoria y no cuesta el turno; con 2 no se puede recargar; con la Recortada el umbral es 0; con la Carabina cuentan solo las balas por delante; la bala viva vuelve a la cartuchera; mismo duelo con la misma semilla, mismos eventos.
  - Comprobación: `check.ps1` y `--sim 2000` anotado en `BITACORA.md` frente a R1.8. Si no se cumple, una sola prueba más con `forced_reload_at` y, si sigue fuera, la reserva (`hp` 22) para decidir en la tarea 15. No pasar de dos intentos.
  - _R1.1 a R1.6, R1.8_

- [x] 3. La Viuda: pantalla
  - Cartel "ÚLTIMA BALA: RECARGA", línea de registro y texto del rasgo en la selección.
  - Prueba: los textos salen de `src/ui/text.lua` y la regla de UI no recalcula nada (lee `must_reload()` y `live_left`).
  - Comprobación: `check.ps1` y captura con `--char viuda --seed N --keys ...` en el turno en que le queda 1 bala; mirar que el cartel no pisa el titular ni los botones.
  - _R1.7_

- [x] 4. Sucesos: sorteo y aviso
  - `src/data/incidents.lua` con los 4 sucesos y sus números. La partida decide si el duelo permite suceso (desde el duelo 3, sin jefe, sin condición, fuera de práctica) y lo pasa a `Duel.new`. `Duel.new` sortea con el generador del duelo, tras los giros iniciales: si hay, cuál y en qué turno. Evento `incident_warn` al empezar ese turno del jugador, con el turno de pago de cada lado. Todavía sin pago.
  - Pruebas: nunca en el duelo 1, con jefe, con condición ni en práctica; con la misma semilla sale el mismo suceso en el mismo turno; la frecuencia en 2000 duelos permitidos está cerca de 1 de 2; un duelo sin suceso permitido no saca números de más del generador (sus eventos no cambian frente a antes); el aviso sale después de quemaduras y pérdida de escudo.
  - Comprobación: `check.ps1`.
  - _R2.1 a R2.3, R2.11, R7.2_

- [ ] 5. Sucesos: pago, rival y bot
  - Pago al empezar el turno siguiente de cada lado: fase `"incident"` y `player_pay_incident("bullet" | "penalty")` cuando el jugador puede elegir; castigo directo si no tiene balas válidas. Recámaras pagadas = las que dispararían más tarde. Pérdida de salud sin bajar de 1 (no es daño); quemadura normal en el Granero. Espera de recarga respetada. Rival y bots según R2.8. Eventos `incident_choice`, `incident_pay`, `spent` con `incident = true`, `hp_loss`.
  - Pruebas: un caso por suceso con bala y con castigo; se gasta la recámara más lejana y el puntero no se mueve; si se gasta la actual, el siguiente disparo es clic; el castigo no mata ni lo para el escudo; la quemadura del Granero sí la para el escudo; el Cazarrecompensas con 1 sola bala viva cobra castigo; quien espera una recarga paga en su turno real; acción no válida en fase `"incident"` lanza error sin tocar nada; el duelo que acaba antes no cobra; determinismo.
  - Comprobación: `check.ps1` y `--sim 2000` anotado frente a R2.12.
  - _R2.4 a R2.9_

- [ ] 6. Sucesos: pantalla
  - Cartel "SUCESO" con la frase del aviso, recordatorio bajo el titular, botones [1] y [2] con las recámaras resaltadas, líneas de registro de los dos lados. `--incident ID` para capturas. Textos en `src/ui/text.lua`.
  - Prueba: con la cola de animación llena se ignoran 1 y 2 (D-013); cada evento de suceso tiene línea de registro.
  - Comprobación: `check.ps1` y tres capturas: el aviso, la elección y el registro tras pagar. Mirar que caben en la columna central de 144 px.
  - _R2.10_

- [ ] 7. Combos: reglas
  - `src/data/combos.lua` con Mecha corta, Nudo y Salto de plata. Función pura de vecindad en el orden de disparo (circular, fila, dos caños). Comprobación al resolver cada recámara, también en las dos de El Chico y en las ráfagas. Eventos `combo`, `fuse` con `turns = 1`, `shield_break`, `pointer_skip`.
  - Pruebas: cada combo con cualquiera de los 6 giros iniciales; la vecina gastada cuenta (Mecha corta, Nudo); la vecina tiene que ser hueco en el momento (Salto); la recámara 1 del revólver tiene a la 6 detrás y la 1 de la Carabina no tiene a nadie; el Nudo sin escudo no hace nada; la Esquiva sigue anulando; el salto en la Carabina sin balas por delante lleva a recarga obligatoria; el tope de 2 mechas se mantiene; los combos valen también para el rival; determinismo.
  - Comprobación: `check.ps1`.
  - _R3.1 a R3.4, R3.6, R3.7_

- [ ] 8. Combos: intención y bot
  - `Duel:visible(side)` marca `combo = id` y simula el salto del puntero en la intención. El bot de carga (`Bot.load`) junta parejas de combo cuando tiene sus balas.
  - Pruebas: la intención del rival anuncia el combo y su siguiente bala tras un salto coincide con lo que dispara de verdad; con Tormenta no se ve nada; el bot coloca Fuego justo antes de Dinamita si tiene las dos.
  - Comprobación: `check.ps1` y `--sim 2000` anotado frente a R3.9.
  - _R3.5, R3.9_

- [ ] 9. Combos: pantalla
  - Marca entre las recámaras que forman combo en la carga y en el duelo, línea del combo en la descripción de la bala, texto flotante y registro al activarse, etiqueta en "Ahora", "Luego" e "Intención".
  - Prueba: los textos de los 3 combos salen de `src/ui/text.lua` y caben en una línea del panel de la carga.
  - Comprobación: `check.ps1` y capturas de la carga con una pareja montada (`--add fuego,dinamita`) y del duelo cuando salta la Mecha corta.
  - _R3.8_

- [ ] 10. Cerrar sin girar
  - `hold_spin_cost` en `src/data/weapons.lua`; `player_reload_close(carga, { hold = true })`; evento `spin` con `held = true`. Tecla G en la recarga, textos y registro. Regla del bot de R4.1.
  - Pruebas: deja el puntero en la 1 y gasta 1 giro; sin giros, con Mediodía o con un arma que no gira se rechaza sin cambiar nada; vale en la recarga gratis de La Viuda; con El Tahúr no hay elección de giro.
  - Comprobación: `check.ps1`, captura de la pantalla de recarga con las dos opciones y `--sim 2000` anotado frente a R4.3.
  - _R4.1, R4.3_

- [ ] 11. Vistazo (hipótesis) — pide aprobación
  - Antes de empezar, preguntar al usuario si se hace ahora o tras la prueba de la tarea 16. Si se hace: `reveal_per_spin`, `Duel:visible("rival")` con más entradas, evento `reveal`, recámaras del rival descubiertas en pantalla.
  - Pruebas: cada giro voluntario descubre una más; la recarga no las borra; con Tormenta nada; el bot no cambia.
  - Comprobación: `check.ps1` y captura tras dos giros.
  - _R4.2_

- [ ] 12. Balas de arma: reglas
  - Postas, Cierre, Metralla y Trébol en `src/data/bullets.lua` y su resolución en las reglas, sin nombrar armas. Evento `bullet_effect`; `reload` con `free = true` para el Cierre.
  - Pruebas: Postas con un caño y en descarga doble (escudo por impacto); Cierre como última de la fila y no última, sin acumular; Metralla con la ráfaga entera con daño y con un impacto parado por escudo; Trébol tras giro voluntario del mismo turno y tras giro de recarga (no devuelve); cada una en un tambor de otra arma se resuelve igual; determinismo.
  - Comprobación: `check.ps1`.
  - _R5.2, R5.4 a R5.6_

- [ ] 13. Balas de arma: oferta y pantalla
  - `weapon_pool` en `src/data/run.lua`; la recompensa lo suma al grupo según el arma de la partida (el vendedor y la diligencia no). Sprites e iconos en código, descripción y registro. Valor para el bot.
  - Pruebas: cada bala solo sale con su arma; el orden del generador de la partida con el revólver sin Trébol queda documentado; la oferta sigue sin repetir balas.
  - Comprobación: `check.ps1` y captura de una recompensa con la bala de arma (`--char chico` con cada arma, `--reward`).
  - _R5.1, R5.3, R5.7_

- [ ] 14. Simulación: informe nuevo
  - `--sim` informa sucesos, combos, cierres sin girar, balas de arma y las recargas de La Viuda (R6.1). Sin cambiar números.
  - Prueba: el informe sale con 20 partidas sin errores y sus totales cuadran (por ejemplo, pagos = sucesos avisados que llegaron a cobrarse).
  - Comprobación: `check.ps1` y salida de `--sim 2000` en `BITACORA.md`.
  - _R2.12, R3.9, R4.3, R5.8, R6.1_

- [ ] 15. Medida y ajuste
  - Ajustar solo números de `src/data/` (R6.3) hasta los objetivos de R6.2: curva R5.2, La Viuda (R1.8) y relación de armas de 2 como mucho. Cada cambio en `DECISIONES.md` con la medida antes y después. Decidir aquí la reserva de La Viuda si hizo falta. Si tras dos rondas la relación de armas sigue por encima de 2, parar y proponer (R6.4).
  - Comprobación: `check.ps1` y `--sim 2000` final en `BITACORA.md`.
  - _R6.2 a R6.5_

- [ ] 16. Prueba del usuario
  - Preparar el ejecutable y una guía corta: tres partidas, una con La Viuda y una con un arma que no sea el revólver, y las preguntas del criterio de éxito. Recoger sus respuestas en `BITACORA.md` y convertirlas en propuestas concretas (decidir Vistazo y Trébol, quitar o ajustar sucesos y combos). Sin código.
  - _Criterio de éxito_
