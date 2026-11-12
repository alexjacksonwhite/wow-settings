local _, ns = ...
-- Peg'gul: drawing, input and menus for the game in Game.lua.
--
-- A Frugal original in the spirit of the peg games, dressed for Forever: a
-- dark arcane field, bronze and gold trim, glowing pegs. The art in
-- media\pegs is drawn for it; the sounds are the arcade's own.

local AP = ns.PegCraft
local Game = AP.Game
local Arcade, Widgets, Scores, Media, L = ns.Arcade, ns.Widgets, ns.Scores, ns.Media, ns.L

-- tuning knobs, kept in one table: the main chunk is near Lua's 200-local ceiling
local K = {}
-- Brick art has its shade baked on one long side; a brick looks the same turned 180, so fold the turn into +-90 and every brick shades the same way.
function K.Face(a) return -((a + math.pi / 2) % math.pi - math.pi / 2) end
-- A brick's turn, settled once at board start (K.Face of its first angle) and carried on without
-- wrapping, so a brick that turns in play keeps its bevel on the same long side instead of
-- flipping it each time it passes upright.
function K.PegFace(p)
    local off = p.faceOff
    if off == nil then off = K.Face(p.angle) + p.angle; p.faceOff = off end
    return off - p.angle
end
-- The window's dark ground (its inside, under the metal border) runs K.RAIL past the field on
-- either side (its own 7 and the module's sidePad), 29 above it and 8 below the tray; with the
-- sidebar open it stops at the field's right edge: the sidebar's own wood takes it from there.
K.SIDE_PAD = 10
K.RAIL = 7 + K.SIDE_PAD
K.WOOD_TOP, K.WOOD_FOOT, K.WOOD_SIDEBAR = ns.Table.WOOD_TOP, ns.Table.WOOD_FOOT, ns.Window.SIDEBAR_W + 2 * K.RAIL
-- the board sits sunk in the table: the shadow its wood edges throw onto the floor (depth, darkness)
K.PIT_SHADE, K.PIT_ALPHA = 14, 0.6
K.FOOT_CUT = 3      -- the bucket is cut off this far above the field's foot, so it ends under the frame's bottom line
K.FOOT_SHADE = 22   -- the thick shadow along the play space's foot, over the bucket and under the frame
K.FRAME_FOOT = 1   -- the inner frame run on this far past the field's foot (its atlas's empty margin), so its edge meets the tray
K.TITLE_SHADE = 0  -- how much the wood under the window's title strip is darkened
K.WOOD_SKIP = 0.4   -- how much of the wood band's lit top the top plate leaves off
-- the shadow a big callout (this size and up) casts on the board: its offset and darkness
K.CAST_SIZE, K.CAST_X, K.CAST_Y, K.CAST_ALPHA = 18, 4, 7, 0.55
K.TRICK = { 1, 0.55, 0.12 }     -- trick shots' callouts
local W, H = Game.WIDTH, Game.HEIGHT

-- WoW's item quality colours. The plain pegs ("blue" in the rules, from the
-- game's beginnings) wear uncommon green; the master's power pegs ("green")
-- wear rare blue; then epic purple and legendary orange.
local COLORS = {
    blue = { 0.12, 1.00, 0.00 },
    green = { 0.00, 0.44, 0.87 },
    purple = { 0.64, 0.21, 0.93 },
    orange = { 1.00, 0.50, 0.00 },
}
-- each round peg is a cut gem from the game, set in its bronze socket
local GEMS = {
    blue = "INV_Misc_Gem_Emerald_02",
    green = "INV_Misc_Gem_Sapphire_02",
    purple = "INV_Misc_Gem_Amethyst_02",
    orange = "INV_Misc_Gem_Topaz_02",
}
local GEM_SIZE = 16     -- inside the socket's heavier rim
-- the more a peg is worth, the brighter it sits before it is struck, and the
-- more it glows: rare blue quietest, the epic purple most of all
local BRIGHT = { blue = 0.68, green = 1, orange = 1, purple = 1 }
local UNLIT_GLOW = { green = 0.5, orange = 0.35, purple = 0.8 }
K.COLORS, K.GEMS, K.BRIGHT, K.UNLIT_GLOW = COLORS, GEMS, BRIGHT, UNLIT_GLOW    -- the duel boards' pegs too
local POWER_SPARKLE = 0.16  -- seconds between sparkles off the blue (power) pegs
local PORTRAIT_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local STAR = "Interface\\Cooldown\\star4"
-- The tally wears the game's own art: the first of these the client has, else ours.
local function GameFile(list, own)
    for _, path in ipairs(list) do
        if not GetFileIDFromPath or GetFileIDFromPath(path) then return path end
    end
    return own
end
local GAME_GLOW, GAME_BURST, GAME_PLATE, GAME_FILL
local function TallyArt()
    if GAME_GLOW then return end
    GAME_GLOW = GameFile({ "Interface\\GLUES\\Models\\UI_Draenei\\GenericGlow64" }, Media.Tex("glow"))
    GAME_BURST = GameFile({ "Interface\\Cooldown\\starburst" }, STAR)
    -- the plate: the dark dialog background (black, faintly textured), else plain black
    GAME_PLATE = GameFile({ "Interface\\DialogFrame\\UI-DialogBox-Background-Dark" }, nil)
    GAME_FILL = GameFile({ "Interface\\TargetingFrame\\UI-StatusBar" }, "Interface\\Buttons\\WHITE8X8")
end
local GOLD = { 1, 0.82, 0 }
local FIRE = { 1, 0.45, 0.1 }
K.WHIRL = { 0.85, 0.3, 0.25 }   -- the Warrior's red
K.MIND = { 0.75, 0.55, 1 }      -- Mind Control's violet
local SHADOW = { 0.7, 0.4, 1 }
local STORM = { 0.55, 0.8, 1 }
local HOLY = { 1, 0.9, 0.55 }

-- every master's orb: plain grey glass, its trail grey motes (a Wardrobe orb or trail dresses it)
K.ORB_PLAIN = { color = { 0.62, 0.64, 0.68 } }
-- an orb made mid-shot (a master's split, a buff, a mechanic): plain silver with a plain trail
K.ORB_GENERIC = { color = { 0.8, 0.82, 0.86 } }
K.EXTRA_DIM = 0.75     -- an orb made mid-shot draws at this alpha, so the shot's own orb stands out
K.EXTRA_TRAIL = 0.55   -- and its trail lasts this share as long
local TRAIL_EVERY = 0.045 -- seconds between trail motes: spaced dots, a retro Flash-game afterimage
-- The free-orb bar: a slim straight slot cut into the wood, from the left edge into the orb
-- counter's medallion at the right; BAR_X/BAR_Y are its top left, and a full
-- bar reaches the medallion's rim.
local BAR_H, BAR_X, BAR_Y = 6, 295, 7    -- the bar (and the fever meter along it) runs right of the cannon (216 +- CANNON_SIZE / 2); Base x Mult sits left of it
local BAR_MID = BAR_Y + BAR_H / 2
local ORB_MEDAL = 30                     -- the counter's ring
local COUNTER_X, COUNTER_Y = W - 8 - ORB_MEDAL / 2, ORB_MEDAL / 2 - 1    -- the medallion centred on the plate (the bar rides higher, its labels under it)
local XP_FILL = "UI-HUD-ExperienceBar-Fill-Experience"   -- the client's own experience bar fill, when it has it
local MAX_EFFECTS = 220  -- past this, flashes and trails are skipped
K.GUIDE_DOTS = 100  -- enough for the longest guide (Mind Vision)
K.GUIDE_SPACING = 4  -- path samples (1/120 s of flight each) between guide dots
K.GUIDE_DRIFT = 6    -- how fast the dots drift outward, in samples a second
local NO_PATH = {}        -- the guide while not aiming (shared, never written to)
-- The field zooms: a bigger field (Game.STAGES) is shown whole in the same window, everything on
-- it 1/zoom the size. The window's own coordinates (W x H, the plate, bar and counter) stay as
-- they are; the field's layers are scaled to fit, the ceiling pinned under the plate and the
-- field centred. K.zoom is the scale shown now (it eases toward Game.SCALE when the field grows).
K.zoom = 1
K.GROW_TIME = 1.6   -- seconds the view takes to pull back when the field grows
-- The shot camera (UpdateCamera). An orb closing on the last legendary
-- has the board (and only the board: the plate, bar and frame stay put) zoom in on it in slow
-- motion; once it is lit the camera holds a beat on the Divine Fever, then pulls back out at full
-- speed for the orb to fall into the bonus buckets.
K.CAM_ZOOM = 2.1      -- how much nearer the board comes
K.CAM_SLOW = 0.2      -- the game's speed with the camera in
K.CAM_NEAR = 64       -- an orb this near the last legendary (and heading for it) brings the camera in
K.CAM_LET_GO = 110    -- ...and this far from it again (a miss) lets it go
K.CAM_AHEAD = 0.5     -- seconds of the orb's flight looked ahead to see whether it will strike
K.CAM_SLACK = 5       -- pixels the flight may pass the peg's edge and still count as about to hit
K.CAM_IN, K.CAM_OUT = 0.3, 0.55   -- seconds to come in and to pull back
K.CAM_MAX = 2         -- the longest the approach is held in slow motion, in real seconds
K.CAM_HOLD = 0.75     -- real seconds held on the Divine Fever before pulling back
K.CAM_FREEZE = 0.22   -- of those, the first are nearly a freeze frame
K.CAM_CENTRE = 0.8    -- how far the focus is drawn to the board's middle
K.CAM_FOLLOW = 7      -- how quickly the focus follows the orb
K.ORB_SHADOW = { 2, 4, 0.5 }   -- an orb's shadow on the board: its offset and darkness
-- The mechanical floor (field units at scale 1; seconds). The gutter's brass lip sits FLOOR_LIP under
-- the barrel's rim; for the Fever the barrel sinks, then the hatches slide back middle-out, the counters
-- and bumpers rising behind them (the bumpers overshoot and settle).
K.FLOOR_LIP = 3
K.FLOOR_SHADE = 0.55   -- tint over all the gutter art so it sits in the board's lighting, not on top of it
K.BARREL_SINK = 0.16
K.BARREL_LEAN = math.rad(1.5)   -- the barrel's lean at each end of its sweep
K.HATCH_OPEN, K.HATCH_STAGGER = 0.16, 0.06
K.BUMPER_RISE = 0.24
K.FLOOR_CLOSE = 0.25   -- everything back down when the shot is done
K.FLOOR_LEAVE = 0.3    -- a cleared board's pause has this long left when the floor starts back down (it is down just as the pause ends)
-- The bonus slots' holograms (field units at scale 1): a projector on each hopper's lip throws its
-- number up HOLO_UP over the rim, in the slot's quality colour washed toward white by HOLO_PALE.
-- Its text size (the best slot's bigger), the lamps on the lip (size, offset from the slot's middle),
-- how long the number takes to project once the hatches are most of the way back, how often a scan
-- line climbs through it, and how bright it stands (it is light, so it is not shaded with the floor).
K.HOLO_UP, K.HOLO_PALE = 17, 0.35
K.HOLO_TEXT, K.HOLO_TEXT_BEST = 11, 13
K.HOLO_LAMP, K.HOLO_LAMP_X = 4.6, 9
K.HOLO_UP_TIME, K.HOLO_SCAN = 0.24, 1.7
K.HOLO_ALPHA, K.HOLO_BEAM = 0.74, 0.32
K.CHASE_RATE = 10      -- lamps a second the chase runs along
-- The drive chain: its strip is CHAIN_TILES links long, a tile 12.375 wide.
-- It hangs a little slack on the barrel, a spring (rad/s, damping ratio) that trails it and
-- overshoots a touch when the barrel turns; each link rattles up as it rides over a sprocket tooth.
K.CHAIN_TILES, K.CHAIN_TILE = 8, 12.375
K.CHAIN_W, K.CHAIN_Z = 10, 0.4
K.CHAIN_RATTLE = 0.35   -- field units the links lift at the barrel's full pace
-- Text on a zoomed layer is set that much bigger, so it reads the same size on screen.
K.ZoomFont = function(fs)
    local set = fs.SetFont
    fs.SetFont = function(f, font, size, flags) return set(f, font, size * K.zoom, flags) end
    return fs
end
local EMPTY = {}          -- for "nothing to walk" (shared, never written to)

-- The cannon wears the Emotes wheel's art: Forever's bronze circle and the
-- minimap quest arrow, both from the game itself.
local CANNON_RING = "UI-HUD-UnitFrame-SmallCircle"
local CANNON_ARROW = "UI-HUD-Minimap-Arrow-QuestTracking"
local CANNON_SIZE = 60
K.GEAR_SIZE, K.GEAR_TURN = 75, -0.5  -- the bronze cog under the cannon: its box, and its turn per turn of the aim
-- the darker cog stacked behind the first: its scale, its drop below the first's centre, and its turn per turn of the first
K.GEAR2_SCALE, K.GEAR2_DROP, K.GEAR2_TURN = 1.12, 0, -2.5
K.GEAR_SHADOW_BOX = 1.125           -- the cogs' shadow textures are drawn this much wider than the cogs, so their blur fits
local POINTER_SIZE = 34
local HasAtlas = Media.HasAtlas
-- The bronze ring (cannon mount, orb medals, bumper rims) on `tex`: Forever's small circle (bronze
-- round a black disc), else retail's nearest, the hunter stable's gold pet ring (hollow), else the
-- Classic clients' portrait ring (the character pane's silver, hollow: cut square about the ring and
-- round, so the frame joins on its rim drop off), else our own ring in gold. Returns true when the
-- art wears its own colour (no gold tint).
K.RING_RETAIL, K.RING_CLASSIC = "pet-list_default-ring", "UI-Frame-Portrait"
K.RING_CLASSIC_CUT = { 1.5 / 78, 73.5 / 78, 1 / 78, 73 / 78 }    -- the ring's square in the 78px art
K.RING_FIT = 1        -- each ring's box is sized by this: the Classic ring's heavier rim draws a size down
function K.Ring(tex)
    for _, atlas in ipairs({ CANNON_RING, K.RING_RETAIL }) do
        if HasAtlas(atlas) then tex:SetAtlas(atlas); return true end
    end
    local info = HasAtlas(K.RING_CLASSIC) and C_Texture.GetAtlasInfo(K.RING_CLASSIC)
    if info then
        local L, R, T, B, c = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord, K.RING_CLASSIC_CUT
        tex:SetTexture(info.file or info.filename)
        tex:SetTexCoord(L + (R - L) * c[1], L + (R - L) * c[2], T + (B - T) * c[3], T + (B - T) * c[4])
        local round = tex:GetParent():CreateMaskTexture()
        round:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        round:SetAllPoints(tex)
        tex:AddMaskTexture(round)
        K.RING_FIT = 0.86
        return true
    end
    tex:SetTexture(Media.Tex("ring"))
    tex:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    return false
end

-- A cannon cog on `frame` (media/pegs/<name>*): its soft shadow, its metal, then two still lights over it, a
-- wash with the streaks a turned disc catches and a hard light on its edges, each cut to the cog by a mask that
-- turns with it, so it stays lit from the top left like the cannon's ring at every angle. Takes sublevels
-- sub - 1 .. sub + 2. The lights are left off where masks can't turn, rather than lighting the wrong shape.
function K.Cog(frame, name, size, sub)
    local function T(file) return Media.Tex("pegs/" .. name .. file) end
    local c = { masks = {} }
    c.shadow = frame:CreateTexture(nil, "ARTWORK", nil, sub - 1)
    c.shadow:SetTexture(T("_shadow"), "CLAMP", "CLAMP", "TRILINEAR")
    c.shadow:SetAlpha(0.7)
    c.shadow:SetSize(size * K.GEAR_SHADOW_BOX, size * K.GEAR_SHADOW_BOX)
    c.tex = frame:CreateTexture(nil, "ARTWORK", nil, sub)
    c.tex:SetTexture(T(""), "CLAMP", "CLAMP", "TRILINEAR")
    c.tex:SetSize(size, size)
    c.lights = {}
    local mask = frame:CreateMaskTexture()
    if mask.SetRotation then
        for i, layer in ipairs({ "light", "edge" }) do
            mask = mask or frame:CreateMaskTexture()
            local light = frame:CreateTexture(nil, "ARTWORK", nil, sub + i)
            light:SetTexture(T("_" .. layer), "CLAMP", "CLAMP", "TRILINEAR")
            light:SetSize(size, size)
            mask:SetTexture(T(i == 1 and "_mask" or "_edgemask"), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(light)
            light:AddMaskTexture(mask)
            c.lights[i], c.masks[i] = light, mask
            mask = nil
        end
    end
    return c
end

function K.PlaceCog(c, x, y)
    Media.Place(c.tex, x, y)
    for _, light in ipairs(c.lights) do Media.Place(light, x, y) end
    Media.Place(c.shadow, x + 1, y + 3)
end

function K.TurnCog(c, a)
    if c.turned == a then return end        -- turned every frame; a cog standing still is left be
    c.turned = a
    c.tex:SetRotation(a)
    c.shadow:SetRotation(a)
    for _, mask in ipairs(c.masks) do mask:SetRotation(a) end
end

local ICON = "Interface\\Icons\\"
-- Each master wears its class icon from character select: one cell of the class sheet.
local CLASS_SHEET = "Interface\\GLUES\\CHARACTERCREATE\\UI-CharacterCreate-Classes"
local CLASS_CELLS = {
    WARRIOR = { 0, 0.25, 0, 0.25 }, MAGE = { 0.25, 0.5, 0, 0.25 }, ROGUE = { 0.5, 0.75, 0, 0.25 },
    DRUID = { 0.75, 1, 0, 0.25 }, HUNTER = { 0, 0.25, 0.25, 0.5 }, SHAMAN = { 0.25, 0.5, 0.25, 0.5 },
    PRIEST = { 0.5, 0.75, 0.25, 0.5 }, WARLOCK = { 0.75, 1, 0.25, 0.5 }, PALADIN = { 0, 0.25, 0.5, 0.75 },
}
local function ClassCell(class)
    local c = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class] or CLASS_CELLS[class]
    return c[1], c[2], c[3], c[4]
end
local function SetClassIcon(tex, m, pad)
    local l, r, t, b = ClassCell(m.class)
    local p = (r - l) * (pad or 0)
    tex:SetTexture(CLASS_SHEET)
    tex:SetTexCoord(l + p, r - p, t + p, b - p)
end
local MASTERS = {
    warrior = { class = "WARRIOR", name = "AP_WARRIOR", power = "AP_WARRIOR_POWER", desc = "AP_WARRIOR_DESC" },
    pyromancer = { class = "MAGE", name = "AP_PYROMANCER", power = "AP_PYROMANCER_POWER", desc = "AP_PYROMANCER_DESC" },
    hunter = { class = "HUNTER", name = "AP_HUNTER", power = "AP_HUNTER_POWER", desc = "AP_HUNTER_DESC" },
    priest = { class = "PRIEST", name = "AP_PRIEST", power = "AP_PRIEST_POWER", desc = "AP_PRIEST_DESC" },
    warlock = { class = "WARLOCK", name = "AP_WARLOCK", power = "AP_WARLOCK_POWER", desc = "AP_WARLOCK_DESC" },
    shaman = { class = "SHAMAN", name = "AP_SHAMAN", power = "AP_SHAMAN_POWER", desc = "AP_SHAMAN_DESC" },
}
-- the duel's class pick wears the same icons
K.MASTERS, K.SetClassIcon = MASTERS, SetClassIcon
-- The enhanced pegs, as a gem is socketed in the game: the peg keeps its own gem (its kind
-- still shows) and its setting is remade in the enhancement's own metal: polished chrome for Steel, beaded gold, toothed blued steel for
-- Sharpened, riveted iron for Weighted, a clear band for Glass, clover green with gold studs
-- for Lucky; light plays on it (K.GLINT). Neutral and Bomb pegs are plain pegs remade
-- whole: the gem itself becomes a pearl, or a ruby in the bomb brick's colour. Glass is see-through. The icons: the remade gems
-- Neutral and Bomb need.
local MOD_ICONS = {
    neutral = "INV_Misc_Gem_Pearl_04", sharpened = "Ability_GlaiveToss", weighted = "INV_Stone_WeightStone_05",
    glass = "INV_Misc_Gem_Diamond_01", steel = "INV_Ingot_07",
    lucky = "INV_Misc_Dice_01", bomb = "INV_Misc_Bomb_05",
}
-- a client without one of them (the Classic clients lack the glaive, TBC the dice) shows its stand-in
for kind, alt in pairs({ sharpened = "INV_Stone_SharpeningStone_01", lucky = "INV_Misc_Ticket_Tarot_Maelstrom_01" }) do
    if Media.GameFile({ ICON .. MOD_ICONS[kind] }, false) == false then MOD_ICONS[kind] = alt end
end
K.MOD_FACE = { neutral = true, bomb = true }
-- icons cropped in past the usual edge, on its button (Sharpened: the glaive fills it)
K.MOD_CROP = { sharpened = 0.17 }
function K.ModIcon(tex, kind)
    local c = K.MOD_CROP[kind] or 0.07
    tex:SetTexture(ICON .. MOD_ICONS[kind])
    tex:SetTexCoord(c, 1 - c, c, 1 - c)
end
-- a remade face that is a gem tinted in the enhancement's colour, like its brick (Bomb: a ruby)
K.MOD_GEM = { bomb = "INV_Misc_Gem_Ruby_01" }
-- a remade or tinted peg that still takes its enhancement's own setting (Bomb: a twisted fuse,
-- lit: a spark creeps round it)
K.MOD_SET = { bomb = true }
-- a brick has no face to remake, so it takes the colour of the round peg's icon (Neutral: the pearl)
K.BRICK_TINT = { neutral = { 1, 0.93, 0.62 } }
K.KW_GREEN = { 0.12, 1, 0 }   -- the keywords' green: Echo's rings
-- the light on an enhanced setting: how many glints, their art, colour and peak size
--   steel: two hard white stars chasing round the chrome;
--   glass: one long streak sweeping across; lucky: green clover-twinkles; sharpened: a bright
--   point flicking from tooth to tooth; weighted: none, iron is dull
K.GLINTS = 5
K.GLINT = {
    steel = { n = 2, art = STAR, col = { 1, 1, 1 }, size = 9 },
    glass = { n = 1, art = "spark", col = { 0.8, 0.97, 1 }, size = 12 },
    lucky = { n = 3, art = STAR, col = { 0.5, 1, 0.45 }, size = 6 },
    bomb = { n = 2, art = "spark", col = { 1, 0.72, 0.28 }, size = 9, halo = "glow" },   -- glint 1 is the ember's glow
    sharpened = { n = 1, art = STAR, col = { 0.7, 0.9, 1 }, size = 8 },
}
K.FUSE_SPEED = 0.18           -- turns a second the bomb's spark makes round its fuse
-- a bomb peg once it has gone off: its gem charred, its fuse ash, an ember's glow (under LitBreath)
K.CHAR = { gem = { 0.22, 0.2, 0.19 }, setting = { 0.42, 0.39, 0.36 }, ember = { 0.45, 0.1, 0.02 }, shine = 0.3 }
K.GLINT_UNDER_ENCHANT = 0.35   -- an enhanced setting's glints on a peg that is enchanted as well
K.GLASS_ALPHA = 0.62        -- a Glass peg's gem, unlit
-- the enchantments' colours: their ring on the board, their sparks and tooltips
local ENCHANT_COLORS = { crusader = { 1, 0.82, 0.25 }, fiery = { 1, 0.3, 0.12 }, mongoose = { 0.45, 0.9, 1 } }
-- How each enchantment glows on the board, after its weapon glow in the game:
-- Crusader a pale holy shimmer with twinkling stars, Fiery a flickering blaze
-- shedding embers, Mongoose slow cyan tendrils sprouting off it.
-- The glow round an Enchanted buff's card and tray slot: Crusader blue, Fiery red, Mongoose teal
K.ENCHANT_GLOW = { crusader = { 0.35, 0.6, 1 }, fiery = { 1, 0.22, 0.1 }, mongoose = { 0.2, 0.9, 0.75 } }
local ENCHANT_MOTES = 6
K.MOTE_COUNT = { crusader = 3, fiery = 1, mongoose = 6 }   -- Fiery: its hot core; Mongoose: two arcs of three
local ENCHANT_AURA = { crusader = { 1, 0.92, 0.65 }, fiery = { 1, 0.4, 0.05 }, mongoose = { 0.3, 0.8, 1 } }
local ENCHANT_MOTE = { crusader = { 1, 0.97, 0.85 }, fiery = { 1, 0.8, 0.35 }, mongoose = { 0.8, 1, 1 } }
K.MOTE_ART = { crusader = STAR, fiery = "glow", mongoose = "spark" }
-- Two enchantments on one peg: the one first in K.ENCHANT_LEAD leads with its ring, motes and
-- glow; the other is an inner ring breathing against it, and takes every other star (or the
-- second arc of tendrils). Their auras blend. K.ENCHANT_PAIR[a][b] is the pair's look, either way round.
K.ENCHANT_LEAD = { crusader = 1, mongoose = 2, fiery = 3 }
K.ENCHANT_PAIR = {}
do
    for a in pairs(ENCHANT_COLORS) do K.ENCHANT_PAIR[a] = {} end
    for a in pairs(ENCHANT_COLORS) do
        for b in pairs(ENCHANT_COLORS) do
            if K.ENCHANT_LEAD[a] < K.ENCHANT_LEAD[b] then
                local ca, cb = ENCHANT_AURA[a], ENCHANT_AURA[b]
                local look = { lead = a, second = b,
                    aura = { (ca[1] + cb[1]) / 2, (ca[2] + cb[2]) / 2, (ca[3] + cb[3]) / 2 } }
                K.ENCHANT_PAIR[a][b], K.ENCHANT_PAIR[b][a] = look, look
            end
        end
    end
end
-- A peg's enchantment look: its pair's (above) when it carries two, else its one enchantment
function K.EnchantLook(p)
    local two = p.enchant2 and K.ENCHANT_PAIR[p.enchant]
    return two and two[p.enchant2] or p.enchant
end
K.EDGE2_ROUND, K.EDGE2_BRICK = GEM_SIZE + 3, 0.84   -- the inner ring's size: round, and brick's share of its inlay
local MOD_GLOW = { neutral = { 1, 1, 1 }, sharpened = { 0.3, 0.72, 1 }, weighted = { 1, 0.42, 0.38 },
    glass = { 0.75, 0.95, 1 }, steel = { 0.7, 0.75, 0.82 },
    lucky = { 0.45, 1, 0.45 }, bomb = { 0.86, 0.2, 0.07 }, }
-- a buff's rarity, in the colours of the game's item qualities
local RARITY_COLORS = {
    common = { 0.9, 0.9, 0.9 }, uncommon = { 0.12, 1, 0 }, rare = { 0, 0.44, 0.87 }, epic = { 0.64, 0.21, 0.93 },
    legendary = { 1, 0.5, 0 },
}
-- Lower qualities are dimmer: epic and legendary at full brightness
-- (legendary with sparks besides), rare and uncommon less so.
local RARITY_DIM = { common = 0.45, uncommon = 0.55, rare = 0.75, epic = 1, legendary = 1 }
-- how a score buff works, on its slot's corner, in its pops and in the counter's
-- hover, coloured by the box it changes: F (flat base) the chips blue, + (added
-- multiplier) the mult red. x (multiplied in) is white on a filled red badge,
-- with a real "×" so it never reads as a letter or the counter's own sign.
local KIND_COLORS = { F = { 0.3, 0.72, 1 }, ["+"] = { 1, 0.42, 0.38 }, x = { 1, 1, 1 } }
local TIMES_BADGE = { 0.78, 0.16, 0.14 }
local TIMES = "\195\151"     -- ×
local function RarityColor(rarity)
    local c, d = RARITY_COLORS[rarity] or GOLD, RARITY_DIM[rarity] or 1
    return { c[1] * d, c[2] * d, c[3] * d }
end
-- The multiplier counter's colour and size by how high it goes, in item
-- quality colours: grey, white, green, blue, purple, orange, then the artifact
-- gold beyond what almost any build reaches. (Ideal six-slot builds reach about
-- 25 around the middle of a run and 60 or more at the end.)
local MULT_TIERS = {
    { 0, { 0.62, 0.62, 0.62 } }, { 2, { 1, 1, 1 } }, { 4, { 0.3, 1, 0.25 } }, { 10, { 0.3, 0.65, 1 } },
    { 20, { 0.75, 0.4, 1 } }, { 40, { 1, 0.55, 0.1 } }, { 70, { 0.95, 0.85, 0.55 } },
}
-- The counter starts small and swells slowly with the multiplier, on a log
-- curve: about 14 at x1, 22 at x10, 26 at x25, and never past K.MULT_SIZE_MAX
-- (reached near x70).
-- The counter: a blue Base box and a red Mult box, the score being Base x Mult
local CHIPS_BLUE, MULT_RED, BOX_EDGE = { 0, 0.62, 1 }, { 1, 0.37, 0.33 }, { 0.07, 0.09, 0.12 }
local BOX_DIM = 0.72    -- the counter boxes sit dimmer than the colours themselves
-- the boxes' border by heat: the game's bronze, gold, then fire (a big tally runs hot)
local BRONZE_HOT = { { 0.78, 0.6, 0.32 }, { 1, 0.82, 0.3 }, { 1, 0.45, 0.1 } }
K.TALLY_FONT = 22
K.TALLY_SIZE = 0.75      -- the score plate's size, all of it
K.TICK_RED = { 1, 0.22, 0.19 }      -- the x ticker: a deeper red than the Mult box
local XP_PURPLE = { 0.58, 0, 0.55 }      -- the default experience bar
K.MULT_SIZE, K.MULT_SIZE_MAX, K.MULT_SIZE_AT = 13, 20, 70
local function MultStyle(total)
    local at = 1
    for i, t in ipairs(MULT_TIERS) do if total >= t[1] then at = i end end
    local grow = math.log(math.max(1, total)) / math.log(K.MULT_SIZE_AT)
    return math.floor(K.MULT_SIZE + (K.MULT_SIZE_MAX - K.MULT_SIZE) * math.min(1, grow)), MULT_TIERS[at][2], at
end
local BUFF_ICONS = {
    runeward = "INV_Chest_Cloth_23", huge = "INV_Misc_Gem_Emerald_01", frenzy = "INV_Misc_Gem_Opal_02", sapphire = "INV_Misc_Gem_Sapphire_02",
    shadowgem = "INV_Misc_Gem_Amethyst_01", arrow = "INV_Ammo_Arrow_02", 
    bluedragon = "Ability_Racial_BearForm", defensivestance = "Ability_Warrior_DefensiveStance",
    moonkin = "Spell_Nature_ForceOfNature", mark = "Ability_Hunter_SniperShot",
    hakkar = "INV_Misc_Orb_03", baron = "Spell_Shadow_Shadowform",
    mortal = "Ability_Creature_Poison_05",
    manywhelps = "INV_Misc_Head_Dragon_01", amethyst = "Spell_Arcane_TeleportOrgrimmar",
    orders = "Spell_Nature_UndyingStrength",
    rejuv = "Spell_Nature_Rejuvenation", regrowth = "Spell_Nature_ResistNature", tranquility = "Spell_Nature_Tranquility",
    wild = "Spell_Nature_Regeneration", flurryaxe = "INV_Jewelry_Talisman_01", superiormana = "INV_Potion_74",
    echoblast = "INV_Misc_ArmorKit_09", runeecho = "INV_Sword_13", strikeforms = "INV_Axe_12", strikeblast = "INV_Misc_Head_Dragon_01",
    echogrowth = "Spell_Nature_RavenForm", sealrune = "INV_Relics_LibramOfTruth", spread = "INV_Jewelry_Talisman_07",
    eyecthun = "Spell_Nature_Lightning", firelord = "INV_Jewelry_Amulet_05", perdition = "INV_Sword_48",
    ashjrethul = "INV_Weapon_Crossbow_09", maladath = "INV_Sword_49", serrar = "INV_Sword_01", nordrassil = "INV_Staff_30",
    sealright = "Ability_ThunderBolt", sealtruth = "Spell_Holy_HolySmite", seallight = "Spell_Holy_HealingAura", sealwisdom = "Spell_Holy_RighteousnessAura",
    ashbringer = "INV_Sword_2H_AshbringerCorrupt", thrashblade = "INV_Sword_36", justice = "INV_Axe_17",
    bauble = "INV_Potion_70", manapotion = "INV_Potion_73",
    bag = "INV_Misc_Bag_14", drainsoul = "INV_Axe_09", roughstone = "INV_Potion_76",
    scarablord = "INV_Misc_QirajiCrystal_01", 
    shield = "INV_Shield_10", lessermagic = "INV_Staff_01", greatermagic = "INV_Staff_10",
    stone = "INV_Enchant_DustStrange", holofield = "Spell_Fire_Immolation", showcase = "Spell_Nature_UnrelentingStorm",
    quintessence = "INV_Enchant_ShardBrilliantSmall", dust = "INV_Fabric_Silk_01", sharpstone = "INV_Stone_SharpeningStone_02",
    crystalvial = "INV_Drink_06", thoriumbar = "INV_Ingot_07", 
    rabbit = "INV_Misc_Foot_Kodo", bomb = "Spell_Fire_SelfDestruct", alchemist = "INV_Misc_Orb_01",
    copperrod = "INV_Staff_02", silverrod = "INV_Staff_11", arcaniterod = "INV_Staff_07", atieshstaff = "INV_Staff_Medivh",
    essence = "INV_Enchant_EssenceNetherLarge", righteous = "Spell_Holy_BlessingOfStrength", gemcutter = "INV_Enchant_ShardBrilliantLarge", nexusgem = "INV_Enchant_ShardNexusLarge", converter = "INV_Pants_04",
    brotherhood = "INV_Hammer_05", shards = "INV_Misc_Gem_Crystal_03", radiant = "INV_Misc_Dust_02",vampiric = "INV_Misc_ScrewDriver_02", astral = "INV_Enchant_EssenceAstralLarge", mystic = "INV_Enchant_EssenceMysticalLarge",
    eternalessence = "INV_Enchant_EssenceEternalLarge", hammer = "INV_Hammer_20", spanner = "INV_Misc_Wrench_01", titans = "Spell_Arcane_PortalDarnassus",
    writ = "INV_Jewelry_Ring_01", rumsey = "INV_Drink_04", windseeker = "INV_Sword_39",
    mirrorimage = "INV_Sword_55",
    squid = "INV_Potion_41",
    grog = "INV_Drink_04", blink = "Spell_Arcane_Blink",
    charge = "Ability_Warrior_Charge", phaseshift = "Spell_Shadow_ImpPhaseShift", deathray = "INV_Gizmo_08",
    handofrag = "INV_Hammer_Unique_Sulfuras", lightshield = "Spell_Nature_LightningShield", cleave = "Ability_Warrior_Challange", heroicstrike = "Ability_Rogue_Eviscerate",
    earthshaker = "Spell_Nature_Invisibilty", livingbomb = "INV_Misc_Bomb_07",
    overpower = "Ability_Warrior_Riposte", bloodthirst = "Ability_Rogue_Rupture", recklessness = "Ability_Rogue_KidneyShot",
    hibomb = "Spell_Fire_Fire", darkironbomb = "Spell_Fire_Flare", goblinmine = "Spell_Holy_Excorcism_02", demolisher = "Spell_Frost_FrostBrand",
    grenade = "Spell_Fire_MeteorStorm", finkle = "INV_Misc_Bomb_04", dragongun = "INV_Musket_04",
    goblinbumpers = "Trade_Engineering",
    runecloth = "INV_Misc_Bag_19", jumpercables = "INV_Misc_EngGizmos_11", shieldblock = "Ability_Defend",
    aimedshot = "INV_Spear_07", giants = "INV_Potion_61", firewater = "INV_Potion_92", titanflask = "INV_Potion_62",
    innerfire = "Spell_Holy_InnerFire", holynova = "Spell_Holy_HolyNova", powerinfusion = "Spell_Holy_PowerInfusion",
    holywrath = "Spell_Holy_Excorcism", immovable = "Spell_Frost_ChillingArmor", stinger = "INV_Weapon_Bow_14",
    arcaneshot = "Ability_ImpalingBolt", concussive = "Spell_Frost_Stun", hawk = "Spell_Nature_RavenForm",
    rapidfire = "Ability_Hunter_RunningShot", hamstring = "Spell_Shadow_RitualOfSacrifice", kick = "Ability_Kick", bladeflurry = "Ability_Warrior_PunishingBlow",
    stormstrike = "Spell_Shadow_ShadowWordDominate", fireblast = "INV_Misc_Bomb_06", flameshock = "INV_Misc_Bomb_03",
    bigironbomb = "INV_Misc_Bomb_01", rainoffire = "INV_Misc_Bomb_02", 
    bottomless = "INV_Misc_Bag_13", onyxiabag = "INV_Misc_Bag_22",
    deepwounds = "Ability_BackStab", windfury = "Spell_Nature_Windfury",
    sweeping = "Ability_Rogue_SliceDice", weightstone = "INV_Stone_WeightStone_02", ravager = "INV_Weapon_Halberd_05",
    smitehammer = "INV_Hammer_09", luckyhat = "INV_Helmet_31", innerfocus = "Spell_Frost_WindWalkOn",
    shadowflame = "INV_Staff_06", judgement = "INV_Helmet_74", petrifiedleaf = "Spell_Nature_ResistNature",
    headnefarian = "INV_Misc_Head_Dragon_Black", dominance = "INV_Staff_13", 
    ignite = "Spell_Fire_Volcano",
    rougharrow = "INV_Ammo_Arrow_01", jaggedarrow = "INV_Weapon_ShortBlade_25", doomshot = "Ability_Hunter_CriticalShot", lamina = "INV_Weapon_Bow_12",
    rhokdelar = "INV_Weapon_Bow_01", greatermight = "INV_Chest_Cloth_25", trueshot = "INV_Crown_02", warchief = "INV_Helmet_70",
    ashkandi = "INV_Sword_50", bloodfury = "Racial_Orc_BerserkerStrength", combustion = "Spell_Fire_SealOfFire", bestialwrath = "Ability_Druid_FerociousBite",
    herocharm = "INV_Jewelry_Necklace_13",
}
-- classic items take their icon from the item itself; the names above are the fallbacks
local ITEM_ICONS = {
    huge = 12364, sapphire = 12361, shadowgem = 1210, arrow = 18042,
    hakkar = 19802,
    ashbringer = 22691,
    justice = 871, bag = 14155,
    scarablord = 21218, quintessence = 14343, dust = 4306,
    sharpstone = 2863, crystalvial = 18256, thoriumbar = 12359, alchemist = 9149,
    copperrod = 6218, silverrod = 11145, arcaniterod = 11288, atieshstaff = 22589, gemcutter = 14344,
    rumsey = 21151, windseeker = 19019, squid = 13512, grog = 18269,
    shadowflame = 19356, judgement = 16955, petrifiedleaf = 18703, headnefarian = 19003, dominance = 18842,
    weightstone = 3240, ravager = 7717, smitehammer = 7230, luckyhat = 19972,
    mirrorimage = 19865, converter = 22385, runeecho = 1482, ignite = 7078,
    deathray = 10645, finkle = 10586, goblinbumpers = 18587,
    runecloth = 14046, jumpercables = 7148, giants = 9206, firewater = 12820, titanflask = 13510, immovable = 19321, stinger = 21616,
    frenzy = 3864, stone = 10940, writ = 12344, handofrag = 17182,
    drainsoul = 12784, shield = 17066,
    radiant = 10505, livingbomb = 4384,
    astral = 11082, mystic = 11135, hammer = 5956, spanner = 6219, vampiric = 10498, titans = 18168,
    bottomless = 14156, onyxiabag = 17966,
    jaggedarrow = 11285, doomshot = 12654, rhokdelar = 18713, ashkandi = 11726, herocharm = 19950,
    lessermagic = 6339, greatermagic = 11130, essence = 11175, eternalessence = 16203, nexusgem = 20725,
    thrashblade = 17705, demolisher = 11684, bauble = 2455, manapotion = 6149, roughstone = 13444,
    flurryaxe = 11815, superiormana = 13443,
    firelord = 18814, perdition = 18816, ashjrethul = 19361, maladath = 19351, serrar = 18348,
    nordrassil = 18608,
}

-- The baseline buffs dress for the run master's class, rising a tier at a time: Base is a
-- weapon, Mult is armour, x is a class spell (starting spell up to an iconic one, through its legendary).
-- The other legendaries (Rhok'delar, Savage Gladiator Chain, Thunderfury) stay the same for everyone.
-- Each entry is { name, icon }; names and icons checked against Wowhead classic.
do
    local BASE, MULT, TIMES = { "rougharrow", "jaggedarrow", "doomshot", "lamina" },
        { "runeward", "greatermight", "trueshot", "warchief" }, { "bloodfury", "combustion", "bestialwrath", "herocharm", "eyecthun" }
    local CLASS_BASELINE = {
        WARRIOR = {
            { "Worn Shortsword", "INV_Sword_04" }, { "Thick War Axe", "INV_ThrowingAxe_01" }, { "Whirlwind Axe", "INV_Axe_12" }, { "Bonereaver's Edge", "INV_Sword_12" },
            { "Recruit's Shirt", "INV_Shirt_05" }, { "Green Iron Helm", "INV_Helmet_03" }, { "Spaulders of Valor", "INV_Shoulder_30" }, { "Helm of Wrath", "INV_Helmet_71" },
            { "Rend", "Ability_Gouge" }, { "Overpower", "Ability_MeleeDamage" }, { "Bloodthirst", "Spell_Nature_BloodLust" }, { "Recklessness", "Ability_CriticalStrike" }, { "Death Wish", "Spell_Shadow_DeathPact" },
        },
        PALADIN = {
            { "Battleworn Hammer", "INV_Hammer_15" }, { "Heavy Bronze Mace", "INV_Mace_08" }, { "Shimmering Platinum Warhammer", "INV_Hammer_07" }, { "Chromatically Tempered Sword", "INV_Sword_51" },
            { "Squire's Shirt", "INV_Shirt_01" }, { "Ironforge Breastplate", "INV_Chest_Plate05" }, { "Lightforge Spaulders", "INV_Shoulder_10" }, { "Judgement Crown", "INV_Helmet_74" },
            { "Holy Light", "Spell_Holy_HolyBolt" }, { "Judgement", "Spell_Holy_RighteousFury" }, { "Consecration", "Spell_Holy_InnerFire" }, { "Divine Shield", "Spell_Holy_DivineIntervention" }, { "Holy Shock", "Spell_Holy_SearingLight" },
        },
        HUNTER = {
            { "Worn Shortbow", "INV_Weapon_Bow_05" }, { "Deadly Blunderbuss", "INV_Weapon_Rifle_07" }, { "Venomstrike", "INV_Weapon_Bow_10" }, { "Striker's Mark", "INV_Weapon_Bow_08" },
            { "Trapper's Shirt", "INV_Shirt_07" }, { "Golden Scale Coif", "INV_Helmet_36" }, { "Beaststalker's Cap", "INV_Helmet_24" }, { "Dragonstalker's Helm", "INV_Helmet_05" },
            { "Raptor Strike", "Ability_MeleeDamage" }, { "Serpent Sting", "Ability_Hunter_Quickshot" }, { "Multi-Shot", "Ability_UpgradeMoonGlaive" }, { "Trueshot Aura", "Ability_TrueShot" }, { "Bestial Wrath", "Ability_Druid_FerociousBite" },
        },
        ROGUE = {
            { "Worn Dagger", "INV_Weapon_ShortBlade_05" }, { "Tail Spike", "INV_Weapon_ShortBlade_10" }, { "Shadowfang", "INV_Sword_13" }, { "Perdition's Blade", "INV_Sword_48" },
            { "Footpad's Shirt", "INV_Shirt_05" }, { "White Bandit Mask", "INV_Misc_Cape_11" }, { "Blackened Defias Armor", "INV_Chest_Leather_08" }, { "Bloodfang Hood", "INV_Helmet_41" },
            { "Sinister Strike", "Spell_Shadow_RitualOfSacrifice" }, { "Eviscerate", "Ability_Rogue_Eviscerate" }, { "Ambush", "Ability_Rogue_Ambush" }, { "Adrenaline Rush", "Spell_Shadow_ShadowWordDominate" }, { "Cold Blood", "Spell_Ice_Lament" },
        },
        PRIEST = {
            { "Worn Mace", "INV_Mace_03" }, { "Wand of Eventide", "INV_Wand_01" }, { "Banshee Finger", "INV_Weapon_ShortBlade_18" }, { "Dragon's Touch", "INV_Wand_11" },
            { "Neophyte's Shirt", "INV_Shirt_01" }, { "Truefaith Gloves", "INV_Gauntlets_16" }, { "Devout Crown", "INV_Crown_01" }, { "Halo of Transcendence", "INV_Helmet_24" },
            { "Smite", "Spell_Holy_HolySmite" }, { "Holy Fire", "Spell_Holy_SearingLight" }, { "Mind Blast", "Spell_Shadow_UnholyFrenzy" }, { "Mind Flay", "Spell_Shadow_SiphonMana" }, { "Vampiric Embrace", "Spell_Shadow_UnsummonBuilding" },
        },
        SHAMAN = {
            { "Battleworn Hammer", "INV_Hammer_15" }, { "Mighty Iron Hammer", "INV_Hammer_04" }, { "Seeping Willow", "INV_Hammer_17" }, { "Fang of the Mystics", "INV_Weapon_ShortBlade_06" },
            { "Primitive Mantle", "INV_Misc_Cape_14" }, { "Golden Scale Cuirass", "INV_Chest_Chain_06" }, { "Coif of Elements", "INV_Helmet_04" }, { "Helmet of Ten Storms", "INV_Helmet_69" },
            { "Lightning Bolt", "Spell_Nature_Lightning" }, { "Earth Shock", "Spell_Nature_EarthShock" }, { "Flame Shock", "Spell_Fire_FlameShock" }, { "Chain Lightning", "Spell_Nature_ChainLightning" }, { "Elemental Mastery", "Spell_Nature_WispHeal" },
        },
        MAGE = {
            { "Bent Staff", "INV_Staff_08" }, { "Lesser Magic Wand", "INV_Staff_02" }, { "Witchblade", "INV_Weapon_ShortBlade_25" }, { "Azuresong Mageblade", "INV_Sword_39" },
            { "Apprentice's Robe", "INV_Chest_Cloth_23" }, { "Cindercloth Robe", "INV_Chest_Cloth_25" }, { "Magister's Crown", "INV_Crown_02" }, { "Netherwind Crown", "INV_Helmet_70" },
            { "Fireball", "Spell_Fire_FlameBolt" }, { "Frostbolt", "Spell_Frost_FrostBolt02" }, { "Pyroblast", "Spell_Fire_Fireball02" }, { "Combustion", "Spell_Fire_SealOfFire" }, { "Arcane Power", "Spell_Nature_Lightning" },
        },
        WARLOCK = {
            { "Worn Dagger", "INV_Weapon_ShortBlade_05" }, { "Lesser Mystic Wand", "INV_Staff_02" }, { "Scepter of the Unholy", "INV_Mace_07" }, { "Soulseeker", "INV_Staff_15" },
            { "Acolyte's Robe", "INV_Chest_Cloth_24" }, { "Shadoweave Robe", "INV_Chest_Cloth_38" }, { "Dreadmist Mask", "INV_Helmet_29" }, { "Nemesis Skullcap", "INV_Helmet_08" },
            { "Shadow Bolt", "Spell_Shadow_ShadowBolt" }, { "Corruption", "Spell_Shadow_AbominationExplosion" }, { "Death Coil", "Spell_Shadow_DeathCoil" }, { "Shadowburn", "Spell_Shadow_ScourgeBuild" }, { "Soul Fire", "Spell_Fire_Fireball02" },
        },
        DRUID = {
            { "Bent Staff", "INV_Staff_08" }, { "Foamspittle Staff", "INV_Staff_06" }, { "Living Root", "INV_Staff_25" }, { "Warden Staff", "INV_Staff_29" },
            { "Novice's Robe", "INV_Chest_Cloth_34" }, { "Green Leather Armor", "INV_Chest_Leather_08" }, { "Wolfshead Helm", "INV_Helmet_04" }, { "Stormrage Cover", "INV_Helmet_09" },
            { "Wrath", "Spell_Nature_AbolishMagic" }, { "Moonfire", "Spell_Nature_StarFall" }, { "Starfire", "Spell_Arcane_StarFire" }, { "Hurricane", "Spell_Nature_Cyclone" }, { "Innervate", "Spell_Nature_Lightning" },
        },
    }
    -- the run's master picks the class (both mage masters dress as a mage)
    local MASTER_CLASS = { warrior = "WARRIOR", pyromancer = "MAGE", hunter = "HUNTER", priest = "PRIEST", warlock = "WARLOCK", shaman = "SHAMAN" }
    function K.DressBaselines(master)
        local set = CLASS_BASELINE[MASTER_CLASS[master] or "MAGE"]
        for col, keys in ipairs({ BASE, MULT, TIMES }) do
            for tier, key in ipairs(keys) do
                local e = set[(col - 1) * 4 + tier]
                L["AP_B_" .. key:upper()] = e[1]
                BUFF_ICONS[key], ITEM_ICONS[key] = e[2], nil
            end
        end
    end
end

-- A buff's icon: the item's own where it is one, else the named icon. A client without the item
-- answers with its question mark, 134400, so that counts as no answer.
local function BuffTex(key)
    local id = ITEM_ICONS[key]
    if id then
        local tex = (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)) or (GetItemIcon and GetItemIcon(id))
        if tex and tex ~= 134400 then return tex end
    end
    return ICON .. (BUFF_ICONS[key] or "INV_Misc_QuestionMark")
end

-- A buff's description says plainly what it adds: +N Base, +N Mult or xN. Its
-- numbers come from the game's own tables, so the text can never drift from the code.
local function Num(x)
    x = math.floor(x * 100 + 0.5) / 100          -- 1.15 - 1 is 0.1499999...
    if x % 1 == 0 then return ns.FullNumber(x) end
    return (("%.2f"):format(x):gsub("0+$", ""))
end
local function Pct(x) return Num(x * 100) end
local function Ord(n)
    local tail = (n % 100 >= 11 and n % 100 <= 13) and "th" or ({ "st", "nd", "rd" })[n % 10] or "th"
    return n .. tail
end
-- A buff's numbers fill the %s in AP_B_<KEY>_DESC: by default its `v` list, in order
-- (Game.BUFFS keeps them in the order the text uses them). These are the buffs whose
-- text wants them another way, or whose numbers are the game's own constants.
local DESC_ARGS = {
    fireblast = function(v) return Ord(v[1]), v[2] end,
    -- the growers: every Nth shot, what they gain, and the head start (GROWTH_HEAD_START shots' worth)
    flameshock = function(v) return v[2] end,
    bigironbomb = function(v) return v[2] end,
    rainoffire = function(v) return v[2] end,
    shadowflame = function(v) return v[3], v[2] end,
        shield = function() return Game.SHIELD_ORBS end,
    gemcutter = function() return Game.EnchantValues({ Rank = function() return 1 end }) end,
    mirrorimage = function() return Pct(Game.IRONFOE), Game.IRONFOE_MAX end,
    squid = function() return Game.FADE.squid[1], Game.FADE.squid[2] end,
    grog = function() return Game.FADE.grog[1], Game.FADE.grog[2] end,
    giants = function() return Game.FADE.giants[1], Game.FADE.giants[2] end,
    firewater = function() return Game.FADE.firewater[1], Game.FADE.firewater[2] end,
    titanflask = function() return Game.FADE.titanflask[1], Game.FADE.titanflask[2] end,
    deathray = function() return Game.DEATH_RAY_N end,
    phaseshift = function() return Game.PHASE_TIME end,
    lightshield = function() return Game.THUNDERFURY, Pct(Game.THUNDERFURY_REACH) end,
    cleave = function() return Game.CLEAVE_AFTER, Game.CLEAVE_N, Game.CLEAVE_MAX end,
    earthshaker = function() return Game.EARTHSHAKER end,
    livingbomb = function() return Game.LIVING_N end,
    finkle = function() return Game.FINKLE end,
}
-- The numbers in the keyword tips: enhancements, and the Big shot (Gnomish Shrink Ray's when held).
local KW_ARGS = {
    sharpened = function() return Game.SHARPENED end,
    weighted = function() return Game.WEIGHTED end,
    glass = function() return Game.GLASS_X, Pct(Game.GLASS_BREAK) end,
    steel = function() return Game.STEEL_X end,
    lucky = function() return Pct(Game.LUCKY_MULT_P), Game.LUCKY_MULT, Pct(Game.LUCKY_ORBS_P), Game.LUCKY_ORBS end,
    bigshot = function(g) return g:BigShot() end,
    fever = function() return Game.FEVER end,
    growth = function() return Game.GROWTH_HEAD_START end,
}

-- Keywords: {name} in a buff's text shows as the keyword in green (the rarity colour
-- of uncommon); hovering the buff lists what each keyword in it means.
local KEYWORD_COLOR = "|cff1eff00"
local BASE_HEX, MULT_HEX = "|cff4db8ff", "|cffff6b61"
local TRIGGER_HEX = "|cffb0b0b0"
-- A number says what it adds in words as well as colour: [+5] reads "+5 Base", [m+2] "+2 Mult".
function K.Words(text)
    return (text:gsub("%[(%+%d[^%]]*)%]", "[%1 " .. L.AP_G_BASE .. "]"):gsub("%[m(%+%d[^%]]*)%]", "[m%1 " .. L.AP_G_MULT .. "]"))
end
local function Keywords(raw)
    local list, seen = {}, {}
    for k in (raw or ""):gmatch("{(%w+)") do
        if not seen[k] and L["AP_KW_" .. k:upper()] then seen[k] = true; list[#list + 1] = k end
    end
    return list
end
-- Numbers carry their meaning in their colour: [+5] is Base (the chips' blue), [m+2] is
-- Mult (the mult's red), and xN is red too.
local function Tint(text)
    return (text:gsub("%[x%]", MULT_HEX .. "x|r"):gsub("%[(%+[^%]]*)%]", BASE_HEX .. "%1|r")
        :gsub("%[m(%+[^%]]*)%]", MULT_HEX .. "%1|r")
        :gsub("(%f[%a]x)(%d+%.?%d*)", function(x, n)
            local tail = n:match("%.$") or ""
            return MULT_HEX .. x .. n:sub(1, #n - #tail) .. "|r" .. tail
        end))
end
-- A limit line's own numbers in white: only digits outside any colour, so the
-- codes themselves (|cff1eff00...) and coloured words (keywords, x2) are left alone.
local function WhiteDigits(s)
    local out, depth, i = {}, 0, 1
    while i <= #s do
        local two = s:sub(i, i + 1)
        if two == "|c" then
            out[#out + 1] = s:sub(i, i + 9); depth = depth + 1; i = i + 10
        elseif two == "|r" then
            out[#out + 1] = two; depth = math.max(0, depth - 1); i = i + 2
        else
            local a, b = s:find("^%d+", i)
            if a and depth == 0 then
                out[#out + 1] = "|cffffffff" .. s:sub(a, b) .. "|r"; i = b + 1
            else
                out[#out + 1] = s:sub(i, i); i = i + 1
            end
        end
    end
    return table.concat(out)
end
-- word(s): plural unless the nearest number before it is 1, so "+%s orb(s)" stays
-- right whatever the constant is tuned to.
local function Plurals(text)
    return (text:gsub("()(%a+)%(s%)", function(at, word)
        local n = text:sub(1, at - 1):match("(%d+%.?%d*)%D*$")
        return word .. ((n and tonumber(n) == 1) and "" or "s")
    end))
end
local BuffParts
-- `g`, when given and holding the buff: a grower's lines each end with what it pays now
local function BuffDesc(key, g)
    local trigger, body, limit = BuffParts(key)
    if g and Game.GROWTH_OF[key] and g:Rank(key) > 0 then
        local now, i = g:GrowthNow(key), 0
        body = (body .. "|n"):gsub("(.-)|n", function(line)
            i = i + 1
            local v = now[i]
            if not v then return line .. "|n" end
            local x = i == 3
            local hex = (i == 1 and key ~= "petrifiedleaf") and BASE_HEX or MULT_HEX
            return line .. " |cffffffff(|r" .. hex .. (x and "x" or "+") .. Num(v) .. "|r|cffffffff)|r|n"
        end):sub(1, -3)
    end
    local parts = {}
    for _, p in ipairs({ trigger, body, limit }) do if p ~= "" then parts[#parts + 1] = p end end
    return table.concat(parts, "\n\n")
end

-- A buff's text in its three rows, coloured: the trigger (gold), what it does,
-- then any limit (dimmed, its numbers white). A one-line text is all effect.
function BuffParts(key)
    local text = L["AP_B_" .. key:upper() .. "_DESC"] or ""
    local b = Game.BUFF_BY_KEY[key]
    local args = { (DESC_ARGS[key] or unpack)((b and b.v) or {}) }
    for i, a in ipairs(args) do if type(a) == "number" then args[i] = Num(a) end end
    if text:find("%%s") then
        local ok, out = pcall(string.format, text, unpack(args))
        if ok then text = out end
    end
    text = Tint(K.Words(Plurals(text)))
    -- {name} or {name:N}: the keyword, with its count in brackets, like Explode(1)
    text = text:gsub("{(%w+):?([^}]*)}", function(k, n)
        local name = L["AP_KW_" .. k:upper()]
        if not name then return nil end
        return KEYWORD_COLOR .. name .. (n ~= "" and ("(" .. n .. ")") or "") .. "|r"
    end)
    -- colour codes inside a dimmed line hand back to the dim
    local function dim(line, hex) hex = hex or TRIGGER_HEX; return hex .. line:gsub("|r", "|r" .. hex) .. "|r" end
    local trigger, body, limit = text:match("^([^\n]*)\n?([^\n]*)\n?(.*)$")
    if body == "" and limit == "" then return "", trigger, "" end
    return dim(trigger, "|cffffd100"), body, limit ~= "" and dim(WhiteDigits(limit)) or ""
end
-- What an enchantment does, with Large Brilliant Shard's numbers when `g` holds it.
local function EnchantTip(kind, g)
    local crusader, fiery, mongoose = (g or Game):EnchantValues()
    if kind == "crusader" then return Tint(K.Words(L.AP_KW_CRUSADER_TIP:format(Num(crusader)))) end
    if kind == "fiery" then return Tint(K.Words(L.AP_KW_FIERY_TIP:format(Num(fiery)))) end
    if kind == "mongoose" then return Tint(L.AP_KW_MONGOOSE_TIP:format(Num(mongoose))) end
end
-- {name} or {name:N} in a tip is the keyword in green, like in a buff's text
local function KeywordText(tip)
    return (tip:gsub("{(%w+):?([^}]*)}", function(n, count)
        local name = L["AP_KW_" .. n:upper()]
        return name and (KEYWORD_COLOR .. name .. (count ~= "" and ("(" .. count .. ")") or "") .. "|r") or nil
    end))
end
-- A keyword's tip with its numbers filled in (KW_ARGS; `g` the game, for Hand of Edward
-- the Odd's Big shot). An enhanced peg on the board shows its enhancement's tip when hovered.
-- `raw` keeps {name} as written, for KeywordTip to find the keywords it names.
local function RuneTip(k, g, raw)
    local text = L["AP_KW_" .. k:upper() .. "_TIP"] or ""
    local args = KW_ARGS[k]
    if args then
        local list = { args(g or Game) }
        for i, a in ipairs(list) do if type(a) == "number" then list[i] = Num(a) end end
        local ok, out = pcall(string.format, text, unpack(list))
        if ok then text = out end
    end
    text = Tint(K.Words(Plurals(text)))
    return raw and text or KeywordText(text)
end
-- the keyword lines a buff's tooltip adds (or `text`'s, a menu tip's). Proc's heading says it is a chance, Proc(%).
local function KeywordTip(key, g, text)
    local game = g or Game
    local list, seen = Keywords(text or L["AP_B_" .. (key or ""):upper() .. "_DESC"]), {}
    for _, k in ipairs(list) do seen[k] = true end
    local i = 1
    while list[i] do          -- a tip may name other keywords: they are listed right under it
        local k = list[i]; i = i + 1
        local at = i
        local tip = EnchantTip(k, g) or RuneTip(k, g, true)
        -- Enchanted's tip can show the three values: its %s are Crusader's, Fiery's, Mongoose's
        if k == "enchanted" then
            local cr, fi, mo = game:EnchantValues()
            tip = Tint(K.Words(L.AP_KW_ENCHANTED_TIP:format(Num(cr), Num(fi), Num(mo))))
        end
        -- Enhanced's eight enhancements are named, not each explained: the tip stays short
        for n in tip:gmatch("{(%w+)") do
            if k ~= "enhanced" and not seen[n] and L["AP_KW_" .. n:upper()] then seen[n] = true; table.insert(list, at, n); at = at + 1 end
        end
        -- Enchanted's own line only repeats the three it names, listed right under it: just its name
        if k == "enchanted" then
            GameTooltip:AddLine(KEYWORD_COLOR .. L.AP_KW_ENCHANTED .. "|r")
        else
            tip = KeywordText(tip)
            local head = L["AP_KW_" .. k:upper()] .. (k == "proc" and "(%)" or "")
            GameTooltip:AddLine(KEYWORD_COLOR .. head .. "|r: " .. tip, 1, 1, 1, true)
        end
    end
end
AP.BuffDesc, AP.DESC_ARGS, AP.RuneTip, AP.EnchantTip = BuffDesc, DESC_ARGS, RuneTip, EnchantTip      -- for the tests
-- and what the guide (Guide.lua) writes and draws with
AP.KeywordText, AP.Tint, AP.BuffTex, AP.SetClassIcon, AP.MASTERS = KeywordText, Tint, BuffTex, SetClassIcon, MASTERS
K.MOD_ICONS, K.ENCHANT_COLORS, K.GOLD, K.MOD_GLOW = MOD_ICONS, ENCHANT_COLORS, GOLD, MOD_GLOW

local Module = {
    id = "pegcraft",
    nameKey = "AP_NAME",
    descKey = "AP_DESC",
    defaults = { games = 0, boards = 0, master = "pyromancer" },
    barHeight = 48,       -- the strip under the playfield the window makes room for (the buff bar)
    sidePad = K.SIDE_PAD, -- and the room either side of it for the table's wood rails
    sideClear = 14,       -- the sidebar's divider stands clear of the buff bar's last slot
}

local function Tex(name) return Media.Tex("pegs/" .. name) end

-- A round cut of an icon: the crop first, then the mask (the other way round
-- errors on this client).
local function Round(tex)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local m = tex:GetParent():CreateMaskTexture()
    m:SetTexture(PORTRAIT_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    m:SetAllPoints(tex)
    tex:AddMaskTexture(m)
    tex.roundMask = m
    return tex
end

-- The orb's face: a plain grey glass sphere, the same for every master (the orb, its counter and the menu art all use it).
local function OrbFace(tex)
    local o = K.ORB_PLAIN
    tex:SetTexture(Tex("ball"))
    tex:SetVertexColor(o.color[1], o.color[2], o.color[3])
    return o
end

-- The Wardrobe's orbs (Core/Cosmetics.lua): a Classic icon cut round in a ring of its own colour,
-- glowing its own colour, worn by every orb in play. Looks only. Orbs never turn:
-- pulse breathes its glow, burn flickers the glow like a flame,
-- shimmer runs the glow through the rainbow (hue turns a second), sheen breathes the glow
-- toward white, aura widens the glow (x its size), glint sweeps a streak of light across the face now and then. tint colours the
-- icon; crop zooms into part of it; tex wears baked art (media/pegs)
-- instead of an icon; sparkle winks small stars of its colour on the face. The first is everyone's: plain grey glass.
-- Each tier has its own flair (K.ORB_FLAIR), which an orb wears unless it says otherwise:
--   common     a plain cut gem, a little faded, in a silver ring, its glow soft
--   uncommon   the odd ones (a coin, a bomb, a murloc...), their glow breathing gently
--   rare       the striking ones, glowing strongly
--   epic       ring and interior one colour, a small steady glow round it
--   legendary  a large glow that sheens, a glint sweeping its face, stars winking on it
-- `fade` greys the icon a little, `glowA` is the glow's strength.
K.ORB_FLAIR = {
    common = { rim = { 0.85, 0.85, 0.85 }, fade = 0.35, glowA = 0.5 },
    uncommon = { glowA = 0.75, pulse = 2 },
    rare = { glowA = 0.95, pulse = 3 },
    epic = { glowA = 0.8, aura = 1.3, unified = true },
    legendary = { glowA = 1, aura = 1.8, sheen = 1.6, glint = true },
}
K.ORB_SKINS = {
    { id = "master", tier = "poor" },
    { id = "ruby", tier = "common", icon = "INV_Misc_Gem_Ruby_01", glow = { 1, 0.23, 0.31 } },
    { id = "emerald", tier = "common", icon = "INV_Misc_Gem_Emerald_01", crop = { 0.27, 0.73, 0.27, 0.73 }, glow = { 0.23, 1, 0.48 } },
    { id = "sapphire", tier = "common", icon = "INV_Misc_Gem_Sapphire_01", crop = { 0.3, 0.66, 0.28, 0.64 }, glow = { 0.29, 0.55, 1 } },
    { id = "topaz", tier = "common", icon = "INV_Misc_Gem_Topaz_02", crop = { 0.32, 0.68, 0.22, 0.58 }, glow = { 1, 0.6, 0.15 } },
    { id = "bomb", tier = "uncommon", icon = "INV_Misc_Bomb_04", crop = { 0.12, 0.76, 0.25, 0.89 }, rim = { 0.25, 0.25, 0.25 }, glow = { 1, 0.8, 0.2 }, burn = true },
    { id = "murloc", tier = "uncommon", icon = "INV_Misc_Head_Murloc_01", crop = { 0.36, 0.8, 0.4, 0.84 }, rim = { 0.4, 0.8, 0.7 }, glow = { 0.3, 0.95, 0.75 } },
    { id = "gyro", tier = "uncommon", icon = "INV_Gizmo_02", crop = { 0.56, 0.84, 0.6, 0.88 }, rim = { 0.45, 0.7, 0.72 }, glow = { 0.2, 0.95, 1 } },
    { id = "firework", tier = "uncommon", icon = "INV_Misc_MissileSmall_Red", crop = { 0.24, 0.58, 0.16, 0.5 }, rim = { 0.9, 0.3, 0.3 }, glow = { 0.35, 0.55, 1 }, burn = true },
    { id = "tin", tier = "uncommon", icon = "INV_Ore_Tin_01", crop = { 0.25, 0.75, 0.25, 0.75 }, rim = { 0.7, 0.72, 0.76 }, glow = { 0.75, 0.8, 0.88 } },
    { id = "sovereign", tier = "rare", icon = "INV_Misc_Coin_01", crop = { 0.38, 0.74, 0.48, 0.84 }, rim = { 1, 0.82, 0 }, glow = { 1, 0.82, 0 } },
    { id = "scrying", tier = "rare", icon = "INV_Misc_Orb_01", crop = { 0.2, 0.76, 0.12, 0.68 }, rim = { 0.72, 0.91, 0.88 }, glow = { 0.37, 1, 0.88 } },
    { id = "void", tier = "rare", icon = "INV_Misc_Orb_04", crop = { 0.22, 0.78, 0.22, 0.78 }, rim = { 0.35, 0.16, 0.48 }, glow = { 0.6, 0.25, 1 } },
    { id = "charged", tier = "rare", icon = "Spell_Nature_LightningOverload", crop = { 0.15, 0.85, 0.15, 0.85 }, rim = { 0.6, 0.8, 1 }, glow = { 0.35, 0.65, 1 }, burn = true },
    { id = "elune", tier = "rare", icon = "INV_Misc_Gem_Pearl_03", crop = { 0.22, 0.78, 0.22, 0.78 }, rim = { 0.85, 0.9, 1 }, glow = { 0.7, 0.8, 1 } },
    { id = "deepemerald", tier = "rare", icon = "INV_Misc_Gem_Emerald_02", crop = { 0.27, 0.73, 0.27, 0.73 }, rim = { 0.3, 0.75, 0.4 }, glow = { 0.1, 1, 0.3 } },
    { id = "bronze", tier = "rare", icon = "INV_Ore_Copper_01", crop = { 0.25, 0.75, 0.25, 0.75 }, rim = { 0.72, 0.42, 0.18 }, glow = { 1, 0.55, 0.25 } },
    { id = "arcane", tier = "rare", icon = "INV_Misc_Gem_Amethyst_01", crop = { 0.28, 0.68, 0.22, 0.62 }, rim = { 0.95, 0.5, 0.9 }, glow = { 1, 0.3, 0.85 } },
    { id = "dragonorb", tier = "epic", icon = "INV_Misc_Orb_02", crop = { 0.06, 0.56, 0.22, 0.72 }, glow = { 0.82, 0.5, 1 } },
    { id = "livingflame", tier = "epic", icon = "INV_Misc_Orb_03", crop = { 0.24, 0.76, 0.24, 0.76 }, glow = { 1, 0.45, 0.15 } },
    { id = "qiraji", tier = "epic", icon = "INV_Misc_QirajiCrystal_01", crop = { 0.28, 0.72, 0.24, 0.68 }, glow = { 1, 0.82, 0.48 } },
    { id = "sunpearl", tier = "epic", icon = "INV_Misc_Gem_Pearl_04", crop = { 0.2, 0.8, 0.2, 0.8 }, glow = { 1, 0.7, 0.82 } },
    { id = "brilliant", tier = "epic", icon = "INV_Enchant_ShardBrilliantLarge", crop = { 0.28, 0.68, 0.28, 0.68 }, glow = { 0.85, 0.92, 1 } },
    { id = "diamond", tier = "epic", icon = "INV_Misc_Gem_Diamond_01", crop = { 0.26, 0.72, 0.2, 0.66 }, glow = { 0.78, 0.9, 1 } },
    { id = "blackpearl", tier = "epic", icon = "INV_Misc_Gem_Pearl_07", crop = { 0.2, 0.8, 0.2, 0.8 }, rim = { 0.06, 0.06, 0.06 }, glow = { 0.2, 0.9, 0.85 } },
    { id = "silver", tier = "epic", icon = "INV_Ingot_01", crop = { 0.26, 0.54, 0.62, 0.9 }, glow = { 0.82, 0.88, 1 }, sheen = 1.2 },
    { id = "bloodstone", tier = "epic", icon = "INV_Misc_Gem_Bloodstone_01", crop = { 0.38, 0.78, 0.22, 0.62 }, glow = { 0.9, 0.12, 0.2 } },
    { id = "bluesapphire", tier = "epic", icon = "INV_Jewelcrafting_EmpyreanSapphire_02", crop = { 0.3, 0.7, 0.3, 0.7 }, glow = { 0.3, 0.65, 1 } },
    { id = "obsidian", tier = "legendary", icon = "INV_Stone_15", crop = { 0.3, 0.65, 0.25, 0.6 }, rim = { 0.05, 0.05, 0.06 }, glow = { 0.72, 0.6, 1 }, sparkle = { 0.9, 0.85, 1 } },
    { id = "goldheart", tier = "legendary", icon = "INV_Ore_Gold_01", crop = { 0.25, 0.75, 0.25, 0.75 }, rim = { 0.85, 0.6, 0.12 }, glow = { 1, 0.72, 0.2 }, sparkle = { 1, 0.95, 0.75 } },
    { id = "rosepearl", tier = "legendary", icon = "INV_Misc_Gem_Pearl_05", crop = { 0.22, 0.78, 0.22, 0.78 }, rim = { 1, 0.8, 0.88 }, glow = { 1, 0.7, 0.82 }, sparkle = { 1, 0.9, 0.95 } },
    { id = "sulfuras", tier = "legendary", icon = "INV_Hammer_Unique_Sulfuras", crop = { 0.32, 0.66, 0.08, 0.42 }, rim = { 1, 0.69, 0.25 }, glow = { 1, 0.42, 0 }, burn = true, sparkle = { 1, 0.85, 0.55 } },
}
K.ORB_SKIN = {}
for _, o in ipairs(K.ORB_SKINS) do
    K.ORB_SKIN[o.id] = o
    for k, v in pairs(K.ORB_FLAIR[o.tier] or {}) do
        if o[k] == nil then o[k] = v end
    end
    -- an epic's ring is its interior's colour, a touch paler
    if o.unified and not o.rim then
        local c = o.glow
        o.rim = { c[1] + (1 - c[1]) * 0.2, c[2] + (1 - c[2]) * 0.2, c[3] + (1 - c[3]) * 0.2 }
    end
    if o.glow then o.face = { color = o.glow } end
    if o.tex then o.icon = "tex" end
end
K.ORB_RIM = { 0.85, 0.62, 0.3 }      -- the plain orb's bronze ring
-- A Wardrobe orb's face texture and colour.
function K.OrbFace(face, skin)
    face:SetTexture(skin.tex and Media.Tex(skin.tex) or ICON .. skin.icon)
    local c = skin.crop or (skin.tex and K.CROP_FULL or K.CROP_ICON)
    face:SetTexCoord(c[1], c[2], c[3], c[4])
    local c = skin.tint or K.WHITE
    face:SetVertexColor(c[1], c[2], c[3])
    if face.SetDesaturation then face:SetDesaturation(skin.fade or 0) end
end
K.WHITE = { 1, 1, 1 }
-- A Wardrobe orb's face for an orb of radius r: just inside the middle of its ring (the ring is
-- drawn r * 2 + 5 across, its band about a fifth of the way in), so no edge of the icon shows past it.
function K.OrbFaceSize(r) return (r * 2 + 5) * 0.78 end
K.CROP_FULL, K.CROP_ICON = { 0, 1, 0, 1 }, { 0.08, 0.92, 0.08, 0.92 }
K.CROP_BUCKET = { 0.24, 0.76, 0.05, 0.95 }     -- a bucket's cell: the middle of its barrel's front
K.WORN_FIRST = { orb = "master", trail = "master", bucket = "oak" }   -- each slot's free look
-- the Wardrobe's bucket shows a catch this often: the board's sparks (in its catch colour) and its splash
K.WARDROBE_SPLASH = 2.4
K.WARDROBE_SPARK = { tex = ns.PegTrails.ART.SPARK, size = 9, life = 0.5, fall = 160, speed = 110, roll = true, twinkle = true, n = 12 }
-- A barrel's dress (back, front, two ramps, and the catch's fill, glow and halos) in a Wardrobe
-- bucket (Buckets.lua): its baked art, and its catch light (gold unless it has its own).
K.CATCH_FILL, K.CATCH_GLOW, K.CATCH_HALO = { 1, 0.85, 0.35 }, { 1, 0.57, 0.2 }, { 1, 0.75, 0.2 }
function K.DressBucket(d, look)
    d.back:SetTexture(Tex(look.art .. "_back"), nil, nil, "TRILINEAR")
    d.front:SetTexture(Tex(look.art .. "_front"), nil, nil, "TRILINEAR")
    for _, ramp in ipairs(d.ramps) do ramp:SetTexture(Tex(look.art .. "_ramp"), nil, nil, "TRILINEAR") end
    local c = look.catch
    local fill = c and { 0.5 + 0.5 * c[1], 0.5 + 0.5 * c[2], 0.5 + 0.5 * c[3] } or K.CATCH_FILL
    if d.fill then d.fill:SetVertexColor(fill[1], fill[2], fill[3]) end
    local g = c or K.CATCH_GLOW
    if d.glow then d.glow:SetVertexColor(g[1], g[2], g[3]) end
    local h = c or K.CATCH_HALO
    for _, halo in ipairs(d.halos or {}) do halo:SetVertexColor(h[1], h[2], h[3]) end
    if d.gleam and look.gleam then d.gleam:SetTexture(Media.Blp("pegs/" .. look.art .. "_gleam"), nil, nil, "TRILINEAR") end
end
-- A gleaming bucket's sweep of light (laid over its front): every GLEAM_EVERY seconds the baked
-- frames play across it in GLEAM_SWEEP.
K.GLEAM_EVERY, K.GLEAM_SWEEP, K.GLEAM_GRID = 3.5, 0.6, { 4, 2 }
function K.Gleam(g, on, t)
    local p = (t % K.GLEAM_EVERY) / K.GLEAM_SWEEP
    if not on or p >= 1 then g:Hide() return end
    local cols, rows = K.GLEAM_GRID[1], K.GLEAM_GRID[2]
    local i = math.floor(p * cols * rows)
    local c, r = i % cols, math.floor(i / cols)
    g:SetTexCoord(c / cols, (c + 1) / cols, r / rows, (r + 1) / rows)
    g:Show()
end
-- A glint for a face cut by Round: a soft streak of light, cut to the same circle.
function K.Glint(face)
    local g = face:GetParent():CreateTexture(nil, "ARTWORK", nil, 4)
    g:SetTexture(Media.Tex("glow"))
    g:SetBlendMode("ADD")
    g:AddMaskTexture(face.roundMask)
    g:Hide()
    -- and the sparkle's stars, which ride with it
    g.sparks = {}
    for i = 1, 3 do
        local st = face:GetParent():CreateTexture(nil, "ARTWORK", nil, 5)
        st:SetTexture("Interface\\Cooldown\\star4")
        st:SetBlendMode("ADD")
        st:Hide()
        st.next = i * 0.4
        g.sparks[i] = st
    end
    return g
end
function K.HideGlint(g)
    g:Hide()
    for _, st in ipairs(g.sparks) do st:Hide() end
end
K.SPARK_LIFE = 0.6
K.GLINT_EVERY, K.GLINT_SWEEP = 3.2, 0.55
-- A Wardrobe orb's motion this frame: `size` its face's, `glowSize` its glow's, t the clock.
function K.OrbMotion(skin, face, glow, size, glowSize, t, glint)
    face:SetSize(size, size)
    if glint then
        local p = (t % K.GLINT_EVERY) / K.GLINT_SWEEP
        if skin.glint and p < 1 then
            glint:ClearAllPoints()
            glint:SetPoint("CENTER", face, "CENTER", (p * 2 - 1) * size * 0.75, 0)
            glint:SetSize(size * 0.35, size * 1.8)
            if glint.SetRotation then glint:SetRotation(-0.5) end
            glint:SetVertexColor(1, 1, 1, 0.8 * math.sin(p * math.pi))
            glint:Show()
        else
            glint:Hide()
        end
        for _, st in ipairs(glint.sparks) do
            if skin.sparkle and t >= st.next then
                st.born, st.next = t, t + K.SPARK_LIFE + 0.4 + math.random() * 1.6
                local a, d = math.random() * 6.28, math.random() * 0.35
                st.x, st.y = math.cos(a) * d * size, math.sin(a) * d * size
            end
            local age = skin.sparkle and st.born and (t - st.born) / K.SPARK_LIFE or 1
            if age < 1 then
                local k = math.sin(age * math.pi)
                st:ClearAllPoints()
                st:SetPoint("CENTER", face, "CENTER", st.x, st.y)
                st:SetSize(size * 0.55 * k + 0.1, size * 0.55 * k + 0.1)
                st:SetVertexColor(skin.sparkle[1], skin.sparkle[2], skin.sparkle[3], k)
                st:Show()
            else
                st:Hide()
            end
        end
    end
    glowSize = glowSize * (skin.aura or 1)
    local g = skin.pulse and glowSize * (1 + 0.22 * math.sin(t * skin.pulse)) or glowSize
    glow:SetSize(g, g)
    glow:SetAlpha((skin.glowA or 1) * (skin.burn and (0.7 + 0.3 * math.sin(t * 13) * math.sin(t * 7.3)) or 1))
    if skin.shimmer then
        local h = (t * skin.shimmer % 1) * 6
        local x = 1 - math.abs(h % 2 - 1)
        local i = math.floor(h)
        local r, g, b = (i == 0 or i == 5) and 1 or (i == 1 or i == 4) and x or 0,
            (i == 1 or i == 2) and 1 or (i == 0 or i == 3) and x or 0,
            (i == 3 or i == 4) and 1 or (i == 2 or i == 5) and x or 0
        glow:SetVertexColor(r, g, b)
    end
    if skin.sheen then
        local k = 0.5 + 0.5 * math.sin(t * skin.sheen)
        local c = skin.glow
        glow:SetVertexColor(c[1] + (1 - c[1]) * 0.25 * k, c[2] + (1 - c[2]) * 0.25 * k, c[3] + (1 - c[3]) * 0.25 * k)
    end
end

-- The run's Cogs (Core/Cosmetics.lua): COG_BOARD for each board cleared, COG_MARKS for a board
-- that reached 2, 3 or all 4 bonus-orb marks, COG_WIN for a won run. A lost run keeps only
-- COG_LOST_SHARE of it, so the Cogs are in winning. Classic runs pay COG_CLASSIC_SHARE (they
-- have no board marks). One-offs: the first win with each master, the first time each board
-- reaches all 4 marks.
K.COG_BOARD = 2
K.COG_MARKS = { [2] = 2, [3] = 4, [4] = 8 }
K.COG_WIN = 200
K.COG_LOST_SHARE = 0.25
K.COG_CLASSIC_SHARE = 0.5
K.COG_FIRST_MASTER = 100
K.COG_FIRST_FULL = 40
K.COG_ROWS = 7          -- the over page's lines for them
K.END_BUFF_ROWS = 6      -- and for the buffs that did the most
K.END_BUFF_SHORT = 1e5   -- whose figures shorten from here
function K.CogIcon(size) return "|TInterface/Icons/INV_Misc_Gear_01:" .. (size or 0) .. ":" .. (size or 0) .. ":0:0:64:64:5:59:5:59|t" end

-- WoW's own Friz Quadrata for everything on the field, like the game's
-- floating combat text (its Cyrillic cut, or the Chinese font, where needed).
local function Friz()
    local f = Media.FontFile()
    return (f == "Fonts\\ARKai_T.ttf" or f == "Fonts\\FRIZQT___CYR.TTF") and f or "Fonts\\FRIZQT__.TTF"
end

-- The Colorblind option: letters that say what colour alone would. A peg's quality is the big
-- letter on it (plain pegs stay bare, so the ones that matter stand out), its enchantments small
-- letters at its corner. A letter goes once its peg is lit.
K.CB_KIND = { orange = "L", green = "R", purple = "E" }
K.CB_ENCH = { crusader = "C", fiery = "F", mongoose = "M" }
K.CB_RARITY = { common = "C", uncommon = "U", rare = "R", epic = "E", legendary = "L" }
K.CB_ALPHA, K.CB_ENCH_X, K.CB_ENCH_Y = 0.92, 9, -7
K.GuideMarks = {}

function K.MakeMark(layer, size, outline)
    local fs = layer:CreateFontString(nil, "OVERLAY")
    fs:SetFont(Friz(), size, outline)
    fs:SetTextColor(1, 1, 1)
    fs:SetAlpha(K.CB_ALPHA)
    fs:Hide()
    return fs
end

function K.PaintMarks(v, kind, enchant, enchant2, done)
    local on = ns.db.pegColorblind and not done
    local a = on and K.CB_KIND[kind] or false
    if v.cbA ~= a then
        v.cbA = a
        if a then v.cbKind:SetText(a) end
        v.cbKind:SetShown(a and true or false)
    end
    local b = on and enchant and K.CB_ENCH[enchant] or false
    if b and enchant2 then b = b .. (K.CB_ENCH[enchant2] or "") end
    if v.cbE ~= b then
        v.cbE = b
        if b then v.cbEnch:SetText(b) end
        v.cbEnch:SetShown(b and true or false)
    end
end

function K.PlaceMarks(v, x, y)
    if v.cbA then Media.Place(v.cbKind, x, y) end
    if v.cbE then Media.Place(v.cbEnch, x + K.CB_ENCH_X, y + K.CB_ENCH_Y) end
end

-- A buff's name, led by its rarity's letter under the Colorblind option.
function K.RarityName(name, rarity)
    if not ns.db.pegColorblind then return name end
    return "[" .. (K.CB_RARITY[rarity] or "?") .. "] " .. name
end

-- The option turned on or off: everything on screen now follows at once.
function K.RefreshMarks()
    Module:PaintPegs()
    for _, game in ipairs({ AP.Duel, AP.Group }) do
        for _, panel in pairs(game.panels or {}) do
            for _, v in ipairs(panel.shown) do game:PaintPeg(v) end
        end
    end
    for _, fs in ipairs(K.GuideMarks) do fs:SetShown(ns.db.pegColorblind and true or false) end
end

-- a count in an icon's bottom-right corner (stacks, counters, the shop and bag): Friz outlined, with
-- a hard 1px drop shadow under the outline so it reads from across the room the way the
-- action bar's numbers do (THICKOUTLINE clogs Friz's 8s and 6s at this size)
function K.CornerCount(fs, size)
    fs:SetFont(Friz(), size, "OUTLINE")
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(1, -1)
end

-- Sounds from the game itself: for each moment, Blizzard sound kits in order
-- of preference (the first this client knows is played), and the arcade's own
-- sound as a last resort.
local SOUNDS = {
    -- the orb's launch: a small arrow shot, the hunter's (quieter than the multishot whip)
    shoot = { own = "gemwaves/whip_hunter" },
    -- a blade's cut: Whirlwind, and every Strike (GemWaves' rogue knife)
    cut = { own = "gemwaves/slash_rogue" },
    fireball = { own = "pegs/sounds/kindle" },
    multishot = { own = "pegs/sounds/fx_whip" },
    insight = { own = "pegs/sounds/proc" },     -- a peg enchanted, a buff procs: the low UI pop
    echo = { own = "pegs/sounds/echo" },        -- an Echo: the same pop, louder under the Windfury swirl
    soulstone = { own = "pegs/sounds/fx_shadow" },
    chain = { own = "pegs/sounds/fx_zap" },
    frost = { own = "pegs/sounds/fx_frost" },
    shatter = { own = "pegs/sounds/mod_shatter" },   -- a Glass peg breaks
    style = { own = "pegs/sounds/proc" },
    -- play effects (lightning, blasts, arrows...) use half-volume copies: under the pegs, not over them
    explode = { own = "pegs/sounds/fx_explode" },
    -- the coin is kept for the one moment a new orb is acquired: it lands in the counter
    coin = { kits = { "LOOT_WINDOW_COIN_SOUND" }, file = "land" },
    -- the moments that lead to an orb (a bucket catch, a free-orb mark, a gold peg) get chimes
    -- a catch is no chime and no clink: the drop-out's thunk with a slight wooden knock, a touch louder
    bucket = { own = "pegs/sounds/bucket" },
    free = { own = "pegs/sounds/chime12" },
    -- the orb drops out the bottom and the shot is over: a pinball drain, the game's own recording of
    -- a club on wood, its boom trimmed and its crack cut, no clicks
    lost = { own = "pegs/sounds/out" },
    lost_extra = { own = "pegs/sounds/out_extra" },     -- an orb made mid-shot (Multi-Shot, Mirror Image...): half as loud
    clear = { own = "pegs/sounds/cleared" },     -- a quick climb of chimes, not the long quest fanfare
    -- Divine Fever, in the game's own holy spells (FileDataIDs; ours where the client lacks them):
    -- the camera closing in hums like a holy precast, the fever pops off as Power Infusion is cast
    -- on you, and the bonus buckets ring brighter the more they hold (Holy Bolt, Holy Light, the
    -- big holy impact)
    feverin = { fdid = 569306, own = "pegs/sounds/sparkle" },          -- sound/spells/holy_form_precast
    fever = { fdid = 568534, own = "pegs/sounds/shine" },              -- sound/spells/priest_powerinfusion1
    fever1 = { fdid = 569402, own = "pegs/sounds/catch" },             -- sound/spells/holybolt
    fever2 = { fdid = 569383, own = "pegs/sounds/chime12" },           -- sound/spells/holylight_low_head
    fever3 = { fdid = 567966, own = "pegs/sounds/cleared" },           -- sound/spells/holy_impactdd_uber_chest
    over = { own = "sounds/gameover" },     -- a short falling run on the pegs' own wood and gem taps
    victory = { kits = { "UI_BONUS_LOOT_ROLL_END", "LEVELUP" }, file = "warn" },     -- a brief triumphant sting for a won run
    -- the tally: low-key interface sounds (clicks, blips, clinks, a shimmer), never a
    -- fanfare. Each lists the client's kits in order of preference, ours if it has none.
    tally_tick = { kits = { "IG_MAINMENU_OPTION_CHECKBOX_ON" }, fallback = "pegs/sounds/chime03" },
    tally_times = { kits = { "IG_MAINMENU_OPTION_CHECKBOX_ON" }, fallback = "pegs/sounds/glass08" },
    tally_slam = { kits = { "UI_TRANSMOG_GEAR_SLOT_CLICK", "IG_CHARACTER_INFO_TAB" }, fallback = "pegs/sounds/glass10" },
    -- the score lands in the bar as a spell is set on an action bar ("~" finds a kit by
    -- part of its name); it leaves the plate in silence
    tally_land = { kits = { "IG_ABILITY_ICON_DROP", "~ABILITY_ICON_DROP", "~SPELL_ICON_DROP", "~ICON_DROP" }, fallback = "pegs/sounds/sparkle" },
    -- the score's rarity as its count lands: a touch brighter each step up, all short
    -- (junk and common have none)
    tally_uncommon = { kits = { "IG_QUEST_LIST_SELECT", "IG_CHARACTER_INFO_TAB" }, fallback = "pegs/sounds/sparkle" },
    tally_rare = { kits = { "UI_TRANSMOG_GEAR_SLOT_CLICK", "IG_CHARACTER_INFO_TAB" }, fallback = "pegs/sounds/sparkle" },
    tally_epic = { kits = { "UI_TRANSMOG_ITEM_CLICK", "IG_SPELLBOOK_OPEN" }, fallback = "pegs/sounds/shine" },
    tally_legendary = { kits = { "UI_TRANSMOG_APPLY", "UI_REFORGING_REFORGE" }, fallback = "pegs/sounds/shine" },
    -- an Upgrade taken: the forge's ring as the old cards clear for the fresh ones (the reforging
    -- sound, from a quieter copy)
    upgrade = { own = "pegs/sounds/upgrade" },
}
-- Taking a buff: the sound of buying that tier of gear (cloth, leather, mail, plate): the interface's
-- own item put-down files tried in order, then a kit, then the addon's chimes.
do
    local P_ = "Sound\\Interface\\PickUp\\"
    local COIN = "IG_BACKPACK_COIN_OK"
    SOUNDS.buff_common = { files = { P_ .. "PutDownCloth_Leather01.ogg" }, kits = { COIN }, fallback = "pegs/sounds/chime03" }
    SOUNDS.buff_uncommon = { files = { P_ .. "PutDownCloth_Leather01.ogg", P_ .. "PutDownLeather.ogg" }, kits = { COIN }, fallback = "pegs/sounds/chime06" }
    SOUNDS.buff_rare = { files = { P_ .. "PutDownSmallChain.ogg", P_ .. "PutDownLargeChain.ogg" }, kits = { COIN }, fallback = "pegs/sounds/glass08" }
    SOUNDS.buff_epic = { files = { P_ .. "PutDownLargeChain.ogg", P_ .. "PutDownMetalLarge.ogg", P_ .. "PutDownMetalSmall.ogg" }, kits = { "UI_TRANSMOG_ITEM_CLICK", COIN }, fallback = "pegs/sounds/glass10" }
    SOUNDS.buff_legendary = { files = { P_ .. "PutDownMetalLarge.ogg", P_ .. "PutDownGems.ogg" }, kits = { "UI_TRANSMOG_APPLY", "UI_LEGENDARY_LOOT_TOAST", COIN }, fallback = "pegs/sounds/shine" }
    -- the mechanical floor, in the same put-down files: the hatches' chain rattling back, the
    -- bumpers clunking home, a ring's tink off a bumper's cap
    SOUNDS.hatch = { files = { P_ .. "PutDownSmallChain.ogg", P_ .. "PutDownLargeChain.ogg" }, own = "pegs/sounds/proc" }
    SOUNDS.clunk = { files = { P_ .. "PutDownMetalSmall.ogg", P_ .. "PutDownMetalLarge.ogg" }, own = "pegs/sounds/proc" }
    SOUNDS.feverbump = { files = { P_ .. "PutDownRing.ogg", P_ .. "PickUpRing.ogg" }, own = "pegs/sounds/proc" }
    SOUNDS.coinflip = { files = { P_ .. "PickUpRing.ogg" }, own = "pegs/sounds/proc" }     -- Classic's coin toss, flicked up
end

local function Muted() return ns.db and ns.db.mute end

-- A sound kit's id: by its name, or "~PART" for the first kit (alphabetically) whose
-- name has PART in it; looked up once.
local kitFound = {}
local function KitId(kit)
    if not SOUNDKIT then return end
    if kit:sub(1, 1) ~= "~" then return SOUNDKIT[kit], kit end
    local hit = kitFound[kit]
    if hit == nil then
        local part = kit:sub(2)
        for name in pairs(SOUNDKIT) do
            if type(name) == "string" and name:find(part, 1, true) and (not hit or name < hit) then hit = name end
        end
        kitFound[kit] = hit or false
    end
    if hit then return SOUNDKIT[hit], hit end
end

-- a board's end fires a bucket, an orb home and the fanfare in one frame; a
-- sound is held back if it played a moment ago, and a frame has a ceiling
local lastPlayed, frameStamp, framePlays = {}, 0, 0
-- One shared budget for everything that happens mid-shot (hits, zaps, blasts, procs): a Chain Lightning
-- strikes all its pegs in one frame, and their sounds stacked into a jarring spike. Each play is stamped
-- here; once K.BUSY_N have played within K.BUSY_WINDOW, play effects are dropped and hits use their ducked copies.
K.BUSY_WINDOW, K.BUSY_N = 0.12, 4
local busyAt = { 0, 0, 0, 0, 0, 0, 0 }
local function Busy(now, n) return now - busyAt[n] < K.BUSY_WINDOW end
local function Stamp(now) table.insert(busyAt, 1, now); busyAt[#busyAt] = nil end
-- the board's moments (bucket, fanfare, tally) are never budgeted
local PLAY_FX = { chain = true, explode = true, multishot = true, soulstone = true, frost = true, shatter = true, fireball = true,
    insight = true, echo = true, style = true, free = true, cut = true }
local function Sound(name)
    if Muted() then return end
    local s = SOUNDS[name]
    if not s then return end
    local now = GetTime()
    if PLAY_FX[name] and Busy(now, K.BUSY_N) then return end
    if now - (lastPlayed[name] or 0) < 0.06 then return end
    if PLAY_FX[name] then Stamp(now) end
    lastPlayed[name] = now
    if now ~= frameStamp then frameStamp, framePlays = now, 0 end
    framePlays = framePlays + 1
    if framePlays > 5 then return end
    if s.fdid then      -- a file of the game's own (its handle comes back, to stop it early)
        local ok, handle = PlaySoundFile(s.fdid, "SFX")
        if ok then return handle end
    end
    if s.files then     -- the game's own files, the first that exists
        for _, f in ipairs(s.files) do
            local ok, handle = PlaySoundFile(f, "SFX")
            if ok then return handle end
        end
    end
    if s.own then Media.Play(s.own); return end        -- one of Peg'gul's own sounds
    for _, kit in ipairs(s.kits or {}) do
        local id = KitId(kit)
        if id then PlaySound(id, "SFX"); return end
    end
    if s.fallback then Media.Play(s.fallback); return end
    Media.Play("sounds/" .. s.file)
end

-- Peg hits are Peg'gul's own chimes (media\pegs\sounds): each peg struck in
-- a shot rings the next note up a scale, so a good shot climbs like a run of
-- bells. Round pegs are crystal, bricks are glass; an orange peg adds a
-- shimmer, the purple peg a sparkle.
local NOTES = 16
local lastHit, prevHit = 0, 0
K.DUCK_WINDOW = 0.15

local function HitSound(peg, chain)
    if Muted() then return end
    -- pegs struck in the same instant (a Fireball) ring once, not as a roar
    local now = GetTime()
    if now - lastHit < 0.035 then return end
    -- ducking: once hits crowd together (3+ within K.DUCK_WINDOW) or two other sounds just played (zaps,
    -- blasts, procs: the shared budget above), the hit plays its half-volume copy, so a burst sits back
    -- while a lone hit keeps its punch. Past the budget's ceiling (7 in the window) it is dropped.
    if Busy(now, 7) then return end
    local busy = (now - lastHit < K.DUCK_WINDOW and now - prevHit < K.DUCK_WINDOW) or Busy(now, 2)
    prevHit, lastHit = lastHit, now
    Stamp(now)
    -- the peg sounds, each its own recipe: pegs that SHOW green a wooden tap;
    -- orange (legendary) the tap with a glass clink; purple gems (gem set) the green tap with a crunch of
    -- broken glass. Mind the names: kind "blue" is
    -- the plain peg drawn in uncommon green, kind "green" the power peg drawn in rare blue (see COLORS). An enchanted or special peg (bomb, vault, Mankrik's wife...)
    -- plays its colour's hit AND the special pop on top (the proc's pop, a little higher)
    local note = ("%02d"):format(math.max(1, math.min(NOTES, chain or 1))) .. (busy and "s" or "")
    local set = peg.kind == "blue" and "tap" or peg.kind == "purple" and "gem" or "legend"
    Media.Play("pegs/sounds/" .. set .. note)
    -- an enhanced peg rings its own sound (mod_<kind>); an enchantment or a
    -- special peg adds the pop on top
    if peg.mod then Media.Play("pegs/sounds/mod_" .. peg.mod) end
    if peg.enchant or peg.wife then Media.Play("pegs/sounds/special") end
end

-- The table's wood and the cuts in it are the window's own kit (ns.Table), shared with GemWaves.
-- Peg'gul keeps one set of woods, so a menu dims every piece of it with the board; its cuts
-- have a black floor.
local Table = ns.Table
K.MENU_DIM = Table.MENU_DIM
K.RUN_PAGES = { pause = true, over = true, buffs = true }      -- the overlay's pages that stand over a run in play
Module.woods = Table.Woods()
Module.Desk = Table.Desk
Module.ShowWith = Table.ShowWith
Module.Lid = Table.Lid
Module.XPDivider = Table.XPDivider
Module.InsideFrame = Table.InsideFrame
function Module.Woods(...) Module.woods:Add(...) end
-- `keepTray`: the tray's wood stays lit (the buff pick works with its slots)
function Module.DimWoods(on, keepTray) Module.woods:Dim(on, keepTray) end
function Module.ChromeWood(with, edge, height, skip) return Table.ChromeWood(Module.woods, with, edge, height, skip) end
function Module.ChromeRails(with, top) Table.ChromeRails(Module.woods, with, top) end
K.BLACK_FLOOR = { 0, 0, 0 }
function Module.Recess(owner, region, layer, sub, pad, floorAlpha, padY)
    return Table.Recess(owner, region, layer, sub, pad, floorAlpha, padY, K.BLACK_FLOOR)
end

local Place = Media.Place

-- A place in the window (W x H) as a place on the field, a coordinate at a time (through the shot
-- camera when it is in: K.viewZ field units a window unit, K.viewAx/Ay the field at the window's
-- corner); and the cannon's place in the window, which the camera never moves.
K.viewZ, K.viewAx, K.viewAy = 1, 0, 0
function Module:FX(x) return x * K.viewZ + K.viewAx end
function Module:FY(y) return y * K.viewZ + K.viewAy end
function Module:SX(x) return (x - (Game.WIDTH - Game.BASE_W * K.zoom) / 2) / K.zoom end
function Module:SY(y) return Game.CEILING + (y - Game.CEILING) / K.zoom end

-- Show the field at `zoom`: every field layer scaled and set so the field's ceiling sits under the
-- plate and its middle is the window's middle. The cannon hangs from the plate at its own size.
-- The shot camera (UpdateCamera) closes in on top of that, on the board alone: self.camZ times
-- nearer, its focus drawn toward the board's middle, never showing past the board's edges.
function Module:ApplyZoom(zoom)
    K.zoom = zoom
    self.shownWidth = Game.WIDTH
    local ax, ay = (Game.WIDTH - Game.BASE_W * zoom) / 2, -Game.CEILING * (zoom - 1)
    local z, c = zoom, self.camZ or 1
    if c > 1.001 then
        z = zoom / c
        local e = (c - 1) / (K.CAM_ZOOM - 1)
        local fx, fy = self.camFX, self.camFY
        local l, r, t, b = Game.WALL_INSET, W - Game.WALL_INSET, ORB_MEDAL + 2, H
        -- where the focus shows now, drawn toward the board's middle as the camera comes in
        local wx, wy = (fx - ax) / zoom, (fy - ay) / zoom
        wx = wx + ((l + r) / 2 - wx) * e * K.CAM_CENTRE
        wy = wy + ((t + b) / 2 - wy) * e * K.CAM_CENTRE
        ax = math.max(ax + l * (zoom - z), math.min(ax + r * (zoom - z), fx - wx * z))
        ay = math.max(ay + t * (zoom - z), math.min(ay + b * (zoom - z), fy - wy * z))
    end
    if self.shakeX then ax, ay = ax + self.shakeX, ay + self.shakeY end      -- BoardShake
    K.viewZ, K.viewAx, K.viewAy = z, ax, ay
    for _, layer in ipairs(self.zoomLayers or {}) do
        layer:SetScale(1 / z)
        layer:ClearAllPoints()
        layer:SetSize(Game.WIDTH, Game.HEIGHT)
        layer:SetPoint("TOPLEFT", self.world, "TOPLEFT", -ax, ay)
    end
    if self.mount then
        local x, y = self:SX(Game.LAUNCH_X), self:SY(Game.LAUNCH_Y)
        Place(self.mount, x, y)
        K.PlaceCog(self.gear, x, y)
        K.PlaceCog(self.gear2, x, y + K.GEAR2_DROP)
    end
end

-- The view keeps up with the field: snapped to it, or (after Grow) easing out to it.
function Module:UpdateZoom(dt)
    local want = Game.SCALE
    if self.growT then
        self.growT = self.growT + (dt or 0)
        local p = math.min(1, self.growT / K.GROW_TIME)
        local e = p * p * (3 - 2 * p)
        self:ApplyZoom(self.growFrom + (want - self.growFrom) * e)
        if p >= 1 then self.growT = nil end
    elseif K.zoom ~= want or self.shownWidth ~= Game.WIDTH then
        self:ApplyZoom(want)
    end
end

-- Where an orb is drawn: in slow motion, between its last two physics steps (a step can take
-- several frames then), unless it jumped (a portal).
function Module:BallAt(ball)
    local px, py = ball.px, ball.py
    if not px or (self.camSlow or 1) > 0.999 then return ball.x, ball.y end
    local dx, dy = ball.x - px, ball.y - py
    if dx * dx + dy * dy > 400 then return ball.x, ball.y end
    local f = math.min(1, (self.game.stepDebt or 0) / Game.STEP)
    return px + dx * f, py + dy * f
end

-- The last legendary still to light, when just one is left and Divine Fever has not begun.
function Module:LastLegendary()
    local g = self.game
    if g.shotFever then return end
    local last
    for _, p in ipairs(g.pegs or EMPTY) do
        if p.kind == "orange" and not p.lit and not p.gone then
            if last then return end
            last = p
        end
    end
    return last
end

-- How near the ball's own flight (gravity, no bounces) brings it to the peg's centre within
-- K.CAM_AHEAD seconds: the camera only wants an orb that is actually about to strike it.
function Module:PassDistance(bx, by, vx, vy, peg)
    local gy = Game.GRAVITY
    local best = math.huge
    local step = 1 / 60
    for i = 0, math.ceil(K.CAM_AHEAD / step) do
        local dx, dy = peg.x - bx, peg.y - by
        local d = dx * dx + dy * dy
        if d < best then best = d end
        if dx * vx + dy * vy <= 0 and i > 0 then break end    -- past it
        vy = vy + gy * step
        bx, by = bx + vx * step, by + vy * step
    end
    return math.sqrt(best)
end

-- The shot camera (see K.CAM_ZOOM), every frame: what it wants (in on an orb closing on the
-- last legendary; held on the Divine Fever; else out), eased toward, and the play's speed with it.
function Module:UpdateCamera(dt)
    local g = self.game
    local cam = self.cam
    if not cam then cam = { t = 0 }; self.cam = cam; self.camSlow = 1 end
    local want, slow, fx, fy = 0, 1
    local flying = g.state == "FLYING" and #g.balls > 0
    if not flying then
        cam.held, cam.near, cam.fever = nil, nil, nil
        if cam.hum then self:StopHum(0.3) end
    elseif cam.fever then
        -- Divine Fever: a near freeze frame on the orb, the play winding back up to speed, and out
        cam.fever = cam.fever + dt
        fx, fy = self:BallAt(g.balls[1])
        if cam.fever < K.CAM_HOLD then
            want = 1
            local q = math.max(0, (cam.fever - K.CAM_FREEZE) / (K.CAM_HOLD - K.CAM_FREEZE))
            slow = K.CAM_SLOW * 0.3 + (1 - K.CAM_SLOW * 0.3) * q * q
        end
    else
        local peg = self:LastLegendary()
        local best, bd
        if peg and (cam.held or 0) < K.CAM_MAX then
            for _, ball in ipairs(g.balls) do
                local bx, by = self:BallAt(ball)
                local dx, dy = peg.x - bx, peg.y - by
                local d = math.sqrt(dx * dx + dy * dy)
                local closing = dx * (ball.vx or 0) + dy * (ball.vy or 0) > 0
                if closing and d < (cam.near and K.CAM_LET_GO or K.CAM_NEAR) and (not bd or d < bd) then
                    -- on course to strike it (a little more forgiving once the camera is in)
                    local miss = self:PassDistance(bx, by, ball.vx or 0, ball.vy or 0, peg)
                    if miss <= Game.BALL_R + Game.PEG_R + (cam.near and K.CAM_SLACK + 8 or K.CAM_SLACK) then best, bd = ball, d end
                end
            end
        end
        if best then
            if not cam.near then
                cam.near = true
                cam.hum = Sound("feverin")
            end
            cam.held = (cam.held or 0) + dt
            want, slow = 1, K.CAM_SLOW
            -- between the orb and the peg, nearer the orb
            local bx, by = self:BallAt(best)
            fx, fy = bx + (peg.x - bx) * 0.35, by + (peg.y - by) * 0.35
        elseif cam.near then
            cam.near = nil      -- a miss: the camera lets go
            self:StopHum(0.3)
        end
    end
    local was = cam.t
    if want > cam.t then cam.t = math.min(want, cam.t + dt / K.CAM_IN)
    else cam.t = math.max(want, cam.t - dt / K.CAM_OUT) end
    if fx then
        if was == 0 or not cam.fx then cam.fx, cam.fy = fx, fy
        else
            local k = math.min(1, dt * K.CAM_FOLLOW)
            cam.fx, cam.fy = cam.fx + (fx - cam.fx) * k, cam.fy + (fy - cam.fy) * k
        end
    end
    -- the play's speed eases toward what is wanted (quickly), the zoom along a smooth curve
    self.camSlow = self.camSlow + (slow - self.camSlow) * math.min(1, dt * 12)
    if math.abs(self.camSlow - 1) < 0.01 and slow == 1 then self.camSlow = 1 end
    local e = cam.t * cam.t * (3 - 2 * cam.t)
    local z = 1 + (K.CAM_ZOOM - 1) * e
    cam.shake = math.max(0, (cam.shake or 0) - dt * 14)
    local shaking = cam.shake > 0 or self.shakeX
    if z ~= (self.camZ or 1) or (z > 1 and fx) or shaking then
        if cam.shake > 0 then
            self.shakeX, self.shakeY = (math.random() - 0.5) * cam.shake, (math.random() - 0.5) * cam.shake
        else
            self.shakeX, self.shakeY = nil, nil
        end
        self.camZ, self.camFX, self.camFY = z, cam.fx, cam.fy
        self:ApplyZoom(K.zoom)
    end
end

-- The board alone shakes, by up to `amount` field units, settling over a moment.
function Module:BoardShake(amount)
    local cam = self.cam
    if cam then cam.shake = math.max(cam.shake or 0, amount) end
end

-- The cannon kicks as it fires: the ring and its cogs jump back along the barrel and spring
-- home, the cogs ratcheting round a touch. Loaded again, a soft light swells round the ring and
-- then breathes there while it waits to fire.
K.KICK_BACK, K.KICK_TURN, K.KICK_LIFE = 4, 0.35, 0.45
K.READY_PULSE, K.READY_BREATH, K.READY_ALPHA = 0.5, 2.4, { 0.1, 0.12 }
function Module:CannonKick(a)
    a = a or 0
    self.kick = { t = 0, dx = -math.sin(a), dy = -math.cos(a) }
end

function Module:CannonReady() self.readyPulse = 0 end

-- A shot leaves a faint puff of smoke off the ring: two soft wisps pushed out along the barrel,
-- swelling, lifting and thinning away. K.PUFF: how many, their life, alpha at the thickest, push.
K.PUFF = { 2, 0.55, 0.2, 12 }
function Module:MuzzlePuff(a)
    if #self.effects > MAX_EFFECTS then return end
    local dx, dy = math.sin(a), math.cos(a)
    local r = CANNON_SIZE / 2 + 4
    local x, y = Game.LAUNCH_X + dx * r, Game.LAUNCH_Y + dy * r
    local n, life, alpha, push = K.PUFF[1], K.PUFF[2], K.PUFF[3], K.PUFF[4]
    for k = 1, n do
        local t = self.fxPool.Acquire()
        t:SetTexture(Media.Tex("smoke"))
        t:SetBlendMode("BLEND")
        t:SetDrawLayer("ARTWORK")
        t:SetVertexColor(0.78, 0.76, 0.74)
        t:SetAlpha(0)
        t:Show()
        local side, turn = (k - 1.5) * 0.5, (math.random() - 0.5) * 0.8
        local reach, size = push * (0.7 + 0.3 * k), 10 + 3 * k
        self:AddEffect(function(e)
            local p = e.t / life
            if p >= 1 then
                t:SetRotation(0); t:SetDrawLayer("OVERLAY")
                self.fxPool.Release(t)
                return false
            end
            local out = 1 - (1 - p) ^ 3
            Place(t, x + (dx + dy * side) * reach * out, y + (dy - dx * side) * reach * out - 6 * p)
            local s = size * (0.5 + 0.5 * out)
            t:SetSize(s, s)
            t:SetRotation(turn * p)
            t:SetAlpha(alpha * math.min(1, p / 0.1) * (1 - p))
            return true
        end)
    end
end

-- An orb leaves the counter as it is fired: the number dips a touch and settles back.
function Module:OrbLeaves()
    local text = self.orbsText
    if not text.SetTextScale then return end
    self:AddEffect(function(e)
        local p = e.t / 0.2
        if p >= 1 then text:SetTextScale(1); return false end
        text:SetTextScale(1 - 0.14 * math.sin(p * math.pi))
        return true
    end)
end

function Module:UpdateCannon(dt)
    local k = self.kick
    if k then
        k.t = k.t + dt
        local t, e = k.t, 0
        if t < 0.03 then e = t / 0.03
        elseif t < K.KICK_LIFE then e = math.exp(-(t - 0.03) * 11) * math.cos((t - 0.03) * 17) end
        if t >= K.KICK_LIFE then self.kick, e = nil, 0 end
        local x, y = self:SX(Game.LAUNCH_X) + k.dx * K.KICK_BACK * e, self:SY(Game.LAUNCH_Y) + k.dy * K.KICK_BACK * e
        Place(self.mount, x, y)
        K.PlaceCog(self.gear, x, y)
        K.PlaceCog(self.gear2, x, y + K.GEAR2_DROP)
        self.kickTurn = K.KICK_TURN * e
    end
    local g, game = self.readyGlow, self.game
    local on = game.state == "AIM" and game.orbs > 0
    if on ~= self.readyOn then self.readyOn = on; g:SetShown(on) end
    if not on then return end
    local swell, p = 0, self.readyPulse
    if p then
        p = p + dt
        self.readyPulse = p < K.READY_PULSE and p or nil
        swell = math.sin(math.min(1, p / K.READY_PULSE) * math.pi)
    end
    local breath = 0.5 + 0.5 * math.sin(GetTime() * K.READY_BREATH)
    g:SetAlpha(K.READY_ALPHA[1] + K.READY_ALPHA[2] * breath + 0.45 * swell)
    local size = CANNON_SIZE * (1.45 + 0.08 * breath + 0.25 * swell)
    g:SetSize(size, size)
    Place(g, self:SX(Game.LAUNCH_X), self:SY(Game.LAUNCH_Y))
end

-- The camera's rising hum, stopped (faded over `fade` seconds) when it lets go or the fever pops.
function Module:StopHum(fade)
    local cam = self.cam
    if cam and cam.hum and StopSound then StopSound(cam.hum, (fade or 0.2) * 1000) end
    if cam then cam.hum = nil end
end

-- The field has grown: the view pulls back from where it was to show all of it.
function Module:Grow()
    self.growFrom, self.growT = K.zoom, 0
    self:ApplyZoom(K.zoom)
    Sound("style")
    local x, y = self:FX(W / 2), self:FY(H / 2 + 70)
    self:Later(0.5, function() self:FloatText(x, y, L.AP_FIELD_GROWS, 16, GOLD, 30, 1.8) end)
end

function Module:BestScore()
    return Scores.Best(self.id, ns.Window.activeGame == self and self.game and self.game.classic and "classic" or "default")
end

-- Each master's best run, kept apart from the top-ten list so a master's
-- record can't be pushed off it by another's. Seeded from that list once.
function Module:MasterBests()
    local settings = Arcade.Settings(self)
    local bests = settings.masterBests
    if not bests then
        bests = {}
        for _, e in ipairs(Scores.List(self.id, "default")) do
            local m = e.master or "pyromancer"
            if not bests[m] or e.score > bests[m].score then bests[m] = e end
        end
        settings.masterBests = bests
    end
    return bests
end

function Module:RecordMasterBest(entry)
    local bests = self:MasterBests()
    local b = bests[entry.master]
    if not b or entry.score > b.score then
        bests[entry.master] = { score = entry.score, level = entry.level, master = entry.master, won = entry.won, time = time() }
        if ns.Guild then ns.Guild.Submit(self.id, "m:" .. entry.master, entry.score, bests[entry.master]) end
    end
end

-- The run log: what each real run was offered, took, sold and scored, for balancing from play.
-- settings.runLog = { cur = the run in play, runs = finished, newest last }.
-- Kept as short strings: p "level:offer>took" (a reroll adds "|offer"; took "skip", "-dropped" when
-- it replaced one), s "level:key", b "level:points:shots:orbs left". Duels and single boards are left out.
function Module:LogRun(name, data)
    local g = self.game
    if not g or g.duel or g.single then return end
    local log = self:Loadout().runLog
    if not log then log = { runs = {} }; self:Loadout().runLog = log end
    local cur = log.cur
    if name == "board" and data.level == 1 and not self.keepSave then
        if cur and #cur.b > 0 then cur.quit = true; log.runs[#log.runs + 1] = cur end     -- abandoned for a new run
        log.cur = { t = time(), m = g.master, mode = g.classic and "classic" or "default", b = {}, p = {}, s = {} }
    elseif not cur then
        return
    elseif name == "buffs" then
        local offer = table.concat(data.choices or {}, ",")
        cur.o = data.reroll and cur.o and (cur.o .. "|" .. offer) or offer
    elseif name == "buff" then
        cur.p[#cur.p + 1] = g.level .. ":" .. (cur.o or "") .. ">" .. data.key .. (data.dropped and ("-" .. data.dropped) or "")
        cur.o = nil
    elseif name == "sold" then
        cur.s[#cur.s + 1] = g.level .. ":" .. data.key
    elseif name == "levelClear" then
        cur.b[#cur.b + 1] = string.format("%d:%.0f:%d:%d", data.level, g.score - (g.boardStart or 0), g.boardShots or 0, data.orbs or 0)
    elseif name == "won" or name == "over" then
        cur.score, cur.lv, cur.won, cur.o = data.score, data.level, name == "won" or nil, nil
        cur.held = table.concat(g:Order(), ",")
        log.runs[#log.runs + 1] = cur
        log.cur = nil
        while #log.runs > 300 do table.remove(log.runs, 1) end
    end
end

-- The run's Cogs as it goes (settings.cogRun, kept beside the save): the boards cleared and how
-- many bonus-orb marks each reached. Paid out when the run ends (Module:CogPayout). Duels and
-- single boards earn none.
function Module:CogEvent(name, data)
    local g = self.game
    if not ns.Cosmetics.On() or not g or g.duel or g.single then return end
    local s = self:Loadout()
    if name == "board" and data.level == 1 and not self.keepSave then
        s.cogRun = { b = {} }
    elseif name == "levelClear" and s.cogRun then
        local b = s.cogRun.b
        b[#b + 1] = { key = g.boardKey, marks = not g.classic and (g.freeGiven or 0) or 0 }
    end
end

-- The lifetime counts a game's events add to (Core/Cosmetics.lua); a duel's own board counts too.
function Module.CountStat(name, data)
    local C = ns.Cosmetics
    if name == "levelClear" then
        C.Count("boards")
        C.Count("score", data.bonus)
    elseif name == "tally" then C.Count("score", data.points)
    elseif name == "shatter" then C.Count("shattered")
    elseif name == "bucket" then C.Count("caught") end
    AP.Quests.Event(name, data)
end

-- Pays the run's Cogs into the wallet. Returns { lines = { { text, cogs, first } }, total,
-- wallet } for the over page, or nil when the run earns none.
function Module:CogPayout(won)
    local g, s = self.game, self:Loadout()
    local run = s.cogRun
    s.cogRun = nil
    if not (ns.Cosmetics.On() and run and g) or g.duel or g.single then return end
    local lines, total = {}, 0
    local function Line(text, cogs, first)
        lines[#lines + 1] = { text = text, cogs = cogs, first = first }
        total = total + cogs
    end
    local share = g.classic and K.COG_CLASSIC_SHARE or 1
    local boards = #run.b
    if boards > 0 then Line(L.AP_COG_BOARDS:format(boards), math.floor(boards * K.COG_BOARD * share)) end
    local count = {}
    for _, b in ipairs(run.b) do
        if K.COG_MARKS[b.marks] then count[b.marks] = (count[b.marks] or 0) + 1 end
    end
    for m = 2, 4 do
        if count[m] then Line(L.AP_COG_MARKS:format(m, count[m]), math.floor(count[m] * K.COG_MARKS[m] * share)) end
    end
    if won then
        Line(L.AP_COG_WIN, math.floor(K.COG_WIN * share))
    elseif total > 0 then
        Line(L.AP_COG_LOST, math.floor(total * K.COG_LOST_SHARE) - total)
    end
    -- the one-offs, paid in full either way
    if won and not g.classic and ns.Cosmetics.First("pegcraft:win:" .. tostring(g.master)) then
        local m = MASTERS[g.master]
        Line(L.AP_COG_FIRST_WIN:format(m and L[m.name] or ""), K.COG_FIRST_MASTER, true)
    end
    local full, fullName = 0, nil
    for _, b in ipairs(run.b) do
        if b.marks >= 4 and b.key and ns.Cosmetics.First("pegcraft:full:" .. b.key) then
            full, fullName = full + 1, L["AP_BOARD_" .. b.key:upper()]
        end
    end
    if full == 1 then Line(L.AP_COG_FIRST_FULL:format(fullName), K.COG_FIRST_FULL, true)
    elseif full > 1 then Line(L.AP_COG_FIRST_FULLS:format(full), full * K.COG_FIRST_FULL, true) end
    if #lines == 0 then return end
    ns.Cosmetics.Add(total)
    return { lines = lines, total = total, wallet = ns.Cosmetics.Cogs() }
end

-- The sidebar's personal list: one line per master, in the masters' order, with its best
-- run beside it (nothing beside a master with no run yet). Not a ranking.
Module.personalPlain = true
function Module:PersonalList()
    local bests, list = self:MasterBests(), {}
    for _, key in ipairs(Game.MASTERS) do
        list[#list + 1] = bests[key] or { master = key, score = 0, empty = true }
    end
    -- under the masters, Classic mode's best (its runs are ranked apart)
    local classic = Scores.Best(self.id, "classic")
    list[#list + 1] = { classic = true, score = classic, empty = classic <= 0 }
    return list
end

-- The guild's records in the sidebar: the top three of each mode under its own subheader.
Module.guildGroups = {
    { bucket = "default", titleKey = "GUILD_TOP3" },
    { bucket = "classic", titleKey = "AP_CLASSIC" },
}

-- A sidebar line: the master's icon and name (the full list shows the boards).
function Module:PersonalLabel(entry)
    if entry.classic then
        return "|TInterface\\Icons\\INV_Misc_Note_01:12:12:0:0:64:64:5:59:5:59|t " .. L.AP_CLASSIC
    end
    local m = MASTERS[entry.master] or MASTERS.pyromancer
    local l, r, t, b = ClassCell(m.class)
    return ("|T%s:12:12:0:0:256:256:%d:%d:%d:%d|t "):format(CLASS_SHEET, l * 256 + 3, r * 256 - 3, t * 256 + 3, b * 256 - 3) .. L[m.name]
end

-- Best points: "Best 19,410". (Runs end at the last board, so the board says nothing.)
-- The card's record: "Best" big, then the score.
function Module:BestParts()
    local best = self:BestScore()
    if best <= 0 then return nil end
    return ns.BestLabel(), ns.FullNumber(best)
end

function Module:BestText()
    local best = self:BestScore()
    if best <= 0 then return "" end
    return L.BEST:format(ns.FormatNumber(best))
end

-- The chosen master, kept with the game's settings.
function Module:Loadout()
    local settings = Arcade.Settings(self)
    if not MASTERS[settings.master] then settings.master = "pyromancer" end
    return settings
end

-- The seed a run's first board is dealt from, one for the full game and one for Classic. It
-- stays put however often a run is abandoned, so the same first board comes back; `fresh`
-- (that board was cleared) rolls a new one.
function Module:FirstSeed(classic, fresh)
    local seeds = self:Loadout()
    seeds.firstSeeds = seeds.firstSeeds or {}
    seeds = seeds.firstSeeds
    local mode = classic and "classic" or "run"
    if fresh or not seeds[mode] then seeds[mode] = math.random(1, 2147483646) end
    return seeds[mode]
end

-- Clearing (Main.lua): history is the play counters and each master's best (the ranked lists go with the
-- arcade's scores). The guild's remembered Peg'gul bests go too. Peg'gul keeps no progress between runs
-- but Classic's favourite board, which stays; the boards' bests go.
function Module:ClearHistory()
    local s = Arcade.Settings(self)
    s.games, s.boards, s.masterBests, s.classicBests = 0, 0, nil, nil     -- (the run log stays: it is balancing data)
    s.duelBest, s.groupRolls, s.groupStats = nil, nil, nil
    if ns.db and ns.db.guild then ns.db.guild[self.id] = nil end
end

-- Build ------------------------------------------------------------------------

function Module:Build(container)
    self.container = container
    self.effects = {}
    self.aim = 0

    local world = CreateFrame("Frame", nil, container)
    world:SetSize(W, H)
    world:SetPoint("TOPLEFT")
    self.world = world

    -- the backdrop: the game's dark marble, as behind the guild chat; else near-black
    local backdrop = world:CreateTexture(nil, "BACKGROUND", nil, 0)
    backdrop:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -(ORB_MEDAL + 2))     -- under the top plate (its wood is the window's)
    backdrop:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT")
    local marble = GameFile({ "Interface\\FrameGeneral\\UI-Background-Marble",
        "Interface\\DialogFrame\\UI-DialogBox-Background-Dark" }, nil)
    if marble then
        backdrop:SetTexture(marble, "REPEAT", "REPEAT")
        backdrop:SetHorizTile(true); backdrop:SetVertTile(true)
    else
        backdrop:SetColorTexture(0.04, 0.04, 0.045, 1)
    end

    -- The board as a table under a lamp (as Hearthstone's): the marble is the floor, lit warm from
    -- above the middle so it is not near-black and the pegs' shadows read on it, falling off
    -- to the edges. All drawn: no texture files.
    local lamp = world:CreateTexture(nil, "BACKGROUND", nil, 1)
    lamp:SetTexture(Media.Tex("glow"))
    lamp:SetBlendMode("ADD")
    lamp:SetVertexColor(0.42, 0.33, 0.22)
    -- (its top edge pinned to the top plate's foot: any of its glow on the plate's wood would pale
    -- it over the field only, a seam at each side)
    lamp:SetAlpha(0.48)
    lamp:SetPoint("TOPLEFT", container, "TOPLEFT", W / 2 - W * 0.725, -(ORB_MEDAL + 2))
    lamp:SetPoint("BOTTOMRIGHT", container, "TOPLEFT", W / 2 + W * 0.725, -(ORB_MEDAL + 2) - H * 1.05)
    local lift = world:CreateTexture(nil, "BACKGROUND", nil, 1)
    lift:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -(ORB_MEDAL + 2))
    lift:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT")
    lift:SetColorTexture(0.05, 0.045, 0.04, 1)
    lift:SetBlendMode("ADD")

    -- The top layer: the bar and the orb counter sit on a dark plate that overhangs the board,
    -- trimmed in bronze along its lower edge and casting a shadow onto the floor; the cannon hangs from it.
    local plateH = ORB_MEDAL + 2
    local top = world:CreateTexture(nil, "BACKGROUND", nil, 4)
    top:SetColorTexture(0, 0, 0, 0)     -- kept for anchoring: the wood itself lies on the window, under its border, out to its top and sides
    -- (the band's pale top edge left off: under the title band it read as a lighter stripe)
    local plateWood = Module.ChromeWood(container, "TOP", plateH + K.WOOD_TOP, K.WOOD_SKIP)
    self.plateWood = plateWood
    -- the metal border's title strip is part see-through and pales the wood under it: that part of
    -- the wood is darkened to match the plate below
    if K.TITLE_SHADE > 0 then
        local bandShade = ns.Window.chrome:CreateTexture(nil, "BACKGROUND", nil, 5)
        bandShade:SetColorTexture(0, 0, 0, K.TITLE_SHADE)
        bandShade:SetPoint("TOPLEFT", plateWood, "TOPLEFT")
        bandShade:SetPoint("BOTTOMRIGHT", plateWood, "TOPRIGHT", 0, -K.WOOD_TOP)
        container:HookScript("OnShow", function() bandShade:Show() end)
        container:HookScript("OnHide", function() bandShade:Hide() end)
        bandShade:SetShown(container:IsVisible())
    end
    top:SetPoint("TOPLEFT", container, "TOPLEFT")
    top:SetPoint("TOPRIGHT", container, "TOPRIGHT")
    top:SetHeight(plateH)
    local trim = world:CreateTexture(nil, "BACKGROUND", nil, 6)
    Media.Gradient(trim, "HORIZONTAL", { 0.62, 0.47, 0.25, 0.35 }, { 0.86, 0.66, 0.3, 0.95 })
    trim:SetPoint("TOPLEFT", top, "BOTTOMLEFT", 0, 1)
    trim:SetPoint("TOPRIGHT", top, "BOTTOM", 0, 1)
    trim:SetHeight(2)
    local trim2 = world:CreateTexture(nil, "BACKGROUND", nil, 6)
    Media.Gradient(trim2, "HORIZONTAL", { 0.86, 0.66, 0.3, 0.95 }, { 0.62, 0.47, 0.25, 0.35 })
    trim2:SetPoint("TOPLEFT", top, "BOTTOM", 0, 1)
    trim2:SetPoint("TOPRIGHT", top, "BOTTOMRIGHT", 0, 1)
    trim2:SetHeight(2)
    local dark, clear = { 0, 0, 0, K.PIT_ALPHA }, { 0, 0, 0, 0 }
    local topShade = world:CreateTexture(nil, "BACKGROUND", nil, 4)
    Media.Gradient(topShade, "VERTICAL", clear, dark)
    topShade:SetPoint("TOPLEFT", top, "BOTTOMLEFT")
    topShade:SetPoint("TOPRIGHT", top, "BOTTOMRIGHT")
    topShade:SetHeight(K.PIT_SHADE)
    -- the buff tray below the board casts its shadow up onto the floor the same way
    local lowShade = world:CreateTexture(nil, "BACKGROUND", nil, 4)
    Media.Gradient(lowShade, "VERTICAL", dark, clear)
    lowShade:SetPoint("BOTTOMLEFT", container, "TOPLEFT", 0, -H)
    lowShade:SetPoint("BOTTOMRIGHT", container, "TOPLEFT", W, -H)
    lowShade:SetHeight(K.PIT_SHADE)
    -- and the side rails theirs in from either side: the board sits sunk in the table on all four
    Module.ChromeRails(container, plateH)
    for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local shade = world:CreateTexture(nil, "BACKGROUND", nil, 4)
        Media.Gradient(shade, "HORIZONTAL", side == "LEFT" and dark or clear, side == "LEFT" and clear or dark)
        shade:SetPoint("TOP" .. side, top, "BOTTOM" .. side)
        shade:SetPoint("BOTTOM" .. side, container, "BOTTOM" .. side)
        shade:SetWidth(K.PIT_SHADE)
    end

    -- the board in the group finder's inner frame, from under the plate to the tray (over the pegs,
    -- under the cannon, the bucket, the effects and the hud)
    local trimLayer = CreateFrame("Frame", nil, world)
    trimLayer:SetAllPoints(container)
    trimLayer:SetFrameLevel(world:GetFrameLevel() + 2)
    Module.InsideFrame(trimLayer, 0, -(plateH + 1), 0, -K.FRAME_FOOT)
    -- the same trim again along the foot, above the bucket and its dress (a bucket sliding to a
    -- side or sitting on the floor passes under the frame, not over it); only the bucket's strip
    -- is redrawn so the plate and the hud above keep their place over the first one
    local footClip = CreateFrame("Frame", nil, world)
    footClip:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, -K.FRAME_FOOT)
    footClip:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 0, -K.FRAME_FOOT)
    footClip:SetHeight(56 + K.FRAME_FOOT)
    footClip:SetClipsChildren(true)
    footClip:SetFrameLevel(world:GetFrameLevel() + 42)
    local footTrim = CreateFrame("Frame", nil, footClip)
    footTrim:SetAllPoints(container)
    footTrim:SetFrameLevel(footClip:GetFrameLevel())
    Module.InsideFrame(footTrim, 0, -(plateH + 1), 0, -K.FRAME_FOOT)
    -- a thick shadow along the play space's foot, over the bucket and under the trim: the board
    -- sinks away under the frame's near edge
    local footShade = footTrim:CreateTexture(nil, "ARTWORK")
    Media.Gradient(footShade, "VERTICAL", { 0, 0, 0, 0.85 }, { 0, 0, 0, 0 })
    footShade:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", Game.WALL_INSET, 0)
    footShade:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -Game.WALL_INSET, 0)
    footShade:SetHeight(K.FOOT_SHADE)
    -- the orb counter sits down in a round socket in the wood, lit along its lower edge
    local socketLip = world:CreateTexture(nil, "BACKGROUND", nil, 6)
    socketLip:SetTexture(PORTRAIT_MASK)
    socketLip:SetVertexColor(1, 0.84, 0.58, 0.32)
    socketLip:SetSize(ORB_MEDAL + 2, ORB_MEDAL + 2)
    socketLip:SetPoint("CENTER", container, "TOPLEFT", COUNTER_X, -(COUNTER_Y + 0.5))
    local socket = world:CreateTexture(nil, "BACKGROUND", nil, 7)
    socket:SetTexture(PORTRAIT_MASK)
    socket:SetVertexColor(0, 0, 0, 0.92)
    socket:SetSize(ORB_MEDAL + 2, ORB_MEDAL + 2)
    socket:SetPoint("CENTER", container, "TOPLEFT", COUNTER_X, -(COUNTER_Y - 0.5))

    -- the free-orb bar: fills with this board's points toward its free orbs,
    -- each mark an orb socket; it slides rather than jumps, with a glowing edge,
    -- and runs into the orb counter, where the orbs it earns fly home
    local barW = COUNTER_X - ORB_MEDAL / 2 - BAR_X
    local trackW = COUNTER_X - BAR_X        -- the track runs on under the medallion
    -- a straight slot cut into the wood, the fill running along its floor
    local barBg = world:CreateTexture(nil, "BORDER", nil, -1)
    barBg:SetPoint("TOPLEFT", container, "TOPLEFT", BAR_X, -BAR_Y)
    barBg:SetSize(trackW, BAR_H)
    barBg:SetColorTexture(0.05, 0.03, 0.07, 1)      -- the empty groove
    Module.Recess(world, barBg, "BACKGROUND", 6, 2, 0.85)
    local barFill = world:CreateTexture(nil, "BORDER", nil, 3)
    if HasAtlas(XP_FILL) then
        barFill:SetAtlas(XP_FILL)
    else
        barFill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
        barFill:SetVertexColor(XP_PURPLE[1], XP_PURPLE[2], XP_PURPLE[3])
        self.barTinted = true
    end
    barFill:SetPoint("TOPLEFT", barBg, "TOPLEFT")
    barFill:SetHeight(BAR_H)
    barFill:Hide()
    local sheen = world:CreateTexture(nil, "BORDER", nil, 4)
    sheen:SetColorTexture(1, 1, 1, 0.12)
    sheen:SetPoint("TOPLEFT", barFill, "TOPLEFT", 0, -1)
    sheen:SetPoint("TOPRIGHT", barFill, "TOPRIGHT", 0, -1)
    sheen:SetHeight(1)
    self.barSheen = sheen
    -- the groove's upper wall casts a shadow over the top of whatever fills it
    local lidShade = world:CreateTexture(nil, "BORDER", nil, 5)
    lidShade:SetColorTexture(0, 0, 0, 0.45)
    lidShade:SetPoint("TOPLEFT", barBg, "TOPLEFT")
    lidShade:SetPoint("TOPRIGHT", barBg, "TOPRIGHT")
    lidShade:SetHeight(2)
    local edge = world:CreateTexture(nil, "BORDER", nil, 5)
    edge:SetTexture(Media.Tex("glow"))
    edge:SetBlendMode("ADD")
    edge:SetVertexColor(0.85, 0.5, 0.95)
    edge:SetSize(18, 18)
    edge:Hide()
    -- each free orb waits in a little socket on the bar, dark until earned
    self.barMarks = {}
    for i = 1, #Game.FREE_AT do
        local glow = world:CreateTexture(nil, "BORDER", nil, 5)
        glow:SetTexture(Media.Tex("glow"))
        glow:SetBlendMode("ADD")
        glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
        glow:SetSize(18, 18)
        local gem = world:CreateTexture(nil, "BORDER", nil, 6)
        gem:SetSize(1, 1)
        gem:SetAlpha(0)        -- (no gem: the mark is the divider alone)
        local ring = world:CreateTexture(nil, "BORDER", nil, 7)
        Module.XPDivider(ring, BAR_H)
        local label = world:CreateFontString(nil, "OVERLAY")
        label:SetFont(Friz(), 9, "OUTLINE")
        self.barMarks[i] = { glow = glow, gem = gem, ring = ring, label = label }
    end
    self.barBg, self.barFill, self.barEdge, self.barW = barBg, barFill, edge, barW
    self.barShown, self.barTarget = 0, 0
    -- hover the bar (or the counter) for how points work
    local barTip = CreateFrame("Frame", nil, container)
    barTip:SetPoint("TOPLEFT", container, "TOPLEFT", BAR_X - 2, -2)
    barTip:SetSize(W - BAR_X - 6, ORB_MEDAL)
    barTip:SetFrameLevel(container:GetFrameLevel() + 10)
    barTip:EnableMouse(true)
    ns.Window.PropagateClicks(barTip)
    barTip:SetScript("OnEnter", function(f) self.barHover = true; self:ShowMarkLabels(); self:BarTooltip(f) end)
    barTip:SetScript("OnLeave", function() self.barHover = false; self:ShowMarkLabels(); GameTooltip:Hide(); GameTooltip:SetScale(1) end)
    -- the bag: left of the bar, its count the enhanced pegs the run owns
    local bag = CreateFrame("Button", nil, container)
    bag:SetSize(17, 17)
    bag:SetPoint("TOPLEFT", container, "TOPLEFT", BAR_X - 26, -(BAR_Y + BAR_H / 2 - 8.5))
    bag:SetFrameLevel(container:GetFrameLevel() + 12)
    bag.icon = bag:CreateTexture(nil, "ARTWORK")
    bag.icon:SetAllPoints()
    bag.icon:SetTexture(ICON .. "INV_Misc_Bag_08")
    bag.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)    -- the icon's own bevel off; the cut is its frame
    -- it sits down in its own recess in the wood, like the buff slots, the cut's upper wall shading its top
    Module.Recess(world, bag, "BACKGROUND", 6, 2, 0.85)
    Module.Lid(bag, bag.icon, 0, 5)
    bag.count = bag:CreateFontString(nil, "OVERLAY")
    K.CornerCount(bag.count, 10)
    bag.count:SetPoint("BOTTOMRIGHT", 1, -1)
    bag:SetScript("OnEnter", function(f) self:BagTip(f) end)
    bag:SetScript("OnLeave", function() GameTooltip:Hide() end)
    bag:SetScript("OnClick", function(f) self:ToggleBagMenu(f) end)
    self.pegBag = bag
    -- the wanted mark: left of the bag in its own recess; hover for the shape this board orders
    local want = CreateFrame("Button", nil, container)
    want:SetSize(17, 17)
    want:SetPoint("RIGHT", bag, "LEFT", -9, 0)
    want:SetFrameLevel(container:GetFrameLevel() + 12)
    want.icon = want:CreateTexture(nil, "ARTWORK")
    want.icon:SetAllPoints()
    want.icon:SetTexture(ICON .. "Ability_Hunter_SniperShot")
    want.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    Module.Recess(want, want, "BACKGROUND", 6, 2, 0.85)    -- on the mark itself, so it goes with it
    Module.Lid(want, want.icon, 0, 5)
    want:SetScript("OnEnter", function(f) self:WantedTip(f) end)
    want:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.wantMark = want

    -- the pegs are cut off at the board's trim, so one moving off the side slides under the frame
    -- and is gone rather than showing out past it (the layer itself still spans the board, so
    -- places on it are the board's own)
    local pegClip = CreateFrame("Frame", nil, world)
    pegClip:SetPoint("TOPLEFT", world, "TOPLEFT", Game.WALL_INSET, -(ORB_MEDAL + 2))
    pegClip:SetPoint("BOTTOMRIGHT", world, "BOTTOMRIGHT", -Game.WALL_INSET, 0)
    pegClip:SetClipsChildren(true)
    pegClip:SetFrameLevel(world:GetFrameLevel() + 1)
    local pegLayer = CreateFrame("Frame", nil, pegClip)
    pegLayer:SetAllPoints(world)
    pegLayer:SetFrameLevel(world:GetFrameLevel() + 1)
    self.pegLayer = pegLayer
    self.pegPool = Media.Pool(function()
        local glow = pegLayer:CreateTexture(nil, "ARTWORK", nil, 0)
        glow:SetTexture(Media.Tex("glow"))
        glow:SetBlendMode("ADD")
        glow:SetSize(36, 36)
        -- its drop shadow: the setting's own shape in black, down and to the right, so it sits in the board
        local shade = pegLayer:CreateTexture(nil, "ARTWORK", nil, -1)
        shade:SetVertexColor(0, 0, 0)
        shade:SetAlpha(0.38)
        -- and under a round peg a soft shadow, wider and dropped further: the peg's shade on the table
        local blob = pegLayer:CreateTexture(nil, "ARTWORK", nil, -2)
        blob:SetTexture(Media.Tex("glow"))
        blob:SetVertexColor(0, 0, 0)
        blob:SetAlpha(0.75)
        -- the gem (tinted by kind) and its bronze setting over it
        local tex = pegLayer:CreateTexture(nil, "ARTWORK", nil, 1)
        local gem = Round(pegLayer:CreateTexture(nil, "ARTWORK", nil, 1))
        gem:SetSize(GEM_SIZE, GEM_SIZE)
        -- the gem's own colours go; its facets take the quality colour exactly
        gem:SetDesaturated(true)
        local socket = pegLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        -- a brick's glint on its table: kept to the top as the brick turns, not turned with it
        local shine = pegLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        shine:SetAlpha(0.85)
        -- a lit peg's setting blazes: the socket again, added on in gold
        local rim = pegLayer:CreateTexture(nil, "ARTWORK", nil, 3)
        rim:SetBlendMode("ADD")
        -- textures are born visible: everything starts hidden
        -- an enchantment shows as a glowing ring round the peg
        local edge = pegLayer:CreateTexture(nil, "ARTWORK", nil, 5)
        edge:SetTexture(Media.Tex("ring"))
        edge:SetBlendMode("ADD")
        edge:SetSize(GEM_SIZE + 12, GEM_SIZE + 12)
        -- a second enchantment's inner ring (K.ENCHANT_PAIR)
        local edge2 = pegLayer:CreateTexture(nil, "ARTWORK", nil, 5)
        edge2:SetTexture(Media.Tex("ring"))
        edge2:SetBlendMode("ADD")
        edge2:Hide()
        -- a legendary peg twinkles at its centre, so it stands out
        local twinkle = pegLayer:CreateTexture(nil, "ARTWORK", nil, 5)
        twinkle:SetTexture(STAR)
        twinkle:SetBlendMode("ADD")
        twinkle:SetVertexColor(1, 0.85, 0.5)
        -- Hunter's Mark: a big red ring that closes in on the marked legendary, and a steady one
        local mark = pegLayer:CreateTexture(nil, "ARTWORK", nil, 6)
        mark:SetTexture(Media.Tex("ring"))
        mark:SetBlendMode("ADD")
        mark:SetVertexColor(1, 0.12, 0.08)
        local mark2 = pegLayer:CreateTexture(nil, "ARTWORK", nil, 6)
        mark2:SetTexture(Media.Tex("ring"))
        mark2:SetBlendMode("ADD")
        mark2:SetVertexColor(1, 0.12, 0.08)
        -- an enchantment's aura behind the gem, and its motes (stars, embers, wind) over it
        local aura = pegLayer:CreateTexture(nil, "ARTWORK", nil, 0)
        aura:SetTexture(Media.Tex("glow"))
        aura:SetBlendMode("ADD")
        local motes = {}
        for i = 1, ENCHANT_MOTES do
            local m = pegLayer:CreateTexture(nil, "ARTWORK", nil, 6)
            m:SetBlendMode("ADD")
            m:Hide()
            motes[i] = m
        end
        -- an enhanced peg's light on its setting: glints running round steel, sparkles off gold...
        -- under the enchantment's ring and motes, so an enchantment always shows on top
        local glints = {}
        for i = 1, K.GLINTS do
            local g = pegLayer:CreateTexture(nil, "ARTWORK", nil, 4)
            g:SetBlendMode("ADD")
            g:Hide()
            glints[i] = g
        end
        local cbKind, cbEnch = K.MakeMark(pegLayer, 13, "THICKOUTLINE"), K.MakeMark(pegLayer, 10, "OUTLINE")
        tex:Hide(); gem:Hide(); glow:Hide(); socket:Hide(); shine:Hide(); rim:Hide(); edge:Hide(); twinkle:Hide(); mark:Hide(); mark2:Hide(); aura:Hide(); shade:Hide(); blob:Hide()
        return { tex = tex, gem = gem, glow = glow, socket = socket, shine = shine, rim = rim, edge = edge, edge2 = edge2, twinkle = twinkle, mark = mark, mark2 = mark2,
            aura = aura, motes = motes, shade = shade, blob = blob, glints = glints, cbKind = cbKind, cbEnch = cbEnch }
    end, function(v)
        v.tex:Hide(); v.gem:Hide(); v.glow:Hide(); v.socket:Hide(); v.shine:Hide(); v.rim:Hide(); v.edge:Hide(); v.edge2:Hide(); v.twinkle:Hide(); v.mark:Hide(); v.mark2:Hide()
        for _, g in ipairs(v.glints) do g:Hide() end
        v.setMod, v.glintMod = nil, nil
        v.shade:Hide(); v.blob:Hide(); v.punch, v.away = nil, nil
        v.aura:Hide()
        for _, m in ipairs(v.motes) do m:Hide() end
        v.twinkleOn, v.markOn, v.edgeOn, v.edgeKind, v.ex, v.ey = nil, nil, nil, nil, nil, nil
        K.PaintMarks(v, nil, nil, nil, true)
    end)

    -- the cannon's gears: two bronze cogs under the cannon, over the board and its
    -- inner frame's trim, and under all else, cut off at the plate's foot so their top halves turn in and out from under it
    do
        local gclip = CreateFrame("Frame", nil, world)
        gclip:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -plateH)
        gclip:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT")
        gclip:SetClipsChildren(true)
        gclip:SetFrameLevel(world:GetFrameLevel() + 3)
        self.gearClip = gclip
        local gframe = CreateFrame("Frame", nil, gclip)
        gframe:SetAllPoints(world)
        gframe:SetFrameLevel(world:GetFrameLevel() + 3)
        self.gear = K.Cog(gframe, "gear", K.GEAR_SIZE, 1)
        -- a bigger, darker cog stacked behind it on the same centre (a solid disc, eight big teeth), turning the other way and faster,
        -- its teeth showing between and past the front one's
        self.gear2 = K.Cog(gframe, "gear_back", K.GEAR_SIZE * K.GEAR2_SCALE, -3)
    end

    local guideLayer = CreateFrame("Frame", nil, world)
    guideLayer:SetAllPoints()
    guideLayer:SetFrameLevel(world:GetFrameLevel() + 2)
    self.guideLayer = guideLayer
    self.guide = {}
    for i = 1, K.GUIDE_DOTS do
        local d = guideLayer:CreateTexture(nil, "OVERLAY")
        d:SetTexture(Media.Tex("dot"))
        d:SetBlendMode("ADD")
        d:SetVertexColor(0.75, 0.85, 1)
        d:SetSize(5, 5)
        d:Hide()
        self.guide[i] = d
    end
    -- a soft dark vignette round the field's edges, under the pegs, so the eye stays on the play
    for k, edge in ipairs({ { "TOP", "VERTICAL", 0, 1 }, { "BOTTOM", "VERTICAL", 1, 0 }, { "LEFT", "HORIZONTAL", 1, 0 }, { "RIGHT", "HORIZONTAL", 0, 1 } }) do
        local v = pegClip:CreateTexture(nil, "BACKGROUND")
        Media.Gradient(v, edge[2], { 0, 0, 0, 0.42 * edge[3] }, { 0, 0, 0, 0.42 * edge[4] })
        -- (it starts under the top plate: over the plate's wood it shaded the wood above the field
        -- only, a seam at each side)
        v:SetPoint(edge[1], pegClip, edge[1], -Game.WALL_INSET * (edge[1] == "LEFT" and 1 or edge[1] == "RIGHT" and -1 or 0), 0)
        if k <= 2 then
            v:SetPoint("LEFT", world, "LEFT"); v:SetPoint("RIGHT", world, "RIGHT"); v:SetHeight(46)
        else
            v:SetPoint("TOP", pegClip, "TOP"); v:SetPoint("BOTTOM", pegClip, "BOTTOM"); v:SetWidth(40)
        end
    end

    local front = CreateFrame("Frame", nil, world)
    front:SetAllPoints()
    front:SetFrameLevel(world:GetFrameLevel() + 3)
    self.front = front
    -- the buckets (and their dress) are cut off at the board's trim like the pegs, so one
    -- sliding past the side is hidden under the frame
    local bucketClip = CreateFrame("Frame", nil, world)
    bucketClip:SetPoint("TOPLEFT", world, "TOPLEFT", Game.WALL_INSET, -(ORB_MEDAL + 2))
    bucketClip:SetPoint("BOTTOMRIGHT", world, "BOTTOMRIGHT", -Game.WALL_INSET, K.FOOT_CUT)
    bucketClip:SetClipsChildren(true)
    bucketClip:SetFrameLevel(world:GetFrameLevel() + 3)
    local bucketLayer = CreateFrame("Frame", nil, bucketClip)
    bucketLayer:SetAllPoints(world)
    bucketLayer:SetFrameLevel(world:GetFrameLevel() + 3)
    -- the orbs and their trails, above everything else in play (the score tally, the counters,
    -- the effects), and still below the menus and buff picks
    local ballLayer = CreateFrame("Frame", nil, world)
    ballLayer:SetAllPoints()
    ballLayer:SetFrameLevel(world:GetFrameLevel() + 40)
    self.ballLayer = ballLayer
    -- the barrel's near rim and body, over the orbs: an orb dropping in passes in front of the
    -- far rim and behind the near one (cut off at the trim like the rest of the bucket)
    do
        local clip = CreateFrame("Frame", nil, world)
        clip:SetPoint("TOPLEFT", bucketClip, "TOPLEFT")
        clip:SetPoint("BOTTOMRIGHT", bucketClip, "BOTTOMRIGHT")
        clip:SetClipsChildren(true)
        clip:SetFrameLevel(world:GetFrameLevel() + 41)
        self.bucketFront = CreateFrame("Frame", nil, clip)
        self.bucketFront:SetAllPoints(world)
        self.bucketFront:SetFrameLevel(world:GetFrameLevel() + 41)
        -- the worn bucket's splash and smoke, over its front
        local layer = CreateFrame("Frame", nil, clip)
        layer:SetAllPoints(world)
        layer:SetFrameLevel(world:GetFrameLevel() + 42)
        self.bucketFX = ns.PegTrails.New(layer, Game.SCALE)
    end

    -- the cannon, in the Emotes wheel's dress: Forever's bronze circle with
    -- the arcane orb inside it, and the minimap's quest arrow riding the
    -- outside of the ring, pointing where the shot will go. On a layer of its own over the hud and
    -- the tally, so the Mult boxes growing along the top pass under it.
    local cannonTop = CreateFrame("Frame", nil, world)
    cannonTop:SetAllPoints()
    cannonTop:SetFrameLevel(world:GetFrameLevel() + 20)
    self.cannonTop = cannonTop     -- (moved out past the field's clip with the hud, below)
    local mount = cannonTop:CreateTexture(nil, "ARTWORK", nil, 1)
    K.Ring(mount)
    mount:SetSize(CANNON_SIZE * K.RING_FIT, CANNON_SIZE * K.RING_FIT)
    self.mount = mount
    -- the loaded cannon's soft light round its ring (UpdateCannon)
    local readyGlow = cannonTop:CreateTexture(nil, "ARTWORK", nil, -1)
    readyGlow:SetTexture(Media.Tex("glow"))
    readyGlow:SetBlendMode("ADD")
    readyGlow:SetVertexColor(0.6, 0.75, 1)
    readyGlow:Hide()
    self.readyGlow = readyGlow
    if not HasAtlas(CANNON_RING) then     -- the hollow rings get Forever's black disc put back in
        local disc = cannonTop:CreateTexture(nil, "ARTWORK", nil, 0)
        disc:SetTexture(Media.Tex("dot"))
        disc:SetVertexColor(0.02, 0.015, 0.03, 1)
        disc:SetSize(CANNON_SIZE * 0.86, CANNON_SIZE * 0.86)
        disc:SetPoint("CENTER", mount)
    end
    -- the arrow rides below the ring, on the board where the boxes never reach: it stays inside
    -- the field's clip when the ring goes out past it
    do
        local layer = CreateFrame("Frame", nil, world)
        layer:SetAllPoints()
        layer:SetFrameLevel(world:GetFrameLevel() + 20)
        local pointer = layer:CreateTexture(nil, "ARTWORK", nil, 3)
        if HasAtlas(CANNON_ARROW) then
            pointer:SetAtlas(CANNON_ARROW)
        else
            pointer:SetTexture("Interface\\Minimap\\MinimapArrow")
        end
        pointer:SetSize(POINTER_SIZE, POINTER_SIZE)
        self.pointer = pointer
    end

    self.ballPool = Media.Pool(function()
        -- its shadow on the board, down and to the right as the pegs' are
        local shadow = ballLayer:CreateTexture(nil, "ARTWORK", nil, 1)
        shadow:SetTexture(Media.Tex("glow"))
        shadow:SetVertexColor(0, 0, 0)
        shadow:SetSize(Game.BALL_R * 2.8, Game.BALL_R * 2.8)
        shadow:Hide()
        local glow = ballLayer:CreateTexture(nil, "ARTWORK", nil, 2)
        glow:SetTexture(Media.Tex("glow"))
        glow:SetBlendMode("ADD")
        glow:SetSize(30, 30)
        local icon = ballLayer:CreateTexture(nil, "ARTWORK", nil, 3)
        icon:SetSize(Game.BALL_R * 2 + 2, Game.BALL_R * 2 + 2)
        local rim = ballLayer:CreateTexture(nil, "ARTWORK", nil, 4)
        rim:SetTexture(Media.Tex("ring"))
        rim:SetVertexColor(0.85, 0.62, 0.3)
        rim:SetSize(Game.BALL_R * 2 + 5, Game.BALL_R * 2 + 5)
        local shine = ballLayer:CreateTexture(nil, "ARTWORK", nil, 5)
        shine:SetTexture(Media.Tex("glow"))
        shine:SetBlendMode("ADD")
        shine:SetVertexColor(1, 1, 1, 0.75)
        shine:SetSize(Game.BALL_R + 2, Game.BALL_R + 2)
        -- a Wardrobe orb's face (K.ORB_SKINS): its icon cut round, in place of the glass
        local face = Round(ballLayer:CreateTexture(nil, "ARTWORK", nil, 3))
        face:SetSize(K.OrbFaceSize(Game.BALL_R), K.OrbFaceSize(Game.BALL_R))
        local glint = K.Glint(face)
        glow:Hide(); icon:Hide(); rim:Hide(); shine:Hide(); face:Hide()
        return { icon = icon, face = face, glint = glint, glow = glow, rim = rim, shine = shine, shadow = shadow, trail = 0 }
    end, function(b)
        b.icon:Hide(); b.face:Hide(); K.HideGlint(b.glint); b.glow:Hide(); b.rim:Hide(); b.shine:Hide(); b.shadow:Hide()
        if self.trailFX then self.trailFX:Drop(b) end
    end)
    self.ballTex = {}

    local bucket = bucketLayer:CreateTexture(nil, "ARTWORK", nil, 2)
    bucket:SetTexture(Tex("bucket"))
    bucket:SetSize(Game.BUCKET_W + 4, 13)
    self.bucket = bucket
    -- the floor, a gnomish gutter: its steel top, under the orbs, holds
    -- Divine Fever's slots shut under red hatches; its brass lip and bolted face are over them, so
    -- a missed orb drops into it. The barrel rides along it on a drive chain, a sprocket at each end.
    -- Drawn TRILINEAR (mipmapped): the art is several texels per pixel, and plain bilinear
    -- sampling turns its rivets and highlights to glittering grain when the fever camera pulls back.
    do
        local fl = {}
        local function Tiled(parent, layer, sub, name)
            local t = parent:CreateTexture(nil, layer, nil, sub)
            t:SetTexture(Tex(name), "REPEAT", "CLAMP", "TRILINEAR")
            return t
        end
        fl.top = Tiled(bucketLayer, "BORDER", 0, "floor_top")
        fl.face = Tiled(self.bucketFront, "BORDER", 0, "floor_face")
        fl.top:SetVertexColor(K.FLOOR_SHADE, K.FLOOR_SHADE, K.FLOOR_SHADE)
        fl.face:SetVertexColor(K.FLOOR_SHADE, K.FLOOR_SHADE, K.FLOOR_SHADE)
        -- the chain and sprockets ride in their own clipped frame: under the orbs in play (the
        -- ball passes in front of them), lifted over the gutter's face while the Fever's floor is up
        local cclip = CreateFrame("Frame", nil, world)
        cclip:SetPoint("TOPLEFT", bucketClip, "TOPLEFT")
        cclip:SetPoint("BOTTOMRIGHT", bucketClip, "BOTTOMRIGHT")
        cclip:SetClipsChildren(true)
        local cframe = CreateFrame("Frame", nil, cclip)
        cframe:SetAllPoints(world)
        fl.chainClip, fl.chainFrame = cclip, cframe
        cclip:SetFrameLevel(world:GetFrameLevel() + 39)
        cframe:SetFrameLevel(world:GetFrameLevel() + 39)
        fl.chainLevel = 39
        fl.chain = Tiled(cframe, "BORDER", 1, "floor_chain")
        fl.chain:SetVertexColor(0.86 * K.FLOOR_SHADE, 0.86 * K.FLOOR_SHADE, 0.86 * K.FLOOR_SHADE)  -- a touch dimmed so it sits back behind the pegs
        fl.gears = {}
        for k = 1, 2 do
            local g = cframe:CreateTexture(nil, "BORDER", nil, 2)
            g:SetTexture(Tex("floor_sprocket"), nil, nil, "TRILINEAR")
            g:SetVertexColor(1.2 * K.FLOOR_SHADE, 1.2 * K.FLOOR_SHADE, 1.2 * K.FLOOR_SHADE)
            fl.gears[k] = g
        end
        self.floor = fl
    end
    -- the bucket's dress: an oak barrel in steel hoops riding the gutter.
    -- Its mouth and far rim are under the orbs, its near rim and body over
    -- them; a red chute flares out and down from each end of the rim, over the gutter's face. It
    -- floods gold and wobbles a moment when it catches one, and drops into the floor for the Fever.
    self.bucketDress = {}
    for i = 1, 1 do
        local d = {}
        local o = 0
        d.ramps = {}
        for k = 1, 2 do
            local ramp = self.bucketFront:CreateTexture(nil, "ARTWORK", nil, -6)
            ramp:SetTexture(Tex("barrel_ramp"), nil, nil, "TRILINEAR")
            if k == 2 then ramp:SetTexCoord(1, 0, 0, 1) end    -- the right one, mirrored
            d.ramps[k] = ramp
        end
        d.back = bucketLayer:CreateTexture(nil, "ARTWORK", nil, o + 1)
        d.back:SetTexture(Tex("barrel_back"), nil, nil, "TRILINEAR")
        d.fill = bucketLayer:CreateTexture(nil, "ARTWORK", nil, o + 2)
        d.fill:SetTexture(Media.Tex("glow"))
        d.fill:SetBlendMode("ADD")
        d.fill:SetVertexColor(1, 0.85, 0.35)
        d.glow = bucketLayer:CreateTexture(nil, "ARTWORK", nil, o + 3)
        d.glow:SetTexture(Media.Tex("glow"))
        d.glow:SetBlendMode("ADD")
        d.glow:SetVertexColor(GOLD[1], GOLD[2] * 0.7, 0.2)
        d.halos = {}
        for k = 1, 2 do
            local halo = bucketLayer:CreateTexture(nil, "ARTWORK", nil, o + 3)
            halo:SetTexture(Media.Tex("glow"))
            halo:SetBlendMode("ADD")
            halo:SetVertexColor(1, 0.75, 0.2)
            d.halos[k] = halo
        end
        d.front = self.bucketFront:CreateTexture(nil, "ARTWORK", nil, 1)
        d.front:SetTexture(Tex("barrel_front"), nil, nil, "TRILINEAR")
        d.gleam = self.bucketFront:CreateTexture(nil, "ARTWORK", nil, 2)
        d.gleam:SetBlendMode("ADD")
        d.gleam:SetAllPoints(d.front)
        d.gleam:Hide()
        d.parts = { d.ramps[1], d.ramps[2], d.back, d.fill, d.glow, d.halos[1], d.halos[2], d.front }
        for _, part in ipairs(d.parts) do part:Hide() end
        d.flash, d.sink = 0, 0
        self.bucketDress[i] = d
    end
    -- Divine Fever's floor: a slot in the gutter's top under each bonus bucket, shut by two red
    -- hatches on every board. For the Fever the barrel drops away, the hatches slide back from the
    -- middle out, a projector on each hopper's lip throws the slot's Base up as a hologram (lamps
    -- either side of it, chasing), and pop-bumpers come up on their posts between them
    -- (UpdateFeverBuckets).
    do
        local fd = { slots = {}, bumps = {}, t = 0, chase = 0 }
        local n = #Game.FEVER_BUCKETS
        local function Part(layer, sub, name)
            local t = bucketLayer:CreateTexture(nil, layer, nil, sub)
            t:SetTexture(Tex(name), nil, nil, "TRILINEAR")
            t:SetVertexColor(K.FLOOR_SHADE, K.FLOOR_SHADE, K.FLOOR_SHADE)   -- shadowed with the rest of the floor
            return t
        end
        local function Glow(sub, c)
            local t = bucketLayer:CreateTexture(nil, "ARTWORK", nil, sub)
            t:SetTexture(Media.Tex("glow"))
            t:SetBlendMode("ADD")
            t:SetVertexColor(c[1], c[2], c[3])
            return t
        end
        local function Sliced(layer, sub, name)
            -- three-slice: the caps keep their shape, the middle stretches
            local l, m, r = Part(layer, sub, name), Part(layer, sub, name), Part(layer, sub, name)
            return { l, m, r }
        end
        local function Text()
            local t = K.ZoomFont(bucketLayer:CreateFontString(nil, "OVERLAY"))
            t:SetShadowOffset(0, 0)
            return t
        end
        for i = 1, n do
            local s = { flash = 0, open = 0, rise = 0, lamps = {} }
            s.glow = Glow(0, HOLY)
            s.mouth = Sliced("BORDER", 1, "floor_slot")
            s.mouth[1]:SetTexCoord(0, 0.125, 0, 1); s.mouth[2]:SetTexCoord(0.125, 0.875, 0, 1); s.mouth[3]:SetTexCoord(0.875, 1, 0, 1)
            s.hatch = { Part("BORDER", 2, "floor_hatch"), Part("BORDER", 2, "floor_hatch") }
            -- on the hopper's lip: the projector, a lamp either side of it
            s.emitter = Part("BORDER", 3, "floor_emitter")
            for j = 1, 2 do
                s.lamps[j] = { socket = Part("BORDER", 4, "floor_lamp"), bulb = Part("BORDER", 5, "floor_lamp_on"), glow = Glow(6, GOLD) }
            end
            -- what goes with the mouth (there for the whole Fever, hatches open or not)
            s.fixed = { s.mouth[1], s.mouth[2], s.mouth[3], s.emitter }
            for _, l in ipairs(s.lamps) do
                s.fixed[#s.fixed + 1] = l.socket; s.fixed[#s.fixed + 1] = l.bulb; s.fixed[#s.fixed + 1] = l.glow
            end
            -- the hologram: the lens alight, its beam, the number (a fainter ghost of it a hair
            -- aside), a soft haze behind and a scan line climbing through it
            s.lens = Glow(1, GOLD)
            s.beam = bucketLayer:CreateTexture(nil, "ARTWORK", nil, 1)
            s.beam:SetTexture(Tex("floor_holo_beam"), nil, nil, "TRILINEAR")
            s.beam:SetBlendMode("ADD")
            s.haze = Glow(2, GOLD)
            s.ghost, s.label = Text(), Text()
            s.focus = Text()   -- Inner Focus's multi, stacked over the bonus
            s.scan = Glow(7, GOLD)
            s.risers = { s.glow, s.lens, s.beam, s.haze, s.ghost, s.label, s.focus, s.scan }
            for _, part in ipairs(s.fixed) do part:Hide() end
            for _, part in ipairs(s.risers) do part:Hide() end
            fd.slots[i] = s
        end
        for k = 1, n - 1 do
            local b = { rise = 0, hit = 0 }
            b.post = Part("ARTWORK", 5, "floor_post")
            b.cap = Part("ARTWORK", 6, "floor_bumper")
            b.glow = Glow(7, GOLD)
            b.post:Hide(); b.cap:Hide(); b.glow:Hide()
            fd.bumps[k] = b
        end
        -- Goblin Bumpers's pop-bumpers, one in each bottom corner (seen from above: a brass
        -- rim round a molten cap), there on every board while the buff is held
        fd.corner = {}
        for k = 1, 2 do
            local c = { hit = 0 }
            local function Dot(sub, r, g, b)
                local t = bucketLayer:CreateTexture(nil, "ARTWORK", nil, sub)
                t:SetTexture(Media.Tex("dot"))
                t:SetVertexColor(r, g, b)
                return t
            end
            c.glow = Glow(0, { 1, 0.45, 0.1 })
            c.shade = Dot(1, 0.02, 0.015, 0.01)
            c.cap = Dot(2, 0.42, 0.04, 0.03)      -- a slight red inside, under the cannon's bronze ring
            c.rim = bucketLayer:CreateTexture(nil, "ARTWORK", nil, 3)
            K.Ring(c.rim)
            c.shine = Dot(4, 1, 0.45, 0.35)
            c.parts = { c.glow, c.shade, c.rim, c.cap, c.shine }
            for _, t in ipairs(c.parts) do t:Hide() end
            fd.corner[k] = c
        end
        self.feverDress = fd
    end

    -- the orb counter: a medallion at the free-orb bar's end, in the cannon's
    -- bronze ring, the master's orb dim behind the number of orbs left
    local medalGlow = front:CreateTexture(nil, "ARTWORK", nil, 0)
    medalGlow:SetTexture(Media.Tex("glow"))
    medalGlow:SetBlendMode("ADD")
    medalGlow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    medalGlow:SetSize(ORB_MEDAL * 2, ORB_MEDAL * 2)
    medalGlow:SetAlpha(0)
    Place(medalGlow, COUNTER_X, COUNTER_Y)
    local medalBack = front:CreateTexture(nil, "ARTWORK", nil, 2)
    medalBack:SetTexture(Media.Tex("dot"))
    medalBack:SetVertexColor(0.02, 0.015, 0.03, 1)
    medalBack:SetSize(ORB_MEDAL - 4, ORB_MEDAL - 4)
    Place(medalBack, COUNTER_X, COUNTER_Y)
    local medalOrb = Round(front:CreateTexture(nil, "ARTWORK", nil, 3))
    medalOrb:SetSize(ORB_MEDAL - 8, ORB_MEDAL - 8)
    medalOrb:SetAlpha(0.45)
    Place(medalOrb, COUNTER_X, COUNTER_Y)
    local medalRing = front:CreateTexture(nil, "ARTWORK", nil, 1)     -- under the orb, as the cannon's
    self.medalTint = K.Ring(medalRing) and { 1, 1, 1 } or GOLD
    medalRing:SetSize(ORB_MEDAL * K.RING_FIT, ORB_MEDAL * K.RING_FIT)
    Place(medalRing, COUNTER_X, COUNTER_Y)
    self.medalGlow, self.medalOrb, self.medalRing = medalGlow, medalOrb, medalRing
    self.orbsText = front:CreateFontString(nil, "OVERLAY")
    self.orbsText:SetFont(Friz(), 13, "THICKOUTLINE")
    self.orbsText:SetTextColor(0.85, 0.9, 1)
    -- a fixed box the size of the medal, justified both ways, so the count (and its pop) grows about
    -- the ring's centre; Friz sits high and a touch left in its line box, so it is nudged down and right
    self.orbsText:SetSize(ORB_MEDAL, ORB_MEDAL)
    self.orbsText:SetJustifyH("CENTER")
    self.orbsText:SetJustifyV("MIDDLE")
    self.orbsText:SetWordWrap(false)
    Place(self.orbsText, COUNTER_X + 1, COUNTER_Y + 2)
    self.multText = front:CreateFontString(nil, "OVERLAY")
    self.multText:SetFont(Friz(), K.MULT_SIZE, "THICKOUTLINE")
    self.multText:SetTextColor(1, 1, 1)
    -- the counter sits at the top left: chips box, x, multiplier box (laid out left to right)
    -- and what raises it: the legendaries still to light for the next step
    self.multHint = front:CreateFontString(nil, "OVERLAY")
    self.multHint:SetFont(Friz(), 13, "OUTLINE")
    self.multHint:SetTextColor(1, 1, 1)
    self.multHint:SetPoint("TOPRIGHT", container, "TOPRIGHT", -12, -38)
    self.multHint:SetJustifyH("RIGHT")
    -- a glow behind the counter that warms as it climbs
    self.multGlow = front:CreateTexture(nil, "ARTWORK", nil, 0)
    self.multGlow:SetTexture(Media.Tex("glow"))
    self.multGlow:SetBlendMode("ADD")
    self.multGlow:SetPoint("CENTER", self.multText, "CENTER", 0, 0)
    self.multGlow:SetSize(90, 50)
    self.multGlow:SetAlpha(0)
    -- the x layer, beside the counter: what multiplies every point on top of it
    self.multX = front:CreateFontString(nil, "OVERLAY")
    self.multX:SetFont(Friz(), 14, "THICKOUTLINE")
    self.multX:SetTextColor(1, 1, 1)
    -- the "x" between the two boxes
    self.timesSign = front:CreateFontString(nil, "OVERLAY")
    self.timesSign:SetFont(Friz(), 14, "THICKOUTLINE")
    self.timesSign:SetTextColor(1, 1, 1)
    self.timesSign:SetText("x")
    self.timesSign:Hide()       -- shown with the boxes (UpdateMult), not alone before a run
    -- each number has an invisible twin that holds the layout still, so one box can
    -- swell and shake without moving the other
    local function slot(size)
        local fs = front:CreateFontString(nil, "OVERLAY")
        fs:SetFont(Friz(), size, "THICKOUTLINE")
        fs:SetAlpha(0)
        return fs
    end
    self.baseSlot, self.multSlot = slot(14), slot(K.MULT_SIZE)
    self.baseSlot:SetPoint("TOPLEFT", container, "TOPLEFT", 22, -5)
    self.multX:SetPoint("CENTER", self.baseSlot, "CENTER")
    self.timesSign:SetPoint("LEFT", self.baseSlot, "RIGHT", 17, -1)
    self.multSlot:SetPoint("LEFT", self.timesSign, "RIGHT", 17, 1)
    self.multText:SetPoint("CENTER", self.multSlot, "CENTER")
    self.multX:Hide()
    -- hovered, a box's shortened figure in full
    self.baseHover = Widgets.NumberHover(front, self.baseSlot, function() return self.baseDisplay, K.BOX_SHORT end)
    self.multHover = Widgets.NumberHover(front, self.multSlot, function() return self.multDisplay, K.BOX_SHORT end)
    -- the master's power while it is up: Fireballs waiting
    self.powerText = front:CreateFontString(nil, "OVERLAY")
    self.powerText:SetFont(Friz(), 12, "OUTLINE")
    self.powerText:SetPoint("TOPRIGHT", container, "TOPRIGHT", -12, -40)
    self.powerText:SetJustifyH("RIGHT")
    -- the buff bar: what this run has taken, in a strip under the playfield
    self:CreateBar()
    self.hint = Widgets.LocalizedText(front, 13, "white", "AP_AIM")
    self.hint:SetPoint("BOTTOM", container, "BOTTOM", 0, 24)    -- above the moving bucket's rim, still under the zone banner (centred 50 up)

    local fx = CreateFrame("Frame", nil, world)
    fx:SetAllPoints()
    fx:SetFrameLevel(world:GetFrameLevel() + 6)
    self.fxLayer = fx
    -- the multiplier counter is read live, so it sits above every number that
    -- floats up (its glow stays behind on the front layer)
    local hud = CreateFrame("Frame", nil, world)
    hud:SetAllPoints()
    -- the counter sits up in the window's top bar, past the field's clip: so the layer hangs off
    -- the field's parent (unclipped), and shows and hides with the game
    local field = container:GetParent()
    if field and field:DoesClipChildren() and field:GetParent() then
        hud:SetParent(field:GetParent())
        hud:ClearAllPoints()
        hud:SetAllPoints(world)
        container:HookScript("OnShow", function() hud:Show() end)
        container:HookScript("OnHide", function() hud:Hide() end)
        hud:SetShown(container:IsVisible())
    end
    hud:SetFrameLevel(world:GetFrameLevel() + 8)
    self.hud = hud
    -- the hud, outside the field's clip, draws over the whole clipped field whatever its levels,
    -- so the cannon follows it out: a clip of its own the field's size, on the field's parent, one
    -- level over the boxes in flight (world + 19) and the bag and bars
    if hud:GetParent() ~= world then
        local cclip = CreateFrame("Frame", nil, hud:GetParent())
        cclip:SetAllPoints(field)
        cclip:SetClipsChildren(true)
        cclip:SetFrameLevel(world:GetFrameLevel() + 20)
        self.cannonTop:SetParent(cclip)
        self.cannonTop:ClearAllPoints()
        self.cannonTop:SetAllPoints(world)
        self.cannonTop:SetFrameLevel(world:GetFrameLevel() + 20)
        container:HookScript("OnShow", function() cclip:Show() end)
        container:HookScript("OnHide", function() cclip:Hide() end)
        cclip:SetShown(container:IsVisible())
        self.cannonClip = cclip
    end
    -- the x boxes in flight (MultBeat) go over the counter's boxes and borders, not under them;
    -- over the bag and the bars too, but one level under the cannon (world + 20), which they pass beneath
    local fly = CreateFrame("Frame", nil, hud)
    fly:SetAllPoints(world)
    fly:SetFrameLevel(world:GetFrameLevel() + 19)
    self.flyLayer = fly
    for _, fs in ipairs({ self.multText, self.multX, self.timesSign, self.multHint, self.baseSlot, self.multSlot }) do fs:SetParent(hud) end
    -- The fever meter, on the plate's second row: a thin bar along the free-orb bar that fills as
    -- legendaries are lit, a bead where each step of the multiplier comes in. It burns
    -- hotter and throws more sparks the fuller it gets (UpdateLegMeter).
    -- (on a layer of their own, put away under the menus: the menu's patch of wood stops at the plate's top)
    local legLayer = CreateFrame("Frame", nil, hud)
    legLayer:SetAllPoints(hud)
    self.legLayer = legLayer
    self.legTicks = {}
    local track = legLayer:CreateTexture(nil, "ARTWORK", nil, 0)
    track:SetColorTexture(0.08, 0.04, 0.01, 0.85)
    track:SetPoint("LEFT", container, "TOPLEFT", BAR_X - 1, 0)
    track:SetSize((self.barW or 200) + 2, 5)
    self.legTrack = track
    local fill = legLayer:CreateTexture(nil, "ARTWORK", nil, 1)
    fill:SetColorTexture(1, 1, 1, 1)
    fill:SetPoint("LEFT", container, "TOPLEFT", BAR_X, 0)
    fill:SetSize(1, 3)
    fill:Hide()
    self.legFill = fill
    -- a soft glow over the fill, and a bright head at its end
    local glow = legLayer:CreateTexture(nil, "ARTWORK", nil, 2)
    glow:SetTexture(Tex("ball"))
    glow:SetBlendMode("ADD")
    glow:SetPoint("LEFT", container, "TOPLEFT", BAR_X - 3, 0)
    glow:Hide()
    self.legGlow = glow
    local head = legLayer:CreateTexture(nil, "ARTWORK", nil, 3)
    head:SetTexture(STAR)
    head:SetBlendMode("ADD")
    head:Hide()
    self.legHead = head
    -- a glint that runs along the fill, quicker as it fills
    local glint = legLayer:CreateTexture(nil, "ARTWORK", nil, 3)
    glint:SetTexture(Tex("ball"))
    glint:SetBlendMode("ADD")
    glint:SetSize(10, 3)
    glint:Hide()
    self.legGlint = glint
    for i = 1, #Game.MULTIPLIERS do
        local t = legLayer:CreateTexture(nil, "ARTWORK", nil, 4)
        t:SetTexture(Media.Tex("dot"))
        t:SetSize(2, 7)
        t:Hide()
        self.legTicks[i] = t
    end
    -- hover the row of pips for how the multiplier is earned
    local legTip = CreateFrame("Frame", nil, container)
    legTip:SetPoint("TOPLEFT", container, "TOPLEFT", BAR_X, 7)
    legTip:SetSize(self.barW or 200, 9)
    legTip:SetFrameLevel(container:GetFrameLevel() + 11)
    legTip:EnableMouse(true)
    ns.Window.PropagateClicks(legTip)
    legTip:SetScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_TOP")
        GameTooltip:SetText(L.AP_LEGMETER_TITLE)
        GameTooltip:AddLine(L.AP_LEGMETER_TIP, 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    legTip:SetScript("OnLeave", function() GameTooltip:Hide() end)

    TallyArt()
    -- the two boxes behind the numbers, Base and Mult (a drop shadow,
    -- the colour, darker toward the foot, a sheen along the top) in the game's own
    -- tooltip border, bronze, that runs hot in a big tally
    local function box(fs, color, padX, padY, edgeScale)
        padX, padY = padX or 9, padY or 6
        local fill = hud:CreateTexture(nil, "BACKGROUND", nil, 2)
        fill:SetTexture(GAME_FILL)
        fill:SetVertexColor(color[1] * BOX_DIM, color[2] * BOX_DIM, color[3] * BOX_DIM, 1)
        fill:SetPoint("TOPLEFT", fs, "TOPLEFT", -padX, padY)
        fill:SetPoint("BOTTOMRIGHT", fs, "BOTTOMRIGHT", padX, -padY)
        fill.slot, fill.padX, fill.padY = fs, padX, padY
        -- standing on the tabletop: a strong drop shadow down and to the right, a hard one close
        -- under it and a soft one spreading out, following the box as it bulges and shakes
        local drop = {}
        for i, d in ipairs({ { 1, 2, 1, 0.45 }, { 2, 3, 3, 0.15 } }) do
            local t = hud:CreateTexture(nil, "BACKGROUND", nil, i == 1 and 1 or 0)
            t:SetColorTexture(0, 0, 0, d[4])
            t:SetPoint("TOPLEFT", fill, "TOPLEFT", d[1] - d[3], -d[2] + d[3])
            t:SetPoint("BOTTOMRIGHT", fill, "BOTTOMRIGHT", d[1] + d[3], -d[2] - d[3])
            drop[#drop + 1] = t
        end
        local shade = hud:CreateTexture(nil, "BACKGROUND", nil, 3)
        shade:SetPoint("TOPLEFT", fill, "LEFT")
        shade:SetPoint("BOTTOMRIGHT", fill, "BOTTOMRIGHT")
        shade:SetColorTexture(0, 0, 0, 0.28)
        local sheen = hud:CreateTexture(nil, "BACKGROUND", nil, 3)
        sheen:SetPoint("TOPLEFT", fill, "TOPLEFT", 1, -1)
        sheen:SetPoint("TOPRIGHT", fill, "TOPRIGHT", -1, -1)
        sheen:SetHeight(3)
        sheen:SetColorTexture(1, 1, 1, 0.12)
        local border = ns.NewBorder(hud)
        ns.ApplyBorder(border, fill, "tooltip", edgeScale or 0.7, 2, { r = BRONZE_HOT[1][1], g = BRONZE_HOT[1][2], b = BRONZE_HOT[1][3] })
        border:SetFrameLevel(hud:GetFrameLevel() + 1)
        fill.parts = { shade, sheen, border }
        for _, t in ipairs(drop) do fill.parts[#fill.parts + 1] = t; t:Hide() end
        fill:Hide(); shade:Hide(); sheen:Hide(); border:Hide()
        return fill, fill, border
    end
    self.chipsEdge, self.chipsFill, self.chipsBorder = box(self.baseSlot, CHIPS_BLUE)
    self.multEdge, self.multFill, self.multBorder = box(self.multSlot, MULT_RED)
    -- the x boxes beside the red box are made as they are needed (TickChip)
    self.MakeBox, self.MakeSlot, self.ticks = box, slot, {}
    -- the tally's score: a dark plate in the same bronze, under the boxes, where the
    -- shot's score counts up before it flies to the bar
    local tf = CreateFrame("Frame", nil, world)
    tf:SetAllPoints()
    tf:SetFrameLevel(world:GetFrameLevel() + 9)
    local plate = CreateFrame("Frame", nil, tf)
    plate:SetSize(10, 10)
    plate.glow = tf:CreateTexture(nil, "BACKGROUND")
    plate.glow:SetTexture(GAME_GLOW)
    plate.glow:SetBlendMode("ADD")
    plate.glow:SetPoint("CENTER", plate, "CENTER")
    -- it hangs above the board and casts a shadow down and to the right onto it (the plate's own
    -- textures, so it moves, fades and hides with it)
    for i, d in ipairs({ { 1, 2, 0, 0.5 }, { 2, 3, 1, 0.2 } }) do
        local cast = plate:CreateTexture(nil, "BACKGROUND", nil, -8 + i)
        cast:SetColorTexture(0, 0, 0, d[4])
        cast:SetPoint("TOPLEFT", plate, "TOPLEFT", d[1] - d[3], -d[2] + d[3])
        cast:SetPoint("BOTTOMRIGHT", plate, "BOTTOMRIGHT", d[1] + d[3], -d[2] - d[3])
    end
    plate.bg = plate:CreateTexture(nil, "BACKGROUND", nil, 1)
    plate.bg:SetAllPoints()
    if GAME_PLATE then
        plate.bg:SetTexture(GAME_PLATE, "REPEAT", "REPEAT")
        plate.bg:SetHorizTile(true); plate.bg:SetVertTile(true)
        plate.bg:SetAlpha(0.9)
    else
        plate.bg:SetColorTexture(0, 0, 0, 0.75)
    end
    plate.sheen = plate:CreateTexture(nil, "BACKGROUND", nil, 2)
    plate.sheen:SetPoint("TOPLEFT", 1, -1)
    plate.sheen:SetPoint("TOPRIGHT", -1, -1)
    plate.sheen:SetHeight(4)
    plate.sheen:SetColorTexture(1, 0.85, 0.5, 0.06)
    plate.border = ns.NewBorder(plate)
    ns.ApplyBorder(plate.border, plate, "tooltip", 0.8, 2, { r = BRONZE_HOT[1][1], g = BRONZE_HOT[1][2], b = BRONZE_HOT[1][3] })
    plate:Hide(); plate.glow:Hide()
    -- the number on a layer of its own above the plate (a frame's own text draws
    -- under its child frames)
    local top = CreateFrame("Frame", nil, tf)
    top:SetAllPoints()
    top:SetFrameLevel(plate:GetFrameLevel() + 5)
    local score = top:CreateFontString(nil, "OVERLAY")
    score:SetFont(Friz(), K.TALLY_FONT, "THICKOUTLINE")
    score:SetShadowColor(0, 0, 0, 0.9)
    score:SetShadowOffset(1, -2)
    score:Hide()
    self.tallyFrame, self.tallyPlate, self.tallyText = tf, plate, score
    self.fxPool = Media.Pool(function() return fx:CreateTexture(nil, "OVERLAY") end, function(t) t:Hide(); t:SetRotation(0) end)
    self.textPool = Media.Pool(function()
        local fs = K.ZoomFont(fx:CreateFontString(nil, "OVERLAY"))
        fs:SetFont(Friz(), 16, "OUTLINE")
        return fs
    end, function(fs) fs:Hide() end)

    -- the field's layers, zoomed together (ApplyZoom)
    self.zoomLayers = { pegLayer, guideLayer, bucketLayer, ballLayer, self.bucketFront, fx, self.flyLayer, self.floor.chainFrame }
    self:ApplyZoom(Game.SCALE)

    container:EnableMouse(true)
    container:SetScript("OnMouseDown", function(_, button)
        -- a toy in the board's frame (Fidget.lua) takes the click before the cannon does
        -- and only a click on the open field fires: the top plate and the floor never do
        if button == "LeftButton" and not (self.FidgetClick and self:FidgetClick()) and self:ClickOnField() then self:Shoot() end
    end)
    container:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" and self.game then self.game:ReleaseAct() end
    end)

    local loadout = self:Loadout()
    local game = Game.New(nil, { master = loadout.master, firstSeed = self:FirstSeed(false) })
    K.DressBaselines(game.master)
    game.onEvent = function(name, data) self:OnGameEvent(name, data) end
    self.game = game

    self.overlay = Widgets.NewOverlay(container)
    -- its pages settle in and let go gently, as the board under them is dealt and swept
    self.overlay.swap, self.overlay.rise, self.overlay.dimIn, self.overlay.release = 0.04, 8, 0.045, 0.055
    -- the menus dim the board only: the top plate is the window's own wood, which runs on past
    -- the board's sides, so dimming it over the board alone left a darker block in the bar
    self.overlay.dim:ClearAllPoints()
    self.overlay.dim:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -(ORB_MEDAL + 2))
    self.overlay.dim:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT")
    -- and while one is up the top plate is bare wood: a patch of the same grain, cut from the
    -- plate's wood exactly where it lies, covers the counter, the bar and the cannon
    local ov = self.overlay.frame
    local patch = CreateFrame("Frame", nil, ov)
    patch:SetPoint("TOPLEFT", container, "TOPLEFT")
    patch:SetPoint("BOTTOMRIGHT", container, "TOPRIGHT", 0, -(ORB_MEDAL + 2))
    patch:SetFrameLevel(ov:GetFrameLevel())      -- under the pages (some put things up on the plate)
    local grain = patch:CreateTexture(nil, "BACKGROUND", nil, 1)
    grain:SetAllPoints()
    local glow = patch:CreateTexture(nil, "BACKGROUND", nil, 2)
    glow:SetAllPoints()
    glow:SetBlendMode("ADD")
    glow:SetAlpha(0.35)
    Module.Woods(grain, glow)      -- (only ever up under a menu: dimmed with the rest of the wood)
    local function Cut()
        local wood = self.plateWood
        local wl, wb, ww, wh = wood:GetRect()
        local pl, pb, pw, ph = patch:GetRect()
        local file = wood:GetTexture()
        if not (wl and pl and file and ww > 0 and wh > 0) then patch:Hide() return end
        local ulx, uly, llx, lly, urx = wood:GetTexCoord()
        local function u(x) return ulx + (x - wl) / ww * (urx - ulx) end
        local function v(y) return uly + (wb + wh - y) / wh * (lly - uly) end
        for _, t in ipairs({ grain, glow }) do
            t:SetTexture(file)
            t:SetTexCoord(u(pl), u(pl + pw), v(pb + ph), v(pb))
        end
        patch:Show()
    end
    ov:HookScript("OnShow", Cut)
    ov:HookScript("OnSizeChanged", Cut)
    -- (the counter's layer, outside the game's frame, stays up under the menus: they leave the
    -- top plate it sits on as it is)
    self:CreatePages()
    -- the high scores: yours, the guild's, duels and Group Rolls, on the menus' marble (Records.lua)
    AP.Records.Build(self, function() self.overlay:Show("menu") end)
    -- the weekly quests: Cogs for playing, turned in on the menus' marble (Quests.lua)
    AP.Quests.Build(self, function() self.overlay:Show("menu") end)
    -- the gauge's cabinet of trinkets, on the menus' marble (Trinkets.lua)
    AP.Trinkets.Build(self, function() self.overlay:Show("menu") end)
    -- the guide: a book of chapters on the menus' marble (Guide.lua)
    AP.Guide.Build(self, function()
        -- back to wherever the guide was opened from: the pause screen or the menu
        if self.guideFromPause then
            self.guideFromPause = nil
            self.overlay:Show("pause", self.pauseInfo)
        else
            self.overlay:Show("menu")
        end
    end)
    -- under a menu the run's own pieces are put away: the board's dimmed, the plate bare wood (the
    -- patch above), the tray's slots empty; only the buff pick, which spends on them, keeps the slots
    -- (the main menu and the pages off it show an empty table: only the pages over a run keep its board)
    local function Chrome()
        local page = self.overlay.current
        local home = page and not K.RUN_PAGES[page] and not self.guideFromPause
        self.pegLayer:SetShown(not home)
        self.gearClip:SetShown(not home)
        self.guideLayer:SetShown(not home)
        self.fxLayer:SetShown(not home)
        if self.legLayer then self.legLayer:SetShown(not page) end
        -- the Base x Mult counter hangs above the menus' wood patch (its layer is outside the
        -- field's clip): faded out under any menu, so its shows and hides stay with the game
        if self.hud then self.hud:SetAlpha(page and 0 or 1) end
        if self.cannonClip then self.cannonClip:SetAlpha(page and 0 or 1) end   -- (likewise out past the clip)
        if self.slotLayer then self.slotLayer:SetShown(not page or page == "buffs") end
        if page then self.hint:Hide() end        -- (the frame's update, which sets it, stops under a menu)
        -- and the whole table goes dark with the board: the wood, and the tray's cuts in it
        Module.DimWoods(page ~= nil, page == "buffs")
        if self.bar then self.bar:SetAlpha((page and page ~= "buffs") and K.MENU_DIM or 1) end
    end
    hooksecurefunc(self.overlay, "Show", Chrome)
    hooksecurefunc(self.overlay, "Hide", Chrome)
    self:MenuBoard()
    self.overlay:Show("menu")
end

function Module:CreatePages()
    local menu = self.overlay:AddPage("menu")
    -- the hub's dress: a marble board, the game's name over bronze trim, the class it plays as,
    -- one big way in (carry on, or a new run), the other two ways to start, then a row of icons
    local board = Widgets.MenuBoard(menu, 368, 400)
    board:SetPoint("CENTER", self.overlay.dim, "CENTER", 0, 0)
    Widgets.MenuHeading(board, "AP_NAME")
    -- the chosen class: its icon in an action button's frame, its name in its colour, and the
    -- statistic worn as a title (picked in the Wardrobe) under it; a click opens Classes
    local classButton = CreateFrame("Button", nil, board)
    classButton:SetSize(40, 40)
    Widgets.ActionArt(classButton, 40, true)
    Widgets.ActionFilled(classButton, true)
    classButton:SetScript("OnClick", function()
        Widgets.Click("button")
        self.overlay:Show("masters")
    end)
    local className = Widgets.Text(board, 15, "white")
    local titleLine = Widgets.Text(board, 12, "white")
    titleLine:SetPoint("TOPLEFT", className, "BOTTOMLEFT", 0, -4)
    local titleHover = Widgets.NumberHover(board, titleLine)
    local function NewGame() ns.ConfirmNewGame("Peg'gul", self:Loadout().save ~= nil, function() self:NewRun() end) end
    -- carry on with the saved run, or with none, start one
    local primary = Widgets.CategoryButton(board, "dungeons", function()
        if self:Loadout().save then self:ContinueRun() else NewGame() end
    end, 304, 46, 15)
    local play = Widgets.Button(board, 304, 26, "NEW_GAME", NewGame)
    local classic = Widgets.Button(board, 98, 26, "AP_CLASSIC", function()
        -- Quick or a board from the level select
        self.overlay:Show("classicPick")
    end)
    -- a duel against another player (Duel.lua)
    local duel = Widgets.Button(board, 98, 26, "AP_DUEL", function() AP.Duel:AskName() end)
    -- a Group Roll for the whole party or raid (GroupRoll.lua): only its leader can start one
    local group = Widgets.Button(board, 98, 26, "AP_GROUP", function() AP.Group:Start() end)
    group:SetMotionScriptsWhileDisabled(true)
    local function PaintGroup() group:SetEnabled(AP.Group.CanLead()) end
    -- the party's changes are followed only while the button is on screen
    group:RegisterEvent("GROUP_ROSTER_UPDATE")
    group:RegisterEvent("PARTY_LEADER_CHANGED")
    group:SetScript("OnEvent", PaintGroup)
    group:HookScript("OnShow", function()
        group:RegisterEvent("GROUP_ROSTER_UPDATE")
        group:RegisterEvent("PARTY_LEADER_CHANGED")
        PaintGroup()
    end)
    group:HookScript("OnHide", function()
        group:UnregisterEvent("GROUP_ROSTER_UPDATE")
        group:UnregisterEvent("PARTY_LEADER_CHANGED")
    end)
    local function Tip(button, key)
        button:HookScript("OnEnter", function(f)
            local k = type(key) == "function" and key() or key
            if not k then return end
            GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
            GameTooltip:AddLine(L[k], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        button:HookScript("OnLeave", function() GameTooltip:Hide() end)
    end
    Tip(primary, function() return not self:Loadout().save and "AP_NEW_TIP" or nil end)
    Tip(play, "AP_NEW_TIP")
    Tip(classic, "AP_NEW_CLASSIC_TIP")
    Tip(duel, "AP_DUEL_TIP")
    Tip(group, function() return AP.Group.CanLead() and "AP_GROUP_TIP" or "AP_GROUP_LEADER_ONLY" end)
    local I = "Interface\\Icons\\"
    local masters = Widgets.IconTile(board, 36, I .. "Ability_Warrior_BattleShout", "AP_MASTERS", function() self.overlay:Show("masters") end)
    -- looks bought with Cogs (shown only while the Wardrobe is switched on, Core/Cosmetics.lua)
    local wardrobe = Widgets.IconTile(board, 36, I .. "INV_Chest_Cloth_17", "AP_WARDROBE", function()
        self.wardrobePage.reset()
        self.overlay:Show("wardrobe")
    end)
    -- a faint glitter on it: three small stars wink in turn, one at a time, with rests between
    do
        local glitter = CreateFrame("Frame", nil, wardrobe)
        glitter:SetAllPoints()
        glitter:SetFrameLevel(wardrobe:GetFrameLevel() + 2)
        local spots = { { -11, 9, 0 }, { 12, -8, 1.1 }, { 5, 12, 2.2 } }   -- x, y off centre; start in the cycle
        local stars = {}
        for i, p in ipairs(spots) do
            local st = glitter:CreateTexture(nil, "OVERLAY")
            st:SetTexture(STAR)
            st:SetBlendMode("ADD")
            st:SetVertexColor(1, 0.9, 0.6)
            st:SetPoint("CENTER", p[1], p[2])
            st:SetAlpha(0)
            stars[i] = st
        end
        local t = 0
        glitter:SetScript("OnUpdate", function(_, dt)
            t = (t + dt) % 3.3
            for i, st in ipairs(stars) do
                local k = (t - spots[i][3]) % 3.3 / 0.5          -- each winks for half a second
                if k < 1 then
                    local a = math.sin(k * math.pi)
                    st:SetAlpha(a * 0.85)
                    st:SetSize(4 + 7 * a, 4 + 7 * a)
                    st:SetRotation(k * 1.2)
                else
                    st:SetAlpha(0)
                end
            end
        end)
    end
    local scores = Widgets.IconTile(board, 36, I .. "INV_Misc_Coin_01", "HIGHSCORES", function() self.overlay:Show("scores") end)
    local guide = Widgets.IconTile(board, 36, I .. "INV_Misc_Book_09", "AP_GUIDE", function() self.overlay:Show("guide") end)
    -- the weekly quests, with the Cogs (marked while one waits to be turned in)
    local quests = AP.Quests.Tile(board, function() self.overlay:Show("quests") end)
    -- the cabinet of trinkets the end page's gauge pays into
    local trinkets = AP.Trinkets.Tile(board, function() self.overlay:Show("trinkets") end)
    -- the tip of the day along the board's foot: its keywords green, hover for what they mean
    local tipLine = Widgets.DailyTip(board, "AP_TIP_", {
        format = function(text) return KeywordText(Tint(text)) end,
        hasTooltip = function(key) return #Keywords(L[key]) > 0 end,
        tooltip = function(key) KeywordTip(nil, self.game, L[key]) end,
    })
    tipLine:ClearAllPoints()
    tipLine:SetPoint("BOTTOM", board, "BOTTOM", 0, 20)
    -- the big New Game (or Continue) button catches a sheen once in a long while
    Widgets.Liven(board, { sheen = primary })
    menu.refresh = function()
        tipLine.refresh()
        titleLine:SetText(ns.Cosmetics.TitleText())
        local worn = ns.Cosmetics.TitleStat()
        titleHover.Set(worn and ns.Cosmetics.Stat(worn))
        local s = self:Loadout()
        local m = MASTERS[s.master]
        local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
        className:SetText(L[m.name])
        if c then className:SetTextColor(c.r, c.g, c.b) end
        SetClassIcon(classButton.icon, m, 0.04)
        -- the class row centred on the board: the icon, then the wider of its two lines
        local rowW = 40 + 10 + math.max(className:GetStringWidth(), titleLine:GetStringWidth())
        classButton:ClearAllPoints()
        classButton:SetPoint("TOPLEFT", board, "TOP", -rowW / 2, -72)
        -- with no title worn, the name alone sits level with the icon's middle
        className:ClearAllPoints()
        if titleLine:GetText() and titleLine:GetText() ~= "" then
            className:SetPoint("TOPLEFT", classButton, "TOPRIGHT", 10, -3)
        else
            className:SetPoint("LEFT", classButton, "RIGHT", 10, 0)
        end
        -- a run is kept for its master: choose another and it is gone
        if s.save and s.save.master ~= s.master then
            s.save = nil
            self:MenuBoard()        -- its board goes with it
        end
        if s.save then
            local b = s.save.single and Game.BOARDS[s.save.single]
            if b then
                primary.label:SetText(L.AP_CONTINUE_BOARD:format(L["AP_BOARD_" .. b.key:upper()]))
            else
                primary.label:SetText((s.save.classic and L.AP_CONTINUE_CLASSIC or L.AP_CONTINUE):format((s.save.level or 0) + 1))
            end
        else
            primary.label:SetText(L.NEW_GAME)
        end
        -- down the board: the big button, New Game under it while a run is saved, Classic, Duel
        -- and Group side by side, then the icons
        local y = -126
        primary:SetPoint("TOP", board, "TOP", 0, y)
        y = y - 46 - 10
        play:SetShown(s.save ~= nil)
        if s.save then
            play:SetPoint("TOP", board, "TOP", 0, y)
            y = y - 26 - 6
        end
        classic:SetPoint("TOPLEFT", board, "TOP", -152, y)
        duel:SetPoint("TOP", board, "TOP", 0, y)
        group:SetPoint("TOPRIGHT", board, "TOP", 152, y)
        PaintGroup()
        y = y - 26 - 26
        local dressed = ns.Cosmetics.On()
        wardrobe:SetShown(dressed)
        quests:SetShown(dressed)
        quests.refresh()
        trinkets:SetShown(dressed)
        Widgets.TileRow(board, dressed and { masters, wardrobe, trinkets, quests, scores, guide } or { masters, scores, guide }, y, dressed and 60 or 72)
        y = y - 36 - 22
        -- the board as tall as it needs, the tip under the icons
        board:SetHeight(-y + 20 + 34)
    end

    self:CreateMastersPage()
    self:CreateWardrobePage()
    self:CreateBuffsPage()
    self:CreateClassicPages()

    -- paused: the menu's board, smaller: Resume the big button, Menu under it, the Guide's icon
    local pause = self.overlay:AddPage("pause")
    local pauseBoard = Widgets.MenuBoard(pause, 368, 262)
    pauseBoard:SetPoint("CENTER", self.overlay.dim, "CENTER", 0, 0)
    Widgets.MenuHeading(pauseBoard, "PAUSED")
    local landed = Widgets.Text(pauseBoard, 13, "blue")
    landed:SetPoint("TOP", pauseBoard, "TOP", 0, -68)
    local resume = Widgets.CategoryButton(pauseBoard, "dungeons", function() self:Resume() end, 304, 46, 15)
    resume:SetPoint("TOP", pauseBoard, "TOP", 0, -88)
    Widgets.OnRefresh(function() resume.label:SetText(L.RESUME) end)
    local pauseMenu = Widgets.Button(pauseBoard, 304, 26, "MENU", function()
        self:ToMenu()
        self.overlay:Show("menu")
    end)
    pauseMenu:SetPoint("TOP", resume, "BOTTOM", 0, -10)
    local pauseGuide = Widgets.IconTile(pauseBoard, 36, "Interface\\Icons\\INV_Misc_Book_09", "AP_GUIDE", function()
        self.guideFromPause = true
        self.overlay:Show("guide")
    end)
    pauseGuide:SetPoint("TOP", pauseMenu, "BOTTOM", 0, -20)
    Widgets.Liven(pauseBoard)
    pause.refresh = function(data)
        self.pauseInfo = data
        landed:SetText((data and data.landed) and L.LANDED or "")
    end

    local over = self.overlay:AddPage("over")
    -- the menus' board under it all, fitted round what the run shows (set in refresh)
    local overBoard = Widgets.MenuBack(over)
    local overTitle = Widgets.PageTitle(over, "GAME_OVER", -60)
    local final = Widgets.Text(over, 18, "white")
    final:SetPoint("TOP", overTitle, "BOTTOM", 0, -12)
    local reached = Widgets.Text(over, 13, "blue")
    reached:SetPoint("TOP", final, "BOTTOM", 0, -8)
    local record = Widgets.Text(over, 14, "gold")
    record:SetPoint("TOP", reached, "BOTTOM", 0, -8)
    local retry = Widgets.Button(over, 200, 26, "AP_RETRY_BOARD", function() self:RetryBoard() end)
    -- (a board from the level select is played again as it was)
    local again = Widgets.Button(over, 200, 26, "AGAIN", function() self:NewRun(self.game.classic, self.game.single) end)
    local overMenu = Widgets.Button(over, 200, 26, "MENU", function()
        self:SettleLost()
        self:ToMenu()
        self.overlay:Show("menu")
    end)
    -- the Wardrobe's Cogs for the run (Core/Cosmetics.lua): a line each, ticking in like coins after
    -- the rest, then the total with the wallet under it
    -- (beside them, the buffs that did the most this run; either one alone takes the middle)
    local COG_TOP, COG_ROW, COG_TOTAL = -228, 16, 34
    local COL_W, COL_X, HEAD_Y = 200, 106, -208
    local BUFF_ROW = 26
    local function CogRow(height, size, color)
        local row = CreateFrame("Frame", nil, over)
        row:SetSize(COL_W, height)
        row.label = Widgets.Text(row, size, color)
        row.label:SetPoint("TOPLEFT")
        row.value = Widgets.Text(row, size, "gold")
        row.value:SetPoint("TOPRIGHT")
        row.GetText = function() return row.label:GetText() end
        -- hovered, a shortened figure in full
        row:EnableMouse(true)
        row:SetScript("OnEnter", function(f)
            local whole, more = ns.FullIfShort(f.amount), ns.FullIfShort(f.more)
            if not (whole or more) then return end
            GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
            if whole then GameTooltip:AddLine(whole, 1, 0.82, 0) end
            if more then GameTooltip:AddLine(L.AP_COG_WALLET:format(more), 1, 1, 1) end
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return row
    end
    local cogHead = Widgets.Text(over, 13, "gold")
    cogHead:SetPoint("TOP", over, "TOP", 0, HEAD_Y)
    local cogRows, lines = {}, { reached, record, cogHead }
    -- the enhanced pegs the run lit, a small icon each over the columns; hovered, what each did
    local MOD_STRIP, MOD_ICON = 0, 18      -- (in the gap over the headings: it moves nothing down)
    local modStrip = CreateFrame("Frame", nil, over)
    modStrip:SetSize(MOD_ICON, MOD_ICON)
    modStrip:SetPoint("TOP", over, "TOP", 0, HEAD_Y)
    -- (the end screen rises a line that has text: the strip has some while it shows)
    modStrip.GetText = function() return modStrip:IsShown() and "*" or "" end
    modStrip.riseSound = "coin"
    table.insert(lines, 4, modStrip)
    local modIcons = {}
    for i, kind in ipairs(Game.ENHANCEMENTS) do
        local b = CreateFrame("Frame", nil, modStrip)
        b:SetSize(MOD_ICON, MOD_ICON)
        local edge = b:CreateTexture(nil, "BACKGROUND")
        edge:SetColorTexture(0, 0, 0, 0.85)
        edge:SetPoint("TOPLEFT", -1, 1)
        edge:SetPoint("BOTTOMRIGHT", 1, -1)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetAllPoints()
        K.ModIcon(b.icon, kind)
        b.kind = kind
        b:EnableMouse(true)
        b:SetScript("OnEnter", function(f) self:ModStatTip(f) end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        modIcons[i] = b
    end
    for i = 1, K.COG_ROWS do
        local row = CogRow(COG_ROW, 12, "white")
        row:SetPoint("TOP", over, "TOP", 0, COG_TOP - (i - 1) * COG_ROW)
        row.riseSound = "coin"
        cogRows[i] = row
        lines[#lines + 1] = row
    end
    local cogTotal = CogRow(COG_TOTAL, 14, "gold")
    cogTotal.riseSound = "land"
    cogTotal.wallet = Widgets.Text(cogTotal, 10, "gray")
    cogTotal.wallet:SetPoint("TOPRIGHT", cogTotal.value, "BOTTOMRIGHT", 0, -3)
    local rule = cogTotal:CreateTexture(nil, "ARTWORK")
    rule:SetColorTexture(0.62, 0.47, 0.25, 0.6)
    rule:SetPoint("TOPLEFT", 0, 4)
    rule:SetPoint("TOPRIGHT", 0, 4)
    rule:SetHeight(1)
    lines[#lines + 1] = cogTotal
    over.toys = { final = final, cogTotal = cogTotal }     -- (for the toys: Fidget.lua)

    -- the buffs, ranked by the score they added (then orbs, then how often they went off)
    local buffHead = Widgets.Text(over, 13, "gold")
    buffHead:SetPoint("TOP", over, "TOP", 0, HEAD_Y)
    lines[#lines + 1] = buffHead
    local buffRows = {}
    for i = 1, K.END_BUFF_ROWS do
        local row = CreateFrame("Frame", nil, over)
        row:SetSize(COL_W, BUFF_ROW)
        row:SetPoint("TOP", over, "TOP", 0, COG_TOP - (i - 1) * BUFF_ROW)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(20, 20)
        row.icon:SetPoint("TOPLEFT", 0, -1)
        row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.name = Widgets.Text(row, 12, "white")
        row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 5, 0)
        row.name:SetPoint("RIGHT", row, "RIGHT", -64, 0)
        row.name:SetJustifyH("LEFT")
        row.name:SetWordWrap(false)
        row.value = Widgets.Text(row, 12, "gold")
        row.value:SetPoint("TOPRIGHT")
        row.detail = Widgets.Text(row, 10, "gray")
        row.detail:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
        row.detail:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        row.detail:SetJustifyH("LEFT")
        row.detail:SetWordWrap(false)
        row.GetText = function() return row.name:GetText() end
        row.riseSound = "coin"
        row.showLost = true
        -- hovered, the buff's own tooltip, the same as its slot on the bar, with these figures in full
        row:EnableMouse(true)
        row:SetScript("OnEnter", function(f) if f.key then self:BuffTip(f) end end)
        row:SetScript("OnLeave", function() if self.buffTip then self.buffTip:Hide() end end)
        buffRows[i] = row
        lines[#lines + 1] = row
    end
    -- this run's buffs that did anything, best first (sold ones too: their tallies stay)
    local function RankedBuffs(g)
        local seen, list = {}, {}
        for _, t in ipairs({ g.credit, g.orbCredit, g.pegCredit, g.procCredit }) do
            for key in pairs(t or {}) do
                if not seen[key] and Game.BUFF_BY_KEY[key] then
                    seen[key] = true
                    local e = {
                        key = key,
                        score = math.floor(((g.credit or {})[key] or 0) + 0.5),
                        orbs = (g.orbCredit or {})[key] or 0,
                        pegs = (g.pegCredit or {})[key] or 0,
                        procs = (g.procCredit or {})[key] or 0,
                    }
                    if e.score > 0 or e.orbs > 0 or e.pegs > 0 or e.procs > 0 then list[#list + 1] = e end
                end
            end
        end
        table.sort(list, function(a, b)
            if a.score ~= b.score then return a.score > b.score end
            if a.orbs ~= b.orbs then return a.orbs > b.orbs end
            if a.procs ~= b.procs then return a.procs > b.procs end
            return a.key < b.key
        end)
        return list
    end
    -- played out: the title drops in, the points count up, the lines rise in (UI/EndScreen.lua)
    local show = ns.EndScreen.New(self.overlay, over, {
        title = overTitle, score = final, lines = lines,
        record = record, buttons = { retry, again, overMenu },
    })
    over.refresh = function(data)
        -- Classic mode: a lost board can be tried again from its start
        local canRetry = not data.won and self.game:CanRetry()
        retry:SetShown(canRetry)
        -- the Cogs lines, when the run paid any; the buttons go under them
        local cogs, top = data.cogs, -230
        for i, row in ipairs(cogRows) do
            local line = cogs and cogs.lines[i]
            row.label:SetText(line and line.text or "")
            row.value:SetText(line and ((line.cogs >= 0 and "+" or "") .. ns.FormatNumber(line.cogs)) or "")
            row.amount = line and line.cogs or nil
            -- (an empty row is hidden: it takes the mouse, and with no Cogs the buttons sit under it)
            row:SetShown(line ~= nil)
            row.label:SetTextColor(1, 1, 1)
            if line and line.first then row.label:SetTextColor(0.64, 0.21, 0.93) end
        end
        cogTotal.label:SetText(cogs and L.AP_COG_TOTAL or "")
        cogTotal.value:SetText(cogs and (K.CogIcon(14) .. " " .. ns.FormatNumber(cogs.total)) or "")
        cogTotal.wallet:SetText(cogs and L.AP_COG_WALLET:format(ns.FormatNumber(cogs.wallet)) or "")
        cogTotal.amount, cogTotal.more = cogs and cogs.total, cogs and cogs.wallet
        cogTotal:SetShown(cogs ~= nil)
        -- the buffs' ranking: score added, then orbs, procs and pegs under the name
        local ranked = self.game.classic and {} or RankedBuffs(self.game)
        local nBuffs = math.min(#ranked, K.END_BUFF_ROWS)
        -- the rows carry each buff's share of the score
        local total = self.game.score or 0
        local per = total > 0 and 100 / total or 0
        buffHead:SetText(nBuffs == 0 and "" or L.AP_END_BUFFS)
        for i, row in ipairs(buffRows) do
            local e = ranked[i]
            row:SetShown(i <= nBuffs)
            row.key = e and i <= nBuffs and e.key or nil
            if i <= nBuffs then
                local col = RarityColor(Game.BUFF_BY_KEY[e.key].rarity)
                row.icon:SetTexture(BuffTex(e.key))
                row.name:SetText(L["AP_B_" .. e.key:upper()] or e.key)
                if Game.BUFF_BY_KEY[e.key].rarity == "common" then row.name:SetTextColor(1, 1, 1)
                else row.name:SetTextColor(col[1], col[2], col[3]) end
                -- (shorter than the rest from 100k: the name gets what the figure leaves)
                row.value:SetText(e.score > 0 and ns.FormatNumber(e.score, K.END_BUFF_SHORT) or "")
                row.name:SetPoint("RIGHT", row, "RIGHT", -(math.ceil(row.value:GetStringWidth()) + 6), 0)
                -- a scoring buff: its share and what the run would have lost without it;
                -- otherwise the orbs and pegs it gave, or how often it went off
                local bits = {}
                if e.score > 0 and total > 0 then
                    bits[#bits + 1] = L.AP_END_SHARE:format(math.min(999, math.floor(e.score * per + 0.5)))
                    local lost = (self.game.soldCredit or {})[e.key] or 0
                    if lost > 0 then bits[#bits] = bits[#bits] .. "   " .. L.AP_END_WITHOUT:format(ns.FormatNumber(math.floor(lost + 0.5), K.END_BUFF_SHORT)) end
                end
                if e.orbs > 0 then bits[#bits + 1] = L.AP_END_ORBS:format(ns.FormatNumber(e.orbs)) end
                if e.pegs > 0 then bits[#bits + 1] = L.AP_END_PEGS:format(ns.FormatNumber(e.pegs)) end
                if #bits == 0 then bits[1] = L.AP_END_PROCS:format(ns.FormatNumber(e.procs)) end
                row.detail:SetText(table.concat(bits, "  ·  "))
            else
                row.name:SetText("")
            end
        end
        cogHead:SetText(cogs and L.AP_END_COGS or "")
        -- the enhanced pegs strip: those the run lit (or that did anything), in the shop's order
        local shownMods = {}
        if not self.game.classic then
            for _, b in ipairs(modIcons) do
                local st = (self.game.modStats or {})[b.kind]
                local any = st and (st.hits > 0 or st.broken > 0 or st.standing > 0)
                b:SetShown(any)
                if any then shownMods[#shownMods + 1] = b end
            end
        else
            for _, b in ipairs(modIcons) do b:Hide() end
        end
        local gap = 6
        modStrip:SetSize(math.max(1, #shownMods * (MOD_ICON + gap) - gap), MOD_ICON)
        for i, b in ipairs(shownMods) do
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", (i - 1) * (MOD_ICON + gap), 0)
        end
        local sy = #shownMods > 0 and MOD_STRIP or 0
        -- two columns when both have something; either alone in the middle
        local both = cogs ~= nil and nBuffs > 0
        local cogX, buffX = both and -COL_X or 0, both and COL_X or 0
        local function Place(region, x, y)
            show.home[region] = nil         -- (its place moves with what is shown)
            region:ClearAllPoints()
            region:SetPoint("TOP", over, "TOP", x, y)
        end
        Place(modStrip, 0, HEAD_Y + MOD_ICON + 4)
        modStrip:SetShown(#shownMods > 0)
        local headY, rowTop = HEAD_Y - sy, COG_TOP - sy
        top = top - sy
        Place(cogHead, cogX, headY)
        Place(buffHead, buffX, headY)
        for i, row in ipairs(cogRows) do Place(row, cogX, rowTop - (i - 1) * COG_ROW) end
        for i, row in ipairs(buffRows) do Place(row, buffX, rowTop - (i - 1) * BUFF_ROW) end
        if cogs then
            local n = math.min(#cogs.lines, K.COG_ROWS)
            Place(cogTotal, cogX, rowTop - n * COG_ROW - 6)
            top = rowTop - n * COG_ROW - 6 - COG_TOTAL - 8
        end
        if nBuffs > 0 then top = math.min(top, rowTop - nBuffs * BUFF_ROW - 8) end
        local buttons = canRetry and { retry, again, overMenu } or { again, overMenu }
        Widgets.Stack(over, buttons, top)
        overBoard.Fit(-40, top - (#buttons - 1) * 32 - 26 - 22, both and 428 or 368)
        final:SetText(L.AP_POINTS:format(ns.FormatNumber(data.score)))
        over.toys.points = data.score
        if self.game.single then
            overTitle:SetText(data.won and L.AP_BOARD_DONE or L.GAME_OVER)
            reached:SetText(L["AP_BOARD_" .. (self.game.boardKey or ""):upper()] or "")
        else
            overTitle:SetText(data.won and L.AP_RUN_COMPLETE or L.GAME_OVER)
            reached:SetText(data.won and L.AP_RUN_WON:format(Game.MAX_BOARDS) or L.AP_REACHED:format(data.level, Game.MAX_BOARDS))
        end
        record:SetText(data.rank == 1 and L.NEW_RECORD or "")
        show:Play({
            won = data.won, record = data.rank == 1, score = data.score,
            format = function(n) return L.AP_POINTS:format(ns.FormatNumber(n)) end,
        })
        -- the Trinkets' gauge takes the run in as the rest of the page finishes (Trinkets.lua)
        AP.Trinkets.PlayEnd(over, overBoard, data.gauge, show.ends)
    end
end

-- Classic's level select. "New Classic Game" asks:
-- Start (the full run, which qualifies for highscores) or Stage Select (any board, from a list).
function Module:CreateClassicPages()
    local function Start(board)
        ns.ConfirmNewGame("Peg'gul", self:Loadout().save ~= nil, function() self:NewRun(true, board) end)
    end
    local function BoardName(b) return L["AP_BOARD_" .. b.key:upper()] end

    local pick = self.overlay:AddPage("classicPick")
    local pickTitle = Widgets.PageTitle(pick, "AP_NEW_CLASSIC", -60)
    local quick = Widgets.Button(pick, 200, 26, "AP_START", function()
        ns.ConfirmNewGame("Peg'gul", self:Loadout().save ~= nil, function() self:NewRun(true) end)
    end)
    quick:SetScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L.AP_START_TIP, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    quick:SetScript("OnLeave", function() GameTooltip:Hide() end)
    local levels = Widgets.Button(pick, 200, 26, "AP_LEVELS", function() self.overlay:Show("classicLevels") end)
    local pickBack = Widgets.Button(pick, 200, 26, "BACK", function() self.overlay:Show("menu") end)
    Widgets.Stack(pick, { quick, levels }, -130)
    pickBack:SetPoint("TOP", pick, "TOP", 0, -208)
    Widgets.Liven(pick)

    local page = self.overlay:AddPage("classicLevels")
    Widgets.PageTitle(page, "AP_LEVELS", -26)
    local hint = Widgets.LocalizedText(page, 11, "gray", "AP_LEVELS_HINT")
    hint:SetPoint("TOP", page, "TOP", 0, -62)
    local ROW_W, ROW_H, TOP = 320, 20, -82
    local rows = {}
    for i, b in ipairs(Game.BOARDS) do
        local row = CreateFrame("Button", nil, page)
        row:SetSize(ROW_W, ROW_H)
        row:SetPoint("TOP", page, "TOP", 0, TOP - (i - 1) * ROW_H)
        row:RegisterForClicks("LeftButtonUp")
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.07)
        local num = Widgets.Text(row, 12, "gray")
        num:SetPoint("RIGHT", row, "LEFT", 30, 0)
        num:SetText(i .. ".")
        row.name = Widgets.Text(row, 13, "gold")
        row.name:SetPoint("LEFT", row, "LEFT", 38, 0)
        row.best = Widgets.Text(row, 12, "white")
        row.best:SetPoint("RIGHT", row, "RIGHT", -28, 0)
        row:SetScript("OnClick", function() Widgets.Click("button"); Start(i) end)
        row:SetScript("OnEnter", function(f)
            local whole = ns.FullIfShort(f.amount)
            if not whole then return end
            GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
            GameTooltip:SetText(whole, 1, 0.82, 0)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        rows[i] = row
    end
    local back = Widgets.Button(page, 200, 26, "BACK", function() self.overlay:Show("classicPick") end)
    back:SetPoint("TOP", page, "TOP", 0, TOP - #Game.BOARDS * ROW_H - 12)
    Widgets.Liven(page)
    page.refresh = function()
        local s = self:Loadout()
        local bests = s.classicBests or {}
        for i, b in ipairs(Game.BOARDS) do
            local row = rows[i]
            row.name:SetText(BoardName(b))
            row.best:SetText(bests[b.key] and ns.FormatNumber(bests[b.key]) or "-")
            row.amount = bests[b.key]
        end
    end
end

-- Masters and buffs -------------------------------------------------------------

-- Thin edges inside `frame`, for the chosen card.
local function Edges(frame, color, size)
    local t = {}
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local e = frame:CreateTexture(nil, "OVERLAY", nil, 1)
        e:SetColorTexture(color[1], color[2], color[3], 0.9)
        if side == "TOP" or side == "BOTTOM" then
            e:SetPoint(side .. "LEFT"); e:SetPoint(side .. "RIGHT"); e:SetHeight(size)
        else
            e:SetPoint("TOP" .. side); e:SetPoint("BOTTOM" .. side); e:SetWidth(size)
        end
        t[#t + 1] = e
    end
    return t
end

-- An item tooltip's look on `frame`: the game's rounded tooltip border over its
-- navy plate, inset so the plate's corners stay inside the rounding. Returns
-- the border, to tint (white is the game's own).
local function TooltipSkin(frame)
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", 3, -3)
    bg:SetPoint("BOTTOMRIGHT", -3, 3)
    bg:SetColorTexture(0.07, 0.07, 0.15, 0.94)
    local border = ns.NewBorder(frame)
    ns.ApplyBorder(border, frame, "tooltip", 1, 0, nil, 1)
    border.plate = bg
    return border
end

-- A card: dark plate, icon, name, a line in blue and a few words. Clicking it
-- calls onClick. tooltip: dressed as an item tooltip instead of a bronze rim.
local function Card(parent, w, h, icon, nameKey, lineKey, descKey, onClick, tooltip)
    local card = CreateFrame("Button", nil, parent)
    card:SetSize(w, h)
    card:RegisterForClicks("LeftButtonUp")   -- right-clicks pass through to the world
    local inset = 0
    if tooltip then
        card.border = TooltipSkin(card)
        inset = 3
    else
        local bg = card:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.05, 0.04, 0.08, 0.92)
        Widgets.Rim(card, card)
    end
    local hl = card:CreateTexture(nil, "HIGHLIGHT")
    hl:SetPoint("TOPLEFT", inset, -inset)
    hl:SetPoint("BOTTOMRIGHT", -inset, inset)
    hl:SetColorTexture(1, 1, 1, 0.05)
    card.icon = card:CreateTexture(nil, "ARTWORK")
    card.icon:SetSize(34, 34)
    card.icon:SetPoint("TOP", 0, -10)
    card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if icon then card.icon:SetTexture(icon) end
    Widgets.Rim(card, card.icon)
    card.name = nameKey and Widgets.LocalizedText(card, 13, "gold", nameKey) or Widgets.Text(card, 13, "gold")
    card.name:SetPoint("TOP", card.icon, "BOTTOM", 0, -6)
    card.name:SetWidth(w - 8)
    card.line = lineKey and Widgets.LocalizedText(card, 11, "blue", lineKey) or Widgets.Text(card, 11, "blue")
    card.line:SetPoint("TOP", card.name, "BOTTOM", 0, -3)
    card.line:SetWidth(w - 8)
    card.desc = Widgets.Text(card, 10, "white")
    if descKey then Widgets.OnRefresh(function() card.desc:SetText(KeywordText(L[descKey])) end) end
    card.desc:SetPoint("TOP", card.line, "BOTTOM", 0, -5)
    card.desc:SetWidth(w - 14)
    card.desc:SetJustifyH("CENTER")
    card:SetScript("OnClick", onClick)
    card:SetScript("PostClick", function() Widgets.Click("select") end)
    return card
end

function Module:CreateMastersPage()
    local page = self.overlay:AddPage("masters")
    Widgets.PageTitle(page, "AP_CHOOSE_MASTER", -22)
    local cards = {}
    for i, key in ipairs(Game.MASTERS) do
        local info = MASTERS[key]
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        local card = Card(page, 134, 160, info.icon, info.name, info.power, info.desc, function()
            local s = self:Loadout()
            ns.ConfirmChangeMaster("Peg'gul", s.save ~= nil and s.save.master ~= key, function()
                s.master = key
                page.refresh()
            end)
        end)
        SetClassIcon(card.icon, info, 0.04)
        card:SetPoint("TOP", page, "TOP", (col - 1) * 140, -62 - row * 168)
        local glow = card:CreateTexture(nil, "BORDER")
        glow:SetAllPoints()
        glow:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.08)
        -- picked: the card flashes gold and settles to its glow
        local flash = card:CreateTexture(nil, "OVERLAY", nil, 2)
        flash:SetAllPoints()
        flash:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 1)
        flash:SetBlendMode("ADD")
        flash:Hide()
        cards[key] = { glow = glow, icon = card.icon, edges = Edges(card, GOLD, 2), flash = flash, card = card }
    end
    local back = Widgets.Button(page, 200, 26, "AP_CONFIRM", function() self.overlay:Show("menu") end)
    back:SetPoint("BOTTOM", 0, 18)
    Widgets.Liven(page)
    local function Flash(c)
        local t = 0
        c.flash:Show()
        c.card:SetScript("OnUpdate", function(f, dt)
            t = t + dt
            if t >= K.PICK_FLASH then c.flash:Hide(); f:SetScript("OnUpdate", nil); return end
            c.flash:SetAlpha(0.3 * (1 - t / K.PICK_FLASH) ^ 2)
        end)
    end
    page.refresh = function()
        local current = self:Loadout().master
        for key, c in pairs(cards) do
            local on = key == current
            c.glow:SetShown(on)
            c.icon:SetDesaturated(not on)
            for _, e in ipairs(c.edges) do e:SetShown(on) end
            if on and page.picked and page.picked ~= key then Flash(c) end
        end
        page.picked = current
    end
end

-- The Wardrobe (Core/Cosmetics.lua): Cogs spent on looks that never change the play. A tab for
-- the orbs, one for their trails (Trails.lua), one for the bucket (Buckets.lua) and one for the
-- name colour (round slot buttons, as the Appearances window has), over its stone in the board's
-- own frame. On the left, in a recess, a little board wearing whatever is picked (trying on is free), the player's name under it in the picked
-- colour, then the pick's name, quality and price and its Buy (click twice) or Wear button. On the
-- right, the tab's goods as a vendor lists them: two columns of action-bar slots, each in its
-- quality's border with its name and price beside it, a page at a time.
-- The stone fills the window's whole inside, not the board alone: out over the rails either side
-- and down over the buff bar's strip and the wood's foot, its frame just inside the window's border
K.PICK_FLASH = 0.35     -- a class card picked: its gold flash, in seconds
K.WARDROBE_COLS, K.WARDROBE_ROWS = 2, 7
K.WARDROBE_SLOT, K.WARDROBE_ROW_H, K.WARDROBE_COL_W = 34, 50, 124
K.WARDROBE_PANEL_TOP, K.WARDROBE_PANEL_X = -92, W / 2 + K.RAIL - 6
K.WARDROBE_PANEL_BOTTOM = -(H + Module.barHeight + K.WOOD_FOOT - 6)
K.WARDROBE_LEFT, K.WARDROBE_LIST_X, K.WARDROBE_TOP = -139, -44, -104
-- the left column's rows, from the page's top, and the page turner's row under the goods
K.WARDROBE_PICK_Y, K.WARDROBE_ACT_Y, K.WARDROBE_STAT_Y, K.WARDROBE_MODEL_Y, K.WARDROBE_BACK_Y = -276, -350, -404, -452, -482
K.WARDROBE_PAGES_Y = K.WARDROBE_TOP - K.WARDROBE_ROWS * K.WARDROBE_ROW_H - 21
-- the tabs: each a round slot button showing a Classic icon (or the bucket's own barrel)
K.WARDROBE_TAB, K.WARDROBE_TAB_GAP = 35, 44
K.WARDROBE_TABS = {
    { id = "orb", key = "AP_WARDROBE_ORBS", icon = "INV_Misc_Orb_01" },
    { id = "trail", key = "AP_WARDROBE_TRAILS", icon = "Spell_Nature_Lightning" },
    { id = "bucket", key = "AP_WARDROBE_BUCKETS", tex = "barrel_front", crop = K.CROP_BUCKET },
    { id = "name", key = "AP_WARDROBE_NAMES", icon = "INV_Jewelry_Ring_03" },
}
-- the little board's pegs: x, y from its top left, and the colour each shows
K.WARDROBE_PEGS = {
    { 24, 30, { 0.16, 0.66, 0.16 } }, { 75, 22, { 1, 0.6, 0.19 } }, { 126, 30, { 0.16, 0.66, 0.16 } },
    { 46, 92, { 0.29, 0.55, 1 } }, { 104, 92, { 0.16, 0.66, 0.16 } }, { 75, 104, { 0.69, 0.38, 0.88 } },
}
function Module:CreateWardrobePage()
    local Cosmetics = ns.Cosmetics
    local page = self.overlay:AddPage("wardrobe")
    self.wardrobePage = page
    local state = { tab = "orb", pick = {}, page = 0 }
    -- the window's field clips to the board; the stone runs past it, so the clip is off while it shows
    page:SetScript("OnShow", function() ns.Window.field:SetClipsChildren(false) end)
    page:SetScript("OnHide", function() ns.Window.field:SetClipsChildren(true) end)
    local title = Widgets.PageTitle(page, "AP_WARDROBE", -12)
    local wallet = Widgets.Text(page, 14, "gold")
    wallet:SetPoint("LEFT", title, "RIGHT", 18, -2)
    local walletHover = Widgets.NumberHover(page, wallet)

    -- the tabs: the Appearances window's round slot buttons, each a Classic icon cut round in a
    -- dark rim, grey until picked, the gold ring round the picked one; named on hover
    local tabs = {}
    local navSel = Widgets.HasAtlas("transmog-nav-slot-selected")
    for i, t in ipairs(K.WARDROBE_TABS) do
        local b = CreateFrame("Button", nil, page)
        b:SetSize(K.WARDROBE_TAB, K.WARDROBE_TAB)
        b:SetPoint("BOTTOM", page, "TOP", (i - (#K.WARDROBE_TABS + 1) / 2) * K.WARDROBE_TAB_GAP, K.WARDROBE_PANEL_TOP + 5)
        b:RegisterForClicks("LeftButtonUp")
        local back = b:CreateTexture(nil, "BACKGROUND")
        back:SetTexture(Media.Tex("dot"))
        back:SetVertexColor(0, 0, 0, 0.85)
        back:SetPoint("CENTER")
        back:SetSize(K.WARDROBE_TAB + 4, K.WARDROBE_TAB + 4)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetPoint("CENTER")
        b.icon:SetSize(K.WARDROBE_TAB - 6, K.WARDROBE_TAB - 6)
        b.icon:SetTexture(t.tex and Tex(t.tex) or ICON .. t.icon)
        Round(b.icon)
        if t.crop then b.icon:SetTexCoord(unpack(t.crop)) end
        local rim = b:CreateTexture(nil, "OVERLAY", nil, 1)
        rim:SetTexture(Media.Tex("ring"))
        rim:SetVertexColor(0.3, 0.26, 0.2)
        rim:SetPoint("CENTER")
        rim:SetSize(K.WARDROBE_TAB, K.WARDROBE_TAB)
        b.sel = b:CreateTexture(nil, "OVERLAY", nil, 2)
        b.sel:SetPoint("CENTER")
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetPoint("CENTER")
        for _, ring in ipairs({ b.sel, hl }) do
            if navSel then
                ring:SetAtlas("transmog-nav-slot-selected")
                ring:SetSize(K.WARDROBE_TAB * 45 / 35, K.WARDROBE_TAB * 47 / 35)
            else
                ring:SetTexture(Media.Tex("ring"))
                ring:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
                ring:SetSize(K.WARDROBE_TAB + 4, K.WARDROBE_TAB + 4)
            end
        end
        hl:SetBlendMode("ADD")
        hl:SetAlpha(0.45)
        b:SetScript("OnClick", function()
            if state.tab == t.id then return end
            Widgets.Click("select")
            state.tab, state.confirm, state.page = t.id, nil, nil
            page.refresh()
        end)
        b:SetScript("OnEnter", function()
            GameTooltip:SetOwner(b, "ANCHOR_TOP")
            GameTooltip:SetText(L[t.key], 1, 0.82, 0)
            GameTooltip:AddLine(L[t.key .. "_TIP"], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        tabs[t.id] = b
    end
    page.tabs = tabs

    -- the ground: the Appearances window's stone under the whole page in the board's own frame,
    -- so nothing of the game shows through; a bronze seam between the fitting room and the goods.
    -- All drawn on the page itself, under its text (`panel` only holds the place of the goods)
    local panel = CreateFrame("Frame", nil, page)
    local stoneArea = CreateFrame("Frame", nil, page)
    stoneArea:SetPoint("TOPLEFT", page, "TOP", -K.WARDROBE_PANEL_X, -2)
    stoneArea:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT")
    local slate = page:CreateTexture(nil, "BACKGROUND", nil, -8)
    slate:SetAllPoints(stoneArea)
    -- the right rail is there only with the sidebar folded; open, the sidebar stands just past
    -- the board's edge, so the stone stops at it
    local function Fit()
        local right = ns.db.sidebarFolded and K.WARDROBE_PANEL_X or W / 2
        if state.right == right then return end
        state.right = right
        panel:ClearAllPoints()
        panel:SetPoint("TOPLEFT", page, "TOP", -K.WARDROBE_PANEL_X, K.WARDROBE_PANEL_TOP)
        panel:SetPoint("BOTTOMRIGHT", page, "TOP", right, K.WARDROBE_PANEL_BOTTOM)
        if Widgets.Stone then
            Widgets.Stone(slate, K.WARDROBE_PANEL_X + right, -K.WARDROBE_PANEL_BOTTOM - 2)
        else
            slate:SetColorTexture(0.09, 0.08, 0.07, 1)
        end
    end
    Fit()
    if Widgets.HasAtlas("_collections-background-line") then
        local line = page:CreateTexture(nil, "BACKGROUND", nil, -6)
        line:SetAtlas("_collections-background-line", true)
        line:SetPoint("LEFT", panel, "TOPLEFT", 6, 0)
        line:SetPoint("RIGHT", panel, "TOPRIGHT", -6, 0)
    end
    if Widgets.HasAtlas("common-insideframe") then
        local frame = page:CreateTexture(nil, "BORDER", nil, 7)
        frame:SetAtlas("common-insideframe")
        frame:SetPoint("TOPLEFT", stoneArea, "TOPLEFT", -4, 4)
        frame:SetPoint("BOTTOMRIGHT", stoneArea, "BOTTOMRIGHT", 4, -4)
    else
        Widgets.Rim(page, stoneArea)
    end
    local seam = page:CreateTexture(nil, "BORDER")
    seam:SetWidth(1)
    seam:SetPoint("TOP", page, "TOP", K.WARDROBE_LIST_X - 9, K.WARDROBE_PANEL_TOP - 10)
    seam:SetPoint("BOTTOM", page, "TOP", K.WARDROBE_LIST_X - 9, K.WARDROBE_PANEL_BOTTOM + 10)
    Media.Gradient(seam, "VERTICAL", { 0.62, 0.47, 0.25, 0 }, { 0.62, 0.47, 0.25, 0.7 })

    -- the little board, its orb drifting about over the pegs, set into the marble
    local LEFT, TOP = K.WARDROBE_LEFT, K.WARDROBE_TOP
    local box = CreateFrame("Frame", nil, page)
    box:SetSize(150, 118)
    box:SetPoint("TOP", page, "TOP", LEFT, TOP)
    box:SetClipsChildren(true)
    local ground = box:CreateTexture(nil, "BACKGROUND")
    ground:SetAllPoints()
    ground:SetColorTexture(0.07, 0.06, 0.05, 1)
    Module.Recess(page, box, "BORDER", 0, 3, 0.85)
    Widgets.Rim(page, box)
    local lowPegs = {}
    for _, p in ipairs(K.WARDROBE_PEGS) do
        local dot = box:CreateTexture(nil, "ARTWORK", nil, 0)
        dot:SetTexture(Media.Tex("dot"))
        dot:SetSize(14, 14)
        dot:SetPoint("CENTER", box, "TOPLEFT", p[1], -p[2])
        dot:SetVertexColor(p[3][1], p[3][2], p[3][3])
        local ring = box:CreateTexture(nil, "ARTWORK", nil, 1)
        ring:SetTexture(Media.Tex("ring"))
        ring:SetSize(16, 16)
        ring:SetPoint("CENTER", dot, "CENTER")
        ring:SetVertexColor(0.79, 0.59, 0.24)
        if p[2] > 80 then lowPegs[#lowPegs + 1] = dot; lowPegs[#lowPegs + 1] = ring end
    end
    -- the bucket on the bucket tab, in place of the low pegs: its mouth under the orb, its near
    -- rim and body over it, a ramp each side
    local barrel = { ramps = {} }
    barrel.back = box:CreateTexture(nil, "ARTWORK", nil, 1)
    barrel.front = box:CreateTexture(nil, "ARTWORK", nil, 6)
    barrel.gleam = box:CreateTexture(nil, "ARTWORK", nil, 7)
    barrel.gleam:SetBlendMode("ADD")
    barrel.gleam:SetAllPoints(barrel.front)
    barrel.gleam:Hide()
    for k, side in ipairs({ -1, 1 }) do
        local ramp = box:CreateTexture(nil, "ARTWORK", nil, 1)
        if k == 2 then ramp:SetTexCoord(1, 0, 0, 1) end
        ramp:SetSize(17, 17)
        ramp:SetPoint("CENTER", box, "TOPLEFT", 75 + side * 31, -103)
        barrel.ramps[k] = ramp
    end
    for _, t in ipairs({ barrel.back, barrel.front }) do
        t:SetSize(60, 26)
        t:SetPoint("CENTER", box, "TOPLEFT", 75, -104)
    end
    -- its splash and smoke, over its front: a catch shown every K.WARDROBE_SPLASH seconds
    local splashLayer = CreateFrame("Frame", nil, box)
    splashLayer:SetAllPoints()
    splashLayer:SetFrameLevel(box:GetFrameLevel() + 2)
    local bucketFX = ns.PegTrails.New(splashLayer, 1)
    local function DressBucket(id)
        local look = ns.PegBuckets.BY[id] or ns.PegBuckets.BY.oak
        K.DressBucket(barrel, look)
        local on = state.tab == "bucket"
        state.gleam = on and look.gleam
        state.bucket = on and look or nil
        state.splashT = 0.4
        for _, t in ipairs({ barrel.back, barrel.front, barrel.ramps[1], barrel.ramps[2] }) do t:SetShown(on) end
        for _, t in ipairs(lowPegs) do t:SetShown(not on) end
    end
    local R = 11
    local orb = {}
    orb.glow = box:CreateTexture(nil, "ARTWORK", nil, 2)
    orb.glow:SetTexture(Media.Tex("glow"))
    orb.glow:SetBlendMode("ADD")
    orb.glass = box:CreateTexture(nil, "ARTWORK", nil, 3)
    orb.glass:SetSize(R * 2 + 2, R * 2 + 2)
    orb.face = Round(box:CreateTexture(nil, "ARTWORK", nil, 3))
    orb.face:SetSize(K.OrbFaceSize(R), K.OrbFaceSize(R))
    orb.glint = K.Glint(orb.face)
    orb.rim = box:CreateTexture(nil, "ARTWORK", nil, 4)
    orb.rim:SetTexture(Media.Tex("ring"))
    orb.rim:SetSize(R * 2 + 5, R * 2 + 5)
    orb.shine = box:CreateTexture(nil, "ARTWORK", nil, 5)
    orb.shine:SetTexture(Media.Tex("glow"))
    orb.shine:SetBlendMode("ADD")
    orb.shine:SetVertexColor(1, 1, 1, 0.75)
    orb.shine:SetSize(R + 2, R + 2)
    local GLOW = 48
    local function Dress(id)
        local skin = K.ORB_SKIN[id]
        orb.skin = skin and skin.icon and skin or nil
        local color
        if orb.skin then
            K.OrbFace(orb.face, skin)
            orb.rim:SetVertexColor(skin.rim[1], skin.rim[2], skin.rim[3])
            color = skin.glow
        else
            color = OrbFace(orb.glass).color
            orb.rim:SetVertexColor(K.ORB_RIM[1], K.ORB_RIM[2], K.ORB_RIM[3])
        end
        orb.face:SetShown(orb.skin ~= nil)
        K.HideGlint(orb.glint)
        orb.glass:SetShown(orb.skin == nil)
        orb.glow:SetVertexColor(color[1], color[2], color[3], 0.9)
        orb.glow:SetSize(GLOW, GLOW)
        orb.glow:SetAlpha(1)
        orb.color = color
    end
    -- its trail, drawn by the same parts as on the board (the free one: plain motes)
    local trailFX = ns.PegTrails.New(box, R / Game.BALL_R, 1.4)
    local PLAIN = { parts = { { "dots" } } }
    local function DressTrail(id)
        local look = ns.PegTrails.BY[id]
        state.look = look and look.parts and look or PLAIN
    end
    local you = Widgets.Text(page, 16, "white")
    you:SetPoint("TOP", box, "BOTTOM", 0, -9)
    local youCap = Widgets.LocalizedText(page, 9, "gray", "AP_WARDROBE_YOU")
    youCap:SetPoint("TOP", you, "BOTTOM", 0, -2)
    box:SetScript("OnUpdate", function(_, elapsed)
        Fit()
        local t = GetTime()
        local x, y = 75 + math.sin(t * 1.8) * 50, 52 + math.sin(t * 3.6) * 26
        for _, part in ipairs({ orb.glow, orb.glass, orb.face, orb.rim }) do
            part:ClearAllPoints()
            part:SetPoint("CENTER", box, "TOPLEFT", x, -y)
        end
        orb.shine:ClearAllPoints()
        orb.shine:SetPoint("CENTER", box, "TOPLEFT", x - R * 0.35, -y + R * 0.35)
        if orb.skin then K.OrbMotion(orb.skin, orb.face, orb.glow, K.OrbFaceSize(R), GLOW, t, orb.glint) end
        if state.look then trailFX:Step(orb, state.look, x, y, elapsed, state.look == PLAIN and K.ORB_PLAIN.color or orb.color) end
        trailFX:Update(elapsed)
        K.Gleam(barrel.gleam, state.gleam, t)
        local look = state.bucket
        if look then
            state.splashT = state.splashT - elapsed
            if state.splashT <= 0 then
                state.splashT = K.WARDROBE_SPLASH
                local c = look.catch or GOLD
                K.WARDROBE_SPARK.color = { c[1] * 0.6 + 0.4, c[2] * 0.6 + 0.4, c[3] * 0.6 + 0.4 }
                bucketFX:Burst(K.WARDROBE_SPARK, 75, 95)
                ns.PegBuckets.Splash(bucketFX, look, 75, 95)
            end
            ns.PegBuckets.Idle(bucketFX, barrel, look, 75, 94, 43, elapsed)
        end
        bucketFX:Update(elapsed)
        if state.nameTier == "shiny" then Cosmetics.Shine(you, t) end
    end)

    -- the pick: its name, its quality and price, and the button
    local dName = Widgets.Text(page, 14, "gold")
    dName:SetPoint("TOP", page, "TOP", LEFT, K.WARDROBE_PICK_Y)
    dName:SetWidth(156)
    local dTier = Widgets.Text(page, 10, "gray")
    dTier:SetPoint("TOP", dName, "BOTTOM", 0, -3)
    local dPrice = Widgets.Text(page, 12, "gold")
    dPrice:SetPoint("TOP", dTier, "BOTTOM", 0, -5)
    local act = Widgets.Button(page, 136, 22, nil, nil, 11)
    act:SetPoint("TOP", page, "TOP", LEFT, K.WARDROBE_ACT_Y)
    local status = Widgets.Text(page, 9, "gray")
    status:SetPoint("TOP", act, "BOTTOM", 0, -4)
    status:SetWidth(156)
    local back = Widgets.Button(page, 136, 22, "BACK", function() self.overlay:Show("menu") end, 11)
    back:SetPoint("TOP", page, "TOP", LEFT, K.WARDROBE_BACK_Y)

    -- the statistic worn as a title (Core/Cosmetics.lua): free, chosen from a dropdown, shown
    -- under the menu's buttons and under the name in a duel
    local statCap = Widgets.LocalizedText(page, 10, "white", "AP_WARDROBE_STAT")
    statCap:SetPoint("TOP", page, "TOP", LEFT, K.WARDROBE_STAT_Y)
    local function StatName(key)
        return key and L["STAT_NAME_" .. key:upper()] or L.AP_WARDROBE_STAT_NONE
    end
    local function SetStat(key)
        Cosmetics.EquipStat(key)
        page.refresh()
    end
    local statPick
    if C_XMLUtil and C_XMLUtil.GetTemplateInfo and C_XMLUtil.GetTemplateInfo("WowStyle1DropdownTemplate") then
        statPick = CreateFrame("DropdownButton", nil, page, "WowStyle1DropdownTemplate")
        statPick:SetWidth(136)
        statPick:SetupMenu(function(_, root)
            root:CreateRadio(L.AP_WARDROBE_STAT_NONE, function() return Cosmetics.TitleStat() == nil end, function() SetStat(nil) end)
            for _, key in ipairs(Cosmetics.STATS) do
                root:CreateRadio(StatName(key), function() return Cosmetics.TitleStat() == key end, function() SetStat(key) end)
            end
        end)
    else
        -- an older client: arrows either side, stepping through the list
        statPick = Widgets.Cycler(page, 136, function(dir)
            local list = { "none" }
            for _, key in ipairs(Cosmetics.STATS) do list[#list + 1] = key end
            local pick = Widgets.Cycle(list, Cosmetics.TitleStat() or "none", dir)
            SetStat(pick ~= "none" and pick or nil)
        end)
        statPick.label:SetFontObject(Media.Font(10, "white"))
        statPick.label:SetWidth(84)
    end
    statPick:SetPoint("TOP", statCap, "BOTTOM", 0, -3)
    statPick:HookScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L.AP_WARDROBE_STAT_TIP, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    statPick:HookScript("OnLeave", function() GameTooltip:Hide() end)

    -- your own character under the cannon's dome in place of each zone's creature (Mascot.lua)
    local model = CreateFrame("CheckButton", nil, page, "UICheckButtonTemplate")
    model:SetSize(20, 20)
    local modelText = Widgets.LocalizedText(page, 9, "white", "AP_OPT_PLAYER_MODEL")
    modelText:SetPoint("TOP", page, "TOP", LEFT + 10, K.WARDROBE_MODEL_Y - 4)
    model:SetPoint("RIGHT", modelText, "LEFT", 0, 0)
    model:SetScript("OnShow", function(b) b:SetChecked(ns.db.pegPlayerModel and true or false) end)
    model:SetScript("OnClick", function(b)
        ns.db.pegPlayerModel = b:GetChecked() and true or false
        Widgets.Click(ns.db.pegPlayerModel and "on" or "off")
    end)
    model:SetScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L.AP_OPT_PLAYER_MODEL_TIP, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    model:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- what each tab offers, as { id, tier, icon, crop, tint, name, free }
    local function Items()
        local list = {}
        if state.tab == "orb" then
            for _, o in ipairs(K.ORB_SKINS) do
                list[#list + 1] = { id = o.id, tier = o.tier, icon = o.icon and (o.tex and Media.Tex(o.tex) or ICON .. o.icon), crop = o.crop or (o.tex and K.CROP_FULL or K.CROP_ICON), tint = o.tint, name = L["AP_ORB_" .. o.id:upper()], free = o.tier == "poor" }
            end
        elseif state.tab == "bucket" then
            for _, b in ipairs(ns.PegBuckets.LIST) do
                list[#list + 1] = { id = b.id, tier = b.tier, icon = Tex(b.art .. "_front"), crop = K.CROP_BUCKET, name = L["AP_BUCKET_" .. b.id:upper()], free = b.tier == "poor" }
            end
        elseif state.tab == "trail" then
            for _, t in ipairs(ns.PegTrails.LIST) do
                list[#list + 1] = { id = t.id, tier = t.tier, icon = t.icon and ICON .. t.icon, crop = K.CROP_ICON, name = L["AP_TRAIL_" .. t.id:upper()], free = t.tier == "poor" }
            end
        else
            for _, tier in ipairs(Cosmetics.NAME_TIERS) do
                list[#list + 1] = { id = tier, tier = tier, name = L["NAME_" .. tier:upper()], free = tier == Cosmetics.NAME_START }
            end
        end
        return list
    end
    local function Worn()
        if state.tab ~= "name" then return Cosmetics.Equipped(self.id, state.tab) or K.WORN_FIRST[state.tab] end
        return Cosmetics.NameTier()
    end
    local function Owned(item)
        if state.tab ~= "name" then return Cosmetics.Owns(self.id, state.tab, item.id, item.free) end
        return Cosmetics.OwnsName(item.id)
    end

    -- the goods, a vendor's page of them: each an action-bar slot in its quality's border, its
    -- name beside it and its price (or that it is owned) under that
    local cells = {}
    local SLOT, RH, CW = K.WARDROBE_SLOT, K.WARDROBE_ROW_H, K.WARDROBE_COL_W
    local hasBorder = Widgets.HasAtlas("UI-HUD-ActionBar-IconFrame-Border")
    for i = 1, K.WARDROBE_COLS * K.WARDROBE_ROWS do
        local c = CreateFrame("Button", nil, page)
        c:SetSize(CW, RH - 4)
        local col, row = (i - 1) % K.WARDROBE_COLS, math.floor((i - 1) / K.WARDROBE_COLS)
        c:SetPoint("TOPLEFT", page, "TOP", K.WARDROBE_LIST_X + col * (CW + 6), TOP - row * RH)
        c:RegisterForClicks("LeftButtonUp")
        local hl = c:CreateTexture(nil, "HIGHLIGHT")
        hl:SetTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight")
        hl:SetBlendMode("ADD")
        hl:SetVertexColor(0.86, 0.66, 0.3, 0.5)
        hl:SetAllPoints()
        -- picked: the same light, held, and a thin gold line round the row
        c.picked = c:CreateTexture(nil, "BACKGROUND", nil, 1)
        c.picked:SetTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight")
        c.picked:SetBlendMode("ADD")
        c.picked:SetVertexColor(0.86, 0.66, 0.3, 0.35)
        c.picked:SetAllPoints()
        c.edges = Edges(c, GOLD, 1)
        local slot = CreateFrame("Frame", nil, c)
        slot:SetSize(SLOT, SLOT)
        slot:SetPoint("LEFT", 3, 0)
        Widgets.ActionArt(slot, SLOT, true)
        Widgets.ActionFilled(slot, true)
        c.slot, c.icon = slot, slot.icon
        if hasBorder then
            c.quality = slot:CreateTexture(nil, "OVERLAY", nil, 0)
            c.quality:SetAtlas("UI-HUD-ActionBar-IconFrame-Border")
            c.quality:SetPoint("TOPLEFT")
            c.quality:SetSize(SLOT * 46 / 45, SLOT)
            c.quality:SetBlendMode("ADD")
        else
            c.qualityEdges = Edges(slot, GOLD, 1)
        end
        c.worn = slot:CreateTexture(nil, "OVERLAY", nil, 2)
        c.worn:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        c.worn:SetSize(14, 14)
        c.worn:SetPoint("BOTTOMRIGHT", 3, -3)
        c.name = Widgets.Text(c, 10, "white")
        c.name:SetPoint("TOPLEFT", slot, "TOPRIGHT", 7, 1)
        c.name:SetWidth(CW - SLOT - 12)
        c.name:SetJustifyH("LEFT")
        c.price = Widgets.Text(c, 10, "gold")
        c.price:SetPoint("BOTTOMLEFT", slot, "BOTTOMRIGHT", 7, 0)
        c.price:SetJustifyH("LEFT")
        c.price:SetWidth(CW - SLOT - 12)
        c:SetScript("OnClick", function()
            if not c.item then return end
            state.pick[state.tab], state.confirm = c.item.id, nil
            page.refresh()
        end)
        c:SetScript("PostClick", function() Widgets.Click("select") end)
        cells[i] = c
    end
    -- turning the pages: the spellbook's arrows, the page count between them, or the wheel
    local function Pages() return math.max(1, math.ceil(#Items() / #cells)) end
    local function Scroll(by)
        state.page = math.max(0, math.min(Pages() - 1, (state.page or 0) + by))
        page.refresh()
    end
    page:EnableMouseWheel(true)
    page:SetScript("OnMouseWheel", function(_, d) Scroll(-d) end)
    local listMid = K.WARDROBE_LIST_X + (K.WARDROBE_COLS * (CW + 6) - 6) / 2
    local pageText = Widgets.Text(page, 10, "gray")
    pageText:SetPoint("CENTER", page, "TOP", listMid, K.WARDROBE_PAGES_Y)
    local arrows = {}
    for n, side in ipairs({ "Prev", "Next" }) do
        local b = CreateFrame("Button", nil, page)
        b:SetSize(26, 26)
        b:SetPoint("CENTER", page, "TOP", listMid + (n == 1 and -62 or 62), K.WARDROBE_PAGES_Y)
        b:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side .. "Page-Up")
        b:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side .. "Page-Down")
        b:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. side .. "Page-Disabled")
        b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        b:SetScript("OnClick", function() Scroll(n == 1 and -1 or 1) end)
        b:SetScript("PostClick", function() Widgets.Click("select") end)
        arrows[n] = b
    end
    page.Scroll = Scroll
    local hint = Widgets.LocalizedText(page, 9, "gray", "AP_WARDROBE_LOOKS")
    hint:SetPoint("CENTER", page, "TOP", listMid, K.WARDROBE_PAGES_Y - 21)

    local function Pick(items)
        local id = state.pick[state.tab] or Worn()
        for _, item in ipairs(items) do if item.id == id then return item end end
        return items[1]
    end

    act:SetScript("OnClick", function()
        local item = Pick(Items())
        local key = state.tab .. ":" .. item.id
        local price = Cosmetics.PRICE[item.tier]
        if not Owned(item) then
            if state.confirm ~= key then state.confirm = key; page.refresh() return end
            local bought = state.tab ~= "name" and Cosmetics.Buy(self.id, state.tab, item.id, price) or
                state.tab == "name" and Cosmetics.Buy("all", "name", item.id, price)
            state.confirm = nil
            if not bought then page.refresh() return end
            ns.EndScreen.Sound("land")
        end
        if state.tab ~= "name" then Cosmetics.Equip(self.id, state.tab, item.id) else
            Cosmetics.EquipName(item.id)
            if ns.Guild.SendName then ns.Guild.SendName() end
        end
        if ns.Window.UpdateSidebar then ns.Window:UpdateSidebar() end
        page.refresh()
    end)

    -- opened afresh from the menu: back to what is worn, on the page it is on
    function page.reset()
        state.tab, state.pick, state.confirm, state.page = "orb", {}, nil, nil
    end

    page.refresh = function()
        local cogs = Cosmetics.Cogs()
        wallet:SetText(K.CogIcon(16) .. " " .. ns.FormatNumber(cogs))
        walletHover.Set(cogs)
        for key, b in pairs(tabs) do
            local on = key == state.tab
            b.sel:SetShown(on)
            b.icon:SetDesaturated(not on)
            b.icon:SetAlpha(on and 1 or 0.75)
        end
        local items, worn = Items(), Worn()
        local pick = Pick(items)
        -- a fresh tab opens on the page its pick is on
        if not state.page then
            state.page = 0
            for i, item in ipairs(items) do if item == pick then state.page = math.floor((i - 1) / #cells) end end
        end
        state.page = math.min(state.page, Pages() - 1)
        local first = state.page * #cells
        arrows[1]:SetEnabled(state.page > 0)
        arrows[2]:SetEnabled(state.page < Pages() - 1)
        pageText:SetText(L.AP_WARDROBE_PAGE:format(state.page + 1, Pages()))
        for i, c in ipairs(cells) do
            local item = items[first + i]
            c.item = item
            c:SetShown(item ~= nil)
            if item then
                local rgb = Cosmetics.RGB[item.tier]
                local owned = Owned(item)
                if state.tab ~= "name" then
                    c.icon:Show()
                    if item.icon then
                        c.icon:SetTexture(item.icon)
                        local tint = item.tint or K.WHITE
                        c.icon:SetVertexColor(tint[1], tint[2], tint[3])
                        c.icon:SetTexCoord(item.crop[1], item.crop[2], item.crop[3], item.crop[4])
                    else
                        OrbFace(c.icon)
                        c.icon:SetTexCoord(0, 1, 0, 1)
                    end
                else
                    c.icon:Hide()      -- a name colour has no icon: its slot in its colour's border
                end
                c.name:SetText(item.name)
                c.name:SetTextColor(rgb[1], rgb[2], rgb[3])
                if c.quality then c.quality:SetVertexColor(rgb[1], rgb[2], rgb[3]) end
                for _, e in ipairs(c.qualityEdges or {}) do e:SetColorTexture(rgb[1], rgb[2], rgb[3], 1) end
                local price = Cosmetics.PRICE[item.tier]
                if item.id == worn then
                    c.price:SetText(L.AP_WARDROBE_WORN)
                    c.price:SetTextColor(0.4, 0.9, 0.4)
                elseif owned then
                    c.price:SetText(L.AP_WARDROBE_OWNED)
                    c.price:SetTextColor(0.6, 0.6, 0.6)
                else
                    c.price:SetText(K.CogIcon(11) .. " " .. ns.FormatNumber(price))
                    if cogs < price then c.price:SetTextColor(1, 0.3, 0.25) else c.price:SetTextColor(1, 0.82, 0) end
                end
                c.worn:SetShown(item.id == worn)
                c.picked:SetShown(item == pick)
                for _, e in ipairs(c.edges) do e:SetShown(item == pick) end
            end
        end

        -- the board and the name wear the pick (or what is worn)
        Dress(state.pick.orb or Cosmetics.Equipped(self.id, "orb") or "master")
        DressTrail(state.pick.trail or Cosmetics.Equipped(self.id, "trail") or "master")
        DressBucket(state.pick.bucket or Cosmetics.Equipped(self.id, "bucket") or "oak")
        state.nameTier = state.pick.name or Cosmetics.NameTier()
        Cosmetics.Unshine(you)
        you:SetText(UnitName("player") or "")
        local nrgb = Cosmetics.RGB[state.nameTier]
        you:SetTextColor(nrgb[1], nrgb[2], nrgb[3])

        -- the pick's details and its button
        local rgb, price = Cosmetics.RGB[pick.tier], Cosmetics.PRICE[pick.tier]
        dName:SetText(pick.name)
        dName:SetTextColor(rgb[1], rgb[2], rgb[3])
        dTier:SetText(L["QUALITY_" .. pick.tier:upper()])
        local owned = Owned(pick)
        dPrice:SetText(pick.free and L.AP_WARDROBE_FREE or owned and L.AP_WARDROBE_OWNED or
            K.CogIcon(13) .. " " .. ns.FormatNumber(price))
        if not owned and cogs < price then dPrice:SetTextColor(1, 0.3, 0.25) elseif owned then dPrice:SetTextColor(0.6, 0.6, 0.6) else dPrice:SetTextColor(1, 0.82, 0) end
        local key = state.tab .. ":" .. pick.id
        status:SetText("")
        if pick.id == worn then
            act:SetText(L.AP_WARDROBE_WORN)
            act:Disable()
        elseif owned then
            act:SetText(L.AP_WARDROBE_WEAR)
            act:Enable()
        elseif cogs < price then
            act:SetText(L.AP_WARDROBE_BUY:format(ns.FormatNumber(price)))
            act:Disable()
            status:SetText(L.AP_WARDROBE_NEED:format(ns.FormatNumber(price - cogs)))
        elseif state.confirm == key then
            act:SetText(L.AP_WARDROBE_CONFIRM:format(ns.FormatNumber(price)))
            act:Enable()
            status:SetText(L.AP_WARDROBE_LEAVES:format(ns.FormatNumber(cogs - price)))
        else
            act:SetText(L.AP_WARDROBE_BUY:format(ns.FormatNumber(price)))
            act:Enable()
        end
        if statPick.GenerateMenu then statPick:GenerateMenu() else statPick.label:SetText(StatName(Cosmetics.TitleStat())) end
    end
end

-- A card's sparks by rarity: barely any at rare, a few at epic, legendary's shower.
K.CARD_SPARKS = {
    rare      = { n = 4, speed = 0.4,  size = 11, alpha = 0.9, color = { 0.3, 0.6, 1 } },
    epic      = { n = 7, speed = 0.5,  size = 13, alpha = 1,   color = { 0.8, 0.4, 1 } },
    legendary = { n = 9, speed = 0.6,  size = 15, alpha = 1,   color = { 1, 0.6, 0.15 } },
}
-- the buff page's cards, from its top (the title and its line above)
-- the buff page's board (the menus' marble) under the page's top, and what stands on it: the
-- cards' tops, a card's width and the step between cards, the counter along the foot
K.BUFF_BOARD_TOP, K.BUFF_BOARD_W, K.BUFF_BOARD_H = -36, 424, 422
K.BUFF_CARDS_Y = K.BUFF_BOARD_TOP - 82
K.CARD_W, K.CARD_STEP = 128, 136
K.COUNTER_H, K.COUNTER_IN = 72, 12
K.WARE, K.WARE_GAP = 32, 8
-- a buff card's bands, top to bottom: icon, name and its type line; a rule; the trigger; a
-- rule; the effect, each under the one before; and at the foot, over a rule of its own, any limit
K.CARD_ROWS = { name = -48, type = 2, gap = 5, foot = 8 }
K.CARD_RULE = { 0.55, 0.43, 0.2, 0.7 }
-- a buff card's plate, faintly in its rarity's hue: the tooltip's dark blue, turned
K.CARD_PLATES = {
    common    = { 0.09, 0.09, 0.11 },
    uncommon  = { 0.05, 0.12, 0.07 },
    rare      = { 0.05, 0.09, 0.18 },
    epic      = { 0.11, 0.06, 0.17 },
    legendary = { 0.15, 0.09, 0.04 },
}

-- After a board: three buffs, one to take for the rest of the run. Each card an
-- item tooltip, its name in its rarity's colour; rare and up
-- throw off sparks of that colour, more the rarer. One reroll a run, or skip
-- the pick. A run holds a few buffs: orbs buy more slots, and with every slot
-- full a new buff takes the place of one held.
function Module:CreateBuffsPage()
    local page = self.overlay:AddPage("buffs")
    page.fadeIn = 0.055
    -- the menus' board under it all: the heading over its trim and the board just cleared, which
    -- stay put; the cards; a line saying what a click does now; the counter along the foot
    local board = Widgets.MenuBack(page)
    board.Fit(K.BUFF_BOARD_TOP, K.BUFF_BOARD_TOP - K.BUFF_BOARD_H, K.BUFF_BOARD_W)
    Widgets.MenuHeading(board, "AP_CHOOSE_BUFF", -18)
    local sub = Widgets.Text(board, 12, "white")
    sub:SetTextColor(0.62, 0.58, 0.5)
    sub:SetPoint("TOP", board, "TOP", 0, -58)
    local hint = Widgets.Text(page, 11, "white")
    hint:SetPoint("BOTTOM", board, "BOTTOM", 0, K.COUNTER_H + 14)
    local cards = {}
    for i = 1, Game.BUFF_CHOICES_MAX do
        -- a click only marks the card (again unmarks it): Confirm takes it, so a hasty click
        -- leaves time to sell, buy pegs or a slot first. With every slot full, a held buff
        -- clicked in the tray is the one it replaces instead.
        local card = Card(page, 134, 170, nil, nil, nil, nil, function(b)
            if not b.key or page.swapping then return end
            self.pendingBuff = (self.pendingBuff ~= b.key) and b.key or nil
            page.refresh()
        end, true)
        -- under the name, its type line (rarity and school); then the three bands of its text,
        -- a thin rule between each: trigger, effect, and any limit along the foot
        card.line:Hide()
        card.trig = Widgets.Text(card, 10, "white")
        card.lim = Widgets.Text(card, 10, "white")
        card.rules = {}
        for k = 1, 3 do
            local t = card:CreateTexture(nil, "ARTWORK")
            t:SetColorTexture(K.CARD_RULE[1], K.CARD_RULE[2], K.CARD_RULE[3], K.CARD_RULE[4])
            t:SetHeight(1)
            t:Hide()
            card.rules[k] = t
        end
        -- an Enchanted offer: its enchantment along the card's foot, in its colour
        card.ench = Widgets.Text(card, 11, "white")
        card.ench:SetPoint("BOTTOM", card, "BOTTOM", 0, 8)
        -- its type line under the name; what it upgrades at the foot (above the enchantment, if any)
        card.school = Widgets.Text(card, 10, "white")
        card.school:SetJustifyH("CENTER")
        card.school:SetPoint("TOP", card.name, "BOTTOM", 0, -K.CARD_ROWS.type)
        card.upLine = Widgets.Text(card, 10, "white")
        card.upLine:SetJustifyH("CENTER")
        card.upLine:SetText("|cffffd100" .. L.AP_UPGRADES .. "|r")
        local R = K.CARD_ROWS
        for _, fs in ipairs({ card.name, card.trig, card.desc, card.lim }) do
            fs:ClearAllPoints()
            fs:SetJustifyH("CENTER")
        end
        card.name:SetPoint("TOP", card, "TOP", 0, R.name)
        card.rules[1]:SetPoint("TOP", card.school, "BOTTOM", 0, -R.gap)
        card.trig:SetPoint("TOP", card.rules[1], "BOTTOM", 0, -R.gap)
        card.rules[2]:SetPoint("TOP", card.trig, "BOTTOM", 0, -R.gap)
        card.desc:SetPoint("TOP", card.rules[2], "BOTTOM", 0, -R.gap)
        card.rules[3]:SetPoint("BOTTOM", card.lim, "TOP", 0, R.gap)
        -- sparks rising along its edges, in its rarity's colour
        card.sparks = {}
        for k = 1, 9 do
            local t = card:CreateTexture(nil, "OVERLAY", nil, 3)
            t:SetTexture(Media.Tex("spark"))
            t:SetBlendMode("ADD")
            t:Hide()
            card.sparks[k] = { tex = t, phase = k / 9, x = math.random() }
        end
        -- an Enchanted offer: a soft glow hugging its border, breathing in the enchantment's colour
        card.aura = card:CreateTexture(nil, "BACKGROUND", nil, -8)
        card.aura:SetTexture(Media.Tex("glow"))
        card.aura:SetBlendMode("ADD")
        card.aura:SetPoint("TOPLEFT", -14, 14)
        card.aura:SetPoint("BOTTOMRIGHT", 14, -14)
        card.aura:Hide()
        -- an Upgrade taken: a gold bloom over the card as it goes
        card.flash = card:CreateTexture(nil, "OVERLAY", nil, 6)
        card.flash:SetTexture(Media.Tex("glow"))
        card.flash:SetBlendMode("ADD")
        card.flash:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
        card.flash:SetPoint("TOPLEFT", -10, 10)
        card.flash:SetPoint("BOTTOMRIGHT", 10, -10)
        card.flash:SetAlpha(0)
        card.pulse = math.random() * 6
        card:SetScript("OnUpdate", function(f, dt)
            f.pulse = f.pulse + dt * 2.2
            if f.aura:IsShown() then f.aura:SetAlpha(0.45 + 0.15 * math.sin(f.pulse)) end
            local fx = f.sparkFx
            if not fx then return end
            local w, h = f:GetWidth(), f:GetHeight()
            for k = 1, fx.n do
                local s = f.sparks[k]
                s.phase = s.phase + dt * fx.speed
                if s.phase >= 1 then s.phase = s.phase - 1; s.x = math.random() end
                local p = s.phase
                -- up the left or right edge, a little wavering
                local side = (s.x < 0.5) and (2 + s.x * 16) or (w - 2 - (s.x - 0.5) * 16)
                s.tex:ClearAllPoints()
                s.tex:SetPoint("CENTER", f, "BOTTOMLEFT", side + math.sin(p * 9 + s.x * 20) * 3, 4 + p * (h - 8))
                local size = fx.size * (1 - 0.5 * p)
                s.tex:SetSize(size, size)
                s.tex:SetAlpha(math.sin(p * math.pi) * fx.alpha)
            end
        end)
        -- hovering a card lists what its keywords mean
        card:HookScript("OnEnter", function(f)
            if f.key then self:LinkHighlight(f.key) end
            local ench = f.key and self.game.offerEnch and self.game.offerEnch[f.key]
            if not f.key or (not ench and not L["AP_B_" .. f.key:upper() .. "_DESC"]:find("{")) then return end
            GameTooltip:SetOwner(f, "ANCHOR_BOTTOM")
            if ench then
                local ec = ENCHANT_COLORS[ench] or GOLD
                GameTooltip:AddLine(L["AP_ENCH_" .. ench:upper()], ec[1], ec[2], ec[3])
                GameTooltip:AddLine(EnchantTip(ench, self.game), 1, 1, 1, true)
            end
            KeywordTip(f.key, self.game)
            if GameTooltip:NumLines() > 0 then GameTooltip:Show() else GameTooltip:Hide() end
        end)
        card:HookScript("OnLeave", function() GameTooltip:Hide(); self:LinkHighlight(nil) end)
        cards[i] = card
    end
    -- orbs spent here drop out of the medal as a little red "-N" (see Spent, below)
    local Spent
    -- the small red buttons (reroll, buy a slot): an icon in gold, lit white under the mouse,
    -- grey when it can't be afforded; the price in a plain tooltip
    local function IconButton(onClick, w, h)
        local b = Widgets.Button(page, w or 30, h or 26, nil, onClick)
        b.glyphs = {}
        b.Paint = function(f)
            local on = f:IsEnabled()
            local c = not on and { 0.5, 0.5, 0.5 } or f:IsMouseOver() and { 1, 1, 1 } or GOLD
            for _, t in ipairs(f.glyphs) do
                t:SetVertexColor(c[1], c[2], c[3])
                t:SetDesaturated(not on)
            end
        end
        b:HookScript("OnEnter", function(f) f:Paint() end)
        b:HookScript("OnLeave", function(f) f:Paint(); GameTooltip:Hide() end)
        return b
    end
    local function CostTip(f, title, cost, free)
        GameTooltip:SetOwner(f, "ANCHOR_TOP")
        GameTooltip:AddLine(title, 1, 0.82, 0)
        if free then
            GameTooltip:AddLine(L.AP_COST_FREE, 0.3, 1, 0.3)
        elseif cost then
            local poor = self.game.orbs <= cost
            GameTooltip:AddLine(L.AP_COST_ORBS:format(cost), 1, poor and 0.25 or 1, poor and 0.2 or 1)
        else
            GameTooltip:AddLine(L.AP_REROLL_NONE, 0.6, 0.6, 0.6)
        end
        GameTooltip:Show()
    end
    -- Reroll: two arrows chasing round, what the next costs beside them
    local reroll = IconButton(function()
        self.pendingBuff = nil
        local before = self.game.orbs
        self.game:Reroll()
        Spent(before - self.game.orbs)
    end, 54, 26)
    local arrows = reroll:CreateTexture(nil, "OVERLAY")
    arrows:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    arrows:SetSize(16, 16)
    arrows:SetPoint("LEFT", 6, 0)
    reroll.glyphs[1] = arrows
    reroll.cost = reroll:CreateFontString(nil, "OVERLAY")
    reroll.cost:SetFont(Friz(), 11, "OUTLINE")
    reroll.cost:SetPoint("LEFT", arrows, "RIGHT", 3, 0)
    reroll.orb = Round(reroll:CreateTexture(nil, "OVERLAY"))
    reroll.orb:SetSize(9, 9)
    reroll.orb:SetPoint("LEFT", reroll.cost, "RIGHT", 1, 0)
    reroll:HookScript("OnEnter", function(f)
        local g = self.game
        CostTip(f, L.AP_REROLL, g:RerollCost(), (g.rerolls or 0) > 0)
    end)
    -- Take the marked card (Replace or Upgrade, as it will), or Skip the pick: two buttons, so
    -- neither changes what it does under the mouse
    local take = Widgets.Button(page, 96, 26, nil, function()
        local key = self.pendingBuff
        if page.swapping or not key then return end
        local drop = self.game:NeedsReplace(key) and self.pendingDrop
        if self.game:NeedsReplace(key) and not drop then return end
        page.swapFrom = self.game:UpgradeOf(key) and key or nil
        if self.game:ChooseBuff(key, drop or nil) then
            self.pendingBuff, self.pendingDrop = nil, nil
            page.swapFrom = nil
            if not page.swapping then Sound("buff_" .. (Game.BUFF_BY_KEY[key].rarity or "common")) end
            -- a Devil Deal keeps the page up for its second pick (an Upgrade's fresh three come in by Swap)
            if self.game.state ~= "BUFF" then self.overlay:Hide() elseif not page.swapping then page.refresh() end
            self:UpdateHud()
            self:RefreshTray()
        end
    end)
    local skip = Widgets.Button(page, 68, 26, "AP_SKIP", function()
        if page.swapping then return end
        if self.game:SkipBuff() then
            self.pendingBuff, self.pendingDrop = nil, nil
            self.overlay:Hide()
            self:RefreshTray()
            self:UpdateHud()
        end
    end)
    -- one more buff slot: a plus, standing over the tray's next locked slot
    local buy = IconButton(function()
        local before = self.game.orbs
        if self.game:BuySlot() then
            Spent(before - self.game.orbs)
            self:UpdateHud()
            page.refresh()
        end
    end, 22, 20)
    for i = 1, 2 do
        local bar = buy:CreateTexture(nil, "OVERLAY")
        bar:SetColorTexture(1, 1, 1, 1)
        if i == 1 then bar:SetSize(9, 2) else bar:SetSize(2, 9) end
        bar:SetPoint("CENTER")
        buy.glyphs[i] = bar
    end
    buy:HookScript("OnEnter", function(f) CostTip(f, L.AP_BUYSLOT_TIP_TITLE, self.game:SlotCost()) end)
    -- every slot full: a soft gold glow breathes round the plus, pointing the way to more room
    local buyGlow = buy:CreateTexture(nil, "BACKGROUND", nil, -8)
    buyGlow:SetTexture(Media.Tex("glow"))
    buyGlow:SetBlendMode("ADD")
    buyGlow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    buyGlow:SetSize(48, 44)
    buyGlow:SetPoint("CENTER")
    buyGlow:SetAlpha(0)
    local buyPulse = buyGlow:CreateAnimationGroup()
    buyPulse:SetLooping("BOUNCE")
    local fade = buyPulse:CreateAnimation("Alpha")
    fade:SetFromAlpha(0.1)
    fade:SetToAlpha(0.55)
    fade:SetDuration(0.9)
    fade:SetSmoothing("IN_OUT")
    -- the counter along the board's foot, a merchant's: Trade Goods and the bag at the left over
    -- the wares, the orbs at the right over Reroll, Skip and Take
    local counter = CreateFrame("Frame", nil, page)
    counter:SetFrameLevel(page:GetFrameLevel())
    counter:SetPoint("BOTTOMLEFT", board, "BOTTOMLEFT", K.COUNTER_IN, 10)
    counter:SetPoint("BOTTOMRIGHT", board, "BOTTOMRIGHT", -K.COUNTER_IN, 10)
    counter:SetHeight(K.COUNTER_H)
    Widgets.BarPlate(counter)
    local IN = 10
    -- Trade Goods: the peg shop's wares, bought for orbs without using the pick
    local shopLabel = Widgets.Text(counter, 12, "gold")
    shopLabel:SetText(L.AP_SHOP)
    shopLabel:SetPoint("TOPLEFT", counter, "TOPLEFT", IN, -9)
    -- each ware a round slot, the Wardrobe's tab: its enhanced peg's icon cut round in a dark rim,
    -- the gold ring under the mouse; how many it holds at the corner, its price under it
    local WARE = K.WARE
    local navSel = Widgets.HasAtlas("transmog-nav-slot-selected")
    local wares = {}
    for i = 1, Game.SHOP_SLOTS do
        local b = CreateFrame("Button", nil, page)
        b:SetSize(WARE, WARE)
        b:RegisterForClicks("LeftButtonUp")
        local back = b:CreateTexture(nil, "BACKGROUND")
        back:SetTexture(Media.Tex("dot"))
        back:SetVertexColor(0, 0, 0, 0.85)
        back:SetPoint("CENTER")
        back:SetSize(WARE + 4, WARE + 4)
        b.icon = Round(b:CreateTexture(nil, "ARTWORK"))
        b.icon:SetPoint("CENTER")
        b.icon:SetSize(WARE - 6, WARE - 6)
        -- the rim in the ware's tier colour
        local rim = b:CreateTexture(nil, "OVERLAY", nil, 1)
        rim:SetTexture(Media.Tex("ring"))
        rim:SetVertexColor(0.3, 0.26, 0.2)
        rim:SetPoint("CENTER")
        rim:SetSize(WARE, WARE)
        b.rim = rim
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetPoint("CENTER")
        if navSel then
            hl:SetAtlas("transmog-nav-slot-selected")
            hl:SetSize(WARE * 45 / 35, WARE * 47 / 35)
        else
            hl:SetTexture(Media.Tex("ring"))
            hl:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
            hl:SetSize(WARE + 4, WARE + 4)
        end
        hl:SetBlendMode("ADD")
        hl:SetAlpha(0.45)
        b.count = b:CreateFontString(nil, "OVERLAY", nil, 3)
        K.CornerCount(b.count, 12)
        b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, -1)
        b:SetScript("OnClick", function()
            local before = self.game.orbs
            if self.game:BuyPeg(i) then
                ns.Cosmetics.Count("bought")
                Spent(before - self.game.orbs)
                Sound("coin")
                self:UpdateHud()
                page.refresh()
            end
        end)
        b:SetScript("OnEnter", function(f)
            local w = self.game.shop and self.game.shop[i]
            if w then self:WareTip(f, w.kind, w.tier); self:LinkHighlight(nil, w.kind) end
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide(); self:LinkHighlight(nil) end)
        b:SetPoint("TOPLEFT", counter, "TOPLEFT", IN + (i - 1) * (WARE + K.WARE_GAP), -26)
        -- the price under it, an orb after the number (or Sold)
        b.price = b:CreateFontString(nil, "OVERLAY")
        b.price:SetFont(Friz(), 10, "OUTLINE")
        b.price:SetPoint("TOP", b, "BOTTOM", -4, -2)
        b.orb = Round(b:CreateTexture(nil, "OVERLAY"))
        b.orb:SetSize(9, 9)
        b.orb:SetPoint("LEFT", b.price, "RIGHT", 1, 0)
        wares[i] = b
    end
    -- the orbs left, a merchant's money at the counter's top right: the number, an orb after it
    local medal = CreateFrame("Frame", nil, page)
    medal:SetSize(72, 16)
    medal:SetPoint("TOPRIGHT", counter, "TOPRIGHT", -IN, -8)
    local mOrb = Round(medal:CreateTexture(nil, "ARTWORK"))
    mOrb:SetSize(14, 14)
    mOrb:SetPoint("RIGHT")
    local mText = medal:CreateFontString(nil, "OVERLAY")
    mText:SetFont(Friz(), 14, "OUTLINE")
    mText:SetTextColor(0.85, 0.9, 1)
    mText:SetJustifyH("RIGHT")
    mText:SetPoint("RIGHT", mOrb, "LEFT", -3, 0)
    medal:EnableMouse(true)
    medal:SetScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(L.AP_ORBS:format(self.game.orbs), 0.75, 0.92, 1)
        GameTooltip:Show()
    end)
    medal:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- (for the toys: Fidget.lua)
    page.toys = { reroll = reroll, arrows = arrows, cards = cards, medal = medal, medalArt = { mOrb } }
    -- along the counter's foot: Take in the middle, Reroll beside it, Skip at the far right
    take:SetPoint("BOTTOM", counter, "BOTTOM", 0, 17)
    reroll:SetPoint("LEFT", take, "RIGHT", 6, 0)
    skip:SetPoint("BOTTOMRIGHT", counter, "BOTTOMRIGHT", -IN, 17)
    -- beside the Trade Goods label: the backpack the wares go into, an icon in a thin bronze
    -- edge, small, with its count after it; its tooltip the board bag's, a click its menu
    local bag = CreateFrame("Button", nil, page)
    bag:SetSize(16, 16)
    bag:RegisterForClicks("LeftButtonUp")
    bag.face = bag:CreateTexture(nil, "ARTWORK")
    bag.face:SetTexture(ICON .. "INV_Misc_Bag_08")
    bag.face:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    bag.face:SetAllPoints()
    local bEdge = bag:CreateTexture(nil, "BACKGROUND")
    bEdge:SetColorTexture(0.3, 0.26, 0.2, 1)
    bEdge:SetPoint("TOPLEFT", -1, 1)
    bEdge:SetPoint("BOTTOMRIGHT", 1, -1)
    local bHl = bag:CreateTexture(nil, "HIGHLIGHT")
    bHl:SetAllPoints()
    bHl:SetColorTexture(1, 1, 1, 0.18)
    bag.text = bag:CreateFontString(nil, "OVERLAY")
    bag.text:SetFont(Friz(), 10, "OUTLINE")
    bag.text:SetTextColor(0.85, 0.9, 1)
    bag.text:SetPoint("LEFT", bag, "RIGHT", 3, 0)
    bag:SetScript("OnEnter", function(f) self:BagTip(f, "ANCHOR_TOP") end)
    bag:SetScript("OnLeave", function() GameTooltip:Hide() end)
    bag:SetScript("OnClick", function(f) self:ToggleBagMenu(f) end)
    bag:SetPoint("LEFT", shopLabel, "RIGHT", 8, 0)
    -- a spend: "-N" in red rises off the orbs and fades
    local floats = {}
    local FLOAT_TIME, FLOAT_RISE = 0.9, 18
    Spent = function(n)
        if not n or n <= 0 then return end
        local f
        for _, x in ipairs(floats) do if not x:IsShown() then f = x; break end end
        if not f then
            f = medal:CreateFontString(nil, "OVERLAY")
            f:SetFont(Friz(), 15, "THICKOUTLINE")
            f:SetTextColor(1, 0.27, 0.2)
            floats[#floats + 1] = f
        end
        f:SetText("-" .. n)
        f.t = 0
        f:ClearAllPoints()
        f:SetPoint("BOTTOMRIGHT", medal, "TOPRIGHT", -14, 0)
        f:SetAlpha(1)
        f:Show()
    end
    medal:SetScript("OnUpdate", function(_, dt)
        for _, f in ipairs(floats) do
            if f:IsShown() then
                f.t = f.t + dt
                local p = f.t / FLOAT_TIME
                if p >= 1 then
                    f:Hide()
                else
                    -- eases out as it rises; holds full for a beat, then fades
                    f:SetPoint("BOTTOMRIGHT", medal, "TOPRIGHT", -14, FLOAT_RISE * (1 - (1 - p) * (1 - p)))
                    f:SetAlpha(p < 0.35 and 1 or 1 - (p - 0.35) / 0.65)
                end
            end
        end
    end)
    page:HookScript("OnHide", function()
        for _, f in ipairs(floats) do f:Hide() end
        if page.swapping then page.swapper:SetScript("OnUpdate", nil); page.swapping = nil end
        for _, c in ipairs(cards) do c.flash:SetAlpha(0) end
        buy:Hide()
        self.upgradeHold = nil
        self:LinkHighlight(nil)
    end)
    -- an upgrade's glitter: a dense drift of fine gold and silver flecks rising all across
    -- the frame, each twinkling as it goes (laid over a card's rarity sparks)
    local function Glitter(host, n)
        local gl = CreateFrame("Frame", nil, host)
        gl:SetAllPoints()
        gl:SetFrameLevel(host:GetFrameLevel() + 3)
        local flecks = {}
        for k = 1, n do
            local t = gl:CreateTexture(nil, "OVERLAY")
            t:SetTexture(Media.Tex("spark"))
            t:SetBlendMode("ADD")
            if k % 2 == 0 then t:SetVertexColor(1, 0.85, 0.45) else t:SetVertexColor(0.85, 0.88, 0.95) end
            flecks[k] = { tex = t, phase = k / n, x = math.random(), tw = math.random() * 6 }
        end
        gl:SetScript("OnUpdate", function(f, dt)
            local w, h = f:GetSize()
            for _, s in ipairs(flecks) do
                s.phase = s.phase + dt * 0.3
                if s.phase >= 1 then s.phase = s.phase - 1; s.x = math.random() end
                s.tw = s.tw + dt * 9
                local p = s.phase
                s.tex:ClearAllPoints()
                s.tex:SetPoint("CENTER", f, "BOTTOMLEFT", 4 + s.x * (w - 8) + math.sin(p * 7 + s.x * 20) * 2, 2 + p * (h - 4))
                local size = 4 + 2 * math.abs(math.sin(s.tw))
                s.tex:SetSize(size, size)
                s.tex:SetAlpha(math.sin(p * math.pi) * (0.35 + 0.6 * math.abs(math.sin(s.tw))))
            end
        end)
        return gl
    end
    local takeGlitter
    page.refresh = function(data)
        local g = self.game
        local offer = (data and data.choices) or g.offer or {}
        -- a pick waiting to replace something only stands while it is still on offer
        local pending
        for _, k in ipairs(offer) do if k == self.pendingBuff then pending = k end end
        self.pendingBuff = pending
        local replacing = pending and g:NeedsReplace(pending)
        -- the held buff marked to make way only stands while a replace is waiting on it
        if not replacing or not self.pendingDrop or g:Rank(self.pendingDrop) == 0 then self.pendingDrop = nil end
        local drop = self.pendingDrop
        -- a marked upgrade swaps out the buff it improves, free
        local upPick = pending and not replacing and g:UpgradeOf(pending)
        self.upgradeHold = upPick or nil
        self:LinkHighlight(nil)
        -- the heading and the board cleared stay put; the line over the counter says what a click
        -- does now, in gold when it is news
        sub:SetText(L.AP_BUFF_SUB:format(g.level, Game.MAX_BOARDS))
        local tip, news
        if upPick then
            tip, news = L.AP_BUFF_FREE_UPGRADE, true
        elseif drop then
            tip = Plurals(L.AP_BUFF_REPLACE_CONFIRM:format(L["AP_B_" .. drop:upper()], g:SellValue(drop)))
        elseif replacing then
            tip = L.AP_BUFF_REPLACE
        elseif pending then
            local col = RarityColor(Game.BUFF_BY_KEY[pending].rarity)
            local name = L["AP_B_" .. pending:upper()]
            if Game.BUFF_BY_KEY[pending].rarity ~= "common" then
                name = ("|cff%02x%02x%02x%s|r"):format(col[1] * 255, col[2] * 255, col[3] * 255, name)
            end
            tip = L.AP_BUFF_TAKE:format(name)
        elseif g.upgraded then
            tip, news = L.AP_BUFF_UPGRADED, true
        else
            tip = L.AP_BUFF_PICK
        end
        hint:SetText(tip)
        if news then hint:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
        elseif pending then hint:SetTextColor(1, 1, 1)
        else hint:SetTextColor(0.62, 0.58, 0.5) end
        -- (taller with an Enchanted offer: its enchantment has its own row at the foot)
        local enchanted = false
        for _, k in ipairs(offer) do if g.offerEnch and g.offerEnch[k] then enchanted = true end end
        -- (and with an Upgrade, for its line under the school's)
        local upgrade = false
        for _, k in ipairs(offer) do if g:UpgradeOf(k) then upgrade = true end end
        local cw, ch, gap = K.CARD_W, (enchanted and 228 or 214) + (upgrade and 12 or 0), K.CARD_STEP
        -- an Upgrade's fresh three keep the cards' size, so nothing on the page shifts between them
        if g.upgraded and page.heldCh then ch = math.max(ch, page.heldCh) end
        page.heldCh = ch
        for i, card in ipairs(cards) do
            card:SetSize(cw, ch)
            card.name:SetWidth(cw - 10)
            for _, fs in ipairs({ card.trig, card.desc, card.lim }) do fs:SetWidth(cw - 14) end
            card:ClearAllPoints()
            card:SetPoint("TOP", page, "TOP", (i - (#offer + 1) / 2) * gap, K.BUFF_CARDS_Y)
            local key = offer[i]
            card.key = key
            local fx = key and K.CARD_SPARKS[Game.BUFF_BY_KEY[key].rarity]
            card.sparkFx = fx
            for k, s in ipairs(card.sparks) do
                s.tex:SetShown(fx ~= nil and k <= fx.n)
                if fx then s.tex:SetVertexColor(fx.color[1], fx.color[2], fx.color[3]) end
            end
            card:SetShown(key ~= nil)
            if key then
                local name = "AP_B_" .. key:upper()
                local def = Game.BUFF_BY_KEY[key]
                local col = RarityColor(def.rarity)
                local plate = K.CARD_PLATES[def.rarity] or K.CARD_PLATES.common
                card.border.plate:SetColorTexture(plate[1], plate[2], plate[3], 0.94)
                card.icon:SetTexture(BuffTex(key))
                card.name:SetText(K.RarityName(L[name], def.rarity))
                if def.rarity == "common" then card.name:SetTextColor(1, 1, 1)
                else card.name:SetTextColor(col[1], col[2], col[3]) end
                local trig, body, lim = BuffParts(key)
                card.trig:SetText(trig); card.desc:SetText(body); card.lim:SetText(lim)
                local ench = g.offerEnch and g.offerEnch[key]
                if ench then
                    local ec = ENCHANT_COLORS[ench] or GOLD
                    card.ench:SetText(L["AP_ENCH_" .. ench:upper()] .. ": " .. EnchantTip(ench, g))
                    card.ench:SetTextColor(ec[1], ec[2], ec[3])
                end
                card.ench:SetShown(ench ~= nil)
                local school, up = Game.SCHOOL[key], g:UpgradeOf(key)
                local tag = L["AP_RARITY_" .. def.rarity:upper()]
                if school then tag = L.AP_CARD_TYPE:format(tag, L["AP_SCHOOL_" .. school:upper()]) end
                card.school:SetText(tag)
                card.school:SetTextColor(0.62, 0.62, 0.62)
                card.school:SetWidth(cw - 14)
                card.school:Show()
                -- the limit rides the foot, above the Upgrade and enchantment lines when they show
                card.lim:ClearAllPoints()
                card.lim:SetPoint("BOTTOM", card, "BOTTOM", 0, K.CARD_ROWS.foot + (ench and 16 or 0) + (up and 12 or 0))
                for k, t in ipairs(card.rules) do
                    t:SetWidth(cw - 26)
                    t:SetShown((k < 3 and trig ~= "") or (k == 3 and lim ~= ""))
                end
                card.upLine:SetWidth(cw - 14)
                card.upLine:ClearAllPoints()
                card.upLine:SetPoint("BOTTOM", card, "BOTTOM", 0, ench and 24 or 8)
                card.upLine:SetShown(up ~= nil)
                if up and not card.upGlitter then card.upGlitter = Glitter(card, 22) end
                if card.upGlitter then card.upGlitter:SetShown(up ~= nil) end
                local eg = ench and K.ENCHANT_GLOW[ench]
                card.aura:SetShown(eg ~= nil)
                if eg then card.aura:SetVertexColor(eg[1], eg[2], eg[3]) end
                -- the one waiting for a slot: its border goes gold; an Enchanted one, its enchantment's colour
                local b = (key == pending) and GOLD or eg or { 1, 1, 1 }
                for _, t in pairs(card.border.nine) do t:SetVertexColor(b[1], b[2], b[3]) end
            end
            -- once one is marked, the others go grey and dim, so the pick reads at a glance
            local dim = pending ~= nil and key ~= pending
            card:SetAlpha(dim and 0.4 or 1)
            card.icon:SetDesaturated(dim)
        end
        -- the counter: a price wherever orbs are spent, greyed (or red) where they don't reach
        local free, rCost = (g.rerolls or 0) > 0, g:RerollCost()
        reroll:SetEnabled(free or (rCost ~= nil and g.orbs > rCost))
        reroll:Paint()
        reroll.cost:SetText(free and 0 or rCost or "")
        if free then reroll.cost:SetTextColor(0.3, 1, 0.3)
        elseif rCost and g.orbs <= rCost then reroll.cost:SetTextColor(1, 0.27, 0.2)
        else reroll.cost:SetTextColor(0.85, 0.9, 1) end
        reroll.orb:SetShown(free or rCost ~= nil)
        OrbFace(reroll.orb)
        -- the arrows, the number and its orb centred in the button together
        local span = 16 + 3 + reroll.cost:GetStringWidth() + (reroll.orb:IsShown() and 10 or 0)
        arrows:ClearAllPoints()
        arrows:SetPoint("LEFT", math.floor((reroll:GetWidth() - span) / 2), 0)
        -- Take says what it will do; it waits for a marked card (and, to replace, a held one)
        take:SetText(upPick and L.AP_UPGRADES or replacing and L.AP_REPLACE or L.AP_TAKE)
        take:SetEnabled(pending ~= nil and (not replacing or drop ~= nil))
        if upPick and not takeGlitter then takeGlitter = Glitter(take, 6) end
        if takeGlitter then takeGlitter:SetShown(upPick and true or false) end
        skip:SetEnabled(true)
        -- the plus sits on the next locked slot in the tray, over its lock (the page is clipped
        -- at the tray's top edge, so it goes up with the slots while the page is up)
        local cost = g:SlotCost()
        local nextSlot = cost and self.bar and self:BarSlot(g:BuffSlots() + 1)
        buy:SetShown(nextSlot ~= nil)
        if nextSlot then
            if buy:GetParent() ~= self.slotLayer then buy:SetParent(self.slotLayer) end
            buy:SetFrameLevel(nextSlot:GetFrameLevel() + 10)
            buy:ClearAllPoints()
            buy:SetPoint("CENTER", nextSlot, "CENTER", 0, 0)
            buy:SetEnabled(g.orbs > cost)
            buy:Paint()
        end
        local nudge = nextSlot ~= nil and g.orbs > cost and g:BuffsHeld() >= g:BuffSlots()
        if nudge and not buyPulse:IsPlaying() then buyPulse:Play()
        elseif not nudge and buyPulse:IsPlaying() then buyPulse:Stop() end
        mText:SetText(g.orbs)
        OrbFace(mOrb)
        local held = g:BagSize()
        bag.text:SetText(held)
        bag.face:SetDesaturated(held == 0)
        local full = g:BagSize() >= Game.BAG_MAX
        for i, b in ipairs(wares) do
            local w = g.shop and g.shop[i]
            b:SetShown(w ~= nil)
            if w then
                K.ModIcon(b.icon, w.kind)
                local tc = w.tier and RarityColor(w.tier) or { 0.3, 0.26, 0.2 }
                b.rim:SetVertexColor(tc[1], tc[2], tc[3])
                b.count:SetText(w.sold and "" or w.n)
                local can = not w.sold and not full and g.orbs > w.cost
                b:SetEnabled(can)
                -- out of reach (or sold): the icon greys with the button
                b.icon:SetDesaturated(not can)
                b.icon:SetAlpha(can and 1 or 0.6)
                b.price:SetText(w.sold and L.AP_SHOP_SOLD or w.cost)
                if w.sold then b.price:SetTextColor(0.5, 0.5, 0.5)
                elseif g.orbs <= w.cost then b.price:SetTextColor(1, 0.27, 0.2)
                else b.price:SetTextColor(0.85, 0.9, 1) end
                b.price:SetPoint("TOP", b, "BOTTOM", w.sold and 0 or -4, -2)
                b.orb:SetShown(not w.sold)
                OrbFace(b.orb)
            end
        end
        shopLabel:SetShown(g.shop ~= nil and #g.shop > 0)
        bag:SetShown(shopLabel:IsShown())
        self:RefreshTray()
    end
    -- an Upgrade taken: the card taken blooms gold and goes while the others fade, then the
    -- fresh three fade in left to right in the same places (clicks wait till they're in)
    local SWAP_OUT, SWAP_GAP, SWAP_IN, SWAP_STAGGER = 0.34, 0.06, 0.26, 0.09
    page.swapper = CreateFrame("Frame", nil, page)
    local function Lock()
        skip:SetEnabled(false); take:SetEnabled(false)
        reroll:SetEnabled(false); reroll:Paint()
    end
    page.Swap = function(data, from)
        page.swapping = true
        Sound("upgrade")
        local start = {}
        for i, c in ipairs(cards) do start[i] = c:IsShown() and c:GetAlpha() or 0 end
        Lock()
        local t, dealt = 0, false
        page.swapper:SetScript("OnUpdate", function(f, dt)
            t = t + dt
            if not dealt then
                local p = math.min(1, t / SWAP_OUT)
                for i, c in ipairs(cards) do
                    if c.key == from then
                        -- a quick bloom, then the card goes with it
                        c.flash:SetAlpha(math.sin(math.min(1, p * 1.6) * math.pi) * 0.9)
                        c:SetAlpha(start[i] * (p < 0.45 and 1 or 1 - (p - 0.45) / 0.55))
                    else
                        c:SetAlpha(start[i] * (1 - p) * (1 - p))
                    end
                end
                if t >= SWAP_OUT + SWAP_GAP then
                    dealt, t = true, 0
                    for _, c in ipairs(cards) do c.flash:SetAlpha(0) end
                    page.refresh(data)
                    for i, c in ipairs(cards) do start[i] = c:GetAlpha(); c:SetAlpha(0) end
                    Lock()
                end
                return
            end
            local done = true
            for i, c in ipairs(cards) do
                local p = (t - (i - 1) * SWAP_STAGGER) / SWAP_IN
                if p < 1 then done = false end
                p = math.max(0, math.min(1, p))
                c:SetAlpha(start[i] * (1 - (1 - p) * (1 - p)))
            end
            if done then
                f:SetScript("OnUpdate", nil)
                page.swapping = nil
                page.refresh()
            end
        end)
    end
end

-- Pegs -------------------------------------------------------------------------

function Module:ReleasePegs()
    for _, p in ipairs(self.shown or {}) do
        if p.v then self.pegPool.Release(p.v); p.v = nil end
    end
    self.shown = {}
end

-- A brick's art for its length (Game.BRICK_LENS): the full-length brick is plain "brick",
-- the shorter ones "brick_24" and so on.
function Module.BrickTex(name, len)
    len = len or Game.BRICK_LEN
    -- (the nearest length drawn, should a saved board hold another)
    if len >= 26 then return Tex(name) end
    return Tex(name .. (len >= 22 and "_24" or "_20"))
end

-- A brick's glint: up and to the left of its middle whatever way it is turned, and along its length
-- but never upside down, so it stays on the top as the brick turns.
function Module.PlaceShine(t, p)
    local r = K.Face(p.angle) % math.pi
    if r > math.pi / 2 then r = r - math.pi end
    t:SetRotation(r)
    Place(t, p.x - 2.5, p.y - 2.5)
end

-- A peg's setting: bronze, or its enhancement's own (see MOD_ICONS).
function K.SettingTex(v, mod)
    if v.brick then return Module.BrickTex(mod and "brick_socket_" .. mod or "brick_socket", v.len) end
    return Tex(mod and "socket_" .. mod or "socket")
end

function Module:AddPeg(p)
    do
        local v = self.pegPool.Acquire()
        p.v = v
        -- a brick's art is drawn square, so it turns cleanly to lie along its curve
        local brick = p.angle ~= nil
        local len = brick and (p.len or Game.BRICK_LEN)
        local size = brick and (len + 2) or (Game.PEG_R * 2 + 3)
        local setting = brick and Module.BrickTex("brick_socket", len) or Tex("socket")
        v.tex:SetTexture(Module.BrickTex("brick", len))
        v.socket:SetTexture(setting)
        v.rim:SetTexture(setting)
        v.brick, v.gemKind, v.size, v.len, v.setMod = brick, nil, size, len, false
        v.halo = brick and len + 16 or 36
        -- (at full light, however a deal or sweep left these pieces)
        v.tex:SetAlpha(1); v.gem:SetAlpha(1); v.socket:SetAlpha(1); v.glow:SetAlpha(1); v.rim:SetAlpha(1)
        v.shade:SetAlpha(0.38); v.blob:SetAlpha(0.75); v.shine:SetAlpha(0.85)
        Place(v.gem, p.x, p.y)
        for _, t in ipairs({ v.tex, v.socket, v.rim }) do
            t:SetSize(size, size)
            t:SetRotation(brick and K.PegFace(p) or 0)
            Place(t, p.x, p.y)
        end
        v.glow:SetSize(v.halo, v.halo)
        Place(v.glow, p.x, p.y)
        if brick then
            v.shine:SetTexture(Module.BrickTex("brick_shine", len))
            v.shine:SetSize(size, size)
            Module.PlaceShine(v.shine, p)
        end
        v.shade:SetTexture(setting)
        v.shade:SetSize(size * 1.02, size * 1.02)
        v.shade:SetRotation(brick and K.PegFace(p) or 0)
        Place(v.shade, p.x + 1, p.y + 1.5)
        v.blob:SetSize(size * 1.9, size * 1.9)
        Place(v.blob, p.x + 1, p.y + 4.5)
        -- an enchantment's ring hugs a round peg; on a brick it is laid into the gem instead, so a
        -- row of enchanted bricks reads as one lit strand rather than a chain of rings
        v.edge:SetTexture(brick and Module.BrickTex("brick_inlay", len) or Media.Tex("ring"))
        v.edge:SetSize(brick and size or GEM_SIZE + 12, brick and size or GEM_SIZE + 12)
        v.edge:SetRotation(brick and K.PegFace(p) or 0)
        v.edge2:SetTexture(brick and Module.BrickTex("brick_inlay", len) or Media.Tex("ring"))
        v.edge2:SetSize(brick and size * K.EDGE2_BRICK or K.EDGE2_ROUND, brick and size * K.EDGE2_BRICK or K.EDGE2_ROUND)
        v.edge2:SetRotation(brick and K.PegFace(p) or 0)
        -- and its aura behind is the brick's soft oblong (drawn in len + 28), not a round glow
        v.aura:SetTexture(brick and Module.BrickTex("brick_aura", len) or Media.Tex("glow"))
        v.aura:SetRotation(brick and K.PegFace(p) or 0)
        self.shown[#self.shown + 1] = p
    end
    self.enchDirty = true
end

function Module:ShowPegs()
    self:ReleasePegs()
    for _, p in ipairs(self.game.pegs) do self:AddPeg(p) end
    self:PaintPegs()
end

-- A bonus bucket's quality against the others paying now: the best epic, the least uncommon,
-- any between rare. Classic's buckets all pay the best once the board is cleared, and then all
-- are epic.
function Module.FeverQuality(points, low, top)
    if points >= top then return "epic" end
    return points <= low and "uncommon" or "rare"
end

-- A slot's hologram shows `text` in its quality's colour: the number washed pale (it is light),
-- its ghost, lens, beam, haze and scan line in the colour itself. The best slot's is bigger.
function Module.SetHologram(s, text, quality)
    local c, p = RARITY_COLORS[quality], K.HOLO_PALE
    local size = quality == "epic" and K.HOLO_TEXT_BEST or K.HOLO_TEXT
    for _, t in ipairs({ s.label, s.ghost }) do t:SetFont(Friz(), size, ""); t:SetText(text) end
    s.label:SetTextColor(c[1] + (1 - c[1]) * p, c[2] + (1 - c[2]) * p, c[3] + (1 - c[3]) * p)
    s.ghost:SetTextColor(c[1], c[2], c[3])
    for _, t in ipairs({ s.lens, s.beam, s.haze, s.scan }) do t:SetVertexColor(c[1], c[2], c[3]) end
    s.tw, s.th = s.label:GetStringWidth(), size
end

-- An overshooting ease (0 to 1, past it a little, settling back): the floor's parts coming up.
K.BackOut = function(p)
    local q = p - 1
    return 1 + 2.70158 * q * q * q + 1.70158 * q * q
end
K.LAMP_CHASE, K.LAMP_LANDED = { 1, 0.7, 0.2 }, { 0.45, 1, 0.35 }

-- The Fever's floor (see the feverDress in Build): shut on every board; once Divine Fever starts
-- with an orb still going it turns over (once the camera lets go of the fever, so it is seen, or
-- at once with an orb already near the floor), and it shuts again when the shot is done.
-- Goblin Bumpers's corner bumpers: shown while the buff is held, flashing and swelling when struck.
function Module:UpdateCornerBumpers(dt)
    local fd = self.feverDress
    if not fd then return end
    local on = (self.game:Rank("goblinbumpers") or 0) > 0
    for k, c in ipairs(fd.corner) do
        if c.shown ~= on then
            c.shown = on
            for _, t in ipairs(c.parts) do t:SetShown(on) end
            c.at = nil
        end
        if on and (c.hit > 0 or c.at ~= Game.WIDTH) then
            c.at = Game.WIDTH
            c.hit = math.max(0, c.hit - dt * 4)
            local x, y, r = Game.Bumper(k)
            local sw = 1 + 0.12 * c.hit
            c.shade:SetSize(2 * r + 4, 2 * r + 4); Place(c.shade, x + 1, y + 2)
            c.rim:SetSize(2 * r * sw * K.RING_FIT, 2 * r * sw * K.RING_FIT); Place(c.rim, x, y)
            c.cap:SetSize(1.6 * r * sw, 1.6 * r * sw); Place(c.cap, x, y)
            c.cap:SetVertexColor(0.42 + 0.4 * c.hit, 0.04 + 0.08 * c.hit, 0.03)
            c.shine:SetSize(0.4 * r, 0.4 * r); Place(c.shine, x - 0.3 * r, y - 0.3 * r)
            c.shine:SetAlpha(0.25 + 0.4 * c.hit)
            c.glow:SetSize(4 * r, 4 * r); Place(c.glow, x, y)
            c.glow:SetAlpha(0.25 + 0.75 * c.hit)
        end
    end
end

function Module:UpdateFeverBuckets(dt)
    local game, fd = self.game, self.feverDress
    if not fd then return end
    local S = Game.SCALE
    local rimY = Game.BUCKET_Y - Game.BUCKET_H / 2
    local n = #fd.slots
    -- a cleared board packs the floor away in the last moments of its pause, so it is gone before
    -- the buff pick (under which nothing moves) or the next board comes up
    local leaving = game.state == "LEVELCLEAR" and (game.clearTimer or 0) <= K.FLOOR_LEAVE
    fd.on = game:FeverOpen() and not leaving and (fd.on or #game.balls > 0)
    -- and a new board never finds any of it still up: it is shut at once (the gutter and the
    -- barrel too, through fd.snap)
    local cdt = dt
    fd.snap = false
    if fd.level ~= game.level then
        fd.level = game.level
        if fd.vis or fd.moving then fd.on, fd.vis, fd.snap, cdt = false, false, true, math.huge end
    end
    if fd.on and not fd.vis then
        local cam = self.cam
        local go = not (cam and cam.fever and cam.fever < K.CAM_HOLD)
        for _, ball in ipairs(game.balls) do
            if ball.y > rimY - 90 then go = true end
        end
        if go then fd.vis, fd.t, fd.chase = true, 0, 0; Sound("hatch") end
    elseif not fd.on and fd.vis then
        fd.vis = false
    end
    fd.t = fd.t + dt
    if fd.vis then fd.chase = fd.chase + dt * K.CHASE_RATE end
    if fd.width ~= Game.WIDTH or fd.scale ~= S then
        fd.width, fd.scale, fd.dirty = Game.WIDTH, S, true
        local w = (Game.WIDTH - 2 * Game.WALL_INSET) / n
        local mw, mh, cap = w - Game.FEVER_GAP, 8 * S, 4 * S
        local lamp = K.HOLO_LAMP * S
        for i, s in ipairs(fd.slots) do
            s.x, s.mw, s.inner = Game.WALL_INSET + (i - 0.5) * w, mw, mw - 7 * S
            s.mouth[1]:SetSize(cap, mh); s.mouth[2]:SetSize(mw - 2 * cap, mh); s.mouth[3]:SetSize(cap, mh)
            s.glow:SetSize(w * 1.2, 30 * S)
            s.emitter:SetSize(12 * S, 6 * S)
            s.lens:SetSize(8 * S, 8 * S)
            s.points = nil
            for _, l in ipairs(s.lamps) do
                l.socket:SetSize(lamp, lamp); l.bulb:SetSize(lamp, lamp); l.glow:SetSize(3 * lamp, 3 * lamp)
            end
        end
        for k, b in ipairs(fd.bumps) do b.x = Game.WALL_INSET + k * w end
    end
    -- nothing moving: nothing to do
    if not (fd.vis or fd.moving or fd.dirty) then return end
    local moving = false
    local mid, middle = (n + 1) / 2, math.ceil(n / 2)
    local start = K.BARREL_SINK * 0.6       -- the barrel is on its way down first
    local cap = 4 * S
    for i, s in ipairs(fd.slots) do
        if fd.vis then
            if fd.t >= start + math.abs(i - mid) * K.HATCH_STAGGER then s.open = math.min(1, s.open + dt / K.HATCH_OPEN) end
            -- the number is thrown up once the hatches are most of the way back
            if s.open >= 0.6 then s.rise = math.min(1, s.rise + dt / K.HOLO_UP_TIME) end
        else
            s.open = math.max(0, s.open - cdt / K.FLOOR_CLOSE)
            s.rise = math.max(0, s.rise - cdt / (0.6 * K.FLOOR_CLOSE))
            if s.open == 0 then s.landed = nil end
        end
        s.flash = math.max(0, s.flash - cdt * 1.5)
        if s.open > 0 or s.rise > 0 or s.flash > 0 then moving = true end
        -- a catch rattles the slot, its projector and lamps (the bigger the bucket, the harder)
        local jit = s.flash > 0 and math.sin(GetTime() * 70 + i) * s.flash * (s.tier or 1) * 0.9 * S or 0
        local x, my = s.x + jit, rimY
        -- the slots and their hatches are only there for the Fever: off the floor the rest of the time
        local there = fd.vis or s.open > 0
        if s.there ~= there then
            s.there = there
            for _, m in ipairs(s.fixed) do m:SetShown(there) end
            if not there then
                s.hatch[1]:Hide(); s.hatch[2]:Hide()
                -- the hologram and glow go with it: the frame the slot finishes closing is
                -- also the frame `there` goes false, so the code below never hides them
                if s.shown then
                    s.shown = false
                    for _, part in ipairs(s.risers) do part:Hide() end
                end
            end
        end
        if there then
            Place(s.mouth[1], x - s.mw / 2 + cap / 2, my); Place(s.mouth[2], x, my); Place(s.mouth[3], x + s.mw / 2 - cap / 2, my)
            -- the projector sits on the lip, a lamp either side of it: a light chasing
            -- along them all while the Fever is open, a landed slot's green and steady
            Place(s.emitter, x, my - 4.5 * S)
            local lensY = my - 5.1 * S
            for j, l in ipairs(s.lamps) do
                local lx, ly = x + (j == 1 and -1 or 1) * K.HOLO_LAMP_X * S, my - 3 * S
                Place(l.socket, lx, ly); Place(l.bulb, lx, ly); Place(l.glow, lx, ly)
                local state = s.landed and 2 or ((fd.vis and math.floor(fd.chase) % (2 * n) == (i - 1) * 2 + j - 1) and 1 or 0)
                if l.state ~= state then
                    l.state = state
                    local c = state == 2 and K.LAMP_LANDED or K.LAMP_CHASE
                    l.bulb:SetVertexColor(c[1], c[2], c[3]); l.glow:SetVertexColor(c[1], c[2], c[3])
                    l.bulb:SetAlpha(state > 0 and 1 or 0); l.glow:SetAlpha(state > 0 and 0.75 or 0)
                end
            end
            -- the hatches slide back into the floor, their brass edges leading
            local f = 1 - s.open * s.open * (3 - 2 * s.open)
            local half = s.inner / 2 * f
            for j, h in ipairs(s.hatch) do
                if half < 0.3 then
                    if h:IsShown() then h:Hide() end
                else
                    if not h:IsShown() then h:Show() end
                    h:SetSize(half, 6.2 * S)
                    local side = j == 1 and -1 or 1
                    Place(h, x + side * (s.inner / 2 - half / 2), my)
                    if j == 1 then h:SetTexCoord(1 - f, 1, 0, 1) else h:SetTexCoord(1, 1 - f, 0, 1) end
                end
            end
            local shown = s.rise > 0
            if s.shown ~= shown then
                s.shown = shown
                for _, part in ipairs(s.risers) do part:SetShown(shown) end
            end
            if shown then
                local points = game:FeverBucketBase(i)
                if s.points ~= points then
                    s.points = points
                    -- its quality against the other slots sets the hologram's colour
                    local low, top = math.huge, 0
                    for k = 1, n do
                        local v = game:FeverBucketBase(k)
                        low, top = math.min(low, v), math.max(top, v)
                    end
                    Module.SetHologram(s, "+" .. K.BoxNumber(points), Module.FeverQuality(points, low, top))
                end
                -- thrown up out of the lens, opening out as it climbs (a little past, then back)
                local e = fd.vis and K.BackOut(s.rise) or s.rise * s.rise * (3 - 2 * s.rise)
                local now = GetTime()
                local hy = lensY + (rimY - K.HOLO_UP * S - lensY) * e
                -- a faint flicker; now and then (never once landed) a glitch jolts it aside and dims it
                local flick = 0.9 + 0.06 * math.sin(now * 9 + i * 2.3) + 0.04 * math.sin(now * 23.7 + i)
                local hx = x
                if not s.landed and (math.floor(now * 12) * 7 + i * 13) % 41 == 0 then
                    hx, flick = x + ((i % 2 == 0) and 1.2 or -1.2) * S, flick * 0.55
                end
                local a = e * K.HOLO_ALPHA * math.min(1, flick + (s.landed and 0.15 or 0) + 0.5 * s.flash)
                local pop = s.flash * s.flash * (s.tier or 1)
                for _, t in ipairs({ s.label, s.ghost }) do
                    if t.SetTextScale then t:SetTextScale((0.4 + 0.6 * math.min(1, e)) * (1 + 0.25 * pop)) end
                end
                Place(s.label, hx, hy); s.label:SetAlpha(a)
                Place(s.ghost, hx + 1.1 * S, hy + 0.4 * S); s.ghost:SetAlpha(a * 0.45)
                -- Inner Focus: the middle bucket's (and its neighbours') multi, stacked over the bonus
                local off = math.abs(i - middle)
                local fx = not game.classic and (game:Rank("innerfocus") or 0) > 0 and off <= 1
                    and Game.V("innerfocus", off == 0 and 1 or 2)
                if fx then
                    local text = "x" .. fx
                    if s.focusText ~= text then
                        s.focusText = text
                        s.focus:SetFont(Friz(), s.th, "")
                        s.focus:SetText(text)
                        s.focus:SetTextColor(1, 0.82, 0.3)
                    end
                    if s.focus.SetTextScale then s.focus:SetTextScale((0.4 + 0.6 * math.min(1, e)) * (1 + 0.25 * pop)) end
                    Place(s.focus, hx, hy - s.th * 1.05)
                    s.focus:SetAlpha(a)
                    s.focus:Show()
                else
                    s.focus:Hide()
                end
                local tw, th = s.tw, s.th
                s.haze:SetSize(tw * 1.5 + 6 * S, th * 1.8); Place(s.haze, hx, hy)
                s.haze:SetAlpha(e * (0.12 + 0.35 * s.flash))
                -- the beam: from the lens up to the number's foot, as wide there as the number
                local beamH = math.max(1, lensY - hy + th * 0.35)
                s.beam:SetSize(tw + 6 * S, beamH); Place(s.beam, x, lensY - beamH / 2)
                s.beam:SetAlpha(e * K.HOLO_BEAM * flick * (1 + 1.5 * s.flash))
                s.lens:SetAlpha(e * (0.55 + 0.3 * flick))
                Place(s.lens, x, lensY)
                -- a scan line climbing through the number, each slot out of step with the next
                local phase = (now / K.HOLO_SCAN + i * 0.37) % 1
                s.scan:SetSize(tw + 4 * S, 1.6 * S)
                Place(s.scan, hx, hy + th * 0.55 - phase * th * 1.1)
                s.scan:SetAlpha(e * 0.6 * math.sin(phase * math.pi))
                Place(s.glow, x, rimY - 2 * S)
                -- the middle one, the best, glows a little even before an orb lands
                s.glow:SetAlpha(e * math.min(1, (i == middle and 0.3 or 0.1) + s.flash))
            end
        end
    end
    -- the pop-bumpers: up on their posts (the inner pair first), a clunk as each comes home
    local top = rimY - Game.FEVER_BUMPER_UP
    local postH = rimY + 4 * S - top
    for k, b in ipairs(fd.bumps) do
        if fd.vis then
            if fd.t >= start + math.abs(k - n / 2) * K.HATCH_STAGGER then
                local was = b.rise
                b.rise = math.min(1, b.rise + dt / K.BUMPER_RISE)
                if was < 1 and b.rise == 1 then Sound("clunk") end
            end
        else
            b.rise = math.max(0, b.rise - cdt / K.FLOOR_CLOSE)
        end
        b.hit = math.max(0, b.hit - cdt * 4)
        if b.rise > 0 then moving = true end
        local shown = b.rise > 0
        if b.shown ~= shown then
            b.shown = shown
            b.post:SetShown(shown); b.cap:SetShown(shown); b.glow:SetShown(shown)
        end
        if shown then
            local e = fd.vis and K.BackOut(b.rise) or b.rise * b.rise * (3 - 2 * b.rise)
            local drop = (1 - e) * (Game.FEVER_BUMPER_UP + 14)
            local sq = b.hit
            b.post:SetSize(6, postH)
            Place(b.post, b.x, top + postH / 2 + drop)
            -- struck: the cap squashes onto its post and the dome flashes
            b.cap:SetSize(32 * (1 + 0.08 * sq), 16 * (1 - 0.22 * sq))
            Place(b.cap, b.x, top + 2 + drop + 1.5 * sq)
            b.glow:SetSize(30 + 14 * sq, 16 + 8 * sq)
            Place(b.glow, b.x, top - 1 + drop)
            b.glow:SetAlpha(0.9 * sq)
        end
    end
    fd.moving, fd.dirty = moving, false
end

-- The gutter along the foot and its drive chain: laid out when the field changes size; the chain
-- (and its sprockets) runs with the barrel, and stands still while the Fever's floor is up.
-- The gutter is off the field outside the Fever (so the out line under the barrel reads clean):
-- it comes up with the slots and goes back down with them. The chain stays, dragging the barrel.
function Module:UpdateFloor(dt)
    local fl, game = self.floor, self.game
    if not fl then return end
    local want = self.feverDress and self.feverDress.vis and 1 or 0
    if fl.alpha ~= want then
        local a, step = fl.alpha or 1, (self.feverDress and self.feverDress.snap) and math.huge or dt or 1
        if want > a then a = math.min(1, a + step / K.HATCH_OPEN) else a = math.max(0, a - step / K.FLOOR_CLOSE) end
        fl.alpha = a
        for _, t in ipairs({ fl.top, fl.face }) do    -- the chain and sprockets always show: they drag the barrel
            t:SetAlpha(a); t:SetShown(a > 0)
        end
    end
    -- 41, not 42: the foot's shadow (42) stays over the chain and sprockets through the Fever
    local level = (fl.alpha or 0) > 0 and 41 or 39
    if fl.chainLevel ~= level then
        fl.chainLevel = level
        local base = self.world and self.world:GetFrameLevel() or fl.chainFrame:GetParent():GetParent():GetFrameLevel()
        fl.chainClip:SetFrameLevel(base + level)
        fl.chainFrame:SetFrameLevel(base + level)
        -- the orbs in play always pass in front of the chain, lifted over the face or not
        if self.ballLayer then self.ballLayer:SetFrameLevel(base + (level == 41 and 43 or 40)) end
    end
    local S = Game.SCALE
    local rimY = Game.BUCKET_Y - Game.BUCKET_H / 2
    local lip = rimY + K.FLOOR_LIP * S
    local x0, x1 = Game.WALL_INSET + 6 * S, Game.WIDTH - Game.WALL_INSET - 6 * S
    if fl.width ~= Game.WIDTH or fl.scale ~= S then
        fl.width, fl.scale = Game.WIDTH, S
        local w = Game.WIDTH
        fl.top:SetSize(w, 4 * S)
        Place(fl.top, w / 2, rimY + S)
        fl.top:SetTexCoord(0, w / (32 * S), 0, 1)
        fl.face:SetSize(w, 16 * S)
        Place(fl.face, w / 2, lip + 8 * S)
        fl.face:SetTexCoord(0, w / (32 * S), 0, 1)
        fl.chain:SetSize(x1 - x0, 11.55 * S)
        for k, g in ipairs(fl.gears) do
            g:SetSize(25 * S, 25 * S)
            Place(g, k == 1 and x0 or x1, lip + 8.7 * S)
        end
        fl.drawn = nil
    end
    -- the chain trails the barrel on a spring (frozen where it was while the Fever's floor is up)
    local bx = game.bucketX
    if bx and not (self.feverDress and self.feverDress.vis) then fl.bx = bx end
    bx = fl.bx
    if not bx then return end
    if not fl.c or math.abs(bx - fl.c) > 60 * S then fl.c, fl.v, fl.drawn = bx, 0, nil end   -- a new board: no sliding over
    local h = math.min(dt or 0, 0.05)
    local err = bx - fl.c
    if h > 0 and (math.abs(err) > 0.01 * S or math.abs(fl.v) > 0.01 * S) then
        local w = K.CHAIN_W
        fl.v = fl.v + (w * w * err - 2 * K.CHAIN_Z * w * fl.v) * h
        fl.c = fl.c + fl.v * h
        fl.drawn = nil
    end
    if fl.drawn then return end
    fl.drawn = true
    local c, tile = fl.c + (self.fidCrank or 0), K.CHAIN_TILE * S     -- (cranked by hand: Fidget.lua)
    local u = -0.75 * c / (tile * K.CHAIN_TILES)    -- links 10% bigger, running at 3/4 of the barrel's pace
    fl.chain:SetTexCoord(u, u + (x1 - x0) / (tile * K.CHAIN_TILES), 0, 1)
    -- a link to every half tile, each lifting as it climbs a tooth, more the faster it runs
    local pace = math.min(1, (math.abs(fl.v) + math.abs(self.fidCrankV or 0)) / Game.BUCKET_SPEED)
    local bob = K.CHAIN_RATTLE * S * pace * (0.5 - 0.5 * math.cos(2 * math.pi * 0.75 * c / (tile / 2)))
    Place(fl.chain, (x0 + x1) / 2, lip + 8.7 * S - bob)
    local a = -0.75 * c / (68 * S)    -- a slow turn, slowed with the chain
    for _, g in ipairs(fl.gears) do g:SetRotation(a) end
end

-- Hovering an enchanted peg on the board says what its enchantment does.
function Module:PegHover()
    local x, y = self:CursorOnField()
    local found
    if x and not self.overlay.current then
        local reach = (Game.PEG_R + 3) ^ 2
        for _, p in ipairs(self.game.pegs or EMPTY) do
            if (p.enchant or p.mod) and not p.gone and (p.x - x) ^ 2 + (p.y - y) ^ 2 <= reach then found = p; break end
        end
    end
    if found == self.hoverPeg and (found == nil or GameTooltip:IsOwned(self.container)) then return end
    self.hoverPeg = found
    -- the held buffs that name this peg's enhancement or enchantment light up
    self:LinkHighlight(nil, found and { found.mod, found.enchant, found.enchant2 } or nil)
    if found and not ns.db.pegNoHoverTips then
        GameTooltip:SetOwner(self.container, "ANCHOR_CURSOR")
        for _, kind in ipairs({ found.enchant or false, found.enchant2 or false }) do
            if kind then
                local c = ENCHANT_COLORS[kind] or GOLD
                GameTooltip:AddLine(L["AP_ENCH_" .. kind:upper()], c[1], c[2], c[3])
                GameTooltip:AddLine(EnchantTip(kind, self.game), 1, 1, 1, true)
            end
        end
        if found.mod then
            local c = MOD_GLOW[found.mod] or GOLD
            GameTooltip:AddLine(L["AP_KW_" .. found.mod:upper()], c[1], c[2], c[3])
            GameTooltip:AddLine(RuneTip(found.mod, self.game), 1, 1, 1, true)
        end
        GameTooltip:Show()
    elseif GameTooltip:IsOwned(self.container) then
        GameTooltip:Hide()
    end
end

-- Enchantments, every frame: a glowing ring follows its peg, in the enchantment's colour.
-- Where a peg started, and how far its ring has turned it since. Glow phases are seeded from the
-- start, so a moving peg's sparkles don't race as it travels; its sprouts turn along with its ring.
function K.PegHome(p)
    local m = p.move
    if not m then return p.x, p.y, 0 end
    if m[1] == "spin" and p.a0 then
        return m[2] + math.cos(p.a0) * p.r, m[3] + math.sin(p.a0) * p.r,
            math.atan2(p.y - m[3], p.x - m[2]) - p.a0
    end
    return p.bx or p.x, p.by or p.y, 0
end
-- A point pad px outside a peg's setting, at angle a (0 = along it): a circle round a round peg, a
-- squarish oblong round a brick (a superellipse, so it rounds the corners close), turned with it.
-- Also the outward angle there, for what sprouts off it. (A brick's a is its own: its face already
-- carries any turn of the ring it rides.)
function K.HaloPoint(p, v, a, pad)
    if not v.brick then
        local r = v.size * 0.5 + pad
        return p.x + r * math.cos(a), p.y + r * math.sin(a), a
    end
    local c, s = math.cos(a), math.sin(a)
    local lx = (v.len / 2 + 1 + pad) * (c < 0 and -1 or 1) * math.abs(c) ^ 0.6
    local ly = (10 + pad) * (s < 0 and -1 or 1) * math.abs(s) ^ 0.6
    local f = K.PegFace(p)
    local fc, fs = math.cos(f), math.sin(f)
    return p.x + lx * fc + ly * fs, p.y - lx * fs + ly * fc, a - f
end
-- One enchanted peg's glow this frame. Each peg runs out of step with its neighbours.
function Module:EnchantGlow(v, p, kind, t)
    local hx, hy, turn = K.PegHome(p)
    -- a brick in a group breathes with the rest of it
    local eg = v.brick and v.eg
    local seed = eg and eg.seed or hx * 0.053 + hy * 0.031
    local count, mine = eg and eg.n or 1, v.egi or 1
    -- a second enchantment's inner ring breathes against the lead's, so the two colours trade places
    if v.edge2On then
        local k2 = 0.5 - 0.5 * math.sin(t * 1.9 + seed)
        v.edge2:SetAlpha(v.brick and 0.4 + 0.5 * k2 or 0.5 + 0.45 * k2)
    end
    local base = GEM_SIZE + 22
    -- a brick's aura is its own oblong art, sized from its length; a round peg's, the round glow.
    -- On a brick it is only a faint wash: its light is the inlay, and auras add up in the joints
    local ab = v.brick and v.len + 20 or base
    local wash = v.brick and 0.35 or 1
    local motes, n = v.motes, v.moteCount or 0
    if kind == "crusader" then
        -- a slow holy breath, with stars blooming and fading round the rim
        local k = 0.5 + 0.5 * math.sin(t * 1.8 + seed)
        v.aura:SetSize(ab + 8 * k, ab + 8 * k)
        v.aura:SetAlpha((0.35 + 0.3 * k) * wash)
        v.edge:SetAlpha(v.brick and 0.5 + 0.4 * k or 0.7 + 0.3 * k)
        -- a group's stars: a few between all its bricks (2 for one or a few, then 1 more each 3)
        local slots = v.brick and 1 + math.ceil(count / 3) or n
        local used = 0
        for i = 1, slots do
            local ph = t * 0.72 + seed + i / slots
            local cycle = math.floor(ph)
            if used < n and (not v.brick or K.SlotOwner(cycle, i, count) == mine) then
                used = used + 1
                local f = ph - cycle
                local a = (cycle * 2.399 + i * 2.1) % 6.2832 + turn    -- each bloom lands somewhere new
                local s = (v.brick and 11 or 14) * math.sin(f * math.pi)
                local x, y = K.HaloPoint(p, v, v.brick and a - turn or a, v.brick and 0.5 or 3.2)
                local m = motes[used]
                Place(m, x, y)
                m:SetSize(s + 1, s + 1)
                m:SetRotation(f * 1.5)
                m:SetAlpha(math.sin(f * math.pi))
            end
        end
        for i = used + 1, n do motes[i]:SetAlpha(0) end
    elseif kind == "fiery" then
        -- a warm, rounded blaze: an orange halo breathing slowly round a hot yellow core
        local k = 0.5 + 0.35 * math.sin(t * 2.2 + seed) + 0.15 * math.sin(t * 3.7 + seed * 2)
        -- a ghostly, see-through halo, a touch wider so it reads as glow rather than ring
        v.aura:SetSize(ab + 14 + 8 * k, ab + 14 + 8 * k)
        v.aura:SetAlpha((0.3 + 0.18 * k) * wash)
        -- a brick is a red glowing bevel: a strong red inlay border, no hot core inside the gem
        v.edge:SetAlpha(v.brick and 0.8 + 0.2 * k or 0.28 + 0.17 * k)
        local core = (v.brick and v.len + 6 or base * 0.62) + 4 * k
        Place(motes[1], p.x, p.y)
        motes[1]:SetSize(core, core)
        if v.brick then motes[1]:SetRotation(K.PegFace(p)) end
        motes[1]:SetAlpha(v.brick and 0 or 0.45 + 0.35 * k)
    else
        -- calm cyan energy: a soft pulse, with tendrils sprouting lazily off the rim
        local k = 0.5 + 0.5 * math.sin(t * 2.5 + seed)
        v.aura:SetSize(ab + 4 * k, ab + 4 * k)
        v.aura:SetAlpha((0.3 + 0.25 * k) * wash)
        v.edge:SetAlpha(v.brick and 0.5 + 0.35 * k or 0.7 + 0.25 * k)
        -- soft tendrils, each slowly sprouting from the rim, curling, swaying, then fading: two on
        -- a round peg, and a group's few (2, then 1 more each 4 bricks) wandering between its bricks
        local slots = v.brick and 1 + math.ceil(count / 4) or 2
        local used = 0
        for sl = 0, slots - 1 do
            local ph = t * 0.45 + seed + sl / slots
            local cycle = math.floor(ph)
            if used < 2 and (not v.brick or K.SlotOwner(cycle, sl, count) == mine) then
                local arc = used
                used = used + 1
                local f = ph - cycle
                local a = (cycle * 2.399 + sl * 3.1 + seed * 5) % 6.2832 + turn   -- each sprout somewhere new
                local curl = math.sin(cycle * 1.7 + sl * 2.3) > 0 and 0.45 or -0.45
                local grow = math.min(1, f / 0.55)
                grow = grow * grow * (3 - 2 * grow)
                local fade = f < 0.7 and 1 or 1 - (f - 0.7) / 0.3
                local x, y
                x, y, a = K.HaloPoint(p, v, v.brick and a - turn or a, 0.9)
                for s = 1, 3 do
                    local m = motes[arc * 3 + s]
                    local part = math.max(0, math.min(1, grow * 3 - (s - 1)))
                    if part > 0 then
                        a = a + curl + 0.2 * math.sin(t * 1.6 + s + sl * 2)  -- a lazy sway
                        local len = 2.4 * part
                        local nx, ny = x + len * math.cos(a), y + len * math.sin(a)
                        Place(m, (x + nx) / 2, (y + ny) / 2)
                        m:SetSize(len + 1.6, 6 - s)
                        m:SetRotation(-a)
                        m:SetAlpha(fade * (1 - 0.2 * (s - 1)))
                        x, y = nx, ny
                    else
                        m:SetAlpha(0)
                    end
                end
            end
        end
        for i = used * 3 + 1, n do motes[i]:SetAlpha(0) end
    end
end

-- A point on a peg's setting, u (0..1) of the way round its band: a circle on a round peg, a
-- rounded oblong on a brick, turned with it.
function K.RimPoint(p, v, u)
    local a = u * 6.2832
    if not v.brick then
        local r = v.size * 0.4
        return p.x + r * math.cos(a), p.y + r * math.sin(a)
    end
    local lx, ly = (v.len / 2 - 0.5) * math.cos(a), 9 * math.sin(a)
    local f = K.PegFace(p)
    local c, s = math.cos(f), math.sin(f)
    return p.x + lx * c + ly * s, p.y - lx * s + ly * c
end

-- The light playing on an enhanced peg's setting (K.GLINT); none once it is struck or gone.
function K.SettingGlints(v, p, t)
    local mod = not p.gone and not p.lit and v.setMod or nil
    local spec = mod and K.GLINT[mod]
    if v.glintMod ~= (spec and mod or nil) then
        v.glintMod = spec and mod or nil
        for i, g in ipairs(v.glints) do
            if spec and i <= spec.n then
                local art = (i == 1 and spec.halo) or spec.art
                g:SetTexture(art == STAR and STAR or Media.Tex(art))
                g:SetVertexColor(spec.col[1], spec.col[2], spec.col[3])
                g:SetRotation(0)
                g:Show()
            else
                g:Hide()
            end
        end
    end
    if not spec then return end
    local hx, hy = K.PegHome(p)
    local seed = hx * 0.13 + hy * 0.07
    local glints, size = v.glints, spec.size
    -- an enchanted peg's ring and motes are what must read: its setting's light steps back
    local dim = p.enchant and K.GLINT_UNDER_ENCHANT or 1
    if mod == "steel" then
        -- two hard stars chasing each other round the chrome, flaring as they pass the top left
        for i = 1, 2 do
            local u = (t * 0.22 + seed + i * 0.5) % 1
            local x, y = K.RimPoint(p, v, u)
            local k = 0.5 + 0.5 * math.cos((u - 0.625) * 6.2832)
            local g = glints[i]
            Place(g, x, y)
            g:SetSize(size * (0.3 + 0.7 * k), size * (0.3 + 0.7 * k))
            g:SetRotation(t * 1.5)
            g:SetAlpha((0.15 + 0.85 * k * k) * dim)
        end
    elseif mod == "glass" then
        -- a streak of light sweeping across now and then
        local ph = (t * 0.35 + seed) % 1
        local g = glints[1]
        if ph < 0.35 then
            local f = ph / 0.35
            local x, y = K.RimPoint(p, v, 0.5 + 0.25 * f)
            Place(g, x, y)
            g:SetSize(size, 3)
            g:SetRotation(-0.785)
            g:SetAlpha(math.sin(f * math.pi) * 0.9 * dim)
        else
            g:SetAlpha(0)
        end
    elseif mod == "bomb" then
        -- the lit fuse: an ember creeping round the cord, its glow flickering, sparks spitting off it
        local u = (t * K.FUSE_SPEED + seed) % 1
        local x, y = K.RimPoint(p, v, u)
        local flick = 0.75 + 0.25 * math.sin(t * 23 + seed * 7) * math.sin(t * 13.7)
        local g = glints[1]
        Place(g, x, y)
        g:SetSize(size * 1.6 * flick, size * 1.6 * flick)
        g:SetAlpha(0.85 * flick * dim)
        local s = glints[2]
        Place(s, x, y)
        local k = 0.6 + 0.4 * math.abs(math.sin(t * 17 + seed))
        s:SetSize(size * k, size * k)
        s:SetRotation(t * 9)
        s:SetAlpha(k * dim)
    elseif mod == "sharpened" then
        -- a bright point flicking from tooth to tooth
        local ph = t * 3 + seed
        local step = math.floor(ph)
        local f = ph - step
        local g = glints[1]
        local x, y = K.RimPoint(p, v, ((step * 7) % 18) / 18)
        Place(g, x, y)
        local k = math.sin(f * math.pi)
        g:SetSize(size * k + 0.1, size * k + 0.1)
        g:SetAlpha(k * dim)
    else
        -- lucky: sparkles winking on and off at spots round the band
        for i = 1, spec.n do
            local ph = t * 0.9 + seed + i * 0.37
            local cycle = math.floor(ph)
            local f = ph - cycle
            local g = glints[i]
            local x, y = K.RimPoint(p, v, ((cycle * 0.618 + i * 0.29 + seed) % 1))
            Place(g, x, y)
            local k = f < 0.4 and math.sin(f / 0.4 * math.pi) or 0
            g:SetSize(size * k + 0.1, size * k + 0.1)
            g:SetRotation(f * 2)
            g:SetAlpha(k * dim)
        end
    end
end

-- Enchanted bricks joined end to end (Game's ja/jb) with the same enchantment glow as one: one
-- shared breath, and a few stars or sprouts wandering between them rather than a full set each.
-- Kept on the pictures (v.eg, v.egi: the group and this brick's place in it), not on the pegs.
function Module:EnchantGroups()
    self.enchDirty = false
    local pegs = self.game and self.game.pegs or EMPTY
    for _, p in ipairs(self.shown or EMPTY) do
        if p.v then p.v.eg, p.v.egi = nil, nil end
    end
    for _, p in ipairs(self.shown or EMPTY) do
        local v = p.v
        if v and v.brick and p.enchant and not p.gone and not v.eg then
            local hx, hy = K.PegHome(p)
            local eg = { n = 0, seed = hx * 0.053 + hy * 0.031 }
            local look = K.EnchantLook(p)
            local stack = { p }
            while #stack > 0 do
                local q = table.remove(stack)
                if not q.v.eg then
                    eg.n = eg.n + 1
                    q.v.eg, q.v.egi = eg, eg.n
                    for _, j in ipairs({ q.ja or 0, q.jb or 0 }) do
                        local r = pegs[j]
                        if r and r.v and r.v.brick and r.enchant and K.EnchantLook(r) == look and not r.gone and not r.v.eg then
                            stack[#stack + 1] = r
                        end
                    end
                end
            end
        end
    end
end

-- Which of a group's n bricks a wandering star or sprout (slot s) lands on, this time round.
function K.SlotOwner(cycle, s, n)
    local h = math.sin(cycle * 12.9898 + s * 78.233) * 43758.5453
    return math.floor((h - math.floor(h)) * n) + 1
end

-- The last few legendaries (K.LAST_FEW or fewer left, once one is lit) twinkle together: one
-- slow shared breath, a little larger and brighter, so the end of the board reads at a glance.
K.LAST_FEW, K.LAST_BREATH = 3, 1.5
function Module:UpdateEditions()
    local t = GetTime()
    if self.enchDirty then self:EnchantGroups() end
    local few = (self.legLeft or 99) <= K.LAST_FEW and self.legLeft < (self.game and self.game.orangeTotal or 0)
    local left = 0
    for _, p in ipairs(self.shown or EMPTY) do
        local v = p.v
        if p.kind == "orange" and not p.gone and not p.lit then left = left + 1 end
        if v and not v.away then
            -- the rings sit on their peg: placed again only when it moves
            local moved = v.ex ~= p.x or v.ey ~= p.y
            if moved then v.ex, v.ey = p.x, p.y end
            -- the legendary's twinkle: a small star swelling and fading, each peg out of step
            if p.kind == "orange" and not p.gone and not p.lit then
                local hx, hy = K.PegHome(p)
                local ph = t * 2.2 + hx * 0.07 + hy * 0.03
                local k = 0.5 + 0.5 * math.sin(few and t * K.LAST_BREATH or ph)
                if moved or not v.twinkleOn then Place(v.twinkle, p.x, p.y) end
                local s = few and 8 + 12 * k or 6 + 8 * k
                v.twinkle:SetSize(s, s)
                v.twinkle:SetRotation(ph * 0.5)
                v.twinkle:SetAlpha(few and 0.3 + 0.6 * k or 0.25 + 0.55 * k)
                if not v.twinkleOn then v.twinkleOn = true; v.twinkle:Show() end
            elseif v.twinkleOn then
                v.twinkleOn = false
                v.twinkle:Hide()
            end
            if p.marked and not p.gone and not p.lit then
                local k = (t * 1.4) % 1
                if moved or not v.markOn then
                    Place(v.mark, p.x, p.y)
                    Place(v.mark2, p.x, p.y)
                end
                v.mark:SetSize(64 - 34 * k, 64 - 34 * k)
                v.mark:SetAlpha(0.15 + 0.35 * k)
                if not v.markOn then
                    v.markOn = true
                    v.mark2:SetSize(34, 34)
                    v.mark2:SetAlpha(0.4)
                    v.mark:Show(); v.mark2:Show()
                end
            elseif v.markOn then
                v.markOn = false
                v.mark:Hide(); v.mark2:Hide()
            end
            K.SettingGlints(v, p, t)
            if p.gone or not p.enchant then
                if v.edgeOn then
                    v.edgeOn = false
                    self.enchDirty = true
                    K.PaintMarks(v, p.kind, nil, nil, p.lit or p.gone)
                    v.edge:Hide(); v.edge2:Hide(); v.aura:Hide()
                    for _, m in ipairs(v.motes) do m:Hide() end
                end
            else
                -- two enchantments: the pair's lead draws as usual, the other joins in (K.ENCHANT_PAIR)
                local look = K.EnchantLook(p)
                local pair = look ~= p.enchant and look or nil
                local kind = pair and pair.lead or p.enchant
                if moved or not v.edgeOn then
                    Place(v.edge, p.x, p.y)
                    Place(v.edge2, p.x, p.y)
                    Place(v.aura, p.x, p.y)
                end
                if v.edgeKind ~= look then
                    v.edgeKind = look
                    K.PaintMarks(v, p.kind, p.enchant, p.enchant2, p.lit)
                    K.PlaceMarks(v, p.x, p.y)
                    self.enchDirty = true
                    local c = ENCHANT_COLORS[kind] or GOLD
                    if kind == "fiery" and v.brick then
                        v.edge:SetVertexColor(1, 0.14, 0.06)
                    else
                        v.edge:SetVertexColor(c[1], c[2], c[3])
                    end
                    c = ENCHANT_AURA[kind] or c
                    if kind == "fiery" and v.brick then c = { 1, 0.15, 0.05 } end
                    if pair then c = pair.aura end
                    v.aura:SetVertexColor(c[1], c[2], c[3])
                    -- the second enchantment: its inner ring, and its colour on every other star
                    -- (Mongoose's second arc of tendrils)
                    local c2 = pair and ENCHANT_COLORS[pair.second]
                    v.edge2On = c2 and true or nil
                    if c2 then
                        if pair.second == "fiery" and v.brick then v.edge2:SetVertexColor(1, 0.14, 0.06)
                        else v.edge2:SetVertexColor(c2[1], c2[2], c2[3]) end
                    end
                    v.edge2:SetShown(v.edgeOn and c2 and true or false)
                    c = ENCHANT_MOTE[kind] or c
                    local art = K.MOTE_ART[kind] or "dot"
                    art = art == STAR and STAR or Media.Tex(art)
                    v.moteCount = K.MOTE_COUNT[kind] or 0
                    for i, m in ipairs(v.motes) do
                        -- Fiery's hot core on a brick: the brick's own oblong glow, not a round one
                        m:SetTexture(kind == "fiery" and v.brick and i == 1 and Module.BrickTex("brick_aura", v.len) or art)
                        local mc = c2 and (kind == "mongoose" and i > 3 or kind ~= "mongoose" and i % 2 == 0) and c2 or c
                        m:SetVertexColor(mc[1], mc[2], mc[3]); m:SetRotation(0)
                        m:SetShown(v.edgeOn and i <= v.moteCount)
                    end
                end
                if not v.edgeOn then
                    v.edgeOn = true
                    self.enchDirty = true
                    v.edge:Show(); v.aura:Show()
                    v.edge2:SetShown(v.edge2On or false)
                    for i, m in ipairs(v.motes) do m:SetShown(i <= v.moteCount) end
                end
                self:EnchantGlow(v, p, kind, t)
            end
        end
    end
    self.legLeft = left
end

-- Turning rings and sliding rows: their art follows them.
function Module:PlaceMovers()
    for _, p in ipairs(self.game.movers or EMPTY) do
        local v = p.v
        if v and not p.gone and not v.away then
            if v.brick then Place(v.tex, p.x, p.y) else Place(v.gem, p.x, p.y) end
            Place(v.socket, p.x, p.y)
            -- its shadows go with it, at the offsets AddPeg gave them
            Place(v.shade, p.x + 1, p.y + 1.5)
            Place(v.blob, p.x + 1, p.y + 4.5)
            if p.angle and v.brick then v.shade:SetRotation(K.PegFace(p)); Module.PlaceShine(v.shine, p) end
            if v.glow:IsShown() then Place(v.glow, p.x, p.y) end
            if v.rim:IsShown() then Place(v.rim, p.x, p.y) end
            K.PlaceMarks(v, p.x, p.y)
            if v.edgeOn then Place(v.edge, p.x, p.y); Place(v.edge2, p.x, p.y) end
            if p.angle then
                v.tex:SetRotation(K.PegFace(p))
                v.socket:SetRotation(K.PegFace(p))
                v.rim:SetRotation(K.PegFace(p))
                v.edge:SetRotation(K.PegFace(p))
                v.edge2:SetRotation(K.PegFace(p))
                v.aura:SetRotation(K.PegFace(p))
            end
        end
    end
end

-- Colours change with the shot (a new purple) and with every strike.
function Module:PaintPegs()
    local power = self.powerPegs or {}
    self.powerPegs = power
    wipe(power)
    for _, p in ipairs(self.shown or {}) do
        local v = p.v
        if v then
            if p.gone then
                K.PaintMarks(v, nil, nil, nil, true)
                -- a peg mid-pop is hidden by its own animation when it ends
                if not v.popping then v.tex:Hide(); v.shine:Hide(); v.gem:Hide(); v.glow:Hide(); v.socket:Hide(); v.rim:Hide(); v.shade:Hide(); v.blob:Hide() end
            else
                local c = COLORS[p.kind]
                -- a round peg wears the gem of its quality; a brick takes its colour
                local face = v.brick and v.tex or v.gem
                -- Neutral and Bomb remake a round peg whole (see MOD_ICONS); the rest keep its gem
                local whole = p.mod and K.MOD_FACE[p.mod] and not v.brick
                local tinted = whole and K.MOD_GEM[p.mod]
                local look = (whole and p.mod) or p.kind
                if not v.brick and v.gemKind ~= look then
                    v.gem:SetTexture(ICON .. (tinted or whole and MOD_ICONS[p.mod] or GEMS[p.kind]))
                    v.gem:SetDesaturated(not whole or tinted ~= nil)
                    v.gemKind = look
                end
                -- a Neutral or Bomb brick takes the enhancement's colour instead of a face
                local tint = p.mod and (whole or p.mod == "neutral" or (v.brick and K.MOD_FACE[p.mod]))
                if tint then c = (v.brick and K.BRICK_TINT[p.mod]) or MOD_GLOW[p.mod] end
                -- the setting, remade for an enhancement the gem does not show by itself
                local setMod = p.mod and (not tint or K.MOD_SET[p.mod]) and p.mod or false
                if v.setMod ~= setMod then
                    v.setMod = setMod
                    local setting = K.SettingTex(v, setMod or nil)
                    v.socket:SetTexture(setting); v.rim:SetTexture(setting); v.shade:SetTexture(setting)
                end
                face:SetAlpha((p.mod == "glass" and not p.lit) and K.GLASS_ALPHA or 1)
                if p.lit and p.mod == "bomb" then
                    -- a bomb that has gone off: the one peg left in its blast, burnt out, black and
                    -- ashy, its fuse a dull cinder, only a dying ember's glow under it
                    local ch, set, em = K.CHAR.gem, K.CHAR.setting, K.CHAR.ember
                    face:SetVertexColor(ch[1], ch[2], ch[3])
                    v.socket:SetVertexColor(set[1], set[2], set[3])
                    v.rim:Hide()
                    v.glow:SetVertexColor(em[1], em[2], em[3])
                    v.glow:SetSize(v.halo, v.halo)
                    v.glow:SetAlpha(1)
                    Place(v.glow, p.x, p.y)
                    v.glow:Show()
                elseif p.lit then
                    -- struck: the gem blazes and its setting turns gold
                    if v.brick then
                        v.tex:SetVertexColor(math.min(1, c[1] * 1.15 + 0.1), math.min(1, c[2] * 1.15 + 0.1), math.min(1, c[3] * 1.15 + 0.1))
                    elseif whole and not tinted then
                        v.gem:SetVertexColor(1, 1, 1)
                    else
                        v.gem:SetVertexColor(c[1], c[2], c[3])
                    end
                    v.socket:SetVertexColor(1, 0.86, 0.45)
                    v.rim:SetVertexColor(1, 0.82, 0.35)
                    Place(v.rim, p.x, p.y)
                    v.rim:Show()
                    v.glow:SetVertexColor(c[1], c[2], c[3])
                    v.glow:SetSize(v.halo, v.halo)
                    v.glow:SetAlpha(1)
                    Place(v.glow, p.x, p.y)
                    v.glow:Show()
                else
                    local k = (p.mod == "neutral" or tinted) and 1 or BRIGHT[p.kind] or 1
                    if whole and not tinted then
                        v.gem:SetVertexColor(1, 1, 1)
                    elseif v.brick then v.tex:SetVertexColor(c[1] * k, c[2] * k, c[3] * k) else v.gem:SetVertexColor(c[1] * k, c[2] * k, c[3] * k) end
                    -- the setting's art carries its own metal
                    v.socket:SetVertexColor(1, 1, 1)
                    v.rim:Hide()
                    local g = (whole or (v.brick and tint)) and 0.55 or UNLIT_GLOW[p.kind]
                    v.glow:SetShown(g ~= nil)
                    if g then
                        Place(v.glow, p.x, p.y)
                        v.glow:SetVertexColor(c[1] * g, c[2] * g, c[3] * g)
                        v.glow:SetSize(v.halo, v.halo)
                        v.glow:SetAlpha(1)
                    end
                    if p.kind == "purple" then self.purplePeg = p end
                    if p.marked then
                        -- Hunter's Mark: a red glow round the marked legendary
                        Place(v.glow, p.x, p.y)
                        v.glow:SetVertexColor(1, 0.2, 0.12)
                        v.glow:SetSize(42, 42)
                        v.glow:SetAlpha(0.5)
                        v.glow:Show()
                    end
                    if p.kind == "green" then power[#power + 1] = p end
                end
                local other = v.brick and v.gem or v.tex
                other:Hide()
                face:Show()
                v.socket:Show()
                v.shade:Show()
                v.shine:SetShown(v.brick)
                -- a burnt-out bomb brick has lost its gloss
                local sh = (p.lit and p.mod == "bomb") and K.CHAR.shine or 1
                v.shine:SetVertexColor(sh, sh, sh)
                v.blob:SetShown(not v.brick)
                K.PaintMarks(v, p.kind, p.enchant, p.enchant2, p.lit)
                K.PlaceMarks(v, p.x, p.y)
                -- being dealt or swept: where its move has it
                if v.away then Module.PegAt(p, v, v.awayDy, v.awayA) end
            end
        end
    end
end

-- The free-orb bar ---------------------------------------------------------------

-- The marks sit at 20%, 40% and 72% of the bar, and its end, so none is hidden
-- under the cannon; between them the bar fills evenly with points.
local MARK_AT = { 0.2, 0.4, 0.72, 1 }
-- Classic mode's three marks (25k, 75k, 125k in one shot) are spaced as their points are
K.CLASSIC_MARK_AT = { 0.2, 0.6, 1 }

function Module:FreeMarks()
    return self.game:FreeMarks()
end

-- (the last mark's socket sits just short of the medallion, so the fill meets it there)
function Module:MarkAt(i)
    local list = self.game.classic and K.CLASSIC_MARK_AT or MARK_AT
    if i == #list and self.barW then return (self.barW - 9) / self.barW end
    return list[i] or 1
end

-- How far along the bar this board's points are (0 to 1); in Classic, this shot's.
function Module:FreeFraction()
    local g = self.game
    local onBoard = g:FreeProgress()
    local marks = self:FreeMarks()
    local prevV, prevAt = 0, 0
    for i, v in ipairs(marks) do
        local at = self:MarkAt(i)
        if onBoard < v then return prevAt + (at - prevAt) * (onBoard - prevV) / (v - prevV) end
        prevV, prevAt = v, at
    end
    return 1
end

-- What the bar along the top is for.
function Module:BarTooltip(anchor)
    -- small, and tucked under the orb counter at the bar's end
    GameTooltip:SetOwner(anchor, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint("TOPRIGHT", self.medalRing, "BOTTOMRIGHT", 4, -4)
    if self.game then
        GameTooltip:AddLine(L.AP_ORBS:format(math.max(0, self.game.orbs - (self.orbsInFlight or 0))), 0.75, 0.92, 1)
    end
    GameTooltip:AddLine(L.AP_BAR_TIP, 1, 1, 1)
    GameTooltip:SetScale(0.8)
    GameTooltip:Show()
end

K.MARK_GAP = 4
-- The marks' places and labels, for a new board. The last socket sits just
-- short of the medallion, its label tucked to its left.
function Module:LayoutBar()
    local marks = self:FreeMarks()
    -- (Classic has fewer marks: the sockets past them are put away)
    for i, m in ipairs(self.barMarks) do
        m.unused = marks[i] == nil
        if m.unused then m.glow:Hide(); m.gem:Hide(); m.ring:Hide(); m.label:Hide() end
    end
    for i, v in ipairs(marks) do
        local m = self.barMarks[i]
        if not m then break end
        local x = math.floor(self.barW * self:MarkAt(i))
        local last = i == #marks
        local sx = BAR_X + (last and self.barW - 9 or x)
        Place(m.glow, sx, BAR_MID)
        Place(m.gem, sx, BAR_MID)
        Place(m.ring, sx, BAR_MID)
        m.label:ClearAllPoints()
        if last then
            m.label:SetPoint("TOPRIGHT", self.container, "TOPLEFT", sx + 6, -(BAR_MID + 8))
        else
            m.label:SetPoint("TOP", self.container, "TOPLEFT", sx, -(BAR_MID + 8))
        end
        m.label:SetText(K.BoxNumber(math.floor(v)))
        m.x = sx - BAR_X
        m.last = last
    end
    -- a label that would run into the one after it (they show together on hover) stands just left of it
    local edge = #marks > 0 and self.barMarks[#marks] and BAR_X + self.barMarks[#marks].x + 6 - self.barMarks[#marks].label:GetStringWidth()
    for i = math.min(#marks, #self.barMarks) - 1, 1, -1 do
        local m = self.barMarks[i]
        local w, mid = m.label:GetStringWidth(), BAR_X + m.x
        if mid + w / 2 > edge - K.MARK_GAP then
            m.label:ClearAllPoints()
            m.label:SetPoint("TOPRIGHT", self.container, "TOPLEFT", edge - K.MARK_GAP, -(BAR_MID + 8))
            edge = edge - K.MARK_GAP - w
        else
            edge = mid - w / 2
        end
    end
    self.barShown = 0
    self:ShowMarkLabels()
    self:PaintMarks()
end

-- Only the last mark's number shows always; the others while the bar is hovered.
-- A spent socket's number goes with it.
function Module:ShowMarkLabels()
    local n = #self:FreeMarks()
    for i, m in ipairs(self.barMarks) do
        m.label:SetShown(not m.unused and not m.gone and (i == n or self.barHover == true))
    end
end

-- Has the fill slid past this socket? (An earned socket stays until it does.) The last
-- one also waits for its mark to be scored, not just reached to within a pixel.
function Module:MarkPassed(m)
    if m.last and self:FreeFraction() < 1 then return false end
    return (self.barShown or 0) * self.barW >= (m.x or 0) - 1
end

-- Sockets still to earn wait dark; an earned one's orb has flown to the
-- counter, and the socket leaves the bar as the fill slides past it.
function Module:PaintMarks()
    local g = self.game
    for i, m in ipairs(self.barMarks) do
        -- grey until the fill slides past the line; then it (and its number) turns gold and stays
        local on = not m.unused and self:MarkPassed(m)
        m.passed = on
        m.gem:SetVertexColor(0.16, 0.14, 0.2)
        m.ring:SetDesaturated(not on)
        if on then
            m.ring:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
            m.ring:SetAlpha(1)
            m.label:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
        else
            m.ring:SetVertexColor(1, 1, 1)
            m.ring:SetAlpha(0.7)
            m.label:SetTextColor(0.6, 0.6, 0.6)
        end
        m.glow:SetAlpha(0)
        m.gem:SetShown(false); m.glow:SetShown(false)
        m.ring:SetShown(not m.unused)
    end
    self:ShowMarkLabels()
    if self.barTinted then self.barFill:SetVertexColor(XP_PURPLE[1], XP_PURPLE[2], XP_PURPLE[3]) end
end

-- Every frame: the fill slides toward where the points are, its edge glowing
-- and throwing sparks while it moves.
function Module:UpdateBar(dt)
    local target = self:FreeFraction()
    -- while a shot's score is still flying in, the bar waits where it was
    local hold = self.barHold
    if hold then target = math.min(target, hold.frac) end
    local shown = self.barShown or 0
    if math.abs(target - shown) < 0.001 then
        shown = target
    else
        shown = shown + (target - shown) * math.min(1, dt * 7)
    end
    self.barShown = shown
    local w = self.barW * shown
    -- an earned socket goes the moment the fill's edge passes it
    for _, m in ipairs(self.barMarks) do
        if not m.unused and (m.passed or false) ~= self:MarkPassed(m) then self:PaintMarks(); break end
    end
    self.barFill:SetShown(w >= 1)
    if w >= 1 then self.barFill:SetWidth(w) end
    local moving = target - shown > 0.002
    self.barEdge:SetShown(w >= 1 and shown < 0.999)
    if w >= 1 then
        Place(self.barEdge, BAR_X + w, BAR_MID)
        self.barEdge:SetAlpha(moving and 1 or (0.45 + 0.25 * math.sin(GetTime() * 4)))
    end
    if moving then
        self.barSpark = (self.barSpark or 0) + dt
        if self.barSpark > 0.04 then
            self.barSpark = 0
            self:Sparks(self:FX(BAR_X + w), self:FY(BAR_MID), 1, GOLD)
        end
    end
end

-- Orbs earned ------------------------------------------------------------------------


-- An orb earned at (x, y) flies to the counter; the counter counts it when it lands.
-- The multiplier went up: the legendary that did it says so, a gold spark
-- flies to the counter, and the counter swells and flashes as it lands.
local MULT_X, MULT_Y = 98, 46
function Module:MultiplierUp(x, y, m, gained)
    -- silent: the legendary's own hit is the sound
    -- the flat Mult it gave, a red +N like a peg's blue +N of Base
    local n = math.floor((gained or 1) * 10 + 0.5) / 10
    self:FloatText(x, y - 26, L.AP_MULT_UP:format(n), 18, KIND_COLORS["+"], 34, 1.4)
    if #self.effects > MAX_EFFECTS then return end
    local spark = self.fxPool.Acquire()
    spark:SetTexture(Media.Tex("glow"))
    spark:SetBlendMode("ADD")
    spark:SetVertexColor(1, 0.6, 0.15)
    spark:SetSize(26, 26)
    spark:Show()
    local MULT_X, MULT_Y = self:FX(MULT_X), self:FY(MULT_Y)
    local life, cx, cy = 0.5, (x + MULT_X) / 2 - 30, math.min(y, MULT_Y) - 30
    local landed = false
    self.beatsFlying = (self.beatsFlying or 0) + 1
    self:AddEffect(function(e)
        local p = e.t / life
        if p < 1 then
            local u = 1 - p
            Place(spark, u * u * x + 2 * u * p * cx + p * p * MULT_X, u * u * y + 2 * u * p * cy + p * p * MULT_Y)
            if math.random() < 0.6 then self:Mote(u * u * x + 2 * u * p * cx + p * p * MULT_X, u * u * y + 2 * u * p * cy + p * p * MULT_Y, COLORS.orange) end
            return true
        end
        if not landed then
            landed = true
            self.beatsFlying = math.max(0, self.beatsFlying - 1)
            self.fxPool.Release(spark)
            self:Sparks(MULT_X, MULT_Y, 8, COLORS.orange)
        end
        -- the counter swells, white-hot (UpdateMult carries it on)
        self.multBoost = 1
        return false
    end)
end

-- A step's number, short: 4, 0.6, 1.25 (no trailing zeros).
local function Short(n)
    if n >= 1e6 or n ~= n then return ns.FormatNumber(n) end
    local s = ("%.2f"):format(n):gsub("0+$", ""):gsub("%.$", "")
    return s
end

-- One step as it reads in a pop or the hover: "+4" for flat base and added
-- multiplier, "×2" for multiplied in.
local function StepText(kind, v)
    if kind == "times" then return TIMES .. Short(v) end
    return (v < 0 and "" or "+") .. Short(v)
end

-- The flight: every peg struck (or happening that adds
-- Base) sends its Base INTO the blue box. A small blue "+n" pops where it happened
-- (only a blue spark where the peg already shows its own score), then is drawn in,
-- faster as it nears; the box counts it as it lands and punches.
K.FEED_POP, K.FEED_FLY, K.FEED_MAX = 0.1, 0.36, 28
function Module:ChipFeed(n, x, y, quiet)
    if not n or n <= 0 then return end
    self.chipsFlying = (self.chipsFlying or 0) + n
    local shot = self.shotId
    local function land()
        if self.shotId ~= shot then return end
        self.chipsFlying = math.max(0, (self.chipsFlying or 0) - n)
        self.basePop = math.min(1, (self.basePop or 0) + 0.5)
    end
    if not x or (self.feeding or 0) >= K.FEED_MAX or #self.effects > MAX_EFFECTS then land(); return end
    self.feeding = (self.feeding or 0) + 1
    local fs, spark
    if not quiet then
        fs = self.textPool.Acquire()
        fs:SetFont(Friz(), 12, "OUTLINE")
        fs:SetShadowColor(0, 0, 0, 0.9)
        fs:SetShadowOffset(1, -1)
        fs:SetTextColor(KIND_COLORS.F[1], KIND_COLORS.F[2], KIND_COLORS.F[3])
        fs:SetText("+" .. ns.FormatNumber(n))
        fs:SetAlpha(1)
        fs:Show()
    end
    spark = self.fxPool.Acquire()
    spark:SetTexture(GAME_GLOW)
    spark:SetBlendMode("ADD")
    spark:SetVertexColor(KIND_COLORS.F[1], KIND_COLORS.F[2], KIND_COLORS.F[3])
    spark:SetAlpha(quiet and 1 or 0.6)
    spark:Show()
    local sx, sy = x, y - 12
    self:AddEffect(function(e)
        local tx, ty = self:ToField(self.multX)
        if not tx then tx, ty = self:FX(40), self:FY(MULT_Y) end
        if e.t >= K.FEED_POP + K.FEED_FLY then
            if fs then
                if fs.SetTextScale then fs:SetTextScale(1) end
                self.textPool.Release(fs)
            end
            spark:SetAlpha(1)
            self.fxPool.Release(spark)
            self.feeding = math.max(0, (self.feeding or 1) - 1)
            land()
            return false
        end
        local px, py, scale
        if e.t < K.FEED_POP then
            -- it pops where it happened
            px, py = sx, sy
            scale = 1.5 - 0.5 * e.t / K.FEED_POP
        else
            -- then is drawn in: slow to leave, quick to arrive, shrinking into the box
            local p = (e.t - K.FEED_POP) / K.FEED_FLY
            local k = p * p
            local u = 1 - k
            local cx, cy = sx + (tx - sx) * 0.15, ty + (sy - ty) * 0.35
            px = u * u * sx + 2 * u * k * cx + k * k * tx
            py = u * u * sy + 2 * u * k * cy + k * k * ty
            scale = 1 - 0.35 * k
            if math.random() < 0.35 then self:Mote(px, py, KIND_COLORS.F) end
        end
        if fs then
            if fs.SetTextScale then fs:SetTextScale(scale) end
            Place(fs, px, py)
        end
        Place(spark, px, py)
        local s = (quiet and 16 or 22) * scale
        spark:SetSize(s, s)
        return true
    end)
end

-- The multiplier beat ----------------------------------------------------------
-- A buff's number pops over its slot on the bar (the slot flares), hangs a beat,
-- then is drawn into the Mult box and lands with a slam: the counter shakes, swells
-- and flares, and a chime rings, each one higher than the last. A x is bigger, on a
-- red badge rimmed in gold; a + is a red number.
K.BEAT_POP, K.BEAT_FLY = 0.16, 0.24

-- Where a region is, in the field's own coordinates.
function Module:ToField(region)
    local fx = self.fxLayer
    local cx, cy = region:GetCenter()
    local fl, ft = fx:GetLeft(), fx:GetTop()
    if not (cx and fl and ft) then return end
    local es, fs = region:GetEffectiveScale(), fx:GetEffectiveScale()
    return (cx * es - fl * fs) / fs, (ft * fs - cy * es) / fs
end

function Module:MultPos()
    local x, y = self:ToField(self.multText)
    if x then return x, y end
    return self:FX(MULT_X), self:FY(MULT_Y)
end

function Module:Later(delay, fn)
    self:AddEffect(function(e)
        if e.t < delay then return true end
        fn()
        return false
    end)
end

function Module:MultSlam(power)
    self.slam = math.max(self.slam or 0, power)
end

-- a flat or (+) box lands: a soft wooden tok, the next note up for each box in the shot (to the
-- top note and held there); boxes landing close together play the half-volume copies
K.TOK_NOTES, K.TOK_GAP, K.TOK_DUCK = 8, 0.04, 0.15
function Module:BeatSound(isX)
    -- an (x) joining the Mult box rings like a multishot
    if isX then Sound("multishot"); return end
    if Muted() then return end
    local now = GetTime()
    local last = self.tokAt or 0
    if now - last < K.TOK_GAP then return end
    self.tokAt = now
    self.beatNote = math.min(K.TOK_NOTES, (self.beatNote or 0) + 1)
    Media.Play(("pegs/sounds/tok%02d"):format(self.beatNote) .. (now - last < K.TOK_DUCK and "s" or ""))
end

-- A flying box in the counter's boxes' dress: two drop shadows, the fill (coloured by the
-- caller, as `fill`), darker toward the foot, a sheen along the top, the bronze tooltip rim,
-- and a top layer the number rides on. Sized and placed as a whole each frame.
function Module:FlyBox(scale)
    if not self.boxPool then
        local fxLayer = self.fxLayer
        self.boxPool = Media.Pool(function()
            local b = CreateFrame("Frame", nil, fxLayer)
            b.drop = {}
            for i, d in ipairs({ { 1, 2, 1, 0.45 }, { 2, 3, 3, 0.15 } }) do
                local t = b:CreateTexture(nil, "BACKGROUND", nil, i == 1 and 1 or 0)
                t:SetColorTexture(0, 0, 0, d[4])
                t:SetPoint("TOPLEFT", b, "TOPLEFT", d[1] - d[3], -d[2] + d[3])
                t:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", d[1] + d[3], -d[2] - d[3])
                b.drop[i] = t
            end
            b.fill = b:CreateTexture(nil, "BACKGROUND", nil, 2)
            b.fill:SetTexture(GAME_FILL)
            b.fill:SetAllPoints()
            local shade = b:CreateTexture(nil, "BACKGROUND", nil, 3)
            shade:SetPoint("TOPLEFT", b, "LEFT")
            shade:SetPoint("BOTTOMRIGHT")
            shade:SetColorTexture(0, 0, 0, 0.28)
            local sheen = b:CreateTexture(nil, "BACKGROUND", nil, 3)
            sheen:SetPoint("TOPLEFT", 1, -1)
            sheen:SetPoint("TOPRIGHT", -1, -1)
            sheen:SetHeight(2)
            sheen:SetColorTexture(1, 1, 1, 0.12)
            b.border = ns.NewBorder(b)
            b.top = CreateFrame("Frame", nil, b)
            b.top:SetAllPoints()
            b:Hide()
            return b
        end, function(b)
            b:Hide(); b:SetAlpha(1)
            for _, d in ipairs(b.drop) do d:SetAlpha(1) end
        end)
    end
    local b = self.boxPool.Acquire()
    local heat = self.heatColor or BRONZE_HOT[1]
    ns.ApplyBorder(b.border, b, "tooltip", 0.5 * K.zoom * (scale or 1), 2 * (scale or 1), { r = heat[1], g = heat[2], b = heat[3] })
    b.border:Show()
    b:SetSize(10, 10)
    return b
end

-- `opts` (optional): fromX/fromY a place to rise from instead of the buff's slot,
-- keys the slots to flare, onStart called as it sets off, to (a function giving x, y)
-- a place to land other than the Mult box (onLand then does the landing's show),
-- pop/fly its own timing, box to dress a + in a box too (blue for Base, red for Mult),
-- linger to hang that long over the slot, shaking, before it flies, lift to rise that
-- much higher. Returns the effect: set its `hurry` and it sets off at once.
function Module:MultBeat(key, kind, value, delay, onLand, opts)
    -- the tally's slam waits till every beat in the air has landed (see BeatsFlying)
    self.beatsFlying = (self.beatsFlying or 0) + 1
    local inLand = onLand
    onLand = function()
        self.beatsFlying = math.max(0, self.beatsFlying - 1)
        if inLand then inLand() end
    end
    if #self.effects > MAX_EFFECTS then
        local o = opts or EMPTY
        self:Later(delay + (o.pop or K.BEAT_POP) + (o.fly or K.BEAT_FLY), function()
            if o.onStart then o.onStart() end
            onLand()
        end)
        return
    end
    local isX = kind == "times"
    local boxed = isX or (opts and opts.box)
    local size = (opts and opts.size) or (isX and math.floor(15 + 4 * math.min(3, math.log(math.max(1, value)) / math.log(2)) + 0.5) or 13)
    -- a buff's box over the bar is drawn smaller than the counter's: it only marks the hit
    local boxScale = opts and opts.box and K.BUFF_BOX_SCALE or 1
    size = math.max(K.BUFF_BOX_MIN_FONT, math.floor(size * boxScale + 0.5))
    local c = (opts and opts.color) or boxed and { 1, 1, 1 } or (kind == "flat" and KIND_COLORS.F) or KIND_COLORS["+"]
    local fs = self.textPool.Acquire()
    fs:SetFont(Friz(), size, "OUTLINE")
    fs:SetShadowColor(0, 0, 0, 0.9)
    fs:SetShadowOffset(1, -1)
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetText(opts and opts.text or StepText(kind, value))
    fs:SetAlpha(1)
    fs:Hide()
    local chip, bc
    if boxed then
        -- the flying box is dressed as the counter's boxes are: bronze rim, shade, sheen, shadow
        chip = self:FlyBox(boxScale)
        bc = isX and K.TICK_RED or (kind == "flat" and CHIPS_BLUE) or MULT_RED
        chip.fill:SetVertexColor(bc[1] * BOX_DIM, bc[2] * BOX_DIM, bc[3] * BOX_DIM, 1)
    end
    opts = opts or EMPTY
    -- a buff's box has already shown its number over the slot: what flies up is only a glow
    local spark
    if opts.box then
        spark = self.fxPool.Acquire()
        spark:SetDrawLayer("OVERLAY", 2)
        spark:SetTexture(GAME_GLOW)
        spark:SetBlendMode("ADD")
        spark:Hide()
    end
    -- an x box flies on the layer over the counter's boxes, so it stays in sight till it lands
    local lifted = boxed and self.flyLayer and { fs, chip, spark }
    if lifted then
        for _, r in ipairs(lifted) do r:SetParent(self.flyLayer); r.placeParent = self.flyLayer end
    end
    if chip then
        -- the number rides on the box's top layer (a frame draws over its parent's own text)
        local layer = chip:GetParent()
        chip:SetFrameLevel(layer:GetFrameLevel() + 1)
        chip.border:SetFrameLevel(layer:GetFrameLevel() + 2)
        chip.top:SetFrameLevel(layer:GetFrameLevel() + 3)
        fs:SetParent(chip.top); fs.placeParent = layer
    end
    local to = opts.to
    -- a buff's box (BuffBox) is calm: a fraction of the travel, shake and speed
    local calm = opts.box and 0.125 or 1
    local pace = opts.box and 1 / 3 or 1
    local POP, FLY, HOLD = opts.pop or K.BEAT_POP / pace, opts.fly or K.BEAT_FLY / pace, opts.linger or 0
    local function target()
        if to then
            local x, y = to()
            if x then return x, y end
        end
        return self:MultPos()
    end
    local sx, sy = opts.fromX, opts.fromY
    local mx, my = target()
    -- the slot (or the counter) stays put in the window while the shot camera moves the field
    -- under it, so where it rises from is read again every frame (an empty `fromX` only)
    local function rise()
        local x, y = self:SlotPos(key)
        -- a buff with no slot (an enchantment) rises from under the counter
        if x then return x, y - 30 * (opts.box and 0.125 or 1) - (opts.lift or 0) end
        x, y = target()
        return x + 24, y + 46
    end
    local fromSlot = not sx
    if fromSlot then sx, sy = rise() end
    local trail = opts.color or isX and { 1, 0.5, 0.3 } or (kind == "flat" and KIND_COLORS.F) or KIND_COLORS["+"]
    local function release()
        if lifted then
            for _, r in ipairs(lifted) do r:SetParent(self.fxLayer); r.placeParent = self.fxLayer end
        end
        if chip then
            fs:SetParent(self.fxLayer); fs.placeParent = self.fxLayer
            chip:SetParent(self.fxLayer); chip.placeParent = self.fxLayer
            self.boxPool.Release(chip)
        end
        if fs.SetTextScale then fs:SetTextScale(1) end
        self.textPool.Release(fs)
        if spark then
            spark:SetDrawLayer("OVERLAY"); spark:SetAlpha(1)
            spark:SetVertexColor(1, 1, 1, 1)
            self.fxPool.Release(spark)
        end
    end
    return self:AddEffect(function(e)
        local t = e.t - delay
        if t < 0 then return true end
        if fromSlot then sx, sy = rise() end
        if not e.started then
            e.started = true
            fs:Show()
            if chip then chip:Show() end
            if opts.keys then
                for _, k in ipairs(opts.keys) do self:FlashBuff(k) end
            else
                self:FlashBuff(key)
            end
            if opts.onStart then opts.onStart() end
            if not (opts.fromX or opts.quiet) then self:Sparks(sx, sy + 20, isX and 6 or 3, trail, 0.7) end
        end
        -- hurried (its buff came again): it sets off from where it stands
        if e.hurry and not e.flyAt then e.flyAt = math.min(POP + HOLD, t) end
        local flyAt = e.flyAt or (POP + HOLD)
        if t >= flyAt + FLY then
            e.landed = true
            release()
            if not opts.quiet then self:BeatSound(isX) end
            local lx, ly = target()
            if to then
                self:Sparks(lx, ly, opts.quiet and 2 or 4, { 1, 0.75, 0.5 }, 0.6)
            elseif isX then
                self:MultSlam(math.min(1.1, 0.6 + 0.12 * math.log(math.max(1, value)) / math.log(2)))
                self:Sparks(lx, ly, 12, { 1, 0.85, 0.5 }, 1.3)
                self:Burst(lx, ly, { 1, 0.6, 0.4 }, 1.1)
            else
                self:MultSlam(0.35)
                self:Sparks(lx, ly, 5, KIND_COLORS["+"])
            end
            if onLand then onLand() end
            return false
        end
        local x, y, scale
        if t < POP and t < flyAt then
            -- it pops over the slot, swelling in
            local q = t / POP
            x, y = sx, sy + (opts.fromX and 6 or -6) * calm * q
            scale = q < 0.5 and (0.6 + 1.4 * q / 0.5) or (1.3 - 0.3 * (q - 0.5) / 0.5)
            scale = 1 + (scale - 1) * calm
        elseif t < flyAt then
            -- it hangs over the slot a moment, shaking (hardest as it arrives) and throbbing
            local q = (t - POP) / math.max(0.01, HOLD)
            local amp = 2.4 * calm * (1 - 0.6 * q) * K.zoom
            x = sx + math.sin(t * 55 * calm) * amp
            y = sy + (opts.fromX and 6 or -6) * calm + math.cos(t * 43 * calm) * amp * 0.5
            scale = 1 + 0.07 * calm * math.sin(t * 18 * calm)
        else
            -- then is drawn into the box (the box may have moved as its number grew),
            -- from wherever it stood when it set off
            mx, my = target()
            if not e.fromX then
                -- (kept in the window's units: the shot camera may move the field mid-flight)
                local x, y = e.lx or sx, e.ly or (opts.fromX and sy + 6 or sy - 6)
                e.fromX, e.fromY = (x - K.viewAx) / K.viewZ, (y - K.viewAy) / K.viewZ
            end
            local p = (t - flyAt) / FLY
            local k = p * p
            local u = 1 - k
            local sx, fy = self:FX(e.fromX), self:FY(e.fromY)
            -- a box from beside the counter swings in underhand (the plate is too near the top
            -- for an arc over it); one from the tray below arcs in over the top
            local cx, cy = sx + (mx - sx) * 0.2, math.min(fy, my) - 30 * calm
            if opts.fromX then cy = math.max(fy, my) + 30 * calm end
            x = u * u * sx + 2 * u * k * cx + k * k * mx
            y = u * u * fy + 2 * u * k * cy + k * k * my
            scale = 1 - 0.25 * k
            if math.random() < (opts.quiet and 0.25 or 0.7) then self:Mote(x, y, trail) end
        end
        if t < flyAt then e.lx, e.ly = x, y end
        local function draw(bs)
            if fs.SetTextScale then fs:SetTextScale(bs) end
            Place(fs, x, y)
            if chip then
                -- padded like the counter's boxes; the rim only while the box is big enough to carry it
                local pad = opts.box and K.BUFF_BOX_PAD or (12 * boxScale + size * 0.35)
                local w, h = ((fs:GetStringWidth() or 20) + pad * K.zoom) * bs,
                    (size + 8 * boxScale + size * 0.2) * K.zoom * bs
                Place(chip, x, y); chip:SetSize(w, h)
                chip.border:SetShown(bs > 0.55)
            end
        end
        if spark and t >= flyAt then
            -- as it sets off the box shrinks, white-hot, into its glow; only the glow reaches the counter
            local q = math.min(1, (t - flyAt) / (FLY * K.BOX_SHRINK))
            local k = 1 - (1 - q) ^ 2
            if not e.glowing then
                e.glowing = true
                spark:SetVertexColor(trail[1], trail[2], trail[3])
                spark:Show()
            end
            if q < 1 then
                draw(scale * (1 - 0.9 * k))
                local a = 1 - q * q
                fs:SetAlpha(chip and 1 or a)     -- on a box it fades with the box
                if chip then
                    local hot = 0.7 * k
                    chip.fill:SetVertexColor((bc[1] + (1 - bc[1]) * hot) * BOX_DIM, (bc[2] + (1 - bc[2]) * hot) * BOX_DIM,
                        (bc[3] + (1 - bc[3]) * hot) * BOX_DIM, 1)
                    chip:SetAlpha(a)
                    for _, d in ipairs(chip.drop) do d:SetAlpha(1 - k) end
                end
            elseif not e.shrunk then
                e.shrunk = true
                fs:Hide()
                if chip then chip:Hide() end
            end
            Place(spark, x, y)
            local s = 20 * K.zoom * scale * (0.35 + 0.65 * k)
            spark:SetSize(s, s)
            spark:SetAlpha(0.4 + 0.6 * k)
            return true
        end
        draw(scale)
        return true
    end, true)
end

-- A buff's number in its shot: a box (blue +Base, red +Mult, red x) springs out of its
-- slot, hangs there shaking a moment, then flies to the counter. Should the buff come
-- again, the box still hanging sets off at once to make way. A buff giving two kinds at
-- once stacks the second box over the first. Returns false for a buff not on the bar.
K.BOX_LINGER = 0.425
K.BUFF_BOX_SCALE, K.BUFF_BOX_MIN_FONT = 0.78, 11  -- its size against the counter's boxes, and a floor for its number
K.BUFF_BOX_PAD = 4                               -- its side padding: kept tight so the box stays narrow
K.BOX_SHRINK = 0.35     -- of its flight: how long a box takes to shrink into its glow
function Module:BuffBox(key, kind, value, onLand, opts)
    if not self:SlotPos(key) then return false end
    local boxes = self.buffBoxes or {}
    self.buffBoxes = boxes
    local id = key .. ":" .. kind
    if boxes[id] then boxes[id].hurry = true end
    local lift = 0
    for other, e in pairs(boxes) do
        if e.landed then boxes[other] = nil
        elseif other ~= id and other:sub(1, #key + 1) == key .. ":" and not e.flyAt then lift = lift + 5 end
    end
    opts = opts or {}
    opts.box, opts.linger, opts.lift = true, K.BOX_LINGER, lift
    boxes[id] = self:MultBeat(key, kind, value, 0, onLand, opts) or nil
    if boxes[id] then boxes[id].kept = true end        -- looked at after it lands
    return true
end

-- The running Mult a shot shows: each hit's, in turn, once the boxes it sent have landed.
function Module:PumpRun()
    local q = self.runQueue
    while q and q[1] and q[1].wait <= 0 do
        self.liveRun = q[1].run
        table.remove(q, 1)
    end
end

-- Every box still hanging sets off now (the shot is being tallied).
function Module:HurryBoxes()
    for id, e in pairs(self.buffBoxes or EMPTY) do
        e.hurry = true
        self.buffBoxes[id] = nil
    end
end

-- The slot of a held buff, in the field's coordinates (nil if it is not on the bar).
function Module:SlotPos(key)
    local b = key and self.trayByKey and self.trayByKey[key]
    if not (b and b:IsVisible() and self.fxLayer) then return end
    return self:ToField(b)
end

local function TintBorder(b, r, g, bl)
    for _, t in pairs(b.nine) do t:SetVertexColor(r, g, bl) end
end

-- The x boxes --------------------------------------------------------------------
-- Beside the red box, a small box in the same dress for each x working now, in the
-- order they apply: a new x (or one that grew) flies from its buff's slot into its
-- box, which swells. In the tally they slide together into the first, which
-- multiplies up as each arrives (they all apply after the +s, so their product is
-- exact), and that one number flies into the Mult.
K.TICK_MAX, K.TICK_GAP = 8, 17
K.TICK_PAD_X, K.TICK_PAD_Y, K.TICK_EDGE = 6, 4, 0.55
-- a box's text size by its figure: small at x2, growing on a log curve to x16
local function TickSize(v)
    local grow = math.log(math.max(1, v)) / math.log(2)
    return math.floor(math.min(16, 11 + 1.25 * grow) + 0.5)
end
function Module:TickChip(i)
    local c = self.ticks[i]
    if c then return c end
    local hud = self.hud
    local slotFs = self.MakeSlot(10)
    slotFs:SetParent(hud)
    -- the first sits clear of the red box's padding; the rest close behind it
    local prev = i == 1 and self.multSlot or self:TickChip(i - 1).slot
    slotFs:SetPoint("LEFT", prev, "RIGHT", i == 1 and 9 + K.TICK_PAD_X + 8 or K.TICK_GAP, 0)
    local text = hud:CreateFontString(nil, "OVERLAY")
    text:SetFont(Friz(), 10, "OUTLINE")
    text:SetTextColor(1, 1, 1)
    text:SetPoint("CENTER", slotFs, "CENTER")
    text:Hide()
    local _, fill, border = self.MakeBox(slotFs, K.TICK_RED, K.TICK_PAD_X, K.TICK_PAD_Y, K.TICK_EDGE)
    c = { slot = slotFs, text = text, fill = fill, border = border, a = 0, pop = 0 }
    -- hover for the buff behind it (it never takes a click: that is a shot)
    local tip = CreateFrame("Frame", nil, hud)
    tip:SetAllPoints(fill)
    if tip.SetMouseClickEnabled then
        tip:EnableMouse(true)
        tip:SetMouseClickEnabled(false)
        tip:SetScript("OnEnter", function(f)
            if not c.key or c.a <= 0 then return end
            GameTooltip:SetOwner(f, "ANCHOR_BOTTOM")
            local name = Game.BUFF_BY_KEY[c.key] and L["AP_B_" .. c.key:upper()] or c.key
            GameTooltip:AddDoubleLine(name, StepText("times", c.value or 1), 1, 1, 1, 1, 0.45, 0.4)
            GameTooltip:Show()
        end)
        tip:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    if self.heatColor then TintBorder(border, self.heatColor[1], self.heatColor[2], self.heatColor[3]) end
    self.ticks[i] = c
    return c
end

function Module:TickPos(i)
    local c = self.ticks[i]
    if c then return self:ToField(c.slot) end
end

-- Set the boxes to these x steps: each new or grown one flies in from its slot
-- unless `quiet` (the tally sets them as they are, at once).
function Module:SetTicks(list, quiet)
    for i = 1, math.max(#list, #self.ticks) do
        local st = list[i]
        if i > K.TICK_MAX then break end
        local c = st and self:TickChip(i) or self.ticks[i]
        if st then
            local grew = c.key ~= st.key or (c.value or 1) < st.value
            local changed = grew or c.value ~= st.value
            c.key, c.value, c.on = st.key, st.value, true
            if changed then
                if grew and not quiet and self.multBoxesShown then
                    -- hidden until its number lands in it
                    c.pending = (c.pending or 0) + 1
                    local function land()
                        c.pending = math.max(0, (c.pending or 1) - 1)
                        c.pop = 0.8
                    end
                    local o = { to = function() return self:TickPos(i) end, quiet = true, size = TickSize(st.value) + 1,
                        pop = 0.1, fly = 0.3 }
                    if not self:BuffBox(st.key, "times", st.value, land, o) then
                        self:MultBeat(st.key, "times", st.value, 0, land, o)
                    end
                else
                    c.pop = math.max(c.pop, 0.4)
                end
            end
        elseif c then
            c.on, c.key, c.value = false, nil, nil
        end
    end
end

function Module:UpdateTicker(dt)
    if not self.ticks then return end
    -- what is working now (the tally holds the boxes it set off with)
    self.tickT = (self.tickT or 0) + dt
    -- once a shot is tallied its boxes stay away until the game is back at the aim (the
    -- board's close and the next board's build would only flash the old steps)
    local held = self.tallied and not self.tally and self.game.state ~= "AIM"
    if held then
        self.tickT, self.tickQuiet = 1, true
    elseif self.tickT >= 0.12 and not self.tally then
        self.tickT = 0
        local _, _, steps = self.game:DisplayState(true)
        local list = {}
        for _, st in ipairs(steps or EMPTY) do
            if st.kind == "times" and math.abs(st.value - 1) > 0.0001 then list[#list + 1] = st end
        end
        self:SetTicks(list, self.tickQuiet)
        self.tickQuiet = nil
    end
    for _, c in ipairs(self.ticks) do
        local on = c.on and (c.pending or 0) == 0 and not c.gone and not held and self.multBoxesShown
        local a = on and math.min(1, c.a + dt * 8) or math.max(0, c.a - dt * 8)
        if a ~= c.a then
            if c.a <= 0 and a > 0 then
                c.fill:Show(); c.text:Show()
                for _, part in ipairs(c.fill.parts) do part:Show() end
                c.pop = math.max(c.pop, 1)
            end
            c.a = a
            c.fill:SetAlpha(a); c.text:SetAlpha(a)
            for _, part in ipairs(c.fill.parts) do part:SetAlpha(a) end
            if a <= 0 then
                c.fill:Hide(); c.text:Hide()
                for _, part in ipairs(c.fill.parts) do part:Hide() end
            end
        end
        if c.a > 0 and c.value then
            local str = StepText("times", c.value)
            if c.str ~= str then
                c.str = str
                -- the bigger the figure, the bigger the box
                local size = TickSize(c.value)
                if c.size ~= size then
                    c.size = size
                    local outline = size >= 12 and "THICKOUTLINE" or "OUTLINE"
                    c.text:SetFont(Friz(), size, outline); c.slot:SetFont(Friz(), size, outline)
                end
                c.text:SetText(str); c.slot:SetText(str)
            end
            local pop = math.max(0, c.pop - dt * 3)
            c.pop = pop
            self:BoxBulge(c.fill, c.text, 2 * pop, 1 * pop)
            if c.text.SetTextScale then c.text:SetTextScale(1 + 0.2 * pop) end
            c.fill:SetVertexColor((K.TICK_RED[1] + (1 - K.TICK_RED[1]) * pop * 0.6) * BOX_DIM,
                (K.TICK_RED[2] + (1 - K.TICK_RED[2]) * pop * 0.6) * BOX_DIM, (K.TICK_RED[3] + (1 - K.TICK_RED[3]) * pop * 0.6) * BOX_DIM, 1)
        end
    end
end

-- The tally's x beat: the boxes slide into the first one by one, each adding to it
-- with a swell (x buffs add what each gives above x1: two x3 make x5); then that one flies into the
-- Mult. Returns how long the merge takes.
K.MERGE_GAP, K.MERGE_FLY = 0.12, 0.16
function Module:MergeTime(n)
    return n > 1 and ((n - 2) * K.MERGE_GAP + 0.04 + K.MERGE_FLY + 0.06) or 0
end

function Module:MergeTicks(s, delay)
    local ticks = self.ticks
    local n = math.min(#s.list, K.TICK_MAX)
    self:SetTicks(s.list, true)
    local first = ticks[1]
    if first then first.value = s.list[1].value end
    for i = 2, n do
        local c, st = ticks[i], s.list[i]
        local x, y = self:TickPos(i)
        self:MultBeat(st.key, "times", st.value, delay + (i - 2) * K.MERGE_GAP, function()
            first.value = (first.value or 1) + (st.value - 1)
            first.pop = 1
        end, { fromX = x, fromY = y, keys = { st.key }, pop = 0.04, fly = K.MERGE_FLY, size = TickSize(st.value),
            quiet = true, to = function() return self:TickPos(1) end, onStart = function() c.gone = true end })
    end
    -- any past the boxes there are room for go straight into the first
    for i = n + 1, #s.list do first.value = (first.value or 1) + (s.list[i].value - 1) end
    local x, y = self:TickPos(1)
    self:MultBeat(s.key, "times", s.value, delay + self:MergeTime(n), nil, { fromX = x, fromY = y, keys = s.keys,
        onStart = function() first.gone = true end })
end

-- The tally ----------------------------------------------------------------------
-- The shot is scored in beats:
--   lock    the Base box punches: what the orb gathered is in
--   mult    each buff along the bar fires in turn, its + or x drawn into the Mult
--   slam    the "x" between the boxes flares gold: Base meets Mult
--   count   the score counts up on a bronze plate under the boxes, its colour
--           climbing the item qualities; on a big one the boxes' bronze runs to fire
--   launch  it flies up into the free-orb bar, and the boxes drain for the next shot
-- Holding left click hurries it along (K.TALLY_HURRY); its times run on the tally's clock.

-- A score's rarity, in item qualities, by how much of this board's free-orb bar it
-- would fill on its own (0 to 1, the marks at MARK_AT). Short of the first threshold
-- it runs from junk grey through common white to uncommon green; then rare, epic, and
-- legendary only for a shot that fills the whole bar by itself.
-- Returns its tier (0 junk/common, 1 uncommon, 2 rare, 3 epic, 4 legendary) and colour.
K.SCORE_LOW = { { 0, { 0.62, 0.62, 0.62 } }, { 0.08, { 0.62, 0.62, 0.62 } }, { 0.15, { 1, 1, 1 } },
    { 0.25, RARITY_COLORS.uncommon } }
K.SCORE_UNCOMMON = 0.25     -- of the bar: green from here
K.SCORE_AT = { 0.5, 0.75, 0.95 }   -- of the bar: rare, epic, legendary
K.SCORE_HIGH = { RARITY_COLORS.rare, RARITY_COLORS.epic, RARITY_COLORS.legendary }
local RARITY_NAMES = { "uncommon", "rare", "epic", "legendary" }
local function ScoreRarity(points, marks)
    -- the points as a share of the bar, filling evenly between its marks
    local at = #marks == #K.CLASSIC_MARK_AT and K.CLASSIC_MARK_AT or MARK_AT
    local r, prevV, prevAt = 1, 0, 0
    for i, v in ipairs(marks) do
        if points < v then r = prevAt + (at[i] - prevAt) * (points - prevV) / math.max(1, v - prevV); break end
        prevV, prevAt = v, at[i]
    end
    local reached = 0
    for i, v in ipairs(K.SCORE_AT) do
        if r >= v then reached = i end
    end
    if reached > 0 then
        local c = K.SCORE_HIGH[reached]
        return reached + 1, c[1], c[2], c[3]
    end
    local prev = K.SCORE_LOW[1]
    for i = 2, #K.SCORE_LOW do
        local nxt = K.SCORE_LOW[i]
        if r < nxt[1] then
            local k = (r - prev[1]) / (nxt[1] - prev[1])
            local a, b = prev[2], nxt[2]
            return 0, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k
        end
        prev = nxt
    end
    local c = prev[2]
    return r >= K.SCORE_UNCOMMON and 1 or 0, c[1], c[2], c[3]
end
local function ScoreColor(points, marks)
    local _, r, g, b = ScoreRarity(points, marks)
    return r, g, b
end

K.STEEL_BEATS, K.STEEL_COLOR = 8, { 0.78, 0.85, 0.95 }
K.TALLY_LOCK, K.TALLY_SLAM, K.TALLY_DRAIN, K.TALLY_HURRY = 0.3, 0.16, 0.3, 3.5
K.FAST_AIM = 3          -- the band's fast-forward: moving pieces at this many times speed while aiming
-- by the score's rarity tier (0-4): how long it counts, holds and flies, how many
-- chimes ring as it counts, and how hot the boxes run (0 bronze, 1 gold, 2 fire)
K.TALLY_ROLL = { 0.35, 0.45, 0.6, 0.8, 1.0 }
K.TALLY_HOLD = { 0.2, 0.25, 0.35, 0.45, 0.6 }
K.TALLY_FLY = { 0.4, 0.45, 0.5, 0.6, 0.7 }
K.TALLY_TICKS = { 5, 7, 9, 12, 14 }
K.TALLY_HEAT = { 0, 0, 0.6, 1.3, 2 }
K.TALLY_BEAT = { 0.2, 0.24, 0.28, 0.32, 0.34 }    -- the first buff beats' spacing
local EMBER = { 1, 0.5, 0.12 }

-- The buffs' steps at the shot's end, in the order they apply, with when each starts and
-- lands and the Base or Mult it makes: each Base from its slot into the blue box, each +
-- into the red, then every x at once, as the ticker (they all apply after the +s, so their
-- sum is exact). The pegs' own +Mult and x are already in the box (the running Mult, the
-- tally's `board`); these are the buffs' alone. The first come at a steady beat, then
-- quicker, so a full bar never drags: all of them fit in about two seconds. A small shot
-- keeps a quicker beat.
function Module:TallyPlan(data, tier)
    local list, times, keys, xs = {}, 1, {}, {}
    local flats = 0
    for _, st in ipairs(data.steps or EMPTY) do
        if st.kind == "flat" then flats = flats + st.value end
    end
    local base = (data.chips or 0) - flats
    -- Steel pegs standing: each +x pops over its peg and joins the Mult first (a crowd of
    -- them comes in K.STEEL_BEATS beats, a few pegs to a beat)
    local steel = data.steel or EMPTY
    if #steel > 0 then
        local per = math.ceil(#steel / K.STEEL_BEATS)
        for i = 1, #steel, per do
            local v = 0
            for j = i, math.min(#steel, i + per - 1) do v = v + steel[j].value end
            list[#list + 1] = { key = "steel", kind = "steel", value = v, x = steel[i].x, y = steel[i].y }
        end
    end
    for _, st in ipairs(data.steps or EMPTY) do
        if st.kind == "flat" then
            base = base + st.value
            list[#list + 1] = { key = st.key, kind = "flat", value = st.value, base = base }
        end
    end
    for _, st in ipairs(data.steps or EMPTY) do
        if st.kind == "add" then
            list[#list + 1] = { key = st.key, kind = st.kind, value = st.value }
        elseif st.kind == "times" and math.abs(st.value - 1) > 0.0001 then
            times = times + (st.value - 1)
            keys[#keys + 1] = st.key
            xs[#xs + 1] = st
        end
    end
    if #xs > 0 then
        list[#list + 1] = { key = keys[1], kind = "times", value = times, keys = keys, list = xs, ticker = true,
            merge = self:MergeTime(math.min(#xs, K.TICK_MAX)) }
    end
    -- the x's on the final Mult come last, one by one: they multiply all the rest made
    for _, st in ipairs(data.steps or EMPTY) do
        if st.kind == "finalx" and math.abs(st.value - 1) > 0.0001 then
            list[#list + 1] = { key = st.key, kind = "times", value = st.value }
        end
    end
    list.base0 = (data.chips or 0) - flats
    if #list == 0 then return list, K.TALLY_LOCK end
    local gaps, gap, total = {}, K.TALLY_BEAT[(tier or 0) + 1], 0
    for i = 1, #list do gaps[i] = gap; total = total + gap; gap = math.max(0.12, gap * 0.88) end
    local fit = math.min(1, 2 / total)
    local at, v, steelX = K.TALLY_LOCK, data.board or 1, 0
    for i, s in ipairs(list) do
        -- a buff's +Base and +Mult come as boxes that hang over the slot a moment first
        s.linger = (s.kind == "flat" or s.kind == "add") and K.BOX_LINGER or nil
        -- a box (the ones with a linger) flies slowly, so its beats last three times as long
        local slow = s.linger and 3 or 1
        s.start, s.land = at, at + (s.merge or 0) + (K.BEAT_POP + K.BEAT_FLY) * slow + (s.linger or 0)
        if s.kind == "add" then v = v + s.value elseif s.kind == "times" then v = v * s.value
        elseif s.kind == "steel" then steelX = steelX + s.value; v = (data.board or 1) * (1 + steelX) end
        s.val = v
        at = at + gaps[i] * fit
    end
    -- the x boxes wait until every Base and +Mult has landed: they gather and multiply
    -- only a full box, never one still filling
    local firstX
    for i, s in ipairs(list) do
        if s.kind == "times" then firstX = i; break end
    end
    if firstX then
        local filled = 0
        for i = 1, firstX - 1 do filled = math.max(filled, list[i].land) end
        local start = math.max(list[firstX].start, filled + K.TALLY_BEAT[(tier or 0) + 1] * 0.5)
        for i = firstX, #list do
            local s = list[i]
            s.land, s.start = s.land + (start - s.start), start
            start = s.land
        end
    end
    -- (a boxed beat flies slower than the ones after it: the last to land may not be the last to start)
    local span = 0
    for _, s in ipairs(list) do span = math.max(span, s.land) end
    return list, span
end

function Module:StartTally(data)
    self:ClearTally()
    local tier = ScoreRarity(data.points, self:FreeMarks())
    local seq, span = self:TallyPlan(data, tier)
    local T = { t = 0, chips = data.chips, base0 = seq.base0 or data.chips, mult = data.mult, points = data.points, board = data.board or 1,
        seq = seq, tier = tier, heat = K.TALLY_HEAT[tier + 1], ticks = K.TALLY_TICKS[tier + 1], tick = 0 }
    T.slamAt = span + K.TALLY_SLAM
    T.rollAt = T.slamAt + 0.14
    T.rollEnd = T.rollAt + K.TALLY_ROLL[tier + 1]
    T.launchAt = T.rollEnd + K.TALLY_HOLD[tier + 1]
    T.landAt = T.launchAt + K.TALLY_FLY[tier + 1]
    self.tally, self.tallied = T, true
    self.beatNote = nil
    -- the bar waits where it is until the score lands in it
    self.barHold = { frac = self.barShown or 0 }
    -- lock: the Base box punches
    self.basePop, self.baseSlam = 1, 0.6
    local bx, by = self:ToField(self.multX)
    if bx then self:Sparks(bx, by, 6, KIND_COLORS.F) end
    local stacked = {}
    for _, s in ipairs(seq) do
        -- a buff giving both a Base and a +Mult stacks its second box over its first
        local lift
        if s.linger then
            lift = (stacked[s.key] or 0) * 25
            stacked[s.key] = (stacked[s.key] or 0) + 1
        end
        if s.ticker then
            self:MergeTicks(s, s.start)
        elseif s.kind == "steel" then
            -- a Steel peg's +x rises from the peg and is drawn into the Mult box
            self:MultBeat("steel", "add", s.value, s.start, nil, { fromX = s.x, fromY = s.y, text = TIMES .. Short(s.value),
                color = K.STEEL_COLOR, size = 17 })
        elseif s.kind == "flat" then
            -- a buff's Base goes into the blue box
            self:MultBeat(s.key, "flat", s.value, s.start, function()
                self.basePop, self.baseSlam = 1, math.max(self.baseSlam or 0, 0.5)
            end, { to = function() return self:ToField(self.multX) end, box = true, linger = s.linger, lift = lift })
        else
            self:MultBeat(s.key, s.kind, s.value, s.start, nil, { box = true, linger = s.linger, lift = lift })
        end
    end
    self.game.presentLeft = 1
    self.hudDirty = true
end

-- A tally cut short (a new run, the menu): everything it showed is put away, and
-- whatever was waiting on its score to land goes ahead.
function Module:ClearTally()
    if self.tally then
        self.tally = nil
        self.tallyText:Hide()
        if self.tallyText.SetTextScale then self.tallyText:SetTextScale(1) end
        self.tallyPlate:Hide(); self.tallyPlate.glow:Hide(); self.tallyPlate:SetAlpha(1)
        self:TallyHeat(0)
    end
    self.tallyRate, self.barHold = nil, nil
    -- the x boxes come back with what stands now, without flying in again
    if self.ticks then
        for _, c in ipairs(self.ticks) do
            if c.gone then c.gone, c.key, c.value, c.on = nil, nil, nil, false end
        end
        self.tickT = 1
        self.tickQuiet = true
    end
    self:RunLandWaiters()
end

-- Something that waits for the shot's score to reach the bar (a free orb's mark).
function Module:AfterScoreLands(fn)
    if not self.barHold then fn(); return end
    local list = self.landWaiters
    if not list then list = {}; self.landWaiters = list end
    list[#list + 1] = fn
end

function Module:RunLandWaiters()
    local list = self.landWaiters
    if not list or #list == 0 then return end
    self.landWaiters = nil
    for _, fn in ipairs(list) do fn() end
end

-- The boxes' and the plate's border by heat, 0 (bronze) to 2 (fire).
function Module:TallyHeat(h)
    h = math.floor(h * 20 + 0.5) / 20
    if h == (self.heatShown or 0) then return end
    self.heatShown = h
    local i = math.min(1, math.floor(h))
    local f = math.min(1, h - i)
    local a, b = BRONZE_HOT[i + 1], BRONZE_HOT[i + 2]
    local r, g, bl = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
    TintBorder(self.chipsBorder, r, g, bl)
    TintBorder(self.multBorder, r, g, bl)
    TintBorder(self.tallyPlate.border, r, g, bl)
    self.heatColor = self.heatColor or {}
    self.heatColor[1], self.heatColor[2], self.heatColor[3] = r, g, bl
    for _, c in ipairs(self.ticks or EMPTY) do TintBorder(c.border, r, g, bl) end
end

-- Embers rising off the two boxes, `rate` a second.
function Module:Embers(dt, rate)
    if rate <= 0 or #self.effects > MAX_EFFECTS * 0.6 then return end
    self.emberAcc = (self.emberAcc or 0) + dt * rate
    while self.emberAcc >= 1 do
        self.emberAcc = self.emberAcc - 1
        local box = math.random() < 0.5 and self.chipsFill or self.multFill
        local bx, by = self:ToField(box)
        if not bx then return end
        local w = box:GetWidth() or 30
        local tex = self.fxPool.Acquire()
        tex:SetTexture(STAR)
        tex:SetBlendMode("ADD")
        local c = math.random() < 0.3 and GOLD or EMBER
        tex:SetVertexColor(c[1], c[2], c[3])
        tex:Show()
        local px, py = bx + (math.random() - 0.5) * w, by - 8
        local vx, vy = (math.random() - 0.5) * 16, -(30 + math.random() * 34)
        local life = 0.5 + math.random() * 0.4
        self:AddEffect(function(e, edt)
            local p = e.t / life
            if p >= 1 then self.fxPool.Release(tex); return false end
            px, py = px + vx * edt, py + vy * edt
            Place(tex, px, py)
            local s = 9 * (1 - p * 0.5)
            tex:SetSize(s, s)
            tex:SetAlpha(1 - p)
            return true
        end)
    end
end

-- A flare in the game's own art: its cooldown starburst spins out under a star.
function Module:Burst(x, y, color, scale)
    if #self.effects > MAX_EFFECTS then return end
    local burst, star = self.fxPool.Acquire(), self.fxPool.Acquire()
    burst:SetTexture(GAME_BURST)
    star:SetTexture(STAR)
    for _, t in ipairs({ burst, star }) do
        t:SetBlendMode("ADD")
        t:SetVertexColor(color[1], color[2], color[3])
        Place(t, x, y)
        t:Show()
    end
    self:AddEffect(function(e)
        local p = e.t / 0.4
        if p >= 1 then
            self.fxPool.Release(burst)
            self.fxPool.Release(star)
            return false
        end
        local ease = 1 - (1 - p) ^ 2
        local s = (24 + 46 * ease) * scale
        burst:SetSize(s, s)
        burst:SetRotation(-p * 1.2)
        burst:SetAlpha(1 - p)
        s = (40 - 22 * p) * scale
        star:SetSize(s, s)
        star:SetRotation(p * 1.6)
        star:SetAlpha(1 - p * p)
        return true
    end, true)
end

-- For trying the tally out (the tests): plays it as if the shot just
-- scored `points`, with the buffs held now firing in turn.
function Module:TestTally(points)
    local g = self.game
    if not g or g.state ~= "AIM" or self.tally then return false end
    local _, _, steps = g:DisplayState(true)
    local board = g:ShotStartMult()
    local mult = board
    for _, st in ipairs(steps or EMPTY) do
        if st.kind == "add" then mult = mult + st.value end
    end
    mult = mult * Game.TimesTotal(steps)
    for _, st in ipairs(steps or EMPTY) do
        if st.kind == "finalx" then mult = mult * st.value end
    end
    points = points or math.floor(self:FreeMarks()[1] * 0.5)
    local chips = math.max(1, math.floor(points / math.max(1, mult) + 0.5))
    self:StartTally({ chips = chips, mult = mult, points = points, steps = steps, board = board })
    return true, GAME_GLOW ~= Media.Tex("glow") and "game art" or "addon art (the game's was not found)"
end

-- Base meets Mult: the "x" flares gold, the counter slams, and the plate opens.
function Module:TallySlam(T)
    local x, y = self:ToField(self.timesSign)
    if not x then x, y = self:FX(MULT_X - 30), self:FY(MULT_Y) end
    local _, fy = self:ToField(self.multFill)
    local half = (self.multFill:GetHeight() or 26) / 2
    T.x, T.y = x, (fy or y) + half + 22
    self.timesPop = 1
    self.multBoost, self.basePop = 1, 1
    self.baseSlam = 0.5 + 0.1 * T.tier
    self:MultSlam(0.5 + 0.12 * T.tier)
    self:Sparks(x, y, 8 + 3 * T.tier, GOLD, 1.1)
    Sound("tally_slam")
    self:Burst(x, y, GOLD, 1 + 0.25 * T.tier)
    -- a big gold "x" bursts out of the small one
    if #self.effects < MAX_EFFECTS then
        local fs = self.textPool.Acquire()
        fs:SetFont(Friz(), 22, "THICKOUTLINE")
        fs:SetTextColor(GOLD[1], GOLD[2], 0.3)
        fs:SetText(TIMES)
        fs:Show()
        self:AddEffect(function(e)
            local p = e.t / 0.4
            if p >= 1 then
                if fs.SetTextScale then fs:SetTextScale(1) end
                fs:SetAlpha(1)
                self.textPool.Release(fs)
                return false
            end
            if fs.SetTextScale then fs:SetTextScale(1 + 1.6 * (1 - (1 - p) ^ 2)) end
            fs:SetAlpha(1 - p)
            Place(fs, x, y)
            return true
        end, true)
    end
    -- the best shots light the whole field
    if T.tier >= 4 and #self.effects < MAX_EFFECTS then
        local flash = self.fxPool.Acquire()
        flash:SetColorTexture(1, 0.75, 0.3, 1)
        flash:SetBlendMode("ADD")
        flash:SetSize(Game.WIDTH, Game.HEIGHT)
        Place(flash, Game.WIDTH / 2, Game.HEIGHT / 2)
        flash:Show()
        self:AddEffect(function(e)
            local q = e.t / 0.35
            if q >= 1 then flash:SetBlendMode("BLEND"); self.fxPool.Release(flash); return false end
            flash:SetAlpha(0.16 * (1 - q))
            return true
        end)
    end
    local plate, text = self.tallyPlate, self.tallyText
    plate:SetAlpha(1)
    plate:Show(); plate.glow:Show()
    T.shown = 0
    text:SetText("0")
    text:SetTextColor(ScoreColor(0, EMPTY))
    text:SetAlpha(1)
    text:Show()
end

function Module:UpdateTally(dt)
    local T = self.tally
    if not T then return end
    T.t = T.t + dt
    local t = T.t
    -- the game holds the shot open until its score is in the bar
    self.game.presentLeft = math.max(self.game.presentLeft or 0, 0.2)
    if not T.slammed then
        -- Base meets Mult only once all that builds them has landed: the plan's own beats,
        -- and any box or Base still flying in from the shot's last hits
        -- (never more than a few seconds, should a flight be lost)
        if t >= T.slamAt - K.TALLY_SLAM and ((self.beatsFlying or 0) > 0 or (self.chipsFlying or 0) > 0)
            and (T.held or 0) < 4 then
            T.held = (T.held or 0) + dt
            T.t = T.slamAt - K.TALLY_SLAM
            return
        end
        if t < T.slamAt then return end
        T.slammed = true
        self:TallySlam(T)
    end
    local plate, text = self.tallyPlate, self.tallyText
    local marks = self:FreeMarks()
    if t < T.launchAt then
        -- the count: quick, then easing into the figure
        local p = math.min(1, math.max(0, (t - T.rollAt) / (T.rollEnd - T.rollAt)))
        local k = 1 - (1 - p) ^ 3
        local v = math.floor(T.points * k + 0.5)
        if v ~= T.shown then
            T.shown = v
            text:SetText(ns.FormatNumber(v))
            text:SetTextColor(ScoreColor(v, marks))
        end
        -- a chime at each step of the count, climbing the scale
        local due = math.floor(p * T.ticks + 1e-6)
        if due > T.tick then
            T.tick = due
            T.bump = 1
            Sound("tally_tick")
        end
        T.bump = math.max(0, (T.bump or 0) - dt * 6)
        -- the plate swells open; the number grows as it counts and kicks at each chime
        local open = math.min(1, (t - T.slamAt) / 0.16)
        local pop = open < 1 and (0.4 + 0.75 * open) or (1.15 - 0.15 * math.min(1, (t - T.slamAt - 0.16) / 0.12))
        local scale = (0.85 + (0.2 + 0.1 * T.tier) * k) * (1 + 0.14 * T.bump) * K.TALLY_SIZE
        if text.SetTextScale then text:SetTextScale(scale * math.min(1, 0.3 + open)) end
        Place(text, T.x, T.y)
        local w = math.max(84 * K.TALLY_SIZE, (text:GetStringWidth() or 40) * scale + 34 * K.TALLY_SIZE)
        local h = K.TALLY_FONT * scale + 14 * K.TALLY_SIZE
        plate:SetSize(w * pop, h * pop)
        Place(plate, T.x, T.y)
        if p >= 1 and not T.revealed then
            -- the count has landed on its rarity: its sting, and a flare in its colour
            T.revealed, T.bump = true, 1
            if T.tier >= 1 then
                Sound("tally_" .. RARITY_NAMES[T.tier])
                local _, cr, cg, cb = ScoreRarity(T.points, marks)
                self:Burst(T.x, T.y, { cr, cg, cb }, 0.8 + 0.25 * T.tier)
            end
        end
        local r, g, b = ScoreColor(v, marks)
        plate.glow:SetVertexColor(r, g, b)
        plate.glow:SetSize(w * 1.7, h * 2.6)
        plate.glow:SetAlpha(math.min(1, (0.15 + 0.15 * T.tier) * k + 0.3 * T.bump))
        -- a big one: the bronze runs gold, then to fire, and the boxes throw off embers
        self:TallyHeat(T.heat * k)
        if T.tier >= 2 then self:Embers(dt, (T.tier - 1) * 7 * k) end
        return
    end
    if not T.launched then
        T.launched = true
        T.shown = T.points
        text:SetText(ns.FormatNumber(T.points))
        T.color = { ScoreColor(T.points, marks) }
        text:SetTextColor(T.color[1], T.color[2], T.color[3])
        T.fromScale = (0.85 + 0.2 + 0.1 * T.tier) * K.TALLY_SIZE
        T.landX, T.landY = BAR_X + self.barW * (self.barShown or 0), BAR_MID
    end
    -- the plate fades as the number leaves it
    local fade = math.min(1, (t - T.launchAt) / 0.2)
    plate:SetAlpha(1 - fade)
    plate.glow:SetAlpha(0.4 * (1 - fade))
    self:TallyHeat(T.heat * (1 - fade))
    local p = (t - T.launchAt) / (T.landAt - T.launchAt)
    if p < 1 then
        -- up and away into the bar: slow off the plate, fast into the fill
        local k = p * p
        local u = 1 - k
        local cx, cy = T.x + (T.landX - T.x) * 0.15, T.landY + 18
        local x = u * u * T.x + 2 * u * k * cx + k * k * T.landX
        local y = u * u * T.y + 2 * u * k * cy + k * k * T.landY
        if text.SetTextScale then text:SetTextScale(T.fromScale * (1 - 0.55 * k)) end
        Place(text, x, y)
        text:SetAlpha(p < 0.85 and 1 or (1 - (p - 0.85) / 0.15))
        if math.random() < 0.7 then self:Mote(x, y, T.color) end
        return
    end
    -- it lands: the bar takes it, and the tally is done
    self:Sparks(T.landX, T.landY, 10 + 4 * T.tier, T.color)
    self:Burst(T.landX, T.landY, T.color, 0.7 + 0.2 * T.tier)
    Sound("tally_land")
    self:ClearTally()
    self.game.presentLeft = 0.15
    self.hudDirty = true
end

-- A box swells by `grow` pixels a side and shakes by up to `shake`, its number with it;
-- only touched while it moves, and set back square once it has settled.
function Module:BoxBulge(fill, fs, grow, shake)
    local moving = grow > 0.05 or shake > 0.05
    if not moving and not fill.bulging then return end
    fill.bulging = moving
    local dx, dy = 0, 0
    if shake > 0.05 then dx, dy = (math.random() - 0.5) * shake, (math.random() - 0.5) * shake end
    if not moving then grow = 0 end
    local slot = fill.slot
    fill:ClearAllPoints()
    local px, py = fill.padX or 9, fill.padY or 6
    fill:SetPoint("TOPLEFT", slot, "TOPLEFT", -px - grow + dx, py + grow + dy)
    fill:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", px + grow + dx, -py - grow + dy)
    fs:SetPoint("CENTER", slot, "CENTER", dx, dy)
end

-- The counter, every frame: Base and Mult roll to their figures and punch when they
-- grow; the Mult glows and throws off sparks the higher it is.
-- A narrow number (the boxes, the bar's marks): past 9,999 it reads as 10k, 10.1k, 1.23m
K.BOX_SHORT, K.BOX_LONG, K.BOX_LONG_SIZE = 1e4, 5, 12
function K.BoxNumber(n)
    if n < K.BOX_SHORT and n > -K.BOX_SHORT then return ("%.0f"):format(n) end
    return ns.FormatNumber(n, K.BOX_SHORT)
end
local MULT_GLOW = { 0, 0, 0, 0.12, 0.22, 0.34, 0.5 }          -- by tier
local MULT_SPARKS = { 0, 0, 0, 1.5, 3, 6, 10 }                 -- a second, by tier
function Module:UpdateMult(dt)
    local text = self.multText
    if not text or not self.multTotal then return end
    local g = self.game
    local rest = self.multTotal
    local total = rest
    local shooting = g.state == "FLYING" or g.state == "CLEARING"
    -- (once the shot is tallied its Base is spent: the box stays empty till the next shot,
    -- though the game takes a moment more to close the shot)
    local baseNow = (shooting and not self.tallied) and math.max(0, (g.shotChips or 0) - (self.chipsFlying or 0)) or 0
    -- the tally: the Mult is built again as each buff's number lands in it, and drains
    -- with the Base once the score has flown
    local T = self.tally
    -- in flight the box follows the running Mult: each peg's +Mult and x as it lights
    if not T and shooting and not self.tallied and self.liveRun then total = self.liveRun end
    if T then
        local t = T.t
        local b = T.base0
        total = T.board
        for _, s in ipairs(T.seq) do
            if t >= s.land then
                total = s.val
                if s.base then b = s.base end
            end
        end
        baseNow = math.max(0, b - (self.chipsFlying or 0))
        if T.slammed then total = T.mult end
        if T.launched then
            local d = math.min(1, (t - T.launchAt) / K.TALLY_DRAIN)
            baseNow = T.chips * (1 - d)
            total = T.mult + (rest - T.mult) * d
        end
    end
    -- Classic mode: the box is the board's multiplier, always (each peg's points already carry it)
    if g.classic then total = rest end
    local shown = self.multDisplay or total
    if T or total < shown or total - shown < 0.005 then shown = total
    else shown = shown + (total - shown) * math.min(1, dt * 9) end
    local last = self.multLast or total
    local size, col, tier = MultStyle(math.max(rest, total))
    if total > last + 0.001 then
        -- it grew: a pop, and a burst of sparks in its colour
        self.multPop = math.min(1, 0.5 + (total - last) * 0.1)
        if tier >= 2 then
            local mx, my = self:MultPos()
            self:Sparks(mx, my, math.min(8, 1 + tier), col)
        end
    end
    self.multLast, self.multDisplay = total, shown
    self.multPop = math.max(0, (self.multPop or 0) - dt * 2.4)
    self.multBoost = math.max(0, (self.multBoost or 0) - dt * 2)
    -- every Mult is a whole number: it rolls through whole numbers too
    local str = K.BoxNumber(math.floor(shown + 0.5))
    if self.multStr ~= str then self.multStr = str; text:SetText(str); self.multSlot:SetText(str) end
    -- (a long figure goes small: the two boxes keep clear of the cannon)
    if #str > K.BOX_LONG then size = math.min(size, K.BOX_LONG_SIZE) end
    if self.multSize ~= size then
        self.multSize = size
        text:SetFont(Friz(), size, "THICKOUTLINE")
        self.multSlot:SetFont(Friz(), size, "THICKOUTLINE")
    end
    -- the base beside it, rolling and punching the same way
    local base = baseNow
    local bshown = self.baseDisplay or base
    if T or base < bshown or base - bshown < 0.5 then bshown = base
    else bshown = bshown + (base - bshown) * math.min(1, dt * 12) end
    if base > (self.baseLast or base) + 0.001 then self.basePop = math.max(self.basePop or 0, 0.6) end
    self.baseLast, self.baseDisplay = base, bshown
    self.basePop = math.max(0, (self.basePop or 0) - dt * 2.4)
    local bs = K.BoxNumber(math.floor(bshown + 0.5))
    if self.baseStr ~= bs then
        self.baseStr = bs
        local bsize = #bs > K.BOX_LONG and K.BOX_LONG_SIZE or 14
        if self.baseSize ~= bsize then
            self.baseSize = bsize
            self.multX:SetFont(Friz(), bsize, "THICKOUTLINE")
            self.baseSlot:SetFont(Friz(), bsize, "THICKOUTLINE")
        end
        self.multX:SetText(bs); self.baseSlot:SetText(bs)
    end
    if self.multX.SetTextScale then self.multX:SetTextScale(1 + 0.35 * self.basePop) end
    if not self.multBoxesShown then
        self.multBoxesShown = true
        self.multX:Show(); self.timesSign:Show()
        for _, fill in ipairs({ self.chipsFill, self.multFill }) do
            fill:Show()
            for _, part in ipairs(fill.parts) do part:Show() end
        end
    end
    -- a number landing in a box: that box alone bulges, shakes and slams white-hot
    local slam = math.max(0, (self.slam or 0) - dt * 2)
    self.slam = slam
    local baseSlam = math.max(0, (self.baseSlam or 0) - dt * 2.5)
    self.baseSlam = baseSlam
    self:BoxBulge(self.chipsFill, self.multX, 4 * self.basePop + 2 * baseSlam, 5 * baseSlam)
    self:BoxBulge(self.multFill, text, 5 * math.max(self.multPop, 0.7 * self.multBoost, math.min(1, slam)), 6 * slam)
    -- the "x" between them glows gold as Base meets Mult
    local tp = math.max(0, (self.timesPop or 0) - dt * 1.6)
    self.timesPop = tp
    if tp > 0 or self.timesLit then
        self.timesLit = tp > 0
        self.timesSign:SetTextColor(1, 1 - 0.18 * tp, 1 - 0.75 * tp)
    end
    local lift = math.max(self.multBoost, self.multPop * 0.5, math.min(1, slam))
    -- the boxes flare white-hot as they grow
    self.multFill:SetVertexColor((MULT_RED[1] + (1 - MULT_RED[1]) * lift) * BOX_DIM, (MULT_RED[2] + (1 - MULT_RED[2]) * lift) * BOX_DIM, (MULT_RED[3] + (1 - MULT_RED[3]) * lift) * BOX_DIM, 1)
    self.chipsFill:SetVertexColor((CHIPS_BLUE[1] + (1 - CHIPS_BLUE[1]) * self.basePop * 0.7) * BOX_DIM, (CHIPS_BLUE[2] + (1 - CHIPS_BLUE[2]) * self.basePop * 0.7) * BOX_DIM, BOX_DIM, 1)
    if text.SetTextScale then text:SetTextScale(1 + 0.25 * self.multPop + 0.14 * self.multBoost + 0.5 * slam) end
    -- the glow behind it
    local w = text:GetStringWidth() or 90
    local glow = self.multGlow
    glow:SetVertexColor(col[1], col[2], col[3])
    glow:SetSize(w + 50 + 20 * lift, size + 30 + 14 * lift)
    glow:SetAlpha(math.min(1, MULT_GLOW[tier] * (0.8 + 0.2 * math.sin(GetTime() * 2.2)) + 0.3 * lift))
    -- sparks drifting up off it, more of them the higher it is
    local rate = MULT_SPARKS[tier]
    if rate > 0 and #self.effects < MAX_EFFECTS * 0.6 then
        self.multEmit = (self.multEmit or 0) + dt * rate
        while self.multEmit >= 1 do
            self.multEmit = self.multEmit - 1
            local mx, my = self:MultPos()
            local tex = self.fxPool.Acquire()
            tex:SetTexture(math.random() < 0.5 and STAR or Media.Tex("spark"))
            tex:SetBlendMode("ADD")
            tex:SetVertexColor(col[1], col[2], col[3])
            tex:Show()
            local px = mx + w * (math.random() - 0.5)
            local py = my - 6
            local vx, vy = (math.random() - 0.5) * 14, -(16 + math.random() * 18)
            local life = 0.7 + math.random() * 0.5
            self:AddEffect(function(e, edt)
                local p = e.t / life
                if p >= 1 then self.fxPool.Release(tex); return false end
                px, py = px + vx * edt, py + vy * edt
                Place(tex, px, py)
                local s = 8 * (1 - p * 0.5)
                tex:SetSize(s, s)
                tex:SetAlpha(0.9 * (1 - p))
                return true
            end)
        end
    end
end

function Module:FlyOrb(x, y, delay)
    local COUNTER_X, COUNTER_Y = self:FX(COUNTER_X), self:FY(COUNTER_Y)
    self.orbsInFlight = (self.orbsInFlight or 0) + 1
    local core, glow = self.fxPool.Acquire(), self.fxPool.Acquire()
    core:SetTexture(Tex("ball"))
    core:SetBlendMode("BLEND")
    core:SetVertexColor(1, 1, 1)
    core:SetSize(14, 14)
    glow:SetTexture(Media.Tex("glow"))
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    glow:SetSize(30, 30)
    core:Hide(); glow:Hide()
    delay = delay or 0
    local life = 0.65
    -- from the bar an orb runs along the groove into the counter; from the
    -- field it arcs up, never above the playfield's top
    local onBar = math.abs(y - COUNTER_Y) < 4
    local cx = onBar and (x + COUNTER_X) / 2 or math.min(COUNTER_X - 20, (x + COUNTER_X) / 2 + 40)
    local cy = onBar and COUNTER_Y or math.max(COUNTER_Y + 30, math.min(y, COUNTER_Y) - 40)
    local trail = 0
    self:AddEffect(function(e)
        local t = e.t - delay
        if t < 0 then return true end
        local p = t / life
        if p >= 1 then
            self.fxPool.Release(core); self.fxPool.Release(glow)
            self.orbsInFlight = math.max(0, (self.orbsInFlight or 1) - 1)
            self:OrbLanded()
            return false
        end
        core:Show(); glow:Show()
        local q = p * p * (3 - 2 * p)          -- ease in and out
        if onBar then
            -- out of its socket with a pop, then picking up speed down the groove
            q = p * p
            local pop = math.max(0, 1 - p * 4)
            core:SetSize(14 + 8 * pop, 14 + 8 * pop)
            glow:SetSize(30 + 20 * pop, 30 + 20 * pop)
        end
        local u = 1 - q
        local px = u * u * x + 2 * u * q * cx + q * q * COUNTER_X
        local py = u * u * y + 2 * u * q * cy + q * q * COUNTER_Y
        Place(core, px, py); Place(glow, px, py)
        trail = trail + 1
        if trail % 3 == 0 then self:Sparks(px, py, 1, GOLD) end
        return true
    end)
end

-- Classic mode's coin toss for a shot that hit nothing: a coin flicked up mid-field, spinning
-- gold and copper faces, lands gold (the orb flies home) or copper. The orb won stays off the
-- counter until the coin is down.
K.COIN_FLIGHT, K.COIN_HOLD, K.COIN_HOP, K.COIN_SIZE = 0.8, 0.7, 80, 34
K.COIN_FACES = { "Interface\\MoneyFrame\\UI-GoldIcon", "Interface\\MoneyFrame\\UI-CopperIcon" }
function Module:CoinToss(won)
    local x, y = self:FX(W / 2), self:FY(H / 2)
    local coin, glow = self.fxPool.Acquire(), self.fxPool.Acquire()
    glow:SetTexture(Media.Tex("glow"))
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    coin:SetBlendMode("BLEND")
    coin:SetVertexColor(1, 1, 1)
    Place(glow, x, y)
    -- half turns: an even count lands on the gold face it starts on
    local turns = won and 10 or 9
    local face, landed = 0, false
    if won then self.orbsInFlight = (self.orbsInFlight or 0) + 1 end
    Sound("coinflip")
    self:AddEffect(function(e)
        local t, S = e.t, K.COIN_SIZE
        if t < K.COIN_FLIGHT then
            local p = t / K.COIN_FLIGHT
            local spin = math.pi * turns * (1 - (1 - p) ^ 2)        -- slowing as it falls
            local f = math.floor(spin / math.pi + 0.5) % 2 + 1
            if f ~= face then face = f; coin:SetTexture(K.COIN_FACES[f]) end
            coin:SetSize(math.max(1, S * math.abs(math.cos(spin))), S)
            Place(coin, x, y - K.COIN_HOP * 4 * p * (1 - p))
            glow:SetSize(S * 1.6, S * 1.6)
            glow:SetAlpha(0.25)
            coin:SetAlpha(1); coin:Show(); glow:Show()
            return true
        end
        if not landed then
            landed = true
            coin:SetTexture(K.COIN_FACES[won and 1 or 2])
            Place(coin, x, y)
            Sound("coin")
            self:FloatText(x, y - S, won and L.AP_COIN_WON or L.AP_COIN_LOST, 18,
                won and GOLD or { 0.75, 0.75, 0.75 }, 30, 1.4)
            if won then
                self:Sparks(x, y, 8, GOLD)
                self.orbsInFlight = math.max(0, (self.orbsInFlight or 1) - 1)
                self:FlyOrb(x, y)
            end
            self.hudDirty = true
        end
        local q = (t - K.COIN_FLIGHT) / K.COIN_HOLD
        if q >= 1 then
            self.fxPool.Release(coin); self.fxPool.Release(glow)
            return false
        end
        -- a little squash as it lands, then it fades
        local squash = math.max(0, 1 - q * 5) * 0.25
        coin:SetSize(S * (1 + squash), S * (1 - squash))
        local a = q < 0.6 and 1 or (1 - q) / 0.4
        coin:SetAlpha(a)
        glow:SetSize(S * 2.2, S * 2.2)
        glow:SetAlpha((won and 0.7 or 0.15) * a)
        return true
    end, nil, true)
end

-- The counter pops and says +1 as an orb lands in it.
function Module:OrbLanded()
    self.hudDirty = true
    Sound("coin")
    self:Sparks(COUNTER_X, COUNTER_Y, 6, GOLD)
    self:FloatText(COUNTER_X - 30, COUNTER_Y + 18, "+1", 14, GOLD, 10, 0.8, true)
    -- the whole medallion flares and swells, overshoots a touch, then settles
    local text, glow, ring, orb = self.orbsText, self.medalGlow, self.medalRing, self.medalOrb
    self:AddEffect(function(e)
        local p = e.t / 0.45
        if p >= 1 then
            glow:SetAlpha(0)
            ring:SetSize(ORB_MEDAL, ORB_MEDAL)
            orb:SetSize(ORB_MEDAL - 8, ORB_MEDAL - 8)
            if text.SetTextScale then text:SetTextScale(1) end
            return false
        end
        local k = 1 - p
        local s = 1 + 0.32 * k * math.cos(p * 7)    -- a springy settle
        glow:SetAlpha(0.9 * k)
        ring:SetSize(ORB_MEDAL * s, ORB_MEDAL * s)
        orb:SetSize((ORB_MEDAL - 8) * s, (ORB_MEDAL - 8) * s)
        if text.SetTextScale then text:SetTextScale(1 + 0.45 * math.max(0, 1 - p * 1.4)) end
        return true
    end)
end

-- The buff bar ---------------------------------------------------------------------------
-- The run's buffs as an action bar in a strip of their own under the playfield: a
-- slot each, in the order they score in. Where an ability shows its cost, a buff
-- that scores shows F (flat base), + (added multiplier) or x (multiplied in).

-- the gap leaves each slot's cut (3 wider all round, its seams 1 past that) a pixel of wood from the next
local BAR_SLOT, BAR_GAP = 36, 9

-- how many slots the bar draws: every one a run can ever hold
local function BarSlots() return Game.BUFF_SLOTS + #Game.SLOT_COSTS end

function Module:CreateBar()
    local win = ns.Window
    local bar = CreateFrame("Frame", nil, win.content)
    bar:SetSize(W, self.barHeight)
    bar:SetPoint("TOPLEFT", win.field, "BOTTOMLEFT", 0, 0)
    bar:Hide()
    -- the tray's own plate goes clear; its bronze strip along the top stays
    Widgets.BarPlate(bar):SetColorTexture(0, 0, 0, 0)
    -- the wood runs out under the window's border on the left, right and foot
    Module.ChromeWood(bar, "BOTTOM", self.barHeight + K.WOOD_FOOT)
    -- each slot sits down in its own recess in the wood, the cut's upper wall shading its top
    local lids = CreateFrame("Frame", nil, bar)
    lids:SetAllPoints()
    lids:SetFrameLevel(bar:GetFrameLevel() + 20)
    local n = BarSlots()
    local left = (W - (n * BAR_SLOT + (n - 1) * BAR_GAP)) / 2
    local top = (self.barHeight - BAR_SLOT) / 2 + 1
    for i = 1, n do
        local spot = bar:CreateTexture(nil, "BACKGROUND", nil, -8)
        spot:SetPoint("TOPLEFT", bar, "TOPLEFT", left + (i - 1) * (BAR_SLOT + BAR_GAP), -top)
        spot:SetSize(BAR_SLOT, BAR_SLOT)
        Module.Recess(bar, spot, "BACKGROUND", -6, 3, 0.75)
        Module.Lid(lids, spot, 0, 6)
    end
    self.bar = bar
    self.barSlots = {}
    -- the slots on a layer of their own, put away under the menus (the buff pick keeps them)
    local slotLayer = CreateFrame("Frame", nil, bar)
    slotLayer:SetAllPoints()
    self.slotLayer = slotLayer
end

-- A held buff's hover, an item tooltip laid out like its card (icon, name in
-- its rarity's colour, what it does) with what it has added to the score under it.
local TIP_W = 176
-- An enhanced peg kind's run, on the end screen: how often it was lit, the score its own
-- steps added, and what is its own (Lucky's procs and orbs, Glass broken, Bomb's blasts, Steel).
function Module:ModStatTip(anchor)
    local g, kind = self.game, anchor.kind
    local st = g and g.modStats and g.modStats[kind]
    if not st then return end
    local col = MOD_GLOW[kind] or GOLD
    GameTooltip:SetOwner(anchor, "ANCHOR_TOP")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L["AP_KW_" .. kind:upper()], col[1], col[2], col[3])
    local function Line(label, value) GameTooltip:AddDoubleLine(label, value, 0.8, 0.8, 0.8, 1, 1, 1) end
    local N = ns.FullNumber
    Line(L.AP_END_MOD_LIT, N(st.hits))
    if st.score >= 0.5 then
        local total = g.score or 0
        local pct = total > 0 and math.min(999, math.floor(st.score * 100 / total + 0.5)) or 0
        Line(L.AP_END_MOD_SCORE, N(math.floor(st.score + 0.5)) .. "  |cffaaaaaa(" .. L.AP_END_SHARE:format(pct) .. ")|r")
    end
    if kind == "lucky" then
        Line(L.AP_END_MOD_PROCS, N(st.procs))
        Line(L.AP_END_MOD_ORBS, N(st.orbs))
    elseif kind == "glass" then
        Line(L.AP_END_MOD_BROKEN, N(st.broken))
    elseif kind == "bomb" then
        Line(L.AP_END_MOD_BLOWN, N(st.blown))
    elseif kind == "steel" then
        Line(L.AP_END_MOD_STANDING, N(st.standing))
        Line(L.AP_END_MOD_X, "+x" .. (math.floor(st.x * 100 + 0.5) / 100))
    end
    GameTooltip:Show()
end

function Module:BuffTip(anchor)
    local tip = self.buffTip
    if not tip then
        tip = CreateFrame("Frame", nil, UIParent)
        tip:SetFrameStrata("TOOLTIP")
        tip:SetClampedToScreen(true)
        tip:SetWidth(TIP_W)
        TooltipSkin(tip)
        tip.icon = tip:CreateTexture(nil, "ARTWORK")
        tip.icon:SetSize(34, 34)
        tip.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        Widgets.Rim(tip, tip.icon)
        tip.name = Widgets.Text(tip, 13, "gold")
        tip.line = Widgets.Text(tip, 11, "blue")
        tip.desc = Widgets.Text(tip, 11, "white")
        tip.note = Widgets.Text(tip, 10, "white")
        tip.note:SetTextColor(0.6, 0.6, 0.6)
        tip.label = Widgets.Text(tip, 10, "white")
        tip.label:SetTextColor(0.6, 0.6, 0.6)
        tip.label:SetText(L.AP_CONTRIBUTED)
        tip.num = Widgets.Text(tip, 16, "gold")
        tip.numFull = Widgets.Text(tip, 10, "white")
        tip.numFull:SetTextColor(0.8, 0.8, 0.8)
        tip.olabel = Widgets.Text(tip, 10, "white")
        tip.olabel:SetTextColor(0.6, 0.6, 0.6)
        tip.olabel:SetText(L.AP_ORBS_CONTRIBUTED)
        tip.onum = Widgets.Text(tip, 16, "gold")
        tip.plabel = Widgets.Text(tip, 10, "white")
        tip.plabel:SetTextColor(0.6, 0.6, 0.6)
        tip.pnum = Widgets.Text(tip, 16, "gold")
        tip.clabel = Widgets.Text(tip, 10, "white")
        tip.clabel:SetTextColor(0.6, 0.6, 0.6)
        tip.clabel:SetText(L.AP_TIMES_PROCCED)
        tip.cnum = Widgets.Text(tip, 16, "gold")
        tip.ench = Widgets.Text(tip, 11, "white")
        tip.sell = Widgets.Text(tip, 10, "white")
        tip.sell:SetTextColor(0.6, 0.6, 0.6)
        for _, fs in ipairs({ tip.name, tip.line, tip.desc, tip.note, tip.label, tip.num, tip.numFull, tip.olabel, tip.onum, tip.plabel, tip.pnum, tip.clabel, tip.cnum, tip.ench, tip.sell }) do
            fs:SetWidth(TIP_W - 14)
            fs:SetJustifyH("CENTER")
        end
        tip.Refresh = function(t)
            local key = t.anchor and t.anchor.key
            if not key then t:Hide(); return end
            -- (a past run's page hands its kept run in the game's place: AP.Records.Unpack)
            local run = t.anchor.run
            local g = run or self.game
            local def = Game.BUFF_BY_KEY[key]
            local col = RarityColor(def.rarity)
            t.key = key
            t.icon:SetTexture(BuffTex(key))
            t.name:SetText(K.RarityName(L["AP_B_" .. key:upper()], def.rarity))
            if def.rarity == "common" then t.name:SetTextColor(1, 1, 1)
            else t.name:SetTextColor(col[1], col[2], col[3]) end
            t.desc:SetText(BuffDesc(key, not run and g or nil))
            -- an Enchanted buff: which, and what it adds (Crusader: +50)
            local ench = g.buffEnch and g.buffEnch[key]
            if ench then
                local ec = ENCHANT_COLORS[ench] or GOLD
                t.ench:SetText(("|cff%02x%02x%02x%s|r: %s"):format(ec[1] * 255, ec[2] * 255, ec[3] * 255,
                    L["AP_ENCH_" .. ench:upper()], EnchantTip(ench, g)))
            end
            t.ench:SetShown(ench ~= nil)
            -- what it sells for: only on the shop screen, never mid-play
            local selling = g.state == "BUFF" and self.overlay.pages.buffs:IsShown() and self.overlay.frame:IsShown()
            if selling then t.sell:SetText(Plurals(L.AP_SELL_HINT:format(g:SellValue(key)))) end
            t.sell:SetShown(selling)
            -- state worth knowing: spent for the board, or a fading buff's strength
            -- (a past run's: what the run would have lost without it, and whether it was sold)
            local note
            if run or t.anchor.showLost then
                local lost = math.floor(((g.soldCredit or {})[key] or 0) + 0.5)
                if lost > 0 then note = L.AP_END_WITHOUT:format(ns.FullNumber(lost)) end
                if run and run.sold[key] then note = note and (note .. "|n" .. L.AP_HS_SOLD_TIP) or L.AP_HS_SOLD_TIP end
            elseif t.anchor.used then note = L.AP_BUFF_USED
            elseif Game.FADE[key] then note = L.AP_FADE_NOW:format(g:Counter(key) or "") end
            t.note:SetText(note or "")
            t.note:SetShown(note ~= nil)
            -- its share of the score: shown for a buff that scores, or once it has
            local credit = g.credit and g.credit[key] or 0
            local scores = Game.SCORE_KIND[key] ~= nil or credit ~= 0
            local total = g.score or 0
            local per = total > 0 and 100 / total or 0
            t.shown = credit
            t.num:SetText(L.AP_SHARE:format(ns.FormatNumber(math.floor(credit + 0.5)), math.min(999, math.floor(credit * per + 0.5))))
            -- (16 point digits have no room for the whole of a big one: it goes small, under)
            local whole = ns.FullIfShort(math.floor(credit + 0.5))
            t.numFull:SetText(whole or "")
            t.numFull:SetShown(scores and whole ~= nil)
            t.label:SetShown(scores)
            t.num:SetShown(scores)
            -- and the orbs it has given, for a buff that gives them
            local orbs = g.orbCredit and g.orbCredit[key] or 0
            local gives = Game.ORB_GIVERS[key] or orbs ~= 0
            t.shownOrbs = orbs
            t.onum:SetText(ns.FormatNumber(orbs))
            t.olabel:SetShown(gives)
            t.onum:SetShown(gives)
            -- and the pegs it has enchanted or enhanced, for a buff that does
            local pegKind = Game.PEG_GIVERS[key]
            local pegs = g.pegCredit and g.pegCredit[key] or 0
            t.shownPegs = pegs
            if pegKind then
                t.plabel:SetText(pegKind == "enchant" and L.AP_PEGS_ENCHANTED or L.AP_PEGS_ENHANCED)
                t.pnum:SetText(ns.FormatNumber(pegs))
            end
            t.plabel:SetShown(pegKind ~= nil)
            t.pnum:SetShown(pegKind ~= nil)
            -- and how often it has gone off, for a proc that has no figure of its own
            local counts = Game.PROC_COUNTED[key] == true
            local procs = g.procCredit and g.procCredit[key] or 0
            t.shownProcs = procs
            t.cnum:SetText(ns.FormatNumber(procs))
            t.clabel:SetShown(counts)
            t.cnum:SetShown(counts)
            local y = 10
            t.icon:ClearAllPoints(); t.icon:SetPoint("TOP", t, "TOP", 0, -y)
            y = y + 34 + 6
            local function put(fs, gap)
                fs:ClearAllPoints(); fs:SetPoint("TOP", t, "TOP", 0, -y)
                y = y + fs:GetStringHeight() + gap
            end
            put(t.name, 6)
            if ench then put(t.ench, 6) end
            put(t.desc, 6)
            if note then put(t.note, 6) end
            if scores then
                y = y + 4; put(t.label, 2); put(t.num, 0)
                if whole then put(t.numFull, 0) end
            end
            if gives then y = y + 4; put(t.olabel, 2); put(t.onum, 0) end
            if pegKind then y = y + 4; put(t.plabel, 2); put(t.pnum, 0) end
            if counts then y = y + 4; put(t.clabel, 2); put(t.cnum, 0) end
            if selling then y = y + 6; put(t.sell, 0) end
            t:SetHeight(y + 10)
        end
        -- its figure moves as shots are tallied while it is up
        tip:SetScript("OnUpdate", function(t)
            local a = t.anchor
            if not a or not a.key then t:Hide(); return end
            -- a past run's figures stand still (its tip goes with its page)
            if a.run then
                if not a:IsVisible() then t:Hide() end
                return
            end
            local credit = self.game.credit and self.game.credit[a.key] or 0
            local orbs = self.game.orbCredit and self.game.orbCredit[a.key] or 0
            local pegs = self.game.pegCredit and self.game.pegCredit[a.key] or 0
            local procs = self.game.procCredit and self.game.procCredit[a.key] or 0
            if a.key ~= t.key or credit ~= t.shown or orbs ~= t.shownOrbs or pegs ~= t.shownPegs or procs ~= t.shownProcs then t:Refresh() end
        end)
        self.buffTip = tip
    end
    tip.anchor = anchor
    tip:ClearAllPoints()
    tip:SetPoint("BOTTOM", anchor, "TOP", 0, 6)
    tip:Refresh()
    tip:Show()
end

-- A slot's proc outline texture and, with the client's looping sparks, its animation.
local LINK_ALPHA = 0.3
local function ProcOutline(s, layer)
    local tex = s:CreateTexture(nil, "OVERLAY", nil, layer)
    tex:SetPoint("CENTER")
    tex:SetBlendMode("ADD")
    local anim
    local looped = false
    if Widgets.HasAtlas("UI-HUD-ActionBar-Proc-Loop-Flipbook") then
        looped = pcall(function()
            tex:SetAtlas("UI-HUD-ActionBar-Proc-Loop-Flipbook")
            tex:SetSize(BAR_SLOT * 1.7, BAR_SLOT * 1.7)
            local ag = tex:CreateAnimationGroup()
            ag:SetLooping("REPEAT")
            local fb = ag:CreateAnimation("FlipBook")
            fb:SetDuration(1)
            fb:SetFlipBookRows(6); fb:SetFlipBookColumns(5); fb:SetFlipBookFrames(30)
            anim = ag
        end)
    end
    if not looped then
        anim = nil
        tex:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        tex:SetVertexColor(1, 0.85, 0.3)
        tex:SetSize(BAR_SLOT * 1.8, BAR_SLOT * 1.8)
    end
    tex:Hide()
    return tex, anim
end

function Module:BarSlot(i)
    local s = self.barSlots[i]
    if s then return s end
    local n = BarSlots()
    local left = (W - (n * BAR_SLOT + (n - 1) * BAR_GAP)) / 2
    s = CreateFrame("Button", nil, self.slotLayer)
    s:SetSize(BAR_SLOT, BAR_SLOT)
    s:SetPoint("TOPLEFT", self.bar, "TOPLEFT", left + (i - 1) * (BAR_SLOT + BAR_GAP), -(self.barHeight - BAR_SLOT) / 2 - 1)
    s:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    -- Forever's own action button art: the slot, or the icon in its frame
    Widgets.ActionArt(s, BAR_SLOT, true)
    -- the empty slot's art is drawn wider than the button (its own shadow round it); here it sits
    -- in the slot's recess, so it is cut to the button's size, the same as a held buff's frame
    s.slotArt:ClearAllPoints()
    s.slotArt:SetPoint("CENTER")
    s.slotArt:SetSize(BAR_SLOT, BAR_SLOT)
    Widgets.ActionFilled(s, false)
    s.lock = s:CreateTexture(nil, "ARTWORK")
    s.lock:SetPoint("CENTER")
    s.lock:SetSize(26, 26)
    s.lock:SetTexture("Interface\\Buttons\\LockButton-Locked-Up")
    s.lock:SetDesaturated(true)
    s.lock:SetAlpha(0.6)
    -- the buff's rarity: Forever's own tintable border over the frame
    if Widgets.HasAtlas("UI-HUD-ActionBar-IconFrame-Border") then
        s.quality = s:CreateTexture(nil, "OVERLAY", nil, 0)
        s.quality:SetAtlas("UI-HUD-ActionBar-IconFrame-Border")
        s.quality:SetPoint("TOPLEFT")
        s.quality:SetSize(BAR_SLOT * 46 / 45, BAR_SLOT)
        s.quality:SetBlendMode("ADD")
    else
        s.edges = Edges(s, { 0.2, 0.19, 0.27 }, 1)
    end
    -- an Enchanted buff: the action bar's glow round it, breathing in its enchantment's colour
    s.ench = s:CreateTexture(nil, "OVERLAY", nil, 1)
    s.ench:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    s.ench:SetBlendMode("ADD")
    s.ench:SetPoint("CENTER")
    s.ench:SetSize(BAR_SLOT * 1.75, BAR_SLOT * 1.75)
    s.ench:Hide()
    s.flash = s:CreateTexture(nil, "OVERLAY", nil, 2)
    s.flash:SetPoint("CENTER")
    s.flash:SetSize(BAR_SLOT * 2, BAR_SLOT * 2)
    s.flash:SetTexture(Media.Tex("glow"))
    s.flash:SetBlendMode("ADD")
    s.flash:Hide()
    -- the action bar's proc outline, for a buff that is working: Blizzard's own
    -- looping sparks where the client has them, else a gold border that breathes
    s.proc, s.procAnim = ProcOutline(s, 3)
    -- the same outline, fainter, on the held buffs that share a keyword with the one hovered
    s.link, s.linkAnim = ProcOutline(s, 4)
    s.link:SetAlpha(LINK_ALPHA)
    s.kind = s:CreateFontString(nil, "OVERLAY")
    s.kind:SetFont(Friz(), 13, "THICKOUTLINE")
    s.kind:SetDrawLayer("OVERLAY", 5)
    s.kind:SetPoint("TOPRIGHT", -2, -1)
    -- an x buff's letter sits on a filled red badge
    s.kindBadge = s:CreateTexture(nil, "OVERLAY", nil, 4)
    s.kindBadge:SetColorTexture(TIMES_BADGE[1], TIMES_BADGE[2], TIMES_BADGE[3], 1)
    s.kindBadge:SetSize(12, 12)
    s.kindBadge:SetPoint("TOPRIGHT", s, "TOPRIGHT", -2, -2)
    s.kind:ClearAllPoints()
    s.kind:SetPoint("CENTER", s.kindBadge, "CENTER", 0, 0)
    s.kindBadge:Hide()
    s.rank = s:CreateFontString(nil, "OVERLAY")
    -- the count in the corner, as Keep Rush's action buttons print a price: small, white, outlined
    K.CornerCount(s.rank, 10)
    s.rank:SetPoint("BOTTOMRIGHT", -1, 2)
    s.rank:SetJustifyH("RIGHT")
    s.rank:SetTextColor(1, 1, 1)
    -- drag a buff onto another slot to reorder them; it never changes a score
    s:RegisterForDrag("LeftButton")
    s:SetScript("OnDragStart", function(b)
        local st = self.game.state
        if not b.key or (st ~= "AIM" and st ~= "BUFF") then return end
        local ghost = self.dragGhost
        if not ghost then
            ghost = CreateFrame("Frame", nil, UIParent)
            ghost:SetSize(BAR_SLOT, BAR_SLOT)
            ghost:SetFrameStrata("TOOLTIP")
            ghost.icon = ghost:CreateTexture(nil, "ARTWORK")
            ghost.icon:SetAllPoints()
            ghost:SetAlpha(0.85)
            self.dragGhost = ghost
        end
        ghost.icon:SetTexture(BuffTex(b.key))
        ghost.from = b.index
        ghost:SetScript("OnUpdate", function(f)
            local x, y = GetCursorPosition()
            local sc = UIParent:GetEffectiveScale()
            f:ClearAllPoints()
            f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / sc, y / sc)
        end)
        ghost:Show()
    end)
    s:SetScript("OnDragStop", function()
        local ghost = self.dragGhost
        if not ghost or not ghost:IsShown() then return end
        ghost:Hide()
        ghost:SetScript("OnUpdate", nil)
        for i, o in pairs(self.barSlots) do
            if o:IsShown() and o:IsMouseOver() then
                if self.game:MoveBuff(ghost.from, i) then Widgets.Click("select"); self:RefreshTray() end
                break
            end
        end
    end)
    s:SetScript("OnClick", function(b, button)
        -- a right-click offers the buff for sale
        if button == "RightButton" then
            if b.key and not self:ReplacePick() then self:ShowSell(b) end
            return
        end
        -- with a new buff waiting for a slot, a click marks the one it replaces (again unmarks
        -- it); Confirm on the buff page makes the swap
        if not b.key or not self:ReplacePick() or self.game.state ~= "BUFF" then return end
        self.pendingDrop = (self.pendingDrop ~= b.key) and b.key or nil
        Widgets.Click("select")
        if self.overlay.current == "buffs" then self.overlay.pages.buffs.refresh() else self:RefreshTray() end
    end)
    s:SetScript("OnEnter", function(f)
        if f.key then self:BuffTip(f); self:LinkHighlight(f.key) end
    end)
    s:SetScript("OnLeave", function()
        if self.buffTip then self.buffTip:Hide() end
        self:LinkHighlight(nil)
    end)
    s.index = i
    self.barSlots[i] = s
    return s
end

-- Selling: a right-clicked buff shows a Sell tag under its slot (what it sells for); the tag
-- sells it on a click, and goes away once the mouse has left both for a moment.
K.SELL_LINGER = 1.2
function Module:ShowSell(slot)
    local g = self.game
    if g.state ~= "BUFF" then return end
    local btn = self.sellBtn
    if not btn then
        btn = Widgets.Button(self.slotLayer, 58, 18, nil, function(f)
            local key = f.key
            self:HideSell()
            if key then self.game:SellBuff(key) end
        end, 10)
        btn:SetFrameLevel(self.slotLayer:GetFrameLevel() + 30)
        btn:SetScript("OnUpdate", function(f, dt)
            local st = self.game.state
            if not f.key or st ~= "BUFF" or self.game:Rank(f.key) == 0 then self:HideSell(); return end
            if f:IsMouseOver() or (f.slot and f.slot:IsMouseOver()) then f.away = 0; return end
            f.away = (f.away or 0) + dt
            if f.away > K.SELL_LINGER then self:HideSell() end
        end)
        self.sellBtn = btn
    end
    if btn:IsShown() and btn.key == slot.key then self:HideSell(); return end
    btn.key, btn.slot, btn.away = slot.key, slot, 0
    btn:SetText(L.AP_SELL:format(g:SellValue(slot.key)))
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", slot, "BOTTOM", 0, 1)
    btn:Show()
    Widgets.Click("select")
end

function Module:HideSell()
    if self.sellBtn then self.sellBtn.key, self.sellBtn.slot = nil, nil; self.sellBtn:Hide() end
end

-- The run's buffs, in the order they score; the slots not yet bought locked.
-- The bag: how many enhanced pegs it holds.
function Module:RefreshBag()
    local bag, g = self.pegBag, self.game
    if not bag or not g or not g.bag then return end
    local n = g:BagSize()
    bag.count:SetText(n > 0 and n or "")
    bag.icon:SetDesaturated(n == 0)
end

-- The wanted mark: shown while the board orders a shape.
function Module.WantedKw(want) return "AP_KW_" .. (want == "catch" and "CATCH" or want:upper() .. "SHOT") end
function Module:RefreshWanted()
    local w, g = self.wantMark, self.game
    if not w then return end
    w:SetShown(g and g.orderShape and g:WantedKey() and true or false)
end

-- A board starts: the wanted shapes show on the mark's tooltip for a few seconds, unasked.
K.WANT_TIP_TIME = 10
function Module:ShowWantedBriefly()
    local w, g = self.wantMark, self.game
    if not (w and w:IsVisible() and g and g.orderShape) then return end
    self:WantedTip(w)
    local token = {}
    self.wantTipToken = token
    self:Later(K.WANT_TIP_TIME, function()
        -- only the tooltip it opened, and not while the mouse is on the mark
        if self.wantTipToken == token and GameTooltip:GetOwner() == w and not w:IsMouseOver() then GameTooltip:Hide() end
    end)
end

function Module:WantedTip(anchor)
    local want = self.game and self.game.orderShape
    if not want then return end
    GameTooltip:SetOwner(anchor, "ANCHOR_TOP")
    -- Head of Nefarian: three shapes, any counts
    for _, w in ipairs({ want, self.game.orderShape2 or false, self.game.orderShape3 or false }) do
        if w then
            GameTooltip:AddLine(L.AP_WANTED:format(L[Module.WantedKw(w)]), 1, 0.85, 0.3)
            local tip = L[Module.WantedKw(w) .. "_TIP"]
            if tip then GameTooltip:AddLine(tip:format(self.game:BigShot()), 1, 1, 1, true) end
        end
    end
    GameTooltip:Show()
end

-- The bag's tooltip: what it is, then each enhancement it holds.
function Module:BagTip(anchor, side)
    local g = self.game
    if self.bagMenu and self.bagMenu:IsShown() and self.bagMenu.anchor == anchor then return end
    GameTooltip:SetOwner(anchor, side or "ANCHOR_TOP")
    GameTooltip:AddDoubleLine(L.AP_BAG, g:BagSize() .. " / " .. Game.BAG_MAX, 1, 0.82, 0, 1, 1, 1)
    GameTooltip:AddLine(L.AP_BAG_TIP, 1, 1, 1, true)
    if g:BagSize() == 0 then GameTooltip:AddLine(L.AP_BAG_EMPTY, 0.6, 0.6, 0.6, true) end
    for _, k in ipairs(Game.ENHANCEMENTS) do
        local c = g.bag[k] or 0
        if c > 0 then
            local col = MOD_GLOW[k] or GOLD
            GameTooltip:AddDoubleLine("|T" .. ICON .. MOD_ICONS[k] .. ":16|t " .. L["AP_KW_" .. k:upper()], c, col[1], col[2], col[3], 1, 1, 1)
        end
    end
    if g:BagSize() > 0 then GameTooltip:AddLine(L.AP_BAG_CLICK, 0, 1, 0, true) end
    GameTooltip:Show()
end

-- Removing pegs: a left-click on the bag (on the board, or its medal on the pick page) opens a
-- small tray under it of what it holds; a click on one throws a peg of it out. The tray goes on
-- a second click of the bag, or once the mouse has left both for a moment.
K.DROP_ICON = 26
function Module:ToggleBagMenu(anchor)
    local g, m = self.game, self.bagMenu
    if m and m:IsShown() and m.anchor == anchor then self:HideBagMenu(); Widgets.Click("select"); return end
    if not g or (g.state ~= "AIM" and g.state ~= "BUFF") or g:BagSize() == 0 then return end
    if not m then
        m = CreateFrame("Frame", nil, anchor)
        m:EnableMouse(true)
        Widgets.BarPlate(m)
        Widgets.Rim(m, m)
        m.title = Widgets.Text(m, 11, "gold")
        m.title:SetPoint("TOP", 0, -6)
        m.title:SetText(L.AP_BAG_DROP)
        m.buttons = {}
        for i, kind in ipairs(Game.ENHANCEMENTS) do
            local b = CreateFrame("Button", nil, m)
            b:SetSize(K.DROP_ICON, K.DROP_ICON)
            Widgets.ActionArt(b, K.DROP_ICON, true)
            Widgets.ActionFilled(b, true)
            K.ModIcon(b.icon, kind)
            b.count = b:CreateFontString(nil, "OVERLAY", nil, 2)
            K.CornerCount(b.count, 11)
            b.count:SetPoint("BOTTOMRIGHT", -1, 2)
            b.kind = kind
            b:SetScript("OnClick", function(f)
                if self.game:DiscardPeg(f.kind) then Widgets.Click("select") end
            end)
            b:SetScript("OnEnter", function(f) self:DropTip(f) end)
            b:SetScript("OnLeave", function() GameTooltip:Hide() end)
            m.buttons[i] = b
        end
        m:SetScript("OnUpdate", function(f, dt)
            local game = self.game
            local st = game and game.state
            if (st ~= "AIM" and st ~= "BUFF") or game:BagSize() == 0 or not f.anchor or not f.anchor:IsVisible() then
                self:HideBagMenu(); return
            end
            if f:IsMouseOver() or f.anchor:IsMouseOver() then f.away = 0; return end
            f.away = (f.away or 0) + dt
            if f.away > K.SELL_LINGER then self:HideBagMenu() end
        end)
        self.bagMenu = m
    end
    m.anchor, m.away = anchor, 0
    m:SetParent(anchor)
    m:SetFrameStrata("DIALOG")
    m:ClearAllPoints()
    -- centred under the board's bag; the pick page's medal sits in the corner, so its tray runs right
    if anchor == self.pegBag then m:SetPoint("TOP", anchor, "BOTTOM", 0, -8)
    else m:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -8) end
    GameTooltip:Hide()
    self:RefreshBagMenu()
    m:Show()
    Widgets.Click("select")
end

function Module:HideBagMenu()
    if self.bagMenu then self.bagMenu.anchor = nil; self.bagMenu:Hide() end
end

-- The tray's row: one button for each enhancement the bag holds, its count on it, centred
-- under the title.
function Module:RefreshBagMenu()
    local m, g = self.bagMenu, self.game
    if not m or not m.anchor then return end
    local held, step = {}, K.DROP_ICON + 6
    for _, b in ipairs(m.buttons) do
        local c = g.bag[b.kind] or 0
        b:SetShown(c > 0)
        b.count:SetText(c)
        if c > 0 then held[#held + 1] = b end
    end
    local row = #held * step - 6
    local w = math.max(row + 20, m.title:GetStringWidth() + 24)
    m:SetSize(w, K.DROP_ICON + 32)
    for i, b in ipairs(held) do
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", m, "TOPLEFT", (w - row) / 2 + (i - 1) * step, -22)
    end
    for _, b in ipairs(held) do
        if b:IsMouseOver() then self:DropTip(b) end
    end
end

-- A tray button's tooltip: the enhancement, how many the bag holds, and what a click does.
function Module:DropTip(b)
    local g, kind = self.game, b.kind
    local col = MOD_GLOW[kind] or GOLD
    GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
    GameTooltip:AddDoubleLine(L["AP_KW_" .. kind:upper()], g.bag[kind] or 0, col[1], col[2], col[3], 1, 1, 1)
    GameTooltip:AddLine(RuneTip(kind, g), 1, 1, 1, true)
    GameTooltip:AddLine(L.AP_BAG_DROP_TIP, 0, 1, 0, true)
    if g.state == "AIM" then GameTooltip:AddLine(L.AP_BAG_DROP_BOARD, 0.6, 0.6, 0.6, true) end
    GameTooltip:Show()
end

-- A peg thrown out of the bag: the tray and the pick page count it, and the board peg that went
-- plain gives off a little dust of its colour.
function Module:OnDiscard(data)
    self:RefreshBagMenu()
    if self.overlay and self.overlay.current == "buffs" then self.overlay.pages.buffs.refresh() end
    local p = data.peg
    if p then
        self:Sparks(p.x, p.y, 6, MOD_GLOW[data.kind] or GOLD)
        self.paintDirty = true
    end
    self:SaveRun()
end

-- A shop ware's tooltip: the enhancement's tip, and how many the bag holds (its price is
-- printed under the ware).
function Module:WareTip(anchor, kind, tier)
    local g, col = self.game, MOD_GLOW[kind] or GOLD
    GameTooltip:SetOwner(anchor, "ANCHOR_TOP")
    GameTooltip:AddLine(L["AP_KW_" .. kind:upper()], col[1], col[2], col[3])
    -- a shop ware's tier, under its name like an item's quality
    if tier then
        local tc = RARITY_COLORS[tier]
        GameTooltip:AddLine(L["AP_RARITY_" .. tier:upper()], tc[1], tc[2], tc[3])
    end
    GameTooltip:AddLine(RuneTip(kind, g), 1, 1, 1, true)
    GameTooltip:AddLine(L.AP_BAG_HAVE:format(g.bag[kind] or 0, g:BagSize(), Game.BAG_MAX), 0.75, 0.92, 1, true)
    GameTooltip:Show()
end

function Module:RefreshTray()
    if not self.bar then return end
    local g = self.game
    self.hudDirty = true      -- the buffs held set the Mult a shot starts from
    self:RefreshBag()
    local held = g:Order()
    local open = g:BuffSlots()
    local pending = self.pendingBuff
    if pending and g.state ~= "BUFF" then pending = nil; self.pendingBuff, self.pendingDrop = nil, nil end
    self.trayByKey = {}
    for i = 1, BarSlots() do
        local s = self:BarSlot(i)
        local key = held[i]
        s.key = key
        s.procOn = nil
        s.proc:Hide()
        if s.procAnim then s.procAnim:Stop() end
        Widgets.ActionFilled(s, key ~= nil)
        local col = { 0.2, 0.19, 0.27 }
        if key then
            local def = Game.BUFF_BY_KEY[key]
            s.icon:SetTexture(BuffTex(key))
            s.icon:Show()
            s.lock:Hide()
            -- waiting on a replace every held buff goes red; once one is marked, only it does
            local drop = pending and g:NeedsReplace(pending) and self.pendingDrop
            local red = pending and g:NeedsReplace(pending) and (not drop or drop == key)
            col = red and { 1, 0.3, 0.25 } or (RARITY_COLORS[def.rarity] or GOLD)
            s.rank:SetText(Module.ShortCounter(g:Counter(key)))
            local kind = Game.SCORE_KIND[key]
            s.scoreKind = kind
            s.kind:SetText(kind == "x" and TIMES or kind == "F" and "+" or kind or "")
            s.kindBadge:Hide()
            local kc = kind and (kind == "x" and KIND_COLORS["+"] or KIND_COLORS[kind])
            if kc then s.kind:SetTextColor(kc[1], kc[2], kc[3]) end
            s.flash:SetVertexColor(col[1], col[2], col[3])
            self.trayByKey[key] = s
            local ench = g.buffEnch and g.buffEnch[key]
            s.enchKind = ench
            if ench then
                local ec = K.ENCHANT_GLOW[ench] or GOLD
                s.ench:SetVertexColor(ec[1], ec[2], ec[3])
            end
            s.ench:SetShown(ench ~= nil)
        else
            s.icon:Hide()
            s.enchKind = nil
            s.ench:Hide()
            s.rank:SetText("")
            s.kind:SetText("")
            s.kindBadge:Hide()
            s.scoreKind = nil
            s.lock:SetShown(i > open)
        end
        -- the frame itself wears the rarity: Forever's red frame, greyed, then tinted
        s.frameArt:SetDesaturated(key ~= nil)
        if key then s.frameArt:SetVertexColor(col[1], col[2], col[3]) else Media.Bronze(s.frameArt) end
        if s.quality then
            s.quality:SetVertexColor(col[1], col[2], col[3], 1)
            s.quality:SetShown(key ~= nil)
        else
            for _, e in ipairs(s.edges) do e:SetColorTexture(col[1], col[2], col[3], 0.95); e:SetShown(key ~= nil) end
        end
        s:SetAlpha(1)
    end
    self:PaintTray()
end

-- Hovering a buff (held, or one of the choices): every other held buff with a keyword in
-- common with it wear the bar's proc outline, faintly. `key` nil clears it.
-- `kw` instead: a keyword on its own (an enhanced or enchanted peg, a shop ware), lighting
-- every held buff that names it.
function Module:LinkHighlight(key, kw)
    local mine
    if kw then
        mine = {}
        if type(kw) == "table" then
            for _, k in pairs(kw) do mine[k] = true end
        else
            mine[kw] = true
        end
        if not next(mine) then mine = nil end
    elseif key then
        mine = {}
        for _, k in ipairs(Keywords(L["AP_B_" .. key:upper() .. "_DESC"])) do mine[k] = true end
        if not next(mine) then mine = nil end
    end
    for _, slot in pairs(self.barSlots or EMPTY) do
        local on = false
        if mine and slot.key and slot.key ~= key then
            for _, k in ipairs(Keywords(L["AP_B_" .. slot.key:upper() .. "_DESC"])) do
                if mine[k] then on = true; break end
            end
        end
        -- a family its name doesn't show (Game.LINK_GROUPS)
        if key and slot.key and Game.LINKED[key] and Game.LINKED[key][slot.key] then on = true end
        -- the held buff a marked upgrade will replace keeps glowing until the pick is settled
        if self.upgradeHold and slot.key == self.upgradeHold then on = true end
        if slot.link and slot.link:IsShown() ~= on then
            slot.link:SetShown(on)
            if slot.linkAnim then
                if on then slot.linkAnim:Play() else slot.linkAnim:Stop() end
            end
        end
    end
end

-- An Enchanted buff's glow breathes on the tray.
function Module:PaintActive()
    local now = GetTime()
    for _, b in pairs(self.trayByKey or EMPTY) do
        if b.enchKind then b.ench:SetAlpha(0.5 + 0.3 * math.sin(now * 1.2 + b.index)) end
    end
end

-- The marked buff choice, when every slot is full and a held buff must make way for it.
function Module:ReplacePick()
    local key = self.pendingBuff
    return key and self.game:NeedsReplace(key) and key or nil
end

-- A buff's counter cut to fit the slot's corner, as Keep Rush shortens a price: "x2.5", "340", "1.4k"
function Module.ShortCounter(c)
    if not c then return "" end
    local x, n = c:match("^(x?)(%-?[%d%.]+e?%+?%d*)$")
    n = tonumber(n)
    if not n then return c end
    if math.abs(n) >= 1000 then return x .. ns.FormatNumber(n, 1000) end
    if math.abs(n) >= 100 then return x .. math.floor(n + 0.5) end
    return c
end

-- Once-a-board buffs go grey when spent.
local SPENT = { shield = "shieldUsed", stone = "stoneUsed" }
function Module:PaintTray()
    local g = self.game
    -- a replace-pick only stands while the buff page is up; otherwise the red tint would stick
    if self.pendingBuff and g.state ~= "BUFF" then
        self.pendingBuff, self.pendingDrop = nil, nil
        return self:RefreshTray()
    end
    for key, b in pairs(self.trayByKey or {}) do
        b.rank:SetText(Module.ShortCounter(g:Counter(key)))
        local used = SPENT[key] and g[SPENT[key]] and true or false
        if b.used ~= used then
            b.used = used
            b.icon:SetDesaturated(used)
            b.icon:SetAlpha(used and 0.5 or 1)
        end
    end
end

-- A buff doing its thing: its slot flares.
function Module:FlashBuff(key)
    local b = key and self.trayByKey and self.trayByKey[key]
    if not b then return end
    b.flash:Show()
    self:AddEffect(function(e)
        local p = e.t / 0.6
        if p >= 1 then b.flash:Hide(); return false end
        b.flash:SetAlpha(1 - p)
        b.flash:SetSize(BAR_SLOT * (1.4 + p), BAR_SLOT * (1.4 + p))
        return true
    end)
end

-- Effects ------------------------------------------------------------------------

-- `tally` puts the effect on the tally's clock, which a click can hurry along.
-- `real`: it runs in real time, not slowed with the play under the shot camera.
-- A finished effect's table is wiped and used again; one a caller holds on to (`kept`) is left be.
function Module:AddEffect(update, tally, real)
    local spare = self.spareEffects
    local e = spare and spare[#spare]
    if e then
        spare[#spare] = nil
        e.t, e.update, e.tally, e.real = 0, update, tally, real
    else
        e = { t = 0, update = update, tally = tally, real = real }
    end
    self.effects[#self.effects + 1] = e
    return e
end

-- `up`: they all kick upward (off a floor, say), not every which way.
function Module:Sparks(x, y, count, color, scale, up)
    if #self.effects > MAX_EFFECTS then return end
    scale = scale or 1
    for _ = 1, count do
        local tex = self.fxPool.Acquire()
        -- the game's own four-point star, twinkling as it flies (a classic WoW sparkle, not a soft streak)
        tex:SetTexture(STAR)
        tex:SetBlendMode("ADD")
        tex:SetVertexColor(color[1] * 0.6 + 0.4, color[2] * 0.6 + 0.4, color[3] * 0.6 + 0.4)
        tex:Show()
        local a = up and math.pi * (1.2 + math.random() * 0.6) or math.random() * math.pi * 2
        local speed = (40 + math.random() * 90) * (0.7 + 0.3 * scale)
        local px, py, vx, vy = x, y, math.cos(a) * speed, math.sin(a) * speed
        local life = 0.35 + math.random() * 0.25
        local seed, turn = math.random() * 6, (math.random() - 0.5) * 6
        self:AddEffect(function(e, dt)
            local p = e.t / life
            if p >= 1 then tex:SetRotation(0); self.fxPool.Release(tex); return false end
            vy = vy + 160 * dt
            px, py = px + vx * dt, py + vy * dt
            Place(tex, px, py)
            local s = 10 * scale * (1 - p * 0.6)
            tex:SetSize(s, s)
            tex:SetRotation(seed + turn * e.t)
            tex:SetAlpha((1 - p) * (0.65 + 0.35 * math.sin(e.t * 38 + seed)))
            return true
        end)
    end
end

-- Twinkles: the game's four-point stars pop up at random spots round (x, y), each swelling and
-- turning as it twinkles, then gone. Staggered over a moment, so they glitter rather than burst.
function Module:Twinkles(x, y, count, color, scale)
    if #self.effects > MAX_EFFECTS then return end
    scale = scale or 1
    for k = 1, count do
        local tex = self.fxPool.Acquire()
        tex:SetTexture(STAR)
        tex:SetBlendMode("ADD")
        tex:SetVertexColor(color[1] * 0.5 + 0.5, color[2] * 0.5 + 0.5, color[3] * 0.5 + 0.5)
        tex:SetAlpha(0)
        tex:Show()
        local a = (k / count + math.random() * 0.3) * math.pi * 2
        local r = (Game.PEG_R + 1 + math.random() * 8) * (0.85 + 0.15 * scale)
        Place(tex, x + math.cos(a) * r, y + math.sin(a) * r)
        local delay = (k - 1) / count * 0.14 + math.random() * 0.04
        local life, size, turn = 0.3 + math.random() * 0.15, (9 + math.random() * 5) * scale, (math.random() - 0.5) * 3
        self:AddEffect(function(e)
            local q = (e.t - delay) / life
            if q >= 1 then tex:SetRotation(0); self.fxPool.Release(tex); return false end
            if q < 0 then return true end
            local w = math.sin(q * math.pi)
            tex:SetSize(size * w + 0.5, size * w + 0.5)
            tex:SetRotation(turn * q)
            tex:SetAlpha(w)
            return true
        end)
    end
end

-- A struck peg flashes like a proc: a gold ring snaps out and a star flares.
-- `scale` grows the flash with the hit; `ringColor` replaces the gold.
function Module:Proc(x, y, color, scale, ringColor)
    if #self.effects > MAX_EFFECTS then return end
    scale = scale or 1
    ringColor = ringColor or GOLD
    local ring, star = self.fxPool.Acquire(), self.fxPool.Acquire()
    ring:SetTexture(Media.Tex("ring"))
    star:SetTexture(STAR)
    for _, t in ipairs({ ring, star }) do
        t:SetBlendMode("ADD")
        Place(t, x, y)
        t:Show()
    end
    ring:SetVertexColor(ringColor[1], ringColor[2], ringColor[3])
    star:SetVertexColor(color[1] * 0.5 + 0.5, color[2] * 0.5 + 0.5, color[3] * 0.5 + 0.5)
    local life = 0.3 + 0.05 * (scale - 1)
    self:AddEffect(function(e)
        local p = e.t / life
        if p >= 1 then
            self.fxPool.Release(ring)
            self.fxPool.Release(star)
            return false
        end
        local ease = 1 - (1 - p) ^ 2
        ring:SetSize((18 + 22 * ease) * scale, (18 + 22 * ease) * scale)
        ring:SetAlpha(1 - p)
        star:SetSize((34 - 20 * p) * scale, (34 - 20 * p) * scale)
        star:SetRotation(p * 1.5)
        star:SetAlpha(1 - p)
        return true
    end)
end

-- Divine Fever's callout: the words slam down from three times their size and land with a
-- shiver, a gold echo of them bursting outward, hold a moment, then lift away. In real time,
-- over the slow motion.
K.FEVER_TEXT, K.FEVER_LIFE = 30, 2
function Module:FeverCallout(x, y, text)
    local fs, echo = self.textPool.Acquire(), self.textPool.Acquire()
    for _, f in ipairs({ echo, fs }) do
        f:SetFont(Friz(), K.FEVER_TEXT, "THICKOUTLINE")
        f:SetText(text)
        f:SetAlpha(0)
        f:Show()
    end
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(2, -2)
    fs:SetTextColor(HOLY[1], HOLY[2], HOLY[3])
    echo:SetShadowOffset(0, 0)
    echo:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
    echo:SetDrawLayer("ARTWORK")
    local scaled = fs.SetTextScale and true
    self:AddEffect(function(e)
        local t = e.t
        if t >= K.FEVER_LIFE then
            for _, f in ipairs({ fs, echo }) do
                if scaled then f:SetTextScale(1) end
                f:SetDrawLayer("OVERLAY"); f:SetAlpha(1)
                self.textPool.Release(f)
            end
            return false
        end
        local scale, a, lift, shiver = 1, 1, 0, 0
        if t < 0.14 then
            local p = t / 0.14
            scale, a = 3 - 2.2 * p * p, p           -- falling in, to just under its size
        elseif t < 0.34 then
            local p = (t - 0.14) / 0.2
            scale = 0.8 + 0.2 * math.sin(p * math.pi * 0.5) + 0.12 * math.sin(p * math.pi) -- and the bounce
            shiver = 3 * (1 - p)
        else
            scale = 1 + 0.025 * math.sin(t * 10)    -- breathing while it holds
            local p = math.max(0, (t - 1.45) / (K.FEVER_LIFE - 1.45))
            lift, a = 40 * p * p, 1 - p
        end
        if scaled then fs:SetTextScale(scale) end
        local sx, sy = (math.random() - 0.5) * shiver, (math.random() - 0.5) * shiver
        Place(fs, x + sx, y - lift + sy)
        fs:SetAlpha(a)
        -- the echo: the moment it lands, a gold copy swells away from it and fades
        local q = (t - 0.14) / 0.5
        if q > 0 and q < 1 then
            if scaled then echo:SetTextScale(1 + 0.9 * q) end
            Place(echo, x, y)
            echo:SetAlpha(0.7 * (1 - q))
        else
            echo:SetAlpha(0)
        end
        return true
    end, nil, true)
end

-- A ring of light bursting out from (x, y) to `size` across. In real time.
function Module:Shockwave(x, y, color, size, life)
    if #self.effects > MAX_EFFECTS then return end
    local ring = self.fxPool.Acquire()
    ring:SetTexture(Media.Tex("ring"))
    ring:SetBlendMode("ADD")
    ring:SetVertexColor(color[1], color[2], color[3])
    Place(ring, x, y)
    ring:Show()
    self:AddEffect(function(e)
        local p = e.t / life
        if p >= 1 then self.fxPool.Release(ring); return false end
        local s = 16 + (size - 16) * (1 - (1 - p) ^ 3)
        ring:SetSize(s, s)
        ring:SetAlpha((1 - p) ^ 1.5)
        return true
    end, nil, true)
end

-- A blade's cut: a thin white stroke drawn along a circle of radius `r` round (x, y),
-- clockwise from `start` through `span`, in `sweep` seconds on the play's clock;
-- each piece of it fades soon after it is drawn, like a sword's edge catching the light.
function Module:Cut(x, y, r, start, span, sweep, fade, width)
    if #self.effects > MAX_EFFECTS then return end
    fade = fade or 0.22
    local N = math.max(3, math.floor(40 * span / (math.pi * 2) + 0.5))
    local step = span / N
    local len = 2 * r * math.sin(step / 2) + 1
    local cuts = {}
    for k = 1, N do
        local a = start + step * (k - 0.5)
        local t = self.fxPool.Acquire()
        t:SetColorTexture(1, 1, 1, 1)
        t:SetBlendMode("ADD")
        t:SetSize(len, width or 1.5)
        t:SetRotation(-(a + math.pi / 2))
        t:SetAlpha(0)
        Place(t, x + math.cos(a) * r, y + math.sin(a) * r)
        t:Show()
        cuts[k] = t
    end
    self:AddEffect(function(e)
        if e.t >= sweep + fade then
            for _, t in ipairs(cuts) do t:SetRotation(0); self.fxPool.Release(t) end
            return false
        end
        for k, t in ipairs(cuts) do
            local age = e.t - sweep * (k - 0.5) / N
            t:SetAlpha(age < 0 and 0 or math.max(0, 1 - age / fade) ^ 1.5 * 0.9)
        end
        return true
    end)
end

-- A Strike's slash across (x, y): two blade strokes carved one after the other into an X, each
-- drawn out from one end with a dark edge under it so it reads over lit pegs and glows, a white
-- core down its middle, held a moment, then fading as it opens out; a flash where they cross.
K.SLASH_DRAW, K.SLASH_GAP, K.SLASH_HOLD, K.SLASH_FADE = 0.07, 0.08, 0.22, 0.35
K.SLASH_FROST = { 0.62, 0.9, 1 }
function Module:Slash(x, y, color, len)
    if #self.effects > MAX_EFFECTS - 3 then return end
    local draw, gap, hold, fade = K.SLASH_DRAW, K.SLASH_GAP, K.SLASH_HOLD, K.SLASH_FADE
    local life = gap + draw + hold + fade
    local a = math.random() * math.pi
    local function Tex(tex, blend, r, g, b, layer)
        local t = self.fxPool.Acquire()
        t:SetTexture(Media.Tex(tex))
        t:SetBlendMode(blend)
        t:SetVertexColor(r, g, b)
        t:SetDrawLayer("OVERLAY", layer)
        t:SetAlpha(0)
        t:Show()
        return t
    end
    local strokes = {}
    for k = 1, 2 do
        local rot = a + (k - 1) * 1.25
        strokes[k] = {
            rot = rot, dx = math.cos(rot), dy = -math.sin(rot), at = (k - 1) * gap,
            dark = Tex("dot", "BLEND", 0, 0, 0, -1),
            glow = Tex("dot", "ADD", color[1], color[2], color[3], 1),
            core = Tex("dot", "ADD", 1, 1, 1, 2),
        }
        for _, t in ipairs({ strokes[k].dark, strokes[k].glow, strokes[k].core }) do t:SetRotation(rot) end
    end
    local flare = Tex("glow", "ADD", color[1], color[2], color[3], 0)
    Place(flare, x, y)
    self:AddEffect(function(e)
        if e.t >= life then
            for _, s in ipairs(strokes) do
                for _, t in ipairs({ s.dark, s.glow, s.core }) do
                    t:SetVertexColor(1, 1, 1); t:SetDrawLayer("OVERLAY", 0); self.fxPool.Release(t)
                end
            end
            flare:SetDrawLayer("OVERLAY", 0)
            self.fxPool.Release(flare)
            return false
        end
        for _, s in ipairs(strokes) do
            local age = e.t - s.at
            if age > 0 then
                -- drawn out from one end, then opening a little and thinning as it fades
                local q = math.min(1, age / draw)
                q = 1 - (1 - q) * (1 - q)
                local f = math.max(0, age - draw - hold) / fade
                local cur = len * q * (1 + 0.15 * f)
                local alpha = 0.8 * (1 - f) ^ 1.5
                local cx, cy = x + s.dx * (cur - len) / 2, y + s.dy * (cur - len) / 2
                local w = 3.75 * (1 - 0.4 * f)
                s.dark:SetSize(cur + 4.5, w * 2.6); s.dark:SetAlpha(0.6 * alpha); Place(s.dark, cx, cy)
                s.glow:SetSize(cur, w * 1.6); s.glow:SetAlpha(alpha); Place(s.glow, cx, cy)
                s.core:SetSize(cur * 0.92, w * 0.55); s.core:SetAlpha(alpha); Place(s.core, cx, cy)
            end
        end
        -- the flash pops as the second stroke lands
        local fa = e.t - gap - draw
        if fa > 0 then
            local p = math.min(1, fa / (hold + fade))
            local sz = len * (0.6 + 0.5 * math.min(1, fa / 0.08))
            flare:SetSize(sz, sz)
            flare:SetAlpha(0.72 * (1 - p) ^ 2)
        end
        return true
    end)
end

-- Whirlwind: the cut goes once round the ring, passing each peg as the game strikes it.
function Module:Whirlwind(data)
    self:Cut(data.x, data.y, data.r, data.start, math.pi * 2, data.time)
end

-- An Echo: the Windfury Weapon proc, built from its own spell art. A white flare on the peg and a
-- pair of wind arcs (a soft one and a sharp one) spinning in round it, tightening as they fade;
-- each further Echo adds a pair a beat later, wider and turning the other way (three at most).
K.WF_COLOR = { 0.8, 0.93, 1 }
-- (a client without the bow arcs, as the Classic ones are, spins a plain white shockwave ring instead)
K.WF_ARC_SOFT = Media.GameFile({ "Spells\\T_VFX_Ring_Bow_Blured_Contrast2", "Spells\\T_VFX_Ring_Bow", "Spells\\Shockwave2White" }, 241075)
K.WF_ARC_SHARP = Media.GameFile({ "Spells\\T_VFX_Ring_Bow", "Spells\\Shockwave2White" }, 167071)
K.WF_FLARE = 167045  -- spells/t_vfx_flare09
K.WF_LIFE, K.WF_GAP, K.WF_TURNS = 0.45, 0.09, 1.6
K.WF_SCALE = 1.15   -- the whole swirl's size, against the peg
function Module:Windfury(x, y, count)
    count = math.min(3, count or 1)
    if #self.effects > MAX_EFFECTS - 2 * count then return end
    local c, d = K.WF_COLOR, Game.PEG_R * 2 * K.WF_SCALE
    local function Tex(tex)
        local t = self.fxPool.Acquire()
        t:SetTexture(tex)
        t:SetBlendMode("ADD")
        t:SetVertexColor(c[1], c[2], c[3])
        t:SetAlpha(0)
        Place(t, x, y)
        t:Show()
        return t
    end
    local flare = Tex(K.WF_FLARE)
    local arcs = {}
    for i = 1, count do
        arcs[i] = {
            soft = Tex(K.WF_ARC_SOFT), sharp = Tex(K.WF_ARC_SHARP),
            at = (i - 1) * K.WF_GAP, spin = i % 2 == 1 and -1 or 1,
            from = math.random() * math.pi, wide = 1 + 0.25 * (i - 1),
        }
    end
    local life, total = K.WF_LIFE, K.WF_LIFE + (count - 1) * K.WF_GAP
    self:AddEffect(function(e)
        if e.t >= total then
            self.fxPool.Release(flare)
            for _, w in ipairs(arcs) do self.fxPool.Release(w.soft); self.fxPool.Release(w.sharp) end
            return false
        end
        -- the flare: a quick bright pop on the peg
        local f = math.min(1, e.t / 0.22)
        flare:SetSize(d * (1.6 + 1.6 * f), d * (1.6 + 1.6 * f))
        flare:SetAlpha((1 - f) ^ 2)
        for _, w in ipairs(arcs) do
            local p = (e.t - w.at) / life
            if p < 0 or p >= 1 then
                w.soft:SetAlpha(0); w.sharp:SetAlpha(0)
            else
                -- fast at first, easing as the arcs close in on the peg
                local ease = 1 - (1 - p) ^ 2
                local s = d * w.wide * (3.4 - 1.6 * ease)
                local rot = w.from + w.spin * ease * K.WF_TURNS * math.pi * 2
                local a = math.min(1, p / 0.12) * (1 - p) ^ 1.3
                w.soft:SetSize(s * 1.15, s * 1.15); w.soft:SetRotation(rot - w.spin * 0.35); w.soft:SetAlpha(a * 0.8)
                w.sharp:SetSize(s, s); w.sharp:SetRotation(rot); w.sharp:SetAlpha(a)
            end
        end
        return true
    end, nil, true)
end

-- Rays of light turning slowly round (x, y), reaching out to `size` and fading. In real time.
function Module:Sunburst(x, y, color, rays, size, life)
    if #self.effects > MAX_EFFECTS then return end
    local list = {}
    for k = 1, rays do
        local t = self.fxPool.Acquire()
        t:SetTexture(Media.Tex("glow"))
        t:SetBlendMode("ADD")
        t:SetVertexColor(color[1], color[2], color[3])
        t:SetDrawLayer("ARTWORK")
        Place(t, x, y)
        t:Show()
        list[k] = t
    end
    local turn, from = (math.random() < 0.5 and -1 or 1) * 0.5, math.random() * math.pi
    self:AddEffect(function(e)
        local p = e.t / life
        if p >= 1 then
            for _, t in ipairs(list) do t:SetRotation(0); t:SetDrawLayer("OVERLAY"); self.fxPool.Release(t) end
            return false
        end
        local reach = size * (0.35 + 0.65 * (1 - (1 - p) ^ 3))
        local a = math.min(1, p / 0.1) * (1 - p) * 0.75
        for k, t in ipairs(list) do
            -- each ray passes through the middle, so `rays` of them make twice as many spokes
            t:SetSize(size * 0.06, reach)
            t:SetRotation(from + k / rays * math.pi + turn * e.t)
            t:SetAlpha(a)
        end
        return true
    end, nil, true)
end

-- A column of light rising out of a bonus bucket, `height` tall: a broad soft glow with a bright
-- core, swelling up from the rim and fading.
function Module:Pillar(x, y, color, height, life)
    if #self.effects > MAX_EFFECTS then return end
    local glow, core = self.fxPool.Acquire(), self.fxPool.Acquire()
    for _, t in ipairs({ glow, core }) do
        t:SetTexture(Media.Tex("glow"))
        t:SetBlendMode("ADD")
        t:Show()
    end
    glow:SetVertexColor(color[1], color[2], color[3])
    core:SetVertexColor(1, 1, 0.85)
    self:AddEffect(function(e)
        local p = e.t / life
        if p >= 1 then self.fxPool.Release(glow); self.fxPool.Release(core); return false end
        local h = height * (1 - (1 - math.min(1, p * 2.5)) ^ 2)
        local a = p < 0.5 and 1 or (1 - (p - 0.5) / 0.5)
        local w = 1 + 0.12 * math.sin(e.t * 30)
        glow:SetSize(46 * w, h * 1.3)
        core:SetSize(14 * w, h)
        Place(glow, x, y - h * 0.5)
        Place(core, x, y - h * 0.45)
        glow:SetAlpha(0.85 * a)
        core:SetAlpha(a)
        return true
    end, nil, true)
end

-- Sparks thrown up out of (x, y) like a fountain, arcing out and falling back.
function Module:Fountain(x, y, count, color, scale)
    if #self.effects > MAX_EFFECTS then return end
    for _ = 1, count do
        local tex = self.fxPool.Acquire()
        tex:SetTexture(STAR)
        tex:SetBlendMode("ADD")
        tex:SetVertexColor(color[1] * 0.6 + 0.4, color[2] * 0.6 + 0.4, color[3] * 0.6 + 0.4)
        tex:Show()
        local px, py = x + (math.random() - 0.5) * 14, y
        local vx, vy = (math.random() - 0.5) * 140 * scale, -(170 + math.random() * 170) * scale
        local life, seed = 0.7 + math.random() * 0.5, math.random() * 6
        self:AddEffect(function(e, dt)
            local p = e.t / life
            if p >= 1 then tex:SetRotation(0); self.fxPool.Release(tex); return false end
            vy = vy + 420 * dt
            px, py = px + vx * dt, py + vy * dt
            Place(tex, px, py)
            local s = 11 * scale * (1 - p * 0.5)
            tex:SetSize(s, s)
            tex:SetRotation(seed + e.t * 5)
            tex:SetAlpha((1 - p) * (0.7 + 0.3 * math.sin(e.t * 40 + seed)))
            return true
        end, nil, true)
    end
end

-- The whole board washes with light for a moment (the plate and frame do not). In real time.
function Module:BoardFlash(color, alpha, life)
    local tex = self.fxPool.Acquire()
    tex:SetColorTexture(color[1], color[2], color[3], 1)
    tex:SetVertexColor(1, 1, 1, 1)
    tex:SetBlendMode("ADD")
    tex:Show()
    local top = ORB_MEDAL + 2
    self:AddEffect(function(e)
        local p = e.t / life
        if p >= 1 then tex:SetBlendMode("BLEND"); self.fxPool.Release(tex); return false end
        -- the board's place on the field, as the camera has it now
        local l, t = self:FX(Game.WALL_INSET), self:FY(top)
        local r, b = self:FX(W - Game.WALL_INSET), self:FY(H)
        tex:SetSize(r - l, b - t)
        Place(tex, (l + r) / 2, (t + b) / 2)
        tex:SetAlpha(alpha * (1 - p) ^ 2)
        return true
    end, nil, true)
end

-- A cleared peg fades quietly, like a gem being disenchanted: it brightens a
-- touch, then dims away with its setting while a mote or two of arcane dust
-- lifts off. Only the rarer pegs give up a shard or more dust.
K.POP_LIFE = 0.2
K.POP_SHARDS = { [0] = 0, 0, 1, 2 }
K.POP_DUST = { [0] = 1, 1, 2, 3 }
K.POP_RANK = { blue = 0, green = 1, purple = 2, orange = 3 }
function Module:PegPop(p)
    local v = p.v
    if not v then return end
    local c = (p.mod and K.MOD_FACE[p.mod] and MOD_GLOW[p.mod]) or COLORS[p.kind]
    local rank = K.POP_RANK[p.kind] or 0
    local face = v.brick and v.tex or v.gem
    local size = v.brick and v.size or GEM_SIZE      -- its true size, not a hit pop's swell
    v.popping = true
    K.PaintMarks(v, nil, nil, nil, true)
    v.shade:Hide(); v.blob:Hide(); v.shine:Hide()
    for _, g in ipairs(v.glints) do g:Hide() end
    v.glintMod = nil
    local function restore()
        v.popping = nil
        face:SetSize(size, size); face:SetAlpha(1)
        v.socket:SetAlpha(1); v.rim:SetAlpha(1); v.glow:SetAlpha(1)
        v.tex:Hide(); v.gem:Hide(); v.glow:Hide(); v.socket:Hide(); v.rim:Hide()
    end
    local busy = #self.effects > MAX_EFFECTS * 0.6
    if #self.effects < MAX_EFFECTS then
        -- shards of the setting fall with a little spin
        for _ = 1, busy and math.ceil(K.POP_SHARDS[rank] / 2) or K.POP_SHARDS[rank] do
            local tex = self.fxPool.Acquire()
            tex:SetColorTexture(1, 0.82 + 0.1 * math.random(), 0.45 + 0.2 * math.random(), 1)
            tex:SetBlendMode("BLEND")
            tex:Show()
            local a = math.random() * math.pi * 2
            local speed = 35 + math.random() * 55
            local px, py, vx, vy = p.x, p.y, math.cos(a) * speed, math.sin(a) * speed - 40
            local spin, turn = math.random() * 6, (math.random() - 0.5) * 14
            local life, w = 0.45 + math.random() * 0.25, 3 + math.random() * 3
            self:AddEffect(function(e, dt)
                local q = e.t / life
                if q >= 1 then self.fxPool.Release(tex); return false end
                vy = vy + 260 * dt
                px, py = px + vx * dt, py + vy * dt
                Place(tex, px, py)
                tex:SetSize(w * (1 - q * 0.4), w * 0.55 * (1 - q * 0.4))
                tex:SetRotation(spin + turn * e.t)
                tex:SetAlpha(q < 0.6 and 1 or (1 - (q - 0.6) / 0.4))
                return true
            end)
        end
        -- arcane dust, lifting off and wavering as it goes
        for _ = 1, busy and 1 or K.POP_DUST[rank] do
            local tex = self.fxPool.Acquire()
            tex:SetTexture(math.random() < 0.5 and STAR or Media.Tex("spark"))
            tex:SetBlendMode("ADD")
            tex:SetVertexColor(c[1] * 0.5 + 0.5, c[2] * 0.5 + 0.5, c[3] * 0.5 + 0.5)
            tex:Show()
            local ox, oy = (math.random() - 0.5) * 14, (math.random() - 0.5) * 10
            local rise, sway, phase = 22 + math.random() * 26, 3 + math.random() * 4, math.random() * 6
            local life, spin = 0.55 + math.random() * 0.4, math.random() * 3
            self:AddEffect(function(e)
                local q = e.t / life
                if q >= 1 then self.fxPool.Release(tex); return false end
                Place(tex, p.x + ox + math.sin(phase + q * 7) * sway, p.y + oy - rise * (1 - (1 - q) ^ 2))
                local s = 11 * math.sin(math.min(1, q * 1.4 + 0.1) * math.pi * 0.9) + 2
                tex:SetSize(s, s)
                tex:SetRotation(spin + q * 2)
                tex:SetAlpha(1 - q * q)
                return true
            end)
        end
    end
    self:AddEffect(function(e)
        if p.v ~= v then restore(); return false end
        local k = e.t / K.POP_LIFE
        if k >= 1 then restore(); return false end
        -- swell and whiten, then collapse away
        local grow = k < 0.3 and (1 + 0.12 * (k / 0.3)) or (1.12 * (1 - ((k - 0.3) / 0.7) ^ 2))
        local fade = k < 0.3 and 1 or (1 - (k - 0.3) / 0.7)
        local white = k < 0.3 and (0.5 * k / 0.3) or 0.5
        face:SetSize(size * grow, size * grow)
        face:SetAlpha(fade)
        face:SetVertexColor(c[1] + (1 - c[1]) * white, c[2] + (1 - c[2]) * white, c[3] + (1 - c[3]) * white)
        v.socket:SetAlpha(fade)
        v.rim:SetAlpha(fade)
        v.glow:SetVertexColor(c[1], c[2], c[3])
        v.glow:SetSize(36 * (1 + 0.5 * grow), 36 * (1 + 0.5 * grow))
        v.glow:SetAlpha(fade)
        return true
    end)
end

-- A struck peg punches: gem and setting swell a quarter and spring back in a blink, under a
-- white flash of the setting's own shape (the classic "you hit it" pop).
function Module:PegPunch(p)
    local v = p.v
    if not (v and v.size) or #self.effects > MAX_EFFECTS then return end
    local face = v.brick and v.tex or v.gem
    local fs, ss = v.brick and v.size or GEM_SIZE, v.size
    local flash = self.fxPool.Acquire()
    flash:SetTexture(v.brick and Module.BrickTex("brick_socket", p.len) or Tex("socket"))
    flash:SetBlendMode("ADD")
    flash:SetVertexColor(1, 1, 1)
    flash:SetRotation(v.brick and K.PegFace(p) or 0)
    Place(flash, p.x, p.y)
    flash:Show()
    v.punch = (v.punch or 0) + 1
    local id = v.punch
    self:AddEffect(function(e)
        local q = e.t / 0.16
        local mine = p.v == v and not v.popping and v.punch == id
        if q >= 1 or not mine then
            flash:SetRotation(0)
            self.fxPool.Release(flash)
            if mine then face:SetSize(fs, fs); v.socket:SetSize(ss, ss); v.shade:SetSize(ss * 1.02, ss * 1.02) end
            return false
        end
        local k = 1 + 0.26 * math.sin(math.pi * q ^ 0.6)
        face:SetSize(fs * k, fs * k)
        v.socket:SetSize(ss * k, ss * k)
        v.shade:SetSize(ss * 1.02 * k, ss * 1.02 * k)
        flash:SetSize(ss * k * 1.05, ss * k * 1.05)
        flash:SetAlpha(0.8 * (1 - q) ^ 2)
        return true
    end)
end

-- The deal and the sweep ---------------------------------------------------------------
-- A new board is dealt onto the table: its pegs drop into their settings row by row from the
-- top, each landing with a little settle. A cleared board's leftover pegs are swept away in a
-- ripple from its middle, falling and fading, before the next one is dealt. While a peg is
-- dealt or swept (v.away) only its own pieces move: its enchantment, marks and setting lights
-- wait until it has landed. The deal is heard as a few pegs set down on felt as the rows land
-- (K.DEAL_TAPS: seconds in, each a different take).
K.DEAL_SPREAD, K.DEAL_FOR, K.DEAL_DROP, K.DEAL_JITTER = 0.5, 0.28, 14, 0.06
K.DEAL_TAPS = { 0.24, 0.46, 0.7 }
K.SWEEP_AT, K.SWEEP_SPREAD, K.SWEEP_FOR, K.SWEEP_DROP = 0.7, 0.4, 0.3, 16

-- A peg's own pieces drawn `dy` below its place, at `a` of their usual light.
function Module.PegAt(p, v, dy, a)
    local x, y = p.x, p.y + dy
    local face = v.brick and v.tex or v.gem
    Place(face, x, y)
    face:SetAlpha(a * ((p.mod == "glass" and not p.lit) and K.GLASS_ALPHA or 1))
    Place(v.socket, x, y); v.socket:SetAlpha(a)
    Place(v.shade, x + 1, y + 1.5); v.shade:SetAlpha(0.38 * a)
    Place(v.blob, x + 1, y + 4.5); v.blob:SetAlpha(0.75 * a)
    Place(v.glow, x, y); v.glow:SetAlpha(a)
    Place(v.rim, x, y); v.rim:SetAlpha(a)
    K.PlaceMarks(v, x, y)
    v.cbKind:SetAlpha(a * K.CB_ALPHA); v.cbEnch:SetAlpha(a * K.CB_ALPHA)
    if v.brick then
        Place(v.shine, x - 2.5, y - 2.5); v.shine:SetAlpha(0.85 * a)
        -- a turning brick keeps turning on its way down, rather than landing with a jump
        if p.move and p.angle then
            local r = K.PegFace(p)
            v.tex:SetRotation(r); v.socket:SetRotation(r); v.rim:SetRotation(r); v.shade:SetRotation(r)
            Module.PlaceShine(v.shine, p)
            Place(v.shine, x - 2.5, y - 2.5)
        end
    end
end

-- Its extras put away while it moves (UpdateEditions brings them back once it has landed).
function Module:PegVeil(v)
    v.twinkle:Hide(); v.mark:Hide(); v.mark2:Hide(); v.edge:Hide(); v.edge2:Hide(); v.aura:Hide()
    for _, m in ipairs(v.motes) do m:Hide() end
    for _, g in ipairs(v.glints) do g:Hide() end
    v.twinkleOn, v.markOn, v.edgeOn, v.edgeKind, v.glintMod = nil, nil, nil, nil, nil
    self.enchDirty = true
end

-- Moves every peg in `list` along its own clock: start(p) gives when it starts (seconds),
-- step(q) where it is at q (0 .. 1) as dy, alpha; `keep` leaves them away at the end.
function Module:MovePegs(list, kind, start, step, life, keep)
    self.dealId = (self.dealId or 0) + 1
    local id = self.dealId
    for _, p in ipairs(list) do
        local v = p.v
        if v and not p.gone then
            self:PegVeil(v)
            v.away, v.awayAt = kind, start(p)
            v.awayDy, v.awayA = step(0)
            Module.PegAt(p, v, v.awayDy, v.awayA)
        end
    end
    self:AddEffect(function(e)
        if self.dealId ~= id or self.shown ~= list then return false end
        local moving = false
        for _, p in ipairs(list) do
            local v = p.v
            if v and v.away == kind then
                local q = (e.t - v.awayAt) / life
                if q >= 1 then
                    v.awayDy, v.awayA = step(1)
                    Module.PegAt(p, v, v.awayDy, v.awayA)
                    if not keep then v.away = nil; self.paintDirty = true end
                else
                    moving = true
                    if q > 0 then
                        v.awayDy, v.awayA = step(q)
                        Module.PegAt(p, v, v.awayDy, v.awayA)
                    elseif p.move then
                        -- a moving piece not yet started still goes round, out of sight
                        Module.PegAt(p, v, v.awayDy, v.awayA)
                    end
                end
            end
        end
        return moving
    end, nil, true)
end

function K.DealStep(q)
    -- out, with a small overshoot that settles
    local t = q - 1
    local e = 1 + 2.6 * t * t * t + 1.6 * t * t
    return -K.DEAL_DROP * (1 - e), math.min(1, q * 2.5)
end
function K.SweepStep(q) return K.SWEEP_DROP * q * q, 1 - q * q end

function Module:DealPegs()
    local list = self.shown
    if not list or #list == 0 then return end
    local top, bottom = math.huge, -math.huge
    for _, p in ipairs(list) do top, bottom = math.min(top, p.y), math.max(bottom, p.y) end
    local span = math.max(1, bottom - top)
    -- a moving piece is dealt with the rest of its ring or row, all at once, at the row of
    -- its middle (the ring's hub, the slide's rest): dealt by where each happened to be,
    -- they would land one by one as they went round
    local seed = math.random() * K.DEAL_JITTER
    self:MovePegs(list, "deal", function(p)
        local m = p.move
        if m then
            local y = m[1] == "spin" and m[3] or p.by or p.y
            return math.max(0, math.min(1, (y - top) / span)) * K.DEAL_SPREAD + seed
        end
        return (p.y - top) / span * K.DEAL_SPREAD + math.random() * K.DEAL_JITTER
    end, K.DealStep, K.DEAL_FOR)
    local id = self.dealId
    for k, at in ipairs(K.DEAL_TAPS) do
        self:Later(at, function()
            if self.dealId == id then Media.Play("pegs/sounds/fid_land" .. k) end
        end)
    end
end

function Module:SweepPegs()
    local list = self.shown
    if not list or #list == 0 then return end
    local cx, cy = W / 2, (ORB_MEDAL + H) / 2
    local far = math.sqrt(cx * cx + (H - cy) ^ 2)
    self:MovePegs(list, "swept", function(p)
        return math.sqrt((p.x - cx) ^ 2 + (p.y - cy) ^ 2) / far * K.SWEEP_SPREAD
    end, K.SweepStep, K.SWEEP_FOR, true)
end

-- Dust in the lamp's light: a few motes drift slowly over the table, showing only where the
-- lamp falls and fading in and out over their long lives, far fainter and slower than any hit.
-- K.DUST: how many, their alpha at the brightest, size, life (seconds), drift (px per second).
K.DUST = { 8, 0.16, 3, 12, 5 }
function Module:LampDust(dt)
    local motes = self.lampDust
    local n, alpha, size, life, drift = K.DUST[1], K.DUST[2], K.DUST[3], K.DUST[4], K.DUST[5]
    local top = ORB_MEDAL + 2
    if not motes then
        motes = {}
        for k = 1, n do
            local t = self.world:CreateTexture(nil, "BACKGROUND", nil, 2)
            t:SetTexture(Media.Tex("glow"))
            t:SetBlendMode("ADD")
            t:SetVertexColor(1, 0.9, 0.72)
            t:SetSize(size, size)
            t:SetAlpha(0)
            -- staggered through their first lives, so they never all come and go together
            motes[k] = { tex = t, age = life, life = life, first = k / n }
        end
        self.lampDust = motes
    end
    for _, m in ipairs(motes) do
        m.age = m.age + dt
        if m.age >= m.life then
            m.life = life * (0.75 + 0.5 * math.random())
            m.age, m.first = (m.first or 0) * m.life, nil
            m.x, m.y = W * (0.2 + 0.6 * math.random()), top + 16 + (H * 0.7) * math.random()
            m.vx, m.vy = (math.random() - 0.5) * 2 * drift, (math.random() - 0.3) * drift * 0.6
            m.seed = math.random() * 6
        end
        if m.x then
            local p = m.age / m.life
            m.x = m.x + (m.vx + math.sin(m.age * 0.7 + m.seed) * drift * 0.4) * dt
            m.y = m.y + m.vy * dt
            -- the lamp's pool: brightest under its middle, gone by the board's sides and foot
            local lx, ly = (m.x - W / 2) / (W * 0.45), (m.y - top) / (H * 0.85)
            local light = math.max(0, 1 - lx * lx - ly * ly)
            Place(m.tex, m.x, m.y)
            m.tex:SetAlpha(alpha * light * math.sin(p * math.pi))
        end
    end
end

-- Now and then a glint crosses an unlit gem, as an item icon catches the light.
function Module:Glints(dt)
    self.glintT = (self.glintT or 0) - dt
    if self.glintT > 0 or #self.effects > MAX_EFFECTS * 0.5 then return end
    self.glintT = 0.3 + math.random() * 0.45
    local shown = self.shown
    if not shown or #shown == 0 then return end
    local p = shown[math.random(#shown)]
    if p.lit or p.gone or not p.v or p.v.away or p.angle then return end
    local tex = self.fxPool.Acquire()
    tex:SetTexture(STAR)
    tex:SetBlendMode("ADD")
    tex:SetVertexColor(1, 1, 0.9)
    Place(tex, p.x - GEM_SIZE * 0.2, p.y - GEM_SIZE * 0.2)
    tex:Show()
    self:AddEffect(function(e)
        local q = e.t / 0.45
        if q >= 1 or p.gone or p.lit then tex:SetRotation(0); self.fxPool.Release(tex); return false end
        local s = 12 * math.sin(q * math.pi)
        tex:SetSize(s + 0.5, s + 0.5)
        tex:SetRotation(q * 1.2)
        tex:SetAlpha(math.sin(q * math.pi))
        return true
    end)
end

-- Lit pegs breathe while the shot plays, each out of step, so its path reads at a glance.
function Module:LitBreath()
    local t = GetTime()
    for _, p in ipairs(self.shown or EMPTY) do
        local v = p.v
        if v and p.lit and not p.gone and not v.popping then
            v.glow:SetAlpha(0.6 + 0.4 * (0.5 + 0.5 * math.sin(t * 5 + p.x * 0.07)))
        end
    end
end

-- A peg's setting as it lights: the gold rim swells, blazing, then settles
-- to its size and stays lit until the peg is taken away.
function Module:RimFlare(p)
    local v = p.v
    if not (v and v.rim and v.size) then return end
    local rim, size, life = v.rim, v.size, 0.25
    self:AddEffect(function(e)
        if p.v ~= v or p.gone or not p.lit then return false end
        local k = math.min(1, e.t / life)
        local grow = (1 - k) * 0.45
        rim:SetSize(size * (1 + grow), size * (1 + grow))
        rim:SetAlpha(1)
        return k < 1
    end)
end

-- The blue pegs call to be hit: each glow breathes in its own time, and
-- now and then one gives off a sparkle that drifts up and goes out.
function Module:PowerPegs(dt)
    local power = self.powerPegs
    if not power or #power == 0 then return end
    local now = GetTime()
    for i, p in ipairs(power) do
        local v = p.v
        if v and not p.lit and not p.gone and not v.away then
            local w = 0.5 + 0.5 * math.sin(now * 2.4 + i * 1.7)
            v.glow:SetAlpha(0.6 + 0.4 * w)
            local size = (v.halo or 36) + 6 * w
            v.glow:SetSize(size, size)
        end
    end
    self.sparkleT = (self.sparkleT or 0) + dt
    if self.sparkleT < POWER_SPARKLE or #self.effects > MAX_EFFECTS then return end
    self.sparkleT = 0
    local p = power[math.random(#power)]
    if p.lit or p.gone or (p.v and p.v.away) then return end
    local c = COLORS.green
    local star = self.fxPool.Acquire()
    star:SetTexture(STAR)
    star:SetBlendMode("ADD")
    star:SetVertexColor(c[1] * 0.4 + 0.6, c[2] * 0.4 + 0.6, c[3] * 0.4 + 0.6)
    star:Show()
    local x, y = p.x + (math.random() - 0.5) * 16, p.y + (math.random() - 0.5) * 10
    local spin, life = math.random() * 1.5, 0.7
    self:AddEffect(function(e)
        local q = e.t / life
        if q >= 1 then self.fxPool.Release(star); return false end
        Place(star, x, y - 12 * q)
        local size = 11 * math.sin(q * math.pi)
        star:SetSize(size, size)
        star:SetRotation(spin + q)
        star:SetAlpha(1 - q * q)
        return true
    end)
end

-- An orb's trail: a fixed ring of motes, each fading where it was left. Reused in
-- turn, so a busy shot makes no garbage. Retro arcade style: no smooth smear; each
-- dot steps down through a few hard levels (bright for a beat, so the lit trail is
-- short, then a dim ghost that lingers), like a 2000s Flash game's afterimages.
-- Only an orb's own trail (`hot`) is at full light, with a warm white core in each dot;
-- everything else that leaves motes (score flying to the tally, comets, spell missiles)
-- is quieter and smaller, so the orb is always the trail the eye follows.
local MOTES, MOTE_LIFE = 112, 0.9
-- the steps: {until this share of its life, alpha, size, core alpha, core size} (a field, not a local: the file is at Lua's 200-local cap)
Module.MOTE_STEPS = { { 0.12, 0.8, 14, 0.8, 9 }, { 0.28, 0.5, 12, 0.55, 7 }, { 0.5, 0.28, 10, 0.3, 5 }, { 1, 0.12, 9, 0.1, 4 } }
K.MOTE_HOT_LIFE = 0.5           -- an orb's own motes fade in this share of the usual life: a trail half as long
K.MOTE_QUIET = { 0.45, 0.7 }   -- a quiet mote's share of the light and the size
K.MOTE_CORE_WHITE = 0.6         -- the core: this much white, the rest the orb's colour
-- The particles on the board (Trails.lua): the Wardrobe's orb trails and the Fever's fireworks.
function Module:LooksFX()
    self.trailFX = self.trailFX or ns.PegTrails.New(self.ballLayer, 1)
    return self.trailFX
end

function Module:Mote(x, y, color, hot, lifeK)
    local ring = self.motes
    if not ring then
        ring = { at = 0 }
        for k = 1, MOTES do
            local t = self.ballLayer:CreateTexture(nil, "OVERLAY")
            t:SetTexture(GAME_GLOW or Media.Tex("glow"))
            t:SetBlendMode("ADD")
            t:Hide()
            local core = self.ballLayer:CreateTexture(nil, "OVERLAY", nil, 1)
            core:SetTexture(GAME_GLOW or Media.Tex("glow"))
            core:SetBlendMode("ADD")
            core:Hide()
            ring[k] = { tex = t, core = core, age = MOTE_LIFE }
        end
        self.motes = ring
    end
    ring.at = ring.at % MOTES + 1
    local m = ring[ring.at]
    m.age, m.step, m.hot = 0, nil, hot and true or false
    m.life = (hot and MOTE_LIFE * K.MOTE_HOT_LIFE or MOTE_LIFE) * (lifeK or 1)
    m.tex:SetVertexColor(color[1], color[2], color[3])
    Place(m.tex, x, y)
    m.tex:Show()
    if hot then
        local w = K.MOTE_CORE_WHITE
        m.core:SetVertexColor(w + (1 - w) * color[1], w + (1 - w) * color[2], w + (1 - w) * color[3])
        Place(m.core, x, y)
        m.core:Show()
    else
        m.core:Hide()
    end
end

function Module:UpdateMotes(dt)
    local ring = self.motes
    if not ring then return end
    for k = 1, MOTES do
        local m = ring[k]
        local life = m.life or MOTE_LIFE
        if m.age < life then
            m.age = m.age + dt
            local p = m.age / life
            if p >= 1 then
                m.tex:Hide()
                m.core:Hide()
            else
                local steps = Module.MOTE_STEPS
                local step = steps[#steps]
                for _, st in ipairs(steps) do
                    if p < st[1] then step = st; break end
                end
                if m.step ~= step then
                    m.step = step
                    if m.hot then
                        m.tex:SetSize(step[3], step[3])
                        m.tex:SetAlpha(step[2])
                        m.core:SetSize(step[5], step[5])
                        m.core:SetAlpha(step[4])
                    else
                        local q = K.MOTE_QUIET
                        m.tex:SetSize(step[3] * q[2], step[3] * q[2])
                        m.tex:SetAlpha(step[2] * q[1])
                    end
                end
            end
        end
    end
end

-- A link between two things on the board, in the manner of a classic spell. With no colour it is
-- lightning (Chain Lightning, Lightning Shield): a thin jagged bolt that flickers and is gone. `ray` is a
-- straight beam (Death Ray). Anything else (an enchantment spreading, Thorns, a corruption) flies as a
-- spell missile: a glowing head with a star at its heart, arcing over in a quick ease-out and leaving
-- the orb's stepped motes behind, then a burst where it lands. No line lies across the board.
function Module:Beam(from, to, delay, color, ray)
    if #self.effects > MAX_EFFECTS then return end
    local dx, dy = to.x - from.x, to.y - from.y
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist < 1 then return end
    if not color or ray then
        color = color or STORM
        -- a jagged bolt: segments kinked off the straight line, 2 px, flickering for 0.25 s
        local segs, pts = ray and 1 or math.max(2, math.min(5, math.floor(dist / 28))), { { from.x, from.y } }
        local nx, ny = -dy / dist, dx / dist
        for k = 1, segs - 1 do
            local f, off = k / segs, (math.random() - 0.5) * math.min(16, dist * 0.18)
            pts[#pts + 1] = { from.x + dx * f + nx * off, from.y + dy * f + ny * off }
        end
        pts[#pts + 1] = { to.x, to.y }
        local lines = {}
        for k = 1, segs do
            local t = self.fxPool.Acquire()
            local ax, ay, bx, by = pts[k][1], pts[k][2], pts[k + 1][1], pts[k + 1][2]
            t:SetColorTexture(color[1] * 0.5 + 0.5, color[2] * 0.5 + 0.5, color[3] * 0.5 + 0.5, 1)
            t:SetBlendMode("ADD")
            t:SetSize(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) + 1, 2)
            t:SetRotation(-math.atan2(by - ay, bx - ax))
            Place(t, (ax + bx) / 2, (ay + by) / 2)
            t:SetAlpha(0)
            t:Show()
            lines[k] = t
        end
        local life, hit = 0.25, false
        self:AddEffect(function(e)
            local q = (e.t - delay) / life
            if q >= 1 then
                for _, t in ipairs(lines) do t:SetRotation(0); self.fxPool.Release(t) end
                return false
            end
            if q < 0 then return true end
            if not hit then hit = true; self:Sparks(to.x, to.y, 3, color) end
            for _, t in ipairs(lines) do t:SetAlpha((1 - q) * (0.35 + 0.4 * math.random())) end
            return true
        end)
        return
    end
    local head, star = self.fxPool.Acquire(), self.fxPool.Acquire()
    head:SetTexture(Media.Tex("glow"))
    star:SetTexture(STAR)
    head:SetVertexColor(color[1], color[2], color[3])
    star:SetVertexColor(color[1] * 0.4 + 0.6, color[2] * 0.4 + 0.6, color[3] * 0.4 + 0.6)
    for _, t in ipairs({ head, star }) do t:SetBlendMode("ADD"); t:SetAlpha(0); t:Show() end
    local nx, ny = -dy / dist, dx / dist
    local bend = (math.random() < 0.5 and -1 or 1) * dist * 0.18
    local life = math.max(0.14, math.min(0.32, dist / 420))
    local trail = 0
    self:AddEffect(function(e, dt)
        local q = (e.t - delay) / life
        if q < 0 then return true end
        if q >= 1 then
            star:SetRotation(0)
            self.fxPool.Release(head)
            self.fxPool.Release(star)
            self:Sparks(to.x, to.y, 4, color)
            return false
        end
        local f = 1 - (1 - q) ^ 2
        local arc = math.sin(f * math.pi) * bend
        local x, y = from.x + dx * f + nx * arc, from.y + dy * f + ny * arc
        Place(head, x, y)
        Place(star, x, y)
        head:SetSize(16, 16)
        head:SetAlpha(0.8)
        star:SetSize(11, 11)
        star:SetRotation(e.t * 9)
        star:SetAlpha(0.9)
        trail = trail + dt
        if trail >= 0.02 then trail = 0; self:Mote(x, y, color) end
        return true
    end)
end

-- An explosion: a white-hot flash, a ring of flame that swells out to the blast's reach with a
-- thin shockwave ahead of it, little pops going off round its edge, and smoke that billows out of
-- it, rises and thins away.
-- smoke: puffs, their life, alpha at the thickest, rise (field units); pops: how many, over how long
K.BLAST_SMOKE, K.BLAST_SMOKE_LIFE, K.BLAST_SMOKE_A, K.BLAST_RISE = 11, 1.5, 0.8, 34
K.BLAST_POPS, K.BLAST_POP_SPAN = 5, 0.32
-- `boom`: a real explosion, with all of that; without it (the shield) the ring and glow alone.
function Module:Blast(x, y, r, color, boom)
    color = color or FIRE
    local ring, core, flash, wave = self.fxPool.Acquire(), self.fxPool.Acquire(), self.fxPool.Acquire(), self.fxPool.Acquire()
    ring:SetTexture(Media.Tex("ring"))
    wave:SetTexture(Media.Tex("ring"))
    core:SetTexture(Media.Tex("glow"))
    flash:SetTexture(Media.Tex("glow"))
    for _, t in ipairs({ ring, core, flash, wave }) do
        t:SetBlendMode("ADD")
        t:SetVertexColor(color[1], color[2], color[3])
        Place(t, x, y)
        t:Show()
    end
    flash:SetVertexColor(1, 0.95, 0.8)
    if not boom then flash:SetAlpha(0); wave:SetAlpha(0) end
    wave:SetVertexColor(color[1] * 0.4 + 0.6, color[2] * 0.4 + 0.6, color[3] * 0.4 + 0.6)
    if boom then self:BoardShake(2.5) end
    local life = 0.45
    self:AddEffect(function(e)
        local p = e.t / life
        if p >= 1 then
            self.fxPool.Release(ring)
            self.fxPool.Release(core)
            self.fxPool.Release(flash)
            self.fxPool.Release(wave)
            return false
        end
        local ease = 1 - (1 - p) ^ 2
        ring:SetSize(r * 2 * ease + 8, r * 2 * ease + 8)
        ring:SetAlpha(1 - p)
        core:SetSize(r * 1.4 * ease + 16, r * 1.4 * ease + 16)
        core:SetAlpha(0.8 * (1 - p))
        -- the flash is over in a blink; the shockwave outruns the flame and is gone by the time it lands
        if not boom then return true end
        local f = math.min(1, p * 4)
        flash:SetSize(r * (0.6 + 0.7 * f) + 10, r * (0.6 + 0.7 * f) + 10)
        flash:SetAlpha((1 - f) ^ 2)
        local w = math.min(1, p * 1.8)
        local ws = r * 2.5 * (1 - (1 - w) ^ 3) + 8
        wave:SetSize(ws, ws)
        wave:SetAlpha(0.7 * (1 - w))
        return true
    end)
    if not boom or #self.effects > MAX_EFFECTS then return end
    self:BlastPops(x, y, r, color)
    self:BlastSmoke(x, y, r, color)
end

-- Firecracker pops round a blast's edge, one after another: each a quick hot flash, a small ring
-- and a spit of sparks.
function Module:BlastPops(x, y, r, color)
    local pops = {}
    for k = 1, K.BLAST_POPS do
        local a, d = math.random() * math.pi * 2, r * (0.35 + math.random() * 0.6)
        pops[k] = { x = x + math.cos(a) * d, y = y + math.sin(a) * d,
            at = 0.05 + (k - 1) / K.BLAST_POPS * K.BLAST_POP_SPAN + math.random() * 0.04,
            size = 20 + math.random() * 12 }
    end
    local live = K.BLAST_POPS
    self:AddEffect(function(e)
        for _, q in ipairs(pops) do
            local p = (e.t - q.at) / 0.16
            if p >= 0 and not q.glow then
                q.glow, q.ring = self.fxPool.Acquire(), self.fxPool.Acquire()
                q.glow:SetTexture(Media.Tex("glow"))
                q.ring:SetTexture(Media.Tex("ring"))
                for _, t in ipairs({ q.glow, q.ring }) do
                    t:SetBlendMode("ADD")
                    t:SetVertexColor(color[1] * 0.5 + 0.5, color[2] * 0.5 + 0.5, color[3] * 0.5 + 0.5)
                    Place(t, q.x, q.y)
                    t:Show()
                end
                self:Sparks(q.x, q.y, 4, color, 0.7)
            end
            if q.glow and not q.done then
                if p >= 1 then
                    self.fxPool.Release(q.glow)
                    self.fxPool.Release(q.ring)
                    q.done, live = true, live - 1
                else
                    local s = q.size * (p < 0.3 and p / 0.3 or 1 - (p - 0.3) * 0.6)
                    q.glow:SetSize(s, s)
                    q.glow:SetAlpha(p < 0.3 and 1 or (1 - p) / 0.7)
                    local rs = q.size * (0.4 + 1.1 * (1 - (1 - p) ^ 2))
                    q.ring:SetSize(rs, rs)
                    q.ring:SetAlpha(0.8 * (1 - p))
                end
            end
        end
        return live > 0
    end)
end

-- The blast's smoke: puffs push out from the middle, swell, lift and thin away. Lit by the fire
-- at first, cooling to grey. Drawn under the flame (ARTWORK) and blended, not added, so it darkens.
function Module:BlastSmoke(x, y, r, color)
    local puffs = {}
    local glass = color ~= FIRE
    for k = 1, K.BLAST_SMOKE do
        local t = self.fxPool.Acquire()
        t:SetTexture(Media.Tex("smoke"))
        t:SetBlendMode("BLEND")
        t:SetDrawLayer("ARTWORK")
        t:SetAlpha(0)
        t:Show()
        local a = (k / K.BLAST_SMOKE + math.random() * 0.15) * math.pi * 2
        puffs[k] = { tex = t, a = a, from = r * 0.12 * math.random(), to = r * (0.45 + math.random() * 0.35),
            size = r * (0.75 + math.random() * 0.5) + 14, delay = math.random() * 0.08,
            life = K.BLAST_SMOKE_LIFE * (0.75 + math.random() * 0.45), rise = K.BLAST_RISE * (0.6 + math.random() * 0.8),
            turn = (math.random() - 0.5) * 0.8, spin = (math.random() - 0.5) * 0.7 }
    end
    -- the grey it cools to: soot for fire, a pale glitter dust for flying glass
    local cool = glass and { color[1] * 0.4 + 0.5, color[2] * 0.4 + 0.5, color[3] * 0.4 + 0.5 } or { 0.55, 0.52, 0.5 }
    local live = #puffs
    self:AddEffect(function(e)
        for _, q in ipairs(puffs) do
            if q.tex then
                local p = (e.t - q.delay) / q.life
                if p >= 1 then
                    q.tex:SetRotation(0)
                    q.tex:SetDrawLayer("OVERLAY")
                    self.fxPool.Release(q.tex)
                    q.tex, live = nil, live - 1
                elseif p >= 0 then
                    local out = 1 - (1 - p) ^ 3
                    local d = q.from + (q.to - q.from) * out
                    Place(q.tex, x + math.cos(q.a) * d, y + math.sin(q.a) * d - q.rise * p)
                    local s = q.size * (0.45 + 0.55 * out)
                    q.tex:SetSize(s, s)
                    q.tex:SetRotation(q.turn + q.spin * p)
                    local hot = math.max(0, 1 - p * 3.5)
                    q.tex:SetVertexColor(cool[1] + (color[1] - cool[1]) * hot, cool[2] + (color[2] - cool[2]) * hot, cool[3] + (color[3] - cool[3]) * hot)
                    q.tex:SetAlpha(K.BLAST_SMOKE_A * math.min(1, p / 0.08) * (1 - p) ^ 1.1)
                end
            end
        end
        return live > 0
    end)
end

-- The line for an orb a buff gave: "+1 orb (Source)", or with several
-- "+2 orbs (Source)". A name of two words or more gives only its first.
function Module.BonusOrb(source, count)
    source = source:match("^(%S+)") or source
    if count and count > 1 then return L.AP_BONUS_ORBS:format(count, source) end
    return L.AP_BONUS_ORB:format(source)
end

-- A bonus orb's line pops at a plain blue +N's size (ScorePop's base 13 at its
-- smallest: 16 * 0.85, less FloatText's own +3), in white.
K.BONUS_ORB_SIZE = math.floor(16 * 0.85 + 0.5) - 3
K.BONUS_ORB_COLOR = { 1, 1, 1 }

-- Score popups in the manner of WoW's floating combat text: Friz Quadrata,
-- outlined with a drop shadow, a quick swell as it appears, then a rise.
-- A message that would land on one still showing is set below it, so a
-- board's end, bonuses and buff messages stack in a column instead of
-- piling up. `loose` (a peg's own points) skips that, and is not in the way.
-- `badge`, a colour, sets the text on a filled chip of it.
function Module:FloatText(x, y, text, size, color, rise, life, loose, badge)
    local fs = self.textPool.Acquire()
    fs:SetFont(Friz(), size + 3, "OUTLINE")
    fs:SetShadowColor(0, 0, 0, 0.9)
    fs:SetShadowOffset(1, -1)
    fs:SetTextColor(color[1], color[2], color[3])
    fs:SetText(text)
    fs:Show()
    local chip
    if badge then
        chip = self.fxPool.Acquire()
        chip:SetDrawLayer("ARTWORK")
        chip:SetBlendMode("BLEND")
        chip:SetVertexColor(1, 1, 1, 1)
        chip:SetColorTexture(badge[1], badge[2], badge[3], 1)
        chip:SetSize((fs:GetStringWidth() or 20) + 8 * K.zoom, (size + 7) * K.zoom)
        chip:Show()
    end
    -- the big callouts (Board cleared! and the like) hang above the board and cast a shadow on it:
    -- the words again in black, down and to the right, over a soft dark pool
    local shadow, pool
    if size >= K.CAST_SIZE then
        shadow = self.textPool.Acquire()
        shadow:SetFont(Friz(), size + 3, "")
        shadow:SetShadowOffset(0, 0)
        shadow:SetTextColor(0, 0, 0)
        shadow:SetText((text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")))    -- colour codes would light the shadow
        shadow:SetDrawLayer("ARTWORK")
        shadow:Show()
        pool = self.fxPool.Acquire()
        pool:SetTexture(Media.Tex("glow"))
        pool:SetBlendMode("BLEND")
        pool:SetVertexColor(0, 0, 0, 1)
        pool:SetDrawLayer("ARTWORK", -1)
        pool:Show()
    end
    life = life or 0.9
    rise = rise or 26
    local list = self.floats
    if not list then list = {}; self.floats = list end
    local me = { x = x, cy = y, w = #text * (size + 3) * 0.5, h = size + 10, text = text }
    if not loose then
        -- the same message again (a board restarted) replaces the one still showing
        for i = #list, 1, -1 do
            if list[i].text == text then list[i].dead = true; table.remove(list, i) end
        end
        for _ = 1, 12 do
            local moved = false
            for _, o in ipairs(list) do
                if math.abs(x - o.x) < (me.w + o.w) / 2 and math.abs(y - o.cy) < (me.h + o.h) / 2 then
                    y = o.cy + (me.h + o.h) / 2
                    moved = true
                end
            end
            if not moved then break end
        end
        me.cy = y
        list[#list + 1] = me
    end
    self:AddEffect(function(e)
        local p = e.t / life
        if p >= 1 or me.dead then
            if fs.SetTextScale then fs:SetTextScale(1) end
            self.textPool.Release(fs)
            if chip then chip:SetDrawLayer("OVERLAY"); chip:SetAlpha(1); self.fxPool.Release(chip) end
            if shadow then
                if shadow.SetTextScale then shadow:SetTextScale(1) end
                shadow:SetDrawLayer("OVERLAY"); shadow:SetAlpha(1); self.textPool.Release(shadow)
                pool:SetDrawLayer("OVERLAY"); pool:SetVertexColor(1, 1, 1, 1); pool:SetAlpha(1); self.fxPool.Release(pool)
            end
            for i, o in ipairs(list) do if o == me then table.remove(list, i); break end end
            return false
        end
        local scale = p < 0.12 and (1.5 - 0.5 * p / 0.12) or 1
        if fs.SetTextScale then fs:SetTextScale(scale) end
        me.cy = y - rise * (1 - (1 - p) ^ 3)
        Place(fs, x, me.cy)
        local alpha = p < 0.65 and 1 or (1 - (p - 0.65) / 0.35)
        fs:SetAlpha(alpha)
        if chip then
            Place(chip, x, me.cy)
            chip:SetSize(((fs:GetStringWidth() or 20) + 8 * K.zoom) * scale, (size + 7) * K.zoom * scale)
            chip:SetAlpha(alpha)
        end
        if shadow then
            -- it lands as the words drop into place: further off and fainter while they are big
            local lift = scale - 1
            local dx, dy = K.CAST_X + 6 * lift, K.CAST_Y + 10 * lift
            if shadow.SetTextScale then shadow:SetTextScale(scale) end
            Place(shadow, x + dx, me.cy + dy)
            shadow:SetAlpha(alpha * (K.CAST_ALPHA - 0.25 * lift))
            Place(pool, x + dx, me.cy + dy)
            pool:SetSize(((fs:GetStringWidth() or 60) + 40 * K.zoom) * scale, (size + 30) * K.zoom * scale)
            pool:SetAlpha(alpha * 0.45)
        end
        return true
    end)
end

-- A buff's doings that bring no orb (a Proc, a Fading buff worn off, Last Stand...) go in a
-- kill feed down from the top right instead of over the board: plain outlined lines, the
-- newest on top sliding in from the right, the rest stepping down, each fading after a while.
K.FEED_MAX, K.FEED_LIFE, K.FEED_STEP, K.FEED_TOP, K.FEED_RIGHT = 5, 3, 18, 58, 14
function Module:Feed(text, color, life)
    life = life or K.FEED_LIFE
    local feed = self.feed
    if not feed then feed = {}; self.feed = feed end
    -- the same line again just starts over at the top
    for i = #feed, 1, -1 do
        if feed[i].text == text then feed[i].dead = true; table.remove(feed, i) end
    end
    local fs = self.textPool.Acquire()
    fs:SetFont(Friz(), 13, "OUTLINE")
    fs:SetShadowColor(0, 0, 0, 0.9)
    fs:SetShadowOffset(1, -1)
    fs:SetTextColor(color[1], color[2], color[3])
    fs:SetText(text)
    fs:SetAlpha(0)
    fs:Show()
    local me = { text = text, row = 1 }
    table.insert(feed, 1, me)
    for i = K.FEED_MAX + 1, #feed do feed[i].dead = true; feed[i] = nil end
    self:AddEffect(function(e, dt)
        if e.t >= life or me.dead then
            if fs.SetTextScale then fs:SetTextScale(1) end
            self.textPool.Release(fs)
            for i, o in ipairs(feed) do if o == me then table.remove(feed, i); break end end
            return false
        end
        local slot = 1
        for i, o in ipairs(feed) do if o == me then slot = i; break end end
        me.row = me.row + (slot - me.row) * math.min(1, dt * 12)
        local slide = e.t < 0.18 and (1 - e.t / 0.18) ^ 2 * 40 or 0
        local half = (fs:GetStringWidth() or 0) / 2
        fs:ClearAllPoints()
        Place(fs, self:FX(W - K.FEED_RIGHT + slide) - half, self:FY(K.FEED_TOP + (me.row - 1) * K.FEED_STEP))
        local left = life - e.t
        fs:SetAlpha(math.min(1, e.t / 0.12, left / 0.5))
        return true
    end, nil, true)
end

-- The board's name, as the zone name shows on entering one: a line that fades in
-- sliding a little, holds, and fades out. It stands on its own, low on the field
-- above the bucket (away from the cannon, so fast aiming is never covered)
-- and outside the stack of floating text, so nothing lands on it or moves it.
K.BANNER_IN, K.BANNER_HOLD, K.BANNER_OUT = 0.25, 2.4, 0.35
function Module:Banner(text)
    if self.banner then self.banner.dead = true end
    local fs = self.textPool.Acquire()
    fs:SetFont(Friz(), 22, "OUTLINE")
    fs:SetShadowColor(0, 0, 0, 0.9)
    fs:SetShadowOffset(1, -1)
    fs:SetTextColor(0.9, 0.95, 1)
    fs:SetText(text)
    fs:SetAlpha(0)
    fs:Show()
    local line = self.fxPool.Acquire()
    line:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 1)
    line:SetBlendMode("BLEND")
    line:SetAlpha(0)
    line:Show()
    local me = {}
    self.banner = me
    local y = self:FY(H - 50)
    local total = K.BANNER_IN + K.BANNER_HOLD + K.BANNER_OUT
    self:AddEffect(function(e)
        local t = e.t
        if t >= total or me.dead then
            fs:SetAlpha(1)
            self.textPool.Release(fs)
            line:SetAlpha(1)
            self.fxPool.Release(line)
            if self.banner == me then self.banner = nil end
            return false
        end
        local a
        if t < K.BANNER_IN then a = t / K.BANNER_IN
        elseif t < K.BANNER_IN + K.BANNER_HOLD then a = 1
        else a = 1 - (t - K.BANNER_IN - K.BANNER_HOLD) / K.BANNER_OUT end
        -- eases in from a little to the left, then stays put
        local slide = (1 - math.min(1, t / (K.BANNER_IN + 0.15))) ^ 2 * -18
        Place(fs, self:FX(W / 2 + slide), y)
        fs:SetAlpha(a)
        local w = (fs:GetStringWidth() or 100) * (0.6 + 0.4 * math.min(1, t / (K.BANNER_IN + 0.15)))
        line:SetSize(w, 1)
        Place(line, self:FX(W / 2), y + 15 * K.zoom)
        line:SetAlpha(a * 0.55)
        return true
    end)
end

-- How big a hit is, against the free-orb bar's first mark (the same yardstick as
-- the shot's score colour): its tier 0-4, and a smooth 0-1 for sizes.
local TIER_AT = { 0.06, 0.18, 0.4, 0.8 }
function Module:HitTier(points)
    local r = points / math.max(1, self:FreeMarks()[1])
    local tier = 0
    for i, v in ipairs(TIER_AT) do if r >= v then tier = i end end
    local k = r > 0 and math.log(r / 0.02) / math.log(40) or 0      -- 0 at 2% of the mark, 1 at 80%
    return tier, math.min(1, math.max(0, k))
end

-- A peg's "+points". Pops that land close together in time and place merge into
-- one that adds up, swells again and grows with the total, so a chain reads as
-- one climbing number instead of a pile of small ones. Only pops of one colour merge: a red
-- (Mult) pop keeps apart from the blue (Base) ones, and `flat` keeps its size to `base`.
-- A `flat` pop also moves as WoW's sticky crits do (punch in, bounce, hold, then go) so
-- the red +Mult never reads as one more blue +N rising.
K.POP_GAP, K.POP_NEAR = 0.22, 90
K.STICK_LIFE, K.STICK_IN, K.STICK_SETTLE, K.STICK_HOLD, K.STICK_DRIFT = 1.1, 0.07, 0.24, 0.7, 10
function Module:ScorePop(x, y, points, base, color, flat, apart)
    local list = self.scorePops
    if not list then list = {}; self.scorePops = list end
    local pop
    if not apart then
        for _, o in ipairs(list) do
            if not o.apart and o.color == color and o.since < K.POP_GAP and (o.x - x) ^ 2 + (o.cy - y) ^ 2 < K.POP_NEAR ^ 2 then pop = o; break end
        end
    end
    if pop then
        pop.total, pop.count = pop.total + points, pop.count + 1
        pop.x = (pop.x + x) / 2
        pop.y0, pop.age, pop.since = pop.cy, 0, 0
    else
        pop = { x = x, y0 = y, cy = y, total = points, count = 1, age = 0, since = 0, color = color, sticky = flat, apart = apart, fs = self.textPool.Acquire() }
        list[#list + 1] = pop
        pop.fs:SetShadowColor(0, 0, 0, 0.9)
        pop.fs:SetShadowOffset(1, -1)
        pop.fs:Show()
        self:AddEffect(function(e, dt)
            local fs = pop.fs
            pop.age, pop.since = pop.age + dt, pop.since + dt
            local life = pop.sticky and K.STICK_LIFE or 0.8 + 0.3 * pop.k
            local p = pop.age / life
            if p >= 1 then
                if fs.SetTextScale then fs:SetTextScale(1) end
                self.textPool.Release(fs)
                for i, o in ipairs(list) do if o == pop then table.remove(list, i); break end end
                return false
            end
            local scale
            if pop.sticky then
                -- a sticky crit: it punches up from small past its size, bounces back
                -- to it, and holds where it struck before a short drift as it fades
                if p < K.STICK_IN then
                    scale = 0.6 + 0.7 * p / K.STICK_IN
                elseif p < K.STICK_SETTLE then
                    local q = (p - K.STICK_IN) / (K.STICK_SETTLE - K.STICK_IN)
                    scale = 1 + 0.3 * (1 - q) * math.cos(q * math.pi * 1.5)
                else
                    scale = 1
                end
                pop.cy = pop.y0 - (p < K.STICK_HOLD and 0 or K.STICK_DRIFT * (p - K.STICK_HOLD) / (1 - K.STICK_HOLD))
            else
                local swell = 0.4 + 0.25 * pop.k + 0.1 * math.min(4, pop.count - 1)
                scale = p < 0.12 and (1 + swell * (1 - p / 0.12)) or 1
                pop.cy = pop.y0 - (26 + 14 * pop.k) * (1 - (1 - p) ^ 3)
            end
            if fs.SetTextScale then fs:SetTextScale(scale) end
            Place(fs, pop.x, pop.cy)
            fs:SetAlpha(p < 0.65 and 1 or (1 - (p - 0.65) / 0.35))
            return true
        end)
    end
    local k = 0.5
    if not flat then k = select(2, self:HitTier(pop.total)) end
    pop.k = k
    local fs = pop.fs
    -- the size follows the total; only set again when it changes
    local size = math.floor((base + 3) * (0.85 + 0.9 * k) + 0.5)
    if pop.size ~= size then pop.size = size; fs:SetFont(Friz(), size, "OUTLINE") end
    fs:SetTextColor(color[1], color[2], color[3])
    fs:SetText("+" .. ns.FormatNumber(pop.total))
end

-- An Echoing peg's further counts: each a beat after the last, as if the peg were struck
-- again. The peg punches and its number pops a little smaller, to one side and then the
-- other, kept apart from the other pops so it never adds into the first number.
K.ECHO_POP_GAP, K.ECHO_POP_SIZE, K.ECHO_POP_DX = 0.13, 0.8, 12
function Module:EchoPops(p, counts, size)
    local shot = self.shotId
    for i = 2, #counts do
        local n = counts[i]
        self:Later((i - 1) * K.ECHO_POP_GAP, function()
            if self.shotId ~= shot then return end
            self:PegPunch(p)
            if n >= 2 then
                local dx = (i % 2 == 0 and 1 or -1) * K.ECHO_POP_DX
                self:ScorePop(p.x + dx, p.y - 12, n, size * K.ECHO_POP_SIZE, KIND_COLORS.F, nil, true)
            end
        end)
    end
end

-- The whole hit, by its tier: more twinkles, a wider ring in the score's colour,
-- and at the top a flash across the field.
local HIT_RING = { 1, 1, 1.35, 1.8, 2.4 }
function Module:HitBurst(p, c, points)
    local tier = self:HitTier(points)
    -- stars twinkle in place round the peg, as loot and quest items sparkle in the game: nothing flies off
    self:Twinkles(p.x, p.y, math.min(8, (p.kind == "blue" and 3 or 4) + tier), c, 1 + 0.2 * tier)
    local ring = tier >= 2 and { ScoreColor(points, self:FreeMarks()) } or nil
    self:Proc(p.x, p.y, c, HIT_RING[tier + 1], ring)
    if tier >= 4 and #self.effects < MAX_EFFECTS then
        local flash = self.fxPool.Acquire()
        flash:SetColorTexture(c[1], c[2], c[3], 1)
        flash:SetBlendMode("ADD")
        flash:SetSize(Game.WIDTH, Game.HEIGHT)
        Place(flash, Game.WIDTH / 2, Game.HEIGHT / 2)
        flash:Show()
        self:AddEffect(function(e)
            local q = e.t / 0.3
            if q >= 1 then flash:SetBlendMode("BLEND"); self.fxPool.Release(flash); return false end
            flash:SetAlpha(0.14 * (1 - q))
            return true
        end)
    end
end

-- Game flow ------------------------------------------------------------------------

-- The board laid ready under the menu, out of sight: the saved run's, as it stands, for Continue
-- (a fresh board when there is none, or it was another master's).
function Module:MenuBoard()
    local loadout = self:Loadout()
    local snap = loadout.save
    if snap and snap.master ~= loadout.master then snap = nil end
    self.keepSave = true
    self:ResetRun(snap, true)
    self.keepSave = false
end

-- The run in hand is put away for Continue.
function Module:ToMenu()
    local g = self.game
    self.pausedOverBuffs = nil
    -- a shot in the air plays out first, so the run is put away as it stands
    if g.state == "PAUSED" then g:Resume() end
    for _ = 1, 4000 do
        if g.state == "AIM" or g.state == "BUFF" or g.state == "OVER" or g.state == "WON" then break end
        g:Update(0.05)
    end
    self:SaveRun()
    self:MenuBoard()
end

-- Put the run as it stands away for Continue (only while aiming or choosing a buff).
function Module:SaveRun()
    if self.keepSave then return end
    local snap = self.game:Snapshot()
    if snap then self:Loadout().save = snap end
end

-- Carry on from the board the last run was on.
function Module:ContinueRun()
    local snap = self:Loadout().save
    if not snap then return end
    self.keepSave = true
    self:ResetRun(snap)
    self.keepSave = false
    self.overlay:Hide()
    if self.game.state ~= "BUFF" then self:DealPegs() end
    if self.game.state == "BUFF" then
        self.game:Emit("buffs", { choices = self.game.offer, level = self.game.level })
    end
end

-- `classic`: a new run in Classic mode (a restored run keeps the mode it was saved in).
-- `retry`: Classic mode's lost board, started again (see Game:RetryBoard).
-- `board`: Classic's level select, that board alone (an index in Game.BOARDS).
function Module:ResetRun(snap, quiet, classic, retry, board)
    self:ClearTally()
    self.chipsFlying = 0
    for _, b in pairs(self.ballTex) do self.ballPool.Release(b) end
    self.ballTex = {}
    -- the master as it stands now, for the run to come
    local loadout = self:Loadout()
    if retry then
        self.game:RetryBoard()
    else
        if snap then classic, board = snap.classic, snap.single end
        self.game:Configure({ master = snap and snap.master or loadout.master, classic = classic, board = board,
            firstSeed = not snap and self:FirstSeed(classic) or nil })
        K.DressBaselines(self.game.master)
        if snap then self.game:Restore(snap) else self.game:Reset() end
    end
    self.orbsInFlight = 0
    self:RefreshTray()
    self:LayoutBar()
    self.bucket:SetSize(self.game.bucketW + 4, 13)
    self:ShowPegs()
    self:UpdateHud()
    -- a restored run starts over from board 1 before the save is laid on it, so the banner
    -- that board raised is replaced with the one the run is really on
    if (snap or retry) and not quiet and self.game.state ~= "BUFF" then
        local nameKey = "AP_BOARD_" .. (self.game.boardKey or ""):upper()
        if L[nameKey] ~= nameKey then self:Banner(L[nameKey]) end
    elseif snap and self.banner then
        self.banner.dead = true
    end
end

-- A lost Classic board that is not tried again stands: its result goes to the guild.
function Module:SettleLost()
    local lost = self.lostEntry
    self.lostEntry = nil
    if lost then Scores.Submit(self.id, self:ScoreBucket(), lost) end
    if self.cogsWait then
        self.cogsWait = nil
        self:CogPayout(false)
    end
end

function Module:NewRun(classic, board)
    self:SettleLost()
    self:ResetRun(nil, nil, classic, nil, board)
    self.overlay:Hide()
    self:DealPegs()
    local settings = Arcade.Settings(self)
    settings.games = (settings.games or 0) + 1
end

-- Classic mode: the board the orbs ran out on, from its start. The lost run's
-- high score is taken back: the run goes on, and is filed when it ends.
function Module:RetryBoard()
    if not self.game:CanRetry() then return end
    local lost = self.lostEntry
    self.lostEntry = nil
    self.cogsWait = nil
    if lost then
        local list = Scores.List(self.id, self:ScoreBucket())
        for i, e in ipairs(list) do
            if e == lost then table.remove(list, i); break end
        end
    end
    self:ResetRun(nil, nil, nil, true)
    self.overlay:Hide()
    self:DealPegs()
end

-- A won run (or a level-select board) goes on the books. Returns its place, if it took one.
function Module:FileWon(data)
    -- a board from the level select: only its own best is kept, off the run lists
    if self.game.single then return self:RecordBoardBest(self.game.boardKey, data.score) end
    local entry = { score = data.score, level = data.level, master = self.game.master, won = true }
    if not self.game.classic then ns.SafeCall("Run page", AP.Records.Keep, entry, self.game) end
    local rank = Scores.Record(self.id, self:ScoreBucket(), entry)
    if entry.score > 0 and not self.game.classic then self:RecordMasterBest(entry) end
    return rank
end

-- A lost run goes on the books. Returns its place, if it took one.
function Module:FileLost(data)
    -- (a board from the level select, lost, is not ranked: it is only ever tried again)
    if self.game.single then return nil end
    local entry = { score = data.score, level = data.level, master = self.game.master }
    if not self.game.classic then ns.SafeCall("Run page", AP.Records.Keep, entry, self.game) end
    -- (a Classic board that can be tried again is not sent to the guild until it is let go)
    local rank = Scores.Record(self.id, self:ScoreBucket(), entry, self.game:CanRetry())
    if entry.score > 0 and not self.game.classic then self:RecordMasterBest(entry) end
    -- (a Classic board tried again takes this result back off the list)
    self.lostEntry = rank and entry or nil
    return rank
end

-- Classic's level select: a cleared board's best, kept per board. Returns 1 for a new best
-- (as a ranked list's first place would), else nil.
function Module:RecordBoardBest(key, score)
    local s = self:Loadout()
    s.classicBests = s.classicBests or {}
    if not key or score <= (s.classicBests[key] or 0) then return nil end
    s.classicBests[key] = score
    return 1
end

-- Where this run's result is ranked: Classic mode's runs apart from the full game's.
function Module:ScoreBucket()
    return self.game.classic and "classic" or "default"
end

function Module:Resume()
    self.game:Resume()
    -- paused over the buff pick: back to the pick (the offer stands in the game)
    if self.pausedOverBuffs and self.game.state == "BUFF" then
        self.pausedOverBuffs = nil
        self.overlay:Show("buffs")
        return
    end
    self.pausedOverBuffs = nil
    self.overlay:Hide()
end

function Module:Pause(info)
    local game = self.game
    if not game then return end
    if game.state == "BUFF" and self.overlay.current == "buffs" then
        -- the pick and shop wait as they are while the pause screen is up
        self.pausedOverBuffs = true
        self:SaveRun()
        self.overlay:Show("pause", info)
    elseif game.state ~= "PAUSED" and game.state ~= "OVER" and game.state ~= "WON" and game.state ~= "BUFF" then
        if self.overlay.current then return end
        self:SaveRun()
        game:Pause()
        self.overlay:Show("pause", info)
    elseif info.landed and game.state == "PAUSED" then
        self.overlay:Show("pause", info)
    end
end

function Module:Shoot()
    if self.overlay.current then return end
    -- holding the button while the shot is being scored hurries the tally along (see the update)
    -- (a click that can't shoot pokes the board instead: Fidget.lua)
    if self.tally then self:Poke() return end
    if self.game.state == "FLYING" then
        local x, y = self:CursorOnField()
        if self.game:Act(x, y) then self:UpdateHud() else self:Poke(x, y) end
        return
    end
    if self.game:Shoot(self.aim) then
        self.fastAim = false      -- the fast-forward is for waiting on the line-up: each aim starts at true speed
        self:UpdateHud()
    elseif self.game.state ~= "AIM" then
        self:Poke()
    end
end

-- The title band's fast-forward: the moving pieces hurry round while aiming, so a wanted
-- line-up comes sooner. Shows on any board, only presses while aiming at moving pieces.
function Module:FastState()
    local g = self.game
    local can = g and g.state == "AIM" and not self.tally and not self.overlay.current
        and g.movers and #g.movers > 0 or false
    if not can then self.fastAim = false end
    return g ~= nil, can, self.fastAim
end

function Module:SetFast(on)
    local _, can = self:FastState()
    self.fastAim = can and on and true or false
end

function Module:Sidebar()
    local g = self.game
    -- the playfield shows the orbs, the multiplier and the master's power;
    -- here only where the run is and what is left on the board
    local nameKey = "AP_BOARD_" .. (g.boardKey or ""):upper()
    local stats = {
        { L.AP_STAT_BOARD, ("%d / %d"):format(g.level, Game.MAX_BOARDS) },
        { L.AP_STAT_ZONE, L[nameKey] ~= nameKey and L[nameKey] or "" },
    }
    return { score = g.score, bucket = g.classic and "classic" or "default", stats = stats, bestText = self:BestText(), bestValue = self:BestScore() }
end

-- A high score: the board the run reached, with the master's icon before it.
function Module:ScoreDetail(entry)
    if not entry.level then return date(L.DATE_FORMAT, entry.time) end
    local m = MASTERS[entry.master]
    local icon = ""
    if m then
        local l, r, t, b = ClassCell(m.class)
        icon = ("|T%s:12:12:0:0:256:256:%d:%d:%d:%d|t "):format(CLASS_SHEET, l * 256 + 3, r * 256 - 3, t * 256 + 3, b * 256 - 3)
    end
    return icon .. L.AP_BOARD:format(entry.won and Game.MAX_BOARDS or entry.level)
end

-- The master's power while it is up, or nil.
function Module:PowerLine()
    local g = self.game
    local fb = g.fireballs or 0
    if fb > 1 then return L.AP_FIREBALLS_READY:format(fb), FIRE end
    if fb == 1 then return L.AP_FIREBALL_READY, FIRE end
    local ww = (g.whirlwinds or 0) + (g.whirlwindsNext or 0)
    if ww > 1 then return L.AP_WHIRLWINDS_READY:format(ww), K.WHIRL end
    if ww == 1 then return L.AP_WHIRLWIND_READY, K.WHIRL end
    if (g.soulstones or 0) > 0 then return L.AP_SOULSTONES:format(g.soulstones), SHADOW end
    if g.mindShot and g.state == "FLYING" and not (g.balls and g.balls[1] and g.balls[1].mindOff) then return L.AP_MIND_ACTIVE, K.MIND end
    local mc = (g.minds or 0) + (g.mindsNext or 0)
    if mc > 1 then return L.AP_MINDS_READY:format(mc), K.MIND end
    if mc == 1 then return L.AP_MIND_READY, K.MIND end
end

-- The fever meter (see Build): what it fills to, and its step beads. UpdateLegMeter animates it.
function Module:PaintLegendaryMeter(m)
    local g = self.game
    local total, hit = g.orangeTotal or 0, g.orangeHit or 0
    -- a legendary's comet still on its way (LegComet) has not filled its share yet
    hit = math.max(0, hit - (self.legPending or 0))
    self.legTarget = total > 0 and math.min(1, hit / total) or 0
    self.legTrack:SetShown(total > 0)
    local barW = self.barW or 200
    -- a bead where each step comes in: dim bronze ahead, gold once reached
    for i, mult in ipairs(Game.MULTIPLIERS) do
        local t = self.legTicks[i]
        local at = total > 0 and math.ceil(mult[1] * total - 1e-9) / total
        if at and at > 0 and at < 1 then
            t:ClearAllPoints()
            t:SetPoint("CENTER", self.container, "TOPLEFT", BAR_X + at * barW, 0)
            if hit / total >= at then t:SetVertexColor(1, 0.9, 0.5) else t:SetVertexColor(0.55, 0.42, 0.25) end
            t:Show()
        else
            t:Hide()
        end
    end
end

-- A lit legendary sends a comet up to the meter's head, trailing orange motes; the fill waits for
-- it and climbs as it lands (a holy one for the last legendary, which starts the fever).
K.COMET_LIFE = 0.55
function Module:LegComet(x, y, last)
    local g = self.game
    if not self.legFill or (g.orangeTotal or 0) <= 0 then return end
    self.legPending = (self.legPending or 0) + 1
    local function land()
        self.legPending = math.max(0, (self.legPending or 0) - 1)
        self.hudDirty = true
    end
    if #self.effects > MAX_EFFECTS then land(); return end
    local c = last and HOLY or COLORS.orange
    local head = self.fxPool.Acquire()
    head:SetTexture(Media.Tex("glow"))
    head:SetBlendMode("ADD")
    head:SetVertexColor(1, last and 0.9 or 0.7, last and 0.6 or 0.25)
    head:SetSize(22, 22)
    head:Show()
    local core = self.fxPool.Acquire()
    core:SetTexture(STAR)
    core:SetBlendMode("ADD")
    core:SetVertexColor(1, 0.95, 0.75)
    core:SetSize(14, 14)
    core:Show()
    -- it bows out to the side before curving in, so it reads as a flight, not a line
    local side = x < Game.WIDTH / 2 and -1 or 1
    self:AddEffect(function(e)
        -- aimed at where the fill will reach, which moves on as other comets land
        local total = math.max(1, g.orangeTotal or 1)
        local reach = math.min(1, ((g.orangeHit or 0) - (self.legPending or 0) + 1) / total)
        local tx, ty = self:FX(BAR_X + reach * (self.barW or 200)), self:FY(0)
        local cx, cy = (x + tx) / 2 + side * 60, math.min(y, ty) + (y - ty) * 0.35
        local p = math.min(1, e.t / K.COMET_LIFE)
        p = p * p * (3 - 2 * p)
        local u = 1 - p
        local px, py = u * u * x + 2 * u * p * cx + p * p * tx, u * u * y + 2 * u * p * cy + p * p * ty
        if e.t < K.COMET_LIFE then
            Place(head, px, py)
            Place(core, px, py)
            core:SetRotation(e.t * 8)
            self:Mote(px, py, c)
            if math.random() < 0.5 then self:Mote(px + math.random(-3, 3), py + math.random(-3, 3), c) end
            return true
        end
        self.fxPool.Release(head)
        self.fxPool.Release(core)
        self:Sparks(tx, ty, last and 12 or 7, c, 0.6)
        land()
        return false
    end)
end

-- The fever meter, every frame: the fill eases up to where it stands, then shimmers; the fuller it
-- is the hotter its colour, the brighter its glow, the quicker its glint and the more sparks it throws.
function Module:UpdateLegMeter(dt)
    local fill = self.legFill
    if not fill then return end
    local target = self.legTarget or 0
    local shown = self.legShown or 0
    if target < shown then
        shown = target     -- a new board: back to empty at once
    else
        shown = shown + (target - shown) * math.min(1, dt * 5)
        if target - shown < 0.001 then shown = target end
    end
    self.legShown = shown
    local barW = self.barW or 200
    local w = barW * shown
    local on = w >= 1
    if self.legOn ~= on then
        self.legOn = on
        fill:SetShown(on); self.legGlow:SetShown(on); self.legHead:SetShown(on); self.legGlint:SetShown(on)
    end
    if not on then return end
    local now = GetTime()
    -- orange to gold to white-hot as it fills
    local p = shown
    local r, gg, b = 1, 0.45 + 0.45 * p, 0.05 + 0.5 * math.max(0, p - 0.6) / 0.4
    local beat = 0.5 + 0.5 * math.sin(now * (3 + 9 * p))
    fill:SetWidth(w)
    fill:SetHeight(p >= 1 and 4 or 3)
    fill:SetVertexColor(r * (0.8 + 0.2 * beat), gg * (0.8 + 0.2 * beat), b)
    local glow = self.legGlow
    glow:SetSize(w + 6, 8 + 6 * p)
    glow:SetVertexColor(r, gg * 0.8, b * 0.5)
    glow:SetAlpha((0.15 + 0.5 * p) * (0.75 + 0.25 * beat))
    local head = self.legHead
    head:ClearAllPoints()
    head:SetPoint("CENTER", self.container, "TOPLEFT", BAR_X + w, 0)
    local hs = 8 + 10 * p + 3 * beat
    head:SetSize(hs, hs)
    head:SetRotation(now * (1 + 3 * p))
    head:SetVertexColor(1, 0.75 + 0.25 * p, 0.4 + 0.5 * p)
    head:SetAlpha(0.5 + 0.5 * p)
    -- the glint sweeps the fill
    local period = 2.2 - 1.6 * p
    local gx = (now % period) / period * w
    local glint = self.legGlint
    glint:ClearAllPoints()
    glint:SetPoint("CENTER", self.container, "TOPLEFT", BAR_X + gx, 0)
    glint:SetAlpha(0.4 + 0.5 * p)
    -- sparks: a trickle at the head while it climbs; from a third full they rise off the fill
    -- itself, more and more of them, a shower when it is full
    local climbing = target - shown > 0.002
    self.legSpark = (self.legSpark or 0) + dt
    local every = climbing and 0.03 or (p < 0.33 and math.huge or 0.5 / (p * p * 3))
    if self.legSpark >= every then
        self.legSpark = 0
        local c = p >= 1 and HOLY or COLORS.orange
        if climbing then
            self:Sparks(self:FX(BAR_X + w), self:FY(0), 1, c, 0.5)
        else
            self:Sparks(self:FX(BAR_X + math.random() * w), self:FY(0), 1, c, 0.3 + 0.4 * p)
        end
    end
    -- passing a step: a burst at its bead
    local last = self.legLastShown or 0
    if shown > last then
        for i, mult in ipairs(Game.MULTIPLIERS) do
            local t = self.legTicks[i]
            local total = self.game.orangeTotal or 0
            local at = total > 0 and math.ceil(mult[1] * total - 1e-9) / total
            if at and at > last and at <= shown and t:IsShown() then
                self:Sparks(self:FX(BAR_X + at * barW), self:FY(0), 6, GOLD, 0.6)
            end
        end
    end
    self.legLastShown = shown
end

function Module:UpdateHud()
    local g = self.game
    local orbsLeft = math.max(0, g.orbs - (self.orbsInFlight or 0))
    self.orbsText:SetText(orbsLeft)
    OrbFace(self.medalOrb)
    local m = g:Multiplier()
    -- the counter: blue, the Base the shot has built (0 between shots); the red box shows the Mult the next shot starts
    -- from (the board's multiplier and the shot-start buffs): the shot-end buffs add to it in the tally, one by one
    self.multTotal = g.classic and m or g:ShotStartMult()
    if m < (self.multShown or 1) then self.multShown = m end     -- a new board starts again at x1
    -- the next step up, and how many more legendaries it takes
    local hint = ""
    if (g.orangeTotal or 0) > 0 then
        for i = #Game.MULTIPLIERS, 1, -1 do
            local step = Game.MULTIPLIERS[i]
            if step[2] > m then
                local need = math.ceil(step[1] * g.orangeTotal - 1e-9) - g.orangeHit
                if need > 0 then
                    hint = (need == 1 and L.AP_MULT_NEXT_ONE or L.AP_MULT_NEXT):format(need, step[2])
                end
                break
            end
        end
    end
    self.multHint:SetText("")
    self:PaintLegendaryMeter(m)
    local power, color = self:PowerLine()
    self.powerText:SetText(power or "")
    if color then self.powerText:SetTextColor(color[1], color[2], color[3]) end
    self.bucket:SetSize(g.bucketW + 4, 13)
    self:PaintMarks()
    self:PaintTray()
    -- the sidebar is the costly part: at most 4 times a second
    local now = GetTime()
    if now - (self.sideAt or 0) >= 0.25 then
        self.sideAt, self.sideDirty = now, false
        ns.Window:UpdateSidebar()
    else
        self.sideDirty = true
    end
end

-- Which buff an event belongs to, so its tray icon can flare.
local BUFF_EVENT = {
    shield = "shield", deathray = "deathray", drainsoul = "drainsoul",
}

function Module:OnGameEvent(name, data)
    local buff = BUFF_EVENT[name]
    if name == "active" then buff = data.key or name end
    if name == "explode" and Game.BUFF_BY_KEY[data.kind] then buff = data.kind end
    if name == "proc" or name == "fade" or name == "growth" then buff = data.key end
    if name == "enchant" then buff = data.stone and "stone" or data.buff end
    if (name == "split" or name == "thunderfury") and data.buff then buff = data.buff end
    if (name == "orbs" or name == "enhance" or name == "bag") and data.buff ~= "shop" then buff = data.key or data.buff end
    if name == "bag" or name == "shatter" or name == "board" or name == "discard" then self:RefreshBag() end
    if name == "discard" then self:OnDiscard(data) end
    if buff then self:FlashBuff(buff) end
    -- the books: none of them may stop the game's own handling of the event
    ns.SafeCall("Run log", self.LogRun, self, name, data)
    ns.SafeCall("Cogs", self.CogEvent, self, name, data)
    ns.SafeCall("Stats", Module.CountStat, name, data)
    if name == "ready" or name == "buffs" then self:SaveRun() end
    if name == "board" then
        self.legPending = 0
        self.freeLag = nil
        if (data.level or 1) > 1 and Game.SCALE ~= K.zoom then self:Grow() end
        self:SaveRun()
        self:LayoutBar()
        self:RefreshTray()
        self:ShowPegs()
        self:UpdateHud()
        local nameKey = "AP_BOARD_" .. (self.game.boardKey or ""):upper()
        if L[nameKey] ~= nameKey then self:Banner(L[nameKey]) end
        self:RefreshWanted()
        self:ShowWantedBriefly()
        local over = self.overlay.current
        if not over or over == "buffs" then self:DealPegs() end
        self:CannonReady()
    elseif name == "shoot" then
        Sound("shoot")
        self:CannonKick(data.angle)
        self.liveRun, self.runQueue = nil, nil
        -- the shot-start buffs are already in the Mult box: they flare as the orb leaves
        for _, st in ipairs(data.start or EMPTY) do self:FlashBuff(st.key) end
        self:ClearTally()
        self.shotId = (self.shotId or 0) + 1
        self.tallied = false
        self.chipsFlying, self.beatNote = 0, nil
        self:Sparks(Game.LAUNCH_X + math.sin(data.angle) * (CANNON_SIZE / 2 + 4), Game.LAUNCH_Y + math.cos(data.angle) * (CANNON_SIZE / 2 + 4), 6, { 0.6, 0.75, 1 })
        self:MuzzlePuff(data.angle)
        self:OrbLeaves()
    elseif name == "tally" then
        -- the shot is scored in beats (see The tally); the game holds the shot open
        -- until its score has landed in the bar (any buff's box still hanging goes first)
        self:HurryBoxes()
        self:StartTally(data)
    elseif name == "nopegs" then
        self:Feed(L.AP_NOPEGS, { 0.75, 0.75, 0.75 })
        -- Classic mode: a coin toss for the orb back
        if data.coin then self:CoinToss(data.won) end
    elseif name == "hit" then
        -- a different sound each hit, building as the chain grows
        HitSound(data.peg, data.chain)
        local p = data.peg
        local c = COLORS[p.kind]
        -- struck before it had landed: it lands at once
        if p.v and p.v.away then p.v.away = nil; Module.PegAt(p, p.v, 0, 1) end
        self:HitBurst(p, c, data.points)
        self:RimFlare(p)
        self:PegPunch(p)
        -- a plain peg's points show once anything (the multiplier, Glass
        -- Cannon, Hoarder) has made them more than its usual few
        -- a legendary that raised the multiplier says so, and the new
        -- multiplier flies up to the counter
        if p.kind == "orange" then
            self:LegComet(p.x, p.y, (self.game.orangeHit or 0) >= (self.game.orangeTotal or 0))
        end
        if data.multiplier > (self.multShown or 1) then
            local gained = data.multiplier - (self.multShown or 1)
            self.multShown = data.multiplier
            self:MultiplierUp(p.x, p.y, data.multiplier, gained)
        end
        -- the running Mult: the peg's own +Mult and x (its enhancement,
        -- enchantment and the buffs that work on each peg) land on the box as it lights. Its
        -- +Mult pops over the peg as a red +N, each x as a red badge; the buffs behind them flare.
        -- A buff on the bar sends its +Mult or x as a box out of its slot instead (see BuffBox),
        -- and the Mult waits for that box to land. (Its Base stays in the peg's own +N.)
        local entry = { run = data.run, wait = 0 }
        self.runQueue = self.runQueue or {}
        self.runQueue[#self.runQueue + 1] = entry
        local add, xs, flared = 0, nil, {}
        local boxes, order = {}, {}
        for _, st in ipairs(data.steps or EMPTY) do
            if st.kind ~= "flat" and st.key and self:SlotPos(st.key) then
                local b = boxes[st.key]
                if not b then b = {}; boxes[st.key] = b; order[#order + 1] = st.key end
                if st.kind == "add" then b.add = (b.add or 0) + st.value
                elseif st.kind == "pegx" then b.x = (b.x or 1) * st.value end
            else
                if st.kind == "add" then add = add + st.value
                elseif st.kind == "pegx" then xs = xs or {}; xs[#xs + 1] = st.value end
                if not flared[st.key] then flared[st.key] = true; self:FlashBuff(st.key) end
            end
        end
        local function held()
            entry.wait = entry.wait + 1
            return function() entry.wait = entry.wait - 1; self:PumpRun() end
        end
        for _, key in ipairs(order) do
            local b = boxes[key]
            if b.add and b.add ~= 0 then self:BuffBox(key, "add", math.floor(b.add * 10 + 0.5) / 10, held()) end
            if b.x and math.abs(b.x - 1) > 0.0001 then self:BuffBox(key, "times", b.x, held()) end
        end
        self:PumpRun()
        if add > 0 then
            self:ScorePop(p.x, p.y - 30, math.floor(add * 10 + 0.5) / 10, 15, KIND_COLORS["+"], true)
        end
        for i, x in ipairs(xs or EMPTY) do
            self:FloatText(p.x + 18, p.y - 30 - 14 * (i - 1), TIMES .. Short(x), 13, { 1, 1, 1 }, 26, 1, true, TIMES_BADGE)
        end
        if xs then self:MultSlam(0.45) end
        -- the number pops in Base's blue, whatever the peg: a hit worth 1 says nothing (its spark
        -- of blue still flies to the counter), 2 or more shows its +N
        local size = p.kind == "purple" and 17 or 13
        self:ChipFeed(data.points, p.x, p.y, true)
        if data.counts then
            -- an Echo: the first count's number, then each Echo's own a beat later (EchoPops)
            if data.counts[1] >= 2 then self:ScorePop(p.x, p.y - 12, data.counts[1], size, KIND_COLORS.F) end
            self:EchoPops(p, data.counts, size)
        elseif data.points >= 2 then
            self:ScorePop(p.x, p.y - 12, data.points, size, KIND_COLORS.F)
        end
        self.paintDirty = true
        self.hudDirty = true
    elseif name == "power" then
        local p = data.peg
        if data.kind == "fireball" then
            Sound("fireball")
            self:FloatText(p.x, p.y - 30, L.AP_POWER_FIREBALL, 8.5, FIRE, 30, 1.2)
        elseif data.kind == "multishot" then
            Sound("multishot")
            self:FloatText(p.x, p.y - 30, L.AP_POWER_MULTISHOT, 8.5, COLORS.green, 30, 1.2)
            self:Sparks(p.x, p.y, 10, COLORS.green)
        elseif data.kind == "soulstone" then
            Sound("soulstone")
            self:FloatText(p.x, p.y - 30, L.AP_POWER_SOULSTONE, 8.5, SHADOW, 30, 1.2)
            self:Sparks(p.x, p.y, 10, SHADOW)
        elseif data.kind == "mindcontrol" then
            Sound("insight")
            self:FloatText(p.x, p.y - 30, L.AP_POWER_MIND, 8.5, K.MIND, 30, 1.2)
            self:Sparks(p.x, p.y, 10, K.MIND)
        elseif data.kind == "whirlwind" then
            Sound("fireball")
            self:FloatText(p.x, p.y - 30, L.AP_POWER_WHIRLWIND, 8.5, K.WHIRL, 30, 1.2)
            self:Sparks(p.x, p.y, 10, K.WHIRL)
        elseif data.kind == "chain" then
            Sound("chain")
            self:FloatText(p.x, p.y - 30, L.AP_POWER_CHAIN, 8.5, STORM, 30, 1.2)
            for i, link in ipairs(data.links) do self:Beam(link.from, link.to, (i - 1) * 0.04) end
        end
        self.hudDirty = true
    elseif name == "cut" then
        -- a Strike: GemWaves' Death Knight slash, two streaks crossing over the peg
        local p = data.peg
        Sound("cut")
        -- in the Death Knight's frost, so it stands apart from the gold of lit pegs
        self:Slash(p.x, p.y, K.SLASH_FROST, (Game.PEG_R + 14) * 1.5)
        self:Sparks(p.x, p.y, 8, K.SLASH_FROST)
        -- Thunderfury: each peg a Strike lights adds to its x, shown over the peg
        if self.game:Rank("windseeker") > 0 then
            self:FloatText(p.x + 14, p.y - 22, "+" .. TIMES .. Short(Game.V("windseeker", 2)), 8, { 1, 1, 1 }, 22, 0.8, true, TIMES_BADGE)
        end
    elseif name == "whirlwind" then
        Sound("cut")
        self:Whirlwind(data)
        self.hudDirty = true
    elseif name == "explode" then
        local col = data.kind == "radiant" and MOD_GLOW.glass or FIRE   -- Large Radiant Shard: flying glass
        Sound("explode")
        self:Blast(data.x, data.y, data.r, col, true)
        self:Sparks(data.x, data.y, 18, col, 1.3)
        self.hudDirty = true
    elseif name == "bonus" then
        -- Base a happening adds (a wall bounce, a card, a Strike): its blue number
        -- goes into the box from where it happened
        self:FlashBuff(data.key)
        self:ChipFeed(data.points, data.x or Game.WIDTH / 2, data.y or Game.HEIGHT / 2)
        self.hudDirty = true
    elseif name == "enchant" then
        Sound("insight")
        for _, q in ipairs(data.pegs) do
            local c = ENCHANT_COLORS[q.enchant] or GOLD
            self:Sparks(q.x, q.y, 8, c)
            if data.from then self:Beam(data.from, q, 0, c) end
        end
        if data.stone then self:Feed(L.AP_ENCHANTED, GOLD) end
    elseif name == "enhance" then
        -- pegs made Glass, Steel...: a spark of the enhancement's colour on each
        Sound("insight")
        local c = MOD_GLOW[data.kind] or GOLD
        for _, q in ipairs(data.pegs) do self:Sparks(q.x, q.y, 8, c) end
        self.paintDirty = true
    elseif name == "echo" then
        -- the peg scores again: Windfury's swirl spins in round it, once for each Echo
        local p = data.peg
        Sound("echo")
        self:Windfury(p.x, p.y, data.count)
    elseif name == "shatter" then
        -- a Glass peg breaks: no score, nothing done; its shards scatter and it is gone
        local p = data.peg
        Sound("shatter")
        self:PegPop(p)
        self:Sparks(p.x, p.y, 14, MOD_GLOW.glass, 1.1)
        self:FloatText(p.x, p.y - 26, L.AP_SHATTERED, 14, MOD_GLOW.glass, 24, 1)
        self.paintDirty = true
    elseif name == "lucky" then
        -- a Lucky peg paid: its Mult shows with the hit; orbs fly home
        local p = data.peg
        self:Sparks(p.x, p.y, 8, MOD_GLOW.lucky)
        if data.orbs then
            self:FloatText(p.x, p.y - 20, Module.BonusOrb(L.AP_KW_LUCKY, data.orbs), K.BONUS_ORB_SIZE, K.BONUS_ORB_COLOR, 26, 1.2)
            for i = 1, data.orbs do self:FlyOrb(p.x, p.y, (i - 1) * 0.12) end
        end
        self.hudDirty = true
    elseif name == "orbs" then
        -- a buff paid orbs: from its peg, or else from the middle of the board
        local x, y = data.peg and data.peg.x or self:FX(W / 2), data.peg and data.peg.y or self:FY(H / 2 + 40)
        self:FloatText(x, y - 20, Module.BonusOrb(L["AP_B_" .. data.key:upper()], data.orbs), K.BONUS_ORB_SIZE, K.BONUS_ORB_COLOR, 26, 1.2)
        for i = 1, math.min(6, data.orbs) do self:FlyOrb(x, y, (i - 1) * 0.12) end
        self.hudDirty = true
    elseif name == "sold" then
        -- a buff sold from the bar: its orbs fly home from its slot
        local sx, sy = self:SlotPos(data.key)
        Sound("coin")
        self:Feed(Plurals(L.AP_SOLD:format(L["AP_B_" .. data.key:upper()], data.orbs)), GOLD)
        if sx then
            self:Sparks(sx, sy, 12, GOLD)
            for i = 1, math.min(6, data.orbs) do self:FlyOrb(sx, sy, (i - 1) * 0.1) end
        end
        self:HideSell()
        -- sold during the pick: a slot may have opened for the marked card
        if self.game.state == "BUFF" and self.overlay.pages.buffs:IsShown() then
            self.overlay.pages.buffs.refresh()
        else
            self:RefreshTray()
        end
        self.hudDirty = true
    elseif name == "fever" then
        -- Divine Fever: the last legendary lit with the orb still going
        -- with the orb still going: Power Infusion goes off, the camera holds on it (UpdateCamera)
        -- while the words slam down, light bursts from the peg and the board shakes
        if #self.game.balls > 0 then
            self:StopHum(0.15)
            if self.cam then self.cam.fever = 0 end
            Sound("fever")
            self:FeverCallout(data.x, data.y - 40, L.AP_FEVER)
            self:Shockwave(data.x, data.y, HOLY, 280, 0.6)
            self:Shockwave(data.x, data.y, GOLD, 150, 0.4)
            self:Sunburst(data.x, data.y, GOLD, 8, 260, 1.5)
            self:BoardFlash(HOLY, 0.4, 0.45)
            self:BoardShake(7)
            self:Proc(data.x, data.y, HOLY, 3, GOLD)
            self:Sparks(data.x, data.y, 28, GOLD, 1.4)
            -- fireworks (Finales.lua) go up on top
            local fx = self:LooksFX()
            for _, part in ipairs(ns.PegFinales.FEVER.start) do fx:Burst(part, data.x, data.y) end
        end
    elseif name == "proc" then
        -- a Proc came up: the buff's name in the feed only when it scores nothing (a scoring
        -- one already shows in its number flying up)
        Sound("style")
        if Game.PROC_COUNTED[data.key] and not data.strike then self:Feed(L.AP_PROC:format(L["AP_B_" .. data.key:upper()]), { 1, 0.85, 0.3 }) end
        self.hudDirty = true
    elseif name == "drainsoul" then
        self:FloatText(data.peg.x, data.peg.y - 20, Module.BonusOrb(L.AP_B_DRAINSOUL), K.BONUS_ORB_SIZE, K.BONUS_ORB_COLOR, 26, 1.2)
        self:FlyOrb(data.peg.x, data.peg.y)
        self.hudDirty = true
    elseif name == "fade" then
        self:PaintTray()
        self.hudDirty = true
    elseif name == "faded" then
        -- a Fading buff worn off: gone, and its slot free
        self:Feed(L.AP_FADED:format(L["AP_B_" .. data.key:upper()]), { 0.75, 0.75, 0.75 })
        self:RefreshTray()
        self.hudDirty = true
    elseif name == "deathray" then
        Sound("chain")
        self:Beam({ x = data.x, y = data.y }, { x = data.x, y = data.to or (data.y + 90) }, 0, { 0.3, 1, 0.4 }, true)
    elseif name == "blink" then
        -- where the orb left from (the "active" sparks mark where it arrived)
        self:Sparks(data.x, data.y, 8, { 0.75, 0.55, 1 })
    elseif name == "active" then
        -- every active calls its name; the Death Ray has its own sound and beam
        if data.key ~= "deathray" then
            Sound("insight")
            self:Sparks(data.x, data.y, 10, { 0.45, 0.85, 1 })
        end
        self:Feed(L["AP_" .. data.key:upper()], { 0.45, 0.85, 1 })
        self.hudDirty = true
    elseif name == "soulstone" then
        Sound("soulstone")
        self:Sparks(data.x, 12, 12, SHADOW)
        self.hudDirty = true
    elseif name == "style" then
        -- a trick shot gets a callout of its own: big, orange and bursting, so it stands
        -- apart from the shot's run of numbers (kept clear of the walls)
        Sound("style")
        local x = math.max(90, math.min(Game.WIDTH - 90, data.x))
        -- FloatText draws size + 3, so 9 is the 12 the "+Base" chips use
        self:FloatText(x, data.y - 36, L["AP_STYLE_" .. data.key:upper()], 9, K.TRICK, 46, 2.2)
        self:FloatText(x, data.y - 20, L.AP_STYLE_BASE:format(BASE_HEX .. "+" .. ns.FormatNumber(data.points) .. "|r"), 9, GOLD, 46, 2.2)
        self:Proc(data.x, data.y, K.TRICK, 2.5, GOLD)
        self:Sparks(data.x, data.y, 18, K.TRICK, 1.3)
        self:ChipFeed(data.points, data.x, data.y)
        self.hudDirty = true
    elseif name == "buffs" then
        -- after the board's fanfare, the pick (a reroll redraws it)
        local bp = self.overlay.pages.buffs
        if data.upgraded and self.overlay.current == "buffs" and bp.swapFrom then
            bp.Swap(data, bp.swapFrom)
        elseif data.reroll and self.overlay.current == "buffs" then
            bp.refresh(data)
        else
            self.overlay:Show("buffs", data)
        end
    elseif name == "buff" then
        self:RefreshTray()
        self.hudDirty = true
    elseif name == "slot" then
        if self.overlay.current == "buffs" then self.overlay.pages.buffs.refresh() end
        self.hudDirty = true
    elseif name == "split" then
        local text = (data.buff == "mirrorimage" and L.AP_EXTRA_ATTACK) or L.AP_SPLIT
        self:Feed(text, COLORS.green)
    elseif name == "pop" then
        self:PegPop(data.peg)
        self.paintDirty = true
    elseif name == "bucket" then
        -- only the real orb gets the bucket's sound and flourish; generated orbs
        -- (Warblade of the Hakkari) just fly home quietly
        if not data.clone then
            Sound("bucket")
            local worn = ns.PegBuckets.Worn(self.id)
            self:Sparks(data.x, Game.BUCKET_Y - 8, 12, worn.catch or GOLD)
            ns.PegBuckets.Splash(self.bucketFX, worn, data.x, Game.BUCKET_Y - 8)
            self:FloatText(data.x, Game.BUCKET_Y - 24, L.AP_FREE, 15, GOLD)
            -- the bucket that caught it blazes
            self.bucketDress[1].flash = 1
        end
        self:FlyOrb(data.x, Game.BUCKET_Y - 6)
        self.hudDirty = true
    elseif name == "free" then
        -- the free orb is earned when the shot's score reaches the bar: after the
        -- tally has played, not while it is still being counted up
        local wait = self.barHold ~= nil
        local index = self.game.freeGiven or 0
        if wait then
            self.orbsInFlight = (self.orbsInFlight or 0) + 1
            self.freeLag = math.min(self.freeLag or index - 1, index - 1)     -- its mark stays dark till then
        end
        self:AfterScoreLands(function()
            if wait then self.orbsInFlight = math.max(0, (self.orbsInFlight or 1) - 1) end
            if self.freeLag then
                self.freeLag = index
                if index >= (self.game.freeGiven or 0) then self.freeLag = nil end
            end
            Sound("free")
            -- the mark it came from bursts, and the orb flies home from there
            local m = self.barMarks[index]
            local mx = BAR_X + ((m and m.x) or self.barW)
            -- the words come out of the bar at that mark, drifting down into the field
            self:FloatText(self:FX(math.max(60, math.min(W - 60, mx))), self:FY(BAR_MID + 24), L.AP_FREE_AT, 20, GOLD, -34, 1.4)
            self:Sparks(self:FX(mx), self:FY(BAR_MID), 16, GOLD)
            self:Proc(self:FX(mx), self:FY(BAR_MID), GOLD)
            self:FlyOrb(self:FX(mx), self:FY(BAR_MID))
            self:PaintMarks()
            self.hudDirty = true
        end)
        self.hudDirty = true
    elseif name == "lost" then
        -- an arrow caught in the bucket falls away quietly; an orb made mid-shot drops out at half
        -- the shot's own orb's level
        if not data.arrow and not data.binned then
            Sound(data.extra and "lost_extra" or "lost")
            -- a faint puff of sparks off the gutter's lip where it slipped through, nothing more
            -- (lower down, the floor art covers the effects layer)
            local lip = Game.BUCKET_Y - Game.BUCKET_H / 2 + K.FLOOR_LIP * Game.SCALE
            self:Sparks(self:FX(data.x), self:FY(lip - 2), 4, { 1, 0.85, 0.5 }, 0.6, true)
        end
    elseif name == "feverbucket" then
        -- an orb in a bonus bucket: it blazes (its Base flies into the box with the bonus)
        -- The bigger the bucket, the bigger the moment (tier 1-3: the least, the middling, the
        -- best): a brighter holy spell, a taller pillar of light, a fountain of sparks; the best
        -- one bursts with rays across the board and shakes it.
        local own, top = Game.FEVER_BUCKETS[data.slot] or 0, 0
        for _, v in ipairs(Game.FEVER_BUCKETS) do top = math.max(top, v) end
        local tier = (own >= top or data.middle) and 3 or (own * 2 >= top and 2 or 1)
        local s = self.feverDress and self.feverDress.slots[data.slot]
        if s then s.flash, s.tier, s.landed = 1, tier, true end
        local bx, by = s and s.x or data.x, Game.BUCKET_Y
        local c = tier == 3 and GOLD or HOLY
        Sound("fever" .. tier)
        if tier == 3 then Sound("free") end
        self:Pillar(bx, by, c, 60 + 70 * tier, 0.45 + 0.25 * tier)
        self:Shockwave(bx, by - 6, c, 40 + 50 * tier, 0.3 + 0.12 * tier)
        self:Sparks(bx, by - 8, 6 + 7 * tier, c, 0.8 + 0.25 * tier)
        if tier >= 2 then self:Fountain(bx, by - 6, 6 * tier, c, 0.8 + 0.2 * tier) end
        if tier == 3 then
            self:Sunburst(bx, by - 10, GOLD, 10, 300, 1.3)
            self:BoardFlash(GOLD, 0.3, 0.5)
            self:BoardShake(8)
        elseif tier == 2 then
            self:BoardShake(3)
        end
        local fx = self:LooksFX()
        for _, part in ipairs(ns.PegFinales.FEVER.land) do fx:Burst(part, bx, by - 8, math.ceil((part.n or 1) * (0.4 + 0.3 * tier))) end
    elseif name == "feverbump" then
        -- a pop-bumper struck: its cap squashes, its dome flashes, a ring's tink
        local b = self.feverDress and self.feverDress.bumps[data.k]
        if b then b.hit = 1 end
        Sound("feverbump")
        self:Sparks(data.x, data.y - 2, 4, GOLD, 0.5)
    elseif name == "bumper" then
        -- Goblin Bumpers: a corner bumper struck
        local c = self.feverDress and self.feverDress.corner[data.k]
        if c then c.hit = 1 end
        Sound("feverbump")
        self:Sparks(data.x, data.y, 6, { 1, 0.5, 0.1 }, 0.6)
    elseif name == "shield" then
        Sound("insight")
        self:Blast(data.x, Game.HEIGHT - 8, 40)
        self:Feed(L.AP_SHIELD, HOLY)
    elseif name == "mindbreak" then
        self:Sparks(data.x, data.y, 6, K.MIND)
        self:Feed(L.AP_MIND_BROKEN, K.MIND)
        self.hudDirty = true
    elseif name == "phase" then
        self:Sparks(data.peg.x, data.peg.y, 4, SHADOW)
    elseif name == "thunderfury" then
        Sound("chain")
        for i, q in ipairs(data.pegs) do self:Beam(data.peg, q, (i - 1) * 0.04) end
    elseif name == "ready" then
        self:CannonReady()
        self:PaintTray()
        self.paintDirty = true
        self.hudDirty = true
    elseif name == "levelClear" then
        Sound("clear")
        local settings = self:Loadout()
        settings.boards = (settings.boards or 0) + 1
        -- the first board cleared: the next run may deal a fresh one
        if data.level == 1 and self.game.firstSeed then self:FirstSeed(self.game.classic, true) end
        -- the orbs left carry on to the next board, with fresh ones added
        local fresh = self.game:Refill(self.game.level + 1)
        -- (the game has already waited for the last shot's score to land)
        self:FloatText(self:FX(W / 2), self:FY(H / 2 - 10), L.AP_CLEARED, 26, GOLD, 34, 2)
        local boardScore = self.game.score - (self.game.boardStart or 0)
        local scoreColor = { ScoreColor(boardScore, self:FreeMarks()) }
        self:FloatText(self:FX(W / 2), self:FY(H / 2 + 20), L.AP_BOARD_SCORE:format(ns.FormatNumber(boardScore)), 16, scoreColor, 34, 2)
        if data.bonus > 0 then
            self:FloatText(self:FX(W / 2), self:FY(H / 2 + 44), L.AP_BONUS:format(ns.FormatNumber(data.bonus), data.left or data.orbs), 14, { 0.75, 0.9, 1 }, 34, 2)
        end
        if self.game.classic or self.game.level < Game.MAX_BOARDS then
            self:FloatText(self:FX(W / 2), self:FY(H / 2 + 66), (self.game.classic and L.AP_CLASSIC_ORBS or L.AP_REFILL):format(fresh), 14, GOLD, 34, 2)
        end
        self:Sparks(self:FX(W / 2), self:FY(H / 2 - 10), 24, GOLD, 1.4)
        self:Proc(self:FX(W / 2), self:FY(H / 2 - 10), GOLD, 3, GOLD)
        -- the pegs left on it are swept away under the callout
        self:Later(K.SWEEP_AT, function()
            local st = self.game.state
            if st == "LEVELCLEAR" or st == "BUFF" or st == "WON" then self:SweepPegs() end
        end)
        -- the board's bonus orbs, a beat later and on a line of their own: the last two marks
        -- are the ones worth chasing, so 3 pops and all 4 pops a lot
        if not self.game.classic then
            local got, of = self.game.freeGiven or 0, #self:FreeMarks()
            -- it comes out from just under the launcher's cog, drifting down into the field, in the
            -- kill feed's small type (FloatText adds 3 to the size, so 10 is the feed's 13)
            local cx, cy = self:FX(W / 2), self:FY(Game.LAUNCH_Y + K.GEAR_SIZE / 2 + 45)
            local function Tally(text, size, color)
                self:FloatText(cx, cy, text, 10, color, -30, 1.9)
            end
            C_Timer.After(0.35, function()
                if self.game.state ~= "LEVELCLEAR" and self.game.state ~= "BUFF" then return end
                if got >= of then
                    Sound("free")
                    Tally(L.AP_FREE_TALLY_BIG:format(got), 30, RARITY_COLORS.legendary)
                    self:Sparks(cx, cy, 40, RARITY_COLORS.legendary, 1.8)
                    self:Sparks(cx, cy, 24, GOLD, 1.4, true)
                    self:Proc(cx, cy, RARITY_COLORS.legendary, 4, GOLD)
                elseif got >= of - 1 then
                    Sound("free")
                    Tally(L.AP_FREE_TALLY_BIG:format(got), 22, GOLD)
                    self:Sparks(cx, cy, 20, GOLD, 1.2)
                    self:Proc(cx, cy, GOLD, 2, GOLD)
                else
                    local text = got == 0 and L.AP_FREE_TALLY_NONE or got == 1 and L.AP_FREE_TALLY_ONE or L.AP_FREE_TALLY:format(got)
                    Tally(text, 15, STORM)
                end
            end)
        end
        self.hudDirty = true
    elseif name == "won" then
        ns.EndScreen.Sting(true)
        local s = self:Loadout()
        s.save = nil
        -- (whatever goes wrong filing the run, its end page still comes up)
        local filed, rank = ns.SafeCall("Run end", self.FileWon, self, data)
        rank = filed and rank or nil
        ns.SafeCall("Quests", AP.Quests.RunWon, self.game)
        local poured, gauge = ns.SafeCall("Trinkets", AP.Trinkets.RunEnd, self.game, data.score, true)
        gauge = poured and gauge or nil
        local paid, cogs = ns.SafeCall("Cogs", self.CogPayout, self, true)
        cogs = paid and cogs or nil
        self.hudDirty = true
        C_Timer.After(0.9, function()
            if self.game.state ~= "WON" then return end
            self.overlay:Show("over", { score = data.score, level = data.level, rank = rank, won = true, cogs = cogs, gauge = gauge })
        end)
    elseif name == "over" then
        ns.EndScreen.Sting(false)
        self:Loadout().save = nil
        -- (whatever goes wrong filing the run, its end page still comes up)
        local filed, rank = ns.SafeCall("Run end", self.FileLost, self, data)
        rank = filed and rank or nil
        -- (a Classic board that can be tried again keeps its run going: its Cogs wait until it is let go)
        local cogs
        if self.game:CanRetry() then
            self.cogsWait = true
        else
            local paid, payout = ns.SafeCall("Cogs", self.CogPayout, self, false)
            cogs = paid and payout or nil
        end
        local poured, gauge = ns.SafeCall("Trinkets", AP.Trinkets.RunEnd, self.game, data.score, false)
        gauge = poured and gauge or nil
        self.hudDirty = true
        C_Timer.After(0.9, function()
            if self.game.state ~= "OVER" then return end
            self.overlay:Show("over", { score = data.score, level = data.level, rank = rank, cogs = cogs, gauge = gauge })
        end)
    end
end

-- Aiming -----------------------------------------------------------------------

-- Where the cursor is on the field, or nil when it is off it.
function Module:CursorOnField()
    local c = self.container
    if not (c and c:IsMouseOver()) then return end
    local left, top = c:GetLeft(), c:GetTop()
    if not (left and top) then return end
    local cx, cy = GetCursorPosition()
    local s = c:GetEffectiveScale()
    return self:FX(cx / s - left), self:FY(top - cy / s)
end

-- Whether the cursor is on the open field: below the top plate and above the floor's rim.
function Module:ClickOnField()
    local c = self.container
    local left, top = c:GetLeft(), c:GetTop()
    if not (left and top) then return end
    local _, cy = GetCursorPosition()
    cy = top - cy / c:GetEffectiveScale()
    if cy < ORB_MEDAL + 2 then return end
    return self:FY(cy) < Game.BUCKET_Y - Game.BUCKET_H / 2 - 4 * Game.SCALE
end

function Module:UpdateAim()
    local g = self.game
    local x, y = self:CursorOnField()
    if x and (x ~= self.lastX or y ~= self.lastY) then
        self.lastX, self.lastY = x, y
        self.aim = Game.AngleTo(x, y)
    end
    local a = self.aim
    local dx, dy = math.sin(a), math.cos(a)
    -- the arrow rides just outside the ring; its art faces up, and the aim is
    -- measured from straight down, hence the half turn
    local r = CANNON_SIZE / 2 + POINTER_SIZE * 0.2
    local px, py = self:SX(Game.LAUNCH_X) + dx * r, self:SY(Game.LAUNCH_Y) + dy * r
    if px ~= self.pointerX or py ~= self.pointerY or a ~= self.pointerA then
        self.pointerX, self.pointerY, self.pointerA = px, py, a
        Place(self.pointer, px, py)
        self.pointer:SetRotation(a + math.pi)
    end
    -- the gear turns at half the arrow's speed, the other way (plus however far it has been spun by hand)
    local ga = a * K.GEAR_TURN + (self.gearSpin or 0) + (self.kickTurn or 0)
    K.TurnCog(self.gear, ga)
    K.TurnCog(self.gear2, K.GEAR2_TURN * ga)

    -- the guide: the start of the path, up to the first peg. The dots drift slowly outward along it: the path comes back finely
    -- sampled, and each dot sits a moving fraction of the way between samples.
    local fine = (g.state == "AIM" and not self.overlay.current) and g:Preview(a, nil, 1) or NO_PATH
    local phase = (GetTime() * K.GUIDE_DRIFT) % K.GUIDE_SPACING      -- 0 .. spacing, in samples
    local n = math.max(0, math.floor((#fine - 1 - phase) / K.GUIDE_SPACING) + 1)
    n = math.min(n, #self.guide)
    -- the full guide (Flare) is gold, the plain one pale blue: recoloured only when that changes
    local full = n > 0 and g:FullGuide()
    if n > 0 and full ~= self.guideFull then
        self.guideFull = full
        for _, dot in ipairs(self.guide) do
            if full then dot:SetVertexColor(HOLY[1], HOLY[2], HOLY[3]) else dot:SetVertexColor(0.75, 0.85, 1) end
        end
    end
    for i, dot in ipairs(self.guide) do
        local at = 1 + phase + (i - 1) * K.GUIDE_SPACING
        local k = math.floor(at)
        local p, q = fine[k], fine[k + 1]
        if i <= n and p then
            local f = at - k
            q = q or p
            Place(dot, p[1] + (q[1] - p[1]) * f, p[2] + (q[2] - p[2]) * f)
            -- fading along the path; the first dot fades in as it leaves the
            -- cannon, the last fades out as it nears the end, so none pops
            local alpha = 0.85 * (1 - (i - 1 + phase / K.GUIDE_SPACING) / (n + 1))
            if i == 1 then alpha = alpha * (phase / K.GUIDE_SPACING) end
            if i == n then alpha = alpha * math.min(1, (#fine - at) / K.GUIDE_SPACING) end
            dot:SetAlpha(math.max(0, alpha))
            if not dot.on then dot.on = true; dot:Show() end
        elseif dot.on then
            dot.on = false
            dot:Hide()
        end
    end
end

-- Arcade hooks -----------------------------------------------------------------------


function Module:Enter()
    self.bar:Show()
    self:RefreshTray()
    self:UpdateHud()
    self.overlay:Refresh()
end

function Module:Leave()
    self:Pause({})
    self.bar:Hide()
    if self.buffTip then self.buffTip:Hide() end
end

function Module:RefreshTexts()
    self.overlay:Refresh()
    self:UpdateHud()
end


-- The run's clock: real seconds, running through the shop between boards, stopped by
-- the pause screen, the menus and a finished run.
function Module:TickRunClock(dt)
    local game, current = self.game, self.overlay and self.overlay.current
    local state = game.state
    if (current == "buffs" and state == "BUFF")
        or (not current and state ~= "PAUSED" and state ~= "OVER" and state ~= "WON") then
        game.runTime = (game.runTime or 0) + math.min(dt, 0.25)
    end
end

-- Whole seconds of the run, for the sidebar's clock.
function Module:RunClock()
    return self.game and math.floor(self.game.runTime or 0)
end

local SIDES = { -1, 1 }
function Module:OnUpdate(dt)
    local game = self.game
    self:TickRunClock(dt)
    if self.overlay and self.overlay.current then
        -- under a menu, the pause screen or a buff pick nothing moves: no work (but the board
        -- behind shows at its own size)
        if not self.growT then self:UpdateZoom() end
        return
    end
    self:UpdateZoom(dt)
    -- the shot camera: in slow motion the play (and its effects) runs at self.camSlow
    self:UpdateCamera(dt)
    local sdt = dt * self.camSlow
    game.aimRate = self.fastAim and K.FAST_AIM or 1
    game:Update(sdt)
    self:UpdateAim()

    -- the orbs in flight
    local alive = self.alive
    if not alive then alive = {}; self.alive = alive end
    wipe(alive)
    for _, ball in ipairs(game.balls) do
        local b = self.ballTex[ball]
        if not b then
            b = self.ballPool.Acquire()
            -- a Wardrobe orb, worn by every orb in play; else the shot's own orb is
            -- plain grey glass, and any orb made after it is generic
            local skin = K.ORB_SKIN[ns.Cosmetics.Equipped(self.id, "orb") or ""]
            local o
            if skin and skin.icon then
                K.OrbFace(b.face, skin)
                b.rim:SetVertexColor(skin.rim[1], skin.rim[2], skin.rim[3])
                o = skin.face
            else
                skin = nil
                K.HideGlint(b.glint)
                o = ball.shot and OrbFace(b.icon) or K.ORB_GENERIC
                if not ball.shot then
                    b.icon:SetTexture(Tex("ball"))
                    b.icon:SetVertexColor(o.color[1], o.color[2], o.color[3])
                end
                b.rim:SetVertexColor(K.ORB_RIM[1], K.ORB_RIM[2], K.ORB_RIM[3])
            end
            b.glow:SetVertexColor(o.color[1], o.color[2], o.color[3], 0.9)
            b.glow:SetSize(30, 30)
            b.glow:SetAlpha(1)
            b.trail, b.fever, b.orb, b.skin = 0, false, o, skin
            -- a Wardrobe trail (Trails.lua), in place of the master's motes
            local look = ns.PegTrails.BY[ns.Cosmetics.Equipped(self.id, "trail") or ""]
            b.look = look and look.parts and look or nil
            self.ballTex[ball] = b
        end
        local orb = b.orb
        local bx, by = self:BallAt(ball)
        local face = b.skin and b.face or b.icon
        Place(face, bx, by)
        Place(b.glow, bx, by)
        Place(b.rim, bx, by)
        Place(b.shine, bx - Game.BALL_R * 0.35, by - Game.BALL_R * 0.35)
        Place(b.shadow, bx + K.ORB_SHADOW[1], by + K.ORB_SHADOW[2])
        face:Show(); b.glow:Show(); b.rim:Show(); b.shine:Show(); b.shadow:Show()
        if b.skin then K.OrbMotion(b.skin, b.face, b.glow, K.OrbFaceSize(Game.BALL_R), 30, GetTime(), b.glint) end
        -- Phase Shift: a ghost of an orb while it passes through pegs
        -- an orb made mid-shot is dimmer than the shot's own, with a shorter trail
        local extra = not ball.shot
        local a = (ball.phase and 0.45 or 1) * (extra and K.EXTRA_DIM or 1)
        face:SetAlpha(a); b.rim:SetAlpha(a); b.shine:SetAlpha(a); b.shadow:SetAlpha(K.ORB_SHADOW[3] * a)
        b.glow:SetAlpha(extra and K.EXTRA_DIM or 1)
        -- a fading trail: plain grey motes whatever the orb (Divine Fever: a thick golden one)
        local fever = game.shotFever and true or false
        if b.fever ~= fever then
            b.fever = fever
            local c = fever and GOLD or orb.color
            b.glow:SetVertexColor(c[1], c[2], c[3], 0.9)
        end
        if extra then
            -- an orb made mid-shot leaves no trail
            if b.trailState then self.trailFX:Drop(b) end
        elseif b.look then
            -- Power Infusion keeps the worn trail and draws it out longer
            self:LooksFX():Step(b, b.look, bx, by, sdt, orb.color, (fever and 2.2 or 1) * (extra and K.EXTRA_TRAIL or 1))
        else
            if b.trailState then self.trailFX:Drop(b) end
            b.trail = b.trail + sdt
            if b.trail >= (fever and TRAIL_EVERY * 0.5 or TRAIL_EVERY) then
                b.trail = 0
                local c = fever and HOLY or K.ORB_PLAIN.color
                if extra then
                    local d = K.EXTRA_DIM
                    c = { c[1] * d, c[2] * d, c[3] * d }
                end
                self:Mote(bx, by, c, true, extra and K.EXTRA_TRAIL or nil)
                if fever and math.random() < 0.3 then self:Sparks(bx, by, 1, GOLD, 0.6) end
            end
        end
        alive[ball] = true
    end
    for ball, b in pairs(self.ballTex) do
        if not alive[ball] then
            self.ballPool.Release(b)
            self.ballTex[ball] = nil
        end
    end

    self:UpdateFeverBuckets(dt)
    self:UpdateCornerBumpers(dt)
    self:UpdateFloor(dt)
    -- the Fever's floor is up: the barrel drops away into the gutter, and stays down while the
    -- cleared board is scored and the buff pick is up, coming back as the next board is dealt
    local sinkTo = self.feverDress and self.feverDress.vis and 1 or 0
    local st = game.state
    local cleared = st == "LEVELCLEAR" or st == "BUFF" or st == "WON"
    if self.bucket:IsShown() then self.bucket:Hide() end    -- drawn hollow by its dress instead
    Place(self.bucket, game.bucketX, Game.BUCKET_Y)
    -- its dress follows it: dark at rest, flooding gold and wobbling a moment after a catch.
    -- Every part is sized in field units times the field's scale, so the barrel fills the same
    -- share of the screen on every board. The art's own layout: the
    -- barrel 74 x 32 with the rim's middle 8 down and its posts 4 in from its sides; a ramp
    -- 26 square with its post at (24, 6).
    local half = game.bucketW / 2
    local S = Game.SCALE
    local rimY = Game.BUCKET_Y - Game.BUCKET_H / 2
    local worn = ns.PegBuckets.Worn(self.id)
    for i, d in ipairs(self.bucketDress) do
        if d.look ~= worn then
            d.look = worn
            K.DressBucket(d, worn)
        end
        if d.sink < sinkTo then d.sink = math.min(sinkTo, d.sink + dt / K.BARREL_SINK)
        elseif d.sink > sinkTo and not cleared then
            -- (back at once when a new board shut the floor straight away)
            d.sink = (self.feverDress and self.feverDress.snap) and sinkTo or math.max(sinkTo, d.sink - dt / K.BARREL_SINK)
        end
        local on = d.sink < 1
        local bx = game.bucketX
        d.flash = math.max(0, d.flash - dt * 2.5)
        -- shown or hidden only when that changes
        if d.on ~= on then
            d.on = on
            for _, part in ipairs(d.parts) do part:SetShown(on) end
        end
        K.Gleam(d.gleam, on and worn.gleam, GetTime())
        if on then
            -- a catch squashes it: wide and flat, then springing back, rocking side to side on the chain
            local f = math.sin(d.flash * math.pi * 1.5) * d.flash
            local bw, bh = (game.bucketW + 8 * S) * (1 + 0.1 * f), 32 * S * (1 - 0.2 * f)
            local down = d.sink * d.sink * 36 * S
            local wx = bx + math.sin(d.flash * math.pi * 5) * d.flash * 2 * S
            -- knocked or jerked by hand (Fidget.lua): it rocks along the rail and squashes a touch
            local fb = self.fidBarrel
            if fb then wx, bw, bh = wx + fb.x * S, bw * fb.sx, bh * fb.sy end
            d.back:SetSize(bw, bh)
            d.front:SetSize(bw, bh)
            -- its weight leans it a touch out as it slows at each end of its sweep
            local lean = -K.BARREL_LEAN * math.sin(2 * math.pi * (game.bucketT or 0) / Game.BUCKET_PERIOD)
            d.back:SetRotation(lean)
            d.front:SetRotation(lean)
            Place(d.back, wx, rimY + bh / 4 + down)
            Place(d.front, wx, rimY + bh / 4 + down)
            for k = 1, 2 do
                local side = SIDES[k]
                d.ramps[k]:SetSize(26 * S, 26 * S)
                Place(d.ramps[k], bx + side * (half + 11 * S), rimY + 7 * S + down)
                d.halos[k]:SetSize(20 * S, 20 * S)
                Place(d.halos[k], wx + side * half, rimY + down)
                d.halos[k]:SetAlpha(0.6 * d.flash)
            end
            rimY = rimY + down
            d.fill:SetSize(game.bucketW * 1.15, (12 + 10 * d.flash) * S)
            Place(d.fill, wx, rimY + S)
            d.fill:SetAlpha(math.min(1, 1.2 * d.flash))
            Place(d.glow, wx, rimY - 2 * S)
            rimY = rimY - down
            d.glow:SetSize(game.bucketW * 1.6 + 30 * S * d.flash, (26 + 22 * d.flash) * S)
            d.glow:SetAlpha(math.min(1, 0.8 * d.flash))
            -- and what it sheds while it hangs there (a molten one smoulders)
            ns.PegBuckets.Idle(self.bucketFX, d, worn, wx, rimY + down - 2 * S, game.bucketW * 0.8, sdt)
        end
    end
    local ready = game.state == "AIM" and game.orbs > 0
    self.pointer:SetShown(game.state == "AIM")
    self.pointer:SetAlpha(ready and 1 or 0.45)
    self.hint:SetShown(game.state == "AIM" and game.level == 1 and game.orbs == Game.BALLS and not self.overlay.current)
    -- the epic peg breathes, so the eye finds it
    local pp = self.purplePeg
    if pp and pp.v and pp.kind == "purple" and not pp.lit and not pp.gone and not pp.v.away then
        local w = 0.5 + 0.5 * math.sin(GetTime() * 3)
        pp.v.glow:SetAlpha(0.55 + 0.45 * w)
        local size = 36 + 8 * w
        pp.v.glow:SetSize(size, size)
    end
    self:UpdateCannon(dt)
    self:PowerPegs(dt)
    self:Glints(dt)
    self:LampDust(sdt)
    self:LitBreath()
    self:PlaceMovers()

    -- finished effects swap out; their order doesn't matter
    local fx = self.effects
    local rate = (self.tally and (IsMouseButtonDown("LeftButton") or (ns.db and ns.db.pegFastTally))) and K.TALLY_HURRY or 1
    self.tallyRate = rate
    local i = 1
    while i <= #fx do
        local e = fx[i]
        local edt = e.tally and dt * rate or (e.real and dt or sdt)
        e.t = e.t + edt
        if e.update(e, edt) then
            i = i + 1
        else
            fx[i] = fx[#fx]
            fx[#fx] = nil
            if not e.kept then
                for k in pairs(e) do e[k] = nil end
                local spare = self.spareEffects
                if not spare then spare = {}; self.spareEffects = spare end
                if #spare < MAX_EFFECTS then spare[#spare + 1] = e end
            end
        end
    end
    self:UpdateMotes(sdt)
    if self.trailFX then self.trailFX:Update(sdt) end
    self.bucketFX.scale = Game.SCALE
    self.bucketFX:Update(sdt)
    self:UpdateBar(dt)
    self:UpdateLegMeter(dt)
    self:PaintActive()
    self:UpdateTally(dt * rate)
    self:UpdateMult(dt)
    self:UpdateTicker(dt)
    self:UpdateEditions()
    self:PegHover()
    if self.UpdateFidgets then self:UpdateFidgets(dt) end
    -- the last orb: the counter pulses red
    local last = game.orbs - (self.orbsInFlight or 0) <= 1 and game.state ~= "OVER" and game.state ~= "WON"
    if last then
        local w = 0.5 + 0.5 * math.sin(GetTime() * 6)
        self.orbsText:SetTextColor(1, 0.25 + 0.35 * w, 0.2 + 0.3 * w)
        self.medalRing:SetVertexColor(1, 0.35 + 0.3 * w, 0.3 + 0.3 * w)
        self.lastOrbWarn = true
    elseif self.lastOrbWarn then
        self.lastOrbWarn = false
        self.orbsText:SetTextColor(0.85, 0.9, 1)
        local c = self.medalTint
        self.medalRing:SetVertexColor(c[1], c[2], c[3])
    end

    -- whatever the frame's events asked for, once
    if self.paintDirty then self.paintDirty = false; self:PaintPegs() end
    if self.hudDirty then self.hudDirty = false; self:UpdateHud()
    elseif self.sideDirty and GetTime() - (self.sideAt or 0) >= 0.25 then
        self.sideAt, self.sideDirty = GetTime(), false
        ns.Window:UpdateSidebar()
    end
end

AP.Module = Module
-- what the duel screen (Duel.lua) draws and sounds with
AP.K, AP.Sound, AP.HitSound = K, Sound, HitSound
-- and where the toys round the board (Fidget.lua) sit
K.MEDAL_X, K.MEDAL_Y, K.ORB_MEDAL, K.CANNON_SIZE, K.GEM_SIZE, K.BAR_X = COUNTER_X, COUNTER_Y, ORB_MEDAL, CANNON_SIZE, GEM_SIZE, BAR_X
K.FID_PLATE_L = 130     -- the top plate's bare wood starts right of the Base x Mult boxes
K.RARITY_COLORS = RARITY_COLORS
-- Peg'gul's own entries on the Options page
function Module:Options()
    return {
        { kind = "check", tbl = ns.db, key = "pegFastTally", label = "AP_OPT_FAST_TALLY", tip = "AP_OPT_FAST_TALLY_TIP", default = false },
        { kind = "check", tbl = ns.db, key = "pegNoHoverTips", label = "AP_OPT_NO_PEG_TIPS", tip = "AP_OPT_NO_PEG_TIPS_TIP", default = false },
        { kind = "check", tbl = ns.db, key = "pegColorblind", label = "AP_OPT_COLORBLIND", tip = "AP_OPT_COLORBLIND_TIP", default = false,
            onChange = K.RefreshMarks },
    }
end

Arcade.RegisterGame(Module)
