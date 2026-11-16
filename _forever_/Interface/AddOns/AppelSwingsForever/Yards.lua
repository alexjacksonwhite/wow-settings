local _, addon_data = ...

-- Yards to your target, one number, from what Forever lets an addon see:
--   - every range check this character has (items at 5-100 yd, the duel and
--     follow distances, each spellbook spell with a range, and your melee
--     reach, learned): together a bracket [lo, hi] the target is in;
--   - an edge: the moment the bracket moves, the yards ARE that check's range;
--   - between edges, the closing speed the last two edges measured, scaled
--     by how fast you and the target move now (no facing: kiting backwards
--     reads right), easing in where it only guessed;
--   - a standing target is placed on the map from the first edge (you
--     crossed it moving toward or away from it), refined by each edge after
--     and nudged to fit the bracket; from then on the yards are exact
--     wherever you go (UnitPosition works on you, not on the target);
--   - in melee, a target that stopped next to you only moves the number by
--     your own steps;
--   - your projectiles: each spell's flight time is learned (saved) while the
--     target is placed, then a hit narrows the number when it is not.
-- All distances are the game's range-check distance (edge to edge), the one
-- spell tooltips mean. /asf yards for what it knows.
local yards = {}
addon_data.yards = yards

local REACH = 1.5       -- range checks go edge to edge, positions centre to centre (yd)
local WINDOW = 15       -- an edge older than this (s) is too stale to give a closing speed
local MAX_SCALE = 3     -- the closing speed is never scaled up more than this
local DECAY = 2         -- how fast (1/s) the speed fades while held against the bracket
local PIN = 0.15        -- this close to the bracket's edge counts as on it (yd)
local SOFT, CREEP = 2, 0.25  -- a guessed speed slows to CREEP over the last SOFT yd before an edge
local SMOOTH = 0.15     -- smoothing of your velocity (s)
local FIXES = 6         -- edges kept to place a standing target
local DAMP = 0.1        -- how firmly a placement keeps its spot when refined
local STILL = 0.1       -- target speed (yd/s) below which it stands
local STUCK = 1         -- held on an edge this long (s) with no crossing: it turned around
local RELAX = 1.5       -- and the number eases back toward the bracket's middle (yd/s)
local STALE = 0.1       -- your position unchanged this long (s): you stopped
local UNPLACE = 0.5     -- a placed spot this far outside the bracket (yd): the target moved
local MISFIT = 1        -- or the kept edges miss their best spot by this much (yd, rms)
local CAL_KEEP = 30     -- flight times kept per spell

local sqrt, abs, max, min, huge = math.sqrt, math.abs, math.max, math.min, math.huge

---------------------------------------------------------------------------
-- The maths, kept free of game calls.
---------------------------------------------------------------------------

-- Flight time = a + k * yards, through { d, t } pairs. nil until there's
-- enough to trust: enough hits, spread over enough yards, at a believable
-- projectile speed. A "hit" might be someone else's (a pet, a tank), since
-- there's no combat log on Forever to tell. So we take the line most hits
-- agree on (trying every pair) rather than fitting through all of them;
-- a couple of pet hits could otherwise drag the fit way off.
local TOL = 0.1          -- a hit this far (s) off the line is someone else's
local A_MIN, A_MAX = -0.05, 0.5  -- the delay before a shot flies (s)
local K_MIN, K_MAX = 1 / 150, 1 / 5  -- 5-150 yd/s; anything else is instant or noise
local function Line(pts)
    local n, sd, st, sdd, sdt = #pts, 0, 0, 0, 0
    for i = 1, n do
        local p = pts[i]
        sd, st, sdd, sdt = sd + p.d, st + p.t, sdd + p.d * p.d, sdt + p.d * p.t
    end
    local den = n * sdd - sd * sd
    if n < 2 or den <= 0 then return nil end
    local k = (n * sdt - sd * st) / den
    return (st - k * sd) / n, k
end
local function Plausible(a, k)
    return a and k >= K_MIN and k <= K_MAX and a >= A_MIN and a <= A_MAX
