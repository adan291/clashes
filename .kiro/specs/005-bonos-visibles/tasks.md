# Implementation Plan

## Overview

Estado: pendiente de aprobación del usuario. Fallo de presentación: no cambia números ni reglas. Cada tarea termina con `Revolver/tools/check.ps1` en verde, `Revolver/docs/ESTADO.md` actualizado y commit propuesto (no ejecutado). Una tarea por sesión. Las tareas que tocan pantalla piden captura con `--frames` y `--shot` y leer el PNG antes de darlas por buenas.

## Notes

Cómo lanzar una tarea en una sesión nueva:

```
Ejecuta la tarea N de .kiro/specs/005-bonos-visibles/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, su parte de design.md y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

Nota sobre la prueba de exploración: el ejecutor (`tests/run.lua`) solo corre funciones `test_*`. Las de exploración se guardan como `pending_*` para que `check.ps1` siga en verde; para ejecutarlas se renombran a `test_*`, se corre `--test`, se anotan los fallos y se devuelven a `pending_*`. La tarea 3.8 las deja como `test_*`.

## Tasks

- [x] 1. Write bug condition exploration test
  - **Property 1: Bug Condition** - El texto muestra el daño real y el origen de cada bonus
  - **CRITICAL**: This test MUST FAIL on unfixed code - failure confirms the bug exists
  - **DO NOT attempt to fix the test or the code when it fails**
  - **NOTE**: This test encodes the expected behavior - it will validate the fix when it passes after implementation
  - **GOAL**: Surface counterexamples that demonstrate the bug exists
  - **Scoped PBT Approach**: el fallo es determinista; la propiedad se limita a casos concretos y a un bucle corto de semillas
  - Acceso sin ventana a los textos, sin cambiar lo que se ve: `DuelView.panel_texts(view)` devuelve las cadenas que hoy dibuja el panel (`now`, `later`, `after`, `intent`, `rival_after`, `options`) y `LoadView:info_texts()` las del panel de la bala (`name`, `desc`, `hint`). Los `draw` pasan a usar estas funciones. Es el único cambio de código de esta tarea
  - `tests/test_bonos_visibles.lua` con funciones `pending_*`. Estados con `Run.new(char, seed)`, carga preparada con `run:loadout()` y `close_and_spin()`; el puntero se coloca en la prueba si hace falta. El daño real sale de reconstruir el mismo estado con la misma semilla y acciones y llamar a `player_fire()` (daño bruto = `amount + absorbed + (dodged or 0)`)
  - Casos (isBugCondition del diseño): Rebote pendiente y Plomo actual (espera "4" y "Rebote"); Plomo en la recámara 1 de El Chico (espera "4" y "dos veces"); Plata con recámaras gastadas (espera el total y el número de recámaras); Punta hueca con el rival con escudo (espera "1 de daño"); cadena de El Predicador y Saloon (esperan "+1"); en la carga, la recámara tras un Rebote (espera "+2" y la recámara del Rebote) y el propio Rebote (espera la bala que lo recibe); caso límite con el rival a 1 de salud y Plomo en la 1 de El Chico (espera "2")
  - Run test on UNFIXED code (renombrando a `test_*` solo para esta ejecución)
  - **EXPECTED OUTCOME**: Test FAILS (this is correct - it proves the bug exists)
  - Anotar en `ESTADO.md` los contraejemplos (por ejemplo "Ahora: Plomo: 2 de daño; disparo real 4") y dejar las funciones como `pending_*`
  - `check.ps1` en verde (los `pending_*` no corren)
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 1.10, 2.11_

- [x] 2. Write preservation property tests (BEFORE implementing fix)
  - **Property 2: Preservation** - Reglas y textos sin modificadores iguales
  - **IMPORTANT**: Follow observation-first methodology
  - Observar en el código sin arreglar y guardar en `tests/test_preservacion_bonos.lua` una huella de texto de los eventos (tipo, who, target, source, amount, absorbed, dodged, slot, bullet; sin `parts`) de 40 duelos completos jugados por el bot (4 personajes x 10 semillas) y el resumen de `Sim` con una semilla fija
  - Prueba de huella: los duelos y la simulación dan la huella guardada
  - Prueba de textos: para Plomo, Fuego, Doble y Lazo sin bonus, Fogueo, Dinamita, Whisky y Esquiva sin cadena ni Saloon, `panel_texts` da "Nombre: " .. `Text.bullet_desc(id)`; lazo, recarga, desconocida, Tormenta y gastada dan los textos de hoy
  - Run tests on UNFIXED code
  - **EXPECTED OUTCOME**: Tests PASS (this confirms baseline behavior to preserve)
  - `check.ps1` en verde. `ESTADO.md` con la semilla y el número de duelos de la huella
  - _Requirements: 3.1, 3.2, 3.3, 3.6, 3.7_

- [x] 3. Arreglo: bonos visibles en la carga y en el duelo

  - [x] 3.1 Desglose en los eventos y `Bullets.consumes_bonus`
    - `src/rules/bullets.lua`: campo nuevo `parts` en los eventos `damage` (`base`, `rebote`, `extra`; Plata añade `plata` y `dead`; Punta hueca, `shielded`; Doble, en cada impacto) y en `shield`, `fuse` y `heal` (`base`, `extra`). Ningún campo existente cambia
    - `M.consumes_bonus(id)` y prueba que lo contrasta con cada resolutor (con `next_bonus = 5`, si se gasta)
    - Prueba: para cada bala, `base + rebote + extra (+ plata)` = daño bruto del impacto
    - `check.ps1` en verde; las pruebas de la tarea 2 siguen pasando. Sin pantalla
    - _Bug_Condition: isBugCondition(X) del diseño (eventos sin desglose, causa 3 y 4)_
    - _Expected_Behavior: base del resumen de la Property 1_
    - _Preservation: campos actuales de los eventos sin cambios (3.1)_
    - _Requirements: 2.11, 3.1_

  - [x] 3.2 `Duel.resolve_shot` (refactor sin cambio de comportamiento)
    - `src/rules/duel.lua`: sacar de `fire` la resolución de un disparo (cadena y su `trait`, `last_fired`, Saloon, resolución, doble de El Chico y su `trait`) a `M.resolve_shot(shooter, target, bullet, slot, dead_slots)`, que devuelve los eventos y muta solo `shooter` y `target`. `fire` la llama y añade los eventos al historial en el mismo orden
    - `check.ps1` en verde; la huella de la tarea 2 sigue igual. Sin pantalla
    - _Bug_Condition: no hay cálculo previo en reglas (causa 2)_
    - _Expected_Behavior: base de Preview.current_
    - _Preservation: mismos eventos y orden (3.1)_
    - _Requirements: 2.11, 3.1_

  - [x] 3.3 `Preview.current`
    - `src/rules/preview.lua` (nuevo, puro): copia en profundidad de los dos combatientes, puntero opcional (`slot`) para las opciones de El Tahúr, llamada a `Duel.resolve_shot` y resumen `{ bullet, slot, hits, total, twice, chain, saloon, rebote, plata, dead, shielded, shield, heal, fuse }`, o `{ click = true }` / `{ lassoed = true }`
    - Pruebas: 200 estados al azar con `total` igual al daño bruto del disparo real; lo mismo para el rival cuando el jugador recarga (sin La Viuda); casos de Rebote en la 1 de El Chico (1 y 3) y rival a 1 de salud (una sola resolución); tras la previsión, `d.history`, salud, escudos, puntero y la siguiente tirada del generador no cambian
    - `check.ps1` en verde. Sin pantalla
    - _Bug_Condition: isBugCondition(X) para pantalla en {ahora, intencion, opcion_tahur}_
    - _Expected_Behavior: s.total = daño bruto real (Property 1)_
    - _Preservation: la previsión no cambia el duelo (3.4)_
    - _Requirements: 2.1, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 2.10, 2.11, 3.4_

  - [x] 3.4 `Preview.plan`
    - `Preview.plan(bullets, opts)` con `opts = { trait, chain_bonus, bonus, spent, target_shield }`: por recámara, `rebote_from`, `rebote`, `chain`, `saloon`, `twice`, `dead`, `gives_to` y el nominal con `Duel.resolve_shot` sobre un tirador hipotético
    - Pruebas: cargas iniciales de los 4 personajes; receptora de Rebote que salta Fogueo y vacías; Rebote único que se da a sí mismo; sin receptora (solo balas sin daño); cadena de El Predicador; Saloon; para cargas al azar, la receptora es la que recibe el bonus al disparar la vuelta en orden
    - `check.ps1` en verde. Sin pantalla
    - _Bug_Condition: isBugCondition(X) para pantalla en {carga, recarga, luego, despues}_
    - _Expected_Behavior: nominal y modificadores por orden (Property 1)_
    - _Preservation: sin cambios en reglas (3.1)_
    - _Requirements: 2.2, 2.3, 2.4, 2.5, 2.7, 2.8_

  - [x] 3.5 Textos de la previsión
    - `src/ui/text.lua`: `Text.shot_desc(summary, opts)`, `Text.plan_desc(entry)` y `Text.plan_tag(entry)` con los formatos del diseño. Sin modificadores, `shot_desc` da exactamente "Nombre: " .. `bullet_desc(id)`. Con `opts.both_values`, Punta hueca da los dos valores y marca el que aplica
    - Pruebas en `tests/test_text.lua` con resúmenes fijos, incluido que los números salen del resumen
    - D-056 en `DECISIONES.md`: formato, daño bruto con escudo aparte y que la carga, "Luego" y "Después" muestran el nominal por orden
    - `check.ps1` en verde. Sin pantalla todavía
    - _Bug_Condition: descripción sin contexto (causa 1)_
    - _Expected_Behavior: texto con número real y etiquetas (Property 1)_
    - _Preservation: textos sin modificadores iguales (3.2)_
    - _Requirements: 2.1, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 3.2_

  - [x] 3.6 Pantalla del duelo
    - `src/ui/duel_view.lua`: con la animación parada, "Ahora", las opciones de El Tahúr e "Intención" usan `Preview.current` y `Text.shot_desc` (rival con `both_values` para Punta hueca); "Luego" y "Después" añaden `Text.plan_tag`. Lazo, recarga, desconocida, Tormenta y gastada siguen igual. Durante la animación, como ahora
    - Pruebas en `tests/test_duel_view.lua`: Rebote pendiente da el total y "Rebote" en `panel_texts`; con la animación en curso no hay previsión
    - Capturas: `--char chico` con una semilla y `--keys` que dejen un Rebote disparado y Plomo en "Ahora"; otra con Plomo en la recámara 1 actual. Leer los PNG: textos dentro de 640x360, sin pisar el registro ni el contador
    - `check.ps1` en verde
    - _Bug_Condition: isBugCondition(X) para pantalla en {ahora, luego, despues, intencion, opcion_tahur}_
    - _Expected_Behavior: Property 1_
    - _Preservation: 3.3, 3.5, 3.7, 3.8_
    - _Requirements: 2.1, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 2.10, 3.3, 3.5, 3.7, 3.8_

  - [x] 3.7 Pantalla de carga y recarga
    - `src/ui/load_view.lua`: `info_texts` usa `Preview.plan` de la carga en edición y `Text.plan_desc` para una bala que está en una recámara (señalada, elegida con teclado o ya cargada); en la recarga avisa del bonus de Rebote pendiente. `draw_drum` dibuja `Text.plan_tag` junto a las recámaras que reciben un bonus fijo (Rebote, cadena, Saloon), como la marca "x2"
    - Pruebas en `tests/test_load_view.lua`: la recámara tras Rebote da "+2" y la recámara del Rebote; el Rebote nombra a su receptora; cambiar el orden mueve la marca
    - Capturas: `--char chico` en la carga (marca "+2" en la recámara 5 de la carga inicial) y con `--keys` eligiendo el Rebote para ver el panel. Leer los PNG: la marca no tapa las recámaras y el panel cabe en su recuadro
    - `check.ps1` en verde
    - _Bug_Condition: isBugCondition(X) para pantalla en {carga, recarga}_
    - _Expected_Behavior: Property 1_
    - _Preservation: 3.8_
    - _Requirements: 2.2, 2.3, 2.4, 2.5, 2.7, 2.8, 3.8_

  - [x] 3.8 Verify bug condition exploration test now passes
    - **Property 1: Expected Behavior** - El texto muestra el daño real y el origen de cada bonus
    - **IMPORTANT**: Re-run the SAME test from task 1 - do NOT write a new test
    - Renombrar las funciones `pending_*` de `tests/test_bonos_visibles.lua` a `test_*` y dejarlas así
    - Run bug condition exploration test from step 1
    - **EXPECTED OUTCOME**: Test PASSES (confirms bug is fixed)
    - `check.ps1` en verde
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 2.10, 2.11_

  - [x] 3.9 Verify preservation tests still pass
    - **Property 2: Preservation** - Reglas y textos sin modificadores iguales
    - **IMPORTANT**: Re-run the SAME tests from task 2 - do NOT write new tests
    - Run preservation property tests from step 2
    - **EXPECTED OUTCOME**: Tests PASS (confirms no regressions)
    - Confirmar que `--sim 2000` da los mismos números que antes del arreglo (anotados en `ESTADO.md`)
    - `check.ps1` en verde
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8_

- [x] 4. Checkpoint - Ensure all tests pass
  - `check.ps1` en verde, sin funciones `pending_*` en `tests/`, `ESTADO.md` al día y D-056 en `DECISIONES.md`. Preguntar al usuario si surge alguna duda

- [ ] 5. Prueba del usuario
  - El usuario juega dos o tres partidas con El Chico y El Predicador (carga, duelo y al menos una recarga)
  - Preguntas: ¿se ve antes de disparar cuánto hará la bala y por qué? ¿Se nota a qué bala va el +2 de Rebote en la carga? ¿Algún texto se corta, tapa algo o se lee mal? ¿El texto de "Ahora" es demasiado largo?
  - Anotar respuestas en `ESTADO.md`. Lo que no convenza se corrige en una tarea nueva, sin cambiar reglas
  - _Requirements: 2.1, 2.2, 2.3, 2.5, 2.7, 3.8_
