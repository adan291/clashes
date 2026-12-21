-- Spec 015 R1.3 y R1.4 (D-166): Respiro del Lazo y rival steady de 2 recámaras. Reglas, previsión,
-- intención, registro, valor del bot, determinismo y repetición.
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Preview = require("src.rules.preview")
local Replay = require("src.rules.replay")
local Text = require("src.ui.text")
local Weapons = require("src.data.weapons")
local Townsfolk = require("src.data.townsfolk")
local S = {}
local ARMAS = { "revolver", "shotgun", "carbine", "gatling" }
local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end
local function of_type(events, ty, who)
    local n = 0
    for _, ev in ipairs(events) do
        if ev.type == ty and (who == nil or ev.who == who or ev.target == who) then n = n + 1 end
    end
    return n
end
-- Jugador con revólver y `load`; rival con `rival_load` (revólver por defecto), salud de sobra.
local function duel(load, rival_load, rival_weapon, behavior)
    local d = Duel.new({ name = "J", hp = 1000, bullets = load },
        { name = "R", hp = 1000, bullets = rival_load or rep("plomo", 6), behavior = behavior or "fixed" },
        1, Weapons.revolver, nil, rival_weapon or Weapons.revolver)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

function S.test_el_clic_del_lazo_deja_al_rival_suelto()
    local d = duel(rep("lazo", 6))
    d:player_fire()
    t.eq(d.rival.lassoed, true, "el primer Lazo enlaza")
    t.eq(d.rival.lasso_free, false)
    d:rival_turn()
    t.eq(d.rival.lassoed, false, "el clic consume el lazo")
    t.eq(d.rival.lasso_free, true, "y deja al rival suelto")
end

function S.test_con_el_rival_suelto_el_lazo_solo_hace_su_dano()
    local d = duel(rep("lazo", 6))
    d:player_fire()
    d:rival_turn()
    local hp = d.rival.hp
    local ev = d:player_fire()
    t.eq(d.rival.lassoed, false, "no enlaza")
    t.eq(of_type(ev, "lasso"), 0, "sin evento lasso")
    t.eq(of_type(ev, "lasso_resist", "rival"), 1, "evento lasso_resist del rival")
    t.eq(hp - d.rival.hp, 2, "hace su daño")
    -- El rival dispara de verdad y vuelve a poder ser enlazado.
    local ev2 = d:rival_turn()
    for _, e in ipairs(ev2) do
        if e.type == "fire" and e.who == "rival" then t.truthy(not e.lassoed, "dispara sin lazo") end
    end
    t.eq(d.rival.lasso_free, false, "su disparo real acaba el respiro")
    d:player_fire()
    t.eq(d.rival.lassoed, true, "el siguiente Lazo enlaza otra vez")
end

function S.test_un_clic_de_hueco_tambien_acaba_el_respiro()
    local d = duel(rep("lazo", 6), { false, false, false, false, false, "plomo" })
    d:player_fire()
    d:rival_turn() -- clic por Lazo
    t.eq(d.rival.lasso_free, true)
    d:player_fire() -- se suelta
    d:rival_turn() -- clic de hueco
    t.eq(d.rival.lasso_free, false)
end

function S.test_la_recarga_acaba_el_respiro_y_vale_para_el_jugador()
    -- Rival con Lazo contra el jugador: el clic deja suelto al jugador; su recarga lo acaba.
    local d = duel(rep("plomo", 6), rep("lazo", 6))
    d:player_fire()
    d:rival_turn()
    t.eq(d.player.lassoed, true, "el rival enlaza al jugador")
    d:player_fire()
    t.eq(d.player.lasso_free, true, "el jugador queda suelto")
    local ev = d:rival_turn()
    t.eq(of_type(ev, "lasso_resist", "player"), 1, "el Lazo del rival no sujeta")
    t.eq(d.player.lassoed, false)
    d:player_reload_start()
    assert(d:player_reload_close(rep("plomo", 6)))
    t.eq(d.player.lasso_free, false, "la recarga acaba el respiro")
