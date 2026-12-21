-- La Viuda y El Predicador (Spec 003, R7.1 a R7.4).
local t = require("tests.t")
local Duel = require("src.rules.duel")
local Bot = require("src.rules.bot")
local Text = require("src.ui.text")
local Characters = require("src.data.characters")
local Rivals = require("src.data.rivals")

local S = {}

local EMPTY = { false, false, false, false, false, false }

-- Rival que no dispara nunca (sin balas cargadas: solo clic, D-039) y con mucha vida.
local function dummy()
    return { name = "R", hp = 50, bullets = EMPTY }
end

local function pdef(bullets, trait, extra)
    local d = { name = "P", hp = 10, bullets = bullets, trait = trait }
    for k, v in pairs(extra or {}) do d[k] = v end
    return d
end

local function duel(player, seed)
    local d = Duel.new(player, dummy(), seed or 1)
    d.player.cylinder.pointer = 1
    d.rival.cylinder.pointer = 1
    return d
end

-- Dispara el jugador y juega el turno del rival. Devuelve los eventos del disparo del jugador.
local function shoot(d)
    local ev = d:player_fire()
    if d.phase == "rival" then d:rival_turn() end
    return ev
end

local function find(events, type_, extra)
    for _, ev in ipairs(events) do
        if ev.type == type_ then
            local ok = true
            for k, v in pairs(extra or {}) do
                if ev[k] ~= v then ok = false end
            end
            if ok then return ev end
        end
    end
    return nil
end

