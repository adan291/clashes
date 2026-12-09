# Diseño técnico: 006 Pistoleros, armas y música

## Pistoleros

- `src/data/figures.lua`: silueta base (tamaño provisional 32x48 en el lienzo de 640x360), capas por defecto de cada personaje y rival, y catálogo de capas (`hats`, `outfits`, `faces`, `weapons`), cada una con su rejilla o referencia a sprite.
- `src/ui/figure.lua`: compone las capas en un `Canvas` por pistolero (una vez, al cambiar de aspecto) y dibuja con pose y desplazamiento. Poses: `idle`, `fire`, `hurt`, `reload`, `dead`, `win`, con 2 a 4 fotogramas cada una.
- `anim.lua`: al reproducir `fire`, `damage`, `reload`, `win` pone la pose del pistolero correspondiente durante el paso. Sin estado de reglas nuevo.
- Disposición del duelo: cada pistolero de pie junto a su tambor, mirándose. Hay que reajustar `duel_view.lua` para hacer sitio; el tambor puede encoger un poco si la captura sigue siendo legible.

## Candidatos de arte por si los sprites propios no convencen (tarea 2)

Todos por verificar leyendo la licencia completa antes de copiar nada:
- "Free Cowboy Character Sprites Pixel Art" (craftpix.net, freebie): 3 vaqueros animados. Licencia de craftpix a revisar.
- "Cowboy (Animated Pixel Art)" de SamuelLee (itch.io): su página permite uso comercial.
- "Free CC0 2D & Pixel Character Sprite Sheets" de spritecanvas (itch.io): CC0, no específicamente western.
Riesgo de un pack: sus personajes no comparten silueta con capas intercambiables, así que los aspectos serían recolores, no piezas.

## Armas

- `src/data/weapons.lua`: añade `shotgun`, `carbine`, `gatling` con `capacity`, `circular`, `shots_per_fire`, `can_fire_all`, `voluntary_spins`, `spin_on_start`, `spin_on_reload`, `reload_turns`, `max_hp_mod`, `layout = "circle" | "row"`, y `unlock_streak`.
- `cylinder.lua`: si `circular == false`, el puntero no vuelve de la última a la primera; `live_ahead()` cuenta balas por delante, y sin balas por delante la recarga es obligatoria.
- `duel.lua`: `player_fire(n)` con `n` recámaras (1 por defecto; 2 en la recortada si `can_fire_all`); `shots_per_fire` en la trilladora; `reload_turns > 1` bloquea al recargador ese número de turnos (el rival dispara cada uno). Los rasgos de personaje se aplican por recámara resuelta (El Chico: la recámara 1; El Predicador: cadena entre resoluciones).
- `run.lua`: la partida guarda `weapon_id`; `Run.new(personaje, arma, semilla)`. `to_data()` incluye el arma (fantasmas, hito 4).
- `bot.lua` y `sim.lua`: arma como dimensión del informe.
- `load_view.lua` y `duel_view.lua`: tambor en círculo o en fila según `layout`.

## Aspectos y guardado

- `src/data/cosmetics.lua`: aspectos con `id`, capa, sprite y condición de desbloqueo (`{ type = "streak", value = 5 }`, `{ type = "boss" }`, `{ type = "win_with", character = "viuda" }`).
- `src/rules/unlocks.lua` (puro): recibe el progreso guardado y el resultado de una partida y devuelve lo nuevo desbloqueado.
- `src/save.lua`: formato versión 2 con `best.<id>`, `unlocked.<id>`, `equipped.<capa>`, `mute_music`, `mute_sfx`; lee la versión 1 y la migra.
- `src/ui/cosmetics_view.lua`: pantalla de aspectos (desde la selección con la tecla A).

## Música

- `src/data/music.lua`: pista por pantalla, volumen y duración del fundido.
- `src/ui/music.lua`: `love.audio.newSource(ruta, "stream")` en bucle, fundido entre pistas, silencio con M. `Screens` avisa de la pantalla activa.
- Candidatos por verificar (licencia completa antes de copiar): pistas western de OpenGameArt como "Lasso Lady (seamless loop)" y packs de bucles en dominio público. Se presentan al usuario para escucharlos antes de integrarlos.

## Pruebas

Composición de capas (todas las combinaciones cargan y tienen el tamaño base), pose por evento, reglas de cada arma (no circular, dos caños, tres por disparo, recarga de 2 turnos, salud máxima), determinismo con cada arma, desbloqueos, migración del guardado, que ninguna regla lee cosméticos, música: cada pantalla tiene pista válida en datos.

## Riesgos

- Las armas cambian el núcleo del duelo: se hacen después de los pistoleros y con Opus.
- La pantalla del duelo va justa de espacio a 640x360: los pistoleros obligan a reordenarla.
- La calidad del arte propio puede no convencer: por eso la tarea 2 es solo un pistolero, y se decide antes de dibujar el resto.
- Las pistas libres de licencia pueden no encajar en estilo: el usuario las escucha antes.
