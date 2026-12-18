# Diseño: 013 Armas con identidad y combos por arma

Estado: borrador, pendiente de aprobación. Cómo se construyen los requisitos sin romper la separación entre reglas y presentación ni el determinismo. Los nombres de funciones existentes se comprobaron en el código el 2026-12-18. Los nombres nuevos son propuesta y la tarea que los implementa puede cambiarlos si lo justifica en `BITACORA.md`.

## Principios

- Las reglas leen campos de `src/data/`, nunca el id de un arma ni de un personaje (D-058, D-067).
- Cada estado nuevo del duelo emite un evento. La pantalla solo anima eventos y lee lo que expone `Duel` (por ejemplo `Duel:reload_cost()`), sin recalcular reglas.
- Toda acción nueva del jugador va al registro de acciones, para que `src/rules/replay.lua` y `src/net/verify.lua` la repitan.
- Ningún número de balance en reglas ni en UI.

## Datos

### `src/data/weapons.lua`

| Campo | Arma | Valor | Significado |
| --- | --- | --- | --- |
| `capacity` | gatling | 6 (antes 9) | R1.1 |
| `reload_turns` | gatling | 1 (antes 3) | R1.2 |
| `overheat` | gatling | `true` | R1.3. Por defecto `false` |
| `max_fuses` | gatling | 1 | R1.6. Si falta, vale el de `bullets.dinamita` |
| `max_hp_mod` | gatling | -3 (provisional) | R1.7; se decide en la medida |
| `lever` | carbine | `true` | R4.1. Por defecto `false` |
| `pro`, `con` | gatling, carbine | textos nuevos | Sin el "3 turnos" ni el "9 de salud menos"; la Carabina menciona la palanca |

`reload_turns` mayor que 1 deja de usarse en las armas de hoy, pero la regla genérica de espera se conserva (no se borra código que puede volver a usarse).

### `src/data/combos.lua`

Se añade a cada combo un campo opcional `weapons`, con una entrada por arma que cambia o quita el combo, y una tabla `own` con el combo propio de cada arma. Forma propuesta:

```lua
mecha_corta = { bullet = "dinamita", neighbor = "fuego", side = "before", effect = "fuse_turns", fuse_turns = 1,
    weapons = {
        gatling = { effect = "burn_turns", burn_turns = 3 },  -- R3.3
        shotgun = { volley_only = true },                     -- R3.4
    } },
salto_plata = { ..., weapons = { shotgun = false } },         -- R3.6: false = quitado
own = {
    carbine = "cuenta_atras",                                  -- R3.5, como mucho uno por arma
},
cuenta_atras = { bullet = "dinamita", position = "last_loaded", effect = "on_reload" },
```

Una prueba de datos comprueba el límite de D-141: por arma, como mucho una entrada en `own` y como mucho un combo cambiado o quitado.

### Otros datos

- `src/data/rivals.lua`: tambor de 6 de El Molinero (R1.8) y su salud, que se mide.
- `src/data/townsfolk.lua`: la carga de Hilario Hierro con 6 recámaras (R1.9).
- `src/data/versions.lua`: `rules` sube en cada tarea que cambia reglas (D-113).

## Reglas (`src/rules/`)

### Calentón (`duel.lua`)

- Cada combatiente lleva `hot` (booleano). Al acabar un disparo propio con un arma con `overheat`, se pone a `true` y se emite `hot { who }`.
- `start_turn` no lo toca: las quemaduras, mechas, escudo y sucesos siguen igual (R1.4).
- `can_fire()` devuelve `false` si el tirador está caliente.
- `player_wait()` es una acción nueva: solo vale en un turno caliente, emite `wait { who }`, registra `{ t = "wait" }` y pasa el turno.
- Una recarga en turno caliente vale con `reload_wait = 0`, emite `reload` con `hot = true` y termina el turno (R1.5, también si era gratis).
- `hot` vuelve a `false` al terminar el turno caliente, tanto si se recarga como si se espera.
- `must_reload()` sigue igual: con 0 balas vivas en turno caliente, recargar es la única acción.
- Rival: `M.rival_action` devuelve `"reload"` o `"wait"` en turno caliente (R1.12); `rival_turn` ejecuta `"wait"` sin disparar.

### Tope de mechas por arma

Donde hoy se lee `bullets.dinamita.max_fuses`, se lee primero el `max_fuses` del arma del tirador.

### Combos por arma (`combos.lua` y `apply_combo` en `duel.lua`)

