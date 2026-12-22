-- Bot sencillo para la simulación. Reglas puras: solo usa la API pública de Duel y Run.
--
-- Heurística (provisional, no es balance del juego):
--   * Gira si queda algún giro y la recámara actual vale poco (vacía o Fogueo).
--   * Con el rasgo choose_spin elige la opción cuya bala viva vale más (también al empezar y tras recargar).
--   * Recarga si es obligatorio o si el escudo del rival absorbería la bala actual (M.want_reload),
--     con la misma regla que la carga (M.load). La Viuda solo recarga cuando es obligatorio.
--     Cierra sin girar si puede y su recámara 1 tiene su mejor bala (M.want_hold, Spec 012 R4.1).
--   * Carga: tantas mejores balas como recámaras tenga el arma de la cartuchera, de más a menos valor,
--     con las parejas de combo juntas (M.load).
--   * Recompensa: coge la mejor bala ofrecida; con la cartuchera llena descarta la peor si la
--     nueva vale más, si no pasa (M.pick_reward).
--   * Eventos (Spec 004 R4, M.choose_event): vendedor cambia si mejora; diligencia asalta con
--     salud > 12; saloon cura con salud < 12 (si no, +2 a su mejor bala); enterrador quita la peor
--     con más de 7. Con Mediodía y Emboscada carga igual.
--   * Sucesos (Spec 012 R2.8, M.incident_method): paga con bala salvo con mucha salud y una bala
--     que no sea Plomo ni Fogueo.
--   * M.random: bot aleatorio para comparar (play_run(id, seed, true)).
local Run = require("src.rules.run")
local Duel = require("src.rules.duel")
local Bandolier = require("src.rules.bandolier")
local Weapons = require("src.data.weapons")
local Effects = require("src.rules.effects")
local Traits = require("src.rules.traits")
local EventData = require("src.data.run").events
local Incidents = require("src.data.incidents")
local ComboData = require("src.data.combos")
local Combos = require("src.rules.combos")
local Rng = require("src.rules.rng")
local Matchmaking = require("src.rules.matchmaking")
local Health = require("src.rules.health")
local Preview = require("src.rules.preview")
local Opponents = require("src.rules.opponents")
local BotData = require("src.data.bot")

local M = {}

-- Valor aproximado de cada bala para el bot.
M.VALUE = {
    plomo = 2,
    fogueo = 1,
    rebote = 3,
    doble = 3,
    fuego = 3.5,
    dinamita = 4,
    punta_hueca = 3,
    plata = 3,
    esquiva = 2,
    whisky = 2,
    lazo = 2.5,
    -- Balas de arma (Spec 012 R5, D-139). Provisional: las mide la tarea 14.
    postas = 3,     -- 3 impactos de 1 en la descarga doble
    cierre = 2.5,   -- 1 de daño y, última de la fila, recarga sin perder el turno
    metralla = 3,   -- 1 de daño y quema 2 turnos si toda la ráfaga hace daño
    trebol = 2.5,   -- 2 de daño; el bot casi no gira antes, así que rara vez recupera el giro
}
M.SPIN_BELOW = 2 -- gira si la bala actual vale menos que esto

local active = M.VALUE -- tabla de valores en uso (M.with_values la cambia un momento)

-- Daño por arma (Spec 014 R2.3) de `weapon` (id o tabla de src/data/weapons.lua; nil = 0).
local function damage_mod(weapon)
    if type(weapon) == "string" then weapon = Weapons[weapon] end
    return weapon and weapon.damage_mod or 0
end

-- Base de un impacto de `amount` con el daño por arma `mod`, con la regla del efecto damage.
local function with_mod(amount, mod)
    if mod == 0 then return amount end
    return math.max(1, amount + mod)
end

-- weapon (opcional, id o tabla): con daño por arma, la bala que hace daño vale en proporción a lo
-- que cambia la base de su impacto (Plomo 4 con -1: 3/4 de su valor). Sin él, el valor de la tabla.
function M.value(bullet, weapon)
    if not bullet then return 0 end
    local v = active[bullet] or 2
    local mod = damage_mod(weapon)
    if mod ~= 0 then
        local d = Effects.find(bullet, "damage")
        if d and d.amount > 0 then v = v * with_mod(d.amount, mod) / d.amount end
    end
    return v
end

-- Ejecuta fn() con otra tabla de valores de bala (R6.2: bot con valores variables) y restaura la
-- de siempre al terminar, también si fn falla. Devuelve lo que devuelve fn.
function M.with_values(values, fn)
    local before = active
    active = values
    local ok, a = pcall(fn)
    active = before
    if not ok then error(a, 0) end
    return a
end

-- Valoración situacional de la Esquiva, el Whisky y el Lazo (Spec 018 R5, números en
-- src/data/bot.lua) al cargar y al elegir recompensa. Solo la usa el bot del jugador (M.context y
-- M.run_context); el rival y el resto de llamadas a M.load, M.pick_reward y M.value siguen con el
-- valor fijo. Dentro del duelo el valor fijo se queda: con la situacional el bot giraba a la
-- recámara de al lado en lugar de disparar y perdía 11 puntos con el revólver (Al azar, Spec 018).
-- M.with_static apaga la situacional un momento (la simulación de Al azar, con el bot en los dos
-- lados, mide con el mismo bot a los dos lados).
-- Golpe más fuerte de una sola recámara que haría un tirador con `bullets` (lista de ids o false)
-- y el arma `weapon`: el daño de un impacto, o el de su mecha. Una Esquiva o un Lazo paran uno solo.
function M.threat(bullets, weapon)
    local mod, best = damage_mod(weapon), 0
    for _, id in ipairs(bullets) do
        if id then
            local d, f = Effects.find(id, "damage"), Effects.find(id, "fuse")
            local n = 0
            if d and d.amount > 0 then n = with_mod(math.max(d.amount, d.no_shield or 0), mod) end
            if f then n = math.max(n, f.amount) end
            best = math.max(best, n)
        end
    end
    return best
end

-- Contexto de valoración del jugador: hit = golpe más fuerte que podría recibir, hp y max_hp = su
-- salud, missing = la que le falta (con plan = true, porque la bala se dispara más adelante en
-- la carga o la recompensa, como mínimo expect_loss).
local function make_context(hit, hp, max_hp, plan)
    local missing = max_hp - hp
    if plan then missing = math.max(missing, BotData.heal.expect_loss) end
    return { hit = hit, hp = hp, max_hp = max_hp, missing = missing }
end

local situational_on = true

-- Ejecuta fn() sin valoración situacional (M.context y M.run_context dan nil) y la restaura al
-- terminar, también si fn falla. Devuelve lo que devuelve fn.
function M.with_static(fn)
    local before = situational_on
    situational_on = false
    local ok, a = pcall(fn)
    situational_on = before
    if not ok then error(a, 0) end
    return a
end

-- Del duelo en curso (el rival que hay en la mesa, con sus balas vivas sin su orden). nil con
-- M.with_static.
function M.context(duel, plan)
    if not situational_on then return nil end
    local cyl, bullets = duel.rival.cylinder, {}
    for i = 1, cyl:size() do bullets[i] = cyl:live(i) end
    local ctx = make_context(M.threat(bullets, duel.rival_weapon), duel.player.hp, duel.player.max_hp or duel.player.hp, plan)
    ctx.foe_hp = duel.rival.hp
    return ctx
end

-- De la partida: opponent = el rival del duelo que se carga (run.opponent) o el del siguiente
-- (run.next_opponent, en la recompensa). nil con M.with_static.
function M.run_context(run, opponent, plan)
    if not situational_on then return nil end
    opponent = opponent or run.opponent
    local bullets = opponent and Opponents.definition(opponent).bullets or {}
    local weapon = opponent and Weapons[opponent.weapon or Weapons.default]
    local ctx = make_context(M.threat(bullets, weapon), run.hp, Health.max(run), plan)
    ctx.weapon, ctx.foe_hp = run.weapon, opponent and opponent.hp
    return ctx
end

local SITUATIONAL = { esquiva = true, whisky = true, lazo = true }

