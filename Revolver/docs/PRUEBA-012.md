# Prueba de la Spec 012: combos, sucesos y balas de arma

Tres partidas, unos 30 minutos. Juega como jugarías normalmente; no hace falta ganar. Al terminar, rellena las respuestas al final de este archivo con tus palabras.

## Cómo arrancar

Con el exe (lo que se reparte):

1. Descomprime `Revolver\build\Revolver-windows.zip` entero en una carpeta.
2. Doble clic en `Revolver.exe`. Si Windows avisa: "Más información" y "Ejecutar de todas formas".

Para elegir personaje y arma aunque no estén desbloqueados, abre PowerShell en esa carpeta:

```powershell
.\Revolver.exe --char viuda --weapon gatling
```

Con LÖVE, desde `D:\Clashes`:

```powershell
& "C:\Program Files\LOVE\lovec.exe" Revolver
& "C:\Program Files\LOVE\lovec.exe" Revolver --char viuda --weapon gatling
```

`--char` salta la selección y abre la carga del primer duelo: Espacio la cierra y empieza. Personajes: `chico`, `tahur`, `viuda`, `predicador`, `juana`. Armas: `revolver`, `shotgun` (Recortada), `carbine` (Carabina), `gatling` (Trilladora). El exe guarda en `%APPDATA%\revolver\` y `lovec` en `%APPDATA%\LOVE\revolver\`: son guardados distintos.

## Las tres partidas

1. **El personaje que quieras, con revólver.** Sirve de referencia.
2. **La Viuda con la Trilladora** (`--char viuda --weapon gatling`). Empieza con 10 de salud (19 - 9).
3. **Otro personaje con la Trilladora** (por ejemplo `--char juana --weapon gatling`). Si la Trilladora te cansa, usa la Recortada (`shotgun`).

Cada partida es una racha hasta perder.

## Qué mirar

- **Cartel de última bala.** Con La Viuda, al quedarte con 1 bala o ninguna sale "ÚLTIMA BALA: RECARGA" y recarga gratis. ¿Se entiende por qué recarga?
- **Sucesos (desde el duelo 3).** Cartel "SUCESO" con el aviso y "Al rival le pasa lo mismo". Cuando llega, eliges [1] gastar una bala (la recámara sale resaltada) o [2] el castigo (salud o quemadura). Son Bandidos, Estampida, Granero y Cazarrecompensas. Los jefes y los duelos con condición no tienen suceso: es lo esperado. ¿El pago se entiende antes de elegir?
- **Combos.** Mecha corta (Fuego junto a Dinamita), Nudo (Lazo junto a Punta hueca) y Salto de plata (Plata delante de un hueco). En la carga, un cordón con chispa une las dos recámaras de la pareja. Al saltar sale un texto flotante y una línea en el registro. ¿Ves la marca y entiendes cuándo saltó?
- **Cerrar sin girar (G), solo con el revólver (partida 1).** En la recarga, el botón "[G] Cerrar sin girar" cierra el tambor sin girarlo, a cambio de un giro. ¿Lo has usado y te ha servido?
- **Balas de arma.** En la recompensa tras ganar un duelo puede salir la bala propia del arma: Trébol (revólver), Postas (Recortada), Cierre (Carabina) y Metralla (Trilladora). ¿Te ha hecho cambiar el orden del tambor?
- **Trilladora con -9.** Anota en qué duelo caes y si la recarga de 3 turnos con poca salud se siente injusta o débil.

## Respuestas

Partida 1 (personaje, arma, racha, en qué duelo caíste):

>

Partida 2 (La Viuda con Trilladora; racha y en qué duelo caíste):

>

Partida 3 (personaje, arma, racha, en qué duelo caíste):

>

1. ¿Has montado alguna pareja de combo a propósito? ¿Entendiste cuándo saltó?

>

2. ¿Algún suceso te hizo cambiar lo que ibas a hacer en tu turno?

>

3. ¿Has cerrado alguna recarga sin girar?

>

4. ¿La Viuda ya no se siente la peor?

>

5. ¿La Trilladora con -9 de salud se siente débil o injusta? ¿En qué duelo caíste con ella?

>

6. Algo que no entendiste, o que quitarías (un suceso, un combo, una bala):

>
