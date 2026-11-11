local _, addon_data = ...
local config = addon_data.config
local inner = config.inner
local DEFAULTS, DeepCopy, Near = inner.DEFAULTS, inner.DeepCopy, inner.Near

-- Frames and their saved positions: the default stack, flush stacking, applying settings.

--------------------------------------------------------------------------
-- Frames and position persistence
--------------------------------------------------------------------------

local function Frames()
    local out = {}
    local sw = addon_data.swing
    if sw and sw.bars then
        out.mh = sw.bars.mh
        out.oh = sw.bars.oh
        out.ranged = sw.bars.ranged
        out.mob = sw.bars.mob
        out.power = sw.bars.power
        out.health = sw.bars.health
    end
    if addon_data.bands then out.bands = addon_data.bands.strip end
    if addon_data.castbar then out.castbar = addon_data.castbar.frame end
    return out
end

local function SavePosition(key, f)
    local db = config.DB()
    local point, _, relPoint, x, y = f:GetPoint()
    db.positions[key] = { point = point, relPoint = relPoint, x = x, y = y }
end

-- Default positions, matching the SetPoint in each file. Written out rather
-- than read off the frame, which the layout cache may already have moved.
-- Spaced so no two default-sized frames touch.
local DEFAULT_POS = {
    mob     = { point = "CENTER", relPoint = "CENTER", x = 0, y = -140 },
    bands   = { point = "CENTER", relPoint = "CENTER", x = 0, y = -175 },
    ranged  = { point = "CENTER", relPoint = "CENTER", x = 0, y = -210 },
    mh      = { point = "CENTER", relPoint = "CENTER", x = 0, y = -232 },
    oh      = { point = "CENTER", relPoint = "CENTER", x = 0, y = -254 },
    castbar = { point = "CENTER", relPoint = "CENTER", x = 0, y = -281 },
    power   = { point = "CENTER", relPoint = "CENTER", x = 0, y = -305 },
    health  = { point = "CENTER", relPoint = "CENTER", x = 0, y = -327 },
}
-- Top to bottom, as stacked above.
local DEFAULT_ORDER = { "mob", "bands", "ranged", "mh", "oh", "castbar", "power", "health" }

local FrameRect

-- A gap between stacked bars counts as theirs up to this (UI units); a bar
-- dragged further off is not a stack to follow.
local STACK_GAP_MAX = 8

