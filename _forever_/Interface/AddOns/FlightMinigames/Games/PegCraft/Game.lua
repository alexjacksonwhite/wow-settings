-- Peg'gul game state and physics (pure logic, no WoW API).
-- Field coordinates: (0, 0) is the top-left corner, y grows downwards.
--
-- Aim from the top and loose an orb. It falls, bouncing off the pegs, and
-- every peg it touches lights up; when the shot ends the lit pegs are taken
-- away. Pegs are round; bricks are short bars laid along curves, ramps and
-- rings the orb rolls along. Both count alike from here on, and "peg" means
-- either. Clear every orange peg to win the board. Blue pegs are worth points,
-- one purple peg each shot is worth a lot, and green pegs call on the
-- master's power. Catch
-- an orb in the bronze bucket for a free one. The multiplier climbs as the
-- orange pegs fall. Boards follow one another until the orbs run out.
--
-- A master is chosen before a game, and decides what a green peg does:
--   Warrior     -- Whirlwind: the next peg the orb strikes sends out a thin ring
--                  far round it, lighting only the pegs under the ring's band.
--   Pyromancer  -- Fireball: the green peg itself explodes, lighting every
--                  peg around it.
--   Hunter      -- Multi-Shot: the orb splits into three (every green, whichever orb lights it; the arrows earn nothing in the bucket).
--   Priest      -- Mind Control (banked for the next shot): every standing peg draws the
--                  orb a little towards it, so it hops from peg to peg more easily.
--   Warlock     -- Soulstone: the next orb to fall out of the bottom drops back
--                  in from the top.
--   Shaman      -- Chain Lightning: lightning leaps from peg to nearest peg.
-- After each board cleared, a buff: one of three, kept for the rest of the run.
-- Style shots (a long fall into an orange, an orange off the wall, oranges
-- back to back, a bucket catch off its rim) pay a bonus of their own.
-- Some boards move: rings turn and rows slide.

local _, ns = ...
local AP = ns.PegCraft or {}
ns.PegCraft = AP

local Game = {}
Game.__index = Game
AP.Game = Game

-- The field, in its own units. The first boards are this size; deeper in the run the field grows
-- (Game.STAGES) and the screen pulls back to fit it, so WIDTH, HEIGHT and what hangs off them are
-- set by Game.Resize for the board in play: read them as they are now, never keep a copy.
Game.BASE_W, Game.BASE_H = 432, 462
Game.WIDTH, Game.HEIGHT = Game.BASE_W, Game.BASE_H
Game.LAUNCH_X, Game.LAUNCH_Y = 216, 30
Game.BALL_R, Game.PEG_R = 7, 9
Game.FRAME_EDGE = 6          -- the board frame's thickness along the bottom
Game.LOSS_SINK = 8           -- how far into the frame an orb sinks before it is lost: room to glance off the bucket's ramps
Game.GRAVITY = 600
Game.SPEED = 420
-- A strike reflects the orb and scales its whole speed by these; one softer than ROLL_SPEED rolls
Game.BOUNCE = 0.82            -- off pegs
Game.WALL_BOUNCE = 0.75       -- the walls, the ceiling and the bucket
Game.ROLL_SPEED = 90
-- The walls an orb bounces off are the board's drawn frame (the group finder's inner border, set
-- under the top plate): its sides stand WALL_INSET in from the field's edges, and its top edge is
-- CEILING down. The cannon hangs above that line, so the ceiling only turns back an orb on its
-- way up (every shot leaves the cannon heading down: MAX_ANGLE is under 90).
Game.WALL_INSET = 4
Game.CEILING = 37
Game.MAX_ANGLE = math.rad(84) -- either side of straight down
Game.BALLS = 12               -- orbs a run starts with
Game.REFILL = { { 1, 7 }, { 6, 7 }, { 13, 7 } }   -- fresh orbs per board, from each board on
Game.MAX_ORBS = 40            -- the most a run can hold
-- Classic mode: no buffs, enchantments or enhancements, and no orbs carried:
-- each board starts with its own orbs, these from each board on
Game.CLASSIC_ORBS = { { 1, 8 }, { 6, 10 } }
-- ...and classic scoring: each peg scores as it is lit,
-- its points times the multiplier then (the shot's Mult stays x1, so a shot is the sum of its
-- pegs); after the last legendary every peg scores the Fever points; style shots (25,000 for a
-- Long Shot, the rest in proportion) and the bonus buckets are flat; a free orb at each of these
-- points in ONE shot (the bar empties as the next is fired); a coin toss for an orb back when a
-- shot lights nothing; each orb left when a board is cleared is worth 10,000
Game.CLASSIC_POINTS = { blue = 10, green = 10, orange = 100, purple = 500 }
Game.CLASSIC_FEVER_POINTS = { blue = 1000, green = 1000, orange = 1000, purple = 10000 }
Game.CLASSIC_STYLE_SCALE = 100
Game.CLASSIC_FREE_AT = { 25000, 75000, 125000 }
Game.CLASSIC_COIN = 0.5
Game.CLASSIC_FEVER_BUCKETS = { 10000, 50000, 100000, 50000, 10000 }
Game.CLASSIC_ORB_BONUS = 10000
Game.RUN_ORB_BONUS = 5000       -- a won roguelike run: points per orb left
-- The free-orb bucket swings on a cosine from wall to wall, there and back in 6 s (slow at the ends)
Game.BUCKET_W, Game.BUCKET_H = 82, 8
Game.BUCKET_Y = Game.HEIGHT - 14
Game.BUCKET_SWING, Game.BUCKET_PERIOD = 0.8, 6
-- the bucket's swing from the middle, and its top speed (at the middle)
function Game.BucketSwing() return (Game.WIDTH / 2 - Game.WALL_INSET) * Game.BUCKET_SWING end
Game.BUCKET_SPEED = 2 * math.pi * Game.BucketSwing() / Game.BUCKET_PERIOD
-- the barrel's ramps: from each post (the rim's ends) a slope this far out and this far down,
-- so an orb striking the barrel's side glances away outward
Game.RAMP_W, Game.RAMP_DROP = 22, 18
local BASE_BUCKET_H, BASE_BUCKET_UP, BASE_RAMP_W, BASE_RAMP_DROP = Game.BUCKET_H, 14, Game.RAMP_W, Game.RAMP_DROP
-- How big the field is from each stage of the run: { first board, scale }. A board at scale s is
-- s times as wide and s times as deep below the ceiling, and the orb's flight is the same shape
-- grown s times (gravity, launch and the bucket scale with it), so it plays the same, with room
-- for more pegs. The screen shows the whole field, so everything on it looks 1/s the size.
Game.STAGES = { { 1, 1 }, { 6, 1.2 } }
Game.SCALE = 1
local BASE_GRAVITY, BASE_SPEED = Game.GRAVITY, Game.SPEED

-- Which stage board `level` is in.
function Game.StageOf(level)
    local stage = 1
    for i, s in ipairs(Game.STAGES) do if (level or 1) >= s[1] then stage = i end end
    return stage
end

-- Size the field for `stage`.
function Game.Resize(stage)
    local s = (Game.STAGES[stage] or Game.STAGES[1])[2]
    Game.duelSize = false
    Game.SCALE = s
    Game.WIDTH = math.floor(Game.BASE_W * s + 0.5)
    Game.HEIGHT = math.floor(Game.CEILING + (Game.BASE_H - Game.CEILING) * s + 0.5)
    Game.LAUNCH_X = Game.WIDTH / 2
    -- the bucket grows with the field, so it always fills the same share of the screen
    Game.BUCKET_Y = Game.HEIGHT - BASE_BUCKET_UP * s
    Game.BUCKET_H = BASE_BUCKET_H * s
    Game.RAMP_W, Game.RAMP_DROP = BASE_RAMP_W * s, BASE_RAMP_DROP * s
    Game.GRAVITY, Game.SPEED = BASE_GRAVITY * s, BASE_SPEED * s
    Game.BUCKET_SPEED = 2 * math.pi * Game.BucketSwing() / Game.BUCKET_PERIOD
end

-- Duels (Duel.lua): two players, a board each, side by side. Every shot is played out on both
-- screens from its angle alone, so a duel board has nothing that moves and its luck comes from a
-- seed both share (Game.Seeded). No bucket, no Power Infusion; Classic's scoring and free orbs.
-- Lighting every legendary brings a fresh board, the orbs held carried over.
Game.DUEL_W, Game.DUEL_H = 320, 470
Game.DUEL_ORBS = 6             -- orbs a duel starts with
Game.DUEL_ORANGES = 10         -- legendaries on a duel board
Game.DUEL_CLEAR_TIME = 1.2     -- seconds between a cleared board and the fresh one
Game.CLEAR_TIME = 2.0          -- and outside a duel: from the board cleared to the buff pick

-- The field at a duel board's size (stage 1's flight: the same gravity and launch).
function Game.ResizeDuel()
    Game.Resize(1)
    Game.duelSize = true
    Game.WIDTH, Game.HEIGHT = Game.DUEL_W, Game.DUEL_H
    Game.LAUNCH_X = Game.WIDTH / 2
    Game.BUCKET_Y = Game.HEIGHT - BASE_BUCKET_UP
end

-- A random number source both duellists' screens draw alike from one seed (Park-Miller: every
-- product stays well inside a double's whole numbers, so it is exact everywhere).
function Game.Seeded(seed)
    local s = math.floor(math.abs(tonumber(seed) or 1)) % 2147483646 + 1
    return function()
        s = (s * 16807) % 2147483647
        return (s - 1) / 2147483646
    end
