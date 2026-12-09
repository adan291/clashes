# Propuesta 003: recarga y personajes

Estado: **propuesta, pendiente de aprobación del usuario**. Nada de esto está en `DISENO.md` todavía. Números provisionales (se ajustan con `--sim` y viven en `src/data/`).

Etiquetas: **Aprobado** = lo decidió el usuario; **Propuesta** = lo propone diseño y lo aprueba el usuario; **Hipótesis** = número o efecto a confirmar con la simulación o jugando.

## Por qué

En la prueba de la Spec 002 el usuario esperó dos veces que las balas se gastaran, le extrañó empezar con una recámara vacía y dos balas fuera, pidió combos y más personajes que se noten. Esta propuesta cambia el núcleo del duelo: el tambor pasa de bucle infinito a cargador que se vacía y se recarga.

Pilares que refuerza:
- **Legible en 10 segundos:** las balas se gastan como el jugador espera; recámaras gastadas y recarga se ven.
- **Suerte que se controla:** cuándo recargar y qué meter es una decisión nueva; el giro tras recargar mantiene la ruleta.
- **Combinaciones:** recargar permite reordenar y cambiar balas según el rival; Plata crece al vaciarse el tambor.
- **Partidas cortas y distintas:** cuatro personajes con reglas del tambor distintas.

## 1. Regla de recarga

### 1.1 Gasto (Aprobado)

- Al disparar, la bala de la recámara se gasta: la recámara queda **gastada** y, si el puntero vuelve a ella, hace clic (como una vacía).
- Recámara **vacía** (la dejaste sin bala al cargar) y recámara **gastada** funcionan igual en las reglas: clic, y cuentan para Plata. En pantalla se distinguen (ver 6).
- La recámara queda gastada al terminar el disparo completo: el segundo efecto de El Chico y los dos impactos de Doble salen de la misma bala.

### 1.2 Cuándo se recarga (Aprobado, con detalle Propuesta)

- **Voluntaria:** en tu turno, en lugar de disparar, eliges **Recargar**. Se puede con cualquier estado del tambor (incluso lleno, para reordenar) y también después de girar en ese mismo turno. Recargar termina tu turno: no disparas y el rival dispara su turno normal.
- **Obligatoria:** si al empezar tu turno (después de quemaduras y mechas y de perder el escudo, D-010) no te queda ninguna bala sin gastar, ese turno solo puedes recargar. No puedes girar ni disparar clics.
- Las recámaras vacías no retrasan la recarga obligatoria: cuenta "quedan balas", no "queda puntero por recorrer".

### 1.3 Qué se recarga (Propuesta)

- Recargar abre la **misma pantalla de carga** que antes del duelo, con el tambor y la cartuchera.
- **Todas las balas vuelven a la cartuchera** al recargar: las gastadas, las que seguían en el tambor y las de reserva. Nada se pierde ni en el duelo ni en la partida.
- El tambor aparece relleno con la última carga cerrada (las gastadas vuelven a su sitio). Si no quieres cambiar nada, "Cerrar y girar" (Espacio) y listo: una tecla.
- Puedes **reordenar, cambiar balas de la reserva y dejar recámaras vacías**, igual que en la carga inicial. Debe quedar al menos una bala cargada.
- Al acabar el duelo, todas las balas vuelven a la cartuchera. La carga del duelo siguiente empieza con la última carga cerrada (la de la última recarga, si la hubo).

Por qué todo vuelve y se puede reordenar:
- Perder balas para el resto del duelo castiga construir: el jugador dejaría de cargar sus mejores balas por miedo a perderlas. Que vuelvan es el ciclo de "descarte que se baraja" de un mazo, que ya se entiende.
- Reordenar al recargar es lo que abre los combos: tras ver al rival (escudo, mechas, vida) eliges qué entra y en qué orden.
- Rellenar "solo las gastadas, con lo mismo" es más rápido pero quita la decisión; el relleno por defecto ya da esa rapidez a quien no quiera pensar.

### 1.4 Giro tras recargar (Propuesta)

- Al cerrar el tambor tras recargar, **gira** como al empezar el duelo (ruleta con clics y golpe, D-026). No gasta giros voluntarios.
- Así se conserva la decisión central ("un orden que funcione con cualquier giro") y la ruleta que gustó. Sin giro, la recarga daría control total del orden y El Tahúr perdería sentido.
- Giros voluntarios: siguen siendo 2 por duelo, no se recuperan al recargar.
- Giro voluntario con recámaras gastadas: puede caer en una gastada y tu disparo será clic. Girar pasa a ser un riesgo real (Pilar: suerte que se controla).

### 1.5 Casos límite

