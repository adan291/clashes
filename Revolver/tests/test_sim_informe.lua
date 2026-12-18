-- Spec 012 R6.1 (tarea 14): el informe de --sim con sucesos, combos, cierres sin girar, balas de
-- arma y las recargas de La Viuda sale sin errores y sus totales cuadran.
local t = require("tests.t")
local Sim = require("src.rules.sim")
local Bot = require("src.rules.bot")
local Weapons = require("src.data.weapons")
local Characters = require("src.data.characters")
local Incidents = require("src.data.incidents")
local ComboData = require("src.data.combos")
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
        local with = 0
        for _, id in ipairs(ComboData.order) do
            local b = d.bullets[ComboData[id].bullet]
            with = with + (b and b.shots_combo or 0)
        end
        local acts = 0
        for _, id in ipairs(ComboData.order) do acts = acts + d.combos[id].player end
        t.truthy(with <= acts, r.name .. "/" .. r.weapon .. ": disparos con combo sin activación")
        t.truthy(d.live1_reloads <= d.reloads, "recargas con 1 bala viva")
        t.truthy(d.free_reloads <= (d.effects["cierre/free_reload"] or 0), "recargas gratis sin Cierre")
        if not Characters[r.id].forced_reload_at then t.eq(d.live1_reloads, 0, r.name .. ": sin umbral") end
    end
    t.truthy(combos > 0, "con 20 partidas el jugador activa algún combo")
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
