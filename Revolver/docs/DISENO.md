# Revolver: diseño

Estado: v0.5. Hitos 1 y 2 implementados (Specs `001-primer-duelo` y `002-carga-y-sensacion`). Gasto de balas, recarga y los 4 personajes implementados (Spec `003-recarga-y-personajes`, falta la prueba del usuario). La racha, los rivales por tramos y jefes, las condiciones del duelo, los eventos del camino y las balas Esquiva, Whisky y Lazo (propuesta 004, D-032 a D-035) están aprobados y pendientes de la Spec `004-racha-y-eventos`: hasta entonces el juego sigue con 2 duelos. Pistoleros por capas, 4 armas, aspectos y música (Spec `006-pistoleros-armas-musica`, D-057 a D-060): diseñados, no implementados. La calle con los saloones El Polvorín (PvE) y La Horca (PvP), opciones, desafío del día y práctica (Spec `007-calle-y-saloones`, D-076 a D-080): diseñados, no implementados. Todos los números son provisionales y viven en `src/data/`.

## Gancho

Tu revólver es tu mazo. Seis recámaras, seis balas con efectos. Tú eliges qué balas metes y en qué orden, cierras el tambor, gira como una ruleta y empieza el duelo. Cada disparo gasta una bala; cuando se acaban, recargas y el tambor vuelve a girar.

## Visión a largo plazo (aprobada, no implementada)

- **Racha:** la partida es una racha de duelos. Cada victoria suma +1, da recompensa y sigues; la partida acaba al perder. La racha final va a una tabla de resultados. La racha local con la mejor racha guardada en el equipo es la Spec 004 (ver "La racha"); la tabla en línea es el hito 6.
- **Rivales de otros jugadores (multijugador asíncrono):** al ganar un duelo se guarda una foto de tu cartuchera, tu carga y tu personaje. Los rivales de otros jugadores son esas fotos, emparejadas por racha, disparadas por la máquina.
- **Most Wanted:** las fotos de las rachas más largas aparecen como jefes con cartel de "Se busca" y botín especial.
- **PvE:** rivales diseñados por nosotros, sin conexión.
- **PvP en directo:** fuera de alcance salvo decisión posterior.
- **Requisito desde ya:** las reglas son deterministas (misma semilla y mismas decisiones, mismo resultado, incluidas cargas y recargas) y la cartuchera y la carga se pueden guardar como datos. Así el servidor podrá repetir un duelo para detectar trampas.

## Partida actual (hasta la Spec 004)

1. Eliges personaje.
2. **Carga:** metes balas de tu cartuchera en el tambor.
3. Duelo 1 contra el Forastero.
4. Recompensa: eliges 1 de 3 balas, que va a tu cartuchera, o pasas. Recuperas 4 de salud, sin pasar del máximo (D-014).
5. Carga y duelo 2 contra el Cuatrero.
6. Pantalla final: ganado o perdido, resumen y "Otra partida".

## La racha (Spec 004, aprobada, no implementada)

La partida no tiene número fijo de duelos. Cada victoria suma 1 a la racha y sigues; la primera derrota termina la partida.

1. Eliges personaje (la selección muestra tu mejor racha con cada uno).
2. Si el duelo que viene es de jefe, cartel "JEFE". Carga: ves el rival y la condición del duelo, si la hay, antes de cerrar.
3. Duelo.
4. Si ganas: racha +1, recuperas 6 de salud sin pasar del máximo (D-014, D-052), posible evento del camino (no tras un jefe), recompensa y vuelta al paso 2.
5. Si pierdes: pantalla final.

- La racha actual se ve en la carga, en el duelo y en la recompensa ("Racha N").
- Todo el azar de la partida (rival, condición, evento, ofertas de balas) sale del generador de la partida en un orden fijo. Misma semilla y mismas decisiones, misma partida.
- **Mejor racha:** se guarda por personaje en el equipo (`love.filesystem`), con número de versión. Un archivo dañado o de otra versión se ignora sin error.
- **Pantalla final:** racha conseguida, si es nueva mejor racha, el rival que te ganó y la mejor bala de la partida (la que más daño hizo). "Otra partida".

## El arma

El revólver es un arma descrita con datos (`src/data/weapons.lua`). Las reglas leen estos parámetros y no suponen 6 recámaras ni 2 giros. Hoy solo el revólver es jugable; las otras tres armas son de la Spec 006 (ver "Armas", no implementadas).

