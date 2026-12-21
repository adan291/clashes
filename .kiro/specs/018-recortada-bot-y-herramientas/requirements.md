# Requisitos: 018 Recortada, bot y herramientas

Estado: **aprobada por delegación del usuario el 2026-12-21** (D-209 a D-214). El usuario pidió "darle una vuelta a la escopeta" (que la primera vez deje disparar doble y que los combos den más valor a dos balas y a recargar) y "aplicar también lo que hablamos antes" (bot fiable y herramientas), y delegó los detalles en el diseñador: "Como experto en desarrollo de videojuegos y de balanceo, decide lo mejor para el juego y la jugabilidad".

Cada punto lleva su etiqueta: **Aprobado** (lo pidió o decidió el usuario), **Delegado** (lo decidió el diseñador por delegación; su D está en `DECISIONES.md`) o **Hipótesis** (se mide con `--sim` y se ajusta con su palanca). Números concretos en `design.md`; al construir van a `src/data/`. `rules_version` de partida: 39 (D-208).

## Situación que la motiva

- **La Recortada no dispara doble en el primer turno.** El límite del primer turno (D-167, `first_turn_limit = 1` en `src/data/run.lua`) recorta a un caño el primer disparo de quien empieza, que siempre es el jugador. Con la Recortada eso mata su identidad justo en el primer cruce: su gracia es descargar los dos caños. El usuario: "la primera vez no te deja disparar doble que no tiene sentido". La Trilladora ya se exceptuó (D-208, `first_turn_free`); el mismo dato existe para la Recortada sin usar.
- **La Recortada no premia recargar.** Recarga 2,6 a 4,1 veces por duelo (`--sim 300`), mucho más que cualquier otra arma (el revólver, la Carabina y la Trilladora rondan 1 por duelo), y esa recarga no da nada. El usuario: "deberia potenciar combos para darle mas valor a dos balas y recargar".
- **El bot sesga el balance.** El bot no valora la Esquiva, el Whisky ni el Lazo según la situación (en `--sim` esas balas hacen 0 de daño y se eligen poco) y juega la Trilladora peor que el bot aleatorio (`Bot no fiable con Trilladora` en `--sim`). Por eso la Dinamita mide 2,14 veces el Plomo con la Trilladora (objetivo 2) y la curva de la Trilladora no es de fiar.
- **`check.ps1` tarda casi 5 minutos**, casi todo en la simulación de 2000 partidas; cada iteración se frena. `ESTADO.md` se ha vuelto un historial de 44 KB cuando debería caber en una pantalla.
- **D-207 quedó pendiente:** en el modo "Al azar" de La Horca el jugador gana el 84,5 % con la Recortada porque dispara primero (objetivo 45-65 %). La propuesta era que con la Recortada empiece el rival. Se decide aquí porque el cambio del primer turno (R1) la hace más urgente.

## Mensajes del usuario (mandan sobre cualquier resumen)

> La escopeta tambien hay quedarle una vuelta porque la primera vez no te deja disparar doble que no tiene sentido y deberia potenciar combos para darle mas valor a dos balas y recargar. No hagas solo esto aplica tambien lo que hablamos antes.

De la misma conversación, lo que "hablamos antes" y entra en esta Spec: el bot que no valora Esquiva, Whisky ni Lazo y juega mal la Trilladora; separar una comprobación rápida de la simulación en `check.ps1`; y dejar `ESTADO.md` en una pantalla. (El calentón de la Trilladora "3 disparos, se calienta, recargar" ya se arregló en D-208: la Trilladora dispara su ráfaga entera desde el primer turno.)

## Objetivo

Que la Recortada funcione como arma de descarga doble desde el primer disparo y que recargar sea parte de su juego, sin romper el tope PvP ni la relación de armas. Que el bot de la simulación valore las balas defensivas y de control y juegue bien el calentón, para que el balance que se mide sea de fiar. Y que trabajar sea más rápido: una comprobación corta sin simulación y un `ESTADO.md` que se lea de un vistazo.

