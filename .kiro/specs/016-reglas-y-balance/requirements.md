# Requisitos: 016 Reglas y balance

Estado: **aprobada por el usuario el 2026-12-21** (D-180 a D-188), con sus Propuestas; las decisiones abiertas se delegaron en el criterio del diseñador: Plata B (R5.3), Cierre con Cuenta larga y Traca, sin Cerrojo (R6.2), Saloon a una sola copia (R3.2), Doble según R4.2 a R4.4 y Trilladora según R8.2 y R8.3 (se miden 7, 8 y 9 balas). Parte de los mensajes del usuario (citados abajo) y de las decisiones que ya tomó (1 a 10 del encargo). Cada punto lleva su etiqueta: **Aprobado** (lo pidió o decidió el usuario), **Propuesta** (detalle del diseñador; lo aprueba el usuario con la Spec), **Hipótesis** (se mide y se puede quitar), **Medida** (solo se mide) o **Abierto** (lo decide el usuario en la parada de aprobación).

Los números van en la escala ×2 de hoy (D-157) y salen de `src/data/` con `rules_version` 27 (D-177). `DISENO.md` sigue en parte con la escala antigua; esta Spec da siempre el número del código.

## Situación que la motiva

- El usuario juega una partida normal con La Viuda y la Trilladora y no pasa del duelo 1: con 5 balas en 9 recámaras, el calentón y la recarga no le llega el daño.
- El Plomo a 4 (escala ×2) quedó alto frente a las otras balas y armas; la Doble (2 + 2) no tiene sentido con el Plomo a 4.
- El Armero suma +2 por bala para toda la partida y se acumula; el usuario no entendió qué pagaba.
- El Saloon no deja claro qué bala recibe el bonus.
- El Cierre se siente fuerte con su recarga gratis y 2 de daño.
- Juana Desastre: su Plomo debería dar un escudo que dura (Barril) y su Fogueo, un poco de daño.
- En la línea "Ahora" de la Trilladora la marca de mejora sale al final ("+6 de escudo +2") y no se sabe de qué bala es.

## Medida de partida (`--sim 300`, código de hoy, `rules_version` 27, 2026-12-21)

| Medida | Valor | Objetivo |
| --- | --- | --- |
| Relación de armas (mediana mejor / peor) | 2,00 (El Chico / Revólver 8 frente a La Viuda / Revólver 4) | 2 como mucho: en el límite |
| Medianas de 4 | La Viuda con Revólver y con Trilladora; Juana con Recortada | - |
| Curva R5.2 (revólver) | Fuera para los 5 personajes. El Chico pasa el jefe 1 el 79,7 % (40-60); Juana gana el duelo 1 el 98,0 % (75-90); La Viuda llega al duelo 10 el 13,0 % (15-30) | Dentro |
| Desbloqueo de la Trilladora (racha 10 con revólver) | 5,5 % | 10-25 % |
| Tope PvP (llegan a 50) | 1,0 % como mucho (El Predicador / Carabina) | 10 % como mucho: cumple |
| La Viuda / Trilladora | Bot: gana el duelo 1 el 97,0 %, pasa el jefe 1 el 27,3 %. Bot aleatorio: racha media 0,15 (el resto, de 0,89 a 7,42) | - |
| Plata, daño por aparición | 1,26 a 1,85 veces el Plomo según el arma; 2,11 con Salto de plata en la Trilladora | 2 como mucho (R3.9 de la Spec 012) |
| Cierre | Elegido el 3,2 %; 0,00 recargas gratis por duelo (el bot nunca lo deja el último) | Más de 0,2 por duelo (R4.10 de la Spec 013) |
| Trilladora, daño por turno | 1,13 veces el revólver, 7,3 turnos por duelo | 1,5 como mucho y 4 turnos o más (R7.1) |
| Juana / Trilladora en PvP | Racha media 10,73 (la siguiente, La Viuda / Recortada, 6,54) | - |

Lectura: el bot juega la Trilladora mucho mejor que una persona (la simulación ya avisa de que su curva no es fiable). La racha media del bot aleatorio con La Viuda / Trilladora (0,15) es la medida que más se parece a lo que cuenta el usuario, y es la peor de las 20 combinaciones.

## Mensajes del usuario (mandan sobre cualquier resumen)

