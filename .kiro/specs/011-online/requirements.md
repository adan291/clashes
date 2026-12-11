# Requisitos: 011 Online

Estado: borrador, pendiente de aprobación. Fuentes: `Revolver/docs/propuestas/007-menu-y-saloones.md` (sección 7: PvP en directo con reserva de fotos), D-016, las dos auditorías (B3, I1, I9). Hito 6 del roadmap.

## Dependencias

- **Spec 009 (rivales y ritmo, que incluye un arma por lado)** cerrada: cada lado del duelo con su arma, y la foto con su arma y su rasgo. Sin eso, un rival online no es la construcción que guardó su dueño (B3).
- Prueba de un grupo de jugadores con el exe (`docs/EJECUTAR.md`) antes de la tarea 5, para no construir red sobre un juego que todavía no se ha validado.
- La Spec 010 (curva de la racha) no es obligatoria, pero el equilibrio del PvP depende de ella.

## Objetivo

Que unos pocos amigos puedan jugar La Horca contra las construcciones reales de los demás, ver una tabla semanal común y, en una segunda fase, batirse en duelo en directo, con un servidor que decide todo y que se puede alojar en casa o en un servidor pequeño.

## Fuera de alcance

Cuentas con contraseña, correo o datos personales; chat; moderación avanzada; Steam; cifrado propio (se usa una VPN o el cifrado del proveedor en las pruebas); servidores públicos para desconocidos; móviles; más de un servidor.

## Requisitos

### R1. Preparación de las reglas (I9)
1. `Run` y `Duel` guardan un registro de acciones (carga, disparo, dos caños, giro, elección de giro, recarga, elecciones de eventos y recompensas). Con la semilla y el registro, una partida se repite y da el mismo resultado.
2. Prueba de repetición: 200 partidas del bot se repiten desde su registro con resultado idéntico.
3. `run:to_data()`, las fotos y el registro llevan `version` de formato y `rules_version` (cambia cuando cambia el equilibrio). El servidor rechaza versiones distintas de la suya.
4. Los guardados y las fotos dejan de lanzarse desde las pantallas: un módulo de sesión fuera de `src/ui/` decide qué se guarda al ganar, perder o abandonar.
5. Prueba de determinismo entre sistemas: la misma semilla y el mismo registro dan el mismo resultado con LÖVE 11.5 en Windows y en Linux (el servidor).

### R2. Servidor
1. El servidor es el mismo juego arrancado con `--server` sin ventana ni audio, usando `enet` (incluido en LÖVE 11.5). Sin librerías nuevas.
2. Mensajes en un formato de texto propio, con tamaño máximo; nada del cliente se ejecuta ni se carga como código. Todo mensaje se valida (tipos, rangos, longitud) y uno no válido se rechaza sin tumbar el servidor.
3. Guarda en disco, con escritura segura (archivo temporal y renombrado): jugadores, fotos, tabla semanal y resultados del desafío del día.
4. Límite de conexiones y de mensajes por segundo por cliente.
5. Registro de lo que hace (conexiones, fotos aceptadas y rechazadas con motivo, duelos), sin datos personales.
6. Configuración (puerto, carpeta de datos, límites) en un archivo, no en código.

### R3. Identidad
1. Al conectarse la primera vez, el cliente recibe un identificador y un token aleatorio que guarda en local. No hay contraseña.
2. El nombre de La Horca (Spec 007 R5) se registra en el servidor, único entre jugadores, con filtro básico de palabras.
3. Perder el token es perder la identidad (documentado). No se guarda IP ni ningún dato personal.

### R4. Fotos y tabla (asíncrono)
1. Al ganar un duelo con conexión, el cliente envía la foto y el registro de la partida hasta ese duelo. El servidor repite la partida; si el resultado no coincide, la rechaza.
2. La Horca pide al servidor las mesas (emparejamiento por racha, como en la Spec 007) y el muro de Most Wanted de la semana. Los rivales de otros jugadores se marcan con su nombre; los del pueblo, como del pueblo.
3. Retar a una foto online: el duelo se juega en el cliente y, al terminar, se envía el registro; el servidor lo repite y apunta la victoria o la derrota (la racha PvP oficial es la del servidor).
4. Tabla semanal de racha PvP, que se reinicia el lunes a las 00:00 UTC. La pantalla muestra tu puesto y los 10 primeros.
5. Desafío del día con la fecha del servidor; un intento por jugador y día lo controla el servidor; tabla del día.
6. Sin conexión todo sigue funcionando con fotos locales (Spec 007). La interfaz indica "sin conexión" y no promete nada online.
7. Las pantallas siguen usando solo `photos.list` y `photos.save` (Spec 007 R4.9): la versión online sustituye a la local detrás de esa interfaz.

### R5. Duelo en directo
1. Al entrar en La Horca con conexión, "Buscar duelo en directo" pone al jugador en cola. Emparejamiento por racha PvP cercana; si en 20 s (configurable) no hay nadie, se ofrece retar a una foto o seguir esperando. Nunca se cambia a una foto sin avisar.
2. El servidor crea el duelo con su semilla y ejecuta las reglas; los clientes solo envían decisiones y reciben eventos, igual que la pantalla los recibe hoy de las reglas.
3. Carga simultánea con tiempo máximo (45 s); después, turnos con reloj (20 s). Si se acaba el reloj, el servidor dispara la recámara actual.
4. Cada cliente solo recibe lo que puede ver: el tambor del rival se envía con la misma información que muestra hoy la pantalla (intención y siguiente), no entero.
5. Desconexión: 30 s para volver; después, derrota. Abandonar es derrota.
6. La victoria suma a la racha PvP igual que contra una foto; la ficha cuenta cuántas fueron en directo.

### R6. Alojamiento para pruebas
1. Documento `docs/SERVIDOR.md`: cómo arrancar el servidor en el propio PC, cómo se conectan los amigos y cómo hacer copia de los datos.
2. Se comparan y documentan tres opciones con coste, seguridad y esfuerzo: servidor en casa con VPN privada (Tailscale o ZeroTier), Docker en casa o en un servidor alquilado, y servidor alquilado sin Docker. El usuario elige antes de la tarea de alojamiento.
3. Nunca se pide abrir puertos del router en la guía por defecto.
4. El cliente tiene en Opciones la dirección del servidor (por defecto, ninguna: sin conexión).

## Criterio de éxito

Tres o más amigos juegan una semana: se retan entre sus fotos, aparecen en la tabla semanal y juegan al menos 5 duelos en directo, sin partidas rechazadas por error ni caídas del servidor. Responden si retar a las construcciones de otros es más divertido que la racha contra el pueblo.
