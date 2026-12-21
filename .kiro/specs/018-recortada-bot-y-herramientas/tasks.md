# Tareas: 018 Recortada, bot y herramientas

Una tarea cada vez; al terminar, `check.ps1` (o `-Rapido` donde se indique), entrada en `BITACORA.md`, actualizar `ESTADO.md` solo en lo que deje de ser cierto, commit propuesto y parar. Toda regla nueva o cambiada lleva prueba. Números en `src/data/`; valores en `design.md`.

## Parte 1: la Recortada

- [x] **1. Diseño al día.** Marcar en `DISENO.md` la sección "Spec 018" como **(no hecho)** (ya puesta por el diseñador) y comprobar que las referencias D-209 a D-214 cuadran con `DECISIONES.md`. Fila en `ROADMAP.md` si procede. Sin `rules_version`. (R1 a R8)

- [x] **2. Primer turno de la Recortada (R1).** `src/data/weapons.lua`, `shotgun`: `first_turn_free = true`, y ajustar el texto de `con` si nombra el límite. Actualizar el texto de la Recortada en las pruebas de la selección si cambia. Prueba: la Recortada descarga los dos caños en el primer turno; la carga, el botón y el registro ya no anuncian "Primer turno: un solo disparo" con la Recortada (como la Trilladora). Subir `rules_version` (40), regenerar huella (`--golden write`), anotar en `BITACORA.md`. `check.ps1` completo: comparar `--sim 2000` con la línea base (relación de armas, tope PvP, curva de la Recortada). Captura con `--char` + Recortada del primer turno (leer el PNG). (R1, R8)

- [x] **3. Efecto `shield_on_reload` y combo Dos tiempos (R2).** `src/rules/effects.lua`: entrada `shield_on_reload { amount }` en `combo_catalog` y su función (escudo al tirador al recargar, una vez por recarga), prueba en `tests/test_effects.lua`. `src/data/combos.lua`: `own.shotgun = "dos_tiempos"` y la entrada `dos_tiempos` (Fogueo en `last_loaded`, `shield_on_reload`, `amount = 4`). Validación de datos acepta el efecto nuevo. Prueba de reglas del combo (dos lados). `src/ui/text.lua`: nombre y texto de Dos tiempos. Subir `rules_version` (41), regenerar huella, anotar. `check.ps1` completo: `--sim 2000`, mirar si Dos tiempos domina (R2.6). (R2, R3.3, R8)

- [x] **4. Pantalla de Dos tiempos (R2.5).** Cordón entre la recámara del Fogueo y la etiqueta del combo en la carga y el duelo, línea del panel de la bala, texto flotante y línea de registro al dar el escudo, intención del rival. Solo `src/ui/`, sin `rules_version`. Capturas de la carga y del duelo con Dos tiempos (leer los PNG). `check.ps1 -Rapido`. (R2.5)

- [x] **5. (medido con `--sim 300`; relación 2,25 y duelo 1 al 100 % aceptados como conocidos hasta la Parte 2, D-215) Números y balance de la Recortada (R3).** Con R2+R3 puestos, `--sim 2000` y comprobar R3.4: relación de armas ≤ 2,0; ningún jugable pasa el tope PvP del 10 % por la Recortada; duelo 1 ≤ 99 %. Si no cuadra por la Recortada, aplicar la palanca `max_hp_mod = -6` (R3.1) o bajar `amount` de Dos tiempos / cambiarlo por `on_reload` (R2.6), medir de nuevo y, si se aplica, subir `rules_version` y regenerar huella. El Predicador con Recortada: anotar su tope PvP (informativo); si con -6 no baja del 10 %, dejarlo en `ESTADO.md` como riesgo y elevar al usuario. Antes/después a `BITACORA.md`. (R3, R8)

- [x] **6. (hecha; con D-215 el rival también descarga los dos caños, `rules_version` 42; medida con `--sim 300`) Quién dispara primero en "Al azar" (R4, D-207).** `src/data/azar.lua`: `first_shooter` por arma (`shotgun = "rival"`, resto jugador). El duelo del modo "Al azar" lee `first_shooter` del arma sorteada; los otros modos no cambian. Prueba de que solo cambia el modo "Al azar". Subir `rules_version` (42), regenerar huella (añadir/actualizar el caso del modo al azar). `check.ps1` completo: `--sim 2000`, comprobar R4.2 (Recortada 45-65 %, total 50-60 %); ajustar la base de Plomo o el `first_shooter` si hace falta. Antes/después a `BITACORA.md`. (R4, R8)

