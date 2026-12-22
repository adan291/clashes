# Revolver: diseño

**Reglas vigentes (2026-12-22, versión 46, D-220).** Estos valores sustituyen a los de las especificaciones históricas. Ver [balance de la versión 46](BALANCE_46.md) y [análisis de Dos tiempos](BALANCE_45.md).

- En la Recortada, Fogueo da 6 de escudo por resolución si se dispara solo y 1 si se descargan los dos caños. Las mejoras se suman después. Dos tiempos añade 1 de escudo una sola vez al recargar si se disparó el Fogueo del último caño cargado. Se aplica a ambos lados en todos los modos.
- En El Polvorín, incluida la práctica y el reto diario, la salud máxima inicial depende de la pareja de personaje y arma. La tabla muestra valores finales. La Horca conserva los modificadores de la v44, en orden de columnas 0, −4, −2 y −6.

| Personaje | Revólver | Recortada | Carabina | Trilladora |
| --- | ---: | ---: | ---: | ---: |
| El Chico | 36 | 32 | 36 | 30 |
| El Tahúr | 44 | 38 | 40 | 32 |
| La Viuda | 34 | 24 | 36 | 30 |
| Juana Desastre | 40 | 38 | 38 | 22 |

El Trampero lleva Lazo, Punta hueca, dos Plomos, Fogueo y Plomo. Su pareja inicial muestra el Nudo desde el primer tramo. El Capitán del Riel tiene 40 de salud base (44 en el duelo 5) y El Juez tiene 36 (46 en el duelo 10). El Capitán lleva Dinamita en la primera recámara. El giro determina por dónde empieza.

En Al azar, con la Recortada, se mantiene la iniciativa del rival. Si ha elegido Fuego o Dinamita, el bot da prioridad a Esquiva frente a Lazo para protegerse mientras actúa el daño diferido, salvo si el otro lado ya tomó Esquiva en su segunda elección. Al cargar valora esa protección por encima de Plomo. La simulación aplica el criterio a ambos lados.

**Desempate (D-218).** Una ronda incluye un turno de cada lado, también si se pierde por recarga. Una recarga gratuita dentro de un turno no añade una ronda. Al cierre se compara la salud de cada lado con su mínimo anterior, contando la salud inicial. Si alguno alcanza un mínimo nuevo, el contador de estancamiento vuelve a cero. Curarse y regresar al mismo mínimo no lo reinicia.

Tras 12 rondas seguidas sin un mínimo nuevo o al completar 40 rondas en total, gana quien conserve mayor proporción de su salud máxima, sin redondear y sin contar el escudo. En igualdad exacta gana quien comenzó segundo. Una baja en la última ronda se resuelve antes. El desempate conserva la salud real y da la victoria normal del modo. La pantalla del duelo avisa en las últimas tres rondas y explica el resultado. Los dos límites viven en `src/data/run.lua`.

Estado: v0.13 (2026-12-21; la Spec 016 pasa a construida, D-180 a D-193, `rules_version` 34; sus números finales están en la sección "Spec 016"). Describe el juego tal como está en el código tras las Specs 001 a 009 y la Spec 012 (salvo Vistazo, aplazado, y su prueba del usuario). La v0.7 añadió el diseño del online (sección "En línea", Spec 011); la v0.8, el de la Spec 012 (combos y sucesos, D-125 a D-130), ya construido; la v0.9 pone al día los rivales y añade el diseño de la Spec 013 (armas con identidad y combos por arma, D-141 a D-145), que ya está construido (salvo lo que dice su sección); la v0.10 añade el diseño de la Spec 014 (Trilladora de 9, escala ×2, daño por arma, rarezas y efectos en datos, D-156 a D-161), **(no hecho)**; la v0.11 añade lo aprobado de la Spec 015 (Lazo con Respiro, primer turno de un solo disparo, El Tahúr con Corte, La Viuda sin giro, ajustes de pantalla, fondos, evento de mejora y rarezas con suelo en jefes, D-165 a D-172), **(no hecho)**. Lo diseñado y sin construir se marca **(no hecho)**. Todos los números son provisionales y viven en `src/data/`. Las decisiones detalladas están en `DECISIONES.md`; el registro de trabajo, en `BITACORA.md`.

## Gancho

Tu revólver es tu mazo. Seis recámaras, seis balas con efectos. Tú eliges qué balas metes y en qué orden, cierras el tambor, gira como una ruleta y empieza el duelo. Cada disparo gasta una bala; cuando se acaban, recargas y el tambor vuelve a girar.

## Qué hay hoy

| Pieza | Estado |
| --- | --- |
| Duelo por turnos, 11 balas, tambor con gasto y recarga | Hecho |
| Cartuchera y carga libre antes de cada duelo | Hecho |
| Racha PvE hasta perder, rivales por tramos, jefes cada 5 duelos, escalado | Hecho |
| Condiciones del duelo (3) y eventos del camino (4) | Hecho |
| 5 personajes (4 en la selección, El Predicador bloqueado sin forma de desbloquearlo) | Hecho |
| 4 armas desbloqueadas por racha | Hecho. Cada rival lleva su propia arma (ver "El arma del rival") |
| Pistoleros pixel art con poses, aspectos desbloqueables | Hecho |
| Música por pantalla y sonidos CC0 | Hecho, sin escuchar por el usuario |
| Calle, El Polvorín (racha, números, desafío del día, práctica, trofeos) | Hecho |
| La Horca con fotos locales y pistoleros del pueblo, racha PvP, Most Wanted local | Hecho. La foto dispara con tu arma y sin su rasgo |
| Opciones, nombre de jugador, créditos, guardado v3 | Hecho |
| Confirmación al salir con Esc | Hecho |
| Servidor, fotos de otros jugadores, tablas semanales, PvP en directo | No hecho (hito 6, Spec `011-online`; ver "En línea") |
| Registro de acciones y versión en las fotos para repetir duelos | No hecho (Spec 011, tareas 3 y 4) |
| Combos, sucesos del duelo, cerrar sin girar, balas de arma y rasgo nuevo de La Viuda | Hecho (Spec `012-combos-y-sucesos`). Vistazo, aplazado hasta la prueba del usuario (D-124) |
| Trilladora con calentón, combos por arma, Palanca de la Carabina, La Viuda con umbral 0 en armas no circulares y guardado por personaje | En curso (Spec `013-armas-y-combos`, D-141 a D-145): hechos el umbral de La Viuda y las reglas de la Trilladora; falta lo demás |
| Lazo con Respiro, primer turno de un solo disparo, El Tahúr con Corte y La Viuda sin giro, simulación que termina, apariencia por personaje, HUD del rival con Carabina, piano en el suelo, ajustes de pantalla, fondos de combate, balance de balas, evento de mejora y rarezas con suelo en jefes | **(no hecho)** (Spec `015-pulido-partidas-y-pantalla`, D-165 a D-172; ver "Spec 015") |
| Plomo a 3, Armero +1, Saloon con una bala, Doble que cuenta 2, Plata por disparo, Cierre a 1 con combos, Barril de Juana, Trilladora con más balas y rebalanceo | Hecho (Spec `016-reglas-y-balance`, D-180 a D-192; ver "Spec 016"; propuestas pendientes en D-193) |
| Recortada con descarga doble en el primer turno y combo Dos tiempos, modo "Al azar" con el rival disparando primero con la Recortada, bot que valora Esquiva/Whisky/Lazo y juega la Trilladora, comprobación rápida y ESTADO en una pantalla | **Parte 1 hecha (`rules_version` 42; D-215)**; partes 2 y 3 **(no hecho)** (Spec `018-recortada-bot-y-herramientas`, D-209 a D-214; ver "Spec 018") |

## Visión a largo plazo

- **Racha:** la partida es una racha de duelos que acaba al perder. Hecha en local con la mejor racha guardada; la tabla en línea es del hito 6 **(no hecho)**.
- **Rivales de otros jugadores (multijugador asíncrono):** al ganar un duelo se guarda una foto de tu pistolero, cartuchera y carga. Los rivales de La Horca son esas fotos, emparejadas por racha y disparadas por la máquina. Hoy solo hay fotos tuyas y pistoleros del pueblo; las de otros jugadores necesitan servidor **(no hecho)**.
- **Most Wanted:** las fotos de más racha salen en el muro de "Se busca" con botín especial. Hecho en local.
- **PvE:** rivales diseñados por nosotros, sin conexión. Hecho.
- **PvP en directo:** en el alcance como futuro, sobre el servidor del hito 6, con las fotos como reserva (D-076) **(no hecho)**.
- **Requisito desde ya:** las reglas son deterministas (misma semilla y mismas decisiones, mismo resultado, incluidas cargas y recargas) y la cartuchera y la carga se pueden guardar como datos (`run:to_data()`). Falta guardar semilla, versión y lista de acciones para que un servidor pueda repetir un duelo **(no hecho, Spec 011)**.

## Flujo de pantallas

1. **Calle** (primera pantalla). Izquierda/Derecha o ratón eligen saloon; Intro, Espacio o clic entra. Letrero con [O] Opciones, [A] Aspectos, [R] Armería (todas las balas, armas y combos; lo no visto sale tapado, Spec 017), [C] Créditos y [S] Salir.
2. **El Polvorín:** barra (racha), pizarra (números), tablón (desafío del día), mesa (práctica), pared (trofeos).
3. **La Horca:** nombre la primera vez; después mesas, muro, ficha y retar. Botón "[Z] Al azar   Mejor: N" (Spec 017): sorteo, elección de balas por turnos, carga, duelo y, tras ganar, el sorteo siguiente.
4. **Selección:** personaje (1 a 4) y arma (Q W E R); [A] aspectos; Retroceso vuelve.
5. **Carga** -> **duelo** -> si ganas: curación, posible evento, recompensa y vuelta a la carga. Si pierdes: **final**.
6. **Final:** racha, nueva mejor racha, rival que te ganó, mejor bala, desbloqueos nuevos. "Otra partida" repite el modo.

- **Esc:** en partida (carga, duelo, recarga, evento, recompensa) pregunta "¿Abandonar la partida?"; abandonar vuelve al Polvorín (a La Horca en PvP) y no guarda racha, números ni desbloqueos de esa partida. En La Horca, con una racha PvP en curso, pregunta lo mismo y Sí la deja (guardando su mejor racha). En la calle pregunta "¿Salir del juego?". En el final hace lo mismo que el botón. En el resto de menús vuelve atrás (D-089). Con el diálogo abierto, M y N no silencian nada y N responde "No".
- **M** silencia la música y **N** los efectos, en cualquier pantalla.
- No hechos: teclas directas 1 a 5 en la calle y un atajo de "jugar otra vez" desde la calle.

