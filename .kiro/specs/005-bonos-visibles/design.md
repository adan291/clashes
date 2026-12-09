# Diseño del arreglo: 005 Bonos visibles

## Overview

Las descripciones de las balas en la carga, la recarga y el duelo salen de `Text.bullet_desc(id)` (`src/ui/text.lua`, líneas 13-31), que construye un texto fijo a partir de `src/data/bullets.lua` y solo recibe el id de la bala. No sabe en qué recámara está, qué bala tiene delante, quién dispara ni el estado del duelo. Por eso ningún modificador de contexto aparece: el +2 de Rebote, el bonus de Plata, el doble de El Chico, el valor que aplica de Punta hueca, la cadena de El Predicador ni el +1 del Saloon.

El arreglo añade una **previsión** pura en `src/rules/preview.lua` que la interfaz llama:

- `Preview.current(duel, side, slot)`: el disparo de ahora, exacto. Copia los dos combatientes y ejecuta sobre la copia el mismo código de resolución que usa el duelo.
- `Preview.plan(bullets, opts)`: para la carga y para "Luego"/"Después", qué modificadores recibe cada recámara según el orden del tambor y el daño nominal que haría con ellos.

Para no duplicar reglas, el duelo expone su resolución de un disparo como función (`Duel.resolve_shot`), las balas anotan en sus eventos el desglose del número (`parts`) y `Bullets.consumes_bonus(id)` dice qué balas gastan el bonus de Rebote. La interfaz solo formatea el resultado con funciones nuevas de `text.lua`. No cambia ningún número ni ninguna regla.

## Glossary

- **Bug_Condition (C)**: se muestra una bala en un contexto en el que su efecto real difiere de su descripción fija, porque recibe o da un modificador.
- **Property (P)**: el texto mostrado incluye el número real que harán las reglas y el origen de cada modificador.
- **Preservation**: reglas, eventos, `--sim` y los textos de las balas sin modificadores, idénticos a los de ahora.
- **Modificador de contexto**: bonus de Rebote (`next_bonus`), Plata (`per_empty` por recámara vacía o gastada, tope `max_bonus`), doble de El Chico (`double_first_slot`, recámara 1), Punta hueca (`damage_no_shield` o `damage` según el escudo del blanco), cadena de El Predicador (`chain_bonus`), Saloon (`fighter.bonus`).
- **Daño bruto**: daño de un impacto antes del escudo y de la Esquiva (`amount + absorbed + dodged` del evento `damage`). Es el número que se muestra; lo absorbido por el escudo se indica aparte.
- **`Text.bullet_desc(id)`**: `src/ui/text.lua`, descripción fija de una bala. Se sigue usando donde no hay tambor (recompensa, eventos, selección) y para las balas sin modificadores.
- **`item_text(v, with_desc)`**: `src/ui/duel_view.lua`, líneas 553-565. Texto de "Ahora", "Luego", "Después", "Intención" y de las opciones de El Tahúr.
- **`draw_info(self, F)`**: `src/ui/load_view.lua`, líneas 481-519. Panel de la bala señalada en la carga y la recarga.
- **`fire(self, events, side)`**: `src/rules/duel.lua`, líneas 160-200. Disparo completo: lazo, cadena, Saloon, resolución, doble de El Chico, gasto y fin.
- **Recámara receptora de Rebote**: la primera recámara después de la del Rebote, en el orden del tambor y dando la vuelta, con una bala viva que gasta el bonus (`consumes_bonus`). Puede ser el mismo Rebote si no hay otra.

## Bug Details

### Bug Condition

El fallo aparece siempre que la pantalla describe una bala que recibe o da un modificador de contexto. La causa es que `item_text` y `draw_info` llaman a `Text.bullet_desc(id)`, que no recibe contexto, y que no existe ninguna función de reglas que calcule el disparo previsto sin hacerlo.

**Formal Specification:**
```
FUNCTION isBugCondition(X)
  INPUT: X = { pantalla, lado, recamara, bala, estado }
         pantalla en {carga, recarga, ahora, luego, despues, intencion, opcion_tahur}
  OUTPUT: boolean

  IF X.bala = nil OR enlazado(X) OR intencion_oculta(X) THEN RETURN false
  RETURN (bonus_rebote_que_recibe(X) > 0 AND consumes_bonus(X.bala))
      OR (X.bala = "rebote")                                   // da su +2 a una receptora
      OR (X.bala = "plata")
      OR (X.bala = "punta_hueca" AND X.pantalla <> carga)
      OR (rasgo(X.lado) = "double_first_slot" AND X.recamara = 1)
      OR (rasgo(X.lado) = "chain_bonus" AND repite_bala_anterior(X))
      OR (saloon(X.lado) = X.bala)
END FUNCTION
```

