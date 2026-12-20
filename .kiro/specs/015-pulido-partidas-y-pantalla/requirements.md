# Requisitos: 015 Pulido de partidas y pantalla

Estado: aprobada por el usuario el 2026-12-19, con sus Propuestas; delegó las elecciones en el criterio del diseñador (D-165 a D-172). Parte de la prueba que hizo un amigo por su cuenta (mensaje del usuario citado abajo), de lo hablado con el usuario sobre los ajustes de pantalla y de lo que quedó pendiente en la Spec 014 (tarea 13, D-164). Cada punto lleva su etiqueta: **Aprobado** (lo pidió o decidió el usuario), **Propuesta** (detalle del diseñador; lo aprueba el usuario con la Spec), **Hipótesis** (se mide y se puede quitar), **Medida** (solo se mide) o **Abierto** (lo decide el usuario en la parada de aprobación; se presentan opciones sin elegir).

Regla de toda la Spec: **cada fallo se reproduce primero con una prueba que falla y después se arregla**. Si un fallo no se reproduce con la versión de hoy, la tarea lo anota en `BITACORA.md` con el comando usado y no cambia código.

## Situación que la motiva

- Un amigo jugó la versión de la prueba y encontró partidas rotas: con la Recortada y el Lazo el rival no actúa en todo el duelo (reproducido en la Spec 014, tarea 13, `BITACORA.md`), y el primer turno de la Recortada no tiene respuesta.
- `--sim` falla a veces con "el duelo del bot no termina" (`bot.lua:280`): el bot de valores variables carga 6 Whisky y nadie hace daño. Sale o no según el orden de `pairs(Bot.VALUE)`, así que la simulación no es del todo repetible.
- El Tahúr no tiene rasgo con la Recortada, la Carabina ni la Trilladora (`choose_spin` y esas armas tienen 0 giros; `DISENO.md` lo reconoce).
- La Viuda recarga a la fuerza con 1 bala (`free_forced_reload`, `at = 1`) y con el revólver la recarga gira: el jugador siente que el juego le quita el control.
- Fallos de pantalla: apariencia compartida entre personajes, HUD del rival con Carabina dentro de su cartuchera y piano colgado en la pared del lobby.
- Faltan ajustes de ventana (redimensionar, maximizar, pantalla completa sin bordes, escalado entero) y el duelo no tiene fondo.
- Balance: Rebote + Punta hueca y Postas + Postas se sienten rotas; Dinamita y Fuego se usan poco jugando. Las rarezas 30 / 25 / 25 / 20 apenas se distinguen y el bot elige la Legendaria el 99 % de las veces que sale.

## Mensaje del usuario (manda sobre cualquier resumen)

> Como experto en desarrollador de videjuegos, revisa y piensa lo mejor para el juego, leyendo lo que dijo un amigo que ha probado el juego por su cuenta:
>
> Balas están muy rotas -> rebote+punta hueca; posta/posta; el resto es meh, la dinamita tiene algo de uso y si no tienes nada mejor se puede jugar con fuego, pero no son muy allá.
>
> Estaría guay que hubiese fondo en los combates, le daría vidilla al juego
>
> El piano en el lobby por algún motivo está colgado de la pared en lugar de en el suelo
>
> El tahúr no tiene pasiva ni con la recortada ni con la carabina ni con la trilladora
>
> La apariencia de los personajes se comparte, si cambias la apariencia con uno se guarda para todos
>
> La viuda te hace siempre recargar cuando te queda una bala, lo cuál te randomiza mucho con la pistola
>
> Si el enemigo usa carabina la HUD de la carabina y las balas se mete dentro de la cartuchera donde salen sus balas, en el caso de que uses tú la carabina no pasa
>
> Fogueo deberían salir
>
> Evento que mejore de forma permanente plomo/fogueo
>
> Si tienes escopeta no deberías poder usar lazo, cualquier combinación de Disparo+Lazo si vacías las dos balas en el mismo turno hace que el rival no pueda hacer ni una sola acción en todo el combate, demasiado absurdo. Además al usar escopeta y tener primer turno infinito (disparas y recargas y luego es turno del rival) no hace nada. Esto se podría solventar o eliminando el combo en escopeta o haciendo que el que empieza en la partida sea random. Trilladora se salva haciendo disparos de 3 en 3 pero igualmente puedes ganar easy cambiando laza por escudo.