| Parámetro | Revólver |
| --- | --- |
| Capacidad (recámaras) | 6 |
| Gira al empezar el duelo | Sí |
| Gira tras recargar | Sí |
| Giros voluntarios por duelo | 2 |
| Turnos que cuesta recargar | 1 |

## Armas (Spec 006, D-058, no implementadas)

El jugador elige arma en la selección, junto al personaje. Cada arma tiene una ventaja y un inconveniente claros.

| Arma | Ventaja | Inconveniente |
| --- | --- | --- |
| Revólver | Equilibrado: 6 recámaras en círculo, 2 giros, recarga 1 turno | Ninguno especial |
| Recortada | 2 caños; en tu turno eliges disparar uno o los dos a la vez (las dos balas se resuelven seguidas) | Recarga cada 1 o 2 disparos; 0 giros voluntarios, pero gira sola al empezar y al recargar (si cae en el caño 2, solo tiene esa bala); -2 de salud máxima (D-069, equilibrio) |
| Carabina | 8 recámaras en fila, no gira: control total del orden | No vuelve de la última a la primera: al llegar al final hay que recargar; 0 giros |
| Trilladora | 12 recámaras; cada disparo resuelve 3 seguidas | Recargar cuesta 2 turnos; 0 giros; -2 de salud máxima por el peso |

Parámetros nuevos en `src/data/weapons.lua` (valores exactos en la tarea 7 de la Spec 006):

| Parámetro | Qué hace |
| --- | --- |
| `circular` | Si es falso, el puntero no vuelve de la última recámara a la primera. Sin balas por delante, la recarga es obligatoria |
| `shots_per_fire` | Recámaras que resuelve cada disparo, seguidas (3 en la trilladora) |
| `can_fire_all` | Puede elegir disparar todas sus recámaras de una vez (los 2 caños de la recortada) |
| `reload_turns` | Turnos que cuesta recargar; con más de 1, el rival dispara en cada uno |
| `max_hp_mod` | Suma o resta a la salud máxima del personaje |
| `layout` | `circle` o `row`: cómo se dibuja el tambor en la carga y el duelo |
| `unlock_streak` | Mejor racha que la desbloquea (0 = desde el principio) |

- Ninguna regla menciona un arma por su nombre.
- Los rasgos de personaje se aplican por recámara resuelta: El Chico dobla la recámara 1 aunque salga dentro de un disparo de varias; la cadena de El Predicador compara cada resolución con la anterior.
- Por decidir en la tarea 7 (casos abiertos): si el rival usa el arma del jugador o sigue con revólver (hoy ambos usan la misma, D-036); si las armas con 0 giros voluntarios giran al empezar y al recargar (`spin_on_start`, `spin_on_reload`), y qué hace entonces el rasgo de El Tahúr; cómo cuentan Plata y la recarga obligatoria con un tambor que no es circular.
- **Desbloqueo:** el revólver desde el principio; recortada, carabina y trilladora al alcanzar una mejor racha de 3, 6 y 10 con cualquier personaje (provisional). Las bloqueadas se ven en la selección con su condición.
- **Equilibrio:** con el bot, ninguna combinación de personaje y arma tiene una racha mediana de más del doble que la peor. Ajustes en datos, con decisión registrada.

## Cartuchera y carga

- **Cartuchera:** las balas que posees, hasta 10. Cada personaje empieza con 7 (tabla de personajes).
- **Carga:** antes de cada duelo ves el tambor abierto y tu cartuchera. Pones balas en las recámaras que quieras y en el orden que quieras; puedes dejar recámaras vacías.
- **Reserva:** las balas de la cartuchera que no están en el tambor. No disparan, pero se pueden meter al recargar. Las cargas iniciales llenan las 6 recámaras y dejan 1 bala de reserva.
- La carga empieza rellena con la última carga cerrada (la inicial del personaje, la del duelo anterior o la de su última recarga), para que no sea pesada; solo cambias lo que quieras.
- **Cerrar y girar:** el tambor se cierra, gira como una ruleta y empieza el duelo.
- **Recarga a mitad de duelo:** usa la misma pantalla (ver "Recargar").
- Ninguna bala se pierde: al acabar el duelo todas vuelven a la cartuchera.
- **Recompensa:** la bala nueva va a la cartuchera. Si está llena, eliges qué bala sale o pasas (D-025).

## El tambor