## Parte 2: bot fiable

- [x] **7. (medida con `--sim 300` por encargo, no 2000; tabla en `BITACORA.md`) Medida de partida del bot.** `--sim 2000` antes de tocar el bot: guardar en `BITACORA.md` la tabla "Comparación con el bot aleatorio", la curva de la Trilladora, la Dinamita×Plomo y los % elegidos de Esquiva, Whisky y Lazo. Sin cambios de código. (R5.4)

- [x] **8. (hecha: valoración situacional solo en la carga y la recompensa, `src/data/bot.lua`; medida con `--sim 300`, el 2000 queda para la tarea 12; sin `rules_version`, huella regenerada) Esquiva, Whisky y Lazo situacionales (R5.1, R5.2).** `src/rules/bot.lua`: valorar la Esquiva según el mayor disparo que el bot podría recibir, el Whisky según la salud perdida (umbrales de salud desde `src/data/run.lua`) y el Lazo por negar el próximo disparo fuerte del rival. Solo heurística del bot; sin reglas nuevas. Pruebas de la heurística (`tests/`). `--sim 2000`: los % elegidos de esas balas suben y su uso es efectivo; la curva general no empeora. Si cambia un resultado con semilla (fotos/intención), subir `rules_version` y regenerar huella (R8). Antes/después a `BITACORA.md`. (R5.1, R5.2, R5.5)

- [x] **9. (hecha: el calentón se queda como está, recargar más no ayudó; el aviso pasa a medirse con `Sim.bot_below_random`; medida con `--sim 300`, el 2000 queda para la tarea 12) Calentón de la Trilladora (R5.3).** Revisar `Duel.hot_choice` y el ritmo disparar/recargar del bot con la Trilladora para que no desperdicie ráfagas ni recargue de más. `--sim 2000`: la mediana del bot con la Trilladora iguala o supera la del bot aleatorio para cada personaje y desaparece el aviso `Bot no fiable con Trilladora`. Comprobar que la Dinamita con Trilladora baja de 2,14 hacia 2,0 sin tocar la bala (R5.4). Si cambia un resultado con semilla, `rules_version` + huella (R8). Antes/después a `BITACORA.md`. (R5.3, R5.4, R5.5)

## Parte 3: herramientas y estado

- [x] **10. Comprobación rápida (R6).** `tools/check.ps1`: `param([switch]$Rapido)`; con `-Rapido`, correr pruebas (incluida la huella) y los arranques con captura, saltar la simulación de 2000 partidas; sin el conmutador, igual que hoy. Conservar mensajes y códigos de salida. Probar las dos ramas (`-Rapido` termina sin simular y en verde; completa igual que antes). Documentar en `AGENTS.md` (regla 4) y `COMO-CAMBIAR.md` (sección "Después de cualquier cambio"). Sin `rules_version`. (R6)

- [ ] **11. `ESTADO.md` a una pantalla (R7).** Copiar el historial largo de "Siguiente sesión" (Specs 008 a 017) al final de `BITACORA.md` bajo un encabezado fechado; comprobar con frases ancla que está copiado. Recortar `ESTADO.md` a fase, qué falta, riesgos abiertos (relación de armas, tope PvP, El Predicador, El Juez, `el duelo del bot no termina`, Recortada con Lazo en los dos caños) y pendiente del usuario (`PRUEBA-JUGADORES.md`). No perder ninguna decisión ni riesgo vigente. Sin `rules_version`. `check.ps1 -Rapido`. (R7)

## Cierre

- [ ] **12. Comprobación final y prueba del usuario.** `check.ps1` completo en verde (pruebas, arranques, simulación). Resumen del antes/después de balance en `BITACORA.md`. Rehacer el zip si lo pide el usuario. Pedir al usuario que juegue la Recortada (primer turno doble y Dos tiempos) y el modo "Al azar", y recoger sus respuestas. (R1 a R7)

## Notas

- El Predicador sigue bloqueado: no se desbloquea ni se rediseña (fuera de alcance).
- Ningún cambio toca los sucesos, la bala Ráfaga, la Armería ni el modo "Al azar" salvo el `first_shooter` de la tarea 6.
- Dos intentos y parar: si algo no cuadra tras dos intentos razonables, anotarlo en `ESTADO.md` y preguntar.
- Parte 1 construida con `--sim 300` por encargo (no `--sim 2000`): la medida con 2000 partidas y el `check.ps1` completo quedan para la tarea 12. Resultado y decisión en D-215 y `BITACORA.md`.
