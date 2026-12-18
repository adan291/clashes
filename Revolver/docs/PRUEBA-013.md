# Prueba de la Spec 013: armas con identidad y combos por arma
Tres partidas, unos 30 minutos. Juega como jugarías normalmente; no hace falta ganar. Al terminar, contesta las preguntas del final con tus palabras (aquí o en el chat).

## Cómo arrancar
Con el exe:
1. Descomprime `D:\Clashes\Revolver\build\Revolver-windows.zip` entero en una carpeta.
2. Abre PowerShell en esa carpeta y usa las órdenes de cada partida. Si Windows avisa: "Más información" y "Ejecutar de todas formas".

Con LÖVE, desde `D:\Clashes`: `& "C:\Program Files\LOVE\lovec.exe" Revolver` seguido de las mismas opciones.

`--char` salta la selección y abre la carga del primer duelo; Espacio la cierra y empieza. Cada partida es una racha hasta perder.

## Las tres partidas
1. **Trilladora**: `.\Revolver.exe --char chico --weapon gatling`
   - 6 recámaras, recarga de 1 turno y -3 de salud (El Chico empieza con 17; la selección dice 20, es un fallo conocido).
   - Tras cada ráfaga queda **CALIENTE** (sello sobre el tambor): ese turno no dispara. Eliges "[Espacio] Esperar (se enfría)" o "[R] Recargar (usa este turno)", que no cuesta el turno siguiente.
   - Solo una mecha de Dinamita encendida a la vez.
2. **Carabina con La Viuda**: `.\Revolver.exe --char viuda --weapon carbine`
   - Palanca: "[G] Palanca: saltar X" salta la recámara que toca, una vez por turno, sin perder el turno.
   - La Viuda solo recarga gratis cuando no le queda ninguna bala (con el revólver era con 1).
   - Combo propio, Cuenta atrás: una Dinamita en la última recámara cargada estalla al recargar.
3. **Recortada con combos**: `.\Revolver.exe --char juana --weapon shotgun --add fuego,dinamita`
   - Fuego y Dinamita salen en la cartuchera: cárgalas en los dos caños (un cordón con chispa las une).
   - Mecha corta (Fuego junto a Dinamita) solo salta si disparas los dos caños a la vez (D).
   - Salto de plata no existe con la Recortada.
   - Con la Trilladora, la Mecha corta no adelanta la mecha: deja la quemadura en 3 turnos.

En todas: mira lo que dice el botón de recarga antes de pulsarlo.

## Preguntas
Partida 1 (Trilladora: personaje, racha, en qué duelo caíste):
>
Partida 2 (La Viuda con Carabina: racha, en qué duelo caíste):
>
Partida 3 (Recortada: personaje, racha, en qué duelo caíste):
>
1. ¿La Trilladora se siente fuerte? ¿El rival tuvo siempre ocasión de responder?
>
2. ¿Entendiste el turno caliente sin leer el registro?
>
3. ¿La Carabina se juega distinto del revólver?
>
4. ¿Usaste la palanca a propósito? ¿Para qué? (Para la propuesta: ¿se queda, se limita o se quita?)
>
5. ¿Se entiende por qué la Mecha corta hace otra cosa con la Trilladora o la Recortada?
>
6. ¿El botón de recarga dijo siempre lo que costaba?
>
7. Algo que no entendiste o que quitarías:
>
