# Diseño técnico: 003 Recarga y personajes

## Reglas

- `src/data/weapons.lua` (nuevo): `revolver = { capacity = 6, spin_on_start = true, spin_on_reload = true, voluntary_spins = 2, reload_turns = 1 }`. `Duel.new` recibe el arma (por defecto el revólver). Desaparecen `Duel.SPINS_PER_DUEL` y los usos de `Cylinder.SIZE` como constante global: el tambor se crea con la capacidad del arma.
- `src/rules/cylinder.lua`: cada recámara guarda `{ bullet, spent }`. `fire_advance()` marca `spent` al final del disparo completo (lo decide `duel.lua`, no la bala). `live_count()` cuenta balas sin gastar. `reload(lista)` sustituye el contenido y limpia `spent`.
- `src/rules/bullets.lua`: una recámara gastada se trata como vacía (`nil`). Plata recibe en `ctx` el número de vacías y gastadas y aplica el tope de `src/data/bullets.lua`.
- `src/rules/duel.lua`:
  - Nueva fase `"reload"` del jugador. `player_reload_start()` (voluntaria, o forzada al empezar turno si `live_count() == 0`) devuelve la carga editable (reutiliza `loadout.lua` con la cartuchera); `player_reload_close(carga)` valida (al menos una bala), emite `reload` y el giro (`spin` o `spin_options` de El Tahúr) y termina el turno, salvo La Viuda en recarga obligatoria, que sigue en fase `"player"`.
  - `can_reload()`: falso para La Viuda; en recarga obligatoria, `can_fire()` y `can_spin()` son falsos.
  - Rival: al empezar su turno, si `live_count() == 0`, emite `reload` y `spin` y no dispara. `visible("rival")` devuelve `"reload"` como intención cuando corresponde y `nil` (desconocida) después.
  - Rasgos: `double_first_slot` sin cambios; `choose_spin` en todos los giros; `free_forced_reload` (La Viuda); `chain_bonus` (El Predicador) guarda el id de la última bala disparada en el combatiente y emite `trait` cuando suma.
- `src/rules/run.lua`: la última carga cerrada (inicial o de recarga) es la carga previa del duelo siguiente.
- `src/rules/bot.lua`: `bot.want_reload(duel)` (sin balas, o la actual no haría daño por el escudo del rival y queda más de una bala útil en la cartuchera) y carga con la regla de la Spec 002. El Tahúr elige el giro con la mejor bala viva.
- `src/rules/sim.lua`: añade duración media del duelo, recargas por duelo y mayor daño en un disparo.

## Presentación

- `duel_view.lua`: recámara gastada con sprite de casquillo oscuro (`sprites.lua`); contador de balas; botón Recargar (R) y Girar (G); cartel "SIN BALAS: RECARGA" un momento antes de abrir la recarga; intención del rival con icono de recarga.
- `load_view.lua`: modo recarga con un panel lateral del rival (salud, escudo, mechas, intención). Espacio cierra sin cambios.
- `text.lua`: líneas para `reload`, recarga obligatoria y rasgos nuevos.
- `select.lua`: 4 tarjetas en 640x360 (rejilla 2x2 o fila de 4 estrechas, decidir con captura).

## Pruebas

Gasto (incluidos Doble y El Chico), clic en gastada, Plata con tope, recarga voluntaria y obligatoria, validación sin cambiar estado ni generador, giro tras recargar sin gastar giros, rasgos de los 4 personajes, recarga e intención del rival, arma de prueba de 4 recámaras, determinismo con recargas, simulación con los campos nuevos.

## Riesgos

- `duel.lua` es el núcleo: la tarea 2 (arma como datos) se hace sin cambiar comportamiento, con todas las pruebas existentes en verde, antes de tocar reglas.
- La recarga abre una pantalla a mitad de duelo: hay que conservar la cola de animación y el estado mostrado al volver.
- Duelos más largos por los turnos de recarga: vigilar con la simulación.
