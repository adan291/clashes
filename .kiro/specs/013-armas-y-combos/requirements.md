# Requisitos: 013 Armas con identidad y combos por arma

Estado: borrador, pendiente de aprobación. Parte de la propuesta `Revolver/docs/propuestas/013-armas-y-combos.md` y de las decisiones del usuario del 2026-12-18 (D-141 a D-145). Cada punto lleva su etiqueta: **Aprobado** (lo decidió el usuario), **Propuesta** (detalle del agente; lo aprueba el usuario con la Spec), **Hipótesis** (se mide y se puede quitar) o **Medida** (solo se mide; no se decide en esta Spec).

## Situación que la motiva

Medidas de `--sim 2000` del 2026-12-18 (`rules_version` 10) y capturas `vg_trill.png` y `vg_carab2.png`:

- **Trilladora:** 9 recámaras y una cartuchera inicial de 5 balas, así que su tercera ráfaga son tres huecos. Recargar cuesta 3 turnos y el rival juega 3 seguidos, con sus mechas y quemaduras avanzando. Hace de 4,7 a 5,9 de daño por turno (el revólver, de 2,0 a 2,6) y sus duelos duran de 2,7 a 3,3 turnos. Se compensa con -9 de salud máxima (10 a 12 de salud).
- **Combos:** son los mismos en todas las armas. La Mecha corta sale de 35 a 91 veces por cada 100 duelos con cualquier arma, y el Nudo, de 0 a 0,1.
- **Carabina:** se juega como un revólver sin giros; no tiene ninguna acción propia.
- **La Viuda con la Carabina:** su umbral de 1 bala hace que la última bala de cada fila vuelva a la cartuchera sin dispararse. Por eso el Cierre no le funciona nunca.
- **Botón de recarga:** con la Trilladora dice "pierdes el turno" y la recarga cuesta 3 turnos.

## Objetivo

Que cada arma se juegue distinto sin multiplicar lo que hay que aprender, que la Trilladora pegue fuerte sin quitar al rival su turno de respuesta y que el texto de cada botón diga lo que cuesta de verdad.

## Reglas del usuario (Aprobado)

- Ningún combo suma daño plano ("+N de daño"): dan estados, impactos o disparos extra, anulan, mueven el puntero, cambian el tiempo o dan información (Spec 012).
- Legible en 10 segundos: los combos son los mismos en todas las armas; cada arma puede quitar o cambiar uno y tener como mucho uno propio (D-141).

## Fuera de alcance

- Personajes, rivales o balas nuevas, salvo el ajuste obligado del tambor de El Molinero (R1.8).
- Combos nuevos fuera del propio de la Carabina. Brasa y los demás combos de `valoracion-general.md` quedan para otra Spec.
- Cambiar la curva R5.2 del revólver.
- Online, salvo que las fotos y la verificación sigan funcionando con las reglas nuevas (R8).
- Decidir el Fuego que acumula y la curación tras el jefe: en esta Spec solo se miden (R6.3, R6.4).

## Definiciones

- **Ráfaga:** disparo de varias recámaras seguidas (`shots_per_fire` mayor que 1).
- **Turno caliente:** el turno propio que sigue a un disparo con un arma con calentón.
- **Última recámara cargada de la fila:** en un arma no circular, la recámara de mayor número que la carga cerrada dejó con bala, esté gastada o no.

## Requisitos

### R1. Trilladora: 6 recámaras y calentón (Aprobado, D-142)

1. `capacity` 6 y `shots_per_fire` 3 (2 ráfagas). Sigue circular y sin giros. La carga inicial de 5 balas llena las recámaras 1 a 5 y deja la 6 vacía.
2. `reload_turns` 1.
3. **Calentón** (`overheat` en `src/data/weapons.lua`; la regla lee el campo, no el id del arma). Después de un disparo con un arma con calentón, el turno propio siguiente de quien la lleva es caliente.
   - En un turno caliente no se puede disparar.
   - Se puede **recargar**: la recarga usa ese turno y no cuesta el siguiente.
   - O se puede **esperar**: una acción nueva que termina el turno sin hacer nada más.
   - Al terminar el turno caliente, el arma vuelve a estar fría.
