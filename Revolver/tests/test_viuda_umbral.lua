-- Spec 012 R1: La Viuda recarga obligatoria y gratis con forced_reload_at balas vivas o menos
-- (tope capacidad - 2 del arma). Datos reales de src/data/characters.lua.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local Weapons = require("src.data.weapons")

local S = {}

local function dummy(capacity)
    local b = {}
    for i = 1, capacity or 6 do b[i] = false end
    return { name = "R", hp = 50, bullets = b }
end

local function viuda(bullets, weapon)
    local c = Characters.viuda
    local def = { name = c.name, hp = c.hp, trait = c.trait, forced_reload_at = c.forced_reload_at,
        bullets = bullets or c.bullets, bandolier = bullets and nil or c.bandolier }
    local d = Duel.new(def, dummy(), 1, weapon)
    d.player.cylinder.pointer = 1
    return d
end

-- Deja `n` balas vivas gastando las primeras recámaras cargadas.
local function leave_live(cyl, n)
    local live = cyl:live_count()
    for i = 1, cyl:size() do
        if live <= n then return end
        if cyl:spend(i) then live = live - 1 end
    end
end

local function serial(v)
    if type(v) ~= "table" then return tostring(v) end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local out = {}
    for _, k in ipairs(keys) do
        local val = v[k]
        if val == nil then val = v[tonumber(k)] end
        out[#out + 1] = k .. "=" .. serial(val)
    end
    return "{" .. table.concat(out, ",") .. "}"
end

function S.test_datos_del_umbral()
    t.eq(Characters.viuda.forced_reload_at, 1)
    t.eq(Characters.viuda.trait_text, "Recarga gratis con 1 bala o ninguna, sin girar; nunca por voluntad")
    t.eq(Characters.viuda.trait.hold, true, "Spec 015 R5.2: cierra sin girar")
    t.eq(Characters.chico.forced_reload_at, nil, "solo La Viuda lleva el campo")
end

function S.test_con_una_bala_viva_es_obligatoria_y_no_cuesta_el_turno()
    local d = viuda()
    leave_live(d.player.cylinder, 1)
    t.eq(d.player.cylinder:live_count(), 1)
    t.truthy(d:must_reload() and d:can_reload(), "recarga obligatoria")
    t.truthy(not d:can_fire() and not d:can_spin(), "no puede disparar ni girar")
    local turn, spins = d.turn, d.spins_left
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].type, "reload"); t.eq(ev[1].forced, true); t.eq(ev[1].live_left, 1)
    t.eq(ev[2].type, "spin"); t.eq(ev[2].reload, true)
    t.eq(ev[3].type, "trait"); t.eq(ev[3].trait, "free_forced_reload")
    t.eq(#ev, 3)
    t.eq(d.phase, "player", "sigue su turno"); t.eq(d.turn, turn); t.eq(d.spins_left, spins)
    t.truthy(d:can_fire() and not d:can_reload())
end

-- Spec 015 R5.2 (D-169): con el revólver su recarga gratis cierra sin girar, sin gastar giros ni
-- sacar números del generador, y el puntero queda en la recámara 1.
function S.test_revolver_recarga_gratis_sin_girar()
    for _, live in ipairs({ 1, 0 }) do
        local d = viuda(nil, Weapons.revolver)
        leave_live(d.player.cylinder, live)
        d.player.cylinder.pointer = 4
        local spins = d.spins_left
        local lo = d:player_reload_start()
        t.truthy(d:trait_holds_reload(), "su recarga gratis cierra sin girar")
        t.truthy(not d:can_hold_spin(), "sin botón de pagar el cierre: ya es gratis")
        local state = d.rng:get_state()
        local ev = assert(d:player_reload_close(lo))
        t.eq(ev[2].type, "spin"); t.eq(ev[2].held, true); t.eq(ev[2].free, true); t.eq(ev[2].slot, 1)
        t.eq(d.player.cylinder.pointer, 1, "puntero en la recámara 1")
        t.eq(d.spins_left, spins, "no gasta giros")
        t.eq(d.rng:get_state(), state, "sin tiradas")
        t.eq(d.phase, "player", "sigue su turno")
    end
    -- Pedir además el cierre sin girar no cuesta nada.
    local d = viuda(nil, Weapons.revolver)
    leave_live(d.player.cylinder, 1)
    local spins = d.spins_left
    assert(d:player_reload_close(d:player_reload_start(), { hold = true }))
    t.eq(d.spins_left, spins); t.eq(d.player.cylinder.pointer, 1)
end

-- Sin hold en el rasgo (como antes de la Spec 015) la recarga gira.
function S.test_sin_hold_gira_como_antes()
    local c = Characters.viuda
    local trait = { kind = c.trait.kind, at = c.trait.at }
    local d = Duel.new({ name = c.name, hp = c.hp, trait = trait, bullets = c.bullets, bandolier = c.bandolier },
        dummy(), 1, Weapons.revolver)
    leave_live(d.player.cylinder, 1)
    local lo = d:player_reload_start()
    t.truthy(not d:trait_holds_reload())
    local state = d.rng:get_state()
    local ev = assert(d:player_reload_close(lo))
    t.eq(ev[2].type, "spin"); t.eq(ev[2].held, nil)
    t.truthy(d.rng:get_state() ~= state, "gira con el generador")
end

function S.test_con_cero_balas_no_lleva_live_left()
    local d = viuda()
    leave_live(d.player.cylinder, 0)
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].forced, true); t.eq(ev[1].live_left, nil)
end

