# Tareas: 003 Recarga y personajes

Estado: aprobada por el usuario (2026-12-08). Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). Las tareas con pantalla incluyen revisar la captura. **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.**

Antes de la tarea 1: cerrar la Spec 002 (prueba del usuario de la tarea 10 y decisión sobre la tarea 14) y hacer commit de lo pendiente.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/003-recarga-y-personajes/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. Arma como datos | **Opus** |
| 3. Gasto de balas | **Opus** |
| 4. Recarga del jugador | **Opus** |
| 5. Recarga del rival | Auto |
| 6. Cargas llenas y rasgos existentes | Auto |
| 7. La Viuda y El Predicador | Auto |
| 8. Bot y equilibrio | Auto |
| 9. Duelo: gastadas, contador y botones | **Opus** |
| 10. Pantalla de recarga | **Opus** |
| 11. Selección con 4 personajes | Auto |
| 12. Prueba del usuario | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [ ] 1. Diseño al día
  - Pasar la propuesta 003 a `DISENO.md` (tambor, duelo, cartuchera y carga, personajes) con los cambios de D-029 a D-031. Marcar D-028 como sustituida y actualizar D-011 (El Tahúr en todos los giros). Sin código.
  - _Todos_

- [ ] 2. Arma como datos
  - `src/data/weapons.lua`; `Duel` y `Cylinder` leen capacidad y giros del arma. Sin cambio de comportamiento: todas las pruebas existentes pasan igual. Prueba nueva con un arma de 4 recámaras.
  - _R8_

- [ ] 3. Gasto de balas
  - Recámaras gastadas en `cylinder.lua` y `duel.lua`; clic en gastada; Plata con vacías y gastadas y tope; evento que indica la recámara gastada. Pruebas, incluidos Doble y El Chico.
  - _R1_

- [ ] 4. Recarga del jugador
  - Fase `reload`, voluntaria y obligatoria, validación, giro tras recargar sin gastar giros, conservación de Rebote, quemaduras y mechas, eventos `reload`. Última carga cerrada para el duelo siguiente. Pruebas y determinismo.
  - Provisional hasta la tarea 10: la pantalla recarga con la carga previa sin abrir la carga.
  - _R2, R3, R4.3_

- [ ] 5. Recarga del rival
  - Recarga automática sin disparo, intención "Recarga" y desconocida después. Pruebas.
  - _R4.1, R4.2_

- [ ] 6. Cargas llenas y rasgos existentes
  - Cartucheras y cargas de la tabla de la propuesta; El Chico con gastada; El Tahúr en todos los giros. Pruebas.
  - _R5, R6_

- [ ] 7. La Viuda y El Predicador
  - Datos y rasgos `free_forced_reload` y `chain_bonus` con eventos `trait`. Pruebas de cada caso de R7.
  - _R7.1 a R7.4_

- [ ] 8. Bot y equilibrio
  - Recarga del bot, los 4 personajes, campos nuevos de `--sim`. Los 4 entre 30 % y 60 %; ajustes en `src/data/` con decisión registrada. Informar del mayor daño en un disparo.
  - _R9_

- [ ] 9. Duelo: gastadas, contador y botones
  - Casquillo de gastada, contador, Recargar (R) y Girar (G), cartel de recarga obligatoria, intención "Recarga" del rival, quitar los textos de D-028. Capturas revisadas.
  - _R10.1 a R10.4, R10.7_

- [ ] 10. Pantalla de recarga
  - Modo recarga de `load_view.lua` con panel del rival, sonido de carga y ruleta al cerrar. Quita el atajo de la tarea 4. Capturas revisadas.
  - _R10.5, R10.6_

- [ ] 11. Selección con 4 personajes
  - `select.lua` en 640x360 con los 4 y su regla. Captura revisada.
  - _R7.5, R10.8_

- [ ] 12. Prueba del usuario
  - Dos partidas, al menos una con La Viuda o El Predicador. Registrar respuestas en `ESTADO.md` y proponer ajustes.
  - _Criterio de éxito_
