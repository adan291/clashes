# Diseño: 014 Trilladora de 9, daño por arma, rarezas y efectos en datos

Estado: aprobado por el usuario el 2026-12-18 (D-156 a D-161). Cómo se construyen los requisitos sin romper la separación entre reglas y presentación ni el determinismo. Los nombres de funciones existentes se comprobaron en el código el 2026-12-18 (`src/rules/duel.lua`, `bullets.lua`, `combos.lua`, `events.lua`; `src/ui/load_view.lua`). Los nombres nuevos son propuesta y la tarea que los implementa puede cambiarlos si lo justifica en `BITACORA.md`. Decisiones abiertas cerradas por el usuario: ráfaga vacía sin regla nueva (D-156), 4 rarezas (D-159) y catálogo cerrado de efectos (D-160).

## Principios

- Las reglas leen campos de `src/data/`, nunca el id de un arma, una bala ni un personaje (D-058). Esta Spec lo extiende a los efectos de las balas, los rasgos y los combos.
- La pantalla solo anima eventos y lee lo que expone `Duel`; no recalcula reglas.
- Ningún número de balance en reglas ni en UI.
- **Orden de trabajo:** primero la línea base, después la reorganización sin cambios, después los cambios de reglas y números. Así cada paso se compara con el anterior y un cambio de resultado no se esconde detrás de la reorganización.

## Línea base y huella (R7.1)

- `tests/golden/` (fuera de `src/`): por cada combinación personaje-arma de `sim_order` y `Weapons.order`, K partidas del bot con semillas fijas (propuesta: 5, total 100 partidas, que pasan por rivales, jefes, sucesos y eventos).
- Huella = lista de eventos de cada duelo serializada en orden con sus campos ordenados por nombre. Se guarda un resumen por partida (longitud y suma de comprobación sencilla en Lua puro) y, para depurar, el volcado completo de la primera diferencia.
- `tests/test_huella.lua` repite las partidas y compara. Falla diciendo la partida, el duelo y el primer evento distinto.
- La salida de `--sim 2000` de la línea base se copia en `BITACORA.md`.
- La huella se regenera solo a propósito (`--golden write`), en las tareas que cambian el resultado, y la tarea lo dice en `BITACORA.md`.

## Intérprete de efectos (R5)

### Módulo

`src/rules/effects.lua`: el catálogo de efectos y el intérprete.

```lua
-- Cada efecto: { kind = "...", campos }. El intérprete los ejecuta en orden.
M.catalog = {
    damage = { fields = { "amount" }, optional = { "hits", "no_shield", "per_dead", "max_bonus", "volley_hits" } },
    shield = { fields = { "amount" } },
    burn   = { fields = { "turns", "amount" }, optional = { "max" } },
    ...
}
function M.run(moment, effects, ctx, events) ... end
function M.validate(where, effects) ... end  -- R5.7: nil o mensaje en español
```

Momentos (`moment`), fijos y llamados desde `duel.lua`: `resolve` (al resolver una recámara), `after_chamber` (al terminar una recámara, tras gastarla; solo el Cierre, D-162), `after_shot` (al terminar el disparo entero), `turn_start`, `reload` y `spin`.

### Balas (`src/data/bullets.lua`)

Cada bala conserva `name`, `letter` y `color`, y gana `rarity` (R4) y `effects`. Correspondencia con los resolutores de hoy (el comportamiento no cambia):

| Bala | `effects` propuesto | Hoy |
| --- | --- | --- |
| Plomo | `{ damage, amount = 2 }` | `resolvers.plomo` |
| Fogueo | `{ shield, amount = 3 }` | `resolvers.fogueo` |
| Rebote | `{ damage, 1 }, { next_bonus, 2 }` | `resolvers.rebote` |
| Doble | `{ damage, 1, hits = 2 }` | `resolvers.doble` |
| Fuego | `{ damage, 1 }, { burn, turns = 2, amount = 1, max = 4 }` | `resolvers.fuego` (D-152) |
| Dinamita | `{ fuse, turns = 2, amount = 5, max = 2 }` | `resolvers.dinamita` |
| Punta hueca | `{ damage, 1, no_shield = 4 }` | `resolvers.punta_hueca` |
| Plata | `{ damage, 1, per_dead = 1, max_bonus = 3 }` | `resolvers.plata` |
| Esquiva | `{ dodge }` | `resolvers.esquiva` |
| Whisky | `{ heal, 2 }` | `resolvers.whisky` |
| Lazo | `{ damage, 1 }, { lasso }` | `resolvers.lazo` |
| Postas | `{ damage, 1, volley_hits = 3 }` | `resolvers.postas` |
| Cierre | `{ damage, 1 }, { free_reload_if_last }` (momento `after_chamber`, D-162) | `shot_events` en `duel.lua` |
| Metralla | `{ damage, 1 }, { burn_if_volley_hits, turns = 2, amount = 1, at = "after_shot" }` | `weapon_bullet_effects` |
| Trébol | `{ damage, 2 }, { refund_spin, amount = 1, at = "after_shot" }` | `weapon_bullet_effects` |

