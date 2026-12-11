-- Textos de la presentación: nombres y efectos de las balas, y líneas del registro a partir de
-- los eventos de las reglas. Sin love.*: se prueba en tests/test_text.lua.
-- Los números salen de src/data/bullets.lua; aquí no hay balance.
local Data = require("src.data.bullets")

local M = {}

function M.bullet_name(id)
    if not id then return "Vacía" end
    return Data[id].name
end

local desc = {
    plomo = function(d) return d.damage .. " de daño" end,
    fogueo = function(d) return d.shield .. " de escudo" end,
    rebote = function(d) return d.damage .. " de daño; tu siguiente disparo +" .. d.next_bonus end,
    doble = function(d) return d.hits .. " impactos de " .. d.damage end,
    fuego = function(d) return d.damage .. " de daño y quema " .. d.burn_turns .. " turnos" end,
    dinamita = function(d) return "mecha: " .. d.fuse_damage .. " de daño en " .. d.fuse_turns .. " turnos" end,
    punta_hueca = function(d) return d.damage_no_shield .. " de daño, " .. d.damage .. " si hay escudo" end,
    plata = function(d)
        return d.damage .. " de daño +" .. d.per_empty .. " por recámara vacía o gastada (máx. +" .. d.max_bonus .. ")"
    end,
    esquiva = function() return "anula el siguiente daño que recibas" end,
    whisky = function(d) return "cura " .. d.heal .. " de salud" end,
    lazo = function(d) return d.damage .. " de daño; su siguiente disparo es clic" end,
}

function M.bullet_desc(id)
    if not id then return "clic, no pasa nada" end
    return desc[id](Data[id])
end

-- Textos de la previsión (Spec 005, D-056). Los números salen del resumen de src/rules/preview.lua
-- (Preview.current o el nominal de Preview.plan); aquí no se recalcula ninguna regla. De src/data/
-- solo se leen textos fijos de la bala (tope de Plata, turnos, +N de Rebote).

-- Etiquetas según a quién va el disparo (opts.target): por defecto, el rival.
local TARGET = {
    rival = { with = "rival con escudo", without = "rival sin escudo", shield = "su escudo para " },
    player = { with = "tienes escudo", without = "no tienes escudo", shield = "tu escudo para " },
}

local function dead_text(n)
    return n .. (n == 1 and " recámara vacía o gastada" or " recámaras vacías o gastadas")
end

-- Texto de un impacto: base y lo que se le suma, con su origen.
local function hit_text(h, i, s, o)
    local p = h.parts or {}
    local str = tostring(p.base or h.raw)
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
        if i == 1 then str = str .. " por " .. dead_text(p.dead or 0) end
    end
    return str
end