> Luego, la trilladora debería empezar con más balas, estoy intentando una normal y no soy capaz de pasar de la primera ronda porque con 5 balas de 9, el enfriamiento y la recarga no tengo daño suficiente para ganar la ronda. Por lo menos con la viuda
>
> Juana Desastre con las de plomo deberia ponerse barril que deberia contrar como escudo, pero deberia ser +1 y perdurar, asi tiene ams sentido que las de fogeo pero no esta tan rota, y fogeo que haga +1 de daño ademas del escudo claro . solo para este personaje esto. Y lo del escudo que perdura solo el de habilidad.
>
> Creo que plomo deberia hace +3, cambiamos valores para balancear el juego respecto a las otras armas pero creo que nos pasamos aqui, piensa esto y las demas con las otras armas etc.
>
> La bala cierre creo que es potente y deberia hacer +1 default pero afectarle otras balas y tener combos quizas.
>
> Armero creo que deberia ser solo +1 ya que la partida ira avanzando y sera sumatorio, no entendi bien lo de pagar con salud.
>
> Pagar 4 deberia dejarte seleccionar que bala quieres que haga ese +2 y creo que debriamos subirlo a +3
>
> La bala de Doble hace 2 + 2 pero deberia contar como dos disparos , y asi podemos cambiar la bala de plata a que sume por bala disparada, y si por ejemplo has lanzado bala doble pues contaria como 2 balas, etc.
>
> Hay que corregir textos.

Y en la segunda ronda: "1-Si bajarle uno de daño", "3-Propon tu si, solo pense que ya que no tienes que recargar pues no tuviera tanto daño que hicera solo 1 de daño", "4-[...] este cambio era porque sino doble no tenia mucho sentido, sobre todo porque plomo hace 4 ahora mismo", "5-Quizas podemos hacer referencia y que sea sumatorio por las balas de Plomo que has disparado en cada recarga antes, pero que doble le cuente un +2 y cosas asi para darle logica", "6-Si y no se si le pondria tope, quizas cuando recarga pierde si aun le quedan?", "7-Valora las balas por cada arma [...] y valora cuantas balas necesita cada pistola".

## Objetivo

Bajar el Plomo y las mejoras que se acumulan, dar a la Doble, la Plata y el Cierre una función propia que dependa de sus vecinas y del orden de disparo, dar a Juana un escudo que dura y obliga a pensar cuándo recargar, y que la Trilladora se pueda jugar desde el duelo 1. Después, rebalancear personajes y armas con los objetivos que ya comprueba `check.ps1`, documentando lo que quede fuera.

## Pilares (`.kiro/steering/product.md`)

| Requisito | Pilar que refuerza |
| --- | --- |
| R1 Plomo a 3 | Combinaciones (las balas especiales valen más que el Plomo) |
| R2 Armero +1 | Partidas cortas y distintas (la mejora ayuda sin decidir la partida) y Legible en 10 segundos (se sabe qué se paga) |
| R3 Saloon con bala elegida | Suerte que se controla (el jugador decide dónde va el bonus) |
| R4 Doble cuenta 2 y R5 Plata | Combinaciones (el valor de la Plata depende de lo que se dispara antes) y Suerte que se controla (el giro decide cuántas van antes) |
| R6 Cierre | Combinaciones |
| R7 Juana y el Barril | Suerte que se controla (cuándo recargar) y Combinaciones (Juana con muchos Plomo) |
| R8 Trilladora con más balas | Partidas cortas y distintas (las cuatro armas se pueden jugar) |
| R9 Rebalanceo | Partidas cortas y distintas |
| R10 Línea "Ahora" | Legible en 10 segundos |

## Fuera de alcance

- La pantalla Armería (cartuchera de todas las armas y balas) y el modo aleatorio de La Horca: Spec 017.
- El Predicador en la práctica.
- Balas, personajes, armas o rivales nuevos. Combos nuevos solo los del Cierre (R6) que apruebe el usuario.
- Cambiar el catálogo cerrado de efectos (D-160) más allá de los campos y efectos que pide cada requisito.
- Online: fotos, repetición y verificación siguen funcionando con los cambios (R11), sin funciones nuevas.

## Definiciones

