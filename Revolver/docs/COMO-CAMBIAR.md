# Cómo cambiar el juego desde los datos

Para empaquetar el ejecutable y comprobar el ZIP, consulta [Generar el ZIP de Windows](GENERAR-ZIP-WINDOWS.md).

Para cambiar números, balas, armas, personajes, combos, rarezas y rivales no hace falta programar. Todo está en `Revolver/src/data/`, un archivo por cosa. Esta guía dice qué archivo abrir, qué línea tocar y qué comprobar después. Los ejemplos están copiados de los datos de hoy (`rules_version` 21).

## Cómo leer un archivo de datos

- Una línea que empieza por `--` es un comentario: explica, no hace nada.
- `nombre = valor` es un campo. Cambia solo el valor: `amount = 4` pasa a `amount = 6`.
- `{ ... }` agrupa campos o una lista. Los campos van separados por comas. No borres comas ni llaves.
- Un texto va entre comillas: `"plomo"`. Un id (el nombre interno de una bala, arma o personaje) se escribe igual en todos los archivos, en minúsculas y con guion bajo: `punta_hueca`.
- `true` y `false` son sí y no.

Antes de tocar nada, copia el archivo o trabaja en una copia de `Revolver/` fuera del repositorio. Si te equivocas, el juego lo dice al arrancar y en las pruebas, en español, con archivo y entrada. Dos ejemplos reales:

```
Errores en los datos (src/data/):
bullets.lua, fuego: el efecto 'burn' necesita 'turns'
bullets.lua, fuego: efecto desconocido 'quemar'
```

## Después de cualquier cambio

1. `powershell -File Revolver\tools\check.ps1 -Rapido` para iteraciones rápidas (pruebas, arranques y huella, sin simulación). `powershell -File Revolver\tools\check.ps1` sin el conmutador para la comprobación completa con simulación de 2000 partidas.
2. Mira la línea `Pruebas:` y la lista `FALLOS:` del final. Si dice `TODO CORRECTO`, ninguna prueba falló.
3. Mira el `AVISO` de la simulación (solo en la comprobación completa; la salida completa sale con `& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000`). Un `FUERA DE RANGO` no hace fallar el check: avisa de que el equilibrio se ha movido. Hay que comparar con el punto de partida, porque hoy ya salen estos tres:
   - `relación: 1.29 (máx. 2) OK` (medianas de racha entre armas).
   - `Trilladora racha 10: 9.9% (objetivo 10-25% FUERA DE RANGO)`.
   - `El Predicador / Recortada ... 19.7% FUERA DE RANGO (máx. 10%)`.
   - Y, por personaje con revólver, algunos objetivos de la curva (duelo 1 alto, duelo 10 de El Chico y La Viuda). Su estado está en `ESTADO.md`.
   - La simulación es repetible: con los mismos datos da los mismos números. Si falla con `el duelo del bot no termina`, es un riesgo conocido del bot (`ESTADO.md`, Riesgos); puede salir sin que tu cambio sea la causa.
4. Si el cambio altera el resultado de una partida (casi todo lo de esta guía), haz las dos cosas siguientes. Si solo cambias un texto o un color, no.
   - Sube `rules` en `Revolver/src/data/versions.lua` (hoy `rules = 21`) y añade una línea de comentario con el motivo. Sin esto, el servidor aceptaría fotos de partidas jugadas con otro equilibrio (D-113).
   - Regenera la huella de comparación: `& "C:\Program Files\LOVE\lovec.exe" Revolver --golden write`. La huella (`tests/golden/huella.txt`) guarda lo que hace el bot en 100 partidas; las pruebas fallan si cambia sin que lo pidas. Anota el cambio en `BITACORA.md`.

### Qué pasa en las pruebas al cambiar un número

Hay pruebas que dicen "el Plomo hace 4" o "esta salud es 16". Si cambias ese número, esas pruebas fallan aunque el juego funcione. No son un error del cambio: son pruebas con el número viejo escrito. Dos formas de actuar: pedir a un agente que las actualice (están en `Revolver/tests/`), o dejar el cambio en una copia hasta decidirlo.

Dos ejemplos medidos en una copia temporal el 2026-12-19, cada uno desde el repositorio limpio (1099 pruebas correctas, `TODO CORRECTO`):