- 6 recámaras en círculo, numeradas 1 a 6. Cada una tiene una bala, está vacía (la dejaste sin bala al cargar) o está gastada.
- Un puntero marca la recámara que dispara. Al disparar, el puntero avanza a la siguiente (de la 6 a la 1).
- **Gasto:** al disparar, la bala se gasta y la recámara queda gastada. Queda gastada al terminar el disparo completo: los dos impactos de Doble y las dos resoluciones de El Chico salen de la misma bala.
- Una recámara gastada funciona en las reglas igual que una vacía: clic, el puntero avanza y termina el turno; las dos cuentan para Plata. En pantalla se distinguen: gastada con casquillo oscuro, vacía con el hueco limpio.
- **Girar** pone el puntero en una recámara al azar. El orden de las balas nunca cambia: girar solo cambia por dónde empiezas. Un giro puede caer en una recámara gastada.
- Al empezar cada duelo, ambos tambores giran. También gira el tambor de quien recarga, al cerrarlo.

## El duelo

Por turnos. Empieza el jugador.

**Inicio de cada turno:** se aplican quemaduras y mechas del que va a actuar; después pierde su escudo (D-010). Se puede morir antes de recargar.

**Turno del jugador.** Ve su tambor entero, con la recámara actual y las dos siguientes resaltadas, y el contador "Balas: N de 6". Elige:
- **Disparar**: se resuelve la bala actual, la recámara queda gastada y el puntero avanza. Termina su turno.
- **Girar** (tecla G, D-031): gasta un giro (2 por duelo) y el puntero va a una recámara al azar. Después debe disparar, recargar o volver a girar si le quedan giros.
- **Recargar** (tecla R, D-031): ver "Recargar". Termina su turno sin disparo.

**Recarga obligatoria:** si al empezar su turno, tras quemaduras, mechas y perder el escudo, no le queda ninguna bala sin gastar, la única acción permitida es Recargar. Disparar y girar se rechazan sin cambiar nada. Cuenta "quedan balas", no "queda puntero por recorrer": las recámaras vacías no retrasan la recarga.

**Turno del rival.** Dispara su recámara actual. El jugador ve la bala actual y la siguiente del rival (su intención) y su contador de balas. Si al empezar su turno no le quedan balas, recarga (ver "Recarga del rival").

**Fin:** quien llega a 0 de salud pierde. Si ambos llegan a 0 en la misma resolución, gana el jugador.

**Escudo:** absorbe daño antes que la salud.

## Recargar

- Se puede en tu turno con cualquier estado del tambor (incluso lleno, para reordenar) y también después de girar en ese turno. Cuesta el turno: no disparas y el rival juega su turno normal.
- Abre la pantalla de carga. Todas las balas de la cartuchera están disponibles: las gastadas, las que seguían cargadas y las de reserva. El tambor aparece con la última carga cerrada (las gastadas vuelven a su sitio).
- Puedes reordenar, cambiar balas por las de reserva y dejar recámaras vacías. La carga se valida como la inicial y además debe llevar al menos una bala. Una carga no válida se rechaza sin cambiar nada (ni el generador).
- La pantalla de recarga muestra también la salud, el escudo, las mechas y la intención del rival. "Cerrar y girar" (Espacio) sin tocar nada recarga lo mismo con una tecla.
- Al cerrar, el tambor gira como al empezar el duelo (ruleta, D-026), sin gastar giros voluntarios. Los giros voluntarios no se recuperan al recargar.
- Se conservan a través de la recarga: el bonus de Rebote (hasta tu siguiente disparo con daño, D-009), las quemaduras y las mechas (la mecha vive en el tirador aunque la Dinamita vuelva a la cartuchera).
- La última carga cerrada, inicial o de recarga, es la carga propuesta del duelo siguiente.
- Las reglas emiten un evento `reload` (quién, carga nueva) seguido del evento `spin` del giro.

## Recarga del rival

- El rival no recarga por voluntad. Si al empezar su turno no le quedan balas sin gastar, ese turno recarga: no dispara, vuelve a cargar sus mismas balas en el mismo orden (su tambor es fijo) y gira.
- Intención: cuando su bala actual es la última que le queda, "Después" dice **Recarga**. Cuando le toca recargar, "Intención" dice **Recarga** y "Después" sale como desconocida (su giro aún no ha pasado).
- Es una ventana: ves venir el turno en que el rival no te dispara.

## Balas (8)

