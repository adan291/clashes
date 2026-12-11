# Diseño técnico: 011 Online

## Por qué así

- **Mismo código en cliente y servidor.** Las reglas ya son puras y deterministas. El servidor es `Revolver` con `--server`: no hay que reescribir las reglas en otro lenguaje, y lo que el cliente calcula, el servidor lo puede repetir.
- **`enet` de LÖVE.** Viene con LÖVE 11.5 (`require("enet")`), es UDP fiable y sirve para mensajes y para el directo. No añade dependencias. No cifra: en pruebas se usa una VPN privada; para publicar, se revisará en otra Spec.
- **Asíncrono primero, directo después.** Las fotos son la reserva del directo (decisión del usuario) y validan servidor, identidad y verificación con menos riesgo.

## Piezas

| Pieza | Dónde | Notas |
| --- | --- | --- |
| Registro de acciones | `src/rules/run.lua`, `src/rules/duel.lua` | Lista de `{ t = "fire", n = 2 }`, etc. Se añade al aplicar cada acción válida |
| Repetición | `src/rules/replay.lua` (puro) | `replay(data, registro)` devuelve el resultado o el primer paso que no encaja |
| Sesión | `src/session.lua` (fuera de `src/ui/`) | Decide guardados y fotos al ganar, perder o abandonar. Las pantallas lo llaman |
| Protocolo | `src/net/protocol.lua` (puro) | Codificar y decodificar mensajes `clave=valor` por líneas, con escape, tipos y límites. Sin `load` |
| Servidor | `src/net/server.lua`, `server.lua` en la raíz del juego | Bucle de `enet`, sesiones de jugador, cola de directo, duelos en curso, persistencia |
| Almacén | `src/net/store.lua` | Archivos de texto en la carpeta de datos, escritura temporal y renombrado |
| Cliente | `src/net/client.lua` | Conexión, reintento, mensajes; nunca bloquea el dibujo |
| Fotos online | `src/photos_online.lua` | Misma interfaz que `src/photos.lua`; cae a local sin conexión |
| Directo en pantalla | `src/ui/live_duel.lua` o modo de `duel_view.lua` | Recibe eventos del servidor en vez de llamar a las reglas; reloj visible |
| Configuración | `server.cfg` en la carpeta de datos del servidor | Puerto, límites, tiempos |

`main.lua` con `--server`: `conf.lua` desactiva ventana, gráficos y audio, como en `--test`.

## Verificación de partidas

1. El cliente envía `to_data()` inicial, semilla y registro.
2. El servidor comprueba versiones, repite con `replay.lua` y compara racha, salud y resultado.
3. Si encaja, guarda la foto o apunta el resultado; si no, la rechaza con motivo en el registro del servidor.

Límite: un tramposo puede jugar con un bot perfecto; eso no se evita, solo se evita inventar resultados.

## Directo

- El servidor tiene la partida (`Duel`) y es el único que llama a sus acciones.
- Cliente a servidor: `load`, `fire`, `fire_all`, `spin`, `choose_spin`, `reload`.
- Servidor a cliente: los mismos eventos que hoy anima la pantalla, filtrados por lado (R5.4), y el reloj.
- Fases con tiempo: carga 45 s, turno 20 s, reconexión 30 s. Todo en `server.cfg`.

## Alojamiento (se decide en la tarea 9)

| Opción | Coste | Esfuerzo | Seguridad | Para qué |
| --- | --- | --- | --- | --- |
| Tu PC + VPN privada (Tailscale/ZeroTier) | 0 € | Bajo: instalar la VPN en cada amigo | Buena: solo tus invitados ven el servidor | Probar con 3-8 amigos |
| Docker en tu PC + VPN | 0 € | Medio: imagen Linux con LÖVE 11.5 | Igual que la anterior | Ensayar el despliegue real |
| Servidor alquilado pequeño (con o sin Docker) | 4-6 €/mes | Medio | Expuesto a internet: límites y registro obligatorios | Cuando el servidor tiene que estar siempre encendido |

Riesgo de Docker: hay que confirmar que LÖVE 11.5 corre sin pantalla en Linux y que da los mismos resultados que en Windows (R1.5).

## Riesgos

- **Determinismo entre sistemas** (`love.math.newRandomGenerator`): se comprueba antes de construir nada que dependa de él (tarea 2).
- **Fotos de versiones antiguas** al cambiar el equilibrio: se rechazan por `rules_version`; las locales se conservan solo para el modo sin conexión.
- **Pocos jugadores**: el directo con 3-8 amigos tendrá colas vacías; por eso la reserva de fotos.
- **Coste de mantener un servidor**: no se alquila nada hasta que la prueba en casa lo justifique.
