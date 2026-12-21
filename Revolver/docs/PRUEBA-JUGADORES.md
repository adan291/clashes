# Prueba con jugadores nuevos

Sustituye como prueba principal a `PRUEBA-012.md` hasta `PRUEBA-016-017.md` (se conservan como referencia). Mide sensaciones, no funciones: si se entiende lo que pasó, si perder parece justo y si apetece otra partida.

Versión: `build\Revolver-windows.zip` del 2026-12-21 (`rules_version` 42, partes 1 y 2 de Spec 018). Todos los jugadores con el mismo zip.

## Para quien organiza

1. Busca de 3 a 5 personas que no hayan visto el juego. Una sesión por persona, de 30 a 40 minutos.
2. Antes de empezar dile solo esto: "Es un juego de duelos del Oeste. El tambor del revólver es tu mazo. Juega como quieras; si te atascas, piensa en voz alta". Nada más: ni reglas, ni teclas, ni consejos.
3. El jugador descomprime el zip y abre `Revolver.exe` con doble clic (si Windows avisa: "Más información" y "Ejecutar de todas formas"). Sin opciones de arranque: empieza como un jugador real, desde la selección.
4. Siéntate detrás y no hables. Si pregunta algo, contesta "¿Qué crees tú?". Solo intervienes si lleva más de 2 minutos bloqueado; apúntalo como fallo.
5. Apunta en la tabla de abajo lo que veas, con el minuto. Lo más valioso: dónde duda, qué lee en voz alta, cuándo se queja del azar y cuándo sonríe o se inclina hacia la pantalla.
6. A los 30 minutos dile que puede parar. Apunta si sigue jugando y cuánto tiempo.
7. Al final, las preguntas de cierre, en este orden y sin explicar nada antes.

## Notas de observación (una tabla por jugador)

Jugador: ______  Fecha: ______  ¿Ha jugado a deckbuilders o roguelikes? ______

| Min. | Pantalla | Qué hizo o dijo | ¿Duda, queja, fallo o gusto? |
| --- | --- | --- | --- |
| | | | |

Marca también, sí o no:

- [ ] Entendió sin ayuda que el tambor gira pero el orden se conserva.
- [ ] Cambió el orden de las balas a propósito, no al azar.
- [ ] Dijo o mostró que una derrota fue "mala suerte" (anota cuál).
- [ ] Probó más de un personaje o más de un arma.
- [ ] Siguió jugando después de decirle que podía parar.

## Preguntas de cierre

1. Cuéntame qué pasó en el último duelo, disparo a disparo.
2. ¿Hubo algún momento en que no entendiste lo que pasaba? ¿Cuál?
3. Cuando perdiste, ¿fue culpa tuya, del rival o de la suerte? ¿Por qué?
4. ¿Qué decisión te costó más tomar?
5. ¿Qué arma o personaje te gustó más? ¿Cuál no volverías a coger?
6. ¿Jugarías otra partida mañana sin que nadie te lo pidiera? Del 0 al 10.
7. Si tuvieras que contárselo a un amigo en una frase, ¿qué le dirías?

## Lo que ya sabemos (no hace falta apuntarlo)

- La selección enseña la salud sin el -3 de la Trilladora.
- La Horca funciona con fotos locales y pistoleros del pueblo; no hay servidor.
- Música y sonido sin revisar.
- **Recortada (Spec 018):** primer turno descarga los dos caños (si empieza el jugador); combo "Dos tiempos" (Fogueo en caño 2: +4 escudo al recargar); en "Al azar" el rival empieza primero (y descarga si tiene Recortada).

## Para decidir después (solo el organizador)

No preguntes por esto a los jugadores: dedúcelo de lo que observes. Si ninguno llega a una de estas cosas (la Carabina, "Al azar", El Juez, la Recortada en "Al azar"), pruébala tú después con `PRUEBA-013.md` o `PRUEBA-016-017.md` y anótalo aparte.

| Cuestión | Qué mirar |
| --- | --- |
| D-207 (Spec 018): en "Al azar" con la Recortada, que dispare primero el rival | Si alguien entra en "Al azar" y sale la Recortada, ¿gana sin esfuerzo y se aburre? ¿O el primer turno doble da un inicio memorable? |
| La Palanca (Spec 013): se queda, se limita o se quita | ¿Alguien la usa? ¿Para qué? ¿La entiende sin ayuda? |
| El Predicador (D-193, propuesta 3) y cómo se desbloquea | ¿Alguien lo nota bloqueado o lo busca? Si lo juega, ¿le parece flojo? |
| El Juez y el desbloqueo de la Trilladora (D-193, propuesta 2) | ¿Hasta qué duelo llega cada jugador? ¿Ve El Juez? ¿Le parece inalcanzable? |

## Resultado

Al terminar, pasar las notas a `BITACORA.md` con la petición: `Pasa las respuestas de docs/PRUEBA-JUGADORES.md a BITACORA.md y propón cambios.` Las cuatro cuestiones de arriba se deciden en `DECISIONES.md` antes de abrir la Spec 018.
