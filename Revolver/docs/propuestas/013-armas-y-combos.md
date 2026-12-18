# Propuesta 013: armas con identidad y combos por arma (2026-12-18)

Respuesta a las dudas del usuario jugando. Sin cambios en código ni datos: todo cambia reglas y pide aprobación (AGENTS.md, regla 2). Complementa `valoracion-general.md`. Números provisionales y sin medir salvo donde se indica.

## Cómo funciona hoy (comprobado en el código)

| Duda | Respuesta | Fuente |
| --- | --- | --- |
| ¿Con cuántas balas empieza la Trilladora? | Con las 5 de la cartuchera inicial en las recámaras 1 a 5 y 4 vacías. Ráfagas: Plomo, Plomo y Fogueo; Plomo, Plomo y hueco; tres huecos (un turno perdido entero). Tras el primer disparo quedan "Balas: 2 de 9" | `src/rules/run.lua` línea 191; captura `vg_trill.png` |
| ¿La recarga de 3 turnos qué hace? | Quien recarga pierde 2 turnos y el otro juega 3 seguidos. En esos turnos, al que espera no se le aplican quemaduras ni mechas, pero al que juega sí: sus mechas estallan sin que el otro pueda responder | `src/rules/duel.lua`, `rival_turn` y `start_turn` |
| ¿Disparar 3 balas cuenta como 3 turnos? | No. La ráfaga es un turno: las quemaduras y mechas solo avanzan al empezar cada turno. Lo que da turnos seguidos al rival es la recarga de 3, no la ráfaga | `start_turn` |
| ¿Qué pasa con 2 Dinamitas? | Cada una enciende su mecha de 5. Puede haber 2 mechas a la vez por tirador; la tercera no prende (D-100). Dos Dinamitas en la misma ráfaga estallan juntas: 10 de daño en el mismo turno | `bullets.lua` (`max_fuses = 2`), `start_turn` |
| ¿La Mecha corta cambia con el arma? | No: los combos son iguales en todas las armas (D-127). En la Trilladora, Fuego y Dinamita en la misma ráfaga hacen que la mecha estalle en el turno siguiente | `src/data/combos.lua` |
| ¿Qué hace la Carabina? | 8 recámaras en fila, sin giros. El puntero no vuelve al principio y, al acabar la fila, hay que recargar. Su ventaja es que sabes qué viene. En pantalla se juega como un revólver sin giros: no tiene ninguna acción propia | `weapons.lua` |

Fallo de pantalla encontrado: con la Trilladora el botón dice "[R] Recargar (pierdes el turno)", pero la recarga cuesta 3 turnos (`vg_trill.png`).

Medidas actuales de la Trilladora (`--sim 2000`, hoy): de 4,7 a 5,9 de daño por turno (revólver, 2,0 a 2,6). Los duelos duran de 2,7 a 3,3 turnos (revólver, 6,3 a 7,6). Hoy eso se compensa con -9 de salud máxima (10 a 12 de salud, D-140): es un cañón de cristal. Gana o pierde en dos turnos, y eso se siente injusto en los dos sentidos.

## 1. Trilladora: se calienta en lugar de recargar 3 turnos

**Propuesta:**
- 6 recámaras (2 ráfagas de 3). La cartuchera inicial llena 5 y deja 1 hueco, igual que en el revólver.
- **Calentón:** después de disparar, la Trilladora queda caliente durante tu turno siguiente. Ese turno no puedes disparar, pero sí recargar (sin coste extra) o esperar. Después vuelve a disparar.
- Recarga de 1 turno, como el revólver. Si recargas mientras está caliente, no pierdes nada: es el turno en que no ibas a disparar.
- Salud: de -9 a -3 (a medir). Al disparar cada dos turnos, el daño por turno baja más o menos a la mitad.
- Se aplica igual a El Molinero.

**Por qué divierte más:** los turnos vuelven a alternar siempre (resuelve la duda de los turnos seguidos), el rival tiene un turno para reaccionar a cada ráfaga y el turno caliente se convierte en una decisión: recargar para reordenar o guardar las balas que quedan.

**Riesgos:**
- Recargar en cada turno caliente puede ser siempre lo mejor. Entonces la Trilladora dispararía siempre sus 3 mejores balas. Si pasa, la recarga en caliente cuesta el turno siguiente.
- La Metralla (quema si las 3 hacen daño) se vuelve más fácil. Medirla.
- Cambia reglas y una regla nueva (estado `hot`); `rules_version` sube.

**Medir:** con `--sim 2000`, el daño por turno de la Trilladora debe quedar como mucho en 1,5 veces el del revólver, los duelos en 4 turnos o más, la relación de armas por debajo de 2 y la proporción de turnos calientes en los que el bot recarga. Jugando: ¿se entiende el turno caliente sin leer el registro?

**Alternativa más barata (solo datos):** 6 recámaras con recarga de 2 turnos. No arregla los turnos seguidos del rival.

## 2. Turnos seguidos por una recarga larga

