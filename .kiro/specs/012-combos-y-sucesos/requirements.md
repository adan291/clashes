# Requisitos: 012 Combos y sucesos

Estado: borrador, pendiente de aprobación. Diseño delegado por el usuario ("tú eres el experto, adelante", 2026-12-12). Parte del estado tras D-123 (bloque D de las notas de juego). Cada punto lleva su etiqueta: **Aprobado** (lo pidió o decidió el usuario), **Propuesta** (diseño del agente, la aprueba el usuario) o **Hipótesis** (se prueba y se puede quitar).

## Situación que la motiva (tras D-123)

- Todos empiezan con Plomo x4 + Fogueo, cargados Plomo, Plomo, Fogueo, Plomo, Plomo y la recámara 6 vacía. Salud 19 a 21. El Plomo es fijo salvo en el Enterrador. Rivales con 11 a 21 de salud, escalado desde el duelo 2 y curación 12.
- Medida con el bot y el revólver: pasan el jefe 1 entre el 38 % y el 69 %, llegan al duelo 10 entre el 13 % y el 40 % y ganan a El Juez entre el 4,5 % y el 10 %.
- **La Viuda** es la peor: gana el duelo 1 el 72 % y su mediana de racha es 3. No recarga por voluntad, y su recarga obligatoria gratis tarda en llegar con 5 balas y una recámara vacía.
- **Armas:** Recortada, Carabina y Trilladora son mucho más fáciles que el revólver para el bot. La relación entre la mejor y la peor mediana es 6; el objetivo de `DISENO.md` es 2 como mucho.
- El valor de una bala casi no depende de sus vecinas (pilar "Combinaciones"). Solo el Rebote mira al disparo siguiente.

## Objetivo

Que la posición de cada bala en el tambor importe, que recargar y girar sean decisiones con algo a cambio, que el duelo tenga sorpresas que obliguen a elegir entre una bala y la salud, que cada arma tenga una bala propia y que La Viuda deje de ser la peor. Todo sin bonus planos de "+1 de daño".

## Regla del usuario (Aprobado)

Nada de bonus planos de "+N de daño": pisan los rasgos (El Predicador +1 al repetir, Rebote +2, Juana cruza Plomo y Fogueo) y el Saloon. Los combos, la recarga y el giro dan efectos de otro tipo: estados (quemadura, escudo, mecha), impactos o disparos extra, anular, mover el puntero, tiempo o información.

## Fuera de alcance

Personajes, armas y rivales nuevos; rediseño de los tambores de los rivales (se miden con los combos tal como están); cambios en La Horca salvo que las fotos disparen con las reglas nuevas; online; aspectos; más de 3 combos; balas nuevas fuera de las 4 de arma (R5).

## Definiciones

- **Hueco:** recámara vacía o gastada (como para Plata).
- **Orden de disparo:** el orden en que el puntero recorre el tambor. En armas circulares (revólver, Trilladora) la recámara de antes de la 1 es la última. En la Carabina la 1 no tiene recámara de antes. En la Recortada, el caño izquierdo va antes que el derecho.
- **Justo antes / justo después:** la recámara anterior o siguiente en el orden de disparo. Es una relación de posición dentro del tambor, no del disparo anterior: se cumple igual con cualquier giro.

## Requisitos

### R1. La Viuda: recarga en la última bala (Propuesta)

Pilar: suerte que se controla. Su regla del tambor sigue siendo la misma idea (recarga obligatoria gratis, nunca por voluntad), pero llega una bala antes.

