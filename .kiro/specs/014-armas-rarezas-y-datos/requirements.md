# Requisitos: 014 Trilladora de 9, daño por arma, rarezas y efectos en datos

Estado: aprobada por el usuario el 2026-12-18, con sus Propuestas (D-156 a D-161). Parte de cuatro mensajes del usuario del 2026-12-18 (citados abajo) y de las decisiones D-058, D-103, D-130, D-140, D-141 y D-142. Cada punto lleva su etiqueta: **Aprobado** (lo pidió o decidió el usuario), **Propuesta** (detalle del diseñador; lo aprueba el usuario con la Spec), **Hipótesis** (se mide y se puede quitar), **Medida** (solo se mide) o **Abierto** (lo decide el usuario en la parada de aprobación; se presentan opciones sin elegir).

## Situación que la motiva

- **La Trilladora se ve como un revólver.** Desde D-142 tiene 6 recámaras y `layout = "circle"`, y `make_geo` de `src/ui/load_view.lua` (y su equivalente en `src/ui/duel_view.lua`) usa el sprite del tambor de 6 para cualquier arma circular de 6 (D-146 punto 6, D-147 punto 3). El usuario: "has puesto la trilladora como revolver. porque?".
- **El usuario quería 9 recámaras con calentón**, no 6: "la idea era que siguiera con 9, pero que entre 3 disparos entrara en calentado". D-142 cambió las dos cosas a la vez.
- **No hay margen para que un arma cambie el daño.** El Plomo hace 2 y casi todas las balas hacen 1: un "-1 por bala" deja a cero la mitad de las balas. El usuario: "subir mas la vida y asi el daño de las balas, para que la trilladora tuviera menos daño, porque usa balas de punta fina".
- **La lógica está repartida.** Los efectos de las balas están en `src/rules/bullets.lua` (un resolutor por bala), los de las balas de arma y los rasgos de personaje en `src/rules/duel.lua` (1364 líneas; por ejemplo `cross_rounds` lee `CharData.juana` y `weapon_bullet_effects` nombra la Metralla y el Trébol) y los combos en `src/rules/combos.lua` más `apply_combo`. Para cambiar una bala hay que tocar reglas. El usuario: "poder tener toda la logica separada para que pueda tocar por un lado combos, por otro lado armas, personajes".
- **Todas las balas salen igual de a menudo.** `Events.draw` saca balas distintas con la misma probabilidad (`reward_pool` más `weapon_pool`). La Dinamita se elige el 67 % de las veces (propuesta 013). El usuario: "categoria, rare, legendario, comun etc, para meterle porcentajes".

## Mensajes del usuario (mandan sobre cualquier resumen)

1. "Oye, has puesto la trilladora como revolver. porque? que hemos hecho.."
2. "Claro pero no la idea era que siguiera con 9, pero que entre 3 disparos entrara en calentado. tambien pense lo siguiente, subir mas la vida y asi el daño de las balas, para que la trilladora tuviera menos daño, porque usa balas de punta fina por ejemplo. seria valorar balancear las armas. Y luego no se si lo hicimos, pero los turnos deberian ser por jugador no deberia contrar los disparor, porque sino la trilladora hace 3 turnos porque dispara 3 veces"
3. "Agregamos, logia de codigo , quizas para que yo pueda tocar tambien ?¿ No se si esta hexaagonal o mejor incluso pero estaria bien poder tener toda la logica separada para que pueda tocar por un lado combos, por otro lado armas, personajes, etc... por ejemplo las balas pense en meterle categoria , rare, legendario, comun etc, para meterle porcentajes que te salgan X tipo de bala, mas lo que deberiamos ya tener que hay balas que solo salen para un tipo de arma"
4. "Adelante , crea la speck, las task, y luego el workklfow, y porfavor revisa que modelo hace cada tarea , no tiene sentido usara todo opus 5.5"

## Objetivo

Que la Trilladora vuelva a ser la de 9 recámaras con calentón, se vea distinta del revólver y pegue menos por bala; que cada arma pueda cambiar el daño; que las balas tengan rareza; y que el usuario pueda cambiar balas, armas, personajes, combos, rivales y rarezas tocando solo `src/data/`, con una guía corta.

