-- Spec 016 tarea 7 (R10): en "Ahora", "Luego" e "Intención" la marca de mejora del Armero va junto a su
-- bala, no al final de la frase ("Plomo (+1) + Plomo (+1) + Fogueo", no "... de escudo +1").
local t = require("tests.t")
local Run = require("src.rules.run")
local Text = require("src.ui.text")
local DuelView = require("src.ui.duel_view")
local S = {}

local function view_of(run, events, seed)
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, seed)
    v:skip()
    return v
end

local function ends_with_mark(s)
    return s:match("%+%d+%s*$") ~= nil
end

function S.test_las_marcas_en_las_funciones_de_texto()
    local up = { plomo = 1, fogueo = 2 }
    t.eq(Text.bullet_name_marked("plomo", up), "Plomo (+1)")
    t.eq(Text.bullet_name_marked("rebote", up), "Rebote")
    t.eq(Text.bullet_name_marked("plomo", nil), "Plomo")
    t.eq(Text.with_upgrade_mark("Plomo: 4 de daño", "plomo", up), "Plomo (+1): 4 de daño")
    t.eq(Text.with_upgrade_mark("Plomo (+1): 4 de daño", "plomo", up), "Plomo (+1): 4 de daño", "no la repite")
    t.eq(Text.with_upgrade_mark("Plomo +2", "plomo", up), "Plomo (+1) +2", "tras el nombre, antes de otras marcas")
    t.eq(Text.with_upgrade_mark("Rebote: 2 de daño", "rebote", up), "Rebote: 2 de daño", "sin mejora, igual")
    local vol = { count = 3, shots = { { bullet = "plomo" }, { bullet = "plomo" }, { bullet = "fogueo" } },
        total = 4, absorbed = 0, dodged = 0, shield = 8 }
    t.eq(Text.volley_desc(vol, { target = "rival", upgrades = { plomo = 1 } }),
        "Un disparo de 3: Plomo (+1) + Plomo (+1) + Fogueo; 4 de daño en total; +8 de escudo")
    t.eq(Text.volley_desc(vol, { target = "rival", upgrades = up }),
        "Un disparo de 3: Plomo (+1) + Plomo (+1) + Fogueo (+2); 4 de daño en total; +8 de escudo")
    t.eq(Text.volley_desc(vol), "Un disparo de 3: Plomo + Plomo + Fogueo; 4 de daño en total; +8 de escudo", "sin mejoras, igual")
end

-- Trilladora, ráfaga Plomo + Plomo + Fogueo con la mejora del Plomo.
function S.test_la_rafaga_con_plomo_mejorado_pone_la_marca_junto_a_cada_plomo()
    local run = Run.new("viuda", "gatling", 3)
    run.upgrades.plomo = 1
    local events = run:close_and_spin()
    local d = run.duel
    d.turn = 2 -- fuera del primer turno de un solo disparo
    d.player.cylinder.pointer = 1
    local v = view_of(run, events, 3)
    local now = DuelView.panel_texts(v).now
    t.truthy(now:find("Un disparo de 3: Plomo (+1) + Plomo (+1) + Fogueo", 1, true), now)
    t.truthy(not ends_with_mark(now), "no termina en una marca suelta: " .. now)
    -- sin la mejora, el texto de siempre
    local plain = Run.new("viuda", "gatling", 3)
    local pe = plain:close_and_spin()
    plain.duel.turn = 2
    plain.duel.player.cylinder.pointer = 1
    local pnow = DuelView.panel_texts(view_of(plain, pe, 3)).now
    t.truthy(pnow:find("Un disparo de 3: Plomo + Plomo + Fogueo", 1, true), pnow)
    t.eq(pnow:find("(+", 1, true), nil)
end

-- Un solo disparo: "Ahora", "Luego" e "Intención" (Luego usa el mismo texto corto).
function S.test_un_disparo_con_plomo_mejorado()
    local run = Run.new("chico", "carbine", 3)
    run.upgrades.plomo = 1
    run.upgrades.fogueo = 1
    local events = run:close_and_spin()
    run.duel.player.cylinder.pointer = 1
    local texts = DuelView.panel_texts(view_of(run, events, 3))
    t.truthy(texts.now:find("Plomo (+1):", 1, true), texts.now)
    t.truthy(not ends_with_mark(texts.now), texts.now)
    t.truthy(texts.later:find("^Plomo") or texts.later:find("^Fogueo"), texts.later)
    -- el Fogueo mejorado: "Fogueo (+1): 7 de escudo"
    local fog = Run.new("chico", "carbine", 3)
    fog.upgrades.fogueo = 1
    local fe = fog:close_and_spin()
    fog.duel.player.cylinder.pointer = 3
    local ftext = DuelView.panel_texts(view_of(fog, fe, 3)).now
    t.truthy(ftext:find("Fogueo (+1)", 1, true), ftext)
end

return S
