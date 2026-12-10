# Requisitos: 008 Correcciones de la auditoría

Estado: aprobada por el usuario (2026-12-10). R2.3 cambiado y R7 añadido tras la segunda auditoría (D-092). Fuente: `Revolver/docs/AUDITORIA_2026-12-10.md`. Cubre lo barato y seguro: B1, I4, I5, I8 (parte), I10, M1 a M4, M6, M7 y M10. Lo que depende de la prueba del usuario (B2, B3, I1, I2, I3, I9) queda para las Specs 009 y 010.

## Objetivo

Que el juego haga lo que promete, que no se pierda una partida por una tecla, que los documentos digan la verdad y que el check vea los fallos de dibujo, antes de que el usuario vuelva a jugar.

## Fuera de alcance

Curva de la racha, armas de los rivales y de las fotos, equilibrio de balas, registro de acciones, refactorizar `duel_view.lua` o `load_view.lua`, música nueva.

## Requisitos

### R1. Los dos caños de la Recortada (B1)
1. Con un arma que tenga `can_fire_all`, el duelo ofrece "Disparar uno" (Espacio) y "Disparar los dos" (D) cuando quedan dos balas vivas por delante. Con una sola, solo "Disparar uno".
2. Los dos botones dicen qué balas resuelven.
3. La recompensa, la recarga y el registro siguen funcionando igual. Prueba de que la pantalla llama a las reglas con 2 y de que la tecla no existe con otras armas.

### R2. Salir sin perder la partida (I4)
1. Esc durante una partida (carga, duelo, recarga, evento, recompensa) abre una confirmación "¿Abandonar la partida?" con Sí y No. No cierra el juego.
2. Esc en la calle pregunta "¿Salir del juego?". En el resto de menús, Esc vuelve a la pantalla anterior.
3. El intento del desafío del día se gasta al cerrar la primera carga (cuando el tambor gira y el azar del día queda a la vista). Abandonar antes no lo gasta; después, sí, y el diálogo de Esc lo avisa (D-092).

### R3. Documentos al día (I5)
1. `DISENO.md` describe el juego tal como es hoy: racha, rivales por tramos y jefes, 5 personajes, 4 armas, balas, eventos, condiciones, aspectos, música, calle y saloones. Lo no hecho se marca como tal.
2. `DECISIONES.md`: cada decisión con estado Aprobada, Provisional, Sustituida o Descartada, en orden de ID. Las que siguen en "Propuesta" con el código hecho se revisan con el usuario en un solo bloque.
3. `ROADMAP.md` al día. `.kiro/steering/product.md` incluye en el alcance el PvP con fotos y el PvP en directo como futuro. `assets/LICENSES.md` menciona la pantalla de créditos.
4. `ESTADO.md` se reduce a una pantalla: fase actual, qué falta, riesgos y pendiente del usuario. La bitácora pasa a `Revolver/docs/BITACORA.md` sin perder nada.

### R4. El check ve los fallos de dibujo (I10)
1. `tools/check.ps1` añade arranques con `--keys` que llegan a: duelo en pleno disparo, recarga, evento del camino y pantalla final, y comprueba RUN OK en cada uno.
2. El aviso "FUERA DE RANGO" de la simulación se imprime al final del check de forma visible, sin hacerlo fallar (la medida se revisa en la Spec 010).

### R5. Legibilidad que no cambia reglas (I8 parcial, M1 a M4, M10)
1. Los textos flotantes del disparo (nombre de la bala y números) no tapan las recámaras del tambor: se dibujan fuera de él o con un fondo que los separe.
2. Los números de recámara del revólver, de la Carabina y de la Trilladora no se pisan entre sí ni con las recámaras.
3. Con la Trilladora, "Ahora" describe las 3 balas del disparo como un solo disparo.
4. Solapes de M1 corregidos: cartuchera en la selección, etiquetas del final, número del tambor en carga y recarga, frase de Mediodía, descripción del Lazo con 4 tarjetas.
5. Texto de Plata: "1 de daño +1 por recámara vacía o gastada (máx. +3)".
6. En recompensa y eventos, "está en el tambor" se marca con algo más que el gris (subrayado o icono).
7. "El pueblo" solo nombra a los pistoleros de prueba; El Polvorín se describe como "la racha".
8. Los carteles de "Se busca" de la fachada indican cuándo son pistoleros del pueblo.

### R6. Limpieza (M6, M7)
1. Se quitan `src/ui/laps.lua`, `tests/test_laps.lua`, `.kiro/specs/002-carga-y-sensacion/aplazado-14-musica.txt` y `test_weapons_rules.lua` de la raíz, tras comprobar que nada los usa. Los campos sin uso de `bullets.lua` y la pista `victoria` se quitan o se documentan como reservados.
2. `.gitattributes` con finales de línea para `*.lua`, `*.md`, `*.ps1` y binarios para audio, imágenes y fuentes.

### R7. Restos de la segunda auditoría (`AUDITORIA_2_2026-12-10.md`)
1. N1: con el diálogo de confirmación abierto, ninguna tecla de música o efectos (M, N) actúa; la N responde "No". Prueba que pase por `love.keypressed`.
2. N2: R2.3 nuevo, con prueba de "perder el duelo 1 y abandonar" que gasta el intento, y de "abandonar en la carga" que no lo gasta.
3. M-a: el final no dice "Esc para salir"; el texto describe lo que hace Esc.
4. M-b: en La Horca, Esc con racha PvP en curso usa el diálogo Sí/No de R2.1.
5. M-g: la recompensa PvP tiene texto propio (la pantalla siguiente es La Horca).
6. M-h: la lista de teclas de Opciones está al día (R recargar, G girar, D dos caños, Esc según R2).
7. M-k y M-l: la tarea de prueba del usuario figura en la lista de tareas, y `.kiro/steering/workflow.md` manda escribir el registro de cada tarea en `BITACORA.md` y dejar `ESTADO.md` como estado corto (cierra D-091).

## Criterio de éxito

El check pasa con los arranques nuevos, las capturas de cada pantalla no tienen solapes y el usuario puede jugar las 3 partidas de prueba sin toparse con la Recortada a medias ni perder la partida con Esc.
