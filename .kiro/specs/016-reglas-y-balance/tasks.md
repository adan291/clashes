# Tareas: 016 Reglas y balance

Estado: **aprobadas por el usuario el 2026-12-21** (D-180 a D-188). Requisitos en `requirements.md` y diseño en `design.md`.

Cada tarea termina con:
- `Revolver/tools/check.ps1` en verde.
- Si toca pantalla, captura con `--frames` y `--shot`, leída (abrir el PNG) antes de darla por buena.
- `BITACORA.md` con la entrada de la tarea; `ESTADO.md` solo en lo que deje de ser cierto.
- Si cambia reglas o números: prueba nueva o puesta al día, `rules_version` subido (27 hoy; uno por tarea) y la huella regenerada a propósito (`--golden write`), dicho en `BITACORA.md`.
- El commit propuesto, sin ejecutar.

**Una tarea cada vez, en serie, una sola sesión en el repositorio.** Sin `--sim` largo en las tareas 1 a 7 (basta la medida corta de `check.ps1`); el balance se mide solo en las tareas 8 y 9. Si algo falla dos veces, parar y anotarlo en `ESTADO.md`.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/016-reglas-y-balance/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md (sección "Siguiente sesión"), la tarea, sus requisitos, design.md y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo | Por qué |
| --- | --- | --- |
| 1. Plomo a 3 y Armero +1 | `claude-sonnet-5.5` | Dos números, textos y pruebas que comparan números: trabajo mecánico |
| 2. Saloon con una bala | `claude-opus-5.5` | Seguir una copia de la cartuchera hasta la carga; puede pedir parar y preguntar |
| 3. Contador de disparos, Doble y Plata | `claude-opus-5.5` | Efecto nuevo en el intérprete, previsión, intención y bot |
| 4. Cierre y sus combos | `claude-opus-5.5` | Combos y regla del bot para cargar el Cierre |
| 5. Juana y el Barril | `claude-opus-5.5` | Escudo nuevo en el daño, la recarga, el HUD y las fotos |
| 6. Trilladora con más balas | `claude-opus-5.5` | Campos de arma que tocan `Run.new`, fotos y verificación |
| 7. Línea "Ahora" | `claude-sonnet-5.5` | Solo texto y pantalla |
| 8. Balance: línea base y balas de la Trilladora | `claude-opus-5.5` | Leer la simulación y decidir |
| 9. Rebalanceo y medida final | `claude-opus-5.5` | Criterio de diseño con varias palancas |
| 10. Documentación y cierre | `claude-sonnet-5.5` | Pasar a limpio lo medido |

Revisión: **una sola**, de las tareas 1 a 7 juntas, con `revolver-reviewer` antes de la tarea 8. Solo lee y compara con la Spec; sus hallazgos se arreglan en una tarea de corrección, sin segunda revisión.

Decisiones del usuario que implementan las tareas: Plata B, todas las balas de daño cuentan, base 2, +1 por impacto, tope +4 (tarea 3, D-184); Doble según R4.2 a R4.4 (tarea 3, D-183); Cierre a 1 con Cuenta larga y Traca, sin Cerrojo (tarea 4, D-185); Saloon +3 a una sola copia, con la parada de R3.4 (tarea 2, D-182); Trilladora con `start_extra` y `bandolier_max_mod`, medir 7, 8 y 9 balas (tareas 6 y 8, D-187); el resto de Propuestas, aprobadas (D-188).

## Tareas

### (a) Reglas, datos, textos y pantalla

- [x] 1. Plomo a 3 y Armero +1
  - `src/data/bullets.lua`: Plomo 4 -> 3. `src/data/run.lua`: `events.armero.upgrades` plomo y fogueo 2 -> 1.
  - Textos del Armero según R2.2 en `src/ui/event_view.lua` (regla, tarjetas, ayuda del pago).
  - Pruebas: las que comparan con 4 (o con 4 + 2) leen el dato o pasan al número nuevo; prueba de que el Plomo con la Trilladora hace 2 y con la mejora, 4 en el revólver.
  - Aceptación: `check.ps1` verde; en el duelo el Plomo dice 3 y con la Trilladora 2; captura del Armero leída con el texto del precio entero dentro de la tarjeta. `rules_version` 28.
  - _R1, R2, R11_

- [x] 2. Saloon con una bala
  - Primero, comprobar cómo la carga y la recarga siguen una bala de la cartuchera (R3.4) y anotarlo en `BITACORA.md`. Si no se puede sin cambiar el formato de la carga o de la foto, parar y preguntar.
  - `events.saloon.bonus` 2 -> 3; elección `{ bonus = pos }`; `run.bonus_next_duel` con la copia; el duelo siguiente suma +3 solo a esa recámara (primer impacto); bot.
  - Pantalla: textos de R3 y marca "+3" en la cartuchera del evento, la carga y el tambor del duelo; línea de registro "(+3 Saloon)".
  - Pruebas: con 4 Plomo y el bonus en uno, solo esa recámara hace 6; Esquiva no se puede elegir; el bonus no pasa del duelo siguiente; repetición del registro con la elección nueva.
  - Aceptación: `check.ps1` verde y capturas del Saloon (eligiendo la bala) y de la carga con la marca, leídas. `rules_version` 29.
  - _R3, R11_

