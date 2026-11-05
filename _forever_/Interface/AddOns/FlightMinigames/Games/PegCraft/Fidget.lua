local _, ns = ...
-- Peg'gul's toys: things round the board to click and fiddle with while an orb is in the air, a
-- score is being counted, or you are thinking over a shot. They move art and make a sound, nothing
-- more: no toy ever touches the game, its pegs or its luck.
--
--   the cannon's cogs      flick either side to spin them on their ratchet; spun hard, the cannon
--                          shudders and blows off steam
--   the floor              click a sprocket to crank the chain; crank it hard and the barrel bumps
--                          on its rail. Knock on the barrel and it rocks
--   the orb medallion      flick it to spin it on its socket like a coin; the orbs clack inside
--   the wood               knock on the side rails or the top plate; keep knocking in one spot and
--                          the board rattles, then a bolt works loose and drops onto the tray
--   the field              while you can't shoot, a click puffs dust off the marble and sends a
--                          ripple through the pegs nearby; a peg under the cursor lifts in its setting
--   the tray               a held buff sinks into its slot when pressed and springs back; an empty
--                          slot's lid rattles
--   the charm              the trinket you wear hangs off the plate's lip at the top left: flick it and
--                          it swings on its chain and spins, winding the chain up and unwinding; a
--                          brush past nudges it

local AP = ns.PegCraft
local Game, Media = AP.Game, ns.Media
local M, K = AP.Module, AP.K
local Place = Media.Place

-- The toys' own dice: the game draws on math.random for a solo run's luck, so a toy that rolled
-- there (mid-shot, even) would change what the next shot meets. A small generator of their own.
local seed = (time and time() or 1) % 2147483647 + 1
local function Random()
    seed = (seed * 16807) % 2147483647
    return seed / 2147483647
end


local T = {
    -- the cogs: a flick's push (radians/s), the top speed, the drag (a share per second and a
    -- constant), the speed past which it blows steam and how long it must hold it first
    SPIN_KICK = 7, SPIN_MAX = 46, SPIN_DRAG = 0.9, SPIN_STOP = 1.5, SPIN_HARD = 24, SPIN_HOLD = 0.45,
    TEETH = 12, GEAR_SLACK = 6,     -- (pixels round the cogs that still count as a click on them)
    -- the chain: a crank's push (field units/s at scale 1), its drag, the speed that bumps the barrel
    CRANK_KICK = 150, CRANK_DRAG = 4.5, CRANK_BUMP = 260,
    -- the barrel's rock on its chain: the spring and its damping
    ROCK_W = 26, ROCK_Z = 0.16,
    -- the medallion's spin: how long, and how many half turns
    COIN_TIME = 0.95, COIN_TURNS = 7,
    -- knocking: the window that keeps a streak, how near counts as the same spot, the streak that
    -- rattles the board and the one that pops a bolt (then a rest before the next can)
    KNOCK_KEEP = 1.3, KNOCK_NEAR = 34, KNOCK_RATTLE = 5, KNOCK_BOLT = 9, BOLT_REST = 25,
    -- the bolt: its handle's size (px), how long it lies on the tray, the fastest it can be thrown
    BOLT_GRAB = 16, BOLT_STAY = 10, BOLT_THROW = 1100, BOLT_AIR = 3,


    -- the field: how far a click's ripple reaches (field units), how fast it runs, a peg's shove
    POKE_R = 48, RING_R = 48, POKE_SPEED = 260, POKE_PUSH = 1.2, POKE_GAP = 0.07,
    -- a peg's hop: the arc's time, the bounce's time and height (a share of the arc's), how much it
    -- grows and rises at the top of a full hop, the highest a run of clicks can throw it
    HOP_TIME = 0.3, BOUNCE_TIME = 0.12, BOUNCE = 0.2, HOP_GROW = 0.2, HOP_RISE = 2, HOP_MAX = 1.8,
    -- clicks piling up: energy fades over ENERGY_FADE s; past SHAKE_FROM the peg rattles (px per unit)
    -- the tock as a peg lands: only for a hop at least this high, at most one every LAND_GAP s
    LAND_MIN = 0.2, LAND_GAP = 0.035,
    ENERGY_FADE = 0.5, SHAKE_FROM = 1.6, SHAKE = 1.1,
    -- a peg's lift under the cursor: how much bigger, how fast
    LIFT = 0.13, LIFT_RATE = 9,
    -- a pressed buff: how far it sinks
    PRESS = 2,
    -- a tapped Base or Mult box: its first bulge (a share of a landing score's), how much more each
    -- quick tap adds, the most taps that count, the time a tap waits for the next
    BOX_POP = 0.45, BOX_MORE = 0.15, BOX_MAX = 5, BOX_KEEP = 0.6,
    -- the game moving the toys: a shot's recoil on the cogs, the push each peg lit gives them (and
    -- the most hits can spin them, short of a shudder), a catch's squash of the barrel, the
    -- multiplier at which a tally shakes the rails
    RECOIL = 2.5, HIT_KICK = 1.2, HIT_MAX = 18, CATCH_SQUASH = 2.6, TALLY_SHAKE = 10,
    -- hover: a peg's glint (its star's size, the rest before that peg glints again, how far from the
    -- cursor a peg still catches the light, in field units), the cog's
    -- tick toward a hand (radians/s), a held buff's lean (pixels) and how fast it gets there
    GLINT_SIZE = 9, GLINT_REST = 0.9, GLINT_REACH = 34,
 HOVER_TICK = 2.2, LEAN = 1.2, LEAN_RATE = 8,
    -- the charm you wear: where its chain hangs from, a brush's share of a flick, and of a knock and a shot
    CHARM_X = 24, CHARM_Y = 32, BRUSH = 0.3, CHARM_KNOCK = 0.12, CHARM_SHOT = 0.08,
    -- its size on the board, and where the left wall and the plate's lip cut it off
    CHARM_SCALE = 0.85, CHARM_WALL = 3, CHARM_LIP = 36,
}
local DUST = { 0.62, 0.55, 0.44 }
local STEAM = { 0.86, 0.87, 0.9 }
local BRASS = { 0.72, 0.55, 0.28 }

-- Own sounds, each held back if it played a moment ago (a spinning cog asks every frame).
local lastPlay = {}
local function Play(name, gap)
    local now = GetTime()
    if now - (lastPlay[name] or 0) < (gap or 0.04) then return end
    lastPlay[name] = now
    Media.Play("pegs/sounds/" .. name)
end
-- The game's own sounds, by sound kit, held back the same way.
local function PlayKit(id, gap)
    if not id or (ns.db and ns.db.mute) then return end
    local now = GetTime()
    if now - (lastPlay[id] or 0) < (gap or 0.04) then return end
    lastPlay[id] = now
    PlaySound(id, "SFX")
end
M.PlayKit = PlayKit
-- A tap on the wood and, knocking on, a heavy knock: the game's own recordings of a small wooden
-- thing set down in a bag and of a club striking wood, kept quiet.
local function KnockSound() Play("fid_knock", 0.03) end
local function ThudSound() Play("fid_thud", 0.05) end

local landTake, landAt = 0, 0
local function LandSound()
    local now = GetTime()
    if now - landAt < T.LAND_GAP then return end
    landAt = now
    landTake = landTake % 4 + 1
    Media.Play("pegs/sounds/fid_land" .. landTake)
end

-- the cursor in the container's own pixels, from its top left
local function Cursor(frame)
    local l, t = frame:GetLeft(), frame:GetTop()
    if not (l and t) then return end
    local x, y = GetCursorPosition()
    local s = frame:GetEffectiveScale()
    return x / s - l, t - y / s
end

local function Spring(s, dt, w, z)
    -- a damped spring back to rest: s.x its offset, s.v its speed
    local h = math.min(dt, 0.05)
    s.v = s.v + (-w * w * s.x - 2 * z * w * s.v) * h
    s.x = s.x + s.v * h
end

-- Setup -------------------------------------------------------------------------------