- **Impacto:** cada golpe de daño directo de una bala al resolverse. Plomo, 1; Doble, 2; Postas en descarga doble, 2; la recámara 1 de El Chico, sus dos resoluciones. Las mechas y las quemaduras no son impactos.
- **Disparo que cuenta (para la Plata):** cada impacto de una bala que el tirador resuelve, haga daño o no (escudo, Esquiva). Un clic (hueco, gastada o Lazo) no cuenta. Qué balas cuentan lo decide el usuario (R5.3, **Abierto**).
- **Desde la recarga:** desde que el tirador cerró su última carga: la del principio del duelo o la de su última recarga (de pago o gratis).
- **Barril:** escudo de Juana que no se pierde al empezar su turno (D-010 no le afecta) y se pierde entero al recargar.

## Requisitos

### R1 Plomo a 3

- R1.1 **Aprobado.** El Plomo hace 3 de daño (hoy 4). Se acepta romper la escala par de D-177. Vale para los dos lados (rivales, fotos y pistoleros del pueblo usan el mismo dato).
- R1.2 **Aprobado.** Con la Trilladora (`damage_mod` -1) el Plomo hace 2 por impacto. El mínimo de 1 por impacto no cambia.
- R1.3 Las pruebas que comparan con el 4 de hoy pasan a leer el dato o al 3; la huella (`tests/golden`) se regenera a propósito.

### R2 El Armero +1

- R2.1 **Aprobado.** La mejora pasa de +2 a +1: Plomo +1 de daño, Fogueo +1 de escudo, hasta el final de la partida. Sin cambio en el precio (1 bala de la cartuchera u 8 de salud máxima) ni en que no se repite.
- R2.2 **Aprobado.** El texto deja claro qué se paga. **Propuesta** de texto: tarjeta "PLOMO +1: todos tus Plomo hacen +1 de daño hasta el final de la partida." y línea de precio "Precio: entregas 1 bala de tu cartuchera (la pierdes) o bajas 8 tu salud máxima (para siempre)." La pantalla de elegir pago repite qué se pierde: "Elige la bala que entregas" o "Salud máxima N -> N-8".

### R3 Saloon: el jugador elige la bala y el bonus es +3

- R3.1 **Aprobado.** "Pagar 4" (`saloon.cost` 4, sin cambio) da +3 (hoy +2) en el duelo siguiente a la bala que elige el jugador.
- R3.2 **Propuesta.** El bonus va a **una sola bala**, la copia que el jugador marca en la cartuchera, no a todas las de ese tipo. Hoy la regla guarda el tipo (`run.bonus_next_duel.bullet_id`) y suman todas las copias; con +3 y 4 Plomo o más eso duplicaría el daño de un duelo entero. La copia elegida se ve con la marca "+3" en la cartuchera del evento, en la carga y en el tambor del duelo, y su línea de registro dice "(+3 Saloon)".
- R3.3 Como hoy: se suma al primer impacto (en la Doble, al primero) y no se puede elegir una bala sin número (`no_bonus`, Esquiva). Se gasta al acabar el duelo siguiente.
- R3.4 **Hipótesis de coste.** La tarea comprueba primero cómo la carga sigue una copia concreta de la cartuchera. Si no hay forma sin cambiar el formato de la carga, para y pregunta antes de tocarlo.

### R4 La Doble cuenta como dos disparos

- R4.1 **Aprobado.** La Doble (2 + 2) cuenta como dos disparos (dos impactos) para todo lo que cuenta disparos. Hoy lo único que cuenta disparos es la Plata nueva (R5) y los números de la simulación y del piano.
- R4.2 **Abierto (delegado en el diseñador, a confirmar).** El +2 del Rebote solo va al primer impacto de la Doble (es lo que hace hoy).
- R4.3 **Abierto (delegado en el diseñador, a confirmar).** Para el límite de un disparo del primer turno (D-167) la Doble cuenta como una recámara: hace sus dos impactos (es lo que hace hoy).
- R4.4 **Propuesta.** Todo lo que cuenta recámaras sigue contando una: el Lazo convierte en clic la Doble entera, la ráfaga de la Trilladora son 3 recámaras, la Metralla mira recámaras y la cadena de El Predicador ve la Doble como una bala (no se encadena consigo misma).
- R4.5 El registro de la Doble dice "2 impactos" y la descripción de la bala "Dos impactos de 2; cuenta como dos disparos".

### R5 Plata: suma por disparo

