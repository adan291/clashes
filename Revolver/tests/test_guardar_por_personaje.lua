-- Spec 013 R6.1: guardado versión 4 con la última elección (personaje y arma) y lo equipado por
-- personaje; migración de la versión 3. Archivo de guardado temporal: no toca el progreso real.
local t = require("tests.t")
local Save = require("src.save")
local Screens = require("src.ui.screens")
local Select = require("src.ui.select")
local View = require("src.ui.cosmetics_view")
local Looks = require("src.ui.looks")
local Characters = require("src.data.characters")

local S = {}
local unpack = unpack or table.unpack

local TMP = "test_guardar_por_personaje_tmp.txt"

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

function S.test_migracion_desde_v3_copia_lo_equipado_a_cada_personaje()
    local v3 = "version=3\nbest.chico=6\nunlocked.hat_bombin=1\nequipped.hat=hat_bombin\nname=Billy\nstats.games=3\n"
    with_tmp(v3, function()
        local p = Save.load_progress()
        for _, id in ipairs(Characters.order) do
            t.eq(p.equipped[id] and p.equipped[id].hat, "hat_bombin", "copiado a " .. id)
        end
        t.eq(p.best.chico, 6); t.eq(p.name, "Billy"); t.eq(p.stats.games, 3)
        t.eq(next(p.last), nil, "sin última elección")
        t.eq(love.filesystem.read(TMP), v3, "leer no reescribe")
        t.eq(Save.save_last("tahur", "revolver"), true)
        local text = love.filesystem.read(TMP)
        t.truthy(text:find("^version=4\n"), text)
        t.truthy(text:find("\nequipped.viuda.hat=hat_bombin\n", 1, true), text)
        t.truthy(text:find("\nlast.character=tahur\n", 1, true) and text:find("\nlast.weapon=revolver\n", 1, true), text)
        t.eq(text:find("\nequipped.hat=", 1, true), nil, "ya no hay equipado común")
        local q = Save.load_progress()
        t.eq(q.equipped.juana.hat, "hat_bombin"); t.eq(q.name, "Billy"); t.eq(q.best.chico, 6)
        t.eq(q.last.character, "tahur"); t.eq(q.last.weapon, "revolver")
    end)
end

function S.test_archivo_v4_danado_se_ignora_y_las_pantallas_abren()
    for _, bad in ipairs({ "version=4\nequipped.chico=hat_bombin\n", "version=4\nlast.character=chico\nlast.character=tahur\n",
        "version=4\nequipped.chico.hat.x=hat_bombin\n", "version=4\nlast.weapon=a-b\n" }) do
        with_tmp(bad, function()
            local p = Save.load_progress()
            t.eq(next(p.equipped), nil, bad); t.eq(next(p.last), nil, bad); t.eq(next(p.best), nil, bad)
            Select:enter(1)
            t.eq(Select.weapon, "revolver"); t.eq(Select.character, nil)
            View:enter(1, "revolver")
            t.eq(View.char_i, 1)
        end)
    end
end

function S.test_equipar_con_la_viuda_no_cambia_el_chico()
    with_tmp("version=4\nbest.tahur=9\nunlocked.hat_bombin=1\n", function()
        View:enter(1, "revolver", "viuda")
        t.eq(Characters.order[View.char_i], "viuda")
        local bombin = tile(View, "hat_bombin")
        View.row, View.col = bombin.row, bombin.col
        View:keypressed("return")
        local p = Save.load_progress()
        t.eq(p.equipped.viuda.hat, "hat_bombin", "La Viuda lo lleva")
        t.eq(p.equipped.chico, nil, "El Chico no")
        t.eq(Looks.get("viuda").hat, "hat_bombin"); t.eq(Looks.get("chico").hat, nil)
        t.truthy(tile(View, "hat_bombin").equipped, "equipado en la ficha de La Viuda")
        View:keypressed("tab") -- Juana
        t.eq(tile(View, "hat_bombin").equipped, false, "otro personaje lo ve sin equipar")
        -- equipar el base en El Chico tampoco toca a La Viuda
        View:enter(1, "revolver", "chico")
        View:pointer_down(View:tiles()[1].x + 2, View:tiles()[1].y + 2)
        t.eq(Save.load_progress().equipped.viuda.hat, "hat_bombin")
    end)
end