### Examples

- El Chico dispara Rebote y después le toca Plomo. "Ahora" dice "Plomo: 2 de daño"; el disparo hace 4. Esperado: "Plomo: 4 de daño (2 +2 Rebote)".
- Carga de El Chico: Plomo, Fogueo, Plomo, Rebote, Plomo, Plomo. Al señalar la recámara 5 sale "2 de daño". Esperado: "4 de daño tras el Rebote de la recámara 4 (2 +2)" y "+2" junto a la recámara 5 en el dibujo. Al señalar la recámara 4: "1 de daño; da +2 a Plomo (recámara 5)".
- El Chico con Plomo en la recámara 1: "Ahora" dice "Plomo: 2 de daño"; el disparo hace 2 y 2. Esperado: "Plomo: 4 de daño (2 y 2, recámara 1 dos veces)".
- El Chico con Rebote en la recámara 1: el disparo hace 1 y 3 (la segunda resolución recibe el +2 del propio Rebote). Esperado: "Rebote: 4 de daño (1 y 1 +2 Rebote, recámara 1 dos veces)".
- Plata con 2 recámaras gastadas: "Ahora" dice "1 de daño +1 por recámara vacía"; el disparo hace 3. Esperado: "Plata: 3 de daño (1 +2 por 2 recámaras vacías o gastadas, tope +3)".
- Punta hueca con el rival con 3 de escudo: "Ahora" dice "4 de daño, 1 si hay escudo"; el disparo hace 1. Esperado: "Punta hueca: 1 de daño (rival con escudo; su escudo para 1)".
- El Predicador dispara Plomo tras Plomo: "Ahora" dice "2 de daño"; hace 3. Esperado: "Plomo: 3 de daño (2 +1 cadena)".
- Caso límite: Rebote es la única bala con daño del tambor. Esperado en la carga: "da +2 a sí mismo en la vuelta siguiente".
- Caso límite: con el rival a 1 de salud, El Chico con Plomo en la 1 solo resuelve una vez (D-011). La previsión exacta dice "2 de daño" y no "4".

## Expected Behavior

### Preservation Requirements

**Unchanged Behaviors:**
- Mismas semillas y decisiones, mismos eventos con los mismos valores en sus campos actuales, misma salud final y mismos resultados de `--sim` (3.1).
- Las balas sin modificadores mantienen exactamente el texto de `Text.bullet_desc` (3.2).
- Lazo, recarga, intención desconocida y Tormenta siguen mostrándose como ahora, sin daño previsto (3.3).
- Consultar la previsión no cambia el duelo, el generador ni `d.history` (3.4).
- Durante la animación se sigue mostrando el modelo animado; la previsión solo se muestra con la animación parada, cuando el jugador puede actuar (3.5).
- Recompensa, eventos del camino, selección y final siguen con `Text.bullet_desc` (3.6).
- El registro y la cabecera no cambian (3.7).
- Todo dentro de 640x360 sin pisarse (3.8).

**Scope:**
Todo lo que no cumple `isBugCondition` queda igual. Esto incluye:
- La resolución de las balas, el orden de los eventos y los números de `src/data/`.
- Los textos de balas sin modificadores en cualquier pantalla.
- Las pantallas que no muestran un tambor.

## Hypothesized Root Cause

1. **Descripción sin contexto**: `Text.bullet_desc(id)` solo recibe el id. `item_text` (duel_view.lua, 562) y `draw_info` (load_view.lua, 509) la usan para todo, así que el texto es el mismo en cualquier recámara y estado.

2. **No hay cálculo previo en reglas**: el daño real solo se sabe al ejecutar `fire` (duel.lua, 160-200), que muta el duelo. La cadena, el Saloon y el doble de El Chico se deciden dentro de esa función local, y Plata, Punta hueca y Rebote dentro de los resolutores de `src/rules/bullets.lua`. La UI no tiene forma de preguntar "qué haría este disparo" sin repetir esa lógica.

3. **Los eventos no llevan el desglose**: el evento `damage` lleva `amount`, `absorbed` y `dodged`, pero no cuánto viene de la base, de Rebote, de la cadena, del Saloon o de Plata. Aunque se simulara el disparo, no se podría explicar el número.