| Caso | Resolución propuesta |
| --- | --- |
| Rebote pendiente y recargas | El bonus se conserva hasta tu siguiente disparo con daño (D-009), cruzando la recarga |
| Quemadura o mecha en el turno de recarga | Se aplican al empezar el turno, como siempre. Se puede morir antes de recargar |
| Escudo en el turno de recarga | Lo pierdes al empezar el turno (D-010) y no disparas Fogueo: el rival te pega sin escudo. Es el coste real de recargar |
| Mecha de Dinamita encendida y recargas | La mecha sigue (vive en el tirador, D-009). La bala Dinamita ya está gastada y vuelve a la cartuchera |
| Plata | "1 por cada recámara vacía" ya incluye las gastadas: Plata crece cuanto más tarde dispare en la vuelta. No es una regla nueva, es consecuencia de 1.1 |
| Disparas una gastada tras girar | Clic, el puntero avanza, termina tu turno |
| Tambor lleno y recargas | Permitido (sirve para reordenar). Cuesta el turno |
| Carga con 0 balas | No válida, ni al empezar ni al recargar (evita recargas en bucle) |
| Recompensa con la cartuchera llena | Sin cambios (D-025) |
| Ambos sin balas | Cada uno recarga en su turno; no hay bloqueo porque toda carga lleva al menos una bala |

### 1.6 Recarga del rival (Propuesta)

- El rival no recarga por voluntad. Cuando no le quedan balas, su siguiente turno es recarga: no dispara, vuelve a meter **las mismas balas en el mismo orden** (su tambor es fijo) y gira.
- Intención visible: cuando su bala actual es la última que le queda, "Después" dice **Recarga**. Cuando le toca recargar, "Intención" dice **Recarga** y "Después" dice **?** (su giro aún no ha pasado).
- Contador visible "Balas: N de M" bajo cada tambor.
- Efecto en el juego: ves venir el turno en que el rival no te dispara. Es una ventana para cargar sin miedo, encender Dinamita o confiar en que no se cubrirá.
- Hito 4 (fantasmas): el fantasma recarga igual, con la carga que guardó el jugador. Sin reordenar.

### 1.7 Personajes existentes

- **El Chico** (sigue teniendo sentido, sin cambios de regla): la recámara 1 resuelve dos veces y después queda gastada. Recargar le deja volver a poner su mejor bala en la 1, que es justo su decisión. Si la 1 está gastada, un solo clic. Riesgo: Plata en la 1 (ver ejemplo 2).
- **El Tahúr** (Propuesta de ajuste): su rasgo pasa a valer en **todos los giros**: al empezar el duelo, al recargar y en los voluntarios (hoy el giro inicial no lo usa, D-011). Con recámaras gastadas, elegir entre dos giros evita clics y hace que cuente desde el turno 1. La simulación le daba menos victorias que a El Chico (41,5 % frente a 58 %), así que el ajuste también lo equilibra (Hipótesis).

## 2. Carga inicial llena (Aprobado; números Hipótesis)

Todas las cargas iniciales llevan 6 balas. La cartuchera sigue en 7: queda **una bala de reserva** que tiene uso desde la primera recarga (cambiarla por otra según el rival). En pantalla se llama "Reserva", no "fuera".

| Personaje | Salud | Cartuchera (7) | Carga inicial (recámaras 1 a 6) | Reserva |
| --- | --- | --- | --- | --- |
| El Chico | 10 | Plomo x4, Rebote, Fogueo x2 | Plomo, Fogueo, Plomo, Rebote, Plomo, Plomo | Fogueo |
| El Tahúr | 10 | Plomo x3, Fogueo x2, Doble, Rebote | Plomo, Fogueo, Doble, Plomo, Rebote, Plomo | Fogueo |
| La Viuda | 9 | Plomo x3, Fogueo x2, Fuego, Punta hueca | Plomo, Fuego, Plomo, Punta hueca, Fogueo, Plomo | Fogueo |
| El Predicador | 9 | Plomo x4, Fogueo x2, Doble | Plomo, Plomo, Plomo, Fogueo, Fogueo, Doble | Plomo |

El Chico: la carga pone Rebote justo antes de dos Plomos. Rivales sin cambios de tambor (siguen con vacías: son clics a mitad de vuelta y les obligan a recargar antes). Hipótesis: con un turno perdido cada 6 disparos, ambos lados hacen menos daño por turno; la simulación dirá si hay que tocar la vida de los rivales.

## 3. Personajes nuevos (Propuesta; números Hipótesis)

### La Viuda: recarga sin perder el turno