| Cambio | Qué dice `check.ps1` |
|---|---|
| Plomo de 4 a 6 de daño (`bullets.lua`, `plomo`) | 43 pruebas fallan, `FALLOS: - Pruebas (exit 1)`. 2 son de la huella (`la huella ha cambiado (si es a proposito, --golden write)`, con la partida, el duelo y el evento donde empieza la diferencia). Las otras 41 esperan el 4 (`esperado 16, obtenido 14`). Tras `--golden write` quedan solo esas 41. La simulación avisa `relación: 2.50 (máx. 2) FUERA DE RANGO` y `Trilladora racha 10: 4.7% FUERA DE RANGO`. |
| `damage_mod` de la Trilladora de -1 a -2 (`weapons.lua`, `gatling`) | 4 pruebas fallan: la huella (2), `test_todas_las_armas_a_cero_salvo_la_trilladora` (`gatling: esperado -1, obtenido -2`) y `test_textos_de_la_seleccion` (el texto "Punta fina: 1 de daño menos por impacto" ya no es cierto). La simulación avisa `relación: 12.00 (máx. 2) FUERA DE RANGO`. |

Con 5 de daño en el Plomo falla además `test_dano_de_cada_bala_es_multiplo`: desde la escala x2 (Spec 014) los números de daño y salud son pares.

---

## 1. Cambiar una bala

Archivo: `src/data/bullets.lua`. Cada bala tiene un nombre, una rareza y una lista `effects` con lo que hace, en orden.

```lua
plomo = { name = "Plomo", letter = "P", color = { 0.75, 0.75, 0.78 },
    effects = { { kind = "damage", amount = 4 } } },
rebote = { name = "Rebote", rarity = "comun", letter = "R", color = { 0.4, 0.85, 0.5 },
    effects = { { kind = "damage", amount = 2 }, { kind = "next_bonus", amount = 4 } } },
```

- Plomo: un efecto, `damage`, de `amount = 4`. Para que haga 6, cambia el 4 por 6.
- Rebote: dos efectos. Hace 2 de daño y el siguiente disparo con daño suma 4.
- `letter` y `color` hoy no se leen. El color y el dibujo de la bala salen de `src/data/palette.lua` y `src/ui/sprites.lua`.
- Los textos de la tarjeta ("2 de daño; ...") salen de los números de la bala (`src/ui/text.lua`): si cambias `amount`, el texto cambia solo. Los textos de `pro` y `con` de las armas y `trait_text` de los personajes no: son a mano.

## 2. Crear una bala combinando efectos

Una bala nueva es una entrada nueva en `bullets.lua` con efectos de la lista (más abajo). Un ejemplo de la lista de hoy que combina dos: el Fuego, 2 de daño y quemadura.

```lua
fuego = { name = "Fuego", rarity = "comun", letter = "U", color = { 0.95, 0.45, 0.2 },
    effects = { { kind = "damage", amount = 2 }, { kind = "burn", turns = 2, amount = 2, max = 4 } } },
```

Solo con la entrada en `bullets.lua` la bala no sale en ninguna recompensa y, si la añades a una oferta, el juego falla al enseñarla. Hay que tocar, además:

1. `src/data/run.lua`, `reward_pool`: la lista de balas que pueden ofrecerse. Una bala de arma va en `weapon_pool`, en la lista de su arma.
2. `src/ui/text.lua`: su descripción, una función con el id de la bala dentro de la tabla `desc` (sin ella, falla con `attempt to call a nil value`).
3. `src/data/palette.lua`: su color, con el id de la bala.
4. `src/ui/sprites.lua`: su id en `M.BULLETS` y `M.ICON_OF` (qué icono de efecto lleva) y su dibujo.
5. `src/rules/bot.lua`, `M.VALUE`: lo que vale para el bot. Si falta, vale 2.

Medido: una bala nueva con solo la entrada de `bullets.lua` y su sitio en `reward_pool` hizo fallar 12 pruebas (descripción, color, sprite y huella). Los pasos 2 a 4 son texto y dibujo, no reglas: pídelos a un agente o copia los de una bala parecida. Crear balas nuevas, personajes o rivales es trabajo de una Spec propia (ver `requirements.md` de la Spec 014); la guía te enseña dónde van.

## 3. Cambiar un arma

Archivo: `src/data/weapons.lua`. Cada arma es un grupo de campos; las reglas leen los campos, nunca el nombre del arma.

```lua
M.gatling = {
    capacity = 9,
    spin_on_start = false,
    spin_on_reload = false,
    voluntary_spins = 0,
    reload_turns = 1,
    circular = true,
    shots_per_fire = 3,
    can_fire_all = false,
    overheat = true,
    max_fuses = 1,
    max_hp_mod = -6,
    damage_mod = -1,
    damage_mod_name = "punta fina",
    layout = "gatling",
    unlock_streak = 10,
    name = "Trilladora",
    pro = "9 recámaras y cada disparo resuelve 3 balas seguidas.",
    con = "Se calienta: tras disparar, el turno siguiente esperas o recargas. Punta fina: 1 de daño menos por impacto. 6 de salud menos.",
}
```