1. Opción principal. La recarga de La Viuda es obligatoria cuando al empezar su turno le quedan `forced_reload_at` balas vivas o menos (provisional 1; en armas no circulares, balas vivas por delante del puntero). Sigue sin costarle el turno y sigue sin poder recargar por voluntad.
2. El umbral nunca pasa de `capacidad - 2` del arma. Con la Recortada (2 caños) queda en 0, como hoy: con 1 recargaría tras cada disparo y elegiría siempre su mejor caño.
3. La bala viva que quedaba vuelve a la cartuchera al recargar, como todas.
4. Opción de reserva, si la principal no basta o se pasa: salud 19 -> 22 (`hp` en `src/data/characters.lua`) con la regla de hoy. Se prueba solo si la principal falla los objetivos de R1.7 en dos ajustes.
5. Datos: `viuda.forced_reload_at = 1` en `src/data/characters.lua`. La regla lee el campo, no el id del personaje.
6. Eventos: los de hoy (`reload` con `forced = true`, `spin` si el arma gira, `trait` con `trait = "free_forced_reload"`), con `live_left = N` en el `reload` cuando la recarga llega con balas vivas.
7. Textos:
   - Rasgo en la selección: "Recarga gratis con 1 bala o ninguna; nunca por voluntad".
   - Cartel del duelo cuando le queda 1 bala: "ÚLTIMA BALA: RECARGA" (con 0 sigue "SIN BALAS: RECARGA").
   - Registro: "La Viuda recarga con su última bala sin perder el turno."
8. Medida (`--sim 2000`, revólver): La Viuda gana el duelo 1 entre el 80 % y el 90 %; su mediana de racha no es menor que la mitad de la mejor ni mayor que la mejor de los otros personajes; la curva de la Spec 009 R5.2 no se rompe para nadie.

### R2. Sucesos en mitad del duelo (Propuesta, idea del usuario)

Pilares: suerte que se controla (el aviso deja reaccionar) y partidas distintas.

1. **Cuándo salen.** Desde el duelo `from_duel` (provisional 3), en duelos sin jefe y sin condición, con probabilidad `chance` (provisional 1 de 2). Como mucho 1 suceso por duelo. Nunca en el duelo 1, con jefes, en práctica ni en duelos que ya traen condición (una sola rareza por duelo, por legibilidad). Salen en `camino`, `pve`, `daily` y `pvp`.
2. **Azar.** Todo con el generador del duelo y en `Duel.new`, en este orden y después de los giros iniciales: si hay suceso, cuál de la lista (uniforme) y en qué turno del jugador se avisa (entre `warn_turn_from` y `warn_turn_to`, provisional 2 a 4). La partida solo pasa a `Duel.new` si el suceso está permitido en ese duelo. Misma semilla y mismas decisiones, mismo suceso.
3. **Aviso.** Al empezar el turno del jugador elegido, después de quemaduras, mechas y pérdida de escudo, sale el aviso. Afecta a los dos lados. Cada lado paga al empezar su siguiente turno: primero el jugador (en su turno siguiente) y después el rival (en el turno del rival que sigue). Así los dos tienen un turno propio para reaccionar (disparar, girar o recargar para meter o quitar la bala pedida). Si el duelo acaba antes, no se paga.
4. **Pago con bala.** Se paga con balas vivas del propio tambor del tipo pedido. Se gastan las que dispararían más tarde en el orden de disparo desde el puntero (en la Recortada, el caño derecho antes que el izquierdo). La recámara queda gastada sin efecto y el puntero no se mueve. Si la recámara gastada es la actual, el siguiente disparo es un clic salvo que se gire o se recargue.
5. **Pago con castigo.** Quien no tiene balas válidas paga el castigo. Quien las tiene elige. El jugador elige con [1] (bala) o [2] (castigo) en una fase propia del duelo; el rival y los bots deciden con la regla de R2.8. La pérdida de salud no es daño: no la paran el escudo ni la Esquiva y nunca baja de 1. Un suceso nunca mata. La quemadura del Fuego en el granero es una quemadura normal (la paran el escudo y la Esquiva y puede matar, como la de una bala de Fuego).
6. **Espera de recarga.** A quien espera por una recarga de varios turnos no se le cobra hasta su siguiente turno real, igual que las quemaduras.
7. **Sucesos (4)**, en `src/data/incidents.lua`:

