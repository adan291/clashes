-- Spec 015, tarea 8: pantalla de las reglas nuevas (R1.3, R2.3, R4.3, R5). El respiro del Lazo, el
-- primer turno de un solo disparo (carga, botón, ayuda y registro), el Corte de El Tahúr y la
-- recarga sin girar de La Viuda: los textos caben y cada evento nuevo tiene su línea de registro.
local t = require("tests.t")
local Text = require("src.ui.text")
local Anim = require("src.ui.anim")
local DuelView = require("src.ui.duel_view")
local LoadView = require("src.ui.load_view")
local Duel = require("src.rules.duel")
local Run = require("src.rules.run")
local Weapons = require("src.data.weapons")
local OptionsData = require("src.data.options")
local S, SEED = {}, 3
local NAMES = { player = "El Chico", rival = "El Forastero" }
local LOG_CHARS = math.floor((608 - 12) / 6) -- ancho del registro en caracteres de Monogram
local function ulen(s)
    local _, n = s:gsub("[^\128-\191]", "")
    return n
end
local function rep(id, n)
    local l = {}
    for i = 1, n do l[i] = id end
    return l
end
-- Ya ninguna arma de los datos lleva el límite del primer turno (D-208, D-209). Para probar su pantalla
-- se quita first_turn_free a la Recortada mientras corre `f` y se restaura siempre.
local function with_limit(f)
    local saved = Weapons.shotgun.first_turn_free
    Weapons.shotgun.first_turn_free = nil
    local ok, err = pcall(f)
    Weapons.shotgun.first_turn_free = saved
    if not ok then error(err, 0) end
end
local function view(char, weapon, keep_first)
    local run = Run.new(char, weapon, SEED)
    run.opponent.condition = nil
    local events = assert(run:close_and_spin())
    if not keep_first then run.duel.first = nil end
    local v = setmetatable({}, { __index = DuelView })
    v:enter(run, events, SEED); v:skip()
    return v, run.duel
end
local function by_key(v, key)
    for _, b in ipairs(v:buttons()) do if b.key == key then return b end end
end
local function index_of(events, ty)
    for i, ev in ipairs(events) do if ev.type == ty then return i end end
end
local function starts_at(events, i)
    local lines, starts = Text.describe(events, NAMES)
    for k, s in ipairs(starts) do
        if s == i then return lines[k] end
    end
end
-- Revólver con `load` contra un rival de revólver con `rival_load` (como tests/test_lazo_respiro.lua).
local function lazo_duel(load, rival_load)
    local d = Duel.new({ name = "J", hp = 1000, bullets = load },
        { name = "R", hp = 1000, bullets = rival_load, behavior = "fixed" },
        1, Weapons.revolver, nil, Weapons.revolver)
    d.first = nil
    d.player.cylinder.pointer, d.rival.cylinder.pointer = 1, 1
    return d