`CONSUMES` (qué balas gastan el bonus de Rebote) deja de ser una lista a mano: lo gasta toda bala con un efecto `damage`. Hoy coinciden; la prueba de `consumes_bonus` lo confirma.

La quemadura guarda su daño en el combatiente (`burn_amount`). Hoy `start_turn` y el pago del suceso leen `BulletData.fuego.burn_damage`; es el mismo número (1), así que la huella no cambia.

### Personajes (`src/data/characters.lua`, R5.3)

| Personaje | `trait` propuesto | Hoy |
| --- | --- | --- |
| El Chico | `{ kind = "repeat_slot", slot = 1 }` | `double_first_slot` en `resolve_shot` |
| El Tahúr | `{ kind = "choose_spin", options = 2 }` | `choose_spin` en `offer_spin` |
| La Viuda | `{ kind = "free_forced_reload", at = 1 }` | `free_forced_reload` y `forced_reload_at` |
| El Predicador | `{ kind = "chain_bonus", amount = 1 }` | `chain_bonus` |
| Juana Desastre | `{ kind = "cross_rounds", pairs = { plomo = { shield = 1 }, fogueo = { damage = 1 } } }` | `cross_rounds` (lee `CharData.juana`) |

Cada `kind` es un manejador de `src/rules/traits.lua` (o una sección de `effects.lua`, según tamaño) con su número en el dato. Juana deja de nombrar Plomo y Fogueo en las reglas: los nombra su dato.

### Combos (`src/data/combos.lua`)

Ya están en datos (D-141, D-148). Cambia solo que su efecto (`fuse_turns`, `shield_break`, `pointer_skip`, `burn_turns`, `on_reload`) se ejecuta con el intérprete en lugar del `if` de `apply_combo` y del bucle de `fire`. El formato del archivo no cambia.

### Armas y rivales

Sin cambio de formato. Se documentan los campos (ya lo están en la cabecera de `weapons.lua`) y se añade la validación (R5.7). Los campos nuevos de esta Spec son `damage_mod` y `damage_mod_name` (R2.3) y `layout = "gatling"` (R3).

### Alcance (R5.2, opción A)

Catálogo cerrado. Añadir un efecto nuevo = una entrada en `catalog`, su función en `effects.lua`, su línea en la guía y su prueba. El momento en que actúa cada efecto lo fija el catálogo (por ejemplo `free_reload_if_last` siempre actúa en `after_chamber`, D-162), no el dato. Los datos solo eligen efectos y números.

### Prueba de separación (R5.8)

`tests/test_separacion.lua` lee como texto `src/rules/duel.lua`, `bullets.lua` y `combos.lua` y busca entre comillas cada id de `src/data/bullets.lua`, `weapons.lua` y `characters.lua`. Comentarios fuera.

## Escala y daño por arma (R2)

- **Escala:** una sola tarea cambia los números de `src/data/` (personajes, rivales, `townsfolk`, balas, `run.lua`, `incidents.lua`, armas) y las constantes de salud del bot (`Bot.event_threshold`, `PENALTY_TIMES` si depende de salud). No hay campo `scale` en tiempo de ejecución: los números quedan escritos ya multiplicados, que es lo que el usuario leerá y tocará.
- Topes y mínimos que no se multiplican: `max_fuses`, turnos de quemadura y mecha, `burn_max` (son turnos), mínimo de 1 de salud en pagos.
- **`damage_mod`:** en el efecto `damage`, `base = max(1, amount + weapon.damage_mod)` por impacto, antes del Rebote, la cadena y el Saloon. El combatiente guarda `damage_mod` de su arma en `make_fighter`, como hoy `max_fuses`. `parts.weapon` = modificador aplicado (0 se omite). Plata: el modificador va a la base, no al bonus de recámaras. Punta hueca: a la base que toque (con o sin escudo).
- `Text.shot_desc` y el registro añaden "-1 punta fina" (nombre del modificador en `weapons.lua`, `damage_mod_name`).

## Trilladora de 9 (R1)

- Datos: `capacity` 9, `layout = "gatling"`, `damage_mod` -1 (provisional), textos. El Molinero con tambor de 9 y Hilario Hierro con carga de 9.
- Reglas: ninguna nueva (R1.4, opción A). Con la cartuchera inicial, el turno caliente tras la segunda ráfaga es una recarga obligatoria (`must_reload`), que en caliente usa ese turno y no cuesta el siguiente.
- Prueba de R1.3: ráfaga de 3 con el rival quemado 2 turnos y una mecha de 2: al empezar el turno siguiente del rival su quemadura baja a 1, y la mecha baja a 1 al empezar el del tirador. `fighter.turns` sube 1 por ráfaga.
- Prueba de R1.4: con la cartuchera inicial, la secuencia de turnos de la Trilladora es ráfaga (`fire` ×3, `hot`), turno caliente (`wait`), ráfaga con un `click` (`hot`) y recarga obligatoria en el turno caliente (`reload` con `hot = true`), sin ningún turno de espera extra.

