# Generar el ZIP de Revolver para Windows

El archivo para compartir se llama **Revolver-windows.zip**. Incluye el ejecutable, las DLL de LÖVE, la guía para jugadores, las licencias y la versión de reglas. Quien lo recibe puede jugar sin instalar LÖVE.

## Aplicación de consola

En Windows, haz doble clic en [Empaquetar.cmd](../Empaquetar.cmd). Usa Git Bash, incluido en Git para Windows, y Windows PowerShell. Si Git está instalado en otra ruta, abre Git Bash en la raíz del repositorio y ejecuta el menú directamente.

```bash
bash Revolver/tools/empaquetar.sh
```

| Opción | Comando sin menú | Resultado |
| --- | --- | --- |
| 1 | `crear` | Genera el EXE, prueba el arranque, crea el ZIP y comprueba su suma. |
| 2 | `rapido` | Ejecuta las pruebas y arranques sin simulaciones. |
| 3 | `completo` | Añade la simulación de 2000 partidas por combinación. |
| 4 | `listar` | Muestra los paquetes con su archivo de suma. |
| 5 | `verificar` | Compara el último ZIP con su suma SHA-256. |
| 6 | `abrir` | Verifica el último ZIP y abre su carpeta. |
| 0 | | Sale del menú. |

Para una distribución nueva, ejecuta 3, revisa el resultado y después usa 1 y 6. La opción 1 por sí sola solo realiza las comprobaciones del paquete. Cada generación conserva los archivos anteriores. La versión congelada para la sesión de jugadores está identificada en [la guía de pruebas](PRUEBA-JUGADORES.md).

También puedes automatizarlo en Git Bash. Si LÖVE está instalado fuera de la ruta habitual, antes de ejecutar estos comandos define `export LOVE_DIR='/d/Herramientas/LOVE'` con tu ruta.

```bash
bash Revolver/tools/empaquetar.sh completo && bash Revolver/tools/empaquetar.sh crear
```

## Preparación

Abre PowerShell en la raíz del repositorio, donde se encuentra la carpeta `Revolver`. El equipo que genera el paquete necesita LÖVE 11.5 para Windows. La instalación usada para las pruebas está en `C:\Program Files\LOVE`. Si está en otra carpeta, indica la ruta de la carpeta que contiene `love.exe`, `lovec.exe`, las DLL y `license.txt` en la misma sesión.

```powershell
$env:LOVE_DIR = 'D:\Herramientas\LOVE'
$env:LOVE_BIN = Join-Path $env:LOVE_DIR 'lovec.exe'
```

Omite esas líneas si tienes la instalación predeterminada.

## Comprobar y empaquetar

```powershell
& .\Revolver\tools\check.ps1
if ($LASTEXITCODE -ne 0) { throw 'Han fallado las comprobaciones' }

& .\Revolver\tools\build.ps1
if ($LASTEXITCODE -ne 0) { throw 'Ha fallado el empaquetado' }
```

Antes de distribuir, revisa los avisos de balance que aparecen aunque las pruebas pasen. Para iterar durante el desarrollo puedes usar `check.ps1 -Rapido`, que omite la simulación. El empaquetado lee la versión de reglas de `src/data/versions.lua`. No altera las reglas ni regenera la huella.

El [script](../tools/build.ps1) crea una carpeta nueva en `Revolver\build\` con versión, fecha y hora. La línea «Para enviar» indica el ZIP exacto. Los paquetes anteriores se conservan.

| Archivo o carpeta | Uso |
| --- | --- |
| `Revolver-windows.zip` | Distribuir a los jugadores. |
| `Revolver-windows.zip.sha256` | Comparar el contenido tras copiar o descargar. |
| `Revolver\` | Probar el juego descomprimido en el equipo de desarrollo. |
| `revolver.love` | Archivo intermedio que se combina con el motor. |

El script empaqueta `main.lua`, `conf.lua`, `src` y `assets`. Comprueba la versión del motor, inicia el ejecutable durante 60 fotogramas con un guardado de prueba y revisa que el ZIP incluya los archivos esenciales. Si falla, consulta el error y vuelve a generar el paquete en una carpeta nueva. Usa únicamente una ejecución que termine con «LISTO» y «Para enviar».

## Verificar el paquete

Este ejemplo comprueba el último ZIP generado con su archivo de suma. También puedes asignar a `$zip` la ruta concreta que imprimió el script.

```powershell
$zip = Get-ChildItem .\Revolver\build\v*\Revolver-windows.zip -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1 -ExpandProperty FullName
if (-not $zip) { throw 'No se encontró el ZIP' }
$esperado = (Get-Content -LiteralPath "$zip.sha256" -Raw).Split(' ')[0]
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $esperado) {
    throw 'La suma del ZIP no coincide'
}
$destino = Join-Path $env:TEMP ("Revolver-" + [guid]::NewGuid())
Expand-Archive -LiteralPath $zip -DestinationPath $destino
Get-Content -LiteralPath (Join-Path $destino 'Revolver\VERSION.txt')
```

Abre la carpeta indicada por `$destino`, entra en `Revolver` y ejecuta `Revolver.exe`. Comprueba que se puede elegir personaje, comenzar un duelo y disparar. Conserva todas las DLL junto al ejecutable. Si Windows bloquea la aplicación, mantén activas las protecciones y consulta al responsable de la distribución. El ejecutable de prueba no lleva firma digital.

## Prueba de balance opcional

Para repetir la prueba de cinco estrategias de Recortada desde el código fuente, ejecuta lo siguiente.

```powershell
$loveDir = if ($env:LOVE_DIR) { $env:LOVE_DIR } else { 'C:\Program Files\LOVE' }
& (Join-Path $loveDir 'lovec.exe') .\Revolver --sim 500 --dos-tiempos
```

La segunda cifra de victorias indica cuántas partidas superaron a El Juez. La [guía de pruebas con jugadores](PRUEBA-JUGADORES.md) recoge qué observar durante una sesión.
