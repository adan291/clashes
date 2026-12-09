# Revolver: diseño

Estado: v0.2. Hito 1 implementado; los cambios del hito 2 (cartuchera, carga y estilo) están pendientes de la Spec `002-carga-y-sensacion`. Todos los números son provisionales y viven en `src/data/`.

## Gancho

Tu revólver es tu mazo. Seis recámaras, seis balas con efectos. Tú eliges qué balas metes y en qué orden, cierras el tambor, gira como una ruleta y empieza el duelo.

## Visión a largo plazo (aprobada, no implementada)

- **Racha:** la partida es una racha de duelos. Cada victoria suma +1, da recompensa y sigues; la partida acaba al perder. La racha final va a una tabla de resultados.
- **Rivales de otros jugadores (multijugador asíncrono):** al ganar un duelo se guarda una foto de tu cartuchera, tu carga y tu personaje. Los rivales de otros jugadores son esas fotos, emparejadas por racha, disparadas por la máquina.
- **Most Wanted:** las fotos de las rachas más largas aparecen como jefes con cartel de "Se busca" y botín especial.
- **PvE:** rivales diseñados por nosotros, sin conexión.
- **PvP en directo:** fuera de alcance salvo decisión posterior.
- **Requisito desde ya:** las reglas son deterministas (misma semilla y mismas decisiones, mismo resultado) y la cartuchera y la carga se pueden guardar como datos. Así el servidor podrá repetir un duelo para detectar trampas.

## Partida actual (hito 1 y 2)

1. Eliges personaje.
2. **Carga** (hito 2): metes balas de tu cartuchera en el tambor.
3. Duelo 1 contra el Forastero.
4. Recompensa: eliges 1 de 3 balas, que va a tu cartuchera, o pasas. Recuperas 4 de salud, sin pasar del máximo (D-014).
5. Carga y duelo 2 contra el Cuatrero.
6. Pantalla final: ganado o perdido, resumen y "Otra partida".

## Cartuchera y carga (hito 2)

- **Cartuchera:** las balas que posees, hasta 10. Cada personaje empieza con 7 (tabla de personajes).
- **Carga:** antes de cada duelo ves el tambor abierto y tu cartuchera. Pones balas en las recámaras que quieras y en el orden que quieras; puedes dejar recámaras vacías. Las balas que no cargas no se usan en ese duelo.
- La carga empieza rellena con la del duelo anterior (o la inicial del personaje), para que no sea pesada; solo cambias lo que quieras.
- **Cerrar y girar:** el tambor se cierra, gira como una ruleta y empieza el duelo.
- **Recompensa:** la bala nueva va a la cartuchera. Si está llena, eliges qué bala sale o pasas.
- El tambor no se toca durante el duelo.

## El tambor

- 6 recámaras en círculo, numeradas 1 a 6. Cada una tiene una bala o está vacía.
- Un puntero marca la recámara que dispara. Al disparar, el puntero avanza a la siguiente (de la 6 a la 1).
- Las balas no se gastan al disparar: cada recámara conserva su bala todo el duelo y, tras la 6, vuelve a disparar la 1.
- **Girar** pone el puntero en una recámara al azar. El orden de las balas nunca cambia: girar solo cambia por dónde empiezas.
- Al empezar cada duelo, ambos tambores giran.

## El duelo

Por turnos. Empieza el jugador.

**Turno del jugador.** Ve su tambor entero, con la recámara actual y las dos siguientes resaltadas. Elige:
- **Disparar**: se resuelve la bala actual y el puntero avanza. Termina su turno.
- **Girar**: gasta un giro (2 por duelo) y el puntero va a una recámara al azar. Después debe disparar o volver a girar si le quedan giros.

**Turno del rival.** Dispara su recámara actual. El jugador ve la bala actual y la siguiente del rival (su intención).

**Inicio de cada turno:** se aplican quemaduras y mechas del que va a actuar; después pierde su escudo (D-010).

**Fin:** quien llega a 0 de salud pierde. Si ambos llegan a 0 en la misma resolución, gana el jugador.

**Escudo:** absorbe daño antes que la salud.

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
| Plata | 1 de daño más 1 por cada recámara vacía de tu tambor |
| (vacía) | Clic. No pasa nada |

Orden de cálculo del daño: base, más bonificaciones (Rebote, personaje), menos escudo, a la salud. Casos límite en D-009 a D-011.

## Personajes (2)

| Personaje | Salud | Cartuchera inicial (hito 2) | Carga inicial | Regla propia |
| --- | --- | --- | --- | --- |
| El Chico | 10 | Plomo x4, Rebote, Fogueo x2 | Plomo, Plomo, Rebote, Fogueo, Plomo, vacía | La recámara 1 dispara dos veces seguidas |
| El Tahúr | 10 | Plomo x3, Fogueo x2, Doble, Rebote | Plomo, Fogueo, Doble, Plomo, Rebote, vacía | Al girar, ve dos resultados al azar y elige uno |

Con la carga libre, El Chico decide qué bala pone en la recámara 1: es su decisión propia.

## Rivales (2)

| Rival | Salud | Tambor (fijo) | Comportamiento |
| --- | --- | --- | --- |
| El Forastero | 12 | Plomo, vacía, Plomo, Fogueo, vacía, Plomo | Siempre dispara |
| El Cuatrero | 14 | Fuego, Plomo, Dinamita, vacía, Doble, Fogueo | Siempre dispara |

## Recompensa

Tras ganar un duelo: 3 balas distintas al azar entre Rebote, Doble, Fuego, Dinamita, Punta hueca y Plata. Eliges una (a la cartuchera) o pasas.

## Estilo (hito 2)

- **Pixel art con paleta de cartel de "Se busca":** papel sepia, tinta marrón oscura, rojo de sello y pocos colores de acento para las balas. Se dibuja a 640x360 y se amplía x2 (entero, sin suavizado).
- Fuente pixel con licencia libre (OFL o CC0).
- Tambor, balas (cartuchos con color e icono), iconos de efecto, destellos y números dibujados por nosotros como sprites en código. Retratos y marcos de packs con licencia comercial, más adelante y con aprobación.
- **Ruleta:** el giro arranca rápido y frena con suavidad; un clic por cada recámara que pasa y un golpe seco al parar.
- **Sonido:** pack CC0 de armas (disparo, clic, giro, carga de bala) y de interfaz.

## Legibilidad (obligatorio)

Cada disparo debe verse sin leer texto:
- Tambor grande, puntero claro, cada bala reconocible por forma, color e icono.
- Al disparar: giro hasta la recámara, nombre de la bala, número de daño, sacudida y sonido. Clic seco si está vacía.
- Salud y escudo de ambos, grandes. Intención del rival a la vista. Registro con lo último que pasó.

## Qué queremos averiguar

- Hito 1: ¿el duelo se entiende y se puede ganar? (respondido en parte: se entiende, pero era soso).
- Hito 2: ¿cargar tu propio tambor y verlo girar es satisfactorio? ¿Apetece otra partida?
