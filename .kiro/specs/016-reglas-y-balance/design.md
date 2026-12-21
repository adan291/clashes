# Diseño: 016 Reglas y balance

Estado: **aprobado por el usuario el 2026-12-21** (D-180 a D-188). Elegidas: Plata B, Cierre con C2 y C3 (C1 queda como registro de lo descartado), Saloon a una copia. Cómo se construyen los requisitos sin romper la separación entre reglas y presentación ni el determinismo. Los nombres de campos y funciones nuevos son propuesta; la tarea que los implementa puede cambiarlos si lo justifica en `BITACORA.md`. Números en la escala ×2 de hoy (D-157), en `src/data/`.

## Principios

- Las reglas leen campos de `src/data/`, nunca ids (D-058, D-160). Los efectos nuevos son entradas del catálogo de `src/rules/effects.lua`; los rasgos, `kind` de `src/rules/traits.lua`; los combos, datos de `src/data/combos.lua`.
- La pantalla solo anima eventos y lee lo que expone `Duel`; no recalcula la Plata ni el Barril.
- **Orden:** primero los cambios de números que no piden código (R1, R2), después las reglas (R3 a R8), después la pantalla (R10) y al final el balance (R8 número, R9), porque cada regla mueve el balance. Cada tarea de reglas sube `rules_version` (27 hoy) y regenera la huella; ninguna hace `--sim` largo (lo hace `check.ps1` con su medida corta).

## Números iniciales

| Dato | Hoy | Spec 016 | Etiqueta | Archivo |
| --- | --- | --- | --- | --- |
| Plomo, daño | 4 | 3 | Aprobado | `bullets.lua` |
| Armero, Plomo / Fogueo | +2 / +2 | +1 / +1 | Aprobado | `run.lua` (`events.armero.upgrades`) |
| Saloon, bonus | +2 a todas las de un tipo | +3 a una bala | Aprobado (+3), Propuesta (una bala) | `run.lua` (`events.saloon.bonus`) |
| Plata | 2, +2 por hueco, máx. +6 | 2, +1 por disparo desde la recarga, máx. +4 | Aprobado (regla), Propuesta (tope) | `bullets.lua` |
| Cierre, daño | 2 | 1 | Aprobado | `bullets.lua` |
| Juana, Plomo | +2 de escudo normal | Barril +1 | Aprobado | `characters.lua` |
| Juana, Fogueo | +2 de daño | +1 de daño | Aprobado | `characters.lua` |
| Trilladora, balas iniciales | 5 | 8 (3 Plomo más), cartuchera 13, de partida; la tarea 8 mide 7 / 8 / 9 y elige | Aprobado (D-187) | `weapons.lua` |
| Resto (salud, `max_hp_mod`, `damage_mod`, rivales, curación) | - | Sin cambio hasta la tarea de balance | Hipótesis | - |

Dirección esperada (**Hipótesis**, se comprueba en la tarea de balance): el Plomo a 3 baja el daño de los dos lados, pero el del rival más, porque sus tambores son casi todo Plomo y los del jugador ganan balas de recompensa; la curva del revólver sube algo. La Trilladora pierde un tercio por Plomo (3 a 2 con la punta fina), que compensan las 3 balas más. Juana baja (de 2 a 1 en cada parte de su rasgo), sobre todo al principio (hoy gana el duelo 1 el 98 %).

## R1 y R2: números

- `bullets.plomo.effects[1].amount` 4 -> 3. `events.armero.upgrades.plomo.amount` y `fogueo.amount` 2 -> 1.
- Textos: la descripción del Plomo sale del dato. El Armero (`src/ui/event_view.lua`, `M.TEXT.armero` y las tarjetas): regla "Todos tus Plomo hacen +1 de daño o todos tus Fogueo dan +1 de escudo, hasta el final de la partida." y precio "Precio: entregas 1 bala de tu cartuchera (la pierdes) o bajas 8 tu salud máxima (para siempre)." En el modo de pago, la ayuda dice "Elige la bala que entregas" o "Salud máxima N -> M".

## R3: Saloon con una bala

