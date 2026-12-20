# Diseño: 015 Pulido de partidas y pantalla

Estado: aprobado por el usuario el 2026-12-19 (D-165 a D-172). En cada tabla de opciones, la elegida va marcada **(elegida)**; las demás quedan como registro de lo descartado. Cómo se construyen los requisitos sin romper la separación entre reglas y presentación ni el determinismo. Los nombres de archivos y funciones existentes salen de la Spec 014 y de `BITACORA.md` (2026-12-19); los nombres nuevos son propuesta y la tarea que los implementa puede cambiarlos si lo justifica en `BITACORA.md`. Los números están en la escala ×2 de hoy (D-157).

## Principios

- **Reproducir antes de arreglar.** Cada fallo empieza con una prueba que falla con el código de hoy. La tarea copia en `BITACORA.md` la salida de esa prueba antes y después.
- Las reglas leen campos de `src/data/`, nunca el id de un arma, una bala ni un personaje (D-058, D-160). Los rasgos nuevos son `kind` del catálogo de `src/rules/traits.lua`; los efectos nuevos, entradas del catálogo de `src/rules/effects.lua` (catálogo cerrado, D-160).
- La pantalla solo anima eventos y lee lo que expone `Duel`; no recalcula reglas.
- **Orden de trabajo:** primero la simulación fiable (R3) y la línea base; después las reglas que arreglan partidas rotas (R1, R2); después personajes (R4, R5); después pantalla (R6 a R10); al final contenido y balance (R12, R13, R11, R14), porque toda regla anterior mueve el balance.

## Simulación que termina (R3)

- `Bot.load` (bot de valores variables y bot normal): si la carga propuesta no tiene ninguna recámara con un efecto `damage`, `fuse` o `burn`, cambia la bala de menor valor por la de mayor daño de la cartuchera. Si la cartuchera no tiene ninguna, carga lo que haya (caso imposible hoy: el Plomo es fijo, mínimo 4).
- `Sim.run_bullets`: recorre `Bot.VALUE` con las claves ordenadas (`table.sort`), no con `pairs`.
- El corte de seguridad de `bot.lua:280` se mantiene y su mensaje dice personaje, arma, rival, semilla y carga.
- Prueba: `tests/test_bot_termina.lua` con el caso de 6 Whisky y una segunda ejecución de `run_bullets` con 20 partidas que da la misma salida dos veces.

## Lazo sin bloqueo (R1)

### Causa reproducida (Spec 014, tarea 13)

Ciclo con Recortada contra Recortada `steady`: el jugador descarga dos Lazos; el rival dispara un caño enlazado (clic, recámara gastada); le queda 1 bala viva y `steady` recarga antes de gastar la última; el jugador recarga; vuelta a empezar. Dos causas juntas: el Lazo gasta la bala del rival y la IA `steady` con 2 caños solo dispara una bala por recarga. Contra un rival con revólver el rival dispara una de cada dos veces.

### Regla A: Respiro (elegida, D-166)

- Campo nuevo en el combatiente: `lasso_free` (booleano). Lo pone a `true` el clic que causa un Lazo (`lasso` consumido). Mientras sea `true`, el efecto `lasso` no enlaza (la bala hace su daño). Vuelve a `false` cuando ese lado resuelve un disparo que no es clic de Lazo, recarga o empieza un duelo nuevo.
- Evento nuevo `lasso_resist` (lado) cuando un Lazo no sujeta. Registro: "R se suelta: el Lazo no le sujeta". Intención: el Lazo del jugador se marca sin efecto si el rival está suelto.
- La previsión (`Preview`) y la intención usan `lasso_free`; la pantalla no lo recalcula.
- El bot valora el Lazo a 0 (solo su daño) cuando el rival está suelto.
- Garantía que comprueba la prueba: un lado nunca pierde por Lazo dos disparos seguidos.

### Alternativas descartadas