## Pilares (`.kiro/steering/product.md`)

| Requisito | Pilar que refuerza |
| --- | --- |
| R1 Primer turno de la Recortada | Legible en 10 segundos (el arma se comporta igual desde el turno 1; su freno, la recarga obligatoria, se ve) y Suerte que se controla (eliges cuándo descargar los dos caños) |
| R2 Combos de la Recortada | Combinaciones (dos balas en dos caños y la recarga valen más juntas) |
| R3 Números de la Recortada | Partidas cortas y distintas (ningún arma domina; la relación de armas se mantiene) |
| R4 Quién dispara primero en "Al azar" | Suerte que se controla (el modo al azar queda justo: la ventaja de disparar primero no decide el duelo) |
| R5 Bot fiable | (interno) el balance que se mide es de fiar, lo que sostiene los tres pilares de reglas |
| R6, R7 Herramientas y estado | (interno) iterar rápido y no perder el hilo entre sesiones |

## Fuera de alcance

- **El Predicador:** sigue bloqueado. Su medida en `--sim` es informativa (R3.4); no se desbloquea ni se rediseña aquí.
- La bala Ráfaga, condiciones de combo nuevas más allá de las de R2 y cualquier cambio en los sucesos del duelo.
- La Armería y el modo "Al azar" salvo lo que exige R4 (el dato `first_shooter`).
- Balas, armas, personajes, rivales o rasgos nuevos; ningún cambio de números fuera de la Recortada (R3) y del bot (R5, que no es balance del juego).
- Assets, librerías o fuentes nuevos.

## Definiciones

- **Descarga doble:** disparar los dos caños de la Recortada en el mismo disparo (`player_fire` con los dos caños vivos), que salen en el orden de carga.
- **Primer turno libre:** el dato `first_turn_free` del arma (`src/data/weapons.lua`): quien lo lleva no sufre el límite `first_turn_limit` del primer turno.
- **Recarga obligatoria de la Recortada:** la Recortada solo recarga cuando sus dos caños están gastados o vacíos; tras una descarga doble, el turno siguiente es recarga obligatoria.
- **Combo propio (`own`):** el combo que solo vale con un arma (campo `own` de `src/data/combos.lua`); hoy la Carabina tiene Cuenta atrás.
- **Comprobación rápida:** `check.ps1 -Rapido`: pruebas (incluida la huella) y arranques con captura, sin la simulación de 2000 partidas.

## Requisitos

### R1 Primer turno de la Recortada

- R1.1 **Aprobado.** En el primer turno, la Recortada deja descargar los dos caños. Deja de aplicársele el límite de un solo disparo del primer turno.
- R1.2 **Delegado (D-209).** Se consigue con `first_turn_free = true` en `src/data/weapons.lua` (`shotgun`), igual que la Trilladora (D-208). El límite `first_turn_limit` y su lectura no se tocan; solo cambia el dato de la Recortada.
- R1.3 **Delegado (D-209).** El freno sigue existiendo y es legible: tras la descarga doble los dos caños quedan gastados y el turno siguiente es recarga obligatoria, en el que el rival juega. No se añade ninguna regla nueva para frenarla.
- R1.4 **Delegado (D-209).** La carga, el botón de disparo y el registro ya no anuncian "Primer turno: un solo disparo" con la Recortada (como la Trilladora tras D-208). La pantalla lee de los campos del arma, no del id.
- R1.5 **Hipótesis.** El cambio no debe reabrir el motivo de D-167 para personajes jugables. Se mide con `--sim 2000` (R3.4 y R8).

### R2 Combos de la Recortada