## Pilares (`.kiro/steering/product.md`)

| Requisito | Pilar que refuerza |
| --- | --- |
| R1 Trilladora de 9 | Suerte que se controla (el turno caliente es una decisión: esperar o recargar) |
| R2 Escala y daño por arma | Combinaciones (la misma bala vale distinto según el arma) |
| R3 Dibujo de la Trilladora | Legible en 10 segundos |
| R4 Rarezas | Partidas cortas y distintas |
| R5 Efectos en datos | Ninguno directamente: es una petición del usuario para poder tocar el juego. Sirve a todos los pilares porque abarata probar cambios |
| R6 Guía | La misma que R5 |

## Fuera de alcance

- Balas, personajes, rivales o combos nuevos. La reorganización (R5) los hace posibles; crearlos es otra Spec.
- Arquitectura hexagonal o por capas: el usuario lo preguntó y se descartó por excesiva.
- Cambiar el comportamiento del juego durante la reorganización (R5.6).
- Cambiar la Carabina, la Recortada o la Palanca salvo el daño por arma (R2) y lo que pida la medida (R8).
- Online, salvo que las fotos y la verificación sigan funcionando (R9).

## Definiciones

- **Ráfaga:** disparo de `shots_per_fire` recámaras seguidas (3 en la Trilladora).
- **Turno:** el turno propio de un lado. Una ráfaga entera es un solo turno.
- **Escala:** número por el que se multiplican a la vez la salud y todos los números de daño, escudo y curación, para que el juego quede igual pero con números más grandes.
- **Efecto:** una entrada de una lista cerrada de acciones (hacer daño, dar escudo, quemar...) que se declara en los datos con sus números. Lo ejecuta un solo intérprete en las reglas.
- **Rareza:** categoría de una bala con un peso. El peso decide la probabilidad de salir en una oferta.

## Requisitos

### R1. Trilladora con 9 recámaras y calentón (Aprobado; modifica D-142)

1. `capacity` 9 y `shots_per_fire` 3 (3 ráfagas). Sigue circular, sin giros, con `reload_turns` 1, `overheat` y `max_fuses` 1 (D-142).
2. El calentón no cambia: tras cada ráfaga, el turno propio siguiente es caliente; en él se espera o se recarga, y la recarga usa ese turno y no cuesta el siguiente (D-142, R1.3 a R1.5 de la Spec 013).
3. **Una ráfaga es un turno** (Aprobado, confirmado por el usuario): las quemaduras, las mechas, la pérdida de escudo y el pago del suceso avanzan una vez por turno, no por recámara disparada. Ya funciona así (`start_turn` en `src/rules/duel.lua`). Esta Spec añade una prueba que lo cubre: tras una ráfaga de 3 con el rival quemado y con una mecha encendida, la quemadura y la mecha bajan 1 turno, no 3.
4. **Ráfaga vacía con la cartuchera inicial (Aprobado: opción A, sin regla nueva).** Con 5 balas en 9 recámaras, las recámaras 6 a 9 quedan vacías. Tras la segunda ráfaga (balas 4 y 5 y un hueco) no queda ninguna bala viva. El turno siguiente es una recarga obligatoria; como cae en el turno caliente, la recarga usa ese turno y no cuesta nada más. Para el jugador es lo mismo que perder el turno (usuario: "Si tiene 5 balas, no hará calentado pero tendrá que recargar que será lo mismo perder el turno"). No hay ráfaga de tres huecos: esa venía de la recarga de 3 turnos de D-103. Una prueba en la tarea 8 confirma la secuencia: ráfaga, turno caliente, ráfaga con un clic y recarga obligatoria en el turno caliente.
5. **El Molinero** vuelve a un tambor de 9 (Propuesta: el de 6 de la Spec 013 más Plomo, Fogueo y Plomo, las tres que D-103 le quitó). Su salud se mide (R8).
6. **Pistoleros del pueblo con Trilladora** (Hilario Hierro): su carga pasa a 9 recámaras con balas de su cartuchera.
7. **Fotos:** las fotos locales de la Trilladora con 6 recámaras siguen siendo válidas (caben en 9; las recámaras 7 a 9 quedan vacías). La regla de descarte de D-146 punto 5 no cambia.
8. Textos `pro` y `con` de la Trilladora al día (9 recámaras, calentón, punta fina).

