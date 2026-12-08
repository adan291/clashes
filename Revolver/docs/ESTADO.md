# Estado

Última actualización: 2026-12-08.

## Fase

Hito 1, Spec `001-primer-duelo` aprobada. Tarea 1 hecha. Siguiente: tarea 2 (generador y tambor), cuando el usuario lo indique.

## Tarea 1: esqueleto y comprobaciones

Archivos: `conf.lua`, `main.lua`, `tests/run.lua`, `tests/t.lua`, `tests/test_smoke.lua`, `tools/check.ps1`.

| Comando | Resultado |
| --- | --- |
| `tools/check.ps1` | TODO CORRECTO, exit 0 |
| `lovec Revolver --test` | 3 correctas, 0 fallidas, exit 0 |
| `lovec Revolver --frames 30 --shot check.png` | RUN OK, captura 1280x720 revisada: título y texto legibles |
| `lovec Revolver --sim 200` | Aviso "sin implementar", exit 0 (se implementa en la tarea 7) |
| Copia temporal con una prueba que falla | exit 1, mensaje con archivo y prueba |
| Copia temporal con un archivo de prueba con error de sintaxis | exit 1, cuenta como fallo |
| Copia temporal con `error()` en `love.load` | exit 1 con traza, sin pantalla azul |

No comprobado: abrir el juego con doble clic o `love.exe Revolver` (debería mostrar la misma pantalla; Esc sale).

## Preparación (hecha antes)

- LÖVE 11.5 instalado con winget (`Love2d.Love2d`, hash verificado).
- FrontierGame congelado en `FG/` (reglas antiguas en `FG/AGENTS.md` y `FG/.kiro-archivo/`).
- Steering nuevo, 5 Skills revisadas (`.kiro/skills/THIRD_PARTY.md`), agentes `revolver-designer` y `revolver-reviewer`.

## Pendiente del usuario

- Autorizar el commit de la reorganización y de la tarea 1. Git ve la mudanza a `FG/` como borrados más archivos nuevos.

## Riesgos

- Los agentes nuevos no se han invocado todavía.
- Sonido sintetizado: en FrontierGame sonaba mal. Se decide al ver la tarea 10.