Con el calentón la Trilladora deja de necesitar una recarga de varios turnos y `reload_turns > 1` queda sin uso. Si se mantiene para otra arma, propongo que el turno perdido cuente como turno normal del que espera: le avanzan sus quemaduras y sus mechas, y pierde el escudo. Así nadie juega dos turnos con efectos mientras el otro está congelado.

## 3. Combos distintos por arma

Hoy un combo vale lo mismo en todas las armas. Eso hace que la Mecha corta sea lo mejor con cualquier arma (de 35 a 91 activaciones por cada 100 duelos) y que las armas compartan construcción. Propuesta: cada combo se declara por arma en `src/data/combos.lua`, con su efecto, y un arma puede no tenerlo. Reabre D-127, que los quería iguales en todas, porque la medida muestra que así se juntan en una sola construcción.

| Combo | Revólver | Recortada | Carabina | Trilladora |
| --- | --- | --- | --- | --- |
| Mecha corta (Fuego antes de Dinamita) | La mecha estalla en 1 turno (como hoy) | Solo en descarga doble (F): estalla en 1 turno | No existe | En la misma ráfaga: la mecha **no** se acelera; el Fuego quema 1 turno más |
| Nudo | Rehecho (ver `valoracion-general.md`) | Igual | Igual | No existe |
| Salto de plata | Como hoy | No existe (ya no hace nada) | Como hoy | No existe |
| Propio del arma | Brasa (Fuego tras Fuego suma turnos de quemadura) | Parapeto en descarga (Fogueo y Rebote: el escudo dura una vuelta) | Cuenta atrás (ver abajo) | Andanada (3 balas iguales en una ráfaga: el rival pierde su escudo antes del impacto) |

Sobre la idea de que la Mecha corta "sume daño a la Dinamita" con la Trilladora: va contra la regla que pusiste en la Spec 012 (los combos no dan "+N de daño", `DISENO.md`). Además empuja en sentido contrario a lo que pides, que es bajar el daño de la Trilladora. Por eso propongo que en la Trilladora la Mecha corta no acelere nada y solo alargue la quemadura. Si prefieres el daño, es una excepción a tu regla y lo decides tú.

## 4. Dinamita

- Con las reglas de hoy, 2 Dinamitas son 10 de daño retardado, y en la Trilladora pueden salir en la misma ráfaga. Con el calentón (sección 1) la ráfaga sigue pudiendo llevar 2, pero el rival tiene un turno entero para responder antes de que estallen.
- Propuesta: el tope de mechas pasa de 2 a 1 **solo en la Trilladora** (dato por arma, `max_fuses`). En el revólver dos mechas son una apuesta que se ve venir. En una ráfaga son un golpe de 10 sin respuesta.
- La Dinamita sigue siendo la bala dominante (elegida el 67 %, 2,13 veces el Plomo). La propuesta de `ESTADO.md` (que la Mecha corta no la acelere tanto, o bajar 1 su daño) sigue abierta para el revólver.

## 5. Carabina: una acción propia

Hoy es un revólver sin giros con 8 recámaras. Propuesta: **Palanca (G)**, una vez por turno y gratis, saltas la recámara actual sin dispararla. La bala saltada queda gastada hasta la siguiente recarga. Después disparas o recargas.
- **Por qué divierte:** el giro del revólver es azar; la palanca es control a cambio de perder balas. Encaja con su texto ("tú mandas en el orden"): guardar la Punta hueca hasta que el rival pierda el escudo, o saltar un Fogueo cuando no hace falta.
- **Combo propio, Cuenta atrás:** una Dinamita en la última recámara cargada de la fila estalla al momento cuando recargas, en lugar de esperar a su mecha. Pide posición absoluta, que solo tiene sentido en un arma que no gira.
- El Cierre (bala de la Carabina) se juega mejor con la palanca: saltar hasta dejarlo de último.
- **Riesgo:** la palanca puede ser demasiado buena, porque deja elegir siempre la mejor bala. Si pasa, que gaste 1 de salud o que solo se pueda una vez por recarga.
- **Medir:** palancas por duelo, Cierres con recarga gratis por encima de 0,2 por duelo y mediana de la Carabina sin subir más de 1.

## Orden propuesto

1. Corregir el texto del botón de recarga de la Trilladora. Solo pantalla, no necesita aprobación de reglas.
2. Trilladora con 6 recámaras y calentón, con su tope de 1 mecha. Medir antes y después con `--sim 2000`.
3. Combos por arma: primero la tabla con lo que ya existe (Mecha corta y Salto de plata por arma) y después los combos propios.
4. Palanca de la Carabina.

Cada paso es una tarea con su prueba, `check.ps1`, captura y partida del usuario.

## Decisiones que necesito

- ¿Calentón con recarga en caliente gratis, o la recarga en caliente cuesta el turno siguiente?
- Mecha corta en la Trilladora: ¿sin aceleración y con quemadura más larga (propuesta), o con daño extra (excepción a tu regla)?
- ¿Combos por arma (reabre D-127) o los mismos para todas, con la Trilladora sin Mecha corta?
- ¿Palanca para la Carabina, o prefieres otra identidad?