end
Game.STEP = 1 / 240           -- physics step
Game.POP_DELAY = 0.07         -- lit pegs leave one after another
Game.POP_SPAN = 1.2           -- ...but a big shot's pegs all go within about this long
Game.POP_MIN = 0.008          -- the quickest gap (several can leave in one frame)
-- The four free-orb marks on a board: points on that board that each earn an orb back.
-- A board's 8 fresh orbs nearly clear it, so marks 1-2 are the
-- SURVIVAL marks, set by what a weak build (a couple of plain Base/Mult buffs) scores, so any
-- run with some Base or Mult can play through all 15 boards; marks 3-4 are the ASPIRATIONAL
-- marks, set by strong builds, and are where the spare orbs for buff slots come from; the 4th
-- is a reach on every board, steepest over the last boards, where a run's orbs are settled and
-- its scaling takes off. Each pair rides its own curve: a weak build makes ~10-15k a board late,
-- a strong one millions, and one curve could not serve both ends.
-- Each mark = { curve, share of that curve's points }.
Game.FREE_AT = { { "FREE_SURVIVE", 0.4 }, { "FREE_SURVIVE", 1 }, { "FREE_ASPIRE", 0.5 }, { "FREE_ASPIRE", 1 } }
-- (board, points) on an average-sized board, steady between the points (log-linear)
Game.FREE_SURVIVE = { { 1, 450 }, { 3, 1800 }, { 6, 3500 }, { 10, 5000 }, { 15, 5500 } }          -- mark 2
Game.FREE_ASPIRE = { { 1, 2500 }, { 3, 9000 }, { 6, 60000 }, { 10, 400000 }, { 12, 1000000 }, { 14, 2000000 }, { 15, 3000000 } }   -- mark 4
Game.BOARD_PEGS = 55          -- an average board's pegs: a smaller board's marks are that much lower
function Game.CurveAt(curve, level)
    level = level or 1
    if level <= curve[1][1] then return curve[1][2] end
    for i = 2, #curve do
        local a, b = curve[i - 1], curve[i]
        if level <= b[1] then
            return a[2] * (b[2] / a[2]) ^ ((level - a[1]) / (b[1] - a[1]))
        end
    end
    local a, b = curve[#curve - 1], curve[#curve]    -- past the end: the last stretch's rate goes on
    return b[2] * (b[2] / a[2]) ^ ((level - b[1]) / (b[1] - a[1]))
end

-- Mark i's points on an average-sized board at this level.
function Game.MarkAt(i, level)
    local m = Game.FREE_AT[i]
    return Game.CurveAt(Game[m[1]], level) * m[2]
end

-- The marks' scale for the board's size (fewer pegs, fewer points to be had).
function Game:MarkScale()
    if self.classic then return 1 end
    return (self.boardPegs or Game.BOARD_PEGS) / Game.BOARD_PEGS
end

-- The free-orb marks: the points that earn each one (on this board; in Classic, in one shot).
function Game:FreeMarks()
    local marks = self.freeMarks
    if not marks then marks = {}; self.freeMarks = marks end
    for i = #marks, 1, -1 do marks[i] = nil end
    if self.classic then
        for i, v in ipairs(Game.CLASSIC_FREE_AT) do marks[i] = v end
    else
        local scale = self:MarkScale()
        for i = 1, #Game.FREE_AT do marks[i] = Game.MarkAt(i, self.level) * scale end
    end
    return marks
end

-- The points the free-orb marks count: this board's, or in Classic this shot's.
function Game:FreeProgress()
    local from = self.classic and self.shotStartScore or self.boardStart
    return math.max(0, (self.score or 0) - (from or self.score or 0))
end

-- The Mult a shot starts from: the board's multiplier plus the buffs' shot-start +Mult
-- (so every peg's x multiplies them too), or in Classic x1 (each peg carries the board's
-- multiplier in its own points there).
function Game:ShotStartMult()
    return self.classic and 1 or self:Multiplier() + self:StartMult()
end

-- Classic mode: what peg `p` scores, lit now (see Game.CLASSIC_POINTS).
function Game:ClassicPegPoints(p, live)
    local kind = p.kind
    if live and self.shotFever and self.shotFever ~= p then
        return Game.CLASSIC_FEVER_POINTS[kind] or Game.CLASSIC_FEVER_POINTS.blue
    end
    return (Game.CLASSIC_POINTS[kind] or Game.CLASSIC_POINTS.blue) * self:Multiplier()
end
Game.POINTS = { blue = 1, orange = 10, purple = 50, green = 1 }
Game.FEVER = 1                -- Divine Fever: Base on each peg lit after a shot lights the last legendary
-- Bonus buckets: once Divine Fever starts, the bucket
-- gives way to these across the bottom, left to right; an orb landing in one adds its Base.
Game.FEVER_BUCKETS = { 10, 25, 50, 25, 10 }
-- between the bonus buckets: a bumper on a short pillar, its flat top this wide and this far
-- over the rim, springier than the rims so an orb landing on it is thrown on into a neighbour
Game.FEVER_BUMPER_W, Game.FEVER_BUMPER_UP, Game.FEVER_BUMPER_BOUNCE = 14, 9, 0.85
Game.FEVER_GAP = 24          -- how much narrower than its slot each bonus bucket is drawn
Game.ORANGE_MAX = 14          -- legendaries on a board at most
-- the share of pegs that are legendary: fewer on the first boards
Game.ORANGE_SHARE, Game.ORANGE_FIRST, Game.ORANGE_STEP = 0.29, 0.15, 0.025
Game.GREENS = 2
-- the multiplier by the share of orange pegs struck so far
Game.MULTIPLIERS = { { 0.88, 10 }, { 0.76, 5 }, { 0.60, 3 }, { 0.40, 2 } }

------------------------------------------------------------------------
-- Masters and the talent tree
------------------------------------------------------------------------
Game.MASTERS = { "warrior", "pyromancer", "hunter", "priest", "warlock", "shaman" }
local MASTER_SET = {}
for _, m in ipairs(Game.MASTERS) do MASTER_SET[m] = true end
Game.GREEN_GAP = 120          -- rare pegs spawn at least this far apart (eased if the board is too tight)
Game.GUIDE_TIME = 0.3         -- how far ahead the plain guide looks, in seconds
Game.FIREBALL_R = 53          -- the explosion's reach
Game.WHIRL_R = 88             -- Whirlwind (banked for the next shot): the ring's radius
Game.WHIRL_BAND = 18.75       -- ...and how far either side of it a peg's centre may be (its body within a few pixels of the blade)
Game.WHIRL_TIME = 0.35        -- ...and how long the blade takes to sweep once round, clockwise from the top
Game.SPLIT = 2                -- Multi-Shot: extra orbs a green peg makes
Game.MULTISHOT_MAX = 6        -- ...and the most Multi-Shots one shot can fire
Game.MIND_R = 34              -- Mind Control (banked for the next shot): how far past a peg's edge its pull reaches
Game.MIND_PULL = 700          -- ...the pull at its strongest, halfway out (none at the touch, so the orb never clings)
Game.MIND_HOLD = 0.8          -- ...seconds the pull may hold the orb off every peg before it breaks free
Game.MAX_SHIELDS = 5          -- the most Soulstones held at once
Game.INSIGHT_TIME = 1.6       -- the full aim guide (Flare): this many seconds of it
Game.INSIGHT_BOUNCES = 4      -- ...through this many bounces
Game.CHAIN_JUMPS = 4          -- Chain Lightning: pegs it leaps to
Game.CHAIN_REACH = 150        -- ...the furthest one leap goes
-- style shots: their bonus, paid once a shot each
Game.STYLE = { long = 250, doublelong = 500, superlong = 1000, wall = 100, double = 50, triple = 300, lucky = 50, attack = 400, kick = 300 }
Game.LONG_SHOT = 400          -- px the orb falls untouched before a Long Shot orange
Game.DOUBLE_LONG = 800        -- ... Double Long Shot (replaces Long Shot, not added to it)
Game.SUPER_LONG = 1200        -- ... Super Long Shot
Game.ATTACK_SHARE = 0.4       -- Orange Attack: share of the shot's starting legendaries the orb must light ...
Game.ATTACK_MIN = 5           -- ... and never fewer than this
Game.WALL_RUN = 80            -- px from the wall to the orange for Off the Wall

-- Buffs: after each board cleared, one of three, for the rest of the run. Each is
-- taken once. Its rarity sets how often it is offered: the rarer, the less often,
-- less so the deeper the run.
--
-- A shot scores Base x Mult, built as it goes:
--   1. each peg as it lights: its points, its enhancement, its enchantment, then the
--      buffs that fire on it (Base, +Mult, then x). A peg's x multiplies the Mult
--      built so far (so a Fiery peg before a Mongoose one pays more). Echo(N) scores
--      the peg N more times.
--   2. the shot's end, the pegs still standing: Steel pegs, and buffs that count them
--   3. the shot's end, the buffs: all their Base, all their +Mult, then their x's
--      ADDED together (two x3 make x5: each adds what it gives above x1) multiply the Mult.
--
-- `v` holds a buff's numbers in the order its text uses them (DESC_ARGS reads them).
Game.BUFFS = {
    -- baselines: what each kind of effect does with no setup, one a rarity; a buff
    -- that needs setup should beat its rarity's baseline of the same kind.
    -- On a held build Base and x lift a board about alike (the x column: x1.4/1.6/2/2.5/3).
    -- Mult lifts less there, as a held build's Mult is already large (+3 on a Mult of about 18
    -- is x1.17), and far more on an early build, whose Mult is small.
    { key = "rougharrow",  rarity = "common",    v = { 6 } },           -- each peg lit: +6 Base
    { key = "jaggedarrow", rarity = "uncommon",  v = { 9 } },           -- each peg lit: +9 Base
    { key = "doomshot",    rarity = "rare",      v = { 15 } },          -- each peg lit: +15 Base
    { key = "lamina",      rarity = "epic",      v = { 23 } },          -- each peg lit: +23 Base
    { key = "rhokdelar",   rarity = "legendary", v = { 30 }, upgradeOnly = true },          -- each peg lit: +30 Base
    { key = "runeward",    rarity = "common",    v = { 3 } },           -- each shot start: +3 Mult
    { key = "greatermight", rarity = "uncommon", v = { 5 } },           -- each shot start: +5 Mult
    { key = "trueshot",    rarity = "rare",      v = { 9 } },           -- each shot start: +9 Mult
    { key = "warchief",    rarity = "epic",      v = { 12 } },          -- each shot start: +12 Mult
    { key = "ashkandi",    rarity = "legendary", v = { 16 }, upgradeOnly = true },          -- each shot start: +16 Mult
    { key = "bloodfury",   rarity = "common",    v = { 1.4 } },         -- x1.4
    { key = "combustion",  rarity = "uncommon",  v = { 1.6 } },         -- x1.6
    { key = "bestialwrath", rarity = "rare",     v = { 2 } },           -- x2
    { key = "herocharm",   rarity = "epic",      v = { 2.5 } },         -- x2.5
    { key = "eyecthun",    rarity = "legendary", v = { 3, 0.1 }, upgradeOnly = true },      -- (the class's top spell) x3; +x0.1 per legendary lit this shot
    -- plain scoring
    { key = "huge",        rarity = "epic",   v = { 2 } },            -- each uncommon peg lit: +2 Mult
    { key = "frenzy",      rarity = "uncommon",   v = { 3 } },            -- each legendary lit: +3 Mult
    { key = "sapphire",    rarity = "rare",   v = { 20 } },           -- each rare peg lit: +20 Mult
    { key = "shadowgem",   rarity = "uncommon",   v = { 10 } },           -- the epic peg lit: +10 Mult
    { key = "arrow",       rarity = "uncommon",   v = { 450 } },          -- each rare peg lit: +450 Base
    -- Forms' ladder: shot end, +Mult per legendary still standing, c 1 / u 2 / r 3 / e 4
    -- (~3.6 stand at a shot's end, so each rung is ~1.6x its rarity's Mult baseline: a build-around)
    { key = "defensivestance",  rarity = "common",   v = { 1 } },              -- (Defensive Stance)
    { key = "bluedragon",  rarity = "uncommon", v = { 2 } },              -- (Bear Form)
    { key = "moonkin",     rarity = "rare",     v = { 3 } },              -- (Moonkin Form)
    { key = "baron",       rarity = "epic",     v = { 4 } },              -- (Shadowform)
    { key = "serrar",      rarity = "legendary", v = { 5 } },             -- (Quel'Serrar) +5 Mult per legendary standing; rare and epic pegs standing count as legendaries for Forms
    { key = "mark",        rarity = "uncommon",     v = { 9 } },            -- a Marked legendary each board; lit: x9
    { key = "hakkar",      rarity = "epic",     v = { 25, 1.4 } },      -- each uncommon peg lit: Proc(25%): x1.4
    -- shot shapes
    -- Marksmanship's baselines: shot end, +Mult for each shape the shot made, c 2 / u 3 / r 5 / e 7
    { key = "arcaneshot",  rarity = "common",   v = { 2 } },            -- +2 Mult per shape made
    { key = "concussive",  rarity = "uncommon", v = { 3 } },            -- +3 Mult per shape made
    { key = "hawk",        rarity = "rare",     v = { 5 } },            -- +5 Mult per shape made
    { key = "rapidfire",   rarity = "epic",     v = { 7 } },            -- +7 Mult per shape made
    { key = "ashjrethul",  rarity = "legendary", v = { 10 } },          -- +10 Mult per shape made; every shot is a Wall shot
    -- the wanted shape: each board a shape is wanted; each shot making it: x; the first each board: +orbs
    { key = "orders",      rarity = "common",   v = { 2, 1 } },         -- x2
    { key = "mortal",      rarity = "uncommon", v = { 3, 1 } },         -- x3
    { key = "amethyst",    rarity = "rare",     v = { 4, 1 } },         -- x4
    { key = "manywhelps",  rarity = "epic",     v = { 6, 1 } },         -- x6
    { key = "headnefarian", rarity = "legendary", v = { 8, 1 } },       -- (Head of Nefarian) x8; and three shapes wanted each board, any counts
    -- scaling
    -- Growth's ladder: one Growth tally that rises every shot (from GROWTH_HEAD_START when taken;
    -- an Upgrade carries it on), and each rung pays it out one more way: Base on each peg lit,
    -- then Mult, then an x, then faster growth. v = { Growth for each +1 Base, for each +1 Mult, for each +x1; Growth a shot, at Power Infusion }
    { key = "rejuv",       rarity = "common",   v = { 10 } },                          -- (Rejuvenation) +1 Base on each peg lit per 10 Growth
    { key = "regrowth",    rarity = "uncommon", v = { 10, 15 } },                      -- (Regrowth) and +1 Mult per 15
    { key = "tranquility", rarity = "rare",     v = { 10, 15, 150 } },                 -- (Tranquility) and +x1 per 150
    { key = "wild",        rarity = "epic",     v = { 10, 15, 150, 1.5 }, kind = "x" },          -- (Gift of the Wild) Growth rises 1.5 a shot
    { key = "nordrassil",  rarity = "legendary", v = { 10, 15, 150, 2, 10 }, kind = "x" },     -- (Benediction) 2 a shot, +10 at each Power Infusion
    { key = "ashbringer",  rarity = "epic", v = { 2 } },           -- +2 Mult per legendary lit this board
    { key = "petrifiedleaf", rarity = "rare", v = { 4 } },          -- (Ancient Petrified Leaf) +1 Mult per 4 Growth
    -- Echo: a peg scores again
    -- Extra Attacks' ladder: which pegs lit Echo, more of them each rung up
    { key = "justice",     rarity = "common",   v = { 1 } },            -- each legendary lit: Echo(1)
    { key = "flurryaxe",   rarity = "uncommon", v = { 1 } },            -- each legendary, rare or epic peg lit: Echo(1)
    { key = "thrashblade", rarity = "rare",     v = { 2 } },            -- each legendary, rare or epic peg lit: Echo(2)
    { key = "demolisher",  rarity = "epic",     v = { 1 } },            -- every peg lit: Echo(1)
    { key = "maladath",    rarity = "legendary", v = { 1, 2 } },        -- every peg lit: Echo(1), legendaries Echo(2)
    { key = "deepwounds",  rarity = "rare", v = { 2 }, needs = "echo" },  -- each Echo: +2 Mult
    -- orbs
    { key = "bauble",      rarity = "common", v = { 2 } },            -- Catch: +2 more orbs
    { key = "manapotion",  rarity = "uncommon", v = { 2, 1 } },       -- Catch: +2 orbs; the epic peg lit: +1 orb
    -- Goblin's baselines: fresh orbs every board, c 1 / u 2 / r 3
    { key = "runecloth",   rarity = "common",   v = { 1 } },            -- (Runecloth Bag) +1 fresh orb every board
    { key = "bag",         rarity = "uncommon", v = { 2 } },            -- (Mooncloth Bag) +2 fresh orbs every board
    { key = "bottomless",  rarity = "rare",     v = { 3 } },            -- +3 fresh orbs every board
    { key = "onyxiabag",   rarity = "epic",     v = { 4 } },            -- +4 fresh orbs every board
    { key = "drainsoul",   rarity = "legendary", v = { 10, 1 } },        -- each legendary lit: Proc(10%): +1 orb
    { key = "superiormana", rarity = "rare", v = { 2, 1 } },        -- Catch: +2 orbs; the epic peg or each rare peg lit: +1 orb
    { key = "roughstone",  rarity = "epic", v = { 2, 2 } },         -- Catch: +2 orbs; the epic peg or each rare peg lit: +2 orbs
    { key = "scarablord",  rarity = "epic",   v = { 10 } },           -- each shot: +10 Base per orb held
    { key = "shield",      rarity = "epic" },                           -- once a board, an orb falling out is bounced back up
    -- Enchanted and enhanced pegs: makers
    -- the Enchanting school's baselines: makers (each shot, N random pegs Enchanted as the orb leaves)
    -- c Runed Copper Rod 1 / u Lesser Magic 2 / r Greater Magic 3 / e Runed Truesilver Rod 4, and payoffs
    -- (each Enchanted peg lit +Mult) c 2 / u 3 / r 4 / e 5. Its other buffs should beat these.
    { key = "lessermagic", rarity = "uncommon", v = { 2 } },              -- each shot: 2 random pegs Enchanted as the orb leaves
    { key = "greatermagic", rarity = "rare", v = { 3 } },           -- each shot: 3 random pegs Enchanted as the orb leaves
    { key = "stone",       rarity = "common", v = { 6 } },            -- the first rare peg lit each board: 6 pegs Enchanted alike
    { key = "holofield",   rarity = "rare" },                         -- rare pegs are Fiery
    { key = "showcase",    rarity = "uncommon" },                -- the epic peg is Mongoose
    { key = "quintessence", rarity = "uncommon" },                          -- every enchantment on a peg lit counts twice
    -- the Trade Goods school: makers add to the bag each board cleared, and a few at once when taken;
    -- their rarity follows the enhancement (plain kinds common, utility uncommon, Steel and Glass rare).
    -- Payoffs (each Enhanced peg lit +Mult) c 3 / u 5 / r 8 / e 12, above Enchanting's as the bag is thinner.
    { key = "dust", rarity = "uncommon", v = { 1, 2 } },             -- each board cleared: +1 Neutral peg to the bag; +2 when taken
    { key = "sharpstone", rarity = "common", v = { 1, 2 } },       -- each board cleared: +1 Sharpened peg to the bag; +2 when taken
    { key = "weightstone", rarity = "common", v = { 1, 2 } },      -- each board cleared: +1 Weighted peg to the bag; +2 when taken
    { key = "crystalvial", rarity = "rare", v = { 1, 2 } },        -- each board cleared: +1 Glass peg to the bag; +2 when taken
    { key = "thoriumbar", rarity = "rare", v = { 1, 2 } },         -- each board cleared: +1 Steel peg to the bag; +2 when taken
    { key = "rabbit", rarity = "uncommon",    v = { 1, 2 } },      -- each board cleared: +1 Lucky peg to the bag; +2 when taken
    { key = "bomb", rarity = "uncommon",  v = { 1, 2 } },          -- each board cleared: +1 Bomb peg to the bag; +2 when taken
    { key = "alchemist", rarity = "rare", v = { 2, 2 } },          -- each board cleared: +2 random pegs to the bag; +2 when taken
    -- the enchanting rods, one a rarity, each on its own trigger; and two rarer enhancement makers
    { key = "copperrod",   rarity = "common", v = { 1 } },              -- each shot: 1 random peg Enchanted as the orb leaves
    { key = "silverrod",   rarity = "epic", v = { 4 } },                -- (Runed Truesilver Rod) each shot: 4 random pegs Enchanted as the orb leaves
    { key = "dominance",   rarity = "legendary", v = { 4 } },           -- (Staff of Dominance) each shot: 4 random pegs Enchanted, an Enchanted one gaining a second enchantment
    { key = "arcaniterod", rarity = "epic" },                      -- each legendary lit is Enchanted
    { key = "atieshstaff",   rarity = "legendary",     v = { 2 }, needs = "enhanced" },            -- each Enhanced peg lit: the nearest plain peg with none, the same way (2 a shot); the first each board is bagged
    -- Enchanted and enhanced pegs: payoffs
    { key = "astral",      rarity = "common",   v = { 2 }, needs = "enchanted" },              -- each Enchanted peg lit: +2 Mult
    { key = "mystic",      rarity = "uncommon", v = { 3 }, needs = "enchanted" },              -- each Enchanted peg lit: +3 Mult
    { key = "essence",     rarity = "rare",   v = { 4 }, needs = "enchanted" },                -- each Enchanted peg lit: +4 Mult
    { key = "eternalessence", rarity = "epic",  v = { 5 }, needs = "enchanted" },                -- each Enchanted peg lit: +5 Mult
    { key = "hammer",      rarity = "common",   v = { 3 }, needs = "enhanced" },              -- each Enhanced peg lit: +3 Mult
    { key = "spanner",     rarity = "uncommon", v = { 6 }, needs = "enhanced" },              -- each Enhanced peg lit: +6 Mult
    { key = "righteous",   rarity = "common", v = { 1.25 }, needs = "enchanted" },             -- each Crusader peg lit: x1.25
    { key = "ignite",      rarity = "uncommon", v = { 1 }, needs = "enchanted" },                -- each Fiery peg lit: Echo(1)
    { key = "gemcutter",   rarity = "epic" },                               -- every enchantment three times as strong
    { key = "nexusgem",      rarity = "legendary", v = { 10, 0.1 }, needs = "enchanted" },         -- each Enchanted peg lit: +10 Mult; +x0.1 per Enchanted peg lit this shot
    { key = "converter",   rarity = "legendary", v = { 0.5 }, needs = "enhanced" },            -- gains +x0.5 each time an enhanced peg is lit; keeps half at a board's end
    { key = "brotherhood", rarity = "uncommon",     v = { 1.25 }, needs = "steel" },         -- each Steel peg on the board: x1.25 on the final Mult
    { key = "shards",      rarity = "uncommon",     v = { 2 }, needs = "glass" },         -- gains +x2 per Glass peg shattered
    { key = "radiant",     rarity = "uncommon",     v = { 1 }, needs = "glasssteel" },            -- each Steel peg hit or Glass peg shattered: Explode(1)
    { key = "vampiric",    rarity = "rare",     v = { 9 }, needs = "enhanced" },            -- (Gyromatic Micro-Adjustor) each Enhanced peg lit: +9 Mult
    { key = "titans",      rarity = "epic",     v = { 14 }, needs = "enhanced" },            -- (Force Reactive Disk) each Enhanced peg lit: +14 Mult
    { key = "writ",        rarity = "uncommon",     v = { 5, 2.5 } },       -- x2.5 while 5 or more Enchanted or enhanced pegs stand
    { key = "windfury",    rarity = "uncommon", v = { 1, 1.5 }, needs = "neutral" },      -- each Neutral peg lit: Echo(1), x1.5 on the final Mult
    { key = "sweeping",    rarity = "uncommon", v = { 1 }, needs = "sharpened" },            -- each Sharpened peg lit: Strike(1)
    { key = "ravager",     rarity = "uncommon", v = { 1, 1.35 }, needs = "sharpened" },      -- each Sharpened peg lit: Echo(1), x1.35 on the final Mult
    { key = "smitehammer", rarity = "uncommon", v = { 1.6 }, needs = "weighted" },           -- each Weighted peg lit: x1.6
    { key = "luckyhat",    rarity = "rare",     v = { 2 }, needs = "lucky" },                -- Lucky pegs' chances twice as high
    { key = "innerfocus",  rarity = "rare",     v = { 2, 1.5 } },                            -- Power Infusion's middle bucket x2, the two beside it x1.5
    -- Proc
    { key = "rumsey",      rarity = "rare",   v = { 15, 17 } },       -- shot start: +15 Mult; board cleared: Proc(17%): spoils
    { key = "windseeker",  rarity = "legendary", v = { 9, 0.3, 25, 3 } },  -- Thunderfury: each shot: Strike(9) on random pegs; +x0.3 per peg Strikes light this shot; each peg the orb hits: Proc(25%): Strike(3)
    { key = "mirrorimage",     rarity = "legendary" },                           -- each uncommon peg hit: Proc: the orb splits
    -- Fading
    { key = "squid",       rarity = "epic" },                         -- shot start: +20 Mult; Fading 4 a board
    { key = "grog",        rarity = "uncommon" },                       -- x2; Fading x0.1 a board
    -- pinball's own: actives, Strike, Explode, the orb
    { key = "blink",       rarity = "uncommon", active = true },            -- the orb jumps a fixed step to the cursor
    { key = "charge",      rarity = "common", active = true },            -- the orb rushes at the cursor
    { key = "phaseshift",  rarity = "rare", active = true },            -- while held, up to 0.5 s the orb passes through pegs, lighting them
    { key = "deathray",    rarity = "epic", active = true },            -- Strike(4) straight below the orb
    { key = "handofrag", rarity = "legendary", active = true },        -- an explosion around the orb
    { key = "lightshield", rarity = "rare" },                           -- each legendary the orb strikes arcs to the 2 nearest pegs
    -- Strike's baselines: as the orb leaves, a random peg Strike(N): c 2 / u 3 / r 5 / e 7
    { key = "hamstring",   rarity = "common",   v = { 2 } },            -- each shot: Strike(2) on random pegs
    { key = "kick",        rarity = "uncommon", v = { 3 } },            -- each shot: Strike(3) on random pegs
    { key = "bladeflurry", rarity = "rare",     v = { 5 } },            -- each shot: Strike(5) on random pegs
    { key = "stormstrike", rarity = "epic",     v = { 7 } },            -- each shot: Strike(7) on random pegs
    { key = "cleave",      rarity = "rare" },                       -- each peg the orb hits after the 3rd: Strike(1), 4 a shot
    { key = "heroicstrike", rarity = "common",   v = { 2 }, needs = "strikes" },        -- each peg a Strike lights: +2 Mult
    { key = "overpower",   rarity = "uncommon", v = { 3 }, needs = "strikes" },         -- each peg a Strike lights: +3 Mult
    { key = "bloodthirst", rarity = "rare",     v = { 5 }, needs = "strikes" },         -- each peg a Strike lights: +5 Mult
    { key = "recklessness", rarity = "epic",    v = { 7 }, needs = "strikes" },         -- each peg a Strike lights: +7 Mult
    { key = "perdition",   rarity = "legendary", v = { 10, 1.15 }, needs = "strikes" }, -- each peg a Strike lights: +10 Mult, x1.15 on the final Mult; Strikes can light legendaries
    { key = "earthshaker", rarity = "common", needs = "strikes" },     -- every Strike lights 1 more peg
    -- Explode's baselines: as the orb leaves, random pegs explode: c 1 every 2nd shot / u 1 each shot /
    -- r 2 each shot / e 3 each shot
    { key = "fireblast",   rarity = "common",   v = { 2, 1 } },         -- every 2nd shot: 1 random peg explodes
    { key = "flameshock",  rarity = "uncommon", v = { 1, 1 } },         -- each shot: 1 random peg explodes
    { key = "bigironbomb",   rarity = "rare",     v = { 1, 2 } },         -- each shot: 2 random pegs explode
    { key = "rainoffire",  rarity = "epic",     v = { 1, 3 } },         -- each shot: 3 random pegs explode
    { key = "shadowflame", rarity = "legendary", v = { 1, 3, 2 } },     -- (Staff of the Shadow Flame) each shot: 3 random pegs Explode(2), their blasts lighting legendaries too
    { key = "livingbomb",  rarity = "common" },                       -- the last peg each shot explodes
    { key = "grenade",     rarity = "common",   v = { 4 }, needs = "explodes" },          -- +4 Mult per explosion this shot
    { key = "hibomb",      rarity = "uncommon", v = { 6 }, needs = "explodes" },          -- +6 Mult per explosion this shot
    { key = "darkironbomb", rarity = "rare",    v = { 9 }, needs = "explodes" },          -- +9 Mult per explosion this shot
    { key = "goblinmine",  rarity = "epic",     v = { 13 }, needs = "explodes" },         -- +13 Mult per explosion this shot
    { key = "firelord",    rarity = "legendary", v = { 18, 1.08 }, needs = "explodes" },  -- +18 Mult per explosion this shot, x1.08 on the final Mult per peg one lights; the first peg the orb hits each shot: Explode(1)
    { key = "finkle",      rarity = "uncommon", needs = "explodes" },    -- every Explode fires 1 more ring
    { key = "dragongun",   rarity = "uncommon",     v = { 100, 1 } },       -- each shot: +100 Base; 1 fewer fresh orb a board
    -- Seals' ladder (paladin seals): each legendary lit (Neutral pegs never count as legendary), a per-peg x
    { key = "sealright",   rarity = "common",   v = { 1.2 } },         -- (Seal of Righteousness)
    { key = "sealtruth",   rarity = "uncommon", v = { 1.25 } },        -- (Seal of the Crusader)
    { key = "seallight",   rarity = "rare",     v = { 1.35 } },        -- (Seal of Light)
    { key = "sealwisdom",  rarity = "epic",     v = { 1.45 } },       -- (Seal of Wisdom)
    { key = "judgement",   rarity = "legendary", v = { 1.55, 1.3 } }, -- (Judgement Crown) each legendary lit x1.55, each rare or epic peg x1.3
    -- Bridges: each pays only when two schools work in the same shot
    { key = "echoblast",   rarity = "epic",     v = { 4 } },          -- (Blackhand's Breadth) a peg that Echoes explodes, 4 a shot
    { key = "runeecho",    rarity = "rare",     v = { 1 } },          -- (Shadowfang) Enchanted pegs Echo(1)
    { key = "strikeforms", rarity = "epic",     v = { 0.75 } },       -- (Crul'shorukh) +x0.75 per Strike-lit peg, up to legendaries standing
    { key = "strikeblast", rarity = "rare",     v = { 0.4 } },        -- (Arcanite Dragonling) +x0.4 per explosion, if a Strike lit a peg
    { key = "echogrowth",  rarity = "uncommon", v = { 10 } },         -- (Nature's Swiftness) Growth gains +1 more per 10 Echoes last board
    { key = "sealrune",    rarity = "uncommon" },                         -- (Libram of Fervor) an Enchanted legendary counts again, at half strength, for Seals
    { key = "spread",      rarity = "epic",     v = { 7 } },          -- (Argent Dawn Commission) +7 Mult per school held
    { key = "goblinbumpers",    rarity = "common", v = { 60 } },          -- bumpers in the bottom corners kick the orb back up: +60 Base a hit
    -- loose finds for the thin schools
    { key = "jumpercables", rarity = "common", v = { 50, 1 } },         -- (Goblin Jumper Cables) the first orb lost each board: Proc(50%) +1 orb
    { key = "shieldblock",  rarity = "common", v = { 70 } },            -- (Shield Block) each shot while a legendary stands: +70 Base
    { key = "aimedshot",    rarity = "common", v = { 30 } },            -- (Aimed Shot) shot end: +30 Base per shape made
    -- Consumables: Fading finds (Game.FADE)
    { key = "giants",       rarity = "common" },                        -- (Elixir of Giants) each shot +80 Base; Fading 20 a board
    { key = "firewater",    rarity = "uncommon" },                      -- (Winterfall Firewater) shot start +6 Mult; Fading 1 a board
    { key = "titanflask",   rarity = "legendary" },                     -- (Flask of the Titans) x4; Fading x1 a board
    -- Holy: Power Infusion's ladder, each rung adding to the one below, and Holy Wrath
    { key = "innerfire",    rarity = "common",   v = { 100 } },                 -- during Power Infusion each peg lit: +100 Base more
    { key = "holynova",     rarity = "uncommon", v = { 100, 4 } },              -- ...and +4 Mult
    { key = "powerinfusion", rarity = "rare",    v = { 100, 4, 2 }, kind = "x" }, -- ...and the shot that starts it x2
    { key = "holywrath",    rarity = "epic" },                                  -- at Power Infusion every peg still standing lights
    -- rule-changing legendaries for Forms and Marksmanship
    { key = "immovable",    rarity = "legendary" },                     -- (The Immovable Object) Forms count legendaries lit this shot as standing
    { key = "stinger",      rarity = "legendary" },                     -- (Huhuran's Stinger) every shot shape made counts twice
}
for _, b in ipairs(Game.BUFFS) do b.max = 1 end
-- Schools: the families a buff belongs to, shown on its card. The ladders are each school's
-- plain baselines, one a rarity, lowest first: holding one, a higher one offered is an
-- Upgrade, taking the lower one's place (no slot, nothing sold), and the lower ones are
-- no longer offered.
Game.LADDERS = {
    { school = "weapon", "rougharrow", "jaggedarrow", "doomshot", "lamina", "rhokdelar" },
    { school = "armour", "runeward", "greatermight", "trueshot", "warchief", "ashkandi" },
    { school = "spell", "bloodfury", "combustion", "bestialwrath", "herocharm", "eyecthun" },
    { school = "enchanting", "copperrod", "lessermagic", "greatermagic", "silverrod", "dominance" },
    { school = "enchanting", "astral", "mystic", "essence", "eternalessence", "nexusgem" },
    { school = "tradegoods", "hammer", "spanner", "vampiric", "titans", "converter" },
    { school = "marksmanship", "arcaneshot", "concussive", "hawk", "rapidfire", "ashjrethul" },
    { school = "strike", "hamstring", "kick", "bladeflurry", "stormstrike", "windseeker" },
    { school = "explode", "fireblast", "flameshock", "bigironbomb", "rainoffire", "shadowflame" },
    { school = "goblin", "runecloth", "bag", "bottomless", "onyxiabag" },
    { school = "holy", "innerfire", "holynova", "powerinfusion" },
    { school = "goblin", "bauble", "manapotion", "superiormana", "roughstone" },
    { school = "worldbuffs", "orders", "mortal", "amethyst", "manywhelps", "headnefarian" },
    { school = "extraattacks", "justice", "flurryaxe", "thrashblade", "demolisher", "maladath" },
    { school = "strike", "heroicstrike", "overpower", "bloodthirst", "recklessness", "perdition" },
    { school = "explode", "grenade", "hibomb", "darkironbomb", "goblinmine", "firelord" },
    { school = "forms", "defensivestance", "bluedragon", "moonkin", "baron", "serrar" },
    { school = "growth", "rejuv", "regrowth", "tranquility", "wild", "nordrassil" },
    { school = "enchanting", "quintessence", "gemcutter" },
    { school = "spell", "sealright", "sealtruth", "seallight", "sealwisdom", "judgement" },
}
-- The wanted shape's ladder and the in-play orbs' ladder (each rung counts more pegs as it rises)
Game.WANTED = { "orders", "mortal", "amethyst", "manywhelps", "headnefarian" }
Game.ORB_RUNGS = { "bauble", "manapotion", "superiormana", "roughstone" }
-- Growth's ladder: each rung pays the Growth tally out one more way; an Upgrade keeps the tally
Game.GROWTH = { "rejuv", "regrowth", "tranquility", "wild", "nordrassil" }
-- the buffs with a Growth tally (Growth's ladder and Ancient Petrified Leaf), the tally each starts
-- at when taken fresh, and how much it rises each shot (1 unless listed)
Game.GROWERS = { "rejuv", "regrowth", "tranquility", "wild", "nordrassil", "petrifiedleaf" }
Game.GROWTH_HEAD_START = 30
Game.GROWTH_BASE = 1          -- Growth's ladder: Base on each peg lit for each step of Growth
Game.GROWTH_OF = {}
for _, k in ipairs(Game.GROWERS) do Game.GROWTH_OF[k] = true end
Game.GROWTH_RATE = { wild = 4, nordrassil = 4 }     -- the index in v of the buff's own rate
Game.SCHOOL, Game.LADDER_OF = {}, {}
for _, l in ipairs(Game.LADDERS) do
    for i, key in ipairs(l) do Game.SCHOOL[key] = l.school; Game.LADDER_OF[key] = { l, i } end
end
for school, keys in pairs({
    enchanting = { "stone", "holofield", "showcase", "arcaniterod", "righteous", "ignite" },
    tradegoods = { "dust", "sharpstone", "crystalvial", "thoriumbar", "rabbit",
        "bomb", "alchemist", "atieshstaff", "brotherhood", "shards", "radiant",
        "writ", "windfury", "sweeping", "weightstone", "ravager", "smitehammer", "luckyhat" },
    -- the folded families: gems and arrows are weapons and armour
    weapon = { "arrow" },
    armour = { "huge", "frenzy", "sapphire", "shadowgem", "ashbringer" },
    spell = { "mark", "hakkar", "innerfocus", "mirrorimage" },
    extraattacks = { "deepwounds" },
    strike = { "cleave", "lightshield", "earthshaker", "deathray" },
    explode = { "livingbomb", "finkle", "handofrag" },
    goblin = { "scarablord", "drainsoul", "dragongun", "goblinbumpers", "shield", "jumpercables" },
    forms = { "shieldblock", "immovable" },
    marksmanship = { "aimedshot", "stinger" },
    consumables = { "squid", "grog", "rumsey", "giants", "firewater", "titanflask" },
    holy = { "holywrath" },
    growth = { "petrifiedleaf" },
    active = { "blink", "phaseshift", "charge" },
}) do
    for _, key in ipairs(keys) do Game.SCHOOL[key] = school end
end
-- Bridges: buffs that pay when two schools work together. Listed under the first school;
-- offered rarely until a buff of either school is held, most once both are.
Game.BRIDGES = {
    echoblast = { "extraattacks", "explode" }, runeecho = { "enchanting", "extraattacks" },
    strikeforms = { "strike", "forms" }, strikeblast = { "strike", "explode" },
    echogrowth = { "extraattacks", "growth" }, sealrune = { "spell", "enchanting" },
}
for key, pair in pairs(Game.BRIDGES) do Game.SCHOOL[key] = pair[1] end
-- The buffs whose text uses each keyword: what a meta bends, and what it waits for
-- (a meta is only offered while one of these is held). desctest checks these lists
-- against the text.
Game.KEYWORDS = {
    strike = { "hamstring", "kick", "bladeflurry", "stormstrike", "deathray", "cleave", "heroicstrike", "overpower", "bloodthirst", "recklessness", "perdition", "lightshield", "sweeping", "windseeker", "strikeforms", "strikeblast", "earthshaker" },
    explode = { "fireblast", "flameshock", "bigironbomb", "rainoffire", "shadowflame", "bomb", "livingbomb", "handofrag", "grenade", "hibomb", "darkironbomb", "goblinmine", "firelord", "radiant", "echoblast", "strikeblast", "finkle" },
    active = { "blink", "charge", "deathray", "handofrag", "phaseshift" },
    proc = { "hakkar", "drainsoul", "rumsey", "windseeker", "mirrorimage", "crystalvial", "rabbit", "shards", "radiant", "luckyhat", "jumpercables" },
    fading = { "squid", "grog", "giants", "firewater", "titanflask" },
    echo = { "maladath", "thrashblade", "flurryaxe", "justice", "demolisher", "windfury", "ignite", "echoblast", "runeecho", "echogrowth", "ravager" },
    growth = { "rejuv", "regrowth", "tranquility", "wild", "nordrassil", "petrifiedleaf", "echogrowth" },
}
-- What a payoff waits for: it is only offered once one of these buffs is held, or the bag
-- holds one of these enhanced pegs (`bag = true`: any). A `needs` naming a keyword instead
-- waits for any buff in that keyword's list.
Game.NEEDS = {
    strikes = { "hamstring", "kick", "bladeflurry", "stormstrike", "windseeker", "deathray", "cleave", "lightshield", "sweeping" },
    explodes = { "fireblast", "flameshock", "bigironbomb", "rainoffire", "shadowflame", "livingbomb", "handofrag", "bomb", "radiant", "echoblast", bag = { "bomb" } },
    enchanted = { "copperrod", "lessermagic", "greatermagic", "silverrod", "dominance", "stone", "holofield", "showcase", "arcaniterod" },
    enhanced = { "dust", "sharpstone", "weightstone", "crystalvial", "thoriumbar", "rabbit", "bomb", "alchemist", bag = true },
    steel = { "thoriumbar", "alchemist", bag = { "steel" } },
    glass = { "crystalvial", "alchemist", bag = { "glass" } },
    glasssteel = { "crystalvial", "thoriumbar", "alchemist", bag = { "glass", "steel" } },
    neutral = { "dust", "alchemist", bag = { "neutral" } },
    sharpened = { "sharpstone", "alchemist", bag = { "sharpened" } },
    weighted = { "weightstone", "alchemist", bag = { "weighted" } },
    lucky = { "rabbit", "alchemist", bag = { "lucky" } },
}
-- Buffs that work on a family their names don't show (Libram of Fervor on the Seals, Huhuran's
-- Stinger on the shape buffs...): hovering one lights up the others of its family held
Game.LINK_GROUPS = {
    { "sealright", "sealtruth", "seallight", "sealwisdom", "judgement", "sealrune" },
    { "defensivestance", "bluedragon", "moonkin", "baron", "serrar", "shieldblock", "immovable" },
    { "arcaneshot", "concussive", "hawk", "rapidfire", "ashjrethul", "aimedshot", "stinger" },
}
Game.LINKED = {}
for _, group in ipairs(Game.LINK_GROUPS) do
    for _, a in ipairs(group) do
        Game.LINKED[a] = Game.LINKED[a] or {}
        for _, b in ipairs(group) do if a ~= b then Game.LINKED[a][b] = true end end
    end
end
Game.MAX_BOARDS = 15            -- a run is this many boards; clear the last and it is won
Game.SCORE_CAP = 1e300          -- nothing scores past this: a double's top is not far above it
-- A score or Mult as a usable number: a NaN counts for nothing, the rest stops at the cap.
function Game.Finite(n)
    if n ~= n then return 0 end
    if n > Game.SCORE_CAP then return Game.SCORE_CAP end
    if n < -Game.SCORE_CAP then return -Game.SCORE_CAP end
    return n
end
Game.BUFF_CHOICES = 3
-- How often each rarity is offered: a buff's rarity is rolled first (by these weights), then one
-- of that rarity's buffs at random. Board 1 uses the first set, the last board the second, and
-- the boards between slide from one to the other: the rarer, the less often, less so deeper in.
local RARITY_ORDER = { "common", "uncommon", "rare", "epic", "legendary" }
Game.RARITY_WEIGHT = {
    { common = 58, uncommon = 28, rare = 10, epic = 3.5, legendary = 0.5 },  -- the first board
    { common = 25, uncommon = 28, rare = 24, epic = 15, legendary = 8 },     -- the last board
}
Game.RARITY_CURVE = 1.5        -- the climb between them bends late: early boards stay plainer
Game.BUFF_SLOTS = 6            -- buffs a run can hold; when full, a new one takes the place of one held
Game.SLOT_COSTS = { 5, 10, 15, 20 }  -- orbs paid, in turn, for each extra buff slot
Game.BUFF_CHOICES_MAX = Game.BUFF_CHOICES
Game.REROLL_COSTS = { 2, 4, 8 }   -- orbs for each paid reroll of a board's offer
Game.REROLLS = 1              -- rerolls a run has
-- for each ladder held, the chance an offer holds its next rung up, by that rung's rarity:
-- holding the epic only barely nudges its legendary
Game.UPGRADE_CHANCE = { uncommon = 0.3, rare = 0.3, epic = 0.2, legendary = 0.03 }
Game.COLD_RUNG = 0.6          -- a rung with no lower one held is offered this much as often, per step up
-- Selling: what a buff fetches, in orbs, by rarity
Game.SELL = { common = 1, uncommon = 2, rare = 3, epic = 4, legendary = 6 }
-- How often a random enchantment is each kind (pegs only; buffs are never Enchanted)
Game.BUFF_ENCHANT = { { "crusader", 0.04 }, { "fiery", 0.03 }, { "mongoose", 0.01 } }

-- Shot shapes: plain facts about a shot (a shot may be several at once)
Game.SHAPES = { "legendary", "wall", "big", "epic", "catch" }
Game.BIG_SHOT = 10            -- a Big shot lights this many pegs

-- Enchanted pegs: Crusader +Base, Fiery +Mult, Mongoose x
Game.ENCHANTS = { "crusader", "fiery", "mongoose" }
Game.CRUSADER, Game.FIERY, Game.MONGOOSE = 50, 10, 1.5
Game.JEWELCRAFTING = 3        -- Large Brilliant Shard: every enchantment this many times as strong (Mongoose's x part)
-- Enhanced pegs: a second layer a peg can have beside its enchantment (peg.mod)
Game.ENHANCEMENTS = { "neutral", "sharpened", "weighted", "glass", "steel", "lucky", "bomb" }
Game.SHARPENED = 60           -- +Base when lit
Game.WEIGHTED = 4             -- +Mult when lit
Game.GLASS_X, Game.GLASS_BREAK = 2.5, 0.15      -- x when lit; the chance it shatters instead
Game.STEEL_X = 0.3            -- +x at the shot's end for each one standing (they add, like buff x's)
Game.LUCKY_MULT, Game.LUCKY_MULT_P = 25, 0.2   -- when lit: Proc for +Mult...
Game.LUCKY_ORBS, Game.LUCKY_ORBS_P = 2, 0.08   -- ...and Proc for orbs
-- which pegs each enhancement may go on: Neutral and Bomb only on plain (uncommon) pegs
Game.ENHANCE_PLAIN = { neutral = true, bomb = true }
-- ...and Steel never on a legendary (it pays for a peg left standing, which a legendary never is)
Game.ENHANCE_NOT_LEGENDARY = { steel = true }
-- ...and Steel only on uncommon and epic pegs (never rare)
Game.ENHANCE_ONLY_KINDS = { steel = { blue = true, purple = true } }
-- may this peg take enhancement `kind`?
function Game.CanEnhance(peg, kind)
    if peg.lit or peg.gone or peg.mod then return false end
    local only = Game.ENHANCE_ONLY_KINDS[kind]
    if only then return only[peg.kind] == true end
    if peg.kind == "purple" then return false end
    if Game.ENHANCE_NOT_LEGENDARY[kind] and peg.kind == "orange" then return false end
    return not Game.ENHANCE_PLAIN[kind] or peg.kind == "blue"
end
-- The bag: the enhanced pegs a run owns, dealt onto every board; at most this many
Game.BAG_MAX = 18
-- The peg shop beside the buff offer: { enhancement, pegs, tier }; the tier sets the ware's
-- price in orbs and how often it is on the shelf (the same on every board)
Game.SHOP = {
    { "sharpened", 2, "common" }, { "weighted", 3, "common" }, { "bomb", 2, "common" },
    { "lucky", 2, "uncommon" }, { "steel", 1, "uncommon" },
    { "glass", 1, "rare" }, { "neutral", 1, "rare" },
}
Game.SHOP_TIERS = { common = { cost = 2, weight = 3 }, uncommon = { cost = 4, weight = 2 }, rare = { cost = 6, weight = 1 } }
Game.SHOP_SLOTS = 3

-- orbs
Game.SHIELD_ORBS = 1          -- Drillborer Disk: orbs back when the orb bounces
-- aim and flight
Game.FLARE = 3                -- Flare: legendaries left for the whole path to show
-- Goblin Bumpers: a pop-bumper in each bottom corner, its centre this far in from the side wall
-- and up from the field's foot, this round; it kicks the orb off harder than it came in (never
-- slower than KICK_MIN), all scaled with the field
Game.BUMPER_IN, Game.BUMPER_UP, Game.BUMPER_R = 34, 45.25, 16.25
Game.BUMPER_BOUNCE, Game.BUMPER_KICK_MIN = 1.15, 300
-- actives
Game.BLINK_DIST = 110         -- Blink: how far the orb jumps toward the cursor
Game.CHARGE_SPEED = 520       -- Charge: the orb's speed toward the cursor
Game.PHASE_TIME = 0.5         -- Phase Shift: most seconds the orb passes through pegs, while the button is held (longer while still inside one)
Game.DEATH_RAY_W = 16         -- Gnomish Death Ray: half the beam's width
Game.DEATH_RAY_N = 4          -- ...Strike(N): the first pegs below the orb it lights
Game.ARCANE_R = 55            -- Sulfuras: its reach
-- Strike and Explode
Game.BOMB_R = 55              -- a Bomb peg's blast
Game.LIVING_BOMB_R = 40       -- Living Bomb: the blast's reach
Game.THUNDERFURY = 2          -- Lightning Shield: pegs each legendary arcs to
Game.THUNDERFURY_REACH = 0.5  -- ...and Strike reaches this much further while held
Game.CONVERTER_KEEP = 0.5     -- Titanic Leggings: the share of its x kept when a board ends
Game.CHAIN_REACH = 150        -- the furthest a leap of lightning or plague goes
Game.CLEAVE_AFTER, Game.CLEAVE_N, Game.CLEAVE_MAX = 3, 1, 4   -- Riposte: Strike(N) from each peg the orb hits after this many lit, up to this many a shot
Game.SCHOOL_BLAST_R = 40        -- the Explode baselines: each blast's reach
Game.DETONATE_BASE = 60       -- Inferno: Base each detonation adds
Game.IRONFOE, Game.IRONFOE_MAX = 0.08, 2       -- Warblade of the Hakkari: the chance an uncommon peg splits the orb, and splits a shot
-- Fading: { start, worn off each time, when } (gone at 0; Gordok Green Grog at x1)
Game.FADE = {
    squid = { 20, 4, "board" },   -- Flask of Supreme Power: Mult
    grog = { 2, 0.1, "board" },   -- Gordok Green Grog: x
    giants = { 80, 20, "board" }, -- Elixir of Giants: Base each shot
    firewater = { 6, 1, "board" }, -- Winterfall Firewater: Mult
    titanflask = { 4, 1, "board" }, -- Flask of the Titans: x
}
Game.FADE_FLOOR = { grog = 1, titanflask = 1 }  -- a Fading x is gone at x1, not 0
-- legendary metas
Game.EARTHSHAKER = 1          -- Lightning Reflexes: more pegs each Strike lights
Game.FINKLE = 1               -- The Big One: more rings each Explode fires
-- keyword counts: the number in a buff's Explode(N), Strike(N)
Game.LIVING_N = 1             -- Explode: blast rings (each one wider than the last)
Game.RING_GROWTH = 0.5        -- each further Explode ring reaches this much further

local BUFF_BY_KEY = {}
for _, b in ipairs(Game.BUFFS) do BUFF_BY_KEY[b.key] = b end
Game.BUFF_BY_KEY = BUFF_BY_KEY
-- A buff's `i`th number.
local function V(key, i) return BUFF_BY_KEY[key].v[i or 1] end
Game.V = V

-- How many different buffs a run can hold (orbs buy more), and how many it does.
function Game:BuffSlots()
    return Game.BUFF_SLOTS + (self.slotBuys or 0)
end

-- What the next extra slot costs in orbs, or nil when they are all bought.
function Game:SlotCost()
    return Game.SLOT_COSTS[(self.slotBuys or 0) + 1]
end

-- Pay orbs for one more slot (always leaving at least one orb).
function Game:BuySlot()
    local cost = self:SlotCost()
    if self.state ~= "BUFF" or not cost or self.orbs <= cost then return false end
    self.orbs = self.orbs - cost
    self.slotBuys = (self.slotBuys or 0) + 1
    self:Emit("slot", { slots = self:BuffSlots() })
    return true
end

-- Taking `key` with every slot full means giving up a buff held (an Upgrade takes its own place).
function Game:NeedsReplace(key)
    return self:Rank(key) == 0 and not self:UpgradeOf(key) and self:BuffsHeld() >= self:BuffSlots()
end

-- The lower buff on `key`'s ladder held now, that taking `key` would upgrade.
function Game:UpgradeOf(key)
    local at = Game.LADDER_OF[key]
    if not at then return nil end
    for i = at[2] - 1, 1, -1 do
        if self:Rank(at[1][i]) > 0 then return at[1][i] end
    end
end

-- The wanted shape's rung held, if any.
function Game:WantedKey()
    for _, key in ipairs(Game.WANTED) do if self:Rank(key) > 0 then return key end end
end

-- Whether the shot under way makes a wanted shape (Head of Nefarian: any of three).
function Game:MadeWanted()
    return (self.orderShape and self:Shape(self.orderShape)) or (self.orderShape2 and self:Shape(self.orderShape2))
        or (self.orderShape3 and self:Shape(self.orderShape3)) or false
end

-- The in-play orbs' rung held, if it is rung `min` or higher (1 a catch, 2 the epic peg, 3 rare pegs).
function Game:OrbRung(min)
    for i = #Game.ORB_RUNGS, min, -1 do
        if self:Rank(Game.ORB_RUNGS[i]) > 0 then return Game.ORB_RUNGS[i] end
    end
end

-- Whether `key`'s own ladder already has it or a higher one held.
function Game:LadderHeld(key)
    local at = Game.LADDER_OF[key]
    if not at then return false end
    for i = at[2], #at[1] do
        if self:Rank(at[1][i]) > 0 then return true end
    end
    return false
end

function Game:BuffsHeld()
    local n = 0
    for _, b in ipairs(Game.BUFFS) do
        if self:Rank(b.key) > 0 then n = n + 1 end
    end
    return n
end

-- Whether buff `b` may be offered now: not held, not sold earlier in the run, what it
-- `needs` held, an `upgradeOnly` one only as an Upgrade, a `spoiled` buff only once Rumsey
-- Rum has spoiled.
function Game:Offerable(b)
    if self:Rank(b.key) >= b.max then return false end
    if self:LadderHeld(b.key) then return false end
    if self.soldKeys and self.soldKeys[b.key] then return false end
    if b.spoiled and not self.rumSpoiled then return false end
    if b.upgradeOnly and not self:UpgradeOf(b.key) then return false end
    if b.needs then return self:HasNeed(b.needs) end
    return true
end

-- Whether what `need` (a Game.NEEDS entry, or a keyword) waits for is held.
function Game:HasNeed(need)
    local n = Game.NEEDS[need] or Game.KEYWORDS[need] or {}
    for _, key in ipairs(n) do
        if self:Rank(key) > 0 then return true end
    end
    local bag = self.bag or {}
    if n.bag == true then return next(bag) ~= nil and self:BagSize() > 0 end
    for _, kind in ipairs(n.bag or {}) do
        if (bag[kind] or 0) > 0 then return true end
    end
    return false
end

-- The next rung up of each ladder held that is still open to take (the lowest one above
-- the highest held).
function Game:NextRungs()
    local out = {}
    for _, l in ipairs(Game.LADDERS) do
        local top
        for i = #l, 1, -1 do
            if self:Rank(l[i]) > 0 then top = i; break end
        end
        if top then
            for i = top + 1, #l do
                local b = BUFF_BY_KEY[l[i]]
                if b and self:Offerable(b) then out[#out + 1] = b.key; break end
            end
        end
    end
    return out
end

-- How often `b` is offered beside the others of its rarity: a ladder's higher rungs come
-- less often while none of the rungs below them is held.
function Game:OfferWeight(b)
    local pair = Game.BRIDGES[b.key]
    if pair then
        local held = (self:HoldsSchool(pair[1]) and 1 or 0) + (self:HoldsSchool(pair[2]) and 1 or 0)
        return Game.COLD_RUNG ^ (2 - held)
    end
    local at = Game.LADDER_OF[b.key]
    if not at or at[2] == 1 or self:UpgradeOf(b.key) then return 1 end
    return Game.COLD_RUNG ^ (at[2] - 1)
end

-- Whether a buff of `school` is held (a bridge counts for neither of its schools).
function Game:HoldsSchool(school)
    for key in pairs(self.buffs or {}) do
        if Game.SCHOOL[key] == school and not Game.BRIDGES[key] and self:Rank(key) > 0 then return true end
    end
    return false
end
-- The schools held, each counted once.
function Game:SchoolsHeld()
    local seen, n = {}, 0
    for key in pairs(self.buffs or {}) do
        local s = Game.SCHOOL[key]
        if s and not Game.BRIDGES[key] and not seen[s] and self:Rank(key) > 0 then seen[s] = true; n = n + 1 end
    end
    return n
end

-- Whether `key`'s ladder was already upgraded at this shop (once a ladder a visit).
function Game:UpgradedHere(key)
    local at = self.shopUpgraded and Game.LADDER_OF[key]
    return at and self.shopUpgraded[at[1][1]] or false
end

-- Three buffs still open to take: a rarity rolled by its weight, then one of its
-- buffs; often the next rung of a ladder held (`noRung`: not this time, as after an
-- Upgrade).
function Game:BuffChoices(exclude, noRung)
    local pool = {}
    for _, b in ipairs(Game.BUFFS) do
        if self:Offerable(b) and not (exclude and exclude[b.key]) and not (noRung and self:UpgradeOf(b.key))
            and not self:UpgradedHere(b.key) then
            pool[#pool + 1] = b
        end
    end
    local picks = {}
    -- one rung of a ladder per offer: once one is picked, its ladder's others leave the pool
    local function dropLadder(key)
        local at = Game.LADDER_OF[key]
        if not at then return end
        for i = #pool, 1, -1 do
            local o = Game.LADDER_OF[pool[i].key]
            if o and o[1] == at[1] then table.remove(pool, i) end
        end
    end
    local want = Game.BUFF_CHOICES
    -- the next rung up: each ladder held adds its chance
    if not noRung then
        local rungs, chances, miss, sum = {}, {}, 1, 0
        for _, key in ipairs(self:NextRungs()) do
            if not (exclude and exclude[key]) and not self:UpgradedHere(key) then
                local p = Game.UPGRADE_CHANCE[BUFF_BY_KEY[key].rarity] or 0.3
                rungs[#rungs + 1], chances[#rungs] = key, p
                miss, sum = miss * (1 - p), sum + p
            end
        end
        if #rungs > 0 and self.random() < 1 - miss then
            local roll, at = self.random() * sum, #rungs
            for i, p in ipairs(chances) do
                if roll < p then at = i; break end
                roll = roll - p
            end
            local key = rungs[at]
            for i, b in ipairs(pool) do
                if b.key == key then picks[#picks + 1] = table.remove(pool, i).key; break end
            end
            dropLadder(key)
        end
    end
    local t = math.max(0, math.min(1, ((self.level or 1) - 1) / (Game.MAX_BOARDS - 1))) ^ Game.RARITY_CURVE
    local rarityW, count = {}, {}
    for _, r in ipairs(RARITY_ORDER) do
        local lo, hi = Game.RARITY_WEIGHT[1][r] or 1, Game.RARITY_WEIGHT[2][r] or 1
        rarityW[r] = lo + (hi - lo) * t
    end
    while #picks < want and #pool > 0 do
        -- a rarity's share is its weight, split among its buffs still to offer; a cold
        -- higher rung keeps only part of its split, so its rarity comes up less often too
        for r in pairs(count) do count[r] = 0 end
        for _, b in ipairs(pool) do count[b.rarity] = (count[b.rarity] or 0) + 1 end
        local total, ws = 0, {}
        for i, b in ipairs(pool) do
            ws[i] = (rarityW[b.rarity] or 1) / count[b.rarity] * self:OfferWeight(b)
            total = total + ws[i]
        end
        local roll, at = self.random() * total, #pool
        for i, w in ipairs(ws) do
            if roll < w then at = i; break end
            roll = roll - w
        end
        picks[#picks + 1] = table.remove(pool, at).key
        dropLadder(picks[#picks])
    end
    -- the upgrade, if any, is not always first
    for i = #picks, 2, -1 do
        local j = math.floor(self.random() * i) + 1
        picks[i], picks[j] = picks[j], picks[i]
    end
    return picks
end

-- The bucket's width.
function Game:BucketWidth()
    return math.floor(math.max(24, Game.BUCKET_W) * Game.SCALE + 0.5)     -- the bucket grows with the field
end

-- Take `key`; `drop` is the buff held that it replaces, needed when every slot is full.
function Game:ChooseBuff(key, drop)
    if self.state ~= "BUFF" then return false end
    local offered = false
    for _, k in ipairs(self.offer or {}) do if k == key then offered = true end end
    if not offered then return false end
    local order = self:Order()
    local at
    local up = self:UpgradeOf(key)
    if up then
        self.shopUpgraded = self.shopUpgraded or {}
        self.shopUpgraded[Game.LADDER_OF[key][1][1]] = true
        -- an Upgrade: in the lower one's place, which leaves without selling
        for i, k in ipairs(order) do if k == up then at = i end end
        local grown = self.grow[up]
        self:RemoveBuff(up)
        self.grow[key] = grown      -- Growth: the higher one carries on from what the lower one grew
        -- and its tooltip tallies (score added, orbs given, pegs made, procs) carry on too
        for _, name in ipairs({ "credit", "soldCredit", "orbCredit", "pegCredit", "procCredit" }) do
            local c = self[name]
            if c and c[up] then
                c[key] = (c[key] or 0) + c[up]
                c[up] = nil
            end
        end
    elseif self:NeedsReplace(key) then
        if not drop or self:Rank(drop) == 0 then return false end
        -- a buff that replaces another takes its place in the order, and the one dropped sells
        for i, k in ipairs(order) do if k == drop then at = i end end
        self:SellOff(drop)
    end
    local isNew = (self.buffs[key] or 0) == 0
    self.buffs[key] = (self.buffs[key] or 0) + 1
    if isNew then self:MakerTaken(key) end
    if isNew and not up then self:GrowthHeadStart(key) end
    if self.fade then self.fade[key] = nil end   -- a Fading buff taken again starts fresh
    if isNew then
        if at then order[at] = key else order[#order + 1] = key end
    end
    self.buffOrder = order
    self.bucketW = self:BucketWidth()
    self:Emit("buff", { key = key, dropped = drop or up, upgraded = up })
    -- an Upgrade is a bonus: three fresh buffs to pick from, none of those just shown
    if up then
        local shown = {}
        for _, k in ipairs(self.offer or {}) do shown[k] = true end
        local offer = self:BuffChoices(shown, true)
        if #offer > 0 then
            self.offer, self.upgraded = offer, up
            self:Emit("buffs", { choices = offer, level = self.level, reroll = true, upgraded = up })
            return true
        end
    end
    self.offer, self.shop, self.upgraded, self.shopUpgraded = nil, nil, nil, nil
    self:NextBoard()
    return true
end

-- A Trade Goods maker just taken: a few of its pegs into the bag at once.
function Game:MakerTaken(key)
    if key == "alchemist" then self:AlchemistBag(V("alchemist", 2)); return end
    for _, m in ipairs(Game.MAKERS) do
        if m[1] == key then self:AddToBag(m[2], V(key, 2), key) end
    end
end

-- Philosopher's Stone: `n` random enhanced pegs into the bag.
function Game:AlchemistBag(n)
    for _ = 1, n do
        self:AddToBag(Game.ENHANCEMENTS[math.floor(self.random() * #Game.ENHANCEMENTS) + 1], 1, "alchemist")
    end
end

-- A buff leaves the run (sold, replaced or worn off): everything it kept goes too.
function Game:RemoveBuff(key)
    self.buffs[key] = nil
    self.sellBonus[key], self.grow[key] = nil, nil
    if self.fade then self.fade[key] = nil end
end

-- the buffs whose tooltip keeps an orb tally
Game.ORB_GIVERS = {}
for _, k in ipairs({ "bauble", "manapotion", "superiormana", "drainsoul", "roughstone", "shield", "orders", "mortal", "amethyst", "manywhelps", "runecloth", "bag", "bottomless", "onyxiabag", "jumpercables" }) do Game.ORB_GIVERS[k] = true end

-- the buffs whose tooltip counts the pegs they have enchanted, or enhanced/bagged
Game.PEG_GIVERS = {}
for _, k in ipairs({ "copperrod", "lessermagic", "greatermagic", "silverrod", "dominance", "stone", "arcaniterod" }) do Game.PEG_GIVERS[k] = "enchant" end
for _, k in ipairs({ "dust", "sharpstone", "weightstone", "crystalvial", "thoriumbar", "rabbit", "bomb", "alchemist", "atieshstaff" }) do Game.PEG_GIVERS[k] = "enhance" end

-- Pegs a buff has enchanted or enhanced, kept against it for its tooltip.
function Game:CreditPegs(key, n)
    if not key or not Game.PEG_GIVERS[key] or n <= 0 then return end
    local c = self.pegCredit
    if not c then c = {}; self.pegCredit = c end
    c[key] = (c[key] or 0) + n
    self:CreditProc(key)
end

-- the buffs whose tooltip counts their procs, having no score, orbs or pegs to tally
Game.PROC_COUNTED = { mirrorimage = true, windseeker = true, rumsey = true }

-- A buff went off (scored, gave orbs, made pegs), counted for the end of the run.
function Game:CreditProc(key)
    local c = self.procCredit
    if not c then c = {}; self.procCredit = c end
    c[key] = (c[key] or 0) + 1
end

-- Orbs a buff gives, kept against it for its tooltip (`capped` to the orb limit).
function Game:GiveOrbs(key, n, capped)
    self.orbs = self.orbs + n
    if capped and self.orbs > Game.MAX_ORBS then self.orbs = Game.MAX_ORBS end
    local c = self.orbCredit
    if not c then c = {}; self.orbCredit = c end
    c[key] = (c[key] or 0) + n
    self:CreditProc(key)
end

-- What buff `key` sells for, in orbs.
function Game:SellValue(key)
    local b = BUFF_BY_KEY[key]
    if not b then return 0 end
    return (Game.SELL[b.rarity] or 0) + (self.sellBonus[key] or 0)
end

-- Sell a buff held for orbs: only while choosing a buff (the shop/pick phase), never mid board.
function Game:SellBuff(key)
    if self.state ~= "BUFF" then return false end
    if self:Rank(key) == 0 then return false end
    self:SellOff(key)
    return true
end

-- The sale itself: from the bar, or a held buff making way for a new one.
function Game:SellOff(key)
    local value = self:SellValue(key)
    self:RemoveBuff(key)
    self.orbs = math.min(Game.MAX_ORBS, self.orbs + value)
    self.runSold = (self.runSold or 0) + 1
    self.soldKeys = self.soldKeys or {}
    self.soldKeys[key] = true                      -- a sold buff is not offered again this run
    self:Emit("sold", { key = key, orbs = value })
end

-- What the next reroll costs in orbs once the free ones are used (nil: none left this board).
function Game:RerollCost()
    return Game.REROLL_COSTS[(self.orbRerolls or 0) + 1]
end

-- Three fresh buffs instead: a free reroll if one is left, else orbs (a few a board).
function Game:Reroll()
    if self.state ~= "BUFF" then return false end
    if (self.rerolls or 0) > 0 then
        self.rerolls = self.rerolls - 1
    else
        -- no free ones left: pay orbs (always leaving at least one), dearer each time this board
        local cost = self:RerollCost()
        if not cost or self.orbs <= cost then return false end
        self.orbs = self.orbs - cost
        self.orbRerolls = (self.orbRerolls or 0) + 1
    end
    self.runRerolls = (self.runRerolls or 0) + 1      -- Ace of Elementals
    self.offer = self:BuffChoices()
    self.shop = self:ShopChoices()
    self:Emit("buffs", { choices = self.offer, level = self.level, reroll = true })
    return true
end

-- The bag: how many enhanced pegs it holds in all.
function Game:BagSize()
    local n = 0
    for _, c in pairs(self.bag) do n = n + c end
    return n
end

-- Add `n` pegs of enhancement `kind` to the bag (as many as there is room for).
function Game:AddToBag(kind, n, buff)
    n = math.min(n, Game.BAG_MAX - self:BagSize())
    if n <= 0 then return 0 end
    self.bag[kind] = (self.bag[kind] or 0) + n
    -- (a peg enhanced on the board and bagged too counts once, as it is enhanced)
    if buff ~= "atieshstaff" then self:CreditPegs(buff, n) end
    self:Emit("bag", { kind = kind, n = n, buff = buff })
    return n
end

-- Throw one peg of enhancement `kind` out of the bag, to make room. On a board, while aiming,
-- one of its unlit pegs there goes plain too, so the board holds what the bag does.
function Game:DiscardPeg(kind)
    if self.state ~= "AIM" and self.state ~= "BUFF" then return false end
    if (self.bag[kind] or 0) <= 0 then return false end
    self.bag[kind] = self.bag[kind] - 1
    local peg
    if self.state == "AIM" and self.pegs then
        for _, p in ipairs(self.pegs) do
            if p.mod == kind and not p.lit and not p.gone then peg = p; break end
        end
        if peg then
            peg.mod = nil
            self.pegsVersion = (self.pegsVersion or 0) + 1
        end
    end
    self:Emit("discard", { kind = kind, peg = peg })
    return true
end

-- The peg shop's wares for this offer: Game.SHOP_SLOTS different ones, by weight.
function Game:ShopChoices()
    local pool, out = {}, {}
    for _, w in ipairs(Game.SHOP) do pool[#pool + 1] = w end
    for _ = 1, Game.SHOP_SLOTS do
        local total = 0
        for _, w in ipairs(pool) do total = total + Game.SHOP_TIERS[w[3]].weight end
        if total <= 0 then break end
        local r = self.random() * total
        for i, w in ipairs(pool) do
            local tier = Game.SHOP_TIERS[w[3]]
            r = r - tier.weight
            if r < 0 then
                out[#out + 1] = { kind = w[1], n = w[2], cost = tier.cost, tier = w[3] }
                table.remove(pool, i)
                break
            end
        end
    end
    return out
end

-- Buy shop ware `i` for orbs (always leaving at least one); it does not use the pick.
function Game:BuyPeg(i)
    if self.state ~= "BUFF" then return false end
    local w = self.shop and self.shop[i]
    if not w or w.sold or self.orbs <= w.cost or self:BagSize() >= Game.BAG_MAX then return false end
    self.orbs = self.orbs - w.cost
    w.sold = true
    self:AddToBag(w.kind, w.n, "shop")
    return true
end

-- Turn the pick down.
function Game:SkipBuff()
    if self.state ~= "BUFF" then return false end
    self.offer, self.shop, self.upgraded, self.shopUpgraded = nil, nil, nil, nil
    self.skips = (self.skips or 0) + 1      -- Evocation
    self:Emit("buff", { key = "skip" })
    self:NextBoard()
    return true
end

------------------------------------------------------------------------
-- Pegs and bricks
------------------------------------------------------------------------
-- A peg is round. A brick is a short bar laid along a curve, so a run of
-- them makes a ramp, a shelf or a ring the orb can roll along. For the
-- physics a brick is a capsule: a segment with rounded ends.
Game.BRICK_LEN, Game.BRICK_R = 28, 8   -- a little thinner than a round peg
-- A brick comes in four lengths, longest first. Laid along a curve, each is the longest that
-- keeps within BRICK_BEND of it, so a gentle sweep takes long bricks and a tight bend (a hill's
-- round top) short ones, end to end with no gaps: the curve reads smooth.
Game.BRICK_LENS = { 28, 24, 20 }
Game.BRICK_BEND = 1.5
Game.BRICK_BOUNCE = 0.82      -- bricks bounce as pegs do (ROLL_SPEED lets an orb roll along them)
Game.MIN_GAP = 16             -- the clear space kept between pieces: the orb (14) fits through

-- The point of peg `p` nearest to (x, y), and the peg's radius about it. A brick's free end is
-- rounded; where it meets the next brick of its curve (p.ja at its start, p.jb at its end: their
-- places in `pegs`, set by tidy) its core runs right up to the joint, so a curve of bricks is one
-- smooth surface with no notch at each joint for the orb to settle in. Given `pegs`, a joint to a
-- brick already taken away counts as a free end.
function Game.Nearest(p, x, y, pegs)
    if not p.angle then return p.x, p.y, Game.PEG_R end
    local ux, uy = p.ux, p.uy
    if not ux then ux, uy = math.cos(p.angle), math.sin(p.angle) end
    local half = (p.len or Game.BRICK_LEN) / 2
    local lo, hi = Game.BRICK_R - half, half - Game.BRICK_R
    local a, b = p.ja, p.jb
    if a and not (pegs and pegs[a] and pegs[a].gone) then lo = -half end
    if b and not (pegs and pegs[b] and pegs[b].gone) then hi = half end
    local t = (x - p.x) * ux + (y - p.y) * uy
    if t > hi then t = hi elseif t < lo then t = lo end
    return p.x + ux * t, p.y + uy * t, Game.BRICK_R
end

-- The clear space between two pegs (negative when they overlap).
local function gap(a, b)
    local qx, qy, rb = Game.Nearest(b, a.x, a.y)
    local px, py, ra = Game.Nearest(a, qx, qy)
    qx, qy = Game.Nearest(b, px, py)
    px, py = Game.Nearest(a, qx, qy)
    return math.sqrt((px - qx) ^ 2 + (py - qy) ^ 2) - ra - rb
end
Game.Gap = gap

-- Which pieces may be legendary (never the pegs that are hard to get). Straight orb-wide lines fall from above the field at -60..60 deg; a piece two of
-- them strike first is open. Open pieces are peeled off and the lines fall again: a piece open by
-- then is one layer down. Anything deeper (inside a cup, under a stroke and a row) is buried and
-- stays a common peg. The pieces the orb seldom reaches though nothing covers them (high by a wall,
-- deep in a curl) are measured with real shots and listed in HardSpots.lua by board `key`; they count
-- as buried too. Returns a set: buried[i] = true.
Game.ORANGE_DEPTH = 2         -- layers to peel: pieces still covered after this many are buried
Game.HARD_NEAR = 6            -- px a piece may sit from its listed spot (later passes shift a board a little)
function Game.Buried(pegs, key)
    local disks = {}
    local orb, rmax = Game.BALL_R, math.max(Game.PEG_R, Game.BRICK_R) + Game.BALL_R
    for i, p in ipairs(pegs) do
        if p.angle then
            local ux, uy = math.cos(p.angle), math.sin(p.angle)
            local core = (p.len or Game.BRICK_LEN) / 2 - Game.BRICK_R
            local n = math.max(2, math.floor((p.len or Game.BRICK_LEN) / 8 + 0.5))
            for k = 0, n - 1 do
                local t = (k / (n - 1) * 2 - 1) * core
                disks[#disks + 1] = { p.x + ux * t, p.y + uy * t, Game.BRICK_R + orb, i }
            end
        else
            disks[#disks + 1] = { p.x, p.y, Game.PEG_R + orb, i }
        end
    end
    -- each angle: the disks sorted by their offset across the line, so a line tests only its neighbours
    local fans, W, step = {}, Game.WIDTH, Game.PEG_R / 2
    for deg = -60, 60, 6 do
        local a = math.rad(deg)
        local dx, dy = math.sin(a), math.cos(a)
        local sorted = {}
        for k, d in ipairs(disks) do sorted[k] = { d[1] * dy - d[2] * dx, d } end
        table.sort(sorted, function(u, v) return u[1] < v[1] end)
        fans[#fans + 1] = { dx, dy, sorted }
    end
    local gone, buried = {}, {}
    for _ = 1, Game.ORANGE_DEPTH do
        local hits = {}
        for _, f in ipairs(fans) do
            local dx, dy, sorted = f[1], f[2], f[3]
            local x = 0
            while x <= W do
                -- the line crosses the top of the field at x, coming from 3 peg radii above it
                local x0, y0 = x - dx / dy * 3 * Game.PEG_R, -3 * Game.PEG_R
                local u0 = x0 * dy - y0 * dx
                -- first sorted disk with offset >= u0 - rmax
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = math.floor((lo + hi) / 2)
                    if sorted[mid][1] < u0 - rmax then lo = mid + 1 else hi = mid end
                end
                local best, who = 1e9, nil
                for j = lo, #sorted do
                    local s = sorted[j]
                    if s[1] > u0 + rmax then break end
                    local d = s[2]
                    if not gone[d[4]] then
                        local ox, oy = x0 - d[1], y0 - d[2]
                        local b = ox * dx + oy * dy
                        local disc = b * b - (ox * ox + oy * oy - d[3] * d[3])
                        if disc >= 0 then
                            local t = -b - math.sqrt(disc)
                            local hx = x0 + dx * t
                            if t > 0 and t < best and hx >= 0 and hx <= W then best, who = t, d[4] end
                        end
                    end
                end
                if who then hits[who] = (hits[who] or 0) + 1 end
                x = x + step
            end
        end
        local open = {}
        for i, n in pairs(hits) do if n >= 2 then open[#open + 1] = i end end
        if #open == 0 then break end
        for _, i in ipairs(open) do gone[i] = true end
    end
    for i in ipairs(pegs) do if not gone[i] then buried[i] = true end end
    local spots = key and Game.HARD_SPOTS and Game.HARD_SPOTS[key]
    if spots then
        local near = Game.HARD_NEAR * Game.HARD_NEAR
        for k = 1, #spots - 1, 2 do
            for i, p in ipairs(pegs) do
                if ((p.bx or p.x) - spots[k]) ^ 2 + ((p.by or p.y) - spots[k + 1]) ^ 2 <= near then buried[i] = true end
            end
        end
    end
    return buried
end

------------------------------------------------------------------------
-- Boards: each returns a list of { x, y } pegs and { x, y, angle } bricks.
------------------------------------------------------------------------
-- the playing area of the board being drawn, measured out for its field by Game.FitBoard
local LEFT, RIGHT, TOP, BOTTOM, CX = 26, 406, 104, 400, 216
local PI = math.pi

-- Most pegs hang in strands: strung along a curve so close the
-- orb cannot fall between them, so it rides the curve, rattling down it peg after peg. Bricks
-- make the smooth ramps, bowls and walls. Round them is open space for the orb to fall through,
-- with a few loose pegs dropped in the gaps. Each board has its own trick: a spiral, a cauldron,
-- cups, lifts, a windmill.
--
-- Every strand (and every curve of bricks) is its own group: pieces of one group may touch end
-- to end, anything else keeps clear enough for the orb to pass (see tidy).
local nextGroup = 0
Game.STRAND = 23              -- peg centres along a strand: 5 clear between, under the orb's 14

-- A strand of pegs along the path fn(t) (t from t0 to t1, 0 to 1 if left out), one every
-- Game.STRAND, or beads further apart with a wider `step`.
local function pegs(list, fn, t0, t1, step)
    nextGroup = nextGroup + 1
    t0, t1, step = t0 or 0, t1 or 1, step or Game.STRAND
    local N = 900
    local px, py = fn(t0)
    local walked, nextAt = 0, step / 2
    for i = 1, N do
        local x, y = fn(t0 + (t1 - t0) * i / N)
        local seg = math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
        while seg > 0 and walked + seg >= nextAt do
            local f = (nextAt - walked) / seg
            list[#list + 1] = { px + (x - px) * f, py + (y - py) * f, nil, nextGroup }
            nextAt = nextAt + step
        end
        walked, px, py = walked + seg, x, y
    end
end

-- Bricks end to end along fn(t): each one a chord of the curve, as long as it can be (see
-- Game.BRICK_LENS) while the curve between its ends stays within Game.BRICK_BEND of it.
local function bricks(list, fn, t0, t1)
    nextGroup = nextGroup + 1
    t0, t1 = t0 or 0, t1 or 1
    local pts = {}
    for i = 0, 1200 do
        local x, y = fn(t0 + (t1 - t0) * i / 1200)
        pts[#pts + 1] = { x, y }
    end
    local lens, shortest = Game.BRICK_LENS, Game.BRICK_LENS[#Game.BRICK_LENS]
    local i = 1
    while i < #pts do
        local sx, sy = pts[i][1], pts[i][2]
        local placed
        for k, len in ipairs(lens) do
            -- the first point a brick's length from the start (straight-line, so a chord)
            local j = i + 1
            while j < #pts and (pts[j][1] - sx) ^ 2 + (pts[j][2] - sy) ^ 2 < len * len do j = j + 1 end
            local ex, ey = pts[j][1], pts[j][2]
            local d = math.sqrt((ex - sx) ^ 2 + (ey - sy) ^ 2)
            if d < len then
                -- the curve runs out: finish it with the shortest brick, if enough is left
                if d >= 0.6 * shortest and k == #lens then
                    local ux, uy = (ex - sx) / d, (ey - sy) / d
                    ex, ey, d = sx + ux * len, sy + uy * len, len
                else
                    j = nil
                end
            end
            if j then
                local ux, uy = (ex - sx) / d, (ey - sy) / d
                local worst = 0
                for m = i + 1, j - 1 do
                    local off = math.abs((pts[m][1] - sx) * uy - (pts[m][2] - sy) * ux)
                    if off > worst then worst = off end
                end
                if worst <= Game.BRICK_BEND or k == #lens then
                    list[#list + 1] = { (sx + ex) / 2, (sy + ey) / 2, math.atan2(uy, ux), nextGroup, nil, len }
                    i, placed = j, true
                    break
                end
            end
        end
        if not placed then break end
    end
end

-- Paths, each a function of t from 0 to 1 (an arc's t is its angle: 0 to the right, PI / 2
-- straight down; a polyline's runs 0 to #points - 1, a corner at each whole number).
local function Line(x0, y0, x1, y1)
    return function(t) return x0 + (x1 - x0) * t, y0 + (y1 - y0) * t end
end
local function Arc(cx, cy, rx, ry)
    ry = ry or rx
    return function(t) return cx + math.cos(t) * rx, cy + math.sin(t) * ry end
end
-- from (x0, y0) to (x3, y3), pulled toward (x1, y1) and (x2, y2)
local function B(x0, y0, x1, y1, x2, y2, x3, y3)
    return function(t)
        local u = 1 - t
        return u * u * u * x0 + 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t * x3,
            u * u * u * y0 + 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t * y3
    end
end
-- across from (x0, y0) to (x1, y1), swinging `amp` either side `waves` times
local function Wave(x0, y0, x1, y1, amp, waves, phase)
    return function(t)
        return x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + amp * math.sin(2 * PI * waves * t + (phase or 0))
    end
end
-- winding `turns` times round (cx, cy), out from r0 to r1
local function Spiral(cx, cy, r0, r1, turns, a0)
    return function(t)
        local a, r = (a0 or 0) + 2 * PI * turns * t, r0 + (r1 - r0) * t
        return cx + math.cos(a) * r, cy + math.sin(a) * r
    end
end
-- straight from point to point: { { x, y }, ... }
local function Poly(pts)
    return function(t)
        local i = math.min(#pts - 1, math.floor(t) + 1)
        local f, a, b = t - (i - 1), pts[i], pts[i + 1]
        return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f
    end
end
local function corners(pts) return Poly(pts), 0, #pts - 1 end

-- the same thing on both sides of the board
local function mirrored(list, add)
    local mine = {}
    add(mine)
    for _, p in ipairs(mine) do
        list[#list + 1] = p
        -- the mirror image of a curve is a curve of its own, turning the other way
        local m = p[5]
        if m then
            m = m[1] == "spin" and { "spin", 2 * CX - m[2], m[3], -m[4] } or { "slide", -m[2], m[3], m[4], m[5] }
        end
        list[#list + 1] = { 2 * CX - p[1], p[2], p[3] and (PI - p[3]) or nil, p[4] and -p[4] or nil, m, p[6] }
    end
end

-- Moving pieces: everything added to `list` since index `from` turns about
-- (cx, cy) at `speed` radians a second, or slides by (dx, dy) and back.
local function spin(list, from, cx, cy, speed)
    local m = { "spin", cx, cy, speed }
    for i = from, #list do list[i][5] = m end
end
local function slide(list, from, dx, dy, speed, phase)
    local m = { "slide", dx, dy, speed, phase or 0 }
    for i = from, #list do list[i][5] = m end
end

-- Place a piece by how far across (u) and down (v) the playing area it is, 0 to 1: a board drawn
-- this way fills the field at any size, and with pegs kept their usual distance apart, a bigger
-- field holds more of them.
local function X(u) return LEFT + (RIGHT - LEFT) * u end
local function Y(v) return TOP + (BOTTOM - TOP) * v end

-- How a board is drawn: a few long, smooth strokes of bricks
-- as thick as a peg, 2 to 6 of them, often ending in a curl; round pegs in ORDERED rows running
-- alongside the strokes, or filling a shape in a neat grid, never strewn at random; the picture
-- spread over the whole field; closed shapes with pegs inside to break into; mostly mirrored. A
-- fun board beats a faithful picture. The tools below draw that way.

-- How far (x, y) is from the nearest piece already in `list`, edge to edge (a piece's own size
-- taken off, so 0 is touching it).
local function clearance(list, x, y)
    local best = math.huge
    for _, p in ipairs(list) do
        local d
        if p[3] then
            local ux, uy = math.cos(p[3]), math.sin(p[3])
            local hl = (p[6] or Game.BRICK_LEN) / 2 - Game.BRICK_R
            local t = (x - p[1]) * ux + (y - p[2]) * uy
            if t > hl then t = hl elseif t < -hl then t = -hl end
            d = math.sqrt((x - p[1] - ux * t) ^ 2 + (y - p[2] - uy * t) ^ 2) - Game.BRICK_R
        else
            d = math.sqrt((x - p[1]) ^ 2 + (y - p[2]) ^ 2) - Game.PEG_R
        end
        if d < best then best = d end
    end
    return best
end

-- Whether a peg at (x, y) stands clear of Goblin Bumpers's corner bumpers (Game.Bumper), so no
-- board puts a peg under one; close beside is fine.
local function bumperClear(x, y)
    for k = 1, 2 do
        local bx, by, br = Game.Bumper(k)
        if (x - bx) ^ 2 + (y - by) ^ 2 < (br + Game.PEG_R + 2) ^ 2 then return false end
    end
    return true
end

-- A smooth curve through the points { { x, y }, ... } in turn (Catmull-Rom), t from 0 to 1; a
-- closed one comes back round to its first point. The way to draw a stroke by hand.
local function Curve(pts, closed)
    local n = #pts
    local function at(i)
        if closed then return pts[(i - 1) % n + 1] end
        return pts[math.max(1, math.min(n, i))]
    end
    local spans = closed and n or n - 1
    return function(t)
        local s = math.min(spans - 1e-9, math.max(0, t * spans))
        local i = math.floor(s) + 1
        local f = s - (i - 1)
        local p0, p1, p2, p3 = at(i - 1), at(i), at(i + 1), at(i + 2)
        local f2, f3 = f * f, f * f * f
        local function c(k)
            return 0.5 * (2 * p1[k] + (p2[k] - p0[k]) * f + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * f2
                + (3 * p1[k] - p0[k] - 3 * p2[k] + p3[k]) * f3)
        end
        return c(1), c(2)
    end
end
-- Curve with its points given as shares of the field (u across, v down).
local function UV(pts, closed)
    local out = {}
    for i, p in ipairs(pts) do out[i] = { X(p[1]), Y(p[2]) } end
    return Curve(out, closed)
end

-- The path fn(t) moved `d` to one side: to its right as it runs (below a path running left to
-- right). Rows of pegs alongside a stroke are drawn on these.
local function Beside(fn, d, t0, t1)
    local h = ((t1 or 1) - (t0 or 0)) * 1e-3
    return function(t)
        local x, y = fn(t)
        local x1, y1 = fn(t + h)
        local x0, y0 = fn(t - h)
        local dx, dy = x1 - x0, y1 - y0
        local l = math.sqrt(dx * dx + dy * dy)
        if l == 0 then return x, y end
        return x - dy / l * d, y + dx / l * d
    end
end

-- Pegs `step` apart in rows alongside the path fn(t): one row for each distance in `offsets`
-- (negative is the path's left: above a path running left to right). A row comes out where it
-- keeps clear of what is drawn already.
local function rows(list, fn, offsets, step, t0, t1)
    t0, t1 = t0 or 0, t1 or 1
    local mine = {}
    for _, d in ipairs(offsets) do pegs(mine, Beside(fn, d, t0, t1), t0, t1, step) end
    for _, p in ipairs(mine) do
        if clearance(list, p[1], p[2]) >= Game.MIN_GAP and bumperClear(p[1], p[2]) then list[#list + 1] = p end
    end
end

-- Pegs on a grid `step` apart, wherever ok(x, y) allows and at least `clear` from anything
-- already drawn; every other row shifted half a step (`square` keeps them in columns). The grid
-- is centred on the middle of the field, so a mirrored board stays mirrored.
local function fill(list, ok, step, clear, square)
    local dy = square and step or step * 0.87
    local mine = {}
    local row = 0
    for y = TOP + dy * 0.3, BOTTOM + 8, dy do
        local shift = (not square and row % 2 == 1) and step / 2 or 0
        local k = math.floor((CX - LEFT) / step) + 1
        for i = -k, k do
            local x = CX + i * step + shift
            if x > LEFT - 4 and x < RIGHT + 4 and ok(x, y) and bumperClear(x, y) and clearance(list, x, y) >= clear then
                mine[#mine + 1] = { x, y }
            end
        end
        row = row + 1
    end
    for _, p in ipairs(mine) do list[#list + 1] = p end
end

-- Whether (x, y) is inside the closed path fn(t), t from t0 to t1.
local function within(fn, t0, t1)
    t0, t1 = t0 or 0, t1 or 1
    local poly = {}
    for i = 0, 239 do poly[#poly + 1] = { fn(t0 + (t1 - t0) * i / 240) } end
    return function(x, y)
        local inside, j = false, #poly
        for i = 1, #poly do
            local a, b = poly[i], poly[j]
            if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then
                inside = not inside
            end
            j = i
        end
        return inside
    end
end

-- Whether (x, y) is within `r` of (cx, cy).
local function near(x, y, cx, cy, r) return (x - cx) ^ 2 + (y - cy) ^ 2 < r * r end

-- A ring of bricks round (cx, cy) with a gap `gap` wide (in radians) facing angle `at` (PI / 2
-- is straight down: a drain), or closed all round when gap is 0.
local function ring(list, cx, cy, rx, ry, at, gap)
    if (gap or 0) == 0 then
        bricks(list, Arc(cx, cy, rx, ry or rx), 0, 2 * PI)
    else
        bricks(list, Arc(cx, cy, rx, ry or rx), at + gap / 2, at + 2 * PI - gap / 2)
    end
end

-- Elwynn Forest (the first board, gentle): Northshire Abbey. The rose window hangs in the middle,
-- a frame of bricks open at the top with a hex rose of pegs inside: the orb drops in past the bell,
-- rattles round the rose and drains out at the foot onto the abbey steps. The vineyards run in
-- rows down either side, and short ramps over the corners turn the orb back in.
local function elwynn()
    local list, s, cy = {}, (RIGHT - LEFT) / 380, Y(0.45)
    local function at(x, y) return CX + x * s, cy + y * s end
    -- the window's left side, pointed at its widest so it never stands steep: an upper arc down
    -- from the mouth to the shoulder, a slit, and a lower arc back in to the drain
    local function arc(x0, y0, a0, x1, y1, a1)
        -- from (x0, y0) leaving at angle a0 to (x1, y1) arriving at angle a1, all in window units
        local l = 0.36 * math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
        local px, py = at(x0, y0)
        local qx, qy = at(x0 + math.cos(a0) * l, y0 + math.sin(a0) * l)
        local rx, ry = at(x1 - math.cos(a1) * l, y1 - math.sin(a1) * l)
        local sx, sy = at(x1, y1)
        return B(px, py, qx, qy, rx, ry, sx, sy)
    end
    local upper = arc(-40, -76, PI - 0.6, -110, -2, PI - 0.95)
    local lower = arc(-98, 24, 0.95, -18, 88, 0.6)
    local ramp = UV({ { -0.02, 0.8 }, { 0.07, 0.86 }, { 0.15, 0.93 } })   -- ends above the corner bumper (Goblin Bumpers)
    -- every stroke first, so the rows below keep clear of all of them
    mirrored(list, function(l)
        bricks(l, upper)
        bricks(l, lower)
        bricks(l, ramp)
    end)
    -- the vineyards: rows outside the window, laid on the left and mirrored, each peg kept clear
    -- of every stroke on the board and off the wall
    mirrored(list, function(l)
        rows(l, upper, { 34, 68 }, 46)
        rows(l, lower, { 34, 68 }, 40)
        for i = #l, 1, -1 do
            local x, y = l[i][1], l[i][2]
            if clearance(list, x, y) < Game.MIN_GAP or x > CX - 12 or x < X(0.06) then table.remove(l, i) end
        end
    end)
    -- the rose: a peg in the middle of the window and six round it
    list[#list + 1] = { CX, cy }
    for k = 0, 5 do
        local a = k * PI / 3
        list[#list + 1] = { CX + math.cos(a) * 40 * s, cy + math.sin(a) * 40 * s }
    end
    -- the bell over the window's mouth, its two ropes either side, and the abbey steps under the drain
    list[#list + 1] = { CX, Y(0) }
    list[#list + 1] = { CX - 20 * s, Y(0.095) }
    list[#list + 1] = { CX + 20 * s, Y(0.095) }
    list[#list + 1] = { CX - 22 * s, Y(0.9) }
    list[#list + 1] = { CX + 22 * s, Y(0.9) }
    return list
end

-- Durotar: the great canyon of the Valley of Trials as one big bowl, its walls sweeping down from
-- either edge to a narrow drain at the floor; the orb rattles down through rows of pegs packed
-- inside, more pegs lining the rim above.
local function durotar()
    local list = {}
    -- the left wall, running from the rim down to the drain; the right is its mirror
    local wall = { { -0.02, 0.27 }, { 0.05, 0.4 }, { 0.12, 0.58 }, { 0.22, 0.76 }, { 0.34, 0.88 }, { 0.45, 0.925 } }
    mirrored(list, function(l)
        local fn = UV(wall)
        bricks(l, fn)
        rows(l, fn, { -34 }, 36, 0.06, 0.9)
    end)
    -- everything above the bowl: the wall's line, closed over the top of the field
    local pts = { { X(-0.02), Y(-0.1) } }
    local fn = UV(wall)
    for i = 0, 20 do pts[#pts + 1] = { fn(i / 20) } end
    for i = 20, 0, -1 do
        local x, y = fn(i / 20)
        pts[#pts + 1] = { 2 * CX - x, y }
    end
    pts[#pts + 1] = { X(1.02), Y(-0.1) }
    local above = within(corners(pts))
    fill(list, function(x, y) return y > Y(0.06) and above(x, y) end, 38, 20)
    return list
end

-- Westfall: the windmill's four sails turning over the farm, a ring of pegs round them for the
-- sails to bat the orb into; furrows slope in from either side below, a row of pegs along each.
local function westfall()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cy, R = Y(0.3), math.min(0.26 * V, 0.24 * D)
    local from = #list + 1
    for k = 0, 3 do
        local a = PI / 4 + k * PI / 2
        local dx, dy = math.cos(a), math.sin(a)
        bricks(list, Line(CX + dx * 26, cy + dy * 26, CX + dx * R, cy + dy * R))
    end
    list[#list + 1] = { CX, cy }
    spin(list, from, CX, cy, 0.6)
    pegs(list, Arc(CX, cy, R + 34), 0, 2 * PI, 40)
    mirrored(list, function(l)
        for k = 0, 1 do
            local fn = Line(X(-0.02), Y(0.68 + 0.18 * k), X(0.32), Y(0.78 + 0.18 * k))
            bricks(l, fn)
            rows(l, fn, { -40 }, 38)
        end
    end)
    fill(list, function(x, y) return y < Y(0.62) and not near(x, y, CX, cy, R + 56) end, 46, 24)
    return list
end

-- The Barrens: the Gold Road winding all the way down the open plain, back and forth, a rail the
-- orb can ride for a long way; pegs line the road on both sides, and the acacias' flat crowns
-- stand in the open ground.
local function barrens()
    local list = {}
    local road = UV({ { -0.02, 0.1 }, { 0.42, 0.2 }, { 0.8, 0.29 }, { 0.88, 0.37 }, { 0.8, 0.44 },
        { 0.48, 0.52 }, { 0.18, 0.6 }, { 0.1, 0.68 }, { 0.18, 0.75 }, { 0.6, 0.86 }, { 1.02, 0.97 } })
    bricks(list, road)
    rows(list, road, { -40 }, 38)
    for _, t in ipairs({ { 0.24, 0.3 }, { 0.66, 0.62 } }) do
        local x, y = X(t[1]), Y(t[2])
        bricks(list, Arc(x, y + 36, 40, 24), PI + 0.5, 2 * PI - 0.5)
        list[#list + 1] = { x, y + 20 }
    end
    fill(list, function() return true end, 52, 34)
    return list
end

-- Stranglethorn Vale: jungle vines hanging from the canopy and swaying, each ending in a leaf
-- that tips the orb in toward the arena; below, the Gurubashi Arena's two stands, wide open at
-- the top and floor, its crowd inside and a row of pegs round the outside of each stand; down the
-- flanks, jungle slopes with pegs above, the high one toward the arena, the low one back out.
local function stranglethorn()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local acx, acy, ar = CX, Y(0.72), math.min(0.22 * D, 0.27 * V)
    local arena = Arc(acx, acy, ar)
    local high = { { -0.06, 0.52 }, { 0.1, 0.62 }, { 0.2, 0.7 } }   -- runs into the wall: no notch
    local low = { { 0.22, 0.83 }, { 0.13, 0.87 }, { 0.05, 0.92 } }   -- ends above the corner bumper
    -- every stroke first, so the rows and fills below keep clear of all of them
    mirrored(list, function(l)
        -- the vine, swaying, and its leaf: out from the vine's foot toward the arena, sloping all
        -- the way so nothing rests in it
        local from, u, len = #l + 1, 0.15, 0.22
        pegs(l, UV({ { u, -0.03 }, { u + 0.025, len * 0.4 }, { u - 0.02, len * 0.75 }, { u, len } }))
        local x, y = X(u), Y(len) + 30
        bricks(l, Curve({ { x - 8, y }, { x + 18, y + 12 }, { x + 36, y + 20 } }))
        slide(l, from, 0.025 * D, 0, 0.7)
        bricks(l, UV(high))
        bricks(l, UV(low))
    end)
    bricks(list, arena, -PI / 2 + 0.6, PI / 2 - 0.45)
    bricks(list, arena, PI / 2 + 0.45, 1.5 * PI - 0.6)
    -- the canopy between the vines: a dome of pegs, a second row under it, shedding the orb out
    -- toward the vines (the spacing divides each arc evenly, so the dome comes out even)
    local cr = 0.24 * D
    local crown, sweep = Arc(CX, Y(0.04) + cr, cr), PI - 1.1
    pegs(list, crown, PI + 0.55, 2 * PI - 0.55, cr * sweep / math.floor(cr * sweep / 34))
    sweep = PI - 1.5
    local under = Arc(CX, Y(0.04) + cr, cr - 38)
    pegs(list, under, PI + 0.75, 2 * PI - 0.75, (cr - 38) * sweep / math.floor((cr - 38) * sweep / 34))
    mirrored(list, function(l)
        rows(l, UV(high), { -34 }, 34, 0.08, 0.95)
        rows(l, UV(low), { 34 }, 34)
    end)
    rows(list, arena, { -32 }, 34, -PI / 2 + 0.7, PI / 2 - 0.55)
    rows(list, arena, { -32 }, 34, PI / 2 + 0.55, 1.5 * PI - 0.7)
    fill(list, function(x, y) return near(x, y, acx, acy, ar - 22) end, 34, 25)
    -- loose pegs round the canopy (kept off the vines, which sway) and in the flanks between
    -- the slopes
    local vine = CX - X(0.15)
    fill(list, function(x, y)
        if near(x, y, acx, acy, ar + 30) then return false end
        if y < Y(0.4) and math.abs(math.abs(x - CX) - vine) < 0.1 * D then return false end
        return (y < Y(0.5) and math.abs(x - CX) < 0.44 * D) or (y > Y(0.66) and y < Y(0.84))
    end, 38, 26)
    return list
end

-- Thousand Needles: three rolling mesas, the middle one tallest. Its broad round top runs on
-- without a break into a long plank ramp down each side, so an orb rolling slowly over the top
-- keeps to the planks all the way down, under a row of pegs strung above them, and drops off
-- the ramp's end onto an outer mesa's inner shoulder. Steep legs hold the middle mesa up; the
-- outer mesas are low broad domes. A few loose pegs in the sky knock the orb down onto the tops.
local function needles()
    local list = {}
    local hills = {}
    local function at(p) return { X(p[1]), Y(p[2]) } end
    -- the middle mesa's top and both ramps: one stroke, so there is no seam for the orb to catch
    -- on where a ramp leaves the top; it sags a little on the way down, which holds the orb to it
    local dome = { 0.1, 0.63 }
    local ex, ey = X(dome[1] + 0.06), Y(dome[2]) - 40
    local sx, sy = X(0.38), Y(0.32)
    local top = Curve({ { ex, ey }, { (ex + sx) / 2, (ey + sy) / 2 + 8 }, { sx, sy }, at({ 0.5, 0.285 }),
        { 2 * CX - sx, sy }, { 2 * CX - (ex + sx) / 2, (ey + sy) / 2 + 8 }, { 2 * CX - ex, ey } })
    bricks(list, top)
    local group = nextGroup
    -- the legs hang from under the top's shoulders (pieces of one stroke may touch)
    for _, t in ipairs({ 0.36, 0.64 }) do
        local lx, ly = Beside(top, 2 * Game.BRICK_R)(t)
        local fx = t < 0.5 and X(0.28) or X(0.72)
        local from = #list + 1
        bricks(list, Curve({ { lx, ly }, { (lx + fx) / 2, (ly + Y(0.66)) / 2 }, { fx, Y(0.66) } }))
        for i = from, #list do list[i][4] = group end
    end
    hills[#hills + 1] = within(UV({ { 0.28, 0.66 }, { 0.4, 0.32 }, { 0.5, 0.285 }, { 0.6, 0.32 }, { 0.72, 0.66 } }))
    -- the outer mesas: low broad domes (the outer foot kept off the wall, or orbs wedge there)
    mirrored(list, function(l)
        local fn = UV({ { 0, 0.79 }, { 0.035, 0.67 }, dome, { 0.165, 0.67 }, { 0.215, 0.76 }, { 0.245, 0.94 } })
        bricks(l, fn)
        rows(l, fn, { -38 }, 36, 0.12, 0.6)
        hills[#hills + 1] = within(fn)
    end)
    rows(list, top, { -38 }, 36, 0.06, 0.94)
    -- the sky: two staggered rows of loose pegs, and a few in the low ground between the mesas
    fill(list, function(x, y)
        for _, inside in ipairs(hills) do if inside(x, y) then return false end end
        return y < Y(0.24) or y > Y(0.72)
    end, 50, 30)
    return list
end

-- Tanaris: a sandworm coiled in a slow-turning spiral, its coils packed with pegs for the orb to
-- plough through as the coil carries it round; dunes drift in from either side below.
local function tanaris()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cy, R = Y(0.42), math.min(0.35 * V, 0.31 * D)
    local turns, r0 = 1.2, 36
    local from = #list + 1
    local coil = Spiral(CX, cy, r0, R, turns, PI / 2)
    bricks(list, coil)
    -- pegs strung along the channel between the coils, half its width in from the wall; none
    -- outside the outer coil, where the turning worm would sweep them into the pegs round it
    local half = (R - r0) / turns / 2
    local strung = #list + 1
    rows(list, coil, { -half }, 36, 0.12, 1)
    for i = #list, strung, -1 do
        if not near(list[i][1], list[i][2], CX, cy, R - 6) then table.remove(list, i) end
    end
    list[#list + 1] = { CX, cy }
    spin(list, from, CX, cy, 0.35)
    -- everything round it keeps clear of the whole ring the worm sweeps as it turns
    local reach = 0
    for i = from, #list do
        local p = list[i]
        local d = math.sqrt((p[1] - CX) ^ 2 + (p[2] - cy) ^ 2) + (p[3] and Game.BRICK_LEN / 2 or Game.PEG_R)
        if d > reach then reach = d end
    end
    mirrored(list, function(l)
        local dune = UV({ { -0.02, 0.8 }, { 0.12, 0.84 }, { 0.26, 1.0 } })
        bricks(l, dune)
        rows(l, dune, { -40 }, 38)
    end)
    fill(list, function(x, y) return not near(x, y, CX, cy, reach + Game.MIN_GAP + Game.PEG_R) end, 44, 28)
    return list
end

-- Searing Gorge: the Cauldron, a great brick pot brimming with pegs, its mouth open at the top
-- and a drain at its foot; the lifts' chains rise and fall at either side.
local function searing()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cy, r = Y(0.56), math.min(0.42 * V, 0.34 * D)
    bricks(list, Arc(CX, cy, r), -PI * 0.22, PI / 2 - 0.16)
    bricks(list, Arc(CX, cy, r), PI / 2 + 0.16, PI * 1.22)
    -- the lip of the pot, curling out
    mirrored(list, function(l)
        local a = PI * 1.22
        bricks(l, Arc(CX + math.cos(a) * (r + 22), cy + math.sin(a) * (r + 22), 22), a, a + 1.2 * PI)
    end)
    fill(list, function(x, y) return near(x, y, CX, cy, r - 20) and y > cy - 0.45 * r end, 36, 16)
    mirrored(list, function(l)
        local f = #l + 1
        pegs(l, Line(X(0.04), Y(0.02), X(0.04), Y(0.4)))
        slide(l, f, 0, 0.2 * V, 0.6)
    end)
    fill(list, function(x, y) return y < cy - 0.6 * r end, 46, 28)
    return list
end

-- Un'Goro Crater: the great volcano in the middle of the crater. Its flanks sweep up from either
-- corner to a crater at its summit, a cup whose floor opens into the throat, down into a magma
-- chamber full of pegs; lava runs in strands down its outer slopes, lava bombs arc out of the
-- crater to either side, and a column of ash rises straight above it.
local function ungoro()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cone = UV({ { 0.0, 1.0 }, { 0.14, 0.86 }, { 0.26, 0.66 }, { 0.34, 0.48 }, { 0.38, 0.4 },
        { 0.41, 0.42 }, { 0.455, 0.5 } })
    mirrored(list, function(l)
        bricks(l, cone)
        -- lava running down the outer slope
        pegs(l, Beside(cone, -38, 0.1, 0.6), 0.1, 0.6)
        -- lava bombs flung out of the crater
        pegs(l, UV({ { 0.42, 0.3 }, { 0.36, 0.12 }, { 0.24, 0.06 }, { 0.12, 0.16 }, { 0.04, 0.36 } }), 0, 1, 30)
    end)
    -- the magma chamber under the throat
    local chamber = UV({ { 0.1, 1.02 }, { 0.2, 0.88 }, { 0.3, 0.7 }, { 0.4, 0.58 }, { 0.6, 0.58 },
        { 0.7, 0.7 }, { 0.8, 0.88 }, { 0.9, 1.02 } }, true)
    fill(list, within(chamber), 40, 24)
    -- the ash column over the crater
    pegs(list, Line(CX, Y(0.0), CX, Y(0.32)), 0, 1, 32)
    -- loose pegs in the jungle round the foot of the volcano
    fill(list, function(x, y) return y > Y(0.4) and math.abs(x - CX) > 0.3 * D end, 46, 32)
    return list
end

-- Felwood: fel swirls drifting through a corrupted wood. Each swirl is open at the top: the orb
-- drops in, rides down its tail, round the bottom and up a lip that curls outward, and is flung
-- out of it; one too slow to make the lip falls through the drain at the bottom. The two high
-- swirls fling toward the middle, onto the great swirl below, whose lips fling out to the sides.
-- Spores drift in strands along the flow between them.
local function felwood()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    -- a stroke through points given round (cx, cy) in units of r (x flipped when dir is -1)
    local function stroke(cx, cy, r, dir, pts, from, squash)
        local ry = r * (squash or 1)
        local out = { from and { cx + dir * from[1] * r, cy + from[2] * ry } }
        for _, p in ipairs(pts) do out[#out + 1] = { cx + dir * p[1] * r, cy + p[2] * ry } end
        return Curve(out)
    end
    -- the tail curls over at its tip; the lip rises round the far side and curls outward
    local TAIL = { { -0.45, -1.25 }, { -0.95, -1.1 }, { -1.18, -0.45 }, { -1.0, 0.35 }, { -0.5, 0.87 } }
    local LIP = { { 0.8, 0.62 }, { 1.04, 0.05 }, { 1.1, -0.4 }, { 1.28, -0.7 }, { 1.5, -0.8 } }
    local HIGH_DRAIN = -0.05
    -- the high swirls: the tail on the outside, the flinging lip toward the middle
    mirrored(list, function(l)
        local cx, cy, r = X(0.27), Y(0.36), 0.12 * D
        local tail, lip = stroke(cx, cy, r, 1, TAIL), stroke(cx, cy, r, 1, LIP, { HIGH_DRAIN, 0.97 })
        bricks(l, tail)
        bricks(l, lip)
        l[#l + 1] = { cx, cy - 0.15 * r }    -- a spore in the eye of the swirl
    end)
    -- the great swirl, wide and low, right under the high swirls' drains: a lip curling out on
    -- either side, its own drain between them
    local cy, r = Y(0.8), 0.24 * D
    mirrored(list, function(l)
        local lip = stroke(CX, cy, r, -1, LIP, { 0.1, 0.96 }, 0.62)
        bricks(l, lip)
        rows(l, lip, { -36 }, Game.STRAND, 0.1, 1)
    end)
    pegs(list, Arc(CX, cy + 0.05 * r, 0.3 * r, 0.22 * r), PI * 1.1, PI * 1.9)
    -- spores: strands drifting down from the top corners onto the high swirls' tails, an arch
    -- at the top tipping the orb into one swirl or the other, another in the middle tipping it
    -- onto the great swirl's lips, and drifts along the walls where those lips fling it
    mirrored(list, function(l)
        pegs(l, UV({ { 0.0, 0.0 }, { 0.08, 0.02 }, { 0.14, 0.06 } }))
        pegs(l, UV({ { 0.0, 0.6 }, { 0.07, 0.7 }, { 0.12, 0.84 } }))
    end)
    pegs(list, UV({ { 0.33, 0.14 }, { 0.42, 0.04 }, { 0.5, 0.01 }, { 0.58, 0.04 }, { 0.67, 0.14 } }))
    pegs(list, UV({ { 0.35, 0.69 }, { 0.43, 0.6 }, { 0.5, 0.58 }, { 0.57, 0.6 }, { 0.65, 0.69 } }))
    fill(list, function(x, y) return y > Y(0.12) and y < Y(0.7) end, 50, 34)
    return list
end

-- Winterspring: snow, and nothing but: a great snowflake of pegs turning slowly in the middle, and
-- the snow falling thick round it; drifts bank up in the corners.
local function winterspring()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cy = Y(0.42)
    local R = math.min(0.38 * V, 0.3 * D)
    local from = #list + 1
    list[#list + 1] = { CX, cy }
    for k = 0, 5 do
        local a = PI / 6 + k * PI / 3
        local dx, dy = math.cos(a), math.sin(a)
        local function at(r, side) return { CX + dx * r - dy * side, cy + dy * r + dx * side } end
        pegs(list, corners({ at(30, 0), at(R, 0) }))
        pegs(list, corners({ at(0.5 * R, 0.3 * R), at(0.66 * R, 0.08 * R) }))
        pegs(list, corners({ at(0.5 * R, -0.3 * R), at(0.66 * R, -0.08 * R) }))
    end
    spin(list, from, CX, cy, 0.25)
    mirrored(list, function(l)
        bricks(l, UV({ { -0.02, 0.7 }, { 0.12, 0.8 }, { 0.24, 0.98 } }))
    end)
    fill(list, function(x, y) return not near(x, y, CX, cy, R + 30) end, 40, 22)
    return list
end

-- Burning Steppes: Blackrock Mountain. The spire stands on its peak, shedding the orb either way
-- onto two lava rivers that wind down from the high slopes and pour into the crater. Under the
-- crater's mouth the forge-heart is packed with pegs, and the orb drops out through the open foot;
-- the mountain's flanks fall away from the rim to the corners with two rows of embers riding each.
-- Ash hangs in the sky over the rivers.
local function steppes()
    local list, D = {}, RIGHT - LEFT
    local river = { { 0.03, 0.14 }, { 0.09, 0.2 }, { 0.12, 0.27 }, { 0.19, 0.3 }, { 0.27, 0.33 }, { 0.32, 0.4 },
        { 0.4, 0.46 } }
    local flank = { { 0.36, 0.6 }, { 0.3, 0.66 }, { 0.22, 0.76 }, { 0.15, 0.86 }, { 0.09, 0.97 } }
    local spire = UV({ { 0.37, 0.26 }, { 0.44, 0.17 }, { 0.5, 0.09 }, { 0.56, 0.17 }, { 0.63, 0.26 } })
    -- every stroke first, so the rows and fills below keep clear of all of them
    bricks(list, spire)
    mirrored(list, function(l)
        bricks(l, UV(river))
        bricks(l, UV(flank))
    end)
    -- the rows are laid on the left and mirrored, each peg kept clear of every stroke on the board
    -- and off the wall
    mirrored(list, function(l)
        rows(l, spire, { -34, -68 }, 34, 0.04, 0.5)
        rows(l, UV(river), { -34, -68 }, 34, 0.04, 0.92)
        rows(l, UV(flank), { 34, 68 }, 34, 0.1, 0.92)
        for i = #l, 1, -1 do
            local x, y = l[i][1], l[i][2]
            if clearance(list, x, y) < Game.MIN_GAP or x > CX - 12 or x < X(0.06) then table.remove(l, i) end
        end
    end)
    -- the forge-heart: a neat grid under the crater's mouth, widening as it goes down
    local mouth = CX - X(0.36)
    fill(list, function(x, y)
        return y > Y(0.6) and y < Y(0.92) and math.abs(x - CX) < mouth - 20 + (y - Y(0.6)) * 0.4
    end, 36, 25)
    -- ash high over the rivers (never under the spire, where no orb gets in), and embers in the
    -- low ground outside the mountain, kept off the walls
    local under = within(spire)
    fill(list, function(x, y) return y < Y(0.2) and not under(x, y) end, 40, 26)
    fill(list, function(x, y) return y > Y(0.5) and y < Y(0.8) and math.abs(x - CX) > 0.32 * D
        and math.abs(x - CX) < 0.43 * D end, 40, 26)
    return list
end

-- Silithus: the hive, cells of brick standing open at the top with pegs inside each for the orb to
-- drop in among; two cells turn, tipping it out again.
local function silithus()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cells = { { 0.17, 0.2 }, { 0.5, 0.16 }, { 0.83, 0.2 }, { 0.33, 0.515, 0.6 }, { 0.67, 0.515, -0.6 },
        { 0.235, 0.8 }, { 0.5, 0.84 }, { 0.765, 0.8 } }   -- the bottom pair sit in from the corner bumpers
    -- the turning pair are drawn smaller: their corners sweep a full ring as they spin
    local function size(c) return (c[3] and 0.1 or 0.135) * D end
    for _, c in ipairs(cells) do
        local x, y, R = X(c[1]), Y(c[2]), size(c)
        local from = #list + 1
        -- a hexagon with its top side left off for a mouth and a gap at its foot
        local function at(a) return { x + math.cos(a) * R, y + math.sin(a) * R } end
        bricks(list, corners({ at(-PI / 3), at(0), at(PI / 3), { x + 0.28 * R, y + 0.87 * R } }))
        bricks(list, corners({ at(-2 * PI / 3), at(PI), at(2 * PI / 3), { x - 0.28 * R, y + 0.87 * R } }))
        list[#list + 1] = { x - 0.25 * R, y + 0.2 * R }
        list[#list + 1] = { x + 0.25 * R, y + 0.2 * R }
        list[#list + 1] = { x, y - 0.25 * R }
        if c[3] then spin(list, from, x, y, c[3]) end
    end
    fill(list, function(x, y)
        for _, c in ipairs(cells) do if near(x, y, X(c[1]), Y(c[2]), size(c) + (c[3] and 42 or 30)) then return false end end
        return true
    end, 36, 26)
    return list
end

-- Eastern Plaguelands: the gate of Stratholme, a great arch packed with the Scourge, its
-- portcullis bars rising and falling inside; headstones lean in the graveyards either side and the
-- plague cloud drifts along the top.
local function plaguelands()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cy, rx, ry = Y(0.98), 0.3 * D, 0.62 * V
    local arch = Arc(CX, cy, rx, ry)
    bricks(list, arch, PI + 0.05, 2 * PI - 0.05)
    for i, k in ipairs({ -1, 1 }) do
        local from = #list + 1
        local x = CX + k * 0.12 * D
        pegs(list, Line(x, Y(0.5), x, Y(0.72)))
        slide(list, from, 0, 0.12 * V, 0.9, i * 2.1)
    end
    fill(list, function(x, y) return ((x - CX) / (rx - 22)) ^ 2 + ((y - cy) / (ry - 22)) ^ 2 < 1 and y < Y(0.96) end, 33, 18)
    mirrored(list, function(l)
        for k, g in ipairs({ { 0.06, 0.62 }, { 0.14, 0.76 }, { 0.05, 0.9 } }) do
            bricks(l, Line(X(g[1]), Y(g[2]), X(g[1] + 0.05), Y(g[2] + 0.07)))
        end
        local from = #l + 1
        bricks(l, Wave(X(0.0), Y(0.04), X(0.32), Y(0.07), 0.025 * V, 1.5))
        slide(l, from, 0.05 * D, 0, 0.5)
    end)
    fill(list, function(x, y) return y > Y(0.2) and not (((x - CX) / (rx + 30)) ^ 2 + ((y - cy) / (ry + 30)) ^ 2 < 1) end, 38, 28)
    return list
end

-- Naxxramas, the last: the necropolis hanging upside down, tier on tier of shelves narrowing to its
-- point with a row of pegs riding each; Kel'Thuzad's rings turning over it with his phylactery
-- in their heart; the four quarters' sigils turning in the corners, each holding a peg.
local function naxxramas()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    mirrored(list, function(l)
        for k = 0, 4 do
            local y, hw = Y(0.4 + 0.12 * k), 0.44 * D * (1 - 0.17 * k)
            local shelf = Line(CX - hw, y - 24, CX - 30, y + 24)
            bricks(l, shelf)
            rows(l, shelf, { -40 }, 38, 0.1, 0.9)
        end
    end)
    local ry = Y(0.15)
    for i, r in ipairs({ 44, 86 }) do
        local from = #list + 1
        bricks(list, Arc(CX, ry, r), 0, 1.6 * PI)
        spin(list, from, CX, ry, i == 1 and 0.6 or -0.4)
    end
    list[#list + 1] = { CX, ry }
    for i, c in ipairs({ { 0.13, 0.1 }, { 0.87, 0.1 }, { 0.13, 0.88 }, { 0.87, 0.88 } }) do
        local x, y = X(c[1]), Y(c[2])
        local from = #list + 1
        bricks(list, Arc(x, y, 42), i, i + 1.5 * PI)
        list[#list + 1] = { x, y }
        spin(list, from, x, y, (i == 1 or i == 4) and 0.5 or -0.5)
    end
    fill(list, function(x, y)
        return not near(x, y, CX, ry, 110) and not near(x, y, X(0.13), Y(0.1), 62) and not near(x, y, X(0.87), Y(0.1), 62)
            and not near(x, y, X(0.13), Y(0.88), 62) and not near(x, y, X(0.87), Y(0.88), 62)
    end, 48, 30)
    return list
end

-- The duel boards (Game.DUEL_W x DUEL_H, narrower and deeper than the run's), named for where
-- players duel. Nothing on them moves: both screens play every shot from its angle alone. A ramp
-- off a wall starts flush against it (WALL_L, WALL_R), so no orb wedges in a gap there.
local function WALL_L() return 2 end
local function WALL_R() return Game.WIDTH - 2 end

-- Goldshire: the inn's arch over the road, pegs packed under it, hedgerows of pegs down either
-- side, and two ramps at the foot sloping in toward the middle.
local function goldshire()
    local list, D = {}, RIGHT - LEFT
    local cy, r = Y(0.44), 0.34 * D
    -- the arch: its top half, open at the foot
    bricks(list, Arc(CX, cy, r), PI + 0.18, 2 * PI - 0.18)
    rows(list, Arc(CX, cy, r), { -32 }, 30, PI + 0.5, 2 * PI - 0.5)
    mirrored(list, function(l)
        local ramp = Line(WALL_L(), Y(0.8), X(0.36), Y(0.95))
        bricks(l, ramp)
        rows(l, ramp, { -36 }, 34, 0.1, 0.95)
    end)
    fill(list, function(x, y)
        return (near(x, y, CX, cy + 8, r - 26) and y > cy - r + 30) or (y > Y(0.08) and y < Y(0.72) and math.abs(x - CX) > r + 24)
            or (y < Y(0.06) and math.abs(x - CX) < 0.36 * D and math.abs(x - CX) > 26)
    end, 34, 20)
    return list
end

-- Gurubashi Arena: the ring with a gate at the top and a drain at the foot, pegs crowded in the
-- pit; the stands round it in rows of pegs, and a ramp shelves in from each corner.
local function gurubashi()
    local list, D = {}, RIGHT - LEFT
    local cy, r = Y(0.42), 0.28 * D
    mirrored(list, function(l)
        -- the left wall of the ring, from beside the gate round to beside the drain
        bricks(l, Arc(CX, cy, r), PI / 2 + 0.45, 3 * PI / 2 - 0.4)
        local ramp = Line(WALL_L(), Y(0.8), X(0.3), Y(0.94))
        bricks(l, ramp)
        rows(l, ramp, { -34 }, 34, 0.1, 0.9)
    end)
    fill(list, function(x, y)
        return near(x, y, CX, cy, r - 20) or (not near(x, y, CX, cy, r + 24) and y < Y(0.74))
    end, 34, 18)
    return list
end

-- Ironforge: the Great Forge's anvil, a low ridge the orb rolls off either way, a flame of pegs
-- rising over it; under it two funnels curl in from the walls toward the middle.
local function ironforge()
    local list, D = {}, RIGHT - LEFT
    -- the anvil: one smooth ridge, so the orb rolls off its top either way
    bricks(list, Curve({ { X(0.12), Y(0.58) }, { X(0.3), Y(0.51) }, { CX, Y(0.47) }, { X(0.7), Y(0.51) }, { X(0.88), Y(0.58) } }))
    mirrored(list, function(l)
        local funnel = Curve({ { WALL_L(), Y(0.7) }, { X(0.14), Y(0.76) }, { X(0.3), Y(0.84) }, { X(0.38), Y(0.92) } })
        bricks(l, funnel)
        rows(l, funnel, { -34 }, 34, 0.1, 0.9)
    end)
    -- the flame: rows that narrow as they rise
    for k = 0, 3 do
        local y, n = Y(0.38 - 0.1 * k), 5 - k
        for i = 0, n - 1 do list[#list + 1] = { CX + (i - (n - 1) / 2) * 40, y } end
    end
    fill(list, function(x, y)
        return (y < Y(0.62) and math.abs(x - CX) > 0.3 * D)
            or (y > Y(0.58) and y < Y(0.68) and math.abs(x - CX) < 0.32 * D)
            or (y > Y(0.9) and math.abs(x - CX) > 0.16 * D)
    end, 34, 20)
    return list
end

-- The Crossroads: a signpost's diamond in the middle, open at its top and foot, pegs packed in
-- it to break into, and the open plain all round it filled in rows.
local function crossroads()
    local list, D, V = {}, RIGHT - LEFT, BOTTOM - TOP
    local cy, hw, hh = Y(0.5), 0.36 * D, 0.27 * V
    mirrored(list, function(l)
        -- the diamond's left half: in from beside the top corner, out to the left corner, back in to the foot
        bricks(l, Line(CX - 24, cy - hh + 18, CX - hw, cy))
        bricks(l, Line(CX - hw, cy + 4, CX - 28, cy + hh - 16))
    end)
    fill(list, function(x, y)
        local d = math.abs(x - CX) / hw + math.abs(y - cy) / hh
        return d < 0.7 or (d > 1.18 and y > Y(0.02))
    end, 36, 18)
    return list
end

-- Orgrimmar: the Valley of Honor's switchbacks, a ramp from each wall in turn reaching past the
-- middle, so the orb zigzags all the way down; a row of pegs above each ramp, more in the gaps.
local function orgrimmar()
    local list = {}
    for k = 0, 3 do
        local left = k % 2 == 0
        local y = Y(0.16 + 0.22 * k)
        local x0, x1 = left and WALL_L() or WALL_R(), left and X(0.66) or X(0.34)
        local ramp = Line(x0, y, x1, y + 72)
        bricks(list, ramp)
        rows(list, ramp, { left and -34 or 34 }, 32, 0.08, 0.92)
    end
    fill(list, function(x, y)
        return y < Y(0.06) or (y > Y(0.84))
    end, 34, 24)
    -- loose pegs in the turns
    for k = 0, 3 do
        local left = k % 2 == 0
        local y = Y(0.16 + 0.22 * k) + 52
        local x = left and X(0.86) or X(0.14)
        for j = 0, 1 do
            if clearance(list, x, y + j * 30) >= Game.MIN_GAP then list[#list + 1] = { x, y + j * 30 } end
        end
    end
    return list
end

Game.DUEL_BOARDS = {
    { key = "goldshire", make = goldshire },   { key = "gurubashi", make = gurubashi },
    { key = "ironforge", make = ironforge },   { key = "crossroads", make = crossroads },
    { key = "orgrimmar", make = orgrimmar },
}
local DUEL_BOARD = {}
for _, b in ipairs(Game.DUEL_BOARDS) do DUEL_BOARD[b.key] = b end

-- in the order the run meets them, levelling from Durotar to Naxxramas
Game.BOARDS = {
    { key = "durotar", make = durotar },           { key = "elwynn", make = elwynn },
    { key = "barrens", make = barrens },           { key = "westfall", make = westfall },
    { key = "stranglethorn", make = stranglethorn }, { key = "needles", make = needles },
    { key = "tanaris", make = tanaris },           { key = "searing", make = searing },
    { key = "ungoro", make = ungoro },             { key = "felwood", make = felwood },
    { key = "winterspring", make = winterspring }, { key = "steppes", make = steppes },
    { key = "silithus", make = silithus },         { key = "plaguelands", make = plaguelands },
    { key = "naxxramas", make = naxxramas },
}

-- Measure out the playing area for the field as it is now (Game.Resize), before a board is drawn.
function Game.FitBoard()
    if Game.duelSize then
        -- a duel board: no bucket at the foot, so the pegs reach further down
        -- (in far enough from the walls that the orb passes between a wall and a peg, never wedges)
        LEFT, RIGHT = 32, Game.WIDTH - 32
        TOP, BOTTOM = Game.CEILING + 50, Game.HEIGHT - 34
        CX = Game.WIDTH / 2
        return
    end
    LEFT, RIGHT = 26, Game.WIDTH - 26
    TOP = Game.CEILING + math.floor(67 * Game.SCALE + 0.5)
    BOTTOM = Game.HEIGHT - math.floor(62 * Game.SCALE + 0.5)
    CX = Game.WIDTH / 2
end

-- Pegs must not overlap, nor crowd one another so the orb cannot pass.
-- Bricks of one curve may touch end to end; anything else keeps clear.
-- Bricks come first in each list, so a peg in their way is the one dropped.
local function tidy(points)
    local out = {}
    -- bricks first, so a peg in a brick's way is the one dropped
    local ordered = {}
    for _, p in ipairs(points) do if p[3] then ordered[#ordered + 1] = p end end
    for _, p in ipairs(points) do if not p[3] then ordered[#ordered + 1] = p end end
    -- the pegs of a strand are linked, each to the next (by its place in the list): the orb
    -- rolls along the pair as one. A peg dropped leaves a gap the orb can fall through.
    local last, first, near = {}, {}, (1.5 * Game.STRAND) ^ 2
    for _, p in ipairs(ordered) do
        local cand = { x = p[1], y = p[2], angle = p[3], move = p[5], len = p[6] }
        local r = cand.angle and Game.BRICK_R or Game.PEG_R
        local ok = cand.y > TOP - 14 and cand.x > r + 2 and cand.x < Game.WIDTH - r - 2 and cand.y < Game.HEIGHT - 40
        for _, q in ipairs(out) do
            if not ok then break end
            local same = p[4] and p[4] == q.group
            -- (bricks round a tight bend overlap a little at their ends)
            if gap(cand, q) < (same and -9 or Game.MIN_GAP) then ok = false end
        end
        if ok then
            cand.group = p[4]
            -- a brick's direction, worked out once rather than on every physics step
            if cand.angle then cand.ux, cand.uy = math.cos(cand.angle), math.sin(cand.angle)
            elseif p[4] then
                local prev = last[p[4]]
                if prev and (out[prev].x - cand.x) ^ 2 + (out[prev].y - cand.y) ^ 2 < near then out[prev].link = #out + 1 end
                last[p[4]], first[p[4]] = #out + 1, first[p[4]] or #out + 1
            end
            out[#out + 1] = cand
        end
    end
    -- a ring closes: its last peg links back to its first
    for g, i in pairs(last) do
        local a, b = out[i], out[first[g]]
        if i ~= first[g] and not a.link and b.link ~= i and (a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 < near then a.link = first[g] end
    end
    -- bricks of one curve meeting end to end are joined there (see Game.Nearest)
    local ends = {}
    for i, p in ipairs(out) do
        if p.angle and p.group then
            local h = (p.len or Game.BRICK_LEN) / 2
            local g = ends[p.group] or {}
            ends[p.group] = g
            g[#g + 1] = { i, p.x - p.ux * h, p.y - p.uy * h, "ja" }
            g[#g + 1] = { i, p.x + p.ux * h, p.y + p.uy * h, "jb" }
        end
    end
    for _, g in pairs(ends) do
        for m = 1, #g do
            for n = m + 1, #g do
                local e, f = g[m], g[n]
                if e[1] ~= f[1] and (e[2] - f[2]) ^ 2 + (e[3] - f[3]) ^ 2 < 25 then
                    out[e[1]][e[4]], out[f[1]][f[4]] = f[1], e[1]
                end
            end
        end
    end
    return out
end
Game.Tidy = tidy

------------------------------------------------------------------------
-- Setup
------------------------------------------------------------------------
-- opts: { master = one of Game.MASTERS, classic = true for Classic mode }
function Game.New(random, opts)
    local g = setmetatable({}, Game)
    g.random = random or math.random
    g.onEvent = function() end
    g:Configure(opts)
    g:Reset()
    return g
end

function Game:Configure(opts)
    opts = opts or {}
    self.master = MASTER_SET[opts.master] and opts.master or "pyromancer"
    -- a duel (opts.duel = { maps = { board keys in the order they come } }) plays by Classic's rules
    self.duel = opts.duel
    self.classic = (opts.classic or opts.duel) and true or false
    -- Classic's level select (opts.board = an index in Game.BOARDS): that one board alone,
    -- played as the run would meet it (its field, orbs and legendaries); clearing it wins
    self.single = (self.classic and not opts.duel and Game.BOARDS[opts.board or 0]) and opts.board or nil
    -- a run's first board is dealt from this seed, so leaving and starting over brings the same
    -- board back (no fishing for a good start); the host moves it on once that board is cleared
    self.firstSeed = not opts.duel and not self.single and tonumber(opts.firstSeed) or nil
end

-- Classic mode: the orbs a board starts with.
function Game.ClassicOrbs(level)
    local n = Game.CLASSIC_ORBS[1][2]
    for _, step in ipairs(Game.CLASSIC_ORBS) do if level >= step[1] then n = step[2] end end
    return n
end

-- How many times this run has taken buff `key`.
function Game:Rank(key)
    local b = BUFF_BY_KEY[key]
    return b and math.min(b.max, (self.buffs and self.buffs[key]) or 0) or 0
end

function Game:Emit(name, data) self.onEvent(name, data) end

function Game:Reset()
    self.state = "AIM"
    self.score = 0
    self.level = (self.single or 1) - 1      -- (a single board starts at its own level)
    self.time = 0
    self.runTime = 0                         -- seconds of play this run (the screen adds to it; saved with the run)
    self.bucketX, self.bucketDir, self.bucketT = Game.WIDTH / 2, 1, 0
    self.buffs, self.offer, self.slotBuys = {}, nil, 0
    self.buffOrder, self.runShots, self.runPegs, self.streak = {}, 0, 0, 0
    self.rerolls = Game.REROLLS
    self.runEnchanted = 0
    self.fade, self.skips, self.catches, self.quiet = {}, 0, 0, 0
    self.credit, self.soldCredit, self.boardCredit = {}, {}, 0
    self.orbCredit, self.pegCredit, self.procCredit = {}, {}, {}
    self.modStats = {}
    -- what buffs keep: a buff's extra sell value, a scaling buff's gains so far
    self.sellBonus, self.grow = {}, {}
    self.runSold, self.runRerolls = 0, 0
    self.soldKeys = {}
    self.runShattered, self.runLucky, self.runEnhancedLit, self.runMade = 0, 0, 0, 0
    self.bag, self.shop = {}, nil
    self.rumSpoiled = false
    self.readyAt = 0
    self.stage = nil
    self.balls = {}
    if self.firstSeed then
        local keep = self.random
        self.random = Game.Seeded(self.firstSeed)
        self:NextBoard()
        self.random = keep
    else
        self:NextBoard()
    end
    self.bucketW = self:BucketWidth()
end

-- The run as it stands, to carry on from later: every plain value, and the
-- pegs, buffs and offer. Only while aiming or choosing a buff: nothing is in
-- the air then. (The pegs' pictures, kept on them by the screen, are left out.)
local function plainCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do
        if k ~= "v" and type(x) ~= "function" and type(x) ~= "userdata" then t[k] = plainCopy(x) end
    end
    return t
end
local SNAP_TABLES = { "buffs", "buffOrder", "offer", "shopUpgraded", "styles", "pegs", "fade", "credit", "soldCredit", "orbCredit", "pegCredit", "procCredit", "sellBonus", "grow", "bag", "shop", "boardSnap", "modStats" }
function Game:Snapshot()
    if self.state ~= "AIM" and self.state ~= "BUFF" then return nil end
    local snap = {}
    for k, v in pairs(self) do
        local t = type(v)
        if t == "number" or t == "string" or t == "boolean" then snap[k] = v end
    end
    for _, k in ipairs(SNAP_TABLES) do
        if self[k] then snap[k] = plainCopy(self[k]) end
    end
    return snap
end

-- Buffs a saved run may name by an older key, and the buff each is now.
Game.RENAMED = {
    blacklabel = "windseeker", thunderfury = "lightshield", ironfoe = "mirrorimage", blastwave = "bigironbomb",
    quelserrar = "defensivestance", nexuscrystal = "eternalessence", mirror = "nexusgem", arcaneexplosion = "handofrag",
    sulfuron = "goblinbumpers", transmute = "atieshstaff",
    flurry = "thrashblade", swordspec = "justice", echolight = "flurryaxe", thrash = "thrashblade", brutality = "demolisher",
}
local ENHANCEMENT_SET = {}
for _, kind in ipairs(Game.ENHANCEMENTS) do ENHANCEMENT_SET[kind] = true end
local RENAMED_BY_KEY = { "buffs", "fade", "credit", "soldCredit", "orbCredit", "pegCredit", "procCredit", "sellBonus", "grow" }
-- A restored run's buffs under their keys now.
function Game:RenameBuffs()
    local R = Game.RENAMED
    for _, name in ipairs(RENAMED_BY_KEY) do
        local t = self[name]
        if t then
            for old, new in pairs(R) do
                if t[old] ~= nil then
                    if t[new] == nil then t[new] = t[old] end
                    t[old] = nil
                end
            end
        end
    end
    for _, name in ipairs({ "buffOrder", "offer" }) do
        local list = self[name]
        if list then
            local out, seen = {}, {}
            for _, k in ipairs(list) do
                k = R[k] or k
                if not seen[k] then seen[k] = true; out[#out + 1] = k end
            end
            self[name] = out
        end
    end
end

-- Put a snapshot back: the board as it was, pegs lit or not.
function Game:Restore(snap)
    self:Reset()
    for k, v in pairs(snap) do
        if type(v) ~= "table" then self[k] = v end
    end
    for _, k in ipairs(SNAP_TABLES) do
        self[k] = snap[k] and plainCopy(snap[k]) or nil
    end
    self.buffs, self.buffOrder, self.fade = self.buffs or {}, self.buffOrder or {}, self.fade or {}
    self.credit, self.soldCredit = self.credit or {}, self.soldCredit or {}
    self.orbCredit = self.orbCredit or {}
    self.pegCredit = self.pegCredit or {}
    self.procCredit = self.procCredit or {}
    self.modStats = self.modStats or {}
    self.sellBonus, self.grow = self.sellBonus or {}, self.grow or {}
    self.bag = self.bag or {}
    self:RenameBuffs()
    -- enhancements a saved run had that are no longer in the game: out of the bag, off the board,
    -- off the shop's shelf
    for kind in pairs(self.bag) do
        if not ENHANCEMENT_SET[kind] then self.bag[kind] = nil end
    end
    for _, p in ipairs(self.pegs or {}) do
        if p.mod and not ENHANCEMENT_SET[p.mod] then p.mod, p.modBy = nil, nil end
    end
    for i = #(self.shop or {}), 1, -1 do
        if not ENHANCEMENT_SET[self.shop[i].kind] then table.remove(self.shop, i) end
    end
    -- buffs a saved run held that are no longer in the game are dropped
    for key in pairs(self.buffs) do
        if not BUFF_BY_KEY[key] then self.buffs[key] = nil end
    end
    if self.offer then
        local offer = {}
        for _, key in ipairs(self.offer) do if BUFF_BY_KEY[key] then offer[#offer + 1] = key end end
        self.offer = offer
    end
    self.score, self.boardStart = Game.Finite(self.score or 0), Game.Finite(self.boardStart or 0)
    self.balls, self.missiles, self.lastStruck = {}, {}, nil
    self.stage = self.stage or 1
    Game.Resize(self.stage)
    self.movers = {}
    for _, p in ipairs(self.pegs) do
        if p.move then self.movers[#self.movers + 1] = p end
    end
    self.readyAt = self.time
    self.pegsVersion = (self.pegsVersion or 0) + 1
    self.state = snap.state == "BUFF" and "BUFF" or "AIM"
    if (self.orbs or 0) <= 0 then self.orbs = 1 end      -- a run saved with no orbs could never end
    self.bucketW = self:BucketWidth()
end

function Game:NextBoard()
    self.level = self.level + 1
    self.boardCables = nil
    -- the first board starts full; after that the orbs left over carry on,
    -- topped up with a few fresh ones, so good play takes the run deeper
    if self.duel then
        -- a fresh board carries on with the orbs held
        self.refill = 0
        if self.level == 1 then self.orbs = Game.DUEL_ORBS end
    elseif self.classic then
        self.refill = Game.ClassicOrbs(self.level)
        self.orbs = self.refill
    elseif self.level == 1 then
        self.orbs = Game.BALLS
    else
        -- (already paid when the last board cleared. A buff bought since can add to them; one that
        -- lowers the refill starts with the next board, so the shop can't spend a run down to nothing)
        self.refill = self:Refill(self.level)
        self.orbs = math.min(Game.MAX_ORBS, self.orbs + math.max(0, self.refill - (self.refillPaid or 0)))
        self.refillPaid = nil
        -- the backpacks' share of those fresh orbs, for their tooltips
        local c = self.orbCredit
        for _, key in ipairs({ "runecloth", "bag", "bottomless", "onyxiabag" }) do
            if self:Rank(key) > 0 then c[key] = (c[key] or 0) + V(key); self:CreditProc(key) end
        end
    end
    self.missiles, self.fireballs, self.exploding = {}, 0, false
    self.whirlwinds, self.whirlwindsNext = 0, 0      -- banked Whirlwinds stay with their board
    self.soulstones, self.minds, self.mindsNext, self.mindShot = 0, 0, 0, false   -- banked Mind Controls stay with their board
    self.shieldUsed, self.stoneUsed = false, false
    self.streak = 0                 -- Killing Spree: shots in a row that lit a legendary
    self.shotScore, self.shotHits = 0, 0
    self.shotChips, self.shotMult, self.shotTape = 0, nil, nil
    self.boardLit, self.orderDone = 0, false
    self:BoardStartBuffs()
    -- the field grows as the run goes deeper: a new stage, a bigger field, the bucket back mid-way
    local stage = Game.StageOf(self.level)
    if self.duel then
        self.stage = 1
        Game.ResizeDuel()
        self.bucketX, self.bucketT = Game.WIDTH / 2, 0
    elseif stage ~= self.stage then
        self.stage = stage
        Game.Resize(stage)
        self.bucketX, self.bucketT = Game.WIDTH / 2, 0
        self.bucketW = self:BucketWidth()
    end
    Game.FitBoard()
    local board = Game.BOARDS[(self.level - 1) % #Game.BOARDS + 1]
    if self.duel then
        local maps = self.duel.maps or {}
        board = DUEL_BOARD[maps[(self.level - 1) % math.max(1, #maps) + 1]] or Game.DUEL_BOARDS[1]
    end
    self.boardKey = board.key
    local pegs = tidy(board.make(self.random))
    -- a small mirrored jitter on later passes, so a repeat is not identical
    -- (moving pieces keep to their turn)
    if self.level > #Game.BOARDS and not self.duel then
        local dx = (self.random() - 0.5) * 10
        for _, p in ipairs(pegs) do
            if not p.move then p.x = p.x + dx * (p.x < Game.WIDTH / 2 and 1 or -1) end
        end
    end
    -- moving pieces remember where they start
    self.movers = {}
    for _, p in ipairs(pegs) do
        local m = p.move
        if m then
            if m[1] == "spin" then
                p.r = math.sqrt((p.x - m[2]) ^ 2 + (p.y - m[3]) ^ 2)
                p.a0 = math.atan2(p.y - m[3], p.x - m[2])
                p.ang0 = p.angle
            else
                p.bx, p.by = p.x, p.y
            end
            self.movers[#self.movers + 1] = p
        end
    end
    self.moveT = 0
    for _, p in ipairs(pegs) do p.kind, p.lit, p.gone = "blue", false, false end
    -- orange pegs: up to 25, about a third of the board; then the greens
    local order = {}
    for i = 1, #pegs do order[i] = i end
    for i = #order, 2, -1 do
        local j = math.floor(self.random() * i) + 1
        order[i], order[j] = order[j], order[i]
    end
    -- buried pieces go to the back of the draw, so they are never legendary while open ones are left
    local buried = Game.Buried(pegs, not self.duel and board.key)
    local open, deep = {}, {}
    for _, i in ipairs(order) do
        if buried[i] then deep[#deep + 1] = i else open[#open + 1] = i end
    end
    for _, i in ipairs(deep) do open[#open + 1] = i end
    order = open
    local share = math.min(Game.ORANGE_SHARE, Game.ORANGE_FIRST + Game.ORANGE_STEP * (self.level - 1))
    local oranges = math.min(Game.ORANGE_MAX, math.max(5, math.floor(#pegs * share)))
    if self.duel then oranges = math.min(Game.DUEL_ORANGES, math.floor(#pegs / 3)) end
    self.boardStart, self.freeGiven = self.score, 0
    self.boardPegs = #pegs
    for k = 1, oranges do pegs[order[k]].kind = "orange" end
    local greens = Game.GREENS
    -- rare pegs keep apart: each takes the first candidate (in shuffled order) at least
    -- a gap from every rare already placed; the gap eases off if the board runs out of room
    local pool = {}
    for k = oranges + 1, #order do pool[#pool + 1] = pegs[order[k]] end
    local placed, gap = {}, Game.GREEN_GAP
    while #placed < greens and #pool > 0 do
        local pick
        for i, p in ipairs(pool) do
            local ok = true
            for _, q in ipairs(placed) do
                if (p.x - q.x) ^ 2 + (p.y - q.y) ^ 2 < gap * gap then ok = false; break end
            end
            if ok then pick = i; break end
        end
        if pick then
            local p = table.remove(pool, pick)
            p.kind = "green"
            placed[#placed + 1] = p
        elseif gap > 0 then
            gap = gap - 10 -- nothing fits: relax the gap and look again
            if gap < 0 then gap = 0 end
        else
            break
        end
    end
    -- Hunter's Mark: one legendary is Marked
    if self:Rank("mark") > 0 then
        for i = 1, oranges do
            local peg = pegs[order[i]]
            if not peg.angle then peg.marked = true; break end
        end
    end
    self.boardShots = 0
    self.comboOrb = false
    self.pegs = pegs
    -- the bag: every enhanced peg the run owns, onto pegs at random
    for _, kind in ipairs(Game.ENHANCEMENTS) do
        for _, p in ipairs(self:EnhanceTargets(self.bag[kind] or 0, kind)) do p.mod = kind end
    end
    -- Fiery Weapon: rare pegs come Fiery; Lightning Speed: Neutral pegs (every kind,
    -- so the epic peg too) come Mongoose. After the bag so Neutral pegs are known.
    for _, p in ipairs(pegs) do
        if self:Rank("holofield") > 0 and self:Is(p, "green") then self:AddEnchant(p, "fiery", "holofield") end
        if self:Rank("showcase") > 0 and p.mod == "neutral" then self:AddEnchant(p, "mongoose", "showcase") end
    end
    self.boardEnchanted, self.boardTransmuted = 0, false
    self.pegsVersion = (self.pegsVersion or 0) + 1
    self.orangeTotal = oranges
    self.orangeHit = 0
    -- Titanic Leggings keeps half of what it built last board
    if self.grow and self.grow.converter then self.grow.converter = self.grow.converter * Game.CONVERTER_KEEP end
    self.state = "AIM"
    self:MovePegs(0)
    self:PickPurple()
    -- Classic mode: the board as it starts, to try again from when the orbs run out
    if self.classic and not self.duel then
        self.boardSnap = nil
        self.retries = 0
        self.boardSnap = self:Snapshot()
    end
    self:Emit("board", { level = self.level })
    -- a duel board cleared on the last orb: the fresh board comes, but the duellist is done
    if self.duel and self.orbs <= 0 then
        self.state = "OVER"
        self:Emit("over", { score = self.score, level = self.level })
    end
end

-- Classic mode: a board can be tried again this many times before the run is lost.
Game.MAX_RETRIES = 2

function Game:CanRetry()
    local snap = self.boardSnap
    return self.classic and snap ~= nil and (snap.retries or 0) < Game.MAX_RETRIES
end

-- Classic mode: back to the start of the board the orbs ran out on, its score with it.
function Game:RetryBoard()
    local snap = self.boardSnap
    if not self:CanRetry() then return false end
    snap.retries = (snap.retries or 0) + 1
    self:Restore(snap)
    self.boardSnap = snap
    return true
end

-- The enhancement makers: { buff, enhancement }. Philosopher's Stone rolls its own.
Game.MAKERS = {
    { "dust", "neutral" }, { "sharpstone", "sharpened" }, { "weightstone", "weighted" }, { "crystalvial", "glass" },
    { "thoriumbar", "steel" }, { "rabbit", "lucky" }, { "bomb", "bomb" },
}

-- What the buffs do as a board starts, before its pegs are laid: the board's wanted
-- shapes, and Nature's Swiftness's gain.
function Game:BoardStartBuffs()
    -- the wanted shape: a shape to make this board
    self.orderShape = self:WantedKey() and Game.SHAPES[math.floor(self.random() * #Game.SHAPES) + 1] or nil
    -- Head of Nefarian: two more shapes, all three different
    self.orderShape2, self.orderShape3 = nil, nil
    if self.orderShape and self:Rank("headnefarian") > 0 then
        local rest = {}
        for _, s in ipairs(Game.SHAPES) do if s ~= self.orderShape then rest[#rest + 1] = s end end
        self.orderShape2 = table.remove(rest, math.floor(self.random() * #rest) + 1)
        self.orderShape3 = table.remove(rest, math.floor(self.random() * #rest) + 1)
    end
    -- Nature's Swiftness: Growth gains more for each few Echoes last board
    local extra = self:Rank("echogrowth") > 0 and math.floor((self.boardEchoes or 0) / V("echogrowth")) or 0
    self.boardEchoes = 0
    if extra > 0 then
        for _, key in ipairs(Game.GROWERS) do
            if self:Rank(key) > 0 then
                self:Grow(key, extra)
                self:Emit("growth", { key = key })
            end
        end
    end
end

-- What a grower starts with, taken fresh: GROWTH_HEAD_START shots' worth.
function Game:GrowthHeadStart(key)
    for _, k in ipairs(Game.GROWERS) do
        if k == key then
            self.grow[key] = (self.grow[key] or 0) + Game.GROWTH_HEAD_START
            return
        end
    end
end

-- What a held grower pays now, one value per line of its text: Base on each peg, then
-- Mult, then the x (Ancient Petrified Leaf: its Mult alone).
function Game:GrowthNow(key)
    local g = self:Grown(key)
    if key == "petrifiedleaf" then return { math.floor(g / V(key)) } end
    local at = Game.LADDER_OF[key] and Game.LADDER_OF[key][2] or 1
    local out = { Game.GROWTH_BASE * math.floor(g / V(key)) }
    if at >= 2 then out[2] = math.floor(g / V(key, 2)) end
    if at >= 3 then out[3] = 1 + g / V(key, 3) end
    return out
end

-- The growers' Growth rises, every shot.
function Game:GrowShot()
    for _, key in ipairs(Game.GROWERS) do
        if self:Rank(key) > 0 then
            local at = Game.GROWTH_RATE[key]
            self:Grow(key, at and V(key, at) or 1)
            self:Emit("growth", { key = key })
        end
    end
end

-- Fresh orbs added to those left over when a board is cleared.
function Game:Refill(level)
    level = level or self.level
    if self.classic then return Game.ClassicOrbs(level) end
    local n = Game.REFILL[1][2]
    for _, step in ipairs(Game.REFILL) do if level >= step[1] then n = step[2] end end
    for _, key in ipairs({ "runecloth", "bag", "bottomless", "onyxiabag" }) do n = n + (self:Rank(key) > 0 and V(key) or 0) end
    n = n - (self:Rank("dragongun") > 0 and V("dragongun", 2) or 0)
    return math.max(1, n)
end

-- An orb caught in the bucket: it comes back, and the shot is a Catch.
function Game:CatchOrb()
    self.orbs = self.orbs + 1
    self.shotCatch = true
    -- the mana potions: a catch pays more
    local key = self:OrbRung(1)
    if key then
        self:GiveOrbs(key, V(key))
        self:Emit("orbs", { key = key, orbs = V(key) })
    end
end

-- Turning rings and sliding rows: where each moving piece is, `dt` on.
function Game:MovePegs(dt)
    if #self.movers == 0 then return end
    self.moveT = self.moveT + dt
    local t = self.moveT
    for _, p in ipairs(self.movers) do
        local m = p.move
        if m[1] == "spin" then
            local a = p.a0 + m[4] * t
            p.x, p.y = m[2] + math.cos(a) * p.r, m[3] + math.sin(a) * p.r
            if p.ang0 then
                p.angle = p.ang0 + m[4] * t
                p.ux, p.uy = math.cos(p.angle), math.sin(p.angle)
            end
        else
            local f = math.sin(t * m[4] + m[5])
            p.x, p.y = p.bx + m[2] * f, p.by + m[3] * f
        end
    end
end

-- One blue peg each shot is purple.
function Game:PickPurple()
    local blues = {}
    for _, p in ipairs(self.pegs) do
        if p.kind == "purple" then
            p.kind = "blue"
            if p.showcase then self:DropEnchant(p, "mongoose"); p.showcase = nil end
        end
        if p.kind == "blue" and not p.mod and not p.gone and not p.lit then blues[#blues + 1] = p end
    end
    if #blues > 0 then
        local purple = blues[math.floor(self.random() * #blues) + 1]
        purple.kind = "purple"
        -- Lightning Speed: the epic peg is Mongoose
        if self:Rank("showcase") > 0 and self:AddEnchant(purple, "mongoose", "showcase") then purple.showcase = true end
    end
end

function Game:OrangesLeft()
    local n = 0
    for _, p in ipairs(self.pegs) do
        if p.kind == "orange" and not p.gone and not p.lit then n = n + 1 end
    end
    return n
end

function Game:Multiplier()
    local share = self.orangeTotal > 0 and self.orangeHit / self.orangeTotal or 0
    for _, m in ipairs(Game.MULTIPLIERS) do
        if share >= m[1] then return m[2] end
    end
    return 1
end

-- Whether the aim guide shows the whole path: Flare, near the end of a board.
function Game:FullGuide()
    return self:Rank("flare") > 0 and (self.orangeTotal or 0) - (self.orangeHit or 0) <= Game.FLARE
end

------------------------------------------------------------------------
-- Aiming
------------------------------------------------------------------------
function Game.ClampAngle(a)
    return math.max(-Game.MAX_ANGLE, math.min(Game.MAX_ANGLE, a))
end

-- The angle (from straight down) that points the cannon at field point x, y.
function Game.AngleTo(x, y)
    local dx, dy = x - Game.LAUNCH_X, math.max(1, y - Game.LAUNCH_Y)
    return Game.ClampAngle(math.atan2(dx, dy))
end

------------------------------------------------------------------------
-- Shooting
------------------------------------------------------------------------
local function newBall(x, y, vx, vy)
    return { x = x, y = y, vx = vx, vy = vy, still = 0, sx = x, sy = y, path = 0 }
end

function Game:Shoot(angle)
    if self.state ~= "AIM" or self.orbs <= 0 then return false end
    angle = Game.ClampAngle(angle)
    self.boardShots = (self.boardShots or 0) + 1
    self.orbs = self.orbs - 1
    -- Whirlwinds banked last shot are ready for this one
    self.whirlwinds, self.whirlwindsNext = (self.whirlwinds or 0) + (self.whirlwindsNext or 0), 0
    -- Mind Control: one banked charge makes this whole shot magnetic
    self.minds, self.mindsNext = (self.minds or 0) + (self.mindsNext or 0), 0
    self.mindShot = self.minds > 0
    if self.mindShot then self.minds = self.minds - 1 end
    self.runShots = (self.runShots or 0) + 1
    local speed = self:LaunchSpeed()
    self.balls = { newBall(Game.LAUNCH_X, Game.LAUNCH_Y, math.sin(angle) * speed, math.cos(angle) * speed) }
    self.balls[1].shot = true     -- the shot's own orb (every orb made after it looks generic)
    self.shotScore, self.shotHits, self.shotStruck = 0, 0, nil
    -- Classic mode: the free-orb marks are counted afresh each shot
    if self.classic then self.shotStartScore, self.freeGiven = self.score, 0 end
    self.shotChips, self.shotMult = 0, nil       -- the shot's Base builds as it goes
    -- the running Mult: the board multiplier and the shot-start buffs, then each peg's +Mult and x as it lights
    self.shotStartSteps = {}
    if not self.classic then self:StartMult(self.shotStartSteps) end
    self.shotRun = self:ShotStartMult()
    -- the shot's score, step by step with the buffs behind each, for the score shares
    self.shotTape = nil
    if not self.classic then
        self.shotTape = { { "a", self:Multiplier() } }
        for _, st in ipairs(self.shotStartSteps) do self:Tape("a", st.value, st.key) end
    end
    self.orangeRun, self.styles, self.mirrored = 0, {}, false
    self.orangeStart, self.orangeStruck = self:OrangesLeft(), 0      -- Orange Attack counts from here
    self.multiShots = 0
    self.shotOrange = false
    self.shotBombed, self.lastStruck = false, nil
    self.shotOranges, self.shotBlast = 0, false
    self.shotWalls, self.shotPurple, self.shotTime, self.shotCatch = 0, false, 0, false
    self.shotMarked, self.shotBalls, self.shotActs = false, 1, {}
    self.shotFever = nil
    self.shotEnchanted, self.shotTransmute = 0, 0
    self.shotBlasts, self.shotIronfoe, self.shotProcs = 0, 0, 0
    self.shotStrikes, self.shotCleave, self.shotEchoBlasts, self.shotFirelord = 0, 0, 0, nil
    self.shotBlastLit, self.shotSharpened, self.shotNeutral = 0, 0, 0
    self.shotFocus = nil
    self.shotFirst, self.shotFirstPeg = nil, nil
    self.combo, self.shotCombo = 0, 0
    self.reflectFrom = nil
    -- what the shot's conditions read, fixed as the orb leaves
    self.shotOrbs, self.shotRunPegs, self.shotRunEnchanted = self.orbs, self.runPegs or 0, self.runEnchanted or 0
    self.shotStanding = self:PegsStanding()
    self.shotEnchStanding = self:EnchantedStanding()
    self.stepDebt = 0
    self.state = "FLYING"
    self:Emit("shoot", { angle = angle, start = self.shotStartSteps, run = self.shotRun })
    self:MakerShotStart()
    self:SchoolShotStart()
    return true
end

-- The Strike and Explode baselines, as the orb leaves (legendaries are spared).
Game.SHOT_STRIKES = { "hamstring", "kick", "bladeflurry", "stormstrike", "windseeker" }
function Game:SchoolShotStart()
    for _, key in ipairs(Game.SHOT_STRIKES) do
        if self:Rank(key) > 0 then
            -- every peg of the Strike is its own random pick, from anywhere on the board (bricks too)
            local hit = {}
            for _ = 1, V(key) + Game.EARTHSHAKER * self:Rank("earthshaker") do
                local pool = {}
                for _, p in ipairs(self.pegs or {}) do
                    if not p.lit and not p.gone and p.kind ~= "orange" and not hit[p] then pool[#pool + 1] = p end
                end
                if #pool == 0 then break end
                local p = pool[math.floor(self.random() * #pool) + 1]
                hit[p] = true
                self:Emit("proc", { key = key, x = p.x, y = p.y, strike = true })
                self:StrikeHit(p)
            end
        end
    end
    self.schoolShots = (self.schoolShots or 0) + 1
    self:GrowShot()
    for _, key in ipairs({ "fireblast", "flameshock", "bigironbomb", "rainoffire", "shadowflame" }) do
        if self:Rank(key) > 0 and self.schoolShots % V(key) == 0 then
            -- Staff of the Shadow Flame: more rings, and its blasts light legendaries too
            local flame = key == "shadowflame"
            for _ = 1, V(key, 2) do
                local p = self:RandomStanding(true)
                if p then self:Detonate(p, Game.SCHOOL_BLAST_R, key, flame and V(key, 3) or 1, flame) end
            end
        end
    end
end

-- How many times an Active works a shot.
function Game:ActiveUses()
    return 1
end

-- How fast the orb leaves the cannon.
function Game:LaunchSpeed()
    return Game.SPEED
end

-- The actives held that this shot has not used yet, in the order taken.
function Game:ActivesReady()
    local ready = {}
    if self.state ~= "FLYING" then return ready end
    for _, key in ipairs(self:Order()) do
        if BUFF_BY_KEY[key].active and ((self.shotActs or {})[key] or 0) < self:ActiveUses() then
            ready[#ready + 1] = key
        end
    end
    return ready
end

-- The button let go: a held active (Phase Shift) ends at once.
function Game:ReleaseAct()
    for _, ball in ipairs(self.balls) do
        if ball.phaseHeld then
            ball.phaseHeld = nil
            if ball.phase and ball.phase > 0 then ball.phase = 0 end
        end
    end
end

-- A click while the orb flies: the next active ready goes off. (x, y) is the
-- cursor on the field. Returns the active used, or nil.
function Game:Act(x, y)
    local key = self:ActivesReady()[1]
    local ball = self.balls[1]
    if not key or not ball then return end
    self.shotActs[key] = (self.shotActs[key] or 0) + 1
    if key == "blink" then
        -- Blink: the orb is simply somewhere else, a fixed step toward the cursor
        -- (skipping whatever lies between; its speed is untouched)
        local dx, dy = (x or ball.x) - ball.x, (y or ball.y) - ball.y
        local d = math.sqrt(dx * dx + dy * dy)
        local step = math.min(d, Game.BLINK_DIST)
        local fromX, fromY = ball.x, ball.y
        if d > 0 then
            local r = Game.BALL_R
            ball.x = math.max(Game.WALL_INSET + r, math.min(Game.WIDTH - Game.WALL_INSET - r, ball.x + dx / d * step))
            ball.y = math.max(Game.CEILING + r, math.min(Game.HEIGHT - r, ball.y + dy / d * step))
        end
        ball.run, ball.wall = 0, false
        self:Emit("blink", { x = fromX, y = fromY, toX = ball.x, toY = ball.y })
    elseif key == "charge" then
        -- Charge: the orb rushes toward the cursor
        local dx, dy = (x or ball.x) - ball.x, (y or ball.y) - ball.y
        local d = math.max(1, math.sqrt(dx * dx + dy * dy))
        ball.vx, ball.vy = dx / d * Game.CHARGE_SPEED, dy / d * Game.CHARGE_SPEED
    elseif key == "deathray" then
        -- Gnomish Death Ray: Strike(N) straight down: the first pegs below the orb light
        -- (legendaries included)
        local hit = self:RayTargets(ball)
        self:Emit("deathray", { x = ball.x, y = ball.y, to = hit[#hit] and hit[#hit].y })
        for _, p in ipairs(hit) do self:StrikeHit(p) end
    elseif key == "handofrag" then
        -- Sulfuras: every peg around the orb lights
        self:Blast({ x = ball.x, y = ball.y }, Game.ARCANE_R, "arcane", 1)
    elseif key == "phaseshift" then
        -- Phase Shift: for a moment the orb passes through pegs, lighting each it passes
        ball.phase = Game.PHASE_TIME
        ball.phaseHeld = true
    end
    self:Emit("active", { key = key, x = ball.x, y = ball.y })
    return key
end

------------------------------------------------------------------------
-- Scoring: a shot scores Base x Mult, built as it goes.
--   1. Each peg as it lights (PegCount, once more for each Echo): its points, its
--      enhancement, its enchantment, then the PEG buffs. Its Base joins the shot's
--      Base; its +Mult joins the running Mult (shotRun), and then its x's multiply it.
--      The board multiplier and the START buffs' +Mult start the running Mult, and a rise
--      in the board multiplier mid-shot adds on.
--   2. The shot's end: Steel pegs still standing multiply the running Mult (RunMult).
--   3. The buffs at the shot's end: BASE buffs add Base, MULT buffs add to the Mult,
--      then the TIMES buffs' x's, ADDED together (two x3 make x5: each adds what it gives above x1), multiply it.
-- An Enchanted buff adds its enchantment with the buffs at the shot's end.
------------------------------------------------------------------------
local Ctx = {}
Ctx.__index = Ctx
-- the three moves a shot-end buff makes (each also notes itself for the tooltip); the
-- x buffs only gather in `c.x` until Ctx.close multiplies it in: each adds what it gives
-- above x1 (x2 and x3 make x4; a scaling x still at x1 adds nothing)
function Ctx.flat(c, n, key)
    if n == 0 then return end
    c.base = c.base + n
    if c.steps then c.steps[#c.steps + 1] = { key = key, kind = "flat", value = n } end
end
function Ctx.add(c, n, key)
    if n == 0 then return end
    c.mult = c.mult + n
    if c.steps then c.steps[#c.steps + 1] = { key = key, kind = "add", value = n } end
end
function Ctx.times(c, x, key)
    if x == 1 then return end
    c.x = (c.x or 1) + (x - 1)
    if c.steps then c.steps[#c.steps + 1] = { key = key, kind = "times", value = x } end
end
function Ctx.close(c)
    if c.x then c.mult = c.mult * c.x; c.x = nil end
end

-- The x all of a shot's x steps make together: 1 plus what each gives above x1.
function Game.TimesTotal(steps)
    local x
    for _, st in ipairs(steps or {}) do
        if st.kind == "times" then x = (x or 1) + (st.value - 1) end
    end
    return x or 1
end

-- A peg's count: its Base and +Mult go on as they come, and its x's wait in `xs`
-- until PegCtx.finish multiplies the running Mult by each in turn (so within one peg,
-- every + comes before every x). Steps are noted as "flat", "add" and "peg x". For the
-- score shares, a step also notes the buffs it needs besides its own: `by` gave the peg
-- the enchantment or enhancement, `also` is a second buff it needs (Small Brilliant
-- Shard's second count), and `gem` is the part of it Large Brilliant Shard adds.
local PegCtx = {}
PegCtx.__index = PegCtx
function PegCtx.flat(c, n, key, by, also, gem)
    if n == 0 then return end
    c.base = c.base + n
    if c.steps then c.steps[#c.steps + 1] = { key = key, kind = "flat", value = n, by = by, also = also, gem = gem } end
end
function PegCtx.add(c, n, key, by, also, gem)
    if n == 0 then return end
    c.mult = c.mult + n
    if c.steps then c.steps[#c.steps + 1] = { key = key, kind = "add", value = n, by = by, also = also, gem = gem } end
end
function PegCtx.times(c, x, key, by)
    if x == 1 then return end
    c.xs[#c.xs + 1] = { key, x, by }
end
function PegCtx.finish(c)
    for _, e in ipairs(c.xs) do
        c.mult = c.mult * e[2]
        if c.steps then c.steps[#c.steps + 1] = { key = e[1], kind = "pegx", value = e[2], by = e[3] } end
    end
    c.xs = {}
end

-- The enchantments' strength (Crusader's Base, Fiery's Mult, Mongoose's x), Large Brilliant Shard's or not.
-- Mongoose is a per-peg x, so it compounds: the Shard leaves it as it is.
function Game:EnchantValues()
    if self:Rank("gemcutter") > 0 then
        local j = Game.JEWELCRAFTING
        return Game.CRUSADER * j, Game.FIERY * j, Game.MONGOOSE
    end
    return Game.CRUSADER, Game.FIERY, Game.MONGOOSE
end

-- Whether `peg` counts as `kind` for the buffs: a Neutral peg counts as every kind but
-- legendary (a legendary is always a real one).
function Game:Is(peg, kind)
    if peg.mod == "neutral" then return kind ~= "orange" end
    return peg.kind == kind
end

-- A scaling buff's gains so far (0 when it has none).
function Game:Grown(key) return (self.grow and self.grow[key]) or 0 end
-- A scaling buff gains `n` (only while held).
function Game:Grow(key, n)
    if self:Rank(key) == 0 then return end
    self.grow[key] = (self.grow[key] or 0) + n
end

-- Pegs still standing (neither lit nor gone) that `ok` allows; all of them without it.
function Game:CountStanding(ok)
    local n = 0
    for _, p in ipairs(self.pegs or {}) do
        if not p.lit and not p.gone and (not ok or ok(p)) then n = n + 1 end
    end
    return n
end
-- Standing pegs of `kind` (as the buffs count kinds).
function Game:StandingFor(kind)
    return self:CountStanding(kind and function(p) return self:Is(p, kind) end)
end
-- The legendaries still standing as Forms count them (Quel'Serrar: rare and epic pegs too,
-- Neutral ones among them).
function Game:FormsStanding()
    local function formsPeg(p) return self:Is(p, "orange") or self:Is(p, "green") or self:Is(p, "purple") end
    local n = self:Rank("serrar") > 0 and self:CountStanding(formsPeg) or self:StandingFor("orange")
    if self:Rank("immovable") > 0 then n = n + (self.shotOranges or 0) end
    return n
end

-- Whether the shot under way is shape `name` (see Game.SHAPES).
function Game:BigShot() return Game.BIG_SHOT end
function Game:Shape(name)
    if not (self.state == "FLYING" or self.state == "CLEARING") then return false end
    if name == "legendary" then return (self.shotOranges or 0) > 0
    elseif name == "wall" then return (self.shotWalls or 0) > 0 or self:Rank("ashjrethul") > 0     -- Ashjre'thul: every shot
    elseif name == "big" then return (self.shotHits or 0) >= self:BigShot()
    elseif name == "epic" then return self.shotPurple and true or false
    elseif name == "catch" then return self.shotCatch and true or false end
    return false
end

-- PEG buffs: what each does to a peg as it lights (and again for each Echo).
-- `dry` is a look ahead for the counter: nothing rolls, nothing grows.
local PEG = {}
PEG.huge = function(g, p, c) if g:Is(p, "blue") then c:add(V("huge"), "huge") end end
PEG.frenzy = function(g, p, c) if g:Is(p, "orange") then c:add(V("frenzy"), "frenzy") end end
PEG.sapphire = function(g, p, c) if g:Is(p, "green") then c:add(V("sapphire"), "sapphire") end end
PEG.shadowgem = function(g, p, c) if g:Is(p, "purple") then c:add(V("shadowgem"), "shadowgem") end end
-- the baselines: Base on every peg lit, whatever its kind
for _, key in ipairs({ "rougharrow", "jaggedarrow", "doomshot", "lamina", "rhokdelar" }) do PEG[key] = function(g, p, c) c:flat(V(key), key) end end
PEG.arrow = function(g, p, c) if g:Is(p, "green") then c:flat(V("arrow"), "arrow") end end
-- the Enchanting and Trade Goods payoffs: +Mult on each Enchanted (or Enhanced) peg lit
for _, key in ipairs({ "astral", "mystic", "essence", "eternalessence", "nexusgem" }) do
    PEG[key] = function(g, p, c) if p.enchant then c:add(V(key), key) end end
end
for _, key in ipairs({ "hammer", "spanner", "vampiric", "titans" }) do
    PEG[key] = function(g, p, c) if p.mod then c:add(V(key), key) end end
end
PEG.righteous = function(g, p, c) if p.enchant == "crusader" then c:times(V("righteous"), "righteous") end end
PEG.smitehammer = function(g, p, c) if p.mod == "weighted" then c:times(V("smitehammer"), "smitehammer") end end
PEG.converter = function(g, p, c, dry)
    if not dry and not c.echo and p.mod then g:Grow("converter", V("converter")) end
end
PEG.mark = function(g, p, c) if p.marked then c:times(V("mark"), "mark") end end
PEG.hakkar = function(g, p, c, dry)
    if not dry and g:Is(p, "blue") and g:Proc(V("hakkar") / 100) then
        g:Emit("proc", { key = "hakkar", x = p.x, y = p.y })
        c:times(V("hakkar", 2), "hakkar")
    end
end
-- Growth: what it has grown so far, on every peg lit
-- Growth's ladder: Base on each peg lit per Growth (its Mult and x are with the others below)
for _, key in ipairs(Game.GROWTH) do
    PEG[key] = function(g, p, c) c:flat(Game.GROWTH_BASE * math.floor(g:Grown(key) / V(key)), key) end
end
-- Seals: each legendary lit
for _, key in ipairs({ "sealright", "sealtruth", "seallight", "sealwisdom", "judgement" }) do
    PEG[key] = function(g, p, c)
        if not g:Is(p, "orange") then
            -- Judgement Crown: rare and epic pegs too, at their own x
            if key == "judgement" and (g:Is(p, "green") or g:Is(p, "purple")) then c:times(V(key, 2), key) end
            return
        end
        c:times(V(key), key)
        -- Libram of Fervor: an Enchanted legendary counts again, at half strength
        if p.enchant and g:Rank("sealrune") > 0 then c:times(1 + (V(key) - 1) / 2, "sealrune") end
    end
end
-- Deep Wounds: each of a peg's Echoes
PEG.deepwounds = function(g, p, c) if c.echo then c:add(V("deepwounds"), "deepwounds") end end

-- BASE buffs: Base each adds at the shot's end. `live` is false between shots,
-- when only what stands for the next shot counts.
local BASE = {}
BASE.scarablord = function(g, live) return V("scarablord") * g:Reserve() end
BASE.dragongun = function(g, live) return V("dragongun") end
BASE.shieldblock = function(g, live) return live and g:FormsStanding() > 0 and V("shieldblock") or 0 end
BASE.aimedshot = function(g, live) return live and V("aimedshot") * g:ShapesMade() or 0 end
BASE.giants = function(g, live) return g:FadeValue("giants") end

-- START buffs: the +Mult each adds as the shot starts (the running Mult begins with it).
local START = {}
-- the baselines: a plain +Mult each shot
for _, key in ipairs({ "runeward", "greatermight", "trueshot", "warchief", "ashkandi", "rumsey" }) do
    START[key] = function(g) return V(key) end
end
START.squid = function(g) return g:FadeValue("squid") end
START.firewater = function(g) return g:FadeValue("firewater") end

-- The +Mult the START buffs add as a shot starts; `steps` (a list) collects each one.
function Game:StartMult(steps)
    local n = 0
    for _, key in ipairs(self:Order()) do
        local f = START[key]
        local v = f and f(self) or 0
        if v ~= 0 then
            n = n + v
            if steps then steps[#steps + 1] = { key = key, kind = "start", value = v } end
        end
    end
    return n
end

-- MULT buffs: what each adds to the shot's Mult at its end.
local MULT = {}
-- Forms: each legendary still standing
for _, key in ipairs({ "defensivestance", "bluedragon", "moonkin", "baron" }) do
    MULT[key] = function(g, live) return V(key) * g:FormsStanding() end
end
MULT.serrar = function(g, live) return V("serrar") * g:FormsStanding() end
-- the Marksmanship baselines: each shape the shot made
function Game:ShapesMade()
    local n = 0
    for _, name in ipairs(Game.SHAPES) do if self:Shape(name) then n = n + 1 end end
    if self:Rank("stinger") > 0 then n = 2 * n end
    return n
end
for _, key in ipairs({ "arcaneshot", "concussive", "hawk", "rapidfire" }) do
    MULT[key] = function(g, live) return live and V(key) * g:ShapesMade() or 0 end
end
MULT.ashjrethul = function(g, live) return live and V("ashjrethul") * g:ShapesMade() or 0 end
MULT.ashbringer = function(g, live) return V("ashbringer") * (g.orangeHit or 0) end
MULT.petrifiedleaf = function(g, live) return math.floor(g:Grown("petrifiedleaf") / V("petrifiedleaf")) end
-- the Strike and Explode payoffs: +Mult per peg a Strike lit, per explosion, this shot
for _, key in ipairs({ "heroicstrike", "overpower", "bloodthirst", "recklessness", "perdition" }) do
    MULT[key] = function(g, live) return live and V(key) * (g.shotStrikes or 0) or 0 end
end
for _, key in ipairs({ "grenade", "hibomb", "darkironbomb", "goblinmine", "firelord" }) do
    MULT[key] = function(g, live) return live and V(key) * (g.shotBlasts or 0) or 0 end
end

-- TIMES buffs: the x each brings (1 for none); a shot's x's are added together.
local TIMES = {}
-- the wanted shape: each shot that makes it
for _, key in ipairs(Game.WANTED) do
    TIMES[key] = function(g, live) return g:MadeWanted() and V(key) or 1 end
end
TIMES.innerfocus = function(g, live) return live and g.shotFocus or 1 end
TIMES.nexusgem = function(g, live) return 1 + V("nexusgem", 2) * (live and g.shotEnchanted or 0) end
TIMES.converter = function(g, live) return 1 + g:Grown("converter") end
-- Growth's ladder: from the second rung Mult per Growth, from the third an x per Growth too
for i, key in ipairs(Game.GROWTH) do
    if i >= 2 then MULT[key] = function(g, live) return math.floor(g:Grown(key) / V(key, 2)) end end
    if i >= 3 then TIMES[key] = function(g, live) return 1 + g:Grown(key) / V(key, 3) end end
end
TIMES.shards = function(g, live) return 1 + g:Grown("shards") end
TIMES.writ = function(g, live)
    return g:CountStanding(function(p) return p.enchant or p.mod end) >= V("writ") and V("writ", 2) or 1
end
TIMES.windseeker = function(g, live) return 1 + V("windseeker", 2) * (live and g.shotStrikes or 0) end
TIMES.grog = function(g, live) return g:FadeValue("grog") end
TIMES.titanflask = function(g, live) return g:FadeValue("titanflask") end
-- Power Infusion: the ladder's top doubles the shot that starts it
TIMES.powerinfusion = function(g, live) return live and g.shotFever and V("powerinfusion", 3) or 1 end
-- bridges
TIMES.strikeforms = function(g, live)
    return 1 + V("strikeforms") * math.min(live and g.shotStrikes or 0, g:StandingFor("orange"))
end
TIMES.strikeblast = function(g, live)
    return 1 + ((live and (g.shotStrikes or 0) > 0) and V("strikeblast") * (g.shotBlasts or 0) or 0)
end
MULT.spread = function(g, live) return V("spread") * g:SchoolsHeld() end
-- the legendary tops: +x for each time their rung's trigger fires this shot
TIMES.eyecthun = function(g, live) return V("eyecthun") + V("eyecthun", 2) * (live and g.shotOranges or 0) end
-- the baselines: a plain x each shot
for _, key in ipairs({ "bloodfury", "combustion", "bestialwrath", "herocharm" }) do TIMES[key] = function(g, live) return V(key) end end

-- FINAL buffs: an x on the shot's whole Mult, once every +Mult and x is in, so they multiply each
-- other and everything else. Each counts its trigger once, whatever Echo does.
local FINAL = {}
FINAL.brotherhood = function(g, live) return V("brotherhood") ^ g:CountStanding(function(p) return p.mod == "steel" end) end
FINAL.perdition = function(g, live) return live and V("perdition", 2) ^ (g.shotStrikes or 0) or 1 end
FINAL.firelord = function(g, live) return live and V("firelord", 2) ^ (g.shotBlastLit or 0) or 1 end
FINAL.ravager = function(g, live) return live and V("ravager", 2) ^ (g.shotSharpened or 0) or 1 end
FINAL.windfury = function(g, live) return live and V("windfury", 2) ^ (g.shotNeutral or 0) or 1 end

Game.PEG, Game.BASE, Game.MULT, Game.TIMES, Game.START, Game.FINAL = PEG, BASE, MULT, TIMES, START, FINAL

-- What each buff does to the score, for the action bar's corner: F is Base,
-- + is added Mult, x is multiplied in.
Game.SCORE_KIND = {}
for key in pairs(BASE) do Game.SCORE_KIND[key] = "F" end
for key in pairs(START) do Game.SCORE_KIND[key] = "+" end
for key in pairs(MULT) do Game.SCORE_KIND[key] = "+" end
for key in pairs(TIMES) do Game.SCORE_KIND[key] = "x" end
for _, key in ipairs({ "arrow", "rougharrow", "jaggedarrow", "doomshot", "lamina", "rhokdelar", "rejuv", "goblinbumpers" }) do Game.SCORE_KIND[key] = "F" end
Game.SCORE_KIND.regrowth = "+"
Game.SCORE_KIND.tranquility = "x"
Game.SCORE_KIND.sealrune = "x"
for _, key in ipairs({ "huge", "frenzy", "sapphire", "shadowgem", "essence", "deepwounds",
    "astral", "mystic", "eternalessence", "hammer", "spanner", "gemcutter", "vampiric", "titans" }) do Game.SCORE_KIND[key] = "+" end
for _, key in ipairs({ "mark", "hakkar", "sealright", "sealtruth", "seallight", "sealwisdom", "judgement", "righteous", "smitehammer", "brotherhood" }) do Game.SCORE_KIND[key] = "x" end
-- (a PEG buff can also say it in its Game.BUFFS entry: kind = "+")
for _, b in ipairs(Game.BUFFS) do if b.kind then Game.SCORE_KIND[b.key] = b.kind end end

-- The keys of the buffs held, in the order they were taken.
function Game:Order()
    local order, seen = {}, {}
    for _, key in ipairs(self.buffOrder or {}) do
        if (self.buffs[key] or 0) > 0 and BUFF_BY_KEY[key] and not seen[key] then order[#order + 1] = key; seen[key] = true end
    end
    -- buffs that were set without going through ChooseBuff (tests): in the list's own order
    for _, b in ipairs(Game.BUFFS) do
        if (self.buffs[b.key] or 0) > 0 and not seen[b.key] then order[#order + 1] = b.key end
    end
    self.buffOrder = order
    return order
end

-- Move the buff in held position `from` to position `to` (for tidiness only: order never changes a score).
function Game:MoveBuff(from, to)
    local order = self:Order()
    if from == to or not order[from] or not order[to] then return false end
    table.insert(order, to, table.remove(order, from))
    self.buffOrder = order
    return true
end

-- Set the buffs held (a list of keys, or of { key }).
function Game:SetBuffs(list)
    self.buffs, self.buffOrder = {}, {}
    for _, e in ipairs(list or {}) do
        local key = type(e) == "table" and e[1] or e
        self.buffs[key] = 1
        self.buffOrder[#self.buffOrder + 1] = key
    end
    self.bucketW = self:BucketWidth()
end

-- How many more times peg `p` scores as it lights (Echo). `owners` (a list), when given,
-- gets the buff behind each of those counts in turn.
local echoN, echoOwners
local function echoMore(k, key)
    echoN = echoN + k
    if echoOwners then for _ = 1, k do echoOwners[#echoOwners + 1] = key end end
end
function Game:Echoes(p, owners)
    echoN, echoOwners = 0, owners
    -- the Extra Attacks ladder: legendaries lit, then rare and epic pegs too, then those twice, then every peg
    if self:Rank("maladath") > 0 then
        echoMore(self:Is(p, "orange") and V("maladath", 2) or V("maladath"), "maladath")
    elseif self:Rank("demolisher") > 0 then echoMore(V("demolisher"), "demolisher")
    elseif self:Rank("thrashblade") > 0 and (self:Is(p, "orange") or self:Is(p, "green") or self:Is(p, "purple")) then echoMore(V("thrashblade"), "thrashblade")
    elseif self:Rank("flurryaxe") > 0 and (self:Is(p, "orange") or self:Is(p, "green") or self:Is(p, "purple")) then echoMore(V("flurryaxe"), "flurryaxe")
    elseif self:Rank("justice") > 0 and self:Is(p, "orange") then echoMore(V("justice"), "justice") end
    if self:Rank("windfury") > 0 and p.mod == "neutral" then echoMore(V("windfury"), "windfury") end
    if self:Rank("ravager") > 0 and p.mod == "sharpened" then echoMore(V("ravager"), "ravager") end
    if self:Rank("ignite") > 0 and p.enchant == "fiery" then echoMore(V("ignite"), "ignite") end
    if self:Rank("runeecho") > 0 and p.enchant then echoMore(V("runeecho"), "runeecho") end
    echoOwners = nil
    return echoN
end

-- One count of peg `p`'s score into PegCtx `c`: its points, enhancement, enchantment,
-- then the PEG buffs. `dry`: a look ahead (nothing rolls or grows).
function Game:PegCount(p, c, dry)
    local live = self.state == "FLYING" or self.state == "CLEARING"
    if self.classic then
        c.base = c.base + self:ClassicPegPoints(p, live)
        c:finish()
        return
    end
    c.base = c.base + (Game.POINTS[p.mod == "neutral" and "blue" or p.kind] or Game.POINTS.blue)
    local m, made = p.mod, p.modBy
    if m == "sharpened" then c:flat(Game.SHARPENED, "sharpened", made)
    elseif m == "weighted" then c:add(Game.WEIGHTED, "weighted", made)
    elseif m == "glass" then c:times(Game.GLASS_X, "glass", made)
    elseif m == "lucky" and not dry then
        -- Lucky Fishing Hat: its chances higher
        local luck = self:Rank("luckyhat") > 0 and V("luckyhat") or 1
        if self:Proc(Game.LUCKY_MULT_P * luck) then
            c:add(Game.LUCKY_MULT, "lucky", made)
            self:LuckyPaid(p)
        end
        if self:Proc(Game.LUCKY_ORBS_P * luck) then
            self.orbs = math.min(Game.MAX_ORBS, self.orbs + Game.LUCKY_ORBS)
            self:LuckyPaid(p, Game.LUCKY_ORBS)
        end
    end
    local cr, fi, mo = self:EnchantValues()
    -- Small Brilliant Shard: Crusader and Fiery count twice (Mongoose, a per-peg x, once)
    local gemCr, gemFi = cr - Game.CRUSADER, fi - Game.FIERY
    for slot, kind in ipairs({ p.enchant or false, p.enchant2 or false }) do
        local by = slot == 1 and p.enchantBy or p.enchant2By
        for i = 1, (kind and self:Rank("quintessence") > 0) and 2 or 1 do
            local also = i == 2 and "quintessence" or nil
            if kind == "crusader" then c:flat(cr, "crusader", by, also, gemCr)
            elseif kind == "fiery" then c:add(fi, "fiery", by, also, gemFi)
            elseif kind == "mongoose" and i == 1 then c:times(mo, "mongoose", by) end
        end
    end
    if live and self.shotFever and self.shotFever ~= p then
        c:flat(self:FeverBase(), "fever")
        -- Holy's ladder: more Base on each, from the second rung +Mult too
        local holy = self:HolyKey()
        if holy then
            c:flat(V(holy), holy)
            if holy ~= "innerfire" then c:add(V(holy, 2), holy) end
        end
    end
    for _, key in ipairs(self:Order()) do
        local f = PEG[key]
        if f then f(self, p, c, dry) end
    end
    c:finish()
end

-- A Lucky peg paid out (Mult, or `orbs`).
function Game:LuckyPaid(p, orbs)
    self.runLucky = (self.runLucky or 0) + 1
    local ls = self:ModStat("lucky")
    if orbs then ls.orbs = ls.orbs + orbs else ls.procs = ls.procs + 1 end
    self:Emit("lucky", { peg = p, orbs = orbs })
end

-- The running Mult as the shot ends: the pegs' (or, between shots, the board
-- multiplier), times each Steel peg standing; `bare` leaves
-- the Steel out (the tally brings each one in as a beat of its own).
function Game:RunMult(live, bare)
    if live == nil then live = self.state == "FLYING" or self.state == "CLEARING" end
    local run = live and (self.shotRun or self:ShotStartMult()) or self:ShotStartMult()
    if bare then return Game.Finite(run) end
    local steel = self:CountStanding(function(p) return p.mod == "steel" end)
    return Game.Finite(run * (1 + Game.STEEL_X * steel))
end

-- The Steel pegs standing as the shot ends, each with the +x it adds to the Mult.
function Game:SteelStanding()
    local list, each = {}, Game.STEEL_X
    for _, p in ipairs(self.pegs or {}) do
        if not p.lit and not p.gone and p.mod == "steel" then list[#list + 1] = { x = p.x, y = p.y, value = each } end
    end
    return list
end

-- The Base the buffs add at the shot's end (an Enchanted buff's Crusader with them).
function Game:ShotBase(live, steps)
    if live == nil then live = self.state == "FLYING" or self.state == "CLEARING" end
    local c = setmetatable({ base = 0, mult = 0, steps = steps }, Ctx)
    for _, key in ipairs(self:Order()) do
        local f = BASE[key]
        if f then c:flat(f(self, live), key) end
    end
    return c.base
end

-- The shot's Mult as it stands: the running Mult, everything the buffs add to it,
-- then the sum of their x's multiplied in. `steps` (a list) collects how it got there.
function Game:ShotMult(live, steps)
    if live == nil then live = self.state == "FLYING" or self.state == "CLEARING" end
    local c = setmetatable({ base = 0, mult = self:RunMult(live), steps = steps }, Ctx)
    local order = self:Order()
    for _, key in ipairs(order) do
        local f = MULT[key]
        if f then c:add(f(self, live), key) end
    end
    for _, key in ipairs(order) do
        local f = TIMES[key]
        if f then c:times(f(self, live), key) end
    end
    c:close()
    for _, key in ipairs(order) do
        local f = FINAL[key]
        local x = f and f(self, live) or 1
        if x ~= 1 then
            c.mult = c.mult * x
            if steps then steps[#steps + 1] = { key = key, kind = "finalx", value = x } end
        end
    end
    return c.mult
end

-- A peg's score as it stands: { base, mult, steps }: its Base (as one count, Echoes
-- aside) and the shot's Mult. `peg` may be nil for a stand-in of kind `kind` (the
-- counter's, the tests'); `record` keeps the steps. Nothing rolls or grows.
function Game:Evaluate(peg, kind, upcoming, record)
    local live = self.state == "FLYING" or self.state == "CLEARING"
    local p = peg or { kind = kind or "blue" }
    local c = setmetatable({ base = 0, mult = live and (self.shotRun or self:ShotStartMult()) or self:ShotStartMult(),
        steps = record and {} or nil, xs = {} }, PegCtx)
    local saved = self.shotRun
    self:PegCount(p, c, true)
    -- the peg's own +Mult and x land on the running Mult; the rest comes at the shot's end
    self.shotRun = c.mult
    c.mult = self:ShotMult(live, c.steps)
    self.shotRun = saved
    return c
end

-- Divine Fever: the Base each peg lit gains once the shot has lit the last legendary.
-- The Holy ladder's rung held, if any.
function Game:HolyKey()
    for _, k in ipairs({ "powerinfusion", "holynova", "innerfire" }) do if self:Rank(k) > 0 then return k end end
end

function Game:FeverBase()
    return self.classic and 0 or Game.FEVER     -- (classic pegs score as ever after the last legendary)
end

-- Bonus buckets: open from the moment Divine Fever starts until the shot ends. When that shot
-- cleared the board they stay put through the tally and the way out, so the board does not
-- change under the score; the next board resets them.
function Game:FeverOpen()
    local s = self.state
    return self.shotFever ~= nil and (s == "FLYING" or s == "CLEARING" or s == "LEVELCLEAR" or s == "BUFF" or s == "WON")
end

-- The bonus bucket under `x` (1 is the leftmost), and how wide each one is.
function Game:FeverSlot(x)
    local n = #Game.FEVER_BUCKETS
    local w = (Game.WIDTH - 2 * Game.WALL_INSET) / n
    return math.max(1, math.min(n, math.floor((x - Game.WALL_INSET) / w) + 1)), w
end

-- What bonus bucket `i` pays: its own Base, times the board number.
function Game:FeverBucketBase(i)
    if self.classic then
        -- classic: flat, and every one the best once the board has no peg left standing
        local buckets = Game.CLASSIC_FEVER_BUCKETS
        if self:CountStanding() == 0 then
            return buckets[math.ceil(#buckets / 2)]
        end
        return buckets[i] or 0
    end
    local own = (Game.FEVER_BUCKETS[i] or 0) * math.max(1, self.level or 1)   -- grows with the board: x1 on the first, x15 on the last
    return own
end

-- An orb lands in a bonus bucket: its Base joins the shot (it is not given back,
-- like any orb that drops out of the bottom).
function Game:FeverLand(ball)
    -- Multi-Shot's arrows are not the shot: only the original orb pays a bonus bucket
    if ball.arrow then return end
    local i = self:FeverSlot(ball.x)
    local points = self:FeverBucketBase(i)
    local middle = i == math.ceil(#Game.FEVER_BUCKETS / 2)
    self:Bonus(points, nil, ball.x, Game.BUCKET_Y)
    -- Inner Focus: the middle bucket and the two beside it multiply the shot (the best one an orb found)
    if self:Rank("innerfocus") > 0 and not self.classic then
        local off = math.abs(i - math.ceil(#Game.FEVER_BUCKETS / 2))
        local x = off == 0 and V("innerfocus") or off == 1 and V("innerfocus", 2) or 1
        if x > (self.shotFocus or 1) then
            self.shotFocus = x
            self:Emit("proc", { key = "innerfocus", x = ball.x, y = Game.BUCKET_Y })
        end
    end
    self:Emit("feverbucket", { slot = i, x = ball.x, points = points, middle = middle })
end

-- The numbers on screen: the Base and Mult a legendary would score with.
function Game:DisplayState(record)
    local c = self:Evaluate(nil, "orange", true, record)
    return c.base, c.mult, c.steps
end
function Game:DisplayMult()
    local _, mult = self:DisplayState()
    return mult
end

-- What a shot's conditions read: while a shot is under way, the figure taken as the
-- orb left the cannon (so a catch or a loss mid-shot cannot change the shot's score);
-- between shots, the figure as it stands.
function Game:Snap(snap, now)
    if self.state == "FLYING" or self.state == "CLEARING" then
        local v = self[snap]
        if v ~= nil then return v end
    end
    return now
end
function Game:OrbsHeld() return self:Snap("shotOrbs", self.orbs or 0) end
function Game:Reserve() return math.max(0, self:OrbsHeld()) end

-- A Proc: true `chance` of the time.
function Game:Proc(chance)
    local hit = self.random() < chance
    if hit then self.runProcs = (self.runProcs or 0) + 1 end
    if hit and (self.state == "FLYING" or self.state == "CLEARING") then self.shotProcs = (self.shotProcs or 0) + 1 end
    return hit
end

-- Pegs on the board not yet lit or cleared.
function Game:PegsStanding()
    return self:CountStanding()
end

-- Enchanted pegs not yet lit or cleared.
function Game:EnchantedStanding()
    return self:CountStanding(function(p) return p.enchant end)
end

-- A peg still standing, at random, round or brick (nil when none); `spare` skips legendaries.
function Game:RandomStanding(spare)
    local pool = {}
    for _, p in ipairs(self.pegs or {}) do
        if not p.lit and not p.gone and not (spare and p.kind == "orange") then pool[#pool + 1] = p end
    end
    if #pool == 0 then return nil end
    return pool[math.floor(self.random() * #pool) + 1]
end

-- An explosion right on a standing peg: the peg lights, then everything near it (`rings` of
-- it; legendaries only when `orange`).
function Game:Detonate(peg, r, kind, rings, orange)
    self:Emit("proc", { key = kind, x = peg.x, y = peg.y })
    self:Strike(peg, nil)
    self:Blast(peg, r, kind, rings or 1, not orange)
    self:Bonus(Game.DETONATE_BASE, kind, peg.x, peg.y)
end

-- A Fading buff's strength now (nothing at all when not held: x1 for an x).
function Game:FadeValue(key)
    if self:Rank(key) == 0 then return Game.FADE_FLOOR[key] or 0 end
    return (self.fade and self.fade[key]) or Game.FADE[key][1]
end

-- A buff worn off (or spoiled): gone from the run, its slot free.
function Game:Expire(key)
    self:RemoveBuff(key)
    self:Emit("faded", { key = key })
end

-- The Fading buffs wear down: `when` is "shot" or "board" (a board cleared).
function Game:Wear(when)
    self.fade = self.fade or {}
    for _, key in ipairs(self:Order()) do
        local f = Game.FADE[key]
        if f and f[3] == when then
            local v = math.floor((self:FadeValue(key) - f[2]) * 100 + 0.5) / 100
            if v <= (Game.FADE_FLOOR[key] or 0) then self:Expire(key)
            else self.fade[key] = v; self:Emit("fade", { key = key, value = v }) end
        end
    end
end

-- An x in a slot's corner: 1.32, and past a thousand short (x12.3k), for the x's that multiply.
local function XText(x)
    if x >= 1000 then return "x" .. ns.FormatNumber(x, 1000) end
    return "x" .. (math.floor(x * 100 + 0.5) / 100)
end

-- What a buff's slot shows in its corner: a Fading buff's strength, a scaling buff's gains.
function Game:Counter(key)
    if self:Rank(key) == 0 then return nil end
    -- an x that builds through the shot: what it stands at, while the orb is in play
    if Game.SHOT_COUNTER[key] then
        if self.state ~= "FLYING" and self.state ~= "CLEARING" then return nil end
        local x = (TIMES[key] or FINAL[key])(self, true)
        return x ~= 1 and XText(x) or nil
    end
    if Game.FADE[key] then
        local v = self:FadeValue(key)
        return TIMES[key] and ("x" .. v) or tostring(v)
    end
    local g = self.grow and self.grow[key]
    if g and g ~= 0 then
        if Game.GROWTH_OF[key] then return tostring(math.floor(g)) end      -- a Growth tally
        if TIMES[key] then
            local x = TIMES[key](self, false)
            return "x" .. (math.floor(x * 100 + 0.5) / 100)
        end
        return tostring(g)
    end
    -- buffs that climb with the run (skips, quiet shots, rerolls, gold...) rather than a Grown
    -- tally: what they grant the next shot, read off their own formula
    if Game.CLIMBING[key] then
        local times = TIMES[key] or FINAL[key]
        local fn = times or MULT[key] or BASE[key]
        local v = fn and math.floor(fn(self, false) * 100 + 0.5) / 100
        if not v or v == (times and 1 or 0) then return nil end
        return times and XText(v) or tostring(v)
    end
end

Game.SHOT_COUNTER = { windseeker = true, perdition = true, firelord = true, ravager = true, windfury = true }
Game.CLIMBING = {}
for _, key in ipairs({ "ashbringer", "scarablord", "brotherhood" }) do
    Game.CLIMBING[key] = true
end

-- The shot's score as it builds, for the score shares: each entry is { move, value,
-- key, by, also, gate }. The move is "c" (Base), "a" (+Mult on the running Mult), "x"
-- (the running Mult multiplied) or "t" (a shot-end x, added with the others as they
-- are). The step needs `key`'s buff, and `by`, `also` and `gate`'s too where given (the
-- buff behind its enchantment or enhancement, Small Brilliant Shard's second count, the
-- buff behind the Echo it is part of); a name that is no buff held needs nothing.
function Game:Tape(move, value, key, by, also, gate)
    local t = self.shotTape
    if not t then return end
    t[#t + 1] = { move, value, key, by, also, gate }
end

-- One count of a peg onto the tape: the steps it noted from `from` on, and the Base its
-- own points gave (`base`, less the steps' Base). Large Brilliant Shard's part of an
-- enchantment is a step of its own.
function Game:TapeCount(steps, from, base, gate)
    for i = from, #steps do
        local st = steps[i]
        local move = st.kind == "flat" and "c" or st.kind == "add" and "a" or "x"
        if move == "c" then base = base - st.value end
        local gem = st.gem or 0
        self:Tape(move, st.value - gem, st.key, st.by, st.also, gate)
        if gem ~= 0 then self:Tape(move, gem, "gemcutter", st.by, st.also, gate) end
    end
    if base ~= 0 then self:Tape("c", base, nil, nil, nil, gate) end
end

-- What each buff has added to the score this run, for its hover: its fair share of each
-- shot. The shot is worked out again from its tape with every mix of the buffs in it
-- left in or out, and a buff's share is what bringing it in gains, averaged over every
-- order the buffs could come in. The shares and the board's own (the shot with none of
-- them) add up to the shot's score. What the shot would have lost without that buff
-- alone is kept beside it ("if sold"). Only the counting is measured: where the orb went
-- because of a buff is not.
local POW2 = {}
for i = 0, 15 do POW2[i] = 2 ^ i end
local function hasBit(m, b) return math.floor(m / POW2[b]) % 2 == 1 end

-- An enhanced peg kind's run so far: lit, score its own steps gave, Lucky's procs and orbs,
-- Glass broken, pegs a Bomb blew up, Steel standing at shot ends and the x they gave.
function Game:ModStat(kind)
    local all = self.modStats
    if not all then all = {}; self.modStats = all end
    local st = all[kind]
    if not st then
        st = { hits = 0, score = 0, procs = 0, orbs = 0, broken = 0, blown = 0, standing = 0, x = 0 }
        all[kind] = st
    end
    return st
end

function Game:CreditShot(points)
    local tape = self.shotTape
    self.shotTape = nil
    if not tape then return end
    local credit, sold = self.credit or {}, self.soldCredit or {}
    self.credit, self.soldCredit = credit, sold
    -- the buffs in the shot, numbered from 0; each step's needs as a set of those numbers
    local players, index = {}, {}
    local reqId, reqs = {}, {}            -- set (as a number) -> its place; each set's members
    local chips, times, seq = {}, {}, {}  -- Base and shot-end x by set; the running Mult's moves
    for _, e in ipairs(tape) do
        local need = 0
        for j = 3, 6 do
            local key = e[j]
            local b = key and index[key]
            if key and b == nil then
                if BUFF_BY_KEY[key] and self:Rank(key) > 0 then
                    b = #players; players[b + 1] = key
                else b = false end
                index[key] = b
            end
            if b and not hasBit(need, b) then need = need + POW2[b] end
        end
        local r = reqId[need]
        if not r then
            local members = {}
            for b = 0, #players - 1 do if hasBit(need, b) then members[#members + 1] = b end end
            r = #reqs + 1
            reqs[r], reqId[need] = members, r
        end
        local move, v = e[1], e[2]
        if move == "c" then chips[r] = (chips[r] or 0) + v
        elseif move == "t" then times[r] = (times[r] or 0) + (v - 1)
        else
            local last = seq[#seq]
            if last and last[1] == move and last[3] == r then
                if move == "a" then last[2] = last[2] + v else last[2] = last[2] * v end
            else
                seq[#seq + 1] = { move, v, r }
            end
        end
        if e[3] then self:CreditProc(e[3]) end
    end
    local n = #players
    local full = POW2[n] - 1
    -- the shot's score with each mix (a number, one bit a buff)
    local vals, on, ok = {}, {}, {}
    for m = 0, full do
        for b = 0, n - 1 do on[b] = hasBit(m, b) end
        for r, members in ipairs(reqs) do
            local yes = true
            for _, b in ipairs(members) do if not on[b] then yes = false; break end end
            ok[r] = yes
        end
        local base, mult, x = 0, 0, 1
        for r, c in pairs(chips) do if ok[r] then base = base + c end end
        for _, s in ipairs(seq) do
            if ok[s[3]] then
                if s[1] == "a" then mult = mult + s[2] else mult = mult * s[2] end
            end
        end
        for r, t in pairs(times) do if ok[r] then x = x + t end end
        vals[m] = Game.Finite(base * mult * x)
    end
    -- each buff's share: its gain on joining each mix without it, weighted by how many
    -- of the orders bring it in just then
    local fact = { [0] = 1 }
    for i = 1, n do fact[i] = fact[i - 1] * i end
    local count = { [0] = 0 }
    for m = 1, full do count[m] = count[math.floor(m / 2)] + m % 2 end
    for b = 0, n - 1 do
        local key, own, share = players[b + 1], POW2[b], 0
        for m = 0, full do
            if not hasBit(m, b) then
                local k = count[m]
                share = share + fact[k] * fact[n - 1 - k] / fact[n] * (vals[m + own] - vals[m])
            end
        end
        credit[key] = (credit[key] or 0) + share
        sold[key] = (sold[key] or 0) + vals[full] - vals[full - own]
    end
    -- each enhanced peg kind's part: the shot's score less the shot without its steps
    local function without(skip)
        local base, mult, x = 0, 0, 1
        for _, e in ipairs(tape) do
            if not (skip and (e[3] == skip or e[4] == skip or e[5] == skip or e[6] == skip)) then
                local move, v = e[1], e[2]
                if move == "c" then base = base + v
                elseif move == "t" then x = x + (v - 1)
                elseif move == "a" then mult = mult + v
                else mult = mult * v end
            end
        end
        return Game.Finite(base * mult * x)
    end
    local seen
    for _, e in ipairs(tape) do
        if ENHANCEMENT_SET[e[3]] then seen = seen or {}; seen[e[3]] = true end
    end
    if seen then
        local all = without(nil)
        for kind in pairs(seen) do
            local ms = self:ModStat(kind)
            ms.score = ms.score + (all - without(kind))
        end
    end
    -- the board's own: the shot with no buff in, and anything the tape missed
    self.boardCredit = (self.boardCredit or 0) + vals[0] + (points - vals[full])
    self.shotTapeGap = points - vals[full]
end

-- Base that a happening adds to the shot (a bumper, a wall bounce, a portal).
function Game:Bonus(n, key, x, y)
    if n <= 0 or not (self.state == "FLYING" or self.state == "CLEARING") then return end
    self.shotChips = (self.shotChips or 0) + n
    self:Tape("c", n, key)
    self:Emit("bonus", { key = key, points = n, x = x, y = y, chips = self.shotChips })
end

-- Light `peg` and score it: its counts (one, and one more for each Echo) add Base to the
-- shot and work on the running Mult. A Glass peg may shatter instead, scoring nothing
-- and doing nothing. Returns the Base it added and the board multiplier before it.
function Game:ScorePeg(peg, ball)
    peg.lit = true
    if ball then self.lastStruck = peg end
    local multBefore = self:Multiplier()
    self.shotStruck = true
    if peg.mod == "glass" and self:Proc(Game.GLASS_BREAK) then
        -- it is gone at once: the orb passes through where it stood
        peg.shattered, peg.gone = true, true
        self.pegsVersion = (self.pegsVersion or 0) + 1
        self.runShattered = (self.runShattered or 0) + 1
        local gs = self:ModStat("glass")
        gs.broken = gs.broken + 1
        self:Grow("shards", V("shards"))
        -- it is gone from the bag too
        if (self.bag.glass or 0) > 0 then self.bag.glass = self.bag.glass - 1 end
        -- a shattered legendary is cleared, but not won: the multiplier and Fever's meter never see it
        if peg.kind == "orange" and self:OrangesLeft() == 0 and not self.shotFever then self:StartFever(peg, ball) end
        self:Emit("shatter", { peg = peg })
        -- Large Radiant Shard: the shards fly out and light what stands round it
        if self:Rank("radiant") > 0 then self:Blast(peg, Game.BOMB_R, "radiant", V("radiant")) end
        return 0, multBefore
    end
    self.shotHits = self.shotHits + 1
    self.boardLit = (self.boardLit or 0) + 1
    self.runPegs = (self.runPegs or 0) + 1
    if peg.kind == "orange" then
        self.orangeHit = self.orangeHit + 1
        self.shotOranges = (self.shotOranges or 0) + 1
        if self:OrangesLeft() == 0 then
            -- Divine Fever: the orb that lit the last legendary is powered up for the
            -- rest of the shot (this peg itself is not)
            if not self.shotFever then self:StartFever(peg, ball) end
        end
    end
    if self:Is(peg, "purple") then self.shotPurple = true end
    if peg.marked then self.shotMarked = true end
    if self.shotHits == 1 then self.shotFirst, self.shotFirstPeg = peg.kind, peg end
    peg.shotIndex = self.shotHits
    self:MakerPegLit(peg)
    if peg.enchant then
        self.shotEnchanted = (self.shotEnchanted or 0) + 1
        self.boardEnchanted = (self.boardEnchanted or 0) + 1
        self.runEnchanted = (self.runEnchanted or 0) + 1
    end
    if peg.mod then
        self.runEnhancedLit = (self.runEnhancedLit or 0) + 1
        local ms = self:ModStat(peg.mod)
        ms.hits = ms.hits + 1
    end
    -- what the FINAL x's count: once a peg, Echoes or not
    if self.exploding then self.shotBlastLit = (self.shotBlastLit or 0) + 1 end
    if peg.mod == "sharpened" then self.shotSharpened = (self.shotSharpened or 0) + 1 end
    if peg.mod == "neutral" then self.shotNeutral = (self.shotNeutral or 0) + 1 end
    -- the board multiplier rising joins the running Mult
    -- (in Classic the multiplier is in each peg's own points instead)
    local multAfter = self:Multiplier()
    if self.classic then multBefore, multAfter = 1, 1 end
    self.shotRun = (self.shotRun or multBefore) + (multAfter - multBefore)
    if multAfter ~= multBefore then self:Tape("a", multAfter - multBefore) end
    -- its counts: once, and again for each Echo (each Echo's count needs the buff behind it)
    local owners = self.shotTape and {} or nil
    local echoes = self:Echoes(peg, owners)
    local chips, steps = 0, {}
    -- an Echoing peg keeps each count's Base apart, so its numbers can show one after another
    local counts = echoes > 0 and {} or nil
    for i = 1, 1 + echoes do
        local from = #steps + 1
        local c = setmetatable({ base = 0, mult = self.shotRun, steps = steps, xs = {}, echo = i > 1 }, PegCtx)
        self:PegCount(peg, c)
        chips = chips + c.base
        if counts then counts[i] = c.base end
        self.shotRun = c.mult
        if owners then self:TapeCount(steps, from, c.base, owners[i - 1]) end
    end
    if echoes > 0 then
        self:Emit("echo", { peg = peg, count = echoes })
        self.boardEchoes = (self.boardEchoes or 0) + echoes
    end
    self.shotChips = Game.Finite((self.shotChips or 0) + chips)
    -- what a peg lit does once, Echoes or not
    if self:Is(peg, "orange") and self:Rank("drainsoul") > 0 and self:Proc(V("drainsoul") / 100) then
        self:GiveOrbs("drainsoul", V("drainsoul", 2))
        self:Emit("drainsoul", { peg = peg })
    end
    -- Greater Mana Potion and up: the epic peg; Superior and Major: each rare peg too. Only the
    -- real ones: a Neutral peg counts as every kind for scoring, but never pays these orbs.
    local orbKey = (peg.kind == "purple" and self:OrbRung(2)) or (peg.kind == "green" and self:OrbRung(3))
    if orbKey then
        self:GiveOrbs(orbKey, V(orbKey, 2))
        self:Emit("orbs", { key = orbKey, orbs = V(orbKey, 2), peg = peg })
    end
    -- Blackhand's Breadth: a peg that Echoes explodes, a few times a shot
    if echoes > 0 and self:Rank("echoblast") > 0 and (self.shotEchoBlasts or 0) < V("echoblast") then
        self.shotEchoBlasts = (self.shotEchoBlasts or 0) + 1
        self:Blast(peg, Game.LIVING_BOMB_R, "echoblast")
    end
    self.shotMult = self:ShotMult(true)
    self:Emit("hit", { peg = peg, points = chips, chips = self.shotChips, shotMult = self.shotMult, chain = self.shotHits,
        multiplier = self:Multiplier(), run = self.shotRun, steps = steps, echoes = echoes, counts = counts })
    return chips, multBefore
end

-- Divine Fever starts on `peg` (the last legendary): the orb is powered up for the rest of
-- the shot. Holy Nova bursts the orb (`ball`, or the shot's own when a strike lit it).
function Game:StartFever(peg, ball)
    if self.duel then return end          -- a duel's cleared board is a fresh one, not a Fever
    self.shotFever = peg
    self:Emit("fever", { x = peg.x, y = peg.y })
    if self:Rank("nordrassil") > 0 then         -- Benediction: grows on Power Infusion too
        self:Grow("nordrassil", V("nordrassil", 5))
        self:Emit("growth", { key = "nordrassil" })
    end
    if self:Rank("holywrath") > 0 then          -- Holy Wrath: every peg still standing lights
        self:CreditProc("holywrath")
        for _, p in ipairs(self.pegs or {}) do
            if not p.lit and not p.gone and p ~= peg then self:Strike(p, nil) end
        end
    end
end

-- A peg can carry a second enchantment in peg.enchant2; both score. True when `kind` was added.
-- `by` is the buff that gave it (kept for the score shares).
function Game:AddEnchant(p, kind, by)
    if p.enchant == kind or p.enchant2 == kind then return false end
    if not p.enchant then p.enchant, p.enchantBy = kind, by
    elseif not p.enchant2 then p.enchant2, p.enchant2By = kind, by
    else return false end
    return true
end

function Game:DropEnchant(p, kind)
    if p.enchant == kind then p.enchant, p.enchant2, p.enchantBy, p.enchant2By = p.enchant2, nil, p.enchant2By, nil
    elseif p.enchant2 == kind then p.enchant2, p.enchant2By = nil, nil end
end

-- Up to `n` pegs or bricks still standing, at random, with no enchantment, that
-- `ok` (when given) allows.
function Game:RandomPegs(n, ok)
    local pool = {}
    for _, p in ipairs(self.pegs) do
        if not p.lit and not p.gone and not p.enchant and (not ok or ok(p)) then pool[#pool + 1] = p end
    end
    local out = {}
    for _ = 1, n do
        if #pool == 0 then break end
        out[#out + 1] = table.remove(pool, math.floor(self.random() * #pool) + 1)
    end
    return out
end

-- A random scoring enchantment: Mongoose (x) is the rare one, weighted like the buff offers' rolls.
function Game:RandomEnchant()
    local total = 0
    for _, e in ipairs(Game.BUFF_ENCHANT) do total = total + e[2] end
    local r = self.random() * total
    for _, e in ipairs(Game.BUFF_ENCHANT) do
        r = r - e[2]
        if r < 0 then return e[1] end
    end
    return Game.BUFF_ENCHANT[1][1]
end

-- Give each of `pegs` an enchantment (`kind`, or a random one each) and show it.
-- A buff that enchants is credited with the pegs.
function Game:Enchant(pegs, kind, from, buff)
    for _, p in ipairs(pegs) do p.enchant, p.enchantBy = kind or self:RandomEnchant(), buff end
    if #pegs > 0 then
        if buff then self:CreditPegs(buff, #pegs) end
        self:Emit("enchant", { pegs = pegs, from = from, buff = buff })
    end
end

-- Strange Dust: a few pegs, all with the same enchantment.
function Game:EnchantGroup(peg)
    local kind = self:RandomEnchant()
    self:Enchant(self:RandomPegs(V("stone"), function(p) return p ~= peg end), kind, peg, "stone")
end

-- Up to `n` pegs or bricks still standing with no enhancement, at random, that may take
-- enhancement `kind` (Neutral and Bomb: plain pegs only; never the epic peg).
function Game:EnhanceTargets(n, kind)
    local pool = {}
    for _, p in ipairs(self.pegs) do
        if Game.CanEnhance(p, kind) then pool[#pool + 1] = p end
    end
    local out = {}
    for _ = 1, n do
        if #pool == 0 then break end
        out[#out + 1] = table.remove(pool, math.floor(self.random() * #pool) + 1)
    end
    return out
end

-- Give each of `pegs` enhancement `kind`, by buff `buff`, and show it.
function Game:Enhance(pegs, kind, buff)
    for _, p in ipairs(pegs) do p.mod, p.modBy = kind, buff end
    if #pegs > 0 then
        self.runMade = (self.runMade or 0) + #pegs
        self:CreditPegs(buff, #pegs)
        self.pegsVersion = (self.pegsVersion or 0) + 1
        self:Emit("enhance", { pegs = pegs, kind = kind, buff = buff })
    end
end

-- The nearest peg or brick still standing with no enhancement that may take `kind`
-- (of peg kind `only`, when given).
function Game:NearestUnenhanced(x, y, kind, only)
    local best, bestD = nil, nil
    for _, p in ipairs(self.pegs) do
        if Game.CanEnhance(p, kind) and (not only or p.kind == only) then
            local d = (p.x - x) ^ 2 + (p.y - y) ^ 2
            if not bestD or d < bestD then best, bestD = p, d end
        end
    end
    return best
end

-- The makers that work as the orb leaves: the Enchanting baselines each Enchant a few
-- random pegs still standing.
function Game:MakerShotStart()
    local made = false
    for _, key in ipairs({ "copperrod", "lessermagic", "greatermagic", "silverrod" }) do
        if self:Rank(key) > 0 then
            self:Enchant(self:RandomPegs(V(key)), nil, nil, key)
            made = true
        end
    end
    if self:Rank("dominance") > 0 then self:DominanceEnchant(); made = true end
    if made then self.shotEnchStanding = self:EnchantedStanding() end
end

-- Staff of Dominance: a few random pegs still standing Enchanted; one already Enchanted
-- gains a second, different enchantment.
function Game:DominanceEnchant()
    local pool = {}
    for _, p in ipairs(self.pegs) do
        if not p.lit and not p.gone and not p.enchant2 then pool[#pool + 1] = p end
    end
    local got = {}
    for _ = 1, V("dominance") do
        if #pool == 0 then break end
        local p = table.remove(pool, math.floor(self.random() * #pool) + 1)
        if not p.enchant then
            p.enchant, p.enchantBy = self:RandomEnchant(), "dominance"
            got[#got + 1] = p
        else
            for _ = 1, 8 do
                if self:AddEnchant(p, self:RandomEnchant(), "dominance") then got[#got + 1] = p; break end
            end
        end
    end
    if #got > 0 then
        self:CreditPegs("dominance", #got)
        self:Emit("enchant", { pegs = got, buff = "dominance" })
    end
end

-- The Enchanted payoffs (Greater Astral Essence up to Nexus Crystal): an Enchanted peg lit passes
-- its enchantment to the nearest standing peg with none.
local ENCHANT_PAYOFFS = { "nexusgem", "eternalessence", "essence", "mystic", "astral" }
function Game:PassEnchant(peg)
    if not peg.enchant then return end
    local key
    for _, k in ipairs(ENCHANT_PAYOFFS) do if self:Rank(k) > 0 then key = k; break end end
    if not key then return end
    local best, bestD
    for _, p in ipairs(self.pegs) do
        if p ~= peg and not p.lit and not p.gone and not p.enchant then
            local d = (p.x - peg.x) ^ 2 + (p.y - peg.y) ^ 2
            if not bestD or d < bestD then best, bestD = p, d end
        end
    end
    if best then self:Enchant({ best }, peg.enchant, peg, key) end
end

-- The makers that work as a peg lights.
function Game:MakerPegLit(peg)
    self:PassEnchant(peg)
    local open = not peg.enchant
    -- Greater Magic Wand: legendaries lit
    if open and self:Is(peg, "orange") and self:Rank("arcaniterod") > 0 then
        self:Enchant({ peg }, nil, nil, "arcaniterod"); open = false
    end
    -- Atiesh: an Enhanced peg lit makes the nearest plain peg with none the same, a few a shot;
    -- only the first each board goes into the bag
    if peg.mod and self:Rank("atieshstaff") > 0 and (self.shotTransmute or 0) < V("atieshstaff") then
        local to = self:NearestUnenhanced(peg.x, peg.y, peg.mod, "blue")
        if to then
            self.shotTransmute = (self.shotTransmute or 0) + 1
            self:Enhance({ to }, peg.mod, "atieshstaff")
            if not self.boardTransmuted then
                self.boardTransmuted = true
                self:AddToBag(peg.mod, 1, "atieshstaff")
            end
        end
    end
end

-- Strike(N)'s lighting of one peg: counted for the Strike payoffs and Thunderfury.
function Game:StrikeHit(peg)
    if peg.lit or peg.gone then return end
    self.shotStrikes = (self.shotStrikes or 0) + 1
    self:Emit("cut", { peg = peg })
    self:Strike(peg, nil)
end

function Game:Strike(peg, ball)
    if peg.lit or peg.gone then return end
    self:ScorePeg(peg, ball)
    if peg.shattered then return end       -- a shattered Glass peg does nothing at all
    -- Warblade of the Hakkari: an uncommon peg the orb strikes may split it
    if ball and self:Is(peg, "blue") and (self.shotIronfoe or 0) < Game.IRONFOE_MAX and self:Rank("mirrorimage") > 0
        and self:Proc(Game.IRONFOE) then
        self.shotIronfoe = (self.shotIronfoe or 0) + 1
        local b = newBall(peg.x, peg.y - Game.PEG_R - Game.BALL_R - 1, -ball.vx, -math.abs(ball.vy) * 0.6)
        b.clone = true           -- a generated orb: no bucket fanfare
        self.balls[#self.balls + 1] = b
        self:CreditProc("mirrorimage")
        self:Emit("split", { peg = peg, buff = "mirrorimage" })
    end
    if peg.kind == "orange" then
        self.shotOrange = true
        -- Lightning Shield: lightning from each legendary the orb strikes
        if ball and self:Rank("lightshield") > 0 then
            local targets = self:StrikeTargets(peg, Game.THUNDERFURY)
            if #targets > 0 then
                self:Emit("thunderfury", { peg = peg, pegs = targets, buff = "lightshield" })
                for _, p in ipairs(targets) do self:StrikeHit(p) end
            end
        end
    end
    -- Thunderfury: now and then lightning leaps from a peg the orb hits to the pegs nearest it
    if ball and self:Rank("windseeker") > 0 and self:Proc(V("windseeker", 3) / 100) then
        local targets = self:StrikeTargets(peg, V("windseeker", 4))
        if #targets > 0 then
            self:CreditProc("windseeker")
            self:Emit("thunderfury", { peg = peg, pegs = targets, buff = "windseeker" })
            for _, p in ipairs(targets) do self:StrikeHit(p) end
        end
    end
    -- Choker of the Fire Lord: the first peg the orb strikes each shot explodes
    if ball and not self.shotFirelord and self:Rank("firelord") > 0 then
        self.shotFirelord = true
        self:Blast(peg, Game.SCHOOL_BLAST_R, "firelord")
    end
    -- Riposte: pegs the orb strikes late in a shot strike the nearest, a few times a shot
    if ball and self:Rank("cleave") > 0 and (self.shotHits or 0) > Game.CLEAVE_AFTER and (self.shotCleave or 0) < Game.CLEAVE_MAX then
        local targets = self:StrikeTargets(peg, Game.CLEAVE_N)
        if #targets > 0 then
            self.shotCleave = (self.shotCleave or 0) + 1
            self:Emit("proc", { key = "cleave", x = peg.x, y = peg.y })
            for _, to in ipairs(targets) do self:StrikeHit(to) end
        end
    end
    -- style shots: only what the orb itself strikes
    if ball then
        if peg.kind == "orange" then
            self.orangeRun = (self.orangeRun or 0) + 1
            -- the longest fall reached is the one paid
            local run = ball.run or 0
            local st = self.styles or {}
            if not (st.long or st.doublelong or st.superlong) then
                if run >= Game.SUPER_LONG then self:Style("superlong", peg)
                elseif run >= Game.DOUBLE_LONG then self:Style("doublelong", peg)
                elseif run >= Game.LONG_SHOT then self:Style("long", peg) end
            end
            -- Orange Attack: the orb itself lights a big share of the legendaries left at the shot's start
            self.orangeStruck = (self.orangeStruck or 0) + 1
            local start = self.orangeStart or 0
            if self.orangeStruck >= math.max(Game.ATTACK_MIN, math.ceil(start * Game.ATTACK_SHARE)) then self:Style("attack", peg) end
            -- Kick the Bucket: the last legendary, lit after the orb clipped the bucket's rim
            if ball.rim and self:OrangesLeft() == 0 then self:Style("kick", peg) end
            if ball.wall and (ball.wallRun or 0) >= Game.WALL_RUN then self:Style("wall", peg) end
            if self.orangeRun == 2 then self:Style("double", peg) end
            if self.orangeRun == 3 then self:Style("triple", peg) end
        else
            self.orangeRun = 0
        end
    end
    local chained = self.exploding or self.whirling
    -- (spent only on a peg the orb itself lights: not one lit by a shot-start Strike or explosion)
    if (self.whirlwinds or 0) > 0 and ball and not chained and peg.kind ~= "green" then self:Whirlwind(peg) end
    if peg.kind == "green" then self:GreenPower(peg, ball) end
    -- Strange Dust: a Neutral peg counts as a rare one
    if self:Is(peg, "green") and self:Rank("stone") > 0 and not self.stoneUsed then
        self.stoneUsed = true
        self:EnchantGroup(peg)
    end
    if peg.mod then self:PegPower(peg) end
    -- Sweeping Strikes: a Sharpened peg lit strikes the pegs nearest it
    if peg.mod == "sharpened" and self:Rank("sweeping") > 0 then
        for _, to in ipairs(self:StrikeTargets(peg, V("sweeping"))) do self:StrikeHit(to) end
    end
end

-- A style shot: its bonus is Base, once a shot, and is multiplied with the rest
-- when the shot is tallied.
function Game:Style(key, at)
    self.styles = self.styles or {}
    if self.styles[key] then return end
    self.styles[key] = true
    local points = Game.STYLE[key] * (self.classic and Game.CLASSIC_STYLE_SCALE or 1)
    self.shotChips = (self.shotChips or 0) + points
    self:Tape("c", points)
    self:Emit("style", { key = key, points = points, x = at.x, y = at.y, chips = self.shotChips })
end

-- What a green peg does: the master's power.
function Game:GreenPower(peg, ball)
    local m = self.master
    if m == "pyromancer" then
        -- Fireball goes off on the green peg itself, the moment it is struck
        self.fireballs = self.fireballs + 1
        self:Emit("power", { kind = "fireball", peg = peg, count = self.fireballs })
        self:Explode(peg)
    elseif m == "hunter" then
        -- every green fires, whichever orb lit it; each green lights only once, and the cap bounds the rest
        if (self.multiShots or 0) < Game.MULTISHOT_MAX then
            self.multiShots = (self.multiShots or 0) + 1
            self:MultiShot(peg, ball, Game.SPLIT)
        end
    elseif m == "priest" then
        -- banked for the next shot, never the one that earned it
        self.mindsNext = (self.mindsNext or 0) + 1
        self:Emit("power", { kind = "mindcontrol", peg = peg, count = (self.minds or 0) + self.mindsNext })
    elseif m == "warlock" then
        self.soulstones = math.min(Game.MAX_SHIELDS, self.soulstones + 1)
        self:Emit("power", { kind = "soulstone", peg = peg, count = self.soulstones })
    elseif m == "shaman" then
        self:ChainLightning(peg, Game.CHAIN_JUMPS)
    else
        -- banked for the next shot, never the one that earned it
        self.whirlwindsNext = (self.whirlwindsNext or 0) + 1
        self:Emit("power", { kind = "whirlwind", peg = peg, count = self.whirlwindsNext })
    end
end

-- Multi-Shot: `count` more orbs fan out up and away from the green peg.
function Game:MultiShot(peg, ball, count)
    local vx = ball and ball.vx or 0
    local up = -math.max(120, math.abs(ball and ball.vy or 0) * 0.55)
    for k = 1, count do
        local side = (k % 2 == 1) and 1 or -1
        local fan = side * (110 + 50 * math.floor((k - 1) / 2))
        local arrow = newBall(peg.x + side * 3, peg.y - Game.PEG_R - Game.BALL_R - 1, vx + fan, up)
        arrow.arrow = true           -- lights pegs, but the bucket gives nothing for it
        self.balls[#self.balls + 1] = arrow
    end
    self:Emit("power", { kind = "multishot", peg = peg, count = count })
end

-- Chain Lightning (the Shaman's power): from the green to the nearest unlit peg, from
-- there to the next nearest, `jumps` times, each leap no longer than CHAIN_REACH.
function Game:ChainLightning(peg, jumps) return self:Chain(peg, jumps) end

-- `peg` is where the lightning starts (anything with x and y).
function Game:Chain(peg, jumps)
    local links, from = {}, peg
    local reach = Game.CHAIN_REACH * Game.CHAIN_REACH
    for _ = 1, jumps do
        local best, bestD
        for _, p in ipairs(self.pegs) do
            if p ~= peg and not p.lit and not p.gone and not p.chained then
                local d = (p.x - from.x) ^ 2 + (p.y - from.y) ^ 2
                if d <= reach and (not best or d < bestD) then best, bestD = p, d end
            end
        end
        if not best then break end
        best.chained = true
        links[#links + 1] = { from = { x = from.x, y = from.y }, to = best }
        from = best
    end
    self:Emit("power", { kind = "chain", peg = peg, links = links })
    for _, link in ipairs(links) do
        link.to.chained = nil
        self:Strike(link.to, nil)
    end
end

-- Missiles in the air land when their time is up; the shot waits for them.
function Game:UpdateMissiles(dt)
    local list = self.missiles
    local i = 1
    while i <= #list do
        local m = list[i]
        m.t = m.t - dt
        if m.t <= 0 then
            table.remove(list, i)
            m.target.targeted = nil
            if not m.target.lit and not m.target.gone then
                -- a peg the Whirlwind's blade strikes sets off no waiting charge of its own
                -- the Whirlwind's blade is a Strike (not an Explode)
                if m.whirl then
                    local was = self.whirling
                    self.whirling = true
                    self:StrikeHit(m.target)
                    self.whirling = was
                else
                    self:Strike(m.target, nil)
                end
            end
        else
            i = i + 1
        end
    end
end

-- Every peg within `r` of `peg` is struck as well. A fireball doesn't set
-- off another inside a blast; a bomb caught in one goes off in turn.
function Game:Blast(peg, r, kind, rings, noOrange)
    local was = self.exploding
    self.exploding = true
    self.shotBlast = true
    self.shotBlasts = (self.shotBlasts or 0) + 1     -- the Explode payoffs
    for ring = 1, (rings or 1) + Game.FINKLE * self:Rank("finkle") do
        local reach = r * (1 + Game.RING_GROWTH * (ring - 1))
        self:Emit("explode", { x = peg.x, y = peg.y, r = reach, kind = kind })
        for _, p in ipairs(self.pegs) do
            if p ~= peg and not p.lit and not p.gone and not (noOrange and p.kind == "orange")
                and (p.x - peg.x) ^ 2 + (p.y - peg.y) ^ 2 <= reach * reach then
                self:Strike(p, nil)
                if kind == "bomb" and p.lit then local bs = self:ModStat("bomb"); bs.blown = bs.blown + 1 end
                -- an explosion destroys what it lights there and then, not in the end-of-shot clear
                if p.lit and not p.gone then
                    p.gone = true
                    self.pegsVersion = self.pegsVersion + 1
                    self:Emit("pop", { peg = p })
                end
            end
        end
    end
    self.exploding = was
end

-- Fireball: every peg within reach of `peg` is struck as well.
function Game:Explode(peg)
    self.fireballs = self.fireballs - 1
    self:Blast(peg, Game.FIREBALL_R, "fireball")
end

-- Whirlwind: a blade sweeps once round a thin ring far from `peg`, striking the pegs
-- under the ring's channel as it passes them; the ones inside it are left standing.
function Game:Whirlwind(peg)
    self.whirlwinds = self.whirlwinds - 1
    local lo, hi = Game.WHIRL_R - Game.WHIRL_BAND, Game.WHIRL_R + Game.WHIRL_BAND
    local start, tau = -math.pi / 2, math.pi * 2
    self:Emit("whirlwind", { x = peg.x, y = peg.y, r = Game.WHIRL_R, start = start, time = Game.WHIRL_TIME })
    for _, p in ipairs(self.pegs) do
        if p ~= peg and not p.lit and not p.gone and not p.targeted then
            local dx, dy = p.x - peg.x, p.y - peg.y
            local d2 = dx * dx + dy * dy
            if d2 >= lo * lo and d2 <= hi * hi then
                local turn = ((math.atan2(dy, dx) - start) % tau) / tau
                p.targeted = true
                self.missiles[#self.missiles + 1] = { target = p, t = turn * Game.WHIRL_TIME, whirl = true }
            end
        end
    end
end

-- Strike(N): the N pegs nearest `from` that are still standing, within a fireball's reach,
-- and never a legendary (those are the board's to win) unless Perdition's Blade is held.
-- Every Strike works this way.
function Game:StrikeTargets(from, n)
    local reach = Game.FIREBALL_R * self:StrikeReach()
    -- Lightning Reflexes: one more peg each
    n = n + Game.EARTHSHAKER * self:Rank("earthshaker")
    -- Perdition's Blade: legendaries too
    return self:NearestPegs(from, n, reach, nil, self:Rank("perdition") == 0 and "orange" or nil)
end

-- How far Strikes reach, times their usual (Lightning Shield).
function Game:StrikeReach()
    return 1 + Game.THUNDERFURY_REACH * self:Rank("lightshield")
end

-- Gnomish Death Ray, Strike(N) straight down: the first pegs below the orb, in a
-- narrow column.
function Game:RayTargets(ball)
    local n = Game.DEATH_RAY_N + Game.EARTHSHAKER * self:Rank("earthshaker")
    local half = (Game.DEATH_RAY_W + Game.PEG_R) * self:StrikeReach()
    local col = {}
    for _, p in ipairs(self.pegs) do
        if not p.lit and not p.gone and p.y > ball.y and math.abs(p.x - ball.x) <= half then
            col[#col + 1] = p
        end
    end
    table.sort(col, function(a, b) return a.y < b.y end)
    for i = #col, n + 1, -1 do col[i] = nil end
    return col
end

-- Up to `n` pegs still standing nearest (x, y) of `from`, none further than
-- `reach`; only of `kind` when it is given, never of `notKind`.
function Game:NearestPegs(from, n, reach, kind, notKind)
    local found, r2 = {}, reach * reach
    for _ = 1, n do
        local best, bestD
        for _, p in ipairs(self.pegs) do
            if p ~= from and not p.lit and not p.gone and (not kind or p.kind == kind) and p.kind ~= notKind and not p.picked then
                local d = (p.x - from.x) ^ 2 + (p.y - from.y) ^ 2
                if d <= r2 and (not bestD or d < bestD) then best, bestD = p, d end
            end
        end
        if not best then break end
        best.picked = true
        found[#found + 1] = best
    end
    for _, p in ipairs(found) do p.picked = nil end
    return found
end

-- What an enhanced peg does when it lights, beyond its score: a Bomb goes off.
function Game:PegPower(peg)
    if peg.mod == "bomb" then self:Blast(peg, Game.BOMB_R, "bomb", 1) end
    -- Large Radiant Shard: a Steel peg struck throws shards as a shattered Glass one does
    if peg.mod == "steel" and self:Rank("radiant") > 0 then self:Blast(peg, Game.BOMB_R, "radiant", V("radiant")) end
end

------------------------------------------------------------------------
-- Physics
------------------------------------------------------------------------
-- The bounce: a strike reflects the orb, then
-- its whole speed is scaled by `bounce`, so glancing blows lose speed too. One softer than
-- ROLL_SPEED (five times as easy off a sheer side) only loses the speed into the surface: it rolls.
local function bounceOff(ball, cx, cy, r, bounce)
    local dx, dy = ball.x - cx, ball.y - cy
    local d = math.sqrt(dx * dx + dy * dy)
    if d >= r or d == 0 then return false end
    local nx, ny = dx / d, dy / d
    ball.x, ball.y = cx + nx * r, cy + ny * r          -- push clear
    local vn = ball.vx * nx + ball.vy * ny
    if vn < 0 then
        local impact = (nx > 0.99 or nx < -0.99) and -5 * vn or -vn
        if impact <= Game.ROLL_SPEED * Game.SCALE then
            ball.vx, ball.vy = ball.vx - vn * nx, ball.vy - vn * ny
        else
            ball.vx, ball.vy = (ball.vx - 2 * vn * nx) * bounce, (ball.vy - 2 * vn * ny) * bounce
        end
    end
    return true
end

-- No piece reaches further than this from its centre to touch the orb, so
-- anything whose centre is further off on either axis is skipped unexamined.
local REACH = Game.BALL_R + math.max(Game.PEG_R, Game.BRICK_LEN / 2) + 1

-- The aim guide's grid: while a path is traced nothing on the board moves, so each piece is
-- listed once in every GRID_C cell an orb within reach of it could be in (by its own place
-- and its strand partner's), each list in board order. A step then looks at its cell's list
-- alone, the same pieces in the same order the full walk would find in reach. GRID_M: how far
-- a bounce may push the orb past its cell before the step walks the rest of the board.
local GRID_C, GRID_M = 32, 4
local NO_CELL = { n = 0 }
local function GridAdd(grid, i, x, y)
    local E = REACH + GRID_M
    for cy = math.floor((y - E) / GRID_C), math.floor((y + E) / GRID_C) do
        for cx = math.floor((x - E) / GRID_C), math.floor((x + E) / GRID_C) do
            local key = cy * 4096 + cx
            local list = grid[key]
            if not list then list = { n = 0 }; grid[key] = list end
            if list[list.n] ~= i then list.n = list.n + 1; list[list.n] = i end
        end
    end
end
-- A board with nothing moving keeps its grid until its pieces change.
function Game:TraceGrid()
    local grid, made = self.traceGrid, self.traceGridOf
    local pegs = self.pegs
    local still = not self.movers or #self.movers == 0
    if grid and still and made.pegs == pegs and made.version == self.pegsVersion and made.count == #pegs then
        return grid
    end
    if not grid then grid, made = {}, {}; self.traceGrid, self.traceGridOf = grid, made end
    for _, list in pairs(grid) do
        for j = list.n, 1, -1 do list[j] = nil end
        list.n = 0
    end
    for i = 1, #pegs do
        local p = pegs[i]
        GridAdd(grid, i, p.x, p.y)
        local q = p.link and pegs[p.link]
        if q then GridAdd(grid, i, q.x, q.y) end
    end
    made.pegs, made.version, made.count = still and pegs or nil, self.pegsVersion, #pegs
    return grid
end

-- Goblin Bumpers's bumper `k` (1 left, 2 right): its centre and reach, for the board in play.
function Game.Bumper(k)
    local S = Game.SCALE
    local x = Game.WALL_INSET + Game.BUMPER_IN * S
    if k == 2 then x = Game.WIDTH - x end
    return x, Game.HEIGHT - Game.BUMPER_UP * S, Game.BUMPER_R * S
end

-- Mind Control: each standing, unlit peg near the orb draws it in, strongest halfway
-- out from the peg's edge and fading to nothing at the touch and at MIND_R.
-- An orb held by the pull for MIND_HOLD seconds without touching a peg (hanging
-- under one, or caught in a pocket between a few) breaks free: the pull is off
-- for the rest of its flight.
function Game:MindPull(ball, dt, live)
    if ball.mindOff then return end
    local held = false
    local R, reach = Game.BALL_R, Game.MIND_R * Game.SCALE
    local far = R + math.max(Game.PEG_R, Game.BRICK_LEN / 2) + reach
    local pull = Game.MIND_PULL * Game.SCALE * 4 * dt
    local x, y, pegs = ball.x, ball.y, self.pegs
    for i = 1, #pegs do
        local p = pegs[i]
        if not p.gone and not p.lit then
            local dx, dy = p.x - x, p.y - y
            if dx < far and dx > -far and dy < far and dy > -far then
                local cx, cy, pr = Game.Nearest(p, x, y, pegs)
                dx, dy = cx - x, cy - y
                local d = math.sqrt(dx * dx + dy * dy)
                local t = (d - R - pr) / reach
                if t > 0 and t < 1 then
                    local f = pull * t * (1 - t) / d
                    ball.vx, ball.vy = ball.vx + dx * f, ball.vy + dy * f
                    held = true
                end
            end
        end
    end
    if not held then return end
    ball.mindHeld = (ball.mindHeld or 0) + dt
    if ball.mindHeld >= Game.MIND_HOLD then
        ball.mindOff = true
        if live then self:Emit("mindbreak", { x = ball.x, y = ball.y }) end
    end
end

-- One physics step of Game.STEP for `ball`: gravity, walls, ceiling and every
-- piece it touches. Shared by the real flight and the aim guide, so the guide
-- shows the path the orb will actually take. With `live`, struck pegs light
-- up; without, nothing in the game changes. Returns the first piece touched.

function Game:Move(ball, live, grid)
    local dt = Game.STEP
    local buffs = self.buffs
    local wallBounce = Game.WALL_BOUNCE
    ball.vy = ball.vy + Game.GRAVITY * dt
    local R = Game.BALL_R
    local pegs = self.pegs
    if self.mindShot then self:MindPull(ball, dt, live) end
    ball.x, ball.y = ball.x + ball.vx * dt, ball.y + ball.vy * dt
    local LEFT, RIGHT = Game.WALL_INSET + R, Game.WIDTH - Game.WALL_INSET - R
    do
        local hit = false
        -- (the bounce as in bounceOff: a sheer side, so only the faintest touch slides)
        local side = ball.x < LEFT and 1 or ball.x > RIGHT and -1
        if side then
            ball.x, ball.wall, ball.wallRun, hit = side == 1 and LEFT or RIGHT, true, 0, true
            if ball.vx * side < 0 then
                if -5 * ball.vx * side <= Game.ROLL_SPEED * Game.SCALE then
                    ball.vx = 0
                else
                    ball.vx, ball.vy = -ball.vx * wallBounce, ball.vy * wallBounce
                end
            end
        end
        -- a Wall shot
        if hit and live then self.shotWalls = (self.shotWalls or 0) + 1 end
    end
    if ball.y < Game.CEILING + R and ball.vy < 0 then
        ball.y, ball.vx, ball.vy = Game.CEILING + R, ball.vx * wallBounce, -ball.vy * wallBounce
    end
    if buffs and buffs.goblinbumpers then
        -- Goblin Bumpers: the corner bumpers kick the orb away harder than it came
        for k = 1, 2 do
            local bx, by, br = Game.Bumper(k)
            if bounceOff(ball, bx, by, R + br, Game.BUMPER_BOUNCE) then
                local dx, dy = ball.x - bx, ball.y - by
                local d = math.sqrt(dx * dx + dy * dy)
                local out = (ball.vx * dx + ball.vy * dy) / d
                local least = Game.BUMPER_KICK_MIN * Game.SCALE
                if out < least then
                    ball.vx, ball.vy = ball.vx + dx / d * (least - out), ball.vy + dy / d * (least - out)
                end
                -- once a strike, not every step it touches
                if live and (ball.sulBump ~= k or (ball.run or 0) - (ball.sulRun or 0) > 12) then
                    ball.sulBump, ball.sulRun = k, ball.run or 0
                    ball.wall = false
                    self:Bonus(V("goblinbumpers"), "goblinbumpers", bx, by - br)
                    self:Emit("bumper", { k = k, x = bx, y = by - br })
                end
            end
        end
    end

    -- Phase Shift: while it lasts (and on until the orb is clear of every peg) pegs don't bounce it
    local phasing, inside = ball.phase and (ball.phase > 0 or ball.phaseIn), false
    if ball.phase then ball.phase = ball.phase - dt end
    local touched
    -- the orb's place, read again after anything that may have moved it
    local bx, by = ball.x, ball.y
    -- with the aim guide's grid, only the pieces listed in the orb's cell (see TraceGrid)
    local list, lx0, ly0, lx1, ly1
    if grid then
        local cx, cy = math.floor(bx / GRID_C), math.floor(by / GRID_C)
        list = grid[cy * 4096 + cx] or NO_CELL
        lx0, ly0 = cx * GRID_C - GRID_M, cy * GRID_C - GRID_M
        lx1, ly1 = lx0 + GRID_C + 2 * GRID_M, ly0 + GRID_C + 2 * GRID_M
    end
    local count, k = #pegs, 0
    while true do
        local i
        k = k + 1
        if list then
            if k > list.n then break end
            i = list[k]
        else
            if k > count then break end
            i = k
        end
        local p = pegs[i]
        local near, q = false, nil
        if not p.gone then
            local dx, dy = p.x - bx, p.y - by
            near = dx < REACH and dx > -REACH and dy < REACH and dy > -REACH
            q = p.link and pegs[p.link]
            if q and q.gone then q = nil end
            -- strand pegs sit up to 1.5 STRAND apart, further than REACH: an orb by the far
            -- end of the line is in reach of that end's peg (else it sinks into the strand)
            if not near and q then
                local ex, ey = q.x - bx, q.y - by
                near = ex < REACH and ex > -REACH and ey < REACH and ey > -REACH
            end
        end
        if near then
            local cx, cy, pr = Game.Nearest(p, ball.x, ball.y, pegs)
            -- a strand: between this peg and the next the orb meets the line joining them, so it
            -- rolls along the strand smoothly instead of settling in the notch between two pegs
            local hx, hy, hit, rail = cx, cy, p, false
            if q then
                local ex, ey = q.x - p.x, q.y - p.y
                local t = ((ball.x - p.x) * ex + (ball.y - p.y) * ey) / (ex * ex + ey * ey)
                if t > 0 then
                    if t > 1 then t = 1 end
                    hx, hy, rail = p.x + ex * t, p.y + ey * t, t < 1
                    if t > 0.5 then hit = q end
                end
            end
            if phasing and (cx - ball.x) ^ 2 + (cy - ball.y) ^ 2 < (R + pr) ^ 2 then
                inside = true
                ball.hitPeg = true
                if live then self:Strike(p, ball) end
            elseif bounceOff(ball, hx, hy, R + pr, (p.angle and Game.BRICK_BOUNCE or Game.BOUNCE)) then
                -- an orb all but balanced on a round peg is eased off the side
                -- it already leans to: never random, so the guide can foresee it
                if not p.angle and not rail and ball.vx < 8 and ball.vx > -8 then
                    ball.vx = ball.vx + (ball.x >= p.x and 3 or -3)
                end
                touched = touched or hit
                ball.hitPeg, ball.mindHeld = true, 0
                if live then
                    ball.touching, ball.touchNow = hit, true
                    self:Strike(hit, ball)
                    -- a style shot counts from the last thing the orb touched
                    ball.run, ball.wall = 0, false
                end
            end
            bx, by = ball.x, ball.y
            -- pushed out of its cell's reach: the rest of the board the plain way
            if list and (bx < lx0 or bx > lx1 or by < ly0 or by > ly1) then list, k = nil, i end
        end
    end
    if ball.phase then
        ball.phaseIn = inside
        if ball.phase <= 0 and not inside then ball.phase, ball.phaseIn = nil, nil end
    end
    return touched
end

local NO_BUCKETS = {}       -- Divine Fever: no bucket to catch with

function Game:StepBall(ball)
    self:Move(ball, true)
    local R = Game.BALL_R
    local moved = math.sqrt(ball.vx * ball.vx + ball.vy * ball.vy) * Game.STEP
    ball.run = (ball.run or 0) + moved
    if ball.wall then ball.wallRun = (ball.wallRun or 0) + moved end

    -- the bucket: its rims are posts, its mouth catches
    local half = self.bucketW / 2
    local rimY = Game.BUCKET_Y - Game.BUCKET_H / 2
    -- the bucket only catches the shot's own orb, and only once it has touched a peg itself:
    -- otherwise the mouth is shut and the orb falls past (no free orb back to spam with).
    -- Pegs a buff lit as the orb left (a Strike or Explode on launch) do not count, and an
    -- orb made mid-shot (Mirror Image) is never caught
    local open = (ball.shot and ball.hitPeg) or (ball.arrow and (self.shotHits or 0) > 0)   -- (an arrow still drops in, for nothing)
    local fever = self.shotFever ~= nil
    if fever then
        -- Divine Fever: the bonus buckets have taken the bucket's place; their
        -- dividers are posts like its rims
        local n = #Game.FEVER_BUCKETS
        local w = (Game.WIDTH - 2 * Game.WALL_INSET) / n
        local hw, top = Game.FEVER_BUMPER_W / 2, rimY - Game.FEVER_BUMPER_UP
        for k = 1, n - 1 do
            local x = Game.WALL_INSET + k * w
            -- the flat top (nearest point on it), then the pillar under it down to the rim
            local cx = math.max(x - hw, math.min(x + hw, ball.x))
            local cy = math.max(top, math.min(rimY, ball.y))
            local hit = bounceOff(ball, cx, top, R + 3, Game.FEVER_BUMPER_BOUNCE)
                or bounceOff(ball, x, cy, R + 2, 0.6)
            -- the board's bumper shows the strike (once a strike, not every step it touches)
            if hit and (ball.bumper ~= k or ball.run - (ball.bumpRun or 0) > 12) then
                ball.bumper, ball.bumpRun = k, ball.run
                self:Emit("feverbump", { k = k, x = x, y = top })
            end
        end
        -- under the rim, an unseen wall runs on down from each pillar to the floor: the
        -- bucket whose mouth the orb went into is the one it lands in (it can't slip under a bumper)
        if ball.y > rimY then
            local slot = ball.feverSlot or self:FeverSlot(ball.x)
            ball.feverSlot = slot
            local lo, hi = Game.WALL_INSET + (slot - 1) * w + R + 2, Game.WALL_INSET + slot * w - R - 2
            if slot > 1 and ball.x < lo then
                ball.x = lo
                if ball.vx < 0 then ball.vx = -ball.vx * 0.6 end
            elseif slot < n and ball.x > hi then
                ball.x = hi
                if ball.vx > 0 then ball.vx = -ball.vx * 0.6 end
            end
        else
            ball.feverSlot = nil
        end
    end
    for _, bx in ipairs(fever and NO_BUCKETS or self:BucketXs()) do
        local rim = bounceOff(ball, bx - half, rimY, R + 2, Game.WALL_BOUNCE) or bounceOff(ball, bx + half, rimY, R + 2, Game.WALL_BOUNCE)
        -- a ramp slopes out and down from each post, so an orb can't slip
        -- under the barrel: off its side it glances away outward
        local side = ball.x < bx and -1 or 1
        if not rim and math.abs(ball.x - bx) > half and ball.y > rimY - R - 2 then
            local x0 = bx + side * half
            local t = math.max(0, math.min(1, (side * (ball.x - x0) * Game.RAMP_W + (ball.y - rimY) * Game.RAMP_DROP)
                / (Game.RAMP_W * Game.RAMP_W + Game.RAMP_DROP * Game.RAMP_DROP)))
            if bounceOff(ball, x0 + side * Game.RAMP_W * t, rimY + Game.RAMP_DROP * t, R + 1.5, Game.WALL_BOUNCE) then
                ball.rim = true      -- a lucky catch off it still counts
            end
        end
        -- inside, the staves: an orb in the mouth bounces off the barrel's inner wall
        if not rim and ball.y > rimY and math.abs(ball.x - bx) < half and half - math.abs(ball.x - bx) < R + 2 then
            ball.x = bx + side * (half - R - 2)
            if ball.vx * side > 0 then ball.vx = -ball.vx * Game.WALL_BOUNCE end
            rim = true
        end
        if rim then ball.rim = true end
        if open and not ball.caught and ball.vy > 0 and ball.y + R >= rimY and ball.y < Game.BUCKET_Y + Game.BUCKET_H / 2
            and math.abs(ball.x - bx) < half - R * 0.6 then
            ball.caught = true
            if ball.rim then self:Style("lucky", ball) end
        end
    end
    if ball.y + R > Game.HEIGHT - Game.FRAME_EDGE + Game.LOSS_SINK then
        if fever then
            -- into a bonus bucket: no shield or Soulstone sends it back up
            ball.lost, ball.binned = true, true
            self:FeverLand(ball)
        elseif self:Rank("shield") > 0 and not self.shieldUsed then
            -- Drillborer Disk: bounced back up to the top, once a board
            self.shieldUsed = true
            ball.y, ball.vy = Game.HEIGHT - R * 2, -math.sqrt(2 * Game.GRAVITY * (Game.HEIGHT - 90))
            ball.run, ball.wall, ball.rim = 0, false, false
            self:GiveOrbs("shield", Game.SHIELD_ORBS)
            self:Emit("shield", { x = ball.x })
        elseif self.soulstones > 0 then
            -- a Soulstone: the orb drops back in from the top, where it fell
            self.soulstones = self.soulstones - 1
            ball.y, ball.vy, ball.vx = R + 2, 60, ball.vx * 0.5
            ball.run, ball.wall, ball.rim = 0, false, false
            self:Emit("soulstone", { x = ball.x, left = self.soulstones })
        else
            ball.lost = true
        end
    end
end

-- An orb wedged between pegs: after a third of a second barely moving, the peg it
-- rests on is taken away. Run once a physics step (so both sides of a duel agree).
-- "Barely moving" is the distance it travelled, not just where it ended up: an orb
-- bouncing on a peg can come back to the same spot a moment later.
-- An orb that keeps working at one peg (rocking, rolling slowly round it, hopping on
-- it) is not "barely moving", so that peg also goes once the orb has been on it
-- PEG_HOLD seconds (brief breaks in contact don't restart the count).
Game.STUCK_TIME, Game.STUCK_PATH = 0.35, 10
Game.PEG_HOLD, Game.PEG_GAP = 0.5, 0.15
function Game:BreakStuck(peg, ball)
    if not peg.lit then self:Strike(peg, ball) end
    peg.gone = true
    self.pegsVersion = self.pegsVersion + 1
    self:Emit("pop", { peg = peg, stuck = true })
    ball.cp, ball.ct = nil, 0
end

function Game:CheckStuck(ball, dt)
    -- time on one peg
    if ball.touchNow then
        ball.touchNow, ball.cgap = false, 0
        if ball.cp ~= ball.touching then ball.cp, ball.ct = ball.touching, 0 end
    elseif ball.cp then
        ball.cgap = (ball.cgap or 0) + dt
        if ball.cgap > Game.PEG_GAP then ball.cp, ball.ct = nil, 0 end
    end
    if ball.cp then
        ball.ct = (ball.ct or 0) + dt
        if ball.cp.gone then
            ball.cp, ball.ct = nil, 0
        elseif ball.ct >= Game.PEG_HOLD then
            self:BreakStuck(ball.cp, ball)
            ball.still, ball.sx, ball.sy, ball.path = 0, ball.x, ball.y, 0
            return
        end
    end

    ball.still = (ball.still or 0) + dt
    if ball.px then ball.path = (ball.path or 0) + math.sqrt((ball.x - ball.px) ^ 2 + (ball.y - ball.py) ^ 2) end
    if ball.still < Game.STUCK_TIME then return end
    local moved, path = (ball.x - (ball.sx or ball.x)) ^ 2 + (ball.y - (ball.sy or ball.y)) ^ 2, ball.path or 0
    ball.still, ball.sx, ball.sy, ball.path = 0, ball.x, ball.y, 0
    if moved > 16 or path > Game.STUCK_PATH then return end
    -- only a peg it is touching
    local best, bestD
    for _, p in ipairs(self.pegs) do
        if not p.gone then
            local cx, cy, r = Game.Nearest(p, ball.x, ball.y, self.pegs)
            local d = math.sqrt((cx - ball.x) ^ 2 + (cy - ball.y) ^ 2) - r - Game.BALL_R
            if d <= 2 and (not bestD or d < bestD) then best, bestD = p, d end
        end
    end
    if best then self:BreakStuck(best, ball) end
end

-- The path the aim guide shows: the first stretch, up to the first peg
-- (longer with Steady Hand).
--
-- The aim guide asks for this every frame, but the path only changes with the
-- aim or the board, so the last one is kept and handed back until one of
-- those moves. The returned list is shared: read it, don't change it.
-- With Mind Vision the guide runs the whole path, bounces and all. On a
-- board with moving pieces it is worked out again ten times a second.
local NO_GUIDE = {}
function Game:Preview(angle, maxTime, sampleEvery)
    sampleEvery = sampleEvery or 4   -- a point every this many 1/120 s steps
    local bounces = 0
    local full = self:FullGuide()
    if not full and self:Rank("blind") > 0 then return NO_GUIDE end   -- Blind: no guide at all
    if full then
        maxTime, bounces = Game.INSIGHT_TIME, Game.INSIGHT_BOUNCES
    else
        maxTime = maxTime or Game.GUIDE_TIME
    end
    local tick = #self.movers > 0 and math.floor(self.moveT * 10) or 0
    local c = self.previewCache
    if c and c.angle == angle and c.maxTime == maxTime and c.every == sampleEvery and c.tick == tick
        and c.version == self.pegsVersion and c.pegs == self.pegs then
        return c.pts
    end
    -- the guide is retraced whenever the aim moves: the last path's list and
    -- points are written over, so aiming makes no garbage
    if not c then c = {}; self.previewCache = c end
    c.pts = self:TracePath(angle, maxTime, sampleEvery, bounces, c.pts)
    c.angle, c.maxTime, c.every, c.tick, c.version, c.pegs = angle, maxTime, sampleEvery, tick, self.pegsVersion, self.pegs
    return c.pts
end

-- `into`: a list from an earlier trace to fill again (its points are reused).
function Game:TracePath(angle, maxTime, sampleEvery, bounces, into)
    bounces = bounces or 0
    local speed = self:LaunchSpeed()
    -- a stand-in orb, wiped and reused from trace to trace
    local ball = self.traceBall
    if ball then
        for k in pairs(ball) do ball[k] = nil end
    else
        ball = {}; self.traceBall = ball
    end
    ball.x, ball.y, ball.vx, ball.vy = Game.LAUNCH_X, Game.LAUNCH_Y, math.sin(angle) * speed, math.cos(angle) * speed
    -- the same steps the real orb takes; a point every sampleEvery 1/120 s
    local perSample = math.max(1, math.floor(sampleEvery / 120 / Game.STEP + 0.5))
    local pts, count, t, n, touching = into or {}, 0, 0, 0, nil
    local grid = self:TraceGrid()
    -- while aiming, the guide bends as the next shot will if Mind Control is banked for it
    local mind = self.mindShot
    if self.state == "AIM" then self.mindShot = (self.minds or 0) + (self.mindsNext or 0) > 0 end
    while t < maxTime do
        local now = self:Move(ball, nil, grid)
        t, n = t + Game.STEP, n + 1
        if n % perSample == 0 then
            count = count + 1
            local pt = pts[count]
            if not pt then
                local spare = pts.spare
                pt = spare and spare[#spare]
                if pt then spare[#spare] = nil else pt = {} end
                pts[count] = pt
            end
            pt[1], pt[2] = ball.x, ball.y
        end
        -- a new piece is a new bounce; rolling along one brick is not
        if now and now ~= touching then
            if bounces == 0 then break end
            bounces = bounces - 1
        end
        touching = now
        if ball.y > Game.HEIGHT then break end
    end
    self.mindShot = mind
    -- a shorter path than last time: the spare points wait for a longer one
    if #pts > count then
        local spare = pts.spare or {}
        pts.spare = spare
        for i = #pts, count + 1, -1 do spare[#spare + 1] = pts[i]; pts[i] = nil end
    end
    return pts
end

-- Where the buckets are (one: the list is reused).
local bucketList = { 0 }
function Game:BucketXs()
    if self.duel then return NO_BUCKETS end
    bucketList[1] = self.bucketX
    return bucketList
end

-- The sweep: a cosine about the middle (slow at the ends, quickest mid-way), starting from
-- the middle heading right; bucketT is how far into the cycle it is
function Game:MoveBucket(dt)
    self.bucketT = ((self.bucketT or 0) + dt) % Game.BUCKET_PERIOD
    local a = 2 * math.pi * self.bucketT / Game.BUCKET_PERIOD
    local half = self.bucketW / 2
    -- never past the board's trim, the same walls the orb bounces off (a widened bucket swings less)
    local lo, hi = Game.WALL_INSET + half, Game.WIDTH - Game.WALL_INSET - half
    self.bucketX = math.max(lo, math.min(hi, Game.WIDTH / 2 + Game.BucketSwing() * math.sin(a)))
    self.bucketDir = math.cos(a) >= 0 and 1 or -1
end

function Game:Update(dt)
    if self.state == "PAUSED" or self.state == "OVER" or self.state == "WON" then return end
    if self.orbs > Game.MAX_ORBS then self.orbs = Game.MAX_ORBS end
    dt = math.min(dt, 0.05)
    self.time = self.time + dt
    self:MoveBucket(dt)
    -- while aiming the moving pieces may be hurried along (the band's fast-forward), never in a shot
    if self.state ~= "BUFF" then self:MovePegs(self.state == "AIM" and dt * (self.aimRate or 1) or dt) end

    if self.state == "FLYING" then
        self.shotTime = (self.shotTime or 0) + dt
        -- whole steps of Game.STEP whatever the frame rate, the same steps the
        -- aim guide takes; what is left over waits for the next frame
        self.stepDebt = (self.stepDebt or 0) + dt
        while self.stepDebt >= Game.STEP do
            self.stepDebt = self.stepDebt - Game.STEP
            for i = #self.balls, 1, -1 do
                local ball = self.balls[i]
                ball.px, ball.py = ball.x, ball.y      -- where it was a step ago (drawn between, in slow motion)
                self:StepBall(ball)
                if ball.caught and ball.arrow then
                    table.remove(self.balls, i)          -- a Multi-Shot arrow: no orb back
                    self:Emit("lost", { x = ball.x, arrow = true })
                elseif ball.caught then
                    table.remove(self.balls, i)
                    self:CatchOrb()
                    self:Emit("bucket", { x = ball.x, clone = ball.clone })
                elseif ball.lost then
                    table.remove(self.balls, i)
                    -- Goblin Jumper Cables: the board's first orb lost may come back
                    if ball.shot and not self.boardCables and self:Rank("jumpercables") > 0 then
                        self.boardCables = true
                        if self:Proc(V("jumpercables") / 100) then
                            self.orbs = math.min(Game.MAX_ORBS, self.orbs + V("jumpercables", 2))
                            self:CreditProc("jumpercables")
                            self:Emit("orbs", { key = "jumpercables", orbs = V("jumpercables", 2) })
                        end
                    end
                    self:Emit("lost", { x = ball.x, binned = ball.binned, extra = not ball.shot })
                else
                    self:CheckStuck(ball, Game.STEP)
                end
            end
            if #self.balls == 0 then break end
        end
        self:UpdateMissiles(dt)
        if #self.balls == 0 and #self.missiles == 0 and not self.shotBombed and self.lastStruck
            and self:Rank("livingbomb") > 0 then
            -- Living Bomb: the last peg an orb struck goes off as the shot ends
            -- (anything it sets going, missiles and all, still lands this shot)
            self.shotBombed = true
            self:Blast(self.lastStruck, Game.LIVING_BOMB_R, "livingbomb", Game.LIVING_N)
        end
        if #self.balls == 0 and #self.missiles == 0 then
            self:Tally()
            self.state = "CLEARING"
            self.popTimer = 0
            -- the gap between pops shrinks on a big shot so the whole clear stays short
            local lit = 0
            for _, p in ipairs(self.pegs) do
                if p.lit and not p.gone then lit = lit + 1 end
            end
            self.popGap = math.max(Game.POP_MIN, math.min(Game.POP_DELAY, Game.POP_SPAN / math.max(1, lit)))
        end
    elseif self.state == "CLEARING" then
        self.popTimer = self.popTimer - dt
        self.presentLeft = math.max(0, (self.presentLeft or 0) - dt)
        if self.popTimer <= 0 then
            -- as many pegs leave this frame as the gap allows
            local gap, popped = self.popGap or Game.POP_DELAY, false
            for _, p in ipairs(self.pegs) do
                if self.popTimer > 0 then break end
                if p.lit and not p.gone then
                    p.gone = true
                    self.pegsVersion = self.pegsVersion + 1
                    self:Emit("pop", { peg = p })
                    self.popTimer = self.popTimer + gap
                    popped = true
                end
            end
            if popped then
                self.popTimer = math.max(self.popTimer, 0)
                return
            end
            self.popTimer = gap
            -- the screen is still counting the shot up (the host sets presentLeft): the
            -- next shot, or the board's end, waits for its score to land
            if (self.presentLeft or 0) > 0 then return end
            self:EndShot()
        end
    elseif self.state == "LEVELCLEAR" then
        self.clearTimer = self.clearTimer - dt
        if self.clearTimer <= 0 then
            if self.level >= Game.MAX_BOARDS or self.single then
                -- the last board (or the one board picked): the run is won
                self.state = "WON"
                self:Emit("won", { score = self.score, level = self.level })
                return
            end
            -- a buff before the next board (none in Classic mode)
            self.shopUpgraded = nil
            local offer = self.classic and {} or self:BuffChoices()
            if #offer > 0 then
                self.offer = offer
                self.shop = self:ShopChoices()
                self.orbRerolls = 0
                self.state = "BUFF"
                self:Emit("buffs", { choices = offer, level = self.level })
            else
                self:NextBoard()
            end
        end
    end
end

-- The shot is over: the buffs that grow on its shape grow, then its Base (the pegs'
-- and the buffs') times its Mult is its score.
function Game:Tally()
    self:ShotGrowth()
    -- a shot that struck no peg scores nothing, whatever the buffs would add
    if (self.shotHits or 0) <= 0 and not self.shotStruck then
        -- Classic mode: a coin toss for the orb back
        local won = self.classic and self.random() < Game.CLASSIC_COIN
        if won then self.orbs = self.orbs + 1 end
        self:Emit("nopegs", { coin = self.classic, won = won })
        return
    end
    local steps = {}
    local chips = Game.Finite((self.shotChips or 0) + self:ShotBase(true, steps))
    if chips <= 0 then return end
    local board = self:RunMult(true, true)
    local steel = self:SteelStanding()
    local mult = Game.Finite(self:ShotMult(true, steps))
    self.shotMult = mult
    -- the shot's end on the tape: the Steel standing, then the buffs' Base, +Mult and x's
    if #steel > 0 then
        self:Tape("x", 1 + Game.STEEL_X * #steel, "steel")
        local st = self:ModStat("steel")
        st.standing, st.x = st.standing + #steel, st.x + Game.STEEL_X * #steel
    end
    for _, st in ipairs(steps) do
        self:Tape(st.kind == "flat" and "c" or st.kind == "add" and "a" or st.kind == "finalx" and "x" or "t", st.value, st.key)
    end
    local total = Game.Finite(chips * mult)
    self:CreditShot(total)
    local points = math.floor(total + 0.5)
    self.score = Game.Finite(self.score + points)
    self.shotScore = Game.Finite(self.shotScore + points)
    self.presentLeft = 0
    -- `board` is the running Mult the pegs built; the steps are the buffs' at the shot's end
    self:Emit("tally", { chips = chips, mult = mult, points = points, steps = steps, board = board, steel = steel })
end

-- What a shot's shape grows, as it ends (before it is scored: it counts this shot),
-- and the orbs a shot can earn.
function Game:ShotGrowth()
    local legendary = self:Shape("legendary")
    -- the wanted shape: orbs the first time it is made each board
    local wanted = self:WantedKey()
    if wanted and not self.orderDone and self:MadeWanted() then
        self.orderDone = true
        self:GiveOrbs(wanted, V(wanted, 2), true)
        self:Emit("orbs", { key = wanted, orbs = V(wanted, 2) })
    end
end

-- The board is cleared: Gold pegs standing pay, buffs grow their sell value, the
-- Fading ones wear, Rumsey Rum may spoil.
function Game:BoardCleared()
    for _, m in ipairs(Game.MAKERS) do
        if self:Rank(m[1]) > 0 then self:AddToBag(m[2], V(m[1]), m[1]) end
    end
    if self:Rank("alchemist") > 0 then
        self:AlchemistBag(V("alchemist"))
    end
    self:Wear("board")
    if self:Rank("rumsey") > 0 and self:Proc(V("rumsey", 2) / 100) then
        self.rumSpoiled = true
        self:CreditProc("rumsey")
        self:Expire("rumsey")
    end
end

function Game:EndShot()
    self.streak = self.shotOrange and ((self.streak or 0) + 1) or 0
    self.quiet = self.shotOrange and 0 or ((self.quiet or 0) + 1)    -- Stealth
    self:Wear("shot")
    -- a free orb at each score mark on this board (in Classic, in this shot)
    local got, marks = self:FreeProgress(), self:FreeMarks()
    while marks[(self.freeGiven or 0) + 1] and got >= marks[(self.freeGiven or 0) + 1] do
        self.freeGiven = (self.freeGiven or 0) + 1
        self.orbs = self.orbs + 1
        self:Emit("free", { score = math.floor(marks[self.freeGiven]) })
    end
    if self:OrangesLeft() == 0 then
        self:BoardCleared()
        -- orbs left are not points: they carry on as the run's lifeline (in Classic, which
        -- carries none, they are classic points instead)
        local mult, left, bonus = self:DisplayMult(), self.orbs, 0
        if self.classic and not self.duel then
            bonus = left * Game.CLASSIC_ORB_BONUS
            self.score = self.score + bonus
        elseif not self.classic and not self.duel and not self.single and self.level >= Game.MAX_BOARDS then
            -- the run is won: each orb still in hand is worth a flat bonus
            bonus = left * Game.RUN_ORB_BONUS
            self.score = self.score + bonus
        end
        -- the next board's fresh orbs are paid now, so the shop sees (and can spend)
        -- the running total; NextBoard only settles any difference the shop made
        self.refillPaid = nil
        if not self.classic and self.level < Game.MAX_BOARDS then
            local fresh = self:Refill(self.level + 1)
            self.refillPaid = fresh
            self.orbs = math.min(Game.MAX_ORBS, self.orbs + fresh)
        end
        self.state = "LEVELCLEAR"
        self.clearTimer = self.duel and Game.DUEL_CLEAR_TIME or Game.CLEAR_TIME
        self:Emit("levelClear", { level = self.level, bonus = bonus, orbs = self.orbs, left = left, mult = mult })
    elseif self.orbs <= 0 then
        self.state = "OVER"
        self:Emit("over", { score = self.score, level = self.level })
    else
        self.state = "AIM"
        self.readyAt = self.time
        self:PickPurple()
        self:Emit("ready", {})
    end
end

function Game:Pause()
    if self.state == "AIM" or self.state == "FLYING" or self.state == "CLEARING" or self.state == "LEVELCLEAR" then
        self.resumeState = self.state
        self.state = "PAUSED"
    end
end

function Game:Resume()
    if self.state == "PAUSED" then self.state = self.resumeState or "AIM" end
end
