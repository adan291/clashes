# Diseño: 018 Recortada, bot y herramientas

Diseño técnico de los requisitos de `requirements.md`. Los números concretos quedan fijados aquí; al construir van a `src/data/`. Todo lo que cambia el resultado de una partida sube `rules_version` y regenera la huella (`COMO-CAMBIAR.md`).

## Línea base (medida con `--sim 300`, `rules_version` 39)

Lo que hay que mejorar o no empeorar, tomado antes de tocar nada:

- **Recortada, racha mediana por personaje:** El Chico 7, El Tahúr 7, La Viuda 8, Juana Desastre 4, El Predicador 5. La peor de todo el juego es Juana con Recortada (4).
- **Relación de armas:** 2,25 (máx. 2), por El Tahúr con Trilladora (mediana 9) frente a Juana con Recortada (4). El tope lo pone la Trilladora, no la Recortada.
- **Recargas por duelo, Recortada:** El Chico 2,57; El Tahúr 3,48; La Viuda 4,12; Juana 3,44; El Predicador 3,08. Las demás armas rondan 1. La recarga no da nada hoy.
- **Combos de la Recortada (por 100 duelos del jugador):** Mecha corta (variante) 52,5; Nudo 0; Salto de plata quitado; Traca 0. El bot ya monta mucho la variante de Mecha corta; no hay premio por recargar.
- **Dinamita con Trilladora:** 2,14 veces el Plomo por aparición (objetivo 2), porque la punta fina resta 1 al Plomo y no a la mecha, y porque el bot juega mal la Trilladora.
- **"Al azar" (bot en los dos lados):** total 64,3 %; Recortada 85,7 % (el que dispara primero gana), revólver 55,0 %, Carabina 60,7 %, Trilladora 56,0 %. Objetivo: total 50-60 %, cada arma 45-65 %.
- **Bot:** `Bot no fiable con Trilladora` (el bot aleatorio la juega mejor). Esquiva y Whisky hacen 0 de daño y se eligen poco (16,6 % y 14,6 %); el Lazo, 26,6 %.
- **`check.ps1`:** una sola comprobación, con la simulación de 2000 partidas; ~5 min.
- **`ESTADO.md`:** ~44 KB, historial tarea a tarea.

La medida de partida completa (`--sim 2000`) y el antes/después de cada tarea van a `BITACORA.md`.

## Parte 1: la Recortada

### R1 Primer turno: `first_turn_free`

**Qué.** `src/data/weapons.lua`, `shotgun`: añadir `first_turn_free = true`. Nada más; el límite `first_turn_limit` de `src/data/run.lua` y su lectura (`Duel.first_turn_applies`) no se tocan.

**Por qué, y por qué no rompe el PvP.** El límite (D-167) se puso porque la descarga doble del primer turno no tenía respuesta. La tiene: tras descargar los dos caños quedan gastados y el turno siguiente es recarga obligatoria, en el que el rival juega. Es el mismo razonamiento que llevó a dar `first_turn_free` a la Trilladora (D-208, su freno es el calentón): aquí el freno es la recarga obligatoria. El ritmo queda boom(2) → recarga → boom(2) → recarga, con el rival jugando entre medias, igual que fuera del primer turno.

El motivo histórico de D-167 (El Predicador con Recortada al 19,7 % del tope PvP) involucra a un personaje **bloqueado y fuera de alcance**. Para personajes jugables el freno es la recarga. Se mide igual (R3.4).

**Alternativas descartadas.**
- *Mantener el límite solo cuando el rival lleva la Recortada:* la misma arma se comportaría distinto según quién la lleve. Ilegible. Rechazada.
- *Quitar el límite pero que el jugador con Recortada dispare segundo en PvE/PvP:* rompe la invariante "siempre empieza el jugador" de todo el juego y confunde, sin necesidad, porque la recarga obligatoria ya da la respuesta. Rechazada para PvE/PvP; sí se aplica solo al modo "Al azar", donde hace falta (R4).

### R2 Combos: Dos tiempos

**Qué se conserva.** `src/data/combos.lua`, Mecha corta, `weapons.shotgun = { volley_only = true }`: sin cambio. Es el combo de dos caños (Dinamita + Fuego en la misma descarga doble → mecha de 1 turno).

**Combo propio nuevo.** En `combos.lua`:

```lua
own = { carbine = "cuenta_atras", shotgun = "dos_tiempos" },
dos_tiempos = { bullet = "fogueo", position = "last_loaded", effect = "shield_on_reload", amount = 4 },
```

