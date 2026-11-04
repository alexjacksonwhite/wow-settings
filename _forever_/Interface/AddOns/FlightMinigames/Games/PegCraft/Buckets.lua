local ADDON, ns = ...

-- The Wardrobe's buckets (Core/Cosmetics.lua): looks only. Every one is the same barrel, mouth,
-- rim and ramps (so it catches exactly the same), baked in another material as
-- media/pegs/barrel_<id>_back/front/ramp (`blp`: as compressed BLP, the soft woods whose grain
-- hides the compression; the rest as TGA). `catch` colours its catch: the light
-- that floods it and the sparks it throws (gold when it has none); `gleam`, a streak of light
-- sweeping across it now and then (baked as barrel_<id>_gleam, a sheet of frames).
-- The epic and legendary ones throw more besides: `splash`, Trails.lua bits parts burst from the
-- mouth on a catch (`n` of each); `idle`, bits parts it sheds while it hangs there, every `every`
-- seconds from somewhere along its mouth.

local Buckets = {}
ns.PegBuckets = Buckets

local A = ns.PegTrails.ART         -- the game's own spell art
local W = { 1, 1, 1 }

local FEL, ARCANE, ROYAL = { 0.4, 1, 0.2 }, { 0.85, 0.45, 1 }, { 0.45, 0.6, 1 }
local GOLD, MOLTEN = { 1, 0.85, 0.4 }, { 1, 0.45, 0.1 }