- R5.1 **Aprobado.** La Plata suma +1 de daño por cada disparo que cuenta (Definiciones) del tirador desde la recarga, antes que ella. La Doble cuenta 2. Sustituye a la regla de hoy (+2 por recámara vacía o gastada, hasta +6).
- R5.2 **Propuesta.** Base 2 (como hoy) y tope +4. Con el tope, la Plata hace como mucho 6 (2 veces el Plomo, R3.9 de la Spec 012); con el revólver y el giro al azar, de media unos +2,3. Sin tope, en la Carabina de 8 una Plata en la recámara 8 haría 9 (3 veces el Plomo) sin riesgo.
- R5.3 **Abierto: qué disparos cuentan.**
  - **A. Solo Plomo** (lo que dijo el usuario): cuentan los impactos de Plomo y la Doble cuenta 2.
  - **B. Todas las balas de daño:** cuentan los impactos de cualquier bala con daño directo (Plomo, Doble, Rebote, Fuego, Punta hueca, Plata, Lazo, Postas, Cierre, Metralla, Trébol). No cuentan Fogueo, Esquiva, Whisky ni Dinamita.
  - Ver comparación en `design.md`. **Elegida: B** (D-184).
- R5.4 Cuenta solo lo del propio tirador. El contador vuelve a 0 al cerrar cualquier recarga (salvo lo que decida R6 para el Cierre) y al empezar el duelo.
- R5.5 Se ve: la Plata en el tambor y en "Ahora" muestra su daño de ese momento ("Plata 2 +3"); el registro dice "Plata: 2 +3 (3 disparos desde la recarga)". La previsión y la intención del rival usan el mismo número. La descripción de la bala: "2 de daño, +1 por cada disparo tuyo desde la recarga (máx. +4)".
- R5.6 El Salto de plata (Plata justo antes de un hueco) no cambia.

### R6 Cierre: 1 de daño y combos

- R6.1 **Aprobado.** El Cierre hace 1 de daño (hoy 2) y conserva su recarga gratis si al dispararlo no queda bala viva por delante.
- R6.2 **Abierto: combos del Cierre.** El diseñador propone tres; el usuario elige uno o más (detalle en `design.md`). Ninguno suma daño plano (regla del usuario, Spec 012).
  - **C1 Cerrojo:** Fogueo justo antes del Cierre. El Cierre te da también el escudo de ese Fogueo (con su mejora del Armero, si la tiene).
  - **C2 Cuenta larga:** la recarga gratis del Cierre no pone a 0 la cuenta de la Plata. Es una regla entre dos balas, sin posición.
  - **C3 Traca:** Dinamita justo antes del Cierre. La mecha de esa Dinamita estalla cuando recargas, si no ha estallado antes (el efecto `on_reload` de la Cuenta atrás, que ya existe).
  - **Elegidos: C2 y C3** (D-185). C1 descartado.
- R6.3 **Propuesta.** El bot carga el Cierre en la última recámara cargada con un arma no circular, para que su recarga gratis salga (hoy 0,00 por duelo). Objetivo de R4.10 de la Spec 013: más de 0,2 recargas gratis por duelo con la Carabina.

### R7 Juana Desastre y el Barril

- R7.1 **Aprobado.** El Plomo de Juana hace su daño y además le da Barril +1. Su Fogueo da su escudo y además hace +1 de daño al rival (hoy: Plomo con 2 de escudo normal; Fogueo con 2 de daño).
- R7.2 **Aprobado.** El Barril es escudo: absorbe daño de disparos, quemaduras y mechas, y cuenta para la Punta hueca ("el rival tiene escudo"). No se pierde al empezar su turno. Se pierde entero al cerrar cualquier recarga suya y al acabar el duelo. Sin tope.
- R7.3 **Aprobado.** Solo el escudo del rasgo dura. El Fogueo de Juana y los escudos de cualquier otro, como hoy.
- R7.4 **Propuesta.** El escudo normal absorbe antes que el Barril (el normal se iba a perder igual). El Nudo pone a 0 los dos. La Esquiva va antes que los dos, como hoy.
- R7.5 **Propuesta.** El extra de daño del Fogueo sigue sin Rebote, cadena ni Saloon (D-074); el Barril no recibe la mejora del Armero ni el Saloon.
- R7.6 Se ve: "Barril N" junto al escudo en el HUD de Juana (y del rival que sea una foto de Juana), línea de registro "Barril +1 (N)" y "Pierde el Barril (N) al recargar", y el botón de recarga avisa "pierdes el Barril" si lo tiene. Texto del rasgo: "Su Plomo le da Barril +1 (escudo que dura hasta recargar); su Fogueo hace también 1 de daño".
- R7.7 **Propuesta.** El bot de Juana no cambia su regla de recarga en esta Spec; se mide cuánto Barril pierde al recargar (Medida).

