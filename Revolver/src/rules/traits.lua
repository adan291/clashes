-- Rasgos de personaje (Spec 014 R5.3). Reglas puras.
--
-- El rasgo es una tabla en src/data/characters.lua: { kind = "...", números }. Cada kind tiene aquí
-- su manejador, que lee sus números del dato y nunca el id de un personaje ni de una bala.
--
--   double_first_slot  { slot }      la recámara `slot` se resuelve dos veces en el mismo disparo
--   choose_spin        { options, no_spin }  en cada giro del jugador elige entre `options`
--                                    recámaras; no_spin (opcional) es el rasgo que actúa en su
--                                    lugar con un arma sin giro (M.active)
--   cut                { per_reload }  Corte (Spec 015 R4.2, D-168): `per_reload` veces por
--                                    recarga (también la carga inicial) mueve el puntero 1 recámara
--                                    adelante o atrás; con caños independientes invierte el orden de
--                                    la próxima descarga doble
--   free_forced_reload { at, hold }  recarga obligatoria y gratis con `at` balas vivas o menos;
--                                    nunca por voluntad. hold (opcional, Spec 015 R5.2, D-169): esa
--                                    recarga cierra sin girar y sin gastar giros
--   chain_bonus        { amount }    repetir la bala del disparo anterior suma `amount`
--   cross_rounds       { pairs }     pairs[bala] = { shield = N, barrel = N, damage = N }: tras resolver
--                                    esa bala, escudo (shield) o Barril (barrel: escudo que no se pierde
--                                    al empezar el turno y sí al recargar, Spec 016 R7) para el tirador
--                                    y daño al rival (si sigue en pie)
--
-- Los kind conservan los nombres de antes porque son los del evento "trait" (registro, animación,
-- vista previa y huella).
--
-- Formato viejo (fotos, definiciones de prueba): trait en texto con sus números sueltos en la
-- definición (chain_bonus, forced_reload_at, cross_shield, cross_damage). M.normalize lo convierte al
-- cargar; si falta un número, se toma del personaje de src/data/characters.lua con ese rasgo, como
-- hacía antes duel.lua.
local CharData = require("src.data.characters")
local Bullets = require("src.rules.bullets")

local M = {}

-- Rasgos que existen y sus campos obligatorios (la validación de datos lo lee, Spec 014 R5.7).
M.catalog = {
    double_first_slot = { fields = { "slot" } },
    choose_spin = { fields = { "options" }, optional = { "no_spin" } },
    free_forced_reload = { fields = { "at" }, optional = { "hold" } },
    chain_bonus = { fields = { "amount" } },
    cross_rounds = { fields = { "pairs" } },
    cut = { fields = { "per_reload" } },
}

-- Rasgo del primer personaje de los datos con ese kind (los números por defecto del formato viejo).
local function base_of(kind)
    for _, id in ipairs(CharData.sim_order) do
        local t = CharData[id].trait
        if type(t) == "table" and t.kind == kind then return t end
    end
    return {}
end

local LEGACY = {
    double_first_slot = function(def, base)
        return { kind = "double_first_slot", slot = base.slot }
    end,
    choose_spin = function(def, base)
        return { kind = "choose_spin", options = base.options, no_spin = base.no_spin }
    end,
    -- Antes el umbral salía solo de def.forced_reload_at (0 si faltaba). hold sale del dato.
    free_forced_reload = function(def, base)
        return { kind = "free_forced_reload", at = def.forced_reload_at or 0, hold = base.hold }
    end,
    chain_bonus = function(def, base)
        return { kind = "chain_bonus", amount = def.chain_bonus or base.amount }
    end,
    cross_rounds = function(def, base)
        local pairs_ = {}
        for bullet, p in pairs(base.pairs or {}) do
            pairs_[bullet] = {
                shield = p.shield and (def.cross_shield or p.shield) or nil,
                barrel = p.barrel,
                damage = p.damage and (def.cross_damage or p.damage) or nil,
            }
        end
        return { kind = "cross_rounds", pairs = pairs_ }
    end,
}

-- Rasgo de una definición (personaje, rival, foto o combatiente) en el formato de tabla, o nil.
-- La tabla del dato se devuelve tal cual (no se modifica); el texto viejo se convierte.
-- Un combatiente de Duel.new ya lo lleva convertido en trait_def (su trait es el kind en texto).
function M.normalize(def)
    if def and def.trait_def then return def.trait_def end
    local t = def and def.trait
    if t == nil or type(t) == "table" then return t end
    local convert = LEGACY[t]
    if not convert then return { kind = t } end
    return convert(def, base_of(t))
end

-- kind del rasgo de `holder` (cualquier cosa con .trait, en tabla o en texto), o nil.
function M.kind(holder)
    local t = holder and holder.trait
    if type(t) == "table" then return t.kind end
    return t
end

function M.has(holder, kind)
    return M.kind(holder) == kind
end