- **Regla:** cuando su tambor se queda sin balas, recarga y **en el mismo turno** dispara (o gira). A cambio, **no puede recargar por voluntad**.
- Cambia la regla de recarga: para ella la recarga obligatoria no cuesta tempo, pero no puede reordenar a mitad de vuelta. Vacía el tambor entero siempre, así que el orden de toda la vuelta importa.
- Se nota en el primer duelo: el Forastero (12 de salud) suele necesitar más de 6 disparos, así que la primera recarga llega en ese duelo; el registro dice "La Viuda recarga y dispara".
- Coste: 9 de salud y sin escape cuando sus balas restantes son malas.
- Cartuchera con Fuego y Punta hueca: incentiva poner Punta hueca lejos de los Fogueos del rival.

### El Predicador: cadena de balas iguales

- **Regla:** si dispara la misma bala que en su disparo anterior, esa bala suma **+1 a su número** (daño, o escudo si es Fogueo; en Doble, al primer impacto). No se acumula. Rompen la cadena: un clic, una bala distinta y recargar. Girar no la rompe (cuenta el disparo anterior, no la recámara vecina).
- Cambia cómo el orden da valor: las vecinas iguales valen más (Pilar: combinaciones). Choca con la variedad de recompensas: cada bala nueva rompe cadenas, así que elegir recompensa es una decisión real.
- Se nota en el segundo disparo del primer duelo (Plomo tras Plomo: 3 de daño).
- Coste: 9 de salud; una vacía o gastada a mitad de vuelta rompe la cadena.
- Hipótesis: con Plomo x3 seguidos, una vuelta da 2+3+3; si sale dominante, el bonus solo vale en la segunda bala de cada cadena.

Nombres originales, arquetipos del Oeste como los dos existentes. No proceden de Bang!, Balatro ni Slotbound.

## 4. Ejemplos

Notación: Tn = tu turno n, Rn = turno del rival n. Reglas de D-009 y D-010.

### Ejemplo 1: recargar antes de tiempo (El Tahúr contra El Forastero)

Situación: tienes 6 de salud. Ganaste Punta hueca en el duelo anterior (cartuchera de 8). Tu tambor tiene gastadas las recámaras 1 a 4; quedan 5 Plomo y 6 Rebote; el puntero está en la 5. El Forastero tiene 5 de salud y **3 de escudo** (acaba de disparar Fogueo); intención "vacía", después "Plomo", y después "Recarga".

**Opción A: seguir disparando**
| Turno | Qué pasa | Tú | Rival |
| --- | --- | --- | --- |
| T1 | Plomo 2 contra escudo 3: 0 de daño | 6 | 5 |
| R1 | Pierde el escudo. Clic | 6 | 5 |
| T2 | Rebote 1, guardas +2 | 6 | 4 |
| R2 | Plomo | 4 | 4 |
| T3 | Sin balas: recarga obligatoria | 4 | 4 |

**Opción B: recargar ya** (tu Plomo no haría daño este turno)
| Turno | Qué pasa | Tú | Rival |
| --- | --- | --- | --- |
| T1 | Recargas. Pones Rebote en la 3 y Punta hueca en la 4. Gira: tu rasgo ofrece 3 o 6, eliges 3 | 6 | 5 |
| R1 | Pierde el escudo. Clic | 6 | 5 |
| T2 | Rebote 1, guardas +2 | 6 | 4 |
| R2 | Plomo | 4 | 4 |
| T3 | Punta hueca sin escudo: 4 + 2 = 6 | 4 | 0, ganas |

La decisión: un disparo que no vale nada (contra escudo) es el mejor momento para recargar. El combo Rebote y Punta hueca lo abre poder reordenar. Sin el rasgo de El Tahúr, la probabilidad de empezar en la 3 es 1 de 6; aun así, con Rebote justo antes de Punta hueca el combo sale en cualquier giro, solo tarda más.

### Ejemplo 2: Plata y el orden frente al giro (El Chico)

El Chico recarga con Rebote en la 6 y Plata en la 1 (dispara dos veces).
- Si el giro cae en la 2: disparan 2, 3, 4, 5, después 6 (Rebote, 1 y +2) y por último 1 con 5 recámaras gastadas: primera resolución 1 + 5 + 2 = 8, segunda 1 + 5 = 6. Total 14.
- Si el giro cae en la 1: Plata sale primera sin gastadas: 1 y 1.

El mismo orden da 2 o 14 según el giro. Es la decisión central en estado puro, pero 14 en un disparo supera la vida de ambos rivales: **riesgo de combo roto** (ver 6).

### Ejemplo 3: la ventana de recarga del rival (El Predicador contra El Cuatrero)

El Cuatrero muestra intención "Recarga". Tus próximas son Plomo, Plomo. T1: Plomo 2. R1: el rival recarga, no dispara. T2: Plomo tras Plomo, 3. Sabías que R1 era gratis, así que no necesitabas Fogueo ese turno: podías haberlo dejado en la reserva al recargar.