| Suceso | Paga con | Si no | Frase del aviso |
| --- | --- | --- | --- |
| Bandidos en la cresta | 1 Plomo | 2 de salud | "Bandidos en la cresta: gasta un Plomo o pierde 2 de salud." |
| Estampida | 1 Fogueo | 3 de salud | "Estampida: gasta un Fogueo para cubrirte o pierde 3 de salud." |
| Fuego en el granero | 1 bala que no sea Plomo | Quemado 2 turnos | "Fuego en el granero: gasta una bala que no sea Plomo o te quemas 2 turnos." |
| Cazarrecompensas | 2 balas cualesquiera | 4 de salud | "Cazarrecompensas: gasta dos balas o pierde 4 de salud." |

   Encaje con D-123: con el Plomo fijo, los Bandidos casi siempre se pueden pagar y la pregunta es si perder un disparo. La Estampida y el Granero piden el único Fogueo inicial o una bala de recompensa: hay que decidir si recargar para tenerla. El Cazarrecompensas pide 2 balas vivas: con 5 balas y una vacía, aprieta a quien llega con el tambor casi gastado. Los nombres evitan "Emboscada" (ya es una condición) y "Gatling" (se confunde con la Trilladora).
8. **Decisión del rival y del bot.** El rival paga con bala si tiene una válida; si no, castigo. El bot del jugador paga con castigo solo si su salud es mayor que el triple del castigo y la bala que perdería no es Plomo ni Fogueo; si no, con bala. El bot aleatorio elige al azar con su propio generador.
9. **Eventos:**
   - `incident_warn` { id, due = { player = turno, rival = turno } }.
   - `incident_choice` { who = "player", id, slots, penalty } cuando el jugador puede elegir (la fase pasa a `"incident"`; solo valen `player_pay_incident("bullet" | "penalty")`).
   - `incident_pay` { who, id, method = "bullet" | "penalty", slots, amount } y, para cada recámara gastada, `spent` con `incident = true`. El castigo emite `hp_loss` { who, amount } o `burn` con `incident = true`.
10. **Pantalla:**
   - Aviso: cartel "SUCESO" en la columna central y la frase del aviso, más "Al rival le pasa lo mismo". Mientras está pendiente, su icono y la frase corta ("Bandidos: 1 Plomo o 2 de salud") quedan bajo el titular.
   - Elección: dos botones, "[1] Gastar Plomo (recámara 5)" y "[2] Perder 2 de salud"; las recámaras que se gastarían salen resaltadas en tu tambor.
   - Registro: "Gastas el Plomo de la recámara 5 contra los bandidos.", "No tienes Plomo: pierdes 2 de salud.", "El Cobrador gasta un Plomo contra los bandidos."
   - El bot de capturas y `--keys` pueden pagar con 1 y 2. `--incident ID` fuerza el suceso para capturas (como `--cond`).
11. **Datos:** `src/data/incidents.lua` con `from_duel = 3`, `chance = {1, 2}`, `warn_turn_from = 2`, `warn_turn_to = 4`, `list` y cada suceso con `pay = { bullet = "plomo" | not_bullet = "plomo" | any = 2 }` y `penalty = { hp = N }` o `{ burn_turns = 2 }`.
12. **Medida:** `--sim 2000` informa el porcentaje de duelos con suceso, el pago elegido (bala o castigo) por suceso y la salud media perdida. La curva de la Spec 009 R5.2 no se rompe; el duelo 3 sigue entre el 75 % y el 90 %.

### R3. Combos por posición (Propuesta)

Pilar: combinaciones. Una bala vale más según la que tiene al lado, y como la pareja está dentro del tambor, funciona con cualquier giro.

1. Un combo es una pareja de recámaras vecinas en el orden de disparo. Se comprueba al resolver la bala que lo activa, mirando lo que está cargado en la recámara vecina **aunque esté gastada** (gastada por disparo, por Emboscada, por Lazo o por un suceso). Para el Salto de plata la vecina tiene que ser un hueco en ese momento.
2. Como mucho 3 combos, solo con balas existentes:

| Combo | Pareja | Efecto | Texto en pantalla |
| --- | --- | --- | --- |
| Mecha corta | Fuego justo antes de Dinamita | La mecha de esa Dinamita estalla en 1 turno tuyo en vez de 2 | "Fuego justo antes de Dinamita: la mecha estalla 1 turno antes." |
| Nudo | Lazo justo antes de Punta hueca | Antes del impacto, el escudo del rival pasa a 0; la Punta hueca hace su daño sin escudo | "Lazo justo antes de Punta hueca: quita el escudo del rival antes del impacto." |
| Salto de plata | Plata justo antes de un hueco | Al terminar el disparo, el puntero salta los huecos seguidos hasta la siguiente bala viva | "Plata justo antes de un hueco: el puntero salta los huecos que siguen." |

3. Ninguno suma daño plano. Mecha corta cambia el tiempo (estado), Nudo anula el escudo y Salto de plata mueve el puntero. Ninguno usa Plomo ni Fogueo, así que no tocan el rasgo de Juana ni la carga inicial: se forman con balas de recompensa.
4. **Casos:**
   - Se aplican a los dos lados, también a los rivales y fotos actuales (El Dinamitero y El Juez ya tienen Fuego antes de Dinamita). Los tambores de los rivales no se cambian en esta Spec.
   - Con El Chico, el combo se comprueba en cada una de las dos resoluciones de la recámara 1. El tope de 2 mechas sigue igual.
   - En disparos de varias recámaras (Trilladora), el combo se comprueba por recámara. El salto se hace al terminar el disparo entero, desde donde quede el puntero, si la Plata del combo se disparó en él.
   - Salto de plata: en un arma no circular, si no queda bala viva por delante, el puntero pasa del final (recarga obligatoria). En una circular sin balas vivas, no se mueve. En la Recortada no hace nada (no hay puntero).
   - La Esquiva sigue anulando el daño de la Punta hueca del Nudo.
   - El Nudo no hace nada si el rival no tiene escudo.
5. **Intención honesta:** `Duel:visible(side)` marca con `combo = id` las entradas que activarán un combo y simula el salto del puntero en la intención del rival. Con Tormenta se oculta como el resto.
6. **Eventos:** `combo` { who, combo, slot, neighbor_slot } justo después del `fire` de la bala que lo activa; después, el efecto: `fuse` con `turns = 1` (Mecha corta), `shield_break` { who, amount } (Nudo) o `pointer_skip` { who, from, to } (Salto de plata).
7. **Datos:** `src/data/combos.lua` con `order` y cada combo como `{ bullet, neighbor, side = "before" | "after", ... }`. Mecha corta `fuse_turns = 1`; Nudo y Salto sin números. Nombres y textos en `src/ui/text.lua`.
8. **Pantalla:**
   - En la carga y en el duelo, dos recámaras que forman combo llevan una marca entre ellas (un cordón con chispa), y la descripción de la bala añade la línea del combo.
   - Al activarse: texto flotante con el nombre ("Mecha corta") y línea de registro ("Mecha corta: la Dinamita estalla en 1 turno.").
   - "Ahora", "Luego" e "Intención" añaden "(Nudo)", "(Mecha corta)" o "(Salto)".
9. **Medida:** `--sim` informa cuántas veces se activa cada combo por cada 100 duelos y el daño medio por aparición de Dinamita, Punta hueca y Plata con y sin combo. Ninguna bala con combo supera el doble de daño medio por aparición que el Plomo (Spec 009 R6.3). La curva R5.2 no se rompe; si los rivales con combo cambian la curva del tramo 2, se anota, no se corrige aquí.

### R4. Recargar y girar como decisión (Propuesta e Hipótesis)

Pilar: suerte que se controla.

