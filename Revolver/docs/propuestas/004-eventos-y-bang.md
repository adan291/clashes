# Propuesta 004: eventos y más Bang!

Estado: **aprobada por el usuario (2026-12-08) con los cambios de la revisión (D-032 a D-034)**. Va después de la Spec 003. Lo del hito 3 está en la Spec `004-racha-y-eventos`. Números provisionales (Hipótesis) hasta simular.

Etiquetas: **Aprobado** = lo pidió el usuario; **Propuesta** = diseño; **Hipótesis** = número a confirmar.

## Principios

1. **Bang! inspira, no se copia.** Se adaptan sensaciones (la dinamita que pasa de mano, la cárcel, el almacén), con nombres, números y reglas propias.
2. **Un evento se anuncia antes de la carga.** Así es una decisión (cargo distinto porque viene una tormenta), no un castigo por sorpresa. Pilar: suerte que se controla.
3. **Todo sale del generador de la partida.** Mismo resultado con la misma semilla; los fantasmas (hito 4) y la verificación en línea (hito 6) siguen funcionando.
4. **Cada evento afecta a los dos por igual o es una elección del jugador.** Nada que le quite al jugador sin poder responder.

## 1. Eventos del camino (entre duelos)

Tras ganar un duelo, antes de la recompensa, hay una probabilidad de encuentro (Hipótesis: 40 %). Uno al azar, sin repetir seguidos.

| Evento | Qué pasa | Decisión | Origen |
| --- | --- | --- | --- |
| **El vendedor ambulante** | Ofrece 4 balas al azar. Puedes cambiar hasta 2 balas de tu cartuchera por 2 de las suyas, para el resto de la partida | Qué cambias y si te arriesgas a tipos nuevos | Aprobado (idea del usuario). Bang!: Almacén |
| **La diligencia** | Trae 3 balas. Elige: coger 1 gratis, o asaltarla: pierdes 3 de salud y te quedas las 3 | Seguridad o botín | Propuesta. Bang!: Diligencia y Wells Fargo. Revisión: sin duelo extra (pedía un rival nuevo y una pantalla más) |
| **El saloon** | Cura 3 de salud, o pagas 2 de salud por un trago que mejora una bala para el siguiente duelo (+1) | Salud o fuerza | Propuesta. Bang!: Cerveza y Saloon |
| **El herrero** | Mejora una bala para toda la partida (Plomo pasa a hacer 3) | Cuál mejoras | Propuesta |
| **El enterrador** | Quita una bala de tu cartuchera para siempre | Adelgazar la cartuchera para que salgan más tus mejores balas | Propuesta (en un juego tipo mazo, quitar es a veces lo mejor) |

## 2. Condiciones del duelo (durante el duelo)

Algunos duelos traen una condición (Hipótesis: 1 de cada 3 desde el duelo 2). Se anuncia en la carga y se ve durante todo el duelo.

| Condición | Efecto para ambos | Origen |
| --- | --- | --- |
| **Emboscada en el desfiladero** | Al empezar, cada uno pierde una bala al azar de su tambor: queda gastada sin efecto durante el duelo (vuelve al recargar). Versión dura para jefes, más adelante: se pierde de la cartuchera para la partida | Aprobado (idea del usuario). Bang!: Indios. Ver nota de nombre |
| **Mediodía** | No hay giros voluntarios | Propuesta |
| **Tormenta de arena** | No se ve la intención del rival (ni él la tuya, para los fantasmas) | Propuesta |
| **Noche cerrada** | De tu tambor solo ves las 3 próximas | Propuesta |
| **Pólvora mojada** | La primera bala de cada uno hace clic | Propuesta |
| **Duelo al sol** | Cada impacto hace +1 | Propuesta: duelos cortos y violentos |
| **Dinamita errante** | Hay una mecha en medio: al empezar cada turno, el que tiene la mecha tira 1 de 6; si sale, recibe 4. Si no, pasa al otro | Propuesta. Bang!: Dinamita |

Nota de nombre: "Indios" como amenaza aleatoria es un estereotipo que hoy daña la imagen de un juego comercial y no aporta nada a la mecánica. Se propone "Emboscada" (bandidos en el desfiladero). La regla es la misma.

## 3. Balas nuevas inspiradas en cartas