-- Lo que viene detrás del daño en la descripción de la bala (sin el número).
local function tail(id)
    local d = Data[id]
    if id == "fuego" then return " y quema " .. d.burn_turns .. " turnos" end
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
        if s.rebote or s.chain or s.saloon or s.twice or s.plata then
            b = table.concat(strs, " y ")
            if s.plata then b = b .. ", tope +" .. Data.plata.max_bonus end
            if s.twice then b = b .. ", recámara " .. s.slot .. " dos veces" end
            inner[#inner + 1] = b
        end
        if id == "punta_hueca" and o.both_values then
            -- los dos valores de la bala y, marcado con "ahora", el que aplica con el escudo de hoy
            local d = Data.punta_hueca
            local now = "ahora " .. s.total .. (b and (": " .. b) or "") .. ", " .. (s.shielded and T.with or T.without)
            return d.damage_no_shield .. " sin escudo, " .. d.damage .. " con escudo (" .. now .. ")"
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
        main = "mecha: " .. s.fuse .. " de daño en " .. Data.dinamita.fuse_turns .. " turnos"
    else
        return M.bullet_desc(id)
    end
    if s.chain then inner[#inner + 1] = "+" .. s.chain .. " cadena" end
    if s.saloon then inner[#inner + 1] = "+" .. s.saloon .. " Saloon" end
    if s.twice then inner[#inner + 1] = "recámara " .. s.slot .. " dos veces" end
    if #inner > 0 then main = main .. " (" .. table.concat(inner, ", ") .. ")" end
    return main
end

local function has_mods(s)
    return s.rebote or s.chain or s.saloon or s.twice or s.bullet == "plata" or s.bullet == "punta_hueca"
end

-- Texto de "Ahora", "Intención" y las opciones de El Tahúr a partir de Preview.current.
-- opts = { target = "rival"|"player", both_values = true (Punta hueca con los dos valores) }.
-- Sin modificadores: exactamente "Nombre: " .. bullet_desc(id). Clic y lazo devuelven nil (la
-- pantalla sigue con su texto de hoy).
function M.shot_desc(s, opts)
    if not s or s.click or s.lassoed or not s.bullet then return nil end
    local id = s.bullet
    if not has_mods(s) or (id == "esquiva") then
        return M.bullet_name(id) .. ": " .. M.bullet_desc(id) .. M.cross_note(s)
    end
    opts = opts or {}
    local text = body(s, { target = opts.target, rebote_word = true, both_values = opts.both_values })
    if id == "rebote" then
        text = text .. "; " .. (opts.target == "player" and "su" or "tu") .. " siguiente disparo +" .. Data.rebote.next_bonus
    end
    return M.bullet_name(id) .. ": " .. text .. M.cross_note(s)
end

-- Extra de Juana Desastre en un resumen de Preview (s.cross): "; Desastre: +1 de escudo" o "".
function M.cross_note(s)
    local c = s and s.cross
    if not c then return "" end
    return "; Desastre: +" .. c.amount .. (c.kind == "shield" and " de escudo" or " de daño")
end

-- Texto del panel de la carga para una entrada de Preview.plan (sin el nombre, como bullet_desc).
-- plan (opcional): la lista entera, para nombrar la bala que recibe el +N de un Rebote.
-- Punta hueca sigue con los dos valores. Sin modificadores: exactamente bullet_desc(id).
function M.plan_desc(entry, plan)
    if not entry then return nil end
    local id, s = entry.bullet, entry.nominal
    local note = M.cross_note(s)
    local text
    -- Rebote que se da a sí mismo: se dice al final ("a sí mismo en la vuelta siguiente") y el
    -- daño es su base, la del primer disparo.
    local self_only = entry.rebote_from == entry.slot and not (entry.chain or entry.saloon or entry.twice)
    if self_only then
        local base = 0
        for _, h in ipairs(s.hits) do base = base + ((h.parts and h.parts.base) or h.raw) end
        text = base .. " de daño"
    elseif not (entry.rebote_from or entry.chain or entry.saloon or entry.twice or id == "plata") then
        if id ~= "rebote" then return M.bullet_desc(id) .. note end
        text = s.total .. " de daño"
    elseif id == "punta_hueca" then
        -- sin nota de escudo: en la carga no hay rival; se dan los dos valores de la bala
        local o = { rebote_word = not entry.rebote_from, rebote_from = entry.rebote_from, no_shield_note = true }
        text = body(s, o) .. "; con escudo la base es " .. Data.punta_hueca.damage
            .. " en vez de " .. Data.punta_hueca.damage_no_shield
    else
        text = body(s, { rebote_word = not entry.rebote_from, rebote_from = entry.rebote_from })
        if id == "plata" then text = text .. "; sube al gastar balas" end
    end
    if id == "rebote" then
        local bonus = Data.rebote.next_bonus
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
    mediodia = { name = "Mediodía", desc = "no puedes girar el tambor; al recargar sí gira",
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

-- "Racha N": duelos ganados seguidos (R1.3).
function M.streak(n)
    return "Racha " .. n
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
        elseif ev.type == "damage" then
            dealt = dealt + ev.amount
            absorbed = absorbed + ev.absorbed
            hits = hits + 1
            target = ev.target
        elseif ev.type == "shield" then
            shield = shield + ev.amount
        elseif ev.type == "burn" then
            burn = ev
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
        if absorbed > 0 then
            p = p .. " (" .. (target == "player" and "tu" or "su") .. " escudo para " .. absorbed .. ")"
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
    if shield > 0 then
        parts[#parts + 1] = (mine and "ganas " or "gana ") .. shield .. " de escudo"
    end
    if burn then
        parts[#parts + 1] = (burn.target == "player" and "te quema " or "lo quema ") .. plural(burn.turns, "turno", "turnos")
    end
    if fuse then
        parts[#parts + 1] = "enciende una mecha (" .. fuse.amount .. " de daño " .. to_whom(fuse.target, names)
            .. " en " .. plural(fuse.turns, "turno", "turnos") .. ")"
    end
    if g.bullet == "rebote" then
        parts[#parts + 1] = (mine and "tu" or "su") .. " siguiente disparo +" .. Data.rebote.next_bonus
    end
    local line = subject .. " " .. M.bullet_name(g.bullet) .. ": " .. table.concat(parts, ", ")
    if twice then line = line .. " (recámara " .. g.slot .. ", dos veces)" end
    if chain then line = line .. " (cadena: +" .. chain .. ")" end
    if cross then line = line .. " (Desastre)" end
    return line .. "."
end

local function absorbed_note(ev)
    if ev.dodged then
        return " (" .. (ev.target == "player" and "lo esquivas" or "lo esquiva") .. ")"
    end
    if ev.absorbed > 0 then
        return " (" .. (ev.target == "player" and "tu" or "su") .. " escudo para " .. ev.absorbed .. ")"
    end
    return ""
end

local BULLET_EFFECTS = { damage = true, shield = true, burn = true, fuse = true, click = true, trait = true,
    dodge = true, heal = true, lasso = true }

-- Convierte una lista de eventos en líneas de registro en lenguaje claro, en orden.
-- names = { player = "El Chico", rival = "El Forastero" }.
-- Se omiten los eventos que la pantalla ya muestra (giro inicial, turnos, ticks de mecha, escudo perdido).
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
            group = nil
        end
    end
    for i, ev in ipairs(events) do
        if group and BULLET_EFFECTS[ev.type] and not ev.cause and ev.trait ~= "free_forced_reload"
            and (ev.source == nil or ev.source == group.who) then
            table.insert(group.events, ev)
        else
            close()
            if ev.type == "fire" then
                group = { who = ev.who, bullet = ev.bullet, slot = ev.slot, events = {}, start = i, lassoed = ev.lassoed }
            elseif ev.type == "spent" and ev.ambush then
                if ev.who == "player" then
                    add("Emboscada: tu recámara " .. ev.slot .. " (" .. M.bullet_name(ev.bullet) .. ") empieza gastada.", i)
                else
                    add("Emboscada: " .. names.rival .. " empieza con la recámara " .. ev.slot .. " gastada.", i)
                end
            elseif ev.type == "damage" and ev.cause == "burn" then
                add("Quemadura: " .. ev.amount .. " de daño " .. to_whom(ev.target, names) .. absorbed_note(ev) .. ".", i)
            elseif ev.type == "damage" and ev.cause == "fuse" then
                add("Estalla la Dinamita: " .. ev.amount .. " de daño " .. to_whom(ev.target, names) .. absorbed_note(ev) .. ".", i)
            elseif ev.type == "spin" and ev.who == "rival" and ev.voluntary then
                add(names.rival .. " gira el tambor (quedan " .. plural(ev.spins_left, "giro", "giros") .. ").", i)
            elseif ev.type == "spin" and ev.who == "player" and ev.spins_left then
                local verb = ev.chosen and "Eliges" or "Giras el tambor:"
                add(capital(verb .. " recámara " .. ev.slot .. (ev.spins_left == 1 and " (queda " or " (quedan ") .. plural(ev.spins_left, "giro", "giros") .. ")."), i)
            elseif ev.type == "reload" then
                if ev.who == "player" then
                    -- La Viuda: el evento trait de la misma recarga dice que sigue el turno.
                    local keeps = false
                    for j = i + 1, #events do
                        local e = events[j]
                        if e.type == "turn" then break end
                        if e.type == "trait" and e.trait == "free_forced_reload" then keeps = true end
                    end
                    add(keeps and "Recargas el tambor." or "Recargas el tambor y pierdes el turno.", i)
                else
                    add(names.rival .. " recarga el tambor.", i)
                end
            elseif ev.type == "trait" and ev.trait == "free_forced_reload" then
                add((names.player or "Rasgo") .. ": recarga sin perder el turno; puedes disparar o girar.", i)
            elseif ev.type == "win" then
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

return M
