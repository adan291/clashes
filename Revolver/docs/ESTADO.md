# Estado

Última actualización: 2026-12-08.

## Fase

Hito 1, Spec `001-primer-duelo` aprobada. Tareas 1 a 11 hechas y revisadas, con una corrección de equilibrio y pantalla (ver "Revisión y corrección"). El usuario jugó (ver "Primera prueba"). Spec `002-carga-y-sensacion`: tareas 1 (reglas de cartuchera y carga), 2 (partida con fase de carga), 3 (bot de carga y equilibrio), 4 (lienzo, paleta, fuentes y sprites), 5 (pantalla de carga) y 6 (duelo con el estilo nuevo) y 7 (selección, recompensa y final con el estilo), 8 (giro de ruleta) y 9 (sonidos CC0) hechas. Tarea 10 (prueba del usuario): comentarios registrados y ajustes propuestos; criterio de éxito sin cumplir todavía (faltan respuestas, ver "Spec 002, tarea 10"). Tarea 11 (selección legible) hecha. Tarea 12 (balas que vuelven, visibles) hecha, sin commit. Tarea 13 (curación visible) hecha, sin commit. Siguiente: nueva prueba del usuario (dos partidas) para cerrar la tarea 10.

## Tarea 1: esqueleto y comprobaciones

Archivos: `conf.lua`, `main.lua`, `tests/run.lua`, `tests/t.lua`, `tests/test_smoke.lua`, `tools/check.ps1`.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| `lovec Revolver --test` | 3 correctas, 0 fallidas, exit 0 |
| `lovec Revolver --frames 30 --shot check.png` | RUN OK, captura 1280x720 revisada: título y texto legibles |
| `lovec Revolver --sim 200` | Aviso "sin implementar", exit 0 (se implementa en la tarea 7) |
| Copia temporal con una prueba que falla | exit 1, mensaje con archivo y prueba |
| Copia temporal con un archivo de prueba con error de sintaxis | exit 1, cuenta como fallo |
| Copia temporal con `error()` en `love.load` | exit 1 con traza, sin pantalla azul |

No comprobado: abrir el juego con doble clic o `love.exe Revolver` (debería mostrar la misma pantalla; Esc sale).

## Tarea 2: generador y tambor

Archivos: `src/rules/rng.lua`, `src/rules/cylinder.lua`, `tests/test_cylinder.lua`.

- Recámara vacía = `false` internamente; `get`/`peek`/`current` devuelven `nil`.
- API: Cylinder.new(lista), current(), peek(n), get(i), set(i, bala), empty_count(), fire_advance() (devuelve bala e índice), spin(rng). Rng.new(semilla), random(n), get_state/set_state.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 12 correctas, 0 fallidas, 2 archivos (9 nuevas: avance 6 a 1, peek, giro conserva orden, determinismo, semillas distintas, uniformidad 6000 giros, estado del generador) |

Sin pantalla nueva: no hay captura que revisar.
## Tarea 3: balas

Archivos: `src/data/bullets.lua`, `src/rules/bullets.lua`, `tests/test_bullets.lua`.

- API: `Bullets.resolve(id, ctx)` con `ctx = {shooter, target}`; `nil` es la recámara vacía (evento `click`). `Bullets.deal_damage(target, n)` para que el duelo aplique mechas y quemaduras.
- Combatiente: `{side, hp, shield, burn_turns, fuses, next_bonus, cylinder}`. Eventos: `damage` (target = "player"/"rival", amount, absorbed), `shield`, `burn`, `fuse`, `click`. El evento `fire` lo emite el duelo.
- Convenciones de casos ambiguos: D-009.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 31 correctas, 0 fallidas, 3 archivos (19 nuevas: una por bala, orden base/bonus/escudo, Doble con escudo, bonus, salud mínima 0, bala desconocida) |

Sin pantalla nueva: no hay captura que revisar. El escudo frente a mechas y quemaduras se resolvió en la tarea 4 (D-010).

## Tarea 4: duelo

Archivos: `src/rules/duel.lua`, `tests/test_duel.lua`.

- API: `Duel.new(jugador, rival, semilla)` devuelve `(duelo, eventos)` (giro de ambos tambores e inicio del turno del jugador). `player_spin()`, `player_fire()`, `rival_turn()` (inicio del rival, su disparo e inicio del jugador). `can_spin()`, `can_fire()`, `is_over()`. Campos: `phase` ("player", "rival", "over"), `winner`, `spins_left`, `turn` (cuenta medios turnos), `history`.
- Definición de combatiente: `{name, hp, max_hp, bullets, trait}`. `trait` se guarda pero no se usa (tarea 5).
- Una acción fuera de su fase lanza error. El fin se comprueba tras cada resolución completa (un disparo o un inicio de turno); si el rival está a 0, gana el jugador.
- Eventos nuevos: `turn` (who, turn), `spin` (who, slot, spins_left), `fire` (who, slot, bullet), `shield_lost` (target, amount), `fuse_tick` (source, target, turns_left), `win` (who). Los eventos de las balas llevan además `source` y `bullet`; los daños de inicio de turno llevan `cause` = "burn" o "fuse".
- Mecha: estalla al inicio del segundo turno propio tras encenderla (antes de disparar).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 48 correctas, 0 fallidas, 4 archivos (17 nuevas: inicio, alternancia, avance, límite de giros, orden tras giro, escudo de cada lado, quemadura, mecha de ambos lados, orden del inicio de turno, fin de cada lado, fin por quemadura antes del disparo, empate, campos de eventos, determinismo) |

Un primer intento falló por un error de la prueba (contaba un turno de menos para la mecha del rival), no de la regla. Sin pantalla nueva: no hay captura que revisar.

## Tarea 5: personajes y rivales

Archivos: `src/data/characters.lua`, `src/data/rivals.lua`, `src/rules/duel.lua`, `tests/test_characters.lua`.

- Datos: `Characters.chico`, `Characters.tahur`, `Rivals.forastero`, `Rivals.cuatrero`, cada uno con `order` para recorrerlos. Las definiciones se pasan tal cual a `Duel.new` (el tambor se copia).
- El Chico (`double_first_slot`): la recámara 1 se resuelve dos veces; evento `trait` (who, trait, slot, bullet) entre ambas.
- El Tahúr (`choose_spin`): `player_spin()` gasta el giro, emite `spin_options` (options = {a, b}, distintas) y pasa a fase `"choose"`; `player_choose_spin(i)` mueve el puntero y emite `spin` con `chosen`. Nueva consulta `can_choose_spin()`.
- Vista (R5.3): `d:visible(side)` devuelve `{slot, bullet}` de la actual y las 2 siguientes del jugador, o la actual y la siguiente del rival (`Duel.VISIBLE`).
- Casos ambiguos: D-011.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 68 correctas, 0 fallidas, 5 archivos (20 nuevas: datos de personajes y rivales, rivales disparan sin girar, datos no se modifican, Chico doble/otras recámaras/Rebote/Fogueo/vacía/rival a 0/solo suyo, Tahúr opciones y elección/dos giros/orden/cobertura/determinismo, giro directo sin rasgo, vista de cada lado, intención igual al disparo) |

Sin pantalla nueva: no hay captura que revisar.
## Tarea 6: partida y recompensa

Archivos: `src/rules/run.lua`, `src/data/run.lua` (grupo de recompensa y cuántas se ofrecen), `tests/test_run.lua`.

