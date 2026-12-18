-- Pantalla de aspectos y aviso de desbloqueo (Spec 006 tarea 11; R4.3, R4.5). Archivo de
-- guardado temporal: no toca el progreso real.
local t = require("tests.t")
local Save = require("src.save")
local Screens = require("src.ui.screens")
local Select = require("src.ui.select")
local View = require("src.ui.cosmetics_view")
local Final = require("src.ui.final")
local Looks = require("src.ui.looks")
local Figure = require("src.ui.figure")
local Figures = require("src.data.figures")
local Cosmetics = require("src.data.cosmetics")
local Characters = require("src.data.characters")
local Weapons = require("src.data.weapons")
local Run = require("src.rules.run")

local S = {}

local TMP = "test_cosmetics_view_tmp.txt"

local function with_tmp(content, f)
    love.filesystem.remove(TMP)
    if content then assert(love.filesystem.write(TMP, content)) end
    Save.set_file(TMP)
    local ok, err = pcall(f)
    Save.set_file()
    Looks.set(nil)
    love.filesystem.remove(TMP)
    if not ok then error(err, 0) end
end

-- Captura el cambio de pantalla sin cambiarla de verdad.
local function catch_switch(f)
    local real, got = Screens.switch, nil
    Screens.switch = function(screen, ...) got = { screen = screen, args = { ... } } end
    local ok, err = pcall(f)
    Screens.switch = real
    if not ok then error(err, 0) end
    return got
end

local function tile(view, id)
    for _, x in ipairs(view:tiles()) do
        if x.opt.id == id then return x end
    end
end

function S.test_tecla_a_abre_y_vuelve_con_el_arma()
    with_tmp("version=2\nbest.chico=7\n", function()
        Select:enter(5)
        t.truthy(Select:set_weapon("carbine"), "carabina desbloqueada con racha 7")
        local go = catch_switch(function() Select:keypressed("a") end)
        t.eq(go and go.screen, View, "A abre los aspectos")
        t.eq(go.args[1], 5); t.eq(go.args[2], "carbine")
        View:enter(5, "carbine")
        local back = catch_switch(function() View:keypressed("a") end)
        t.eq(back and back.screen, Select, "A vuelve")
        Select:enter(back.args[1], back.args[2])
        t.eq(Select.weapon, "carbine", "conserva el arma")
        back = catch_switch(function() View:keypressed("backspace") end)
        t.eq(back and back.screen, Select, "Retroceso también vuelve")
    end)
end

