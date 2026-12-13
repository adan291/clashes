# Propuesta: rivales por tramo (Spec 009, tarea 4)

Estado: **aprobada como dirección** (usuario, 2026-12-10, D-097): identidades, armas, niveles y frases. Las columnas de salud no están aprobadas; se fijan en las tareas 7 y 8. Fecha: 2026-12-10.

Usa solo reglas existentes. Busca que el tramo 1 enseñe ideas simples, el 2 combine dos balas reconocibles y el 3 haga leer la intención táctica.

## Tramo 1: duelos 1 a 3

| Rival | Salud | Tambor / arma | Nivel | Idea | Frase de carga |
| --- | ---: | --- | --- | --- | --- |
| El Cobrador | 8 | Fogueo, Plomo, Plomo, Plomo, Fogueo, Plomo / Revólver | fixed | Se protege antes de disparos sencillos. | "Se cubre con Fogueo y no guarda trucos." |
| El Farolero | 8 | Doble, Plomo, Fogueo, Plomo, Plomo, Plomo / Revólver | fixed | Un doble anunciado. | "Su doble golpe es su única fanfarronada." |
| El Brasero | 8 | Fuego, Plomo, Fuego, Plomo, Fogueo, Plomo / Revólver | steady | Dos quemaduras y recarga prudente. | "Dos chispas; recarga antes de quedarse vendido." |
| El Trampero | 8 | Lazo, Plomo, Rebote, Plomo, Fogueo, Plomo / Revólver | steady | Corta un turno y prepara Rebote. | "Primero te enlaza; luego aprovecha el hueco." |

No llevan vacías: el primer tramo explica el orden de las balas, no gana por clics.

## Tramo 2: duelos 4 a 7

| Rival | Salud | Tambor / arma | Nivel | Combo | Frase de carga |
| --- | ---: | --- | --- | --- | --- |
| El Campanero | 9 | Rebote, Punta hueca, Plomo, Plomo, Fogueo, Plomo / Revólver | steady | Rebote antes de Punta hueca. | "Cuando suena la campana, el siguiente tiro pesa." |
| El Dinamitero | 9 | Fuego, Dinamita, Plomo, Fuego, Plomo, Fogueo / Revólver | steady | Quemadura y mecha. | "Deja una chispa encendida después de cada saludo." |
| El Parejero | 10 | Lazo, Plomo, Plomo, Doble, Plomo, Fogueo / Revólver | steady | Lazo abre un turno hacia Doble. | "Te hace perder un disparo para cuadrar el suyo." |
| La Riflera | 10 | Plomo, Plomo, Doble, Rebote, Plomo, Plomo, Fogueo, Plomo / Carabina | steady | Ocho balas sin giro y en orden visible. | "No gira el tambor: sabes qué viene, si sabes contar." |

## Tramo 3: duelo 8 en adelante

| Rival | Salud | Tambor / arma | Nivel | Idea | Frase de carga |
| --- | ---: | --- | --- | --- | --- |
| El Ventajista | 11 | Fogueo, Plata, Plomo, Rebote, Punta hueca, Plomo / Revólver | tactical | Espera si el escudo absorbe y aprovecha huecos con Plata. | "Si tu escudo aguanta, espera una ocasión mejor." |
| La Correcaminos | 11 | Rebote, Punta hueca, Plomo, Fuego, Plomo, Doble, Fogueo, Plomo / Carabina | tactical | Cadena de daño anunciada, sin giro. | "Su carabina no perdona el orden de sus pasos." |
| El Molinero | 11 | Fogueo, Plomo, Plomo, Rebote, Punta hueca, Plomo, Fuego, Plomo, Doble, Plomo, Fogueo, Plomo / Trilladora | tactical | Ráfagas de tres recámaras. | "Su rueda no tira una bala: tira una andanada." |

## Jefes

| Jefe | Salud | Tambor / arma | Nivel | Regla y combo | Frase de carga |
| --- | ---: | --- | --- | --- | --- |
| El Capitán del Riel (duelo 5) | 10 | Fogueo, Rebote, Punta hueca, Plomo, Doble, Plomo / Revólver | steady | Mediodía fijo; cobertura, Rebote y remate. | "Con el sol arriba, cada tiro llega a su hora." |
| El Juez (duelo 10 y siguientes) | 13 | Lazo, Fuego, Dinamita, Rebote, Punta hueca, Plata / Revólver | tactical | Emboscada fija; enlaza, deja daño diferido y remata. | "No dicta sentencia de golpe: la prepara." |

El Juez sigue siendo alcanzable porque aparece en el duelo 10, no antes. Salud y escalado son provisionales: la tarea 7 debe fijarlos con la simulación oficial de LÖVE.

## Medición previa

Se probaron dos variantes sobre 500 rachas por personaje con Revólver, en memoria y sin escribir `src/data/rivals.lua`. La primera usaba 9--15 de salud y fue claramente demasiado dura. La segunda es la de las tablas:

| Medida de la segunda variante | Resultado | Objetivo provisional de R5 |
| --- | ---: | ---: |
| Gana el duelo 1 | 86,8--94,8 % | 75--90 % |
| Gana el duelo 2 | 79,6--91,0 % | 75--90 % |
| Pasa al primer jefe | 15,6--33,4 % | 40--60 % |
| Mediana de racha | 4 | se mide en la tarea 7 |

La medición usa las reglas puras y una semilla determinista de compatibilidad fuera de LÖVE: sirve para descartar la primera variante y detectar que el jefe es demasiado duro, pero **no sustituye** el futuro `lovec --sim`. La propuesta no está lista para aprobar números de salud.

## Decisión que se pide

¿Apruebas las identidades, armas, niveles y frases como dirección de contenido? Si sí, preparo una segunda tabla de números para el Capitán y la aplico en la tarea 5, con pruebas. Si prefieres que el primer jefe sea defensa, mechas o andanada, cambiamos ahora el concepto; no se ha tocado el juego.
