# Producto: Revolver (nombre provisional)

Roguelike de duelos en el Salvaje Oeste para un jugador, en 2D. El tambor de 6 recámaras es el mazo: cada recámara lleva una bala con un efecto. Antes de cada disparo el tambor gira al azar, pero el orden relativo de las balas se conserva. Construir un orden que funcione con cualquier giro es la decisión central.

Diseño completo: `Revolver/docs/DISENO.md`. Si hay conflicto, gana ese documento.

## Pilares

- **Legible en 10 segundos.** Cada disparo se ve, se nota y se explica en pantalla. Si el jugador no entiende qué pasó, es un error.
- **Suerte que se controla.** El giro es aleatorio. El jugador decide el orden, el contenido y cuándo arriesgar.
- **Combinaciones.** El valor de una bala depende de sus vecinas y del personaje.
- **Partidas cortas y distintas.** Rejugar debe apetecer.

## Alcance

Se trabaja por hitos de `Revolver/docs/ROADMAP.md`. Dentro de alcance por petición del usuario (D-059): una meta-progresión mínima, solo desbloqueos de aspectos y armas por logros visibles. Fuera de alcance hasta que se apruebe: multijugador, cualquier otra meta-progresión, tienda de cosméticos o dinero real, 3D, idiomas además del español.

La pregunta que decide si el proyecto sigue: tras el hito 1, ¿el usuario quiere jugar otra partida sin que se lo pidan?
