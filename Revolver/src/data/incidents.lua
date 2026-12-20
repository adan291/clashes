-- Sucesos en mitad del duelo (Spec 012 R2, D-126). Provisional.
-- La partida (src/rules/run.lua) decide si un duelo permite suceso: desde el duelo from_duel, sin
-- jefe, sin condición y fuera de práctica. El duelo (src/rules/duel.lua) sortea con su generador,
-- tras los giros iniciales: si hay (chance = { a, b }: a de cada b), cuál de list (uniforme) y en
-- qué turno propio del jugador se avisa (de warn_turn_from a warn_turn_to).
-- Cada suceso:
--   pay      con qué se paga: { bullet = id } (1 bala de ese tipo), { not_bullet = id } (1 bala que
--            no sea de ese tipo) o { any = N } (N balas cualesquiera).
--   penalty  castigo si no se paga con bala: { hp = N } (salud sin bajar de 1, no es daño) o
--            { burn_turns = N } (quemadura normal).
-- Nombres y frases del aviso, en src/ui/text.lua (Spec 012 tarea 6).
return {
    from_duel = 3,
    chance = { 1, 2 },
    warn_turn_from = 2,
    warn_turn_to = 4,
    list = { "bandidos", "estampida", "granero", "cazarrecompensas" },
    bandidos = { pay = { bullet = "plomo" }, penalty = { hp = 4 } },
    estampida = { pay = { bullet = "fogueo" }, penalty = { hp = 6 } },
    granero = { pay = { not_bullet = "plomo" }, penalty = { burn_turns = 2 } },
    cazarrecompensas = { pay = { any = 2 }, penalty = { hp = 8 } },
}