end
function yards.Fit(pts)
    if not pts or #pts < 4 then return nil end
    -- The pair whose line the most hits lie on. At most CAL_KEEP hits, so
    -- at most 435 pairs, and only when a hit lands.
    local bestN, bestA, bestK = 0
    for i = 1, #pts - 1 do
        for j = i + 1, #pts do
            local p, q = pts[i], pts[j]
            if q.d ~= p.d then
                local k = (q.t - p.t) / (q.d - p.d)
                local a = p.t - k * p.d
                if Plausible(a, k) then
                    local n = 0
                    for m = 1, #pts do
                        if abs(pts[m].t - (a + k * pts[m].d)) <= TOL then n = n + 1 end
                    end
                    if n > bestN then bestN, bestA, bestK = n, a, k end
                end
            end
        end
    end
    -- Most hits must agree: otherwise it is not yet known which are yours.
    if bestN < 4 or bestN * 2 < #pts then return nil end
    local keep, lo, hi = {}, huge, -huge
    for i = 1, #pts do
        local p = pts[i]
        if abs(p.t - (bestA + bestK * p.d)) <= TOL then
            keep[#keep + 1] = p
            lo, hi = min(lo, p.d), max(hi, p.d)
        end
    end
    if #keep < 4 or hi - lo < 8 then return nil end
    local a, k = Line(keep)
    if not Plausible(a, k) then return nil end
    -- Third return: how far off one hit's time typically is (s).
    local e = 0
    for i = 1, #keep do e = e + (keep[i].t - (a + k * keep[i].d)) ^ 2 end
    return a, k, sqrt(e / #keep)
end

-- A check whose yards nothing tells (your melee reach) learns them: the
-- yards it flipped at while the target was placed. The middle of the last
-- LEARN_KEEP, once there are 3, so one odd flip cannot set it.
local LEARN_KEEP = 9
function yards.Learned(list)
    if type(list) ~= "table" or #list < 3 then return nil end
    local s = {}
    for i = 1, #list do s[i] = list[i] end
    table.sort(s)
    return s[math.ceil(#s / 2)]
end
function yards.Learn(list, d)
    list[#list + 1] = d
    while #list > LEARN_KEEP do table.remove(list, 1) end
    return yards.Learned(list)
end

-- The spot that fits the kept edges best: each says the target's centre is
-- on a circle (its range plus REACH) around where you stood. A few damped
-- Gauss-Newton steps from (tx, ty); returns the spot and its squared error.
local function FitSpot(fixes, tx, ty)
    local err
    for step = 1, 6 do
        local a, b, c, gx, gy = DAMP, 0, DAMP, 0, 0
        err = 0
        for i = 1, #fixes do
            local f = fixes[i]
            local dx, dy = tx - f.x, ty - f.y
            local len = sqrt(dx * dx + dy * dy)
            if len > 1e-6 then
                local ux, uy, r = dx / len, dy / len, len - f.r
                a, b, c = a + ux * ux, b + ux * uy, c + uy * uy
                gx, gy = gx + ux * r, gy + uy * r
                err = err + r * r
            end
        end
        local det = a * c - b * b
        if step == 6 or det < 1e-9 then break end
        tx, ty = tx - (c * gx - b * gy) / det, ty - (a * gy - b * gx) / det
    end
    return tx, ty, err
end

-- Refines the placement. Edges crossed on a straight run cannot tell left
-- from right of it, so it also tries the spot mirrored across that run and
-- a step to each side, and keeps whichever fits best.
local function Solve(st, x, y)
    local tx, ty = st.tx, st.ty
    local bx, by, best = FitSpot(st.fixes, tx, ty)
    local v = st.vx and sqrt(st.vx ^ 2 + st.vy ^ 2) or 0
    if v > 0.5 then
        local ux, uy = st.vx / v, st.vy / v
        local side = (tx - x) * -uy + (ty - y) * ux
        for _, off in ipairs({ -2 * side, 2, -2 }) do
            local fx, fy, err = FitSpot(st.fixes, tx - uy * off, ty + ux * off)
            if err < best - 1e-6 then bx, by, best = fx, fy, err end
        end
    end
    st.tx, st.ty = bx, by
end

-- How far (yd, rms) the kept edges are from the placed spot.
local function Misfit(st)
    local e, f = 0, st.fixes
    for i = 1, #f do
        e = e + (sqrt((st.tx - f[i].x) ^ 2 + (st.ty - f[i].y) ^ 2) - f[i].r) ^ 2
    end
    return #f > 0 and sqrt(e / #f) or 0
end

-- Slides the placed spot along its bearing so its yards are exactly d.
local function Pin(st, x, y, d)
    local dx, dy = st.tx - x, st.ty - y
    local len = sqrt(dx * dx + dy * dy)
    if len < 1e-6 then return end
    local r = (d + REACH) / len
    st.tx, st.ty = x + dx * r, y + dy * r
end

function yards.NewState() return { fixes = {}, lag = 0 } end

-- Where you really are now: the game's position carried on along your
-- velocity for the time since it last changed (at most CARRY s, as it only
-- changes every few frames) plus the lag behind the range checks (st.lag).
local CARRY = 0.15
local function Ahead(st, now)
    local k = min(max(0, now - (st.posT or now)), CARRY) + (st.lag or 0)
    return st.x + (st.vx or 0) * k, st.y + (st.vy or 0) * k
end

-- The lag that best fits the kept edges, or nil while they cannot tell:
-- the edges must have been crossed both ways (walking in and out), as the
-- lag shifts them apart by twice itself times your pace; one way only it
-- just moves the spot. Tried in LAG_STEP steps up to LAG_MAX.
local LAG_MAX, LAG_STEP = 0.25, 0.01
function yards.FitLag(st)
    local f = st.fixes
    if not st.tx or #f < 4 then return nil end
    local ins, outs = 0, 0
    for i = 1, #f do
        if f[i].dir < 0 then ins = ins + 1 else outs = outs + 1 end
    end
    if ins == 0 or outs == 0 then return nil end
    local best, bestE
    local moved = {}
    for i = 1, #f do moved[i] = { r = f[i].r } end
    for L = 0, LAG_MAX + 1e-9, LAG_STEP do
        for i = 1, #f do
            moved[i].x, moved[i].y = f[i].xr + f[i].vx * L, f[i].yr + f[i].vy * L
        end
        local _, _, e = FitSpot(moved, st.tx, st.ty)
        if not bestE or e < bestE then best, bestE = L, e end
    end
    return best
end

-- Use lag L from now on: the kept edges move with it and the spot refits.
function yards.SetLag(st, L)
    st.lag = L
    local f = st.fixes
    for i = 1, #f do
        if f[i].xr then f[i].x, f[i].y = f[i].xr + f[i].vx * L, f[i].yr + f[i].vy * L end
    end
    if st.tx and #f > 1 and st.x then Solve(st, st.x, st.y) end
end

-- Still heading the way you were when the speed was measured (at the last
-- edge): within ~25 degrees, and moving at all.
local function Steady(st)
    local ax, ay, bx, by = st.rvx, st.rvy, st.vx, st.vy
    if not (ax and bx) then return false end
    local la, lb = sqrt(ax * ax + ay * ay), sqrt(bx * bx + by * by)
    if la < 0.5 or lb < 0.5 then return false end
    return (ax * bx + ay * by) / (la * lb) > 0.9
end

-- One look. lo: the farthest check known out (0 if none), hi: the nearest
-- known in (huge if none). sp: your speed plus the target's (yd/s), mine:
-- yours. x, y: your position, nil where the game hides it. still: the
-- target stands. Leaves the yards in st.d; returns the edge crossed, if any.
-- lookDt: the time since the last look (the checks), when Step runs more
-- often than they do: an edge happened somewhere in it. Defaults to dt.
function yards.Step(st, now, dt, lo, hi, sp, x, y, still, mine, lookDt)
    mine = mine or sp
    local half = (lookDt or dt) / 2
    -- Inside the nearest check, a target that has stopped is next to you:
    -- when it moves it mostly steps around you, not away, so from then on
    -- only your own steps move the number, until the bracket changes.
    if sp - mine >= STILL then st.tMovedAt = now end
    if lo == 0 and hi < huge then
        if not st.parked and sp - mine < STILL then
            st.parked = true
            -- It ran up and stopped wherever it can hit from: its run in is
            -- too short to time, so take the middle of the step.
            if st.d and not st.tx and st.tMovedAt and now - st.tMovedAt < 1 then
                st.d = (lo + hi) / 2
            end
        end
        if st.parked then sp = mine end
    else
        st.parked = nil
    end

    -- Your velocity, smoothed, from your position. The position does not
    -- change every frame, so it is measured over the time since it last did:
    -- per frame it read 0 most frames and a spike on the others. No change
    -- for STALE s: you stopped.
    if x then
        st.vdt = (st.vdt or 0) + dt
        if not st.x then
            st.x, st.y, st.vdt, st.posT = x, y, 0, now
        elseif x ~= st.x or y ~= st.y or st.vdt > STALE then
            st.posT = now  -- when your position last changed (yards.Shown)
            if st.vdt > 0 then
                local ivx, ivy = (x - st.x) / st.vdt, (y - st.y) / st.vdt
                local k = min(1, st.vdt / SMOOTH)
                st.vx = (st.vx or ivx) + (ivx - (st.vx or ivx)) * k
                st.vy = (st.vy or ivy) + (ivy - (st.vy or ivy)) * k
            end
            st.x, st.y, st.vdt = x, y, 0
        end
    else
        st.x, st.y, st.vx, st.vy = nil, nil, nil, nil
    end
    -- A target on the move leaves the spot it was placed at (cleared only
    -- when there is something to clear: this runs every frame).
    if not (x and still) and (st.tx or #st.fixes > 0) then st.tx, st.ty, st.fixes = nil, nil, {} end

    -- Where you really are now (ex, ey): the game hands addons a position
    -- st.lag s older than the one its range checks use, and changes it only
    -- every few frames, so it is carried on along your velocity by both.
    local ex, ey = x, y
    if x then ex, ey = Ahead(st, now) end

    local moving = sp > 0.05
    if st.tx then
        st.d = max(0, sqrt((ex - st.tx) ^ 2 + (ey - st.ty) ^ 2) - REACH)
    elseif st.d then
        -- Starting off from rest pressed on an edge of the bracket: the only
        -- way the yards can go is back into it.
        if moving and not st.moving then
            if st.d <= lo + PIN then
                st.rate, st.ref, st.guessed = sp, sp, true
            elseif hi < huge and st.d >= hi - PIN then
                st.rate, st.ref, st.guessed = -sp, sp, true
            end
        end
        if moving and st.rate then
            local rate = st.rate
            if st.ref and st.ref > 0.5 then rate = rate * min(sp / st.ref, MAX_SCALE) end
            -- A guessed speed (straight at it, full pace) is often too fast:
            -- ease into the next edge rather than run into it and wait there.
            local edge = rate > 0 and hi or rate < 0 and lo or nil
            if st.guessed and edge and edge < huge then
                local gap = abs(edge - st.d)
                if gap < SOFT then rate = rate * max(CREEP, gap / SOFT) end
            end
            local was = st.d
            st.d = st.d + rate * dt
            -- The speed only holds while you keep moving the way you did when
            -- it was measured. Turned (circling, backing off) or with no
            -- position to tell, it is a guess, and a guess does not carry the
            -- number past the bracket's middle; otherwise it ran on to 0
            -- while you circled at 5, then snapped back at the edge.
            -- In the nearest bracket (0 to the first check) there's no edge
            -- ahead to catch it, and walking straight past a mob changes the
            -- gap without you turning at all, so it always counts as a guess
            -- there.
            if hi < huge and (lo == 0 or not Steady(st)) then
                local m = (lo + hi) / 2
                if rate < 0 and was >= m then
                    st.d = max(st.d, m)
                elseif rate > 0 and was <= m then
                    st.d = min(st.d, m)
                end
            end
        end
    end
    st.moving = moving
    st.spSum, st.spT = (st.spSum or 0) + sp * dt, (st.spT or 0) + dt

    -- An edge: the bracket stepped in past its old lo, or out past its old hi.
    local crossing
    if st.lo then
        local at, dir
        if st.lo > 0 and hi <= st.lo then
            at, dir = hi, -1
        elseif st.hi < huge and lo >= st.hi then
            at, dir = lo, 1
        end
        if at then
            crossing = { at = at, dir = dir }
            -- It happened between the last look and this one: half a look ago.
            local t = now - half
            local last = st.last
            local measured = last and t > last.t and t - last.t < WINDOW and (at - last.at) / (t - last.t)
            if measured and measured * dir > 0 then
                st.rate, st.guessed = measured, false
                st.ref = st.spT > 0 and st.spSum / st.spT or nil
            else
                -- Nothing measured that way yet: straight along the line at
                -- the speed you both move now.
                local g = max(sp, 1)
                st.rate, st.ref, st.guessed = dir * g, g, true
            end
            st.d = at + (moving and st.rate * half or 0)
            st.rvx, st.rvy = st.vx, st.vy  -- the heading this speed holds for (Steady)
            st.spSum, st.spT = 0, 0
            st.last, st.edgeAt = { t = t, at = at }, now
            if x and still then
                -- Where you stood at the edge, half a look back. Kept as the
                -- game's position (xr, yr) and your velocity too, so a new
                -- estimate of the lag can move it (yards.SetLag).
                local vx, vy = st.vx or 0, st.vy or 0
                local cx, cy = ex - vx * half, ey - vy * half
                local f = st.fixes
                f[#f + 1] = { x = cx, y = cy, r = at + REACH, dir = dir,
                    xr = cx - vx * (st.lag or 0), yr = cy - vy * (st.lag or 0), vx = vx, vy = vy }
                if #f > FIXES then table.remove(f, 1) end
                if st.tx then
                    if #f > 1 then Solve(st, ex, ey) else Pin(st, ex, ey, at) end
                    -- No single spot fits the edges any more: the target moved
                    -- (its speed hidden, counted as standing). A spot that is
                    -- only wrong refits instead (a straight run in left one
                    -- 3 yd to the side, the next edge put it right): so the
                    -- test is the fit, not a miss. Start afresh from this edge.
                    if #f >= 3 and Misfit(st) > MISFIT then
                        st.tx, st.ty, st.fixes = nil, nil, { f[#f] }
                    end
                end
                if not st.tx and st.vx then
                    -- The first edge: crossed moving straight along the line,
                    -- the target is ahead closing in, behind backing off.
                    local v = sqrt(st.vx ^ 2 + st.vy ^ 2)
                    if v > 0.5 then
                        local k = (at + REACH) * -dir / v
                        st.tx, st.ty = cx + st.vx * k, cy + st.vy * k
                    end
                end
            end
        end
    end

    -- Nothing known yet: the middle of a narrow bracket, or the edge you
    -- are known to be past (35 to Hunter's Mark's 100 has no useful middle).
    if not st.d then
        if hi - lo <= 10 then
            st.d = (lo + hi) / 2
        elseif lo > 0 then
            st.d = lo
        end
    end
    -- Never outside what the checks say: held on the edge, the placement
    -- nudged to fit, and the speed pushing past it fading.
    if crossing then st.pressedAt = nil end
    if st.d then
        -- A placed spot that misses the bracket by more than UNPLACE yd: the
        -- target moved after all (its speed hidden, counted as standing: a
        -- mob fleeing in fear). Nudging the spot after it made the number
        -- jump 2-5 yd at a time (/asf yards log); it lets go and
        -- follows the edges instead.
        if st.tx and (st.d < lo - UNPLACE or st.d > hi + UNPLACE) then
            st.tx, st.ty, st.fixes = nil, nil, {}
        end
        if st.d < lo then
            st.d = lo
            if st.tx then Pin(st, ex, ey, lo) end
            if st.rate and st.rate < 0 then st.rate = st.rate * max(0, 1 - DECAY * dt) end
            st.pressedAt = st.pressedAt or now
        elseif st.d > hi then
            st.d = hi
            if st.tx then Pin(st, ex, ey, hi) end
            if st.rate and st.rate > 0 then st.rate = st.rate * max(0, 1 - DECAY * dt) end
            st.pressedAt = st.pressedAt or now
        end
        -- Pushed against an edge that never came: the gap turned around inside
        -- the bracket (a slower mob you outrun). The middle is the safer bet,
        -- so ease back toward it; the next edge sets it right again.
        if st.pressedAt and not st.tx and hi < huge and now - st.pressedAt > STUCK then
            st.rate = 0
            local m = (lo + hi) / 2
            local step = RELAX * dt
            if abs(m - st.d) <= step then
                st.d, st.pressedAt = m, nil
            else
                st.d = st.d + (m > st.d and step or -step)
            end
        end
    end
    st.lo, st.hi = lo, hi
    return crossing
end

-- The yards to draw now, every frame, from where you really are (Ahead):
-- from the game's position alone they moved in stair steps (still, still,
-- jump) as it changes only every few frames.
function yards.Shown(st, now)
    if not (st.tx and st.x and st.posT) then return st.d end
    local k = min(max(0, now - st.posT), CARRY)
    local px, py = Ahead(st, now)
    local d = max(0, sqrt((px - st.tx) ^ 2 + (py - st.ty) ^ 2) - REACH)
    -- Carried ahead, it may be past an edge your real position has not
    -- reached yet: by at most the distance carried, else it stalled there a
    -- frame and then jumped.
    local ahead = sqrt((st.vx or 0) ^ 2 + (st.vy or 0) ^ 2) * k
    return max((st.lo or 0) - ahead, min((st.hi or huge) + ahead, d))
end

-- A projectile reading: d yards give or take err. Pulls the number into that
-- window unless the target is placed (which is surer). A window that misses
-- the range checks' bracket altogether was someone else's hit landing first
-- (too early, so too close): ignored, as the checks are the game's own.
function yards.Hint(st, d, err)
    if st.tx then return end
    if st.lo and (d + err < st.lo or d - err > (st.hi or huge)) then return end
    if not st.d then
        st.d = d
    elseif st.d < d - err then
        st.d = d - err
    elseif st.d > d + err then
        st.d = d + err
    end
end

-- "45+ yd": all that is known is "past 45" (a wide bracket, the number held
-- at its near edge, the target not placed): between 45 and 100 there is no
-- check, so a plain 45 claimed a distance it did not know.
function yards.AtLeast(s)
    return not s.tx and s.d ~= nil and s.lo ~= nil and s.lo > 0
        and (s.hi or huge) - s.lo > 10 and s.d <= s.lo + 0.05
end

---------------------------------------------------------------------------
-- The game side.
---------------------------------------------------------------------------
local core, bands = addon_data.core, addon_data.bands
if not (core and bands and CreateFrame) then return end  -- the tests

local function Plain(v) return not (issecretvalue and issecretvalue(v)) and v ~= nil end

-- Range checks beyond the band ladder: Classic Era enemy items from
-- LibRangeCheck-3.0 (as Good Range uses them on Forever). Not verified here
-- like the ladder's, so they are checked against it (see Tick).
local EXTRA_ITEMS = {
    [5] = { 8149, 15826, 16308, 17117 },
    [40] = { 4945, 8348 },
    [45] = { 221316 },
    [100] = { 5418, 17162, 23715, 23718 },
}
-- CheckInteractDistance: duel (3) and follow (4), in range-check yards; a
-- Tauren's or Undead's are shorter (Good Range's figures).
local INTERACT = ({
    Tauren = { [3] = 6, [4] = 25 },
    Scourge = { [3] = 7, [4] = 27 },
})[select(2, UnitRace("player"))] or { [3] = 8, [4] = 28 }

local rungs = {}
local function SpellRange(id)
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(info) == "table" then return info.minRange, info.maxRange end
    end
    if GetSpellInfo then
        local ok, _, _, _, _, lo, hi = pcall(GetSpellInfo, id)
        if ok then return lo, hi end
    end
end
local function SpellbookIDs()
    local ids = {}
    local SB = C_SpellBook
    if SB and SB.GetNumSpellBookSkillLines and SB.GetSpellBookItemInfo then
        local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
        for i = 1, SB.GetNumSpellBookSkillLines() do
            local line = SB.GetSpellBookSkillLineInfo(i)
            if line then
                for s = line.itemIndexOffset + 1, line.itemIndexOffset + line.numSpellBookItems do
                    local info = SB.GetSpellBookItemInfo(s, bank)
                    -- Learned, active spells only (not the next ranks shown greyed).
                    local spellType = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Spell
                    if info and info.spellID and not info.isPassive
                        and (not spellType or info.itemType == spellType) then
                        ids[#ids + 1] = info.spellID
                    end
                end
            end
        end
    elseif GetNumSpellTabs and GetSpellBookItemInfo then
        for i = 1, GetNumSpellTabs() do
            local _, _, off, num = GetSpellTabInfo(i)
            for s = off + 1, off + num do
                local kind, id = GetSpellBookItemInfo(s, "spell")
                if kind == "SPELL" and id then ids[#ids + 1] = id end
            end
        end
    end
    return ids
end
-- One rung per distance; it answers with the first of its checks that does
-- (a heal at 40 yd says nothing about an enemy, a Frostbolt at 40 does).
local function Ask(rung, u)
    for i = 1, #rung.asks do
        local v = rung.asks[i](u)
        if v ~= nil then return v end
    end
end
-- create: make the check's list; reading leaves none.
local function LearnedList(key, create)
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local db = AppelSwingsForeverDB
    db.yards_close = type(db.yards_close) == "table" and db.yards_close or {}
    if create and type(db.yards_close[key]) ~= "table" then db.yards_close[key] = {} end
    return db.yards_close[key]
end
local function Interact(i)
    return function(u)
        if not CheckInteractDistance or bands.Blocked("interact") then return nil end
        local ok, r = pcall(CheckInteractDistance, u, i)
        if not ok or not Plain(r) then return nil end
        return r == true or r == 1
    end
end
local CLOSE_NAME = { melee = "melee reach" }
-- What it learned (melee reach, a shot's flight time): only with /asf yards
-- log on. Learning goes on silently; chat lines for it read as clutter
-- /asf yards shows what it knows.
local function Say(s)
    if s and yards.logging then print("|cFF33D94DASF yards|r " .. s) end
end
local function BuildRungs()
    wipe(rungs)
    local byR = {}
    local function Add(r, ask, item, name)
        if not r or r < 5 then return end
        -- The ladder's verified items keep a rung of their own: a spell at
        -- the same yards must not answer as one of them.
        local k = r .. (item and "i" or "")
        local rung = byR[k]
        if not rung then
            rung = { r = r, asks = {}, item = item, name = name }
            byR[k] = rung
            rungs[#rungs + 1] = rung
        end
        rung.asks[#rung.asks + 1] = ask
    end
    for i = 2, #bands.LADDER do
        local items = bands.LADDER[i].items
        Add(tonumber(bands.LADDER[i].band:match("%d+")), function(u) return bands.AnyInRange(items, u) end, true, "item")
    end
    for r, items in pairs(EXTRA_ITEMS) do
        Add(r, function(u) return bands.AnyInRange(items, u) end, nil, "item")
    end
    for index, r in pairs(INTERACT) do Add(r, Interact(index), nil, index == 3 and "duel" or "follow") end
    -- A spell with a minimum range (Auto Shot) is skipped: "no" could mean
    -- too close. Melee spells (5 yd or less) go by reach, learned below.
    local ok, ids = pcall(SpellbookIDs)
    for _, id in ipairs(ok and ids or {}) do
        local lo, hi = SpellRange(id)
        if Plain(lo) and Plain(hi) and lo == 0 and hi > 5 then
            Add(hi, function(u) return bands.SpellInRange(id, u) end, nil, "spell")
        end
    end
    rungs[#rungs + 1] = { key = "melee", name = "melee", asks = { function() return bands.InMelee() end },
        r = yards.Learned(LearnedList("melee")) }
    table.sort(rungs, function(a, b) return (a.r or 0) < (b.r or 0) end)
end
core.RegisterEvent("PLAYER_LOGIN", function()
    -- An uncached item answers nothing, so load them first.
    if C_Item and C_Item.RequestLoadItemDataByID then
        for _, items in pairs(EXTRA_ITEMS) do
            for i = 1, #items do pcall(C_Item.RequestLoadItemDataByID, items[i]) end
        end
    end
    BuildRungs()
end)

local st, lastAns, pending = yards.NewState(), {}, nil
local ans, placed = {}, nil
local function Reset()
    st, pending, placed = yards.NewState(), nil, nil
    wipe(lastAns)
end
core.RegisterEvent("PLAYER_TARGET_CHANGED", Reset)
-- The spellbook changed. It fires often (forms, buffs, talents), so the
-- checks are rebuilt once it settles, not on every one. Rung numbers move, so
-- the answers kept per rung go with the old rungs (both lists: a look reads
-- ans for the rungs it does not ask), and the next look asks every check.
local rebuildPending = false
local function Rebuild()
    rebuildPending = false
    BuildRungs()
    wipe(ans)
    wipe(lastAns)
    if yards.FullLookSoon then yards.FullLookSoon() end
end
core.RegisterEvent("SPELLS_CHANGED", function()
    if rebuildPending then return end
    rebuildPending = true
    if C_Timer and C_Timer.After then C_Timer.After(0.5, Rebuild) else Rebuild() end
end)

local function Num(f, ...)
    local ok, v, w = pcall(f, ...)
    if ok and Plain(v) and type(v) == "number" then return v, Plain(w) and w or nil end
end
local function Speed(unit) return GetUnitSpeed and Num(GetUnitSpeed, unit) or 0 end

-- Your speed. The game's if it's readable (it's hidden in combat and in
-- dungeons); otherwise worked out from how far your position moved; and if
-- that's hidden too, just "moving or not" at run speed, like Good Range.
-- Treating hidden as 0 froze the yards between edges in every fight.
-- Your position doesn't update every frame, so a single step can read 0
-- and then double, hence the smoothing over POS_SMOOTH. It's measured over
-- the time since the position last changed (no change for STALE means you
-- stopped), the same way Step does it.
local RUN, POS_SMOOTH = 7, 0.2
local lastPX, lastPY, posSpeed, posDt
local function PlayerSpeed(x, y, dt)
    local fromPos
    if x and lastPX then
        posDt = (posDt or 0) + dt
        if (x ~= lastPX or y ~= lastPY or posDt > STALE) and posDt > 0 then
            local raw = sqrt((x - lastPX) ^ 2 + (y - lastPY) ^ 2) / posDt
            posSpeed = (posSpeed or raw) + (raw - (posSpeed or raw)) * min(1, posDt / POS_SMOOTH)
            lastPX, lastPY, posDt = x, y, 0
        end
        fromPos = posSpeed
    else
        posSpeed, lastPX, lastPY, posDt = nil, x, y, 0
    end
    local s = GetUnitSpeed and Num(GetUnitSpeed, "player")
    if s then return s end
    if fromPos then return fromPos end
    if IsPlayerMoving then
        local ok, m = pcall(IsPlayerMoving)
        if ok and Plain(m) then return m and RUN or 0 end
    end
    return 0
end

local function Offset()
    return tonumber(AppelSwingsForeverDB and AppelSwingsForeverDB.yards_offset) or 0
end

local valid
-- The yards now (nil while nothing is known).
function yards.Current() return valid and yards.Shown(st, GetTime()) or nil end

-- The melee check's answer this look (asked every look for learning), so
-- nothing else has to ask the game again (/asf yards).
function yards.InMelee()
    for i = 1, #rungs do
        if rungs[i].key == "melee" then return valid and ans[i] == true end
    end
    return false
end
yards.Offset = Offset

-- The last edge crossed and the closing speed measured between it and the
-- one before (yd/s, negative closing in), with the bracket the checks give
-- now: for the dead-zone meter, which carries the yards on at that speed
-- while you stand (a mob's speed is hidden in combat, so the number here
-- waits for the next edge). nil unless that speed was measured, not guessed.
function yards.Closing()
    if not (valid and st.last and st.rate) or st.guessed then return nil end
    return st.last.at, st.last.t, st.rate, st.lo, st.hi
end

-- The yards from the target's placed spot (exact; nil until it is placed).
function yards.Placed() return valid and st.tx and yards.Shown(st, GetTime()) or nil end
-- Edges the range readout learns where they flip (the dead zone's start,
-- melee reach while moving): saved and kept like melee reach.
function yards.Edge(key) return yards.Learned(LearnedList(key)) end
function yards.LearnEdge(key, d)
    local r = yards.Learn(LearnedList(key, true), d)
    Say(string.format("%s: %.2f yd this time (learned %s)", key, d, r and string.format("%.2f", r) or "not yet"))
    return r
end

-- The dead zone's two ends in range-check yards: Auto Shot's minimum range
-- (from the spell, asked once a second) and the learned melee reach. Either
-- is nil while unknown.
local dzMin, dzAt = nil, -1
function yards.DeadZone()
    local now = GetTime()
    if now - dzAt > 1 then
        dzAt = now
        local lo = SpellRange(75)
        dzMin = Plain(lo) and type(lo) == "number" and lo > 0 and lo or nil
    end
    local reach
    for i = 1, #rungs do
        if rungs[i].key == "melee" then reach = rungs[i].r end
    end
    return dzMin, Plain(reach) and type(reach) == "number" and reach or nil
end

-- The readout text: one number, nil while nothing is known (the strip then
-- keeps its band's name).
function yards.Text()
    local d = yards.Current()
    if d then
        return string.format(yards.AtLeast(st) and "%d+ yd" or "%d yd", math.floor(d + Offset() + 0.5))
    end
end

-- How far the game's position for addons lags its range checks (s): learned
-- (yards.FitLag), saved, a third of the way toward each new fit. Until then
-- 0.1, what the first logs showed.
local LAG_LEARN, LAG_GUESS = 0.3, 0.1
local function SavedLag()
    local v = tonumber(AppelSwingsForeverDB and AppelSwingsForeverDB.yards_lag)
    return v or LAG_GUESS
end

-- /asf yards log: one line per jump in the yards, per mode change and per
-- check that flips, to find what makes the number (and Center Line) jump.
yards.logging = false
local function Log(fmt, ...)
    print(string.format("|cFF33D94DASF yards|r %.2f  " .. fmt, GetTime(), ...))
end
local function F1(v) return v < huge and string.format("%.1f", v) or "-" end
local function Mode()
    return st.tx and "placed" or st.parked and "parked"
        or st.rate and (st.guessed and "guessed" or "measured") or "bracket"
end

-- The range checks ("a look") at most 60 times a second: at a run, 0.12 yd
-- between looks. The yards themselves move every frame, from your own
-- movement against the last look's bracket: stepped 60 times a second they
-- moved in visible steps at this client's frame rate (AppelSwings integrates
-- every frame for the same reason).
local POLL, acc = 1 / 60, 0
local FULL, nextFull = 0.2, 0
local function Tick(elapsed)
    -- Only while something reads the yards: the range readout's "Show
    -- yards" (bands.Label), its dead-zone boxes, or /asf yards log. Else
    -- every look and every check here was work no one saw; learning waits
    -- until it is on.
    if not (yards.logging or ((bands.showYards or (bands.MeterWanted and bands.MeterWanted())) and bands.enabled ~= false)) then
        if valid ~= nil then
            valid, placed, lastPX, posSpeed = nil, nil, nil, nil
            Reset()
        end
        return
    end
    acc = acc + elapsed
    local look, lookDt = acc >= POLL, acc
    if look then
        acc = 0
        valid = bands.ValidTarget("target")
    end
    if not valid then
        -- No look taken: the next speed from position starts afresh, not
        -- from a spot left seconds ago.
        placed, lastPX, posSpeed = nil, nil, nil
        return
    end
    local now = GetTime()
    local x, y = nil, nil
    if UnitPosition then x, y = Num(UnitPosition, "player") end
    if not y then x = nil end
    -- A hidden target speed (Forever hides it in combat) counts as standing,
    -- as Good Range does: the next edge corrects a wrong guess. Your speed is
    -- read every frame, even before the first look, so it never spans frames
    -- it did not see.
    local tSpeed, pSpeed = Speed("target"), PlayerSpeed(x, y, elapsed)
    -- Between looks there is nothing to move until the first look is in.
    if not look and not st.lo then return end
    -- The melee check is no fixed distance: moving, the game stretches melee
    -- reach by ~2.7 yd (leeway), so it said "in" at 6-7 yd and contradicted
    -- the 5 yd item (/asf yards log). It only counts as yards
    -- while you stand; yards.InMelee still reads it as it is, for colour.
    local standing = pSpeed < 0.1

    -- The ladder's items are verified; any other check (a spell's
    -- untalented range, an extra item) that disagrees with them is dropped
    -- until the spellbook changes, or for melee, learned anew.
    -- Every look asks only the checks at the bracket's two edges (where the
    -- next crossing happens) and melee (still learning); all of them every
    -- FULL s, on a new target, and when the last look gave no bracket.
    local lo, hi, voided = st.lo or 0, st.hi or huge, false
    if look then
        local full = now >= nextFull or not st.lo
        if full then nextFull = now + FULL end
        local ilo, ihi = 0, huge
        for i = 1, #rungs do
            local rg = rungs[i]
            local v = ans[i]
            if rg.dead then
                v = nil
            elseif full or rg.key or rg.r == st.lo or rg.r == st.hi then
                v = Ask(rg, "target")
            end
            ans[i] = v
            if rungs[i].item then
                if v == true then ihi = min(ihi, rungs[i].r) elseif v == false then ilo = max(ilo, rungs[i].r) end
            end
            -- Any item saying "in range": the answers are the new target's.
            if v == true and rg.name == "item" then bands.fresh = true end
        end
        -- Just after a target switch the checks still say "out of range" for a
        -- moment (bands.Settling): until one says "in range", the first look is
        -- dropped, or it would start from a wrong bracket and could switch off
        -- checks that disagree with it.
        if not st.lo and bands.Settling and bands.Settling() then return end
        lo, hi = ilo, ihi
        for i = 1, #rungs do
            local rg, v = rungs[i], ans[i]
            if rg.key == "melee" and not standing then v = nil end
            if rg.r and not rg.item and v ~= nil and ((v == true and rg.r < ilo) or (v == false and rg.r > ihi)) then
                if rg.key then
                    wipe(LearnedList(rg.key, true))
                    rg.r = nil
                else
                    rg.dead = true
                end
                v = nil
            end
            local was = lastAns[i]
            if rg.key and placed and v ~= nil and was ~= nil and v ~= was then
                -- Flipped where the placed target says: learn its yards.
                local list = LearnedList(rg.key, true)
                local had = rg.r
                rg.r = yards.Learn(list, placed)
                Say(rg.r and not had
                    and string.format("learned %s: %.1f yd", CLOSE_NAME[rg.key], rg.r)
                    or not rg.r and string.format("learning %s (%d/3)", CLOSE_NAME[rg.key], #list))
            end
            if yards.logging and v ~= nil and was ~= nil and v ~= was then
                Log("check %s %s %s", rg.r and string.format("%.1f", rg.r) or "?", rg.name, v and "yes" or "no")
            end
            lastAns[i] = v
            if rg.r then
                if v == true then hi = min(hi, rg.r) elseif v == false then lo = max(lo, rg.r) end
            end
        end
        -- Checks that still disagree: keep the last bracket this look.
        voided = lo >= hi
        if voided then lo, hi = st.lo or 0, st.hi or huge end
    end
    local before, modeBefore = st.d, Mode()
    st.lag = st.lag ~= 0 and st.lag or SavedLag()
    local crossing = yards.Step(st, now, elapsed, lo, hi, tSpeed + pSpeed, x, y, tSpeed < STILL, pSpeed,
        look and lookDt or nil)
    -- Each edge on a placed target may tell the lag better (once edges both
    -- ways are kept); it is the game's, so it is saved and only nudged.
    if crossing and st.tx then
        local L = yards.FitLag(st)
        if L then
            local saved = SavedLag()
            local new = saved + (L - saved) * LAG_LEARN
            AppelSwingsForeverDB = AppelSwingsForeverDB or {}
            AppelSwingsForeverDB.yards_lag = new
            yards.SetLag(st, new)
            if yards.logging then Log("lag %.3f s (this fit %.2f)", new, L) end
        end
    end
    if yards.logging then
        -- A jump: the yards moved farther than you and the target could have
        -- this look (plus a little), and what was going on when they did.
        local moved = before and st.d and abs(st.d - before) or 0
        local mode = Mode()
        if moved > (tSpeed + pSpeed) * elapsed + 0.15 or mode ~= modeBefore then
            Log("%s %.2f -> %.2f  [%s-%s]  %s%s%s  you %.1f mob %.1f yd/s",
                moved > (tSpeed + pSpeed) * elapsed + 0.15 and "JUMP" or "mode",
                before or -1, st.d or -1, F1(lo), F1(hi),
                modeBefore == mode and mode or (modeBefore .. " > " .. mode),
                crossing and string.format("  edge %.1f %s", crossing.at, crossing.dir < 0 and "in" or "out") or "",
                voided and "  checks disagreed" or "", pSpeed, tSpeed)
        end
    end
    -- The yards from the target's spot alone, for the next look's learning.
    placed = st.tx and st.d or nil
end
core.tickers.yards = Tick
function yards.FullLookSoon() nextFull = 0 end

-- A spell's flight-time fit only changes when a hit is added, so it is kept
-- per list (yards.Fit tries every pair of up to 30 hits, and ran on every
-- hit, on the frame the shot lands).
local fits = setmetatable({}, { __mode = "k" })
local function CachedFit(pts)
    if not pts then return nil end
    local c = fits[pts]
    if not c then
        c = { yards.Fit(pts) }
        fits[pts] = c
    end
    return c[1], c[2], c[3]
end

-- Projectiles: your cast going off, then the target's first wound after it.
-- create: make the spell's list (when a hit is learned); reading leaves none.
local function Calib(id, create)
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local db = AppelSwingsForeverDB
    db.yards_calib = type(db.yards_calib) == "table" and db.yards_calib or {}
    if create and type(db.yards_calib[id]) ~= "table" then db.yards_calib[id] = {} end
    return type(db.yards_calib[id]) == "table" and db.yards_calib[id] or nil
end
-- Only these shots are timed: any other cast (Hunter's Mark, a melee
-- ability) started a list of its own that never learned a thing
-- By name, so every rank counts.
local SHOT_IDS = { 75, 3044 }  -- Auto Shot, Arcane Shot
local function NameOf(id)
    local ok, n
    if C_Spell and C_Spell.GetSpellName then
        ok, n = pcall(C_Spell.GetSpellName, id)
    elseif GetSpellInfo then
        ok, n = pcall(GetSpellInfo, id)
    end
    if ok and Plain(n) and type(n) == "string" then return n end
end
-- true: a timed shot; false: another spell; nil: its name is not known.
local function IsShot(id)
    local n = NameOf(id)
    if not n then return nil end
    for i = 1, #SHOT_IDS do
        if n == NameOf(SHOT_IDS[i]) then return true end
    end
    return false
end
-- The lists the other spells left behind, cleared once at login.
core.RegisterEvent("PLAYER_LOGIN", function()
    local db = AppelSwingsForeverDB and AppelSwingsForeverDB.yards_calib
    if type(db) ~= "table" then return end
    for id in pairs(db) do
        if IsShot(id) == false then db[id] = nil end
    end
end)
core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, id)
    if not Plain(id) or not valid or not IsShot(id) then return end
    -- Solo only: in a group another player's hit often lands first, and
    -- whose it was cannot be told (no combat log on Forever). Between 45 and
    -- 100 yd no check could catch the wrong reading. In a
    -- group the yards run on the range checks alone.
    if IsInGroup and IsInGroup() then
        pending = nil
        return
    end
    pending = { id = id, t = GetTime(), d = st.tx and st.d or nil }
end)
local hitFrame = CreateFrame("Frame")
if hitFrame.RegisterUnitEvent then hitFrame:RegisterUnitEvent("UNIT_COMBAT", "target") end
hitFrame:SetScript("OnEvent", function(_, _, _, action)
    if not (Plain(action) and action == "WOUND" and pending) then return end
    local p = pending
    pending = nil
    local flight = GetTime() - p.t
    if flight <= 0.02 or flight > 3 then return end
    if p.d and st.tx and st.d then
        -- Placed at both ends: a flight time to learn from.
        local cal = Calib(p.id, true)
        local had = CachedFit(cal)
        cal[#cal + 1] = { d = (p.d + st.d) / 2, t = flight }
        while #cal > CAL_KEEP do table.remove(cal, 1) end
        fits[cal] = nil
        local a, k = CachedFit(cal)
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(p.id)
        name = Plain(name) and name or tostring(p.id)
        if a and not had then
            Say(string.format("learned %s: flies %.0f yd/s", name, 1 / k))
        elseif not a and #cal <= 4 then  -- the first few, not every shot
            Say(string.format("learning %s's flight (%d hits)", name, #cal))
        end
        return
    end
    local a, k, rms = CachedFit(Calib(p.id))
    if a then
        -- Give or take two typical misses plus a frame, in yards.
        yards.Hint(st, max(0, (flight - a) / k), (2 * rms + 1 / 60) / k)
    end
end)

-- /asf yards: what it knows. /asf yards offset N: shift the readout by N yd
-- if it reads off by the same amount everywhere. /asf yards reset: forget
-- the shots' learned flight times.
function yards.Slash(arg)
    if arg == "log" then
        yards.logging = not yards.logging
        print("|cFF33D94DASF|r yards log " .. (yards.logging and "on" or "off"))
        return
    end
    -- Forget every spell's learned flight times (bad hits learned in).
    if arg == "reset" then
        AppelSwingsForeverDB.yards_calib = nil
        pending = nil
        print("|cFF33D94DASF|r yards: shot flight times forgotten, learning again")
        return
    end
    local o = arg and arg:match("^offset%s*(%-?[%d%.]+)$")
    if o then
        AppelSwingsForeverDB.yards_offset = tonumber(o) ~= 0 and tonumber(o) or nil
        print(string.format("|cFF33D94DASF|r yards offset %+.1f", Offset()))
        return
    end
    local function F(v) return v and v < huge and string.format("%.1f", v) or "-" end
    local mode = st.tx and "placed" or st.parked and "melee, parked"
        or st.rate and (st.guessed and "guessed speed" or "measured speed") or "bracket"
    print(string.format("|cFF33D94DASF|r yards %s  (bracket %s-%s, %s)  checks %d  edges kept %d  offset %+.1f",
        valid and F(st.d) or "no target", F(st.lo), F(st.hi), mode, #rungs, #st.fixes, Offset()))
    print(string.format("   position %s  target speed %.1f  closing %s yd/s  position lag %.3f s",
        st.x and "yes" or "NO", Speed("target"), st.rate and string.format("%+.1f", st.rate) or "-", SavedLag()))
    -- Melee's parts: your melee ability (Wing Clip for a hunter) and Auto
    -- Shot, and the melee check built from them (which the yard row reads).
    local function YN(v) return v == true and "yes" or v == false and "no" or "-" end
    local mAbility, mAuto = bands.MeleeParts("target")
    print(string.format("   melee ability %s  Auto Shot %s  -> melee check %s  (number %s)",
        YN(mAbility), YN(mAuto), YN(yards.InMelee()), yards.Text() or "-"))
    -- Every check: its yards and what it answers now (yes / no / - for none).
    local parts = {}
    for i = 1, #rungs do
        local rg = rungs[i]
        local now = rg.dead and "off" or ans[i] == true and "yes" or ans[i] == false and "no" or "-"
        local r = rg.r and string.format("%g", math.floor(rg.r * 10 + 0.5) / 10)
            or string.format("learning %d/3", min(#(LearnedList(rg.key) or {}), 3))
        parts[#parts + 1] = string.format("%s %s %s", r, rg.name, now)
    end
    print("   checks: " .. table.concat(parts, ", "))
    local db = AppelSwingsForeverDB and AppelSwingsForeverDB.yards_calib or {}
    for id, pts in pairs(db) do
        local a, k = yards.Fit(pts)
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id) or id
        local why = ""
        if not a then
            -- Why not yet: the yards its hits span (needs 8), and the raw speed
            -- they suggest (a projectile is 5-150 yd/s; huge = no travel time).
            local lo, hi = huge, -huge
            for i = 1, #pts do lo, hi = min(lo, pts[i].d), max(hi, pts[i].d) end
            local _, rk = Line(pts)
            why = string.format(" (hits span %.1f yd, raw %s)", #pts > 0 and hi - lo or 0,
                rk and rk > 0 and string.format("%.0f yd/s", 1 / rk) or "no travel time")
        end
        print(string.format("   %s: %d hits, %s%s", tostring(name), #pts,
            a and string.format("%.0f yd/s, %+.2fs", 1 / k, a) or "still learning", why))
    end
end