Y antes (mensaje 4 del usuario): "un compañero me dijo que nos falta meter ajustes tipo pantalla completa , ventana, maximizar resolucion etc".

## Objetivo

Que ninguna combinación de arma y bala deje al rival sin jugar, que cada personaje tenga rasgo con cada arma, que la pantalla no tenga fallos visibles y se adapte a cualquier ventana, y que las balas y rarezas queden más igualadas, medido con `--sim 2000`. Al final, una sola prueba del usuario que cubre esta Spec y lo pendiente de la Spec 014.

## Pilares (`.kiro/steering/product.md`)

| Requisito | Pilar que refuerza |
| --- | --- |
| R1 Lazo sin bloqueo | Suerte que se controla (el rival siempre responde; ganar no depende de un bucle) |
| R2 Primer turno | Suerte que se controla |
| R3 Simulación que termina | Ninguno directamente: sin una simulación fiable no se puede medir el balance de los demás pilares |
| R4 El Tahúr con cualquier arma | Combinaciones (el valor del personaje depende del arma) |
| R5 La Viuda | Suerte que se controla |
| R6 Apariencia por personaje | Partidas cortas y distintas (cada personaje se reconoce) |
| R7 HUD del rival con Carabina, R8 piano | Legible en 10 segundos |
| R9 Ajustes de pantalla | Legible en 10 segundos (el pixel art nítido en cualquier monitor) |
| R10 Fondo de combate | Partidas cortas y distintas (cada tramo se ve distinto) |
| R11 Balance de balas | Combinaciones (ninguna pareja que gane sola) |
| R12 Fogueo en ofertas, R13 evento de mejora | Partidas cortas y distintas |
| R14 Rarezas y pendientes de D-164 | Partidas cortas y distintas |
| R15 Prueba conjunta | Todos |

## Fuera de alcance

- Balas, personajes, armas o rivales nuevos, salvo la versión del rasgo de El Tahúr (R4) y el evento de mejora (R13), si se aprueban.
- Cambiar la escala ×2, el catálogo cerrado de efectos (D-160) o el formato de `src/data/` más allá de los campos que pida cada requisito.
- Online y directo, salvo que fotos, repetición y verificación sigan funcionando (R16).
- Assets externos: el fondo y los ajustes se hacen con código (AGENTS.md, regla 5).
- Más resoluciones de lienzo: el lienzo sigue en 640x360 (`src/data/options.lua`); cambia cómo se escala a la ventana.

## Definiciones

- **Bloqueo:** un duelo en que un lado no hace ningún daño ni ninguna acción con efecto durante todo el duelo por una construcción del otro lado.
- **Descarga doble:** disparo de los dos caños de la Recortada en el mismo turno (F).
- **Arma sin giro:** arma con `voluntary_spins = 0` y sin `spin_on_start` ni `spin_on_reload` (hoy Recortada, Carabina y Trilladora). Las reglas lo leen de los campos, no del id (D-058).

## Requisitos

### R1. Lazo sin bloqueo (Aprobado: opción A, D-166)

1. **Reproducción (Aprobado):** prueba con el caso de la Spec 014, tarea 13: jugador con Recortada y Lazo en los dos caños contra un rival con Recortada (Plomo, Plomo; IA `steady`). Hoy, en 28 turnos del rival, dispara 14 veces, las 14 enlazadas, y no hace daño. La prueba falla con las reglas de hoy.
2. **Variantes que se reproducen también (Aprobado):** Disparo + Lazo en cualquier orden de caños; rival con revólver, Carabina y Trilladora; y el caso del amigo con la Trilladora o la Recortada "cambiando Lazo por escudo" (Fogueo en lugar de Lazo). Si una variante no bloquea (el rival hace daño), se anota su daño medio y pasa a R11 como balance, no como fallo.
3. **Regla (Aprobado: opción A, "Respiro", D-166).** Cuando un Lazo convierte en clic un disparo del rival, ese rival queda suelto: el siguiente Lazo que le llegue antes de su siguiente disparo real solo hace su daño, sin enlazar. El respiro acaba cuando el rival dispara una recámara sin Lazo (aunque sea un clic de hueco) o recarga. Vale para los dos lados. Texto en pantalla: "Se suelta: el Lazo no le sujeta".
   - Alternativa B: el Lazo hace clic pero la bala del rival no se gasta (queda para su turno siguiente). Pierde la sinergia del Lazo con la Plata y el Salto de plata.
   - Alternativa C (la del amigo): con la Recortada, el Lazo no enlaza en una descarga doble. Arregla solo esa arma.
