-- Spec 013 R4.3 y R4.8 (tarea 9): botón "[G] Palanca: saltar X", recámara marcada al saltar, línea
-- de registro y la tecla G sin otro uso en el duelo ni en la recarga con ningún arma.
local t = require("tests.t")
local Run = require("src.rules.run")
local Weapons = require("src.data.weapons")
local DuelView = require("src.ui.duel_view")
local LoadView = require("src.ui.load_view")
local Text = require("src.ui.text")
local S, SEED = {}, 3
local function view(char, weapon)
    local run = Run.new(char, weapon, SEED)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, SEED); v:skip()
    if run.duel:can_choose_spin() then -- El Tahúr elige dónde se para el tambor
        v:keypressed("1"); v:skip()
    end
    return v, run.duel
end
local function with_key(v, key)
    local out = {}
    for _, b in ipairs(v:buttons()) do if b.key == key then out[#out + 1] = b end end
    return out
end
local function lines_of(events)
    return Text.describe(events, { rival = "R" })
end
function S.test_boton_con_la_bala_que_salta()
    local v, d = view("tahur", "carbine")
    t.truthy(not d:can_spin(), "la Carabina no gira")
    t.truthy(d:can_lever())
    local cyl = d.player.cylinder
    local g = with_key(v, "g")
    t.eq(#g, 1)
    t.eq(g[1].label, Text.lever_button(DuelView.shot_names(d, 1)))
    t.eq(g[1].label, "[G] Palanca: saltar " .. Text.bullet_name(cyl:get(cyl.pointer)))
    t.eq(Text.lever_button("vacía"), "[G] Palanca: saltar vacía")
end
function S.test_g_salta_marca_la_recamara_y_no_repite()
    local v, d = view("tahur", "carbine")
    local cyl = d.player.cylinder
    local slot, bullet = cyl.pointer, cyl:live(cyl.pointer)
    t.truthy(bullet ~= nil)
    v:keypressed("g")
    local a = v.anim
    a:update(0.01) -- empieza el paso del evento lever
    t.eq(a.shown.player.spent[slot], true, "se ve gastada al llegar el evento")
    t.eq(a.landed.player and a.landed.player.slot, slot, "la recámara saltada parpadea")
    v:skip()
    t.truthy(cyl:is_spent(slot)); t.truthy(a.shown.player.spent[slot], "se ve gastada")
    t.eq(a.shown.player.pointer, cyl.pointer, "el tambor mostrado avanza")
    t.eq(d.phase, "player", "el turno sigue")
    t.eq(#with_key(v, "g"), 0, "una por turno: G ya no hace nada")
    local n = #d.actions
    v:keypressed("g")
    t.eq(#d.actions, n, "pulsar G otra vez no cambia nada")
    t.eq(#with_key(v, "space"), 1, "puede disparar")
end
function S.test_linea_de_registro()
    local lines = lines_of({ { type = "lever", who = "player", slot = 3, bullet = "plomo" } })
    t.eq(lines[1], "Saltas el Plomo de la recámara 3 con la palanca.")
    t.eq(Text.lever_log({ slot = 2, bullet = "punta_hueca" }), "Saltas la Punta hueca de la recámara 2 con la palanca.")
    t.eq(Text.lever_log({ slot = 4 }), "Saltas la recámara 4, sin bala, con la palanca.")
end
-- R4.3: en el duelo, G es girar o palanca, nunca las dos, y con ningún arma hay otro botón con G.
function S.test_g_en_el_duelo_con_cada_arma()
    for _, id in ipairs(Weapons.order) do
        for _, char in ipairs({ "chico", "tahur" }) do
            local v, d = view(char, id)
            local g = with_key(v, "g")
            t.truthy(#g <= 1, id .. " " .. char .. ": un solo botón con G")
            t.truthy(not (d:can_spin() and d:can_lever()), id .. ": girar y palanca no coinciden")
            if d:can_lever() then
                t.eq(id, "carbine")
                t.truthy(g[1].label:find("Palanca", 1, true) ~= nil)
            elseif d:can_spin() then
                t.truthy(g[1].label:find("Girar", 1, true) ~= nil, id)
            else
                t.eq(#g, 0, id .. ": sin girar ni palanca, G no hace nada")
            end
        end
    end
end
-- R4.3: en la recarga, G solo es "Cerrar sin girar" con armas que giran al recargar; con la
-- Carabina no hace nada.
function S.test_g_en_la_recarga_con_cada_arma()
    for _, id in ipairs(Weapons.order) do
        local run = Run.new("chico", id, SEED)
        run.opponent.condition = nil
        assert(run:close_and_spin())
        local d = run.duel
        if d:can_choose_spin() then d:player_choose_spin(1) end
        local closed = false
        local lv = setmetatable({}, { __index = LoadView })
        lv:enter(run, SEED, { load = d:player_reload_start(), on_close = function() closed = true end })
        local w = Weapons[id]
        t.eq(lv:shows_hold(), (w.spin_on_reload and w.hold_spin_cost ~= nil) or false, id)
        if not lv:shows_hold() then
            local n, phase = #d.actions, d.phase
            lv:keypressed("g")
            t.truthy(not closed, id .. ": G no cierra la recarga")
            t.eq(#d.actions, n, id); t.eq(d.phase, phase, id)
            t.eq(lv.msg, nil, id .. ": ni avisa")
        end
    end
    t.truthy(not Weapons.carbine.spin_on_reload, "la Carabina no gira al recargar")
end
return S