-- After the board is built: the toys' layer (over the floor and orbs, under the menus), the rails'
-- knock zones, and a reset whenever a menu comes up.
local build = M.Build
function M:Build(container)
    build(self, container)
    local f = { parts = {}, jig = {}, lifts = {}, streak = 0, spin = 0, spinV = 0, hard = 0, crank = 0, crankV = 0,
        rock = { x = 0, v = 0 }, tilt = { x = 0, v = 0 }, slots = {}, leans = {} }
    self.fid = f
    -- dust off the rails and a bolt dropping onto the tray go over the window's wood and the tray
    -- as well as the board, so the layer hangs from the window's content (cleared under any menu)
    local host = ns.Window and ns.Window.content or container
    local layer = CreateFrame("Frame", nil, host)
    layer:SetAllPoints(container)
    layer:SetFrameLevel(math.max(self.world:GetFrameLevel() + 44, (self.bar and self.bar:GetFrameLevel() or 0) + 30))
    if host ~= container then
        container:HookScript("OnShow", function() layer:Show() end)
        container:HookScript("OnHide", function() layer:Hide() end)
        layer:SetShown(container:IsShown())
    end
    f.layer = layer
    f.pool = Media.Pool(function() return layer:CreateTexture(nil, "OVERLAY") end, function(t) t:Hide() end)
    -- the side rails lie outside the board, on the window's own wood (their knock zones on the
    -- window's content, as the tray is, coming and going with the board)
    local rail = ns.Table and ns.Table.RAIL or 12
    local plateH = K.ORB_MEDAL + 2
    for _, side in ipairs({ "LEFT", "RIGHT" }) do
        local zone = CreateFrame("Frame", nil, host)
        zone:SetFrameLevel(container:GetFrameLevel() + 5)
        if host ~= container then
            container:HookScript("OnShow", function() zone:Show() end)
            container:HookScript("OnHide", function() zone:Hide() end)
            zone:SetShown(container:IsShown())
        end
        zone:SetPoint("TOP" .. (side == "LEFT" and "RIGHT" or "LEFT"), container, "TOP" .. side, 0, -plateH)
        zone:SetPoint("BOTTOM" .. (side == "LEFT" and "RIGHT" or "LEFT"), container, "BOTTOM" .. side, 0, 0)
        zone:SetWidth(rail)
        zone:EnableMouse(true)
        zone:SetScript("OnMouseDown", function(_, button)
            if button ~= "LeftButton" or self.overlay.current then return end
            local x, y = Cursor(container)
            if x then self:Knock(x, y, true) end
        end)
    end
    self:CharmBuild()
    hooksecurefunc(self.overlay, "Show", function() self:FidgetReset() end)
end

-- Under a menu everything goes back where it was, at once.
function M:FidgetReset()
    local f = self.fid
    if not f then return end
    for i = #f.parts, 1, -1 do f.pool.Release(f.parts[i].tex); f.parts[i] = nil end
    for v, j in pairs(f.jig) do self:JigEnd(v, j) end
    for v in pairs(f.lifts) do v.lift = 0; self:LiftApply(v) end
    wipe(f.lifts)
    for s in pairs(f.leans) do
        s.fidLean, s.fidLeanOn, s.fidLeanX = 0, nil, 0
        if s.icon and not s.fidPress then s.icon:ClearAllPoints(); s.icon:SetAllPoints(); s.icon:SetVertexColor(1, 1, 1) end
    end
    wipe(f.leans)
    f.medalWob = nil

    f.spinV, f.hard, f.crankV, f.coin = 0, 0, 0, nil
    f.rock.x, f.rock.v, f.tilt.x, f.tilt.v = 0, 0, 0, 0
    self.fidBarrel = nil
    if f.bolt then self:BoltGone() end
    self:CannonSteady()
    self:MedalApply(1, 1)
    self:CharmRest()
end