## Rarezas (R4)

`src/data/rarities.lua`:

```lua
return {
    order = { "comun", "poco_comun", "rara", "legendaria" }, -- R4.2, opción B
    comun = { name = "Común", weight = 55 },
    poco_comun = { name = "Poco común", weight = 28 },
    rara = { name = "Rara", weight = 14 },
    legendaria = { name = "Legendaria", weight = 3 },
    boss_weights = { comun = 30, poco_comun = 30, rara = 28, legendaria = 12 }, -- R4.6
}
```

`Events.draw(count, rng, extra, weights)`: el grupo se arma igual que hoy (`reward_pool` y luego `extra`). Para cada bala ofrecida, una tirada `rng:random(total)` sobre la suma de pesos de las balas que quedan en el grupo, y se quita la elegida. Mismo número de tiradas que hoy (`min(count, #pool)`), con lo que el orden del azar de la partida no se mueve; cambian las balas que salen. La recompensa de jefe y el botín de Most Wanted pasan `boss_weights`.

Peso de una bala = peso de su rareza. Una rareza sin balas en el grupo no suma nada. Un peso 0 quita la rareza de las ofertas.

Pantalla: `src/ui/reward_view.lua` y `src/ui/event_view.lua` dibujan el marco de la tarjeta con el color de la rareza (paleta de `src/ui/`) y su nombre bajo el de la bala. La IA del bot no cambia; sus valores por bala siguen.

## Dibujo de la Trilladora (R3)

- `make_geo` en `load_view.lua` y su equivalente en `duel_view.lua` eligen por `layout`: `"circle"` con 6 es el sprite de siempre; `"circle"` con otra capacidad, el disco; `"gatling"`, la corona nueva; `"row"`, la fila. Mejor una sola función de geometría compartida en `src/ui/` para los dos archivos, si no cambia nada más (la tarea lo decide y lo anota).
- Corona: 9 recámaras en un círculo de radio parecido al del disco, con el ángulo de cada grupo de tres juntos y 3 huecos más anchos entre grupos; un cubo central y 9 cañones finos hacia fuera.
- Marca de la ráfaga: las recámaras de `index_ahead(0..2)` llevan un arco común por fuera. En el lado rival, solo si se ven (`Duel:visible`).
- Turno caliente: el cubo pasa a rojo apagado y salen unas líneas de humo (tween corto, sin partículas externas), junto al sello "CALIENTE".
- Texto de la selección: el dibujo pequeño de la tarjeta del arma usa el mismo `layout`.

## Bot y simulación

- El bot no cambia sus heurísticas salvo el valor de cada bala con el `damage_mod` de su arma (para la carga).
- `--sim` añade: daño por impacto medio por arma (para ver la punta fina), ofertas y elecciones por rareza cada 100 ofertas, y para la Trilladora el reparto de sus turnos (ráfaga, espera, recarga en caliente, recarga obligatoria).

## Riesgos

| Riesgo | Cómo se detecta | Qué hacer |
| --- | --- | --- |
| La reorganización cambia un resultado sin querer | Huella (R7.1) | No se cierra la tarea hasta que la huella sea igual; dos intentos y parar (AGENTS.md, regla 8) |
| La escala cambia la curva por un mínimo de 1 de salud | `--sim` frente a la línea base (R2.2) | Anotar la diferencia; si pasa de 0,5 puntos, revisar qué número no se multiplicó |
| Trilladora de 9 con calentón vuelve a ser la mejor (3 ráfagas de 3 sin recargar) | Daño por turno y relación de armas | Ajustar `damage_mod` y `max_hp_mod` (R8.2) |
| Con -1 por impacto las balas de 1 de daño (×2: 2) pierden la mitad | Daño por impacto por bala en `--sim` | Mínimo 1 por impacto; si la Trilladora queda floja con Rebote o Doble, proponer un modificador en porcentaje |
| La Legendaria con solo la Dinamita la hace casi desaparecer | Elecciones de Dinamita en `--sim` | Ajustar pesos (R8.2) |
| El formato de datos no le resulta claro al usuario | Parada de la tarea 3 | Cambiar el formato antes de pasar el resto |
| Con 6 o 7 balas la Trilladora hace ráfagas con clics (R1.4, opción A) | Clics por ráfaga en `--sim` y prueba del usuario | Se acepta; si molesta jugando, se propone otra Spec |
| El usuario quiere un efecto que no está en el catálogo | Guía (R6.4) | Se programa una vez en `effects.lua` y queda para siempre en los datos |
