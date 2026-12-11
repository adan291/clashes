# Requisitos: 009 Rivales y ritmo de la racha

Estado: borrador, pendiente de aprobación. Funde las antiguas Specs 009 (un arma por lado) y 010 (curva de la racha y balas), por decisión del usuario (2026-12-10). Fuentes: prueba del usuario del 2026-12-10, `AUDITORIA_2026-12-10.md` (B2, B3, I1, I2, I3) y `AUDITORIA_2_2026-12-10.md` (N3, N4).

## Prueba del usuario que la motiva (2026-12-10)

- Los rivales de los duelos 2 y 3 se quedaban con una sola bala. Deberían hacer combos y ser cada vez más difíciles.
- No vio ningún evento del camino; solo se repitió la Tormenta de arena (una condición del duelo, no un evento).
- Le pareció que el tambor empezaba siempre en la recámara 1. Medido: el giro inicial es aleatorio (600 partidas seguidas, de 93 a 106 por recámara con El Chico); El Tahúr empieza en la 1 hasta elegir su giro. Se percibe así porque la bala que dispara siempre queda arriba y el registro no dice dónde para el giro inicial.
- Los textos del disparo se cortan y pisan el titular y los botones (tarea 10 de la Spec 008, no de esta).

## Objetivo

Que cada duelo pida decisiones desde el primero, que los rivales sean cada vez más listos y con combos reconocibles, que el camino tenga eventos con regularidad y que la racha tenga una curva medida, sin muros imposibles.

## Fuera de alcance

Balas nuevas, personajes nuevos, armas nuevas, online, aspectos, cambios en La Horca salvo usar el arma de cada foto.

## Requisitos

### R1. Un arma por lado (B3, I1)
1. `Duel.new` recibe el arma del jugador y la del rival por separado. Las reglas no recortan ni rellenan el tambor de un lado según el arma del otro.
2. Cada rival y jefe tiene su arma en `src/data/rivals.lua` (por defecto el revólver). Su tambor se diseña para esa arma.
3. Una foto de La Horca se dispara con su arma y su rasgo de personaje. El bot decide cuántos caños dispara una foto con Recortada con la misma regla que el bot del jugador.
4. Las fotos guardadas sin arma o de una versión anterior se descartan o se juegan con el revólver y sin rasgo, marcadas así en la ficha (decidir en la tarea 2). Las fotos llevan `version`.
5. La ficha de La Horca enseña el arma con la que se juega de verdad.

### R2. Rivales rediseñados por tramos
1. Tramo 1 (duelos 1 a 3): al menos 4 rivales. Tambor sin vacías o con una como mucho, y una idea sencilla y legible cada uno (por ejemplo, "se cubre con Fogueo", "dispara doble", "quema").
2. Tramo 2 (duelos 4 a 7): al menos 4 rivales con un combo pensado y reconocible (por ejemplo Rebote antes de Punta hueca, Fuego antes de Dinamita, Lazo antes de Plomo).
3. Tramo 3 (duelos 8 en adelante): al menos 3 rivales con comportamiento táctico (R3).
4. Jefes con regla propia y combo; El Juez alcanzable.
5. En una racha no se repite un rival hasta que se han visto todos los de su tramo.
6. Nombres y conceptos originales. Cada rival tiene una frase que lo describe en la carga ("Se cubre antes de disparar fuerte").

### R3. Comportamiento de los rivales
1. Tres niveles en datos: `fixed` (siempre dispara, recarga solo sin balas), `steady` (recarga antes de quedarse con una sola bala viva) y `tactical` (además gira si su recámara actual está vacía o gastada y le quedan giros, y recarga cuando su bala actual no haría daño por tu escudo).
2. El rival recarga con su tambor completo (sin vacías añadidas por la recarga).
3. Las decisiones del rival salen de las reglas (`src/rules/`), son deterministas y emiten eventos visibles (giro, recarga) con línea en el registro.
4. Su intención sigue visible y es honesta: si va a recargar o girar, se ve antes.

### R4. Ritmo del camino
1. Evento del camino seguro cada 2 victorias que no sean contra jefe (tras los duelos 2, 4, 6...), además de la probabilidad actual en las demás (provisional 25 %). No se repite el evento anterior.
2. Las condiciones del duelo no se repiten en dos duelos seguidos.
3. Al empezar el duelo, el registro dice dónde se ha parado el giro inicial ("El tambor se para en la recámara 4") y la recámara se resalta un momento. Con El Tahúr, se indica que elige él.

### R5. Curva de la racha medida (B2, I3)
1. `--sim` informa la curva como distribución por personaje: porcentaje que gana cada uno de los duelos 1 a 3, que pasa el jefe 1, que llega al duelo 10 y que pasa a El Juez, con 2000 partidas.
2. Objetivo provisional con el bot: duelos 1 a 3 entre 75 % y 90 % cada uno; pasar el jefe 1 entre 40 % y 60 %; llegar al duelo 10 entre 15 % y 30 %; pasar a El Juez entre 5 % y 15 %. Números en `src/data/`, ajustes registrados.
3. La comprobación de la curva forma parte de `check.ps1` como aviso visible; falla el check solo si un personaje gana menos del 50 % del duelo 1 o más del 99 %.
4. El bot de la Trilladora se arregla o se anota como no fiable (hoy el bot aleatorio la juega mejor que el bot).

### R6. Equilibrio de balas (I2)
1. Tope de mechas de Dinamita activas por tirador (provisional 2) en datos.
2. La simulación usa además un bot con valores de bala variables y informa daño total y frecuencia de elección de cada bala, incluidas Esquiva, Whisky y Lazo.
3. Ninguna bala supera el doble de daño medio por aparición que el Plomo sin estar justificada en `DECISIONES.md`.

### R7. Desbloqueos y PvP según la curva nueva (N4)
1. El umbral de la Trilladora (y de las demás armas) se fija para que el bot con revólver lo alcance en un porcentaje razonable (provisional entre 10 % y 25 % de las rachas).
2. Racha PvP en la simulación: ninguna combinación de personaje y arma llega al tope de 50 duelos más del 10 % de las veces.

### R8. Intención con varias balas (N3)
1. Si un rival dispara varias recámaras por turno, su intención las describe todas y da el daño total. Lo mismo para el "Ahora" del jugador con la Trilladora.

## Criterio de éxito

El usuario juega tres rachas y dice si los rivales se sienten distintos entre sí y más listos según avanza, si ha visto eventos con regularidad, si algún duelo le pareció un muro y si la curva le da ganas de superar su mejor racha.
