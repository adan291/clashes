-- Rivales por tramos (Spec 009). Números provisionales: se miden en la tarea 7.
local function r(id, name, hp, weapon, behavior, figure, phrase, bullets, boss, condition)
    return { id=id, name=name, hp=hp, weapon=weapon, behavior=behavior, figure=figure, phrase=phrase, bullets=bullets, boss=boss, condition=condition }
end
local M = {
    order={"cobrador","farolero","brasero","trampero","campanero","dinamitero","parejero","riflera","ventajista","correcaminos","molinero","capitan","juez"},
    tiers={{from=1,rivals={"cobrador","farolero","brasero","trampero"}},{from=4,rivals={"campanero","dinamitero","parejero","riflera"}},{from=8,rivals={"ventajista","correcaminos","molinero"}}},
    bosses={every=5,order={"capitan","juez"}}, scaling={from_duel=8,every=2,amount=1},
}
M.cobrador=r("cobrador","El Cobrador",8,"revolver","fixed","forastero","Se cubre con Fogueo y no guarda trucos.",{"fogueo","plomo","plomo","plomo","fogueo","plomo"})
M.farolero=r("farolero","El Farolero",8,"revolver","fixed","cuatrero","Su doble golpe es su única fanfarronada.",{"doble","plomo","fogueo","plomo","plomo","plomo"})
M.brasero=r("brasero","El Brasero",8,"revolver","steady","maton","Dos chispas; recarga antes de quedarse vendido.",{"fuego","plomo","fuego","plomo","fogueo","plomo"})
M.trampero=r("trampero","El Trampero",8,"revolver","steady","buscador","Primero te enlaza; luego aprovecha el hueco.",{"lazo","plomo","rebote","plomo","fogueo","plomo"})
M.campanero=r("campanero","El Campanero",9,"revolver","steady","coronel","Cuando suena la campana, el siguiente tiro pesa.",{"rebote","punta_hueca","plomo","plomo","fogueo","plomo"})
M.dinamitero=r("dinamitero","El Dinamitero",9,"revolver","steady","cazador","Deja una chispa encendida después de cada saludo.",{"fuego","dinamita","plomo","fuego","plomo","fogueo"})
M.parejero=r("parejero","El Parejero",10,"revolver","steady","cuatrero","Te hace perder un disparo para cuadrar el suyo.",{"lazo","plomo","plomo","doble","plomo","fogueo"})
M.riflera=r("riflera","La Riflera",10,"carbine","steady","cazador","No gira el tambor: sabes qué viene, si sabes contar.",{"plomo","plomo","doble","rebote","plomo","plomo","fogueo","plomo"})
M.ventajista=r("ventajista","El Ventajista",11,"revolver","tactical","tahur","Si tu escudo aguanta, espera una ocasión mejor.",{"fogueo","plata","plomo","rebote","punta_hueca","plomo"})
M.correcaminos=r("correcaminos","La Correcaminos",11,"carbine","tactical","juana","Su carabina no perdona el orden de sus pasos.",{"rebote","punta_hueca","plomo","fuego","plomo","doble","fogueo","plomo"})
M.molinero=r("molinero","El Molinero",11,"gatling","tactical","maton","Su rueda no tira una bala: tira una andanada.",{"fogueo","plomo","plomo","rebote","punta_hueca","plomo","fuego","plomo","doble","plomo","fogueo","plomo"})
M.capitan=r("capitan","El Capitán del Riel",10,"revolver","steady","coronel","Con el sol arriba, cada tiro llega a su hora.",{"fogueo","rebote","punta_hueca","plomo","doble","plomo"},true,"mediodia")
M.juez=r("juez","El Juez",22,"revolver","fixed","juez","No dicta sentencia de golpe: la prepara.",{"punta_hueca","fogueo","plomo","dinamita","rebote","plata"},true,"emboscada")
-- IDs históricos: práctica, trofeos y partidas guardadas pueden nombrarlos. No entran en los tramos nuevos.
M.forastero=r("forastero","El Forastero",12,"revolver","fixed","forastero","Rival histórico.",{"plomo",false,"plomo","fogueo",false,"plomo"})
M.cuatrero=r("cuatrero","El Cuatrero",11,"revolver","fixed","cuatrero","Rival histórico.",{"fuego","plomo","dinamita",false,"doble","fogueo"})
M.buscador=r("buscador","El Buscador",10,"revolver","fixed","buscador","Rival histórico.",{"plomo","fogueo",false,"rebote","plomo",false})
M.maton=r("maton","El Matón",12,"revolver","fixed","maton","Rival histórico.",{"plomo","plomo","punta_hueca",false,"plomo","fogueo"})
M.cazador=r("cazador","La Cazadora",16,"revolver","fixed","cazador","Rival histórico.",{"plata",false,"punta_hueca","rebote","plomo","dinamita"})
M.coronel=r("coronel","El Coronel",15,"revolver","fixed","coronel","Rival histórico.",{"dinamita","plomo","fogueo","doble","plomo","fuego"},true,"mediodia")
return M
