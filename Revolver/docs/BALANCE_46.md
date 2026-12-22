# Balance 46 · 22 de diciembre de 2026

**Paquete de prueba** `v46-20261222-150810-181`. Los resultados siguientes corresponden al bot. La tabla principal muestra el porcentaje de partidas iniciadas que supera cada hito, incluidas las eliminadas antes de llegar al rival.

## Curva y personajes

Se usaron 2000 partidas por combinación con `--sim 2000`. La comparación con la [versión 45](BALANCE_45.md) refleja conjuntamente los cambios del bot y de los datos. El Predicador sigue bloqueado y queda fuera de las 16 parejas jugables.

| Personaje y arma | Duelo 1 | Duelo 2 | Duelo 3 | Capitán | Llega al 10 | Vence a El Juez, v45 → v46 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| El Chico / Revólver | 84,4 | 74,8 | 73,4 | 55,3 | 30,9 | 9,4 → 9,2 |
| El Tahúr / Revólver | 88,6 | 78,3 | 75,9 | 58,9 | 28,9 | 6,3 → 9,8 |
| La Viuda / Revólver | 91,0 | 78,8 | 76,6 | 50,5 | 16,4 | 6,5 → 4,7 |
| Juana Desastre / Revólver | 89,2 | 83,9 | 82,7 | 62,9 | 22,7 | 2,2 → 5,7 |
| El Chico / Recortada | 100,0 | 100,0 | 100,0 | 88,0 | 31,8 | 11,3 → 12,7 |
| El Tahúr / Recortada | 100,0 | 99,9 | 99,7 | 78,7 | 34,4 | 9,3 → 10,4 |
| La Viuda / Recortada | 100,0 | 99,9 | 99,1 | 64,9 | 15,2 | 11,3 → 9,0 |
| Juana Desastre / Recortada | 100,0 | 100,0 | 99,3 | 78,3 | 34,2 | 8,8 → 9,8 |
| El Chico / Carabina | 100,0 | 99,9 | 99,9 | 74,8 | 31,1 | 7,4 → 9,0 |
| El Tahúr / Carabina | 100,0 | 98,2 | 97,5 | 64,0 | 23,4 | 6,4 → 7,0 |
| La Viuda / Carabina | 100,0 | 98,0 | 97,4 | 64,3 | 21,9 | 6,9 → 6,9 |
| Juana Desastre / Carabina | 100,0 | 99,8 | 99,7 | 77,0 | 28,0 | 4,8 → 9,6 |
| El Chico / Trilladora | 100,0 | 99,9 | 99,4 | 68,3 | 26,6 | 11,9 → 13,5 |
| El Tahúr / Trilladora | 100,0 | 98,9 | 97,8 | 70,8 | 27,0 | 13,0 → 15,2 |
| La Viuda / Trilladora | 99,4 | 97,0 | 95,2 | 57,1 | 21,1 | 7,8 → 8,3 |
| Juana Desastre / Trilladora | 100,0 | 98,0 | 94,8 | 46,4 | 17,8 | 7,0 → 8,0 |

El rango de referencia de victoria final de 5–15 % se aplica como comparación a las cuatro armas. Quedaron dentro 14 de 16 parejas, igual que en la versión 45. La mayor desviación bajó de 2,8 a 0,3 puntos. La Viuda con Revólver quedó en 4,7 % y El Tahúr con Trilladora en 15,2 %. La relación de medianas de racha pasó de 1,33 a 2,00, justo en el límite. Juana con Trilladora quedó en 4 y El Chico con Recortada en 8. Se observaron cero desempates en 302 884 duelos PvE.

El control automático de la curva con Revólver conserva avisos. El Chico queda por debajo del 75 % en los duelos 2 y 3 y supera el 30 % de llegada al duelo 10. La Viuda gana el 91 % del primer duelo, un punto sobre el objetivo. Juana supera al Capitán en el 62,9 %, por encima del 60 %. El Predicador también genera avisos, aunque sigue bloqueado.

### Qué se ajustó

- El Trampero presenta Nudo con Lazo y Punta hueca. En la variante que también llevaba Rebote y Fuego, solo el 57,8 % de las partidas con El Chico y Revólver superaba el tercer duelo. Se sustituyeron esas dos balas por Plomo. Se conservó su salud de 24.
- El Capitán sube de 42 a 44 de salud en el duelo 5. El Juez baja de 48 a 46 en el duelo 10. Ambos valores incluyen el escalado.
- En El Polvorín, con Revólver, El Tahúr pasa de 42 a 44, La Viuda de 36 a 34 y Juana de 36 a 40. Juana con Carabina pasa de 36 a 38. La Horca conserva la salud de la versión 45.

### Contraste con otras semillas

En una copia temporal se jugaron 16 000 Caminos, semillas 4001 a 5000 por pareja. Se eligieron carga, sucesos y recompensas con el bot habitual. En este segundo grupo, los porcentajes de victoria frente a El Juez fueron los siguientes.