- [x] 3. Contador de disparos, Doble y Plata
  - `shots_since_reload` en el combatiente; el efecto `damage` de cualquier bala lo sube 1 por impacto (opción B, sin campo de dato por bala); se pone a 0 al empezar el duelo y al cerrar cualquier recarga (la excepción de la Cuenta larga es de la tarea 4).
  - Plata con `per_shot = 1, max_bonus = 4`; `per_dead` fuera del dato y, si nadie lo usa, del catálogo.
  - Doble: pruebas de R4.2 a R4.4 (Rebote y Saloon al primer impacto, primer turno con una recámara, Lazo a la Doble entera, cadena sin encadenarse consigo misma).
  - `Duel:visible`, `Preview`, intención del rival, valor del bot y textos (R4.5, R5.5).
  - Pruebas: Plata tras Plomo, Doble y Plomo hace 2 +4; tras Rebote y Fuego hace 2 +2; tras Fogueo, Esquiva o Dinamita no suma; un clic no suma; tras recargar vuelve a 2; El Chico con Doble en la recámara 1 cuenta 4; el tope no se pasa; el rival usa la misma regla.
  - Aceptación: `check.ps1` verde; captura del duelo con la Plata mostrando su número y la línea de registro, leída. `rules_version` 30.
  - _R4, R5, R11_

- [x] 4. Cierre y sus combos
  - `bullets.cierre` 2 -> 1. Traca en `src/data/combos.lua` (Dinamita justo antes del Cierre, `effect = "on_reload"`, solo datos) y Cuenta larga (la recarga gratis del Cierre no pone a 0 `shots_since_reload`). Textos en `src/ui/text.lua`, cordón y línea del combo como los de hoy.
  - Bot: Cierre en la última recámara cargada con armas no circulares y, si tiene Dinamita, justo antes.
  - Pruebas: la Traca sale con su pareja y no sale sin ella, en los dos lados, y pierde frente a la Mecha corta en la misma Dinamita; la Plata tras la recarga gratis del Cierre conserva su cuenta y tras una recarga de pago vuelve a 2; la recarga gratis sigue; el Cierre hace 1 también con la Trilladora.
  - Aceptación: `check.ps1` verde; el informe de `--sim` de `check.ps1` da más de 0 recargas gratis del Cierre con la Carabina; captura de la carga de la Carabina con el cordón del combo, leída. `rules_version` 31.
  - _R6, R11_

- [x] 5. Juana y el Barril
  - Dato del rasgo según `design.md`; `barrel` en el combatiente; absorción tras el escudo normal; Punta hueca y Nudo lo ven como escudo; se pierde al cerrar la recarga; eventos `barrel` y `barrel_lost`.
  - Pantalla: "Barril N" en el HUD de los dos lados, registro, texto flotante, aviso en el botón de recarga y texto del rasgo (R7.6).
  - Pruebas: el Barril pasa el inicio de turno; se suma sin tope; se pierde al recargar (de pago y en caliente); absorbe quemadura y mecha; la Esquiva va antes; el Fogueo de Juana hace 1 de daño y su escudo normal se pierde como hoy; una foto de Juana usa la misma regla.
  - Aceptación: `check.ps1` verde; capturas de Juana con Barril en el HUD y del botón de recarga con el aviso, leídas. `rules_version` 32.
  - _R7, R11_

- [x] 6. Trilladora con más balas
  - `start_extra` y `bandolier_max_mod` en `src/data/weapons.lua` (Trilladora: 3 Plomo y +3, provisional hasta la tarea 8), validación, `Run.new` (cartuchera y carga inicial), tope de la cartuchera en recompensa y eventos, `Photos.check` y servidor.
  - Texto de la ficha (R8.5) y comprobación de que cabe en la selección.
  - Pruebas: partida nueva con Trilladora con 8 balas, la 9 vacía y tope 13; con las otras armas, sin cambio; La Horca, el desafío del día y la práctica empiezan igual; una foto con 13 balas y Trilladora se acepta y con revólver se rechaza.
  - Aceptación: `check.ps1` verde; capturas de la selección y de la primera carga con la Trilladora, leídas. `rules_version` 33.
  - _R8.2 a R8.5, R11_

- [x] 7. Línea "Ahora"
  - Frase del disparo armada por recámara en `src/ui/text.lua`, llamada desde `src/ui/duel_view.lua` (R10).
  - Prueba de texto (design.md, R10) y de que "Luego" e "Intención" siguen igual con balas sin mejora.
  - Aceptación: `check.ps1` verde; captura con `--char viuda --upgrade plomo` y la Trilladora, leída, con cada marca junto a su bala. Sin `rules_version`.
  - _R10_

### (b) Balance

