# Revolver · Auditoría de jugabilidad, interfaz, dificultad y balance

22 de diciembre de 2026 · Reglas 44 · LÖVE 11.5

**Recomendación.** Probar con jugadores la versión corregida antes de distribuirla. La primera prioridad de balance es medir el efecto de Dos tiempos durante todo El Camino. La segunda es reducir la distancia entre combinaciones al llegar a El Juez. Tocar la salud global de los jefes alteraría también las combinaciones que ya ganan con facilidad.

## 1. Qué ocurre durante una partida

El orden de las balas importa. La prueba más clara es invertir Plomo y Fogueo en la Recortada. Con El Chico cambia tanto el disparo que se repite como el combo que se activa. Con El Tahúr y Juana también se observa una diferencia grande sin ese disparo repetido. Es una buena interacción para enseñar a través de la carga.

El primer duelo con Revólver da margen para aprender. El bot gana entre el 87,9 % y el 94,6 % de las partidas según el personaje. Con las tres armas desbloqueables gana entre el 99,3 % y el 100 %. La facilidad inicial se extiende a los tres primeros duelos, que entre el 96,8 % y el 100 % de las partidas con esas armas superan. Antes de endurecerlos conviene observar si se aprovechan para experimentar o se resuelven repitiendo el disparo sin mirar al rival.

### Dos tiempos contra El Capitán del Riel

**Resultado prioritario.** Plomo seguido de Fogueo ganó 1832 de 1832 duelos contra el primer jefe con la cartuchera inicial. Para El Tahúr la estrategia tarda casi 35 turnos propios y 16 de sus 361 victorias se resuelven por desempate. Al repetir estas semillas, las 16 alcanzaron la ronda 40 con solo una o tres rondas sin progreso y se decidieron por salud. El límite absoluto llega a cortar duelos defensivos que aún avanzan. Las semillas 77 y 154 permiten comprobar ambos casos.

| Personaje | Llegan de 500 | Plomo + Plomo | Plomo + Fogueo | Fogueo + Plomo | Turnos propios con Dos tiempos |
|---|---:|---:|---:|---:|---:|
| El Chico | 498 | 321 | 498 | 44 | 17,0 |
| El Tahúr | 361 | 5 | 361 | 68 | 35,0 |
| La Viuda | 500 | 500 | 500 | 500 | 18,5 |
| Juana Desastre | 473 | 381 | 473 | 299 | 26,0 |

Las tres columnas centrales cuentan victorias sobre los mismos enfrentamientos. Con La Viuda, dos Plomos resuelven el duelo en 9,1 turnos propios de media. Su recarga gratis altera el coste de vaciar ambos caños. En El Chico también influye la repetición del izquierdo. La tabla compara estrategias completas y no aísla los cuatro puntos de escudo.

**Método reproducible.** En copias temporales de las reglas, crear `Run.new(id, "shotgun", seed, "camino")` para cada jugable y semillas 1 a 500. Usar `Bot.load_and_spin` y `Bot.play_duel` en los cuatro primeros duelos, terminar cada uno y pasar eventos y recompensas. Llegado al quinto, reproducir cada partida tres veces con `Replay.replay(run.start, run.actions)`. Vaciar los caños, cargar la pareja indicada, cerrar, disparar ambos siempre y recargar la misma pareja cuando sea obligatorio. Contar ganador, `player.turns` y `tiebreak`. No usar Corte ni cambiar de carga. El control con eventos y recompensas automáticos dejó solo 14 partidas comparables por personaje porque faltaban balas de la prueba. Por eso se mantuvo la cartuchera inicial.

En una prueba aparte del duelo 1, con las mismas tres cargas y semillas 1 a 1000 por personaje, se ganaron los 12 000 duelos. Para El Chico, dos Plomos dejaron 19,4 de salud media en 6,0 turnos propios, frente a 31,6 en 9,1 con Dos tiempos. La curación posterior de hasta 24 puede borrar esa ventaja. El jefe permite distinguir mejor las estrategias.

**Siguiente ensayo propuesto.** Conservar Fogueo como opción del bot y comparar el mismo conjunto de semillas jugando normalmente hasta El Juez. Medir victorias, turnos y desempates por jefe, con y sin uso intencional de Dos tiempos. Si la estrategia defensiva domina también ahí, ensayar un ajuste del escudo en una copia antes de tocar al rival.

## 2. Dificultad del final

Porcentaje de partidas iniciadas que vencen a El Juez. El informe de `--sim 2000` usa la racha PvE, que comparte los diez primeros duelos con El Camino. La diferencia de modo ocurre después de vencer al jefe final.

| Personaje | Revólver | Recortada | Carabina | Trilladora |
|---|---:|---:|---:|---:|
| El Chico | 8,0 % | 8,1 % | 3,0 % | 8,7 % |
| El Tahúr | 5,1 % | 7,2 % | 5,8 % | 25,9 % |
| La Viuda | 4,0 % | 37,3 % | 2,3 % | 5,8 % |
| Juana Desastre | 1,9 % | 1,5 % | 2,5 % | 41,9 % |

La relación entre las medianas de racha extremas es 9/7 = 1,29, dentro del objetivo de 2. El porcentaje de victoria final varía casi 28 veces entre extremos. El objetivo documentado de 5–15 % para vencer a El Juez se evalúa con Revólver. Las demás armas se muestran para comparar.

