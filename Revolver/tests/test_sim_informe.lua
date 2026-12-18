-- Spec 012 R6.1 (tarea 14): el informe de --sim con sucesos, combos, cierres sin girar, balas de
-- arma y las recargas de La Viuda sale sin errores y sus totales cuadran.
local t = require("tests.t")
local Sim = require("src.rules.sim")
local Bot = require("src.rules.bot")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Incidents = require("src.data.incidents")
local ComboData = require("src.data.combos")
local Combos = require("src.rules.combos")
local S = {}

local N = 20
local report -- se comparte entre pruebas: 20 partidas por personaje y arma
local function get()
    report = report or Sim.run(N, false, Weapons.order)
    return report
end

function S.test_informe_sale_con_todas_las_secciones()
    local text = Sim.format_spec012(get())
    for _, head in ipairs({ "Sucesos (Spec 012 R2.12", "Combos (R3.9)", "Cierres sin girar (R4.3)",
        "Balas de arma (R5.8)", "Recarga en la última bala (R6.1)" }) do
        t.truthy(text:find(head, 1, true), "falta la sección " .. head)
    end
    for _, id in ipairs(Incidents.list) do t.truthy(text:find(id, 1, true), "falta el suceso " .. id) end
    for _, id in ipairs(ComboData.order) do t.truthy(text:find(id, 1, true), "falta el combo " .. id) end
    t.truthy(text:find("La Viuda / ", 1, true), "falta la línea de La Viuda")
    t.truthy(not text:find("[%s%-]nan") and not text:find("[%s%-]inf"), "sin divisiones por cero")
end

-- Pagos = sucesos avisados que llegaron a cobrarse: lo que cuentan los eventos coincide con el
-- estado de cada duelo al acabar, y nadie paga más de una vez por aviso.
function S.test_pagos_cuadran_con_los_avisos()
    local warned_any = 0
    for _, r in ipairs(get()) do
        local inc = r.detail.incidents
        local st = inc.state
        t.eq(inc.warned, st.warned, r.name .. "/" .. r.weapon .. ": avisos")
        local sum = { warned = 0, player = { bullet = 0, penalty = 0 }, rival = { bullet = 0, penalty = 0 } }
        for _, id in ipairs(Incidents.list) do
            local b = inc.by[id]
            sum.warned = sum.warned + b.warned
            for _, side in ipairs({ "player", "rival" }) do
                for _, m in ipairs({ "bullet", "penalty" }) do sum[side][m] = sum[side][m] + b[side][m] end
                t.truthy(b[side].bullet + b[side].penalty <= b.warned, id .. ": más pagos que avisos")
            end
            t.truthy(b.hp_lost.player <= b.player.penalty * (Incidents[id].penalty.hp or 0), id .. ": salud perdida")
        end
        t.eq(sum.warned, inc.warned, "avisos por suceso")
        for _, side in ipairs({ "player", "rival" }) do
            for _, m in ipairs({ "bullet", "penalty" }) do
                t.eq(sum[side][m], st[side][m], r.name .. "/" .. r.weapon .. ": pagos " .. side .. " " .. m)
            end
        end
        t.truthy(inc.warned <= r.detail.duels, "como mucho un suceso por duelo")
        warned_any = warned_any + inc.warned
    end
    t.truthy(warned_any > 0, "con 20 partidas sale algún suceso")
end

function S.test_combos_y_balas_cuadran()
    local combos = 0
    for _, r in ipairs(get()) do
        local d = r.detail
        for _, id in ipairs(ComboData.order) do combos = combos + d.combos[id].player end
        for bullet, b in pairs(d.bullets) do
            t.truthy(b.shots_combo <= b.shots, bullet .. ": disparos con combo")
            t.truthy(b.damage_combo <= b.damage, bullet .. ": daño con combo")
            t.truthy(b.picked <= b.offered, bullet .. ": elegida sin ofrecer")
        end
        -- Cada disparo con combo viene de al menos una activación del jugador.
        -- Con los combos propios de cada arma (Spec 013 R3.5), cada bala cuenta una vez.
        local with, seen = 0, {}
        for _, id in ipairs(Combos.all()) do
            local bullet = ComboData[id].bullet
            if not seen[bullet] then
                seen[bullet] = true
                local b = d.bullets[bullet]
                with = with + (b and b.shots_combo or 0)
            end
        end
        local acts = 0
        for _, id in ipairs(Combos.all()) do acts = acts + d.combos[id].player end
        t.truthy(with <= acts, r.name .. "/" .. r.weapon .. ": disparos con combo sin activación")
        t.truthy(d.live1_reloads <= d.reloads, "recargas con 1 bala viva")
        t.truthy(d.free_reloads <= (d.effects["cierre/free_reload"] or 0), "recargas gratis sin Cierre")
        if not Characters[r.id].forced_reload_at then t.eq(d.live1_reloads, 0, r.name .. ": sin umbral") end
    end
    t.truthy(combos > 0, "con 20 partidas el jugador activa algún combo")