-- Número `field` del rasgo de `holder` si es de ese kind, o nil.
local function param(holder, kind, field)
    if not M.has(holder, kind) then return nil end
    local t = M.normalize(holder)
    return t[field]
end

-- El Chico: true si la recámara `slot` se resuelve dos veces.
function M.repeats(holder, slot)
    local s = param(holder, "double_first_slot", "slot")
    return s ~= nil and s == slot
end

-- Recámara que se repite (para la pantalla), o nil.
function M.repeat_slot(holder)
    return param(holder, "double_first_slot", "slot")
end

-- El Predicador: lo que suma repetir `bullet` tras la misma bala en el disparo anterior, o nil.
function M.chain(shooter, bullet)
    if not bullet or bullet ~= shooter.last_fired then return nil end
    return param(shooter, "chain_bonus", "amount")
end

-- La Viuda: umbral de recarga obligatoria (0 sin el rasgo).
function M.forced_reload_at(holder)
    return param(holder, "free_forced_reload", "at") or 0
end

function M.free_forced_reload(holder)
    return M.has(holder, "free_forced_reload")
end

-- La Viuda (Spec 015 R5.2, D-169): true si su recarga gratis cierra sin girar.
function M.holds_reload(holder)
    return param(holder, "free_forced_reload", "hold") == true
end

-- El Tahúr: true si elige el giro.
function M.chooses_spin(holder)
    return M.has(holder, "choose_spin")
end

-- Opciones del giro del Tahúr: `options` recámaras distintas al azar entre 1 y size, con una tirada
-- por opción (rng:random(size), rng:random(size - 1)...), en ese orden. Con 2 son las mismas tiradas
-- de antes: a = random(size), b = random(size - 1) y b + 1 si b >= a. `options` sale solo del dato.
function M.spin_options(holder, rng, size)
    local options = param(holder, "choose_spin", "options")
    if not options then error("rasgo choose_spin sin 'options' (src/data/characters.lua)", 2) end
    local n = math.min(options, size)
    local list, taken = {}, {}
    for k = 0, n - 1 do
        local r = rng:random(size - k)
        for _, v in ipairs(taken) do
            if r >= v then r = r + 1 end
        end
        list[#list + 1] = r
        taken[#taken + 1] = r
        table.sort(taken)
    end
    return list
end

-- Arma con giro (Spec 015, Definiciones): giros voluntarios, giro al empezar o giro al recargar.
-- Se lee de los campos del arma, nunca de su id.
function M.weapon_spins(weapon)
    return weapon.spin_on_start == true or weapon.spin_on_reload == true or (weapon.voluntary_spins or 0) > 0
end

-- Rasgo que actúa con `weapon`: con un arma sin giro, el no_spin del rasgo si lo tiene; si no, el
-- rasgo. nil sin rasgo.
function M.active(holder, weapon)
    local t = M.normalize(holder)
    if type(t) == "table" and t.no_spin and weapon and not M.weapon_spins(weapon) then return t.no_spin end
    return t
end

-- El Tahúr con un arma sin giro (Corte, D-168): usos por recarga, o nil si no tiene Corte.
function M.cut_per_reload(holder, weapon)
    local t = M.active(holder, weapon)
    if type(t) ~= "table" or t.kind ~= "cut" then return nil end
    return t.per_reload
end

-- Juana Desastre: tras resolver `bullet`, el escudo para el tirador y el daño al rival (si sigue en
-- pie) de su par. Emite un "trait" y el efecto extra, con source y bullet como los de la bala, así
-- que el registro y la vista previa lo suman a la misma línea.
function M.cross(events, bullet, shooter, target, slot)
    local all = param(shooter, "cross_rounds", "pairs")
    local p = all and bullet and all[bullet]
    if not p then return end
    local side = shooter.side
    if p.shield then
        local amount = p.shield
        shooter.shield = shooter.shield + amount
        events[#events + 1] = { type = "trait", who = side, trait = "cross_rounds", slot = slot, bullet = bullet, amount = amount,
            kind = "shield" }
        events[#events + 1] = { type = "shield", target = side, amount = amount, source = side, bullet = bullet, cross = true,
            parts = { base = amount, extra = 0 } }
    end
    if p.barrel then
        local amount = p.barrel
        shooter.barrel = (shooter.barrel or 0) + amount
        events[#events + 1] = { type = "trait", who = side, trait = "cross_rounds", slot = slot, bullet = bullet, amount = amount,
            kind = "barrel" }
        events[#events + 1] = { type = "barrel", target = side, amount = amount, total = shooter.barrel, source = side,
            bullet = bullet, cross = true }
    end
    if p.damage and target.hp > 0 then
        local amount = p.damage
        events[#events + 1] = { type = "trait", who = side, trait = "cross_rounds", slot = slot, bullet = bullet, amount = amount,
            kind = "damage" }
        local ev = Bullets.deal_damage(target, amount)
        ev.parts = { base = amount, rebote = 0, extra = 0 }
        ev.source, ev.bullet, ev.cross = side, bullet, true
        events[#events + 1] = ev
    end
end

return M
