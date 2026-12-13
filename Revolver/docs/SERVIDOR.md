# Servidor de pruebas

Spec 011, requisito R6. Esta guía sirve para pruebas con amigos (3 a 8 personas), no para publicar el servidor. El protocolo no cifra los mensajes (enet), así que el servidor solo debe verse desde una red privada (VPN) o desde un proveedor que proteja el tráfico.

Opción elegida: **A, servidor en tu PC con Tailscale** (D-119). Razón: coste cero, sin puertos abiertos en el router y sin nada que instalar aparte de la VPN. No hay Dockerfile porque no se eligió Docker. La guía está en la sección "Guía paso a paso (opción A)"; las otras opciones quedan al final como referencia.

## Guía paso a paso (opción A: tu PC y Tailscale)

Todo en el PC que hace de servidor (Windows), salvo el paso 2 y el 8.

1. Instala Tailscale desde tailscale.com/download y entra con una cuenta (Google, Microsoft o GitHub). Cuando esté conectado, apunta la IP de tu equipo (`100.x.y.z`): `tailscale ip -4` en PowerShell, o el icono de la bandeja.
2. Invita a cada amigo. En la consola de administración (login.tailscale.com/admin) ve a Users o Machines y usa "Share" o "Invite". Si no tienen cuenta propia, cada uno se crea una e instala Tailscale; después tú compartes tu PC con ellos ("Share" en la máquina del servidor). Comprueba en la lista que su equipo aparece conectado.
3. Edita `%APPDATA%\LOVE\revolver\server.cfg` (si no existe, arranca el servidor una vez y páralo con Ctrl+C: lo crea). Cambia la línea `bind` a tu IP de Tailscale:

   ```
   bind = 100.x.y.z
   ```

   Es lo más seguro: el servidor no escucha en tu red local ni en internet, solo en la VPN. `0.0.0.0` también funciona, pero escucha en todas las interfaces; si la usas, el cortafuegos del paso 4 es lo único que te protege. Si Tailscale no está conectado al arrancar, el servidor no podrá usar esa IP y no arrancará: conecta Tailscale antes.
4. Regla de cortafuegos de Windows, limitada a la VPN. En PowerShell como administrador (cambia la ruta si usas otro exe):

   ```powershell
   New-NetFirewallRule -DisplayName "Revolver servidor (Tailscale)" -Direction Inbound `
     -Protocol UDP -LocalPort 24680 -RemoteAddress 100.64.0.0/10 -InterfaceAlias "Tailscale" `
     -Program "C:\Program Files\LOVE\lovec.exe" -Action Allow
   ```

   Con `Revolver.exe` (el de `tools/build.ps1`) pon su ruta en `-Program`. Si cambias `port`, cambia también `-LocalPort`. Para quitarla: `Remove-NetFirewallRule -DisplayName "Revolver servidor (Tailscale)"`. No crees ninguna regla para otras redes ni abras el puerto en el router.
5. Arranca el servidor: `& "C:\Program Files\LOVE\lovec.exe" Revolver --server` (o `Revolver.exe --server`). Debe quedar escrito en `server_data\server.log` "servidor escuchando en 100.x.y.z:24680".
6. Comprueba desde tu propio PC: `& "C:\Program Files\LOVE\lovec.exe" Revolver --ping 100.x.y.z:24680`. Debe responder `RESPUESTA t=pong ...`. Si no responde, mira el log, que Tailscale esté conectado y la regla del paso 4.
7. Pide a un amigo que haga lo mismo desde su PC con el exe de la misma versión. Si responde desde su PC, la red está bien.
8. Los amigos entran en Opciones, campo de servidor, y escriben `100.x.y.z:24680` (tu IP de Tailscale y el puerto de `server.cfg`). Debe pasar a "conectado" y registrar su nombre en La Horca. Solo funciona mientras tu PC está encendido, con Tailscale conectado y el servidor en marcha.
9. Copia de seguridad, con el servidor parado: `powershell -File Revolver\tools\backup_server.ps1` (ver "Copia de los datos").

Si la IP de Tailscale cambia (raro; es estable mientras el equipo siga en tu cuenta), hay que actualizar `bind` y lo que escriben los amigos.