## La racha (El Polvorín, modo `pve`)

La partida no tiene número fijo de duelos. Cada victoria suma 1 a la racha y sigues; la primera derrota termina la partida.

1. Eliges personaje y arma (la selección muestra tu mejor racha con cada personaje).
2. Si el duelo que viene es de jefe, cartel "JEFE". Carga: ves el rival y la condición del duelo, si la hay, antes de cerrar.
3. Duelo.
4. Si ganas: racha +1, recuperas 12 de salud sin pasar del máximo (`heal_between_duels`, D-052, D-100, D-123) o, tras un jefe, toda la salud (`heal_after_boss_full`, D-153), posible evento del camino (no tras un jefe), recompensa y vuelta al paso 2.
5. Si pierdes: pantalla final.

- La racha actual se ve en la carga, en el duelo y en la recompensa ("Racha N").
- Todo el azar de la partida (rival, condición, evento, ofertas de balas) sale del generador de la partida en un orden fijo. Misma semilla y mismas decisiones, misma partida.
- No se guarda una racha a medias: cerrar el juego o abandonar la pierde.

## Modos de partida

`Run.new(personaje, arma, semilla, modo, extra)`. Modos `pve`, `pvp`, `practice` y `daily` (D-082).

| Modo | Dónde | Qué cambia |
| --- | --- | --- |
| `camino` | Barra del Polvorín | La partida normal (D-122): como la racha, pero al ganar el duelo 10 (El Juez, jefe final) termina en victoria ("CAMINO COMPLETADO"). Marcador "Camino N de 10". Cuenta como la racha para mejor racha, números y desbloqueos |
| `pve` | Ruleta del Polvorín | La racha descrita arriba |
| `daily` | Tablón del Polvorín | Racha PvE con semilla de la fecha (año*10000+mes*100+día); personaje, arma y condición del duelo 1 salen de esa semilla (el arma puede estar bloqueada: es un reto fijo). Un intento al día: se gasta al cerrar la primera carga, cuando el tambor gira; abandonar antes no lo gasta y, después, el diálogo de Esc avisa de que ya cuenta (D-092). Cuenta para la mejor racha, la pizarra y los desbloqueos |
| `practice` | Mesa del Polvorín | Un duelo contra el rival que elijas (los 13 de `Rivals.order`, jefes incluidos con su condición), salud sin escalar. No guarda nada salvo lo visto en la Armería (D-197): ni números, ni desbloqueos, ni fotos |
| `azar` | La Horca, [Z] | Racha al azar contra la máquina (Spec 017, D-200 a D-205): un duelo por sorteo (personajes distintos, la misma arma para los dos, balas que salen por rareza y elección por turnos). Sin jefes, eventos, condiciones, sucesos ni recompensas; cada duelo con la salud entera. Su mejor marca es aparte (`azar.best`) |
| `pvp` | La Horca | Ver "La Horca". Sin jefes, eventos ni condiciones (D-086: el rival es una foto), con sucesos y curación; empieza siempre con la cartuchera inicial del personaje |

## Cartuchera y carga

- **Cartuchera:** las balas que posees, hasta 10 (`bandolier_max`). Cada personaje empieza con 5 (D-123). La selección la muestra como "Cartuchera 5/10".
- **Carga:** antes de cada duelo ves el tambor abierto y tu cartuchera. Pones balas en las recámaras que quieras y en el orden que quieras; puedes dejar recámaras vacías.
- **Reserva:** las balas de la cartuchera que no están en el tambor. No disparan, pero se pueden meter al recargar. Las cargas iniciales llenan las 6 recámaras y dejan 1 bala de reserva.
- La carga empieza rellena con la última carga cerrada (la inicial, la del duelo anterior o la de su última recarga).
- **Cerrar y girar** (Espacio o Intro): el tambor se cierra, gira como una ruleta y empieza el duelo.
- Ninguna bala se pierde: al acabar el duelo todas vuelven a la cartuchera.
- **Recompensa:** la bala nueva va a la cartuchera. Si está llena, eliges qué bala sale o pasas (D-025).

## El tambor

- Recámaras numeradas 1 a N (N = capacidad del arma). Cada una tiene una bala, está vacía (la dejaste sin bala al cargar) o está gastada.
- Un puntero marca la recámara que dispara. Al disparar, el puntero avanza a la siguiente; en las armas circulares vuelve de la última a la primera.
- **Gasto:** la recámara queda gastada al terminar el disparo completo: los dos impactos de Doble y las dos resoluciones de El Chico salen de la misma bala.
- Una recámara gastada funciona en las reglas igual que una vacía: clic, el puntero avanza y termina el turno; las dos cuentan para Plata. En pantalla se distinguen: gastada con casquillo oscuro, vacía con el hueco limpio.
- **Girar** pone el puntero en una recámara al azar. El orden de las balas nunca cambia. Un giro puede caer en una recámara gastada.
- Al empezar cada duelo giran ambos tambores, y gira el de quien recarga al cerrarlo, si el arma gira (`spin_on_start`, `spin_on_reload`).

## Armas (4)

El jugador elige arma en la selección (Q W E R), junto al personaje. Parámetros en `src/data/weapons.lua`; ninguna regla nombra un arma (D-058, D-067).

| Arma | Recámaras | Gira al empezar y al recargar | Giros voluntarios | Disparo | Recarga | Salud | Se desbloquea |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Revólver | 6 en círculo | Sí | 2 | 1 recámara | 1 turno | +0 | Desde el principio |
| Recortada | 2 caños independientes | No | 0 | Izquierdo, derecho o ambos (Espacio / D / F) | 1 turno | -2 | Mejor racha de 3 |
| Carabina | 8 en fila, no circular | No (recargar vuelve a la 1) | 0 | 1 recámara | 1 turno | +0 | Mejor racha de 6 |
| Trilladora | 6 en círculo (2 ráfagas, D-142); **(no hecho)** Spec 014: 9 en corona (3 ráfagas, D-156) | No | 0 | 3 recámaras seguidas, con calentón | 1 turno | -3 provisional (D-142); **(no hecho)** ×2 y -1 de daño por impacto (D-157) | Mejor racha de 10 |

- Desbloqueo con la mejor racha de cualquier personaje. Las bloqueadas se ven en la selección con su condición.
- **Arma no circular:** sin balas por delante del puntero, la recarga es obligatoria. La Recortada es la excepción: recarga solo cuando sus dos caños están gastados o vacíos.
- **Disparo de varias recámaras:** cada recámara se resuelve entera y en orden; se corta si alguien cae a 0. Los rasgos de personaje, el Lazo y la cadena se aplican por recámara (El Chico dobla la recámara 1 aunque salga dentro de un disparo de varias).
- **Recortada:** sus caños no usan puntero ni giran. Espacio dispara el izquierdo, D el derecho y F descarga ambos; si descarga los dos, salen en orden de carga (izquierdo y luego derecho). Mientras quede una bala viva, se puede elegir ese caño y no obliga a recargar.
- **Trilladora:** "Ahora" describe el disparo entero: "Un disparo de 3: A + B + C".
- **Recarga de varios turnos:** quien recarga pierde `reload_turns - 1` turnos y el otro los juega seguidos; a quien espera no se le aplican quemaduras, mechas ni pérdida de escudo. Ningún arma la usa desde la Spec 013 (la Trilladora recarga en 1), pero la regla se conserva.
- **El Tahúr** con Recortada, Carabina y Trilladora (no giran) usa el Corte en lugar de su giro (D-168, ver "Spec 015").
- **Botón de recarga (D-145):** el texto sale del coste real que expone el duelo (`Duel:reload_cost()`), no de una frase fija: "[R] Recargar (pierdes el turno)" con 1 turno, "(pierdes N turnos)" con más, "(sigue tu turno)" si es gratis (La Viuda o el Cierre) y "(usa este turno)" en turno caliente. Con los botones de disparo largos de la Recortada sigue "[R] Recargar". Hecho en la Spec 013, tarea 2 (`Text.reload_button`); desde la tarea 4 `Duel:reload_cost()` devuelve `{ hot = true }` en turno caliente y la pantalla lo enseña (tarea 5).

### Armas con identidad (Spec 013, no hecho)

Las reglas leen campos de `src/data/weapons.lua`, nunca el id del arma.

- **Trilladora (D-142; reglas hechas en la tarea 4, pantalla no hecha):** 6 recámaras (2 ráfagas de 3), recarga de 1 turno, `max_hp_mod` -3 (medido en la tarea 12, D-151; la relación de armas sigue en 2 como mucho) y 1 mecha a la vez (`max_fuses` del arma manda sobre el de la Dinamita). La carga inicial de 5 balas deja la recámara 6 vacía.
  - **Calentón** (`overheat`): el turno propio que sigue a un disparo es caliente. En él no se dispara ni se gira: se **recarga** (usa ese turno y no cuesta el siguiente) o se **espera** (`Duel:player_wait()`, termina el turno). Al terminar, el arma vuelve a estar fría. Ritmo: ráfaga, recarga, ráfaga, y el rival siempre tiene su turno para responder. Con 0 balas (o el umbral de La Viuda) la recarga es la única acción.
  - El turno caliente es normal para lo demás: avanzan quemaduras y mechas, se pierde el escudo y se cobra el suceso. Las recargas gratis (La Viuda, Cierre) en turno caliente terminan el turno; el Cierre pendiente se gasta en esa recarga.
  - Eventos `hot` y `wait`, y `reload` con `hot = true`; acción `{ t = "wait" }` en el registro y la repetición. Pantalla: sello "CALIENTE" en la esquina de arriba del tambor de quien tiene el turno caliente (el del rival se ve en tu turno: su turno siguiente es caliente), botones "[Espacio] Esperar (se enfría)" y "[R] Recargar (usa este turno)", ayuda "Caliente: Espacio espera, R recarga.", líneas de registro de `hot`, `wait` y la recarga en caliente, e intención del rival "Caliente: recarga" o "Caliente: espera" (textos en `src/ui/text.lua`).
  - El bot y la IA del rival deciden igual (`Duel.hot_choice`, también para la intención): en turno caliente recargan si pueden y su siguiente ráfaga tendría algún clic (menos balas vivas que `shots_per_fire`, o una recámara vacía o gastada entre las de esa ráfaga); si no, esperan. Con un rival que decide una persona (directo), en turno caliente solo vale recargar; cualquier otra cosa es esperar.
  - Las fotos locales con Trilladora que no caben en 6 recámaras (alguna bala más allá de la recámara 6) se descartan al leerlas.