### R2. Escala de salud y daño, y daño por arma (Aprobado; números Propuesta)

1. **Escala** (Propuesta: ×2). Se multiplican por la escala, a la vez y solo en `src/data/`: salud de personajes y rivales y su escalado; daño, escudo, curación, quemadura y mecha de cada bala; bonos (Rebote, Plata y su tope, cadena de El Predicador, cruce de Juana, Saloon); curación entre duelos; castigos de salud de sucesos y eventos (diligencia, Saloon); `max_hp_mod` de las armas; y los umbrales del bot que dependen de la salud.
   - Alternativa: ×3 (más margen para modificadores pequeños; la salud pasa de 2 a 3 cifras en algún jefe escalado y se lee peor).
2. **Prueba de la escala:** con la escala aplicada y el daño por arma a 0, `--sim 2000` da las mismas tasas de victoria que antes (iguales, o dentro de 0,5 puntos donde un mínimo de 1 de salud las cambie: pago de sucesos y asalto a la diligencia). Se anota la diferencia en `BITACORA.md`.
3. **Daño por arma** (`damage_mod` en `src/data/weapons.lua`, 0 por defecto). Se suma a la base de cada impacto de una bala que hace daño al disparar, en el arma de quien dispara, para los dos lados. No toca escudo, curación, quemaduras ni mechas. Un impacto nunca baja de 1 por el modificador. Propuesta: Trilladora -1 (punta fina: con la escala ×2 el Plomo pasa de 4 a 3), las demás 0 hasta medir.
4. El evento `damage` lleva el modificador en su desglose (`parts.weapon`), para que el registro y la previsión digan "3 (4 -1 punta fina)".
5. La previsión de la carga (`Preview`), la intención del rival y el bot usan la misma regla (no la recalculan en la UI).

### R3. Dibujo propio de la Trilladora (Aprobado; forma Propuesta)

1. Valor nuevo de `layout`: `"gatling"` (solo presentación). La pantalla elige el dibujo por `layout`, no por `capacity`: un arma circular de 6 con `layout = "circle"` sigue siendo el revólver.
2. **Forma (Propuesta):** nueve cañones en corona alrededor de un eje, en tres grupos de tres separados por un hueco visible. Cada grupo es una ráfaga. Hecho con primitivas o con la técnica de `src/ui/sprites.lua`; sin assets externos.
3. **Ráfaga que sale:** las tres recámaras que dispararán en el próximo disparo llevan una marca común (arco o banda) en la carga y en el duelo, también en el tambor del rival cuando se ven.
4. Turno caliente: el dibujo se tiñe o humea mientras dure, además del sello "CALIENTE" de D-155.
5. Los números de recámara, el cordón de combos, la marca de la Cuenta atrás y el arrastre de balas en la carga funcionan igual que en el disco de hoy.
6. Se comprueba en captura (`--char chico --weapon gatling`) en la carga, en el duelo frío y en el turno caliente, y con El Molinero en el lado rival.

### R4. Rarezas de bala (Aprobado; nombres y pesos Abierto)

1. Archivo nuevo `src/data/rarities.lua` con la lista de rarezas, en orden, con su nombre y su peso. Cada bala de `src/data/bullets.lua` lleva `rarity`.
2. **Nombres, número y pesos iniciales (Aprobado: opción B).** 4 rarezas: Común 55, Poco común 28, Rara 14, Legendaria 3. Los pesos son provisionales y se ajustan en la medida (R8.2).
3. **Reparto inicial (Propuesta):**

   | Rareza | Balas | Por qué |
   | --- | --- | --- |
   | Común | Rebote, Doble, Fuego, Esquiva, Whisky | Efecto simple |
   | Poco común | Lazo, Plata | Piden pensar la posición |
   | Rara | Punta hueca y las 4 balas de arma (Postas, Cierre, Metralla, Trébol) | Dependen del escudo del rival o del arma |
   | Legendaria | Dinamita | Hoy se elige el 67 % de las veces (propuesta 013) |

   Plomo y Fogueo no salen en ofertas y no llevan rareza.
