# Requisitos: 002 Carga y sensación

Estado: borrador, pendiente de aprobación. Fuente: `Revolver/docs/DISENO.md` v0.2.

## Objetivo

Que cargar tu tambor y verlo girar sea satisfactorio y que el juego deje de verse y oírse soso, sin cambiar las reglas del duelo.

## Fuera de alcance

Racha infinita, fantasmas, tabla de resultados, red, nuevas balas, personajes o rivales, amuletos, retratos de packs, música, ajustes, guardado.

## Requisitos

### R1. Cartuchera
1. Cada personaje empieza con la cartuchera de `DISENO.md` (7 balas) y su carga inicial.
2. La cartuchera admite hasta 10 balas (`src/data/run.lua`).
3. La recompensa añade la bala elegida a la cartuchera. Con la cartuchera llena, el jugador elige qué bala sale o pasa.
4. La cartuchera, la carga y el personaje se pueden convertir a una tabla de datos simple y reconstruir sin pérdida (preparación para fantasmas, hito 4).

### R2. Carga
1. Antes de cada duelo hay una fase de carga: el tambor (6 recámaras) y la cartuchera.
2. Cada recámara tiene una bala de la cartuchera o está vacía. Una bala de la cartuchera solo puede estar en una recámara a la vez.
3. La carga empieza con la del duelo anterior, o con la inicial del personaje en el primer duelo. Si una bala de esa carga ya no está en la cartuchera, su recámara queda vacía.
4. Las reglas rechazan una carga no válida (bala que no se posee o repetida más veces de las que se tiene) sin cambiar el estado.
5. "Cerrar y girar" fija la carga y empieza el duelo con ella. El resto del duelo no cambia (Spec 001).
6. Con la misma semilla y las mismas decisiones (incluida la carga), el resultado es idéntico.

### R3. Bot y equilibrio
1. El bot carga su tambor con una regla sencilla (mejores balas, con El Chico la mejor en la recámara 1) y elige recompensa para la cartuchera.
2. `--sim 2000` informa como antes. La tasa de victoria de cada personaje queda entre el 30 % y el 60 %; si no, se ajustan números en `src/data/` y se registra en `DECISIONES.md`.

### R4. Pantalla de carga
1. Se ven el tambor abierto grande y la cartuchera en fila, con cada bala reconocible y su efecto al pasar el ratón.
2. Ratón: arrastrar una bala a una recámara; clic en una bala la pone en la primera recámara libre; clic en una recámara cargada la devuelve a la cartuchera. Teclado: números para elegir y Retroceso para quitar (detalle en el diseño).
3. Cada bala entra con sonido de carga y una pequeña animación.
4. Botón "Cerrar y girar" (Espacio). Se ve qué balas quedan fuera del tambor.

### R5. Estilo pixel art
1. Se dibuja todo en un lienzo de 640x360 ampliado x2 a 1280x720, con filtro sin suavizado y escala entera.
2. Paleta de cartel de "Se busca" definida en un solo archivo de datos; ningún color suelto en las pantallas.
3. Dos fuentes pixel (D-021): Monogram para inventario, descripciones, estadísticas, salud y efectos; Silkscreen para títulos, nombres de personajes, victoria y derrota. Licencias guardadas en el repositorio. Ambas muestran tildes, ñ, ¿ y ¡.
4. Sprites propios dibujados en código: tambor, cartucho por bala (forma y color), icono por efecto, puntero, destellos y números.
5. Las 5 pantallas (selección, carga, duelo, recompensa, final) usan el estilo y siguen cumpliendo la legibilidad de la Spec 001 (R8).

### R6. Giro de ruleta
1. El giro (inicio de duelo y giros voluntarios) arranca rápido y frena con suavidad hasta la recámara elegida por las reglas.
2. Suena un clic por cada recámara que pasa bajo el puntero y un golpe seco al parar.
3. La animación no cambia el resultado (Spec 001 R8.6).

### R7. Sonido
1. Disparo, clic de vacía, clic de giro, golpe de parada, carga de bala, impacto en escudo y botón de interfaz salen de packs CC0, con su licencia y origen guardados en `Revolver/assets/LICENSES.md`.
2. Si un sonido no tiene equivalente en los packs, se mantiene el generado.

## Criterio de éxito

El usuario juega dos partidas y dice si cargar el tambor y verlo girar le resulta satisfactorio y si el juego ya no le parece soso.
