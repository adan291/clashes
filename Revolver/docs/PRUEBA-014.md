# Prueba de la Spec 014: Trilladora de 9, rarezas y datos
Tres tareas, unos 40 minutos. Juega como jugarías normalmente; no hace falta ganar. Al terminar, contesta las preguntas del final con tus palabras (aquí o en el chat).
## Qué ha cambiado desde la prueba anterior
- Todos los números de salud y daño están multiplicados por 2 (El Chico empieza con 40 y el Plomo hace 4). Las partidas deberían durar igual.
- La Trilladora tiene 9 recámaras, dispara 3 balas por ráfaga, hace 1 de daño menos por impacto ("punta fina") y -6 de salud máxima. Se dibuja como una corona de 3 grupos de 3 en la carga y en el duelo.
- Cada bala de las ofertas tiene rareza: Común, Poco común, Rara o Legendaria, con su marco y su nombre en la tarjeta. Las recompensas de jefe dan más balas raras.
- Las balas, armas, combos y rarezas están en `src/data/` y hay una guía para cambiarlas: `docs/COMO-CAMBIAR.md`.
## Cómo arrancar
Con el exe:
1. Descomprime `D:\Clashes\Revolver\build\Revolver-windows.zip` entero en una carpeta.
2. Abre PowerShell en esa carpeta y usa las órdenes de cada partida. Si Windows avisa: "Más información" y "Ejecutar de todas formas".
Con LÖVE, desde `D:\Clashes`: `& "C:\Program Files\LOVE\lovec.exe" Revolver` seguido de las mismas opciones.
`--char` salta la selección y abre la carga del primer duelo; Espacio la cierra y empieza. Cada partida es una racha hasta perder.
## Las tres partes
1. **Trilladora**: `.\Revolver.exe --char chico --weapon gatling`
   - Mira la carga: 9 recámaras en 3 grupos de 3. La marca de la ráfaga cubre las 3 que salen en el próximo disparo.
   - Tras cada ráfaga queda CALIENTE: ese turno esperas o recargas (1 turno).
   - Fíjate en el registro: "3 de daño a R (4 -1 punta fina)".
   - Si puedes, juega hasta ver a El Molinero (rival con Trilladora, 40 de salud).
2. **Revólver y rarezas**: `.\Revolver.exe --char chico`
   - En cada recompensa, el vendedor y la diligencia mira el marco y el nombre de cada bala: gris pardo Común, verde Poco común, azul Rara, naranja Legendaria. El Plomo y el Fogueo no llevan rareza.
   - La recompensa del jefe del duelo 5 (4 balas) reparte más balas Raras y Legendarias.
3. **Cambiar una bala y un arma con la guía**: abre `docs/COMO-CAMBIAR.md` y haz solo estas dos cosas, sin ayuda de nadie.
   - Copia la carpeta del juego fuera del repositorio: `robocopy D:\Clashes\Revolver C:\Temp\revolver-prueba /E /XD build .agents` (robocopy avisa con códigos de salida 0 a 7 aunque salga bien). Trabaja en esa copia, no en `D:\Clashes\Revolver`.
   - Bala (tema 1): cambia el daño del Plomo (`src/data/bullets.lua`, `plomo`, `amount`) de 4 a 6.
   - Arma (tema 3): cambia el `damage_mod` de la Trilladora (`src/data/weapons.lua`, `gatling`) de -1 a 0.
   - Juega un duelo en la copia: `& "C:\Program Files\LOVE\lovec.exe" C:\Temp\revolver-prueba --char chico --weapon gatling`. Mira si la tarjeta del Plomo dice 6 y si el registro ya no dice "punta fina".
   - Opcional: `powershell -File C:\Temp\revolver-prueba\tools\check.ps1` en la copia. Debe fallar con pruebas que esperan el número viejo; la guía lo explica en "Qué pasa en las pruebas al cambiar un número".
## Preguntas
Partida 1 (Trilladora: racha, en qué duelo caíste):
>
Partida 2 (revólver: racha, en qué duelo caíste):
>
1. ¿Se distingue la Trilladora del revólver de un vistazo? ¿Se ve qué tres balas salen en la próxima ráfaga?
>
2. ¿La Trilladora se siente fuerte pero no la mejor siempre? ¿Con 6 menos de salud máxima se sintió frágil?
>
3. ¿Se nota cuándo una bala es rara o legendaria? ¿Apetece más cogerla? ¿Se leen los colores de los marcos?
>
4. ¿Las balas raras y legendarias salen demasiado a menudo, o muy poco?
>
5. ¿Conseguiste cambiar la bala y el arma solo con la guía? ¿Viste el cambio al jugar? ¿Qué paso se te atascó?
>
6. ¿Algo de la guía que no se entiende o que falta?
>
7. Algo que no entendiste o que quitarías:
>
