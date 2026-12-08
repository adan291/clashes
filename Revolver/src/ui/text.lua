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
    plata = function(d) return d.damage .. " de daño +" .. d.per_empty .. " por recámara vacía" end,
}

function M.bullet_desc(id)
    if not id then return "clic, no pasa nada" end
    return desc[id](Data[id])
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
    local shield, burn, fuse, target, twice = 0, nil, nil, nil, false
    for _, ev in ipairs(g.events) do
        if ev.type == "damage" then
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
    return line .. "."
end

local function absorbed_note(ev)
    if ev.absorbed > 0 then
        return " (" .. (ev.target == "player" and "tu" or "su") .. " escudo para " .. ev.absorbed .. ")"
    end
    return ""
end

local BULLET_EFFECTS = { damage = true, shield = true, burn = true, fuse = true, click = true, trait = true }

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
        if group and BULLET_EFFECTS[ev.type] and not ev.cause and (ev.source == nil or ev.source == group.who) then
            table.insert(group.events, ev)
        else
            close()
            if ev.type == "fire" then
                group = { who = ev.who, bullet = ev.bullet, slot = ev.slot, events = {}, start = i }
            elseif ev.type == "damage" and ev.cause == "burn" then
                add("Quemadura: " .. ev.amount .. " de daño " .. to_whom(ev.target, names) .. absorbed_note(ev) .. ".", i)
            elseif ev.type == "damage" and ev.cause == "fuse" then
                add("Estalla la Dinamita: " .. ev.amount .. " de daño " .. to_whom(ev.target, names) .. absorbed_note(ev) .. ".", i)
            elseif ev.type == "spin" and ev.who == "player" and ev.spins_left then
                local verb = ev.chosen and "Eliges" or "Giras el tambor:"
                add(capital(verb .. " recámara " .. ev.slot .. (ev.spins_left == 1 and " (queda " or " (quedan ") .. plural(ev.spins_left, "giro", "giros") .. ")."), i)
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
