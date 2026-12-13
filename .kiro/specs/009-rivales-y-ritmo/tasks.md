# Tareas: 009 Rivales y ritmo de la racha

Estado: aprobada por el usuario (2026-12-10). Funde las antiguas Specs 009 y 010. Empieza después de cerrar las capturas pendientes de la Spec 008; la prueba global de usuario se hará al cerrar las Specs, por decisión del usuario. Cada tarea termina con `Revolver/tools/check.ps1` en verde, `BITACORA.md` y `ESTADO.md` al día y commit propuesto (no ejecutado). **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.** Las tareas marcadas "pide aprobación" paran y esperan al usuario.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/009-rivales-y-ritmo/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. Un arma por lado | **Opus** |
| 3. Comportamiento de los rivales | **Opus** |
| 4. Rivales nuevos (diseño) | **Opus** (o `revolver-designer`) |
| 5. Rivales nuevos (datos y frases) | Auto |
| 6. Ritmo del camino | Auto |
| 7. Curva medida en la simulación | Auto |
| 8. Equilibrio de la curva y de las balas | **Opus** |
| 9. Desbloqueos y PvP | Auto |
| 10. Intención y giro inicial en pantalla | Auto |
| 11. Prueba del usuario | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [x] 1. Diseño al día
  - Pasar esta Spec a `DISENO.md` y `ROADMAP.md` (las antiguas 009 y 010 quedan fundidas aquí; la Spec 011 depende de esta). Registrar la decisión de fundirlas. Sin código.

- [x] 2. Un arma por lado
  - `Duel.new` con dos armas; rivales con su arma en datos (todos con revólver por ahora); fotos con su arma, su rasgo y `version`. Las fotos antiguas sin arma/versionado se descartan (D-095). Pruebas: la carga del rival no cambia con el arma del jugador, determinismo.
  - _R1_

- [x] 3. Comportamiento de los rivales
  - Niveles `fixed`, `steady` y `tactical` en las reglas, con eventos y líneas de registro; recarga del rival con tambor completo; intención honesta. Pruebas de cada nivel.
  - _R3_

- [x] 4. Rivales nuevos (diseño) — pide aprobación
  - Aprobada por el usuario como dirección (2026-12-10, D-097): identidades, armas, niveles y frases. Las saludes quedan para las tareas 7 y 8.
  - Propuesta en `Revolver/docs/propuestas/` con los rivales de cada tramo y los jefes: tambor, arma, nivel, idea o combo y frase. Simularla antes de presentarla. **Parar hasta que el usuario la apruebe.**
  - _R2_

- [x] 5. Rivales nuevos (datos y frases)
  - Implementada antes de aprobar la tarea 4 (2026-12-10). Se da por buena solo si el usuario aprueba la propuesta de la tarea 4 sin cambios.
  - Cerrada el 2026-12-11: El Juez pasa a los datos de la propuesta (D-098). Se corrige además una mecha fantasma de Dinamita en la decisión del rival `tactical` (`BITACORA.md`).
  - Rivales aprobados en `src/data/rivals.lua`, tramos, sin repetir hasta ver todos, frase en la carga. Pruebas.
  - _R2.5, R2.6_

- [x] 6. Ritmo del camino
  - Evento seguro cada 2 victorias normales, probabilidad en las demás, condiciones sin repetir seguidas. Pruebas.
  - _R4.1, R4.2_

- [x] 7. Curva medida en la simulación
  - `--sim` con la distribución de R5.1 por personaje; aviso y fallos de R5.3 en `check.ps1`; bot de la Trilladora arreglado o anotado; bot con valores variables e informe por bala (R6.2).
  - _R5.1, R5.3, R5.4, R6.2_

- [x] 8. Equilibrio de la curva y de las balas
  - Ajustar salud, curación, escalado y tope de mechas hasta los objetivos de R5.2 y R6.3. Registrar cada cambio con su medida.
  - _R5.2, R6.1, R6.3_

- [x] 9. Desbloqueos y PvP
  - Umbral de las armas según la curva nueva; racha PvP sin combinaciones que lleguen al tope más del 10 %.
  - _R7_

- [x] 10. Intención y giro inicial en pantalla
  - Línea y resaltado del giro inicial; giros y recargas del rival visibles; intención con varias balas y daño total, también en el "Ahora" de la Trilladora. Capturas revisadas.
  - _R4.3, R8_

