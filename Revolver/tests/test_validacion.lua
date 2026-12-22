-- Validación de los datos (Spec 014 R5.7): los datos reales pasan y un error de cada tipo en una copia
-- da su mensaje en español con el archivo, la entrada y qué falta.
local t = require("tests.t")
local Validate = require("src.rules.validate")

local S = {}

local function deep_copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deep_copy(x) end
    return out
end

local function copies()
    return {
        bullets = deep_copy(require("src.data.bullets")),
        characters = deep_copy(require("src.data.characters")),
        combos = deep_copy(require("src.data.combos")),
        weapons = deep_copy(require("src.data.weapons")),
        rivals = deep_copy(require("src.data.rivals")),
        townsfolk = deep_copy(require("src.data.townsfolk")),
        run = deep_copy(require("src.data.run")),
    }
end

-- Aplica `change` a una copia de los datos y devuelve sus errores.
local function errors_with(change)
    local d = copies()
    change(d)
    return Validate.all(d)
end

local function has(errs, msg)
    for _, e in ipairs(errs) do
        if e == msg then return true end
    end
    return false
end

local function expect(change, msg)
    local errs = errors_with(change)
    t.truthy(has(errs, msg), "falta el mensaje: " .. msg .. "\nhay: " .. table.concat(errs, " | "))
end

