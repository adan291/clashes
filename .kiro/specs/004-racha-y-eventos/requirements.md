# Requisitos: 004 Racha y eventos

Estado: aprobada por el usuario (2026-12-08), con D-032 a D-035. Fuentes: `Revolver/docs/DISENO.md` (visión de la racha), `Revolver/docs/ROADMAP.md` (hito 3) y `Revolver/docs/propuestas/004-eventos-y-bang.md`. Va después de la Spec 003.

## Objetivo

Que una partida sea una racha de duelos hasta perder, distinta cada vez gracias a rivales que escalan, eventos del camino y condiciones del duelo, y que apetezca superar la mejor racha.

## Fuera de alcance

Fantasmas y Most Wanted (hito 4), tabla en línea (hito 6), equipo y amuletos, personajes nuevos, condiciones y balas no listadas aquí, música nueva, versión dura de la Emboscada.

## Requisitos

### R1. Racha
1. La partida no tiene número fijo de duelos: cada victoria suma 1 a la racha y continúa; la primera derrota termina la partida.
2. Tras cada victoria: curación (D-014), posible evento del camino (R4), recompensa y carga del duelo siguiente.
3. La racha actual se ve en la carga, en el duelo y en la recompensa.
4. Con la misma semilla y las mismas decisiones, la partida es idéntica (rivales, eventos, condiciones, recompensas).

### R2. Rivales que escalan
1. Rivales en tramos definidos en `src/data/rivals.lua`: tramo 1 (duelos 1 a 3), tramo 2 (4 a 7), tramo 3 (8 en adelante). Cada tramo tiene al menos 2 rivales; se elige uno al azar sin repetir el del duelo anterior.
2. Cada 5 duelos (5, 10, 15...) hay un jefe con condición fija (R3) y recompensa de 1 de 4 balas en lugar de 1 de 3.
3. A partir del tramo 3, cada duelo suma salud al rival (provisional +1 cada 2 duelos), en `src/data/rivals.lua`.
4. Rivales nuevos: 3 normales y 2 jefes, con nombre original, salud y tambor fijo. Pueden usar las balas nuevas (R5).
5. La pantalla anuncia "Jefe" antes de la carga.

### R3. Condiciones del duelo
1. Desde el duelo 2, una probabilidad (provisional 1 de 3, en datos) de que el duelo tenga una condición; los jefes siempre tienen la suya.
2. Condiciones de esta Spec, para ambos combatientes:
   - **Emboscada:** al empezar el duelo, una recámara cargada al azar de cada uno queda gastada sin efecto (vuelve al recargar).
   - **Mediodía:** sin giros voluntarios.
   - **Tormenta de arena:** no se muestra la intención del rival.
3. La condición se anuncia en la carga (para poder cargar distinto) y se ve durante el duelo con icono y una frase.
4. Las condiciones se aplican en las reglas, no en la pantalla, salvo la Tormenta, que solo oculta información en la pantalla y en los datos que se dan al bot del jugador.

### R4. Eventos del camino
1. Tras ganar un duelo que no es jefe, probabilidad de evento (provisional 40 %, en datos), uno al azar sin repetir el anterior, antes de la recompensa.
2. Eventos:
   - **Vendedor ambulante:** ofrece 4 balas al azar; puedes cambiar hasta 2 balas de tu cartuchera por 2 de las suyas, para el resto de la partida, o no cambiar nada.
   - **Diligencia:** coger 1 de sus 3 balas, o asaltarla (pierdes 3 de salud, sin bajar de 1) y quedarte las 3. Con la cartuchera llena se aplica la regla de descarte (D-025).
   - **Saloon:** curar 3, o pagar 2 de salud para que una bala elegida haga +1 en el duelo siguiente.
   - **Enterrador:** quitar una bala de tu cartuchera para siempre, o no. La cartuchera nunca baja de 6.
3. Cada evento es una pantalla con una frase, sus opciones y "Seguir".

### R5. Balas nuevas
1. **Esquiva:** no dispara; anula el siguiente impacto que recibas en este duelo (uno). No se acumula.
2. **Whisky:** no dispara; cura 2 sin pasar del máximo.
3. **Lazo:** 1 de daño; la siguiente bala del rival se gasta sin efecto (clic).
4. Las tres entran en el grupo de recompensa, en el vendedor y en la diligencia. Cada una tiene sprite, icono, texto y prueba propia.

### R6. Mejor racha
1. La mejor racha por personaje se guarda en el equipo con `love.filesystem` y se muestra en la selección y al terminar.
2. Un archivo dañado o de otra versión se ignora sin error.

### R7. Simulación
1. `--sim N` juega rachas completas e informa por personaje: racha media, mediana, máxima, % que pasa del primer jefe y en qué duelo se pierde más.
2. Objetivo de equilibrio provisional con el bot: mediana de racha entre 4 y 8 para cada personaje y menos del 5 % de rachas por encima de 20. Ajustes en datos con decisión registrada.

### R8. Pantalla final
1. Muestra la racha conseguida, si es nueva mejor racha, el rival que te ganó y la mejor bala de la partida (la que más daño hizo).

## Criterio de éxito

El usuario juega tres rachas y dice si quiere superar su mejor racha, si los eventos y condiciones le han hecho cambiar su carga y si alguno le ha parecido injusto.