- **Carabina: Palanca (hipótesis, D-144):** con un arma con `lever`, una vez por turno, G salta la recámara actual sin dispararla (también un hueco). Queda gastada sin efecto hasta la siguiente recarga, cuenta como hueco para la Plata y el Salto de plata, y el turno sigue. Sin bala por delante, la recarga es obligatoria. Mediodía no la prohíbe. El rival y las fotos no la usan. G no choca con otra tecla: con la Carabina no hay giros ni "Cerrar sin girar". Botón "[G] Palanca: saltar Plomo"; evento `lever` y acción en el registro para la repetición. Se mide y se puede limitar (una por recarga) o quitar.
- **Equilibrio:** objetivo: ninguna combinación de personaje y arma debe tener una racha mediana de más del doble que la peor. Tras D-093, el `check.ps1` de 200 partidas mide 3,00 (El Chico con Recortada 9,0 frente a La Viuda con Trilladora 3,0): **fuera de rango**. Es una consecuencia medida de devolver la elección de caño; no se ha aplicado otro ajuste de balance sin decisión del usuario. La medida se revisa en la futura Spec 009. Con `--sim 2000` (Spec 009, D-103) mide 2,75 (El Chico con Trilladora 11,0 frente a La Viuda con Revólver 4,0): sigue **fuera de rango**. Con la Trilladora en -9 de salud (D-140) y los umbrales del bot corregidos (Spec 012, cierre B) mide 2,00 (Juana con Trilladora 14 frente a El Tahúr con Revólver 7): dentro, justo en el límite.

### Spec 014: Trilladora de 9, escala, daño por arma, rarezas y datos (no hecho)

Aprobada el 2026-12-18 (D-156 a D-161). Lo que sigue sustituye lo de arriba en cuanto se construya; hasta entonces vale lo de arriba. Diseño técnico en `.kiro/specs/014-armas-rarezas-y-datos/design.md`.

- **Trilladora de 9 con calentón (D-156) (no hecho):** 9 recámaras en 3 ráfagas de 3. El calentón no cambia: tras cada ráfaga el turno propio siguiente es caliente (esperar, o recargar sin que cueste el siguiente turno), recarga de 1 turno, sin giros y 1 mecha. Una ráfaga es un solo turno: quemaduras, mechas, escudo y suceso avanzan una vez por turno. Sin regla nueva para la ráfaga vacía: con la cartuchera inicial (5 balas) tras la segunda ráfaga no quedan balas y la recarga obligatoria cae en el turno caliente, que para el jugador es perder el turno. El Molinero vuelve a un tambor de 9 e Hilario Hierro a una carga de 9. Cambia solo la capacidad de D-142 (6 a 9).
- **Escala ×2 (D-157) (no hecho):** salud de personajes y rivales, daño, escudo, curación, quemadura, mecha, bonos, curación entre duelos, castigos de salud y `max_hp_mod` se escriben multiplicados por 2 en `src/data/`. No se multiplican los turnos, los topes de mechas ni el mínimo de 1. Los números de este documento siguen en la escala de hoy hasta que se construya.
- **Daño por arma (D-157) (no hecho):** `damage_mod` y `damage_mod_name` en `src/data/weapons.lua`. Se suma a la base de cada impacto de daño directo del arma del tirador, para los dos lados, sin bajar de 1. No toca escudo, curación, quemaduras ni mechas. Trilladora: -1 ("punta fina", provisional; con la escala su Plomo hace 3). Las demás armas, 0 hasta medir.
- **Dibujo de la Trilladora (D-158) (no hecho):** `layout = "gatling"`: nueve cañones en corona en tres grupos de tres, marca común en las tres recámaras de la próxima ráfaga y aspecto propio en turno caliente. La pantalla elige el dibujo por `layout`, no por capacidad. Sustituye D-146 punto 6 y D-147 punto 3.
- **Rarezas (D-159) (no hecho):** `src/data/rarities.lua` con Común 30, Poco común 25, Rara 25 y Legendaria 20 (medidos en la Spec 014 tarea 13, D-164; antes 55 / 28 / 14 / 3). Común: Rebote, Doble, Fuego, Esquiva, Whisky. Poco común: Lazo, Plata. Rara: Punta hueca y las balas de arma (Postas, Cierre, Metralla, Trébol). Legendaria: Dinamita. Plomo y Fogueo, sin rareza. Jefe y Most Wanted usan pesos propios 20 / 20 / 30 / 30 (D-164; antes 30 / 30 / 28 / 12). `weapon_pool` sigue como en D-130 y D-139. El sorteo hace las mismas tiradas que hoy; cambia qué balas salen.
- **Efectos en datos (D-160) (no hecho):** balas, armas, personajes, combos, rivales y rarezas en `src/data/`, con efectos de un catálogo cerrado y un solo intérprete (`src/rules/effects.lua`) llamado desde `duel.lua` en momentos fijos. Los datos eligen efectos y números; un efecto nuevo se programa una vez con su prueba. Los rasgos de personaje son una tabla con tipo y números. Las reglas no nombran ids de balas, armas ni personajes (prueba). Datos validados con mensajes en español. Sin cambio de comportamiento, comprobado con una huella de eventos guardada antes. Guía `docs/COMO-CAMBIAR.md`.

### Spec 015: pulido de partidas y pantalla (no hecho)

Aprobada el 2026-12-19 (D-165 a D-172), a partir de la prueba de un amigo. Lo que sigue sustituye lo de arriba en cuanto se construya; hasta entonces vale lo de arriba. Diseño técnico en `.kiro/specs/015-pulido-partidas-y-pantalla/design.md`. Números provisionales, en `src/data/`.

- **Lazo con Respiro (D-166, D-173; hecho en la tarea 4):** cuando un Lazo convierte en clic un disparo de un lado, ese lado queda suelto: el siguiente Lazo que le llegue antes de su siguiente disparo real solo hace su daño, sin enlazar ("Se suelta: el Lazo no le sujeta"). El respiro acaba cuando ese lado resuelve un disparo que no es clic de Lazo (aunque sea un clic de hueco), recarga o empieza otro duelo. Vale para los dos lados. Un lado nunca pierde por Lazo dos disparos seguidos sin recargar entre ellos. La IA `steady` con un arma de 2 recámaras o menos dispara su última bala viva en lugar de recargar (D-173).
- **Primer turno (D-167; reglas hechas en la tarea 5, pantalla en la tarea 8 (no hecho)):** sigue empezando el jugador. Quien empieza el duelo solo dispara una recámara en su primer turno: la Recortada no descarga doble (un solo caño) y la Trilladora resuelve 1 recámara, avanza el puntero 1 y se calienta igual. Se lee de los campos del arma, no del id; sin tirada nueva. Se anuncia en la carga ("Primer turno: un solo disparo"), en el botón de disparo y en el registro.
- **El Tahúr con Corte (D-168, hecho en la tarea 6; detalles en D-174):** con un arma sin giro (sin giros voluntarios, ni giro al empezar ni al recargar; hoy Recortada, Carabina y Trilladora), una vez por recarga (también la primera carga del duelo), en su turno y antes de disparar, mueve el puntero 1 recámara adelante o atrás sin disparar ni gastar la bala; el turno sigue. Con la Recortada cambia el orden de los caños en su próxima descarga doble. Tecla C. Con el revólver su rasgo no cambia. El texto del rasgo cambia según el arma. Número de usos por recarga: 1, provisional (`no_spin.per_reload` en `characters.lua`). En pantalla, C abre la elección ([1] Atrás, [2] Adelante, C cancela); con la Recortada, C invierte y el botón "Ambos" dice el orden. El rival de las fotos con El Tahúr corta si su recámara actual es un hueco y la de al lado tiene bala (su intención ya lo muestra).
- **La Viuda sin giro (D-169) (no hecho):** su recarga gratis cierra sin girar (el puntero queda en la recámara 1 de su carga, sin gastar giros). Umbral y falta de recarga voluntaria, igual. Texto: "Recarga gratis con 1 bala o ninguna, sin girar; nunca por voluntad".
- **Fogueo en las ofertas (D-170) (no hecho; solo medida):** no cambia ninguna regla. Se mide el Fogueo como Común en una copia temporal y la prueba del usuario pregunta qué quería decir el amigo.
- **Evento de mejora con precio (D-171) (no hecho; mecánica nueva):** evento del camino nuevo ("El armero", nombre provisional) con la misma frecuencia que los de hoy. El jugador elige que todos sus Plomo hagan +2 de daño o que todos sus Fogueo den +2 de escudo hasta el final de la partida, y paga 1 bala de la cartuchera (el Plomo no baja de 4) u 8 de salud máxima; o no coge nada. La mejora se suma a la base del efecto, no a combos ni a bonos. Si el evento repite en la partida, solo da la otra mejora. Se guarda en la partida y en la foto.
- **Rarezas con suelo en jefes (D-172) (no hecho):** primero el balance de balas baja la Dinamita a 2 veces el Plomo por aparición o menos; después se miden pesos más separados (se parte de 45 / 30 / 17 / 8) y la recompensa de jefe y el botín de Most Wanted garantizan al menos una bala Rara o mejor, sin tiradas de más; si no queda Rara en el grupo, no se fuerza.
- **Sin cambio de reglas (no hecho):** la simulación del bot termina siempre y es repetible; la apariencia se guarda por personaje y la pantalla de aspectos dice a quién viste; la fila de recámaras y las balas del rival con Carabina no se dibujan sobre su cartuchera; el piano del Polvorín se apoya en el suelo; el duelo tiene fondo dibujado por código (calle, desierto, vía del tren y jefes), sin animación con "Reducir destellos".
- **Ajustes de pantalla (hecho, Spec 015 tarea 12):** ventana redimensionable y maximizable (el lienzo de 640x360 se escala sin deformar, con bandas negras), pantalla completa sin bordes con F11 y desde Opciones, opción "Píxel exacto" activada por defecto (escala entera), y modo, tamaño, posición y maximizada recordados en el archivo de opciones. El ratón se traduce a coordenadas del lienzo.