Para quitarle el modificador de daño a la Trilladora, `damage_mod = 0`. Si cambias un número, cambia también a mano el texto de `pro` o `con` que lo nombra.

Campos (una línea cada uno; los que faltan valen su valor por defecto):

| Campo | Qué hace |
|---|---|
| `capacity` | recámaras del tambor |
| `spin_on_start` | el tambor gira solo al empezar el duelo |
| `spin_on_reload` | el tambor gira solo tras recargar; si no, el puntero vuelve a la recámara 1 |
| `voluntary_spins` | giros que el jugador puede gastar por duelo |
| `hold_spin_cost` | giros que cuesta cerrar la recarga sin girar; sin él no se puede |
| `reload_turns` | turnos que cuesta recargar |
| `circular` | tras la última recámara el puntero vuelve a la primera; si es `false`, al llegar al final hay que recargar |
| `shots_per_fire` | recámaras que resuelve cada disparo, seguidas |
| `can_fire_all` | el jugador puede disparar todas las recámaras que le quedan en un solo disparo |
| `independent_barrels` | los caños no siguen el puntero: se dispara cualquiera que siga cargado |
| `max_hp_mod` | suma a la salud máxima del jugador (negativo = menos) |
| `damage_mod` | suma a la base de cada impacto con daño de quien la lleva, jugador o rival; un impacto nunca baja de 1. No toca escudo, curación, quemaduras ni mechas |
| `damage_mod_name` | nombre del modificador en la previsión y el registro ("punta fina") |
| `first_turn_free` | sin el límite del primer turno (D-167): dispara todo lo que pide (Trilladora D-208, Recortada D-209) |
| `overheat` | calentón: tras disparar, el turno propio siguiente se espera o se recarga |
| `max_fuses` | mechas activas a la vez por tirador con este arma |
| `lever` | palanca: una vez por turno se salta la recámara actual sin dispararla |
| `layout` | cómo se dibuja el tambor: `"circle"`, `"row"` o `"gatling"` |
| `unlock_streak` | mejor racha necesaria para desbloquearla (0 = desde el principio) |
| `name`, `pro`, `con` | textos de la selección: nombre, ventaja e inconveniente |

Un cambio de arma afecta también a los rivales que la llevan (por ejemplo, El Molinero lleva la Trilladora).

## 4. Cambiar un personaje

Archivo: `src/data/characters.lua`.

```lua
chico = {
    id = "chico",
    name = "El Chico",
    hp = 40,
    bandolier = { "plomo", "plomo", "plomo", "plomo", "fogueo" },
    bullets = { "plomo", "plomo", "fogueo", "plomo", "plomo", false },
    trait = { kind = "double_first_slot", slot = 1 }, -- recámara que dispara dos veces
    trait_text = "La recámara 1 dispara dos veces seguidas",
},
```

- `hp`: salud. Los números son pares (escala x2).
- `bandolier`: las balas que posee. `bullets`: la carga inicial, recámaras 1 a 6; `false` es una recámara vacía. Cada bala de `bullets` tiene que estar en `bandolier`.
- `trait`: su rasgo. Cambia sus números (`slot = 1` por `slot = 2`) o el `kind`. Cada `kind` tiene un manejador que lee sus números:

| `kind` | Campos | Qué hace |
|---|---|---|
| `double_first_slot` | `slot` | la recámara `slot` se resuelve dos veces en el mismo disparo |
| `choose_spin` | `options` | en cada giro elige entre `options` recámaras |
| `free_forced_reload` | `at` | recarga obligatoria y gratis con `at` balas vivas o menos; nunca por voluntad |
| `chain_bonus` | `amount` | repetir la bala del disparo anterior suma `amount` |
| `cross_rounds` | `pairs` | `pairs[bala] = { shield = N, damage = N }`: tras resolver esa bala, escudo para el tirador y daño al rival |

- `trait_text`: lo que ve el jugador. Se escribe a mano: si cambias el número del rasgo, cámbialo también aquí.

Ejemplo de cambio: la recarga de La Viuda, `trait = { kind = "free_forced_reload", at = 1 }`. Con `at = 0` solo recarga gratis sin balas.

## 5. Cambiar o quitar un combo de un arma