end
-- Textos -------------------------------------------------------------------------------------
function S.test_los_textos_nuevos_caben()
    -- aviso de la carga: el ancho del hueco que le deja la pantalla de carga (320)
    t.truthy(ulen(Text.FIRST_TURN_NOTICE) * DuelView.CHAR_W <= 320, Text.FIRST_TURN_NOTICE)
    t.eq(Text.FIRST_TURN_NOTICE, "Primer turno: un solo disparo")
    -- línea de registro y estados de la cabecera (300 de ancho)
    t.truthy(ulen(Text.FIRST_TURN_LOG) <= LOG_CHARS, Text.FIRST_TURN_LOG)
    for _, is_player in ipairs({ true, false }) do
        local s = Text.lasso_free_status(is_player)
        t.truthy(ulen(s) * DuelView.CHAR_W <= DuelView.L.player.head.w, s)
    end
    -- botón de cierre de la carga (190 de ancho)
    t.truthy(ulen(Text.CLOSE_HOLD_BUTTON) * DuelView.CHAR_W <= LoadView.L.button.w - 8, Text.CLOSE_HOLD_BUTTON)
    t.truthy(ulen(Text.CLOSE_SPIN_BUTTON) * DuelView.CHAR_W <= LoadView.L.button.w - 8, Text.CLOSE_SPIN_BUTTON)
    -- botones de los caños en el primer turno de la Recortada: los tres caben en la fila (640)
    local row = ulen("[Esp] izquierdo: Lazo+Lazo" .. Text.FIRST_TURN_BARREL_SUFFIX) * DuelView.CHAR_W
        + ulen("[D] derecho: Lazo+Lazo" .. Text.FIRST_TURN_BARREL_SUFFIX) * DuelView.CHAR_W
    t.truthy(row <= 420, "botones de los caños: " .. row)
    -- selección: ventaja e inconveniente de cada arma en una línea (ancho 640 - 32)
    for id, w in pairs(Weapons) do
        if type(w) == "table" and w.pro and w.con then
            t.truthy(ulen(w.name .. ". Ventaja: " .. w.pro) * DuelView.CHAR_W <= 640 - 32, "ventaja de " .. id)
            t.truthy(ulen("Inconveniente: " .. w.con) * DuelView.CHAR_W <= 640 - 32, "inconveniente de " .. id)
        end
    end
    -- el texto corto de la Trilladora sigue diciendo cuándo se calienta y que la punta fina resta por impacto
    local con = Weapons.gatling.con
    t.truthy(con:find("turno siguiente", 1, true), "cuándo obliga a esperar o recargar: " .. con)
    t.truthy(con:find("por impacto", 1, true), "la punta fina resta por impacto: " .. con)
end
function S.test_la_nota_del_respiro_en_la_prevision_va_a_quien_toca()
    local rival, player = Text.lasso_resist_note("rival"), Text.lasso_resist_note("player")
    t.truthy(rival:find("le sujeta", 1, true), rival)
    t.truthy(player:find("te sujeta", 1, true), player)
    local s = { bullet = "lazo", total = 2, hits = {}, lasso_resist = true }
    t.truthy(Text.shot_desc(s, { target = "rival" }):find(rival, 1, true), "Ahora con el rival suelto")
    t.truthy(Text.shot_desc(s, { target = "player" }):find(player, 1, true), "Intención con el jugador suelto")
    s.lasso_resist = nil
    t.eq(Text.shot_desc(s, { target = "rival" }):find("suelto", 1, true), nil, "sin respiro, el texto de siempre")
    t.truthy(Text.shot_desc(s, { target = "rival" }):find("es clic", 1, true), "sin respiro, el Lazo enlaza")
    s.lasso_resist = true
    t.eq(Text.shot_desc(s, { target = "rival" }):find("es clic", 1, true), nil, "con respiro no dice que enlaza")
end
function S.test_las_teclas_de_la_ayuda_incluyen_el_corte_y_caben_en_la_tarjeta()
    local found = false
    for _, k in ipairs(OptionsData.keys) do
        if k[1] == "Duelo" and k[2] == "C" then found = true end
    end
    t.truthy(found, "C corte en la lista de teclas")
    -- Tarjeta de teclas (options_view): K.h de alto desde K.y - 6, sin tocar el botón Volver (y 322 desde la Spec 015 tarea 12); cada fila ocupa lo que envuelve su texto.
    local OptionsView = require("src.ui.options_view")
    local K, LINE = OptionsView.KEYS, 12
    local y, place = K.y + 14, nil
    for _, k in ipairs(OptionsData.keys) do
        if k[1] ~= place then place = k[1]; y = y + LINE end
        y = y + math.ceil(ulen(k[3]) * DuelView.CHAR_W / (K.w - K.col)) * LINE
    end
    t.truthy(K.y - 6 + K.h <= OptionsView.BACK.y - 2, "la tarjeta no llega al botón Volver")
    t.truthy(y <= K.y - 6 + K.h, "las teclas caben en la tarjeta (llegan a " .. y .. ")")