- `events.saloon.bonus` 2 -> 3. La elección pasa de `{ bonus = bullet_id }` a `{ bonus = pos }` (posición de la cartuchera). `run.bonus_next_duel = { pos = pos, bullet_id = id, amount = 3 }`.
- La copia se sigue hasta el duelo siguiente. Lo primero que hace la tarea es ver cómo la carga y la recarga toman balas de la cartuchera (posición o tipo). Si la carga trabaja por posiciones, la recámara que lleve esa posición tiene el bonus; si trabaja por tipos, se marca la primera recámara cargada con ese tipo en la carga cerrada, y la carga lo muestra (marca "+3") para que el jugador sepa cuál es. Si ninguna de las dos se puede sin cambiar el formato de la carga o de la foto, **parar y preguntar** (R3.4).
- El bonus sigue en `ctx.extra` (primer impacto, como la cadena). Validación: la posición existe y su bala tiene número. Bot: elige la copia de su bala con más daño que vaya a cargar.
- Pantalla: la ayuda del modo `bonus` dice "Elige la bala que hará +3 en el duelo siguiente"; la tarjeta "PAGAR 4: pagas 4 de salud y la bala que elijas hace +3 en el duelo siguiente".

## R4 y R5: contador de disparos y Plata

### Contador

- Campo nuevo en el combatiente: `shots_since_reload` (entero). Se pone a 0 en `Duel.new` y al cerrar cualquier recarga del tirador (de pago, gratis, en caliente), salvo si C2 se aprueba y la recarga es la gratis del Cierre.
- Lo sube el efecto `damage` al terminar sus impactos, en 1 por impacto resuelto (con `hits` y `volley_hits`), si la bala cuenta según R5.3. Un clic no llega al efecto y no cuenta. La recámara 1 de El Chico resuelve dos veces y cuenta dos veces.
- Opción A (solo Plomo): campo de dato `counts_for_plata = true` solo en el Plomo y en la Doble (la regla no nombra balas). Opción B (todas las de daño): cuenta todo efecto `damage`; sin campo nuevo.

### Plata

- Campos nuevos del efecto `damage`: `per_shot` (suma por disparo contado) y el `max_bonus` de hoy. Plata: `{ kind = "damage", amount = 2, per_shot = 1, max_bonus = 4 }`. `per_dead` sale del dato de la Plata; si ninguna bala ni rival lo usa, se quita del catálogo con su prueba.
- El bonus se lee antes de sumar los impactos de la propia Plata. Va a cada impacto (como hoy `per_dead`); la Plata tiene uno. `parts.plata` y `parts.shots` en el evento para el registro.
- `Duel:visible` y `Preview` exponen el daño actual de la Plata para el tambor, "Ahora" y la intención. El bot valora la Plata con su número del momento.

### Comparación de R5.3 (para el usuario)

| | A. Solo Plomo (y la Doble 2) | B. Todas las balas de daño |
| --- | --- | --- |
| Qué pide | Muchos Plomo y Doble antes de la Plata | Cualquier bala de daño antes de la Plata |
| Con la partida avanzada | Se debilita al cambiar Plomo por balas especiales | Se mantiene |
| Combinaciones | Plata con Juana y la Trilladora (muchos Plomo) | Plata con Doble, El Chico, Postas en descarga y la Trilladora |
| Legible | "Suma tus Plomo desde la recarga" | "Suma tus disparos desde la recarga" |
| Regla | Un campo de dato por bala que cuenta | Ninguno |
| Coherencia con "la Doble cuenta 2" | Excepción (solo dos balas) | Regla general: cada impacto cuenta |

**Elegida: B** (D-184). A cambio de A, la Plata pierde su relación con el Plomo; si el usuario quiere esa relación, A es igual de barata de construir.

### Doble

- Sin cambio de regla en la Doble salvo contar 2. Confirmaciones del diseñador (R4.2, R4.3, R4.4): el Rebote y el Saloon solo al primer impacto, el primer turno la ve como una recámara y el Lazo, la ráfaga, la Metralla y la cadena miran recámaras. Hoy el código ya hace las tres primeras (`run.damage` en `src/rules/effects.lua`: Rebote y `extra` con `i == 1`); la tarea lo fija con pruebas.

## R6: Cierre

- `bullets.cierre.effects[1].amount` 2 -> 1. Con la Trilladora, 1 (mínimo).
- **C1 Cerrojo (descartado, D-185)** (`combos.lua`: `bullet = "cierre", neighbor = "fogueo", side = "before", effect = "copy_shield"`): efecto de combo nuevo que da al tirador el escudo del Fogueo vecino (base + Armero). Código: una entrada en `combo_catalog`. Pilar: Combinaciones. Riesgo: otra forma de escudo; vale lo de un Fogueo más.
- **C2 Cuenta larga (elegido)**: el efecto `free_reload_if_last` marca la recarga gratis; al cerrarla, `shots_since_reload` no vuelve a 0. Código: una condición en el reinicio del contador. Pilar: Combinaciones (Cierre al final de la fila y Plata al principio de la siguiente). Con el tope +4 no se dispara.
- **C3 Traca (elegido)** (`combos.lua`: `bullet = "dinamita", neighbor = "cierre", side = "after", effect = "on_reload"`): solo datos; usa el efecto de la Cuenta atrás. Pilar: Combinaciones. Con la Carabina, la Dinamita deja de tener que ir la última para estallar al recargar si el Cierre va detrás. Si la misma Dinamita tiene Mecha corta, gana la Mecha corta (como hoy con la Cuenta atrás).
- Nombres y textos en `src/ui/text.lua`: "Cuenta larga: la recarga del Cierre no reinicia la Plata", "Traca: la mecha estalla al recargar".
- Bot (`Bot.load`): con un arma no circular, el Cierre va en la última recámara cargada; con el revólver, el bot no lo cambia. Con una Dinamita en la cartuchera, la pone justo antes del Cierre (Traca).

