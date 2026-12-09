-- Final de racha y selección (Spec 004, tarea 11; R6.1, R8.1): mejor bala a partir de los eventos
-- "damage", nueva mejor racha guardada y mejor racha en la selección. Archivo de guardado temporal.
local t = require("tests.t")
local Stats = require("src.rules.stats")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Save = require("src.save")
local Final = require("src.ui.final")
local Select = require("src.ui.select")

local S = {}

local TMP = "test_final_best_tmp.txt"

local function with_tmp(f)
    love.filesystem.remove(TMP)
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

local function dmg(source, target, amount, bullet, cause)
    return { type = "damage", source = source, target = target, amount = amount, bullet = bullet, cause = cause }
end

function S.test_mejor_bala_suma_por_bala_y_atribuye_quemadura_y_mecha()
    local tally = Stats.new()
    Stats.add_damage(tally, {
        { type = "fire", who = "player", bullet = "plomo" },
        dmg("player", "rival", 2, "plomo"),
        dmg("player", "rival", 1, "fuego"),
        dmg("player", "rival", 1, nil, "burn"),
        dmg("rival", "player", 9, "plomo"),            -- daño recibido: no cuenta
        dmg("player", "rival", 0, "plomo"),            -- absorbido o esquivado: no cuenta
    })
    Stats.add_damage(tally, { dmg("player", "rival", 5, nil, "fuse"), dmg("player", "rival", 1, "plomo") })
    t.eq(tally.by.plomo, 3)
    t.eq(tally.by.fuego, 2, "la quemadura cuenta para Fuego")
    t.eq(tally.by.dinamita, 5, "la mecha cuenta para Dinamita")
    local id, amount = Stats.best_bullet(tally)
    t.eq(id, "dinamita"); t.eq(amount, 5)
end

function S.test_mejor_bala_empate_y_sin_dano()
    local tally = Stats.new()
    t.eq(Stats.best_bullet(tally), nil, "sin daño no hay mejor bala")
    Stats.add_damage(tally, { dmg("player", "rival", 2, "doble"), dmg("player", "rival", 2, "plomo") })
    t.eq(Stats.best_bullet(tally), "doble", "empate: la que hizo daño antes")
end

-- Propiedad: en partidas reales del bot, el recuento de la partida suma todo el daño del jugador
-- al rival de todos los duelos, y la mejor bala es la de más daño.
function S.test_recuento_de_partidas_reales()
    for seed = 1, 40 do
        local id = ({ "chico", "tahur", "viuda", "predicador" })[seed % 4 + 1]
        local run = Run.new(id, seed)
        local total = 0
        while run.phase ~= "over" do
            Bot.load_and_spin(run)
            Bot.play_duel(run.duel)
            for _, e in ipairs(run.duel.history) do
                if e.type == "damage" and e.source == "player" and e.target == "rival" then total = total + e.amount end
            end
            run:finish_duel()
            if run.phase ~= "over" then Bot.pass_event(run); Bot.choose_reward(run) end
        end
        local sum, max = 0, 0
        for _, n in pairs(run.damage_by_bullet.by) do sum = sum + n; if n > max then max = n end end
        t.eq(sum, total, "todo el daño al rival tiene bala, semilla " .. seed)
        local _, amount = Stats.best_bullet(run.damage_by_bullet)
        t.eq(amount, max, "la mejor es la de más daño, semilla " .. seed)
    end
end

local function lost_run(id, streak)
    local run = Run.new(id, 1)
    run.result, run.phase, run.streak, run.hp = "lost", "over", streak, 0
    return run
end

function S.test_final_guarda_y_avisa_de_nueva_mejor_racha()
    with_tmp(function()
        Final:enter(lost_run("chico", 3), 1)
        local _, best = Final:stats_lines()
        t.truthy(Final.new_best and best:find("NUEVA MEJOR RACHA", 1, true), best)
        t.eq(Save.load_best().chico, 3, "guardada")

        Final:enter(lost_run("chico", 2), 1)
        _, best = Final:stats_lines()
        t.eq(Final.new_best, false)
        t.truthy(best:find("3 duelos ganados", 1, true), "muestra la mejor anterior: " .. best)
        t.eq(Save.load_best().chico, 3, "no baja")

        Final:enter(lost_run("tahur", 0), 1)
        t.eq(Final.new_best, false, "racha 0 no es marca")
    end)
end

function S.test_final_muestra_la_mejor_bala()
    with_tmp(function()
        local run = lost_run("chico", 1)
        Stats.add_damage(run.damage_by_bullet, { dmg("player", "rival", 4, "plomo") })
        Final:enter(run, 1)
        local _, _, line, id = Final:stats_lines()
        t.eq(id, "plomo")
        t.truthy(line:find("Plomo", 1, true) and line:find("4 de daño", 1, true), line)
        Final:enter(lost_run("chico", 0), 1)
        _, _, line, id = Final:stats_lines()
        t.eq(id, nil); t.truthy(line:find("ninguna", 1, true), line)
    end)
end

function S.test_seleccion_lee_la_mejor_racha()
    with_tmp(function()
        Save.save_best("viuda", 4)
        Select:enter(1)
        t.eq(Select.best.viuda, 4)
        t.eq(Select.best.chico, nil)
        t.eq(Select.best_line(4), "Mejor racha: 4 duelos")
        t.eq(Select.best_line(1), "Mejor racha: 1 duelo")
        t.eq(Select.best_line(nil), "Mejor racha: ninguna")
    end)
end

return S