end
-- El texto del rasgo de cada personaje con cada arma ("Regla propia: ...") cabe en las dos líneas que
-- deja la tarjeta de la selección (300 de ancho, 16 de margen); con tres pisaría "Carga inicial".
function S.test_el_rasgo_de_cada_personaje_con_cada_arma_cabe_en_dos_lineas_de_la_seleccion()
    local Select = require("src.ui.select")
    local Characters = require("src.data.characters")
    local per_line = math.floor((Select.CARD.w - 16) / DuelView.CHAR_W)
    local function wrapped(text)
        local lines, line = 1, ""
        for word in text:gmatch("%S+") do
            local try = line == "" and word or (line .. " " .. word)
            if ulen(try) > per_line then lines, line = lines + 1, word else line = try end
        end
        return lines
    end
    for _, ch in pairs(Characters) do
        if type(ch) == "table" and ch.trait_text then
            for _, wid in ipairs(Weapons.order) do
                local text = "Regla propia: " .. Text.trait_text(ch, Weapons[wid]) .. "."
                t.truthy(wrapped(text) <= 2, ch.name .. " con " .. wid .. ": " .. text)
            end
        end
    end
end
-- Registro ---------------------------------------------------------------------------------
function S.test_el_primer_turno_tiene_linea_de_registro()
    with_limit(function()
        local run = Run.new("chico", "shotgun", SEED)
        assert(run:close_and_spin())
        local d = run.duel
        local events = d:player_fire(2)
        local i = index_of(events, "first_turn_limit")
        t.truthy(i, "el primer disparo se recorta")
        t.eq(starts_at(events, i), Text.FIRST_TURN_LOG, "línea del evento")
    end)
end
-- Ruta real de la interfaz: el botón de cada caño llama player_fire_slots({ caño }) con un solo caño.
function S.test_el_primer_disparo_de_un_cano_elegido_tiene_linea_de_registro()
    with_limit(function()
    for _, slot in ipairs({ 1, 2 }) do
        local run = Run.new("chico", "shotgun", SEED)
        assert(run:close_and_spin())
        local d = run.duel
        local events = d:player_fire_slots({ slot })
        local i = index_of(events, "first_turn_limit")
        t.truthy(i, "caño " .. slot .. ": el primer disparo anuncia la regla")
        t.eq(starts_at(events, i), Text.FIRST_TURN_LOG, "caño " .. slot .. ": línea del evento")
    end
    end)
end
function S.test_el_corte_tiene_linea_de_registro()
    local run = Run.new("tahur", "carbine", SEED)
    assert(run:close_and_spin())
    local d = run.duel
    local dir = d:can_cut(1) and 1 or -1
    local events = d:player_cut(dir)
    local i = index_of(events, "cut")
    t.truthy(i, "evento cut")
    local line = starts_at(events, i)
    t.truthy(line and line:find("^Cortas"), line)
    t.truthy(ulen(line) <= LOG_CHARS, "cabe en el registro: " .. line)
end
function S.test_el_respiro_del_lazo_tiene_linea_en_los_dos_lados()
    -- El jugador suelta al rival
    local d = lazo_duel(rep("lazo", 6), rep("plomo", 6))
    d:player_fire()
    d:rival_turn()
    local events = d:player_fire()
    local i = index_of(events, "lasso_resist")
    t.truthy(i, "evento lasso_resist del rival")
    local lines, starts = Text.describe(events, NAMES)
    local found
    for k, line in ipairs(lines) do
        if line:find("se suelta: el Lazo no le sujeta", 1, true) then found = line end
        t.truthy(ulen(line) <= LOG_CHARS, "cabe en el registro: " .. line)
    end
    t.truthy(found, "línea del respiro del rival: " .. table.concat(lines, " | "))
    -- El rival suelta al jugador
    local d2 = lazo_duel(rep("plomo", 6), rep("lazo", 6))
    d2:player_fire()
    d2:rival_turn() -- enlaza al jugador
    d2:player_fire() -- su disparo es clic y queda suelto
    local ev2 = d2:rival_turn()
    t.truthy(index_of(ev2, "lasso_resist"), "evento lasso_resist del jugador")
    local lines2 = Text.describe(ev2, NAMES)
    local found2
    for _, line in ipairs(lines2) do
        if line:find("te sueltas: el Lazo no te sujeta", 1, true) then found2 = line end
        t.truthy(ulen(line) <= LOG_CHARS, "cabe en el registro: " .. line)
    end
    t.truthy(found2, "línea del respiro del jugador: " .. table.concat(lines2, " | "))