- [x] 8. Balance: línea base y balas de la Trilladora
  - R0: `--sim 300` con las tareas 1 a 7 hechas, en `BITACORA.md` (relación de armas, curva R5.2, desbloqueo, tope PvP, R7.1, Plata, Doble y Cierre por aparición, Barril perdido al recargar).
  - Medir `start_extra` con 2, 3 y 4 Plomo (`--sim 300` cada uno); elegir el menor que cumple R8.6 y dejarlo en `weapons.lua`.
  - Aceptación: tabla de las tres medidas en `BITACORA.md`; La Viuda / Trilladora gana el duelo 1 el 85 % o más con el bot y su racha media con el bot aleatorio es 1,0 o más; Trilladora 1,5 veces el revólver o menos. Si ninguno cumple, el más cercano, anotado. `rules_version` 34 si el número cambia de 3.
  - _R8.1, R8.6, R9_

- [x] 9. Rebalanceo y medida final
  - Una palanca cada vez, en el orden de R9.2, con `--sim 300` por ronda y su tabla en `BITACORA.md`.
  - Medida final `--sim 2000`, una vez, copiada en `BITACORA.md`.
  - Aceptación: relación de armas 2 o menos; tope PvP 10 % o menos; curva R5.2 y desbloqueo de la Trilladora (10-25 %) dentro, o fuera con su número y el motivo en `BITACORA.md`; ninguna bala por encima de 2 veces el Plomo por aparición, o anotada. `rules_version` subido si cambia algún número; huella regenerada.
  - _R9_

### (c) Documentación

- [x] 10. Documentación y cierre
  - `DECISIONES.md`: las decisiones de la aprobación ya están en D-180 a D-188 (se comprueba que cuadran con lo construido). Desde D-189: cómo se construyó cada regla si la tarea lo cambió respecto al diseño, el número de balas de la Trilladora y los números finales del balance, con la medida final.
  - `DISENO.md`: la sección "Spec 016" pasa de **(no hecho)** a hecho y las tablas de balas, personajes, eventos y armas se ponen al día con los números finales.
  - `ESTADO.md`: "Siguiente sesión" con lo que queda fuera de rango (pendiente del usuario) y la Spec 017 como siguiente; solo lo que deje de ser cierto.
  - `BITACORA.md`: entrada de cierre. Commit propuesto de la Spec entera, sin ejecutar.
  - Aceptación: `check.ps1` verde; las referencias D-180 en adelante cuadran con `requirements.md` y `design.md`.
  - _Todos_
### (d) Cierre (aprobado por el usuario tras la medida final)
- [x] 11. Saloon, copia concreta
  - El +3 sigue a la copia de la bala marcada en la cartuchera, en la carga y en el tambor del duelo siguiente; la marca "+3" se ve donde esté esa copia. La cartuchera guarda `mark` (posición de la copia; se mantiene al quitar o cambiar balas y viaja en `to_data`), la carga guarda la recámara de esa copia (`Loadout:marked_slot`, `set_marked_slot`) y la acción de carga lleva `mark`; sin el campo (fotos y repeticiones viejas) vale la primera recámara con esa bala, como antes.
  - Pruebas: la marca de la cartuchera, el Saloon con dos Plomo, la carga y el duelo; la pantalla de carga mueve el +3 con la copia. `rules_version` 35.
  - AceptaciÃ³n: `check.ps1` verde; capturas del Saloon con la copia marcada y de la carga con "+3" sobre ella, leídas.
  - _R3.2, R3.4_
- [x] 12. La Viuda con armas de ráfaga (propuesta 1 de D-193)
  - Su recarga gratis obligatoria por umbral salta cuando le quedan menos balas vivas que el `shots_per_fire` del arma (con 0 sigue siendo obligatoria). Con las demás armas, igual que hoy.
  - Objetivo (lo mide el paso siguiente con `--sim`): La Viuda con Trilladora gana el duelo 1 al menos el 85 % y baja la relación de armas (hoy 3,00, máx. 2). `rules_version` 36.
  - _D-193_
- [x] 13. `unlock_streak` de la Trilladora de 10 a 9
  - Solo el dato en `src/data/weapons.lua`. Objetivo (lo mide el paso siguiente): desbloqueo entre el 10 y el 25 %.
  - _R9_
- [x] 14. Dinamita (cumplida salvo la Trilladora, 2,14 > 2, aceptada en D-206)
  - Bajar el daño de su mecha hasta como mucho 2 veces el Plomo por aparición (R3.9, hoy 2,91), con el número decidido midiendo con `--sim 300`. Subir `rules_version` y regenerar la huella.
  - Hecho: mecha de 8 a 6 (D-194), `rules_version` 37. Con `--sim 2000`: 1,97 / 1,86 / 1,42 / 2,14 veces el Plomo (revólver, Recortada, Carabina, Trilladora); la Trilladora queda fuera por su punta fina (con 5 cumpliría, pero hunde el final de la curva). En el mismo paso se corrigió la tarea 12, implementada al revés (D-195).
  - _R3.9_