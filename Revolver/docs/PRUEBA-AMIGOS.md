# Prueba con amigos

Spec 011, tarea 10, en dos fases (D-120). Los probadores solo instalan el juego: nada de VPN, cuentas ni configuración.

## Fase 1: sin conexión (ahora)

Sin servidor. El juego usa fotos locales y los pistoleros del pueblo.

### Para quien organiza

1. Genera el exe si hace falta: `powershell -File Revolver\tools\build.ps1`. Ya existe `Revolver\build\Revolver-windows.zip`.
2. Envía el zip a 3 a 8 amigos y la plantilla de notas de abajo.
3. Todos deben usar el mismo zip. Si cambias algo del juego, genera otro y avisa.

### Para los amigos

1. Descomprimir el zip y abrir `Revolver.exe`. No hay nada más que instalar.
2. Jugar varias partidas a lo largo de unos días, a su ritmo. Mirar La Horca y el desafío del día.
3. Anotar lo que ocurra. Cualquier cosa que no se entienda en 10 segundos cuenta como fallo.

### Plantilla de notas

| Fecha | Jugador | Pantalla | Qué pasó | Qué esperaba |
| --- | --- | --- | --- | --- |
| | | | | |

### Fallos

| Fecha | Jugador | Qué hacía | Qué falló (texto en pantalla, cuelgue) | ¿Se repite? |
| --- | --- | --- | --- | --- |
| | | | | |

### Preguntas finales para cada amigo

- ¿Jugaste otra partida sin que te lo pidieran? ¿Cuántas?
- ¿Qué fue lo primero que no entendiste?
- ¿Qué te hizo querer seguir o dejarlo?

### Cierre de la fase 1

El usuario decide si se pasa a la fase 2. Anotarlo en `DECISIONES.md`.

## Fase 2: en línea (solo con el visto bueno de la fase 1)

Pendiente de decidir cómo se aloja el servidor y cómo se conectan los amigos desde el propio juego, sin instalar nada más. Hoy el tráfico no va cifrado (D-105), así que antes hay que elegir cifrado o un proveedor que lo proteja. `SERVIDOR.md` queda como referencia para pruebas propias.

Al cerrar la fase 2 se rellenarán: fotos rechazadas (motivo del `server.log`), cifras de la semana y la decisión sobre el directo.
