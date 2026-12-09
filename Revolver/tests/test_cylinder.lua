local t = require("tests.t")
local Rng = require("src.rules.rng")
local Cylinder = require("src.rules.cylinder")

local S = {}

local function sample()
    return Cylinder.new({ "plomo", "plomo", "rebote", "fogueo", "plomo" })
end

function S.test_new_has_six_slots_and_pointer_one()
    local c = sample()
    t.eq(#c.slots, 6)
    t.eq(c.pointer, 1)
    t.eq(c:get(6), nil, "la sexta es vacía")
    t.eq(c:empty_count(), 1)
end

function S.test_new_copies_input()
    local src = { "plomo" }
    local c = Cylinder.new(src)
    c:set(1, "doble")
    t.eq(src[1], "plomo")
end

function S.test_fire_advance_goes_6_to_1()
    local c = sample()
    local order = {}
    for _ = 1, 7 do
        local bullet, idx = c:fire_advance()
        order[#order + 1] = idx .. ":" .. tostring(bullet)
    end
    t.eq(table.concat(order, " "), "1:plomo 2:plomo 3:rebote 4:fogueo 5:plomo 6:nil 1:plomo")
    t.eq(c.pointer, 2)
end

function S.test_peek_looks_ahead_and_wraps()
    local c = sample()
    c.pointer = 5
    t.eq(c:current(), "plomo")
    t.eq(c:peek(1), nil)
    t.eq(c:peek(2), "plomo")
    t.eq(c.pointer, 5, "peek no mueve el puntero")
end

function S.test_spin_keeps_slot_order()
    local c = sample()
    local before = table.concat({ tostring(c:get(1)), tostring(c:get(2)), tostring(c:get(3)), tostring(c:get(4)), tostring(c:get(5)), tostring(c:get(6)) }, ",")
    local rng = Rng.new(7)
    for _ = 1, 50 do
        local p = c:spin(rng)
        t.truthy(p >= 1 and p <= 6)
        t.eq(c.pointer, p)
    end
    local after = table.concat({ tostring(c:get(1)), tostring(c:get(2)), tostring(c:get(3)), tostring(c:get(4)), tostring(c:get(5)), tostring(c:get(6)) }, ",")
    t.eq(after, before)
end

function S.test_same_seed_same_spins()
    local a, b = sample(), sample()
    local ra, rb = Rng.new(123), Rng.new(123)
    for _ = 1, 30 do t.eq(a:spin(ra), b:spin(rb)) end
end

function S.test_different_seed_differs()
    local ra, rb = Rng.new(1), Rng.new(2)
    local same = true
    for _ = 1, 20 do
        if ra:random(6) ~= rb:random(6) then same = false end
    end
    t.truthy(not same, "semillas distintas deberían dar secuencias distintas")
end

function S.test_spin_distribution_is_roughly_uniform()
    local c = sample()
    local rng = Rng.new(2024)
    local counts = { 0, 0, 0, 0, 0, 0 }
    local n = 6000
    for _ = 1, n do
        local p = c:spin(rng)
        counts[p] = counts[p] + 1
    end
    for i = 1, 6 do t.near(counts[i], n / 6, 150, "recámara " .. i) end
end

function S.test_gastada_dispara_como_vacia_y_conserva_la_bala()
    local c = sample() -- plomo, plomo, rebote, fogueo, plomo, vacía
    t.eq(c:live_count(), 5)
    t.truthy(c:spend(1), "gasta la 1")
    t.truthy(not c:spend(1), "ya estaba gastada")
    t.truthy(not c:spend(6), "una vacía no se gasta")
    t.truthy(c:is_spent(1)); t.truthy(not c:is_spent(2))
    t.eq(c:get(1), "plomo", "la bala sigue en la recámara")
    t.eq(c:live(1), nil); t.eq(c:current(), nil)
    t.eq(c:spent_count(), 1); t.eq(c:empty_count(), 1); t.eq(c:live_count(), 4)
    local bullet, idx, was_spent = c:fire_advance()
    t.eq(bullet, nil); t.eq(idx, 1); t.truthy(was_spent)
    t.eq(c.pointer, 2, "el puntero avanza")
    local b2, _, w2 = c:fire_advance()
    t.eq(b2, "plomo"); t.truthy(not w2)
    t.truthy(not c:is_spent(2), "fire_advance no gasta: lo decide el duelo")
    c:set(1, "doble")
    t.truthy(not c:is_spent(1), "poner una bala limpia la recámara")
end

function S.test_rng_state_roundtrip()
    local rng = Rng.new(5)
    rng:random(6)
    local state = rng:get_state()
    local x = rng:random(1000)
    rng:set_state(state)
    t.eq(rng:random(1000), x)
end

return S
