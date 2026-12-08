# AGENTS.md

Instrucciones para cualquier agente de IA que trabaje en este repositorio.

## Proyectos

| Carpeta | Proyecto | Estado |
| --- | --- | --- |
| `Revolver/` | Roguelike de duelos para un jugador. El tambor del revólver es el mazo. LÖVE 11.5 y Lua | **Activo** |
| `FG/` | FrontierGame (Godot 4.6, deducción social) | Congelado. Sus reglas están en `FG/AGENTS.md` y `FG/.kiro-archivo/`. No tocar sin petición expresa |

## Revolver: lo esencial

- Diseño: `Revolver/docs/DISENO.md`. Si el código o una petición lo contradice, parar y preguntar.
- Estado y traspaso: `Revolver/docs/ESTADO.md`. Decisiones: `Revolver/docs/DECISIONES.md`. Plan: `Revolver/docs/ROADMAP.md`.
- Steering: `.kiro/steering/` (producto, tecnología, forma de trabajar).

## Reglas

1. Una tarea aprobada cada vez. No empezar la siguiente sin que el usuario lo diga.
2. No cambiar reglas del juego ni añadir mecánicas sin aprobación. Los números de balance son provisionales y viven en `Revolver/src/data/`.
3. Reglas puras (sin `love.graphics`, `love.audio` ni `love.window`) separadas de la presentación.
4. Toda regla nueva o cambiada lleva prueba. Ejecutar `Revolver/tools/check.ps1` antes de dar algo por terminado.
5. Sin dependencias, librerías, assets ni Skills nuevas sin aprobación y revisión de licencia.
6. Sin secretos en el repositorio.
7. Sin `git commit`, `push`, `merge`, `reset --hard` ni borrados sin autorización explícita.
8. Si tras dos intentos razonables algo sigue fallando, parar y documentarlo en `ESTADO.md`.
9. Nombres, cartas y personajes originales. Bang!, Balatro y Slotbound son referencias de sensación, no se copian.
