-- Spec 006 tarea 10: aspectos, desbloqueos y guardado versión 2 (R3.6, R4.1 a R4.4).
local T = require("tests.t")
local Save = require("src.save")
local Unlocks = require("src.rules.unlocks")
local Cosmetics = require("src.data.cosmetics")
local Figures = require("src.data.figures")
local Palette = require("src.data.palette")
local Weapons = require("src.data.weapons")
local Rivals = require("src.data.rivals")
local Characters = require("src.data.characters")

local S = {}
local TMP = "test_unlocks_tmp.txt"

local function with_tmp(content, f)
    love.filesystem.remove(TMP)
    if content then assert(love.filesystem.write(TMP, content)) end
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

local function has(list, id)
    for _, v in ipairs(list) do if v == id then return true end end
    return false
end

-- Datos --------------------------------------------------------------------------------------

function S.test_aspectos_en_datos_con_3_por_capa_y_piezas_reales()
    local count = {}
    for _, c in ipairs(Cosmetics.list) do
        count[c.layer] = (count[c.layer] or 0) + 1
        T.truthy(Figures.catalog[c.layer], "capa " .. c.layer)
        T.truthy(Figures.catalog[c.layer][c.piece], c.id .. " usa una pieza que existe")
        T.truthy(Cosmetics.by_id[c.id] == c, "índice")
        T.truthy(c.name and c.unlock, c.id .. " tiene nombre y condición")
        T.truthy(Unlocks.describe(c.unlock), "condición legible")
        if c.unlock.type == "win_with" then
            T.truthy(Characters[c.unlock.character], "personaje " .. c.unlock.character)
        end
        for ch, color in pairs(c.recolor or {}) do
            T.eq(#ch, 1, "carácter de rejilla")
            T.truthy(Palette[color] or (Palette.bala and Palette.bala[color]), "color " .. color)
        end
    end
    for _, layer in ipairs(Cosmetics.LAYERS) do
        T.truthy((count[layer] or 0) >= 3, "al menos 3 aspectos en " .. layer)
    end
end

function S.test_armas_se_desbloquean_con_rachas_3_6_y_10()
    T.eq(Weapons.revolver.unlock_streak, 0)
    T.eq(Weapons.shotgun.unlock_streak, 3)
    T.eq(Weapons.carbine.unlock_streak, 6)
    T.eq(Weapons.gatling.unlock_streak, 9, "Spec 016 tarea 13")
    T.truthy(Unlocks.weapon_unlocked("revolver", {}), "revólver desde el principio")
    T.eq(Unlocks.weapon_unlocked("shotgun", { chico = 2 }), false)
    T.truthy(Unlocks.weapon_unlocked("shotgun", { chico = 2, tahur = 3 }), "vale cualquier personaje")
    T.eq(Unlocks.weapon_unlocked("carbine", { chico = 5 }), false)
    T.truthy(Unlocks.weapon_unlocked("gatling", { viuda = 10 }))
end

-- Reglas de desbloqueo -----------------------------------------------------------------------

function S.test_check_devuelve_lo_nuevo_y_no_modifica_la_entrada()
    local progress = { best = { chico = 1 }, unlocked = {}, equipped = {} }
    local r = Unlocks.check(progress, { character = "chico", streak = 3 })
    T.truthy(has(r.cosmetics, "hat_bombin"), "racha 2")
    T.truthy(has(r.cosmetics, "weapon_laton"), "racha 3")
    T.eq(has(r.cosmetics, "outfit_verde"), false, "racha 4 aún no")
    T.eq(#r.weapons, 1, "recortada")
    T.eq(r.weapons[1], "shotgun")
    T.eq(r.best.chico, 3)
    T.eq(progress.best.chico, 1, "entrada intacta")
    T.eq(next(progress.unlocked), nil, "entrada intacta")
end

function S.test_lo_ya_desbloqueado_no_vuelve_a_salir()
    local progress = { best = { chico = 3 }, unlocked = { hat_bombin = true, weapon_laton = true } }
    local r = Unlocks.check(progress, { character = "chico", streak = 3 })
    T.eq(#r.cosmetics, 0)
    T.eq(#r.weapons, 0, "la recortada ya estaba")
    local r2 = Unlocks.check(progress, { character = "chico", streak = 1 })
    T.eq(r2.best.chico, 3, "una racha peor no baja la mejor")
end

function S.test_jefe_y_ganar_con_personaje()
    local every = Rivals.bosses.every
    local r = Unlocks.check({ best = {} }, { character = "chico", streak = every })
    T.truthy(has(r.cosmetics, "hat_chistera"), "jefe con cualquiera")
    T.eq(has(r.cosmetics, "outfit_vino"), false, "win_with exige a su personaje")
    local r2 = Unlocks.check({ best = {} }, { character = "tahur", streak = every })
    T.truthy(has(r2.cosmetics, "outfit_vino"), "ganar con el tahúr")
    local r3 = Unlocks.check({ best = {} }, { character = "chico", streak = every - 1 })
    T.eq(has(r3.cosmetics, "hat_chistera"), false)
end

function S.test_sin_resultado_revisa_un_guardado_antiguo()
    local r = Unlocks.check({ best = { viuda = 10 }, unlocked = {} }, nil)
    T.truthy(has(r.cosmetics, "weapon_plata"))
    T.eq(#r.weapons, 0, "sin resultado nada es nuevo en armas")
end

function S.test_condicion_desconocida_falla()
    local ok = pcall(Unlocks.met, { type = "nada" }, {})
    T.eq(ok, false)
end

-- Ninguna regla del duelo lee cosméticos (R4.1) -----------------------------------------------

function S.test_ninguna_regla_del_duelo_lee_cosmeticos()
    local forbidden = { "cosmetics", "unlocks", "equipped", "src%.save", "src%.ui", "figures" }
    local checked = 0
    for _, name in ipairs(love.filesystem.getDirectoryItems("src/rules")) do
        if name:match("%.lua$") and name ~= "unlocks.lua" then
            local text = assert(love.filesystem.read("src/rules/" .. name))
            for _, word in ipairs(forbidden) do
                T.eq(text:find(word) == nil, true, name .. " no menciona " .. word)
            end
            checked = checked + 1
        end
    end
    T.truthy(checked >= 10, "se revisaron las reglas: " .. checked)
    -- y unlocks.lua es el único que los usa, sin tocar la interfaz ni el guardado
    local own = assert(love.filesystem.read("src/rules/unlocks.lua"))
    T.eq(own:find("love%.") == nil, true, "unlocks.lua es puro")
    T.eq(own:find("src%.ui") == nil, true)
    T.eq(own:find("src%.save") == nil, true)
end

-- Guardado versión 2 -------------------------------------------------------------------------

function S.test_guardado_v2_ida_y_vuelta()
    with_tmp(nil, function()
        local p = { best = { chico = 5, tahur = 2 }, unlocked = { hat_bombin = true, weapon_laton = true },
            equipped = { chico = { hat = "hat_bombin", weapon = "weapon_laton" } } }
        T.eq(Save.save_progress(p), true)
        local text = love.filesystem.read(TMP)
        T.eq(text:sub(1, 10), "version=5\n", "versión")
        local q = Save.load_progress()
        T.eq(q.best.chico, 5); T.eq(q.best.tahur, 2)
        T.eq(q.unlocked.hat_bombin, true); T.eq(q.unlocked.weapon_laton, true)
        T.eq(q.equipped.chico.hat, "hat_bombin"); T.eq(q.equipped.chico.weapon, "weapon_laton")
        T.eq(q.equipped.chico.outfit, nil, "capa sin equipar = base")
    end)
end

function S.test_migracion_de_v1_conserva_la_mejor_racha()
    with_tmp("version=1\nchico=7\ntahur=3\n", function()
        local best = Save.load_best()
        T.eq(best.chico, 7, "lee la v1"); T.eq(best.tahur, 3)
        T.eq(love.filesystem.read(TMP), "version=1\nchico=7\ntahur=3\n", "leer no reescribe")
        -- guardar una racha nueva migra el archivo a la versión actual (5) sin perder nada
        T.eq(Save.save_best("viuda", 2), true)
        local text = love.filesystem.read(TMP)
        T.truthy(text:find("^version=5\n"), "ahora es v5: " .. text)
        local after = Save.load_best()
        T.eq(after.chico, 7); T.eq(after.tahur, 3); T.eq(after.viuda, 2)
    end)
end

function S.test_save_best_conserva_desbloqueos_y_equipado()
    with_tmp(nil, function()
        Save.save_progress({ best = { chico = 4 }, unlocked = { hat_bombin = true },
            equipped = { chico = { hat = "hat_bombin" } } })
        T.eq(Save.save_best("chico", 6), true)
        T.eq(Save.save_best("chico", 5), false, "menor no escribe")
        local p = Save.load_progress()
        T.eq(p.best.chico, 6)
        T.eq(p.unlocked.hat_bombin, true, "sigue desbloqueado")
        T.eq(p.equipped.chico.hat, "hat_bombin", "sigue equipado")
    end)
end

function S.test_guardado_v2_danado_se_ignora_entero()
    with_tmp("version=2\nbest.chico=4\nunlocked.hat_bombin=si\n", function()
        local p = Save.load_progress()
        T.eq(next(p.best), nil); T.eq(next(p.unlocked), nil); T.eq(next(p.equipped), nil)
    end)
end

function S.test_guardado_rechaza_datos_no_validos()
    with_tmp(nil, function()
        T.eq(pcall(Save.save_progress, { equipped = { hat = "no valido" } }), false)
        T.eq(pcall(Save.save_progress, { best = { chico = -1 } }), false)
        T.eq(pcall(Save.save_progress, { unlocked = { ["a.b"] = true } }), false)
    end)
end

-- Flujo de reglas + guardado ------------------------------------------------------------------

function S.test_flujo_partida_desbloquea_y_se_guarda()
    with_tmp(nil, function()
        local progress = Save.load_progress()
        local r = Unlocks.check(progress, { character = "chico", streak = 3 })
        progress.best = r.best
        for _, id in ipairs(r.cosmetics) do progress.unlocked[id] = true end
        Save.save_progress(progress)
        local again = Save.load_progress()
        T.eq(again.best.chico, 3)
        T.truthy(again.unlocked.weapon_laton)
        T.eq(#Unlocks.check(again, { character = "chico", streak = 3 }).cosmetics, 0, "no se repite")
    end)
end

return S
