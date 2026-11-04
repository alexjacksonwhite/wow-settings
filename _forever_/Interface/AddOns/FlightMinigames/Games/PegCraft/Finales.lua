local ADDON, ns = ...

-- Divine Fever's fireworks, on top of its own holy light, for everyone: rockets climb from the
-- last legendary peg and burst, each in one colour, and one more goes up from every bonus bucket
-- an orb drops into. Two lists of Trails.lua's bits parts (plus `n`, how many at once):
--   start  bursts where the last legendary peg lit
--   land   bursts where an orb drops into a Fever bucket (more for the better buckets)

local Finales = {}
ns.PegFinales = Finales

local A = ns.PegTrails.ART         -- the game's own spell art
local HOLY = { 1, 0.9, 0.55 }

-- a firework: a rocket that climbs, slows and bursts, each burst in one colour
local FIREWORK_COLORS = { { 1, 0.35, 0.3 }, { 0.4, 0.62, 1 }, { 0.45, 1, 0.4 }, { 1, 0.85, 0.35 }, { 0.85, 0.45, 1 } }
local SHELL = {
    { tex = A.SPARK, size = 10, life = 0.9, fall = 90, speed = 170, twinkle = true, roll = true, n = 22 },
    { tex = A.FLASH, size = 46, life = 0.35, n = 1 },
}
local ROCKET = { tex = A.SPARK, color = HOLY, up = true, cone = 0.7, size = 9, life = 0.75, fall = 260, speed = 420, n = 1, pop = SHELL, popColors = FIREWORK_COLORS }
local ROCKETS = { tex = A.SPARK, color = HOLY, up = true, cone = 1.6, size = 9, life = 0.8, fall = 260, speed = 400, n = 4, pop = SHELL, popColors = FIREWORK_COLORS }
Finales.FEVER = {
    start = { ROCKET, ROCKETS },
    land = { { tex = A.SPARK, color = HOLY, up = true, cone = 0.4, size = 9, life = 0.7, fall = 260, speed = 420, n = 1, pop = SHELL, popColors = FIREWORK_COLORS } },
}
