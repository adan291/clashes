# Tareas: 013 Armas con identidad y combos por arma

Estado: borrador, pendiente de aprobación. Requisitos en `requirements.md` y diseño en `design.md`.

Cada tarea termina con:
- `Revolver/tools/check.ps1` en verde.
- `BITACORA.md` y `ESTADO.md` al día.
- El commit propuesto, sin ejecutar.

Si la tarea toca pantalla, lleva captura con `--frames` y `--shot`, mirada antes de darla por buena. Cada tarea que cambia reglas o números sube `rules_version` (D-113). **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.** Las tareas marcadas "pide aprobación" paran y esperan al usuario.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/013-armas-y-combos/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos, design.md y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. Texto del botón de recarga | Auto |
| 3. La Viuda con armas no circulares | Auto |
| 4. Trilladora: reglas | **Opus** |
| 5. Trilladora: rival, bot y pantalla | Auto |
| 6. Combos por arma: reglas, intención y bot | **Opus** |
| 7. Combos por arma: pantalla | Auto |
| 8. Palanca: reglas y bot | **Opus** |
| 9. Palanca: pantalla | Auto |
| 10. Guardar personaje, arma y aspecto | Auto |
| 11. Simulación: informe nuevo | Auto |
| 12. Medida y ajuste | **Opus** |
| 13. Medidas sin decidir: Fuego y curación tras el jefe | Auto |
| 14. Prueba del usuario | **Opus** |
| 15. Eventos que no salen (pide datos) | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [x] 1. Diseño al día
  - `DISENO.md` v0.9:
    - Quitar los "(no hecho)" de lo que la Spec 012 ya hizo.
    - Poner al día la tabla de rivales con `src/data/rivals.lua` (13 rivales, tramos, armas y niveles) y quitar la frase "Ningún rival lleva Esquiva, Whisky ni Lazo".
    - Añadir lo de esta Spec marcado **(no hecho)**.
  - `ROADMAP.md`: fila "3g. Armas con identidad" con esta Spec.
  - `src/data/run.lua`: corregir los comentarios desfasados de la curación y del Enterrador. Solo comentarios, sin tocar números.
  - Comprobación: `check.ps1` (no cambia nada del juego).
  - _Todos_

- [x] 2. Texto del botón de recarga
  - `Duel:reload_cost()` y `Text.reload_button`. `duel_view.lua` deja de usar las frases fijas.
  - Pruebas: un caso por coste (1 turno, N turnos, gratis por rasgo, gratis por Cierre, Recortada con botones largos). La UI no calcula reglas.
  - Comprobación: `check.ps1` y capturas con El Chico y la Trilladora de hoy (debe decir "pierdes 3 turnos") y con La Viuda.
  - _R2_

- [x] 3. La Viuda con armas no circulares
  - `forced_reload_threshold()` devuelve 0 en armas no circulares. Texto del rasgo por arma.
  - Pruebas: con la Carabina y 1 bala por delante no recarga y dispara; con 0, recarga gratis; con el revólver nada cambia; repetición de 200 partidas igual salvo La Viuda con Carabina.
  - Comprobación: `check.ps1`, `--sim 2000` anotado (La Viuda con Carabina: mediana y Cierres con recarga gratis) y captura de la selección con La Viuda y la Carabina.
  - _R5_

- [x] 4. Trilladora: reglas
  - `capacity` 6, `reload_turns` 1, `overheat`, `max_fuses` por arma y `max_hp_mod` -3 provisional.
  - `hot`, `player_wait()`, recarga en turno caliente, recargas gratis en turno caliente y eventos `hot`, `wait` y `reload` con `hot`.
  - Tambor de El Molinero, carga de Hilario Hierro y descarte de fotos que no caben.
  - Registro y repetición con `wait`; `verify.lua` la admite.
  - Pruebas:
    - No dispara en turno caliente; recargar en caliente no cuesta el turno siguiente.
    - Esperar enfría; en turno caliente avanzan quemaduras y mechas, se pierde el escudo y se cobra el suceso.
    - La Viuda con 1 bala en turno caliente recarga gratis y el turno termina.
    - Con 1 mecha encendida no prende otra.
    - El rival con la Trilladora espera o recarga.
    - Determinismo y repetición de 200 partidas.
  - Comprobación: `check.ps1` y `--sim 2000` anotado (todavía sin ajustar).
  - _R1.1 a R1.10, R8_

- [x] 5. Trilladora: rival, bot y pantalla
  - Decisión de turno caliente en `M.rival_action` y `Bot.player_step` (R1.12), y la intención con "Caliente".
  - Pantalla: marca "CALIENTE", botones "Esperar" y "Recargar (usa este turno)", líneas de registro y textos `pro` y `con` de la selección.
  - Pruebas: la intención coincide con lo que hace el rival en turno caliente; cada evento nuevo tiene línea de registro; los textos salen de `text.lua`.
  - Comprobación: `check.ps1` y capturas de `--char chico --weapon gatling` en el turno caliente, de la intención de El Molinero caliente y de la selección.
  - _R1.11, R1.12_

- [x] 6. Combos por arma: reglas, intención y bot
  - `weapons` y `own` en `combos.lua`. `Combos.find` con el arma.
  - Mecha corta en la Trilladora (quemadura de 3 turnos) y en la Recortada (solo en descarga doble). Salto de plata quitado en la Recortada. Cuenta atrás en la Carabina.
  - `Duel:visible` y `Bot.load` con el arma.
  - Pruebas:
    - Prueba de datos del límite de D-141.
    - Cada variante con el arma que la cambia y con otra que no.
    - La Mecha corta de la Recortada con caños por separado no salta.
    - La Cuenta atrás estalla al recargar y no dos veces.
    - La quemadura se fija en 3 y no se suma.
    - Los rivales usan los combos de su arma.
    - Ninguna variante suma daño.
    - Determinismo.
  - Comprobación: `check.ps1` y `--sim 2000` anotado frente a R3.10.
  - _R3.1 a R3.8, R3.10_

