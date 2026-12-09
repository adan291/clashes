# Tareas: 002 Carga y sensación

Estado: borrador, pendiente de aprobación. Cada tarea termina con `Revolver/tools/check.ps1` en verde, `ESTADO.md` actualizado y commit propuesto (no ejecutado). Las tareas con pantalla incluyen revisar la captura. **Una tarea por sesión.**

## Cómo lanzar una tarea en una sesión nueva

```
Ejecuta la tarea N de .kiro/specs/002-carga-y-sensacion/tasks.md.
Lee solo AGENTS.md, Revolver/docs/ESTADO.md, la tarea, sus requisitos y los archivos que toca.
Sigue .kiro/steering/workflow.md. Al terminar, propón el commit y para.
```

| Tarea | Modelo | Motivo |
| --- | --- | --- |
| 1. Cartuchera y carga (reglas) | Auto | Lógica acotada con pruebas |
| 2. Partida con fase de carga | Auto | Cambia `run.lua` y la recompensa; pruebas existentes guían |
| 3. Bot de carga y equilibrio | Auto | Ajuste de números con la simulación |
| 4. Lienzo, paleta, fuente y sprites | **Opus** | Decide el aspecto del juego |
| 5. Pantalla de carga | **Opus** | Interacción nueva y juicio visual |
| 6. Duelo con el estilo nuevo | **Opus** | Pantalla principal, legibilidad |
| 7. Selección, recompensa y final con el estilo | Auto | Reutiliza piezas de la 4 y la 6 |
| 8. Giro de ruleta | **Opus** | Sensación |
| 9. Sonidos CC0 | Auto | Descarga, licencia e integración |
| 10. Prueba del usuario | **Opus** | Convertir comentarios en cambios |
| 11. Selección legible | Auto | Textos y disposición de una pantalla |
| 12. Balas que vuelven, visibles | **Opus** | Legibilidad del duelo |
| 13. Curación visible | Auto | Animación de una barra existente |
| 14. Música sintetizada por fase | **Opus** | Sensación y mezcla con los efectos |

Si una tarea en Auto falla dos veces en lo mismo, repetirla en Opus.

## Tareas

- [x] 1. Cartuchera y carga (reglas)
  - `src/rules/bandolier.lua`, `src/rules/loadout.lua`, `bandolier` en `src/data/characters.lua`, `bandolier_max` en `src/data/run.lua`.
  - Pruebas: tope, recuentos, carga válida e inválida sin cambiar estado, carga previa con balas que faltan, `to_data`/`from_data` ida y vuelta.
  - _R1.1, R1.2, R1.4, R2.2, R2.3, R2.4_

- [x] 2. Partida con fase de carga
  - `run.lua`: fase `"load"`, `close_and_spin()`, recompensa a la cartuchera con descarte, `to_data()`. Actualizar pruebas de `test_run.lua` y `test_flow.lua`.
  - Provisional hasta la tarea 5: la pantalla salta la carga usando la carga previa, para que el juego siga jugable.
  - _R1.3, R2.1, R2.5, R2.6_

- [x] 3. Bot de carga y equilibrio
  - `bot.lua` carga y reparte recompensas; `--sim 2000` con cada personaje entre 30 % y 60 %. Ajustes en `src/data/` con decisión registrada.
  - _R3_

- [x] 4. Lienzo, paleta, fuente y sprites
  - `src/ui/canvas.lua`, `src/data/palette.lua`, `src/ui/sprites.lua`, fuentes en `assets/fonts/` con licencia en `assets/LICENSES.md`.
  - Fuentes (D-021), cargadas desde un solo módulo (`src/ui/fonts.lua`) con un nombre por uso:
    - **Monogram** (datagoblin, itch.io): inventario y cartuchera, descripción de balas, estadísticas, salud, escudo, efectos, registro y botones. Usar la versión con tildes ("extended") si la básica no las trae.
    - **Silkscreen** (Jason Kottke, Google Fonts): títulos, nombres de personajes y rivales, "TU TURNO", "HAS GANADO" y "HAS PERDIDO".
    - Antes de copiarlas: leer y guardar la licencia de cada una (se espera CC0 para Monogram y OFL para Silkscreen) y comprobar en captura á é í ó ú ñ ¿ ¡ y "x2". Si a alguna le faltan caracteres, parar y avisar.
    - Solo tamaños enteros múltiplos del tamaño nativo de cada fuente, para que no se deforme el píxel.
  - Captura de prueba con todos los cartuchos, el tambor y textos de ambas fuentes con tildes y ñ, revisada.
  - _R5.1 a R5.4_

