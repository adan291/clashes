# Revolver: diseño

Estado: v0.8 (2026-12-13). Describe el juego tal como está en el código tras las Specs 001 a 007 y las tareas 1 a 8 de la Spec 008. La v0.7 añadió el diseño del online (sección "En línea", Spec 011); la v0.8 añade el de la Spec 012 (combos y sucesos: rasgo nuevo de La Viuda, sucesos del duelo, combos, cerrar sin girar, Vistazo y balas de arma, D-125 a D-130). Nada de eso está construido. Lo diseñado y sin construir se marca **(no hecho)**. Todos los números son provisionales y viven en `src/data/`. Las decisiones detalladas están en `DECISIONES.md`; el registro de trabajo, en `BITACORA.md`.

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
| 4 armas desbloqueadas por racha | Hecho. El rival usa el arma del jugador (ver "El arma del rival") |
| Pistoleros pixel art con poses, aspectos desbloqueables | Hecho |
| Música por pantalla y sonidos CC0 | Hecho, sin escuchar por el usuario |
| Calle, El Polvorín (racha, números, desafío del día, práctica, trofeos) | Hecho |
| La Horca con fotos locales y pistoleros del pueblo, racha PvP, Most Wanted local | Hecho. La foto dispara con tu arma y sin su rasgo |
| Opciones, nombre de jugador, créditos, guardado v3 | Hecho |
| Confirmación al salir con Esc | Hecho |
| Servidor, fotos de otros jugadores, tablas semanales, PvP en directo | No hecho (hito 6, Spec `011-online`; ver "En línea") |
| Registro de acciones y versión en las fotos para repetir duelos | No hecho (Spec 011, tareas 3 y 4) |
| Combos, sucesos del duelo, cerrar sin girar, balas de arma y rasgo nuevo de La Viuda | No hecho (Spec `012-combos-y-sucesos`) |

## Visión a largo plazo

- **Racha:** la partida es una racha de duelos que acaba al perder. Hecha en local con la mejor racha guardada; la tabla en línea es del hito 6 **(no hecho)**.
- **Rivales de otros jugadores (multijugador asíncrono):** al ganar un duelo se guarda una foto de tu pistolero, cartuchera y carga. Los rivales de La Horca son esas fotos, emparejadas por racha y disparadas por la máquina. Hoy solo hay fotos tuyas y pistoleros del pueblo; las de otros jugadores necesitan servidor **(no hecho)**.
- **Most Wanted:** las fotos de más racha salen en el muro de "Se busca" con botín especial. Hecho en local.
- **PvE:** rivales diseñados por nosotros, sin conexión. Hecho.
- **PvP en directo:** en el alcance como futuro, sobre el servidor del hito 6, con las fotos como reserva (D-076) **(no hecho)**.
- **Requisito desde ya:** las reglas son deterministas (misma semilla y mismas decisiones, mismo resultado, incluidas cargas y recargas) y la cartuchera y la carga se pueden guardar como datos (`run:to_data()`). Falta guardar semilla, versión y lista de acciones para que un servidor pueda repetir un duelo **(no hecho, Spec 011)**.

## Flujo de pantallas

1. **Calle** (primera pantalla). Izquierda/Derecha o ratón eligen saloon; Intro, Espacio o clic entra. Letrero con [O] Opciones, [A] Aspectos, [C] Créditos y [S] Salir.
2. **El Polvorín:** barra (racha), pizarra (números), tablón (desafío del día), mesa (práctica), pared (trofeos).
3. **La Horca:** nombre la primera vez; después mesas, muro, ficha y retar.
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
4. Si ganas: racha +1, recuperas 12 de salud sin pasar del máximo (`heal_between_duels`, D-052, D-100, D-123), posible evento del camino (no tras un jefe), recompensa y vuelta al paso 2.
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
| `practice` | Mesa del Polvorín | Un duelo contra el rival que elijas (los 7, jefes incluidos con su condición), salud sin escalar. No guarda nada: ni números, ni desbloqueos, ni fotos |
| `pvp` | La Horca | Ver "La Horca". Sin jefes ni eventos, con condiciones y curación; empieza siempre con la cartuchera inicial del personaje |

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
| Trilladora | 9 en círculo (3 ráfagas, D-103) | No | 0 | 3 recámaras seguidas | 3 turnos | -9 (D-140) | Mejor racha de 10 |

