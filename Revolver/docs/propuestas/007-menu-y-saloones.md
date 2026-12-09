# Propuesta 007: menú principal y los dos saloones

Estado: **aprobada por el usuario (2026-12-09)** con las respuestas de la sección 7. Spec `007-calle-y-saloones`. Idea del usuario (2026-12-09), desarrollada por diseño. Va después de la Spec 006 (necesita los pistoleros visibles). Números provisionales.

Etiquetas: **Aprobado** = lo pidió el usuario; **Propuesta** = diseño; **Hipótesis** = a confirmar.

## La idea en una frase

La primera pantalla es la calle del pueblo con dos saloones. Uno es para jugar contra el pueblo (PvE) y el otro para retar a otros pistoleros (PvP). Entrar por las puertas batientes es entrar al modo.

## 1. La calle (pantalla de inicio)

- Fondo: calle del pueblo al atardecer en pixel art, con la paleta de cartel. Dos fachadas de saloon enfrentadas o una al lado de la otra. **Aprobado**.
  - **El Polvorín** (PvE): cartel de madera, luz cálida, música de piano lejana.
  - **La Horca** (PvP): más oscuro, carteles de "Se busca" clavados en la fachada con los Most Wanted de la semana.
  - Los nombres son Propuesta.
- Tu pistolero, con su aspecto equipado, está de pie en la calle. Eliges saloon con izquierda y derecha (o el ratón) y tu pistolero camina hasta la puerta. Las puertas batientes se abren y suena el chirrido. Es el momento que vende el juego en un clip. **Propuesta**.
- Menú en un letrero colgado: **Opciones**, **Aspectos** (la pantalla de la Spec 006), **Créditos** y **Salir**. **Aprobado**.

### Opciones (Aprobado; detalle Propuesta)

| Grupo | Opciones |
| --- | --- |
| Vídeo | Pantalla completa o ventana, escala (x1 a x4, entera), sincronía vertical |
| Audio | Volumen general, música y efectos por separado |
| Juego | Velocidad de animación (normal, rápida), sacudida de pantalla (0 a 100 %), mostrar ayudas |
| Accesibilidad | Reducir destellos, texto más grande donde quepa |
| Controles | Lista de teclas (sin reasignar al principio) |

Se guardan con `love.filesystem`. Cambiar la escala no cambia el lienzo de 640x360, solo cuánto se amplía.

## 2. El Polvorín (PvE)

Por dentro es el interior de un saloon. Cada cosa del saloon es una opción del menú, en vez de una lista de botones. **Propuesta**:

| Elemento del saloon | Qué hace |
| --- | --- |
| La barra (el tabernero) | **Jugar**: empezar una racha. Eliges personaje y arma |
| La pizarra junto a la barra | **Tus números**: mejor racha por personaje y arma, partidas, jefes vencidos, bala que más daño ha hecho, rival que más te ha ganado |
| El tablón de anuncios | **Desafío del día**: misma semilla para todo el mundo, con personaje, arma y condiciones fijas. Un intento al día. Sin conexión se juega igual; con conexión, la puntuación sube a la tabla (hito 6) |
| La mesa del fondo | **Práctica**: duelo suelto contra un rival a elegir, sin racha y sin desbloqueos. Para aprender armas y balas |
| La pared de trofeos | Jefes vencidos y aspectos desbloqueados |

Por qué así: el desafío del día es lo que hace volver cada día (Balatro, Slay the Spire y Wordle lo usan) y cuesta poco, porque las reglas ya son deterministas. La práctica quita miedo a probar armas nuevas.

## 3. La Horca (PvP)

### 3.1 Cómo funciona por dentro (Propuesta, coherente con D-016)

Los "jugadores" del saloon PvP son **fotos de partidas reales de otros jugadores**: su pistolero, su aspecto, su arma, su cartuchera y su carga, guardados cuando ganaron un duelo. Al retarlos, juegas contra esa foto, disparada por la máquina con el bot (como los fantasmas del hito 4).

Por qué no PvP en directo:
- Con pocos jugadores al principio, una sala en directo estaría vacía. Con fotos siempre hay gente.
- No hace falta que el otro esté conectado ni esperar turnos.
- El servidor puede repetir el duelo con la semilla y comprobar que nadie hizo trampa.
- El juego sigue siendo por turnos y sin prisa, que es su ritmo.

### 3.2 Lo que ves dentro

- **Las mesas**: 4 a 6 pistoleros sentados, cada uno con su aspecto y un cartelito encima:
  - nombre del jugador, personaje y arma,
  - **racha** (cuántos duelos lleva sin perder),
  - **recompensa**: lo que ganas si le vences, que crece con su racha.
  - Se eligen de rachas parecidas a la tuya, más uno algo por encima y uno algo por debajo. Botón para "renovar" la sala (una vez cada poco tiempo).
- **El muro de "Se busca"**: los 10 Most Wanted (las rachas más largas de la semana), con su retrato en cartel. Retarlos da un botín especial y, si les ganas, tu nombre aparece en el cartel como "el que cazó a X".
- **Tu ficha**: tu racha PvP, tu posición en la tabla y cuántas veces te han retado.

### 3.3 Retar a duelo

