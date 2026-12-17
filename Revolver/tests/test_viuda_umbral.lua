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
    t.eq(Characters.viuda.trait_text, "Recarga gratis con 1 bala o ninguna; nunca por voluntad")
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

function S.test_carabina_cuentan_las_balas_por_delante()
    local d = viuda({ "plomo", "plomo", false, false, false, false, false, "plomo" }, Weapons.carbine)
    d.player.cylinder.pointer = 3
    t.eq(d.player.cylinder:live_count(), 3)
    t.eq(d.player.cylinder:live_ahead(), 1)
    t.truthy(d:must_reload(), "1 por delante aunque haya 2 detrás")
    local ev = assert(d:player_reload_close(d:player_reload_start()))
    t.eq(ev[1].live_left, 1, "cuentan las de delante")
    t.eq(d.player.cylinder.pointer, 1)

    d = viuda({ "plomo", false, false, false, false, false, "plomo", "plomo" }, Weapons.carbine)
    d.player.cylinder.pointer = 3
    t.truthy(not d:must_reload() and d:can_fire(), "2 por delante: dispara")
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