| Bala | Efecto | Origen |
| --- | --- | --- |
| **Esquiva** | No dispara. Anula el siguiente impacto que recibas (uno, no el escudo entero) | ¡Fallaste! |
| **Whisky** | No dispara. Cura 2 | Cerveza |
| **Grilletes** | 0 de daño. El rival tira 1 de 3: si falla, pierde su siguiente turno | Cárcel |
| **Lazo** | 1 de daño. La siguiente bala del rival se gasta sin efecto | Pánico / Cat Balou |
| **Mecha corta** | Pone en el rival la mecha errante (sección 2), que puede volver a ti | Dinamita que pasa de mano |
| **Ráfaga** | Resuelve también la recámara siguiente, gastándola | Gatling |

## 4. Equipo (amuletos del hito 5)

Objetos de cinturón, uno a la vez al principio, como las cartas azules de Bang!.

| Equipo | Efecto | Origen |
| --- | --- | --- |
| **Barril** | Cada impacto tiene 1 de 4 de fallar | Barril |
| **Catalejo** | Ves una recámara más del rival | Mira telescópica |
| **Caballo veloz** | Una vez por duelo, esquivas el primer impacto | Mustang |
| **Cuchillo en la bota** | Si tu bala hace clic, haces 1 de daño | Propuesta |

## 5. Más personajes (después de los 4 de la Spec 003)

Adaptan ideas de los personajes de Bang! sin copiarlos.

| Personaje | Regla | Idea de origen |
| --- | --- | --- |
| **El Herrero** | Las balas de escudo dan +2 | Personaje que se protege |
| **La Contrabandista** | Al recibir daño, saca una bala al azar a su cartuchera para el duelo | Robar al ser herido |
| **El Ciego** | No ve su tambor; cada bala hace +1 | Riesgo puro |
| **La Forastera** | Empieza cada duelo con la Esquiva gratis | Defensa innata |
| **El Matón** | Sus impactos atraviesan 1 de escudo | Hace falta más para pararle |

## 6. Dónde encaja en el roadmap

| Hito | Qué entra |
| --- | --- |
| 3. La racha | Eventos del camino (vendedor, diligencia, saloon, enterrador) y 3 condiciones (Emboscada, Mediodía, Tormenta). Balas Esquiva, Whisky, Lazo. Es donde más hacen falta: dan variedad entre duelos |
| 5. Amuletos y personajes | Equipo, resto de condiciones, Grilletes, Mecha corta, Ráfaga, Desafío, personajes de la sección 5 |
| 6. En línea | Los eventos se guardan con la semilla para verificar duelos |

## 7. Riesgos

- **Demasiado a la vez.** Cada bala, evento y condición multiplica combinaciones. Se meten pocos, se simulan y se juegan antes de añadir más.
- **Azar que frustra.** Grilletes, Barril y la Dinamita errante dependen de tiradas. Se ve la probabilidad en pantalla y el bot mide cuánto deciden las partidas.
- **Legibilidad.** Cada condición necesita un icono y una línea fija en el duelo. Cada evento, una pantalla de una frase.

## 8. Preguntas para el usuario

1. ¿Te encaja meter los eventos en el hito 3 (la racha), después de la recarga?
2. Emboscada: ¿la bala se pierde solo para el duelo (propuesta) o para la partida (tu idea, más dura)?
3. ¿Aceptas el cambio de nombre de "Indios" a "Emboscada"?
4. De las balas nuevas, ¿cuáles te apetecen más para probar primero?

## 9. Revisión (2026-12-08)

- Quitados: **El tahúr del río** (con cargas llenas de la Spec 003 casi nunca sale vacía: siempre ganaba), **Desafío** (dos disparos a la vez rompe la regla de turnos y la legibilidad) y **Placa de sheriff** (efecto sin definir). Se pueden recuperar con una regla concreta.
- **Diligencia** sin duelo extra: el asalto cuesta 3 de salud.
- **Emboscada** por duelo por defecto (D-033); la versión de perder la bala para la partida, reservada a jefes.
- Respuestas por delegación del usuario (D-032 a D-034): eventos en el hito 3; nombre "Emboscada"; primeras balas Esquiva, Whisky y Lazo (defensa, curación y control: lo que más falta con 8 balas casi todas de daño).