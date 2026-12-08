# Comprobacion completa de Revolver: pruebas, arranque con captura y simulacion.
# Uso: powershell -File Revolver\tools\check.ps1   (exit 0 si todo pasa)
# LOVE_BIN puede apuntar a otro lovec.exe; por defecto, la instalacion estandar.
# Solo ASCII en este archivo: PowerShell 5.1 lee los .ps1 sin BOM como ANSI.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$lovec = if ($env:LOVE_BIN) { $env:LOVE_BIN } else { "C:\Program Files\LOVE\lovec.exe" }
if (-not (Test-Path $lovec)) { Write-Output "ERROR: no se encuentra lovec.exe en $lovec"; exit 2 }

$failures = @()
function Step($name, [scriptblock]$body) {
    Write-Output "== $name"
    & $body
    if ($LASTEXITCODE -ne 0) { $script:failures += "$name (exit $LASTEXITCODE)" }
}

Step "Pruebas" { & $lovec $root --test }

$shot = "check.png"
$shotPath = Join-Path $env:APPDATA "LOVE\revolver\$shot"
if (Test-Path $shotPath) { Remove-Item $shotPath }
Step "Arranque y captura" { & $lovec $root --frames 30 --shot $shot }
if (-not (Test-Path $shotPath)) { $failures += "Captura no generada en $shotPath" }
else { Write-Output "Captura: $shotPath" }

Step "Simulacion" { & $lovec $root --sim 200 }

if ($failures.Count -gt 0) {
    Write-Output "FALLOS:"; $failures | ForEach-Object { Write-Output " - $_" }
    exit 1
}
Write-Output "TODO CORRECTO"
exit 0