4. **Sorteo:** cada bala del grupo de la oferta pesa lo que pesa su rareza; si una rareza no tiene ninguna bala en el grupo, no cuenta. Las balas siguen saliendo distintas en una misma oferta. Una sola tirada por bala ofrecida, como hoy (`Events.draw`): el número de tiradas del generador no cambia, solo qué balas salen.
5. **Balas de arma:** `weapon_pool` sigue igual (D-130, D-139): las balas de arma solo entran en la recompensa de su arma (normal, jefe y botín de Most Wanted) y no en el vendedor ni en la diligencia. Dentro de la oferta pesan según su rareza.
6. **Ofertas de jefe y Most Wanted (Propuesta):** pesos propios en `rarities.lua` (`boss_weights`, propuesta Común 30, Poco común 30, Rara 28, Legendaria 12). Vendedor y diligencia usan los pesos normales.
7. **Pantalla:** cada tarjeta de bala en la recompensa, el vendedor y la diligencia muestra su rareza (nombre y color del marco). Textos en `src/ui/text.lua`; el nombre de la rareza sale de los datos.
8. **Medida:** `--sim` informa de cuántas veces sale y se elige cada rareza por cada 100 ofertas.

### R5. Efectos en datos con un intérprete único (Aprobado; alcance Abierto)

1. Balas, armas, personajes, combos y rivales se definen en `src/data/` (un archivo por cosa, como hoy). Sus efectos son entradas de una **lista conocida de efectos**, con sus números. Un solo módulo de reglas (`src/rules/effects.lua`) los ejecuta. `duel.lua` llama al intérprete en momentos fijos (al resolver una bala, al terminar un disparo, al empezar un turno, al recargar, al girar) en lugar de llevar el código de cada bala o rasgo.
2. **Alcance (Aprobado: opción A, recomendada por el diseñador a petición del usuario; D-160).** El usuario pidió la mejor opción por arquitectura y diseño. Con los datos se cambian números y se combinan efectos de una lista cerrada (por ejemplo, una bala nueva que hace 3 de daño y quema 1 turno). Un efecto que no está en la lista se programa como una función en `effects.lua`, con su prueba. Se descartan:
   - **B** (momentos y condiciones combinables en los datos): crea un lenguaje propio dentro de los datos. Las combinaciones que hay que probar crecen mucho, una combinación rara puede romper el duelo sin que se note, y la pantalla tendría que explicar reglas que nadie ha diseñado (pilar "legible en 10 segundos").
   - **C** (funciones Lua dentro de los datos): vuelve a mezclar lógica y datos, que es lo que esta Spec quiere separar, y el determinismo de las fotos y del servidor (Spec 011) dependería de que cada función no use azar ni reloj.
   - A deja la puerta abierta: si un efecto nuevo se repite, se añade al catálogo una vez y desde ahí se usa solo con datos.
3. **Personajes (Propuesta):** el rasgo pasa de un nombre (`trait = "double_first_slot"`) a una tabla con su tipo y sus números (`trait = { kind = "repeat_slot", slot = 1 }`). Cada tipo de rasgo cambia una regla del tambor, como hoy. Las reglas no leen el id del personaje (hoy `cross_rounds` lee `CharData.juana`).
4. **Armas:** siguen siendo campos (`src/data/weapons.lua`); se documenta cada campo en el archivo y en la guía. Ningún cambio de comportamiento.
5. **Rivales:** siguen en `src/data/rivals.lua` y `src/data/townsfolk.lua`; solo se comprueba que nombran balas, armas y comportamientos que existen.
6. **Sin cambios de comportamiento.** La reorganización no cambia ningún resultado: misma semilla y mismas decisiones, mismos eventos en el mismo orden, con los mismos campos. Se comprueba con una huella guardada antes de empezar (R7.1).
7. **Validación de datos (Propuesta):** al arrancar y en `--test`, cada bala, rasgo, combo, arma, rival y rareza se comprueba contra la lista de efectos y campos. Un error dice en español qué archivo, qué entrada y qué falta ("bullets.lua, fuego: el efecto 'quemar' necesita 'turns'").
8. **Prueba de que la lógica está separada:** `duel.lua`, `bullets.lua` y `combos.lua` de `src/rules/` no nombran ningún id de bala, arma ni personaje (una prueba busca los ids de `src/data/` en esos archivos).