| Bala | Efecto al disparar |
| --- | --- |
| Plomo | 2 de daño |
| Fogueo | 0 de daño. Ganas 3 de escudo |
| Rebote | 1 de daño. Tu siguiente disparo hace +2 de daño |
| Doble | Dos impactos de 1 de daño (el escudo se aplica a cada uno) |
| Fuego | 1 de daño. El rival se quema: 1 de daño al inicio de sus 2 próximos turnos |
| Dinamita | Enciende una mecha: 5 de daño al rival al inicio de tu turno dentro de 2 turnos tuyos |
| Punta hueca | 4 de daño si el rival no tiene escudo, 1 si lo tiene |
| Plata | 1 de daño más 1 por cada recámara vacía o gastada de tu tambor en el momento del disparo, sin contar la que dispara, hasta +3 (D-030) |
| (vacía o gastada) | Clic. No pasa nada |

Orden de cálculo del daño: base, más bonificaciones (Rebote, personaje), menos escudo, a la salud. Casos límite en D-009 a D-011.

### Balas nuevas (Spec 004, D-034, no implementadas)

| Bala | Efecto al disparar |
| --- | --- |
| Esquiva | No dispara. El siguiente impacto que recibas en este duelo queda anulado (uno solo). No se acumula: con una Esquiva pendiente, otra no añade nada |
| Whisky | No dispara. Curas 2, sin pasar del máximo |
| Lazo | 1 de daño. La siguiente bala del rival se gasta sin efecto: clic, y su recámara queda gastada |

- Las tres entran en el grupo de recompensa, en el vendedor ambulante y en la diligencia, y los rivales nuevos pueden llevarlas.
- Cada una tiene cartucho, recámara, icono y texto propios, como las demás.
- Decidido en la tarea 4 (D-048, provisional): Esquiva anula cualquier daño (disparo, quemadura o mecha), antes del escudo, y solo el daño (el resto del efecto de la bala sigue); con Doble, solo el primer impacto; dura el duelo. Lazo: el siguiente disparo del enlazado es un clic entero (sin doble de El Chico, rompe la cadena), se gasta aunque la recámara ya fuera clic, y si le toca recargar espera al primer disparo tras la recarga. Whisky y la cadena: +1 de curación.

## Personajes (5; 4 en la selección)

En la selección hay dos chicos y dos chicas: El Chico, El Tahúr, La Viuda y Juana Desastre (D-074). El Predicador queda bloqueado hasta que se decida cómo se desbloquea; sigue en la simulación.

| Personaje | Salud | Cartuchera inicial (7) | Carga inicial (recámaras 1 a 6) | Reserva | Regla propia |
| --- | --- | --- | --- | --- | --- |
| El Chico | 10 | Plomo x4, Rebote, Fogueo x2 | Plomo, Fogueo, Plomo, Rebote, Plomo, Plomo | Fogueo | La recámara 1 dispara dos veces seguidas |
| El Tahúr | 11 (D-052) | Plomo x3, Fogueo x2, Doble, Rebote | Plomo, Fogueo, Doble, Plomo, Rebote, Plomo | Fogueo | En cada giro ve dos resultados al azar y elige uno |
| La Viuda | 9 | Plomo x3, Fogueo x2, Fuego, Punta hueca | Plomo, Fuego, Plomo, Punta hueca, Fogueo, Plomo | Fogueo | Su recarga obligatoria no le cuesta el turno; no puede recargar por voluntad |
| El Predicador | 9 | Plomo x4, Fogueo x2, Doble | Plomo, Plomo, Plomo, Fogueo, Fogueo, Doble | Plomo | Repetir la bala del disparo anterior le suma +1 |

Ninguna carga inicial tiene recámaras vacías.

- **El Chico:** la recámara 1 resuelve dos veces y después queda gastada; si está gastada, un solo clic. Recargar le deja volver a poner su mejor bala en la 1, que es su decisión propia.
- **El Tahúr:** al girar ve dos resultados distintos al azar y elige uno, en todos los giros: al empezar el duelo, tras recargar y en los voluntarios. Solo los voluntarios gastan giro (D-011).
- **La Viuda:** cuando su recarga es obligatoria, tras recargar y girar sigue su turno y puede disparar o girar. No tiene recarga voluntaria: el botón no aparece y las reglas la rechazan sin cambiar nada. Vacía siempre el tambor entero, así que importa el orden de toda la vuelta.
- **El Predicador:** si dispara la misma bala que en su disparo anterior, esa bala suma +1 a su número (daño; escudo en Fogueo; en Doble, al primer impacto), sin acumular. El +1 está en `src/data/characters.lua`. La cadena se rompe con un clic (vacía o gastada), una bala distinta o una recarga; girar no la rompe.
- **Juana Desastre** (salud 9; cartuchera 3 Plomo, 3 Fogueo y 1 Rebote; carga Plomo, Fogueo, Plomo, Rebote, Fogueo, Plomo): su Plomo, además de su daño, le da 1 de escudo; su Fogueo, además de su escudo, hace 1 de daño al rival (lo para el escudo y la Esquiva como cualquier daño; no lo hace si el rival ya cayó). Con El Chico no se combina (cada personaje tiene una regla). El extra no recibe Rebote, cadena ni Saloon. Números en `src/data/characters.lua`.
- Cada rasgo emite un evento propio cuando actúa y el registro lo muestra (por ejemplo "Cadena: +1", "La Viuda recarga y dispara").