-- Valor de `id` con el contexto `ctx`; taken[id] = copias ya elegidas en la misma carga (una
-- segunda Esquiva o Lazo vale menos; un segundo Whisky cura sobre lo que falta tras el primero).
local function situational_base(ctx, id, taken)
    local n = taken and taken[id] or 0
    if id == "esquiva" then
        local D = BotData.dodge
        local v = math.min(D.max, D.base + D.per_damage * ctx.hit)
        return n > 0 and v * D.again or v
    elseif id == "whisky" then
        local H = BotData.heal
        local amount = Effects.find("whisky", "heal").amount
        local missing = math.max(0, ctx.missing - n * amount)
        local v = H.per_point * math.min(amount, missing)
        if v > 0 and n == 0 and ctx.hp <= ctx.max_hp * H.low then v = v + H.urgent end
        return v
    end
    local L = BotData.lasso
    local own = M.value("plomo") * Effects.find("lazo", "damage").amount / Effects.find("plomo", "damage").amount
    local v = own + math.min(L.max, L.per_damage * ctx.hit)
    return n > 0 and v * L.again or v
end

-- El bot de valores variables (Spec 009 R6.2) escala también estas tres: su factor es el de la tabla activa.
local function situational_value(ctx, id, taken)
    return situational_base(ctx, id, taken) * (active[id] or M.VALUE[id]) / M.VALUE[id]
end

-- Valor de `id` en una carga o recompensa: el fijo (con el arma), o el situacional si hay ctx.
local function ctx_value(ctx, id, weapon, taken)
    if ctx and id and SITUATIONAL[id] then return situational_value(ctx, id, taken) end
    return M.value(id, weapon)
end

-- Valor de una bala en el duelo: con el rival suelto (Respiro, Spec 015 R1.3) una bala con Lazo
-- vale solo su daño, en proporción al Plomo (el Lazo vale 0).
-- side (por defecto "player"): de quién es la bala; el Respiro mira al otro lado.
local function duel_value(duel, bullet, side)
    local foe = (side or "player") == "player" and duel.rival or duel.player
    if bullet and foe.lasso_free and Effects.find(bullet, "lasso") then
        local d = Effects.find(bullet, "damage")
        return d and M.value("plomo") * d.amount / Effects.find("plomo", "damage").amount or 0
    end
    return M.value(bullet)
end
M.duel_value = duel_value

local function current_value(duel)
    return duel_value(duel, duel.player.cylinder:peek(0))
end

-- El Tahúr en fase "choose": la opción cuya bala vale más (gastada vale como vacía).
function M.choose_spin(duel)
    local a, b = duel.spin_options[1], duel.spin_options[2]
    local cyl = duel.player.cylinder
    local va, vb = duel_value(duel, cyl:live(a)), duel_value(duel, cyl:live(b))
    return duel:player_choose_spin(vb > va and 2 or 1)
end

-- Balas cuyo único efecto es el daño directo: si el escudo lo absorbe todo, el disparo no sirve.
-- Fuego (quemadura), Rebote (bonus), Dinamita (mecha) y Fogueo (escudo propio) siempre hacen algo.
local function direct_damage(duel, bullet, side)
    local d = Effects.find(bullet, "damage")
    local p = (side or "player") == "player" and duel.player or duel.rival
    local foe = p == duel.player and duel.rival or duel.player
    local bonus = p.next_bonus or 0
    local mod = p.damage_mod or 0
    if bullet == "plomo" then return with_mod(d.amount, mod) + bonus end
    if bullet == "doble" then return with_mod(d.amount, mod) * d.hits + bonus end
    if bullet == "punta_hueca" then
        return with_mod(foe.shield + (foe.barrel or 0) > 0 and d.amount or d.no_shield, mod) + bonus
    end
    if bullet == "plata" then
        local shots = p.shots_since_reload or 0 -- Spec 016 R5
        return with_mod(d.amount, mod) + math.min(d.per_shot * shots, d.max_bonus) + bonus
    end
    return nil
end

-- Recarga voluntaria del bot (R9.1): la bala actual está viva, solo hace daño directo y el escudo
-- del rival lo absorbe entero, y en la cartuchera hay más de una bala útil (que no sea Fogueo).
-- La recarga obligatoria la decide el duelo (must_reload). La Viuda no puede (can_reload).
function M.want_reload(duel)
    if not duel:can_reload() then return false end
    if duel:must_reload() then return true end
    -- Spec 006 R3.4: con armas que disparan varias recámaras o tardan más de un turno en recargar,
    -- la recarga voluntaria cuesta más de lo que salva (las balas siguientes rompen el escudo).
    local w = duel.weapon
    if (w.shots_per_fire or 1) > 1 or (w.reload_turns or 1) > 1 or w.can_fire_all then return false end
    local bullet = duel.player.cylinder:peek(0)
    if not bullet then return false end
    local dmg = direct_damage(duel, bullet)
    if not dmg or dmg > duel.rival.shield + (duel.rival.barrel or 0) then return false end
    local useful = 0
    for _, id in ipairs(duel.player.bandolier:list()) do
        if id ~= "fogueo" then useful = useful + 1 end
    end
    return useful > 1
end

-- Recarga con la regla de carga del bot (R3.1 de la Spec 002, M.load).
function M.reload(duel)
    local lo = duel:player_reload_start()
    local n = lo:size()
    local cyl, w = duel.player.cylinder, duel.weapon
    local start = (cyl.circular and not w.spin_on_reload) and cyl.pointer or 1
    local want = M.load(duel.player.bandolier, nil, n, w.shots_per_fire, start, cyl.circular, w, M.context(duel))
    for slot = 1, n do lo:clear(slot) end
    for slot = 1, n do
        if want[slot] then assert(lo:place(slot, want[slot]), "recarga del bot no válida") end
    end
    return assert(duel:player_reload_close(lo, M.want_hold(duel, want) and { hold = true } or nil))
end
-- Cerrar sin girar (Spec 012 R4.1): si puede (le quedan giros, sin Mediodía y con un arma que gira)
-- y la recámara 1 de su carga tiene su mejor bala.
function M.want_hold(duel, load)
    if not duel:can_hold_spin() then return false end
    local best = 0
    for slot = 1, #load do best = math.max(best, M.value(load[slot] or nil)) end
    return best > 0 and M.value(load[1] or nil) >= best
end

-- Pago del suceso (Spec 012 R2.8): castigo solo si la salud es mayor que PENALTY_TIMES veces el
-- castigo (la salud, o la quemadura entera) y ninguna bala que perdería es Plomo ni Fogueo; si no,
-- con bala. Sin balas válidas, castigo. No toca el duelo.
M.PENALTY_TIMES = 3
function M.incident_method(duel)
    local slots = duel:incident_slots("player")
    if not slots then return "penalty" end
    local p = Incidents[duel.incident.id].penalty
    local cost = p.hp or (p.burn_turns * Effects.find("fuego", "burn").amount)
    if duel.player.hp <= M.PENALTY_TIMES * cost then return "bullet" end
    for _, slot in ipairs(slots) do
        local b = duel.player.cylinder:get(slot)
        if b == "plomo" or b == "fogueo" then return "bullet" end
    end
    return "penalty"
end

-- Palanca (Spec 013 R4.9, heurística del bot, no regla): la usa si la recámara actual es un hueco
-- (vacía o gastada) o si la siguiente vale al menos LEVER_GAIN más que la actual con el estado del
-- duelo. Una bala de solo daño directo que el escudo del rival absorbería entera vale 0 (Punta
-- hueca con escudo, por ejemplo). No toca el duelo.
M.LEVER_GAIN = 2
local function value_now(duel, bullet, side)
    if not bullet then return 0 end
    local foe = (side or "player") == "player" and duel.rival or duel.player
    local dmg = direct_damage(duel, bullet, side)
    if dmg and dmg <= foe.shield + (foe.barrel or 0) then return 0 end
    return duel_value(duel, bullet, side)
end

function M.want_lever(duel)
    if not duel:can_lever() then return false end
    local cyl = duel.player.cylinder
    local now = cyl:peek(0)
    if not now then return true end
    return value_now(duel, cyl:peek(1)) - value_now(duel, now) >= M.LEVER_GAIN
end

