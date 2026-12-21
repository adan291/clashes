# Comprobacion completa de Revolver: pruebas, arranque con captura y simulacion.
# Uso: powershell -File Revolver\tools\check.ps1   (exit 0 si todo pasa)
#      powershell -File Revolver\tools\check.ps1 -Rapido   (pruebas y arranques, sin simulacion)
# LOVE_BIN puede apuntar a otro lovec.exe; por defecto, la instalacion estandar.
# Solo ASCII en este archivo: PowerShell 5.1 lee los .ps1 sin BOM como ANSI.
param([switch]$Rapido)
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

# Arranques en pleno juego (Spec 008 R4.1): cada uno debe imprimir RUN OK y dejar su captura.
# Usan su propio archivo de guardado (se borra antes) para no tocar el progreso real.
$saveDir = Join-Path $env:APPDATA "LOVE\revolver"
$checkSave = "check-save.txt"
if (Test-Path (Join-Path $saveDir $checkSave)) { Remove-Item (Join-Path $saveDir $checkSave) }
function Play($name, $file, [string[]]$extra) {
    Write-Output "== $name"
    $path = Join-Path $saveDir $file
    if (Test-Path $path) { Remove-Item $path }
    $out = & $lovec $root --frames 20 --shot $file --savefile $checkSave @extra 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE
    $out | Where-Object { $_ -notmatch "^Sonidos:" } | ForEach-Object { Write-Output $_ }
    if ($code -ne 0) { $script:failures += "$name (exit $code)" }
    elseif (-not ($out -match "^RUN OK")) { $script:failures += "$name (sin RUN OK)" }
    elseif (-not (Test-Path $path)) { $script:failures += "$name (captura no generada)" }
    else { Write-Output "Captura: $path" }
}
Play "Duelo en pleno disparo" "check_disparo.png" @("--char", "chico", "--seed", "1", "--keys", "space,space")
Play "Recarga" "check_recarga.png" @("--char", "chico", "--seed", "1", "--keys", "space,space,r")
Play "Evento del camino" "check_evento.png" @("--char", "chico", "--seed", "1", "--event", "saloon", "--keys", "wait")
Play "Pantalla final" "check_final.png" @("--char", "chico", "--seed", "1", "--final", "--keys", "wait")

if (-not $Rapido) {
    # Simulacion: el aviso FUERA DE RANGO se repite al final, sin hacer fallar el check (R4.2).
    Write-Output "== Simulacion (2000 partidas)"
    $simOut = & $lovec $root --sim 2000 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { $failures += "Simulacion (exit $LASTEXITCODE)" }
    $simOut | ForEach-Object { Write-Output $_ }
    $outOfRange = @($simOut | Where-Object { $_ -match "FUERA DE RANGO" })
    $curveFails = @($simOut | Where-Object { $_ -match "^FALLO DE CURVA" })

    if ($outOfRange.Count -gt 0) {
        Write-Output ""
        Write-Output "AVISO: la simulacion da FUERA DE RANGO respecto a los objetivos de la curva (Spec 009 R5.2), a la relacion de armas, al desbloqueo de la Trilladora (R7.1) o al tope PvP (R7.2); no hace fallar el check (Spec 009 R5.3):"
        $outOfRange | ForEach-Object { Write-Output "  $($_.Trim())" }
        Write-Output ""
    }
    # R5.3: solo falla si un personaje gana menos del 50 % o mas del 99 % del duelo 1.
    if ($curveFails.Count -gt 0) {
        $curveFails | ForEach-Object { $failures += $_.Trim() }
    }
} else {
    Write-Output "(simulacion saltada con -Rapido)"
}

if ($failures.Count -gt 0) {
    Write-Output "FALLOS:"; $failures | ForEach-Object { Write-Output " - $_" }
    exit 1
}
Write-Output "TODO CORRECTO"
exit 0
