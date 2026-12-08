# Revolver: diseño

Estado: borrador v0.1, pendiente de aprobación del usuario. Todos los números son provisionales y vivirán en `src/data/`.

## Gancho

Tu revólver es tu mazo. Seis recámaras, seis balas con efectos. El tambor gira al azar y tú decides qué cargas, en qué orden y cuándo arriesgarte a girar otra vez.

## Partida (hito 1)

1. Eliges personaje.
2. Duelo 1 contra el Forastero.
3. Recompensa: eliges 1 de 3 balas y la cargas en la recámara que quieras (sustituye a la que había), o pasas.
4. Duelo 2 contra el Cuatrero.
5. Pantalla final: ganado o perdido, resumen y "Otra partida".

Al ganar un duelo recuperas 4 de salud, sin pasar del máximo (D-014). Más adelante habrá ruta, saloon, amuletos y jefes (ver `ROADMAP.md`).

## El tambor

- 6 recámaras en círculo, numeradas 1 a 6. Cada una tiene una bala o está vacía.
- Un puntero marca la recámara que dispara. Al disparar, el puntero avanza a la siguiente (de la 6 a la 1).
- **Girar** pone el puntero en una recámara al azar. El orden de las balas nunca cambia: girar solo cambia por dónde empiezas.
- Al empezar cada duelo, ambos tambores giran.

## El duelo

Por turnos. Empieza el jugador.

**Turno del jugador.** Ve su tambor entero, con la recámara actual y las dos siguientes resaltadas. Elige:
- **Disparar**: se resuelve la bala actual y el puntero avanza. Termina su turno.
- **Girar**: gasta un giro (2 por duelo) y el puntero va a una recámara al azar. Después debe disparar o volver a girar si le quedan giros.

**Turno del rival.** Dispara su recámara actual. El jugador siempre ve la bala actual y la siguiente del rival (su intención), así que puede prepararse.

**Inicio de cada turno:** se aplican quemaduras y mechas (ver balas) del que va a actuar.

**Fin:** quien llega a 0 de salud pierde. Si ambos llegan a 0 en la misma resolución, gana el jugador.

**Escudo:** absorbe daño antes que la salud. El escudo de un tirador se pierde al empezar su siguiente turno.

## Balas iniciales (8)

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

Orden de cálculo del daño: base, más bonificaciones (Rebote, personaje), menos escudo, a la salud. Todo ataque se resuelve en el orden de esta lista y genera eventos visibles.

## Personajes (2)

| Personaje | Salud | Tambor inicial | Regla propia |
| --- | --- | --- | --- |
| El Chico | 10 | Plomo, Plomo, Rebote, Fogueo, Plomo, vacía | La recámara 1 dispara dos veces seguidas (la bala se resuelve dos veces) |
| El Tahúr | 10 | Plomo, Fogueo, Doble, Plomo, Rebote, vacía | Al girar, ve dos resultados al azar y elige uno |

## Rivales (2)

| Rival | Salud | Tambor (fijo) | Comportamiento |
| --- | --- | --- | --- |
| El Forastero | 12 | Plomo, vacía, Plomo, Fogueo, vacía, Plomo | Siempre dispara |
| El Cuatrero | 14 | Fuego, Plomo, Dinamita, vacía, Doble, Fogueo | Siempre dispara |

Los rivales no giran en el hito 1.

## Recompensa

Tras ganar el duelo 1: 3 balas distintas al azar entre Rebote, Doble, Fuego, Dinamita, Punta hueca y Plata. Eliges una y su recámara, o pasas.

## Legibilidad (obligatorio)

Lo que aprendimos de FrontierGame. Cada disparo debe verse sin leer texto:
- El tambor se ve grande, con el puntero claro y la bala de cada recámara reconocible por color e icono.
- Al disparar: el tambor gira hasta la recámara, sale el nombre de la bala, número de daño flotando, sacudida y sonido. Clic seco si está vacía.
- Barra de salud y escudo de ambos, grandes.
- La intención del rival a la vista.
- Una línea de registro con lo último que pasó ("Plomo: 2 de daño al Forastero").

## Qué queremos averiguar en el hito 1

¿Decidir cuándo girar y en qué recámara poner la bala nueva es interesante? ¿Apetece otra partida?