4. El turno caliente es un turno normal para todo lo demás: avanzan quemaduras y mechas, se pierde el escudo y se cobra el suceso si toca. Los dos lados alternan siempre sus turnos.
5. **Recargas gratis en turno caliente** (La Viuda y el Cierre): recargan sin coste, pero el turno termina, porque no se puede disparar.
6. **1 mecha a la vez:** `max_fuses` por arma (1 en la Trilladora) manda sobre el de la bala (2). Con 1 mecha encendida, la siguiente Dinamita no prende y lo dice el registro, como hoy con 2.
7. **Salud máxima** (`max_hp_mod`): se decide en la tarea de medida (R7), empezando por -3. La relación de armas debe quedar en 2 como mucho.
8. **El Molinero** lleva la Trilladora: su tambor pasa de 9 a 6 balas y su salud se mide de nuevo (hoy 2, ajustada para la ráfaga de 9). Propuesta de tambor: Plomo, Rebote, Punta hueca | Fuego, Plomo, Doble (dos ráfagas distintas que se leen en la intención).
9. **Pistoleros del pueblo con Trilladora** (Hilario Hierro): su carga pasa a 6 recámaras con balas de su cartuchera.
10. **Eventos:** `hot` { who } al disparar, `wait` { who } al esperar y la `reload` de siempre en turno caliente, con `hot = true`.
11. **Pantalla:**
    - Marca "CALIENTE" junto al tambor durante el turno caliente.
    - Botones del turno caliente: "[Espacio] Esperar (se enfría)" y "[R] Recargar (usa este turno)".
    - Registro: "La Trilladora se calienta: el turno que viene no dispara." y "Esperas a que se enfríe."
    - Intención del rival con la Trilladora caliente: "Caliente: recarga" o "Caliente: espera".
12. **Bot del jugador e IA del rival:** en turno caliente recargan si les quedan menos balas vivas que `shots_per_fire` o si recargar mejora su siguiente ráfaga; si no, esperan. La intención usa la misma decisión.

### R2. Texto del botón de recarga (Aprobado, D-145)

1. El texto sale de los turnos reales y del estado: `reload_turns` del arma, el rasgo del personaje (recarga gratis de La Viuda), la recarga gratis del Cierre y el turno caliente.
2. Textos (en `src/ui/text.lua`):
   - "[R] Recargar (pierdes el turno)" con 1 turno.
   - "[R] Recargar (pierdes N turnos)" con N mayor que 1.
   - "[R] Recargar (sigue tu turno)" cuando es gratis.
   - "[R] Recargar (usa este turno)" en turno caliente.
3. Con los botones de disparo largos de la Recortada sigue saliendo "[R] Recargar".
4. La UI no calcula reglas: lee lo que exponga `Duel`, por ejemplo el coste de la recarga.

### R3. Combos por arma (Aprobado, D-141)