- `Combos.find` recibe el arma del tirador y aplica la entrada de `weapons` si la hay: `false` = sin combo; una tabla = mezcla sobre la base.
- `volley_only` comprueba que la vecina salió en el mismo disparo (`volley_of` de 2 o más y la vecina dentro de ese disparo).
- `effect = "burn_turns"`: si el blanco tiene `burn_turns > 0`, pasa a `burn_turns` del combo. Emite `combo` y `burn` con `combo = id`.
- `effect = "on_reload"` (Cuenta atrás): la mecha creada por esa Dinamita lleva `countdown = true`. Al recargar su tirador, antes de cerrar la carga, cada mecha suya con `countdown` estalla: `deal_damage` con `cause = "fuse"` y `combo = "cuenta_atras"`. Después se quita de la lista.
- `position = "last_loaded"` se calcula con `last_load` del tirador (la carga cerrada), no con las balas vivas.

### La Viuda (R5)

`forced_reload_threshold()` devuelve 0 si el arma no es circular. Con la Recortada ya daba 0 por el tope `capacidad - 2`; el resultado no cambia.

### Palanca (R4)

- `Duel:can_lever()`: fase del jugador, arma con `lever`, no usada en este turno, recámara bajo el puntero y sin fase de suceso pendiente.
- `player_lever()`: marca la recámara actual como gastada sin efecto, avanza el puntero, emite `lever { who, slot, bullet }` y registra `{ t = "lever" }`. El turno sigue.
- `lever_used` se reinicia en `start_turn`, como `spun`.

### Coste de recarga (R2)

`Duel:reload_cost()` devuelve una tabla con el motivo del coste, por ejemplo `{ turns = 1 }`, `{ turns = 3 }`, `{ free = "trait" }`, `{ free = "cierre" }` o `{ hot = true }`. `Text.reload_button(coste)` arma la frase.

### Bot (`bot.lua`)

- `Bot.player_step`: en turno caliente recarga con la regla de R1.12 o espera. Usa la palanca con la regla de R4.9.
- `Bot.load`: junta las parejas que valen con su arma (`Combos.find` con el arma). Con la Carabina pone la Dinamita en la última recámara cargada.
- El bot aleatorio elige al azar entre las acciones válidas, también esperar y la palanca, con su propio generador.

### Fotos y verificación

- `src/photos.lua`: una foto cuya carga tiene más balas que `capacity` del arma se descarta (R8.3).
- `src/net/verify.lua` y `replay.lua` aceptan las acciones `wait` y `lever`.

### Simulación (`sim.lua`, `bot.lua` y `main.lua`)

Secciones nuevas del informe:
- Daño por turno de cada arma frente al revólver, turnos por duelo y, en los turnos calientes, cuántas veces se recarga y cuántas se espera.
- Activaciones de cada combo por arma y lado (con las variantes).
- Palancas por duelo y Cierres con recarga gratis.
- Giros voluntarios: misma recámara y misma bala frente a lo esperado (R6.2).
- Salud media al empezar el duelo siguiente a un jefe (R6.4).

## Pantalla (`src/ui/`)

- `duel_view.lua` (`buttons()`): en turno caliente, "Esperar" con Espacio y "Recargar (usa este turno)" con R; "Palanca" con G cuando `can_lever()`. El texto de recarga sale de `Text.reload_button(d:reload_cost())`.
- Marca "CALIENTE" junto al tambor propio y al del rival, mientras dure el estado.
- Cordón de combos solo para los combos que valen con el arma; la Cuenta atrás se marca en la recámara.
- `text.lua`: todas las frases nuevas (R1.11, R2.2, R3.9, R4.8 y R5.2) y la descripción de las variantes de combo.
- `select.lua`: recordar el último personaje y arma (R6.1).
- Pantalla de aspectos: lo equipado por personaje (R6.1).

## Guardado (R6.1)

`best.txt` sube de versión. Claves nuevas: `last.character`, `last.weapon` y `equipped.<personaje>.<capa>`. Al leer la versión anterior, `equipped.<capa>` se copia a cada personaje. Se mantiene la escritura segura y el descarte de archivos dañados (D-051, D-070).

## Riesgos

| Riesgo | Cómo se detecta | Qué hacer |
| --- | --- | --- |
| Recargar en cada turno caliente es siempre lo mejor y la Trilladora dispara siempre sus 3 mejores balas | `--sim`: porcentaje de turnos calientes con recarga y daño por turno | Si se pasa de R7.1, bajar salud y, si no basta, proponer que la recarga en caliente cueste el turno siguiente (cambia D-142: pide aprobación) |
| La palanca deja elegir siempre la mejor bala | Mediana de la Carabina y palancas por duelo | Límite de una por recarga (R4.10) |
| El Molinero, con 6 balas y calentón, deja de frenar el tramo 3 | Curva del revólver, duelo 10 | Subir su salud en la medida |
| Cambiar tres armas a la vez esconde qué movió la curva | Medir tras cada tarea de reglas | Anotar cada `--sim` en `BITACORA.md` |
| Fotos locales de la Trilladora con 9 balas | Prueba de lectura de fotos | Descartarlas (R8.3) |
| Misma tecla G con significado distinto según el arma | Prueba del usuario | El botón siempre dice su acción |