function S.test_con_dos_balas_no_puede_recargar()
    local d = viuda()
    leave_live(d.player.cylinder, 2)
    t.truthy(not d:must_reload() and not d:can_reload() and d:can_fire())
    t.truthy(not pcall(function() d:player_reload_start() end), "las reglas la rechazan")
    t.eq(d.phase, "player")
end

function S.test_otros_personajes_con_una_bala_disparan()
    local c = Characters.chico
    local d = Duel.new({ name = c.name, hp = c.hp, trait = c.trait, bullets = c.bullets, bandolier = c.bandolier }, dummy(), 1)
    leave_live(d.player.cylinder, 1)
    t.truthy(not d:must_reload() and d:can_fire())
end

function S.test_recortada_umbral_cero()
    local d = viuda({ "plomo", "plomo" }, Weapons.shotgun)
    t.eq(d:forced_reload_threshold(), 0, "capacidad 2 - 2")
    d.player.cylinder:spend(1)
    t.eq(d.player.cylinder:live_count(), 1)
    t.truthy(not d:must_reload() and d:can_fire() and not d:can_reload())
    d.player.cylinder:spend(2)
    t.truthy(d:must_reload(), "con 0 sigue siendo obligatoria")
end

-- Spec 013 R5 (D-143): con la Carabina el umbral es 0.
function S.test_carabina_con_una_bala_por_delante_dispara()
    local d = viuda({ "plomo", "plomo", false, false, false, false, false, "plomo" }, Weapons.carbine)
    d.player.cylinder.pointer = 3
    t.eq(d:forced_reload_threshold(), 0, "arma no circular")
    t.eq(d.player.cylinder:live_ahead(), 1)
    t.truthy(not d:must_reload() and not d:can_reload(), "no recarga con 1 por delante")
    t.truthy(not pcall(function() d:player_reload_start() end), "las reglas la rechazan")
    t.truthy(d:can_fire())
    local ev = d:player_fire()
    local shot = false
    for _, e in ipairs(ev) do if e.type == "fire" and e.who == "player" then shot = true end end
    t.truthy(shot, "dispara la última bala")
end

function S.test_carabina_sin_balas_por_delante_recarga_gratis()
    local d = viuda({ "plomo", "plomo", false, false, false, false, false, "plomo" }, Weapons.carbine)
    d.player.cylinder.pointer = 3
    d.player.cylinder:spend(8)
    t.eq(d.player.cylinder:live_ahead(), 0)
    t.eq(d.player.cylinder:live_count(), 2, "las 2 de detrás no cuentan")
    t.truthy(d:must_reload() and d:can_reload(), "recarga obligatoria")
    t.eq(d:reload_cost().free, "trait")
    local turn = d.turn
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].type, "reload"); t.eq(ev[1].forced, true); t.eq(ev[1].live_left, nil)
    local trait = false
    for _, e in ipairs(ev) do if e.type == "trait" and e.trait == "free_forced_reload" then trait = true end end
    t.truthy(trait, "recarga gratis por el rasgo")
    t.eq(d.phase, "player", "sigue su turno"); t.eq(d.turn, turn)
    t.eq(d.player.cylinder.pointer, 1)
end

function S.test_revolver_sigue_con_umbral_1()
    local d = viuda(nil, Weapons.revolver)
    t.eq(d:forced_reload_threshold(), Characters.viuda.forced_reload_at)
    leave_live(d.player.cylinder, 1)
    t.truthy(d:must_reload() and d:can_reload() and not d:can_fire())
end