| Combinación | Supera al Capitán | Llega a El Juez | Vence entre quienes llegan, aprox. |
|---|---:|---:|---:|
| Juana con Recortada | 55,1 % | 15,1 % | 9,9 % |
| Juana con Trilladora | 97,0 % | 73,0 % | 57,4 % |
| La Viuda con Recortada | 95,3 % | 53,7 % | 69,5 % |
| La Viuda con Carabina | 52,8 % | 17,0 % | 13,5 % |
| El Chico con Revólver | 62,5 % | 34,6 % | 23,1 % |

La última columna divide los porcentajes redondeados de victoria y llegada. La diferencia ya se ve en el duelo 5 y crece después. Revisar primero la interacción de los rasgos con el arma. Medir el Barril que Juana conserva entre ráfagas y los turnos que ahorra La Viuda con la Recortada. Son hipótesis para contrastar. La Trilladora en conjunto hace 1,29 veces el daño por turno del Revólver y dura 7,6 turnos por duelo, dentro de los límites de 1,5 y 4. No hay base aquí para reducir su primera ráfaga a todos.

**Progresión.** Con Revólver, las partidas que llegan a las rachas de desbloqueo son el 82,0 % para Recortada, 58,2 % para Carabina y 23,7 % para Trilladora en el informe global. Este incluye al Predicador bloqueado. La media de los cuatro jugables para Trilladora es aproximadamente 25,1 %, justo en el límite del 25 %. Son tasas por partida del bot, no porcentajes de jugadores que desbloquean cada arma.

## 3. La Horca

**Al azar.** De 8000 duelos del informe general ganó el jugador el 58,1 %. Revólver y Carabina dan 64,8 % cada uno, Trilladora 58,3 % y Recortada 44,6 %. Otra muestra de Recortada con semillas 2001 a 10 000 dio 3453 victorias de 8000 (43,16 %). Se usaron `Azar.new` con arma forzada, `Bot.draft_pick` y `Bot.with_static` para la carga y el duelo, como en `Sim.run_azar`. El desvío bajo el 45 % se repite. Probar por separado quién elige y quién dispara primero, manteniendo la descarga simétrica y emparejando semillas. Un cambio directo de iniciativa corre el riesgo de invertir la ventaja.

**Retos contra el pueblo.** Los cuatro personajes con Revólver tienen mediana cero victorias. Juana con Trilladora llega a 15, El Chico y La Viuda con Recortada a 11. Ninguna combinación rebasa el límite de rachas de 50, pero esa comprobación no mide la dificultad de entrada. Antes de modificar el emparejamiento, medir la primera derrota por mesa y probar con fotos humanas. El bot elige entre fotos fijas del pueblo.

## 4. Balas, combos y sucesos

- El bot activa Mecha corta 86,3 veces por cada 100 duelos con Recortada. La medida cuenta activaciones, no duelos distintos. Dos tiempos marca 0,0 y el registro global no contiene disparos de Fogueo con esa arma. El ensayo del jefe explica por qué ese cero requiere otra estrategia de simulación.
- En el ensayo del Revólver con valores variables, Fuego y Dinamita se eligen en el 61,5 % y 67,0 % de sus ofertas. Esquiva y Whisky quedan en el 16,3 % y 14,9 %. Para valorar estas últimas conviene registrar daño evitado y curación efectiva. El daño por disparo no mide esa utilidad.
- Los sucesos se permiten desde el duelo 3 y aparecen en el 14,8–16,1 % de los duelos según el arma. En Estampida el bot paga con bala 327 veces frente a 11 534 castigos. En Granero son 506 frente a 11 975. Antes de adelantar los sucesos conviene registrar cuántas veces existía una opción válida y cuántas se rechazó voluntariamente.

## 5. Interfaz y prueba con personas

Se corrigieron la iniciativa en el sorteo de La Horca, la descripción de El Polvorín, la salud y munición iniciales de la selección, el cierre sin giro, las indicaciones de recarga y calentón, la activación de Dos tiempos, el texto de Mediodía, la curación efectiva y el destino del botón tras ganar. La selección usa la inicialización de partida para las 16 combinaciones jugables. Se mantienen los números de balance y el formato de guardado.

Las capturas muestran bien el coste de recargar, el aviso de jefe y el estado caliente. Hay dos riesgos de comprensión. La ayuda de carga queda muy cerca del borde inferior. En el aviso del Granero, la decisión corresponde al siguiente turno pero los botones presentes siguen siendo los de disparo. El momento del pago se explica en el registro. Observar si un jugador que no lo lee sabe qué hacer.

Para una sesión breve, abrir El Camino sin instrucciones, anotar cuándo se mueve la primera bala y pedir al jugador que anticipe el siguiente disparo. Después, con las armas disponibles, observar si descubre la diferencia entre invertir los caños y repetir la descarga. En La Horca pedirle que anticipe quién mueve primero. Registrar el tiempo que tarda en decidir, los errores y si quiere repetir. No explicar el combo hasta acabar la observación.

## Alcance

Se usó la salida completa de la simulación v44 ya ejecutada, con 2000 partidas por combinación y 320 908 duelos PvE del bot principal, además de los ensayos independientes de esta auditoría. El informe general también mide al Predicador. Las tablas de jugabilidad anteriores lo excluyen. Se revisaron capturas generadas por LÖVE, entre ellas un duelo a 1366 × 768 y pantallas a 1280 × 720. Quedan fuera la escucha del audio, el multijugador en directo, las pruebas con personas y la verificación del ejecutable distribuido. El ZIP de versión 42 no contiene estos cambios.
