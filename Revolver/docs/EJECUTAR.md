# Ejecutar, comprobar y generar el exe

Todo desde `D:\FrontierGame`, en PowerShell. LÖVE 11.5 instalado en `C:\Program Files\LOVE\` (si está en otra carpeta: variable `LOVE_DIR` para el exe y `LOVE_BIN` para el check).

## Jugar

```powershell
& "C:\Program Files\LOVE\love.exe" Revolver
```

Guardado en `%APPDATA%\LOVE\revolver\` (mejor racha, desbloqueos, opciones, fotos de La Horca).

## Comprobar

```powershell
powershell -File Revolver\tools\check.ps1          # pruebas, arranques en pleno juego y simulación (exit 0 si todo pasa)
& "C:\Program Files\LOVE\lovec.exe" Revolver --test       # solo pruebas
& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000   # simulación con bot
```

Para capturas: `--char ID`, `--weapon ID`, `--seed N`, `--keys space,r,wait`, `--frames N --shot archivo.png` (la captura queda en la carpeta de guardado).

## Generar el exe para probadores

```powershell
powershell -File Revolver\tools\build.ps1
```

Qué hace:
1. Empaqueta `conf.lua`, `main.lua`, `src/` y `assets/` en `Revolver/build/revolver.love` (sin pruebas, documentos ni herramientas).
2. Fusiona `love.exe` con ese archivo en `Revolver/build/Revolver/Revolver.exe`, el método oficial de LÖVE para Windows.
3. Copia las DLL de LÖVE, su licencia (LGPL), las licencias de fuentes y sonidos, y `docs/PROBAR.txt` como `LEEME.txt`.
4. Comprueba que la versión generada arranca y llega a un duelo; si no, sale con error.
5. Crea `Revolver/build/Revolver-windows.zip` (unos 35 MB) para enviar.

`Revolver/build/` está en `.gitignore`: no se versiona.

### Avisos para los probadores

- El exe no está firmado: Windows SmartScreen avisará. "Más información" y "Ejecutar de todas formas". Firmar requiere un certificado de pago; no tiene sentido hasta publicar.
- El exe guarda en `%APPDATA%\revolver\`, no en la carpeta de desarrollo. Cada probador tiene sus propias partidas y fotos.
- Solo Windows de 64 bits. Para Mac o Linux, el probador puede instalar LÖVE 11.5 y abrir `revolver.love` con él.
- Qué preguntarles: está en `docs/PROBAR.txt`. Sus respuestas van a `ESTADO.md` como notas de prueba.

## Online

Todavía no hay modo online: La Horca usa fotos locales. El plan está en `.kiro/specs/011-online/`. Cómo alojar el servidor para probar con amigos (Docker, VPN o servidor alquilado) se decide en esa Spec, tarea 9.
