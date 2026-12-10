-- Desafío del día (Spec 007 R3.3). Provisional.
-- Lo que puede salir de la semilla de la fecha: personaje, arma y condición del duelo 1.
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Balance = require("src.data.run")

return {
    characters = Characters.order, -- los de la selección (sin los bloqueados)
    weapons = Weapons.order,       -- todas: es un reto fijo, no depende de lo desbloqueado
    conditions = Balance.conditions, -- el duelo 1 siempre trae una (en la racha normal, ninguna)
    year_min = 2000,
    year_max = 2100,
}