1. **Cerrar sin girar (Propuesta).** Al cerrar una recarga con un arma que gira al recargar, el jugador puede gastar `hold_spin_cost` giros voluntarios (provisional 1) para no girar: el puntero queda en la recámara 1 de su carga. Hace falta tener ese giro. Con Mediodía no se puede. Vale también en la recarga gratis de La Viuda. Con El Tahúr sustituye a su elección. El rival no lo usa.
   - El trato: recargar ya permite reordenar; con esto, el jugador paga un giro (un recurso del duelo) para controlar también por dónde empieza. Sin bonus de daño.
   - Datos: `hold_spin_cost = 1` en `src/data/weapons.lua` (revólver; las armas que no giran no lo necesitan).
   - Regla: `player_reload_close(carga, { hold = true })`; una petición sin giros o con Mediodía se rechaza sin cambiar nada.
   - Evento: `spin` { who, slot = 1, reload = true, held = true, spins_left }.
   - Pantalla: en la recarga, "[Espacio] Cerrar y girar" y "[G] Cerrar sin girar (gasta 1 giro): empiezas en la recámara 1". Registro: "Cierras sin girar: empiezas en la recámara 1 (te queda 1 giro)."
   - Bot: cierra sin girar si le queda un giro y su recámara 1 tiene su mejor bala.
2. **Vistazo (Hipótesis).** Cada giro voluntario descubre, durante el resto del duelo, una recámara más del rival tras su "Después" (hoy se ven 2; con dos giros, 4). Así girar con una buena bala en el puntero puede valer la pena por la información. No cambia ninguna otra regla. Con Tormenta no se ve nada.
   - Datos: `reveal_per_spin = 1` en `src/data/weapons.lua`.
   - Regla: `Duel:visible("rival")` devuelve `2 + reveal_per_spin * giros gastados` entradas.
   - Evento: `reveal` { who = "player", count }.
   - Pantalla: las recámaras descubiertas del rival se ven con su bala. Registro: "Al girar ves una bala más del rival."
   - No se puede medir con el bot (no lee la intención del rival). Se decide en la prueba del usuario y se puede quitar.
3. **Medida:** `--sim` informa los cierres sin girar por duelo. La curva R5.2 del revólver no se rompe. La relación de armas (R6) no empeora.

### R5. Balas propias de arma (Propuesta)

Pilares: combinaciones y partidas distintas. Cada arma tiene una bala que solo sale en sus recompensas y que premia jugarla como es.

1. Con un arma, su bala entra en el grupo de la recompensa (`reward_pool` más `weapon_pool[arma]`). No sale en el vendedor ni en la diligencia ni con otra arma. Las reglas resuelven la bala igual en cualquier tambor; solo la oferta depende del arma.
2. **Balas (4)**, en `src/data/bullets.lua`:

| Arma | Bala | Efecto | Texto |
| --- | --- | --- | --- |
| Recortada | Postas | 1 impacto de 1. En una descarga de los dos caños (F), 3 impactos de 1 (el escudo se aplica a cada uno) | "Postas: 1 de daño; en una descarga doble, 3 impactos de 1." |
| Carabina | Cierre | 1 de daño. Si al dispararla no queda ninguna bala viva por delante, tu siguiente recarga no te cuesta el turno | "Cierre: 1 de daño; si es la última de la fila, recargas sin perder el turno." |
| Trilladora | Metralla | 1 de daño. Si las 3 recámaras de su ráfaga hacen daño, el rival queda quemado 2 turnos | "Metralla: 1 de daño; si toda su ráfaga hace daño, quema 2 turnos." |
| Revólver | Trébol | 2 de daño. Si dispara justo tras tu giro voluntario en este turno, recuperas ese giro | "Trébol: 2 de daño; si sale tras tu giro, recuperas el giro." |

3. El Trébol es para el revólver, que el bot juega peor que las otras armas: da al giro voluntario algo a cambio, sin daño plano. Se puede quitar sin tocar las otras tres.
4. **Casos:**
   - Postas con El Chico en la recámara 1: cada resolución mira si va en una descarga doble.
   - Cierre: la recarga gratis se guarda hasta la siguiente recarga del duelo y no se acumula. Con La Viuda no hace nada extra.
   - Metralla: "hacen daño" = daño mayor que 0 tras escudo y Esquiva. La quemadura es la normal: renueva sin acumular.
   - Trébol: solo el giro voluntario del mismo turno; el de recarga no cuenta. Nunca supera los giros del arma.
