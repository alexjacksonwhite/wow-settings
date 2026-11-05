local ADDON, ns = ...

-- The Wardrobe's orb trails (Core/Cosmetics.lua): looks only. Each trail is a list of parts, and
-- every part is one of a few shared kinds, so a new trail is a new entry, not new code:
--   dots   motes left behind every `every` seconds, stepping down in light as they fade
--   bits   particles shed as the orb flies: a texture, its colour and size, how long it lives,
--          `fall` (pull per second squared, down; negative rises), `speed` (a kick in a random
--          direction), `sway` (drift side to side), `spin`, `grow` (size by its end), `flicker`,
--          `twinkle`, `solid` (drawn plain, not glowing), `rainbow` (each its own colour),
--          `aspect` (height / width), `spread` (where it starts, round the spot), `up` (kicked
--          upward in a cone of `cone` radians), `pop` (a part, or a list of parts, it bursts into
--          when it dies, `n` of each; `popColors`: one of these colours for the whole burst),
--          `grid` (the texture is a sheet of {columns, rows} cells: one at random, or of `cells`,
--          0 first; `anim` plays them in order over its life instead), `roll` (turned at random),
--          `alpha` (at its brightest), `pick` (a list of colours, one each)
--   band   a smooth ribbon along the path: `width`, `len` (points), `alpha`, `wave` (a weave to
--          one side, + or -), `flicker`; `tex`, a ribbon texture laid along it (head at its left)
--   bolt   a jagged streak along the path that crackles: `width`, `len`, `jag`; `tex`, a list of
--          lightning textures it flickers between
--   ghost  after-images of the orb, `every` seconds, each fading over `life`
-- A part's colour is `color`, or the orb's own glow when it has none; `hue` runs it through the
-- rainbow instead (turns a second).
-- The engine draws on any frame (the board, or the Wardrobe's little preview), in that frame's
-- units from its top left, y down; `scale` sizes the parts (1 on the board), `age` is how long a
-- ribbon's path is kept (seconds; a slow orb wants longer, or its ribbon hides under it).

local Media = ns.Media
local Trails = {}
ns.PegTrails = Trails

local function Tex(name) return Media.Tex(name) end
-- a part's texture: the game's own (a file id or a path), else ours in media
local function Art(tex)
    if type(tex) == "number" or tex:find("\\") then return tex end
    return Tex(tex)
end

-- The game's own spell art, by file id: every effect is built from these.
local A = {
    SPARK = 166961,         -- spells/star4: a white four-point glint
    FLASH = 166974,         -- spells/starflash_grey: an eight-ray flash
    GLINT_GOLD = 240909,    -- spells/glowstar_gold
    DUST = 166971,          -- spells/stardust: a cluster of tiny glints
    STAR_BLUE = 167007,     -- spells/t_star2
    STAR_PURPLE = 166670,   -- spells/purple_star
    EMBER = 166448,         -- spells/lavalump: a glowing ember
    FIRE = 515652,          -- spells/fire_anim02_128_: four orange flame wisps (2 x 2)
    FIRE_WHITE = 622701,    -- the same in white, to colour
    FIRE_PUFF = 166105,     -- spells/fire_anim02_grey1: a puff of fire burning out (8 x 4 frames)
    BUBBLE = 1054863,       -- spells/bubble
    COIN = 918928,          -- spells/coinflip: a glowing gold coin (4 x 4; the first face on)
    RIBBON = 166711,        -- spells/ribbonblur1: white
    RIBBON_GOLD = 166717, RIBBON_BLUE = 166716, RIBBON_GREEN = 166718, RIBBON_PURPLE = 166719,
    RIBBON_PRISM = 166721,  -- spells/ribbonblur1bea_*
    HEART = 166296,         -- spells/heartring: a glowing pink heart
    PETALS = 1519557,       -- spells/flipping_flowerpetals: a pink petal turning over (4 x 4 frames)
    SKULL = 166235,         -- spells/ghost1: a spirit skull streaming a tail (64 x 32)
    BURST_RED = 166688,     -- spells/red_star2: a red starburst
    SMOKE = 167079,         -- spells/t_vfx_smoke64: a puff of smoke
    LIGHTNING = { 167226, 167227, 166480 },     -- spells/zap1, zap1b, lightning3
}
Trails.ART = A

-- Classic Era and the Classic progression clients ship only the older spell art, so there a part
-- whose texture they lack draws its nearest vanilla twin instead (`grid` false: one whole image).
local build = select(4, GetBuildInfo())
local OLD_ART = (build < 16000 or (build >= 20000 and build < 100000)) and {
    [A.FIRE] = { tex = 167032 },                    -- spells/t_vfx_fire_anim02_64: the same wisps
    [A.FIRE_WHITE] = { tex = 167031 },              -- spells/t_vfx_fire_anim02_128_desat
    [A.FIRE_PUFF] = { tex = 167031, grid = { 2, 2 }, anim = false },
    [A.GLINT_GOLD] = { tex = 166246 },              -- spells/glowstar_yellow
    [A.COIN] = { tex = 166246, grid = false, anim = false },
    [A.BUBBLE] = { tex = 165739, solid = false },   -- spells/blue_glowb: a thin blue ring
    [A.HEART] = { tex = 166311, solid = true },     -- spells/holidays/heart02
    [A.PETALS] = { tex = 166320, grid = false, anim = false, roll = true, spin = 0.8 },  -- spells/holidays/valentinesrosepetalpink
    [A.SMOKE] = { tex = 167081 },                   -- spells/t_vfx_smoke_c
} or nil
-- A part asks once: on an older client its missing texture is swapped in place for the twin.
local function Swap(part)
    local sub = OLD_ART[part.tex]
    if not sub then return end
    for k, v in pairs(sub) do
        if v == false then part[k] = nil else part[k] = v end
    end
    part.cells, part.frames = nil, nil
end
-- The coloured ribbons are dark at their left and brightest about a quarter in, so they are laid
-- from there: the brightest light rides on the orb, not a gap behind it.
local RIBBON_HEAD = {
    [A.RIBBON_GOLD] = 0.28, [A.RIBBON_BLUE] = 0.29, [A.RIBBON_GREEN] = 0.29,
    [A.RIBBON_PURPLE] = 0.28, [A.RIBBON_PRISM] = 0.25,
}
local W = { 1, 1, 1 }       -- a part drawn in its texture's own colours

-- The good trails come in families of up to four, one a tier from common to epic: the same trail
-- in other colours, growing with its tier. `k` below is that tier's intensity (1 = epic): each
-- step up is thicker ribbons, bigger, denser, longer-lived and brighter particles, and the rare
-- and epic add a layer of their own (a glint, a hot core, a third strand).
local COMMON, UNCOMMON, RARE, EPIC = 0.4, 0.6, 0.8, 1
-- `base` at the epic, scaled down to `floor` of it at nothing
local function By(k, base, floor) return base * (floor + (1 - floor) * k) end
-- a ribbon's width: `base` at the epic, falling away steeply below it (about a quarter at common)
local function Thick(k, base) return base * k ^ 1.6 end
-- a colour lifted toward white (a spark's hot core, a ribbon's glints)
local function Light(c, k)
    k = k or 0.3
    return { c[1] + (1 - c[1]) * k, c[2] + (1 - c[2]) * k, c[3] + (1 - c[3]) * k }
end
local function Add(parts, ...)
    for _, p in ipairs({ ... }) do parts[#parts + 1] = p end
    return parts
end
local function Sparks(c, k)
    local parts = {
        { "dots", color = c, size = By(k, 0.8, 0.35) },
        { "bits", tex = A.SPARK, color = Light(c), every = 0.03 / k, size = By(k, 10, 0.35), life = By(k, 0.5, 0.5), fall = 320, speed = By(k, 60, 0.35), roll = true, alpha = By(k, 1, 0.3) },
        { "bits", tex = A.EMBER, color = c, every = 0.07 / k, size = By(k, 5, 0.4), life = By(k, 0.65, 0.5), fall = 280, speed = By(k, 50, 0.4), alpha = By(k, 1, 0.3) },
    }
    if k >= RARE then
        Add(parts, { "bits", tex = A.FLASH, color = Light(c, 0.5), every = 0.14 / k, size = 16 * k, life = 0.22, speed = 15, roll = true, twinkle = true, alpha = 0.7 })
    end
    if k >= EPIC then
        Add(parts, { "band", color = Light(c, 0.35), width = 4, len = 10, alpha = 0.7 })
    end
    return parts
end
local function Embers(c, k, fire)
    local parts = {
        { "dots", color = c, size = By(k, 1.1, 0.4) },
        { "bits", tex = A.EMBER, color = Light(c, 0.35), every = 0.03 / k, size = By(k, 7, 0.4), life = By(k, 0.9, 0.5), fall = By(k, -80, 0.5), speed = 22, sway = By(k, 6, 0.4), flicker = true, alpha = By(k, 1, 0.3) },
        { "bits", tex = fire or A.FIRE_WHITE, grid = { 2, 2 }, color = fire and W or Light(c, 0.2), every = 0.06 / k, size = By(k, 15, 0.35), grow = 1.3, life = By(k, 0.4, 0.55), fall = -90, speed = 8, roll = true, alpha = By(k, 0.8, 0.35) },
    }
    if k >= RARE then
        Add(parts, { "band", tex = A.RIBBON, color = c, width = Thick(k, 11), len = 14, alpha = 0.55 * k, flicker = true })
    end
    if k >= EPIC then
        Add(parts, { "bits", tex = A.SPARK, color = Light(c, 0.5), every = 0.05, size = 6, life = 0.5, fall = -40, speed = 70, up = true, cone = 1.6, twinkle = true })
    end
    return parts
end
local function Comet(c, k)
    local parts = {
        { "band", tex = A.RIBBON, color = Light(c, 0.1), width = Thick(k, 13), len = By(k, 18, 0.55), alpha = By(k, 0.95, 0.4) },
        { "bits", tex = A.FIRE_PUFF, grid = { 8, 4 }, anim = true, color = c, every = 0.02 / k, size = By(k, 18, 0.4), grow = By(k, 1.6, 0.75), life = By(k, 0.55, 0.55), speed = 10, roll = true, alpha = By(k, 1, 0.35) },
        { "bits", tex = A.EMBER, color = Light(c, 0.4), every = 0.06 / k, size = By(k, 5, 0.5), life = By(k, 0.55, 0.6), fall = 60, speed = By(k, 40, 0.5), alpha = By(k, 1, 0.4) },
    }
    if k >= RARE then
        Add(parts, { "band", tex = A.RIBBON, color = Light(c, 0.6), width = Thick(k, 5), len = 10, alpha = 0.85 })
    end
    if k >= EPIC then
        Add(parts, { "bits", tex = A.FLASH, color = Light(c, 0.5), every = 0.12, size = 14, life = 0.25, speed = 20, roll = true, twinkle = true, alpha = 0.6 })
    end
    return parts
end
local function Ribbons(c1, c2, k)
    local mid = Light({ (c1[1] + c2[1]) / 2, (c1[2] + c2[2]) / 2, (c1[3] + c2[3]) / 2 }, 0.5)
    local w, len, a, wave = Thick(k, 11), By(k, 24, 0.6), By(k, 0.8, 0.45), By(k, 6, 0.5)
    local parts = {
        { "band", tex = A.RIBBON, color = c1, width = w, len = len, alpha = a, wave = wave },
        { "band", tex = A.RIBBON, color = c2, width = w, len = len, alpha = a, wave = -wave },
        { "bits", tex = A.SPARK, color = Light(c1, 0.4), every = 0.08 / k, size = By(k, 9, 0.5), life = By(k, 0.55, 0.6), speed = 15, twinkle = true, alpha = By(k, 0.8, 0.5) },
    }
    if k >= RARE then
        Add(parts, { "band", tex = A.RIBBON, color = mid, width = Thick(k, 4), len = len * 0.6, alpha = 0.7 })
    end
    if k >= EPIC then
        Add(parts, { "bits", tex = A.DUST, color = mid, every = 0.09, size = 12, life = 0.6, speed = 10, twinkle = true })
    end
    return parts
end
-- The storm's chain in another colour: a ribbon with lightning crackling along it
local function Chain(c, k)
    local parts = {
        { "band", tex = A.RIBBON, color = c, width = Thick(k, 13), len = By(k, 14, 0.6), alpha = By(k, 0.8, 0.5) },
        { "bolt", tex = A.LIGHTNING, color = Light(c, 0.6), width = Thick(k, 10), len = By(k, 14, 0.6), jag = By(k, 2, 0.5), alpha = By(k, 1, 0.5) },
        { "bits", tex = A.SPARK, color = Light(c, 0.4), every = 0.07 / k, size = By(k, 8, 0.5), life = 0.25, speed = By(k, 40, 0.5), roll = true },
    }
    if k >= RARE then
        Add(parts, { "bolt", tex = A.LIGHTNING, color = c, width = Thick(k, 6), len = 9, jag = 3, alpha = 0.7 })
    end
    return parts
end
-- Gold's trail in another metal: a ribbon of it, glinting
local function Metal(c, k)
    local parts = {
        { "band", tex = A.RIBBON, color = c, width = Thick(k, 13), len = By(k, 20, 0.7), alpha = 0.9 },
        { "bits", tex = A.SPARK, color = Light(c, 0.4), every = 0.04 / k, size = By(k, 11, 0.6), life = 0.5, speed = 20, twinkle = true },
        { "bits", tex = A.DUST, color = c, every = 0.09 / k, size = By(k, 13, 0.6), life = 0.6, speed = 10, twinkle = true },
    }
    if k >= EPIC then
        Add(parts, { "bits", tex = A.FLASH, color = Light(c, 0.5), every = 0.14, size = 15, life = 0.25, speed = 15, roll = true, twinkle = true, alpha = 0.7 })
    end
    return parts
end
local GREEN, BRONZE, WHITE = { 0.45, 1, 0.35 }, { 0.8, 0.52, 0.25 }, { 0.92, 0.95, 1 }
local FROSTFIRE, FEL, SHADOW = { 0.4, 0.68, 1 }, { 0.45, 1, 0.2 }, { 0.68, 0.35, 1 }

Trails.LIST = {
    { id = "master", tier = "poor" },     -- the plain orb's motes, which Peg'gul draws itself
    -- common
    { id = "sparks_green", tier = "common", icon = "Trade_Engineering", parts = Sparks(GREEN, COMMON) },
    { id = "embers_frost", tier = "common", icon = "Spell_Frost_FrostBolt02", parts = Embers(FROSTFIRE, COMMON) },
    { id = "comet_frost", tier = "common", icon = "Spell_Frost_FrostBolt", parts = Comet({ 0.45, 0.72, 1 }, COMMON) },
    { id = "arcane_verdant", tier = "common", icon = "Spell_Nature_HealingTouch", parts = Ribbons({ 0.35, 1, 0.45 }, { 0.2, 0.85, 0.8 }, COMMON) },
    -- uncommon
    { id = "sparks_bronze", tier = "uncommon", icon = "INV_Misc_Gear_02", parts = Sparks(BRONZE, UNCOMMON) },
    { id = "embers_fel", tier = "uncommon", icon = "Spell_Fire_FelFire", parts = Embers(FEL, UNCOMMON) },
    { id = "comet_shadow", tier = "uncommon", icon = "Spell_Shadow_ShadowBolt", parts = Comet(SHADOW, UNCOMMON) },
    { id = "arcane_crimson", tier = "uncommon", icon = "Spell_Fire_SoulBurn", parts = Ribbons({ 1, 0.25, 0.25 }, { 1, 0.6, 0.15 }, UNCOMMON) },
    { id = "chain_fel", tier = "uncommon", icon = "Spell_Fire_FelFlameStrike", parts = Chain(FEL, UNCOMMON) },
    { id = "bubbles", tier = "uncommon", icon = "Spell_Frost_SummonWaterElemental", parts = {
        { "bits", tex = A.BUBBLE, color = { 0.85, 0.95, 1 }, every = 0.06, size = 6, grow = 1.5, life = 0.9, fall = -45, speed = 10, sway = 6, solid = true, alpha = 0.8 },
        { "dots", color = { 0.4, 0.7, 1 }, size = 0.6 },
    } },
    -- rare
    { id = "sparks_white", tier = "rare", icon = "INV_Misc_EngGizmos_01", parts = Sparks(WHITE, RARE) },
    { id = "embers_shadow", tier = "rare", icon = "Spell_Shadow_ShadowWordPain", parts = Embers(SHADOW, RARE) },
    { id = "chain_arcane", tier = "rare", icon = "Spell_Lightning_LightningBolt01", parts = Chain(SHADOW, RARE) },
    { id = "bronze", tier = "rare", icon = "INV_Misc_Coin_05", parts = Metal({ 0.85, 0.5, 0.22 }, RARE) },
    { id = "arcane", tier = "rare", icon = "Spell_Nature_WispSplode", parts = {
        { "band", tex = A.RIBBON_PURPLE, color = W, width = 8, len = 22, alpha = 0.75, wave = 5.5 },
        { "band", tex = A.RIBBON_BLUE, color = W, width = 8, len = 22, alpha = 0.75, wave = -5.5 },
        { "band", tex = A.RIBBON, color = { 0.85, 0.75, 1 }, width = 3, len = 13, alpha = 0.7 },
        { "bits", tex = A.STAR_PURPLE, color = W, every = 0.07, size = 10, life = 0.5, speed = 15, twinkle = true, alpha = 0.75 },
    } },
    -- epic: the first of each family, and the trails with no family
    { id = "arcane_bronze", tier = "epic", icon = "Spell_Holy_MagicalSentry", parts = Ribbons({ 0.85, 0.48, 0.2 }, { 1, 0.72, 0.45 }, EPIC) },
    { id = "sparks", tier = "epic", icon = "Trade_Engineering", parts = Sparks({ 1, 0.62, 0.25 }, EPIC) },
    { id = "embers", tier = "epic", icon = "Spell_Fire_Fire", parts = Embers({ 1, 0.35, 0.08 }, EPIC, A.FIRE) },
    { id = "comet_holy", tier = "epic", icon = "Spell_Holy_HolyBolt", parts = Comet({ 1, 0.88, 0.5 }, EPIC) },
    { id = "silver", tier = "epic", icon = "INV_Misc_Coin_03", parts = Metal({ 0.82, 0.86, 0.95 }, EPIC) },
    { id = "comet", tier = "epic", icon = "Spell_Fire_Fireball02", parts = {
        { "band", tex = A.RIBBON, color = { 1, 0.62, 0.25 }, width = 13, len = 16, alpha = 0.9 },
        { "bits", tex = A.FIRE_PUFF, grid = { 8, 4 }, anim = true, color = { 1, 0.55, 0.18 }, every = 0.02, size = 16, grow = 1.5, life = 0.5, speed = 10, roll = true },
        { "bits", tex = A.EMBER, color = { 1, 0.75, 0.35 }, every = 0.06, size = 4, life = 0.5, fall = 60, speed = 35 },
    } },
    { id = "storm", tier = "epic", icon = "Spell_Nature_ChainLightning", parts = {
        { "band", tex = A.RIBBON_BLUE, color = W, width = 13, len = 14, alpha = 0.8 },
        { "bolt", tex = A.LIGHTNING, color = { 0.9, 0.95, 1 }, width = 10, len = 14, jag = 2 },
        { "bits", tex = A.SPARK, color = { 0.7, 0.85, 1 }, every = 0.07, size = 8, life = 0.25, speed = 40, roll = true },
    } },
    { id = "felflame", tier = "epic", icon = "Spell_Fire_FelFlameRing", parts = {
        { "band", tex = A.RIBBON_GREEN, color = W, width = 13, len = 16, alpha = 0.9, flicker = true },
        { "bits", tex = A.FIRE_WHITE, grid = { 2, 2 }, color = { 0.45, 1, 0.2 }, every = 0.025, size = 16, grow = 1.3, life = 0.5, fall = -110, speed = 14, sway = 4, roll = true },
        { "bits", tex = A.EMBER, color = { 0.5, 1, 0.3 }, every = 0.07, size = 5, life = 0.7, fall = -120, speed = 25, flicker = true },
    } },
    { id = "prismatic", tier = "epic", icon = "INV_Enchant_ShardPrismaticLarge", parts = {
        { "band", tex = A.RIBBON_PRISM, color = W, width = 13, len = 26, alpha = 1 },
        { "bits", tex = A.DUST, color = W, every = 0.07, size = 12, life = 0.5, speed = 12, twinkle = true },
    } },
    { id = "afterimage", tier = "epic", icon = "Spell_Magic_LesserInvisibilty", parts = {
        { "ghost", every = 0.045, life = 0.4 },
    } },
    -- legendary
    { id = "goldrush", tier = "legendary", icon = "INV_Misc_Coin_02", parts = {
        { "band", tex = A.RIBBON_GOLD, color = W, width = 16, len = 22, alpha = 0.95 },
        { "band", tex = A.RIBBON, color = { 1, 0.92, 0.65 }, width = 6, len = 12, alpha = 0.85 },
        { "bits", tex = A.GLINT_GOLD, color = W, every = 0.03, size = 13, life = 0.55, speed = 22, twinkle = true },
        { "bits", tex = A.DUST, color = { 1, 0.85, 0.45 }, every = 0.07, size = 14, life = 0.65, speed = 10, twinkle = true },
        { "bits", tex = A.FLASH, color = { 1, 0.9, 0.6 }, every = 0.12, size = 17, life = 0.25, speed = 15, roll = true, twinkle = true, alpha = 0.75 },
        { "bits", tex = A.COIN, grid = { 4, 4 }, cells = { 0 }, color = W, every = 0.16, size = 10, life = 0.8, fall = 260, speed = 35, up = true, cone = 1.4, spin = 4 },
    } },
    { id = "firelord", tier = "legendary", icon = "Spell_Fire_Incinerate", parts = {
        { "band", tex = A.RIBBON, color = { 1, 0.42, 0.08 }, width = 16, len = 24, alpha = 1 },
        { "band", tex = A.RIBBON, color = { 1, 0.85, 0.45 }, width = 6, len = 12, alpha = 0.9 },
        { "bits", tex = A.FIRE, grid = { 2, 2 }, color = W, every = 0.018, size = 22, grow = 1.4, life = 0.55, fall = -120, speed = 16, sway = 5, roll = true },
        { "bits", tex = A.FIRE_PUFF, grid = { 8, 4 }, anim = true, color = { 1, 0.45, 0.12 }, every = 0.03, size = 20, grow = 1.6, life = 0.5, speed = 10, roll = true },
        { "bits", tex = A.EMBER, color = { 1, 0.7, 0.3 }, every = 0.04, size = 6, life = 0.9, fall = -90, speed = 40, flicker = true },
        { "bits", tex = A.EMBER, color = { 1, 0.45, 0.1 }, every = 0.12, size = 8, life = 0.8, fall = 360, speed = 30 },
    } },
    { id = "lovestruck", tier = "legendary", icon = "INV_ValentinesCandy", parts = {
        { "band", tex = A.RIBBON, color = { 1, 0.5, 0.78 }, width = 16, len = 22, alpha = 0.9 },
        { "bits", tex = A.HEART, color = W, every = 0.1, size = 13, grow = 1.25, life = 1.0, fall = -35, speed = 8, sway = 7 },
        { "bits", tex = A.PETALS, grid = { 4, 4 }, anim = true, color = W, solid = true, every = 0.07, size = 16, life = 1.2, fall = 40, speed = 18, sway = 10 },
        { "bits", tex = A.SPARK, color = { 1, 0.78, 0.92 }, every = 0.05, size = 9, life = 0.5, speed = 15, twinkle = true },
    } },
    { id = "shadowflame", tier = "legendary", icon = "Spell_Shadow_ShadowBolt", parts = {
        { "band", tex = A.RIBBON, color = { 1, 0.12, 0.2 }, width = 16, len = 22, alpha = 1, flicker = true },
        { "band", tex = A.RIBBON, color = { 0.55, 0.15, 0.85 }, width = 6, len = 14, alpha = 0.8 },
        { "bits", tex = A.SMOKE, color = { 0.1, 0.04, 0.12 }, solid = true, every = 0.05, size = 16, grow = 1.6, life = 0.6, fall = -40, speed = 12, roll = true, alpha = 0.4 },
        { "bits", tex = A.SKULL, color = { 1, 0.3, 0.35 }, aspect = 0.5, every = 0.1, size = 26, life = 0.9, fall = -50, speed = 6 },
        { "bits", tex = A.BURST_RED, color = W, every = 0.06, size = 9, life = 0.4, speed = 30, twinkle = true },
    } },
}
Trails.BY = {}
for _, t in ipairs(Trails.LIST) do Trails.BY[t.id] = t end

-- the steps a dot fades through: {until this share of its life, alpha, size}
local DOT_LIFE, DOT_EVERY = 0.9, 0.045
local DOT_STEPS = { { 0.12, 0.8, 14 }, { 0.28, 0.5, 12 }, { 0.5, 0.28, 10 }, { 1, 0.12, 9 } }
local MAX_BITS = 420
local HIST_MAX, HIST_AGE, HIST_GAP = 160, 0.32, 1.5
local RIB_STEP = 4          -- a ribbon's points: this far apart along the path (x scale)

local function Hue(h)
    h = (h % 1) * 6
    local x = 1 - math.abs(h % 2 - 1)
    local i = math.floor(h)
    if i == 0 then return 1, x, 0 elseif i == 1 then return x, 1, 0 elseif i == 2 then return 0, 1, x
    elseif i == 3 then return 0, x, 1 elseif i == 4 then return x, 0, 1 end
    return 1, 0, x
end
Trails.Hue = Hue

local FX = {}
FX.__index = FX
local WHITE = { 1, 1, 1 }

function Trails.New(layer, scale, age)
    return setmetatable({ layer = layer, scale = scale or 1, age = age or HIST_AGE, bits = {}, spare = {}, lineSpare = {}, capSpare = {}, now = 0, stretch = 1 }, FX)
end

function FX:Place(r, x, y)
    r:ClearAllPoints()
    r:SetPoint("CENTER", self.layer, "TOPLEFT", x, -y)
end

function FX:Bit(texture, solid)
    if #self.bits >= MAX_BITS then return end
    local t = table.remove(self.spare)
    if not t then t = self.layer:CreateTexture(nil, "ARTWORK", nil, 1) end
    t:SetTexture(texture)
    t:SetTexCoord(0, 1, 0, 1)
    t:SetBlendMode(solid and "BLEND" or "ADD")
    t:SetRotation(0)
    t:Show()
    local b = { tex = t, age = 0 }
    self.bits[#self.bits + 1] = b
    return b
end

function FX:Line()
    local l = table.remove(self.lineSpare)
    if not l then
        l = self.layer:CreateLine(nil, "ARTWORK", nil, 0)
        l:SetBlendMode("ADD")
    end
    return l
end

-- One cell `i` (0 first, along the rows) of a sheet of grid[1] x grid[2] cells.
local function Cell(tex, grid, i)
    local c, r = i % grid[1], math.floor(i / grid[1])
    tex:SetTexCoord(c / grid[1], (c + 1) / grid[1], r / grid[2], (r + 1) / grid[2])
end

-- A part's colour now: its own, the rainbow, or the orb's glow.
local function Color(part, orbColor, now, shift)
    if part.hue then return Hue(now * part.hue + (shift or 0)) end
    local c = part.color or orbColor
    return c[1], c[2], c[3]
end

-- One orb's trail this frame. `key` is anything that stays the same for that orb (its pooled
-- textures); `trail` an entry of Trails.LIST; x, y where the orb is; `orbColor` its glow.
function FX:Step(key, trail, x, y, dt, orbColor, stretch)
    local st = key.trailState
    if not st or st.trail ~= trail then
        self:Drop(key)
        st = { trail = trail, hist = {}, timers = {}, lines = {}, caps = {}, seed = math.random() * 10 }
        key.trailState = st
    end
    local now, s = self.now, self.scale
    stretch = stretch or 1
    self.stretch, st.stretch = stretch, stretch
    -- the path: newest first, a point each time the orb has moved a little, old points let go
    -- (the newest point rides with the orb; a new one is left once it is a gap past the one
    -- before, so a slow orb or a high frame rate still lays a full path)
    local h = st.hist
    local top, last = h[1], h[2]
    if not top or not last or (x - last.x) ^ 2 + (y - last.y) ^ 2 >= (HIST_GAP * s) ^ 2 then
        table.insert(h, 1, { x = x, y = y, t = now })
        if #h > HIST_MAX then h[#h] = nil end
    else
        top.x, top.y, top.t = x, y, now
    end
    while #h > 1 and now - h[#h].t > self.age * stretch do h[#h] = nil end

    for i, part in ipairs(trail.parts) do
        local kind = part[1]
        if kind == "dots" or kind == "bits" or kind == "ghost" then
            local every = part.every or DOT_EVERY
            st.timers[i] = (st.timers[i] or 0) + dt
            while st.timers[i] >= every do
                st.timers[i] = st.timers[i] - every
                self:Shed(part, kind, x, y, orbColor, now)
            end
        else
            self:Ribbon(st, i, part, orbColor, now)
        end
    end
end

function FX:Shed(part, kind, x, y, orbColor, now)
    local s = self.scale
    local r, g, bl = Color(part, orbColor, now)
    local b
    if kind == "dots" then
        b = self:Bit(Tex("glow"))
        if not b then return end
        b.dot, b.life, b.size = true, DOT_LIFE * self.stretch, (part.size or 1) * s
        b.tex:SetVertexColor(r, g, bl)
        b.x, b.y, b.vx, b.vy, b.fall = x, y, 0, 0, 0
    elseif kind == "ghost" then
        b = self:Bit(Tex("pegs/ball"))
        if not b then return end
        b.life, b.size, b.ghost = part.life * self.stretch, 16 * s, true
        b.tex:SetVertexColor(r, g, bl)
        b.x, b.y, b.vx, b.vy, b.fall = x, y, 0, 0, 0
    else
        if OLD_ART and OLD_ART[part.tex] then Swap(part) end
        b = self:Bit(Art(part.tex), part.solid)
        if not b then return end
        b.part, b.life = part, part.life * self.stretch * (0.8 + math.random() * 0.4)
        b.size = part.size * s * (0.75 + math.random() * 0.5)
        local grid = part.grid
        if grid then
            b.frame = part.anim and 0 or (part.cells and part.cells[math.random(#part.cells)] or math.random(0, grid[1] * grid[2] - 1))
            Cell(b.tex, grid, b.frame)
        end
        if part.rainbow then r, g, bl = Hue(math.random()) end
        if part.pick then
            local c = part.pick[math.random(#part.pick)]
            r, g, bl = c[1], c[2], c[3]
        end
        if part.color or part.hue or part.rainbow or part.pick or not part.solid then b.tex:SetVertexColor(r, g, bl) else b.tex:SetVertexColor(1, 1, 1) end
        local a = part.up and (-math.pi / 2 + (math.random() - 0.5) * (part.cone or 1.2)) or math.random() * math.pi * 2
        local sp = (part.speed or 0) * s * (0.4 + math.random() * 0.6)
        local spread = (part.spread or 2) * s
        b.x, b.y = x + (math.random() - 0.5) * 2 * spread, y + (math.random() - 0.5) * 2 * spread
        b.aspect = part.aspect
        b.vx, b.vy, b.fall = math.cos(a) * sp, math.sin(a) * sp, (part.fall or 0) * s
        b.seed, b.turn = math.random() * 6.28, (part.spin or 0) * (0.6 + math.random() * 0.8)
        if part.roll then b.tex:SetRotation(b.seed) end
    end
    self:Place(b.tex, b.x, b.y)
    b.tex:SetSize(b.size, b.size * (b.aspect or 1))
    b.tex:SetAlpha(0)
    return b
end

-- `n` of a bits part at once, from (x, y): a burst.
function FX:Burst(part, x, y, n, color)
    for _ = 1, n or part.n or 1 do self:Shed(part, "bits", x, y, color or part.color or WHITE, self.now) end
end

-- A band or a bolt: line segments between the path's points, thinning and fading down its length.
function FX:Ribbon(st, i, part, orbColor, now)
    local lines, caps = st.lines[i], st.caps[i]
    if not lines then lines, caps = {}, {}; st.lines[i], st.caps[i] = lines, caps end
    local h, s, n = st.hist, self.scale, math.floor(part.len * (st.stretch or 1) + 0.5)
    local bolt = part[1] == "bolt"
    -- the path from the orb back, taken at an even step, so a ribbon is as long and as smooth at
    -- any speed or frame rate
    local rx, ry = st.rx or {}, st.ry or {}
    st.rx, st.ry = rx, ry
    rx[1], ry[1] = h[1].x, h[1].y
    local pts, step, carry = 1, RIB_STEP * s, 0
    for j = 1, #h - 1 do
        if pts > n then break end
        local ax, ay = h[j].x, h[j].y
        local dx, dy = h[j + 1].x - ax, h[j + 1].y - ay
        local d = math.sqrt(dx * dx + dy * dy)
        if d > 0 then
            local at = step - carry
            while at <= d and pts <= n do
                pts = pts + 1
                rx[pts], ry[pts] = ax + dx * at / d, ay + dy * at / d
                at = at + step
            end
            carry = d - (at - step)
        end
    end
    -- each point, pushed aside by the weave or the crackle
    local px, py = st.px or {}, st.py or {}
    st.px, st.py = px, py
    local reroll = bolt and (not st.boltT or now - st.boltT > 0.05)
    if reroll then st.boltT = now end
    st.jag = st.jag or {}
    st.jag[i] = st.jag[i] or {}
    for k = 1, pts do
        local a, b = math.max(1, k - 1), math.min(pts, k + 1)
        local dx, dy = rx[a] - rx[b], ry[a] - ry[b]
        local d = math.sqrt(dx * dx + dy * dy)
        local nx, ny = 0, 0
        if d > 0 then nx, ny = -dy / d, dx / d end
        local off = 0
        local f = (k - 1) / n
        if part.wave then off = part.wave * s * math.sin(now * 9 - k * 0.35) * math.min(1, f * 3) end
        if bolt then
            if reroll or not st.jag[i][k] then st.jag[i][k] = (math.random() - 0.5) * 2 end
            off = k == 1 and 0 or st.jag[i][k] * part.jag * s
        end
        px[k], py[k] = rx[k] + nx * off, ry[k] + ny * off
    end
    local flick = part.flicker and (0.75 + 0.25 * math.sin(now * 23 + st.seed) * math.sin(now * 13.7)) or 1
    -- a textured ribbon lays its texture once along the whole path (its head at the orb); a bolt
    -- flickers between its lightning textures, flipped at random, each time it crackles
    local art, flip = Tex("pegs/beam"), false
    if part.tex then
        st.art, st.flip = st.art or {}, st.flip or {}
        if bolt and type(part.tex) == "table" then
            if reroll or not st.art[i] then
                st.art[i], st.flip[i] = part.tex[math.random(#part.tex)], math.random() < 0.5
            end
            art, flip = st.art[i], st.flip[i]
        else
            art = part.tex
        end
    end
    local textured = part.tex ~= nil
    local head = RIBBON_HEAD[art] or 0
    for k = 1, n do
        local l, cap = lines[k], caps[k]
        if k < pts then
            if not l then l = self:Line(); lines[k] = l end
            if l.art ~= art then l:SetTexture(art); l.art = art end
            if textured then
                local u0, u1 = head + (1 - head) * (k - 1) / (pts - 1), head + (1 - head) * k / (pts - 1)
                if flip then l:SetTexCoord(u0, u1, 1, 0) else l:SetTexCoord(u0, u1, 0, 1) end
            else
                l:SetTexCoord(0, 1, 0, 1)
            end
            local f = (k - 1) / n
            local r, g, b = Color(part, orbColor, now, -f * 0.6)
            local a = (part.alpha or 1) * (textured and 1 or (1 - f)) * flick
            local w = math.max(1, (part.width * s) * ((bolt or textured) and 1 or (1 - f * 0.75)))
            l:SetVertexColor(r, g, b, a)
            l:SetThickness(w)
            l:SetStartPoint("TOPLEFT", self.layer, px[k], -py[k])
            l:SetEndPoint("TOPLEFT", self.layer, px[k + 1], -py[k + 1])
            l:Show()
            -- a soft round joint where two segments meet, so the ribbon reads as one stroke
            if not bolt and not textured and k > 1 then
                if not cap then
                    cap = table.remove(self.capSpare) or self.layer:CreateTexture(nil, "ARTWORK", nil, 0)
                    cap:SetTexture(Tex("glow"))
                    cap:SetBlendMode("ADD")
                    caps[k] = cap
                end
                cap:SetVertexColor(r, g, b, a * 0.6)
                cap:SetSize(w * 1.1, w * 1.1)
                self:Place(cap, px[k], py[k])
                cap:Show()
            end
        else
            if l then l:Hide() end
            if cap then cap:Hide() end
        end
    end
end

-- The orb is gone (or wears no trail): its ribbons go; its shed bits fade out on their own.
function FX:Drop(key)
    local st = key.trailState
    if not st then return end
    for _, lines in pairs(st.lines) do
        for _, l in pairs(lines) do
            l:Hide()
            self.lineSpare[#self.lineSpare + 1] = l
        end
    end
    for _, caps in pairs(st.caps) do
        for _, c in pairs(caps) do
            c:Hide()
            self.capSpare[#self.capSpare + 1] = c
        end
    end
    key.trailState = nil
end

function FX:Update(dt)
    self.now = self.now + dt
    local bits = self.bits
    local i = 1
    while i <= #bits do
        local b = bits[i]
        b.age = b.age + dt
        local p = b.age / b.life
        if p >= 1 then
            b.tex:Hide()
            self.spare[#self.spare + 1] = b.tex
            local pop = b.part and b.part.pop
            if pop then
                local colors = b.part.popColors
                local c = colors and colors[math.random(#colors)]
                if type(pop[1]) == "table" then
                    for _, p in ipairs(pop) do self:Burst(p, b.x, b.y, p.n, c) end
                else
                    self:Burst(pop, b.x, b.y, pop.n, c)
                end
            end
            bits[i] = bits[#bits]
            bits[#bits] = nil
        else
            if b.dot then
                local step = DOT_STEPS[#DOT_STEPS]
                for _, sp in ipairs(DOT_STEPS) do if p < sp[1] then step = sp; break end end
                b.tex:SetAlpha(step[2])
                b.tex:SetSize(step[3] * b.size, step[3] * b.size)
            elseif b.ghost then
                b.tex:SetAlpha(0.45 * (1 - p))
            else
                local part = b.part
                b.vy = b.vy + b.fall * dt
                b.x, b.y = b.x + b.vx * dt, b.y + b.vy * dt
                local sx = part.sway and math.sin(b.age * 3 + b.seed) * part.sway * self.scale or 0
                self:Place(b.tex, b.x + sx, b.y)
                local size = b.size * (1 + ((part.grow or 1) - 1) * p)
                if part.twinkle then size = size * (0.6 + 0.4 * math.sin(p * math.pi)) end
                b.tex:SetSize(size, size * (b.aspect or 1))
                if b.turn ~= 0 then b.tex:SetRotation(b.seed + b.turn * b.age) end
                if part.anim then
                    local frames = part.frames or part.grid[1] * part.grid[2]
                    local f = math.min(frames - 1, math.floor(p * frames))
                    if f ~= b.frame then b.frame = f; Cell(b.tex, part.grid, f) end
                end
                local a = (1 - p) * (p < 0.1 and p * 10 or 1) * (part.alpha or 1)
                if part.flicker then a = a * (0.6 + 0.4 * math.sin(b.age * 30 + b.seed)) end
                b.tex:SetAlpha(a)
            end
            i = i + 1
        end
    end
end

-- Everything off at once (the board cleared, the preview closed).
function FX:Clear()
    for _, b in ipairs(self.bits) do
        b.tex:Hide()
        self.spare[#self.spare + 1] = b.tex
    end
    wipe(self.bits)
end