1. Los tres combos de D-127 valen en todas las armas salvo lo que diga cada arma.
2. Cada arma puede **quitar** o **cambiar** un combo y tener **como mucho un combo propio**. Se declara en `src/data/combos.lua`.
3. **Trilladora:** la Mecha corta (Fuego justo antes de Dinamita) no acelera la mecha. Al resolver la Dinamita, si el blanco está quemado, su quemadura pasa a durar 3 turnos (`burn_turns`; no se suman los turnos, se fijan). No suma daño.
4. **Recortada:** la Mecha corta solo vale si las dos balas salen en la misma descarga doble (F). Disparadas por separado, no hay combo.
5. **Carabina, combo propio "Cuenta atrás":** una Dinamita disparada desde la última recámara cargada de la fila marca su mecha. Cuando su tirador recarga, esa mecha estalla en ese momento, con su daño normal, en lugar de esperar sus turnos. Si estalla antes por sus turnos, no pasa nada más. Cuenta para el tope de mechas.
6. El Salto de plata en la Recortada ya no hace nada (Spec 012). Se declara como quitado en vez de dejarlo sin efecto.
7. **Para los dos lados**, como en D-124: los rivales y las fotos usan los combos de su arma.
8. **Intención y bot:** `Duel:visible` marca solo los combos que valen con el arma de ese lado. El bot de carga junta las parejas que valen con su arma; con la Carabina deja una Dinamita en la última recámara cargada si la tiene.
9. **Pantalla:**
   - El cordón de la carga y del duelo sale solo para los combos que valen con el arma.
   - La descripción del combo dice su variante ("Mecha corta: la quemadura dura 3 turnos.", "Mecha corta: solo en descarga doble.").
   - La Cuenta atrás se marca en la recámara (no hay pareja) y su línea dice "Cuenta atrás: estalla al recargar.".
10. **Medida:** activaciones por combo, arma y lado cada 100 duelos. Ninguna bala con combo pasa de 2 veces el Plomo por aparición (R3.9 de la Spec 012).

### R4. Carabina: Palanca (Hipótesis, D-144)

1. Con un arma con `lever` (la Carabina), una vez por turno el jugador puede saltar la recámara actual sin dispararla. La recámara queda gastada sin efecto hasta la siguiente recarga y el puntero avanza. El turno sigue: después dispara, vuelve a recargar o, si no queda bala por delante, la recarga es obligatoria.
2. Se puede saltar también un hueco (así se evita el clic).
3. **Tecla G** (comprobado en `src/ui/duel_view.lua` y `src/ui/load_view.lua`): en el duelo, G solo es "Girar" cuando `can_spin()`, y la Carabina tiene 0 giros. En la recarga, G solo es "Cerrar sin girar" con armas que giran al recargar. No choca con Espacio, D, F (Recortada), R, 1 y 2 (giro del Tahúr y sucesos), Intro, M, N ni Esc. Riesgo de legibilidad: la misma tecla hace cosas distintas según el arma; el botón siempre lleva su texto.
4. **Propuesta:** Mediodía no la prohíbe (no es un giro).
5. **Propuesta:** el rival y las fotos no la usan en esta Spec, igual que Cerrar sin girar. Se decide después de medir.
6. La recámara saltada cuenta como hueco para la Plata y el Salto de plata, y como gastada para el pago de sucesos.
7. **Eventos y registro:** evento `lever` { who, slot, bullet } y acción `{ t = "lever" }` en el registro de la partida, para la repetición y la verificación (Spec 011).
8. **Pantalla:** botón "[G] Palanca: saltar Plomo"; registro "Saltas el Plomo de la recámara 3 con la palanca.".
9. **Bot:** usa la palanca si la recámara actual es un hueco, o si la siguiente vale claramente más que la actual con el estado del duelo (por ejemplo, Punta hueca cuando el rival tiene escudo). Es heurística del bot, no regla.
10. **Medida:** palancas por duelo, Cierres con recarga gratis por duelo (objetivo: más de 0,2) y mediana de la Carabina, que no sube más de 1 frente a la de antes. Si se pasa, propuesta de límite: una palanca por recarga en vez de por turno.

### R5. La Viuda con armas no circulares (Aprobado, D-143)

1. En armas no circulares (Carabina y Recortada), el umbral de recarga gratis de La Viuda es 0. En las circulares sigue `forced_reload_at` con el tope `capacidad - 2`.
2. El texto del rasgo con la Carabina y la Recortada dice "Recarga gratis sin balas; nunca por voluntad" (`Text.trait_text(personaje, arma)`).

### R6. Notas de juego del 2026-12-18

