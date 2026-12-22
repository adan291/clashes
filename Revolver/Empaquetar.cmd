@echo off
setlocal
set "GITBASH=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%GITBASH%" set "GITBASH=%LocalAppData%\Programs\Git\bin\bash.exe"
if not exist "%GITBASH%" (
    echo Abre Git Bash en Revolver y ejecuta bash tools/empaquetar.sh
    pause
    exit /b 1
)
"%GITBASH%" "%~dp0tools\empaquetar.sh" %*
if errorlevel 1 (
    pause
    exit /b 1
)
