local _, ns = ...
-- Tower Defense: the rules and the simulation (pure logic, no WoW API).
-- Field coordinates: (0, 0) is the top-left of the map, y grows downwards.
--
-- Creatures walk the roads in layers: each hit peels a layer and leaves the
-- creature below it, so damage is counted in layers, not hit points. Towers
-- stand anywhere off the road. Everything moves in fixed steps of Game.STEP,
-- whatever the frame rate; fast-forward simply takes more steps a frame.
--
-- Shots fly: a tower launches one, it chases its target at the tower's own
-- speed, and the damage lands where it hits. Melee and beams land at once.
--
-- Events (self.onEvent): place, sell, upgrade, launch, impact, splash, pop, blocked,
-- leak, bossDown, regrow, nuke, caltrops, caltropsGone, waveStart, waveEnd, clear, over, won.

local HL = ns.GemWaves
local LAYERS, BOSSES, TOWERS, TOWER_BY_KEY = HL.LAYERS, HL.BOSSES, HL.TOWERS, HL.TOWER_BY_KEY

local Game = {}
Game.__index = Game
HL.Game = Game

Game.W, Game.H = 560, 500       -- the map; the shop strip sits below it
Game.ZOOM = 432 / 560           -- drawn zoomed out to fit the window's 432 x 386 (room for
                                -- long roads with the waves kept big)
Game.STEP = 1 / 30
Game.BASE_SPEED = 56            -- px a second for a ruby at speed 1: a tenth of the
                                -- field's width a second
-- Global gem pace: everything walks 25% slower than BASE_SPEED on every difficulty.
Game.PACE = 0.75
Game.PATH_R = 20                -- half the road's width: a road, a tower and a gem sit
Game.TOWER_R = 15
Game.DIST_UNIT = 0.87           -- px to a distance unit: a plain Hunter reaches 100 units, 87 px
Game.REGROW_TIME = 2.5          -- seconds untouched before a regrower grows a layer back
Game.MAX_ENEMIES = 350          -- spawns wait while this many are on the road (measured: the cost
                                -- climbs steeply past this; big waves carry their weight in elites)
-- Crowd control, kept in check
Game.SHOCK_IMMUNE = 1.5         -- seconds a creature shrugs off a stun after one wears off
Game.SPREAD_ANGLE = 0.24        -- radians between Triple Darts' darts
Game.DART_R = 13                -- how near a dart's line passes to strike a creature
Game.DART_THROW = 2             -- a dart flies this many times its tower's range, well past the circle
Game.HEAVY_FROM = 8             -- `heavy` damage counts against onyx (zebra) and up (not elites)
Game.PLATE = 3                  -- hits a fortified creature's armour soaks before it breaks
Game.PYRO_SPLASH = 8            -- a heavy shot's blast is this much wider
Game.PYRO_SPEED = 200           -- and it flies slower
Game.UNDO_TIME = 3              -- seconds of play a purchase or sale can still be undone

local sqrt, min, max, floor = math.sqrt, math.min, math.max, math.floor

local canSee   -- defined with the targeting code below

-- What a gem cracks into: its `children`, or the one below it.
local ONE_DOWN = {}
for i = 2, #LAYERS do ONE_DOWN[i] = { i - 1 } end
local function childrenOf(layer)
    return LAYERS[layer].children or ONE_DOWN[layer]
end
Game.ChildrenOf = childrenOf

-- How many layers a creature still holds, for lives lost.
local function rbe(layer)
    local def = LAYERS[layer]
    local total = def.shell or 1
    for _, c in ipairs(childrenOf(layer) or {}) do total = total + rbe(c) end
    return total
end
Game.RBE = rbe

-- The same for an elite, with whatever it would leave behind.
local function bossRbe(key, childLayer, hp)
    local def = BOSSES[key]
    local total = hp or def.hp
    if def.brood then
        for _, k in ipairs(def.brood) do total = total + bossRbe(k) end
        return total
    end
    local inner = def.childBoss and bossRbe(def.childBoss) or rbe(childLayer or def.childLayer)
    return total + def.children * inner
end
Game.BossRBE = bossRbe

------------------------------------------------------------------------
-- Roads
------------------------------------------------------------------------
local function prepareLane(points)
    local lane = { segs = {}, total = 0 }
    for i = 1, #points - 1 do
        local a, b = points[i], points[i + 1]
        local dx, dy = b[1] - a[1], b[2] - a[2]
        local len = sqrt(dx * dx + dy * dy)
        lane.segs[#lane.segs + 1] = { x = a[1], y = a[2], ux = dx / len, uy = dy / len, len = len, at = lane.total,
            x2 = b[1], y2 = b[2] }
        lane.total = lane.total + len
    end
    return lane
end

local prepared = {}
function Game.Lanes(map)
    if not prepared[map.key] then
        local lanes = {}
        for i, pts in ipairs(map.lanes) do lanes[i] = prepareLane(pts) end
        prepared[map.key] = lanes
    end
    return prepared[map.key]
end

-- Distance from (px, py) to the segment s.
local function segDist2(s, px, py)
    local t = (px - s.x) * s.ux + (py - s.y) * s.uy
    if t < 0 then t = 0 elseif t > s.len then t = s.len end
    local cx, cy = s.x + s.ux * t, s.y + s.uy * t
    return (px - cx) ^ 2 + (py - cy) ^ 2
end

------------------------------------------------------------------------
-- Tower stats
------------------------------------------------------------------------
local SWITCHES = { detect = true, slow = true, freeze = true, multi = true, bossMul = true, dtype = true,
    pierceArmor = true, style = true, speed = true, spread = true,
    auraRate = true, auraRange = true, auraDetect = true, auraPierce = true, auraCash = true, auraAll = true, auraCall = true,
    throw = true, spin = true, hitR = true, burst = true, seekReach = true,
    fly = true, flySpeed = true, wing = true, reveal = true,
    noArmor = true, water = true, flight = true, boomerang = true, nova = true, swarm = true,
    pyro = true, pyroDmg = true, pyroMul = true, pyroSplash = true, pyroType = true, pyroSpeed = true, zone = true,
    shock = true, seek = true, frag = true, cluster = true, burn = true, cripple = true, distract = true,
    chain = true, chainR = true, arc = true, arcR = true, whirl = true, whirlBack = true, whirlN = true, whirlPop = true,
    glue = true, soak = true, glueDot = true, splat = true,
    chill = true, chillLinger = true, viral = true, shards = true, iceLayers = true, perma = true,
    shockSmall = true, popBlack = true, noFrozen = true, noRing = true, jitter = true,
    noMain = true, temple = true, discount = true, auraR = true, farm = true }

-- every tower sees this much further than its listed range
local RANGE_BONUS = 1.1
local LOOPS_KNOWN = { large = true, small = true, eight = true }

