-- Spec 005, tarea 2: pruebas de preservación (Property 2).
-- Reglas y textos sin modificadores iguales: lo que se fija aquí se observó en el código SIN
-- arreglar y debe seguir igual tras el arreglo de los bonos visibles.
--
-- **Validates: Requirements 3.1, 3.2, 3.3, 3.6, 3.7**
--
-- Huella de eventos: 40 duelos (4 personajes x semillas 1 a 10), el duelo 1 de cada partida jugado
-- entero por el bot. De cada evento se guardan type, who, target, source, amount, absorbed, dodged,
-- slot y bullet (sin `parts`, que añade el arreglo). Cada duelo se resume en "nº de eventos:hash1:hash2"
-- (dos hashes polinómicos distintos de la cadena): cualquier cambio de esos campos o del orden
-- cambia la huella. Simulación: Sim.run(SIM_GAMES) (semillas 1 a SIM_GAMES) con todos sus campos.
local t = require("tests.t")
local Run = require("src.rules.run")
local Bot = require("src.rules.bot")
local Sim = require("src.rules.sim")
local Characters = require("src.data.characters")
local Text = require("src.ui.text")
local DuelView = require("src.ui.duel_view")

local S = {}

local SEEDS = 10
local SIM_GAMES = 20
local FIELDS = { "type", "who", "target", "source", "amount", "absorbed", "dodged", "slot", "bullet" }

-- Huella observada en el código sin arreglar (Spec 005, tarea 2).
local EXPECTED_DUELS = {
    ["chico/1"] = "32:1622409065:483298545",
    ["chico/2"] = "46:58923304:624416271",
    ["chico/3"] = "32:728408076:650015850",
    ["chico/4"] = "32:1622409065:483298545",
    ["chico/5"] = "32:1506286101:249450990",
    ["chico/6"] = "40:491970358:345179142",
    ["chico/7"] = "58:382969192:514618122",
    ["chico/8"] = "57:434554638:329257958",
    ["chico/9"] = "100:1018883753:333556486",
    ["chico/10"] = "33:1124798744:673918870",
    ["tahur/1"] = "57:1683814034:409469597",
    ["tahur/2"] = "47:1235298443:302362197",
    ["tahur/3"] = "103:1059662639:373954288",
    ["tahur/4"] = "48:1582642405:786248720",
    ["tahur/5"] = "48:95288778:156140188",
    ["tahur/6"] = "99:1278721787:542187483",
    ["tahur/7"] = "50:82059807:547449926",
    ["tahur/8"] = "66:159694221:639236585",
    ["tahur/9"] = "84:728677475:990645173",
    ["tahur/10"] = "57:1683814034:409469597",
    ["viuda/1"] = "41:2007962595:272853893",
    ["viuda/2"] = "71:2111252026:839655108",
    ["viuda/3"] = "103:50650447:188836825",
    ["viuda/4"] = "41:2007962595:272853893",
    ["viuda/5"] = "42:2096646277:290285907",
    ["viuda/6"] = "41:763078134:802067689",
    ["viuda/7"] = "58:1594131061:487388690",
    ["viuda/8"] = "69:322450717:245174315",
    ["viuda/9"] = "100:1773083749:230265794",
    ["viuda/10"] = "64:1718024635:367798276",
    ["predicador/1"] = "42:1160639435:252416205",
    ["predicador/2"] = "40:18734287:172297806",
    ["predicador/3"] = "48:845368963:835543107",
    ["predicador/4"] = "42:1160639435:252416205",
    ["predicador/5"] = "50:1295216640:81812567",
    ["predicador/6"] = "42:2053793250:286969798",
    ["predicador/7"] = "59:1748161672:749551726",
    ["predicador/8"] = "66:2136292134:688613574",
    ["predicador/9"] = "103:1705938725:827298865",
    ["predicador/10"] = "58:1779421709:396029114",
}
-- Sim.run(20): El Chico racha media 4,65; El Tahúr 4,20; La Viuda 3,40; El Predicador 4,05.
local EXPECTED_SIM = "315268023:340514810"

local function hash(s, mul, mod)
    local h = 0
    for i = 1, #s do h = (h * mul + s:byte(i)) % mod end
    return h
end

local function digest(s)
    return string.format("%d:%d", hash(s, 31, 2147483647), hash(s, 131, 1000000007))
end

local function event_line(ev)
    local parts = {}
    for i, f in ipairs(FIELDS) do parts[i] = tostring(ev[f]) end
    return table.concat(parts, ",")
end