local function damages(events)
    local out = {}
    for _, ev in ipairs(events) do
        if ev.type == "damage" and ev.target == "rival" then out[#out + 1] = ev.amount end
    end
    return table.concat(out, ",")
end

local function same_list(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do
        if (a[i] or false) ~= (b[i] or false) then return false end
    end
    return true
end

local function snapshot(d)
    local p, c = d.player, d.player.cylinder
    local parts = { d.phase, d.spins_left, d.turn, #d.history, p.hp, p.shield, p.burn_turns, #p.fuses,
        p.next_bonus, c.pointer, d.rng:get_state(), tostring(p.last_fired) }
    for i = 1, c:size() do parts[#parts + 1] = tostring(c:get(i)) .. (c:is_spent(i) and "*" or "") end
    return table.concat(parts, "|")
end

local function spend_all(cyl)
    for i = 1, cyl:size() do cyl:spend(i) end
end

-- R7.3: datos de DISENO.md / propuesta 003, sección 2.

function S.test_datos_de_la_viuda_y_el_predicador()
    local v, p = Characters.viuda, Characters.predicador
    t.eq(v.name, "La Viuda"); t.eq(v.hp, 18); t.eq(v.trait.kind, "free_forced_reload")
    t.truthy(same_list(v.bandolier, { "plomo", "plomo", "plomo", "fogueo", "fogueo", "fuego", "punta_hueca" }), "cartuchera de La Viuda")
    t.truthy(same_list(v.bullets, { "plomo", "fuego", "plomo", "punta_hueca", "fogueo", "plomo" }), "carga de La Viuda")
    t.eq(p.name, "El Predicador"); t.eq(p.hp, 18); t.eq(p.trait.kind, "chain_bonus"); t.eq(p.chain_bonus, 2)
    t.truthy(same_list(p.bandolier, { "plomo", "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble" }), "cartuchera de El Predicador")
    t.truthy(same_list(p.bullets, { "plomo", "plomo", "plomo", "fogueo", "fogueo", "doble" }), "carga de El Predicador")
    for _, id in ipairs({ "viuda", "predicador" }) do
        local ch = Characters[id]
        local left = {}
        for _, b in ipairs(ch.bandolier) do left[b] = (left[b] or 0) + 1 end
        for slot = 1, 6 do
            local b = ch.bullets[slot]
            t.truthy(b, id .. ": recámara " .. slot .. " cargada")
            left[b] = left[b] - 1
            t.truthy(left[b] >= 0, id .. ": " .. b .. " sale de la cartuchera")
        end
        local reserve = 0
        for _, n in pairs(left) do reserve = reserve + n end
        t.eq(reserve, 1, id .. ": una de reserva")
        t.truthy(type(ch.trait_text) == "string" and #ch.trait_text > 0, id .. ": texto del rasgo")
    end
end

-- R7.2: El Predicador.

function S.test_predicador_cadena_suma_sin_acumular()
    local d = duel(Characters.predicador)
    local e1 = shoot(d)
    t.eq(damages(e1), "3", "primer Plomo sin cadena"); t.eq(find(e1, "trait"), nil)
    local e2 = shoot(d)
    t.eq(damages(e2), "5", "segundo Plomo +2")
    local tr = find(e2, "trait", { trait = "chain_bonus" })
    t.truthy(tr, "evento trait"); t.eq(tr.amount, 2); t.eq(tr.bullet, "plomo"); t.eq(tr.who, "player"); t.eq(tr.slot, 2)
    t.eq(damages(shoot(d)), "5", "tercer Plomo: +2, no +4")
    local e4 = shoot(d)
    t.eq(find(e4, "shield").amount, 6, "Fogueo tras Plomo: sin cadena"); t.eq(find(e4, "trait"), nil)
    local e5 = shoot(d)
    t.eq(find(e5, "shield").amount, 8, "Fogueo tras Fogueo: +2 de escudo")
    local e6 = shoot(d)
    t.eq(damages(e6), "2,2", "Doble tras Fogueo: sin cadena")
end

function S.test_predicador_doble_al_primer_impacto_y_valor_por_defecto()
    -- Sin chain_bonus en la definición se usa el de src/data/characters.lua.
    local d = duel(pdef({ "doble", "doble", false, false, false, false }, "chain_bonus"))
    t.eq(damages(shoot(d)), "2,2")
    t.eq(damages(shoot(d)), "4,2", "+2 solo al primer impacto")
end

function S.test_predicador_rebote_dinamita_y_plata()
    local d = duel(pdef({ "rebote", "rebote", false, false, false, false }, "chain_bonus"))
    t.eq(damages(shoot(d)), "2")
    t.eq(damages(shoot(d)), "6", "Rebote 2 + bonus 2 + cadena 2")
    t.eq(d.player.next_bonus, 2, "el bonus que deja Rebote no cambia")

    d = duel(pdef({ "dinamita", "dinamita", false, false, false, false }, "chain_bonus"))
    t.eq(find(shoot(d), "fuse").amount, 6)
    t.eq(find(shoot(d), "fuse").amount, 8, "cadena suma al daño de la mecha")

    -- Plata: 2 + 1 por disparo previo; la cadena (+2) va fuera del tope (D-041).
    d = duel(pdef({ "plata", "plata", false, false, false, false }, "chain_bonus"))
    t.eq(damages(shoot(d)), "2")
    t.eq(damages(shoot(d)), "5", "Plata con un disparo previo y cadena")
end

function S.test_predicador_clic_rompe_la_cadena()
    local d = duel(pdef({ "plomo", false, "plomo", "plomo", "plomo", "plomo" }, "chain_bonus"))
    t.eq(damages(shoot(d)), "3")
    t.truthy(find(shoot(d), "click"), "vacía")
    t.eq(damages(shoot(d)), "3", "tras vacía, sin cadena")
    t.eq(damages(shoot(d)), "5", "la cadena vuelve a empezar")

    d = duel(pdef({ "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }, "chain_bonus"))
    d.player.cylinder:spend(2)
    t.eq(damages(shoot(d)), "3")
    t.truthy(find(shoot(d), "click"), "gastada")
    t.eq(damages(shoot(d)), "3", "tras gastada, sin cadena")
end

function S.test_predicador_girar_no_rompe_y_recargar_si()
    local all = { "plomo", "plomo", "plomo", "plomo", "plomo", "plomo" }
    local d = duel(pdef(all, "chain_bonus"))
    t.eq(damages(shoot(d)), "3")
    d:player_spin()
    local e = shoot(d)
    t.eq(damages(e), "5", "girar no rompe la cadena")
    t.truthy(find(e, "trait", { trait = "chain_bonus" }))

    d = duel(pdef(all, "chain_bonus"))
    t.eq(damages(shoot(d)), "3")
    local lo = d:player_reload_start()
    t.truthy(d:player_reload_close(lo))
    d:rival_turn()
    local e2 = shoot(d)
    t.eq(damages(e2), "3", "recargar rompe la cadena")
    t.eq(find(e2, "trait"), nil)
end

function S.test_predicador_registro_muestra_la_cadena()
    local d = duel(Characters.predicador)
    shoot(d)
    local lines = Text.describe(d:player_fire(), { player = "El Predicador", rival = "R" })
    t.eq(#lines, 1)
    t.truthy(lines[1]:find("(cadena: +2)", 1, true), "línea: " .. lines[1])
    t.truthy(lines[1]:find("5 de daño", 1, true), "línea: " .. lines[1])
end

-- R7.1: La Viuda.

function S.test_viuda_sin_recarga_voluntaria()
    local d = duel(Characters.viuda)
    t.truthy(d:can_fire()); t.truthy(not d:can_reload(), "no hay recarga voluntaria")
    local before = snapshot(d)
    t.truthy(not pcall(function() d:player_reload_start() end), "las reglas la rechazan")
    t.eq(snapshot(d), before, "sin cambiar el estado ni el generador")
    d:player_spin()
    t.truthy(not d:can_reload(), "tampoco tras girar")
    -- Un personaje sin el rasgo sí puede (para comparar).
    t.truthy(duel(Characters.chico):can_reload())
end

function S.test_viuda_recarga_obligatoria_sigue_su_turno()
    local d = duel(Characters.viuda)
    spend_all(d.player.cylinder)
    t.truthy(d:must_reload() and d:can_reload() and not d:can_fire())
    local turn, spins, hp = d.turn, d.spins_left, d.player.hp
    local lo = d:player_reload_start()
    local ev = assert(d:player_reload_close(lo))
    t.eq(ev[1].type, "reload"); t.eq(ev[1].forced, true)
    t.eq(ev[2].type, "spin"); t.eq(ev[2].reload, true)
    -- Spec 015 R5.2 (D-169): cierra sin girar, en la recámara 1.
    t.eq(ev[2].held, true); t.eq(ev[2].slot, 1); t.eq(d.player.cylinder.pointer, 1)
    t.eq(ev[3].type, "trait"); t.eq(ev[3].trait, "free_forced_reload"); t.eq(ev[3].who, "player")
    t.eq(#ev, 3, "sin turno del rival ni inicio de turno nuevo")
    t.eq(d.phase, "player", "sigue su turno")
    t.eq(d.turn, turn); t.eq(d.spins_left, spins, "no gasta giros"); t.eq(d.player.hp, hp)
    t.truthy(d:can_fire() and d:can_spin(), "puede disparar o girar")
    t.truthy(not d:can_reload(), "con balas otra vez no puede recargar")
    local fire_ev = d:player_fire()
    t.truthy(find(fire_ev, "fire"), "dispara en el mismo turno")
    t.eq(d.phase, "rival")
end

function S.test_viuda_recarga_no_valida_no_cambia_nada()
    local d = duel(Characters.viuda)
    spend_all(d.player.cylinder)
    d:player_reload_start()
    local before = snapshot(d)
    local ok, why = d:player_reload_close(EMPTY)
    t.eq(ok, nil); t.truthy(why)
    t.eq(snapshot(d), before)
    t.eq(d.phase, "reload")
end

function S.test_viuda_registro()
    local d = duel(Characters.viuda)
    spend_all(d.player.cylinder)
    local lo = d:player_reload_start()
    local lines = Text.describe(d:player_reload_close(lo), { player = "La Viuda", rival = "R" })
    t.eq(lines[1], "Recargas el tambor.")
    t.truthy(lines[2] and lines[2]:find("sin girar", 1, true), "línea del cierre: " .. tostring(lines[2]))
    t.truthy(lines[3] and lines[3]:find("La Viuda", 1, true) and lines[3]:find("sin perder el turno", 1, true),
        "línea del rasgo: " .. tostring(lines[3]))
    -- Sin el rasgo, la línea de siempre.
    d = duel(Characters.chico)
    lo = d:player_reload_start()
    t.eq(Text.describe(d:player_reload_close(lo), { player = "El Chico", rival = "R" })[1], "Recargas el tambor y pierdes el turno.")
end

-- Duelos completos con el bot: terminan, son deterministas y La Viuda nunca cede el turno al
-- recargar por obligación.
function S.test_duelos_completos_y_deterministas()
    for _, id in ipairs({ "viuda", "predicador" }) do
        for seed = 1, 20 do
            local function play()
                local d = Duel.new(Characters[id], Rivals.forastero, seed)
                Bot.play_duel(d)
                return d
            end
            local a, b = play(), play()
            t.truthy(a:is_over(), id .. " termina")
            t.eq(a.winner, b.winner, id .. " determinista"); t.eq(#a.history, #b.history)
            local h = a.history
            for i, ev in ipairs(h) do
                if ev.type == "reload" and ev.who == "player" and id == "viuda" then
                    t.eq(ev.forced, true, "La Viuda solo recarga por obligación")
                    local j = i + 1
                    while h[j] and h[j].type ~= "trait" and h[j].type ~= "turn" do j = j + 1 end
                    t.truthy(h[j] and h[j].type == "trait", "trait tras la recarga")
                    local nxt = h[j + 1]
                    t.truthy(nxt == nil or (nxt.type == "fire" and nxt.who == "player") or nxt.type == "spin" or nxt.type == "win",
                        "sigue disparando o girando La Viuda")
                end
            end
        end
    end
end

-- Mecánica con las cargas de antes del bloque D (tests/fixtures.lua, D-123).
S.FIXTURE = "legacy_characters"
return S
