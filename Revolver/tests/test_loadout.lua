local t = require("tests.t")
local Bandolier = require("src.rules.bandolier")
local Loadout = require("src.rules.loadout")
local Rng = require("src.rules.rng")
local Characters = require("src.data.characters")
local RunData = require("src.data.run")

local S = {}

local function same_list(a, b)
    if #a ~= #b then return false end
    for i = 1, math.max(#a, #b, 6) do
        if (a[i] or false) ~= (b[i] or false) then return false end
    end
    return true
end

local function raises(fn)
    return not pcall(fn)
end

-- Datos (R1.1, R1.2)

function S.test_cartucheras_iniciales_segun_diseno()
    t.eq(RunData.bandolier_max, 10)
    local chico = Bandolier.new(Characters.chico.bandolier)
    t.eq(chico:size(), 5) -- D-123
    t.eq(chico:count("plomo"), 4); t.eq(chico:count("rebote"), 0); t.eq(chico:count("fogueo"), 1)
    local tahur = Bandolier.new(Characters.tahur.bandolier)
    t.eq(tahur:size(), 5)
    t.eq(tahur:count("plomo"), 4); t.eq(tahur:count("fogueo"), 1)
    t.eq(tahur:count("doble"), 0); t.eq(tahur:count("rebote"), 0)
end

function S.test_carga_inicial_sale_de_la_cartuchera()
    for _, id in ipairs(Characters.order) do
        local c = Characters[id]
        local l = Loadout.new(Bandolier.new(c.bandolier), c.bullets)
        t.truthy(l:is_valid(), id)
        t.truthy(same_list(l:bullets(), c.bullets), "la carga inicial se conserva entera: " .. id)
    end
end

-- Cartuchera

function S.test_cartuchera_tope()
    local b = Bandolier.new({ "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" })
    t.truthy(b:add("plata"), "la décima cabe")
    t.eq(b:size(), 10); t.truthy(b:is_full())
    t.eq(b:add("fuego"), false, "la undécima no cabe")
    t.eq(b:size(), 10); t.eq(b:count("fuego"), 0)
    t.truthy(raises(function() Bandolier.new({ "a", "a", "a", "a", "a", "a", "a", "a", "a", "a", "a" }) end))
end

function S.test_cartuchera_quitar_y_recuentos()
    local b = Bandolier.new({ "plomo", "rebote", "plomo" })
    t.eq(b:remove(2), "rebote")
    t.eq(b:count("rebote"), 0); t.eq(b:count("plomo"), 2)
    t.eq(b:remove(9), nil, "posición inexistente")
    t.eq(b:remove(0), nil)
    t.eq(b:size(), 2)
    local l = b:list()
    l[1] = "plata"
    t.eq(b:list()[1], "plomo", "list devuelve una copia")
end

function S.test_cartuchera_no_modifica_los_datos()
    local b = Bandolier.new(Characters.chico.bandolier)
    b:remove(1); b:add("plata")
    t.eq(#Characters.chico.bandolier, 5)
    t.eq(Characters.chico.bandolier[1], "plomo")
end

-- Carga (R2.2, R2.4)

function S.test_carga_valida()
    local b = Bandolier.new({ "plomo", "plomo", "rebote" })
    local l = Loadout.new(b)
    t.truthy(same_list(l:bullets(), { false, false, false, false, false, false }), "sin previa, vacía")
    t.truthy(l:place(1, "plomo")); t.truthy(l:place(4, "plomo")); t.truthy(l:place(6, "rebote"))
    t.truthy(l:is_valid())
    t.truthy(same_list(l:bullets(), { "plomo", false, false, "plomo", false, "rebote" }))
    t.eq(#l:left_out(), 0)
end

function S.test_carga_invalida_no_cambia_estado()
    local b = Bandolier.new({ "plomo", "rebote" })
    local l = Loadout.new(b, { "plomo", "rebote", false, false, false, false })
    local before = l:bullets()
    t.eq(l:place(3, "plomo"), false, "repetida más veces de las que se tiene")
    t.eq(l:place(3, "plata"), false, "bala que no se posee")
    t.eq(l:place(7, "plomo"), false, "recámara inexistente")
    t.eq(l:place(0, "plomo"), false)
    t.truthy(same_list(l:bullets(), before), "estado igual tras rechazos")
    -- Sustituir en la misma recámara sí vale: la bala vieja vuelve a la cartuchera.
    t.truthy(l:place(1, "plomo"))
    t.truthy(l:place(2, "plomo") == false)
end

function S.test_mover_bala_exige_vaciar_antes()
    local b = Bandolier.new({ "doble" })
    local l = Loadout.new(b, { "doble", false, false, false, false, false })
    t.eq(l:place(5, "doble"), false, "una bala solo está en una recámara")
    t.eq(l:clear(1), "doble")
    t.truthy(l:place(5, "doble"))
    t.eq(l:clear(2), false, "vaciar una vacía")
    t.eq(l:clear(8), nil)
end

function S.test_balas_fuera()
    local b = Bandolier.new(Characters.chico.bandolier)
    local l = Loadout.new(b, Characters.chico.bullets)
    local out = l:left_out()
    t.eq(#out, 0, "sin reserva (D-123)")
    l:clear(3)
    out = l:left_out()
    t.eq(#out, 1)
    t.eq(out[1], "fogueo")
    l:clear(4)
    out = l:left_out()
    t.eq(#out, 2)
    t.eq(out[1], "plomo"); t.eq(out[2], "fogueo")
end

-- Carga previa con balas que faltan (R2.3)

function S.test_previa_con_balas_que_faltan()
    local b = Bandolier.new({ "plomo", "rebote" })
    local l = Loadout.new(b, { "plata", "plomo", "plomo", "rebote", false, "rebote" })
    t.truthy(same_list(l:bullets(), { false, "plomo", false, "rebote", false, false }),
        "se quedan las primeras que se poseen, el resto vacías")
    t.truthy(l:is_valid())
end

function S.test_previa_no_se_modifica()
    local prev = { "plomo", false, false, false, false, false }
    local l = Loadout.new(Bandolier.new({ "plomo" }), prev)
    l:clear(1)
    t.eq(prev[1], "plomo")
    local out = l:bullets()
    out[2] = "plata"
    t.eq(l:bullets()[2], false, "bullets devuelve una copia")
end

-- Datos (R1.4)

function S.test_ida_y_vuelta()
    local b = Bandolier.new(Characters.tahur.bandolier)
    b:add("plata"); b:add("fuego")
    local l = Loadout.new(b, Characters.tahur.bullets)
    l:clear(2); l:place(6, "plata")

    local data = { character = "tahur", bandolier = b:to_data(), loadout = l:to_data() }
    local b2 = Bandolier.from_data(data.bandolier)
    local l2 = Loadout.from_data(b2, data.loadout)
    t.truthy(same_list(b2:list(), b:list()), "cartuchera igual")
    t.eq(b2.max, b.max)
    t.truthy(same_list(l2:bullets(), l:bullets()), "carga igual")
    t.truthy(same_list(l2:left_out(), l:left_out()), "balas fuera iguales")
    -- Los datos son solo tablas, cadenas, números y false.
    for _, v in ipairs(data.loadout) do t.truthy(v == false or type(v) == "string") end
    for _, v in ipairs(data.bandolier.bullets) do t.eq(type(v), "string") end
end

function S.test_from_data_rechaza_datos_malos()
    local b = Bandolier.new({ "plomo" })
    t.truthy(raises(function() Loadout.from_data(b, { "plomo", "plomo", false, false, false, false }) end))
    t.truthy(raises(function() Loadout.from_data(b, { 3, false, false, false, false, false }) end))
    t.truthy(raises(function() Bandolier.from_data({}) end))
end

-- Propiedad: con operaciones al azar la carga siempre es válida, los rechazos no cambian
-- nada y cartuchera = tambor + fuera (R2.2, R2.4).
function S.test_propiedad_operaciones_al_azar()
    local ids = { "plomo", "rebote", "fogueo", "doble", "plata" }
    for seed = 1, 200 do
        local rng = Rng.new(seed)
        local list = {}
        for i = 1, rng:random(10) do list[i] = ids[rng:random(#ids)] end
        local b = Bandolier.new(list)
        local l = Loadout.new(b)
        for _ = 1, 30 do
            local slot = rng:random(6)
            local before = l:bullets()
            if rng:random(3) == 1 then
                l:clear(slot)
            else
                if not l:place(slot, ids[rng:random(#ids)]) then
                    t.truthy(same_list(l:bullets(), before), "rechazo sin cambios, semilla " .. seed)
                end
            end
            t.truthy(l:is_valid(), "siempre válida, semilla " .. seed)
            local loaded = 0
            for _, v in ipairs(l:bullets()) do if v then loaded = loaded + 1 end end
            t.eq(loaded + #l:left_out(), b:size(), "tambor + fuera = cartuchera, semilla " .. seed)
        end
        local l2 = Loadout.from_data(Bandolier.from_data(b:to_data()), l:to_data())
        t.truthy(same_list(l2:bullets(), l:bullets()), "ida y vuelta, semilla " .. seed)
    end
end

return S
