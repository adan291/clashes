# Tareas: 007 Calle y saloones

Estado: aprobada por el usuario (2026-12-09). Empieza cuando la Spec 006 estÃ© cerrada. Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). **Una tarea por sesiÃ³n, y una sola sesiÃ³n trabajando a la vez en el repositorio.**

## CÃ³mo lanzar una tarea en una sesiÃ³n nueva

```
Ejecuta la tarea N de .kiro/specs/007-calle-y-saloones/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propÃ³n el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. DiseÃ±o al dÃ­a | Auto |
| 2. La calle (prueba de estilo) | **Opus** |
| 3. Opciones y guardado v3 | Auto |
| 4. Modos de partida en reglas | **Opus** |
| 5. El PolvorÃ­n | **Opus** |
| 6. NÃºmeros, trofeos y desafÃ­o del dÃ­a | Auto |
| 7. Fotos y pistoleros del pueblo | Auto |
| 8. La Horca | **Opus** |
| 9. Racha PvP y botÃ­n Most Wanted | Auto |
| 10. Prueba del usuario | **Opus** |

## Tareas

- [x] 1. DiseÃ±o al dÃ­a
  - Pasar la propuesta 007 (secciones 1 a 4 y 7) a `DISENO.md` y `ROADMAP.md`; registrar decisiones (PvP en directo con reserva de fotos, rachas separadas, nombres, desafÃ­o y prÃ¡ctica). Sin cÃ³digo.

- [x] 2. La calle (prueba de estilo) â€” pide aprobaciÃ³n
  - `street_view.lua` como primera pantalla, fachadas, pistolero, caminata y puertas. Captura y **parar para que el usuario la vea**; si no convence, proponer pack de fondos con licencia.
  - _R1.1, R1.2_

- [x] 3. Opciones y guardado v3
  - `options_view.lua`, `src/data/options.lua`, `save.lua` v3 con migraciÃ³n. Letrero del menÃº con Opciones, Aspectos, CrÃ©ditos y Salir. Pruebas.
  - _R1.3, R2, R5_

- [x] 4. Modos de partida en reglas
  - `Run.new` con modo; `pvp`, `practice` y `daily` (con `daily.lua`). Pruebas de cada modo y que `pve` no cambia.
  - _R3.3, R3.4, R4.7 (reglas)_

- [x] 5. El PolvorÃ­n
  - `polvorin_view.lua` con las 5 zonas y teclas; `select.lua` por modo. Capturas.
  - _R3.1_

- [x] 6. NÃºmeros, trofeos y desafÃ­o del dÃ­a
  - EstadÃ­sticas ampliadas, `stats_view.lua`, `trophies_view.lua`, un intento diario guardado. Pruebas y capturas.
  - _R3.2, R3.3, R3.5_

- [x] 7. Fotos y pistoleros del pueblo
  - `src/photos.lua` con `list` y `save`, lÃ­mite, foto al ganar; `townsfolk.lua`; `matchmaking.lua`. Pruebas.
  - _R4.1, R4.2, R4.9_

- [x] 8. La Horca
  - `horca_view.lua` (mesas, renovar, muro, ficha, retar), `name_view.lua`, carteles en la fachada de la calle. Capturas.
  - _R1.4, R4.3 a R4.6, R5_

- [x] 9. Racha PvP y botÃ­n Most Wanted
  - Racha PvP separada con su mejor marca, botÃ­n de 4 balas al vencer a un Most Wanted, rival que recarga con su carga guardada. Bot y `--sim` en modo PvP contra fotos del pueblo. Pruebas.
  - _R4.6 a R4.8_