- API: `Run.new(personaje, semilla)` devuelve `(partida, eventos)` y empieza el duelo 1 (`run.duel`). `run:finish_duel()` cuando el duelo termina: pasa a `"reward"` o a `"over"` (`run.result` = `"won"`/`"lost"`). `run:reward_options()`, `run:choose_reward(bala, recamara)` y `run:skip_reward()` empiezan el duelo siguiente y devuelven sus eventos. Fases: `duel`, `reward`, `over`.
- La salud pasa al duelo 2 sin recuperarse (`run.hp`). El orden base del tambor vive en `run.bullets`; la recompensa sustituye una recámara y cada duelo gira de nuevo. Los datos de personajes no se modifican.
- Un generador propio de la partida da la semilla de cada duelo y las 3 balas distintas de la recompensa: misma semilla y mismas decisiones, mismo resultado.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 79 correctas, 0 fallidas, 6 archivos (11 nuevas: inicio, personaje desconocido, recompensa de 3 distintas del grupo, salud conservada, sustituir/pasar, recompensa inválida, ganar, perder duelo 1 y 2, fin antes de tiempo, determinismo) |

Sin pantalla nueva: no hay captura que revisar. Nota: la casilla de la tarea 2 en `tasks.md` estaba sin marcar aunque estaba hecha; la he marcado.
## Tarea 7: bot y simulación

Archivos: `src/rules/bot.lua`, `src/rules/sim.lua`, `main.lua` (modo `--sim N`), `tests/test_bot.lua`. `tools/check.ps1` ya ejecutaba `--sim 200`.

- Bot: gira si queda giro y la bala actual vale menos de 2 (vacía o Fogueo); el Tahúr elige la opción con mejor bala; en la recompensa coge la mejor bala si supera a su peor recámara, si no pasa. Los valores de las balas son del bot (`Bot.VALUE`), provisionales.
- Informe por personaje: victorias, turnos propios por partida, daño al rival por turno, daño recibido por partida, y % que gana el duelo 1 y el 2. Partida i = semilla i (reproducible).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 83 correctas, 0 fallidas, 7 archivos (4 nuevas: partidas terminan, determinismo, cuándo gira el bot, informe) |
| `lovec Revolver --sim 2000` | exit 0 (tabla abajo) |

Primera tabla de equilibrio (2000 partidas por personaje, bot simple):

| Personaje | Victorias | Turnos/partida | Daño/turno | Daño recibido | Gana duelo 1 | Gana duelo 2 |
| --- | --- | --- | --- | --- | --- | --- |
| El Chico | 5,2 % | 10,9 | 1,95 | 10,9 | 98,2 % | 5,2 % |
| El Tahúr | 0,2 % | 11,0 | 1,67 | 10,8 | 98,3 % | 0,2 % |

Lectura: el duelo 1 es casi seguro y el 2 casi imposible, porque la salud no se recupera y el Cuatrero (16 de vida, Dinamita y Fuego) pega fuerte. Los números no se han tocado: es decisión de diseño (a revisar con el usuario o `revolver-designer`). La consola de Windows muestra mal las tildes de la tabla; es solo de la consola.

Sin pantalla nueva: no hay captura que revisar.
## Tarea 8: pantalla del duelo (estática)

Archivos: `src/ui/screens.lua` (pila de pantallas), `src/ui/duel_view.lua`, `src/ui/text.lua` (nombres, efectos y registro, sin love.*), `main.lua` (arranca la pantalla; nuevos `--char`, `--seed`, `--keys`), `tests/test_text.lua`.

- Pantalla: tambor grande del jugador (izquierda) y del rival (derecha), puntero fijo arriba, recámara actual con anillo amarillo y las dos siguientes con anillo fino; las no visibles salen como "?" (D-012). Chip "x2" en la recámara 1 de El Chico. Barras de salud, bloques de escudo y estados (quemadura, Dinamita, bonus de Rebote). Columna central: duelo, rasgo, "TU TURNO", próximas 3 balas con su efecto y botones solo útiles. Intención del rival y la siguiente. Registro con las 3 últimas líneas.
- Controles: Espacio disparar, R girar, 1/2 elegir giro del Tahúr, Intro continuar; también con ratón sobre los botones.
- El rival responde en cuanto disparas (sin animación hasta la tarea 9).
- Provisional hasta la tarea 11: se juega El Chico por defecto (`--char tahur` para el Tahúr), la recompensa se pasa sola y al final Intro empieza otra partida.
- `--keys space,r,1` pulsa teclas al arrancar, para capturar estados concretos.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 92 correctas, 0 fallidas, 8 archivos (9 nuevas del registro: Plomo, escudo, clic, Fogueo/Doble, doble de El Chico en una línea, quemadura/mecha/fin, giros, texto de cada bala, una línea por disparo en un duelo real) |
| Capturas revisadas | inicio; tras 3 disparos; Tahúr eligiendo giro; duelo 2 con mecha del rival; fin del duelo 1 |

Corregido tras mirar capturas: texto de la intención que se montaba con la línea siguiente, redacción de la mecha, astilla roja con salud 0 (esta última corregida sin volver a mirar la captura).

No comprobado: jugar con ratón y teclado en ventana real (necesita al usuario).
## Tarea 9: animación y efectos

Archivos: `src/ui/anim.lua` (nuevo, sin love.*), `src/ui/duel_view.lua`, `src/ui/text.lua` (`describe` devuelve también en qué evento empieza cada línea), `main.lua`, `tests/test_anim.lua`.

- Cola: cada evento de las reglas es un paso con su duración (`Anim.STEP`). Giro: el tambor da una vuelta completa y frena en la recámara (las recámaras se ocultan mientras gira). Disparo: fogonazo, nombre de la bala grande en el centro del tambor, sacudida leve y el tambor pasa a la siguiente. Daño: número rojo flotante sobre el tambor de quien lo recibe, destello rojo en su panel, barra que baja con rastro claro y sacudida según el daño. Escudo, clic, quemadura, mecha y "x2: otra vez" de El Chico, con texto flotante. Titular "TURNO RIVAL" mientras juega el rival.
- Entrada bloqueada mientras la cola tiene pasos; los botones se ven apagados (D-013).
- R8.6: la animación no toca el duelo. Lleva su modelo mostrado a partir de los eventos y al vaciarse se iguala al estado real.
- `--frames` avanza 1/60 s por fotograma (antes dependía de los FPS de la máquina, a unos 300 la captura salía antes de tiempo). `--keys` termina la animación pendiente antes de cada tecla; `wait` solo termina.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 99 correctas, 0 fallidas, 9 archivos (7 nuevas: lo mostrado coincide con las reglas tras cada paso en 60 duelos, bloqueo hasta vaciar la cola, intercambio entre 1 y 3,5 s, líneas del registro en orden y con su evento, la animación no modifica el duelo, efectos vuelven a reposo, el giro avanza y oculta hasta parar) |
| Capturas revisadas a mitad de animación | giro inicial; disparo vacío; Plomo doble de El Chico (nombre, "x2: otra vez", -2, rastro de la barra); turno del rival; Fogueo en el duelo 2 contra el Cuatrero; elección del Tahúr |

Corregido tras mirar capturas: los números flotantes tapaban el texto de la salud (ahora salen en el tambor), la recámara vacía daba fogonazo, texto de salud poco legible sobre el rastro (sombra), capturas desfasadas por los FPS.

No comprobado: sensación jugando en ventana real (ritmo, si la sacudida molesta, si 2 s por intercambio se hacen largos). Necesita al usuario.
## Tarea 10: sonido

Archivos: `src/ui/sfx.lua` (nuevo), `src/ui/anim.lua` (gancho `on_event`, mudo en `finish()`), `src/ui/duel_view.lua`, `tests/test_sfx.lua`.