Archivo: `src/data/combos.lua`. Un combo es una pareja de recámaras vecinas en el orden de disparo. Los combos de `order` valen para todas las armas; `weapons` los cambia o los quita en un arma; `own` da a un arma un combo propio.

```lua
mecha_corta = { bullet = "dinamita", neighbor = "fuego", side = "before", effect = "fuse_turns", fuse_turns = 1,
    weapons = {
        gatling = { effect = "burn_turns", burn_turns = 3 }, -- R3.3: la quemadura dura 3 turnos
        shotgun = { volley_only = true }, -- R3.4: solo en descarga doble
    } },
salto_plata = { bullet = "plata", hollow = true, side = "after", effect = "pointer_skip",
    weapons = { shotgun = false } }, -- R3.6
own = { carbine = "cuenta_atras", shotgun = "dos_tiempos" }, -- R3.5; Spec 018 R2
```

- Mecha corta: la Dinamita con un Fuego justo antes dura 1 turno. En la Trilladora hace otra cosa (quemadura de 3 turnos) y en la Recortada solo vale si salen las dos en la misma descarga.
- Para cambiar el combo en un arma, pon una tabla en `weapons` con los campos que cambian (`gatling = { burn_turns = 4 }`).
- Para quitarlo en un arma, `false`: `shotgun = false` quita el Salto de plata en la Recortada. Como mucho un combo cambiado o quitado por arma.
- Para quitarlo en todas las armas, quita su nombre de la lista `order` (`order = { "mecha_corta", "salto_plata" }` quita el Nudo). Medido: el combo desaparece, no sale error de datos y fallan las pruebas que lo nombran (`test_combos.lua`, `test_combos_intencion.lua`, `test_combos_pantalla.lua`).
- Campos de un combo: `bullet` (la bala que lo activa), `neighbor` (la vecina cargada) o `hollow = true` (la vecina es un hueco) o `position = "last_loaded"`, `side` (`"before"` o `"after"`), `volley_only`, `effect` y los números de su efecto.
- Ningún combo suma daño (regla del usuario).
- Los nombres y textos de los combos están en `src/ui/text.lua`.

## 6. Cambiar una rareza y sus pesos

Archivo: `src/data/rarities.lua`. Cada bala que sale en ofertas lleva `rarity` en `bullets.lua`; dentro de una oferta, cada bala pesa lo que pesa su rareza.

```lua
order = { "comun", "poco_comun", "rara", "legendaria" },
comun = { name = "Común", weight = 30 },
poco_comun = { name = "Poco común", weight = 25 },
rara = { name = "Rara", weight = 25 },
legendaria = { name = "Legendaria", weight = 20 },
boss_weights = { comun = 20, poco_comun = 20, rara = 30, legendaria = 30 },
```

- `weight`: peso en las ofertas normales, el vendedor y la diligencia. Los pesos son relativos entre sí: no hace falta que sumen 100. Un peso 0 quita esa rareza de las ofertas.
- `boss_weights`: pesos de la recompensa de jefe y del botín de un Most Wanted.
- Cambiar la rareza de una bala: el campo `rarity` en `bullets.lua` (`dinamita` lleva `"legendaria"`).
- Efecto en la simulación: la sección `Rarezas en las ofertas` de `--sim 2000` da, por cada 100 ofertas, cuántas veces sale y se elige cada rareza.

## 7. Cambiar un rival

Archivo: `src/data/rivals.lua`. Cada rival es una línea de la forma `r(...)` con los datos por posición, en este orden:

`r(id, name, hp, weapon, behavior, figure, phrase, bullets, boss, condition)`

```lua
M.cobrador=r("cobrador","El Cobrador",26,"revolver","fixed","forastero","Se cubre con Fogueo y no guarda trucos.",{"fogueo","plomo","plomo","plomo","fogueo","plomo"})
M.capitan=r("capitan","El Capitán del Riel",42,"revolver","steady","coronel","Con el sol arriba, cada tiro llega a su hora.",{"fogueo","rebote","punta_hueca","plomo","doble","plomo"},true,"mediodia")
```