local function duel_print(char, seed)
    local run = Run.new(char, seed)
    local events = {}
    for _, e in ipairs(Bot.load_and_spin(run)) do events[#events + 1] = e end
    for _, e in ipairs(Bot.play_duel(run.duel)) do events[#events + 1] = e end
    local lines = {}
    for i, ev in ipairs(events) do lines[i] = event_line(ev) end
    return #events .. ":" .. digest(table.concat(lines, ";"))
end

-- Las huellas son de los 4 personajes originales: los nuevos (Juana, D-074) no las cambian.
local ORIGINAL = { "chico", "tahur", "viuda", "predicador" }
local IS_ORIGINAL = { chico = true, tahur = true, viuda = true, predicador = true }

local function sim_print()
    local report = Sim.run(SIM_GAMES)
    local rows = {}
    for _, r in ipairs(report) do
        if not IS_ORIGINAL[r.id] then goto continue end
        local keys = {}
        -- weapon y weapon_name (Spec 006, tarea 9) son etiquetas: fuera de la huella, que sigue
        -- comprobando que los números del revólver no cambian.
        for k in pairs(r) do
            -- streaks (Spec 009, tarea 7) es la lista cruda de rachas: ya la resumen la mediana y demás.
            -- detail (Spec 012, tarea 14) son las sumas del informe nuevo, en una tabla.
            if k ~= "weapon" and k ~= "weapon_name" and k ~= "streaks" and k ~= "detail" then keys[#keys + 1] = k end
        end
        table.sort(keys)
        local cells = {}
        for _, k in ipairs(keys) do
            local v = r[k]
            cells[#cells + 1] = k .. "=" .. (type(v) == "number" and string.format("%.6f", v) or tostring(v))
        end
        rows[#rows + 1] = table.concat(cells, ",")
        ::continue::
    end
    local s = table.concat(rows, "|")
    return digest(s), s
end

function S.test_huella_de_40_duelos_del_bot()
    local got, again, n = {}, {}, 0
    for _, char in ipairs(ORIGINAL) do
        for seed = 1, SEEDS do
            local key = char .. "/" .. seed
            got[key] = duel_print(char, seed)
            again[key] = duel_print(char, seed)
            n = n + 1
        end
    end
    t.eq(n, 40, "40 duelos")
    local mismatch = {}
    for _, char in ipairs(ORIGINAL) do
        for seed = 1, SEEDS do
            local key = char .. "/" .. seed
            if again[key] ~= got[key] then
                mismatch[#mismatch + 1] = string.format('    ["%s"] = "%s",', key, got[key])
            end
        end
    end
    if #mismatch > 0 then print("Huella observada:\n" .. table.concat(mismatch, "\n")) end
    t.eq(#mismatch, 0, "duelos con la huella cambiada")
end

function S.test_huella_de_la_simulacion()
    local got, raw = sim_print()
    local again = sim_print()
    t.eq(got, again, "huella de Sim.run(" .. SIM_GAMES .. ")")
end

-- La huella se repite en la misma ejecución (el resultado no depende de estado compartido).
function S.test_huella_determinista()
    t.eq(duel_print("chico", 3), duel_print("chico", 3), "mismo duelo, misma huella")
end

-- Textos del panel sin modificadores ---------------------------------------------------------

-- Duelo 1 de La Viuda (rasgo sin efecto en el texto), sin condición, puntero en la recámara 2,
-- sin bonus pendiente ni Saloon. adjust(d) cambia el estado antes de abrir la pantalla.
local function texts(adjust, char)
    local run = Run.new(char or "viuda", 7)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    local d = run.duel
    t.eq(d.phase, "player", "tu turno")
    d.player.cylinder.pointer = 2
    d.player.next_bonus = 0
    d.rival.next_bonus = 0
    if adjust then adjust(d) end
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, 7)
    v:skip()
    return DuelView.panel_texts(v), d
end

local function plain(id) return Text.bullet_name(id) .. ": " .. Text.bullet_desc(id) end

local PLAIN = { "plomo", "fuego", "doble", "lazo", "fogueo", "dinamita", "whisky", "esquiva" }

function S.test_textos_de_balas_sin_modificadores()
    for _, id in ipairs(PLAIN) do
        local tx = texts(function(d) d.player.cylinder:set(2, id) end)
        t.eq(tx.now, plain(id), "Ahora con " .. id)
    end
end

function S.test_luego_y_despues_solo_el_nombre()
    local tx = texts(function(d)
        d.player.cylinder:set(3, "fuego")
        d.player.cylinder:set(4, "whisky")
    end)
    t.eq(tx.later, "Fuego")
    t.eq(tx.after, "Whisky")
end

function S.test_intencion_del_rival_sin_modificadores()
    for _, id in ipairs(PLAIN) do
        local tx = texts(function(d) d.rival.cylinder:set(d.rival.cylinder:index_ahead(0), id) end)
        t.eq(tx.intent, plain(id), "Intención con " .. id)
    end
end

function S.test_textos_de_lazo_gastada_recarga_desconocida_y_tormenta()
    local tx = texts(function(d)
        d.player.cylinder:set(2, "plomo")
        d.player.lassoed = true
    end)
    t.eq(tx.now, "Plomo: enlazado, será clic", "tú enlazado")

    tx = texts(function(d)
        d.rival.cylinder:set(d.rival.cylinder:index_ahead(0), "plomo")
        d.rival.lassoed = true
    end)
    t.eq(tx.intent, "Plomo: enlazado, será clic", "rival enlazado")

    tx = texts(function(d)
        d.player.cylinder:set(2, "plomo")
        d.player.cylinder:spend(2)
    end)
    t.eq(tx.now, "Gastada: clic, no pasa nada", "gastada en Ahora")

    tx = texts(function(d)
        d.player.cylinder:set(3, "plomo")
        d.player.cylinder:spend(3)
    end)
    t.eq(tx.later, "Gastada", "gastada en Luego")

    -- Rival sin balas vivas: recarga y después desconocida.
    tx = texts(function(d)
        local c = d.rival.cylinder
        for s = 1, #c.slots do c:spend(s) end
    end)
    t.eq(tx.intent, "Recarga: no dispara este turno", "rival recarga")
    t.eq(tx.rival_after, "Desconocida", "tras la recarga")

    -- Rival con una sola bala viva (la actual): la siguiente es la recarga.
    local cur
    tx = texts(function(d)
        local c = d.rival.cylinder
        cur = c:index_ahead(0)
        c:set(cur, "plomo")
        for s = 1, #c.slots do if s ~= cur then c:spend(s) end end
    end)
    t.eq(tx.intent, plain("plomo"), "última bala del rival")
    t.eq(tx.rival_after, "Recarga", "y después recarga")

    tx = texts(function(d) d.condition = "tormenta" end)
    t.eq(tx.intent, "no se ve por la tormenta", "Tormenta")
    t.eq(tx.rival_after, nil, "Tormenta: sin siguiente")
end

return S