-- A frame with no saved spot goes under the bar above it in the default
-- stack, where that bar is drawn now, as far below it as that bar is below
-- the one above it (the default stack's own gap when those are not stacked).
-- Frames are placed top down (ApplySettings), so the bar above is in place.
-- Without a drawn bar above: the default spot, each step down the stack
-- rounded on its own so equal steps are equal pixels.
-- Whether a section is switched on in its settings (shown in play). A bar
-- switched off takes no room in the default stack: the bars below close up
-- under the nearest one that is on. (Melee classes have most off: Ranged,
-- Range check, Enemy swing, Power bar, and the castbar when Blizzard's is used.)
local function InStack(db, key)
    if key == "castbar" then return not db.use_blizzard_castbar end
    if key == "bands" then return db.bands and db.bands.enabled ~= false end
    local b = db.bars and db.bars[key]
    return b ~= nil and not b.hidden
end

-- On and part of the default stack. stack_apart: frames a style placed on
-- their own (Äppel's castbar under the power bar, and the switched-off ones
-- waiting in the middle): the bars around them stack as if they were not
-- there, also once one is turned on.
local function StackMember(db, key)
    return InStack(db, key) and not (db.stack_apart and db.stack_apart[key])
end

-- Frames that sit apart from the bars even in a flush stack.
local NOT_FLUSH = { bands = true, mob = true }

-- How far apart two bars of a flush stack (Äppel) sit, from their
-- FrameRects (a above, b below) and frames: plain line borders on both
-- (seamPx, SwingBorders.lua) share one line, drawn as one border; any
-- other border (art, a Random roll's) touches the other's edge to edge,
-- never drawn over it.
-- Äppel keeps the ranged bar's bottom border and the main hand's top border
-- as two lines, edge to edge, instead of one shared seam. The castbar sits
-- the same way under the bar above it, so both gaps match.
local function OwnBorders(ka, kb)
    return config.DB().appel_look == true and ((ka == "ranged" and kb == "mh") or kb == "castbar")
end
local function FlushGap(a, b, fa, fb, ka, kb)
    if fa and fa.seamPx and fb and fb.seamPx and not OwnBorders(ka, kb) then
        return math.max(a[8], b and b[8] or 0)
    end
    return a[6] + (b and b[6] or 0)
end

local function DefaultPos(key)
    local home = DEFAULT_POS[key]
    if not home then return nil end
    local px, R = addon_data.core.PixelSize(), addon_data.core.QuantizePx
    local db = config.DB()
    local frames, i = Frames(), 1
    while DEFAULT_ORDER[i] and DEFAULT_ORDER[i] ~= key do i = i + 1 end
    -- The nearest bars above that are on; the spacing still the default
    -- stack's step from the slot right above (on or not).
    local j = i - 1
    while j >= 1 and not StackMember(db, DEFAULT_ORDER[j]) do j = j - 1 end
    local j2 = j - 1
    while j2 >= 1 and not StackMember(db, DEFAULT_ORDER[j2]) do j2 = j2 - 1 end
    local above, above2, slotAbove = DEFAULT_ORDER[j], DEFAULT_ORDER[j2], DEFAULT_ORDER[i - 1]
    local f = frames[key]
    local a = above and frames[above] and FrameRect(frames[above])
    if f and a then
        local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local h = R(f:GetHeight() * s)
        db.stack_gaps = type(db.stack_gaps) == "table" and db.stack_gaps or {}
        local gap = DEFAULT_POS[slotAbove].y - home.y - ((a[4] - a[2]) + h) / 2
        if db.stack_flush and not NOT_FLUSH[key] and not NOT_FLUSH[above] then
            -- Flush (Äppel): right under the bar above (FlushGap).
            gap = FlushGap(a, FrameRect(f), frames[above], f, above, key)
        else
            local b = above2 and frames[above2] and FrameRect(frames[above2])
            local stacked = false
            if b and math.abs((b[1] + b[3]) - (a[1] + a[3])) < px * 2 then
                local g = b[2] - a[4]
                if g >= 0 and g <= STACK_GAP_MAX then gap, stacked = g, true end
            end
            -- The bar above was dragged off its own stack: this one keeps the gap
            -- it had under it (remembered, saved), rather than the default
            -- stack's wider spacing, so the bars that follow stay as they were.
            local kept = tonumber(db.stack_gaps[key])
            if not stacked and kept and kept >= 0 and kept <= STACK_GAP_MAX then gap = kept end
        end
        -- Äppel: the ranged bar sits higher by what its own bottom border
        -- needs (OwnBorders), so the main hand under it stays where it was.
        if key == "ranged" and db.stack_flush and StackMember(db, "mh") and frames.mh
            and OwnBorders("ranged", "mh") then
            -- Border reaches straight from the frames: they need no spot yet.
            local sw, U = addon_data.swing, UIParent:GetEffectiveScale()
            local _, ry1, _, gy1 = sw.BorderReach(f)
            local _, ry2, _, gy2 = sw.BorderReach(frames.mh)
            local k1, k2 = f:GetEffectiveScale() / U, frames.mh:GetEffectiveScale() / U
            gap = gap - ((ry1 * k1 + ry2 * k2) - math.max(gy1 * k1, gy2 * k2))
        end
        gap = math.max(R(gap), 0)
        db.stack_gaps[key] = gap
        local x = (a[1] + a[3]) / 2 - UIParent:GetWidth() / 2
        local y = a[2] - gap - h / 2 - UIParent:GetHeight() / 2
        return { point = "CENTER", relPoint = "CENTER", x = x / s, y = y / s }
    end
    return inner.HomePos(key)
end

-- The default spot itself, wherever the other bars are: each step down the
-- stack rounded on its own so equal steps are equal pixels.
function inner.HomePos(key)
    local home = DEFAULT_POS[key]
    if not home then return nil end
    local R = addon_data.core.QuantizePx
    local prev = DEFAULT_ORDER[1]
    local y = R(DEFAULT_POS[prev].y)
    for i = 2, #DEFAULT_ORDER do
        if prev == key then break end
        local k = DEFAULT_ORDER[i]
        y = y - R(DEFAULT_POS[prev].y - DEFAULT_POS[k].y)
        prev = k
    end
    return { point = home.point, relPoint = home.relPoint, x = R(home.x), y = y }
end

-- Moves a placed frame (position and size) onto whole screen pixels so 1px
-- borders stay crisp. Only the drawn spot changes; the saved position stays
-- as dragged and is re-snapped on every apply.
local function SnapToPixels(f, point, relPoint, x, y)
    -- The same pixel grid the bars draw on.
    local px, Round = addon_data.core.PixelSize(), addon_data.core.QuantizePx

    local w, h = f:GetSize()
    if w and w > 0 and h and h > 0 then
        f:SetSize(math.max(Round(w), px), math.max(Round(h), px))
    end

    local left, top = f:GetLeft(), f:GetTop()
    if not left or not top then return end
    f:ClearAllPoints()
    f:SetPoint(point, UIParent, relPoint, x + Round(left) - left, y + Round(top) - top)
end

local function RestorePosition(key, f)
    local db = config.DB()
    -- No saved position (never dragged, or just reset): back to where the
    -- frame was created, so Reset visibly puts it home.
    local p = db.positions[key] or DefaultPos(key)
    if not p then return end
    local point, relPoint = p.point or "CENTER", p.relPoint or p.point or "CENTER"
    local x, y = p.x or 0, p.y or 0
    f:ClearAllPoints()
    f:SetPoint(point, UIParent, relPoint, x, y)
    SnapToPixels(f, point, relPoint, x, y)
end

-- Whether a dropped frame may snap to this one: only one you can see right
-- now. A castbar between casts, a range strip with no target or a bar faded
-- out of combat is invisible, and snapping to it would look like snapping to
-- nothing.
local function Snappable(f)
    if not f:IsVisible() then return false end
    return (f.GetEffectiveAlpha and f:GetEffectiveAlpha() or 1) > 0.05
end

-- A frame's rectangle, in UIParent units, then its border's reach and seam
-- gap (swing.BorderReach), scaled the same way.
function FrameRect(f)
    local l, b, w, h = f:GetRect()
    if not l then return nil end
    local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local rx, ry, gx, gy = addon_data.swing.BorderReach(f)
    return { l * k, b * k, (l + w) * k, (b + h) * k, rx * k, ry * k, gx * k, gy * k }
end

-- The horizontal and vertical gap between two rectangles (negative when
-- they overlap on that axis).
local function Gaps(a, b)
    return math.max(b[1] - a[3], a[1] - b[3]), math.max(b[2] - a[4], a[2] - b[4])
end

-- The frames that follow key's: the unplaced bars straight under it in the
-- default stack (DefaultPos), each under the one above. A dropped bar never
-- snaps to these: they move with it. Frames out of the stack (switched off,
-- waiting in the middle; or placed apart) are passed over, as DefaultPos does.
local function Followers(key)
    local db, frames, out = config.DB(), Frames(), {}
    local i = 1
    while DEFAULT_ORDER[i] and DEFAULT_ORDER[i] ~= key do i = i + 1 end
    for j = i + 1, #DEFAULT_ORDER do
        local k = DEFAULT_ORDER[j]
        if StackMember(db, k) then
            if db.positions[k] then break end
            if frames[k] then out[frames[k]] = true end
        end
    end
    return out
end

-- A frame about to move (a drag starting, a nudge, the X/Y boxes): the bars
-- that would follow it are pinned where they are drawn, so only it moves.
-- Bars snapped together stay separate afterwards; dropping one against
-- another still snaps it there (SnapOnDrop). Pinned before the drag, they
-- are also things it can snap to.
function config.PinFollowers(key)
    local follows = Followers(key)
    if not next(follows) then return end
    for k, f in pairs(Frames()) do
        if follows[f] then SavePosition(k, f) end
    end
end

-- On drop, as in AppelSwings: a frame whose border touches or overlaps a
-- visible frame's snaps to the nearest side of it, one seam away, so the two
-- borders lie on each other and the seam shows as one border. Stacked on a
-- frame of the same width it also lines up with it (side by side, the same
-- height). Only the dropped frame moves, even if it then overlaps a third.
-- Adjusts the saved spot.
local function SnapOnDrop(key, f)
    local me = FrameRect(f)
    if not me then return end
    -- Half a pixel of slack, so edge-to-edge borders count as touching.
    local slack = addon_data.core.PixelSize() / 2
    local best, bestCost
    local follows = Followers(key)
    for _, o in pairs(Frames()) do
        if o ~= f and not follows[o] and Snappable(o) then
            local r = FrameRect(o)
            local gx, gy
            if r then gx, gy = Gaps(me, r) end
            -- The borders' boxes overlap (or just touch) on both axes.
            if r and gx < me[5] + r[5] + slack and gy < me[6] + r[6] + slack then
                local gh, gv = math.max(me[7], r[7]), math.max(me[8], r[8])
                local sameW = math.abs((me[3] - me[1]) - (r[3] - r[1])) < slack * 2
                local sameH = math.abs((me[4] - me[2]) - (r[4] - r[2])) < slack * 2
                local ax = sameW and (r[1] - me[1]) or 0
                local ay = sameH and (r[2] - me[2]) or 0
                local moves = {
                    { ax, r[4] + gv - me[2] },  -- above it
                    { ax, r[2] - gv - me[4] },  -- below it
                    { r[3] + gh - me[1], ay },  -- right of it
                    { r[1] - gh - me[3], ay },  -- left of it
                }
                for i = 1, 4 do
                    -- Nearest by the seam direction; lining up is a bonus.
                    local m = moves[i]
                    local cost = math.abs(i <= 2 and m[2] or m[1])
                    if not bestCost or cost < bestCost then best, bestCost = m, cost end
                end
            end
        end
    end
    if not best then return end
    local p = config.DB().positions[key]
    local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    p.x, p.y = (p.x or 0) + best[1] / s, (p.y or 0) + best[2] / s
end

-- Bars that touch stay touching when one changes size or border: the
-- frames that sat against a resized one move with its edge, and the ones
-- against those move along, so nothing ends up overlapping or gapped.
-- before/after: { key = FrameRect } from just before and just after an
-- apply. Returns { key = { dx, dy } } in UIParent units.
function config.SeamMoves(before, after, slack)
    local changed = {}
    for k, a in pairs(after) do
        local b = before[k]
        if b and (math.abs((a[3] - a[1]) - (b[3] - b[1])) > slack
            or math.abs((a[4] - a[2]) - (b[4] - b[2])) > slack
            or math.abs(a[5] - b[5]) > slack or math.abs(a[6] - b[6]) > slack
            -- Same reach, different seam gap (Black thick to an outer+inner
            -- style): the neighbour must still step in or out.
            or math.abs(a[7] - b[7]) > slack or math.abs(a[8] - b[8]) > slack) then
            changed[k] = true
        end
    end
    -- Whether b sat against a before, and on which side of it.
    local function Side(a, b)
        if a[1] < b[3] and a[3] > b[1] then
            local seam = math.max(a[8], b[8])
            if math.abs((b[2] - a[4]) - seam) <= slack then return "above" end
            if math.abs((a[2] - b[4]) - seam) <= slack then return "below" end
        end
        if a[2] < b[4] and a[4] > b[2] then
            local seam = math.max(a[7], b[7])
            if math.abs((b[1] - a[3]) - seam) <= slack then return "right" end
            if math.abs((a[1] - b[3]) - seam) <= slack then return "left" end
        end
    end
    -- How far o must move, given that k moves by (dx, dy), to sit against
    -- k's new edge on side s. When both changed (a Style button, Random),
    -- only the change in the seam's gap counts, so each keeps its own spot;
    -- otherwise o lies against k's new edge, one seam away.
    local function Place(k, o, s, dx, dy)
        local a0, a1, b0, b1 = before[k], after[k], before[o], after[o]
        local both = changed[k] and changed[o]
        if s == "above" or s == "below" then
            local seam = math.max(a1[8], b1[8])
            local d
            if both then
                d = seam - math.max(a0[8], b0[8])
            elseif s == "above" then
                d = a1[4] + seam - b1[2]
            else
                d = b1[4] + seam - a1[2]
            end
            return dx, dy + (s == "above" and d or -d)
        end
        local seam = math.max(a1[7], b1[7])
        local d
        if both then
            d = seam - math.max(a0[7], b0[7])
        elseif s == "right" then
            d = a1[3] + seam - b1[1]
        else
            d = b1[3] + seam - a1[1]
        end
        return dx + (s == "right" and d or -d), dy
    end
    -- Each group of touching frames is laid out once, from one frame that
    -- stays: its lowest changed frame (then leftmost). Every frame is placed
    -- against the one it was reached from, so each seam is settled exactly
    -- once; a frame between two changed ones can no longer be pushed both
    -- ways at once.
    local keys = {}
    for k in pairs(after) do
        if before[k] then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local moves, placed = {}, {}
    while true do
        local anchor
        for _, k in ipairs(keys) do
            if changed[k] and not placed[k] and (not anchor
                or after[k][2] < after[anchor][2] - slack
                or (math.abs(after[k][2] - after[anchor][2]) <= slack and after[k][1] < after[anchor][1])) then
                anchor = k
            end
        end
        if not anchor then break end
        placed[anchor] = { 0, 0 }
        local queue, i = { anchor }, 1
        while queue[i] do
            local k = queue[i]
            for _, o in ipairs(keys) do
                if not placed[o] then
                    local s = Side(before[k], before[o])
                    if s then
                        placed[o] = { Place(k, o, s, placed[k][1], placed[k][2]) }
                        queue[#queue + 1] = o
                    end
                end
            end
            i = i + 1
        end
    end
    for k, m in pairs(placed) do
        if math.abs(m[1]) > slack or math.abs(m[2]) > slack then moves[k] = m end
    end
    return moves
end

-- The frames on screen now, by FrameRect.
local function Rects()
    local out = {}
    for key, f in pairs(Frames()) do
        if f and Snappable(f) then out[key] = FrameRect(f) end
    end
    return out
end

-- Where the frames were last drawn from: a later apply that comes with
-- new positions (a drag, a profile, an undo) keeps them as they are.
local drawnPositions

local function SamePositions(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, p in pairs(a) do
        local q = b[k]
        if type(q) ~= "table" or p.x ~= q.x or p.y ~= q.y or p.point ~= q.point then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

-- Placed again top down, so the bars that follow a moved one go with it.
local function PlaceAll(frames)
    for _, key in ipairs(DEFAULT_ORDER) do
        local f = frames[key]
        if f then RestorePosition(key, f) end
    end
end

-- A flush stack's placed bar (a saved spot) that sat one seam under another
-- frame stays one seam under it, at the new seam: whatever frame it was,
-- by where they were drawn, not by the default stack's order (a bar turned
-- on where it waited apart and dragged into the stack is still "apart").
-- Top down by where they were, so one moved this way carries the ones
-- under it.
local function KeepFlushUnder(db, frames, before, slack)
    local keys = {}
    for k in pairs(before) do
        if frames[k] then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b) return before[a][4] > before[b][4] end)
    for _, key in ipairs(keys) do
        local f, p, b0 = frames[key], db.positions[key], before[key]
        if p then
            for _, up in ipairs(keys) do
                local a0 = before[up]
                if up ~= key and a0[1] < b0[3] and a0[3] > b0[1]
                    and (math.abs((a0[2] - b0[4]) - math.max(a0[8], b0[8], 0)) <= slack
                        or math.abs((a0[2] - b0[4]) - (a0[6] + b0[6])) <= slack) then
                    local a1, b1 = FrameRect(frames[up]), FrameRect(f)
                    -- As DefaultPos: one line, or touching (FlushGap).
                    local dy = a1 and b1 and (a1[2] - FlushGap(a1, b1, frames[up], f, up, key)) - b1[4]
                    if dy and math.abs(dy) > slack then
                        local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
                        db.positions[key] = { point = p.point, relPoint = p.relPoint, x = p.x, y = (p.y or 0) + dy / s }
                        PlaceAll(frames)
                    end
                    break
                end
            end
        end
    end
end

local function KeepSeams(db, before)
    local frames = Frames()
    local after = Rects()
    local slack = addon_data.core.PixelSize() / 2
    local all = {}
    for k, r in pairs(before) do all[k] = r end
    -- In a flush stack (Vanilla, Äppel) a bar with no saved spot is placed
    -- one seam under the bar above it anyway (DefaultPos): it takes no part,
    -- not even as a link. A health bar under the power bar was the lowest of
    -- the group, so it stayed still and pushed the power bar into the main
    -- hand on a Random roll; then it joined the castbar's group and pushed
    -- the power bar down. The placed bars right under such a bar are kept
    -- under it after (KeepFlushUnder).
    if db.stack_flush then
        for key in pairs(frames) do
            if not db.positions[key] then before[key], after[key] = nil, nil end
        end
    end
    local moves = config.SeamMoves(before, after, slack)
    local moved = false
    for key, m in pairs(moves) do
        local f = frames[key]
        local p = db.positions[key] or DefaultPos(key)
        if f and p then
            local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
            db.positions[key] = { point = p.point, relPoint = p.relPoint,
                x = (p.x or 0) + m[1] / s, y = (p.y or 0) + m[2] / s }
            moved = true
        end
    end
    if moved then PlaceAll(frames) end
    if db.stack_flush then KeepFlushUnder(db, frames, all, slack) end
end


local function HookDragSaving()
    for key, f in pairs(Frames()) do
        if f and not f.__asfHooked then
            f.__asfHooked = true
            -- The game's layout cache would put a dragged frame back where it
            -- was left before this addon runs; positions are this addon's job.
            if f.SetUserPlaced then pcall(f.SetUserPlaced, f, false) end
            f:HookScript("OnDragStart", function(self)
                if not self.asfDragBlocked then config.PinFollowers(key) end
            end)
            local prev = f:GetScript("OnDragStop")
            f:SetScript("OnDragStop", function(self, ...)
                -- A drag refused because frames are locked: nothing moved.
                if self.asfDragBlocked then
                    self.asfDragBlocked = nil
                    return
                end
                if prev then prev(self, ...) end
                if self.SetUserPlaced then pcall(self.SetUserPlaced, self, false) end
                SavePosition(key, self)
                SnapOnDrop(key, self)
                -- Snap as soon as it is dropped, not only after a reload.
                RestorePosition(key, self)
                -- Drawn where saved: a border change after a drag outside
                -- edit mode (no apply) must still keep the seams.
                drawnPositions = DeepCopy(config.DB().positions)
                -- The X/Y boxes follow a drag.
                config.RefreshPanel()
            end)
        end
    end
end

-- Run at the start of every apply, in order, with the settings table:
-- edit mode records an undo step (EditMode.lua), before anything is drawn.
config.applyHooks = {}
-- Run when a whole snapshot is put in place (a profile, an undo): what the
-- hooks remember about the old settings no longer holds.
config.snapshotHooks = {}
-- Run at the very end of every apply, after the frames are drawn and
-- placed (and touching bars kept touching): edit mode folds those moves
-- into the undo step of the change that caused them.
config.afterApplyHooks = {}

function config.ApplySettings()
    local db = config.DB()
    -- Protected: a hook that breaks must never stop the settings applying;
    -- its error still goes to the error handler (BugTabs, the error frame).
    for i = 1, #config.applyHooks do
        local ok, err = pcall(config.applyHooks[i], db)
        if not ok then geterrorhandler()(err) end
    end
    -- Only a change of look or size here (positions as last drawn): note
    -- where everything is, so touching bars can be kept touching.
    local before = drawnPositions and SamePositions(drawnPositions, db.positions) and Rects() or nil

    -- Blizzard's own swing timer art (the Forever style) shows untinted only
    -- while the bar keeps its default colour: any other colour tints it, from
    -- wherever it came (the picker, Random, Paste, a profile). Only the
    -- picker switched it before, so a colour from elsewhere did not show
    -- Untouched, it looks exactly like Blizzard's bars.
    for _, slot in ipairs({ "mh", "oh", "ranged" }) do
        local bar, def = db.bars[slot], DEFAULTS.bars[slot]
        local c = bar and bar.color
        if bar and bar.atlas_raw and c and def and def.color
            and not Near(c, def.color[1], def.color[2], def.color[3]) then
            bar.atlas_raw = nil
        end
    end

    -- Each section on its own: one that breaks (a bad value in its settings)
    -- is reported but never stops the others being styled and placed.
    local function Try(fn, ...)
        local ok, err = pcall(fn, ...)
        if not ok then geterrorhandler()(err) end
    end
    if addon_data.swing and addon_data.swing.ApplyStyle then
        for _, slot in ipairs({ "mh", "oh", "ranged", "mob", "power", "health" }) do
            Try(addon_data.swing.ApplyStyle, slot, db.bars[slot])
        end
    end
    if addon_data.bands and addon_data.bands.ApplyStyle then
        Try(addon_data.bands.ApplyStyle, db.bands)
    end
    if addon_data.castbar then
        if addon_data.castbar.ApplyStyle then
            Try(addon_data.castbar.ApplyStyle, db.castbar)
        end
        if addon_data.castbar.SetUseBlizzard then
            Try(addon_data.castbar.SetUseBlizzard, db.use_blizzard_castbar)
        end
    end

    -- Top down: a frame with no saved spot sits under the one above it.
    local frames = Frames()
    for _, key in ipairs(DEFAULT_ORDER) do
        local f = frames[key]
        if f then
            RestorePosition(key, f)
            -- Clickable only while it can be seen and frames are not locked
            -- (the alpha last set; the per-frame update keeps it so after).
            addon_data.swing.SetClickable(f, (f.asfAlpha or f:GetAlpha()) > 0)
        end
    end
    -- After a Style pick the bars start from their default spots: moving the
    -- touching ones along (Äppel's flush stack) would save spots for them.
    if before and not inner.freshLayout then KeepSeams(db, before) end
    inner.freshLayout = nil
    drawnPositions = DeepCopy(db.positions)
    for i = 1, #config.afterApplyHooks do
        local ok, err = pcall(config.afterApplyHooks[i], db)
        if not ok then geterrorhandler()(err) end
    end
end


inner.DEFAULT_POS, inner.DEFAULT_ORDER, inner.Frames, inner.InStack = DEFAULT_POS, DEFAULT_ORDER, Frames, InStack
inner.DefaultPos, inner.Followers, inner.HookDragSaving = DefaultPos, Followers, HookDragSaving
