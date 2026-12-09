# Requisitos: 007 Calle y saloones

Estado: aprobada por el usuario (2026-12-09). Fuente: `Revolver/docs/propuestas/007-menu-y-saloones.md` (secciones 1 a 4 y 7). Va después de la Spec 006 (pistoleros visibles y aspectos).

## Objetivo

Que el juego empiece en una calle con dos saloones, que El Polvorín reúna todo el juego contra el pueblo y que La Horca funcione entera con fotos locales, preparada para conectarse a un servidor más adelante.

## Fuera de alcance

Servidor, fotos de otros jugadores, tabla global, Most Wanted global, PvP en directo, códigos de duelo, reasignar teclas. Todo eso va en Specs del hito 6.

## Requisitos

### R1. La calle
1. Es la primera pantalla. Fondo de calle con las fachadas de El Polvorín y La Horca y el pistolero del jugador con su aspecto equipado.
2. Izquierda y derecha (o ratón) eligen saloon; Intro o clic hace que el pistolero camine hasta la puerta, se abren las puertas batientes con su sonido y se entra.
3. Letrero con Opciones, Aspectos (pantalla de la Spec 006), Créditos y Salir. Teclas directas para cada uno.
4. La fachada de La Horca muestra carteles de "Se busca" con las mejores fotos locales.

### R2. Opciones
1. Vídeo: pantalla completa o ventana, escala entera (x1 a x4), sincronía vertical.
2. Audio: volumen general, música y efectos por separado.
3. Juego: velocidad de animación (normal o rápida), sacudida de pantalla (0 a 100 %), ayudas sí o no. Accesibilidad: reducir destellos.
4. Lista de teclas (solo consulta).
5. Todo se guarda y se aplica al arrancar. El lienzo sigue siendo 640x360.

### R3. El Polvorín (PvE)
1. Interior con elementos que son opciones: barra (jugar racha), pizarra (tus números), tablón (desafío del día), mesa (práctica), pared (trofeos). Teclas directas 1 a 5.
2. Tus números: mejor racha por personaje y arma, partidas, jefes vencidos, mejor bala, rival que más te ha ganado. Guardados con `love.filesystem`.
3. Desafío del día: semilla, personaje, arma y condición del duelo 1 derivados de la fecha local; un intento al día; se guarda el resultado.
4. Práctica: un duelo suelto contra un rival elegido, sin racha, sin desbloqueos ni estadísticas.
5. Trofeos: jefes vencidos y aspectos desbloqueados.

### R4. La Horca (PvP con fotos locales)
1. Al ganar un duelo en cualquier modo se guarda una foto: nombre del jugador, personaje, aspecto, arma, cartuchera, carga y racha en ese momento (`run:to_data()` ampliado). Límite de fotos guardadas (provisional 200, se descartan las más antiguas).
2. Además hay un conjunto fijo de "pistoleros del pueblo" en datos (provisional 20), con nombres, aspectos y rachas variadas, marcados siempre como del pueblo.
3. Dentro: de 4 a 6 pistoleros en mesas, elegidos por racha cercana a la tuya más uno por encima y uno por debajo, cada uno con nombre, personaje, arma, racha y recompensa. "Renovar" la sala con un tiempo de espera.
4. Muro de "Se busca" con las 10 fotos de racha más alta.
5. Ficha de un pistolero: personaje, arma, racha y las 2 primeras recámaras de su carga. Botón Retar.
6. Retar: carga con tu cartuchera PvP y duelo normal; el rival dispara su foto con el bot y recarga con su carga guardada.
7. Racha PvP separada: empieza con la cartuchera inicial del personaje, sin eventos ni jefes; recompensa tras cada victoria; derrota la reinicia. Mejor racha PvP guardada aparte.
8. Ganar a un Most Wanted da un botín especial (provisional: elegir entre 4 balas en vez de 3).
9. Todo el acceso a fotos pasa por un módulo con dos funciones (`list(filtro)` y `save(foto)`) para que el servidor del hito 6 pueda sustituir la versión local sin tocar las pantallas.

### R5. Nombre del jugador
1. La primera vez que se entra en La Horca se pide un nombre (3 a 16 caracteres, letras, números y espacios). Se puede cambiar en Opciones.

## Criterio de éxito

El usuario entra por las dos puertas, juega una racha PvE, un desafío del día y una racha PvP de al menos 3 retos, y dice si la calle y los saloones dan ganas de volver y si los retos de La Horca se sienten distintos a la racha PvE.
