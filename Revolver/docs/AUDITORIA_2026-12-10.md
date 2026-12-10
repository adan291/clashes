# Auditoría de Revolver (2026-12-10)

Solo lectura. No se ha cambiado código, datos, Specs ni documentos de diseño. Rama `revolver/inicio`, último commit `10714ad`.

## Resumen

1. El juego arranca, se juega de punta a punta y `check.ps1` pasa (604 pruebas, 0 fallos, 9,5 s). Las reglas están limpias y son deterministas. Las Specs 001 a 007 están implementadas, pero el usuario no ha probado nada desde la Spec 004. La Spec 007 entera está sin commit.
2. **Problema 1:** la racha tiene dos muros. El 62 % de las partidas llega al primer jefe juegue bien o mal el bot. Del duelo 10 (El Juez) pasa 1 partida de cada 2000. La racha mediana es 4 con casi cualquier combinación.
3. **Problema 2:** la Recortada promete disparar los dos caños, pero la pantalla del duelo no lo permite. El bot y el equilibrio sí cuentan con ello.
4. **Problema 3:** los rivales y las fotos usan el arma del jugador. Sus tambores se recortan o se rellenan con vacías, y las fotos pierden su arma y su rasgo. Con Carabina o Recortada, la racha PvP de la simulación llega al tope de 50 duelos entre el 58 % y el 99 % de las veces.
5. La documentación de estado está muy desfasada: `DISENO.md` dice "no implementado" de cosas hechas, hay 25 decisiones en "Propuesta" que ya están en el código y `ESTADO.md` es una bitácora de 1600 líneas.

## Qué se ha ejecutado

| Comando | Resultado real |
| --- | --- |
| `powershell -File Revolver\tools\check.ps1` | TODO CORRECTO, exit 0, 9,5 s. Pruebas 604/0 en 46 archivos. Captura de la calle. `--sim 200`: "relación 2.17 (máx. 2) FUERA DE RANGO", que no hace fallar el check |
| `lovec Revolver --test` | 3,6 s |
| `lovec Revolver --sim 200` / `--sim 2000` | 5,3 s / 59,8 s. Con 2000, la relación de medianas da 2.00 "OK" |
| 23 capturas `--frames N --shot aud_*.png --savefile aud_save.txt` | Todas con RUN OK. Leídas una a una (lista abajo) |
| Copia temporal del juego con `vsync = 0`, 60 frente a 1860 fotogramas por pantalla | 1,7 a 2,0 ms por fotograma en todas las pantallas |
| Experimento en `%TEMP%\rev_exp` (carga las reglas sin modificarlas, 2000 partidas por variante) | Ver "Diseño" |

