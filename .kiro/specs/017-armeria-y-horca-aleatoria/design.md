# Diseño: 017 Armería y Horca aleatoria

Estado: **aprobado por delegación del usuario el 2026-12-21** (D-196 a D-205). Cómo se construyen los requisitos sin romper la separación entre reglas y presentación ni el determinismo. Los nombres de módulos, campos y funciones nuevos son del diseñador; la tarea que los implementa puede cambiarlos si lo justifica en `BITACORA.md`. Números en `src/data/`.

## Principios

- Las reglas leen campos de `src/data/`, nunca ids (D-058, D-160). Lo visto y el modo al azar son reglas puras en `src/rules/`; la pantalla solo los lee y anima sus eventos.
- La Armería no cambia ninguna partida: sin `rules_version` y con la huella igual. El modo al azar es un modo nuevo de `Run` y una acción nueva del registro: sube `rules_version` una vez (de 37 a 38) y añade su caso a la huella.
- **Orden:** primero el bloque Armería (el guardado de lo visto es común y lo usa el modo al azar), después el bloque Horca aleatoria. Si los dos bloques se lanzan a la vez, el segundo empieza cuando esté hecha la tarea A1.

## Números iniciales

| Dato | Valor | Etiqueta | Archivo |
| --- | --- | --- | --- |
| Visto desde el principio | Plomo, Fogueo, revólver | Delegado (D-197) | `armeria.lua` (`start_seen`) |
| Base de Plomo por lado | mitad de las recámaras, hacia abajo (`base_share` 0,5) | Delegado (D-202) | `azar.lua` |
| Reserva | 1 bala más que las recámaras | Delegado (D-202) | `azar.lua` (`reserve`) |
| Copias de una bala por sorteo | 2 como mucho | Delegado (D-202) | `azar.lua` (`max_copies`) |
| Quién elige primero | el rival | Delegado (D-203), Hipótesis (R9.6) | `azar.lua` (`first_pick`) |
| Personajes distintos | sí | Delegado (D-201) | `azar.lua` (`distinct_characters`) |
| Pesos de las balas | los de cada rareza en las ofertas normales (40 / 30 / 20 / 10) | Aprobado (rareza), Delegado (pesos de oferta normal) | `rarities.lua` (sin cambio) |

Con esos pesos y el grupo de hoy (Común: Rebote, Doble, Fuego, Esquiva, Whisky; Poco común: Lazo, Plata; Rara: Punta hueca y la bala del arma; Legendaria: Dinamita), cada bala que sale es Común el 64,5 %, Poco común el 19,4 %, Rara el 12,9 % y Dinamita el 3,2 %. En un sorteo del revólver (8 balas) sale al menos una Dinamita el 23 % de las veces; con la Trilladora (12), el 33 % (sin contar el tope de 2 copias, que casi no cambia estas cifras). Se nota cuando sale.

## Bloque Armería

### Datos: `src/data/armeria.lua` (nuevo)

```lua
return {
    -- Visto desde la primera partida (R2.2, R2.3).
    start_seen = { bullet = { "plomo", "fogueo" }, weapon = { "revolver" } },
    -- Entradas que no están en combos.lua: la Cuenta larga es una regla entre el Cierre y la Plata
    -- (D-185). Se ve cuando están vistas todas las balas de `seen_with` (R2.4).
    extra_combos = {
        cuenta_larga = { pair = { "cierre", "plata" }, seen_with = { "cierre", "plata" } },
    },
}
```

- Orden de las pestañas, sin lista escrita a mano: Balas = Plomo y Fogueo, después `reward_pool` y después las balas de `weapon_pool` en el orden de `Weapons.order`; Armas = `Weapons.order`; Combos = `Combos.order`, después `Combos.own` en el orden de `Weapons.order` y después `extra_combos` (ids ordenados). Una prueba comprueba que no se repite ningún id entre las tres listas (el `--seen` de las capturas usa ids sueltos).
- Nombres y textos de los combos: los de `src/ui/text.lua` que ya usan el cordón y el registro.

### Reglas: `src/rules/armeria.lua` (nuevo, puro)