-- Corte de El Tahúr (Spec 015 R4.2, heurística del bot, no regla). Con caños independientes: lo
-- usa si va a descargar los dos y al revés hacen más (daño al rival, escudo propio, mechas y
-- Rebote pendiente, resueltos sobre copias con Duel.shot_events). Si no: con la misma lógica que
-- la Palanca, sobre las recámaras del disparo (shots_per_fire desde el puntero): corta hacia la
-- dirección que vale más si las de ahora no valen nada o la otra vale al menos LEVER_GAIN más.
-- Devuelve dir (1 o -1) o nil. No toca el duelo.
local function barrels_score(duel, order)
    local s, t = Preview.deep_copy(duel.player), Preview.deep_copy(duel.rival)
    local hp, shield = t.hp, s.shield + (s.barrel or 0)
    local together = {}
    for _, slot in ipairs(order) do together[slot] = true end
    for k, slot in ipairs(order) do
        Duel.shot_events(s, t, k, #order, slot, #order >= 2 and together or nil)
        if s.hp <= 0 or t.hp <= 0 then break end
    end
    local fuses = 0
    for _, f in ipairs(s.fuses) do fuses = fuses + f.damage / math.max(f.turns, 1) end
    return (hp - t.hp) + (s.shield + (s.barrel or 0) - shield) + fuses + (s.next_bonus or 0)
end

-- Corte que mueve el puntero de `side`, con la lógica de la Palanca. targets[dir]: recámara a la
-- que iría el puntero con dir (nil si no cabe). Lo usan el bot y la IA de las fotos (Duel.rival_cut).
function M.pointer_cut(duel, side, targets)
    local f = duel:fighter(side)
    local cyl = f.cylinder
    local w = side == "player" and duel.player_weapon or duel.rival_weapon
    local per = w.shots_per_fire or 1
    local function window(start)
        local v = 0
        for k = 0, per - 1 do
            local i = start + k
            if cyl.circular then i = (i - 1) % cyl:size() + 1 elseif i > cyl:size() then break end
            v = v + value_now(duel, cyl:live(i), side)
        end
        return v
    end
    local now = window(cyl.pointer)
    local best, dir = now, nil
    for _, d in ipairs({ 1, -1 }) do
        local to = targets[d]
        if to then
            local v = window(to)
            if v > best then best, dir = v, d end
        end
    end
    if dir and (now == 0 or best - now >= M.LEVER_GAIN) then return dir end
    return nil
end

function M.want_cut(duel)
    if not duel:can_cut() then return nil end
    local p = duel.player
    local cyl = p.cylinder
    if p.barrels then
        if not duel:can_fire_all() then return nil end
        local order, back = {}, {}
        for slot = 1, cyl:size() do
            if cyl:live(slot) then order[#order + 1] = slot; table.insert(back, 1, slot) end
        end
        return barrels_score(duel, back) > barrels_score(duel, order) and 1 or nil
    end
    return M.pointer_cut(duel, "player", { [1] = duel:cut_target(1), [-1] = duel:cut_target(-1) })
end

-- Medida del giro voluntario (Spec 013 R6.2), solo durante play_run: suma en spin_probe si el giro
-- deja la misma recámara y una bala del mismo tipo (hueco = tipo propio), con lo esperado y su
-- varianza según la carga. Solo lee el tambor: no cambia decisiones ni el generador. El giro de
-- El Tahúr (elige entre dos) no cuenta.
local spin_probe = nil
local function spin(duel)
    local p, cyl = spin_probe, duel.player.cylinder
    if not p or Traits.chooses_spin(duel.player) then return duel:player_spin() end
    local from, before, cap = cyl.pointer, cyl:current() or false, cyl:size()
    local same = 0
    for i = 1, cap do
        if (cyl:live(i) or false) == before then same = same + 1 end
    end
    local events = duel:player_spin()
    local ps, pb = 1 / cap, same / cap
    p.n = p.n + 1
    p.exp_slot, p.var_slot = p.exp_slot + ps, p.var_slot + ps * (1 - ps)
    p.exp_bullet, p.var_bullet = p.exp_bullet + pb, p.var_bullet + pb * (1 - pb)
    if cyl.pointer == from then p.same_slot = p.same_slot + 1 end
    if (cyl:current() or false) == before then p.same_bullet = p.same_bullet + 1 end
    return events
end

-- Juega una acción del jugador en el duelo. Devuelve la lista de eventos.
function M.player_step(duel)
    local events = {}
    local function add(list)
        for _, e in ipairs(list) do events[#events + 1] = e end
    end
    if duel:can_pay_incident() then
        return duel:player_pay_incident(M.incident_method(duel)) -- play_duel vuelve a llamar
    end
    if duel:can_choose_spin() then -- giro inicial de El Tahúr
        add(M.choose_spin(duel))
        if duel.phase ~= "player" then return events end
    end
    -- Turno caliente (Spec 013 R1.12): la misma decisión que el rival (Duel.hot_choice). Spec 018 R5.3: se
    -- midió recargar también con una ráfaga siguiente peor que una recarga y no ayuda (Al azar con la
    -- Trilladora, 5 puntos menos); lo que ayuda es la carga (M.load con contexto). Con 0 balas
    -- (must_reload) no puede esperar y recarga abajo.
    if duel:can_wait() then
        if Duel.hot_choice(duel.player, duel.weapon, duel:can_reload()) == "reload" then
            return M.reload(duel)
        end
        return duel:player_wait()
    end
    -- Corte de El Tahúr (Spec 015 R4.2) antes que la Palanca: no gasta la bala. El turno sigue.
    local cut = M.want_cut(duel)
    if cut then add(duel:player_cut(cut)) end
    if M.want_lever(duel) then add(duel:player_lever()) end -- el turno sigue (Spec 013 R4.1)
    if M.want_reload(duel) then
        add(M.reload(duel))
        if duel:can_choose_spin() then add(M.choose_spin(duel)) end
        return events -- La Viuda sigue en su turno: play_duel vuelve a llamar
    end
    if duel:can_spin() and current_value(duel) < M.SPIN_BELOW then
        add(spin(duel))
        if duel:can_choose_spin() then add(M.choose_spin(duel)) end
        if duel:is_over() then return events end
    end
    add(duel:player_fire(M.shots(duel)))
    return events
end

-- Recámaras que dispara el bot (Spec 006 R3.4). Si el arma deja elegir (can_fire_all), dispara
-- todas las que le quedan por delante: vaciar el tambor y recargar gasta menos turnos que
-- disparar de una en una. Si no, nil (las del arma, shots_per_fire).
function M.shots(duel)
    if duel:can_fire_all() then return duel:max_shots() end
    return nil
end

-- Mensaje del corte de seguridad de play_duel (Spec 015 R3.2 c): dónde pasó y la carga del tambor.
local function stuck_message(duel, where)
    where = where or {}
    local cyl, load = duel.player.cylinder, {}
    for i = 1, cyl:size() do load[i] = cyl:get(i) or "-" end
    return string.format("el duelo del bot no termina (personaje %s, arma %s, rival %s, semilla %s, carga %s)",
        tostring(where.character), tostring(where.weapon), tostring(where.rival), tostring(where.seed),
        table.concat(load, ","))
end

-- Juega el duelo actual de la partida hasta el final. Devuelve los eventos.
-- rng: si se pasa, juega el bot aleatorio (M.random) con ese generador.
-- where (opcional): { character, weapon, rival, seed } para el mensaje del corte de seguridad.
function M.play_duel(duel, rng, where)
    local all = {}
    local guard = 0
    while not duel:is_over() do
        guard = guard + 1
        if guard > 1000 then error(stuck_message(duel, where)) end
        local ev
        if duel.phase == "player" or duel.phase == "choose" or duel.phase == "incident" then
            ev = rng and M.random.player_step(duel, rng) or M.player_step(duel)
        elseif duel.phase == "rival" then
            ev = duel:rival_turn()
        else
            error("fase inesperada " .. tostring(duel.phase))
        end
        for _, e in ipairs(ev) do all[#all + 1] = e end
    end
    return all
end

-- Decide la recompensa sin tocar la partida. Devuelve (id, descarte) o nil para pasar.
-- Coge la mejor bala ofrecida. Con la cartuchera llena descarta la peor bala de la cartuchera
-- (la última si hay empate) solo si la nueva vale más; si no, pasa.
-- ctx (opcional, M.run_context con el rival siguiente; Spec 018 R5): valora la Esquiva, el Whisky y el
-- Lazo según el rival y la salud, con las copias que ya lleva la cartuchera.
function M.pick_reward(options, bandolier, ctx)
    local have = {}
    if ctx then
        for _, id in ipairs(bandolier:list()) do have[id] = (have[id] or 0) + 1 end
    end
    local best, best_value = nil, -1
    local completes = {}
    if ctx and ctx.weapon then
        for _, name in ipairs(Combos.list(ctx.weapon)) do
            local c = Combos.spec(name, ctx.weapon)
            if c.neighbor then
                if have[c.neighbor] and not have[c.bullet] then completes[c.bullet] = true end
                if have[c.bullet] and not have[c.neighbor] then completes[c.neighbor] = true end
            end
        end
    end
    for _, id in ipairs(options) do
        local v = ctx_value(ctx, id, nil, have)
        if completes[id] then v = v + BotData.pair_bonus end
        if v > best_value then best, best_value = id, v end
    end
    if not best then return nil end
    if not bandolier:is_full() then return best, nil end
    local list = bandolier:list()
    local worst_i, worst_value = nil, math.huge
    for i, id in ipairs(list) do
        local v = ctx_value(ctx, id)
        if not Bandolier.is_locked_id(id) and v <= worst_value then worst_i, worst_value = i, v end
    end
    if worst_i and best_value > worst_value then return best, worst_i end
    return nil
end

-- Con caños independientes, Esquiva cubre la espera del daño diferido.
local function delayed(id)
    return id and (Effects.find(id, "burn") or Effects.find(id, "fuse"))
end

-- Al azar. Ambos lados valoran las mismas parejas, con desempate por menor índice.
function M.draft_pick(draft, side, character_id, weapon_id)
    local w = Weapons[weapon_id]
    local other = side == "player" and "rival" or "player"
    local protect = w and w.independent_barrels and delayed(draft.picks[side][1])
        and draft.picks[other][2] ~= "esquiva"
    local best, best_value
    for i = 1, #draft.pool do
        if not draft.taken[i] then
            local v = M.value(draft.pool[i], weapon_id)
            if protect and draft.pool[i] == "esquiva" then v = BotData.delayed_dodge.draft end
            if not best or v > best_value then best, best_value = i, v end
        end
    end
    return best
end

-- Pasa el evento sin elegir (lo usan las pruebas que no miran eventos). Sin evento no hace nada.
function M.pass_event(run)
    if run.phase == "event" then run:skip_event() end
end

-- Umbrales del bot en los eventos (heurística del bot, no balance del juego). Los de salud viven en
-- src/data/run.lua para que la escala de Spec 014 R2.1 se aplique solo en src/data/.
M.ROB_ABOVE = EventData.diligencia.bot_rob_above -- diligencia: asalta si la salud es mayor que esto
M.HEAL_BELOW = EventData.saloon.bot_heal_below   -- saloon: cura si la salud es menor que esto; si no, +bonus
M.BURY_ABOVE = 7  -- enterrador: quita la peor bala si la cartuchera tiene más que esto

-- Posiciones de las `n` peores balas de la lista (la última en los empates), sin repetir. Las
-- balas fijas (D-123) no se cuentan: no se pueden cambiar ni descartar.
local function worst_positions(list, n, skip)
    local out, used = {}, {}
    for p in pairs(skip or {}) do used[p] = true end
    for i, id in ipairs(list) do if Bandolier.is_locked_id(id) then used[i] = true end end
    for _ = 1, n do
        local wi, wv = nil, math.huge
        for i, id in ipairs(list) do
            local v = M.value(id)
            if not used[i] and v <= wv then wi, wv = i, v end
        end
        if not wi then break end
        used[wi] = true
        out[#out + 1] = wi
    end
    return out
end

local decide = {}

-- Vendedor: de mejor a peor oferta, la cambia por la peor bala aún no cambiada si vale más.
function decide.vendedor(run, ev, cfg)
    local list = run.bandolier:list()
    local order = {}
    for k = 1, #ev.offer do order[k] = k end
    table.sort(order, function(a, b)
        local va, vb = M.value(ev.offer[a]), M.value(ev.offer[b])
        if va ~= vb then return va > vb end
        return a < b
    end)
    local swaps, given = {}, {}
    for _, k in ipairs(order) do
        if #swaps >= cfg.swaps then break end
        local pos = worst_positions(list, 1, given)[1]
        if not pos or M.value(ev.offer[k]) <= M.value(list[pos]) then break end
        given[pos] = true
        swaps[#swaps + 1] = { give = pos, take = k }
    end
    if #swaps == 0 then return nil end
    return { swaps = swaps }
end

-- Diligencia: con salud > ROB_ABOVE asalta y salen las peores que no caben; si no, coge la mejor
-- con la misma regla que la recompensa (o pasa).
-- Los umbrales de salud suben con la salud que quita el arma (Spec 006 R3.4): con 2 de salud máxima
-- menos, el bot asalta solo con 2 más de salud y cura antes (medido: juega mejor que con los umbrales
-- fijos o rebajados). Con el revólver (max_hp_mod = 0) no cambian.
local function hp_shift(run)
    return math.max(0, -Health.weapon_mod(run))
end

-- Tope del desplazamiento (Spec 012, trabajo B): con la Trilladora en -9 (D-140) el umbral pasaba a
-- 15 con 10 a 12 de salud máxima, y el bot nunca asaltaba y siempre se curaba. El umbral desplazado
-- no pasa de EVENT_HP_CAP de la salud máxima (redondeado hacia abajo), y nunca baja del umbral base.
-- Con el revólver y la Recortada (-2, salud máxima 17 a 19) no cambia nada.
M.EVENT_HP_CAP = 0.5
function M.event_threshold(run, base)
    local cap = math.max(base, math.floor(Health.max(run) * M.EVENT_HP_CAP))
    return math.min(base + hp_shift(run), cap)
end

function decide.diligencia(run, ev)
    local b = run.bandolier
    if run.hp > M.event_threshold(run, M.ROB_ABOVE) then
        local over = math.max(0, b:size() + #ev.offer - b.max)
        return { rob = true, discards = worst_positions(b:list(), over) }
    end
    local id, discard = M.pick_reward(ev.offer, b)
    if not id then return nil end
    for k, o in ipairs(ev.offer) do
        if o == id then return { take = k, discard = discard } end
    end
end

-- Saloon: cura con salud < HEAL_BELOW; si no, +1 a su bala más valiosa que lo admita (si puede pagar).
function decide.saloon(run, ev, cfg)
    if run.hp < M.event_threshold(run, M.HEAL_BELOW) then return { heal = true } end
    if run.hp - cfg.cost < 1 then return nil end
    local banned = {}
    for _, id in ipairs(cfg.no_bonus) do banned[id] = true end
    local best, bv = nil, -1
    for pos, id in ipairs(run.bandolier:list()) do
        if not banned[id] and M.value(id) > bv then best, bv = pos, M.value(id) end
    end
    if not best then return nil end
    return { bonus = best } -- posición de la cartuchera (Spec 016 R3.2)
end

-- Enterrador: con más de BURY_ABOVE balas quita la peor.
function decide.enterrador(run, ev, cfg)
    local b = run.bandolier
    if b:size() <= M.BURY_ABOVE or b:size() <= cfg.min then return nil end
    return { remove = worst_positions(b:list(), 1)[1] }
end

-- Armero (Spec 015 R13, provisional): mejora la primera bala de `order` que aún no tiene si lleva
-- ARMERO_MIN_COPIES o más en la cartuchera, y la paga con la peor bala que no sea fija si no vale más
-- que la mejorada (nunca con salud máxima). Si no, pasa.
M.ARMERO_MIN_COPIES = 4
function decide.armero(run, ev, cfg)
    local b = run.bandolier
    if b:size() <= cfg.min_size then return nil end
    local list = b:list()
    for _, id in ipairs(cfg.order) do
        if not run.upgrades[id] and b:count(id) >= M.ARMERO_MIN_COPIES then
            local pos = worst_positions(list, 1)[1]
            if pos and M.value(list[pos]) <= M.value(id) then
                return { upgrade = id, pay_bullet = pos }
            end
            return nil
        end
    end
    return nil
end
-- Decide en el evento sin tocar la partida (fase "event"). Devuelve la elección o nil para pasar.
function M.event_choice(run)
    local ev = run:event_info()
    return decide[ev.id](run, ev, EventData[ev.id])
end

-- Balas de la oferta de un evento que la elección mete en la cartuchera (Spec 014 R4.8): las de cada
-- cambio del Vendedor, la elegida de la Diligencia o todas si asalta. choice nil (pasar): ninguna.
function M.event_picks(ev, choice)
    local out = {}
    if not choice or not ev.offer then return out end
    if choice.swaps then
        for _, s in ipairs(choice.swaps) do out[#out + 1] = ev.offer[s.take] end
    elseif choice.rob then
        for _, id in ipairs(ev.offer) do out[#out + 1] = id end
    elseif choice.take then
        out[1] = ev.offer[choice.take]
    end
    return out
end

-- Elige en el evento (si lo hay); la partida queda en fase "reward".
function M.choose_event(run)
    if run.phase ~= "event" then return end
    local choice = M.event_choice(run)
    if choice then
        assert(run:choose_event(choice))
    else
        run:skip_event()
    end
end

-- Bot aleatorio (comparación del riesgo de la tarea 8): mismas reglas, decisiones al azar con su
-- propio generador `rng` (no toca el de la partida ni el del duelo).
local R = {}
M.random = R

-- Carga al azar: baraja la cartuchera y mete las primeras `capacity`.
function R.load(bandolier, capacity, rng)
    local list = bandolier:list()
    for i = #list, 2, -1 do
        local j = rng:random(i)
        list[i], list[j] = list[j], list[i]
    end
    local out = {}
    for slot = 1, capacity do out[slot] = list[slot] or false end
    return out
end

local function place_all(lo, want)
    for slot = 1, lo:size() do lo:clear(slot) end
    for slot = 1, lo:size() do
        if want[slot] then assert(lo:place(slot, want[slot]), "carga aleatoria no válida") end
    end
end

-- Un paso del jugador al azar: Tahúr elige al azar; recarga solo si es obligatorio; gira la mitad
-- de las veces que puede; dispara.
function R.player_step(duel, rng)
    local events = {}
    local function add(list) for _, e in ipairs(list) do events[#events + 1] = e end end
    local function choose()
        if duel:can_choose_spin() then add(duel:player_choose_spin(rng:random(2))) end
    end
    if duel:can_pay_incident() then -- suceso (Spec 012 R2.8): al azar
        return duel:player_pay_incident(rng:random(2) == 1 and "bullet" or "penalty")
    end
    choose()
    if duel.phase ~= "player" then return events end
    -- Turno caliente (Spec 013): espera o, si puede, recarga al azar (misma probabilidad).
    if duel:can_wait() and not (duel:can_reload() and rng:random(2) == 1) then
        return duel:player_wait()
    end
    -- Palanca (Spec 013 R4.9): la mitad de las veces que puede.
    if duel:can_lever() and rng:random(2) == 1 then add(duel:player_lever()) end
    -- Corte de El Tahúr (Spec 015 R4.2): la mitad de las veces que puede, en una dirección al azar.
    if duel:can_cut() and rng:random(2) == 1 then
        local dir = rng:random(2) == 1 and 1 or -1
        if duel:can_cut(dir) then add(duel:player_cut(dir)) end
    end
    if duel:must_reload() or duel:can_wait() then
        local lo = duel:player_reload_start()
        place_all(lo, R.load(duel.player.bandolier, lo:size(), rng))
        add(assert(duel:player_reload_close(lo)))
        choose()
        return events
    end
    if duel:can_spin() and rng:random(2) == 1 then
        add(spin(duel))
        choose()
        if duel:is_over() then return events end
    end
    add(duel:player_fire(duel:can_fire_all() and rng:random(duel:max_shots()) or nil))
    return events
end

-- Recompensa al azar: una de las ofertas o pasar (misma probabilidad); llena, sale una al azar.
function R.choose_reward(run, rng)
    local opts = run:reward_options()
    local k = rng:random(#opts + 1)
    if k > #opts then return run:skip_reward() end
    local free = run.bandolier:free_positions()
    local discard = run.bandolier:is_full() and free[rng:random(#free)] or nil
    run:choose_reward(opts[k], discard)
end

-- Evento al azar: la mitad de las veces pasa; si no, una opción válida al azar.
function R.choose_event(run, rng)
    if run.phase ~= "event" then return end
    if rng:random(2) == 1 then return run:skip_event() end
    local ev, b = run:event_info(), run.bandolier
    local free = b:free_positions() -- D-123: las fijas no se cambian ni se descartan
    if #free == 0 and (ev.id == "vendedor" or ev.id == "diligencia") then return run:skip_event() end
    local choice
    if ev.id == "vendedor" then
        choice = { swaps = { { give = free[rng:random(#free)], take = rng:random(#ev.offer) } } }
    elseif ev.id == "diligencia" then
        if rng:random(2) == 1 then
            local over = math.max(0, b:size() + #ev.offer - b.max)
            local pos = {}
            for i, p in ipairs(free) do pos[i] = p end
            for i = 1, over do
                local j = i + rng:random(#pos - i + 1) - 1
                pos[i], pos[j] = pos[j], pos[i]
            end
            choice = { rob = true, discards = { unpack(pos, 1, over) } }
        else
            choice = { take = rng:random(#ev.offer), discard = b:is_full() and free[rng:random(#free)] or nil }
        end
    elseif ev.id == "saloon" then
        local list = b:list()
        choice = rng:random(2) == 1 and { heal = true } or { bonus = rng:random(#list) }
    elseif ev.id == "armero" then
        local order = EventData.armero.order
        choice = { upgrade = order[rng:random(#order)] }
        if rng:random(2) == 1 then choice.pay_hp = true else choice.pay_bullet = rng:random(b:size()) end
    else
        choice = { remove = rng:random(b:size()) }
    end
    if not run:choose_event(choice) then run:skip_event() end -- no válida (p. ej. sin salud): pasa
end

-- Elige la recompensa para la cartuchera; la partida queda en fase "load".
function M.choose_reward(run)
    local id, discard = M.pick_reward(run:reward_options(), run.bandolier, M.run_context(run, run.next_opponent, true))
    if id then
        run:choose_reward(id, discard)
    else
        run:skip_reward()
    end
end

-- Carga del bot (R3.1): las mejores balas de la cartuchera, de más a menos valor en las
-- recámaras (empates en el orden de la cartuchera). Así la mejor queda en la recámara 1,
-- la que El Chico dispara dos veces. Si hay menos balas que recámaras, el resto queda vacío.
-- capacity: recámaras del arma (por defecto, las del arma por defecto).
-- Devuelve una lista de `capacity` (false = vacía). No modifica la cartuchera.
-- per: recámaras por disparo del arma (shots_per_fire, por defecto 1); start: ver más abajo.
-- circular (por defecto true, como Cylinder.new): si el tambor da la vuelta (para las parejas).
-- Parejas de combo (Spec 012 R3, src/data/combos.lua), en el orden de disparo de la carga:
-- - Con las dos balas de un combo de vecina (Fuego y Dinamita, Lazo y Punta hueca), la vecina se
--   mueve justo antes de su bala; cada vecina sirve a una sola bala.
-- - Salto de plata: si sobran recámaras, una Plata pasa a ser la última bala, delante de un hueco.
-- - En un tambor circular, si la pareja queda la primera y la segunda en disparar, la vecina pasa a
--   la última (que va justo antes de la primera): la mejor sigue disparando primero.
-- weapon (opcional, Spec 013 R3.8): solo las parejas de los combos que valen con ese arma.
local function pair_up(seq, capacity, weapon)
    for _, id in ipairs(Combos.list(weapon)) do
        local c = Combos.spec(id, weapon)
        if c.neighbor and c.side == "before" then
            local i = 1
            while i <= #seq do
                if seq[i] == c.bullet and seq[i - 1] ~= c.neighbor then
                    local j
                    for k = 1, #seq do
                        if seq[k] == c.neighbor and seq[k + 1] ~= c.bullet then j = k break end
                    end
                    if not j then break end
                    table.remove(seq, j)
                    if j < i then i = i - 1 end
                    table.insert(seq, i, c.neighbor)
                    i = i + 1
                end
                i = i + 1
            end
        elseif c.hollow and c.side == "after" and #seq < capacity and seq[#seq] ~= c.bullet then
            for k = #seq, 1, -1 do
                if seq[k] == c.bullet then
                    table.insert(seq, table.remove(seq, k))
                    break
                end
            end
        end
    end
end

-- seq: lista de `capacity` en orden de disparo (false = vacía) de un tambor circular. Si empieza por
-- una pareja de vecina, la vecina pasa al final (justo antes de la primera).
local function wrap_pair(seq, weapon)
    if #seq <= 2 then return end
    for _, id in ipairs(Combos.list(weapon)) do
        local c = Combos.spec(id, weapon)
        if c.neighbor and seq[1] == c.neighbor and seq[2] == c.bullet then
            table.insert(seq, table.remove(seq, 1))
            return
        end
    end
end

-- Cuenta atrás (Spec 013 R3.8): con un combo propio de posición "last_loaded" (Carabina), la última
-- de esas balas de seq pasa a ser la última bala de la carga; si lleva delante la vecina de su
-- pareja (Fuego para la Dinamita), las dos se mueven juntas.
local function last_loaded_up(seq, weapon)
    for _, id in ipairs(Combos.list(weapon)) do
        local c = Combos.spec(id, weapon)
        if c.position == "last_loaded" then
            local k
            for i = #seq, 1, -1 do
                if seq[i] == c.bullet then k = i break end
            end
            if k and k < #seq then
                local moved = { table.remove(seq, k) }
                local before = seq[k - 1]
                for _, pid in ipairs(Combos.list(weapon)) do
                    local p = Combos.spec(pid, weapon)
                    if before and p.bullet == c.bullet and p.neighbor == before and p.side == "before" then
                        table.insert(moved, 1, table.remove(seq, k - 1))
                        break
                    end
                end
                for _, b in ipairs(moved) do seq[#seq + 1] = b end
            end
        end
    end
end

-- Spec 016 R6.3: con un arma no circular la bala de la recarga gratis (el Cierre) va en la última
-- recámara cargada, para que su recarga salga; si hay una Dinamita en la carga y un combo que la
-- hace estallar al recargar con esa bala justo detrás (Traca), la Dinamita va justo antes. Una
-- Dinamita con su pareja delante (Mecha corta) no se separa de ella.
local function free_reload_last(seq, weapon)
    local closer = Effects.bullet_with("free_reload_if_last")
    if not closer then return end
    local k
    for i = 1, #seq do if seq[i] == closer then k = i break end end
    if not k then return end
    table.remove(seq, k)
    local pre
    for _, id in ipairs(Combos.list(weapon)) do
        local c = Combos.spec(id, weapon)
        if c.effect == "on_reload" and c.neighbor == closer and c.side == "after" then pre = c.bullet break end
    end
    if pre then
        for i = #seq, 1, -1 do
            if seq[i] == pre then
                local paired = false
                for _, id in ipairs(Combos.list(weapon)) do
                    local c = Combos.spec(id, weapon)
                    if c.bullet == pre and c.neighbor and c.side == "before" and seq[i - 1] == c.neighbor then paired = true end
                end
                if not paired then
                    local moved = table.remove(seq, i)
                    seq[#seq + 1] = moved
                end
                break
            end
        end
    end
    seq[#seq + 1] = closer
end

-- Daño que hace la bala id por su cuenta (damage por impactos, mecha, quemadura); 0 si no hace.
local function harm(id)
    local d, f, b = Effects.find(id, "damage"), Effects.find(id, "fuse"), Effects.find(id, "burn")
    local n = 0
    if d and d.amount > 0 then n = n + d.amount * (d.hits or 1) end
    if f then n = n + f.amount end
    if b then n = n + b.amount * b.turns end
    return n
end

-- Spec 015 R3.2 (a): la carga lleva al menos una bala que hace daño, mecha o quemadura (con 6
-- Whisky el duelo no termina). out: carga elegida (las capacity mejores, de más a menos valor);
-- idx: posiciones de list ordenadas por valor. Si ninguna cargada hace daño, la de menor valor
-- cargada se cambia por la de más daño de la cartuchera (empate: la de más valor). Sin ninguna,
-- se queda como está.
local function harmful_load(out, list, idx, capacity)
    local last = 0
    for slot = 1, capacity do
        if out[slot] then
            if harm(out[slot]) > 0 then return end
            last = slot
        end
    end
    if last == 0 then return end
    local best, best_harm = nil, 0
    for k = capacity + 1, #idx do
        local id = list[idx[k]]
        local h = harm(id)
        if h > best_harm then best, best_harm = id, h end
    end
    if best then out[last] = best end
end

-- weapon (opcional, id o tabla de src/data/weapons.lua): arma del bot, para juntar solo las parejas
-- de los combos que valen con ella y poner la Dinamita de la Cuenta atrás (Spec 013 R3.8).
-- ctx (opcional, M.context o M.run_context; Spec 018 R5): valora la Esquiva, el Whisky y el Lazo
-- según la situación. Sin él, la carga de siempre (el rival del modo Al azar carga así).
function M.load(bandolier, character, capacity, per, start, circular, weapon, ctx)
    local _ = character -- la regla vale igual para todos; con El Chico importa la recámara 1
    capacity = capacity or Weapons[Weapons.default].capacity
    local list = bandolier:list()
    local idx = {}
    if ctx then
        -- De una en una, la que más vale con lo ya elegido (la segunda Esquiva o Lazo vale menos).
        local left, taken = {}, {}
        -- Reservar el último hueco para la protección al recargar si el
        -- adversario amenaza con matar y dos Plomos no pueden rematarlo.
        local guard
        if ctx.foe_hp and ctx.hp <= ctx.hit and ctx.foe_hp > capacity * Effects.find("plomo", "damage").amount then
            local own = ComboData.own[Combos.weapon_id(weapon)]
            local spec = own and Combos.spec(own, weapon)
            if spec and spec.effect == "shield_on_reload" then guard = spec.bullet end
        end
        for i = 1, #list do left[i] = true end
        for k = 1, #list do
            local best, best_value
            for i = 1, #list do
                if left[i] then
                    local v = ctx_value(ctx, list[i], weapon, taken)
                    if k == capacity and list[i] == guard and not taken[guard] then v = BotData.reload_guard end
                    if not best or v > best_value then best, best_value = i, v end
                end
            end
            idx[k], left[best] = best, nil
            taken[list[best]] = (taken[list[best]] or 0) + 1
        end
    else
        local w = type(weapon) == "string" and Weapons[weapon] or weapon
        local protect = false
        for i = 1, #list do
            idx[i] = i
            if w and w.independent_barrels and delayed(list[i]) then protect = true end
        end
        local function score(id)
            if protect and id == "esquiva" then return BotData.delayed_dodge.load end
            return M.value(id, weapon)
        end
        table.sort(idx, function(a, b)
            local va, vb = score(list[a]), score(list[b])
            if va ~= vb then return va > vb end
            return a < b
        end)
    end
    local out = {}
    for slot = 1, capacity do
        local i = idx[slot]
        out[slot] = i and list[i] or false
    end
    harmful_load(out, list, idx, capacity)
    per = per or 1
    if per <= 1 then
        local seq = {}
        for slot = 1, capacity do if out[slot] then seq[#seq + 1] = out[slot] end end
        pair_up(seq, capacity, weapon)
        if circular == false then last_loaded_up(seq, weapon); free_reload_last(seq, weapon) end
        for slot = 1, capacity do out[slot] = seq[slot] or false end
        if circular ~= false then wrap_pair(out, weapon) end
        return out
    end
    -- Spec 006 R3.4: con varias recámaras por disparo, las balas cargadas se reparten entre las
    -- ráfagas que hacen falta para dispararlas (la mejor de cada ráfaga primero), en vez de juntar
    -- las mejores en la primera y las flojas (Fogueo) en la última.
    -- Posición i (1 = la que dispara primero): ráfaga ceil(i/per). Primero la primera recámara de
    -- cada ráfaga, luego la segunda, etc. start: recámara por la que empieza a disparar (tras una
    -- recarga sin giro el puntero de un tambor circular no vuelve a la 1).
    local live = {}
    for slot = 1, capacity do if out[slot] then live[#live + 1] = out[slot] end end
    local n, volleys = #live, math.ceil(#live / per)
    local spread, k = {}, 1
    for j = 0, per - 1 do
        for v = 1, volleys do
            local pos = (v - 1) * per + j + 1
            if pos <= n then spread[pos] = live[k]; k = k + 1 end
        end
    end
    pair_up(spread, capacity, weapon)
    local seq = {}
    for i = 1, capacity do seq[i] = spread[i] or false end
    if circular ~= false then wrap_pair(seq, weapon) end
    start = start or 1
    for i = 1, capacity do out[(start - 1 + i - 1) % capacity + 1] = seq[i] end
    return out
end

-- Pone la carga del bot en la partida (fase "load") y cierra. Devuelve los eventos del duelo.
-- La carga no cambia con la condición (Mediodía y Emboscada tampoco). rng: carga al azar.
function M.load_and_spin(run, rng)
    local lo = run:loadout()
    local n = lo:size()
    local want = rng and M.random.load(run.bandolier, n, rng) or M.load(run.bandolier, run.character, n, run.weapon.shots_per_fire, nil, run.weapon.circular, run.weapon, M.run_context(run))
    for slot = 1, n do lo:clear(slot) end
    for slot = 1, n do
        if want[slot] then
            assert(lo:place(slot, want[slot]), "carga del bot no válida")
        end
    end
    local events, why = run:close_and_spin()
    assert(events, why)
    return events
end

-- Reto que elige el bot en La Horca (Spec 007 R4.3): las mesas de Matchmaking.pick para su racha
-- y, entre ellas, una al azar con rng (2 tiradas de Matchmaking más 1 por foto, y 1 para elegir).
-- sorted: fotos ordenadas por racha descendente.
function M.pick_challenge(sorted, streak, rng)
    local tables = Matchmaking.pick(sorted, streak, rng)
    return tables[rng:random(#tables)]
end

-- Juega una partida entera. Devuelve estadísticas:
-- { result, duels_won, duels, player_turns, damage_dealt, damage_taken, reloads, max_shot, max_shot_bullet }
-- result: siempre "lost" (la racha acaba en la primera derrota). duels_won: la racha. duels: duelos jugados. reloads: recargas del jugador. max_shot: mayor daño al rival en un solo
-- disparo del jugador (todos los impactos desde su evento "fire" hasta el siguiente "fire" o "turn",
-- sin quemaduras ni mechas), y la bala que lo hizo.
-- random: true = bot aleatorio (M.random), con su propio generador de semilla `seed`.
-- weapon_id: arma de la partida (por defecto, Weapons.default).
--
-- photos (opcional, Spec 007 R4.6 a R4.8): racha de retos PvP contra esas fotos (los pistoleros
-- del pueblo en la simulación). El bot elige cada reto con M.pick_challenge y un generador propio
-- (semilla `seed`, aparte del de la partida); los Most Wanted son Matchmaking.wall de las fotos.
-- Las estadísticas añaden wanted_fought y wanted_won (retos a Most Wanted y cuántos ganó).
-- max_streak (opcional): la partida se corta al llegar a esa racha (stats.capped = true y
-- result = nil). Contra fotos fijas, sin salud escalada, una racha puede no acabar nunca.
function M.play_run(character_id, seed, random, weapon_id, photos, max_streak)
    local pick_rng, sorted, most
    local extra
    if photos then
        pick_rng = Rng.new(seed + 1)
        sorted = Matchmaking.by_streak(photos)
        most = {}
        for _, p in ipairs(Matchmaking.wall(sorted)) do most[p] = true end
        local first = M.pick_challenge(sorted, 0, pick_rng)
        extra = { photo = first, most_wanted = most[first] }
    end
    local run = photos and Run.new(character_id, weapon_id or Weapons.default, seed, "pvp", extra)
        or Run.new(character_id, weapon_id or Weapons.default, seed)
    local rng = random and Rng.new(seed) or nil
    local events = M.load_and_spin(run, rng)
    -- Spec 012 R6.1 (informe de --sim), todo contado con los eventos:
    --   incidents = { warned, by = { [id] = { warned, player = { bullet, penalty }, rival = {...},
    --     hp_lost = { player, rival } } }, state = { warned, player = {...}, rival = {...} } }
    --     state se cuenta con d.incident al acabar cada duelo (avisos y pagos), para cuadrar.
    --   combos = { [id] = { player, rival } } activaciones; bullets[id].shots_combo y damage_combo:
    --     disparos del jugador que activaron un combo y su daño (con la mecha de esa Dinamita).
    --   holds: cierres sin girar del jugador. live1_reloads: recargas del jugador con 1 bala viva.
    --   free_reloads: recargas del jugador con free = true (Cierre). effects = { ["bala/efecto"] = n }
    --     de los bullet_effect del jugador (sin los free_reload con already, que no añaden nada).
    local inc0 = function() return { bullet = 0, penalty = 0 } end
    local stats = { result = nil, duels_won = 0, duels = 1, player_turns = 0, damage_dealt = 0, damage_taken = 0,
        reloads = 0, max_shot = 0, max_shot_bullet = nil, wanted_fought = 0, wanted_won = 0,
        bullets = {}, -- por bala: shots (disparos), damage (al rival), offered y picked (ofertas)
        incidents = { warned = 0, by = {}, state = { warned = 0, player = inc0(), rival = inc0() } },
        combos = {}, holds = 0, live1_reloads = 0, free_reloads = 0, effects = {},
        -- Spec 013 (informe de --sim): hot = turnos calientes del jugador (veces que se calentó),
        -- waits y hot_reloads (lo que hizo en ellos), levers (palancas), spins (giros voluntarios,
        -- ver spin), combos_by = { player|rival = { [arma] = { [combo] = n } } } por arma de cada
        -- lado, rival_duels = { [arma] = duelos } y after_boss = { n, hp, max } (salud al empezar
        -- el duelo que sigue a un jefe).
        hot = 0, waits = 0, hot_reloads = 0, levers = 0,
        spins = { n = 0, same_slot = 0, exp_slot = 0, var_slot = 0, same_bullet = 0, exp_bullet = 0, var_bullet = 0 },
        combos_by = { player = {}, rival = {} }, rival_duels = {}, after_boss = { n = 0, hp = 0, max = 0 },
        -- Spec 014 (informe de --sim): offers = pantallas con balas ofrecidas (recompensa, Vendedor y\n        -- Diligencia) con el bot (no el aleatorio);
        -- impacts = impactos de bala del jugador que dan (sin esquivar), impact_damage su daño bruto
        -- (daño + absorbido), impact_modded los que llevan modificador del arma e impact_weapon la
        -- suma de ese modificador; el reparto de los turnos del jugador por su primera acción:
        -- fire_turns (disparo), waits (arriba), reload_hot (recarga voluntaria en caliente),
        -- reload_forced (obligatoria), reload_forced_hot (de ellas, en caliente) y reload_cold
        -- (voluntaria en frío); la recarga gratis del Cierre (free) no cuenta como primera acción.
        offers = 0, impacts = 0, impact_damage = 0, impact_modded = 0, impact_weapon = 0,
        fire_turns = 0, reload_hot = 0, reload_forced = 0, reload_forced_hot = 0, reload_cold = 0 }
    local pw = Combos.weapon_id(run.weapon) or "?"
    local rw -- arma del rival del duelo en curso
    local function new_duel()
        rw = Combos.weapon_id(run.duel.rival_weapon) or "?"
        stats.rival_duels[rw] = (stats.rival_duels[rw] or 0) + 1
    end
    new_duel()
    for _, id in ipairs(Incidents.list) do
        stats.incidents.by[id] = { warned = 0, player = inc0(), rival = inc0(), hp_lost = { player = 0, rival = 0 } }
    end
    for _, id in ipairs(Combos.all()) do stats.combos[id] = { player = 0, rival = 0 } end
    local function per(id)
        local b = stats.bullets[id]
        if not b then
            b = { shots = 0, damage = 0, offered = 0, picked = 0, shots_combo = 0, damage_combo = 0 }
            stats.bullets[id] = b
        end
        return b
    end
    local shot, shot_bullet, shot_combo = nil, nil, false
    local turn_kind = nil -- primera acción del turno propio en curso (reparto de turnos de la Spec 014)
    local function first_action(kind) -- cuenta el turno una vez, por su primera acción
        if turn_kind then return end
        turn_kind = kind
        if stats[kind] then stats[kind] = stats[kind] + 1 end
    end
    -- Mechas del jugador ({ turns, combo }) que copian la cuenta del duelo, para saber si la que
    -- estalla vino de un combo; due: las que estallan en este turno, en orden. rival_burn: bala de
    -- la quemadura actual del rival (la última la renueva; la de un suceso no es de ninguna bala).
    local fuses, due, rival_burn = {}, {}, nil
    local function count(list)
        for _, e in ipairs(list) do
            if e.type == "turn" and e.who == "player" then
                stats.player_turns = stats.player_turns + 1
                turn_kind = nil
                local left = {}
                due = {}
                for _, f in ipairs(fuses) do
                    f.turns = f.turns - 1
                    if f.turns <= 0 then due[#due + 1] = f else left[#left + 1] = f end
                end
                fuses = left
            end
            if e.type == "reload" and e.who == "player" then
                stats.reloads = stats.reloads + 1
                if e.live_left == 1 then stats.live1_reloads = stats.live1_reloads + 1 end
                if e.free then stats.free_reloads = stats.free_reloads + 1
                elseif e.forced then
                    if not turn_kind and e.hot then stats.reload_forced_hot = stats.reload_forced_hot + 1 end
                    first_action("reload_forced")
                elseif e.hot then first_action("reload_hot")
                else first_action("reload_cold") end
            end
            if e.type == "fire" and e.who == "player" then first_action("fire_turns") end
            if e.type == "wait" and e.who == "player" then first_action("waits_turn") end
            if e.type == "fire" or e.type == "turn" then
                shot = (e.type == "fire" and e.who == "player") and 0 or nil
                shot_bullet = e.bullet
                shot_combo = false
                if shot and e.bullet then per(e.bullet).shots = per(e.bullet).shots + 1 end
            end
            if e.type == "hot" and e.who == "player" then stats.hot = stats.hot + 1 end
            if e.type == "wait" and e.who == "player" then stats.waits = stats.waits + 1 end
            if e.type == "reload" and e.who == "player" and e.hot then stats.hot_reloads = stats.hot_reloads + 1 end
            if e.type == "lever" and e.who == "player" then stats.levers = stats.levers + 1 end
            if e.type == "combo" then
                local c = stats.combos[e.combo]
                c[e.who] = c[e.who] + 1
                local w = e.who == "player" and pw or rw
                local by = stats.combos_by[e.who]
                by[w] = by[w] or {}
                by[w][e.combo] = (by[w][e.combo] or 0) + 1
                -- El doble de El Chico puede activar dos veces en un disparo: cuenta una aparición.
                if e.who == "player" and shot and shot_bullet and not shot_combo then
                    per(shot_bullet).shots_combo = per(shot_bullet).shots_combo + 1
                end
                if e.who == "player" and shot then shot_combo = true end
            end
            if e.type == "fuse" and e.target == "rival" and not e.capped then
                fuses[#fuses + 1] = { turns = e.turns, combo = shot_combo, countdown = e.countdown }
            end
            if e.type == "burn" and e.target == "rival" then
                rival_burn = (not e.incident) and (e.bullet or "fuego") or nil
            end
            if e.type == "spin" and e.who == "player" and e.held and not e.free then stats.holds = stats.holds + 1 end
            if e.type == "bullet_effect" and e.who == "player" and not e.already then
                local k = e.bullet .. "/" .. e.effect
                stats.effects[k] = (stats.effects[k] or 0) + 1
            end
            if e.type == "incident_warn" then
                stats.incidents.warned = stats.incidents.warned + 1
                stats.incidents.by[e.id].warned = stats.incidents.by[e.id].warned + 1
            end
            if e.type == "incident_pay" then
                local b = stats.incidents.by[e.id]
                b[e.who][e.method] = b[e.who][e.method] + 1
                if e.method == "penalty" and Incidents[e.id].penalty.hp then
                    b.hp_lost[e.who] = b.hp_lost[e.who] + e.amount
                end
            end
            if e.type == "damage" then
                if e.target == "rival" then
                    stats.damage_dealt = stats.damage_dealt + e.amount
                    -- Daño por bala: la del disparo; la mecha es de la Dinamita y la quemadura, de la
                    -- bala que la puso (Fuego o Metralla).
                    local owner = (e.cause == "fuse" and "dinamita") or (e.cause == "burn" and rival_burn)
                        or (not e.cause and shot and shot_bullet) or nil
                    if shot and not e.cause and not e.dodged then
                        stats.impacts = stats.impacts + 1
                        stats.impact_damage = stats.impact_damage + e.amount + (e.absorbed or 0)
                        if e.parts and e.parts.weapon then
                            stats.impact_modded = stats.impact_modded + 1
                            stats.impact_weapon = stats.impact_weapon + e.parts.weapon
                        end
                    end
                    local combo = (not e.cause and shot and shot_combo) or false
                    if e.cause == "fuse" and e.combo and ComboData[e.combo] and ComboData[e.combo].effect == "on_reload" then
                        -- Cuenta atrás (Spec 013 R3.5): estalla al recargar, fuera de su cuenta.
                        local f
                        for k, x in ipairs(fuses) do
                            if x.countdown then f = table.remove(fuses, k) break end
                        end
                        combo = f and f.combo or false
                    elseif e.cause == "fuse" then
                        local f = table.remove(due, 1)
                        combo = f and f.combo or false
                    end
                    if owner then
                        per(owner).damage = per(owner).damage + e.amount
                        if combo then per(owner).damage_combo = per(owner).damage_combo + e.amount end
                    end
                    if shot and not e.cause then
                        shot = shot + e.amount
                        if shot > stats.max_shot then stats.max_shot, stats.max_shot_bullet = shot, shot_bullet end
                    end
                else
                    stats.damage_taken = stats.damage_taken + e.amount
                end
            end
        end
    end
    -- Avisos y pagos según el estado del duelo al acabar (para cuadrar con los eventos).
    local function count_state(d)
        local inc = d.incident
        if not (inc and inc.due) then return end
        local st = stats.incidents.state
        st.warned = st.warned + 1
        for _, side in ipairs({ "player", "rival" }) do
            local m = inc.paid[side]
            if m then st[side][m] = st[side][m] + 1 end
        end
    end
    count(events)
    spin_probe = stats.spins
    local guard = 0
    while run.phase ~= "over" do
        if max_streak and run.streak >= max_streak then -- tope de la simulación PvP
            stats.capped = true
            break
        end
        guard = guard + 1
        if guard > 1000 then error("la partida del bot no termina") end
        local duel = run.duel
        count(M.play_duel(duel, rng, { character = character_id, weapon = run.weapon_id,
            rival = run.rival_id, seed = seed }))
        count_state(duel)
        if duel.tiebreak then stats.tiebreaks = (stats.tiebreaks or 0) + 1 end
        -- play_duel devuelve eventos de las acciones; los de Duel.new ya se contaron.
        local wanted = run.opponent.most_wanted
        local boss = run.opponent.boss
        run:finish_duel()
        if wanted then
            stats.wanted_fought = stats.wanted_fought + 1
            if run.phase ~= "over" then stats.wanted_won = stats.wanted_won + 1 end
        end
        if rng then M.random.choose_event(run, rng) else
            if run.phase == "event" then -- Vendedor y Diligencia también ofrecen balas (R4.8)
                local ev = run:event_info()
                if ev.offer then
                    local picks = M.event_picks(ev, M.event_choice(run))
                    stats.offers = stats.offers + 1
                    for _, id in ipairs(ev.offer) do per(id).offered = per(id).offered + 1 end
                    for _, id in ipairs(picks) do per(id).picked = per(id).picked + 1 end
                end
            end
            M.choose_event(run)
        end
        if run.phase == "reward" then
            if rng then M.random.choose_reward(run, rng) else
                local opts = run:reward_options()
                stats.offers = stats.offers + 1
                for _, id in ipairs(opts) do per(id).offered = per(id).offered + 1 end
                local pick = M.pick_reward(opts, run.bandolier, M.run_context(run, run.next_opponent, true))
                if pick then per(pick).picked = per(pick).picked + 1 end
                M.choose_reward(run)
            end
            if run.phase == "challenge" then
                local photo = M.pick_challenge(sorted, run.streak, pick_rng)
                run:challenge(photo, most[photo])
            end
            stats.duels = stats.duels + 1
            fuses, due, rival_burn = {}, {}, nil -- duelo nuevo: sin mechas ni quemaduras
            local loaded = M.load_and_spin(run, rng)
            new_duel()
            if boss then
                local a, pl = stats.after_boss, run.duel.player
                a.n, a.hp, a.max = a.n + 1, a.hp + pl.hp, a.max + pl.max_hp
            end
            count(loaded)
        end
    end
    spin_probe = nil
    -- La racha no tiene fin fijo (Spec 004 R1.1): la partida siempre acaba en derrota.
    stats.duels_won = run.streak
    stats.result = run.result
    return stats, run -- la partida, con su registro (run.start, run.actions; Spec 011 R1.2)
end

return M
