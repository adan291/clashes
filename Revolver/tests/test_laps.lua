local t = require("tests.t")
local Laps = require("src.ui.laps")
local Duel = require("src.rules.duel")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")
local S = {}

local function fire(who, slot) return { type = "fire", who = who, slot = slot, bullet = "plomo" } end

function S.test_marks_fired_slots_per_side()
    local s = Laps.new()
    t.eq(Laps.apply(s, fire("player", 3)), false)
    Laps.apply(s, fire("rival", 2))
    t.eq(s.player[3], true)
    t.eq(s.player[2], nil)
    t.eq(s.rival[2], true)
end

function S.test_slot_six_completes_lap_and_clears()
    local s = Laps.new()
    Laps.apply(s, fire("player", 4))
    Laps.apply(s, fire("player", 5))
    t.eq(Laps.apply(s, fire("player", 6)), true)
    t.eq(next(s.player), nil, "sin marcas tras la vuelta")
end

function S.test_spin_clears_that_side_only()
    local s = Laps.new()
    Laps.apply(s, fire("player", 1))
    Laps.apply(s, fire("rival", 1))
    t.eq(Laps.apply(s, { type = "spin", who = "player", slot = 4 }), false)
    t.eq(next(s.player), nil)
    t.eq(s.rival[1], true)
end

-- Con eventos reales del duelo: las marcas son las recámaras disparadas desde el último giro o la
-- última 6, y nunca incluyen la recámara que va a disparar.
function S.test_real_duel_marks_match_fires()
    for seed = 1, 30 do
        local d, evs = Duel.new(Characters.chico, Rivals.forastero, seed)
        local s = Laps.new()
        local expected = {}
        local function feed(list)
            for _, ev in ipairs(list) do
                Laps.apply(s, ev)
                if ev.who == "player" and ev.type == "spin" then expected = {} end
                if ev.who == "player" and ev.type == "fire" then
                    expected[ev.slot] = ev.slot ~= 6 or nil
                    if ev.slot == 6 then expected = {} end
                end
            end
        end
        feed(evs)
        for _ = 1, 12 do
            if d:is_over() then break end
            -- Sin balas (Spec 003 R2.2) recarga; el giro tras recargar empieza vuelta nueva.
            feed(d:must_reload() and d:player_reload_close(d:player_reload_start()) or d:player_fire())
            if d.phase == "rival" then feed(d:rival_turn()) end
            for slot = 1, 6 do t.eq(s.player[slot], expected[slot]) end
            if not d:is_over() then t.eq(s.player[d.player.cylinder.pointer], nil, "la actual no está marcada") end
        end
    end
end

return S