- Desbloqueo con la mejor racha de cualquier personaje. Las bloqueadas se ven en la selección con su condición.
- **Arma no circular:** sin balas por delante del puntero, la recarga es obligatoria. La Recortada es la excepción: recarga solo cuando sus dos caños están gastados o vacíos.
- **Disparo de varias recámaras:** cada recámara se resuelve entera y en orden; se corta si alguien cae a 0. Los rasgos de personaje, el Lazo y la cadena se aplican por recámara (El Chico dobla la recámara 1 aunque salga dentro de un disparo de varias).
- **Recortada:** sus caños no usan puntero ni giran. Espacio dispara el izquierdo, D el derecho y F descarga ambos; si descarga los dos, salen en orden de carga (izquierdo y luego derecho). Mientras quede una bala viva, se puede elegir ese caño y no obliga a recargar.
- **Trilladora:** "Ahora" describe el disparo entero: "Un disparo de 3: A + B + C".
- **Recarga de varios turnos:** quien recarga pierde `reload_turns - 1` turnos y el otro los juega seguidos; a quien espera no se le aplican quemaduras, mechas ni pérdida de escudo.
- **El Tahúr** no tiene efecto con Recortada, Carabina ni Trilladora (no giran).
- **Equilibrio:** objetivo: ninguna combinación de personaje y arma debe tener una racha mediana de más del doble que la peor. Tras D-093, el `check.ps1` de 200 partidas mide 3,00 (El Chico con Recortada 9,0 frente a La Viuda con Trilladora 3,0): **fuera de rango**. Es una consecuencia medida de devolver la elección de caño; no se ha aplicado otro ajuste de balance sin decisión del usuario. La medida se revisa en la futura Spec 009. Con `--sim 2000` (Spec 009, D-103) mide 2,75 (El Chico con Trilladora 11,0 frente a La Viuda con Revólver 4,0): sigue **fuera de rango**. Con la Trilladora en -9 de salud (D-140) y los umbrales del bot corregidos (Spec 012, cierre B) mide 2,00 (Juana con Trilladora 14 frente a El Tahúr con Revólver 7): dentro, justo en el límite.

### El arma del rival

Cada lado del duelo tiene arma propia (D-095). Los rivales diseñados llevan por ahora Revólver, con su tambor fijo de 6; el arma del jugador no recorta ni rellena su carga. Las fotos de La Horca conservan su arma, carga y rasgo de personaje. Las fotos locales antiguas sin versión se descartan al leerlas, porque no pueden representar fielmente su arma y rasgo.

## El duelo

Por turnos. Empieza el jugador.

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
- **Cerrar sin girar (no hecho, D-128):** con un arma que gira al recargar, el jugador puede gastar `hold_spin_cost` giros voluntarios (1, en `src/data/weapons.lua`) para no girar: el puntero queda en la recámara 1 de su carga. Hace falta tener ese giro; con Mediodía no se puede. Vale también en la recarga gratis de La Viuda y, con El Tahúr, sustituye a su elección. El rival no lo usa. Pantalla: "[Espacio] Cerrar y girar" y "[G] Cerrar sin girar (gasta 1 giro): empiezas en la recámara 1". El bot cierra sin girar si le queda un giro y su recámara 1 tiene su mejor bala.
- **Vistazo (hipótesis, no hecho, D-129):** cada giro voluntario descubriría una recámara más del rival tras su "Después" durante el resto del duelo (`reveal_per_spin` 1). Aplazado hasta después de la prueba del usuario de la Spec 012 (tarea 16); se puede quitar.
- Se conservan a través de la recarga: el bonus de Rebote, las quemaduras y las mechas.
- La última carga cerrada es la carga propuesta del duelo siguiente.

## Recarga del rival

- Cada rival declara un comportamiento. `fixed` dispara y solo recarga cuando no le queda bala; `steady` recarga antes de gastar su última bala viva; `tactical`, además, gira si apunta a una recámara vacía o gastada y todavía puede girar, y recarga si su bala actual sería absorbida por el escudo.
- La intención y el turno real usan esa misma decisión: antes de que ocurra se anuncia "Recarga" o "Gira". Ambos eventos dejan línea en el registro.
- Al recargar, recupera su propia última carga completa, sin añadir vacías, y gira solo si su arma gira. Los rivales diseñados actuales siguen en `fixed` hasta su rediseño aprobado.
- Intención: cuando su bala actual es la última, "Después" dice **Recarga**; cuando le toca recargar, "Intención" dice **Recarga**.

## Balas (11)

