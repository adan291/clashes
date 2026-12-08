# Requisitos: 001 Primer duelo

Estado: aprobado por el usuario (2026-12-08). Fuente: `Revolver/docs/DISENO.md`.

## Objetivo

Una partida completa de dos duelos y una recompensa que el usuario pueda jugar y entender sin explicaciones, para decidir si el tambor es divertido.

## Fuera de alcance

Ruta, tienda, dinero, amuletos, jefes, más personajes o balas, rivales que giran, guardado, ajustes, arte externo, música, exportación.

## Requisitos

### R1. Proyecto y comprobaciones
1. `lovec.exe Revolver --test` ejecuta todas las pruebas y devuelve 0 si pasan y 1 si alguna falla, sin abrir ventana.
2. `lovec.exe Revolver --frames N --shot archivo.png` arranca, guarda una captura en el fotograma N y sale con 0. Un error de Lua sale con 1 y su traza, sin la pantalla azul.
3. `tools/check.ps1` ejecuta pruebas, arranque con captura y simulación corta, y devuelve distinto de 0 si algo falla.

### R2. Tambor
1. 6 recámaras con bala o vacías, y un puntero.
2. Disparar resuelve la recámara del puntero y lo avanza (de 6 a 1).
3. Girar lleva el puntero a una recámara al azar con el generador del duelo. El orden de las balas no cambia.
4. Con la misma semilla y las mismas decisiones, el resultado es idéntico.

### R3. Duelo
1. Turnos alternos, empieza el jugador; los dos tambores giran al empezar.
2. El jugador puede girar hasta 2 veces por duelo antes de disparar; tras girar debe disparar o volver a girar.
3. Inicio de turno: quemaduras y mechas del que actúa, después se pierde su escudo.
4. Fin al llegar a 0; si ambos a la vez, gana el jugador.
5. Cada acción produce una lista ordenada de eventos con tipo, origen, destino y cantidad.

### R4. Balas
Las 8 balas y la vacía de `DISENO.md`, con el orden de cálculo de daño allí descrito. Cada bala tiene prueba propia.

### R5. Personajes y rivales
1. El Chico y El Tahúr con su salud, tambor inicial y regla (`DISENO.md`).
2. El Forastero y El Cuatrero con su tambor fijo; siempre disparan.
3. El jugador ve su tambor entero con la recámara actual y las dos siguientes resaltadas, y del rival solo la actual y la siguiente (D-015).

### R6. Partida
Elegir personaje, duelo 1, recompensa (1 de 3 balas en la recámara elegida, o pasar), duelo 2, pantalla final con "Otra partida". Al ganar un duelo se recuperan 4 de salud sin pasar del máximo (D-014).

### R7. Simulación
`--sim N` juega N partidas con un bot sencillo por personaje y muestra tasa de victoria, duración media en turnos y daño medio por turno. Sale con 0.

### R8. Presentación legible
1. Tambor grande con puntero; cada bala distinguible por color e icono o letra.
2. Al disparar: animación del giro hasta la recámara, nombre de la bala, número de daño flotante, sacudida breve y sonido; clic distinto si está vacía.
3. Salud y escudo de ambos en barras grandes. Intención del rival visible.
4. Registro con las 3 últimas acciones en lenguaje claro.
5. Controles: ratón y teclado (Espacio disparar, R girar). Siempre visibles solo los controles útiles en ese momento.
6. Las animaciones no cambian el resultado: solo reproducen los eventos de las reglas.

## Criterio de éxito del hito

El usuario juega dos partidas y sabe explicar qué pasó en cada disparo. Después dice si quiere una tercera.