Buckets.LIST = {
    { id = "oak", tier = "poor", blp = true },
    { id = "pine", tier = "common", blp = true, catch = { 0.75, 1, 0.45 } },
    { id = "darkwood", tier = "common", blp = true, catch = { 1, 0.78, 0.55 } },
    { id = "brass", tier = "uncommon", catch = { 1, 0.92, 0.45 } },
    { id = "frost", tier = "uncommon", catch = { 0.6, 0.85, 1 } },
    { id = "mahogany", tier = "rare", blp = true, catch = { 1, 0.38, 0.38 } },
    { id = "darkiron", tier = "rare", catch = { 1, 0.55, 0.25 } },
    -- fel fire licking up out of it
    { id = "fel", tier = "epic", catch = FEL, splash = {
        { tex = A.FIRE_WHITE, grid = { 2, 2 }, color = FEL, size = 18, grow = 1.4, life = 0.6, fall = -140, speed = 40, up = true, cone = 1.4, sway = 5, roll = true, spread = 12, n = 9 },
        { tex = A.EMBER, color = { 0.6, 1, 0.4 }, size = 5, life = 0.8, fall = -60, speed = 110, up = true, cone = 1.8, flicker = true, n = 10 },
    } },
    -- a flare of arcane stars
    { id = "arcane", tier = "epic", catch = ARCANE, splash = {
        { tex = A.FLASH, color = ARCANE, size = 54, life = 0.3, n = 1 },
        { tex = A.STAR_PURPLE, color = W, size = 12, life = 0.7, fall = 120, speed = 170, up = true, cone = 2.2, spin = 4, twinkle = true, n = 12 },
        { tex = A.DUST, color = { 0.9, 0.7, 1 }, size = 16, life = 0.6, speed = 30, twinkle = true, spread = 14, n = 4 },
    } },
    -- a spray of gold coins
    { id = "royal", tier = "epic", catch = ROYAL, splash = {
        { tex = A.FLASH, color = ROYAL, size = 46, life = 0.28, n = 1 },
        { tex = A.COIN, grid = { 4, 4 }, anim = true, color = W, size = 11, life = 0.9, fall = 420, speed = 230, up = true, cone = 1.1, n = 9 },
        { tex = A.SPARK, color = GOLD, size = 9, life = 0.5, fall = 160, speed = 120, up = true, cone = 1.8, twinkle = true, n = 6 },
    } },
    -- a burst of golden light, glints flying and winking out
    { id = "gilded", tier = "legendary", gleam = true, catch = GOLD, splash = {
        { tex = A.FLASH, color = { 1, 0.95, 0.7 }, size = 72, life = 0.35, n = 1 },
        { tex = A.GLINT_GOLD, color = W, size = 14, life = 0.8, fall = 140, speed = 200, up = true, cone = 2.4, twinkle = true, roll = true, n = 14 },
        { tex = A.COIN, grid = { 4, 4 }, anim = true, color = W, size = 10, life = 0.9, fall = 420, speed = 210, up = true, cone = 0.9, n = 5 },
        { tex = A.DUST, color = GOLD, size = 18, life = 0.9, fall = -20, speed = 20, twinkle = true, spread = 18, n = 5 },
    } },
    -- it smoulders: smoke curling off it and embers drifting up; a catch blows fire out of it
    { id = "molten", tier = "legendary", catch = MOLTEN, splash = {
        { tex = A.FIRE_PUFF, grid = { 8, 4 }, anim = true, color = { 1, 0.55, 0.18 }, size = 30, grow = 1.6, life = 0.55, speed = 30, roll = true, spread = 14, n = 4 },
        { tex = A.FIRE, grid = { 2, 2 }, color = W, size = 26, grow = 1.4, life = 0.7, fall = -150, speed = 50, up = true, cone = 1, sway = 6, roll = true, spread = 14, n = 8 },
        { tex = A.EMBER, color = { 1, 0.7, 0.3 }, size = 6, life = 1.1, fall = 260, speed = 240, up = true, cone = 1.6, flicker = true, n = 14 },
        { tex = A.SMOKE, color = { 0.42, 0.37, 0.34 }, solid = true, size = 26, grow = 2.4, life = 1.6, fall = -60, speed = 40, up = true, cone = 0.8, sway = 8, roll = true, spin = 0.6, alpha = 0.4, spread = 14, n = 5 },
    }, idle = {
        { tex = A.SMOKE, color = { 0.42, 0.37, 0.34 }, solid = true, every = 0.16, size = 20, grow = 2.4, life = 2, fall = -16, speed = 14, up = true, cone = 0.6, sway = 8, roll = true, spin = 0.5, alpha = 0.35 },
        { tex = A.SMOKE, color = { 0.7, 0.28, 0.06 }, every = 0.3, size = 18, grow = 1.8, life = 1.2, fall = -20, speed = 10, up = true, cone = 0.6, sway = 5, roll = true, spin = 0.4, alpha = 0.4 },
        { tex = A.EMBER, color = { 1, 0.6, 0.22 }, every = 0.08, size = 5, life = 1.6, fall = -32, speed = 28, up = true, cone = 0.9, sway = 6, flicker = true },
        { tex = A.FIRE, grid = { 2, 2 }, color = { 1, 0.75, 0.5 }, every = 0.3, size = 15, grow = 1.3, life = 0.45, fall = -70, speed = 8, up = true, roll = true, alpha = 0.75 },
    } },
}
Buckets.BY = {}
for _, b in ipairs(Buckets.LIST) do
    b.art = b.id == "oak" and "barrel" or "barrel_" .. b.id
    if b.blp then
        for _, part in ipairs({ "_back", "_front", "_ramp" }) do ns.Media.BLP["pegs/" .. b.art .. part] = true end
    end
    Buckets.BY[b.id] = b
end

-- The bucket a player wears in `game` (the oak barrel when none, or while the Wardrobe is off).
function Buckets.Worn(game)
    return Buckets.BY[ns.Cosmetics.Equipped(game, "bucket") or ""] or Buckets.BY.oak
end

-- A bucket's catch thrown from (x, y) on `fx` (a Trails.New): its splash parts, if it has any.
function Buckets.Splash(fx, look, x, y)
    for _, part in ipairs(look.splash or {}) do fx:Burst(part, x, y, part.n) end
end

-- A bucket's idle parts this frame on `fx`, its mouth `w` wide and centred on (x, y). `key`
-- keeps their timers (anything that stays the same for that barrel).
function Buckets.Idle(fx, key, look, x, y, w, dt)
    if not look.idle then return end
    key.idleT = key.idleT or {}
    for i, part in ipairs(look.idle) do
        local t = (key.idleT[i] or math.random() * part.every) + dt
        while t >= part.every do
            t = t - part.every
            fx:Shed(part, "bits", x + (math.random() - 0.5) * w, y, part.color or W, fx.now)
        end
        key.idleT[i] = t
    end
end
