-- Textos de la presentación: nombres y efectos de las balas, y líneas del registro a partir de
-- los eventos de las reglas. Sin love.*: se prueba en tests/test_text.lua.
-- Los números salen de src/data/bullets.lua; aquí no hay balance.
local Data = require("src.data.bullets")
local Effects = require("src.rules.effects")
local Traits = require("src.rules.traits")
local Rarities = require("src.data.rarities")

local M = {}

function M.bullet_name(id)
    if not id then return "Vacía" end
    return Data[id].name
end

-- Cada función recibe e(kind): el efecto de ese tipo de la bala (src/data/bullets.lua, effects).
local desc = {
    plomo = function(e) return e("damage").amount .. " de daño" end,
    fogueo = function(e) return e("shield").amount .. " de escudo" end,
    rebote = function(e) return e("damage").amount .. " de daño; tu siguiente disparo +" .. e("next_bonus").amount end,
    -- R4.5: la Doble cuenta tantos disparos como impactos.
    doble = function(e)
        local d = e("damage")
        return d.hits .. " impactos de " .. d.amount .. "; cuenta como " .. (d.hits == 2 and "dos" or d.hits) .. " disparos"
    end,
    fuego = function(e)
        local b = e("burn")
        return e("damage").amount .. " de daño y quema " .. b.turns .. " turnos (se suman, hasta " .. (b.max or b.turns) .. ")"
    end,
    dinamita = function(e) return "mecha: " .. e("fuse").amount .. " de daño en " .. e("fuse").turns .. " turnos" end,
    punta_hueca = function(e) return e("damage").no_shield .. " de daño, " .. e("damage").amount .. " si hay escudo" end,
    plata = function(e)
        local d = e("damage")
        return d.amount .. " de daño +" .. d.per_shot .. " por disparo desde la recarga (máx. +" .. d.max_bonus .. ")"
    end,
    esquiva = function() return "anula el siguiente daño que recibas" end,
    whisky = function(e) return "cura " .. e("heal").amount .. " de salud" end,
    lazo = function(e) return e("damage").amount .. " de daño; su siguiente disparo es clic" end,
    -- Balas de arma (Spec 012 R5.2, R5.7).
    postas = function(e)
        local d = e("damage")
        return d.amount .. " de daño; en una descarga doble, " .. d.volley_hits .. " impactos de " .. d.amount
    end,
    -- Más corta que la de R5.2: la larga no cabía en la tarjeta de la recompensa (pisaba el botón).
    cierre = function(e) return e("damage").amount .. " de daño; última de la fila: recargas sin perder el turno" end,
    metralla = function(e)
        return e("damage").amount .. " de daño; si toda su ráfaga hace daño, quema " .. e("burn_if_volley_hits").turns .. " turnos"
    end,
    trebol = function(e)
        local n = e("refund_spin").amount
        return e("damage").amount .. " de daño; si sale tras tu giro, recuperas "
            .. (n == 1 and "el giro" or (n .. " giros"))
    end,
}

function M.bullet_desc(id)
    if not id then return "clic, no pasa nada" end
    return desc[id](function(kind) return Effects.find(id, kind) end)
end

-- Rareza de una bala de las ofertas (Spec 014 R4.7): su nombre sale de src/data/rarities.lua.
-- Plomo y Fogueo no llevan rareza: nil.
function M.rarity_name(rarity)
    return Rarities[rarity].name
end

function M.bullet_rarity(id)
    return id and Data[id].rarity or nil
end

-- Mejoras del Armero (Spec 015 R13): devuelve el texto de la marca si la bala está mejorada.
function M.upgrade_mark(id, upgrades)
    if not id or not upgrades or not upgrades[id] then return nil end
    return "+" .. upgrades[id]
end

-- Nombre de la bala con marca de mejora si la tiene.
function M.bullet_name_upgraded(id, upgrades)
    local name = M.bullet_name(id)
    local mark = M.upgrade_mark(id, upgrades)
    return mark and (name .. " " .. mark) or name
end

-- Spec 016 R10: la marca de mejora va junto a su bala, "Plomo (+1)", nunca al final de la frase.
function M.bullet_name_marked(id, upgrades)
    local name = M.bullet_name(id)
    local mark = M.upgrade_mark(id, upgrades)
    return mark and (name .. " (" .. mark .. ")") or name
end