| Opción | Regla | Pros | Contras |
| --- | --- | --- | --- |
| B | El Lazo hace clic, pero la bala del rival no se gasta | Rompe el ciclo de la Recortada `steady` | Cambia el Lazo en todas las armas; pierde su relación con Plata y Salto de plata (el hueco que dejaba) |
| C | Con la Recortada, el Lazo no enlaza en una descarga doble | Arreglo mínimo, la propuesta del amigo | Solo esa arma; el ciclo puede volver con otra arma de pocos caños o un rival nuevo |

### IA `steady` con 2 caños (R1.4, Hipótesis)

Se mide en la misma tarea el daño por turno del rival `steady` con Recortada frente al revólver. Si es menos de la mitad, cambio propuesto: con `capacity <= 2`, `steady` dispara su última bala viva en lugar de recargar. Se presenta en la parada de la tarea; no se aplica sin aprobación.

## Primer turno (R2, opción D elegida, D-167)

Sigue empezando el jugador. Construcción de D:
- `Duel` lleva `first_turn_limit` (1, en `src/data/run.lua` o el dato de duelo que exista): mientras el lado que empieza no haya terminado su primer turno, un disparo resuelve como mucho esa cantidad de recámaras. `player_fire(n)` con `n` mayor se recorta a 1 (la Recortada dispara un solo caño: el elegido, o el izquierdo con F); la ráfaga de la Trilladora resuelve 1 recámara, el puntero avanza 1 y el calentón se aplica igual (Propuesta: se aplica, porque disparó).
- `Duel:first_turn_limited()` lo expone para la carga ("Primer turno: un solo disparo"), el botón de disparo y la ayuda. Evento `first_turn_limit` en el primer disparo recortado y línea de registro.
- Vale para quien empiece; hoy solo el jugador. Sin tirada nueva: la huella cambia solo en los duelos donde el primer disparo era de varias recámaras.

Opciones consideradas:

| Opción | Regla | Pros | Contras |
| --- | --- | --- | --- |
| A. Sorteo | Cada duelo se sortea quién empieza (50 %). Se ve en la carga, antes de cerrar | Arregla la ventaja del primer turno en todas las armas; muy legible; lo pidió el amigo | Más azar que el jugador no controla; un duelo perdido por empezar segundo se siente injusto; la curva baja con todas las armas y habrá que rebalancear (rivales o curación) |
| B. Por arma | Campo `first_turn` en `weapons.lua`: la Recortada (y cualquier arma que lo lleve) cede el primer turno al rival; las demás empiezan | Toca solo el arma del problema; sin azar; da identidad ("la escopeta tarda en encararse") | Parche por arma; si otra arma rompe el primer turno, otro campo; hay que definir qué pasa si los dos lados llevan un arma que cede (propuesta: empieza el rival) |
| C. Alterno | El jugador empieza los duelos impares de la partida y el rival los pares; los jefes, siempre el rival | Sin azar, se planifica; los jefes ganan peso | Regla arbitraria que hay que aprender; no arregla los duelos impares con la Recortada |
| D. Sin primera descarga **(elegida)** | Quien empieza no puede disparar más de una recámara en su primer turno (la Recortada no descarga doble; la Trilladora dispara 1) | Ataca la causa (el golpe doble sin respuesta) sin azar; vale para cualquier arma de varias recámaras | Una regla más para explicar; la Trilladora pierde parte de su primer golpe |

Medida de cualquier opción: `--sim 2000` antes y después (curva, relación de armas, tope PvP de El Predicador con Recortada).

## El Tahúr sin giros (R4, opción A elegida, D-168)

Construcción de A: `trait = { kind = "choose_spin", options = 2, no_spin = { kind = "cut", per_reload = 1 } }` (forma propuesta). `traits.lua` usa `no_spin` cuando el arma no tiene giros (campos `voluntary_spins`, `spin_on_start`, `spin_on_reload`). Acción `player_cut(dir)` con `dir` = 1 o -1 (`{ t = "cut", dir = ... }` en el registro y la repetición), evento `cut`; con `independent_barrels`, `player_cut` invierte el orden de la próxima descarga doble. No en turno caliente, ni con recarga obligatoria, ni en la fase del suceso (como la Palanca, D-149). No es un disparo: no rompe la cadena de El Predicador ni consume el Lazo. Tecla propuesta: C (corte), comprobando que no choca con otra en el duelo.

