# Requisitos: 017 Armería y Horca aleatoria

Estado: **aprobada por delegación del usuario el 2026-12-21** (D-196 a D-205). El usuario aprobó las dos funciones y delegó los detalles en el diseñador ("como experto decide lo mejor para el juego"). Cada punto lleva su etiqueta: **Aprobado** (lo pidió o decidió el usuario), **Delegado** (lo decidió el diseñador por delegación; su D está en `DECISIONES.md`) o **Hipótesis** (se mide con `--sim` y se ajusta con su palanca).

Números en `src/data/`, `rules_version` 37 de partida (D-194, D-195). La Armería no cambia reglas; el modo al azar añade un modo de partida y una acción del registro.

## Situación que la motiva

- El juego tiene 15 balas, 4 armas y 6 combos, y solo se aprenden jugando o leyendo el registro. Fuera de una partida no hay ningún sitio para ver qué hace una bala ni qué parejas existen.
- La Horca solo tiene retos a fotos: la cartuchera es la inicial y las partidas se parecen. El usuario quiere un modo en el que todo salga al azar y se elijan las balas por turnos.

## Mensajes del usuario (mandan sobre cualquier resumen)

> Deberiamos agregar un boton en el inciio que sea cartuchera para poder ver todas las armas y las balas que pueden tener para que la gente vea combos y cosas.
>
> PVP o la Horca, deberia tener un modo random donde el rey de la pista fuera todo el rato random, salieran balas aleatorias basadas en su porcentaje, y se seleccionan balas una cada uno hasta que no queden.

Y en la segunda ronda: "7-[...] Y si yo pondria todo Random pero las armas las mismas, es decir personaje aleaotorio, las balas se cojen una cada turno, pero arma si sale trilladora, es trilladora para ambos." y "8- Armeria me gusta tienes razon. y quizas que vayan apareciendo al ver las balas en el juego y asi no spoileamos." Después: "Como experto en desarrollo de videjuegos y de balanceo, decide lo mejor para el juego y la jugabilidad".

## Objetivo

Una pantalla, la Armería, donde el jugador consulta lo que ya ha visto (balas, armas y combos) sin que le adelante lo que no ha visto. Y un modo de La Horca, Al azar, con personajes y arma sorteados y una elección de balas por turnos contra la máquina, que haga cada duelo distinto y pida decidir qué coger y qué dejar al rival.

## Pilares (`.kiro/steering/product.md`)

| Requisito | Pilar que refuerza |
| --- | --- |
| R1 a R5 Armería | Combinaciones (se ven las parejas y qué bala va con qué arma) y Legible en 10 segundos (qué hace cada bala, consultable fuera del duelo) |
| R2 y R3 Visto y tapado | Partidas cortas y distintas (descubrir algo nuevo da ganas de otra partida) |
| R6 y R7 Racha al azar con sorteo | Partidas cortas y distintas (cada duelo cambia personajes, arma y balas) |
| R8 y R9 Balas por turnos | Suerte que se controla (el sorteo es azar; qué coges, qué niegas al rival y cómo cargas lo decides tú) y Combinaciones (las balas valen según el arma y el personaje que te tocan) |
| R11 Pantalla del modo | Legible en 10 segundos |

## Fuera de alcance

- El Predicador: sigue bloqueado; no sale en el sorteo ni en la Armería.
- Cualquier otro multijugador: el modo al azar es contra la máquina, sin servidor, sin fotos y sin tablas en línea.
- Personajes en la Armería (sus rasgos ya se ven en la selección).
- Balas, armas, combos, rivales o rasgos nuevos; cambios de números de las balas o de las armas.
- Assets, librerías o fuentes nuevos: todo se dibuja con los sprites y la paleta de hoy.

## Definiciones