### Spec 017: Armería y Horca aleatoria (hechas, `rules_version` 38)

- **Armería (D-196 a D-199, hecha, sin `rules_version`):** botón "[R] Armería" en el letrero de la calle. Tres pestañas que salen de los datos (Balas 15, Armas 4, Combos 6 con la Cuenta larga), rejilla a la izquierda y ficha a la derecha. Solo enseña. Lo no visto sale como "???" con silueta y la pista de cómo se descubre; lo que nombra algo no visto también se tapa.
- **Qué cuenta como visto:** una bala, si está en tu cartuchera, te la ofrecen o la dispara cualquiera de los dos lados (un clic de hueco o de Lazo no cuenta); un arma, si la lleva cualquiera de los dos lados en un duelo; un combo, si salta en un duelo o lo montas en tu carga; la Cuenta larga, al ver Cierre y Plata. Cuenta en todos los modos, también la práctica. Se guarda al acabar el duelo, al terminar la partida y al abandonar. No va en las fotos ni en el registro.
- Teclas de la Armería: 1, 2, 3 o Q, E cambian de pestaña; flechas mueven la marca; Retroceso o Esc vuelven a la calle.
- **Horca aleatoria (D-200 a D-205, hecha, `rules_version` 38):** modo `azar` de `Run`, reglas en `src/rules/draft.lua` y `src/rules/azar.lua`, números en `src/data/azar.lua`. Cada duelo: personajes distintos de los 4 de la selección (el Predicador no sale), arma al azar para los dos (también bloqueada), y salen el doble de balas de las que elige cada lado (revólver 8, Recortada 4, Carabina 10, Trilladora 12; como mucho 2 copias de cada una, por peso de rareza). Cada lado parte de Plomo de base (3, 1, 4 y 4). Elige primero el rival con el bot (`Bot.draft_pick`); el jugador dispara primero. Esc pregunta "¿Abandonar la partida?" y guarda la mejor marca. Cuenta para la Armería, no para la racha PvP, desbloqueos, fotos ni Most Wanted.
- **Medida del modo al azar (bot en los dos lados, `--sim 2000`):** el jugador gana el 64,5 % en total (objetivo 50-60 %), con la Recortada el 84,5 % y con la Trilladora el 44,1 % (objetivo 45-65 %); revólver y Carabina entran. Se probaron `base_share` 0,6 y 0,7 (BITACORA) sin entrar; queda 0,5 con los números de D-202. Pendiente de decidir (ver ESTADO).
### Spec 018: Recortada, bot y herramientas (parte 1 hecha; partes 2 y 3 no hechas)

Aprobada por delegación del usuario el 2026-12-21 (D-209 a D-214). Lo que sigue se marca **(no hecho)** hasta que se construya (hecho en la parte 1: D-209, D-210, D-211); números provisionales, en `src/data/`. Requisitos y diseño en `.kiro/specs/018-recortada-bot-y-herramientas/`.

- **Recortada con descarga doble en el primer turno (D-209) (hecho):** `first_turn_free = true` en `src/data/weapons.lua` (`shotgun`): la Recortada deja de sufrir el límite del primer turno (D-167) y descarga los dos caños desde el turno 1, como la Trilladora (D-208). Su freno sigue siendo la recarga obligatoria tras la descarga doble, en la que el rival juega. La carga, el botón y el registro ya no anuncian "un solo disparo" con ella. `rules_version` 40.
- **Combo Dos tiempos de la Recortada (D-210) (hecho):** se conserva la variante de Mecha corta (`volley_only`, solo en descarga doble). Combo propio nuevo (`own.shotgun = "dos_tiempos"`): un Fogueo en el último caño cargado da escudo al tirador cuando la Recortada recarga (efecto de combo nuevo `shield_on_reload { amount }`, resuelto al recargar como `on_reload`; `amount` 4, una vez por recarga). Premia el ciclo descargar → recargar que la Recortada repite 2,6 a 4,1 veces por duelo. Ningún combo suma daño (es escudo). El Fogueo tiene que estar disparado en el último caño al recargar: recargar sin dispararlo no da escudo. Hoy el bot no lo monta (0,0 % en `--sim`). `rules_version` 41.
- **Números de la Recortada (D-211) (hecho: se queda `max_hp_mod` -4; ver D-215):** `max_hp_mod` -4 (hoy), con palanca de reserva -6 si la relación de armas pasa de 2,0 o el tope PvP del 10 % por la Recortada; `damage_mod` 0. Objetivos con `--sim 2000`: relación de armas ≤ 2,0; ningún jugable pasa el tope PvP del 10 % por la Recortada; duelo 1 ≤ 99 %. El Predicador con Recortada se mide como informativo (sigue bloqueado).
- **Modo "Al azar": quién dispara primero (D-212, resuelve D-207) (hecho con D-215):** palanca por arma `first_shooter` en `src/data/azar.lua` (`shotgun = "rival"`; el resto, el jugador). Solo afecta al modo "Al azar". Objetivo `--sim 2000`: Recortada 45-65 %, total 50-60 %. Con el rival descargando también los dos caños (D-215), `--sim 300`: Recortada 46,7 % con `shotgun = "rival"` frente a 68,7 % sin él; total 54,6 %. Encendido. `rules_version` 42.
- **Bot fiable (D-213, D-216) (hecho, medido con `--sim 300`):** `src/rules/bot.lua` valora la Esquiva (según el mayor golpe que podría recibir), el Whisky (según la salud perdida) y el Lazo (por negar el próximo golpe) al cargar y al elegir recompensa, con los números de `src/data/bot.lua`; el calentón de la Trilladora se juega como el rival (`Duel.hot_choice`) y el aviso `Bot no fiable` lo da el informe si la mediana del bot queda bajo la del aleatorio. No es balance del juego: es la heurística del bot; el rival, la intención y las fotos no la leen. Sin `rules_version`.
- **Herramientas y estado (D-214) (no hecho):** `tools/check.ps1` con comprobación rápida `-Rapido` (pruebas, huella y arranques con captura, sin la simulación de 2000 partidas) y la completa por defecto sin cambios; documentado en `AGENTS.md` y `COMO-CAMBIAR.md`. `ESTADO.md` en una pantalla (fase, qué falta, riesgos, pendiente del usuario), con el historial largo movido a `BITACORA.md` sin perder nada. Sin `rules_version`.

### Spec 016: reglas y balance (hecho, `rules_version` 34)

Aprobada por el usuario el 2026-12-21 (D-180 a D-188) y construida en las tareas 1 a 9 (D-189 a D-192; propuestas pendientes en D-193). Lo que sigue es lo construido y sustituye lo de arriba. Las tablas de arriba no se han puesto al día con la escala ×2 de la Spec 014 (tarea 6): los números de esta sección son los del código, en `src/data/`. Requisitos y diseño en `.kiro/specs/016-reglas-y-balance/`. Medida final y fuera de rango en `BITACORA.md`.

- **Plomo a 3 (hecho, `rules_version` 28):** 3 de daño (antes 4), para los dos lados; 2 con la Trilladora. Rompe la escala par de D-177; `test_escala.lua` lo lista como excepción.
- **El Armero +1 (hecho, v28):** Plomo +1 de daño o Fogueo +1 de escudo (antes +2), mismo precio: 1 bala de la cartuchera que se pierde, u 8 de salud máxima para siempre. El texto dice qué se paga.
- **Saloon con una bala (hecho, v29):** "Pagar 4" da +3 (antes +2) a una sola bala que se elige en la cartuchera. La marca "+3" sale en la cartuchera y en la primera recámara de la carga cerrada con esa bala; dura el duelo, también tras recargar (R3.4; la carga trabaja por tipos y no cambió de formato).
- **Doble cuenta como dos disparos (hecho, v30, D-183):** cuenta 2 para la Plata. El Rebote y el Saloon van solo al primer impacto; el primer turno y el Lazo la ven como una recámara.
- **Plata por disparo (hecho, v30, D-184):** 2 de daño, +1 por cada impacto de daño directo desde la última recarga (la Doble cuenta 2), tope +4. Fogueo, Esquiva, Whisky, Dinamita y los clics no cuentan. Sustituye al +2 por hueco.
- **Cierre a 1 (hecho, v31, D-185):** 1 de daño y su recarga gratis. Combos: **Cuenta larga** (su recarga gratis no reinicia la cuenta de la Plata) y **Traca** (Dinamita justo antes del Cierre: su mecha estalla al recargar; si esa Dinamita tiene Mecha corta, gana la Mecha corta). El bot lo carga el último en armas no circulares.
- **Juana y el Barril (hecho, v32, D-186):** su Plomo le da Barril +1, un escudo que dura entre turnos, se pierde entero al recargar y no tiene tope. Su Fogueo hace además 1 de daño. Solo el Barril dura; los demás escudos, como antes.
- **Trilladora con más balas (hecho, v33, D-187 y D-189):** empieza con 8 balas (3 Plomo más, `start_extra`) y su cartuchera llega a 13 (`bandolier_max_mod` 3). Medidas con 7, 8 y 9; ninguna cumple R8.6 (ver `BITACORA.md`).
- **Rebalanceo (hecho, v34, D-190 a D-192):** salud de El Chico, La Viuda, Juana y El Predicador 36 (El Tahúr se queda en 42); Carabina con `max_hp_mod` -4; tramo 1 y tramo 2 de rivales con 24; El Capitán 44; El Juez 40. Quedan fuera de rango la relación de armas (3,00), el desbloqueo de la Trilladora (6,2 %), el tope PvP de El Predicador con Carabina (14,6 %), La Viuda con Trilladora (81,1 % en el duelo 1) y parte de la curva R5.2. Propuestas en D-193.
- **Línea "Ahora" (hecho, sin `rules_version`):** cada marca de mejora va junto a su bala ("Plomo (+1) + Fogueo + Plomo (+1)").

### El arma del rival

Cada lado del duelo tiene arma propia (D-095). Cada rival diseñado lleva el arma de `src/data/rivals.lua` (revólver, salvo La Riflera y La Correcaminos con Carabina y El Molinero con Trilladora; ver "Rivales"), con su tambor fijo; el arma del jugador no recorta ni rellena su carga. Las fotos de La Horca conservan su arma, carga y rasgo de personaje. Las fotos locales antiguas sin versión se descartan al leerlas, porque no pueden representar fielmente su arma y rasgo.

## El duelo

