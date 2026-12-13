# Compara dos salidas de "--determinism" (Spec 011 R1.5). Ignora las lineas que empiezan por "#".
# Uso: powershell -File Revolver\tools\compare_determinism.ps1 det-windows.txt det-linux.txt
# Exit 0 si coinciden; 1 si difieren (muestra las primeras diferencias y cuantas hay por tipo).
# Las lineas "normal" (randomNormal) se cuentan aparte: el juego no usa randomNormal.
# Solo ASCII en este archivo: PowerShell 5.1 lee los .ps1 sin BOM como ANSI.
param([Parameter(Mandatory = $true)][string]$A, [Parameter(Mandatory = $true)][string]$B)
$ErrorActionPreference = "Stop"
$la = @(Get-Content $A | Where-Object { $_ -notmatch "^#" })
$lb = @(Get-Content $B | Where-Object { $_ -notmatch "^#" })
Get-Content $A | Where-Object { $_ -match "^#" } | Select-Object -First 1 | ForEach-Object { Write-Output "A: $_" }
Get-Content $B | Where-Object { $_ -match "^#" } | Select-Object -First 1 | ForEach-Object { Write-Output "B: $_" }
if ($la.Count -ne $lb.Count) { Write-Output "Numero de lineas distinto: $($la.Count) frente a $($lb.Count)" }
$n = [Math]::Min($la.Count, $lb.Count)
$byKind = @{}
$shown = 0
for ($i = 0; $i -lt $n; $i++) {
    if ($la[$i] -cne $lb[$i]) {
        $kind = ($la[$i] -split " ")[0]
        $byKind[$kind] = 1 + [int]$byKind[$kind]
        if ($shown -lt 5) {
            Write-Output "Linea $($i + 1):"
            Write-Output "  A: $($la[$i])"
            Write-Output "  B: $($lb[$i])"
            $shown++
        }
    }
}
if ($byKind.Count -eq 0 -and $la.Count -eq $lb.Count) {
    Write-Output "COINCIDEN: $n lineas iguales"
    exit 0
}
$byKind.GetEnumerator() | ForEach-Object { Write-Output "Difieren $($_.Value) lineas de tipo '$($_.Key)'" }
if ($byKind.Count -eq 1 -and $byKind.ContainsKey("normal") -and $la.Count -eq $lb.Count) {
    Write-Output "SOLO DIFIERE randomNormal (el juego no lo usa)"
}
Write-Output "NO COINCIDEN"
exit 1