## 5. Armas (concepto para el futuro, no se implementa)

El revólver es un arma con estos parámetros. Las reglas de la Spec 003 deben leerlos de datos para que añadir armas no obligue a reescribir el duelo.

| Parámetro | Revólver (actual) |
| --- | --- |
| Capacidad (recámaras) | 6 |
| Disposición | Circular (de la última vuelve a la primera) |
| Gira al empezar el duelo | Sí |
| Gira tras recargar | Sí |
| Giros voluntarios por duelo | 2 |
| Recámaras que resuelve cada disparo | 1 |
| Turnos que cuesta recargar | 1 |
| Qué se recarga | Todo el tambor, con reordenación |

Ideas futuras (nombres originales, ninguna se aprueba aquí):
- **La Trilladora** (ametralladora de cañones giratorios, de manivela): 12 recámaras, cada disparo resuelve 3 seguidas, no gira nunca (empieza en la 1), recargar cuesta 2 turnos, 0 giros. Ráfagas largas y orden exacto, con una recarga muy cara.
- **La Recortada** (escopeta de dos caños): 2 recámaras, cada disparo puede resolver una o las dos a la vez, no gira, recargar cuesta 1 turno. Alterna golpe fuerte y turno perdido.
- **La Palanca** (carabina): 8 recámaras en fila (no vuelve a la primera), no gira, recargar cuesta 1 turno pero solo rellena 4. Mucho control, poca reacción.

## 6. Riesgos

### Legibilidad (qué tiene que verse)
- Recámara gastada distinta de la vacía: gastada con casquillo oscuro, vacía con el hueco limpio. Las dos con el mismo clic.
- Contador "Balas: N de 6" bajo cada tambor, y cartel grande "SIN BALAS: RECARGA" en la recarga obligatoria.
- Botón "Recargar" (tecla R) con el coste escrito: "pierdes el turno".
- La pantalla de recarga a mitad de duelo muestra la vida, el escudo, las mechas y la intención del rival: sin eso no se puede decidir.
- Intención del rival "Recarga" con su propio icono.
- Animación al recargar: las balas entran una a una (sonido de carga, D-027) y el tambor gira.
- Lo que deja de valer: el aviso "Vuelta completa: el tambor sigue cargado" y la línea "Las balas no se gastan" de la carga (D-028) pasan a ser falsos y hay que quitarlos.
- Personajes nuevos: el registro dice el rasgo cuando actúa ("Cadena: +1", "La Viuda recarga y dispara").

### Equilibrio
- Plata con El Chico (ejemplo 2) y Plata con muchas vacías pueden ser dominantes. Opciones si la simulación lo confirma: Plata solo cuenta vacías de la carga, no gastadas; o tope de +3.
- El Predicador con Plomo x4 puede superar a los demás. Primero simular.
- Recargar en cada disparo malo puede alargar los duelos. Medir la duración media con `--sim`.
- El bot necesita una regla de recarga (recargar si la siguiente bala no hace daño por el escudo del rival, o si solo queda Fogueo con salud alta). Si el bot recarga mal, la simulación subestimará a los personajes.

## 7. Futuro (anotado, fuera de esta Spec)

- Monigotes animados junto a cada revólver (disparo, recibir daño, recargar).
- Sombreros y aspectos desbloqueables: es meta-progresión, fuera de alcance según `product.md` hasta que se apruebe.
- Armas nuevas (sección 5).

## 8. Qué cambia en los documentos si se aprueba

- `DISENO.md`: "El tambor" (gasto y recarga), "El duelo" (acción Recargar, recarga del rival), "Personajes" (4, cargas llenas), "Cartuchera y carga" (reserva, recarga a mitad de duelo).
- `DECISIONES.md`: D-028 sustituida; D-011 cambia para El Tahúr; D-019 añade "al menos una bala".

## 9. Preguntas abiertas para el usuario

1. Al recargar, ¿vuelven todas las balas y puedes reordenar y cambiar con la reserva (propuesta), o solo se rellenan las gastadas con las mismas balas?
2. ¿El tambor gira tras recargar (propuesta, mantiene la ruleta) o empieza en la recámara 1?
3. ¿El rasgo de El Tahúr vale en todos los giros, incluidos el inicial y el de recarga?
4. ¿Te encajan La Viuda (recarga y dispara, sin recarga voluntaria) y El Predicador (cadena de balas iguales), o prefieres otra idea para alguno?
5. ¿Te parece bien empezar con 6 cargadas y 1 de reserva, o prefieres que la cartuchera inicial sea solo de 6?
