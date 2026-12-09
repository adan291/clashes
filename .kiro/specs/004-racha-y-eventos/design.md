# Diseño técnico: 004 Racha y eventos

## Reglas

- `src/rules/run.lua`: `run.streak` sustituye a `duel_index` como contador; las fases pasan a `load`, `duel`, `event`, `reward`, `over`. El fin fijo de 2 duelos desaparece. Todo azar de la partida (rival, condición, evento, ofertas) sale de `run.rng` en un orden fijo documentado en el archivo.
- `src/rules/opponents.lua` (nuevo): `pick(streak, previous_id, rng)` devuelve el rival (normal o jefe) y su salud escalada.
- `src/rules/conditions.lua` (nuevo): `roll(streak, is_boss, rival, rng)` y ganchos que usa `duel.lua`: `on_start(duel)` (Emboscada), `spins_allowed(duel)` (Mediodía) y `hides_intent` (Tormenta). `duel.lua` recibe la condición en `Duel.new` y solo llama a los ganchos.
- `src/rules/events.lua` (nuevo): `roll(streak, previous, rng)` y una función por evento con sus opciones y `apply(run, elección)`. Valida las elecciones y no cambia nada si no son válidas.
- `src/rules/bullets.lua`: Esquiva (estado `dodge` en el combatiente, consumido por el siguiente impacto en `deal_damage`), Whisky, Lazo (estado `lassoed` en el rival: su siguiente disparo es clic y se gasta la bala). Saloon: `bonus_next_duel = { bullet_id }` aplicado en `Duel.new`.
- `src/data/rivals.lua`: `tiers`, `bosses`, `scaling`. `src/data/run.lua`: probabilidades de condición y evento, tamaño de ofertas.
- `src/save.lua` (nuevo, fuera de `src/rules/` porque usa `love.filesystem`): `load_best()` y `save_best(character, streak)` con tabla serializada a mano y campo de versión. Se prueba con un archivo temporal en la carpeta de guardado.
- `src/rules/bot.lua`: decide en eventos (vendedor: cambia si mejora el valor; diligencia: asalta con salud > 6; saloon: cura con salud < 6; enterrador: quita la peor si hay más de 7) y carga distinto con Mediodía (sin cambio) y Emboscada (sin cambio).
- `src/rules/sim.lua`: rachas completas; estadísticas de R7.

## Presentación

- `src/ui/event_view.lua` (nuevo): una pantalla para los 4 eventos, con la frase, las opciones como tarjetas y "Seguir".
- Condición: icono y frase en `load_view.lua` y en la columna central de `duel_view.lua`; la Tormenta sustituye la intención por "?".
- Racha: "Racha N" junto al título en carga, duelo y recompensa; "JEFE" en grande antes de la carga de un jefe.
- `final.lua`: racha, nueva mejor, rival y mejor bala (de los eventos `damage` del historial).
- `select.lua`: mejor racha bajo cada personaje.

## Pruebas

Racha sin fin y derrota que termina; rival de tramo correcto sin repetir; jefes cada 5; escalado; cada condición (también que la Tormenta no cambia las reglas); cada evento con elecciones válidas e inválidas; balas nuevas; guardado y archivo dañado; determinismo de una racha de 10 duelos; simulación.

## Riesgos

- `run.lua` cambia mucho: las pruebas de la Spec 001 y 002 que asumen 2 duelos se reescriben en la misma tarea.
- Más azar (eventos, condiciones, Lazo): vigilar con la simulación que la racha no dependa solo de la suerte (comparar el bot con un bot aleatorio).
- Muchas pantallas entre duelos: cada una debe poder cerrarse con Espacio.