4. **Qué balas gastan el bonus de Rebote no está expuesto**: lo decide cada resolutor (las que llaman a `hit` o `take_bonus`). Para saber qué recámara recibe el +2 en la carga hace falta esa lista.

5. **La cabecera muestra el bonus aparte**: "Siguiente disparo +2" (duel_view.lua, 360-362) avisa del bonus pendiente, pero lejos de la bala y sin el total; no sustituye al texto de "Ahora" y no existe en la carga.

## Correctness Properties

Property 1: Bug Condition - El texto muestra el daño real y el origen de cada bonus

_For any_ bala mostrada en la carga, la recarga o el duelo donde isBugCondition es verdadero, el texto que la pantalla muestra SHALL incluir el número que harán las reglas (para el disparo de ahora, el daño bruto total que produce `fire` con ese estado; para la carga, el nominal de `Preview.plan`) y el nombre de cada modificador aplicado (Rebote y su recámara, x2, cadena, Saloon, recámaras vacías o gastadas, escudo del rival), y la previsión no SHALL cambiar el estado del duelo.

**Validates: Requirements 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 2.10, 2.11**

Property 2: Preservation - Reglas y textos sin modificadores iguales

_For any_ entrada donde isBugCondition es falso, y para cualquier duelo jugado con cualquier semilla, el código arreglado SHALL producir lo mismo que el original: los mismos eventos con los mismos valores en sus campos actuales, los mismos resultados de simulación y el mismo texto de `Text.bullet_desc` para las balas sin modificadores, el lazo, la recarga, la intención oculta y las pantallas sin tambor.

**Validates: Requirements 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8**

## Fix Implementation

### Changes Required

Si el análisis de la causa es correcto:

**Archivo**: `Revolver/src/rules/bullets.lua`

1. **Desglose en los eventos**: `hit` añade al evento `damage` un campo nuevo `parts = { base, rebote, extra }`. Plata lo amplía con `plata` (bonus por recámaras, ya con tope) y `dead` (recámaras contadas); Punta hueca con `shielded` (si el blanco tenía escudo). Doble pone `parts` en cada impacto (el bonus solo en el primero). Fogueo, Dinamita y Whisky ponen `parts = { base, extra }` en sus eventos `shield`, `fuse` y `heal`. Ningún campo existente cambia.
2. **`M.consumes_bonus(id)`**: verdadero para las balas cuyo resolutor gasta el bonus de Rebote (hoy Plomo, Rebote, Doble, Fuego, Punta hueca, Plata, Lazo). Una prueba lo contrasta con lo que hace cada resolutor.

**Archivo**: `Revolver/src/rules/duel.lua`

3. **`M.resolve_shot(shooter, target, bullet, slot, dead_slots)`**: la parte de `fire` que va del evento `fire` al gasto (cadena con su evento `trait`, `last_fired`, Saloon, resolución, doble de El Chico con su evento `trait`). Devuelve la lista de eventos con `source` y `bullet` puestos y muta solo `shooter` y `target`. `fire` la llama y añade cada evento al historial en el mismo orden que ahora. Refactor sin cambio de comportamiento.

**Archivo**: `Revolver/src/rules/preview.lua` (nuevo, puro)

4. **`Preview.current(duel, side, slot)`**: copia en profundidad los dos combatientes (incluido el tambor), pone el puntero de la copia en `slot` si se pasa (opciones de El Tahúr), y si la recámara tiene bala viva y el tirador no está enlazado, llama a `Duel.resolve_shot` sobre la copia. Devuelve un resumen: `{ bullet, slot, hits = { {raw, absorbed, dodged, parts} }, total, twice, chain, saloon, rebote, plata, dead, shielded, shield, heal, fuse }`, o `{ click = true }` / `{ lassoed = true }`. No toca `duel`, su generador ni su historial.
5. **`Preview.plan(bullets, opts)`**: `bullets` es la lista de recámaras (id o false); `opts = { trait, chain_bonus, bonus, spent, target_shield }`. Para cada recámara con bala devuelve `{ bullet, rebote_from, rebote, chain, saloon, twice, dead, gives_to }`, donde `gives_to` es la receptora de un Rebote (con `consumes_bonus`, saltando vacías y gastadas, dando la vuelta). Calcula además el nominal llamando a `Duel.resolve_shot` con un tirador hipotético (`next_bonus` = el Rebote que recibe, `last_fired` = la bala anterior si es igual) y un blanco con `target_shield` (0 por defecto) y salud de sobra, y lo resume como `current`.