- `Sfx.cue(evento)` decide qué suena (sin love.*): `fire` con bala = disparo; `click` = clic (la recámara vacía suena solo por su `click`); `spin` = matraca que se frena (no el giro elegido del Tahúr); `damage` con escudo absorbido = golpe metálico. Síntesis propia al primer uso (ruido con congruencial propio, sin `math.random`), sin assets.
- El sonido sale cuando la animación llega al evento. Saltar la animación (`--keys`) no suena.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 104 correctas, 0 fallidas, 10 archivos (5 nuevas: sonido por evento, muestras válidas y deterministas, clic más corto que disparo, un sonido por evento en un duelo, saltar no suena) |
| `lovec Revolver --frames 200 --keys space,wait,space` | RUN OK, exit 0 (genera y reproduce sin error) |

No comprobado: cómo suena. Necesita al usuario (en FrontierGame el sonido sintetizado sonaba mal). Si no convence, se ajustan las recetas en `sfx.lua` o se propone otra vía.
## Tarea 11: selección, recompensa y final

Archivos: `src/ui/select.lua`, `reward.lua`, `final.lua`, `style.lua` (colores, fuentes y piezas compartidas por las tres), `duel_view.lua` (recibe la partida ya creada y pasa a recompensa o final), `main.lua`, `tests/test_flow.lua`.

- Flujo: selección (1/2 o clic) -> duelo 1 -> recompensa -> duelo 2 -> final -> "Otra partida" (Intro) -> selección con semilla+1.
- Recompensa en dos pasos: bala (1 a 3) y recámara (1 a 6); Retroceso vuelve al primer paso, S pasa. Ratón y teclado.
- `main.lua`: sin `--char` arranca la selección; con `--char ID` salta a ese duelo (para capturas). Por tanto `check.ps1` captura ahora la selección.
- `duel_view.lua` sigue con sus propios colores y fuentes (no se refactorizó para usar `style.lua`).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 112 correctas, 0 fallidas, 11 archivos (8 nuevas: selección por tecla y ratón, entradas no válidas, recompensa bala+recámara, retroceso, pasar, ratón, duelo ganado a recompensa y perdido a final, resumen y otra partida) |
| Capturas revisadas | selección, recompensa (paso 1 y 2), final tras derrota en el duelo 2 |

Corregido tras mirar capturas: texto de la tarjeta del Tahúr pisaba "Elegir" (tarjeta más alta), botón "Elegir recompensa" se partía en dos líneas (ahora "Recompensa"), el aviso del paso 2 se pisaba con los números de recámara.

No comprobado: partida completa con ratón en ventana real; pantalla final tras victoria (solo probada por prueba de texto, no capturada).
## Spec 002, tarea 1: cartuchera y carga (reglas)

Archivos: `src/rules/bandolier.lua`, `src/rules/loadout.lua` (nuevos), `src/data/characters.lua` (`bandolier`), `src/data/run.lua` (`bandolier_max = 10`), `tests/test_loadout.lua`.

- Cartuchera: `Bandolier.new(lista[, max])` (error si supera el tope), `add(id)` devuelve false si está llena, `remove(i)` devuelve el id o nil, `count`, `size`, `is_full`, `list()` (copia), `to_data()` = `{max, bullets}`, `Bandolier.from_data(t)`.
- Carga: `Loadout.new(cartuchera, previa)`, `place(slot, id)` devuelve false sin cambiar nada si la carga quedaría inválida (sustituir en la misma recámara sí vale; mover una bala exige vaciar antes), `clear(slot)`, `is_valid()`, `bullets()` (6, false = vacía), `left_out()` (en orden de la cartuchera), `to_data()` = las 6 recámaras, `Loadout.from_data(cartuchera, t)` (error si no es válida).
- Previa con balas que faltan: se recorre por recámara y se quedan las primeras que la cartuchera cubre; el resto, vacías.
- Nadie usa aún estos módulos: partida, bot y pantallas no cambian (tarea 2 en adelante).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 126 correctas, 0 fallidas, 12 archivos (14 nuevas: cartucheras de DISENO.md, carga inicial sale de la cartuchera, tope, quitar y recuentos, datos sin modificar, carga válida, rechazos sin cambio de estado, mover bala, balas fuera, previa con balas que faltan, copias, ida y vuelta, datos malos, propiedad con 200 semillas x 30 operaciones al azar) |
| `--sim 200` (dentro de check) | El Chico 57,5 %, El Tahúr 32,5 % (sin cambios de reglas) |

Sin pantalla nueva: no hay captura que revisar.

## Spec 002, tarea 2: partida con fase de carga

Archivos: `src/rules/run.lua`, `src/rules/bot.lua`, `src/ui/select.lua`, `src/ui/reward.lua`, `main.lua`, `tests/test_run.lua`, `tests/test_flow.lua`, `tests/test_anim.lua` (solo el arranque de la partida).