## R7: Juana y el Barril

- Dato: `trait = { kind = "cross_rounds", pairs = { plomo = { barrel = 1 }, fogueo = { damage = 1 } } }`. `barrel` es campo nuevo del par (escudo que dura); `shield` y `damage` siguen siendo válidos para otros datos.
- Combatiente: campo `barrel` (entero, 0 al empezar el duelo). El inicio de turno (pérdida de escudo, D-010) no lo toca. `Effects.deal_damage` absorbe primero con `shield` y después con `barrel`; el evento `damage` lleva `absorbed` total y `barrel_absorbed`. "Tiene escudo" (Punta hueca, `no_shield`) es `shield + barrel > 0`. `shield_break` (Nudo) pone los dos a 0.
- Al cerrar una recarga del dueño: si `barrel > 0`, evento `barrel_lost { who, amount }` y `barrel = 0`. Al acabar el duelo no se guarda.
- Eventos `barrel { who, amount, total }` y `barrel_lost`. Registro, HUD ("Barril N" junto al escudo, color propio de `palette.lua`), texto flotante y aviso en el botón de recarga ("[R] Recargar (pierdes el turno y el Barril)") con `Duel:reload_cost()`.
- Fotos y rival: el rasgo va en la foto como hoy; el rival con el rasgo de Juana usa las mismas reglas.

## R8: Trilladora con más balas

- Campos nuevos del arma: `start_extra` (lista de ids de bala, por defecto vacía) y `bandolier_max_mod` (entero, por defecto 0). Validación: las balas existen y `#start_extra <= bandolier_max_mod` (para no dejar la cartuchera más llena que en las otras armas).
- `Run.new`: la cartuchera inicial es la del personaje más `start_extra`; el tope es `bandolier_max + bandolier_max_mod`. La carga inicial es la del personaje y las balas extra van en las primeras recámaras vacías en orden (con la Trilladora: 6, 7 y 8; la 9 queda vacía con 3 extra).
- La Horca (empieza con la cartuchera inicial), el desafío del día y la práctica pasan por `Run.new`. `Photos.check` y el servidor aceptan el tope del arma de la foto.
- Ficha de la selección (`weapons.gatling.pro`): "9 recámaras, 3 balas por disparo; empieza con 8 balas." (texto que sale del dato).
- Prueba: partida nueva con Trilladora (8 balas, carga inicial con la 9 vacía, tope 13) y con revólver (sin cambio).

## R10: línea "Ahora"

- Hoy la frase de la ráfaga junta los nombres y añade las mejoras al final. Cambia a construir cada trozo por recámara: `nombre .. marca` (marca " (+1)" si la bala tiene mejora o bonus del Saloon) y después el resumen de números.
- `src/ui/text.lua` (la función que arma la frase del disparo) y `src/ui/duel_view.lua` (quien la llama). Sin `rules_version`.
- Prueba en `tests/` con una ráfaga Plomo mejorado + Plomo mejorado + Fogueo: la cadena contiene "Plomo (+1) + Plomo (+1) + Fogueo" y no termina en "+1". Captura con `--char viuda --upgrade plomo` y la Trilladora, leída.

## R9: balance

- R0: `--sim 300` tras las tareas 1 a 8, copiado en `BITACORA.md`.
- Trilladora: medir 2, 3 y 4 balas extra con `--sim 300` y elegir el menor número que cumple R8.6; si ninguno cumple, el más cercano y anotarlo.
- Después, por orden de R9.2 y una palanca cada vez: salud de personajes (de 2 en 2), `max_hp_mod` y `damage_mod`, rivales por tramo y `heal_between_duels`. Cada ronda con su tabla en `BITACORA.md`.
- Medida final `--sim 2000`, una vez. Lo que quede fuera, en `ESTADO.md` (pendiente del usuario) con su número.
- Si dos rondas seguidas con la misma palanca no acercan una medida a su rango, se deja esa medida fuera y se documenta (regla de dos intentos de `workflow.md`).
