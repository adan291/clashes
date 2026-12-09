# Diseño técnico: 007 Calle y saloones

## Pantallas nuevas (`src/ui/`)

- `street_view.lua`: calle, selección de saloon, caminata y puertas (animación en datos), letrero de menú.
- `options_view.lua`: opciones con valores de `src/data/options.lua` (rangos y valores por defecto).
- `polvorin_view.lua`: interior PvE con 5 zonas clicables y teclas 1 a 5.
- `stats_view.lua`, `trophies_view.lua`: pizarra y pared.
- `horca_view.lua`: mesas, muro, ficha y retar.
- `name_view.lua`: pedir nombre.
- `select.lua` pasa a recibir el modo (`pve`, `daily`, `practice`, `pvp`) y salta lo que no aplica (en el desafío del día no se elige nada).

## Reglas y datos

- `src/rules/run.lua`: `Run.new(personaje, arma, semilla, modo)`. En `pvp` sin eventos ni jefes; en `practice` un solo duelo contra el rival dado; en `daily` todo derivado de la semilla.
- `src/rules/daily.lua` (puro): `from_date(año, mes, día)` devuelve semilla, personaje, arma y condición. La fecha la pasa la pantalla.
- `src/rules/matchmaking.lua` (puro): elige las mesas a partir de una lista de fotos y tu racha, sin repetir y con el generador.
- `src/data/townsfolk.lua`: los pistoleros del pueblo.
- `src/photos.lua` (fuera de `src/rules/`, usa `love.filesystem`): `list(filtro)`, `save(foto)`, límite y descarte. Es la pieza que el hito 6 sustituye por la versión en red.
- `src/save.lua`: versión 3 con opciones, nombre, estadísticas, desafío del día y mejor racha PvP; lee y migra la versión 2.
- `src/rules/stats.lua` (ya existe): ampliar con lo de la pizarra.

## Arte

- Fondos de calle e interiores: primero sprites propios con la paleta. Si la captura de la tarea 2 no convence, proponer un pack de fondos western con licencia comercial (pide aprobación).
- Puertas batientes animadas, carteles "Se busca" con el retrato del pistolero (reutiliza `figure.lua` de la Spec 006).

## Pruebas

Migración del guardado, opciones aplicadas, desafío del día igual para la misma fecha y distinto entre fechas, emparejamiento por racha, foto guardada al ganar y límite, racha PvP separada, práctica sin estadísticas, nombre válido e inválido, que las pantallas usan solo `photos.list/save`.

## Riesgos

- El arte de fondos es el mayor coste visual del juego.
- La fecha local permite repetir el desafío cambiando el reloj del equipo: aceptable sin conexión; el servidor del hito 6 dará la fecha.
- La pantalla de selección actual se reorganiza por modo: cuidado con las pruebas de flujo existentes.