- R2.1 **Aprobado.** Hay combos que dan valor a tener dos balas en dos caños y a recargar tras descargar. Ningún combo suma daño plano sin condición (regla del usuario de la Spec 012).
- R2.2 **Delegado (D-210).** Dos caños: se conserva la variante de Mecha corta de la Recortada (`volley_only = true`): la Dinamita con un Fuego justo antes solo acorta su mecha si los dos salen en la misma descarga doble. No cambia.
- R2.3 **Delegado (D-210).** Recargar: combo propio nuevo de la Recortada, **Dos tiempos**. Un Fogueo en el último caño cargado da escudo al tirador cuando la Recortada recarga. Premia el ciclo descargar → recargar que la Recortada repite 2,6 a 4,1 veces por duelo y refuerza su supervivencia (lleva salud de menos, R3). Es escudo, no daño: respeta R2.1.
- R2.4 **Delegado (D-210).** Dos tiempos usa un efecto de combo nuevo, `shield_on_reload { amount }` (catálogo de `src/rules/effects.lua`), que se resuelve al recargar como ya hace `on_reload`. Un efecto de combo nuevo es trabajo de engine, no de reglas del juego; lo permite la delegación (no toca balas, armas ni personajes nuevos y no pide dependencias ni assets).
- R2.5 **Delegado (D-210).** La intención, el cartel de la carga y el registro muestran Dos tiempos de forma legible, con el cordón entre la recámara del Fogueo y la etiqueta del combo, como el resto de combos (Spec 013 tarea 9). Texto en `src/ui/text.lua`.
- R2.6 **Hipótesis.** El valor del escudo de Dos tiempos (R3.3) se mide; si domina (es siempre la mejor carga) o rompe el tope PvP, se baja o se cambia el efecto por `on_reload` con la Dinamita (palanca de reserva, sin efecto nuevo).

### R3 Números de la Recortada

- R3.1 **Delegado (D-211).** `max_hp_mod` de la Recortada: se parte de -4 (hoy). Palanca de reserva: si `--sim 2000` da relación de armas mayor que 2,0 o un tope PvP por encima del 10 % atribuibles a la Recortada, se baja a -6.
- R3.2 **Delegado (D-211).** `damage_mod` de la Recortada: 0 (sin cambio). Postas y la variante de Mecha corta no cambian de números.
- R3.3 **Delegado (D-211).** Escudo de Dos tiempos: 4 (`amount`), provisional. Como mucho una vez por recarga, aunque haya más de un Fogueo cargado.
- R3.4 **Hipótesis.** Objetivos tras R1, R2 y R3, medidos con `--sim 2000`:
  - Relación de armas (medianas de racha) ≤ 2,0.
  - Ningún personaje **jugable** supera el tope PvP del 10 % por culpa de la Recortada.
  - La Recortada no empuja la victoria en el duelo 1 de ningún personaje por encima del 99 % (hoy 94-100 %).
  - El Predicador con Recortada se mide y se anota; al estar bloqueado, su tope PvP es informativo. Si ni con `max_hp_mod = -6` baja del 10 %, se anota como riesgo y se eleva al usuario la decisión (reponer el límite del primer turno solo para la Recortada contradiría R1, así que no se hace sin su visto bueno).
  - Se espera que el peor emparejamiento de hoy (Juana Desastre con Recortada, mediana 4) suba hacia el pelotón, lo que ayuda a la relación de armas en vez de empeorarla.

### R4 Quién dispara primero en "Al azar" (resuelve D-207)

- R4.1 **Delegado (D-212).** En el modo "Al azar" de La Horca, con la Recortada empieza el rival. Se consigue con una palanca por arma `first_shooter` en `src/data/azar.lua` (`shotgun = "rival"`; las demás, el jugador por defecto). Solo afecta al modo "Al azar"; no toca el camino, la racha PvE ni el PvP con fotos.
- R4.2 **Hipótesis.** Objetivo con `--sim 2000` (bot en los dos lados): con la Recortada el jugador gana entre el 45 y el 65 %, y el total entre el 50 y el 60 %. La palanca se ajusta hasta cuadrarlo. Como R1 refuerza la ventaja de disparar primero con la Recortada, se mide el efecto conjunto de R1 y R4; si `first_shooter = "rival"` deja la Recortada por debajo del 45 %, se revisa la base de Plomo del modo (`src/data/azar.lua`) o se devuelve al jugador el primer disparo, lo que cuadre.