function S.test_fichas_base_y_aspectos_dentro_del_lienzo()
    with_tmp(nil, function()
        View:enter(1, "revolver")
        local tiles = View:tiles()
        t.eq(#tiles, #Cosmetics.list + #Cosmetics.LAYERS, "uno base por capa más los de los datos")
        for _, x in ipairs(tiles) do
            t.truthy(x.x >= 0 and x.y >= 0 and x.x + x.w <= 640 and x.y + x.h <= 280, "dentro: " .. tostring(x.opt.id))
            if x.opt.id then t.truthy(x.locked, "sin progreso todo bloqueado: " .. x.opt.id)
            else t.truthy(not x.locked and x.equipped, "el base está equipado") end
        end
    end)
end

function S.test_bloqueado_muestra_su_condicion_y_no_se_equipa()
    with_tmp(nil, function()
        View:enter(1, "revolver")
        View.row, View.col = 1, 2 -- Bombín: racha 2
        local text, locked = View:detail()
        t.truthy(locked, "bloqueado")
        t.truthy(text:find("racha de 2", 1, true) and text:find("mejor racha: 0", 1, true), text)
        View:keypressed("return")
        t.eq(View:equipped().hat, nil, "no se equipa")
        t.eq(Save.load_progress().equipped.chico, nil)
        -- la condición de ganar con un personaje usa su nombre
        local mapache = tile(View, "hat_mapache")
        View.row, View.col = mapache.row, mapache.col
        text = View:detail()
        t.truthy(text:find(Characters.juana.name, 1, true), text)
    end)
end

function S.test_equipar_guarda_y_viste_al_pistolero()
    with_tmp("version=2\nbest.tahur=9\n", function()
        View:enter(1, "revolver")
        t.truthy(View.progress.unlocked.hat_bombin, "un guardado con racha desbloquea al entrar")
        t.truthy(Save.load_progress().unlocked.hat_bombin, "y lo guarda")
        local bombin = tile(View, "hat_bombin")
        View.row, View.col = bombin.row, bombin.col
        View:keypressed("return")
        t.eq(Save.load_progress().equipped.chico.hat, "hat_bombin", "equipado y guardado")
        t.eq(Looks.get("chico").hat, "hat_bombin", "el resto de pantallas lo ve")
        local def = Looks.dress("chico", "revolver", Looks.get("chico"))
        t.eq(def.hat, Cosmetics.by_id.hat_bombin.piece)
        -- clic en el acabado
        local laton = tile(View, "weapon_laton")
        View:pointer_down(laton.x + 2, laton.y + 2)
        t.eq(Save.load_progress().equipped.chico.weapon, "weapon_laton")
        -- volver al base de la capa
        local base = View:tiles()[1]
        View:pointer_down(base.x + 2, base.y + 2)
        t.eq(Save.load_progress().equipped.chico.hat, nil, "base = sin aspecto")
        View:keypressed("tab")
        t.eq(View.char_i, 2, "Tab cambia de personaje")
    end)
end

-- Propiedad: cualquier aspecto con cualquier personaje y arma se compone en todas las poses, y
-- la vista previa es otra imagen (recomposición al cambiar de aspecto).
function S.test_todo_aspecto_se_compone()
    for _, c in ipairs(Cosmetics.list) do
        for _, ch in ipairs(Characters.order) do
            for _, w in ipairs(Weapons.order) do
                local def = Looks.dress(ch, w, { [c.layer] = c.id })
                for pose, p in pairs(Figures.poses) do
                    for f = 1, #p.frames do Figure.compose(def, pose, f) end
                end
            end
        end
        local plain = Figure.compose(Looks.dress("chico", "revolver", {}), "fire", 3)
        local dressed = Figure.compose(Looks.dress("chico", "revolver", { [c.layer] = c.id }), "fire", 3)
        local differs = false
        for y = 1, plain.h do
            for x = 1, plain.w do
                if plain.rows[y][x] ~= dressed.rows[y][x] then differs = true end
            end
        end
        t.truthy(differs, c.id .. " cambia el dibujo")
    end
    t.eq(Looks.dress("chico", "revolver", {}), "chico", "sin aspectos, el id de siempre")
    t.eq(Looks.dress("chico", nil, { hat = "no_existe", outfit = "hat_bombin" }), "chico", "ids malos se ignoran")
end

local function lost_run(id, streak)
    local run = Run.new(id, 1)
    run.result, run.phase, run.streak, run.hp = "lost", "over", streak, 0
    return run
end

function S.test_final_avisa_y_guarda_lo_desbloqueado()
    with_tmp(nil, function()
        Final:enter(lost_run("chico", 3), 1)
        local line = Final:unlock_line()
        t.truthy(line and line:find("Bombín", 1, true) and line:find("Acabado latón", 1, true), tostring(line))
        t.truthy(line:find(Weapons.shotgun.name, 1, true), "y el arma de racha 3: " .. line)
        local p = Save.load_progress()
        t.eq(p.best.chico, 3)
        t.truthy(p.unlocked.hat_bombin and p.unlocked.weapon_laton, "guardados")
        -- la misma racha otra vez no avisa de nada
        Final:enter(lost_run("tahur", 3), 1)
        t.eq(Final:unlock_line(), nil, "nada nuevo")
        t.eq(Save.load_progress().best.tahur, 3, "pero guarda la mejor de ese personaje")
        Final:enter(lost_run("viuda", 0), 1)
        t.eq(Final:unlock_line(), nil)
        t.eq(Final.new_best, false)
    end)
end

return S
