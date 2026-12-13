# Copia y restauracion de los datos del servidor de Revolver (Spec 011, tarea 9).
# Solo ASCII en este archivo: PowerShell 5.1 lee los .ps1 sin BOM como ANSI.
#
# Copia (crea <Destino>\revolver-AAAAMMDD-HHmmss con server_data y server.cfg):
#   powershell -File Revolver\tools\backup_server.ps1
#   powershell -File Revolver\tools\backup_server.ps1 -Destino D:\copias
# Restaurar (el estado actual se aparta antes, no se borra):
#   powershell -File Revolver\tools\backup_server.ps1 -Restaurar D:\copias\revolver-20261211-2130
#
# Parar el servidor antes de copiar o restaurar. Los datos contienen tokens: no los compartas.
# -Base permite usar otra carpeta de guardado (pruebas); por defecto %APPDATA%\LOVE\revolver.
param(
    [string]$Destino = (Join-Path $env:USERPROFILE "copias-revolver"),
    [string]$Restaurar = "",
    [string]$Base = (Join-Path $env:APPDATA "LOVE\revolver"),
    [string]$DataDir = "server_data"
)
$ErrorActionPreference = "Stop"
$datos = Join-Path $Base $DataDir
$cfg = Join-Path $Base "server.cfg"
$sello = Get-Date -Format "yyyyMMdd-HHmmss"

$vivo = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match "^(lovec?|Revolver)$" }
if ($vivo) { Write-Output "AVISO: hay procesos de LOVE o Revolver abiertos. Si uno es el servidor, paralo para no copiar archivos a medias." }

if ($Restaurar -ne "") {
    $origenDatos = Join-Path $Restaurar $DataDir
    if (-not (Test-Path $origenDatos)) { Write-Output "ERROR: no existe $origenDatos"; exit 2 }
    if (Test-Path $datos) {
        $apartado = "$datos.antes-$sello"
        Move-Item $datos $apartado
        Write-Output "Estado actual apartado en $apartado"
    }
    Copy-Item $origenDatos $datos -Recurse
    $origenCfg = Join-Path $Restaurar "server.cfg"
    if (Test-Path $origenCfg) {
        if (Test-Path $cfg) { Copy-Item $cfg "$cfg.antes-$sello" }
        Copy-Item $origenCfg $cfg -Force
    }
    Write-Output "Restaurado desde $Restaurar en $Base"
    exit 0
}

if (-not (Test-Path $datos)) { Write-Output "ERROR: no existe $datos (el servidor aun no ha guardado nada)"; exit 2 }
$carpeta = Join-Path $Destino "revolver-$sello"
New-Item -ItemType Directory -Path $carpeta -Force | Out-Null
Copy-Item $datos (Join-Path $carpeta $DataDir) -Recurse
if (Test-Path $cfg) { Copy-Item $cfg $carpeta }
$n = (Get-ChildItem $carpeta -Recurse -File | Measure-Object).Count
Write-Output "Copia creada en $carpeta ($n archivos)"