### R5 Bot fiable (no es balance del juego)

- R5.1 **Aprobado.** El bot de `src/rules/bot.lua` valora la Esquiva, el Whisky y el Lazo según la situación del duelo, no con un número fijo.
- R5.2 **Delegado (D-213).** Criterios (heurística del bot, no reglas del juego):
  - **Esquiva:** vale más cuanto mayor es el disparo que el bot podría recibir; la carga mantiene al menos una Esquiva si el rival pega fuerte.
  - **Whisky:** vale más cuanto más baja está la salud del bot; se dispara para curar por debajo de una fracción de la salud máxima.
  - **Lazo:** vale por negar el próximo disparo del rival; vale más cuanto más fuerte sea ese disparo (ya existe el Respiro en `duel_value`).
- R5.3 **Aprobado.** El bot juega el calentón de la Trilladora al menos tan bien como el bot aleatorio. Objetivo: la mediana de racha del bot con la Trilladora iguala o supera la del bot aleatorio para cada personaje, y desaparece el aviso `Bot no fiable con Trilladora`.
- R5.4 **Hipótesis.** Se mide `--sim` antes y después. Al quitar el sesgo, la Dinamita con la Trilladora debe acercarse a 2,0 veces el Plomo (hoy 2,14) sin tocar la bala. Se documenta el antes/después en `BITACORA.md`.
- R5.5 **Delegado (D-213).** No cambia ninguna regla del juego. Si cambia el resultado de partidas con semilla (el bot juega las fotos y decide el turno caliente del rival), se trata `rules_version` y la huella como manda `COMO-CAMBIAR.md` (R8).

### R6 Comprobación rápida en `check.ps1`

- R6.1 **Aprobado.** `check.ps1` separa una comprobación rápida de la completa. La rápida: pruebas (incluida la huella) y los arranques con `--frames` y captura. La completa añade la simulación de 2000 partidas.
- R6.2 **Delegado (D-214).** La rápida se pide con `check.ps1 -Rapido`. Sin el conmutador, el comportamiento por defecto no cambia (completa, con simulación).
- R6.3 **Delegado (D-214).** Se documenta en `AGENTS.md` (regla 4) y en `COMO-CAMBIAR.md` (sección "Después de cualquier cambio"): cuándo basta la rápida (cambios de pantalla o que no tocan reglas ni números) y cuándo hace falta la completa (cualquier cambio que mueva el balance).

### R7 `ESTADO.md` a una pantalla

- R7.1 **Aprobado.** `ESTADO.md` cabe en una pantalla: fase, qué falta, riesgos y pendiente del usuario.
- R7.2 **Delegado (D-214).** El historial largo (el registro tarea a tarea de las Specs 008 a 017 que hoy vive en `ESTADO.md`) se mueve a `BITACORA.md` sin perder nada: se copia antes de recortar y se comprueba que lo copiado está en `BITACORA.md`.
- R7.3 **Delegado (D-214).** No se pierde ninguna decisión ni ningún riesgo abierto; lo que deje de ser cierto se quita, lo que siga vigente se queda.

### R8 Versionado y huella

- R8.1 **Delegado.** Cada tarea que cambia el resultado de una partida con semilla sube `rules` en `src/data/versions.lua` con su comentario y regenera la huella (`--golden write`), como manda `COMO-CAMBIAR.md`. Partida en 39 (D-208).
- R8.2 **Delegado.** R1 (primer turno de la Recortada), R2 (combo Dos tiempos y el efecto nuevo) y R4 (`first_shooter`) cambian resultados: suben `rules_version` (40 en adelante) y regeneran la huella. R5 (bot) la regenera si cambia el juego de las fotos o la decisión del turno caliente del rival. R3 (números) sube versión si se aplica la palanca de reserva. R6 y R7 no tocan reglas: no suben versión.