1. Te acercas a un pistolero y ves su ficha: personaje, arma, racha y **parte de su tambor** (como la intención del rival en PvE). No ves su cartuchera completa: hay que leerle.
2. **Retar**: pantalla de carga con tu cartuchera, sabiendo a quién te enfrentas.
3. Duelo normal. El rival lo dispara el bot con la carga que él guardó.
4. Si ganas: tu racha PvP sube +1, ganas su recompensa y se guarda una foto tuya para que otros te reten.
5. Si pierdes: tu racha PvP vuelve a 0, y a él se le apunta una "defensa ganada" (lo ve la próxima vez que entre: "Te retaron 5 veces, ganaste 4").

### 3.4 Racha PvP: separada de la PvE (Propuesta)

- En PvP no hay eventos del camino ni jefes: duelo, recompensa, siguiente reto. Empiezas cada racha PvP con la cartuchera inicial de tu personaje y la vas mejorando con recompensas, igual que en PvE. Así nadie entra con ventaja por haber jugado más.
- La tabla ordena por **mejor racha de la semana** y se reinicia cada semana. Las tablas eternas desaniman a los nuevos.
- Sin dinero real ni ventajas compradas.

### 3.5 Sin conexión o antes del servidor

Hasta que exista el servidor (hito 6), La Horca funciona con **fotos locales**: tus propias partidas guardadas y un pequeño conjunto de pistoleros de prueba hechos por nosotros. Así se puede construir y probar el saloon entero sin red. Con el servidor, solo cambia de dónde salen las fotos.

### 3.6 PvP en directo (más adelante, opcional)

"Retar a un amigo": códigos de duelo. Uno genera un código, el otro lo escribe, y juegan por turnos en directo. Solo si el asíncrono funciona y hay demanda. No forma parte de esta propuesta.

## 4. Lo que hace falta y en qué orden

| Pieza | Depende de | Hito |
| --- | --- | --- |
| Calle, puertas, menú y opciones | Pistoleros (Spec 006) | Spec 007 |
| El Polvorín: jugar, tus números, práctica, trofeos | Estadísticas guardadas | Spec 007 |
| Desafío del día local | Semilla por fecha | Spec 007 |
| La Horca con fotos locales | Fotos de partidas (`run:to_data()`, ya existe) | Spec 007 |
| Servidor: fotos de otros, tabla semanal, Most Wanted global, verificación | Decidir servicio y coste | Spec futura (hito 6) |
| Códigos de duelo en directo | Servidor | Opcional |

## 5. Riesgos

- **Arte**: la calle y los dos interiores son las imágenes más grandes del juego. Con sprites propios cuestan; puede hacer falta un pack de fondos western con licencia comercial.
- **Menús disfrazados de escena**: son bonitos pero más lentos de usar. Siempre habrá teclas directas (1 a 5) y un atajo para "jugar otra vez".
- **PvP sin rivales reales al principio**: los pistoleros de prueba tienen que parecer jugadores (nombres, aspectos, rachas variadas) y estar marcados como "pistolero del pueblo" para no engañar a nadie.
- **Servidor**: coste mensual, moderación de nombres de jugador, privacidad (solo nombre y foto de partida, nada personal) y trampas. Se decide en su Spec.
- **Equilibrio PvP**: una combinación de personaje y arma dominante se notaría enseguida en el muro de Most Wanted. La simulación debe medirlo antes.

## 7. Respuestas del usuario y revisión (2026-12-09)

- **PvP en directo primero, fotos si no hay nadie** (idea del usuario). Validada con cambios:
  - Al entrar en La Horca buscas rival en directo durante un tiempo corto (provisional 20 s). Si no aparece nadie, se ofrece retar a una foto o seguir esperando. No se cambia en silencio: la foto se marca siempre como foto y el rival en directo como "en directo".
  - Duelo en directo: los dos cargan a la vez (tiempo máximo, provisional 45 s), después turnos con reloj (provisional 20 s; si se acaba, dispara solo). Abandonar cuenta como derrota.
  - El servidor ejecuta las reglas (ya son puras) y decide; los clientes solo envían decisiones. LÖVE 11.5 trae `enet`, así que el cliente no necesita librerías nuevas.
  - Orden: primero las fotos (hacen falta igualmente como reserva y para construir el saloon sin servidor), después el servidor de fotos y tablas, y por último el directo sobre ese mismo servidor.
  - Las victorias en directo y contra fotos suman a la misma racha PvP. La ficha distingue cuántas fueron en directo.
- Rachas PvE y PvP separadas, tabla PvP semanal: **aprobado**.
- Nombres El Polvorín y La Horca: **aprobados**.
- Desafío del día y práctica en El Polvorín: **aprobados**.
- Decisión de diseño: **la idea continúa**. Spec `007-calle-y-saloones` para todo lo que funciona sin servidor; el servidor (fotos de otros, tablas, Most Wanted global) y el directo, en Specs futuras del hito 6.

## 6. Preguntas para el usuario

1. ¿Te parece bien que PvP sea contra fotos de otros jugadores (asíncrono) y no en directo?
2. ¿Racha PvP separada de la PvE, con tabla semanal?
3. ¿Te gustan los nombres El Polvorín y La Horca, o prefieres otros?
4. ¿Metemos el desafío del día y la práctica en el saloon PvE?
5. ¿Te parece bien construir La Horca primero con fotos locales y dejar el servidor para después?