### R8 Trilladora con más balas

- R8.1 **Aprobado.** Con la Trilladora la partida empieza con más balas que las 5 de hoy. El número sale de la simulación por personaje y arma (R9). Criterio del usuario: con La Viuda se tiene que poder pasar el duelo 1.
- R8.2 **Propuesta.** Un campo del arma en `src/data/weapons.lua` (`start_extra`, lista de balas) suma esas balas a la cartuchera inicial y a la carga inicial, en las primeras recámaras vacías. Otro (`bandolier_max_mod`) sube el tope de la cartuchera en la misma cantidad, para que la Trilladora tenga los mismos huecos libres que las demás armas: el Plomo es fijo (D-123) y sin esto la cartuchera se llenaría de Plomo.
- R8.3 **Propuesta.** Número inicial: 3 Plomo más (8 balas en 9 recámaras, cartuchera de 13). Se miden 2, 3 y 4 (7, 8 y 9 balas). Las otras armas, 0: la Carabina con 5 en 8 no tiene huecos que disparen (recarga al acabar la fila) y es ya la más fuerte; la Recortada tiene 2 caños.
- R8.4 Vale en todos los modos que empiezan con la cartuchera inicial: El Camino, la racha, el desafío del día, La Horca y la práctica. La foto guarda la cartuchera real y su comprobación acepta el tope del arma.
- R8.5 La selección dice cuántas balas trae: "Empieza con 8 balas" en la ficha de la Trilladora.
- R8.6 Criterio de aceptación (**Propuesta**): con La Viuda / Trilladora, el bot gana el duelo 1 el 85 % o más y el bot aleatorio tiene una racha media de 1,0 o más (hoy 0,15), sin que la Trilladora pase de 1,5 veces el daño por turno del revólver (R7.1).

### R9 Rebalanceo de armas y personajes

- R9.1 **Aprobado.** Tras R1 a R8, el agente rebalancea personajes y armas con criterio de jugabilidad usando los objetivos de `check.ps1`: curva R5.2 (con revólver), relación de armas 2 como mucho, desbloqueo de la Trilladora 10-25 % y tope PvP 10 % como mucho. También R7.1 (Trilladora) y R3.9 (ninguna bala más de 2 veces el Plomo por aparición).
- R9.2 Palancas, por este orden: número de balas de la Trilladora (R8), salud de cada personaje, `max_hp_mod` y `damage_mod` de las armas, salud de los rivales por tramo y `heal_between_duels`. No se tocan las reglas de R1 a R7 para cuadrar números.
- R9.3 Se itera con `--sim 300` y la medida final es `--sim 2000`. Lo que quede fuera de rango se documenta para el usuario con su número, sin forzarlo.
- R9.4 **Propuesta.** Cada personaje sigue teniendo su mejor arma distinta o casi: si una combinación queda la mejor con todas las armas, se anota.

### R10 Línea "Ahora" con la mejora en su bala

- R10.1 **Aprobado.** En "Ahora" (y en "Luego" e "Intención", que usan el mismo texto) cada marca de mejora va junto a la bala que la lleva, no al final de la frase. Ejemplo con la Trilladora: "Un disparo de 3: Plomo (+1) + Plomo (+1) + Fogueo: 2 + 2 de daño y 6 de escudo".
- R10.2 Archivos: `src/ui/duel_view.lua` y `src/ui/text.lua`. Prueba de texto con una ráfaga de Plomo mejorado y Fogueo, y captura del duelo con `--upgrade plomo` leída.

### R11 Lo que no se rompe

- R11.1 Cada regla nueva o cambiada lleva prueba y sube `rules_version`, con la huella regenerada a propósito (`--golden write`) y dicho en `BITACORA.md`.
- R11.2 Determinismo, repetición, fotos y verificación del servidor siguen funcionando: las fotos de la versión vieja se rechazan como hoy en el servidor y se leen en local (D-113).
- R11.3 Las reglas leen campos de `src/data/`, nunca ids de balas, armas ni personajes (D-058, D-160).
