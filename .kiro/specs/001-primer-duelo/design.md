# Diseño técnico: 001 Primer duelo

## Archivos

```
Revolver/
  conf.lua              ventana 1280x720, identidad "revolver"; en --test/--sim sin ventana; gancho de error que sale con 1
  main.lua              lee argumentos: --test, --sim N, --frames N --shot F; si no, el juego
  src/rules/rng.lua     envoltorio del generador con semilla (random(n), estado)
  src/rules/cylinder.lua  new(balas), current(), peek(n), fire_advance(), spin(rng)
  src/rules/bullets.lua   resolve(id, ctx) -> eventos; una función por bala
  src/rules/duel.lua    new(jugador, rival, seed), player_spin(), player_fire(), rival_turn(), estado, eventos
  src/rules/run.lua     estado de la partida: personaje, duelo actual, recompensa, fin
  src/rules/bot.lua     decisión del bot (girar o disparar) para la simulación
  src/data/bullets.lua  números de cada bala
  src/data/characters.lua, src/data/rivals.lua
  src/ui/screens.lua    pila de pantallas mínima (skill love2d-core, references/state-stack.md)
  src/ui/select.lua, duel_view.lua, reward.lua, final.lua
  src/ui/anim.lua       cola que reproduce eventos con tiempos y efectos
  src/ui/sfx.lua        sonidos generados con love.sound.newSoundData
  tests/run.lua         descubre tests/test_*.lua, ejecuta funciones test_*, cuenta fallos
  tests/test_*.lua
  tools/check.ps1
```

## Flujo de datos

La UI llama a `duel.player_fire()`; las reglas aplican el resultado completo y devuelven eventos (`{type="fire", who, slot, bullet}`, `{type="damage", target, amount, absorbed}`, `{type="shield"}`, `{type="burn"}`, `{type="fuse"}`, `{type="click"}`, `{type="win"}`). `anim.lua` los encola y los muestra en orden. La entrada se bloquea mientras hay animaciones pendientes. El estado que dibuja la UI es el de las reglas al terminar la cola (las barras se interpolan).

## Estado de un combatiente

`{name, hp, max_hp, shield, burn_turns, fuses = {turnos}, next_bonus, cylinder, trait}`. Los rasgos de personaje son ganchos explícitos en `duel.lua` (`double_first_slot`, `choose_spin`), no un sistema genérico.

## Tahúr

`player_spin()` con el rasgo `choose_spin` devuelve dos candidatos; `player_choose_spin(i)` confirma. Gasta un solo giro.

## Pruebas

Reglas: unitarias por bala, tambor, inicio de turno, fin de duelo, rasgos, determinismo (misma semilla, mismos eventos) y recompensa. UI: arranque con `--frames` y captura revisada a mano. Simulación: 1000 partidas sin errores.

## Riesgos

- El sonido generado puede sonar pobre: aceptable para validar, se sustituye en el hito 4.
- La cola de animación puede desincronizarse de la entrada: se bloquea la entrada hasta vaciarla y se prueba con `--frames`.