- `Armeria.empty()` devuelve `{ bullet = {}, weapon = {}, combo = {} }` (conjuntos `id -> true`).
- `Armeria.start(seen)` añade `start_seen`.
- `Armeria.note_bullets(seen, ids)` (cartuchera, ofertas, balas que salen en el sorteo), `Armeria.note_weapon(seen, id)`, `Armeria.note_events(seen, events)` (las balas que resuelve cualquier lado y los eventos `combo`), `Armeria.note_loadout(seen, bullets, weapon_id)` (los combos que la carga cerrada monta con ese arma; ver abajo) y `Armeria.derive(seen)` (la Cuenta larga y cualquier `extra_combos`).
- `Armeria.entries(kind)` devuelve la lista ordenada de una pestaña; `Armeria.count(seen, kind)` devuelve vistas y total.
- **Bala resuelta:** el evento del duelo que hoy lleva el id de la bala disparada (la tarea confirma el nombre en `src/rules/duel.lua`; `run.damage_by_bullet` ya lee esos eventos en `finish_duel`). Los clics de hueco y de Lazo no llevan bala resuelta y no cuentan.
- **Combos montados en la carga:** con la misma función de reglas que decide el cordón de la carga. Si hoy esa función solo vive en la pantalla (`load_view`), la tarea la pasa a `src/rules/combos.lua` sin cambiar lo que dibuja, con su prueba.

### Dónde se apunta

- `run.seen` (campo nuevo de `Run`, no va en `to_data`, la foto ni el registro):
  - `Run.new`: `Armeria.start` y la cartuchera inicial.
  - `close_and_spin`: el arma de los dos lados y `note_loadout` con la carga cerrada.
  - `finish_duel`: `note_events` con el historial del duelo.
  - Al abrir ofertas (recompensa, vendedor, diligencia): `note_bullets` con las balas ofrecidas. Al cambiar la cartuchera: las balas nuevas.
- Abandonar un duelo a medias: la sesión llama a `note_events` con el historial que lleve el duelo antes de guardar.
- `src/session.lua` (ya guarda en fin de duelo, fin de partida, abandono y La Horca) une `run.seen` con lo guardado (`Armeria.merge`) y guarda. La práctica pasa también por ahí aunque `run.records` sea false: lo visto no es un registro de progreso (D-197).
- Las capturas (`--frames`) no guardan lo visto: la sesión no escribe con `--frames` salvo con `--savefile` (como hoy con la mejor racha).

### Guardado: `src/save.lua`, versión 5

```
version=5
best.chico=5
...
seenbullet.plata=1
seenweapon.carbine=1
seencombo.mecha_corta=1
azar.best=3
```

- Los grupos nuevos son de solo letras (`seenbullet`, `seenweapon`, `seencombo`, `azar`), como pide el patrón de claves de hoy (`^(%a+)%.([%a_][%w_]*)$`). Valor `1` en los tres primeros; `azar.best`, entero.
- `empty_progress()` gana `seen = Armeria.empty()` y `azar_best = 0`. `save_progress` toma `seen` y `azar_best` del disco si no vienen (como `name` y `options`).
- Versiones 1 a 4: se leen como hoy y, al terminar de leer, se aplica la migración de R4.3 (con `stats.games` o alguna mejor racha mayor que 0: todo visto salvo las armas aún bloqueadas según las mejores rachas, sus balas de arma y los combos propios de esas armas; si no, `start_seen`). Se escribe siempre la versión 5.
- Un id con formato válido que no existe en los datos se conserva (R4.4).

### Pantalla: `src/ui/armeria_view.lua` (nueva)

```
+--------------------------------------------------------------------------+
| [1] Balas 9/15   [2] Armas 2/4   [3] Combos 3/6                ARMERÍA   |
| +------------------------------+ +-------------------------------------+ |
| | [P] [F] [R] [D] [U]          | | (icono)  PLATA          Poco común  | |
| | [?] [H] [?] [?] [L]          | | 2 de daño, +1 por cada impacto tuyo | |
| | [?] [?] [?] [?] [?]          | | desde la recarga (máx. +4).         | |
| |                              | | Combos: Salto de plata              | |
| |                              | |         Cuenta larga                | |
| +------------------------------+ +-------------------------------------+ |
| Flechas: mover   1 2 3: pestaña   Ret: calle                             |
+--------------------------------------------------------------------------+
```

