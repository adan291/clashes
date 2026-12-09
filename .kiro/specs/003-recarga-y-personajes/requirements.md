# Requisitos: 003 Recarga y personajes

Estado: aprobada por el usuario (2026-12-08), con los cambios de la revisión (D-029 a D-031). Fuente: `Revolver/docs/propuestas/003-recarga-y-personajes.md`; la tarea 1 la pasa a `Revolver/docs/DISENO.md` antes de implementar.

## Objetivo

Que las balas se gasten como espera el jugador, que recargar sea una decisión con coste y abra combos, y que haya cuatro personajes que se noten distintos desde el primer duelo.

## Fuera de alcance

Armas nuevas (solo se dejan sus parámetros en datos), balas nuevas, rivales nuevos, racha, fantasmas, red, monigotes animados, sombreros y aspectos (meta-progresión), música.

## Requisitos

### R1. Gasto de balas
1. Al disparar, la recámara queda gastada al terminar el disparo completo (los dos impactos de Doble y las dos resoluciones de El Chico salen de la misma bala).
2. Una recámara gastada se comporta como una vacía: clic, el puntero avanza y termina el turno.
3. Plata cuenta las recámaras vacías y las gastadas en el momento del disparo, sin contar la que dispara, con un tope de bonificación en `src/data/bullets.lua` (provisional +3, D-030).
4. Las reglas emiten un evento por recámara que queda gastada, o el evento `fire` lo indica, para que la pantalla no recalcule nada.

### R2. Recarga del jugador
1. En su turno, el jugador puede elegir Recargar en lugar de disparar, con cualquier estado del tambor y también después de girar en ese turno. Recargar termina su turno sin disparo.
2. Si al empezar su turno, tras quemaduras, mechas y perder el escudo, no le queda ninguna bala sin gastar, la única acción permitida es Recargar. Disparar y girar se rechazan sin cambiar el estado.
3. Al recargar, todas las balas de la cartuchera están disponibles (gastadas, cargadas y de reserva). La carga propuesta empieza con la última carga cerrada.
4. La carga de recarga se valida como la inicial (R2.4 de la Spec 002) y además exige al menos una bala. Una carga no válida devuelve error sin cambiar el estado ni el generador.
5. Ninguna bala se pierde: al acabar el duelo todas vuelven a la cartuchera y la carga del duelo siguiente empieza con la última carga cerrada.
6. El bonus de Rebote, las quemaduras y las mechas se conservan a través de la recarga.
7. Las reglas emiten un evento `reload` (quién, carga nueva) seguido del evento `spin` del giro.

### R3. Giro tras recargar
1. Al cerrar la recarga, el tambor gira como al empezar el duelo, sin gastar giros voluntarios.
2. Los giros voluntarios siguen siendo 2 por duelo y no se recuperan al recargar.
3. Un giro voluntario puede caer en una recámara gastada; el disparo siguiente es clic.
4. La animación del giro tras recargar es la de la Spec 002 (R6) y no cambia el resultado.

### R4. Recarga del rival
1. El rival no recarga por voluntad. Si al empezar su turno no le quedan balas sin gastar, ese turno recarga: no dispara, vuelve a cargar sus mismas balas en el mismo orden y gira.
2. Su intención muestra "Recarga" cuando le toca recargar, y "Después: Recarga" cuando su bala actual es la última que le queda. Tras "Recarga", la siguiente se muestra como desconocida.
3. Con la misma semilla y las mismas decisiones, el duelo es idéntico (incluidas cargas y recargas del jugador).

### R5. Carga inicial llena
1. Cada personaje empieza con 6 balas cargadas y 1 de reserva, según la tabla de la propuesta (sección 2), en `src/data/characters.lua`.
2. Ninguna carga inicial tiene recámaras vacías.

### R6. Personajes existentes
1. El Chico: la recámara 1 resuelve dos veces y después queda gastada; si está gastada, un solo clic.
2. El Tahúr: al girar ve dos resultados distintos al azar y elige uno en todos los giros: al empezar el duelo, tras recargar y en los voluntarios. Solo los voluntarios gastan giro. (Sustituye la parte de D-011 sobre el giro inicial, si se aprueba.)

### R7. Personajes nuevos
1. La Viuda: cuando su recarga es obligatoria, tras recargar y girar sigue su turno y puede disparar o girar. No tiene recarga voluntaria: el botón no aparece y las reglas la rechazan sin cambiar el estado.
2. El Predicador: si dispara la misma bala que en su disparo anterior, esa bala suma `+N` a su número (daño; escudo en Fogueo; en Doble, al primer impacto), con N en `src/data/characters.lua` (provisional 1), sin acumular. La cadena se rompe con un clic, una bala distinta o una recarga; girar no la rompe.
3. Los dos tienen salud, cartuchera y carga inicial de la propuesta en `src/data/characters.lua`.
4. Cada rasgo emite un evento propio cuando actúa, que el registro muestra.
5. La selección muestra los 4 personajes con su regla propia y cabe en el lienzo 640x360.

### R8. El arma como datos
1. Los parámetros del revólver salen de un archivo de datos: capacidad, gira al empezar, gira tras recargar, giros voluntarios por duelo y turnos que cuesta recargar.
2. Las reglas no asumen 6 recámaras ni 2 giros en su código. Una prueba con un arma de prueba de otra capacidad (por ejemplo 4) pasa.
3. No se añade ninguna arma jugable.

### R9. Bot y equilibrio
1. El bot recarga cuando es obligatorio y por voluntad con una regla sencilla (por ejemplo, si su bala actual no haría daño por el escudo del rival). Al recargar, carga con la regla de la Spec 002 (R3.1).
2. El bot sabe jugar los 4 personajes, incluidas la elección de giro de El Tahúr y la ausencia de recarga voluntaria de La Viuda.
3. `--sim 2000` informa por personaje: tasa de victoria, duración media del duelo en turnos y recargas por duelo. La tasa de cada personaje queda entre el 30 % y el 60 %; si no, se ajustan números en `src/data/` y se registra en `DECISIONES.md`.
4. La simulación informa el mayor daño en un solo disparo, para detectar combos rotos (por ejemplo, Plata en la recámara 1 de El Chico).

### R10. Pantalla
1. Recámara gastada distinta de la vacía (casquillo oscuro frente a hueco limpio), en tu tambor y en lo visible del rival.
2. Contador "Balas: N de M" bajo cada tambor, con M la capacidad del arma (R8).
3. Botón "Recargar" (tecla R) con el texto "pierdes el turno"; oculto o apagado cuando no está permitido. Girar pasa a la tecla G (D-031). Los textos de ayuda y botones se actualizan.
4. Recarga obligatoria con cartel "SIN BALAS: RECARGA" antes de abrir la carga.
5. La recarga usa la pantalla de carga de la Spec 002 y muestra además la salud, el escudo, las mechas y la intención del rival. Espacio cierra y gira sin cambiar nada.
6. Cada bala entra con el sonido de carga y el tambor gira con la ruleta al cerrar.
7. Se quitan el aviso "Vuelta completa: el tambor sigue cargado" y la línea "Las balas no se gastan" (D-028).
8. Captura revisada de: tambor con recámaras gastadas, recarga obligatoria, recarga a mitad de duelo, intención "Recarga" del rival y selección con 4 personajes.

## Criterio de éxito

El usuario juega dos partidas, al menos una con un personaje nuevo, y dice si recargar le parece una decisión, si ha hecho algún combo a propósito, si nota la diferencia entre personajes y si apetece otra partida.