Opciones consideradas:

Hoy `trait = { kind = "choose_spin", options = 2 }`. La versión nueva añade un segundo `kind` que se activa cuando el arma no tiene giros (lo decide `traits.lua` con los campos del arma, no el id). En el revólver nada cambia.

| Opción | Regla en armas sin giro | Pros | Contras |
| --- | --- | --- | --- |
| A. Corte **(elegida)** | Una vez por recarga, en su turno, mueve el puntero 1 recámara adelante o atrás sin disparar ni gastar la bala. En la Recortada, cambia el orden de los caños en la descarga doble | Mismo espíritu que hoy (elegir dónde cae el puntero); poco texto; vale en las tres | En la Carabina se parece a la Palanca, pero sin perder bala (más fuerte); en la Recortada cambia poco (solo orden: Mecha corta, Postas no) |
| B. Mano de tahúr | Una vez por duelo, intercambia dos balas vivas de su tambor (cualquier recámara) | Decisión grande y visible; refuerza "Combinaciones" (rehacer una pareja) | Botón y pantalla nuevos (elegir dos recámaras); fuerte con la Carabina y la Trilladora; más trabajo |
| C. Dos cargas | Al cerrar cada recarga (y al empezar el duelo), ve dos puntos de partida del puntero (la recámara 1 y otra al azar) y elige uno | Reutiliza la pantalla de elección de hoy (teclas 1 / 2); se lee igual que su rasgo | En la Recortada no hay puntero: no hace nada (habría que darle otra cosa); en la Trilladora y la Carabina, poca diferencia si carga bien |
| D. Ojo de tahúr | Ve 2 recámaras más del rival en la intención | Barato, sin acción nueva | Da información, no cambia una regla de su tambor (incumple el criterio de personaje) |

## La Viuda (R5, opción B elegida, D-169)

Hoy: `trait = { kind = "free_forced_reload", at = 1 }`, umbral 0 con armas no circulares (D-143), sin recarga voluntaria. Con el revólver la recarga gira (`spin_on_reload`).

Construcción de B: `trait = { kind = "free_forced_reload", at = 1, hold = true }`. Con `hold`, su recarga gratis cierra como `player_reload_close(carga, { hold = true })` (D-137) pero sin gastar giro ni pedirlo; el puntero queda en la recámara 1. En armas que no giran no cambia nada. La recarga normal sigue sin existir. El texto del botón de cierre en su recarga gratis dice "[Espacio] Cerrar (sin girar)". Si su curva se pasa (duelo 1 por encima de 90), la palanca es su salud, en la tarea 17.

Opciones consideradas:

| Opción | Regla | Pros | Contras |
| --- | --- | --- | --- |
| A. Opcional con 1 | Con 1 bala viva puede recargar gratis (botón) o seguir disparando; con 0, recarga gratis obligatoria. Sigue sin recarga voluntaria con más balas | Devuelve el control (decide si gasta la última); la propuesta del orquestador | Más fuerte: su duelo 1 ya está en 92,3 % (máx. 90); quizá pida bajar su salud; el bot necesita una regla nueva |
| B. Recarga sin giro **(elegida)** | La recarga gratis cierra sin girar: el puntero queda en la recámara 1 de su carga | Arregla justo la queja ("randomiza"); cambia una regla del tambor; sin botón nuevo | Pierde el giro también cuando le convenía; con El Tahúr no aplica (otro personaje); la Viuda se acerca a la Carabina en el revólver |
| C. A + B | Opcional con 1 y, si recarga gratis, sin girar | Máximo control | La más fuerte; casi seguro pide tocar su salud |
| D. Umbral 0 en todas las armas | Solo recarga gratis sin balas, también con el revólver | Una sola regla para todas las armas | Medido en D-140: con salud 38 cae (duelo 1 72,5 %, mediana 3); con 44 rompe la curva |

## Apariencia por personaje (R6)

