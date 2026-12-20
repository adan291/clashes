# Prueba de la Spec 015: pulido de partidas y pantalla
Guía conjunta de las Specs 014 y 015. Cuatro partes, unos 60 minutos. Juega como jugarías normalmente; no hace falta ganar. Al terminar, contesta las preguntas del final con tus palabras (aquí o en el chat).

## Qué ha cambiado desde la prueba anterior

### De la Spec 014 (Trilladora de 9, rarezas y datos)
- Todos los números de salud y daño están multiplicados por 2 (El Chico empieza con 40 y el Plomo hace 4). Las partidas deberían durar igual.
- La Trilladora tiene 9 recámaras, dispara 3 balas por ráfaga, hace 1 de daño menos por impacto ("punta fina") y -6 de salud máxima. Se dibuja como una corona de 3 grupos de 3 en la carga y en el duelo.
- Cada bala de las ofertas tiene rareza: Común, Poco común, Rara o Legendaria, con su marco y su nombre en la tarjeta. Las recompensas de jefe dan más balas raras.
- Las balas, armas, combos y rarezas están en `src/data/` y hay una guía para cambiarlas: `docs/COMO-CAMBIAR.md`.

### De la Spec 015 (pulido de partidas y pantalla)
- **Recortada y Lazo:** ya no puedes dejar sin actuar a un rival en todo el duelo con Lazo en ambos caños. Después de cada Lazo el rival tiene un turno de Respiro (se suelta: el Lazo no le sujeta ese turno). El registro dice "se suelta".
- **Primer turno:** quien empieza (hoy el jugador) solo dispara 1 recámara en su primer turno. La carga avisa "Primer turno: un solo disparo" y el botón de disparar dice "(primer turno)". Después, disparar normal.
- **El Tahúr:** su Corte ahora funciona con cualquier arma (no solo con el revólver). Tecla C, elige dirección (1 o 2). Texto del rasgo por arma; con la Recortada no puede usarlo en el primer turno de un solo disparo.
- **La Viuda:** su recarga gratis cierra sin girar el tambor (conserva el orden de tus balas). El texto del rasgo lo explica y el botón dice "Cerrar (sin girar)".
- **Ventana y fondo:** ventana redimensionable, maximizable y pantalla completa con F11; opción "Píxel exacto" (sí, escala entera con bandas; no, escala libre). Los combates tienen fondo: pueblo, desierto, vía del tren y jefes.
- **Evento de mejora:** nuevo evento del camino, El Armero, que ofrece mejorar el Plomo (+2 de daño) o el Fogueo (+2 de escudo) pagando una bala u 8 de salud máxima. La mejora dura toda la partida. Las balas mejoradas llevan una marca en su tarjeta, en el tambor y en la cartuchera.

## Cómo arrancar
Con el exe:
1. Descomprime `D:\Clashes\Revolver\build\Revolver-windows.zip` entero en una carpeta.
2. Abre PowerShell en esa carpeta y usa las órdenes de cada partida. Si Windows avisa: "Más información" y "Ejecutar de todas formas".

Con LÖVE, desde `D:\Clashes`: `& "C:\Program Files\LOVE\lovec.exe" Revolver` seguido de las mismas opciones.

`--char` salta la selección y abre la carga del primer duelo; Espacio la cierra y empieza. Cada partida es una racha hasta perder.

## Las cuatro partes

### 1. Recortada y Lazo
`.\Revolver.exe --char chico --weapon shotgun`
- Carga Lazo en ambos caños.
- En el primer turno, dispara 1 bala (aviso en la carga, botón "Disparar uno (primer turno)"). El rival no puede actuar.
- Recarga. El rival tiene un turno de Respiro (se suelta: el Lazo no le sujeta). El cartel de arriba dice "Suelto" y el panel "Ahora" también.
- Vuelve a disparar los dos Lazos. El rival no puede actuar este turno, pero tendrá otro Respiro después.
- Fíjate: ya no puedes dejar sin actuar al rival en todo el duelo.

### 2. El Tahúr y La Viuda
**El Tahúr con Carabina:**
`.\Revolver.exe --char tahur --weapon carbine`
- El Tahúr usa Corte con cualquier arma. Tecla C, dirección 1 o 2 (adelante o atrás).
- Fíjate en el texto del rasgo: dice "Corte (rifle): pasa a la siguiente sin girar".
- En el primer turno (un solo disparo), el Corte no funciona. Después sí.
- Juega hasta probar el Corte varias veces.

**La Viuda con revólver:**
`.\Revolver.exe --char viuda`
- Su recarga gratis cierra sin girar (conserva el orden). El botón dice "Cerrar (sin girar)".
- Monta una carga con un orden bueno. Cuando te quede 1 bala o ninguna, se recarga gratis y sin girar: el orden se conserva.
- Fíjate en el texto del rasgo: "Recarga gratis sin balas. Cierra sin girar."

### 3. Ventana y fondo
`.\Revolver.exe --char chico`
- Juega un duelo y fíjate en el fondo: rectángulos de colores con animación lenta (pueblo, desierto, vía del tren según el tramo).
- Opciones > Vídeo: prueba "Píxel exacto" Sí (escala entera, bandas) y No (escala libre). Redimensiona la ventana. Maximiza.
- Pulsa F11 (pantalla completa sin bordes). Vuelve a pulsar F11 para salir.
- Cierra el juego y vuelve a abrirlo: debe recordar el tamaño, la posición y si estaba maximizado.