| Personaje | Revólver | Recortada | Carabina | Trilladora |
| --- | ---: | ---: | ---: | ---: |
| El Chico | 9,8 % | 13,4 % | 8,9 % | 12,4 % |
| El Tahúr | 9,2 % | 11,5 % | 8,0 % | 14,5 % |
| La Viuda | 4,6 % | 10,0 % | 7,4 % | 8,4 % |
| Juana Desastre | 5,0 % | 10,7 % | 10,8 % | 7,2 % |

Con Revólver, La Viuda y Juana están cerca del límite inferior. Conviene observar si llegan al último tramo con suficientes herramientas para vencer.

## Primer duelo

En 1000 semillas por personaje, con la carga inicial de Recortada, se compararon dos planes. Ambos recargaban solo al agotarse la munición. El primero disparaba un caño por turno y el segundo descargaba ambos siempre que podía.

| Personaje | Un caño | Ambos |
| --- | ---: | ---: |
| El Chico | 96,3 % | 100 % |
| El Tahúr | 69,6 % | 100 % |
| La Viuda | 58,4 % | 100 % |
| Juana Desastre | 99,2 % | 100 % |

La descarga doble sigue haciendo muy fácil el inicio. La diferencia de 41,6 puntos de La Viuda muestra cuánto importa descubrir la tecla F. La Carabina también gana casi siempre con la carga inicial. Endurecer a todos los rivales del primer tramo para corregir estos resultados penalizaba al Revólver, el arma disponible de inicio.

Con Juana y Revólver, conservar la carga inicial, recargar al agotarse y evitar giros voluntarios ganó el 96,5 % de los primeros duelos frente al 88,9 % del bot habitual en esas mismas semillas. El bot todavía puede tomar decisiones peores que una estrategia sencilla.

## Bot y combos

El bot da preferencia en las recompensas a las balas que completan parejas válidas para el arma. Valora Dos tiempos al quedar a un golpe de perder si dos Plomos básicos no bastan para rematar. Este umbral aproxima el riesgo y no calcula todas las combinaciones posibles de rasgos, escudo y mejoras.

Para aislar el cambio del bot, se repitieron 8000 Caminos por variante con los mismos datos de la versión 46 y las mismas semillas 3001 a 3500. En el control se anularon la preferencia por completar parejas y el valor adicional de Fogueo en peligro.

| Arma | Victorias del control | Victorias con el nuevo bot |
| --- | ---: | ---: |
| Revólver | 138 | 145 |
| Recortada | 194 | 194 |
| Carabina | 187 | 197 |
| Trilladora | 230 | 245 |
| **Total** | **749** | **781** |

La mejora observada fue de 0,4 puntos porcentuales. Las activaciones de Nudo subieron de 37 a 53 y las de Traca de 25 a 39. La muestra no permite afirmar que el aumento se mantenga con cualquier semilla. Dos tiempos no se activó de forma espontánea en esa prueba. Por eso se midió también con cargas dirigidas.

### Dos tiempos

Con `--sim 500 --dos-tiempos` se jugaron 10 000 Caminos. Cada estrategia usa 500 semillas por personaje. La tabla cuenta victorias en la partida completa.

| Plan | Victorias sobre 2000 |
| --- | ---: |
| Carga y decisiones del bot habitual | 203 |
| Plomo y Fogueo en descarga doble en todos los duelos | 67 |
| Fogueo y Plomo en orden inverso | 0 |
| Plomo y Fogueo por separado | 0 |
| Plomo y Fogueo solo ante el Capitán | 36 |

Las 67 victorias de la carga fija fueron de La Viuda. Los planes fijos omiten sucesos y conservan la carga al llenarse la cartuchera. Estos datos comparan estrategias completas. No hubo desempates en los cinco planes. Se mantienen los valores de escudo de la versión 45 porque aumentar la protección al descargar ambos caños devolvía la ventaja a repetir siempre la misma carga.

## La Horca

En Al azar, si el bot ya eligió Fuego o Dinamita con Recortada, valora Esquiva para cubrir la espera del daño. Ambos lados usan el mismo criterio en la simulación. El rival sigue disparando primero. En las mismas 8000 semillas con Recortada se pasó de 3462 a 3727 victorias (43,3 % a 46,6 %) y de 7 a 10 desempates. Priorizar Esquiva indiscriminadamente por encima de las balas de valor 3 producía 128 desempates en 8000 duelos.

La simulación general de 2000 duelos por arma dio 64,8 % con Revólver, 47,8 % con Recortada, 64,8 % con Carabina y 58,3 % con Trilladora. El 58,9 % global y las cuatro armas están dentro de los objetivos. Hubo tres desempates, todos con Recortada. Los 2000 duelos con Recortada también forman parte del ensayo de 8000 con esa arma.

## Cómo reproducir la medición principal

Desde la raíz del repositorio en PowerShell, con LÖVE 11.5 instalado en la ruta habitual, ejecuta ambos comandos.

```powershell
& .\Revolver\tools\check.ps1
& 'C:\Program Files\LOVE\lovec.exe' .\Revolver --sim 500 --dos-tiempos
```

Las comparaciones de estrategias y semillas adicionales se hicieron en copias temporales. Para preparar la distribución consulta [Generar el ZIP de Windows](GENERAR-ZIP-WINDOWS.md) y para la sesión usa [Prueba con jugadores](PRUEBA-JUGADORES.md).