Capturas en `%APPDATA%\LOVE\revolver\`: `aud_calle`, `aud_polvorin`, `aud_select`, `aud_carga`, `aud_duelo_ini`, `aud_duelo_tiro` (fotograma 40 de un disparo), `aud_duelo_tiro2`, `aud_recarga`, `aud_evento`, `aud_recompensa`, `aud_recomp_jefe`, `aud_jefe`, `aud_final`, `aud_aspectos`, `aud_horca_nombre`, `aud_horca`, `aud_ficha`, `aud_pizarra`, `aud_duelo_trill`, `aud_duelo_carab` y `aud_duelo_recor`. Las de opciones y pared se generaron pero no se leyeron.

Sin comprobar: sonido y música (no puedo escuchar), ratón en ventana real, pantalla completa y escala, páginas de origen de las licencias (no las he vuelto a abrir).

---

## Hallazgos bloqueantes

### B1. La Recortada no puede disparar los dos caños
- **Área:** diseño, legibilidad.
- **Qué ocurre:** `duel_view.lua:153` llama siempre a `d:player_fire()` sin número, así que dispara un solo caño. Ninguna parte de `src/ui/` usa `can_fire_all` ni `max_shots`. La selección dice "Dos caños: en tu turno disparas uno o los dos a la vez" (`src/data/weapons.lua`, campo `pro`). El bot sí dispara los dos (D-069), y el ajuste de equilibrio de la Recortada se midió así.
- **Por qué importa:** el arma no hace lo que promete y su equilibrio está medido con una jugada que el jugador no puede hacer.
- **Cómo comprobarlo:** `lovec Revolver --char tahur --weapon shotgun --seed 1` y buscar una tecla para los dos caños. Con grep: `can_fire_all` no aparece en `src/ui/`. `ESTADO.md` (Spec 006, tarea 9) ya lo avisaba y quedó sin hacer.
- **Propuesta:** una tecla y un botón para "los dos caños", o bloquear la Recortada hasta que exista.
- **Etiqueta:** Hecho comprobado.

### B2. La racha se decide en dos muros: el jefe 1 y El Juez
- **Área:** diseño y diversión.
- **Qué ocurre:** en 2000 partidas con revólver (los 5 personajes), el bot normal llega al duelo 5 el 61,5 % de las veces, y un bot que valora todas las balas igual llega el 62,1 %. Ganar el duelo 5 lo cambia todo: 21,3 % frente a 7,8 %. Llega al duelo 10 el 1,75 % y lo gana el 0,05 %, una partida de 2000. En `--sim 2000` la racha máxima con revólver es 9 en todos los personajes. La mediana es 4 en 18 de las 20 combinaciones. Los duelos 1 y 2 se ganan entre el 87 % y el 100 % de las veces.
- **Dónde:** `src/data/rivals.lua` (El Juez con 22 de salud más el escalado del duelo 8, El Coronel con 15), `src/data/run.lua` (`heal_between_duels = 6`). D-052 ya decía que casi todas las rachas mueren en el primer jefe y nadie pasa del duelo 10.
- **Por qué importa:** los cuatro primeros duelos casi no piden decisiones, y después hay un techo que no se supera. La pregunta del hito ("¿una racha engancha?") no se puede responder bien con esta curva. Tampoco el pilar de partidas distintas.
- **Cómo comprobarlo:** `lovec Revolver --sim 2000`, líneas "pasa del primer jefe" y "Racha máx.". El experimento está en `%TEMP%\rev_exp\main.lua`.
- **Propuesta:** decisión de diseño (`revolver-designer`) sobre la forma de la curva: duelos 1 a 4 más exigentes, el salto al jefe 1 más pequeño y El Juez alcanzable. El objetivo se mediría como una distribución (por ejemplo, el porcentaje que pasa cada jefe), no como una mediana.
- **Etiqueta:** Hecho comprobado (simulación). Que el jugador lo note igual que el bot es una hipótesis.

### B3. El PvP con fotos no se puede usar: el rival foto no es la construcción que se guardó
- **Área:** diseño, coherencia, preparación del PvP.
- **Qué ocurre:** `Opponents.from_photo` (`src/rules/opponents.lua:71-82`) recorta la carga de la foto a la capacidad del arma del jugador. No usa el arma de la foto ni su rasgo, aunque le da la salud de su arma. Contra una Recortada, la foto se queda con 2 recámaras. En `--sim 2000`, la racha PvP llega al tope de 50 duelos así: El Chico con Carabina el 99,0 %, El Tahúr con Recortada el 92,6 %, La Viuda con Recortada el 92,3 %. Con revólver, entre el 0 % y el 3,5 %. La ficha (`aud_ficha.png`) enseña "Personaje: El Chico, Arma: Revólver", y en el duelo no se usa ninguno de los dos.
- **Por qué importa:** `DISENO.md` dice que la máquina dispara la cartuchera y la carga de una partida real. Hoy el muro de "Se busca" se gana con cualquier arma de fila, y la ficha engaña al jugador.
- **Cómo comprobarlo:** tabla "Racha PvP" de `--sim 2000`, columna "Llegan a 50". D-086: "sin rasgo".
- **Propuesta:** cada lado del duelo con su propia arma (y la foto con su rasgo), lo que exige cambiar `Duel.new` para recibir dos armas. Va junto con I1. Hasta entonces, avisar en la ficha de que el rival usa tu arma.
- **Etiqueta:** Hecho comprobado.

---

## Hallazgos importantes

### I1. Los rivales de la racha cambian según el arma del jugador
- **Área:** diseño.
- **Qué ocurre:** `make_fighter` (`src/rules/duel.lua:44-48`) recorta o rellena el tambor fijo del rival a `weapon.capacity`. Con la Recortada, El Forastero queda con Plomo y una vacía (`aud_duelo_recor.png`: "Balas: 1 de 2"), La Cazadora con Plata y una vacía, y El Juez con Punta hueca y Fogueo. Con la Trilladora, cada rival lleva 6 balas y 6 vacías en 12 recámaras y dispara 3 cada vez.
- **Por qué importa:** los rivales diseñados en D-047 solo existen con el revólver. La elección de arma cambia la dificultad del rival más que tu propio tambor. Esto explica la media de 8,0 de La Viuda con Recortada frente a 3,4 con Trilladora.
- **Propuesta:** que los rivales usen siempre el revólver, o un arma propia en sus datos. Es decisión de diseño, era un caso abierto de D-058 y D-067 lo cerró con "la misma arma".
- **Etiqueta:** Hecho comprobado.

### I2. La Dinamita es la bala que lleva la racha, y la simulación no prueba las balas nuevas
- **Área:** diseño, pruebas.
- **Qué ocurre:** en 400 partidas de El Chico, la Dinamita hizo 8917 de daño y el Plomo 7564, aunque el Plomo viene en la carga inicial y la Dinamita solo sale de recompensas. El bot acaba con 1,84 Dinamitas de media. La captura del final con semilla 3 (`aud_final.png`) lleva 4 Dinamitas en el tambor. Las mechas se acumulan sin tope (`src/rules/bullets.lua:87-89`). Quitar la Dinamita de las recompensas baja la victoria contra el jefe 1 del 21,3 % al 13,2 %, y bajarla a 3 de daño, al 12,8 %. El bot elige con valores fijos (`src/rules/bot.lua:25-37`): Dinamita 4, Esquiva y Whisky 2, Lazo 2,5. Casi nunca coge Esquiva, Whisky ni Lazo (el Lazo hizo 86 de daño en 400 partidas), así que su equilibrio no se ha medido nunca.
- **Por qué importa:** puede que la mejor estrategia sea "llena el tambor de Dinamita". Las balas de defensa y control de la Spec 004 están sin validar.
- **Propuesta:** medir con un bot que varíe sus valores, o con varios bots, antes de tocar números. Valorar un tope de mechas activas.
- **Etiqueta:** el dato del bot es Hecho comprobado. Que la Dinamita domine también en manos de un jugador es Hipótesis.

### I3. El criterio de equilibrio de armas no mide nada útil
- **Área:** pruebas, diseño.
- **Qué ocurre:** R3.5 (Spec 006) compara medianas, y la mediana se queda en 4 casi siempre por el muro del jefe (B2). Con 200 partidas da "FUERA DE RANGO" (2,17) y con 2000 "OK" (2,00), aunque las medias van de 3,35 a 8,01, más del doble. Con la Trilladora, el bot aleatorio saca más racha que el bot (Juana: 7,37 frente a 4,95 de media), así que el bot no sabe jugarla y la medida de esa arma no vale. `check.ps1` no falla por "FUERA DE RANGO".
- **Propuesta:** medir medias, o el porcentaje que pasa cada jefe, con intervalo. Arreglar o anotar el bot de la Trilladora. Decidir si el check debe fallar con el aviso.
- **Etiqueta:** Hecho comprobado.

### I4. Esc cierra el juego al instante y la partida en curso se pierde
- **Área:** legibilidad, experiencia.
- **Qué ocurre:** `main.lua:224` sale con `love.event.quit(0)` desde cualquier pantalla, sin confirmar. No hay guardado de la partida en curso: `save.lua` no guarda nada de la racha abierta. El desafío del día se gasta al pulsar Empezar (D-084), así que un Esc sin querer lo pierde.
- **Propuesta:** confirmar antes de salir durante una partida. Guardar la racha en curso es una decisión aparte, de más coste.
- **Etiqueta:** Hecho comprobado (código).

### I5. Documentos de diseño y estado desfasados
- **Área:** coherencia, documentación.
- **Qué ocurre:**
  - `DISENO.md`, línea 3: dice que las Specs 004, 006 y 007 están "aprobadas, no implementadas" y que "el juego sigue con 2 duelos". Las secciones "Partida actual (hasta la Spec 004)", "Rivales (2)", "El arma" ("hoy solo el revólver es jugable") y "Recompensa" (grupo de 6 balas) describen un juego que ya no existe. La tabla de personajes no tiene a Juana Desastre. "Aspectos" dice que el silencio de música va en el guardado v2, cuando D-070 lo dejó en `prefs.txt`.
  - `ROADMAP.md`: el hito 3b dice "(borrador)".
  - `DECISIONES.md`: D-063 a D-068, D-070, D-071 y D-080 a D-087 siguen en "Propuesta" con el código hecho. D-069 está "Aceptada", un estado que no usa ninguna otra decisión. D-035 va después de D-036, y D-076 a D-080 llevan fecha anterior a D-075.
  - `.kiro/steering/product.md`: "multijugador" sigue fuera de alcance, pero D-076 y la Spec 007 construyen PvP con fotos.
  - `assets/LICENSES.md`: "No hay pantalla de créditos en el juego", y ya la hay (`credits_view.lua`).
  - `ESTADO.md`: "Última actualización: 2026-12-08". La "Fase" no llega a la Spec 007. "Pendiente del usuario" pide aprobar la Spec 006, que ya está aprobada. Son 1600 líneas de bitácora sin un estado actual arriba.
- **Por qué importa:** `AGENTS.md` manda parar si el código contradice `DISENO.md`. Hoy lo contradice en casi cada sección, y cualquier agente nuevo trabajará con información falsa.
- **Propuesta:** una tarea solo de documentos: poner `DISENO.md` al día, cerrar los estados de las decisiones, actualizar `product.md` y dejar en `ESTADO.md` un estado de una pantalla, con la bitácora en un archivo aparte.
- **Etiqueta:** Hecho comprobado.

### I6. Se han encadenado Specs sin la prueba del usuario
- **Área:** proceso.
- **Qué ocurre:** la tarea 12 de la Spec 004 está en `[~]`, la tarea 5 de la Spec 005 en `[ ]`, y las Specs 006 y 007 no tienen tarea de prueba del usuario. La tarea 2 de la Spec 007 ("pide aprobación") está en `[x]`, pero `ESTADO.md` la deja "pendiente de que el usuario apruebe el estilo" y no hay ninguna aprobación registrada. La Spec 007 dice "Empieza cuando la Spec 006 esté cerrada". La música está copiada sin escuchar (D-065).
- **Por qué importa:** es lo que hundió FrontierGame según `workflow.md`. La pregunta que decide si el proyecto sigue no se ha vuelto a hacer.
- **Etiqueta:** Hecho comprobado.

### I7. Trabajo sin commit
- **Área:** proceso.
- **Qué ocurre:** `git status` da 55 entradas: 26 archivos nuevos sin seguimiento (toda la Spec 007: `street_view`, `horca_view`, `photos`, `settings`, `matchmaking`, sus pruebas...) y 27 modificados (+1209/-143 líneas).
- **Por qué importa:** un borrado o un error de git pierde un hito entero.
- **Propuesta:** que el usuario autorice el commit.
- **Etiqueta:** Hecho comprobado.

### I8. Legibilidad del duelo con armas y disparos
- **Área:** legibilidad.
- **Qué ocurre:**
  - Los textos flotantes del disparo se dibujan dentro de tu tambor y tapan recámaras, números e icono (`aud_duelo_tiro.png`: "PLOMO" gris sobre acero gris; `aud_duelo_tiro2.png`: "-2" encima de las recámaras 1 y 2).
  - Los números de recámara del revólver son diminutos dentro del cuerpo y se montan unos con otros ("6 1 2 / 5 4 3").
  - Trilladora (`aud_duelo_trill.png`): los números del disco pisan las recámaras. "Ahora" solo describe la primera de las 3 balas del disparo, y "Luego" y "Después" nombran las otras dos como si fueran disparos siguientes. `text.lua` y `preview.lua` no conocen `shots_per_fire` ni `volley`.
  - Carabina (`aud_duelo_carab.png`): los números 1 a 8 junto a las columnas casi no se ven.
- **Por qué importa:** es el pilar "legible en 10 segundos" en la pantalla principal.
- **Etiqueta:** Hecho comprobado (capturas y grep).

### I9. Preparación para fantasmas, servidor y PvP
- **Área:** arquitectura.
- **Qué ocurre:**
  - `run:to_data()` (`src/rules/run.lua:314-331`) no lleva semilla, versión de reglas ni registro de decisiones. `DISENO.md` pide que el servidor pueda repetir un duelo para detectar trampas, y para eso hacen falta la semilla y la lista de acciones (carga, disparo, giro, recarga, elección).
  - Las fotos (`photos.txt`) no tienen versión de formato ni de equilibrio. Si cambia un número de bala, las fotos antiguas cambian de significado sin aviso.
  - El generador (`src/rules/rng.lua:7`) es `love.math.newRandomGenerator`, así que el servidor tendrá que ejecutar LÖVE sin ventana o copiar el algoritmo exacto.
  - La persistencia se lanza desde pantallas: `DuelView.save_photo` (`duel_view.lua:195`), el final guarda estadísticas, desbloqueos y desafío (`final.lua`) y la selección gasta el intento del día (`select.lua`). Un servidor necesitará esas reglas fuera de la interfaz.
  - Que una partida no tenga dos armas (I1 y B3) también hay que cambiarlo antes del PvP.
- **Propuesta:** antes del hito 4, un registro de acciones en `Run` y `Duel` con una prueba de "repetir y obtener lo mismo", `version` en `to_data` y en las fotos, y un módulo de sesión fuera de `src/ui/` para los guardados.
- **Etiqueta:** Hecho comprobado (código). El coste de hacerlo más tarde es una hipótesis.

### I10. `check.ps1` no ve los fallos de dibujo durante el juego
- **Área:** pruebas.
- **Qué ocurre:** solo hace una captura de la calle en el fotograma 30. `ESTADO.md` cuenta un cierre del juego al primer disparo (`local base` borrado en `draw_floaters`) que ni las pruebas ni el check detectaron.
- **Propuesta:** añadir al check 3 o 4 arranques con `--keys` (duelo en pleno disparo, recarga, evento, final) que solo comprueben RUN OK. Son unos 4 s más.
- **Etiqueta:** Hecho comprobado.

---

## Mejoras

| # | Área | Qué ocurre y dónde | Etiqueta |
| --- | --- | --- | --- |
| M1 | Legibilidad | Solapes de texto. Selección: "Cartuchera: 7 de 10" tapado por el sombrero del pistolero (`aud_select.png`, El Chico y Juana). Final: etiquetas pegadas "1. Dinamita2. Dinamita" (`aud_final.png`). Carga y recarga: el "4" del tambor pisa "1-6 recámara" (`aud_recarga.png`, `aud_jefe.png`). La frase de Mediodía se sale de su recuadro en la carga (`aud_jefe.png`). La descripción del Lazo queda cortada bajo su botón con 4 tarjetas (`aud_evento.png`; ya anotado en `ESTADO.md`) | Hecho comprobado |
| M2 | Legibilidad | El texto de Plata dice "1 de daño +1 por recámara vacía": falta "o gastada" y el tope de +3 (`aud_evento.png`, `aud_recomp_jefe.png`) | Hecho comprobado |
| M3 | Legibilidad | En recompensa y eventos, "Número gris: está en el tambor": el gris y el negro de los números casi no se distinguen (`aud_recomp_jefe.png`) | Hecho comprobado |
| M4 | Legibilidad | "Pueblo" significa dos cosas: El Polvorín es "la racha contra el pueblo" (`street_view.lua:37`) y en La Horca "Del pueblo" son los pistoleros de prueba | Hecho comprobado |
| M5 | Diseño | Diligencia: asaltar cuesta 3 de salud que se recuperan casi siempre con los +6 del duelo siguiente, así que puede ser la opción dominante. Lo mismo con "curar 3" del Saloon, que con la curación de 6 y el tope de salud suele sobrar | Hipótesis |
| M6 | Código muerto | `src/ui/laps.lua` y `tests/test_laps.lua` sin uso en el juego (D-043). `color` y `letter` de `src/data/bullets.lua` no los lee nadie. La pista `victoria` está en datos sin uso (D-066). Archivo vacío `test_weapons_rules.lua` en la raíz del repositorio (0 bytes). `.kiro/specs/002-carga-y-sensacion/aplazado-14-musica.txt`, obsoleto | Hecho comprobado |
| M7 | Repositorio | `FG/ConverGPT.docx` sin seguimiento dentro de la carpeta congelada. Sin `.gitattributes`: git avisa de LF/CRLF en 23 archivos. Cerca de 200 capturas y archivos `cap_*.txt` acumulados en la carpeta de guardado | Hecho comprobado |
| M8 | Arquitectura | Duplicación en `src/ui/`: `draw_belt` x3 (`event_view`, `load_view`, `reward`), `draw_card` x3, `to_canvas` x2, `color` x4, `rect` x4. `duel_view.lua` (1070 líneas, 117 números de 2 o 3 cifras) y `load_view.lua` (1007 líneas, 148) mezclan maquetación, entrada y dibujo. `street_view.lua` tiene 241 coordenadas sueltas. No es urgente: se nota al tocar el duelo (I8) | Hecho comprobado |
| M9 | Audio | Calle, Polvorín, La Horca y menús usan la pista de selección (`music_key = "select"`). `recompensa.wav` pesa 11,2 MB. Los mp3 pueden dejar un hueco al repetir (`LICENSES.md`). Sin escuchar | Hecho (datos); el efecto al oído no se ha comprobado |
| M10 | Legibilidad | Los carteles "Se busca" de la fachada no dicen que son pistoleros del pueblo (`aud_calle.png`). En la sala sí lo dice | Hecho comprobado |

---

## Áreas sin hallazgos graves

- **Reglas puras:** en `src/rules/` no hay `love.graphics`, `love.audio`, `love.window` ni `math.random`. El único `love.*` es `love.math` en `rng.lua`, como pide `tech.md`. `os.time` y `os.date` solo están en la interfaz y en `main.lua`.
- **Paleta:** no hay colores con números en `src/ui/`, y la prueba de D-025 lo vigila.
- **Rendimiento:** 1,7 a 2,0 ms por fotograma sin vsync en todas las pantallas medidas, incluido el duelo de 12 recámaras. Las fuentes se crean una vez (`fonts.lua`), las imágenes de los pistoleros se componen una vez y se guardan (`figure.lua`) y hay un solo lienzo. El arranque tarda unos 0,6 s. No hace falta tocar nada. La clave de caché que `figure.lua` arma en cada dibujo es el único coste evitable, y no se nota.
- **Licencias:** todo `assets/` (2 fuentes, 7 efectos y 8 pistas) está en `LICENSES.md`, con CC0, OFL 1.1, CC BY 3.0 o CC BY 4.0. No hay nada con uso no comercial. Las atribuciones CC BY están en la pantalla de créditos (`src/data/credits.lua`). No he vuelto a abrir las páginas de origen.
- **Pruebas:** 598 funciones de prueba y ninguna sin aserción (revisado con un script; el único aviso era un falso positivo con `raises`). Las pruebas usan archivos de guardado y fotos temporales: el `best.txt` real no cambió durante el check.

---

## Qué funciona bien y no se debe tocar

- **Separación de reglas y pantalla mediante eventos:** el duelo devuelve eventos ordenados y `anim.lua` los anima sin recalcular nada. Por eso las 4 armas entraron sin romper el revólver.
- **Determinismo:** un solo generador por partida con orden fijo de tiradas, documentado en `run.lua`. Es la base del desafío del día y del servidor futuro.
- **Previsión de bonos (Spec 005):** "Ahora: Plomo: 4 de daño (2 y 2, recámara 1 dos veces)" y "+2" en la carga se entienden sin leer el manual (`aud_duelo_ini.png`, `aud_carga.png`).
- **Pantallas de carga, recarga y aviso de jefe:** el panel del rival en la recarga, la condición anunciada antes de cargar y "Siguiente rival" en la recompensa dan la información en el momento de decidir.
- **Guardado:** un archivo dañado se ignora sin error, las versiones 1 a 3 se migran y las opciones desconocidas se descartan una a una (D-051, D-081).
- **Frontera de las fotos:** solo se accede a ellas con `Photos.list` y `Photos.save`, y una prueba lo vigila. El servidor podrá sustituir ese módulo.
- **Velocidad del check:** 9,5 s permite ejecutarlo en cada tarea.
- **Estilo visual:** la calle, el Polvorín, la selección y los pistoleros son coherentes con la paleta de cartel y se leen a 640x360.

---

## Siguientes tareas propuestas

Ordenadas por valor y coste. No hay Specs creadas: el usuario elige.

| Orden | Tarea | Valor | Coste | Resuelve |
| --- | --- | --- | --- | --- |
| 1 | Commit del trabajo actual (con autorización del usuario) | Evita perder la Spec 007 | Muy bajo | I7 |
| 2 | Prueba del usuario: 3 partidas (PvE, desafío y un reto en La Horca), con notas literales | Responde la pregunta del proyecto. Sin esto, todo lo demás es a ciegas | Bajo | I6 |
| 3 | Disparar los dos caños de la Recortada en pantalla, o bloquearla mientras tanto | Cumple lo que promete la selección | Bajo | B1 |
| 4 | Documentos al día: `DISENO.md`, estados de `DECISIONES.md`, `ROADMAP.md`, `product.md`, `LICENSES.md` y un `ESTADO.md` corto | Que los agentes trabajen sobre la verdad | Bajo | I5 |
| 5 | Decisión de diseño: arma de los rivales y de las fotos (cada lado con la suya, y la foto con su rasgo) | Rivales diseñados que no cambian con tu arma. PvP con sentido | Medio (diseño + `Duel.new` con dos armas + pruebas) | I1, B3 |
| 6 | Curva de la racha: jefe 1, El Juez y escalado, con un objetivo por distribución | El gancho principal del juego | Medio (diseño + datos + simulación) | B2, I3 |
| 7 | Ampliar `check.ps1` con capturas en pleno duelo, recarga, evento y final | Detecta cierres del juego al dibujar | Bajo | I10 |
| 8 | Confirmar antes de salir con Esc durante una partida | Evita perder rachas y desafíos | Bajo | I4 |
| 9 | Legibilidad del duelo: textos flotantes fuera del tambor, "Ahora" con las 3 balas de la Trilladora, números de la Carabina, solapes de M1 a M3 | Pilar "legible en 10 segundos" | Medio | I8, M1 a M3 |
| 10 | Bot con valores variables y medida de la Dinamita, Esquiva, Whisky y Lazo | Saber si hay una bala dominante y si las nuevas valen | Medio | I2, M5 |
| 11 | Registro de acciones y `version` en `to_data` y en las fotos, con una prueba de repetición, y guardados fuera de `src/ui/` | Prepara los fantasmas y el servidor sin rehacer luego | Medio | I9 |
| 12 | Limpieza: código muerto, archivo vacío de la raíz, `.gitattributes` y helpers duplicados de la interfaz | Menos ruido al trabajar | Bajo (los borrados necesitan aprobación) | M6 a M8 |

Archivos temporales de esta auditoría, fuera del repositorio: `%TEMP%\rev_perf` (copia del juego con vsync desactivado), `%TEMP%\rev_exp` (experimento), `%TEMP%\aud_*.ps1` y, en la carpeta de guardado de LÖVE, `aud_*.png`, `aud_save.txt` y `aud_save2.txt`. Se pueden borrar.