- Rejilla a la izquierda (x 12 a 300), ficha a la derecha (x 312 a 628). Iconos de bala con los sprites de hoy; armas con `Select.tile_icon`; combos con sus dos balas y el cordón de la carga.
- Tapado: silueta con la tinta oscura de la paleta y "?" (sin marco de rareza), nombre "???" y la pista de R3.2 en la ficha.
- La ficha de un combo solo lleva línea de arma para las armas que lo cambian o lo quitan (`weapons` del combo en `combos.lua`) y, en los combos propios, el arma dueña. Hoy: Mecha corta (Trilladora y Recortada), Salto de plata (Recortada) y Cuenta atrás (Carabina).
- Textos nuevos en `src/ui/text.lua` (pestañas, pistas, "Solo sale con...", "N combo(s) sin descubrir", "Con un arma que no has visto"). La ficha arma sus líneas con funciones de texto que se prueban sin dibujar.
- Calle (`street_view.lua`): quinta entrada `{ id = "armeria", key = "r", label = "[R] Armería" }` entre Aspectos y Créditos; el letrero crece una fila (13 px). La captura comprueba que no tapa las fachadas ni cambia la zona de clic de las puertas.
- Capturas: `--armeria` abre la Armería; `--seen id,id,...` marca esas entradas solo en memoria, sin guardar; con `--savefile` a un archivo que no existe se parte de cero (solo `start_seen`).

## Bloque Horca aleatoria

### Datos: `src/data/azar.lua` (nuevo)

```lua
return {
    base_bullet = "plomo",       -- R8.1
    base_share = 0.5,            -- base = floor(recámaras * base_share)
    reserve = 1,                 -- cada lado elige recámaras - base + reserve
    max_copies = 2,              -- R8.4
    first_pick = "rival",        -- R9.2 ("rival" o "player"); palanca de R9.6
    distinct_characters = true,  -- R7.1
}
```

- Personajes: `Characters.order`. Armas: `Weapons.order`. Grupo de balas: `Balance.reward_pool` más `Balance.weapon_pool[arma]`. Pesos: `Rarities[rareza].weight`. Validación en `src/rules/validate.lua` (`base_bullet` existe, `0 < base_share < 1`, `reserve >= 0`, `max_copies >= 1`, `first_pick` válido) con mensaje en español.

### Sorteo y elección: `src/rules/draft.lua` (nuevo, puro)

- `Draft.draw_one(rng, candidates)` saca una bala con el peso de su rareza (una tirada). `Draft.roll(rng, weapon_id)` devuelve la lista de balas que salen (R8.3, R8.4), ya ordenada para la pantalla (R8.5): llama a `draw_one` con las que no han llegado a `max_copies`; si no queda ninguna, se para (no pasa con los datos de hoy; prueba con datos de ejemplo).
- `Draft.new(pool, first, picks_each)` devuelve el estado: `pool` (lista), `taken[i]` (`"player"` o `"rival"`), `turn`, `picks = { player = {}, rival = {} }`.
- `draft:pick(side, index)`: valida turno e índice, apunta, pasa el turno y devuelve eventos `{ type = "draft_pick", side, index, bullet }` y, al acabar, `{ type = "draft_done" }`. Una elección no válida devuelve nil y motivo sin cambiar nada.
- `Bot.draft_pick(draft, side, character_id, weapon_id)`: índice de la bala libre que más vale con los valores de la recompensa del bot para ese personaje y arma; en empate, el menor índice.

### Racha al azar: `src/rules/azar.lua` (nuevo, puro)

```
local a = Azar.new(seed)          -- racha 0, primer sorteo hecho
a.player, a.rival, a.weapon       -- ids sorteados del duelo que viene
a.draft                           -- elección por turnos (ya con las elecciones del rival hasta tu turno)
a:pick(index)                     -- tu elección; después elige el rival si le toca (eventos de los dos)
local run = a:start_duel()        -- tras draft_done: Run del duelo en modo "azar"
a:finish(run)                     -- ganar: racha +1 y sorteo siguiente; perder: a.over = true
```