| Bala | Efecto al disparar |
| --- | --- |
| Plomo | 2 de daño |
| Fogueo | 0 de daño. Ganas 3 de escudo |
| Rebote | 1 de daño. Tu siguiente disparo con daño hace +2 |
| Doble | Dos impactos de 1 de daño (el escudo se aplica a cada uno) |
| Fuego | 1 de daño. El rival se quema: 1 de daño al inicio de sus 2 próximos turnos |
| Dinamita | Enciende una mecha: 5 de daño al rival al inicio de tu turno dentro de 2 turnos tuyos. Como mucho 2 mechas tuyas encendidas a la vez: con 2, la siguiente Dinamita no prende (D-100) |
| Punta hueca | 4 de daño si el rival no tiene escudo, 1 si lo tiene |
| Plata | 1 de daño +1 por recámara vacía o gastada de tu tambor, sin contar la que dispara (máx. +3, D-030) |
| Esquiva | No dispara. El siguiente daño que recibas en el duelo (disparo, quemadura o mecha) queda anulado; no se acumula (D-048) |
| Whisky | No dispara. Curas 2, sin pasar del máximo |
| Lazo | 1 de daño. El siguiente disparo del rival es un clic y su recámara queda gastada |
| (vacía o gastada) | Clic. No pasa nada |

- Orden de cálculo del daño: base, más bonificaciones (Rebote, personaje, Saloon), menos escudo, a la salud. Casos límite en D-009 a D-011 y D-048.
- `letter` y `color` de `src/data/bullets.lua` están reservados, sin uso (D-090).
- **Sin bonus planos (regla del usuario, Spec 012):** combos, recarga y giro no suman "+N de daño". Dan estados, impactos o disparos extra, anulan, mueven el puntero, cambian el tiempo o dan información.

### Combos por posición (3, no hecho, D-127)

Un combo es una pareja de recámaras vecinas en el orden de disparo. "Justo antes" es la recámara anterior en ese orden: en el revólver y la Trilladora la anterior a la 1 es la última; en la Carabina la 1 no tiene anterior; en la Recortada el caño izquierdo va antes que el derecho. Como la pareja está dentro del tambor, funciona con cualquier giro. Se comprueba al resolver la bala que lo activa, mirando lo que está cargado en la vecina aunque esté gastada; para el Salto de plata la vecina tiene que ser un hueco (vacía o gastada) en ese momento. Datos en `src/data/combos.lua`.

| Combo | Pareja | Efecto |
| --- | --- | --- |
| Mecha corta | Fuego justo antes de Dinamita | La mecha de esa Dinamita estalla en 1 turno tuyo en vez de 2 |
| Nudo | Lazo justo antes de Punta hueca | Antes del impacto, el escudo del rival pasa a 0; la Punta hueca hace su daño sin escudo. Sin escudo no hace nada; la Esquiva sigue anulando |
| Salto de plata | Plata justo antes de un hueco | Al terminar el disparo, el puntero salta los huecos seguidos hasta la siguiente bala viva. En un arma no circular sin balas por delante pasa del final (recarga obligatoria); en la Recortada no hace nada |

- Valen para los dos lados, también para rivales y fotos (El Dinamitero y El Juez ya llevan Fuego antes de Dinamita). Con El Chico se comprueba en cada resolución de la recámara 1; en la Trilladora, por recámara, y el salto al terminar el disparo entero. El tope de 2 mechas sigue.
- La intención del rival marca el combo y tiene en cuenta el salto del puntero; con Tormenta no se ve. Pantalla: marca (cordón con chispa) entre las dos recámaras en la carga y en el duelo, línea del combo en la descripción de la bala, texto flotante y registro al activarse, y "(Nudo)", "(Mecha corta)" o "(Salto)" en "Ahora", "Luego" e "Intención".

### Balas de arma (4, no hecho, D-130)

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
| La Viuda | 19 | Su recarga obligatoria no le cuesta el turno; no puede recargar por voluntad. **No hecho (D-125):** la recarga será obligatoria también con 1 bala viva |
| Juana Desastre | 19 | Su Plomo también le da 1 de escudo y su Fogueo también hace 1 de daño |
| El Predicador (bloqueado) | 19 | Repetir la bala del disparo anterior le suma +1 |

La salud máxima en la partida es la del personaje más el `max_hp_mod` del arma.