## Rivales (2)

| Rival | Salud | Tambor (fijo) | Comportamiento |
| --- | --- | --- | --- |
| El Forastero | 12 | Plomo, vacía, Plomo, Fogueo, vacía, Plomo | Siempre dispara; recarga cuando se queda sin balas |
| El Cuatrero | 11 (D-052) | Fuego, Plomo, Dinamita, vacía, Doble, Fogueo | Siempre dispara; recarga cuando se queda sin balas |

### Rivales por tramos y jefes (Spec 004, D-035, no implementado)

- **Tramos** (en `src/data/rivals.lua`): tramo 1, duelos 1 a 3; tramo 2, duelos 4 a 7; tramo 3, del 8 en adelante. Cada tramo tiene al menos 2 rivales. En cada duelo se elige uno del tramo al azar, sin repetir el del duelo anterior.
- **Jefes:** los duelos 5, 10, 15... son de jefe. Cada jefe tiene su condición fija (ver "Condiciones del duelo") y su recompensa ofrece 4 balas en lugar de 3. Tras un jefe no hay evento del camino. La pantalla anuncia "JEFE" antes de la carga.
- **Escalado:** desde el tramo 3, el rival suma salud según el duelo (provisional: +1 cada 2 duelos), en `src/data/rivals.lua`.
- **Rivales nuevos:** 3 normales y 2 jefes, con nombre original, salud y tambor fijo; pueden llevar Esquiva, Whisky y Lazo. Todos disparan siempre y recargan cuando se quedan sin balas, como los actuales.
- Decidido en la tarea 3 (D-047, provisional): nombres, salud, tambor y tramo de cada rival, jefes por turno (Coronel con Mediodía, Juez con Emboscada) y escalado desde el duelo 8 de +1 cada 2 duelos, también a los jefes. Implementado en `src/rules/opponents.lua`; las condiciones aún no se aplican (tarea 5).

## Condiciones del duelo (Spec 004; reglas en `src/rules/conditions.lua`, D-049; en pantalla, tarea 10)

Desde el duelo 2, cada duelo tiene una probabilidad (provisional 1 de 3, en datos) de traer una condición. Los jefes siempre traen la suya. Afectan a los dos combatientes por igual.

| Condición | Efecto |
| --- | --- |
| Emboscada | Al empezar el duelo, una recámara cargada al azar de cada uno queda gastada sin efecto. La bala vuelve al recargar (D-033) |
| Mediodía | No hay giros voluntarios. Los giros al empezar el duelo y tras recargar se hacen igual (El Tahúr sigue eligiendo en ellos) |
| Tormenta de arena | No se ve la intención del rival |

- La condición se anuncia en la carga, para poder cargar distinto, y se ve durante todo el duelo con su icono y una frase.
- Emboscada y Mediodía son reglas del duelo. La Tormenta no cambia ninguna regla: solo oculta la intención en la pantalla y en lo que recibe el bot del jugador.
- La recámara de la Emboscada cuenta como gastada para todo (Plata, recarga obligatoria, contador).

## Eventos del camino (Spec 004, no implementado)

Tras ganar un duelo que no es de jefe, y tras la curación, hay una probabilidad (provisional 40 %, en datos) de un evento antes de la recompensa. Sale uno al azar, sin repetir el anterior. Cada evento es una pantalla con una frase, sus opciones y "Seguir" (Espacio).

