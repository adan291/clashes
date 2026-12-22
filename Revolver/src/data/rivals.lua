-- Rivales por tramos (Spec 009). Números provisionales, ajustados con --sim 2000 en la tarea 8 (D-100):
-- los tramos 2 y 3 tienen menos salud que el 1 porque sus tambores y su IA pegan más; El Molinero,
-- con la Trilladora de 6 y calentón (Spec 013), tiene 15 (D-151). Escalado desde el duelo 11 (tras El Juez).
-- Spec 015 R10: backdrop de cada tramo y de los jefes es solo presentación (src/ui/backdrop.lua); las reglas no lo leen.
-- Spec 014 R2.1: salud y escalado x2 (la de El Molinero, 30; 40 desde la tarea 13, D-164).
-- Spec 016 R9: tramo 1 de 26 a 24 (duelos 1 a 3), tramo 2 de 22 a 24, El Capitán de 42 a 44 (jefe 1) y El Juez de 38 a 40
-- (el jefe final tiene que seguir teniendo más salud que el primero, con el escalado incluido).
local function r(id, name, hp, weapon, behavior, figure, phrase, bullets, boss, condition)
    return { id=id, name=name, hp=hp, weapon=weapon, behavior=behavior, figure=figure, phrase=phrase, bullets=bullets, boss=boss, condition=condition }
end
local M = {
    order={"cobrador","farolero","brasero","trampero","campanero","dinamitero","parejero","riflera","ventajista","correcaminos","molinero","capitan","juez"},
    tiers={{from=1,backdrop="pueblo",rivals={"cobrador","farolero","brasero","trampero"}},{from=4,backdrop="desierto",rivals={"campanero","dinamitero","parejero","riflera"}},{from=8,backdrop="tren",rivals={"ventajista","correcaminos","molinero"}}},
    bosses={every=5,order={"capitan","juez"},backdrop="jefe"}, scaling={from_duel=2,every=2,amount=2},
    -- IA steady (Spec 015 R1.4, D-166): con un arma de estas recámaras o menos dispara su última bala
    -- viva en lugar de recargar (con 2 caños solo disparaba una bala por recarga).
    ai={steady_fire_last_capacity=2},
}
M.cobrador=r("cobrador","El Cobrador",24,"revolver","fixed","forastero","Se cubre con Fogueo y no guarda trucos.",{"fogueo","plomo","plomo","plomo","fogueo","plomo"})
M.farolero=r("farolero","El Farolero",24,"revolver","fixed","cuatrero","Su doble golpe es su única fanfarronada.",{"doble","plomo","fogueo","plomo","plomo","plomo"})
M.brasero=r("brasero","El Brasero",24,"revolver","steady","maton","Dos chispas; recarga antes de quedarse vendido.",{"fuego","plomo","fuego","plomo","fogueo","plomo"})
M.trampero=r("trampero","El Trampero",24,"revolver","steady","buscador","Su Lazo y su Punta hueca forman un Nudo.",{"lazo","punta_hueca","plomo","plomo","fogueo","plomo"})
M.campanero=r("campanero","El Campanero",24,"revolver","steady","coronel","Cuando suena la campana, el siguiente tiro pesa.",{"rebote","punta_hueca","plomo","plomo","fogueo","plomo"})
M.dinamitero=r("dinamitero","El Dinamitero",24,"revolver","steady","cazador","Deja una chispa encendida después de cada saludo.",{"fuego","dinamita","plomo","fuego","plomo","fogueo"})
M.parejero=r("parejero","El Parejero",24,"revolver","steady","cuatrero","Te hace perder un disparo para cuadrar el suyo.",{"lazo","plomo","plomo","doble","plomo","fogueo"})
M.riflera=r("riflera","La Riflera",24,"carbine","steady","cazador","No gira el tambor: sabes qué viene, si sabes contar.",{"plomo","plomo","doble","rebote","plomo","plomo","fogueo","plomo"})
M.ventajista=r("ventajista","El Ventajista",20,"revolver","tactical","tahur","Si tu escudo aguanta, espera una ocasión mejor.",{"fogueo","plata","plomo","rebote","punta_hueca","plomo"})
M.correcaminos=r("correcaminos","La Correcaminos",20,"carbine","tactical","juana","Su carabina no perdona el orden de sus pasos.",{"rebote","punta_hueca","plomo","fuego","plomo","doble","fogueo","plomo"})
M.molinero=r("molinero","El Molinero",40,"gatling","tactical","maton","Su rueda no tira una bala: tira una andanada.",{"plomo","rebote","punta_hueca","fuego","plomo","doble","plomo","fogueo","plomo"}) -- Spec 014 R1.5: 9 recámaras (las 6 de la Spec 013 más Plomo, Fogueo y Plomo); salud 15 medida en la tarea 12 (D-151), 30 con la escala x2, 40 medida en la tarea 13 de la Spec 014 (D-164)
M.capitan=r("capitan","El Capitán del Riel",40,"revolver","steady","coronel","Con el sol arriba, cada tiro llega a su hora.",{"dinamita","rebote","punta_hueca","plomo","doble","plomo"},true,"mediodia")
M.juez=r("juez","El Juez",36,"revolver","tactical","juez","No dicta sentencia de golpe: la prepara.",{"lazo","fuego","dinamita","rebote","punta_hueca","plata"},true,"emboscada")
-- IDs históricos: práctica, trofeos y partidas guardadas pueden nombrarlos. No entran en los tramos nuevos.
M.forastero=r("forastero","El Forastero",24,"revolver","fixed","forastero","Rival histórico.",{"plomo",false,"plomo","fogueo",false,"plomo"})
M.cuatrero=r("cuatrero","El Cuatrero",22,"revolver","fixed","cuatrero","Rival histórico.",{"fuego","plomo","dinamita",false,"doble","fogueo"})
M.buscador=r("buscador","El Buscador",20,"revolver","fixed","buscador","Rival histórico.",{"plomo","fogueo",false,"rebote","plomo",false})
M.maton=r("maton","El Matón",24,"revolver","fixed","maton","Rival histórico.",{"plomo","plomo","punta_hueca",false,"plomo","fogueo"})
M.cazador=r("cazador","La Cazadora",32,"revolver","fixed","cazador","Rival histórico.",{"plata",false,"punta_hueca","rebote","plomo","dinamita"})
M.coronel=r("coronel","El Coronel",30,"revolver","fixed","coronel","Rival histórico.",{"dinamita","plomo","fogueo","doble","plomo","fuego"},true,"mediodia")
return M