## Arrancar el servidor en el propio PC

El servidor es el mismo juego con `--server`: sin ventana ni audio.

```powershell
& "C:\Program Files\LOVE\lovec.exe" Revolver --server
```

Con el exe de `tools/build.ps1`: `Revolver.exe --server` (no enseña consola; mira `server.log`).

- La primera vez crea `server.cfg` en la carpeta de guardado con los valores por defecto. Si el archivo tiene una errata o un valor fuera de rango, el servidor no arranca y dice la línea.
- Parar el servidor: Ctrl+C en la consola.
- Comprobar que responde, desde otro PC o desde el mismo: `lovec.exe Revolver --ping HOST:PUERTO`.

Carpeta de guardado en Windows: `%APPDATA%\LOVE\revolver\` (identidad `revolver` en `conf.lua`). Los datos del servidor van en `server_data\` dentro de ella. El cliente del juego usa la misma carpeta base: si juegas en el PC que hace de servidor, no se pisan porque el servidor solo escribe dentro de `server_data\`.

### server.cfg

Formato `clave = valor`, `#` empieza un comentario. Valores por defecto y límites (`src/data/net.lua`):

| Clave | Por defecto | Rango | Qué hace |
| --- | --- | --- | --- |
| `port` | 24680 | 0 a 65535 | Puerto UDP. |
| `bind` | 127.0.0.1 | texto con letras, números, `.`, `*`, `:` | Dirección en la que escucha. |
| `data_dir` | server_data | letras, números, `_`, `-` (máx. 32) | Subcarpeta de datos. |
| `max_connections` | 16 | 1 a 64 | Conexiones a la vez. |
| `max_msgs_per_sec` | 10 | 1 a 100 | Mensajes por segundo y conexión. |
| `max_invalid` | 5 | 1 a 100 | Mensajes no válidos antes de cortar al cliente. |
| `max_players` | 500 | 1 a 100000 | Jugadores registrados. |

Importante: con `bind = 127.0.0.1` solo se puede conectar el propio PC. Para que entren los amigos hay que cambiarlo a la dirección que da la VPN al servidor (la más segura) o a `0.0.0.0` (todas las interfaces; solo con VPN o cortafuegos que limite quién llega). Reiniciar después de cambiarlo.

### Registro

`server_data\server.log`: una línea por suceso con hora UTC. No guarda IP ni datos personales.

## Cómo se conectan los amigos

1. Reciben el exe de la misma versión que el servidor (`tools/build.ps1`). Otra versión del protocolo o de las reglas se rechaza.
2. Entran en Opciones, campo de servidor, y escriben `host:puerto`, por ejemplo `100.64.0.5:24680` (la IP de la VPN del servidor y el puerto de `server.cfg`). Vacío quiere decir sin conexión. Puerto entre 1 y 65535.
3. El juego registra un token local y un nombre único la primera vez. Sin conexión, todo sigue con fotos locales.

## Copia de los datos