- [x] 5. Pantalla de carga
  - `src/ui/load_view.lua`, conectada al flujo (quita el salto provisional de la tarea 2). Arrastre, clic, teclado, balas fuera, "Cerrar y girar".
  - Pruebas de soltar en recámara con coordenadas simuladas. Capturas: carga inicial, a medio cargar, cartuchera llena.
  - _R4_

- [x] 6. Duelo con el estilo nuevo
  - `duel_view.lua` al lienzo, paleta y sprites. Mantener todo lo de la Spec 001 R8.
  - Capturas: inicio, disparo a mitad, escudo, mecha, fin.
  - _R5.5 (duelo)_

- [x] 7. Selección, recompensa y final con el estilo
  - `select.lua`, `reward.lua` (con descarte si la cartuchera está llena), `final.lua`. Comprobación de que no quedan colores sueltos en `src/ui/`.
  - Capturas de cada pantalla.
  - _R5.2, R5.5_

- [x] 8. Giro de ruleta
  - Curva de frenado, clic por recámara, golpe al parar, en `anim.lua`, `sfx.lua` y `duel_view.lua`. Pruebas: el giro termina en la recámara de las reglas y emite un clic por recámara pasada.
  - Capturas en tres momentos del giro. Pedir al usuario que lo pruebe.
  - _R6_

- [x] 9. Sonidos CC0
  - Elegir los archivos, leer y guardar la licencia, copiarlos a `assets/sfx/` y cargarlos en `sfx.lua` con reserva a la síntesis. Informar al usuario de qué se ha descargado y de dónde.
  - _R7_

- [ ] 10. Prueba del usuario
  - Dos partidas. Registrar en `ESTADO.md` qué no se entendió, qué gustó, si sigue soso y si apetece otra. Proponer ajustes.
  - _Criterio de éxito_

- [x] 11. Selección legible
  - `src/ui/select.lua`: título grande "ELIGE PERSONAJE" y "REVOLVER" más pequeño; botones "[1] Jugar con El Chico" y "[2] Jugar con El Tahúr"; etiquetas en cada tarjeta "Regla propia:", "Carga inicial (tu tambor)" y "Cartuchera (todas tus balas)"; una línea que resuma la partida (carga, duelo, recompensa, duelo). Solo presentación, sin cambiar reglas.
  - Captura revisada de la selección.
  - _Prueba del usuario (tarea 10), ajuste 1_
- [x] 12. Balas que vuelven, visibles
  - `src/ui/duel_view.lua` (y `load_view.lua` para la ayuda): marcar las recámaras ya disparadas en la vuelta actual; al pasar de la 6 a la 1, aviso "Vuelta completa: el tambor sigue cargado"; una línea de ayuda en la pantalla de carga indicando que las balas no se gastan. Solo presentación: la UI anima los eventos de las reglas, no recalcula. Añadir a `DISENO.md` la frase explícita de que las balas no se gastan al disparar.
  - Capturas: vuelta a medias y momento del aviso de vuelta completa.
  - _Prueba del usuario (tarea 10), ajuste 2_
- [x] 13. Curación visible
  - `src/ui/reward.lua`: barra de salud que sube con un "+N" (N de `heal_between_duels` en `src/data/run.lua`, sin copiar el número a la UI). `src/ui/load_view.lua`: barra de salud visible en la carga a partir del duelo 2. Solo presentación.
  - Capturas: recompensa con la curación y carga del duelo 2.
  - _Prueba del usuario (tarea 10), ajuste 3_

- [ ] 14. Música sintetizada por fase
  - Motivo: las pistas de Suno se hicieron con el plan gratuito (uso no comercial, derechos de Suno), así que no se usan. La música se genera en código, sin assets ni licencias nuevas.
  - `src/ui/music.lua`: síntesis con `love.sound.newSoundData` y `love.audio.newQueueableSource` (LÖVE 11.5), un bucle por fase. Patrones, tempo, escalas y volúmenes en `src/data/music.lua`.
  - Ambiente por fase, estilo western tranquilo e instrumental:
    - Selección: guitarra pulsada lenta, unos 80 BPM.
    - Carga: la más calmada, pocas capas, guitarra con trémolo y bajo.
    - Duelo: pulso de tensión baja (bajo y percusión suave), unos 95 BPM, sin agudos que tapen los clics del tambor ni los disparos.
    - Recompensa: variante suave de la carga.
    - Victoria y derrota: remates cortos de 3 a 6 s, sin bucle.
  - Transición suave entre fases, volumen de la música claramente por debajo de los efectos, tecla para silenciarla. Sin aleatoriedad fuera del generador con semilla.
  - Modo `--test` y `--sim` sin audio. Prueba de que cada fase tiene pista y de que los datos son válidos.
  - El usuario escucha cada fase y aprueba o pide cambios. Decisión registrada en `DECISIONES.md`.
  - _Prueba del usuario (tarea 10), sensación_