- **El Chico:** la recámara 1 resuelve dos veces y después queda gastada; si está gastada, un solo clic.
- **El Tahúr:** al girar ve dos resultados distintos y elige uno, en todos los giros (al empezar, tras recargar y voluntarios). Solo los voluntarios gastan giro (D-011).
- **La Viuda:** cuando su recarga es obligatoria, tras recargar y girar sigue su turno. Sin recarga voluntaria: el botón no aparece.
- **La Viuda, rasgo nuevo (no hecho, D-125):** su recarga es obligatoria cuando al empezar su turno le quedan `forced_reload_at` balas vivas o menos (1, en `src/data/characters.lua`; en armas no circulares, por delante del puntero), con tope `capacidad - 2` (con la Recortada queda en 0). La bala viva vuelve a la cartuchera. Texto del rasgo: "Recarga gratis con 1 bala o ninguna; nunca por voluntad"; cartel "ÚLTIMA BALA: RECARGA". Reserva si no basta: salud 22 con la regla de hoy.
- **Juana Desastre:** el extra no recibe Rebote, cadena ni Saloon; lo paran el escudo y la Esquiva; no se hace si el rival ya cayó (D-074).
- **El Predicador:** misma bala que en su disparo anterior = +1 a su número (daño; escudo en Fogueo; en Doble, al primer impacto), sin acumular. La rompen un clic, una bala distinta o una recarga; girar no.
- Cada rasgo emite un evento propio y el registro lo muestra.

## Rivales (7)

Todos tienen por ahora revólver de 6 y comportamiento `fixed`: disparan y recargan al no quedar balas. Los niveles `steady` y `tactical` están implementados pero se asignarán con los rivales rediseñados, tras aprobar ese diseño. Datos en `src/data/rivals.lua` (D-047, D-052, D-096).

| Rival | Salud | Tambor (fijo) | Dónde sale |
| --- | --- | --- | --- |
| El Forastero | 12 | Plomo, vacía, Plomo, Fogueo, vacía, Plomo | Tramo 1 |
| El Buscador | 10 | Plomo, Fogueo, vacía, Rebote, Plomo, vacía | Tramo 1 |
| El Cuatrero | 11 | Fuego, Plomo, Dinamita, vacía, Doble, Fogueo | Tramos 2 y 3 |
| El Matón | 12 | Plomo, Plomo, Punta hueca, vacía, Plomo, Fogueo | Tramos 2 y 3 |
| La Cazadora | 16 | Plata, vacía, Punta hueca, Rebote, Plomo, Dinamita | Tramo 3 |
| El Coronel (jefe) | 15 | Dinamita, Plomo, Fogueo, Doble, Plomo, Fuego | Duelos 5, 15, 25... con Mediodía |
| El Juez (jefe) | 22 | Punta hueca, Fogueo, Plomo, Dinamita, Rebote, Plata | Duelos 10, 20, 30... con Emboscada |

- **Tramos:** 1, duelos 1 a 3; 2, duelos 4 a 7; 3, del 8 en adelante. En cada duelo sale uno del tramo al azar, sin repetir el anterior.
- **Jefes:** cada 5 duelos, por turno (sin azar). Su recompensa ofrece 4 balas. Tras un jefe no hay evento.
- **Escalado:** desde el duelo 2, +1 de salud cada 2 duelos (2 y 3: +1; 4 y 5: +2; duelo 10: +5), también a los jefes (D-123). Salud base de los rivales y curación entre duelos (12) en `src/data/rivals.lua` y `src/data/run.lua`.
- Ningún rival lleva todavía Esquiva, Whisky ni Lazo.
- **Curva:** medida con el bot y el revólver (`--sim 2000`, D-100): pasan el jefe 1 entre el 40 % y el 72 % según el personaje, llegan al duelo 10 entre el 14 % y el 34 %, y vencen a El Juez entre el 6 % y el 21 %. Objetivos de la Spec 009 R5.2.

## Condiciones del duelo (3)

Desde el duelo 2, un duelo que no es de jefe trae condición con probabilidad 1 de 3. Los jefes traen siempre la suya. Dos duelos seguidos nunca tienen la misma condición: el duelo anterior a un jefe no saca la del jefe (D-099). Afectan a los dos por igual (D-049).

| Condición | Efecto |
| --- | --- |
| Emboscada | Al empezar el duelo, una recámara cargada al azar de cada uno queda gastada sin efecto. La bala vuelve al recargar (D-033) |
| Mediodía | No hay giros voluntarios. Los giros al empezar y tras recargar se hacen igual |
| Tormenta de arena | No se ve la intención del rival (solo pantalla y bot; no cambia reglas) |

- Se anuncia en la carga ("condición del duelo") y se ve durante el duelo con su icono y una frase.

## Sucesos del duelo (4, no hecho, D-126)

