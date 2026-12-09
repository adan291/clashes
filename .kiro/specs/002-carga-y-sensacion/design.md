# Diseño técnico: 002 Carga y sensación

## Reglas

- `src/rules/bandolier.lua` (cartuchera): `new(lista)`, `add(id)` con tope, `remove(i)`, `count(id)`, `list()`, `to_data()` / `from_data(t)`. Lista ordenada de ids; sin estado de duelo.
- `src/rules/loadout.lua` (carga): `new(cartuchera, previa)`, `place(slot, id)`, `clear(slot)`, `is_valid()`, `bullets()` (lista de 6 con `false` para vacía), `left_out()`. La validación compara recuentos con la cartuchera.
- `src/rules/run.lua`: nueva fase `"load"` antes de cada duelo. `run:loadout()` devuelve la carga editable; `run:close_and_spin()` valida, guarda la carga para el siguiente duelo y crea el duelo (el giro inicial ya lo hace `Duel.new`). La recompensa pasa a `choose_reward(id, discard_index_or_nil)`. `run:to_data()` reúne personaje, cartuchera y carga (R1.4).
- `src/data/characters.lua`: añadir `bandolier` (cartuchera inicial); `bullets` pasa a ser la carga inicial.
- `src/data/run.lua`: `bandolier_max = 10`.
- `src/rules/bot.lua`: `bot.load(cartuchera, personaje)` y reparto de recompensa a la cartuchera.

`Duel` no cambia.

## Presentación

- `src/ui/canvas.lua`: lienzo 640x360, `setDefaultFilter("nearest","nearest")`, escala entera centrada, conversión de coordenadas del ratón al lienzo. `main.lua` dibuja la pantalla activa dentro del lienzo.
- `src/data/palette.lua`: colores con nombre (papel, tinta, sello, sombra y uno por bala). `style.lua` y `duel_view.lua` dejan de definir colores propios.
- `src/ui/sprites.lua`: sprites como rejillas de texto (cada carácter, un color de la paleta) convertidos a `ImageData` una vez al cargar. Cartucho por bala, tambor y recámara, iconos de efecto, puntero.
- `src/ui/load_view.lua`: pantalla de carga con arrastre. Teclado: 1-9/0 eligen bala de la cartuchera, luego 1-6 la recámara; Retroceso vacía la recámara seleccionada.
- Ruleta: `anim.lua` ya tiene giro con vuelta completa. Se cambia la curva a frenado (ease-out) y se emite un subevento de presentación por recámara que pasa (para el clic), sin tocar las reglas.
- `src/ui/sfx.lua`: si existe `assets/sfx/<nombre>.ogg` se carga con `love.audio.newSource(..., "static")`; si no, la síntesis actual.
- `Revolver/assets/`: `fonts/`, `sfx/`, `LICENSES.md` (origen, autor, licencia, fecha de descarga de cada archivo).

## Candidatos de assets (a confirmar en la tarea correspondiente)

- Sonido: "Firearms Sound Effects Pack" de riclmbr en itch.io (dice CC0) y packs de interfaz de Kenney (CC0). Antes de copiar: leer la licencia completa y guardarla.
- Fuentes (D-021): Monogram (datagoblin) para texto de juego e interfaz; Silkscreen (Jason Kottke) para títulos, nombres y victoria o derrota. `src/ui/fonts.lua` las carga una vez con nombres por uso (`body`, `small`, `title`, `name`, `banner`), a tamaños múltiplos del nativo.

## Pruebas

Reglas de cartuchera, carga, recompensa con cartuchera llena, ida y vuelta de `to_data`, determinismo con carga. Presentación: conversión de coordenadas del lienzo y que la paleta no tenga colores sueltos (búsqueda de `setColor(` con números en `src/ui/`). Capturas de cada pantalla revisadas.

## Riesgos

- Pasar a 640x360 obliga a rehacer la disposición de todas las pantallas: es el trabajo más grande de la Spec.
- El texto a baja resolución puede costar de leer: la fuente se elige comprobando tildes, ñ y tamaño en captura.
- El arrastre con ratón no se puede probar del todo sin persona: la lógica de soltar se prueba con coordenadas simuladas.