-- Spec 015 R6.2: equipar a La Viuda desde la calle, desde la selección y desde el Polvorín no
-- cambia a los demás, también tras reiniciar (cache de Looks vacía y estado releído del disco).
function S.test_aspecto_por_personaje_desde_calle_seleccion_y_polvorin_con_reinicio()
    local Street = require("src.ui.street_view")
    local Polvorin = require("src.ui.polvorin_view")
    local function restart() Looks.set(nil) end
    local function equip_on(view, character, id)
        for _ = 1, #Characters.order do
            if Characters.order[view.char_i] == character then break end
            view:keypressed("e")
        end
        t.eq(Characters.order[view.char_i], character, "la pantalla muestra a " .. character)
        local x = tile(view, id)
        view.row, view.col = x.row, x.col
        view:keypressed("return")
    end
    local function only_viuda(hat, why)
        restart()
        local p = Save.load_progress()
        t.eq(p.equipped.viuda and p.equipped.viuda.hat, hat, "La Viuda " .. why)
        for _, id in ipairs(Characters.order) do
            if id ~= "viuda" then t.eq(p.equipped[id], nil, id .. " sin tocar " .. why) end
            t.eq(Looks.get(id).hat, id == "viuda" and hat or nil, "Looks de " .. id .. " " .. why)
        end
    end
    with_tmp("version=4\nbest.tahur=9\nunlocked.hat_bombin=1\nunlocked.hat_chistera=1\nunlocked.hat_mapache=1\n", function()
        -- Calle: letrero de aspectos (sin personaje, abre con el primero)
        Street:enter(1)
        local go = catch_switch(function() Street:open_menu("looks") end)
        t.eq(go.screen, View)
        View:enter(unpack(go.args, 1, 7))
        t.eq(go.args[4], "street")
        equip_on(View, "viuda", "hat_bombin")
        only_viuda("hat_bombin", "desde la calle")
        -- Selección: A abre los aspectos con el personaje marcado
        Select:enter(1)
        go = catch_switch(function() Select:keypressed("a") end)
        t.eq(go.screen, View)
        View:enter(unpack(go.args, 1, 7))
        for _, id in ipairs({ "chico", "tahur", "juana" }) do
            equip_on(View, id, "hat_chistera")
            equip_on(View, "viuda", "hat_bombin")
        end
        restart()
        local p = Save.load_progress()
        t.eq(p.equipped.viuda.hat, "hat_bombin", "La Viuda conserva el suyo tras vestir a los demás")
        for _, id in ipairs({ "chico", "tahur", "juana" }) do t.eq(p.equipped[id].hat, "hat_chistera", id) end
        -- Polvorín: una zona abre la selección en su modo y desde ella los aspectos
        Polvorin:enter(1)
        go = catch_switch(function() Polvorin:keypressed("1") end)
        t.eq(go.screen, Select)
        Select:enter(unpack(go.args, 1, 7))
        go = catch_switch(function() Select:keypressed("a") end)
        View:enter(unpack(go.args, 1, 7))
        -- Aquí La Viuda lleva Bombín y los otros tres Chistera; el Gorro de mapache no lo lleva nadie,
        -- así que una escritura compartida desde este camino cambiaría a alguien y se vería.
        equip_on(View, "viuda", "hat_mapache")
        restart()
        p = Save.load_progress()
        t.eq(p.equipped.viuda.hat, "hat_mapache", "La Viuda cambia desde el Polvorín")
        for _, id in ipairs({ "chico", "tahur", "juana" }) do
            t.eq(p.equipped[id].hat, "hat_chistera", id .. " sin tocar desde el Polvorín")
            t.eq(Looks.get(id).hat, "hat_chistera", "Looks de " .. id .. " desde el Polvorín")
        end
        t.eq(Looks.get("viuda").hat, "hat_mapache")
        -- Reinicio: pantallas nuevas leen cada personaje por separado
        for _, id in ipairs({ "chico", "tahur", "juana" }) do
            View:enter(1, "revolver", id)
            t.truthy(tile(View, "hat_chistera").equipped, id .. " sigue con Chistera")
            t.eq(tile(View, "hat_mapache").equipped, false, id .. " sin Mapache")
        end
        View:enter(1, "revolver", "viuda")
        t.truthy(tile(View, "hat_mapache").equipped)
        t.eq(tile(View, "hat_chistera").equipped, false)
        t.eq(tile(View, "hat_bombin").equipped, false)
    end)
    with_tmp("version=4\nbest.tahur=9\nunlocked.hat_bombin=1\n", function()
        -- cadena completa solo con La Viuda: nadie más cambia
        View:enter(1, "revolver", "viuda")
        equip_on(View, "viuda", "hat_bombin")
        only_viuda("hat_bombin", "tras reiniciar")
    end)
end
function S.test_la_seleccion_abre_con_lo_ultimo_elegido()
    with_tmp("version=4\nbest.chico=7\n", function()
        Select:enter(1)
        t.eq(Select.character, nil, "sin elección previa no marca ninguno")
        t.eq(catch_switch(function() Select:keypressed("return") end), nil, "Intro sin último no hace nada")
        t.truthy(Select:set_weapon("carbine"))
        local go = catch_switch(function() Select:keypressed("3") end)
        t.eq(go.args[1].character.id, "viuda")
        local p = Save.load_progress()
        t.eq(p.last.character, "viuda"); t.eq(p.last.weapon, "carbine")
        Select:enter(2)
        t.eq(Select.weapon, "carbine", "recuerda el arma")
        t.eq(Select.character, "viuda", "recuerda el personaje")
        go = catch_switch(function() Select:keypressed("return") end)
        t.eq(go.args[1].character.id, "viuda", "Intro elige al último")
        t.eq(go.args[1].weapon_id, "carbine")
        -- la pantalla de aspectos abre con el último personaje
        go = catch_switch(function() Select:keypressed("a") end)
        t.eq(go.args[3], "viuda")
        View:enter(1, "carbine")
        t.eq(Characters.order[View.char_i], "viuda", "sin personaje, el último")
        -- el arma que llega de los aspectos manda sobre la guardada
        Select:enter(3, "revolver")
        t.eq(Select.weapon, "revolver")
    end)
end

function S.test_arma_bloqueada_o_desconocida_guardada_vuelve_al_revolver()
    with_tmp("version=4\nbest.chico=2\nlast.character=chico\nlast.weapon=gatling\n", function()
        Select:enter(1)
        t.eq(Select.weapon, "revolver", "la Trilladora está bloqueada con racha 2")
        t.eq(Select.character, "chico")
    end)
    with_tmp("version=4\nlast.character=nadie\nlast.weapon=lanza\n", function()
        Select:enter(1)
        t.eq(Select.weapon, "revolver"); t.eq(Select.character, nil)
    end)
end

return S