- **Entrada de la Armería:** una bala, un arma o un combo de los datos (`src/data/bullets.lua`, `weapons.lua`, `combos.lua`), más la Cuenta larga, que es una regla entre el Cierre y la Plata y no está en `combos.lua`.
- **Visto:** la entrada ya salió delante del jugador en el juego (R2). Se guarda para siempre.
- **Tapado:** cómo se dibuja una entrada no vista (R3).
- **Racha al azar:** la serie de duelos del modo Al azar; cada victoria suma 1 y la primera derrota la termina.
- **Sorteo:** al empezar cada duelo de la racha al azar, se sortean el personaje de cada lado, el arma de los dos y las balas que salen.
- **Base:** los Plomo que cada lado tiene antes de elegir (R8.1).
- **Elección por turnos:** los dos lados cogen de una en una las balas que salieron hasta que no queda ninguna (R9).

## Requisitos

### R1 Armería: acceso y contenido

- R1.1 **Aprobado.** Botón "Armería" en la pantalla de inicio (la calle), en el letrero junto a Opciones, Aspectos, Créditos y Salir. El nombre lo eligió el usuario: "Cartuchera" ya es la bolsa de balas del juego.
- R1.2 **Delegado (D-196).** Entrada "[R] Armería" en el letrero, entre Aspectos y Créditos. La tecla R abre la Armería desde la calle (si R ya se usa en la calle, la tarea elige otra letra libre y lo anota en `BITACORA.md`). Retroceso o Esc vuelven a la calle.
- R1.3 **Aprobado.** Muestra todas las armas y todas las balas con lo que hacen, y sus combos.
- R1.4 **Delegado (D-196).** Tres pestañas: Balas (15), Armas (4) y Combos (6: Mecha corta, Nudo, Salto de plata, Traca, Cuenta atrás y Cuenta larga). La lista sale de los datos, no de una lista escrita en la pantalla: una bala, un arma o un combo nuevos en `src/data/` aparecen sin tocar la pantalla.
- R1.5 **Delegado (D-196).** Ficha de cada entrada vista:
  - Bala: icono, nombre, rareza (marco y nombre, como en la recompensa), la descripción que ya usan la carga y la recompensa, de qué arma es si es bala de arma ("Solo sale con la Carabina") y los combos en los que entra.
  - Arma: dibujo del tambor (el de la selección), nombre, recámaras, balas por disparo, giros, salud y daño por impacto que cambia, ventaja e inconveniente (`pro` y `con`), condición de desbloqueo si sigue bloqueada, su bala de arma y lo que cambia en los combos.
  - Combo: las dos balas de la pareja con el cordón de la carga, qué hace y cómo cambia con cada arma ("Con la Trilladora: la quemadura dura 4 turnos", "Con la Recortada: no vale").
- R1.6 **Delegado (D-196).** La Armería no cambia nada del juego: solo enseña. No da ventaja ni desbloquea nada jugable, así que no es una meta-progresión nueva (`product.md`); lo que se rellena es información que el jugador ya vio.

### R2 Qué cuenta como visto

- R2.1 **Aprobado.** Cada arma, bala y combo aparece cuando el jugador lo ha visto en el juego.
- R2.2 **Delegado (D-197).** Una **bala** cuenta como vista cuando:
  - está en la cartuchera del jugador (las iniciales, Plomo y Fogueo, desde la primera partida);
  - se le ofrece (recompensa, vendedor, diligencia y las balas que salen en el modo al azar);
  - cualquiera de los dos lados la resuelve en un duelo (el disparo del rival también cuenta). Un clic de hueco o de Lazo no cuenta como resolver la bala.
