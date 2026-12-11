# Estado

Última actualización: 2026-12-10. Registro de cada tarea en `BITACORA.md`; diseño al día en `DISENO.md` (v0.6).

## Fase

Spec `008-correcciones`: tareas 1 a 8 implementadas; quedan dos capturas de la tarea de textos. Spec `009-rivales-y-ritmo`: tareas 1 a 3 hechas (armas por lado e IA rival). La tarea 5 (datos de rivales) se implementó antes de que el usuario aprobase la tarea 4 (diseño): pendiente de su aprobación. La prueba del usuario se hace al terminar cada hito, no al final (`workflow.md`). Specs 001 a 007 hechas.

## Qué falta

- Spec 008: faltan las capturas de textos de curación y daño absorbido por escudo. Las notas de la racha PvE ya motivaron D-093: "con este arma que solo tiene dos balas, solo se dispara una de las dos y te obliga a recargar; la idea sería disparar las dos a la vez y quizás elegir cuál es primera y cuál segunda"; "La chica sigue estando algo calva. Los textos están bien pero los subiría un pelín más".
- Spec 009: tareas 1 a 3 hechas; 5 implementada a la espera de aprobar la 4. Los rivales nuevos tienen tramos, armas, comportamiento, frase y no se repiten hasta agotar su tramo; los IDs históricos permanecen para práctica y guardados. Siguiente: tarea 6, ritmo del camino. `check.ps1` verde (637 pruebas); la simulación avisa relación 2,67, que se resuelve en la tarea 7.
- Sin decidir: cómo se desbloquea El Predicador.
- Abandonar en PvE no guarda nada (M-i de la segunda auditoría): decisión del usuario pendiente.

## Riesgos

- Curva de la racha: casi todas mueren en el primer jefe y nadie pasa del Juez (B2).
- Tras separar las armas por lado, la simulación mide una relación de medianas 6,33 (El Chico/Trilladora 19,0; El Predicador/Recortada 3,0). Es esperable hasta rediseñar rivales y curva; no se ha reajustado sin aprobación.
- La Dinamita domina en el bot; Esquiva, Whisky y Lazo sin medir (I2). La medida de equilibrio de armas no es fiable (I3).
- Música y sonidos sin escuchar por el usuario (D-027, D-065).
- Tarea 8 y D-093 sin commit; tarea 10 implementada, pendiente de dos capturas visuales específicas (curación y daño absorbido por escudo).

## Pendiente del usuario

- Cerrar las decisiones en "Propuesta" de `DECISIONES.md` (D-063 a D-068, D-070, D-071, D-080 a D-089).
- Autorizar el commit de la tarea 8.
- Probar globalmente al cierre de las Specs aprobadas: desafío del día, La Horca, música y las pruebas de usuario pendientes de las Specs 003 a 005.
