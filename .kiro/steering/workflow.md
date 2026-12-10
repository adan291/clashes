# Forma de trabajar

Lección de FrontierGame: muchas pruebas verdes y un juego que nadie entendía. Aquí manda lo que se ve al jugar.

## Ciclo por tarea

1. Leer solo lo necesario: la tarea de la Spec, los archivos que toca y `Revolver/docs/ESTADO.md`.
2. Antes de editar, decir en dos o tres líneas qué archivos se tocan y qué riesgo hay.
3. Implementar solo esa tarea.
4. Ejecutar `Revolver/tools/check.ps1`. Si la tarea toca pantalla, generar una captura con `--frames` y `--shot` y mirarla (leer el PNG) antes de darla por buena.
5. Añadir al final de `Revolver/docs/BITACORA.md` la entrada de la tarea: qué se hizo, archivos, comandos con su resultado real y qué falta. En `ESTADO.md`, que es un estado corto de una pantalla (fase, qué falta, riesgos, pendiente del usuario), cambiar solo lo que deje de ser cierto. Decisiones nuevas, en `DECISIONES.md`.
6. Proponer el commit y parar. Si la tarea cambia algo visible, pedir al usuario que juegue un par de minutos.

## Ahorro de créditos

- Sin subagentes para tareas pequeñas. El agente por defecto implementa; `revolver-designer` y `revolver-reviewer` solo cuando se pidan.
- No releer el repositorio entero. No regenerar archivos que no cambian.
- No repetir el mismo intento fallido. Dos intentos y parar.

## Informe al terminar

Qué se hizo, archivos tocados, comandos y resultados, qué no se pudo comprobar y qué tiene que probar el usuario. Breve.