- `position = "last_loaded"`: el Fogueo tiene que estar en el último caño cargado (el de mayor número con bala en la carga cerrada, gastado o no). En la Recortada de 2 caños, el caño 2.
- Al recargar la Recortada, si había un Fogueo en el último caño cargado, el tirador gana `amount` de escudo, una sola vez por recarga.

**Efecto de combo nuevo.** `src/rules/effects.lua`, `combo_catalog`: `shield_on_reload { amount }`, que se evalúa al recargar (como `on_reload`): da `amount` de escudo al tirador que recarga. Entrada en el catálogo, su función y su prueba en `tests/test_effects.lua`. Se documenta en `COMO-CAMBIAR.md` (lista de efectos de combos).

**Por qué.** La Recortada recarga 2,6 a 4,1 veces por duelo sin premio y lleva 4 de salud de menos (la más frágil). Un premio defensivo al recargar encaja con su fantasía (abrir, recargar a cubierto) y apuntala su debilidad sin sumar daño (respeta la regla de combos de la Spec 012). El ciclo descargar → recargar que el usuario quiere premiar pasa a tener un pago visible (un escudo aparece al recargar). La variante de Mecha corta ya cubre "dos balas en dos caños"; Dos tiempos cubre "premio por recargar tras descargar".

**Interacción con el giro del tambor.** La Recortada no gira (caños independientes, sin puntero). Dos tiempos no depende del giro: depende de la carga (qué caño es el último) y de la recarga. Legible y determinista.

**Palanca de reserva (R2.6).** Si Dos tiempos domina o rompe el tope PvP, dos salidas sin efecto nuevo: bajar `amount` a 2, o cambiar el combo propio por `on_reload` con la Dinamita en el último caño (como Cuenta atrás), que es daño pero no suma daño plano (es la propia mecha). Se decide con la medida.

### R3 Números

| Campo | Valor | Nota |
| --- | --- | --- |
| `shotgun.max_hp_mod` | **-4** (hoy) | Palanca de reserva **-6** si la relación de armas pasa de 2,0 o el tope PvP del 10 % por la Recortada. |
| `shotgun.damage_mod` | **0** | Sin cambio. |
| `dos_tiempos.amount` | **4** | Escudo por recarga; como mucho una vez por recarga. |

No se tocan Postas ni los números de Mecha corta.

**Acceptance (R3.4), con `--sim 2000` tras R1+R2+R3:**
- Relación de armas ≤ 2,0.
- Ningún personaje jugable supera el 10 % del tope PvP por la Recortada.
- Duelo 1 de la Recortada ≤ 99 % para todos.
- El Predicador con Recortada se anota (informativo, bloqueado). Si con -6 no baja del 10 %, se eleva al usuario (no se repone el límite del primer turno sin su visto bueno: contradiría R1).

**Lectura de riesgo.** Dar `first_turn_free` y Dos tiempos sube la potencia de la Recortada. Pero el emparejamiento que hoy hunde la relación de armas es Juana con Recortada (mediana 4, el más débil del juego); subirlo acerca el suelo al pelotón y puede **mejorar** la relación (que hoy la fija la Trilladora por arriba, no la Recortada por abajo). La Viuda con Recortada (mediana 8) es quien más puede subir; se vigila contra el tope de la Trilladora (9) y contra el tope PvP.

## Parte 1 bis: R4, modo "Al azar" (resuelve D-207)

**Qué.** `src/data/azar.lua`: palanca por arma `first_shooter`. `shotgun = "rival"`; el resto, jugador (por defecto). El duelo del modo "Al azar" lee `first_shooter` del arma sorteada para decidir quién empieza. No toca `Duel.FIRST` en los otros modos.

**Por qué.** En "Al azar" los dos lados llevan la misma arma; con la Recortada gana quien dispara primero (hoy el jugador, 85,7 %). Que empiece el rival con la Recortada reparte la ventaja. R1 refuerza esa ventaja (descarga doble desde el turno 1), así que el ajuste es más necesario que antes.

**Acceptance (R4.2), con `--sim 2000`:** Recortada 45-65 %, total 50-60 %. Se mide el efecto conjunto de R1 y R4. Si `first_shooter = "rival"` deja la Recortada por debajo del 45 %, se ajusta la base de Plomo del modo (`src/data/azar.lua`) o se devuelve al jugador el primer disparo, lo que cuadre. Palanca legible y aislada al modo.