- R2.3 **Delegado (D-197).** Un **arma** cuenta como vista cuando empieza un duelo en el que la lleva cualquiera de los dos lados. El revólver, desde la primera partida.
- R2.4 **Delegado (D-197).** Un **combo** cuenta como visto cuando salta en un duelo (evento `combo`, de cualquier lado) o cuando el jugador cierra una carga con la pareja montada y válida con su arma (ya le salió el cordón en la carga). La **Cuenta larga** cuenta como vista cuando el Cierre y la Plata están vistos: es una regla entre dos balas, sin posición.
- R2.5 **Delegado (D-197).** Cuenta en todos los modos: El Camino, la racha, el desafío del día, la práctica, los retos de La Horca y el modo al azar. En la práctica no se guarda progreso, pero lo visto es información y no progreso: se guarda también.
- R2.6 **Delegado (D-197).** Lo visto se apunta en reglas puras a partir de los eventos y del estado de la partida, no desde la pantalla. No cambia ningún evento ni el resultado de ninguna partida (huella igual).

### R3 Tapado

- R3.1 **Aprobado.** Lo que no ha visto sale tapado, para no adelantar nada.
- R3.2 **Delegado (D-198).** Una entrada tapada se dibuja como silueta oscura con "?" y nombre "???", sin rareza, sin números y sin descripción. Debajo, la pista de cómo se descubre:
  - Bala: "Aparece cuando la dispares, te la disparen o te la ofrezcan."
  - Arma: "Aparece cuando juegues con ella o contra quien la lleve."
  - Combo: "Aparece cuando salte en un duelo o lo montes en tu carga."
- R3.3 **Delegado (D-198).** Dentro de una ficha vista, lo que nombra a otra entrada no vista también se tapa: un combo con una bala no vista dibuja esa bala tapada; la línea de un arma no vista en un combo dice "Con un arma que no has visto: ..." sin el efecto; una bala de arma con el arma no vista dice "Solo sale con un arma que no has visto"; la lista de combos de una bala dice "1 combo sin descubrir".
- R3.4 **Delegado (D-198).** Cada pestaña dice cuántas lleva vistas: "Balas: 9 de 15".

### R4 Guardado de lo visto

- R4.1 **Aprobado.** Lo visto se guarda en el progreso sin romper los guardados actuales.
- R4.2 **Delegado (D-199).** `best.txt` pasa a la versión 5, con tres grupos nuevos de una línea por entrada (`seenbullet.<id>=1`, `seenweapon.<id>=1`, `seencombo.<id>=1`) y la mejor racha al azar (`azar.best=N`, R10). Las versiones 1 a 4 se leen y se migran al guardar, como hoy.
- R4.3 **Delegado (D-199).** Migración: si el guardado viejo tiene alguna partida (alguna mejor racha mayor que 0 o `stats.games` mayor que 0), quedan vistas todas las balas, combos y armas salvo las armas aún bloqueadas, sus balas de arma y los combos propios de esas armas. Si no tiene ninguna, solo el equipo inicial (R2.2, R2.3). Quien ya jugó antes de la Armería no la encuentra vacía.
- R4.4 **Delegado (D-199).** Un id con formato válido que ya no existe en los datos no invalida el archivo: se conserva y la pantalla lo ignora. Cualquier otra línea no válida sigue invalidando el archivo entero, como hoy.
- R4.5 **Delegado (D-199).** Lo visto se guarda en los mismos momentos en que hoy se guarda el progreso (fin de duelo, fin de partida, La Horca) y también al abandonar una partida (con Esc), porque no es una recompensa. No va en las fotos, ni en `run:to_data()`, ni en el registro de acciones.

### R5 Pantalla de la Armería

- R5.1 **Delegado (D-196).** A la izquierda, la rejilla de la pestaña (iconos de 15 balas en 5 columnas, 4 armas, 6 combos con sus dos balas). A la derecha, la ficha de la entrada marcada. Arriba, las pestañas con su cuenta.
- R5.2 **Delegado (D-196).** Teclas: 1, 2 y 3 (o Q y E) cambian de pestaña; flechas mueven la marca; ratón: pasar por encima marca y clic en una pestaña la abre. Retroceso o Esc, a la calle. La ayuda de abajo lo dice.
- R5.3 Todo el texto cabe en su caja a 640x360 (sin cortes ni solapes), comprobado con captura.