-- The stats of tower `def` with `a` tiers on path 1 and `b` on path 2.
function Game.Stats(def, a, b)
    local s = {}
    for k, v in pairs(def.base) do s[k] = v end
    s.pierce, s.splash, s.dmg = s.pierce or 1, s.splash or 0, s.dmg or 0
    for p, tiers in ipairs({ a or 0, b or 0 }) do
        for t = 1, tiers do
            for k, v in pairs(def.paths[p][t]) do
                if k ~= "key" and k ~= "icon" and k ~= "cost" then
                    if k == "extra" then
                        -- a second weapon: its own stats, built in Restat
                        s.extras = s.extras or {}
                        s.extras[#s.extras + 1] = v
                    elseif k == "blast" then s.blast = max(s.blast or 0, v)    -- the biggest cap counts
                    elseif k == "auto" then s.auto, s.autoKey = v, def.paths[p][t].key   -- a tier-4 power (Game:Auto)
                    elseif SWITCHES[k] then s[k] = v
                    elseif k == "rate" then s.rate = (s.rate or 0) * v
                    else s[k] = (s[k] or 0) + v end
                end
            end
        end
    end
    if s.range then s.range = s.range * RANGE_BONUS end    -- every tower sees 10% further
    -- the Village's upper tiers widen its reach
    if s.auraGrow then s.auraR = s.auraR + s.auraGrow end
    -- the Spectre: a stream of shots, the ring of darts gone (whatever Wingbeat added)
    if s.noRing then s.radial = nil end
    return s
end

-- Every tower's stats, with the support towers' auras on the towers around
-- them: the best of each aura in reach counts, they do not stack. A tower's
-- second weapons (`extras`) become hidden sub-towers that share its place.
local CALL_RATE, CALL_PIERCE = 2, 2   -- Avenging Wrath, while it lasts

function Game:Restat()
    local towers = self.towers
    for _, t in ipairs(towers) do
        t.s = Game.Stats(t.def, t.a, t.b)
        -- the Temple grows with what was sacrificed to it
        if t.s.temple and t.sac then
            local sac, s = t.sac, t.s
            s.dmg = s.dmg + floor(sac / 6000)
            s.pierce = s.pierce + floor(sac / 2500)
            s.rate = s.rate * (1 + min(1, sac / 30000))
            s.range = s.range + min(60, sac / 400)
        end
    end
    for _, t in ipairs(towers) do
        local s = t.s
        local rate, range, dmg, pierce, cash = 1, 1, 0, 0, 1
        local detect, armor, all, call = false, false, false, false
        for _, src in ipairs(towers) do
            local a = src.s
            if src ~= t and a.auraR and (src.x - t.x) ^ 2 + (src.y - t.y) ^ 2 <= a.auraR * a.auraR then
                rate = max(rate, a.auraRate or 1)
                range = max(range, a.auraRange or 1)
                dmg = max(dmg, a.auraDmg or 0)
                pierce = max(pierce, a.auraPierce or 0)
                cash = max(cash, a.auraCash or 1)
                detect = detect or a.auraDetect or false
                armor = armor or a.auraArmor or false
                all = all or a.auraAll or false
                call = call or (a.auto and a.auto.kind == "call" and (src.autoUntil or 0) > self.t) or false
            end
        end
        t.cashMul = cash
        if s.rate then
            if call then rate, pierce = rate * CALL_RATE, pierce + floor(s.pierce * (CALL_PIERCE - 1)) end
            -- a damage aura only adds to towers that do damage (not ice or roots)
            if s.dmg <= 0 then dmg = 0 end
            s.rate, s.range, s.dmg = s.rate * rate, s.range * range, s.dmg + dmg
            s.pierce = s.pierce + pierce
            if detect then s.detect = true end
            if armor then s.pierceArmor = true end
            if all then s.popAll = true end
            t.buffed = rate > 1 or range > 1 or dmg > 0 or pierce > 0 or detect or armor or all or cash > 1
            -- which buffs, for the badges on the tower
            t.buffs = { rate = rate > 1, range = range > 1, dmg = dmg > 0 or pierce > 0, detect = detect, armor = armor or all }
        else
            t.buffed = nil
        end
        -- Pyroblast and the Spectre's bombs: the same shot with a bigger warhead
        if s.pyro then
            local p = {}
            for k, v in pairs(s) do p[k] = v end
            p.dmg, p.bossMul = s.dmg + s.pyroDmg, s.pyroMul
            p.splash = s.splash + (s.pyroSplash or Game.PYRO_SPLASH)
            if s.pyroType then p.dtype = s.pyroType end
            p.pierce = 1
            p.style, p.speed = nil, nil
            t.pyroS = p
        else
            t.pyroS = nil
        end
        -- second weapons
        t.subList = nil
        if s.extras then
            t.subs = t.subs or {}
            t.subList = {}
            for _, ex in ipairs(s.extras) do
                local sub = t.subs[ex.id]
                if not sub then
                    sub = { id = t.id, key = t.key, def = t.def, parent = t, extra = ex.id, cd = 0, pops = 0, a = 0, b = 0 }
                    t.subs[ex.id] = sub
                end
                sub.x, sub.y, sub.a, sub.b = t.x, t.y, t.a, t.b
                local es = {}
                for k, v in pairs(ex) do es[k] = v end
                es.dmg, es.pierce, es.splash = ex.dmg or 1, ex.pierce or 1, ex.splash or 0
                if ex.range then es.range = ex.range * RANGE_BONUS * range else es.range = s.range end
                es.rate = (ex.rate or s.rate or 1) * (ex.rate and rate or 1)
                if es.dmg > 0 then es.dmg = es.dmg + dmg end
                es.detect = ex.detect or s.detect
                es.popAll = s.popAll
                es.pierce = es.pierce + pierce
                if ex.fly == "inherit" then es.fly, es.flySpeed, es.wing = s.fly, s.flySpeed, s.wing end
                sub.mode = es.fly and (LOOPS_KNOWN[t.mode] and t.mode or "large") or t.mode
                sub.s = es
                t.subList[#t.subList + 1] = sub
            end
        end
    end
end

------------------------------------------------------------------------
-- Setup
------------------------------------------------------------------------
-- opts: map (key), difficulty (key), unlocked = { [towerKey] = true },
-- t3 = { [towerKey] = true }
function Game.New(opts)
    local g = setmetatable({}, Game)
    g.onEvent = function() end
    g:Start(opts)
    return g
end

function Game:Start(opts)
    self.map = HL.MAP_BY_KEY[opts.map] or HL.MAPS[1]
    self.diff = HL.DIFF_BY_KEY[opts.difficulty] or HL.DIFFICULTIES[1]
    self.lanes = Game.Lanes(self.map)
    -- trees, rocks and haystacks block a tower's sight; water and lava only
    -- stop building, and can be seen across
    self.blockers = {}
    for _, d in ipairs(self.map.decor or {}) do self.blockers[#self.blockers + 1] = { d[1], d[2], d[3] * 0.8 } end
    self.unlocked = opts.unlocked or {}
    self.t3 = opts.t3 or {}
    self.gold, self.lives = self.diff.gold, self.diff.lives
    -- a flat pace added to every gem and elite on Medium and Hard
    self.speedAdd = (self.diff.speedAdd or 0) * Game.DIST_UNIT
    self.wave, self.cleared, self.score, self.pops = 0, 0, 0, 0
    self.t, self.stepDebt = 0, 0
    self.enemies, self.towers, self.spawns, self.shots, self.caltrops = {}, {}, {}, {}, {}
    self.pending = {}             -- [wave] = spawns still to come
    self.awaiting = {}            -- [wave] = true once all spawned, until its last creature is gone
    self.delayed = {}
    self.sabotageT = nil          -- Crippling Poison: every gem slowed until then
    self.freeplay, self.won = false, nil
    self.flawless = true          -- no life lost yet: a medal needs a flawless win
    self.nextLane, self.nextId = 1, 0
    self.state = "BUILD"
end

function Game:Emit(name, data) self.onEvent(name, data) end

-- The events that come by the hundred a second (pops, splashes, glancing
-- blows) each reuse one table: whoever listens reads it there and then and
-- keeps nothing, so a crowded road makes no garbage for them.
local EV = setmetatable({}, { __index = function(t, k) local v = {}; t[k] = v; return v end })

-- What a Village takes off what is built or upgraded within its reach.
function Game:Discount(x, y)
    local best = 0
    for _, v in ipairs(self.towers) do
        local d = v.s and v.s.discount
        if d and d > best and (v.x - x) ^ 2 + (v.y - y) ^ 2 <= v.s.auraR ^ 2 then best = d end
    end
    return best
end

-- Where a Village's discount applies: the Village itself (nil, nil with none).
function Game:BestDiscountSpot()
    local best, bx, by = 0
    for _, v in ipairs(self.towers) do
        local d = v.s and v.s.discount
        if d and d > best then best, bx, by = d, v.x, v.y end
    end
    return bx, by
end

function Game:Price(cost, x, y)
    local off = x and self:Discount(x, y) or 0
    return floor(cost * self.diff.price * (1 - off) / 5 + 0.5) * 5
end
function Game:TowerCost(def, x, y) return self:Price(def.cost, x, y) end
function Game:UpgradeCost(def, path, tier, t) return self:Price(def.paths[path][tier].cost, t and t.x, t and t.y) end

------------------------------------------------------------------------
-- Placing, upgrading, selling
------------------------------------------------------------------------
-- Why (x, y) is no place for a tower, or nil when it is fine.
-- slack (pixels) loosens every test: a saved run's towers were placed at
-- fractional spots and may come back a pixel off, which must not refuse them
function Game:PlaceProblem(x, y, key, slack)
    slack = slack or 0
    local R = Game.TOWER_R - slack
    local def = key and TOWER_BY_KEY[key]
    local ship = def and def.base.water
    if x < R or y < R or x > Game.W - R or y > Game.H - R then return "edge" end
    local clear = (Game.PATH_R + R) ^ 2
    for _, lane in ipairs(self.lanes) do
        for _, s in ipairs(lane.segs) do
            if segDist2(s, x, y) < clear then return "road" end
        end
    end
    if ship then
        -- a ship sails only on water (not lava), well inside the shore
        local afloat = false
        for _, w in ipairs(self.map.water or {}) do
            if not self.map.lava and (w[1] - x) ^ 2 + (w[2] - y) ^ 2 <= max(4, w[3] - R * 0.6) ^ 2 then afloat = true end
        end
        if not afloat then return "land" end
    else
        for _, w in ipairs(self.map.water or {}) do
            if (w[1] - x) ^ 2 + (w[2] - y) ^ 2 < (w[3] + R * 0.5) ^ 2 then return "water" end
        end
    end
    for _, d in ipairs(self.map.decor or {}) do
        if (d[1] - x) ^ 2 + (d[2] - y) ^ 2 < (d[3] * 0.8 + R) ^ 2 then return "tree" end
    end
    local gap = (Game.TOWER_R * 2 + 2 - slack) ^ 2
    for _, t in ipairs(self.towers) do
        if (t.x - x) ^ 2 + (t.y - y) ^ 2 < gap then return "tower" end
    end
end


function Game:Place(key, x, y)
    local def = TOWER_BY_KEY[key]
    if not def or not self.unlocked[key] or self.state == "OVER" or self.state == "PAUSED" then return end
    local cost = self:TowerCost(def, x, y)
    if self.gold < cost or self:PlaceProblem(x, y, key) then return end
    self.gold = self.gold - cost
    self.nextId = self.nextId + 1
    local t = { id = self.nextId, key = key, def = def, x = x, y = y, a = 0, b = 0, mode = def.base.fly and "large" or "first",
        spent = cost, cd = 0, pops = 0 }
    self.towers[#self.towers + 1] = t
    self:Restat()
    if t.s.zone then self:BestZone(t) end       -- a first aim; the owner can choose better
    self:NoteUndo({ kind = "place", tower = t, cost = cost })
    self:Emit("place", { tower = t })
    return t
end

-- Can `t` take the next tier on `path`? Returns cost or nil, and why not.
function Game:UpgradeInfo(t, path)
    local tier = (path == 1 and t.a or t.b) + 1
    local other = path == 1 and t.b or t.a
    if tier > 4 then return nil, "max" end
    -- one path may go to the top; the other stops at the second tier
    if tier >= 3 and other >= 3 then return nil, "locked" end
    if tier >= 3 and not self.t3[t.key] then return nil, "xp" end
    return self:UpgradeCost(t.def, path, tier, t), nil, tier
end

-- The Temple: towers within its reach are sacrificed (the
-- sum of what they cost goes into the Temple, remembered as t.sac).
Game.TEMPLE_REACH = 110
function Game:TempleVictims(t)
    local out = {}
    for _, o in ipairs(self.towers) do
        if o ~= t and (o.x - t.x) ^ 2 + (o.y - t.y) ^ 2 <= Game.TEMPLE_REACH ^ 2 then out[#out + 1] = o end
    end
    return out
end

function Game:Upgrade(t, path)
    if self.state == "OVER" or self.state == "PAUSED" then return end
    local cost, why, tier = self:UpgradeInfo(t, path)
    if not cost or self.gold < cost then return nil, why or "gold" end
    self.gold = self.gold - cost
    t.spent = t.spent + cost
    if path == 1 then t.a = tier else t.b = tier end
    local up = t.def.paths[path][tier]
    local sacrificed
    if up.temple then
        -- no taking this one back
        sacrificed = self:TempleVictims(t)
        local value = 0
        for _, o in ipairs(sacrificed) do
            value = value + o.spent
            for i, other in ipairs(self.towers) do
                if other == o then table.remove(self.towers, i); break end
            end
            self:Emit("sell", { tower = o, value = 0 })
        end
        t.sac = (t.sac or 0) + value
        self.undo = nil
    end
    self:Restat()
    if not sacrificed then self:NoteUndo({ kind = "upgrade", tower = t, path = path, cost = cost }) end
    self:Emit("upgrade", { tower = t, path = path, tier = tier })
    return true
end

function Game:SellValue(t) return floor(t.spent * HL.SELL) end

function Game:Sell(t)
    if self.state == "OVER" or self.state == "PAUSED" then return end
    for i, other in ipairs(self.towers) do
        if other == t then
            table.remove(self.towers, i)
            self:Restat()
            local value = self:SellValue(t)
            self.gold = self.gold + value
            self:NoteUndo({ kind = "sell", tower = t, value = value, index = i })
            self:Emit("sell", { tower = t, value = value })
            return value
        end
    end
end

-- Undo: the last placing, upgrade or sale can be taken back once, before
-- the next wave and within a few seconds of play -- but never a refund for a
-- tower that has done anything since: struck, shot, dropped a totem, stunned
-- or quickened. A tower that helps without fighting (an aura, gold, lives)
-- can only be taken back before the clock has moved at all.
function Game:NoteUndo(u)
    u.t, u.wave = self.t, self.wave
    self.undo = u
end

function Game:CanUndo()
    local u = self.undo
    if not u or self.state == "OVER" or self.state == "PAUSED" then return false end
    if u.wave ~= self.wave or self.t - u.t > Game.UNDO_TIME then return false end
    if u.kind == "sell" and self.gold < u.value then return false end
    if u.kind ~= "sell" and self.t > u.t then
        local t = u.tower
        local s = t.s or {}
        if (t.lastAct or -1) > u.t then return false end
        if s.auraR or s.income or s.farm or s.lives then return false end
    end
    return true
end

function Game:Undo()
    if not self:CanUndo() then return end
    local u = self.undo
    self.undo = nil
    local t = u.tower
    if u.kind == "place" then
        for i, other in ipairs(self.towers) do
            if other == t then table.remove(self.towers, i); break end
        end
        self.gold = self.gold + u.cost
    elseif u.kind == "upgrade" then
        if u.path == 1 then t.a = t.a - 1 else t.b = t.b - 1 end
        t.spent = t.spent - u.cost
        self.gold = self.gold + u.cost
    elseif u.kind == "sell" then
        self.gold = self.gold - u.value
        table.insert(self.towers, min(u.index, #self.towers + 1), t)
    end
    self:Restat()
    self:Emit("undo", { kind = u.kind, tower = t })
    return true
end

------------------------------------------------------------------------
-- Caltrops: spikes bought for the road, CALTROP_POPS a pile. A creature that
-- treads on a pile is held there while the spikes crack its layers one by one,
-- stealthed or not, until it is gone or the pile is spent; what it splits into
-- walks on into the pile too. Piles laid on the same spot stack. Thorium walks
-- over unharmed, and the pile lasts until the wave it was laid for is paid.
------------------------------------------------------------------------
Game.CALTROP_COST = 30
Game.CALTROP_POPS = 10
Game.CALTROP_R = 12             -- how near a creature's step passes to tread on a pile
Game.CALTROP_STACK = 16         -- a pile laid this near another joins it
Game.CALTROP_CHEW = 0.07        -- seconds a held creature takes to lose each spike's layer
local CALTROP = { dtype = "sharp", dmg = 1, splash = 0, pierce = 1 }

function Game:CaltropCost() return self:Price(Game.CALTROP_COST) end

-- The road under (x, y): its lane, the distance along it and the point on
-- its middle line, or nil when (x, y) is off every road.
function Game:RoadSpot(x, y)
    local best, bl, bd, bx, by
    for li, lane in ipairs(self.lanes) do
        for _, s in ipairs(lane.segs) do
            local t = (x - s.x) * s.ux + (y - s.y) * s.uy
            if t < 0 then t = 0 elseif t > s.len then t = s.len end
            local cx, cy = s.x + s.ux * t, s.y + s.uy * t
            local d2 = (x - cx) ^ 2 + (y - cy) ^ 2
            if d2 <= Game.PATH_R ^ 2 and (not best or d2 < best) then
                best, bl, bd, bx, by = d2, li, s.at + t, cx, cy
            end
        end
    end
    return bl, bd, bx, by
end

function Game:CanBuyCaltrops()
    return self.gold >= self:CaltropCost()
end

function Game:PlaceCaltrops(x, y)
    if self.state == "OVER" or self.state == "PAUSED" or self.state == "WON" then return end
    local cost = self:CaltropCost()
    if self.gold < cost then return nil, "gold" end
    local lane, d, cx, cy = self:RoadSpot(x, y)
    if not lane then return nil, "road" end
    self.gold = self.gold - cost
    -- laid between waves, it waits for the next; during one, it serves the latest sent
    local wave = self.state == "WAVE" and self.wave or self.wave + 1
    -- scattered on a pile already there, the spikes join it
    for _, p in ipairs(self.caltrops) do
        if p.lane == lane and math.abs(p.d - d) <= Game.CALTROP_STACK and p.left > 0 then
            p.left = p.left + Game.CALTROP_POPS
            p.wave = max(p.wave, wave)
            self:Emit("caltrops", { pile = p, stacked = true })
            return p
        end
    end
    self.nextId = self.nextId + 1
    local p = { id = self.nextId, lane = lane, d = d, x = cx, y = cy, left = Game.CALTROP_POPS,
        wave = wave, hit = {} }
    self.caltrops[#self.caltrops + 1] = p
    self:Emit("caltrops", { pile = p })
    return p
end

-- Squared distance from (px, py) to the step a creature took this tick.
local function stepDist2(e, px, py)
    local ax, ay = e.ox or e.x, e.oy or e.y
    local dx, dy = e.x - ax, e.y - ay
    local len2 = dx * dx + dy * dy
    local t = len2 > 0 and ((px - ax) * dx + (py - ay) * dy) / len2 or 0
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    return (px - ax - dx * t) ^ 2 + (py - ay - dy * t) ^ 2
end

function Game:TreadCaltrops()
    local piles = self.caltrops
    if #piles == 0 then return end
    local r2 = Game.CALTROP_R ^ 2
    local now, chew = self.t, Game.CALTROP_CHEW
    local enemies = self.enemies
    for i = #piles, 1, -1 do
        local p = piles[i]
        local px, py, passed = p.x, p.y, p.hit
        for j = 1, #enemies do
            local e = enemies[j]
            if p.left <= 0 then break end
            if not e.dead and e.pile ~= p and not passed[e] and (e.x - px) ^ 2 + (e.y - py) ^ 2 < 900
                and stepDist2(e, px, py) <= r2 then
                if e.armored then
                    -- thorium: the spikes can't bite, and it walks on over them
                    passed[e] = true
                    local ev = EV.blocked
                    ev.x, ev.y, ev.why = e.x, e.y, "armor"
                    self:Emit("blocked", ev)
                elseif e.boss and BOSSES[e.boss].immovable then
                    -- nothing holds it: the whole pile goes into it at once
                    passed[e] = true
                    if self:Hit(e, p.left, CALTROP) then p.left = 0 end
                elseif not e.pile then
                    -- caught: held on the pile until it is gone or the pile is
                    e.pile, e.chewAcc = p, chew
                end
            end
            -- a held creature loses a layer to a spike every CALTROP_CHEW seconds
            -- (frozen solid, the spikes wait for it to thaw)
            if e.pile == p and not e.dead and p.left > 0 then
                e.chewAcc = e.chewAcc + Game.STEP
                if e.chewAcc >= chew then
                    e.chewAcc = e.chewAcc - chew
                    if e.armored then
                        passed[e], e.pile = true, nil
                    elseif self:Hit(e, 1, CALTROP) then
                        p.left = p.left - 1
                    end
                end
            end
        end
        if p.left <= 0 then
            table.remove(piles, i)
            self:Emit("caltropsGone", { pile = p })
        end
    end
end

-- The piles laid for wave `w` or before are swept off the road, letting go
-- of whatever they held.
function Game:SweepCaltrops(w)
    local piles = self.caltrops
    for i = #piles, 1, -1 do
        if not w or piles[i].wave <= w then
            piles[i].left = 0
            table.remove(piles, i)
        end
    end
end

local MODES = { "first", "last", "strong", "close", "armor" }
Game.MODES = MODES

-- Can a tower with stats `s` hurt an armoured creature?
function Game.HitsArmor(s)
    return s.pierceArmor or s.popAll or not (s.dtype == "sharp" or s.noArmor)
end

-- Does a tower with stats `s` reach past trees and rocks? Lobbed bombs arc
-- over them, and a nova or a fan of knives strikes all round the tower itself.
function Game.SeesOver(s)
    return s.flight == "lob" or s.style == "bomb" or s.nova or s.fan or s.fly or false
end

-- The next aim: "armor" only for towers that can break armour.
function Game:CycleMode(t)
    local flies = t.s.fly
    if not flies and t.subList then
        for _, sub in ipairs(t.subList) do if sub.s.fly then flies = true end end
    end
    if flies then
        local at = 0
        for i, m in ipairs(Game.LOOPS) do if m == t.mode then at = i end end
        t.mode = Game.LOOPS[at % #Game.LOOPS + 1]
        if t.subList then
            for _, sub in ipairs(t.subList) do sub.mode = t.mode end
        end
        return t.mode
    end
    local at = 0
    for i, m in ipairs(MODES) do if m == t.mode then at = i end end
    for k = 1, #MODES do
        local m = MODES[(at + k - 1) % #MODES + 1]
        if m ~= "armor" or Game.HitsArmor(t.s) then t.mode = m; return m end
    end
end

------------------------------------------------------------------------
-- Waves
------------------------------------------------------------------------
-- The groups of wave `w`: the designed 40, then freeplay by formula.
function Game.WaveGroups(w)
    local designed = HL.WAVES[w]
    if designed then return designed, 1 end
    local over = w - HL.WIN_WAVE
    local hpMul = 1 + over * 0.05
    local traits = ({ "a", "s", "r", "as", "ar", "sr", "asr", "ae" })[over % 8 + 1]
    -- every third wave from the fifth past the designed ones, its geodes are fortified
    local fort = over >= 5 and over % 3 == 0 and "f" or nil
    local groups = {
        { layer = 11, n = 4 + floor(over / 2), gap = max(0.8, 1.6 - over * 0.02), at = 0, traits = fort },
        -- (never armoured: an onyx's own immunities are enough)
        { layer = 8, n = 6 + floor(over / 3), gap = max(0.4, 1.0 - over * 0.01), at = 4, traits = traits:gsub("a", "") },
        { layer = 5, n = 16 + over, gap = 0.25, at = 2, traits = "s" },
    }
    -- past the designed waves, every other wave's elites are fortified (Hard's 42 and 44 among them)
    local eliteFort = over % 2 == 0 and "f" or nil
    local function elite(key, n, at, mul)
        groups[#groups + 1] = { boss = key, n = n, gap = 2.5, at = at, hpMul = mul, traits = eliteFort }
    end
    -- the weight of a late wave is in its elites:
    -- Infernals every wave, Whelps every fifth, Drakes and then Dragons
    elite("ogrelord", 1 + floor(over / 4), 6, 1 + over * 0.06)
    if w % 5 == 0 then elite("whelp", 1 + floor(over / 12), 9, 1 + over * 0.08) end
    if over >= 10 and w % 10 == 0 then elite("drake", 1 + floor((over - 10) / 20), 12, 1 + over * 0.04) end
    if over >= 25 and w % 10 == 5 then elite("dragon", 1 + floor((over - 25) / 30), 14, 1 + over * 0.03) end
    -- Steamtanks every third wave past the designed ones (Hard's 42 and 45)
    if w % 3 == 0 then
        elite("steamtank", 1 + floor(over / 15), 8, 1 + over * 0.04)
        groups[#groups].traits = nil        -- never fortified: stealth and armour are enough
    end
    -- and every twentieth wave from the eightieth, Onyxia herself
    if over >= 40 and w % 20 == 0 then elite("onyxia", 1, 16, 1 + (over - 40) * 0.02) end
    return groups, hpMul
end

-- A group's traits as they will show on the road: its own, an elite kind's
-- (the Steamtank's stealth and armour) and thorium's armour.
function Game.GroupTraits(grp)
    local t = grp.traits or ""
    if grp.boss and BOSSES[grp.boss] and BOSSES[grp.boss].traits then t = t .. BOSSES[grp.boss].traits end
    if grp.layer and LAYERS[grp.layer] and LAYERS[grp.layer].lead and not t:find("a", 1, true) then t = t .. "a" end
    return t
end

-- What a cracked layer pays, round `w` in: half from round 51, a fifth from
-- 61, a tenth from 86, and next to nothing from 101.
function Game:PopValue(w)
    if w <= 50 then return 1 end
    if w <= 60 then return 0.5 end
    if w <= 85 then return 0.2 end
    if w <= 100 then return 0.1 end
    return 0.02
end

-- The wave that wins the run on this difficulty.
function Game:WinWave() return self.diff.waves or HL.WIN_WAVE end

-- At most MAX_OUT waves on the road at once, in a run or in freeplay: sending
-- early stops there until the road clears.
Game.MAX_OUT = 5

function Game:CanSendWave()
    if self.state == "OVER" or self.state == "PAUSED" or self.state == "WON" then return false end
    if self.wave - self.cleared >= Game.MAX_OUT then return false end
    return self.freeplay or self.wave < self:WinWave()
end

-- the spawn list runs latest first, so the next to come is always the last
local function latestFirst(x, y) return x.at > y.at end

function Game:SendWave()
    if not self:CanSendWave() then return false end
    local early = self.state == "WAVE"
    self.wave = self.wave + 1
    local w = self.wave
    local groups, hpMul = Game.WaveGroups(w)
    local speed = 1 + max(0, w - HL.WIN_WAVE) * 0.01
    self.popValue = self:PopValue(w)
    local count = 0
    for _, grp in ipairs(groups) do
        local n, gap = grp.n, grp.gap
        for i = 1, n do
            self.spawns[#self.spawns + 1] = {
                at = self.t + grp.at + (i - 1) * gap + (grp.bunch and floor((i - 1) / grp.bunch) * grp.pause or 0), wave = w,
                layer = grp.layer, boss = grp.boss, traits = grp.traits,
                hpMul = (grp.hpMul or 1) * (grp.boss and 1 or hpMul), speed = speed, childLayer = grp.childLayer,
            }
            count = count + 1
        end
    end
    -- latest first: the next to come is always the last, taken off for nothing
    table.sort(self.spawns, latestFirst)
    self.spawnsSorted = self.spawns
    self.pending[w] = count
    self.state = "WAVE"
    self:Emit("waveStart", { wave = w, early = early })
    return true
end

-- Put `e` where its distance along the road says, walking the segments
-- from `e.seg` (from the start, after being thrown back).
local function relocate(self, e)
    local segs = self.lanes[e.lane].segs
    local s = segs[e.seg] or segs[1]
    if e.d < s.at then e.seg = 1; s = segs[1] end
    while e.d > s.at + s.len and segs[e.seg + 1] do e.seg = e.seg + 1; s = segs[e.seg] end
    local along = e.d - s.at
    e.x, e.y = s.x + s.ux * along, s.y + s.uy * along
end

local GLUE_DOT = { dtype = "glue", dmg = 1, splash = 0, pierce = 1 }
-- burning flames: fire, which a Shadowgem doesn't shrug off
local BURN = { dtype = "fire", dmg = 1, splash = 0, pierce = 1 }
Game.BURN_TICK = 2

local function newEnemy(self, lane, layer, bossKey, traits, d, seg, hpMul, speed)
    self.nextId = self.nextId + 1
    local e = { id = self.nextId, lane = lane, d = d or 0, seg = seg or 1, layer = layer, boss = bossKey,
        speedMul = speed or 1, regrowT = Game.REGROW_TIME, slowT = 0, slowF = 1, freezeT = 0, born = self.t,
        wave = self.spawnWave, x = 0, y = 0, gi = 0, touch = 0 }
    if bossKey then
        e.maxHp = floor(BOSSES[bossKey].hp * (hpMul or 1))
        e.hp = e.maxHp
    elseif LAYERS[layer].shell then
        e.maxShell = floor(LAYERS[layer].shell * (hpMul or 1))
        e.shell = e.maxShell
    end
    if bossKey and BOSSES[bossKey].traits then traits = (traits or "") .. BOSSES[bossKey].traits end
    if layer and LAYERS[layer].lead then e.armored = true end
    if traits then
        e.armored = e.armored or traits:find("a", 1, true) and true or nil
        e.stealth = traits:find("s", 1, true) and true or nil
        if traits:find("r", 1, true) then e.regrow = true end
        -- fortified: armour soaks Game.PLATE more hits, a shell or an elite's
        -- hit points are doubled
        if traits:find("f", 1, true) then
            e.fortified = true
            if e.armored then e.plate = Game.PLATE end
            if e.maxHp then e.maxHp = e.maxHp * 2; e.hp = e.maxHp end
            if e.maxShell then e.maxShell = e.maxShell * 2; e.shell = e.maxShell end
        end
    end
    relocate(self, e)
    self.enemies[#self.enemies + 1] = e
    if self.gridLive then self:GridAdd(e, #self.enemies) end
    return e
end

-- A grid of the creatures, built as the shots move (nothing walks then), so a
-- straight shot only looks at the few cells its step crosses instead of the
-- whole road. Each creature keeps its place in the list (e.gi): what a shot
-- strikes first is still decided in list order.
local CELL = 40
local GCOLS, GROWS = floor(Game.W / CELL) + 1, floor(Game.H / CELL) + 1
local function cellOf(x, y)
    local cx, cy = floor(x / CELL), floor(y / CELL)
    if cx < 0 then cx = 0 elseif cx >= GCOLS then cx = GCOLS - 1 end
    if cy < 0 then cy = 0 elseif cy >= GROWS then cy = GROWS - 1 end
    return cx, cy
end

function Game:GridAdd(e, gi)
    local cx, cy = cellOf(e.x, e.y)
    local k = cy * GCOLS + cx + 1
    local n = self.gridN[k] + 1
    self.gridN[k], self.grid[k][n] = n, e
    e.gi = gi
end

-- self.grid[k]: the creatures in cell k, in list order; self.gridN[k]: how many.
function Game:BuildGrid()
    local grid, gridN = self.grid, self.gridN
    if not grid then
        grid, gridN = {}, {}
        for k = 1, GCOLS * GROWS do grid[k], gridN[k] = {}, 0 end
        self.grid, self.gridN = grid, gridN
    end
    for k = 1, #grid do
        local n = gridN[k]
        if n > 0 then
            local c = grid[k]
            for j = n, 1, -1 do c[j] = nil end
            gridN[k] = 0
        end
    end
    local enemies = self.enemies
    for i = 1, #enemies do
        local e = enemies[i]
        if not e.dead then
            local cx, cy = floor(e.x / CELL), floor(e.y / CELL)
            if cx < 0 then cx = 0 elseif cx >= GCOLS then cx = GCOLS - 1 end
            if cy < 0 then cy = 0 elseif cy >= GROWS then cy = GROWS - 1 end
            local k = cy * GCOLS + cx + 1
            local n = gridN[k] + 1
            gridN[k], grid[k][n] = n, e
            e.gi = i
        end
    end
end

function Game:SpawnDue()
    local spawns = self.spawns
    -- a list handed in from outside (a saved run, a test) is put in order once
    if self.spawnsSorted ~= spawns then
        table.sort(spawns, latestFirst)
        self.spawnsSorted = spawns
    end
    local n = #spawns
    while n > 0 and spawns[n].at <= self.t and #self.enemies < Game.MAX_ENEMIES do
        local sp = spawns[n]
        spawns[n] = nil
        n = n - 1
        local lane = self.nextLane
        self.nextLane = self.nextLane % #self.lanes + 1
        self.spawnWave = sp.wave
        local e = newEnemy(self, lane, sp.layer, sp.boss, sp.traits, 0, 1, sp.hpMul, sp.speed)
        e.childLayer = sp.childLayer
        local left = (self.pending[sp.wave] or 1) - 1
        self.pending[sp.wave] = left
        if left == 0 then self:WaveSpawned(sp.wave) end
    end
end

-- Every creature of wave `w` is on the road; the pay waits for the last of them to go.
function Game:WaveSpawned(w)
    self.pending[w] = nil
    self.awaiting = self.awaiting or {}
    self.awaiting[w] = true
end

-- The last creature of wave `w` is gone: the wave's pay comes now.
function Game:WavePay(w)
    -- end-of-round pay: 100 gold after round 1, one more each round
    local bonus = 99 + w
    self.gold = self.gold + bonus
    local income, lives = 0, 0
    for _, t in ipairs(self.towers) do
        local s = t.s
        income = income + (s.income or 0)
        lives = lives + (s.lives or 0)
    end
    self.gold = self.gold + income
    self.lives = self.lives + lives
    self:SweepCaltrops(w)
    self:Emit("waveEnd", { wave = w, bonus = bonus, income = income, lives = lives })
end

------------------------------------------------------------------------
-- Damage
------------------------------------------------------------------------
-- A layer popped pays a coin -- less of one once the crowds have grown, so a
-- bigger wave is harder without paying out more
local function popGold(self, mul)
    self.goldAcc = (self.goldAcc or 0) + (self.popValue or 1) * (mul or 1)
    if self.goldAcc >= 1 then
        local whole = floor(self.goldAcc)
        self.gold, self.goldAcc = self.gold + whole, self.goldAcc - whole
    end
    self.pops = self.pops + 1
    self.score = self.score + self.diff.score
end

-- Glue: `e` is slowed for s.slowTime seconds. Without Glue Soak the glue
-- is lost with the layer it was on; the solvent upgrades eat layers while
-- it lasts (glueDot layers a second).
function Game:Glue(e, s, tower)
    e.glueT = self.t + (s.slowTime or 11.4)
    e.glueF = s.slow or 0.5
    e.soak = s.soak or nil
    e.glueDotRate = s.glueDot
    e.glueAcc = e.glueAcc or 0
    e.glueTower = tower
end

-- A few short flying fragments from (x, y): Ice Shards, Frag Bombs. `skip`
-- is the creature they come from, which they pass by. `shatter`: ice, which
-- frozen gems don't stop.
Game.SHARD_RANGE = 42
function Game:Shards(tower, x, y, n, skip, pierce, shatter)
    for k = 0, n - 1 do
        local a = k * 2 * math.pi / n + math.random() * 0.4
        local ux, uy = math.cos(a), math.sin(a)
        local sh = { tower = tower, straight = true, x = x, y = y, ux = ux, uy = uy, tx = x + ux * 1000, ty = y + uy * 1000,
            left = Game.SHARD_RANGE, pierce = pierce or 1, hit = {}, speed = 500, style = "knife", fragment = true,
            power = 0, path = 1, key = tower.key, shatter = shatter or nil }
        if skip then sh.hit[skip] = true end
        self.shots[#self.shots + 1] = sh
    end
end

-- `dmg` layers off `e`, from a tower with stats `s`. Returns true when it hit.
function Game:Hit(e, dmg, s, tower)
    if e.dead then return false end
    local now = self.t
    local owner = tower and (tower.parent or tower)
    if tower then tower.lastAct = now; if owner then owner.lastAct = now end end
    if e.armored and not Game.HitsArmor(s) then
        local ev = EV.blocked
        ev.x, ev.y, ev.why = e.x, e.y, "armor"
        self:Emit("blocked", ev)
        return false
    end
    -- frozen solid: arrows, blades and plain bullets glance off
    if e.freezeT > now and Game.FrozenStops(s) then
        local ev = EV.blocked
        ev.x, ev.y, ev.why = e.x, e.y, "frozen"
        self:Emit("blocked", ev)
        return false
    end
    -- what a layer is immune to (a Shadowgem: explosions; a Diamond: frost)
    if Game.Immune(e, s) then
        local ev = EV.blocked
        ev.x, ev.y, ev.why = e.x, e.y, "darkiron"
        self:Emit("blocked", ev)
        return false
    end
    -- whatever this one leaves behind belongs to the same wave
    self.spawnWave = e.wave
    -- Heavy Rounds and the like: more against the big ones; Juggernaut: a
    -- Geode (ceramic) is crushed
    if not e.boss then
        if s.heavy and e.layer >= Game.HEAVY_FROM then dmg = dmg + s.heavy end
        if s.crush and e.layer == HL.HEAVY_LAYER then dmg = dmg + s.crush end
    end
    -- Signal Flare: stealth gone for good
    if s.reveal and e.stealth then
        e.stealth = nil
        local ev = EV.reveal
        ev.x, ev.y = e.x, e.y
        self:Emit("reveal", ev)
    end
    local immovable = e.boss and BOSSES[e.boss].immovable
    if s.glue then self:Glue(e, s, owner) end
    -- Distraction: sent back the way it came a moment
    if s.distract and not e.boss and math.random() < s.distract then e.reverseT = now + 1.5 end
    -- a stun (an impact blast, a flash bomb), then proof against it for a while;
    -- `shockSmall` stuns gems only, never an elite
    if s.shock and not immovable and not (s.shockSmall and e.boss) and (e.shockImmune or 0) <= now then
        local heavy = e.boss or (e.layer and e.layer >= HL.HEAVY_LAYER)
        local len = s.shock * (heavy and 0.4 or 1)
        e.stunT = max(e.stunT or 0, now + len)
        e.shockImmune = now + len + Game.SHOCK_IMMUNE
    end
    -- slows: elites and geodes take half of one
    if s.slow and not s.glue and not immovable then
        local heavy = e.boss or (e.layer and e.layer >= HL.HEAVY_LAYER)
        local f = heavy and (1 + s.slow) / 2 or s.slow
        if f <= e.slowF or e.slowT < now then e.slowF = f end
        e.slowT = now + (s.slowTime or 1.5)
    end
    -- Burny Stuff: set alight, a layer burned off every BURN_TICK seconds while it lasts
    if s.burn then
        if not (e.burnT and e.burnT > now) then e.burnAcc, e.burnEvery = 0, nil end
        e.burnT, e.burnTower = max(e.burnT or 0, now + s.burn), owner
    end
    e.regrowT = Game.REGROW_TIME
    if e.boss then
        local hit = dmg * (s.bossMul or 1)
        e.hp = e.hp - hit
        self.score = self.score + hit * self.diff.score
        if owner then owner.pops = owner.pops + hit end
        -- Cripple MOAB: every hit holds it, the bigger the elite the shorter
        if s.cripple and not immovable then
            e.stunT = max(e.stunT or 0, now + s.cripple * (BOSSES[e.boss].hold or 1))
        end
        if e.hp <= 0 then
            e.dead = true
            local def = BOSSES[e.boss]
            -- what it leaves: fortified when it was, and with the traits its
            -- kind gives them (a Steamtank's golems are stealthed)
            local brood = ((e.fortified and "f" or "") .. (def.childTraits or ""))
            if brood == "" then brood = nil end
            for i, key in ipairs(def.brood or {}) do
                newEnemy(self, e.lane, nil, key, brood, max(0, e.d - (i - 1) * 12), e.seg, 1, e.speedMul)
            end
            for i = 1, def.brood and 0 or def.children do
                local d = max(0, e.d - (i - 1) * 12)
                if def.childBoss and not e.childLayer then
                    newEnemy(self, e.lane, nil, def.childBoss, brood, d, e.seg, 1, e.speedMul)
                else
                    newEnemy(self, e.lane, e.childLayer or def.childLayer, nil, brood, d, e.seg, 1, e.speedMul)
                end
            end
            -- the elite itself pays as one layer
            popGold(self, owner and owner.cashMul or 1)
            self:Emit("bossDown", { x = e.x, y = e.y, boss = e.boss })
        end
        return true
    end
    local layer = e.layer
    local popped, shattered = false, false
    local cash = owner and owner.cashMul or 1
    while dmg > 0 and not e.dead do
        -- a fortified creature's armour plate soaks hits before the layer goes
        if e.plate and e.plate > 0 then
            local used = min(dmg, e.plate)
            e.plate = e.plate - used
            dmg = dmg - used
            self.score = self.score + used * self.diff.score * 0.5
            if dmg <= 0 then break end
        end
        -- a shell (the geode's stone) soaks hits until only the last is left
        if e.shell and e.shell > 1 then
            local used = min(dmg, e.shell - 1)
            e.shell = e.shell - used
            dmg = dmg - used
            self.score = self.score + used * self.diff.score * 0.5
            if dmg <= 0 then break end
        end
        e.shell, e.maxShell = nil, nil
        dmg = dmg - 1
        popped = true
        popGold(self, cash)
        if owner then owner.pops = owner.pops + 1 end
        -- Ice Shards: a frozen gem that cracks throws sharp fragments
        if e.freezeT > now and e.shardTower and not shattered then
            shattered = true
            self:Shards(e.shardTower, e.x, e.y, e.shardTower.s.shards or 5, e, 1, true)
        end
        local kids = childrenOf(layer)
        if not kids then
            e.dead = true
        else
            -- a regrower remembers what it cracked from, to grow back into
            local grown = e.regrow and { layer = layer, up = e.grown } or nil
            e.grown = grown
            layer = kids[1]
            if kids[2] then
                for k = 2, #kids do
                    local twin = newEnemy(self, e.lane, kids[k], nil, nil, max(0, e.d - 8 * (k - 1)), e.seg, 1, e.speedMul)
                    twin.stealth, twin.regrow, twin.grown = e.stealth, e.regrow, grown
                    -- the shot that split it has struck its twin too (a gem's
                    -- children are proof against what cracked it)
                    if self.hitSet then self.hitSet[twin] = true end
                    twin.reverseT = e.reverseT
                    -- Glue Soak: the glue goes through every layer, into the splits
                    if e.soak and e.glueT and e.glueT > now then
                        twin.glueT, twin.glueF, twin.soak = e.glueT, e.glueF, true
                        twin.glueDotRate, twin.glueTower, twin.glueAcc = e.glueDotRate, e.glueTower, 0
                    end
                end
            end
        end
        -- what it cracks into is plain, unless it is itself bound in thorium
        e.armored, e.plate, e.fortified = LAYERS[layer].lead or nil, nil, nil
    end
    if layer ~= e.layer or e.dead then
        -- the ice breaks with its layer (Deep Freeze: with the second)
        e.iceLeft = (e.iceLeft or 1) - 1
        if e.iceLeft <= 0 then e.freezeT = 0 end
        if not e.soak then e.glueT = nil end
        -- Permafrost's chill goes with its layer (Deep Freeze: with the second)
        if e.permaF then
            e.permaLeft = (e.permaLeft or 1) - 1
            if e.permaLeft <= 0 then e.permaF = nil end
        end
    end
    e.layer = layer
    -- the freezing tower's own hit freezes what is left; elites and geodes never freeze
    if s.freeze and not e.dead and layer < HL.HEAVY_LAYER and e.freezeT <= now then
        e.freezeT = now + s.freeze
        e.iceLeft = s.iceLayers or 1
        e.viral = s.viral or nil
        e.shardTower = s.shards and owner or nil
        -- Permafrost: once thawed it walks at `perma` pace until the layer pops
        if s.perma then e.permaF, e.permaLeft = s.perma, s.iceLayers or 1 end
    end
    if popped then
        local ev = EV.pop
        ev.x, ev.y, ev.layer, ev.dead, ev.stealth = e.x, e.y, layer, e.dead, e.stealth
        self:Emit("pop", ev)
    end
    return true
end

-- Whirlwind: the Apprentice blows the furthest creatures in reach back down
-- the road; Tempest cracks each once first. Ice and glue are blown off.
-- Elites (Onyxia among them) are never moved.
function Game:Whirlwind(t)
    local s = t.s
    local now = self.t
    local r2 = s.range * s.range
    local picks = {}
    for _, e in ipairs(self.enemies) do
        -- it must see a stealthed one; thorium stops a Wind Shear, but a
        -- Tempest cracks it and blows it back
        if not e.dead and (e.x - t.x) ^ 2 + (e.y - t.y) ^ 2 <= r2 and not e.boss
            and not (e.stealth and not s.detect) and not (e.armored and not s.whirlPop) then
            picks[#picks + 1] = e
        end
    end
    if #picks == 0 then return false end
    table.sort(picks, function(a, b) return a.d > b.d end)
    t.lastAct = now
    for i = 1, min(s.whirlN or 5, #picks) do
        local e = picks[i]
        if s.whirlPop then self:Hit(e, 1, s, t) end
        if not e.dead then
            e.freezeT, e.glueT, e.slowT, e.permaF = 0, nil, 0, nil
            e.d = max(0, e.d - s.whirlBack)
            relocate(self, e)
        end
    end
    self:Emit("cyclone", { x1 = picks[#picks].x, y1 = picks[#picks].y, x = picks[1].x, y = picks[1].y })
    return true
end

------------------------------------------------------------------------
-- Targeting
------------------------------------------------------------------------
-- Does ice stop a tower with stats `s`? Sharp things, and the rifle until Full Metal Jacket.
function Game.FrozenStops(s)
    return not s.popAll and (s.dtype == "sharp" or s.noFrozen) or false
end

-- Is `e` immune to what a tower with stats `s` throws? Impact blasts
-- (popBlack) crack Shadowgems and Onyx, though not an elite's immunity.
function Game.Immune(e, s)
    if s.popAll then return false end
    local immune = (e.boss and BOSSES[e.boss] or LAYERS[e.layer]).immune
    if not (immune and immune[s.dtype]) then return false end
    return not (s.popBlack and s.dtype == "explosive" and not e.boss)
end

-- `anyStealth`: stealth doesn't matter (a mortar shells the ground, not a creature)
function canSee(e, s, now, anyStealth)
    if e.dead or (e.stealth and not s.detect and not anyStealth) then return false end
    if e.armored and not Game.HitsArmor(s) then return false end
    if s.glue and e.boss then return false end        -- glue cannot touch an elite
    if s.popAll then return true end
    if now and e.freezeT > now and Game.FrozenStops(s) then return false end
    return not Game.Immune(e, s)
end

-- Higher is a better target for `mode`.
local function rank(self, e, t, mode)
    local left = self.lanes[e.lane].total - e.d
    if mode == "first" then return -left
    elseif mode == "last" then return left
    elseif mode == "close" then return -((e.x - t.x) ^ 2 + (e.y - t.y) ^ 2)
    end
    -- strong: elites first, then the most layers (armoured before plain),
    -- then the furthest along
    local weight = e.boss and (1000 + e.hp) or (e.layer * 100 + (e.armored and 50 or 0))
    -- armour: the armoured first, strongest of them; then as strong
    if mode == "armor" and e.armored then weight = weight + 1e5 end
    return weight * 10000 - left
end

-- Is the line from (ax, ay) to (bx, by) clear of every obstacle?
function Game:Clear(ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local len2 = dx * dx + dy * dy
    for _, o in ipairs(self.blockers) do
        local ox, oy, r = o[1], o[2], o[3]
        local u = len2 > 0 and ((ox - ax) * dx + (oy - ay) * dy) / len2 or 0
        if u < 0 then u = 0 elseif u > 1 then u = 1 end
        local cx, cy = ax + dx * u - ox, ay + dy * u - oy
        if cx * cx + cy * cy < r * r then return false end
    end
    return true
end

-- The best target in range and in sight, skipping any in `skip`. Only a
-- creature that would beat the best so far has its sightline checked, so
-- obstacles cost almost nothing. Lobbed bombs arc over them.
function Game:Target(t, skip, ox, oy)
    local s = t.s
    local r2 = s.range * s.range
    -- bombs arc over obstacles, and a gryphon flies above them
    local lobbed = Game.SeesOver(s) or #self.blockers == 0
    local tx, ty = ox or t.x, oy or t.y
    local best, bestRank
    local now = self.t
    local enemies = self.enemies
    for i = 1, #enemies do
        local e = enemies[i]
        local dx, dy = e.x - tx, e.y - ty
        if dx * dx + dy * dy <= r2 and canSee(e, s, now) and not (skip and skip[e]) then
            do
                local r = rank(self, e, t, s.fly and "first" or t.mode)    -- a gryphon's mode is its flight path
                -- a Glue Gunner spreads its glue: one already glued comes last
                if s.glue and e.glueT and e.glueT > now then r = r - 1e12 end
                if (not bestRank or r > bestRank) and (lobbed or self:Clear(tx, ty, e.x, e.y)) then
                    best, bestRank = e, r
                end
            end
        end
    end
    return best
end

-- How fast `e` walks the road at time `now`: its layer's (or boss's) speed, slowed by what holds it.
function Game:Pace(e, now)
    local base = e.boss and BOSSES[e.boss].speed or LAYERS[e.layer].speed
    local speed = (Game.BASE_SPEED * base + self.speedAdd) * self.diff.speed * e.speedMul * Game.PACE
    if e.slowT > now then speed = speed * e.slowF end
    if e.glueT and e.glueT > now then speed = speed * e.glueF end
    if e.permaF then speed = speed * e.permaF end
    if self.sabotageT and self.sabotageT > now then speed = speed * self.sabotageF end
    return speed
end

-- Where `e` will be in `secs` seconds if it keeps its pace down the road.
-- One held still (frozen, stunned, rooted, in a storm) stays where it is.
function Game:Predict(e, secs)
    local now = self.t
    if e.freezeT > now or (e.stunT and e.stunT > now) or (e.reverseT and e.reverseT > now)
        or (e.pile and e.pile.left > 0) then
        return e.x, e.y
    end
    local speed = self:Pace(e, now)
    local L = self.lanes[e.lane]
    local d = min(e.d + speed * secs, L.total)
    local segs, i = L.segs, e.seg
    local sg = segs[i] or segs[1]
    while d > sg.at + sg.len and segs[i + 1] do i = i + 1; sg = segs[i] end
    local along = d - sg.at
    return sg.x + sg.ux * along, sg.y + sg.uy * along
end

-- The point to aim at so a shot of `speed` leaving (ox, oy) meets `e`.
function Game:Lead(e, ox, oy, speed)
    local px, py = e.x, e.y
    for _ = 1, 3 do
        local dx, dy = px - ox, py - oy
        px, py = self:Predict(e, sqrt(dx * dx + dy * dy) / speed)
    end
    return px, py
end

-- A shot from `t` at `e`. Fast ones (blades, beams) land at once. A dart
-- flies on past where it was aimed and strikes what it crosses; a lob lands
-- where the creature was going to be. Either can miss.
local instant = {}      -- a strike that lands at once is over before the next: one table does

function Game:Launch(t, e, ox, oy)
    local s = t.s
    t.lastAct = self.t
    ox, oy = ox or t.x, oy or t.y
    local speed = s.speed or 400
    -- the Spectre: every pyro'th shot is a bomb (t.pyroS)
    local big = false
    if s.pyro and t.pyroS then
        t.volleys = (t.volleys or 0) + 1
        big = t.volleys % s.pyro == 0
    end
    local px, py = e.x, e.y
    if s.flight and speed < 1500 and not big then
        px, py = self:Lead(e, ox, oy, speed)
        if s.flight == "dart" then
            -- `jitter`: a spray (Dragon's Breath), each shot somewhere in that arc
            local a = math.atan2(py - oy, px - ox)
            if s.jitter then a = a + (math.random() - 0.5) * s.jitter end
            return self:LaunchStraight(t, a, ox, oy)
        end
    end
    local shot = speed >= 1500 and instant or {}
    shot.tower, shot.target, shot.x, shot.y, shot.tx, shot.ty = t, e, ox, oy, px, py
    shot.fixed = s.flight == "lob" and speed < 1500 and not big or nil
    shot.speed, shot.style, shot.s = speed, s.style or "arrow", nil
    if big then shot.s, shot.style, shot.speed = t.pyroS, "pyro", s.pyroSpeed or Game.PYRO_SPEED end
    -- how upgraded the tower is, and which path leads: the shot's look follows
    local owner = t.parent or t
    shot.power, shot.path, shot.key = owner.a + owner.b, (owner.a >= owner.b) and 1 or 2, t.key
    local dx, dy = px - ox, py - oy
    shot.dist0 = max(1, sqrt(dx * dx + dy * dy))
    self:Emit("launch", shot)
    if shot.speed >= 1500 then
        self:Impact(shot)
    else
        self.shots[#self.shots + 1] = shot
    end
end

-- A shot that flies straight along `angle` from `t` and strikes whatever it
-- meets (up to its pierce). A dart flies on to DART_THROW times its tower's
-- range (or its own `throw`), well past the circle; a
-- ring or fan without `flight` (the Warrior's axes) is gone at the circle. A
-- flier's darts cross the whole field over the trees, spent only by the
-- gems they strike or the edge of the screen.
function Game:LaunchStraight(t, angle, ox, oy)
    local s = t.s
    t.lastAct = self.t
    ox, oy = ox or t.x, oy or t.y
    local ux, uy = math.cos(angle), math.sin(angle)
    local owner = t.parent or t
    local shot = { tower = t, straight = true, x = ox, y = oy, ux = ux, uy = uy, air = s.fly and true or nil,
        tx = ox + ux * 1000, ty = oy + uy * 1000, left = s.fly and math.huge or s.range * (s.throw or (s.flight == "dart" and Game.DART_THROW or 1)) + 10, pierce = s.pierce, hit = {},
        speed = s.speed or 400, style = s.style or "arrow",
        power = owner.a + owner.b, path = (owner.a >= owner.b) and 1 or 2, key = t.key }
    shot.dist0 = 1000
    self.shots[#self.shots + 1] = shot
    self:Emit("launch", shot)
end

local FRAG_S = { dtype = "sharp", dmg = 1, splash = 0, pierce = 1 }   -- a fragment or shard pops one gem
local SHATTER_S = { dtype = "shatter", dmg = 1, splash = 0, pierce = 1, noArmor = true }   -- an ice shard: frozen ones too, not thorium
Game.SEEK_REACH = 130           -- how far a seeking dart looks for something to steer at
Game.SEEK_TURN = 0.5            -- how sharply it turns a step
Game.SEEK_SPARE = 40            -- flight a locked-on dart keeps beyond its target's distance
-- the cells a straight shot's step crosses: each one's creatures, how many, and how far along it the shot has looked
local runs, runN, runAt = {}, {}, {}
Game.touchStamp = 0             -- marks the creatures one shot's step touched (e.touch)

-- One step of a straight shot: move, then strike anything it now touches.
-- Returns true when the shot is spent.
function Game:MoveStraight(sh)
    local step = sh.speed * Game.STEP
    local px, py = sh.x, sh.y
    sh.x, sh.y = px + sh.ux * step, py + sh.uy * step
    sh.left = sh.left - step
    if sh.left <= 0 or sh.x < -10 or sh.y < -10 or sh.x > Game.W + 10 or sh.y > Game.H + 10 then
        return true
    end
    -- trees, rocks and the like stop an arrow as they stop a tower's sight
    -- (a seeking dart weaves round them, so it can leap from road to road)
    local s = sh.fragment and (sh.shatter and SHATTER_S or FRAG_S) or sh.tower.s
    if not sh.fragment and not sh.air and not s.seek and not self:Clear(px, py, sh.x, sh.y) then return true end
    local enemies, sx, sy = self.enemies, sh.x, sh.y
    local seeking = s.seek
    -- a seeking dart keeps the creature it locked onto until it strikes it
    -- or loses it, rather than wavering between whichever is nearest
    local seekE, seekD = sh.seekE, nil
    if seekE and (seekE.dead or sh.hit[seekE] or not canSee(seekE, s, self.t)) then seekE = nil end
    if seekE then seekD = 0 end
    -- the creature is struck if the step's line passes within DART_R of it
    -- (a fast shot would otherwise skip past one between two steps)
    local sdx, sdy = sx - px, sy - py
    local now = self.t
    local r = s.hitR or Game.DART_R
    if self.gridLive then
        -- only the cells the step's line crosses. Each cell lists its creatures in
        -- list order, so taking whichever cell's next one is earliest walks them
        -- in list order, and stops as soon as the shot is spent.
        local grid, gridN = self.grid, self.gridN
        local last = #enemies           -- what this step's strikes split off is not struck by it
        local hit = sh.hit
        local step2, r2 = step * step, r * r
        local c0, r0 = cellOf(min(px, sx) - r, min(py, sy) - r)
        local c1, r1 = cellOf(max(px, sx) + r, max(py, sy) + r)
        local m = 0
        for cy = r0, r1 do
            local base = cy * GCOLS + 1
            for k = base + c0, base + c1 do
                local n = gridN[k]
                if n > 0 then m = m + 1; runs[m], runN[m], runAt[m] = grid[k], n, 1 end
            end
        end
        local stamp = Game.touchStamp + 1
        Game.touchStamp = stamp
        while m > 0 do
            local e, at
            if m == 1 then
                at = 1
                e = runs[1][runAt[1]]
            else
                local gi
                for j = 1, m do
                    local o = runs[j][runAt[j]]
                    local og = o.gi
                    if not gi or og < gi then e, gi, at = o, og, j end
                end
            end
            -- that cell's next, or the cell is done
            local nextAt = runAt[at] + 1
            if nextAt > runN[at] then
                runs[at], runN[at], runAt[at] = runs[m], runN[m], runAt[m]
                runs[m] = nil
                m = m - 1
            else
                runAt[at] = nextAt
            end
            if not e.dead and not hit[e] then
                local u = (e.x - px) * sdx + (e.y - py) * sdy
                u = u > 0 and (u < step2 and u / step2 or 1) or 0
                local dx, dy = e.x - (px + sdx * u), e.y - (py + sdy * u)
                if dx * dx + dy * dy <= r2 then
                    e.touch = stamp     -- touched: never a seeking dart's lock-on (it is struck, or can't be)
                    if canSee(e, s, now) then
                        hit[e] = true
                        if s.splash > 0 and not sh.fragment then
                            for j = m, 1, -1 do runs[j] = nil end
                            sh.tx, sh.ty = sh.x, sh.y
                            self:Impact(sh)
                            return true
                        end
                        self.hitSet = hit
                        self:Hit(e, s.dmg, s, sh.tower)
                        self.hitSet = nil
                        sh.pierce = sh.pierce - 1
                        if sh.pierce <= 0 then
                            for j = m, 1, -1 do runs[j] = nil end
                            return true
                        end
                    end
                end
            end
        end
        -- a seeking dart with nothing locked looks round its whole reach for the
        -- nearest it can strike that the step's line missed (strikes above change
        -- no other creature); level, the earlier in the list
        if seeking and not seekE then
            local reach = s.seekReach or Game.SEEK_REACH
            local reach2 = reach * reach
            c0, r0 = cellOf(sx - reach, sy - reach)
            c1, r1 = cellOf(sx + reach, sy + reach)
            for cy = r0, r1 do
                local base = cy * GCOLS + 1
                for k = base + c0, base + c1 do
                    local n = gridN[k]
                    if n > 0 then
                        local c = grid[k]
                        for j = 1, n do
                            local e = c[j]
                            local ex, ey = e.x - sx, e.y - sy
                            local d2 = ex * ex + ey * ey
                            if d2 <= reach2 and (not seekD or d2 < seekD or (d2 == seekD and e.gi < seekE.gi))
                                and e.gi <= last and e.touch ~= stamp and not e.dead and not hit[e] and canSee(e, s, now) then
                                seekE, seekD = e, d2
                            end
                        end
                    end
                end
            end
        end
    else
        -- no grid: every creature, in list order
        for i = 1, #enemies do
            local e = enemies[i]
            if not e.dead and not sh.hit[e] then
                local u = (e.x - px) * sdx + (e.y - py) * sdy
                u = u > 0 and (u < step * step and u / (step * step) or 1) or 0
                local dx, dy = e.x - (px + sdx * u), e.y - (py + sdy * u)
                if dx * dx + dy * dy <= r * r and canSee(e, s, now) then
                    sh.hit[e] = true
                    if s.splash > 0 and not sh.fragment then
                        sh.tx, sh.ty = sh.x, sh.y
                        self:Impact(sh)
                        return true
                    end
                    self.hitSet = sh.hit
                    self:Hit(e, s.dmg, s, sh.tower)
                    self.hitSet = nil
                    sh.pierce = sh.pierce - 1
                    if sh.pierce <= 0 then return true end
                elseif seeking then
                    local ex, ey = e.x - sx, e.y - sy
                    local d2 = ex * ex + ey * ey
                    if d2 <= (s.seekReach or Game.SEEK_REACH) ^ 2 and (not seekD or d2 < seekD) and canSee(e, s, now) then seekE, seekD = e, d2 end
                end
            end
        end
    end
    -- a seeking dart turns hard towards the creature it has locked onto, and
    -- flies on far enough to reach it however much it has curved
    if seeking then sh.seekE = seekE end
    if seekE then
        local dx, dy = seekE.x - sx, seekE.y - sy
        local len = max(1, sqrt(dx * dx + dy * dy))
        if sh.left < len + Game.SEEK_SPARE then sh.left = len + Game.SEEK_SPARE end
        local ux, uy = sh.ux + (dx / len - sh.ux) * Game.SEEK_TURN, sh.uy + (dy / len - sh.uy) * Game.SEEK_TURN
        local ul = max(0.001, sqrt(ux * ux + uy * uy))
        sh.ux, sh.uy = ux / ul, uy / ul
        sh.tx, sh.ty = sx + sh.ux * 1000, sy + sh.uy * 1000
    end
    return false
end

-- Shots chase their targets; one whose target is gone flies on to where it was.
-- Straight shots keep their line.
function Game:MoveShots()
    local shots = self.shots
    if #shots == 0 then return end
    self:BuildGrid()
    self.gridLive = true
    local i = 1
    while i <= #shots do
        local sh = shots[i]
        if sh.straight then
            if self:MoveStraight(sh) then
                shots[i] = shots[#shots]
                shots[#shots] = nil
            else
                i = i + 1
            end
        else
            self:MoveHoming(sh, i)
            if shots[i] == sh then i = i + 1 end
        end
    end
    self.gridLive = false
end

-- One step of a homing shot (the `i`th in the list); it lands when it arrives.
function Game:MoveHoming(sh, i)
    local shots = self.shots
    do
        local e = sh.target
        if e and not e.dead and not sh.fixed then sh.tx, sh.ty = e.x, e.y end
        local dx, dy = sh.tx - sh.x, sh.ty - sh.y
        local d = sqrt(dx * dx + dy * dy)
        local step = sh.speed * Game.STEP
        if d <= step + 2 then
            sh.x, sh.y = sh.tx, sh.ty
            shots[i] = shots[#shots]
            shots[#shots] = nil
            self:Impact(sh)
        else
            sh.x, sh.y = sh.x + dx / d * step, sh.y + dy / d * step
        end
    end
end

local struck = {}
-- A blast at (x, y) of radius r: everything in it, or with a cap (`blast`: how
-- many one blast can crack) the nearest that many.
local inBlast, blastD = {}, {}
local function byBlastD(a, b) return blastD[a] < blastD[b] end
local function blastAt(self, x, y, r, dmg, s, t, cap)
    local r2 = r * r
    -- those in it are picked before any is struck: what they split into
    -- (added to the end of the list) is not struck by the same blast
    wipe(inBlast); wipe(blastD)
    local enemies, n = self.enemies, 0
    for i = 1, #enemies do
        local o = enemies[i]
        local dx = o.x - x
        if dx <= r and dx >= -r and not o.dead then
            local dy = o.y - y
            local d2 = dx * dx + dy * dy
            if d2 <= r2 then n = n + 1; inBlast[n] = o; blastD[o] = d2 end
        end
    end
    cap = cap or n
    if n > cap then table.sort(inBlast, byBlastD) end
    for i = 1, min(cap, n) do
        local o = inBlast[i]
        if not o.dead then self:Hit(o, dmg, s, t) end
    end
end
Game.CLUSTER_R = 15             -- one of a Flamestrike's little bursts
Game.CLUSTER_SPREAD = 30        -- how far from the main one they land
Game.SPLAT_REACH = 45           -- Glue Splatter reaches this far from the gem struck

-- Where a shot lands: a splash hits everything around it; otherwise its
-- target (or whatever is nearest, if that is already gone), then up to
-- pierce - 1 more creatures close behind.
function Game:Impact(sh)
    local t = sh.tower
    local s = sh.s or t.s           -- a shot may carry its own (a Spectre's bomb)
    local x, y = sh.tx, sh.ty
    self:Emit("impact", sh)
    if s.splash > 0 then
        blastAt(self, x, y, s.splash, s.dmg, s, t, s.blast)
        do
            local ev = EV.splash
            ev.x, ev.y, ev.r, ev.tower, ev.style = x, y, s.splash, t, sh.style
            self:Emit("splash", ev)
        end
        -- Frag Bombs: sharp fragments fly out; Flamestrike: little fire bursts
        if s.frag and s.frag > 0 then self:Shards(t, x, y, s.frag, nil, 1) end
        if s.cluster and s.cluster > 0 then
            local mini = { dtype = s.dtype, dmg = s.dmg, splash = 0, pierce = 1, popAll = s.popAll, popBlack = s.popBlack,
                shock = s.shock, shockSmall = s.shockSmall }
            for _ = 1, s.cluster do
                local a, d = math.random() * 2 * math.pi, 8 + Game.CLUSTER_SPREAD * sqrt(math.random())
                local cx, cy = x + math.cos(a) * d, y + math.sin(a) * d
                blastAt(self, cx, cy, Game.CLUSTER_R, mini.dmg, mini, t, s.blast)
                local ev = EV.splash
                ev.x, ev.y, ev.r, ev.tower, ev.style = cx, cy, Game.CLUSTER_R, t, sh.style
                self:Emit("splash", ev)
            end
        end
        return
    end
    wipe(struck)
    local e = sh.target
    if not e or e.dead then e = nil end
    if s.chain and e then return self:Chain(sh, e) end
    local first = e
    for n = 1, s.pierce do
        if not e then
            local best, bestD
            for _, o in ipairs(self.enemies) do
                local dx, dy = o.x - x, o.y - y
                local d2 = dx * dx + dy * dy
                if d2 <= 676 and (not bestD or d2 < bestD) and not o.dead and not struck[o] and canSee(o, s, self.t) then
                    best, bestD = o, d2
                end
            end
            e = best
        end
        if not e then break end
        struck[e] = true
        if n == 1 then first = e end
        self.hitSet = struck
        self:Hit(e, s.dmg, s, t)
        self.hitSet = nil
        e = nil
    end
    -- Glue Splatter: the glue spatters the nearest few beside the one struck
    if s.splat and first then
        local fx, fy = first.x, first.y
        for _ = 1, s.splat do
            local best, bestD
            for _, o in ipairs(self.enemies) do
                local d2 = (o.x - fx) ^ 2 + (o.y - fy) ^ 2
                if not o.dead and not struck[o] and d2 <= Game.SPLAT_REACH ^ 2 and (not bestD or d2 < bestD) and canSee(o, s, self.t) then
                    best, bestD = o, d2
                end
            end
            if not best then break end
            struck[best] = true
            self:Glue(best, s, t.parent or t)
        end
    end
end

-- Lightning Bolt: the bolt strikes `e` and arcs to up to `arc` more within
-- `arcR` of it, then leaps on to the nearest creature it hasn't struck yet
-- within `chainR` and does the same, `chain` times.
local chainPoints, arcPoints = {}, {}    -- read by the screen at once, then free for the next
local arcPicks = {}
function Game:Chain(sh, e)
    local t, s = sh.tower, sh.tower.s
    local now = self.t
    local points = chainPoints
    for i = #points, 1, -1 do points[i] = nil end
    points[1], points[2] = t.x, t.y
    local hops = 1 + (s.chain or 0)
    local arcR2, chainR2 = (s.arcR or 0) ^ 2, (s.chainR or 0) ^ 2
    for _ = 1, hops do
        struck[e] = true
        local ex, ey = e.x, e.y
        points[#points + 1], points[#points + 2] = ex, ey
        -- the arcs: the nearest few round the strike, picked before it splits
        wipe(arcPicks)
        for _ = 1, s.arc or 0 do
            local best, bestD
            for _, o in ipairs(self.enemies) do
                local d2 = (o.x - ex) ^ 2 + (o.y - ey) ^ 2
                if d2 <= arcR2 and (not bestD or d2 < bestD) and not o.dead and not struck[o] and canSee(o, s, now) then
                    best, bestD = o, d2
                end
            end
            if not best then break end
            struck[best] = true
            arcPicks[#arcPicks + 1] = best
        end
        -- the leap: on to the nearest not yet struck, picked before the hits
        -- split anything (else it leaps onto the strike's own children, at
        -- the very spot it just hit, and never seems to chain)
        local best, bestD
        for _, o in ipairs(self.enemies) do
            local d2 = (o.x - ex) ^ 2 + (o.y - ey) ^ 2
            if d2 <= chainR2 and (not bestD or d2 < bestD) and not o.dead and not struck[o] and canSee(o, s, now) then
                best, bestD = o, d2
            end
        end
        -- what the strikes split off is struck already: a later leap or arc passes it by
        self.hitSet = struck
        self:Hit(e, s.dmg, s, t)
        for _, o in ipairs(arcPicks) do
            arcPoints[1], arcPoints[2], arcPoints[3], arcPoints[4] = ex, ey, o.x, o.y
            self:Emit("chain", { points = arcPoints, tower = t, style = "arc" })
            self:Hit(o, s.dmg, s, t)
        end
        self.hitSet = nil
        if not best or best.dead then break end
        e = best
    end
    self:Emit("chain", { points = points, tower = t, style = sh.style })
end

-- Seconds between attacks for `t`.
local function attackGap(self, t)
    return 1 / t.s.rate
end

-- The cooldown after a shot: the next gap, less what the last step overshot
-- (cd is just below zero when a tower fires). Dropping that overshoot would
-- round every gap up to a whole number of 1/30 s steps and cap the fast
-- towers' buffs; carrying it keeps the rate exact, up to one shot a step.
local function nextCd(cd, gap)
    local n = cd + gap
    return n > 0 and n or 0
end

-- The mode setting is a flier's flight path: a small circle, a large one
-- (the default) or a figure eight. Anything else (an older save's "first")
-- flies the large one.
local LOOPS = { "large", "small", "eight" }
Game.LOOPS = LOOPS
local LOOP_SCALE = { large = 1, small = 0.5, eight = 1 }

-- a second flier (a sub-weapon) always flies its parent's path, so changing
-- the path never leaves one rider on the old loop
local function loopShape(t)
    local m = (t.parent or t).mode
    return LOOP_SCALE[m] and m or "large"
end

-- Where a loop is centred: on its aerie, kept far enough in that the whole
-- loop stays over the field.
local function loopCentre(t)
    local s = t.s
    local shape = loopShape(t)
    local rx = s.fly * LOOP_SCALE[shape]
    local ry = rx * 0.9
    local cx, cy = min(max(t.x, rx + 8), Game.W - rx - 8), min(max(t.y, ry + 8), Game.H - ry - 8)
    if shape == "eight" then ry = ry * 0.5 end    -- a flat eight: wide, half as tall
    return cx, cy, rx, ry
end
Game.LoopCentre = loopCentre

-- Storm Hammers: a blunt crack of thunder, whatever the rider throws
local ORBIT_S = { dtype = "thunder", dmg = 1, splash = 0, pierce = 1 }

-- A flier's riders: where each is on the loop now (t.fly[k] = { x, y, angle }).
-- `angle` is the flight's heading turned a quarter back, so the wings spread
-- across it; on a circle that is just how far round the rider is.
function Game:Fly(t)
    local s = t.s
    local cx, cy, rx, ry = loopCentre(t)
    local eight = loopShape(t) == "eight"
    local wings = s.wing or 1
    -- the same pace along every path: a turn takes as long as its size
    local base = self.t * s.flySpeed / (s.fly * LOOP_SCALE[loopShape(t)]) + t.id
    t.fly = t.fly or {}
    for k = 1, wings do
        local a = base + (k - 1) * 2 * math.pi / wings
        local p = t.fly[k] or {}
        if eight then
            p.x, p.y = cx + math.cos(a) * rx, cy + math.sin(2 * a) * ry
            p.angle = math.atan2(2 * math.cos(2 * a) * ry, -math.sin(a) * rx) - math.pi / 2
        else
            p.x, p.y, p.angle = cx + math.cos(a) * rx, cy + math.sin(a) * ry, a
        end
        t.fly[k] = p
    end
    for k = wings + 1, #t.fly do t.fly[k] = nil end
    -- Storm Hammers: spinning round each rider, striking what they pass through
    local n = s.orbit or 0
    t.orbitA = n > 0
    if n > 0 then
        local now = self.t
        t.orbitT = now
        local hit = t.orbitHit or {}
        t.orbitHit = hit
        -- a hammer's mark on a creature lasts 0.4 s: the spent ones are dropped now and then
        if (t.orbitSweep or 0) <= now then
            t.orbitSweep = now + 2
            for e, till in pairs(hit) do
                if till <= now then hit[e] = nil end
            end
        end
        local enemies, detect = self.enemies, s.detect
        local reach = Game.ORBIT_HIT
        local reach2 = reach * reach
        for k, p in ipairs(t.fly) do
            for i = 1, n do
                local hx, hy = Game.OrbitPoint(t, p, i)
                -- to the end of the list as it grows: what a struck gem splits into is in reach too
                local j = 1
                local e = enemies[1]
                while e do
                    local dx = e.x - hx
                    if dx <= reach and dx >= -reach then
                        local dy = e.y - hy
                        if dx * dx + dy * dy <= reach2 and not e.dead and not (e.stealth and not detect)
                            and (hit[e] or 0) <= now then
                            hit[e] = now + 0.4
                            self:Hit(e, 1, ORBIT_S, t)
                        end
                    end
                    j = j + 1
                    e = enemies[j]
                end
            end
        end
    end
end

Game.ORBIT_R, Game.ORBIT_HIT = 32, 19
-- Where hammer i of n is round rider p now
function Game.OrbitPoint(t, p, i)
    local a = (t.orbitT or 0) * 5 + (i - 1) * 2 * math.pi / (t.s.orbit or 1)
    return p.x + math.cos(a) * Game.ORBIT_R, p.y + math.sin(a) * Game.ORBIT_R
end

local function attackFrom(self, t, k, ox, oy)
    local s = t.s
    t.cds = t.cds or {}
    t.cds[k] = (t.cds[k] or 0) - Game.STEP
    if t.cds[k] > 1e-9 then return end
    local target = self:Target(t, nil, ox, oy)
    local ring = (s.radial or 0) > 0
    -- while a round goes on a ring rider keeps flinging darts, target or no
    if not target and not (ring and (#self.enemies > 0 or #self.spawns > 0)) then t.cds[k] = 0.1; return end
    t.cds[k] = nextCd(t.cds[k], attackGap(self, t))
    -- a `burst` rider fires aimed darts, and its ring only every burst'th shot
    if ring and s.burst then
        t.volleys = (t.volleys or 0) + 1
        ring = t.volleys % s.burst == 0
        if not target and not ring then return end
    end
    if ring then
        -- a ring of darts flung out all round the rider, one towards the target
        local aim = target and math.atan2(target.y - oy, target.x - ox) or (self.t * 3 + k)
        for n = 0, s.radial - 1 do
            self:LaunchStraight(t, aim + n * 2 * math.pi / s.radial, ox, oy)
        end
        return
    end
    self:Launch(t, target, ox, oy)
end

-- The Mortar: it fires at no creature but at the ground its owner chose
-- (t.zone), whenever something it can strike stands within `zone` of the
-- centre. Each shell lands a moment later at a random point within `scatter`
-- of the centre -- where the creature was, not where it is.
function Game:SetZone(t, x, y)
    local s = t.s
    if not s.zone then return false end
    local dx, dy = x - t.x, y - t.y
    if dx * dx + dy * dy > s.range * s.range or x < 0 or y < 0 or x > Game.W or y > Game.H then return false end
    t.zone = { x = x, y = y }
    return true
end

-- The ground worth shelling: the point in reach with the most road round it
-- (the bends and crossings), as a first aim for a new Mortar.
function Game:BestZone(t)
    local s = t.s
    local r = s.zone
    local pts = {}
    for _, lane in ipairs(self.lanes) do
        for _, sg in ipairs(lane.segs) do
            for d = 0, sg.len, 6 do pts[#pts + 1] = { sg.x + sg.ux * d, sg.y + sg.uy * d } end
        end
    end
    local best, bx, by = -1
    for _, p in ipairs(pts) do
        local dx, dy = p[1] - t.x, p[2] - t.y
        if p[1] > 0 and p[2] > 0 and p[1] < Game.W and p[2] < Game.H and dx * dx + dy * dy <= s.range * s.range then
            local n = 0
            for _, q in ipairs(pts) do
                if (q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2 <= r * r then n = n + 1 end
            end
            if n > best then best, bx, by = n, p[1], p[2] end
        end
    end
    if bx then t.zone = { x = bx, y = by } end
end

function Game:LaunchShell(t, px, py)
    local s = t.s
    t.lastAct = self.t
    local shot = { tower = t, x = t.x, y = t.y, tx = px, ty = py, fixed = true, speed = s.speed or 400, style = s.style or "bomb",
        power = t.a + t.b, path = (t.a >= t.b) and 1 or 2, key = t.key }
    local dx, dy = px - t.x, py - t.y
    shot.dist0 = max(1, sqrt(dx * dx + dy * dy))
    self:Emit("launch", shot)
    self.shots[#self.shots + 1] = shot
end

function Game:UpdateMortar(t)
    local z = t.zone
    if not z then return end
    local s = t.s
    t.cd = t.cd - Game.STEP
    if t.cd > 1e-9 then return end
    local now = self.t
    local r2 = s.zone * s.zone
    local seen
    for _, e in ipairs(self.enemies) do
        -- it shells the ground, so a stealthed gem draws fire too (and Flare strips it)
        if not e.dead and (e.x - z.x) ^ 2 + (e.y - z.y) ^ 2 <= r2 and canSee(e, s, now, true) then seen = true; break end
    end
    if not seen then t.cd = 0.1; return end
    t.cd = nextCd(t.cd, attackGap(self, t))
    t.angle = math.atan2(z.y - t.y, z.x - t.x)
    for _ = 1, s.shells or 1 do
        local a, d = math.random() * 2 * math.pi, max(0, s.scatter or 0) * sqrt(math.random())
        self:LaunchShell(t, z.x + math.cos(a) * d, z.y + math.sin(a) * d)
    end
end

-- Timers that end: the delayed blasts (Burny Stuff).
function Game:ExpireTimers()
    local now = self.t
    local list = self.delayed
    local i = 1
    while i <= #list do
        local d = list[i]
        if now >= d.at then
            for _, e in ipairs(self.enemies) do
                if not e.dead and (e.x - d.x) ^ 2 + (e.y - d.y) ^ 2 <= d.r ^ 2 then self:Hit(e, 1, d.s, d.tower) end
            end
            local ev = EV.splash
            ev.x, ev.y, ev.r, ev.tower, ev.style = d.x, d.y, d.r, d.tower, "bomb"
            self:Emit("splash", ev)
            list[i] = list[#list]
            list[#list] = nil
        else
            i = i + 1
        end
    end
end

-- Arctic Wind: everything in reach is slowed, all the time
function Game:Chill(t)
    t.chillCd = (t.chillCd or 0) - Game.STEP
    if t.chillCd > 0 then return end
    t.chillCd = 0.1
    local s = t.s
    local now = self.t
    local r2 = s.range * s.range
    local enemies, tx, ty = self.enemies, t.x, t.y
    for i = 1, #enemies do
        local e = enemies[i]
        local dx, dy = e.x - tx, e.y - ty
        if dx * dx + dy * dy <= r2 and not e.dead and not (e.boss and BOSSES[e.boss].immovable) then
            local immune = (e.boss and BOSSES[e.boss] or LAYERS[e.layer]).immune
            if not (immune and immune.frost) then
                local heavy = e.boss or e.layer >= HL.HEAVY_LAYER
                local f = heavy and (1 + s.chill) / 2 or s.chill
                if e.slowT <= now or f <= e.slowF then e.slowF = f end
                e.slowT = max(e.slowT, now + (s.chillLinger or 0.3))    -- Arctic Wind holds 2 s after
            end
        end
    end
end

-- Viral Frost: a frozen gem freezes those it touches, a little less long.
function Game:Viral()
    local now = self.t
    local enemies = self.enemies
    local n = #enemies
    for i = 1, n do
        local e = enemies[i]
        if not e.dead and e.viral and e.freezeT > now and e.freezeT - now > 0.2 then
            local x, y = e.x, e.y
            for j = 1, n do
                local o = enemies[j]
                local dx = o.x - x
                if dx <= 18 and dx >= -18 then
                    local dy = o.y - y
                    if dx * dx + dy * dy <= 324 and not o.dead and o ~= e and o.freezeT <= now and not o.boss
                        and o.layer < HL.HEAVY_LAYER then
                        local immune = LAYERS[o.layer].immune
                        if not (immune and immune.frost) then
                            o.freezeT, o.iceLeft, o.viral, o.shardTower = now + (e.freezeT - now) * 0.8, 1, true, e.shardTower
                        end
                    end
                end
            end
        end
    end
end

------------------------------------------------------------------------
-- The tier-4 powers, with no button. Each goes off by itself when it is
-- ready and worth it (s.auto = { kind, cd, dur, ... }; t.autoUntil: when one with a
-- length ends). A power is ready the moment it is bought.
------------------------------------------------------------------------
Game.AUTO_CROWD = 20                -- a power waits for this many gems, an elite, or the last of the waves sent
local FAN_RATE, FAN_REACH = 20, 48  -- Bestial Wrath: a Death Knight's pace and its extra reach
local MAELSTROM_SPIN = 3 * math.pi  -- the two spirals turn a turn and a half a second
local AWE_HOLD = 3                  -- Pop and Awe holds an elite as a Wing Clip does (3 s an Infernal, half one a Dragon)
local POWER_S = { dtype = "normal", dmg = 1, splash = 0, pierce = 1, popAll = true }   -- strikes anything

-- Worth going off: an elite on the field (within `r` of the tower, if given),
-- a crowd, or anything at all once every wave sent has spawned.
local function worth(self, t, r)
    local n, r2 = 0, r and r * r
    local last = #self.spawns == 0
    for _, e in ipairs(self.enemies) do
        if not e.dead and (not r2 or (e.x - t.x) ^ 2 + (e.y - t.y) ^ 2 <= r2) then
            if e.boss or last then return true end
            n = n + 1
            if n >= Game.AUTO_CROWD then return true end
        end
    end
    return false
end

-- The strongest elite on the field, but `not` (a kind it cannot take)
local function strongest(self, not_)
    local best, bestRank
    for _, e in ipairs(self.enemies) do
        if not e.dead and e.boss and e.boss ~= not_ then
            local r = rank(self, e, nil, "strong")
            if not bestRank or r > bestRank then best, bestRank = e, r end
        end
    end
    return best
end

-- A single great blow from the tower to `e`, with a flash along the way
function Game:Strike(t, e, dmg)
    self:Emit("stun", { x1 = t.x, y1 = t.y, x = e.x, y = e.y })
    self:Hit(e, dmg, POWER_S, t)
end

-- A great blow to every gem on the field (within `r` of the tower, if given):
-- what a gem cracks into is struck too, what an elite drops is not
local spared = {}
local function blowAll(self, t, dmg, r)
    local enemies, r2 = self.enemies, r and r * r
    wipe(spared)
    local i = 1
    while i <= #enemies do
        local e = enemies[i]
        if not e.dead and not spared[e] and (not r2 or (e.x - t.x) ^ 2 + (e.y - t.y) ^ 2 <= r2) then
            local was, boss = #enemies, e.boss
            self:Hit(e, dmg, POWER_S, t)
            if boss then for j = was + 1, #enemies do spared[enemies[j]] = true end end
        end
        i = i + 1
    end
end

-- Each returns true when it went off.
local POWERS = {}
-- Bestial Wrath: it and the nine Hunters nearest it throw at a Death
-- Knight's pace, with its reach, while it lasts (UpdateTower)
function POWERS.fanclub(self, t, a)
    if not worth(self, t) then return false end
    local fans = {}
    for _, o in ipairs(self.towers) do if o.key == t.key then fans[#fans + 1] = o end end
    table.sort(fans, function(p, q) return (p.x - t.x) ^ 2 + (p.y - t.y) ^ 2 < (q.x - t.x) ^ 2 + (q.y - t.y) ^ 2 end)
    for i = 1, min(a.n, #fans) do fans[i].fanUntil = self.t + a.dur end
    return true
end
-- Bladestorm (Blade Maelstrom): two spirals of blades to the edge of the field
-- while it lasts (Game:Maelstrom), each blade piercing a hundred
function POWERS.maelstrom(self, t, a)
    if not worth(self, t, t.s.range * 2) then return false end
    local bs = {}
    for k, v in pairs(t.s) do bs[k] = v end
    bs.pierce, bs.range, bs.throw, bs.radial = a.pierce, 1000, 1, nil
    t.blades = { id = t.id, key = t.key, def = t.def, parent = t, x = t.x, y = t.y, a = t.a, b = t.b, cd = 0, pops = 0, s = bs }
    return true
end
function Game:Maelstrom(t)
    local angle = (self.t - t.autoFrom) * MAELSTROM_SPIN
    self:LaunchStraight(t.blades, angle, t.x, t.y)
    self:LaunchStraight(t.blades, angle + math.pi, t.x, t.y)
end
-- Absolute Zero: every gem on the field frozen (whatever it is proof
-- against), with Permafrost and Deep Freeze; an elite walks at half pace for good
function POWERS.abszero(self, t, a)
    if not worth(self, t) then return false end
    local s, now = t.s, self.t
    for _, e in ipairs(self.enemies) do
        if not e.dead then
            if e.boss then
                if not BOSSES[e.boss].immovable then e.permaF, e.permaLeft = 0.5, math.huge end
            else
                e.freezeT = max(e.freezeT, now + a.secs)
                e.iceLeft = s.iceLayers or 1
                if s.shards then e.shardTower = t end
                if s.perma then e.permaF, e.permaLeft = s.perma, s.iceLayers or 1 end
            end
        end
    end
    return true
end
-- Combustion (MOAB Assassin): a missile at the strongest elite on the field
function POWERS.assassin(self, t, a)
    local e = strongest(self)
    if not e then return false end
    self:Strike(t, e, a.dmg)
    return true
end
-- Find Treasure (Supply Drop): a crate of gold
function POWERS.crate(self, t, a)
    t.autoGold = math.random(a.lo, a.hi)
    self.gold = self.gold + t.autoGold
    return true
end
-- Fire Elemental (Summon Phoenix): the elemental flies while it lasts (UpdateTower)
function POWERS.summon(self, t)
    return worth(self, t)
end
-- Artillery (Pop and Awe): everything on the field held still and burning a
-- layer a second while it lasts; an elite only held as long as a Wing Clip holds it
function POWERS.awe(self, t, a)
    if not worth(self, t) then return false end
    local now = self.t
    for _, e in ipairs(self.enemies) do
        if not e.dead and not (e.boss and BOSSES[e.boss].immovable) then
            local hold = e.boss and AWE_HOLD * (BOSSES[e.boss].hold or 1) or a.dur
            e.stunT = max(e.stunT or 0, now + hold)
            e.burnAcc, e.burnEvery = 0, 1
            e.burnT, e.burnTower = max(e.burnT or 0, now + a.dur), t
        end
    end
    return true
end
-- Mass Entangle (Glue Striker): roots on every gem on the field, stealthed or not
function POWERS.gluestrike(self, t)
    if not worth(self, t) then return false end
    for _, e in ipairs(self.enemies) do
        if not e.dead and not e.boss then self:Glue(e, t.s, t) end
    end
    return true
end
-- Crippling Poison (Sabotage Supply Lines): every gem at half pace while it lasts
function POWERS.sabotage(self, t, a)
    if not worth(self, t) then return false end
    self.sabotageT, self.sabotageF = self.t + a.dur, a.slow
    return true
end
-- Cataclysm (Ground Zero): a great blow to every gem on the field
function POWERS.groundzero(self, t, a)
    if not worth(self, t) then return false end
    blowAll(self, t, a.dmg)
    return true
end
-- Boarding Party (MOAB Takedown): the strongest elite but a Dragon, hooked and brought down
function POWERS.takedown(self, t)
    local e = strongest(self, "dragon")
    if not e then return false end
    self:Strike(t, e, e.hp)
    return true
end
-- Avenging Wrath (Call to Arms): the aura while it lasts (Restat)
function POWERS.call(self, t)
    return worth(self, t)
end
-- Death and Decay (Technological Terror): a great blow to every gem within `r`
function POWERS.terror(self, t, a)
    if not worth(self, t, a.r) then return false end
    blowAll(self, t, a.dmg, a.r)
    return true
end

function Game:Auto(t)
    local a = t.s.auto
    local now = self.t
    if t.autoUntil and now >= t.autoUntil then
        t.autoUntil = nil
        if a.kind == "call" then self:Restat() end
    end
    if t.autoUntil and a.kind == "maelstrom" then self:Maelstrom(t) end
    t.autoCd = (t.autoCd or 0) - Game.STEP
    if t.autoCd > 1e-9 then return end
    if not POWERS[a.kind](self, t, a) then t.autoCd = 0.25; return end
    t.autoCd, t.lastAct = a.cd, now
    if a.dur then t.autoUntil, t.autoFrom = now + a.dur, now end
    if a.kind == "call" then self:Restat() end
    self:Emit("auto", { tower = t, key = t.s.autoKey, gold = a.kind == "crate" and t.autoGold or nil, r = a.r })
end

-- Bestial Wrath on a Hunter: a Death Knight's pace and reach while it lasts.
-- Its own stats are kept aside (a Restat meanwhile makes new ones, boosted again).
local function fanStats(self, t)
    if self.t < t.fanUntil then
        if t.s ~= t.fanS then
            local f = {}
            for k, v in pairs(t.s) do f[k] = v end
            f.rate, f.range = max(f.rate or 0, FAN_RATE), f.range + FAN_REACH
            t.fanBase, t.fanS, t.s = t.s, f, f
        end
    else
        if t.s == t.fanS then t.s = t.fanBase end
        t.fanUntil, t.fanS, t.fanBase = nil, nil, nil
    end
end

local skip, picked = {}, {}
function Game:UpdateTower(t)
    if t.s.auto then self:Auto(t) end
    if t.fanUntil then fanStats(self, t) end
    local s = t.s
    -- the Fire Elemental is only about while its power lasts
    if s.summon and not ((t.parent.autoUntil or 0) > self.t) then t.fly = nil; return end
    if s.whirl then
        t.whirlCd = (t.whirlCd or s.whirl) - Game.STEP
        if t.whirlCd <= 0 then t.whirlCd = self:Whirlwind(t) and s.whirl or 0.25 end
    end
    if s.chill then self:Chill(t) end
    -- second weapons (the Phoenix among them)
    if t.subList then
        for _, sub in ipairs(t.subList) do self:UpdateTower(sub) end
    end
    if s.noMain then return end
    if s.fly then
        self:Fly(t)
        for k, p in ipairs(t.fly) do attackFrom(self, t, k, p.x, p.y) end
        return
    end
    if s.zone then return self:UpdateMortar(t) end
    if not s.rate or s.range <= 0 then return end
    t.cd = t.cd - Game.STEP
    if t.cd > 1e-9 then return end
    if s.nova or s.fan then
        t.cd = self:Burst(t) and nextCd(t.cd, attackGap(self, t)) or 0.1
        return
    end
    local target = self:Target(t)
    if not target then t.cd = 0.1; return end      -- look again shortly, not every step
    t.cd = nextCd(t.cd, attackGap(self, t))
    t.angle = math.atan2(target.y - t.y, target.x - t.x)
    if (s.radial or 0) > 0 then
        -- a ring thrown straight out all round (the Warrior's Cleave, the Gryphon's darts), one at the target
        for n = 0, s.radial - 1 do self:LaunchStraight(t, t.angle + n * 2 * math.pi / s.radial) end
        return
    end
    if (s.spread or 1) > 1 then
        -- a fan of darts flying straight out, like a shotgun: each hits what it meets
        local px, py = self:Lead(target, t.x, t.y, s.speed or 400)
        local aim = math.atan2(py - t.y, px - t.x)
        t.angle = aim
        for k = 1, s.spread do
            self:LaunchStraight(t, aim + (k - (s.spread + 1) / 2) * Game.SPREAD_ANGLE)
        end
        return
    end
    self:Launch(t, target)
    if (s.multi or 1) > 1 then
        wipe(skip)
        wipe(picked)
        skip[target], picked[1] = true, target
        for k = 2, s.multi do
            local more = self:Target(t, skip)
            if more then
                skip[more] = true
                picked[#picked + 1] = more
            elseif s.swarm then
                -- too few creatures to go round: it doubles up on them
                more = picked[(k - 1) % #picked + 1]
            else
                break
            end
            self:Launch(t, more)
        end
    end
end

-- The Ice Tower's nova and Ring of Fire: no shot, but everything in reach at
-- once (a fan only as many as it has blades), trees or no trees. Those in
-- reach are picked first, so what a struck gem splits into waits for the next.
-- Returns false when there was nothing to strike.
local burst = {}
function Game:Burst(t)
    local s = t.s
    local now = self.t
    local r2 = s.range * s.range
    local most = s.fan or s.novaCap or math.huge      -- novaCap: Ring of Fire's pierce
    wipe(burst)
    local enemies, tx, ty, n = self.enemies, t.x, t.y, 0
    for i = 1, #enemies do
        if n >= most then break end
        local e = enemies[i]
        local dx, dy = e.x - tx, e.y - ty
        if dx * dx + dy * dy <= r2 and canSee(e, s, now) then n = n + 1; burst[n] = e end
    end
    if n == 0 then return false end
    t.lastAct = now
    t.angle = math.atan2(burst[1].y - t.y, burst[1].x - t.x)
    local owner = t.parent or t
    local power, path = owner.a + owner.b, (owner.a >= owner.b) and 1 or 2
    for _, e in ipairs(burst) do
        if s.fan then
            local ev = EV.impact
            ev.x, ev.y, ev.tx, ev.ty, ev.style, ev.tower, ev.power, ev.path, ev.key = t.x, t.y, e.x, e.y, s.style, t, power, path, t.key
            self:Emit("impact", ev)
        end
        self:Hit(e, s.dmg, s, t)
    end
    local ev = EV.splash
    ev.x, ev.y, ev.r, ev.tower, ev.style = t.x, t.y, s.range, t, s.style
    self:Emit("splash", ev)
    return true
end

------------------------------------------------------------------------
-- Moving
------------------------------------------------------------------------
function Game:MoveEnemy(e)
    local now = self.t
    -- Burny Stuff: alight, it loses a layer every BURN_TICK seconds (Pop and Awe: every
    -- second), held still or not
    if e.burnT and e.burnT > now then
        local every = e.burnEvery or Game.BURN_TICK
        e.burnAcc = (e.burnAcc or 0) + Game.STEP
        if e.burnAcc >= every then
            e.burnAcc = e.burnAcc - every
            self:Hit(e, 1, BURN, e.burnTower)
            if e.dead then return end
        end
    end
    if e.freezeT > now or (e.stunT and e.stunT > now) then return end
    -- caught on caltrops: held until the pile is spent
    if e.pile then
        if e.pile.left > 0 then return end
        e.pile = nil
    end
    local speed = self:Pace(e, now)
    local L = self.lanes[e.lane]
    if e.reverseT and e.reverseT > now then
        -- distracted: walks back the way it came
        e.d = max(0, e.d - speed * Game.STEP)
    else
        e.d = e.d + speed * Game.STEP
    end
    if e.d >= L.total then
        e.dead, e.leaked = true, true
        local lost
        if e.boss then
            lost = floor(bossRbe(e.boss, e.childLayer, max(1, e.hp)))
        else
            lost = rbe(e.layer) - (e.maxShell and (e.maxShell - (e.shell or 0)) or 0)
        end
        self.lives = self.lives - lost
        self.flawless = false
        self:Emit("leak", { lives = lost, x = e.x, y = e.y })
        return
    end
    relocate(self, e)
    -- the solvents: glued, it loses layers while the glue lasts
    if e.glueDotRate and e.glueT and e.glueT > now then
        e.glueAcc = (e.glueAcc or 0) + e.glueDotRate * Game.STEP
        if e.glueAcc >= 1 then
            local n = floor(e.glueAcc)
            e.glueAcc = e.glueAcc - n
            self:Hit(e, n, GLUE_DOT, e.glueTower)
            if e.dead then return end
        end
    end
    if e.regrow and e.grown then
        e.regrowT = e.regrowT - Game.STEP
        if e.regrowT <= 0 then
            e.layer, e.grown = e.grown.layer, e.grown.up
            if LAYERS[e.layer].lead then e.armored = true end
            if LAYERS[e.layer].shell then
                e.maxShell = LAYERS[e.layer].shell * (e.fortified and 2 or 1)
                e.shell = e.maxShell
            end
            e.regrowT = Game.REGROW_TIME
            self:Emit("regrow", { e = e })
        end
    end
end

local alive = {}                -- the waves with a creature still on the road, reused
function Game:Step()
    self.t = self.t + Game.STEP
    self:SpawnDue()
    -- where everything stood before the step (ox, oy): the screen draws
    -- between there and here, so a 1/30 s step still moves smoothly at 60 fps
    local enemies = self.enemies
    for i = 1, #enemies do
        local e = enemies[i]
        e.ox, e.oy = e.x, e.y
        if not e.dead then self:MoveEnemy(e) end
    end
    self:TreadCaltrops()
    for _, sh in ipairs(self.shots) do sh.ox, sh.oy = sh.x, sh.y end
    self:MoveShots()
    self:ExpireTimers()
    for _, t in ipairs(self.towers) do self:UpdateTower(t) end
    self.viralCd = (self.viralCd or 0) - Game.STEP
    if self.viralCd <= 0 then self.viralCd = 0.15; self:Viral() end
    -- sweep the dead, keeping the order the rest were in
    local n = 0
    for i = 1, #enemies do
        local e = enemies[i]
        if not e.dead then n = n + 1; enemies[n] = e end
    end
    for i = #enemies, n + 1, -1 do enemies[i] = nil end

    -- a wave whose last creature is gone pays out
    local awaiting = self.awaiting
    if awaiting and next(awaiting) then
        wipe(alive)
        for i = 1, n do alive[enemies[i].wave or 0] = true end
        for w in pairs(awaiting) do
            if not alive[w] then
                awaiting[w] = nil
                self:WavePay(w)
            end
        end
    end

    if self.lives <= 0 then
        self.lives = 0
        self.state = "OVER"
        self:Emit("over", { score = self:FinalScore(), wave = self.wave, cleared = self.cleared })
        return
    end
    if #enemies == 0 and #self.spawns == 0 then
        wipe(self.shots)
        wipe(self.delayed)
        self:SweepCaltrops(self.wave)
        self.cleared = self.wave
        self.state = "BUILD"
        if self.wave >= self:WinWave() and not self.freeplay and not self.won then
            self.won = true
            self.livesAtWin = self.lives
            self.flawlessWin = self.flawless
            self.state = "WON"
            self:Emit("won", { score = self:FinalScore(), wave = self.wave })
        else
            self:Emit("clear", { wave = self.wave })
        end
    end
end

function Game:FinalScore() return floor(self.score + self.cleared * 25 * self.diff.score) end

function Game:Update(dt)
    if self.state ~= "WAVE" then return end
    self.stepDebt = self.stepDebt + min(dt, 0.2)
    while self.stepDebt >= Game.STEP and self.state == "WAVE" do
        self.stepDebt = self.stepDebt - Game.STEP
        self:Step()
    end
end

function Game:ContinueFreeplay()
    if self.state ~= "WON" then return end
    self.freeplay = true
    self.state = "BUILD"
end

function Game:Pause()
    if self.state == "OVER" or self.state == "PAUSED" then return end
    self.resumeState, self.state = self.state, "PAUSED"
end

function Game:Resume()
    if self.state == "PAUSED" then self.state = self.resumeState or "BUILD" end
end

------------------------------------------------------------------------
-- Saving: only ever between waves, so a run resumes at the start of the
-- wave it was on.
------------------------------------------------------------------------
function Game:Snapshot()
    local towers = {}
    for _, t in ipairs(self.towers) do
        towers[#towers + 1] = { t.key, floor(t.x * 100 + 0.5) / 100, floor(t.y * 100 + 0.5) / 100, t.a, t.b, t.mode, t.spent, t.pops,
            t.zone and floor(t.zone.x + 0.5) or false, t.zone and floor(t.zone.y + 0.5) or false,
            t.sac or false }
    end
    local caltrops = {}
    for _, p in ipairs(self.caltrops) do
        caltrops[#caltrops + 1] = { p.lane, floor(p.d * 100 + 0.5) / 100, p.left }
    end
    return { map = self.map.key, difficulty = self.diff.key, wave = self.cleared, gold = self.gold, lives = self.lives,
        score = self.score, pops = self.pops, freeplay = self.freeplay, won = self.won, livesAtWin = self.livesAtWin,
        flawless = self.flawless, flawlessWin = self.flawlessWin, towers = towers, caltrops = caltrops }
end

function Game:Restore(snap)
    self:Start({ map = snap.map, difficulty = snap.difficulty, unlocked = self.unlocked, t3 = self.t3 })
    self.wave, self.cleared = snap.wave or 0, snap.wave or 0
    self.gold, self.lives = snap.gold or self.gold, snap.lives or self.lives
    self.score, self.pops = snap.score or 0, snap.pops or 0
    self.freeplay, self.won, self.livesAtWin = snap.freeplay and true or false, snap.won, snap.livesAtWin
    self.flawless, self.flawlessWin = snap.flawless ~= false, snap.flawlessWin
    for _, row in ipairs(snap.towers or {}) do
        local def = TOWER_BY_KEY[row[1]]
        -- a run saved before its map was redrawn: a tower that no longer has
        -- room (the road moved under it) is sold back for all it cost, with a
        -- little slack for spots rounded to whole pixels.
        if def and self:PlaceProblem(row[2], row[3], def.key, 2) then
            self.gold = self.gold + (row[7] or def.cost)
            def = nil
        end
        if def then
            self.nextId = self.nextId + 1
            local t = { id = self.nextId, key = def.key, def = def, x = row[2], y = row[3], a = row[4] or 0, b = row[5] or 0,
                mode = row[6] or "first", spent = row[7] or def.cost, cd = 0, pops = row[8] or 0 }
            self.towers[#self.towers + 1] = t
            if row[9] and row[10] then t.zone = { x = row[9], y = row[10] } end
            t.sac = row[11] or nil
            -- a save from when the merchant kept a bank: pay out what it held
            if row[12] then self.gold = self.gold + row[12] end
        end
    end
    self:Restat()
    for _, t in ipairs(self.towers) do
        if t.s.zone and not t.zone then self:BestZone(t) end
    end
    -- piles laid before the save, waiting for the wave it resumes at
    for _, row in ipairs(snap.caltrops or {}) do
        local e = { lane = row[1], d = row[2], seg = 1 }
        if self.lanes[e.lane] then
            relocate(self, e)
            self.nextId = self.nextId + 1
            self.caltrops[#self.caltrops + 1] = { id = self.nextId, lane = e.lane, d = e.d, x = e.x, y = e.y,
                left = row[3] or Game.CALTROP_POPS, wave = self.wave + 1, hit = {} }
        end
    end
end