Por turnos. Empieza el jugador. Spec 015 (D-167, tarea 5): quien empieza el duelo solo dispara una recámara en su primer turno (`first_turn_limit` en `src/data/run.lua`; ver "Spec 015").

**Inicio de cada turno:** se aplican quemaduras y mechas del que va a actuar; después pierde su escudo (D-010). Se puede morir antes de recargar.

**Turno del jugador.** Ve su tambor entero, con la recámara actual y las dos siguientes resaltadas, y el contador "Balas: N de M". Elige:
- **Disparar** (Espacio): se resuelve la bala actual (o las del disparo), la recámara queda gastada y el puntero avanza. Termina su turno.
- **Girar** (G, D-031): gasta un giro y el puntero va a una recámara al azar. Después debe disparar, recargar o volver a girar si le quedan giros.
- **Recargar** (R, D-031): ver "Recargar". Termina su turno sin disparo.

**Recarga obligatoria:** si al empezar su turno no le queda ninguna bala sin gastar (en armas no circulares, por delante del puntero), la única acción permitida es Recargar.

**Turno del rival.** Dispara su recámara actual. El jugador ve la bala actual y la siguiente del rival (su intención) y su contador de balas.

**Fin:** quien llega a 0 de salud pierde. Si ambos llegan a 0 en la misma resolución, gana el jugador.

**Escudo:** absorbe daño antes que la salud.

## Recargar

- Se puede en tu turno con cualquier estado del tambor (incluso lleno, para reordenar) y también después de girar. Cuesta el turno (o más, según el arma).
- Abre la pantalla de carga con todas las balas de la cartuchera. El tambor aparece con la última carga cerrada. La carga debe llevar al menos una bala; una carga no válida se rechaza sin cambiar nada.
- La pantalla de recarga muestra también la salud, el escudo, las mechas y la intención del rival. "Cerrar y girar" sin tocar nada recarga lo mismo.
- Al cerrar, el tambor gira si el arma gira tras recargar, sin gastar giros voluntarios. Los giros voluntarios no se recuperan (salvo con el Trébol, ver "Balas de arma").
- **Cerrar sin girar (D-128, D-137):** con un arma que gira al recargar, el jugador puede gastar `hold_spin_cost` giros voluntarios (1, en `src/data/weapons.lua`) para no girar: el puntero queda en la recámara 1 de su carga. Hace falta tener ese giro; con Mediodía no se puede. Vale también en la recarga gratis de La Viuda y, con El Tahúr, sustituye a su elección. El rival no lo usa. Pantalla: "[Espacio] Cerrar y girar" y "[G] Cerrar sin girar (gasta 1 giro): empiezas en la recámara 1". El bot cierra sin girar si le queda un giro y su recámara 1 tiene su mejor bala.
- **Vistazo (hipótesis, no hecho, D-129, Spec 012 tarea 11):** cada giro voluntario descubriría una recámara más del rival tras su "Después" durante el resto del duelo (`reveal_per_spin` 1). Aplazado hasta después de la prueba del usuario de la Spec 012 (tarea 16); se puede quitar.
- Se conservan a través de la recarga: el bonus de Rebote, las quemaduras y las mechas.
- La última carga cerrada es la carga propuesta del duelo siguiente.

## Recarga del rival

- Cada rival declara un comportamiento. `fixed` dispara y solo recarga cuando no le queda bala; `steady` recarga antes de gastar su última bala viva (con 2 recámaras o menos la dispara, D-173); `tactical`, además, gira si apunta a una recámara vacía o gastada y todavía puede girar, y recarga si su bala actual sería absorbida por el escudo.
- La intención y el turno real usan esa misma decisión: antes de que ocurra se anuncia "Recarga" o "Gira". Ambos eventos dejan línea en el registro.
- Al recargar, recupera su propia última carga completa, sin añadir vacías, y gira solo si su arma gira. Cada rival diseñado tiene su nivel en `src/data/rivals.lua` (ver "Rivales").
- Intención: cuando su bala actual es la última, "Después" dice **Recarga**; cuando le toca recargar, "Intención" dice **Recarga**.

## Balas (11)

| Bala | Efecto al disparar |
| --- | --- |
| Plomo | 2 de daño en esta tabla (3 en el código desde la Spec 016, D-180; 2 con la Trilladora) |
| Fogueo | 0 de daño. Ganas 3 de escudo |
| Rebote | 1 de daño. Tu siguiente disparo con daño hace +2 |
| Doble | Dos impactos de 1 de daño (el escudo se aplica a cada uno) |
| Fuego | 1 de daño. El rival se quema: 1 de daño al inicio de sus 2 próximos turnos. Una segunda bala de Fuego suma sus 2 turnos a los que quedan, hasta 4 (D-152) |
| Dinamita | Enciende una mecha: 5 de daño al rival al inicio de tu turno dentro de 2 turnos tuyos. Como mucho 2 mechas tuyas encendidas a la vez: con 2, la siguiente Dinamita no prende (D-100) |
| Punta hueca | 4 de daño si el rival no tiene escudo, 1 si lo tiene |
| Plata | 2 de daño, +1 por cada impacto de daño directo desde tu última recarga (la Doble cuenta 2; no cuentan Fogueo, Esquiva, Whisky, Dinamita ni los clics). Tope +4 (Spec 016, D-184; antes +3 por recámara vacía, D-030) |
| Esquiva | No dispara. El siguiente daño que recibas en el duelo (disparo, quemadura o mecha) queda anulado; no se acumula (D-048) |
| Whisky | No dispara. Curas 2, sin pasar del máximo |
| Lazo | 1 de daño. El siguiente disparo del rival es un clic y su recámara queda gastada. Spec 015 (D-166): si ese lado ya quedó suelto por un Lazo, el siguiente Lazo solo hace su daño (Respiro) |
| (vacía o gastada) | Clic. No pasa nada |

- Orden de cálculo del daño: base, más bonificaciones (Rebote, personaje, Saloon), menos escudo, a la salud. Casos límite en D-009 a D-011 y D-048.
- `letter` y `color` de `src/data/bullets.lua` están reservados, sin uso (D-090).
- **Sin bonus planos (regla del usuario, Spec 012):** combos, recarga y giro no suman "+N de daño". Dan estados, impactos o disparos extra, anulan, mueven el puntero, cambian el tiempo o dan información.

### Combos por posición (3, D-127, D-134 a D-136)

Un combo es una pareja de recámaras vecinas en el orden de disparo. "Justo antes" es la recámara anterior en ese orden: en el revólver y la Trilladora la anterior a la 1 es la última; en la Carabina la 1 no tiene anterior; en la Recortada el caño izquierdo va antes que el derecho. Como la pareja está dentro del tambor, funciona con cualquier giro. Se comprueba al resolver la bala que lo activa, mirando lo que está cargado en la vecina aunque esté gastada; para el Salto de plata la vecina tiene que ser un hueco (vacía o gastada) en ese momento. Datos en `src/data/combos.lua`.

| Combo | Pareja | Efecto |
| --- | --- | --- |
| Mecha corta | Fuego justo antes de Dinamita | La mecha de esa Dinamita estalla en 1 turno tuyo en vez de 2 |
| Nudo | Lazo justo antes de Punta hueca | Antes del impacto, el escudo del rival pasa a 0; la Punta hueca hace su daño sin escudo. Sin escudo no hace nada; la Esquiva sigue anulando |
| Salto de plata | Plata justo antes de un hueco | Al terminar el disparo, el puntero salta los huecos seguidos hasta la siguiente bala viva. En un arma no circular sin balas por delante pasa del final (recarga obligatoria); en la Recortada no hace nada |

- Valen para los dos lados, también para rivales y fotos (El Dinamitero y El Juez ya llevan Fuego antes de Dinamita). Con El Chico se comprueba en cada resolución de la recámara 1; en la Trilladora, por recámara, y el salto al terminar el disparo entero. El tope de 2 mechas sigue.
- La intención del rival marca el combo y tiene en cuenta el salto del puntero; con Tormenta no se ve. Pantalla: marca (cordón con chispa) entre las dos recámaras en la carga y en el duelo, línea del combo en la descripción de la bala, texto flotante y registro al activarse, y "(Nudo)", "(Mecha corta)" o "(Salto)" en "Ahora", "Luego" e "Intención".

### Combos por arma (D-141; reglas, intención y bot hechos en la Spec 013 tarea 6; pantalla no hecha)

Los combos de arriba valen en todas las armas. Cada arma puede quitar o cambiar uno y tener como mucho uno propio, declarado en `src/data/combos.lua` (`weapons` en cada combo y `own` por arma). Ninguno suma daño. Valen para los dos lados: los rivales y las fotos usan los de su arma, y la intención, el cordón y el bot solo cuentan los que valen con el arma de ese lado. El cordón y los textos de las variantes son de la tarea 7 (hoy la pantalla aún dibuja los combos de la base).

Detalles de las reglas (D-148): la Mecha corta de la Trilladora solo sale si el blanco está quemado con menos de 3 turnos (con 3 no cambia nada y no hay combo). En la Recortada vale en cualquier orden dentro de la descarga doble. La Cuenta atrás solo sale si la mecha prende (por debajo del tope); si la misma Dinamita tiene además la Mecha corta, gana la Mecha corta. Al recargar, la mecha marcada estalla antes de cerrar la carga; si el rival cae, el duelo acaba ahí. El Salto de plata quitado en la Recortada no cuenta para el límite de un combo cambiado por arma: ya no hacía nada.

| Arma | Cambio | Efecto |
| --- | --- | --- |
| Trilladora | Mecha corta cambiada | No acelera la mecha. Si el blanco está quemado al resolver la Dinamita, su quemadura pasa a durar 3 turnos (se fija, no se suma). Texto: "Mecha corta: la quemadura dura 3 turnos." |
| Recortada | Mecha corta cambiada | Solo vale si el Fuego y la Dinamita salen en la misma descarga doble (F). Texto: "Mecha corta: solo en descarga doble." |
| Recortada | Salto de plata quitado | Ya no hacía nada; se declara quitado |
| Carabina | Combo propio: Cuenta atrás | Una Dinamita disparada desde la última recámara cargada de la fila marca su mecha. Cuando su tirador recarga, esa mecha estalla en ese momento con su daño normal. Si estalla antes por sus turnos, no pasa nada más. Cuenta para el tope de mechas. Se marca en la recámara; texto "Cuenta atrás: estalla al recargar." |