| Evento | Opciones |
| --- | --- |
| Vendedor ambulante | Ofrece 4 balas al azar. Cambias hasta 2 balas de tu cartuchera por 2 de las suyas, para el resto de la partida, o no cambias nada |
| Diligencia | Trae 3 balas. Coges 1, o la asaltas: pierdes 3 de salud (sin bajar de 1) y te quedas las 3. Con la cartuchera llena se aplica la regla de descarte (D-025) |
| Saloon | Curas 3 (sin pasar del máximo), o pagas 2 de salud para que una bala que elijas haga +1 en el duelo siguiente |
| Enterrador | Quitas una bala de tu cartuchera para siempre, o no. La cartuchera nunca baja de 6 |

- Una elección no válida se rechaza sin cambiar nada.
- Decidido en la tarea 6 (D-050): el pago del Saloon no puede dejarte por debajo de 1 (si no llega, se rechaza); "+1" suma al número de la bala (escudo de Fogueo, cura de Whisky, mecha de Dinamita) y Esquiva no se puede elegir; el vendedor y la diligencia sacan sus balas del grupo de la recompensa.

## Recompensa

Tras ganar un duelo: 3 balas distintas al azar entre Rebote, Doble, Fuego, Dinamita, Punta hueca y Plata. Eliges una (a la cartuchera) o pasas. Con la Spec 004 el grupo suma Esquiva, Whisky y Lazo, y tras un jefe se ofrecen 4.

## Estilo

- **Pixel art con paleta de cartel de "Se busca":** papel sepia, tinta marrón oscura, rojo de sello y pocos colores de acento para las balas. Se dibuja a 640x360 y se amplía x2 (entero, sin suavizado).
- Fuentes pixel con licencia libre (D-021).
- Tambor, balas (cartuchos con color e icono), iconos de efecto, destellos y números dibujados por nosotros como sprites en código. Retratos y marcos de packs con licencia comercial, más adelante y con aprobación.
- **Ruleta:** el giro arranca rápido y frena con suavidad; un clic por cada recámara que pasa y un golpe seco al parar. También al cerrar una recarga.
- **Sonido:** packs CC0 de armas (disparo, clic, giro, carga de bala) y de interfaz (D-027).

## Pistoleros (Spec 006, D-057, no implementados)

- Cada personaje y cada rival tiene un monigote pixel art de pie junto a su tambor en el duelo, mirando al otro. En pequeño en la selección y en la carga.
- **Capas** en orden fijo: cuerpo, ropa, cara, sombrero y arma en la mano. Todas sobre la misma silueta base (40x56 en el lienzo de 640x360, proporciones cabezonas de unas 2,5 cabezas y sombrero grande; en el duelo se dibuja x3, 168 de alto, al menos tan alto como el tambor, D-061), así que cualquier sombrero o ropa encaja en cualquier cuerpo. El arma en la mano es la elegida.
- **Poses:** quieto (respira), disparar (retroceso y fogonazo), recibir daño (sacudida y destello), recargar, morir y celebrar al ganar. De 2 a 4 fotogramas cada una. La cara cambia de gesto con la pose: ceño quieto, ojos entornados y dientes al disparar, ojos cerrados y boca abierta al recibir daño.
- Las poses salen de los eventos de las reglas, como el tambor, y no cambian el resultado.
- Definiciones de capas y de cada pistolero en datos (`src/data/figures.lua`), no en el código de dibujo.
- **Arte:** por defecto, sprites propios con la técnica de `src/ui/sprites.lua` (rejillas con la paleta). Se decide con la captura de un solo pistolero (Spec 006, tarea 2) antes de dibujar el resto. Si no convence, se propone un pack con licencia comercial revisada y se adapta a la paleta; con un pack, los aspectos serían recolores y no piezas. Candidatos por verificar: "Free Cowboy Character Sprites Pixel Art" (craftpix.net), "Cowboy (Animated Pixel Art)" de SamuelLee (itch.io) y "Free CC0 2D & Pixel Character Sprite Sheets" de spritecanvas (itch.io, CC0, no western).
- La pantalla del duelo se reordena para hacerles sitio; el tambor puede encoger si sigue legible.

## Aspectos (Spec 006, D-059, no implementados)

- Aspectos de personaje (sombrero, ropa) y de arma (acabado de cada arma). Solo cambian el dibujo: ninguna regla los lee.
- Al menos 3 aspectos por capa además del base, definidos en datos (`src/data/cosmetics.lua`).
- Se desbloquean con logros sencillos y visibles: alcanzar una racha, derrotar a un jefe, ganar con cada personaje. La condición de cada uno se ve en la pantalla de aspectos.
- Pantalla de aspectos desde la selección, con el pistolero y el arma en grande. Al terminar una partida, aviso de lo desbloqueado.
- Lo desbloqueado, lo equipado y el silencio de música y efectos se guardan con `love.filesystem` en una versión nueva del guardado que lee la anterior sin perder la mejor racha.
- Sin tienda ni dinero real.

