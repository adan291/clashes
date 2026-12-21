# Tareas: 017 Armería y Horca aleatoria

Estado: **aprobadas por delegación del usuario el 2026-12-21** (D-196 a D-205). Requisitos en `requirements.md` y diseño en `design.md`. Se implementan sin parar a preguntar; solo se para si algo contradice `DISENO.md` o pide una dependencia, un asset o una licencia nuevos.

Cada tarea termina con:
- `Revolver/tools/check.ps1` en verde.
- Si toca pantalla, las capturas que dice la tarea con `--frames` y `--shot`, leídas (abrir el PNG) antes de darlas por buenas. Las capturas usan siempre `--savefile` con un archivo de prueba para no tocar el guardado real.
- `BITACORA.md` con la entrada de la tarea; `ESTADO.md` solo en lo que deje de ser cierto.
- Si cambia reglas: prueba nueva o puesta al día, `rules_version` subido y la huella regenerada a propósito (`--golden write`), dicho en `BITACORA.md`.
- El commit propuesto, sin ejecutar.

**Una tarea cada vez, en serie.** Cada bloque lo implementa un paso distinto. El bloque Horca aleatoria necesita la tarea A1 hecha (guardado y `src/rules/armeria.lua`). Sin `--sim` largo: si hay que medir, `--sim 300`. Si algo falla dos veces, parar y anotarlo en `ESTADO.md`. La prueba del usuario jugando va al final de todo, no entre tareas.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/017-armeria-y-horca-aleatoria/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md (sección "Siguiente sesión"), la tarea, sus requisitos, design.md y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo | Por qué |
| --- | --- | --- |
| A1. Lo visto y el guardado versión 5 | `claude-opus-5.5` | Migración de guardados (perder el progreso es el peor fallo) y enganches en `Run` y la sesión sin cambiar ninguna partida |
| A2. Pantalla de la Armería y entrada en la calle | `claude-sonnet-5.5` | Pantalla que lee datos y reglas ya hechos; trabajo de dibujo y texto con capturas |
| B1. Sorteo y elección por turnos | `claude-sonnet-5.5` | Módulo puro pequeño con reglas cerradas en `design.md` y pruebas directas |
| B2. Racha al azar, modo de partida, simulación y medida | `claude-opus-5.5` | Modo nuevo de `Run`, rival armado como foto, repetición, huella y leer la simulación |
| B3. Pantallas del modo al azar y documentación | `claude-sonnet-5.5` | Pantallas sobre reglas hechas, capturas y pasar a limpio |

Revisión: **una sola**, de los dos bloques juntos, al terminar B3, con `revolver-reviewer`. Solo lee y compara con la Spec; sus hallazgos se arreglan en una tarea de corrección, sin segunda revisión.

## Armería

- [x] A1. Lo visto y el guardado versión 5
  - `src/data/armeria.lua` (nuevo) y `src/rules/armeria.lua` (nuevo, puro) según `design.md`: conjuntos de lo visto, `start`, `note_bullets`, `note_weapon`, `note_events`, `note_loadout`, `derive` (Cuenta larga), `entries`, `count`, `merge`.
  - Combos montados en la carga: usar la función de reglas que decide el cordón; si solo existe en `load_view`, pasarla a `src/rules/combos.lua` sin cambiar lo que dibuja.
  - `src/rules/run.lua`: `run.seen` en `Run.new`, `close_and_spin` (armas de los dos lados y carga), `finish_duel` (historial), ofertas de recompensa, vendedor y diligencia, y cambios de la cartuchera. Fuera de `to_data`, foto y registro.
  - `src/save.lua`: versión 5 con `seenbullet.`, `seenweapon.`, `seencombo.` y `azar.best`; lectura de las versiones 1 a 4 con la migración de R4.3; ids desconocidos con formato válido se conservan (R4.4).
  - `src/session.lua`: une y guarda lo visto en los puntos de guardado de hoy, en la práctica y al abandonar (con el historial del duelo a medias).
  - Pruebas (`tests/test_armeria_visto.lua` y `tests/test_save.lua`):
    - partida nueva: Plomo, Fogueo y revólver vistos, nada más;
    - una oferta marca sus balas; una bala que dispara el rival queda vista; un clic de hueco o de Lazo no marca nada;
    - un evento `combo` del rival marca el combo; cerrar una carga del revólver con Fuego justo antes de Dinamita marca la Mecha corta; Plata antes de un hueco en la Recortada no marca el Salto de plata (está quitado con esa arma);
    - la Cuenta larga aparece al ver Cierre y Plata;
    - el arma del rival (La Riflera, Carabina) queda vista al empezar el duelo;
    - la práctica apunta lo visto y no guarda nada más;
    - abandonar a medias guarda lo visto del duelo;
    - guardado: versión 5 de ida y vuelta; un `best.txt` de versión 4 con partidas se lee entero y migra con todo visto salvo las armas bloqueadas, sus balas y sus combos propios; uno de versión 4 sin partidas migra solo a `start_seen`; `seenbullet.bala_vieja=1` no invalida el archivo; una línea rota sí, como hoy;
    - no se repite ningún id entre las tres listas de la Armería;
    - la huella de `tests/golden` no cambia y `run:to_data()` es igual que antes.
  - Aceptación: `check.ps1` verde, huella igual, sin `rules_version`. Sin pantalla: sin captura.
  - _R2, R4, R12.4_