-- Repetición de 200 partidas del bot (los personajes y armas de test_replay) con el umbral de antes
-- (tope capacidad - 2 en todas las armas) y con el de ahora: solo cambian las de La Viuda con Carabina
-- (y con Trilladora, por la Spec 016 tarea 12).
function S.test_200_partidas_iguales_salvo_viuda_con_carabina()
    local Replay = require("src.rules.replay")
    local chars, weapons = Characters.sim_order, Weapons.order
    local new = Duel.forced_reload_threshold
    local function old(self)
        local p = self.player
        return math.min(p.forced_reload_at or 0, math.max(p.cylinder:size() - 2, 0))
    end
    local function play(i, cid, wid)
        local _, run = Bot.play_run(cid, i, i % 4 == 1, wid)
        return serial(Replay.summary(run)) .. "|" .. serial(run.actions)
    end
    local changed, viuda_carbine = 0, 0
    for i = 1, 200 do
        local cid = chars[(i - 1) % #chars + 1]
        local wid = weapons[math.floor((i - 1) / #chars) % #weapons + 1]
        Duel.forced_reload_threshold = old
        local ok_a, a = pcall(play, i, cid, wid)
        Duel.forced_reload_threshold = new
        t.truthy(ok_a, tostring(a))
        local b = play(i, cid, wid)
        if cid == "viuda" and wid == "carbine" then
            viuda_carbine = viuda_carbine + 1
            if a ~= b then changed = changed + 1 end
        elseif cid == "viuda" and wid == "gatling" then
            -- Spec 016 tarea 12: con la Trilladora el umbral sube a 2; esas partidas pueden cambiar.
        else
            t.eq(a, b, string.format("partida %d %s %s igual", i, cid, wid))
        end
    end
    t.truthy(viuda_carbine > 0 and changed > 0, "La Viuda con Carabina cambia")
end

function S.test_la_bala_viva_vuelve_a_la_cartuchera()
    local d = viuda()
    local cyl = d.player.cylinder
    leave_live(cyl, 1)
    local plomo, fogueo = d.player.bandolier:count("plomo"), d.player.bandolier:count("fogueo")
    local lo = d:player_reload_start()
    -- Carga con toda la cartuchera, incluida la bala que seguía viva.
    local full = { "plomo", "plomo", "plomo", "plomo", "fogueo", false }
    assert(d:player_reload_close(full))
    t.eq(d.player.bandolier:count("plomo"), plomo); t.eq(d.player.bandolier:count("fogueo"), fogueo)
    t.eq(cyl:live_count(), 5, "las 5 balas en el tambor")
    t.truthy(lo, "carga editable")
end

function S.test_una_recarga_gratis_por_turno()
    -- Una carga corta deja 1 bala: en el mismo turno puede disparar, no recarga en bucle.
    local d = viuda()
    leave_live(d.player.cylinder, 1)
    d:player_reload_start()
    assert(d:player_reload_close({ "plomo", false, false, false, false, false }))
    t.eq(d.phase, "player")
    t.truthy(not d:must_reload() and d:can_fire() and not d:can_reload())
end

-- Spec 016 tarea 12 (D-193, propuesta 1): con un arma de ráfaga la recarga gratis obligatoria salta también
-- con menos balas vivas que shots_per_fire; con las demás armas, igual que antes.
function S.test_umbral_con_arma_de_rafaga()
    local g = viuda({ "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", false }, Weapons.gatling)
    t.eq(g:forced_reload_threshold(), 2, "Trilladora: 3 por disparo, umbral 2")
    leave_live(g.player.cylinder, 3)
    t.truthy(not g:must_reload() and g:can_fire(), "con 3 balas vivas dispara la ráfaga")
    leave_live(g.player.cylinder, 2)
    t.eq(g:player_live_left(), 2)
    t.truthy(g:must_reload() and not g:can_fire(), "2 balas vivas < 3 disparos: recarga obligatoria")
    t.eq(g:reload_cost().free, "trait", "gratis por el rasgo")
    local ev = assert(g:player_reload_close(g:player_reload_start()))
    t.eq(ev[1].type, "reload"); t.eq(ev[1].forced, true); t.eq(ev[1].live_left, 2)
    t.eq(g.phase, "player", "sigue su turno")
    -- revólver (1 disparo por vez): con 1 bala viva sigue obligatoria, como hoy
    local r = viuda()
    leave_live(r.player.cylinder, 1)
    t.truthy(r:must_reload(), "revólver: con 1 bala viva recarga gratis")
    -- otro personaje con la Trilladora: sin umbral, no cambia nada
    local c = Characters.chico
    local d = Duel.new({ name = c.name, hp = c.hp, trait = c.trait, bullets = { "plomo", false, false, false, false, false, false, false, false } },
        dummy(9), 1, Weapons.gatling)
    t.truthy(not d:must_reload())
end

function S.test_misma_semilla_mismos_eventos()
    local with_left = 0
    for seed = 1, 30 do
        local function play()
            local d = Duel.new(Characters.viuda, Rivals.forastero, seed)
            Bot.play_duel(d)
            return d
        end
        local a, b = play(), play()
        t.truthy(a:is_over())
        t.eq(serial(a.history), serial(b.history), "semilla " .. seed)
        for _, ev in ipairs(a.history) do
            if ev.type == "reload" and ev.who == "player" then
                t.eq(ev.forced, true, "nunca por voluntad")
                if ev.live_left == 1 then with_left = with_left + 1 end
            end
        end
    end
    t.truthy(with_left > 0, "el bot recarga con 1 bala viva")
end

return S
