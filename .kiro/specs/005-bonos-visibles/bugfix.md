# Documento de requisitos del fallo: 005 Bonos visibles

## Introduction

El usuario lo cuenta así: "Hay balas que dan más daño a la siguiente bala, pero no aparece el +1 o lo que sea en la descripción de la bala actual ni de la siguiente." El ejemplo es Rebote (1 de daño, tu siguiente disparo +2): ni el panel de Rebote dice a qué bala va el +2, ni la bala que lo recibe muestra que hará 2 más.

Pasa lo mismo con todos los modificadores de `DISENO.md` que dependen del contexto: el bonus de Rebote, Plata (+1 por recámara vacía o gastada, tope +3), el doble de El Chico en la recámara 1, Punta hueca (4 sin escudo, 1 con escudo), la cadena de El Predicador (+1 al repetir bala) y el +1 del Saloon en la bala elegida. Las descripciones de la pantalla de carga, de la recarga y del duelo ("Ahora", "Luego", "Después", "Intención", opciones de El Tahúr) son textos fijos por bala, iguales en cualquier situación.

Impacto: rompe el pilar "Legible en 10 segundos" y el de "Combinaciones". El jugador no ve el daño real que hará la bala ni qué bonus recibe de su vecina, así que no puede ordenar el tambor a propósito.

Es un fallo de presentación. No cambia ningún número ni ninguna regla del juego.

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN el jugador tiene un bonus de Rebote pendiente y su bala actual hace daño THEN la descripción de "Ahora" muestra el daño base de la bala (por ejemplo "Plomo: 2 de daño") y no el daño real (4) ni que el +2 viene de Rebote

1.2 WHEN en la pantalla de carga (o de recarga) el jugador mira una bala que va detrás de un Rebote en el orden del tambor (la siguiente bala con daño, saltando vacías y balas sin daño) THEN el panel muestra solo su descripción fija, sin el +2 ni la recámara del Rebote que lo da

1.3 WHEN el jugador mira un Rebote en la carga o en el duelo THEN la descripción dice "tu siguiente disparo +2" sin decir qué bala del tambor lo recibe

1.4 WHEN la bala actual es Plata THEN "Ahora" muestra "1 de daño +1 por recámara vacía" sin el número de recámaras vacías o gastadas que cuenta en ese momento ni el daño total, y no dice que el bonus tiene tope +3

1.5 WHEN la bala de la recámara 1 de El Chico es la actual en el duelo o se mira en la carga THEN la descripción no dice que se resuelve dos veces ni el daño total de las dos resoluciones (en la carga solo aparece la marca "x2" sobre el tambor)

1.6 WHEN la bala actual es Punta hueca THEN "Ahora" muestra "4 de daño, 1 si hay escudo" sin decir cuál de los dos se aplica con el escudo que tiene el rival en ese momento

1.7 WHEN El Predicador va a disparar la misma bala que en su disparo anterior, o en la carga mira una bala que repite la de la recámara anterior THEN la descripción no muestra el +1 de la cadena

1.8 WHEN el jugador lleva el bonus del Saloon en una bala THEN ni la carga ni el duelo muestran el +1 en esa bala

1.9 WHEN la bala actual o la siguiente del rival recibe un modificador (bonus de Rebote pendiente, Plata, Punta hueca) THEN "Intención" y "Después" muestran solo la descripción fija

1.10 WHEN El Tahúr elige entre dos recámaras tras un giro THEN cada opción muestra la descripción fija de la bala, sin el daño real que haría disparada en ese momento

### Expected Behavior (Correct)

2.1 WHEN el jugador tiene un bonus de Rebote pendiente y su bala actual hace daño THEN el sistema SHALL mostrar en "Ahora" el daño real total y su desglose con el origen del bonus (por ejemplo "Plomo: 4 de daño (2 +2 Rebote)")

2.2 WHEN en la carga o en la recarga el jugador mira una bala que va detrás de un Rebote en el orden del tambor THEN el sistema SHALL mostrar el +2, la recámara del Rebote que lo da y el daño que haría con él, y SHALL marcar esa recámara en el dibujo del tambor con "+2"

