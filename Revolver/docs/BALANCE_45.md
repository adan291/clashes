# Balance 45 · 22 de diciembre de 2026

## Dos tiempos

En la versión 44, Plomo seguido de Fogueo derrotó al Capitán en los 1832 duelos alcanzados con la cartuchera inicial. Conservar 6 de escudo en la descarga y reducir el premio de la recarga de 4 a 2 seguía dando 1832 victorias. Con 1 de premio solo cambiaban seis resultados. La protección inmediata era decisiva.

Tras ajustar los jefes y la salud de los personajes, la variante de 6 al disparar y 2 al recargar ganó 1791 de 2000 Caminos. Tras probar siete combinaciones de escudo con 100 semillas por personaje, repetí la comparación con 500. Con 1 al disparar ambos caños y 1 al recargar ganó 85. La defensa de un caño conserva sus 6 puntos. Los valores son por resolución antes de mejoras.

Desde la raíz, con LÖVE 11.5 en PowerShell, se puede repetir la comparación final.

```powershell
& 'C:\Program Files\LOVE\lovec.exe' .\Revolver --sim 500 --dos-tiempos
```

Cada columna representa 500 Caminos por personaje, semillas 1 a 500. Las cifras cuentan victorias contra El Juez desde el inicio de la partida.

| Personaje | Plomo y Fogueo juntos | Orden inverso | Por separado | Bot habitual | Solo ante el Capitán |
| --- | ---: | ---: | ---: | ---: | ---: |
| El Chico | 0 | 0 | 0 | 47 | 27 |
| El Tahúr | 0 | 0 | 0 | 47 | 0 |
| La Viuda | 85 | 0 | 0 | 53 | 23 |
| Juana Desastre | 0 | 0 | 0 | 44 | 5 |
| Total | 85 | 0 | 0 | 191 | 55 |

Los planes fijos omiten sucesos y conservan la carga al llenarse la cartuchera. El último plan usa al bot salvo ante el primer jefe y conserva las dos balas hasta entonces. El bot habitual elige sucesos y recompensas. La comparación entre planes mide estrategias completas. Hubo dos desempates con disparos separados y ninguno con la descarga fija. La Viuda aún gana el 17 % con la carga fija frente al 10,6 % del bot. En los otros tres personajes, repetir siempre el combo resulta demasiado débil. Falta observar su uso puntual por jugadores.

## Otros combos

Ensayo en copias temporales, semillas 501 a 1000, cuatro personajes jugables y 2000 Caminos por arma en cada columna. Se omitió solo la ejecución del efecto elegido para el jugador en `Effects.run_combo`, conservando las decisiones del bot y los efectos del rival. Cada cifra cuenta victorias en el Camino completo.

| Arma | Todos activos | Sin Mecha corta | Solo Mecha corta |
| --- | ---: | ---: | ---: |
| Revólver | 131 | 81 | 131 |
| Recortada | 180 | 165 | 180 |
| Carabina | 89 | 69 | 86 |
| Trilladora | 184 | 157 | 184 |

Mecha corta aporta entre 0,75 y 2,5 puntos de victoria según el arma. Con Carabina se observaron 972 activaciones de Cuenta atrás y 7 de Traca en el control. El bot activa muy pocas veces Nudo y Traca. Los totales similares no demuestran que los demás combos sean inútiles. Se conservan sus efectos.

## Personajes y armas

La simulación general usa 2000 partidas por pareja con el bot habitual. La tabla compara el porcentaje de partidas que superan a El Juez. Se excluye al Predicador, que sigue bloqueado. El intervalo de referencia del Revólver es 5–15 % y se usa aquí también para comparar las armas.

| Arma | El Chico | El Tahúr | La Viuda | Juana |
| --- | ---: | ---: | ---: | ---: |
| Revólver | 8,0 → 9,4 | 5,1 → 6,3 | 4,0 → 6,5 | 1,9 → 2,2 |
| Recortada | 8,1 → 11,3 | 7,2 → 9,3 | 37,3 → 11,3 | 1,5 → 8,8 |
| Carabina | 3,0 → 7,4 | 5,8 → 6,4 | 2,3 → 6,9 | 2,5 → 4,8 |
| Trilladora | 8,7 → 11,9 | 25,9 → 13,0 | 5,8 → 7,8 | 41,9 → 7,0 |

Se modificaron a la vez la salud del jugador y los jefes. Los porcentajes reflejan el conjunto de ajustes. La tabla de salud está en [Diseño](DISENO.md). El Capitán cambia Fogueo por Dinamita para presionar las cargas defensivas. Su salud base baja de 44 a 38 y la de El Juez de 40 a 38.

En una prueba adicional de 2000 semillas con Juana y Revólver, darle 4 puntos más subió las victorias finales al 4,9 %, pero el primer duelo llegó al 92,7 % y el primer jefe al 72,7 %. Con Carabina, añadir 2 puntos a la versión 45 subió las victorias finales al 8 % y las del primer jefe al 84,2 %. Se descartaron ambas subidas para evitar facilitar todavía más el inicio.

## Límites

- Las medianas de racha van de 6 a 8. La relación pasa de 1,29 a 1,33 y sigue por debajo del máximo de 2. La dispersión de victorias contra El Juez baja de 40,4 a 10,8 puntos porcentuales. No hubo desempates en los 314 335 duelos PvE registrados.
- El bot gana siempre el primer duelo con Recortada y Carabina. Con Revólver, La Viuda gana el 94,6 % de los primeros duelos. El Chico, El Tahúr y La Viuda superan al primer jefe en el 66,1 %, 62,0 % y 69,3 %. El Chico llega al duelo 10 en el 37,3 %. La tasa de desbloqueo de la Trilladora queda en 25,1 % frente al límite del 25 %.
- En Al azar, 8000 duelos dieron un 58,1 % global. Revólver y Carabina quedaron en 64,8 %, Trilladora en 58,3 % y Recortada en 44,6 % con dos desempates. Esta última sigue bajo el objetivo de 45–65 %. En un ensayo previo, trasladar los cambios de salud de El Polvorín a La Horca redujo aún más su porcentaje.
- Las mediciones corresponden a bots. La prueba con jugadores debe observar la utilidad de la defensa ocasional, la dificultad de los primeros duelos y el salto al jefe final con Juana.