- Prueba con un guardado temporal (`tests/run.lua` ya crea uno por caso, D-150): abrir aspectos desde la calle, la selección y el Polvorín; equipar a La Viuda; leer `best.txt` y la foto; reiniciar el estado y comprobar El Chico.
- Si falla, el arreglo va en el camino que escribe `equipped` sin personaje. Si pasa, captura de la pantalla de aspectos con el nombre del personaje a la vista; si no hay nombre, se añade arriba ("Aspecto de La Viuda").

## HUD del rival con Carabina (R7)

- Causa probable: la geometría de la fila (`layout = "row"`) del lado rival se calcula con el ancho de 8 recámaras desde el mismo origen que la cartuchera del rival; la del jugador tiene otro origen. Se confirma en la tarea.
- Prueba de geometría en `tests/` (sin dibujar): rectángulos de la fila, la cartuchera y el HUD del rival, que no se cruzan con La Riflera ni con La Correcaminos; con el jugador igual que hoy.

## Piano (R8)

Solo cambia su posición en la pantalla del Polvorín: la base del piano en la línea del suelo del dibujo. Captura antes y después.

## Ajustes de pantalla (R9)

- `conf.lua`: `t.window.resizable = true`, tamaño mínimo 640x360.
- Un módulo de pantalla (`src/ui/screen.lua`, nombre propuesto) calcula la escala y el desplazamiento del lienzo: con "Píxel exacto", el mayor entero que cabe; si no, la escala libre que cabe; siempre la misma proporción y bandas negras. El lienzo usa `setDefaultFilter("nearest", "nearest")`. `love.resize` lo recalcula.
- Ratón: `screen.to_canvas(x, y)` en el único sitio donde hoy se leen coordenadas de ratón; fuera del lienzo, nada.
- Pantalla completa: `love.window.setFullscreen(on, "desktop")`. F11 alterna en cualquier pantalla (también en el diálogo de Esc). Opción nueva "Píxel exacto" (bool) en `src/data/options.lua`.
- "Escala de la ventana" pasa a ser el tamaño de partida de la ventana en modo ventana; maximizar o arrastrar el borde manda después.
- Guardado: modo, ancho, alto, posición (`love.window.getPosition`) y maximizada en el archivo de opciones de hoy. Al arrancar, si no cabe en el escritorio (`love.window.getDesktopDimensions`), se usa la escala por defecto.
- Comprobación de lo que existe (R9.1): `vsync` con `love.window.setVSync` y `fullscreen`; captura de Opciones y prueba de que se guardan.

## Fondo de los combates (R10)

- `src/ui/backdrop.lua` (nombre propuesto), dibujado con primitivas y la técnica de `sprites.lua` en un lienzo propio que se crea una vez por duelo (no cada fotograma).
- El duelo pasa al fondo un dato de presentación: el tramo del rival y si es jefe. Ese dato lo expone `Run` o el rival de `src/data/rivals.lua` (campo `backdrop`, solo presentación, como `layout`); las reglas no lo leen.
- Fondos propuestos: tramo 1 calle del pueblo, tramo 2 desierto con mesas y cactus, tramo 3 vía del tren al atardecer, jefes con cielo rojo. Colores nuevos en `palette.lua`, apagados, con una franja más oscura detrás de los tambores para que se lean.
- Animación lenta opcional (polvo o nubes, por tween); sin ella con "Reducir destellos".

## Fogueo en las ofertas (R12, opción C elegida, D-170)

Sin cambio de reglas. La tarea 14 mide la opción A en una copia temporal (Fogueo Común en `reward_pool`) y deja la tabla en `BITACORA.md`; `PRUEBA-015.md` pregunta el significado. Si se confirma "que salga en las recompensas", la opción A se aplica en otra tarea con aprobación.

Opciones consideradas:

| Opción | Qué hace | Pros | Contras |
| --- | --- | --- | --- |
| A. Fogueo Común | El Fogueo entra en `reward_pool` con rareza Común | Permite construcciones defensivas (Juana, la variante "escudo" del amigo) | Diluye las ofertas; el bot lo elige poco (0,09 veces el Plomo); puede alimentar la "construcción de escudo" del amigo |
| B. Solo en el vendedor | Plomo y Fogueo se compran en el vendedor, baratos | No toca las recompensas; sirve para reponer | Poco visible; quizá no es lo que pidió el amigo |
| C. Otro significado **(elegida: confirmar antes de cambiar)** | "Deberían salir" quería decir que el Fogueo es flojo y debería servir para algo | Se trata con R13 (mejora) o R11 (número) | Hay que confirmarlo con el amigo |

## Evento de mejora (R13, opción C elegida, D-171; mecánica nueva)

Evento del camino nuevo, "El armero" (nombre propuesto), con la misma frecuencia que los cuatro de hoy. Lo que mejora se guarda en la partida (`run:to_data()`) y en la foto.

Construcción de C:
- Datos: el evento en la lista de eventos de `src/data/` que exista, con `upgrades = { plomo = { damage = 2 }, fogueo = { shield = 2 } }` (o un archivo `src/data/upgrades.lua`) y precios `{ bullet = 1 }` y `{ max_hp = -8 }`. Las balas mejorables se nombran en el dato, no en las reglas (prueba de separación).
- Regla: `Run` guarda `upgrades` (tipo de bala -> suma). El combatiente lo recibe en `make_fighter`; el efecto `damage` suma la mejora a `amount` antes del `damage_mod` del arma; `shield`, a su `amount`. No afecta a combos, Rebote, cadena ni Juana.
- Precio: pagar con bala abre la elección de la bala que sale (como el vendedor; el Plomo no baja de 4); pagar con salud baja la salud máxima y la actual sin pasar de 1.
- Foto y servidor: la foto guarda `upgrades`; `verify.lua` las repite igual. Fotos sin el campo, sin mejora.
- Bot: elige la mejora del Plomo si lleva 4 o más Plomo en su carga, paga con la bala de menos valor; si su salud máxima es la que manda en la curva, no paga con salud. Provisional, se mide.

Opciones consideradas:

| Opción | Qué hace | Pros | Contras |
| --- | --- | --- | --- |
| A. Mejora de tipo | Elige: todos tus Plomo hacen +2 de daño, o todos tus Fogueo dan +2 de escudo, hasta el final de la partida | Una línea de texto; fácil de leer en el tambor (marca en las balas mejoradas) | Muy fuerte con el Plomo (4 por personaje, en cada carga); hay que pagarla (salud o una bala) y medir |
| B. Una bala mejorada | Mejora un Plomo o un Fogueo concreto de tu cartuchera ("templado"); la bala mejorada se ve distinta | Decisión de posición (dónde va la buena); pilar "Combinaciones" | Pide estado por bala en la cartuchera, en el guardado, la foto y la verificación; más trabajo |
| C. Mejora con precio **(elegida)** | Como A, pero cuesta: pierdes 1 bala de la cartuchera o 8 de salud máxima | Elección real, no siempre sí | Un número más que medir |

En cualquier opción, la mejora es un campo de datos (`upgrades` en `src/data/run.lua` o un archivo propio) y el efecto `damage` o `shield` la suma a la base; no suma daño plano a combos (regla del usuario de la Spec 012).

## Balance de balas (R11)

- `--sim` añade una tabla de parejas de vecinas: daño por aparición de la pareja frente a dos Plomos seguidos, por arma. Sin cambiar reglas.
- Lectura de partida: Rebote suma +4 al siguiente disparo con daño, y la Punta hueca sin escudo hace 8: la pareja hace 2 + 12 en dos recámaras (con El Chico, 24 en un disparo, medido). Postas en descarga doble: 3 impactos de 2 cada una, 12 en un turno con la Recortada, que dispara cada turno.
- Candidatas (Hipótesis, en copias temporales): Punta hueca `no_shield` 8 -> 6; Rebote `next_bonus` 4 -> 2 o bonus solo a la base; Postas `volley_hits` 3 -> 2; Fuego quemadura 2 -> 3 por turno; Dinamita mecha 10 -> 12 o 1 turno de espera.
- Dos rondas; la tercera solo con aprobación (como en la Spec 014).

