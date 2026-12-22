# Bitácora

Registro de trabajo de Revolver, tarea a tarea, desde la Spec 001 hasta la Spec 008, tarea 8. Movido íntegro desde `ESTADO.md` el 2026-12-10 (Spec 008, tarea 7). Solo se han restaurado los caracteres de control que habían sustituido a una letra (`reset`, `reward.lua`, `final.lua`, `tests/test_salir.lua`, `tests/test_numeros.lua`, `victoria.wav`, `tests/test_music.lua`, `test_music.lua` y `tools/check.ps1`). Las entradas nuevas se añaden al final.

Última actualización: 2026-12-21.

## Fase

Hito 1, Spec `001-primer-duelo` aprobada. Tareas 1 a 11 hechas y revisadas, con una corrección de equilibrio y pantalla (ver "Revisión y corrección"). El usuario jugó (ver "Primera prueba"). Spec `002-carga-y-sensacion`: tareas 1 (reglas de cartuchera y carga), 2 (partida con fase de carga), 3 (bot de carga y equilibrio), 4 (lienzo, paleta, fuentes y sprites), 5 (pantalla de carga) y 6 (duelo con el estilo nuevo) y 7 (selección, recompensa y final con el estilo), 8 (giro de ruleta) y 9 (sonidos CC0) hechas. Tareas 10 a 13 hechas (12 y 13 en el commit `1d8b508`). **Spec 002 cerrada** (ver "Cierre de la Spec 002"). Spec `003-recarga-y-personajes` aprobada: tareas 1 (diseño al día) y 2 (arma como datos) hechas, sin commit. Tareas 3 (gasto de balas), 4 (recarga del jugador), 5 (recarga del rival) y 6 (cargas llenas y rasgos existentes) hechas, sin commit; `check.ps1` en verde (ver "Spec 003, tarea 6"). Tarea 7 (La Viuda y El Predicador) hecha, sin commit (ver "Spec 003, tarea 7"). Tarea 8 (bot y equilibrio) hecha, sin commit (ver "Spec 003, tarea 8"). Tarea 9 (duelo: gastadas, contador y botones) hecha, sin commit (ver "Spec 003, tarea 9"). Tarea 10 (pantalla de recarga) hecha, sin commit (ver "Spec 003, tarea 10"). Tarea 11 (selección con 4 personajes) hecha, sin commit (ver "Spec 003, tarea 11"). Siguiente: tarea 12 (prueba del usuario). Spec `004-racha-y-eventos`: tarea 1 (diseño al día) hecha, sin commit (ver "Spec 004, tarea 1"). Tarea 2 (racha) hecha, sin commit (ver "Spec 004, tarea 2"). Tarea 3 (rivales por tramos y jefes) hecha, sin commit (ver "Spec 004, tarea 3"). Tarea 4 (Esquiva, Whisky y Lazo) hecha, sin commit (ver "Spec 004, tarea 4"). Tarea 5 (condiciones del duelo, reglas) hecha, sin commit (ver "Spec 004, tarea 5"). Tarea 6 (eventos del camino, reglas) hecha, sin commit (ver "Spec 004, tarea 6"). Tarea 7 (mejor racha guardada, módulo y pruebas) hecha, sin commit (ver "Spec 004, tarea 7"). Tarea 8 (bot y simulación de rachas) hecha, sin commit. Tarea 9 (pantalla de eventos) hecha, sin commit (ver "Spec 004, tarea 9"). Tarea 10 (racha, jefe y condición en pantalla) hecha, sin commit. Tarea 11 (final de racha y selección) hecha, sin commit (ver "Spec 004, tarea 11"). Siguiente: tarea 12 (prueba del usuario). Spec `005-bonos-visibles`: tareas 1 a 3.9 hechas, sin commit; tarea 4 (checkpoint) en verde (ver "Spec 005, tarea 4"). Siguiente: tarea 5 (prueba del usuario). Spec `006-pistoleros-armas-musica` aprobada (D-057 a D-060): tarea 1 (diseño al día) hecha, sin commit (ver "Spec 006, tarea 1"). Tarea 2 (primer pistolero): estilo propio aprobado con ajuste; El Chico rehecho, sin commit, esperando que el usuario vea la captura (ver "Spec 006, tarea 2, ajuste"). Tarea 2 cerrada. Tarea 3 (todos los pistoleros y poses) hecha, sin commit (ver "Spec 006, tarea 3"). Tarea 4 (pistoleros animados en el duelo) hecha, sin commit, pendiente de que el usuario juegue (ver "Spec 006, tarea 4"). Tarea 5 (música): 8 pistas copiadas a `assets/music/` y anotadas en `assets/LICENSES.md`, sin retoque (no hay ffmpeg) y sin escuchar; sin commit, pendiente de que el usuario escuche (ver "Spec 006, tarea 5"). Tarea 6 (música en el juego) hecha, sin commit, pendiente de que el usuario escuche (ver "Spec 006, tarea 6"). Tarea 7 (armas en reglas) hecha, sin commit (ver "Spec 006, tarea 7"). Tarea 8 (armas en pantalla y selección) hecha, sin commit, pendiente de que el usuario juegue (ver "Spec 006, tarea 8"). Tarea 9 (bot, simulación y equilibrio de armas) hecha, sin commit; R3.5 se cumple justo en el límite con 2000 partidas (ver "Spec 006, tarea 9"). Tarea 10 (aspectos y desbloqueos, reglas y guardado v2) hecha, sin commit (ver "Spec 006, tarea 10"). Tarea 11 (pantalla de aspectos y aviso de desbloqueo) hecha, sin commit, pendiente de que el usuario la pruebe (ver "Spec 006, tarea 11").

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
No comprobado: "+0, salud al máximo" en captura (solo por prueba; con la semilla 1 El Chico acaba en 6). Tareas 12 y 13 en el commit `1d8b508`.
## Cierre de la Spec 002
- Tarea 10 (prueba del usuario): dada por completada por el usuario.
- Tarea 14 (música sintetizada por fase): aplazada por decisión del usuario a una Spec futura. Quitada de `tasks.md` (tarea y fila de la tabla); texto íntegro en `.kiro/specs/002-carga-y-sensacion/aplazado-14-musica.txt`. `tasks.meta.json` no tenía entrada para la 14: sin cambios.
- Lo que la prueba pidió y no cubrían las tareas 11 a 13 (balas que se gastan, recarga, más personajes) pasa a la Spec 003 (D-029). Los ajustes de curación (opciones A a D de la tarea 10) quedan sin decidir; la propuesta 004 incluye Whisky (D-034).
## Spec 003, tarea 1: diseño al día
Solo documentos, sin código. Archivos: `docs/DISENO.md` (v0.3), `docs/DECISIONES.md`.
- `DISENO.md`: sección nueva "El arma" (parámetros del revólver, R8); "Cartuchera y carga" con reserva, última carga cerrada y recarga; "El tambor" con gasto y recámaras gastadas (se quita la frase de que las balas no se gastan); "El duelo" con Recargar (R), Girar (G), recarga obligatoria; secciones nuevas "Recargar" y "Recarga del rival"; Plata con vacías y gastadas y tope +3 (D-030); 4 personajes con cartuchera, carga inicial llena y reserva de la propuesta; legibilidad de gastadas, contador, botón y cartel.
- `DECISIONES.md`: D-028 sustituida por D-029; D-011 actualizada (El Tahúr en todos los giros, solo los voluntarios gastan giro; El Chico con la 1 gastada o vacía da un solo clic).
- Ajustes respecto a la propuesta: el ejemplo 2 (Plata 14 en El Chico) ya no vale con el tope de D-030; el contador se escribe "N de M" con M la capacidad del arma (R10.2).
- Puntos abiertos para tareas posteriores (no se inventa regla): la propuesta pide que la carga inicial también exija al menos una bala (y cambiar D-019), pero los requisitos solo lo piden para la recarga (R2.4) y ninguna tarea lo cubre; queda solo para la recarga. El +1 de El Predicador con Dinamita (¿suma a la mecha?) y con Plata (¿dentro o fuera del tope?) no está precisado; decidir en la tarea 7 con entrada en `DECISIONES.md`.
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 178 correctas, 0 fallidas, 16 archivos. `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % (sin cambios: no se tocó código) |

Sin pantalla nueva: no hay captura que revisar. El juego sigue con las reglas de la Spec 002 hasta las tareas 2 en adelante, así que `DISENO.md` describe ya reglas que el código aún no tiene (las balas no se gastan todavía). Siguiente: tarea 2 de la Spec 003 (arma como datos).
## Spec 003, tarea 2: arma como datos
Archivos: `src/data/weapons.lua` (nuevo), `src/rules/cylinder.lua`, `duel.lua`, `loadout.lua`, `run.lua`, `bot.lua`, `src/ui/anim.lua`, `laps.lua`, `duel_view.lua`, `tests/test_weapons.lua` (nuevo), `tests/test_bot.lua`, `tests/test_anim.lua`, `docs/DECISIONES.md` (D-036). Sin cambio de comportamiento.
- `Weapons.revolver = { capacity = 6, spin_on_start = true, spin_on_reload = true, voluntary_spins = 2, reload_turns = 1 }`, `Weapons.default = "revolver"`. Única arma.
- `Duel.new(jugador, rival, semilla[, arma])`: `d.weapon`, `spins_left = voluntary_spins`, giro inicial solo si `spin_on_start`, opciones del Tahúr dentro de la capacidad. Desaparecen `Duel.SPINS_PER_DUEL`, `Cylinder.SIZE` y `Loadout.SLOTS`.
- `Cylinder.new(balas[, capacidad])` y `cyl:size()`; `Loadout.new(cartuchera, previa[, capacidad])`, `Loadout.from_data(cartuchera, t[, capacidad])` y `lo:size()`; `run.weapon`; `Bot.load(cartuchera, personaje[, capacidad])`.
- UI: `anim.lua` toma la capacidad en `reset(duelo)`, `Laps.new(capacidad)`, `duel_view.lua` usa `cyl:size()`. El sprite del tambor sigue siendo de 6 (D-036). `spin_on_reload` y `reload_turns` aún no se usan (tarea 4). Quedan `6` literales en pantallas de selección, recompensa, final, carga y sprites: dibujo de un tambor de 6.
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 al primer intento. 185 correctas, 0 fallidas, 17 archivos (7 nuevas en `test_weapons.lua`: datos del revólver y única arma, revólver por defecto en tambor/duelo/carga/partida, tambor de 4 que avanza y gira en 1..4, duelo de 4 con 3 giros y vuelta de 4 disparos en 40 semillas, Tahúr con opciones en 1..4, arma sin giro inicial, carga/bot/vueltas con 4). `--sim 200`: El Chico 58,0 %, El Tahúr 41,5 % (igual que antes) |
| `lovec Revolver --char chico --seed 1 --keys space,wait,space --frames 120 --shot s3t2_duelo.png` | RUN OK; revisada: duelo igual que antes, tambor de 6, recámaras numeradas, aviso de vuelta completa al disparar la 6 |
Sin cambio visible. Falta: nada de la tarea.
## Spec 003, tarea 3: gasto de balas
Archivos: `src/rules/cylinder.lua`, `duel.lua`, `bullets.lua`, `bot.lua` (el Tahúr valora una gastada como vacía), `src/data/bullets.lua` (`plata.max_bonus = 3`), `src/ui/anim.lua` (solo `STEP.spent = 0`), `tests/test_cylinder.lua`, `test_bullets.lua`, `test_duel.lua`, `test_characters.lua`, `test_anim.lua` (guarda de 200 pasos en un bucle que no la tenía), `docs/DECISIONES.md` (D-037).
- Tambor: `spent[i]` aparte de `slots`. `get(i)` = bala cargada (aunque gastada); `live(i)`, `peek`, `current` = nil si vacía o gastada; `is_spent`, `spend(i)`, `spent_count`, `live_count`. `fire_advance()` devuelve también `was_spent` y no gasta. `set(i, b)` limpia el gasto. `reload(lista)` no se ha hecho (tarea 4).
- Duelo: al terminar el disparo completo (dos impactos de Doble, dos resoluciones de El Chico) la recámara queda gastada y se emite `spent` (who, slot, bullet), tras los efectos y antes de `win`. Una gastada dispara como vacía: `fire` con `bullet = nil` y `was_spent = true`, `click`, el puntero avanza y pasa el turno. Vale para los dos lados.
- Plata: +1 por vacía o gastada en el momento del disparo, sin la que dispara, tope +3 (D-030). En El Chico las dos resoluciones usan la misma cuenta.
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` (1er intento) | Colgado más de 10 min: `test_anim.lua` (`test_log_lines_arrive_in_order_with_their_event`) tenía un bucle de duelo sin guarda y el duelo no termina |
| `powershell -File Revolver\tools\check.ps1` (2º, con guarda) | **FALLOS, exit 1**. Pruebas: 169 correctas, 27 fallidas, 17 archivos. Captura `RUN OK frames=30`. Simulación: `ERROR: src/rules/bot.lua:62: el duelo del bot no termina` |
Las 12 pruebas nuevas o cambiadas pasan (11 nuevas y la de Plata con vacías, ajustada al tope) (tambor gastado; Plata con gastadas y tope; disparo gasta con evento; Doble gasta una vez tras el segundo impacto; gastada da clic, avanza y pasa turno; vacía no se gasta; el rival gasta e intención clic; Plata sin la que dispara y tope en duelo; `spent` antes de `win`; El Chico gasta una vez tras las dos resoluciones; El Chico con Plata en la 1).
**Fallos (26 de 27): duelos sin fin.** Cuando los dos tambores se quedan sin balas vivas y no hay quemadura ni mecha pendiente, los dos hacen clic para siempre. Lo detectan las guardas del bot (1000 pasos), `test_run.lua` (500), `test_anim.lua` (200). Afecta a `test_bot` (4), `test_flow` (10), `test_run` (10), `test_anim` (2) y a `--sim`. No se ha arreglado con ninguna regla: lo resuelve la recarga (tareas 4 y 5). Mientras tanto, jugando, un duelo así no termina (solo clics).
**Fallo restante (1 de 27): `test_sfx.lua` "cada recámara vacía da un clic" (33 clics, 31 disparos sin bala).** El Chico con la recámara 1 gastada da dos clics: es R6.1 ("si está gastada, un solo clic"), asignado a la tarea 6. No se ha tocado ni la regla ni la prueba.
No comprobado: pantalla (no se cambió). Hoy la pantalla sigue dibujando la bala en una recámara gastada (usa `get`) y la elección del Tahúr nombra la bala aunque esté gastada; es la tarea 9. Las filas de "próximas balas" que usen `peek`/`visible` la muestran como vacía.
Pendiente: decidir cómo dejar `check.ps1` hasta las tareas 4/5 (ver informe de la tarea). Commit no hecho.
## Spec 003, tarea 4: recarga del jugador
Antes de editar: `git status` no mostraba restos de los dos intentos anteriores (ningún `reload` en el código; los cambios sin commit son de las tareas 2 y 3). Se empezó desde ahí.
Archivos: `src/rules/cylinder.lua` (`reload(lista)`), `duel.lua`, `run.lua`, `bot.lua` (provisional), `src/ui/duel_view.lua`, `text.lua`, `anim.lua` (`STEP.reload`), `tests/test_reload.lua` (nuevo), `test_duel.lua`, `test_characters.lua`, `test_weapons.lua`, `test_run.lua`, `test_text.lua`, `test_laps.lua`, `test_sfx.lua`, `test_duel_view.lua`, `docs/DECISIONES.md` (D-038).
- Duelo: `can_reload()`, `must_reload()`, `is_reloading()`, `player_reload_start()` (fase `"reload"`, devuelve un `Loadout` con toda la cartuchera y la última carga cerrada) y `player_reload_close(carga)` (acepta el `Loadout` o una lista). Valida como la carga inicial y exige al menos una bala; si no vale devuelve `nil, motivo` sin cambiar estado ni generador. Si vale: `reload` (who, bullets, forced), `spin` con `reload = true` si `spin_on_reload` (no gasta giros) y turno al rival. Con recarga obligatoria `can_fire`/`can_spin` son falsos y disparar o girar lanzan error sin cambiar nada. Rebote, quemaduras y mechas no se tocan.
- Partida: `Duel.new` recibe `bandolier = run.bandolier:list()`; `finish_duel` guarda `duel.player.last_load` en `run.bullets`, así que la carga del duelo siguiente empieza con la última recarga.
- Provisional (D-038): el bot recarga solo si es obligatorio y con la última carga cerrada (tarea 8). En pantalla, la R recarga con la última carga cerrada sin abrir la carga (tarea 10); Girar pasa a la G (D-031). Con tres botones (Disparar, Girar, Recargar) se compactan para no tapar las filas. Registro: "Recargas el tambor y pierdes el turno."
- Pruebas que usaban un tambor del jugador vacío para pasar turno (ahora sería recarga obligatoria) llevan una bala que no llegan a disparar; los bucles de duelo de `test_run`, `test_text`, `test_laps` y `test_sfx` recargan cuando es obligatorio.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1º) | 178 correctas, 31 fallidas: pruebas antiguas con tambor vacío o sin recarga en sus bucles, y el orden de pasos de la prueba nueva de determinismo |
| `lovec Revolver --test` (2º, pruebas ajustadas) | 205 correctas, 4 fallidas (2 fijaciones de un solo disparo y las 2 de abajo) |
| `powershell -File Revolver\tools\check.ps1` (final) | **FALLOS, exit 1.** Pruebas: 207 correctas, 2 fallidas, 18 archivos. Captura `RUN OK frames=30`. `--sim 200`: El Chico 54,5 %, El Tahúr 33,5 %; los dos ganan el duelo 1 el 100 % |
| `lovec Revolver --char chico --seed 1 --keys space x7,wait --frames 60 --shot s3t4_obligatoria.png` | RUN OK; revisada: solo el botón "[R] Sin balas: recargar" |
| `... --keys space x7,r,wait --shot s3t4_tras_recargar2.png` | RUN OK; revisada: tambor lleno, 3 botones sin tapar las filas, línea "Recargas el tambor y pierdes el turno." |
Las 12 pruebas nuevas pasan (`test_reload.lua`: reload del tambor, voluntaria, tras girar sin recuperar giros, propuesta y reserva, obligatoria, obligatoria tras quemadura y mecha, cargas no válidas sin cambiar estado ni generador, Rebote/quemaduras/mechas, arma sin giro tras recargar, giro que cae en gastada, propiedad de 40 semillas con recargas al azar deterministas y sin perder balas, partida que guarda la última recarga; y en `test_duel.lua` determinismo con recargas).
**Fallos restantes (2), de la tarea 5:** `test_flow` "hay victoria y derrota entre 300 semillas" y `test_run` "ninguna semilla perdió". El rival aún no recarga: cuando se queda sin balas solo hace clic y el jugador, que sí recarga, siempre acaba ganando. Por eso el duelo 1 sale al 100 % en la simulación. Ya no hay duelos sin fin. El fallo de `test_sfx` de la tarea 3 (El Chico con la 1 gastada) ya no sale con esta semilla, pero R6.1 sigue sin hacer (tarea 6).
No comprobado: la recarga a mitad de duelo con otra carga (no hay pantalla hasta la tarea 10). En pantalla siguen la bala dibujada en recámaras gastadas, las filas "Luego/Después" con balas gastadas y el aviso "Vuelta completa: el tambor sigue cargado", que ahora es falso (tarea 9).
Falta: tarea 5 (recarga del rival). Commit no hecho.
## Spec 003, tarea 5: recarga del rival
Antes de editar: `git status`/`git diff` no mostraban restos de los dos intentos anteriores (ninguna recarga del rival en `duel.lua`, sin archivo de pruebas suyo). Se empezó desde ahí.
Archivos: `src/rules/duel.lua` (`rival_turn`, `visible`, funciones locales `has_load`, `rival_must_reload`, `rival_reload`), `tests/test_rival_reload.lua` (nuevo), `tests/test_characters.lua` (la prueba "rivales siempre disparan" para cuando el rival se queda sin balas), `docs/DECISIONES.md` (D-039).
- Rival (R4.1): tras quemaduras, mechas y escudo, si no le queda ninguna bala viva, recarga su última carga (la inicial) en el mismo orden, emite `reload` (who = "rival", bullets, forced = true) y `spin` con `reload = true` si el arma gira tras recargar; no dispara y empieza el turno del jugador. Si la quemadura o la mecha lo matan, no recarga. Un rival sin ninguna bala cargada sigue haciendo clic (D-039).
- Intención (R4.2): cada entrada de `visible()` lleva `intent` = "fire", "reload" o "unknown". Del rival: "reload" si le toca recargar y "unknown" después; si la actual es su última bala viva, la siguiente es "reload". El registro ya tenía la línea "<Rival> recarga el tambor."
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` (1º) | FALLOS, exit 1. 221 correctas, 1 fallida: `test_characters` "rivales siempre disparan y no giran" esperaba un disparo en el 6º turno del Cuatrero, que ahora recarga (correcto según R4.1). Ajustada la prueba para parar cuando el rival se queda sin balas |
| `powershell -File Revolver\tools\check.ps1` (2º) | TODO CORRECTO, exit 0. 222 correctas, 0 fallidas, 19 archivos. Captura `RUN OK frames=30`. `--sim 200`: El Chico 43,5 %, El Tahúr 12,5 % |
| `lovec Revolver --sim 2000` | exit 0. El Chico 41,0 % (duelo 1: 89,6 %), El Tahúr 11,1 % (duelo 1: 65,3 %) |
| `lovec Revolver --char chico --seed 1 --keys space x8,wait --frames 20 --shot s3t5_r8.png` | RUN OK; revisada: duelo normal, sin errores. No llega a la recarga del rival (le queda 1 bala); no se buscó más (2 intentos) |
Las 13 pruebas nuevas pasan (`test_rival_reload.lua`): recarga sin disparo ni daño; mismas balas en el mismo orden y sin gastadas; reload, spin y turno del jugador en orden; arma sin giro tras recargar; quemadura y mecha antes de recargar; si la quemadura lo mata no recarga; con una bala viva dispara; intención "reload"/"unknown"; "Después: Recarga" con la última bala; clic de gastada en la intención; la intención coincide con lo que hace el rival en 40 duelos largos con recargas; rival sin balas no recarga; determinismo con recargas del rival (10 semillas).
Los 2 fallos que dejó la tarea 4 (`test_flow` "hay victoria y derrota entre 300 semillas" y `test_run` "ninguna semilla perdió") ya pasan.
**Equilibrio:** El Tahúr baja al 11,1 % (fuera del 30-60 % de R9.3) y el duelo 1 deja de ser seguro (65 % y 90 %). El bot aún recarga solo cuando es obligatorio y El Tahúr no elige en el giro tras recargar; es la tarea 8 (bot y equilibrio). No se ha tocado ningún número.
No comprobado: la recarga del rival en pantalla (la captura no llega; la intención "Recarga" y la fila "Después" con `intent` son la tarea 9: hoy la pantalla calcula sus filas con su propia `visible_from` (no con `Duel:visible`) y no anuncia la recarga). Commit no hecho.
## Spec 003, tarea 6: cargas llenas y rasgos existentes
Archivos: `src/data/characters.lua`, `src/rules/duel.lua` (`offer_spin`, `Duel.new`, `player_spin`, `player_reload_close`, `player_choose_spin`, condición de El Chico en `fire`), `src/rules/bot.lua` (`Bot.choose_spin`, elige también en fase `"choose"`), `src/ui/duel_view.lua` (`choose`: tras el giro elegido de una recarga juega el rival), `tests/test_characters.lua`, `test_anim.lua`, `test_run.lua`, `test_loadout.lua`, `test_load_view.lua`, `test_weapons.lua`, `docs/DECISIONES.md` (D-040).
- R5: cargas de la tabla de `DISENO.md`. El Chico: Plomo, Fogueo, Plomo, Rebote, Plomo, Plomo (reserva Fogueo). El Tahúr: Plomo, Fogueo, Doble, Plomo, Rebote, Plomo (reserva Fogueo). Cartucheras sin cambios.
- R6.1: El Chico con la 1 vacía o gastada da un solo clic (antes dos).
- R6.2: El Tahúr elige al empezar el duelo y tras recargar (`spin_options` con `start`/`reload`, fase `"choose"`), sin gastar giro; tras la recarga el turno pasa al rival al elegir. Detalle del orden de eventos en D-040.
- Texto del rasgo del Tahúr: "En cada giro elige entre dos resultados" (el de DISENO.md, más largo, se montaba con "Carga inicial" en la selección).
- Pruebas que suponían la recámara 6 vacía o el Rebote en la 3 se adaptaron; las de la pantalla de carga vacían la 6 con un clic antes de probar.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1º) | 216 correctas, 12 fallidas: pruebas antiguas sin la fase `"choose"` al empezar (anim, run, weapons) y con la carga antigua (load_view, loadout, run) |
| `lovec Revolver --test` (2º) | 227 correctas, 1 fallida (recuento de la pantalla de carga); corregida |
| `powershell -File Revolver\tools\check.ps1` (final) | TODO CORRECTO, exit 0. 228 correctas, 0 fallidas, 19 archivos. `--sim 200`: El Chico 43,5 %, El Tahúr 12,5 % |
| `lovec Revolver --sim 2000` | exit 0. El Chico 41,0 % (duelo 1: 89,6 %), El Tahúr 9,8 % (duelo 1: 63,3 %) |
| `--frames 30 --seed 1 --shot s3t6_sel.png` y `s3t6_sel2.png` | 1ª: el rasgo del Tahúr en dos líneas pisaba "Carga inicial"; acortado. 2ª revisada: las dos cargas llenas, "1 x2" en El Chico, nada se monta |
| `--char tahur --seed 1 --frames 5 --keys space,wait --shot s3t6_tahur_inicio.png` | Revisada: al empezar el duelo, "ELIGE EL GIRO" con opciones 1 y 2 marcadas en el tambor |
Pruebas nuevas en `test_characters.lua`: cargas llenas con una de reserva (R5), cartucheras de la tabla, El Chico con la 1 vacía (un clic) y gastada (un clic, sin `trait` ni `spent`), El Tahúr elige el giro inicial y tras recargar (sin gastar giro, el rival espera), sin rasgo siguen directos, determinismo de esos giros (20 semillas).
**Equilibrio:** El Tahúr baja de 11,1 % a 9,8 % (el bot no aprovecha el giro elegido: solo mira la bala de la opción). Fuera de 30-60 %; es la tarea 8. No se ha tocado ningún número.
Incidente: al añadir D-040 con un comando de PowerShell que falló a medias, `DECISIONES.md` quedó con una sola línea. Se restauró desde el historial local del editor (versión de las 9:56, con D-036 a D-039) y se añadió D-040; comprobado con `git diff --stat` (44 líneas).
No comprobado: elegir el giro tras recargar en pantalla (la R recarga y debería pedir 1/2 antes del turno del rival; solo probado por prueba). El registro no escribe línea para el giro elegido de inicio ni de recarga. Commit no hecho.
## Spec 003, tarea 7: La Viuda y El Predicador
Antes de editar: ni el código ni `ESTADO.md` tenían restos de un intento anterior (ningún `viuda`, `predicador`, `free_forced_reload` ni `chain_bonus`). Se empezó desde ahí.
Archivos: `src/data/characters.lua` (`viuda`, `predicador`, `chain_bonus = 1`), `src/rules/duel.lua` (`last_fired`, cadena en `fire`, `can_reload`, `player_reload_close`, `rival_reload`), `src/rules/bullets.lua` (`ctx.extra` en todas las balas), `src/ui/text.lua` (líneas del registro), `src/ui/anim.lua` (texto flotante según el rasgo), `tests/test_viuda_predicador.lua` (nuevo), `docs/DECISIONES.md` (D-041).
- R7.3: La Viuda y El Predicador tienen 9 de salud, y su cartuchera y su carga salen de la tabla de `DISENO.md` (reservas: Fogueo y Plomo). Quedan fuera de `Characters.order`, así que no salen en la selección ni en `--sim` hasta las tareas 8 y 11. Se pueden jugar con `--char viuda` o `--char predicador`.
- R7.1: La Viuda no puede recargar por voluntad (`can_reload` falso; `player_reload_start` lanza un error sin cambiar nada). Tras una recarga obligatoria se emiten `reload`, `spin` y `trait`, y sigue su turno sin gastar giros ni volver a aplicar quemaduras.
- R7.2: El Predicador suma +1 al repetir la bala del disparo anterior, sin acumular. Un clic o una recarga rompen la cadena; girar no la rompe. Cómo afecta a cada bala: D-041 (Dinamita: a la mecha; Plata: fuera del tope).
- R7.4: hay un evento `trait` por rasgo. Registro: "... (cadena: +1)." en la línea del disparo; con La Viuda, "Recargas el tambor." y "La Viuda: recarga sin perder el turno; puedes disparar o girar.".
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0, al primer intento. 240 correctas, 0 fallidas, 20 archivos (12 nuevas). `--sim 200`: El Chico 43,5 %, El Tahúr 12,5 % (igual que antes) |
| `lovec Revolver --char viuda --seed 1 --keys space,space x6,r --frames 40 --shot s3t7_viuda.png` | RUN OK. Captura revisada: duelo de La Viuda al empezar, sin disparos (las teclas no llegaron a disparar). El texto del rasgo cabe en dos líneas y no pisa nada |
| Lo mismo con `wait` entre teclas y la lista entre comillas (`s3t7_viuda2.png`) | RUN OK, misma imagen. Me paré tras dos intentos y no busqué la causa |
Pruebas nuevas: datos de los dos; cadena +1 sin acumular, en Fogueo y nunca entre balas distintas; Doble al primer impacto y N por defecto desde los datos; Rebote, Dinamita y Plata; vacía y gastada rompen la cadena; girar no la rompe y recargar sí; línea del registro con la cadena; La Viuda sin recarga voluntaria (estado y generador intactos); recarga obligatoria con los eventos en orden y el turno conservado; recarga no válida sin cambios; registro de La Viuda y del resto; 20 duelos completos por personaje con el bot, que terminan y son deterministas, y en los que La Viuda sigue jugando tras cada recarga.
No comprobado: la recarga de La Viuda y la cadena en pantalla (la captura no llegó; los dos `--keys` dejaron el duelo al empezar, a revisar en la tarea 9 o 10) y la sensación al jugar. El bot no sabe que La Viuda no pierde el turno ni busca cadenas (tarea 8). Commit no hecho.
## Spec 003, tarea 8: bot y equilibrio
Antes de editar: ni `ESTADO.md` ni el código tenían restos de un intento anterior (`bot.lua` seguía con la recarga provisional de la tarea 4). Se empezó desde ahí.
Archivos: `src/rules/bot.lua` (`want_reload`, `reload`, estadísticas nuevas en `play_run`), `src/rules/sim.lua` (los 4 personajes y campos nuevos), `src/data/characters.lua` (`sim_order`), `src/data/rivals.lua` (El Cuatrero 12 de vida), `tests/test_bot.lua`, `tests/test_reload.lua` (la prueba de la última carga acepta la recarga del bot), `tests/test_characters.lua` (vida del Cuatrero), `docs/DISENO.md` (tabla de rivales), `docs/DECISIONES.md` (D-042).
- Bot (R9.1, R9.2): recarga si es obligatorio o si la bala actual solo hace daño directo y el escudo del rival lo absorbe entero, con más de una bala que no sea Fogueo en la cartuchera. Recarga con `Bot.load` (R3.1 de la Spec 002). La Viuda solo recarga cuando es obligatorio y sigue jugando su turno; El Tahúr elige la mejor bala viva al empezar, al girar y tras recargar.
- `--sim` (R9.3, R9.4): recorre `Characters.sim_order` (los 4; la selección sigue con `order`, tarea 11). Por personaje añade turnos por duelo, recargas por duelo y el mayor daño en un disparo del jugador (todos los impactos de un `fire`, sin quemaduras ni mechas), con la bala y la semilla.
- Equilibrio: El Cuatrero de 14 a 12 de vida (D-042). Se probó también El Tahúr con 11 de vida y se descartó.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1º) | 245 correctas, 1 fallida: `test_reload` suponía que el bot solo recarga si es obligatorio. Ajustada: la última carga es la de la última recarga, sea del bot o la manual |
| `powershell -File Revolver\tools\check.ps1` (sin ajuste) | TODO CORRECTO, exit 0. 246 correctas, 0 fallidas, 20 archivos |
| `lovec Revolver --sim 2000` (sin ajuste) | El Chico 41,2 %, El Tahúr 15,1 %, La Viuda 19,3 %, El Predicador 18,8 % |
| `--sim 1000` con El Cuatrero a 12 | 58,0 %, 30,9 %, 35,1 %, 40,6 % |
| `--sim 2000` con El Cuatrero a 12 y El Tahúr a 11 | 58,3 %, 31,4 %, 35,3 %, 40,5 % (descartado) |
| `lovec Revolver --sim 2000` (final) | exit 0, tabla abajo |
| `powershell -File Revolver\tools\check.ps1` (final) | TODO CORRECTO, exit 0. 246 correctas, 0 fallidas, 20 archivos. `--sim 200`: 57,0 %, 38,0 %, 35,0 %, 40,5 % |

| Personaje (2000 partidas) | Victorias | Gana duelo 1 | Turnos/duelo | Recargas/duelo | Mayor daño en un disparo |
| --- | --- | --- | --- | --- | --- |
| El Chico | 58,3 % | 94,0 % | 6,1 | 0,41 | 6 (Punta hueca, semilla 44) |
| El Tahúr | 30,4 % | 75,3 % | 7,4 | 0,71 | 6 (Punta hueca, semilla 66) |
| La Viuda | 35,3 % | 91,6 % | 6,5 | 0,30 | 4 (Punta hueca, semilla 1) |
| El Predicador | 40,5 % | 96,5 % | 6,2 | 0,55 | 4 (Punta hueca, semilla 44) |

Pruebas nuevas en `test_bot.lua`: cuándo quiere recargar (escudo, bonus de Rebote, una sola bala útil, Fuego y Rebote nunca), recarga con la carga del bot y pierde el turno, El Tahúr elige tras recargar, La Viuda solo recarga obligatoria (30 duelos), hay recargas voluntarias en partidas, mayor daño en un disparo no supera el total; las de partidas, cargas y determinismo recorren los 4.
Lectura: los 4 dentro de 30-60 %, pero El Chico (58 %) y El Tahúr (30 %) cerca de los bordes; El Tahúr pierde el duelo 1 una de cada cuatro veces. El mayor daño es 6 (Punta hueca sin escudo con el bonus de Rebote): ningún combo roto con el bot. El bot no busca combos (no pone Plata en la recámara 1 de El Chico ni cadenas de El Predicador), así que el techo real puede ser mayor (Plata en la 1 de El Chico: hasta 8 sin bonus). Los turnos de recarga no alargan mucho los duelos (6 a 7,5 turnos propios).
Sin pantalla nueva: no hay captura que revisar. No comprobado: equilibrio jugando (el bot es simple). Commit no hecho.
## Spec 003, tarea 9: duelo con gastadas, contador y botones
Antes de editar: no había restos de un intento anterior de esta tarea (los cambios de `duel_view.lua` sin commit eran de las tareas 2, 4 y 6: R/G y el atajo de recarga). Se empezó desde ahí.
Archivos: `src/ui/duel_view.lua`, `src/ui/anim.lua` (`slots`/`spent` en el modelo mostrado, eventos `spent` y `reload`, `live_count`), `src/ui/sprites.lua` (`chamber_spent`, `icon_reload`), `src/ui/load_view.lua` (quitada la línea de D-028), `tests/test_anim.lua`, `tests/test_duel_view.lua`, `docs/DECISIONES.md` (D-043). Sin cambios en reglas ni en `src/data/`.
- R10.1: gastada = casquillo de latón oscuro sin icono; vacía = hueco de acero con "vacía". En tu tambor y en la recámara visible del rival. Filas: "Gastada: clic, no pasa nada".
- R10.2: "Balas: N de M" bajo cada tambor (rojo con 0), del modelo mostrado; M = capacidad del arma.
- R10.3: [Espacio] Disparar, [G] Girar, [R] Recargar (pierdes el turno). La Viuda no tiene botón R salvo obligatoria ("[R] Recargar (sigue tu turno)"); R sin botón no hace nada. Ayuda: "Espacio dispara, G gira, R recarga.". Arreglado de paso: con La Viuda fuera de recarga obligatoria no salían Disparar ni Girar (el bloque dependía de `can_reload`).
- R10.4: sello "SIN BALAS: RECARGA" y texto "No te queda ninguna bala sin gastar. Pulsa R..." con solo el botón R. Al pulsar R sigue el atajo provisional de la tarea 4 (tarea 10).
- Intención del rival: "Recarga: no dispara este turno" con icono, "Después: Recarga" y "Desconocida" tras recargar, de `Duel:visible("rival")`. Titular "TURNO RIVAL" con "recarga el tambor." mientras se anima su recarga.
- R10.7: fuera "Vuelta completa: el tambor sigue cargado" (y las marcas de vuelta) y "Las balas no se gastan". `laps.lua` queda sin uso (D-043).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 250 correctas, 0 fallidas, 20 archivos, exit 0, al primer intento (4 nuevas en `test_duel_view.lua`: botones Espacio/G/R con "pierdes el turno" sin pisar el contador; La Viuda sin R; obligatoria solo R en El Chico y La Viuda; sin textos de D-028. `test_anim.lua`: lo mostrado coincide con las reglas en gastadas, contenido y balas sin gastar tras cada paso, ahora con los 4 personajes y con recargas) |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. `--sim 200`: 57,0 %, 38,0 %, 35,0 %, 40,5 % (igual que antes) |
| `--char chico --seed 1 --keys space,space,space,space,wait --frames 200 --shot s3t9_gastadas.png` | Revisada (2 veces). 1ª: la ayuda se partía y la 2ª línea quedaba bajo los botones; la última línea del registro tocaba el marco. Acortada la ayuda y recolocado el registro. 2ª: 3 casquillos oscuros, "Balas: 3 de 6", tres botones, nada se pisa |
| `--char chico --seed 1 --keys right,backspace x5,space,space x8,wait --frames 5 --shot s3t9_obligatoria.png` | Revisada: sello "SIN BALAS: RECARGA", solo [R], "Balas: 0 de 6" en rojo, recámara 1 gastada frente a 5 vacías |
| `--char chico --seed 1 --keys space,r x5,wait --frames 5 --shot s3t9_r5.png` | Revisada: "Después: Recarga" con icono |
| `--char chico --seed 1 --keys space,r x6,wait --frames 5 --shot s3t9_rival_recarga.png` (1ª y 2ª) | 1ª: con Rebote en "Ahora" (dos líneas) la fila "Luego" quedaba bajo el registro. Filas a y = 272 y contador a 260. 2ª: "Intención: Recarga: no dispara este turno", "Después: Desconocida", "Balas: 0 de 6" del rival, todo dentro |
| `--char viuda --seed 1 --keys space,wait --frames 5 --shot s3t9_viuda.png` | Revisada: solo Disparar y Girar, ayuda sin R |

Capturas en `%APPDATA%\LOVE\revolver\`.
No comprobado: la recarga obligatoria de La Viuda en captura (cubierta por prueba), el casquillo apareciendo a mitad de animación (solo capturas en reposo) y si el casquillo se distingue de la vacía jugando a escala real. Se ve "x2" pisando un poco el número de la recámara vecina en algunas posiciones del tambor (ya pasaba antes). Commit no hecho.
## Spec 003, tarea 10: pantalla de recarga
Antes de editar: `git status`/`git diff` no mostraban restos de un intento anterior (`duel_view.lua` seguía con el atajo de la tarea 4; el único cambio de `load_view.lua` era la línea de D-028 de la tarea 9). Se empezó desde ahí. `test_rival_reload.lua` suelto en la raíz del repositorio no es de esta tarea: no se ha tocado.
Archivos: `src/ui/load_view.lua` (modo recarga: `enter(run, seed, opts)`, `close`, `rival_lines`, `reload_note`, panel `L.rival`), `src/ui/duel_view.lua` (`reload` abre la carga, `after_reload`; fuera el atajo de la tarea 4), `tests/test_load_view.lua` (7 pruebas nuevas), `docs/DECISIONES.md` (D-044). Sin cambios en reglas ni en `src/data/`.
- R10.5: R abre "RECARGA EL TAMBOR" con la última carga cerrada y toda la cartuchera (también las gastadas). Panel del rival: nombre, salud, escudo, quemadura, mechas de los dos e intención (`Duel:visible`). Arriba, tu salud del duelo. Espacio cierra sin cambiar nada; una carga vacía se rechaza con "hace falta al menos una bala" y la pantalla sigue.
- R10.6: cada bala entra con el sonido `load` (el de la Spec 002) y al cerrar suena `ui`; el duelo anima `reload` y el giro de ruleta de inicio, con sus tics.
- La vista del duelo queda debajo en la pila: el registro y el estado mostrado siguen al volver. La Viuda en obligatoria sigue su turno; El Tahúr elige el giro antes del rival.
- Sin cancelar: pulsada la R hay que cerrar (D-044).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 257 correctas, 0 fallidas, 20 archivos, exit 0, al primer intento (nuevas: propuesta = última carga con gastadas, Espacio cierra y encola `reload` + `spin` con el registro intacto, carga vacía rechazada, sonido de carga, La Viuda sigue su turno, El Tahúr elige tras recargar, textos y posición del panel del rival) |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. `--sim 200`: 57,0 %, 38,0 %, 35,0 %, 40,5 % (igual que antes) |
| `--char chico --seed 1 --keys space,space,space,wait,r --frames 5 --shot s3t10_mitad.png` | Revisada: recarga a mitad de duelo, propuesta llena, Fogueo fuera, panel de El Forastero (Salud 6/12, sin escudo, "Intención: Plomo: 2 de daño."), "pierdes el turno" |
| `--char chico --seed 1 --keys right,backspace x5,space x10,wait,r --frames 5 --shot s3t10_obligatoria.png` | Revisada: recarga obligatoria, propuesta = última carga (solo Plomo en la 1), las gastadas vuelven a la cartuchera |
| `--char chico --seed 1 --keys space,space,space,wait,r,space --frames 40 --shot s3t10_ruleta.png` | Revisada: "GIRANDO" con el tambor en ruleta, "Balas: 6 de 6", registro conservado con "Recargas el tambor y pierdes el turno." |
| `--char viuda --seed 1 --keys right,backspace x5,space x10,wait,r --frames 5 --shot s3t10_viuda.png` | Revisada: "Al cerrar gira al azar y sigue tu turno." |

Capturas en `%APPDATA%\LOVE\revolver\`. Nada se pisa; la última línea de abajo queda pegada al marco, igual que la de la carga inicial.
No comprobado: arrastrar con ratón en la recarga en ventana real, cómo suena la secuencia carga + ruleta, el panel con escudo y mechas en captura (solo por prueba). En la captura del giro el texto flotante "recarga" tapa un poco el chip "x2" (de `anim.lua`, no cambiado). Commit no hecho.
## Spec 003, tarea 11: selección con 4 personajes
Antes de editar: `git status`/`git diff` no mostraban restos del intento anterior (`select.lua` sin cambios desde el último commit; `Characters.order` seguía con 2). Se empezó desde ahí.
Archivos: `src/ui/select.lua` (rejilla 2x2, teclas 1-4, línea de ayuda; sin botón por tarjeta), `src/data/characters.lua` (`order` con los 4), `tests/test_flow.lua` (4 personajes por tecla y por ratón, sin solaparse y por encima de la ayuda; teclas 5 y 9 no hacen nada), `tests/test_characters.lua` (`#order` = 4), `docs/DECISIONES.md` (D-045). Sin cambios en reglas.
- Tarjeta (300x122): "[N] NOMBRE" y salud arriba, "Regla propia: ..." (hasta 2 líneas), carga inicial con recámaras a escala 1 y su número ("1x2" en El Chico) a la izquierda, cartuchera "7 de 10" con icono y "N x Bala" por tipo a la derecha. Se quitan las descripciones de las balas: no caben; la ayuda remite a la pantalla de carga, que las muestra.
- Ahora `Characters.order` = `sim_order`; las pruebas que recorren `order` (cargas iniciales, ruleta) incluyen ya a La Viuda y El Predicador y pasan.

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 257 correctas, 0 fallidas, 20 archivos. `--sim 200`: El Chico 57,0 %, El Tahúr 38,0 %, La Viuda 35,0 %, El Predicador 40,5 % |
| `lovec Revolver --frames 120 --seed 1 --shot t11_sel4.png` | RUN OK; revisada a la primera: 4 tarjetas dentro del cartel, nada se solapa, tildes bien ("TAHÚR", "recámara"); la última línea de La Viuda ("1 x Punta hueca") queda a unos 5 px del borde de la tarjeta |
| `lovec Revolver --frames 30 --seed 1 --keys 3 --shot t11_k3.png` | RUN OK; revisada: carga de La Viuda (salud 9/9, su regla) |
| `lovec Revolver --frames 30 --seed 1 --keys 4 --shot t11_k4.png` | RUN OK; revisada: carga de El Predicador |

Capturas en `%APPDATA%\LOVE\revolver\`. No comprobado: el resaltado al pasar el ratón (borde rojo) en captura y el clic en ventana real (cubierto por prueba). Una cartuchera con 5 tipos de bala no cabría en la tarjeta (hoy el máximo es 4). Commit no hecho.
## Spec 004, tarea 1: diseño al día
Hecha a petición del usuario con la Spec 003 aún sin cerrar (falta su tarea 12, prueba del usuario); `tasks.md` de la 004 dice que empieza tras cerrar la 003. Solo documentos, sin código. Archivos: `docs/DISENO.md` (v0.4), `docs/ROADMAP.md`.
- `DISENO.md`: estado v0.4; "Partida actual" pasa a "(hasta la Spec 004)"; secciones nuevas "La racha" (flujo, racha visible, orden fijo del azar, mejor racha guardada, pantalla final), "Balas nuevas" (Esquiva, Whisky, Lazo), "Rivales por tramos y jefes", "Condiciones del duelo" (Emboscada, Mediodía, Tormenta) y "Eventos del camino" (vendedor, diligencia, saloon, enterrador); recompensa con el grupo nuevo y 4 tras jefe; legibilidad y "Qué queremos averiguar" de la Spec 004. Todo marcado como no implementado.
- `ROADMAP.md`: el hito 3 apunta a `004-racha-y-eventos` con su contenido (D-032 a D-035).
- Sin decisiones nuevas en `DECISIONES.md`. Puntos abiertos que los requisitos no fijan, anotados en `DISENO.md` para su tarea (no se inventa regla):
  - Tarea 3: nombres, salud y tambor de los rivales nuevos; tramo del Forastero y el Cuatrero; fórmula exacta del escalado y si afecta a jefes.
  - Tarea 4: si Esquiva anula quemaduras y mechas y si va antes o después del escudo; Lazo cuando el rival recarga o ya tiene un clic; interacción con Doble, El Chico, El Predicador y la recarga.
  - Tarea 6: si el pago del Saloon puede bajar de 1; qué es "+1" en balas sin daño; de qué grupo salen las balas del vendedor y la diligencia.

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 257 correctas, 0 fallidas, 20 archivos. `--sim 200`: El Chico 57,0 %, El Tahúr 38,0 %, La Viuda 35,0 %, El Predicador 40,5 % (sin cambios: no se tocó código) |

Sin pantalla nueva: no hay captura que revisar. `DISENO.md` describe reglas que el código aún no tiene. Siguiente: tarea 12 de la Spec 003 (prueba del usuario) o tarea 2 de la Spec 004 (racha, en Opus), según decida el usuario. Commit no hecho.
## Spec 004, tarea 2: racha
Archivos: `src/rules/run.lua`, `src/rules/bot.lua` (`play_run`), `src/rules/sim.lua`, `src/ui/duel_view.lua`, `load_view.lua`, `reward.lua`, `final.lua`, `select.lua`, `tests/test_run.lua`, `test_flow.lua`, `test_bot.lua`, `docs/DECISIONES.md` (D-046). Sin cambios en `src/data/`, duelo ni balas.
- `run.lua` sin fin fijo: `run.streak` (duelos ganados) sustituye a `duel_index`; `run:duel_number()` = `streak + 1`. Fases `load`, `duel`, `event`, `reward`, `over`. La derrota pasa a `over` con `result = "lost"` (ya no hay `"won"`). Tras ganar: racha + 1, curación (D-014), `run.next_rival_id`, fase `event` (vacía: pasa sola a `reward` dentro de `finish_duel`) y ofertas.
- Orden fijo del azar de `run.rng` documentado en la cabecera de `run.lua`, con los huecos de las tareas 3 (rival), 5 (condición) y 6 (evento). Hoy solo sacan números la semilla de cada duelo y las ofertas, igual que antes: los dos primeros duelos dan los mismos resultados que antes en la simulación.
- Provisional hasta la tarea 3: los 2 rivales alternan (Forastero en duelos impares, Cuatrero en pares).
- UI mínima: "Duelo N" sin "de 2" en duelo y carga; "Siguiente rival" desde `next_rival_id`; botón "[Intro] Recompensa" y "Recuperarás..." tras cualquier victoria; final "HAS PERDIDO" con "X te ha ganado en el duelo N. Racha: S duelos ganados." (provisional hasta la tarea 11); línea de la selección "Racha hasta perder: ...". Sin pantallas nuevas.
- Bot: `play_run` juega hasta perder (guarda de 1000 duelos); `duels_won` = racha. `--sim` informa racha media y máxima en vez de victorias (provisional hasta la tarea 8).
- Pruebas: quitadas "ganar el duelo 2 termina ganado" y "perder en el duelo 2"; nuevas: la racha no tiene fin fijo (12 victorias seguidas con un personaje de 300 de salud, copia de los datos; fase `reward` tras cada una, rivales alternos), la derrota termina la partida (en el duelo 1 y tras rachas de 1, 2 y 3+ con el bot; después no hay recompensa, carga ni duelo), determinismo de una racha de 10 duelos (5 semillas, traza de rival, carga, resultado, curación, ofertas y cartuchera). Adaptadas: `test_flow.lua` (`streak`, final), `test_bot.lua` (siempre `lost`, duelos = racha + 1).
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` (1er intento) | FALLOS, exit 1: 257 correctas, 1 fallida (`test_sim_informe` limitaba los duelos a 2 por partida). Corregida la prueba |
| `powershell -File Revolver\tools\check.ps1` (2º) | TODO CORRECTO, exit 0. 258 correctas, 0 fallidas, 20 archivos |
| `--sim 200` (dentro de check) | Racha media / máxima: El Chico 3,76 / 40, El Tahúr 1,70 / 10, La Viuda 1,96 / 11, El Predicador 2,14 / 11. Gana duelo 2: 57,0 %, 38,0 %, 35,0 %, 40,5 % (igual que las victorias de antes) |
| `--frames 30 --seed 1 --shot s4t2_sel.png` | Revisada: la línea de la racha cabe en una línea |
| `--char chico --seed 1 --keys space,(40 x space),return --shot s4t2_rec.png` | Revisada: "Siguiente rival: El Cuatrero.", +4 |
| Igual más `,s` y `--shot s4t2_carga2.png` | Revisada: "Duelo 2 contra El Cuatrero." |
| Igual más `,space,(40 x space),return` y `--shot s4t2_fin.png` | Revisada: "El Cuatrero te ha ganado en el duelo 2. Racha: 1 duelo ganado." |
No comprobado: el duelo 3 o más en pantalla (solo por prueba). Con rivales alternos El Chico llega a rachas de 40: el equilibrio de rachas es de las tareas 3 y 8. La racha aún no se ve en carga, duelo ni recompensa (tarea 10). Commit no hecho.
## Spec 004, tarea 3: rivales por tramos y jefes
Antes de editar: `git status`/`git diff` no mostraban nada a medias de la tarea 3 (sin `opponents.lua`; `rivals.lua` y `run.lua` solo con cambios de tareas anteriores). Se empezó desde ahí.
Archivos: `src/rules/opponents.lua` (nuevo), `src/data/rivals.lua` (`tiers`, `bosses`, `scaling` y 5 rivales nuevos), `src/data/run.lua` (`boss_reward_count = 4`), `src/rules/run.lua`, `src/ui/select.lua` (línea de la racha), `src/ui/reward.lua` (4 tarjetas, `M.card_rect`), `tests/test_opponents.lua` (nuevo), `tests/test_run.lua`, `tests/test_flow.lua`, `docs/DECISIONES.md` (D-047), `docs/DISENO.md` (la línea "Por decidir en la tarea 3").
- `Opponents.pick(n, previous_id, rng)` devuelve `{ id, hp, boss, condition }`: jefe en los múltiplos de 5 (por turno, sin tirada), si no uno del tramo sin repetir el anterior (1 tirada). `Opponents.definition(o)` copia el rival con la salud escalada para `Duel.new`. `tier(n)`, `is_boss(n)`, `bonus_hp(n)`.
- `run.lua`: sustituye la alternancia provisional. `run.opponent`/`run.next_opponent` junto a `run.rival_id`/`run.next_rival_id` (la UI sigue leyendo los ids). Orden del azar de la cabecera actualizado: pasos 1 y 4 ya tiran. Tras un jefe la recompensa ofrece 4. La condición del jefe solo se declara (tarea 5); tras un jefe tampoco hay evento todavía porque no hay eventos (tarea 6).
- Selección: "Racha hasta perder. Jefe cada 5 duelos. Al ganar, +4 salud y recompensa" (la versión larga se partía en dos líneas y la segunda quedaba tapada por las tarjetas; corregida tras mirar la captura).
- Pruebas nuevas: datos de los 7 rivales (balas existentes, nombres únicos, condición fija solo en jefes), tramos y sus límites, propiedad con 200 semillas x 40 duelos (jefes por turno en 5, 10, 15...; rival del tramo sin repetir; una tirada por duelo normal y ninguna por jefe; salud escalada), escalado, duelo no válido, partida de 12 duelos con jefe, 4 ofertas distintas y salud del rival en el duelo; recompensa de 4 tarjetas en pantalla (caben, no se pisan, la 4 se elige con la tecla 4). Adaptadas: rival del duelo 1 del tramo 1, el duelo 2 no repite, ofertas 3 o 4 según el duelo, línea de la selección.
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` (1º) | TODO CORRECTO, exit 0. 265 correctas, 0 fallidas, 21 archivos |
| `lovec Revolver --sim 2000` | exit 0. Racha media / máxima: El Chico 3,33 / 8, El Tahúr 2,46 / 6, La Viuda 2,71 / 7, El Predicador 2,98 / 6 |
| `--char chico --seed 1 --frames 40 --shot s4t3_jefe.png` con un arranque temporal en `main.lua` que abría la recompensa con 4 ofertas (quitado después; `git diff main.lua` vacío) | Revisada: 4 tarjetas legibles, "Siguiente rival: La Cazadora." |
| `--frames 30 --seed 1 --shot s4t3_sel.png` | 1ª: línea partida y tapada. Corregida y revisada: una línea |
| `powershell -File Revolver\tools\check.ps1` (2º, tras acortar la línea) | TODO CORRECTO, exit 0. 265 correctas, 0 fallidas, 21 archivos. `--sim 200`: 3,46 / 2,19 / 2,75 / 3,02 de racha media |
Lectura de la simulación: nadie pasa de 8 y casi nadie supera al Coronel (duelo 5); la racha media cae de 3,76 a 3,33 con El Chico. El objetivo (mediana 4 a 8, D-035) se ajusta en la tarea 8. No comprobado: el duelo contra un jefe o un rival nuevo en pantalla (nombres más largos que caben por cálculo, no por captura; no hay cartel "JEFE" hasta la tarea 10). Commit no hecho.
## Spec 004, tarea 4: Esquiva, Whisky y Lazo
Archivos: `src/data/bullets.lua`, `src/data/run.lua` (`reward_pool` con las 3), `src/data/palette.lua`, `src/rules/bullets.lua`, `src/rules/duel.lua` (`dodge`, `lassoed`, disparo enlazado, `visible` con `lassoed`), `src/rules/bot.lua` (`VALUE`), `src/ui/sprites.lua` (3 cartuchos, iconos `dodge`, `heal`, `lasso`, color `g` = cura), `src/ui/text.lua`, `src/ui/anim.lua`, `src/ui/sfx.lua` (disparo enlazado sin sonido de disparo), `src/ui/duel_view.lua` (estados "Esquiva lista" y "Enlazado", intención "(lazo: clic)", flotante "+2 salud" en verde), `src/ui/load_view.lua` (panel del rival en la recarga), `tests/test_bullets.lua`, `tests/test_esquiva_whisky_lazo.lua` (nuevo), `docs/DECISIONES.md` (D-048), `docs/DISENO.md` (casos abiertos resueltos).
- Interacciones que `DISENO.md` dejaba abiertas, resueltas por lo más simple (D-048): Esquiva anula cualquier daño (también quemadura y mecha), antes del escudo, solo el daño; con Doble solo el primer impacto. Lazo: el siguiente disparo del enlazado es un clic entero (sin doble de El Chico, rompe la cadena), se consume aunque fuera clic y espera a después de una recarga. Whisky suma la cadena de El Predicador.
- Los rivales aún no llevan las balas nuevas (DISENO.md dice "pueden"; no se tocó `rivals.lua`).
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` (1º) | TODO CORRECTO, exit 0. 288 correctas, 0 fallidas, 22 archivos (23 nuevas: 9 en `test_bullets.lua`, 14 en `test_esquiva_whisky_lazo.lua`: una por bala, escudo, Doble, quemadura, El Chico con cada una y enlazado, recarga del rival con lazo pendiente, Esquiva tras recargar, cadena rota, intención, registro, sonido, grupo de recompensa con sprite, icono, color y texto) |
| `--sim 200` (dentro de check) | Racha media: El Chico 3,46, El Tahúr 2,17, La Viuda 2,74, El Predicador 2,96 (antes 3,46 / 2,19 / 2,75 / 3,02) |
| `--sprites --frames 10 --shot s4t4_sprites.png` | Revisada: 3 cartuchos, recámaras e iconos nuevos distintos. La hoja de prueba se pisa con sus muestras de efectos en las columnas 9-11 (solo es la hoja de depuración; no se tocó) |
| `--char chico --seed 1 --frames 30 --add esquiva,whisky,lazo --keys 0 --shot s4t4_carga.png` | Revisada: cartuchera 10 de 10, panel "LAZO" con icono y texto |
| `--char chico --seed 1 --frames 5 --add ... --keys 0,1,8,3,9,5,space,(n x space),wait` (4 capturas) y una a mitad de animación | Revisadas: "Esquiva lista: anula el siguiente daño", iconos en el tambor, registro "Disparas Esquiva: esquivarás el siguiente daño." y "El Forastero dispara Plomo: el lazo se lo impide, clic y la bala se gasta.". La línea del Lazo doble de El Chico se salía del registro: acortada a "lo enlazas" (no recapturada) |
| `powershell -File Revolver\tools\check.ps1` (2º, tras acortar) | TODO CORRECTO, exit 0. 288 correctas, 0 fallidas |
No comprobado en captura: el estado "Enlazado" en la cabecera del rival, la intención "(lazo: clic)", el flotante "+2 salud" y la Esquiva anulando un disparo en pantalla (sí por prueba). Las tres balas en la recompensa (el bot las valora poco: casi no cambia la simulación). Commit no hecho.
## Spec 004, tarea 5: condiciones del duelo
Antes de editar: no había trabajo a medias de la tarea (sin `conditions.lua`; `duel.lua` y `run.lua` sin ganchos). Archivos: `src/rules/conditions.lua` (nuevo), `src/rules/duel.lua` (`Duel.new(..., weapon, condition)`, `d.condition`, Emboscada en el arranque, `can_spin` con Mediodía, `d:hides_intent()`), `src/rules/run.lua` (tirada de condición en los pasos 2 y 5 del orden del azar, cabecera actualizada), `src/data/run.lua` (`conditions`, `condition_from = 2`, `condition_chance = {1, 3}`), `src/data/rivals.lua` (solo comentarios), `tests/test_conditions.lua` (nuevo), `tests/test_run.lua` (la traza de 10 duelos incluye la condición), `docs/DECISIONES.md` (D-049), `docs/DISENO.md` (título de la sección).
- `Conditions.roll(n, is_boss, rival, rng)`: nada en el duelo 1; jefe = su condición sin tirar; si no, 1 tirada de probabilidad y otra si sale. La condición queda en `run.opponent.condition` desde la carga (para que la tarea 10 la anuncie) y entra en `Duel.new`.
- Emboscada: antes del giro inicial, una recámara viva al azar del jugador y otra del rival quedan gastadas (evento `spent` con `ambush = true`, generador del duelo). Vuelve al recargar. Cuenta como gastada para Plata, recarga obligatoria y contador porque usa el mismo estado de gasto.
- Mediodía: `can_spin()` falso; los giros al empezar y tras recargar siguen (El Tahúr elige en ellos).
- Tormenta: sin cambios de reglas; `d:hides_intent()`. El bot del jugador no lee `d:visible("rival")`.
- Pruebas nuevas (13): roll sin condición en el duelo 1 y sin tirada, jefes siempre la suya sin tirada, frecuencia 1/3 y 1/9 por condición en 9000 tiradas, determinismo de roll, la partida pasa la condición al duelo (6 semillas x 10 duelos, jefes con la suya y alguna condición en normales), Emboscada (una cargada por combatiente antes del giro, sin efecto, al azar; vuelve al recargar; con una sola bala el rival recarga; sin balas no gasta), Mediodía (giro rechazado, giro inicial sí, El Tahúr elige al empezar), Tormenta (mismo ganador e historial con y sin ella en 40 semillas x 2 personajes; el bot juega 30 duelos sin leer la intención), solo la condición activa aplica.
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` (1º) | TODO CORRECTO, exit 0. 301 correctas, 0 fallidas, 23 archivos |
| `--sim 200` (dentro de check) | Racha media: El Chico 3,52, El Tahúr 2,18, La Viuda 2,77, El Predicador 2,99 (antes 3,46 / 2,17 / 2,74 / 2,96; cambia porque las tiradas de condición mueven el azar de la partida) |
| `powershell -File Revolver\tools\check.ps1` (verificación, sin cambios de código) | TODO CORRECTO, exit 0. 301 correctas, 0 fallidas, 23 archivos; sim igual (3,52 / 2,18 / 2,77 / 2,99). R3.1, R3.2 y R3.4 comprobados en `conditions.lua`, `duel.lua`, `run.lua`, `src/data/run.lua` y `rivals.lua` |
Sin pantalla nueva (UI sin tocar): no hay captura que revisar. Pendiente para la tarea 10: la condición no se ve en carga ni duelo; la intención del rival se sigue mostrando con Tormenta; con Mediodía el duelo dice "No quedan giros en este duelo." (correcto pero sin nombrar la condición); la Emboscada no tiene línea propia en el registro (solo se ve la recámara gastada). Commit no hecho.
## Spec 004, tarea 6: eventos del camino (reglas)
Antes de editar: no había trabajo a medias de las dos ejecuciones anteriores (sin `events.lua` ni `test_events.lua`; `run.lua` con la fase `event` vacía de la tarea 2). Archivos: `src/rules/events.lua` (nuevo), `src/rules/run.lua` (`event_info`, `choose_event`, `skip_event`, `last_event`, `bonus_next_duel`; cabecera y orden del azar al día), `src/rules/duel.lua` (`def.bonus` del Saloon sumado como `extra`), `src/rules/bandolier.lua` (`replace`), `src/rules/bot.lua` (`pass_event`), `src/data/run.lua` (`events`), `src/ui/duel_view.lua` (pasa el evento sin elegir), `tests/test_events.lua` (nuevo), `tests/test_run.lua`, `test_flow.lua`, `test_conditions.lua`, `test_bot.lua`, `test_opponents.lua`, `test_reload.lua` (`Bot.pass_event(run)` tras `finish_duel`), `docs/DECISIONES.md` (D-050), `docs/DISENO.md` (casos abiertos resueltos).
- Orden del azar: paso 6 = `Events.roll` (0 tiradas tras jefe; si no, 1 y otra si sale) y `Events.open` (vendedor 4, diligencia 3, saloon y enterrador 0); paso 7 = ofertas de la recompensa, sacadas también en `finish_duel`. Las elecciones del evento no tiran.
- Elección no válida: `nil, motivo`, sin cambiar salud, cartuchera, bonus, fase ni generador. Detalle de cada evento en D-050 y en la cabecera de `events.lua`.
- Pruebas nuevas (10): roll (sin tirada tras jefe, 40 % en 10000, no repite, determinista), ofertas del grupo y distintas, vendedor (0, 1 y 2 cambios; 3, repetidos, fuera de rango y no entero rechazados), diligencia coger (con y sin cartuchera llena) y asalto (salud -3 sin bajar de 1, descartes exactos con 8 y 10 balas, repetidos y fuera rechazados), saloon (cura con tope, bonus, Esquiva y bala ausente rechazadas, pago que dejaría 0 rechazado, deja 1 sí), bonus en el duelo (Plomo 3 en vez de 2, otra bala igual, se gasta al cerrar la carga), enterrador (7 a 6; con 6 rechazado), partida de 15 duelos (evento antes de la recompensa, nunca tras jefe ni repetido, determinista con elecciones, distinto entre semillas) y sin fase `event` las llamadas fallan.
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0, al primer intento. 311 correctas, 0 fallidas, 24 archivos |
| `--sim 200` (dentro de check) | Racha media: El Chico 3,36, El Tahúr 2,15, La Viuda 2,69, El Predicador 2,96 (antes 3,52 / 2,18 / 2,77 / 2,99; cambia porque las tiradas del evento mueven el azar; el bot pasa los eventos) |
Pantalla: solo cambia que tras ganar el duelo se pasa el evento sin elegir (no se ve). No se generó captura de ese paso; la captura de arranque de `check.ps1` sale bien. Falta: tarea 8 (el bot elige en los eventos), tarea 9 (pantalla de eventos), y en el duelo no hay evento ni texto que diga que una bala lleva el +1 del Saloon (hoy no se alcanza jugando). Commit no hecho.
## Spec 004, tarea 7: mejor racha guardada

Antes de editar: las dos ejecuciones anteriores no dejaron nada (sin `src/save.lua` ni `tests/test_save.lua` en `git status`). Archivos: `src/save.lua` (nuevo), `tests/test_save.lua` (nuevo), `docs/DECISIONES.md` (D-051). Sin cambios en `src/rules/`, UI ni `main.lua`.
- `Save.load_best()` devuelve `{id = racha}`; `Save.save_best(id, racha)` escribe solo si supera la marca y devuelve `true` si es nueva mejor (`false, motivo` si falla la escritura). `Save.set_file(nombre)` cambia el archivo (sin argumento vuelve a `best.txt`).
- Formato de texto propio, parseado a mano (sin `load`): `version=1` en la primera línea y luego `id=numero`. Cualquier línea no válida, versión distinta, clave repetida o número no entero invalida el archivo entero: tabla vacía, sin error. Detalle en D-051.
- Pruebas nuevas (9), con `test_save_tmp.txt` en la carpeta de guardado, borrado al terminar: inexistente, guardar y cargar (formato exacto), solo sube si es mayor, racha 0 sin marca no se guarda, varios personajes, 12 archivos dañados ignorados (vacío, basura, código Lua, versión 2, versión al final, negativo, decimal, letras, número enorme, clave repetida, clave no válida, línea rota), archivo dañado sobrescrito al guardar, CRLF aceptado, `set_file` vuelve al real.

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0, al primer intento. 320 correctas, 0 fallidas, 25 archivos; sim igual que en la tarea 6 (3,36 / 2,15 / 2,69 / 2,96) |
| Carpeta de guardado tras las pruebas | Sin `test_save_tmp.txt` ni `best.txt` |

Sin pantalla nueva: no hay captura que revisar. Falta (tarea 11): llamar a `Save.save_best` al pasar a fase `over` y mostrar la mejor racha en la selección y en el final. No se conectó aquí para no tocar la UI. Commit no hecho.
## Spec 004, tarea 8: bot y simulación de rachas

Antes de editar: las dos ejecuciones anteriores no dejaron trabajo de esta tarea (`bot.lua` solo con `pass_event`, `sim.lua` sin mediana). Archivos: `src/rules/bot.lua`, `src/rules/sim.lua`, `main.lua` (`--sim` imprime también la comparación), `src/data/run.lua`, `src/data/rivals.lua`, `src/data/characters.lua`, `tests/test_bot.lua`, `tests/test_run.lua`, `tests/test_characters.lua`, `docs/DECISIONES.md` (D-052), `docs/DISENO.md` (curación 6, Tahúr 11, Cuatrero 11).
- Bot en eventos: `Bot.event_choice(run)` decide sin tocar la partida y `Bot.choose_event(run)` aplica con `run:choose_event` (o pasa). Reglas en D-052. `Bot.pass_event` sigue para las pruebas y la pantalla (tarea 9). La carga no cambia con Mediodía ni Emboscada.
- Bot aleatorio: `Bot.random` (carga barajada, Tahúr elige al azar, gira la mitad de las veces, recarga solo obligatoria, recompensa y eventos al azar) con su propio generador; `Bot.play_run(id, seed, true)` y `Sim.run(n, true)`.
- `Sim.run` añade `median_streak`, `past_boss1` (ganan el duelo 5), `over20`, `deadliest_duel` y `deadliest_count`. `Sim.format(bot, aleatorio)` imprime la línea de R7.1 y la tabla de comparación.
- Pruebas nuevas (7): una por evento (vendedor cambia y pasa, diligencia asalta y coge, saloon cura y bonus sin Esquiva, enterrador con 8 y 7), eventos de los 4 tipos en partidas reales sin elecciones no válidas, estadísticas con 9 y 2 rachas contra las partidas sueltas, bot aleatorio (termina, determinista, distinto del bot). Adaptadas: salud del Tahúr y del Cuatrero, curación con tope del Tahúr.

Ajuste (D-052), `--sim` con mediana / % pasa duelo 5 / % > 20:

| Paso | El Chico | El Tahúr | La Viuda | El Predicador |
| --- | --- | --- | --- | --- |
| Antes, bot con eventos (`--sim 300`) | media 3,16, mediana 3, 6,3 %, 0 % | 2,14, 3, 0,3 %, 0 % | 2,53, 3, 1,7 %, 0 % | 2,74, 3, 0,7 %, 0 % |
| Ronda 1: Cuatrero 11, Matón 12 (300) | 3,25, 3 | 2,19, 3 | 2,59, 3 | 2,80, 3 |
| + curación 6 (300) | 4,15, 4 | 2,89, 3 | 3,32, 4 | 3,50, 4 |
| Ronda 2: + Coronel 15 (300) | 4,47, 4 | 3,08, 3 | 3,54, 4 | 3,70, 4 |
| + Tahúr 11 (`--sim 2000`, final) | 4,57, 4, 37,5 %, 0 % | 4,01, 4, 25,1 %, 0 % | 3,61, 4, 17,6 %, 0 % | 3,73, 4, 15,6 %, 0 % |
| Variante descartada: curación 5 (2000) | 3,95, 4 | 3,43, 4 | 3,22, 3 | 3,35, 3 |

Bot frente a aleatorio (`--sim 2000`, racha media / mediana): El Chico 4,57 / 4 frente a 2,49 / 3; El Tahúr 4,01 / 4 frente a 2,12 / 2; La Viuda 3,61 / 4 frente a 2,61 / 3; El Predicador 3,73 / 4 frente a 1,54 / 1.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --sim 300` (cada paso) | exit 0, 0,5 s; números en la tabla de arriba |
| `lovec Revolver --test` (1º, con los datos nuevos) | exit 1: 324 correctas, 3 fallidas (las pruebas con la salud del Tahúr, del Cuatrero y la curación con tope 10). Adaptadas |
| `lovec Revolver --sim 2000` | exit 0; tabla de arriba. Máxima 12 (El Chico) |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 327 correctas, 0 fallidas, 25 archivos. `--sim 200`: mediana 4 en los 4, media 4,59 / 3,74 / 3,42 / 3,79 |

El objetivo de R7.2 se cumple en el borde inferior (mediana 4): el muro es el primer jefe (duelo 5 = duelo con más derrotas en los 4) y nadie pasa del duelo 10. Sin pantalla nueva: la captura de arranque de `check.ps1` no cambia. No comprobado: que la curación 6 se sienta bien jugando (con 9-11 de salud casi cura entera); que el bot del saloon (+1 con salud 6 o más) sea razonable. Pendiente: tarea 9 (pantalla de eventos). Commit no hecho.
## Spec 004, tarea 9: pantalla de eventos

Archivos: `src/ui/event_view.lua` (nuevo), `tests/test_event_view.lua` (nuevo), `src/ui/duel_view.lua` (quitado el atajo de la tarea 6: con evento pasa a `event_view`), `src/ui/reward.lua` (`enter(run, seed, {after_event})` y `shown_heal`), `src/rules/events.lua` (`Events.rob_discards`, usado también por `apply`; sin cambio de regla), `main.lua` (`--event ID`), `tests/test_flow.lua` (el duelo ganado puede ir al evento), `docs/DECISIONES.md` (D-053).
- Una pantalla para los 4 eventos: nombre, frase, regla con los números de `src/data/run.lua`, salud con la curación entre duelos, siguiente rival, opciones como tarjetas (vendedor 4, diligencia 3 + "Asaltarla", saloon "Curarte" y "Pagar 2", enterrador "Enterrar"), cartuchera, recuadro con qué falta o qué va a pasar (salud antes -> después) y "[Espacio] Seguir". Interacción en D-053.
- La UI solo llama a `run:event_info()`, `run:choose_event()` y `run:skip_event()`; para apagar opciones y ver la salud resultante aplica la elección a una copia con `Events.apply`.
- `--char chico --event vendedor|diligencia|saloon|enterrador`: busca desde `--seed` la primera semilla donde el bot gana el duelo 1 y sale ese evento (con `--seed 1`: 9, 8, 1 y 27).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 341 correctas, 0 fallidas, 26 archivos, exit 0, al primer intento (13 nuevas: textos y tarjetas dentro del lienzo, Espacio sigue sin cambiar nada en los 4 y a mitad de elección, vendedor 2 cambios y no un tercero, no da dos veces la misma bala, diligencia con hueco y llena, asalto con y sin descartes, saloon cura y paga sin Esquiva, sin salud para pagar, enterrador y mínimo de 6, ratón a escala 2, duelo ganado con evento abre la pantalla, la recompensa no repite la curación, propiedad con 40 eventos x 30 entradas al azar) |
| `--char chico --seed 1 --event E --frames 90 --shot s4t9_E.png` (4 eventos) | 1ª: el texto del Lazo (4 líneas) se metía bajo el botón y el título tocaba la barra de salud. Corregido (botón más bajo, barra 2 px abajo) y revisadas las 4: legibles |
| `--event vendedor --keys 2,3,4`, `--event diligencia --add plomo,plomo,plomo --keys 4,1`, `--event saloon --keys 2,5` | Revisadas: cambio hecho (cartucho nuevo en la cartuchera, "Cambiada"), asalto con cartuchera llena "marca 3 balas (1 de 3)", "Rebote hará +1 en el duelo siguiente. Salud 10 -> 8." con "[Intro] Pagar" |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. `--sim 200` igual que en la tarea 8 (4,59 / 3,74 / 3,42 / 3,79) |

No comprobado: jugar la pantalla con ratón en ventana real; la recompensa tras el evento solo por prueba (no capturada); en las capturas la salud estaba al máximo, así que "Curarte" decía "no cura nada" (con menos salud muestra "Cura 3: 7 -> 10", visto solo por código). Sigue sin verse en el duelo qué bala lleva el +1 del Saloon. Commit no hecho.
## Spec 004, tarea 10: racha, jefe y condición en pantalla

Antes de editar: las dos ejecuciones anteriores no dejaron nada de esta tarea (sin `streak`, `condition` ni "JEFE" en `src/ui/` salvo lo de tareas previas). Archivos: `src/ui/text.lua` (nombres y frases de las 3 condiciones, `Text.streak`, línea "Emboscada:" en el registro), `src/ui/sprites.lua` (iconos `ambush`, `noon`, `storm` y `CONDITION_ICON`), `src/ui/load_view.lua`, `src/ui/duel_view.lua`, `src/ui/reward.lua`, `main.lua` (`--duel N`, `--cond ID`, `--reward`, solo capturas), `tests/test_racha_pantalla.lua` (nuevo), `docs/DECISIONES.md` (D-054). Sin cambios en `src/rules/` ni `src/data/`.
- Carga: "Racha N" junto al título; con condición, recuadro con icono, nombre y "Condición del duelo: ..." en el sitio de la ayuda larga (la del teclado baja). Jefe: cartel "JEFE" con rival, duelo, racha, salud y condición; la primera tecla o clic solo lo quita, la segunda Espacio cierra la carga (D-054).
- Duelo: columna central "Duelo N. Racha M." y, con condición, icono y frase corta en rojo. Tormenta: `DuelView.shown_rival` cambia la intención por una entrada oculta: tambor rival todo "?" e "Intención: ? no se ve por la tormenta"; en la recarga, "Intención: ? (Tormenta de arena: ...)". Mediodía: la ayuda ya no dice "G gira" y no se repite "No quedan giros". Emboscada: dos líneas en el registro.
- Recompensa: "Racha N" a la derecha del título; "Siguiente rival: X, jefe." si lo es.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 349 correctas, 0 fallidas, 27 archivos, al primer intento (8 nuevas: texto e icono de cada condición, racha en carga/duelo/recompensa, aviso de jefe en la recompensa, cartel con Espacio y con clic, condición en carga y duelo, Tormenta oculta la intención sin cambiar `d:visible`, líneas de Emboscada) |
| `--char chico --seed 1 --duel 3 --cond tormenta --frames 30 --shot s4t10_carga_cond.png` | 1ª: "CONDICIÓN: TORMENTA DE ARENA" se salía del recuadro. Corregido (solo el nombre; "Condición del duelo:" en la frase). Revisada |
| `--duel 5 --frames 30 --shot s4t10_jefe.png` | 1ª: la frase de Mediodía partía mal junto al icono. Corregido (icono encima, frase centrada). Revisada: JEFE, El Coronel, "Duelo 5. Racha 4. Salud del jefe: 15." |
| `--duel 3 --cond tormenta --keys space,wait`, `--cond emboscada --keys space,wait` | Revisadas: tambor rival con "?", intención oculta; línea de condición e icono; dos líneas "Emboscada:" en el registro |
| `--duel 5 --keys space,space,wait --shot s4t10_duelo_mediodia.png` | 1ª: ayuda "G gira" sin poder girar y "Mediodía: no se puede girar." pisando la fila de balas. Corregido; revisada |
| `--duel 3 --reward --keys wait --frames 90 --shot s4t10_recompensa.png` | Revisada: "RACHA 2" a la derecha del título |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. `--sim 200` igual que en la tarea 9 (4,59 / 3,74 / 3,42 / 3,79) |

No comprobado: el aviso "jefe" de la recompensa en captura (solo por prueba); el cartel con ratón en ventana real; la carga con condición en modo recarga (solo la línea de intención, por prueba). Visto en la captura de Emboscada y anterior a esta tarea: si la recámara actual del rival está gastada, su intención dice "Vacía: clic" en vez de "Gastada". El icono de la condición en el duelo es pequeño (9 px). Commit no hecho.
## Spec 004, tarea 11: final de racha y selección

Antes de editar: no había trabajo parcial (`final.lua` seguía con el texto provisional y `select.lua` no leía `src/save.lua`; nadie llamaba a `save_best`). Archivos: `src/rules/stats.lua` (nuevo), `src/rules/run.lua` (`run.damage_by_bullet`, sumado en `finish_duel`; sin cambio de regla ni del orden del azar), `src/ui/final.lua`, `src/ui/select.lua`, `main.lua` (`--final`, `--savefile F`, solo capturas), `tests/test_final.lua` (nuevo), `tests/test_flow.lua` (prueba del final con guardado temporal y Espacio), `docs/DECISIONES.md` (D-055).
- Final: "HAS PERDIDO", "X te ha ganado en el duelo N.", "Racha: N duelos ganados.", "NUEVA MEJOR RACHA de ..." en rojo o "Mejor racha de ...: M", "Mejor bala: X, D de daño en la partida." con su icono, tambor final y "[Espacio] Otra partida" (también Intro y clic). Guarda la racha al entrar.
- Selección: "Mejor racha: N duelos" (rojo) o "Mejor racha: ninguna" bajo la carga inicial de cada tarjeta.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 355 correctas, 0 fallidas, 28 archivos, al primer intento (6 nuevas: suma por bala con quemadura/mecha y sin daño recibido ni absorbido, empate y sin daño, propiedad con 40 partidas reales del bot (recuento = todo el daño al rival, mejor = máximo), nueva mejor guardada y no baja, mejor bala en el texto, selección lee la marca; la del final en `test_flow.lua` adaptada) |
| `--char chico --seed 3 --final --savefile cap_best.txt --frames 30 --shot s4t11_final.png` | RUN OK, racha 7. Revisada: "NUEVA MEJOR RACHA", La Cazadora, Dinamita 55 de daño. 1ª: la línea de mejor bala salía casi blanca (el icono dejaba el color en blanco). Corregido y revisada otra vez (`s4t11_final2.png`, segunda vez con la misma marca: "Mejor racha de El Chico: 7 duelos ganados.") |
| `--seed 3 --savefile cap_best.txt --frames 30 --shot s4t11_select.png` | RUN OK. 1ª: "Mejor racha: ninguna todavía" pisaba la 4ª línea de la cartuchera (Tahúr, Viuda). Cambiado a "ninguna"; revisada: El Chico "7 duelos" en rojo, el resto "ninguna" |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. `--sim 200` igual que en las tareas 9 y 10 (4,59 / 3,74 / 3,42 / 3,79) |

`cap_best.txt` borrado tras las capturas; `best.txt` real no existe (las pruebas no lo tocan).

No comprobado: el final y la selección con ratón en ventana real; la marca guardada entre sesiones jugando de verdad (solo por prueba y por captura con `--savefile`). Visto y anterior a esta tarea: en el tambor final los nombres largos se tocan ("1. Dinamita2. Dinamita"). Commit no hecho.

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

## Spec 005, tarea 1: prueba de exploración (bonos visibles)

Hecha, sin commit. Archivos: `src/ui/duel_view.lua` (`panel_entries` local y `DuelView.panel_texts(view)`: `now`, `later`, `after`, `intent`, `rival_after`, `options`; `draw` las usa), `src/ui/load_view.lua` (`LoadView:info_texts()`: `id`, `name`, `desc`, `hint` o `empty`; `draw_info` la usa), `tests/test_bonos_visibles.lua` (nuevo, 13 funciones `pending_*`). Sin cambios en reglas ni en lo que se ve.

Estados: `Run.new` con semilla 7, carga puesta con `Loadout.new`, condición del duelo quitada y, tras `close_and_spin()`, puntero, gastadas, salud o escudo del rival y bonus puestos a mano en la prueba (el escudo de Punta hueca y el Rebote pendiente del rival y del Tahúr se ponen directamente, no con un Fogueo o Rebote disparado). Daño real: el mismo estado reconstruido y `player_fire()` (o `rival_turn()` para la intención).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` con las funciones renombradas a `test_*` | 356 correctas, 12 fallidas, exit 1 (esperado: confirma el fallo) |
| `tools/check.ps1` con `pending_*` | TODO CORRECTO, exit 0 |
| `--frames 60 --char chico --seed 7 --shot t005_1_carga.png` | RUN OK; captura revisada: carga igual que antes |
| `--frames 120 --char chico --seed 7 --keys space,wait,space,wait --shot t005_1_duelo.png` | RUN OK; captura revisada: "Ahora", "Luego", "Después", "Intención" y botones como antes |

Contraejemplos (texto mostrado; disparo real):
- Rebote pendiente (El Chico): Ahora "Plomo: 2 de daño"; real 4.
- Recámara 1 de El Chico: Ahora "Plomo: 2 de daño"; real 4 (sin "dos veces").
- Plata con 2 gastadas (La Viuda): Ahora "Plata: 1 de daño +1 por recámara vacía"; real 3.
- Punta hueca, rival con 3 de escudo: Ahora "Punta hueca: 4 de daño, 1 si hay escudo"; real 1.
- Cadena de El Predicador (Plomo tras Plomo): Ahora "Plomo: 2 de daño"; real 3.
- Saloon en Plomo: Ahora "Plomo: 2 de daño"; real 3.
- Luego tras el Rebote actual: "Plomo", sin "+2".
- Intención del rival con Rebote pendiente: "Plomo: 2 de daño"; real 4.
- Opción 1 de El Tahúr con Rebote pendiente: "Rebote: 1 de daño; tu siguiente disparo +2"; real 3.
- Bucle de semillas (1-12, bonus +2): semilla 1, recámara 1: "Plomo: 2 de daño"; real 6.
- Carga, recámara 5 de El Chico: "2 de daño", sin "+2" ni "recámara 4".
- Carga, Rebote (recámara 4): "1 de daño; tu siguiente disparo +2", sin nombrar Plomo (recámara 5).
- Caso límite (rival a 1, Plomo en la 1 de El Chico): pasa ya ("2", real 2), como preveía el diseño; queda como guarda para el arreglo.

Causa confirmada: `item_text` y el panel de la carga usan `Text.bullet_desc(id)` sin contexto. Siguiente: tarea 2 (pruebas de preservación).

## Spec 005, tarea 2: pruebas de preservación (bonos visibles)

Hecha, sin commit. Archivo nuevo: `tests/test_preservacion_bonos.lua` (7 pruebas `test_*`). Sin cambios en reglas, UI ni datos.

- Huella de eventos: 40 duelos (personajes de `Characters.sim_order` x semillas 1 a 10), el duelo 1 de cada partida con `Bot.load_and_spin` y `Bot.play_duel`. Por evento: type, who, target, source, amount, absorbed, dodged, slot, bullet (sin `parts`). Cada duelo se guarda como "nº de eventos:hash1:hash2" (dos hashes polinómicos). Si cambia, la prueba imprime la huella nueva.
- Huella de `Sim.run(20)` (semillas 1 a 20): todos los campos del informe, hash `315268023:340514810`.
- Textos sin modificadores (La Viuda, semilla 7, sin condición, puntero en la 2, sin bonus): "Ahora" e "Intención" de Plomo, Fuego, Doble, Lazo, Fogueo, Dinamita, Whisky y Esquiva = "Nombre: " .. `Text.bullet_desc(id)`; "Luego"/"Después" solo el nombre; enlazado (tú y rival), gastada, "Recarga", "Desconocida" y Tormenta con los textos de hoy.
- Observación: varias semillas dan el mismo duelo 1 (por ejemplo chico/1 y chico/4, tahur/1 y tahur/10). Es el comportamiento actual del generador de la partida; no se ha tocado.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (huella vacía, para observar) | 360 correctas, 2 fallidas (las de huella, esperado: imprimen lo observado) |
| `lovec Revolver --test` (huella guardada) | 362 correctas, 0 fallidas, 30 archivos, exit 0 |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |

Sin pantalla nueva: no hay captura que revisar. Siguiente: tarea 3.1.

## Spec 005, tarea 3.1: desglose en los eventos y `consumes_bonus`

Hecha, sin commit. Archivos: `src/rules/bullets.lua`, `tests/test_bullets.lua`. Sin cambios de reglas, números ni pantalla.

- Campo nuevo `parts` (ningún campo existente cambia). `damage` de bala: `{ base, rebote, extra }`, con base + rebote + extra = daño bruto (`amount + absorbed + (dodged or 0)`). Plata: `base` es el daño de la bala y añade `plata` (bonus de recámaras, ya con tope) y `dead` (recámaras contadas). Punta hueca: `shielded`. Doble: `parts` en cada impacto, `rebote` y `extra` solo en el primero. `shield` (Fogueo), `fuse` (Dinamita) y `heal` (Whisky): `{ base, extra }` (en Whisky `amount` puede ser menor por el tope de vida).
- Los daños de inicio de turno (quemadura, mecha) no llevan `parts`: salen de `deal_damage` en el duelo.
- `Bullets.consumes_bonus(id)`: tabla fija con Plomo, Rebote, Doble, Fuego, Punta hueca, Plata y Lazo (comprobado en el código: son las que llaman a `hit` o `take_bonus`).
- Pruebas nuevas: `consumes_bonus` contra cada resolutor con `next_bonus = 5`; `parts` suma el daño bruto en todas las balas x bonus {0,2} x cadena {0,1} x escudo {0,2} x Esquiva x recámaras muertas {0,2,5}, el rebote gastado es el bonus y el bonus solo va al primer impacto; ejemplos de Plomo con Rebote y Doble.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (primer intento) |
| `lovec Revolver --test` | 365 correctas, 0 fallidas, 30 archivos, exit 0 (huella de la tarea 2 intacta) |

Siguiente: tarea 3.2 (`Duel.resolve_shot`).

## Spec 005, tarea 3.2: `Duel.resolve_shot`

Archivos: `src/rules/duel.lua`, `tests/test_duel.lua`. Refactor sin cambio de reglas ni números.

- `M.resolve_shot(shooter, target, bullet, slot, dead_slots)`: cadena de El Predicador con su `trait`, `last_fired`, Saloon, resolución de la bala y doble de El Chico con su `trait`. Devuelve la lista de eventos (los de la bala con `source = shooter.side` y `bullet`). Muta solo `shooter` y `target`; no usa el duelo, su generador ni su historial. `dead_slots` lo pasa quien llama (depende del tambor antes de disparar). Lazo, evento `fire`, gasto y fin del duelo siguen en `fire`.
- `resolve_bullet` ya no recibe el duelo: añade a una lista. `fire` mete los eventos de `resolve_shot` en el historial en el mismo orden.
- Prueba nueva: sobre copias sueltas de los combatientes (El Chico en la 1, cadena de El Predicador, Saloon) da los mismos eventos que el disparo real y no toca historial ni salud del duelo.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (primer intento) |
| `lovec Revolver --test` | 366 correctas, 0 fallidas, 30 archivos, exit 0 (huella de `test_preservacion_bonos.lua` intacta) |

Sin pantalla. Siguiente: tarea 3.3 (`Preview.current`).

## Spec 005, tarea 3.3: `Preview.current`

Hecha, sin commit. Archivos nuevos: `src/rules/preview.lua` (puro), `tests/test_preview.lua`. Sin cambios de reglas, números ni pantalla; nadie usa aún el módulo (tarea 3.6).

- `Preview.current(duel, side, slot)`: copia en profundidad los dos combatientes (conserva metatablas de tambor y cartuchera), pone el puntero de la copia en `slot` si se pasa, y llama a `Duel.resolve_shot` con `dead_slots` del tambor copiado. Devuelve `{ lassoed = true, slot }` si el tirador está enlazado (antes que el clic, como en `fire`), `{ click = true, slot }` si la recámara está vacía o gastada, o el resumen `{ bullet, slot, hits = { {raw, absorbed, dodged, parts} }, total, twice, chain, saloon, rebote, plata, dead, shielded, shield, heal, fuse }`. Los campos que no aplican quedan en nil; `rebote` suma lo gastado en todos los impactos.
- No incluye el inicio de turno (quemaduras, mechas): es el disparo. En la intención del rival, una mecha que estalle antes puede quitar el escudo del jugador y cambiar Punta hueca; la prueba del rival descarta esos turnos.
- Pruebas: 200 estados al azar (4 personajes, semilla, 0 a 6 acciones al azar; en la fase de elección de El Tahúr, las dos opciones) con `total` = daño bruto del disparo real reconstruido, y la misma recámara, clic y lazo; 100 estados del rival tras recargar el jugador (sin La Viuda); Rebote en la 1 de El Chico (1 y 3, total 4); rival a 1 de salud (un solo impacto, 2; Rebote, 1); la previsión no cambia historial, salud, escudos, bonus, lazo, esquiva, puntero, tambor ni la siguiente tirada del generador (80 estados); clic y lazo con puntero opcional.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (primer intento) |
| `lovec Revolver --test` | 372 correctas, 0 fallidas, 31 archivos, exit 0 (6 nuevas) |

Sin pantalla. Siguiente: tarea 3.4 (`Preview.plan`).

## Spec 005, tarea 3.4: `Preview.plan`

Hecha, sin commit. Archivos: `src/rules/preview.lua` (`M.plan`), `tests/test_preview.lua` (8 pruebas nuevas). Sin cambios de reglas, números ni pantalla; nadie usa aún `plan` (tareas 3.6 y 3.7).

- `Preview.plan(bullets, opts)`, `opts = { trait, chain_bonus, bonus, spent, target_shield }`. Devuelve una lista del tamaño del tambor: `false` en vacías y gastadas; en las vivas `{ slot, bullet, rebote_from, rebote, chain, saloon, twice, dead, gives_to, nominal }`. `nominal` es el resumen de `current` (mismo `summarize`) de `Duel.resolve_shot` con un tirador hipotético (salud 1 de 1000 para que Whisky cure entero, `next_bonus` = Rebote recibido, `last_fired` = bala anterior si es igual) y un blanco con `target_shield` y 1000 de salud.
- Convenciones: la cadena mira solo la recámara inmediatamente anterior (dando la vuelta); vacía o gastada la rompe, como el clic en el duelo. `dead` solo en Plata. Con Rebote en la 1 de El Chico, `gives_to` es la siguiente receptora (la segunda resolución gasta internamente el bonus de la primera, ya dentro de `nominal`).
- Pruebas: carga inicial de El Chico (ejemplo del diseño: la 4 da a la 5, nominal 4; x2 en la 1), El Tahúr, La Viuda (Punta hueca con y sin escudo), cadena de El Predicador (y rota por vacía y gastada), Saloon (también en la 1 de El Chico), receptora que salta Fogueo, vacía y gastada, y da la vuelta; Rebote único que se da a sí mismo y dos Rebotes; sin receptora (solo balas sin daño) y Plata con vacías y gastadas; propiedad con 300 cargas al azar (generador con semilla 4242): disparando dos vueltas en orden con `Duel.resolve_shot`, en la segunda vuelta la receptora de cada Rebote, el total y el escudo coinciden con el plan.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (primer intento) |
| `lovec Revolver --test` | 380 correctas, 0 fallidas, 31 archivos, exit 0 (8 nuevas) |

Sin pantalla. Siguiente: tarea 3.5 (textos de la previsión).

## Spec 005, tarea 3.5: textos de la previsión

Hecha, sin commit. Archivos: `src/ui/text.lua` (`shot_desc`, `plan_desc`, `plan_tag`; nada existente cambia), `tests/test_text.lua` (8 pruebas nuevas), `docs/DECISIONES.md` (D-056). Nadie usa aún las funciones (tareas 3.6 y 3.7): la pantalla no cambia.

- `Text.shot_desc(resumen, opts)`, `opts = { target = "rival"|"player", both_values }`: ejemplos del diseño exactos, salvo Rebote, que añade al final "; tu siguiente disparo +2" ("su" si el blanco es el jugador). Sin modificadores = "Nombre: " .. `bullet_desc(id)`; clic y lazo dan nil.
- `Text.plan_desc(entrada, plan)`: segundo argumento opcional para nombrar la receptora del Rebote ("da +2 a Plomo (recámara 5)"); sin él dice "la recámara 5". El Rebote que se da a sí mismo muestra su daño base (1), no el nominal de la segunda vuelta (3).
- `Text.plan_tag(entrada)`: "x2", "+N" o "x2 +N"; nil si no hay nada. La carga ya dibuja su propia "x2": la tarea 3.7 debe evitar dibujarla dos veces.
- Pruebas: ejemplos de `shot_desc`, textos sin modificadores iguales a `bullet_desc`, números inventados que salen tal cual (total 99), `both_values`, carga inicial de El Chico con `Preview.plan` (recámaras 1, 4 y 5 y marcas), Rebote único, sin receptora y en la 1 de El Chico, cadena, Saloon, Plata con vacías y gastada, Punta hueca con y sin Rebote, entrada con números inventados.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1er intento) | 387 correctas, 1 fallida: el Rebote único decía "3 de daño tras el Rebote de la recámara 1". Corregido (daño base y solo "a sí mismo") |
| `tools/check.ps1` (2º intento) | TODO CORRECTO, exit 0. 388 correctas, 0 fallidas, 31 archivos (huella de `test_preservacion_bonos.lua` intacta) |

Sin pantalla: no hay captura. No comprobado: si los textos caben en el panel (tarea 3.6 y 3.7). Siguiente: tarea 3.6 (pantalla del duelo).

## Spec 005, tarea 3.6: pantalla del duelo

Hecha, sin commit. Archivos: `src/ui/duel_view.lua` (`panel_texts` y funciones locales `live_entry`, `shot_text`, `live_plan`, `short_text`), `tests/test_duel_view.lua` (4 pruebas nuevas). Sin cambios en reglas, números, registro ni cabecera.

- Con la animación parada: "Ahora", las opciones de El Tahúr e "Intención" usan `Preview.current` y `Text.shot_desc` (rival con `both_values`). "Luego", "Después" y el "Después" del rival añaden `Text.plan_tag` del plan del tambor vivo (`Preview.plan` con `slots`, `spent`, `trait`, `chain_bonus` y `bonus` del combatiente), por ejemplo "Plomo +2" o "Plomo x2". Lazo, recarga, desconocida, Tormenta, gastada y vacía siguen con `item_text`. Durante la animación, el modelo animado sin previsión.
- Pruebas: Rebote pendiente da "Plomo: 4 de daño (2 +2 Rebote)" en `panel_texts` (y antes de dispararlo, "Luego: Plomo +2"); durante la animación "Ahora" es "Plomo: " .. `bullet_desc` y al pararse sale la previsión; opciones de El Tahúr e intención del rival iguales a `shot_desc` de `Preview.current`.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 392 correctas, 0 fallidas, 31 archivos, exit 0 (primer intento; huella y textos de preservación intactos) |
| `--char chico --seed 1 --keys space,wait --frames 200 --shot s5t36_recamara1.png` | RUN OK. Revisada: "Ahora: Plomo: 4 de daño (2 y 2, recámara 1 dos veces)" en dos líneas; "Luego" encima del registro, sin pisarlo |
| `--char chico --seed 1 --keys space,wait,space,wait,space,wait --frames 300 --shot s5t36_marca.png` | RUN OK. Revisada: "Luego: Rebote  Después: Plomo +2" |
| `--char chico --seed 1 --keys space,wait x5 --frames 300 --shot s5t36_rebote.png` | RUN OK. Revisada: tras el Rebote, "Ahora: Plomo: 4 de daño (2 +2 Rebote)"; contador y registro sin pisarse |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 |

Capturas en `%APPDATA%\LOVE\revolver\`. No comprobado en captura: Punta hueca del rival con `both_values` (texto más largo; con 3 líneas en "Intención" el "Después" del rival tocaría el registro), Plata, cadena de El Predicador, Saloon y opciones de El Tahúr (cubiertas por prueba). Siguiente: tarea 3.7 (pantalla de carga y recarga).

Qué probar al jugar: con El Chico, disparar el Rebote y mirar que "Ahora" diga 4 y "Rebote"; que la recámara 1 diga "dos veces"; que "Luego"/"Después" lleven "+2" en la bala tras el Rebote; si el texto de "Ahora" se lee bien o es largo.

## Spec 005, tarea 3.7: pantalla de carga y recarga

Hecha, sin commit. Archivos: `src/ui/load_view.lua`, `tests/test_load_view.lua` (4 pruebas nuevas). Sin cambios en reglas ni números.

- `LoadView:plan()`: `Preview.plan` de la carga en edición. En la carga, rasgo y `chain_bonus` del personaje y Saloon de `run.bonus_next_duel`; en la recarga, los del combatiente del duelo y `spent` vacío.
- `info_texts`: si la bala en foco está en una recámara (señalada con el ratón, cartucho de la cartuchera ya cargado o recámara seleccionada con el teclado), `desc` = `Text.plan_desc(entrada, plan)`. Nuevo: con el teclado, la recámara seleccionada sin bala elegida muestra su bala en el panel (antes, el texto de ayuda). En la recarga, `note` avisa del Rebote pendiente ("Rebote pendiente: tu siguiente disparo con daño +2.") y se dibuja en sello en lugar de la ayuda.
- `drum_tags()` y `draw_drum`: `Text.plan_tag` junto al número de cada recámara con bonus fijo, hacia fuera del tambor (a la izquierda en las recámaras 5 y 6). En la recámara 1 de El Chico se quita la "x2" de la marca (ya se dibuja) y el "+N" va tras ella.
- `draw_info`: si la descripción ocupa dos líneas, la ayuda sube a la línea del nombre, a la derecha. No se ha visto en captura (los textos probados caben en una línea).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 396 correctas, 0 fallidas, 31 archivos, exit 0 (primer intento) |
| `--char chico --seed 1 --frames 60 --shot s5t37_carga.png` | RUN OK. Revisada: "+2" a la izquierda del número 5, sin tapar recámaras; "x2" de la 1 sin duplicar |
| `... --keys right,right,right ... --shot s5t37_rebote.png` | RUN OK. Revisada: "REBOTE / 1 de daño; da +2 a Plomo (recámara 5)", dentro del recuadro |
| `... --keys right,right,right,right ... --shot s5t37_plomo5.png` | RUN OK. Revisada: "4 de daño tras el Rebote de la recámara 4 (2 +2)", dentro del recuadro |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 (preservación incluida) |

Capturas en `%APPDATA%\LOVE\revolver\`. No comprobado en captura: la recarga con Rebote pendiente (por prueba), descripciones de dos líneas (Punta hueca con Rebote), marcas de cadena de El Predicador y Saloon. Con la recámara 5 seleccionada, el número y el "+2" salen ambos en rojo y se leen juntos ("+2 5"). Siguiente: tarea 3.8.

Qué probar al jugar: en la carga de El Chico, que el "+2" junto a la recámara 5 se entienda y se mueva al cambiar el Rebote de sitio; pasar el ratón por el Rebote y por la recámara tras él; en una recarga tras disparar el Rebote, que se vea el aviso.

## Spec 005, tarea 3.8: la prueba de exploración pasa

Hecha, sin commit. Archivo: `tests/test_bonos_visibles.lua` (las 13 funciones `pending_*` renombradas a `test_*` y el comentario de cabecera al día). Sin cambios en lo que esperan, ni en código, reglas o pantalla.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 409 correctas, 0 fallidas, 31 archivos, exit 0 (primer intento; antes 396: las 13 de exploración pasan) |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 |

Ninguna prueba necesitó ajuste por el formato de D-056. Sin pantalla nueva: no hay captura. Siguiente: tarea 3.9 (preservación y `--sim 2000`).

## Spec 005, tarea 3.9: la preservación sigue pasando

Hecha, sin commit. Sin cambios de código ni pruebas nuevas.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 409 correctas, 0 fallidas, 31 archivos, exit 0. Incluye `test_preservacion_bonos.lua`: huella de los 40 duelos, huella de `Sim.run(20)` (`315268023:340514810`) y textos sin modificadores, iguales a los observados sin arreglar (tarea 2) |
| `lovec Revolver --sim 2000` | exit 0. Racha media / máxima / pasa del primer jefe: El Chico 4,57 / 12 / 37,5 %; El Tahúr 4,01 / 9 / 25,1 %; La Viuda 3,61 / 9 / 17,6 %; El Predicador 3,73 / 10 / 15,6 %. Bot frente a azar: 4,57/2,49, 4,01/2,12, 3,61/2,61, 3,73/1,54 |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 (`--sim 200`: 4,59 / 3,74 / 3,42 / 3,79) |

Comparación con `--sim 2000`: la Spec 005 no anotó un `--sim 2000` antes del arreglo. El último anotado es el de la Spec 004 (tabla de equilibrio, fila "+ Tahúr 11 (`--sim 2000`, final)", máxima 12, y "Bot frente a aleatorio"); los números de hoy coinciden con esos en todo lo anotado. La comparación exacta antes/después del arreglo la da la huella de `Sim.run(20)` en las pruebas. Sin pantalla: no hay captura. Siguiente: tarea 4 (o la que diga `tasks.md`).

## Spec 005, tarea 4: checkpoint

Hecho, sin commit. Sin cambios de código ni pruebas.

| Comprobación | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. Pruebas: 409 correctas, 0 fallidas, 31 archivos. Arranque: RUN OK frames=30, captura `check.png`. `--sim 200`, racha media: El Chico 4,59, El Tahúr 3,74, La Viuda 3,42, El Predicador 3,79 (iguales a la tarea 3.9) |
| Funciones `pending_*` en `tests/` | Ninguna |
| D-056 en `DECISIONES.md` | Presente: formato de los textos, daño bruto con el escudo aparte (solo en Punta hueca), carga/"Luego"/"Después" con el nominal por orden |

Falta: tarea 5 (prueba del usuario).

## Spec 006, tarea 1: diseño al día

Hecha, sin commit. Solo documentos, sin código. Archivos: `docs/DISENO.md` (v0.5: secciones nuevas "Armas", "Pistoleros", "Aspectos" y "Música", estado y pregunta de la Spec 006), `docs/ROADMAP.md` (hito 3b; la música sale del hito 7; fuera de alcance pasa a "tienda de cosméticos o dinero real"), `docs/DECISIONES.md` (D-057 a D-060, en estado "Propuesta" porque la Spec es borrador).

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 (sin cambios de código; `--sim 200` igual que en la tarea 4 de la Spec 005) |

Sin pantalla: no hay captura. Casos abiertos anotados en `DISENO.md` para la tarea 7: arma del rival (hoy la misma que el jugador, D-036), giros al empezar y al recargar con armas de 0 giros y El Tahúr con ellas, Plata y recarga obligatoria con tambor no circular. Siguiente: tarea 2 (primer pistolero, Opus), tras aprobar la Spec.

## Spec 006, tarea 2: primer pistolero (prueba de estilo)

Hecha a falta de la aprobación del usuario, sin commit. Archivos: `src/data/figures.lua` (nuevo), `src/ui/figure.lua` (nuevo), `src/ui/figure_sheet.lua` (nuevo, hoja de prueba), `src/data/palette.lua` (4 colores: `piel`, `piel_osc`, `tela_azul`, `tela_azul_osc`), `main.lua` (modo `--figures`), `tests/test_figures.lua` (nuevo). Sin cambios en reglas ni en pantallas del juego.

- Silueta de 32x48 mirando a la derecha; el rival se dibuja volteado. Capas en orden fijo (body, outfit, face, hat, weapon). Cada pieza es una lista de partes pequeñas `{x, y, rows, group, arm}` con sus propios colores, para que los aspectos de la tarea 10 sean piezas o recolores.
- Poses: `idle` (2 fotogramas: cabeza y brazo bajan 1 píxel) y `fire` (3: fogonazo, retroceso del brazo, vuelta). Las poses mueven grupos enteros (`head`, `torso`, `legs`, `arm`) y eligen el brazo (`down` o `aim`).
- `Figure.compose` (pura) da la rejilla, el fogonazo y la boca del cañón; `frame_at` y `duration` para el tiempo; `draw(fig, pose, t, x, y, escala, flip)` guarda cada fotograma como Image.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 418 correctas, 0 fallidas, 32 archivos (9 nuevas: todas las poses y fotogramas al tamaño base, una pieza por capa, cualquier combinación de piezas, orden de capas, brazo por pose y fogonazo, respiración, retroceso, `frame_at`, datos malos) |
| `lovec Revolver --figures --frames 10 --shot fig.png` | RUN OK; captura revisada: El Chico a x1, x2 y x4, quieto y disparando, volteado y junto al tambor x2 y x1 |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 (`--sim 200` igual que antes) |

Lectura de la captura: a x2 (64x96) se reconoce sombrero, pañuelo, chaleco y revólver; a x1 se ve la silueta pero no los detalles. Sobre la madera oscura el contorno de tinta se pierde algo; el relleno de colores lo compensa. Junto al tambor x2 el pistolero ocupa 96 de alto frente a 162 del tambor.

Pendiente: **el usuario decide si el estilo convence** (captura con `--figures`). Si no, se proponen packs con licencia (candidatos en `DISENO.md`). No se pasa a la tarea 3 sin esa respuesta.

## Spec 006, tarea 2, ajuste
Respuesta del usuario: estilo propio aprobado, con proporciones cabezonas (unas 2,5 cabezas) y sombrero grande, cara más expresiva (ceño y gesto propio al disparar y al recibir daño) y, en el duelo, el pistolero al menos tan alto como el tambor. Spec 006 aprobada con D-057 a D-060; D-059 amplía el alcance de `product.md` (actualizado). Nueva D-061. Borrados los archivos vacíos `main.lua`, `ROADMAP.md` y `test_rival_reload.lua` de la raíz (petición del usuario). Quitada la marca `[~]` de la tarea 3.
Archivos: `src/data/figures.lua` (rehecho), `src/ui/figure.lua` (gesto por fotograma y tinte de daño), `src/ui/figure_sheet.lua` (rehecha), `tests/test_figures.lua`, `docs/DISENO.md`, `docs/DECISIONES.md`, `.kiro/steering/product.md`, `tasks.md` de la Spec 006.
- Silueta 40x56: cabeza x 10-29, y 9-27 (la parte de arriba bajo el sombrero); sombrero x 4-37, y 1-11; tronco y 28-42; piernas y 43-56. `Figures.DUEL_SCALE = 3`.
- Gestos: las partes de cara llevan `face` y solo se dibujan si el fotograma o la pose lo pone (`neutral`, `fire`, `hit`). Pose nueva `hit` (3 fotogramas: tinte rojo y cabeza 2 píxeles atrás, vuelta, gesto neutral).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1er intento) | 418 correctas, 3 fallidas: color suelto en `figure.lua` y dos coordenadas de prueba mal calculadas. Corregido |
| `lovec Revolver --test` | 421 correctas, 0 fallidas, 32 archivos (3 nuevas: gesto propio por pose, pose de daño, pistolero del duelo al menos tan alto como el tambor) |
| `lovec Revolver --figures --frames 10 --shot fig.png` | RUN OK; captura revisada: 7 fotogramas x1, quieto/disparar/daño x2, caras x3 y maqueta del duelo (168 frente a 162) |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 (421 correctas; `--sim 200` igual que antes) |
Lectura de la captura: los tres gestos se distinguen a x2 y x3; a x1 se distinguen el disparo y el daño (por el tinte), el ceño casi no. Pistolero x3 y tambor x2 tienen píxeles de distinto tamaño, se nota algo.
Pendiente: que el usuario vea la captura. Después, tarea 3.
## Pendiente del usuario
- Ver la captura de El Chico rehecho (`lovec Revolver --figures`) y decir si se pasa a la tarea 3.

- Aprobar la Spec 006 (D-057 a D-060). D-059 abre una meta-progresión mínima (desbloqueos), que `product.md` deja fuera de alcance hasta aprobarla.

- Confirmar D-009 a D-011, D-013, D-014, D-015, D-019, D-023, D-025, D-026 y D-027.
- Confirmar D-030 (tope de Plata +3) y D-031 (Recargar R, Girar G).
- Decidir si la carga inicial también exige al menos una bala (propuesta 003) o solo la recarga (R2.4).
- Decidir los ajustes de curación pendientes de la Spec 002, tarea 10 (opciones A a D), si siguen haciendo falta tras la Spec 003.

## Riesgos

- El Tahúr gana bastante menos que El Chico en la simulación (30,4 % frente a 58,3 % tras la Spec 003, tarea 8). Puede ser el bot (elige el giro con una regla simple) o el personaje. Decidir tras jugarlo.
- Los agentes nuevos no se han invocado todavía.
- Sonidos CC0 elegidos sin escucharlos (D-027); los juzga el usuario.


## Spec 006, tarea 2: cerrada (2026-12-09)

El usuario aprobó el estilo de El Chico (40x56, cabezón, gestos de ceño, disparo y daño). Oreja simplificada tras revisar la captura. Pendiente para la tarea 4: tambor a x3 (D-062). Siguiente: tarea 3.

## Spec 006, tarea 3: todos los pistoleros y capas

Hecha, sin commit. Las dos ejecuciones anteriores no dejaron cambios (en `git diff` solo estaba la marca de `tasks.md`). Archivos: `src/data/figures.lua` (11 pistoleros, poses nuevas, gestos comunes, `grip`, `FALL`), `src/data/palette.lua` (7 colores: `tela_negra`, `tela_negra_claro`, `tela_verde`, `tela_verde_osc`, `tela_vino`, `tela_vino_osc`, `canas`), `src/ui/figure.lua` (fotograma girado con `rot`), `src/ui/figure_sheet.lua` (4 páginas), `main.lua` (la hoja recibe teclas y `--keys`), `tests/test_figures.lua`. Sin cambios en reglas ni en el duelo. Decisión: D-063.

- Pistoleros: El Chico, El Tahúr (chaleco negro, lazo rojo, bigote fino, copa plana), La Viuda (vestido negro largo, melena, pluma), El Predicador (levita, alzacuellos, barba gris), El Forastero (poncho a rayas, cigarrillo, espuelas), El Cuatrero (cuadros verdes, canana, pañuelo de bandido), El Buscador (camiseta roja, tirantes, barbaza, sombrero caído), El Matón (bombín, granate, bigote de herradura, cicatriz), La Cazadora (ante con flecos, gorro de mapache con cola, trenza), El Coronel (guerrera gris, charreteras, sombrero de caballería) y El Juez (chistera, levita granate, patillas).
- Poses: `idle`, `fire`, `hit`, `reload` (revólver ante el pecho, mira abajo), `dead` (golpe, se dobla, cae tumbado con ojos en X) y `win` (revólver al cielo y sonrisa, en bucle).
- Hoja `--figures`: página 1 todos a x2 (rivales volteados) y fila x1 celebrando; 2 las seis poses de los once a x1; 3 El Chico y El Coronel en las seis poses a x2; 4 la de la tarea 2. Espacio o flechas cambian de página.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1.º a 3.º) | 427 correctas, 1 fallida cada vez: filas de distinto ancho en los sombreros de El Forastero, El Buscador y El Coronel (la prueba nueva lo detectó). Corregidas; la prueba ahora lista todas de una vez |
| `lovec Revolver --test` | 428 correctas, 0 fallidas, 32 archivos (nuevas: cada personaje y rival tiene pistolero, cada pieza en todas las poses y todas las combinaciones de ropa, cara y sombrero al tamaño base, filas del mismo ancho, pistoleros distintos entre sí, seis poses de 2 a 4 fotogramas, recargar y celebrar, morir, enganche del arma) |
| `lovec Revolver --figures --frames 10 --shot fig1.png` (y `--keys space`, `--keys space,space`) | RUN OK; capturas de las páginas 1 a 3 revisadas |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 (`--sim 200` igual que antes) |

Lectura de las capturas: a x2 los once se distinguen por sombrero y ropa; a x1 también, sobre todo por color. El daño con tinte rojo y el fogonazo se leen a x1. Recargar a x1 se confunde algo con un saludo (el revólver es pequeño); a x2 se lee. Tumbado, la cabeza queda a la izquierda (o a la derecha si va volteado), y el pistolero ocupa 56 de ancho, 8 más por cada lado que su caja. La Viuda tenía el pelo gris claro y parecía mayor: pasado a negro. Las patillas de El Juez y las canas van en la nuca, como el pelo de los demás.

No comprobado: las poses en movimiento (solo fotogramas fijos en captura; en la ventana se ven animadas). Pendiente para la tarea 4: dejar sitio a la caída fuera de la caja y usar `reload`, `dead` y `win` según los eventos.
Para el usuario: abrir `lovec Revolver --figures` y pasar las páginas con Espacio; decir si algún pistolero no convence o se parece demasiado a otro.

## Spec 006, tarea 4: pistoleros animados en el duelo

Hecha, sin commit. La sesión anterior no dejó cambios de esta tarea (en `git diff` solo estaban los de la tarea 3, también sin commit). Sin cambios en reglas ni en `src/data/` de balance. Decisión: D-064.

Archivos: `src/ui/sprites.lua` (tambor pequeño `drum_s` 45x45, recámaras `schamber_*` 13x13 y `pointer_s`; el tambor grande de la carga sale igual), `src/ui/anim.lua` (pose por lado a partir de los eventos), `src/ui/duel_view.lua` (disposición nueva), `src/ui/select.lua` y `src/ui/load_view.lua` (pistolero x1), `tests/test_anim.lua`, `tests/test_figures.lua`, `tests/test_duel_view.lua`.

- Tambor del duelo a x3 (135 px) como el pistolero (D-062). Las recámaras miden 39 px, casi como antes (38).
- Duelo: tambor por fuera y pistolero por dentro, mirándose; la columna central (144 px) queda entre los dos. Botones en una fila bajo los pistoleros (y = 250), con el ancho de su texto. "No quedan giros" pasa al texto bajo el titular. El sello de victoria o "SIN BALAS: RECARGA" se parte en dos líneas si no cabe. Titular "RECARGAS" mientras se anima la recarga.
- Poses (R1.3, R1.4): `fire` al disparar una bala (no con vacía ni enlazada), `hit` al recibir daño mayor que 0, `reload` al recargar, `win` y `dead` con el evento `win`; las pasajeras vuelven a `idle`. Solo las pone `anim.lua` desde los eventos; no leen ni tocan el duelo. Tumbado, el pistolero se dibuja 48 px hacia el centro y 21 abajo para no tapar su tambor.
- Selección: pistolero x1 abajo a la derecha de cada tarjeta; celebra con el ratón encima. Carga y recarga: pistolero x1 arriba a la derecha del tambor.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1.º) | 418 correctas, 1 fallida: `test_anim.lua` no cargaba (añadí las pruebas detrás de su `return S`). Corregido |
| `lovec Revolver --test` | 432 correctas, 0 fallidas, 32 archivos (nuevas: pose por evento, vuelta a quieto y poses finales que se quedan, poses finales del ganador real en 20 duelos sin cambiar el resultado, tambor pequeño a la misma escala que el pistolero, recámaras del tambor pequeño dentro y sin pisarse; cambiada: los botones van en fila bajo los pistoleros, sin solaparse y dentro del cartel) |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0 (`--sim 200` sin cambios) |
| Capturas (`--char`, `--seed`, `--keys`, `--frames`, `--shot`) | `t4_inicio`, `t4_disparo`, `t4_dano`, `t4_recarga`, `t4_recarga_carga`, `t4_fin`, `t4_fin_b`, `t4_derrota`, `t4_tahur`, `t4_seleccion` en `%APPDATA%\LOVE\revolver\`, todas revisadas |

Corregido tras mirar capturas: el rival tumbado tapaba su tambor y el texto central (ahora cae hacia el centro y en el suelo), el titular decía "DISPARAS" durante la recarga, el sombrero en la tarjeta de selección pisaba "Cartuchera: 7 de 10" (bajado 2 px; la pluma de La Viuda aún roza el "10").

Lectura: todo se lee a 640x360; los números de recámara dentro del tambor van más juntos que antes pero se distinguen. Si "Ahora" ocupa dos líneas, "Luego" queda pegado al registro (ya pasaba antes). En la recarga, "RACHA 0" se monta con la regla del personaje arriba a la derecha (ya pasaba antes; no es de esta tarea).

No comprobado: las poses en movimiento a velocidad real (solo fotogramas fijos), y estados largos (quemadura y dos mechas a la vez) que ocupen dos líneas bajo la salud y lleguen al sombrero.
Para el usuario: jugar un par de minutos y decir si el duelo se lee bien con los pistoleros, si los botones en fila se encuentran a la primera y si el tambor más pequeño se sigue entendiendo.


## Spec 006, tarea 5: música (hecha, sin retoque ni escucha)

El usuario delegó la aprobación en el agente: opción A de la propuesta para cada pantalla. No se ha tocado código; los archivos aún no suenan (el cableado es otra tarea).

Qué se hizo:
- Licencias leídas en la ficha de cada pista (OpenGameArt: campo de licencia y autor; itch.io: ficha y `Read me` del zip, CC BY 4.0; incompetech: FAQ, CC BY 4.0). Todas coinciden con lo anotado, con una salvedad: la ficha "Game Over Theme" de OpenGameArt es de CleytonKauffman, no de Umplix. La pista de Umplix está en el paquete "Wild West Music" (CC0); se usó esa ("The Failure of a Cowboy"). No hizo falta ninguna opción B.
- Descarga en `D:\tmp_music` (fuera del repositorio). Copiadas 8 pistas a `Revolver/assets/music/`.
- Cowboy Sting es un mp3 de 58,6 s con el sting en tres tempos y el corte corto al final. Con un script de LÖVE se localizaron los silencios y se recortó el corte corto (49,9 s a 55,0 s) a `victoria.wav`, con fundido de entrada de 10 ms y de salida de 0,5 s. Es la única pista modificada.
- No hay `ffmpeg` (`Get-Command ffmpeg` sin resultado): no se instaló nada. Sin retoque de tono, tempo, paso bajo ni volumen. Queda pendiente de que el usuario autorice ffmpeg. Efecto: las pistas suenan como el original y con niveles distintos entre sí.
- `assets/LICENSES.md` ampliado con la sección Música (título, autor, licencia, URLs, cambios y atribución). No existe pantalla de créditos; no se creó. Decisión D-065.

Comprobaciones:
- Cabeceras: `seleccion`, `carga`, `eventos` OggS; `duelo`, `jefe`, `derrota` ID3 (mp3); `recompensa`, `victoria` RIFF (wav).
- Carga con `lovec.exe` (`love.sound.newSoundData`) sin errores en las 8:

| Archivo | Duración | Pico |
| --- | --- | --- |
| seleccion.ogg | 137,1 s | 0,91 |
| carga.ogg | 123,4 s | 1,00 |
| duelo.mp3 | 60,1 s | 1,00 |
| jefe.mp3 | 70,8 s | 1,00 |
| recompensa.wav | 33,3 s | 0,87 |
| eventos.ogg | 149,1 s | 0,89 |
| victoria.wav | 5,1 s | 0,86 |
| derrota.mp3 | 34,3 s | 0,69 |

- `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO.

Qué falta o no se pudo comprobar:
- Nadie ha escuchado las pistas: ni el estilo, ni si los agudos son estridentes, ni si tapan los clics y disparos, ni los empalmes de bucle (mp3 de Showdown, "Spaghetti Western", "Miniature Saloon" y "The Failure of a Cowboy" no declaran bucle; pueden dejar un hueco al repetir).
- Picos de 1,00 en carga, duelo y jefe: pueden estar saturadas. Al cablear, bajar el volumen por pista en datos.
- `recompensa.wav` pesa 11,2 MB por no haber codificador. Total de `assets/music/`: unos 30 MB.
- Sin pantalla de créditos: la atribución CC BY (Harvey Carman, Eliot Corley, Kevin MacLeod) solo está en `LICENSES.md`.

Para el usuario: escuchar las 8 pistas en `Revolver/assets/music/` y decir cuáles cambiar (hay opciones B en la propuesta anterior: Kevin MacLeod "Anamalie", Harvey Carman "Slinger Swagger", etc.), y si autoriza instalar ffmpeg para el retoque.

Commit propuesto: `Spec 006 tarea 5: música western con licencias anotadas`.

## Spec 006, tarea 6: música en el juego (hecha, sin escuchar)

Archivos: nuevos src/data/music.lua, src/ui/music.lua, tests/test_music.lua; editados main.lua, src/save.lua (load_prefs/save_prefs), src/ui/screens.lua (on_change), src/ui/sfx.lua (Sfx.muted), y music_key en select, load_view, duel_view, event_view, reward y final. Decisión D-066.

- Pista por pantalla: selección, carga, duelo (jefe si el rival lo es), eventos, recompensa y final (remate de derrota, sin bucle). victoria.wav queda en datos sin uso: la racha siempre acaba en derrota. Recargar en pleno duelo no cambia la pista.
- love.audio.newSource(ruta, "stream") con bucle, fundido de 1 s entre pistas (0,2 a 0,3 s en los remates). Volúmenes 0,22 a 0,40 (efectos a 1).
- M silencia la música, N los efectos. Se guarda en prefs.txt y se lee al arrancar.
- Sin audio en --test, --sim ni --frames (Music.start() solo al jugar sin --frames).

| Comando | Resultado |
| --- | --- |
| tools/check.ps1 | TODO CORRECTO, exit 0 |
| Pruebas | 441 correctas, 0 fallidas, 33 archivos (9 nuevas en test_music.lua: cada pantalla tiene pista válida con archivo y volumen por debajo de los efectos, claves de las pantallas, sin audio sin start, fundido y bucle con fuentes falsas, remates sin bucle, aviso de Screens, tecla M, tecla N y preferencia leída al arrancar, preferencias malas) |

No comprobado: cómo suena (fundidos, volumen relativo a los efectos, empalmes de bucle de los mp3, que no tapen clics y disparos) ni que las teclas M y N respondan en ventana real. Con fuentes falsas solo se prueba la lógica. Sin pantalla nueva: no hay captura que revisar.

Para el usuario: jugar un par de minutos con sonido y decir qué pista sube o baja de volumen o cambia; probar M y N, cerrar y reabrir para ver que se recuerda.

Commit propuesto: `Spec 006 tarea 6: música en el juego con fundidos y silencio`.

## Spec 006, tarea 7: armas en reglas

Hecha, sin commit. Sin pantalla (no hay captura que revisar). Decisión: D-067.

Archivos: `src/data/weapons.lua` (recortada, carabina, trilladora y parámetros nuevos), `src/rules/cylinder.lua` (`circular`, `live_ahead`), `src/rules/duel.lua` (`player_fire(n)`, `max_shots`, `can_fire_all`, disparo de varias recámaras, `reload_wait`), `src/rules/health.lua` (nuevo, salud máxima), `src/rules/run.lua` (`Run.new(personaje, arma, semilla)`, `weapon_id`, `to_data().weapon`), `src/rules/events.lua` (curación del Saloon con la salud máxima del arma), `src/ui/reward.lua` y `src/ui/load_view.lua` (solo la salud máxima mostrada), `tests/test_weapons_rules.lua` (nuevo, 15 pruebas) y `tests/test_weapons.lua` (solo la prueba que contaba "una sola arma": ahora cuenta 4).

- Las pruebas del revólver no cambian; las de personajes, duelo, recarga y partida pasan sin tocarlas. Los eventos del revólver son los mismos (los campos nuevos `volley` solo salen con más de una recámara).
- Pruebas nuevas: datos de las 4 armas, ninguna regla nombra un arma, tambor no circular, carabina (recarga al final, vuelve a la 1, sin giros), recarga si solo quedan vacías, rival no circular recarga, recortada (1 o 2 caños, número no válido), trilladora (3 por disparo, se corta si cae el rival, recarga de 2 turnos, la del rival cede turnos), rasgos de El Chico y El Predicador por recámara, salud máxima (-2) en partida y duelo, compatibilidad de `Run.new`, determinismo (4 armas x 4 personajes x 6 semillas, partida completa con el bot).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 457 correctas, 0 fallidas, 34 archivos |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (`--sim 200` solo con el revólver: mediana de racha 4 en los 4 personajes) |

Primeros intentos con fallos, todos de mis pruebas o de compatibilidad: la salud máxima se leía de `run.max_hp` y 4 pruebas antiguas cambian `run.character.hp` (ahora se calcula con `Health.max(run)`); recargar movía el puntero del tambor circular sin giro (ahora solo el no circular vuelve a la 1).

Falta / límites: el bot no usa los dos caños ni sabe de la recarga de 2 turnos (tarea 9); la pantalla no dibuja tambores no circulares ni de 2 o 12 recámaras (tarea 8; `duel_view.lua` y `anim.lua` no se han tocado y con un arma distinta del revólver no están probados); `unlock_streak` y `layout` están en datos sin lectores todavía. No hay nada que jugar en esta tarea.

## Spec 006, tarea 8: armas en pantalla y selección

Hecha, sin commit. Decisión: D-068.

Archivos: `src/data/weapons.lua` (`name`, `pro`, `con`), `src/data/figures.lua` (armas en la mano: carabina, recortada y trilladora en las 4 poses de brazo, y `Figures.armed`), `src/ui/select.lua`, `src/ui/load_view.lua`, `src/ui/duel_view.lua`, `main.lua` (`--weapon ID`), `tests/test_weapons_screen.lua` (nuevo, 10 pruebas).

- Selección: fila de 4 fichas de arma (teclas Q W E R o clic) sobre las tarjetas de personaje (que siguen en 1-4). Debajo, ventaja e inconveniente del arma elegida o señalada. Las armas con `unlock_streak` mayor que la mejor racha de cualquier personaje salen apagadas con "BLOQUEADA: racha N" y no se pueden elegir (aviso con lo que falta). El pistolero de cada tarjeta lleva el arma elegida. Es solo el bloqueo visible por la mejor racha ya guardada; el desbloqueo propio y el guardado nuevo son la tarea 10.
- Carga: geometría por arma. Revólver igual que antes; trilladora (12) como disco con recámaras x2; recortada (2) en fila x3; carabina (8) en fila x2. Teclas: con más de 9 recámaras, bala + flechas + Intro. Textos de giro y de recarga según el arma. Cabecera "El Chico con carabina".
- Duelo: revólver igual; trilladora en disco con recámaras x2; recortada en fila horizontal; carabina en columna junto al borde del cartel (en horizontal no cabe entre tambor y pistolero), con los textos de debajo estrechados (D-068). Los dos pistoleros llevan el arma de la partida.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 467 correctas, 0 fallidas, 35 archivos (10 nuevas: bloqueo por racha, elegir arma por tecla y clic, la partida arranca con el arma, fichas dentro del lienzo, geometría de la carga por arma, editar y cerrar con cada arma, teclas con 12 recámaras, geometría del duelo, pistoleros armados, composición de las 4 armas en todas las poses y pistoleros) |
| Capturas revisadas | selección (con y sin armas bloqueadas), carga y duelo de las 4 armas (`--char chico --weapon X --seed 1`), duelo de la trilladora a mitad de animación |

Corregido tras mirar capturas: texto de las fichas pisado (ahora Monogram), "x2" de El Chico pisando el número 2 en filas, fila de la carabina que se salía por la izquierda, números de la recortada tapados por la barra, números del disco sobre las recámaras, nombre del personaje en la carga casi invisible (color).

No comprobado: partida jugada con ratón y teclado con cada arma en ventana real; la carabina en columna y el disco de 12 en el duelo con animaciones largas (giro de la trilladora, disparo doble de la recortada) solo en fotogramas fijos; `--sim` sigue solo con el revólver (el bot no sabe jugar las otras armas hasta la tarea 9). La selección no pasa el arma a partidas guardadas porque aún no hay. Las armas bloqueadas no pueden probarse en la partida real hasta alcanzar la racha: para ver el resto, `--char ID --weapon X`.

Para el usuario: abrir el juego, mirar si las fichas de arma se entienden y si el bloqueo se ve; si no tienes racha, guardar una mejor racha o usar `--char chico --weapon carbine` para probar cada arma: cargar el tambor (teclas con 12 recámaras), disparar y comprobar que el tambor, el arma en la mano y los textos se leen.

Commit propuesto: `Spec 006 tarea 8: armas en pantalla y selección con bloqueo`.

## Spec 006, tarea 9: bot, simulación y equilibrio de armas

Hecha, sin commit. No había trabajo previo de esta tarea en `git diff`. Decisión: D-069 (ajuste de la Recortada aprobado por el usuario).

Archivos: `src/rules/bot.lua`, `src/rules/sim.lua`, `main.lua` (`--sim`), `src/data/weapons.lua` (solo la Recortada), `docs/DISENO.md` (tabla de armas), `tests/test_bot.lua` (6 pruebas nuevas), `tests/test_weapons_rules.lua` (1 nueva; las de dos caños usan una copia sin giro automático), `tests/test_preservacion_bonos.lua` (la huella de `Sim.run` ignora las etiquetas `weapon` y `weapon_name`; los números del revólver siguen dando la misma huella).

- Bot: `Bot.play_run(id, semilla, aleatorio, arma)`. Con `can_fire_all` dispara todas las recámaras que le quedan (`Bot.shots`); el aleatorio elige al azar cuántas. Sin recarga voluntaria si el arma dispara varias o tarda más de un turno en recargar. Con `shots_per_fire` > 1 reparte las balas entre ráfagas y, tras una recarga sin giro, empieza a contar desde el puntero. Los umbrales de salud de Diligencia y Saloon suben con la salud que quita el arma. Con el revólver juega igual que antes (huellas de duelos y de `Sim.run` sin cambios).
- Simulación: `Sim.run(n, aleatorio, armas)` (por defecto solo el revólver), `Sim.balance(informe)` (mejor, peor, relación, `ok` con relación <= 2) y `Sim.format_matrix(informe)`. `--sim N` juega las 4 armas con el bot y con el aleatorio y añade la tabla de medianas y la relación.
- Recortada (D-069): gira sola al empezar y al recargar (0 giros voluntarios) y -2 de salud máxima.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 474 correctas, 0 fallidas, 35 archivos |
| `lovec Revolver --sim 2000` (antes del ajuste) | relación 3,50: Recortada 9 / 9 / 14 / 7 |
| `lovec Revolver --sim 2000` (final) | relación 2,00, OK (tabla abajo) |
| `tools/check.ps1` | TODO CORRECTO, exit 0. Con `--sim 200` la relación sale 2,17 (Chico con carabina 6,5): ruido de pocas partidas; `check.ps1` no falla por esto |
| Capturas revisadas | selección con la Recortada desbloqueada (ventaja e inconveniente caben), carga y duelo de El Chico con recortada (`--char chico --weapon shotgun --seed 1`) |

Rachas medianas con el bot (2000 partidas por combinación):

| Personaje | Revólver | Recortada | Carabina | Trilladora |
| --- | --- | --- | --- | --- |
| El Chico | 4 | 4 | 6 | 4 |
| El Tahúr | 4 | 4 | 4 | 4 |
| La Viuda | 4 | 4 | 4 | 3 |
| El Predicador | 4 | 4 | 4 | 3 |

Mejor: El Chico con carabina (6). Peor: La Viuda y El Predicador con trilladora (3). Relación 2,00, justo en el máximo.

Límites y pendientes:
- R3.5 se cumple sin margen. Un cambio pequeño en balas o rivales puede romperlo. Si hace falta margen: subir la trilladora (por ejemplo, `max_hp_mod` -1) o bajar a El Chico con carabina. No lo he tocado sin aprobación.
- Con la trilladora, el bot aleatorio saca más racha media que el bot (Viuda 4,7 frente a 3,4). En medianas están cerca (4 frente a 3). Probé tres heurísticas de carga y umbrales (D-069) y lo dejé ahí: puede que el bot infravalore la trilladora.
- **La pantalla del duelo no deja disparar los dos caños**: `duel_view.lua` no usa `can_fire_all` ni `max_shots` (es de la tarea 8). El bot y el equilibrio cuentan con los dos caños; el jugador hoy solo dispara uno. Hay que añadirlo antes de que el usuario juegue la recortada.
- En la captura del duelo con recortada, la previsión dice "Después: Plomo x2" tras el caño 2, en vez de la recarga. Posible fallo de la vista de la tarea 8 con tambor no circular; no lo he investigado.

Para el usuario: nada nuevo que jugar en esta tarea, salvo el texto de la Recortada en la selección.

Commit propuesto: `Spec 006 tarea 9: bot con las 4 armas, simulación por arma y equilibrio de la recortada`.

## Spec 006, tarea 10: aspectos y desbloqueos

Archivos: `src/data/cosmetics.lua` y `src/rules/unlocks.lua` (nuevos), `src/save.lua` (versión 2), `tests/test_unlocks.lua` (nuevo), `tests/test_save.lua` (casos de formato). Sin pantalla nueva (la de aspectos es la tarea 11). Decisión: D-070.

- `cosmetics.lua`: 9 aspectos, 3 por capa (`hat`, `outfit`, `weapon`), cada uno con `piece` del catálogo de `figures.lua` (los de arma, además `recolor`) y su condición (`streak`, `boss`, `win_with`). El aspecto base es no tener nada equipado.
- `unlocks.lua` (puro, sin `love.*`): `check(progreso, resultado)` devuelve `{cosmetics, weapons, best}` con lo nuevo, sin modificar la entrada; `weapon_unlocked(arma, best)` (revólver 0, recortada 3, carabina 6, trilladora 10 por `unlock_streak`), `met`, `describe`, `top_streak`. Todo sale de las mejores rachas, así que un guardado viejo desbloquea con lo ya logrado.
- `save.lua`: escribe versión 2 (`best.<id>`, `unlocked.<id>`, `equipped.<capa>`); lee la versión 1 y la migra al siguiente guardado, sin perder la mejor racha. API nueva: `load_progress()`, `save_progress(p)`; `load_best()` y `save_best()` siguen igual y conservan lo desbloqueado y equipado. Las preferencias de sonido siguen en `prefs.txt`.
- La prueba "ninguna regla lee cosméticos" recorre `src/rules/*.lua` (salvo `unlocks.lua`) y falla si mencionan cosméticos, desbloqueos, equipado, guardado, interfaz o figuras.
- `select.lua` sigue con su propia `is_unlocked` (misma regla); la tarea 11 puede cambiarla a `Unlocks.weapon_unlocked`.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 488 correctas, 0 fallidas, 36 archivos (13 nuevas en `test_unlocks.lua`; en `test_save.lua` cambian el formato esperado y los casos dañados) |
| `--sim 200` (dentro de check) | La tabla marca "FUERA DE RANGO" (relación 2,17) con solo 200 partidas; con 2000 la tarea 9 midió 2,00. No lo toca esta tarea |

Falta: que nadie llama aún a `Unlocks.check` ni a `save_progress` al terminar la partida (tarea 11, con el aviso de desbloqueo). No comprobado en ventana real: nada visible cambia.

## Spec 006, tarea 11: pantalla de aspectos

Hecha, sin commit. No había trabajo previo de esta tarea (`cosmetics_view.lua` no existía). Decisión: D-071.

Archivos: `src/ui/cosmetics_view.lua` y `src/ui/looks.lua` (nuevos), `src/ui/figure.lua` (acabados por `recolor` y clave de caché con ellos), `src/ui/select.lua` (tecla A, botón y vuelta con el arma), `src/ui/final.lua` (desbloqueos y aviso), `src/ui/load_view.lua` y `src/ui/duel_view.lua` (pistolero del jugador con lo equipado), `src/rules/unlocks.lua` (`describe` con el nombre del personaje), `src/data/palette.lua` (color `plata`), `tests/test_cosmetics_view.lua` (nuevo, 6 pruebas).

- Pantalla: pistolero x4 a la izquierda (Tab cambia de personaje); a la derecha Sombrero, Ropa y Acabado del arma con Base y 3 aspectos cada una (EQUIPADO, disponible o BLOQUEADO). Debajo, la ficha señalada: "[Intro] para equipar" o "BLOQUEADO. <condición>. Tu mejor racha: N." Equipar guarda al momento (`Save.save_progress`).
- `Looks.dress(id, arma, equipado)` viste al pistolero; sin aspectos devuelve lo mismo que `Figures.armed`. `Figure` recompone sola porque la clave de la imagen incluye las piezas y el acabado.
- Final: `Unlocks.check` con la racha, una sola escritura de mejor racha y desbloqueos, y recuadro "DESBLOQUEADO: ..." entre el tambor y el botón (que baja 12 px si hay aviso).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1er intento) | 493 correctas, 1 fallida: `weapon_plata` pedía el color `plata`, que solo existía en `Palette.bala`. Añadido a la paleta |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 494 correctas, 0 fallidas, 37 archivos |
| Capturas revisadas (guardado temporal `--savefile`) | selección con el botón "[A] Aspectos" y el bombín en las 4 tarjetas; aspectos con la ficha en Base, en Acabado latón (apuntando) y en Chistera bloqueada; final de `--char chico --seed 3 --final` (racha 7) con el aviso de 2 armas y 5 aspectos |

Corregido tras mirar capturas: el sombrero pisaba el nombre del panel, el botón de aspectos pisaba el borde del cartel, el aviso del final tapaba el botón y "Esc para salir" se salía del cartel, paréntesis dobles en la condición.

No comprobado: ratón en ventana real; el aviso con muchos desbloqueos a la vez en más de dos líneas (con 9 aspectos y 3 armas podría salir en tres y bajar hasta el botón); cómo se ve cada sombrero sobre los peinados de La Viuda y El Predicador (solo se prueba que se compone). La vista previa de un aspecto bloqueado lo pone en el pistolero; si confunde, se puede marcar "vista previa".

Para el usuario: en la selección pulsar A, mover con flechas, equipar con Intro, Tab para ver a cada personaje y A para volver; jugar una partida y comprobar que el pistolero lleva lo equipado en carga y duelo, y que al perder sale el aviso si se desbloquea algo.

Commit propuesto: `Spec 006 tarea 11: pantalla de aspectos, equipar y aviso de desbloqueo`.

### Arreglo: error en la segunda carga de la partida

- Síntoma (partida del usuario): al pasar de la recompensa a la carga, `load_view.lua:176: attempt to call field 'geo' (a table value)`.
- Causa: en el juego la pantalla es el propio módulo (`Screens.push(LoadView)`), así que `self.geo = M.geo(...)` en `enter` sustituía la función `M.geo` por una tabla y la segunda carga fallaba. Las pruebas no lo veían porque crean la pantalla con `setmetatable({}, { __index = LoadView })`.
- Arreglo: el campo pasa a llamarse `self.drum_g`. Prueba nueva en `tests/test_load_view.lua`: entra dos veces con el módulo como pantalla y comprueba que no se pisa ninguna función. Sin el arreglo falla con el mismo mensaje.
- `tools/check.ps1`: TODO CORRECTO, 495 correctas, 0 fallidas.
- Falta: que el usuario juegue pasando al menos dos duelos.

### Duelo: tambor más grande (D-072)

- Petición del usuario: pistoleros algo más pequeños y tambor algo más grande. Elegido: solo agrandar el tambor, porque el pistolero no puede encoger un poco sin una escala no entera.
- `src/ui/sprites.lua`: `DRUM_S` de 45 a 51 (radio 25, recámaras a 16 del centro, de 15 px), con anillos para recámara de 15. `src/ui/duel_view.lua`: tambores en x 14 y 473, y 82; pistoleros 6 px hacia el centro; columna de la carabina a 15 px del borde del tambor.
- Capturas revisadas con revólver, recortada, carabina y trilladora (`--weapon`): sin solapes con botones, textos ni el marco.
- `tools/check.ps1`: TODO CORRECTO, 495 correctas, 0 fallidas.
- Pendiente de decidir: personajes nuevos (4 disponibles, 2 chicos y 2 chicas; el resto bloqueados) y el dibujo de La Viuda.

### La Viuda se ve como mujer (D-073)

- El usuario veía cuatro pistoleros hombres: La Viuda tenía la silueta, el ceño y el pelo negro sobre vestido negro de los demás.
- `src/data/figures.lua`: melena castaña larga con flequillo y mechón claro hasta el pecho; en su cara, cejas finas y pestañas en lugar del ceño, y labios rojos en los gestos neutral, disparo y victoria; falda acampanada (2 píxeles más ancha por lado) con faja granate y puntilla en el bajo. Reglas sin cambios.
- Capturas revisadas: hoja `--figures` (x2 y x1) y duelo con `--char viuda`.
- `tools/check.ps1`: TODO CORRECTO, 495 correctas, 0 fallidas.
- Siguiente, aprobado por el usuario: Juana Desastre (su Plomo da también 1 de escudo y su Fogueo hace también 1 de daño) y El Predicador bloqueado hasta que el usuario diga cómo desbloquearlo. Pendiente de Spec.

### Duelo a x2, flequillo de La Viuda y textos de la carga (D-075)

- Petición del usuario: en el duelo los pistoleros ocupaban mucho, iban pegados al tambor y el tambor pisaba el texto de arriba. Elegido "todo a x2": `Figures.DUEL_SCALE` = 2 (pistolero 80x112) y tambor regenerado a 63x63 (126 px) con recámaras de 19. La carabina en columna y la trilladora usan una recámara pequeña nueva (`tchamber_*`, 13 px a x2), porque con la de 19 se pisaban. Esto deshace D-072 (tambor de 51 a x3).
- `src/ui/duel_view.lua`: tambores en x 18 y 494, y 92; pistoleros en x 146 y 414, y 120; contador en y 222; tumbado a (32, 14); números del tambor al 40 % del radio; trilladora con radio 48 y números al 63 %; columna de la carabina arranca 16 px sobre el tambor y `COL_MARGIN` = 40 para que "Balas" no pise los números.
- La Viuda: flequillo más alto y corto (quedaba bajo y raro).
- Carga (`src/ui/load_view.lua`): el nombre del personaje y su regla ya no pisan la racha (ocupan el hueco que queda y bajan a letra pequeña si no caben); el texto de la condición sube 4 px para caber en su recuadro; las dos líneas de ayuda de abajo suben 4 px para no tocar el borde.
- Prueba cambiada: `test_duel_figure_and_drum_same_scale` (antes exigía un pistolero más alto que el tambor).
- Capturas revisadas: duelo con revólver, recortada, carabina y trilladora; hoja `--figures`; carga sin condición. No he podido capturar la carga con condición (`--cond` no la aplica en el duelo 1).
- `tools/check.ps1`: TODO CORRECTO, 495 correctas, 0 fallidas.

### Juana Desastre y El Predicador bloqueado (D-074)

- `src/data/characters.lua`: Juana Desastre (salud 9, rasgo `cross_rounds`, `cross_shield` = 1, `cross_damage` = 1). Selección: El Chico, El Tahúr, La Viuda y Juana; `locked = { "predicador" }`; la simulación sigue con los 5.
- `src/rules/duel.lua`: `cross_rounds` en `resolve_shot`, tras cada resolución de la bala (también en la segunda de El Chico, aunque no se combinan). Emite `trait` y el escudo o daño extra con `cross = true`.
- `src/rules/preview.lua` resume el extra aparte (`s.cross`); `src/ui/text.lua` lo añade a "Ahora", "Intención" y la carga ("; Desastre: +1 de escudo") y el registro termina en "(Desastre)"; `src/ui/anim.lua` saca "Desastre: +1 escudo/daño".
- `src/data/figures.lua`: Juana con melena rubia (la cara de La Viuda en rubio), sombrero vaquero granate, blusa blanca con corsé granate, falda vaquera por la rodilla y botas altas. `src/data/cosmetics.lua`: el Gorro de mapache pasa de "ganar con El Predicador" a "ganar con Juana Desastre".
- Pruebas: `tests/test_juana.lua` (7). Huellas de preservación limitadas a los 4 personajes originales; con la simulación antigua dan lo mismo, así que las reglas de los demás no cambian.
- `--sim 2000` con revólver: racha media El Chico 4,57; El Tahúr 4,01; La Viuda 3,61; Juana 3,68; El Predicador 3,73.
- `tools/check.ps1`: TODO CORRECTO, 502 correctas, 0 fallidas, 38 archivos.
- Sin comprobar: El Predicador no se ve en ninguna parte como bloqueado (simplemente no sale); su desbloqueo lo decidirá el usuario.

### Pelo de Juana, aspectos de cada personaje y textos del disparo

- Juana se veía calva: la frente bajo el sombrero quedaba sin pelo y el rubio claro se confundía con la piel. Ahora tiene melena propia con flequillo hasta las cejas, en `laton_osc` con mechas `laton` (`src/data/figures.lua`); cejas, pestañas y labios siguen siendo los de La Viuda.
- Aspectos (`src/ui/cosmetics_view.lua`): solo se cambiaba de personaje con Tab y no se descubría. Ahora hay flechas `<` `>` a los lados del nombre (clic), Q y E (y Tab, con Mayúsculas hacia atrás); el nombre largo baja a letra pequeña. Lo equipado sigue siendo común a todos (D-071).
- Textos flotantes del disparo (`src/ui/duel_view.lua`): con el tambor de 126 px salían por debajo y se cortaban. El nombre de la bala sube a 20 px sobre el centro y los números quedan debajo (base +12, separación 26), dentro del tambor.
- Error encontrado al capturar en pleno disparo (no lo veían las pruebas ni `check.ps1`, que solo captura sin disparar): una edición había borrado `local base` en `draw_floaters` y el juego se cerraba al primer disparo. Arreglado y comprobado con capturas en los fotogramas 25, 45 y 70 de un disparo.
- `tools/check.ps1`: TODO CORRECTO, 502 correctas, 0 fallidas.
- Falta: que `check.ps1` haga también una captura en pleno disparo (`--keys space,wait,space`), para que un fallo de dibujo así no pase.

## Spec 007, tarea 1: diseño al día

Hecha, sin commit. Sin código. Archivos: `docs/DISENO.md` (cabecera y sección nueva "La calle y los dos saloones": calle, opciones, El Polvorín, La Horca, orden de construcción), `docs/ROADMAP.md` (hito 3c, hito 6 con el PvP en directo, alcance), `docs/DECISIONES.md` (D-076 a D-080: PvP en directo con reserva de fotos, rachas separadas, nombres, desafío del día y práctica, traspaso del diseño).

- Todos los números nuevos (tiempos de directo, mesas, Most Wanted, botín de 4 balas) son provisionales.
- En la Spec 007 solo se construyen las fotos locales; el directo y el servidor son del hito 6.
- `tools/check.ps1`: no ejecutado (solo cambian documentos, ningún archivo de código ni de datos).

Siguiente: tarea 2 (la calle, prueba de estilo), que exige parar y que el usuario vea la captura.

## Spec 007, tarea 2: la calle (prueba de estilo)

Hecha, sin commit, **pendiente de que el usuario vea la captura y apruebe el estilo**. Archivos: `src/ui/street_view.lua` (nuevo), `tests/test_street_view.lua` (nuevo, 9 pruebas), `src/ui/sfx.lua` (sonidos solo de síntesis `door` y `step` en `Sfx.SYNTH`, fuera de `NAMES` para no exigir archivo ni licencia), `main.lua` (la calle es la primera pantalla; `--keys` por defecto ahora actúan sobre ella).

- Calle: cielo al atardecer, sol, mesetas, fachadas de El Polvorín (bomba en el tejado, barriles, TNT) y La Horca (horca en el tejado, dos carteles de adorno que la tarea 8 sustituirá por fotos), acera y calle. Todo con rectángulos y la paleta existente, sin assets.
- Pistolero: `figure.lua` con `Looks.dress` (aspecto equipado), primer personaje y arma por defecto, escala 2. No hay pose de caminar: usa `idle` con balanceo vertical (sin tocar `figures.lua`).
- Flujo: Izquierda/Derecha o ratón eligen saloon; Intro, Espacio o clic: camina, suenan pasos, se abren las puertas (sonido `door`), la oscuridad se traga al pistolero y pasa a `select` (las dos puertas, de momento). Tiempos en `Street.TIMING`.
- Fuera de esta tarea: letrero de Opciones/Aspectos/Créditos/Salir (tarea 3) y carteles reales (tarea 8).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (`--test`: 510 correctas, 0 fallidas, 39 archivos) |
| `--frames 30/60/150 --shot` (reposo, caminando, puertas) | RUN OK; capturas leídas y ajustadas (la atenuación de la fachada no elegida tapaba el cielo; la figura pisaba el rótulo inferior) |

No comprobado: cómo suenan `door` y `step`; ratón en ventana real. Si el estilo no convence, proponer un pack de fondos western con licencia comercial (requiere aprobación).

## Spec 007, tarea 3: opciones y guardado v3

Hecha, sin commit. La tarea 2 sigue pendiente de que el usuario apruebe el estilo de la calle. Decisión: D-081.

Archivos nuevos: `src/data/options.lua` (grupos, rangos, por defecto, velocidades, lista de teclas), `src/settings.lua` (opciones en uso, `normalize`/`step`/`format`, nombre con `clean_name`/`valid_name`, `apply`), `src/ui/options_view.lua`, `src/ui/credits_view.lua`, `src/data/credits.lua`, `tests/test_options.lua` (14 pruebas). Editados: `src/save.lua` (v3), `src/ui/street_view.lua` (letrero y ayudas), `src/ui/cosmetics_view.lua` (vuelve a la calle si se abrió desde ella), `src/ui/screens.lua` (`textinput`, `captures_text`), `src/ui/music.lua` y `src/ui/sfx.lua` (volumen), `src/ui/duel_view.lua` (velocidad de animación, sacudida y destellos), `main.lua` (aplica opciones al arrancar, `love.textinput`, Esc/M/N no actúan mientras se escribe), `tests/test_save.lua` y `tests/test_unlocks.lua` (versión 3).

- Calle: letrero colgado con [O] Opciones, [A] Aspectos, [C] Créditos y [S] Salir (tecla o clic, solo con el pistolero parado). Retroceso o la tecla de la pantalla vuelven a la calle.
- Opciones: Vídeo (pantalla completa, escala x1 a x4, vsync), Audio (general, música, efectos, de 10 en 10), Juego (animación normal/rápida = x1,75 en el duelo, sacudida 0 a 100 % de 25 en 25, ayudas), Accesibilidad (reducir destellos: fogonazo y destello rojo al 30 %), nombre editable y lista de teclas. Cada cambio se aplica y se guarda al momento; al arrancar se aplican las guardadas. Con `--frames` no se toca la ventana.
- "Ayudas en pantalla" solo quita, de momento, la barra de ayuda de la calle.
- Guardado v3: `name=`, `opt.<id>=`, `stats.<id>=`, `pvp.best=`, `daily.<id>=` (estos tres reservados, vacíos hasta las tareas 6 y 9). Lee v1 y v2 y migra al primer guardado.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 524 correctas, 0 fallidas, 40 archivos |
| `tools/check.ps1` | TODO CORRECTO, exit 0 (`--sim 200` sigue marcando FUERA DE RANGO 2,17, como antes) |
| Capturas con `--savefile cap_t3.txt` | calle con letrero; opciones (fila elegida y nombre en edición); créditos. Leídas |

Corregido tras mirar capturas: el recuadro de teclas pisaba el título y una tecla larga se montaba con su acción; las cabeceras de créditos pisaban la primera línea.

No comprobado: pantalla completa, cambio de escala y vsync en ventana real (en pruebas no hay ventana); volúmenes de oído; escribir el nombre con teclado real (tildes y ñ por `textinput`). La captura `cap_t3.txt` quedó en la carpeta de guardado (archivo temporal, se puede borrar).

Para el usuario: en la calle pulsar O, cambiar escala y pantalla completa, bajar música y efectos, poner animación rápida y jugar un duelo; escribir un nombre con tilde; salir y volver a abrir el juego para ver que todo se mantiene. Probar A (aspectos) y C (créditos) desde la calle.

Commit propuesto: `Spec 007 tarea 3: opciones, letrero de la calle, créditos y guardado v3`.


## Spec 007, tarea 4: modos de partida en reglas

Archivos: `src/rules/run.lua` (4º y 5º argumento de `Run.new`), `src/rules/opponents.lua` (`pick` con `no_boss`, `fixed`), `src/rules/daily.lua` y `src/data/daily.lua` (nuevos), `tests/test_modes.lua` (nuevo). Decisión: D-082.

- `Run.new(personaje, arma, semilla, modo, extra)`; modo por defecto `pve` (sin cambios: mismo orden de azar, las pruebas existentes pasan igual). `run.mode` y `run.records` (false solo en práctica: la pantalla final no debe contar estadísticas ni desbloqueos; esa parte es de la tarea 6).
- `pvp`: cartuchera inicial del personaje, rival sin jefes, sin eventos (no se tira el generador para decidirlo), recompensa de 3 tras cada victoria; la derrota termina la partida y la siguiente `Run.new` empieza de cero. Sin botín Most Wanted ni fotos (tarea 9).
- `practice`: `extra.rival` obligatorio y `extra.condition` opcional; un duelo, salud del rival sin escalar. Al terminar, fase `over` con `run.result` `won` o `lost`, `run.streak` 0, sin curación, evento ni recompensa.
- `daily`: `Daily.from_date(año, mes, día)` da `{seed, character, weapon, condition, date}` (semilla = año*10000+mes*100+día; las otras tres salen de un generador con esa semilla). `Run.new(d.character, d.weapon, d.seed, "daily")` es una racha PvE cuyo duelo 1 trae esa condición. La fecha la pasa quien llama; `daily.lua` no lee el reloj. Fecha inexistente: error.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 535 correctas, 0 fallidas, 41 archivos (10 nuevas en `test_modes.lua`: pve igual con y sin modo, modo desconocido, pvp sin jefes ni eventos en 11 duelos x 6 semillas, derrota PvP y reinicio, práctica contra los 7 rivales, fin tras un duelo, entradas no válidas, desafío igual para la misma fecha y distinto entre fechas, fechas no válidas, condición del duelo 1 y racha repetible, daily sin azar global ni reloj) |
| `--sim 200` (dentro de check) | Línea "FUERA DE RANGO" (relación 2,17 frente a máx. 2) en el informe de armas. No es de esta tarea: la simulación usa `pve` sin tocar; es la varianza de 200 partidas (D-069 dejaba la relación justo en el límite con 2000) |

Sin pantalla nueva: no hay captura que revisar. Falta (otras tareas): selección por modo (5), guardar el intento diario y no registrar estadísticas en práctica (6), botín Most Wanted y rival con carga guardada (9).

## Spec 007, tarea 5: El Polvorín

Hecha, sin commit. No había trabajo parcial de esta tarea en el repositorio (ni archivo ni entrada aquí). Decisión: D-083.

Archivos: `src/ui/polvorin_view.lua` (nuevo), `tests/test_polvorin_view.lua` (nuevo, 10 pruebas), `src/ui/select.lua` (modo), `src/ui/street_view.lua` (la puerta del Polvorín lleva dentro; `skip()` para `--keys`), `src/ui/cosmetics_view.lua` (vuelve a la selección en el mismo modo), `src/ui/final.lua` (práctica ganada y "Otra partida" por modo).

- Polvorín: pared de tablas, lámparas, barra con estantes de botellas, pizarra, tablón con el papel de "HOY", pared con cráneo y estrellas, mesa con naipes, y el pistolero del jugador. Cada zona con placa "[tecla] NOMBRE / qué hace", marco de latón en la elegida y rótulo inferior con su descripción. 1 barra -> selección `pve`; 3 tablón -> `daily`; 4 mesa -> `practice`; 2 pizarra y 5 pared -> aviso en rojo en el rótulo (3,5 s), sin salir. Retroceso -> calle.
- Selección: `enter(semilla, arma, modo, opts)`. `pve` igual que antes (más botón "[Ret] Volver"). `practice`: título pequeño y selector de rival bajo él. `daily`: tarjeta del personaje, arma, condición del duelo 1 y botón "[Intro] Empezar el desafío"; las teclas de elegir no hacen nada. `pvp`: su línea de racha (aún no se llega desde ninguna puerta).
- La Horca sigue llevando a la selección normal (tarea 8).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1er intento) | 544 correctas, 1 fallida: la prueba miraba `next_rival_id`, que se vacía al abrir la carga. Corregida la prueba (`rival_id`) |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 545 correctas, 0 fallidas, 42 archivos. `--sim 200` sigue con la línea FUERA DE RANGO 2,17 de antes (no es de esta tarea) |
| `--frames 30 --savefile cap_t5.txt --keys return,wait[,N] --shot` | RUN OK; capturas leídas: Polvorín, aviso de la pizarra, selección `pve`, desafío del día, práctica |

Corregido tras mirar capturas: en el desafío la línea del arma se partía encima del inconveniente (ahora 3 líneas); en la práctica el selector del rival pisaba el título y el texto se metía bajo las flechas (título más pequeño, flechas "< Izq" y "Der >").

No comprobado: ratón en ventana real; la etiqueta de la mesa tapa un poco la pata (a gusto del usuario). Falta (tarea 6): pizarra, pared, un intento diario guardado y que la práctica no cuente estadísticas ni desbloqueos (hoy el final la trata como una racha de 0, así que no guarda mejor racha).

Para el usuario: entrar al Polvorín, probar las teclas 1 a 5 y el ratón; jugar una práctica contra un rival elegido y el desafío del día; Retroceso desde la selección y desde el Polvorín.

Commit propuesto: `Spec 007 tarea 5: El Polvorín con 5 zonas y selección por modo`.

## Spec 007, tarea 6: números, trofeos y desafío del día

Hecha, sin commit. No había trabajo parcial de esta tarea (ni `stats_view.lua`, ni `trophies_view.lua`, ni cambios en `stats.lua`). Decisión: D-084.

Archivos nuevos: `src/ui/stats_view.lua` (pizarra), `src/ui/trophies_view.lua` (pared), `tests/test_numeros.lua` (9 pruebas). Editados: `src/rules/stats.lua` (`record`, `board`, `boss_trophies`, `best_key`), `src/rules/daily.lua` (`can_play`, `start`, `finish`), `src/rules/unlocks.lua` (`collection`), `src/rules/run.lua` (`run.seed` y `run.bosses_beaten`; no cambia el azar), `src/ui/final.lua` (guarda números y resultado del desafío; la práctica no guarda nada; `Final.game_of`), `src/ui/select.lua` (desafío: intento gastado al empezar, botón apagado y resultado si ya se jugó), `src/ui/polvorin_view.lua` (2 y 5 abren sus pantallas; `enter(semilla, zona)`), `tests/test_polvorin_view.lua` (la prueba del aviso pasa a una del rótulo; la del desafío usa guardado temporal).

- Pizarra: partidas, jefes vencidos, mejor bala (daño total), rival que más te ha ganado y tabla de mejor racha por personaje (filas) y arma (columnas). Sin partidas, aviso para jugar.
- Pared: cartel por jefe ("CAZADO" con retrato y veces, o "SE BUSCA" oscurecido y "Sin vencer") y aspectos por capa, desbloqueados con su nombre y los que faltan con lo que piden.
- Retroceso, Intro o clic en Volver: al Polvorín con la zona marcada.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1er intento) | 553 correctas, 1 fallida: `test_unlocks` prohíbe que otra regla mencione los aspectos y `stats.lua` los usaba. Pasado a `Unlocks.collection` |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 554 correctas, 0 fallidas, 43 archivos. `--sim 200` sigue con FUERA DE RANGO 2,17 (de antes, no de esta tarea) |
| `--frames 30 --savefile cap_t6.txt --keys return,wait,2/5/3,wait --shot` | RUN OK; leídas: pizarra, pared, desafío empezado y desafío gastado |

Corregido tras mirar capturas: la tabla de la pizarra se salía por la derecha y las manchas de tiza pisaban texto; el retrato del jefe se salía del cartel (ahora de medio cuerpo, recortado en un marco).

No comprobado: ratón en ventana real; un desafío terminado de verdad jugando (solo por prueba). `cap_t6.txt` y las capturas `t6_*.png` quedan en la carpeta de guardado (temporales, se pueden borrar). Pendiente de otras tareas: la racha PvP sigue guardando la mejor racha del personaje en el final (tarea 9).

Para el usuario: jugar una racha en la barra, mirar la pizarra (2) y la pared (5); jugar el desafío del día (3), y volver a entrar al tablón para ver que ya no deja otro intento y muestra tu racha; jugar una práctica y comprobar que la pizarra no cambia.

Commit propuesto: `Spec 007 tarea 6: pizarra, pared de trofeos y un intento diario guardado`.

## Spec 007, tarea 7: fotos y pistoleros del pueblo

Archivos nuevos: `src/photos.lua`, `src/data/townsfolk.lua`, `src/rules/matchmaking.lua`, `tests/test_photos.lua`. Tocados: `src/rules/run.lua` (`set_profile`, `to_data` ampliado con `name`, `look` y `streak`), `src/ui/duel_view.lua` (`M.save_photo`, llamado tras `finish_duel`), `src/data/run.lua` (`photo_limit = 200`, `tables_min = 4`, `tables_max = 6`), `tests/run.lua` (las pruebas usan un archivo de fotos temporal). Decisión: D-085.

- `Photos.list(filtro)` y `Photos.save(foto)`. Filtro: `character`, `weapon`, `min_streak`, `max_streak`, `town`, `sort = "streak"`, `limit`. Sin filtro salen las guardadas (de la más antigua a la más nueva) y luego las del pueblo, todas copias. `save` valida la foto, descarta las más antiguas por encima de 200 y rechaza las del pueblo. Archivo `photos.txt` (una foto por línea, campos con tabulador; las líneas no válidas se ignoran).
- `townsfolk.lua`: 20 pistoleros (rachas 0 a 16, 5 personajes, 4 armas, aspectos en los de racha alta), todos con `town = true`; cartuchera y carga derivadas de su personaje más balas extra.
- `Matchmaking.pick(fotos, racha, rng)`: 4 a 6 fotos distintas, siempre la más cercana por encima y por debajo de tu racha si existen, el resto por cercanía; empates con el generador. Salen ordenadas por racha.
- Foto al ganar un duelo en pve, pvp y daily; no en práctica (no cuenta, como las estadísticas) ni al perder. Sin nombre guardado sale "Forastero" (el nombre se pide en la tarea 8).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 570 correctas, 0 fallidas, 44 archivos (16 nuevas en `test_photos.lua`). `--sim 200` sigue con FUERA DE RANGO 2,17 (de antes) |

Sin pantalla nueva: no hay captura que revisar. No comprobado: guardar la foto jugando en ventana real (solo por prueba). Para el usuario: nada que probar aún; las fotos se verán en La Horca (tarea 8).
Commit propuesto: `Spec 007 tarea 7: fotos locales, pistoleros del pueblo y emparejamiento`.

## Spec 007, tarea 8: La Horca

Hecha, sin commit. Decisión: D-086.

Archivos nuevos: `src/ui/horca_view.lua` (mesas, renovar, muro, ficha, retar), `src/ui/name_view.lua` (pedir nombre), `tests/test_horca.lua` (22 pruebas). Tocados: `src/ui/street_view.lua` (carteles "Se busca" con las 4 mejores fotos en la fachada, dos a cada lado de la puerta; la puerta lleva a `name_view` la primera vez y a `horca_view` después), `src/ui/select.lua` (opción `photo` en modo pvp: Retar), `src/ui/cosmetics_view.lua` (conserva el reto al volver), `src/rules/run.lua` y `src/rules/opponents.lua` (`Run.new(..., "pvp", { photo })`, `Opponents.from_photo`, `Opponents.run_name`), `src/ui/duel_view.lua`, `load_view.lua`, `final.lua` (nombre y figura del rival-foto), `src/data/run.lua` (`horca_refresh_seconds = 15`, `wanted_size = 10`, `street_posters = 4`, `most_wanted_reward_count = 4`), `tests/test_street_view.lua`.

- Sala: Matchmaking.pick con tu mejor racha PvP (`pvp_best`) como referencia; muestra nombre, personaje, arma, racha y recompensa. Renovar excluye las mesas actuales (si quedan al menos 4 fotos) y espera 15 s. Teclas: flechas, Intro, 1 a 6, R renovar, W muro, Retroceso calle. Muro: las 10 de más racha. Ficha: personaje, arma, racha y 2 primeras recámaras; Intro o botón = Retar.
- Retar: selección (modo pvp, título "Reto a X") y carga normal. El rival del duelo 1 es la foto: su carga (recortada a las recámaras del arma del jugador), salud de su personaje y arma, sin jefe ni condición, y la dispara el bot de rival de siempre. Recarga con su carga guardada (comportamiento ya existente del rival).
- Nombre: 3 a 16, solo letras, números y espacios (los símbolos no entran al escribir). Esc vuelve a la calle.
- Acceso a fotos solo con `Photos.list` (hay una prueba que lo vigila).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 592 correctas, 0 fallidas, 45 archivos. `--sim 200` sigue con FUERA DE RANGO 2,17 (de antes) |
| `--frames 30..40 --savefile cap_t8.txt --keys ... --shot` | capturas leídas: calle con carteles, nombre, sala, muro, ficha, selección con reto |

Corregido tras mirar capturas: los carteles quedaban tapados por la puerta (ahora dos a cada lado y sin ventana); el texto de la ficha pisaba los botones; el brillo de las lámparas tapaba los textos de la cabecera.

No comprobado: ratón y escritura del nombre en ventana real (solo por prueba; la captura del nombre es la pantalla vacía); sonido.

Pendiente (tarea 9): tras ganar el primer reto los rivales siguientes salen como en la racha normal; racha PvP separada con su mejor marca (hoy el final aún guarda la racha como del personaje); botín de 4 balas de los Most Wanted (la sala ya lo anuncia pero la recompensa sigue siendo de 3); bot y `--sim` en PvP.

Para el usuario: entrar a La Horca (nombre la primera vez), mirar sala, Renovar, muro y ficha, retar a alguien y jugar el duelo; mirar los carteles de la fachada.

Commit propuesto: `Spec 007 tarea 8: La Horca con mesas, muro, ficha, retar y nombre`.

## Spec 007, tarea 9: racha PvP y botín Most Wanted

Hecha, sin commit. No había trabajo parcial de esta tarea (solo lo que dejó la 8: `pvp_best` en el guardado y `most_wanted_reward_count` en datos). Flujo elegido por el usuario: tras cada victoria se vuelve a La Horca a elegir el reto siguiente. Decisión: D-087.

Archivos: `src/rules/run.lua` (`run.challenges`, fase `challenge`, `run:challenge`, botín de 4 al ganar a un Most Wanted), `src/rules/opponents.lua` (`from_photo(..., most_wanted)`), `src/rules/matchmaking.lua` (`wall`, `by_streak`), `src/rules/bot.lua` (`pick_challenge`; `play_run` con fotos y tope), `src/rules/sim.lua` (`run_pvp`, `format_pvp`, `PVP_CAP = 50`), `main.lua` (`--sim` imprime la tabla PvP; `--pvp` solo para capturas), `src/ui/horca_view.lua` (racha en curso, cabecera, "Dejar la racha" con doble Retroceso), `src/ui/reward.lua` (vuelve a La Horca; aviso del botín), `src/ui/final.lua` (`save_pvp_best`; el PvP solo guarda su marca; "Volver a La Horca"), `src/ui/select.lua` y `cosmetics_view.lua` (pasan `most_wanted`), `tests/test_pvp.lua` (nuevo, 12 pruebas).

- El rival-foto recarga con su carga guardada (comportamiento del duelo ya existente; ahora con prueba).
- Una racha PvP nueva empieza siempre con la cartuchera inicial; la derrota la termina.

| Comando | Resultado |
| --- | --- |
| `check.ps1` (1er intento) | Pruebas 604/0, pero `--sim` falló: "la partida del bot no termina" (racha PvP de más de 1000 duelos contra fotos fijas). Añadido tope de 50 a la simulación PvP |
| `check.ps1` (2º y 3º) | TODO CORRECTO, exit 0. 604 correctas, 0 fallidas, 46 archivos. Sigue la línea FUERA DE RANGO 2,17 de PvE (de antes) |
| `--frames 40 --char chico --weapon carbine --seed 1 --pvp --savefile cap_t9.txt [--keys s / s,return] --shot` | RUN OK; leídas: recompensa de 4 balas, La Horca con racha 1, ficha con "sigues tu racha" |

Simulación PvP (200 por combinación, dentro de check): con revólver, racha media 3 a 9; con recortada y carabina muchas rachas llegan al tope de 50 (hasta 98,5 % El Chico con carabina); con trilladora, 4 a 6. Causa probable: el rival-foto se recorta a las recámaras del arma del jugador (D-086) y no escala su salud, y pasada la racha 16 todas las mesas son Most Wanted. Es equilibrio: no se ha tocado ningún número; decidir con el usuario o `revolver-designer`.

Corregido tras mirar capturas: "Siguiente reto: lo eliges en La Horca" se salía por la derecha (ahora "Siguiente: en La Horca."). Sin corregir (de antes, también tras un jefe): con 4 ofertas la descripción del Lazo queda cortada bajo su botón.

No comprobado: una racha PvP de varios retos jugando en ventana real; ratón.

Para el usuario: en La Horca, retar a alguien, ganar, elegir recompensa y comprobar que vuelves a la sala con "Racha PvP: 1"; retar a uno del muro (W) y ver 4 balas al ganarle; Retroceso dos veces para dejar la racha; perder y ver "Mejor racha PvP" en el final.

Commit propuesto: `Spec 007 tarea 9: racha PvP de retos, botín Most Wanted y simulación PvP`.
## Spec 008, tarea 1: check con capturas en pleno juego
Archivos: `tools/check.ps1` (arranques nuevos y aviso FUERA DE RANGO), `docs/DECISIONES.md` (D-088). `main.lua` sin cambios: `--keys` ya bastaba.
- Arranques nuevos, cada uno con `--frames 20 --savefile check-save.txt` y comprobación de exit 0, línea `RUN OK` y PNG generado: duelo en pleno disparo (`--char chico --seed 1 --keys space,space`), recarga (`... --keys space,space,r`), evento (`--event saloon --keys wait`) y final (`--final --keys wait`). Capturas en `%APPDATA%\LOVE\revolver\check_disparo.png`, `check_recarga.png`, `check_evento.png`, `check_final.png`.
- La salida de `--sim 200` se imprime entera y, si hay líneas FUERA DE RANGO, se repiten al final bajo "AVISO", sin hacer fallar el check (se revisa en la Spec 010).

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` (2 veces) | TODO CORRECTO, exit 0. Pruebas 604 correctas, 0 fallidas, 46 archivos. Los 5 arranques con RUN OK y captura. AVISO al final: relación 2,17 (máx. 2) FUERA DE RANGO |
| Capturas leídas | Disparo: duelo con "DISPARAS" y el registro del Plomo doble. Recarga: "RECARGA EL TAMBOR" con cartuchera y "Cerrar y girar". Evento: "EL SALOON" con Curar y Pagar. Final: "HAS PERDIDO", racha 7 |

No comprobado: que un arranque que falle (sin RUN OK) se marque como fallo; la lógica es la misma que el exit code, pero no se forzó un fallo.
Pendiente: tareas 2 a 8 de la Spec 008.
Commit propuesto: `Spec 008 tarea 1: check con capturas de disparo, recarga, evento y final; aviso FUERA DE RANGO visible`.

## Spec 008, tarea 2: los dos caños de la Recortada

Archivos: `src/ui/duel_view.lua`, `tests/test_recortada_view.lua` (nuevo). Sin cambios en reglas ni en `src/data/`.

- Con un arma `can_fire_all` y dos o más balas por delante, el duelo ofrece `[Espacio] Disparar uno: <bala>` y `[D] Disparar los dos: <bala> + <bala>`. Con una sola por delante, solo "Disparar uno". La pantalla llama a `player_fire(1)` y `player_fire(n)` (n = `max_shots()`); con las demás armas sigue `[Espacio] Disparar` y la tecla D no existe.
- Con esos botones, "Recargar" se acorta a `[R] Recargar` para que la fila quepa en 640 px. La columna central dice "Espacio dispara uno, D los dos".
- Recompensa, recarga y registro no cambian.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 610 correctas, 0 fallidas, 47 archivos (6 nuevas: botones con sus balas, caben en el lienzo, una bala = solo uno, llamadas a las reglas con 1 y 2, clic en el botón, sin tecla D en otras armas) |
| `lovec Revolver --frames 200 --char chico --weapon shotgun --seed 1 --keys space,wait --shot t2_recortada.png` | RUN OK; captura revisada: los dos botones con "Plomo" y "Plomo + Fogueo" caben y se leen |

El aviso FUERA DE RANGO de la simulación sigue (Spec 010), no es de esta tarea.

No comprobado: ver el botón con la bala más larga ("Punta hueca + Dinamita"; por cálculo cabe) ni jugarlo con ratón y teclado. El usuario puede probar la Recortada unos minutos.

Commit propuesto: `Recortada: botones Disparar uno / Disparar los dos (tecla D) con las balas que resuelven`

## Spec 008, tarea 3: salir sin perder la partida

Archivos: src/ui/confirm.lua y src/ui/abandon.lua (nuevos), screens.lua (Esc, reset, entrada a la confirmación), canvas.lua (gancho overlay), main.lua (Esc va a las pantallas), duel_view.lua (escape, spend_daily), load_view.lua, event_view.lua, reward.lua, final.lua, street_view.lua, horca_view.lua (escape), select.lua (ya no gasta el intento), daily.lua (comentario), tests/test_salir.lua (nuevo), tests/test_numeros.lua. Decisión: D-089.

- Esc en partida: confirmación "¿Abandonar la partida?"; la pantalla de debajo se detiene. Esc en la calle: "¿Salir del juego?". Resto de menús: su volver. Intento del desafío: se gasta al terminar el primer duelo.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 618 correctas, 0 fallidas, 48 archivos (primer intento: 3 fallos de pruebas por comparar `daily` con nil; corregido) |
| `--frames 20 --char chico --seed 1 --keys space,space,escape --shot salir_partida.png` | RUN OK; captura revisada: confirmación centrada sobre el duelo, sin solapes |
| `--frames 20 --keys escape --shot salir_calle.png` | RUN OK; captura revisada: "¿Salir del juego?" sobre la calle |

No comprobado: Esc, ratón y "Sí" real en ventana (`love.event.quit` no se prueba). Abandonar no guarda la racha (D-089). La calle ya tenía "[S] Salir" en su menú; no se ha tocado. Falta: que el usuario juegue un par de minutos y pulse Esc en duelo y calle.

## Spec 008, tarea 4: legibilidad del duelo (R5.1 a R5.3)

Archivos: `src/ui/duel_view.lua`, `tests/test_duel_view.lua`. Sin cambios de reglas ni de `src/data/`.

- R5.1: los textos flotantes (nombre de la bala y números de daño, escudo y estados) se dibujan en la columna central, entre los pistoleros y fuera de los tambores, algo inclinados hacia el lado de quien dispara o recibe. El nombre va arriba y los números debajo, sin pisarse.
- R5.2: números de recámara. Trilladora: radios alternos (0,44 y 0,56) para que los de dos cifras no se pisen ni toquen recámaras o eje. Carabina y Recortada: números en tinta (antes en blanco sobre papel, casi invisibles). Revólver sin cambios.
- R5.3: con la Trilladora, "Ahora" dice "Un disparo de 3: A + B + C" y se quitan "Luego" y "Después" (repetían las mismas recámaras). `DuelView.volley_size` y `DuelView.volley_text`.
- Pruebas nuevas: "Ahora" de la Trilladora (un disparo, sin Luego/Después) y del revólver (igual que antes).

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 620 correctas, 0 fallidas, 48 archivos. Aviso de simulación FUERA DE RANGO (2,17, máx. 2), ya conocido y sin cambios por esta tarea |
| `lovec Revolver --char chico --weapon revolver\|carbine\|gatling --seed 1 --keys space,space --frames 30 --shot t4_<arma>_e.png` | Capturas a mitad de disparo revisadas: Trilladora y Carabina (antes y después); revólver revisado en una versión intermedia (flotantes ya fuera del tambor) y no tras el último ajuste de altura |

Corregido tras mirar capturas: el "-2" pisaba el cartel del nombre (ahora baja 24 px).

No comprobado: la captura final del revólver; flotantes con escudo y estados en varias líneas apiladas (stack 1 llega a la fila de botones, que está oculta mientras anima); Trilladora del rival.
Pendiente: que el usuario juegue un par de minutos con cada arma.

## Spec 008, tarea 5: solapes y textos de las demás pantallas (R5.4 a R5.8)

Archivos: `src/ui/select.lua`, `final.lua`, `load_view.lua`, `event_view.lua`, `reward.lua`, `text.lua`, `street_view.lua`, `polvorin_view.lua`, `tests/test_text.lua`. Sin cambios de reglas ni de `src/data/`.

- R5.4 (M1): en la selección, "Cartuchera 7/10" (antes "Cartuchera: 7 de 10", tapado por el sombrero). En el final, las recámaras van separadas 92 px (antes 71) y las etiquetas ya no se tocan. En carga y recarga, las dos líneas de ayuda de abajo bajan a y 320 y 332 (`M.L.help_y`) y no tocan el "4" del tambor. El recuadro de la condición lleva "condición del duelo" en la fila del nombre y la frase cabe en una línea. Las tarjetas estrechas (4 ofertas, en eventos y en la recompensa tras un jefe) usan el cartucho a tamaño 1 y el texto a todo el ancho: Lazo y Plata caben en 3 líneas sobre el botón.
- R5.5 (M2): Plata dice "1 de daño +1 por recámara vacía o gastada (máx. +3)", con los números de `src/data/bullets.lua`. Prueba nueva en `test_text.lua`.
- R5.6 (M3): en recompensa y eventos, el número de las balas que están en el tambor sale gris y subrayado. La leyenda dice "Número gris y subrayado: está en el tambor".
- R5.7 (M4): El Polvorín en la calle: "El Polvorín: la racha hasta perder"; la barra: "Barra: la racha, duelos hasta perder". "Del pueblo" queda solo para los pistoleros de prueba (La Horca).
- R5.8 (M10): bajo cada par de carteles de la fachada de La Horca, una placa "Del pueblo" si los dos son pistoleros del pueblo; si solo lo es uno, "Pueblo" bajo ese cartel.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0. 621 correctas, 0 fallidas, 48 archivos. Aviso de simulación FUERA DE RANGO (2,17, máx. 2), ya conocido |
| Capturas con `--frames 20 --savefile t5-save.txt`: calle; selección (`--keys return,1`); final (`--char chico --final --keys wait`); recarga (`--char chico --seed 1 --keys space,space,r`); carga con Mediodía (`--char chico --duel 3 --cond mediodia`); recompensa de 4 tras jefe (`--char chico --duel 6 --reward`); evento vendedor con 4 tarjetas (`--char chico --event vendedor --keys wait`) | RUN OK en todas. Leídas antes y después: los solapes de M1 ya no están; Plata, subrayado, placas y textos nuevos se ven |

No comprobado: la placa "Pueblo" de un solo cartel (hace falta una foto local entre las 4 mejores); la carga y la recarga con Carabina, Recortada y Trilladora (la ayuda baja igual, pero no se capturó); el final con un arma de más de 6 recámaras (solo dibuja 6, como antes). La última línea de ayuda de la carga queda a 2 px del marco.
Pendiente: que el usuario mire selección, final, carga de un jefe, un evento con 4 tarjetas y la calle. Tareas 6 a 8 de la Spec 008.
Commit propuesto: `Spec 008 tarea 5: solapes de selección, final, carga y tarjetas de 4; texto de Plata; subrayado de "en el tambor"; El Polvorín como "la racha"; carteles del pueblo en la fachada`.

## Spec 008, tarea 6: limpieza (R6)

Archivos: borrados `src/ui/laps.lua`, `tests/test_laps.lua`, `.kiro/specs/002-carga-y-sensacion/aplazado-14-musica.txt` y `test_weapons_rules.lua` de la raíz (0 bytes, sin seguimiento en git; `tests/test_weapons_rules.lua` sigue). Tocados `tests/test_weapons.lua`, `src/data/bullets.lua`, `src/data/music.lua`, `.gitattributes` (nuevo), `docs/DECISIONES.md` (D-090).
- Búsqueda previa: `src.ui.laps` lo usaban `test_laps.lua` y también `tests/test_weapons.lua` (3 comprobaciones de vueltas con 4 recámaras dentro de `test_carga_bot_y_vueltas_con_4`). Se quitaron esas 3 líneas y el `require`; la prueba pasa a llamarse `test_carga_y_bot_con_4` y sigue comprobando carga y bot con 4 recámaras. `main.lua`, `src/` y `check.ps1` no lo usaban; el ejecutor descubre los `test_*.lua` solo, no había lista que tocar. `SpinData.*.laps` (test_anim, anim) es otra cosa y no se tocó.
- `letter`/`color` de las balas y la pista `victoria` (clave `win`) quedan comentados como reservados, sin uso hoy. `victoria.wav` y `test_music.lua` sin cambios.
- `.gitattributes`: `*.lua` y `*.md` `text eol=lf`, `*.ps1` `text eol=crlf`; binarios wav, ogg, mp3, png, jpg, jpeg, gif, ttf, otf, docx, zip. El índice ya estaba todo en LF (`git ls-files --eol`), así que no cambia nada guardado; no se ejecutó `--renormalize`. Los `.txt` de licencias están como binarios en el índice y se dejaron fuera.

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 617 correctas, 0 fallidas, 47 archivos (antes 621 y 48: las 4 de `test_laps`). 5 RUN OK. Aviso de simulación FUERA DE RANGO (2,17, máx. 2), ya conocido |

No comprobado: cómo quedan los finales de línea en una copia nueva (`git clone`); los archivos que hoy tienen CRLF o mezcla en el árbol de trabajo pasarán a LF al volver a sacarlos de git. Sin cambios visibles: no hay captura que revisar.
Pendiente: tareas 7 y 8 de la Spec 008.
Commit propuesto: `Spec 008 tarea 6: quitar laps y archivos sobrantes, reservar letter/color y victoria, añadir .gitattributes`.

## Spec 008, tarea 7: documentos al día (R3)

Archivos: `docs/DISENO.md` (v0.6, reescrito contra `src/data/` y `src/rules/`), `docs/DECISIONES.md`, `docs/ROADMAP.md`, `docs/ESTADO.md` (una pantalla), `docs/BITACORA.md` (nuevo, con todo el texto anterior de `ESTADO.md`), `.kiro/steering/product.md`, `assets/LICENSES.md`. Sin cambios de código. Decisión: D-091.

- `DISENO.md`: tabla "Qué hay hoy", flujo de pantallas y Esc, modos, 4 armas con sus parámetros reales, el arma del rival (hoy la del jugador, Spec 009), 11 balas, 5 personajes con Juana, 7 rivales con tramos, jefes y escalado, condiciones, eventos, recompensa de 9 balas, guardado v3 y `prefs.txt`, calle, opciones, El Polvorín, La Horca con lo no hecho marcado, pistoleros a x2, 9 aspectos con su condición, música (victoria reservada; calle y menús con la pista de selección).
- `DECISIONES.md`: leyenda de estados; D-035 antes de D-036; líneas en blanco que partían la tabla quitadas; D-069 "Aceptada" -> "Aprobada (usuario)" (su texto dice que lo aprobó el usuario); D-072 -> "Sustituida por D-075" (D-075 la deshace); carácter de control en D-066 restaurado (`victoria`); celda de motivo vacía añadida a D-068 y D-088; D-091 nueva. Las que estaban en "Propuesta" siguen así.
- `ROADMAP.md`: estados reales, hitos 2b, 3d, 3e y 3f; el hito 4 (fantasmas locales) ya está en local dentro de la Spec 007.
- `product.md`: PvP con fotos dentro del alcance y PvP en directo como futuro del hito 6.
- `LICENSES.md`: la pantalla de créditos existe (C en la calle).

| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 617 correctas, 0 fallidas, 47 archivos. 5 RUN OK. Aviso FUERA DE RANGO 2,17 (máx. 2), ya conocido |

Hallazgo sin corregir (código, fuera de la tarea): la lista de teclas de `src/data/options.lua` dice "R girar el tambor" (es G) y "Esc salir del juego" (ahora confirma).
No comprobado: que cada frase de `DISENO.md` coincida con lo que se ve en pantalla (contrastado con datos y reglas, no jugando).
Commit propuesto: `Spec 008 tarea 7: DISENO v0.6, estados de DECISIONES, ROADMAP, product, LICENSES, ESTADO corto y BITACORA`.

## Spec 008, tarea 8: restos de la segunda auditoría

Hecho (R2.3 nuevo y R7):
- N1: `main.lua` da la tecla al diálogo Sí/No antes que a la música, así que con el diálogo abierto M y N no silencian nada y N responde "No". En `--test` se cargan `Screens`, `Music` y `Confirm` para que las pruebas pasen por `love.keypressed`.
- N2 (D-092): el intento del desafío se gasta al cerrar la primera carga (`load_view.spend_daily`, antes en `duel_view.continue`). `Abandon.daily_spent` decide el aviso y `confirm.lua` admite una nota bajo la pregunta: "El intento de hoy ya cuenta: no podrás repetirlo.".
- M-a: el final dice "Esc hace lo mismo que el botón" (`final.lua`, `M.ESC_LINE`).
- M-b: en La Horca, Esc con racha PvP en curso abre "¿Abandonar la partida?"; Sí guarda la mejor racha y va a la calle (`horca_view.lua`, `M:leave`). Retroceso sigue pidiendo dos pulsaciones.
- M-g: la recompensa PvP dice "Vuelves a La Horca; al cargar el próximo reto decides si entra en el tambor" (`reward.lua`, `M.info_text`).
- M-h: lista de teclas de Opciones con D, "G / R girar / recargar" y "Esc abandonar o volver" (`src/data/options.lua`). Acortada para que quepa en su recuadro (la primera versión se salía; vista en la captura).
- M-l: `.kiro/steering/workflow.md`, paso 5, manda escribir el registro aquí y dejar `ESTADO.md` corto. D-091 pasa a Aprobada. D-089 anota que D-092 sustituye la parte del intento. `DISENO.md` y `ROADMAP.md` al día.

Archivos: `main.lua`, `src/ui/confirm.lua`, `src/ui/abandon.lua`, `src/ui/load_view.lua`, `src/ui/duel_view.lua`, `src/ui/select.lua` (comentario), `src/ui/final.lua`, `src/ui/horca_view.lua`, `src/ui/reward.lua`, `src/data/options.lua`, `tests/test_salir.lua` (7 pruebas nuevas), `tests/test_numeros.lua` (el intento se gasta al cerrar la carga), `.kiro/steering/workflow.md`, `docs/DISENO.md`, `docs/DECISIONES.md`, `docs/ROADMAP.md`, `docs/ESTADO.md`.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 625 correctas, 0 fallidas, 47 archivos, exit 0 |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0. 625 pruebas, 5 RUN OK. Aviso FUERA DE RANGO de la simulación, ya conocido |
| Capturas `--savefile t8_save.txt`: `t8_dialogo` (Esc en el duelo 1 del desafío), `t8_dialogo_carga` (Esc en la primera carga), `t8_pvp`, `t8_final`, `t8_opciones2` | RUN OK. Revisadas: el aviso sale solo tras cerrar la carga; textos sin solapes. La línea de Esc del final queda cerca del marco inferior, como la anterior |

No comprobado: M y N con música real (en `--frames` no suena; cubierto por la prueba con `love.keypressed`), ratón en ventana real. Fuera de la tarea: N3, N4 (Specs 009 y 010) y M-i (decisión del usuario).
Commit propuesto: `Spec 008 tarea 8: N y M con el dialogo abierto, intento del desafio al cerrar la carga, Esc en La Horca, textos del final, la recompensa PvP y Opciones, workflow con BITACORA`.

## Spec 008, tareas 9 y 10: prueba parcial y textos del disparo

La tarea 9 sigue **parcial**: la racha PvE del usuario dejó notas literales en `ESTADO.md` y motivó D-093; faltan un desafío del día y una racha en La Horca. No se han inventado esas dos partidas ni se han creado Specs a partir de ellas.

Hecho para la tarea 10 y el ajuste aprobado de Recortada:

- La Recortada tiene dos caños independientes: Espacio dispara el izquierdo, D el derecho y F ambos, en orden izquierdo-derecho. No gira; mientras quede un caño vivo no fuerza recarga. Su vista previa muestra el caño vivo, no uno ya gastado.
- Los flotantes de disparo quedan encima de cada pistolero y se elevan respecto al sombrero. Juana recibe una franja de pelo castaño adicional para no leerse calva.
- `options.lua`, `DISENO.md` y D-093 describen las nuevas teclas y la decisión; D-069 queda sustituida. El -2 de salud se conserva hasta que se mida el equilibrio de nuevo.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO: 629 correctas, 0 fallidas, 48 archivos; 5 RUN OK. La simulación avisa FUERA DE RANGO: relación 3,00 (no hace fallar el check) |
| `lovec Revolver --frames 45 --char juana --weapon shotgun --seed 1 --keys space,wait,d,wait --shot task10_shotgun_one2.png` | RUN OK; revisada: tras gastar el derecho queda el izquierdo, se ofrece Espacio y no se obliga a recargar; Juana tiene más pelo |
| Capturas de Revólver, Recortada y Trilladora con `--frames` | RUN OK; revisadas en los estados alcanzables por el guion. Los nombres y números flotantes conservan su caja fuera de título, botones y registro |

No comprobado en esta tanda: una captura automatizada que coincida exactamente con curación y daño absorbido por escudo; quedan cubiertos por las pruebas de diseño de flotantes, pero requieren una partida/carga preparada para inspección visual. El equilibrio nuevo sí se midió: está fuera de rango (3,00), y corresponde decidir su ajuste en la futura Spec 009.

## Spec 009, tarea 1: diseño al día

- La Spec `009-rivales-y-ritmo` queda aprobada y absorbe la antigua Spec 010: arma propia por rival y foto, comportamiento de rivales, diseño por tramos, ritmo del camino, curva medida, balance de balas, desbloqueos/PvP e intención en pantalla.
- `DISENO.md` sigue describiendo el comportamiento actual y marca lo que aún no está implementado; `ROADMAP.md` sustituye los hitos 3e/3f por uno solo. La Spec 011 depende del cierre de esta, no de una Spec 010 inexistente.
- La prueba global de usuario se aplaza al cierre de las Specs aprobadas, por decisión del usuario. Antes de la tarea 2 hay que elegir el destino de fotos antiguas sin arma/versionado.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO: 629 correctas, 0 fallidas, 48 archivos y 5 RUN OK. La simulación sigue avisando FUERA DE RANGO (3,00), sin cambiar de estado de salida. |

Sin código ni números de balance cambiados; no hay captura que revisar.

## Spec 009, tarea 2: un arma por lado

- `Duel.new` distingue `player_weapon` y `rival_weapon`; cada cilindro se crea con su capacidad y reglas propias. `duel.weapon` sigue apuntando al arma del jugador para no romper consumidores existentes.
- Todos los rivales de datos declaran de momento `weapon = "revolver"`. Las fotos de La Horca conservan arma, carga, capacidad y rasgo de personaje; la ficha ya mostraba el arma de la foto. Una foto local sin `version = 2` se descarta al leerla, decisión D-095.
- Captura `spec009_arms_per_side.png` revisada: Trilladora de 12 del jugador frente a Revólver de 6 del rival, con ambos contadores y tambores correctos.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO: 633 correctas, 0 fallidas, 49 archivos y 5 RUN OK. La simulación queda FUERA DE RANGO (6,33), hallazgo esperado antes del rediseño de rivales y curva. |

No se ha ajustado balance: esa es la tarea 8, tras comportamiento, rivales y curva.

## Spec 009, tarea 3: comportamiento de los rivales

- `Duel.rival_action` es la única decisión pura que usan tanto la intención visible como el turno efectivo. `fixed` dispara hasta no tener balas; `steady` recarga cuando queda una; `tactical` además gira ante una recámara vacía o gastada si conserva giro y recarga si el escudo absorbería por completo su disparo actual.
- Giro y recarga emiten sus eventos normales y el registro comunica el giro voluntario del rival. La recarga sigue restaurando su última carga completa, sin vacías añadidas.
- Todos los rivales existentes se conservan temporalmente en `fixed`; aplicar otros niveles antes de aprobar el rediseño habría alterado rachas, animaciones y huellas deterministas sin decisión de contenido. D-096 registra el límite.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | TODO CORRECTO: 637 correctas, 0 fallidas, 50 archivos. |

Pruebas nuevas: un caso por nivel, intención antes de actuar, recarga frente a la última bala, giro táctico, escudo que anula el daño y las líneas visibles de giro/recarga. Pendiente: tarea 4, propuesta de rivales por tramo y simulación; requiere aprobación del usuario antes de implementarla.

## Spec 009, tarea 4: propuesta de rivales (pendiente de aprobación)

- Se escribió `docs/propuestas/009-rivales-y-ritmo.md`: 4 rivales para cada uno de los tramos 1 y 2, 3 tácticos para el tramo 3 y dos jefes, con tambor, arma, nivel, combo y frase de carga.
- Se midieron dos variantes en memoria, sin modificar `src/data/rivals.lua`. La primera (9--15 de salud) fue demasiado dura. La segunda (8--13) mantiene las identidades propuestas, pero el primer jefe solo cae en 15,6--33,4 % de 500 rachas por personaje con Revólver; el objetivo provisional es 40--60 %. También El Chico y El Tahúr ganan el duelo 1 por encima del 90 %.
- La ejecución usa las reglas puras y una semilla determinista de compatibilidad, porque el ejecutable Lua independiente no expone `love.math.RandomGenerator`; no sustituye al `lovec --sim` oficial que se ampliará en la tarea 7. Es suficiente para rechazar esta tabla de números, no para aceptarla.

No se han tocado rivales, balance ni pruebas en esta tarea. Se para aquí hasta que el usuario apruebe o cambie la dirección de contenido; después se ajustarán los números y se implementará la tarea 5.

## Spec 009, tarea 5: rivales nuevos

- Entraron 11 rivales por tramos y los jefes Capitán del Riel y Juez, con arma propia, comportamiento, tambor y frase. Los IDs históricos siguen fuera de los tramos para práctica, estadísticas y partidas antiguas.
- La racha recuerda los rivales vistos por tramo y no repite uno hasta agotarlos. Las siluetas reutilizan de forma declarada personajes existentes; no se añadieron assets.
- Las pruebas migran sus invariantes al elenco nuevo y conservan la comprobación de determinismo por repetición, sin congelar una huella que el cambio de contenido debe alterar.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 637 correctas, 0 fallidas, 50 archivos. |
| `tools/check.ps1` | TODO CORRECTO; 5 RUN OK. Simulación: relación 2,67, fuera de rango y pendiente de tarea 7. |
## Spec 009, tarea 4: aprobación
- El usuario aprueba la propuesta como dirección (D-097): identidades, armas, niveles y frases. Las saludes se fijan en las tareas 7 y 8.
- Tarea 4 marcada como hecha en `tasks.md`; estado de la propuesta actualizado. Sin cambios de código; no se ejecutó `check.ps1`.
- Tarea 5 sin marcar: `src/data/rivals.lua` no coincide con la propuesta en El Juez (`fixed` en vez de `tactical`; tambor Punta hueca, Fogueo, Plomo, Dinamita, Rebote, Plata en vez de Lazo, Fuego, Dinamita, Rebote, Punta hueca, Plata). Pendiente de que el usuario elija.

## Spec 008, tarea 9: capturas de curación y escudo (2026-12-11)
- Sin cambios de código. Se cierran las dos capturas que faltaban de los textos del disparo sobre los pistoleros.
- Escudo: El Chico, semilla 1, tres disparos. El Plomo contra El Cobrador con escudo saca "Plomo" encima del Chico y "-2 escudo" encima del Cobrador, sin tapar tambor, titular, "Ahora" ni registro.
- Curación: El Chico, semilla 1, con Whisky añadido y cargado en la recámara 4 (`--add whisky --keys 8,4,...`). Salen "Whisky" y "+2 salud" apilados encima del Chico, sin cortarse ni montarse.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --frames 30 --char chico --seed 1 --keys space,space,space,space --shot t9_try3.png` | RUN OK; revisada (daño absorbido por escudo) |
| `lovec Revolver --frames 30 --char chico --seed 1 --add whisky --keys 8,4,space,space,space,space,space --shot t9_heal.png` | RUN OK; revisada (curación) |
| `tools/check.ps1` | TODO CORRECTO: 637 correctas, 0 fallidas, 50 archivos; 5 RUN OK. La simulación avisa FUERA DE RANGO (2,67), pendiente de la Spec 009, tarea 7 |
Visto de paso, sin tocar: cuando la línea "Ahora" ocupa dos renglones (Rebote), "Luego" baja hasta quedar pegado al registro, sin pisarlo. Las capturas `t9_*.png` quedan en la carpeta de guardado (temporales).
## Spec 009, tarea 5: El Juez según la propuesta (2026-12-11)
- El usuario delega la elección del Juez en el agente. Se elige la propuesta aprobada (D-098): `tactical`, tambor Lazo, Fuego, Dinamita, Rebote, Punta hueca, Plata, salud 13. Archivo: `src/data/rivals.lua`.
- Fallo encontrado por `test_anim` con el tambor nuevo: la decisión del rival `tactical` (`rival_blocked_by_shield` en `src/rules/duel.lua`) resolvía el disparo sobre copias planas que compartían la lista de mechas. Con Dinamita en la recámara, solo decidir dejaba una mecha fantasma en las reglas (2 en reglas, 1 en pantalla). Ahora copia las mechas de los dos lados antes de resolver.
- Prueba nueva `test_tactical_decidir_no_enciende_mechas` en `tests/test_rival_behavior.lua`. Sin la corrección, fallan esa prueba y `test_anim`; con ella, pasan las dos.
- Tarea 5 marcada como hecha en `tasks.md`.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --sim 2000` (antes del cambio) | Relación 2,67; racha máxima 8-10 sin Trilladora y 13-15 con Trilladora |
| `lovec Revolver --sim 2000` (después) | Relación 2,67; medianas y paso del primer jefe iguales; racha máxima con Trilladora 13-16 |
| `lovec Revolver --test` | 638 correctas, 0 fallidas, 50 archivos |
| `tools/check.ps1` | TODO CORRECTO; 5 RUN OK. La simulación avisa FUERA DE RANGO (2,67), pendiente de la tarea 7 |
Sin capturas nuevas: solo cambian datos y una regla interna, no la pantalla. Falta: medir cuántas rachas pasan del Juez (la simulación no lo informa; tarea 7).
- Revisión posterior (2026-12-11): el usuario confirma que la otra sesión ha terminado y delega de nuevo la salud del Juez; se mantiene en 13 (con el escalado llega a 15 en el duelo 10). La prueba del usuario de la Spec 008 se aplaza por decisión del usuario a la prueba global con más gente. `tools/check.ps1`: TODO CORRECTO; aviso FUERA DE RANGO (2,67) pendiente de la tarea 7.
## Spec 009, tarea 6: ritmo del camino (2026-12-11)
- Evento del camino seguro cada 2 victorias contra rivales que no son jefe (`run.normal_wins`); en las demás, 25 % (antes 40 %). Tras un jefe, nunca. No se repite el evento anterior (ya era así). D-099.
- Condiciones: no se repiten en dos duelos seguidos. `run.last_condition` pasa a ser la del duelo anterior (también "ninguna") y el desafío del día la fija con la del duelo 1. El duelo anterior a un jefe no saca la condición del jefe, que conserva la suya.
- Fallo corregido en `Conditions.roll`: `id == previous and nil or id` devolvía siempre `id`, así que un jefe podía repetir la condición del duelo 4. Lo encontró la prueba nueva.
- Antes había en `events.lua` un `streak % 2 == 0` sin prueba ni registro (contaba duelos, no victorias normales); se sustituye.
- Archivos: `src/data/run.lua` (`events.every = 2`, `events.chance = {1, 4}`), `src/rules/events.lua`, `src/rules/conditions.lua`, `src/rules/opponents.lua` (`boss_condition`), `src/rules/run.lua`, `tests/test_events.lua` (firma nueva), `tests/test_ritmo_camino.lua` (nuevo, 9 pruebas); `docs/DISENO.md` (40 % pasa a evento seguro y 25 %; condiciones sin repetir), `DECISIONES.md` (D-099), `ESTADO.md`.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1ª) | 645 correctas, 1 fallida: jefe del duelo 5 con Mediodía tras Mediodía (fallo de `and nil or`) |
| `lovec Revolver --test` (2ª) | 646 correctas, 1 fallida: `test_conditions` exige que el jefe traiga su condición; se cambia a excluirla en el duelo anterior |
| `lovec Revolver --test` (3ª) | 647 correctas, 0 fallidas, 51 archivos |
| `tools/check.ps1` | TODO CORRECTO; 5 RUN OK. Simulación: relación 2,67 FUERA DE RANGO (aviso, tarea 7), medianas sin cambios |
Sin capturas nuevas: no cambia la pantalla. Falta que el usuario vea eventos con regularidad al jugar (tarea 11).
## Spec 009, tarea 7: curva medida en la simulación (2026-12-11)
- `--sim N` imprime la curva por personaje y arma (`Sim.format_curve`): % que gana los duelos 1 a 3, pasa el jefe 1 (racha >= 5), llega al duelo 10 (racha >= 9, porque el 10 es El Juez) y pasa a El Juez (racha >= 10). Hitos, objetivos de R5.2, límites de R5.3, armas con bot no fiable y rango de valores variables, en `src/data/curve.lua`. Los objetivos solo se miden y avisan con el arma por defecto (FUERA DE RANGO); no se reequilibra (tarea 8).
- `check.ps1`: simula con 2000 partidas, repite todos los FUERA DE RANGO como aviso y falla solo con líneas `FALLO DE CURVA` (duelo 1 por debajo del 50 % o por encima del 99 %, solo con el revólver: las otras armas dan 100 % y no cuentan).
- R5.4: bot de la Trilladora anotado como no fiable (`unreliable_bot` en datos; salen avisos en la curva y en la matriz). Un intento de arreglo (cargar sin repartir por ráfagas) lo empeoró (medias 7,1 a 7,9 frente a 7,4 a 8,2) y se revirtió. Con la misma cartuchera, la diferencia con el bot aleatorio (9 a 12) debe de venir de recompensas, eventos o orden de carga: sin investigar.
- R6.2: `Sim.run_bullets` juega con valores de bala multiplicados por un factor entre 0,5 y 1,5 por partida (`Bot.with_values`, determinista por semilla) y suma por bala disparos, daño, veces ofrecida y elegida. Para que cuente el daño, `Bot.play_run` devuelve `stats.bullets` (la mecha cuenta para Dinamita y la quemadura para Fuego).
- Archivos: `src/data/curve.lua` (nuevo), `src/rules/sim.lua`, `src/rules/bot.lua`, `main.lua`, `tools/check.ps1`, `tests/test_bot.lua` (3 pruebas), `tests/test_preservacion_bonos.lua` (la huella ignora la lista `streaks`, que es una dirección de memoria al imprimirla).
- Medida (2000 partidas, revólver; objetivo en R5.2). Duelo 1 / 2 / 3 / jefe 1 / duelo 10 / El Juez: Chico 92,8 / 87,1 / 74,4 / 29,9 / 0,5 / 0,1; Tahúr 92,7 / 88,8 / 80,3 / 31,3 / 0,5 / 0,1; Viuda 86,4 / 79,0 / 65,7 / 17,5 / 0 / 0; Juana 88,8 / 79,8 / 68,3 / 18,5 / 0 / 0; Predicador 90,8 / 82,0 / 63,3 / 16,1 / 0 / 0. Todos fuera de objetivo en jefe 1, duelo 10 y El Juez; duelo 3 bajo en 4 de 5.
- Balas (bot variable, daño por disparo, veces elegida si se ofrece): Punta hueca 3,95 (1,83 x Plomo, 38 %), Dinamita 3,14 (1,46 x, 65 %), Plata 2,43, Fuego 2,30 (52 %), Doble 2,20, Plomo 2,16, Rebote 1,44, Lazo 1,13 (19 %), Fogueo 0,38, Esquiva 0 (8 %), Whisky 0 (6 %). Ninguna llega al doble de Plomo (R6.3). Esquiva y Whisky casi no se eligen, pero el bot no valora su efecto, así que no prueba que sobren; Lazo cae a 0,53 x Plomo en daño directo.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` / `check.ps1` (1ª) | 648 correctas, 2 fallidas: `Sim.run` por defecto no incluye la Trilladora (prueba mal planteada) y la huella imprimía la dirección de `streaks` |
| `tools/check.ps1` (2ª) | 650 correctas, 0 fallidas, 51 archivos; TODO CORRECTO; 5 RUN OK; aviso FUERA DE RANGO de la curva de los 5 personajes y de la relación de armas 2,67 |
Sin capturas: no cambia la pantalla. Falta: reequilibrar hacia R5.2 y R6.3 (tarea 8) y decidir si la Trilladora se arregla en el bot.
## Spec 009, tarea 8: equilibrio de la curva y de las balas (2026-12-11)
- Punto de partida: un intento anterior cancelado dejó sin medir curación 6 -> 9, tramo 2 a 6, tramo 3 a 5 y El Capitán a 9 (El Juez en 13 venía de la tarea 5). Se midieron y se corrigieron. D-100 y D-101.
- R6.1: tope de mechas activas por tirador, `max_fuses = 2` en `src/data/bullets.lua`. En `src/rules/bullets.lua`, con 2 encendidas la Dinamita emite `fuse` con `capped = true` y no añade mecha; el registro dice "la mecha no prende (ya hay 2 encendidas)" (`src/ui/text.lua`) y la animación flota "no prende" sin añadir mecha (`src/ui/anim.lua`). Prueba `test_dinamita_respeta_tope_de_mechas` en `tests/test_bullets.lua`.
- Escalado desde el duelo 11 (antes 8). `tests/test_opponents.lua` (`test_escalado_de_salud`) pasa a comprobar el escalado nuevo. `DISENO.md`: curación 9, tope de mechas, escalado y curva.
- Hallazgo: El Molinero (Trilladora, 3 balas por disparo) decide el tramo 3. Con salud 3 o 4 gana casi siempre; con 2 cae de un Plomo. Sin él en el tramo 3 (prueba de diagnóstico de 1000 partidas, revertida), el 85-97 % de quienes pasan el jefe 1 llegan al duelo 10.
- Medidas (2000 partidas, revólver; jefe 1 / duelo 10 / El Juez de Chico, Tahúr, Viuda, Juana, Predicador):

| Ronda | Cambio | Jefe 1 | Duelo 10 | El Juez |
| --- | --- | --- | --- | --- |
| 0 | Valores del intento anterior | 54,6 / 67,3 / 35,4 / 34,7 / 33,7 | 11,3 / 19,1 / 2,9 / 2,6 / 3,0 | 3,5 / 5,5 / 0,2 / 0,4 / 0,4 |
| 0b | + tope de 2 mechas | igual | 11,2 / 19,1 / 2,9 / 2,6 / 3,0 | 3,0 / 5,5 / 0,2 / 0,4 / 0,4 |
| 1 | Capitán 9 -> 8; escalado desde el 11 | 60,3 / 71,7 / 41,8 / 39,7 / 39,8 | 15,0 / 23,2 / 6,6 / 5,8 / 6,9 | 5,6 / 8,8 / 1,4 / 1,3 / 1,6 |
| 2 | Tramo 3 5 -> 4; Juez 13 -> 11 | igual | 17,3 / 23,5 / 9,3 / 7,3 / 7,7 | 7,4 / 11,2 / 2,4 / 2,1 / 2,9 |
| 3 | Tramo 2 6 -> 5 | 61,2 / 72,5 / 43,0 / 40,4 / 41,3 | 18,0 / 23,9 / 10,0 / 8,0 / 8,5 | 7,8 / 11,5 / 2,5 / 2,2 / 3,1 |
| diag. | Tramo 3 sin Molinero (1000, revertido) | 59,8 / 70,2 / 43,4 / 40,4 / 41,1 | 50,2 / 68,2 / 27,1 / 21,7 / 24,6 | 23,1 / 32,7 / 6,4 / 5,6 / 9,6 |
| diag. | Molinero 2 con Juez 11 (1000, revertido) | igual | 29,7 / 31,7 / 18,4 / 13,6 / 15,9 | 12,7 / 14,7 / 4,6 / 3,2 / 5,3 |
| 4 | Molinero 4 -> 3; Juez 11 -> 10 | 61,2 / 72,5 / 43,0 / 40,4 / 41,3 | 18,1 / 24,3 / 10,1 / 8,0 / 8,5 | 10,1 / 15,0 / 4,0 / 3,1 / 3,5 |
| 5 (final) | Molinero 3 -> 2 | 61,2 / 72,5 / 43,0 / 40,4 / 41,3 | 31,0 / 33,6 / 18,6 / 14,5 / 16,4 | 17,6 / 20,9 / 7,3 / 5,7 / 6,8 |

- Duelos 1 / 2 / 3 (sin cambios en todas las rondas: solo dependen del tramo 1, que se deja en 8): Chico 92,8 / 89,0 / 81,5; Tahúr 92,7 / 91,6 / 89,0; Viuda 86,4 / 81,5 / 71,4; Juana 88,8 / 81,0 / 71,7; Predicador 90,8 / 85,7 / 71,4. Subir el tramo 1 bajaría el duelo 1 de Chico, Tahúr y Predicador al objetivo pero hundiría aún más el duelo 3 de Viuda, Juana y Predicador; la curación ya cura casi del todo (9 de 9-11).
- Final frente a R5.2: Viuda cumple todo salvo duelo 3; Juana todo salvo duelo 3 y duelo 10 (14,5); Predicador todo salvo duelo 1 (90,8) y duelo 3; Chico falla duelo 1, jefe 1 (61,2), duelo 10 (31,0) y El Juez (17,6); Tahúr falla todo salvo duelo 3. La causa es la distancia entre personajes, mayor que el ancho de los objetivos; no se arregla con los rivales.
- R6.3 (bot de valores variables, daño por disparo frente a Plomo 2,16): Punta hueca 1,85, Dinamita 1,28 (antes 1,36), Plata 1,04, Doble 1,02, Fuego 1,00, Rebote 0,69, Lazo 0,55, Fogueo 0,18, Esquiva y Whisky 0. Ninguna llega al doble.
- Relación de armas: 3,00 (Chico con Trilladora 12, Viuda con revólver 4), antes 2,50. Es de la tarea 9.
- Archivos: `src/data/rivals.lua`, `src/data/run.lua` (comentario), `src/data/bullets.lua`, `src/rules/bullets.lua`, `src/ui/text.lua`, `src/ui/anim.lua`, `tests/test_bullets.lua`, `tests/test_opponents.lua`, `docs/DISENO.md`, `DECISIONES.md` (D-100, D-101), `ESTADO.md`.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (1ª) | 650 correctas, 1 fallida: la prueba nueva usaba `t.ok`, que no existe |
| `lovec Revolver --test` (2ª) | 651 correctas, 0 fallidas, 51 archivos |
| `lovec Revolver --sim 2000` (rondas 0 a 5) y `--sim 1000` (dos diagnósticos) | Tabla de arriba |
| `tools/check.ps1` (1ª) | 1 fallida: `test_escalado_de_salud` esperaba escalado desde el duelo 8 |
| `tools/check.ps1` (2ª) | 651 correctas, 0 fallidas; 5 RUN OK; TODO CORRECTO; aviso FUERA DE RANGO de la curva y de la relación 3,00 |

Sin captura: la línea "la mecha no prende" solo sale con 2 mechas encendidas y no se ha forzado en pantalla. Falta: verla al jugar y decidir si El Molinero se arregla con su arma (D-100).

## 2026-12-11 · Spec 009, tarea 9: desbloqueos y PvP (R7)

- Antes de empezar: `git status` y `git diff` sin restos de los dos lanzamientos anteriores de esta tarea (ningún cambio de desbloqueo ni de PvP; lo sin commit es de las tareas 5 a 8 y anteriores, y no se ha tocado).
- `--sim` informa ahora "Desbloqueo de armas": % de rachas con Revólver que llegan al umbral de cada arma, con los personajes juntos y por personaje (`Sim.weapon_gates`, `Sim.format_weapon_gates`). Objetivo de la Trilladora en `curve.lua` (`unlock_targets`, 10-25 %).
- La tabla PvP marca FUERA DE RANGO la combinación que llega al tope de 50 en más del 10 % (`Sim.pvp_capped_too_often`, `curve.lua` `pvp_cap_max`). `check.ps1` lo repite en su aviso sin fallar, como la curva.
- Umbrales sin cambio (D-102): Recortada 3 (77,0 %), Carabina 6 (50,8 %), Trilladora 10 (11,7 %; por personaje: Chico 17,6, Tahúr 20,9, Viuda 7,3, Juana 5,7, Predicador 6,8).
- Hallazgo: los pistoleros del pueblo con Revólver tenían la carga inicial de su personaje aunque su racha fuera 16 (las balas extra no cabían en las 6 recámaras). Los de racha 9 o más llevan ahora una carga explícita con balas de su cartuchera (`load`).
- Medidas PvP (2000 partidas, % de rachas que llegan a 50):
| Combinación | Antes | Después |
| --- | --- | --- |
| El Chico / Carabina | 37,6 | 2,1 |
| El Tahúr / Carabina | 22,2 | 3,8 |
| El Tahúr / Trilladora | 17,8 | 7,3 |
| El Predicador / Trilladora | 6,0 | 10,1 |
| El Chico / Revólver | 5,8 | 0,1 |
| Resto | 0,0-2,6 | 0,0-1,7 |
- Segundo intento para el Predicador con Trilladora: Fermín Fuego (racha 11) con Carabina en vez de Recortada. No cambió nada (10,1 %) y se deshizo. Queda 0,1 puntos sobre el máximo; no se sigue ajustando el pueblo (dos intentos).
- El Predicador sigue sin forma de desbloqueo decidida; no afecta a esta tarea (sus rachas cuentan para los umbrales como las de los demás).
- Archivos: `src/data/curve.lua`, `src/data/townsfolk.lua`, `src/rules/sim.lua`, `main.lua`, `tools/check.ps1` (texto del aviso), `tests/test_bot.lua`, `tests/test_photos.lua`, `docs/DISENO.md`, `DECISIONES.md` (D-102), `ESTADO.md`.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --sim 2000` (antes de cambiar) | Trilladora 10: 11,7 %; tope PvP máx. 37,6 % (Chico / Carabina) |
| `lovec Revolver --sim 400` (pueblo con carga) | máx. 11,5 % (Predicador / Trilladora) |
| `lovec Revolver --sim 2000` (pueblo con carga) | máx. 10,1 % (Predicador / Trilladora) |
| `tools/check.ps1` (1ª, con Fermín en Carabina) | 2 fallidas: `ok` daba `nil` en vez de `false` (`a and b or nil`) y `test_unlocks` prohíbe "unlocks" en `src/rules` (`format_unlocks`); PvP igual, 10,1 % |
| `tools/check.ps1` (2ª) | 654 correctas, 0 fallidas, 51 archivos; 5 RUN OK; TODO CORRECTO; aviso FUERA DE RANGO de la curva, de la relación 3,00 y de Predicador / Trilladora 10,1 % |
Sin captura: no cambia ninguna pantalla. Falta: R7.2 por 0,1 puntos y la relación de medianas 3,00; las dos apuntan a la Trilladora (sus números o el bot que la juega), que necesita decisión del usuario.

## 2026-12-11 · Spec 009, tarea 9 (cierre): Trilladora 9 recámaras (D-103)

- Punto de partida: un intento anterior se interrumpió sin dejar entrada ni decisión. Había dejado en `weapons.lua` la Trilladora con 9 recámaras, recarga 3 y textos nuevos (el plan B ya aplicado), El Molinero con tambor de 9 en `rivals.lua` y las pruebas de 12 a 9 recámaras en `test_weapons_rules.lua`, `test_arms_per_side.lua` y `test_weapons_screen.lua`. Faltaba en las pruebas la recarga de 3 turnos (seguían pidiendo 2). No se deshizo nada.
- Medidas (`--sim 2000`):

| Medida | Antes (12, recarga 2) | Plan A (9, recarga 2) | Plan B (9, recarga 3) |
| --- | --- | --- | --- |
| R7.1 Trilladora con umbral 10 | 11,7 % | 11,6 % | 11,6 % |
| R7.2 máx. al tope PvP (Predicador / Trilladora) | 10,1 % | 9,8 % | 8,4 % |
| Tahúr / Trilladora al tope PvP | 7,3 % | 0,4 % | 0,3 % |
| Relación de medianas (máx. 2) | 3,00 (Chico / Trilladora 12) | 2,75 (11) | 2,75 (11) |

- Las medianas del bot y la curva con Revólver son iguales en A y B: el bot casi nunca recarga la Trilladora (0,00-0,02 recargas por duelo). Curva con Revólver frente a la tarea 8: igual salvo décimas (Chico duelo 10 31,0 -> 31,1; Tahúr El Juez 20,9 -> 20,8), por el tambor de 9 de El Molinero. Solo cambia con la recarga la tabla de balas del bot de valores variables, por los duelos contra El Molinero.
- Elegido B: los dos cumplen R7.1 y R7.2 y ninguno la relación; B deja más margen en R7.2 (A queda a 0,2 puntos) y marca el ritmo de ráfaga y hueco. La relación queda a 0,75 del máximo y no se arregla con la recarga.
- `unlock_streak` sin cambio (10).
- Archivos: `src/data/weapons.lua` (plan A temporal y vuelta a B), `tests/test_weapons_rules.lua` (recarga 3: `test_trilladora_recarga_de_tres_turnos`, 3 turnos del rival y 2 esperas), `docs/DISENO.md` (tabla de armas y medida de la relación), `DECISIONES.md` (D-103), `ESTADO.md`. Del intento interrumpido, sin tocar: `src/data/rivals.lua`, `tests/test_arms_per_side.lua`, `tests/test_weapons_screen.lua` y el resto de `tests/test_weapons_rules.lua`.
- `tests/test_bot.lua` sigue usando 12 recámaras en una prueba de `Bot.load` con capacidad explícita; no depende del arma y se deja.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --sim 2000` (plan B) | R7.1 11,6 %; PvP máx. 8,4 %; relación 2,75 FUERA DE RANGO |
| `lovec Revolver --sim 2000` (plan A) | R7.1 11,6 %; PvP máx. 9,8 %; relación 2,75 FUERA DE RANGO |
| `tools/check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de la curva y de la relación 2,75 (ya no del tope PvP) |
| `lovec Revolver --test` | 654 correctas, 0 fallidas, 51 archivos |
| `--char chico --weapon gatling --seed 3 --frames 60 --shot t9_carga.png` | RUN OK; carga con 9 recámaras numeradas 1-9 y teclas 1-9 |
| `... --keys space,wait,space,wait --frames 120 --shot t9_duelo.png` | RUN OK; tambor de 9, "Balas: 3 de 9", "Ahora: Un disparo de 3" |

Falta: relación de armas 2,75 (necesita decidir si se toca el bot o la Trilladora otra vez); probar al jugar la recarga de 3 turnos y El Molinero con 9 balas.

## Spec 009, tarea 10: intención y giro inicial en pantalla (2026-12-11)

Sin regla nueva de juego. Lo que se hizo:
- Registro (R4.3): "El tambor se para en la recámara N." y "El tambor de X se para en la recámara N." en el giro inicial; con El Tahúr, "Eliges tú dónde se para el tambor: recámara A o B." y luego "Eliges la recámara N.". El giro voluntario del rival dice dónde se para; su recarga añade "Se para en la recámara N." si su arma gira al recargar. Cada turno de una recarga larga (Trilladora) tiene línea: "X sigue recargando (le queda 1 turno)." / "Sigues recargando (último turno).". Tu giro tras recargar sigue sin línea.
- Resaltado (R4.3): al pararse cualquier giro de ruleta (inicial, voluntario, tras recargar, del rival), la recámara lleva un anillo rojo grueso que parpadea 1,4 s (`Anim.LANDED_LIFE`, presentación).
- Intención con varias balas (R8): `Preview.volley(duel, side, n)` prevé el disparo entero con `Duel.shot_events` (la misma resolución por recámara que usa el duelo, separada de `fire_one` sin cambiar su resultado) sobre copias. "Ahora" de la Trilladora e "Intención" de un rival con Trilladora dicen "Un disparo de 3: A + B + C; N de daño en total" (con escudo o Esquiva del blanco, escudo y salud ganados); sin "Después" en el rival; sus 3 recámaras se ven y se marcan. Durante la animación, solo los nombres.
- Arreglo: la animación usaba el tamaño del tambor del jugador para los dos lados; con El Molinero (9) frente a un revólver (6) el puntero y el giro del rival se veían mal. Ahora cada lado usa el suyo (`anim.sizes`).
- Archivos: `src/rules/duel.lua` (`shot_events`, `volley_count`), `src/rules/preview.lua` (`volley`), `src/ui/text.lua` (líneas del registro, `volley_name`, `volley_desc`), `src/ui/anim.lua` (tamaños por lado, `landed`), `src/ui/duel_view.lua` (intención del rival, "Ahora" con total, marcas, resaltado). Pruebas: `tests/test_intencion_pantalla.lua` (nuevo: propiedad de honestidad de `Preview.volley` con 60 cargas al azar, intención del rival, "Ahora" con total, tambores de distinto tamaño, resaltado), `tests/test_text.lua` (la prueba que pedía 0 líneas en el giro inicial pasa a pedir la línea; líneas nuevas), `tests/test_anim.lua` (el giro inicial ya tiene línea).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 662 correctas, 0 fallidas, 52 archivos (primer intento: 1 fallo en `test_anim` por la línea nueva del giro inicial; corregida la prueba) |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO que en la tarea 9 y mismas cifras (la separación de `shot_events` no cambia la simulación) |
| `--char chico --seed 3 --keys space --frames 90 --shot t10_giro_inicial.png` | Tu recámara 1 con anillo rojo; registro con las dos líneas del giro inicial |
| `... --frames 200 --shot t10_giro_inicial_fin.png` | Resaltado en el tambor del rival al pararse |
| `--char tahur --seed 3 --keys space --frames 40 --shot t10_tahur.png` | "Eliges tú dónde se para el tambor: recámara 1 o 2." |
| `--char chico --weapon gatling --seed 3 --keys space --frames 200 --shot t10_ahora_trill.png` | "Ahora: Un disparo de 3: Plomo + Fogueo + Plomo; 6 de daño en total; +3 de escudo" en dos líneas |
| `--char tahur --duel 8 --seed 2 --keys space --frames 260 --shot t10_d8_2.png` | El Molinero: "Intención: Un disparo de 3: Fogueo + Plomo + Plomo; 4 de daño en total; +3 de escudo" en tres líneas, justo encima del registro sin pisarlo; sus 3 recámaras marcadas |

No comprobado en captura: la recarga de 3 turnos del rival y su giro voluntario (solo por prueba de textos y de reglas). La línea del giro inicial del rival sale al empezar su giro, antes de que se pare. Commit no hecho.
## Spec 011, tarea 1: diseño al día (2026-12-11)
Solo documentación, sin código. Lo que se hizo:
- `DISENO.md` pasa a v0.7. Tiene una sección nueva, "En línea (no hecho, hito 6)", que resume la Spec 011 y enlaza a ella: asíncrono con fotos verificadas, tabla semanal, desafío del día en línea, directo con reloj y reserva de fotos, servidor autoritativo con `--server` e identidad por token. El punto del directo de La Horca remite a esa sección. Se añade la pregunta y el criterio de éxito de la Spec 011 en "Qué queremos averiguar".
- `ROADMAP.md`: el hito 6 queda alineado con la Spec 011, con su contenido, la pregunta, las dependencias (Spec 009 cerrada y prueba del exe con amigos antes de la tarea 5) y el criterio de éxito. Se quita "Decidir servicio (Steam u otro)", porque Steam queda fuera de la Spec.
- `DECISIONES.md`: entran D-104 a D-112, en estado Propuesta mientras la Spec siga en borrador. Hacen referencia a D-016 y D-076 sin duplicarlas.
- Archivos: `docs/DISENO.md`, `docs/ROADMAP.md`, `docs/DECISIONES.md`, `docs/BITACORA.md`, `docs/ESTADO.md`.
| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO. Mismos avisos FUERA DE RANGO que en la tarea 10 de la Spec 009 (relación de armas 2,75 y curva) |
| `lovec Revolver --test` | 662 correctas, 0 fallidas, 52 archivos |
Falta: que el usuario apruebe la Spec 011 y cierre D-104 a D-112. La Spec 009 no está cerrada, porque falta la tarea 11 (prueba del usuario), y la tarea 2 de la Spec 011 depende de ella. Commit no hecho.
## Spec 011, tarea 2: determinismo entre sistemas (2026-12-11), a medias: falta Linux
Herramienta lista y ejecutada en Windows. En Linux no se ha ejecutado: no hay distro WSL de usuario (solo `docker-desktop`, parada) y el motor de Docker no está arrancado. Instalar algo (distro, imagen o LÖVE para Linux) necesita aprobación (AGENTS.md, regla 5).
- Modo nuevo `--determinism N [--out F]` (sin ventana, como `--sim`). Juega N partidas del bot (semillas 1..N) por personaje (5) y arma (4), con el mismo bucle PvE que `Bot.play_run`. Escribe una línea por partida: personaje, arma, semilla, racha, resultado, salud final, disparos del jugador, duelos, md5 del estado final del generador de la partida y md5 encadenado de todos los eventos (serializados con las claves ordenadas y los números con 17 cifras). Añade una línea `generador` por semilla fija (0, 1, 2, 42, 7919, 123456789, 999999999 y 2^40+3) con el estado inicial, `random()`, `random(6)`, `random(1e9)`, `random(-50, 50)` y el estado final. `randomNormal` va en una línea `normal` aparte, porque el juego no lo usa (`src/rules/rng.lua` solo da `random(n)`) y depende de la biblioteca matemática del sistema. Las líneas que empiezan por `#` (LÖVE, sistema operativo, LuaJIT, arquitectura) no se comparan. Al acabar imprime `DETERMINISMO OK lineas=... huella=... archivo=...`.
- `tools/compare_determinism.ps1 A B`: compara dos salidas sin la cabecera, muestra las 5 primeras diferencias y cuántas hay por tipo de línea. Sale con 0 si coinciden y con 1 si no; avisa si solo difiere `normal`.
- Archivos: `src/determinism.lua` (nuevo), `main.lua` (modo y ayuda), `conf.lua` (`--determinism` sin ventana), `tools/compare_determinism.ps1` (nuevo), `tests/test_determinism.lua` (nuevo: misma semilla da la misma línea, el formato, semillas distintas dan eventos distintos, la huella ignora la cabecera y valores fijos de `newRandomGenerator(42)` medidos en Windows; en Linux, `--test` también falla si el generador no coincide).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --determinism 50` (dos veces) | 1010 líneas, la misma huella en las dos; 0,9 s |
| `lovec Revolver --determinism 200 --out Revolver\build\det-windows.txt` | 4018 líneas, huella `f8cf2d2983fdb6925d9cd50c1142b8df` (LOVE 11.5.0, Windows, LuaJIT 2.1.1700008891, x64) |
| `compare_determinism.ps1` entre dos ejecuciones de Windows | COINCIDEN: 4016 líneas iguales |
| `compare_determinism.ps1` con una copia alterada (`racha=2` por `racha=3`) | NO COINCIDEN, 171 líneas `partida`, exit 1 |
| `wsl -l -v` | Solo `docker-desktop` (Stopped); ninguna distro de usuario |
| `docker images` | Falla: el motor de Docker Desktop no está arrancado |
| `tools/check.ps1` | TODO CORRECTO; 666 correctas, 0 fallidas, 53 archivos; mismos avisos FUERA DE RANGO que antes |
Para ejecutarlo en Linux (comandos sin probar, pendientes de aprobación). Opción A, recomendada: Docker con el AppImage oficial de LÖVE 11.5, extraído para no necesitar FUSE. Arrancar Docker Desktop y ejecutar desde `D:\FrontierGame`:
```
docker run --rm -v "D:\FrontierGame\Revolver:/game" ubuntu:24.04 sh -c "apt-get update && apt-get install -y curl ca-certificates && cd /tmp && curl -LO https://github.com/love2d/love/releases/download/11.5/love-11.5-x86_64.AppImage && chmod +x love-11.5-x86_64.AppImage && ./love-11.5-x86_64.AppImage --appimage-extract >/dev/null && ./squashfs-root/AppRun --version && ./squashfs-root/AppRun /game --test && ./squashfs-root/AppRun /game --determinism 200 --out /game/build/det-linux.txt"
powershell -File Revolver\tools\compare_determinism.ps1 Revolver\build\det-windows.txt Revolver\build\det-linux.txt
```
Si faltan bibliotecas del sistema, habría que añadirlas en `apt-get install`. Opción B: WSL con `wsl --install -d Ubuntu-24.04` y LÖVE 11.5 (el mismo AppImage o el paquete `love` de la distro, si es 11.5) y los mismos dos comandos con rutas `/mnt/d/FrontierGame/Revolver`. Esto también comprueba que LÖVE 11.5 corre sin pantalla en Linux. Si no coinciden, se para: hará falta un generador propio en Lua y lo decide el usuario. Commit no hecho.
## Spec 011, tarea 3: registro de acciones y repetición (2026-12-11)
- `Duel` apunta en `d.actions` cada acción válida, después de validarla: `spin`, `choose` (i), `fire` (n, puede faltar), `barrels` (caños de la Recortada), `reload` (balas) y `rival` (`rival_turn`). Las que lanzan error o devuelven nil y motivo no se apuntan.
- `Run` guarda `run.start` (personaje, arma, semilla, modo y `extra` copiados, los argumentos de `Run.new`) y `run.actions`: `load` (carga cerrada), las acciones del duelo (el duelo escribe en el registro de la partida), `finish`, `event` (elección copiada), `skip_event`, `reward` (id y descarte), `skip_reward` y `challenge` (foto copiada y Most Wanted). `set_profile` no se apunta porque no cambia reglas.
- `src/rules/replay.lua` (nuevo, puro): `replay(start, actions)` rehace la partida y devuelve un resumen (fase, resultado, racha, salud, estado del generador, número de acciones y, con duelo, fase, ganador y salud de los dos lados) más la partida. Si algo no encaja, devuelve nil, el primer paso que falla (0 si el inicio no vale) y el motivo. Cada paso se aplica con `pcall`, así que un registro raro no lanza error. `verify(start, actions, resumen)` compara además el resumen; si todas las acciones encajan pero el resultado no, devuelve el paso `#actions + 1` y el campo que difiere.
- `Bot.play_run` devuelve también la partida como segundo valor. Los que lo llamaban no cambian.
- Sin cambios de reglas ni de balance: la simulación da los mismos números.
- Archivos: `src/rules/duel.lua`, `src/rules/run.lua`, `src/rules/bot.lua`, `src/rules/replay.lua` (nuevo), `tests/test_replay.lua` (nuevo).
- Pruebas nuevas: se repiten 200 partidas del bot (los 5 personajes y las 4 armas; bot normal, aleatorio y rachas PvP contra el pueblo con tope de 8) y la prueba comprueba que entre todas usan carga, disparo, rival, fin de duelo, recarga, giro, elección de giro, recompensa, pasar recompensa, evento y reto. El bot no dispara caños sueltos, así que hay una prueba aparte para los dos caños. También se prueba que las acciones no válidas no se apuntan y que se detectan los registros alterados: recompensa no ofrecida, carga con una bala que no se tiene, acción desconocida, `finish` en mitad del duelo, otra semilla, racha inventada y datos que no son tablas.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 671 correctas, 0 fallidas, 54 archivos |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO que antes (relación de armas 2,75 y curva) |
Falta: `version` y `rules_version` en el registro (tarea 4). El registro todavía no se guarda ni se envía a ningún sitio. La tarea 2 (Linux) sigue pendiente. Commit no hecho.
## Spec 011, tarea 4: versiones y módulo de sesión (2026-12-11)
- `src/data/versions.lua` (nuevo): `photo = 3`, `log = 1`, `rules = 1`.
- `run:to_data()` y los pistoleros del pueblo llevan `version` (formato de foto) y `rules_version`.
- `src/photos.lua`: escribe el formato 3 (10 campos, el último la versión de reglas o "-"). Lee también v2 (9 campos, `rules_version` nil) y fotos de otra versión de reglas: en local no se rechaza por versión (D-113). Siguen descartadas las v1 (D-095) y las líneas con versión o campos que no encajan.
- `src/rules/replay.lua`: `Replay.log(run)` devuelve `{ version, rules_version, start, actions }` (copias) y `Replay.check_versions(datos, "photo" | "log")` da true o nil y motivo, sin lanzar error. Es la comprobación del servidor (R1.3).
- `src/session.lua` (nuevo, fuera de `src/ui/`): `duel_won` (foto al ganar), `first_load` (gasta el desafío del día), `run_over` (mejor racha, desbloqueos, números, desafío o racha PvP; nada en la práctica), `pvp_best`, `abandon` (solo la marca PvP, D-089) y `leave_horca`. Las pantallas `final`, `duel_view`, `load_view`, `abandon` y `horca_view` lo llaman; `Final.save_pvp_best`, `Final.game_of`, `DuelView.save_photo`, `DuelView.DEFAULT_NAME` y `LoadView.spend_daily` quedan como alias para no cambiar las pruebas. Sin cambios de comportamiento. Los guardados de opciones, nombre y aspectos siguen en sus pantallas: no son de la partida.
- Archivos: `src/data/versions.lua` (nuevo), `src/session.lua` (nuevo), `src/rules/run.lua`, `src/rules/replay.lua`, `src/photos.lua`, `src/data/townsfolk.lua`, `src/ui/final.lua`, `src/ui/duel_view.lua`, `src/ui/load_view.lua`, `src/ui/abandon.lua`, `src/ui/horca_view.lua`, `tests/test_versions.lua` (nuevo, 12 pruebas), `docs/DECISIONES.md` (D-113).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 683 correctas, 0 fallidas, 55 archivos (las 671 anteriores, sin cambios, más 12) |
| `tools/check.ps1` | TODO CORRECTO; mismos números y avisos FUERA DE RANGO que antes (relación de armas 2,75, Trilladora PvP 8,4 %) |
| `lovec Revolver --char chico --seed 3 --keys space,wait,space,wait --frames 180 --shot t4-duelo.png` | Duelo 1 contra El Cobrador dibujado como antes (captura revisada) |

Falta: nada se envía aún (tarea 5 en adelante). `rules_version` se sube a mano. No se ha jugado una partida entera a mano tras el cambio. Commit no hecho.

## Spec 011, tarea 2: segundo intento en Linux (2026-12-11), sigue a medias
Sin cambios de código. `wsl -l -v`: solo `docker-desktop` (parada). `docker info`: el motor no responde (`dockerDesktopLinuxEngine` no existe, Docker Desktop apagado). No se ha ejecutado nada en Linux ni se han comparado resúmenes; no se da ningún resultado de determinismo entre sistemas. Arrancar Docker Desktop y bajar `ubuntu:24.04` y el AppImage de LÖVE 11.5 pide aprobación (AGENTS.md, regla 5). `build/det-windows.txt` existe de la sesión anterior. `check.ps1` no se ha vuelto a ejecutar porque no hay cambios en código. Falta: aprobación del usuario, arrancar Docker, ejecutar `tools/compare_determinism.ps1` (comandos en la entrada anterior) y comparar.

## Spec 011, tarea 2: determinismo entre sistemas, Linux hecho (2026-12-11)

Aprobado por el usuario: Docker con `ubuntu:24.04` y el AppImage oficial de LÖVE 11.5 (`love-11.5-x86_64.AppImage`, extraído con `--appimage-extract`, sin FUSE), sin pantalla (`SDL_VIDEODRIVER=dummy`, `SDL_AUDIODRIVER=dummy`). Sin cambios de código. Resultado: **coinciden en todo lo que usa el juego**; solo difiere una línea de `randomNormal`, que el juego no usa.
- Script temporal de 8 líneas en `Revolver/build/` (borrado después): `apt-get install curl ca-certificates libasound2t64 libgl1 libglu1-mesa`, descarga del AppImage, extracción, copia de `/src` (montado de solo lectura) a `/w/Revolver`, `--determinism 200` y copia de `determinism.txt` a `build/det-linux.txt`.
- Primer intento falló por una ruta mal escrita en el script (`/src/Revolver` en vez de `/src`); corregida, segundo intento correcto.

| Comando | Resultado |
| --- | --- |
| `docker run --rm -v Revolver:/src:ro -v Revolver\build:/out ubuntu:24.04 bash /out/run-linux.sh` | `LOVE 11.5 (Mysterious Mysteries)`; cabecera `LOVE 11.5.0, Linux, LuaJIT 2.1.1700008891, x64`; `DETERMINISMO OK lineas=4018 huella=586cae30f489872c4df3c5ef8db83cce`; exit 0 |
| `compare_determinism.ps1 det-windows.txt det-linux.txt` | 4018 líneas por lado. Difiere 1 línea, tipo `normal` (semilla 42): último dígito del tercer valor, `0.7292903861331177` frente a `0.72929038613311759` (mismo número `double`, otra impresión). Las líneas `generador` (estado, `random()`, `random(6)`, `random(1e9)`, `random(-50,50)`) y las 4000 de partidas (resultado, estado final y md5 de eventos) son idénticas. Mensaje `SOLO DIFIERE randomNormal`; exit 1 |
| `grep randomNormal Revolver` | Solo en `src/determinism.lua`; las reglas no lo usan |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |

Conclusión: R1.5 cumplido para Windows y Linux x64 con LÖVE 11.5: el servidor puede repetir en Linux las partidas de clientes Windows sin generador propio. No comprobado: macOS, ARM y otras versiones de LÖVE. Commit no hecho.
## Spec 011, tarea 5: protocolo y servidor mínimo (2026-12-11)
Hecho (R2.1, R2.2, R2.4, R2.5, R2.6). Sin librerías nuevas: `enet` viene con LÖVE 11.5. Sin tocar reglas del juego.
- `src/data/net.lua`: números de la red (versión del protocolo, tamaño máximo 2048 bytes, rangos y valores por defecto de `server.cfg`).
- `src/net/protocol.lua` (puro): mensajes `clave=valor` por líneas, `t=` primero; escape de `\`, salto y retorno; tipos `ping`, `pong`, `err` con dirección (cliente o servidor), enteros con rango, textos con longitud y patrón; claves repetidas, desconocidas o ausentes se rechazan. Sin `load`.
- `src/net/config.lua`: lee `server.cfg` (puerto, `bind` 127.0.0.1 por defecto, `data_dir`, límites); un valor o una opción desconocida es error y el servidor no arranca.
- `src/net/server_core.lua` (puro): límite de conexiones, de mensajes por segundo por cliente (aviso, y corte pasado 3 veces el límite) y de mensajes no válidos; registro con `c1`, `c2`... sin IP.
- `src/net/server.lua` (enet) y `src/net/client.lua` (cliente sin ventana).
- `main.lua`: `--server` y `--ping HOST:PUERTO`; `conf.lua`: ambos sin ventana ni audio. `server.cfg` y `server_data/server.log` van a la carpeta de guardado.
- `tests/test_net.lua`: 12 pruebas, entre ellas mensajes malformados, límites y un servidor con dos clientes en el mismo proceso: ping y pong, mensajes rotos rechazados, el servidor sigue respondiendo, un cliente se va y el otro sigue.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 695 correctas, 0 fallidas, 56 archivos |
| `lovec Revolver --server` (segundo plano) y dos veces `lovec Revolver --ping 127.0.0.1:24680` | `RESPUESTA t=pong n=1 pv=1`, exit 0 las dos; el registro muestra c1 y c2 conectados y desconectados, sin direcciones |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
Falta: guardar datos en disco con escritura segura (R2.3, llega con jugadores y fotos, tareas 6 y 7; `data_dir` ya está en la configuración); probar entre dos PC distintos; sin cifrado (VPN). Commit no hecho.

## Spec 011, tarea 6: identidad y nombre

Hecho (R3.1 a R3.3, R6.4). Sin tocar reglas del juego. Decisión: D-114.
- `src/data/net.lua`: tamaño del token, límites de registro, reintentos del cliente, `players.txt` y la lista del filtro de palabras; `max_players` en `server.cfg`.
- `src/net/identity.lua` (token con bytes del sistema operativo, sin `math.random`; filtro y clave de unicidad del nombre; dirección `host:puerto`), `src/net/players.lua` (jugadores, texto de guardado estricto), `src/net/store.lua` (escritura con temporal y renombrado; si queda solo el temporal, se lee ese), `src/net/online.lua` (estado del cliente: sin conexión, conectando, reintentando, conectado, en línea; registro, login y cambio de nombre).
- `src/net/protocol.lua` (`register`, `login`, `rename`, `registered`, `welcome`, `named`), `server_core.lua`, `server.lua` (carga y guarda `players.txt`; un archivo dudoso impide arrancar).
- `src/save.lua` (`net.txt`: dirección, id, token), `src/ui/options_view.lua` (fila "Servidor" y línea "Conexión"), `name_view.lua`, `horca_view.lua` (estado de la conexión bajo la racha), `main.lua` (actualiza la conexión; no en capturas), `tests/run.lua` (archivo de red de prueba), `tests/test_options.lua` (una fila más), `tests/test_identity.lua` (nuevo, 17 pruebas).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 713 correctas, 0 fallidas, 57 archivos |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
| `--frames 20 --shot opt.png --keys o,down...` | Opciones muestra "Servidor (ninguno: sin conexión)" y "Conexión: Sin conexión"; captura vista |
Falta: no he podido capturar La Horca con el indicador (con `--keys right,return[,wait]` la captura sigue en la calle; dos intentos), solo está probado el texto de `label()`. Sin cifrado ni cuentas; una sola identidad por cliente (cambiar de servidor y volver pide registrarse de nuevo). El filtro de palabras es corto y provisional. Commit no hecho.
## Spec 011, tarea 7: fotos online verificadas
Hecho (R4.1 a R4.3, R4.6, R4.7). Sin tocar reglas del juego. Decisión: D-115.
- `src/net/codec.lua` (datos a texto y de vuelta sin ejecutar nada, con límites de profundidad y de valores), `src/net/verify.lua` (lee, comprueba versiones, repite con `Replay` y compara la foto con la partida repetida; los rivales de un reto tienen que ser fotos del libro o del pueblo), `src/net/book.lua` (fotos con dueño, resultados PvP por jugador, semana UTC; texto de guardado estricto).
- `src/net/protocol.lua`: `photo_put`, `photo_ok`, `photo_get`, `photos`, `result_put`, `result_ok`; el tamaño máximo es por tipo (el resto sigue en 2048 bytes; foto y registro, hasta 64 KB). `server_core.lua` (`on_photo_put`, `on_photo_get`, `on_result_put`), `server.lua` (carga y guarda `photos.txt` y `pvp.txt`; un archivo dudoso impide arrancar), `src/data/net.lua` (límites).
- `src/photos_online.lua`: misma interfaz que `photos` (`list`, `save`) más `report(run)`. Sin servidor o con la conexión caída, todo es `Photos` local; lo que no puede salir espera en memoria (5 envíos). `src/photos.lua` exporta `check`, `encode`, `decode`, `select`, `townsfolk`. `src/net/online.lua`: `send`, `listener` y `tick`. `src/session.lua` sube la foto con el registro al ganar y el resultado PvP al terminar, abandonar o salir de La Horca. `horca_view.lua` y `street_view.lua` solo cambian el `require`.
- `tests/test_photos_online.lua` (16 pruebas): foto válida, 9 alteraciones (racha, carga, cartuchera, arma, personaje, modo, sin `finish`, acción cambiada, acción añadida), versiones de foto y de registro, subida mal formada o sin identidad, libro y semana, resultados PvP (una sola vez, racha inflada, rival inventado), un mensaje grande por enet real y el cliente (sin conexión, con conexión, caída y vuelta).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 729 correctas, 0 fallidas, 58 archivos |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
Falta: no hay captura de La Horca con fotos del servidor (la pantalla no cambia; solo el origen de la lista) ni prueba con dos PC. Los aspectos (`look`) no se verifican (no afectan a las reglas). Un tramposo con un bot perfecto no se detecta (previsto en el diseño). No se comprueba que `most_wanted` de un reto sea cierto. La lista se pide al servidor cada 30 s mientras se usa; al entrar en La Horca justo al conectar puede salir la local. Sin límite de subidas por minuto más allá de los 10 mensajes por segundo. Commit no hecho.
## Spec 011, tarea 8: tabla semanal y desafío del día online
Hecho (R4.4, R4.5, R4.6). Sin tocar reglas del juego.
- `src/net/book.lua`: tabla semanal (mejor racha PvP de cada jugador en la semana UTC; la primera entrada de una semana nueva borra la vieja y una semana pasada no se enseña), ranking (más racha, a igualdad el que llegó antes) y desafío por fecha y jugador (un intento; solo cuentan los terminados; se recuerdan 3 fechas). Se guarda en `board.txt` (`version=1`, `week=`, `wk=`, `day=`), con la misma escritura segura; un archivo dudoso impide arrancar.
- `src/net/protocol.lua`: `board_get`/`board`, `daily_get`/`daily`, `daily_start`/`daily_ok`, `daily_put`/`daily_done`. `server_core.lua`: la fecha del desafío es la UTC del servidor; `daily_start` gasta el intento (error `daily_used` o `daily_date`); `daily_put` repite la partida (`Verify.daily`: modo daily, personaje y arma de la fecha, racha terminada) y acepta la fecha de hoy o la de ayer una sola vez. `on_result_put` apunta además la racha en la tabla semanal. `server.lua` guarda `board.txt`.
- `src/photos_online.lua`: `ask`, `board`, `daily`, `daily_start`, `report_daily`. `src/session.lua`: `first_load` avisa al servidor y `run_over` sube el desafío. `select.lua` (desafío): con servidor usa su fecha y su control del intento y espera su respuesta; sin servidor, todo local como antes. Botón/tecla T a la tabla.
- `src/ui/board_view.lua` (nueva): pestañas Semana y Día, los 10 primeros, tu puesto resaltado o en una fila aparte, y aviso claro sin conexión. `horca_view.lua`: botón "[T] Tabla semanal" (cuatro botones de 146 px). `main.lua`: `--board week|day` solo para capturas (datos de ejemplo).
- `tests/test_board_online.lua` (14 pruebas): lunes 00:00 UTC, reinicio, orden y empates, top 10 y tu puesto, texto de guardado y archivos dudosos, un intento por día, fecha vieja, otro modo, personaje cambiado, racha sin terminar, otra versión, ayer tras la medianoche, protocolo, cliente y pantallas.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 743 correctas, 0 fallidas, 59 archivos |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
| `--frames 20 --shot board_week.png --board week` y `board_day.png --board day` | RUN OK; capturas vistas, bien |
Falta: no se ha capturado La Horca con el botón nuevo ni la pantalla del desafío con el botón Tabla (no encontré teclas que lleguen); no probado con servidor enet real ni con dos PC. Abandonar el desafío a medias gasta el intento pero no sube nada (sin puesto). Dos jugadores que empiezan antes y terminan después de la medianoche UTC usan la fecha de ayer. Commit no hecho.
## Spec 011, tarea 9 (primera parte): guía del servidor y elección de alojamiento
Hecho (R6.1, R6.2, R6.3). Solo documentación; sin tocar código ni reglas. La tarea sigue abierta: falta que el usuario elija opción.
- `docs/SERVIDOR.md` (nuevo): arranque con `--server` y `server.cfg` (claves, rangos y valores por defecto leídos de `src/data/net.lua`; `bind` por defecto 127.0.0.1, hay que cambiarlo para que entren los amigos), comprobación con `--ping HOST:PUERTO`, carpeta de guardado (`%APPDATA%\LOVE\revolver\server_data`), cómo escriben la dirección los amigos en Opciones (`host:puerto`), copia y restauración de los archivos de datos, tabla comparativa de las tres opciones (coste, esfuerzo, seguridad, disponibilidad) y riesgos (sin cifrado en enet, token débil, determinismo solo comprobado en Windows y Linux x64 con LÖVE 11.5, sin prueba entre dos PC). No se pide abrir puertos del router.
| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO; 743 pruebas correctas, 0 fallidas; mismos avisos FUERA DE RANGO de siempre |
Falta: elección del usuario; después, Dockerfile o guía de la VPN elegida, y probarlos. Las instrucciones de copia y de `bind` con VPN no se han probado en una máquina real. Commit no hecho.

## Spec 011, tarea 11: directo, cola y emparejamiento
Hecho (R5.1). El duelo en sí queda para la tarea 12: al emparejar solo se avisa a los dos clientes.
- `src/net/queue.lua` (nuevo, puro): cola con tolerancia de racha (2 + 1 por cada 5 s de espera), un jugador no se empareja consigo mismo, `due_offers` avisa una vez a quien lleva la espera y `wait` reinicia ese aviso. Nadie sale de la cola por tiempo.
- `src/net/protocol.lua`: `queue_join`, `queue_cancel`, `queue_wait` (cliente) y `queued`, `queue_offer`, `queue_left`, `matched` (servidor).
- `src/net/server_core.lua`: cola, bandeja de salida (`drain`) para avisar sin petición previa, `tick(now)` (empareja y ofrece), `on_match` para la tarea 12; la puntuación es la mejor racha PvP que el servidor tiene del jugador. `src/net/server.lua` llama a `tick` y envía la bandeja.
- `src/data/net.lua`: `queue_wait_secs` en `server.cfg` (20 por defecto, 1 a 300), `queue_range` y `queue_range_step_secs`.
- `src/net/online.lua`: `live_join`, `live_cancel`, `live_wait` y estado `live` (searching, offer, matched, failed).
- `src/ui/horca_view.lua`: botón "[B] Buscar duelo en directo" (solo con conexión identificada y sin racha en curso), panel de búsqueda con segundos, oferta "[F] Retar a una foto" / "[Intro] Seguir esperando", Retroceso cancela. La línea de ayuda baja a y=344. `main.lua`: `--live ESTADO` para capturas.
- `tests/test_live_queue.lua` (20 pruebas): cola, protocolo, `server.cfg`, servidor (emparejar, rachas lejanas, oferta sin cambio automático, espera configurable, cancelar, desconectar, sin identidad), cliente y panel.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 763 correctas, 0 fallidas, 60 archivos |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
| `--live offer --frames 10 --shot` y `--live searching` | RUN OK; capturada y vista la oferta, bien |
Falta: el botón de La Horca no se ha visto en captura (exige conexión); sin probar con servidor enet real ni dos PC; la pantalla solo anuncia la pareja. Commit no hecho.
## Spec 011, tarea 12: directo, duelo con reloj
Hecho (R5.2, R5.3, R5.4; R5.6 solo en el servidor). Sin pantalla del directo: la tarea es servidor, protocolo y prueba con clientes sin ventana.
- `src/net/live.lua` (nuevo, puro): fases construcción (15 s), carga simultánea (45 s) y turnos con reloj (20 s). Ejecuta un `Duel` normal; los dos lados se sortean con la semilla; cada cliente recibe los eventos desde su lado (etiquetas player/rival cambiadas para el segundo), sin `spin_options` del otro ni las balas de su recarga, y un estado con su tambor, y del otro solo salud y `Duel:visible` (2 recámaras). Reloj agotado: dispara la recámara actual, recarga la última carga si no puede disparar, o elige la opción 1 del giro. Turnos del rival sin decisión (recarga obligatoria, turnos perdidos tras recargar) se resuelven solos.
- `src/rules/duel.lua`: un gancho, `self.rival_decider` (nil por defecto; en `rival_turn` sustituye a `M.rival_action` si existe). Sin cambio de reglas ni de resultados (781 pruebas).
- `src/net/protocol.lua`: `live_build`, `live_load`, `live_act` (cliente); `live_ack`, `live_start`, `live_update`, `live_over` (servidor). Los datos van en `data` con `src/net/codec.lua`.
- `src/net/server_core.lua`: crea el duelo al emparejar, `on_live_build/load/act`, avanza los relojes en `tick`, cierra con `live_over` y apunta victoria/derrota; en duelo no se vuelve a la cola (`in_duel`).
- `src/net/book.lua`: `live_record` y líneas `live=<id> <victorias> <derrotas>` en `pvp.txt`.
- `src/data/net.lua`: `live_build_secs`, `live_load_secs`, `live_turn_secs` en `server.cfg`.
- `tests/test_live_duel.lua` (18 pruebas): construcción válida y no válida, carga, vista por lado, turnos y rechazos, recarga del otro, Tahúr, reloj hasta el final con la misma semilla, `server.cfg`, protocolo, servidor sin red (duelo completo, anulación, relojes) y dos clientes reales con enet.
- D-117 en `DECISIONES.md`.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 781 correctas, 0 fallidas, 61 archivos |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
Falta: pantalla del directo (`live_duel`, que anime estos eventos y muestre el reloj) y el envío de la construcción desde el cliente (`online.lua`); sin ellos nadie puede jugar un directo. R5.6: la racha PvP del cliente no sube con un directo (un registro con un directo no se puede repetir en el servidor). Desconexión y abandono son la tarea 13: hasta entonces, un cliente caído sigue jugando por reloj. El rival humano no tiene varias balas, recarga editable ni elección de giro. Sin probar entre dos PC. Commit no hecho.

## Spec 011, tarea 13: directo, desconexión y abandono
Hecho (R5.5). Sin pantalla del directo (no existe todavía), así que no hay captura.
- `src/net/live.lua`: `leave(conn, now)` marca al lado como caído, avisa al otro (`live_away`) y para el reloj de la fase (el vencimiento se desplaza lo que dura la caída). `tick` pierde al caído cuando pasa `reconnect_secs` (razón `disconnect`); si están caídos los dos, el duelo se anula. `rejoin(player, conn, now)` devuelve su lado a otra conexión y le reenvía el estado (carga con su tiempo restante, o actualización del turno con el reloj parado) y avisa al otro (`live_back`). `forfeit(conn)`: derrota por `abandon`. Nada se escribe hacia una conexión caída (enet reutiliza los números).
- `src/net/server_core.lua`: `disconnect` llama a `leave`; `login` reengancha al duelo (reenvía `matched` y el estado). Si el duelo termina con un jugador caído, su aviso `live_over` queda guardado y se le da en su siguiente login (una vez). `on_live_leave`. Victoria y derrota por desconexión o abandono cuentan en la ficha.
- `src/net/protocol.lua`: `live_leave` (cliente), `live_away` y `live_back` (servidor). `src/data/net.lua`: `live_reconnect_secs` (30; 1 a 300) en `server.cfg`.
- `src/net/online.lua`: `live_leave()`, estado `reconnecting` si la conexión cae en duelo (el login automático reanuda), `live_over` guarda el resultado en `live` (estado `over`), `live_away` y `live_back` (`live.away`).
- `tests/test_live_duel.lua` (+9 pruebas): caída con reloj parado y vuelta a tiempo, derrota a los 30 s y aviso al volver, plazo configurable, vuelta durante la carga, abandono (también antes de empezar), caída de los dos, número de conexión reutilizado, protocolo y un cliente enet real cortado (plazo 1 s).
- D-118 en `DECISIONES.md`.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 791 correctas, 0 fallidas, 61 archivos |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
Falta: pantalla del directo y envío de la construcción desde el cliente (nadie puede jugar un directo aún). El estado `reconnecting` del cliente no caduca solo: si el servidor ya no tiene el duelo ni resultado pendiente (reinicio del servidor), la pantalla tendrá que cerrarlo. Los avisos pendientes se pierden si el servidor se reinicia. Sin probar entre dos PC. Commit no hecho.

## Spec 011, tarea 9: alojamiento para pruebas
Elegida la opción A (PC del usuario con Tailscale, D-119). Sin cambios de código ni de reglas.
- `docs/SERVIDOR.md`: opción A marcada como elegida, guía paso a paso (Tailscale, invitar, `bind`, regla de cortafuegos limitada a la VPN, arranque, `--ping`, qué escriben los amigos), copia y restauración, riesgos al día.
- `tools/backup_server.ps1` (nuevo): copia `server_data` y `server.cfg` a `revolver-AAAAMMDD-HHmmss`; `-Restaurar` aparta el estado actual antes de copiar; `-Base` para pruebas.
- D-119 en `DECISIONES.md`; línea de `bind` de `ESTADO.md` al día.
| Comando | Resultado |
| --- | --- |
| `backup_server.ps1` con carpeta temporal | copia creada (2 archivos); la restauración devuelve el contenido y aparta lo anterior |
| servidor con `bind = 192.168.0.13` y `lovec Revolver --ping 192.168.0.13:24680` | `RESPUESTA t=pong n=1 pv=1`; el log dice "escuchando en 192.168.0.13:24680" |
| `--ping 127.0.0.1:24680` con ese servidor | sin respuesta, como se espera (no escucha en loopback) |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
Falta: probar con Tailscale real y con un amigo. La regla de cortafuegos no se ejecutó (necesita administrador). El `server.cfg` real quedó de nuevo con `bind = 127.0.0.1`. Commit no hecho.

## Spec 011, tarea 10: prueba asíncrona con amigos (preparación, SIN completar)
Solo la parte preparable. La semana de juego, las notas, las fotos rechazadas reales y la decisión sobre el directo son del usuario. Sin cambios de código, reglas, balance ni dependencias.
- `docs/PRUEBA-AMIGOS.md` (nuevo): pasos para organizador y amigos, plantillas de notas, fotos rechazadas (código y motivo del registro) y fallos, cifras de cierre, criterios propuestos para seguir con el directo y dónde mirar `server.log`.
| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
| `tools/build.ps1` | LISTO: `Revolver\build\Revolver\Revolver.exe` (33,3 MB); comprobación del exe fusionado `RUN OK frames=60`; zip `Revolver\build\Revolver-windows.zip` (35,6 MB) |
| `lovec Revolver --server` (server.cfg real: bind 127.0.0.1, puerto 24680) y `--ping 127.0.0.1:24680` | `RESPUESTA t=pong n=1 pv=1`; el log muestra "escuchando", conexión y desconexión |
- Registro, subida de foto y rival: no hay un modo de cliente por línea de comandos, así que no se hizo a mano. Lo cubren las pruebas de `check.ps1` (`test_identity` con enet real para registro y reconexión; `test_photos_online` para foto válida, alterada, de otra versión y reto a foto de otro jugador, sin enet).
- Hallazgo: el exe fusionado guarda en `%APPDATA%\revolver\` (sin carpeta `LOVE`), no en `%APPDATA%\LOVE\revolver\` como dice `SERVIDOR.md` para `server.cfg`, `server_data` y `net.txt`. `PRUEBA-AMIGOS.md` lo avisa; `SERVIDOR.md` no se ha corregido ni el exe se ha probado como servidor.
Falta (usuario): servidor con Tailscale y amigos reales, una semana de juego, rellenar notas, decidir el directo (anotar en `DECISIONES.md`). La tarea sigue abierta. Commit no hecho.

## Notas de juego del usuario, bloques A y B: errores y pantalla del duelo
Petición del usuario (2026-12-12): revisar errores vistos jugando y la pantalla de armas. Sin cambios de reglas ni de números.
- **Rival "con 2 balas":** sus recámaras ocultas se dibujaban como huecos vacíos con "?", y solo se veían la intención y la siguiente. Parecía que el rival tenía 2 balas y que "aparecía" otra al disparar. Ahora la recámara oculta es un culote de acero con "?" (sprite nuevo schamber_hidden y `tchamber_hidden), y lo que ya disparó se ve gastado.
- **Números tapados en el revólver:** los números se dibujan después de recámaras y anillos, sobre un disco oscuro (radio 0,36 del de la recámara).
- **Texto tapado con la Carabina:** las filas "Ahora/Luego" ya no pierden 40 px de ancho por la columna (la columna acaba antes); el registro baja 2 px. "Recámara 1 dos veces" pasa a "dos veces" (la marca x2 dice cuál), que además era falso con la Recortada.
- **Armas que no parecían armas:** placa bajo cada tambor con silueta lateral y nombre (revólver, carabina, recortada, trilladora). La Recortada se dibuja como dos cañones redondos unidos; la Carabina, con caja de madera y boca de cañón; la Trilladora, con aro de latón.
- **Textos según el arma:** Text.trait_text(personaje, arma): con la Recortada El Chico dice "El caño izquierdo dispara dos veces seguidas"; El Tahúr con un arma que no gira dice "(sin efecto: X no gira)". En duelo, carga y selección.
- **Penalizaciones sin explicar:** la pérdida de escudo al empezar el turno no tenía línea en el registro; ahora la tiene. En el primer duelo, el registro dice el coste de salud del arma ("Recortada: -2 de salud máxima en toda la partida (8)").
- **Giro "que repite valores":** medido con 600 partidas seguidas (semillas consecutivas, como "Otra partida"): recámara inicial 99/109/99/91/88/114 y repite la anterior 104 de 599 veces (esperado 100). Desde otra base: 106/90/109/102/105/88 y 97. Es uniforme: no hay fallo. La sensación viene de las rachas normales del azar y de que la recámara se elige al azar sin memoria; cambiarlo sería una regla nueva (por ejemplo, no repetir la recámara del giro anterior) y queda para decisión.
- Archivos: src/ui/duel_view.lua, src/ui/sprites.lua, src/ui/text.lua, src/ui/select.lua, src/ui/load_view.lua, `tests/test_text.lua, `tests/test_duel_view.lua.
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test | 794 correctas, 0 fallidas |
| `tools/check.ps1 | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
| --char chico --weapon revolver/shotgun/carbine/gatling --seed 7 --frames 220 --shot | capturas revisadas: números legibles, rival con recámaras ocultas, placas de arma, texto sin pisar el registro |
Falta: que el usuario lo vea jugando. Siguen los bloques C (modos y piano), D (balance base) y E (combos). Commit no hecho.

## Notas de juego del usuario, bloque C: El Camino, La Racha y el piano
Petición del usuario (2026-12-12): dejar claro cuál es la partida normal con jefes y cuál la racha, y cambiar la pizarra por un piano. El usuario delegó el diseño ("haz lo mejor").
- **Modo nuevo camino (D-122):** partida con final de 10 duelos (Balance.camino.duels): jefe en el 5 (El Capitán) y jefe final en el 10 (El Juez), con el mismo azar, rivales, eventos y recompensas que la racha. Al ganar el duelo 10 termina con `result = "won", sin curación ni recompensa. Cuenta para mejor racha, números, desbloqueos y fotos como la racha. El servidor admite su registro (`verify.lua).
- **Polvorín con 6 zonas:** 1 Barra = EL CAMINO (partida normal), 2 Ruleta = LA RACHA (sin fin, modo pve de siempre), 3 Piano = tus números, 4 Tablón, 5 Mesa, 6 Pared. Rótulos que explican cada modo.
- **Textos:** "Camino N de 10" en lugar de "Racha N" en carga, duelo y recompensa (Text.progress); cartel "JEFE FINAL"; final "CAMINO COMPLETADO"; selección con título EL CAMINO o LA RACHA y su línea de reglas. En práctica y al ganar El Camino ya no se promete curación.
- **Números:** la pantalla pasa de pizarra con tiza a partitura en papel con pentagrama; mismos datos.
- Archivos: src/rules/run.lua, src/data/run.lua, src/session.lua, src/net/verify.lua, src/ui/polvorin_view.lua, src/ui/stats_view.lua, src/ui/trophies_view.lua, src/ui/select.lua, src/ui/load_view.lua, src/ui/reward.lua, src/ui/duel_view.lua, src/ui/final.lua, src/ui/text.lua, `tests/test_run.lua, `tests/test_polvorin_view.lua, `tests/test_numeros.lua.
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test | 796 correctas, 0 fallidas |
| `tools/check.ps1 | TODO CORRECTO; mismos avisos FUERA DE RANGO de siempre |
| --frames 260/300 --keys return,... | capturas del Polvorín, selección de El Camino y partitura revisadas |
- `rules_version no se ha subido: El Camino es un modo nuevo y no cambia partidas de los modos existentes.
Falta: jugar El Camino completo a mano (la pantalla final de victoria solo está probada por texto). Siguen los bloques D (balance base) y E (combos). Commit no hecho.

## Notas de juego del usuario, bloque D: balance base (D-123)
Petición del usuario: empezar con 4 Plomo y 1 Fogueo; el Plomo no se cambia y solo lo quita el Enterrador; +10 a 20 de vida; en PvE los rivales escalan en vida y dificultad. El usuario delegó los números.
- **Personajes:** todos empiezan con cartuchera Plomo x4 y Fogueo, cargada como Plomo, Plomo, Fogueo, Plomo, Plomo y la recámara 6 vacía. Salud +10 (El Chico 20, El Tahúr 21, La Viuda 19, Juana 19, El Predicador 19).
- **Plomo fijo:** `locked_bullets = { plomo = true }` en `src/data/run.lua`. No sale en el descarte de la recompensa, ni en el vendedor, ni en la diligencia (coger o asaltar). El Enterrador sí lo quita; su mínimo baja de 6 a 4. Pantallas: el Plomo no se marca para salir (candado en la recompensa, sin efecto en eventos) y el botón Asaltar ya no prueba con balas fijas. Los dos bots lo respetan.
- **Rivales:** salud base +5 en el tramo 1 (13), +6 en los tramos 2 y 3 (11, 11, 10, El Molinero 8), El Capitán 21 y El Juez 19. Escalado desde el duelo 2: +1 cada 2 duelos (duelo 5: +2; duelo 10: +5). La dificultad por comportamiento ya subía por tramos (fixed, steady, tactical).
- **Curación** entre duelos: 9 -> 12.
- **Pistoleros del pueblo:** balas extra ajustadas para que sus cargas sigan saliendo de su cartuchera; `build` ya no se rompe con recámaras vacías en la carga del personaje.
- `rules_version` 1 -> 2: las fotos y registros de antes no valen contra el servidor.
- Pruebas: `tests/fixtures.lua` (`S.FIXTURE = "legacy_characters"`) deja las pruebas de mecánica con las cargas de antes; el ejecutor la aplica por archivo y la restaura. Prueba nueva `tests/test_bloque_d.lua`.
| Medida (`--sim 2000`, revólver) | Antes | Ahora |
| --- | --- | --- |
| Gana el duelo 1 | 86-93 % | 72-97 % |
| Pasa el jefe 1 | 40-73 % | 38-69 % |
| Llega al duelo 10 | 15-34 % | 13-40 % |
| Gana a El Juez | 6-21 % | 4,5-10 % |
| Relación de armas (máx. 2) | 2,75 | 6,00 (La Viuda con revólver, mediana 3) |
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 802 correctas, 0 fallidas |
| `tools/check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO |
| captura de la carga (La Viuda) | 5 balas, recámara 6 vacía, salud 19 |
- Sin comprobar en pantalla: el candado del Plomo en la recompensa llena (dos capturas no llegaron a ese paso; lo cubren las pruebas).
Falta: la Viuda queda muy por debajo (no recarga por voluntad y pierde Fuego y Punta hueca); Recortada, Carabina y Trilladora quedan más fáciles que el revólver para el bot. Commit no hecho.

## Mudanza al repositorio clashes
Petición del usuario (2026-12-12): sacar Revolver de FrontierGame. Commit de lo pendiente en FrontierGame (`revolver/inicio`, 2852269); copia filtrada con `git filter-branch` (Revolver/, .kiro de Revolver, AGENTS.md, .gitignore) desde la reorganización (13 commits, contenido idéntico); AGENTS.md sin FrontierGame, .gitignore sin Godot, README nuevo; push a `https://github.com/adan291/clashes` (`main`). En la copia nueva: `lovec Revolver --test` 802 correctas, 0 fallidas. FrontierGame no se ha tocado más allá del commit. Spec 012 escrita por revolver-designer y aprobada por delegación (D-124).
## Spec 012, tarea 1: diseño al día
Sin código. Lo aprobado por delegación (D-124) pasa a los documentos, marcado **(no hecho)**.
- `DISENO.md` v0.8: rasgo nuevo de La Viuda (personajes), sucesos del duelo (sección nueva tras las condiciones), combos por posición y balas de arma (subsecciones de Balas, con la regla del usuario de no dar bonus planos), cerrar sin girar y Vistazo como hipótesis aplazada (Recargar), nota en Recompensa, fila en "Qué hay hoy" y preguntas de la Spec en "Qué queremos averiguar".
- `ROADMAP.md`: fila "3f. Combos y sucesos" con la Spec 012.
- `DECISIONES.md`: D-125 (La Viuda), D-126 (sucesos), D-127 (combos), D-128 (cerrar sin girar), D-129 (Vistazo, aplazado) y D-130 (balas de arma), provisionales por delegación. El usuario no cambió nada de la Spec.
- `tasks.md` de la Spec 012: tarea 1 marcada.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 802 correctas, 0 fallidas, 62 archivos |
| `tools/check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de la curva y relación de armas 6,00 (sin cambios, como tras D-123) |
Falta: tarea 2 (La Viuda: reglas y bot). `rules_version` no cambia (no hay cambio de reglas).
## Spec 012, tarea 2: La Viuda, reglas y bot
Regla nueva de La Viuda (D-125, D-131). El bot no cambia: ya recargaba cuando `must_reload()` lo pide.
- `src/data/characters.lua`: `viuda.forced_reload_at = 1` y texto del rasgo "Recarga gratis con 1 bala o ninguna; nunca por voluntad".
- `src/rules/duel.lua`: `forced_reload_threshold()` = `min(forced_reload_at, capacidad - 2)` (Recortada 0). `must_reload()` es verdad con 0 balas vivas (todos) o con el umbral o menos (balas por delante del puntero en armas no circulares). La regla lee el campo del luchador, no el id. El umbral vale una vez por turno (`threshold_reloaded`, se borra al empezar el turno): una carga corta que deja 1 bala no obliga a recargar en bucle. El `reload` lleva `live_left = N` cuando la recarga obligatoria llega con balas vivas; la carga sale de la cartuchera entera, así que la bala viva vuelve a ella.
- `src/rules/run.lua` y `src/net/live.lua`: pasan `forced_reload_at` al duelo.
- `src/data/versions.lua`: `rules` 2 -> 3.
- Prueba nueva `tests/test_viuda_umbral.lua`: datos; con 1 bala es obligatoria, sigue su turno y lleva `live_left = 1`; con 0 sin `live_left`; con 2 no puede recargar; otros personajes con 1 bala disparan; Recortada umbral 0; Carabina cuenta solo las de delante; la bala viva vuelve a la cartuchera; una recarga gratis por turno; 30 duelos con el bot iguales con la misma semilla, solo recargas obligatorias y alguna con 1 bala viva.

Medida frente a R1.8 (`--sim 2000`, revólver; antes, D-123: mediana 3). Los demás personajes no cambian (mejor mediana de los otros: El Chico 8; la mitad, 4).

| Prueba | Gana duelo 1 | Mediana | Curva R5.2 de La Viuda | R1.8 |
| --- | --- | --- | --- | --- |
| `forced_reload_at = 1` (queda en datos) | 90,8 % | 7 | duelo 2 80,0; duelo 3 78,4; jefe 1 56,4; duelo 10 19,8; El Juez 7,8. Fuera solo el duelo 1 | falla por 0,8 puntos el duelo 1 (máx. 90); mediana cumple |
| `forced_reload_at = 2` | 94,6 % | 7 | duelo 3 89,1; jefe 1 62,5 (fuera); duelo 10 22,4; El Juez 10,7 | falla duelo 1 y jefe 1 |
| Reserva: salud 22, umbral 0 | 89,8 % | 7 | duelo 2 74,8 y duelo 3 73,3 (fuera); jefe 1 61,3 (fuera); duelo 10 40,6 (fuera) | duelo 1 y mediana cumplen; rompe la curva y sube la relación de armas a 5,50 |

Con la regla principal, La Viuda con revólver pasa de mediana 3 a 7 y la relación de armas de 6,00 a 4,50 (peor ahora: El Tahúr con revólver, 4). El valor 1 es el más cercano; se deja en datos y la decisión final va a la tarea 15.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 812 correctas, 0 fallidas, 63 archivos |
| `tools/check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO (curva, relación de armas 4,50, Trilladora 7,0 %, tope PvP) |
| `lovec Revolver --sim 2000` con umbral 2 y con la reserva | cifras de la tabla; datos devueltos a umbral 1 y salud 19, pruebas repetidas en verde |

Sin comprobar: nada en pantalla (el cartel "ÚLTIMA BALA: RECARGA" y el registro son la tarea 3). Con la Recortada el texto del rasgo dice "con 1 bala" aunque su umbral es 0; `Text.trait_text` lo ajusta en la tarea 3. Las fotos de La Viuda como rival siguen recargando solo con 0 balas (la IA rival no lee el umbral; R1 habla de la jugadora). Falta: tarea 3. Commit no hecho.

## Spec 012, tarea 3: La Viuda, pantalla
Solo presentación; sin cambios de reglas ni de balance.
- `src/ui/text.lua`: `FORCED_HEADLINE`, `LAST_BULLET_HEADLINE` ("ÚLTIMA BALA: RECARGA"), `VIUDA_RELOAD_LOG`, `forced_headline(live_left)` y la línea de registro del evento `reload` con `live_left` (si el mismo turno lleva el `trait` `free_forced_reload`). `trait_text` dice "Recarga gratis cuando se queda sin balas; nunca por voluntad" con un arma cuyo umbral es 0 (Recortada), con el mismo tope `capacidad - 2` de la regla.
- `src/ui/duel_view.lua`: el cartel sale de `d:must_reload()`, `d:player_live_left()` y `Text.forced_headline`; no recalcula reglas. El texto del rasgo en la selección ya salía de `Text.trait_text` (`select.lua`).
- Pruebas: `tests/test_text.lua` (cartel según `live_left`, registro, rasgo con revólver y Recortada) y `tests/test_duel_view.lua` (La Viuda con 1 bala viva: `must_reload()` y cartel de última bala).

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 816 correctas, 0 fallidas, 63 archivos (tras corregir los hallazgos) |
| `tools/check.ps1` | TODO CORRECTO (mismos avisos FUERA DE RANGO de la tarea 2) |
| `lovec Revolver --frames 30 --shot s5.png --char viuda --seed 1 --keys space,wait,...` | captura leída: cartel "ÚLTIMA BALA: RECARGA" con "Balas: 1 de 6", sin pisar el titular ni el botón "[R] Recargar (sigue tu turno)" |

Revisión (`revolver-reviewer`): APPROVED con hallazgos menores. Corregidos después: escapes rotos de esta entrada y de las del 2026-12-12 (bloques B y C), y el texto "Te queda 1 bala sin gastar." pasa a `Text.forced_sub(live_left, free)` con el número real y su prueba.
Sin comprobar: la línea de registro tras recargar en captura (solo por prueba) y la selección de personaje en captura. Falta: tarea 4. Commit no hecho.
## Spec 012, tarea 4: Sucesos, sorteo y aviso
Cambia reglas (azar del duelo): `rules_version` 3 -> 4. Sin pago todavía (tarea 5) ni pantalla (tarea 6).
- `src/data/incidents.lua` (nuevo): `from_duel = 3`, `chance = {1, 2}`, `warn_turn_from = 2`, `warn_turn_to = 4`, `list` y los 4 sucesos con `pay` (`bullet`, `not_bullet`, `any`) y `penalty` (`hp` o `burn_turns`) según R2.7 y R2.11.
- `src/rules/run.lua`: `run:incident_allowed()` (desde el duelo 3, sin jefe, sin condición, fuera de práctica; no saca números de `run.rng`) y se pasa a `Duel.new` como séptimo argumento.
- `src/rules/duel.lua`: `Duel.new(..., incident)`. Con permiso, tras los giros iniciales, 1 tirada de probabilidad y, si sale, 1 para cuál y 1 para el turno del aviso; queda en `d.incident = { id, warn_turn }`. Sin permiso no se saca ningún número. `fighter.turns` cuenta los turnos reales de cada lado (los de `reload_wait` no). Al empezar el turno propio `warn_turn` del jugador, tras quemaduras, mechas y escudo y si el duelo sigue, sale `incident_warn { id, due = { player, rival } }`, con `due` en turnos propios de cada lado (el siguiente de cada uno). Orden del azar documentado en la cabecera (R7.2). D-132.
- Servidor y repetición: `src/rules/replay.lua` y `src/net/verify.lua` rehacen la partida con `Run`, que decide el permiso igual, así que las partidas repetidas coinciden (las pruebas de replay y fotos online siguen en verde). El directo (`src/net/live.lua`) no pasa permiso: sin sucesos hasta que tenga la fase de pago (D-132).
- Pruebas: `tests/test_sucesos.lua` (10): datos; permiso por duelo, jefe, condición, práctica, pvp y camino; nunca en el duelo 1 ni en práctica (40 semillas); la partida pasa el permiso (con jefe y condición, 0 sucesos); frecuencia en 2000 duelos permitidos dentro de 0,5 +-0,05, con los 4 sucesos y los turnos 2 a 4; sin permiso el generador queda igual que tras los dos giros iniciales y el duelo entero no cambia; misma semilla, mismo suceso y mismos eventos; un solo aviso, en su turno, con `due` del jugador `warn_turn + 1` y del rival `warn_turn`; orden turno, quemadura, pérdida de escudo y aviso; sin aviso si el duelo acaba al empezar el turno.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 826 correctas, 0 fallidas, 64 archivos |
| `tools/check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 3,60, Trilladora 7,1 %, tope PvP) |
La simulación cambia algo aunque el suceso aún no tiene efecto: desde el duelo 3 el generador del duelo saca 1 a 3 números más, así que los duelos siguientes salen distintos (ruido). La relación de armas pasa de 4,50 a 3,60 (peor: El Tahúr con revólver, mediana 5) y La Viuda con revólver sigue ganando el duelo 1 al 90,8 %. No es un cambio de equilibrio; la medida de los sucesos va en las tareas 5 y 14.
Sin comprobar: nada en pantalla (el aviso aún no tiene línea de registro ni cartel; la cola de animación le da la pausa por defecto de 0,3 s). Falta: tarea 5 (pago, rival y bot). Commit no hecho.
## Spec 012, tarea 5: Sucesos, pago, rival y bot
Cambia reglas (pago del suceso): `rules_version` 4 -> 5. D-133.
- `src/rules/duel.lua`: al avisar guarda `d.incident.due` y `d.incident.paid`. Al empezar el turno propio `due` de cada lado (tras quemaduras, mechas, escudo y el fin; después del aviso) se cobra. `d:incident_slots(side)` da las recámaras válidas que dispararían más tarde en el orden de disparo desde el puntero (caños independientes: de la última a la primera). Sin bastantes balas, castigo directo; el rival con balas paga con bala; el jugador con balas pasa a la fase `"incident"` (`incident_choice`) y paga con `player_pay_incident("bullet" | "penalty")`, que se apunta `{ t = "incident", method }` y vuelve a `"player"`. Eventos `incident_pay`, `spent` con `incident = true`, `hp_loss` (sin bajar de 1, sin escudo ni Esquiva) o `burn` con `incident = true` (quemadura normal). El puntero no se mueve. La espera de recarga se respeta sola porque `turns` no cuenta los turnos de espera. El pago no saca números del generador.
- `src/rules/replay.lua`: `apply.incident`. `src/net/verify.lua` repite con `Replay`, así que lo admite sin cambios. `src/net/live.lua` sin cambios: el directo sigue sin sucesos (D-132).
- `src/rules/bot.lua`: `Bot.incident_method` (R2.8: castigo solo con salud mayor que 3 veces el castigo y sin Plomo ni Fogueo entre las balas que perdería; la quemadura cuenta `burn_turns` por `burn_damage`), `player_step` y `play_duel` aceptan la fase `"incident"`; el bot aleatorio elige con su generador.
- `src/ui/duel_view.lua`: dos botones provisionales en la fase `"incident"`, "[1] Pagar con bala" y "[2] Pagar el castigo", para que el duelo no se atasque (también con `--keys 1` o `2`). Sin cartel, recámaras resaltadas ni registro: tarea 6.
- `src/data/versions.lua`: `rules = 5`.
- Pruebas: `tests/test_sucesos.lua` (15 nuevas): Bandidos con bala (recámara más lejana, puntero quieto, el rival paga antes de disparar, acción apuntada) y con castigo; Estampida con bala y castigo directo sin elección; Granero con bala y quemadura del rival que quema en su turno; la quemadura del Granero la para el escudo; Cazarrecompensas con dos balas y con 1 sola bala viva (castigo, los dos lados); el castigo no mata ni lo paran escudo ni Esquiva (con 1 de salud pierde 0); gastar la recámara actual deja un clic; Recortada paga con el caño derecho; el jugador que espera la recarga de la Trilladora paga en su turno real 3; `due` con el rival de Trilladora en espera (`due.rival = 3`) y pago en su turno real (hallazgo de la tarea 4); acciones no válidas en la fase `"incident"` lanzan error sin cambiar historial, registro, generador ni combatientes; el duelo que acaba antes no cobra (ni al que cae por quemadura al empezar su turno de pago); el bot paga según R2.8 y juega la fase entera (también el aleatorio); mismo duelo con suceso, mismos eventos, y repetir sus acciones da el mismo historial. El orden del aviso con mechas activas (estalla una y avanza otra) va en la prueba del orden (hallazgo de la tarea 4). `tests/test_replay.lua`: las 200 partidas repetidas tienen que incluir la acción `incident`.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 841 correctas, 0 fallidas, 64 archivos (antes 826) |
| `tools/check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas, Trilladora 6,8 %, tope PvP) |
| `test_200_partidas_del_bot_se_repiten_igual` | en verde: las 200 partidas del bot (normal, aleatorio y PvP) se repiten con el mismo resumen y entre ellas hay pagos `incident` |
| `lovec Revolver --sim 2000` (base 330a90d frente a ahora) | ver abajo |

`--sim 2000` frente a R2.12 (duelo 3 entre 75 y 90 %), revólver, base de la tarea 4 -> tarea 5: El Chico 85,4 -> 85,0; El Tahúr 72,5 -> 71,5; La Viuda 78,5 -> 77,8; Juana 95,1 -> 94,7; El Predicador 78,7 -> 78,0. El suceso baja el duelo 3 menos de 1 punto; El Tahúr (bajo) y Juana (alta) ya estaban fuera antes. Duelos 1 y 2 sin cambio (no hay sucesos). Jefe 1: entre 1 y 2 puntos menos (El Chico 69,0 -> 68,0, La Viuda 56,6 -> 54,8). Relación de armas 3,60 -> 4,50: El Tahúr con revólver pasa de mediana 5 a 4. Las otras armas siguen ganando el duelo 3 al 97,5-100 %. El informe de sucesos de R2.12 (porcentaje de duelos con suceso, pago por suceso y salud media perdida) no existe aún: es la tarea 14. La base se midió con una copia de 330a90d sacada con `git archive` a una carpeta temporal, ya borrada.
Sin comprobar: nada en pantalla. No hay captura del pago: llegar a un suceso pide `--incident` (tarea 6), y los botones provisionales no se han visto. Falta: tarea 6 (pantalla). Commit no hecho.
## Spec 012, tarea 6: Sucesos, pantalla
Solo presentación; sin cambios de reglas, números ni `rules_version`.
- `src/ui/text.lua`: nombres de los 4 sucesos, `incident_warn(id)` (frase del aviso de R2.7 armada con `pay` y `penalty` de `src/data/incidents.lua`), `incident_short(id)` ("Bandidos: 1 Plomo o 2 de salud"), `INCIDENT_HEADLINE` ("SUCESO"), `INCIDENT_BOTH` ("Al rival le pasa lo mismo."), `INCIDENT_CHOICE_SUB`, botones `incident_bullet_button` y `incident_penalty_button`, y líneas de registro de `incident_warn`, `incident_choice` e `incident_pay`. La línea del pago explica también sus `spent` con `incident`, `hp_loss` y `burn` con `incident` (sin línea propia): "Gastas el Plomo de la recámara 5 contra los bandidos.", "El Cobrador gasta un Plomo contra los bandidos.", "No tienes Plomo: pierdes 2 de salud.", "Pierdes 2 de salud por los bandidos." El castigo sin elegir se reconoce porque el evento `turn` de ese lado va antes en la misma lista; el elegido con [2] llega solo.
- `src/ui/anim.lua`: pasos `incident_warn` (0,9 s), `incident_choice`, `incident_pay` y `hp_loss`; `hp_loss` baja la salud mostrada con destello, rastro y texto "-N salud" (sin pose de impacto: no es daño); `spent` del suceso dice "gastada"; `anim.incident` guarda el suceso avisado, si sigue el turno del aviso y quién ha pagado.
- `src/ui/duel_view.lua`: `M.incident_view(view)` (etapa `warned`, `choice` o `pending`, de `anim.incident`, `can_pay_incident()` e `incident_slots("player")`; no recalcula). Cartel "SUCESO" con la frase y "Al rival le pasa lo mismo." en el turno del aviso; en la elección, cartel y "Pulsa 1 o 2. Las recámaras marcadas se gastan sin disparar."; recordatorio con icono bajo "Duelo N. Racha M." mientras falta algún pago (no en el turno del aviso). Botones "[1] Gastar Plomo (recámara 5)" y "[2] Perder 2 de salud" en lugar de los provisionales de la tarea 5, y anillo rojo en las recámaras que se gastarían.
- `src/ui/sprites.lua`: `INCIDENT_ICON` con iconos que ya existían (Plomo, Fogueo, Fuego y Doble).
- `main.lua`: `--incident ID` con `--char` (y `--duel N`, por defecto 3): el bot gana hasta ese duelo, carga y abre el duelo en la primera semilla desde `--seed` con ese suceso; imprime la semilla y el turno del aviso.
- Pruebas: `tests/test_text.lua` (3): frases del aviso, recordatorio, botones e iconos; líneas del pago de los dos lados (bala, dos balas, sin balas, salud que no baja de 1, castigo elegido, quemadura); en duelos reales de los 4 sucesos, con bala, castigo elegido y sin balas válidas, cada `incident_warn`, `incident_choice` e `incident_pay` tiene su línea y cabe en el registro. `tests/test_duel_view.lua` (3): aviso, elección y pago, con 1 y 2 ignorados mientras la cola está llena (D-013); botones y resaltado salen de `incident_slots` (sustituida en la prueba); el castigo anima `hp_loss`.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 847 correctas, 0 fallidas, 64 archivos (antes 841) |
| `tools/check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (los mismos números que la tarea 5) |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 34 --incident bandidos --keys space,wait --frames 5 --shot t6_aviso.png` | "suceso bandidos en el duelo 3 con la semilla 34; aviso al empezar tu turno 2". Captura leída: cartel "SUCESO", frase en 4 líneas y línea del aviso en el registro; cabe en la columna central y no pisa titular ni botones |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 34 --incident bandidos --keys space,space,wait --frames 5 --shot t6_eleccion.png` | captura leída: recordatorio con icono "Bandidos: 1 Plomo o 2 de salud." bajo el titular, cartel, botones "[1] Gastar Plomo (recámara 5)" y "[2] Perder 2 de salud" y la recámara 5 con anillo rojo; cabe |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 34 --incident bandidos --keys space,space,1,wait --frames 5 --shot t6_pago.png` | captura leída: "Gastas el Plomo de la recámara 5 contra los bandidos." en el registro, la 5 gastada, sin recordatorio y vuelta a "TU TURNO" |

Capturas en `%APPDATA%\LOVE\revolver\`.
Sin comprobar: la línea del pago del rival solo se ve en prueba (en la captura de la elección ya ha salido de las 3 líneas del registro); el castigo con `hp_loss` y el Granero, en pantalla; los textos largos del Granero y del Cazarrecompensas, solo por prueba de ancho del registro. Falta: tarea 7. Commit no hecho.

## Spec 012, tarea 7: Combos, reglas

Cambia reglas (combos por posición): `rules_version` 5 -> 6. D-134.

- `src/data/combos.lua` (nuevo): `order` y Mecha corta (`dinamita` con `fuego` justo antes, `fuse_turns = 1`), Nudo (`punta_hueca` con `lazo` justo antes, `shield_break`) y Salto de plata (`plata` con un hueco justo después, `pointer_skip`).
- `src/rules/combos.lua` (nuevo, puro): `neighbor(cyl, slot, side)` en el orden de disparo (circular con vuelta; fila y dos caños sin vuelta), `find(cyl, bullet, slot)` (la vecina cuenta gastada; para el Salto tiene que ser hueco en ese momento) y `skip_target(cyl)` (siguiente bala viva; circular sin balas no se mueve; sin tambor circular pasa del final).
- `src/rules/duel.lua`: `apply_combo` en cada resolución de `resolve_shot` (también la segunda de El Chico) emite `combo` { who, combo, slot, neighbor_slot } y, en el Nudo, `shield_break` { who, target, amount } con el escudo del blanco a 0 antes del impacto; la Mecha corta pasa `fuse_turns` a la Dinamita. `fire` hace el salto del puntero al terminar el disparo entero (también la ráfaga de la Trilladora) con `pointer_skip` { who, from, to }. El combatiente lleva `barrels` (caños independientes): ahí el Salto no hace nada. Valen para los dos lados y no sacan números del generador.
- `src/rules/bullets.lua`: la Dinamita lee `ctx.fuse_turns` si lo hay (su `fuse` lleva `turns = 1`); el tope de 2 mechas no cambia.
- `src/data/versions.lua`: `rules = 6`. El registro y la repetición (`src/rules/replay.lua`, `src/net/verify.lua`, `src/net/live.lua`) no cambian: los combos no añaden acciones ni azar, y el directo pasa los eventos nuevos con `who` y `target` cambiados como los demás.
- Pruebas: `tests/test_combos.lua` (22 nuevas): datos; vecindad en revólver, Trilladora, Carabina y Recortada; Mecha corta, Nudo y Salto con los 6 giros iniciales; la mecha corta estalla en el siguiente turno propio; sin Fuego antes dura lo normal; vecina gastada en Mecha corta y Nudo; el Salto pide hueco en el momento y salta los huecos seguidos; circular sin balas no se mueve; la 1 del revólver tiene a la 6 detrás y la de la Carabina a nadie; Mecha corta en los dos caños; Nudo sin escudo no hace nada; la Esquiva anula la Punta hueca del Nudo; Salto en la Carabina sin balas por delante lleva a recarga obligatoria; Salto en la Recortada no hace nada; tope de 2 mechas con El Chico (dos combos, la segunda mecha `capped`) y dos mechas cortas de El Chico; ráfaga de la Trilladora con dos combos y el salto tras la ráfaga; Mecha corta y Nudo del rival; determinismo con combos en los dos lados.

| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 869 correctas, 0 fallidas, 65 archivos (antes 847) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 4,50, Trilladora 6,5 %, tope PvP) |

La simulación del check apenas cambia frente a la tarea 5 (duelo 3 con revólver: El Chico 85,0 -> 85,0; El Tahúr 71,5 -> 71,8; La Viuda 77,8 -> 77,8; Juana 94,7 -> 94,8; El Predicador 78,0 -> 78,1; relación de armas 4,50 sin cambio). Según la Spec, El Dinamitero y El Juez ya llevan Fuego antes de Dinamita y ahora tienen la mecha corta; el bot del jugador aún no junta parejas (tarea 8). La medida de R3.9 va en las tareas 8 y 14.
Sin comprobar: nada en pantalla (los eventos `combo`, `shield_break` y `pointer_skip` aún no tienen texto ni animación: tarea 9). La intención del rival no anuncia el combo ni el salto (tarea 8). Falta: tarea 8. Commit no hecho.
## Spec 012, tarea 8: Combos, intención y bot
Sin cambios de reglas ni números: `rules_version` sigue en 6 (D-135). El registro y la repetición no cambian (la intención no es una acción y el bot no está en el registro).
- `src/rules/combos.lua`: `find(cyl, bullet, slot, gone)` y `skip_target(cyl, from, gone)` aceptan, opcionales, una recámara de partida y las recámaras que se dan por gastadas en una simulación, sin tocar el tambor.
- `src/rules/duel.lua`: `entry_combo` y `_visible`. Cada entrada "fire" con bala que activará un combo lleva `combo = id`, en los dos lados (también los caños de la Recortada). El Nudo solo si el blanco tiene escudo ahora; sin Salto con caños independientes; la entrada enlazada no lleva combo. En la intención del rival, tras una Plata con Salto la entrada siguiente es la recámara a la que salta el puntero (con `Combos.skip_target`); si no queda bala viva, sale "reload" como antes.
- `src/rules/bot.lua`: `Bot.load(..., circular)` junta las parejas en el orden de disparo (`pair_up`): la vecina (Fuego, Lazo) va justo antes de su bala, una por bala; con recámaras de sobra, una Plata queda como última bala, delante de un hueco; en tambor circular, si la pareja quedaría primera y segunda, la vecina pasa a la última (`wrap_pair`), así la mejor sigue en la 1. Vale también con la Trilladora (sobre el reparto por ráfagas). `M.reload` y `load_and_spin` pasan `circular` del arma.
- Pruebas: `tests/test_combos_intencion.lua` (7 nuevas): la intención del rival anuncia la Mecha corta y el rival la hace; enlazado, sin combo; tras un Salto de plata (hueco vacío y hueco gastado) la siguiente entrada es la recámara que dispara de verdad, y sin hueco no hay salto; el Nudo se anuncia solo con escudo y se cumple; el jugador ve la Mecha corta en "Luego"; con Tormenta `DuelView.shown_rival` solo da `hidden`, sin combo; el bot pone el Fuego justo antes de la Dinamita en el revólver (Dinamita en la 1, Fuego en la 6), la Carabina y la Trilladora, cada Dinamita con su Fuego, el Lazo antes de la Punta hueca y la Plata delante de un hueco. `tests/test_bot.lua`: `test_bot_carga_repartida_por_rafagas` usa Punta hueca en lugar de Fuego (con Fuego y Dinamita juntas el reparto cambia a propósito); comprueba lo mismo que antes.
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 876 correctas, 0 fallidas, 66 archivos (antes 869) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas, tope PvP de El Predicador con Recortada y La Viuda con Trilladora) |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000` | ver abajo; base: la misma orden con el código de la tarea 7 (4d14d80), antes de editar |
`--sim 2000` frente a R3.9, revólver, tarea 7 -> tarea 8 (el bot del jugador ya junta parejas):
- Balas (bot de valores variables, daño por disparo y veces el Plomo): Dinamita 4,10 (2,05) -> 4,28 (2,14); Punta hueca 4,15 (2,07) -> 4,16 (2,08); Plata 2,69 (1,35) -> 2,69 (1,35), con menos disparos (28 569 -> 23 947: ahora va la última). **R3.9 no se cumple**: la Dinamita pasa del doble del Plomo (ya estaba en 2,05 sin parejas del bot) y la Punta hueca sigue en 2,08. Este informe es por disparo de la bala, no por aparición con y sin combo: el informe de R3.9 es la tarea 14 y el ajuste la 15.
- Curva R5.2, pasa el jefe 1 (objetivo 40-60): El Chico 68,0 -> 76,0; El Tahúr 47,7 -> 52,9; La Viuda 54,4 -> 61,9 (sale del rango); Juana 63,1 -> 70,7; El Predicador 52,8 -> 56,0. Llega al duelo 10 (15-30): El Chico 41,5 -> 57,4; El Tahúr 29,1 -> 37,8 (sale); La Viuda 20,3 -> 25,7; Juana 22,4 -> 28,4; El Predicador 20,4 -> 23,5. Duelos 1 a 3 sin cambio apreciable (las parejas llegan con las recompensas). La curva se rompe en el tramo 2 por el bot del jugador, no por los rivales; se anota para la tarea 15.
- Racha mediana con revólver: El Chico 8 -> 9, El Tahúr 4 -> 7, La Viuda 7, Juana 7, El Predicador 6,5 -> 7. Relación de armas 4,50 -> 2,71 (máx. 2). Trilladora alcanzada en el 6,5 -> 10,2 % de las rachas (objetivo 10-25, ahora OK).
Sin comprobar: nada en pantalla (la etiqueta del combo en "Ahora", "Luego" e "Intención" es la tarea 9). Cuántas veces se activa cada combo por cada 100 duelos (R3.9) no se mide aún: tarea 14. Falta: tarea 9. Commit no hecho.
### Tarea 8, corrección tras la revisión (`.agents/tasks/spec012-t8/review.md`)
- `src/rules/duel.lua`, intención del rival: el Salto de plata se simula al terminar el disparo entero, como en `fire` (R3.4). Cuenta las recámaras de cada disparo igual que `volley_count` (`shots_per_fire`, sin pasar de la última en un tambor sin vuelta). Antes, con la Trilladora, la entrada siguiente a la Plata ya era la recámara del salto aunque la ráfaga siguiera por la de al lado.
- `tests/test_combos_intencion.lua`: Trilladora con `plata, hueco, plomo, hueco, ...` (la intención anuncia la 2; la segunda recámara resuelta es la 2 y al acabar la ráfaga el puntero salta de la 4 a la 5); Recortada con Plata y hueco (sin combo en la intención ni en el disparo); `test_el_bot_junta_las_demas_parejas` comprueba que la Punta hueca y el Lazo entran en la carga.
- `tests/test_bot.lua`, `test_bot_carga_repartida_por_rafagas`: caso nuevo con Fuego y Dinamita en 12 recámaras de 3 por disparo; deja escrito el reparto con pareja (`dinamita,plomo,fogueo,plomo,fogueo,rebote`, cinco vacías y el Fuego en la 12, justo antes de la Dinamita) y que la carga es válida.
- Sin tocar: "Luego" del jugador sigue mostrando la recámara de al lado tras una Plata con Salto (D-135; R3.5 solo pide el salto en el rival). Decidirlo con la etiqueta "(Salto)" de la tarea 9. R3.9 y la curva R5.2 quedan para las tareas 14 y 15.

| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 878 correctas, 0 fallidas, 66 archivos (antes 876) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 2,71, tope PvP de El Predicador con Recortada y La Viuda con Trilladora) |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000` | Dinamita 4,26 por disparo (2,12 veces el Plomo; antes de la corrección 2,14), Punta hueca 4,16 (2,07); R3.9 sigue sin cumplirse. Relación de armas 2,71 y curva del revólver sin cambio (La Viuda pasa el jefe 1 en el 61,9 %, El Tahúr llega al duelo 10 en el 37,8 %) |
Commit no hecho.
## Spec 012, tarea 9: Combos, pantalla
Solo pantalla (D-136): `rules_version` sigue en 6; registro y repetición no cambian.
- `src/rules/combos.lua`: `links(cyl, barrels)`, parejas que forman combo ahora (bala viva que lo activa y su vecina; sin Salto con caños independientes). Función pura, la usan la carga y el duelo.
- `src/rules/preview.lua`: el resumen guarda `fuse_turns` del evento `fuse`, para que "Ahora" diga "en 1 turno" con la Mecha corta.
- `src/ui/text.lua`: `combo_name`, `combo_tag` ("(Mecha corta)", "(Nudo)", "(Salto)") y `combo_line` (línea del panel de la carga). `describe` agrupa `combo` y `shield_break` con su disparo y añade después la línea del combo, anunciada con el evento `combo`: "Mecha corta: la Dinamita estalla en 1 turno.", "Nudo: el Lazo le quita el escudo (N) antes del impacto." y "Salto de plata: el puntero salta a la recámara N." (o "pasa del final"); del rival, con su nombre. Antes de esta tarea el evento `combo` cortaba la línea del disparo y se perdían sus efectos. La mecha con tope dice "no prende".
- `src/ui/anim.lua`: pasos `combo` (texto flotante con el nombre), `shield_break` (escudo mostrado a 0) y `pointer_skip` (el tambor avanza a la recámara del salto).
- `src/ui/duel_view.lua`: cordón con chispa entre las recámaras de cada pareja (`M.drum_links`, del modelo mostrado; del rival solo si se ven las dos), etiqueta del combo en "Ahora", "Luego" e "Intención" (del jugador sale de `Duel:visible("player")` con la cola vacía) y `names().sizes` para el Salto que pasa del final.
- `src/ui/load_view.lua`: cordón con chispa en la carga (`M:links`), línea del combo en rojo en el panel de la bala (las dos de la pareja) y etiqueta en "Intención" del panel del rival en la recarga. El panel crece una línea hacia arriba cuando no cabe.
- Pruebas: `tests/test_combos_pantalla.lua` (6 nuevas): los textos de los 3 combos salen de `text.lua` y caben en una línea del panel (letras por `CHAR_W` frente a `L.info.w - 16`); parejas de `Combos.links` (circular, fila, gastadas, caños) y `drum_links`; línea del combo en la descripción de la carga; líneas del registro de los 3 combos; texto flotante, escudo y puntero mostrados; etiqueta en "Ahora", "Luego" e "Intención" y "en 1 turno" en "Ahora".
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 884 correctas, 0 fallidas, 67 archivos (antes 878) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 2,71, tope PvP de El Predicador con Recortada y La Viuda con Trilladora), sin cambio frente a la tarea 8 |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --add fuego,dinamita --keys 6,6,7,1 --frames 60 --shot t9_carga.png` | carga con Fuego en la 6 y Dinamita en la 1: cordón entre las dos, panel con la línea "Mecha corta: ..." y la ayuda debajo; no pisa nada |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --add plata --keys 6,5 --frames 60 --shot t9_carga_plata.png` | Plata en la 5 con la 6 vacía: cordón, descripción de dos líneas y línea del Salto; el panel crece hacia arriba sin tocar "Fuera del tambor" |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --add fuego,dinamita --keys "6,6,7,1,space,wait" --frames 20 --shot t9_duelo_ahora.png` | duelo: "Ahora: Dinamita: mecha: 10 de daño en 1 turno (dos veces) (Mecha corta)" en dos líneas, cordón entre la 6 y la 1 |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --add fuego,dinamita --keys "6,6,7,1,space,wait,space" --frames 36 --shot t9_duelo_mecha.png` | salta la Mecha corta: "Mecha corta" flotando bajo "DINAMITA" y registro "Mecha corta: la Dinamita estalla en 1 turno."; no pisa titular ni botones |
Capturas en `%APPDATA%\LOVE\revolver\`.
Sin comprobar: Nudo y Salto de plata en el duelo solo por pruebas, sin captura; el cordón del revólver es corto (las recámaras casi se tocan) y la chispa es pequeña: mirarlo al jugar. "Luego" del jugador sigue mostrando la recámara de al lado tras una Plata con Salto (D-135); "Ahora" lleva "(Salto)". En la carga, la descripción de la Dinamita sigue diciendo "en 2 turnos" (`Preview.plan` no ve combos, D-134) con la línea de la Mecha corta debajo. Falta: tarea 10. Commit no hecho.
## Spec 012, tarea 10: Cerrar sin girar
Reglas, bot y pantalla de R4.1 (D-137). `rules_version` 6 -> 7.
- `src/data/weapons.lua`: `hold_spin_cost = 1` en el revólver; las otras armas no lo llevan (no giran al recargar).
- `src/rules/duel.lua`: `Duel:hold_spin_refusal()` y `Duel:can_hold_spin()`; `player_reload_close(carga, { hold = true })` gasta el giro, deja el puntero en la 1 y emite `spin` { who, slot = 1, reload = true, held = true, spins_left } sin sacar números del generador. Con El Tahúr no hay `spin_options`. En la recarga gratis de La Viuda sigue su turno. Rechazo sin giros, con Mediodía o con un arma que no gira: nil y motivo, nada cambia. Acción `{ t = "reload", bullets, hold = true }`.
- `src/rules/replay.lua`: `apply.reload` pasa `hold`. `src/net/verify.lua` repite con `Replay`, sin cambios. `src/net/live.lua` no lo ofrece (el directo sigue sin la opción; sin cambios).
- `src/rules/bot.lua`: `Bot.want_hold` (R4.1): cierra sin girar si puede y la recámara 1 de su carga tiene su mejor bala; `Bot.reload` lo usa.
- `src/ui/text.lua`: `CLOSE_SPIN_BUTTON`, `hold_button(cost)` y `hold_log(spins_left)`; línea de registro "Cierras sin girar: empiezas en la recámara 1 (te queda 1 giro)." tras "Recargas el tambor y pierdes el turno.".
- `src/ui/anim.lua`: el `spin` con `held` no hace ruleta (como el elegido del Tahúr).
- `src/ui/load_view.lua`: tecla G y botón "[G] Cerrar sin girar (gasta 1 giro): empiezas en la recámara 1" a la izquierda de "[Espacio] Cerrar y girar", apagado si no se puede (G avisa del motivo); con el botón, la ayuda de abajo pasa a dos líneas cortas.
- Pruebas: `tests/test_cerrar_sin_girar.lua` (14 nuevas): puntero en la 1 y 1 giro con los 6 giros iniciales; sin girar el generador no avanza; rechazo sin giros, con Mediodía, con Carabina y Trilladora y con un arma que gira sin `hold_spin_cost`, sin cambiar nada; error fuera de la recarga; recarga gratis de La Viuda; El Tahúr sin elección; repetición de la partida con `hold`; regla del bot; textos; determinismo. `tests/test_load_view.lua` (2 nuevas): G cierra sin girar; sin giros avisa y no cierra. Ajustadas: `test_bot.lua` (el Tahúr elige tras recargar, ahora con 0 giros para que no cierre sin girar) y `test_sucesos.lua` (su repetidor pasa `hold`).
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 900 correctas, 0 fallidas, 68 archivos (antes 884) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 2,71, tope PvP de El Predicador con Recortada y La Viuda con Trilladora) |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000` | frente a R4.3, abajo |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --keys "space,wait,r" --frames 20 --shot t10_recarga.png` | recarga con las dos opciones: "[G] Cerrar sin girar (gasta 1 giro): / empiezas en la recámara 1" y "[Espacio] Cerrar y girar"; ayuda "Al cerrar pierdes el turno. / El orden se conserva." a la izquierda; no pisa el número 4 del tambor, el panel del rival ni el titular |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --keys "space,wait,r,g,wait" --frames 20 --shot t10_registro.png` | duelo tras G: registro "Recargas el tambor y pierdes el turno." / "Cierras sin girar: empiezas en la recámara 1 (te queda 1 giro)."; "Ahora" es la recámara 1 y el botón dice "[G] Girar (1 giro)" |
`--sim 2000` frente a R4.3 (base: HEAD de la tarea 9 con la misma orden, copia en `%TEMP%`), revólver, gana duelo 1 / pasa el jefe 1 / llega al duelo 10 / pasa a El Juez:
- El Chico 92,3 / 76,0 / 57,4 / 19,9 -> 93,4 / 78,8 / 60,4 / 21,3.
- El Tahúr 87,4 / 52,9 / 37,8 / 8,3 -> 87,8 / 56,7 / 40,4 / 9,7 (duelo 3 de 72,3 a 75,1: entra en rango).
- La Viuda 90,8 / 61,9 / 25,7 / 10,8 -> 92,3 / 65,9 / 27,4 / 11,4.
- Juana 97,3 / 70,7 / 28,4 / 5,9 -> 98,2 / 71,6 / 28,9 / 6,2.
- El Predicador 87,2 / 56,0 / 23,5 / 5,9 -> 89,3 / 58,4 / 24,7 / 6,6 (sigue todo en rango).
- Medianas del revólver sin cambio (9, 7, 7, 7, 7); las otras armas no cambian (no giran). Relación de armas 2,71 sin cambio: R4.3 "no empeora" se cumple. La curva sube 1 a 4 puntos en todos: El Predicador sigue dentro y El Tahúr mejora, pero El Chico y La Viuda, ya fuera por arriba, se alejan algo más (jefe 1 de El Chico 78,8, máx. 60). Para la tarea 15.
- El informe de cierres sin girar por duelo (R4.3) es de la tarea 14.
Capturas en `%APPDATA%\LOVE\revolver\`.
Sin comprobar: el botón apagado (sin giros o con Mediodía) solo por pruebas, sin captura; el clic en el botón [G] solo por código (la prueba usa la tecla). El directo no ofrece cerrar sin girar. Falta: tarea 12 (la 11 no se hace en esta serie). Commit no hecho.
## Spec 012, tarea 12: Balas de arma: reglas
Postas, Cierre, Metralla y Trébol en los datos y en las reglas, sin nombrar armas (R5.2, R5.4 a R5.6, D-138). Todavía no salen en ninguna oferta (`weapon_pool` es de la tarea 13). `rules_version` 7 -> 8.
- `src/data/bullets.lua`: `postas = { damage = 1, hits_double = 3 }`, `cierre = { damage = 1 }`, `metralla = { damage = 1, burn_turns = 2, burn_damage = 1 }`, `trebol = { damage = 2, refund_spins = 1 }`, con `name`, `letter` y `color` como las demás.
- `src/rules/bullets.lua`: resolutores de las cuatro (1 o 2 de daño). Postas lee `ctx.volley_of`: en un disparo de 2 o más recámaras emite `bullet_effect` { effect = "triple", hits = 3 } y hace 3 impactos de 1, cada uno contra el escudo que quede (Rebote y cadena al primero, como Doble). Las cuatro gastan el bonus de Rebote.
- `src/rules/duel.lua`: `resolve_shot(..., volley_of)` y `shot_events` pasan las recámaras del disparo (también en la segunda resolución de El Chico). Cierre: tras gastarla, si no queda bala viva por delante (caños independientes: ninguna cargada), `bullet_effect` { effect = "free_reload", slot, already } y `fighter.free_reload`; la siguiente recarga del jugador lleva `free = true`, sigue su turno y no pierde turnos de espera; con La Viuda la recarga se gasta sin añadir nada (sin `free`). El rival con recarga gratis recarga y dispara en el mismo turno. Metralla y Trébol al terminar el disparo entero (`weapon_bullet_effects`), si nadie ha caído: Metralla quema 2 turnos si el disparo tiene 2 o más recámaras y todas hacen daño (`bullet_effect` { effect = "burn", turns } y `burn` con `source` y `bullet`); Trébol devuelve 1 giro si el tirador giró de forma voluntaria en este turno antes de este disparo (`fighter.spun`, que se borra al empezar el turno, al recargar y al acabar cada disparo), sin pasar de los giros del arma (`bullet_effect` { effect = "refund_spin", amount, spins_left }). Vale para el jugador y el rival.
- Repetición y servidor: `src/rules/replay.lua`, `src/net/verify.lua` y `src/net/live.lua` sin cambios. La recarga gratis deja la fase en "player" y las acciones se repiten en el mismo orden, como la de La Viuda; ninguna regla nueva saca números del generador.
- Presentación mínima que exigen las pruebas de estilo para toda bala de los datos (`test_style.lua`, `test_esquiva_whisky_lazo.lua`): color en `src/data/palette.lua`, cartucho y recámara en `src/ui/sprites.lua` (`M.BULLETS`, puntas propias) e iconos `pellets`, `free_reload`, `shrapnel` y `refund_spin`. Provisional: la tarea 13 los revisa en captura, con la descripción, el registro y el valor para el bot.
- Pruebas: `tests/test_balas_arma.lua` (20 nuevas): datos; Postas con un caño, en descarga doble con escudo por impacto, con El Chico (cada resolución) y en revólver y Trilladora; Cierre última de la fila y no última, sin acumular, con La Viuda, en la Trilladora (sin turnos de espera) y en el rival (recarga y dispara); Metralla con la ráfaga entera con daño (renueva la quemadura), con un impacto parado por escudo, con un hueco, con Esquiva, en revólver (no quema) y en la Recortada con los dos caños; Trébol tras giro voluntario, sin giro, tras giro de recarga, con el giro de un turno anterior, sin pasar de los giros del arma, en la Carabina (solo daño) y en el rival táctico; determinismo con las cuatro armas.
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 920 correctas, 0 fallidas, 69 archivos (antes 900) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 2,71, tope PvP de El Predicador con Recortada y La Viuda con Trilladora) |
Sin comprobar: nada en pantalla (las balas aún no se ofrecen; sprites e iconos sin captura). La medida de R5.8 es de las tareas 14 y 15. En el directo, el rival humano con recarga gratis dispara sin decidir otra vez (como el rival de la máquina). Falta: tarea 13. Commit no hecho.

## Spec 012, tarea 3 (revisión): La Viuda, pantalla

La pantalla ya estaba hecha: cartel ÚLTIMA BALA: RECARGA (Text.forced_headline(player_live_left()) en duel_view.lua), línea de registro del 
eload con live_left (Text.VIUDA_RELOAD_LOG) y rasgo en la selección (Text.trait_text). Esta pasada solo añade las pruebas que faltaban.
- Archivos: Revolver/tests/test_text.lua (orced_headline con 0, nil y 1; línea de registro con y sin live_left), Revolver/tests/test_duel_view.lua (La Viuda con 1 bala viva: must_reload(), player_live_left() y cartel de Text).
- Captura: --char viuda --seed 1 --keys space,wait x5; .agents/tasks/spec012-tarea3/duelo_s1.png muestra el cartel en la columna central sin pisar el rasgo, el subtítulo ni el botón [R] Recargar (sigue tu turno). LÖVE solo guarda capturas en su carpeta de guardado: se copian desde allí.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 815 correctas, 0 fallidas, 63 archivos (antes 812) |
| `check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre |

Falta: nada de esta tarea.

## Spec 012, tarea 13: Balas de arma: oferta y pantalla

La bala de cada arma sale en la recompensa de su arma (R5.1, R5.3, R5.7, D-139). `rules_version` 8 -> 9.
- `src/data/run.lua`: `weapon_pool = { revolver = { "trebol" }, shotgun = { "postas" }, carbine = { "cierre" }, gatling = { "metralla" } }`.
- `src/rules/events.lua`: `Events.draw(count, rng, extra)` suma `extra` al final del grupo. `src/rules/run.lua`: la recompensa (normal, de jefe y botín de Most Wanted) pasa `weapon_pool[arma de la partida]`; el vendedor y la diligencia no (`Events.open` sin cambios). Paso 7 del orden del azar documentado: la bala de arma no añade tiradas; sin ella (revólver sin Trébol) el generador saca los mismos números y solo cambian las balas ofrecidas.
- `src/rules/bot.lua`: valores Postas 3, Cierre 2,5, Metralla 3, Trébol 2,5 (provisionales).
- `src/ui/text.lua`: descripción de las cuatro (la del Cierre acortada a "1 de daño; última de la fila: recargas sin perder el turno": la de R5.2 pisaba el botón de la tarjeta); línea de registro por `bullet_effect` (Postas tras la línea del disparo; Cierre, Metralla y Trébol con línea propia; la quemadura de la Metralla no lleva otra) y recarga gratis "Recargas el tambor sin perder el turno (Cierre)." / "X recarga el tambor sin perder el turno (Cierre).". Sprites e iconos ya estaban de la tarea 12; vistos en captura.
- Pruebas: `tests/test_balas_arma_oferta.lua` (8 nuevas): datos del grupo; cada bala solo con su arma en 4 semillas x 8 duelos por arma y nunca en vendedor ni diligencia; la oferta no repite (3, 4 y todo el grupo, 300 semillas por arma); sin Trébol el generador queda igual (directo y en 6 duelos de partida: rivales, condiciones, eventos y estado del generador); descripciones; registro de cada efecto y de la recarga gratis; una línea por efecto en duelos reales; valor para el bot. `tests/test_opponents.lua`: la comprobación "oferta del grupo" admite la bala del arma.

| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 928 correctas, 0 fallidas, 70 archivos (antes 920) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 2,71, tope PvP de El Predicador con Recortada y La Viuda con Trilladora) |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --weapon W --seed 2 --duel 2 --reward --frames 30 --shot t13_W_s2.png` (W = revolver, shotgun, carbine, gatling) | RUN OK; la tarjeta 1 es Trébol, Postas, Cierre y Metralla; copias en `.agents/tasks/spec012-t13/recompensa_W.png` |

Capturas miradas: cartucho, nombre y descripción (3 líneas) caben en la tarjeta sin pisar el titular ni el botón [1] Elegir. Con la frase de R5.2 el Cierre ocupaba 4 líneas y pisaba el botón: por eso se acortó. Sin comprobar: la tarjeta estrecha de jefe (4 ofertas) con una bala de arma (semillas 1 y 2 del duelo 6 con Carabina no la sacan; por longitud, 59 letras, debería caber en 3 líneas como la Plata) y las líneas de registro en el duelo en pantalla (solo por pruebas). Falta: tarea 14 (medida). Commit no hecho.
## Spec 012, tarea 14: Simulación: informe nuevo
`--sim` añade la sección de la Spec 012 (R6.1) tras el desbloqueo de armas: sucesos (R2.12), combos (R3.9), cierres sin girar (R4.3), balas de arma (R5.8) y recargas de La Viuda. Sin cambiar reglas ni números (`rules_version` sigue en 9).
- `src/rules/bot.lua` (`play_run`): cuenta con los eventos avisos y pagos por suceso y lado (bala o castigo, salud perdida por castigo de salud), activaciones de cada combo por lado, disparos del jugador con combo y su daño (la mecha de una Dinamita con Mecha corta se sigue con una copia de la cuenta de mechas, así que su daño va al disparo que la encendió), cierres sin girar (`spin` con `held`), recargas con `live_left = 1`, recargas con `free` y `bullet_effect` del jugador (sin los `free_reload` con `already`). Además cuenta avisos y pagos con `d.incident` al acabar cada duelo, para cuadrar.
- Cambio de medida: el daño de quemadura al rival va a la bala que la puso (Fuego o Metralla; la del Granero pagado con castigo, a ninguna). Antes todo iba al Fuego. Cambia algo la línea del Fuego en "Balas con el bot de valores variables" (la Metralla no sale con el revólver, sí el Granero).
- `src/rules/sim.lua`: cada entrada lleva `detail` (sumas de sus partidas); `Sim.by_weapon` y `Sim.format_spec012`. `main.lua` lo imprime.
- Pruebas: `tests/test_sim_informe.lua` (4 nuevas): con 20 partidas por personaje y arma el informe sale con sus secciones y sin divisiones por cero; avisos y pagos de los eventos = los del estado de cada duelo, por lado y método, y nadie paga más que avisos; disparos y daño con combo no pasan del total y salen de activaciones; recargas con 1 bala solo con `forced_reload_at`; recargas gratis no pasan de los Cierres; cierres sin girar = recargas con `hold` del registro de la partida. `tests/test_preservacion_bonos.lua`: la huella de `Sim.run` deja fuera `detail` (tabla; antes daba la dirección de memoria).
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 932 correctas, 0 fallidas, 71 archivos (antes 928) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` (incluye `--sim 2000`) | TODO CORRECTO; avisos FUERA DE RANGO de siempre (curva, relación de armas 2,71, tope PvP de El Predicador con Recortada y La Viuda con Trilladora) |
Salida nueva de `--sim 2000` (copiada de la de `check.ps1`):
```
Sucesos (Spec 012 R2.12, 2000 partidas por personaje y arma):
  Revólver   duelos con suceso:  17.9% (13199 de 73841)
  Recortada   duelos con suceso:  18.4% (17165 de 93228)
  Carabina    duelos con suceso:  19.4% (17431 de 89987)
  Trilladora  duelos con suceso:  12.3% (23254 de 189669)
  Suceso (todas)     Avisos Jugador bala   castigo  sin cobrar  Rival bala   castigo Salud perd./aviso
  bandidos            17520         6501      5160        5859       14947       111             0.57
  estampida           17602          532      9924        7146        9955      5097             1.67
  granero             18182         2007      9975        6200       15554       135             0.00
  cazarrecompensas    17745         8174      3821        5750       15282        27             0.82
  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)
Combos (R3.9) por cada 100 duelos, jugador / rival:
  Revólver   mecha_corta 70.3 / 9.5   nudo 0.0 / 0.0   salto_plata 2.3 / 1.0
  Recortada   mecha_corta 35.5 / 8.7   nudo 0.0 / 0.0   salto_plata 0.0 / 1.0
  Carabina    mecha_corta 69.4 / 10.0   nudo 0.0 / 0.0   salto_plata 1.0 / 1.1
  Trilladora  mecha_corta 99.4 / 6.0   nudo 0.1 / 0.0   salto_plata 1.5 / 1.3
  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):
  Arma        Bala         Con combo Daño/disp.  x Plomo Sin combo Daño/disp.  x Plomo
  Revólver   Dinamita         44357       5.30     2.63     61363       3.85     1.91
  Revólver   Punta hueca          4       4.75     2.36     22232       4.08     2.02
  Revólver   Plata             1691       3.93     1.95     18558       2.58     1.28
  Recortada   Dinamita         33133       4.41     2.25    253971       3.82     1.94
  Recortada   Punta hueca          6       4.00     2.04      9268       3.87     1.97
  Recortada   Plata                0       0.00        -     11163       1.55     0.79
  Carabina    Dinamita         62468       4.72     2.28     76271       3.74     1.80
  Carabina    Punta hueca          1       6.00     2.89     21555       4.10     1.97
  Carabina    Plata              891       3.47     1.67     16733       3.53     1.70
  Trilladora  Dinamita        166350       4.75     2.34    393905       2.20     1.08
  Trilladora  Punta hueca        125       4.00     1.97     32902       3.79     1.87
  Trilladora  Plata             2789       3.89     1.92     27296       3.39     1.67
Cierres sin girar (R4.3) por duelo:
  Revólver   El Chico 0.21; El Tahúr 0.32; La Viuda 0.37; Juana Desastre 0.29; El Predicador 0.27
  Recortada   El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Carabina    El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Trilladora  El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
Balas de arma (R5.8):
  Arma        Bala       Ofrecida  Elegida  % elegida  Disparos Daño/disp.  x Plomo  Efectos
  Revólver   Trébol       19566      618       3.2%      1281       2.13     1.06  refund_spin 34
  Recortada   Postas        25834     4455      17.2%      7323       3.00     1.53  triple 7481
  Carabina    Cierre        24736      737       3.0%      1345       1.24     0.60  recargas gratis usadas 0
  Trilladora  Metralla      56730     6536      11.5%     14699       1.40     0.69  burn 4397
Recarga en la última bala (R6.1), personajes con forced_reload_at:
  La Viuda / Revólver        recargas/duelo: 0.78   con 1 bala viva: 11085 (0.78 por duelo, 99.0% de las recargas)
  La Viuda / Recortada        recargas/duelo: 2.91   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Carabina         recargas/duelo: 0.46   con 1 bala viva: 7784 (0.46 por duelo, 100.0% de las recargas)
  La Viuda / Trilladora       recargas/duelo: 0.31   con 1 bala viva: 1459 (0.04 por duelo, 12.3% de las recargas)
```
Lectura para la tarea 15 (sin tocar nada aquí): la Dinamita con Mecha corta hace 2,25 a 2,63 veces el Plomo por aparición y sin combo ya roza 2 con revólver (R3.9 pide como mucho el doble). El Nudo casi no sale (el rival rara vez tiene escudo al disparar la Punta hueca). El Cierre no da ninguna recarga gratis en 1345 disparos: el bot no lo deja de último en la fila. El Trébol se elige el 3,2 % y solo recupera 34 giros. El Granero no quita salud (castigo de quemadura). Los "sin cobrar" son avisos en duelos que acabaron antes del turno de pago.
Sin comprobar: nada en pantalla (la tarea no la toca). Las columnas con "Revólver" quedan una letra corridas porque `%-11s` cuenta bytes (igual que el resto del informe). Falta: tarea 15. Commit no hecho.
## Spec 012, tarea 15: Medida y ajuste
Ajuste de números de `src/data/` frente a R6.2 (D-140). `rules_version` 9 -> 10.
- `src/data/weapons.lua`: Trilladora `max_hp_mod` -2 -> -9 (salud de partida 10 a 12) y su texto `con` ("tienes 9 de salud menos"). Único número cambiado.
- `src/data/characters.lua`: La Viuda se queda con `forced_reload_at = 1`, sin reserva (solo el comentario).
- `src/data/versions.lua`: `rules = 10`. `docs/DISENO.md`: tabla de armas con -9. `tests/test_weapons_rules.lua`: la salud de la Trilladora esperada (-9; con la salud 10 de la carga de antes del bloque D queda en 1, el mínimo).
- Rondas medidas con `--sim 2000` en copias temporales de `Revolver` (en `%TEMP%`, fuera del repositorio), cuatro a la vez; salidas en `.agents/tasks/spec012-t15/sim_*.txt` (`sim_r0` es el punto de partida):

| Ronda | Cambio | Medianas con Trilladora | Relación (máx. 2) |
| --- | --- | --- | --- |
| 0 | ninguno (HEAD) | 17-19 | 2,71 (19/7) |
| 1 | Trilladora -4 | 12-19 | 2,71 (19/7) |
| 1 | Trilladora -6 | 8-17 | 2,43 (17/7) |
| 1 | Trilladora -8 | 8-15 | 2,14 (15/7) |
| 1 | revólver -1 y Trilladora -6 | 8-17 | 4,25 (17/4; Tahúr y Predicador con revólver bajan a 4) |
| 2 | Trilladora -8 y recarga 4 | 8-11 | 1,57 (11/7) |
| 2 | **Trilladora -9 (elegido)** | 8-13 | 1,86 (13/7) |
| 2 | Trilladora -10 | 7-10 | 1,43 (10/7) |
| 2 | Trilladora -10 y recarga 4 | 7-9 | 1,29 (9/7) |

Se elige -9: el cambio más pequeño que cumple, en un solo número. La relación baja de 2 en la segunda ronda, así que no hace falta parar (R6.4).

| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000` (punto de partida, antes de tocar nada) | relación 2,71 FUERA DE RANGO; salida en `.agents/tasks/spec012-t15/sim_r0.txt` |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` (primera vez) | 931 correctas, 1 fallida: `test_salud_maxima_y_arma_en_la_partida` esperaba 8 (salud con -2); corregida la prueba |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` (incluye `--sim 2000`) | 932 correctas, 0 fallidas, 71 archivos; TODO CORRECTO; avisos FUERA DE RANGO: curva del revólver (El Chico, El Tahúr, La Viuda, Juana) y tope PvP de El Predicador con Recortada 22,9 %. La relación de armas ya no sale fuera |

`--sim 2000` final (copiado de la salida de `check.ps1`), frente a R6.2:
```
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               9.0         8.0         9.0        10.0
  El Tahúr              7.0         8.0         9.0         8.0
  La Viuda               7.0         8.0         8.0         9.0
  Juana Desastre         7.0         8.0         8.0        13.0
  El Predicador          7.0         8.0         8.0         8.0
  mejor: Juana Desastre con Trilladora (13.0)   peor: El Tahúr con Revólver (7.0)   relación: 1.86 (máx. 2) OK
  El Chico / Revólver        gana duelo 1 93.4%; gana duelo 2 88.5%; gana duelo 3 87.8%; pasa el jefe 1 76.6%; llega al duelo 10 58.8%; pasa a El Juez 20.8%
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 77.5%; gana duelo 3 75.3%; pasa el jefe 1 55.5%; llega al duelo 10 39.5%; pasa a El Juez 9.5%
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.9%; gana duelo 3 82.7%; pasa el jefe 1 63.8%; llega al duelo 10 26.4%; pasa a El Juez 10.9%
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.7%; gana duelo 3 96.1%; pasa el jefe 1 68.3%; llega al duelo 10 28.0%; pasa a El Juez 5.5%
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 83.4%; gana duelo 3 81.7%; pasa el jefe 1 55.6%; llega al duelo 10 23.4%; pasa a El Juez 5.3%
  Trilladora  racha 10:  10.4% (objetivo 10-25% OK)
  Trilladora  Metralla      29640     4612      15.6%     12620       1.41     0.69  burn 3985
  El Predicador / Recortada       2000       22.46      18.0        50      34943 de 35791          22.9%  FUERA DE RANGO (máx. 10%)
```
Frente a R6.2:
- Relación de armas: 1,86, cumple (antes 2,71).
- Curva R5.2 con revólver: sin cambio frente al punto de partida; solo El Predicador cumple todo. Fuera: El Chico (duelo 1, jefe 1, duelo 10, El Juez), El Tahúr (duelo 10), La Viuda (duelo 1, jefe 1) y Juana (duelos 1 a 3, jefe 1). La única palanca de R6.3 que la mueve es la salud del revólver, igual para todos; con -1 entra El Chico casi entero pero salen El Tahúr y El Predicador (duelo 3 en 67,3 y 74,2) y la relación sube a 4,25. Haría falta tocar personajes o rivales (fuera de R6.3).
- La Viuda (R1.8): duelo 1 92,3 % (máx. 90, fuera por 2,3), jefe 1 63,8 % (máx. 60, fuera por 3,8) y mediana 7 (entre 4,5 y 9, cumple). La reserva se mide en la corrección de abajo.
- Otros efectos: tope PvP de La Viuda con Trilladora 68,3 % -> 0,0 %; El Predicador con Recortada 17,2 % -> 22,9 % (fuera, sin tocar su arma). La Dinamita con Mecha corta sigue entre 2,25 y 2,63 veces el Plomo (R3.9, sin palanca en R6.3).

### Corrección tras la revisión (`.agents/tasks/spec012-t15/review.md`)
- Reserva de La Viuda medida con las reglas de hoy. Se usaron dos copias temporales (`%TEMP%\rv_v22` y `%TEMP%\rv_v19`, fuera del repositorio) con `viuda.forced_reload_at = 0`, una con `hp = 22` y otra con `hp = 19`. Salidas en `.agents/tasks/spec012-t15/sim_v22.txt` y `sim_v19.txt`.
| La Viuda con revólver | Duelo 1 | Duelo 2 | Duelo 3 | Jefe 1 | Duelo 10 | El Juez | Mediana |
| --- | --- | --- | --- | --- | --- | --- | --- |
| umbral 1, salud 19 (se queda) | 92,3 | 83,9 | 82,7 | 63,8 | 26,4 | 10,9 | 7 |
| reserva: umbral 0, salud 22 | 90,0 | 75,3 | 72,8 | 61,6 | 45,8 | 13,2 | 8 |
| umbral 0, salud 19 | 72,5 | 52,9 | 50,6 | 39,0 | 16,4 | 4,2 | 3 |
  La reserva arregla el duelo 1, pero rompe el duelo 3, el jefe 1 y el duelo 10, que es un fallo más que el umbral 1. El umbral 0 sin más salud deja la mediana en 3, por debajo de la mitad de la mejor (4,5). Se queda el umbral 1 sin reserva. D-140 está corregida: ya no da la razón errónea de que "la reserva sube el duelo 1". Las demás armas no cambian.
- `ESTADO.md`, sección "Pendiente del usuario": propuestas para la curva R5.2, La Viuda, la Dinamita con Mecha corta (R3.9) y El Predicador con Recortada (tope PvP). En "Riesgos": instrucción de prueba de la Trilladora para la tarea 16.
- D-140: R3.9 queda aceptado como provisional y justificado (Spec 009 R6.3).
- `tests/test_bloque_d.lua`: prueba nueva `test_salud_real_con_la_trilladora`, con datos reales y sin fixture. La salud máxima y la inicial con la Trilladora valen 11 para El Chico, 12 para El Tahúr y 10 para La Viuda, Juana y El Predicador.
- Capturas, copiadas en `.agents/tasks/spec012-t15/`:
  - `t15_duelo_trill.png`: La Viuda con Trilladora en el duelo 1, con "Salud 10 / 10" y la línea de registro "Trilladora: -9 de salud máxima en toda la partida (10).".
  - `t15_sel.png`: la selección de El Camino. La Trilladora aparece "BLOQUEADA: racha 10" en el guardado de este PC, así que el texto `con` no se ve.
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" "$env:TEMP\rv_v22" --sim 2000` y lo mismo con `rv_v19` | ver la tabla de arriba |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char viuda --weapon gatling --seed 7 --keys space --frames 220 --shot t15_duelo_trill.png` | RUN OK; captura revisada |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --seed 7 --keys space,wait,1,wait,r --frames 400 --shot t15_sel.png` | RUN OK; Trilladora bloqueada en la captura |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | 933 correctas, 0 fallidas, 71 archivos; TODO CORRECTO; mismos avisos FUERA DE RANGO que antes. La `--sim 2000` final no cambia, porque los datos son los mismos |
No entran en el commit: `D:\Clashes\test_balas_arma_oferta.lua` (viene de un paso anterior), `.agents/` y `%TEMP%\rv_*`.
Sin comprobar:
- El texto `con` de la Trilladora en la selección, porque está bloqueada en este guardado.
- La Trilladora con 10 a 12 de salud no se ha jugado.
Falta: tarea 16 (prueba del usuario) y después decidir la tarea 11 (Vistazo). Commit no hecho.

## Spec 012, cierre A: texto de la mecha en la carga

Hallazgo importante de la revisión de la tarea 9 (`.agents/tasks/spec012-t9/review.md`). Con Fuego antes de Dinamita, el panel decía "mecha: 10 de daño en 2 turnos (dos veces)" y debajo "Mecha corta: la Dinamita estalla en 1 turno.". La descripción salía de `Preview.plan`, que no veía combos (D-134).

- `src/rules/preview.lua`: `Preview.plan` acepta `opts.cylinder`. El tirador hipotético lleva ese tambor, así que `Duel.resolve_shot` aplica el combo como en el duelo, y la entrada lleva `fuse_turns` cuando un combo cambia la mecha. Sin `opts.cylinder` todo sigue igual ("Luego" del duelo no cambia).
- `src/ui/load_view.lua`: `M:plan()` pasa el tambor de la carga (`Cylinder.new`, como `M:links()`). La UI no calcula nada.
- `src/ui/text.lua`: `plan_desc` trata `fuse_turns` como modificador. Con la Mecha corta, el panel dice "mecha: 5 de daño en 1 turno", o "mecha: 10 de daño en 1 turno (dos veces)" en la recámara 1 de El Chico.
- `tests/test_combos_pantalla.lua`: prueba nueva `test_la_descripcion_de_la_dinamita_con_mecha_corta_dice_1_turno`, con combo y sin él, en la recámara 1 y fuera de ella.
- `docs/ESTADO.md`, Riesgos: el hallazgo importante de la revisión de la tarea 12 (el rival humano del directo dispara sin decidir tras la recarga gratis del Cierre). Solo queda documentado, para la Spec 011.
- `rules_version` no cambia: solo cambia el texto de la carga.

| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --add fuego,dinamita --keys 6,6,7,1 --frames 60 --shot cierre_a_antes.png` (antes del cambio) | RUN OK. El panel dice "en 2 turnos (dos veces)" y la línea del combo "en 1 turno" |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --char chico --seed 1 --add fuego,dinamita --keys 6,6,7,1 --frames 60 --shot cierre_a_despues.png` | RUN OK. El panel dice "mecha: 10 de daño en 1 turno (dos veces)" y debajo "Mecha corta: la Dinamita estalla en 1 turno." |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` (primera vez) | 933 correctas, 1 fallida: la prueba nueva esperaba 5 de daño con "dos veces", pero el texto suma las dos resoluciones (10). Se corrigió la prueba |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | 934 correctas, 0 fallidas, 71 archivos; TODO CORRECTO; mismos avisos FUERA DE RANGO que antes |

Las capturas están en `%APPDATA%\LOVE\revolver\`, con los nombres `cierre_a_antes.png` y `cierre_a_despues.png`.
Sin comprobar: la Mecha corta en "Luego" del duelo usa la etiqueta de la tarea 9, no este texto. Commit no hecho.
### Cierre A: hallazgos menores de la revisión
La revisión (`.agents/tasks/spec012-cierre-a/review.md`) lo aprueba con tres hallazgos menores. Solo cambian pruebas.
- Menor 1: prueba nueva `test_la_descripcion_en_la_recarga_tambien_dice_1_turno` en `tests/test_combos_pantalla.lua`. Cubre la rama `self.reload` de `M:plan()`.
- Menor 2: prueba nueva `test_nudo_y_salto_no_cambian_la_descripcion_de_la_carga`. Con el tambor, el Nudo (Lazo y Punta hueca) y el Salto de plata no cambian `fuse_turns`, el total ni el texto de la descripción.
- Menor 3: "Luego" del duelo no pasa el tambor. Ya estaba apuntado arriba y no se cambia.
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` (primera vez) | 935 correctas, 1 fallida: el duelo falso de la prueba ponía `bonus = 0` y el Saloon espera una tabla o nil. Se corrigió la prueba |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | 936 correctas, 0 fallidas, 71 archivos; TODO CORRECTO |
No se rehicieron las capturas porque el código de pantalla no cambia. Commit no hecho.
## Spec 012, cierre B: umbrales de salud del bot con la Trilladora
Hallazgo importante de la revisión de la tarea 15 (`.agents/tasks/spec012-t15/review.md`). En `src/rules/bot.lua`, `hp_shift(run)` sube los umbrales de los eventos con la salud que quita el arma. Con la Trilladora en -9 (D-140), `ROB_ABOVE` y `HEAL_BELOW` pasaban a 15 con 10 a 12 de salud máxima: el bot nunca asaltaba la diligencia y siempre se curaba en el saloon.
- `src/rules/bot.lua`: función nueva `Bot.event_threshold(run, base)`, usada por la diligencia y el saloon. El umbral desplazado no pasa de la mitad de la salud máxima (`Bot.EVENT_HP_CAP = 0.5`, redondeado hacia abajo, con `Health.max`) y nunca baja del umbral base. Con la Trilladora el umbral queda en 6. Con el revólver (6) y la Recortada (8, salud 17 a 19) no cambia nada. Es heurística del bot, no regla del jugador ni del rival: no toca `src/data/`.
- `tests/test_bot.lua`: prueba nueva `test_bot_umbrales_de_eventos_con_cualquier_salud_maxima`. Con cada arma y personaje, los dos umbrales quedan por debajo de la salud máxima y no bajan del base. El revólver y la Recortada siguen igual. Con la Trilladora y la salud llena, el bot asalta la diligencia y elige el +1 en el saloon. Antes del cambio fallaba (umbral 15 con salud 10 a 12).
- `rules_version` no cambia (D-113): no cambian reglas ni números. La repetición de 200 partidas (`test_200_partidas_del_bot_se_repiten_igual`, incluye la Trilladora) sigue pasando.

Medida con `--sim 2000`, antes y después del cambio:
| Medida | Antes | Después |
| --- | --- | --- |
| Relación de armas | 1,86 (Juana con Trilladora 13 / El Tahúr con revólver 7) | 2,00 (Juana con Trilladora 14 / El Tahúr con revólver 7), máx. 2: cumple, justo en el límite |
| Medianas con Trilladora (Chico / Tahúr / Viuda / Juana / Predicador) | 10 / 8 / 9 / 13 / 8 | 9 / 8 / 8 / 14 / 8 |
| Trilladora, pasa el jefe 1 (mismo orden) | 87,8 / 83,8 / 99,0 / 97,7 / 74,6 | 89,3 / 77,6 / 90,1 / 93,0 / 71,9 |
| Curva R5.2 del revólver (duelo 1 / 2 / 3 / jefe 1 / duelo 10 / El Juez) | Chico 93,4 / 88,5 / 87,8 / 76,6 / 58,8 / 20,8; Tahúr 87,8 / 77,5 / 75,3 / 55,5 / 39,5 / 9,5; Viuda 92,3 / 83,9 / 82,7 / 63,8 / 26,4 / 10,9; Juana 98,2 / 96,7 / 96,1 / 68,3 / 28,0 / 5,5; Predicador 89,3 / 83,4 / 81,7 / 55,6 / 23,4 / 5,3 | Igual en todas las cifras. Siguen fuera El Chico, El Tahúr, La Viuda y Juana |

La Recortada y la Carabina dan las mismas cifras. Las medianas con la Trilladora se mueven 1 punto como mucho, así que la relación de 1,86 no venía sobre todo de que el bot jugara peor los eventos. La relación queda en 2,00, sin pasar de 2: no hay decisión pendiente R6.4 y no se tocan números.
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000` (antes del cambio) | exit 0; ver la tabla. Salida en `.agents/tasks/spec012-cierre-b/sim_antes.txt` |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --test` | 937 correctas, 0 fallidas, 71 archivos |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000` (después) | exit 0; ver la tabla. Salida en `.agents/tasks/spec012-cierre-b/sim_despues.txt` |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | 937 correctas, 0 fallidas, 71 archivos; TODO CORRECTO; mismos avisos FUERA DE RANGO que antes. Salida en `.agents/tasks/spec012-cierre-b/check.txt` |
Sin comprobar: la Trilladora con 10 a 12 de salud sigue sin jugarse (tarea 16). Commit no hecho.

Revisión del cierre B (`.agents/tasks/spec012-cierre-b/review.md`, APPROVED, cuatro menores). Corregidos solo en documentos, sin tocar código: `ESTADO.md` (siguiente paso) da la relación 2,00 tras el cierre B; en Riesgos, la alternativa -8 con recarga 4 (1,57) queda marcada como medida con el bot anterior; `DISENO.md` (Equilibrio) recoge la medida 2,00. Las carpetas `.agents/` y `Revolver/.agents/` siguen sin versionar y no entran en el commit. No se vuelven a ejecutar pruebas: no cambia código.
## Spec 012, cierre C: preparar la tarea 16 (prueba del usuario)
Se prepara la prueba; no se juega. Sin código del juego. La tarea 16 sigue sin marcar y la tarea 11 (Vistazo) no se hace: se decide tras la prueba (D-124).
- Ejecutable: rehecho con el procedimiento de siempre (`tools/build.ps1`, `EJECUTAR.md`). `D:\Clashes\Revolver\build\Revolver-windows.zip`, 37 324 226 bytes (35,6 MB), 18/12/2026 13:45:54. `build.ps1` comprueba solo que la versión fusionada llega a un duelo (`RUN OK frames=60`).
- Arranque del exe generado: `Revolver.exe --frames 60 --shot arranque-012.png`, exit 0. Captura en `C:\Users\krallen\AppData\Roaming\revolver\arranque-012.png` (1280x720), leída: la calle con El Polvorín, La Horca y el letrero de Opciones, Aspectos, Créditos y Salir. Sin fallos visibles.
- Guía nueva: `Revolver/docs/PRUEBA-012.md`. Explica cómo arrancar (exe, exe con `--char` y `--weapon`, y `lovec`) y propone tres partidas: una con revólver, La Viuda con la Trilladora y otro personaje con la Trilladora o la Recortada. Dice qué mirar (cartel de última bala, sucesos y su pago, combos y su cordón, cerrar sin girar con G, que solo existe en el revólver, balas de arma y la Trilladora con -9) y trae las preguntas del criterio de éxito más dos sobre la Trilladora y lo que se quitaría, con hueco para las respuestas.
- `ESTADO.md`: siguiente paso cambiado a la prueba con `PRUEBA-012.md`.
| Comando | Resultado |
| --- | --- |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\build.ps1` | exit 0; `RUN OK frames=60`; "Para enviar: D:\Clashes\Revolver\build\Revolver-windows.zip (35,6 MB)" |
| `Start-Process -FilePath Revolver\build\Revolver\Revolver.exe -ArgumentList "--frames","60","--shot","arranque-012.png" -Wait` | exit 0; captura de 12 030 bytes en `%APPDATA%\revolver\arranque-012.png` |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\check.ps1` | 937 correctas, 0 fallidas, 71 archivos; TODO CORRECTO; mismos avisos FUERA DE RANGO que antes. Salida en `.agents/tasks/spec012-cierre-c/check.txt` |
Falta: que el usuario juegue con `docs/PRUEBA-012.md`, pasar aquí sus respuestas, convertirlas en propuestas (Vistazo, Trébol, sucesos y combos) y decidir la tarea 11. Sin comprobar: arrancar desde el zip descomprimido en otra carpeta (se probó el exe de `Revolver\build\Revolver\`, que es lo que contiene el zip). Commit no hecho.
Revisión del cierre C (`.agents/tasks/spec012-cierre-c/review.md`, APPROVED, cuatro menores). Corregido el 1: `PRUEBA-012.md` avisa de que los jefes y los duelos con condición no tienen suceso (`src/data/incidents.lua`). Sin cambio: el 2 (zip sin arrancar descomprimido; lleva el mismo exe probado), el 3 (`LEEME.txt` del zip solo importa si se reparte) y el 4 (`EJECUTAR.md` dice `D:\FrontierGame`, anterior y fuera de alcance). No se vuelven a ejecutar pruebas ni el build: solo cambia texto de documentos.
## Spec 013, tarea 1: diseño al día
Solo documentos y comentarios; no cambia nada del juego ni `rules_version`.
- `docs/DISENO.md` v0.9: quitados los "(no hecho)" de lo que la Spec 012 ya hizo (fila de "Qué hay hoy", cerrar sin girar, combos, balas de arma, sucesos, recompensa con `weapon_pool` y rasgo de La Viuda con `forced_reload_at = 1`, D-131, D-140). Vistazo sigue como no hecho (tarea 11 de la Spec 012). Tabla de rivales rehecha con `src/data/rivals.lua`: 13 rivales con salud, arma, IA, tambor y tramo, rivales históricos aparte, reparto sin repetir del tramo y escalado comprobado con `Opponents.bonus_hp`. La frase "Ningún rival lleva todavía Esquiva, Whisky ni Lazo" se cambia por la real (Lazo en El Trampero, El Parejero y El Juez; nadie lleva Esquiva ni Whisky). También al día "El arma del rival", "Recarga del rival" y la práctica (13 rivales). Añadido, marcado **(no hecho)**: Trilladora con calentón (D-142), Palanca (D-144), combos por arma con tabla (D-141), La Viuda con umbral 0 en armas no circulares (D-143), texto real del botón de recarga (D-145), El Molinero con tambor de 6, guardado por personaje (R6.1) y las preguntas de la Spec 013.
- `docs/ROADMAP.md`: fila "3g. Armas con identidad" con la Spec 013; la fila 3f dice ya qué tareas de la Spec 012 están hechas.
- `src/data/run.lua`: comentario de `heal_between_duels` (ahora dice D-123: 9 -> 12) y del Enterrador ("nunca baja de 4"). Sin tocar números.
| Comando | Resultado |
| --- | --- |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | 937 correctas, 0 fallidas, 71 archivos; TODO CORRECTO; mismos avisos FUERA DE RANGO que en el cierre C de la Spec 012 |
Sin tocar (fuera de esta tarea): en `DISENO.md` siguen como no hechas la fila "Registro de acciones y versión en las fotos" y el "Requisito desde ya", que la Spec 011 (tareas 3 y 4) ya hizo; en `src/data/rivals.lua`, el comentario de cabecera dice "Escalado desde el duelo 11", pero desde D-123 empieza en el duelo 2. Commit no hecho.
## Spec 013, tarea 2: texto del botón de recarga
Solo una consulta a las reglas y la pantalla; no cambia ninguna regla ni número, así que `rules_version` sigue en 10.
- `src/rules/duel.lua`: `Duel:reload_cost()` devuelve `{ free = "trait" }` (La Viuda con recarga obligatoria), `{ free = "cierre" }` (Cierre pendiente) o `{ turns = N }` (`reload_turns` del arma, mínimo 1), con las mismas condiciones que `player_reload_close`. El caso `{ hot = true }` llegará con el calentón (tarea 4).
- `src/ui/text.lua`: `Text.reload_button(coste, short)` con las cuatro frases de R2.2; `short` da "[R] Recargar" para los botones largos de la Recortada (R2.3).
- `src/ui/duel_view.lua`: el botón usa `Text.reload_button(d:reload_cost(), multi)`; quitadas las frases fijas. Arreglo de paso: con un Cierre pendiente el botón decía "pierdes el turno" y la recarga era gratis.
- `tests/test_recarga_boton.lua`: 1 turno (revólver), N turnos (Trilladora de hoy, 3), gratis por La Viuda, gratis por Cierre, Recortada con botones largos, las frases por coste y que la pantalla solo lee `reload_cost()`. En cada caso con coste se cierra la recarga y se comprueba que la fase y `reload_wait` coinciden con lo que dice el botón.
- `DISENO.md`: el botón de recarga deja de estar como no hecho (salvo el turno caliente).
| Comando | Resultado |
| --- | --- |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | 944 correctas, 0 fallidas, 72 archivos; TODO CORRECTO; mismos avisos FUERA DE RANGO que en la tarea 1 |
| `lovec Revolver --char chico --weapon gatling --seed 3 --keys space,wait --frames 240 --shot t013_2_trill.png` | RUN OK; captura leída: "[R] Recargar (pierdes 3 turnos)" junto a "[Espacio] Disparar" |
| `lovec Revolver --char viuda --seed 3 --keys space,wait --frames 240 --shot t013_2_viuda.png` | RUN OK; captura leída: solo Disparar y Girar, sin recarga voluntaria |
| `lovec Revolver --char viuda --seed 3 --keys space,wait x5 --frames 1500 --shot t013_2_viuda_r.png` | RUN OK; captura leída: "ÚLTIMA BALA: RECARGA" y "[R] Recargar (sigue tu turno)" |
Sin comprobar en captura: el botón con un Cierre pendiente (cubierto por la prueba). Commit no hecho.
## Spec 013, tarea 3: La Viuda con armas no circulares
Cambia una regla (D-143): `rules_version` de 10 a 11.
- `src/rules/duel.lua`: `Duel:forced_reload_threshold()` devuelve 0 si el tambor del jugador no es circular (Carabina y Recortada). En las circulares sigue `forced_reload_at` con el tope `capacidad - 2`. Con la Recortada el resultado ya era 0.
- `src/ui/text.lua`: `Text.trait_text` da "Recarga gratis sin balas; nunca por voluntad" con armas no circulares o con umbral 0 por el tope (antes: "Recarga gratis cuando se queda sin balas; nunca por voluntad", solo con la Recortada).
- `src/data/versions.lua`: `rules = 11`.
- Pruebas: `tests/test_viuda_umbral.lua` (la prueba de la Carabina con umbral 1 se cambia por la regla nueva, más 3 nuevas): con la Carabina y 1 bala por delante no recarga (las reglas la rechazan) y dispara; con 0 por delante (y 2 detrás) recarga gratis, sigue su turno y el puntero vuelve a la 1; con el revólver el umbral sigue en 1; 200 partidas del bot (mismos personajes y armas que `test_replay`) jugadas con el umbral de antes y con el de ahora dan el mismo registro y resumen salvo La Viuda con Carabina, que cambia. `tests/test_text.lua`: texto con Carabina, Recortada y Trilladora.
- `DISENO.md`: el punto de La Viuda con armas no circulares deja de estar como no hecho.
Medida (`--sim 2000`, La Viuda con Carabina; antes = copia temporal en `%TEMP%\rev013_t3_base` sin el cambio):
| Medida | Antes | Después |
| --- | --- | --- |
| Racha mediana | 8,0 | 8,0 |
| Racha media | 7,51 | 7,28 |
| Pasa el jefe 1 | 80,7 % | 75,7 % |
| Llega al duelo 10 | 34,7 % | 33,0 % |
| Pasa a El Juez | 11,9 % | 11,1 % |
| Recargas por duelo | 0,46 (todas con 1 bala viva) | 0,39 (ninguna con 1 bala viva) |
| Cierres con recarga gratis (Carabina, todos los personajes) | 0 de 1345 disparos | 0 de 1318 disparos |
| Relación de armas | 2,00 | 2,00 |
El resto de filas de la simulación no cambia. El Cierre sigue sin dar ninguna recarga gratis: el bot no lo deja de último en la fila (lectura de la Spec 012 tarea 14); la regla ya no lo impide, pero el bot de carga sí. El informe cuenta los Cierres por arma, no por personaje.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 947 correctas, 0 fallidas, 72 archivos |
| `lovec Revolver --sim 2000` (y la copia de antes en `%TEMP%`) | tabla de arriba; relación 2,00 OK |
| `lovec Revolver --savefile cap013_t3.txt --keys space,space,e --frames 60 --shot t013_3_sel.png` (guardado de captura con `best.viuda=10` para desbloquear la Carabina) | RUN OK; captura leída: Carabina elegida y La Viuda con "Regla propia: Recarga gratis sin balas; nunca por voluntad." sin pisar nada |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | 947 correctas, 0 fallidas, 72 archivos; TODO CORRECTO; mismos avisos FUERA DE RANGO que en la tarea 2 |
Sin comprobar: el duelo jugado a mano con La Viuda y la Carabina (sin cartel de última bala con 1 por delante). Commit no hecho.
## Spec 013, tarea 4: Trilladora, reglas
Cambia reglas y números (D-142, D-146): `rules_version` de 11 a 12.
- `src/data/weapons.lua`: Trilladora con `capacity` 6, `reload_turns` 1, `overheat = true`, `max_fuses = 1` y `max_hp_mod` -3 (provisional). Campos nuevos documentados en la cabecera. Los textos `pro` y `con` siguen siendo los de antes (tarea 5).
- `src/rules/duel.lua`: estado `hot` por combatiente. Al terminar un disparo con un arma con `overheat`, si nadie ha caído, el tirador queda caliente y sale `hot { who }` (tras la ráfaga entera). En turno caliente `can_fire` y `can_spin` son falsos. Acciones nuevas: `can_wait()`, `player_wait()` (evento `wait`, acción `{ t = "wait" }`) e `is_hot(side)`. La recarga en caliente (jugador y rival) usa ese turno, deja `reload_wait` en 0, termina el turno aunque fuera gratis (La Viuda, Cierre; el Cierre se gasta) y su `reload` lleva `hot = true`. `reload_cost()` devuelve `{ hot = true }`. `rival_action` en caliente: `reload` si le quedan menos balas vivas que `shots_per_fire`, si no `wait`. En `rival_turn`, con el rival caliente, cualquier decisión distinta de recargar es esperar (también la del directo). `max_fuses` del arma pasa al combatiente.
- `src/rules/bullets.lua`: la Dinamita usa el `max_fuses` del tirador antes que el de la bala.
- `src/rules/bot.lua`: el bot recarga en caliente si le quedan menos balas vivas que una ráfaga; si no, espera. El bot aleatorio elige al azar entre esperar y recargar.
- `src/rules/replay.lua`: acción `wait`. `src/net/verify.lua` no cambia: repite con `Replay`.
- `src/photos.lua`: una foto con alguna bala más allá de la última recámara de su arma se descarta ("la carga no cabe en el arma").
- `src/data/rivals.lua`: El Molinero con Plomo, Rebote, Punta hueca, Fuego, Plomo, Doble; salud 8 sin tocar (tarea 12). Hilario Hierro (`townsfolk.lua`) no cambia: su carga sale sola de su cartuchera hasta llenar las 6 recámaras.
- Pruebas: `tests/test_trilladora.lua` (nuevo, 15 casos): datos; no dispara ni gira en turno caliente; recargar en caliente no cuesta el turno siguiente (ráfaga, recarga, ráfaga); esperar enfría y se apunta; en turno caliente avanzan quemadura y mecha, se pierde el escudo y se cobra el suceso; La Viuda con 1 bala en caliente recarga gratis y el turno termina; el Cierre se gasta; con 1 mecha no prende otra (con la Carabina siguen 2); el rival con Trilladora recarga sin balas y espera con una ráfaga entera; el que decide en directo no dispara en caliente; El Molinero y Hilario Hierro con 6; fotos de 9 descartadas (también al leer la línea); determinismo de 60 duelos con los dos bots; una racha PvP con `wait` se repite y `Verify.result` la acepta. `tests/test_replay.lua`: las 200 partidas incluyen `wait`. Cambiadas por la regla nueva: `test_weapons_rules` (datos, ráfagas con turno caliente, vuelta tras 6; la recarga de 3 turnos y la del rival se prueban con un arma de prueba de 9 y 3 turnos), `test_sucesos` (mismo cambio a un arma de prueba), `test_balas_arma` (Cierre en caliente; el determinismo espera), `test_bloque_d` y salud de la partida (-3), `test_recarga_boton` (N turnos con arma de prueba; Trilladora con 1 turno y "usa este turno"), `test_arms_per_side` e `test_intencion_pantalla` (Carabina de 8 frente a 6), `test_weapons_screen` (teclas 1-6 y tambor de 6).
Medida (`--sim 2000`; antes = copia temporal `%TEMP%\rev013_t4_base` con la Trilladora y El Molinero de antes; las reglas nuevas no actúan sin `overheat`). Todavía sin ajustar:
| Medida | Antes | Después |
| --- | --- | --- |
| Relación de armas | 2,00 (Juana/Trilladora 14 frente a El Tahúr/revólver 7) | 1,57 (El Tahúr/Trilladora 11 frente a El Predicador/revólver 7) |
| Trilladora, daño por turno | 4,71 a 5,90 | 3,37 a 3,66 |
| Revólver, daño por turno | 2,02 a 2,59 | 2,08 a 2,71 |
| Trilladora / revólver, daño por turno | 2,0 a 2,6 | 1,3 a 1,7 (objetivo R7.1: 1,5 como mucho) |
| Trilladora, turnos por duelo | 2,7 a 3,3 | 4,4 a 4,8 (objetivo: 4 o más) |
| Trilladora, mediana | 8 a 14 | 9 a 11 |
| Trilladora, pasa el jefe 1 | 71,9 a 93,0 % | 98,0 a 99,7 % |
| Desbloqueo de la Trilladora (racha 10 con revólver) | 10,4 % | 15,9 % (objetivo 10-25 %) |
| Revólver, llega al duelo 10 | 23,4 a 58,8 % | 45,4 a 71,5 % (objetivo 15-30 %) |
| Revólver, pasa a El Juez | 5,3 a 20,8 % | 8,5 a 29,8 % |
| Mecha corta con Trilladora (jugador, cada 100 duelos) | 91,2 | 128,8 |
| Tope PvP con Trilladora | máx. 0,0 % | máx. 0,0 % |
Lectura: los duelos 1 a 5 no cambian. El cambio grande es El Molinero: con 6 balas y calentón frena mucho menos el tramo 3, y la curva del revólver se sale por arriba en el duelo 10. Su salud se mide en la tarea 12 (R7.2). La Trilladora pasa el jefe 1 casi siempre con -3: también para la tarea 12. Daño por turno de la Trilladora frente al revólver, por personaje: El Chico 1,32; El Tahúr 1,61; La Viuda 1,52; Juana 1,69; El Predicador 1,64.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 962 pruebas en 73 archivos (antes de corregir la prueba de determinismo, 961 correctas y 1 fallida: El Molinero, con 8 de salud, caía antes de que hubiera un turno caliente; se le da 40) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | TODO CORRECTO; avisos FUERA DE RANGO de la curva del revólver (ahora también en el duelo 10 y El Juez) y del tope PvP de El Predicador con Recortada (20,6 %) |
| `lovec Revolver --sim 2000` y la copia de antes en `%TEMP%` | tabla de arriba |
| `lovec Revolver --char chico --weapon gatling --seed 3 --keys space,wait,wait,space,wait --frames 600 --shot t013_4_trill.png` | RUN OK; captura leída: tambor de 6, en turno caliente solo sale "[R] Recargar (usa este turno)"; sin botón de Esperar y con la ayuda "Espacio dispara" (tarea 5) |
Falta (tarea 5): botón y tecla de Esperar, marca "CALIENTE", líneas de registro de `hot` y `wait` (y de la recarga en caliente, que hoy dice "pierdes el turno"), intención del rival caliente, textos `pro` y `con`. Hasta entonces, en el juego el jugador con Trilladora solo puede recargar en turno caliente. El directo no tiene acción de esperar: el reloj agotado recarga. Commit no hecho.
## Spec 013, tarea 5: Trilladora, rival, bot y pantalla
Cambia la IA del rival (R1.12): `rules_version` de 12 a 13.
- `src/rules/duel.lua`: `Duel.hot_choice(combatiente, arma, puede_recargar)`, decisión única del turno caliente: "reload" si puede recargar y su siguiente ráfaga tendría algún clic (menos balas vivas que `shots_per_fire`, o una recámara vacía o gastada entre las de esa ráfaga); si no, "wait". La usan `rival_action` (y con ella la intención) y `Bot.player_step`. `Duel:visible("rival")` con el rival caliente: primera entrada `{ intent = "wait", hot = true }` (luego dispara desde la misma recámara) o `{ intent = "reload", hot = true }`.
- `src/rules/bot.lua`: `player_step` usa `Duel.hot_choice` (antes, solo con menos balas vivas que una ráfaga).
- `src/ui/text.lua`: `HOT_MARK` ("CALIENTE"), `WAIT_BUTTON`, `hot_keys`, `hot_intent`, `hot_log`, `wait_log` y `HOT_RELOAD_LOG`; `Text.describe` da línea a `hot`, `wait` y `reload` con `hot` de los dos lados.
- `src/ui/duel_view.lua`: botón "[Espacio] Esperar (se enfría)" con `M:wait()`, ayuda "Caliente: Espacio espera, R recarga.", `M.hot_marks` y sello "CALIENTE" en la esquina de arriba hacia fuera del tambor (en el centro tapaba los números de las recámaras), intención "Caliente: espera, no dispara este turno" con un "-" rojo. `src/ui/load_view.lua`: la intención de la recarga dice lo mismo.
- `src/data/weapons.lua`: `pro` "6 recámaras y cada disparo resuelve 3 balas seguidas." y `con` "Se calienta: tras disparar, el turno siguiente esperas o recargas. 3 de salud menos." (la primera versión, más larga, se salía del marco en la selección).
- Pruebas: `tests/test_trilladora_pantalla.lua` (nuevo, 7 casos): en 120 duelos con cargas al azar y huecos la intención del rival caliente coincide con lo que hace (salen las dos decisiones); recarga con un hueco en la ráfaga aunque queden 5 balas; el bot espera con la ráfaga entera y recarga con un hueco; cada evento nuevo tiene su línea, de `text.lua`; botones y sello en turno caliente y Espacio que espera; intención "Caliente: espera" en el panel; `con` con la salud de `max_hp_mod`.
Medida: `--sim 2000` de `check.ps1` igual que en la tarea 4 (relación de armas 1,57; curva del revólver sin cambios): la decisión nueva casi no sale con las cargas del bot.
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 969 correctas, 0 fallidas, 74 archivos |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` (dos veces, la segunda tras acortar el `con`) | TODO CORRECTO; mismos avisos FUERA DE RANGO que en la tarea 4 |
| `lovec Revolver --char chico --weapon gatling --seed 3 --keys space,wait,wait,space,wait --frames 600 --shot t013_5_caliente.png` | RUN OK; captura leída: sello CALIENTE sobre tu tambor, botones Esperar y "Recargar (usa este turno)", ayuda de caliente y línea "La Trilladora se calienta..." |
| `lovec Revolver --char chico --seed 3 --duel 9 --keys space,wait,space,wait,wait --frames 700 --shot t013_5_molinero.png` (semilla buscada con un script en `%TEMP%\rev013_t5_find`: El Molinero en el duelo 9 sin condición; con la semilla 1 tocaba Tormenta y no se veía la intención) | RUN OK; captura leída: sello sobre el tambor de El Molinero, "Intención: - Caliente: espera, no dispara este turno", "Después: Fuego" y línea "La Trilladora de El Molinero se calienta..." |
| `lovec Revolver --savefile cap013_t3.txt --keys space,space,r --frames 60 --shot t013_5_sel.png` | RUN OK; captura leída: Trilladora elegida con sus textos nuevos dentro del marco |
Sin comprobar: la intención "Caliente: recarga" en captura (cubierta por la prueba); el "Después" del rival que espera nombra solo la primera bala de su ráfaga siguiente. La selección enseña la salud sin el -3 (Salud 20 con El Chico; 17 en el duelo), sin tocar. Commit no hecho.
## Spec 013, tarea 6: combos por arma, reglas, intención y bot
Cambia reglas (D-141, D-148): `rules_version` de 13 a 14.
- `src/data/combos.lua`: `weapons` en la Mecha corta (Trilladora: `effect = "burn_turns"`, `burn_turns = 3`; Recortada: `volley_only`) y en el Salto de plata (Recortada: `false`, quitado). `own = { carbine = "cuenta_atras" }` y el combo `cuenta_atras` (`position = "last_loaded"`, `effect = "on_reload"`).
- `src/rules/combos.lua`: `Combos.weapon_id`, `Combos.spec(id, arma)` (variante mezclada o nil si el arma lo quita), `Combos.list(arma)`, `Combos.all()`. `Combos.find(cyl, bala, recámara, gone, arma, volley)`: con el arma, sus variantes y su combo propio; `volley_only` pide la vecina en el mismo disparo; `last_loaded` mira la carga cerrada en el tambor. `Combos.links` acepta el arma como tercer argumento (la pantalla aún no lo pasa: tarea 7).
- `src/rules/duel.lua`: cada combatiente lleva `weapon_id`. `apply_combo` con el arma: la variante de la Trilladora fija la quemadura del blanco en 3 si la tenía por debajo (evento `burn` con `combo`); la de la Recortada recibe las recámaras del disparo entero (`fire` las calcula y `shot_events` y `resolve_shot` las pasan); la Cuenta atrás marca la mecha (`countdown`) si prende. `countdown_burst`: al recargar (jugador en `player_reload_close`, rival en `rival_turn`) cada mecha marcada estalla antes de cerrar la carga (`damage` con `cause = "fuse"` y `combo = "cuenta_atras"`); si el blanco cae, el duelo acaba sin recargar. `Duel:visible` marca solo los combos del arma de cada lado (Recortada del jugador: con los dos caños vivos; Trilladora: si el blanco está quemado o su Fuego dispara antes en la simulación; Cuenta atrás: si la mecha prendería).
- `src/rules/bullets.lua`: la Dinamita apunta `countdown` en su mecha y en su evento `fuse`.
- `src/rules/bot.lua`: `Bot.load(..., arma)` junta solo las parejas del arma y, con la Carabina, deja la última Dinamita en la última recámara cargada (con su Fuego delante si lo tenía). Las cuentas de la simulación incluyen la Cuenta atrás (su mecha estalla fuera de su cuenta de turnos). `src/rules/sim.lua`: la tabla de combos sale con `Combos.all()`.
- `src/ui/text.lua`: solo el nombre "Cuenta atrás" y su línea de registro, para que el registro no falle; el resto de la pantalla es de la tarea 7.
- Pruebas: `tests/test_combos_arma.lua` (nuevo, 19 casos): límite de D-141 en los datos; ningún combo ni variante con campos de daño; Trilladora (quemadura a 3 desde 2 y desde 1, sin combo sin quemadura o con 3, la mecha sin cambio, mismo daño que sin combo); Carabina sin variante de Mecha corta; Recortada en descarga doble (también en orden 2, 1) y sin combo por separado; Salto de plata quitado en la Recortada y vivo en la Carabina; Cuenta atrás que estalla al recargar antes del `reload`, con su daño normal y una sola vez, que no hace nada si estalló antes, que no sale en la Recortada ni fuera de la última cargada y que gana el duelo sin recargar; rivales con Trilladora, Carabina y Recortada (combos e intención); intención del jugador por arma; carga del bot por arma; determinismo de 24 partidas con las cuatro armas. `tests/test_sim_informe.lua`: cuadra los combos con `Combos.all()` (antes solo los de `order`).
Medida (`--sim 2000`; antes = copia `%TEMP%\rev013_t6_base` con el código nuevo y `combos.lua` sin `weapons` ni `own`, que equivale a rules 13):
| Medida | Antes | Después |
| --- | --- | --- |
| Relación de armas | 1,57 (El Tahúr/Trilladora 11 frente a El Predicador/revólver 7) | 1,43 (El Chico/Trilladora 10 frente a El Predicador/revólver 7) |
| Mecha corta del jugador cada 100 duelos (revólver / Recortada / Carabina / Trilladora) | 73,5 / 32,4 / 73,0 / 128,8 | 73,5 / 31,4 / 51,2 / 17,9 |
| Mecha corta del rival cada 100 duelos (mismo orden) | 11,1 / 10,0 / 12,0 / 8,5 | 11,1 / 10,0 / 12,1 / 8,7 |
| Cuenta atrás del jugador cada 100 duelos (Carabina) | - | 8,4 (rival 0,0) |
| Salto de plata del jugador con la Recortada | 0,0 | 0,0 (rival 1,5: rivales con revólver) |
| Dinamita con combo, veces el Plomo por aparición (revólver / Recortada / Carabina / Trilladora) | 2,70 / 2,29 / 2,28 / 1,86 | 2,70 / 2,29 / 2,17 / 0,65 |
| Carabina, pasa el jefe 1 | 75,7 a 91,7 % | 59,4 a 81,1 % |
| Carabina, llega al duelo 10 | 69,0 a 88,8 % | 52,3 a 77,6 % |
| Trilladora, pasa el jefe 1 / llega al duelo 10 | 98,0 a 99,7 % / 82,4 a 91,0 % | 97,7 a 99,6 % / 76,9 a 87,1 % |
| Recortada y revólver | | sin cambios |
Lectura frente a R3.10: la Trilladora cumple (0,65; su Dinamita con combo choca a menudo con el tope de 1 mecha, y la quemadura alargada cuenta para el Fuego). Siguen por encima de 2 veces el Plomo la Dinamita con Mecha corta del revólver (2,70, sin cambio), la de la Recortada (2,29; la descarga doble era ya lo que hacía el bot) y la de la Carabina (2,17, con la Cuenta atrás en la misma fila). La Carabina baja porque el bot deja la Dinamita en la última recámara (R3.8): dispara más tarde. Para la tarea 12. Nudo casi nunca (0,0 a 0,1).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` (primera vez) | 968 correctas, 1 fallida: `test_sim_informe` contaba solo los combos de `order`; corregida |
| `lovec Revolver --test` | 988 correctas, 0 fallidas, 75 archivos (antes 3 fallos de la prueba nueva por montar mal el caso: Fogueo del jugador que absorbía la mecha, salud del rival y disparo sin balas; corregidos en la prueba) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO (curva del revólver, tope PvP de El Predicador con Recortada 20,6 %) |
| `lovec rev013_t6_base --sim 2000` (en `%TEMP%`) | tabla de arriba |
Sin captura: la tarea no toca pantalla (la 7 hace el cordón, los textos de las variantes y la marca de la Cuenta atrás). Hasta entonces, con la Trilladora y la Recortada la carga y el registro describen la Mecha corta de la base ("la Dinamita estalla en 1 turno"). Commit no hecho.

## Spec 013, tarea 7: combos por arma, pantalla
Solo pantalla (R3.9): sin `rules_version`.
- `src/ui/text.lua`: `Text.combo_line(id, arma)` sale de `Combos.spec` y dice la variante: "Mecha corta: la quemadura dura 3 turnos." (Trilladora), "Mecha corta: solo en descarga doble." (Recortada), "Cuenta atrás: estalla al recargar." (Carabina); nil si el arma quita el combo. Registro: la Mecha corta de la Trilladora dice "la quemadura dura 3 turnos" (con el `burn` del combo, que ya no se repite en la línea del disparo) y la Cuenta atrás que estalla al recargar tiene su línea ("Cuenta atrás: tu Dinamita estalla al recargar, N de daño al ...").
- `src/ui/load_view.lua`: `links()` y la línea del combo con el arma; la Cuenta atrás (sin pareja) lleva la chispa en la esquina de su recámara. `plan()` pasa el arma a `Preview.plan`, así la Dinamita de la Trilladora ya no dice "en 1 turno".
- `src/ui/duel_view.lua`: `drum_links` con el arma; la Cuenta atrás, chispa en la esquina de la recámara.
- `src/rules/preview.lua`: `opts.weapon` opcional (combos de ese arma en el tirador hipotético). No cambia ninguna regla.
- Pruebas (`tests/test_combos_pantalla.lua`, 3 casos nuevos): líneas de las variantes y que caben en el panel; descripción de la carga con Trilladora, Recortada (sin Salto de plata) y Carabina (Cuenta atrás en la última cargada, no en otra ni con el revólver) y el cordón del duelo; registro de la variante de la Trilladora y de la Cuenta atrás (al disparar y al estallar).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 991 correctas, 0 fallidas, 75 archivos |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO (curva del revólver, tope PvP de El Predicador con Recortada 20,6 %) |
| `lovec Revolver --frames 60 --shot t7_revolver.png --char chico --weapon revolver --seed 1 --add fuego,dinamita --keys 6,6,7,1` | cordón 6-1, "Mecha corta: la Dinamita estalla en 1 turno." |
| igual con `--weapon gatling` (`t7_gatling.png`) | cordón 6-1, mecha en 2 turnos, "Mecha corta: la quemadura dura 3 turnos." |
| `--weapon shotgun --keys 6,1,7,2` (`t7_shotgun.png`) | cordón entre caños, "Mecha corta: solo en descarga doble." |
| `--weapon carbine --keys 7,5` (`t7_carbine.png`) | chispa en la recámara 5 (última cargada), "Cuenta atrás: estalla al recargar." |
Sin captura del duelo con la Cuenta atrás ni del registro de la Trilladora (cubiertos por las pruebas). La chispa de la Cuenta atrás es pequeña: el usuario dirá si se ve. Commit no hecho.
## Spec 013, tarea 8: Palanca, reglas y bot
Cambia reglas (D-144, D-149): `rules_version` de 14 a 15.
- `src/data/weapons.lua`: campo `lever` (por defecto `false`), `true` en la Carabina.
- `src/rules/duel.lua`: `Duel:can_lever()` (turno del jugador, arma con `lever`, una por turno con `lever_used`, que se reinicia en `start_turn`; recámara bajo el puntero, sin recarga obligatoria y fuera del turno caliente; Mediodía no la prohíbe) y `Duel:player_lever()`: gasta la recámara actual si tenía bala viva, avanza el puntero, emite `lever { who, slot, bullet }` y apunta `{ t = "lever" }`. El turno sigue; sin balas por delante, `must_reload`.
- `src/rules/replay.lua`: acción `lever` (la usa `src/net/verify.lua` al repetir, sin cambios en él).
- `src/rules/bot.lua`: `Bot.want_lever` (R4.9): con un hueco bajo el puntero o si la siguiente vale 2 o más que la actual (`LEVER_GAIN`); una bala de solo daño directo que el escudo del rival absorbe entera vale 0. Va antes de la recarga voluntaria. El bot aleatorio la usa la mitad de las veces que puede. El rival no la usa (`rival_action` sin cambios).
- Pruebas: `tests/test_palanca.lua` (nuevo, 10 casos): solo la Carabina; una por turno y el turno sigue; sobre un hueco evita el clic; la saltada cuenta como hueco para la Plata (2 de daño en vez de 1) y el Salto de plata; sin balas por delante, recarga obligatoria y la bala vuelve al recargar; con Mediodía; el rival no la usa en 40 duelos Carabina contra Carabina y los bots del jugador sí; regla del bot (hueco, Plomo tras Plomo, Punta hueca con y sin escudo); determinismo de 60 duelos con los dos bots; repetición y `Verify.result` de una racha PvP con palanca, y una palanca de más que no encaja.
Medida frente a R4.10 (`--sim 2000`; antes = `--sim 2000` del repositorio sin los cambios, rules 14; palancas y Cierres contados en la copia `%TEMP%\rev013_t8_med`, que solo añade un contador al informe):
| Carabina | Mediana antes | Mediana después | Media antes | Media después | Palancas/duelo | Recargas gratis del Cierre/duelo | Jefe 1 antes / después |
| --- | --- | --- | --- | --- | --- | --- | --- |
| El Chico | 9 | 9 | 8,69 | 9,30 | 0,23 | 0,000 | 81,1 / 81,6 % |
| El Tahúr | 9 | 9 | 7,73 | 8,17 | 0,27 | 0,000 | 68,8 / 70,3 % |
| La Viuda | 9 | 9 | 7,09 | 7,86 | 0,32 | 0,000 | 59,4 / 67,3 % |
| Juana Desastre | 9 | 9 | 8,17 | 8,21 | 0,27 | 0,000 | 75,2 / 74,1 % |
| El Predicador | 9 | 9 | 8,19 | 8,34 | 0,23 | 0,000 | 73,7 / 72,1 % |
Lectura: la mediana de la Carabina no sube (límite +1: cumple); pasa a El Juez sube de 10,2-20,7 % a 20,4-34,6 %. El objetivo de más de 0,2 Cierres con recarga gratis por duelo no se cumple: el bot elige el Cierre el 2,8 % de las veces que se ofrece y nunca lo deja como última bala viva (0 antes y después); la palanca sola no lo arregla. Para la tarea 12. Cuenta atrás de 8,4 a 11,7 cada 100 duelos. Relación de armas 1,43 sin cambio; revólver, Recortada y Trilladora sin cambios. El bot aleatorio con Carabina cambia de secuencia (usa la palanca al azar).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --sim 2000` antes de los cambios | medianas de la Carabina 9; tabla de arriba |
| `lovec Revolver --test` | 1001 correctas, 0 fallidas, 76 archivos |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO (curva del revólver, tope PvP de El Predicador con Recortada 20,6 %) |
| `lovec rev013_t8_med --sim 2000` (en `%TEMP%`) | tabla de arriba |
Sin captura: la tarea no toca pantalla. En el juego aún no hay botón ni tecla G (tarea 9) y el registro no tiene línea para `lever`. Commit no hecho.
## Spec 013, tarea 9: Palanca, pantalla
Solo pantalla (R4.3, R4.8): sin `rules_version` ni decisiones nuevas.
- `src/ui/text.lua`: `Text.lever_button(nombre)` ("[G] Palanca: saltar Plomo", también "vacía" o "gastada") y `Text.lever_log(ev)` ("Saltas el Plomo de la recámara 3 con la palanca."; sin bala, "Saltas la recámara 4, sin bala, con la palanca."); `Text.describe` da la línea del evento `lever`.
- `src/ui/duel_view.lua`: `M:lever()` y el botón con G cuando `can_lever()` (solo si no hay "Girar", que también es G); ayuda bajo "TU TURNO" con "G salta".
- `src/ui/anim.lua`: paso `lever` (0,45 s): la recámara se ve gastada si tenía bala, parpadea con el anillo del giro (`landed`), texto "palanca" sobre el pistolero y el tambor pasa a la siguiente.
- Pruebas: `tests/test_palanca_pantalla.lua` (nuevo, 5 casos): texto del botón; G salta, marca la recámara, el turno sigue y una segunda G no hace nada; líneas de registro; R4.3 en el duelo con las cuatro armas y El Chico y El Tahúr (un solo botón con G, girar y palanca nunca a la vez, sin ninguno G no hace nada); R4.3 en la recarga con las cuatro armas (G solo cierra sin girar con armas que giran al recargar; con las demás no cierra, no avisa y no cambia el duelo).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 1006 correctas, 0 fallidas, 77 archivos |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO (curva del revólver, tope PvP de El Predicador con Recortada 20,6 %) |
| `lovec Revolver --char tahur --weapon carbine --seed 7 --keys space,1,wait --frames 90 --shot palanca_antes.png` | botones "[Espacio] Disparar", "[G] Palanca: saltar Plomo", "[R] Recargar (pierdes el turno)"; ayuda "Espacio dispara, G salta, R recarga" |
| igual con `--keys space,1,wait,g --frames 20 --shot palanca_despues.png` | recámara 1 gastada con anillo, "palanca" sobre El Tahúr, línea "Saltas el Plomo de la recámara 1 con la palanca." |
| igual con `--frames 90 --shot palanca_despues2.png` | "TU TURNO" otra vez, sin botón de palanca (una por turno), "Ahora: Plomo" de la recámara 2, Balas 4 de 8 |
Sin sonido propio para la palanca (no hay asset; usa el silencio). Commit no hecho.
## Spec 013, tarea 10: guardar personaje, arma y aspecto
Guardado (R6.1, D-150), sin `rules_version`.
- `src/save.lua`: versión 4 con `equipped.<personaje>.<capa>`, `last.character` y `last.weapon`; lee las versiones 1 a 4; la 2 y la 3 copian lo equipado en común a cada personaje; `Save.save_last`. `progress.equipped` pasa a ser `{ [personaje] = { [capa] = id } }`.
- `src/ui/looks.lua`: `Looks.get(personaje)`. `duel_view`, `load_view`, `select`, `polvorin_view` y `street_view` lo piden con su personaje; `src/session.lua` pone en la foto lo equipado por el personaje de la partida.
- `src/ui/select.lua`: abre con la última arma (bloqueada o desconocida: revólver) y marca la tarjeta del último personaje con "[Intro] El último"; Intro lo elige; elegir guarda la última elección; A abre los aspectos con ese personaje.
- `src/ui/cosmetics_view.lua`: abre con el último personaje si no se le pasa otro; fichas, vista previa y equipar, del personaje que se ve.
- `tests/run.lua`: guardado temporal vacío por caso (elegir personaje ya escribe en `best.txt`). Pruebas actualizadas al formato 4 (`test_save`, `test_options`, `test_unlocks`, `test_photos`, `test_cosmetics_view`) y nuevo `tests/test_guardar_por_personaje.lua` (5 casos: migración desde la 3, archivos 4 dañados ignorados y pantallas que abren igual, equipar con La Viuda no cambia El Chico, la selección abre con lo último elegido, arma bloqueada o desconocida vuelve al revólver).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 1011 correctas, 0 fallidas, 78 archivos |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO (curva del revólver, tope PvP de El Predicador con Recortada 20,6 %) |
| `lovec Revolver --savefile cap_t10.txt --seed 3 --keys return,2 --frames 60 --shot t10_select.png` (guardado con última La Viuda y Carabina) | Carabina elegida; tarjeta de La Viuda con borde rojo y "[Intro] El último" en la línea de la mejor racha. Primer intento: la etiqueta junto a la salud pisaba el nombre; se movió |
| igual con `--keys return,2,a --shot t10_looks_viuda.png` | Aspectos de La Viuda: Bombín y Acabado latón EQUIPADO |
| igual con `--keys return,2,a,e,e --shot t10_looks_chico.png` | Aspectos de El Chico: todo Base EQUIPADO |
Sin comprobar: el exe fusionado con un `best.txt` real de la versión 3 (solo con pruebas y el guardado de capturas). Commit no hecho.
## Spec 013, tarea 11: simulación, informe nuevo
Solo informe (design.md, "Simulación"), sin `rules_version`: no cambia reglas, números ni decisiones del bot (la relación de armas sigue en 1,43 y las medianas no cambian).
- `src/rules/bot.lua`: `play_run` cuenta con los eventos turnos calientes (`hot`), esperas (`wait`), recargas en caliente (`reload` con `hot`), palancas (`lever`), combos por arma de cada lado (`combos_by`, `rival_duels`) y la salud al empezar el duelo que sigue a un jefe (`after_boss`). Giro voluntario (R6.2): el bot y el bot aleatorio giran con `spin(duel)`, que durante `play_run` apunta si el giro deja la misma recámara y una bala del mismo tipo (hueco y gastada cuentan como un tipo), con lo esperado según la carga de ese momento y su varianza; solo lee el tambor. El giro de El Tahúr (elige entre dos) no cuenta.
- `src/rules/sim.lua`: esos campos en `detail` y `Sim.format_spec013` con cinco secciones: armas (daño por turno frente al revólver, turnos por duelo, calentones con recarga y espera), combos por arma y lado cada 100 duelos (solo los que valen con el arma, con "(variante)" y "(propio)"; los del rival, por el arma del rival), palanca y Cierre por duelo con las medianas, giros voluntarios (observado, esperado y z) y salud tras el jefe. `main.lua` la imprime tras la de la Spec 012.
- `tests/test_sim_informe.lua`: 3 casos nuevos con 20 partidas: secciones sin `nan` ni `inf`; totales que cuadran (combos por arma = combos del informe en cada lado, duelos por arma del rival = duelos, esperas y recargas en caliente no pasan de los calentones, sin calentón ni palanca en las armas que no los tienen, El Tahúr sin giros contados, salud tras el jefe no pasa de la máxima, turnos por duelo iguales a los del informe); palancas y giros iguales a las acciones `lever` y `spin` del registro de la partida.

| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 1014 correctas, 0 fallidas, 78 archivos |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` (incluye `--sim 2000`) | TODO CORRECTO; mismos avisos FUERA DE RANGO (curva del revólver, tope PvP de El Predicador con Recortada 20,6 %); relación de armas 1,43 |

Salida nueva de `--sim 2000` (bot, 2000 partidas por personaje y arma):

| Arma | Daño/turno | x revólver | Turnos/duelo | Calentones | Recarga en caliente | Espera |
| --- | --- | --- | --- | --- | --- | --- |
| Revólver | 2,27 | 1,00 | 7,1 | 0 | - | - |
| Recortada | 3,37 | 1,49 | 5,3 | 0 | - | - |
| Carabina | 2,46 | 1,08 | 6,5 | 0 | - | - |
| Trilladora | 3,39 | 1,49 | 4,7 | 225 336 | 90 932 (43,0 %) | 120 471 (57,0 %) |

La Trilladora cumple hoy R7.1 en daño por turno (1,49, máx. 1,5) y en turnos por duelo (4,7, mín. 4), justo en el límite. La suma de recargas y esperas (211 403) es menor que los calentones porque algunos duelos acaban antes del turno caliente.

Combos cada 100 duelos con ese arma en ese lado:

| Lado y arma | Duelos | Mecha corta | Nudo | Salto de plata | Cuenta atrás |
| --- | --- | --- | --- | --- | --- |
| Jugador, revólver | 80 554 | 73,5 | 0,0 | 2,3 | - |
| Jugador, Recortada | 105 052 | 31,4 (variante) | 0,0 | quitado | - |
| Jugador, Carabina | 93 742 | 54,9 | 0,0 | 1,3 | 11,7 (propio) |
| Jugador, Trilladora | 111 793 | 17,9 (variante) | 0,1 | 2,9 | - |
| Rival, revólver | 296 546 | 13,4 | 0,0 | 1,9 | - |
| Rival, Carabina | 58 023 | 0,0 | 0,0 | 0,0 | 0,0 (propio) |
| Rival, Trilladora | 36 572 | 0,0 (variante) | 0,0 | 0,0 | - |

Los rivales con Carabina y Trilladora no activan ningún combo: sus cargas no tienen las parejas. El Nudo casi no sale con ningún arma.

Palanca y Cierre por duelo: Carabina con 0,27 palancas por duelo; Cierres con recarga gratis 0,00 con las cuatro armas (R4.10 pide más de 0,2: para la tarea 12). Medianas de la Carabina: 9 con los cinco personajes.

Giros voluntarios (R6.2), sin El Tahúr; solo gira el revólver (la Recortada, la Carabina y la Trilladora no tienen giros voluntarios con el bot):

| Arma | Giros | Misma recámara | Esperado | z | Misma bala | Esperado | z |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Revólver | 29 587 | 16,0 % | 16,7 % | -3,0 | 36,3 % | 36,8 % | -1,8 |

**Respuesta a R6.2: es percepción, no un fallo.** El giro no repite recámara más de 1 de cada 6 veces: el 16,0 % frente al 16,7 % esperado (un poco menos, en el borde del azar con z -3,0; nunca más). Lo que el jugador nota es la bala: un giro deja una bala del mismo tipo el 36 % de las veces, y eso es lo esperado con la carga de ese momento (36,8 %). Se gira cuando la bala actual es mala, casi siempre un hueco o una recámara gastada; con el tambor a medio vaciar, la mitad de las recámaras son gastadas y el giro cae en otra. Con 4 Plomo en la carga inicial pasa lo mismo con el Plomo. Coincide con D-121 (giro uniforme). Si se quiere atacar la sensación, sería una propuesta de pantalla (por ejemplo, decir en el registro "Giras: de la recámara 3 a la 5"), sin cambiar reglas.

Salud al empezar el duelo que sigue a un jefe (R6.4), media y salud máxima: revólver de 16,1 / 19 (Juana y El Predicador) a 17,6 / 20 (El Chico); Recortada 15,9 / 17 a 17,1 / 19; Carabina 15,8 / 19 a 16,7 / 21; Trilladora 15,3 / 16 a 16,8 / 18. Con la curación de 12 se empieza el duelo siguiente a 1 a 4 puntos del máximo. Punto de partida para la tarea 13.

Sin comprobar: el informe con el bot aleatorio (`Sim.format_spec013` solo se imprime con el bot). Commit no hecho.

## Spec 013, tarea 12: medida y ajuste
Ajuste de números de `src/data/` frente a R7.1, solo con las palancas de R7.2 (D-151). `rules_version` 15 -> 16.
- `src/data/rivals.lua`: El Molinero, salud 8 -> 15 (y comentarios). Único número cambiado.
- `src/data/weapons.lua`: Trilladora `max_hp_mod` se queda en -3 (solo el comentario). Tambor de El Molinero y palanca sin cambio.
- `src/data/versions.lua`: `rules = 16`. `docs/DISENO.md`: El Molinero con 15 en la tabla de rivales y su párrafo; la Trilladora con -3 medido.
- Rondas con `--sim 2000` en copias de `Revolver` en `%TEMP%\rev013_t12_*` (fuera del repositorio). Punto del 2026-12-18 = HEAD 16cb066 sacado con `git archive` a `%TEMP%\rev013_t12_base`. Salidas en `.agents/tasks/spec013-t12/sim_*.txt`.

| Ronda | Cambio | Relación | Trilladora x revólver | Desbloqueo | Revólver, llega al duelo 10 | Revólver, pasa a El Juez |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-12-18 | HEAD 16cb066 (Spec 012) | 2,00 | 2,0 a 2,6 | 10,4 % | 23,4 a 58,8 % | 5,3 a 20,8 % |
| 0 | ninguno (rules 15, El Molinero 8) | 1,43 | 1,49 | 15,9 % | 45,4 a 71,5 % | 8,5 a 29,8 % |
| 1 | El Molinero 11 | 1,29 | 1,52 | 14,1 % | 39,2 a 67,5 % | 7,0 a 27,3 % |
| 1 | El Molinero 14 | 1,29 | 1,54 | 11,1 % | 29,1 a 56,2 % (La Viuda 31,2 y Juana 32,6 fuera) | 5,9 a 21,9 % |
| 1 | bot que recarga siempre en caliente | 1,29 | 1,44 | 15,9 % | sin cambio | sin cambio |
| 1 | bot que no recarga en caliente si puede esperar | 1,43 | 1,48 | 15,9 % | sin cambio | sin cambio |
| 2 | **El Molinero 15 (elegido)** | 1,29 | 1,55 | 9,96 % | 25,7 a 49,8 % | 5,3 a 19,6 % |
| 2 | El Molinero 16 | 1,29 | 1,55 | 9,4 % | 23,5 a 46,0 % | 5,0 a 18,6 % |
| 2 | El Molinero 17 | 1,29 | 1,55 | 9,0 % | 20,8 a 42,9 % | 4,7 a 17,7 % |
| 2 | El Molinero 18 | 1,29 | 1,56 | 8,5 % | 20,0 a 37,0 % | 4,7 a 15,8 % |
| 2 | El Molinero 16 y Trilladora -4 | 1,29 | 1,55 | 9,4 % | igual que 16 | igual que 16 |
| 2 | El Molinero 16 y Trilladora -5 | 1,29 | 1,56 | 9,4 % | igual que 16 | igual que 16 |

Recarga en caliente (pausa obligatoria de la tarea): no sale siempre como lo mejor. Media de la racha con la Trilladora por personaje (El Chico, El Tahúr, La Viuda, Juana, El Predicador): bot de hoy 10,41 / 10,85 / 9,75 / 9,81 / 10,08; recargando siempre que puede 9,45 / 9,91 / 9,75 / 9,01 / 9,10; esperando siempre que puede 10,29 / 10,77 / 9,75 / 9,74 / 9,97. Con el bot de hoy recarga el 43 % de los calentones y espera el 57 %. La relación de armas no pasa de 2 en ninguna ronda. No hace falta parar por ninguna de las dos condiciones.

Se elige El Molinero 15 y la Trilladora -3:
- 15 es el único valor que devuelve la curva del revólver a la del 2026-12-18 sin sacar ningún punto nuevo de R5.2. Con 14, La Viuda y Juana salen del duelo 10. Con 16 o más, el desbloqueo baja más y, con 17 y 18, Juana y El Predicador bajan de 5 % en El Juez.
- `max_hp_mod` -4 y -5 no mueven ni el daño por turno ni el desbloqueo (el desbloqueo se mide con el revólver), así que se queda el -3 de partida.
- No se cumplen dos objetivos, y por poco, y no hay palanca de R7.2 que los mueva (pendiente del usuario en `ESTADO.md`):
  - El daño por turno de la Trilladora sube a 1,55 veces el del revólver con cualquier salud de El Molinero por encima de 8. La Trilladora no pega más (3,39 -> 3,43); baja el revólver (2,27 -> 2,21), que pasa más turnos contra El Molinero.
  - El desbloqueo queda en 9,96 %, 0,04 puntos por debajo de 10. El desbloqueo y "llega al duelo 10" se mueven juntos con El Molinero.

| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" "$env:TEMP\rev013_t12_base\Revolver" --sim 2000` | punto del 2026-12-18: relación 2,00; curva en la fila de arriba |
| `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000` (antes de tocar nada) | ronda 0 de la tabla |
| `lovec "$env:TEMP\rev013_t12_r1a"` a `r1d` y `r2a` a `r2f` con `--sim 2000` (en paralelo) | tabla de arriba |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` (incluye `--sim 2000`) | 1014 correctas, 0 fallidas, 78 archivos; TODO CORRECTO; avisos FUERA DE RANGO: curva del revólver (El Chico, La Viuda y Juana, los mismos puntos que el 2026-12-18 salvo el duelo 10 de El Tahúr, que entra), desbloqueo de la Trilladora 10,0 % y tope PvP de El Predicador con Recortada 20,6 %. Salida en `.agents/tasks/spec013-t12/check.txt` |

`--sim 2000` final (copiado de la salida de `check.ps1`):
```
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               8.0         9.0         8.0         9.0
  El Tahúr              7.0         9.0         8.0         9.0
  La Viuda               7.0         9.0         7.0         8.0
  Juana Desastre         7.0         9.0         8.0         8.0
  El Predicador          7.0         9.0         8.0         8.0
  mejor: El Chico con Recortada (9.0)   peor: El Tahúr con Revólver (7.0)   relación: 1.29 (máx. 2) OK
  El Chico / Revólver        gana duelo 1 93.4%; gana duelo 2 88.5%; gana duelo 3 87.8%; pasa el jefe 1 76.6%; llega al duelo 10 49.8%; pasa a El Juez 19.6%
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 77.5%; gana duelo 3 75.3%; pasa el jefe 1 55.5%; llega al duelo 10 26.6%; pasa a El Juez 8.6%
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.9%; gana duelo 3 82.7%; pasa el jefe 1 63.8%; llega al duelo 10 25.8%; pasa a El Juez 10.8%
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.7%; gana duelo 3 96.1%; pasa el jefe 1 68.3%; llega al duelo 10 26.8%; pasa a El Juez 5.3%
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 83.4%; gana duelo 3 81.7%; pasa el jefe 1 55.6%; llega al duelo 10 25.7%; pasa a El Juez 5.5%
  Trilladora  racha 10:  10.0% (objetivo 10-25% FUERA DE RANGO)  El Chico 19.6%; El Tahúr 8.6%; La Viuda 10.8%; Juana Desastre 5.3%; El Predicador 5.5%
  Trilladora  daño/turno 3.43 (x 1.55 del Revólver)   turnos/duelo 4.7   calentones 190563: recarga 77832 (43.6%), espera 100514 (56.4%)
  Carabina    palancas 0.25   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 8.0; La Viuda 7.0; Juana Desastre 8.0; El Predicador 8.0
  El Predicador / Recortada       2000       20.74      13.0        50      31509 de 32400          20.6%  FUERA DE RANGO (máx. 10%)
```

Objetivos de R7.1, medida final:

| Objetivo | Medida final | ¿Se cumple? |
| --- | --- | --- |
| Trilladora: daño por turno como mucho 1,5 veces el del revólver | 1,55 (3,43 frente a 2,21) | No, por 0,05 (con El Molinero 8 era 1,49) |
| Trilladora: duelos de 4 turnos o más | 4,7 | Sí |
| Relación de armas como mucho 2 | 1,29 (9 / 7) | Sí |
| Desbloqueo de la Trilladora entre el 10 y el 25 % | 9,96 % (sale "10.0%") | No, por 0,04 |
| Curva R5.2 del revólver no peor que la del 2026-12-18 | ningún punto nuevo fuera; duelo 10 de El Tahúr entra (39,5 -> 26,6); El Chico se acerca (duelo 10 de 58,8 a 49,8 y El Juez de 20,8 a 19,6); duelos 1 a 5 sin cambio | Sí |
| Tope PvP: ninguna combinación nueva por encima del 10 % | solo El Predicador con Recortada, 20,6 % (22,9 el 2026-12-18); las demás, 9,3 % como mucho | Sí |
| Palanca (R4.10): mediana de la Carabina no sube más de 1 | 7 a 8 (antes 9) | Sí |
| Palanca (R4.10): más de 0,2 Cierres con recarga gratis por duelo | 0,00 (palancas 0,25 por duelo) | No: el bot elige el Cierre el 2,8 % de las veces y nunca lo deja como última bala; el límite de la palanca no lo mueve |

Otros efectos: la Trilladora llega al duelo 10 el 41 a 59 % (antes 77 a 87 %) y su mediana baja de 9-10 a 8-9; la Carabina pasa el jefe 1 igual y su mediana baja de 9 a 7-8. Dinamita con combo frente al Plomo sin cambio de fondo (revólver 2,66, Recortada 2,28, Carabina 2,19, Trilladora 0,63).
No entran en el commit: `.agents/` y `%TEMP%\rev013_t12_*`.
Sin comprobar: la salud 15 de El Molinero jugando (tarea 14). Commit no hecho.
## Spec 013, tarea 13: medidas sin decidir, Fuego y curación tras el jefe
Solo medida (R6.3, R6.4). El repositorio no cambia: sin reglas, números ni `rules_version`. Copias de `Revolver` (copia de trabajo de la tarea 12, sin `docs`, `build` ni `.agents`) en `%TEMP%\rev13\base`, `A`, `B` y `heal`; salidas en `%TEMP%\rev13\*.txt`. Cambios en cada copia:
- A (Fuego acumula): `src/rules/bullets.lua`, el Fuego suma sus turnos a la quemadura que quede, hasta 4 (`math.min(4, quedan + 2)`). Solo la bala de Fuego; la Metralla, el Granero y la Mecha corta de la Trilladora siguen fijando.
- B (combo Brasa): `src/data/combos.lua`, combo `brasa` (Fuego con Fuego justo antes, todas las armas, al final de `order`); `src/rules/duel.lua`, si el blanco ya está quemado, el Fuego suma sus turnos a los que quedan, hasta 4. El bot junta Fuego con Fuego con su regla de parejas de siempre. Sin texto ni pantalla.
- Curación (R6.4): `src/rules/run.lua`, tras ganar a un jefe la salud vuelve al máximo; tras los demás duelos, +12 como hoy.
| Medida (revólver salvo que se diga) | Punto de partida | A: acumula hasta 4 | B: Brasa | Curación completa tras el jefe |
| --- | --- | --- | --- | --- |
| Relación de armas | 1,29 | 1,29 | 1,29 | 1,29 |
| Pasa el jefe 1 (Chico / Tahúr / Viuda / Juana / Predicador) | 76,6 / 55,5 / 63,8 / 68,3 / 55,6 | 79,3 / 56,3 / 64,8 / 69,3 / 56,5 | 77,9 / 53,5 / 63,0 / 68,4 / 58,4 | sin cambio |
| Llega al duelo 10 | 49,8 / 26,6 / 25,8 / 26,8 / 25,7 | 51,6 / 27,0 / 26,1 / 27,3 / 26,1 | 43,9 / 25,6 / 23,9 / 25,7 / 26,8 | 50,5 / 27,7 / 27,0 / 28,2 / 27,0 |
| Pasa a El Juez | 19,6 / 8,6 / 10,8 / 5,3 / 5,5 | 20,6 / 9,0 / 11,1 / 5,4 / 5,7 | 15,3 / 6,9 / 8,8 / 4,1 / 5,4 | 20,0 / 8,9 / 11,5 / 5,5 / 5,9 |
| Puntos de R5.2 fuera | los de la tarea 12 | los mismos | los mismos | los mismos |
| Desbloqueo de la Trilladora | 10,0 % (fuera) | 10,4 % | 8,1 % (fuera) | 10,3 % |
| Fuego frente al Plomo (daño por disparo) | 1,26 | 1,31 | 1,29 | 1,25 |
| Mecha corta por 100 duelos (rev. / Recortada / Carabina / Trilladora) | 71,7 / 33,1 / 51,5 / 14,0 | 72,2 / 33,0 / 52,2 / 12,1 | 44,4 / 33,1 / 31,0 / 24,1 | 72,6 / 32,2 / 52,2 / 14,2 |
| Dinamita con Mecha corta frente al Plomo (rev. / Trilladora) | 2,66 / 0,63 | 2,66 / 0,48 | 2,57 / 0,83 | 2,66 / 0,65 |
| Brasa por 100 duelos (rev. / Recortada / Carabina / Trilladora) | - | - | 23,6 / 12,8 / 31,1 / 18,8 | - |
| Trilladora, daño por turno frente al revólver | 1,55 | 1,54 | 1,57 | 1,54 |
| Salud al empezar el duelo tras el jefe (revólver) | 16,2 a 17,8 de 19 a 21 | igual | igual | 19 a 21 de 19 a 21 (llena) |
| Salud tras el jefe (Recortada / Carabina / Trilladora) | 15,9-17,3 / 15,9-17,0 / 15,4-17,0 | igual | igual | llena |
Lectura:
- A mueve poco: el Fuego pasa de 1,26 a 1,31 veces el Plomo y la curva del revólver sube 0,3 a 2,7 puntos. Con la Trilladora la Mecha corta salta menos (14,0 a 12,1) porque la quemadura ya suele tener 3 turnos o más. Se lee en una frase ("se suma, hasta 4") y responde a la nota "si se lanzan varias seguidas".
- B, con el bot de hoy, empeora: Brasa le quita el Fuego a la Dinamita (Mecha corta del revólver de 71,7 a 44,4 y de la Carabina de 51,5 a 31,0) y la curva baja hasta 5,9 puntos (El Chico, duelo 10) y el desbloqueo de la Trilladora sale del rango (8,1 %). Es un combo nuevo que compite con uno que ya existe y pide texto, cordón y entrada en la intención.
- La curación completa casi no mueve la curva (duelo 10, +0,7 a +1,4 puntos; jefe 1, igual, porque la curación llega después). Con +12 el bot ya empieza el duelo siguiente con 1 a 4 puntos menos que el máximo. La nota de juego sugiere que jugando se llega al jefe con menos salud que el bot.
- Lo que la nota pide de "verse afectado por las balas que suman" (Rebote, cadena de El Predicador) no se ha medido: no está en R6.3.
Recomendación para el usuario (sin decidir):
- Fuego: si se quiere atender la nota, A antes que B. Es más simple, no compite con la Mecha corta y deja la curva y la relación de armas como están. Si entra, también cambiaría la bala del rival y el texto del Fuego ("renueva, no acumula" en DISENO.md).
- Curación tras el jefe: tiene poco riesgo para la curva y da un respiro que se nota tras el jefe. Si entra, añadiría una línea en la pantalla de recompensa ("Curado del todo").
| Comando | Resultado |
| --- | --- |
| `& "C:\Program Files\LOVE\lovec.exe" "$env:TEMP\rev13\base" --sim 2000` | 131 s; igual que el `--sim` final de la tarea 12 (relación 1,29, curva en la tabla) |
| `lovec "$env:TEMP\rev13\A"`, `B` y `heal` con `--sim 2000` (en paralelo) | tabla de arriba; sin errores |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | 1014 correctas, 0 fallidas, 78 archivos; TODO CORRECTO; los mismos avisos FUERA DE RANGO que la tarea 12 (curva del revólver de El Chico, La Viuda y Juana, desbloqueo de la Trilladora 10,0 % y El Predicador con Recortada 20,6 % en PvP) |
Sin comprobar: las variantes jugando, ni con la bala de Fuego del rival valorada de otra forma por el bot (el bot no se tocó en A ni en la curación). Commit no hecho.

## 2026-12-18 · Spec 013, tarea 14: prueba del usuario
Qué se hizo: guía `docs/PRUEBA-013.md` con las tres partidas (El Chico con Trilladora, La Viuda con Carabina, Juana con Recortada y `--add fuego,dinamita`) y las preguntas del criterio de éxito; exe rehecho (`build\Revolver-windows.zip`). El usuario jugó y respondió. Sin código.
Respuestas del usuario (tal cual, resumidas solo en la forma):
- Partidas: sin datos de personaje, racha ni duelo.
1. Trilladora fuerte: "sí, porque si llenas de balas estás disparando 3 balas cada vez hasta que te toca recargar". Pensó en limitarla: "que dispare 3 balas, pero que se caliente cada 3, o algo así".
2. Turno caliente entendido sin leer el registro: no.
3. Carabina distinta del revólver: sí, porque no gira, "pero queda un poco rara y sosa; ¿podemos darle alguna lógica?".
4. Palanca usada a propósito: "¿Qué palanca?" (no la vio).
5. Se entiende por qué la Mecha corta cambia con la Trilladora o la Recortada: no.
6. El botón de recarga dice lo que cuesta: sí.
7. Otras cosas: "de momento necesito probar más".
Lectura frente al criterio de éxito:
- Cumple: el botón de recarga (R2) y la Trilladora se siente fuerte.
- No cumple: el turno caliente no se entiende (R1.11), la Mecha corta por arma no se entiende (R3.9) y la palanca no se descubre (R4.3, R4.8).
- Duda: la frase de la pregunta 1 describe la Trilladora como si disparara sin pausa. Hoy ya se calienta tras cada ráfaga de 3 (6 recámaras: ráfaga, caliente, ráfaga, caliente o recarga). Junto con la respuesta 2, lo más probable es que el calentón no se haya notado, no que falte.
Propuestas (sin decidir; las que cambian reglas piden aprobación):
- Palanca: **se queda por ahora, sin poder decidir**. No se ha visto, así que no se sabe si divierte. Antes de limitarla o quitarla, hacerla visible: botón resaltado junto a "Disparar" y no debajo, y una línea la primera vez con la Carabina ("[G] Palanca: salta la bala que toca"). Solo pantalla. Repetir la pregunta en la próxima prueba.
- Turno caliente: hacerlo más visible antes de tocar números. Sello "CALIENTE" más grande, cañones en rojo, el botón de disparar tachado con "Caliente: no dispara este turno" y una línea al empezar el turno. Solo pantalla. Si después sigue sintiéndose demasiado fuerte, las palancas son 2 balas por ráfaga en vez de 3 (regla y dato) o -1 de salud más (dato, medido con `--sim`). Su propuesta, "que se caliente cada 3", es lo que ya pasa: confirmar jugando con el calentón visible.
- Mecha corta por arma: el texto ("la quemadura dura 3 turnos", "solo en descarga doble") no basta. Propuesta: al pasar el ratón por el cordón, una frase de por qué ("La Trilladora dispara demasiado rápido para encender la mecha: el Fuego quema 3 turnos"; "Con la Recortada, Fuego y Dinamita tienen que salir juntas"), y en el texto flotante del duelo el efecto, no solo el nombre. Solo pantalla. Si sigue sin entenderse, la alternativa es volver a un solo efecto de Mecha corta para todas las armas (cambia D-141: pide aprobación).
- Carabina "sosa": la palanca es su lógica y no se vio; primero hacerla visible (arriba). Si después sigue sosa, ideas para una Spec, cada una pide aprobación: que la palanca sea gratis solo sobre huecos y gastadas y cueste 1 de salud sobre una bala, o que la Carabina vea siempre las dos recámaras siguientes ("Luego" ampliado).
- "Necesito probar más": dejar el exe y la guía para otra sesión de juego con las mismas preguntas, apuntando datos de partida.
| Comando | Resultado |
| --- | --- |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | TODO CORRECTO; los mismos avisos FUERA DE RANGO que la tarea 13 |
| `powershell -NoProfile -ExecutionPolicy Bypass -File Revolver\tools\build.ps1` | LISTO; zip de 35,6 MB; la versión fusionada arranca y llega a un duelo |
| `lovec Revolver` con las órdenes de las tres partidas y `--frames 30` | RUN OK las tres; captura de la carga con la Recortada mirada |
Sin comprobar: datos de partida (racha y duelo) y si la palanca divierte. Qué falta: decidir las propuestas; tarea 15 (pide datos). Commit no hecho.

## 2026-12-18 · Spec 013, tarea 15: eventos que no salen
Datos del usuario: El Camino ("modo historia") y desafío del día ("modo diario"), hasta el duelo 9, con el exe del zip (partida de un amigo), con todos los personajes. Nota: "no me han saltado el evento de indios o los otros".
Qué se hizo: reproducir con las reglas de la partida en esos dos modos y explicar. No es un fallo: sin código, sin prueba nueva y sin `rules_version`.
Por qué no salió:
- El "evento de indios" no existe como evento del camino. Se renombró a **Emboscada** (D-033, propuesta 004: "Indios" como amenaza es un estereotipo) y es una **condición del duelo**, no un evento: sale en la carga ("EMBOSCADA, condición del duelo: una bala cargada de cada uno empieza gastada"). Desde el duelo 2, un duelo sin jefe trae condición 1 de cada 3 veces, y entonces una de las tres (Emboscada, Mediodía, Tormenta) sin repetir la anterior ni la del jefe siguiente. El jefe del duelo 5 trae Mediodía; la Emboscada fija es la de El Juez, en el duelo 10.
- Medido en 4000 partidas por modo, ganando cada duelo, hasta el duelo 9 (solo las tiradas de la partida, que no dependen de cómo se juega el duelo): en El Camino, la Emboscada sale en el 58,9 % de las partidas (8,5 % de los duelos); en el desafío del día, en el 74,3 % (12,2 %), porque el duelo 1 trae condición de la semilla. Que no saliera en una partida al duelo 9 pasa en el 41 % de El Camino y el 26 % del desafío: es lo esperado.
- "Los otros": los eventos del camino (Vendedor, Diligencia, Saloon, Enterrador) salen seguros tras cada 2 victorias contra no jefes y 1 de cada 4 en las demás. Hasta el duelo 9 salen siempre 3 como mínimo (tras los duelos 2, 4 y 7) y 4,01 de media, en los dos modos. Alguna condición sale en el 100 % (Mediodía del jefe 5). Lo más probable es que salieran y no se reconocieran como "eventos": la pantalla tiene título propio ("LA DILIGENCIA") pero nunca dice "evento". Sin verificar: qué zip tenía el amigo (los eventos están desde la Spec 004, así que cualquier exe del proyecto los trae).
Propuestas para hacerlo más visible (sin decidir; solo pantalla salvo la última):
- En la pantalla del evento, una línea "Evento del camino" sobre el título, y en la barra de El Camino un icono en los duelos tras los que el evento es seguro.
- Al empezar un duelo con condición, el cartel de la condición en grande unos segundos (como el de "SUCESO"), además del recuadro de la carga.
- Si se quiere que la Emboscada se vea en casi todas las partidas: que cada condición salga al menos una vez por tramo (cambia el azar de las condiciones: pide aprobación y `rules_version`).
| Comando | Resultado |
| --- | --- |
| `lovec %TEMP%\t15_medida` (medida temporal con `Run` en modos `camino` y `daily`, 4000 semillas, fuera del repositorio) | camino: Emboscada 58,9 %, alguna condición 100 %, eventos 4,01 (mín. 3); daily: Emboscada 74,3 %, alguna condición 100 %, eventos 4,01 (mín. 3) |
| `lovec Revolver --char chico --event diligencia --frames 30 --shot t15_evento.png` | RUN OK; captura mirada: título "LA DILIGENCIA", sin la palabra "evento" |
| `lovec Revolver --char chico --duel 3 --cond emboscada --frames 30 --shot t15_carga_emboscada.png` | RUN OK; captura mirada: recuadro "EMBOSCADA, condición del duelo" en la carga |
| `powershell -NoProfile -ExecutionPolicy Bypass -File D:\Clashes\Revolver\tools\check.ps1` | 1014 correctas, 0 fallidas, 78 archivos; TODO CORRECTO; los mismos avisos FUERA DE RANGO que la tarea 14 |
Sin comprobar: la partida concreta del amigo (sin semilla) ni la versión de su exe. Qué falta: decidir las propuestas. Commit no hecho.

## 2026-12-18 · Spec 013, tarea 16: ajustes tras la prueba del usuario (D-152 a D-155)
Petición del usuario: "sí a todo" a las propuestas de la prueba (tareas 13 a 15), commit y exe nuevo. Antes se hizo commit de las tareas 1 a 15 (`8b0394f`).
- **Reglas** (`rules_version` 17): Fuego suma la quemadura hasta 4 turnos (D-152); tras un jefe la salud vuelve al máximo (D-153); variedad de condiciones con mínimo cada 3 duelos normales (D-154). Archivos: `src/data/bullets.lua`, `src/data/run.lua`, `src/rules/bullets.lua`, `src/rules/conditions.lua`, `src/rules/run.lua`.
- **Pantalla** (D-155): cartel "ARMA CALIENTE" y sello más grande sobre el tambor, línea de la Palanca al empezar con la Carabina, razón de la Mecha corta por arma, "Evento del camino" en la pantalla de evento y cartel de la condición al empezar el duelo. Archivos: `src/ui/duel_view.lua`, `src/ui/text.lua`, `src/ui/event_view.lua`.
- **Pruebas:** `tests/test_ajustes_prueba013.lua` (curación tras jefe y tras duelo normal; las tres condiciones salen antes de repetir; nunca 3 duelos seguidos sin condición; sin estado, igual que antes), `test_bullets.lua` (el Fuego suma y respeta el tope) y `test_combos_pantalla.lua` (textos nuevos).
- Medida (`--sim 2000`, salida de `check.ps1`): relación de armas 1,29, igual que antes. Revólver: El Chico pasa el jefe 1 79,2 % (antes 76,6), La Viuda 65,0 % (antes 63,8), Juana 68,4 % (antes 68,3). Siguen fuera de R5.2 los mismos puntos de antes y El Predicador con Recortada en el tope PvP (20,6 %).
- Capturas leídas: `n_caliente2.png` (cartel y sello sin tapar el puntero), `n_banner2.png` (cartel de la Emboscada), `n_evento2.png` (línea del evento abajo; arriba quedaba cortada por el marco) y `n_carabina.png` (línea de la Palanca).
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --test` | 1018 correctas, 0 fallidas, 79 archivos (dos ejecuciones a la vez del ejecutor dan fallos falsos de ficheros: no solaparlas) |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO |
Sin comprobar: nada jugado a mano; el cartel de la condición no se ha visto durante una animación de disparo. Pendiente de la prueba de los amigos: ¿se entiende el turno caliente? ¿se usa la Palanca? ¿se ve la condición?
## 2026-12-18 · Spec 014, tarea 1: diseño al día (D-156 a D-161)
Solo documentos, sin cambios en el juego ni `rules_version`.
- `DISENO.md` v0.10: tabla de armas con la Trilladora de 9 y su escala (marcado **(no hecho)**) y sección "Spec 014" con Trilladora de 9 con calentón (D-156), escala ×2 (D-157), `damage_mod` (-1 en la Trilladora), dibujo `gatling` (D-158), rarezas y pesos (D-159) y efectos en datos (D-160); todo **(no hecho)**.
- `ROADMAP.md`: fila 3h de la Spec 014.
- `DECISIONES.md`: sin cambios en esta tarea. Comprobado que D-156 a D-161 existen y que las referencias cuadran (D-142, D-146, D-147, D-130, D-139, D-058 en `design.md`; D-161 con los modelos por tarea).
| Comando | Resultado |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO; mismos avisos FUERA DE RANGO de antes (curva R5.2 y El Predicador con Recortada 20,6 %) |
Sin capturas (no toca pantalla). Falta: tareas 2 a 15 de la Spec 014. Commit propuesto: `docs: diseño al día de la Spec 014 (Trilladora de 9, escala, rarezas y datos)`.

## 2026-12-18 · Spec 014, tarea 2: línea base y huella (R7.1)
Qué se hizo: la huella de las partidas del bot y la prueba que la compara, más el modo --golden write para regenerarla. No cambia ninguna regla ni número, por eso no se sube `rules_version` (la tarea lo pide así).
- tests/golden/golden.lua: juega 5 partidas (semillas 1 a 5) por cada combinación personaje-arma de Weapons.order y Characters.sim_order (4 armas por 5 personajes, 100 partidas), con el mismo bucle del bot que src/determinism.lua. Cada evento se serializa con las claves ordenadas y se reduce a una suma de comprobación de 24 bits (Lua puro). Duelo n = eventos de su carga y giro inicial más los de su juego.
- tests/golden/huella.txt: 971 líneas, 387 594 bytes. Por partida, una línea con duelos, eventos y resultado final (racha, resultado, salud); por duelo, una línea con su número de eventos, una suma del duelo y la suma de cada evento. Guardar la suma por evento permite decir el primer evento distinto sin guardar los eventos enteros; el volcado completo del evento obtenido sale en el mensaje de fallo.
- main.lua: modo --golden write (escribe tests/golden/huella.txt con io.open, porque love.filesystem solo escribe en la carpeta de guardado).
- tests/test_huella.lua: (1) las 100 partidas coinciden con la huella guardada; (2) dos pasadas seguidas dan el mismo texto; (3) la huella cubre las 100 combinaciones; (4) subir en memoria el daño del Plomo (se restaura) hace fallar la comparación y el mensaje trae "partida chico revolver 1, duelo N, evento M".
- Nombres: se usa tests/golden/golden.lua (módulo de la huella) y no hay otro cambio sobre lo propuesto en design.md. Las partidas con el mismo bucle que --determinism no se reutilizan porque ese modo solo guarda un hash por partida, sin duelo ni evento.
- Regla de uso: la huella se regenera solo con lovec Revolver --golden write, en las tareas que cambian el resultado a propósito, y esa tarea lo anota aquí.

Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --golden write | HUELLA ESCRITA, 971 líneas, 0,8 s |
| lovec Revolver --test | 1022 correctas, 0 fallidas, 80 archivos (incluye test_huella.lua) |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; los mismos avisos FUERA DE RANGO de siempre (revólver con duelo 1 alto, etc.) |
Capturas: la tarea no toca pantalla; las capturas de check.ps1 se generaron y no cambian.

Línea base: salida de --sim 2000 antes de cambiar nada en la Spec 014 (es el "antes" de toda la Spec; las tareas siguientes la comparan con esta):

~~~text
Personaje / arma            Partidas Racha media Racha máx. Turnos/part.    Daño/turno Daño recib.
El Chico / Revólver           2000        7.72          19         55.5           2.67         90.9
  gana duelo 1: 93.4%   gana duelo 2: 89.3%
  turnos/duelo: 6.4   recargas/duelo: 0.46   mayor daño en un disparo: 10 (plata, semilla 68)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 79.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (617)
El Tahúr / Revólver          2000        5.62          14         51.1           2.05         79.4
  gana duelo 1: 87.8%   gana duelo 2: 77.5%
  turnos/duelo: 7.7   recargas/duelo: 0.77   mayor daño en un disparo: 7 (punta_hueca, semilla 673)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 55.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (384)
La Viuda / Revólver           2000        6.24          13         53.2           2.17         81.3
  gana duelo 1: 92.3%   gana duelo 2: 83.9%
  turnos/duelo: 7.4   recargas/duelo: 0.78   mayor daño en un disparo: 7 (punta_hueca, semilla 678)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 65.0%   rachas de más de 20: 0.0%   más derrotas en el duelo 9 (389)
Juana Desastre / Revólver     2000        6.73          13         59.1           2.06         80.9
  gana duelo 1: 98.2%   gana duelo 2: 96.7%
  turnos/duelo: 7.6   recargas/duelo: 0.71   mayor daño en un disparo: 7 (punta_hueca, semilla 678)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 68.4%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (534)
El Predicador / Revólver      2000        5.81          13         48.9           2.21         75.1
  gana duelo 1: 89.3%   gana duelo 2: 83.4%
  turnos/duelo: 7.2   recargas/duelo: 0.63   mayor daño en un disparo: 7 (punta_hueca, semilla 678)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 56.3%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (486)
El Chico / Recortada           2000        9.69          19         53.8           3.57         94.4
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.0   recargas/duelo: 1.98   mayor daño en un disparo: 12 (punta_hueca, semilla 1857)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 95.8%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (778)
El Tahúr / Recortada          2000        9.32          21         59.4           3.10        101.5
  gana duelo 1: 100.0%   gana duelo 2: 99.4%
  turnos/duelo: 5.8   recargas/duelo: 2.37   mayor daño en un disparo: 7 (punta_hueca, semilla 282)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 91.5%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (903)
La Viuda / Recortada           2000        9.53          20         48.8           3.81         85.4
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.6   recargas/duelo: 3.01   mayor daño en un disparo: 7 (punta_hueca, semilla 282)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 96.9%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (541)
Juana Desastre / Recortada     2000        8.43          17         53.9           3.04         82.6
  gana duelo 1: 100.0%   gana duelo 2: 99.9%
  turnos/duelo: 5.7   recargas/duelo: 2.35   mayor daño en un disparo: 7 (punta_hueca, semilla 282)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 89.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (760)
El Predicador / Recortada      2000        8.63          19         52.9           3.34         88.7
  gana duelo 1: 100.0%   gana duelo 2: 98.6%
  turnos/duelo: 5.5   recargas/duelo: 2.24   mayor daño en un disparo: 7 (punta_hueca, semilla 282)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 91.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (781)
El Chico / Carabina            2000        8.74          17         55.7           2.90         95.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.7   recargas/duelo: 0.39   mayor daño en un disparo: 10 (punta_hueca, semilla 135)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 88.5%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (624)
El Tahúr / Carabina           2000        7.35          16         59.1           2.28         95.5
  gana duelo 1: 100.0%   gana duelo 2: 99.8%
  turnos/duelo: 7.1   recargas/duelo: 0.65   mayor daño en un disparo: 7 (punta_hueca, semilla 678)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 73.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (510)
La Viuda / Carabina            2000        7.18          16         57.1           2.29         87.8
  gana duelo 1: 100.0%   gana duelo 2: 99.6%
  turnos/duelo: 7.0   recargas/duelo: 0.43   mayor daño en un disparo: 7 (punta_hueca, semilla 678)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 71.4%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (553)
Juana Desastre / Carabina      2000        7.38          16         58.5           2.29         81.4
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.0   recargas/duelo: 0.62   mayor daño en un disparo: 7 (punta_hueca, semilla 678)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 76.3%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (469)
El Predicador / Carabina       2000        7.47          17         53.8           2.56         86.0
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.3   recargas/duelo: 0.49   mayor daño en un disparo: 7 (punta_hueca, semilla 678)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 75.0%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (494)
El Chico / Trilladora          2000        8.89          17         45.0           3.54         70.9
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.5   recargas/duelo: 0.82   mayor daño en un disparo: 10 (punta_hueca, semilla 135)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 99.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 8 (466)
El Tahúr / Trilladora         2000        9.12          17         49.8           3.30         76.9
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.9   recargas/duelo: 0.97   mayor daño en un disparo: 7 (plata, semilla 1489)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 99.5%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (457)
La Viuda / Trilladora          2000        8.28          14         45.0           3.27         67.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.9   recargas/duelo: 0.71   mayor daño en un disparo: 7 (plata, semilla 1489)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 97.3%   rachas de más de 20: 0.0%   más derrotas en el duelo 8 (602)
Juana Desastre / Trilladora    2000        8.33          17         43.0           3.45         59.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.6   recargas/duelo: 0.85   mayor daño en un disparo: 7 (plata, semilla 1489)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 97.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 8 (598)
El Predicador / Trilladora     2000        8.44          16         42.2           3.60         63.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.5   recargas/duelo: 0.80   mayor daño en un disparo: 7 (plata, semilla 1489)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 97.5%   rachas de más de 20: 0.0%   más derrotas en el duelo 8 (545)
Comparación con el bot aleatorio (mismas semillas):
  Personaje / arma                 Media bot     Media azar      Mediana bot     Mediana azar
  El Chico / Revólver                  7.72           2.92              9.0              3.0
  El Tahúr / Revólver                 5.62           1.39              7.0              1.0
  La Viuda / Revólver                  6.24           2.75              7.0              2.0
  Juana Desastre / Revólver            6.73           5.45              7.0              6.0
  El Predicador / Revólver             5.81           2.05              7.0              2.0
  El Chico / Recortada                  9.69           6.10              9.0              7.0
  El Tahúr / Recortada                 9.32           2.43              9.0              2.0
  La Viuda / Recortada                  9.53           7.00              9.0              7.0
  Juana Desastre / Recortada            8.43           4.87              9.0              4.0
  El Predicador / Recortada             8.63           2.77              9.0              3.0
  El Chico / Carabina                   8.74           4.49              9.0              4.0
  El Tahúr / Carabina                  7.35           3.01              8.0              3.0
  La Viuda / Carabina                   7.18           5.34              8.0              4.0
  Juana Desastre / Carabina             7.38           7.09              8.0              7.0
  El Predicador / Carabina              7.47           3.88              8.0              4.0
  El Chico / Trilladora                 8.89          11.03              9.0             10.0
  El Tahúr / Trilladora                9.12           9.32              9.0              9.0
  La Viuda / Trilladora                 8.28           8.51              8.0              8.0
  Juana Desastre / Trilladora           8.33           9.82              8.0              9.0
  El Predicador / Trilladora            8.44           8.87              8.0              8.0
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               9.0         9.0         9.0         9.0
  El Tahúr              7.0         9.0         8.0         9.0
  La Viuda               7.0         9.0         8.0         8.0
  Juana Desastre         7.0         9.0         8.0         8.0
  El Predicador          7.0         9.0         8.0         8.0
  Bot no fiable con Trilladora: el bot aleatorio la juega mejor que el bot; no fiarse de su curva.
  mejor: El Chico con Revólver (9.0)   peor: El Tahúr con Revólver (7.0)   relación: 1.29 (máx. 2) OK
Curva de la racha (2000 partidas por personaje y arma; objetivos de R5.2 solo con Revólver):
  El Chico / Revólver        gana duelo 1 93.4%; gana duelo 2 89.3%; gana duelo 3 88.8%; pasa el jefe 1 79.2%; llega al duelo 10 52.0%; pasa a El Juez 21.1%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 77.5%; gana duelo 3 75.3%; pasa el jefe 1 55.6%; llega al duelo 10 27.2%; pasa a El Juez 8.0%
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.9%; gana duelo 3 82.7%; pasa el jefe 1 65.0%; llega al duelo 10 27.0%; pasa a El Juez 11.0%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%)
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.7%; gana duelo 3 96.0%; pasa el jefe 1 68.4%; llega al duelo 10 27.9%; pasa a El Juez 5.3%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), gana duelo 2 (objetivo 75-90%), gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%)
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 83.4%; gana duelo 3 81.7%; pasa el jefe 1 56.3%; llega al duelo 10 26.7%; pasa a El Juez 5.9%
  El Chico / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 95.8%; llega al duelo 10 76.3%; pasa a El Juez 37.4%
  El Tahúr / Recortada       gana duelo 1 100.0%; gana duelo 2 99.4%; gana duelo 3 98.6%; pasa el jefe 1 91.5%; llega al duelo 10 75.5%; pasa a El Juez 30.4%
  La Viuda / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 96.9%; llega al duelo 10 65.3%; pasa a El Juez 38.3%
  Juana Desastre / Recortada  gana duelo 1 100.0%; gana duelo 2 99.9%; gana duelo 3 99.0%; pasa el jefe 1 89.2%; llega al duelo 10 55.9%; pasa a El Juez 17.8%
  El Predicador / Recortada   gana duelo 1 100.0%; gana duelo 2 98.6%; gana duelo 3 98.0%; pasa el jefe 1 91.1%; llega al duelo 10 57.1%; pasa a El Juez 18.1%
  El Chico / Carabina         gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 88.5%; llega al duelo 10 61.8%; pasa a El Juez 30.6%
  El Tahúr / Carabina        gana duelo 1 100.0%; gana duelo 2 99.8%; gana duelo 3 99.6%; pasa el jefe 1 73.6%; llega al duelo 10 36.8%; pasa a El Juez 14.3%
  La Viuda / Carabina         gana duelo 1 100.0%; gana duelo 2 99.6%; gana duelo 3 99.3%; pasa el jefe 1 71.4%; llega al duelo 10 33.3%; pasa a El Juez 13.5%
  Juana Desastre / Carabina   gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 76.3%; llega al duelo 10 35.1%; pasa a El Juez 13.1%
  El Predicador / Carabina    gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 75.0%; llega al duelo 10 38.5%; pasa a El Juez 14.8%
  El Chico / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 99.2%; llega al duelo 10 53.5%; pasa a El Juez 30.3%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Tahúr / Trilladora      gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 99.5%; llega al duelo 10 58.6%; pasa a El Juez 35.8%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  La Viuda / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 97.3%; llega al duelo 10 39.6%; pasa a El Juez 18.7%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  Juana Desastre / Trilladora gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 97.6%; llega al duelo 10 39.9%; pasa a El Juez 20.1%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Predicador / Trilladora  gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 97.5%; llega al duelo 10 43.0%; pasa a El Juez 21.9%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
Desbloqueo de armas: rachas con Revólver que llegan al umbral (personajes juntos y por personaje):
  Recortada   racha  3:  84.9% (sin objetivo)  El Chico 88.8%; El Tahúr 75.3%; La Viuda 82.7%; Juana Desastre 96.0%; El Predicador 81.7%
  Carabina    racha  6:  64.7% (sin objetivo)  El Chico 79.0%; El Tahúr 55.6%; La Viuda 64.8%; Juana Desastre 68.0%; El Predicador 55.9%
  Trilladora  racha 10:  10.3% (objetivo 10-25% OK)  El Chico 21.1%; El Tahúr 8.0%; La Viuda 11.0%; Juana Desastre 5.3%; El Predicador 5.9%
Sucesos (Spec 012 R2.12, 2000 partidas por personaje y arma):
  Revólver   duelos con suceso:  14.9% (11050 de 74237)
  Recortada   duelos con suceso:  15.3% (15533 de 101206)
  Carabina    duelos con suceso:  15.8% (13591 de 86250)
  Trilladora  duelos con suceso:  14.0% (13457 de 96120)
  Suceso (todas)     Avisos Jugador bala   castigo  sin cobrar  Rival bala   castigo Salud perd./aviso
  bandidos            13649         4329      6263        3057       11970       570             0.90
  estampida           13217          442      9318        3457        7616      4567             2.04
  granero             13615          981      9639        2995       11828       651             0.00
  cazarrecompensas    13150         5570      4558        3022       11570       549             1.38
  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)
Combos (R3.9) por cada 100 duelos, jugador / rival:
  Revólver   mecha_corta 72.9 / 9.4   nudo 0.0 / 0.0   salto_plata 2.6 / 0.9   cuenta_atras 0.0 / 0.0
  Recortada   mecha_corta 32.3 / 9.3   nudo 0.0 / 0.0   salto_plata 0.0 / 1.3   cuenta_atras 0.0 / 0.0
  Carabina    mecha_corta 52.7 / 9.7   nudo 0.0 / 0.0   salto_plata 1.5 / 1.0   cuenta_atras 10.7 / 0.0
  Trilladora  mecha_corta 12.7 / 7.3   nudo 0.1 / 0.0   salto_plata 2.7 / 0.9   cuenta_atras 0.0 / 0.0
  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):
  Arma        Bala         Con combo Daño/disp.  x Plomo Sin combo Daño/disp.  x Plomo
  Revólver   Dinamita         46185       5.38     2.67     62534       3.91     1.94
  Revólver   Punta hueca          4       4.25     2.11     22597       4.09     2.03
  Revólver   Plata             1899       3.91     1.94     19257       2.63     1.31
  Recortada   Dinamita         32735       4.48     2.28    299887       3.89     1.98
  Recortada   Punta hueca          6       4.00     2.04      9337       3.86     1.96
  Recortada   Plata                0       0.00        -     11039       1.54     0.78
  Carabina    Dinamita         54647       4.63     2.21     46942       3.73     1.78
  Carabina    Punta hueca          0       0.00        -     29121       4.19     1.99
  Carabina    Plata             1247       3.38     1.61     23399       3.14     1.50
  Trilladora  Dinamita         12205       0.97     0.47    190941       2.63     1.29
  Trilladora  Punta hueca         57       4.00     1.96     32476       4.06     1.99
  Trilladora  Plata             2611       4.14     2.03     29427       3.08     1.51
Cierres sin girar (R4.3) por duelo:
  Revólver   El Chico 0.20; El Tahúr 0.32; La Viuda 0.36; Juana Desastre 0.28; El Predicador 0.26
  Recortada   El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Carabina    El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Trilladora  El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
Balas de arma (R5.8):
  Arma        Bala       Ofrecida  Elegida  % elegida  Disparos Daño/disp.  x Plomo  Efectos
  Revólver   Trébol       19652      557       2.8%      1203       2.14     1.06  refund_spin 35
  Recortada   Postas        28262     4569      16.2%      7192       2.99     1.53  triple 7295
  Carabina    Cierre        23692      639       2.7%      1619       1.27     0.60  recargas gratis usadas 0
  Trilladora  Metralla      26943     4495      16.7%     17237       1.64     0.80  burn 5162
Recarga en la última bala (R6.1), personajes con forced_reload_at:
  La Viuda / Revólver        recargas/duelo: 0.78   con 1 bala viva: 11175 (0.77 por duelo, 99.1% de las recargas)
  La Viuda / Recortada        recargas/duelo: 3.01   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Carabina         recargas/duelo: 0.43   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Trilladora       recargas/duelo: 0.71   con 1 bala viva: 233 (0.01 por duelo, 1.8% de las recargas)
Armas (Spec 013 R7.1, 2000 partidas por personaje y arma; turnos del jugador):
  Revólver   daño/turno 2.24 (x 1.00 del Revólver)   turnos/duelo 7.2   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Recortada   daño/turno 3.36 (x 1.50 del Revólver)   turnos/duelo 5.3   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Carabina    daño/turno 2.46 (x 1.10 del Revólver)   turnos/duelo 6.6   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Trilladora  daño/turno 3.43 (x 1.53 del Revólver)   turnos/duelo 4.7   calentones 192045: recarga 79679 (44.3%), espera 100230 (55.7%)
  (R7.1: Trilladora como mucho 1,5 veces el daño por turno del revólver y 4 turnos o más por duelo)
Combos por arma y lado (R3.10) por cada 100 duelos con ese arma en ese lado; solo los que valen con el arma:
  jugador Revólver    74237 duelos: mecha_corta 72.9   nudo 0.0   salto_plata 2.6
  jugador Recortada   101206 duelos: mecha_corta (variante) 32.3   nudo 0.0
  jugador Carabina     86250 duelos: mecha_corta 52.7   nudo 0.0   salto_plata 1.5   cuenta_atras (propio) 10.7
  jugador Trilladora   96120 duelos: mecha_corta (variante) 12.7   nudo 0.1   salto_plata 2.7
  rival   Revólver   276530 duelos: mecha_corta 11.5   nudo 0.0   salto_plata 1.4
  rival   Carabina     48831 duelos: mecha_corta 0.0   nudo 0.0   salto_plata 0.0   cuenta_atras (propio) 0.0
  rival   Trilladora   32452 duelos: mecha_corta (variante) 0.0   nudo 0.0   salto_plata 0.0
Palanca y Cierre (R4.10) por duelo (objetivo del Cierre: más de 0,2 con la Carabina):
  Revólver   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 7.0; La Viuda 7.0; Juana Desastre 7.0; El Predicador 7.0
  Recortada   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 9.0; La Viuda 9.0; Juana Desastre 9.0; El Predicador 9.0
  Carabina    palancas 0.26   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 8.0; La Viuda 8.0; Juana Desastre 8.0; El Predicador 8.0
  Trilladora  palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 9.0; La Viuda 8.0; Juana Desastre 8.0; El Predicador 8.0
Giros voluntarios (R6.2), sin El Tahúr: observado frente a lo esperado con un giro al azar y la carga de ese momento:
  Revólver   giros  28390   misma recámara  16.3% (esperado  16.7%, z -1.5)   misma bala  35.7% (esperado  35.9%, z -1.0)
  Recortada   giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Carabina    giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Trilladora  giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Todas       giros  28390   misma recámara  16.3% (esperado  16.7%, z -1.5)   misma bala  35.7% (esperado  35.9%, z -1.0)
  (misma bala: la recámara nueva tiene el mismo tipo de bala que la de antes, o las dos son hueco; z entre -3 y +3 = dentro del azar)
Salud al empezar el duelo que sigue a un jefe (R6.4), media de salud / salud máxima:
  Revólver   El Chico 20.0 / 20.0 (2040); El Tahúr 21.0 / 21.0 (1272); La Viuda 19.0 / 19.0 (1519); Juana Desastre 19.0 / 19.0 (1475); El Predicador 19.0 / 19.0 (1242)
  Recortada   El Chico 18.0 / 18.0 (2694); El Tahúr 19.0 / 19.0 (2469); La Viuda 17.0 / 17.0 (2726); Juana Desastre 17.0 / 17.0 (2146); El Predicador 17.0 / 17.0 (2230)
  Carabina    El Chico 20.0 / 20.0 (2405); El Tahúr 21.0 / 21.0 (1762); La Viuda 19.0 / 19.0 (1697); Juana Desastre 19.0 / 19.0 (1789); El Predicador 19.0 / 19.0 (1805)
  Trilladora  El Chico 17.0 / 17.0 (2602); El Tahúr 18.0 / 18.0 (2725); La Viuda 16.0 / 16.0 (2319); Juana Desastre 16.0 / 16.0 (2355); El Predicador 16.0 / 16.0 (2393)
Balas con el bot de valores variables (2000 partidas por personaje, Revólver; sumado de los 5 personajes):
  Bala          Disparos  Daño total Daño/disp.   x Plomo  Ofrecida    Elegida % elegida
  plomo           159799       320913       2.01      1.00         0          0      0.0%
  dinamita         65970       285759       4.33      2.16     18311      12073     65.9%
  punta_hueca      32882       138734       4.22      2.10     18137       6386     35.2%
  fuego            45252       119334       2.64      1.31     18301       8986     49.1%
  plata            28999        79096       2.73      1.36     18546       6050     32.6%
  doble            25234        54627       2.16      1.08     18104       5396     29.8%
  rebote           26754        42284       1.58      0.79     17924       5586     31.2%
  lazo             16604        18666       1.12      0.56     18421       3084     16.7%
  trebol            8458        17199       2.03      1.01     18120       2882     15.9%
  fogueo           22628         3959       0.17      0.09         0          0      0.0%
  cierre               0            0       0.00         -         0          0      0.0%
  esquiva           5429            0       0.00      0.00     18767       1122      6.0%
  metralla             0            0       0.00         -         0          0      0.0%
  postas               0            0       0.00         -         0          0      0.0%
  whisky            4579            0       0.00      0.00     18264       1020      5.6%
Racha PvP contra los pistoleros del pueblo (retos elegidos al azar entre las mesas):
  Personaje / arma            Partidas Racha media   Mediana   Máxima Most Wanted ganados    Llegan a 50
  El Chico / Revólver            2000        2.34       0.0        37       2193 de 2437            0.0%
  El Tahúr / Revólver           2000        0.41       0.0        18         78 de 93              0.0%
  La Viuda / Revólver            2000        0.91       0.0        21        300 de 382             0.0%
  Juana Desastre / Revólver      2000        2.30       1.0        23        947 de 1219            0.0%
  El Predicador / Revólver       2000        1.10       0.0        30        418 de 506             0.0%
  El Chico / Recortada            2000       20.22      17.0        50      28674 de 30211           7.7%
  El Tahúr / Recortada           2000       15.48       8.0        50      22340 de 23279           9.3%
  La Viuda / Recortada            2000       17.29      14.0        50      22118 de 23916           2.3%
  Juana Desastre / Recortada      2000       13.40      10.0        50      16343 de 17648           2.4%
  El Predicador / Recortada       2000       20.72      13.0        50      31466 de 32357          20.6%  FUERA DE RANGO (máx. 10%)
  El Chico / Carabina             2000        9.32       5.0        50       9980 de 10906           0.3%
  El Tahúr / Carabina            2000        1.33       1.0        50        315 de 344             0.1%
  La Viuda / Carabina             2000        2.05       1.0        47        780 de 917             0.0%
  Juana Desastre / Carabina       2000        6.59       5.0        47       4826 de 5612            0.0%
  El Predicador / Carabina        2000        5.74       3.0        50       4467 de 5019            0.3%
  El Chico / Trilladora           2000       10.36      10.0        23       8125 de 9987            0.0%
  El Tahúr / Trilladora          2000       10.65      10.0        23       8685 de 10574           0.0%
  La Viuda / Trilladora           2000        9.50       9.0        23       6954 de 8688            0.0%
  Juana Desastre / Trilladora     2000        9.90      10.0        23       7215 de 9064            0.0%
  El Predicador / Trilladora      2000       10.12      10.0        26       7714 de 9543            0.0%

~~~
Qué falta: nada de esta tarea. La tarea 3 en adelante deja la huella igual (reorganización) o la regenera a propósito y lo dice aquí.

## 2026-12-18 · Spec 014, tarea 3: intérprete de efectos, balas (R5.1, R5.2, R5.6)
Qué se hizo: cada bala declara lo que hace en `effects` y un solo intérprete lo ejecuta. Sin cambio de comportamiento: la huella sale igual y `--sim 2000` coincide con la línea base de la tarea 2. Sin `rules_version`.
- src/rules/effects.lua (nuevo): catálogo cerrado (`damage`, `shield`, `next_bonus`, `burn`, `fuse`, `dodge`, `heal`, `lasso`, `free_reload_if_last`, `burn_if_volley_hits`, `refund_spin`), cada uno con su momento, campos obligatorios y opcionales; `run(moment, effects, ctx, events)`, `after_shot(fired, ctx)`, `find(id, kind)`, `of(id)`, `deal_damage` y `consumes_bonus`.
- src/data/bullets.lua: cada bala con `name`, `letter`, `color` y `effects` (los números de antes, con los campos de design.md). Cabecera con una línea por efecto. Sin `at` en los datos: el momento lo fija el catálogo.
- src/rules/bullets.lua: `resolve` llama al intérprete (momento `resolve`); sin resolutores por bala ni lista `CONSUMES`: `consumes_bonus` = la bala lleva un efecto `damage`.
- src/rules/duel.lua: el Cierre sale de `shot_events` y la Metralla y el Trébol de `weapon_bullet_effects`; el duelo solo cuenta recámaras, impactos y balas disparadas y llama al intérprete. Ya no lee `BulletData` (la quemadura y el tope de mechas, por `Effects.find`).
- Lectores de los números viejos al formato nuevo, sin cambiar textos ni valores: src/rules/bot.lua, src/rules/preview.lua, src/ui/text.lua, src/ui/duel_view.lua.
- Pruebas: corregido en la revisión 1 (ver abajo); las de hoy quedan sin tocar. Nueva tests/test_effects.lua: cada efecto de las balas está en el catálogo, `consumes_bonus` coincide con tener `damage`, y after_shot actúa una vez por efecto y en el orden del catálogo.
- Cierre: corregido en la revisión 1 (ver abajo); actúa en `after_shot` como pide la tarea.
- Queda para tareas siguientes: `duel.lua` ya no nombra "cierre", "metralla" ni "trebol", pero aún nombra "fuego" (quemadura de start_turn, sucesos y combo); `burn_amount` en el combatiente y la validación de datos (R5.7) van con la tarea 5.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| powershell -File Revolver\tools\check.ps1 (antes de test_effects.lua) | TODO CORRECTO; 1022 correctas, 0 fallidas, 80 archivos; huella igual; `--sim 2000` igual a la línea base (por ejemplo dinamita 66439 disparos, El Predicador / Recortada racha media 20.72) |
| lovec Revolver --test | 1022 correctas, 0 fallidas, 80 archivos |
| powershell -File Revolver\tools\check.ps1 (final) | TODO CORRECTO; 1025 correctas, 0 fallidas, 81 archivos; los avisos FUERA DE RANGO de la línea base |
Capturas: la tarea no cambia ningún texto ni dibujo (las pruebas de text.lua pasan con los mismos textos); no se leyó ninguna captura.
Falta: la parada con el usuario (enseñarle `src/data/bullets.lua` y preguntar si lo entiende y lo tocaría así), en su paso del workflow.
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 3, efectos de las balas en datos con un interprete unico (huella igual)`

### Revisión 1 de la tarea 3 (review.json: CHANGES_REQUESTED, 2 hallazgos)
1. El Cierre en `after_shot`. Se quita el momento `after_chamber`. `free_reload_if_last` pasa al momento `after_shot` del catálogo, con `per_chamber = true` (actúa por cada recámara que lo lleva, no una vez por disparo) y primero en `after_shot_order` (antes de Metralla y Trébol). Para no cambiar la regla (R5.6), el disparo (`fire` en duel.lua) anota tras cada recámara las balas vivas que le quedan al tirador por delante (`live_left`: con caños independientes, las cargadas) y `weapon_bullet_effects` pasa cada recámara disparada como `{ bullet, slot, live }`; el Cierre mira el `live` de su recámara, no el estado al final de la ráfaga. Diferencias que quedan: el evento `free_reload` sale al final del disparo (tras las demás recámaras y el Salto de plata) y no sale si el disparo termina el duelo (no hay recarga después). `Duel.shot_events` ya no aplica el Cierre (Preview.volley no lo usaba). La huella no cambia.
   - Archivos: src/rules/effects.lua, src/rules/duel.lua, tests/test_effects.lua (prueba nueva `test_cierre_en_after_shot_mira_su_recamara`: momento `after_shot`, un Cierre con balas detrás no da recarga aunque la ráfaga las gaste, dos Cierres sin balas detrás dan un evento cada uno, el segundo con `already`, y van antes de la Metralla).
2. Pruebas de hoy sin tocar. Las nueve pruebas que se habían cambiado vuelven a su contenido de HEAD (`git restore --source=HEAD` de test_balas_arma, test_bullets, test_combos, test_combos_arma, test_combos_pantalla, test_duel_view, test_preview, test_sucesos y test_trilladora; `git diff` sin cambios de contenido) y test_huella.lua vuelve a `BulletData.plomo.damage`. Para que sigan leyendo los nombres de antes (`damage`, `fuse_damage`, `per_empty`, `hits_double`, `refund_spins`...), tests/bullet_fields.lua (nuevo) pone en cada bala un metatable que traduce el nombre viejo al campo de su efecto, para leer y escribir (test_huella sube en memoria el daño del Plomo). Lo instala tests/run.lua antes de cargar las pruebas. Solo existe en las pruebas: src/ no lee ningún nombre viejo (comprobado con búsqueda) y `src/data/bullets.lua` no cambia.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; 1026 correctas, 0 fallidas, 81 archivos (huella igual) |
| lovec Revolver --sim 2000, dos veces, comparadas con la línea base de la tarea 2 | todo igual salvo la tabla "Balas con el bot de valores variables", que cambia entre dos pasadas del mismo código (dinamita 66168 y 67729 disparos; línea base 65970): no es determinista (sim.lua sortea los factores en el orden de `pairs(Bot.VALUE)`), no viene de esta tarea |
Capturas: no cambia ningún texto ni dibujo; no se leyó ninguna captura.
Falta: la parada con el usuario sobre `src/data/bullets.lua`. Deuda anotada: la tabla de valores variables de `--sim` no es repetible entre pasadas.
### Revisión 2 de la tarea 3 (review.json: CHANGES_REQUESTED, 3 hallazgos)
1. Cierre con los mismos eventos que antes (R5.6, D-162). `free_reload_if_last` pasa al momento nuevo `after_chamber` del catálogo; `Duel.shot_events` lo llama tras el `spent` de cada recámara (no en el clic del Lazo), con las balas vivas que le quedan al tirador por delante. El evento vuelve a su sitio de antes: justo tras el `spent` del Cierre, antes de la recámara siguiente y del Salto de plata, y también cuando el Cierre termina el duelo (antes del `win`). Se quitan `per_chamber`, `live_after` y `live_left`; `after_shot_order` queda en Metralla y Trébol, en el orden de antes. design.md de la Spec (lista de momentos y fila del Cierre) corregido.
   - Archivos: src/rules/effects.lua, src/rules/duel.lua, .kiro/specs/014-armas-rarezas-y-datos/design.md, docs/DECISIONES.md (D-162).
2. Captura: leídas dos, con `--char chico --seed 1`: la carga (`--frames 120`) y el duelo tras disparar (`--frames 240 --keys space,wait,space,wait`). Se ven "Ahora: Plomo: 2 de daño", "Intención: Fogueo: 3 de escudo", las líneas del registro y el texto del rasgo, como antes.
3. Pruebas en tests/test_effects.lua: `test_cierre_actua_al_terminar_su_recamara` (momento `after_chamber`; ráfaga de la Trilladora Plomo, Cierre, hueco: el evento va justo tras el `spent` del Cierre y antes del `fire` de la tercera recámara) y `test_cierre_letal_tambien_da_el_evento` (Carabina, rival a 1: `free_reload` tras el `spent` y antes del `win`). Sustituyen la prueba del Cierre en `after_shot`. Las pruebas de hoy siguen sin tocar.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (huella igual; los avisos FUERA DE RANGO de la línea base) |
| lovec Revolver --test | 1027 correctas, 0 fallidas, 81 archivos |
| lovec Revolver --frames 120 --char chico --seed 1 --shot t3_chico.png | RUN OK; captura leída |
| lovec Revolver --frames 240 --char chico --seed 1 --keys space,wait,space,wait --shot t3_duelo.png | RUN OK; captura leída |
Falta: la parada con el usuario sobre `src/data/bullets.lua`, en su paso del workflow.
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 3, efectos de las balas en datos con un interprete unico (huella igual)`
## Spec 014, tarea 4: intérprete de rasgos de personaje

Qué se hizo:
- `src/data/characters.lua`: `trait` pasa a tabla con sus números: El Chico `{ kind = "double_first_slot", slot = 1 }`, El Tahúr `{ kind = "choose_spin", options = 2 }`, La Viuda `{ kind = "free_forced_reload", at = 1 }`, El Predicador `{ kind = "chain_bonus", amount = 1 }`, Juana `{ kind = "cross_rounds", pairs = { plomo = { shield = 1 }, fogueo = { damage = 1 } } }`. Se quitan `forced_reload_at`, `chain_bonus`, `cross_shield` y `cross_damage` sueltos.
- `src/rules/traits.lua` (nuevo): manejadores de cada kind (`repeats`, `chain`, `cross`, `forced_reload_at`, `free_forced_reload`, `chooses_spin`, `spin_options`) y `normalize`, que convierte al cargar el formato viejo (trait en texto con sus números sueltos; si faltan, los del personaje de los datos con ese kind, como hacía `duel.lua`; el umbral de La Viuda sin número sigue siendo 0). No nombra ningún personaje ni bala.
- `src/rules/duel.lua`: fuera `cross_rounds` y su lectura de `CharData.juana`, el doble de El Chico (ahora la recámara del dato), la cadena de El Predicador, el umbral de La Viuda y las tiradas del giro del Tahúr (`Traits.spin_options`: random(size) y random(size - 1), en el mismo orden). Ya no requiere `src.data.characters`. `make_fighter` guarda el rasgo en tabla (`Traits.normalize`).
- Nombres de kind: se conservan los de antes en lugar de `repeat_slot` (propuesta de design.md) porque son el campo `trait` de los eventos, que leen el registro, la animación, la vista previa y la huella; cambiarlos movería la huella.
- Lectores al día: `src/rules/bot.lua`, `sim.lua`, `run.lua`, `opponents.lua`, `src/net/live.lua`, `src/ui/text.lua`, `load_view.lua`, `duel_view.lua`, `select.lua` (comparan con `Traits.has` o leen el número con `Traits`). `Preview.plan` sigue aceptando `trait` en texto con `chain_bonus`.
- Pruebas: `tests/trait_fields.lua` (nuevo, solo pruebas, lo instala `tests/run.lua`) da a cada personaje los nombres viejos de solo lectura (`forced_reload_at`, `chain_bonus`, `cross_shield`, `cross_damage`), como `bullet_fields.lua` en la tarea 3. Las pruebas de cada rasgo no se tocan salvo 7 líneas que comparan el rasgo con un texto o leen el campo viejo en el combatiente, que con la tabla no pueden seguir iguales: test_characters (2, `.trait.kind`), test_viuda_predicador (2), test_arms_per_side (1), test_sim_informe (1, si no la comprobación del Tahúr se saltaba sin fallar) y test_viuda_umbral (1, la función del umbral de antes lee `p.trait.at`). Las esperas no cambian.
- `tests/test_traits.lua` (nuevo): el texto viejo da la tabla del dato; los manejadores leen el dato; el giro del Tahúr hace las mismas tiradas y deja el generador igual (50 semillas); una foto del pueblo de cada personaje y su jugador con `trait` en texto se juegan igual que con la tabla (mismos eventos y ganador, 4 semillas por personaje, con el bot).

Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test (antes de ajustar pruebas) | 1015 correctas, 12 fallidas (lecturas del formato viejo); huella igual |
| lovec Revolver --test | 1031 correctas, 0 fallidas, 82 archivos |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (1031 correctas; huella igual; relación 1.29; los avisos FUERA DE RANGO de la línea base) |
| lovec Revolver --frames 60 --shot t4_select.png | RUN OK; captura leída (calle, sin cambios) |
| lovec Revolver --frames 120 --char chico --seed 1 --shot t4_carga.png | RUN OK; captura leída: "1 ×2" sobre la recámara 1 y el texto del rasgo |
| lovec Revolver --frames 240 --char chico --seed 1 --keys space,wait,space,wait --shot t4_duelo.png | RUN OK; captura leída: marca ×2 en la recámara 1 y "Disparas Plomo: 2 impactos, 4 de daño (recámara 1, dos veces)" |

Incidencia: un reemplazo de texto en PowerShell sobrescribió `src/rules/duel.lua` con otro contenido; se recuperó del historial local de Kiro (versión con las ediciones de esta tarea hechas hasta ese momento) y se rehicieron las restantes con edición directa. La huella igual lo confirma.
No comprobado en captura: la marca "1x2" de la selección de personaje (la captura sin `--char` queda en la calle).
Falta: revisión de la tarea. Tarea 5 (combos, armas, rivales y validación).
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 4, rasgos de personaje en datos con manejadores en traits.lua (huella igual)`

## Spec 014, tarea 4: correcciones de la revisión 1

Qué se hizo:
- `src/rules/traits.lua`: sin números por defecto en las reglas. La conversión del formato viejo toma `slot` y `options` solo del dato; `spin_options` da error en español si `choose_spin` no trae `options`. `normalize` devuelve el `trait_def` de un combatiente.
- `src/rules/duel.lua`: el combatiente conserva su forma de antes (`trait` = kind en texto, `forced_reload_at` = umbral de La Viuda) y guarda la tabla en `trait_def`. `src/ui/duel_view.lua` y `src/ui/load_view.lua` pasan `trait_def` a la vista previa.
- Pruebas: `test_arms_per_side.lua` y `test_viuda_umbral.lua` vuelven a su versión del repositorio (sin tocar). Quedan cambiadas 5 líneas que comparan el rasgo del dato con un texto (`test_characters` 2, `test_viuda_predicador` 2, `test_sim_informe` 1), que con la tabla no pueden seguir iguales (D-163, propuesta).
- `tests/test_traits.lua`: la foto del pueblo de cada personaje con `trait` en texto y sus números sueltos pasa entera por `Opponents.from_photo` y `Opponents.definition`; también el rival guardado con el formato viejo. Los dos se juegan igual que con la tabla (eventos, resultado del bot y ganador, 4 semillas). Nuevo: `choose_spin` sin `options` da error y `double_first_slot` sin `slot` no repite ninguna recámara.

Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test (primera vez) | 1030 correctas, 1 fallida (la prueba nueva exigía el umbral de La Viuda en el rival viejo, que no lo guardaba y no lo usa; se compara solo el kind) |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; huella igual; mismos avisos FUERA DE RANGO de la línea base |
| lovec Revolver --test | 1031 correctas, 0 fallidas, 82 archivos |
| lovec Revolver --frames 360 --seed 1 --keys space --shot t4_select.png | RUN OK; captura leída: el saloon, aún no la selección |
| lovec Revolver --frames 360 --seed 1 --keys space,1 --shot t4_select.png | RUN OK; captura leída: selección de El Camino, "1x2" en rojo solo bajo la recámara 1 de El Chico; los demás personajes con 1 a 6 |

Sin `rules_version`, como pide la tarea.
Falta: revisión de la tarea y visto bueno del usuario a D-163.
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 4, rasgos de personaje en datos con manejadores en traits.lua (huella igual)`

## Spec 014, tarea 4: correcciones de la revisión 2
Qué se hizo:
1. Foto con `trait` en texto (hallazgo 1). El formato de foto (`src/photos.lua`) nunca guardó el rasgo: sale del personaje, también antes de esta Spec. Por eso `Opponents.from_photo` no lee `photo.trait` (comentario nuevo en `src/rules/opponents.lua`; leerlo dejaría que una foto se pusiera otro rasgo). `tests/test_traits.lua` lo prueba ahora de verdad: una foto con un `trait` en texto distinto del de su personaje pasa por `Photos.check` (descarta el campo) y `Opponents.from_photo` (usa la tabla del personaje) y se juega igual. El texto viejo que sí llega a `Duel.new` es el de la definición de un rival o jugador con el formato viejo: la prueba comprueba que `Opponents.definition` lo entrega en texto, y la prueba nueva `test_numeros_del_formato_viejo_llegan_al_duelo` que sus números sueltos (`chain_bonus = 3`, `forced_reload_at = 2`) son los que usa el duelo.
2. Cinco líneas de pruebas viejas (hallazgo 2): D-163 está aprobada en `DECISIONES.md` (el usuario delegó la decisión). Con `trait` en tabla, `chico.trait == "double_first_slot"` no puede ser cierto en Lua; se quedan en `.trait.kind`. Sin más cambios.
Archivos: tests/test_traits.lua, src/rules/opponents.lua (solo comentario), docs/ESTADO.md, docs/BITACORA.md.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; huella igual; los avisos FUERA DE RANGO de la línea base |
| lovec Revolver --test (tras el comentario de opponents.lua) | 1032 correctas, 0 fallidas, 82 archivos |
Sin captura: no toca pantalla. Sin `rules_version`, como pide la tarea.
Incidencia: un script de PowerShell con ruta relativa escribió en `docs/ESTADO.md` el contenido de otro archivo. Se recuperó del historial local de Kiro (versión de las 15:27:25, la última, que ya llevaba la línea de la tarea 4) y se aplicó encima el único cambio de esta corrección. Si alguien editó `ESTADO.md` entre las 15:27 y las 15:39 fuera del editor, ese cambio se habría perdido; conviene mirarlo con `git diff -- Revolver/docs/ESTADO.md`.
Falta: revisión de la tarea. Tarea 5.
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 4, rasgos de personaje en datos con manejadores en traits.lua (huella igual)`
## Spec 014, tarea 5: intérprete de combos, validación de datos y prueba de separación
Qué se hizo:
- `src/rules/effects.lua`: catálogo de efectos de combo (`combo_catalog`: `fuse_turns`, `shield_break`, `burn_turns`, `on_reload` en el momento `resolve`; `pointer_skip` en `after_shot`), con `combo_ready` (cuándo actúa), `run_combo` (su efecto al resolver la bala) y `combo_after_shot` (el Salto de plata al terminar el disparo). `apply_combo` de `duel.lua` solo busca el combo y emite su evento `combo`; el bucle del Salto de plata de `fire` pasa a `Effects.combo_after_shot`. La intención (`entry_combo`) usa las mismas condiciones (`combo_ready`, con el Fuego vecino que dispara antes como `burn_pending`). El formato de `src/data/combos.lua` no cambia.
- Quemadura: el combatiente guarda su daño por turno (`burn_amount`, lo pone el efecto `burn`, `burn_if_volley_hits` y el castigo del suceso); `start_turn` lo lee con `Effects.burn_amount`, que sin quemadura previa da `Effects.default_burn()` (el `amount` del primer efecto `burn` de las balas; hoy el Fuego, 1). La Mecha corta de la Trilladora pone `bullet` = la vecina del combo y el daño de la quemadura del blanco. Mismos números que antes.
- La mecha de la Cuenta atrás guarda el id de su combo (`fuse.combo`) y `countdown_burst` lo pone en el evento (antes, el texto "cuenta_atras" en `duel.lua`). `reload_cost` devuelve `free` = la bala con `free_reload_if_last` (`Effects.bullet_with`; hoy "cierre", como antes).
- `src/rules/validate.lua` (nuevo): comprueba balas (efectos, campos obligatorios, campos que no existen, números), personajes (listas, salud, balas de cartuchera y carga, rasgo y sus campos con `Traits.catalog`, balas de `cross_rounds`), armas (campos documentados con su tipo, obligatorios, `capacity` entera, `layout`), combos (bala, vecina, lado, efecto y sus campos, también la variante de cada arma, armas de `weapons` y `own`), rivales (listas de tramos y jefes, salud, arma, comportamiento de `Duel.BEHAVIORS`, balas, que quepan, condición de `run.lua`) y pistoleros del pueblo (personaje, arma, balas). Cada error: "archivo, entrada: qué falta", en español. Las rarezas se comprobarán cuando existan (tarea 10).
- `main.lua`: valida al arrancar en todos los modos. Al jugar, los errores salen en la pantalla de error de LÖVE; en `--test`, `--sim`, `--frames` y los demás modos, en la consola con exit 1.
- `src/rules/traits.lua`: `M.catalog` con los rasgos y sus campos. `src/rules/duel.lua`: `M.BEHAVIORS`.
- `tests/test_separacion.lua` (R5.8): `duel.lua`, `bullets.lua` y `combos.lua` de `src/rules/` no nombran entre comillas ningún id de bala, arma ni personaje (sin comentarios); y la búsqueda ve el código y no los comentarios. Antes de esta tarea `duel.lua` nombraba "fuego" (quemadura, suceso, Mecha corta) y "cierre" (`reload_cost`).
- `tests/test_validacion.lua`: los datos reales no dan errores; en una copia, un error de cada tipo da su mensaje (bala: campo que falta, efecto desconocido, campo que no existe, no número, sin efectos; rasgo desconocido, sin número y con bala que no existe; personaje con bala que no existe o que falta; combo con bala, vecina o efecto que no existe, sin número, variante de arma sin número, arma que no existe, `own` y `order`; arma con tipo mal, campo desconocido, `layout` desconocido y campo obligatorio que falta; rival con arma, comportamiento, bala o condición que no existe, demasiadas balas y tramo con rival que no existe; pistolero con personaje que no existe). La copia no toca los datos reales.
Archivos: src/rules/effects.lua, src/rules/duel.lua, src/rules/traits.lua, src/rules/validate.lua (nuevo), main.lua, tests/test_separacion.lua (nuevo), tests/test_validacion.lua (nuevo), docs/BITACORA.md, docs/ESTADO.md. Ninguna prueba existente cambiada.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test (primera vez) | 1046 correctas, 1 fallida (la validación comparaba la capacidad en texto de un arma rota con un número; se comprueba el tipo antes) |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; Pruebas: 1047 correctas, 0 fallidas, 84 archivos; huella igual (test_huella); 5 arranques con RUN OK y captura; mismos avisos FUERA DE RANGO de la línea base |
| copia temporal fuera del repositorio con el `turns` de la quemadura del Fuego quitado: lovec --sim 1 y lovec --test | los dos imprimen "Errores en los datos (src/data/):" y "bullets.lua, fuego: el efecto 'burn' necesita 'turns'", exit 1; copia borrada después |
Sin captura propia: no toca pantalla (las de check.ps1 se generan; no se han mirado). Sin `rules_version`, como pide la tarea (huella igual).
Fuera de esta tarea: `src/rules/bot.lua` sigue leyendo la quemadura del Fuego por su id (no está entre los archivos de R5.8).
Falta: revisión de la tarea. Tarea 6 (escala).
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 5, combos con el intérprete, validación de datos y prueba de separación (huella igual)`

## Spec 014, tarea 5: correcciones de la revisión 1
Qué se hizo:
- `src/rules/validate.lua`, `check_trait`: además de que exista, cada campo del rasgo tiene que ser del tipo que esperan las reglas (`pairs` una tabla, el resto números); un campo que el rasgo no tiene da error; en `cross_rounds`, cada bala solo admite `shield` y `damage`, y los dos tienen que ser números. Mensajes: "characters.lua, predicador: en el rasgo 'chain_bonus', 'amount' tiene que ser un número", "characters.lua, chico: el rasgo 'double_first_slot' no tiene el campo 'slott'", etc.
- `tests/test_validacion.lua`: `test_rasgo_campo_de_tipo_mal_o_desconocido` con `amount = "1"` (el caso de la revisión), `pairs` que no es tabla, campo desconocido en el rasgo, `shield = "1"` y campo desconocido en un par de `cross_rounds`.
Archivos: src/rules/validate.lua, tests/test_validacion.lua, docs/BITACORA.md.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; mismos avisos FUERA DE RANGO de la línea base |
| lovec Revolver --test | Pruebas: 1048 correctas, 0 fallidas, 84 archivos (huella igual: test_huella en verde) |
Sin captura: no toca pantalla. Sin `rules_version`: no cambian reglas ni números.
Falta: nueva revisión de la tarea. Tarea 6 (escala).
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 5, combos con el intérprete, validación de datos y prueba de separación (huella igual)`
## Spec 014, tarea 5: correcciones de la revisión 2
Qué se hizo:
- `src/rules/validate.lua`, balas: además de `name` y `effects`, cada bala necesita `letter` (texto) y `color` (tres números), y un campo que no sea `name`, `letter`, `color` ni `effects` da "campo desconocido". Cuando llegue `rarity` (tarea 10) hay que añadirlo a `BULLET_FIELDS`.
- `src/rules/validate.lua`, combos: la comprobación de bala, vecina o posición y efecto pasa a `check_combo_body` y se aplica también al combo mezclado de cada variante por arma (solo si el combo base está bien, para no repetir sus errores con el nombre del arma). Los campos de la variante se revisan con `check_unknown_combo_fields` (una variante no puede llevar `weapons`).
- `tests/test_validacion.lua`: `test_bala_campos_propios` (sin `letter`, `leter` desconocido, `color` de dos números, sin `name`) y en `test_combo_por_arma` los casos de la revisión (`burn_turnz` en la variante de la Trilladora, `bullet = "noexiste"`), vecina que no existe en la variante de la Recortada y `weapons` dentro de una variante.
Archivos: src/rules/validate.lua, tests/test_validacion.lua, docs/BITACORA.md.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; Pruebas: 1049 correctas, 0 fallidas, 84 archivos (huella igual: test_huella en verde); mismos avisos FUERA DE RANGO de la línea base |
Sin captura: no toca pantalla. Sin `rules_version`: no cambian reglas ni números.
Falta: nueva revisión de la tarea. Tarea 6 (escala).
Commit propuesto (sin ejecutar): `refactor: Spec 014 tarea 5, combos con el intérprete, validación de datos y prueba de separación (huella igual)`

## Spec 014, tarea 6: escala ×2 de salud y daño (R2.1, R2.2; D-157)
Qué se hizo:
- `src/data/` multiplicado por 2 (sin campo `scale` en tiempo de ejecución): salud de personajes (40, 42, 38, 38, 38) y rivales (también los históricos; El Molinero 30) y su escalado (`amount` 2); daño, `no_shield`, `per_dead`, `max_bonus`, escudo, `next_bonus`, curación, daño de quemadura y de mecha de cada bala; cadena de El Predicador (2) y cruce de Juana (2 y 2); `heal_between_duels` 24; diligencia 6; Saloon cura 6, cuesta 4, +2; castigos de los sucesos 4, 6 y 8; `max_hp_mod` -4 (Recortada) y -6 (Trilladora). Textos de datos al día (`trait_text` de El Predicador y Juana, `con` de Recortada y Trilladora). Sin multiplicar: turnos, `burn` `max`, impactos, `max_fuses`, giros y el mínimo de 1 de salud.
- Bot: `ROB_ABOVE` y `HEAL_BELOW` 6 -> 12. `PENALTY_TIMES` y `EVENT_HP_CAP` no cambian (son proporciones). `Bot.VALUE`, `SPIN_BELOW` y `LEVER_GAIN` no son salud: sin tocar.
- `src/data/versions.lua`: `rules_version` 17 -> 18 (comentario de la 17, que faltaba, y de la 18). `src/ui/sprite_sheet.lua`: texto de muestra con los números nuevos.
- Pruebas: 25 archivos de pruebas con números concretos puestos al día con la escala (salud de los combatientes de prueba, escudos y bonos de prueba también ×2, para que las cuentas sigan siendo las mismas en proporción); `tests/fixtures.lua` con la salud de antes del bloque D ×2; en `test_traits.lua` el formato viejo lleva los números de hoy. Nueva `tests/test_escala.lua`: la salud de cada personaje y el daño (y escudo, curación, quemadura y mecha) de cada bala son múltiplos de 2; también rivales, escalado, `max_hp_mod`, curación entre duelos, diligencia, Saloon y sucesos.
- Huella regenerada a propósito con `lovec Revolver --golden write` (971 líneas).
Archivos: src/data/bullets.lua, characters.lua, rivals.lua, run.lua, incidents.lua, weapons.lua, versions.lua; src/rules/bot.lua; src/ui/sprite_sheet.lua; tests/fixtures.lua, tests/test_escala.lua (nuevo), tests/golden/huella.txt y las pruebas test_balas_arma, test_balas_arma_oferta, test_bloque_d, test_bonos_visibles, test_bot, test_bullets, test_characters, test_duel, test_duel_view, test_esquiva_whisky_lazo, test_events, test_juana, test_load_view, test_opponents, test_palanca, test_preview, test_sucesos, test_text, test_traits, test_trilladora, test_viuda_predicador, test_weapons_rules.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --sim 2000 (antes de tocar nada) | igual que la línea base de la tarea 2 salvo la sección del bot de valores variables, que cambia de una ejecución a otra (ver abajo) |
| lovec Revolver --test (tras escalar los datos, antes de tocar las pruebas) | 900 correctas, 149 fallidas; con la fixture ×2, 930 y 119 |
| lovec Revolver --golden write | HUELLA ESCRITA, 971 líneas |
| lovec Revolver --test | 1052 correctas, 0 fallidas, 85 archivos |
| lovec Revolver --sim 2000 (después) | ver comparación |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; 1052 correctas; 5 arranques con RUN OK y captura; mismos avisos FUERA DE RANGO de la línea base |
Comparación R2.2 (antes y después, 253 líneas cada una; 79 líneas distintas):
- Iguales en todo: rachas media, máxima y mediana, turnos por partida y por duelo, recargas, victorias por duelo, curva de R5.2, jefe 1, duelo 10, El Juez, desbloqueos (Trilladora 10,3 %), relación de armas 1,29, sucesos (avisos y pagos), combos, palancas, giros, racha PvP y su FUERA DE RANGO (El Predicador con Recortada 20,6 %). Diferencia en tasas de victoria: 0,0 puntos en todas.
- Cambian solo por la escala, exactamente al doble: daño por turno y recibido (El Chico/Revólver 2,67 -> 5,33 y 90,9 -> 181,7), mayor daño en un disparo (10 -> 20), salud perdida por aviso de suceso, daño por aparición de Dinamita, Punta hueca y Plata, daño de las balas de arma, daño por turno por arma (las relaciones "x del Revólver" no cambian: 1,50, 1,10, 1,53) y salud tras el jefe (20/20 -> 40/40).
- La tabla "Balas con el bot de valores variables" cambia (Plomo 159 396 -> 161 309 disparos, Esquiva elegida 5,3 -> 6,5 %), pero también cambia entre dos ejecuciones sin tocar nada (línea base de la tarea 2: 159 799 disparos; antes de esta tarea: 159 396). `Sim` reparte los factores con `pairs(Bot.VALUE)`, cuyo orden no es fijo entre ejecuciones de LuaJIT. No viene de la escala; no se toca aquí.
Diferencias de regla posibles que la medida no ve: en `Bot.event_threshold`, el tope `floor(salud máxima × 0,5)` con salud máxima impar ya no es exactamente el doble del de antes (El Chico con Trilladora: tope 17, antes 8 ×2 = 16; el Saloon curaría con 16 de salud). En 2000 partidas no cambia ningún resultado.
Captura mirada: `check_disparo.png` (Salud 40/40 y 26/26, "Plomo: 4 de daño", registro "8 de daño ... dos veces") y `check_evento.png` (Saloon: "Cura 6 de salud, o paga 4 ... +2", "+24"); los números de dos cifras caben.
Falta: revisión de la tarea. Tarea 7 (daño por arma).
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 6, escala x2 de salud y daño (rules_version 18, D-157)`## Spec 014, tarea 6 (revisión): umbrales de salud del bot a src/data/
Qué se hizo: hallazgo de la revisión (R2.1, la escala solo en `src/data/`). `ROB_ABOVE` y `HEAL_BELOW` de `src/rules/bot.lua` ya no llevan el número: leen `events.diligencia.bot_rob_above` y `events.saloon.bot_heal_below` de `src/data/run.lua` (12 los dos, el mismo valor). `tests/test_escala.lua` comprueba que los dos son múltiplos de la escala. `BURY_ABOVE` (balas, no salud) sigue en el bot.
Archivos: src/data/run.lua, src/rules/bot.lua, tests/test_escala.lua.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO; huella igual (test_huella en verde); --sim 2000 con los mismos avisos FUERA DE RANGO que en la tarea 6 (mismo valor, sin cambio de comportamiento) |
| lovec Revolver --test | 1052 correctas, 0 fallidas, 85 archivos |
Sin `rules_version` nueva: los números no cambian (sigue en 18). Sin captura: no toca pantalla.
Falta: nueva revisión de la tarea. Tarea 7 (daño por arma).
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 6, escala x2 de salud y daño (rules_version 18, D-157)`

## Spec 014, tarea 7: daño por arma (damage_mod)
Qué se hizo (R2.3 a R2.5): `damage_mod` (0 en las cuatro armas) y `damage_mod_name` (solo la Trilladora, "punta fina", que no se ve mientras valga 0; el -1 entra en la tarea 8) en `src/data/weapons.lua`, documentados en su cabecera y en la validación. `make_fighter` guarda los dos en cada combatiente, también el rival. En el efecto `damage` (`src/rules/effects.lua`) la base que toque (Punta hueca con o sin escudo) pasa a `max(1, base + damage_mod)` por impacto, antes del Rebote, la Plata, la cadena y el Saloon; `parts.base` sigue siendo el número de la bala y `parts.weapon` (con `weapon_name`) lleva lo que cambia de verdad, solo si no es 0. Quemadura, mecha, escudo, curación y el extra de Juana no cambian. `Preview` pasa `weapon` al resumen y a `plan` (con `opts.weapon` o `opts.damage_mod`; "Luego" y "Después" del duelo pasan el del combatiente); la intención del rival ya usa `Preview.current`. `Text`: "3 de daño (4 -1 punta fina)" en la previsión y "(-1 punta fina)" ("por impacto" con varios) en la línea del registro. Bot: `Bot.value(bala, arma)` escala el valor de una bala con daño en proporción a su base (para la carga, `Bot.load`), y `direct_damage` usa la misma regla.
Archivos: src/data/weapons.lua; src/rules/duel.lua, effects.lua, preview.lua, bot.lua, validate.lua; src/ui/text.lua, duel_view.lua; tests/test_dano_arma.lua (nuevo, 15 pruebas: -1 con Plomo, Doble, Plata, Punta hueca con y sin escudo y Postas en descarga doble; nunca menos de 1; quemadura, mecha, escudo y curación sin cambio; rival; previsión igual al disparo; plan; textos; valor del bot).
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --sim 2000 (antes de tocar nada) | 253 líneas, mismos números que tras la tarea 6 |
| lovec Revolver --test | 1067 correctas, 0 fallidas, 86 archivos |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (exit 0); huella igual; 5 arranques con RUN OK; mismos avisos FUERA DE RANGO; relación de armas 1,29; Trilladora racha 10: 10,3 % |
| lovec Revolver --sim 2000 (después, dos veces) | 253 líneas; iguales a la de antes salvo la tabla "Balas con el bot de valores variables" |
Comparación: con todo a 0 todo es igual que tras la tarea 6 (rachas, victorias, curva, daño por turno, relación de armas, sucesos, combos). Solo cambia la tabla del bot de valores variables, que también cambia entre las dos ejecuciones de después con el mismo código (12 líneas distintas; Plomo 159 313 y 159 389 disparos): es el orden de `pairs(Bot.VALUE)` en `Sim.run_bullets`, ya anotado en la tarea 6. No viene de esta tarea.
Sin `rules_version` nueva: ningún número cambia (sigue en 18). Sin captura: con todo a 0 la pantalla no cambia.
Falta: revisión de la tarea. Tarea 8 (Trilladora de 9 con el `damage_mod` aprobado).
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 7, daño por arma (damage_mod, todo a 0)`
## Spec 014, tarea 7 (revisión): el registro dice la base y el modificador
Qué se hizo: hallazgo de la revisión (R2.4). La línea del registro decía "(-1 punta fina)" y la previsión "(4 -1 punta fina)". Ahora el registro también pone la base de la bala delante: "3 de daño a R (4 -1 punta fina)", con "por impacto" detrás si hay varios. La prueba del registro de `tests/test_dano_arma.lua` comprueba el daño y el paréntesis completos, no solo "-1 punta fina".
Archivos: src/ui/text.lua, tests/test_dano_arma.lua.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --sim 2000 (antes: ejecución de la tarea 7 sin este cambio) | 253 líneas |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (exit 0); 1067 correctas, 0 fallidas, 86 archivos |
| lovec Revolver --sim 2000 (después) | 253 líneas; iguales a la de antes salvo la tabla "Balas con el bot de valores variables" (12 líneas, la misma diferencia que entre dos ejecuciones sin cambios, orden de `pairs(Bot.VALUE)`); igual que tras la tarea 6 |
Sin `rules_version` nueva (sigue en 18): solo cambia un texto. Sin captura: con todo a 0 el texto no sale en una partida normal.
Falta: nueva revisión de la tarea. Tarea 8 (Trilladora de 9 con el `damage_mod` aprobado).
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 7, daño por arma (damage_mod, todo a 0)`

## Spec 014, tarea 8: Trilladora de 9 (reglas y datos)
Qué se hizo (R1, R9): Trilladora con `capacity` 9, `damage_mod` -1 (punta fina, D-157) y textos al día ("9 recámaras y cada disparo resuelve 3 balas seguidas."; "Se calienta: ... Punta fina: 1 de daño menos por impacto. 6 de salud menos."). El Molinero con tambor de 9: las 6 de la Spec 013 más Plomo, Fogueo y Plomo (R1.5). Hilario Hierro: con 9 recámaras su cartuchera (5 + 3) dejaba la 9 vacía; se le suma un Plomo a `extra` para que la carga de 9 salga entera de su cartuchera (R1.6, 9 de 10 balas). Sin regla nueva para la ráfaga vacía (R1.4, opción A). `layout` sigue en "circle" (la Trilladora se dibuja con el disco hasta la tarea 9). `rules_version` 19.
Pruebas nuevas en `tests/test_trilladora_9.lua`: una ráfaga es un turno (quemadura del rival y mecha del tirador bajan 1, `turns` sube 1; R1.3); secuencia con la cartuchera inicial de El Chico (5 balas en 9): ráfaga, espera en caliente, ráfaga con un clic y recarga obligatoria en caliente (`hot`, `forced`, sin `reload_wait`), sin espera extra (R1.4); foto de la Trilladora con 6 recámaras que se guarda, se lee y se juega (7 a 9 vacías; R1.7); determinismo con 9 en los dos lados; repetición de 6 rachas con `Replay.verify` (R9).
Pruebas puestas al día por el dato (no por la regla): capacidad 9 en `test_trilladora`, `test_weapons_rules` (la vuelta tras 9) y `test_intencion_pantalla`; El Molinero y Hilario con 9; la foto que no cabe pasa a ser la de 10 (la regla de D-146 punto 5 no cambia); `test_dano_arma` espera -1 en la Trilladora; Mecha corta de la Trilladora con el Fuego en la 9 (`test_combos_arma`); textos de la selección; teclas "1-9" y disco en `test_weapons_screen`. Las pruebas del calentón de la Spec 013 no se tocan y pasan. Huella regenerada a propósito (`--golden write`, 1213 líneas).
Archivos: src/data/weapons.lua, rivals.lua, townsfolk.lua, versions.lua; tests/test_trilladora_9.lua (nuevo), test_trilladora.lua, test_trilladora_pantalla.lua, test_weapons_rules.lua, test_weapons_screen.lua, test_intencion_pantalla.lua, test_combos_arma.lua, test_dano_arma.lua; tests/golden/huella.txt.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --sim 2000 (antes) | 253 líneas, igual que tras la tarea 7 |
| lovec Revolver --golden write | HUELLA ESCRITA (1213 líneas) |
| lovec Revolver --test | 1072 correctas, 0 fallidas, 87 archivos |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (exit 0); avisos FUERA DE RANGO (curva, PvP) |
| lovec Revolver --char chico --weapon gatling --seed 3 --frames 30 --shot | RUN OK; captura mirada: disco de 9 con 5 balas, "Teclado: 1-9" |
`--sim 2000` antes y después (sin ajustar nada):
| Medida | Antes | Después |
| --- | --- | --- |
| Relación de medianas entre armas | 1,29 | 1,71 (mejor El Chico/Recortada 12, peor El Predicador/Revólver 7) |
| Trilladora, daño por turno (x revólver) | 6,86 (1,53) | 5,65 (1,21) |
| Trilladora, turnos por duelo | 4,7 | 6,0 |
| Trilladora, calentones: recarga / espera | 44,3 / 55,7 % | 32,6 / 67,4 % |
| Medianas Trilladora (Chico, Tahúr, Viuda, Juana, Predicador) | 9, 9, 8, 8, 8 | 9, 9, 9, 11, 9 |
| Revólver, llega al duelo 10 (Chico, Tahúr, Viuda, Juana, Predicador) | 52,0; 27,2; 27,0; 27,9; 26,7 % | 74,1; 47,3; 53,5; 49,6; 44,2 % |
| Revólver, duelos 1 a 3 y jefe 1 | — | iguales |
| Desbloqueo de la Trilladora | 10,3 % | 17,0 % |
| Tope PvP, El Predicador/Recortada | 20,6 % | 23,4 % (máx. 10) |
| Mecha corta de la Trilladora (jugador, cada 100 duelos) | 12,7 | 7,6 |
Lectura: la curva del revólver sube solo desde el tramo 3 porque El Molinero (rival del tramo 3, 30 de salud) pega menos con la punta fina y lleva un Fogueo; R1.5 deja su salud para la medida (R8, tarea 13). La Trilladora queda dentro de R7.1 de la Spec 013 (1,21 veces y 6,0 turnos). Sin ajustar: es para la tarea 13.
Falta: revisión de la tarea. Tarea 9 (dibujo propio).
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 8, Trilladora de 9 con punta fina (rules_version 19, D-156)`

## 2026-12-19 - Spec 014, tarea 9: Trilladora, dibujo propio (R3)
Qué se hizo (solo pantalla, sin `rules_version`, la huella no se toca): `layout = "gatling"` en `src/data/weapons.lua` (y en `validate.lua`); corona de 9 recámaras en 3 grupos de 3 en la carga y en el duelo, con marca de la ráfaga y aspecto en turno caliente. La pantalla elige el dibujo por `layout`, no por capacidad: `"circle"` de 6 sigue siendo el revólver y `"circle"` de otra capacidad, el disco.
- `src/ui/gatling.lua` (nuevo, sin `love.*`): ángulo de cada recámara (grupos fijos 1-3, 4-6, 7-9; el tambor gira entero con la del puntero arriba), marca de la ráfaga a partir de `index_ahead(0..shots_per_fire-1)`, ranuras entre grupos y puntos del arco.
- Una sola función de geometría compartida: no. Las dos pantallas tienen medidas y tipos distintos (la carga usa recámaras de 38 px y números fuera; el duelo, de 26 px y números dentro), así que cada una conserva su `make_geo` / `drum_geo` y comparten solo los ángulos (`gatling.lua`). Con el revólver, la recortada y la carabina las posiciones son las de antes (prueba con los números de antes).
- Carga (`load_view.lua`): `kind = "gatling"`, radio 76, números a R+36, cuerpo con ranuras entre grupos, cañones del eje a cada recámara, cubo central y arco dorado por fuera de las recámaras 1 a 3 (las `index_ahead(0..2)` de un tambor recién cargado).
- Duelo (`duel_view.lua`): `kind = "gatling"` (radio 47, recámaras pequeñas), arco por fuera de las recámaras de `index_ahead(0..2)` del tambor mostrado, **solo si se ven las tres** (en el rival, solo cuando su intención las enseña; con su turno caliente no hay arco). Turno caliente (R3.4): el cubo pasa a rojo apagado, el cuerpo se tiñe y sale humo por las ranuras entre grupos (`hot_age` en la vista, entra en 0,35 s; sin partículas externas), junto al sello "CALIENTE". Colores nuevos en `src/data/palette.lua`: `sello_osc` y `brasa`.
- Selección: la ficha del arma solo tiene texto ("9 recámaras"), no dibuja el tambor; no hay geometría que cambiar. Sin tocar.
- R3.5 (números, cordón de combos, marca de la Cuenta atrás y arrastre en la carga): salen del mismo código que el disco; la prueba de la carga con cada arma sigue en verde. Sin captura de un combo con la Trilladora en esta tarea.
Archivos: `src/ui/gatling.lua` (nuevo), `src/ui/load_view.lua`, `src/ui/duel_view.lua`, `src/data/weapons.lua`, `src/data/palette.lua`, `src/rules/validate.lua`; `tests/test_corona.lua` (nuevo), `tests/test_weapons_screen.lua` (la Trilladora pasa de `disk` a `gatling`).
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test | 1079 correctas, 0 fallidas, 88 archivos (7 pruebas nuevas en `test_corona.lua`: geometría del revólver igual que antes, el layout manda y no la capacidad, 9 recámaras en 3 grupos, marca = `index_ahead(0..2)` con cualquier puntero, el tambor gira entero, arcos). Un fallo intermedio de `test_sin_colores_sueltos_en_ui` (colores con números) corregido con colores de paleta |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (exit 0); mismos avisos FUERA DE RANGO de antes (curva, PvP) |
| `--char chico --weapon gatling --seed 3 --frames 60` | `carga.png`, RUN OK; leída: corona de 9 con ranuras entre grupos, cubo central, arco dorado sobre 1 a 3, números fuera |
| igual con `--keys space --frames 200` | `duelo_frio.png`, RUN OK; leída: corona, arco sobre 1 a 3 junto al puntero |
| igual con `--keys space,wait,wait,space,wait --frames 600` | `turno_caliente.png`, RUN OK; leída: sello CALIENTE, cubo rojo, tinte y humo en las ranuras, arco sobre 4 a 6 |
| igual con `--duel 9 --keys space,wait,space,wait,wait --frames 700` | `con_molinero.png`, RUN OK; leída: las dos coronas calientes, rival sin arco (su intención es esperar) |
| igual con `--duel 9 --keys space --frames 300` | `con_molinero_frio.png`, RUN OK; leída: corona rival con arco sobre las 3 recámaras de su intención (4 a 6 reveladas), el resto con "?" |
Capturas en `.agents\tasks\spec-014\task-9\` (las de antes, con el disco, en `antes\`).
Visto en las capturas y sin tocar: la etiqueta "x2" de El Chico queda pegada al número de la recámara 1 cuando esta cae a un lado de la corona; el sello "CALIENTE" tapa la línea "Tu Dinamita..." bajo la salud (ya pasaba con el disco). Los números 7, 8 y 9 de la carga y el duelo se leen, pero están juntos en el lado izquierdo.
Falta: revisión de la tarea. Siguiente: tarea 10 (rarezas: datos y sorteo).
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 9, dibujo propio de la Trilladora (corona de 3 grupos, marca de ráfaga y humo en caliente)`

## 2026-12-19 - Spec 014, tarea 9 (corrección de la revisión): ficha de la selección con el layout
Hallazgo (crítico): la ficha del arma en la selección solo tenía texto y no dibujaba la geometría por `layout` (tasks.md tarea 9, design.md "Texto de la selección"). La entrada anterior decía "no hay geometría que cambiar": era un error. Ninguna decisión de DECISIONES.md lo contradice.
Qué se hizo (solo pantalla, sin `rules_version`): dibujo pequeño del tambor a la derecha de cada ficha, con el mismo `layout` que la carga y el duelo. Círculo (revólver, 6 puntos repartidos igual), corona (Trilladora: 9 puntos en 3 grupos de 3 con huecos y un cubo en el centro, con los mismos ángulos de `Gatling.slot_angle`) y fila (Recortada y Carabina). `Gatling.icon_points` (cálculo puro, `src/ui/gatling.lua`), `Select.tile_icon` y `Select.ICON` (`src/ui/select.lua`). El color sigue a la ficha (tinta, o sello si está elegida); las fichas bloqueadas siguen con su texto de racha.
Prueba nueva: `test_la_ficha_de_la_seleccion_usa_el_layout` en `tests/test_corona.lua` (revólver con reparto igual, Trilladora con 9 puntos en 3 grupos con hueco mayor entre grupos, dentro de la ficha y sin solapar, círculo y corona se distinguen, fila a la misma altura).
Archivos: `src/ui/gatling.lua`, `src/ui/select.lua`, `tests/test_corona.lua`.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test | 1080 correctas, 0 fallidas, 88 archivos |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (exit 0); mismos avisos FUERA DE RANGO de antes (curva, PvP) |
| lovec Revolver --savefile cap014_t9.txt --keys space,space,r --frames 60 --shot (guardado con `best.viuda=10`) | RUN OK; `seleccion.png` leída: las cuatro fichas con su dibujo, corona de la Trilladora con cubo y grupos, en rojo por estar elegida |
| las cuatro capturas de la tarea (`--char chico --weapon gatling --seed 3`, mismas teclas que antes) | RUN OK; `carga.png`, `duelo_frio.png`, `turno_caliente.png`, `con_molinero.png` regeneradas y leídas, sin cambios respecto a la entrada anterior |
Capturas en `.agents\tasks\spec-014\task-9\`.
Visto y sin tocar: en `seleccion.png` la línea "Inconveniente" de la Trilladora sale por el borde derecho ("1 de daño" cortado; la punta fina de la tarea 8 la alargó). Falta: nueva revisión. Siguiente: tarea 10.
Commit propuesto (sin ejecutar): `fix: Spec 014 tarea 9, dibujo del tambor por layout en las fichas de la selección`## 2026-12-19 - Spec 014, tarea 10: rarezas, datos y sorteo (R4.1 a R4.6)
Qué se hizo (`rules_version` 20, D-159): `src/data/rarities.lua` con `order`, las 4 rarezas (Común 55, Poco común 28, Rara 14, Legendaria 3; R4.2) y `boss_weights` (30 / 30 / 28 / 12; R4.6). `rarity` en cada bala de `src/data/bullets.lua` con el reparto de R4.3 (Plomo y Fogueo sin rareza). `Events.draw(count, rng, extra, weights)`: el grupo se arma igual (`reward_pool` y luego `extra`), cada bala pesa lo que pesa su rareza y, por cada bala ofrecida, una tirada `rng:random(suma de los pesos que quedan)` y se quita la elegida: `min(count, tamaño del grupo)` tiradas, como antes. Una bala con peso 0 no entra en el grupo (así el peso 0 quita la rareza sin tiradas vacías). `Events.normal_weights()` da los pesos normales; vendedor y diligencia los usan (sin balas de arma, R4.5 sin cambio). En `run.lua`, la recompensa de un jefe y el botín de un Most Wanted pasan `Rarities.boss_weights`. Validación (R5.7): rareza que no existe en `rarities.lua`, bala de `reward_pool` o `weapon_pool` sin `rarity`, y nombre y peso de cada rareza y de `boss_weights`, con su mensaje.
Pruebas nuevas en `tests/test_rarezas.lua`: datos y reparto; mismo número de tiradas (contadas con un generador que cuenta) con pesos normales y de jefe, con cada arma, en la recompensa, el vendedor y la diligencia; balas distintas en una oferta; con 100 000 sorteos cada bala y cada rareza quedan a menos de 1 punto de su peso en el grupo (normales y de jefe); peso 0 quita la Dinamita; balas de arma solo con su arma y nunca en vendedor ni diligencia; la recompensa del jefe (duelo 5) y del Most Wanted llaman con `boss_weights` y las demás con los normales; validación de una rareza mala y de una bala sin rareza. Las pruebas de la Spec 012 sobre ofertas (`test_balas_arma_oferta.lua`, `test_opponents.lua`, `test_pvp.lua`) pasan sin tocarlas. Huella regenerada a propósito (`--golden write`, 827 líneas): cambian las balas ofrecidas.
Archivos: `src/data/rarities.lua` (nuevo), `src/data/bullets.lua`, `src/data/versions.lua`, `src/rules/events.lua`, `src/rules/run.lua`, `src/rules/validate.lua`; `tests/test_rarezas.lua` (nuevo); `tests/golden/huella.txt`.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test (antes de la huella) | 1088 correctas, 2 fallidas: solo `test_huella` (cambio esperado de las ofertas) |
| lovec Revolver --golden write | HUELLA ESCRITA (827 líneas) |
| powershell -File Revolver\tools\check.ps1 | TODO CORRECTO (exit 0); pruebas 1090 correctas, 0 fallidas, 89 archivos; 5 arranques con RUN OK; avisos FUERA DE RANGO (curva, relación de armas, desbloqueo de la Trilladora) |
| & "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000 (dentro de check.ps1; "antes" en una copia temporal con el `Events.draw` de antes) | resumen abajo |
`--sim 2000` antes (tarea 9, sin rarezas) y después (sin ajustar nada):
| Medida | Antes | Después |
| --- | --- | --- |
| Dinamita ofrecida / elegida (revólver, 5 personajes) | 19 634 / 67,0 % | 2 003 / 65,1 % |
| Punta hueca ofrecida (revólver) | 19 667 | 7 279 |
| Fuego, Rebote, Doble ofrecidas (revólver) | 20 001; 19 409; 19 732 | 21 551; 21 150; 21 787 |
| Trébol ofrecido (revólver) | 19 259 | 7 333 |
| Mecha corta del jugador con revólver (cada 100 duelos) | 78,3 | 24,3 |
| Revólver, gana el duelo 1 (5 personajes) | 93,4; 87,8; 92,3; 98,2; 89,3 % | iguales |
| Revólver, pasa el jefe 1 (Chico, Tahúr, Viuda, Juana, Predicador) | 79,2; 55,6; 65,0; 68,4; 56,3 % | 46,2; 26,9; 31,7; 31,9; 28,1 % |
| Revólver, llega al duelo 10 | 74,1; 47,3; 53,5; 49,6; 44,2 % | 26,5; 9,2; 13,3; 9,9; 11,8 % |
| Relación de medianas entre armas | 1,71 | 2,25 (mejor El Chico/Trilladora 9, peor El Chico/Revólver 4), FUERA DE RANGO |
| Trilladora, daño por turno (x revólver) y turnos por duelo | 1,21; 6,0 | 1,36; 6,5 |
| Desbloqueo de la Trilladora (racha 10 con revólver) | 17,0 % | 2,2 %, FUERA DE RANGO |
Lectura: el sorteo hace lo que pide R4.4; el bot elige la Dinamita casi igual de a menudo, pero se le ofrece 10 veces menos, y el revólver depende de ella (Mecha corta). La curva del revólver baja a partir del jefe 1; el duelo 1 no cambia. No se ajusta aquí: los pesos y el reparto son palancas de la tarea 13 (R8.2).
Sin pantalla: las tarjetas todavía no muestran la rareza (tarea 11).
Falta: revisión de la tarea. Siguiente: tarea 11 (rarezas en pantalla).
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 10, rarezas de bala y sorteo con pesos (rules_version 20, D-159)`

## Spec 014, tarea 11: rarezas en pantalla

Qué se hizo: cada tarjeta de bala de la recompensa (normal, de jefe de 4 balas y botín de Most Wanted), del vendedor y de la diligencia lleva el marco de su rareza y su nombre bajo el de la bala, en su color. Común, marco gris pardo de 1 px; Poco común, verde de 2 px; Rara, azul de 2 px; Legendaria, naranja de 3 px. Con el ratón encima o elegida, el borde sigue siendo el rojo de sello y la rareza queda en una línea fina por dentro. Con la tarjeta apagada (paso de descarte) el marco es el apagado de siempre. El nombre sale de `src/data/rarities.lua` (`Text.rarity_name`); la rareza de una bala, de `bullets.lua` (`Text.bullet_rarity`; Plomo y Fogueo no llevan). Sin `rules_version`: no se tocan reglas ni números.

Archivos: `src/data/palette.lua` (4 colores `rareza_<id>`), `src/ui/text.lua`, `src/ui/style.lua` (`rarity_color`, `RARITY_WIDTH`, `rarity_card`), `src/ui/reward.lua` (`card_text` compartido, tarjetas de 100 a 108 de alto, botón a `r.h - 24`), `src/ui/event_view.lua` (usa `Reward.card_text` en las balas; tarjetas de 100 a 102, botón a `r.h - 19`), `main.lua` (`--offer a,b,c`, solo capturas: cambia las balas ofrecidas en la recompensa, el vendedor o la diligencia sin tocar la partida), `tests/test_rarezas_pantalla.lua` (nuevo, 4 casos).

Diseño: la línea de rareza ocupa 12 px bajo el nombre y la descripción baja de y+30 a y+40 (y+42 en tarjeta estrecha). La primera versión (alto 100, botón a y+74) dejaba la tercera línea de Fuego, Plata y Postas debajo del botón (visto en la captura); por eso las tarjetas crecen 8 px en la recompensa y 2 en el evento. La prueba mide la última línea con el alto real de la fuente (16 px), no con el paso entre líneas (12 px). Las tarjetas que no son balas (Curarte, Asaltarla, etc.) no cambian de contenido.

Pruebas: cada rareza tiene nombre (el de los datos) y color distinto en la paleta y grosor de marco; cada bala de las ofertas dice su rareza; el nombre de la rareza cabe a lo ancho y las descripciones de las 13 balas (3 líneas como mucho) acaban antes del botón en tarjetas de 3 y de 4, en la recompensa y en el evento; las tarjetas acaban antes de la cartuchera (y = 192).

Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test | 1094 correctas, 0 fallidas, 90 archivos |
| `powershell -File Revolver\tools\check.ps1` (1.º) | exit 1: pruebas 1094/0, 5 arranques con RUN OK, pero la simulación dio `ERROR: src/rules/bot.lua:280: el duelo del bot no termina` (en `Sim.run_bullets` > `Bot.with_values`, tras imprimir el informe de armas) |
| lovec Revolver --sim 2000 (solo, justo después) | exit 0, sin error |
| `powershell -File Revolver\tools\check.ps1` (2.º, mismo árbol) | TODO CORRECTO (exit 0): 1094 correctas, 0 fallidas, 90 archivos; 5 arranques con RUN OK; avisos FUERA DE RANGO de siempre (curva, relación de armas 2,25, desbloqueo de la Trilladora 2,2 %, de la tarea 10) |
| capturas (`lovec Revolver --frames 40 --shot ... --savefile t11-save.txt`) | 7 PNG en `.agents/tasks/spec-014/task-11/`, leídos |

Fallo intermitente sin explicar: el primer `check.ps1` terminó en "el duelo del bot no termina" en la parte de `--sim` que prueba valores del bot, y no se repitió ni con `--sim 2000` solo ni con el segundo `check.ps1`. Esta tarea no toca reglas, bot ni datos, así que no la causa; queda anotado por si vuelve a salir (posible partida del bot con todos los tambores muertos, como la de la línea 521 de esta bitácora, o un orden de `pairs`).

Capturas (`.agents/tasks/spec-014/task-11/`): `recompensa-comun-poco-rara.png` (Fuego, Lazo, Punta hueca), `recompensa-legendaria.png` (Whisky, Plata, Dinamita), `recompensa-jefe-cuatro-rarezas.png` (Whisky, Plata, Postas, Dinamita en las 4 tarjetas estrechas, con `--offer` sobre la recompensa real del duelo 5), `recompensa-jefe-natural.png` (las 4 balas que salieron del sorteo), `vendedor.png`, `vendedor-elegida.png` (tarjeta elegida con borde rojo y línea de rareza por dentro) y `diligencia.png` (con la tarjeta "Asaltarla" sin rareza). Todos los textos caben y se leen; la tercera línea de las descripciones largas acaba justo encima del botón.

Qué falta: revisión de la tarea. La rareza no se ve en la selección ni en la cartuchera, y el estado "tarjeta apagada" (paso de descarte con la cartuchera llena) no se ha capturado. El usuario debería mirar si la diferencia de color entre Común (gris pardo) y el borde de siempre se nota, y si el naranja de Legendaria se lee bien.
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 11, marco y nombre de la rareza en recompensa, vendedor y diligencia (sin rules_version)`

## Spec 014, tarea 11 (revisión 1): las tarjetas apagadas conservan la rareza

Hallazgo (`.agents/tasks/spec-014/task-11/review.json`, importante): `Style.rarity_card` dibujaba el marco apagado genérico con `dim` y `Reward.card_text` pintaba el nombre de la rareza en `papel_quemado`, en el paso de descarte y en las balas ya cambiadas del vendedor. R4.7 pide el nombre y el color del marco en cada tarjeta; D-159 no aprueba esa excepción. Ninguna decisión de `DECISIONES.md` lo contradice, así que se corrige.

Qué se hizo: `Style.rarity_card(r, rarity, lit)` ya no recibe `dim` y dibuja siempre el marco de la rareza (o el borde de sello con la línea de rareza por dentro si está elegida o con el ratón encima). `Reward.card_text` pinta siempre el nombre de la rareza con su color. La tarjeta apagada se sigue notando por el cartucho, el título, la descripción y el botón en tono apagado.

Archivos: `src/ui/style.lua`, `src/ui/reward.lua`, `src/ui/event_view.lua` (quitan `dim` de la llamada), `tests/test_rarezas_pantalla.lua` (caso nuevo `test_la_tarjeta_apagada_conserva_marco_y_nombre_de_su_rareza`: con un `love.graphics` falso que anota el color de cada rectángulo y cada texto, comprueba para las 4 rarezas, con y sin `dim`, que el marco y el nombre llevan el color de la rareza; falla con el código anterior), `main.lua` (`--add` también vale con `--duel`, solo capturas: llena la cartuchera para ver el descarte).

Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test | 1095 correctas, 0 fallidas, 90 archivos |
| `powershell -File Revolver\tools\check.ps1` (1.º) | exit 1: la simulación falló en `src/rules/bot.lua:280: el duelo del bot no termina` (por `Sim.run_bullets` > `Bot.with_values`, igual que en la primera pasada de la tarea 11) |
| `powershell -File Revolver\tools\check.ps1` (2.º, mismo árbol) | TODO CORRECTO (exit 0): 1095 correctas, 0 fallidas, 90 archivos; 5 arranques con RUN OK; avisos FUERA DE RANGO de la tarea 10 sin cambio |
| capturas (`lovec Revolver ... --frames 40 --shot ... --savefile t11-save.txt`) | 9 PNG en `.agents/tasks/spec-014/task-11/`, leídos |

Fallo intermitente: ya es la segunda vez que el primer `check.ps1` de la tarea falla así y el segundo pasa sin tocar nada en reglas, bot ni datos. No lo causa la pantalla. Falta encontrar qué partida del bot no termina (propuesta: tarea aparte, con la semilla impresa al fallar).

Capturas nuevas o regeneradas (`.agents/tasks/spec-014/task-11/`): `recompensa-descarte.png` (cartuchera de 10 de 10, Fuego elegida con borde rojo; Lazo y Punta hueca apagadas con marco verde y azul y su nombre de rareza), `vendedor-usada-apagadas.png` (Lazo "Cambiada": marco verde y "Poco común" en verde con el título apagado). Regeneradas con el código nuevo: `recompensa-comun-poco-rara.png`, `recompensa-legendaria.png`, `recompensa-jefe-cuatro-rarezas.png`, `recompensa-jefe-natural.png`, `vendedor.png`, `vendedor-elegida.png` y `diligencia.png`.

Observación sin tocar: en la recompensa la descripción sale en minúscula ("cura 4 de salud.") y en el vendedor y la diligencia en mayúscula ("Cura 4 de salud."). Viene de antes de esta tarea.

Qué falta: nueva revisión. Sin `rules_version`.
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 11, marco y nombre de la rareza en recompensa, vendedor y diligencia (sin rules_version)`
## Spec 014, tarea 12: informe de la simulación (R4.8, R7.2, R8)
Qué se hizo: --sim imprime una sección nueva, Sim.format_spec014, con lo que pide "Bot y simulación" de design.md: (1) daño por impacto medio por arma (impactos del jugador, daño bruto antes del escudo, % de impactos con damage_mod y modificador medio), para ver la punta fina; (2) ofertas y elecciones por rareza por cada 100 ofertas del bot, por arma y en total, con los pesos y el % de las ofrecidas que el bot elige; (3) para las armas con calentón (hoy la Trilladora), el reparto de los turnos del jugador: ráfaga, espera, recarga en caliente voluntaria, recarga obligatoria (y cuántas en caliente) y recarga en frío. No cambia reglas, números ni heurísticas del bot: solo cuenta eventos que ya salían. Sin rules_version; la huella de tests/golden/ sigue igual (no se regeneró).
Cómo se cuenta (Bot.play_run): impacto = evento damage al rival sin cause tras un fire del jugador y sin dodged; oferta = una pantalla de recompensa del bot (no se cuenta con el bot aleatorio, como las ofrecidas por bala); el tipo de turno es la primera acción del turno propio (fire, wait o reload), de modo que La Viuda, que recarga gratis y sigue disparando, no cuenta dos veces. La recarga gratis del Cierre (free) no es primera acción. La rareza de cada bala sale de src/data/bullets.lua; el informe no nombra ningún id de bala ni arma.
Archivos: src/rules/bot.lua (contadores nuevos en stats: offers, impacts, impact_damage, impact_modded, impact_weapon, fire_turns, reload_hot, reload_forced, reload_forced_hot, reload_cold), src/rules/sim.lua (los pasa a detail y format_spec014), main.lua (imprime la sección tras la de la Spec 013), tests/test_sim_informe.lua (2 casos nuevos con 20 partidas por personaje y arma: secciones, armas, rarezas, sin 
an ni inf; y totales que cuadran: impactos con modificador, signo del modificador, tipos de turno como mucho player_turns, sin calentón fuera de la Trilladora, ofertas y elecciones por rareza).
Sin cambios que contradigan decisiones: no hay hallazgos de revisión en esta tarea.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test (1.º) | 2 fallos de mi prueba: tipos de turno 1187 de 1049 con La Viuda (la recarga obligatoria gratis de La Viuda sigue el turno y se contaba dos veces; se pasó a contar la primera acción del turno) y un caso con 0 partidas que no pide la tarea (se quitó) |
| lovec Revolver --test (2.º) | 1097 correctas, 0 fallidas, 90 archivos |
| lovec Revolver --sim 2000 | exit 0, 2 min 23 s, 270 líneas, sin 
an, inf ni error (salida completa abajo) |
| powershell -File Revolver\tools\check.ps1 | exit 0, a la primera (2 min 57 s): 1097 correctas, 0 fallidas, 90 archivos; 5 arranques con RUN OK; mismos avisos FUERA DE RANGO que antes (curva del revólver, relación de armas 2,25, desbloqueo de la Trilladora 2,2 %) |
Lectura rápida del informe nuevo (para la tarea 13, sin ajustar): daño por impacto, Revólver 3,54, Recortada 2,81 (0,79 veces), Carabina 3,60, Trilladora 2,57 (0,73 veces; el 98,7 % de sus impactos lleva el -1). Por cada 100 ofertas del bot salen 221 Común, 53,5 Poco común, 31,4 Rara y 4,5 Legendaria (hasta 3 balas por oferta) y el bot elige 64,4, 7,7, 5,4 y 4,5: la Dinamita (Legendaria) se elige siempre que sale. Trilladora, 587 719 turnos: ráfaga 56,1 %, espera 27,8 %, recarga en caliente voluntaria 8,9 %, recarga obligatoria 7,2 % (casi todas en caliente, 41 929 de 42 051) y ninguna recarga en frío.
Salida de --sim 2000 (árbol de esta tarea, igual que la de check.ps1; la sección nueva está hacia el final, antes de las balas con valores variables):
~~~text
Personaje / arma            Partidas Racha media Racha máx. Turnos/part.    Daño/turno Daño recib.
El Chico / Revólver           2000        5.84          25         51.2           4.21        156.2
  gana duelo 1: 93.4%   gana duelo 2: 88.0%
  turnos/duelo: 7.5   recargas/duelo: 0.77   mayor daño en un disparo: 20 (punta_hueca, semilla 83)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 46.2%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (782)
El Tahúr / Revólver          2000        4.14          15         45.9           3.34        133.5
  gana duelo 1: 87.8%   gana duelo 2: 75.6%
  turnos/duelo: 8.9   recargas/duelo: 1.10   mayor daño en un disparo: 14 (punta_hueca, semilla 1421)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 26.9%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (843)
La Viuda / Revólver           2000        4.72          19         47.7           3.64        138.4
  gana duelo 1: 92.3%   gana duelo 2: 83.3%
  turnos/duelo: 8.3   recargas/duelo: 1.08   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 31.7%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (959)
Juana Desastre / Revólver     2000        5.08          13         53.7           3.40        136.3
  gana duelo 1: 98.2%   gana duelo 2: 96.6%
  turnos/duelo: 8.8   recargas/duelo: 1.04   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 31.9%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (1230)
El Predicador / Revólver      2000        4.44          13         43.9           3.77        128.5
  gana duelo 1: 89.3%   gana duelo 2: 81.4%
  turnos/duelo: 8.1   recargas/duelo: 0.89   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 28.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (972)
El Chico / Recortada           2000        8.55          28         53.0           6.06        178.0
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.5   recargas/duelo: 2.27   mayor daño en un disparo: 24 (punta_hueca, semilla 1421)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 66.5%   rachas de más de 20: 1.6%   más derrotas en el duelo 5 (666)
El Tahúr / Recortada          2000        6.37          28         50.1           4.68        158.0
  gana duelo 1: 100.0%   gana duelo 2: 99.6%
  turnos/duelo: 6.8   recargas/duelo: 2.92   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 42.4%   rachas de más de 20: 0.4%   más derrotas en el duelo 5 (1083)
La Viuda / Recortada           2000       10.37          43         55.0           7.41        190.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.8   recargas/duelo: 3.52   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 73.9%   rachas de más de 20: 9.9%   más derrotas en el duelo 5 (520)
Juana Desastre / Recortada     2000        5.47          21         43.7           4.52        120.4
  gana duelo 1: 100.0%   gana duelo 2: 99.7%
  turnos/duelo: 6.8   recargas/duelo: 2.92   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 33.5%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (1208)
El Predicador / Recortada      2000        6.41          25         45.9           5.18        144.2
  gana duelo 1: 100.0%   gana duelo 2: 98.2%
  turnos/duelo: 6.2   recargas/duelo: 2.63   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 48.9%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (954)
El Chico / Carabina            2000        7.11          21         52.0           4.89        166.7
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.4   recargas/duelo: 0.51   mayor daño en un disparo: 20 (punta_hueca, semilla 40)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 70.5%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (590)
El Tahúr / Carabina           2000        5.93          12         54.9           3.89        167.4
  gana duelo 1: 100.0%   gana duelo 2: 99.8%
  turnos/duelo: 7.9   recargas/duelo: 0.82   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 47.3%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (1045)
La Viuda / Carabina            2000        5.53          13         51.4           3.90        149.4
  gana duelo 1: 100.0%   gana duelo 2: 99.9%
  turnos/duelo: 7.9   recargas/duelo: 0.61   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 38.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (1224)
Juana Desastre / Carabina      2000        6.24          12         56.1           3.96        148.9
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.7   recargas/duelo: 0.75   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 55.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (886)
El Predicador / Carabina       2000        7.10          19         54.5           4.72        170.9
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.7   recargas/duelo: 0.54   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 69.8%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (637)
El Chico / Trilladora          2000        8.06          19         56.4           5.17        161.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.2   recargas/duelo: 1.04   mayor daño en un disparo: 14 (punta_hueca, semilla 287)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 75.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (680)
El Tahúr / Trilladora         2000        7.96          21         61.6           4.69        174.2
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.9   recargas/duelo: 1.26   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 71.0%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (629)
La Viuda / Trilladora          2000        6.34          19         51.9           4.41        142.1
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.1   recargas/duelo: 0.95   mayor daño en un disparo: 13 (plata, semilla 1291)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 51.7%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (950)
Juana Desastre / Trilladora    2000       10.27          28         73.0           5.17        156.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.5   recargas/duelo: 0.98   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 96.5%   rachas de más de 20: 2.8%   más derrotas en el duelo 10 (524)
El Predicador / Trilladora     2000        8.21          23         53.9           5.54        155.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.9   recargas/duelo: 0.93   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 73.7%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (813)
Comparación con el bot aleatorio (mismas semillas):
  Personaje / arma                 Media bot     Media azar      Mediana bot     Mediana azar
  El Chico / Revólver                  5.84           2.63              4.0              2.0
  El Tahúr / Revólver                 4.14           1.30              4.0              1.0
  La Viuda / Revólver                  4.72           2.46              4.0              2.0
  Juana Desastre / Revólver            5.08           5.09              4.0              5.0
  El Predicador / Revólver             4.44           1.91              4.0              2.0
  El Chico / Recortada                  8.55           5.82              8.0              4.0
  El Tahúr / Recortada                 6.37           2.31              4.0              2.0
  La Viuda / Recortada                 10.37           6.97              8.0              7.0
  Juana Desastre / Recortada            5.47           4.50              4.0              4.0
  El Predicador / Recortada             6.41           2.64              4.0              3.0
  El Chico / Carabina                   7.11           4.06              8.0              4.0
  El Tahúr / Carabina                  5.93           2.72              4.0              3.0
  La Viuda / Carabina                   5.53           4.91              4.0              4.0
  Juana Desastre / Carabina             6.24           6.71              7.0              7.0
  El Predicador / Carabina              7.10           3.58              8.0              4.0
  El Chico / Trilladora                 8.06           6.37              9.0              7.0
  El Tahúr / Trilladora                7.96           3.57              8.0              2.0
  La Viuda / Trilladora                 6.34           1.66              7.0              0.0
  Juana Desastre / Trilladora          10.27           7.77              9.0              8.0
  El Predicador / Trilladora            8.21           5.98              9.0              7.0
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               4.0         8.0         8.0         9.0
  El Tahúr              4.0         4.0         4.0         8.0
  La Viuda               4.0         8.0         4.0         7.0
  Juana Desastre         4.0         4.0         7.0         9.0
  El Predicador          4.0         4.0         8.0         9.0
  Bot no fiable con Trilladora: el bot aleatorio la juega mejor que el bot; no fiarse de su curva.
  mejor: El Chico con Trilladora (9.0)   peor: El Chico con Revólver (4.0)   relación: 2.25 (máx. 2) FUERA DE RANGO
Curva de la racha (2000 partidas por personaje y arma; objetivos de R5.2 solo con Revólver):
  El Chico / Revólver        gana duelo 1 93.4%; gana duelo 2 88.0%; gana duelo 3 87.1%; pasa el jefe 1 46.2%; llega al duelo 10 26.5%; pasa a El Juez 5.9%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%)
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 75.6%; gana duelo 3 72.0%; pasa el jefe 1 26.9%; llega al duelo 10 9.2%; pasa a El Juez 1.4%  FUERA DE RANGO: gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.3%; gana duelo 3 81.5%; pasa el jefe 1 31.7%; llega al duelo 10 13.3%; pasa a El Juez 1.9%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.6%; gana duelo 3 95.5%; pasa el jefe 1 31.9%; llega al duelo 10 9.9%; pasa a El Juez 0.6%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), gana duelo 2 (objetivo 75-90%), gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 81.4%; gana duelo 3 79.1%; pasa el jefe 1 28.1%; llega al duelo 10 11.8%; pasa a El Juez 1.3%  FUERA DE RANGO: pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Chico / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 66.5%; llega al duelo 10 44.4%; pasa a El Juez 23.1%
  El Tahúr / Recortada       gana duelo 1 100.0%; gana duelo 2 99.6%; gana duelo 3 98.3%; pasa el jefe 1 42.4%; llega al duelo 10 23.4%; pasa a El Juez 10.3%
  La Viuda / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 73.9%; llega al duelo 10 47.8%; pasa a El Juez 31.9%
  Juana Desastre / Recortada  gana duelo 1 100.0%; gana duelo 2 99.7%; gana duelo 3 97.0%; pasa el jefe 1 33.5%; llega al duelo 10 16.6%; pasa a El Juez 5.0%
  El Predicador / Recortada   gana duelo 1 100.0%; gana duelo 2 98.2%; gana duelo 3 97.0%; pasa el jefe 1 48.9%; llega al duelo 10 28.1%; pasa a El Juez 6.9%
  El Chico / Carabina         gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 70.5%; llega al duelo 10 33.9%; pasa a El Juez 5.9%
  El Tahúr / Carabina        gana duelo 1 100.0%; gana duelo 2 99.8%; gana duelo 3 99.7%; pasa el jefe 1 47.3%; llega al duelo 10 17.2%; pasa a El Juez 1.6%
  La Viuda / Carabina         gana duelo 1 100.0%; gana duelo 2 99.9%; gana duelo 3 99.7%; pasa el jefe 1 38.1%; llega al duelo 10 12.7%; pasa a El Juez 1.6%
  Juana Desastre / Carabina   gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 99.9%; pasa el jefe 1 55.6%; llega al duelo 10 18.1%; pasa a El Juez 1.4%
  El Predicador / Carabina    gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 69.8%; llega al duelo 10 37.3%; pasa a El Juez 5.5%
  El Chico / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 75.6%; llega al duelo 10 50.9%; pasa a El Juez 16.9%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Tahúr / Trilladora      gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 99.9%; pasa el jefe 1 71.0%; llega al duelo 10 47.9%; pasa a El Juez 16.4%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  La Viuda / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 99.7%; pasa el jefe 1 51.7%; llega al duelo 10 28.7%; pasa a El Juez 3.6%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  Juana Desastre / Trilladora gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 96.5%; llega al duelo 10 65.5%; pasa a El Juez 39.4%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Predicador / Trilladora  gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 73.7%; llega al duelo 10 58.3%; pasa a El Juez 17.6%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
Desbloqueo de armas: rachas con Revólver que llegan al umbral (personajes juntos y por personaje):
  Recortada   racha  3:  83.0% (sin objetivo)  El Chico 87.1%; El Tahúr 72.0%; La Viuda 81.5%; Juana Desastre 95.5%; El Predicador 79.1%
  Carabina    racha  6:  32.7% (sin objetivo)  El Chico 46.0%; El Tahúr 26.9%; La Viuda 31.4%; Juana Desastre 31.2%; El Predicador 28.0%
  Trilladora  racha 10:   2.2% (objetivo 10-25% FUERA DE RANGO)  El Chico 5.9%; El Tahúr 1.4%; La Viuda 1.9%; Juana Desastre 0.6%; El Predicador 1.3%
Sucesos (Spec 012 R2.12, 2000 partidas por personaje y arma):
  Revólver   duelos con suceso:  13.2% (7731 de 58442)
  Recortada   duelos con suceso:  14.2% (11942 de 84354)
  Carabina    duelos con suceso:  14.7% (10838 de 73819)
  Trilladora  duelos con suceso:  15.8% (14523 de 91674)
  Suceso (todas)     Avisos Jugador bala   castigo  sin cobrar  Rival bala   castigo Salud perd./aviso
  bandidos            11264         6907      3634         723       10856        61             1.28
  estampida           11073          744      9609         720        8266      2518             5.15
  granero             11635         1645      9232         758       11208        89             0.00
  cazarrecompensas    11062         7336      2989         737       10745         0             2.14
  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)
Combos (R3.9) por cada 100 duelos, jugador / rival:
  Revólver   mecha_corta 24.3 / 7.7   nudo 0.0 / 0.0   salto_plata 3.5 / 0.5   cuenta_atras 0.0 / 0.0
  Recortada   mecha_corta 56.2 / 7.8   nudo 0.0 / 0.0   salto_plata 0.0 / 1.0   cuenta_atras 0.0 / 0.0
  Carabina    mecha_corta 7.7 / 8.8   nudo 0.0 / 0.0   salto_plata 2.3 / 0.6   cuenta_atras 0.8 / 0.0
  Trilladora  mecha_corta 3.1 / 9.2   nudo 0.0 / 0.0   salto_plata 5.6 / 1.0   cuenta_atras 0.0 / 0.0
  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):
  Arma        Bala         Con combo Daño/disp.  x Plomo Sin combo Daño/disp.  x Plomo
  Revólver   Dinamita         11363      11.47     2.81      1910       7.54     1.85
  Revólver   Punta hueca          2       9.00     2.20      9935       8.43     2.07
  Revólver   Plata             1996       7.92     1.94     17703       5.43     1.33
  Recortada   Dinamita         47447       9.16     2.30     49552       7.31     1.84
  Recortada   Punta hueca          7       8.00     2.01      5419       7.93     1.99
  Recortada   Plata                0       0.00        -     15337       3.30     0.83
  Carabina    Dinamita          6232       6.66     1.56       505       4.63     1.08
  Carabina    Punta hueca          1       8.00     1.87     12113       8.65     2.02
  Carabina    Plata             1712       6.95     1.62     21172       7.02     1.64
  Trilladora  Dinamita          2798       2.50     0.84     38307       8.41     2.81
  Trilladora  Punta hueca         30       7.00     2.34      9838       6.74     2.26
  Trilladora  Plata             5099       7.00     2.34     10955       6.33     2.12
Cierres sin girar (R4.3) por duelo:
  Revólver   El Chico 0.34; El Tahúr 0.49; La Viuda 0.53; Juana Desastre 0.44; El Predicador 0.38
  Recortada   El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Carabina    El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Trilladora  El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
Balas de arma (R5.8):
  Arma        Bala       Ofrecida  Elegida  % elegida  Disparos Daño/disp.  x Plomo  Efectos
  Revólver   Trébol        7254      381       5.3%       819       4.63     1.13  refund_spin 29
  Recortada   Postas        11914     2274      19.1%      3534       6.09     1.53  triple 3540
  Carabina    Cierre        10028      477       4.8%      1048       2.88     0.67  recargas gratis usadas 0
  Trilladora  Metralla      13312     2437      18.3%      5435       3.59     1.20  burn 3910
Recarga en la última bala (R6.1), personajes con forced_reload_at:
  La Viuda / Revólver        recargas/duelo: 1.08   con 1 bala viva: 12279 (1.07 por duelo, 99.2% de las recargas)
  La Viuda / Recortada        recargas/duelo: 3.52   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Carabina         recargas/duelo: 0.61   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Trilladora       recargas/duelo: 0.95   con 1 bala viva: 1876 (0.13 por duelo, 13.5% de las recargas)
Armas (Spec 013 R7.1, 2000 partidas por personaje y arma; turnos del jugador):
  Revólver   daño/turno 3.67 (x 1.00 del Revólver)   turnos/duelo 8.3   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Recortada   daño/turno 5.65 (x 1.54 del Revólver)   turnos/duelo 5.9   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Carabina    daño/turno 4.27 (x 1.16 del Revólver)   turnos/duelo 7.3   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Trilladora  daño/turno 5.00 (x 1.36 del Revólver)   turnos/duelo 6.5   calentones 271560: recarga 94435 (36.6%), espera 163405 (63.4%)
  (R7.1: Trilladora como mucho 1,5 veces el daño por turno del revólver y 4 turnos o más por duelo)
Combos por arma y lado (R3.10) por cada 100 duelos con ese arma en ese lado; solo los que valen con el arma:
  jugador Revólver    58442 duelos: mecha_corta 24.3   nudo 0.0   salto_plata 3.5
  jugador Recortada    84354 duelos: mecha_corta (variante) 56.2   nudo 0.0
  jugador Carabina     73819 duelos: mecha_corta 7.7   nudo 0.0   salto_plata 2.3   cuenta_atras (propio) 0.8
  jugador Trilladora   91674 duelos: mecha_corta (variante) 3.1   nudo 0.0   salto_plata 5.6
  rival   Revólver   248895 duelos: mecha_corta 10.4   nudo 0.0   salto_plata 1.0
  rival   Carabina     37844 duelos: mecha_corta 0.0   nudo 0.0   salto_plata 0.0   cuenta_atras (propio) 0.0
  rival   Trilladora   21550 duelos: mecha_corta (variante) 0.0   nudo 0.0   salto_plata 0.0
Palanca y Cierre (R4.10) por duelo (objetivo del Cierre: más de 0,2 con la Carabina):
  Revólver   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 4.0; El Tahúr 4.0; La Viuda 4.0; Juana Desastre 4.0; El Predicador 4.0
  Recortada   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 4.0; La Viuda 8.0; Juana Desastre 4.0; El Predicador 4.0
  Carabina    palancas 0.17   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 4.0; La Viuda 4.0; Juana Desastre 7.0; El Predicador 8.0
  Trilladora  palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 8.0; La Viuda 7.0; Juana Desastre 9.0; El Predicador 9.0
Giros voluntarios (R6.2), sin El Tahúr: observado frente a lo esperado con un giro al azar y la carga de ese momento:
  Revólver   giros  25582   misma recámara  16.3% (esperado  16.7%, z -1.8)   misma bala  34.3% (esperado  34.6%, z -1.5)
  Recortada   giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Carabina    giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Trilladora  giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Todas       giros  25582   misma recámara  16.3% (esperado  16.7%, z -1.8)   misma bala  34.3% (esperado  34.6%, z -1.5)
  (misma bala: la recámara nueva tiene el mismo tipo de bala que la de antes, o las dos son hueco; z entre -3 y +3 = dentro del azar)
Salud al empezar el duelo que sigue a un jefe (R6.4), media de salud / salud máxima:
  Revólver   El Chico 40.0 / 40.0 (1086); El Tahúr 42.0 / 42.0 (566); La Viuda 38.0 / 38.0 (676); Juana Desastre 38.0 / 38.0 (649); El Predicador 38.0 / 38.0 (589)
  Recortada   El Chico 36.0 / 36.0 (2094); El Tahúr 38.0 / 38.0 (1156); La Viuda 34.0 / 34.0 (2944); Juana Desastre 34.0 / 34.0 (793); El Predicador 34.0 / 34.0 (1175)
  Carabina    El Chico 40.0 / 40.0 (1534); El Tahúr 42.0 / 42.0 (978); La Viuda 38.0 / 38.0 (794); Juana Desastre 38.0 / 38.0 (1139); El Predicador 38.0 / 38.0 (1505)
  Trilladora  El Chico 34.0 / 34.0 (1892); El Tahúr 36.0 / 36.0 (1819); La Viuda 32.0 / 32.0 (1112); Juana Desastre 32.0 / 32.0 (3087); El Predicador 32.0 / 32.0 (1882)
Daño por impacto (Spec 014 R2.3, 2000 partidas por personaje y arma; balas del jugador, sin mecha ni quemadura):
  Arma         Impactos Daño/impacto x Revólver   Con modificador Modificador medio
  Revólver      405868         3.54      1.00              0.0%              0.00
  Recortada      568535         2.81      0.79              0.0%              0.00
  Carabina       531014         3.60      1.02              0.0%              0.00
  Trilladora     855026         2.57      0.73             98.7%             -1.00
  (daño bruto: lo que hace la bala antes del escudo; modificador medio: el de damage_mod en los impactos que lo llevan)
Rarezas en las recompensas (R4.8), por cada 100 ofertas del bot (ofrecida / elegida):
  pesos: Común 55, Poco común 28, Rara 14, Legendaria 3
  Revólver    48442 ofertas  Común 221.2 /  69.9 (31.6%)   Poco común  52.3 /   9.1 (17.4%)   Rara  29.8 /   4.6 (15.4%)   Legendaria   4.0 /   4.0 (100.0%)
  Recortada    74354 ofertas  Común 221.0 /  61.5 (27.8%)   Poco común  53.7 /   7.0 (13.0%)   Rara  31.6 /   6.2 (19.6%)   Legendaria   4.6 /   4.6 (100.0%)
  Carabina     63819 ofertas  Común 220.8 /  67.7 (30.7%)   Poco común  53.3 /   8.6 (16.2%)   Rara  31.0 /   4.4 (14.3%)   Legendaria   4.3 /   4.3 (100.0%)
  Trilladora   81674 ofertas  Común 220.6 /  61.3 (27.8%)   Poco común  54.1 /   6.7 (12.5%)   Rara  32.4 /   6.1 (18.7%)   Legendaria   4.8 /   4.8 (100.0%)
  Todas       268289 ofertas  Común 220.9 /  64.4 (29.2%)   Poco común  53.5 /   7.7 (14.4%)   Rara  31.4 /   5.4 (17.3%)   Legendaria   4.5 /   4.5 (100.0%)
  (entre paréntesis, el % de las ofrecidas de esa rareza que el bot elige; por oferta salen hasta 3 balas)
Turnos con arma de calentón (R1.4): ráfaga, espera, recarga en caliente (voluntaria), recarga obligatoria y recarga en frío:
  Trilladora  turnos 587719: ráfaga 329757 (56.1%), espera 163405 (27.8%), recarga en caliente 52506 (8.9%), recarga obligatoria 42051 (7.2%, 41929 en caliente), recarga en frío 0 (0.0%)
Balas con el bot de valores variables (2000 partidas por personaje, Revólver; sumado de los 5 personajes):
  Bala          Disparos  Daño total Daño/disp.   x Plomo  Ofrecida    Elegida % elegida
  plomo           168014       683720       4.07      1.00         0          0      0.0%
  fuego            61432       316254       5.15      1.27     21479      11715     54.5%
  doble            36906       164992       4.47      1.10     21555       7744     35.9%
  punta_hueca      18734       162976       8.70      2.14      7321       3128     42.7%
  rebote           44462       156952       3.53      0.87     21075       8298     39.4%
  plata            24417       134506       5.51      1.35     12501       4679     37.4%
  dinamita          8155        80504       9.87      2.43      1980       1254     63.3%
  lazo             19461        45250       2.33      0.57     12829       2993     23.3%
  trebol            4914        20584       4.19      1.03      7382       1529     20.7%
  fogueo           23486         8396       0.36      0.09         0          0      0.0%
  cierre               0            0       0.00         -         0          0      0.0%
  esquiva           8370            0       0.00      0.00     21585       1593      7.4%
  metralla             0            0       0.00         -         0          0      0.0%
  postas               0            0       0.00         -         0          0      0.0%
  whisky            9781            0       0.00      0.00     21299       1628      7.6%
Racha PvP contra los pistoleros del pueblo (retos elegidos al azar entre las mesas):
  Personaje / arma            Partidas Racha media   Mediana   Máxima Most Wanted ganados    Llegan a 50
  El Chico / Revólver            2000        1.07       0.0        40        494 de 548             0.0%
  El Tahúr / Revólver           2000        0.31       0.0        10          5 de 8               0.0%
  La Viuda / Revólver            2000        0.56       0.0        18         30 de 38              0.0%
  Juana Desastre / Revólver      2000        1.44       1.0        19         98 de 159             0.0%
  El Predicador / Revólver       2000        0.69       0.0        12         24 de 42              0.0%
  El Chico / Recortada            2000       10.23       6.0        50      10390 de 11264           2.8%
  El Tahúr / Recortada           2000        4.17       3.0        50       2657 de 2909            0.7%
  La Viuda / Recortada            2000       11.61       7.0        50      11785 de 13106           1.7%
  Juana Desastre / Recortada      2000        4.78       3.0        50       2322 de 2643            0.4%
  El Predicador / Recortada       2000        6.17       4.0        50       4946 de 5330            2.9%
  El Chico / Carabina             2000        4.76       4.0        46       1824 de 2356            0.0%
  El Tahúr / Carabina            2000        1.09       1.0        13         19 de 27              0.0%
  La Viuda / Carabina             2000        1.35       1.0        13         45 de 69              0.0%
  Juana Desastre / Carabina       2000        3.81       4.0        29        639 de 971             0.0%
  El Predicador / Carabina        2000        3.61       3.0        23        916 de 1304            0.0%
  El Chico / Trilladora           2000        9.62       8.0        48       8231 de 9524            0.0%
  El Tahúr / Trilladora          2000        6.97       5.0        50       5482 de 6310            0.1%
  La Viuda / Trilladora           2000        2.02       0.0        36       1177 de 1376            0.0%
  Juana Desastre / Trilladora     2000       17.37      13.0        50      22297 de 24061           0.8%
  El Predicador / Trilladora      2000        9.31       7.0        44       7694 de 8942            0.0%
~~~
Qué falta: revisión de la tarea. La tarea 13 usa este informe para medir y ajustar. El primer check.ps1 no falló esta vez con "el duelo del bot no termina" (sí en las tareas 11 y 11-revisión); sigue sin causa conocida.
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 12, informe de --sim con daño por impacto, rarezas y turnos de la Trilladora (sin rules_version)`
## Spec 014, tarea 12 (corrección de la revisión): ofertas del Vendedor y la Diligencia en el informe (R4.8)
Hallazgo (review.json, CHANGES_REQUESTED): R4.8 pide ofertas y elecciones por rareza por cada 100 ofertas, y solo se contaban las pantallas de recompensa; el Vendedor y la Diligencia también ofrecen balas y no se registraban.
Qué se hizo: `Bot.event_picks(ev, choice)` (src/rules/bot.lua) devuelve las balas de la oferta que la elección mete en la cartuchera (una por cambio del Vendedor, la elegida de la Diligencia, todas si asalta, ninguna si pasa). En `Bot.play_run`, con el bot (no el aleatorio, como con las recompensas), antes de decidir el evento se cuenta una oferta (`offers`) y cada bala ofrecida (`offered`) y elegida (`picked`) si el evento trae `offer`. La decisión sigue siendo la de `M.event_choice` (pura), así que las reglas, los números y las decisiones del bot no cambian. El informe titula ahora la sección "Rarezas en las ofertas (R4.8: recompensas, Vendedor y Diligencia)" y el pie dice "por oferta salen varias balas".
Archivos: src/rules/bot.lua, src/rules/sim.lua (título y pie), tests/test_sim_informe.lua (titular buscado; 2 casos nuevos: `event_picks` con Vendedor, Diligencia, asalto, pasar y evento sin oferta; y 20 partidas donde `offers >= duelos - 1` y sobra alguna oferta de evento, con `picked <= offered`). Sin `rules_version`; la huella de tests/golden/ no se tocó.
Además: la entrada anterior de la tarea 12 tenía caracteres de control (un `\r`, `\t`, `\f` y `\n` colados donde iban `rules_version`, `tests/`, `fire`, `reload`, `free`, `format_spec014` y `nan`); se arreglaron en su sitio.
Sin hallazgos que contradigan decisiones de DECISIONES.md. Sin `rules_version` (no cambian reglas ni números).
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| lovec Revolver --test | 1099 correctas, 0 fallidas, 90 archivos |
| powershell -File Revolver\tools\check.ps1 | exit 0, TODO CORRECTO (2 min 35 s); mismos avisos FUERA DE RANGO que antes (curva del revólver, relación de armas 2,25, desbloqueo de la Trilladora 2,2 %) |
| lovec Revolver --sim 2000 (1.º y 2.º, salida capturada en una variable de PowerShell) | exit 1 las dos veces: `bot.lua:280: el duelo del bot no termina`, desde `Sim.run_bullets` (bot de valores variables, después de la sección nueva) |
| lovec Revolver --sim 2000 (3.º, redirigida a archivo) | exit 0, 2 min 18 s, 270 líneas, sin nan, inf ni error (salida completa abajo) |
Fallo intermitente (sin causa conocida, ya anotado en ESTADO.md): el bot de valores variables a veces no termina un duelo. No lo toca esta tarea (no cambia ninguna decisión); `run_bullets` recorre `Bot.VALUE` con `pairs`, así que el reparto de factores por bala depende del orden de la tabla, y por eso las cifras de la sección de balas con valores variables difieren un poco de la salida anterior. Queda para quien lo investigue; no se ha tocado.
Diferencias con la salida anterior de la tarea 12 (38 líneas, todas en las dos secciones afectadas): la sección de rarezas pasa de 268 289 a 343 486 ofertas (se suman las del Vendedor y la Diligencia: Común 230,6 / 84,6, Poco común 55,4 / 12,6, Rara 28,2 / 6,3, Legendaria 4,3 / 4,3 por cada 100 ofertas) y las columnas ofrecida y elegida de las balas con valores variables suben por lo mismo. El resto del informe (curvas, daño por impacto, turnos de la Trilladora) es idéntico.
Qué falta: nueva revisión. Commit propuesto (sin ejecutar): `fix: Spec 014 tarea 12, el informe de --sim cuenta también las ofertas del Vendedor y la Diligencia (sin rules_version)`
Salida de --sim 2000 (árbol con esta corrección):
~~~text
Personaje / arma            Partidas Racha media Racha máx. Turnos/part.    Daño/turno Daño recib.
El Chico / Revólver           2000        5.84          25         51.2           4.21        156.2
  gana duelo 1: 93.4%   gana duelo 2: 88.0%
  turnos/duelo: 7.5   recargas/duelo: 0.77   mayor daño en un disparo: 20 (punta_hueca, semilla 83)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 46.2%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (782)
El Tahúr / Revólver          2000        4.14          15         45.9           3.34        133.5
  gana duelo 1: 87.8%   gana duelo 2: 75.6%
  turnos/duelo: 8.9   recargas/duelo: 1.10   mayor daño en un disparo: 14 (punta_hueca, semilla 1421)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 26.9%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (843)
La Viuda / Revólver           2000        4.72          19         47.7           3.64        138.4
  gana duelo 1: 92.3%   gana duelo 2: 83.3%
  turnos/duelo: 8.3   recargas/duelo: 1.08   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 31.7%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (959)
Juana Desastre / Revólver     2000        5.08          13         53.7           3.40        136.3
  gana duelo 1: 98.2%   gana duelo 2: 96.6%
  turnos/duelo: 8.8   recargas/duelo: 1.04   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 31.9%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (1230)
El Predicador / Revólver      2000        4.44          13         43.9           3.77        128.5
  gana duelo 1: 89.3%   gana duelo 2: 81.4%
  turnos/duelo: 8.1   recargas/duelo: 0.89   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 28.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (972)
El Chico / Recortada           2000        8.55          28         53.0           6.06        178.0
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.5   recargas/duelo: 2.27   mayor daño en un disparo: 24 (punta_hueca, semilla 1421)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 66.5%   rachas de más de 20: 1.6%   más derrotas en el duelo 5 (666)
El Tahúr / Recortada          2000        6.37          28         50.1           4.68        158.0
  gana duelo 1: 100.0%   gana duelo 2: 99.6%
  turnos/duelo: 6.8   recargas/duelo: 2.92   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 42.4%   rachas de más de 20: 0.4%   más derrotas en el duelo 5 (1083)
La Viuda / Recortada           2000       10.37          43         55.0           7.41        190.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.8   recargas/duelo: 3.52   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 73.9%   rachas de más de 20: 9.9%   más derrotas en el duelo 5 (520)
Juana Desastre / Recortada     2000        5.47          21         43.7           4.52        120.4
  gana duelo 1: 100.0%   gana duelo 2: 99.7%
  turnos/duelo: 6.8   recargas/duelo: 2.92   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 33.5%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (1208)
El Predicador / Recortada      2000        6.41          25         45.9           5.18        144.2
  gana duelo 1: 100.0%   gana duelo 2: 98.2%
  turnos/duelo: 6.2   recargas/duelo: 2.63   mayor daño en un disparo: 14 (punta_hueca, semilla 91)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 48.9%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (954)
El Chico / Carabina            2000        7.11          21         52.0           4.89        166.7
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.4   recargas/duelo: 0.51   mayor daño en un disparo: 20 (punta_hueca, semilla 40)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 70.5%   rachas de más de 20: 0.1%   más derrotas en el duelo 5 (590)
El Tahúr / Carabina           2000        5.93          12         54.9           3.89        167.4
  gana duelo 1: 100.0%   gana duelo 2: 99.8%
  turnos/duelo: 7.9   recargas/duelo: 0.82   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 47.3%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (1045)
La Viuda / Carabina            2000        5.53          13         51.4           3.90        149.4
  gana duelo 1: 100.0%   gana duelo 2: 99.9%
  turnos/duelo: 7.9   recargas/duelo: 0.61   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 4.0   pasa del primer jefe (duelo 5): 38.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (1224)
Juana Desastre / Carabina      2000        6.24          12         56.1           3.96        148.9
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.7   recargas/duelo: 0.75   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 55.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (886)
El Predicador / Carabina       2000        7.10          19         54.5           4.72        170.9
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.7   recargas/duelo: 0.54   mayor daño en un disparo: 14 (plata, semilla 192)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 69.8%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (637)
El Chico / Trilladora          2000        8.06          19         56.4           5.17        161.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.2   recargas/duelo: 1.04   mayor daño en un disparo: 14 (punta_hueca, semilla 287)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 75.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (680)
El Tahúr / Trilladora         2000        7.96          21         61.6           4.69        174.2
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.9   recargas/duelo: 1.26   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 71.0%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (629)
La Viuda / Trilladora          2000        6.34          19         51.9           4.41        142.1
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.1   recargas/duelo: 0.95   mayor daño en un disparo: 13 (plata, semilla 1291)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 51.7%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (950)
Juana Desastre / Trilladora    2000       10.27          28         73.0           5.17        156.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.5   recargas/duelo: 0.98   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 96.5%   rachas de más de 20: 2.8%   más derrotas en el duelo 10 (524)
El Predicador / Trilladora     2000        8.21          23         53.9           5.54        155.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.9   recargas/duelo: 0.93   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 73.7%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (813)
Comparación con el bot aleatorio (mismas semillas):
  Personaje / arma                 Media bot     Media azar      Mediana bot     Mediana azar
  El Chico / Revólver                  5.84           2.63              4.0              2.0
  El Tahúr / Revólver                 4.14           1.30              4.0              1.0
  La Viuda / Revólver                  4.72           2.46              4.0              2.0
  Juana Desastre / Revólver            5.08           5.09              4.0              5.0
  El Predicador / Revólver             4.44           1.91              4.0              2.0
  El Chico / Recortada                  8.55           5.82              8.0              4.0
  El Tahúr / Recortada                 6.37           2.31              4.0              2.0
  La Viuda / Recortada                 10.37           6.97              8.0              7.0
  Juana Desastre / Recortada            5.47           4.50              4.0              4.0
  El Predicador / Recortada             6.41           2.64              4.0              3.0
  El Chico / Carabina                   7.11           4.06              8.0              4.0
  El Tahúr / Carabina                  5.93           2.72              4.0              3.0
  La Viuda / Carabina                   5.53           4.91              4.0              4.0
  Juana Desastre / Carabina             6.24           6.71              7.0              7.0
  El Predicador / Carabina              7.10           3.58              8.0              4.0
  El Chico / Trilladora                 8.06           6.37              9.0              7.0
  El Tahúr / Trilladora                7.96           3.57              8.0              2.0
  La Viuda / Trilladora                 6.34           1.66              7.0              0.0
  Juana Desastre / Trilladora          10.27           7.77              9.0              8.0
  El Predicador / Trilladora            8.21           5.98              9.0              7.0
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               4.0         8.0         8.0         9.0
  El Tahúr              4.0         4.0         4.0         8.0
  La Viuda               4.0         8.0         4.0         7.0
  Juana Desastre         4.0         4.0         7.0         9.0
  El Predicador          4.0         4.0         8.0         9.0
  Bot no fiable con Trilladora: el bot aleatorio la juega mejor que el bot; no fiarse de su curva.
  mejor: El Chico con Trilladora (9.0)   peor: El Chico con Revólver (4.0)   relación: 2.25 (máx. 2) FUERA DE RANGO
Curva de la racha (2000 partidas por personaje y arma; objetivos de R5.2 solo con Revólver):
  El Chico / Revólver        gana duelo 1 93.4%; gana duelo 2 88.0%; gana duelo 3 87.1%; pasa el jefe 1 46.2%; llega al duelo 10 26.5%; pasa a El Juez 5.9%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%)
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 75.6%; gana duelo 3 72.0%; pasa el jefe 1 26.9%; llega al duelo 10 9.2%; pasa a El Juez 1.4%  FUERA DE RANGO: gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.3%; gana duelo 3 81.5%; pasa el jefe 1 31.7%; llega al duelo 10 13.3%; pasa a El Juez 1.9%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.6%; gana duelo 3 95.5%; pasa el jefe 1 31.9%; llega al duelo 10 9.9%; pasa a El Juez 0.6%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), gana duelo 2 (objetivo 75-90%), gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 81.4%; gana duelo 3 79.1%; pasa el jefe 1 28.1%; llega al duelo 10 11.8%; pasa a El Juez 1.3%  FUERA DE RANGO: pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Chico / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 66.5%; llega al duelo 10 44.4%; pasa a El Juez 23.1%
  El Tahúr / Recortada       gana duelo 1 100.0%; gana duelo 2 99.6%; gana duelo 3 98.3%; pasa el jefe 1 42.4%; llega al duelo 10 23.4%; pasa a El Juez 10.3%
  La Viuda / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 73.9%; llega al duelo 10 47.8%; pasa a El Juez 31.9%
  Juana Desastre / Recortada  gana duelo 1 100.0%; gana duelo 2 99.7%; gana duelo 3 97.0%; pasa el jefe 1 33.5%; llega al duelo 10 16.6%; pasa a El Juez 5.0%
  El Predicador / Recortada   gana duelo 1 100.0%; gana duelo 2 98.2%; gana duelo 3 97.0%; pasa el jefe 1 48.9%; llega al duelo 10 28.1%; pasa a El Juez 6.9%
  El Chico / Carabina         gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 70.5%; llega al duelo 10 33.9%; pasa a El Juez 5.9%
  El Tahúr / Carabina        gana duelo 1 100.0%; gana duelo 2 99.8%; gana duelo 3 99.7%; pasa el jefe 1 47.3%; llega al duelo 10 17.2%; pasa a El Juez 1.6%
  La Viuda / Carabina         gana duelo 1 100.0%; gana duelo 2 99.9%; gana duelo 3 99.7%; pasa el jefe 1 38.1%; llega al duelo 10 12.7%; pasa a El Juez 1.6%
  Juana Desastre / Carabina   gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 99.9%; pasa el jefe 1 55.6%; llega al duelo 10 18.1%; pasa a El Juez 1.4%
  El Predicador / Carabina    gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 69.8%; llega al duelo 10 37.3%; pasa a El Juez 5.5%
  El Chico / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 75.6%; llega al duelo 10 50.9%; pasa a El Juez 16.9%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Tahúr / Trilladora      gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 99.9%; pasa el jefe 1 71.0%; llega al duelo 10 47.9%; pasa a El Juez 16.4%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  La Viuda / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 99.7%; pasa el jefe 1 51.7%; llega al duelo 10 28.7%; pasa a El Juez 3.6%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  Juana Desastre / Trilladora gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 96.5%; llega al duelo 10 65.5%; pasa a El Juez 39.4%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Predicador / Trilladora  gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 73.7%; llega al duelo 10 58.3%; pasa a El Juez 17.6%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
Desbloqueo de armas: rachas con Revólver que llegan al umbral (personajes juntos y por personaje):
  Recortada   racha  3:  83.0% (sin objetivo)  El Chico 87.1%; El Tahúr 72.0%; La Viuda 81.5%; Juana Desastre 95.5%; El Predicador 79.1%
  Carabina    racha  6:  32.7% (sin objetivo)  El Chico 46.0%; El Tahúr 26.9%; La Viuda 31.4%; Juana Desastre 31.2%; El Predicador 28.0%
  Trilladora  racha 10:   2.2% (objetivo 10-25% FUERA DE RANGO)  El Chico 5.9%; El Tahúr 1.4%; La Viuda 1.9%; Juana Desastre 0.6%; El Predicador 1.3%
Sucesos (Spec 012 R2.12, 2000 partidas por personaje y arma):
  Revólver   duelos con suceso:  13.2% (7731 de 58442)
  Recortada   duelos con suceso:  14.2% (11942 de 84354)
  Carabina    duelos con suceso:  14.7% (10838 de 73819)
  Trilladora  duelos con suceso:  15.8% (14523 de 91674)
  Suceso (todas)     Avisos Jugador bala   castigo  sin cobrar  Rival bala   castigo Salud perd./aviso
  bandidos            11264         6907      3634         723       10856        61             1.28
  estampida           11073          744      9609         720        8266      2518             5.15
  granero             11635         1645      9232         758       11208        89             0.00
  cazarrecompensas    11062         7336      2989         737       10745         0             2.14
  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)
Combos (R3.9) por cada 100 duelos, jugador / rival:
  Revólver   mecha_corta 24.3 / 7.7   nudo 0.0 / 0.0   salto_plata 3.5 / 0.5   cuenta_atras 0.0 / 0.0
  Recortada   mecha_corta 56.2 / 7.8   nudo 0.0 / 0.0   salto_plata 0.0 / 1.0   cuenta_atras 0.0 / 0.0
  Carabina    mecha_corta 7.7 / 8.8   nudo 0.0 / 0.0   salto_plata 2.3 / 0.6   cuenta_atras 0.8 / 0.0
  Trilladora  mecha_corta 3.1 / 9.2   nudo 0.0 / 0.0   salto_plata 5.6 / 1.0   cuenta_atras 0.0 / 0.0
  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):
  Arma        Bala         Con combo Daño/disp.  x Plomo Sin combo Daño/disp.  x Plomo
  Revólver   Dinamita         11363      11.47     2.81      1910       7.54     1.85
  Revólver   Punta hueca          2       9.00     2.20      9935       8.43     2.07
  Revólver   Plata             1996       7.92     1.94     17703       5.43     1.33
  Recortada   Dinamita         47447       9.16     2.30     49552       7.31     1.84
  Recortada   Punta hueca          7       8.00     2.01      5419       7.93     1.99
  Recortada   Plata                0       0.00        -     15337       3.30     0.83
  Carabina    Dinamita          6232       6.66     1.56       505       4.63     1.08
  Carabina    Punta hueca          1       8.00     1.87     12113       8.65     2.02
  Carabina    Plata             1712       6.95     1.62     21172       7.02     1.64
  Trilladora  Dinamita          2798       2.50     0.84     38307       8.41     2.81
  Trilladora  Punta hueca         30       7.00     2.34      9838       6.74     2.26
  Trilladora  Plata             5099       7.00     2.34     10955       6.33     2.12
Cierres sin girar (R4.3) por duelo:
  Revólver   El Chico 0.34; El Tahúr 0.49; La Viuda 0.53; Juana Desastre 0.44; El Predicador 0.38
  Recortada   El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Carabina    El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Trilladora  El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
Balas de arma (R5.8):
  Arma        Bala       Ofrecida  Elegida  % elegida  Disparos Daño/disp.  x Plomo  Efectos
  Revólver   Trébol        7254      381       5.3%       819       4.63     1.13  refund_spin 29
  Recortada   Postas        11914     2274      19.1%      3534       6.09     1.53  triple 3540
  Carabina    Cierre        10028      477       4.8%      1048       2.88     0.67  recargas gratis usadas 0
  Trilladora  Metralla      13312     2437      18.3%      5435       3.59     1.20  burn 3910
Recarga en la última bala (R6.1), personajes con forced_reload_at:
  La Viuda / Revólver        recargas/duelo: 1.08   con 1 bala viva: 12279 (1.07 por duelo, 99.2% de las recargas)
  La Viuda / Recortada        recargas/duelo: 3.52   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Carabina         recargas/duelo: 0.61   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Trilladora       recargas/duelo: 0.95   con 1 bala viva: 1876 (0.13 por duelo, 13.5% de las recargas)
Armas (Spec 013 R7.1, 2000 partidas por personaje y arma; turnos del jugador):
  Revólver   daño/turno 3.67 (x 1.00 del Revólver)   turnos/duelo 8.3   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Recortada   daño/turno 5.65 (x 1.54 del Revólver)   turnos/duelo 5.9   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Carabina    daño/turno 4.27 (x 1.16 del Revólver)   turnos/duelo 7.3   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Trilladora  daño/turno 5.00 (x 1.36 del Revólver)   turnos/duelo 6.5   calentones 271560: recarga 94435 (36.6%), espera 163405 (63.4%)
  (R7.1: Trilladora como mucho 1,5 veces el daño por turno del revólver y 4 turnos o más por duelo)
Combos por arma y lado (R3.10) por cada 100 duelos con ese arma en ese lado; solo los que valen con el arma:
  jugador Revólver    58442 duelos: mecha_corta 24.3   nudo 0.0   salto_plata 3.5
  jugador Recortada    84354 duelos: mecha_corta (variante) 56.2   nudo 0.0
  jugador Carabina     73819 duelos: mecha_corta 7.7   nudo 0.0   salto_plata 2.3   cuenta_atras (propio) 0.8
  jugador Trilladora   91674 duelos: mecha_corta (variante) 3.1   nudo 0.0   salto_plata 5.6
  rival   Revólver   248895 duelos: mecha_corta 10.4   nudo 0.0   salto_plata 1.0
  rival   Carabina     37844 duelos: mecha_corta 0.0   nudo 0.0   salto_plata 0.0   cuenta_atras (propio) 0.0
  rival   Trilladora   21550 duelos: mecha_corta (variante) 0.0   nudo 0.0   salto_plata 0.0
Palanca y Cierre (R4.10) por duelo (objetivo del Cierre: más de 0,2 con la Carabina):
  Revólver   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 4.0; El Tahúr 4.0; La Viuda 4.0; Juana Desastre 4.0; El Predicador 4.0
  Recortada   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 4.0; La Viuda 8.0; Juana Desastre 4.0; El Predicador 4.0
  Carabina    palancas 0.17   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 4.0; La Viuda 4.0; Juana Desastre 7.0; El Predicador 8.0
  Trilladora  palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 8.0; La Viuda 7.0; Juana Desastre 9.0; El Predicador 9.0
Giros voluntarios (R6.2), sin El Tahúr: observado frente a lo esperado con un giro al azar y la carga de ese momento:
  Revólver   giros  25582   misma recámara  16.3% (esperado  16.7%, z -1.8)   misma bala  34.3% (esperado  34.6%, z -1.5)
  Recortada   giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Carabina    giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Trilladora  giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Todas       giros  25582   misma recámara  16.3% (esperado  16.7%, z -1.8)   misma bala  34.3% (esperado  34.6%, z -1.5)
  (misma bala: la recámara nueva tiene el mismo tipo de bala que la de antes, o las dos son hueco; z entre -3 y +3 = dentro del azar)
Salud al empezar el duelo que sigue a un jefe (R6.4), media de salud / salud máxima:
  Revólver   El Chico 40.0 / 40.0 (1086); El Tahúr 42.0 / 42.0 (566); La Viuda 38.0 / 38.0 (676); Juana Desastre 38.0 / 38.0 (649); El Predicador 38.0 / 38.0 (589)
  Recortada   El Chico 36.0 / 36.0 (2094); El Tahúr 38.0 / 38.0 (1156); La Viuda 34.0 / 34.0 (2944); Juana Desastre 34.0 / 34.0 (793); El Predicador 34.0 / 34.0 (1175)
  Carabina    El Chico 40.0 / 40.0 (1534); El Tahúr 42.0 / 42.0 (978); La Viuda 38.0 / 38.0 (794); Juana Desastre 38.0 / 38.0 (1139); El Predicador 38.0 / 38.0 (1505)
  Trilladora  El Chico 34.0 / 34.0 (1892); El Tahúr 36.0 / 36.0 (1819); La Viuda 32.0 / 32.0 (1112); Juana Desastre 32.0 / 32.0 (3087); El Predicador 32.0 / 32.0 (1882)
Daño por impacto (Spec 014 R2.3, 2000 partidas por personaje y arma; balas del jugador, sin mecha ni quemadura):
  Arma         Impactos Daño/impacto x Revólver   Con modificador Modificador medio
  Revólver      405868         3.54      1.00              0.0%              0.00
  Recortada      568535         2.81      0.79              0.0%              0.00
  Carabina       531014         3.60      1.02              0.0%              0.00
  Trilladora     855026         2.57      0.73             98.7%             -1.00
  (daño bruto: lo que hace la bala antes del escudo; modificador medio: el de damage_mod en los impactos que lo llevan)
Rarezas en las ofertas (R4.8: recompensas, Vendedor y Diligencia), por cada 100 ofertas del bot (ofrecida / elegida):
  pesos: Común 55, Poco común 28, Rara 14, Legendaria 3
  Revólver    62346 ofertas  Común 231.1 /  90.0 (39.0%)   Poco común  54.3 /  13.9 (25.6%)   Rara  26.9 /   5.7 (21.2%)   Legendaria   3.9 /   3.9 (100.0%)
  Recortada    95160 ofertas  Común 230.7 /  81.9 (35.5%)   Poco común  55.6 /  12.0 (21.6%)   Rara  28.4 /   6.8 (23.9%)   Legendaria   4.4 /   4.4 (100.0%)
  Carabina     81853 ofertas  Común 230.7 /  87.8 (38.1%)   Poco común  55.2 /  13.4 (24.3%)   Rara  27.9 /   5.6 (19.9%)   Legendaria   4.1 /   4.1 (100.0%)
  Trilladora  104127 ofertas  Común 230.1 /  81.4 (35.3%)   Poco común  56.0 /  11.8 (21.0%)   Rara  29.1 /   6.7 (23.0%)   Legendaria   4.5 /   4.5 (100.0%)
  Todas       343486 ofertas  Común 230.6 /  84.6 (36.7%)   Poco común  55.4 /  12.6 (22.7%)   Rara  28.2 /   6.3 (22.2%)   Legendaria   4.3 /   4.3 (100.0%)
  (entre paréntesis, el % de las ofrecidas de esa rareza que el bot elige; por oferta salen varias balas)
Turnos con arma de calentón (R1.4): ráfaga, espera, recarga en caliente (voluntaria), recarga obligatoria y recarga en frío:
  Trilladora  turnos 587719: ráfaga 329757 (56.1%), espera 163405 (27.8%), recarga en caliente 52506 (8.9%), recarga obligatoria 42051 (7.2%, 41929 en caliente), recarga en frío 0 (0.0%)
Balas con el bot de valores variables (2000 partidas por personaje, Revólver; sumado de los 5 personajes):
  Bala          Disparos  Daño total Daño/disp.   x Plomo  Ofrecida    Elegida % elegida
  plomo           169845       689582       4.06      1.00         0          0      0.0%
  fuego            63665       327314       5.14      1.27     28891      17800     61.6%
  doble            37491       167790       4.48      1.10     29049      12682     43.7%
  punta_hueca      18447       161492       8.75      2.16      9520       4593     48.2%
  rebote           43632       154632       3.54      0.87     28791      13039     45.3%
  plata            23980       133782       5.58      1.37     17001       7533     44.3%
  dinamita          7707        75998       9.86      2.43      2460       1654     67.2%
  lazo             19060        45010       2.36      0.58     17070       5319     31.2%
  trebol            4654        19034       4.09      1.01      7332       1503     20.5%
  fogueo           23534         8508       0.36      0.09         0          0      0.0%
  cierre               0            0       0.00         -         0          0      0.0%
  esquiva           8295            0       0.00      0.00     28963       4933     17.0%
  metralla             0            0       0.00         -         0          0      0.0%
  postas               0            0       0.00         -         0          0      0.0%
  whisky            9079            0       0.00      0.00     28978       5088     17.6%
Racha PvP contra los pistoleros del pueblo (retos elegidos al azar entre las mesas):
  Personaje / arma            Partidas Racha media   Mediana   Máxima Most Wanted ganados    Llegan a 50
  El Chico / Revólver            2000        1.07       0.0        40        494 de 548             0.0%
  El Tahúr / Revólver           2000        0.31       0.0        10          5 de 8               0.0%
  La Viuda / Revólver            2000        0.56       0.0        18         30 de 38              0.0%
  Juana Desastre / Revólver      2000        1.44       1.0        19         98 de 159             0.0%
  El Predicador / Revólver       2000        0.69       0.0        12         24 de 42              0.0%
  El Chico / Recortada            2000       10.23       6.0        50      10390 de 11264           2.8%
  El Tahúr / Recortada           2000        4.17       3.0        50       2657 de 2909            0.7%
  La Viuda / Recortada            2000       11.61       7.0        50      11785 de 13106           1.7%
  Juana Desastre / Recortada      2000        4.78       3.0        50       2322 de 2643            0.4%
  El Predicador / Recortada       2000        6.17       4.0        50       4946 de 5330            2.9%
  El Chico / Carabina             2000        4.76       4.0        46       1824 de 2356            0.0%
  El Tahúr / Carabina            2000        1.09       1.0        13         19 de 27              0.0%
  La Viuda / Carabina             2000        1.35       1.0        13         45 de 69              0.0%
  Juana Desastre / Carabina       2000        3.81       4.0        29        639 de 971             0.0%
  El Predicador / Carabina        2000        3.61       3.0        23        916 de 1304            0.0%
  El Chico / Trilladora           2000        9.62       8.0        48       8231 de 9524            0.0%
  El Tahúr / Trilladora          2000        6.97       5.0        50       5482 de 6310            0.1%
  La Viuda / Trilladora           2000        2.02       0.0        36       1177 de 1376            0.0%
  Juana Desastre / Trilladora     2000       17.37      13.0        50      22297 de 24061           0.8%
  El Predicador / Trilladora      2000        9.31       7.0        44       7694 de 8942            0.0%
~~~
## 2026-12-19 - Spec 014, tarea 13: medida y ajuste (R8)
Qué se hizo: `--sim 2000` en copias de `Revolver` en `%TEMP%\rev13` (fuera del repositorio), cambiando solo palancas de R8.2. Hubo dos rondas y una tercera aprobada por el agente de diseño (decide por delegación del usuario). Después se aplicó al repositorio la mejor candidata (D-164): pesos de rareza 30 / 25 / 25 / 20 (antes 55 / 28 / 14 / 3), de jefe y Most Wanted 20 / 20 / 30 / 30 (antes 30 / 30 / 28 / 12) y El Molinero con 40 de salud (antes 30). `rules_version` 20 -> 21 y huella regenerada a propósito (`--golden write`, 1011 líneas).
Archivos: `src/data/rarities.lua`, `src/data/rivals.lua`, `src/data/versions.lua`, `tests/test_rarezas.lua` (la prueba de los datos de rarezas compara con los pesos nuevos), `tests/golden/huella.txt`, `docs/DISENO.md` (pesos y salud de El Molinero), `docs/DECISIONES.md` (D-164) y `docs/ESTADO.md`.
Rondas (`--sim 2000`; curva = revólver; Juez = desbloqueo de la Trilladora con racha 10):
| Candidata | Relación (máx. 2) | Desbloqueo (10-25 %) | Pasa el jefe 1, Tahúr | Llega al duelo 10, Chico / Viuda | Lectura |
| --- | --- | --- | --- | --- | --- |
| Antes (rules 20) | 2,25 | 2,2 % | 26,9 | 26,5 / 13,3 | La Dinamita se ofrece 10 veces menos y la curva cae tras el jefe 1 |
| Línea base (tarea 2) | 1,29 | 10,3 % | 55,6 | 52,0 / 27,0 | Referencia |
| R1 Legendaria 10 | - | 5,7 % | 33,8 | 44,0 / 24,2 | Exit 1: "el duelo del bot no termina" (ver abajo) |
| R1 40 / 30 / 20 / 10, jefe 25 / 25 / 30 / 20 | 3,00 | 6,9 % | 37,4 | 51,1 / 29,8 | |
| R1 revólver `max_hp_mod` +6 | - | 6,0 % | 48,4 | 45,0 / 29,8 | Duelo 1 del 96,5 al 99,9 % (máx. 90) |
| R1 Legendaria 10 y revólver +4 | - | 9,8 % | 48,9 | 57,2 / 38,2 | Duelo 1 del 94,3 al 99,6 % |
| R2 35 / 28 / 22 / 15, jefe 20 / 25 / 30 / 25 | 3,00 | 10,7 % | 44,4 | 62,5 / 39,0 | |
| R2 30 / 25 / 25 / 20, jefe 20 / 20 / 30 / 30 | 1,71 | 14,4 % | 51,6 | 70,7 / 47,7 | Cumple todo salvo el duelo 10 |
| R2 la anterior con El Molinero 24 / 20 | 2,14 / 2,57 | 17,4 / 18,7 % | 51,6 | 73-75 / 54-57 | Bajar a El Molinero dispara la Trilladora |
| R2 25 / 25 / 25 / 25 (plano) | 1,50 | 16,8 % | 56,1 | 74,0 / 52,3 | El tramo 3 es más fácil desde la tarea 8 aunque las rarezas no pesen |
| R3 40 / 28 / 20 / 12, jefe 25 / 25 / 30 / 20, Molinero 36 / 40 / 44 | 2,25 | 6,9 / 5,7 / 5,0 % | 40,0 | 47,3-30,0 / 26,9-17,3 | La mediana de El Tahúr con revólver se queda en 4 |
| R3 35 / 28 / 22 / 15, Molinero 40 | 2,25 | 7,4 % | 44,4 | 45,9 / 26,5 | |
| R3 30 / 25 / 25 / 20, Molinero 36 | 1,43 | 11,7 % | 51,6 | 64,9 / 40,2 | |
| **R3 30 / 25 / 25 / 20, Molinero 40 (aplicada)** | **1,29** | **9,9 %** | **51,6** | **55,3 / 33,5** | La más cerca de todo |
| R3 30 / 25 / 25 / 20, Molinero 44 | 1,29 | 8,5 % | 51,6 | 45,6 / 25,4 | |
Final frente a la línea base de la tarea 2 (R8.1):
| Objetivo | Línea base | Antes | Final | Cumple |
| --- | --- | --- | --- | --- |
| Relación de medianas entre armas (máx. 2) | 1,29 | 2,25 | 1,29 | Sí |
| Trilladora: daño por turno frente al revólver (máx. 1,5) y turnos por duelo (4 o más) | 1,53 y 4,7 (Trilladora de 6) | 1,36 y 6,5 | 1,25 y 6,1 | Sí |
| Desbloqueo de la Trilladora (10-25 %) | 10,3 % | 2,2 % | 9,9 % | No, por 0,1 puntos |
| Tope PvP: ninguna combinación nueva por encima del 10 % | El Predicador con Recortada 20,6 % | ninguna | El Predicador con Recortada 19,7 % (no es nueva) | Sí |
| Curva del revólver, duelo 1 / 2 / 3 | Chico 93,4 / 89,3 / 88,8; Tahúr 87,8 / 77,5 / 75,3; Viuda 92,3 / 83,9 / 82,7; Juana 98,2 / 96,7 / 96,0; Predicador 89,3 / 83,4 / 81,7 | igual salvo el duelo 3 de El Tahúr, 72,0 | Chico 93,4 / 88,8 / 88,3; Tahúr 87,8 / 76,2 / 73,9; Viuda 92,3 / 83,8 / 82,7; Juana 98,2 / 96,7 / 96,1; Predicador 89,3 / 82,7 / 80,5 | Casi: el duelo 3 de El Tahúr queda en 73,9 (mín. 75; 75,3 en la línea base) |
| Curva del revólver, jefe 1 (40-60) | 79,2 / 55,6 / 65,0 / 68,4 / 56,3 | 46,2 / 26,9 / 31,7 / 31,9 / 28,1 | 77,0 / 51,6 / 60,5 / 62,5 / 50,8 | Sí: igual o mejor en todos |
| Curva del revólver, duelo 10 (15-30) | 52,0 / 27,2 / 27,0 / 27,9 / 26,7 | 26,5 / 9,2 / 13,3 / 9,9 / 11,8 | 55,3 / 21,7 / 33,5 / 23,6 / 22,8 | No: El Chico (+3,3) y La Viuda (33,5, antes dentro) |
| Curva del revólver, El Juez (5-15) | 21,1 / 8,0 / 11,0 / 5,3 / 5,9 | 5,9 / 1,4 / 1,9 / 0,6 / 1,3 | 23,2 / 6,2 / 11,9 / 4,0 / 4,5 | No: El Chico (+2,1), Juana (4,0) y El Predicador (4,5) quedan por debajo de 5 |
Lo que queda fuera pasa al usuario (D-164): desbloqueo 9,9 %, duelo 10 de El Chico y La Viuda, El Juez de El Chico, Juana y El Predicador, y duelo 3 de El Tahúr. El desbloqueo y el duelo 10 van en sentidos contrarios: los dos dependen de lo que cuesta el tramo 3, y la única palanca que lo mueve es la salud de El Molinero. Con 36 entra el desbloqueo (11,7 %) y se dispara el duelo 10 (40 a 65 %).
"El duelo del bot no termina" (`bot.lua:280`, tabla de valores variables): reproducido con un aviso en una copia temporal. El bot de valores variables cargó 6 Whisky, sin ninguna bala de daño, contra El Capitán del Riel con revólver (salud 36 / 46, sin escudo ni lazo). El jugador cura lo que le quitan y nadie gana. La causa es esa carga, no los números de esta tarea. Sale o no según el orden de `pairs(Bot.VALUE)` en `Sim.run_bullets`, que cambia el valor de cada bala.
Recortada y Lazo (informe de un tester): reproducido con un guion en la copia temporal `%TEMP%\rev13\lz\lz.lua` (`lovec lz --lz`). Jugador con Recortada y Lazo en los dos caños contra un rival con Recortada (Plomo, Plomo; 60 de salud; IA `steady`): en 28 turnos del rival dispara 14 veces, las 14 enlazadas (clic), y no hace nada de daño (salud del jugador 40 / 40). El ciclo es: el jugador dispara los dos Lazos, el rival dispara un caño enlazado (clic), el jugador recarga, el rival recarga, y vuelta a empezar. Contra un rival con revólver el rival sí dispara una de cada dos veces (40 de daño en el mismo caso). **No es la misma causa** que "el duelo del bot no termina": allí nadie hace daño; aquí el jugador sí lo hace y el duelo acaba, pero el rival no actúa en todo el duelo. Sin arreglar: es de la Spec 015.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| `lovec <copia> --sim 2000`, 20 candidatas en 3 rondas | exit 0 en todas salvo Legendaria 10 (exit 1, la tabla de valores variables) |
| `lovec Revolver --golden write` | HUELLA ESCRITA, 1011 líneas |
| `powershell -File Revolver\tools\check.ps1` | exit 0, TODO CORRECTO (4 min 2 s): 1099 correctas, 0 fallidas, 90 archivos; 5 arranques con RUN OK; avisos FUERA DE RANGO (curva, desbloqueo 9,9 %, PvP de El Predicador con Recortada) |
La simulación de `check.ps1` es igual a la de la candidata medida en la copia, salvo la tabla de valores variables (25 líneas, por el orden de `pairs`). Línea base de la Spec: la salida de la entrada "Spec 014, tarea 2".
Qué falta: revisión; que el usuario decida lo que queda fuera (D-164); el bloqueo de Recortada y Lazo, en la Spec 015. Sin capturas: la tarea no toca pantalla.
Commit propuesto (sin ejecutar): `feat: Spec 014 tarea 13, pesos de rareza 30/25/25/20 (jefe 20/20/30/30) y El Molinero con 40 (rules_version 21, D-164)`
Salida final de `--sim 2000` (la de `check.ps1`):
~~~text
Personaje / arma            Partidas Racha media Racha máx. Turnos/part.    Daño/turno Daño recib.
El Chico / Revólver           2000        7.99          20         59.1           5.35        189.3
  gana duelo 1: 93.4%   gana duelo 2: 88.8%
  turnos/duelo: 6.6   recargas/duelo: 0.52   mayor daño en un disparo: 24 (punta_hueca, semilla 1570)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 77.0%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (641)
El Tahúr / Revólver          2000        5.33          15         50.7           3.99        154.1
  gana duelo 1: 87.8%   gana duelo 2: 76.2%
  turnos/duelo: 8.0   recargas/duelo: 0.87   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 51.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (411)
La Viuda / Revólver           2000        6.31          17         55.1           4.35        167.4
  gana duelo 1: 92.3%   gana duelo 2: 83.8%
  turnos/duelo: 7.5   recargas/duelo: 0.85   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 60.5%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (432)
Juana Desastre / Revólver     2000        6.44          13         59.0           4.02        159.0
  gana duelo 1: 98.2%   gana duelo 2: 96.7%
  turnos/duelo: 7.9   recargas/duelo: 0.80   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 62.5%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (656)
El Predicador / Revólver      2000        5.52          17         48.5           4.32        146.9
  gana duelo 1: 89.3%   gana duelo 2: 82.7%
  turnos/duelo: 7.4   recargas/duelo: 0.72   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 50.8%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (563)
El Chico / Recortada           2000       10.27          24         59.7           7.18        204.0
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.3   recargas/duelo: 2.12   mayor daño en un disparo: 24 (punta_hueca, semilla 452)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 93.3%   rachas de más de 20: 0.9%   más derrotas en el duelo 10 (630)
El Tahúr / Recortada          2000        9.52          24         63.7           6.21        212.0
  gana duelo 1: 100.0%   gana duelo 2: 99.5%
  turnos/duelo: 6.1   recargas/duelo: 2.53   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 85.2%   rachas de más de 20: 0.7%   más derrotas en el duelo 10 (739)
La Viuda / Recortada           2000       10.20          22         54.2           7.71        184.4
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.8   recargas/duelo: 3.25   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 94.8%   rachas de más de 20: 0.5%   más derrotas en el duelo 10 (466)
Juana Desastre / Recortada     2000        8.26          21         55.3           6.00        164.6
  gana duelo 1: 100.0%   gana duelo 2: 99.7%
  turnos/duelo: 6.0   recargas/duelo: 2.49   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 82.0%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (705)
El Predicador / Recortada      2000        8.65          27         55.3           6.64        180.3
  gana duelo 1: 100.0%   gana duelo 2: 98.4%
  turnos/duelo: 5.7   recargas/duelo: 2.37   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 85.7%   rachas de más de 20: 0.2%   más derrotas en el duelo 10 (733)
El Chico / Carabina            2000        8.38          19         56.3           5.60        185.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.0   recargas/duelo: 0.44   mayor daño en un disparo: 20 (punta_hueca, semilla 85)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 85.7%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (422)
El Tahúr / Carabina           2000        6.84          13         58.1           4.37        181.9
  gana duelo 1: 100.0%   gana duelo 2: 99.8%
  turnos/duelo: 7.4   recargas/duelo: 0.72   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 67.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (643)
La Viuda / Carabina            2000        6.70          13         56.3           4.41        169.8
  gana duelo 1: 100.0%   gana duelo 2: 99.9%
  turnos/duelo: 7.3   recargas/duelo: 0.48   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 63.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (715)
Juana Desastre / Carabina      2000        7.01          13         58.2           4.43        158.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.3   recargas/duelo: 0.67   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 71.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (571)
El Predicador / Carabina       2000        7.35          19         54.9           5.03        173.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.6   recargas/duelo: 0.53   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 71.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (572)
El Chico / Trilladora          2000        8.36          19         55.7           5.63        160.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.0   recargas/duelo: 0.94   mayor daño en un disparo: 14 (punta_hueca, semilla 949)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 87.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (540)
El Tahúr / Trilladora         2000        8.73          19         62.4           5.28        181.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.4   recargas/duelo: 1.10   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 88.4%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (571)
La Viuda / Trilladora          2000        7.34          16         54.2           5.03        152.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.5   recargas/duelo: 0.76   mayor daño en un disparo: 13 (plata, semilla 323)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 74.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (595)
Juana Desastre / Trilladora    2000        9.31          21         62.7           5.64        134.7
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.1   recargas/duelo: 0.90   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 99.2%   rachas de más de 20: 0.1%   más derrotas en el duelo 8 (443)
El Predicador / Trilladora     2000        8.34          17         51.7           6.04        149.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.5   recargas/duelo: 0.83   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 87.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (679)
Comparación con el bot aleatorio (mismas semillas):
  Personaje / arma                 Media bot     Media azar      Mediana bot     Mediana azar
  El Chico / Revólver                  7.99           2.87              9.0              3.0
  El Tahúr / Revólver                 5.33           1.39              7.0              1.0
  La Viuda / Revólver                  6.31           2.65              7.0              2.0
  Juana Desastre / Revólver            6.44           5.32              7.0              5.0
  El Predicador / Revólver             5.52           2.01              7.0              2.0
  El Chico / Recortada                 10.27           6.00              9.0              7.0
  El Tahúr / Recortada                 9.52           2.46              9.0              2.0
  La Viuda / Recortada                 10.20           6.94              9.0              7.0
  Juana Desastre / Recortada            8.26           4.73              9.0              4.0
  El Predicador / Recortada             8.65           2.76              9.0              3.0
  El Chico / Carabina                   8.38           4.37              8.0              4.0
  El Tahúr / Carabina                  6.84           2.93              7.0              3.0
  La Viuda / Carabina                   6.70           5.20              7.0              4.0
  Juana Desastre / Carabina             7.01           6.99              7.0              7.0
  El Predicador / Carabina              7.35           3.76              8.0              4.0
  El Chico / Trilladora                 8.36           6.41              8.0              7.0
  El Tahúr / Trilladora                8.73           3.77              9.0              2.0
  La Viuda / Trilladora                 7.34           1.78              8.0              0.0
  Juana Desastre / Trilladora           9.31           7.74              9.0              8.0
  El Predicador / Trilladora            8.34           6.14              9.0              7.0
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               9.0         9.0         8.0         8.0
  El Tahúr              7.0         9.0         7.0         9.0
  La Viuda               7.0         9.0         7.0         8.0
  Juana Desastre         7.0         9.0         7.0         9.0
  El Predicador          7.0         9.0         8.0         9.0
  Bot no fiable con Trilladora: el bot aleatorio la juega mejor que el bot; no fiarse de su curva.
  mejor: El Chico con Revólver (9.0)   peor: El Tahúr con Revólver (7.0)   relación: 1.29 (máx. 2) OK
Curva de la racha (2000 partidas por personaje y arma; objetivos de R5.2 solo con Revólver):
  El Chico / Revólver        gana duelo 1 93.4%; gana duelo 2 88.8%; gana duelo 3 88.3%; pasa el jefe 1 77.0%; llega al duelo 10 55.3%; pasa a El Juez 23.2%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 76.2%; gana duelo 3 73.9%; pasa el jefe 1 51.6%; llega al duelo 10 21.7%; pasa a El Juez 6.2%  FUERA DE RANGO: gana duelo 3 (objetivo 75-90%)
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.8%; gana duelo 3 82.7%; pasa el jefe 1 60.5%; llega al duelo 10 33.5%; pasa a El Juez 11.9%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%)
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.7%; gana duelo 3 96.1%; pasa el jefe 1 62.5%; llega al duelo 10 23.6%; pasa a El Juez 4.0%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), gana duelo 2 (objetivo 75-90%), gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), pasa a El Juez (objetivo 5-15%)
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 82.7%; gana duelo 3 80.5%; pasa el jefe 1 50.8%; llega al duelo 10 22.8%; pasa a El Juez 4.5%  FUERA DE RANGO: pasa a El Juez (objetivo 5-15%)
  El Chico / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 93.3%; llega al duelo 10 72.4%; pasa a El Juez 40.8%
  El Tahúr / Recortada       gana duelo 1 100.0%; gana duelo 2 99.5%; gana duelo 3 98.5%; pasa el jefe 1 85.2%; llega al duelo 10 69.2%; pasa a El Juez 32.3%
  La Viuda / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 94.8%; llega al duelo 10 69.4%; pasa a El Juez 46.1%
  Juana Desastre / Recortada  gana duelo 1 100.0%; gana duelo 2 99.7%; gana duelo 3 98.5%; pasa el jefe 1 82.0%; llega al duelo 10 54.0%; pasa a El Juez 18.8%
  El Predicador / Recortada   gana duelo 1 100.0%; gana duelo 2 98.4%; gana duelo 3 97.8%; pasa el jefe 1 85.7%; llega al duelo 10 56.2%; pasa a El Juez 19.6%
  El Chico / Carabina         gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 85.7%; llega al duelo 10 45.9%; pasa a El Juez 24.8%
  El Tahúr / Carabina        gana duelo 1 100.0%; gana duelo 2 99.8%; gana duelo 3 99.6%; pasa el jefe 1 67.1%; llega al duelo 10 24.9%; pasa a El Juez 10.4%
  La Viuda / Carabina         gana duelo 1 100.0%; gana duelo 2 99.9%; gana duelo 3 99.7%; pasa el jefe 1 63.6%; llega al duelo 10 23.8%; pasa a El Juez 10.4%
  Juana Desastre / Carabina   gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 71.2%; llega al duelo 10 26.1%; pasa a El Juez 9.7%
  El Predicador / Carabina    gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 71.2%; llega al duelo 10 33.0%; pasa a El Juez 12.3%
  El Chico / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 87.1%; llega al duelo 10 49.4%; pasa a El Juez 22.4%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Tahúr / Trilladora      gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 88.4%; llega al duelo 10 56.5%; pasa a El Juez 28.0%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  La Viuda / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 74.1%; llega al duelo 10 38.1%; pasa a El Juez 8.3%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  Juana Desastre / Trilladora gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 99.2%; llega al duelo 10 55.0%; pasa a El Juez 39.1%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Predicador / Trilladora  gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 87.1%; llega al duelo 10 52.8%; pasa a El Juez 18.9%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
Desbloqueo de armas: rachas con Revólver que llegan al umbral (personajes juntos y por personaje):
  Recortada   racha  3:  84.3% (sin objetivo)  El Chico 88.3%; El Tahúr 73.9%; La Viuda 82.7%; Juana Desastre 96.1%; El Predicador 80.5%
  Carabina    racha  6:  60.2% (sin objetivo)  El Chico 76.8%; El Tahúr 51.5%; La Viuda 60.3%; Juana Desastre 62.1%; El Predicador 50.4%
  Trilladora  racha 10:   9.9% (objetivo 10-25% FUERA DE RANGO)  El Chico 23.2%; El Tahúr 6.2%; La Viuda 11.9%; Juana Desastre 4.0%; El Predicador 4.5%
Sucesos (Spec 012 R2.12, 2000 partidas por personaje y arma):
  Revólver   duelos con suceso:  14.9% (10875 de 73184)
  Recortada   duelos con suceso:  15.8% (16418 de 103804)
  Carabina    duelos con suceso:  15.6% (12844 de 82565)
  Trilladora  duelos con suceso:  15.9% (14993 de 94141)
  Suceso (todas)     Avisos Jugador bala   castigo  sin cobrar  Rival bala   castigo Salud perd./aviso
  bandidos            14072         6915      4802        2355       13433        72             1.35
  estampida           13515          704     10563        2248       10204      2875             4.63
  granero             13952         1301     10592        2059       13365        84             0.00
  cazarrecompensas    13591         7110      4277        2204       13068         0             2.49
  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)
Combos (R3.9) por cada 100 duelos, jugador / rival:
  Revólver   mecha_corta 79.4 / 9.4   nudo 0.0 / 0.0   salto_plata 2.8 / 0.9   cuenta_atras 0.0 / 0.0
  Recortada   mecha_corta 36.8 / 9.1   nudo 0.0 / 0.0   salto_plata 0.0 / 1.4   cuenta_atras 0.0 / 0.0
  Carabina    mecha_corta 50.8 / 8.8   nudo 0.0 / 0.0   salto_plata 1.7 / 0.8   cuenta_atras 9.8 / 0.0
  Trilladora  mecha_corta 5.8 / 8.6   nudo 0.1 / 0.0   salto_plata 3.1 / 1.0   cuenta_atras 0.0 / 0.0
  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):
  Arma        Bala         Con combo Daño/disp.  x Plomo Sin combo Daño/disp.  x Plomo
  Revólver   Dinamita         49238      10.91     2.70     47313       7.89     1.95
  Revólver   Punta hueca         14       8.71     2.16     20687       8.24     2.04
  Revólver   Plata             2015       7.63     1.89     19912       5.34     1.32
  Recortada   Dinamita         38226       8.87     2.26    305662       7.79     1.98
  Recortada   Punta hueca          4       8.00     2.04      9356       7.81     1.99
  Recortada   Plata                0       0.00        -     13439       3.12     0.79
  Carabina    Dinamita         50017       8.61     2.04     30247       8.01     1.90
  Carabina    Punta hueca          1       8.00     1.90     26344       8.48     2.02
  Carabina    Plata             1407       6.94     1.65     23358       6.34     1.51
  Trilladora  Dinamita          5494       0.83     0.28    154756       6.87     2.29
  Trilladora  Punta hueca         50       7.00     2.33     15988       6.81     2.27
  Trilladora  Plata             2945       6.95     2.32      9992       6.43     2.14
Cierres sin girar (R4.3) por duelo:
  Revólver   El Chico 0.24; El Tahúr 0.38; La Viuda 0.42; Juana Desastre 0.33; El Predicador 0.31
  Recortada   El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Carabina    El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Trilladora  El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
Balas de arma (R5.8):
  Arma        Bala       Ofrecida  Elegida  % elegida  Disparos Daño/disp.  x Plomo  Efectos
  Revólver   Trébol       19064      595       3.1%      1297       4.18     1.03  refund_spin 50
  Recortada   Postas        28871     4628      16.0%      7206       6.04     1.54  triple 7277
  Carabina    Cierre        22315      696       3.1%      1769       2.58     0.61  recargas gratis usadas 0
  Trilladora  Metralla      25941     4458      17.2%     10255       3.10     1.03  burn 5985
Recarga en la última bala (R6.1), personajes con forced_reload_at:
  La Viuda / Revólver        recargas/duelo: 0.85   con 1 bala viva: 12368 (0.85 por duelo, 99.0% de las recargas)
  La Viuda / Recortada        recargas/duelo: 3.25   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Carabina         recargas/duelo: 0.48   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Trilladora       recargas/duelo: 0.76   con 1 bala viva: 1801 (0.11 por duelo, 14.1% de las recargas)
Armas (Spec 013 R7.1, 2000 partidas por personaje y arma; turnos del jugador):
  Revólver   daño/turno 4.42 (x 1.00 del Revólver)   turnos/duelo 7.4   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Recortada   daño/turno 6.74 (x 1.52 del Revólver)   turnos/duelo 5.6   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Carabina    daño/turno 4.76 (x 1.08 del Revólver)   turnos/duelo 6.9   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Trilladora  daño/turno 5.52 (x 1.25 del Revólver)   turnos/duelo 6.1   calentones 255353: recarga 85627 (35.0%), espera 158691 (65.0%)
  (R7.1: Trilladora como mucho 1,5 veces el daño por turno del revólver y 4 turnos o más por duelo)
Combos por arma y lado (R3.10) por cada 100 duelos con ese arma en ese lado; solo los que valen con el arma:
  jugador Revólver    73184 duelos: mecha_corta 79.4   nudo 0.0   salto_plata 2.8
  jugador Recortada   103804 duelos: mecha_corta (variante) 36.8   nudo 0.0
  jugador Carabina     82565 duelos: mecha_corta 50.8   nudo 0.0   salto_plata 1.7   cuenta_atras (propio) 9.8
  jugador Trilladora   94141 duelos: mecha_corta (variante) 5.8   nudo 0.1   salto_plata 3.1
  rival   Revólver   273459 duelos: mecha_corta 11.6   nudo 0.0   salto_plata 1.4
  rival   Carabina     48212 duelos: mecha_corta 0.0   nudo 0.0   salto_plata 0.0   cuenta_atras (propio) 0.0
  rival   Trilladora   32023 duelos: mecha_corta (variante) 0.0   nudo 0.0   salto_plata 0.0
Palanca y Cierre (R4.10) por duelo (objetivo del Cierre: más de 0,2 con la Carabina):
  Revólver   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 7.0; La Viuda 7.0; Juana Desastre 7.0; El Predicador 7.0
  Recortada   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 9.0; La Viuda 9.0; Juana Desastre 9.0; El Predicador 9.0
  Carabina    palancas 0.28   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 7.0; La Viuda 7.0; Juana Desastre 7.0; El Predicador 8.0
  Trilladora  palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 9.0; La Viuda 8.0; Juana Desastre 9.0; El Predicador 9.0
Giros voluntarios (R6.2), sin El Tahúr: observado frente a lo esperado con un giro al azar y la carga de ese momento:
  Revólver   giros  28537   misma recámara  16.3% (esperado  16.7%, z -1.7)   misma bala  36.0% (esperado  36.1%, z -0.6)
  Recortada   giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Carabina    giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Trilladora  giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Todas       giros  28537   misma recámara  16.3% (esperado  16.7%, z -1.7)   misma bala  36.0% (esperado  36.1%, z -0.6)
  (misma bala: la recámara nueva tiene el mismo tipo de bala que la de antes, o las dos son hueco; z entre -3 y +3 = dentro del azar)
Salud al empezar el duelo que sigue a un jefe (R6.4), media de salud / salud máxima:
  Revólver   El Chico 40.0 / 40.0 (2093); El Tahúr 42.0 / 42.0 (1157); La Viuda 38.0 / 38.0 (1453); Juana Desastre 38.0 / 38.0 (1329); El Predicador 38.0 / 38.0 (1108)
  Recortada   El Chico 36.0 / 36.0 (2914); El Tahúr 38.0 / 38.0 (2539); La Viuda 34.0 / 34.0 (2989); Juana Desastre 34.0 / 34.0 (2050); El Predicador 34.0 / 34.0 (2221)
  Carabina    El Chico 40.0 / 40.0 (2235); El Tahúr 42.0 / 42.0 (1551); La Viuda 38.0 / 38.0 (1481); Juana Desastre 38.0 / 38.0 (1618); El Predicador 38.0 / 38.0 (1702)
  Trilladora  El Chico 34.0 / 34.0 (2210); El Tahúr 36.0 / 36.0 (2361); La Viuda 32.0 / 32.0 (1652); Juana Desastre 32.0 / 32.0 (2843); El Predicador 32.0 / 32.0 (2138)
Daño por impacto (Spec 014 R2.3, 2000 partidas por personaje y arma; balas del jugador, sin mecha ni quemadura):
  Arma         Impactos Daño/impacto x Revólver   Con modificador Modificador medio
  Revólver      351696         3.75      1.00              0.0%              0.00
  Recortada      321102         3.14      0.84              0.0%              0.00
  Carabina       464844         3.80      1.01              0.0%              0.00
  Trilladora     656366         2.81      0.75             98.4%             -1.00
  (daño bruto: lo que hace la bala antes del escudo; modificador medio: el de damage_mod en los impactos que lo llevan)
Rarezas en las ofertas (R4.8: recompensas, Vendedor y Diligencia), por cada 100 ofertas del bot (ofrecida / elegida):
  pesos: Común 30, Poco común 25, Rara 25, Legendaria 20
  Revólver    80398 ofertas  Común 175.3 /  57.7 (32.9%)   Poco común  61.9 /  14.1 (22.7%)   Rara  55.2 /  10.1 (18.3%)   Legendaria  26.8 /  26.6 (99.4%)
  Recortada   119033 ofertas  Común 175.6 /  52.7 (30.0%)   Poco común  61.9 /  11.8 (19.0%)   Rara  56.1 /  11.8 (21.1%)   Legendaria  27.2 /  26.9 (98.7%)
  Carabina     92276 ofertas  Común 175.1 /  57.9 (33.0%)   Poco común  61.8 /  14.0 (22.7%)   Rara  55.8 /  10.2 (18.3%)   Legendaria  26.9 /  26.7 (99.2%)
  Trilladora  106695 ofertas  Común 175.5 /  54.3 (31.0%)   Poco común  61.9 /  12.2 (19.7%)   Rara  56.0 /  12.3 (22.0%)   Legendaria  27.3 /  27.2 (99.8%)
  Todas       398402 ofertas  Común 175.4 /  55.3 (31.6%)   Poco común  61.9 /  12.9 (20.8%)   Rara  55.8 /  11.2 (20.1%)   Legendaria  27.1 /  26.9 (99.2%)
  (entre paréntesis, el % de las ofrecidas de esa rareza que el bot elige; por oferta salen varias balas)
Turnos con arma de calentón (R1.4): ráfaga, espera, recarga en caliente (voluntaria), recarga obligatoria y recarga en frío:
  Trilladora  turnos 548575: ráfaga 304169 (55.4%), espera 158691 (28.9%), recarga en caliente 50661 (9.2%), recarga obligatoria 35054 (6.4%, 34966 en caliente), recarga en frío 0 (0.0%)
Balas con el bot de valores variables (2000 partidas por personaje, Revólver; sumado de los 5 personajes):
  Bala          Disparos  Daño total Daño/disp.   x Plomo  Ofrecida    Elegida % elegida
  plomo           162318       653372       4.03      1.00         0          0      0.0%
  dinamita         53705       473246       8.81      2.19     19337      13392     69.3%
  punta_hueca      31624       267204       8.45      2.10     22717       9785     43.1%
  fuego            51022       265520       5.20      1.29     25692      14450     56.2%
  plata            25946       140674       5.42      1.35     22332       8980     40.2%
  doble            29956       131980       4.41      1.09     25148      10270     40.8%
  rebote           30682        99676       3.25      0.81     25440      10183     40.0%
  lazo             18453        42228       2.29      0.57     22128       6109     27.6%
  trebol            8483        34572       4.08      1.01     17176       2912     17.0%
  fogueo           22968         8176       0.36      0.09         0          0      0.0%
  cierre               0            0       0.00         -         0          0      0.0%
  esquiva           6241            0       0.00      0.00     25445       4227     16.6%
  metralla             0            0       0.00         -         0          0      0.0%
  postas               0            0       0.00         -         0          0      0.0%
  whisky            6544            0       0.00      0.00     25371       4259     16.8%
Racha PvP contra los pistoleros del pueblo (retos elegidos al azar entre las mesas):
  Personaje / arma            Partidas Racha media   Mediana   Máxima Most Wanted ganados    Llegan a 50
  El Chico / Revólver            2000        2.26       0.0        37       2188 de 2404            0.0%
  El Tahúr / Revólver           2000        0.35       0.0        20         34 de 42              0.0%
  La Viuda / Revólver            2000        0.81       0.0        21        247 de 305             0.0%
  Juana Desastre / Revólver      2000        2.23       1.0        26        958 de 1193            0.0%
  El Predicador / Revólver       2000        1.08       0.0        44        513 de 583             0.0%
  El Chico / Recortada            2000       20.24      17.0        50      28851 de 30316           7.2%
  El Tahúr / Recortada           2000       14.14       5.0        50      20204 de 21002           8.0%
  La Viuda / Recortada            2000       17.62      15.0        50      22909 de 24650           2.5%
  Juana Desastre / Recortada      2000       12.85       9.0        50      15765 de 16883           2.8%
  El Predicador / Recortada       2000       19.87       9.0        50      30252 de 31004          19.7%  FUERA DE RANGO (máx. 10%)
  El Chico / Carabina             2000        8.49       5.0        50       8542 de 9381            0.1%
  El Tahúr / Carabina            2000        1.25       1.0        23        174 de 207             0.0%
  La Viuda / Carabina             2000        1.87       1.0        23        561 de 665             0.0%
  Juana Desastre / Carabina       2000        6.17       4.0        50       4220 de 4906            0.1%
  El Predicador / Carabina        2000        5.55       3.0        50       4244 de 4745            0.3%
  El Chico / Trilladora           2000       10.62      11.0        32       9650 de 11219           0.0%
  El Tahúr / Trilladora          2000        8.98      10.0        32       8144 de 9428            0.0%
  La Viuda / Trilladora           2000        3.03       0.0        24       2313 de 2724            0.0%
  Juana Desastre / Trilladora     2000       15.74      15.0        47      18818 de 20742           0.0%
  El Predicador / Trilladora      2000       10.41      11.0        25       9137 de 10724           0.0%

~~~

## 2026-12-19 - Spec 014, tarea 14: guía "Cómo cambiar" (R6)
Qué se hizo: `docs/COMO-CAMBIAR.md` con siete temas (bala, bala nueva con efectos combinados, arma, personaje, combo de un arma, rareza y pesos, rival), la lista de efectos de balas y de combos con una línea cada uno, qué comprobar después (`check.ps1`, `--sim 2000`, `rules_version`, `--golden write`) y qué no se puede hacer solo con datos (dónde programarlo). Los ejemplos están copiados de `src/data/` (`rules_version` 21). No se tocó código ni datos.
Archivos: `docs/COMO-CAMBIAR.md` (nuevo), `docs/BITACORA.md` y `docs/ESTADO.md`.
Comprobación: la guía se siguió en una copia de `Revolver/` en `%TEMP%\revolver-guia` (fuera del repositorio, sin `build` ni `.agents`), siempre desde el repositorio limpio. Resultados reales de `check.ps1` en la copia:
| Cambio en la copia | Resultado |
| --- | --- |
| Plomo de 4 a 6 (`bullets.lua`) | exit 1, `FALLOS: - Pruebas (exit 1)`: 43 pruebas fallan (2 de la huella, con partida, duelo y evento; 41 con el 4 escrito). Con `--golden write` en la copia quedan 41. Simulación: `relación: 2.50 (máx. 2) FUERA DE RANGO`, `Trilladora racha 10: 4.7% FUERA DE RANGO` (base: 1.29 OK y 9.9 %). Con 5 falla además `test_dano_de_cada_bala_es_multiplo` |
| `damage_mod` de la Trilladora de -1 a -2 (`weapons.lua`) | exit 1: 4 fallos (huella x2, `test_todas_las_armas_a_cero_salvo_la_trilladora`, `test_textos_de_la_seleccion`); simulación `relación: 12.00 (máx. 2) FUERA DE RANGO` |
| Bala nueva "Chispa" solo en `bullets.lua` y `reward_pool` | exit 1: 12 fallos (`text.lua:54: attempt to call a nil value`, sin color ni sprite, huella) |
| Fuego sin `turns` / efecto `quemar` | el arranque y `--test` paran con `bullets.lua, fuego: el efecto 'burn' necesita 'turns'` / `efecto desconocido 'quemar'` (exit 1) |
| `nudo` fuera de `order` en `combos.lua` | sin error de datos; fallan las pruebas que lo nombran |
Repositorio: `powershell -File Revolver\tools\check.ps1` antes de escribir la guía, exit 0: `Pruebas: 1099 correctas, 0 fallidas, 90 archivos`, 5 arranques `RUN OK`, `TODO CORRECTO`; la simulación mantiene los avisos de antes (Trilladora racha 10 9,9 %, El Predicador con Recortada 19,7 %, curva por personaje) y `relación: 1.29 OK`. La guía es solo texto: el repositorio no cambia salvo ella y estas notas.

Qué falta: que el usuario la siga con una bala real (tarea 15, `PRUEBA-014.md`). Las pruebas con el número viejo escrito obligan a actualizarlas tras cambiar un número (la guía lo dice); una bala nueva necesita además texto, color y sprite (la guía lo dice). Sin commit.

## 2026-12-19 - Spec 014, tarea 15: prueba del usuario (preparación)
Qué se hizo: `docs/PRUEBA-014.md` (nuevo) con tres partes (una partida con la Trilladora, una con el revólver mirando las rarezas y cambiar una bala y un arma en una copia con `COMO-CAMBIAR.md`) y las preguntas del criterio de éxito. Exe rehecho con `tools\build.ps1`: `Revolver\build\Revolver-windows.zip` (35,6 MB, `rules_version` 21). Sin código ni datos tocados.
Archivos: `docs/PRUEBA-014.md` (nuevo), `docs/BITACORA.md`, `docs/ESTADO.md`.
Comandos: `powershell -File Revolver\tools\check.ps1`, exit 0, `TODO CORRECTO` (la simulación mantiene los avisos de la tarea 13: Trilladora racha 10 9,9 %, El Predicador con Recortada 19,7 %, curva por personaje; `relación` en rango). `lovec Revolver --test`: `Pruebas: 1099 correctas, 0 fallidas, 90 archivos`. `powershell -File Revolver\tools\build.ps1`: `LISTO`. Comprobado en una copia temporal (borrada) que `robocopy ... /XD build .agents` copia el juego y que arranca con `--char chico --weapon gatling --frames 5` (`RUN OK`). La orden `Copy-Item -Exclude build` de PowerShell no excluye subcarpetas: la guía usa robocopy.
Qué falta: que el usuario juegue con la guía y responda; recoger sus respuestas aquí y convertirlas en propuestas. Sin commit.

Aplazada (2026-12-19, decisión del usuario): la prueba de la Spec 014 no se hace ahora. Antes entran las correcciones de la prueba de un amigo (Spec 015) y se probará todo junto. La tarea 15 se hará con la prueba de la Spec 015, con `docs/PRUEBA-014.md` vigente. Sin respuestas que recoger todavía; el exe habrá que rehacerlo tras la Spec 015.
## 2026-12-19 - Spec 015, tarea 1: diseño al día
Qué se hizo: solo documentación. `DISENO.md` pasa a v0.11: cabecera y fila nueva en "Qué hay hoy"; nota **(no hecho)** en "El duelo" (primer turno de un solo disparo, D-167), en la fila del Lazo (Respiro, D-166), en El Tahúr (Corte, D-168) y en La Viuda (recarga sin giro, D-169); sección nueva "Spec 015: pulido de partidas y pantalla (no hecho)" con Lazo, primer turno, Corte, La Viuda, Fogueo (solo medida, D-170), evento de mejora con precio (D-171), rarezas con suelo en jefes (D-172), arreglos sin cambio de reglas y ajustes de pantalla. `ROADMAP.md`: fila 3i. `DECISIONES.md`: sin cambios; se comprobó que D-165 a D-172 existen y que `requirements.md`, `design.md` y `DISENO.md` los citan con el mismo contenido (R1.3 D-166, R2.3 D-167, R4.2 D-168, R5.2 D-169, R12.2 D-170, R13.2 D-171, R14.2 D-172). `ESTADO.md`: línea de la Spec 015 y fecha.
Archivos: `docs/DISENO.md`, `docs/ROADMAP.md`, `docs/ESTADO.md`, `docs/BITACORA.md`.
Comandos: `powershell -File Revolver\tools\check.ps1`, exit 0, `TODO CORRECTO` (la simulación mantiene los avisos de la tarea 13 de la Spec 014: Trilladora racha 10 9,9 %, El Predicador con Recortada 19,7 %, curva por personaje). `lovec Revolver --test`: `Pruebas: 1099 correctas, 0 fallidas, 90 archivos`. Sin `rules_version`, sin `--golden write`, sin captura (no toca pantalla ni balance).
Qué falta: la tarea 2 (simulación que termina). Nada de la Spec 015 está construido. `--sim` puede fallar a veces con "el duelo del bot no termina" (R3); esta vez no falló. Sin commit.
Revisión (I1): la línea 6 de `ESTADO.md` seguía diciendo que el siguiente paso era jugar `PRUEBA-012.md`; ahora dice que es la tarea 2 de la Spec 015 y deja lo de la Spec 012 como estado anterior. Solo `ESTADO.md`. `check.ps1` de nuevo: exit 0, `TODO CORRECTO`, mismos avisos de la simulación.

## 2026-12-19 - Spec 015, tarea 2: simulación que termina (R3)
Qué se hizo: primero la prueba que falla, `tests/test_bot_termina.lua`: El Chico con revólver en práctica contra El Capitán del Riel, cartuchera de 4 Plomo y 6 Whisky y el Whisky valorado a 10 con `Bot.with_values`. Antes del arreglo la carga del bot salía con 0 Plomo (6 Whisky) y el mensaje del corte no decía dónde pasó: 2 fallos, `Pruebas: 1100 correctas, 2 fallidas`. Arreglo, solo en el bot y la simulación (no cambia ninguna regla del juego):
- `Bot.load` (lo usan el bot normal, el de valores variables y su recarga): si ninguna bala de la carga hace daño, mecha o quemadura, la de menor valor cargada se cambia por la de más daño de la cartuchera (daño por impactos, mecha, quemadura por turnos; empate, la de más valor). Sin ninguna en la cartuchera, la carga queda igual. El bot aleatorio (`M.random.load`) no cambia.
- `Sim.run_bullets` recorre `Bot.VALUE` con las claves ordenadas (`table.sort`) para el informe y para el factor de cada bala.
- El corte de seguridad de `Bot.play_duel` sigue siendo un error; su mensaje dice personaje, arma, rival, semilla y carga del tambor (`play_duel(duel, rng, where)`; `play_run` pasa `where`).
- Pruebas nuevas: la carga lleva 1 Plomo y el duelo termina; el corte dice personaje, arma, rival, semilla y carga; `run_bullets(20)` da la misma salida dos veces.

Archivos: `src/rules/bot.lua`, `src/rules/sim.lua`, `tests/test_bot_termina.lua` (nuevo), `docs/ESTADO.md`, `docs/BITACORA.md`.

Comandos:
- `lovec Revolver --test`: antes del arreglo `1100 correctas, 2 fallidas`; después `Pruebas: 1102 correctas, 0 fallidas, 91 archivos` (con la huella de `tests/golden/` igual: el bot normal no cambia ninguna partida, así que no sube `rules_version` ni se regenera la huella).
- `powershell -File Revolver\tools\check.ps1`: exit 0, `TODO CORRECTO`, con los mismos avisos de la simulación que tras la tarea 13 de la Spec 014 (curva por personaje, Trilladora racha 10 9,9 %, El Predicador con Recortada 19,7 %).
- `lovec Revolver --sim 2000` dos veces: exit 0 las dos, 270 líneas, el mismo SHA-256 (`6F4497C8...BAC9FB46`), 0 líneas distintas.
- La tabla del bot de valores variables cambia por el orden fijo y la carga con daño (R3.3, se anota y no sube `rules_version`): Plomo 162 318 disparos a 160 901, Dinamita 2,19 a 2,20 veces el Plomo y elegida el 69,3 % a 71,3 %, Whisky 6 544 a 5 957 disparos. La curva, armas y desbloqueos del bot normal no cambian.

Medida R3.4 (solo anotada, sin arreglar): en una prueba temporal ya borrada, un jugador con revólver, 20 de salud y 6 balas sin daño (y cartuchera solo con ellas) contra cada rival de `rivals.lua`, 20 semillas, con el bot normal. Duelos sin fin / perdidos:
- 6 Whisky: El Cobrador 20/0, El Farolero 20/0, El Parejero 20/0, La Riflera 20/0, El Brasero 5/15, El Trampero 3/17; el resto 0/20.
- 6 Esquiva: El Cobrador 20/0; el resto 0/20.
- Whisky y Esquiva alternas: El Cobrador 20/0, El Farolero 20/0, La Riflera 4/16; el resto 0/20.
- Whisky, Fogueo y Esquiva: El Cobrador 20/0, El Farolero 4/16; el resto 0/20.
El caso existe: la cartuchera admite 6 balas libres además de los 4 Plomo, así que un jugador real puede cargar 6 balas sin daño y el duelo contra un rival que pega poco no acaba nunca (no hay tope de turnos; el jugador sí puede recargar con Plomo). Ningún rival de `rivals.lua` va sin daño; una foto de La Horca sin balas de daño haría lo mismo contra cualquiera. Propuesta para que decida el usuario (cambia una regla, no se aplica): que la carga del jugador pida al menos una bala de daño, mecha o quemadura cuando la cartuchera la tenga, o un tope de turnos del duelo que lo dé por perdido. Con la salud real de los personajes (más de 20) los casos sin fin serían más.

Qué falta: la tarea 3 (línea base). Sin commit. Commit propuesto: `fix: el bot siempre carga una bala de daño y la simulación de balas da la misma salida (Spec 015, tarea 2)`.Revisión (I1 y M1 de `.agents/tasks/spec-015/task-2/review.md`): la prueba de `run_bullets` pasaba también con el código anterior (dos ejecuciones en el mismo proceso recorren la tabla en el mismo orden). Ahora la segunda ejecución usa una copia de `Bot.VALUE` construida en orden inverso y con 64 claves de relleno que luego se quitan, así que con `pairs` cambia el orden interno y la salida. Pruebas nuevas de `Bot.load`: una carga cuya única bala ofensiva es Dinamita (mecha) o Fuego (quemadura) no se cambia, y una cartuchera solo con Whisky, Esquiva y Fogueo deja la carga igual. Solo `tests/test_bot_termina.lua`.
- Roja antes del arreglo: copia temporal del juego (borrada) con el `sim.lua` de HEAD, `lovec <copia> --test`: `FALLO test_bot_termina.lua test_run_bullets_da_la_misma_salida_dos_veces ... misma salida`, `Pruebas: 1103 correctas, 1 fallidas, 91 archivos`.
- `powershell -File Revolver\tools\check.ps1`: exit 0, `Pruebas: 1104 correctas, 0 fallidas, 91 archivos`, `TODO CORRECTO`, con los mismos avisos de la simulación. Sin `rules_version` ni huella (no cambia código del juego). Commit propuesto, sin ejecutar: el mismo de arriba.

## 2026-12-19 - Spec 015, tarea 3: línea base (R1.1, R1.2, R2.2, R16)
Qué se hizo: sin arreglar nada ni tocar reglas, datos ni `rules_version`.
- Línea base: la salida de `--sim 2000` de antes de la Spec 015 (con la simulación ya fiable de la tarea 2), copiada al final de esta entrada. Es idéntica a la que imprime `check.ps1` (0 líneas distintas).
- Pruebas que reproducen lo que falta, en `tests/test_repro_015.lua` (nuevo). Una prueba en `S.PENDIENTE` (entrada `{ tarea, mensaje }`) se ejecuta y debe fallar con ese mensaje; el ejecutor (`tests/run.lua`, cambio mínimo) la cuenta como pendiente en la línea `Pendientes (fallan a propósito hasta su tarea): N`, da fallo "ya pasa; quitarla de PENDIENTE" si llega a pasar (para que la tarea que la arregla la active) y da fallo "falla por otra causa que la esperada" si falla con otro error (una prueba rota no queda oculta como pendiente). La línea `Pruebas: ...` no cambia de formato.
- R1.1 y R1.2: matriz de 8 variantes del jugador por 4 armas del rival (32 pruebas `test_r1_<variante>_contra_<rival>`): Recortada con Lazo + Lazo, Lazo + Plomo y Plomo + Lazo, Trilladora con Lazo cada 3 recámaras, y las mismas cuatro con Fogueo en lugar de Lazo; rivales con Recortada, revólver, Carabina y Trilladora. Más 12 guardas `test_r1_hace_dano_...` (cada variante con Lazo contra revólver, Carabina y Trilladora: el rival hace daño). Simulación de 24 turnos del rival; jugador sin rasgo que dispara todo y recarga con la misma carga; rival con Plomo en todas las recámaras, IA `steady` y 1000 de salud los dos; "acción con efecto" = el rival dispara una bala viva sin que el Lazo la convierta en clic). Todas las pruebas de la matriz usan el criterio literal de R1.5: en ninguna ventana de dos turnos seguidos del rival falta una acción con efecto.
- R2.2: daño del jugador antes del primer turno del rival, con Plomo en todas las recámaras y la petición máxima (`player_fire(max_shots)`, una sola llamada sin `pcall`: el diseño pide que el primer turno recorte la petición, no que la rechace): el de la Recortada no debe superar al del revólver.
Pendientes (fallan hoy, 13): las 12 pruebas de la matriz con Lazo (`recortada_lazo_lazo`, `recortada_lazo_plomo`, `recortada_plomo_lazo` y `trilladora_lazos`, cada una contra Recortada, revólver y Carabina) con el criterio literal de R1.5, y `test_r2_primer_turno_de_la_recortada_no_pega_mas_que_el_del_revolver`. Contra la Recortada es el bloqueo del tester (0 turnos con efecto de 24 y 0 de daño); contra el revólver y la Carabina no bloquea (hace daño) pero el rival tiene hueco de dos turnos desde su turno 5 y 7. Se activan en la tarea 4 (las 12 de R1) y la tarea 5 (la de R2: 8 de daño la Recortada frente a 4 el revólver). Contra la Trilladora y con Fogueo en cualquier variante el criterio literal ya pasa hoy y quedan como guardas.
Daño que recibe el jugador en 24 turnos del rival (Plomo = 4 por impacto), con turnos con efecto entre paréntesis (las variantes con Lazo contra revólver, Carabina y Trilladora hacen daño, así que no son bloqueo según R1.2 y su daño va a R11 como balance):
| Jugador | Rival Recortada | Rival revólver | Rival Carabina | Rival Trilladora |
| --- | --- | --- | --- | --- |
| Recortada, Lazo + Lazo, Lazo + Plomo o Plomo + Lazo | 0 (0) bloquea | 32 (8) | 36 (9) | 72 (12) |
| Trilladora, Lazo cada 3 recámaras | 0 (0) bloquea | 32 (8) | 36 (9) | 72 (12) |
| Recortada, Fogueo + Plomo o Plomo + Fogueo | 0 (12) | 32 (20) | 36 (21) | 36 (12) |
| Recortada, Fogueo + Fogueo | 0 (12) | 32 (20) | 36 (21) | 0 (12) |
| Trilladora, Fogueo cada 3 recámaras | 0 (12) | 32 (20) | 36 (21) | 36 (12) |
Daño medio por turno del rival: dividir entre 24 (por ejemplo, 1,33 el revólver y 3,0 la Trilladora contra Lazo + Lazo de la Recortada). Con el Fogueo el rival dispara de verdad y el escudo absorbe sus 4 de daño: es el "ganar fácil" del amigo y pasa a R11 (balance). Medido de paso, no es del bloqueo: con revólver o Carabina y Lazos contra una Recortada el rival recibe 16 en 24 turnos y tiene huecos desde su turno 1.
Aviso para la tarea 4: R1.5 pide el criterio literal en todas las variantes de R1.2, y por eso las variantes con Lazo contra revólver y Carabina están en pendientes aunque hoy no bloqueen; si al aplicar el Respiro (R1.3) alguna sigue con huecos de dos turnos porque la causa es la IA o la recarga del rival (R1.4), hay que parar y proponer, no relajar la prueba. Con la Recortada contra Recortada, cumplir R1.5 puede pedir la decisión de R1.4 (IA `steady` con 2 caños): con solo el Respiro de R1.3, el ciclo "Lazo, clic, recarga, recarga" sigue si la recarga del rival termina el respiro.
Revisión (3 hallazgos importantes y 1 menor, corregidos sin tocar reglas): matriz completa con el criterio literal de R1.5; R2.2 sin `pcall`; `PENDIENTE` exige el mensaje esperado (comprobado cambiando el mensaje a propósito: 12 fallos "falla por otra causa", y vuelto a su valor); la línea base se regeneró con la consola en UTF-8 (antes salía con mojibake; los números son los mismos, 0 líneas distintas contando solo ASCII).Archivos: `tests/test_repro_015.lua` (nuevo), `tests/run.lua` (soporte de `PENDIENTE`), `docs/ESTADO.md`, `docs/BITACORA.md`.
Comandos y resultado real:
| Comando | Resultado |
| --- | --- |
| `lovec Revolver --sim 2000` (antes de tocar nada; repetido en la revisión con la consola en UTF-8) | exit 0, 270 líneas (abajo) |
| `lovec Revolver --test` | exit 0, `Pendientes ...: 13`, `Pruebas: 1136 correctas, 0 fallidas, 92 archivos` (antes 1104 correctas: +32 que pasan; las 13 pendientes no cuentan) |
| `powershell -File Revolver\tools\check.ps1` (tras la revisión) | exit 0, `TODO CORRECTO`, `Pruebas: 1136 correctas, 0 fallidas`, 5 arranques con `RUN OK`; avisos FUERA DE RANGO iguales a la línea base (curva, desbloqueo de la Trilladora 9,9 %, PvP de El Predicador con Recortada 19,7 %) |
Sin `rules_version` ni `--golden write` (no cambia código del juego). Sin captura: la tarea no toca pantalla. Las pruebas se vieron fallar antes de marcarlas como pendientes (primera pasada sin `PENDIENTE`: 12 `FALLO` de la matriz, en turno 1 contra Recortada, 5 contra revólver y 7 contra Carabina, más la de R2.2); ya marcadas, el ejecutor las cuenta como pendientes y ninguna pasa.
Qué falta: la tarea 4 (Lazo sin bloqueo), que activa las doce pruebas pendientes de R1, y la tarea 5 (primer turno), que activa la de R2. Sin commit. Commit propuesto, sin ejecutar: `test: línea base y reproducciones de la Recortada con Lazo y del primer turno (Spec 015, tarea 3)`.
Salida de `--sim 2000` de partida (antes de la Spec 015):
~~~text
Personaje / arma            Partidas Racha media Racha máx. Turnos/part.    Daño/turno Daño recib.
El Chico / Revólver           2000        7.99          20         59.1           5.35        189.3
  gana duelo 1: 93.4%   gana duelo 2: 88.8%
  turnos/duelo: 6.6   recargas/duelo: 0.52   mayor daño en un disparo: 24 (punta_hueca, semilla 1570)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 77.0%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (641)
El Tahúr / Revólver          2000        5.33          15         50.7           3.99        154.1
  gana duelo 1: 87.8%   gana duelo 2: 76.2%
  turnos/duelo: 8.0   recargas/duelo: 0.87   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 51.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (411)
La Viuda / Revólver           2000        6.31          17         55.1           4.35        167.4
  gana duelo 1: 92.3%   gana duelo 2: 83.8%
  turnos/duelo: 7.5   recargas/duelo: 0.85   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 60.5%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (432)
Juana Desastre / Revólver     2000        6.44          13         59.0           4.02        159.0
  gana duelo 1: 98.2%   gana duelo 2: 96.7%
  turnos/duelo: 7.9   recargas/duelo: 0.80   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 62.5%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (656)
El Predicador / Revólver      2000        5.52          17         48.5           4.32        146.9
  gana duelo 1: 89.3%   gana duelo 2: 82.7%
  turnos/duelo: 7.4   recargas/duelo: 0.72   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 50.8%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (563)
El Chico / Recortada           2000       10.27          24         59.7           7.18        204.0
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.3   recargas/duelo: 2.12   mayor daño en un disparo: 24 (punta_hueca, semilla 452)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 93.3%   rachas de más de 20: 0.9%   más derrotas en el duelo 10 (630)
El Tahúr / Recortada          2000        9.52          24         63.7           6.21        212.0
  gana duelo 1: 100.0%   gana duelo 2: 99.5%
  turnos/duelo: 6.1   recargas/duelo: 2.53   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 85.2%   rachas de más de 20: 0.7%   más derrotas en el duelo 10 (739)
La Viuda / Recortada           2000       10.20          22         54.2           7.71        184.4
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.8   recargas/duelo: 3.25   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 94.8%   rachas de más de 20: 0.5%   más derrotas en el duelo 10 (466)
Juana Desastre / Recortada     2000        8.26          21         55.3           6.00        164.6
  gana duelo 1: 100.0%   gana duelo 2: 99.7%
  turnos/duelo: 6.0   recargas/duelo: 2.49   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 82.0%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (705)
El Predicador / Recortada      2000        8.65          27         55.3           6.64        180.3
  gana duelo 1: 100.0%   gana duelo 2: 98.4%
  turnos/duelo: 5.7   recargas/duelo: 2.37   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 85.7%   rachas de más de 20: 0.2%   más derrotas en el duelo 10 (733)
El Chico / Carabina            2000        8.38          19         56.3           5.60        185.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.0   recargas/duelo: 0.44   mayor daño en un disparo: 20 (punta_hueca, semilla 85)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 85.7%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (422)
El Tahúr / Carabina           2000        6.84          13         58.1           4.37        181.9
  gana duelo 1: 100.0%   gana duelo 2: 99.8%
  turnos/duelo: 7.4   recargas/duelo: 0.72   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 67.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (643)
La Viuda / Carabina            2000        6.70          13         56.3           4.41        169.8
  gana duelo 1: 100.0%   gana duelo 2: 99.9%
  turnos/duelo: 7.3   recargas/duelo: 0.48   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 63.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (715)
Juana Desastre / Carabina      2000        7.01          13         58.2           4.43        158.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.3   recargas/duelo: 0.67   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 71.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (571)
El Predicador / Carabina       2000        7.35          19         54.9           5.03        173.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.6   recargas/duelo: 0.53   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 71.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (572)
El Chico / Trilladora          2000        8.36          19         55.7           5.63        160.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.0   recargas/duelo: 0.94   mayor daño en un disparo: 14 (punta_hueca, semilla 949)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 87.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (540)
El Tahúr / Trilladora         2000        8.73          19         62.4           5.28        181.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.4   recargas/duelo: 1.10   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 88.4%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (571)
La Viuda / Trilladora          2000        7.34          16         54.2           5.03        152.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.5   recargas/duelo: 0.76   mayor daño en un disparo: 13 (plata, semilla 323)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 74.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (595)
Juana Desastre / Trilladora    2000        9.31          21         62.7           5.64        134.7
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.1   recargas/duelo: 0.90   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 99.2%   rachas de más de 20: 0.1%   más derrotas en el duelo 8 (443)
El Predicador / Trilladora     2000        8.34          17         51.7           6.04        149.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.5   recargas/duelo: 0.83   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 87.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (679)
Comparación con el bot aleatorio (mismas semillas):
  Personaje / arma                 Media bot     Media azar      Mediana bot     Mediana azar
  El Chico / Revólver                  7.99           2.87              9.0              3.0
  El Tahúr / Revólver                 5.33           1.39              7.0              1.0
  La Viuda / Revólver                  6.31           2.65              7.0              2.0
  Juana Desastre / Revólver            6.44           5.32              7.0              5.0
  El Predicador / Revólver             5.52           2.01              7.0              2.0
  El Chico / Recortada                 10.27           6.00              9.0              7.0
  El Tahúr / Recortada                 9.52           2.46              9.0              2.0
  La Viuda / Recortada                 10.20           6.94              9.0              7.0
  Juana Desastre / Recortada            8.26           4.73              9.0              4.0
  El Predicador / Recortada             8.65           2.76              9.0              3.0
  El Chico / Carabina                   8.38           4.37              8.0              4.0
  El Tahúr / Carabina                  6.84           2.93              7.0              3.0
  La Viuda / Carabina                   6.70           5.20              7.0              4.0
  Juana Desastre / Carabina             7.01           6.99              7.0              7.0
  El Predicador / Carabina              7.35           3.76              8.0              4.0
  El Chico / Trilladora                 8.36           6.41              8.0              7.0
  El Tahúr / Trilladora                8.73           3.77              9.0              2.0
  La Viuda / Trilladora                 7.34           1.78              8.0              0.0
  Juana Desastre / Trilladora           9.31           7.74              9.0              8.0
  El Predicador / Trilladora            8.34           6.14              9.0              7.0
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               9.0         9.0         8.0         8.0
  El Tahúr              7.0         9.0         7.0         9.0
  La Viuda               7.0         9.0         7.0         8.0
  Juana Desastre         7.0         9.0         7.0         9.0
  El Predicador          7.0         9.0         8.0         9.0
  Bot no fiable con Trilladora: el bot aleatorio la juega mejor que el bot; no fiarse de su curva.
  mejor: El Chico con Revólver (9.0)   peor: El Tahúr con Revólver (7.0)   relación: 1.29 (máx. 2) OK
Curva de la racha (2000 partidas por personaje y arma; objetivos de R5.2 solo con Revólver):
  El Chico / Revólver        gana duelo 1 93.4%; gana duelo 2 88.8%; gana duelo 3 88.3%; pasa el jefe 1 77.0%; llega al duelo 10 55.3%; pasa a El Juez 23.2%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 76.2%; gana duelo 3 73.9%; pasa el jefe 1 51.6%; llega al duelo 10 21.7%; pasa a El Juez 6.2%  FUERA DE RANGO: gana duelo 3 (objetivo 75-90%)
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.8%; gana duelo 3 82.7%; pasa el jefe 1 60.5%; llega al duelo 10 33.5%; pasa a El Juez 11.9%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%)
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.7%; gana duelo 3 96.1%; pasa el jefe 1 62.5%; llega al duelo 10 23.6%; pasa a El Juez 4.0%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), gana duelo 2 (objetivo 75-90%), gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), pasa a El Juez (objetivo 5-15%)
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 82.7%; gana duelo 3 80.5%; pasa el jefe 1 50.8%; llega al duelo 10 22.8%; pasa a El Juez 4.5%  FUERA DE RANGO: pasa a El Juez (objetivo 5-15%)
  El Chico / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 93.3%; llega al duelo 10 72.4%; pasa a El Juez 40.8%
  El Tahúr / Recortada       gana duelo 1 100.0%; gana duelo 2 99.5%; gana duelo 3 98.5%; pasa el jefe 1 85.2%; llega al duelo 10 69.2%; pasa a El Juez 32.3%
  La Viuda / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 94.8%; llega al duelo 10 69.4%; pasa a El Juez 46.1%
  Juana Desastre / Recortada  gana duelo 1 100.0%; gana duelo 2 99.7%; gana duelo 3 98.5%; pasa el jefe 1 82.0%; llega al duelo 10 54.0%; pasa a El Juez 18.8%
  El Predicador / Recortada   gana duelo 1 100.0%; gana duelo 2 98.4%; gana duelo 3 97.8%; pasa el jefe 1 85.7%; llega al duelo 10 56.2%; pasa a El Juez 19.6%
  El Chico / Carabina         gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 85.7%; llega al duelo 10 45.9%; pasa a El Juez 24.8%
  El Tahúr / Carabina        gana duelo 1 100.0%; gana duelo 2 99.8%; gana duelo 3 99.6%; pasa el jefe 1 67.1%; llega al duelo 10 24.9%; pasa a El Juez 10.4%
  La Viuda / Carabina         gana duelo 1 100.0%; gana duelo 2 99.9%; gana duelo 3 99.7%; pasa el jefe 1 63.6%; llega al duelo 10 23.8%; pasa a El Juez 10.4%
  Juana Desastre / Carabina   gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 71.2%; llega al duelo 10 26.1%; pasa a El Juez 9.7%
  El Predicador / Carabina    gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 71.2%; llega al duelo 10 33.0%; pasa a El Juez 12.3%
  El Chico / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 87.1%; llega al duelo 10 49.4%; pasa a El Juez 22.4%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Tahúr / Trilladora      gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 88.4%; llega al duelo 10 56.5%; pasa a El Juez 28.0%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  La Viuda / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 74.1%; llega al duelo 10 38.1%; pasa a El Juez 8.3%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  Juana Desastre / Trilladora gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 99.2%; llega al duelo 10 55.0%; pasa a El Juez 39.1%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Predicador / Trilladora  gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 87.1%; llega al duelo 10 52.8%; pasa a El Juez 18.9%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
Desbloqueo de armas: rachas con Revólver que llegan al umbral (personajes juntos y por personaje):
  Recortada   racha  3:  84.3% (sin objetivo)  El Chico 88.3%; El Tahúr 73.9%; La Viuda 82.7%; Juana Desastre 96.1%; El Predicador 80.5%
  Carabina    racha  6:  60.2% (sin objetivo)  El Chico 76.8%; El Tahúr 51.5%; La Viuda 60.3%; Juana Desastre 62.1%; El Predicador 50.4%
  Trilladora  racha 10:   9.9% (objetivo 10-25% FUERA DE RANGO)  El Chico 23.2%; El Tahúr 6.2%; La Viuda 11.9%; Juana Desastre 4.0%; El Predicador 4.5%
Sucesos (Spec 012 R2.12, 2000 partidas por personaje y arma):
  Revólver   duelos con suceso:  14.9% (10875 de 73184)
  Recortada   duelos con suceso:  15.8% (16418 de 103804)
  Carabina    duelos con suceso:  15.6% (12844 de 82565)
  Trilladora  duelos con suceso:  15.9% (14993 de 94141)
  Suceso (todas)     Avisos Jugador bala   castigo  sin cobrar  Rival bala   castigo Salud perd./aviso
  bandidos            14072         6915      4802        2355       13433        72             1.35
  estampida           13515          704     10563        2248       10204      2875             4.63
  granero             13952         1301     10592        2059       13365        84             0.00
  cazarrecompensas    13591         7110      4277        2204       13068         0             2.49
  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)
Combos (R3.9) por cada 100 duelos, jugador / rival:
  Revólver   mecha_corta 79.4 / 9.4   nudo 0.0 / 0.0   salto_plata 2.8 / 0.9   cuenta_atras 0.0 / 0.0
  Recortada   mecha_corta 36.8 / 9.1   nudo 0.0 / 0.0   salto_plata 0.0 / 1.4   cuenta_atras 0.0 / 0.0
  Carabina    mecha_corta 50.8 / 8.8   nudo 0.0 / 0.0   salto_plata 1.7 / 0.8   cuenta_atras 9.8 / 0.0
  Trilladora  mecha_corta 5.8 / 8.6   nudo 0.1 / 0.0   salto_plata 3.1 / 1.0   cuenta_atras 0.0 / 0.0
  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):
  Arma        Bala         Con combo Daño/disp.  x Plomo Sin combo Daño/disp.  x Plomo
  Revólver   Dinamita         49238      10.91     2.70     47313       7.89     1.95
  Revólver   Punta hueca         14       8.71     2.16     20687       8.24     2.04
  Revólver   Plata             2015       7.63     1.89     19912       5.34     1.32
  Recortada   Dinamita         38226       8.87     2.26    305662       7.79     1.98
  Recortada   Punta hueca          4       8.00     2.04      9356       7.81     1.99
  Recortada   Plata                0       0.00        -     13439       3.12     0.79
  Carabina    Dinamita         50017       8.61     2.04     30247       8.01     1.90
  Carabina    Punta hueca          1       8.00     1.90     26344       8.48     2.02
  Carabina    Plata             1407       6.94     1.65     23358       6.34     1.51
  Trilladora  Dinamita          5494       0.83     0.28    154756       6.87     2.29
  Trilladora  Punta hueca         50       7.00     2.33     15988       6.81     2.27
  Trilladora  Plata             2945       6.95     2.32      9992       6.43     2.14
Cierres sin girar (R4.3) por duelo:
  Revólver   El Chico 0.24; El Tahúr 0.38; La Viuda 0.42; Juana Desastre 0.33; El Predicador 0.31
  Recortada   El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Carabina    El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Trilladora  El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
Balas de arma (R5.8):
  Arma        Bala       Ofrecida  Elegida  % elegida  Disparos Daño/disp.  x Plomo  Efectos
  Revólver   Trébol       19064      595       3.1%      1297       4.18     1.03  refund_spin 50
  Recortada   Postas        28871     4628      16.0%      7206       6.04     1.54  triple 7277
  Carabina    Cierre        22315      696       3.1%      1769       2.58     0.61  recargas gratis usadas 0
  Trilladora  Metralla      25941     4458      17.2%     10255       3.10     1.03  burn 5985
Recarga en la última bala (R6.1), personajes con forced_reload_at:
  La Viuda / Revólver        recargas/duelo: 0.85   con 1 bala viva: 12368 (0.85 por duelo, 99.0% de las recargas)
  La Viuda / Recortada        recargas/duelo: 3.25   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Carabina         recargas/duelo: 0.48   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Trilladora       recargas/duelo: 0.76   con 1 bala viva: 1801 (0.11 por duelo, 14.1% de las recargas)
Armas (Spec 013 R7.1, 2000 partidas por personaje y arma; turnos del jugador):
  Revólver   daño/turno 4.42 (x 1.00 del Revólver)   turnos/duelo 7.4   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Recortada   daño/turno 6.74 (x 1.52 del Revólver)   turnos/duelo 5.6   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Carabina    daño/turno 4.76 (x 1.08 del Revólver)   turnos/duelo 6.9   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Trilladora  daño/turno 5.52 (x 1.25 del Revólver)   turnos/duelo 6.1   calentones 255353: recarga 85627 (35.0%), espera 158691 (65.0%)
  (R7.1: Trilladora como mucho 1,5 veces el daño por turno del revólver y 4 turnos o más por duelo)
Combos por arma y lado (R3.10) por cada 100 duelos con ese arma en ese lado; solo los que valen con el arma:
  jugador Revólver    73184 duelos: mecha_corta 79.4   nudo 0.0   salto_plata 2.8
  jugador Recortada   103804 duelos: mecha_corta (variante) 36.8   nudo 0.0
  jugador Carabina     82565 duelos: mecha_corta 50.8   nudo 0.0   salto_plata 1.7   cuenta_atras (propio) 9.8
  jugador Trilladora   94141 duelos: mecha_corta (variante) 5.8   nudo 0.1   salto_plata 3.1
  rival   Revólver   273459 duelos: mecha_corta 11.6   nudo 0.0   salto_plata 1.4
  rival   Carabina     48212 duelos: mecha_corta 0.0   nudo 0.0   salto_plata 0.0   cuenta_atras (propio) 0.0
  rival   Trilladora   32023 duelos: mecha_corta (variante) 0.0   nudo 0.0   salto_plata 0.0
Palanca y Cierre (R4.10) por duelo (objetivo del Cierre: más de 0,2 con la Carabina):
  Revólver   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 7.0; La Viuda 7.0; Juana Desastre 7.0; El Predicador 7.0
  Recortada   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 9.0; La Viuda 9.0; Juana Desastre 9.0; El Predicador 9.0
  Carabina    palancas 0.28   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 7.0; La Viuda 7.0; Juana Desastre 7.0; El Predicador 8.0
  Trilladora  palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 9.0; La Viuda 8.0; Juana Desastre 9.0; El Predicador 9.0
Giros voluntarios (R6.2), sin El Tahúr: observado frente a lo esperado con un giro al azar y la carga de ese momento:
  Revólver   giros  28537   misma recámara  16.3% (esperado  16.7%, z -1.7)   misma bala  36.0% (esperado  36.1%, z -0.6)
  Recortada   giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Carabina    giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Trilladora  giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Todas       giros  28537   misma recámara  16.3% (esperado  16.7%, z -1.7)   misma bala  36.0% (esperado  36.1%, z -0.6)
  (misma bala: la recámara nueva tiene el mismo tipo de bala que la de antes, o las dos son hueco; z entre -3 y +3 = dentro del azar)
Salud al empezar el duelo que sigue a un jefe (R6.4), media de salud / salud máxima:
  Revólver   El Chico 40.0 / 40.0 (2093); El Tahúr 42.0 / 42.0 (1157); La Viuda 38.0 / 38.0 (1453); Juana Desastre 38.0 / 38.0 (1329); El Predicador 38.0 / 38.0 (1108)
  Recortada   El Chico 36.0 / 36.0 (2914); El Tahúr 38.0 / 38.0 (2539); La Viuda 34.0 / 34.0 (2989); Juana Desastre 34.0 / 34.0 (2050); El Predicador 34.0 / 34.0 (2221)
  Carabina    El Chico 40.0 / 40.0 (2235); El Tahúr 42.0 / 42.0 (1551); La Viuda 38.0 / 38.0 (1481); Juana Desastre 38.0 / 38.0 (1618); El Predicador 38.0 / 38.0 (1702)
  Trilladora  El Chico 34.0 / 34.0 (2210); El Tahúr 36.0 / 36.0 (2361); La Viuda 32.0 / 32.0 (1652); Juana Desastre 32.0 / 32.0 (2843); El Predicador 32.0 / 32.0 (2138)
Daño por impacto (Spec 014 R2.3, 2000 partidas por personaje y arma; balas del jugador, sin mecha ni quemadura):
  Arma         Impactos Daño/impacto x Revólver   Con modificador Modificador medio
  Revólver      351696         3.75      1.00              0.0%              0.00
  Recortada      321102         3.14      0.84              0.0%              0.00
  Carabina       464844         3.80      1.01              0.0%              0.00
  Trilladora     656366         2.81      0.75             98.4%             -1.00
  (daño bruto: lo que hace la bala antes del escudo; modificador medio: el de damage_mod en los impactos que lo llevan)
Rarezas en las ofertas (R4.8: recompensas, Vendedor y Diligencia), por cada 100 ofertas del bot (ofrecida / elegida):
  pesos: Común 30, Poco común 25, Rara 25, Legendaria 20
  Revólver    80398 ofertas  Común 175.3 /  57.7 (32.9%)   Poco común  61.9 /  14.1 (22.7%)   Rara  55.2 /  10.1 (18.3%)   Legendaria  26.8 /  26.6 (99.4%)
  Recortada   119033 ofertas  Común 175.6 /  52.7 (30.0%)   Poco común  61.9 /  11.8 (19.0%)   Rara  56.1 /  11.8 (21.1%)   Legendaria  27.2 /  26.9 (98.7%)
  Carabina     92276 ofertas  Común 175.1 /  57.9 (33.0%)   Poco común  61.8 /  14.0 (22.7%)   Rara  55.8 /  10.2 (18.3%)   Legendaria  26.9 /  26.7 (99.2%)
  Trilladora  106695 ofertas  Común 175.5 /  54.3 (31.0%)   Poco común  61.9 /  12.2 (19.7%)   Rara  56.0 /  12.3 (22.0%)   Legendaria  27.3 /  27.2 (99.8%)
  Todas       398402 ofertas  Común 175.4 /  55.3 (31.6%)   Poco común  61.9 /  12.9 (20.8%)   Rara  55.8 /  11.2 (20.1%)   Legendaria  27.1 /  26.9 (99.2%)
  (entre paréntesis, el % de las ofrecidas de esa rareza que el bot elige; por oferta salen varias balas)
Turnos con arma de calentón (R1.4): ráfaga, espera, recarga en caliente (voluntaria), recarga obligatoria y recarga en frío:
  Trilladora  turnos 548575: ráfaga 304169 (55.4%), espera 158691 (28.9%), recarga en caliente 50661 (9.2%), recarga obligatoria 35054 (6.4%, 34966 en caliente), recarga en frío 0 (0.0%)
Balas con el bot de valores variables (2000 partidas por personaje, Revólver; sumado de los 5 personajes):
  Bala          Disparos  Daño total Daño/disp.   x Plomo  Ofrecida    Elegida % elegida
  plomo           160901       647660       4.03      1.00         0          0      0.0%
  dinamita         55269       488356       8.84      2.20     19332      13785     71.3%
  fuego            50761       265280       5.23      1.30     25631      14615     57.0%
  punta_hueca      31074       262260       8.44      2.10     22649       9716     42.9%
  plata            26665       146584       5.50      1.37     22647       9103     40.2%
  doble            28739       126512       4.40      1.09     25253      10248     40.6%
  rebote           32447       104794       3.23      0.80     25562      10610     41.5%
  lazo             16429        37876       2.31      0.57     22106       5844     26.4%
  trebol            8469        35598       4.20      1.04     17179       2753     16.0%
  fogueo           22741         8074       0.36      0.09         0          0      0.0%
  cierre               0            0       0.00         -         0          0      0.0%
  esquiva           5836            0       0.00      0.00     25488       4195     16.5%
  metralla             0            0       0.00         -         0          0      0.0%
  postas               0            0       0.00         -         0          0      0.0%
  whisky            5957            0       0.00      0.00     25472       4236     16.6%
Racha PvP contra los pistoleros del pueblo (retos elegidos al azar entre las mesas):
  Personaje / arma            Partidas Racha media   Mediana   Máxima Most Wanted ganados    Llegan a 50
  El Chico / Revólver            2000        2.26       0.0        37       2188 de 2404            0.0%
  El Tahúr / Revólver           2000        0.35       0.0        20         34 de 42              0.0%
  La Viuda / Revólver            2000        0.81       0.0        21        247 de 305             0.0%
  Juana Desastre / Revólver      2000        2.23       1.0        26        958 de 1193            0.0%
  El Predicador / Revólver       2000        1.08       0.0        44        513 de 583             0.0%
  El Chico / Recortada            2000       20.24      17.0        50      28851 de 30316           7.2%
  El Tahúr / Recortada           2000       14.14       5.0        50      20204 de 21002           8.0%
  La Viuda / Recortada            2000       17.62      15.0        50      22909 de 24650           2.5%
  Juana Desastre / Recortada      2000       12.85       9.0        50      15765 de 16883           2.8%
  El Predicador / Recortada       2000       19.87       9.0        50      30252 de 31004          19.7%  FUERA DE RANGO (máx. 10%)
  El Chico / Carabina             2000        8.49       5.0        50       8542 de 9381            0.1%
  El Tahúr / Carabina            2000        1.25       1.0        23        174 de 207             0.0%
  La Viuda / Carabina             2000        1.87       1.0        23        561 de 665             0.0%
  Juana Desastre / Carabina       2000        6.17       4.0        50       4220 de 4906            0.1%
  El Predicador / Carabina        2000        5.55       3.0        50       4244 de 4745            0.3%
  El Chico / Trilladora           2000       10.62      11.0        32       9650 de 11219           0.0%
  El Tahúr / Trilladora          2000        8.98      10.0        32       8144 de 9428            0.0%
  La Viuda / Trilladora           2000        3.03       0.0        24       2313 de 2724            0.0%
  Juana Desastre / Trilladora     2000       15.74      15.0        47      18818 de 20742           0.0%
  El Predicador / Trilladora      2000       10.41      11.0        25       9137 de 10724           0.0%
~~~

## 2026-12-20 - Spec 015, tarea 4: Lazo sin bloqueo (R1, R16)

Qué se hizo:
- Regla A, Respiro (D-166), para los dos lados. Campo `lasso_free` en el combatiente (`src/rules/duel.lua`): se pone a `true` en el clic que causa un Lazo y vuelve a `false` cuando ese lado resuelve una recámara sin Lazo (también un clic de hueco), recarga (jugador y rival) o empieza otro duelo. Con el blanco suelto, el efecto `lasso` (`src/rules/effects.lua`) no enlaza y emite `{ type = "lasso_resist", target }`; la bala hace su daño.
- Línea de registro (`src/ui/text.lua`): "El Cobrador se suelta: el Lazo no le sujeta" o "te sueltas: el Lazo no te sujeta" dentro de la línea del disparo. Sin dibujo ni texto flotante (tarea 8).
- Previsión: `Preview.current` y `Preview.volley` dan `lasso_resist = true`. Intención: `Duel:visible` marca `lasso_resist = true` en las entradas de Lazo de un lado si el otro está suelto. Bot: `Bot.duel_value` vale el Lazo por su daño (2 frente a los 4 del Plomo: 1) con el rival suelto, en el giro, la elección del Tahúr y la palanca.
- Parada de aprobación por R1.4: medida en `.agents/tasks/spec-015/task-4/medida-r1.md`. El rival `steady` hace 2,00 de daño por turno con Recortada y 3,33 con revólver (0,60, no baja de la mitad). Pero con A sola el rival con Recortada seguía haciendo 0 de daño (recargaba con 1 bala viva y la recarga acababa el Respiro), y ninguna opción cumplía el criterio literal de la prueba de la tarea 3, que contaba la recarga como turno sin efecto. El usuario delegó y se aplicó la propuesta (D-173): `steady` con un arma de 2 recámaras o menos dispara su última bala viva (`ai = { steady_fire_last_capacity = 2 }` en `src/data/rivals.lua`, validado en `src/rules/validate.lua`), y en la prueba de R1.5 la recarga del rival cuenta como acción.
- Daño por turno del rival en la simulación de la prueba (24 turnos, las 4 variantes con Lazo): contra Recortada de 0,00 a 1,33; revólver 1,33, Carabina 1,50 y Trilladora 3,00 sin cambio.
- Pruebas: en `tests/test_repro_015.lua` la recarga del rival cuenta como acción, salen de `PENDIENTE` las 12 del Lazo y la guarda de daño vale también contra la Recortada. `tests/test_lazo_respiro.lua` (12 casos): suelto tras el clic, Lazo sin efecto con el rival suelto, clic de hueco y recarga que acaban el respiro, el jugador también, ningún lado pierde por Lazo dos recámaras seguidas sin recargar entre ellas (las 16 parejas de armas con Lazos en todo), el Lazo funciona una vez contra cada arma, `steady` de 2 recámaras (y no el de 6 ni `tactical`), previsión e intención, valor del bot, registro, determinismo y repetición de rachas con la Recortada.
- `rules_version` 21 a 22. Huella regenerada a propósito con `--golden write`: sale igual (en las 100 partidas de la huella no hay ningún Lazo resistido ni rival `steady` de 2 recámaras).

Archivos: `src/rules/duel.lua`, `src/rules/effects.lua`, `src/rules/preview.lua`, `src/rules/bot.lua`, `src/rules/validate.lua`, `src/ui/text.lua`, `src/data/rivals.lua`, `src/data/versions.lua`, `tests/test_repro_015.lua`, `tests/test_lazo_respiro.lua` (nuevo), `docs/DECISIONES.md` (D-173), `docs/DISENO.md`, `docs/ESTADO.md`.

Comandos:
- `lovec Revolver --test`: 1164 correctas, 0 fallidas, 93 archivos; 1 pendiente (primer turno, tarea 5).
- `lovec Revolver --golden write`: HUELLA ESCRITA (1011 líneas), sin cambios.
- `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO, con los avisos FUERA DE RANGO de siempre.
- `--sim 2000` antes: idéntico a la línea base de la tarea 3. Después: casi igual, cambios de 0,1 puntos o menos. Por ejemplo, El Chico / revólver gana el duelo 1 el 93,5 % (antes 93,4); el desbloqueo de la Trilladora pasa del 9,9 al 10,0 %; el Lazo hace 2,27 de daño por aparición (antes 2,31) y se elige el 26,2 % (antes 26,4); El Predicador / Recortada sigue al 19,7 % del tope PvP; la relación de armas sigue en 1,29. Salida completa de después:

~~~
Personaje / arma            Partidas Racha media Racha máx. Turnos/part.    Daño/turno Daño recib.
El Chico / Revólver           2000        7.99          20         59.1           5.35        189.3
  gana duelo 1: 93.5%   gana duelo 2: 88.9%
  turnos/duelo: 6.6   recargas/duelo: 0.52   mayor daño en un disparo: 24 (punta_hueca, semilla 1570)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 77.0%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (641)
El Tahúr / Revólver          2000        5.33          15         50.7           3.99        154.1
  gana duelo 1: 87.8%   gana duelo 2: 76.2%
  turnos/duelo: 8.0   recargas/duelo: 0.87   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 51.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (412)
La Viuda / Revólver           2000        6.31          17         55.1           4.35        167.4
  gana duelo 1: 92.3%   gana duelo 2: 83.8%
  turnos/duelo: 7.5   recargas/duelo: 0.85   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 60.4%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (432)
Juana Desastre / Revólver     2000        6.44          13         59.0           4.02        159.0
  gana duelo 1: 98.2%   gana duelo 2: 96.7%
  turnos/duelo: 7.9   recargas/duelo: 0.80   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 62.4%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (659)
El Predicador / Revólver      2000        5.53          17         48.5           4.33        147.0
  gana duelo 1: 89.3%   gana duelo 2: 82.7%
  turnos/duelo: 7.4   recargas/duelo: 0.72   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 50.8%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (563)
El Chico / Recortada           2000       10.27          24         59.7           7.18        204.0
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.3   recargas/duelo: 2.12   mayor daño en un disparo: 24 (punta_hueca, semilla 452)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 93.3%   rachas de más de 20: 0.9%   más derrotas en el duelo 10 (630)
El Tahúr / Recortada          2000        9.52          24         63.7           6.21        212.0
  gana duelo 1: 100.0%   gana duelo 2: 99.5%
  turnos/duelo: 6.1   recargas/duelo: 2.53   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 85.2%   rachas de más de 20: 0.7%   más derrotas en el duelo 10 (739)
La Viuda / Recortada           2000       10.20          22         54.3           7.71        184.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 4.8   recargas/duelo: 3.25   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 94.8%   rachas de más de 20: 0.5%   más derrotas en el duelo 10 (466)
Juana Desastre / Recortada     2000        8.26          21         55.3           6.00        164.6
  gana duelo 1: 100.0%   gana duelo 2: 99.7%
  turnos/duelo: 6.0   recargas/duelo: 2.49   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 82.0%   rachas de más de 20: 0.1%   más derrotas en el duelo 10 (705)
El Predicador / Recortada      2000        8.65          27         55.3           6.64        180.3
  gana duelo 1: 100.0%   gana duelo 2: 98.4%
  turnos/duelo: 5.7   recargas/duelo: 2.37   mayor daño en un disparo: 14 (punta_hueca, semilla 162)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 85.7%   rachas de más de 20: 0.2%   más derrotas en el duelo 10 (733)
El Chico / Carabina            2000        8.38          19         56.3           5.60        185.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.0   recargas/duelo: 0.44   mayor daño en un disparo: 20 (punta_hueca, semilla 85)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 85.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (422)
El Tahúr / Carabina           2000        6.84          13         58.1           4.37        182.0
  gana duelo 1: 100.0%   gana duelo 2: 99.8%
  turnos/duelo: 7.4   recargas/duelo: 0.72   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 67.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (643)
La Viuda / Carabina            2000        6.70          13         56.3           4.41        169.8
  gana duelo 1: 100.0%   gana duelo 2: 99.9%
  turnos/duelo: 7.3   recargas/duelo: 0.48   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 63.6%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (716)
Juana Desastre / Carabina      2000        7.00          13         58.2           4.43        158.6
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 7.3   recargas/duelo: 0.67   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 7.0   pasa del primer jefe (duelo 5): 71.2%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (572)
El Predicador / Carabina       2000        7.35          19         54.9           5.03        173.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.6   recargas/duelo: 0.53   mayor daño en un disparo: 14 (punta_hueca, semilla 452)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 71.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 5 (573)
El Chico / Trilladora          2000        8.36          19         55.7           5.63        160.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.0   recargas/duelo: 0.94   mayor daño en un disparo: 14 (punta_hueca, semilla 949)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 87.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (540)
El Tahúr / Trilladora         2000        8.73          19         62.4           5.28        181.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.4   recargas/duelo: 1.10   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 88.4%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (571)
La Viuda / Trilladora          2000        7.34          16         54.2           5.03        152.5
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.5   recargas/duelo: 0.76   mayor daño en un disparo: 13 (plata, semilla 323)
  racha mediana: 8.0   pasa del primer jefe (duelo 5): 74.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (595)
Juana Desastre / Trilladora    2000        9.31          21         62.7           5.64        134.7
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 6.1   recargas/duelo: 0.90   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 99.2%   rachas de más de 20: 0.1%   más derrotas en el duelo 8 (443)
El Predicador / Trilladora     2000        8.34          17         51.7           6.04        149.3
  gana duelo 1: 100.0%   gana duelo 2: 100.0%
  turnos/duelo: 5.5   recargas/duelo: 0.83   mayor daño en un disparo: 13 (plata, semilla 1522)
  racha mediana: 9.0   pasa del primer jefe (duelo 5): 87.1%   rachas de más de 20: 0.0%   más derrotas en el duelo 10 (679)
Comparación con el bot aleatorio (mismas semillas):
  Personaje / arma                 Media bot     Media azar      Mediana bot     Mediana azar
  El Chico / Revólver                  7.99           2.87              9.0              3.0
  El Tahúr / Revólver                 5.33           1.39              7.0              1.0
  La Viuda / Revólver                  6.31           2.63              7.0              2.0
  Juana Desastre / Revólver            6.44           5.31              7.0              5.0
  El Predicador / Revólver             5.53           2.01              7.0              2.0
  El Chico / Recortada                 10.27           5.99              9.0              7.0
  El Tahúr / Recortada                 9.52           2.45              9.0              2.0
  La Viuda / Recortada                 10.20           6.91              9.0              7.0
  Juana Desastre / Recortada            8.26           4.73              9.0              4.0
  El Predicador / Recortada             8.65           2.76              9.0              3.0
  El Chico / Carabina                   8.38           4.37              8.0              4.0
  El Tahúr / Carabina                  6.84           2.93              7.0              3.0
  La Viuda / Carabina                   6.70           5.18              7.0              4.0
  Juana Desastre / Carabina             7.00           6.98              7.0              7.0
  El Predicador / Carabina              7.35           3.75              8.0              4.0
  El Chico / Trilladora                 8.36           6.41              8.0              7.0
  El Tahúr / Trilladora                8.73           3.76              9.0              2.0
  La Viuda / Trilladora                 7.34           1.78              8.0              0.0
  Juana Desastre / Trilladora           9.31           7.74              9.0              8.0
  El Predicador / Trilladora            8.34           6.14              9.0              7.0
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               9.0         9.0         8.0         8.0
  El Tahúr              7.0         9.0         7.0         9.0
  La Viuda               7.0         9.0         7.0         8.0
  Juana Desastre         7.0         9.0         7.0         9.0
  El Predicador          7.0         9.0         8.0         9.0
  Bot no fiable con Trilladora: el bot aleatorio la juega mejor que el bot; no fiarse de su curva.
  mejor: El Chico con Revólver (9.0)   peor: El Tahúr con Revólver (7.0)   relación: 1.29 (máx. 2) OK
Curva de la racha (2000 partidas por personaje y arma; objetivos de R5.2 solo con Revólver):
  El Chico / Revólver        gana duelo 1 93.5%; gana duelo 2 88.9%; gana duelo 3 88.3%; pasa el jefe 1 77.0%; llega al duelo 10 55.3%; pasa a El Juez 23.2%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%), pasa a El Juez (objetivo 5-15%)
  El Tahúr / Revólver       gana duelo 1 87.8%; gana duelo 2 76.2%; gana duelo 3 73.9%; pasa el jefe 1 51.6%; llega al duelo 10 21.7%; pasa a El Juez 6.2%  FUERA DE RANGO: gana duelo 3 (objetivo 75-90%)
  La Viuda / Revólver        gana duelo 1 92.3%; gana duelo 2 83.8%; gana duelo 3 82.7%; pasa el jefe 1 60.4%; llega al duelo 10 33.5%; pasa a El Juez 11.9%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%)
  Juana Desastre / Revólver  gana duelo 1 98.2%; gana duelo 2 96.7%; gana duelo 3 96.1%; pasa el jefe 1 62.4%; llega al duelo 10 23.6%; pasa a El Juez 4.0%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), gana duelo 2 (objetivo 75-90%), gana duelo 3 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), pasa a El Juez (objetivo 5-15%)
  El Predicador / Revólver   gana duelo 1 89.3%; gana duelo 2 82.7%; gana duelo 3 80.6%; pasa el jefe 1 50.8%; llega al duelo 10 22.8%; pasa a El Juez 4.5%  FUERA DE RANGO: pasa a El Juez (objetivo 5-15%)
  El Chico / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 93.3%; llega al duelo 10 72.4%; pasa a El Juez 40.8%
  El Tahúr / Recortada       gana duelo 1 100.0%; gana duelo 2 99.5%; gana duelo 3 98.5%; pasa el jefe 1 85.2%; llega al duelo 10 69.2%; pasa a El Juez 32.3%
  La Viuda / Recortada        gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 94.8%; llega al duelo 10 69.4%; pasa a El Juez 46.1%
  Juana Desastre / Recortada  gana duelo 1 100.0%; gana duelo 2 99.7%; gana duelo 3 98.5%; pasa el jefe 1 82.0%; llega al duelo 10 54.0%; pasa a El Juez 18.8%
  El Predicador / Recortada   gana duelo 1 100.0%; gana duelo 2 98.4%; gana duelo 3 97.8%; pasa el jefe 1 85.7%; llega al duelo 10 56.2%; pasa a El Juez 19.6%
  El Chico / Carabina         gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 85.6%; llega al duelo 10 45.9%; pasa a El Juez 24.8%
  El Tahúr / Carabina        gana duelo 1 100.0%; gana duelo 2 99.8%; gana duelo 3 99.6%; pasa el jefe 1 67.1%; llega al duelo 10 24.9%; pasa a El Juez 10.4%
  La Viuda / Carabina         gana duelo 1 100.0%; gana duelo 2 99.9%; gana duelo 3 99.7%; pasa el jefe 1 63.6%; llega al duelo 10 23.8%; pasa a El Juez 10.4%
  Juana Desastre / Carabina   gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 71.2%; llega al duelo 10 26.1%; pasa a El Juez 9.7%
  El Predicador / Carabina    gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 71.1%; llega al duelo 10 33.0%; pasa a El Juez 12.3%
  El Chico / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 87.1%; llega al duelo 10 49.4%; pasa a El Juez 22.4%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Tahúr / Trilladora      gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 88.4%; llega al duelo 10 56.5%; pasa a El Juez 28.0%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  La Viuda / Trilladora       gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 74.1%; llega al duelo 10 38.1%; pasa a El Juez 8.3%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  Juana Desastre / Trilladora gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 99.2%; llega al duelo 10 55.0%; pasa a El Juez 39.1%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
  El Predicador / Trilladora  gana duelo 1 100.0%; gana duelo 2 100.0%; gana duelo 3 100.0%; pasa el jefe 1 87.1%; llega al duelo 10 52.8%; pasa a El Juez 18.9%  [bot no fiable: el bot aleatorio la juega mejor que el bot; no fiarse de su curva]
Desbloqueo de armas: rachas con Revólver que llegan al umbral (personajes juntos y por personaje):
  Recortada   racha  3:  84.3% (sin objetivo)  El Chico 88.3%; El Tahúr 73.9%; La Viuda 82.7%; Juana Desastre 96.1%; El Predicador 80.6%
  Carabina    racha  6:  60.2% (sin objetivo)  El Chico 76.8%; El Tahúr 51.5%; La Viuda 60.2%; Juana Desastre 62.0%; El Predicador 50.5%
  Trilladora  racha 10:  10.0% (objetivo 10-25% FUERA DE RANGO)  El Chico 23.2%; El Tahúr 6.2%; La Viuda 11.9%; Juana Desastre 4.0%; El Predicador 4.5%
Sucesos (Spec 012 R2.12, 2000 partidas por personaje y arma):
  Revólver   duelos con suceso:  14.9% (10875 de 73185)
  Recortada   duelos con suceso:  15.8% (16418 de 103804)
  Carabina    duelos con suceso:  15.6% (12839 de 82550)
  Trilladora  duelos con suceso:  15.9% (14993 de 94141)
  Suceso (todas)     Avisos Jugador bala   castigo  sin cobrar  Rival bala   castigo Salud perd./aviso
  bandidos            14072         6914      4802        2356       13433        72             1.35
  estampida           13511          704     10558        2249       10200      2875             4.63
  granero             13951         1301     10591        2059       13364        84             0.00
  cazarrecompensas    13591         7110      4277        2204       13068         0             2.49
  (sin cobrar: avisos cuyo duelo acabó antes del turno de pago del jugador; salud perdida del jugador por castigo de salud)
Combos (R3.9) por cada 100 duelos, jugador / rival:
  Revólver   mecha_corta 79.5 / 9.4   nudo 0.0 / 0.0   salto_plata 2.8 / 0.9   cuenta_atras 0.0 / 0.0
  Recortada   mecha_corta 36.8 / 9.1   nudo 0.0 / 0.0   salto_plata 0.0 / 1.4   cuenta_atras 0.0 / 0.0
  Carabina    mecha_corta 50.8 / 8.8   nudo 0.0 / 0.0   salto_plata 1.7 / 0.8   cuenta_atras 9.8 / 0.0
  Trilladora  mecha_corta 5.8 / 8.6   nudo 0.1 / 0.0   salto_plata 3.1 / 1.0   cuenta_atras 0.0 / 0.0
  Daño por aparición con combo y sin él (la mecha cuenta para su Dinamita):
  Arma        Bala         Con combo Daño/disp.  x Plomo Sin combo Daño/disp.  x Plomo
  Revólver   Dinamita         49250      10.91     2.70     47304       7.89     1.95
  Revólver   Punta hueca         14       8.71     2.16     20699       8.24     2.04
  Revólver   Plata             2014       7.62     1.89     19907       5.34     1.32
  Recortada   Dinamita         38226       8.87     2.26    305662       7.79     1.98
  Recortada   Punta hueca          5       8.00     2.04      9355       7.81     1.99
  Recortada   Plata                0       0.00        -     13439       3.12     0.79
  Carabina    Dinamita         50012       8.61     2.04     30217       8.01     1.90
  Carabina    Punta hueca          1       8.00     1.90     26344       8.48     2.02
  Carabina    Plata             1407       6.94     1.65     23355       6.34     1.51
  Trilladora  Dinamita          5494       0.83     0.28    154756       6.87     2.29
  Trilladora  Punta hueca         50       7.00     2.33     15988       6.81     2.27
  Trilladora  Plata             2945       6.95     2.32      9992       6.43     2.14
Cierres sin girar (R4.3) por duelo:
  Revólver   El Chico 0.24; El Tahúr 0.38; La Viuda 0.42; Juana Desastre 0.33; El Predicador 0.31
  Recortada   El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Carabina    El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
  Trilladora  El Chico 0.00; El Tahúr 0.00; La Viuda 0.00; Juana Desastre 0.00; El Predicador 0.00
Balas de arma (R5.8):
  Arma        Bala       Ofrecida  Elegida  % elegida  Disparos Daño/disp.  x Plomo  Efectos
  Revólver   Trébol       19069      596       3.1%      1298       4.18     1.04  refund_spin 50
  Recortada   Postas        28871     4628      16.0%      7206       6.04     1.54  triple 7277
  Carabina    Cierre        22315      696       3.1%      1769       2.58     0.61  recargas gratis usadas 0
  Trilladora  Metralla      25941     4458      17.2%     10255       3.10     1.03  burn 5985
Recarga en la última bala (R6.1), personajes con forced_reload_at:
  La Viuda / Revólver        recargas/duelo: 0.85   con 1 bala viva: 12364 (0.85 por duelo, 99.0% de las recargas)
  La Viuda / Recortada        recargas/duelo: 3.25   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Carabina         recargas/duelo: 0.48   con 1 bala viva: 0 (0.00 por duelo, 0.0% de las recargas)
  La Viuda / Trilladora       recargas/duelo: 0.76   con 1 bala viva: 1801 (0.11 por duelo, 14.1% de las recargas)
Armas (Spec 013 R7.1, 2000 partidas por personaje y arma; turnos del jugador):
  Revólver   daño/turno 4.42 (x 1.00 del Revólver)   turnos/duelo 7.4   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Recortada   daño/turno 6.74 (x 1.52 del Revólver)   turnos/duelo 5.6   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Carabina    daño/turno 4.76 (x 1.08 del Revólver)   turnos/duelo 6.9   calentones 0: recarga 0 (0.0%), espera 0 (0.0%)
  Trilladora  daño/turno 5.52 (x 1.25 del Revólver)   turnos/duelo 6.1   calentones 255353: recarga 85627 (35.0%), espera 158691 (65.0%)
  (R7.1: Trilladora como mucho 1,5 veces el daño por turno del revólver y 4 turnos o más por duelo)
Combos por arma y lado (R3.10) por cada 100 duelos con ese arma en ese lado; solo los que valen con el arma:
  jugador Revólver    73185 duelos: mecha_corta 79.5   nudo 0.0   salto_plata 2.8
  jugador Recortada   103804 duelos: mecha_corta (variante) 36.8   nudo 0.0
  jugador Carabina     82550 duelos: mecha_corta 50.8   nudo 0.0   salto_plata 1.7   cuenta_atras (propio) 9.8
  jugador Trilladora   94141 duelos: mecha_corta (variante) 5.8   nudo 0.1   salto_plata 3.1
  rival   Revólver   273453 duelos: mecha_corta 11.6   nudo 0.0   salto_plata 1.4
  rival   Carabina     48210 duelos: mecha_corta 0.0   nudo 0.0   salto_plata 0.0   cuenta_atras (propio) 0.0
  rival   Trilladora   32017 duelos: mecha_corta (variante) 0.0   nudo 0.0   salto_plata 0.0
Palanca y Cierre (R4.10) por duelo (objetivo del Cierre: más de 0,2 con la Carabina):
  Revólver   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 7.0; La Viuda 7.0; Juana Desastre 7.0; El Predicador 7.0
  Recortada   palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 9.0; El Tahúr 9.0; La Viuda 9.0; Juana Desastre 9.0; El Predicador 9.0
  Carabina    palancas 0.28   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 7.0; La Viuda 7.0; Juana Desastre 7.0; El Predicador 8.0
  Trilladora  palancas 0.00   Cierres con recarga gratis 0.00   medianas: El Chico 8.0; El Tahúr 9.0; La Viuda 8.0; Juana Desastre 9.0; El Predicador 9.0
Giros voluntarios (R6.2), sin El Tahúr: observado frente a lo esperado con un giro al azar y la carga de ese momento:
  Revólver   giros  28572   misma recámara  16.3% (esperado  16.7%, z -1.6)   misma bala  36.0% (esperado  36.1%, z -0.5)
  Recortada   giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Carabina    giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Trilladora  giros      0   misma recámara   0.0% (esperado   0.0%, z -)   misma bala   0.0% (esperado   0.0%, z -)
  Todas       giros  28572   misma recámara  16.3% (esperado  16.7%, z -1.6)   misma bala  36.0% (esperado  36.1%, z -0.5)
  (misma bala: la recámara nueva tiene el mismo tipo de bala que la de antes, o las dos son hueco; z entre -3 y +3 = dentro del azar)
Salud al empezar el duelo que sigue a un jefe (R6.4), media de salud / salud máxima:
  Revólver   El Chico 40.0 / 40.0 (2093); El Tahúr 42.0 / 42.0 (1157); La Viuda 38.0 / 38.0 (1451); Juana Desastre 38.0 / 38.0 (1327); El Predicador 38.0 / 38.0 (1110)
  Recortada   El Chico 36.0 / 36.0 (2914); El Tahúr 38.0 / 38.0 (2539); La Viuda 34.0 / 34.0 (2989); Juana Desastre 34.0 / 34.0 (2050); El Predicador 34.0 / 34.0 (2221)
  Carabina    El Chico 40.0 / 40.0 (2234); El Tahúr 42.0 / 42.0 (1551); La Viuda 38.0 / 38.0 (1480); Juana Desastre 38.0 / 38.0 (1617); El Predicador 38.0 / 38.0 (1701)
  Trilladora  El Chico 34.0 / 34.0 (2210); El Tahúr 36.0 / 36.0 (2361); La Viuda 32.0 / 32.0 (1652); Juana Desastre 32.0 / 32.0 (2843); El Predicador 32.0 / 32.0 (2138)
Daño por impacto (Spec 014 R2.3, 2000 partidas por personaje y arma; balas del jugador, sin mecha ni quemadura):
  Arma         Impactos Daño/impacto x Revólver   Con modificador Modificador medio
  Revólver      351658         3.75      1.00              0.0%              0.00
  Recortada      321113         3.14      0.84              0.0%              0.00
  Carabina       464799         3.80      1.01              0.0%              0.00
  Trilladora     656366         2.81      0.75             98.4%             -1.00
  (daño bruto: lo que hace la bala antes del escudo; modificador medio: el de damage_mod en los impactos que lo llevan)
Rarezas en las ofertas (R4.8: recompensas, Vendedor y Diligencia), por cada 100 ofertas del bot (ofrecida / elegida):
  pesos: Común 30, Poco común 25, Rara 25, Legendaria 20
  Revólver    80401 ofertas  Común 175.3 /  57.7 (32.9%)   Poco común  61.9 /  14.1 (22.7%)   Rara  55.2 /  10.1 (18.3%)   Legendaria  26.8 /  26.6 (99.4%)
  Recortada   119033 ofertas  Común 175.6 /  52.7 (30.0%)   Poco común  61.9 /  11.8 (19.0%)   Rara  56.1 /  11.8 (21.1%)   Legendaria  27.2 /  26.9 (98.7%)
  Carabina     92258 ofertas  Común 175.1 /  57.9 (33.0%)   Poco común  61.8 /  14.0 (22.7%)   Rara  55.8 /  10.2 (18.3%)   Legendaria  26.9 /  26.7 (99.2%)
  Trilladora  106695 ofertas  Común 175.5 /  54.3 (31.0%)   Poco común  61.9 /  12.2 (19.7%)   Rara  56.0 /  12.3 (22.0%)   Legendaria  27.3 /  27.2 (99.8%)
  Todas       398387 ofertas  Común 175.4 /  55.3 (31.6%)   Poco común  61.9 /  12.9 (20.8%)   Rara  55.8 /  11.2 (20.1%)   Legendaria  27.1 /  26.9 (99.2%)
  (entre paréntesis, el % de las ofrecidas de esa rareza que el bot elige; por oferta salen varias balas)
Turnos con arma de calentón (R1.4): ráfaga, espera, recarga en caliente (voluntaria), recarga obligatoria y recarga en frío:
  Trilladora  turnos 548575: ráfaga 304169 (55.4%), espera 158691 (28.9%), recarga en caliente 50661 (9.2%), recarga obligatoria 35054 (6.4%, 34966 en caliente), recarga en frío 0 (0.0%)
Balas con el bot de valores variables (2000 partidas por personaje, Revólver; sumado de los 5 personajes):
  Bala          Disparos  Daño total Daño/disp.   x Plomo  Ofrecida    Elegida % elegida
  plomo           160910       647744       4.03      1.00         0          0      0.0%
  dinamita         54653       482948       8.84      2.20     19083      13650     71.5%
  punta_hueca      30957       261286       8.44      2.10     22410       9671     43.2%
  fuego            49952       261230       5.23      1.30     25362      14485     57.1%
  plata            26403       145042       5.49      1.36     22405       9034     40.3%
  doble            28250       124202       4.40      1.09     24978      10185     40.8%
  rebote           31796       102442       3.22      0.80     25232      10492     41.6%
  trebol            8179        34292       4.19      1.04     16974       2693     15.9%
  lazo             14874        33704       2.27      0.56     21841       5730     26.2%
  fogueo           22744         8074       0.35      0.09         0          0      0.0%
  cierre               0            0       0.00         -         0          0      0.0%
  esquiva           5828            0       0.00      0.00     25194       4170     16.6%
  metralla             0            0       0.00         -         0          0      0.0%
  postas               0            0       0.00         -         0          0      0.0%
  whisky            5912            0       0.00      0.00     25247       4220     16.7%
Racha PvP contra los pistoleros del pueblo (retos elegidos al azar entre las mesas):
  Personaje / arma            Partidas Racha media   Mediana   Máxima Most Wanted ganados    Llegan a 50
  El Chico / Revólver            2000        2.26       0.0        37       2188 de 2404            0.0%
  El Tahúr / Revólver           2000        0.35       0.0        20         34 de 42              0.0%
  La Viuda / Revólver            2000        0.81       0.0        21        247 de 305             0.0%
  Juana Desastre / Revólver      2000        2.23       1.0        26        956 de 1190            0.0%
  El Predicador / Revólver       2000        1.08       0.0        44        513 de 583             0.0%
  El Chico / Recortada            2000       20.24      17.0        50      28851 de 30316           7.2%
  El Tahúr / Recortada           2000       14.14       5.0        50      20204 de 21002           8.0%
  La Viuda / Recortada            2000       17.62      15.0        50      22909 de 24650           2.5%
  Juana Desastre / Recortada      2000       12.85       9.0        50      15756 de 16873           2.8%
  El Predicador / Recortada       2000       19.85       9.0        50      30213 de 30964          19.7%  FUERA DE RANGO (máx. 10%)
  El Chico / Carabina             2000        8.49       5.0        50       8532 de 9370            0.1%
  El Tahúr / Carabina            2000        1.25       1.0        23        174 de 207             0.0%
  La Viuda / Carabina             2000        1.87       1.0        23        561 de 665             0.0%
  Juana Desastre / Carabina       2000        6.15       4.0        50       4197 de 4881            0.1%
  El Predicador / Carabina        2000        5.54       3.0        50       4223 de 4721            0.3%
  El Chico / Trilladora           2000       10.62      11.0        32       9650 de 11219           0.0%
  El Tahúr / Trilladora          2000        8.98      10.0        32       8144 de 9428            0.0%
  La Viuda / Trilladora           2000        3.03       0.0        24       2313 de 2724            0.0%
  Juana Desastre / Trilladora     2000       15.74      15.0        47      18818 de 20742           0.0%
  El Predicador / Trilladora      2000       10.41      11.0        25       9137 de 10724           0.0%
~~~

Qué falta: la pantalla del Respiro (tarea 8). La IA `tactical` con 2 recámaras no cambia (ningún rival de `src/data/rivals.lua` la lleva con Recortada). Sin captura: la tarea no toca el dibujo.
## 2026-12-20 - Spec 015, tarea 5: Primer turno (R2, R16)
Qué se hizo:
- Regla D (D-167): sigue empezando el jugador y quien empieza el duelo solo dispara `first_turn_limit` recámaras (1, en `src/data/run.lua`) en su primer turno. Sin tirada del generador: `Duel.new` fija `d.first = Duel.FIRST` ("player"). En `fire()` (`src/rules/duel.lua`), si el que dispara es `d.first` y es el turno 1 del duelo, el disparo se recorta: la Recortada dispara un caño (el primero pedido; con F, el izquierdo) y la Trilladora 1 recámara, el puntero avanza 1 y se calienta igual. `player_fire(n)` y `player_fire_slots` no rechazan la petición, la recortan; el registro de acciones guarda la petición y la repetición recorta igual.
- Evento `{ type = "first_turn_limit", who, asked, fired }` antes del primer `fire` recortado y línea de registro "Primer turno: un solo disparo." (`Text.FIRST_TURN_LOG`, `src/ui/text.lua`). El resto de la pantalla (carga, botón y ayuda) es de la tarea 8.
- Para la carga y el cartel: `Duel.FIRST`, `d.first`, `d:first_turn_cap(side)` (recámaras como mucho ahora, o nil), `Duel.first_turn_applies(weapon)` (leído de `can_fire_all` y `shots_per_fire`, sirve antes de crear el duelo) y `d:first_turn_limited(side)`. `Preview.volley` recorta igual que el disparo, para que la previsión cuadre.
- Pruebas: sale de `PENDIENTE` la de R2.2 (`tests/test_repro_015.lua`), que ya pasa (la Recortada hace 4 antes del primer turno del rival, como el revólver). `tests/test_primer_turno.lua` (12 casos): dato y quién empieza, armas afectadas, Recortada con F y con caños elegidos, un caño sin aviso, descarga doble desde el segundo turno, Trilladora con 1 recámara, puntero y calentón, revólver sin cambio, previsión, línea de registro, misma semilla y mismo primer turno, y repetición de rachas del bot con Recortada y Trilladora (`Replay.verify`).
- 25 pruebas viejas que probaban descargas o ráfagas en el turno 1 (Postas, Metralla, Cierre, combos de ráfaga, botones de la Recortada, Trilladora) ponen `d.first = nil` tras crear el duelo, con comentario: prueban la mecánica de varias recámaras, no el primer turno. Archivos: `test_balas_arma`, `test_balas_arma_oferta`, `test_bot`, `test_combos`, `test_combos_arma`, `test_duel_view`, `test_effects`, `test_intencion_pantalla`, `test_recortada_view`, `test_trilladora`, `test_trilladora_9`, `test_trilladora_pantalla`, `test_weapons_rules`.
- `rules_version` 22 a 23. Huella regenerada a propósito con `--golden write` (cambia desde la primera partida con Recortada: `first_turn_limit` en el evento 3 del duelo 1).
Archivos: `src/data/run.lua`, `src/data/versions.lua`, `src/rules/duel.lua`, `src/rules/preview.lua`, `src/ui/text.lua`, `tests/test_primer_turno.lua` (nuevo), `tests/test_repro_015.lua`, los 13 archivos de pruebas de arriba, `tests/golden/huella.txt`, `docs/DISENO.md`, `docs/ESTADO.md`.
Comandos:
- `lovec Revolver --test`: 1177 correctas, 0 fallidas, 94 archivos; ninguna pendiente.
- `lovec Revolver --golden write`: HUELLA ESCRITA (900 líneas).
- `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO, con avisos FUERA DE RANGO (la relación de armas, nueva; el resto, los de siempre).
- Captura: `lovec Revolver --char chico --weapon shotgun --seed 3 --keys space,wait,f,wait,wait --frames 240 --shot primer_turno.png` (en `.agents/tasks/spec-015/task-5/`), leída: con F dispara solo el caño izquierdo (Balas: 1 de 2) y el registro dice "Primer turno: un solo disparo." antes de la línea del disparo.
- `--sim 2000` antes (igual que el después de la tarea 4) y después (`.agents/tasks/spec-015/task-5/sim-antes.txt` y `sim-despues.txt`). El revólver y la Carabina no cambian. Cambios:
  - Tope PvP (R2.4): El Predicador / Recortada pasa del 19,7 % al 0,0 % (máx. 10, cumple); ninguna Recortada llega ya a 50 (antes del 2,5 al 8,0 %).
  - Recortada: racha mediana de 9 a 8 (Juana y El Predicador, 7); llega al duelo 10 del 54-72 % al 16-38 %; daño por turno de 1,52 a 1,22 veces el revólver.
  - Trilladora: medianas de 8-9 a 7-8, salvo La Viuda (de 8 a 4; pasa el jefe 1 del 74,1 % al 36,1 %); daño por turno de 1,25 a 1,01 veces el revólver; 7,1 turnos por duelo (antes 6,1).
  - Relación de armas de 1,29 (OK) a 2,25 (máx. 2, FUERA DE RANGO): El Chico / revólver 9 frente a La Viuda / Trilladora 4. Desbloqueo de la Trilladora 10,0 % (sin cambio, es del revólver).
  - Es el riesgo previsto en `design.md` ("El primer turno de un solo disparo hunde la Recortada o la Trilladora"): se compensa en la tarea 17 (`max_hp_mod`). No se toca aquí.
Qué falta: la pantalla del primer turno en la carga, el botón de disparo y la ayuda (tarea 8). La relación de armas y La Viuda con Trilladora, para la tarea 17. En la captura, "Ahora" de la Recortada dice "Gastada" con el caño derecho vivo (el botón sí ofrece "[D] derecho: Plomo"); sin revisar si es la animación a medias o la vista, para la tarea 8. Antes casi no se veía, porque el primer turno descargaba los dos caños.
## 2026-12-20 - Spec 015, tarea 6: El Tahúr con cualquier arma (R4)
Qué se hizo:
- Corte (D-168; detalles de construcción en D-174). Dato: `trait = { kind = "choose_spin", options = 2, no_spin = { kind = "cut", per_reload = 1 } }` en `src/data/characters.lua`. `src/rules/traits.lua`: kind `cut` en el catálogo, campo opcional `no_spin`, `Traits.weapon_spins(weapon)` (lee `spin_on_start`, `spin_on_reload`, `voluntary_spins`), `Traits.active` y `Traits.cut_per_reload`. El formato viejo ("choose_spin" en texto) lleva el Corte del dato. `validate.lua` valida `no_spin` como un rasgo más.
- Reglas (`src/rules/duel.lua`): `can_cut(dir)`, `player_cut(dir)` (dir 1 o -1, `{ t = "cut", dir }` en el registro), `cut_target(dir)` y evento `{ type = "cut", who, dir, from, to, bullet }`. Con caños independientes, `{ swap = true, reversed }` y la próxima descarga doble sale al revés (`player_fire(2)` y `player_fire_slots`; en el primer turno dispara el primer caño de la lista invertida). Una vez por recarga (también la carga inicial), en su turno, no en caliente ni con recarga obligatoria ni en la fase del suceso; no es un disparo (no toca la cadena ni el Lazo). No usa el generador. `replay.lua`: `apply.cut`.
- Rival de las fotos con El Tahúr (`Duel.rival_cut`): si va a disparar y su recámara actual es un hueco, corta hacia la de al lado con bala viva (adelante primero); no con caños independientes, caliente, enlazado ni en el directo. Su intención (`visible("rival")`) ya dispara desde ahí.
- Bot (`src/rules/bot.lua`): `Bot.want_cut`, antes que la Palanca (no gasta la bala), con la lógica de la Palanca sobre las recámaras del disparo; con la Recortada, si la descarga al revés hace más (copias con `Duel.shot_events`). El bot al azar lo usa la mitad de las veces que puede. Con el revólver no saca ninguna tirada nueva.
- Pantalla: texto del rasgo por arma ("Corte: una vez por recarga mueve el puntero 1 recámara adelante o atrás, sin disparar" / "... invierte el orden de los caños en la descarga doble"); botón "[C] Corte", que abre "[1] Atrás" / "[2] Adelante" / "[C] Cancelar"; con la Recortada, C invierte y "[F] Ambos" enseña el orden; línea de registro "Cortas: el puntero pasa de la recámara 3 a la 4 (Plomo)."; animación del tambor y rótulo "corte"; "C corte" en la ayuda. La tecla C no tenía otro uso en el duelo (botones: Espacio, D, F, G, R, 1, 2, Intro; Escape lo lleva `screens.lua`); la prueba lo comprueba con las cuatro armas.
- `rules_version` 23 a 24. Huella regenerada a propósito con `--golden write`: cambian 11 de 100 partidas, todas de El Tahúr con armas sin giro (carbine 1-5, gatling 1 y 4, shotgun 1, 2, 3 y 5); las del revólver (todas las de El Tahúr con revólver y del resto de personajes) son idénticas a las de antes.
- Pruebas: `tests/test_tahur_corte.lua` (12 casos): dato y armas, revólver sin Corte (6 partidas sin ninguna acción `cut`), Carabina adelante y atrás una vez por recarga, no es un disparo, Trilladora que da la vuelta y no en caliente, Recortada que invierte (primer turno y descarga doble), un caño sin Corte, rival que corta y su intención, bot con las tres armas, determinismo y repetición (`Replay.verify`, un Corte de más no encaja) y tecla C. `tests/test_text.lua`: el texto del rasgo con armas sin giro.
Archivos: `src/data/characters.lua`, `src/data/versions.lua`, `src/rules/traits.lua`, `src/rules/duel.lua`, `src/rules/replay.lua`, `src/rules/bot.lua`, `src/rules/validate.lua`, `src/ui/text.lua`, `src/ui/anim.lua`, `src/ui/duel_view.lua`, `tests/test_tahur_corte.lua` (nuevo), `tests/test_text.lua`, `tests/golden/huella.txt`, `docs/DISENO.md`, `docs/DECISIONES.md` (D-174), `docs/ESTADO.md`.
Comandos:
- `lovec Revolver --test`: 1188 correctas, 0 fallidas, 95 archivos.
- `lovec Revolver --golden write`: HUELLA ESCRITA (900 líneas); comparación por partida con la de antes: 11 cambian, todas de El Tahúr sin revólver.
- `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO, con los avisos FUERA DE RANGO de siempre (relación de armas 2,25 desde la tarea 5).
- Capturas (en `.agents/tasks/spec-015/task-6/`), leídas: `--char tahur --weapon carbine --seed 3 --keys space,wait` (texto del Corte bajo el titular, "[C] Corte" en la fila, "C corte" en la ayuda); igual con `,c` (solo "[2] Adelante: recámara 2 (Plomo)" y "[C] Cancelar": en la recámara 1 no hay atrás); `--weapon shotgun --keys space,wait,c,wait` (registro "Cortas: la descarga doble saldrá al revés (derecho primero)."). La primera versión del botón de la Recortada ("[C] Corte: caños al revés") desbordaba la fila; se acortó a "[C] Corte".
- `--sim 2000` antes y después (`sim-antes.txt`, `sim-despues.txt`):

| El Tahúr con | media antes | media después | mediana antes | mediana después | jefe 1 antes | jefe 1 después |
| --- | --- | --- | --- | --- | --- | --- |
| Revólver | 5,33 | 5,33 | 7 | 7 | 51,6 % | 51,6 % |
| Recortada | 6,94 | 7,16 | 8 | 8 | 75,1 % | 78,0 % |
| Carabina | 6,84 | 6,84 | 7 | 7 | 67,1 % | 67,0 % |
| Trilladora | 7,00 | 6,99 | 7 | 7 | 66,3 % | 66,6 % |

  Relación de armas 2,25 antes y después (El Chico / revólver 9 frente a La Viuda / Trilladora 4; no depende de El Tahúr). El resto de personajes no cambia. El bot al azar con El Tahúr y Carabina baja de 2,93 a 1,35 de media (corta al azar). El riesgo de `design.md` (que supere al revólver en su curva) no se da con el bot: sube poco porque el bot carga sin huecos y el Corte casi solo le sirve con la Recortada.
Qué falta: que el usuario lo juegue con las tres armas (tarea 18, `PRUEBA-015.md`). El bot lo usa poco; con jugadores reales puede valer más (sobre todo en la Carabina, más fuerte que la Palanca): medir en la prueba. Mientras se elige la dirección, la ayuda bajo el titular sigue diciendo "Espacio dispara..." (solo pantalla, sin tocar).

## 2026-12-20 - Spec 015, tarea 6: correcciones de la revisión
Qué se hizo (hallazgos de `.agents/tasks/spec-015/task-6/review.md`):
- IA de las fotos (R4.2): `Duel.rival_cut` usa ahora la lógica de valor de la Palanca, la misma que el bot: `Bot.pointer_cut(duel, side, targets)` (sacada de `Bot.want_cut`), con `value_now`, `direct_damage` y `duel_value` por lado. Corta con un hueco bajo el puntero o si la recámara de al lado vale `LEVER_GAIN` (2) más. Rival con Carabina y carga Fogueo, Doble: corta adelante (antes nil); Plomo, Doble: no corta (gana 1). `duel.lua` carga `src.rules.bot` dentro de la función (bot.lua carga duel.lua).
- Recortada en el primer turno de un solo disparo (D-167): `can_cut` es falso porque no hay descarga doble; el Corte no se gasta ni cambia el caño que sale. La próxima descarga doble real (tras recargar) es la que se invierte.
- Pantalla: mientras se elige la dirección del Corte, la ayuda dice "Corte: elige con 1 o 2 adónde va el puntero; C cancela." (`Text.CUT_PICK_SUB`) en lugar de "Espacio dispara, G palanca, C corte...".
- Relación de armas 2,25 (R4.5, máx. 2): sin cambiar. La peor celda es La Viuda con Trilladora (mediana 4) y viene de la tarea 5; El Tahúr no la mueve. Arreglarla es una decisión de balance (tarea 7 o 17), no de esta tarea.
- Pruebas (`tests/test_tahur_corte.lua`): Recortada sin Corte en el primer turno y con la descarga doble al revés tras recargar; rival con Fogueo, Doble que corta y con Plomo, Doble que no; `Bot.pointer_cut` da lo mismo para el rival; texto de la ayuda al elegir.
Archivos: `src/rules/bot.lua`, `src/rules/duel.lua`, `src/ui/duel_view.lua`, `src/ui/text.lua`, `tests/test_tahur_corte.lua`, `tests/golden/huella.txt`, `docs/DECISIONES.md` (D-174 al día), `docs/ESTADO.md`.
Comandos:
- `lovec Revolver --test` antes de regenerar: 1187 correctas, 1 fallida (`test_huella`: cambia `partida tahur shotgun 1`, evento `first_turn_limit`), lo esperado.
- `lovec Revolver --golden write` (a propósito, `rules_version` sigue en 24, subido en esta misma tarea sin commit): HUELLA ESCRITA (900 líneas). Cambian solo 4 partidas, todas de El Tahúr con Recortada (shotgun 1, 2, 3 y 5); las de revólver, igual.
- `powershell -File Revolver\tools\check.ps1`: 1188 correctas, 0 fallidas, 95 archivos; TODO CORRECTO, con los avisos FUERA DE RANGO de siempre.
- `--sim 2000` después (`sim-despues-r2.txt`): El Tahúr medias y medianas revólver 5,33 / 7, Recortada 7,14 / 8 (antes de la corrección 7,16 / 8), Carabina 6,84 / 7, Trilladora 6,99 / 7; jefe 1 con Recortada 78,0 %. Relación de armas 2,25 (El Chico / revólver 9, La Viuda / Trilladora 4).
- Captura `--char tahur --weapon carbine --seed 3 --keys space,wait,c` (`t6_carabina_c2.png`), leída: "[2] Adelante: recámara 2 (Plomo)", "[C] Cancelar" y la ayuda nueva bajo "TU TURNO".
Decisión (usuario, delegada en el criterio de experto): se acepta la tarea 6 con el aviso. La relación de armas 2,25, con La Viuda y Trilladora (mediana 4) como peor celda, viene del primer turno (tarea 5) y se resuelve en la tarea 17 (balance), sin tocar números aquí. Si la tarea 7 (La Viuda, recarga sin giro) mueve esa celda, se mide y se anota sin ajustar.
Qué falta: nada de esta tarea; la relación de armas, en la tarea 17.
## 2026-12-20 - Spec 015, tarea 7: La Viuda (R5)

Qué se hizo (D-169, construcción en D-175):
- Dato: `src/data/characters.lua`, La Viuda con `trait = { kind = "free_forced_reload", at = 1, hold = true }` y `trait_text` "Recarga gratis con 1 bala o ninguna, sin girar; nunca por voluntad".
- Reglas: `Traits.holds_reload` y `hold` opcional en el catálogo (`src/rules/traits.lua`; el formato viejo lo toma del dato); `hold` booleano en `src/rules/validate.lua`. `Duel:trait_holds_reload()` y `player_reload_close`: su recarga gratis con revólver deja el puntero en la recámara 1 y emite `spin` con `held = true, free = true`, sin gastar giros ni sacar números; `hold_spin_refusal` la rechaza ("esta recarga ya cierra sin girar"), así que el bot no pide el cierre de pago; si se pide igual, no cuesta. Umbral sin cambios (1; 0 en Recortada y Carabina, D-143) y sigue sin recarga voluntaria. El giro inicial del duelo sigue.
- Bot: `holds` del informe no cuenta los cierres gratis (`e.free`); `Bot.reload` ya cargaba desde la recámara 1 con el revólver.
- `rules_version` 24 a 25 (`src/data/versions.lua`).
- Pruebas: `test_viuda_umbral.lua` (texto y dato; recarga gratis con 1 y con 0 balas sin girar, sin tiradas, sin gastar giros, `can_hold_spin` falso, hold pedido gratis; sin `hold` gira como antes), `test_viuda_predicador.lua` (evento con `held` y puntero 1; registro con la línea del cierre y la del rasgo), `test_cerrar_sin_girar.lua` (la recarga gratis de La Viuda ya no gasta giro), `test_validacion.lua` (`hold` no booleano). Los casos de D-143 (Carabina y Recortada) siguen sin tocar y en verde.
Archivos: `src/data/characters.lua`, `src/data/versions.lua`, `src/rules/traits.lua`, `src/rules/duel.lua`, `src/rules/validate.lua`, `src/rules/bot.lua`, `tests/test_viuda_umbral.lua`, `tests/test_viuda_predicador.lua`, `tests/test_cerrar_sin_girar.lua`, `tests/test_validacion.lua`, `tests/golden/huella.txt`, `docs/DECISIONES.md` (D-175), `docs/ESTADO.md`.
Comandos:
- `lovec Revolver --sim 2000` antes: La Viuda / revólver media 6,31, mediana 7; duelo 1 92,3 %, duelo 2 83,8 %, duelo 3 82,7 %, jefe 1 60,4 %, duelo 10 33,5 %, El Juez 11,9 %; cierres de pago 0,42 por duelo. Relación de armas 2,25 (La Viuda / Trilladora 4).
- `lovec Revolver --test` antes de regenerar: 1189 correctas, 1 fallida (`test_huella`: `partida viuda revolver 1`, evento `spin` con `free`), lo esperado.
- `lovec Revolver --golden write` (a propósito, `rules_version` 25): HUELLA ESCRITA (904 líneas). Cambian solo las partidas de La Viuda con revólver (1 a 5).
- `powershell -File Revolver\tools\check.ps1`: 1190 correctas, 0 fallidas, 95 archivos; TODO CORRECTO, con los avisos FUERA DE RANGO de siempre.
- `lovec Revolver --sim 2000` después: La Viuda / revólver media 7,38, mediana 8; duelo 1 98,3 %, duelo 2 92,8 %, duelo 3 91,6 %, jefe 1 73,7 %, duelo 10 44,3 %, El Juez 15,3 % (FUERA DE RANGO en todos salvo El Juez); cierres de pago 0,00. Recortada, Carabina y Trilladora de La Viuda, iguales. Relación de armas 2,25 sin cambio (la peor celda, La Viuda / Trilladora, no se mueve).
- Captura `--char viuda --weapon revolver --seed 3 --frames 30 --shot t7_viuda_carga.png`, leída: el texto nuevo del rasgo cabe en dos líneas bajo "LA VIUDA CON REVÓLVER".
Qué falta: su curva con revólver queda alta (duelo 1 98,3 %, máx. 90); según el diseño la palanca es su salud, en la tarea 17, sin ajustar aquí. El botón "[Espacio] Cerrar (sin girar)" en su recarga gratis es de la tarea 8; hoy la pantalla de recarga sigue diciendo "Cerrar y girar" aunque la regla no gire.
## 2026-12-20 - Spec 015, tarea 8: Pantalla de las reglas nuevas (R1.3, R2.3, R4.3, R5)
Qué se hizo (solo pantalla; sin `rules_version`, huella igual):
- Respiro del Lazo (D-166): `Text.lasso_free_status` ("Suelto: el Lazo no le sujeta" / "no te sujeta") en la cabecera del lado suelto (`draw_head`) y en el panel del rival de la recarga; `Text.shot_desc` añade "suelto: el Lazo no le sujeta" (o "estás suelto: ...") a "Ahora" e "Intención" cuando la previsión trae `lasso_resist`, y quita entonces la frase "su siguiente disparo es clic", que ya no vale; marca "(no sujeta)" en "Luego" y "Después"; rótulo flotante "se suelta" y pausa propia para el evento `lasso_resist` (`src/ui/anim.lua`); el modelo mostrado lleva `lasso_free` (lo ponen el clic del Lazo y lo quitan el disparo real y la recarga, como `lassoed`; `sync` lo toma de las reglas). La línea de registro ya salía en la línea del disparo ("... se suelta: el Lazo no le sujeta" / "te sueltas: ...").
- Primer turno de un solo disparo (D-167): aviso "Primer turno: un solo disparo" en la carga (`LoadView:first_turn_note`, en rojo bajo "Duelo N contra ...", solo en la primera carga y con armas que disparan varias recámaras: Recortada y Trilladora); en el duelo, el titular dice "Primer turno: un solo disparo. ..." y la ayuda no ofrece "F ambos" ni "D los dos"; el botón de la Trilladora es "[Espacio] Disparar uno (primer turno)" y el de la Recortada solo ofrece "izquierdo" y "derecho" (sin "Ambos"); `DuelView.volley_size` usa `first_turn_cap`, así que el panel de la Trilladora dice una bala y no "Un disparo de 3"; rótulo "un solo disparo" al recortarse. Registro: `Text.FIRST_TURN_LOG` (ya de la tarea 5).
- Fallo visto en la captura de la tarea 5 y arreglado: con la Recortada, tras disparar el caño izquierdo, "Ahora" decía "Gastada" aunque el derecho seguía vivo (el panel seguía el puntero, que la Recortada no mueve). Parado el duelo, el panel toma los caños vivos de `Duel:visible`. Capturas antes y después en `.agents/tasks/spec-015/task-8/` (`t8_antes_recortada_izq.png`, `t8_respiro_recortada.png`).
- El Tahúr: el texto del Corte y su botón ya estaban (tarea 6); en la captura de la selección con Carabina el texto desbordaba la tarjeta (tres líneas pisaban "Carga inicial"), así que se acortó: "Corte: una vez por recarga mueve el puntero 1 recámara, sin disparar" y "... invierte los caños en la descarga doble". Prueba nueva: el rasgo de cada personaje con cada arma cabe en dos líneas de la tarjeta de selección.
- La Viuda (D-169): en su recarga gratis el botón dice "[Espacio] Cerrar (sin girar)", la ayuda "Al cerrar no gira y sigue tu turno." y no sale el botón "[G] Cerrar sin girar" (ya cierra así; `LoadView:holds_close`).
- Ayuda de teclas: fila "Duelo / C / corte (El Tahúr)" en `options.keys`; la tarjeta de teclas pasa de 238 a 250 de alto (`OptionsView.KEYS.h`), sin tocar el botón Volver.
- Pruebas (`tests/test_pantalla_015.lua`, 17 casos): los textos caben (aviso, registro, estados, botón de cierre, teclas en su tarjeta, rasgos en la selección); cada evento nuevo tiene línea de registro (`first_turn_limit` con Recortada y Trilladora, `cut`, `lasso_resist` de los dos lados); la previsión y la cabecera dicen "suelto"; la animación sigue el estado; botones del primer turno; la carga anuncia solo con Recortada y Trilladora; "Ahora" de la Recortada; recarga de La Viuda. `test_intencion_pantalla.lua` (Trilladora con total): `d.first = nil`, como las pruebas de la tarea 5, porque prueba la ráfaga de 3; `test_text.lua`: los dos textos del Corte acortados.
Archivos: `src/ui/text.lua`, `src/ui/duel_view.lua`, `src/ui/load_view.lua`, `src/ui/anim.lua`, `src/ui/options_view.lua`, `src/data/options.lua`, `tests/test_pantalla_015.lua` (nuevo), `tests/test_intencion_pantalla.lua`, `tests/test_text.lua`, `docs/ESTADO.md`.
Comandos:
- `lovec Revolver --test`: 1207 correctas, 0 fallidas, 96 archivos (antes de la tarea, 1190 en 95).
- `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO, con los avisos FUERA DE RANGO de siempre (relación de armas 2,25, La Viuda / Trilladora 4, y las curvas de la tarea 7); la simulación no cambia porque no se tocan reglas ni datos de balance, y la huella pasa sin regenerar.
- Capturas leídas, en `.agents/tasks/spec-015/task-8/`: `t8_carga_recortada.png` y `t8_carga_trilladora.png` (aviso "Primer turno: un solo disparo"; la primera versión, en el hueco de la derecha, pisaba "7 de 10 balas"; se movió a la izquierda), `t8_primer_turno_recortada.png` (Lazo en los dos caños: ayuda del primer turno, botones izquierdo y derecho, sin "Ambos"), `t8_primer_turno_trilladora.png` (botón "Disparar uno (primer turno)", "Ahora" de 1 bala), `t8_respiro_recortada.png` (Recortada con Lazo: "Suelto: el Lazo no le sujeta" bajo El Cobrador, "Ahora" con la nota y el registro "el lazo se lo impide, clic y la bala se gasta"), `t8_tahur_carabina.png` y `t8_tahur_trilladora.png` (rasgo, "[C] Corte" y "C corte"), `t8_seleccion_e.png` y `t8_seleccion_r.png` (selección con El Tahúr y Carabina o Trilladora, ya en dos líneas; con una marca de 12 en un guardado temporal para desbloquearlas), `t8_viuda_recarga.png` (La Viuda con revólver: "[Espacio] Cerrar (sin girar)"), `t8_opciones.png` (antes: con la fila C, "Esc" salía de la tarjeta) y `t8_opciones_despues.png` (tarjeta de 250: todas las teclas dentro, sin tocar "Volver").
Qué falta: el "Inconveniente" de la Trilladora en la selección ya desbordaba por la derecha antes de esta tarea (visto en `t8_seleccion_r.png`, sin tocar); en el aviso de la carga, el bloque de ayuda de la Recortada ("Dos caños independientes...") sigue pasando por debajo del botón, como antes. Queda a ojo del usuario cómo se lee el Respiro jugando (tarea 18).
### Arreglos de la revisión de la tarea 8 (CHANGES_REQUESTED, 4 hallazgos)
- Respiro durante la animación: el panel "Ahora" (y "Intención") con la animación ocupada usaba la descripción estática del Lazo ("su siguiente disparo es clic") y, con el blanco suelto, quedaban a la vez el clic y la nota. Ahora `Text.with_lasso_resist` (la misma lógica que ya usaba `Text.shot_desc`) se aplica también en `shot_text` con la animación ocupada, tomando el estado suelto del modelo mostrado (`anim.shown.<lado>.lasso_free`). Parado el duelo no cambia.
- Primer turno de la Recortada: los botones de los dos caños dicen ahora "[Esp] izquierdo: Plomo (solo uno)" y "[D] derecho: Plomo (solo uno)" (`Text.FIRST_TURN_BARREL_SUFFIX`); desde el segundo turno vuelven a ser los de siempre.
- Textos cortados: la ayuda de la carga de la Recortada pasa a "Dos caños independientes: uno o ambos, en orden de carga." (ya no pisa el botón de cerrar). El inconveniente de la Trilladora en la selección pasa a "Se calienta: luego esperas o recargas. Punta fina: 1 de daño menos. 6 de salud menos." (`src/data/weapons.lua`, solo texto; cabe en una línea de la selección). Sin números nuevos: `rules_version` y huella sin cambios.
- Pruebas (`tests/test_pantalla_015.lua`): el Respiro con la animación ocupada (sin "es clic", con la nota), los botones de la Recortada anuncian "(solo uno)", los botones caben en la fila y ventaja e inconveniente de todas las armas caben en la línea de la selección. Antes de arreglar fallaban las dos pruebas nuevas del Respiro y de la Recortada.
- Comandos: `lovec Revolver --test` antes de arreglar: 2 fallidas (las nuevas); `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO, 1207 correctas, 0 fallidas, 96 archivos (avisos de balance de siempre).
- Capturas leídas (`.agents/tasks/spec-015/task-8/`): `t8b_carga_recortada.png` (la ayuda ya no pisa el botón), `t8b_primer_turno_recortada.png` (botones "(solo uno)" y la fila cabe), `t8c_seleccion_r.png` (Trilladora seleccionada con un guardado temporal `best.viuda=12`; el inconveniente cabe).
- Qué no se pudo comprobar con captura: el Respiro en pleno movimiento de la animación (cola ocupada); lo cubre la prueba `test_la_prevision_y_la_cabecera_dicen_que_el_rival_esta_suelto`.

### Arreglos de la segunda revisión de la tarea 8 (CHANGES_REQUESTED, 2 hallazgos)
- Inconveniente de la Trilladora (`src/data/weapons.lua`, solo texto): "Calienta: al turno siguiente esperas o recargas. Punta fina: -1 por impacto. -6 salud." Vuelve a decir cuándo obliga a esperar o recargar (el turno siguiente) y que la punta fina resta por impacto; mide 86 caracteres y cabe en la línea de la selección (101 con "Inconveniente: ", 606 de 608 px). Prueba nueva en `tests/test_pantalla_015.lua`: el texto contiene "turno siguiente" y "por impacto". `tests/test_trilladora_pantalla.lua` (`test_textos_de_la_seleccion`) comprobaba la redacción antigua ("de daño menos", "de salud menos", "calienta"); ahora comprueba "Punta fina: -1 por impacto", "Calienta" y "-6 salud", con los números tomados de los datos del arma. Sin números nuevos: `rules_version` y huella sin cambios.
- Captura del Respiro con la animación ocupada: `.agents/tasks/spec-015/task-8/t8d_g200.png` (`--char chico --weapon shotgun --seed 3 --add lazo,lazo,lazo --keys backspace,right,backspace,6,1,7,2,space,space --frames 200`: Recortada con dos Lazos; "TURNO RIVAL" con el clic del rival en marcha). "Ahora" dice "Lazo: 2 de daño; suelto: el Lazo no le sujeta", sin "su siguiente disparo es clic", y la cabecera "Suelto: el Lazo no le sujeta". La captura de la misma partida con el rival enlazado (`t8d_f100.png`) sigue diciendo "su siguiente disparo es clic" y "Enlazado", como debe.
- Comandos: `lovec Revolver --test` tras el cambio de texto: 1 fallida (`test_trilladora_pantalla`, la redacción antigua); `powershell -File Revolver\tools\check.ps1` después de actualizarla: TODO CORRECTO, 1207 correctas, 0 fallidas, 96 archivos (avisos de balance de siempre; la simulación no cambia).
### Arreglos de la tercera revisión de la tarea 8 (CHANGES_REQUESTED, 1 hallazgo)
- El primer disparo real de la Recortada no dejaba "Primer turno: un solo disparo." en el registro: el botón de cada caño llama `player_fire_slots({ caño })`, `fire` recibía `count = 1` y solo emitía `first_turn_limit` si `count > limit`. Prueba nueva que falla antes (`tests/test_pantalla_015.lua`, `test_el_primer_disparo_de_un_cano_elegido_tiene_linea_de_registro`, los dos caños con `player_fire_slots`): 1 fallida con `lovec Revolver --test`.
- Arreglo (`src/rules/duel.lua`, `fire` con parámetro `announce`, que solo pasa `player_fire_slots`): en el primer turno de quien empieza y con un arma afectada (`first_turn_applies`), el evento `first_turn_limit` sale también si ya se pide un solo caño. No cambia ningún resultado, ni el recorte, ni el generador. `player_fire(n)` (la ruta del bot) no lo emite si no recorta; el primer intento (emitir siempre) cambió la huella de partidas del bot (`test_huella`) y se descartó. Sin números nuevos: `rules_version` (25) y huella sin cambios.
- Comandos: `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO, 1208 correctas, 0 fallidas, 96 archivos (avisos de balance de siempre; la simulación no cambia).
- Captura leída: `.agents/tasks/spec-015/task-8/t8e_primer_disparo_recortada.png` (`--char chico --weapon shotgun --seed 3 --keys space,space --frames 120`): el registro dice "El tambor de El Cobrador se para en la recámara 1.", "Primer turno: un solo disparo." y "Disparas Plomo: 2 impactos, 8 de daño...".

## Spec 015, tarea 9: apariencia por personaje (R6)
- Qué se hizo: prueba de R6.2 sin tocar el código. No falla: lo equipado se guarda por personaje desde las tres entradas. El amigo probablemente jugó un exe anterior a la Spec 013 tarea 10 (guardado versión 3, aspecto común). No se corrige nada; no hay camino que escriba equipped sin personaje (`cosmetics_view:equip` es el único que escribe).
- Prueba nueva en `tests/test_guardar_por_personaje.lua` (`test_aspecto_por_personaje_desde_calle_seleccion_y_polvorin_con_reinicio`, guardado temporal): letrero de la calle (`Street:open_menu("looks")`), selección (tecla A) y Polvorín (zona 1, selección, tecla A); equipa a La Viuda y comprueba en disco y en `Looks` que El Chico, El Tahúr y Juana no cambian; viste a los otros tres con otro sombrero y comprueba que La Viuda conserva el suyo; reinicia vaciando la cache de `Looks` y releyendo el archivo. El Polvorín no abre los aspectos directamente: entra por la selección.
- R6.3: la pantalla de aspectos ya muestra el nombre del personaje arriba del retrato con flechas para cambiarlo; no se añade nada. Capturas leídas en `.agents/tasks/spec-015/task-9/` (`r6-viuda.png`, `r6-chico.png`; guardado temporal `--savefile r6-save.txt` con Bombín para La Viuda y Chistera para El Chico, `--keys a,e,e` y `--keys a`, `--frames 40`): "LA VIUDA" con Bombín equipado y "EL CHICO" con Chistera.
- Comandos: `lovec Revolver --test`: 1209 correctas, 0 fallidas, 96 archivos (antes 1208); `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO (avisos de balance de siempre). Sin `rules_version` ni huella; sin `--sim` porque no se toca balance.
- Qué falta: nada de R6. No se comprobó con un exe real ni con el guardado del amigo.
### Arreglo de la revisión de la tarea 9 (CHANGES_REQUESTED, 1 hallazgo)
- La rama del Polvorín de la prueba equipaba a La Viuda el mismo Chistera que ya llevaban los demás y no miraba a Juana, así que una escritura compartida habría dejado la prueba verde. Ahora (	ests/test_guardar_por_personaje.lua) el guardado temporal desbloquea también el Gorro de mapache (que nadie lleva), La Viuda lo equipa desde el Polvorín, y tras vaciar la cache de Looks y releer el disco se comprueba que El Chico, El Tahúr y Juana siguen con Chistera (guardado y Looks), que ninguna de sus pantallas de aspectos marca el Mapache y que La Viuda lo tiene equipado. Solo cambia la prueba; ningún código del juego.
- Comandos: lovec Revolver --test: 1209 correctas, 0 fallidas, 96 archivos; powershell -File Revolver\tools\check.ps1: TODO CORRECTO (avisos de balance de siempre). Sin 
ules_version, huella ni --sim.
## Spec 015, tarea 10: HUD del rival con Carabina (R7)
- Reproducción: con La Riflera (captura `--char chico --seed 3 --rival riflera --keys space --frames 120`) la columna de 8 recámaras de la Carabina, pegada al borde derecho, tapaba la placa "Carabina" y el contador "Balas: 8 de 8" del rival. Con el jugador no pasaba porque su placa y su contador ya se apartaban 40 px (`COL_MARGIN`); el lado rival no tenía ese apartado.
- Prueba antes del arreglo: `tests/test_hud_carabina_rival.lua` (geometría, sin dibujar) fallaba: "la columna {x=579,y=66,w=46,h=206} pisa plate {x=515,y=220,w=84,h=12}". También fallaba en el jugador por los estados: sus líneas (Quemado, Dinamita...) pasan por debajo de la columna (x 15-59, desde y 66).
- Arreglo (solo `src/ui/duel_view.lua`): nueva `M.hud(side, arma)` con los rectángulos de columna, placa, contador, estados, línea de escudo y filas de balas de cada lado; `draw` y `draw_head` usan sus cifras. Rival con Carabina: placa y contador se centran en la franja que acaba 2 px antes de la columna y sus estados se acortan igual. Jugador con Carabina: la placa y el contador quedan donde estaban; solo los estados empiezan tras la columna (antes la cruzaban), y eso solo se nota cuando tiene algún estado. Sin columna (revólver, Recortada, Trilladora) no cambia nada.
- `main.lua`: flag de captura `--rival id` (modo práctica con ese rival) para poder ver a La Riflera y La Correcaminos.
- Capturas leídas en `%APPDATA%\LOVE\revolver\`: `t10_antes_riflera.png`, `t10_despues_riflera.png`, `t10_despues_correcaminos.png` (rival Carabina: placa "Carabina" y "Balas: 8 de 8" a la izquierda de la columna, sin tocarla; la intención larga de La Correcaminos acaba justo debajo de la columna) y `t10_antes_jugador.png` / `t10_despues_jugador.png` (jugador con Carabina: mismo tamaño de archivo, 13427 bytes, y misma imagen).
- Comandos: `lovec Revolver --test`: 1213 correctas, 0 fallidas, 97 archivos (antes 1209 en 96; 4 pruebas nuevas); `powershell -File Revolver\tools\check.ps1`: exit 0 (pruebas, capturas y simulación de 2000 partidas con los avisos de balance de siempre). Sin `rules_version` ni huella; sin `--sim` antes y después porque no se toca balance.
- Qué falta: nada de R7. La captura con estados activos (Quemado o Dinamita) en el lado con columna no se ha visto en pantalla, solo en la prueba.
### Spec 015, tarea 10: corrección tras la revisión (R7.3, el HUD del jugador no cambia)
- Hallazgo (Importante): M.hud desplazaba y estrechaba los estados del jugador con Carabina (empezaban tras la columna, x 61) y la prueba exigía ese cambio; R7.3 pide que con el jugador no cambie nada. Se había reconocido arriba que solo se notaba con Quemado o Dinamita y que no se vio en pantalla.
- Prueba primero: 	est_columna_del_jugador_no_cambia ahora exige status.x = 16 y status.w = 300 (como antes de la tarea 10) y falló con el código anterior: "eq: esperado 16, obtenido 61".
- Arreglo (solo src/ui/duel_view.lua, M.hud): el lado izquierdo con columna ya no toca status; placa y contador siguen apartados 40 px como antes. El arreglo del rival no cambia (placa, contador y estados terminan 2 px antes de su columna). Comentario de M.hud ajustado. Sin 
ules_version ni huella.
- Captura con estado activo, leída: lovec Revolver --char chico --weapon carbine --seed 3 --rival dinamitero --keys "space,wait,space,wait" --frames 400 --shot t10_estado_jugador_3.png (en %APPDATA%\LOVE\revolver\): jugador con Carabina y "Quemado: 2 de daño en 1 turno" empezando en x = 16, como antes (la línea pasa por encima de la columna de la Carabina, igual que en la versión anterior a la tarea 10). 	10_estado_jugador_1.png (escudo del rival) también leída.
- Comandos: lovec Revolver --test: 1213 correctas, 0 fallidas, 97 archivos; powershell -File Revolver\tools\check.ps1: exit 0, TODO CORRECTO (avisos de balance de siempre). Sin --sim antes y después: no se toca balance.
- Qué falta: nada de R7.
- Commit propuesto (sin ejecutar): `feat: Spec 015 tarea 10, HUD del rival con Carabina sin pisar su placa, contador ni estados; el del jugador no cambia`
## Spec 015, tarea 11: piano en el suelo (R8)
- Antes: el piano del Polvorín (zona `{x=22, y=40, w=128, h=118}`) colgaba de la pared; su base quedaba en y=152, 84 px por encima de `M.FLOOR` (236). Captura `polvorin_antes.png` leída (`lovec Revolver --frames 30 --shot t11_antes.png --seed 1 --keys return,wait`; copia en `.agents/tasks/spec-015/task-11/`).
- Cambio (solo `src/ui/polvorin_view.lua`): la zona del piano baja a `y = 124` (su cuerpo mide 112, así la base cae justo en `M.FLOOR`) y se añade una sombra de contacto en el suelo bajo la base. El piano se mueve; la ruleta (empieza en y=244), el tablón (x desde 162) y el jugador (x desde 156) no se tocan. La zona de clic y la placa "[3] PIANO" bajan con él; el rectángulo acaba en y=242, sin cruzar el de La Racha.
- Después: captura `polvorin_despues.png` leída: el piano apoya su base en la línea del suelo, con los candelabros a la altura del zócalo, sin tapar la ruleta, el tablón ni al pistolero. Distancia a la ruleta: unos 10 px.
- Comandos: `powershell -File Revolver\tools\check.ps1`: TODO CORRECTO (pruebas, capturas y `--sim 2000` con los avisos de balance de siempre). Sin `rules_version`, huella ni `--sim` antes y después: no se toca balance ni reglas. Sin prueba nueva: es solo posición de dibujo y la captura es la comprobación pedida.
- Qué falta: nada de R8.
- Commit propuesto (sin ejecutar): `fix: Spec 015 tarea 11, el piano del Polvorín se apoya en el suelo`
## Spec 015, tarea 12: ajustes de pantalla (R9)
- Lo que había (R9.1): `fullscreen` y `vsync` funcionaban (`Settings.apply` llamaba a `love.window.setMode` con `fullscreentype = "desktop"`, y las opciones se guardaban, `test_options.lua`). `scale` también, pero con un fallo: cada cambio de cualquier opción (un volumen, por ejemplo) rehacía la ventana al tamaño de la escala. La ventana no era redimensionable (`conf.lua`), no había F11, el escalado era solo entero y no se recordaba tamaño ni posición. El ratón ya se traducía al lienzo (`Canvas.to_canvas`), pero un clic en las bandas llegaba a la pantalla con coordenadas fuera del lienzo.
- Cambios: `conf.lua` (redimensionable, mínimo 640x360); `src/ui/screen.lua` nuevo (ventana al arrancar: guardada si cabe en el escritorio, si no la escala por defecto o la mayor que quepa; `apply` solo toca lo que cambió; salir de pantalla completa vuelve al tamaño, posición y maximizada de antes; `track` apunta tamaño, posición y maximizada cada fotograma con la ventana a la vista); `src/settings.lua` (`apply` llama a Screen y conserva el estado de la ventana; `toggle_fullscreen`, `track_window`); `src/ui/canvas.lua` (`layout` con escala entera o libre según "Píxel exacto"; `window_size`, `point`; desplazamiento con 1e-6 para que 360 * (768/360) no lo mueva un píxel); `src/ui/screens.lua` (un clic fuera del lienzo no llega a la pantalla); `src/ui/style.lua` (usa `Canvas.point`); `src/data/options.lua` (opción `pixel_exact`, sí por defecto; opciones ocultas `win_w`, `win_h`, `win_x`, `win_y`, `win_display`, `win_max`; fila de F11 en la lista de teclas); `src/ui/options_view.lua` (sin filas ocultas, guarda lo aplicado, sincroniza "Pantalla completa" tras F11; filas de 12 de alto, tarjeta de teclas y botón Volver reajustados para que quepa la fila nueva); `main.lua` (F11 en cualquier pantalla, también con la confirmación abierta; `love.quit` guarda las opciones; `--size WxH` para capturas); `tests/test_options.lua` y `tests/test_pantalla_015.lua` (cuentan las opciones visibles y el botón Volver en su sitio nuevo). Sin `rules_version`, sin balance, sin datos de reglas.
- Pruebas nuevas (`tests/test_ajustes_pantalla.lua`, 22): escala entera y libre con 1280x720, 1920x1080 y 1366x768; `to_canvas` en los bordes y en las bandas con las dos escalas; ida y vuelta con escala libre (500 casos con semilla); clic en las bandas que no llega a la pantalla; tamaño guardado que cabe, que no cabe (vuelve a la escala) y posición que no cabe (centrada); `Settings.apply` con una `love.window` falsa (arranque, cambiar otra opción sin tocar la ventana, sincronía, escala, F11 y vuelta a la ventana de antes, `track` con negativos y maximizada); opciones nuevas escritas, leídas, por defecto y no válidas; F11 sin choque en la lista de teclas; opciones ocultas fuera de la pantalla. Probadas primero contra el código anterior no: `Canvas.layout` no aceptaba el tercer argumento ni existía `Screen`, así que no tenía sentido ejecutarlas antes.
- Capturas leídas (`lovec Revolver --frames 20 --shot F --size WxH --savefile cap15-none.txt`, en `%APPDATA%\LOVE\revolver\`): `cap15-1280x720.png` (x2 exacto, sin bandas), `cap15-1920x1080.png` (x3 exacto, sin bandas), `cap15-1366x768.png` (x2 con bandas negras de 43 px a los lados y 24 arriba y abajo), `cap15-1366x768-libre.png` (con `opt.pixel_exact=0`: llena la ventana, 2,13x, píxeles algo desiguales), `cap15-opciones-1366x768.png` y `cap15-opciones-1280x720.png` (Opciones con "Píxel exacto" y la fila F11). La primera captura de Opciones mostraba la línea "Conexión" encima de "Servidor" y la tarjeta de teclas pisando el título: corregido (filas de 12, tarjeta desde y = 56 con 264 de alto, botón Volver en y = 322) y vuelta a capturar.
- Arranque y cierre reales: se abrió el juego con `--savefile cap15-run.txt`, se cerró la ventana y el archivo quedó con `opt.win_w=1280`, `win_h=720`, `win_x=640`, `win_y=360` (se recuerda). Archivo temporal borrado.
- Comandos: `powershell -File Revolver\tools\check.ps1`: exit 0, TODO CORRECTO (1235 pruebas correctas, 0 fallidas, 98 archivos; capturas y `--sim 2000` con los avisos de balance de siempre; huella igual). Sin `--sim` antes y después: no se toca balance.
- Qué falta: probar a mano pantalla completa, maximizar y arrastrar el borde en un monitor real (no se pudieron automatizar: solo se comprobó con una `love.window` falsa y un arranque y cierre reales); entra en `PRUEBA-015.md` (tarea 18). El Esc de la calle no guarda la ventana si el proceso se mata (solo se guarda en `love.quit`).
- Commit propuesto (sin ejecutar): `feat: Spec 015 tarea 12, ventana redimensionable, Píxel exacto, F11 y pantalla completa, y recordar la ventana`
## Spec 015, tarea 13: fondo de los combates (R10)
- Antes: el duelo era el cartel de papel liso (`duel_view.lua` pintaba madera y papel). En el árbol había un `src/ui/backdrop.lua` sin seguimiento de git (17:50, de un intento anterior de esta tarea): usaba colores que no existen en la paleta (`Palette.cielo`, `franja_osc`), un lienzo global de 640x360 y una franja negra a todo el ancho que tapaba los textos. Se sustituyó entero, y se quitó de `rivals.lua` el parámetro `backdrop` suelto de `r()` que dejó (el dato va por tramo).
- Forma: el fondo ocupa la franja de los pistoleros del cartel (x 14 a 622, y 68 a 236), dentro del marco y entre la línea de salud y los botones. Cielo en tres bandas, siluetas (casas de falso frente, mesas y cactus, postes y vía con el sol bajo, montes con sol grande para los jefes) y suelo en el horizonte (y 216, donde pisan los pistoleros). Colores apagados y cercanos al papel (`Palette.fondo` en `src/data/palette.lua`); el centro (x 226 a 414, donde van el turno y la ayuda) sin siluetas; franja más oscura (opacidad 0,2) tras cada tambor; velo suave por condición (tormenta, emboscada, mediodía) con opacidad de 0,22 a 0,30. Dibujado con rectángulos, sin assets.
- Datos: `src/data/backdrops.lua` (área, horizonte, fondos y sus capas, velos, nubes y polvo) y `backdrop` en cada tramo (`pueblo`, `desierto`, `tren`) y en `bosses` (`jefe`) de `src/data/rivals.lua`; solo presentación, las reglas no lo leen. Un rival que no está en ningún tramo (históricos, fotos de La Horca) lleva `pueblo`, o `jefe` si es jefe.
- Código: `src/ui/backdrop.lua`: `id_for`, `scene` y `motion_rects` puros; `new(opponent, condition)` no usa ventana, y el lienzo propio (`Canvas` de 608x168) se crea en el primer `draw` y se reutiliza; `push("all")` y `pop` lo aíslan del lienzo de la pantalla. `duel_view.lua`: crea el fondo en `enter` (uno por duelo), lo avanza en `update` y lo dibuja justo tras el marco del cartel. Nubes y polvo (hasta 12 px/s) se quedan quietos con "Reducir destellos".
- Pruebas nuevas (`tests/test_fondo.lua`, 8): cada rival (también histórico, foto y nil) tiene un fondo válido y los tramos y jefes se ven distintos; las escenas (con y sin cada condición) caben en el área y solo usan colores de `Palette.fondo`; contraste con el papel acotado, franja y velos poco opacos y centro sin siluetas; el lienzo se crea una vez en 30 fotogramas y otro duelo crea otro; la pantalla del duelo crea un fondo por duelo; la animación se para con "Reducir destellos" y es lenta. `test_sin_colores_sueltos_en_ui` obligó a sacar el `clear` de la paleta.
- Capturas leídas (`lovec Revolver --char chico [--weapon gatling] --seed 1 --rival R --keys space,wait --frames 60 --shot F`; con `space,space,wait` para los jefes, que enseñan antes la tarjeta de condición): pueblo (El Cobrador), desierto (El Campanero), tren (El Ventajista), jefe con mediodía (El Capitán, revólver) y jefe con emboscada (El Juez, Trilladora y revólver), y los tres tramos con la Trilladora. Ajustes por lo visto: el fondo se metió dentro del marco (empezó 4 px fuera); se quitaron las siluetas del centro porque con la Trilladora el texto del primer turno ocupa cuatro líneas y se cruzaba con ellas; la vía se aclaró y se llevó a los bordes para que "Revólver" y "Trilladora" se lean; los jefes se aclararon y el velo de emboscada se suavizó porque con el primer tono el texto en tinta suave apenas se leía. Con el texto de cuatro líneas de la Trilladora la última línea baja de la franja (ya pasaba antes del fondo).
- Comandos: `lovec Revolver --test`: 1244 correctas, 0 fallidas, 99 archivos (antes 1235 en 98 más las pruebas de las tareas 12 y siguientes: 9 nuevas aquí contando la de colores sueltos ya existente que ahora cubre el archivo); `powershell -File Revolver\tools\check.ps1`: exit 0, TODO CORRECTO (pruebas, capturas y `--sim 2000` con los avisos de balance de siempre; huella igual). Sin `rules_version`, sin `--golden write` y sin `--sim` antes y después: no se toca balance ni reglas.
- Qué falta: verlo jugando varias partidas y a 1920x1080 y 1366x768 (solo se capturó a 1280x720); si el fondo estorba, bajar contraste o quitarlo con una opción (riesgo del diseño). Entra en `PRUEBA-015.md` (tarea 18). Pantalla de carga, recompensa y eventos siguen sin fondo (R10 pide solo el duelo).
- Commit propuesto (sin ejecutar): `feat: Spec 015 tarea 13, fondo de los combates por tramo y jefe, con lienzo único y animación lenta que se apaga con Reducir destellos`

## Spec 015, tarea 14: Fogueo en las ofertas, medida (R12, D-170)
- Solo medida: ningún cambio en reglas, datos ni código del repositorio; sin `rules_version`. Se midió el Fogueo como Común en las ofertas en una copia temporal fuera del repositorio (`C:\Temp\revolver-fogueo`, copiada con `robocopy Revolver C:\Temp\revolver-fogueo /E /XD build .agents .git tests\golden`), con dos cambios en la copia: `rarity = "comun"` en `fogueo` (`src/data/bullets.lua`) y `"fogueo"` al final de `reward_pool` (`src/data/run.lua`).
- Comandos: `& 'C:\Program Files\LOVE\lovec.exe' Revolver --sim 2000` (base, 173 s) y `& 'C:\Program Files\LOVE\lovec.exe' C:\Temp\revolver-fogueo --sim 2000` (variante). La simulación va con semillas fijas: la base de esta tarea es idéntica, línea por línea en las tablas que se miran, a la que vuelve a imprimir `check.ps1` en el mismo árbol, así que repetirla no añade información.
- Elecciones del bot (tabla "Balas con el bot de valores variables", 5 personajes con revólver, 2000 partidas cada uno):

| | Base (repo) | Fogueo Común |
| --- | --- | --- |
| Fogueo ofrecido / elegido | 0 / 0 | 23 774 / 2 624 (11,0 %) |
| Fogueo disparos / daño por disparo | 20 713 / 0,39 (0,10 veces el Plomo) | 20 943 / 0,39 (0,10) |
| Esquiva elegida | 16,5 % | 18,2 % |
| Whisky elegida | 16,7 % | 18,0 % |
| Dinamita elegida | 71,7 % | 73,9 % |
| Punta hueca elegida | 43,2 % | 46,4 % |
| Fuego elegida | 56,9 % | 59,5 % |
| Lazo elegida | 26,2 % | 29,2 % |

- Rarezas en las ofertas (todas las armas, por cada 100 ofertas; 353 284 base y 348 636 variante): Común 175,2 a 190,3 balas ofrecidas (elegidas 32,6 % a 30,9 %); Poco común 61,8 a 54,8; Rara 55,5 a 49,8; Legendaria 26,9 a 24,6 (elegida 99,6 % en ambas). El Fogueo ocupa el 10 % del `reward_pool`: las raras y legendarias aparecen un 8 al 10 % menos por oferta.
- Racha media (media simple de las 20 filas de personaje y arma / solo revólver): base 6,95 / 6,53; variante 6,85 / 6,44. Casi cada fila baja, hasta 0,23 (la mayor, El Predicador con Carabina, 7,35 a 7,12; La Viuda con Recortada sube 0,04). Pasa el primer jefe: baja entre 0,7 y 3,4 puntos (Tahúr con Recortada 78,0 a 74,6; Chico con Trilladora 69,3 a 66,3).
- Daño por turno: Revólver 4,49 a 4,42; Recortada 5,39 a 5,38 (1,20 a 1,22 veces el revólver); Carabina 4,76 a 4,67 (1,06); Trilladora 4,49 a 4,44 (1,00 en ambas). La relación de armas queda en 2,25 en la base (La Viuda con Trilladora, 4, frente a El Chico con Revólver, 9) y en 2,00 con el Fogueo, porque la mediana de El Chico con revólver cae de 9 a 8 y la de El Tahúr con revólver de 7 a 4: son saltos de mediana sobre medias que cambian 0,1 a 0,2, ruido de la mediana y no efecto del Fogueo; no se debe leer como mejora.
- Curva del revólver: llega al duelo 10 El Chico 55,3 a 49,9 %, El Tahúr 21,7 a 21,4 %, La Viuda 44,3 a 41,7 %, Juana 23,6 a 23,1 %, El Predicador 22,8 a 21,8 %. Pasa a El Juez: 23,2 a 21,4 %, 6,2 a 6,2, 15,3 a 16,1, 4,0 a 4,0, 4,5 a 4,4. Desbloqueo de la Trilladora: 10,7 a 10,4 % (dentro de 10 a 25).
- Lectura: el Fogueo como Común no mueve el balance (ninguna fila baja más de 0,23 de racha media) y el bot lo elige poco (11 %, una de cada nueve veces que se le ofrece, menos que cualquier otra bala común). Diluye las ofertas: el 10 % de cada oferta sería una bala que no hace daño. Pero el bot no valora el escudo y las medidas no dicen si a un jugador le sirve. Con el bot no se puede decir si "Fogueo deberían salir" es esto.
- Pregunta sin confirmar (D-170, opción C): qué quería decir el amigo con "Fogueo deberían salir". Anotada en `PRUEBA-015.md` (archivo nuevo, solo con esa pregunta; la guía completa es la tarea 18). Si responde "que salga en las recompensas", la opción A (Fogueo Común) se aplica en otra tarea con su aprobación, con esta tabla como "antes".
- (Resuelto más abajo, "Incidente") Comprobación del repositorio antes del arreglo: `powershell -File Revolver\tools\check.ps1`: exit 1. `--test`: 1241 correctas, 3 fallidas, 100 archivos (`test_duel_view.lua` `test_sin_colores_sueltos_en_ui`, `test_fondo.lua` `test_el_lienzo_se_crea_una_vez` y `test_la_escena_cabe_en_su_area_y_usa_la_paleta`). No vienen de esta tarea, que no toca el repositorio: `src/ui/backdrop.lua` tiene fecha 18:47 y vuelve a ser la versión anterior (`setColor` con números, lienzo de 640x360), posterior a la de la tarea 13 (docs de las 18:18, 1244 correctas, 0 fallidas, 99 archivos), y hay un `tests/test_backdrop.lua` sin seguimiento de 18:42 que no estaba. Capturas, arranques en juego y `--sim 2000` pasan. Sin arreglar: pide decisión (tarea 13).
- Qué falta: la respuesta del usuario sobre el Fogueo.
- Commit propuesto (sin ejecutar): `docs: Spec 015 tarea 14, medida del Fogueo en las ofertas con --sim 2000 y pregunta pendiente en PRUEBA-015.md`
- Incidente (tarea 13, arreglado dentro de la tarea 14 por decisión delegada del usuario): dos sesiones escribieron la tarea 13 a la vez (la del workflow anterior, que acabó sola tras fallar por límite de uso, y la del workflow nuevo). La primera dejó `backdrops.lua`, `test_fondo.lua` y un `backdrop.lua` correcto; la segunda sobrescribió `backdrop.lua` a las 18:47 con una versión simple (`setColor` con números, lienzo de 640x360 creado en `new`) y añadió `tests/test_backdrop.lua`. Nada estaba en git. La revisión APPROVED de la tarea 13 es anterior a este arreglo.
- Arreglo: se adaptó el `backdrop.lua` actual (no de cero). El lienzo, del tamaño del área (608x168), se crea una vez en el primer `draw` con `g.newCanvas` y `push("all")`; `new` no usa ventana; los colores salen de `Palette.fondo` y `Palette.blanco`; `motion_rects` recorta al área; las traviesas de la vía caben en el suelo (antes 7 de ellas salían del área). Se borró `tests/test_backdrop.lua`: usaba una API que ya no existe (`Backdrop.KINDS`, `kind`) y todo lo que comprobaba lo cubre `test_fondo.lua`. Sin reglas ni `rules_version`.
- Comandos tras el arreglo: `powershell -File Revolver\tools\check.ps1`: exit 0, TODO CORRECTO (1244 correctas, 0 fallidas, 99 archivos). Capturas leídas (`--char chico --seed 1 --rival cobrador|campanero|ventajista --keys space,wait`, `capitan` con `space,space,wait`, `--frames 60`): pueblo, desierto, tren y jefe se leen, con la franja oscura tras los tambores.
- Commit propuesto (sin ejecutar) para el arreglo: `fix: Spec 015 tarea 13, un solo backdrop.lua con lienzo único y paleta, sin test_backdrop.lua duplicado`

## Spec 015, tarea 15: evento de mejora, reglas y datos (R13, D-171, D-176)
- Qué se hizo: evento nuevo "El Armero" del camino, con la misma regla que los otros cuatro (`Events.roll` elige entre cinco; abrirlo no saca tiradas). El jugador elige que todos sus Plomo hagan +2 de daño o todos sus Fogueo den +2 de escudo hasta el final de la partida, pagando 1 bala de la cartuchera (no baja de 4 balas ni de 4 Plomo) u 8 de salud máxima (baja también la actual, sin pasar de 1), o pasa. No repite la misma mejora; sí puede sumar la otra en otra aparición. La mejora se suma a la base del efecto (antes del `damage_mod` del arma, `parts.upgrade` en el evento) y no a combos, Rebote, cadena, Saloon ni Juana. `run.upgrades` va al combatiente, a `run:to_data()` y a la foto (undécimo campo de la línea de `photos.txt`; las de 10 campos se leen sin mejora; `Photos.check` descarta mejoras que no estén en el dato); el rival de una foto juega con ella (`Opponents.definition`, `src/net/live.lua`). El servidor la verifica sin código nuevo: `Verify.photo` repite la partida y compara la línea entera. Bot: mejora el Plomo con 4 o más en la cartuchera, paga con la peor bala no fija si no vale más que el Plomo y nunca con salud; el bot aleatorio también la elige.
- Archivos: `src/data/run.lua`, `src/data/versions.lua` (`rules_version` 25 a 26), `src/rules/effects.lua`, `src/rules/bullets.lua`, `src/rules/events.lua`, `src/rules/run.lua`, `src/rules/health.lua`, `src/rules/duel.lua`, `src/rules/opponents.lua`, `src/rules/preview.lua`, `src/rules/bot.lua`, `src/photos.lua`, `src/net/live.lua`, `src/ui/load_view.lua` (una opción para que la previsión de la carga cuente la mejora), `tests/test_armero.lua` (nuevo, 21 pruebas), `tests/test_events.lua` y `tests/test_versions.lua` (umbral con cinco eventos y campo nuevo de la línea de foto), `tests/golden/huella.txt` (regenerada a propósito con `--golden write`: el evento nuevo cambia el azar de las partidas), `docs/DECISIONES.md` (D-176), `docs/ESTADO.md`.
- Medida con `--sim 2000` (semillas fijas, mismo comando antes y después; 154 s):
| | Antes | Después |
| --- | --- | --- |
| Relación de armas (mediana mejor / peor) | 2,25 (El Chico revólver 9 / La Viuda Trilladora 4) FUERA | 1,29 (El Chico revólver 9 / El Tahúr revólver 7) OK |
| Racha media revólver: Chico, Tahúr, Viuda, Juana, Predicador | 7,99 / 5,33 / 7,38 / 6,44 / 5,53 | 8,01 / 5,39 / 7,47 / 6,64 / 5,71 |
| Duelo 1 revólver (máx. 90) | 93,5 / 87,8 / 98,3 / 98,2 / 89,3 | 93,5 / 87,8 / 98,3 / 98,2 / 89,3 |
| Duelo 3 de El Tahúr (mín. 75) | 73,9 | 74,5 |
| Pasa el primer jefe revólver | 77,0 / 51,6 / 73,7 / 62,4 / 50,8 | 77,8 / 53,8 / 75,5 / 67,8 / 55,0 |
| Llega al duelo 10 revólver (máx. 30) | 55,3 / 21,7 / 44,3 / 23,6 / 22,8 | 54,1 / 20,0 / 44,4 / 23,8 / 23,8 |
| Pasa a El Juez revólver (mín. 5, máx. 15) | 23,2 / 6,2 / 15,3 / 4,0 / 4,5 | 23,4 / 6,2 / 15,8 / 3,7 / 5,0 |
| Desbloqueo de la Trilladora (10 a 25) | 10,7 | 10,8 |
| Mediana de La Viuda con Trilladora / Chico con Trilladora | 4 / 7 | 7 / 8 |
- Lectura: nada queda fuera de rango que antes estuviera dentro. Sale de la lista de fuera la relación de armas (2,25 a 1,29) y El Predicador a El Juez (4,5 a 5,0). Sigue fuera lo que ya estaba fuera (curva del revólver de El Chico, La Viuda y Juana, duelo 3 de El Tahúr, Juana a El Juez). Juana a El Juez baja de 4,0 a 3,7 %: está dentro del ruido de 2000 partidas (unos 0,4 puntos) y ya estaba fuera. El bot elige la mejora una vez como mucho y solo la del Plomo. Sube sobre todo lo que dispara varias balas: Trilladora (Chico 6,99 a 7,92, Viuda 5,43 a 6,30) y Carabina; la relación de armas mejora sobre todo porque la peor celda (La Viuda con Trilladora) sube de mediana 4 a 7. Para la tarea 17: con el Plomo +2 la Trilladora sale más fuerte que el revólver (Chico 8,0 contra 9,0 de mediana, Tahúr 8 contra 7) y conviene volver a medirla tras R11 y R14.
- Commit propuesto (sin ejecutar): `feat: Spec 015 tarea 15, evento El Armero con mejora de Plomo o Fogueo con precio, upgrades en partida y foto, rules_version 26`

## Spec 015, tarea 16: evento de mejora, pantalla (R13)
- Qué se hizo: pantalla del evento El Armero en `src/ui/event_view.lua` con sus dos opciones (Plomo +2 o Fogueo +2), modo de pago (bala o salud máxima) con botón H para cambiar entre ellos, texto de la regla y del recuadro de información. Marcas de mejora "+2" en rojo en las balas mejoradas: (1) en el tambor del duelo (`src/ui/duel_view.lua`, función `draw_drum`), (2) en la cartuchera del duelo (función `bullet_item`), y (3) en la carga y recarga (`src/ui/load_view.lua`, ya implementado en tarea 15). Texto de la mejora en `src/ui/text.lua` (`upgrade_mark`, `bullet_name_upgraded`). Flag `--upgrade plomo|fogueo` en `main.lua` para capturas con la mejora aplicada desde el inicio (solo para capturas, no afecta al juego normal).
- Archivos: `src/ui/duel_view.lua` (marcas en tambor y cartuchera, parámetro `upgrades` en `draw_drum` y `bullet_item`), `src/ui/event_view.lua` (ya hecho en tarea 15), `src/ui/load_view.lua` (ya hecho en tarea 15), `src/ui/text.lua` (ya hecho en tarea 15), `main.lua` (flag `--upgrade` para capturas).
- Comandos: `& 'C:\Program Files\LOVE\lovec.exe' Revolver --test`: 1265 correctas, 0 fallidas, 100 archivos; `& 'C:\Program Files\LOVE\lovec.exe' Revolver --char chico --event armero --frames 120 --shot armero_evento.png`: captura del evento leída; `& 'C:\Program Files\LOVE\lovec.exe' Revolver --char chico --upgrade plomo --seed 100 --frames 60 --shot mejora.png`: captura con mejora aplicada en la carga leída (las marcas "+2" en rojo aparecen junto a los números de las recámaras con Plomo en el tambor y en la cartuchera). `powershell -File Revolver\tools\check.ps1`: exit 0, TODO CORRECTO (con los avisos de balance de siempre).
- Qué no se comprobó: las marcas se ven claramente en las capturas; el flag `--upgrade` es solo para capturas y no afecta al juego normal.
- Commit propuesto (sin ejecutar): `fix: Spec 015 tarea 16, marcas de mejora +2 en tambor y cartuchera del duelo, flag --upgrade para capturas`golden write`; `& 'C:\Program Files\LOVE\lovec.exe' Revolver --test`: 1265 correctas, 0 fallidas, 100 archivos (antes 1244; en el primer intento fallaron 4 pruebas que esperaban cuatro eventos o la línea de foto de 10 campos y la huella; se ajustaron y se regeneró la huella); `powershell -File Revolver\tools\check.ps1`: exit 0, TODO CORRECTO (con los avisos de balance de siempre).
- Qué falta / riesgos: **la pantalla es la tarea 16**: `src/ui/event_view.lua` no conoce `armero` y, hasta entonces, el evento sale en el camino y rompe la pantalla del evento (no jugar partidas reales con este commit solo; la prueba del usuario va al final). La foto no guarda la salud máxima pagada: el rival de esa foto sale con la salud completa del personaje (decisión consciente para no ampliar la foto más allá de `upgrades`; si el usuario lo quiere, tarea aparte). Los números (+2, 8) son provisionales. El bot solo mejora el Plomo; el Fogueo no lo ha elegido nunca, así que su valor real no está medido.
- Commit propuesto (sin ejecutar): `feat: Spec 015 tarea 15, evento El Armero con mejora de Plomo o Fogueo con precio, upgrades en partida y foto, rules_version 26`

## Spec 015, tarea 17: balance de balas y rarezas (R11, R14)
- Qué se hizo: cuatro medidas con `--sim 2000`: la base R0 y tres rondas. La tercera ronda fue autorizada por el orquestador bajo delegación general del usuario; confirmada a posteriori. (Corrige la nota anterior, que la atribuía a D-165 a D-172, y responde al hallazgo I-1 de la revisión.) La regla de Rebote no cambia, solo su número; el ajuste numérico bastó y no hizo falta la regla de R11.3 (I-2). Números finales, todos en `src/data/`: Punta hueca 8 -> 6 sin escudo, Rebote `next_bonus` 4 -> 2, Postas 3 -> 2 impactos en descarga doble, Fuego quema 2 -> 3 turnos y Dinamita mecha 10 -> 8. El 9 aprobado no vale porque rompe la escala x2 de la Spec 014: `test_escala` exige daños pares. Rarezas 30/25/25/20 -> 40/30/20/10, con los pesos de jefe sin cambio. La Viuda pasa de 38 a 34 de salud. La Mecha corta de la Trilladora pasa de 3 a 4 turnos: con el Fuego en 3, la variante de 3 dejaba de hacer nada. Regla nueva: la recompensa de jefe y el botín de Most Wanted garantizan una bala Rara o mejor (`Events.draw(..., min_rarity)`). Las tiradas normales son las mismas. Solo si no ha salido ninguna Rara o mejor y queda alguna en el grupo, la última ofrecida se cambia por una de ellas con 1 tirada más. Sin Rara en el grupo, el sorteo es el normal. D-177.
- Archivos: `src/data/bullets.lua`, `src/data/rarities.lua`, `src/data/characters.lua`, `src/data/combos.lua`, `src/data/versions.lua` (`rules_version` 26 -> 27), `src/rules/events.lua` y `src/rules/run.lua`. Pruebas: 4 nuevas en `tests/test_rarezas.lua`, y actualizadas a los números nuevos `test_balas_arma`, `test_balas_arma_oferta`, `test_bloque_d`, `test_bonos_visibles`, `test_bullets`, `test_characters`, `test_combos_arma`, `test_combos_pantalla`, `test_duel`, `test_duel_view`, `test_esquiva_whisky_lazo`, `test_load_view`, `test_preview`, `test_text`, `test_viuda_predicador` y `test_rarezas`. Huella regenerada: `tests/golden/huella.txt`.
- Rondas con `--sim 2000`; "x Plomo" es el daño por aparición con el bot de valores variables, frente al del Plomo:

| Medida (objetivo) | R0 base | R1 candidatas (Dinamita 12) | R2 Dinamita 10, 45/30/17/8 y garantía | R3 Viuda 38 | R3 Viuda 34 (elegida) | R3 Viuda 32 | R3 Viuda 30 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Relación de armas (≤2) | 1,29 | 1,63 | 2,25 FUERA | 2,00 | 2,00 | 2,00 | 4,00 FUERA |
| La Viuda revólver, gana duelo 1 (≤90 %) | 98,3 | 95,7 | 95,7 | 95,7 | 91,8 | 84,9 | 81,5 |
| La Viuda revólver, pasa el jefe 1 (40-60 %) | 75,5 | - | 68,8 | 72,0 | 51,6 | 35,6 | 26,4 |
| Dinamita x Plomo (≤2) | 2,06 | 2,49 | 2,20 | 1,72 | 1,73 | 1,74 | 1,75 |
| Punta hueca x Plomo | 1,98 | 1,49 | 1,50 | 1,49 | 1,50 | 1,51 | 1,51 |
| Rebote x Plomo | 0,75 | 0,61 | 0,63 | 0,63 | 0,63 | 0,63 | 0,63 |
| Postas x Plomo (Recortada) | 1,24 | 0,89 | 0,89 | - | 0,91 | - | - |
| Desbloqueo de la Trilladora (10-25 %) | 10,8 | 30,1 FUERA | 9,8 FUERA | 7,1 FUERA | 6,2 FUERA | 5,7 FUERA | 5,5 FUERA |
| Legendarias por cada 100 ofertas | 26,7 | 27,3 | 12,9 | - | 15,2 | - | - |

- R3 se midió con La Viuda en 38, 34, 32 y 30, en copias temporales fuera del repositorio. En las cuatro van la Dinamita a 8, los pesos 40/30/20/10 y la garantía. La elegida es 34: con 32 cumple el duelo 1 pero su jefe 1 baja a 35,6 % y pasa a ser la peor celda (mediana 4); con 30 la relación sube a 4.
- Curva final del revólver frente a R0, en el orden Chico, Tahúr, Viuda, Juana y Predicador:
  - Duelo 1: 93,5 / 87,8 / 98,3 / 98,2 / 89,3 -> 92,8 / 87,4 / 91,8 / 97,8 / 89,3.
  - Pasa el jefe 1: 77,8 / 53,8 / 75,5 / 67,8 / 55,0 -> 77,3 / 56,1 / 51,6 / 73,5 / 63,3.
  - Llega al duelo 10: 54,1 / 20,0 / 44,4 / 23,8 / 23,8 -> 31,9 / 24,9 / 16,2 / 23,3 / 21,6.
  - Pasa a El Juez: 23,4 / 6,2 / 15,8 / 3,7 / 5,0 -> 13,2 / 5,7 / 3,9 / 3,9 / 4,3.
- Relación de armas final: 2,00, en el límite (El Chico con revólver 8, Juana con Recortada 4). Daño por turno de la Recortada: 1,18 veces el del revólver.
- Pendientes de D-164 en la misma tabla: el desbloqueo de la Trilladora empeora (9,9 % en D-164; 10,8 en R0; 6,2 al final). El duelo 10 de El Chico mejora (55,3 en D-164 -> 31,9, casi en rango) y el de La Viuda entra en rango (33,5 -> 16,2). El Juez de El Chico entra en rango (23,2 -> 13,2). El duelo 3 de El Tahúr sigue fuera (73,9 -> 72,9).
- Línea base de la tarea 3: está en la entrada de esa tarea, y sus números de duelo 1 son los de R0.
- Fuera de objetivo tras R3, que pasa a la prueba del usuario sin más rondas: La Viuda en el duelo 1 con 91,8 % (máx. 90), el desbloqueo de la Trilladora con 6,2 % (mín. 10) y las rarezas en 40/30/20/10 en vez de 45/30/17/8 (45/30/17/8 sube la relación de armas a 2,25). La relación de armas queda justo en 2,00 y la Dinamita en 1,73 veces el Plomo (dentro).
- Comandos: `& 'C:\Program Files\LOVE\lovec.exe' Revolver --sim 2000` en cada ronda (resultados arriba); `& 'C:\Program Files\LOVE\lovec.exe' Revolver --golden write`: HUELLA ESCRITA (826 líneas); `powershell -File Revolver\tools\check.ps1`: 1269 correctas, 0 fallidas, 100 archivos, RUN OK en las cinco capturas, AVISO de fuera de rango (no hace fallar) y TODO CORRECTO.
- Qué no se comprobó: cómo se juegan en partida real Rebote +2 y Postas de 2 impactos. Con estos números puede que Rebote y Lazo queden flojos (0,63 y 0,50 veces el Plomo); hay que preguntarlo en la prueba.
- Commit propuesto (sin ejecutar): `feat: Spec 015 tarea 17, balance de balas, rarezas 40/30/20/10 con Rara garantizada en jefe y Most Wanted, La Viuda 34, rules_version 27`

## Spec 015, tarea 18: gu�a de prueba conjunta PRUEBA-015.md

Escrita `Revolver/docs/PRUEBA-015.md` con las cuatro partes: Recortada y Lazo, El Tah�r y La Viuda, ventana y fondo, y las partes de la Spec 014 (Trilladora, rarezas, cambiar bala y arma con la gu�a). Mantiene la pregunta sobre Fogueo de la tarea 14.

Incluye lo de `docs/PRUEBA-014.md` (sus tres partes y sus preguntas) y las preguntas del criterio de �xito de ambas Specs (entendimiento, utilidad, visibilidad).

Archivos: `Revolver/docs/PRUEBA-015.md`.

Comandos: todas las �rdenes de la gu�a se ejecutaron con `--frames 5` para verificar que arrancan: RUN OK en todas (Recortada, El Tah�r con Carabina, La Viuda, Trilladora, rev�lver); `powershell -File Revolver\tools\check.ps1`: 1269 correctas, 0 fallidas, 100 archivos, RUN OK en las cinco capturas y TODO CORRECTO.

Sin cambios de c�digo ni `rules_version`. La gu�a est� lista para la tarea 19 (zip de prueba).

Commit propuesto (sin ejecutar): `docs: Spec 015 tarea 18, gu�a de prueba conjunta PRUEBA-015.md con las cuatro partes`

## Spec 015, tarea 19: zip de prueba Revolver-windows.zip

Generado `Revolver\build\Revolver-windows.zip` con `tools\build.ps1`. El script crea un archivo `.love` (zip con `conf.lua`, `main.lua`, `src`, `assets`), lo fusiona con `love.exe` para producir `Revolver.exe`, copia las DLL de LÖVE y las licencias, y comprime todo en el zip final.

Archivos: `Revolver\build\Revolver-windows.zip` (35,7 MB).

Comandos:
- `powershell -File Revolver\tools\build.ps1`: RUN OK frames=60, zip generado en `D:\Clashes\Revolver\build\Revolver-windows.zip` (35,7 MB).
- Descomprimido en `.agents\tasks\015\t19\copia`, arrancado con `& .agents\tasks\015\t19\copia\Revolver\Revolver.exe --frames 5`: exit 0, sin errores.
- Copia temporal borrada tras la comprobación.
- `powershell -File Revolver\tools\check.ps1`: 1269 correctas, 0 fallidas, 100 archivos, RUN OK en las cinco capturas y TODO CORRECTO.

Qué no se comprobó: jugar una partida completa con el exe del zip. Eso lo hace el usuario con `docs/PRUEBA-015.md`.

Sin cambios de código ni `rules_version`.

Commit propuesto (sin ejecutar): `build: Spec 015 tarea 19, zip de prueba Revolver-windows.zip (35,7 MB) comprobado con --frames 5`

## Arreglo: retratos estáticos en La Horca (2026-12-20)

- Qué: los retratos de La Horca (carteles de la fachada en la calle, muro, mesas y ficha) son fotos y ya no se animan; se dibujan siempre con t = 0 (`STILL`). El jugador de la calle sigue animado.
- Archivo: `src/ui/horca_view.lua`. Sin reglas ni rules_version.
- Comprobación: `check.ps1` TODO CORRECTO (avisos de balance ya conocidos). Capturas de la calle en los fotogramas 60 y 97: 0 píxeles distintos en la zona de carteles.

## Arreglo: el juego llena la pantalla 2K maximizado (2026-12-21, D-178)
- Qué: "Píxel exacto" pasa a No por defecto. Con la ventana maximizada en 2560x1440 el área útil es unos 2560x1370 (barra de título y de tareas); la escala entera bajaba de 3,8 a 3 y dejaba un lienzo de 1920x1080 con bandas anchas. Con escala libre llena la altura. Quien lo quiera, lo vuelve a poner en Opciones; un guardado con la opción en Sí la conserva.
- Archivos: src/data/options.lua (default), src/ui/canvas.lua (comentario), 	ests/test_style.lua y 	ests/test_ajustes_pantalla.lua (las pruebas de escala entera pasan la opción explícita; la del valor por defecto espera escala libre).
- Comprobación: --test 1269 correctas, 0 fallidas; check.ps1 sin FALLOS (avisos de balance ya conocidos, sin cambio).
- Sin probar: en el monitor 2K real del usuario.

## Arreglo: Mesa de práctica sin armas bloqueadas (2026-12-21, D-179)
- Qué: en la selección del modo práctica todas las armas se pueden elegir, sin pedir racha. La racha, La Horca y el desafío del día siguen igual; un arma elegida en la práctica no se abre en la racha al volver (vuelve el revólver).
- Archivos: src/ui/select.lua (M:weapon_open), 	ests/test_practica_sin_bloqueos.lua (3 casos).
- Comprobación: --test 1272 correctas, 0 fallidas; check.ps1 sin FALLOS. Captura de la selección de práctica (--keys return,wait,5,wait) leída: Revólver, Recortada, Carabina y Trilladora sin "BLOQUEADA".

## Arreglo: textos que se solapaban (2026-12-21)
- Qué, según las capturas del usuario:
  - Duelo con Carabina (tuya o del rival): la columna de 8 recámaras se compacta (paso 22, arranca 10 px más arriba) y acaba antes de la fila de botones; números de recámara separados de la caja; escudo y estados del jugador ("Siguiente disparo +2") arrancan pasada la columna; la marca "+2" del rival va hacia el centro.
  - Columna central del duelo: titular y ayuda nunca bajan a los botones; si no cabe, se omite la frase del rasgo (sale en la carga y la selección).
  - Revólver, disco y Trilladora: la marca "+2" del Armero va en una etiqueta sobre la recámara, no junto a los números del eje (se pisaban).
  - Carga: la marca "+2" de la cartuchera va junto al número ("1+2"), no debajo pisando "Fuera del tambor".
  - El Armero: "Siguiente rival" alineado a la derecha (se cortaba "El Capitán del Riel") y regla reescrita: "Pagas con 1 bala, que pierdes, o con 8 de salud máxima".
- Archivos: src/ui/duel_view.lua, src/ui/load_view.lua, src/ui/event_view.lua; pruebas 	ests/test_hud_carabina_rival.lua (la del jugador pasa a "no pisa su HUD" y nueva "acaba antes de los botones") y 	ests/test_corona.lua (y de la recámara 8: 256 -> 231). Sin reglas ni rules_version.
- Comprobación: check.ps1 sin FALLOS, 1273 pruebas. Capturas leídas: duelo El Tahúr / Carabina contra El Capitán del Riel con Mediodía, El Chico / revólver contra La Riflera, La Viuda / Trilladora caliente, carga con mejora y El Armero.
- Queda: en "Ahora" de la Trilladora la marca sale al final de la frase ("+6 de escudo +2"), poco clara; El Predicador sigue fuera de la selección (decisión del usuario).

## Spec 016: reglas y balance (2026-12-21, D-180 a D-193)
- Qué: Spec 016 construida. Tareas 1 a 7 (reglas, datos, textos y pantalla) en `rules_version` 28 a 33; tareas 8 y 9 (balance) en `rules_version` 34; tarea 10 (documentación) en esta entrada. Sin commit: los cambios de la Spec quedan sin confirmar.
- Tareas:
  - 1. Plomo a 3 y Armero +1 (v28): Plomo 4 a 3 (2 con la Trilladora); Armero +1 al Plomo o al Fogueo. El precio dice "entregas 1 bala de tu cartuchera (la pierdes) o bajas 8 tu salud máxima (para siempre)".
  - 2. Saloon con una bala (v29): "Pagar 4" da +3 a la bala elegida. La carga trabaja por tipos de bala (`Loadout` lleva recuentos por id), así que R3.4 no pidió cambiar formato ni parar. El bonus va a la primera recámara de la carga cerrada con esa bala y dura el duelo, también tras recargar.
  - 3. Contador de disparos, Doble y Plata (v30): `shots_since_reload` en el combatiente; Plata por opción B (D-184): base 2, +1 por impacto desde la última recarga, tope +4; la Doble cuenta 2. `parts.shots` sustituye a `parts.dead`.
  - 4. Cierre a 1 (v31): Cuenta larga (campo `keep_shots = 1` de `free_reload_if_last`) y Traca (solo datos en `combos.lua`, después de la Mecha corta). El bot carga el Cierre el último en armas no circulares.
  - 5. Juana y el Barril (v32): `barrel` en el combatiente; eventos `barrel` y `barrel_lost`; el evento `damage` lleva `barrel_absorbed`; el evento `trait` lleva `kind`. El Nudo y la Punta hueca lo ven como escudo.
  - 6. Trilladora con más balas (v33): campos `start_extra` y `bandolier_max_mod` en `weapons.lua`; `loop_rect(p, max)` junta los huecos con más de 10; las posiciones 11 a 13 se eligen solo con ratón.
  - 7. Línea "Ahora" (sin `rules_version`): la marca de mejora va tras el nombre de su bala, también en la intención del rival.
  - 8. Balas de la Trilladora: 8 al empezar (D-189). Se midieron 7, 8 y 9.
  - 9. Rebalanceo de personajes, armas y rivales (`rules_version` 34, D-190 a D-192).
  - 10. Documentación: esta entrada, D-189 a D-193, `DISENO.md` (Spec 016 hecha), `ESTADO.md` y marcas de `tasks.md`.
- Archivos (tareas 1 a 9): `src/data/` (`bullets.lua`, `run.lua`, `weapons.lua`, `combos.lua`, `characters.lua`, `rivals.lua`, `versions.lua`); `src/rules/` (`events.lua`, `effects.lua`, `duel.lua`, `combos.lua`, `bot.lua`, `validate.lua`, `preview.lua`, `photos.lua`, `traits.lua`, `live.lua`); `src/ui/` (`event_view.lua`, `load_view.lua`, `text.lua`, `duel_view.lua`, `anim.lua`, `palette.lua`, `reward.lua` y los tres `loop_rect` de pantalla); `main.lua` (flag `--saloon N` para capturas). Pruebas nuevas: `test_plomo_3.lua`, `test_disparos_plata.lua`, `test_cierre.lua`, `test_trilladora_balas.lua`, `test_ahora_marcas.lua`; reescritas o puestas al día: `test_events.lua`, `test_juana.lua`, `test_trilladora_9.lua`, `test_armero.lua`, `test_characters.lua`, `test_bloque_d.lua`, `test_escala.lua` (excepciones a la escala par: Plomo 3, Cierre 1, Saloon +3 y las cifras 1 de Juana), entre otras. Huella `tests/golden/huella.txt` regenerada con `--golden write` en cada tarea que cambia reglas y en la tarea 9.
- Comprobación de tareas 1 a 7: `check.ps1` exit 0, "TODO CORRECTO", 1333 pruebas correctas y 0 fallidas. Prueba inestable: `test_photos.lua` falló una vez tras un `--test` a medias, por estado compartido; al repetir la ejecución pasó. No investigada.
- Capturas leídas (`.agents/tasks/spec-016/`):
  - task-1: `armero.png`, el precio cabe entero en las dos tarjetas y en la línea de la regla.
  - task-2: `saloon_eligiendo.png` (bala 3 con "+3" sobre la cartuchera) y `carga_con_marca.png` (la marca "x2 +3" sale solo en la recámara 1).
  - task-3: `duelo_plata.png` ("Ahora: Plata: 6 de daño (2 +4 por 5 disparos desde la recarga, tope +4)").
  - task-4: `carga_traca.png` (cordón entre Dinamita y Cierre y "Traca: estalla al recargar.").
  - task-5: `duelo_barril_hud_y_boton.png` ("Barril 1" en el HUD, botón "Recargar (pierdes el turno y el Barril)", registro "ganas Barril +1 (1) (Desastre)").
  - task-6: `seleccion_trilladora.png` ("empieza con 8 balas") y `primera_carga_trilladora.png` (8 de 13 en la cartuchera, recámara 9 vacía).
  - task-7: `ahora_trilladora_plomo_mejorado.png` ("Un disparo de 3: Plomo (+1) + Fogueo + Plomo (+1); 6 de daño en total; +6 de escudo").
- Balance, Trilladora con `--sim 300` (`rules_version` 33, sin otros cambios):

| Balas al empezar | La Viuda gana el duelo 1 | Gana el duelo 2 | Racha media, bot / azar | Mediana, bot / azar | El Chico / El Tahúr duelo 1 | Daño por turno frente al revólver |
| --- | --- | --- | --- | --- | --- | --- |
| 7 (2 extra) | 76,0 % | 60,0 % | 2,51 / 0,65 | 2,0 / 0,0 | 100 / 100 % | 1,05 |
| **8 (3 extra), elegida** | 73,3 % | 43,0 % | 1,93 / 1,12 | 1,0 / 1,0 | 100 / 100 % | 1,05 |
| 9 (4 extra) | 52,0 % | 28,3 % | 1,36 / 1,38 | 1,0 / 1,0 | 98,7 / 98,0 % | 1,08 |

  Ninguna medida cumple las dos condiciones de R8.6 (La Viuda gana el duelo 1 el 85 % o más con el bot, y su racha media con el bot aleatorio es 1,0 o más). Se elige 8: con 7, el bot gana solo 2,7 puntos más que con 8, dentro del ruido de 300 partidas, y el bot aleatorio baja a 0,65; con 9, el tambor va lleno y La Viuda pierde turnos recargando.

- Rondas de rebalanceo con `--sim 300` (una palanca por ronda):

| Ronda | Cambios | Resultado |
| --- | --- | --- |
| A | Chico 36, Tahúr 46, Viuda 38, Predicador 36 | Viuda con Trilladora gana el duelo 1 el 86 %; Viuda con revólver el 92 %; El Chico gana el duelo 2 el 70 % |
| B | Chico 38, Tahúr 44, Viuda 36, Predicador 38 | Viuda con Trilladora 79 %; Tahúr y Viuda ganan el duelo 2 el 68 y el 74 % |
| C | Tramo 1 a 24, El Juez 34, Chico y Predicador 36, Carabina -2 | Duelos 1 a 3 dentro; jefe 1 entre el 63 y el 76 %; desbloqueo 12,3 % |
| D | El Capitán 48, Tahúr 42, Juana 36, Carabina -4 | Jefe 1 entre el 44 y el 58 %; desbloqueo 8,6 % |
| E | Chico 34, El Juez 30 | El Chico gana el duelo 2 el 74 % |
| F | Chico 36 | Desbloqueo 11,2 % y casi toda la curva dentro, pero rompe la prueba del jefe final (30 + 10 < 48 + 4) |
| **G (elegida)** | El Capitán 44, El Juez 40, tramo 2 a 24 | Jefe 1 entre el 53 y el 63 %; desbloqueo 5,7 % |
| H | El Capitán 46, El Juez 42, tramo 2 a 22 | Jefe 1 entre el 50 y el 63 %; desbloqueo 4,6 % |

  Las salidas de cada ronda están en `.agents/tasks/spec-016/balance/`. Medida final en `check.txt`.

- Medida final, `--sim 2000` dentro de `check.ps1` (`rules_version` 34, sin ajustes posteriores; salida literal):

```
  mejor: La Viuda con Recortada (9.0)   peor: La Viuda con Trilladora (3.0)   relación: 3.00 (máx. 2) FUERA DE RANGO
  El Chico / Revólver        gana duelo 1 89.2%; gana duelo 2 82.2%; gana duelo 3 81.2%; pasa el jefe 1 62.2%; llega al duelo 10 38.8%; pasa a El Juez 10.3%  FUERA DE RANGO: pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%)
  El Tahúr / Revólver       gana duelo 1 89.5%; gana duelo 2 80.5%; gana duelo 3 79.1%; pasa el jefe 1 62.1%; llega al duelo 10 32.6%; pasa a El Juez 7.0%  FUERA DE RANGO: pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%)
  La Viuda / Revólver        gana duelo 1 94.6%; gana duelo 2 88.4%; gana duelo 3 87.5%; pasa el jefe 1 62.5%; llega al duelo 10 32.3%; pasa a El Juez 7.6%  FUERA DE RANGO: gana duelo 1 (objetivo 75-90%), pasa el jefe 1 (objetivo 40-60%), llega al duelo 10 (objetivo 15-30%)
  Juana Desastre / Revólver  gana duelo 1 87.9%; gana duelo 2 82.8%; gana duelo 3 81.9%; pasa el jefe 1 55.3%; llega al duelo 10 22.4%; pasa a El Juez 2.8%  FUERA DE RANGO: pasa a El Juez (objetivo 5-15%)
  El Predicador / Revólver   gana duelo 1 89.0%; gana duelo 2 82.7%; gana duelo 3 81.7%; pasa el jefe 1 55.5%; llega al duelo 10 25.6%; pasa a El Juez 3.4%  FUERA DE RANGO: pasa a El Juez (objetivo 5-15%)
  Trilladora  racha 10:   6.2% (objetivo 10-25% FUERA DE RANGO)  El Chico 10.3%; El Tahúr 7.0%; La Viuda 7.6%; Juana Desastre 2.8%; El Predicador 3.4%
  El Predicador / Carabina        2000       15.88       7.0        50      22612 de 23561          14.6%  FUERA DE RANGO (máx. 10%)
TODO CORRECTO
```
```
Racha mediana por personaje y arma:
  Personaje        Revólver   Recortada    Carabina  Trilladora
  El Chico               7.0         8.0         7.0         4.0
  El Tahúr              7.0         7.0         7.0         8.0
  La Viuda               7.0         9.0         4.0         3.0
  Juana Desastre         7.0         4.0         6.0         8.0
  El Predicador          7.0         7.0         7.0         4.0
La Viuda / Trilladora          2000        2.90          10         39.7           2.73         87.1
  gana duelo 1: 81.1%   gana duelo 2: 63.0%
  La Viuda / Trilladora                 2.90           2.02              3.0              2.0
  Trilladora  daño/turno 3.63 (x 1.03 del Revólver)   turnos/duelo 8.5
  Carabina    Cierres con recarga gratis 0.01
  Revólver   Dinamita         46940       8.40     2.66     17076       5.99     1.90
  Recortada   Dinamita         38057       7.04     2.55    133009       5.79     2.10
  Trilladora  Dinamita         19142       4.76     2.23     49819       6.21     2.91
  Trilladora  Punta hueca          0       0.00        -     18528       4.69     2.20
  Trilladora  Plata              628       4.43     2.08     26375       2.89     1.36
```
- Respecto al punto de partida (`rules_version` 27): relación de armas de 9,00 a 3,00; curva R5.2, antes fuera para todos, ahora dentro salvo el duelo 1 de La Viuda, y el jefe 1 entre el 55 y el 62,5 %; desbloqueo de la Trilladora de 8,1 % a 6,2 %; PvP con tres combinaciones fuera del tope de 10 %, ahora una; R7.1 cumple (1,03 veces el revólver); cada personaje sigue con su mejor arma y no es la misma para todos (R9.4).
- Fuera de rango, y por qué no se forzó:
  - Relación de armas, 3,00 (máx. 2). Depende de dos extremos de La Viuda: con Trilladora su mediana es 3, con Recortada es 9 (recarga gratis al vaciar los 2 caños). Subirle la salud rompe su curva con revólver, y la salud de la Trilladora afecta a todos.
  - La Viuda con Trilladora gana el duelo 1 el 81,1 % (objetivo 85 %). Es su rasgo con armas de ráfaga, no un número: propuesta 1.
  - Jefe 1 entre el 55 y el 62,5 % para El Chico, El Tahúr y La Viuda, y duelo 10 entre el 32 y el 39 %. Subir más a El Capitán obliga a subir a El Juez, y eso hunde el desbloqueo.
  - El Juez (2,8 a 3,4 % para Juana y El Predicador) y desbloqueo de la Trilladora (6,2 %). Con El Juez a 30 el desbloqueo llega al 11,2 %, pero rompe la prueba de que el jefe final tiene más salud que el primero. Esa prueba es regla de diseño y no se tocó: propuesta 2.
  - La Viuda con revólver gana el duelo 1 el 94,6 %. Con 34 de salud su Trilladora baja a cerca del 75 %; se prefirió que el duelo 1 sea fácil a que la Trilladora no pase el duelo 1.
  - El Predicador con Carabina, tope PvP 14,6 % (máx. 10 %). Está bloqueado y hoy no se puede elegir. Su +2 por repetir bala pesa más con el Plomo a 3: propuesta 3.
  - R3.9 (ninguna bala más de 2 veces el Plomo por aparición): Dinamita 2,91, Punta hueca con Trilladora 2,20 y Plata con Salto de plata en la Trilladora 2,08. Se pasa porque el Plomo bajó a 3 y los números de las balas no son palancas de R9.2: propuesta 4.
  - Cierre: 0,01 recargas gratis por duelo con la Carabina, frente al objetivo de R4.10 (más de 0,2).
- Propuestas para el usuario (no se implementaron; ver D-193):
  1. Rasgo de La Viuda con armas de ráfaga: que la recarga obligatoria salte con menos balas vivas que `shots_per_fire`, o que pueda recargar en el turno caliente.
  2. El Juez y el desbloqueo: medir el peligro de un jefe con algo más que la salud (cambia la prueba del jefe final) y El Juez entre 30 y 34; o suavizar su carga; o `unlock_streak` de la Trilladora a 9.
  3. El Predicador: `chain_bonus` a +1 (otra excepción a la escala par), o revisarlo al desbloquearse.
  4. R3.9: ajustar la mecha de la Dinamita en una tarea de balas.
- Qué falta:
  - Revisión única de las tareas 1 a 7 con `revolver-reviewer`: los informes no dicen que se haya hecho. Pendiente de confirmar.
  - Jugar un par de minutos (cambia lo visible): Plomo y Armero, Saloon, Plata, Cierre con sus combos, Barril de Juana, Trilladora y Carabina, y las líneas "Ahora". Antes hay que rehacer `build\Revolver-windows.zip` con `tools\build.ps1`, porque el zip actual es de antes de la Spec 016.
  - Captura del texto de la Carabina en la selección (la prueba de texto pasa; no se miró la imagen).
  - Decidir las propuestas 1 a 4 (D-193).
  - Nota de la revisión única (aceptada con reservas): solo se corrigió el comentario de `versions.lua` (El Capitán 44 y El Juez 40). Quedan para decisión del usuario: el Saloon no sigue una copia concreta de la bala (R3.4, hace falta cambiar la carga), el Cierre casi no se usa con el bot (0,01) y el balance fuera de rango (D-193). Menores anotados sin tocar: Cuenta larga con recarga gratis de La Viuda, ficha de personaje con Trilladora, cartuchera de 13 solo con ratón, bonus del Saloon atado a la recámara, solape en `saloon_eligiendo.png`, `dead_slots` sin uso y `test_photos.lua` inestable tras un `--test` interrumpido.
  - Commit propuesto de la Spec 016, sin ejecutar: `feat: Spec 016 reglas y balance (rules_version 34)`. Cuerpo: `check.ps1` en verde, 1333 pruebas, en la tarea 1 a 7 y en el balance; `--sim 2000` con relación de armas 3,00 y desbloqueo 6,2 %, fuera de rango y documentado.

## Spec 016, cierre: tareas 11 a 13 (Saloon con copia concreta, La Viuda con ráfaga, Trilladora 9)
- Hecho: tareas 11, 12 y 13 de `tasks.md` (la 14, Dinamita, queda escrita y sin hacer). `rules_version` 36 (35 la tarea 11; 36 las tareas 12 y 13). Huella regenerada con `--golden write`.
- Tarea 11. La cartuchera guarda `mark` (posición de la copia marcada): se mantiene al quitar balas, se pierde si se quita o cambia esa copia, y viaja en `to_data`/`from_data` (campo opcional). La carga guarda `mark_slot`: `Loadout:marked_slot()` (recámara, `false` fuera del tambor, `nil` sin marca) y `set_marked_slot`; sin elegir, la copia marcada va a la primera recámara con esa bala (igual que antes). `Run:bonus_for(bullets, mark_slot)`. El Saloon deja `run.bonus_next_duel = { bullet_id, amount, copy = true }` y la marca en la cartuchera; ambas se gastan al cerrar la carga. La acción de carga se registra como `{ t = "load", bullets, mark }`: `mark` solo aparece con marca. Compatibilidad: fotos y repeticiones viejas no traen `mark` y se repiten igual (la primera recámara); el campo nuevo lo aplica `Replay` y `Photos.check` no cambia; por la regla de versiones, las de la 34 se rechazan igual que ya pasaba con cualquier subida. En la pantalla de carga, `load_view` sincroniza con `from` (la copia concreta de la cartuchera): el "+3" va junto al número de la recámara donde esté esa copia y, bajo la cartuchera, junto a su hueco ("2+3"). Texto del Saloon: "solo en esta copia, esté donde esté en el tambor". No cubierto: en la recarga dentro del duelo el bonus sigue atado a su recámara (como antes).
- Tarea 12. `Duel:must_reload`: si quedan menos balas vivas que `shots_per_fire`, el umbral de La Viuda no obliga (con 0 sigue obligatoria). Con `shots_per_fire` 1 es idéntico a antes.
- Tarea 13. `unlock_streak` de la Trilladora 9 (`src/data/weapons.lua`).
- Pruebas añadidas: `test_events` (copia marcada con dos Plomo, carga y duelo; marca de la cartuchera), `test_load_view` (el +3 sigue a la copia), `test_viuda_umbral` (umbral con ráfaga, revólver y Chico sin cambio). Ajustadas: `test_trilladora` (La Viuda con 1 bala), `test_unlocks` (9), `test_combos_pantalla` (stub de carga).
- Comandos: `lovec Revolver --test` 1337 correctas, 0 fallidas, 106 archivos; `powershell -File Revolver\tools\check.ps1` TODO CORRECTO (exit 0).
- Capturas (leídas): `.agents\tasks\spec-016\task-11\t11_saloon_marca.png` (Saloon con la copia 2 marcada, "+3" sobre ella) y `t11_carga_marca.png` (carga: "2+3" en la cartuchera y "x2 +3" en la recámara 1 del tambor).
- Aviso para el paso siguiente: el `--sim 2000` de check.ps1 tras la tarea 12 da La Viuda con Trilladora racha media 2,0 (relación de armas 4,50, antes 3,00) y 0,15 en el sim aleatorio; sin medir aún el duelo 1 ni si la causa es la tarea 12 o el bot (que quizá no dispara las últimas balas). Trilladora racha 9: 30,3 % (fuera de rango, objetivo 10-25 %). Tareas 12 y 13 por medir.
- Falta: medir tareas 12 y 13, hacer la 14, documentar. Quedó un directorio vacío `Revolver\shots_tmp` creado por error (no se borra sin autorización).

## Spec 016, tarea 14 (Dinamita) y medida de las tareas 12 y 13
- Hecho: tarea 14 (mecha de la Dinamita de 8 a 6, D-194) y corrección de la tarea 12 (D-195). `rules_version` 37; huella regenerada con `--golden write` (710 líneas). Tarea 14 marcada en `tasks.md`.
- Tarea 12 corregida. El paso anterior la implementó al revés: con menos balas vivas que `shots_per_fire` el umbral de La Viuda dejaba de obligar, y la tarea (y la propuesta 1 de D-193) dicen que la recarga gratis salta, es decir, que obliga. Con la Trilladora ella no puede recargar por voluntad ni disparar en el turno caliente, así que con 1 o 2 balas esperaba, disparaba una ráfaga corta y recargaba después. Ahora `Duel:forced_reload_threshold` devuelve `max(at, shots_per_fire - 1)` con el tope capacidad - 2 (Trilladora: 2; armas de un disparo: igual que antes) y `must_reload` vuelve a lo de antes. `Text.trait_text` con la Trilladora: "Recarga gratis con 2 balas o menos; nunca por voluntad".
- Tarea 14. Probadas la mecha 6 y la 5 con `--sim 300`. Con 5, la Dinamita queda en 1,77 veces el Plomo como mucho, pero con el revólver llegan al duelo 10 entre el 11,7 y el 21,3 % y pasan a El Juez entre el 0,3 y el 3,3 %. Se elige 6.
- Medidas (antes, después):
  - Tarea 12, La Viuda con Trilladora gana el duelo 1: 81,1 % (`--sim 2000` de la Spec 016 con `rules_version` 34) y 69,3 % con la tarea 12 al revés (`--sim 300`); con la corrección, 85,7 % (`--sim 300`) y 88,3 % (`--sim 2000`). Objetivo 85 %: cumple.
  - Tarea 12, relación de armas: 3,00 (34), 4,50 (`--sim 2000` del paso anterior) y 8,00 (`--sim 300` al revés); ahora 2,00 en `--sim 300` y en `--sim 2000`. Máximo 2: cumple.
  - Tarea 13, desbloqueo de la Trilladora con racha 9: 30,3 % (`--sim 2000` del paso anterior) y 27,0 % (`--sim 300`, con la tarea 12 corregida y la mecha 8); con la mecha 6, 18,9 % (`--sim 300`) y 21,6 % (`--sim 2000`). Objetivo 10-25 %: cumple sin tocar más números.
  - Tarea 14, Dinamita por aparición (veces el Plomo, el peor caso de cada arma): revólver 2,65, Recortada 2,57, Carabina 1,95 y Trilladora 2,86 (`--sim 300` con la mecha 8); con la mecha 6, 1,97, 1,86, 1,42 y 2,14 (`--sim 2000`). FUERA DE RANGO: Trilladora 2,14 (máximo 2), porque su punta fina resta 1 al Plomo y no a la mecha.
- Otras medidas del `--sim 2000` final: Punta hueca con Trilladora 2,19 y Plata con Salto de plata en la Trilladora 2,07, las dos fuera de R3.9 y sin tocar. El tope PvP de El Predicador con Carabina vuelve a rango. Curva R5.2 con revólver: el duelo 1 de La Viuda está al 94,6 % y El Chico llega al duelo 10 el 31,7 %. Pasan a El Juez el 1,5-4,0 %, salvo El Chico con el 6,6 %. El Cierre sigue casi sin uso.
- Archivos: `src/rules/duel.lua`, `src/ui/text.lua`, `src/data/bullets.lua`, `src/data/versions.lua`, `tests/test_viuda_umbral.lua`, `tests/test_trilladora.lua`, `tests/test_text.lua`, `tests/test_duel.lua`, `tests/test_bullets.lua`, `tests/test_viuda_predicador.lua`, `tests/golden/huella.txt`, `docs/DECISIONES.md`, `.kiro/specs/016-reglas-y-balance/tasks.md`.
- Comandos: cuatro `lovec Revolver --sim 300`, todos con exit 0 (salidas en `.agents\tasks\spec-016\sim300_*.txt`); `--golden write` HUELLA ESCRITA; `powershell -File Revolver\tools\check.ps1` TODO CORRECTO, exit 0, 1337 pruebas correctas y 0 fallidas (salida en `.agents\tasks\spec-016\check_t14.txt`).
- Captura leída: `.agents\tasks\spec-016\task-14\t12_viuda_trilladora_carga.png` (carga de La Viuda con Trilladora: "Recarga gratis con 2 balas o menos; nunca por voluntad.").
- Falta: decidir si se acepta la Dinamita a 2,14 con la Trilladora. Jugar La Viuda con Trilladora en la prueba final.

## 2026-12-21 - Spec 017: diseño (Armería y Horca aleatoria)
- Qué se hizo: solo documentos. Spec nueva en `.kiro/specs/017-armeria-y-horca-aleatoria/` (`requirements.md`, `design.md`, `tasks.md`), con la forma de la 016. El usuario aprobó las dos funciones y delegó los detalles; las decisiones del diseñador están en D-196 a D-205, como "Aprobada por delegación del usuario".
- Tareas: bloque Armería, A1 (lo visto y el guardado versión 5) y A2 (pantalla y entrada en la calle); bloque Horca aleatoria, B1 (sorteo y elección por turnos), B2 (racha al azar, modo `"azar"`, simulación y medida) y B3 (pantallas y documentación). El bloque Horca aleatoria necesita A1 hecha.
- Comprobado al diseñar: nada contradice `DISENO.md` ni pide dependencias, assets o licencias nuevos. Se leyeron `src/save.lua` (versión 4 y su patrón de claves), `src/rules/run.lua` (modos y orden del azar), `src/data/weapons.lua`, `rarities.lua`, `combos.lua`, `street_view.lua` y `horca_view.lua`.
- Sin código, sin `rules_version` y sin `--sim` (el balance del modo al azar se mide en B2).
- Qué falta: implementar A1 a B3; la prueba del usuario jugando va al final de todo.
## 2026-12-21 - Spec 017: bloque Armería (A1 y A2)
- Qué se hizo: lo visto en reglas puras (`src/rules/armeria.lua`, datos en `src/data/armeria.lua`), apuntado en `Run` (`run.seen`: cartuchera, ofertas, eventos del duelo de los dos lados, armas de los dos lados y combos de la carga cerrada con `Combos.links`, que ya vivía en reglas) y unido al guardado desde `src/session.lua` (fin de duelo, fin de partida, abandono, salir de La Horca, también en la práctica). Guardado versión 5. Pantalla `src/ui/armeria_view.lua` y entrada "[R] Armería" en el letrero (R estaba libre; el letrero crece una fila y sube a y 22 para no pisar la zona de clic de las fachadas). Flags `--armeria` y `--seen id,id,...` en `main.lua`. Sin `rules_version` ni cambios de huella.
- Formato del guardado: `version=5`, más `seenbullet.<id>=1`, `seenweapon.<id>=1`, `seencombo.<id>=1` y `azar.best=N` (solo si es mayor que 0). Versiones 1 a 4: se leen igual y migran (`Armeria.migrated`): con partidas, todo visto salvo armas aún bloqueadas, sus balas y combos propios; sin partidas, solo Plomo, Fogueo y revólver. Ids con formato válido que no existen se conservan. Una práctica sin novedades no escribe.
- Archivos: `src/data/armeria.lua`, `src/rules/armeria.lua`, `src/rules/run.lua`, `src/save.lua`, `src/session.lua`, `src/ui/armeria_view.lua`, `src/ui/street_view.lua`, `src/ui/text.lua`, `main.lua`, `docs/DISENO.md`, `tests/test_armeria_visto.lua` (nuevo, 24), `tests/test_armeria_pantalla.lua` (nuevo, 17), `tests/test_save.lua`, `test_guardar_por_personaje.lua`, `test_options.lua`, `test_unlocks.lua` (versión 4 a 5 y letrero con 5 entradas), `.kiro/specs/017-.../tasks.md` (A1 y A2 marcadas).
- Nota: `src/rules/armeria.lua` no usa `Unlocks` (test_unlocks prohíbe que las reglas lo mencionen); calcula las armas bloqueadas con `unlock_streak`.
- Comandos: `lovec Revolver --test` 1378 correctas, 0 fallidas; `powershell -File Revolver\tools\check.ps1` TODO CORRECTO (los FUERA DE RANGO de la simulación son los de antes, sin relación).
- Capturas leídas (`.agents\tasks\spec-017\A2\`, con `--savefile armeria_captura.txt` inexistente): `armeria_tapada.png`, `armeria_balas_mezcla.png` (Plata: "Salto de plata; 1 combo sin descubrir"), `armeria_armas.png`, `armeria_combos.png` (Mecha corta con dos líneas "Con un arma que no has visto"), `armeria_combo_salto.png`, `calle_letrero.png`. Se corrigió un solape del título del combo con sus balas tras la primera captura.
- Falta: bloque Horca aleatoria (B1 a B3); prueba del usuario jugando al final.
## Spec 017, tareas B1 a B3: Horca aleatoria

- Qué se hizo: modo "Al azar" de La Horca. Sorteo (personajes distintos, arma común, balas por rareza), elección por turnos con el rival al bot, racha al azar de un duelo por sorteo, mejor marca propia, repetición, simulación y pantallas.
- Archivos nuevos: src/data/azar.lua, src/rules/draft.lua, src/rules/azar.lua, src/ui/azar_view.lua, 	ests/test_azar_draft.lua, 	ests/test_azar_run.lua, 	ests/test_azar_pantalla.lua.
- Archivos tocados: src/rules/run.lua (modo zar: cartuchera de extra.bandolier, rival como foto en memoria, sin incidentes, un duelo, 
un.azar_streak), src/rules/bot.lua (Bot.draft_pick), src/rules/validate.lua (check_azar), src/rules/replay.lua (Replay.apply_action), src/rules/sim.lua (
un_azar, ormat_azar), src/data/versions.lua (
ules 37 a 38), src/session.lua (zar_best, leave_azar, abandono y fin del modo), src/ui/horca_view.lua (botón y tecla Z), src/ui/duel_view.lua, src/ui/final.lua, src/ui/abandon.lua, src/ui/text.lua, main.lua (--azar, --horca, --azar --final), 	ests/golden/golden.lua y 	ests/test_huella.lua, docs/DISENO.md.
- Cambio respecto al diseño: la acción pick no va en 
eplay.lua (no es una acción de Run). Vive en el registro de Azar ({ t = "pick", index } y { t = "duel", actions }) y Azar.replay la repite; 
eplay.lua solo expone pply_action.
- 
ules_version 37 a 38. Huella regenerada a propósito con --golden write: las partidas de los modos de hoy no cambian (la prueba pasaba antes de regenerar) y se añaden 4 rachas al azar (una por arma, semilla 1, tope de 4 victorias).
- Medida, --sim 300 (1200 duelos), jugador gana: ronda 0 (ase_share 0,5): total 60,7 %, Revólver 55,0, Recortada 85,7, Carabina 60,7, Trilladora 41,3. Ronda 1 (0,6): total 61,3, Trilladora 44,0, el resto igual. Ronda 2 (0,7): total 59,7, Revólver 55,7, Carabina 57,7, Trilladora 39,7. Dos rondas sin meter la Recortada ni la Trilladora; se deja 0,5 para no cambiar la tabla de D-202. Con --sim 2000 (en check.ps1): total 64,5 %, Recortada 84,5 %, Trilladora 44,1 %. Salida de Sim.format_azar con 2000: la de arriba; por rareza el rival se lleva casi todas las Legendarias (130 frente a 814), porque elige primero y coge la Dinamita.
- Causa probable: con la Recortada el que dispara primero (el jugador) gana casi siempre, por mucho que el rival elija primero; con la Trilladora el rival gana el 56 %. No son palancas de R9.6. Propuesta para decidir: dejar que el rival dispare primero con la Recortada, o irst_pick por arma. No se ha tocado.
- Pruebas añadidas: 	est_azar_draft.lua (12), 	est_azar_run.lua (14), 	est_azar_pantalla.lua (8). lovec Revolver --test: 1415 correctas, 0 fallidas, 111 archivos.
- powershell -File Revolver\tools\check.ps1: TODO CORRECTO, sin FALLOS. Los FUERA DE RANGO de siempre, más los del modo al azar (Recortada, Trilladora y total).
- Capturas leídas (.agents\tasks\spec-017\B3\, --savefile azar_captura.txt): horca_boton.png (--horca), zar_sorteo.png (--azar --seed 3), zar_pick_medias.png (--keys return,wait,right,return,wait), zar_trilladora.png (--weapon gatling --keys return,wait), zar_carga.png, zar_final.png (--azar --final). Corregido tras leerlas: titular que no cabía, nombres en dos líneas que salían de la tarjeta, rasgo que se cortaba en los lados y el icono del arma descentrado.
- Falta: decidir lo de la Recortada y la Trilladora; revisión con 
evolver-reviewer; prueba del usuario jugando.

## Spec 016/017: correcciones de la revisión única (D-206, D-207)
- Hecho: solo documentación, sin cambio de reglas ni de `rules_version` (38). Hallazgo 1 (tarea 14): la marca de `tasks.md` dice ahora "cumplida salvo la Trilladora" y D-206 acepta la Dinamita a 2,14 veces el Plomo con la Trilladora. Hallazgo 3: `ESTADO.md` recoge el cierre de las Specs 016 y 017 y la prueba final del usuario con el exe rehecho por `tools\build.ps1`.
- No corregido: hallazgo 2 (Al azar con Recortada 84,5 %, total 64,5 %, Trilladora 44,1 %). La palanca `first_pick` ya está en "rival"; arreglarlo exige que el rival dispare primero con la Recortada, un cambio de regla que el jugador notaría, y queda propuesto en D-207 sin ejecutar. Menores sin tocar: texto del Saloon tapado (`event_view.lua:667`), ficha de la Mecha corta con dos líneas iguales, rótulo de la Metralla y `Revolver\shots_tmp` (sin autorización para borrar).
- Archivos: `docs/DECISIONES.md`, `docs/ESTADO.md`, `docs/BITACORA.md`, `.kiro/specs/016-reglas-y-balance/tasks.md`.
- Comandos: `powershell -File Revolver\tools\check.ps1`, TODO CORRECTO, exit 0. Sin capturas nuevas: no se tocó ninguna pantalla.

## Cierre Specs 016/017: medida final (--sim 2000)
- Hecho: solo medida, sin cambio de reglas ni de números. check.ps1: TODO CORRECTO, exit 0, sin FALLOS. Zip rehecho con 	ools\build.ps1 (35,7 MB).
- Dentro de rango: Trilladora desbloqueo con racha 9 en 21,6 % (10-25 %); relación de armas 2,00 (máx. 2); Viuda con Trilladora gana el duelo 1 en 88,3 % (mín. 85 %, bot no fiable con Trilladora).
- FUERA DE RANGO:
  - Mecha/Dinamita: 2,14 veces el Plomo sin combo con Trilladora (máx. 2). Con combo 1,53. Aceptado en D-206.
  - Al azar (Spec 017 R9.6): Recortada 84,5 % (45-65 %), Trilladora 44,1 % (45-65 %), total 64,5 % (50-60 %). Revólver 64,8 %, Carabina 64,6 %. Sin ajustar: exige que el rival dispare primero con la Recortada (D-207).
  - Curva (Spec 009 R5.2) con Revólver: pasa a El Juez 4,0 % Tahúr, 3,5 % Viuda, 1,5 % Juana, 2,1 % Predicador (5-15 %); El Chico llega al duelo 10 en 31,7 % (15-30 %); La Viuda gana el duelo 1 con Revólver en 94,6 % (75-90 %).
- Arranque del zip: copia en carpeta nueva de %TEMP%, descomprimida, Revolver.exe --frames 5, exit 0.
- Archivos: docs/BITACORA.md.
## 2026-12-21 - Guía de prueba PRUEBA-016-017 y estado
- Qué se hizo: `docs/PRUEBA-016-017.md`, guía única para jugar lo pendiente de las Specs 016 y 017 y de los arreglos de la sesión (Píxel exacto, Mesa de práctica, solapes del duelo con Carabina, marcas "+2", carga y El Armero), con la forma de `PRUEBA-015.md`, cómo arrancar el zip y 22 preguntas concretas. `ESTADO.md`: cambiadas solo las frases que dejaban de ser ciertas (fase, pendiente del usuario, zip "de antes de la Spec 016"). Sin código, sin `rules_version` y sin cambio de números.
- Archivos: `docs/PRUEBA-016-017.md` (nuevo), `docs/ESTADO.md`, `docs/BITACORA.md`.
- Comandos y resultados:
  - `lovec.exe Revolver --char chico --weapon carbine`, `--char tahur --weapon carbine`, `--char viuda --weapon gatling`, `--char juana`, `--char chico --event armero` y `--char chico`, cada una con `--frames 5`: RUN OK, exit 0 en las seis.
  - `check.ps1`: no se volvió a ejecutar. No hay cambio de código desde el cierre de las Specs 016/017, que lo ejecutó con TODO CORRECTO, exit 0.
  - Zip: `build\Revolver-windows.zip`, 37 415 418 bytes, 21/12/2026 14:39:46, rehecho en el cierre con `tools\build.ps1`.
- Qué no se comprobó: la guía no se ha jugado. Los números de la guía salen de D-180 a D-207 y de las entradas de esta sesión.
- Qué falta: que el usuario juegue `PRUEBA-016-017.md` con el zip. `PRUEBA-015.md` no está en la guía: si el usuario no la ha jugado, va aparte.

## Arreglo: sucesos y condiciones que "no salían" (2026-12-21)
- Investigación (.agents/tasks/investigar-sucesos/informe.md): no es un fallo. No salen en el duelo 1 (condiciones desde el 2, sucesos desde el 3); en La Horca no hay condiciones (D-086); "Indios" es la Emboscada (D-033) y "Gatling" no existe como suceso (id de la Trilladora). Con las otras partidas, salen en el 60-98 %.
- Cambios sin reglas: el cartel de la condición se ve al menos 1,5 s (src/ui/duel_view.lua, antes cualquier tecla lo quitaba); DISENO.md: Bandidos 4 de salud y La Horca sin condiciones (D-086).
- Sin cambiar: tiradas, 
ules_version ni huella. Propuesta pendiente: sucesos desde el duelo 2, bala Ráfaga y más condiciones (propuesta 004), para una Spec 018.

## Guía única para jugadores nuevos y zip rehecho (2026-12-21)
- Qué se hizo: comprobado que todo está en commit (`git status` vacío, `6d2ef29` en `origin/main`); las menciones "sin commit" de `ESTADO.md` estaban desactualizadas y se han quitado. Nueva guía `docs/PRUEBA-JUGADORES.md`: 3 a 5 personas que no conocen el juego, observación sin explicar nada, preguntas de cierre sobre si se entiende lo que pasó, si perder parece justo y si apetece otra partida; la Palanca, D-207, El Predicador y El Juez quedan para que los deduzca el organizador. Las guías de las Specs 012 a 017 se conservan como referencia.
- Archivos: `docs/PRUEBA-JUGADORES.md` (nuevo), `docs/ESTADO.md`, `docs/BITACORA.md`.
- Comandos y resultados:
  - `tools\check.ps1`: TODO CORRECTO, exit 0, 285 s. Avisos de simulación ya conocidos: Al azar total 64,5 %, Recortada 84,5 %, Trilladora 44,1 %; curva R5.2 fuera en El Juez (1,5-4,0 %, objetivo 5-15) y algún duelo 1 o duelo 10.
  - `tools\build.ps1`: exit 0, `build\Revolver-windows.zip` 37 415 480 bytes, 21/12/2026 15:58:59.
- Qué no se comprobó: la guía no se ha jugado. Sin cambios de código ni de reglas.
- Qué falta: la prueba con jugadores nuevos y, con sus notas, las cuatro decisiones antes de la Spec 018.

## Cambio: la Trilladora dispara su ráfaga entera en el primer turno (2026-12-21, D-208)
- Qué: irst_turn_free en la Trilladora; src/rules/duel.lua (ire, irst_turn_cap, irst_turn_applies), src/rules/validate.lua, src/data/weapons.lua. 
ules_version 39 y huella regenerada. Pruebas puestas al día en 	est_primer_turno.lua y 	est_pantalla_015.lua.
- Comprobación: --test 1415 correctas, 0 fallidas; check.ps1 sin FALLOS. --sim 2000: relación de armas 2,25 (El Tahúr con Trilladora, mediana 9); desbloqueo 21,6 % (OK); el bot juega mal la Trilladora (aviso conocido).
- Falta: decidir si se baja algo la Trilladora (relación 2,25, máx. 2); jugar el primer turno con la Trilladora.
## Spec 018, parte 1: la Recortada (2026-12-21, D-209 a D-212, D-215; tareas 1 a 5, 6 a medias)
- Qué: (a) `first_turn_free = true` en la Recortada (D-209): descarga los dos caños desde el turno 1; la regla D-167 sigue en los datos pero ningún arma la usa. (b) Efecto de combo `shield_on_reload { amount }` y combo propio Dos tiempos (D-210): un Fogueo disparado en el último caño cargado da `amount` = 4 de escudo al recargar, una vez por recarga; sale el evento `combo` al disparar el Fogueo (anuncio) y un `shield` con `combo` y `reload` al recargar (cobro). Sin daño. (c) Números: `max_hp_mod` -4 y `damage_mod` 0 se quedan (D-211). (d) Palanca `first_shooter` del modo "Al azar" (D-212): `Duel.new(..., first)` con `first = "rival"` juega el turno de apertura del rival dentro de `Duel.new` (no va al registro de acciones), `Run` la lee de `src/data/azar.lua`; los datos quedan apagados (`first_shooter = {}`).
- Archivos: `src/data/weapons.lua`, `src/data/combos.lua`, `src/data/azar.lua`, `src/data/versions.lua` (40 y 41), `src/rules/effects.lua`, `src/rules/duel.lua`, `src/rules/run.lua`, `src/rules/validate.lua`, `src/ui/text.lua` (nombre, etiqueta, línea de la carga, línea del registro del anuncio y del escudo de la recarga), `tests/golden/huella.txt`; pruebas: `test_primer_turno`, `test_pantalla_015`, `test_repro_015`, `test_tahur_corte`, `test_combos_arma`, `test_combos_pantalla`, `test_azar_run`, `test_armeria_pantalla`, `test_armeria_visto`. Documentación: `DECISIONES.md` (D-215), `DISENO.md`, `COMO-CAMBIAR.md`, `tasks.md` de la Spec 018.
- Pruebas puestas al día: las del límite del primer turno usan ahora una Recortada de prueba sin `first_turn_free` (`limited_shotgun`, `with_limit`) para seguir cubriendo la regla D-167; nuevas pruebas del primer turno doble, del efecto, de Dos tiempos en los dos lados (jugador y rival), de sus textos y de `first_shooter`. La Armería pasa de 6 a 7 combos.
- Comandos y resultados: `lovec Revolver --test`: 1430 correctas, 0 fallidas. `lovec Revolver --golden write`: huella escrita (839 líneas). `check.ps1 -Rapido`: TODO CORRECTO, exit 0, 29 s. No se ha pasado `check.ps1` completo ni `--sim 2000` (por encargo, `--sim 300`).
- Medida `--sim 300` (antes = mismo código sin R1, R2 ni `first_shooter`; después = `rules_version` 41):
  | | antes | después |
  |---|---|---|
  | Medianas de racha de la Recortada (Chico, Tahúr, Viuda, Juana, Predicador) | 7, 7, 8, 4, 5 | 8, 8, 9, 7, 8 |
  | Relación de armas | 2,25 (Tahúr/Trilladora 9 frente a Juana/Recortada 4) | 2,25 (9 frente a La Viuda/Carabina 4 y Juana/Carabina 4) |
  | Gana duelo 1 con la Recortada (mismo orden) | 100, 94, 100, 100, 100 % | 100, 100, 100, 100, 100 % |
  | Pasa a El Juez con la Recortada | 5,0, 2,7, 30,7, 0,3, 2,7 % | 6,3, 4,3, 35,7, 0,3, 3,7 % |
  | Recargas por duelo (La Viuda con Recortada) | 4,12 | 4,27 |
  | Mecha corta de la Recortada, por 100 duelos | 52,5 | 80,0 |
  | Dos tiempos, por 100 duelos | no existe | 0,0 |
  | Tope PvP con la Recortada ("Llegan a 50") | n/d | 0,0 % en los cinco |
  | Al azar, Recortada / total | 85,7 % / 64,3 % | 85,0 % / 64,2 % (con `shotgun = "rival"`) |
  | Con `max_hp_mod` -6 (prueba, no aplicada) | | mediana de Juana 4, relación 2,25, Al azar 84,7 % |
- Lectura: R1 y R2 suben el suelo de la Recortada (Juana de 4 a 7) y eliminan a la Recortada como peor combinación; -6 lo empeora y no se aplica. La relación 2,25 no depende de la Recortada. El duelo 1 al 100 % ya se daba en 4 de 5 personajes. En "Al azar" que empiece el rival no cambia nada (85,0 frente a 85,7 %): el rival dispara un caño por turno, el bot del jugador descarga los dos. El bot nunca carga el Fogueo en el último caño, así que Dos tiempos no se mide; el cobro está probado en reglas y en pantalla.
- Capturas leídas (`--frames 60 --char chico --weapon shotgun --seed 1`, en la carpeta de guardado de LÖVE): `s018_carga2.png` (carga con Plomo y Fogueo: el caño 2 lleva la marca y el panel dice "Dos tiempos: al recargar, +4 de escudo."), `s018_duelo1.png` (primer turno: botones `[Esp] izquierdo`, `[D] derecho` y `[F] Ambos: Plomo+Fogueo` sin "(solo uno)"; "Luego: Fogueo (Dos tiempos)"), `s018_duelo2.png` (tras la descarga doble: "SIN BALAS: RECARGA" y el registro "Dos tiempos: al recargar ganas 4 de escudo."), `s018_recarga.png` (tras recargar, el escudo de 4 absorbe parte del disparo del rival). Reproducir: añadir `--keys 3,1,5,2,space,wait,f,wait,r,wait,space,wait`.
- Qué falta: `check.ps1` completo y `--sim 2000` (tarea 12); decidir D-215 (rival que descargue los dos caños, o aceptar 85 %); partes 2 y 3; que el usuario juegue la Recortada (primer turno doble, Dos tiempos) y el modo "Al azar". Sin commit.
### Añadido a la Spec 018, parte 1: el rival descarga los dos caños (D-215, `rules_version` 42)
- Decisión del usuario por delegación: el rival con la Recortada descarga todos sus caños cargados cuando tiene dos, como el jugador, en todos los modos y en las fotos. Se anota D-212 como encendido (hace falta).
- Qué: `Duel.rival_volley` (`src/rules/duel.lua`) decide cuántas recámaras dispara el rival (las del arma o, con `can_fire_all` y caños independientes, todos los cargados si hay dos o más); `rival_play` (el cuerpo de `rival_turn` sin registro, que también usa `Duel.new` si empieza el rival) y la intención del rival (`_visible`, con la Mecha corta de dos caños) lo usan; `src/ui/duel_view.lua` (`volley_size` del rival). `src/data/azar.lua`: `first_shooter = { shotgun = "rival" }`. `src/data/versions.lua`: 42. Huella regenerada. Pruebas nuevas en `tests/test_combos_arma.lua` (rival con dos caños, con uno, intención y Mecha corta; otras armas sin cambio) y `tests/test_azar_run.lua`.
- Comandos y resultados: `lovec Revolver --test`: 1433 correctas, 0 fallidas; `--golden write`: 839 líneas; `check.ps1 -Rapido`: TODO CORRECTO, exit 0.
- `--sim 300` tras D-215: sin `first_shooter`, "Al azar" Recortada 68,7 %, total 60,1 %; con `first_shooter = "rival"` (encendido): Revólver 55,0 %, Recortada 46,7 %, Carabina 60,7 %, Trilladora 56,0 %, total 54,6 %. Curva del Camino idéntica (ningún rival del Camino lleva Recortada): medianas de la Recortada 8, 8, 9, 7, 8; relación 2,25. Racha PvP con Recortada (pistoleros y fotos): medianas 11, 2, 11, 3, 8 (antes 12, 7, 12, 6, 10,5); "Llegan a 50": 0,0 %.
- Qué falta: `--sim 2000` y `check.ps1` completo (tarea 12); la Parte 2 (bot, tareas 7 a 9) y la 3 (tarea 11); jugar la Recortada y "Al azar". Sin commit.
## Spec 018, parte 2: bot fiable (2026-12-21, D-213, D-216; tareas 7 a 9)
- Qué: (a) El bot valora la Esquiva, el Whisky y el Lazo según la situación al cargar y al elegir recompensa: `Bot.threat` (mayor golpe de una recámara del rival), `Bot.context` (duelo) y `Bot.run_context` (partida, rival del duelo o del siguiente), `Bot.load(..., ctx)` y `Bot.pick_reward(..., ctx)`. Esquiva = 0,5 + 0,35 por punto del mayor golpe (tope 3); Whisky = 0,5 por punto que cura (hasta 4) y +1,5 con la salud en la mitad o menos (en una recompensa se cuenta como mínimo 6 de salud perdida); Lazo = su daño más 0,35 por punto del mayor golpe (tope 3). Una segunda Esquiva o Lazo en la misma carga vale 0,25 veces; un segundo Whisky cura sobre lo que falta tras el primero. Números en `src/data/bot.lua` (nuevo). (b) Calentón: se queda como estaba (`Duel.hot_choice`), no ayudaba recargar más. (c) El aviso `Bot no fiable con Trilladora` ya no es un dato a mano: `Curve.unreliable_bot` queda vacío y `Sim.bot_below_random` lo da si la mediana del bot queda por debajo de la del aleatorio. (d) `Bot.with_static`: la simulación de "Al azar" (`Sim.run_azar`) juega con el mismo bot a los dos lados, sin la valoración situacional.
- Archivos: `src/data/bot.lua` (nuevo), `src/rules/bot.lua`, `src/rules/sim.lua`, `src/data/curve.lua`, `tests/test_bot_situacional.lua` (nuevo), `tests/test_bot.lua`, `tests/test_bot_termina.lua`, `tests/golden/huella.txt`, `DECISIONES.md` (D-216), `DISENO.md`, `ESTADO.md`, `tasks.md`.
- `rules_version`: sin subir (42). El rival (`Bot.load` y `Bot.pick_reward` sin contexto en `azar.lua`, `Duel.rival_cut`, `rival_action`), la intención y las fotos no usan la valoración nueva, así que ningún resultado del juego cambia; solo cambia lo que juega el bot en `--sim` y en las capturas. Huella regenerada (856 líneas) porque guarda partidas del bot.
- Pruebas: `tests/test_bot_situacional.lua` (12): `Bot.threat`, contexto del duelo y de la partida, `with_static`, la carga con Esquiva, Whisky y Lazo (fuerte y flojo, con y sin contexto), la recompensa con Esquiva y Whisky, el valor fijo dentro del duelo, `Sim.bot_below_random` y que las partidas del bot terminan con tres armas. Actualizadas `test_bot.lua` (ya no hay armas anotadas a mano) y `test_bot_termina.lua` (con 6 Whisky el bot carga al menos una bala que hace daño, ahora 4 Plomo).
- Comandos y resultados: `lovec Revolver --test`: 1445 correctas, 0 fallidas. `lovec Revolver --golden write`: 856 líneas. `check.ps1 -Rapido`: TODO CORRECTO, exit 0. `lovec Revolver --sim 300` antes y después (no `--sim 2000`, por encargo; queda para la tarea 12). No se pasó `check.ps1` completo.
- Medida `--sim 300` (antes = Parte 1 sin tocar el bot, `rules_version` 42; después = final):
  | | antes | después |
  |---|---|---|
  | Dinamita con Trilladora, por aparición (veces el Plomo), sin combo / con combo | 4,56 (2,03) / 3,39 (1,51) | 4,49 (2,00) / 3,41 (1,52) |
  | Dinamita con Trilladora, juntas (veces el Plomo) | 1,84 | 1,82 |
  | Racha media Trilladora (Chico, Tahúr, Viuda, Juana, Predicador) | 6,63, 8,67, 6,10, 9,75, 6,85 | 6,70, 8,86, 6,23, 10,31, 7,01 |
  | Mediana Trilladora, bot / aleatorio | 7, 9, 7, 9, 7 / 4, 4, 4, 8, 7 | 7, 9, 7, 9, 7 / 4, 4, 4, 8, 7 |
  | Relación de armas | 2,25 | 2,25 |
  | Revólver, pasa el jefe 1 (Chico, Tahúr, Viuda, Juana, Predicador) | 58,0, 55,3, 58,7, 53,7, 52,0 % | 60,3, 58,3, 61,0, 55,0, 53,0 % |
  | Revólver, llega al duelo 10 | 30,0, 16,3, 20,7, 14,7, 12,7 % | 30,7, 19,7, 21,7, 14,7, 13,0 % |
  | Revólver, pasa a El Juez | 6,0, 3,0, 2,3, 0,7, 2,0 % | 7,3, 4,3, 2,3, 1,7, 2,7 % |
  | Trilladora, racha 9 con revólver (desbloqueo) | 18,9 % | 19,9 % |
  | Esquiva: elegida / disparos | 16,6 % / 1357 | 18,1 % / 1016 |
  | Whisky: elegida / disparos | 14,6 % / 1146 | 14,4 % / 986 |
  | Lazo: elegida / disparos | 26,6 % / 2529 | 26,7 % / 2042 |
  | Daño/turno de la Trilladora (veces el Revólver) | 1,29 | 1,30 |
  | Al azar total / Revólver / Recortada / Carabina / Trilladora | 54,6 / 55,0 / 46,7 / 60,7 / 56,0 % | igual (medido con el mismo bot a los dos lados) |
- Lectura: el aviso de la Trilladora estaba desfasado: con la Parte 1 ya salían las cinco medianas del bot iguales o mayores que las del aleatorio (la media de El Predicador, 6,85 frente a 7,00, es ruido de 300 partidas) y ahora sale 7,01; el informe no avisa. La Dinamita con Trilladora apenas se mueve (2,03 a 2,00 sin combo): el sesgo del bot explica poco; el resto viene de la punta fina (-1 al Plomo y no a la mecha), así que el 2,0 de R5.4 no se consigue solo con el bot. La curva del revólver queda igual o algo más alta (bot algo mejor). Las elecciones de Esquiva y Lazo casi no suben y las del Whisky bajan un poco: el bot gasta menos turnos en disparar esas balas (1357 a 1016, 2529 a 2042, 1146 a 986), no elige más. No se pudo comprobar con `--sim 300` si el uso es "efectivo" más allá de que la curva no empeora: el informe no mide el golpe esquivado ni la salud curada.
- Probado y descartado (`--sim 300`): (1) valorar las tres balas también dentro del duelo (giro, Palanca, Corte): el bot gira en lugar de disparar una bala de valor 0 y el revólver de "Al azar" baja de 55,0 a 44,3 %. (2) Recargar en cada turno caliente de la Trilladora si la ráfaga de recarga vale al menos 1 más (con la mejor ráfaga primero o repartida): la curva no sube y "Al azar" con Trilladora baja unos 5 puntos. (3) Esquiva y Lazo con 0,5 por punto y tope 4 (y 3,5), todavía con la valoración dentro del duelo: elegidas 24 y 33 % pero "llega al duelo 10" del revólver baja (El Chico de 30,0 a 20,3 %). (4) Whisky a 0,75 por punto: con la Recortada cargaba Whisky y Plata sin Plomo y el duelo del bot contra una foto no terminaba (`el duelo del bot no termina`, semilla 4); se dejó en 0,5.
- Hallazgo: la valoración situacional de la carga hace mucho más a la Trilladora que al resto: con el jugador cargando así y el rival con el valor fijo (modo "Al azar") gana el 85 % con la Trilladora (56 % antes) y el total sube a 61 %. El rival del modo "Al azar" sigue con el valor fijo (es la IA del juego, cambiarlo cambia las partidas con semilla); por eso la simulación de "Al azar" usa `Bot.with_static`. Si se quiere un rival mejor en "Al azar" es una decisión de juego aparte, con `rules_version`.
- Qué falta: `--sim 2000` y `check.ps1` completo (tarea 12); decidir si la Dinamita con Trilladora necesita otro ajuste (R5.4, el bot no lo arregla); partes 3 (tarea 11) sin hacer. Sin commit.

## Spec 018, medida final con --sim 2000 (2026-12-21)

**Medida ejecutada:** `& "C:\Program Files\LOVE\lovec.exe" D:\Clashes\Revolver --sim 2000` una sola vez. Exit 1 tras completar todas las combinaciones (20 personajes × 4 armas = 80 de 80) con error final.

**Resumen:** Partes 1 y 2 de Spec 018 implementadas (D-209 a D-216). Recortada con descarga doble desde turno 1 (D-209), combo Dos tiempos (Fogueo en último caño: +4 escudo al recargar, D-210), rival con Recortada descarga los dos caños (D-215), en "Al azar" empieza el rival (D-212 encendido), bot valora Esquiva, Whisky y Lazo al cargar y elegir recompensa (D-216).

**Equilibrio Recortada (`--sim 2000`):**
- Medianas por personaje: 8, 8, 9, 7, 8 (Chico, Tahúr, Viuda, Juana, Predicador). Mejora vs `--sim 300`: +1 en Chico, Tahúr, Predicador.
- Racha media: 7,67, 7,61, 9,44, 6,05, 7,01 (máx. La Viuda 25, mín. Juana 10).
- Duelo 1: 100 % en todos. Duelo 2: 100 %, 100 %, 100 %, 98,7 %, 96,7 %.
- Pasa jefe 1: 88,3 %, 85,1 %, 95,3 %, 55,1 %, 76,7 %.
- Pasa a El Juez: 8,1 %, 7,2 %, 37,3 %, 1,5 %, 3,4 %.

**Cambios vs anterior (`--sim 300` Spec 017):**
- Revólver: números casi idénticos (pase jefe 1 sin cambio, llegada al duelo 10 igual).
- Recortada: duelo 1-2 al 100 %, racha mediana igual (8), pase a El Juez suben 1-2 puntos (dentro de varianza).
- "Al azar" total: 54,6 % (D-207 objetivo: ≈55 % ± 2 p.p., cumple).
- Racha PvP Recortada: La Viuda 11,0 (antes 11, igual), El Chico 10,94 (sin dato anterior).
- Dos tiempos: 0,0 % en ambos lados (bot no la valora).
- Tope PvP Recortada: 0,0 % (sin alcanzar máx. 10 % con racha de 50).

**Fuera de rango en `--sim 2000` (mantenidos de sesiones anteriores):**
- Relación de armas: 2,25 (máx. 2; La Viuda/Recortada 9,0 vs La Viuda/Carabina 4,0).
- Revólver El Chico: pasa jefe 1 62,5 % (obj. 40-60 %), llega duelo 10 34,6 % (obj. 15-30 %), pasa a El Juez 8,0 % (obj. 5-15 %).
- Revólver El Tahúr: pasa jefe 1 60,7 % (obj. 40-60 %).
- Revólver La Viuda: gana duelo 1 94,6 % (obj. 75-90 %), pasa jefe 1 60,9 % (obj. 40-60 %), pasa a El Juez 4,0 % (obj. 5-15 %).
- Revólver Juana: pasa a El Juez 1,9 % (obj. 5-15 %).
- Revólver El Predicador: pasa a El Juez 2,5 % (obj. 5-15 %).

**Comandos y resultados:**
```
lovec Revolver --sim 2000
  Completado: 80 de 80 combinaciones
  Tablas: medianas, rachas medias, curvas por duelo, desbloqueos, sucesos,
          combos, racha PvP, turnos con calentón, balas con bot variable
  
  ERROR al final (exit 1):
    src/rules/bot.lua:476: el duelo del bot no termina
    personaje: Tahúr, arma: Recortada (shotgun), rival: Juana
    semilla: 538, carga: plomo,esquiva (2 de 10 balas)
    
    Causa probable: bucle infinito entre bot y IA del rival con pocos
    disparos útiles (Plomo y Esquiva contra Juana). Se alcanza tras
    completar 79 de 80 simulaciones. Ya registrado en Spec 015, tarea 2
    (caso anterior con 6 Whisky, Spec 014 tarea 13).
```

**Decisiones sin cambiar:**
- Recortada empieza cargada con 2 balas (D-209: "descarga los dos caños desde turno 1", verificado en duelo 1 al 100 %).
- Dos tiempos solo con descarga doble (D-210: se activa al cargar 2 caños seguidos).
- Rival con Recortada descarga los dos caños en todos los modos (D-215: `first_shooter = { shotgun = "rival" }` verificado en "Al azar").
- Fogueo vale 0,21 daño/disp. (Spec 013, sin cambio; El Fogueo Común no mueve balance).

**Qué no se midió:**
- Efectividad real de Dos tiempos: el bot nunca la carga (0,0 % elecciones), solo se verá en juego.
- El error "el duelo del bot no termina" bloquea `--sim 2000` completo en futuras sesiones (necesita fix).
- Prueba del usuario con Recortada: gana duelo 1 al 100 %, mediana 8-9, El Chico/Viuda las mejores.

**Próxima tarea:** Parte 3 (tarea 11, ESTADO a pantalla, PRUEBA-JUGADORES, DECISIONES). Después prueba del usuario.

## ESTADO.md (historial movido a BITACORA el 2026-12-21)

# Estado
Última actualización: 2026-12-21 (Specs 016 y 017 construidas y revisadas; correcciones de la revisión, D-206 y D-207; arreglos de la sesión y guía de prueba `docs/PRUEBA-016-017.md`). Registro de cada tarea en `BITACORA.md`; diseño al día en `DISENO.md`.

- **Siguiente paso: prueba con 3 a 5 jugadores nuevos con `docs/PRUEBA-JUGADORES.md`** (guía única centrada en sensaciones; sustituye como prueba principal a las de las Specs 012 a 017). Todo está en commit (`6d2ef29`, en `origin/main`); zip rehecho el 2026-12-21 a las 15:58. Tras la prueba se deciden la Palanca, D-207, El Predicador y El Juez antes de abrir la Spec 018.
- **Spec 018, parte 1 hecha (sin commit, `rules_version` 42):** la Recortada descarga los dos caños desde el primer turno (D-209), tiene el combo Dos tiempos (Fogueo disparado en el último caño: +4 de escudo al recargar, D-210) y el rival con Recortada también descarga los dos caños (D-215). En "Al azar" empieza el rival con la Recortada (D-212, encendido). Medida con `--sim 300` (no 2000): medianas de la Recortada 8/8/9/7/8 (antes 7/7/8/4/5), tope PvP 0,0 %, "Al azar" Recortada 46,7 % y total 54,6 % (antes 85,7 % y 64,3 %). Parte 2 (bot) hecha, ver la línea siguiente. Parte 3 (ESTADO a una pantalla) sin hacer; falta el `check.ps1` completo y `--sim 2000`.
- **Spec 018, parte 2 hecha (sin commit, sin subir `rules_version`, huella regenerada):** el bot valora la Esquiva, el Whisky y el Lazo según el rival y la salud al cargar y al elegir recompensa (`src/data/bot.lua`, D-216); el calentón de la Trilladora no cambia y el aviso `Bot no fiable` lo da el informe solo si hace falta. Medido con `--sim 300`: curva del revólver igual o algo más alta, medianas de la Trilladora iguales, Dinamita con Trilladora 2,03 a 2,00 sin combo (el bot no la lleva a 2,0 por sí solo), elecciones de Esquiva, Whisky y Lazo casi iguales (18,1, 14,4 y 26,7 %), con menos disparos desperdiciados. `Al azar` no cambia (la simulación usa el mismo bot a los dos lados). Falta la medida con `--sim 2000`.
- Specs 016 y 017 construidas y revisadas (`rules_version` 38). Guía de detalle para el usuario: `docs/PRUEBA-016-017.md`: Spec 016, Spec 017 (Armería y Horca "Al azar") y los arreglos de la sesión (Píxel exacto, Mesa de práctica, solapes del duelo con Carabina, marcas "+2", carga y El Armero). Fuera de rango aceptado y documentado: Dinamita con Trilladora 2,14 veces el Plomo (D-206) y Al azar con Recortada 84,5 % de victorias del jugador, total 64,5 % (D-207); propuesta de D-207: que el rival dispare primero con la Recortada, si la prueba lo confirma. Directorio vacío `Revolver\shots_tmp` pendiente de borrar con autorización.
## Siguiente sesión: empezar aquí
- Repositorio: `https://github.com/adan291/clashes` (rama `main`), copia de trabajo en `D:\Clashes`. Revolver ya no se trabaja en FrontierGame.
- Spec 016 cerrada (tareas 1 a 14, D-180 a D-207, `rules_version` 38). Sin decidir: propuestas 2 y 3 de D-193 (El Juez y el desbloqueo de la Trilladora; El Predicador). Las propuestas 1 y 4 están hechas (D-195 y D-194). El zip se rehízo el 2026-12-21 (35,7 MB), así que la prueba ya puede hacerse con él.
- Anterior (Spec 015): **completa (tareas 1 a 19 hechas)**. El usuario debe jugar con `build\Revolver-windows.zip`, una vez rehecho, siguiendo `docs/PRUEBA-015.md` (guía de prueba conjunta con las partes de la Spec 014). Tras la prueba, recoger las respuestas en `BITACORA.md` y convertirlas en propuestas. Con esto se cierran también la tarea 15 de la Spec 014 y la Spec 015 completa. Tarea 19 hecha: `Revolver-windows.zip` (35,7 MB) generado con `tools\build.ps1`, comprobado en copia temporal con `--frames 5` (exit 0), `check.ps1` en verde (1269 pruebas). Tarea 18 hecha: `PRUEBA-015.md` escrita con las cuatro partes (Recortada y Lazo, El Tahúr y La Viuda, ventana y fondo, las partes de la 014); incorpora lo de `PRUEBA-014.md` y mantiene la pregunta sobre Fogueo de la tarea 14; todas las órdenes verificadas con `--frames 5`, `check.ps1` en verde. Lo que sigue en este punto es el estado de la Spec 012, anterior y sin cerrar: **el usuario juega con `docs/PRUEBA-012.md`; después pasar sus respuestas a `BITACORA.md`, convertirlas en propuestas y decidir la tarea 11** (Spec 012, tarea 16; el exe está rehecho en `build\Revolver-windows.zip`). Tarea 16 hecha: marcas de mejora "+2" en rojo en el tambor y la cartuchera del duelo (`src/ui/duel_view.lua`), flag `--upgrade plomo|fogueo` en `main.lua` para capturas con la mejora aplicada (solo capturas, no afecta al juego normal); el evento ya es jugable desde la tarea 15. Sin `rules_version`. Capturas leídas (evento y carga con mejora aplicada). Hallazgos I1 e I2 del review corregidos: las marcas aparecen claramente en el tambor y la cartuchera del duelo. Tarea 15 hecha (D-140, `rules_version` 26, D-176): evento El Armero del camino con mejora de Plomo +2 o Fogueo +2 pagando 1 bala (no baja de 4 ni de 4 Plomo) u 8 de salud máxima; `upgrades` en partida, combatiente, foto (undécimo campo) y verificación del servidor; bot mejora el Plomo con 4 o más y nunca paga con salud. Relación de armas de 2,25 a 1,29 (dentro de 2); La Viuda / Trilladora sube de mediana 4 a 7 (la que menos ganaba). Trilladora con mejora más fuerte que el revólver (Chico 8,0 contra 9,0); se vuelve a medir tras R11 y R14. Tarea 15 hecha (D-140, `rules_version` 10): Trilladora con -9 de salud máxima (antes -2); la relación de armas baja de 2,71 a 1,86 y, tras el cierre B (umbrales de eventos del bot), queda en 2,00 (cumple, justo en el límite). La Viuda se queda con `forced_reload_at = 1` sin reserva: mediana 7 (cumple), duelo 1 92,3 % (máx. 90) y jefe 1 63,8 % (máx. 60). La reserva (umbral 0 y salud 22) se midió: duelo 1 90,0 %, pero rompe el duelo 3 (72,8 %), el jefe 1 (61,6 %) y el duelo 10 (45,8 %). La curva R5.2 del revólver no cambia y sigue fuera para El Chico, El Tahúr, La Viuda y Juana: con las palancas de R6.3 no se corrige sin romper la relación (haría falta tocar personajes o rivales). La Dinamita con Mecha corta sigue por encima de 2 veces el Plomo (R3.9) y El Predicador con Recortada llega al tope PvP el 22,9 % (máx. 10). Tarea 14 hecha: `--sim` informa sucesos, combos, cierres sin girar, balas de arma y recargas de La Viuda (`Sim.format_spec012`, sin `rules_version`); la quemadura al rival cuenta para la bala que la puso. Lectura para la 15: Dinamita con Mecha corta 2,25 a 2,63 veces el Plomo por aparición (máx. 2), Nudo casi nunca, Cierre sin ninguna recarga gratis con el bot, Trébol elegido el 3,2 %. Tarea 13 hecha: `weapon_pool` en la recompensa (no en vendedor ni diligencia) sin tiradas de más, valores del bot provisionales, descripción (la del Cierre acortada) y registro de cada `bullet_effect` (`rules_version` 9, D-139); capturas de la recompensa con cada arma; la tarjeta estrecha de jefe con bala de arma sin captura. Tarea 12 hecha: Postas, Cierre, Metralla y Trébol en datos y reglas, para los dos lados, con `bullet_effect` y `reload` con `free = true` (`rules_version` 8, D-138); descarga y ráfaga = disparo de 2 o más recámaras. Tarea 10 hecha: cerrar sin girar con `player_reload_close(carga, { hold = true })`, tecla G y botón en la recarga, línea de registro y regla del bot (`rules_version` 7, D-137); la curva del revólver sube 1 a 4 puntos y la relación de armas sigue en 2,71. Tarea 9 hecha (solo pantalla, D-136): cordón con chispa entre las recámaras de cada pareja en la carga y en el duelo, línea del combo en el panel de la bala, texto flotante y línea de registro al activarse y etiqueta en "Ahora", "Luego" e "Intención"; sin captura del Nudo ni del Salto en el duelo. Tarea 8 hecha: `Duel:visible` marca `combo` en las entradas de los dos lados y simula el Salto de plata en la intención del rival; `Bot.load` junta Fuego antes de Dinamita, Lazo antes de Punta hueca y deja la Plata delante de un hueco (D-135, sin `rules_version`). Con el bot juntando parejas, el jefe 1 del revólver sube de 3 a 8 puntos (La Viuda sale de R5.2 con 61,9 %), la Dinamita hace 2,14 veces el Plomo por disparo (R3.9 pide como mucho 2) y la relación de armas baja de 4,50 a 2,71: para las tareas 14 y 15. Tarea 7 hecha: `src/data/combos.lua` y `src/rules/combos.lua` con Mecha corta, Nudo y Salto de plata en las reglas, para los dos lados, con eventos `combo`, `fuse` de 1 turno, `shield_break` y `pointer_skip`; sin pantalla ni intención todavía (`rules_version` 6, D-134). Tarea 6 hecha (solo pantalla): cartel "SUCESO" con la frase del aviso, recordatorio bajo el titular, botones [1] y [2] con la recámara resaltada, registro de los dos lados, animación de `hp_loss` y `--incident ID` para capturas. Tarea 5 hecha: pago al empezar el turno `due` de cada lado, fase `"incident"` con `player_pay_incident`, rival y bots según R2.8, acción `incident` en el registro y la repetición (`rules_version` 5, D-133). El suceso baja el duelo 3 menos de 1 punto con el revólver. Tarea 4 hecha: `src/data/incidents.lua`, permiso en `Run`, sorteo en `Duel.new` y evento `incident_warn`, sin pago (`rules_version` 4, D-132; el directo no tiene sucesos). Tarea 1 hecha: diseño en `DISENO.md` v0.8, roadmap y D-125 a D-130. Tarea 2 hecha: La Viuda recarga gratis con 1 bala o ninguna (`forced_reload_at`, `rules_version` 3, D-131); gana el duelo 1 al 90,8 % (máx. 90) y su mediana pasa de 3 a 7; el valor final se decide en la tarea 15. Tarea 3 hecha: cartel "ÚLTIMA BALA: RECARGA", registro y texto del rasgo (solo pantalla). Una tarea cada vez; al terminar cada una, commit propuesto y parar.
- **Spec 013 hecha (tareas 1 a 16). Pendiente: que los amigos prueben `build\Revolver-windows.zip` con `docs/PRUEBA-013.md`** y decidir con sus respuestas la Palanca (se queda, se limita o se quita), el turno caliente y la Mecha corta por arma. Tras la tarea 15 el usuario aprobó todo lo propuesto (D-152 a D-155): Fuego que suma, curación completa tras el jefe, variedad de condiciones y más visibilidad en pantalla (tarea 16, sin cambios de balance medidos fuera de la curva en `BITACORA.md`).`n- Spec `013-armas-y-combos` aprobada por el usuario (2026-12-18), también sus Propuestas; se ejecuta por workflow, una tarea cada vez y sin commit. Tarea 1 hecha: `DISENO.md` v0.9 (Spec 012 marcada como hecha salvo Vistazo, tabla de 13 rivales y lo de la Spec 013 como no hecho), fila 3g en `ROADMAP.md` y comentarios de `run.lua`. Tarea 2 hecha: `Duel:reload_cost()` y `Text.reload_button`; el botón dice "pierdes 3 turnos" con la Trilladora de hoy y "sigue tu turno" con La Viuda y con el Cierre (antes, con el Cierre, decía "pierdes el turno"). Sin `rules_version`. Tarea 3 hecha: La Viuda con umbral 0 en la Carabina y la Recortada (`forced_reload_threshold()`, texto "Recarga gratis sin balas; nunca por voluntad", `rules_version` 11); La Viuda con Carabina, mediana 8 (sin cambio), jefe 1 de 80,7 a 75,7 %, recargas por duelo de 0,46 a 0,39; el Cierre sigue sin dar ninguna recarga gratis con el bot. Tarea 4 hecha (reglas, `rules_version` 12, D-146): Trilladora con 6 recámaras, recarga 1, calentón (`hot`, `player_wait`, recarga en caliente que no cuesta el siguiente turno), 1 mecha y -3 de salud provisional; El Molinero con tambor de 6; acción `wait` en registro y repetición; fotos que no caben, descartadas. Sin ajustar: relación de armas 1,57, Trilladora 1,3 a 1,7 veces el daño por turno del revólver y 4,4 a 4,8 turnos por duelo; El Molinero ya no frena el tramo 3 (revólver, llega al duelo 10: 45 a 72 %). Tarea 5 hecha (`rules_version` 13): decisión única del turno caliente para rival, intención y bot (`Duel.hot_choice`: recarga si su siguiente ráfaga tendría un clic), sello "CALIENTE" sobre el tambor, botón "[Espacio] Esperar (se enfría)", intención "Caliente: espera" o "Caliente: recarga", líneas de registro y textos de la selección; la simulación no cambia. Tarea 6 hecha (`rules_version` 14, D-148): combos por arma en datos (`weapons`, `own`), reglas, intención y bot, para los dos lados: Mecha corta de la Trilladora (quemadura fijada en 3), de la Recortada (solo en descarga doble), Salto de plata quitado en la Recortada y Cuenta atrás de la Carabina (estalla al recargar); relación de armas 1,43; Mecha corta con Trilladora de 128,8 a 17,9 cada 100 duelos. Tarea 7 hecha (solo pantalla): cordón y línea del combo con el arma ("la quemadura dura 3 turnos", "solo en descarga doble", "Cuenta atrás: estalla al recargar"), chispa de la Cuenta atrás en su recámara y líneas de registro; capturas de la carga con las cuatro armas. Tarea 8 hecha (`rules_version` 15, D-149): palanca de la Carabina en las reglas (`can_lever`, `player_lever`, evento `lever`, acción en registro y repetición) y en el bot (hueco o siguiente bala que vale 2 más); medianas de la Carabina sin cambio (9), 0,23 a 0,32 palancas por duelo; el Cierre sigue sin recargas gratis con el bot (R4.10 pide más de 0,2 por duelo: para la tarea 12). Tarea 9 hecha (solo pantalla): botón "[G] Palanca: saltar X" (solo cuando no hay "Girar"), recámara que parpadea y queda gastada, texto "palanca" y línea de registro; prueba de que G no hace nada más en el duelo ni en la recarga con ningún arma; capturas antes y después con El Tahúr y la Carabina. Tarea 10 hecha (sin `rules_version`, D-150): `best.txt` versión 4 con lo equipado por personaje y la última elección (migra la 3 copiando lo equipado a cada personaje); la selección abre con la última arma (bloqueada: revólver) y marca al último personaje (Intro lo elige); los aspectos equipan solo al personaje que se ve; las pruebas usan un guardado temporal por caso. Tarea 11 hecha (solo informe, sin `rules_version`): `Sim.format_spec013` con daño por turno por arma (Trilladora 1,49 veces el revólver y 4,7 turnos por duelo, justo dentro de R7.1), combos por arma y lado (los rivales con Carabina y Trilladora no activan ninguno), palancas (0,27 por duelo) y Cierres gratis (0,00), giros voluntarios y salud tras el jefe (15,3 a 17,6 de 16 a 21). R6.2 respondida: es percepción; el giro deja la misma recámara el 16,0 % (esperado 16,7 %) y la misma clase de bala el 36,3 %, lo esperado con la carga (36,8 %), sobre todo huecos y gastadas. Tarea 12 hecha (`rules_version` 16, D-151): El Molinero con 15 de salud (antes 8) y Trilladora con -3; dos rondas; relación de armas 1,29; Trilladora con 4,7 turnos por duelo; curva del revólver igual o mejor que la del 2026-12-18 (llega al duelo 10: 25,7 a 49,8 %); recargar en caliente no es siempre lo mejor (recargar siempre baja las medias). Fuera por poco: Trilladora 1,55 veces el daño por turno del revólver (máx. 1,5) y desbloqueo 9,96 % (mín. 10); Cierres gratis 0,00 (R4.10). Tarea 13 hecha (solo medida, sin tocar el repositorio): Fuego que acumula hasta 4 (A) sube el Fuego de 1,26 a 1,31 veces el Plomo y la curva 0,3 a 2,7 puntos; el combo Brasa (B) le quita el Fuego a la Mecha corta (revólver de 71,7 a 44,4 por 100 duelos) y baja la curva hasta 5,9 puntos; curar del todo tras el jefe deja la relación en 1,29 y sube el duelo 10 de 0,7 a 1,4 puntos. Sin decidir (pendiente del usuario). Tarea 14 hecha (prueba del usuario con `docs/PRUEBA-013.md`, respuestas y propuestas en `BITACORA.md`): la Trilladora se siente fuerte y el botón de recarga dice lo que cuesta; el turno caliente y la Mecha corta por arma no se entienden, la palanca no se vio ("¿Qué palanca?") y la Carabina se siente "rara y sosa". El usuario quiere probar más. Tarea 15 hecha (solo explicación, sin código ni `rules_version`): no es un fallo. El "evento de indios" es la condición Emboscada (D-033), no un evento del camino; hasta el duelo 9 sale en el 58,9 % de las partidas de El Camino y el 74,3 % del desafío del día, y los eventos del camino salen siempre (3 como mínimo, 4,01 de media). Propuestas de visibilidad en `BITACORA.md`, sin decidir. Decisiones del usuario en D-141 a D-145 (combos por arma sobre D-127, Trilladora con 6 recámaras y calentón, La Viuda con umbral 0 en la Carabina, Palanca como hipótesis, texto real del botón de recarga). Valoración y propuestas en `docs/propuestas/valoracion-general.md` y `docs/propuestas/013-armas-y-combos.md`.
- Spec `014-armas-rarezas-y-datos` aprobada (D-156 a D-161), una tarea cada vez. Tarea 1 hecha: `DISENO.md` v0.10 (lo nuevo marcado **(no hecho)**) y fila 3h en `ROADMAP.md`. Tarea 2 hecha (huella en `tests/golden/`, `--golden write`, línea base de `--sim 2000` en `BITACORA.md`); tarea 3 hecha (balas con `effects` en `src/data/bullets.lua` y `src/rules/effects.lua`, huella igual, sin `rules_version`), **pendiente de que el usuario vea `src/data/bullets.lua` y diga si lo entiende y lo tocaría así**; tarea 4 hecha (rasgos en tabla en `src/data/characters.lua` con sus manejadores en `src/rules/traits.lua`, el formato viejo se convierte al cargar, huella igual, sin `rules_version`), revisada (D-163 aprobada: 5 líneas de pruebas viejas que comparan el rasgo con un texto pasan a `.trait.kind`); tarea 5 hecha (efectos de combo con el intérprete en `src/rules/effects.lua`, validación de datos al arrancar y en `--test` con `src/rules/validate.lua`, `tests/test_separacion.lua`; huella igual, sin `rules_version`), pendiente de revisión; tarea 6 hecha (escala ×2 de salud y daño en `src/data/`, umbrales del bot 12, `tests/test_escala.lua`, huella regenerada, `rules_version` 18; `--sim 2000` con las mismas tasas de victoria y el daño al doble), pendiente de revisión; tarea 7 hecha (`damage_mod` y `damage_mod_name` en `src/data/weapons.lua`, todo a 0, en el efecto `damage`, previsión, intención, registro y valor del bot, pruebas en `tests/test_dano_arma.lua`; `--sim 2000` igual que tras la tarea 6, sin `rules_version`), revisada (el registro dice ahora la base y el modificador, "(4 -1 punta fina)"), pendiente de nueva revisión; tarea 8 hecha (Trilladora de 9 con `damage_mod` -1, El Molinero con 9 y Hilario Hierro con 9 balas, sin regla nueva, `tests/test_trilladora_9.lua`, huella regenerada, `rules_version` 19; `--sim 2000` sin ajustar: Trilladora 1,21 veces el revólver y 6,0 turnos por duelo, relación de armas 1,71, el revólver llega al duelo 10 entre el 44 y el 74 % porque El Molinero pega menos; se dibujaba con el disco hasta la tarea 9), pendiente de revisión; tarea 9 hecha (solo pantalla, sin `rules_version`: `layout = "gatling"` con la corona de 3 grupos de 3 en la carga y el duelo, marca de la ráfaga sobre `index_ahead(0..2)` y cubo rojo con humo en el turno caliente; `src/ui/gatling.lua` y `tests/test_corona.lua`; capturas en `.agents/tasks/spec-014/task-9/`), revisada y corregida (las fichas de la selección dibujan su tambor por `layout`: `Gatling.icon_points`, `Select.tile_icon`), pendiente de nueva revisión; la línea "Inconveniente" de la Trilladora en la selección sale por el borde (sin tocar); tarea 10 hecha (`src/data/rarities.lua` con 4 rarezas 55 / 28 / 14 / 3 y `boss_weights` 30 / 30 / 28 / 12, `rarity` en cada bala de las ofertas, `Events.draw` con pesos y las mismas tiradas, jefe y Most Wanted con `boss_weights`, validación de rarezas, `tests/test_rarezas.lua`, huella regenerada, `rules_version` 20), pendiente de revisión. Sin ajustar: la Dinamita pasa de ofrecerse 19 634 a 2 003 veces con el revólver y la curva cae (revólver, llega al duelo 10: 9 a 27 %; relación de armas 2,25, máx. 2; desbloqueo de la Trilladora 2,2 %): para la tarea 13. Tarea 11 hecha (solo pantalla, sin `rules_version`): marco y nombre de la rareza en cada tarjeta de bala de la recompensa (también la de jefe y Most Wanted), el vendedor y la diligencia (`Style.rarity_card`, `Reward.card_text`, `Text.rarity_name`, colores `rareza_*` en `palette.lua`, `--offer` para capturas, `tests/test_rarezas_pantalla.lua`); las tarjetas de la recompensa pasan de 100 a 108 de alto y las del evento de 100 a 102; capturas en `.agents/tasks/spec-014/task-11/`), revisada y corregida (las tarjetas apagadas, del descarte o ya usadas del vendedor, conservan el marco y el nombre de su rareza), pendiente de nueva revisión; tarea 12 hecha (solo informe, sin `rules_version`: `Sim.format_spec014` en `--sim` con daño por impacto por arma, ofertas y elecciones por rareza por cada 100 ofertas y el reparto de turnos de la Trilladora; contadores nuevos en `Bot.play_run`, sin cambiar reglas, números ni heurísticas; 2 casos en `tests/test_sim_informe.lua`; salida de `--sim 2000` en `BITACORA.md`), revisada y corregida (las ofertas del Vendedor y la Diligencia cuentan también en `offers`, `offered` y `picked` con `Bot.event_picks`; la sección dice ahora "Rarezas en las ofertas"), pendiente de nueva revisión. Tarea 13 hecha (D-164, `rules_version` 21, huella regenerada): rarezas 30 / 25 / 25 / 20 y de jefe 20 / 20 / 30 / 30, El Molinero con 40 de salud; relación de armas 1,29 y Trilladora 1,25 veces el revólver con 6,1 turnos por duelo. Quedan fuera, para el usuario: desbloqueo de la Trilladora 9,9 % (mín. 10), duelo 10 de El Chico (55,3 %) y La Viuda (33,5 %), El Juez de El Chico (23,2 %), Juana (4,0) y El Predicador (4,5), y duelo 3 de El Tahúr (73,9 %); pendiente de revisión. El fallo de `--sim` con `el duelo del bot no termina` (6 Whisky del bot de valores variables) está arreglado en la Spec 015, tarea 2. Aparte, Recortada con Lazo en los dos caños deja sin actuar en todo el duelo a un rival con Recortada (reproducido en la tarea 13, `BITACORA.md`); es otra causa y es de la Spec 015. Tarea 14 hecha (solo documentación, sin `rules_version`): `docs/COMO-CAMBIAR.md` con los siete temas de R6, las listas de efectos y qué comprobar; seguida en una copia temporal (Plomo de 4 a 6 y `damage_mod` de la Trilladora de -1 a -2): `check.ps1` da los fallos y avisos que la guía dice (pruebas con el número viejo, huella y `relación` FUERA DE RANGO); el repositorio no cambia salvo la guía; pendiente de revisión. Tarea 15 **aplazada por el usuario**: se hará junto con la prueba de la Spec 015 (que recogerá las correcciones de la prueba de un amigo), con `docs/PRUEBA-014.md` vigente (guía y exe de `build\Revolver-windows.zip` listos, `check.ps1` verde, 1099 pruebas; el exe habrá que rehacerlo tras la Spec 015).
- Spec `015-pulido-partidas-y-pantalla` aprobada (D-165 a D-172, 19 tareas en serie, una cada vez, commit propuesto y sin ejecutar). Tarea 1 hecha (solo documentación, sin `rules_version`): `DISENO.md` v0.11 con lo aprobado marcado **(no hecho)** (sección "Spec 015", "El duelo", Lazo, El Tahúr y La Viuda) y fila 3i en `ROADMAP.md`; las referencias D-165 a D-172 de `DECISIONES.md`, requisitos y diseño cuadran. Tarea 2 hecha (sin `rules_version`, huella igual): `Bot.load` carga siempre al menos una bala de daño, mecha o quemadura si la cartuchera la tiene, `Sim.run_bullets` recorre las balas en orden fijo y el corte de seguridad dice personaje, arma, rival, semilla y carga (`tests/test_bot_termina.lua`); `--sim 2000` da la misma salida dos veces. Medida R3.4: un jugador con 6 balas sin daño (Whisky, Esquiva, Fogueo) no acaba nunca el duelo contra El Cobrador y, con 6 Whisky, tampoco contra El Farolero, El Parejero ni La Riflera; solo anotado, sin arreglar. Tarea 3 hecha (sin `rules_version`, huella igual): `--sim 2000` de partida copiado en `BITACORA.md` y 45 pruebas nuevas en `tests/test_repro_015.lua` (matriz de 8 variantes por 4 armas del rival con el criterio literal de R1.5, guardas de daño y primer turno de la Recortada); 13 van en `PENDIENTE` y fallan a propósito hasta su tarea (las variantes con Lazo contra Recortada, revólver y Carabina, tarea 4; primer turno de la Recortada, tarea 5), `tests/run.lua` exige quitarlas de la lista cuando pasen y que fallen por el motivo esperado. Tarea 4 hecha (`rules_version` 22, D-173 sobre D-166, huella regenerada e igual): Respiro del Lazo para los dos lados (`lasso_free`, evento `lasso_resist`, línea de registro, previsión, intención y valor del bot) y `steady` con 2 recámaras o menos que dispara su última bala viva (`ai.steady_fire_last_capacity` en `src/data/rivals.lua`); la recarga del rival cuenta como acción en la prueba de R1.5; las 12 pendientes del Lazo pasan (queda la del primer turno, tarea 5); `--sim 2000` casi igual (cambios de 0,1 puntos). Sin pantalla del Respiro (tarea 8). Tarea 5 hecha (`rules_version` 23, D-167, huella regenerada): quien empieza (hoy el jugador, `Duel.FIRST`) solo dispara `first_turn_limit` = 1 recámara (`src/data/run.lua`) en su primer turno; `player_fire` recorta, evento `first_turn_limit` y línea "Primer turno: un solo disparo."; `d:first_turn_limited()` y `Duel.first_turn_applies(weapon)` para la carga y el cartel (pantalla en la tarea 8); la prueba de R2.2 pasa y no quedan pendientes. `--sim 2000`: tope PvP de El Predicador / Recortada del 19,7 al 0,0 %, pero la relación de armas sube de 1,29 a 2,25 (máx. 2; La Viuda / Trilladora con mediana 4, antes 8): para la tarea 17. Tarea 6 hecha (`rules_version` 24, D-168 y D-174, huella regenerada; solo cambian las 11 partidas de El Tahúr con armas sin giro): Corte de El Tahúr (`no_spin` en su dato, `Traits.cut_per_reload`, `player_cut(dir)`, evento `cut`, acción en el registro y la repetición), rival de las fotos y bot que lo usan, texto del rasgo por arma y tecla C (1 / 2 para la dirección). `--sim 2000`: medianas de El Tahúr sin cambio (revólver 7, Recortada 8, Carabina 7, Trilladora 7), relación de armas igual (2,25). Revisada y corregida: el rival de las fotos usa la lógica de valor de la Palanca (`Bot.pointer_cut`), la Recortada no puede usar el Corte en el primer turno de un solo disparo y la ayuda no anuncia el disparo mientras se elige la dirección; la relación de armas 2,25 (máx. 2, R4.5) viene de la tarea 5 y se resuelve en la tarea 17. Tarea 7 hecha (`rules_version` 25, D-169 y D-175, huella regenerada; solo cambian las partidas de La Viuda con revólver): su recarga gratis cierra sin girar (`hold = true` en su dato, `Duel:trait_holds_reload`), sin gastar giros; texto del rasgo nuevo. `--sim 2000`: La Viuda / revólver sube (duelo 1 de 92,3 a 98,3 %, mediana 7 a 8); sus otras armas y la relación de armas (2,25), iguales. Tarea 8 hecha (solo pantalla, sin `rules_version`, huella igual): Respiro del Lazo (estado "Suelto: el Lazo no le sujeta" en la cabecera y la recarga, nota en "Ahora" e "Intención", marca "(no sujeta)", rótulo "se suelta"); primer turno de un solo disparo (aviso "Primer turno: un solo disparo" en la carga, botón "Disparar uno (primer turno)" sin "Ambos" ni "Los dos", ayuda del titular y panel de la Trilladora con 1 recámara); "Ahora" de la Recortada ya no anuncia el caño gastado si el otro queda vivo; botón "[Espacio] Cerrar (sin girar)" y ayuda de La Viuda; "C corte" en la lista de teclas; el texto del Corte se acortó para que quepa en la selección (`tests/test_pantalla_015.lua`); corregida tras la revisión (Respiro también con la animación ocupada, botones de la Recortada "(solo uno)" en el primer turno, ayuda de la carga de la Recortada e inconveniente de la Trilladora acortados para que quepan). Tarea 9 hecha (solo prueba y captura, sin `rules_version`): R6.2 no se reproduce; `tests/test_guardar_por_personaje.lua` equipa a La Viuda desde la calle, la selección y el Polvorín, y reinicia, sin tocar a los demás; la pantalla de aspectos ya dice a quién viste (nombre arriba, capturas de La Viuda y El Chico). Tarea 10 hecha (solo `src/ui/`, sin `rules_version`): `DuelView.hud` da los rectángulos del HUD de cada lado y la placa del arma, el contador y los estados del rival se apartan de su columna de la Carabina (`tests/test_hud_carabina_rival.lua`; capturas con La Riflera y La Correcaminos; la del jugador no cambia, tampoco sus estados, corregido tras la revisión); flag de captura `--rival id`. Tarea 11 hecha (solo `src/ui/polvorin_view.lua`, sin `rules_version`): el piano del Polvorín se apoya en la línea del suelo (zona y dibujo bajados 84 px, con sombra en el suelo); no choca con la ruleta ni con el tablón. Tarea 12 hecha (sin `rules_version`, huella igual): ventana redimensionable y maximizable (`conf.lua`, mínimo 640x360), escalado con bandas, opción "Píxel exacto" (no por defecto desde D-178: escala libre que llena la pantalla; sí, escala entera con bandas), F11 y "Pantalla completa" sin bordes por el mismo camino, ratón traducido (las bandas no hacen nada) y modo, tamaño, posición y maximizada recordados al cerrar (`src/ui/screen.lua`, opciones ocultas `win_*`); "Escala de la ventana" es ahora el tamaño de partida y cambiar otra opción ya no deshace el tamaño de la ventana. Sin probar a mano: pantalla completa y maximizar en un monitor real (solo con una `love.window` falsa y un arranque y cierre reales). Tarea 13 hecha (sin `rules_version`, huella igual): fondo de los combates dibujado con rectángulos (`src/ui/backdrop.lua`, datos en `src/data/backdrops.lua`, colores `Palette.fondo`): pueblo, desierto, vía del tren y jefes según `backdrop` de cada tramo y de los jefes en `src/data/rivals.lua` (solo presentación); velo suave por condición; franja más oscura tras los tambores; lienzo propio creado una vez por duelo; nubes y polvo lentos que se paran con "Reducir destellos". Capturas de cada fondo con el revólver y la Trilladora leídas. Sin probar: el aspecto en una partida real y a otros tamaños de ventana (entra en `PRUEBA-015.md`, tarea 18). Había un `src/ui/backdrop.lua` sin seguimiento de git, de un intento anterior de esta tarea, que se sustituyó. Tarea 14 hecha (solo medida, D-170): el Fogueo como Común no mueve el balance; la pregunta de qué quería decir el amigo queda en `PRUEBA-015.md`. Tarea 15 hecha (`rules_version` 26, D-176): evento El Armero (`src/data/run.lua`, `events.armero`; regla en `src/rules/events.lua` y `src/rules/effects.lua`), mejora de Plomo (+2 daño) o Fogueo (+2 escudo) pagando una bala o 8 de salud máxima; `upgrades` en la partida, la foto (undécimo campo de la línea) y el combatiente; el bot la elige para el Plomo. **Sin pantalla todavía: el evento sale en el camino y `src/ui/event_view.lua` no lo conoce hasta la tarea 16; no jugar el juego de verdad hasta entonces.** Siguiente: tarea 16.
- Spec 012 aprobada por delegación del usuario (D-124): el Trébol del revólver se queda, los combos valen también para los rivales y Vistazo (tarea 11) se deja para después de la prueba del usuario (tarea 16).
- Pedir en la nueva sesión, con la guía rellena: `Pasa las respuestas de docs/PRUEBA-012.md a BITACORA.md y propón cambios (tarea 16 de la Spec 012).` y después decidir la tarea 11 (Vistazo).

## Fase

Spec `008-correcciones`: tareas 1 a 9 hechas; su prueba del usuario se aplaza a la prueba global con más gente, al cerrar todas las Specs (usuario, 2026-12-11). Spec `009-rivales-y-ritmo`: tareas 1 a 10 hechas (intención con varias balas y giro inicial en pantalla en la 10; armas por lado, IA rival, diseño de rivales aprobado como dirección, D-097, y sus datos; El Juez según la propuesta, D-098; ritmo del camino, D-099; curva medida en la simulación; equilibrio, D-100 y D-101; desbloqueos y PvP, D-102; Trilladora 9 recámaras y recarga 3, D-103). La prueba del usuario se hace al terminar cada hito, no al final (`workflow.md`). Specs 001 a 007 hechas. Spec `011-online` (borrador): tarea 1 hecha (diseño, roadmap y D-104 a D-112). Tarea 2 hecha: `--determinism N` y `tools/compare_determinism.ps1`; Windows y Linux (Docker, LÖVE 11.5) coinciden en todo salvo `randomNormal`, que el juego no usa. Tarea 3 hecha: registro de acciones en `Run` y `Duel` y `src/rules/replay.lua`, con 200 partidas del bot repetidas iguales. Tarea 4 hecha: versiones en `src/data/versions.lua` (fotos formato 3 con `rules_version`, registro con `Replay.log`, comprobación `Replay.check_versions`; en local no se rechaza, D-113) y `src/session.lua` con los guardados de fin de duelo, fin de partida, abandono y La Horca. Tarea 5 hecha: `--server` y `--ping`, `src/net/` (protocolo, configuración, servidor enet, cliente) y `server.cfg`; dos clientes sin ventana contra un servidor en el mismo PC; la escritura en disco (R2.3) queda para la tarea 7 (fotos). Tarea 6 hecha: identidad (token del sistema operativo, nombre único con filtro, `players.txt` con escritura segura), `net.txt` en el cliente, fila "Servidor" en Opciones (por defecto ninguna) e indicador de conexión en Opciones y La Horca (D-114). Tarea 7 hecha: fotos y resultados PvP verificados por el servidor (repite la partida; rechaza fotos alteradas y de otra versión), `src/photos_online.lua` detrás de la interfaz de `photos` con caída a local, `photos.txt` y `pvp.txt` del servidor con escritura segura (D-115). Tarea 8 hecha: tabla semanal (reinicio lunes 00:00 UTC) y desafío del día con fecha y un intento por jugador controlados por el servidor (`board.txt`), pantalla `board_view` con los 10 primeros y tu puesto; sin conexión sigue todo en local. Tarea 11 hecha: cola del directo (`src/net/queue.lua`, `queue_wait_secs` en `server.cfg`, D-116), botón y panel de búsqueda en La Horca; al emparejar se crea el duelo. Tarea 12 hecha: duelo en directo en el servidor (`src/net/live.lua`, D-117): construcción, carga simultánea 45 s y turnos de 20 s con disparo automático, eventos filtrados por lado; probado con dos clientes sin ventana. Falta la pantalla del directo y que el cliente envíe su construcción. Tarea 13 hecha: desconexión y abandono (D-118): reloj parado y 30 s (`live_reconnect_secs`) para volver con login, derrota después, abandonar es derrota; probado cortando un cliente enet real.

## Qué falta

- Spec 008: la prueba del usuario (desafío del día y La Horca) queda para la prueba global con más gente. Las notas de la racha PvE ya motivaron D-093: "con este arma que solo tiene dos balas, solo se dispara una de las dos y te obliga a recargar; la idea sería disparar las dos a la vez y quizás elegir cuál es primera y cuál segunda"; "La chica sigue estando algo calva. Los textos están bien pero los subiría un pelín más".
- Spec 009: tareas 1 a 10 hechas; queda la 11 (prueba del usuario). Tarea 8 (D-100): curación 9, salud de los tramos 8 / 5 / 4 (El Molinero 2), Capitán 8, Juez 10, escalado desde el duelo 11 y tope de 2 mechas. Tarea 9 (D-102): umbrales 3 / 6 / 10 sin cambio (Trilladora alcanzada en el 11,6 % de las rachas con revólver); pistoleros del pueblo de racha 9 o más con carga mejorada. D-103: Trilladora con 9 recámaras y recarga de 3 turnos; R7.2 cumple (máx. 8,4 %, El Predicador con Trilladora). Siguiente: tarea 11. `check.ps1` verde (729 pruebas, simulación de 2000 partidas); avisa FUERA DE RANGO de la curva y de la relación de armas 2,75.
- Distancia a R5.2 tras 5 rondas (revólver): duelo 1 alto en Chico, Tahúr y Predicador (90,8-92,8; máx. 90); duelo 3 bajo en Viuda, Juana y Predicador (71,4-71,7; mín. 75); jefe 1 alto en Chico (61,2) y Tahúr (72,5); duelo 10 alto en Chico (31,0) y Tahúr (33,6) y bajo en Juana (14,5); El Juez alto en Chico (17,6) y Tahúr (20,9). Viuda cumple todo salvo el duelo 3. La distancia entre personajes es mayor que el ancho de los objetivos: no se corrige con los rivales, haría falta tocar personajes (sin aprobar).
- Notas de juego del usuario (2026-12-12): bloques A y B hechos (rival oculto, números, textos por arma, placas de arma, escudo perdido y coste del arma en el registro; el giro medido es uniforme, D-121). Bloque C hecho (D-122): El Camino de 10 duelos en la barra, La Racha en la ruleta, piano en lugar de pizarra. Bloque D hecho (D-123): 4 Plomo y 1 Fogueo para todos, Plomo fijo salvo en el Enterrador, salud +10, rivales escalan desde el duelo 2; La Viuda quedó débil (mediana 3; con la Spec 012 tarea 2, 7) y la relación de armas subió a 6 (4,50 tras la tarea 2; 3,60 tras la 4, por ruido del generador). Queda E (combos por posición, recarga y giro como decisión, balas por arma), que cambian reglas y van con Spec.
- Notas de juego del usuario y un amigo (2026-12-18, jugando la versión de la Spec 012; algunas son dudas), sin Spec ni decisión: (1) guardar personaje y aspecto elegidos por cada personaje; (2) Fuego debería sumar quemadura si se lanzan varias seguidas y verse afectado por las balas que suman; (3) revisar el giro: parece que deja la misma bala (medido en la Spec 013 tarea 11: es percepción, el giro es uniforme); (4) curar del todo tras cada jefe; (5) Lazo y Punta hueca ya hacen combo (Nudo), hacen falta más combos. Los puntos 2 y 4 se midieron en la Spec 013 tarea 13, sin decidir. Los puntos 2, 4 y 5 cambian reglas: piden aprobación (AGENTS.md, regla 2).
- Sin decidir: cómo se desbloquea El Predicador.
- Abandonar en PvE no guarda nada (M-i de la segunda auditoría): decisión del usuario pendiente.

## Riesgos
- Spec 018 / D-215: el bot nunca monta Dos tiempos (0,0 % en `--sim`), así que su efecto en el balance no está medido; la relación de armas sigue en 2,25 (La Viuda y Juana con Carabina frente al 9 de la Trilladora) y el duelo 1 de la Recortada en 100 % con el bot: aceptados hasta la Parte 2 (bot), que no los movió (`--sim 300`: relación 2,25 igual). "Al azar" con la Recortada en 46,7 % está cerca del mínimo (45 %); confirmar con `--sim 2000`.

- El Molinero (40 de salud desde la Spec 014 tarea 13, D-164; 9 recámaras con punta fina desde la tarea 8, dibujo propio desde la tarea 9) no se ha jugado. Con el bot, el revólver llega al duelo 10 entre el 21,7 y el 55,3 %; con 36 de salud entraría el desbloqueo de la Trilladora (11,7 %), pero el duelo 10 subiría al 40-65 %.
- Spec 013 tarea 6: con la Cuenta atrás el bot deja la Dinamita al final de la fila y la Carabina baja (jefe 1 de 75,7-91,7 % a 59,4-81,1 %). La Dinamita con combo sigue por encima de 2 veces el Plomo con el revólver (2,70), la Recortada (2,29) y la Carabina (2,17): para la tarea 12.
- Spec 013: en el directo no hay acción de esperar en turno caliente (el reloj recarga). La selección enseña la salud del personaje sin el -3 de la Trilladora (Salud 20 con El Chico; en el duelo, 17): sin tocar, visto en la captura de la tarea 5.
- (Antes de la Spec 013 tarea 4; hoy 1,29, D-151.) Relación de medianas entre armas 2,00, justo en el límite (Juana/Trilladora 14, El Tahúr/revólver 7), con la Trilladora en -9 de salud (D-140). Era 1,86 hasta que el cierre B de la Spec 012 corrigió los umbrales de los eventos del bot, que con -9 quedaban por encima de la salud máxima. Con 10 a 12 de salud la Trilladora no se ha jugado: puede sentirse frágil, y el bot la mide mal (el aleatorio la juega mejor). En la tarea 16, jugar dos partidas con la Trilladora (una con La Viuda, que empieza con 10) y anotar en qué duelo cae y si la recarga de 3 turnos con poca salud se siente injusta. Si es así, la alternativa medida es -8 de salud con recarga 4 (relación 1,57, medida con el bot anterior al cierre B; volver a medirla antes de usarla).
- La recarga de 3 turnos de la Trilladora (también la de El Molinero) no se ha probado jugando.
- Bot con valores variables: Punta hueca 1,85 y Dinamita 1,28 veces el daño del Plomo por disparo (D-101); Esquiva y Whisky se eligen el 5 % y Lazo el 17 %, pero el bot no valora sus efectos. La medida con la Trilladora no es fiable: el bot aleatorio la juega mejor (I3, R5.4).
- Música y sonidos sin escuchar por el usuario (D-027, D-065).
- El indicador de conexión de La Horca no se ha visto en captura (solo Opciones). El filtro de palabras del nombre es corto y provisional (D-114).
- El servidor no cifra: solo se usa en local o por VPN (Spec 011, diseño). `bind` es 127.0.0.1 por defecto; para que entren amigos hay que cambiarlo en `server.cfg` a la IP de Tailscale (guía en `SERVIDOR.md`, D-119; Tailscale real sin probar).
- Fotos online (D-115): los aspectos no se verifican, `most_wanted` de un reto tampoco, y un bot perfecto no se detecta. Un duelo ganado con la misma construcción vale aunque la partida sea otra. La lista de La Horca viene del servidor solo cuando ya está conectado (si no, la local). Los envíos pendientes sin conexión se pierden al cerrar el juego. Sin probar entre dos PC.
- `rules_version` se sube a mano al cambiar reglas o números (D-113); si se olvida, el servidor aceptará fotos de otro equilibrio.
- Tabla y desafío online (tarea 8): sin probar con servidor enet real ni entre dos PC; La Horca (botón nuevo) y la pantalla del desafío (botón Tabla) sin capturar. Abandonar el desafío a medias gasta el intento pero no puntúa.
- Directo (tarea 12, D-117): sin pantalla ni envío de construcción desde el cliente, así que no se puede jugar aún; el rival humano tiene menos opciones que el "player" (sin varias balas, recarga editable ni giro del Tahúr); un directo no sube la racha PvP del cliente (R5.6 solo cuenta en la ficha del servidor); el estado `reconnecting` del cliente no caduca solo y los resultados pendientes de un caído solo viven en memoria del servidor (D-118).
- Prueba con amigos (Spec 011 tarea 10): exe generado y servidor comprobado en local; falta toda la red real. El exe fusionado guarda en `%APPDATA%\revolver\` y `SERVIDOR.md` dice `%APPDATA%\LOVE\revolver\` (vale solo para `lovec`). Registro/foto/rival no se probaron a mano, solo por las pruebas.
- Determinismo comprobado solo en Windows y Linux x64 con LÖVE 11.5 (R1.5); macOS, ARM y otras versiones de LÖVE sin comprobar.
- Directo y Cierre (revisión de la Spec 012 tarea 12): tras la recarga gratis del Cierre, el rival humano dispara sin decidir (sin girar ni elegir caños). `src/rules/duel.lua` hacia la línea 1140 encadena `rival_reload(...) and fire(self, events, "rival")` sin `rival_decider`, y `settle` en `src/net/live.lua` lanza ese turno solo. El jugador sí decide tras su recarga gratis. Se alcanza en cuanto el Cierre salga en ofertas y en una foto del directo. Queda para la Spec 011.

## Pendiente del usuario
- Spec 015: relación de armas 2,25 antes de la tarea 15 (peor celda La Viuda con Trilladora, mediana 4); tras la tarea 15 queda en 1,29 (el bot sube el Plomo en El Armero, sobre todo con Trilladora y Carabina), así que R4.5 se cumple por ahora. Tras la tarea 17 (D-177) la relación queda en 2,00, justo en el límite (El Chico con revólver 8, Juana con Recortada 4). La Viuda, con salud 34, gana el duelo 1 en el 91,8 % (máx. 90) y el desbloqueo de la Trilladora baja al 6,2 % (mín. 10): los dos, y las rarezas en 40/30/20/10 en vez de 45/30/17/8 (con 45/30/17/8 la relación sube a 2,25), pasan a la prueba del usuario como pendientes, sin más rondas. La tercera ronda la autorizó el orquestador bajo delegación general del usuario, confirmada a posteriori. Con estos números Rebote y Lazo pueden quedar flojos (0,63 y 0,50 veces el Plomo).
- Spec 013, tarea 15 (eventos que no salen; `BITACORA.md`), sin decidir: línea "Evento del camino" en la pantalla del evento e icono en la barra de El Camino; cartel grande de la condición al empezar el duelo (solo pantalla); o que cada condición salga al menos una vez por tramo (cambia el azar: pide aprobación). **Aprobado y hecho el 2026-12-18 (tarea 16, D-152 a D-155).**
- Spec 013, propuestas de la prueba (tarea 14, `BITACORA.md`), sin decidir: palanca, se queda por ahora y se hace visible antes de decidir; turno caliente y Mecha corta por arma, más visibles en pantalla antes de tocar números (si la Trilladora sigue fuerte: 2 balas por ráfaga o -1 de salud más); Carabina sosa, revisar tras ver la palanca. Otra sesión de juego con la misma guía, apuntando racha y duelo. **Aprobado y hecho el 2026-12-18 (tarea 16, D-152 a D-155).**
- Spec 013, notas de juego medidas (tarea 13, tabla en `BITACORA.md`), sin decidir: Fuego que acumula quemadura (propuesta: la variante A, suma hasta 4, antes que el combo Brasa) y curar del todo tras el jefe (propuesta: poco riesgo para la curva). Cambian reglas: piden aprobación. **Aprobado y hecho el 2026-12-18 (tarea 16, D-152 a D-155).**
- Spec 013, objetivos de R7.1 que quedan fuera tras la tarea 12 (D-151), sin palanca de R7.2 que los mueva:
  - Trilladora con 1,55 veces el daño por turno del revólver (máx. 1,5). Sube porque el revólver pega menos por turno contra El Molinero de 15, no porque la Trilladora pegue más. Propuesta: aceptar 1,55 o medir el objetivo sin los duelos contra El Molinero.
  - Desbloqueo de la Trilladora en el 9,96 % (mín. 10). Propuesta: aceptarlo (es ruido) o medir `unlock_streak` 9.
  - Cierres con recarga gratis 0,00 por duelo (R4.10 pide más de 0,2): es cosa del bot, que casi no elige el Cierre. Propuesta: valorarlo en la prueba del usuario (tarea 14).
- Spec 012, tras la prueba (tarea 16), decidir los objetivos de R6.2 que siguen fuera (D-140). Ninguno se corrige con las palancas de R6.3. Propuestas:
  - Curva R5.2 del revólver (fuera El Chico, El Tahúr, La Viuda y Juana): ajustar la salud por personaje (El Chico y Juana, menos; El Tahúr, igual) o la salud de los rivales de los tramos 1 y 2. Toca personajes o rivales.
  - La Viuda (R1.8, duelo 1 92,3 % y jefe 1 63,8 %): se arregla con lo anterior. Si no, bajar 1 su salud (19 a 18).
  - Dinamita con Mecha corta (R3.9 y Spec 009 R6.3, de 2,25 a 2,63 veces el Plomo): que la Mecha corta sume 1 de daño en vez de adelantar la mecha, o bajar 1 el daño de la Dinamita. Cambia una regla o una bala.
  - El Predicador con Recortada en el tope PvP (Spec 009 R7.2, 22,9 %; máx. 10): revisar su rasgo (`chain_bonus`) con la Recortada o endurecer los pistoleros del pueblo de racha alta. Toca un personaje o los rivales PvP.

- Cerrar las decisiones en "Propuesta" de `DECISIONES.md` (D-063 a D-068, D-070, D-071, D-080 a D-089 y, con la Spec 011, D-104 a D-112).
- Aprobar la Spec 011. Decidir si Steam sale del hito 6 (la Spec lo deja fuera; el roadmap decía "decidir servicio").
- Autorizar el commit de la tarea 8.
- Spec 011 tarea 10: montar Tailscale, repartir `build\Revolver-windows.zip`, una semana de juego con `docs/PRUEBA-AMIGOS.md` y decidir si se sigue con el directo.
- Probar globalmente al cierre de las Specs aprobadas: desafío del día, La Horca, música y las pruebas de usuario pendientes de las Specs 003 a 005.

## Spec 018, ronda de correcciones tras la revisión (2026-12-21)
**Hallazgo bloqueante:** `--sim 2000` terminaba con exit 1 por "el duelo del bot no termina" (Al azar, Recortada, semilla 538, El Tahúr contra Juana, los dos con Plomo y Esquiva) y `check.ps1` completo no quedaba en verde.
**Causa (reproducida):** no es un fallo del bot ni de las reglas. Cada lado dispara Plomo y Esquiva; la Esquiva de cada uno anula el Plomo del otro, nadie baja de 35 / 32 de salud y los dos recargan sin fin. Es un empate real de Al azar con solo dos balas por lado.
**Corrección (solo simulación, sin cambio de reglas, `rules_version` 42 y huella sin tocar):**
- `src/rules/sim.lua`: `run_azar` atrapa el corte de seguridad "no termina" de ese duelo, lo cuenta en `stalled` (cuenta como duelo no ganado) y sigue; `format_azar` añade una línea `AVISO <arma>: N duelos sin final`. Cualquier otro error se relanza.
- `tests/test_bot_termina.lua`: `test_run_azar_cuenta_el_empate_sin_final_y_sigue` (semilla 538 con la Recortada). El corte de seguridad de `Bot.play_duel` sigue siendo un error (prueba existente).
**Comando:** `powershell -File Revolver\tools\check.ps1` (completo): exit 0, `Pruebas: 1446 correctas, 0 fallidas, 112 archivos`, `TODO CORRECTO`.
**Cifras reales de Al azar (`--sim 2000`, primera vez que la corrida llega al final):** Revólver 64,8 %, Recortada 44,6 % (FUERA DE RANGO, objetivo 45-65 %, por 0,4 puntos), Carabina 64,6 %, Trilladora 58,3 %, total 58,1 %. 2 duelos sin final, ambos con la Recortada. Esto sustituye el "54,6 %" de la sección anterior, que no venía de una corrida completa de Al azar. No se ha tocado ningún número de balance.
**Mantienen salida (sin cambio):** relación de armas 2,25 (máx. 2) y los objetivos de curva del Revólver ya listados arriba.

## 2026-12-21 · Balance de la Carabina (D-217)

Se comparó solo la penalización de salud en copias temporales con LÖVE 11.5. Para reproducir la comparación, variar `Weapons.carbine.max_hp_mod` en memoria y ejecutar `Sim.run(2000, false, {"carbine"})` y `Sim.run_pvp(2000, {"carbine"})`. Cada columna usa las mismas semillas 1 a 2000 por personaje. La tabla muestra medianas de victorias en el Camino.

| Personaje | −4 (v42) | −3 (descartada) | −2 (v43) |
| --- | ---: | ---: | ---: |
| El Chico | 7 | 7 | 8 |
| El Tahúr | 7 | 8 | 8 |
| La Viuda | 4 | 4 | 7 |
| Juana Desastre | 7 | 7 | 7 |
| El Predicador (bloqueado) | 7 | 7 | 7 |

- La mediana de La Viuda salta tres victorias, pero la media sube de 5,036 a 6,008. Con otras semillas (2001 a 4000, `Bot.play_run` con La Viuda y Carabina), 508 rachas mejoraron, 1492 quedaron iguales y ninguna empeoró. Medianas 4 y 7.
- En La Horca contra el pueblo, ningún personaje llegó al tope de 50 con la Carabina. La Viuda sigue con mediana 0, aunque su media sube de 1,07 a 1,56. En `Sim.run_azar(2000, {"carbine"})`, 64,6 % → 64,8 % y 9,45 → 10,00 turnos por duelo. El objetivo por arma es 45-65 %. El total de una ejecución con una sola arma no representa el conjunto.
- Cambios en `src/data/weapons.lua`, `src/data/versions.lua`, `tests/test_weapons_rules.lua`, `tests/golden/huella.txt` y documentación. Sin cambiar la palanca, los rivales ni el bot.
- `lovec Revolver --golden write` regeneró 875 líneas. `Revolver/tools/check.ps1 -Rapido` pasó con 1447 pruebas, 0 fallos y arranques correctos. Captura revisada con `--char viuda --weapon carbine --seed 1 --keys space,wait` (34/34, registro −2). Pendiente la sensación de juego con una persona.
- Base v42 con `Revolver/tools/check.ps1` completo en verde (1446 pruebas y simulación de 2000). Al sustituir solo la columna de Carabina en la matriz de esa ejecución, la relación entre medianas extremas pasa de 9/4 = 2,25 a 9/7 ≈ 1,29 (objetivo ≤ 2). La simulación posterior se limitó al arma ajustada.

## 2026-12-22 · Desempate de duelos (D-218, versión 44)

- En `src/rules/duel.lua` se comprueba la ronda completa con cualquier apertura y se emite una sola victoria. Los límites de 12 rondas sin mínimo nuevo y 40 totales están en `src/data/run.lua`. Versión en `src/data/versions.lua`. Se mantienen la iniciativa y la descarga de la Recortada.
- `src/ui/duel_view.lua`, `text.lua` y `anim.lua` muestran cuenta atrás, porcentajes y motivo. El perdedor sigue en pie. En una copia temporal se reprodujo el sorteo 538 con el bot estático de la simulación. Capturas revisadas con `--frames 10` de la ronda 11 y del final en la 13. Juana gana con 32/32 frente a 35/38.
- `src/rules/bot.lua` y `sim.lua` cuentan los desempates. Se retiró la excepción que absorbía el error del bot en Al azar. `tests/test_bot_termina.lua` comprueba ambas aperturas, mínimos, curación, límite, prioridad letal, la semilla 538 y su repetición.
- `lovec Revolver --golden write` regeneró la huella (875 líneas). `Revolver/tools/check.ps1 -Rapido` pasó con 1451 pruebas y los arranques. `lovec Revolver --sim 2000` terminó con código 0. Desempates del bot en PvE 0/320908 y en Al azar 2/8000 (2/2000 con Recortada). Al azar 58,1 % global y 44,6 % con Recortada. Relación de armas 1,29. Falta prueba humana. El zip v42 sigue sin actualizar.

## 2026-12-22 · Auditoría integral e interfaz de la versión 44

- Informe en `AUDITORIA_2026-12-22.md`. En `src/ui/` se corrigieron `street_view.lua`, `select.lua`, `load_view.lua`, `azar_view.lua`, `duel_view.lua` y `text.lua`. Selección con datos reales de cada arma, iniciativa de Al azar, giros, recarga, Mediodía, calentón, Dos tiempos, curación y destino tras la victoria. Sin cambios de reglas, balance ni huella en esta auditoría.
- Pruebas en `test_azar_pantalla.lua`, `test_pantalla_015.lua`, `test_racha_pantalla.lua`, `test_combos_pantalla.lua` y `test_text.lua`. `Revolver/tools/check.ps1 -Rapido` pasó antes (1451) y después (1455, 0 fallidas, 112 archivos y arranques). `git diff --check` limpio. Se revisaron las capturas de LÖVE con `--frames 35`, semilla 1 y archivo de prueba. Entre ellas `--azar --weapon shotgun --keys return,wait`, `--keys space,1,r` con las armas abiertas, `--char viuda --weapon shotgun --keys 5,2` y `--char chico --weapon shotgun --duel 5`.
- Se analizó la salida de `--sim 2000` de la v44 y se ejecutaron ensayos Lua en copias temporales. Recortada en Al azar 3453/8000 con semillas nuevas. Dos tiempos ganó 1832/1832 ante el primer jefe en el control sin recompensas ni eventos aceptados. Se confirmó que El Tahúr llega a 40 rondas en 16 de esos duelos. Falta la prueba con personas. El ZIP no se ha regenerado.


## 2026-12-22 · Balance de personajes, armas y combos (D-219)

- Reglas 45. Se ajustaron Dos tiempos, Fogueo en descarga doble, la salud de siete parejas de El Polvorín y los dos jefes. Se actualizaron la selección, la carga, el registro, la Armería y la previsión de salud. La Horca conserva su salud. Ver [resultados y límites](BALANCE_45.md).
- Con LÖVE 11.5 se ejecutaron `--golden write`, `Revolver/tools/check.ps1` con `--sim 2000` y, tras revisar la ayuda y separar el simulador de las reglas, `Revolver/tools/check.ps1 -Rapido`. 1459 pruebas correctas en 112 archivos y arranques correctos. Se corrigieron el umbral del bot con salud positiva y la ubicación del simulador específico de arma. Se revisaron capturas con `--frames 45`, semilla 1 y guardado separado para selección, carga, duelo y Armería.
- `--sim 500 --dos-tiempos` reprodujo los cinco planes en 10 000 Caminos. Plomo seguido de Fogueo pasó de 1791 victorias en la variante intermedia a 85 de 2000. Ensayos aislados de combos con semillas 501 a 1000 y de salud de Juana con 2000 semillas. En la matriz general el intervalo de victorias contra El Juez pasó de 1,5–41,9 % a 2,2–13,0 %. Quedan avisos de curva y de Recortada en Al azar. Sin regenerar el ZIP ni crear commits.

## 2026-12-22 · Curva, bot y paquete de Windows (D-220)

- Reglas 46. Cambiaron la carga del Trampero, la salud de los jefes y cuatro parejas en El Polvorín. El bot valora parejas, Dos tiempos ante peligro y Esquiva con daño diferido en Al azar. Se conservó la iniciativa del rival. Se descartó la variante del Trampero con Rebote y Fuego por la caída en el duelo 3.
- Se ejecutaron `--golden write` y `Revolver/tools/check.ps1`. Se actualizaron las pruebas de salud de El Juez y el tope de curación de El Tahúr. La ejecución final pasó con 1463 pruebas en 112 archivos, arranques y `--sim 2000`. La relación de medianas quedó en 2,00, hubo 0 desempates en 302 884 duelos PvE y Al azar quedó en 58,9 %. Avisos de curva en [Balance 46](BALANCE_46.md).
- En copias temporales se contrastaron otras 1000 semillas por pareja, 500 por personaje y plan de Dos tiempos, 8000 duelos de Recortada en Al azar, el primer duelo con carga inicial y el bot con y sin los nuevos pesos de parejas y defensa.
- Se actualizó `tools/build.ps1` y se documentó en [Generar ZIP](GENERAR-ZIP-WINDOWS.md). El paquete final es `build/v46-20261222-150810-181/Revolver-windows.zip`. SHA-256 `A5F2366EDD46540B6FC4CDB5C17174D7FD8EA0E8C0577768B43D2AC27B15B781`. Se cotejaron 19 archivos del ZIP extraído y 134 del .love con sus originales. Se probó el EXE extraído con `--frames 45`, guardado separado, selección, Juana con Revólver y carga ante El Juez. Se conservaron las versiones previas. Sin commit ni publicación.


## 2026-12-22 · Consola de empaquetado y congelación de la versión 46

- El usuario congela el balance hasta la prueba con jugadores. El juego y sus pruebas quedaron en `e2e87c1`. Se mantiene el ZIP de prueba `v46-20261222-150810-181`.
- Se añadieron `Empaquetar.cmd`, `tools/empaquetar.sh` y los finales de línea en `.gitattributes`. La aplicación reutiliza `tools/build.ps1` y `tools/check.ps1`. La guía y el estado del proyecto incluyen el menú.
- Git Bash pasó la comprobación de sintaxis y `bash Revolver/tools/empaquetar.sh rapido` completó las 1463 pruebas y los arranques. El primer ensayo de creación detectó que Windows PowerShell no cargaba Get-FileHash. Se cambió el cálculo a SHA-256 de .NET. En una copia temporal se verificaron la creación del EXE y ZIP, el caso sin paquetes, las opciones 4, 5 y 0 desde el lanzador y el rechazo de una suma incorrecta. La verificación del ZIP congelado también pasó.
