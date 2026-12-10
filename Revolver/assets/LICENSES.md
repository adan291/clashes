# Licencias de assets de terceros

Cada archivo de terceros que entra en `assets/` se anota aquí antes de usarlo.

| Archivo | Origen | Autor | Licencia | Descargado |
| --- | --- | --- | --- | --- |
| `fonts/monogram-extended.ttf` | https://datagoblin.itch.io/monogram (archivo `monogram.zip`, carpeta `ttf/`) | Vinícius Menézio (datagoblin) | CC0 1.0 Universal (campo "Asset license" de la página y `fonts/monogram-credits.txt`) | 2026-12-08 |
| `fonts/monogram-credits.txt` | El mismo `monogram.zip` (`credits.txt`) | Vinícius Menézio | CC0 1.0 | 2026-12-08 |
| `fonts/Silkscreen-Regular.ttf` | https://github.com/google/fonts/tree/main/ofl/silkscreen (Google Fonts; fuente original https://github.com/googlefonts/silkscreen, commit 206ccf3) | Jason Kottke, "The Silkscreen Project Authors" | SIL Open Font License 1.1, texto completo en `fonts/Silkscreen-OFL.txt` | 2026-12-08 |
| `fonts/Silkscreen-OFL.txt` | El mismo directorio de Google Fonts (`OFL.txt`) | | | 2026-12-08 |
| `sfx/shot.wav` (disparo) | https://opengameart.org/content/the-free-firearm-sound-library, archivo `Prepared SFX Library.7z`, `Smith & Wesson 642/V_22P.wav` (revólver .38, distancia media) | Ben Jaszczak, Brian Nelson, Kevin Heras, Matthew Nanney | CC0 1.0 (campo de licencia de la página y declaración de los autores; detalle en `sfx/licencias/free-firearm-sound-library.txt`) | 2026-12-08 |
| `sfx/click.ogg` (clic de recámara vacía) | https://kenney.nl/assets/ui-audio (pack "UI SFX Set"), `Audio/switch7.ogg` | Kenney Vleugels (Kenney.nl) | CC0 1.0 (`sfx/licencias/kenney-ui-audio.txt`) | 2026-12-08 |
| `sfx/tick.ogg` (clic del giro) | https://kenney.nl/assets/interface-sounds, `Audio/tick_004.ogg` | Kenney (www.kenney.nl) | CC0 1.0 (`sfx/licencias/kenney-interface-sounds.txt`) | 2026-12-08 |
| `sfx/stop.ogg` (golpe de parada del giro) | https://kenney.nl/assets/impact-sounds, `Audio/impactMetal_heavy_000.ogg` | Kenney (www.kenney.nl) | CC0 1.0 (`sfx/licencias/kenney-impact-sounds.txt`) | 2026-12-08 |
| `sfx/load.ogg` (carga de bala) | https://kenney.nl/assets/casino-audio, `Audio/chip-lay-1.ogg` | Kenney Vleugels (Kenney.nl) | CC0 1.0 (`sfx/licencias/kenney-casino-audio.txt`) | 2026-12-08 |
| `sfx/shield.ogg` (impacto en escudo) | https://kenney.nl/assets/impact-sounds, `Audio/impactPlate_medium_000.ogg` | Kenney (www.kenney.nl) | CC0 1.0 (`sfx/licencias/kenney-impact-sounds.txt`) | 2026-12-08 |
| `sfx/ui.ogg` (botón de interfaz) | https://kenney.nl/assets/interface-sounds, `Audio/click_001.ogg` | Kenney (www.kenney.nl) | CC0 1.0 (`sfx/licencias/kenney-interface-sounds.txt`) | 2026-12-08 |
| `sfx/licencias/*.txt` | `License.txt` de cada zip de Kenney sin cambios; el de la biblioteca de armas es una nota propia (el 7z no trae licencia) | | | 2026-12-08 |

Notas:
- OFL: la fuente se puede usar, incluir y redistribuir con el juego (también comercial) siempre que vaya acompañada de la licencia y no se venda sola. No se modifica el archivo.
- Monogram básico (`monogram.ttf`) no trae tildes; por eso se usa la versión `extended`.
- Sonidos: se renombran al nombre del sonido en el juego (`src/ui/sfx.lua` busca `sfx/<nombre>.ogg` y luego `.wav`); el contenido no se modifica. `shot.wav` (96 kHz, 2 disparos, 9,5 s) se recorta en memoria al cargar: solo suena el primer disparo, 1,1 s con fundido.
- Descartados: "Firearms Sound Effects Pack" de Riclmbr (itch.io): CC0 pero de pago (4,54 USD), sin descarga libre. "Gunshot Sounds" de Tabasco (OpenGameArt): la página dice CC0 pero el `creativecommons.txt` del zip dice CC-BY 3.0 (Vincent Sevedge); licencia no clara. "Gunshots" de dklon (OpenGameArt): CC-BY 3.0.
- Las descargas de Kenney se hicieron con el enlace público de la página ("Continue without donating"), sin cuenta.

## Música (`assets/music/`)

Descargada el 2026-12-09. Pistas elegidas por el agente por delegación del usuario (no escuchadas; ver `docs/BITACORA.md`, Spec 006, tarea 5). Los archivos no se han modificado salvo `victoria.wav` (ver abajo); el retoque de tono, tempo, filtro y volumen sigue pendiente porque no hay `ffmpeg` y no se instala sin aprobación.