-- Pone la marca de mejora de la bala `id` justo detrás de su nombre en `text`: si ya está ("Plomo (+1)")
-- lo deja igual; si el texto empieza por el nombre la inserta ahí; si no, la añade al final. Sin mejora,
-- el texto tal cual.
function M.with_upgrade_mark(text, id, upgrades)
    local mark = M.upgrade_mark(id, upgrades)
    if not mark or not text then return text end
    local name = M.bullet_name(id)
    local tag = " (" .. mark .. ")"
    if text:find(name .. tag, 1, true) then return text end
    if text:sub(1, #name) == name then return name .. tag .. text:sub(#name + 1) end
    return text .. tag
end

-- Textos de la previsión (Spec 005, D-056). Los números salen del resumen de src/rules/preview.lua
-- (Preview.current o el nominal de Preview.plan); aquí no se recalcula ninguna regla. De src/data/
-- solo se leen textos fijos de la bala (tope de Plata, turnos, +N de Rebote).

-- Etiquetas según a quién va el disparo (opts.target): por defecto, el rival.
local TARGET = {
    rival = { with = "rival con escudo", without = "rival sin escudo", shield = "su escudo para " },
    player = { with = "tienes escudo", without = "no tienes escudo", shield = "tu escudo para " },
}

-- Daño por arma (Spec 014 R2.4): "-1 punta fina", "+1" sin nombre.
function M.weapon_mod(n, name)
    local s = (n > 0 and "+" or "") .. n
    if name then s = s .. " " .. name end
    return s
end

-- Spec 016 R5.5: "3 disparos desde la recarga".
local function shots_text(n)
    return n .. (n == 1 and " disparo" or " disparos") .. " desde la recarga"
end

-- Texto de un impacto: base y lo que se le suma, con su origen.
local function hit_text(h, i, s, o)
    local p = h.parts or {}
    local str = tostring(p.base or h.raw)
    if p.weapon then str = str .. " " .. M.weapon_mod(p.weapon, p.weapon_name) end
    if (p.rebote or 0) > 0 then
        str = str .. " +" .. p.rebote .. (o.rebote_word and " Rebote" or "")
    end
    local extra = p.extra or 0
    if extra > 0 then
        local c, sa = s.chain, s.saloon
        if c and sa and c + sa == extra then
            str = str .. " +" .. c .. " cadena +" .. sa .. " Saloon"
        elseif c == extra then
            str = str .. " +" .. c .. " cadena"
        elseif sa == extra then
            str = str .. " +" .. sa .. " Saloon"
        else
            str = str .. " +" .. extra
        end
    end
    if p.plata then
        str = str .. " +" .. p.plata
        if i == 1 then str = str .. " por " .. shots_text(p.shots or 0) end
    end
    return str
end

-- Lo que viene detrás del daño en la descripción de la bala (sin el número).
local function tail(id)
    if id == "fuego" then return " y quema " .. Effects.find(id, "burn").turns .. " turnos" end
    if id == "lazo" then return "; su siguiente disparo es clic" end
    return ""
end

-- Cuerpo del texto (sin el nombre). o = { target, rebote_word, rebote_from, both_values }.
local function body(s, o)
    local id = s.bullet
    local T = TARGET[o.target or "rival"]
    local inner = {}
    local main
    if #s.hits > 0 then
        local strs = {}
        for i, h in ipairs(s.hits) do strs[i] = hit_text(h, i, s, o) end
        local b
        if s.rebote or s.chain or s.saloon or s.twice or s.plata or s.weapon then
            b = table.concat(strs, " y ")
            if s.plata then b = b .. ", tope +" .. Effects.find("plata", "damage").max_bonus end
            if s.twice then b = b .. ", dos veces" end
            inner[#inner + 1] = b
        end
        if id == "punta_hueca" and o.both_values then
            -- los dos valores de la bala y, marcado con "ahora", el que aplica con el escudo de hoy
            local d = Effects.find("punta_hueca", "damage")
            local now = "ahora " .. s.total .. (b and (": " .. b) or "") .. ", " .. (s.shielded and T.with or T.without)
            return d.no_shield .. " sin escudo, " .. d.amount .. " con escudo (" .. now .. ")"
        end
        if id == "punta_hueca" and not o.no_shield_note then
            local absorbed = 0
            for _, h in ipairs(s.hits) do absorbed = absorbed + (h.absorbed or 0) end
            if s.shielded then
                inner[#inner + 1] = T.with .. (absorbed > 0 and ("; " .. T.shield .. absorbed) or "")
            else
                inner[#inner + 1] = T.without
            end
        end
        main = s.total .. " de daño"
        if o.rebote_from then main = main .. " tras el Rebote de la recámara " .. o.rebote_from end
        if #inner > 0 then main = main .. " (" .. table.concat(inner, "; ") .. ")" end
        return main .. tail(id)
    end
    if s.shield then
        main = s.shield .. " de escudo"
    elseif s.heal then
        main = "cura " .. s.heal .. " de salud"
    elseif s.fuse then
        main = "mecha: " .. s.fuse .. " de daño en " .. (s.fuse_turns or Effects.find("dinamita", "fuse").turns)
            .. ((s.fuse_turns or Effects.find("dinamita", "fuse").turns) == 1 and " turno" or " turnos")
    else
        return M.bullet_desc(id)
    end
    if s.chain then inner[#inner + 1] = "+" .. s.chain .. " cadena" end
    if s.saloon then inner[#inner + 1] = "+" .. s.saloon .. " Saloon" end
    if s.twice then inner[#inner + 1] = "dos veces" end
    if #inner > 0 then main = main .. " (" .. table.concat(inner, ", ") .. ")" end
    return main
end

local function has_mods(s)
    return s.rebote or s.chain or s.saloon or s.twice or s.weapon or s.bullet == "plata" or s.bullet == "punta_hueca"
        or (s.fuse_turns and s.fuse_turns ~= Effects.find("dinamita", "fuse").turns)
end

-- Texto de "Ahora", "Intención" y las opciones de El Tahúr a partir de Preview.current.
-- opts = { target = "rival"|"player", both_values = true (Punta hueca con los dos valores) }.
-- Sin modificadores: exactamente "Nombre: " .. bullet_desc(id). Clic y lazo devuelven nil (la
-- pantalla sigue con su texto de hoy).
local function shot_desc_base(s, opts)
    if not s or s.click or s.lassoed or not s.bullet then return nil end
    local id = s.bullet
    local name = s.upgrade and (M.bullet_name(id) .. " (+" .. s.upgrade .. ")") or M.bullet_name(id) -- Spec 016 R10
    if not has_mods(s) or (id == "esquiva") then
        return name .. ": " .. M.bullet_desc(id) .. M.cross_note(s)
    end
    opts = opts or {}
    local text = body(s, { target = opts.target, rebote_word = true, both_values = opts.both_values })
    if id == "rebote" then
        text = text .. "; " .. (opts.target == "player" and "su" or "tu") .. " siguiente disparo +" .. Effects.find("rebote", "next_bonus").amount
    end
    return name .. ": " .. text .. M.cross_note(s)
end
-- Respiro del Lazo (Spec 015 R1.3, D-166): si el blanco está suelto (s.lasso_resist de Preview), la
-- previsión lo dice: el Lazo hace su daño y no sujeta. opts.target: a quién va ("rival" o "player").
M.LASSO_RESIST_NOTE = "suelto: el Lazo no le sujeta"
M.LASSO_RESIST_NOTE_PLAYER = "estás suelto: el Lazo no te sujeta"
M.LASSO_RESIST_TAG = "(no sujeta)" -- marca corta en "Luego" y "Después"
function M.lasso_resist_note(target)
    return target == "player" and M.LASSO_RESIST_NOTE_PLAYER or M.LASSO_RESIST_NOTE
end
-- Estado del que quedó suelto, en su cabecera y en el panel de la recarga.
M.LASSO_FREE_STATUS = "Suelto: el Lazo no le sujeta"
M.LASSO_FREE_STATUS_PLAYER = "Suelto: el Lazo no te sujeta"
function M.lasso_free_status(is_player)
    return is_player and M.LASSO_FREE_STATUS_PLAYER or M.LASSO_FREE_STATUS
end
-- La frase "su siguiente disparo es clic" ya no vale con el blanco suelto: el Lazo no enlaza, solo
-- hace su daño. Quita esa frase y añade la nota del Respiro (con la previsión y con la animación).
function M.with_lasso_resist(text, target)
    local clic = "; su siguiente disparo es clic"
    local a, b = text:find(clic, 1, true)
    if a then text = text:sub(1, a - 1) .. text:sub(b + 1) end
    return text .. "; " .. M.lasso_resist_note(target)
end
function M.shot_desc(s, opts)
    local text = shot_desc_base(s, opts)
    if text and s.lasso_resist then
        text = M.with_lasso_resist(text, opts and opts.target)
    end
    return text
end

-- Nombre corto de una recámara dentro de un disparo de varias: bala, "gastada", "vacía" o "clic (lazo)".
-- v: { bullet, spent, lassoed } (entrada de Preview.volley o de la lista visible).
function M.volley_name(v, upgrades)
    if v.lassoed then return "clic (lazo)" end
    if v.spent then return "gastada" end
    if v.bullet then return M.bullet_name_marked(v.bullet, upgrades) end
    return "vacía"
end

-- "Un disparo de N: A + B + C; D de daño en total" (Spec 009 R8) a partir de Preview.volley.
-- opts.target: a quién va ("rival" desde el jugador, "player" desde el rival), para la nota del
-- escudo y la Esquiva. opts.upgrades: mejoras del Armero del tirador, con la marca junto a cada bala. Sin daño: "; sin daño". Fogueo y Whisky del disparo se suman al final.
function M.volley_desc(vol, opts)
    opts = opts or {}
    local names = {}
    for i, v in ipairs(vol.shots) do names[i] = M.volley_name(v, opts.upgrades) end
    local text = "Un disparo de " .. vol.count .. ": " .. table.concat(names, " + ")
    if vol.total > 0 then
        text = text .. "; " .. vol.total .. " de daño en total"
        local notes = {}
        local whose = opts.target == "player" and "tu" or "su"
        if vol.absorbed > 0 then notes[#notes + 1] = whose .. " escudo para " .. vol.absorbed end
        if vol.dodged > 0 then notes[#notes + 1] = whose .. " Esquiva anula " .. vol.dodged end
        if #notes > 0 then text = text .. " (" .. table.concat(notes, ", ") .. ")" end
    else
        text = text .. "; sin daño"
    end
    if vol.shield then text = text .. "; +" .. vol.shield .. " de escudo" end
    if vol.heal then text = text .. "; +" .. vol.heal .. " de salud" end
    return text
end

-- Extra de Juana Desastre en un resumen de Preview (s.cross): "; Desastre: +1 de escudo" o "".
function M.cross_note(s)
    local c = s and s.cross
    if not c then return "" end
    if c.kind == "barrel" then return "; Desastre: Barril +" .. c.amount end
    return "; Desastre: +" .. c.amount .. (c.kind == "shield" and " de escudo" or " de daño")
end

-- "(tu escudo para 2 y tu Barril para 1)": lo que pararon el escudo y el Barril (Spec 016 R7.6).
local function absorb_text(whose, total, barrel)
    if not barrel or barrel <= 0 then return "(" .. whose .. " escudo para " .. total .. ")" end
    if total - barrel <= 0 then return "(" .. whose .. " Barril para " .. barrel .. ")" end
    return "(" .. whose .. " escudo para " .. (total - barrel) .. " y " .. whose .. " Barril para " .. barrel .. ")"
end

-- Texto del panel de la carga para una entrada de Preview.plan (sin el nombre, como bullet_desc).
-- plan (opcional): la lista entera, para nombrar la bala que recibe el +N de un Rebote.
-- Punta hueca sigue con los dos valores. Sin modificadores: exactamente bullet_desc(id).
function M.fogueo_desc(weapon, upgrades)
    local plus = Effects.upgrade_amount({ upgrades = upgrades }, "fogueo", "shield")
    return (Effects.find("fogueo", "shield").amount + plus) .. " de escudo solo, "
        .. (weapon.volley_shield + plus) .. " en descarga doble"
end

function M.plan_desc(entry, plan)
    if not entry then return nil end
    local id, s = entry.bullet, entry.nominal
    if s.volley_shield then
        return s.shield .. " de escudo solo, " .. s.volley_shield .. " en descarga doble"
            .. (s.cross and (" y +" .. s.cross.amount .. " daño") or "")
    end
    local note = M.cross_note(s)
    local text
    -- Rebote que se da a sí mismo: se dice al final ("a sí mismo en la vuelta siguiente") y el
    -- daño es su base, la del primer disparo.
    local self_only = entry.rebote_from == entry.slot and not (entry.chain or entry.saloon or entry.twice)
    if self_only then
        local base = 0
        for _, h in ipairs(s.hits) do
            local p = h.parts
            base = base + (p and (p.base + (p.weapon or 0)) or h.raw)
        end
        text = base .. " de daño"
    elseif not (entry.rebote_from or entry.chain or entry.saloon or entry.twice or entry.fuse_turns or entry.weapon or id == "plata") then
        if id ~= "rebote" then return M.bullet_desc(id) .. note end
        text = s.total .. " de daño"
    elseif id == "punta_hueca" then
        -- sin nota de escudo: en la carga no hay rival; se dan los dos valores de la bala
        local o = { rebote_word = not entry.rebote_from, rebote_from = entry.rebote_from, no_shield_note = true }
        text = body(s, o) .. "; con escudo la base es " .. Effects.find("punta_hueca", "damage").amount
            .. " en vez de " .. Effects.find("punta_hueca", "damage").no_shield
    else
        text = body(s, { rebote_word = not entry.rebote_from, rebote_from = entry.rebote_from })
        if id == "plata" then text = text .. "; sube con cada disparo tuyo desde la recarga" end
    end
    if id == "rebote" then
        local bonus = Effects.find("rebote", "next_bonus").amount
        local j = entry.gives_to
        if not j then
            text = text .. "; ninguna bala con daño recibe su +" .. bonus
        elseif j == entry.slot then
            text = text .. "; da +" .. bonus .. " a sí mismo en la vuelta siguiente"
        else
            local other = plan and plan[j]
            local who = other and M.bullet_name(other.bullet) .. " (recámara " .. j .. ")" or ("la recámara " .. j)
            text = text .. "; da +" .. bonus .. " a " .. who
        end
    end
    return text .. note
end

-- Marca corta de una entrada de Preview.plan: "+N" (Rebote recibido, cadena y Saloon sumados) y
-- "x2" (recámara 1 de El Chico). nil si no hay nada que marcar.
function M.plan_tag(entry)
    if not entry then return nil end
    local tags = {}
    if entry.twice then tags[#tags + 1] = "x2" end
    local plus = (entry.rebote or 0) + (entry.chain or 0) + (entry.saloon or 0)
    if plus > 0 then tags[#tags + 1] = "+" .. plus end
    if #tags == 0 then return nil end
    return table.concat(tags, " ")
end

-- Condiciones del duelo (Spec 004 R3.3): nombre, frase larga (carga, cartel de jefe) y corta
-- (columna central del duelo, una línea).
local CONDITIONS = {
    emboscada = { name = "Emboscada", desc = "una bala cargada de cada uno empieza gastada",
        short = "una bala de cada uno, gastada" },
    mediodia = { name = "Mediodía", desc = "no puedes gastar giros voluntarios",
        short = "no puedes girar" },
    tormenta = { name = "Tormenta de arena", desc = "no ves la intención del rival",
        short = "no ves su intención" },
}

function M.condition_name(id)
    return CONDITIONS[id] and CONDITIONS[id].name
end

function M.condition_desc(id)
    return CONDITIONS[id] and CONDITIONS[id].desc
end

function M.condition_short(id)
    return CONDITIONS[id] and CONDITIONS[id].short
end

-- Regla propia del personaje dicha para el arma que lleva (sin punto final). Con la Recortada la
-- recámara 1 es el caño izquierdo; El Tahúr no tiene efecto con un arma que no gira.
-- Cartel de recarga obligatoria (Spec 012 R1.7): con 1 bala viva (La Viuda) avisa de la última.
M.FORCED_HEADLINE = "SIN BALAS: RECARGA"
M.LAST_BULLET_HEADLINE = "ÚLTIMA BALA: RECARGA"
M.VIUDA_RELOAD_LOG = "La Viuda recarga con su última bala sin perder el turno."
M.FREE_RELOAD_LOG = "Recargas el tambor sin perder el turno (Cierre)." -- reload con free (Spec 012 R5)

-- Botón de recarga (Spec 013 R2.2) con el coste de Duel:reload_cost(). short: con los botones de
-- disparo largos de la Recortada solo cabe "[R] Recargar" (R2.3).
function M.reload_button(cost, short)
    if short then return "[R] Recargar" end
    local lose = cost.barrel and cost.barrel > 0 -- Spec 016 R7.6: recargar pierde el Barril de Juana
    if cost.hot then return "[R] Recargar (usa este turno" .. (lose and "; pierdes el Barril)" or ")") end
    if cost.free then return "[R] Recargar (sigue tu turno" .. (lose and "; pierdes el Barril)" or ")") end
    local n = cost.turns or 1
    return (n > 1 and ("[R] Recargar (pierdes " .. n .. " turnos") or "[R] Recargar (pierdes el turno")
        .. (lose and " y el Barril)" or ")")
end
-- Calentón (Spec 013 R1.11): marca junto al tambor, botón de esperar, intención del rival en su
-- turno caliente y líneas de registro de los eventos hot, wait y reload con hot.
M.HOT_MARK = "CALIENTE"
M.WAIT_BUTTON = "[Espacio] Esperar (se enfría)"
M.HOT_HEADLINE = "ARMA CALIENTE"
function M.hot_sub(can_reload) -- bajo el cartel del turno caliente
    return can_reload and "No dispara este turno. Espacio espera, R recarga." or "No dispara este turno. Espacio espera."
end
function M.hot_keys(can_reload) -- ayuda bajo "TU TURNO" (La Viuda no recarga por voluntad)
    return can_reload and "Caliente: Espacio espera, R recarga." or "Caliente: Espacio espera."
end
M.HOT_LOG = "La Trilladora se calienta: el turno que viene no dispara."
M.WAIT_LOG = "Esperas a que se enfríe."
M.HOT_RELOAD_LOG = "Recargas el tambor en el turno caliente: el que viene disparas."

-- Intención del rival en su turno caliente: intent "wait" o "reload" de Duel:visible.
function M.hot_intent(intent, with_desc)
    local s = intent == "reload" and "Caliente: recarga" or "Caliente: espera"
    return with_desc and (s .. ", no dispara este turno") or s
end

function M.hot_log(who, names)
    if who == "player" then return M.HOT_LOG end
    return "La Trilladora de " .. names.rival .. " se calienta: su turno que viene no dispara."
end

function M.wait_log(who, names)
    if who == "player" then return M.WAIT_LOG end
    return names.rival .. " espera a que se enfríe."
end

-- Cerrar sin girar (Spec 012 R4.1): los dos botones de la recarga y la línea de registro.
M.CLOSE_SPIN_BUTTON = "[Espacio] Cerrar y girar"

function M.hold_button(cost)
    return "[G] Cerrar sin girar (gasta " .. cost .. (cost == 1 and " giro" or " giros")
        .. "): empiezas en la recámara 1"
end

function M.hold_log(spins_left)
    local left = spins_left == 0 and "no te quedan giros"
        or ((spins_left == 1 and "te queda " or "te quedan ") .. spins_left .. (spins_left == 1 and " giro" or " giros"))
    return "Cierras sin girar: empiezas en la recámara 1 (" .. left .. ")."
end

function M.forced_headline(live_left)
    return (live_left or 0) > 0 and M.LAST_BULLET_HEADLINE or M.FORCED_HEADLINE
end

-- Subtítulo del cartel de recarga obligatoria; free = la recarga no gasta el turno.
function M.forced_sub(live_left, free)
    local n = live_left or 0
    local left
    if n <= 0 then
        left = "No te queda ninguna bala sin gastar."
    elseif n == 1 then
        left = "Te queda 1 bala sin gastar."
    else
        left = "Te quedan " .. n .. " balas sin gastar."
    end
    return left .. (free and " Pulsa R: recargas y sigue tu turno." or " Pulsa R para recargar.")
end

-- Sucesos (Spec 012 R2.7, R2.10). Qué se paga y el castigo salen de src/data/incidents.lua; aquí
-- solo los nombres y las frases. by: a quién se paga ("contra ...", "por ...").
-- cover: coletilla de la frase del aviso.
local function plural_turns(n)
    return n .. (n == 1 and " turno" or " turnos")
end

local INCIDENT_TEXT = {
    bandidos = { name = "Bandidos en la cresta", short = "Bandidos", by = "los bandidos" },
    estampida = { name = "Estampida", short = "Estampida", by = "la estampida", cover = " para cubrirte" },
    granero = { name = "Fuego en el granero", short = "Granero", by = "el fuego del granero" },
    cazarrecompensas = { name = "Cazarrecompensas", short = "Cazarrecompensas", by = "el cazarrecompensas" },
}
M.INCIDENT_HEADLINE = "SUCESO"
M.INCIDENT_BOTH = "Al rival le pasa lo mismo."
M.INCIDENT_CHOICE_SUB = "Pulsa 1 o 2. Las recámaras marcadas se gastan sin disparar."

local NUMBER_WORD = { "una", "dos", "tres", "cuatro" }
-- Balas con nombre femenino (artículo "la" / "una").
local FEMININE = { dinamita = true, punta_hueca = true, plata = true, esquiva = true }

local function article(id, definite)
    if FEMININE[id] then return definite and "la " or "una " end
    return definite and "el " or "un "
end

-- Palanca de la Carabina (Spec 013 R4.8): botón con lo que salta (bala, "vacía" o "gastada") y
-- línea de registro del evento lever { slot, bullet } (bullet nil si era un hueco o estaba gastada).
function M.lever_button(name)
    return "[G] Palanca: saltar " .. name
end

M.LEVER_HINT = "Carabina: [G] Palanca salta la bala que toca sin dispararla."
function M.lever_log(ev)
    if ev.bullet then
        return "Saltas " .. article(ev.bullet, true) .. M.bullet_name(ev.bullet) .. " de la recámara " .. ev.slot
            .. " con la palanca."
    end
    return "Saltas la recámara " .. ev.slot .. ", sin bala, con la palanca."
end

local function incident_data(id)
    return require("src.data.incidents")[id]
end

function M.incident_name(id)
    return INCIDENT_TEXT[id] and INCIDENT_TEXT[id].name
end

-- Lo que pide el suceso: "un Plomo", "una bala que no sea Plomo", "dos balas".
local function pay_text(pay)
    if pay.bullet then return article(pay.bullet) .. M.bullet_name(pay.bullet) end
    if pay.not_bullet then return "una bala que no sea " .. M.bullet_name(pay.not_bullet) end
    return (pay.any == 1 and "una bala") or ((NUMBER_WORD[pay.any] or tostring(pay.any)) .. " balas")
end

-- Castigo en imperativo (aviso), en tú (registro) o en él (rival).
local function penalty_text(penalty, person, amount)
    if penalty.hp then
        local n = amount or penalty.hp
        local verb = ({ imp = "pierde", you = "pierdes", he = "pierde" })[person]
        local text = n > 0 and (verb .. " " .. n .. " de salud") or ("no " .. verb .. " salud")
        if n < penalty.hp then text = text .. " (la salud no baja de 1)" end
        return text
    end
    local verb = ({ imp = "te quemas", you = "te quemas", he = "se quema" })[person]
    return verb .. " " .. plural_turns(penalty.burn_turns)
end

-- Frase del aviso (R2.7): "Bandidos en la cresta: gasta un Plomo o pierde 2 de salud."
function M.incident_warn(id)
    local tx, inc = INCIDENT_TEXT[id], incident_data(id)
    return tx.name .. ": gasta " .. pay_text(inc.pay) .. (tx.cover or "") .. " o " .. penalty_text(inc.penalty, "imp") .. "."
end

-- Recordatorio bajo el titular mientras está pendiente: "Bandidos: 1 Plomo o 2 de salud".
function M.incident_short(id)
    local tx, inc = INCIDENT_TEXT[id], incident_data(id)
    local pay = inc.pay
    local what
    if pay.bullet then what = "1 " .. M.bullet_name(pay.bullet)
    elseif pay.not_bullet then what = "1 bala (no " .. M.bullet_name(pay.not_bullet) .. ")"
    else what = pay.any .. (pay.any == 1 and " bala" or " balas") end
    local p = inc.penalty
    local cost = p.hp and (p.hp .. " de salud") or ("quemado " .. plural_turns(p.burn_turns))
    return tx.short .. ": " .. what .. " o " .. cost
end

-- Botón [1]: "[1] Gastar Plomo (recámara 5)"; con dos, "[1] Gastar 2 balas (recámaras 5 y 4)".
-- bullets y slots: las recámaras que se gastarían (Duel:incident_slots) y lo que llevan.
function M.incident_bullet_button(bullets, slots)
    if #slots == 1 then
        return "[1] Gastar " .. M.bullet_name(bullets[1]) .. " (recámara " .. slots[1] .. ")"
    end
    local rest = {}
    for i = 1, #slots - 1 do rest[i] = tostring(slots[i]) end
    return "[1] Gastar " .. #slots .. " balas (recámaras " .. table.concat(rest, ", ") .. " y " .. slots[#slots] .. ")"
end

-- Botón [2]: "[2] Perder 2 de salud" o "[2] Quemarte 2 turnos".
function M.incident_penalty_button(id)
    local p = incident_data(id).penalty
    if p.hp then return "[2] Perder " .. p.hp .. " de salud" end
    return "[2] Quemarte " .. plural_turns(p.burn_turns)
end

-- Combos por posición (Spec 012 R3.8). Los números salen de src/data/combos.lua.
-- name: texto flotante al activarse; tag: marca de "Ahora", "Luego" e "Intención"; line: línea de
-- la descripción de la bala en la carga (una línea del panel: la pareja ya la dice la marca).
local COMBO_TEXT = {
    mecha_corta = { name = "Mecha corta", tag = "Mecha corta" },
    nudo = { name = "Nudo", tag = "Nudo" },
    salto_plata = { name = "Salto de plata", tag = "Salto" },
    cuenta_atras = { name = "Cuenta atrás", tag = "Cuenta atrás" }, -- Spec 013 R3.5
    traca = { name = "Traca", tag = "Traca" }, -- Spec 016 R6.2
    dos_tiempos = { name = "Dos tiempos", tag = "Dos tiempos" }, -- Spec 018 R2
}

local function combo_data(id)
    return require("src.data.combos")[id]
end

function M.combo_name(id)
    return COMBO_TEXT[id] and COMBO_TEXT[id].name
end

-- "(Nudo)", "(Mecha corta)" o "(Salto)".
function M.combo_tag(id)
    return COMBO_TEXT[id] and ("(" .. COMBO_TEXT[id].tag .. ")")
end

-- weapon (opcional, id o tabla de src/data/weapons.lua): la variante de ese arma (Spec 013 R3.9).
-- nil si el arma quita el combo.
function M.combo_line(id, weapon)
    local name = M.combo_name(id)
    local c = name and require("src.rules.combos").spec(id, weapon)
    if not c then return nil end
    if c.effect == "burn_turns" then
        return name .. ": sin mecha; el Fuego quema " .. plural_turns(c.burn_turns) .. "."
    elseif c.volley_only then
        return name .. ": solo si salen en la descarga doble."
    elseif c.effect == "fuse_turns" then
        return name .. ": la Dinamita estalla en " .. plural_turns(c.fuse_turns) .. "."
    elseif c.effect == "shield_break" then
        return name .. ": quita el escudo del rival antes del impacto."
    elseif c.effect == "pointer_skip" then
        return name .. ": el puntero salta los huecos."
    elseif c.effect == "on_reload" then
        return name .. ": estalla al recargar."
    elseif c.effect == "shield_on_reload" then
        return name .. ": dispara y recarga para +" .. c.amount .. " de escudo."
    end
    return nil
end

function M.trait_text(character, weapon)
    local text = character.trait_text
    if not weapon then return text end
    -- Mismo umbral que Duel:forced_reload_threshold: 0 sin tambor circular (Spec 013 R5) o por el
    -- tope capacidad - 2.
    if Traits.free_forced_reload(character) and weapon.capacity
        and (weapon.circular == false
            or math.min(Traits.forced_reload_at(character), math.max(weapon.capacity - 2, 0)) < 1) then
        return "Recarga gratis sin balas; nunca por voluntad"
    end
    -- Con un arma de ráfaga (Spec 016 tarea 12): también con menos balas vivas que las del disparo.
    if Traits.free_forced_reload(character) and weapon.capacity and (weapon.shots_per_fire or 1) - 1 > Traits.forced_reload_at(character) then
        local n = math.min(weapon.shots_per_fire - 1, math.max(weapon.capacity - 2, 0))
        return "Con " .. n .. " balas o menos, recarga obligatoria y gratis salvo en caliente"
    end
    if Traits.has(character, "double_first_slot") and weapon.independent_barrels then
        return "El caño izquierdo dispara dos veces seguidas"
    end
    -- El Tahúr con un arma sin giro (Spec 015 R4.3, D-168): su Corte.
    local cuts = weapon.capacity and Traits.cut_per_reload(character, weapon)
    if cuts then
        local times = cuts == 1 and "una vez" or (cuts .. " veces")
        if weapon.independent_barrels then
            return "Corte: " .. times .. " por recarga invierte los caños en la descarga doble"
        end
        return "Corte: " .. times .. " por recarga mueve el puntero 1 recámara, sin disparar"
    end
    if Traits.chooses_spin(character) and not (weapon.spin_on_start or weapon.spin_on_reload
        or (weapon.voluntary_spins or 0) > 0) then
        return text .. " (sin efecto: " .. (weapon.name or "esta arma") .. " no gira)"
    end
    return text
end

-- Corte de El Tahúr (Spec 015 R4.2): botones y línea de registro del evento cut.
M.CUT_BUTTON = "[C] Corte"
M.CUT_SWAP_BUTTON = "[C] Corte" -- corto: con la Recortada la fila de botones va llena; "Ambos" dice el orden
M.CUT_CANCEL = "[C] Cancelar"
M.CUT_PICK_SUB = "Corte: elige con 1 o 2 adónde va el puntero; C cancela."
function M.cut_option(key, dir, slot, name)
    return "[" .. key .. "] " .. (dir == 1 and "Adelante" or "Atrás") .. ": recámara " .. slot .. " (" .. name .. ")"
end
function M.cut_log(ev, names)
    local who = ev.who == "player" and "Cortas" or ((names and names.rival or "El rival") .. " corta")
    if ev.swap then
        return who .. ": la descarga doble saldrá " .. (ev.reversed and "al revés (derecho primero)." or "en el orden de carga.")
    end
    local where = ev.bullet and M.bullet_name(ev.bullet) or "sin bala"
    return who .. ": el puntero pasa de la recámara " .. ev.from .. " a la " .. ev.to .. " (" .. where .. ")."
end

-- "Racha N": duelos ganados seguidos (R1.3).
function M.streak(n)
    return "Racha " .. n
end

-- Marcador de la partida: "Racha N" o, en El Camino (D-122), "Camino N de 10" (duelos ganados).
function M.progress(run)
    if run.mode == "camino" then
        return "Camino " .. run.streak .. " de " .. require("src.data.run").camino.duels
    end
    if run.mode == "azar" then return M.azar_streak(run.azar_streak or 0) end
    return M.streak(run.streak)
end

-- "El Forastero" -> "al Forastero"; el jugador -> "a ti".
local function to_whom(side, names)
    if side == "player" then return "a ti" end
    local name = names.rival
    if name:sub(1, 3) == "El " then return "al " .. name:sub(4) end
    return "a " .. name
end

local function capital(s)
    return s:sub(1, 1):upper() .. s:sub(2)
end

local function plural(n, one, many)
    return n .. " " .. (n == 1 and one or many)
end

-- Resume un disparo: el evento fire y los efectos de su bala (y el rasgo de El Chico).
local function fire_line(g, names)
    local mine = g.who == "player"
    local subject = mine and "Disparas" or (names.rival .. " dispara")
    local dealt, absorbed, hits, clicks = 0, 0, 0, 0
    local shield, burn, fuse, target, twice, chain = 0, nil, nil, nil, false, nil
    local dodged, dodged_target, dodge, healed, lasso = 0, nil, nil, nil, nil
    local cross = false
    local barrel_gain, barrel_stopped = nil, 0 -- Barril de Juana: lo que gana con la bala y lo que para
    local resist = false -- Respiro (Spec 015 R1.3): el blanco estaba suelto
    local wmod = nil -- parts del primer impacto con daño por arma (Spec 014 R2.4)
    local extra = 0 -- parts.extra del primer impacto: cadena + Saloon (Spec 016 R3.2)
    local plata = nil -- parts del primer impacto con bonus de Plata (Spec 016 R5.5)
    if g.lassoed then
        if not g.bullet then return subject .. ": clic, recámara vacía; el lazo se suelta." end
        return subject .. " " .. M.bullet_name(g.bullet) .. ": el lazo " .. (mine and "te" or "se")
            .. " lo impide, clic y la bala se gasta."
    end
    for _, ev in ipairs(g.events) do
        if ev.type == "damage" and ev.dodged then
            dodged = dodged + ev.dodged
            dodged_target = ev.target
        elseif ev.type == "dodge" then
            dodge = dodge or ev
        elseif ev.type == "heal" then
            healed = (healed or 0) + ev.amount
        elseif ev.type == "lasso" then
            lasso = lasso or ev
        elseif ev.type == "lasso_resist" then
            resist = true
        elseif ev.type == "damage" then
            dealt = dealt + ev.amount
            absorbed = absorbed + ev.absorbed
            hits = hits + 1
            barrel_stopped = barrel_stopped + (ev.barrel_absorbed or 0)
            target = ev.target
            if not wmod and ev.parts and ev.parts.weapon then wmod = ev.parts end
            if extra == 0 and ev.parts and (ev.parts.extra or 0) > 0 then extra = ev.parts.extra end
            if not plata and ev.parts and (ev.parts.plata or 0) > 0 then plata = ev.parts end
        elseif ev.type == "barrel" then
            barrel_gain = ev
        elseif ev.type == "shield" then
            shield = shield + ev.amount
        elseif ev.type == "burn" and not ev.combo then
            burn = ev -- la del combo (Mecha corta de la Trilladora) la dice la línea del combo
        elseif ev.type == "fuse" then
            fuse = ev
        elseif ev.type == "click" then
            clicks = clicks + 1
        elseif ev.type == "trait" and ev.trait == "chain_bonus" then
            chain = ev.amount
        elseif ev.type == "trait" and ev.trait == "cross_rounds" then
            cross = true -- Juana: su escudo o daño extra ya va sumado en shield o damage
        elseif ev.type == "trait" then
            twice = true
        end
    end

    if not g.bullet then
        local line = subject .. ": clic, recámara vacía"
        if twice then line = line .. " (dos veces)" end
        return line .. "."
    end

    local parts = {}
    if hits > 0 then
        local p = dealt .. " de daño " .. to_whom(target, names)
        if hits > 1 then p = hits .. " impactos, " .. p end
        if wmod then
            p = p .. " (" .. wmod.base .. " " .. M.weapon_mod(wmod.weapon, wmod.weapon_name)
                .. (hits > 1 and " por impacto" or "") .. ")"
        end
        if absorbed > 0 then
            p = p .. " " .. absorb_text(target == "player" and "tu" or "su", absorbed, barrel_stopped)
        end
        parts[#parts + 1] = p
    end
    if dodged > 0 then
        parts[#parts + 1] = (dodged_target == "player" and "lo esquivas" or "lo esquiva")
            .. " (" .. dodged .. " de daño anulado)"
    end
    if dodge then
        if dodge.already then
            parts[#parts + 1] = mine and "ya tenías una esquiva preparada" or "ya tenía una esquiva preparada"
        else
            parts[#parts + 1] = mine and "esquivarás el siguiente daño" or "esquivará el siguiente daño"
        end
    end
    if healed then
        parts[#parts + 1] = (mine and "te curas " or "se cura ") .. healed
    end
    if lasso then
        -- corto: con El Chico la línea no cabía; el estado "Enlazado" de la cabecera lo explica
        parts[#parts + 1] = mine and "lo enlazas" or "te enlaza"
    end
    if resist then
        parts[#parts + 1] = mine and (names.rival .. " se suelta: el Lazo no le sujeta")
            or "te sueltas: el Lazo no te sujeta"
    end
    if shield > 0 then
        parts[#parts + 1] = (mine and "ganas " or "gana ") .. shield .. " de escudo"
    end
    if burn then
        parts[#parts + 1] = (burn.target == "player" and "te quema " or "lo quema ") .. plural(burn.turns, "turno", "turnos")
    end
    if fuse and fuse.capped then
        parts[#parts + 1] = "la mecha no prende (ya hay " .. fuse.max .. " encendidas)"
    elseif fuse then
        parts[#parts + 1] = "enciende una mecha (" .. fuse.amount .. " de daño " .. to_whom(fuse.target, names)
            .. " en " .. plural(fuse.turns, "turno", "turnos") .. ")"
    end
    if barrel_gain then
        parts[#parts + 1] = (mine and "ganas " or "gana ") .. "Barril +" .. barrel_gain.amount .. " (" .. barrel_gain.total .. ")"
    end
    if g.bullet == "rebote" then
        parts[#parts + 1] = (mine and "tu" or "su") .. " siguiente disparo +" .. Effects.find("rebote", "next_bonus").amount
    end
    local line = subject .. " " .. M.bullet_name(g.bullet) .. ": " .. table.concat(parts, ", ")
    if twice then line = line .. " (recámara " .. g.slot .. ", dos veces)" end
    if plata then line = line .. " (" .. plata.base .. " +" .. plata.plata .. " por " .. shots_text(plata.shots or 0) .. ")" end
    if chain then line = line .. " (cadena: +" .. chain .. ")" end
    if extra - (chain or 0) > 0 then line = line .. " (+" .. (extra - (chain or 0)) .. " Saloon)" end
    if cross then line = line .. " (Desastre)" end
    return line .. "."
end

local function absorbed_note(ev)
    if ev.dodged then
        return " (" .. (ev.target == "player" and "lo esquivas" or "lo esquiva") .. ")"
    end
    if ev.absorbed > 0 then
        return " " .. absorb_text(ev.target == "player" and "tu" or "su", ev.absorbed, ev.barrel_absorbed)
    end
    return ""
end

-- "A", "A y B", "A, B y C".
local function join(parts)
    if #parts <= 1 then return parts[1] or "" end
    return table.concat(parts, ", ", 1, #parts - 1) .. " y " .. parts[#parts]
end

-- Lo que le falta a quien paga el castigo sin elegir: "Plomo", "balas que no sean Plomo", "dos balas".
local function lack_text(pay)
    if pay.bullet then return M.bullet_name(pay.bullet) end
    if pay.not_bullet then return "balas que no sean " .. M.bullet_name(pay.not_bullet) end
    return (NUMBER_WORD[pay.any] or tostring(pay.any)) .. (pay.any == 1 and " bala" or " balas")
end

-- Línea del registro del aviso (R2.10).
function M.incident_warn_log(id)
    return "Suceso: " .. INCIDENT_TEXT[id].name .. ". Tú y el rival pagáis al empezar vuestro siguiente turno."
end

function M.incident_choice_log(id)
    return INCIDENT_TEXT[id].name .. ": te toca pagar; elige 1 o 2."
end

-- Línea del pago (R2.10), en el evento incident_pay: explica también las recámaras gastadas (spent
-- con incident) y el castigo (hp_loss o burn con incident) que le siguen, que no llevan línea propia.
-- El castigo sin elegir (sin balas válidas) se cobra al empezar el turno: el evento turn de ese lado
-- va antes en la misma lista; el elegido con [2] llega solo (Duel:player_pay_incident).
local function incident_pay_line(events, i, names)
    local ev = events[i]
    local tx, inc = INCIDENT_TEXT[ev.id], incident_data(ev.id)
    local mine = ev.who == "player"
    if ev.method == "bullet" then
        local parts = {}
        for j = i + 1, #events do
            local e = events[j]
            if e.type ~= "spent" or not e.incident or e.who ~= ev.who then break end
            if mine then
                parts[#parts + 1] = article(e.bullet, true) .. M.bullet_name(e.bullet)
                    .. (#parts == 0 and " de la recámara " or " de la ") .. e.slot
            else
                parts[#parts + 1] = article(e.bullet) .. M.bullet_name(e.bullet)
            end
        end
        return (mine and "Gastas " or (names.rival .. " gasta ")) .. join(parts) .. " contra " .. tx.by .. "."
    end
    local forced = false
    for j = 1, i - 1 do
        if events[j].type == "turn" and events[j].who == ev.who then forced = true end
    end
    local cost = penalty_text(inc.penalty, mine and "you" or "he", inc.penalty.hp and ev.amount or nil)
    if forced then
        return (mine and "No tienes " or (names.rival .. " no tiene ")) .. lack_text(inc.pay) .. ": " .. cost .. "."
    end
    return capital(cost) .. " por " .. tx.by .. "."
end

-- Línea del combo (Spec 012 R3.8), en el evento combo: la Mecha corta con los turnos de su fuse, el
-- Nudo con el escudo de su shield_break y el Salto de plata con el pointer_skip del mismo tirador
-- (llega al terminar el disparo entero; sin él, el puntero no se movió).
local function combo_line_log(events, i, names)
    local ev = events[i]
    local mine = ev.who == "player"
    local head = M.combo_name(ev.combo) .. (mine and "" or (" (" .. names.rival .. ")")) .. ": "
    if ev.combo == "mecha_corta" then
        local turns = combo_data(ev.combo).fuse_turns
        for j = i + 1, #events do
            local e = events[j]
            -- Trilladora (Spec 013 R3.3): la quemadura del blanco se fija en lugar de la mecha.
            if e.type == "burn" and e.combo == ev.combo then
                return head .. "esta arma dispara demasiado rápido para una mecha corta; el Fuego quema " .. plural_turns(e.turns) .. "."
            end
            if e.type == "fuse" and e.capped then return head .. "la mecha no prende (tope de mechas)." end
            if e.type == "fuse" then turns = e.turns break end
            if e.type == "fire" or e.type == "turn" then break end
        end
        return head .. (mine and "la" or "su") .. " Dinamita estalla en " .. plural_turns(turns) .. "."
    elseif ev.combo == "nudo" then
        local amount
        for j = i + 1, #events do
            local e = events[j]
            if e.type == "shield_break" and e.who == ev.who then amount = e.amount break end
            if e.type == "fire" or e.type == "turn" then break end
        end
        return head .. (mine and "el Lazo le quita el escudo" or "su Lazo te quita el escudo")
            .. (amount and (" (" .. amount .. ")") or "") .. " antes del impacto."
    elseif combo_data(ev.combo) and combo_data(ev.combo).effect == "on_reload" then
        return head .. "estalla al recargar."
    elseif combo_data(ev.combo) and combo_data(ev.combo).effect == "shield_on_reload" then
        return head .. "al recargar " .. (mine and "ganas " or "gana ") .. combo_data(ev.combo).amount .. " de escudo."
    end
    local skip
    for j = i + 1, #events do
        local e = events[j]
        if e.type == "pointer_skip" and e.who == ev.who then skip = e break end
        if e.type == "turn" then break end
    end
    local whose = mine and "el" or "su"
    if not skip then return head .. "no queda ninguna bala viva; " .. whose .. " puntero no se mueve." end
    -- Sin tambor circular puede pasar del final (capacidad + 1): names.sizes da la capacidad.
    local size = names.sizes and names.sizes[ev.who]
    if size and skip.to > size then
        return head .. whose .. " puntero salta los huecos y pasa del final."
    end
    return head .. whose .. " puntero salta a la recámara " .. skip.to .. "."
end

-- Línea de una bala de arma (Spec 012 R5.7), en su evento bullet_effect. La de Postas ("triple") va
-- dentro del disparo y se escribe tras su línea; las demás llegan al terminar la recámara o el
-- disparo entero y tienen línea propia. La quemadura que sigue a la de la Metralla no lleva otra.
local function weapon_bullet_line(ev, names)
    local mine = ev.who == "player"
    local bullet = ev.bullet or (ev.effect == "triple" and "postas") or nil
    local head = M.bullet_name(bullet) .. (mine and "" or (" (" .. names.rival .. ")")) .. ": "
    if ev.effect == "triple" then
        return head .. "descarga doble, " .. ev.hits .. " impactos."
    elseif ev.effect == "free_reload" then
        if ev.already then
            return head .. (mine and "ya tenías" or "ya tenía") .. " una recarga gratis; no se acumula."
        end
        return head .. "última de la fila; " .. (mine and "tu" or "su") .. " siguiente recarga no "
            .. (mine and "te" or "le") .. " cuesta el turno."
    elseif ev.effect == "burn" then
        return head .. "toda la ráfaga hace daño; " .. (mine and "lo quema " or "te quema ")
            .. plural(ev.turns, "turno", "turnos") .. "."
    elseif ev.effect == "refund_spin" then
        local back = plural(ev.amount, "giro", "giros")
        if mine then
            return head .. "sale tras tu giro; recuperas " .. back
                .. (ev.spins_left == 1 and " (queda " or " (quedan ") .. plural(ev.spins_left, "giro", "giros") .. ")."
        end
        return head .. "sale tras su giro; recupera " .. back .. "."
    end
    return nil
end
M.weapon_bullet_line = weapon_bullet_line

-- Primer turno (Spec 015 R2.3, D-167): línea de registro del evento first_turn_limit.
-- Antes de cerrar la carga (Spec 015 R2.3), bajo el titular del primer turno y en el botón de disparo.
M.FIRST_TURN_NOTICE = "Primer turno: un solo disparo"
M.FIRST_TURN_LOG = M.FIRST_TURN_NOTICE .. "."
M.FIRST_TURN_BARREL_SUFFIX = " (solo uno)" -- botones de cada caño de la Recortada en ese turno
M.FIRST_TURN_SHOT_BUTTON = "[Espacio] Disparar uno (primer turno)" -- armas que disparan varias a la vez (Trilladora)
-- Cierre de la recarga gratis de La Viuda (Spec 015 R5.2, D-169): no gira, el puntero queda en la 1.
M.CLOSE_HOLD_BUTTON = "[Espacio] Cerrar (sin girar)"

local BULLET_EFFECTS = { damage = true, shield = true, barrel = true, burn = true, fuse = true, click = true, trait = true,
    dodge = true, heal = true, lasso = true, lasso_resist = true, combo = true, shield_break = true }

-- Convierte una lista de eventos en líneas de registro en lenguaje claro, en orden.
-- names = { player = "El Chico", rival = "El Forastero" }.
-- Se omiten los eventos que la pantalla ya muestra (turnos, ticks de mecha, escudo perdido y el giro
-- tras tu recarga). El giro inicial sí tiene línea (Spec 009 R4.3).
-- Segundo valor: starts[k] = índice del evento con el que empieza la línea k (para la animación).
function M.describe(events, names)
    local lines, starts = {}, {}
    local group
    local function add(line, i)
        lines[#lines + 1] = line
        starts[#starts + 1] = i
    end
    local function close()
        if group then
            add(fire_line(group, names), group.start)
            -- Combos (Spec 012 R3.8): su línea tras la del disparo, anunciada con el evento combo.
            for _, k in ipairs(group.combos) do add(combo_line_log(events, k, names), k) end
            -- Postas en descarga doble (Spec 012 R5.7): su línea tras la del disparo.
            for _, k in ipairs(group.effects) do add(weapon_bullet_line(events[k], names), k) end
            group = nil
        end
    end
    for i, ev in ipairs(events) do
        local triple = ev.type == "bullet_effect" and ev.effect == "triple"
        if group and (BULLET_EFFECTS[ev.type] or (triple and ev.who == group.who)) and not ev.cause
            and ev.trait ~= "free_forced_reload" and (ev.source == nil or ev.source == group.who) then
            table.insert(group.events, ev)
            if ev.type == "combo" then group.combos[#group.combos + 1] = i end
            if triple then group.effects[#group.effects + 1] = i end
        else
            close()
            if ev.type == "fire" then
                group = { who = ev.who, bullet = ev.bullet, slot = ev.slot, events = {}, start = i, lassoed = ev.lassoed,
                    combos = {}, effects = {} }
            elseif ev.type == "bullet_effect" then
                add(weapon_bullet_line(ev, names), i)
            elseif ev.type == "spent" and ev.ambush then
                if ev.who == "player" then
                    add("Emboscada: tu recámara " .. ev.slot .. " (" .. M.bullet_name(ev.bullet) .. ") empieza gastada.", i)
                else
                    add("Emboscada: " .. names.rival .. " empieza con la recámara " .. ev.slot .. " gastada.", i)
                end
            elseif ev.type == "damage" and ev.cause == "burn" then
                add("Quemadura: " .. ev.amount .. " de daño " .. to_whom(ev.target, names) .. absorbed_note(ev) .. ".", i)
            elseif ev.type == "damage" and ev.cause == "fuse" and ev.combo and combo_data(ev.combo) and combo_data(ev.combo).effect == "on_reload" then
                -- Cuenta atrás (Spec 013 R3.5): la mecha estalla al recargar su tirador.
                add(M.combo_name(ev.combo) .. ": " .. (ev.source == "player" and "tu" or "su")
                    .. " Dinamita estalla al recargar, " .. ev.amount .. " de daño " .. to_whom(ev.target, names)
                    .. absorbed_note(ev) .. ".", i)
            elseif ev.type == "damage" and ev.cause == "fuse" then
                add("Estalla la Dinamita: " .. ev.amount .. " de daño " .. to_whom(ev.target, names) .. absorbed_note(ev) .. ".", i)
            elseif ev.type == "spin" and ev.who == "rival" and ev.voluntary then
                add(names.rival .. " gira el tambor: se para en la recámara " .. ev.slot
                    .. (ev.spins_left == 1 and " (queda " or " (quedan ") .. plural(ev.spins_left, "giro", "giros") .. ").", i)
            elseif ev.type == "spin" and ev.held then
                add(M.hold_log(ev.spins_left), i)
            elseif ev.type == "spin" and ev.who == "player" and ev.spins_left then
                local verb = ev.chosen and "Eliges" or "Giras el tambor:"
                add(capital(verb .. " recámara " .. ev.slot .. (ev.spins_left == 1 and " (queda " or " (quedan ") .. plural(ev.spins_left, "giro", "giros") .. ")."), i)
            elseif ev.type == "spin" and ev.chosen then
                -- El Tahúr elige en el giro inicial o tras recargar (Spec 009 R4.3)
                add("Eliges la recámara " .. ev.slot .. ".", i)
            elseif ev.type == "spin" and not ev.reload then
                -- Giro inicial (Spec 009 R4.3): dónde se para cada tambor
                if ev.who == "player" then
                    add("El tambor se para en la recámara " .. ev.slot .. ".", i)
                else
                    add("El tambor de " .. names.rival .. " se para en la recámara " .. ev.slot .. ".", i)
                end
            elseif ev.type == "spin_options" and ev.start then
                add("Eliges tú dónde se para el tambor: recámara " .. ev.options[1] .. " o " .. ev.options[2] .. ".", i)
            elseif ev.type == "shield_lost" then
                -- El escudo dura hasta el inicio del turno siguiente de quien lo tiene (D-010).
                if ev.target == "player" then
                    add("Tu escudo (" .. ev.amount .. ") se pierde al empezar tu turno.", i)
                else
                    add(names.rival .. " pierde su escudo (" .. ev.amount .. ") al empezar su turno.", i)
                end
            elseif ev.type == "barrel_lost" then
                if ev.target == "player" then
                    add("Pierdes el Barril (" .. ev.amount .. ") al recargar.", i)
                else
                    add(names.rival .. " pierde el Barril (" .. ev.amount .. ") al recargar.", i)
                end
            elseif ev.type == "reload_wait" then
                -- Recarga de varios turnos (Trilladora): quién sigue recargando y cuánto le queda
                local left = ev.turns_left > 0 and (" (" .. (ev.who == "player" and "te" or "le") .. " queda "
                    .. plural(ev.turns_left, "turno", "turnos") .. ")") or " (último turno)"
                add((ev.who == "player" and "Sigues recargando" or (names.rival .. " sigue recargando")) .. left .. ".", i)
            elseif ev.type == "first_turn_limit" then
                -- Primer turno (Spec 015 R2.3): quien empieza solo dispara una recámara.
                add(M.FIRST_TURN_LOG, i)
            elseif ev.type == "hot" then
                add(M.hot_log(ev.who, names), i)
            elseif ev.type == "wait" then
                add(M.wait_log(ev.who, names), i)
            elseif ev.type == "lever" then
                add(M.lever_log(ev), i)
            elseif ev.type == "cut" then
                add(M.cut_log(ev, names), i)
            elseif ev.type == "shield" and ev.combo and ev.reload then
                -- Dos tiempos (Spec 018 R2): el escudo que da la recarga.
                add(M.combo_name(ev.combo) .. (ev.target == "player" and "" or (" (" .. names.rival .. ")"))
                    .. ": +" .. ev.amount .. " de escudo al recargar.", i)
            elseif ev.type == "reload" and ev.hot then
                -- Turno caliente (Spec 013 R1.3): la recarga usa este turno y no cuesta el siguiente.
                add(ev.who == "player" and M.HOT_RELOAD_LOG
                    or (names.rival .. " recarga el tambor en su turno caliente."), i)
            elseif ev.type == "reload" then
                if ev.who == "player" then
                    -- La Viuda: el evento trait de la misma recarga dice que sigue el turno.
                    local keeps = false
                    for j = i + 1, #events do
                        local e = events[j]
                        if e.type == "turn" then break end
                        if e.type == "trait" and e.trait == "free_forced_reload" then keeps = true end
                    end
                    if keeps and ev.live_left then
                        add(M.VIUDA_RELOAD_LOG, i)
                    elseif ev.free then
                        add(M.FREE_RELOAD_LOG .. (ev.kept_shots and (" Cuenta larga: la Plata conserva sus "
                            .. plural(ev.kept_shots, "disparo", "disparos") .. ".") or ""), i)
                    else
                        add(keeps and "Recargas el tambor." or "Recargas el tambor y pierdes el turno.", i)
                    end
                else
                    -- Si su arma gira al recargar, en la misma línea dónde se para (Spec 009 R4.3).
                    local stop = ""
                    local nxt = events[i + 1]
                    if nxt and nxt.type == "spin" and nxt.who == "rival" and nxt.reload then
                        stop = " Se para en la recámara " .. nxt.slot .. "."
                    end
                    add(names.rival .. " recarga el tambor" .. (ev.free and " sin perder el turno (Cierre)." or ".")
                        .. (ev.kept_shots and (" Cuenta larga: su Plata conserva " .. plural(ev.kept_shots, "disparo", "disparos") .. ".") or "")
                        .. stop, i)
                end
            elseif ev.type == "incident_warn" then
                add(M.incident_warn_log(ev.id), i)
            elseif ev.type == "incident_choice" then
                add(M.incident_choice_log(ev.id), i)
            elseif ev.type == "incident_pay" then
                add(incident_pay_line(events, i, names), i)
            elseif ev.type == "trait" and ev.trait == "free_forced_reload" then
                add((names.player or "Rasgo") .. ": recarga sin perder el turno; puedes disparar o girar.", i)
            elseif ev.type == "win" then
                if ev.tiebreak then add(M.tiebreak_reason(ev.tiebreak), i) end
                if ev.who == "player" then
                    add("Has ganado el duelo.", i)
                else
                    add(names.rival .. " te ha ganado.", i)
                end
            end
        end
    end
    close()
    return lines, starts
end

-- Armería (Spec 017 R3, R5): textos de las pestañas, las pistas de lo tapado y las líneas de las fichas.
-- Los números salen de src/data/; aquí solo las frases.
M.ARMERIA_TITLE = "ARMERÍA"
M.ARMERIA_MASKED = "???"
M.ARMERIA_TAB_NAMES = { bullet = "Balas", weapon = "Armas", combo = "Combos" }
M.ARMERIA_KEYS = "Flechas: mover   1 2 3 o Q E: pestaña"
-- Cómo se descubre cada tipo de entrada (R3.2).
M.ARMERIA_HINTS = {
    bullet = "Aparece cuando la dispares, te la disparen o te la ofrezcan.",
    weapon = "Aparece cuando juegues con ella o contra quien la lleve.",
    combo = "Aparece cuando salte en un duelo o lo montes en tu carga.",
}
-- La Cuenta larga no está en src/data/combos.lua: es una regla entre el Cierre y la Plata (D-185).
local EXTRA_COMBO_TEXT = {
    cuenta_larga = { name = "Cuenta larga",
        line = "Cuenta larga: la recarga gratis del Cierre no borra los disparos que cuenta la Plata." },
}
-- "Balas: 9 de 15" (R3.4).
function M.armeria_tab(kind, n, total)
    return M.ARMERIA_TAB_NAMES[kind] .. ": " .. n .. " de " .. total
end
-- Nombre de un combo de la Armería, también los que no están en combos.lua.
function M.armeria_combo_name(id)
    return M.combo_name(id) or (EXTRA_COMBO_TEXT[id] and EXTRA_COMBO_TEXT[id].name)
end
-- Línea de lo que hace un combo. Los propios de un arma se leen con esa arma (weapon).
function M.armeria_combo_line(id, weapon)
    if EXTRA_COMBO_TEXT[id] then return EXTRA_COMBO_TEXT[id].line end
    return M.combo_line(id, weapon)
end
-- "la Carabina", "el Revólver": el artículo sale de la terminación del nombre.
function M.with_article(name)
    return (name:sub(-1) == "a" and "la " or "el ") .. name
end
-- "1 combo sin descubrir", "2 combos sin descubrir" (R3.3).
function M.unseen_combos(n)
    return n .. (n == 1 and " combo sin descubrir" or " combos sin descubrir")
end
M.ARMERIA_UNSEEN_WEAPON = "Con un arma que no has visto"
M.ARMERIA_ONLY_UNSEEN_WEAPON = "Solo sale con un arma que no has visto"
-- Modo Al azar de La Horca (Spec 017 R11).
M.AZAR_TITLE = "AL AZAR"
M.AZAR_BUTTON = "[Z] Al azar"
M.AZAR_HELP_DRAW = "[Intro] Elegir balas   Esc: salir"
function M.azar_help_pick(weapon)
    local data = require("src.data.azar")
    local pick = data.first_pick == "rival" and "El rival elige primero" or "Tú eliges primero"
    local rival = data.first_shooter and data.first_shooter[weapon] == "rival"
    return "Flechas: mover   Intro: coger   " .. pick .. (rival and ". El rival dispara primero." or ". Tú disparas primero.")
end
M.AZAR_HELP_DONE = "[Intro] A cargar   Esc: salir"
M.AZAR_YOU = "TÚ"
M.AZAR_RIVAL = "RIVAL"
M.AZAR_SAME_WEAPON = "La misma arma para los dos"
-- "Al azar: racha 3" (marcador de la carga y del duelo).
function M.azar_streak(n)
    return "Al azar: racha " .. n
end
-- Botón de La Horca: "[Z] Al azar   Mejor: 3".
function M.azar_button(best)
    return M.AZAR_BUTTON .. "   Mejor: " .. best
end
-- Titular de la elección por turnos: tu turno ("Te toca elegir (2 de 4)"), el del rival o el final.
function M.azar_headline(done, rival_turn, n, total)
    if done then return "Elección terminada" end
    if rival_turn then return "Elige el rival..." end
    return "Te toca elegir (" .. n .. " de " .. total .. ")"
end
-- Cartel de la victoria en el duelo (R11.4).
function M.azar_win(n)
    return "Ganas: racha al azar " .. n .. "."
end
function M.azar_cartridge(n, side)
    return (side == "player" and "Tu cartuchera" or "Su cartuchera") .. " (" .. n .. ")"
end
function M.tiebreak_reason(reason)
    if reason == "second" then return "Igual porcentaje de salud. Gana quien jugó segundo." end
    return "Desempate: gana quien conserva mayor porcentaje de salud."
end

return M