**Archivo**: `Revolver/src/ui/text.lua`

6. **`Text.shot_desc(summary, opts)`**: "Plomo: 4 de daño (2 +2 Rebote)", "(2 y 2, recámara 1 dos veces)", "(1 +2 por 2 recámaras vacías o gastadas, tope +3)", "(rival sin escudo)" o "(rival con escudo; su escudo para 1)", "(2 +1 cadena)", "(2 +1 Saloon)". Sin modificadores devuelve exactamente "Nombre: " .. `bullet_desc(id)`. Con `opts.both_values` (Punta hueca del rival) da los dos valores y marca el que aplica.
7. **`Text.plan_desc(entry)`** para el panel de la carga y **`Text.plan_tag(entry)`** para la marca corta ("+2", "+1", "x2") de "Luego", "Después" y el dibujo del tambor. Los números vienen del resumen; `text.lua` no recalcula.

**Archivo**: `Revolver/src/ui/duel_view.lua`

8. "Ahora", las opciones de El Tahúr e "Intención" usan `Preview.current` y `Text.shot_desc` cuando la animación está parada; "Luego" y "Después" añaden `Text.plan_tag` del plan del tambor vivo. Lazo, recarga, desconocida, Tormenta y gastada siguen por el camino actual.

**Archivo**: `Revolver/src/ui/load_view.lua`

9. `draw_info` usa `Preview.plan` de la carga en edición y `Text.plan_desc` para la bala de una recámara (señalada o ya cargada); en la recarga pasa `spent` vacío y avisa del bonus de Rebote pendiente del jugador. `draw_drum` dibuja `Text.plan_tag` junto a cada recámara que recibe un bonus fijo (Rebote, cadena, Saloon), como la marca "x2" actual.

**Archivo**: `Revolver/docs/DECISIONES.md`

10. D-056: formato de los textos de previsión, qué se considera daño mostrado (bruto, escudo aparte) y que "Luego"/"Después" y la carga muestran el nominal por orden, no un pronóstico del duelo.

## Testing Strategy

### Validation Approach

No hay librería de pruebas por propiedades: las propiedades se prueban con bucles sobre semillas (`love.math.newRandomGenerator`) y personajes, con el ejecutor actual (`tests/run.lua`, funciones `test_*`). Primero se sacan contraejemplos en el código sin arreglar; después se comprueba que el arreglo los resuelve y que lo demás no cambia.

Para que `check.ps1` siga en verde entre tareas, la prueba de exploración se escribe con funciones `pending_*` (el ejecutor solo corre `test_*`). Para ejecutarla se renombran a `test_*`, se corre `--test`, se anotan los fallos y se devuelven a `pending_*`. La tarea del arreglo las deja como `test_*` para siempre.

### Exploratory Bug Condition Checking

**Goal**: sacar contraejemplos antes del arreglo y confirmar o refutar la causa.

**Test Plan**: en `tests/test_bonos_visibles.lua`, construir estados con `Run.new(char, seed)`, `close_and_spin()` y acciones fijas o elegidas con un generador con semilla. Para el disparo de ahora, el texto que muestra la pantalla se compara con el daño que hace el mismo estado reconstruido con la misma semilla y las mismas acciones (determinismo) y disparado con `player_fire()`. Para leer el texto sin ventana se usa el texto de `item_text` para la primera recámara visible; si no es accesible, la prueba lo construye como lo hace hoy la pantalla (`Text.bullet_name(id) .. ": " .. Text.bullet_desc(id)`) y lo anota.

**Test Cases**:
1. **Rebote pendiente**: El Chico dispara Rebote y le toca Plomo. Espera "4" y "Rebote" en "Ahora" (fallará).
2. **Doble de El Chico**: Plomo en la recámara 1 actual. Espera "4" y "dos veces" (fallará).
3. **Plata con recámaras gastadas**: espera el total y el número de recámaras (fallará).
4. **Punta hueca contra escudo**: rival tras Fogueo. Espera "1 de daño" al principio (fallará).
5. **Cadena de El Predicador** y **Saloon** (`bonus` en la definición): esperan "+1" (fallarán).
6. **Carga**: recámara tras Rebote, sin "+2" en el texto del panel (fallará).
7. **Caso límite**: rival a 1 de salud con Plomo en la 1 de El Chico; espera "2", no "4" (fallará solo si la previsión no es exacta).

