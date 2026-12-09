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