Todo el estado del servidor son archivos de texto en `%APPDATA%\LOVE\revolver\server_data\`:

| Archivo | Contenido |
| --- | --- |
| `players.txt` | Jugadores: id, token y nombre. Perderlo deja a todos sin identidad. |
| `photos.txt` | Fotos subidas. |
| `pvp.txt` | Victorias, derrotas y mejor racha PvP. |
| `board.txt` | Tabla semanal y desafío del día. |
| `server.log` | Registro. |

Copia con el script `tools/backup_server.ps1` (mejor con el servidor parado, para que no pille un archivo a medias; avisa si hay procesos de LÖVE abiertos):

```powershell
powershell -File Revolver\tools\backup_server.ps1                      # a %USERPROFILE%\copias-revolver
powershell -File Revolver\tools\backup_server.ps1 -Destino D:\copias   # a otra carpeta
```

Crea `revolver-AAAAMMDD-HHmmss\` con `server_data\` y `server.cfg`. Hazla antes de cada cambio de versión y de vez en cuando durante la prueba.

Restaurar: parar el servidor y ejecutar

```powershell
powershell -File Revolver\tools\backup_server.ps1 -Restaurar D:\copias\revolver-20261211-2130
```

El estado actual no se borra: se aparta como `server_data.antes-<fecha>` (y `server.cfg.antes-<fecha>`), por si la copia no era la buena. Después, arrancar. Si un archivo de datos está dañado, el servidor no arranca y no lo pisa; se corrige o se borra a mano (borrar `players.txt` empieza de cero). Guarda también `server.cfg`. Los archivos de datos contienen tokens: no los compartas.

## Opciones de alojamiento

Referencia: `DISENO.md` y `.kiro/specs/011-online/design.md`. Los costes son orientativos.

| | A. PC + VPN privada | B. Docker (en casa o alquilado) | C. Servidor alquilado sin Docker |
| --- | --- | --- | --- |
| Qué es | El servidor corre en tu PC Windows; los amigos entran por Tailscale o ZeroTier | Imagen Linux con LÖVE 11.5 y `--server`; en tu PC con la VPN, o en un VPS | LÖVE 11.5 instalado a mano en un VPS Linux y lanzado con systemd |
| Coste | 0 euros | 0 euros en casa; 4 a 6 euros al mes alquilado | 4 a 6 euros al mes |
| Esfuerzo | Bajo: instalar la VPN en tu PC y en cada amigo | Medio: escribir y probar la imagen; en VPS, además administrar el servidor | Medio-alto: instalar LÖVE, servicio, actualizaciones y cortafuegos |
| Seguridad | Buena: solo ven el servidor los invitados a tu red VPN. Sin puertos abiertos en el router | Igual que A en casa con VPN. Alquilado sin VPN queda expuesto a internet | Expuesto a internet salvo que se añada VPN; el tráfico va sin cifrar |
| Disponibilidad | Solo con tu PC encendido | En casa, igual que A; alquilado, siempre encendido | Siempre encendido |
| Cuándo | Probar con 3 a 8 amigos | Ensayar el despliegue real | Cuando haga falta servidor permanente |

Elegida: A (D-119). Se sigue la recomendación del diseño (D-112): gratis, nada abierto en el router, y no alquilar nada hasta que la prueba en casa lo justifique. B y C quedan como referencia si la prueba pide un servidor siempre encendido; no hay Dockerfile.

### Qué pide cada VPN a los amigos

- Tailscale: cuenta (Google, Microsoft, GitHub...), instalar el cliente e invitar a cada amigo a tu red. Cada equipo recibe una IP 100.x.y.z.
- ZeroTier: cuenta, instalar el cliente, unirse a tu red con su ID y que tú los autorices. Cada equipo recibe una IP de la red.

En ambos casos la dirección que escriben los amigos es `IP-de-la-VPN:24680`, y `bind` del servidor es esa IP o `0.0.0.0`. En el cortafuegos de Windows hace falta permitir UDP en el puerto del servidor solo para la interfaz de la VPN. No se abre nada en el router. (ZeroTier no está probado; la guía detallada es solo de Tailscale.)

## Riesgos conocidos

- Sin cifrado: enet no cifra. Los tokens (la identidad de cada jugador) viajan en claro. Solo VPN o red de confianza. Publicar para desconocidos queda fuera de esta Spec.
- Un token no es una contraseña fuerte (R3). Vale para amigos en una red privada.
- Determinismo en Linux: Windows y Linux x64 con LÖVE 11.5 dieron los mismos resultados (tarea 2, `tools/compare_determinism.ps1`), salvo `randomNormal`, que el juego no usa. No se ha comprobado en macOS, ARM ni otras versiones de LÖVE. Un servidor Docker o alquilado debe usar LÖVE 11.5 en x64. Si se cambia de sistema, repetir la comparación antes de abrir el servidor.
- Un solo servidor y un solo proceso: si se cae, los clientes pasan a "sin conexión" y siguen con fotos locales.
- Si se cambian las reglas o el equilibrio hay que subir `rules_version` y actualizar clientes y servidor a la vez; las fotos de otra versión se rechazan.
- Sin probar entre dos PC reales con enet ni con Tailscale real: en local solo se comprobó `bind` a la IP de la red local con `--ping` (tarea 9). La primera prueba de red real es la tarea 10.