end

-- Garantía (design.md, R1): un lado nunca pierde por Lazo dos disparos seguidos (dos recámaras
-- resueltas seguidas de ese lado, también dentro de una ráfaga, sin recargar entre ellas: la recarga
-- cuenta como acción y acaba el respiro, D-166). Lazos en todas las recámaras de los
-- dos lados y de todas las armas; se recorre el duelo entero.
function S.test_un_lado_nunca_pierde_por_lazo_dos_disparos_seguidos()
    for _, pid in ipairs(ARMAS) do
        for _, rid in ipairs(ARMAS) do
            local pw, rw = Weapons[pid], Weapons[rid]
            local load = rep("lazo", pw.capacity)
            local d = Duel.new({ name = "J", hp = 1000, bullets = load },
                { name = "R", hp = 1000, bullets = rep("lazo", rw.capacity), behavior = "steady" }, 3, pw, nil, rw)
            local last = { player = false, rival = false } -- el disparo anterior de ese lado fue clic por Lazo
            local function check(events)
                for _, ev in ipairs(events) do
                    if ev.type == "fire" then
                        t.truthy(not (ev.lassoed and last[ev.who]),
                            pid .. " contra " .. rid .. ": " .. ev.who .. " pierde dos disparos seguidos por Lazo")
                        last[ev.who] = ev.lassoed or false
                    elseif ev.type == "reload" then
                        last[ev.who] = false -- la recarga es una acción y acaba el respiro (D-166)
                    end
                end
            end
            for _ = 1, 80 do
                if d:is_over() then break end
                if d.phase == "player" then
                    if d.player.hot then
                        if Duel.hot_choice(d.player, d.player_weapon, true) == "reload" then
                            d:player_reload_start(); check(assert(d:player_reload_close(load)))
                        else
                            d:player_wait()
                        end
                    elseif d:must_reload() or not d:can_fire() then
                        d:player_reload_start(); check(assert(d:player_reload_close(load)))
                    else
                        check(d:player_fire(d.player_weapon.can_fire_all and d:max_shots() or nil))
                    end
                elseif d.phase == "rival" then
                    check(d:rival_turn())
                elseif d:can_choose_spin() then
                    d:player_choose_spin(1)
                end
            end
        end
    end
end

-- El Lazo sigue funcionando una vez contra cada arma: el primer disparo del rival es un clic.
function S.test_el_lazo_funciona_una_vez_contra_cada_arma()
    for _, rid in ipairs(ARMAS) do
        local rw = Weapons[rid]
        local d = Duel.new({ name = "J", hp = 1000, bullets = rep("lazo", 6) },
            { name = "R", hp = 1000, bullets = rep("plomo", rw.capacity), behavior = "steady" }, 1,
            Weapons.revolver, nil, rw)
        d.player.cylinder.pointer = 1
        d:player_fire()
        local first
        for _, ev in ipairs(d:rival_turn()) do
            if ev.type == "fire" and ev.who == "rival" then first = first or ev end
        end
        t.truthy(first and first.lassoed, rid .. ": el disparo del rival es un clic por Lazo")
    end
end

-- R1.4: steady con 2 recámaras o menos dispara su última bala viva; con más, recarga antes.
function S.test_steady_de_dos_recamaras_dispara_la_ultima_bala()
    local d = duel(rep("plomo", 6), { "plomo", "plomo" }, Weapons.shotgun, "steady")
    d.rival.cylinder:spend(1)
    t.eq(Duel.rival_action(d), "fire", "Recortada con 1 caño vivo: dispara")
    local d2 = duel(rep("plomo", 6), { "plomo", false, false, false, false, false }, Weapons.revolver, "steady")
    t.eq(Duel.rival_action(d2), "reload", "revólver con 1 bala viva: recarga como antes")
    local d3 = duel(rep("plomo", 6), { "plomo", "plomo" }, Weapons.shotgun, "tactical")
    d3.rival.cylinder:spend(1)
    t.eq(Duel.rival_action(d3), "reload", "tactical no cambia")
