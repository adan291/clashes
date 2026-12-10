# Estado

Última actualización: 2026-12-10. Registro de cada tarea en `BITACORA.md`; diseño al día en `DISENO.md` (v0.6).

## Fase

Spec `008-correcciones`: tareas 1 a 7 hechas, sin commit. Siguiente: tarea 8 (prueba del usuario). Specs 001 a 007 hechas. `check.ps1`: TODO CORRECTO, 617 pruebas correctas, 5 arranques con RUN OK, aviso FUERA DE RANGO de la simulación (2,17, máx. 2).

## Qué falta

- Spec 008, tarea 8: 3 partidas del usuario (una racha en El Polvorín, un desafío del día y una racha en La Horca, con al menos un arma distinta del revólver) y sus notas literales aquí.
- Con esas notas: Spec 009 (un arma por lado: rivales y fotos con su arma, la foto con su rasgo) y Spec 010 (curva de la racha, medida del equilibrio, bot y balas).
- Sin decidir: cómo se desbloquea El Predicador.
- Lista de teclas de Opciones desfasada (`src/data/options.lua`: dice "R girar" y "Esc salir del juego"). Sin corregir: es código, fuera de esta tarea.

## Riesgos

- Curva de la racha: casi todas mueren en el primer jefe y nadie pasa del Juez (B2).
- El rival y la foto usan el arma del jugador: con Recortada y Carabina las rachas PvP del bot llegan al tope de 50 (I1, B3).
- La Dinamita domina en el bot; Esquiva, Whisky y Lazo sin medir (I2). La medida de equilibrio de armas no es fiable (I3).
- Música y sonidos sin escuchar por el usuario (D-027, D-065).
- Trabajo sin commit desde la Spec 007.

## Pendiente del usuario

- Cerrar las decisiones en "Propuesta" de `DECISIONES.md` (D-063 a D-068, D-070, D-071, D-080 a D-089 y D-091).
- Autorizar el commit de lo hecho.
- Jugar las 3 partidas de la tarea 8 y escuchar la música.
- Pendiente de specs anteriores: prueba del usuario de las Specs 003, 004 y 005 (queda cubierta por la tarea 8 si así se decide).
