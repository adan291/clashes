# Roadmap

Cada hito termina con una partida que el usuario juega. Si no divierte, se ajusta antes de seguir.

| Hito | Contenido | Pregunta que responde | Spec |
| --- | --- | --- | --- |
| 1. Primer duelo | 2 personajes, 8 balas, 2 rivales, recompensa, simulación con bot, pantalla legible | ¿El duelo se entiende y se puede ganar? | `001-primer-duelo` (hecho, jugado) |
| 2. Carga y sensación | Cartuchera, fase de carga, pixel art con paleta de cartel, giro de ruleta, sonidos CC0 | ¿Cargar tu tambor y verlo girar es satisfactorio? | `002-carga-y-sensacion` (hecho) |
| 2b. Recarga y personajes | Gasto de balas, recarga del jugador y del rival, La Viuda y El Predicador | ¿Recargar es una decisión? | `003-recarga-y-personajes` (hecho; prueba del usuario pendiente) |
| 3. La racha | Partida hasta perder, rivales por tramos que escalan, jefes cada 5 duelos, 3 condiciones, 4 eventos, Esquiva, Whisky y Lazo, mejor racha guardada (D-032 a D-035) | ¿Una racha engancha? | `004-racha-y-eventos` (hecho; prueba del usuario pendiente) y `005-bonos-visibles` (hecho; prueba del usuario pendiente) |
| 3b. Pistoleros, armas y música | Pistoleros pixel art con poses, 4 armas desbloqueadas por racha, aspectos por logros, música por pantalla, Juana Desastre (D-057 a D-075) | ¿El duelo se siente como un enfrentamiento entre pistoleros? ¿Las armas se juegan distinto? | `006-pistoleros-armas-musica` (hecho; música sin escuchar) |
| 3c. La calle y los saloones | Calle, El Polvorín (racha, números, desafío del día, práctica, trofeos), La Horca (fotos locales, pistoleros del pueblo, racha PvP, Most Wanted local), opciones, nombre, créditos, guardado v3 (D-076 a D-087) | ¿Entrar por la puerta de un saloon hace que apetezca otra partida? | `007-calle-y-saloones` (hecho) |
| 3d. Correcciones de la auditoría | Recortada con dos caños, Esc con confirmación, legibilidad, limpieza y documentos al día | ¿El juego hace lo que promete? | `008-correcciones` (implementada; quedan capturas concretas y prueba global al cierre) |
| 3e. Rivales y ritmo de la racha | Arma y rasgo propios por rival/foto; IA por niveles; rivales con combos; eventos regulares; curva medida; balance de balas, desbloqueos y PvP | ¿Cada duelo pide decisiones y la racha da ganas de superar la marca? | `009-rivales-y-ritmo` (aprobada; absorbe la antigua `010`) |
| 4. Fantasmas locales | Fotos de tus partidas como rivales, emparejadas por racha, y cartel "Most Wanted" con tus mejores rachas | ¿Enfrentarse a construcciones de jugadores es mejor que a rivales diseñados? | Hecho en local dentro de la Spec 007; falta registro de acciones y versión en las fotos (I9) |
| 5. Amuletos y personajes | Amuletos que cambian reglas, desbloqueo de El Predicador, rivales que giran | ¿Hay combinaciones que dan ganas de buscar? | Pendiente (Juana Desastre ya se hizo en la Spec 006) |
| 6. En línea | Servidor de fotos de otros jugadores, tabla semanal de racha PvP y del desafío del día, Most Wanted global, verificación de duelos en servidor (rejugar con semilla y acciones), moderación de nombres y, sobre el mismo servidor, PvP en directo con reserva de fotos (D-076). Decidir servicio (Steam u otro) y coste | ¿Compararse con otros retiene? | `011-online`, pendiente hasta cerrar la 009 |
| 7. Demo | Retratos y marcos de packs, ajustes, exportación a Windows, página de Steam | ¿Lo juegan desconocidos? | Pendiente |

Fuera de alcance hasta decidirlo: códigos de duelo entre amigos, móvil, idiomas, tienda de cosméticos o dinero real.