end

function S.test_prevision_e_intencion_marcan_el_lazo_sin_efecto()
    local d = duel(rep("lazo", 6))
    t.eq(Preview.current(d, "player").lasso_resist, nil, "rival sin respiro: el Lazo sujeta")
    t.eq(d:visible("player")[1].lasso_resist, nil)
    d:player_fire()
    d:rival_turn()
    t.eq(Preview.current(d, "player").lasso_resist, true, "previsión")
    t.eq(Preview.volley(d, "player", 1).shots[1].lasso_resist, true, "previsión de ráfaga")
    t.eq(d:visible("player")[1].lasso_resist, true, "intención")
    t.eq(d.rival.lasso_free, true, "prever no cambia el duelo")
end

function S.test_el_bot_valora_el_lazo_por_su_dano_con_el_rival_suelto()
    local d = duel(rep("lazo", 6))
    t.eq(Bot.duel_value(d, "lazo"), Bot.value("lazo"))
    d.rival.lasso_free = true
    t.eq(Bot.duel_value(d, "lazo"), Bot.value("plomo") * 2 / 3, "solo su daño (2 frente a los 3 del Plomo)")
    t.eq(Bot.duel_value(d, "plomo"), Bot.value("plomo"), "las demás no cambian")
end

function S.test_el_registro_dice_que_se_suelta()
    local names = { player = "El Chico", rival = "El Cobrador" }
    local d = duel(rep("lazo", 6))
    d:player_fire()
    d:rival_turn()
    local line = table.concat(Text.describe(d:player_fire(), names), " ")
    t.truthy(line:find("El Cobrador se suelta: el Lazo no le sujeta", 1, true), line)
    local d2 = duel(rep("plomo", 6), rep("lazo", 6))
    d2:player_fire(); d2:rival_turn(); d2:player_fire()
    local line2 = table.concat(Text.describe(d2:rival_turn(), names), " ")
    t.truthy(line2:find("te sueltas: el Lazo no te sujeta", 1, true), line2)
end

-- Determinismo (R16.1): misma semilla y mismas decisiones, mismos eventos.
function S.test_misma_semilla_mismo_duelo_con_respiro()
    local function play()
        local load = { "lazo", "plomo", "lazo", "lazo", "plomo", "lazo" }
        local d = Duel.new({ name = "J", hp = 60, bullets = load },
            { name = "R", hp = 60, bullets = { "plomo", "lazo", "plomo", "plomo", "lazo", "plomo" }, behavior = "steady" },
            7, Weapons.revolver, nil, Weapons.revolver)
        local out = {}
        for _ = 1, 60 do
            if d:is_over() then break end
            local ev
            if d.phase == "player" then
                if d:must_reload() or not d:can_fire() then
                    d:player_reload_start(); ev = assert(d:player_reload_close(load))
                else
                    ev = d:player_fire()
                end
            elseif d.phase == "rival" then
                ev = d:rival_turn()
            else
                break
            end
            for _, e in ipairs(ev) do out[#out + 1] = e.type .. ":" .. tostring(e.who or e.target) end
        end
        return table.concat(out, ","), d.player.hp, d.rival.hp
    end
    local a, ph, rh = play()
    local b, ph2, rh2 = play()
    t.eq(a, b); t.eq(ph, ph2); t.eq(rh, rh2)
    t.truthy(a:find("lasso_resist", 1, true), "el duelo pasa por un respiro")
end

-- Repetición (R16.3): rachas del bot con la Recortada se repiten iguales.
function S.test_la_repeticion_sigue_pasando_con_la_recortada()
    for seed = 1, 3 do
        local _, run = Bot.play_run("chico", seed, false, "shotgun", Townsfolk, 4)
        local ok, step, why = Replay.verify(run.start, run.actions, Replay.summary(run))
        t.truthy(ok, "semilla " .. seed .. ", paso " .. tostring(step) .. ": " .. tostring(why))
    end
end
return S