- Orden fijo del azar (todo de `a.rng`, en este orden, en cada duelo): 1. personaje del jugador; 2. personaje del rival (entre los que quedan si `distinct_characters`); 3. arma; 4. balas que salen (una tirada por bala); 5. semilla del duelo (`rng:random(1000000000)`), sacada al llamar a `start_duel`.
- Registro: `a.actions` con `{ t = "pick", index }` y, por cada duelo, el registro de su `Run`. `Azar.replay(seed, actions)` repite la racha (R12.2). No sube nada a ningún servidor.

### Modo `"azar"` de `Run`

- `Run.new(personaje, arma, semilla, "azar", { bandolier = {...}, rival = { character, bandolier }, streak = n })`. Funciona como la práctica (un solo duelo; al terminar, fase `"over"` con `run.result` `"won"` o `"lost"`; `run.records = false`) con estas diferencias:
  - La cartuchera es `extra.bandolier` (base y elegidas); sin `start_extra` del arma. Tope: el de siempre más `bandolier_max_mod` (la cartuchera más grande, 10, cabe).
  - La carga propuesta pone la base y las elegidas en las primeras recámaras, en el orden de la cartuchera; el jugador la cambia como siempre.
  - El rival sale de una foto armada en memoria con el mismo camino que los retos de La Horca (`Opponents.from_photo`): nombre = nombre del personaje, personaje y arma sorteados, `extra.rival.bandolier`, carga de `Bot.load` con esa cartuchera, aspecto base, racha = `extra.streak`. No se guarda en `photos.txt`.
  - Sin condición, suceso, evento ni recompensa, sin tirar el generador para decidirlos.
- `run.seen` (bloque Armería) apunta también aquí: las balas que salieron (`note_bullets` al hacer el sorteo, desde `Azar`), las armas y lo que pasa en el duelo.

### Simulación

- `Sim.run_azar(n)`: `n` duelos por arma con el bot en los dos lados (elige con `Bot.draft_pick`, carga con `Bot.load` y juega con `Bot.play_duel`). `Sim.format_azar` en la salida de `--sim`: gana el jugador (total y por arma), turnos por duelo, balas elegidas por rareza y la primera elección más repetida del rival. Marca "FUERA DE RANGO" fuera de R9.6. Con `--sim 300`, 1200 duelos: poco tiempo.

### Pantallas

- `horca_view.lua`: botón `{ x = 234, y = 320, w = 200, h = 20, label = "[Z] Al azar   Mejor: N" }` junto a "[B] Buscar duelo en directo"; tecla Z.
- `src/ui/azar_view.lua` (nueva), con dos fases:
  - **Sorteo:** los dos pistoleros (figura, nombre, salud, rasgo) a los lados y el arma en el centro (`Select.tile_icon`, nombre). Animación de 0,6 s que cambia los nombres y para; con "Reducir destellos", sin cambios rápidos (aparece y ya). "[Intro] Elegir balas".
  - **Elección:** tarjetas en el centro (x 150 a 490) en dos filas de 6 como mucho, de 52x70, con `Style.rarity_card` y el icono de la bala; columnas de cartuchera a los lados (x 10 a 140 y x 500 a 630) con la base y las elegidas. Titular arriba ("Te toca elegir (2 de 4)" / "Elige el rival..."), descripción de la tarjeta marcada abajo, ayuda "Flechas: mover   Intro: coger   El rival elige primero; tú disparas primero". La elección del rival se anima con los eventos `draft_pick` (0,4 s resaltada y paso a su columna); la entrada se ignora mientras anima (D-013). Al acabar, "[Intro] A cargar".
- Carga y duelo: `load_view` y `duel_view` de siempre; donde hoy dicen "Racha N" dicen "Al azar: racha N". Tras ganar: cartel "Ganas: racha al azar N" e Intro, al sorteo siguiente; tras perder: `final.lua` con la racha al azar y su mejor marca, y "Otra partida" empieza una racha nueva.
- Esc: el diálogo de "¿Abandonar la partida?" de los retos de La Horca; Sí guarda `azar.best` y vuelve a La Horca.
- Capturas: `--azar` (con `--seed`) abre el sorteo; `--keys return,...` avanza y elige (con `wait` para la animación del rival).