end

-- Spec 013 (tarea 11): el informe nuevo sale con sus secciones, sin divisiones por cero, y sus
-- totales cuadran con los del informe y con el registro de cada partida.
function S.test_informe_013_sale_con_todas_las_secciones()
    local text = Sim.format_spec013(get())
    for _, head in ipairs({ "Armas (Spec 013 R7.1", "Combos por arma y lado (R3.10)", "Palanca y Cierre (R4.10)",
        "Giros voluntarios (R6.2)", "Salud al empezar el duelo que sigue a un jefe (R6.4)" }) do
        t.truthy(text:find(head, 1, true), "falta la sección " .. head)
    end
    for _, w in ipairs(Weapons.order) do t.truthy(text:find(Weapons[w].name, 1, true), "falta el arma " .. w) end
    t.truthy(text:find("(variante)", 1, true) and text:find("(propio)", 1, true), "variantes y combo propio")
    t.truthy(not text:find("[%s%-]nan") and not text:find("[%s%-]inf"), "sin divisiones por cero")
end

function S.test_informe_013_cuadra()
    local spins, hot = 0, 0
    for _, r in ipairs(get()) do
        local d, tag = r.detail, r.name .. "/" .. r.weapon
        for _, side in ipairs({ "player", "rival" }) do
            local sum, total = 0, 0
            for _, by in pairs(d.combos_by[side]) do
                for _, n in pairs(by) do sum = sum + n end
            end
            for _, c in pairs(d.combos) do total = total + c[side] end
            t.eq(sum, total, tag .. ": combos por arma del " .. side)
        end
        for w in pairs(d.combos_by.player) do t.eq(w, r.weapon, tag .. ": combos del jugador con su arma") end
        local rd = 0
        for _, n in pairs(d.rival_duels) do rd = rd + n end
        t.eq(rd, d.duels, tag .. ": duelos por arma del rival")
        t.truthy(d.waits + d.hot_reloads <= d.hot, tag .. ": turnos calientes")
        t.truthy(d.hot_reloads <= d.reloads, tag .. ": recargas en caliente")
        if not Weapons[r.weapon].overheat then t.eq(d.hot, 0, tag .. ": sin calentón") end
        if not Weapons[r.weapon].lever then t.eq(d.levers, 0, tag .. ": sin palanca") end
        local s = d.spins
        t.truthy(s.same_slot <= s.same_bullet and s.same_bullet <= s.n, tag .. ": giros")
        t.truthy(s.exp_slot <= s.exp_bullet + 1e-9 and s.exp_bullet <= s.n + 1e-9, tag .. ": esperado")
        if Characters[r.id].trait == "choose_spin" then t.eq(s.n, 0, tag .. ": El Tahúr no cuenta") end
        local a = d.after_boss
        t.truthy(a.n <= d.duels and a.hp <= a.max, tag .. ": salud tras el jefe")
        t.eq(r.detail.player_turns / math.max(r.detail.duels, 1), r.avg_duel_turns, tag .. ": turnos por duelo")
        spins, hot = spins + s.n, hot + d.hot
    end
    t.truthy(spins > 0 and hot > 0, "con 20 partidas hay giros voluntarios y calentones")
end

-- Palancas y giros voluntarios del informe = acciones del registro de la partida.
function S.test_palancas_y_giros_cuadran_con_el_registro()
    for seed = 1, N do
        local s, run = Bot.play_run("chico", seed, false, "carbine")
        local levers = 0
        for _, a in ipairs(run.actions) do if a.t == "lever" then levers = levers + 1 end end
        t.eq(s.levers, levers, "palancas, semilla " .. seed)
        local s2, run2 = Bot.play_run("chico", seed, false, Weapons.default)
        local spins = 0
        for _, a in ipairs(run2.actions) do if a.t == "spin" then spins = spins + 1 end end
        t.eq(s2.spins.n, spins, "giros, semilla " .. seed)
    end
end

-- Los cierres sin girar del informe son las recargas con hold del registro de la partida.
function S.test_cierres_sin_girar_cuadran_con_el_registro()
    for seed = 1, N do
        local s, run = Bot.play_run("chico", seed, false, Weapons.default)
        local holds = 0
        for _, a in ipairs(run.actions) do
            if a.t == "reload" and a.hold then holds = holds + 1 end
        end
        t.eq(s.holds, holds, "semilla " .. seed)
    end
end

return S