- `Run.new(id, semilla)` devuelve solo la partida, en fase `"load"` (sin `run.duel`; `run.rival_id` ya es el rival que viene). `run:loadout()` da la carga editable; `run:close_and_spin()` la valida, la guarda en `run.bullets` y empieza el duelo (devuelve sus eventos). Carga no válida: `nil, motivo`, sin cambiar fase, carga ni generador.
- Carga del duelo 1 = `bullets` del personaje; la del 2 = la cerrada en el 1, con vacías donde falte una bala de la cartuchera (`Loadout.new`).
- `choose_reward(id, descarte)` añade a `run.bandolier` y pasa a `"load"`; `skip_reward()` pasa a `"load"`. Con la cartuchera llena el descarte es obligatorio (posición en la cartuchera); si no está llena debe ser nil. La bala nueva queda fuera del tambor hasta cargarla.
- `run:to_data()` = `{character, bandolier = {max, bullets}, load}` (la carga en edición o la última cerrada). Se reconstruye con `Bandolier.from_data` y `Loadout.from_data`.
- Provisional hasta las tareas 5 y 7 (D-020): selección y `--char` cierran la carga inicial sin editar; la recompensa añade la bala, la pone en la recámara elegida y cierra; con la cartuchera llena descarta la última bala que esté fuera del tambor (`Reward.provisional_discard`). Hoy no se llega a llenar (7 balas y una recompensa por partida).
- Bot (mínimo, la tarea 3 lo mejora): `Bot.load(run)` cierra la carga previa; `Bot.choose_reward` añade la mejor bala y la carga en la peor recámara, o pasa (también si la cartuchera está llena). Mismo comportamiento que antes: la simulación da los mismos números.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` (1er intento) | 130 correctas, 2 fallidas: `final.lua` sin `rival_id` en fase de carga y el descarte provisional pedía la carga en fase de recompensa. Corregido (`rival_id` al abrir la carga; descarte calculado con la última carga) |
| `tools/check.ps1` (2º intento) | TODO CORRECTO, exit 0. 132 correctas, 0 fallidas, 12 archivos |
| `--sim 200` (dentro de check) | El Chico 57,5 %, El Tahúr 32,5 % (igual que antes) |
| `lovec Revolver --frames 120 --seed 1 --keys 1 --shot t2_sel.png` | RUN OK; captura revisada: selección -> duelo 1 de El Chico con su carga inicial, turno del jugador |
| `lovec Revolver --frames 120 --char chico --seed 1 --shot t2_duelo.png` | RUN OK (no revisada, mismo camino) |

Pruebas nuevas o cambiadas en `test_run.lua`: empieza en carga con la carga inicial, la carga editada entra en el duelo en el mismo orden, carga no válida rechazada sin cambios, la carga del duelo 2 parte de la del 1, recompensa a la cartuchera (y queda fuera del tambor), cartuchera llena pide descarte y la recámara de la bala descartada queda vacía, recompensa no válida, `to_data` e ida y vuelta, determinismo con carga editada (30 semillas, y la carga cambia el resultado en alguna). En `test_flow.lua`: recompensa con cartuchera llena.

No comprobado: la recompensa en pantalla con la cartuchera llena (no se alcanza jugando). Nada nuevo que ver al jugar: el flujo es igual que antes.

## Spec 002, tarea 3: bot de carga y equilibrio

Archivos: `src/rules/bot.lua`, `tests/test_bot.lua`. Sin cambios en `src/data/` ni en el duelo.

- `Bot.load(cartuchera, personaje)` devuelve 6 recámaras: las 6 balas de más valor (`Bot.VALUE`) en orden de valor descendente, empates en orden de la cartuchera; con menos de 6 balas, el resto vacío. La mejor queda en la recámara 1 (la doble de El Chico); la misma regla para el Tahúr.
- `Bot.load_and_spin(run)` pone esa carga en `run:loadout()` y llama a `close_and_spin()` (sustituye al `Bot.load(run)` provisional de la tarea 2).
- `Bot.pick_reward(opciones, cartuchera)` devuelve `(id, descarte)` o nil: coge siempre la mejor ofrecida; con la cartuchera llena descarta la peor de la cartuchera (la última si hay empate) solo si la nueva vale más, si no pasa. `Bot.choose_reward(run)` la aplica con `run:choose_reward(id, descarte)`.
- La bala de recompensa ya no se carga en la peor recámara: entra en el tambor si está entre las 6 mejores en la carga siguiente.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 136 correctas, 0 fallidas, 12 archivos, exit 0 (4 nuevas: carga válida de cada personaje y con menos de 6 balas, El Chico con la mejor en la recámara 1 y las de fuera valen menos, recompensa con cartuchera llena en una partida real, determinismo) |
| `lovec Revolver --sim 2000` | exit 0. El Chico 53,8 % (duelo 1: 100 %), El Tahúr 31,4 % (duelo 1: 100 %) |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (`--sim 200`: El Chico 58,0 %, El Tahúr 41,5 %) |

| Personaje | Victorias | Turnos/partida | Daño/turno | Daño recibido |
| --- | --- | --- | --- | --- |
| El Chico | 53,8 % | 11,5 | 2,22 | 12,4 |
| El Tahúr | 31,4 % | 12,5 | 1,93 | 14,4 |

Ambos dentro de 30-60 %: no se ajustó ningún número (sin entrada en `DECISIONES.md`). El Tahúr queda cerca del límite inferior; con 200 partidas sale 41,5 %, señal de varianza alta entre semillas. El duelo 1 está resuelto (100 %): todo el reto está en el Cuatrero.

Sin pantalla nueva: no hay captura que revisar. Falta: nada de la tarea.

## Spec 002, tarea 4: lienzo, paleta, fuente y sprites

Hecha en el tercer intento (los dos anteriores no dejaron nada). Archivos: `src/ui/canvas.lua`, `src/data/palette.lua`, `src/ui/sprites.lua`, `src/ui/fonts.lua`, `src/ui/sprite_sheet.lua` (hoja de prueba), `main.lua` (modo `--sprites`), `tests/test_style.lua`, `assets/fonts/` (4 archivos), `assets/LICENSES.md`. Decisiones de tamaños y tambor: D-022.

- Lienzo: `Canvas.layout(w, h)` (escala entera, mínimo 1, centrado), `to_canvas(x, y, w, h)` (ratón a píxel del lienzo y si cae dentro), `init/begin/finish/mouse`. `init` pone `setDefaultFilter("nearest", "nearest")`.
- Paleta: colores con nombre (papel, tinta, sello, sombra, madera, latón, acero, fogonazo, blanco) y `Palette.bala[id]`.
- Sprites: rejillas de texto (`Sprites.MAP` carácter -> color; `c` = color de la bala), `parse` puro y `load` a `Image` una vez. Cartucho 9x20 por bala con punta distinta, recámara por bala y vacía (19x19), tambor 81x81, icono 9x9 por efecto, puntero del tambor, cursor del ratón, fogonazo, chispa y dígitos 3x5 (`0-9 + - x`). `Sprites.draw(nombre, x, y, escala, tinte)`, `draw_number`, `chamber_offset(i)`.
- Fuentes: `Fonts.get("body"|"small"|"name"|"title"|"banner")`, solo múltiplos del nativo (Monogram 16, Silkscreen 8), `Fonts.missing(uso)` comprueba á é í ó ú Á É Í Ó Ú ñ Ñ ¿ ¡ x 2.
- Las pantallas existentes no usan aún el lienzo ni la paleta (tareas 5 a 7). El juego sigue igual.

Descargas (licencia leída antes de copiar, detalle en `assets/LICENSES.md`):
- Monogram extended: https://datagoblin.itch.io/monogram (`monogram.zip`), CC0 (página y `credits.txt`). La básica no trae tildes.
- Silkscreen Regular: https://github.com/google/fonts/tree/main/ofl/silkscreen, OFL 1.1 (texto en `assets/fonts/Silkscreen-OFL.txt`).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 145 correctas, 0 fallidas, 13 archivos (9 nuevas: escala y centrado, ratón a lienzo, ida y vuelta con 500 ventanas al azar, paleta, todas las rejillas válidas, cartucho e icono distintos por bala, recámaras dentro del tambor, rejillas malas rechazadas, fuentes múltiplos y archivos presentes) |
| `lovec Revolver --sprites --frames 10 --shot sprites.png` | RUN OK; consola: los 5 usos de fuente tienen todos los caracteres. Captura revisada (2 veces) |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (`--sim 200`: El Chico 58,0 %, El Tahúr 41,5 %) |

Corregido tras mirar la captura: el primer cartucho y su recámara salían teñidos de tinta (ahora `Sprites.draw` pone blanco), "Dinamita" se partía, el tambor se salía por abajo.

No comprobado: el lienzo en ventana real con otra resolución o a pantalla completa (solo por prueba); el cursor del ratón no se usa todavía. Silkscreen no tiene minúsculas: los nombres salen en mayúsculas.

## Spec 002, tarea 5: pantalla de carga

Archivos: `src/ui/load_view.lua` (nuevo), `tests/test_load_view.lua` (nuevo), `src/ui/select.lua`, `src/ui/reward.lua`, `src/ui/screens.lua` (reenvía `mousereleased` y `mousemoved`), `src/ui/canvas.lua` (`init` solo crea el lienzo una vez), `src/ui/sfx.lua` (sonido `load`), `main.lua`, `tests/test_flow.lua`. Sin cambios en reglas ni en `src/data/`. Decisiones: D-023.

- Flujo: selección -> carga -> duelo 1 -> recompensa -> carga -> duelo 2 -> final. Se quita el salto provisional de la tarea 2 (D-020 queda solo para el descarte con la cartuchera llena, tarea 7). `--char ID` abre ahora la pantalla de carga: para capturas del duelo hay que empezar `--keys` con `space`.
- Pantalla en el lienzo 640x360, colores de `palette.lua`, fuentes de `fonts.lua`, sprites de `sprites.lua`: tambor abierto x3 con números de recámara (y "x2" de El Chico en la 1), cartuchera en fila (10 huecos, los cargados como silueta oscura), "Fuera del tambor: ...", panel con icono, nombre y efecto de la bala bajo el ratón (o elegida con teclado), ayuda, botón "[Espacio] Cerrar y girar".
- Ratón: arrastrar a una recámara (si estaba cargada, sustituye), clic en bala = primera recámara libre, clic en recámara cargada = vuelve a la cartuchera. Teclado: 1-9/0 bala, luego 1-6 recámara; Retroceso cancela o vacía la recámara seleccionada; flechas mueven la seleccionada; Espacio/Intro cierran.
- Cada bala entra con el sonido `load` (sintetizado) y una animación de 0,3 s: el cartucho baja a la recámara, se asienta un píxel y sale un aro de destello.
- La pantalla solo usa `place`, `clear`, `bullets`, `left_out` y `close_and_spin`. Guarda de qué hueco de la cartuchera salió cada recámara para que desaparezca el cartucho movido; una prueba de propiedad comprueba que coincide con `left_out()`.
- La recompensa pasa a un paso: la bala va a la cartuchera (o se pasa) y se abre la carga.
- Nuevo `--add a,b,c` (con `--char`): añade balas a la cartuchera para capturar la cartuchera llena.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 158 correctas, 0 fallidas, 14 archivos, exit 0 (13 nuevas en `test_load_view.lua`: carga inicial, geometría dentro del lienzo, arrastre a vacía y a cargada, soltar fuera, clic con tambor libre y lleno, clic en recámara, coordenadas de ventana a escala 2, teclado, Espacio y botón cierran con la carga, fin de animación, propiedad con 60 semillas x 40 entradas al azar; `test_flow.lua` adaptado al flujo con carga, más una prueba de recompensa -> carga del duelo 2) |
| `--char chico --seed 1 --frames 30 --shot t5_inicial.png` | RUN OK; revisada: carga inicial, 2 balas fuera |
| `--char chico --seed 1 --frames 30 --keys right,backspace,right,right,backspace,4 --shot t5_medio.png` | RUN OK; revisada: recámaras 2 y 4 vacías, Plomo elegido con su efecto |
| `--char chico --seed 1 --frames 5 --keys right,backspace,7,2 --shot t5_entra.png` | RUN OK; revisada: cartucho entrando en la recámara 2 |
| `--char tahur --seed 1 --frames 30 --add fuego,dinamita,plata --keys 8 --shot t5_llena.png` | RUN OK; revisada: 10 de 10, Fuego elegido. 1ª versión: la lista "Fuera del tambor" en dos líneas quedaba tapada por el panel; corregido bajando panel y ayuda |
| `--char chico --seed 1 --frames 200 --keys space --shot t5_duelo.png` | RUN OK; revisada: el duelo empieza tras cerrar (aún con el estilo antiguo) |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (`--sim 200`: El Chico 58,0 %, El Tahúr 41,5 %) |

Tildes, ñ y "x2" se ven bien en las capturas.

No comprobado (necesita al usuario): arrastre real con el ratón, panel al pasar el ratón (las capturas lo muestran solo con el teclado) y cómo suena la carga. La recompensa con la cartuchera llena sigue con el descarte provisional (tarea 7). El duelo, la selección y la recompensa siguen sin el estilo nuevo (tareas 6 y 7), así que se pasa del estilo pixel al antiguo entre pantallas.

## Spec 002, tarea 6: duelo con el estilo nuevo

Las dos ejecuciones anteriores no dejaron cambios en `duel_view.lua` (sin diferencias en `git diff`); se hizo desde cero. Archivos: `src/ui/duel_view.lua` (reescrito), `tests/test_duel_view.lua` (nuevo). Sin cambios en reglas, `anim.lua`, `text.lua` ni `src/data/`. Decisión: D-024.

- Lienzo 640x360, colores solo de `palette.lua` (ningún `setColor(` ni `clear(` con números, comprobado por prueba), fuentes de `fonts.lua` (Monogram: salud, escudo, estados, filas de balas, registro, botones; Silkscreen: nombres, "TU TURNO"/"TURNO RIVAL"/"DISPARAS"/"ELIGE EL GIRO", sello "HAS GANADO"/"HAS PERDIDO"), sprites de `sprites.lua` (tambor, recámaras, iconos, puntero, fogonazo, dígitos).
- Se mantiene todo lo de la Spec 001 R8: tu tambor entero y del rival actual y siguiente ("?" en las demás), recámara actual con anillo de fogonazo y las 2 siguientes con anillo claro, "x2" en la recámara 1 de El Chico, giro animado con las recámaras ocultas, nombre de la bala al disparar, daño flotante, destello y rastro en la barra, sacudida (en píxeles enteros), intención del rival, registro de 3 líneas, solo botones útiles (apagados durante la animación). La animación no cambia: sigue siendo `anim.lua`.
- Ratón: clic y paso por encima en coordenadas del lienzo (`pointer_down`, `mousemoved`).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1er intento) | 160 correctas, 1 fallida: la prueba de colores sueltos incluía `load_view.lua`, que tiene un `setColor(1, 1, 1, 1)`. Se limitó la prueba a `duel_view.lua`; `load_view.lua` queda para la tarea 7 |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 161 correctas, 0 fallidas, 15 archivos (3 nuevas: botones dentro del lienzo y elección del Tahúr, clic con coordenadas de ventana a x2 dispara y bloquea, sin colores sueltos). `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % |
| `--char chico --seed 1 --frames 120 --keys space --shot t6_inicio.png` | Revisada: inicio, recámara actual vacía, intención del rival |
| `--char chico --seed 1 --frames 28 --keys space,space,space --shot t6_disparo.png` | Revisada: doble Plomo a mitad, "PLOMO", -2 sobre el rival, destello |
| `--char chico --seed 1 --frames 40 --keys space x6 --shot t6_escudo.png` | Revisada: Fogueo, "+3 escudo", 3 iconos de escudo |
| `--char chico --seed 1 --add dinamita --frames 5 --keys 8,2,space x4,wait --shot t6_m3.png` | Revisada: "Tu Dinamita: 5 al rival en 1 turno tuyo" |
| `--char chico --seed 1 --add dinamita --frames 150 --keys 8,2,space x5 --shot t6_mecha.png` | Revisada: estalla la Dinamita, -5 al rival |
| `--char chico --seed 1 --frames 5 --keys space x16,wait --shot t6_fin.png` | Revisada: sello "HAS GANADO", "Recuperarás 4 de salud", botón Recompensa |
| `--char tahur --seed 1 --frames 5 --keys space,r,wait --shot t6_tahur.png` | Revisada: elección del giro con distintivos 1 y 2 |

Corregido tras mirar capturas: explicación pisada por el botón, "+3" ilegible sobre el acero (ahora con cartel de papel), "-5" encima de "clic" (más separación), sello de victoria encima de la explicación, distintivo del Tahúr tapado por el anillo vecino, rastro de la barra claro que borraba el texto de salud (ahora rojo claro), destello de daño demasiado grande.

No comprobado: "HAS PERDIDO" en captura (no se buscó una semilla con derrota), giro del tambor a mitad en esta versión, el cuerpo del tambor girado (se ve dentado mientras gira; a juzgar jugando), ratón en ventana real. Con Rebote en "Ahora" la fila ocupa dos líneas (cabe antes del registro). Selección, recompensa y final siguen con el estilo antiguo (tarea 7).

## Spec 002, tarea 7: selección, recompensa y final con el estilo

Archivos: `src/ui/style.lua` (reescrito: piezas comunes con paleta y fuentes), `src/ui/select.lua`, `src/ui/reward.lua`, `src/ui/final.lua` (las tres al lienzo 640x360), `src/ui/canvas.lua`, `src/ui/load_view.lua`, `src/ui/sprites.lua`, `src/ui/sprite_sheet.lua` (quitados los colores con números), `src/data/palette.lua` (`negro`), `tests/test_duel_view.lua`, `tests/test_flow.lua`. Sin cambios en reglas. Decisión: D-025 (D-020 queda sustituida).

- Selección: dos tarjetas con nombre (Silkscreen), salud, rasgo, carga inicial con números ("1 x2" en El Chico) y la cartuchera resumida (cuántas de cada bala, icono y efecto). 1/2 o clic.
- Recompensa: 3 tarjetas con cartucho, nombre y efecto, la cartuchera en fila (números grises = en el tambor), aviso y "[S] Pasar". Con la cartuchera llena, paso de descarte (D-025): se marca la bala que sale, el aviso dice si alguna recámara quedará vacía e Intro confirma con `run:choose_reward(id, posición)`. Se quita `Reward.provisional_discard`.
- Final: sello "HAS GANADO LA PARTIDA"/"HAS PERDIDO", resumen, tu tambor x3 con nombres, tamaño de la cartuchera y "[Intro] Otra partida".
- Ratón en las tres en coordenadas del lienzo (`pointer_down`, `mousemoved`). Ningún `setColor(`/`clear(` con números en `src/ui/` (prueba).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 165 correctas, 0 fallidas, 15 archivos, exit 0 (nuevas o cambiadas: colores sueltos en todo `src/ui/`, selección con ratón a x2 y tarjetas dentro del lienzo, resumen de la cartuchera, descarte con teclado, Retroceso y pasar, descarte con ratón y elementos dentro del lienzo, efecto del descarte igual a la carga real) |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (`--sim 200`: El Chico 58,0 %, El Tahúr 41,5 %) |
| `--frames 30 --seed 1 --shot t7_sel.png` | Revisada: selección, tildes ("TAHÚR", "recámara", "daño") bien |
| `--frames 30 --char chico --seed 1 --keys space x20,return --shot t7_recompensa.png` | Revisada. 1ª versión: "Tu cartuchera" se montaba con la leyenda; corregido (a los extremos del cartel) |
| `... --add fuego,dinamita,plata --keys space x20,return,1,3 --shot t7_descarte.png` | Revisada: Doble elegida, Plomo 3 marcado, "Tu tambor no cambia" |
| `... --keys space x20,return,1,5 --shot t7_descarte_vacia.png` | Revisada: "Sale Rebote ... La recámara 3 quedará vacía" |
| `--char chico --seed 1 --keys space x40,return,s,space x40,return --shot t7_final_1.png` | Revisada: "HAS PERDIDO", tambor con nombres |

No comprobado: pantalla final con victoria en captura (20 combinaciones de semilla y personaje solo disparando acaban en derrota; el titular se comprueba por prueba de texto y cabe en x4 por cálculo de ancho), la recompensa llena regenerada tras la corrección (mismo encabezado que la de descarte, revisada), ratón y paso por encima en ventana real. En la selección la línea de Rebote ocupa dos líneas ("+2" solo en la segunda).

## Spec 002, tarea 8: giro de ruleta

Archivos: `src/data/spin.lua` (nuevo), `src/ui/anim.lua`, `src/ui/sfx.lua`, `src/ui/duel_view.lua`, `tests/test_anim.lua`, `tests/test_sfx.lua`. Sin cambios en `src/rules/`. Decisión: D-026.

- `anim.lua`: los giros (inicio, voluntario y elección del Tahúr) son de ruleta: `Anim.ease_out` (frenado `1 - (1 - t)^3`, arranca a 3 veces la velocidad media y llega a 0), duración y vueltas de `src/data/spin.lua`. Durante el giro llama a `on_spin("tick", lado, recámara)` por cada recámara que pasa bajo el puntero y a `on_spin("stop", lado, recámara)` al parar en la recámara del evento `spin`. Cuenta los clics en `a.ticks[lado]` y hace saltar el puntero (`a.kick`). `finish()` no emite nada. El avance tras disparar no da clics.
- `sfx.lua`: sonidos nuevos `tick` (chasquido de 0,06 s, 4 copias para que no se corten al arrancar rápido) y `stop` (golpe grave y seco de 0,22 s); se quita la matraca `spin`. `Sfx.spin_cue(tipo)`.
- `duel_view.lua`: conecta `on_spin` al sonido, el puntero sube 3 px con cada clic, titular "GIRANDO" mientras gira un tambor (antes ponía "DISPARAS").

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 169 correctas, 0 fallidas, 15 archivos (4 nuevas en `test_anim.lua`: curva monótona y con velocidad decreciente; 180 giros de ambos personajes, inicio y voluntario/elegido: para en la recámara de las reglas con un clic por recámara pasada y en orden; frenado frame a frame; la animación no cambia el duelo y `finish()` no suena. `test_sfx.lua` actualizada). `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % (igual) |
| `--char chico --seed 1 --keys space,r --frames 8/40/74 --shot t8_giro_N.png` | Revisadas: tambor girado en tres posiciones (x2 a la izquierda, a la derecha y casi arriba), recámaras ocultas, "GIRANDO" (la primera versión ponía "DISPARAS"; corregido) |
| `... --frames 100 --shot t8_parado.png` | Revisada: parado en la recámara 1, como dice el registro |

No comprobado: cómo suenan los clics y el golpe y si 1,3 s se hace largo (necesita al usuario). El giro de inicio son dos giros seguidos (tuyo y del rival), unos 2 s antes de poder jugar.

Pendiente propuesto (no hecho, fuera de la tarea): la línea del registro "Giras el tambor: recámara N" sale al empezar el giro y adelanta el resultado; se podría mostrar al parar.

## Spec 002, tarea 9: sonidos CC0

Archivos: `src/ui/sfx.lua`, `src/ui/select.lua`, `reward.lua`, `final.lua`, `load_view.lua`, `duel_view.lua` (sonido `ui`), `tests/test_sfx.lua`, `assets/sfx/` (7 sonidos y `licencias/`), `assets/LICENSES.md`. Decisión: D-027.

- `sfx.lua`: para cada sonido busca `assets/sfx/<nombre>.ogg` y luego `.wav` (`love.audio.newSource(ruta, "static")`); si no hay archivo o falla, síntesis (con aviso en consola). `M.CLIP` recorta en memoria los archivos largos desde el golpe (`trim_samples`, puro). `play` no hace nada sin `love.audio`/`love.sound` (--test, --sim) y protege `generate` con `pcall`. Al generar escribe en consola el origen de cada sonido.
- Sonido nuevo `ui` (botón de interfaz): elegir personaje, acciones de la recompensa, cerrar la carga, continuar tras el duelo, "Otra partida". Disparar y Girar no lo llevan.
- Descargas (licencia leída antes de copiar; los 7z/zip quedan fuera del repositorio, en `%TEMP%\revolver_sfx`):
  - Kenney Interface Sounds, UI Audio, Impact Sounds y Casino Audio (https://kenney.nl/assets/...), CC0 según el `License.txt` de cada zip (copiados a `assets/sfx/licencias/`).
  - The Free Firearm Sound Library (https://opengameart.org/content/the-free-firearm-sound-library, 194 MB), CC0 según la página; el 7z no trae licencia (nota en `assets/sfx/licencias/free-firearm-sound-library.txt`).
  - Descartados: Riclmbr (de pago), Tabasco (página CC0, archivo CC-BY 3.0), dklon (CC-BY 3.0).
- Ningún sonido queda sintetizado. La síntesis sigue como reserva.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 172 correctas, 0 fallidas, 15 archivos (3 nuevas: .ogg antes que .wav y nil sin archivo; recorte desde el golpe con fundido y sin pasar del final; cada sonido tiene archivo y está en `LICENSES.md`). `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % |
| `lovec Revolver --frames 200 --char chico --seed 1 --keys space,wait,space,space --shot t9_sonido.png` | RUN OK, exit 0. Consola: los 7 sonidos salen de `assets/sfx/` (`shot.wav (recortado)`) |
| Lo mismo con `ui.ogg` movido fuera temporalmente | RUN OK, exit 0, `ui = síntesis` (reserva comprobada; archivo devuelto a su sitio) |

No comprobado: cómo suenan. Se eligieron por nombre y duración, sin escucharlos; puede que alguno no encaje (sobre todo `click` = interruptor y `load` = ficha de casino). `shot.wav` pesa 5,4 MB (96 kHz, dos disparos); se podría guardar recortado si se aprueba convertirlo. Sin captura nueva: la tarea no cambia la pantalla.

## Spec 002, tarea 10: prueba del usuario

El usuario jugó dos partidas. Sin cambios de código ni de reglas: solo registro y propuestas.

### Comentarios (literales)

1. "Entiendo que lo primero es un selector de personaje? sino no se entiende y tenemos que mejorarlo."
2. "Las balas no se me estan gastando en la primera partida."
3. "La segunda ronda empiezo con menos vida? entonces habría que meter cerveza o algo más para curarnos etc? barril etc como el Bang?"

### Diagnóstico

| Comentario | Qué hace el juego | ¿Coincide con DISENO.md? | Tipo |
| --- | --- | --- | --- |
| 1. Selección | Sí es la selección de personaje. Pero lo más grande es "REVOLVER" y la única pista es una línea pequeña: "Elige a tu pistolero. Dos duelos; ...". La palabra "personaje" no sale; los botones dicen "[1] Elegir" sin decir qué se elige. Las tarjetas parecen una ficha informativa más que una elección (captura `check.png` revisada) | Sí (paso 1: "Eliges personaje") | Legibilidad |
| 2. Balas que no se gastan | `Cylinder:fire_advance()` (`src/rules/cylinder.lua`) dispara la recámara del puntero y lo avanza; la bala se queda. Tras la 6 vuelve a la 1 y las mismas balas disparan otra vez. El tambor es un mazo que se recicla dentro del duelo | Sí: "al disparar, el puntero avanza a la siguiente (de la 6 a la 1)", "el orden de las balas nunca cambia" y "el tambor no se toca durante el duelo". No es un fallo | Esperado, pero el diseño no lo dice en pantalla ni de forma explícita en el documento |
| 3. Menos vida en el duelo 2 | La salud se arrastra (`run.hp`). Al ganar el duelo 1 se recuperan 4, sin pasar del máximo (`heal_between_duels = 4` en `src/data/run.lua`, `finish_duel` en `src/rules/run.lua`). Con 10 de máximo, quien acaba el duelo 1 con menos de 6 empieza el 2 con menos de 10. Lo dicen la selección, el fin del duelo ("Recuperarás 4..."), la recompensa ("Recuperas N de salud: X de 10") y la carga ("Tu salud: X de 10") | Sí (paso 4 y D-014) | Esperado. La curación existe pero solo como texto: no se ve | 

La simulación (bot, 200 partidas) da duelo 1 ganado al 100 % y duelo 2 al 58 % (El Chico) y 41,5 % (El Tahúr): todo el reto está en el duelo 2 y en la salud con la que se llega.

### Preguntas sin respuesta

- Qué gustó: sin respuesta.
- Si sigue soso: sin respuesta.
- Si apetece otra partida (pregunta del hito): sin respuesta.

### Ajustes propuestos (pendientes de aprobación, por prioridad)

1. **Selección clara** (solo texto y disposición, `src/ui/select.lua`):
   - Título grande "ELIGE PERSONAJE"; "REVOLVER" pequeño encima o fuera.
   - Botones "[1] Jugar con El Chico" y "[2] Jugar con El Tahúr".
   - Etiquetas en cada tarjeta: "Regla propia:" antes del rasgo, "Carga inicial (tu tambor)" y "Cartuchera (todas tus balas)".
   - Línea de partida bajo el título: "Partida: carga tu tambor, duelo contra El Forastero, recompensa, duelo contra El Cuatrero."
2. **Que se vea que las balas vuelven** (solo presentación, `src/ui/duel_view.lua` y `anim.lua`; no cambia reglas):
   - Marcar las recámaras ya disparadas en la vuelta actual (casquillo apagado o recámara gris) y, al pasar de la 6 a la 1, aviso flotante "Vuelta completa: el tambor sigue cargado" con las marcas borrándose.
   - En la pantalla de carga, una línea de ayuda: "Las balas no se gastan: en el duelo el tambor dispara en bucle, de la 6 a la 1."
   - Añadir a DISENO.md (sección "El tambor") la frase explícita "Las balas no se gastan al disparar".
   - Pregunta de diseño abierta: ¿el usuario esperaba que se gastaran? Si quiere balas que se consumen, es una mecánica nueva y cambia el núcleo del juego; decidirlo antes con `revolver-designer`.
3. **Que se vea la curación** (presentación): en la recompensa, la barra de salud subiendo de X a X+4 con un "+4" verde y sonido, en vez de solo texto; en la carga del duelo 2, la barra de salud dibujada (no solo "Tu salud: X de 10").
4. **Más curación** (cambian equilibrio o mecánicas; nombres originales, no se copia Bang!; probar con `--sim 2000` antes de decidir):
   - A. Subir `heal_between_duels` (p. ej. a 6, o curación completa). Solo un número en `src/data/run.lua`, pero es un cambio de equilibrio: requiere aprobación y nueva entrada en `DECISIONES.md`.
   - B. **Cantimplora** como opción de recompensa: en lugar de una bala, recuperas N de salud. Mecánica nueva en la recompensa.
   - C. **Bala de Sutura** (o "Venda"): al disparar, curas 2 de salud. Bala nueva para el grupo de recompensa; hace que la curación compita con el daño en el tambor, que encaja con el pilar de combinaciones.
   - D. **Parada en la posta** entre duelos: elegir entre la recompensa de bala o curarse del todo. Mecánica nueva en la estructura de partida.
   - Recomendación: primero 1, 2 y 3 (legibilidad, sin tocar reglas) y volver a probar; si la vida sigue pareciendo injusta, A (lo más barato) o C (lo que más decisión añade).

### Qué falta para cumplir el criterio de éxito

- Respuestas del usuario a: qué gustó, si sigue soso y si apetece otra partida.
- Aprobar o descartar los ajustes 1 a 4 y decidir si las balas deben gastarse.
- Tras los ajustes aprobados, otra prueba de dos partidas.

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 172 correctas, 0 fallidas, 15 archivos. Captura de la selección revisada. `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % (duelo 1: 100 % ambos) |

## Spec 002, tarea 11: selección legible

Archivos: `src/ui/select.lua`, `tests/test_flow.lua`. Solo presentación: sin cambios en reglas ni en `src/data/`.

- Título grande "ELIGE PERSONAJE" (Silkscreen x3, rojo) y "REVOLVER" encima, más pequeño (Silkscreen x2, gris).
- Línea de partida bajo el título, `Select.run_line()` (rivales y curación leídos de `src/data/`): "Partida: carga tu tambor > duelo con El Forastero > recompensa (+4 salud) > duelo con El Cuatrero".
- Tarjetas: "Regla propia:" sobre el rasgo, "Carga inicial (tu tambor)", "Cartuchera (todas tus balas): 7 de 10". Botones "[1] Jugar con El Chico" y "[2] Jugar con El Tahúr" (180 px). Tarjetas de y=76 a 340.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --frames 30 --seed 1 --shot t11_sel.png` (1ª) | Revisada: la línea de partida se partía en dos y la 2ª línea quedaba bajo las tarjetas. Acortada ("con" en vez de "contra", "(+4 salud)") |
| Lo mismo (2ª) | Revisada: todo en su sitio, la línea de partida cabe en una, nada se solapa ni se sale; tildes ("TAHÚR", "recámara", "daño") bien |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 173 correctas, 0 fallidas, 15 archivos (1 nueva: la línea de partida nombra a los rivales en orden y la curación de los datos). `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % (igual) |

No comprobado: si el usuario entiende ahora que es una selección (necesita que la mire). El paso del ratón por encima no se ha capturado. Sigue la línea de Rebote en dos líneas ("+2" en la segunda), como antes.

## Spec 002, tarea 12: balas que vuelven, visibles
Archivos: `src/ui/laps.lua` (nuevo, puro), `src/ui/anim.lua` (callback `on_step`, se llama también al saltar con `finish()`), `src/ui/duel_view.lua`, `src/ui/load_view.lua`, `tests/test_laps.lua` (nuevo), `docs/DISENO.md`, `docs/DECISIONES.md` (D-028). Sin cambios en `src/rules/` ni `src/data/`: bastan los eventos `fire` (who, slot) y `spin`.
- Tu tambor apaga las recámaras ya disparadas en la vuelta; el icono de la bala se sigue viendo. Disparar la 6 borra las marcas y muestra "Vuelta completa: el tambor sigue cargado" 2,5 s (en lugar del subtítulo y como línea del registro). Un giro también borra las marcas.
- Carga: línea nueva "Las balas no se gastan: tras la 6 vuelve a disparar la 1." (y=332, la anterior sube a 322).
- `DISENO.md`, sección del tambor: frase explícita de que las balas no se gastan.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --char chico --seed 1 --keys space,space,space,space,space,wait --frames 170 --shot t12_media.png` | Revisada: puntero en la 4, recámaras 1, 2 y 3 apagadas con Plomo/Rebote a la vista; sin aviso |
| `lovec Revolver --char chico --seed 1 --keys space,space --frames 45 --shot t12_vuelta.png` | Revisada: tras disparar la 6 (vacía), aviso con borde amarillo bajo "DISPARAS" y en el registro; no pisa botones ni titular |
| `lovec Revolver --char chico --seed 1 --frames 10 --shot t12_carga.png` (1ª y 2ª) | 1ª: la línea nueva rozaba el marco inferior; bajada la separación a 10 px. 2ª: dentro del marco, sin pisar el "4" del tambor |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 177 correctas, 0 fallidas, 16 archivos (4 nuevas en `test_laps.lua`, una recorre 30 duelos reales: la recámara actual nunca sale marcada). `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % (igual) |
No comprobado: si el apagado se distingue bien jugando (en la captura es visible pero discreto); con `--keys` el aviso no caduca entre teclas porque saltar no avanza el tiempo, al jugar sí dura 2,5 s.
## Spec 002, tarea 13: curación visible
Archivos: `src/ui/style.lua` (`Style.health_bar`, misma barra que el duelo, con tramo curado opcional), `src/ui/reward.lua`, `src/ui/load_view.lua`, `src/data/palette.lua` (color `cura`), `tests/test_flow.lua`. Sin cambios en `src/rules/` ni en el balance.
- Recompensa: la barra empieza en la salud con que acabó el duelo, espera 0,4 s y sube en 0,9 s hasta la salud tras curar; el tramo curado sale en verde y a su derecha "+N". N es `run.healed` (lo calcula `run:finish_duel()` con el tope del máximo); si es 0 con la salud llena, "+0, salud al máximo". "Siguiente rival" pasa a la misma fila, a la derecha.
- Carga: barra "Salud actual / máxima" tras "Duelo N de 2 contra ..." en los dos duelos (sustituye al texto "Tu salud").
- Prueba nueva: en las partidas de 300 semillas que ganan el duelo 1, la barra va de la salud del final del duelo a `run.hp`, N = mín(curación, máximo − salud) y la etiqueta coincide; caso "al máximo".
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 178 correctas, 0 fallidas, 16 archivos. `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % (igual) |
| `--char chico --seed 1 --frames 50 --keys space,(31 x space),return --shot t13_rec_medio.png` (1ª y 2ª) | 1ª: la barra pisaba el pie del título; bajada 4 px con la línea de ayuda. 2ª: "Salud 9 / 10" a mitad de subida desde 6, "+4" en verde, sin solapes |
| Igual con `--frames 120 --shot t13_rec_fin.png` | Revisada (antes del ajuste de 4 px): "Salud 10 / 10", tramo verde de 6 a 10 |
| Igual más `,s` y `--frames 30 --shot t13_carga2.png` | Revisada: "Duelo 2 de 2 contra El Cuatrero." y barra "Salud 10 / 10" al lado, sin pisar el "1 x2" ni el rasgo |
No comprobado: "+0, salud al máximo" en captura (solo por prueba; con la semilla 1 El Chico acaba en 6). Tras las tareas 11 a 13 toca nueva prueba del usuario (dos partidas) para cerrar la tarea 10.
## Preparación (hecha antes)

- LÖVE 11.5 instalado con winget (`Love2d.Love2d`, hash verificado).
- FrontierGame congelado en `FG/` (reglas antiguas en `FG/AGENTS.md` y `FG/.kiro-archivo/`).
- Steering nuevo, 5 Skills revisadas (`.kiro/skills/THIRD_PARTY.md`), agentes `revolver-designer` y `revolver-reviewer`.

## Revisión y corrección (tras las tareas 2 a 11)

Commits: `bdc757a` (reorganización y tarea 1), `d824207` (tareas 2 a 11). Las tareas 2 a 11 se hicieron seguidas en una sesión, sin commit entre ellas.

Cambios:
- Equilibrio (D-014): +4 de salud al ganar un duelo (`src/data/run.lua`), El Cuatrero 14 de vida. `tests/test_run.lua` y `tests/test_characters.lua` actualizadas.
- Tu tambor entero a la vista (D-015) y número de recámara dentro de cada recámara (`src/ui/duel_view.lua`).
- Números flotantes: cuentan todos los vivos de ese lado para no montarse (`src/ui/anim.lua`); separación 52 px.
- Titular "DISPARAS" mientras se anima tu disparo (antes ponía "TU TURNO").
- Textos de selección, recompensa y fin de duelo dicen cuánto se recupera.
- Documentación: texto roto de la tarea 2, tabla de `DECISIONES.md`, `tech.md`, `DISENO.md` y R5.3/R6 de la Spec.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| Pruebas | 112 correctas, 0 fallidas, 11 archivos |
| `--sim 2000` | El Chico 54,5 % de victorias, El Tahúr 28,7 % (duelo 1: 98 % ambos) |
| Capturas revisadas | duelo con 3 disparos y a mitad del doble de El Chico: tambor propio completo, números sin pisarse, "DISPARAS" |

No comprobado: la recompensa y la selección con los textos nuevos (sin captura), y la sensación al jugar.

## Primera prueba del usuario (tarea 12, parcial)

Se entiende, pero se ve y se oye soso. Esperaba meter él las balas en el tambor y verlo girar como una ruleta. Resultado: D-016 a D-018 y Spec `002-carga-y-sensacion` (borrador). Commit de la corrección: `0693b93`.

## Pendiente del usuario

- Spec `002-carga-y-sensacion` aprobada para la tarea 1; confirmar el resto al lanzar cada tarea.
- Confirmar D-009 a D-011, D-013, D-014, D-015, D-019, D-023, D-025 y D-026.
- Probar el giro de ruleta (Spec 002, tarea 8).
- Escuchar los sonidos (Spec 002, tarea 9) y confirmar D-027.
- Spec 002, tarea 10: responder qué gustó, si sigue soso y si apetece otra partida; aprobar o descartar los ajustes propuestos; decidir si las balas deben gastarse.
- Tras las tareas 11 a 13: jugar dos partidas más para cerrar la tarea 10 (selección, balas que vuelven y curación visible).

## Riesgos

- El Tahúr gana bastante menos que El Chico en la simulación (31,4 % frente a 53,8 % con el bot de carga). Puede ser el bot (elige el giro con una regla simple) o el personaje. Decidir tras jugarlo.
- Los agentes nuevos no se han invocado todavía.
- Sonidos CC0 elegidos sin escucharlos (D-027); los juzga el usuario.

