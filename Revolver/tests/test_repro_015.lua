-- Spec 015, tarea 3 (línea base): reproducciones del Lazo con la Recortada (R1.1, R1.2) y del primer
-- turno de la Recortada (R2.2). Las que fallan con las reglas de hoy van en PENDIENTE: el ejecutor
-- (tests/run.lua) las ejecuta, espera que fallen y, cuando una pase, exige quitarla de la lista.
-- Cada una se activa (se quita de PENDIENTE) en la tarea que arregla su causa. No arregla nada.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Weapons = require("src.data.weapons")
local S = {}
local TURNOS = 24 -- turnos del rival que dura cada simulación (el caso del tester: 28)
local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end
-- Simula hasta `turnos` turnos del rival. El jugador (sin rasgo) dispara todo lo que puede y,
-- cuando no le quedan balas, recarga con la misma carga; en turno caliente espera o recarga como el
-- bot. El rival lleva Plomo en todas sus recámaras e IA `steady`, con salud de sobra para los dos.
-- Devuelve { effect = lista de booleanos por turno del rival, damage = salud que pierde el jugador }.
-- Un turno del rival "con efecto" es el que dispara una bala viva sin que el Lazo la convierta en clic o
-- el que recarga (Spec 015 tarea 4, D-166: la recarga es una acción del rival, no un bloqueo).
local function simular(player_weapon, player_load, rival_weapon, turnos)
    local pdef = { name = "J", hp = 1000, bullets = player_load }
    local rdef = { name = "R", hp = 1000, bullets = rep("plomo", rival_weapon.capacity), behavior = "steady" }
    local d = Duel.new(pdef, rdef, 1, player_weapon, nil, rival_weapon)
    local effect, hp0 = {}, d.player.hp
    local guard = 0
    while #effect < turnos and not d:is_over() do
        guard = guard + 1
        if guard > turnos * 6 then error("la simulación no avanza (fase " .. tostring(d.phase) .. ")") end
        if d.phase == "player" then
            if d.player.hot then
                if Duel.hot_choice(d.player, d.player_weapon, true) == "reload" then
                    d:player_reload_start()
                    t.truthy(d:player_reload_close(player_load))
                else
                    d:player_wait()
                end
            elseif d:must_reload() or not d:can_fire() then
                d:player_reload_start()
                t.truthy(d:player_reload_close(player_load))
            elseif d.player_weapon.can_fire_all then
                d:player_fire(d:max_shots())
            else
                d:player_fire()
            end
        elseif d.phase == "rival" then
            local hit = false
            for _, ev in ipairs(d:rival_turn()) do
                if ev.type == "fire" and ev.who == "rival" and ev.bullet and not ev.lassoed then hit = true end
                if ev.type == "reload" and ev.who == "rival" then hit = true end
            end
            effect[#effect + 1] = hit
        else
            error("fase inesperada: " .. tostring(d.phase))
        end
    end
    return { effect = effect, damage = hp0 - d.player.hp }
end
-- R1.1 y R1.5: el rival hace al menos una acción con efecto cada dos turnos suyos (en toda ventana de
-- dos turnos seguidos). Devuelve nil si se cumple o el primer turno donde empieza un hueco.
local function hueco(result)
    t.truthy(#result.effect >= 10, "la simulación dura al menos 10 turnos del rival")
    for i = 1, #result.effect - 1 do
        if not result.effect[i] and not result.effect[i + 1] then return i end
    end
end
local function sin_bloqueo(player_weapon, player_load, rival_weapon)
    local r = simular(player_weapon, player_load, rival_weapon, TURNOS)
    local i = hueco(r)
    t.eq(i, nil, "dos turnos seguidos del rival sin ninguna acción con efecto desde su turno " .. tostring(i))
end
local LAZOS_9 = { "lazo", "plomo", "plomo", "lazo", "plomo", "plomo", "lazo", "plomo", "plomo" }
local FOGUEOS_9 = { "fogueo", "plomo", "plomo", "fogueo", "plomo", "plomo", "fogueo", "plomo", "plomo" }
-- R1.1 y R1.2: cada variante del jugador contra cada arma del rival, con el criterio literal de R1.5
-- (sin_bloqueo). La primera es el caso de la Spec 014, tarea 13: Recortada con Lazo en los dos caños
-- contra una Recortada (Plomo, Plomo; IA steady); hoy el rival solo dispara clics y no hace daño.
-- Variantes: Disparo + Lazo en cualquier orden de caños, la Trilladora con Lazo cada 3 recámaras y el
-- caso del amigo con Fogueo en lugar de Lazo. Los nombres son test_r1_<variante>_contra_<rival>.
local VARIANTES = {
    { "recortada_lazo_lazo", Weapons.shotgun, { "lazo", "lazo" }, lazo = true },
    { "recortada_lazo_plomo", Weapons.shotgun, { "lazo", "plomo" }, lazo = true },
    { "recortada_plomo_lazo", Weapons.shotgun, { "plomo", "lazo" }, lazo = true },
    { "trilladora_lazos", Weapons.gatling, LAZOS_9, lazo = true },
    { "recortada_fogueo_fogueo", Weapons.shotgun, { "fogueo", "fogueo" } },
    { "recortada_fogueo_plomo", Weapons.shotgun, { "fogueo", "plomo" } },
    { "recortada_plomo_fogueo", Weapons.shotgun, { "plomo", "fogueo" } },
    { "trilladora_fogueos", Weapons.gatling, FOGUEOS_9 },
}
local RIVALES = {
    { "recortada", Weapons.shotgun },
    { "revolver", Weapons.revolver },
    { "carabina", Weapons.carbine },
    { "trilladora", Weapons.gatling },
}
S.PENDIENTE = {}
for _, v in ipairs(VARIANTES) do
    for _, r in ipairs(RIVALES) do
        local name = "test_r1_" .. v[1] .. "_contra_" .. r[1]
        S[name] = function() sin_bloqueo(v[2], v[3], r[2]) end
        -- R1.2 y R1.5: con Lazo el rival hace daño contra cualquier arma (desde la tarea 4 también con
        -- Recortada). Su daño medio va a BITACORA.md como balance (R11), no como fallo.
        if v.lazo then
            S["test_r1_hace_dano_" .. v[1] .. "_contra_" .. r[1]] = function()
                local res = simular(v[2], v[3], r[2], TURNOS)
                t.truthy(res.damage > 0, "el rival hace daño (hizo " .. res.damage .. ")")
            end
        end
    end
end
-- Las de la tarea 4 (Lazo contra Recortada, revólver y Carabina) pasan con el Respiro y la IA steady de
-- R1.4 (D-166) y ya no están en la lista.
-- R2.2: primer turno de la Recortada. Daño que hace el jugador antes del primer turno del rival,
-- con lo máximo que pide el jugador (todas las recámaras: max_shots) y Plomo en todas, rival sin escudo.
-- La regla aprobada (D-167) es que player_fire(n) recorte la petición a una recámara en el primer turno,
-- no que la rechace: por eso player_fire se llama una vez y sin pcall.
local function dano_primer_turno(weapon)
    local pdef = { name = "J", hp = 100, bullets = rep("plomo", weapon.capacity) }
    local rdef = { name = "R", hp = 100, bullets = {} }
    local d = Duel.new(pdef, rdef, 1, weapon)
    t.eq(d.phase, "player", "empieza el jugador sin elegir giro")
    d.player.cylinder.pointer = 1
    d:player_fire(d.player_weapon.can_fire_all and d:max_shots() or nil)
    return 100 - d.rival.hp
end
-- D-209 (Spec 018): la Recortada descarga sus dos caños en el primer turno (ya no pega lo mismo que el
-- revólver, pega el doble). Su freno es la recarga obligatoria que sigue, con el rival jugando entre medias.
function S.test_r2_primer_turno_de_la_recortada_descarga_los_dos_canos()
    local revolver = dano_primer_turno(Weapons.revolver)
    t.truthy(revolver > 0, "el revólver con Plomo hace daño en su primer turno")
    local recortada = dano_primer_turno(Weapons.shotgun)
    t.truthy(recortada > 0, "la Recortada con Plomo hace daño en su primer turno")
    t.eq(recortada, 2 * revolver,
        "la Recortada hace " .. recortada .. " antes del primer turno del rival y el revólver " .. revolver)
end
-- R2.2: fallaba (8 de daño frente a 4 del revólver); pasa con el primer turno de un solo disparo de
-- la tarea 5 (R2.3, D-167) y ya no está en PENDIENTE.
return S