### Balas de arma (4, D-130, D-138, D-139)

Cada arma tiene una bala que solo sale en sus recompensas (`weapon_pool` en `src/data/run.lua`, sumado a `reward_pool`); no sale en el vendedor ni en la diligencia ni con otra arma. Las reglas la resuelven igual en cualquier tambor. Sprite e icono en código con la paleta.

| Arma | Bala | Efecto |
| --- | --- | --- |
| Recortada | Postas | 1 impacto de 1. En una descarga de los dos caños (F), 3 impactos de 1 (el escudo se aplica a cada uno) |
| Carabina | Cierre | 1 de daño. Si al dispararla no queda ninguna bala viva por delante, tu siguiente recarga no te cuesta el turno (no se acumula; con La Viuda no añade nada) |
| Trilladora | Metralla | 1 de daño. Si las 3 recámaras de su ráfaga hacen daño (tras escudo y Esquiva), el rival queda quemado 2 turnos |
| Revólver | Trébol | 2 de daño. Si dispara justo tras tu giro voluntario de este turno, recuperas ese giro (el giro de recarga no cuenta) |

## Personajes (5; 4 en la selección)

En la selección: El Chico, El Tahúr, La Viuda y Juana Desastre (D-074). El Predicador está en `locked`: no sale en la selección ni en el desafío, sí en la simulación. Cómo se desbloquea está **sin decidir**.

Todos empiezan con la misma cartuchera, Plomo x4 y Fogueo, cargada como Plomo, Plomo, Fogueo, Plomo, Plomo y la recámara 6 vacía, sin reserva (D-123). El Plomo es fijo: no sale al descartar ni al cambiar en la recompensa, el vendedor o la diligencia; solo lo quita el Enterrador, que no deja la cartuchera por debajo de 4.
| Personaje | Salud | Regla propia |
| --- | --- | --- |
| El Chico | 20 | La recámara 1 dispara dos veces seguidas |
| El Tahúr | 21 | En cada giro ve dos resultados al azar y elige uno |
| La Viuda | 19 | Su recarga es obligatoria con 1 bala viva o ninguna y no le cuesta el turno; no puede recargar por voluntad (D-125, D-131) |
| Juana Desastre | 19 | Su Plomo le da Barril +1 (escudo que dura entre turnos, sin tope, se pierde al recargar) y su Fogueo hace 1 de daño además de su escudo (Spec 016, D-186) |
| El Predicador (bloqueado) | 19 | Repetir la bala del disparo anterior le suma +1 |

La salud máxima en la partida es la del personaje más el `max_hp_mod` del arma. Spec 016 (D-190), en la escala del código: El Chico, La Viuda, Juana y El Predicador con 36; El Tahúr con 42 (esta tabla tiene la escala anterior).

- **El Chico:** la recámara 1 resuelve dos veces y después queda gastada; si está gastada, un solo clic.
- **El Tahúr:** al girar ve dos resultados distintos y elige uno, en todos los giros (al empezar, tras recargar y voluntarios). Solo los voluntarios gastan giro (D-011). Spec 015 (D-168): con un arma sin giro (Recortada, Carabina, Trilladora) su rasgo pasa a ser el Corte (ver "Spec 015").
- **La Viuda:** cuando su recarga es obligatoria, tras recargar y girar sigue su turno. Sin recarga voluntaria: el botón no aparece.
- **La Viuda, rasgo (D-125, D-131, D-140):** su recarga es obligatoria cuando al empezar su turno le quedan `forced_reload_at` balas vivas o menos (1, en `src/data/characters.lua`; en armas no circulares, por delante del puntero), con tope `capacidad - 2` (con la Recortada queda en 0). Vale una vez por turno. La bala viva vuelve a la cartuchera. Texto del rasgo: "Recarga gratis con 1 bala o ninguna; nunca por voluntad"; cartel "ÚLTIMA BALA: RECARGA". La reserva (salud 22 con umbral 0) se midió y se descartó (D-140).
- **La Viuda con armas no circulares (D-143, Spec 013 tarea 3):** con la Carabina y la Recortada el umbral es 0: solo recarga gratis sin ninguna bala por delante. Con umbral 1 en la Carabina, la última bala de cada fila volvía a la cartuchera sin dispararse y el Cierre nunca le funcionaba. Texto del rasgo con esas armas: "Recarga gratis sin balas; nunca por voluntad".
- **La Viuda, recarga sin giro (D-169) (no hecho):** Spec 015, ver "Spec 015". Su recarga gratis cierra sin girar y el puntero queda en la recámara 1 de su carga; el umbral y la ausencia de recarga voluntaria no cambian.
- **Juana Desastre:** el extra no recibe Rebote, cadena ni Saloon; lo paran el escudo y la Esquiva; no se hace si el rival ya cayó (D-074).
- **El Predicador:** misma bala que en su disparo anterior = +1 a su número (daño; escudo en Fogueo; en Doble, al primer impacto), sin acumular. La rompen un clic, una bala distinta o una recarga; girar no.
- Cada rasgo emite un evento propio y el registro lo muestra.

## Rivales (13)

Datos en `src/data/rivals.lua` (D-047, D-096 a D-101, D-123). Cada rival lleva su arma, su nivel de IA y su tambor fijo. Niveles: `fixed` dispara y solo recarga cuando no le queda bala; `steady` recarga antes de gastar su última bala viva (con 2 recámaras o menos la dispara, D-173); `tactical`, además, gira si apunta a un hueco y puede girar, y recarga si su bala actual la absorbería el escudo (ver "Recarga del rival").

| Rival | Salud base | Arma | IA | Tambor (fijo) | Dónde sale |
| --- | --- | --- | --- | --- | --- |
| El Cobrador | 24 | Revólver | `fixed` | Fogueo, Plomo, Plomo, Plomo, Fogueo, Plomo | Tramo 1 |
| El Farolero | 24 | Revólver | `fixed` | Doble, Plomo, Fogueo, Plomo, Plomo, Plomo | Tramo 1 |
| El Brasero | 24 | Revólver | `steady` | Fuego, Plomo, Fuego, Plomo, Fogueo, Plomo | Tramo 1 |
| El Trampero | 24 | Revólver | `steady` | Lazo, Punta hueca, Plomo, Plomo, Fogueo, Plomo | Tramo 1 |
| El Campanero | 24 | Revólver | `steady` | Rebote, Punta hueca, Plomo, Plomo, Fogueo, Plomo | Tramo 2 |
| El Dinamitero | 24 | Revólver | `steady` | Fuego, Dinamita, Plomo, Fuego, Plomo, Fogueo | Tramo 2 |
| El Parejero | 24 | Revólver | `steady` | Lazo, Plomo, Plomo, Doble, Plomo, Fogueo | Tramo 2 |
| La Riflera | 24 | Carabina | `steady` | Plomo, Plomo, Doble, Rebote, Plomo, Plomo, Fogueo, Plomo | Tramo 2 |
| El Ventajista | 20 | Revólver | `tactical` | Fogueo, Plata, Plomo, Rebote, Punta hueca, Plomo | Tramo 3 |
| La Correcaminos | 20 | Carabina | `tactical` | Rebote, Punta hueca, Plomo, Fuego, Plomo, Doble, Fogueo, Plomo | Tramo 3 |
| El Molinero | 40 | Trilladora | `tactical` | Plomo, Rebote, Punta hueca, Fuego, Plomo, Doble, Plomo, Fogueo, Plomo | Tramo 3 |
| El Capitán del Riel (jefe) | 40 | Revólver | `steady` | Dinamita, Rebote, Punta hueca, Plomo, Doble, Plomo | Duelos 5, 15, 25... con Mediodía |
| El Juez (jefe) | 36 | Revólver | `tactical` | Lazo, Fuego, Dinamita, Rebote, Punta hueca, Plata | Duelos 10, 20, 30... con Emboscada |

- **Tramos:** 1, duelos 1 a 3; 2, duelos 4 a 7; 3, del 8 en adelante. En cada duelo sale uno del tramo al azar, sin repetir el anterior y, salvo en La Horca, sin repetir ninguno del tramo hasta haberlos visto todos.
- **Jefes:** cada 5 duelos, por turno (sin azar). Su recompensa ofrece 4 balas. Tras un jefe no hay evento.
- **Escalado.** Desde el segundo duelo, los rivales y jefes ganan 2 de salud cada dos duelos. En los duelos 2 y 3 se suman 2, en el 4 y el 5 se suman 4 y en el 10 se suman 10. Entre duelos se recuperan hasta 24 puntos de salud y tras vencer a un jefe se recupera toda la salud.
- **Rivales históricos:** El Forastero, El Buscador, El Cuatrero, El Matón, La Cazadora y El Coronel siguen en `src/data/rivals.lua` porque la práctica, los trofeos y las partidas guardadas pueden nombrarlos. No salen en los tramos.
- El Trampero, El Parejero y El Juez llevan Lazo. Ningún rival lleva Esquiva ni Whisky.
- **El Molinero con la Trilladora de la Spec 013 (D-142, hecho en la tarea 4 salvo su salud):** su tambor pasa a 6 balas, Plomo, Rebote, Punta hueca | Fuego, Plomo, Doble (dos ráfagas que se distinguen en la intención). Usa el calentón como el jugador. Su salud pasa de 8 a 15 (Spec 013 tarea 12, D-151): con el tambor de 6 frenaba mucho menos el tramo 3, y con 15 la curva del revólver en el duelo 10 y en El Juez vuelve a la del 2026-12-18. Hilario Hierro, el pistolero del pueblo con Trilladora, tiene una carga de 6 (sale sola de su cartuchera).
- **Curva:** medida con el bot y el revólver (`--sim 2000`, D-100): pasan el jefe 1 entre el 40 % y el 72 % según el personaje, llegan al duelo 10 entre el 14 % y el 34 %, y vencen a El Juez entre el 6 % y el 21 %. Objetivos de la Spec 009 R5.2.

## Condiciones del duelo (3)

Desde el duelo 2, un duelo que no es de jefe trae condición con probabilidad 1 de 3, y seguro si los 3 duelos normales anteriores no la traían; entre las posibles sale antes la que menos ha salido (D-154). Los jefes traen siempre la suya. Dos duelos seguidos nunca tienen la misma condición: el duelo anterior a un jefe no saca la del jefe (D-099). Afectan a los dos por igual (D-049).