- `hp`: su salud (números pares). Para que El Cobrador tenga más, cambia el `26`.
- `weapon`: `"revolver"`, `"shotgun"`, `"carbine"` o `"gatling"`.
- `behavior`: cómo juega. `"fixed"` siempre dispara; `"steady"` recarga cuando le queda una bala viva o ninguna; `"tactical"` además gira o recarga si tu escudo le bloquea la bala.
- `bullets`: la carga, de izquierda a derecha, con ids de `bullets.lua`; `false` es una recámara vacía. No pueden ser más que las recámaras del arma (`"... 7 balas no caben en las 6 recámaras de 'revolver'"`).
- `boss` y `condition`: solo los jefes (`true` y la condición del duelo, `"mediodia"` o `"emboscada"`).
- Qué rivales salen en cada tramo, el orden y el escalado están en la cabecera del mismo archivo (`tiers`, `scaling`).
- Los pistoleros del pueblo de La Horca están en `src/data/townsfolk.lua` y se validan igual.

---

## Lista de efectos de las balas

Cada efecto va en la lista `effects` de una bala, como `{ kind = "...", campos }`. Una línea cada uno (la misma de `src/rules/effects.lua`, tabla `catalog`):

| `kind` | Campos | Qué hace |
|---|---|---|
| `damage` | `amount`; opcionales `hits`, `no_shield`, `per_dead`, `max_bonus`, `volley_hits` | daño al rival: `amount` por impacto. `hits`: impactos. `no_shield`: daño base si el rival no tiene escudo. `per_dead` y `max_bonus`: `+per_dead` por recámara vacía o gastada del tirador, hasta `max_bonus`. `volley_hits`: impactos en un disparo de 2 o más recámaras. Gasta el bonus del Rebote |
| `shield` | `amount` | escudo propio |
| `next_bonus` | `amount` | el siguiente disparo con daño suma `amount` |
| `burn` | `turns`, `amount`; opcional `max` | quema al rival `turns` turnos (se suman hasta `max`), `amount` de daño por turno |
| `fuse` | `turns`, `amount`; opcional `max` | mecha: `amount` de daño al rival a los `turns` turnos; como mucho `max` encendidas |
| `dodge` | ninguno | anula el siguiente daño que reciba el tirador (no se acumula) |
| `heal` | `amount` | cura `amount` sin pasar del máximo |
| `lasso` | ninguno | el siguiente disparo del rival es clic (no se acumula) |
| `free_reload_if_last` | ninguno | si al dispararla no queda bala viva por delante, la siguiente recarga no cuesta el turno |
| `burn_if_volley_hits` | `turns`, `amount` | si todas las recámaras de su disparo (2 o más) hacen daño, quema `turns` turnos |
| `refund_spin` | `amount` | si sale en el disparo que sigue a un giro voluntario del turno, devuelve `amount` giros |

El momento en que actúa cada efecto (al resolver la recámara, al terminarla, al terminar el disparo) lo fija el catálogo, no los datos.

## Lista de efectos de los combos

Campo `effect` de un combo (`combo_catalog` de `src/rules/effects.lua`):

| `effect` | Campos | Qué hace |
|---|---|---|
| `fuse_turns` | `fuse_turns` | la mecha de esa bala dura `fuse_turns` turnos |
| `shield_break` | ninguno | el escudo del blanco pasa a 0 antes del impacto; sin escudo no actúa |
| `burn_turns` | `burn_turns` | si el blanco está quemado con menos de `burn_turns` turnos, su quemadura pasa a `burn_turns` (no se suman) |
| `on_reload` | ninguno | la mecha de esa bala estalla cuando su tirador recarga |
| `pointer_skip` | ninguno | el puntero salta los huecos seguidos hasta la siguiente bala viva; con caños independientes no actúa |
| `shield_on_reload` | `amount` | al disparar esa bala queda `amount` de escudo pendiente para su tirador, que lo gana al recargar (una vez por recarga; Dos tiempos, Recortada) |

---

## Qué no se puede hacer solo con datos

Los datos combinan efectos que ya existen. No pueden inventar uno. Por ejemplo, una bala que "roba una bala del rival" o que "hace daño según la salud que le queda al rival" no se escribe con la lista de arriba. Un efecto que no está en la lista se programa una vez:

- Efecto de bala: una entrada en `catalog` de `src/rules/effects.lua` (con su momento y sus campos) y su función en el mismo archivo. Su prueba, en `tests/test_effects.lua`.
- Efecto de combo: una entrada en `combo_catalog` del mismo archivo y su función.
- Tipo de rasgo de personaje: una entrada en `catalog` de `src/rules/traits.lua` y su manejador.
- Campo nuevo de arma, comportamiento nuevo de rival o regla nueva de un duelo: `src/rules/duel.lua`. Cambia las reglas del juego y pide aprobación.

Después de programarlo, el efecto nuevo se usa desde los datos como cualquier otro. La validación de datos lee los catálogos, así que acepta el efecto nuevo y rechaza los que no existen con un mensaje en español.