- [x] A2. Pantalla de la Armería y entrada en la calle
  - `src/ui/armeria_view.lua` (nueva): pestañas, rejilla, ficha, tapado y teclas (R3, R5). Textos en `src/ui/text.lua`. Lee lo guardado con `Save.load_progress().seen` y las listas con `Armeria.entries`.
  - `src/ui/street_view.lua`: entrada "[R] Armería" entre Aspectos y Créditos; el letrero crece una fila. Si R ya hace algo en la calle, otra letra libre, anotada.
  - `main.lua`: `--armeria` y `--seen id,id,...` (solo capturas, sin guardar).
  - Pruebas (`tests/test_armeria_pantalla.lua`):
    - las pestañas salen de los datos (15, 4 y 6 entradas hoy) y su cuenta dice "Balas: N de 15";
    - una entrada tapada no deja ver su nombre, rareza ni descripción en ninguna línea de la ficha;
    - en la ficha de un combo visto, la línea de un arma no vista dice "Con un arma que no has visto" sin el efecto; la de una bala de arma con el arma no vista no nombra el arma; la lista de combos de una bala cuenta los no descubiertos;
    - 1, 2, 3, Q, E y las flechas cambian lo marcado; Retroceso y Esc vuelven a la calle;
    - el letrero tiene 5 entradas, cada una dentro del letrero, y no pisa la zona de clic de las fachadas.
  - DISENO al terminar el bloque: sección "Spec 017" con la Armería (hecha), "Flujo de pantallas" (letrero con Armería), guardado versión 5 y la línea de la práctica ("no guarda nada salvo lo visto en la Armería").
  - Capturas, leídas (carpeta `.agents/tasks/spec-017/A2/`; `--savefile armeria_captura.txt`, que no existe, para partir de cero):
    1. `--armeria --frames 30 --shot armeria_tapada.png`: pestaña Balas con solo Plomo y Fogueo vistos y el resto tapado.
    2. `--armeria --seen rebote,doble,fuego,dinamita,plata,punta_hueca,lazo,carbine,mecha_corta,salto_plata` y las flechas hasta la Plata: fichas vistas y tapadas mezcladas, "1 combo sin descubrir" (la Cuenta larga) en la ficha de la Plata.
    3. La misma con `--keys 2`: Armas con el revólver y la Carabina vistos y la Recortada y la Trilladora tapadas.
    4. La misma con `--keys 3`: Combos con la Mecha corta marcada y sus líneas de la Trilladora y la Recortada tapadas ("Con un arma que no has visto"), y la Cuenta atrás tapada.
    5. La calle con el letrero de 5 entradas, sin `--armeria`.
  - Aceptación: `check.ps1` verde; las 5 capturas leídas, con todo el texto dentro de su caja. Sin `rules_version`.
  - _R1, R3, R5_

## Horca aleatoria

- [x] B1. Sorteo y elección por turnos
  - `src/data/azar.lua` (nuevo) con su validación en `src/rules/validate.lua`.
  - `src/rules/draft.lua` (nuevo, puro): `Draft.roll`, `Draft.new`, `draft:pick` y sus eventos `draft_pick` y `draft_done` (design.md).
  - `src/rules/bot.lua`: `Bot.draft_pick` con los valores de la recompensa del bot.
  - Pruebas (`tests/test_azar_draft.lua`):
    - número de balas que salen con cada arma según la tabla de R8.3, leído de los datos (no escrito en la prueba por arma);
    - solo salen balas con rareza del grupo de la recompensa y la bala del arma sorteada (nunca Plomo, Fogueo ni la bala de otra arma); como mucho 2 copias;
    - con 20 000 tiradas sueltas (sin el tope de copias), el reparto por rareza queda a menos de 2 puntos de lo esperado con los pesos (64,5 / 19,4 / 12,9 / 3,2 %);
    - la lista sale ordenada por rareza y por `reward_pool`;
    - misma semilla, misma lista; otra semilla, otra lista;
    - elige primero el lado de `first_pick`; los turnos alternan; cada lado acaba con su número; `draft_done` al coger la última;
    - una elección fuera de turno, de una bala cogida o fuera de la lista se rechaza sin cambiar nada;
    - `Bot.draft_pick` coge la de más valor y, en empate, la de menor índice; con los mismos datos, siempre la misma.
  - Aceptación: `check.ps1` verde. Sin cambio en los modos de hoy (huella igual). Sin pantalla. Sin `rules_version` (el modo aún no existe; lo sube B2).
  - _R7.4, R8, R9.1 a R9.5_

