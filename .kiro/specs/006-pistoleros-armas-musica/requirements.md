# Requisitos: 006 Pistoleros, armas y música

Estado: borrador, pendiente de aprobación. Pedido por el usuario el 2026-12-09: ver a los personajes (para poder ponerles aspectos), armas distintas con ventajas e inconvenientes, aspectos de arma y música de fondo por pantalla.

## Objetivo

Que el duelo se vea como dos pistoleros enfrentados y no solo como dos tambores, que elegir arma sea una decisión de partida, que haya algo que desbloquear entre partidas y que cada pantalla tenga su música.

## Fuera de alcance

Tienda o dinero real, aspectos que cambien reglas, red, armas además de las 4 listadas, animaciones de cuerpo completo (correr, saltar), voces.

## Requisitos

### R1. Pistoleros visibles por capas
1. Cada personaje y cada rival tiene un monigote pixel art dibujado junto a su tambor en el duelo, y en pequeño en la selección y en la carga.
2. El monigote se compone de capas en orden fijo: cuerpo, ropa, cara, sombrero y arma en la mano. Cada capa es un sprite independiente sobre una misma silueta base, así que cualquier sombrero o ropa encaja en cualquier cuerpo.
3. Animaciones mínimas: quieto (respira), disparar (retroceso y fogonazo), recibir daño (sacudida y destello), recargar, morir, y celebrar al ganar. El arma en la mano cambia según el arma elegida (R3).
4. Las animaciones salen de los eventos de las reglas (como el tambor, Spec 001 R8.6) y no cambian el resultado.
5. Las definiciones de capas y de cada pistolero están en datos (`src/data/figures.lua`), no en el código de dibujo.

### R2. Origen del arte
1. Opción por defecto: sprites propios con la misma técnica de `src/ui/sprites.lua` (rejillas con la paleta), lo que garantiza que todas las capas comparten silueta y paleta.
2. Si el resultado no convence al usuario en la captura de la tarea 2, se propone un pack con licencia comercial revisada (candidatos en el diseño) y se adapta a la paleta. Ningún asset entra sin aprobación ni sin su licencia en `assets/LICENSES.md`.

### R3. Armas jugables
1. Cuatro armas, elegidas en la selección junto al personaje, con parámetros en `src/data/weapons.lua`:

| Arma | Ventaja | Inconveniente |
| --- | --- | --- |
| Revólver | Equilibrado: 6 recámaras, 2 giros, recarga 1 turno | Ninguna especial |
| Recortada | 2 caños; en tu turno eliges disparar uno o los dos a la vez (las dos balas se resuelven seguidas) | Recarga cada 1 o 2 disparos; 0 giros |
| Carabina | 8 recámaras en fila, no gira: control total del orden | No vuelve de la última a la primera: al llegar al final hay que recargar; 0 giros |
| Trilladora | 12 recámaras, cada disparo resuelve 3 seguidas | Recargar cuesta 2 turnos; 0 giros; -2 de salud máxima por el peso |

2. Las reglas de la Spec 003 (arma como datos) se amplían con los parámetros necesarios: `circular`, `shots_per_fire`, `can_fire_all`, `reload_turns`, `max_hp_mod`. Ninguna regla menciona un arma por su nombre.
3. La carga y el tambor dibujado se adaptan a la capacidad y la disposición del arma (círculo o fila).
4. El bot sabe jugar las 4 armas. `--sim` informa por personaje y arma.
5. Equilibrio: ninguna combinación de personaje y arma tiene una racha mediana más del doble que la peor (con el bot). Ajustes en datos con decisión registrada.
6. Desbloqueo: el revólver está disponible desde el principio; cada otra arma se desbloquea al alcanzar una mejor racha (provisional: 3, 6 y 10 con cualquier personaje).

### R4. Aspectos
1. Aspectos de personaje (sombrero, ropa) y de arma (acabado del revólver y de las demás) que solo cambian el dibujo. Ninguna regla los lee.
2. Al menos 3 aspectos por capa al empezar, más el aspecto base. Definidos en datos.
3. Se desbloquean por logros sencillos y visibles: alcanzar una racha, derrotar a un jefe, ganar con cada personaje. La condición de cada aspecto se ve en la pantalla de aspectos.
4. Lo desbloqueado y lo equipado se guarda con `love.filesystem` (`src/save.lua`, nueva versión del formato que lee la anterior sin perder la mejor racha).
5. Pantalla de aspectos accesible desde la selección, con el monigote y el arma en grande.

### R5. Música
1. Música de fondo distinta para: selección, carga, duelo, jefe, recompensa y eventos, y remates cortos para victoria y derrota.
2. Estilo: western tranquilo e instrumental ("lofi western"): guitarra, bajo, percusión suave; el duelo con más tensión pero sin agudos que tapen los clics del tambor y los disparos.
3. Origen: pistas con licencia CC0 o CC-BY (con atribución) revisadas y guardadas en `assets/LICENSES.md`. No se usan pistas generadas con planes que no permitan uso comercial (como las de Suno del plan gratuito, descartadas en la Spec 002). Si no hay pista adecuada para alguna pantalla, se reutiliza la de otra.
4. Transición suave entre pantallas (fundido corto), música en bucle sin corte audible, volumen por debajo de los efectos.
5. Teclas para silenciar música (M) y efectos por separado; la preferencia se guarda.
6. En `--test` y `--sim` no se carga audio.

## Criterio de éxito

El usuario juega dos rachas con armas distintas y dice si el duelo ya se siente como un enfrentamiento entre pistoleros, si las armas se juegan distinto, si quiere desbloquear algún aspecto y si la música acompaña.