**Expected Counterexamples**:
- "Plomo: 2 de daño" con un disparo real de 4 (Rebote pendiente o x2 de El Chico).
- "Punta hueca: 4 de daño, 1 si hay escudo" con un disparo real de 1.
- Posibles causas: descripción sin contexto, falta de cálculo previo en reglas, eventos sin desglose.

### Fix Checking

**Goal**: para todas las entradas con la condición del fallo, el texto mostrado tiene el número real y los modificadores.

**Pseudocode:**
```
FOR ALL X WHERE isBugCondition(X) DO
  s := Preview.current(X.duel, X.lado, X.recamara)   // o Preview.plan en la carga
  texto := texto_mostrado'(X)
  real := daño_bruto(fire(copia_determinista(X)))
  ASSERT s.total = real
  ASSERT contiene(texto, tostring(real))
  ASSERT para cada modificador m de s: contiene(texto, etiqueta(m))
  ASSERT estado(X.duel) sin cambios
END FOR
```

### Preservation Checking

**Goal**: para las entradas sin la condición, el resultado es el mismo que antes.

**Pseudocode:**
```
FOR ALL X WHERE NOT isBugCondition(X) DO
  ASSERT texto_mostrado(X) = texto_mostrado'(X)
END FOR
FOR ALL semilla, personaje DO
  ASSERT resumen_eventos(duelo_original) = resumen_eventos(duelo_arreglado)   // campos actuales, sin parts
END FOR
```

**Testing Approach**: se observa primero el código sin arreglar y se guarda en la prueba una huella de los eventos (tipo, quién, blanco, amount, absorbed, dodged, slot, bullet, sin `parts`) de 40 duelos completos jugados por el bot (4 personajes x 10 semillas) y de los resultados de `Sim` con una semilla fija. La prueba compara contra esa huella.

**Test Plan**: observar en el código sin arreglar y escribir pruebas que fijen lo observado.

**Test Cases**:
1. **Huella de eventos**: la huella de 40 duelos coincide con la guardada.
2. **Simulación**: el resumen de `Sim` con semilla fija coincide con el guardado.
3. **Textos sin modificadores**: para Plomo, Fuego, Doble y Lazo sin bonus, Fogueo, Dinamita, Whisky y Esquiva sin cadena ni Saloon, el texto es "Nombre: " .. `bullet_desc(id)`.
4. **Lazo, recarga, desconocida y Tormenta**: los textos de la intención del rival no cambian.
5. **Previsión sin efectos**: tras `Preview.current` en muchos estados, `d.history`, salud, escudos, puntero y la siguiente tirada del generador son iguales.

### Unit Tests

- `Bullets.consumes_bonus` contra el comportamiento real de cada resolutor (con `next_bonus = 5`, ¿se gasta?).
- `parts` de cada bala: base + rebote + extra (+ plata) = daño bruto de cada impacto.
- `Preview.plan` con las cargas iniciales de los 4 personajes: receptora de Rebote, x2 de El Chico, cadena de El Predicador, Rebote único que se da a sí mismo, receptora que salta Fogueo y recámaras vacías.
- `Text.shot_desc` y `Text.plan_desc` con resúmenes fijos.

### Property-Based Tests

- Para 200 estados al azar (personaje, semilla, acciones), `Preview.current(d, "player").total` es igual al daño bruto del disparo real hecho sobre el mismo estado reconstruido.
- Lo mismo para el rival (`Preview.current(d, "rival")` frente a su disparo en `rival_turn`, cuando el jugador recarga y no cambia su escudo).
- Para cargas al azar, `Preview.plan` da el nominal igual al de `Duel.resolve_shot` con el tirador hipotético, y la receptora de Rebote es la misma que recibe el bonus al disparar la vuelta en orden.
- La huella de eventos y de `Sim` no cambia.

### Integration Tests

- Pantalla del duelo sin ventana (`test_duel_view.lua`): con Rebote pendiente, el texto de "Ahora" contiene el total y "Rebote"; con la animación en curso no se muestra la previsión.
- Pantalla de carga sin ventana (`test_load_view.lua`): señalar la recámara tras Rebote da el texto con "+2" y la recámara del Rebote.
- Capturas con `--frames` y `--shot` de la carga y del duelo, leídas antes de dar la tarea por buena, y prueba final del usuario jugando.