### R6 Modo al azar: qué es

- R6.1 **Aprobado.** Un modo nuevo dentro de La Horca, con personajes al azar para los dos lados y la misma arma, sacada al azar, para los dos.
- R6.2 **Delegado (D-200).** Es una racha, "rey de la pista": cada duelo trae un sorteo nuevo (personajes, arma y balas) y una elección por turnos nueva. Ganar suma 1 a la racha al azar y lleva al sorteo siguiente; perder la termina.
- R6.3 **Delegado (D-200).** Se juega contra la máquina: el rival es un pistolero sorteado que elige sus balas y dispara con el bot de las fotos de La Horca, con el rasgo de su personaje. Se llama por su personaje ("Juana Desastre").
- R6.4 **Delegado (D-200).** Cada duelo empieza con la salud entera de cada lado (personaje más `max_hp_mod` del arma, como en los retos de La Horca). Sin jefes, eventos del camino, condiciones, sucesos, recompensas ni mejoras: lo que cambia entre duelos es el sorteo.
- R6.5 **Delegado (D-200).** Quien empieza el duelo es el jugador, como en todos los modos; el límite de un disparo del primer turno (D-167) vale igual.

### R7 Sorteo de personajes y arma

- R7.1 **Delegado (D-201).** Los personajes salen de los de la selección (`Characters.order`, hoy 4) y son distintos entre sí, para que se distingan en el duelo.
- R7.2 **Aprobado.** El arma es la misma para los dos ("si sale trilladora, es trilladora para ambos").
- R7.3 **Delegado (D-201).** El arma sale con la misma probabilidad de las 4 (`Weapons.order`), también las que el jugador aún no ha desbloqueado: es un reto de azar que no da progreso, como el desafío del día (que ya puede traer un arma bloqueada).
- R7.4 La aleatoriedad sale solo del generador con semilla de la racha, en un orden fijo (design.md). Misma semilla y mismas elecciones, mismo sorteo y mismo duelo.

### R8 Balas que salen

- R8.1 **Delegado (D-202).** Cada lado tiene una base de Plomo antes de elegir: la mitad de las recámaras del arma, redondeada hacia abajo. Sin base, una cartuchera de Esquiva y Whisky puede dejar un duelo sin fin (medida R3.4 de la Spec 015) y el Plomo es la referencia con la que se comparan las demás.
- R8.2 **Aprobado.** Salen balas al azar según su rareza (`src/data/rarities.lua`).
- R8.3 **Delegado (D-202).** Cada lado elige tantas balas como le faltan para llenar el tambor más una de reserva (recámaras - base + 1). Salen el doble.

| Arma | Recámaras | Base de Plomo (cada lado) | Balas que salen | Elige cada lado | Cartuchera de cada lado |
| --- | --- | --- | --- | --- | --- |
| Revólver | 6 | 3 | 8 | 4 | 7 |
| Recortada | 2 | 1 | 4 | 2 | 3 |
| Carabina | 8 | 4 | 10 | 5 | 9 |
| Trilladora | 9 | 4 | 12 | 6 | 10 |

- R8.4 **Delegado (D-202).** Las balas salen del mismo grupo que la recompensa (`reward_pool`) más la bala del arma sorteada (`weapon_pool`), cada una con el peso de su rareza (`weight` de `rarities.lua`, como en las ofertas normales). Plomo y Fogueo no salen (no tienen rareza). Como mucho 2 copias de una misma bala en un sorteo.
- R8.5 **Delegado (D-202).** Todas las balas que salen se ven desde el principio, ordenadas por rareza (de Legendaria a Común) y, dentro de la rareza, en el orden de `reward_pool`.
- R8.6 Los números de R8.1, R8.3 y R8.4 (parte de la base, reserva, tope de copias) viven en `src/data/` y ninguna regla nombra un arma.

### R9 Elección por turnos