end
-- Respiro en pantalla --------------------------------------------------------------------------
function S.test_la_prevision_y_la_cabecera_dicen_que_el_rival_esta_suelto()
    local v, d = view("chico", "revolver")
    d.rival.lasso_free = true
    d.player.cylinder:set(d.player.cylinder.pointer, "lazo")
    v.anim:sync(d)
    t.eq(v.anim.shown.rival.lasso_free, true, "el modelo mostrado lleva el estado")
    local now = DuelView.panel_texts(v).now
    t.truthy(now and now:find(Text.LASSO_RESIST_NOTE, 1, true), tostring(now))
    t.eq(now:find("es clic", 1, true), nil, "no dice a la vez que enlaza: " .. now)
    -- Con la animación ocupada, el mismo panel sigue sin prometer el clic
    v.anim:push({ { type = "lasso_resist", target = "rival" } })
    t.truthy(v.anim:busy(), "animación ocupada")
    local busy_now = DuelView.panel_texts(v).now
    t.truthy(busy_now and busy_now:find(Text.LASSO_RESIST_NOTE, 1, true), "ocupada, con la nota: " .. tostring(busy_now))
    t.eq(busy_now:find("es clic", 1, true), nil, "ocupada, sin 'es clic': " .. busy_now)
    -- Un rival no suelto: sin nota
    v.anim.queue = {}
    d.rival.lasso_free = false
    v.anim:sync(d)
    now = DuelView.panel_texts(v).now
    t.eq(now:find("suelto", 1, true), nil, now)
