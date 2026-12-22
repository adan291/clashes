#!/usr/bin/env bash
# Consola de distribución para Git Bash en Windows.
set -u
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." || exit 1
shopt -s nullglob

ayuda() {
    printf '%s\n' 'Uso: bash tools/empaquetar.sh [menu|crear|rapido|completo|listar|verificar|abrir|ayuda]'
    printf '%s\n' 'crear genera el EXE y el ZIP. verificar y abrir usan el último paquete terminado.'
}

paquetes() {
    local archivo
    local archivos=(build/v*-*/Revolver-windows.zip.sha256)
    for archivo in "${archivos[@]}"; do
        [[ -f ${archivo%.sha256} ]] && printf '%s\n' "${archivo%.sha256}"
    done
}

ultimo() {
    # La fecha del directorio permite ordenar incluso si cambia la versión.
    local archivo carpeta fecha reciente='' elegido=''
    while IFS= read -r archivo; do
        carpeta=${archivo%/*}
        fecha=${carpeta#*-}
        if [[ $fecha > $reciente ]]; then
            reciente=$fecha
            elegido=$archivo
        fi
    done < <(paquetes)
    [[ -n $elegido ]] || { echo 'Todavía no hay paquetes con suma SHA-256.' >&2; return 1; }
    printf '%s\n' "$elegido"
}

verificar() {
    local archivo=$1 esperado actual
    read -r esperado _ < "$archivo.sha256" || return 1
    actual=$(sha256sum -- "$archivo") || return 1
    if [[ ! $esperado =~ ^[[:xdigit:]]{64}$ || ${esperado,,} != "${actual%% *}" ]]; then
        echo 'La suma del ZIP no coincide. No distribuyas este paquete.' >&2
        return 1
    fi
    printf 'SHA-256 correcto  %s\n' "$(cygpath -aw "$archivo")"
}

ejecutar() {
    local archivo anterior
    case "$1" in
        crear)
            anterior=$(ultimo 2>/dev/null || true)
            powershell.exe -NoProfile -File tools/build.ps1 || return $?
            archivo=$(ultimo) || return 1
            [[ $archivo != "$anterior" ]] || { echo 'No se encontró un paquete nuevo.' >&2; return 1; }
            verificar "$archivo" ;;
        rapido) powershell.exe -NoProfile -File tools/check.ps1 -Rapido ;;
        completo) powershell.exe -NoProfile -File tools/check.ps1 ;;
        listar)
            archivo=$(ultimo) || return 1
            paquetes
            printf 'Último  %s\n' "$archivo" ;;
        verificar) archivo=$(ultimo) && verificar "$archivo" ;;
        abrir)
            archivo=$(ultimo) && verificar "$archivo" || return 1
            explorer.exe "$(cygpath -aw "${archivo%/*}")" & ;;
        ayuda|-h|--help) ayuda ;;
        *) ayuda >&2; return 2 ;;
    esac
}

if [[ -n ${LOVE_DIR:-} ]]; then
    export LOVE_DIR="$(cygpath -aw "$LOVE_DIR")"
    export LOVE_BIN="${LOVE_BIN:-$LOVE_DIR\\lovec.exe}"
fi

if [[ ${1:-menu} != menu ]]; then
    ejecutar "$1"
    exit $?
fi

while true; do
    printf '\n  REVOLVER   /   Windows\n\n'
    printf '%s\n' '  1  Generar EXE y ZIP' '  2  Pruebas rápidas' '  3  Pruebas y simulación completa' \
        '  4  Listar paquetes' '  5  Verificar último ZIP' '  6  Abrir carpeta del último ZIP' '  0  Salir'
    read -r -p 'Opción > ' opcion || exit 0
    opcion=${opcion%$'\r'}
    case "$opcion" in
        0) exit 0 ;;
        [1-6]) acciones=(salir crear rapido completo listar verificar abrir)
               ejecutar "${acciones[opcion]}" || printf 'Operación fallida (código %s).\n' "$?" >&2 ;;
        *) echo 'Elige un número del 0 al 6.' ;;
    esac
done