## Música (Spec 006, D-060, no implementada)

- Pista de fondo distinta para selección, carga, duelo, jefe, recompensa y eventos, y remates cortos de victoria y derrota. Si no hay pista adecuada para una pantalla, se reutiliza la de otra.
- Estilo: western tranquilo e instrumental ("lofi western"): guitarra, bajo y percusión suave. El duelo con más tensión, sin agudos que tapen los clics del tambor ni los disparos.
- Origen: pistas CC0 o CC-BY (con atribución), con la licencia completa leída y guardada en `assets/LICENSES.md`. El usuario las escucha y aprueba antes de entrar. Nada generado con planes que no permitan uso comercial (como el plan gratuito de Suno, descartado en la Spec 002).
- Fundido corto entre pantallas, bucle sin corte audible, volumen por debajo de los efectos.
- M silencia la música; otra tecla, los efectos. La preferencia se guarda. En `--test` y `--sim` no se carga audio.

## La calle y los dos saloones (Spec 007, D-076 a D-080, no implementados)

La primera pantalla es la calle del pueblo al atardecer, en pixel art con la paleta de cartel. Dos fachadas: **El Polvorín** (PvE, luz cálida) y **La Horca** (PvP, más oscura, con carteles de "Se busca" de los Most Wanted de la semana). Tu pistolero equipado está en la calle; izquierda y derecha (o ratón) eligen saloon, camina hasta la puerta y las puertas batientes se abren con su chirrido. Teclas directas (1 a 5) y un atajo para "jugar otra vez" siempre disponibles. Un letrero colgado da **Opciones**, **Aspectos**, **Créditos** y **Salir**. Si no convence el arte propio, se propone un pack de fondos con licencia comercial (aprobación del usuario).

### Opciones

Se guardan con `love.filesystem`. Cambiar la escala no cambia el lienzo de 640x360, solo cuánto se amplía.

| Grupo | Opciones |
| --- | --- |
| Vídeo | Pantalla completa o ventana, escala entera (x1 a x4), sincronía vertical |
| Audio | Volumen general, música y efectos por separado |
| Juego | Velocidad de animación (normal, rápida), sacudida de pantalla (0 a 100 %), mostrar ayudas |
| Accesibilidad | Reducir destellos, texto más grande donde quepa |
| Controles | Lista de teclas (sin reasignar al principio) |

### El Polvorín (PvE)

Cada elemento del saloon es una opción:

| Elemento | Qué hace |
| --- | --- |
| La barra | **Jugar**: empezar una racha, con personaje y arma |
| La pizarra | **Tus números**: mejor racha por personaje y arma, partidas, jefes vencidos, bala que más daño ha hecho, rival que más te ha ganado |
| El tablón | **Desafío del día**: misma semilla para todos, con personaje, arma y condiciones fijas, un intento al día. Se juega sin conexión; con conexión la puntuación subirá a la tabla (hito 6) |
| La mesa del fondo | **Práctica**: duelo suelto contra un rival a elegir, sin racha y sin desbloqueos |
| La pared de trofeos | Jefes vencidos y aspectos desbloqueados |

Los modos de partida son `pve`, `pvp`, `practice` y `daily`. `pve` no cambia respecto a la racha de la Spec 004.

### La Horca (PvP)