-- What can be shot at the moment (the toys on the open field wait for when it can't).
function M:FidgetIdle()
    local g = self.game
    return g and not self.overlay.current and (self.tally ~= nil or g.state ~= "AIM")
end

-- A click in the board's own frame: true if a toy took it (then no shot is fired).
function M:FidgetClick()
    local f = self.fid
    if not f or self.overlay.current then return end
    local cx, cy = Cursor(self.container)
    if not cx then return end
    local plateH = K.ORB_MEDAL + 2
    -- the Base and Mult boxes
    for _, fill in ipairs({ self.chipsFill, self.multFill }) do
        if self:OverBox(fill, cx, cy) then
            self:PokeBox(fill)
            return true
        end
    end
    -- the charm, wherever it has swung to
    local c = f.charm
    if c:Over(cx, cy) then
        self:FlickCharm(cx - c.x)
        return true
    end
    -- the medallion
    if (cx - K.MEDAL_X) ^ 2 + (cy - K.MEDAL_Y) ^ 2 <= (K.ORB_MEDAL / 2 + 2) ^ 2 then
        self:SpinMedal()
        return true
    end
    -- the cannon and its cogs: the whole round, with a little to spare (a click left of the middle
    -- spins them one way, right of it the other)
    local gx, gy = self:SX(Game.LAUNCH_X), self:SY(Game.LAUNCH_Y)
    local d2 = (cx - gx) ^ 2 + (cy - gy) ^ 2
    local gearR = math.max(K.GEAR_SIZE * K.GEAR2_SCALE, K.CANNON_SIZE) / 2 + T.GEAR_SLACK
    if d2 <= gearR * gearR then
        self:SpinGear(cx < gx and 1 or -1)
        return true
    end
    -- the top plate's bare wood, between the Base x Mult boxes and the wanted mark
    if cy < plateH - 2 and cx > K.FID_PLATE_L and cx < K.BAR_X - 58 and math.abs(cx - gx) > gearR then
        self:Knock(cx, cy, false)
        return true
    end
    -- the floor: the gutter, its chain and sprockets, and the barrel on it (held back while an
    -- active ability waits for its click, and while the Fever's floor is open)
    local g = self.game
    if self.feverDress and self.feverDress.vis then return end
    if g.state == "FLYING" and g.ActivesReady and #g:ActivesReady() > 0 then return end
    local fx, fy = self:FX(cx), self:FY(cy)
    local S = Game.SCALE
    local rimY = Game.BUCKET_Y - Game.BUCKET_H / 2
    if fy < rimY - 4 * S or fy > Game.HEIGHT + 30 * S then return end
    local x0, x1 = Game.WALL_INSET + 6 * S, Game.WIDTH - Game.WALL_INSET - 6 * S
    if fx < x0 - 14 * S or fx > x1 + 14 * S then return end
    local bx = g.bucketX
    if bx and math.abs(fx - bx) <= (g.bucketW or Game.BUCKET_W) / 2 + 6 * S then
        self:KnockBarrel(fx < bx and 1 or -1)
    elseif math.abs(fx - x0) <= 16 * S then
        self:Crank(1)
    elseif math.abs(fx - x1) <= 16 * S then
        self:Crank(-1)
    else
        self:Crank(fx < (bx or Game.WIDTH / 2) and 0.5 or -0.5)
    end
    return true
end

-- Particles in the container's pixels: dust, steam ---------------------------------------

function M:Puff(x, y, color, size, vx, vy, life, alpha, grow, fall)
    local f = self.fid
    local t = f.pool.Acquire()
    t:SetTexture(Media.Tex("glow"))
    t:SetBlendMode("BLEND")
    t:SetVertexColor(color[1], color[2], color[3])
    t:SetSize(size, size)
    Place(t, x, y)
    t:SetAlpha(alpha)
    t:Show()
    f.parts[#f.parts + 1] = { tex = t, x = x, y = y, vx = vx, vy = vy, life = life, age = 0, size = size,
        alpha = alpha, grow = grow or 2, fall = fall or 0 }
end

function M:Dust(x, y, n, spread, up, fall)
    for _ = 1, n do
        local a = Random() * math.pi * 2
        local s = (0.4 + Random() * 0.6) * spread
        self:Puff(x + math.cos(a) * 2, y + math.sin(a) * 2, DUST, 5 + Random() * 4,
            math.cos(a) * s, math.sin(a) * s * 0.6 - (up or 0), 0.45 + Random() * 0.35, 0.32, 2.4, fall)
    end
end

function M:UpdateParts(dt)
    local parts = self.fid.parts
    local i = 1
    while i <= #parts do
        local p = parts[i]
        p.age = p.age + dt
        local q = p.age / p.life
        if q >= 1 then
            self.fid.pool.Release(p.tex)
            parts[i] = parts[#parts]
            parts[#parts] = nil
        else
            p.vy = p.vy + p.fall * dt
            p.vx, p.vy = p.vx * (1 - 2.2 * dt), p.vy * (1 - (p.fall > 0 and 0.5 or 2.2) * dt)
            p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
            local s = p.size * (1 + (p.grow - 1) * q)
            p.tex:SetSize(s, s)
            p.tex:SetAlpha(p.alpha * (1 - q) * math.min(1, q * 8 + 0.3))
            Place(p.tex, p.x, p.y)
            i = i + 1
        end
    end
end

-- The cannon's cogs ------------------------------------------------------------------------

function M:SpinGear(dir)
    local f = self.fid
    f.spinV = math.max(-T.SPIN_MAX, math.min(T.SPIN_MAX, f.spinV + dir * T.SPIN_KICK))
    f.handSpin = true
    Play("fid_ratchet", 0.02)
end

function M:UpdateGear(dt)
    local f = self.fid
    local v = f.spinV
    if v == 0 and f.hard == 0 then return end
    v = v * math.exp(-T.SPIN_DRAG * dt)
    v = v - (v > 0 and 1 or -1) * math.min(math.abs(v), T.SPIN_STOP * dt)
    if math.abs(v) < 0.05 then v = 0 end
    f.spinV = v
    local tooth = 2 * math.pi / T.TEETH
    local before = math.floor(f.spin / tooth)
    f.spin = (f.spin + v * dt) % (2 * math.pi * 4)   -- (a whole turn of both cogs: the back one runs 2.5 times as fast)
    -- (the pawl is only heard when a hand set them going: the game turning them is quiet)
    if v == 0 then f.handSpin = false end
    if f.handSpin and math.floor(f.spin / tooth) ~= before then Play("fid_ratchet", 0.045) end
    self.gearSpin = f.spin
    -- spun hard and kept spinning: the cannon shudders on its mount and blows off steam
    if math.abs(v) > T.SPIN_HARD then f.hard = f.hard + dt else f.hard = math.max(0, f.hard - dt * 2) end
    local x, y = self:SX(Game.LAUNCH_X), self:SY(Game.LAUNCH_Y)
    if f.hard > T.SPIN_HOLD then
        local k = math.min(1, (f.hard - T.SPIN_HOLD) * 2)
        Place(self.mount, x + (Random() - 0.5) * 1.6 * k, y + (Random() - 0.5) * 1.2 * k)
        f.shaking = true
        f.steamT = (f.steamT or 0) + dt
        if f.steamT > 0.05 then
            f.steamT = 0
            local side = Random() < 0.5 and -1 or 1
            local px = x + side * K.GEAR_SIZE * 0.42
            self:Puff(px, K.ORB_MEDAL + 4, STEAM, 6 + Random() * 4, side * (20 + Random() * 30),
                -(18 + Random() * 25), 0.7 + Random() * 0.4, 0.38 * k, 3.2)
        end
        Play("fid_steam", 0.55)
    elseif f.shaking then
        self:CannonSteady()
    end
end

function M:CannonSteady()
    local f = self.fid
    if not (f and f.shaking and self.mount) then return end
    f.shaking = false
    Place(self.mount, self:SX(Game.LAUNCH_X), self:SY(Game.LAUNCH_Y))
end

-- The floor: chain and barrel --------------------------------------------------------------

function M:Crank(dir)
    local f = self.fid
    local S = Game.SCALE
    f.crankV = f.crankV + dir * T.CRANK_KICK * S
    Play("fid_chain", 0.05)
    -- cranked hard: the barrel is jerked along its rail and rocks back
    if math.abs(f.crankV) > T.CRANK_BUMP * S then
        f.rock.v = f.rock.v + (f.crankV > 0 and -1 or 1) * 90
        f.tilt.v = f.tilt.v + (f.crankV > 0 and -1 or 1) * 1.2
        Play("fid_barrel", 0.15)
        f.crankV = f.crankV * 0.55
    end
end

function M:KnockBarrel(dir)
    local f = self.fid
    f.rock.v = f.rock.v + dir * -40
    f.tilt.v = f.tilt.v + 1.6
    Play("fid_barrel", 0.06)
    local g = self.game
    -- a little dust shaken off its rim
    local S = Game.SCALE
    local cx, cy = self:ToPx(g.bucketX, Game.BUCKET_Y - Game.BUCKET_H / 2)
    if cx then self:Dust(cx, cy, 3, 25 * S, 10, 60) end
end

-- a field point in the container's pixels
function M:ToPx(x, y)
    if not (x and y and K.viewZ and K.viewZ ~= 0) then return end
    return (x - K.viewAx) / K.viewZ, (y - K.viewAy) / K.viewZ
end

function M:UpdateFloorToys(dt)
    local f = self.fid
    local fl = self.floor
    if f.crankV ~= 0 and fl then
        local S = Game.SCALE
        f.crank = f.crank + f.crankV * dt
        local period = K.CHAIN_TILE * S * K.CHAIN_TILES / 0.75
        if period > 0 then f.crank = f.crank % period end
        f.crankV = f.crankV * math.exp(-T.CRANK_DRAG * dt)
        if math.abs(f.crankV) < 2 * S then f.crankV = 0 end
        if math.abs(f.crankV) > 70 * S then Play("fid_chain", 0.16) end
        self.fidCrank, self.fidCrankV = f.crank, f.crankV
        fl.drawn = nil
    end
    -- the barrel's rock (an offset along the rail) and its squash, sprung back to rest
    local rock, tilt = f.rock, f.tilt
    if rock.x ~= 0 or rock.v ~= 0 or tilt.x ~= 0 or tilt.v ~= 0 then
        Spring(rock, dt, T.ROCK_W * 0.6, T.ROCK_Z)
        Spring(tilt, dt, T.ROCK_W, T.ROCK_Z)
        if math.abs(rock.x) + math.abs(rock.v) < 0.02 and math.abs(tilt.x) + math.abs(tilt.v) < 0.002 then
            rock.x, rock.v, tilt.x, tilt.v = 0, 0, 0, 0
            self.fidBarrel = nil
        else
            local fb = self.fidBarrel or {}
            fb.x = math.max(-8, math.min(8, rock.x))
            local s = math.max(-0.12, math.min(0.12, tilt.x * 0.05))
            fb.sx, fb.sy = 1 + s, 1 - s
            self.fidBarrel = fb
        end
    end
end

-- The orb medallion --------------------------------------------------------------------------

-- `silent` for the spins it takes by itself (a free orb, a board cleared): only a flick sounds
function M:SpinMedal(silent)
    local f = self.fid
    if f.coin and f.coin < T.COIN_TIME * 0.5 then
        f.coin = math.max(0, f.coin - 0.25)     -- flicked again mid-spin: it keeps going
    else
        f.coin = 0
    end
    f.clacked = silent and true or false
    if not silent then Play("fid_coin", 0.3) end
end

-- the medallion drawn `wide` of its width (a coin seen edge on), `face` its face's brightness
function M:MedalApply(wide, face)
    if not self.medalRing then return end
    local m, r = K.ORB_MEDAL, K.ORB_MEDAL * K.RING_FIT
    self.medalRing:SetSize(math.max(1, r * wide), r)
    if self.medalOrb then
        self.medalOrb:SetSize(math.max(1, (m - 8) * wide), m - 8)
        self.medalOrb:SetVertexColor(face, face, face)
    end
    if self.orbsText then self.orbsText:SetAlpha(math.max(0, (wide - 0.35) / 0.65)) end
end

function M:UpdateMedal(dt)
    local f = self.fid
    if f.medalWob and not f.coin then
        -- knocked: it squashes in its socket and rings back out
        f.medalWob = f.medalWob + dt
        local q = f.medalWob
        if q > 0.4 then
            f.medalWob = nil
            self:MedalApply(1, 1)
        else
            self:MedalApply(1 - 0.14 * math.exp(-q / 0.1) * math.cos(2 * math.pi * 9 * q), 1 - 0.2 * math.exp(-q / 0.08))
        end
    end
    if not f.coin then return end
    f.coin = f.coin + dt
    local q = math.min(1, f.coin / T.COIN_TIME)
    local turn = (1 - (1 - q) ^ 2.4) * T.COIN_TURNS * math.pi    -- fast at first, slowing to rest
    local c = math.cos(turn)
    self:MedalApply(math.abs(c), c < 0 and 0.45 or 1)
    if q > 0.8 and not f.clacked then
        f.clacked = true
        Play("fid_clack", 0.1)
    end
    if q >= 1 then
        f.coin = nil
        self:MedalApply(1, 1)
    end
end

-- The charm ---------------------------------------------------------------------------------

-- The one you wear (Charm.lua, Trinkets.lua), hanging off the plate's lip: none until you've found one.
function M:CharmBuild()
    local f = self.fid
    -- it hangs inside the board: cut off at the left wall and the plate's lip, so it swings in under
    -- them, glow and all (the inner frame only keeps the charm's numbers in the board's own pixels)
    local clip = CreateFrame("Frame", nil, f.layer)
    clip:SetPoint("TOPLEFT", self.container, "TOPLEFT", T.CHARM_WALL, -T.CHARM_LIP)
    clip:SetPoint("BOTTOMRIGHT", self.container, "BOTTOMRIGHT")
    clip:SetClipsChildren(true)
    local hold = CreateFrame("Frame", nil, clip)
    hold:SetAllPoints(self.container)
    f.charm = AP.Charm.New(hold, T.CHARM_X, T.CHARM_Y, T.CHARM_SCALE)
end

function M:FlickCharm(off)
    self.fid.charm:Flick(off)
    Play("fid_coin", 0.12)
end

-- Straight again, wearing what you have on now.
function M:CharmRest()
    local c = self.fid.charm
    -- (it's only ever seen on the board at play: a menu takes it down, and the board puts it back)
    local off = self.overlay.current ~= nil
    self.fid.charmOff = off
    c:Set(not off and AP.Trinkets.WornItem() or nil)
    c:Rest()
end

function M:UpdateCharm(dt)
    local c = self.fid.charm
    if self.overlay.current then return end
    if self.fid.charmOff ~= false then self:CharmRest() end
    local cx, cy = Cursor(self.container)
    if cx then c:Hover(cx, cy, T.BRUSH) end
    c:Update(dt)
end

-- Knocking on the wood -------------------------------------------------------------------------

function M:Knock(x, y, rail)
    local f = self.fid
    local now = GetTime()
    if f.knockAt and now - f.knockAt < T.KNOCK_KEEP and (x - f.knockX) ^ 2 + (y - f.knockY) ^ 2 < T.KNOCK_NEAR ^ 2 then
        f.streak = f.streak + 1
    else
        f.streak = 1
    end
    f.knockAt, f.knockX, f.knockY = now, x, y
    local fall = rail and 160 or 0
    f.charm:Nudge(x < T.CHARM_X and 1 or -1, T.CHARM_KNOCK)
    if f.streak >= T.KNOCK_BOLT and not f.bolt and now - (f.boltAt or -999) > T.BOLT_REST then
        -- the bolt it has been shaking loose comes out
        f.streak = 0
        ThudSound()
        self:Dust(x, y, 7, 50, 15, fall)
        self:PopBolt(x, y, rail)
        return
    end
    if f.streak >= T.KNOCK_RATTLE then
        -- harder: a fist, not a knuckle; the whole table jumps and the pegs rattle in their settings
        ThudSound()
        self:Dust(x, y, 6, 45, 12, fall)
        self:BoardShake(1 + 0.3 * (f.streak - T.KNOCK_RATTLE))
        self:RattleBoard(0.6)
        Play("fid_clack", 0.12)
    else
        KnockSound()
        self:Dust(x, y, 3, 30, 8, fall)
    end
end

-- The loose bolt: a brass head out of the wood, tossed onto the tray, where it rattles flat, sits
-- a while and is gone (its hole in the wood with it). It can be picked up meanwhile and thrown: it
-- flies off the walls and the plate, knocks the pegs it meets and rattles down to the tray again.
function M:PopBolt(x, y, rail)
    local f = self.fid
    local layer = f.layer
    local function Dot(sub, size, r, g, b, a, blend)
        local t = layer:CreateTexture(nil, "OVERLAY", nil, sub)
        t:SetTexture(Media.Tex("dot"))
        t:SetVertexColor(r, g, b)
        t:SetAlpha(a or 1)
        t:SetSize(size, size)
        if blend then t:SetBlendMode(blend) end
        return t
    end
    local b = f.boltParts
    if not b then
        b = {
            hole = Dot(0, 6, 0.04, 0.02, 0.01, 0.9),
            shade = Dot(1, 9, 0, 0, 0, 0.45),
            head = Dot(2, 8, BRASS[1], BRASS[2], BRASS[3]),
            ring = Dot(3, 5, BRASS[1] * 0.7, BRASS[2] * 0.7, BRASS[3] * 0.7),
            shine = Dot(4, 3, 1, 0.95, 0.8, 0.9, "ADD"),
        }
        f.boltParts = b
        -- its handle: a little button that rides with it, for picking it up
        local grab = CreateFrame("Button", nil, layer)
        grab:SetSize(T.BOLT_GRAB, T.BOLT_GRAB)
        grab:SetFrameLevel(layer:GetFrameLevel() + 1)
        grab:RegisterForClicks("LeftButtonUp")
        grab:SetScript("OnMouseDown", function(_, button) if button == "LeftButton" then self:GrabBolt() end end)
        grab:SetScript("OnMouseUp", function() self:ThrowBolt() end)
        grab:Hide()
        b.grab = grab
    end
    local inward = rail and (x < self.container:GetWidth() / 2 and 1 or -1) or (Random() < 0.5 and -1 or 1)
    f.bolt = { x = x, y = y, vx = inward * (35 + Random() * 30), vy = -150 - Random() * 50, hops = 0, rest = 0,
        hx = x, hy = y, life = 0 }
    for k, t in pairs(b) do if k ~= "grab" then t:SetAlpha(t == b.shade and 0.45 or t == b.hole and 0.9 or 1) end; t:Show() end
    Place(b.hole, x, y)
    f.boltAt = GetTime()
    Play("fid_bolt", 0.1)
end

function M:GrabBolt()
    local f = self.fid
    local bolt = f.bolt
    if not bolt then return end
    bolt.held, bolt.rest, bolt.hops, bolt.air = true, 0, 0, 0
    bolt.vx, bolt.vy = 0, 0
    PlayKit(1191, 0.1)      -- picking up a small metal thing, as from the bags
end

function M:ThrowBolt()
    local f = self.fid
    local bolt = f.bolt
    if not (bolt and bolt.held) then return end
    bolt.held = false
    local v = math.sqrt(bolt.vx * bolt.vx + bolt.vy * bolt.vy)
    if v > T.BOLT_THROW then bolt.vx, bolt.vy = bolt.vx * T.BOLT_THROW / v, bolt.vy * T.BOLT_THROW / v end
end

-- the bolt meets the pegs it passes (in the field's own units): it glances off, they hop
function M:BoltPegs(bolt)
    local z = K.viewZ or 1
    local fx, fy = self:FX(bolt.x), self:FY(bolt.y)
    local reach = Game.PEG_R + 4 * z
    for _, p in ipairs(self.shown or {}) do
        if p.v and not p.gone and not p.v.popping then
            local dx, dy = fx - p.x, fy - p.y
            local d2 = dx * dx + dy * dy
            if d2 < reach * reach and d2 > 0.01 then
                local d = math.sqrt(d2)
                local nx, ny = dx / d, dy / d
                local dot = bolt.vx * nx + bolt.vy * ny
                if dot < 0 then
                    bolt.vx, bolt.vy = (bolt.vx - 2 * dot * nx) * 0.6, (bolt.vy - 2 * dot * ny) * 0.6
                    local push = (reach - d) / z
                    bolt.x, bolt.y = bolt.x + nx * push, bolt.y + ny * push
                    self:Jig(p, math.min(1, -dot / 300), -nx * 0.8, -ny * 0.8, 0, 1)
                    PlayKit(1213, 0.07)     -- small metal set down
                end
            end
        end
    end
end

function M:UpdateBolt(dt)
    local f = self.fid
    local bolt = f.bolt
    if not bolt then return end
    local b = f.boltParts
    bolt.life = bolt.life + dt
    local c = self.container
    local floor = c:GetHeight() + 5     -- the tray's top strip
    if bolt.held then
        -- in the hand: it follows the cursor, keeping its speed for the throw
        local x, y = Cursor(c)
        if x and dt > 0 then
            local vx, vy = (x - bolt.x) / dt, (y - bolt.y) / dt
            bolt.vx, bolt.vy = bolt.vx + (vx - bolt.vx) * 0.5, bolt.vy + (vy - bolt.vy) * 0.5
            bolt.x, bolt.y = x, y
        end
        if not IsMouseButtonDown("LeftButton") then self:ThrowBolt() end
    elseif bolt.hops < 3 then
        bolt.vy = bolt.vy + 900 * dt
        bolt.x, bolt.y = bolt.x + bolt.vx * dt, bolt.y + bolt.vy * dt
        -- the side rails and the top plate turn it back
        local w, top = c:GetWidth(), K.ORB_MEDAL + 2
        if (bolt.x < 3 and bolt.vx < 0) or (bolt.x > w - 3 and bolt.vx > 0) then
            bolt.vx = -bolt.vx * 0.55
            bolt.x = math.max(3, math.min(w - 3, bolt.x))
            if math.abs(bolt.vx) > 60 then KnockSound() end
        end
        if bolt.y < top and bolt.vy < 0 and bolt.x > 0 and bolt.x < w then
            bolt.vy, bolt.y = -bolt.vy * 0.5, top
            if math.abs(bolt.vy) > 60 then KnockSound() end
        end
        -- (a bolt still in the air after a few seconds has found a perch: it drops through to the tray)
        bolt.air = (bolt.air or 0) + dt
        if bolt.y < c:GetHeight() and bolt.air < T.BOLT_AIR then self:BoltPegs(bolt) end
        if bolt.y >= floor and bolt.vy > 0 then
            bolt.y = floor
            bolt.hops = bolt.hops + 1
            bolt.vy = -bolt.vy * 0.32
            bolt.vx = bolt.vx * 0.5
            if bolt.hops == 1 then Play("fid_boltland", 0.1) end
            if bolt.hops >= 3 then bolt.vy, bolt.vx = 0, 0 end
        end
    else
        bolt.rest = bolt.rest + dt
    end
    b.grab:ClearAllPoints()
    b.grab:SetPoint("CENTER", b.grab:GetParent(), "TOPLEFT", bolt.x, -bolt.y)
    local up = math.max(0, floor - bolt.y)
    Place(b.head, bolt.x, bolt.y)
    Place(b.ring, bolt.x, bolt.y)
    Place(b.shine, bolt.x - 1.5, bolt.y - 1.5)
    Place(b.shade, bolt.x + 1 + up * 0.04, math.min(floor, bolt.y) + 2 + up * 0.08)
    b.shade:SetAlpha(0.45 * math.max(0.2, 1 - up / 140))
    -- it lies a while on the tray, then fades (and the wood's hole closes up with it)
    local fade = math.max(0, bolt.rest - T.BOLT_STAY) / 1.2
    if fade > 0 then
        for k, t in pairs(b) do
            if k ~= "grab" then t:SetAlpha((t == b.shade and 0.45 or t == b.hole and 0.9 or 1) * math.max(0, 1 - fade)) end
        end
    end
    if fade >= 1 then self:BoltGone() end
end

function M:BoltGone()
    local f = self.fid
    f.bolt = nil
    for _, t in pairs(f.boltParts or {}) do t:Hide() end
end

-- The field: dust, ripples, rattling pegs ------------------------------------------------------

function M:Poke(x, y)
    local f = self.fid
    if not f then return end
    if not x then x, y = self:CursorOnField() end
    if not x then return end
    local now = GetTime()
    if now - (f.pokeAt or 0) < T.POKE_GAP then return end
    f.pokeAt = now
    -- dust off the marble, and a faint ring running out through it
    local cx, cy = self:ToPx(x, y)
    if cx then self:Dust(cx, cy, 4, 32, 4) end
    local ring = self.fxPool.Acquire()
    ring:SetTexture(Media.Tex("ring"))
    ring:SetBlendMode("BLEND")
    ring:SetVertexColor(DUST[1], DUST[2], DUST[3])
    Place(ring, x, y)
    ring:Show()
    self:AddEffect(function(e)
        local q = e.t / (T.RING_R / T.POKE_SPEED)
        if q >= 1 then self.fxPool.Release(ring); return false end
        local s = 4 + 2 * T.RING_R * q
        ring:SetSize(s, s)
        ring:SetAlpha(0.22 * (1 - q) ^ 1.5)
        return true
    end, nil, true)
    -- the pegs it passes rock in their settings, nearest first
    local movers = {}
    for _, p in ipairs(self.game.movers or {}) do movers[p] = true end
    local any
    for _, p in ipairs(self.shown or {}) do
        local v = p.v
        if v and not p.gone and not v.popping and not movers[p] then
            local dx, dy = p.x - x, p.y - y
            local d = math.sqrt(dx * dx + dy * dy)
            if d < T.POKE_R then
                local k = 1 - d / T.POKE_R
                local ux, uy = d > 0.5 and dx / d or 0, d > 0.5 and dy / d or 1
                self:Jig(p, k, ux * T.POKE_PUSH * k, uy * T.POKE_PUSH * k, d / T.POKE_SPEED, k)
                any = true
            end
        end
    end
    if any then Play("fid_peg", 0.06) end
end

-- Every peg on the board jumps and rattles (a fist on the table).
function M:RattleBoard(amp)
    local movers = {}
    for _, p in ipairs(self.game.movers or {}) do movers[p] = true end
    for _, p in ipairs(self.shown or {}) do
        if p.v and not p.gone and not p.v.popping and not movers[p] then
            self:Jig(p, 0.35 * amp, 0, 0, Random() * 0.08, 2.2)
        end
    end
end

-- A peg hops: lifted `h` (1 = a full hop) toward you, drifting (ox, oy) at the top, after `delay`
-- seconds; it falls back into its setting and settles with one small bounce. Hops on a peg already
-- in the air carry on from where it is, higher. `energy` builds with clicks close together, and only
-- past T.SHAKE_FROM does the peg start to rattle about as well.
function M:Jig(p, h, ox, oy, delay, energy)
    local f = self.fid
    local v = p.v
    local j = f.jig[v]
    if j and j.t >= 0 then
        local cur = v.hopH or 0
        j.h = math.min(T.HOP_MAX, math.max(h, cur) + 0.4 * h)
        j.ox, j.oy = j.ox + ox * 0.5, j.oy + oy * 0.5
        j.energy = j.energy + (energy or 1)
        -- rejoin the new arc where it is as high as the peg is now (rising), so nothing snaps
        j.t = T.HOP_TIME * (1 - math.sqrt(math.max(0, 1 - cur / j.h))) / 2
        j.landed = false
    else
        f.jig[v] = { p = p, h = h, ox = ox, oy = oy, energy = energy or 1, t = -(delay or 0) }
    end
end

-- a hop's height at time t: one arc, then a bounce a fifth as high
local function HopHeight(t, h)
    local D, B = T.HOP_TIME, T.BOUNCE_TIME
    if t < D then local u = t / D; return h * 4 * u * (1 - u) end
    if t < D + B then local u = (t - D) / B; return h * T.BOUNCE * 4 * u * (1 - u) end
    return nil
end

-- A peg's pieces, lifted `lift` off the board and shoved (dx, dy), turned `da`: the peg grows toward
-- you and rises a touch, its shadows stay on the board, falling further behind and fainter (its
-- glow and rings stay put: they are light).
function M:JigPlace(p, v, dx, dy, da)
    local face = v.brick and v.tex or v.gem
    local hh = v.hopH or 0
    local x, y = p.x + dx, p.y + dy - T.HOP_RISE * hh
    Place(face, x, y)
    Place(v.socket, x, y)
    Place(v.shade, p.x + dx + 1 + 2.5 * hh, p.y + dy + 1.5 + 4 * hh)
    if v.blob:IsShown() then Place(v.blob, p.x + dx + 1 + 2 * hh, p.y + dy + 4.5 + 3 * hh) end
    if v.rim:IsShown() then Place(v.rim, x, y) end
    if v.brick then
        local a = K.PegFace(p) + da
        v.tex:SetRotation(a); v.socket:SetRotation(a); v.shade:SetRotation(a); v.rim:SetRotation(a)
    end
end

function M:JigEnd(v, j)
    self.fid.jig[v] = nil
    local p = j.p
    v.hopH = 0
    if p.v ~= v or p.gone or v.popping then return end
    self:JigPlace(p, v, 0, 0, 0)
    self:LiftApply(v)
end

function M:UpdateJigs(dt)
    for v, j in pairs(self.fid.jig) do
        j.t = j.t + dt
        j.energy = j.energy * math.exp(-dt / T.ENERGY_FADE)
        local p = j.p
        if p.v ~= v or p.gone or v.popping then
            self.fid.jig[v] = nil
            v.hopH = 0
        elseif j.t >= 0 then
            local hh = HopHeight(j.t, j.h)
            -- touching down: the peg drops back into its setting with a tock (pegs landing one after
            -- another patter, held to one at a time so a whole board doesn't roar)
            if j.t >= T.HOP_TIME and not j.landed then
                j.landed = true
                if j.h >= T.LAND_MIN then LandSound() end
            end
            if not hh then
                self:JigEnd(v, j)
            else
                v.hopH = hh
                local k = hh / math.max(0.01, j.h)
                -- lots of clicks: it rattles about in the air as well
                local sx, sy, sr = 0, 0, 0
                local shake = math.max(0, j.energy - T.SHAKE_FROM) * T.SHAKE
                if shake > 0 then
                    sx = (Random() - 0.5) * 2 * shake
                    sy = (Random() - 0.5) * 2 * shake
                    sr = (Random() - 0.5) * 0.05 * shake
                end
                self:JigPlace(p, v, j.ox * k + sx, j.oy * k + sy, sr)
                self:LiftApply(v)
            end
        end
    end
end

-- A peg's size and shadows, lifted under the cursor and/or mid-hop: bigger, its shadow fainter
-- and spread wider.
function M:LiftApply(v)
    local face = v.brick and v.tex or v.gem
    local fs, ss = v.brick and v.size or K.GEM_SIZE, v.size
    if not (fs and ss) then return end
    local up = T.LIFT * (v.lift or 0) + T.HOP_GROW * (v.hopH or 0)
    local k = 1 + up
    local l = up / T.LIFT       -- 1 = a full hover lift
    face:SetSize(fs * k, fs * k)
    v.socket:SetSize(ss * k, ss * k)
    v.shade:SetSize(ss * 1.02 * k, ss * 1.02 * k)
    v.shade:SetAlpha(0.38 * math.max(0.3, 1 - 0.35 * l))
    v.blob:SetSize(ss * 1.9 * (1 + 0.3 * l), ss * 1.9 * (1 + 0.3 * l))
    v.blob:SetAlpha(0.75 * math.max(0.3, 1 - 0.4 * l))
    if v.brick and v.shine then v.shine:SetSize(ss * k, ss * k) end
end

function M:UpdateLifts(dt)
    local f = self.fid
    local want
    if self:FidgetIdle() then
        local x, y = self:CursorOnField()
        if x then
            local best = (Game.PEG_R + 4) ^ 2
            for _, p in ipairs(self.shown or {}) do
                local v = p.v
                if v and not p.gone and not v.popping then
                    local dx, dy = x - p.x, y - p.y
                    local d2
                    if v.brick and p.angle then
                        -- along the brick and across it
                        local c, s = math.cos(p.angle), math.sin(p.angle)
                        local along, across = dx * c + dy * s, -dx * s + dy * c
                        local half = (v.len or Game.BRICK_LEN) / 2
                        along = math.max(0, math.abs(along) - half)
                        d2 = along * along + across * across
                    else
                        d2 = dx * dx + dy * dy
                    end
                    if d2 < best then best, want = d2, v end
                end
            end
        end
    end
    if want and not f.lifts[want] then
        f.lifts[want] = true
        want.lift, want.liftPunch = want.lift or 0, want.punch
        Play("fid_peg", 0.12)
    end
    for v in pairs(f.lifts) do
        -- a struck peg drops back at once (its own punch takes over)
        if v.punch ~= v.liftPunch or v.popping then
            v.lift = 0
            f.lifts[v] = nil
        else
            local to = v == want and 1 or 0
            local step = T.LIFT_RATE * dt
            v.lift = to > v.lift and math.min(to, v.lift + step) or math.max(to, v.lift - step)
            self:LiftApply(v)
            if v.lift == 0 and to == 0 then f.lifts[v] = nil end
        end
    end
end

-- Hover: the board notices the hand before it clicks ---------------------------------------------

-- Pegs near the cursor as it sweeps past catch the light: a small star turns on each face, bigger
-- and brighter the nearer the cursor (each peg once in a while, only while the cursor is moving).
function M:HoverGlints()
    local f = self.fid
    local x, y = self:CursorOnField()
    if not x or self.overlay.current then f.hoverX = nil return end
    local px, py = f.hoverX, f.hoverY
    f.hoverX, f.hoverY = x, y
    if not px or (x - px) ^ 2 + (y - py) ^ 2 < 1 then return end
    local now = GetTime()
    local reach = T.GLINT_REACH * Game.SCALE
    for _, p in ipairs(self.shown or {}) do
        local d2 = (p.x - x) ^ 2 + (p.y - y) ^ 2
        if p.v and not p.gone and not p.lit and d2 <= reach * reach and now - (p.fidGlint or 0) > T.GLINT_REST then
            p.fidGlint = now
            local near = 1 - math.sqrt(d2) / reach
            local big, bright = T.GLINT_SIZE * (0.55 + 0.45 * near), 0.45 + 0.45 * near
            local tex = self.fxPool.Acquire()
            tex:SetTexture("Interface\\Cooldown\\star4")
            tex:SetBlendMode("ADD")
            tex:SetVertexColor(1, 0.97, 0.88)
            Place(tex, p.x - K.GEM_SIZE * 0.18, p.y - K.GEM_SIZE * 0.18)
            tex:Show()
            self:AddEffect(function(e)
                local q = e.t / 0.35
                if q >= 1 or p.gone then tex:SetRotation(0); self.fxPool.Release(tex); return false end
                local s = big * math.sin(q * math.pi)
                tex:SetSize(s + 0.5, s + 0.5)
                tex:SetRotation(q * 1.4)
                tex:SetAlpha(bright * math.sin(q * math.pi))
                return true
            end, nil, true)
        end
    end
end

-- The cog notices a hand coming near: it eases a tooth toward it as the cursor comes onto it
-- (silently: the pawl is only heard for a click).
function M:HoverGear()
    local f = self.fid
    local cx, cy = Cursor(self.container)
    local inside
    if cx and not self.overlay.current and self.container:IsMouseOver() then
        local gx, gy = self:SX(Game.LAUNCH_X), self:SY(Game.LAUNCH_Y)
        local r = math.max(K.GEAR_SIZE * K.GEAR2_SCALE, K.CANNON_SIZE) / 2 + T.GEAR_SLACK
        inside = (cx - gx) ^ 2 + (cy - gy) ^ 2 <= r * r and (cx < gx and 1 or -1)
    end
    if inside and not f.gearHover and math.abs(f.spinV) < 1 then
        f.spinV = f.spinV + inside * T.HOVER_TICK
    end
    f.gearHover = inside
end

-- A held buff under the cursor rises a touch out of its slot and leans toward the hand.
function M:LeanSlot(s, on)
    local f = self.fid
    if not (f and s.key and s.icon) then return end
    s.fidLeanOn = on
    f.leans[s] = true
end

function M:UpdateLeans(dt)
    local f = self.fid
    for s in pairs(f.leans) do
        local k = s.fidLean or 0
        local to = s.fidLeanOn and s.key and 1 or 0
        local step = T.LEAN_RATE * dt
        k = to > k and math.min(to, k + step) or math.max(to, k - step)
        s.fidLean = k
        if not s.fidPress and s.icon then
            if k == 0 then
                s.icon:ClearAllPoints(); s.icon:SetAllPoints(); s.icon:SetVertexColor(1, 1, 1)
            else
                local ox = 0
                local x = Cursor(s)
                if x and s.fidLeanOn then ox = math.max(-1, math.min(1, x / s:GetWidth() * 2 - 1)) * T.LEAN end
                s.fidLeanX = (s.fidLeanX or 0) + (ox - (s.fidLeanX or 0)) * math.min(1, dt * 12)
                self:SlotApply(s, -T.LEAN * k, s.fidLeanX * k, 1)
            end
        end
        if k == 0 and to == 0 then f.leans[s] = nil; s.fidLeanX = 0 end
    end
end

-- The tray ------------------------------------------------------------------------------------

local barSlot = M.BarSlot
function M:BarSlot(i)
    local had = self.barSlots[i]
    local s = barSlot(self, i)
    if not had then
        s:HookScript("OnMouseDown", function(b, button) if button == "LeftButton" then self:PressSlot(b) end end)
        s:HookScript("OnMouseUp", function(b, button) if button == "LeftButton" then self:ReleaseSlot(b) end end)
        s:HookScript("OnEnter", function(b) self:LeanSlot(b, true) end)
        s:HookScript("OnLeave", function(b) self:LeanSlot(b, false) end)
    end
    return s
end

-- a buff pressed into its slot sounds as the bags do putting down a thing of its worth: cloth,
-- wood, a gem, a ring, heavy metal; the rarer it is, the deeper it sinks and the longer it wobbles,
-- and an epic or legendary breathes out motes of its colour
local PRESS_KIT = { common = 1202, uncommon = 1217, rare = 1204, epic = 1210, legendary = 1207 }
local PRESS_DEPTH = { common = 1, uncommon = 1.1, rare = 1.2, epic = 1.35, legendary = 1.5 }

-- The Base x Mult boxes ------------------------------------------------------------------------
-- Tapped, a box bulges and its number punches as when a score lands, a few motes of its colour
-- puff off it, and it gives a soft wooden click (every tap, however fast). Tapped quickly, each tap
-- bulges it more; tapping one and then the other lights the x between them.
local BOX_MOTE = { base = { 0.35, 0.6, 1 }, mult = { 1, 0.35, 0.3 } }

function M:OverBox(fill, cx, cy)
    if not (fill and fill:IsShown() and self.multBoxesShown) then return end
    local c = self.container
    local l, b, w, h = fill:GetRect()
    local cl, ct = c:GetLeft(), c:GetTop()
    if not (l and cl) then return end
    local k = fill:GetEffectiveScale() / c:GetEffectiveScale()
    local x0, y0 = l * k - cl, ct - (b + h) * k
    return cx >= x0 - 2 and cx <= x0 + w * k + 2 and cy >= y0 - 2 and cy <= y0 + h * k + 2
end

function M:PokeBox(fill)
    local f = self.fid
    local which = fill == self.multFill and "mult" or "base"
    local now = GetTime()
    local last = f.boxTap
    f.boxStreak = (last and now - last.at < T.BOX_KEEP and last.which == which) and math.min(T.BOX_MAX, f.boxStreak + 1) or 1
    if last and last.which ~= which and now - last.at < T.BOX_KEEP then self.timesPop = 1 end
    f.boxTap = { which = which, at = now }
    local pop = math.min(1, T.BOX_POP + T.BOX_MORE * (f.boxStreak - 1))
    if which == "mult" then self.multPop = math.max(self.multPop or 0, pop)
    else self.basePop = math.max(self.basePop or 0, pop) end
    Play("fid_box", 0.02)
    local x, y = self:FramePx(fill)
    if x then
        for i = 1, 2 + f.boxStreak do
            local a = -math.pi / 2 + (Random() - 0.5) * 2.4
            self:Puff(x + (Random() - 0.5) * 20, y - 4, BOX_MOTE[which], 3 + Random() * 2,
                math.cos(a) * 30, math.sin(a) * 26 - 10, 0.45 + Random() * 0.25, 0.6, 1.4)
        end
    end
end

-- the middle of a frame in the board's own pixels (the toys' layer)
function M:FramePx(frame)
    local c = self.container
    local l, b, w, h = frame:GetRect()
    local cl, ct = c:GetLeft(), c:GetTop()
    if not (l and cl) then return end
    local k = frame:GetEffectiveScale() / c:GetEffectiveScale()
    return (l + w / 2) * k - cl, ct - (b + h / 2) * k
end

function M:PressSlot(s)
    local f = self.fid
    if not f then return end
    if s.key and s.icon then
        local def = Game.BUFF_BY_KEY and Game.BUFF_BY_KEY[s.key]
        local rarity = def and def.rarity or "common"
        local depth = PRESS_DEPTH[rarity] or 1
        s.fidPress = { down = true, t = 0, depth = depth }
        f.slots[s] = true
        if PRESS_KIT[rarity] then PlayKit(PRESS_KIT[rarity], 0.03) else Play("fid_press", 0.03) end
        self:SlotApply(s, T.PRESS * depth, 0, 0.72)
        if rarity == "epic" or rarity == "legendary" then
            local x, y = self:FramePx(s)
            local col = K.RARITY_COLORS and K.RARITY_COLORS[rarity]
            if x and col then
                for i = 1, rarity == "legendary" and 9 or 5 do
                    local a = (i / 9 + Random() * 0.1) * math.pi * 2
                    self:Puff(x + math.cos(a) * 10, y + math.sin(a) * 10, col, 4 + Random() * 3,
                        math.cos(a) * 26, math.sin(a) * 18 - 22, 0.5 + Random() * 0.3, 0.55, 1.6)
                end
            end
        end
    else
        -- an empty (or locked) slot: its lid rattles in the cut
        s.fidPress = { rattle = true, t = 0 }
        f.slots[s] = true
        Play(s.lock and s.lock:IsShown() and "fid_ratchet" or "fid_peg", 0.05)
    end
end

function M:ReleaseSlot(s)
    local p = s.fidPress
    if p and p.down then p.down, p.t = false, 0 end
end

-- the icon sunk `inset` into its slot, shoved `ox` across, at `shade` brightness
function M:SlotApply(s, inset, ox, shade)
    local icon = s.icon
    icon:ClearAllPoints()
    icon:SetPoint("TOPLEFT", s, "TOPLEFT", inset + ox, -inset - inset * 0.4)
    icon:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", -inset + ox, inset - inset * 0.4)
    icon:SetVertexColor(shade, shade, shade)
end

function M:UpdateSlots(dt)
    local f = self.fid
    for s in pairs(f.slots) do
        local p = s.fidPress
        if not p then
            f.slots[s] = nil
        elseif p.rattle then
            p.t = p.t + dt
            local art = s.lock and s.lock:IsShown() and s.lock or s.slotArt
            local ox = math.exp(-p.t / 0.07) * math.sin(2 * math.pi * 22 * p.t) * 1.4
            art:ClearAllPoints()
            art:SetPoint("CENTER", s, "CENTER", ox, art == s.slotArt and 0 or 0)
            if p.t > 0.3 then
                art:ClearAllPoints(); art:SetPoint("CENTER")
                s.fidPress, f.slots[s] = nil, nil
            end
        elseif p.down then
            if not IsMouseButtonDown("LeftButton") then p.down, p.t = false, 0 end
        else
            -- let go: it springs up past flush, wobbles and settles
            p.t = p.t + dt
            local d = p.depth or 1
            local e = math.exp(-p.t / (0.09 * d))
            local inset = T.PRESS * d * e * math.cos(2 * math.pi * 7 * p.t)
            local ox = math.exp(-p.t / (0.12 * d)) * math.sin(2 * math.pi * 10 * p.t) * 1.1 * d
            if not s.icon or p.t > 0.45 * d then
                if s.icon then s.icon:ClearAllPoints(); s.icon:SetAllPoints(); s.icon:SetVertexColor(1, 1, 1) end
                s.fidPress, f.slots[s] = nil, nil
            else
                self:SlotApply(s, inset, ox, 1 - 0.28 * math.max(0, inset / (T.PRESS * d)))
            end
        end
    end
end

-- The shop and the end screen ---------------------------------------------------------------------
-- In the shop the orbs' medallion spins like a coin, Reroll's arrows whirl round (or, with nothing
-- to pay with, jam with a clank), and a card's icon sinks as it's pressed. On the end screen the
-- final score and the Cogs' total hop when tapped, the Cogs with a jingle.

local menuToys = {}       -- what is moving: [key] = function(t) returning false when done
local menuDriver
local function Animate(key, fn)
    menuToys[key] = { fn = fn, t = 0 }
    if not menuDriver then
        menuDriver = CreateFrame("Frame")
        menuDriver:SetScript("OnUpdate", function(_, dt)
            for k, a in pairs(menuToys) do
                a.t = a.t + math.min(dt, 0.1)
                if a.fn(a.t) == false then menuToys[k] = nil end
            end
        end)
    end
end

-- a region hops up and settles back where it was (where it is now, unless it is mid-hop)
local function Hop(region, height)
    if not menuToys[region] then region.fidHome = { region:GetPoint(1) } end

    local p, rel, rp, x, y = unpack(region.fidHome)
    if not p then return end
    Animate(region, function(t)
        local q = t / 0.4
        local up = q < 1 and height * math.abs(math.sin(q * math.pi * 2)) * (1 - q) or 0
        region:ClearAllPoints()
        region:SetPoint(p, rel, rp, x, y + up)
        return q < 1
    end)
end

function M:ShopToys(page)
    local toys = page.toys
    if not toys or toys.fid then return end
    toys.fid = true
    -- the medallion: a coin spun on the counter
    local art = {}
    for i, t in ipairs(toys.medalArt) do art[i] = { t, t:GetWidth(), t:GetHeight() } end
    toys.medal:SetScript("OnMouseDown", function()
        PlayKit(120, 0.3)       -- the loot window's coins
        Animate(toys.medal, function(t)
            local q = math.min(1, t / T.COIN_TIME)
            local turn = (1 - (1 - q) ^ 2.4) * T.COIN_TURNS * math.pi
            local wide = math.abs(math.cos(turn))
            for _, a in ipairs(art) do a[1]:SetSize(math.max(1, a[2] * wide), a[3]) end
            return q < 1
        end)
    end)
    -- Reroll: the arrows whirl one turn, or jam
    local arrows = toys.arrows
    toys.reroll:HookScript("OnMouseDown", function(b)
        local jam = not b:IsEnabled()
        if jam then PlayKit(4816, 0.3) end      -- a metal lever, stuck
        Animate(arrows, function(t)
            if jam then
                arrows:SetRotation(0.3 * math.exp(-t / 0.08) * math.sin(2 * math.pi * 14 * t))
                return t < 0.35
            end
            local q = math.min(1, t / 0.45)
            arrows:SetRotation(-(1 - (1 - q) ^ 3) * 2 * math.pi)
            return q < 1
        end)
    end)
    -- the cards: the icon sinks under the press and springs back up
    for _, card in ipairs(toys.cards or {}) do
        local icon = card.icon
        local home = { icon:GetPoint(1) }
        local function Sink(d, shade)
            icon:ClearAllPoints()
            icon:SetPoint(home[1], home[2], home[3], home[4], home[5] - d)
            icon:SetVertexColor(shade, shade, shade)
        end
        card:HookScript("OnMouseDown", function()
            menuToys[icon] = nil
            Sink(T.PRESS, 0.75)
        end)
        card:HookScript("OnMouseUp", function()
            Animate(icon, function(t)
                local q = t / 0.35
                if q >= 1 then Sink(0, 1) return false end
                local d = T.PRESS * math.exp(-t / 0.07) * math.cos(2 * math.pi * 6 * t)
                Sink(d, 1 - 0.25 * math.max(0, d / T.PRESS))
                return true
            end)
        end)
    end
end

function M:OverToys(over)
    local toys = over.toys
    if not toys or toys.fid then return end
    toys.fid = true
    local tap = CreateFrame("Button", nil, over)
    tap:SetAllPoints(toys.final)
    tap:SetScript("OnEnter", function(f)
        local whole = ns.FullIfShort(toys.points)
        if not whole then return end
        GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
        GameTooltip:SetText(whole, 1, 0.82, 0)
        GameTooltip:Show()
    end)
    tap:SetScript("OnLeave", function() GameTooltip:Hide() end)
    tap:SetScript("OnMouseDown", function()
        KnockSound()
        Hop(toys.final, 5)
    end)
    local cogs = toys.cogTotal
    cogs:EnableMouse(true)
    cogs:SetScript("OnMouseDown", function()
        if (cogs.value:GetText() or "") == "" then return end
        PlayKit(120, 0.25)
        Hop(cogs, 4)
    end)
end

local createBuffsPage = M.CreateBuffsPage
function M:CreateBuffsPage(...)
    local r = createBuffsPage(self, ...)
    local page = self.overlay.pages and self.overlay.pages.buffs
    if page then self:ShopToys(page) end
    return r
end

local createPages = M.CreatePages
function M:CreatePages(...)
    local r = createPages(self, ...)
    local over = self.overlay.pages and self.overlay.pages.over
    if over then self:OverToys(over) end
    return r
end

-- The board feels the game ------------------------------------------------------------------------

-- No click needed: the frame answers what happens on the field. A shot's recoil turns the cogs a
-- little; every few pegs lit the cog counts a tooth; a catch thumps the barrel down on its chain; an
-- orb lost knocks the medallion, a free orb spins it; the Fever spins the cogs till they blow
-- steam and cranks the chain; a big tally shakes dust out of the rails' bolts.

local onEvent = M.OnGameEvent
function M:OnGameEvent(name, data)
    onEvent(self, name, data)
    if self.fid then self:FidgetEvent(name, data or {}) end
end

function M:FidgetEvent(name, data)
    local f = self.fid
    -- the game turning the cogs hushes the pawl, even on cogs a click set going
    if name == "shoot" or name == "hit" or name == "levelClear" or name == "fever" then f.handSpin = false end
    if name == "shoot" then
        f.spinV = f.spinV + ((data.angle or 0) < 0 and 1 or -1) * T.RECOIL
        f.charm:Nudge((data.angle or 0) < 0 and 1 or -1, T.CHARM_SHOT)
    elseif name == "hit" then
        -- each peg lit pushes the cogs on the way they're already turning, so a run of hits
        -- winds them up
        local v = f.spinV
        if math.abs(v) < T.HIT_MAX then
            f.spinV = (v < 0 and -1 or 1) * math.min(T.HIT_MAX, math.abs(v) + T.HIT_KICK)
        end
    elseif name == "bucket" then
        f.tilt.v = f.tilt.v + T.CATCH_SQUASH
        f.rock.v = f.rock.v + (Random() - 0.5) * 30
    elseif name == "lost" then
        f.medalWob = 0          -- silent: its glass clack read as a click on the gutter's thunk
    elseif name == "free" or name == "levelClear" then
        self:SpinMedal(true)
        if name == "levelClear" then f.spinV = f.spinV + 3 * T.SPIN_KICK end
    elseif name == "fever" then
        f.spinV = (f.spinV < 0 and -1 or 1) * T.SPIN_MAX
        f.hard = T.SPIN_HOLD
        f.crankV = f.crankV + 2.5 * T.CRANK_KICK * Game.SCALE
    elseif name == "tally" then
        if (data.mult or 0) >= T.TALLY_SHAKE then self:RailDust() end
    end
end

-- dust jumps out of the bolts up and down both side rails
function M:RailDust()
    local c = self.container
    local w, h = c:GetWidth(), c:GetHeight()
    local rail = ns.Table and ns.Table.RAIL or 12
    local top = K.ORB_MEDAL + 2
    for _, x in ipairs({ -rail / 2, w + rail / 2 }) do
        for i = 1, 4 do
            local y = top + (h - top) * (i - 0.5) / 4
            self:Dust(x, y, 3, 30, 10, 160)
        end
    end
    Play("fid_clack", 0.15)
end

-- Every frame ----------------------------------------------------------------------------------

function M:UpdateFidgets(dt)
    if not self.fid then return end
    dt = math.min(dt, 0.1)
    self:UpdateGear(dt)
    self:UpdateFloorToys(dt)
    self:UpdateMedal(dt)
    self:UpdateCharm(dt)
    self:UpdateBolt(dt)
    self:UpdateJigs(dt)
    self:UpdateLifts(dt)
    self:UpdateSlots(dt)
    self:UpdateLeans(dt)
    self:HoverGlints()
    self:HoverGear()
    self:UpdateParts(dt)

end