Desde el duelo 3 (`from_duel`), en duelos sin jefe y sin condición, con probabilidad 1 de 2 (`chance`) sale como mucho un suceso. Nunca en el duelo 1, con jefes, en práctica ni con condición. Sale en `camino`, `pve`, `daily` y `pvp`. Datos en `src/data/incidents.lua`.

- **Azar:** con el generador del duelo en `Duel.new`, tras los giros iniciales: si hay suceso, cuál (uniforme) y en qué turno del jugador se avisa (del 2 al 4).
- **Aviso:** al empezar ese turno del jugador, después de quemaduras, mechas y pérdida de escudo, cartel "SUCESO" con su frase y "Al rival le pasa lo mismo". Afecta a los dos. Cada lado paga al empezar su turno siguiente (primero el jugador, después el rival), así que los dos tienen un turno para reaccionar. Si el duelo acaba antes, no se paga. A quien espera una recarga de varios turnos se le cobra en su siguiente turno real.
- **Pago con bala:** balas vivas del propio tambor del tipo pedido; se gastan las que dispararían más tarde desde el puntero (en la Recortada, el caño derecho antes). La recámara queda gastada sin efecto y el puntero no se mueve.
- **Castigo:** quien no tiene balas válidas paga el castigo; quien las tiene elige ([1] bala, [2] castigo). La pérdida de salud no es daño: no la paran escudo ni Esquiva y nunca baja de 1. La quemadura del granero es una quemadura normal.
- **Rival y bot:** el rival paga con bala si puede. El bot paga con castigo solo si su salud es mayor que el triple del castigo y la bala que perdería no es Plomo ni Fogueo.

| Suceso | Paga con | Si no |
| --- | --- | --- |
| Bandidos en la cresta | 1 Plomo | 2 de salud |
| Estampida | 1 Fogueo | 3 de salud |
| Fuego en el granero | 1 bala que no sea Plomo | Quemado 2 turnos |
| Cazarrecompensas | 2 balas cualesquiera | 4 de salud |

## Eventos del camino (4)

Tras ganar un duelo que no es de jefe, y tras la curación, hay evento antes de la recompensa: seguro cada 2 victorias contra rivales que no son jefe (con jefes en 5 y 10, tras los duelos 2, 4, 7, 9, 12, 14...) y un 25 % en las demás (D-099). Tras un jefe, nunca. Sale uno al azar, sin repetir el anterior. Cada evento es una pantalla con una frase, sus opciones y "Seguir" (Espacio) (D-050, D-053).

| Evento | Opciones |
| --- | --- |
| Vendedor ambulante | Ofrece 4 balas. Cambias hasta 2 de tu cartuchera por 2 suyas, o nada |
| Diligencia | Trae 3 balas. Coges 1, o la asaltas: pierdes 3 de salud (sin bajar de 1) y te quedas las 3 |
| Saloon | Curas 3, o pagas 2 de salud para que una bala que elijas haga +1 en el duelo siguiente (Esquiva no se puede elegir) |
| Enterrador | Quitas una bala de tu cartuchera para siempre (también un Plomo), o no. La cartuchera nunca baja de 4 |

- En recompensa y eventos, el número de las balas que ya están en el tambor sale gris y subrayado.

## Recompensa

Tras ganar un duelo: 3 balas distintas al azar del grupo Rebote, Doble, Fuego, Dinamita, Punta hueca, Plata, Esquiva, Whisky y Lazo (`reward_pool`). Tras un jefe, 4. Tras un Most Wanted de La Horca, 4. Eliges una (a la cartuchera) o pasas. Con la Spec 012 el grupo sumará la bala propia del arma de la partida (ver "Balas de arma", **no hecho**).

## Mejor racha, números y trofeos

- **Guardado** (`best.txt`, versión 3, con `love.filesystem`): mejor racha por personaje, desbloqueos, aspectos equipados, nombre, opciones distintas de su valor por defecto, estadísticas, mejor racha PvP y desafío del día. Lee las versiones 1 y 2 y migra al guardar. Un archivo dañado se ignora sin error. El silencio de M y N va aparte, en `prefs.txt` (D-070, D-081). Las fotos, en `photos.txt`.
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

- Todo se calcula desde las mejores rachas (D-070). Lo equipado es común a todos los personajes y solo lo lleva el pistolero del jugador (D-071).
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
- Spec 011 (hito 6): ¿retar a las construcciones de otros jugadores es más divertido que la racha contra el pueblo? Éxito: tres o más amigos juegan una semana, se retan entre sus fotos, salen en la tabla semanal y juegan al menos 5 duelos en directo sin partidas rechazadas por error ni caídas del servidor.