- R9.1 **Aprobado.** Los dos eligen de una en una, por turnos, hasta que no quedan.
- R9.2 **Delegado (D-203).** Elige primero el rival: compensa que el jugador dispare primero. La pantalla lo dice ("El rival elige primero; tú disparas primero").
- R9.3 **Aprobado.** El rival elige con el bot. **Delegado (D-203):** coge la bala que más vale para su personaje y su arma según los valores que el bot ya usa en la recompensa; en empate, la primera de la lista. Es determinista.
- R9.4 **Delegado (D-203).** Lo que coge cada lado se ve en su columna durante toda la elección; en el duelo, el tambor del rival se ve como siempre (intención y siguiente).
- R9.5 Una elección no válida (bala ya cogida, fuera del turno, fuera de la lista) se rechaza sin cambiar nada.
- R9.6 **Hipótesis (D-203).** Con el bot en los dos lados, el lado del jugador gana entre el 50 y el 60 % de los duelos en total y entre el 45 y el 65 % con cada arma (`--sim`). Palancas, por orden: quién elige primero y la parte de la base. Si tras dos ajustes no entra, se deja con su número en `BITACORA.md`.

### R10 Qué cuenta

- R10.1 **Delegado (D-204).** La racha al azar tiene su mejor marca propia (`azar.best`), que se ve en La Horca junto al botón del modo y en el final.
- R10.2 **Delegado (D-204).** No cuenta para la racha PvP ni su mejor marca, la mejor racha de los personajes, el piano, los desbloqueos de armas y aspectos, las fotos ni el muro de Most Wanted. Sí cuenta para la Armería (R2.5).
- R10.3 **Delegado (D-204).** Esc durante el modo pregunta "¿Abandonar la partida?", como en los retos de La Horca; abandonar termina la racha y guarda su mejor marca con los duelos ganados.

### R11 Pantalla del modo al azar

- R11.1 **Delegado (D-205).** En La Horca, botón "[Z] Al azar" junto a "Buscar duelo en directo", con "Mejor: N".
- R11.2 **Delegado (D-205).** Sorteo: los dos pistoleros (tú a la izquierda, el rival a la derecha) y el arma de los dos en el centro, con su nombre, salud y rasgo. Se descubren con una animación corta (menos de 1 s; con "Reducir destellos", sin parpadeo). Intro sigue.
- R11.3 **Delegado (D-205).** Elección por turnos: las balas que salieron en el centro como tarjetas con el marco de su rareza; tu cartuchera a la izquierda y la del rival a la derecha (base y elegidas). Titular "Te toca elegir (2 de 4)" o "Elige el rival...". La tarjeta marcada muestra su descripción abajo. Flechas e Intro, o ratón. La elección del rival se ve: su tarjeta se resalta un momento y pasa a su columna. Al acabar, "[Intro] A cargar".
- R11.4 **Delegado (D-205).** Carga y duelo son las pantallas de siempre, con "Al azar: racha N" donde hoy sale la racha. Tras ganar, "Ganas: racha al azar N" e Intro lleva al sorteo siguiente; tras perder, el final con la racha al azar y su mejor marca.
- R11.5 Las 12 tarjetas de la Trilladora caben a 640x360 sin solaparse, comprobado con captura.

### R12 Lo que no se rompe

- R12.1 Las partidas de los modos de hoy dan los mismos eventos (huella de `tests/golden` igual para ellas). El modo al azar sube `rules_version` (modo y acción nuevos) y añade su caso a la huella a propósito (`--golden write`), dicho en `BITACORA.md`.
- R12.2 Determinismo y repetición: con la semilla y las acciones (elecciones, cargas y acciones del duelo) el modo al azar se repite igual.
- R12.3 Las reglas leen campos de `src/data/`, nunca ids de balas, armas ni personajes (D-058, D-160). Reglas puras sin `love.graphics`, `love.audio` ni `love.window`.
- R12.4 Los guardados de hoy (versiones 1 a 4) se leen sin perder nada.