5. **Datos:**
   - `src/data/bullets.lua`: `postas = { damage = 1, hits_double = 3 }`, `cierre = { damage = 1 }`, `metralla = { damage = 1, burn_turns = 2, burn_damage = 1 }`, `trebol = { damage = 2, refund_spins = 1 }`.
   - `src/data/run.lua`: `weapon_pool = { revolver = {"trebol"}, shotgun = {"postas"}, carbine = {"cierre"}, gatling = {"metralla"} }`.
6. **Eventos:** los normales (`fire`, `damage`, `burn`) más `bullet_effect` { who, bullet, effect = "triple" | "free_reload" | "burn" | "refund_spin", ... }. Una recarga gratis por Cierre lleva `free = true` en `reload`.
7. **Pantalla:** sprite e icono propios dibujados en código con la paleta (sin assets nuevos), descripción en la carga y línea de registro ("Postas: descarga doble, 3 impactos.").
8. **Medida:** `--sim` informa elección y daño medio por aparición de cada bala de arma. Ninguna supera el doble que el Plomo sin justificarlo en `DECISIONES.md`.

### R6. Medida y ajuste

1. `--sim 2000` informa además: sucesos (R2.12), combos (R3.9), cierres sin girar (R4.3), balas de arma (R5.8) y, para La Viuda, recargas por duelo y cuántas llegan con 1 bala viva.
2. Objetivos con el bot:
   - La curva de la Spec 009 R5.2 por personaje con el revólver.
   - La Viuda según R1.8.
   - Relación entre la mejor y la peor mediana de racha por personaje y arma de 2 como mucho (`DISENO.md`, "Equilibrio"). Hoy es 6.
3. Palancas, solo números en `src/data/`: `max_hp_mod` y `reload_turns` de las armas, números de las balas de arma, castigos y probabilidad de los sucesos, `forced_reload_at` de La Viuda. Cada cambio se registra en `DECISIONES.md` con su medida antes y después.
4. Si tras dos rondas de ajuste la relación de armas sigue por encima de 2, se para, se anota en `ESTADO.md` y se propone al usuario un cambio de regla (por ejemplo, que el bot juegue mejor el revólver) en vez de seguir moviendo números.
5. Cada tarea que cambia reglas o números sube `rules_version` en `src/data/versions.lua` (D-113).

### R7. Reglas del repositorio

1. Reglas puras en `src/rules/`: sin `love.graphics`, `love.audio` ni `love.window`. La pantalla solo anima los eventos.
2. Determinismo: todo el azar nuevo sale del generador del duelo (sucesos) o de la partida (ofertas de recompensa), en un orden fijo documentado en `src/rules/duel.lua` y `src/rules/run.lua`. Una prueba repite el mismo duelo con la misma semilla y las mismas acciones y compara la lista de eventos.
3. Ninguna regla nombra un arma, un personaje ni un suceso por su id: leen campos de `src/data/`.
4. Toda regla nueva lleva prueba en `tests/`. Sin dependencias ni assets nuevos.
5. Nombres originales: ningún suceso, combo ni bala copia Bang!, Balatro ni Slotbound.

## Números provisionales (resumen)

| Dónde | Campo | Valor |
| --- | --- | --- |
| `characters.lua` | `viuda.forced_reload_at` | 1 (reserva: `hp` 22) |
| `incidents.lua` | `from_duel`, `chance`, `warn_turn_from`, `warn_turn_to` | 3, 1 de 2, 2, 4 |
| `incidents.lua` | castigos | Bandidos 2, Estampida 3, Granero quemado 2 turnos, Cazarrecompensas 4 |
| `combos.lua` | `mecha_corta.fuse_turns` | 1 |
| `weapons.lua` | `hold_spin_cost`, `reveal_per_spin` | 1, 1 |
| `bullets.lua` | Postas, Cierre, Metralla, Trébol | ver R5.5 |
| `run.lua` | `weapon_pool` | una bala por arma |

## Criterio de éxito

El usuario juega tres partidas (una con La Viuda y una con un arma que no sea el revólver) y dice:
- si ha montado alguna pareja de combo a propósito y si entendió cuándo saltó;
- si algún suceso le hizo cambiar lo que iba a hacer en su turno;
- si ha cerrado alguna recarga sin girar;
- si La Viuda ya no se siente la peor.