end
function S.test_la_animacion_sigue_el_estado_suelto_con_los_eventos()
    local d = lazo_duel(rep("lazo", 6), rep("plomo", 6))
    local a = Anim.new()
    a:reset(d)
    a:apply({ type = "click", source = "rival", lasso = true })
    t.eq(a.shown.rival.lasso_free, true, "el clic del Lazo deja suelto al rival")
    a:apply({ type = "lasso_resist", target = "rival" })
    t.eq(a.floaters[#a.floaters].text, "se suelta", "rótulo")
    t.eq(a.shown.rival.lasso_free, true, "sigue suelto hasta que dispara")
    a:apply({ type = "fire", who = "rival", slot = 1, bullet = "plomo" })
    t.eq(a.shown.rival.lasso_free, false, "su disparo real acaba el respiro")
    a:apply({ type = "click", source = "player", lasso = true })
    a:apply({ type = "reload", who = "player", bullets = rep("plomo", 6) })
    t.eq(a.shown.player.lasso_free, false, "la recarga acaba el respiro")
    t.truthy(Anim.step_duration({ type = "lasso_resist" }) > 0, "duración propia")
end
-- Primer turno en pantalla -------------------------------------------------------------------------
-- D-209: la Recortada ofrece la descarga doble desde el primer turno, sin aviso de límite.
function S.test_el_primer_turno_de_la_recortada_ofrece_ambos()
    local v, d = view("chico", "shotgun", true)
    t.eq(d:first_turn_limited(), false)
    t.truthy(by_key(v, "f"), "F descarga ambos desde el turno 1")
    for _, key in ipairs({ "space", "d" }) do
        t.eq(by_key(v, key).label:find(Text.FIRST_TURN_BARREL_SUFFIX, 1, true), nil, "sin '(solo uno)'")
    end
    for _, b in ipairs(v:buttons()) do t.truthy(b.x >= 0 and b.x + b.w <= 640, b.label) end
end
function S.test_el_primer_turno_de_un_arma_con_limite_no_ofrece_ambos()
    with_limit(function()
    local v, d = view("chico", "shotgun", true)
    t.truthy(d:first_turn_limited(), "primer turno limitado")
    t.truthy(by_key(v, "space") and by_key(v, "d"), "un caño o el otro")
    t.eq(by_key(v, "f"), nil, "sin descarga doble")
    for _, b in ipairs(v:buttons()) do t.truthy(b.x >= 0 and b.x + b.w <= 640, b.label) end
    -- Los botones de los dos caños anuncian el límite (R2.3)
    for _, key in ipairs({ "space", "d" }) do
        local b = by_key(v, key)
        t.truthy(b.label:find(Text.FIRST_TURN_BARREL_SUFFIX, 1, true), "anuncia el límite: " .. b.label)
    end
    -- Desde el segundo turno vuelve la descarga doble
    local w, d2 = view("chico", "shotgun")
    t.truthy(d2:can_fire_all(), "sin primer turno")
    t.truthy(by_key(w, "f"), "con F ambos")
    end)
end
-- D-208: la Trilladora dispara su ráfaga entera desde el primer turno; no hay botón ni aviso especiales.
function S.test_el_primer_turno_de_la_trilladora_no_se_recorta()
    local v, d = view("chico", "gatling", true)
    t.eq(d:first_turn_limited(), false)
    t.eq(by_key(v, "space").label, "[Espacio] Disparar")
    t.eq(DuelView.volley_size(d, "player"), 3, "las tres recámaras desde el primer turno")
end
function S.test_las_otras_armas_no_cambian_en_el_primer_turno()
    local v, d = view("chico", "revolver", true)
    t.eq(d:first_turn_limited(), false)
    t.eq(by_key(v, "space").label, "[Espacio] Disparar")
    local c, dc = view("chico", "carbine", true)
    t.eq(dc:first_turn_limited(), false)
    t.eq(by_key(c, "space").label, "[Espacio] Disparar")
end
function S.test_la_carga_anuncia_el_primer_turno_solo_si_cambia_algo()
    local function check(weapon, expected)
        local run = Run.new("chico", weapon, SEED)
        local lv = setmetatable({}, { __index = LoadView })
        lv:enter(run, SEED)
        t.eq(lv:first_turn_note() == Text.FIRST_TURN_NOTICE, expected, weapon)
        t.eq(lv:first_turn_note() == nil, not expected, weapon .. ": nada si no aplica")
    end
    -- D-208, D-209: ninguna arma de los datos recorta el primer turno.
    for weapon, expected in pairs({ revolver = false, carbine = false, shotgun = false, gatling = false }) do
        check(weapon, expected)
    end
    with_limit(function() check("shotgun", true) end)
end
function S.test_ahora_de_la_recortada_muestra_el_cano_que_queda()
    local v, d = view("chico", "shotgun")
    v:keypressed("space") -- caño izquierdo
    v:skip()
    t.truthy(by_key(v, "d"), "el derecho sigue vivo")
    local now = DuelView.panel_texts(v).now
    t.truthy(now and not now:find("Gastada", 1, true), tostring(now))
    t.truthy(now:find("Plomo", 1, true) or now:find("Fogueo", 1, true), now)
end
-- La Viuda -------------------------------------------------------------------------------------------
function S.test_la_recarga_gratis_de_la_viuda_cierra_sin_girar_en_la_pantalla()
    local run = Run.new("viuda", "revolver", SEED)
    assert(run:close_and_spin())
    local d = run.duel
    local cyl, live = d.player.cylinder, d.player.cylinder:live_count()
    for i = 1, cyl:size() do
        if live <= 1 then break end
        if cyl:spend(i) then live = live - 1 end
    end
    t.truthy(d:must_reload(), "recarga obligatoria con 1 bala")
    local lo = d:player_reload_start()
    local lv = setmetatable({}, { __index = LoadView })
    lv:enter(run, SEED, { load = lo })
    t.eq(lv:holds_close(), true)
    t.eq(lv:shows_hold(), false, "sin botón de cerrar sin girar: ya cierra así")
    t.truthy(lv:reload_note():find("no gira", 1, true), lv:reload_note())
    t.truthy(ulen(lv:reload_note() .. " El orden se conserva.") * DuelView.CHAR_W <= 400, "cabe a la izquierda del botón")
    -- Otro personaje con el mismo arma: botón de siempre
    local other = Run.new("chico", "revolver", SEED)
    assert(other:close_and_spin())
    local od = other.duel
    od.player.cylinder.pointer = 1
    local lo2 = od:player_reload_start()
    local lv2 = setmetatable({}, { __index = LoadView })
    lv2:enter(other, SEED, { load = lo2 })
    t.eq(lv2:holds_close(), false)
    t.eq(lv2:shows_hold(), true)
    t.truthy(lv2:reload_note():find("gira al azar", 1, true), lv2:reload_note())
end
function S.test_el_estado_del_rival_en_la_recarga_dice_que_esta_suelto()
    local run = Run.new("chico", "revolver", SEED)
    assert(run:close_and_spin())
    local d = run.duel
    d.rival.lasso_free = true
    local lo = d:player_reload_start()
    local lv = setmetatable({}, { __index = LoadView })
    lv:enter(run, SEED, { load = lo })
    local lines = lv:rival_lines()
    t.truthy(lines[1]:find("suelto", 1, true), lines[1])
    t.truthy(ulen(lines[1]) * DuelView.CHAR_W <= LoadView.L.rival.w - 16, "cabe en una línea: " .. lines[1])
end
function S.test_el_aviso_del_primer_turno_tiene_su_propia_fila_en_la_carga()
    -- El aviso va en su propia fila (first_note_y), debajo de la del rasgo y encima de la cartuchera.
    t.truthy(LoadView.L.first_note_y >= 58 and LoadView.L.first_note_y + 12 <= LoadView.L.belt.y)
end
function S.test_seleccion_y_cierre_coinciden_con_la_partida()
    local Select = require("src.ui.select")
    for _, id in ipairs(require("src.data.characters").order) do
        for _, weapon in ipairs(Weapons.order) do
            local run = Run.new(id, weapon, SEED)
            local start = Select.start_preview(id, weapon)
            t.eq(start.hp, run.hp)
            t.eq(#start.bullets, run.weapon.capacity)
            for i, bullet in ipairs(start.bullets) do t.eq(bullet, run.bullets[i]) end
            t.eq(#start.belt, run.bandolier:size())
            t.eq(start.max, run.bandolier.max)
            local view = setmetatable({}, { __index = LoadView })
            view:enter(run, SEED)
            t.eq(view:close_label(), weapon == "revolver" and Text.CLOSE_SPIN_BUTTON or "[Espacio] Cerrar")
        end
    end
end

function S.test_recarga_caliente_y_cierre_pendiente()
    for _, weapon in ipairs({ "gatling", "carbine" }) do
        local run = Run.new("chico", weapon, SEED)
        assert(run:close_and_spin())
        local d = run.duel
        d.player.free_reload = true
        d.player.hot = weapon == "gatling"
        local view = setmetatable({}, { __index = LoadView })
        view:enter(run, SEED, { load = d:player_reload_start() })
        t.eq(view:close_label(), "[Espacio] Cerrar")
        t.truthy(view:reload_note():find(d.player.hot and "turno caliente" or "sigue tu turno", 1, true))
    end
end

function S.test_victoria_destino_y_salud_real()
    local run = Run.new("chico", "revolver", SEED, "camino")
    assert(run:close_and_spin())
    run.duel.winner = "player"
    local p = run.duel.player
    p.hp = p.max_hp - 3
    t.eq(DuelView.heal_message(run), "Recuperarás 3 de salud.")
    t.eq(DuelView.continue_label(run), "[Intro] Continuar")
    run.streak = require("src.data.run").camino.duels - 1
    t.eq(DuelView.continue_label(run), "[Intro] Ver resultado")
    run.mode = "practice"
    t.eq(DuelView.continue_label(run), "[Intro] Ver resultado")
    run.mode = "azar"
    t.eq(DuelView.continue_label(run), "[Intro] Siguiente sorteo")
end

return S