## Parte 2: bot fiable (R5)

No es balance del juego; es la heurística de `src/rules/bot.lua` (pura, también la juegan las fotos y la intención del rival). `M.VALUE` da hoy valores fijos: `esquiva = 2`, `whisky = 2`, `lazo = 2.5`, y el turno caliente lo decide `Duel.hot_choice`.

**Esquiva.** Hoy `value_now`/`duel_value` la tratan con valor fijo. Debe valer según el mayor disparo que el bot podría recibir pronto (ya se simula el disparo del rival para la intención). Mantener al menos una Esquiva en la carga cuando el rival pega fuerte. Sin cambiar reglas: solo la decisión de carga y de recompensa.

**Whisky.** Vale según la salud perdida; dispararlo para curar por debajo de una fracción de la salud máxima (alinear con los umbrales de salud del bot, que viven en `src/data/run.lua` por la escala). Hoy el Whisky hace 0 y apenas se elige: la mejora debe subir su % elegido y su uso efectivo.

**Lazo.** Ya existe el Respiro en `duel_value`. Reforzar que el bot valore el Lazo por negar el próximo disparo fuerte del rival (no por su daño, que es 1).

**Trilladora / calentón.** El bot la juega peor que el aleatorio: revisar `Duel.hot_choice` y el ritmo disparar/recargar para que no desperdicie ráfagas ni recargue cuando no toca. Objetivo: mediana del bot ≥ mediana del bot aleatorio con la Trilladora para cada personaje, y que desaparezca el aviso `Bot no fiable con Trilladora`.

**Cómo se mide.** `--sim 2000` antes y después; la tabla "Comparación con el bot aleatorio", la curva de la Trilladora y la Dinamita×Plomo. Se espera que la Dinamita con Trilladora baje de 2,14 hacia 2,0 sin tocar la bala. Antes/después a `BITACORA.md`. Si cambia el juego de las fotos o la decisión del turno caliente del rival (resultado con semilla), sube `rules_version` y regenera la huella (R8).

## Parte 3: herramientas (R6, R7)

### R6 `check.ps1 -Rapido`

`tools/check.ps1`: añadir `param([switch]$Rapido)` al principio. La rápida corre los pasos de hoy salvo el bloque "Simulacion (2000 partidas)": pruebas (que ya incluyen la huella), captura de arranque y los cuatro arranques en pleno juego (`Play`). La completa (sin `-Rapido`) no cambia. El mensaje final y los códigos de salida se conservan en los dos modos.

Documentar en:
- `AGENTS.md`, regla 4: "Ejecutar `check.ps1` (o `check.ps1 -Rapido`, pruebas y arranques sin simulación, para cambios que no muevan el balance) antes de dar algo por terminado."
- `COMO-CAMBIAR.md`, "Después de cualquier cambio": la rápida basta para cambios de pantalla, textos o colores; la completa hace falta en cualquier cambio de balas, armas, personajes, combos, rarezas, rivales o números que mueva una partida.

### R7 `ESTADO.md` a una pantalla

Objetivo: fase, qué falta, riesgos y pendiente del usuario, en una pantalla. Pasos seguros (R7.2, R7.3):
1. Copiar el historial largo (las entradas tarea a tarea de las Specs 008 a 017 de la sección "Siguiente sesión") al final de `BITACORA.md`, bajo un encabezado con su fecha.
2. Comprobar que lo copiado está en `BITACORA.md` (buscar unas cuantas frases ancla).
3. Recortar `ESTADO.md` a: fase actual, lo que falta de las Specs vivas, riesgos abiertos (relación de armas, tope PvP, El Predicador, El Juez, `el duelo del bot no termina`, Recortada con Lazo en los dos caños) y qué tiene que probar o decidir el usuario (la prueba con `PRUEBA-JUGADORES.md`).
4. No se pierde ninguna decisión (viven en `DECISIONES.md`) ni ningún riesgo vigente.

No toca reglas: sin `rules_version`.

## Orden y versiones

`rules_version` de partida 39. Sugerido:
- 40: R1 (Recortada `first_turn_free`).
- 41: R2 (efecto `shield_on_reload`, combo Dos tiempos) + R3 números (juntos o seguidos; cada paso que mueva una partida sube versión y regenera huella).
- 42: R4 (`first_shooter` en "Al azar").
- R5 (bot): sube versión y regenera huella solo si cambia un resultado con semilla.
- R6, R7: sin versión.

Cada número con su comentario en `src/data/versions.lua`.
