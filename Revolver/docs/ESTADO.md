# Estado

Última actualización: 2026-12-08.

## Fase

Hito 1, Spec `001-primer-duelo` aprobada. Tareas 1 a 11 hechas y revisadas, con una corrección de equilibrio y pantalla (ver "Revisión y corrección"). Siguiente: tarea 12, el usuario juega.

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

## Pendiente del usuario

- Tarea 12: jugar dos partidas (una con cada personaje) y contar qué no se entendió, qué gustó y si apetece otra.
- Confirmar D-009 a D-011, D-013, D-014 y D-015.

## Riesgos

- El Tahúr gana la mitad que El Chico en la simulación. Puede ser el bot (elige el giro con una regla simple) o el personaje. Decidir tras jugarlo.
- Los agentes nuevos no se han invocado todavía.
- Sonido sintetizado sin escuchar por una persona.
- `duel_view.lua` (unas 590 líneas) duplica colores y fuentes de `style.lua`.

