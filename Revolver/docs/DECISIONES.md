# Decisiones

| ID | Estado | Fecha | Decisión | Motivo |
| --- | --- | --- | --- | --- |
| D-001 | Aprobada (usuario) | 2026-12-08 | Nuevo proyecto Revolver en `Revolver/`. FrontierGame queda congelado en `FG/`. | El enfoque de FrontierGame no producía un juego legible ni divertido |
| D-002 | Aprobada (usuario) | 2026-12-08 | LÖVE 11.5 con Lua (LuaJIT). | Solo código, sin escenas que editar a ciegas; referentes del género lo usan |
| D-003 | Provisional | 2026-12-08 | Pruebas propias sin framework: `main.lua --test` ejecuta `tests/test_*.lua` y sale con código 1 si alguna falla. | Sin dependencias; verificado que `lovec.exe` propaga el código de salida |
| D-004 | Provisional | 2026-12-08 | Skills de terceros (Apache 2.0) en `.kiro/skills/`, ver `THIRD_PARTY.md`. | Revisadas, solo texto, verificadas contra LÖVE 11.5 |
| D-005 | Provisional | 2026-12-08 | Dos agentes propios (`revolver-designer`, `revolver-reviewer`); el agente por defecto implementa. | Menos proceso que en FrontierGame |
| D-006 | Aprobada (usuario) | 2026-12-08 | Reglas del hito 1 de `DISENO.md` y Spec `001-primer-duelo`. Números provisionales hasta la simulación (tarea 7). | Base para implementar el primer duelo |
| D-007 | Provisional | 2026-12-08 | En `--test`, `--sim` y `--frames`, `conf.lua` instala un manejador de error que imprime la traza y sale con 1. `--test` y `--sim` corren sin ventana ni gráficos. | Que los fallos se detecten sin intervención humana |
| D-008 | Provisional | 2026-12-08 | Las capturas de `--shot` se guardan en la carpeta de guardado de LÖVE (`%APPDATA%\LOVE\revolver\`), no en el proyecto. | Comportamiento de `love.graphics.captureScreenshot`; evita versionar imágenes |
