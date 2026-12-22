# Genera una version jugable para Windows en build\v<reglas>-<fecha>\
# Uso: powershell -File Revolver\tools\build.ps1
# Resultado: carpeta con Revolver.exe, las DLL de LOVE y las licencias, y un zip para enviar.
# Solo ASCII en este archivo: PowerShell 5.1 lee los .ps1 sin BOM como ANSI.
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
$loveDir = if ($env:LOVE_DIR) { $env:LOVE_DIR } else { "C:\Program Files\LOVE" }
if (-not (Test-Path "$loveDir\love.exe")) { Write-Output "ERROR: no se encuentra love.exe en $loveDir"; exit 2 }
$runtime = (Get-Item -LiteralPath (Join-Path $loveDir "love.exe")).VersionInfo.ProductVersion
if ($runtime -notmatch '^11\.5(\D|$)') { throw "Se necesita LOVE 11.5. Detectado: $runtime" }

$versions = Get-Content -LiteralPath (Join-Path $root "src\data\versions.lua") -Raw
if ($versions -notmatch '(?m)^\s*rules\s*=\s*(\d+),') { throw "Falta la version de reglas" }
$rules = $Matches[1]
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$build = Join-Path $root "build\v$rules-$stamp"
New-Item -ItemType Directory -Path $build -ErrorAction Stop | Out-Null
$out = Join-Path $build "Revolver"
New-Item -ItemType Directory -Path $out | Out-Null

# 1. Archivo .love: un zip con el juego. Solo lo necesario para jugar (sin pruebas, docs ni herramientas).
#    Las rutas internas usan "/" (LOVE no lee bien las "\" que pone Compress-Archive en PowerShell 5.1).
$lovePath = Join-Path $build "revolver.love"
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
function New-RevolverExecutable($exe, $target) {
    $a = [IO.File]::ReadAllBytes($exe); $b = [IO.File]::ReadAllBytes($lovePath)
    $s = [IO.File]::Create($target)
    try { $s.Write($a, 0, $a.Length); $s.Write($b, 0, $b.Length) } finally { $s.Dispose() }
}
New-RevolverExecutable "$loveDir\love.exe" (Join-Path $out "Revolver.exe")

# 3. DLL de LOVE y licencias.
Get-ChildItem $loveDir -Filter *.dll | Copy-Item -Destination $out
Copy-Item "$loveDir\license.txt" (Join-Path $out "LICENCIA-LOVE.txt")
New-Item -ItemType Directory -Force (Join-Path $out "licencias") | Out-Null
Get-ChildItem (Join-Path $root "assets") -Recurse -File | Where-Object { $_.Name -match "OFL|credits|LICEN" -or $_.DirectoryName -match "licencias" } |
    ForEach-Object { Copy-Item $_.FullName (Join-Path $out "licencias\$($_.Name)") }
$guide = Join-Path $root "docs\PROBAR.txt"
Copy-Item -LiteralPath $guide -Destination (Join-Path $out "LEEME.txt")
Set-Content -LiteralPath (Join-Path $out "VERSION.txt") -Value @("rules_version=$rules", "LOVE=$runtime", "build=$stamp") -Encoding ASCII

# 4. Probar el exe real en su carpeta, con un guardado independiente.
$params = "--char chico --seed 1 --keys space,wait,space --frames 60 --savefile build-$stamp.txt"
$proc = Start-Process -FilePath (Join-Path $out "Revolver.exe") -ArgumentList $params -WorkingDirectory $out -WindowStyle Hidden -PassThru
if (-not $proc.WaitForExit(60000)) { throw "El exe no termino en 60 segundos" }
if ($proc.ExitCode -ne 0) { throw "Fallo al arrancar el exe (exit $($proc.ExitCode))" }

# 5. Zip para enviar.
$zipOut = Join-Path $build "Revolver-windows.zip"
[System.IO.Compression.ZipFile]::CreateFromDirectory($out, $zipOut, "Optimal", $true)
$archive = [System.IO.Compression.ZipFile]::OpenRead($zipOut)
try {
    $names = @($archive.Entries | ForEach-Object { $_.FullName.Replace("\", "/") })
    foreach ($file in @("Revolver.exe", "love.dll", "SDL2.dll", "lua51.dll", "LEEME.txt", "VERSION.txt", "LICENCIA-LOVE.txt", "licencias/LICENSES.md")) {
        if ("Revolver/$file" -notin $names) { throw "Falta $file en el ZIP" }
    }
} finally { $archive.Dispose() }
# Usar .NET tambien cuando Windows PowerShell no encuentre Get-FileHash.
$digest = [System.Security.Cryptography.SHA256]::Create()
try {
    $stream = [IO.File]::OpenRead($zipOut)
    try { $hash = [BitConverter]::ToString($digest.ComputeHash($stream)).Replace("-", "") }
    finally { $stream.Dispose() }
} finally { $digest.Dispose() }
Set-Content -LiteralPath "$zipOut.sha256" -Value "$hash  Revolver-windows.zip" -Encoding ASCII

$mb = "{0:N1}" -f ((Get-Item $zipOut).Length / 1MB)
Write-Output "LISTO: $out"
Write-Output "Para enviar: $zipOut ($mb MB)"
exit 0