4. **IA `steady` con 2 caños (Hipótesis):** el rival `steady` recarga antes de gastar su última bala viva; con 2 caños eso le deja disparar una sola bala por recarga, con o sin Lazo. Se mide su daño por turno con Recortada; si es menos de la mitad que con revólver, se propone que `steady` dispare la última bala cuando el arma tenga 2 recámaras o menos (cambio de IA, sube `rules_version`).
5. Tras el arreglo, la prueba de R1.1 pasa: el rival hace al menos una acción con efecto cada dos turnos suyos en todas las variantes de R1.2.

### R2. Quién empieza el duelo (Aprobado: opción D, D-167)

1. Hoy empieza siempre el jugador (`DISENO.md`, "El duelo"). Con la Recortada el primer turno descarga dos balas antes de que el rival actúe.
2. **Reproducción (Aprobado):** prueba que mide, con la Recortada y la carga inicial, el daño que hace el jugador antes del primer turno del rival frente al revólver.
3. **Regla (Aprobado: opción D, "sin primera descarga").** Sigue empezando el jugador, pero quien empieza el duelo solo dispara una recámara en su primer turno: la Recortada no puede descargar doble (solo un caño) y la Trilladora resuelve 1 recámara en esa ráfaga. Vale para quien empiece, leído de los campos del arma (`can_fire_all`, `shots_per_fire`), no del id. Sin tirada nueva del generador. Se anuncia en la carga, antes de cerrar ("Primer turno: un solo disparo"), en el botón de disparo de ese turno y en el registro (pilar "Suerte que se controla"). Las demás opciones (sorteo, campo por arma, alterno) quedan descartadas en `design.md`.
4. Medida antes y después con `--sim 2000` (curva del revólver, relación de armas, tope PvP de El Predicador con Recortada, que hoy está en el 19,7 %).

### R3. El duelo del bot siempre termina (Aprobado)

1. **Reproducción:** prueba con la carga de 6 Whisky contra El Capitán del Riel con revólver (caso de la Spec 014, tarea 13). Hoy no termina.
2. **Arreglo (Propuesta):** (a) el bot nunca cierra una carga sin ninguna bala que haga daño o ponga mecha o quemadura; (b) `Sim.run_bullets` recorre `Bot.VALUE` en orden fijo (claves ordenadas), para que dos ejecuciones iguales den la misma salida; (c) se mantiene el corte de seguridad de `bot.lua` como error, no como empate.
3. No cambia ninguna regla del juego. Si cambia la salida de `--sim` por el orden fijo, se anota y no sube `rules_version` (solo cambia el bot de valores variables, que no juega partidas reales).
4. **Jugador real con 6 balas sin daño (Medida):** se comprueba si un jugador puede cargar solo Whisky, Esquiva o Fogueo contra un rival que tampoco hace daño. Si el caso existe, se anota y se propone, sin arreglar.

### R4. El Tahúr con cualquier arma (Aprobado: opción A, "Corte", D-168)

1. Con un arma sin giro, el rasgo de hoy (`choose_spin`) no hace nada. El Tahúr necesita una versión que cambie una regla del tambor en esas armas, leída de los campos del arma, no de su id.
2. **Regla (Aprobado: opción A, "Corte").** Con un arma sin giro, una vez por recarga (también la primera carga del duelo), en su turno y antes de disparar, El Tahúr mueve el puntero 1 recámara adelante o atrás sin disparar ni gastar la bala; el turno sigue. Con la Recortada, en lugar de mover el puntero, cambia el orden de los caños en su próxima descarga doble. No usa el generador. Número de usos por recarga en `characters.lua` (1, provisional). Acción en el registro de acciones y en la repetición. El bot y la IA de las fotos lo usan si la recámara de al lado vale más (misma lógica que el valor de la Palanca, D-149). Riesgo: en la Carabina es más fuerte que la Palanca (no pierde bala); se mide.
3. El texto del rasgo en la selección cambia según el arma, como el de La Viuda (D-143).
4. Pruebas: el rasgo actúa con las tres armas sin giro; con el revólver no cambia nada (huella igual en las partidas del revólver).
5. Medida: mediana y curva de El Tahúr con cada arma; la relación de armas sigue en 2 como mucho.

