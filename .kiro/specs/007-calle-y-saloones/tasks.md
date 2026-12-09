# Tareas: 007 Calle y saloones

Estado: aprobada por el usuario (2026-12-09). Empieza cuando la Spec 006 esté cerrada. Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.**

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/007-calle-y-saloones/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. La calle (prueba de estilo) | **Opus** |
| 3. Opciones y guardado v3 | Auto |
| 4. Modos de partida en reglas | **Opus** |
| 5. El Polvorín | **Opus** |
| 6. Números, trofeos y desafío del día | Auto |
| 7. Fotos y pistoleros del pueblo | Auto |
| 8. La Horca | **Opus** |
| 9. Racha PvP y botín Most Wanted | Auto |
| 10. Prueba del usuario | **Opus** |

## Tareas

- [ ] 1. Diseño al día
  - Pasar la propuesta 007 (secciones 1 a 4 y 7) a `DISENO.md` y `ROADMAP.md`; registrar decisiones (PvP en directo con reserva de fotos, rachas separadas, nombres, desafío y práctica). Sin código.

- [ ] 2. La calle (prueba de estilo) — pide aprobación
  - `street_view.lua` como primera pantalla, fachadas, pistolero, caminata y puertas. Captura y **parar para que el usuario la vea**; si no convence, proponer pack de fondos con licencia.
  - _R1.1, R1.2_

- [ ] 3. Opciones y guardado v3
  - `options_view.lua`, `src/data/options.lua`, `save.lua` v3 con migración. Letrero del menú con Opciones, Aspectos, Créditos y Salir. Pruebas.
  - _R1.3, R2, R5_

- [ ] 4. Modos de partida en reglas
  - `Run.new` con modo; `pvp`, `practice` y `daily` (con `daily.lua`). Pruebas de cada modo y que `pve` no cambia.
  - _R3.3, R3.4, R4.7 (reglas)_

- [ ] 5. El Polvorín
  - `polvorin_view.lua` con las 5 zonas y teclas; `select.lua` por modo. Capturas.
  - _R3.1_

- [ ] 6. Números, trofeos y desafío del día
  - Estadísticas ampliadas, `stats_view.lua`, `trophies_view.lua`, un intento diario guardado. Pruebas y capturas.
  - _R3.2, R3.3, R3.5_

- [ ] 7. Fotos y pistoleros del pueblo
  - `src/photos.lua` con `list` y `save`, límite, foto al ganar; `townsfolk.lua`; `matchmaking.lua`. Pruebas.
  - _R4.1, R4.2, R4.9_

- [ ] 8. La Horca
  - `horca_view.lua` (mesas, renovar, muro, ficha, retar), `name_view.lua`, carteles en la fachada de la calle. Capturas.
  - _R1.4, R4.3 a R4.6, R5_

- [ ] 9. Racha PvP y botín Most Wanted
  - Racha PvP separada con su mejor marca, botín de 4 balas al vencer a un Most Wanted, rival que recarga con su carga guardada. Bot y `--sim` en modo PvP contra fotos del pueblo. Pruebas.
  - _R4.6 a R4.8_

- [ ] 10. Prueba del usuario
  - Las dos puertas, una racha PvE, un desafío del día y una racha PvP de 3 retos. Registrar respuestas y proponer ajustes.
  - _Criterio de éxito_
