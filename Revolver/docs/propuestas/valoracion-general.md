# Valoración general de Revolver (2026-12-18)

Análisis de diseño sin cambios en código ni datos. Fuentes: `DISENO.md` v0.8, `ESTADO.md`, `DECISIONES.md` (hasta D-140), `ROADMAP.md`, `src/data/`, las últimas entradas de `BITACORA.md`, una `--sim 2000` ejecutada hoy (salida en `D:\Clashes\.agents\tmp\sim2000.txt`, `rules_version` 10) y cinco capturas (`vg_duelo`, `vg_carga`, `vg_suceso`, `vg_recompensa` y `vg_final`, en `%APPDATA%\LOVE\revolver\`).

Aviso sobre las medidas: el bot no valora Esquiva, Whisky ni el efecto del Lazo (ESTADO, Riesgos) y con la Trilladora juega peor que el bot aleatorio. Las cifras de esas balas y de esa arma dicen más del bot que del juego.

## 1. Diagnóstico: los 5 problemas que más quitan diversión

### P1. Los primeros duelos se juegan solos
- La partida empieza con Plomo x4, Fogueo y un hueco para todos (D-123). En la captura del duelo 1 (`vg_duelo`) la única decisión real es girar cuando toca el hueco; el resto de turnos es pulsar Espacio.
- El Plomo es el 37 % de todos los disparos del revólver (160 982 de 434 080) y el 42 % si se suma el Fogueo.
- Victoria en el duelo 1: 87,8 a 98,2 % con revólver y 99,6 a 100 % con cualquier otra arma (salvo El Tahúr con Trilladora, 91,2 %). Con Recortada y Carabina, los duelos 1 a 3 se ganan entre el 98 y el 100 %.
- Un duelo de revólver dura de 6,3 a 7,6 turnos. Con 13 de salud del rival y 2 de daño por Plomo, los 3 primeros duelos son de 6 a 7 intercambios de Plomo.
- Ningún combo es posible con la cartuchera inicial: los tres combos necesitan balas de recompensa (D-127 dejó fuera Plomo y Fogueo a propósito).
- Consecuencia para la pregunta del proyecto: los primeros 5 a 10 minutos de cada partida son iguales y sin decisión, y es justo lo que se repite al pulsar "Otra partida".

### P2. Los combos se reducen a uno, y refuerza la bala dominante
- Activaciones por cada 100 duelos con revólver (jugador): Mecha corta 70,3, Salto de plata 2,3 y Nudo 0,0. Con las otras armas pasa lo mismo (Nudo de 0,0 a 0,1).
- El Nudo no sale por una regla concreta: el escudo se pierde al empezar el turno de su dueño (D-010), así que el rival solo tiene escudo en el turno del jugador que sigue a su Fogueo. Los rivales llevan 0 o 1 Fogueo. La Punta hueca ya hace 4 sin escudo, así que el Nudo casi nunca cambia nada.
- La Mecha corta va sobre la Dinamita, que ya es la mejor bala: elegida el 67,2 % de las veces que se ofrece, 2,13 veces el Plomo por disparo y 2,63 con el combo (R3.9 pide como mucho 2).
- Resultado: el combo que se ve en partida siempre es Fuego antes de Dinamita. No hay dos construcciones que buscar.

### P3. Hay balas que nadie quiere y una que todos cogen
Con el bot de valores variables y revólver:

| Bala | Elegida | x Plomo por disparo | Lectura |
| --- | --- | --- | --- |
| Dinamita | 67,2 % | 2,13 | Dominante |
| Fuego | 49,1 % | 1,24 | Se coge por la Mecha corta |
| Punta hueca | 34,8 % | 2,09 | Fuerte pero sin combo |
| Lazo | 17,3 % | 0,55 | Floja; el bot no valora el clic |
| Trébol | 3,2 % (oferta real) | 1,06 | Solo 34 giros devueltos en toda la simulación |
| Esquiva / Whisky | 5,6 % / 5,5 % | 0 | Muertas para el bot; sin comprobar jugando |
| Cierre (Carabina) | 3,0 % | 0,60 | 0 recargas gratis en 1 345 disparos |

El Trébol y el Cierre piden una condición difícil (girar y acertar justo antes, o dejarlo de último) y luego dan un efecto pequeño.

### P4. La dificultad depende del arma más que del jugador
- Con Recortada, Carabina y Trilladora el tramo 1 es trivial (98 a 100 %) y el jefe 1 se pasa del 72 al 97 %. Con revólver, del 55 al 77 %. Desbloquear un arma funciona como bajar la dificultad.
- Juana con Trilladora: mediana 14, el 4,9 % de las rachas pasa de 20 y gana a El Juez el 61 % (el resto, 12 a 47 %). Es la combinación que marca la relación de 2,00.
- La Horca contra los pistoleros del pueblo: con revólver la racha PvP mediana es 0 (1 con Juana); con Recortada, de 10 a 18, y El Predicador llega al tope de 50 el 22,9 %. Quien entra en La Horca con el arma inicial pierde el primer reto casi siempre.
- Las derrotas se amontonan en los jefes: el duelo con más derrotas es el 10 (El Juez) en 10 de 20 combinaciones y el 5 (El Capitán) en 4. Entre medias, el tramo 3 (El Molinero con 2 de salud, D-100) decide de forma binaria.
- La curva R5.2 del revólver sigue fuera para cuatro de cinco personajes (El Chico llega al duelo 10 el 58,8 %; objetivo 15 a 30).

### P5. Al perder no hay motivo visible para volver
- La pantalla final (`vg_final`) dice racha, rival, mejor bala y "Otra partida". No dice qué falta para el siguiente desbloqueo, ni compara con la mejor racha, ni ofrece la revancha.
- Los desbloqueos se agotan pronto: con revólver el 84,7 % de las rachas llega a 3 (Recortada) y el 62,4 % a 6 (Carabina). Tras dos o tres partidas solo queda la Trilladora (10,4 %) y algún aspecto.
- Los aspectos son comunes a todos los personajes (D-071), así que conseguir uno con La Viuda no hace a La Viuda distinta.
- El Predicador sigue bloqueado sin forma de conseguirlo (ESTADO, "Sin decidir"): es la meta más clara que podría tener el juego y no existe.

## 2. Lo que funciona y no se debe tocar

- **La idea central.** El orden se conserva con cualquier giro y se lee en el tambor. Las parejas por vecindad (D-127) funcionan con cualquier giro y son la dirección correcta; el problema es el contenido, no la regla.
- **La habilidad cuenta con el revólver.** Mediana del bot frente a la del bot aleatorio: 9 frente a 3 (El Chico), 7 frente a 1 (El Tahúr), 7 frente a 2 (La Viuda y El Predicador). Jugar bien se nota.
- **La lectura del duelo.** "Ahora / Luego / Después", la intención del rival, las recámaras ocultas como culote con "?" y el registro de 3 líneas explican cada disparo sin adivinar (`vg_duelo`). Cumple el pilar de los 10 segundos en el turno normal.
- **El Camino de 10 duelos (D-122).** Es una partida corta con final, que es lo que pide el pilar 4.
- **Rivales con identidad** (D-097): cada uno tiene tambor, nivel de IA y una frase que anuncia su truco ("Primero te enlaza; luego aprovecha el hueco").
- **La Viuda tras D-125/D-140.** Pasó de mediana 3 a 7 y su rasgo se usa (0,78 recargas por duelo).
- **Cerrar sin girar** se usa (0,21 a 0,37 por duelo con el bot): es una decisión real.
- **Determinismo y repetición.** Base del online y de cualquier prueba de balance.

## 3. Propuestas, por impacto en la diversión frente a coste

Cada una indica si cambia reglas o datos (pide aprobación, AGENTS.md regla 2). Los números son propuestas.

| # | Propuesta | Impacto | Coste | Cambia reglas |
| --- | --- | --- | --- | --- |
| A | Recompensa y carga que señalan el combo | Alto | Bajo | No (solo pantalla) |
| B | Combos nuevos y Nudo rehecho | Alto | Medio | Sí |
| C | Una bala de personaje en la cartuchera inicial | Alto | Bajo | Sí (datos) |
| D | El giro voluntario no repite recámara | Medio | Bajo | Sí |
| E | Pantalla final con meta siguiente y revancha | Medio | Bajo | No |
| F | Arreglar Trébol y Cierre | Medio | Bajo | Sí (datos o regla) |
| G | Sucesos con más peso | Medio | Bajo | Sí (datos) |
| H | Sensación del disparo | Medio | Medio | No |
| I | La Horca y armas: dificultad por arma | Medio | Medio | Sí (datos) |
| J | Curación completa tras un jefe | Bajo | Muy bajo | Sí (datos) |
| K | Desbloquear El Predicador por un logro | Medio | Bajo | Decisión pendiente |

### A. La recompensa y la carga dicen con qué hace combo cada bala
- **Qué cambia:** en la recompensa y en el vendedor, bajo cada bala, "Combo con tu Fuego: Mecha corta" si el jugador ya tiene la pareja, o "Busca: Fuego antes" si no. En la carga, al pasar el ratón por una bala de la cartuchera, se marcan las recámaras donde activaría un combo.
- **Por qué divierte:** convierte elegir recompensa en planear una construcción. Hoy la pareja solo se ve después de colocarla (cordón de D-136).
- **Pilar:** combinaciones y legibilidad.
- **Riesgo:** tarjetas de recompensa más llenas; la de jefe es estrecha (sin captura con bala de arma, ESTADO).
- **Medir:** captura de la recompensa con `--reward --add fuego`. Jugando: ¿el usuario elige alguna bala "por el combo"? En la simulación no se mide (el bot ya conoce las parejas).

### B. Combos nuevos y Nudo rehecho
- **Qué cambia:** los combos de la sección 5 y el Nudo con otro efecto. Objetivo: que cada bala del `reward_pool` tenga al menos una pareja.
- **Por qué divierte:** hoy hay una sola construcción buena. Con 6 o 7 parejas útiles, cada partida empuja hacia una u otra según lo que salga.
- **Pilar:** combinaciones; partidas distintas.
- **Riesgo:** más texto en el panel de la bala; posibles combos dominantes nuevos. Cada combo pide prueba y revisión de la intención del rival.
- **Medir:** con `--sim 2000`, ningún combo por encima del 50 % de todas las activaciones y cada uno entre 5 y 40 por cada 100 duelos; ninguna bala con combo por encima de 2 veces el Plomo (R3.9). Jugando: ¿se montó a propósito algún combo que no sea la Mecha corta?

### C. Una bala de personaje en la cartuchera inicial
- **Qué cambia:** cada personaje empieza con su cartuchera de 5 más una bala que encaje con su rasgo, en la recámara 6 (hoy vacía). Propuesta: El Chico, Rebote (su recámara 1 dobla el bonus siguiente); El Tahúr, Plata (premia elegir giro); La Viuda, Fuego (sus recargas gratis rehacen la quemadura); Juana, Doble (encaja con su estilo de hacer un poco de todo; no interactúa con su rasgo). Reabre D-123 en parte: D-123 buscaba que la partida empezara igual para todos; la medida (P1) dice que empezar igual es empezar sin decisiones.
- **Alternativa con menos cambio de reglas:** antes del duelo 1, elegir 1 de 3 balas del `reward_pool`. Da la misma decisión y no toca personajes; cuesta una pantalla.
- **Por qué divierte:** el duelo 1 ya pide colocar una bala, y cada personaje se juega distinto desde el primer turno.
- **Pilar:** suerte que se controla; partidas distintas.
- **Riesgo:** sube el duelo 1, que ya está por encima de 90 % en tres personajes. Compensar con +1 de salud al tramo 1 si hace falta.
- **Medir:** `--sim 2000`: duelo 1 entre 75 y 90 %, y la diferencia entre bot y bot aleatorio en los duelos 1 a 3 debe crecer. Jugando: ¿el primer duelo se recuerda?

### D. El giro voluntario no cae en la recámara actual
- **Qué cambia:** el giro voluntario elige entre las otras 5 recámaras (las 2 opciones del Tahúr, también distintas de la actual). Los giros de inicio y de recarga siguen uniformes. Es la regla que D-121 dejó para decisión.
- **Por qué divierte:** gastar un giro siempre cambia algo; desaparece la sensación de la nota 3.
- **Pilar:** suerte que se controla.
- **Riesgo:** con 4 Plomo de 6, el giro puede seguir dejando "otro Plomo". Por eso hace falta también el aviso en pantalla: "Recámara 4 -> 2: otro Plomo".
- **Medir:** prueba de reglas (nunca repite en 1 000 giros con semilla). Jugando: ¿vuelve a salir la queja?

### E. Pantalla final que tira de la siguiente partida
- **Qué cambia:** la final añade "Mejor racha de El Chico: 6 (te faltaron 2)", el siguiente desbloqueo con lo que falta ("Carabina: racha 6, te faltan 2") y un botón "Revancha contra El Capitán del Riel" que empieza una partida nueva con el mismo personaje y arma.
- **Por qué divierte:** el jugador sale con una meta concreta y cercana.
- **Pilar:** ganas de otra partida.
- **Riesgo:** ninguno de reglas. "Revancha" no puede llevar al mismo rival sin cambiar el sorteo; solo es un nombre para "otra partida".
- **Medir:** jugando: ¿se pulsa otra partida sin que nadie lo pida? Es la pregunta del proyecto.

### F. Trébol y Cierre que se noten
- **Trébol:** hoy pide girar y que la bala sea justo la que toca. Propuesta: "Si disparas el Trébol tras girar en este turno, recuperas el giro y miras la recámara siguiente del rival". Da información, que encaja con la regla de no dar bonus planos.
- **Cierre:** hoy pide ser la última bala viva de la fila; el bot nunca lo consigue. Propuesta: "Si al dispararla no queda bala viva por delante" pasa a "si queda 1 o ninguna".
- **Pilar:** combinaciones. **Riesgo:** el Trébol puede hacer el revólver más fácil (el revólver es hoy el arma más difícil, P4). **Medir:** Trébol elegido por encima del 10 % y Cierre con recargas gratis por encima de 0,2 por duelo, sin subir la mediana de su arma más de 1. Cambia reglas.

### G. Sucesos que pesen
- Salen en el 17,9 % de los duelos de revólver y el 29 % de los avisos nunca se cobran (el duelo acaba antes). El Granero no quita salud nunca y la Estampida casi siempre se paga con salud (530 pagos con bala frente a 8 527 castigos), porque solo hay un Fogueo.
- **Qué cambia:** probabilidad de 1 de 2 a 2 de 3 (datos), aviso desde el turno 1 o 2, y la Estampida acepta "1 bala sin daño" (Fogueo, Esquiva o Whisky), lo que da uso a Esquiva y Whisky.
- **Pilar:** suerte que se controla. **Riesgo:** más duelos con castigo de salud bajan la curva. **Medir:** "sin cobrar" por debajo del 15 % y la Estampida pagada con bala al menos el 30 %.
- **Legibilidad:** en `vg_suceso` el texto "Pulsa 1 o 2. Las recámaras marcadas se gastan sin disparar." queda medio tapado por los botones, y la columna central mezcla el rasgo de La Viuda con el suceso. Además el registro muestra que el rival pagó antes que el jugador ("El Farolero gasta un Plomo contra los bandidos" y después "te toca pagar"), mientras que `DISENO.md` dice "primero el jugador, después el rival". No lo he podido comprobar en las reglas: puede ser el orden de turnos o un error del documento.

### H. Sensación del disparo
Lo que falta, por orden de efecto:
1. Escala del golpe: el número flotante y la sacudida crecen con el daño (2 frente a 5 o 10). Pausa breve (hit-stop) de 60 a 100 ms en golpes de 5 o más y al estallar una mecha.
2. Sonido propio por familia de bala: hoy hay disparo, clic, giro y escudo; faltan explosión de mecha, chisporroteo de quemadura, lazo y trago. Se pueden sintetizar como las puertas (D-027), sin assets nuevos.
3. Combo con remate: cuando salta, el cordón se ilumina, suena un acorde corto y el texto del combo sale más grande que el del daño.
4. Tensión al girar: el último tramo del frenado más lento cuando la recámara que viene decide el duelo (salud del rival menor o igual que el daño de la bala). Solo presentación: lo calcula `Preview`, no la UI.
5. Salud baja: latido y borde rojo con 4 o menos.
- Pilar: legible en 10 segundos. Sin reglas. Riesgo: ruido y destellos (respetar "Reducir destellos" y el volumen de efectos). Medir: el usuario juega dos minutos y dice qué disparo recuerda. La música y los sonidos siguen sin escucharse por el usuario (D-065): sin eso, cualquier juicio de sonido es a ciegas.

### I. Dificultad por arma y La Horca
- **Qué cambia:** las armas desbloqueadas dejan de bajar la dificultad. Opción 1: el tramo 1 escala con el arma (+2 de salud a los rivales con Recortada, Carabina y Trilladora). Opción 2: en La Horca, los pistoleros del pueblo de racha 0 a 4 llevan revólver y carga inicial, para que el arma inicial tenga retos que ganar.
- **Pilar:** suerte que se controla (perder por algo que se entiende). **Riesgo:** toca rivales; vuelve a mover la relación de armas. **Medir:** duelo 1 por debajo del 95 % con cualquier arma; racha PvP mediana con revólver de al menos 2; El Predicador con Recortada por debajo del 10 % en el tope.

### J. Curación completa tras un jefe
- **Qué cambia:** al ganar a un jefe, curar hasta el máximo (`heal_after_boss`, dato nuevo). Hoy se curan 12 de 19 a 21.
- **Impacto bajo:** las derrotas se concentran en los jefes, no en el duelo de después. Ayuda sobre todo en La Racha, donde hay jefes en 15, 20, 25...
- **Riesgo:** poco. **Medir:** `--sim` no informa de la salud al empezar cada duelo; hace falta añadir esa medida para saber si cambia algo (ver Spec 013, tarea 1).

### K. El Predicador como meta
- Desbloquearlo con un logro visible del pilar de combos, por ejemplo "Activa 3 combos distintos en una partida". Es una decisión pendiente del usuario (ESTADO). Da una meta que no es solo racha y enseña los combos.

## 4. Respuesta a cada nota de juego (2026-12-18)

1. **Guardar personaje y aspecto por personaje.** Cambio de interfaz y de guardado, no de reglas. Hoy lo equipado es común a todos (D-071). Propuesta: recordar el último personaje y arma en la selección, y guardar lo equipado por personaje (`equipped.<pj>.<capa>`). Reabre D-071 porque lo pide el usuario. Coste bajo; necesita versión nueva de `best.txt` con migración.
2. **Fuego que se acumula y que le afecten las balas que suman.** Es un cambio de diseño. Hoy una segunda quemadura renueva los 2 turnos sin sumar (`duel.lua`: "se renueva, no se acumula"). El Rebote ya suma +2 al impacto del Fuego (D-009), pero no a la quemadura, y eso no se ve. Propuesta: el combo Brasa (sección 5), que suma por posición en vez de siempre, y una línea en el registro que diga "Rebote +2 al impacto; la quemadura sigue en 1". Que el Rebote o el Saloon suban la quemadura iría contra la regla de no dar bonus planos en combos; como regla de bala se puede, pero haría la Mecha corta todavía más fuerte. Pide aprobación.
3. **"Al girar parece que te deja la misma bala".** Percepción, no fallo: D-121 midió el giro uniforme (repite recámara 104 de 599 veces; esperado 100). La causa más probable es otra: con la carga inicial, 4 de 6 recámaras son Plomo, así que dos de cada tres giros dejan "un Plomo" aunque la recámara cambie. Propuesta D (el giro voluntario no repite recámara) y decir en pantalla de qué recámara a cuál se ha ido. La propuesta C (cartuchera inicial menos uniforme) también lo reduce.
4. **Curar del todo tras cada jefe.** Cambio de diseño en datos. Aceptable y barato (propuesta J), pero de impacto pequeño: no ataca donde se pierde. Antes de decidir, medir la salud con la que se empieza el duelo siguiente a un jefe.
5. **Hacen falta más combos.** Correcto, y las medidas lo confirman: solo funciona la Mecha corta (70 por cada 100 duelos) y el Nudo no sale nunca. Propuestas B y sección 5.

Notas antiguas de "Qué falta" en `ESTADO.md` que siguen abiertas y conectan con esto: la Spec 012 cerró casi todo el bloque E; Vistazo (D-129) sigue aplazado y encaja con la propuesta F del Trébol (información en lugar de daño). "Abandonar en PvE no guarda nada" sigue sin decidir: con la propuesta E, guardar al menos la mejor racha al abandonar evita que se pierda una marca.

## 5. Combos nuevos

Todos son parejas de vecinas en el orden de disparo, como los de D-127, así que funcionan con cualquier giro. Ninguno suma daño plano.

| Combo | Pareja | Efecto | Qué decisión pide |
| --- | --- | --- | --- |
| **Brasa** | Fuego justo antes de Fuego | La segunda quemadura suma sus turnos a la que queda (hasta 4) en vez de renovarla | Juntar dos Fuego compite con poner el Fuego delante de la Dinamita. Responde a la nota 2 |
| **Parapeto** | Fogueo justo antes de Rebote | El escudo de ese Fogueo no se pierde al empezar tu siguiente turno: dura una vuelta más | Da uso al Fogueo de la cartuchera inicial y al Rebote (0,78 veces el Plomo); defensa que se planea |
| **Revés** | Rebote justo antes de Lazo | La bala que el Lazo anula le estalla en la mano al rival: su daño base se lo hace él mismo (un Fogueo anulado no da escudo a nadie) | Leer la intención del rival y colocar el Lazo para que caiga sobre su mejor bala. Da peso al Lazo (0,55) |
| **Contragolpe** | Esquiva justo antes de una bala con daño | Si la Esquiva anula un daño, la recámara siguiente dispara en ese momento, fuera de turno, y queda gastada | Da a la Esquiva (elegida el 5,6 %) un premio que se ve. Pide pensar cuándo llegará el golpe del rival |
| **Nudo (rehecho)** | Lazo justo antes de Punta hueca | En lugar de quitar el escudo: si el disparo anulado por el Lazo era un Fogueo o una Esquiva, la Punta hueca dispara dos veces | Mismo par, pero con un efecto que sale cuando el jugador lee la intención del rival. Hoy se activa 0 veces por cada 100 duelos |

Riesgos: Contragolpe y Revés añaden eventos fuera de turno que la intención del rival y el bot tienen que entender (como el Salto de plata, D-135). Brasa puede empujar otra vez hacia la quemadura; medir con R3.9. Valen para los dos lados (D-124), así que El Brasero (Fuego, Plomo, Fuego) o El Trampero (Lazo, Plomo, Rebote) podrían reordenarse para mostrarlos.

## 6. Qué haría primero en la Spec 013

1. **Medir antes de tocar.** Que `--sim` informe de la salud al empezar cada duelo (sobre todo tras un jefe) y del porcentaje de turnos en que el bot hace algo distinto de disparar. Que el bot dé valor a Esquiva, Whisky y Lazo, para que la tabla de balas diga algo de ellas. Sin cambiar reglas.
2. **Arreglos pequeños de las notas.** Recordar personaje y arma, y aspectos por personaje (nota 1). Hacer que el giro voluntario no repita recámara y mostrar el cambio en pantalla (nota 3, propuesta D). Corregir el texto tapado del suceso y aclarar el orden de pago (G).
3. **Combos.** Brasa, Parapeto y el Nudo rehecho, con intención, bot, cordón y prueba, y la recompensa que señala la pareja (propuesta A). Revés y Contragolpe quedan para una segunda tanda, tras medir los tres primeros.
4. **Primer duelo con decisión.** Elegir entre la bala de personaje en la recámara 6 o "elige 1 de 3 antes del duelo 1" (propuesta C), medir el duelo 1 con `--sim 2000` y ajustar el tramo 1 si pasa del 90 %.
5. **Pantalla final con meta y prueba del usuario.** Propuesta E y una partida de El Camino jugada por el usuario y su amigo, con la pregunta de siempre: ¿quieren jugar otra sin que se lo pidan?

## Contradicciones con `DISENO.md` y cosas sin comprobar

- `DISENO.md` está atrasado respecto al código:
  - La tabla "Rivales (7)" lista los rivales históricos (El Forastero, El Matón, La Cazadora, El Coronel...) con revólver y `fixed`. `src/data/rivals.lua` tiene 13 rivales por tramos, con Carabina y Trilladora y los niveles `steady` y `tactical`.
  - Dice que ningún rival lleva Esquiva, Whisky ni Lazo; El Trampero, El Parejero y El Juez llevan Lazo.
  - Sigue marcando como **(no hecho)** los combos, los sucesos, cerrar sin girar, las balas de arma y el rasgo nuevo de La Viuda, y la fila de "Qué hay hoy" también.
- Comentarios desfasados en `src/data/run.lua`: la curación dice "con 9-11 de salud máxima" (hoy es de 19 a 21) y el Enterrador dice "nunca baja de 6" cuando `min = 4`.
- El orden de pago del suceso (sección G) no cuadra entre la captura y el diseño. No lo he comprobado en las reglas.
- Sin comprobar: nada jugado a mano. No he oído la música ni los sonidos. Las cifras de Esquiva, Whisky, Lazo y Trilladora dependen de un bot que no las juega bien. No he capturado la recompensa con una bala de arma, la intención con un combo ni la pantalla de La Horca.