### R5. La Viuda (Aprobado: opción B, D-169)

1. Queja: con el revólver, la recarga a la fuerza con 1 bala gira el tambor y le quita el control al jugador.
2. **Regla (Aprobado: opción B, "recarga sin giro").** Su recarga gratis cierra sin girar: el puntero queda en la recámara 1 de su carga, sin gastar giros. El umbral no cambia (`at = 1`; 0 en armas no circulares, D-143) y sigue sin recarga voluntaria. Campo en su dato (`trait`, por ejemplo `hold = true`), no en las reglas. Texto del rasgo: "Recarga gratis con 1 bala o ninguna, sin girar; nunca por voluntad".
3. Si la regla cambia, las pruebas de su rasgo (`tests/test_viuda_predicador.lua` y las de la Spec 012) se ponen al día y se mide su curva (hoy duelo 1 92,3 %, máx. 90; mediana 7).

### R6. Apariencia por personaje (Aprobado)

1. `best.txt` versión 4 ya guarda lo equipado por personaje (D-150, Spec 013 tarea 10). El amigo lo vio compartido: puede que jugara un exe anterior o que haya un camino que lo pise.
2. **Reproducción:** prueba que equipa un aspecto a La Viuda desde la pantalla de aspectos, abierta desde la calle, desde la selección y desde el Polvorín, y comprueba que El Chico y los demás no cambian, también tras cerrar y abrir el juego.
3. Si no se reproduce, se comprueba en captura que la pantalla de aspectos dice a quién viste (nombre del personaje visible). Si no lo dice, se añade (Propuesta).
4. Sin `rules_version`.

### R7. HUD del rival con Carabina (Aprobado)

1. Con la Carabina en el lado rival, su fila de recámaras y sus balas se dibujan encima de su cartuchera. Con el jugador no pasa.
2. **Reproducción:** captura con un rival de Carabina (La Riflera) y una prueba de geometría: el rectángulo de la fila del rival no se cruza con el de su cartuchera ni con el de su HUD.
3. Arreglo en `src/ui/`, sin cambiar las reglas. Capturas con La Riflera y La Correcaminos, y con el jugador con Carabina (que no cambie).

### R8. Piano en el suelo (Aprobado)

1. El piano del Polvorín (D-122) se dibuja colgado de la pared. Debe apoyarse en la línea del suelo.
2. Captura antes y después. Si su sitio choca con otro objeto del Polvorín, se mueve el piano, no el otro.

### R9. Ajustes de pantalla (Aprobado; detalles Propuesta)

1. **Comprobar lo que hay:** "Pantalla completa", "Escala de la ventana" y "Sincronía vertical" de `src/data/options.lua`. Prueba o captura de que cada una cambia algo y se guarda. Lo que no funcione se anota y se arregla aquí.
2. **Ventana redimensionable y maximizable** (`resizable` en `conf.lua` y `love.window.setMode`). El lienzo de 640x360 se escala sin deformar: misma proporción, con bandas negras donde sobre.
3. **Pantalla completa sin bordes** (`fullscreentype = "desktop"`), con F11 en cualquier pantalla y desde Opciones. F11 no choca con ninguna tecla de `options.keys`.
4. **Escalado entero (Propuesta: opción "Píxel exacto", sí por defecto):** escala al mayor entero que quepa; si es no, escala libre con filtro `nearest`. El pixel art nunca se ve borroso.
5. **Recordar** modo (ventana o completa), tamaño y posición de la ventana, y si estaba maximizada, en el archivo de opciones. Si al arrancar el tamaño guardado no cabe en el monitor, se usa el de la escala por defecto.
6. El ratón funciona igual con cualquier tamaño: los clics se traducen a coordenadas del lienzo (también en las bandas, donde no hacen nada).
7. Solo APIs de LÖVE 11.5. Sin `rules_version`.
8. Capturas a 1280x720, 1920x1080 y 1366x768 (no entero) con `--frames` y `--shot`, leídas.