- [x] 7. Combos por arma: pantalla
  - Cordón solo para los combos válidos con el arma, textos de las variantes, marca de la Cuenta atrás en la recámara y líneas de registro.
  - Prueba: con la Trilladora y la Recortada la descripción dice su variante; con la Carabina sale la Cuenta atrás.
  - Comprobación: `check.ps1` y capturas de la carga con `--add fuego,dinamita` con revólver, Trilladora y Recortada, y con la Carabina con una Dinamita en la última recámara cargada.
  - _R3.9_

- [x] 8. Palanca: reglas y bot
  - `lever` en la Carabina, `can_lever()` y `player_lever()`, evento `lever` y acción en el registro, la repetición y `verify.lua`. Regla del bot de R4.9.
  - Pruebas:
    - Una por turno; vale también sobre un hueco.
    - La recámara saltada cuenta como hueco para la Plata.
    - Sin balas por delante, la recarga es obligatoria.
    - Con Mediodía se puede.
    - El rival no la usa.
    - Determinismo y repetición.
  - Comprobación: `check.ps1` y `--sim 2000` anotado frente a R4.10.
  - _R4.1, R4.2, R4.4 a R4.7, R4.9_

- [x] 9. Palanca: pantalla
  - Botón "[G] Palanca: saltar X", recámara marcada al saltar y línea de registro. Comprobar en una prueba que G no hace nada más en el duelo ni en la recarga con ningún arma (R4.3).
  - Comprobación: `check.ps1` y captura de `--char tahur --weapon carbine` antes y después de usar la palanca.
  - _R4.3, R4.8_

- [x] 10. Guardar personaje, arma y aspecto
  - Versión nueva de `best.txt` con `last.character`, `last.weapon` y `equipped.<personaje>.<capa>`; migración de la versión anterior. La selección recuerda la última elección y la pantalla de aspectos equipa por personaje.
  - Pruebas: migración desde la versión anterior; archivo dañado ignorado; equipar con La Viuda no cambia El Chico; la selección abre con lo último elegido; un arma bloqueada guardada vuelve al revólver.
  - Comprobación: `check.ps1` y capturas de la selección y de los aspectos con dos personajes distintos.
  - _R6.1_

- [x] 11. Simulación: informe nuevo
  - Secciones de `design.md` ("Simulación"). Sin cambiar reglas ni números.
  - Prueba: con 20 partidas el informe sale sin errores ni divisiones por cero y sus totales cuadran.
  - Comprobación: `check.ps1` y salida de `--sim 2000` en `BITACORA.md`, con la respuesta a R6.2 (¿el giro repite más de 1 de cada 6 veces o es percepción?).
  - _R6.2, R6.4 (solo el informe), R7_

- [x] 12. Medida y ajuste
  - Ajustar solo los datos de R7.2 hasta los objetivos de R7.1, empezando por `max_hp_mod` -3 de la Trilladora, en copias temporales fuera del repositorio, como en la Spec 012. Cada cambio en `DECISIONES.md` con la medida antes y después.
  - Si tras dos rondas la relación de armas sigue por encima de 2, o recargar en caliente sale siempre como lo mejor, parar y proponer (pide aprobación).
  - Comprobación: `check.ps1` y `--sim 2000` final en `BITACORA.md`.
  - _R7_

- [x] 13. Medidas sin decidir: Fuego y curación tras el jefe
  - En copias temporales y sin tocar el repositorio:
    - Fuego que acumula: las variantes A y B de R6.3.
    - Curación completa tras el jefe (R6.4).
  - Tabla en `BITACORA.md` frente al punto de partida: curva, relación de armas, Fuego frente al Plomo, Mecha corta y salud al empezar el duelo tras el jefe. Recomendación para el usuario, sin decidir.
  - Comprobación: `check.ps1` sin cambios (el repositorio no cambia).
  - _R6.3, R6.4_

- [x] 14. Prueba del usuario
  - Ejecutable y guía corta. Tres partidas:
    - Una con la Trilladora.
    - Una con la Carabina y La Viuda.
    - Una con la Recortada y combos.
  - La guía lleva las preguntas del criterio de éxito. Recoger las respuestas en `BITACORA.md` y convertirlas en propuestas (palanca: se queda, se limita o se quita). Sin código.
  - _Criterio de éxito_

- [x] 15. Eventos que no salen (pide datos)
  - Antes de empezar, pedir al usuario los datos que faltan: modo, duelo al que llegó, exe o lovec y personaje.
  - Reproducir con esa combinación (`--seed` y `--keys`, o el bot en ese modo). Si es un fallo: prueba que falle, arreglo y prueba en verde. Si no lo es: explicar en `BITACORA.md` por qué no salió y proponer cómo hacerlo más visible (por ejemplo, la condición en la carga).
  - Comprobación: `check.ps1`.
  - _Pendiente del usuario_

- [x] 16. Ajustes tras la prueba del usuario (añadida el 2026-12-18)
  - Fuego que suma (D-152), curación completa tras el jefe (D-153), variedad de condiciones (D-154) y visibilidad en pantalla (D-155). Hecha con el agente por defecto.
  - Comprobación: `check.ps1` en verde y capturas del turno caliente, el cartel de la condición, el evento y la Carabina.