function S.test_los_datos_reales_no_tienen_errores()
    local errs = Validate.all()
    t.eq(table.concat(errs, "\n"), "")
    t.eq(#Validate.all(copies()), 0, "la copia tampoco")
end

function S.test_bala_efecto_sin_campo()
    expect(function(d) d.bullets.fuego.effects[2].turns = nil end,
        "bullets.lua, fuego: el efecto 'burn' necesita 'turns'")
end

function S.test_bala_efecto_desconocido()
    expect(function(d) d.bullets.plomo.effects[1].kind = "quemar" end,
        "bullets.lua, plomo: efecto desconocido 'quemar'")
end

function S.test_bala_campo_desconocido_y_no_numero()
    expect(function(d) d.bullets.doble.effects[1].hitz = 2 end,
        "bullets.lua, doble: el efecto 'damage' no tiene el campo 'hitz'")
    expect(function(d) d.bullets.plomo.effects[1].amount = "2" end,
        "bullets.lua, plomo: en el efecto 'damage', 'amount' tiene que ser un número")
end

function S.test_bala_campos_propios()
    expect(function(d) d.bullets.plomo.letter = nil end,
        "bullets.lua, plomo: falta 'letter' (texto)")
    expect(function(d) d.bullets.plomo.leter = "P" end,
        "bullets.lua, plomo: campo desconocido 'leter'")
    expect(function(d) d.bullets.fogueo.color = { 1, 1 } end,
        "bullets.lua, fogueo: falta 'color' ({ r, g, b }, tres números)")
    expect(function(d) d.bullets.lazo.name = nil end,
        "bullets.lua, lazo: falta 'name' (texto)")
end

function S.test_bala_sin_efectos()
    expect(function(d) d.bullets.whisky.effects = nil end,
        "bullets.lua, whisky: falta 'effects' (lista de efectos)")
end

function S.test_rasgo_desconocido_y_sin_numero()
    expect(function(d) d.characters.chico.trait = { kind = "volar" } end,
        "characters.lua, chico: rasgo desconocido 'volar'")
    expect(function(d) d.characters.viuda.trait.at = nil end,
        "characters.lua, viuda: el rasgo 'free_forced_reload' necesita 'at'")
    expect(function(d) d.characters.juana.trait.pairs.plomoo = d.characters.juana.trait.pairs.plomo end,
        "characters.lua, juana: el rasgo 'cross_rounds' nombra la bala 'plomoo', que no existe")
end

function S.test_rasgo_campo_de_tipo_mal_o_desconocido()
    expect(function(d) d.characters.predicador.trait.amount = "1" end,
        "characters.lua, predicador: en el rasgo 'chain_bonus', 'amount' tiene que ser un número")
    expect(function(d) d.characters.juana.trait.pairs = 1 end,
        "characters.lua, juana: en el rasgo 'cross_rounds', 'pairs' tiene que ser una tabla")
    expect(function(d) d.characters.viuda.trait.hold = 1 end,
        "characters.lua, viuda: en el rasgo 'free_forced_reload', 'hold' tiene que ser true o false")
    expect(function(d) d.characters.chico.trait.slott = 1 end,
        "characters.lua, chico: el rasgo 'double_first_slot' no tiene el campo 'slott'")
    expect(function(d) d.characters.juana.trait.pairs.plomo.shield = "1" end,
        "characters.lua, juana: en 'cross_rounds', 'plomo.shield' tiene que ser un número")
    expect(function(d) d.characters.juana.trait.pairs.fogueo.dano = 1 end,
        "characters.lua, juana: en 'cross_rounds', 'fogueo' no tiene el campo 'dano'")
end

function S.test_personaje_con_bala_que_no_existe()
    expect(function(d) d.characters.tahur.bandolier[1] = "plomoo" end,
        "characters.lua, tahur: en 'bandolier', la bala 1 ('plomoo') no existe en bullets.lua")
    expect(function(d) d.characters.order[#d.characters.order + 1] = "nadie" end,
        "characters.lua, nadie: está en order, locked o sim_order pero no existe")
end

function S.test_combo_con_bala_o_efecto_que_no_existe()
    expect(function(d) d.combos.nudo.neighbor = "lazoo" end,
        "combos.lua, nudo: la vecina 'lazoo' no existe en bullets.lua")
    expect(function(d) d.combos.nudo.bullet = "puntaa" end,
        "combos.lua, nudo: la bala 'puntaa' no existe en bullets.lua")
    expect(function(d) d.combos.nudo.effect = "romper" end,
        "combos.lua, nudo: efecto de combo desconocido 'romper'")
    expect(function(d) d.combos.mecha_corta.fuse_turns = nil end,
        "combos.lua, mecha_corta: el efecto 'fuse_turns' necesita 'fuse_turns' (número)")
end

function S.test_combo_por_arma()
    expect(function(d) d.combos.mecha_corta.weapons.gatling.burn_turns = nil end,
        "combos.lua, mecha_corta (gatling): el efecto 'burn_turns' necesita 'burn_turns' (número)")
    expect(function(d) d.combos.mecha_corta.weapons.gatling.burn_turnz = 3 end,
        "combos.lua, mecha_corta (gatling): campo desconocido 'burn_turnz'")
    expect(function(d) d.combos.mecha_corta.weapons.gatling.bullet = "noexiste" end,
        "combos.lua, mecha_corta (gatling): la bala 'noexiste' no existe en bullets.lua")
    expect(function(d) d.combos.mecha_corta.weapons.shotgun.neighbor = "fuegoo" end,
        "combos.lua, mecha_corta (shotgun): la vecina 'fuegoo' no existe en bullets.lua")
    expect(function(d) d.combos.mecha_corta.weapons.shotgun.weapons = {} end,
        "combos.lua, mecha_corta (shotgun): campo desconocido 'weapons'")
    expect(function(d) d.combos.salto_plata.weapons.escopeta = false end,
        "combos.lua, salto_plata: en 'weapons', el arma 'escopeta' no existe en weapons.lua")
    expect(function(d) d.combos.own.carbine = "nada" end,
        "combos.lua, own: el combo 'nada' no existe")
    expect(function(d) d.combos.order[#d.combos.order + 1] = "nada" end,
        "combos.lua: 'nada' está en order pero no existe")
end

function S.test_arma_con_campo_mal()
    expect(function(d) d.weapons.gatling.capacity = "9" end,
        "weapons.lua, gatling: 'capacity' tiene que ser un número")
    expect(function(d) d.weapons.carbine.levr = true end,
        "weapons.lua, carbine: campo desconocido 'levr'")
    expect(function(d) d.weapons.revolver.layout = "hexagono" end,
        "weapons.lua, revolver: 'layout' desconocido 'hexagono'")
    expect(function(d) d.weapons.shotgun.reload_turns = nil end,
        "weapons.lua, shotgun: falta 'reload_turns'")
end

function S.test_rival_con_nombre_que_no_existe()
    expect(function(d) d.rivals.molinero.weapon = "gatlin" end,
        "rivals.lua, molinero: el arma 'gatlin' no existe en weapons.lua")
    expect(function(d) d.rivals.brasero.behavior = "loco" end,
        "rivals.lua, brasero: comportamiento desconocido 'loco' (fixed, steady o tactical)")
    expect(function(d) d.rivals.cobrador.bullets[2] = "plomoo" end,
        "rivals.lua, cobrador: en 'bullets', la bala 2 ('plomoo') no existe en bullets.lua")
    expect(function(d) d.rivals.cobrador.bullets[7] = "plomo" end,
        "rivals.lua, cobrador: 7 balas no caben en las 6 recámaras de 'revolver'")
    expect(function(d) d.rivals.juez.condition = "lluvia" end,
        "rivals.lua, juez: condición desconocida 'lluvia' (run.lua, conditions)")
    expect(function(d) d.rivals.tiers[1].rivals[1] = "nadie" end,
        "rivals.lua: el rival 'nadie' de tiers[1] no existe")
end

function S.test_pistolero_del_pueblo()
    expect(function(d) d.townsfolk[1].character = "nadie" end,
        "townsfolk.lua, Pepe Polvo: el personaje 'nadie' no existe en characters.lua")
end

-- La copia con errores no toca los datos reales.
function S.test_los_errores_no_tocan_los_datos_reales()
    errors_with(function(d) d.bullets.plomo.effects[1].kind = "quemar" end)
    t.eq(#Validate.all(), 0)
end

function S.test_modificadores_pve_validos()
    local errors = errors_with(function(data)
        data.weapons.shotgun.pve_hp_mod.viuda = -36
        data.weapons.shotgun.pve_hp_mod.desconocido = -2
    end)
    for _, id in ipairs({ "viuda", "desconocido" }) do
        t.truthy(has(errors, "weapons.lua, shotgun: pve_hp_mod no válido para " .. id))
    end
end
return S