## Rarezas (R14, A + C elegidas, D-172)

Construcción: tras R11, ronda con pesos 45 / 30 / 17 / 8 (y vecinos si hace falta). Garantía de jefe: en `Events.draw` con `guarantee = "rara"` (en `rarities.lua`, junto a `boss_weights`), la última bala de la oferta se sortea solo entre las de rareza Rara o mejor que queden, si en las anteriores no salió ninguna. Misma cantidad de tiradas que hoy. Si no queda ninguna Rara o mejor en el grupo, se sortea normal.

Opciones consideradas:

Hoy 30 / 25 / 25 / 20 (jefe 20 / 20 / 30 / 30). Con 55 / 28 / 14 / 3 la curva cayó porque la Dinamita (Legendaria) dejó de salir (D-164). La curva depende de la Dinamita.

| Opción | Qué hace | Pros | Contras |
| --- | --- | --- | --- |
| A. Escalera y Dinamita igualada **(elegida)** | Primero R11 baja la Dinamita a 2 veces el Plomo o menos; después pesos más separados (por ejemplo 45 / 30 / 17 / 8) | La rareza se nota sin depender de una bala | Depende de que R11 salga; dos medidas |
| B. Rareza por tramo | Pesos que cambian con el tramo: al principio casi solo Común, al final casi plano | Sensación de progreso; las primeras partidas se leen mejor | Más números; la curva del tramo 3 sube |
| C. Suelo en jefes **(elegida)** | Pesos separados (45 / 30 / 17 / 8) y la recompensa de jefe garantiza al menos una Rara o mejor | Los jefes se sienten premio; la curva se apoya en los jefes | No arregla las ofertas normales si la Dinamita sigue siendo la llave |
| D. Mover balas de rareza | Punta hueca pasa a Legendaria con la Dinamita; Lazo a Común; mismos pesos de hoy | No toca pesos; ataca la pareja rota del amigo | Las rarezas siguen sin distinguirse en frecuencia |

Las opciones se pueden combinar (A con C). En todas, la relación de armas sigue en 2 como mucho y los pendientes de D-164 se miden en la misma tabla.

## Prueba conjunta (R15)

- `docs/PRUEBA-015.md`: arranque (exe y LÖVE), qué cambió, cuatro partes (Recortada y Lazo; El Tahúr y La Viuda con un arma sin giro; ventana, pantalla completa y fondo; las tres partes de `PRUEBA-014.md`) y preguntas del criterio de éxito de las dos Specs.
- Zip con `tools\build.ps1`, comprobado arrancando con `--frames 5` en una copia temporal.

## Riesgos

| Riesgo | Cómo se detecta | Qué hacer |
| --- | --- | --- |
| El arreglo del Lazo debilita la Recortada por debajo del revólver | Relación de armas y mediana de la Recortada | Se acepta si la relación sigue en 2; si no, se compensa con `max_hp_mod` en la tarea de balance |
| El primer turno de un solo disparo hunde la Recortada o la Trilladora | Relación de armas y mediana por arma tras la tarea 5 | Se compensa en la tarea 17 (`max_hp_mod`); si no entra en dos rondas, parar |
| La mejora del Plomo es casi siempre la mejor elección | Elección del evento por el bot y curva en `--sim` | Subir el precio o bajar la mejora en la tarea 15 |
| La versión del Tahúr sin giros supera al revólver en su propia curva | Medianas de El Tahúr por arma | Ajustar su número (`options`, veces por recarga) |
| Escalado de ventana rompe los clics | Prueba de `to_canvas` y captura con ratón | Un solo punto de traducción de coordenadas |
| El fondo tapa la lectura | Captura leída; prueba del usuario | Bajar contraste o quitarlo con una opción |
| El orden fijo de `Bot.VALUE` cambia la salida de la simulación | Comparación en `BITACORA.md` | Se anota; la línea base de la Spec se toma después de ese cambio |
| Fotos con reglas viejas del Lazo o del Tahúr | `rules_version` (D-113) | En local no se rechazan; se juegan con las reglas de hoy |