### R6. Guía para el usuario (Aprobado)

1. `Revolver/docs/COMO-CAMBIAR.md`: una página por tema, corta, con un ejemplo real copiado de los datos: cambiar una bala, crear una bala combinando efectos, cambiar un arma, cambiar un personaje, cambiar o quitar un combo de un arma, cambiar una rareza y sus pesos, cambiar un rival.
2. Lista de efectos y campos con una línea cada uno (la misma de `effects.lua`).
3. Qué comprobar después de cambiar algo: `check.ps1`, `--sim 2000` y qué mirar en la salida, y subir `rules_version` (D-113).
4. Qué no se puede hacer solo con datos (un efecto que no está en el catálogo) y dónde habría que programarlo (`src/rules/effects.lua` y su prueba).

### R7. Equivalencia, medida y ajuste

1. **Línea base** (antes de tocar nada): huella de los eventos de N partidas del bot con semillas fijas (todos los personajes y armas, también rivales y sucesos) y la salida de `--sim 2000`, guardadas fuera de `src/`. Una prueba compara la huella. La reorganización (R5) debe dar la misma huella; la escala (R2.1) se compara con R2.2.
2. **Medida antes y después** en `BITACORA.md`: la línea base, tras la escala, tras la Trilladora de 9 y tras el ajuste.

### R8. Objetivos de balance (Medida y ajuste)

1. Con `--sim 2000`, ajustando solo números de `src/data/`:
   - Relación de medianas entre armas de 2 como mucho (D-058).
   - Trilladora: como mucho 1,5 veces el daño por turno del revólver y duelos de 4 turnos o más (Spec 013 R7.1).
   - Desbloqueo de la Trilladora entre el 10 y el 25 %.
   - Curva R5.2 del revólver: no empeora frente a la línea base.
   - Tope PvP: ninguna combinación nueva por encima del 10 %.
2. Palancas permitidas: `damage_mod` y `max_hp_mod` de cada arma, salud de El Molinero y pesos de rareza. Dos rondas como mucho; si tras ellas algo sigue fuera, parar y proponer.
3. Cada cambio queda en `DECISIONES.md` con la medida antes y después.

### R9. Determinismo, versiones y fotos

1. Misma semilla y mismas decisiones, mismo duelo y misma partida.
2. `rules_version` sube en cada tarea que cambia reglas o números (D-113). La reorganización no la sube si la huella es igual.
3. `src/net/verify.lua` y `replay.lua` siguen funcionando con las reglas nuevas.

## Decisiones del usuario (2026-12-18)

- R1.4: opción A, sin regla nueva (con 5 balas la recarga obligatoria cae en el turno caliente).
- R4.2: opción B, 4 rarezas 55 / 28 / 14 / 3.
- R5.2: opción A (catálogo cerrado), recomendada por el diseñador a petición del usuario.
- Propuestas aprobadas ("Está bien"): escala ×2 (R2.1), Trilladora -1 por impacto (R2.3), dibujo en tres grupos de tres (R3.2), reparto de rarezas (R4.3), pesos de jefe 30 / 30 / 28 / 12 (R4.6), tambor de 9 de El Molinero (R1.5), rasgos como tabla (R5.3) y validación de datos (R5.7). Siguen siendo números provisionales que mide la tarea 13.
- Decisiones: D-156 (Trilladora de 9, modifica D-142), D-157 (escala y daño por arma), D-158 (dibujo), D-159 (rarezas), D-160 (reorganización) y D-161 (modelos por tarea).

## Criterio de éxito (prueba del usuario)

- ¿Se distingue la Trilladora del revólver de un vistazo? ¿Se ve qué tres balas salen en la próxima ráfaga?
- ¿La Trilladora se siente fuerte pero no la mejor siempre?
- ¿Se nota cuándo una bala es rara o legendaria y apetece más?
- ¿El usuario consigue cambiar una bala y un arma él solo con la guía y ve el cambio al jugar?