- **En directo primero, fotos de reserva.** Al entrar se busca rival en directo un tiempo corto (provisional 20 s). Si no aparece nadie, se ofrece retar a una foto o seguir esperando. No se cambia en silencio: la foto se marca siempre como "foto" y el rival en directo como "en directo". Las victorias de ambos tipos suman a la misma racha PvP; la ficha distingue cuántas fueron en directo.
- **Fotos:** el pistolero, aspecto, arma, cartuchera y carga de una partida real guardados al ganar un duelo (`run:to_data()`). La máquina dispara al rival con el bot y su carga guardada. Las fotos van primero (hacen falta como reserva y para construir el saloon sin servidor); después el servidor de fotos y tablas; por último el directo sobre ese servidor (hito 6).
- **Duelo en directo:** los dos cargan a la vez (tiempo máximo provisional 45 s), después turnos con reloj (provisional 20 s; si se acaba, dispara solo). Abandonar cuenta como derrota. El servidor ejecuta las reglas (puras) y decide; los clientes solo envían decisiones. LÖVE 11.5 trae `enet`, sin librerías nuevas.
- **Las mesas:** 4 a 6 pistoleros con nombre, personaje, arma, racha y recompensa (crece con su racha). Rachas parecidas a la tuya, uno algo por encima y otro algo por debajo. Botón "renovar" con espera.
- **El muro de "Se busca":** los 10 Most Wanted de la semana. Retarlos da un botín especial (4 balas) y, si les ganas, tu nombre aparece en el cartel como "el que cazó a X".
- **Tu ficha:** tu racha PvP, tu posición y cuántas veces te han retado.
- **Retar:** ves personaje, arma, racha y parte de su tambor (no su cartuchera completa); carga con tu cartuchera; duelo normal. Ganar: racha PvP +1, su recompensa y una foto tuya guardada. Perder: racha PvP a 0 y al rival se le apunta una defensa ganada ("Te retaron 5 veces, ganaste 4").
- **Racha PvP separada de la PvE:** sin eventos del camino ni jefes (duelo, recompensa, siguiente reto), siempre con la cartuchera inicial del personaje. La tabla ordena por mejor racha de la semana y se reinicia cada semana. Sin dinero real ni ventajas compradas.
- **Sin servidor** (antes del hito 6): fotos locales (tus partidas) y un conjunto de pistoleros de prueba marcados como "pistolero del pueblo" para no engañar a nadie.
- **Nombres de jugador:** una pantalla de nombre; la moderación se decide en la Spec del servidor.

### Orden de construcción

| Pieza | Depende de | Cuándo |
| --- | --- | --- |
| Calle, puertas, menú y opciones | Pistoleros (Spec 006) | Spec 007 |
| El Polvorín: jugar, números, práctica, trofeos | Estadísticas guardadas | Spec 007 |
| Desafío del día local | Semilla por fecha | Spec 007 |
| La Horca con fotos locales | `run:to_data()` | Spec 007 |
| Servidor (fotos de otros, tabla semanal, Most Wanted global, verificación) y PvP en directo | Decidir servicio y coste | Specs futuras, hito 6 |

Riesgos: la calle y los interiores son las imágenes más grandes del juego; los pistoleros del pueblo han de parecer jugadores; una combinación de personaje y arma dominante se notaría en el muro, así que la simulación debe medirlo antes.

## Legibilidad (obligatorio)

Cada disparo debe verse sin leer texto:
- Tambor grande, puntero claro, cada bala reconocible por forma, color e icono.
- Recámara gastada distinta de la vacía (casquillo oscuro frente a hueco limpio), en tu tambor y en lo visible del rival. Contador "Balas: N de M" bajo cada tambor, con M la capacidad del arma.
- Al disparar: giro hasta la recámara, nombre de la bala, número de daño, sacudida y sonido. Clic seco si está vacía o gastada.
- Botón "Recargar" (R) con su coste escrito, "pierdes el turno", oculto o apagado cuando no está permitido. Recarga obligatoria con cartel "SIN BALAS: RECARGA" antes de abrir la carga. Al recargar, cada bala entra con el sonido de carga y el tambor gira.
- Salud y escudo de ambos, grandes. Intención del rival a la vista, con icono propio para "Recarga". Registro con lo último que pasó.
- Spec 004: "Racha N" junto al título en carga, duelo y recompensa. Condición con icono y frase en la carga y en la columna central del duelo; con Tormenta, la intención sale como "?". Cartel "JEFE" antes de la carga de un jefe.

## Qué queremos averiguar

- Hito 1: ¿el duelo se entiende y se puede ganar? (respondido en parte: se entiende, pero era soso).
- Hito 2: ¿cargar tu propio tambor y verlo girar es satisfactorio? ¿Apetece otra partida?
- Spec 003: ¿recargar es una decisión? ¿Se hacen combos a propósito? ¿Se nota la diferencia entre personajes?
- Spec 004 (hito 3): ¿una racha engancha? ¿Apetece superar la mejor racha? ¿Eventos y condiciones hacen cargar distinto? ¿Algo parece injusto? Objetivo provisional con el bot: mediana de racha entre 4 y 8 por personaje y menos del 5 % de rachas por encima de 20.
- Spec 006: ¿el duelo se siente como un enfrentamiento entre pistoleros? ¿Las armas se juegan distinto? ¿Apetece desbloquear algún aspecto? ¿La música acompaña?
