# Genera una version jugable de Revolver para Windows en Revolver\build\Revolver\
# Uso: powershell -File Revolver\tools\build.ps1
# Resultado: carpeta con Revolver.exe, las DLL de LOVE y las licencias, y un zip para enviar.
# Solo ASCII en este archivo: PowerShell 5.1 lee los .ps1 sin BOM como ANSI.
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
$loveDir = if ($env:LOVE_DIR) { $env:LOVE_DIR } else { "C:\Program Files\LOVE" }
if (-not (Test-Path "$loveDir\love.exe")) { Write-Output "ERROR: no se encuentra love.exe en $loveDir"; exit 2 }

$build = Join-Path $root "build"
$out = Join-Path $build "Revolver"
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Force $out | Out-Null

# 1. Archivo .love: un zip con el juego. Solo lo necesario para jugar (sin pruebas, docs ni herramientas).
#    Las rutas internas usan "/" (LOVE no lee bien las "\" que pone Compress-Archive en PowerShell 5.1).
$lovePath = Join-Path $build "revolver.love"
if (Test-Path $lovePath) { Remove-Item $lovePath -Force }
$include = @("conf.lua", "main.lua", "src", "assets")
$zip = [System.IO.Compression.ZipFile]::Open($lovePath, "Create")
try {
    foreach ($item in $include) {
        $full = Join-Path $root $item
        $files = if (Test-Path $full -PathType Leaf) { @(Get-Item $full) } else { Get-ChildItem $full -Recurse -File }
        foreach ($f in $files) {
            $name = $f.FullName.Substring($root.Length + 1).Replace("\", "/")
            [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $name, "Optimal")
        }
    }
} finally { $zip.Dispose() }

# 2. Exe fusionado: love.exe seguido del .love (metodo oficial de LOVE para distribuir en Windows).
function Fuse($exe, $target) {
    $a = [IO.File]::ReadAllBytes($exe); $b = [IO.File]::ReadAllBytes($lovePath)
    $s = [IO.File]::Create($target)
    try { $s.Write($a, 0, $a.Length); $s.Write($b, 0, $b.Length) } finally { $s.Dispose() }
}
Fuse "$loveDir\love.exe" (Join-Path $out "Revolver.exe")

# 3. DLL de LOVE y licencias.
Get-ChildItem $loveDir -Filter *.dll | Copy-Item -Destination $out
Copy-Item "$loveDir\license.txt" (Join-Path $out "LICENCIA-LOVE.txt")
New-Item -ItemType Directory -Force (Join-Path $out "licencias") | Out-Null
Copy-Item (Join-Path $root "assets\LICENSES.md") (Join-Path $out "licencias\LICENSES.md")
Get-ChildItem (Join-Path $root "assets") -Recurse -File | Where-Object { $_.Name -match "OFL|credits|LICEN" -or $_.DirectoryName -match "licencias" } |
    ForEach-Object { Copy-Item $_.FullName (Join-Path $out "licencias\$($_.Name)") }
$guide = Join-Path $root "docs\PROBAR.txt"
if (Test-Path $guide) { Copy-Item $guide (Join-Path $out "LEEME.txt") }

# 4. Comprobacion: la misma version fusionada con la consola arranca, llega a un duelo y sale con 0.
$check = Join-Path $build "check"
if (Test-Path $check) { Remove-Item $check -Recurse -Force }
New-Item -ItemType Directory -Force $check | Out-Null
Get-ChildItem $loveDir -Filter *.dll | Copy-Item -Destination $check
Fuse "$loveDir\lovec.exe" (Join-Path $check "revolver-check.exe")
& (Join-Path $check "revolver-check.exe") --char chico --seed 1 --keys "space,wait,space" --frames 60
$code = $LASTEXITCODE
Remove-Item $check -Recurse -Force
if ($code -ne 0) { Write-Output "ERROR: la version generada no arranca (exit $code)"; exit 1 }

# 5. Zip para enviar.
$zipOut = Join-Path $build "Revolver-windows.zip"
if (Test-Path $zipOut) { Remove-Item $zipOut -Force }
[System.IO.Compression.ZipFile]::CreateFromDirectory($out, $zipOut, "Optimal", $true)

$mb = "{0:N1}" -f ((Get-Item $zipOut).Length / 1MB)
Write-Output "LISTO: $out"
Write-Output "Para enviar: $zipOut ($mb MB)"
exit 0
