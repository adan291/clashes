# Tecnología

- LÖVE 11.5 (LuaJIT 2.1, compatible con Lua 5.1). Instalado en `C:\Program Files\LOVE\`. Usar `lovec.exe` (versión de consola) para comprobaciones.
- No usar el `lua.exe` del sistema (Lua 5.4) para nada del juego: su semántica difiere de LuaJIT.
- No usar APIs de LÖVE 12. Skill de referencia: `love2d-core`.

## Estructura

```
Revolver/
  conf.lua, main.lua     arranque y modos (--test, --sim, --frames, --shot)
  src/rules/             reglas puras: sin love.graphics/audio/window
  src/data/              tablas Lua con balas, personajes, rivales y balance
  src/ui/                pantallas y dibujo
  tests/                 pruebas (test_*.lua) y su ejecutor
  tools/check.ps1        comprobación completa
  docs/
```

## Reglas de código

- Módulos con `local M = {} ... return M`. `require` con puntos desde la raíz (`require("src.rules.duel")`), siempre igual.
- Sin variables globales. Sin librerías externas.
- Aleatoriedad solo mediante un generador con semilla que se pasa a las reglas (`love.math.newRandomGenerator`). Nunca `math.random`.
- Las reglas devuelven una lista ordenada de eventos (disparo, daño, clic, escudo...). La presentación solo anima esos eventos; no recalcula reglas.
- Números de balance en `src/data/`, no en reglas ni en UI.

## Comandos

```powershell
& "C:\Program Files\LOVE\lovec.exe" Revolver --test          # pruebas, exit 1 si alguna falla
& "C:\Program Files\LOVE\lovec.exe" Revolver --sim 2000      # simulación con bot
& "C:\Program Files\LOVE\lovec.exe" Revolver --frames 120 --shot frame.png   # arranque y captura
powershell -File Revolver\tools\check.ps1                    # todo lo anterior
```

Extras para capturas: `--char chico|tahur` salta la selección, `--seed N` fija la semilla y `--keys space,r,wait` pulsa teclas al arrancar.