### R10. Fondo de los combates (Aprobado; forma Propuesta)

1. Fondo dibujado por código, como `src/ui/sprites.lua`, sin assets externos.
2. **Propuesta:** un fondo por tramo (calle del pueblo, desierto con cactus, vía del tren al atardecer) y uno para los jefes, con colores apagados de `palette.lua`. Las condiciones del duelo pueden teñirlo (por ejemplo, la noche más oscura) si ya existe un dato de la condición que lo diga.
3. **Legibilidad:** el fondo no puede tapar ni competir con tambores, balas, HUD ni textos. Contraste bajo y sin animación salvo algo lento (polvo, nubes), que se apaga con "Reducir destellos".
4. Capturas de cada fondo en el duelo con el revólver y la Trilladora, leídas.
5. Sin `rules_version`.

### R11. Balance de balas (Aprobado que se mide; números Hipótesis)

1. **Medida antes:** `--sim 2000` con daño por aparición de cada bala, por pareja de vecinas y por arma. Las parejas que importan: Rebote + Punta hueca, Postas + Postas (descarga doble), Dinamita y Fuego.
2. **Objetivos (Propuesta):**
   - Ninguna bala por encima de 2 veces el Plomo por aparición (R3.9 de la Spec 009; la Dinamita está en 2,19).
   - Ninguna pareja de vecinas por encima de 2,5 veces dos Plomos seguidos.
   - Dinamita y Fuego, elegidas por el bot entre el 30 y el 60 % de las veces que salen.
   - Relación de armas 2 como mucho; curva del revólver no peor que tras la Spec 014.
3. **Palancas permitidas (Propuesta):** números de `src/data/bullets.lua` (daño, `no_shield`, `next_bonus`, `volley_hits`, mecha, quemadura) y una regla de Rebote: su bonus se suma a la base de la bala siguiente y no al daño sin escudo de la Punta hueca (Hipótesis; cambia una regla, pide aprobación en la parada de la tarea). Dos rondas como mucho; si algo sigue fuera, parar y proponer.
4. Cada cambio en `DECISIONES.md` con la medida antes y después. Sube `rules_version`.

### R12. Fogueo en las ofertas (Aprobado: opción C, solo medida, D-170)

1. "Fogueo deberían salir" no está confirmado. Hoy Plomo y Fogueo no tienen rareza y no salen en ofertas (D-159).
2. **Decisión (Aprobado: opción C).** No se cambian reglas. La tarea 14 mide en una copia temporal el Fogueo como Común en `reward_pool` (elecciones del bot, relación de armas, curva) y `PRUEBA-015.md` pregunta qué quería decir el amigo.
3. Si el usuario confirma después que es "que salga en las recompensas", se aplica la opción A (Fogueo Común) en otra tarea con su aprobación, con la medida de la tarea 14 como "después".

### R13. Evento de mejora permanente (Aprobado: opción C, mecánica nueva, D-171)

1. Evento del camino nuevo ("El armero", nombre provisional), que sale con la misma regla que los cuatro de hoy.
2. **Regla (Aprobado: opción C, mejora de tipo con precio).** El jugador elige una de: todos sus Plomo hacen +2 de daño, o todos sus Fogueo dan +2 de escudo, hasta el final de la partida. Paga 1 bala de la cartuchera (elige cuál; el Plomo no baja de 4, como con el Enterrador) u 8 de salud máxima. Puede no coger nada. Números provisionales (+2, 8) en `src/data/`; se miden en la tarea 15. La mejora se suma a la base del efecto de la bala (después va el `damage_mod` del arma), no a combos ni a bonos (regla del usuario de la Spec 012). Una segunda vez del evento en la misma partida puede sumar la otra mejora, no la misma dos veces (Propuesta).
3. Datos en `src/data/` (evento y números), reglas con prueba, guardado en `run:to_data()` y en la foto (la foto juega con la mejora), verificación del servidor, pantalla del evento, marca en las balas mejoradas, bot que lo elige y medida.

