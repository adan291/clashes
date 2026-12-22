# Estado de Revolver

22 de diciembre de 2026. Balance congelado en las reglas 46 (D-220) hasta la prueba con jugadores. Ver [informe de balance](BALANCE_46.md) e [historial](BITACORA.md).

## Paquete de prueba

Para comprobar o generar paquetes en Windows, abre [Empaquetar.cmd](../Empaquetar.cmd). El menú también se ejecuta en Git Bash con `bash Revolver/tools/empaquetar.sh` desde la raíz.

Distribuir `build/v46-20261222-150810-181/Revolver-windows.zip`. La compilación de las 15:02 era intermedia y el ZIP de la raíz de build corresponde a la versión 42. Ver [generación y verificación](GENERAR-ZIP-WINDOWS.md) y [prueba con jugadores](PRUEBA-JUGADORES.md).

## Verificación

- `check.ps1` completo correcto con 1463 pruebas. Cero desempates en 302 884 duelos PvE. Relación de medianas de 2,00, en el límite.
- 14 de 16 parejas jugables vencen a El Juez en el 5–15 % de las partidas. La Viuda con Revólver queda en 4,7 % y El Tahúr con Trilladora en 15,2 %.
- Al azar gana el 58,9 % global y el 47,8 % con Recortada. Con 8000 semillas de Recortada se obtiene el 46,6 %.
- En la prueba dirigida, Plomo y Fogueo en descarga doble ganan 67 de 2000 Caminos, todos con La Viuda. El bot habitual gana 203. El uso espontáneo de Dos tiempos sigue siendo muy bajo.

## Qué observar

Comprobar el primer tramo con las armas desbloqueables, la lectura del Nudo del Trampero, la tecla F y el salto de dificultad de La Viuda con Revólver. Con el bot, Recortada y Carabina siguen ganando el primer duelo el 100 % de las veces.