| Condición | Efecto |
| --- | --- |
| Emboscada | Al empezar el duelo, una recámara cargada al azar de cada uno queda gastada sin efecto. La bala vuelve al recargar (D-033) |
| Mediodía | No hay giros voluntarios. Los giros al empezar y tras recargar se hacen igual |
| Tormenta de arena | No se ve la intención del rival (solo pantalla y bot; no cambia reglas) |

- Se anuncia en la carga ("condición del duelo") y se ve durante el duelo con su icono y una frase.

## Sucesos del duelo (4, D-126, D-132, D-133)

Desde el duelo 3 (`from_duel`), en duelos sin jefe y sin condición, con probabilidad 1 de 2 (`chance`) sale como mucho un suceso. Nunca en el duelo 1, con jefes, en práctica ni con condición. Sale en `camino`, `pve`, `daily` y `pvp`. Datos en `src/data/incidents.lua`.

- **Azar:** con el generador del duelo en `Duel.new`, tras los giros iniciales: si hay suceso, cuál (uniforme) y en qué turno del jugador se avisa (del 2 al 4).
- **Aviso:** al empezar ese turno del jugador, después de quemaduras, mechas y pérdida de escudo, cartel "SUCESO" con su frase y "Al rival le pasa lo mismo". Afecta a los dos. Cada lado paga al empezar su turno siguiente (primero el jugador, después el rival), así que los dos tienen un turno para reaccionar. Si el duelo acaba antes, no se paga. A quien espera una recarga de varios turnos se le cobra en su siguiente turno real.
- **Pago con bala:** balas vivas del propio tambor del tipo pedido; se gastan las que dispararían más tarde desde el puntero (en la Recortada, el caño derecho antes). La recámara queda gastada sin efecto y el puntero no se mueve.
- **Castigo:** quien no tiene balas válidas paga el castigo; quien las tiene elige ([1] bala, [2] castigo). La pérdida de salud no es daño: no la paran escudo ni Esquiva y nunca baja de 1. La quemadura del granero es una quemadura normal.
- **Rival y bot:** el rival paga con bala si puede. El bot paga con castigo solo si su salud es mayor que el triple del castigo y la bala que perdería no es Plomo ni Fogueo.

| Suceso | Paga con | Si no |
| --- | --- | --- |
| Bandidos en la cresta | 1 Plomo | 4 de salud |
| Estampida | 1 Fogueo | 3 de salud |
| Fuego en el granero | 1 bala que no sea Plomo | Quemado 2 turnos |
| Cazarrecompensas | 2 balas cualesquiera | 4 de salud |

## Eventos del camino (4)

Tras ganar un duelo que no es de jefe, y tras la curación, hay evento antes de la recompensa: seguro cada 2 victorias contra rivales que no son jefe (con jefes en 5 y 10, tras los duelos 2, 4, 7, 9, 12, 14...) y un 25 % en las demás (D-099). Tras un jefe, nunca. Sale uno al azar, sin repetir el anterior. Cada evento es una pantalla con una frase, sus opciones y "Seguir" (Espacio) (D-050, D-053).

| Evento | Opciones |
| --- | --- |
| Vendedor ambulante | Ofrece 4 balas. Cambias hasta 2 de tu cartuchera por 2 suyas, o nada |
| Diligencia | Trae 3 balas. Coges 1, o la asaltas: pierdes 3 de salud (sin bajar de 1) y te quedas las 3 |
| Saloon | Curas 3, o pagas 4 de salud para que una bala que elijas haga +3 en el duelo siguiente (Spec 016, D-182; antes +2 a todas las de su tipo; Esquiva no se puede elegir) |
| Enterrador | Quitas una bala de tu cartuchera para siempre (también un Plomo), o no. La cartuchera nunca baja de 4 |

- En recompensa y eventos, el número de las balas que ya están en el tambor sale gris y subrayado.

## Recompensa

Tras ganar un duelo: 3 balas distintas al azar del grupo Rebote, Doble, Fuego, Dinamita, Punta hueca, Plata, Esquiva, Whisky y Lazo (`reward_pool`). Tras un jefe, 4. Tras un Most Wanted de La Horca, 4. Eliges una (a la cartuchera) o pasas. El grupo suma la bala propia del arma de la partida (`weapon_pool`, ver "Balas de arma"); el vendedor y la diligencia no (D-139).

## Mejor racha, números y trofeos

- **Guardado** (`best.txt`, versión 5 desde la Spec 017: añade lo visto en la Armería, `seenbullet.<id>=1`, `seenweapon.<id>=1` y `seencombo.<id>=1`, y `azar.best`; las versiones 1 a 4 se leen y migran con todo visto salvo las armas aún bloqueadas, D-199; descripción de la versión 3 que sigue: con `love.filesystem`): mejor racha por personaje, desbloqueos, aspectos equipados, nombre, opciones distintas de su valor por defecto, estadísticas, mejor racha PvP y desafío del día. Lee las versiones 1 y 2 y migra al guardar. Un archivo dañado se ignora sin error. **Versión nueva (no hecho, Spec 013 R6.1):** guarda el último personaje y arma elegidos (la selección abre con ellos; un arma bloqueada vuelve al revólver) y lo equipado por personaje (`equipped.<personaje>.<capa>`); al migrar, lo equipado en común pasa a todos los personajes. El silencio de M y N va aparte, en `prefs.txt` (D-070, D-081). Las fotos, en `photos.txt`.
- **Piano** (Tus números, partitura): partidas, jefes vencidos, mejor bala (más daño total), rival que más te ha ganado y mejor racha por personaje y arma. Cuentan la racha PvE y el desafío del día (D-084).
- **Pared de trofeos:** un cartel por jefe ("CAZADO" con veces, o "SE BUSCA" sin vencer) y los aspectos por capa, con lo que piden los que faltan.

## La calle y los dos saloones

La calle del pueblo al atardecer, en pixel art con la paleta de cartel, dibujada con rectángulos en código. Dos fachadas: **El Polvorín** (la racha, luz cálida, bomba en el tejado) y **La Horca** (PvP, más oscura, horca en el tejado y 4 carteles de "Se busca" con las mejores fotos; placa "Del pueblo" o "Pueblo" cuando son pistoleros de prueba). Tu pistolero equipado camina hasta la puerta elegida y las puertas batientes se abren con sonido sintetizado.

### Opciones

Se guardan al momento y se aplican al arrancar. La escala no cambia el lienzo de 640x360.

| Grupo | Opciones |
| --- | --- |
| Vídeo | Pantalla completa, escala x1 a x4, sincronía vertical |
| Audio | Volumen general, música y efectos (de 10 en 10) |
| Juego | Velocidad de animación (normal, rápida = x1,75), sacudida de pantalla (0 a 100 %), ayudas en pantalla (hoy solo la barra de ayuda de la calle) |
| Accesibilidad | Reducir destellos (al 30 %) |
| Controles | Lista de teclas, solo consulta |

No hecho: "texto más grande" (D-081) y reasignar teclas.

### El Polvorín

| Zona (tecla) | Qué hace |
| --- | --- |
| Barra (1) | El Camino (`camino`): la partida normal, 10 duelos con final (D-122) |
| Ruleta (2) | La Racha (`pve`): duelos sin fin hasta perder |
| Piano (3) | Tus números, en una partitura (antes pizarra, D-122) |
| Tablón (4) | Desafío del día (`daily`), sin conexión. Subir la puntuación a una tabla es del hito 6 **(no hecho)** |
| Mesa (5) | Práctica (`practice`) |
| Pared (6) | Trofeos |

Retroceso vuelve a la calle.

### La Horca (PvP con fotos)

- **Fotos:** al ganar un duelo en `pve`, `pvp` o `daily` se guarda tu nombre (o "Forastero"), personaje, arma, aspecto, cartuchera, carga y racha (`run:to_data()`, `photos.txt`, hasta 200; las más antiguas se descartan). Hay además 20 **pistoleros del pueblo** de prueba (`src/data/townsfolk.lua`, rachas 0 a 16) marcados como tales para no engañar a nadie. Los de racha 9 o más llevan una carga mejorada con balas de su cartuchera, como la tendría un jugador a esa altura (D-102).
- **Nombre:** la primera vez se pide (3 a 16 caracteres: letras, también con tilde y ñ, números y espacios).
- **Mesas:** 4 a 6 pistoleros con nombre, personaje, arma, racha y recompensa, emparejados con tu racha (siempre el más cercano por encima y por debajo si existen). "Renovar" (R) cambia la sala y espera 15 s.
- **Muro de "Se busca"** (W): las 10 fotos de más racha. Son los Most Wanted: ganarles da 4 balas de recompensa.
- **Ficha:** personaje, arma, racha y las 2 primeras recámaras. Intro = Retar.
- **Retar:** selección en modo PvP, carga normal con tu cartuchera y duelo. La máquina dispara la foto con el bot del rival y su carga guardada, con la salud de su personaje y arma, sin jefe ni condición.
- **Racha PvP** (D-077, D-087): separada de la PvE. Tras ganar y elegir recompensa se vuelve a La Horca con la racha en curso y se elige el siguiente reto. Retroceso dos veces deja la racha. Perder la termina. Solo guarda su mejor marca (`pvp.best`): no toca la mejor racha del personaje, la pizarra ni los desbloqueos.
- **Limitación conocida:** con armas de fila las rachas PvP del bot llegan al tope de 50 (B3 de la auditoría, Spec 009). La foto conserva ya su arma y rasgo de personaje; falta que el bot decida los caños de la Recortada como el bot del jugador.
- **No hecho (hito 6):** fotos de otros jugadores, servidor, tabla semanal, Most Wanted de la semana, "el que cazó a X" en el cartel, posición y "te retaron N veces" en la ficha, filtro de nombres, verificación de duelos en servidor. Ver "En línea".
- **PvP en directo (no hecho, hito 6, D-076):** ver "En línea".

## En línea (no hecho, hito 6)

Diseñado en la Spec `.kiro/specs/011-online/` (borrador, pendiente de aprobación). Los detalles están en sus `requirements.md` y `design.md`. Aquí va solo el resumen. Todos los tiempos son provisionales y configurables. Decisiones D-104 a D-112.