### R14. Rarezas y pendientes de D-164 (Aprobado: opciones A + C, D-172)

1. Pendientes de la Spec 014: desbloqueo de la Trilladora 9,9 % (mín. 10); duelo 10 de El Chico (55,3 %) y La Viuda (33,5 %) (máx. 30); El Juez de El Chico (23,2 %, máx. 15), Juana (4,0 %) y El Predicador (4,5 %) (mín. 5); duelo 3 de El Tahúr (73,9 %, mín. 75).
2. **Rarezas (Aprobado: A + C).** Primero R11 baja la Dinamita a 2 veces el Plomo por aparición o menos. Después se miden pesos más separados, empezando por 45 / 30 / 17 / 8 (jefe: se mide, partiendo de los de hoy, 20 / 20 / 30 / 30), y la recompensa de jefe y el botín de Most Wanted garantizan al menos una bala Rara o mejor (regla de sorteo nueva en `Events.draw`, con el mismo número de tiradas; si no hay Rara en el grupo, no se fuerza). La relación de armas sigue en 2 como mucho.
3. Se ajusta en la misma tarea que R11, después de R11, porque los dos dependen de la fuerza de la Dinamita.

### R15. Prueba conjunta del usuario (Aprobado)

1. `Revolver/docs/PRUEBA-015.md`: lo de esta Spec y lo pendiente de `PRUEBA-014.md` (Trilladora de 9, rarezas, cambiar una bala y un arma con `COMO-CAMBIAR.md`), unos 50 minutos.
2. Zip de prueba rehecho con `tools\build.ps1`, como en la Spec 014.
3. La tarea 15 de la Spec 014 se da por hecha con esta prueba.

### R16. Determinismo, versiones y fotos

1. Misma semilla y mismas decisiones, mismo duelo y misma partida.
2. `rules_version` sube en cada tarea que cambie reglas o números (D-113). La huella (`tests/golden/`) se regenera a propósito en esas tareas y se dice en `BITACORA.md`.
3. Fotos locales de versiones anteriores: se leen como hoy (D-113, en local no se rechazan). `src/net/verify.lua` y `replay.lua` siguen pasando sus pruebas.

## Decisiones del usuario (2026-12-19)

El usuario delegó las elecciones en el criterio del diseñador y aprobó la Spec con ellas:
- R1.3: opción A, Respiro (D-166). R1.4 se mide y se presenta en la parada de la tarea 4.
- R2.3: opción D, quien empieza solo dispara una recámara en su primer turno (D-167).
- R4.2: opción A, Corte (D-168).
- R5.2: opción B, recarga gratis sin giro (D-169).
- R12.2: opción C, solo medida y pregunta (D-170).
- R13.2: opción C, mejora de tipo con precio (D-171).
- R14.2: A + C (D-172).
- Propuestas aprobadas: "Píxel exacto" sí por defecto (R9.4), fondos por tramo y para jefes (R10.2), `src/ui/screen.lua` y `src/ui/backdrop.lua`, arreglo de la simulación (R3.2), objetivos, palancas y candidatas de balance (R11.2, R11.3; la regla de Rebote sigue pidiendo aprobación en la parada de la tarea 17).
- Commit de la Spec 014 hecho antes de empezar (e04638a). Decisión general en D-165.

## Criterio de éxito (prueba del usuario)

- ¿Alguna combinación deja al rival sin jugar o gana sola?
- ¿Se entiende antes de cerrar la carga que el primer turno es de un solo disparo?
- ¿El evento de mejora se elige a veces y otras no, o siempre igual?
- ¿Qué quería decir "Fogueo deberían salir"?
- ¿El Tahúr se nota con cada arma? ¿La Viuda se siente en control?
- ¿El juego se ve bien en ventana, maximizado y en pantalla completa? ¿El fondo ayuda o estorba?
- ¿Rebote + Punta hueca y Postas + Postas siguen ganando solas? ¿La Dinamita y el Fuego apetecen?
- Lo pendiente de `PRUEBA-014.md` (Trilladora, rarezas, guía).
