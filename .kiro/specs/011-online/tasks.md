# Tareas: 011 Online

Estado: borrador, pendiente de aprobación. Empieza cuando la Spec 009 esté cerrada. Cada tarea termina con `Revolver/tools/check.ps1` en verde, `BITACORA.md` y `ESTADO.md` al día y commit propuesto (no ejecutado). **Una tarea por sesión, y una sola sesión trabajando a la vez en el repositorio.** Las tareas marcadas "pide aprobación" paran y esperan al usuario.

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/011-online/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo |
| --- | --- |
| 1. Diseño al día | Auto |
| 2. Determinismo entre sistemas | **Opus** |
| 3. Registro de acciones y repetición | **Opus** |
| 4. Versiones y módulo de sesión | Auto |
| 5. Protocolo y servidor mínimo | **Opus** |
| 6. Identidad y nombre | Auto |
| 7. Fotos online verificadas | **Opus** |
| 8. Tabla semanal y desafío del día online | Auto |
| 9. Alojamiento para pruebas | Auto |
| 10. Prueba asíncrona con amigos | **Opus** |
| 11. Directo: cola y emparejamiento | **Opus** |
| 12. Directo: duelo con reloj | **Opus** |
| 13. Directo: desconexión y abandono | Auto |
| 14. Prueba del directo con amigos | **Opus** |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [x] 1. Diseño al día
  - Pasar el online a `DISENO.md` y `ROADMAP.md` (hito 6), registrar las decisiones de esta Spec. Sin código.

- [x] 2. Determinismo entre sistemas — pide aprobación
  - Herramienta que juega N partidas del bot y escribe un resumen por partida. Ejecutarla en Windows y en Linux (WSL o contenedor) con LÖVE 11.5 y comparar. Si no coinciden, **parar**: hará falta un generador propio en Lua y es una decisión del usuario.
  - _R1.5_

- [x] 3. Registro de acciones y repetición
  - Registro en `Run` y `Duel`, `src/rules/replay.lua`, prueba de 200 partidas repetidas.
  - _R1.1, R1.2_

- [x] 4. Versiones y módulo de sesión
  - `version` y `rules_version` en `to_data`, fotos y registro; `src/session.lua` saca los guardados de las pantallas. Las pruebas existentes no cambian de resultado.
  - _R1.3, R1.4_

- [x] 5. Protocolo y servidor mínimo
  - `--server`, `src/net/protocol.lua` con pruebas de mensajes malformados, servidor que acepta conexiones y responde a un ping, límites y `server.cfg`. Prueba local: un servidor y dos clientes sin ventana en el mismo PC.
  - _R2_

- [x] 6. Identidad y nombre
  - Token local, registro del nombre único con filtro, dirección del servidor en Opciones, indicador "sin conexión".
  - _R3, R6.4_

- [x] 7. Fotos online verificadas
  - Subir foto y registro al ganar; repetición en el servidor; La Horca con mesas y Most Wanted del servidor detrás de la interfaz de `photos`; caída a local sin conexión. Pruebas con fotos válidas, alteradas y de otra versión.
  - _R4.1 a R4.3, R4.6, R4.7_

- [x] 8. Tabla semanal y desafío del día online
  - Tabla PvP semanal, reinicio en UTC, desafío con fecha y control del servidor. Pantallas con tu puesto y los 10 primeros.
  - _R4.4, R4.5_

- [x] 9. Alojamiento para pruebas — pide aprobación
  - Redactar `docs/SERVIDOR.md` con las tres opciones del diseño (coste, esfuerzo, seguridad). **Parar hasta que el usuario elija.** Después, documentar y probar la elegida (por ejemplo, Dockerfile y guía de Tailscale) y la copia de los datos.
  - _R6_

- [-] 10. Prueba asíncrona con amigos
  - Fase 1 (D-120): exe nuevo con `tools/build.ps1` y prueba sin conexión, sin servidor ni VPN: los amigos solo instalan el juego. Registrar notas y fallos en `docs/PRUEBA-AMIGOS.md`.
  - Fase 2, solo cuando el usuario dé el visto bueno a la fase 1: valorar hostear el servidor para que los amigos se conecten desde el propio juego, y hacer la semana de juego en línea. Registrar fotos rechazadas y fallos. Decidir si se sigue con el directo.
  - _Criterio de éxito (parte asíncrona)_

- [x] 11. Directo: cola y emparejamiento
  - Cola por racha, espera configurable, oferta de foto si no hay nadie, cancelar la búsqueda.
  - _R5.1_

- [x] 12. Directo: duelo con reloj
  - El servidor ejecuta el duelo; los clientes envían decisiones y animan eventos filtrados; carga simultánea y turnos con reloj; disparo automático al agotarse. Prueba con dos clientes sin ventana.
  - _R5.2 a R5.4, R5.6_

- [x] 13. Directo: desconexión y abandono
  - Reconexión en 30 s, derrota después, abandono como derrota. Pruebas cortando un cliente.
  - _R5.5_

- [ ] 14. Prueba del directo con amigos
  - Al menos 5 duelos en directo entre amigos. Registrar notas y fallos. Proponer ajustes.
  - _Criterio de éxito_