### 4. Las partes de la Spec 014
**Trilladora:**
`.\Revolver.exe --char chico --weapon gatling`
- Mira la carga: 9 recámaras en 3 grupos de 3. La marca de la ráfaga cubre las 3 que salen en el próximo disparo.
- Tras cada ráfaga queda CALIENTE: ese turno esperas o recargas (1 turno).
- Fíjate en el registro: "3 de daño a R (4 -1 punta fina)".
- Si puedes, juega hasta ver a El Molinero (rival con Trilladora, 40 de salud).

**Revólver y rarezas:**
`.\Revolver.exe --char chico`
- En cada recompensa, el vendedor y la diligencia mira el marco y el nombre de cada bala: gris pardo Común, verde Poco común, azul Rara, naranja Legendaria. El Plomo y el Fogueo no llevan rareza.
- La recompensa del jefe del duelo 5 (4 balas) reparte más balas Raras y Legendarias.
- Si sale El Armero (nuevo evento del camino), elige mejorar el Plomo o el Fogueo pagando una bala u 8 de salud máxima. Las balas mejoradas llevan una marca "+2" en rojo en su tarjeta, en el tambor y en la cartuchera. La mejora dura toda la partida.

**Cambiar una bala y un arma con la guía:**
Abre `docs/COMO-CAMBIAR.md` y haz solo estas dos cosas, sin ayuda de nadie.
- Copia la carpeta del juego fuera del repositorio: `robocopy D:\Clashes\Revolver C:\Temp\revolver-prueba /E /XD build .agents` (robocopy avisa con códigos de salida 0 a 7 aunque salga bien). Trabaja en esa copia, no en `D:\Clashes\Revolver`.
- Bala (tema 1): cambia el daño del Plomo (`src/data/bullets.lua`, `plomo`, `amount`) de 4 a 6.
- Arma (tema 3): cambia el `damage_mod` de la Trilladora (`src/data/weapons.lua`, `gatling`) de -1 a 0.
- Juega un duelo en la copia: `& "C:\Program Files\LOVE\lovec.exe" C:\Temp\revolver-prueba --char chico --weapon gatling`. Mira si la tarjeta del Plomo dice 6 y si el registro ya no dice "punta fina".
- Opcional: `powershell -File C:\Temp\revolver-prueba\tools\check.ps1` en la copia. Debe fallar con pruebas que esperan el número viejo; la guía lo explica en "Qué pasa en las pruebas al cambiar un número".

## Preguntas

### Recortada y Lazo (parte 1)
Partida (racha, en qué duelo caíste):
>

1. ¿Se entiende el Respiro? ¿Se nota cuándo el rival está suelto y cuándo no?
>

2. ¿El Lazo sigue siendo útil pero ya no deja sin actuar al rival en todo el duelo?
>

3. ¿El primer turno de un solo disparo se entiende? ¿Molesta o se siente justo?
>

### El Tahúr y La Viuda (parte 2)
Partida de El Tahúr con Carabina (racha, duelo):
>

Partida de La Viuda con revólver (racha, duelo):
>

4. ¿El Corte de El Tahúr se entiende con la Carabina? ¿Se nota la diferencia con cada arma?
>

5. ¿La recarga sin giro de La Viuda se entiende? ¿Se nota que el orden se conserva?
>

### Ventana y fondo (parte 3)
6. ¿El fondo de los combates se ve bien? ¿Distrae o ayuda?
>

7. ¿La ventana redimensionable y el píxel exacto funcionan? ¿F11 va bien?
>

8. ¿El tamaño y la posición se recuerdan al cerrar y abrir?
>

### Las partes de la Spec 014 (parte 4)
Partida con Trilladora (racha, duelo):
>

Partida con revólver (racha, duelo):
>

9. ¿Se distingue la Trilladora del revólver de un vistazo? ¿Se ve qué tres balas salen en la próxima ráfaga?
>

10. ¿La Trilladora se siente fuerte pero no la mejor siempre? ¿Con 6 menos de salud máxima se sintió frágil?
>

11. ¿Se nota cuándo una bala es rara o legendaria? ¿Apetece más cogerla? ¿Se leen los colores de los marcos?
>

12. ¿Las balas raras y legendarias salen demasiado a menudo, o muy poco?
>

13. ¿Conseguiste cambiar la bala y el arma solo con la guía? ¿Viste el cambio al jugar? ¿Qué paso se te atascó?
>

14. ¿Algo de la guía que no se entiende o que falta?
>

15. Si te salió El Armero, ¿se entiende la mejora? ¿Se ve la marca "+2" en las balas mejoradas?
>

### Fogueo en las ofertas (de la tarea 14, R12)
Un amigo que probó el juego escribió: "Fogueo deberían salir". Hoy el Plomo y el Fogueo no tienen rareza y no salen en recompensas, vendedor ni diligencia (D-159). No se ha cambiado nada hasta saber qué quería decir.

16. ¿Qué quería decir "Fogueo deberían salir"?
- A. Que el Fogueo salga como opción en las recompensas, el vendedor y la diligencia (como Común).
- B. Que el Fogueo se pueda comprar solo en el vendedor, para reponer.
- C. Que el Fogueo es flojo y debería servir para algo más (mejora, número, evento).
- D. Otra cosa.
>

Qué se midió (detalle en `BITACORA.md`, Spec 015 tarea 14): con el Fogueo como Común en las ofertas el bot lo elige el 11,0 % de las veces que se le ofrece (el Plomo no se ofrece; Esquiva y Whisky, 18 %). La racha media baja de 6,95 a 6,85 (todas las armas) y la del revólver de 6,53 a 6,44. Si la respuesta es A, se aplica en otra tarea con tu aprobación.

### General
17. Algo que no entendiste o que quitarías:
>