2.3 WHEN el jugador mira un Rebote en la carga o en el duelo THEN el sistema SHALL decir qué bala y qué recámara recibe su +2 (o que no hay ninguna bala con daño que lo reciba)

2.4 WHEN la bala actual es Plata THEN el sistema SHALL mostrar el daño total y cuántas recámaras vacías o gastadas cuenta ahora, con el tope de +3; en la carga SHALL mostrar el bonus que tendría con las recámaras vacías de esa carga y que sube al gastar balas

2.5 WHEN la bala de la recámara 1 de El Chico es la actual o se mira en la carga THEN el sistema SHALL decir que se resuelve dos veces y mostrar el daño total de las dos resoluciones, igual al que harán las reglas (incluido el caso de Rebote en la 1, cuya segunda resolución lleva su propio +2)

2.6 WHEN la bala actual es Punta hueca THEN el sistema SHALL mostrar el daño que se aplica con el escudo actual del rival y el motivo ("rival sin escudo" o "rival con escudo"); en la carga SHALL seguir mostrando los dos valores

2.7 WHEN El Predicador va a repetir bala, o en la carga mira una bala igual a la de la recámara anterior THEN el sistema SHALL mostrar el +1 de la cadena en esa bala

2.8 WHEN una bala lleva el bonus del Saloon THEN el sistema SHALL mostrar su +1 en la carga y en el duelo

2.9 WHEN la bala actual del rival recibe un modificador THEN el sistema SHALL mostrar en "Intención" el daño real con su desglose (para Punta hueca, los dos valores con el que aplica ahora marcado) y en "Después" una marca corta del bonus que recibe

2.10 WHEN El Tahúr elige entre dos recámaras THEN el sistema SHALL mostrar en cada opción el daño real que haría esa recámara disparada en ese momento

2.11 WHEN la pantalla muestra un daño previsto THEN ese número SHALL ser exactamente el daño que producen las reglas para ese disparo antes del escudo (con lo absorbido por el escudo indicado aparte), calculado por una función pura de `src/rules/` que la interfaz llama sin repetir la lógica

### Unchanged Behavior (Regression Prevention)

3.1 WHEN se juega cualquier duelo o partida con la misma semilla y las mismas decisiones THEN el sistema SHALL CONTINUE TO producir los mismos eventos con los mismos valores (tipo, quién, blanco, daño, absorbido, esquivado, recámara, bala), la misma salud final y los mismos resultados de `--sim`

3.2 WHEN la bala mostrada no tiene ningún modificador de contexto (Plomo, Fuego, Doble o Lazo sin bonus, Fogueo, Dinamita y Whisky sin cadena ni Saloon, Esquiva, recámara vacía o gastada) THEN el sistema SHALL CONTINUE TO mostrar la misma descripción que ahora

3.3 WHEN el rival está enlazado, le toca recargar, su intención es desconocida o hay Tormenta de arena THEN el sistema SHALL CONTINUE TO mostrar "clic por el lazo", "Recarga", "Desconocida" o "?" sin daño previsto

3.4 WHEN el jugador consulta la previsión THEN el sistema SHALL CONTINUE TO no cambiar el estado del duelo, el generador ni el historial

3.5 WHEN la animación de un intercambio está en curso THEN el sistema SHALL CONTINUE TO mostrar las recámaras del modelo animado y no adelantar valores del estado final

3.6 WHEN se usan las pantallas de recompensa, eventos del camino, selección y final THEN el sistema SHALL CONTINUE TO mostrar la descripción fija de cada bala, que no depende de un tambor

3.7 WHEN se mira el registro del duelo y la cabecera ("Siguiente disparo +2", escudo, quemadura, mechas) THEN el sistema SHALL CONTINUE TO mostrar lo mismo que ahora

3.8 WHEN se dibuja la pantalla de carga o la del duelo THEN el sistema SHALL CONTINUE TO dejar los botones, el contador "Balas: N de 6" y los textos dentro del lienzo de 640x360 sin pisarse