1. **Guardar por personaje** (Aprobado, nota del usuario; modifica D-071):
   - La selección recuerda el último personaje y arma elegidos.
   - Lo equipado (sombrero, ropa y acabado) se guarda por personaje.
   - El guardado sube de versión y migra la anterior: lo equipado en común pasa a todos los personajes. Un archivo dañado se sigue ignorando sin error.
2. **¿El giro repite?** (Medida):
   - `--sim` informa, en los giros voluntarios, cuántas veces el giro deja la misma recámara (esperado 1 de 6 en el revólver) y cuántas deja una bala del mismo tipo que la de antes, con lo esperado según la carga.
   - Se anota en `BITACORA.md` si es fallo o percepción. No cambia reglas.
3. **Fuego que acumula quemadura** (Medida, sin decidir):
   - Se miden dos variantes en copias temporales fuera del repositorio. A: una segunda quemadura suma sus turnos, hasta 4. B: el combo Brasa (Fuego justo antes de Fuego suma los turnos).
   - Se anotan la curva, la relación de armas, el daño del Fuego frente al Plomo y la Mecha corta. Nada entra en el código.
4. **Curar del todo tras el jefe** (Medida, sin decidir):
   - `--sim` informa de la salud media al empezar el duelo que sigue a un jefe.
   - Se mide en una copia temporal la curación completa tras el jefe frente a la curación de 12. Nada entra en el código.

### R7. Medida y ajuste

1. Con `--sim 2000`, y ajustando solo números de `src/data/`, estos objetivos:
   - **Trilladora:** como mucho 1,5 veces el daño por turno del revólver, duelos de 4 turnos o más, relación de armas de 2 como mucho y desbloqueo (racha 10 con revólver) entre el 10 y el 25 %.
   - **Curva R5.2 del revólver:** no empeora frente al 2026-12-18.
   - **Tope PvP** (Spec 009 R7.2): ninguna combinación nueva por encima del 10 %. El Predicador con Recortada (22,9 %) queda como está si nada de esta Spec lo toca.
   - **Palanca:** R4.10.
2. Palancas permitidas: `max_hp_mod` de la Trilladora (primero -3), salud y tambor de El Molinero, y límite de la palanca. Dos rondas como mucho. Si tras ellas la relación sigue por encima de 2, parar y proponer.
3. Cada cambio queda en `DECISIONES.md` con la medida antes y después.

### R8. Determinismo, versiones y fotos

1. Misma semilla y mismas decisiones, mismo duelo. Las acciones nuevas (`wait`, `lever`) van al registro y la repetición las reproduce.
2. `rules_version` sube en cada tarea que cambia reglas o números (D-113).
3. Las fotos locales con Trilladora que no caben en 6 recámaras se descartan al leerlas, como las antiguas sin versión. No se recortan.
4. `src/net/verify.lua` admite las acciones nuevas. No se cambia nada más del online.

## Pendiente del usuario (antes de las tareas que lo necesitan)

- **Datos de la partida en que no salieron eventos:** el mensaje del 2026-12-18 dejó la plantilla sin rellenar (modo, duelo al que llegasteis, exe o lovec, personaje con la Carabina). Con el bot, en 500 partidas de El Camino salieron 3,8 eventos por partida, condiciones en el 41 % de los duelos (Emboscada en el 15 %) y sucesos en el 19 %. Hacen falta los datos para la tarea 15.
- Mediodía y Palanca (R4.4) y que el rival no use la Palanca (R4.5): aprobar o cambiar.
- Tambor de El Molinero (R1.8): aprobar o cambiar.

## Criterio de éxito (prueba del usuario)

- La Trilladora se siente fuerte y el rival tiene siempre ocasión de responder. ¿Se entiende el turno caliente sin leer el registro?
- ¿La Carabina se juega distinto del revólver? ¿Se usa la palanca a propósito?
- ¿Se entiende por qué la Mecha corta hace otra cosa con la Trilladora o la Recortada?
- ¿El botón de recarga dice siempre lo que cuesta?