| Archivo | Título y autor | Licencia | Origen | Licencia (URL) | Cambios |
| --- | --- | --- | --- | --- | --- |
| `music/seleccion.ogg` | "We Don't Need Railroads (loop)", Harvey Carman | CC BY 4.0 | https://composercarman.itch.io/wild-west-music (`Wild West Music - Harvey Carman.zip`, `OGG/`) | https://creativecommons.org/licenses/by/4.0/ (indicada en la ficha y en el `Read me` del zip) | Ninguno (renombrado) |
| `music/carga.ogg` | "Spaghetti Western", Spring Spring | CC0 | https://opengameart.org/content/spaghetti-western (`spagetti western_0.ogg`) | https://creativecommons.org/publicdomain/zero/1.0/ (campo de licencia de la página) | Ninguno (renombrado) |
| `music/duelo.mp3` | "Showdown - Prelude", Eliot Corley (el-corleo, ChaosIsHarmony) | CC BY 3.0 | https://opengameart.org/content/showdown (`Showdown - Prelude.mp3`) | https://creativecommons.org/licenses/by/3.0/ | Ninguno (renombrado) |
| `music/jefe.mp3` | "Showdown - Battle", Eliot Corley (el-corleo, ChaosIsHarmony) | CC BY 3.0 | https://opengameart.org/content/showdown (`Showdown - Battle.mp3`) | https://creativecommons.org/licenses/by/3.0/ | Ninguno (renombrado) |
| `music/recompensa.wav` | "Miniature Saloon", Zane Little | CC0 | https://opengameart.org/content/miniature-saloon (`miniature_saloon.wav`) | https://creativecommons.org/publicdomain/zero/1.0/ | Ninguno (renombrado) |
| `music/eventos.ogg` | "Whiskey Barn Dance (loop)", Harvey Carman | CC BY 4.0 | https://composercarman.itch.io/wild-west-music (mismo zip, `OGG/`) | https://creativecommons.org/licenses/by/4.0/ | Ninguno (renombrado) |
| `music/victoria.wav` | "Cowboy Sting", Kevin MacLeod (incompetech.com) | CC BY 4.0 | https://incompetech.com/music/royalty-free/mp3-royaltyfree/Cowboy%20Sting.mp3 (ficha: https://incompetech.com/wordpress/2014/04/cowboy-stings/) | https://creativecommons.org/licenses/by/4.0/ (FAQ de incompetech) | Obra modificada: recortado el corte corto (de 49,9 s a 55,0 s del mp3 de 58,6 s, que trae el sting en 3 tempos y el corte corto), fundido de entrada de 10 ms y de salida de 0,5 s, convertido a WAV de 16 bits |
| `music/derrota.mp3` | "The Failure of a Cowboy" (pista del paquete "Game Over Theme" de la colección "Wild West Music"), Umplix | CC0 | https://opengameart.org/content/wild-west-music (`game_over_theme.zip`) | https://creativecommons.org/publicdomain/zero/1.0/ ("Credit is unnecessary, but if you do, call me Umplix") | Ninguno (renombrado) |

Atribución completa (para créditos):

- "We Don't Need Railroads (loop)" y "Whiskey Barn Dance (loop)" de Harvey Carman (https://harveycarman.com), licencia CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Fuente: https://composercarman.itch.io/wild-west-music. Los archivos se usan sin cambios, salvo el renombrado.
- "Showdown - Prelude" y "Showdown - Battle" de Eliot Corley from ChaosIsHarmony (el-corleo), licencia CC BY 3.0 (https://creativecommons.org/licenses/by/3.0/). Fuente: https://opengameart.org/content/showdown.
- "Cowboy Sting" de Kevin MacLeod (incompetech.com), licencia Creative Commons: By Attribution 4.0 (https://creativecommons.org/licenses/by/4.0/). Obra modificada: recortada, con fundidos y convertida a WAV.
- "Spaghetti Western" (Spring Spring), "Miniature Saloon" (Zane Little) y "The Failure of a Cowboy" (Umplix): CC0, sin obligación de atribución; se citan por cortesía.

Notas:
- Pantalla de créditos: en la calle, tecla C o "[C] Créditos" del letrero (`src/ui/credits_view.lua`, textos en `src/data/credits.lua`, Spec 007). Cita autor, obra y licencia de cada pista CC BY y las CC0 por cortesía, además de sonidos y fuentes. Si cambia una pista o un asset con atribución, se cambian aquí y en `credits.lua` a la vez.
- Sustitución: la pista de derrota propuesta, "Game Over Theme" de Umplix, es un paquete de tres canciones; se usa la de ese paquete. La ficha de OpenGameArt "Game Over Theme" de CleytonKauffman (CC0) es otra obra y no se usa.
- `victoria.wav` es WAV porque no hay codificador OGG; son 0,9 MB. `recompensa.wav` (11,2 MB) tampoco se ha podido comprimir.
- Bucles: solo los archivos "(loop)" de Harvey Carman están hechos para bucle. Los dos de Showdown (mp3), "Spaghetti Western", "Miniature Saloon" y "The Failure of a Cowboy" no declaran bucle; no se han tocado los bordes. Los mp3 pueden dejar un hueco breve al repetir (relleno del codificador).