- [x] B2. Racha al azar, modo de partida, simulación y medida
  - `src/rules/azar.lua` (nuevo, puro): sorteo de personajes y arma en el orden de `design.md`, elección con el rival al bot, `start_duel`, `finish`, registro y `Azar.replay`. Apunta en lo visto las balas que salen (A1).
  - `src/rules/run.lua`: modo `"azar"` (cartuchera de `extra`, carga propuesta, rival como foto en memoria con `Opponents.from_photo`, sin condición, suceso, evento ni recompensa, `run.records = false`, un solo duelo).
  - `src/rules/replay.lua` y `src/data/versions.lua`: acción `pick`; `rules_version` 37 -> 38. La huella de los modos de hoy no cambia; se añade un caso del modo al azar con semilla fija y se regenera a propósito.
  - `src/rules/sim.lua` y `main.lua`: `Sim.run_azar` y `Sim.format_azar` en la salida de `--sim` (design.md).
  - Pruebas (`tests/test_azar_run.lua`):
    - personajes distintos y de `Characters.order`; El Predicador nunca;
    - el arma es la misma para los dos y puede salir una bloqueada;
    - cartuchera de cada lado = base + elegidas; salud = personaje + `max_hp_mod` del arma; con la Trilladora no se suman sus `start_extra`;
    - el rival tiene el rasgo de su personaje y carga con `Bot.load`;
    - ni condición, ni suceso, ni evento, ni recompensa, y el generador de la racha saca los mismos números haya o no haya esas cosas en otros modos;
    - ganar sube la racha y sortea otra vez; perder termina; `azar.best` se guarda con la racha y no toca `pvp.best`, `best.<personaje>`, estadísticas, desbloqueos ni `photos.txt`;
    - misma semilla y mismas acciones dan la misma racha con `Azar.replay`;
    - con el bot en los dos lados, 200 duelos por arma terminan todos.
  - Medida: `--sim 300` y comprobar R9.6 (el lado del jugador gana el 50-60 % en total y el 45-65 % con cada arma). Si no entra, una palanca cada vez en el orden de R9.6, una ronda `--sim 300` por cambio y su tabla en `BITACORA.md`; dos rondas sin acercarse y se deja documentado. Si cambia un número, decisión nueva en `DECISIONES.md` como "Aprobada por delegación del usuario".
  - Aceptación: `check.ps1` verde con la huella regenerada a propósito; salida de `Sim.format_azar` en `BITACORA.md`. Sin pantalla: sin captura.
  - _R6, R7, R9.6, R10, R12_

- [x] B3. Pantallas del modo al azar y documentación
  - `src/ui/horca_view.lua`: botón "[Z] Al azar   Mejor: N" y tecla Z (R11.1).
  - `src/ui/azar_view.lua` (nueva): fase de sorteo y fase de elección por turnos (R11.2, R11.3), con la entrada parada mientras anima la elección del rival.
  - `load_view`, `duel_view` y `final`: "Al azar: racha N", cartel de victoria con Intro al sorteo siguiente y final con la mejor marca (R11.4). Esc con el diálogo de los retos de La Horca (R10.3).
  - `main.lua`: `--azar` (con `--seed`, y `--weapon` para forzar el arma solo en capturas).
  - Pruebas (`tests/test_azar_pantalla.lua`):
    - el botón está dentro de la pantalla y no pisa "[B] Buscar duelo en directo"; Z abre el sorteo;
    - el titular dice "Te toca elegir (N de M)" en tu turno y "Elige el rival..." en el suyo; mientras anima, Intro no coge nada;
    - tras la última elección, Intro abre la carga con la cartuchera de base y elegidas;
    - Esc en la elección y en el duelo abre "¿Abandonar la partida?"; Sí guarda `azar.best` y vuelve a La Horca;
    - el final del modo muestra la racha al azar y no la racha PvP.
  - Documentación: `DISENO.md` (La Horca con el modo al azar, tabla de modos con `azar`, sección "Spec 017" con lo construido y la medida de B2), `ESTADO.md` ("Siguiente sesión": Spec 017 hecha y la prueba del usuario al final, con el exe rehecho por `tools\build.ps1`) y `BITACORA.md`.
  - Capturas, leídas (carpeta `.agents/tasks/spec-017/B3/`, `--savefile azar_captura.txt`):
    1. La Horca con el botón "[Z] Al azar" (abrir La Horca desde la calle con `--keys`, o un flag de captura si hace falta, anotado).
    2. `--azar --seed 3 --frames 60`: sorteo con los dos pistoleros y el arma.
    3. `--azar --seed 3 --keys return,wait,right,return,wait`: elección por turnos a medias, con elecciones de los dos lados en sus columnas y el titular del turno.
    4. `--azar --seed 3 --weapon gatling --keys return,wait`: las 12 tarjetas de la Trilladora sin solaparse.
    5. La carga del modo al azar con "Al azar: racha 0" y la cartuchera de base y elegidas.
    6. El final de una racha al azar con su mejor marca.
  - Aceptación: `check.ps1` verde; las 6 capturas leídas, con todo el texto dentro de su caja. Sin `rules_version` (lo subió B2).
  - _R10.3, R11_
