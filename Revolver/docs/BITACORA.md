# Bitácora

Registro de trabajo de Revolver, tarea a tarea, desde la Spec 001 hasta la Spec 008, tarea 8. Movido íntegro desde `ESTADO.md` el 2026-12-10 (Spec 008, tarea 7). Solo se han restaurado los caracteres de control que habían sustituido a una letra (`reset`, `reward.lua`, `final.lua`, `tests/test_salir.lua`, `tests/test_numeros.lua`, `victoria.wav`, `tests/test_music.lua`, `test_music.lua` y `tools/check.ps1`). Las entradas nuevas se añaden al final.

Última actualización: 2026-12-08.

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