- **Orden:** primero el asíncrono con fotos verificadas, después el directo. Las fotos son la reserva del directo (D-076, D-108).
- **Servidor autoritativo con el mismo código:** el servidor es el propio juego arrancado con `--server`, sin ventana ni audio, con `enet` de LÖVE 11.5 y sin librerías nuevas (D-104, D-105). Los mensajes usan un formato de texto propio con tamaño máximo y se validan uno a uno. Nada de lo que manda el cliente se ejecuta ni se carga como código (D-106). El servidor limita conexiones y mensajes por segundo, guarda en disco con escritura segura y lleva un registro sin datos personales. Su configuración está en `server.cfg`.
- **Verificación por repetición:** `Run` y `Duel` guardan un registro de acciones. Con la semilla y ese registro, el servidor repite la partida con las mismas reglas y rechaza la que no da el mismo resultado. Fotos, `to_data()` y registro llevan `version` y `rules_version`, y se rechaza una versión distinta de la del servidor (D-107). Antes de nada hay que comprobar que la misma semilla da lo mismo en Windows y en Linux. Así no se pueden inventar resultados, pero sí se puede jugar con un bot perfecto.
- **Identidad:** la primera conexión da un identificador y un token aleatorio que el cliente guarda en local. No hay contraseña, correo ni IP guardada. Perder el token es perder la identidad. El nombre de La Horca se registra en el servidor, único y con un filtro básico de palabras (D-109).
- **Asíncrono:** al ganar un duelo con conexión se suben la foto y el registro, y el servidor los verifica. Las mesas (emparejadas por racha) y el muro de Most Wanted de la semana vienen del servidor. Los rivales de otros jugadores llevan su nombre y los del pueblo se marcan como del pueblo. Retar a una foto se juega en el cliente y el servidor repite el registro para apuntar el resultado. La racha PvP oficial es la del servidor. Las pantallas siguen usando solo `photos.list` y `photos.save`.
- **Tabla semanal:** racha PvP, con reinicio el lunes a las 00:00 UTC. Muestra tu puesto y los 10 primeros (D-111).
- **Desafío del día en línea:** usa la fecha del servidor. El servidor controla que haya un intento por jugador y día, y lleva la tabla del día.
- **Sin conexión:** todo sigue con fotos locales (Spec 007) y la interfaz dice "sin conexión". En Opciones está la dirección del servidor, vacía por defecto (sin conexión).
- **Directo:** "Buscar duelo en directo" en La Horca pone al jugador en cola por racha PvP cercana. Si nadie aparece en 20 s, se ofrece retar a una foto o seguir esperando, nunca en silencio. El servidor crea el duelo con su semilla y es el único que ejecuta las reglas. Los clientes envían decisiones y reciben los mismos eventos que hoy anima la pantalla, filtrados por lado: del tambor rival solo llega lo que hoy se ve (intención y siguiente). Carga simultánea de 45 s y turnos de 20 s; si se acaba el reloj, el servidor dispara la recámara actual. Tras una desconexión hay 30 s para volver y después cuenta como derrota; abandonar también es derrota. Las victorias suman a la misma racha PvP y la ficha cuenta cuántas fueron en directo (D-076, D-110).
- **Alojamiento:** lo elige el usuario en la tarea 9 entre tres opciones: su PC con VPN privada, Docker con VPN o un servidor alquilado pequeño. La guía por defecto no pide abrir puertos del router y no se alquila nada hasta que la prueba en casa lo justifique (D-112).
- **Fuera de alcance:** cuentas con contraseña o datos personales, chat, moderación avanzada, Steam, cifrado propio (en pruebas se usa una VPN), servidores públicos para desconocidos, móviles y más de un servidor.

## Pistoleros

- Cada personaje y cada rival tiene un monigote pixel art propio (D-057, D-061, D-063), de pie junto a su tambor en el duelo, mirando al otro; en pequeño en la selección y en la carga; en la calle y en la pantalla de aspectos.
- Silueta de 40x56 con proporciones cabezonas (unas 2,5 cabezas) y sombrero grande. Capas en orden fijo: cuerpo, ropa, cara, sombrero y arma en la mano (la elegida). En el duelo se dibuja x2 (80x112) junto a un tambor de 126 px (D-075).
- Poses: `idle` (respira), `fire`, `hit` (tinte rojo), `reload`, `dead` (tumbado) y `win`. La cara cambia de gesto con la pose. Las poses salen solo de los eventos de las reglas.
- Definiciones en `src/data/figures.lua`. Arte propio con rejillas de la paleta (`src/ui/sprites.lua`); sin packs de terceros.

## Aspectos

- Sombrero, ropa y acabado del arma. Solo cambian el dibujo: ninguna regla los lee (D-059).
- 9 aspectos además del base de cada personaje, en `src/data/cosmetics.lua`:

| Capa | Aspecto | Se desbloquea |
| --- | --- | --- |
| Sombrero | Bombín | Mejor racha de 2 |
| Sombrero | Chistera | Derrotar a un jefe |
| Sombrero | Gorro de mapache | Derrotar al primer jefe con Juana Desastre |
| Ropa | Chaleco verde | Mejor racha de 4 |
| Ropa | Traje vino | Derrotar al primer jefe con El Tahúr |
| Ropa | Casaca de coronel | Mejor racha de 7 |
| Arma | Acabado latón | Mejor racha de 3 |
| Arma | Acabado plata | Derrotar al primer jefe con La Viuda |
| Arma | Acabado negro | Mejor racha de 8 |

- Todo se calcula desde las mejores rachas (D-070). Lo equipado es común a todos los personajes y solo lo lleva el pistolero del jugador (D-071). **No hecho (Spec 013 R6.1):** lo equipado se guardará por personaje.
- Pantalla de aspectos desde la selección o la calle (A): pistolero grande, Q/E o Tab cambian de personaje, flechas e Intro equipan, y la condición de los bloqueados siempre a la vista. El final avisa de lo desbloqueado.
- Sin tienda ni dinero real.

## Música y sonido

- Pista por pantalla (`src/data/music.lua`): selección, carga, duelo, jefe, recompensa, eventos y remate de derrota en el final. La calle, El Polvorín, La Horca y los menús usan la de selección. La pista de victoria está reservada, sin uso (la racha siempre acaba perdiendo, D-066, D-090).
- 8 pistas CC0 y CC BY elegidas por el agente por delegación del usuario y sin retoque (no hay `ffmpeg`) (D-065). **Sin escuchar por el usuario.** Origen y licencia en `assets/LICENSES.md`; atribución en la pantalla de créditos (C en la calle).
- Fundido de 1 s entre pantallas; volúmenes 0,22 a 0,40, por debajo de los efectos.
- Efectos: packs CC0 (disparo, clic, giro, parada, carga de bala, escudo, botón) y sonidos sintetizados para puertas y pasos de la calle (D-027).
- En `--test`, `--sim` y `--frames` no se carga audio.

## Estilo

- **Pixel art con paleta de cartel de "Se busca":** papel sepia, tinta marrón oscura, rojo de sello y pocos colores de acento. Lienzo de 640x360 ampliado a escala entera, sin suavizado.
- Fuentes pixel con licencia libre: Monogram (CC0) y Silkscreen (OFL) (D-021). Silkscreen no tiene minúsculas.
- Tambor, balas, iconos, destellos y números son sprites en código. Retratos y marcos de packs con licencia comercial, más adelante y con aprobación **(no hecho)**.
- **Ruleta:** el giro arranca rápido y frena; un clic por recámara y un golpe seco al parar.

## Legibilidad (obligatorio)

Cada disparo debe verse sin leer texto:
- Tambor grande, puntero claro, cada bala reconocible por forma, color e icono. Gastada distinta de vacía. Contador "Balas: N de M" bajo cada tambor.
- Al disparar: giro hasta la recámara, nombre de la bala, número de daño, sacudida y sonido; clic seco si está vacía o gastada. Los textos flotantes van en la columna central, fuera de los tambores.
- Botón "Recargar" con su coste, oculto o apagado cuando no está permitido. Recarga obligatoria con cartel "SIN BALAS: RECARGA".
- Salud y escudo de ambos, grandes. Intención del rival a la vista ("?" con Tormenta). Registro con lo último que pasó.
- "Racha N" en carga, duelo y recompensa; condición con icono y frase; cartel "JEFE" antes de la carga de un jefe.
- La entrada se ignora mientras anima la cola de eventos (D-013).

## Qué queremos averiguar

- Hito 1: ¿el duelo se entiende y se puede ganar? (respondido en parte: se entiende, pero era soso).
- Hito 2: ¿cargar tu propio tambor y verlo girar es satisfactorio?
- Spec 003: ¿recargar es una decisión? ¿Se nota la diferencia entre personajes?
- Spec 004 (hito 3): ¿una racha engancha? ¿Eventos y condiciones hacen cargar distinto? Objetivo provisional con el bot: mediana de racha entre 4 y 8 por personaje y menos del 5 % de rachas por encima de 20.
- Spec 006: ¿el duelo se siente como un enfrentamiento entre pistoleros? ¿Las armas se juegan distinto? ¿Apetece desbloquear aspectos? ¿La música acompaña?
- Spec 007: ¿entrar por la puerta de un saloon hace que apetezca otra partida? ¿Retar a una foto se siente distinto de un rival diseñado?
- Spec 008: quedan capturas de curación/escudo en el duelo y la prueba global de usuario se hará tras cerrar las Specs aprobadas.
- Spec 009: rivales y ritmo de la racha; incluye armas por lado, IA rival, curva, equilibrio de balas, desbloqueos y PvP. Absorbe la antigua Spec 010.
- Spec 012: ¿se montan parejas de combo a propósito y se entiende cuándo saltan? ¿Algún suceso cambia lo que ibas a hacer en tu turno? ¿Se cierra alguna recarga sin girar? ¿La Viuda deja de sentirse la peor?
- Spec 013: ¿la Trilladora se siente fuerte y el rival siempre puede responder? ¿Se entiende el turno caliente sin leer el registro? ¿La Carabina se juega distinto del revólver y se usa la palanca a propósito? ¿Se entiende por qué la Mecha corta cambia con la Trilladora o la Recortada? ¿El botón de recarga dice siempre lo que cuesta? Solo se miden, sin decidir: si el giro repite bala más de 1 de cada 6 veces, el Fuego que acumula quemadura y curar del todo tras el jefe (R6.2 a R6.4).
- Spec 011 (hito 6): ¿retar a las construcciones de otros jugadores es más divertido que la racha contra el pueblo? Éxito: tres o más amigos juegan una semana, se retan entre sus fotos, salen en la tabla semanal y juegan al menos 5 duelos en directo sin partidas rechazadas por error ni caídas del servidor.
