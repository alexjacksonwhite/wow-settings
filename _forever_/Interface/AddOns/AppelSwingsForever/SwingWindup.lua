local _, addon_data = ...
local swing = addon_data.swing
local player, P = swing.player, swing.P
local Unsnap, OnePixel = P.Unsnap, P.OnePixel
local RANGED_SLOT, BowKey, SavedReload, sessionReload = P.RANGED_SLOT, P.BowKey, P.SavedReload, P.sessionReload

-- The Auto Shot windup: its line, Quick Shots, the move line.

-- The windup is the part of the reload where moving holds the shot back:
-- 0.5s scaled by ranged haste. Haste is this reload divided by the bow's
-- tooltip speed, since the live ranged speed is hidden in combat. If the
-- tooltip can't be read yet, we fall back to a flat 0.5s and keep retrying.
--
-- The line marks the windup plus a latency allowance (WindupExtra) as a
-- share of the running reload, so the fill keeps a steady speed and the line
-- moves instead when haste changes.
local Windup
do
    local speedKey, speed, retryAt = nil, nil, 0

    -- The unhasted windup: 0.5, unless set with /asf windup <sec>.
    function swing.WindupBase()
        local v = AppelSwingsForeverDB and tonumber(AppelSwingsForeverDB.windup)
        return v and v > 0 and v < 2 and v or 0.5
    end

    -- World latency (round trip) in seconds. The game only refreshes it every
    -- ~30s, so we read it at most once a second. Right after a login it reads
    -- 0 for a while; until then the last session's ping stands in (saved as
    -- last_ping), since a guess far off it put the first reload's line in
    -- the wrong place.
    local PING_FALLBACK = 0.12
    local pingAt, ping = -1, nil
    function swing.Ping()
        local now = GetTime()
        if now - pingAt >= 1 then
            pingAt = now
            local ok, _, _, _, world = pcall(GetNetStats)
            if ok and type(world) == "number" and not (issecretvalue and issecretvalue(world))
                and world > 0 and world < 2000 then
                ping = world / 1000
                if AppelSwingsForeverDB then AppelSwingsForeverDB.last_ping = ping end
            end
        end
        if ping then return ping end
        local saved = AppelSwingsForeverDB and tonumber(AppelSwingsForeverDB.last_ping)
        return saved and saved > 0 and saved < 2 and saved or PING_FALLBACK
    end

    -- Latency compensation: how long before the server's try a stop has to
    -- be, plus the offset slider, or nothing when it's turned off. That's
    -- the ping, then about 0.10 for the server to act on the stop, and a
    -- margin of 0.01 plus a tenth of the ping, since a higher ping also
    -- varies more. With it on, the Auto Shot line is the last moment you can
    -- be standing still.
    -- The ping of the last shot is kept until the next one, so the line only
    -- moves on a shot. Only while the reload ran made it jump when the reload
    -- ran out, right as the fill reached the line.
    function swing.WindupExtra()
        local rb = swing.bars and swing.bars.ranged
        local cfg = rb and rb.cfg
        if cfg and cfg.latency_comp == false then return 0 end
        local offset = cfg and tonumber(cfg.latency_offset_ms) or 0
        local st = swing.state and swing.state.ranged
        local ping = st and st.ping or swing.Ping()
        return math.max(0, ping * 1.1 + 0.11 + offset / 1000)
    end

    -- Right column only: the left one has the DPS line, which can pass for
    -- a speed on low-level bows. First look for the "Speed" label, then fall
    -- back to a bare number.
    local function ParseSpeed(t, bare)
        if type(t) ~= "string" or (issecretvalue and issecretvalue(t)) then return nil end
        t = t:gsub(",", ".")
        local s
        if bare then
            s = t:match("^%s*(%d+%.%d+)%s*$")
        else
            local i = (SPEED and t:find(SPEED, 1, true)) or t:find("Speed", 1, true)
            s = i and t:match("(%d+%.?%d*)", i)
        end
        local n = tonumber(s)
        if n and n > 0.5 and n < 10 then return n end
    end

    local function ReadSpeed(slot)
        local d = C_TooltipInfo and C_TooltipInfo.GetInventoryItem("player", slot)
        if not (d and d.lines) then return nil end
        for pass = 1, 2 do
            for _, l in ipairs(d.lines) do
                local n = ParseSpeed(l.rightText, pass == 2)
                if n then return n end
            end
        end
    end

    -- An equipped weapon's tooltip speed, or nil.
    function swing.WeaponSpeed(slot)
        local ok, v = pcall(ReadSpeed, slot)
        return ok and v or nil
    end

    -- Returns the block (windup + latency extra), its share of the bar, and
    -- the windup alone. The tooltip is retried while item data loads, then
    -- left alone until the gear changes (an empty slot never has a speed).
    local MAX_TRIES, tries = 10, 0
    -- Asked many times per frame, so cached per frame and reload length.
    local memoFrame, memoDur, m1, m2, m3
    local Compute
    function Windup(dur)
        local f = addon_data.core.frameNo
        if f == memoFrame and dur == memoDur then return m1, m2, m3 end
        m1, m2, m3 = Compute(dur)
        memoFrame, memoDur = f, dur
        return m1, m2, m3
    end
    -- A new shot takes a fresh ping right away, mid-frame.
    function swing.ForgetWindup() memoFrame = nil end
    function Compute(dur)
        local key = BowKey()
        if key ~= speedKey then tries = 0 end
        if key ~= speedKey or (not speed and tries < MAX_TRIES and GetTime() >= retryAt) then
            speedKey = key
            local ok, v = pcall(ReadSpeed, RANGED_SLOT)
            speed = ok and v or nil
            if not speed then
                tries = tries + 1
                retryAt = GetTime() + 0.5
            end
        end
        local base, extra = swing.WindupBase(), swing.WindupExtra()
        if not dur or dur <= 0 then return base + extra, nil, base end
        if not speed then return base + extra, (base + extra) / dur, base end
        local wu = base * dur / speed
        local block = wu + extra
        -- Capped so a heavy slow on a fast bow still leaves room to move.
        return block, math.min(block / dur, 0.9), wu
    end
    swing.Windup = Windup
end

-- Quick Shots (+30% ranged speed for 12s, while Aspect of the Hawk stays up;
-- switching aspect ends it early, see QuickShotsShot). Buffs are hidden in
-- combat on
-- Forever, but UNIT_AURA still fires, and Quick Shots procs on an Auto Shot,
-- so an aura change on the same frame as a shot is a proc or refresh.
-- The reload itself runs at the haste of the shot that started it, but the
-- windup runs at the haste when the windup begins. So a proc shortens this
-- reload's windup, and the buff ending before the windup lengthens it again.
-- Only the bar's end moves (st.wuShift); the line stays put.
-- Any other aura changing on a shot frame (a trinket, a buff from someone
-- else) also counts as a proc at first; the next shot's reload shows
-- whether it was one (QS_CONFIRM).
local QS_HASTE, QS_DURATION, QS_END_SLOP = 1.3, 12, 0.15
local qsEndAt, auraAt, shotAt = 0, -1, -1
-- Checked once, on the first shot after a proc: with the buff really up,
-- the reload that shot reports comes back faster than qsBase (the reload
-- from when it procced). One that doesn't was another aura, so the proc is
-- forgotten, and with it the "Quick Shots ended" correction that would
-- make a later reload late. Only that first shot: later on, other haste
-- running out (Rapid Fire) would make a real proc look fake. 1.15 is
-- halfway to Quick Shots' 1.3.
local QS_CONFIRM = 1.15
local qsBase, qsProcAt = nil, -1
local QsTick  -- below

-- The running reload's block, share and windup, including any Quick Shots
-- shift. The share stays the reload's own: haste only moves the line on the
-- next shot.
local function RunBlock(st)
    local s = st.wuShift or 0
    local block, share, pure = Windup(st.dur - s)
    return block + s, share, pure + s
end
swing.RunBlock = RunBlock

local function Shift(st, by, why)
    -- Keep the fill going from where it is now.
    local now = GetTime()
    local p = st.active and swing.Progress("ranged", now)
    if p and p > 0 and p < 1 then st.rbStart, st.rbT, st.rbP = st.start, now, p end
    st.dur = st.dur + by
    st.wuShift = (st.wuShift or 0) + by
    st.qsNote = string.format("%s, windup %+.2fs", why, by)  -- for /asf log
end

local function QsOnShotFrame(now)
    local active = now < qsEndAt
    -- The buff running out right on a shot frame isn't a refresh.
    if active and now >= qsEndAt - QS_END_SLOP then return end
    qsEndAt = now + QS_DURATION
    addon_data.core.tickers.quickshots = QsTick
    if active then return end  -- refresh: haste unchanged
    swing.ForgetLive()
    local st = swing.state.ranged
    if st.dur <= 0 then return end
    qsProcAt = now
    qsBase = st.dur - (st.wuShift or 0)
    -- If the reported reload is already hasted, so is its windup.
    if st.prevDur and st.dur < st.prevDur / QS_CONFIRM then
        qsBase = st.prevDur
        st.qsNote = "Quick Shots proc, already in the reload"  -- for /asf log
        return
    end
    local _, _, pure = RunBlock(st)
    Shift(st, pure / QS_HASTE - pure, "Quick Shots proc")
end

-- A change that only removed auras can't be a proc.
local function OnlyRemoved(info)
    return not info.isFullUpdate and not info.addedAuras and not info.updatedAuraInstanceIDs
        and info.removedAuraInstanceIDs ~= nil
end

addon_data.core.RegisterPlayerEvent("UNIT_AURA", function(_, info)
    -- Anything hidden from the addon counts, as it did without this.
    if type(info) == "table" then
        local ok, removed = pcall(OnlyRemoved, info)
        if ok and removed == true then return end
    end
    auraAt = GetTime()
    if auraAt == shotAt then QsOnShotFrame(auraAt) end
end)

-- Called on every ranged shot, after the new reload is set.
function swing.QuickShotsShot(now)
    shotAt = now
    local st = swing.state.ranged
    -- The first shot after the proc's, with the buff supposedly up: its
    -- reload must be hasted, or there is no Quick Shots (see QS_CONFIRM).
    if qsEndAt > 0 and qsBase and now > qsProcAt then
        local base = qsBase
        qsBase = nil  -- checked; later shots aren't
        if st.dur > base / QS_CONFIRM then
            qsEndAt = 0
            addon_data.core.tickers.quickshots = nil
            st.qsNote = "no Quick Shots on this reload: the last proc was another aura"  -- for /asf log
        end
    end
    -- Ended early (Aspect of the Hawk switched off, say): the last reload ran
    -- hasted, the buff should still be up, but this one comes back slow.
    if st.qsHasted and qsEndAt > 0 and now < qsEndAt and st.prevDur
        and st.dur > st.prevDur * QS_CONFIRM and not (st.rfHasted and now >= swing.RfEndAt()) then
        qsEndAt, qsBase = 0, nil
        addon_data.core.tickers.quickshots = nil
        swing.ForgetLive()
        st.qsNote = "Quick Shots ended early"  -- for /asf log
    end
    -- Whether this reload runs hasted: the buff was already up when it began.
    -- A proc on this very shot only shortens its windup (QsOnShotFrame).
    st.qsHasted = (qsEndAt > 0 and now < qsEndAt) or nil
    st.rfHasted = now < swing.RfEndAt() or nil
    if auraAt == now then QsOnShotFrame(now) end
end

-- The last reload ran hasted, and Quick Shots has run out since with no
-- shot to report the slower one: put it back to unhasted for the next start.
-- In combat Forever hides the live speed, so otherwise a switch-on used the
-- stale hasted reload. Only once that reload is over.
local function Unhaste(st, factor, note)
    local _, _, before = RunBlock(st)
    local ended = st.start + st.dur
    st.dur = (st.dur - (st.wuShift or 0)) * factor
    st.wuShift = nil
    -- Only the next start is slower. Kept at its old end, the finished reload
    -- doesn't come back to life and pull the bar off a switch-on's fill.
    st.start = ended - st.dur
    st.qsNote = note  -- for /asf log
    -- A late shot already planned (a failed press at the switch-on) is a
    -- slower windup after the same try: its try must not move earlier, or a
    -- stop in time reads as too late.
    local _, _, after = RunBlock(st)
    if st.lapEnd then st.lapEnd = st.lapEnd + after - before end
end

function swing.QsUnhaste(st)
    if not st.qsHasted or (qsEndAt > 0 and GetTime() < qsEndAt) then return end
    if st.dur <= 0 or GetTime() < st.start + st.dur then return end
    st.qsHasted = nil
    Unhaste(st, QS_HASTE, "Quick Shots ran out while idle")
end

-- The reload a switch-on from idle should time its windup by. Quick Shots
-- can still be up from a proc on the last shot, whose own reload never ran
-- hasted, so that one is hasted here.
function swing.QsColdReload(st, dur)
    if dur > 0 and not st.qsHasted and qsEndAt > 0 and GetTime() < qsEndAt then
        return dur / QS_HASTE, true
    end
    return dur
end

function swing.QsUp()
    return qsEndAt > 0 and GetTime() < qsEndAt
end

-- Only runs while Quick Shots is up.
function QsTick()
    if qsEndAt == 0 then addon_data.core.tickers.quickshots = nil return end
    local now = GetTime()
    if now < qsEndAt then return end
    qsEndAt, qsBase = 0, nil
    addon_data.core.tickers.quickshots = nil
    swing.ForgetLive()
    local st = swing.state.ranged
    if not (st.active and st.dur > 0) then
        -- Auto Shot off: no shot will report the slower reload.
        if player.autoShotOn == false then swing.QsUnhaste(st) end
        return
    end
    local _, _, pure = RunBlock(st)
    -- Windup hasn't started yet, so it runs at the slower speed.
    if now < st.start + st.dur - pure then
        Shift(st, pure * QS_HASTE - pure, "Quick Shots ended")
    end
end

-- Rapid Fire (+40% ranged speed for 15s). Your own cast, so the event gives
-- its start even in combat. Like Quick Shots, the running reload keeps its
-- length and only a windup that hasn't begun changes speed.
local RF_SPELL, RF_HASTE, RF_DURATION = 3045, 1.4, 15
local rfEndAt = 0

function swing.RfEndAt() return rfEndAt end

function swing.RfUnhaste(st)
    if not st.rfHasted or GetTime() < rfEndAt then return end
    if st.dur <= 0 or GetTime() < st.start + st.dur then return end
    st.rfHasted = nil
    Unhaste(st, RF_HASTE, "Rapid Fire ran out while idle")
end

-- As QsColdReload: the last reload may have run before it was cast.
function swing.RfColdReload(st, dur)
    if dur > 0 and not st.rfHasted and GetTime() < rfEndAt then return dur / RF_HASTE, true end
    return dur
end

-- Only runs while Rapid Fire is up.
local function RfTick()
    local now = GetTime()
    if now < rfEndAt then return end
    addon_data.core.tickers.rapidfire = nil
    swing.ForgetLive()
    local st = swing.state.ranged
    if not (st.active and st.dur > 0) then
        if player.autoShotOn == false then swing.RfUnhaste(st) end
        return
    end
    local _, _, pure = RunBlock(st)
    if now < st.start + st.dur - pure then Shift(st, pure * RF_HASTE - pure, "Rapid Fire ended") end
end

addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, spellID)
    if issecretvalue and issecretvalue(spellID) then return end
    if spellID ~= RF_SPELL then return end
    local now = GetTime()
    rfEndAt = now + RF_DURATION
    addon_data.core.tickers.rapidfire = RfTick
    swing.ForgetLive()
    local st = swing.state.ranged
    if not (st.active and st.dur > 0) then return end
    local _, _, pure = RunBlock(st)
    if now < st.start + st.dur - pure then Shift(st, pure / RF_HASTE - pure, "Rapid Fire") end
end)

-- Default line colours. A picked colour (cfg.windup_color) replaces the
-- light part; the dark rim stays.
local LINE_LIGHT = { 1, 1, 1, 0.9 }
local LINE_DARK  = { 0, 0, 0, 1 }

-- Bronze from the Forever bar frame's lit edge.
local BRONZE_DARK = { 35 / 255, 24 / 255, 13 / 255, 1 }
local BRONZE_LIT  = { 184 / 255, 145 / 255, 98 / 255, 1 }
local BRONZE_HI   = { 212 / 255, 170 / 255, 118 / 255, 1 }

-- Width of the bright part (default 3px); the dark rim is 1px wider each side.
local function LineWidth(cfg)
    local w = math.floor(tonumber(cfg.windup_width) or 3)
    return math.max(1, math.min(10, w))
end

-- parts: { tex, dx (left edge from the line's spot), w }.
-- store is where the textures live (f, or f.wuMirror for the second line of
-- the two-band style); they're always drawn on f.
local function ArtWindupLine(f, store, parts, custom, w)
    if not store.wuBronze then
        store.wuBronze = {
            Unsnap(f:CreateTexture(nil, "ARTWORK", nil, 2)),
            Unsnap(f:CreateTexture(nil, "ARTWORK", nil, 3)),
            Unsnap(f:CreateTexture(nil, "ARTWORK", nil, 3)),
        }
    end
    local t = store.wuBronze
    -- Above the pip, dark rim under the light.
    t[1]:SetDrawLayer("OVERLAY", 6)
    t[2]:SetDrawLayer("OVERLAY", 7)
    t[3]:SetDrawLayer("OVERLAY", 7)
    t[1]:SetColorTexture(unpack(BRONZE_DARK))
    local lit, hi = custom or BRONZE_LIT, custom or BRONZE_HI
    t[2]:SetColorTexture(lit[1], lit[2], lit[3], lit[4] or 1)
    t[3]:SetColorTexture(hi[1], hi[2], hi[3], hi[4] or 1)
    -- Two bronzes side by side, darker on the left (just the lighter at 1px).
    local p = OnePixel()
    local litW = math.floor(w / 2)
    local left = -litW * p
    parts[1] = { tex = t[1], dx = left - p, w = (w + 2) * p, rim = BRONZE_DARK }
    if litW > 0 then
        parts[#parts + 1] = { tex = t[2], dx = left, w = litW * p, light = lit }
    end
    parts[#parts + 1] = { tex = t[3], dx = left + litW * p, w = (w - litW) * p, light = hi }
    f.wuInset = 0
    return true
end

-- The line's colour when none is picked. Also shown on the Ranged page's
-- swatch; picking it unchanged stores nothing.
function swing.WindupStyleColor(cfg)
    local f = swing.bars.ranged
    if f and f.swingArt then return BRONZE_HI end
    -- Use a light border's colour; a dark one would make the line black.
    local b = cfg.plain_border and cfg.border_color
    if b and b[1] * 0.3 + b[2] * 0.59 + b[3] * 0.11 >= 0.35 then return b end
    return LINE_LIGHT
end

-- A light line on a dark one 2px wider, so it shows up on both the fill and
-- the empty track. Kept 1px off the top and bottom so it never touches the
-- border.
local function BuildLineParts(f, cfg, store, parts)
    local custom = type(cfg.windup_color) == "table" and cfg.windup_color or nil
    local w = LineWidth(cfg)
    if f.swingArt then
        ArtWindupLine(f, store, parts, custom, w)
        return
    end
    if not store.wuLine then
        store.wuShade = Unsnap(f:CreateTexture(nil, "OVERLAY", nil, 6))
        store.wuLine = Unsnap(f:CreateTexture(nil, "OVERLAY", nil, 7))
    end
    store.wuShade:SetDrawLayer("OVERLAY", 6)
    store.wuLine:SetDrawLayer("OVERLAY", 7)
    local c = custom or swing.WindupStyleColor(cfg)
    local d = (cfg.plain_border and cfg.border_inner) or LINE_DARK
    store.wuLine:SetColorTexture(c[1], c[2], c[3], c[4] or 1)
    store.wuShade:SetColorTexture(d[1], d[2], d[3], d[4] or 1)
    local p = OnePixel()
    local left = -math.floor(w / 2) * p
    parts[1] = { tex = store.wuShade, dx = left - p, w = (w + 2) * p, rim = d }
    parts[2] = { tex = store.wuLine, dx = left, w = w * p, light = c }
    f.wuInset = p
end

-- Also resets alpha: Bouk's style fades some parts, and a texture reused by
-- another style shouldn't stay see-through.
local function ClearParts(parts)
    for i = 1, #parts do
        parts[i].tex:Hide()
        parts[i].tex:SetAlpha(1)
    end
    wipe(parts)
end

-- The two-band style draws the line twice, the second mirrored.
local TickColour  -- defined with the move line, below

local function StyleWindupLine(f, cfg)
    f.wuParts = f.wuParts or {}
    f.wuParts2 = f.wuParts2 or {}
    ClearParts(f.wuParts)
    ClearParts(f.wuParts2)
    f.asfLineX = nil
    -- Hide the move line; PlaceWindupLine puts it back.
    for _, key in ipairs({ "wuTick", "wuTick2" }) do
        for _, part in ipairs(f[key] or {}) do
            part.tex:Hide()
            part.tex:SetAlpha(1)
        end
    end
    TickColour(f)
    f.asfTickX, f.asfTickX2 = nil, nil
    -- Centre line for Bouk's "Two bands". Same look as the Auto Shot line but
    -- with its own colour, width and border settings, and independent of the
    -- Auto Shot line's on/off.
    f.wuCenter = f.wuCenter or {}
    f.wuCenterStore = f.wuCenterStore or {}
    ClearParts(f.wuCenter)
    if cfg.bouk_style and cfg.bouk_bands and cfg.center_line ~= false then
        local c = type(cfg.center_line_color) == "table" and cfg.center_line_color or swing.CENTER_LINE_COLOR
        BuildLineParts(f, { windup_color = c, windup_width = cfg.center_line_width or 2,
            plain_border = cfg.plain_border, border_color = cfg.border_color,
            border_inner = cfg.border_inner }, f.wuCenterStore, f.wuCenter)
        if cfg.center_line_border ~= true then table.remove(f.wuCenter, 1) end
    end
    -- Line switched off: no parts, so nothing is drawn.
    if cfg.windup_line == false then
        f.wuInset = f.swingArt and 0 or OnePixel()
        return
    end
    -- Height as a share of the bar (default 85%).
    local h = tonumber(cfg.windup_height) or 85
    f.wuHeight = math.max(10, math.min(100, h)) / 100
    BuildLineParts(f, cfg, f, f.wuParts)
    if cfg.two_band then
        f.wuMirror = f.wuMirror or {}
        BuildLineParts(f, cfg, f.wuMirror, f.wuParts2)
        for _, part in ipairs(f.wuParts2) do part.dx = -(part.dx + part.w) end
    end
    -- "Black border" unticked: drop the dark rim.
    if cfg.windup_rim == false then
        for _, parts in ipairs({ f.wuParts, f.wuParts2 }) do
            if parts[1] and parts[1].rim then
                parts[1].tex:Hide()
                table.remove(parts, 1)
            end
        end
    end
end

-- Live ranged speed, polled every 0.1s. Always hidden in combat on Forever.
local LIVE_POLL = 0.1
local liveReload, nextLivePoll = nil, 0
local LIVE_RECENT = 5
local liveLast, liveLastAt

-- Check for a hidden value before comparing, or it errors.
local function ReadLiveReload()
    if not UnitRangedDamage then return nil end
    local ok, spd = pcall(UnitRangedDamage, "player")
    if not ok or type(spd) ~= "number" or (issecretvalue and issecretvalue(spd)) then return nil end
    if spd > 0.5 and spd < 10 then return spd end
end

local function PollLiveReload(now)
    if now < nextLivePoll then return liveReload end
    nextLivePoll = now + LIVE_POLL
    local v = ReadLiveReload()
    liveReload = v
    if v then liveLast, liveLastAt = v, now end
    return v
end

-- Combat hides the live speed, but one read just before it still counts:
-- Rapid Fire popped before the pull has to time the first shot.
function swing.RecentLive(now)
    return liveLastAt and now - liveLastAt < LIVE_RECENT and liveLast or nil
end
-- A haste buff started or ended since that read: it's the old speed now.
-- Used after Rapid Fire ran out, a switch-on took its faster reload.
function swing.ForgetLive()
    liveLastAt = nil
end

-- Pop-in and slide times for the line. Set to effectively instant.
local WINDUP_POP, LINE_SLIDE = 1e-6, 1e-6

-- height: share of the bar's height, defaults to the Auto Shot line's.
local function AnchorWindupLine(f, x, grow, parts, height)
    parts = parts or f.wuParts
    local inset = f.wuInset or 0
    local top, bottom = inset, inset
    local span = (height or f.wuHeight or 1) * grow
    if span < 1 then
        -- Snap to whole pixels.
        local p = OnePixel()
        local innerPx = math.max(0, math.floor((f:GetHeight() - inset * 2) / p + 0.5))
        local linePx = math.floor(innerPx * span + 0.5)
        -- One pixel taller if needed so the gaps above and below match.
        if grow >= 1 and (innerPx - linePx) % 2 == 1 and linePx < innerPx then
            linePx = linePx + 1
        end
        local gap = innerPx - linePx
        local topGap = math.ceil(gap / 2)
        top = inset + topGap * p
        bottom = inset + (gap - topGap) * p
    end
    for i = 1, #parts do
        local part = parts[i]
        local tex = part.tex
        tex:ClearAllPoints()
        tex:SetPoint("TOPLEFT", f, "TOPLEFT", x + part.dx, -top)
        tex:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", x + part.dx, bottom)
        tex:SetWidth(part.w)
    end
end

-- The move line: from here on you can start moving and the shot still goes
-- off, because as far as the server is concerned it's already fired. It's
-- only accurate if you stood still the whole reload. After any stop the shot
-- can come up to ~0.5s late, so any move hides the line until the next shot.
-- Light blue by default, since green is the ranged fill.
swing.MOVE_TICK_COLOR = { 0.35, 0.75, 1, 1 }
local TICK_GRACE = 0.25
local TICK_DELAY = 0.3

function TickColour(f)
    local c = f.cfg and type(f.cfg.move_tick_color) == "table" and f.cfg.move_tick_color
        or swing.MOVE_TICK_COLOR
    for _, key in ipairs({ "wuTick", "wuTick2" }) do
        local t = f[key]
        if t then t[2].tex:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end
    end
end

-- Whether you're moving: movement events, or being in the air.
player.moving = false
-- How long before the bar's end you can start moving and still get the
-- shot: about ping + 0.10.
local function MoveWindow()
    return swing.Ping() + 0.10
end
-- The move line sits this far inside the window. Without a margin, ping
-- jitter occasionally cost the shot.
local TRUST_MARGIN = 0.05
-- How late a move can start and still be counted on to let the shot fire:
-- the move line's own edge. Moves between this and the full window were
-- seen cancelling the shot with no word from the game, and the bar sat full.
local function TrustWindow()
    return MoveWindow() - TRUST_MARGIN
end
-- Shots land up to about this long after the bar's end on the same try, so
-- a move that soon after it is still at the windup's very end.
local SHOT_NOISE = 0.1

player.moveStopAt, player.moveStartAt = -1, -1
-- A jump in place sends no movement event, but the server still counts it
-- as moving and Auto Shot fails. So being in the air (jumping or falling)
-- counts as moving until you land.
-- Losing control (polymorph, fear, stun) counts too: Auto Shot can't wind
-- up then, and once you're free it starts like after a stop. Without it the
-- bar sat full through the crowd control and the windup never showed.
do
    local keys, air, cc, jumpAt = false, false, false, -1
    local JUMP_GRACE = 0.1  -- IsFalling can lag the jump by a frame or two
    local function Update(now)
        local m = keys or air or cc
        if m == player.moving then return end
        if m then
            player.moving, player.moveStartAt = true, now
            if swing.LapOnMove then swing.LapOnMove(true, now) end
            -- Hides the move line until the next shot (see above).
            swing.state.ranged.movedSince = true
        else
            player.moving, player.moveStopAt = false, now
            if swing.LapOnMove then swing.LapOnMove(false, now) end
        end
    end
    -- A hidden answer counts as not falling. Checked first, since comparing
    -- one errors.
    local function FallingNow()
        local v = IsFalling()
        if issecretvalue and issecretvalue(v) then return false end
        return v == true
    end
    local function Falling()
        if not IsFalling then return false end
        local ok, v = pcall(FallingNow)
        return ok and v == true
    end
    local function SetAir(on, now)
        if air == on then return end
        air = on
        if swing.LogAir then swing.LogAir(on, now, keys) end
        Update(now)
    end
    -- The game can send stop and start in turn every frame for a moment
    -- (holding a move key while a cast like Aimed Shot holds you in place),
    -- and the bar followed each flip. You're standing through it, so a start
    -- only counts once no stop has followed it for START_SETTLE; it then
    -- counts from when it happened, so the timing stays exact. A stop
    -- counts at once.
    local START_SETTLE = 0.04
    local startPendingAt
    local function StartTick()
        if not startPendingAt then addon_data.core.tickers.movestart = nil return end
        if GetTime() - startPendingAt < START_SETTLE then return end
        addon_data.core.tickers.movestart = nil
        local at = startPendingAt
        startPendingAt = nil
        if keys then return end
        keys = true
        Update(at)
        if swing.LogMove then swing.LogMove(true, at) end
    end
    -- After a loading screen.
    function swing.ResetMoving(on)
        keys, air, cc, player.moving, startPendingAt = on, false, false, on, nil
    end
    -- Asked every frame: there's no event for every kind of crowd control.
    -- A hidden answer counts as in control.
    local function ControlLost()
        if not HasFullControl then return false end
        local ok, v = pcall(HasFullControl)
        if not ok or (issecretvalue and issecretvalue(v)) then return false end
        return v == false
    end
    addon_data.core.tickers.control = function()
        local lost = ControlLost()
        if lost == cc then return end
        cc = lost
        local now = GetTime()
        Update(now)
        if swing.LogBarNote then swing.LogBarNote(lost and "lost control" or "control back") end
    end
    -- Aimed Shot holds you in place for its whole cast, but the game can
    -- still send a move start then (seen 50 ms long, past START_SETTLE).
    -- Tracked by the cast's own events; a long-gone one counts as over.
    local AIM_MAX = 4
    local aimKey, aimAt
    local function Key(guid)
        if guid == nil or (issecretvalue and issecretvalue(guid)) then return true end
        return guid
    end
    local function Aiming(now)
        if aimKey and now - aimAt > AIM_MAX then aimKey = nil end
        return aimKey ~= nil
    end
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_START", function(_, guid, id)
        if swing.IsAimedShot and swing.IsAimedShot(id) then aimKey, aimAt = Key(guid), GetTime() end
    end)
    local function AimEnd(_, guid, id)
        if not aimKey or not (swing.IsAimedShot and swing.IsAimedShot(id)) then return end
        -- Pressing it again mid-cast fails that press, not the cast.
        local k = Key(guid)
        if k ~= true and aimKey ~= true and k ~= aimKey then return end
        aimKey = nil
    end
    for _, e in ipairs({ "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_FAILED",
        "UNIT_SPELLCAST_SUCCEEDED" }) do
        addon_data.core.RegisterPlayerEvent(e, AimEnd)
    end
    addon_data.core.RegisterEvent("PLAYER_STARTED_MOVING", function()
        if keys then return end
        local now = GetTime()
        if Aiming(now) then
            if swing.LogMoveStart then swing.LogMoveStart(now, "aimed") end
            return
        end
        startPendingAt = now
        addon_data.core.tickers.movestart = StartTick
    end)
    addon_data.core.RegisterEvent("PLAYER_STOPPED_MOVING", function()
        -- A start that hadn't counted yet: as if it never came.
        if startPendingAt then
            if swing.LogMoveStart then swing.LogMoveStart(startPendingAt, "cut") end
            startPendingAt = nil
            return
        end
        if not keys then return end
        keys = false
        local now = GetTime()
        Update(now)
        if swing.LogMove then swing.LogMove(false, now) end
    end)
    -- Needs IsFalling to tell when you land, or a jump would never end.
    if IsFalling and hooksecurefunc and JumpOrAscendStart then
        hooksecurefunc("JumpOrAscendStart", function()
            local now = GetTime()
            jumpAt = now
            SetAir(true, now)
        end)
    end
    addon_data.core.tickers.air = function()
        if not IsFalling then return end
        local now = GetTime()
        local f = Falling()
        if f then
            SetAir(true, now)
        elseif air and now - jumpAt >= JUMP_GRACE then
            SetAir(false, now)
        end
    end
end

-- Moving, or stopped only just now, when a shot is reported.
local MOVE_JUST_NOW = 0.15
function swing.MovedJustNow(now)
    return player.moving or now - player.moveStopAt < MOVE_JUST_NOW
end
-- Draws one move line. f[key] holds its textures, f[xKey] where its visible
-- part starts. mirror is the second band of the two-band style. edge is how
-- far the fill has got; the line disappears under it as it passes.
local function PlaceOneTick(f, key, xKey, x, mirror, edge)
    local t = f[key]
    if not t then
        if not x then return end
        t = {
            { tex = Unsnap(f:CreateTexture(nil, "OVERLAY", nil, 6)) },
            { tex = Unsnap(f:CreateTexture(nil, "OVERLAY", nil, 7)) },
        }
        t[1].tex:SetColorTexture(unpack(LINE_DARK))
        f[key] = t
        TickColour(f)
    end
    local cfg = f.cfg or {}
    local p = OnePixel()
    local w, cut = 0, 0
    if x then
        -- A wide line can't draw past the bar's end.
        local ix = f.track and f.track[1] or 0
        local room = mirror and (x - ix) or (f:GetWidth() - ix - x)
        w = math.max(1, math.min(math.floor(tonumber(cfg.move_tick_width) or 2), math.floor(room / p)))
        if edge then
            local over = mirror and (x - edge) or (edge - x)
            if over > 0 then cut = math.min(w, math.floor(over / p + 0.5)) end
        end
        if cut >= w then x = nil end
    end
    local from = x and (x + (mirror and -cut or cut) * p) or nil
    if from == f[xKey] and w == t.w then return end
    f[xKey], t.w = from, w
    for _, part in ipairs(t) do part.tex:SetShown(from ~= nil) end
    if not from then return end
    local h = tonumber(cfg.move_tick_height) or tonumber(cfg.windup_height) or 85
    -- Left edge on the spot and wider lines grow towards the shot. Centred,
    -- the left edge of a wide line would sit before the safe moment.
    local vis = w - cut
    t[1].dx, t[1].w = -p, (vis + 2) * p
    t[2].dx, t[2].w = 0, vis * p
    if mirror then
        for _, part in ipairs(t) do part.dx = -(part.dx + part.w) end
    end
    AnchorWindupLine(f, from, 1, t, math.max(10, math.min(100, h)) / 100)
end

local function PlaceMoveTick(f, xm, xm2, edge, edge2)
    PlaceOneTick(f, "wuTick", "asfTickX", xm, false, edge)
    PlaceOneTick(f, "wuTick2", "asfTickX2", xm2, true, edge2)
end

-- Which reload to place the line for: the running one, else the live speed,
-- else the last known one, else the bow's saved reload.
local function LineReload(f, st, live, inCombat)
    local dur
    if st.active then
        dur = st.dur
    elseif live then
        -- Ignore rounding differences.
        dur = (math.abs(live - st.dur) < 0.02) and st.dur or live
    elseif f.asfLineDur then
        -- Live speed not read yet: keep whatever the line was last placed for.
        dur = f.asfLineDur
    else
        dur = inCombat and st.dur or 0
        if dur <= 0 then dur = sessionReload[BowKey()] or SavedReload() or st.dur end
    end
    if dur and dur > 0 and (st.active or live) then f.asfLineDur = dur end
    return dur
end

-- Where the lines go: the Auto Shot line (x, and x2 for the second band) and
-- the move line (xm, xm2) with the fill's edge under it. nil where none shows.
local function LineSpots(f, st, dur, wu, share, two, trackW, inCombat, now)
    local x, x2, xm, xm2, edge, edge2
    if share and dur > wu then
        local ix = f.track and f.track[1] or 0
        local q = addon_data.core.QuantizePx
        local due = st.start + st.dur
        local preview = (swing.preview or swing.panelPreview) and not inCombat
        -- The move line only shows on a reload you've stood through. It's
        -- kept a little past the reload's end so it doesn't blink out just
        -- before the shot, and skipped for TICK_DELAY after a shot so it
        -- doesn't flash while kiting (unless you stood through the last one
        -- too). The options preview always shows it.
        local tick = f.cfg and f.cfg.move_tick == true and (preview
            or (st.dur > 0 and st.start > 0 and not st.movedSince and not player.moving
                and now < due + TICK_GRACE
                and (st.stoodLast or now - (st.swungAt or 0) >= TICK_DELAY)))
        -- Uses the ping the reload started with, like the Auto Shot line.
        local win = (dur == st.dur and st.ping) and st.ping + 0.10 or MoveWindow()
        local tickAt = 1 - (win - TRUST_MARGIN) / dur
        local bouk = f.cfg and f.cfg.bouk_style and not two
        local boukBands = bouk and f.cfg.bouk_bands and true or false
        if bouk then
            -- In Bouk's style the shot phase fills the whole bar, so the move
            -- line is placed within that phase, and only once it's showing.
            local ls = 1 - share
            tickAt = tickAt > ls and (tickAt - ls) / (1 - ls) or nil
            tick = tick and tickAt ~= nil and (preview or now >= due - wu)
        end
        if not tick then tickAt = nil end
        -- How far the fill has got, read from what's drawn.
        if tick then
            if boukBands then
                local r, rl = f.asfBoukR, f.asfBoukRL
                edge = ix + trackW / 2 + ((r and r:IsShown()) and r:GetWidth() or 0)
                edge2 = ix + trackW / 2 - ((rl and rl:IsShown()) and rl:GetWidth() or 0)
            elseif bouk then
                local r = f.asfBoukR
                edge = ix + ((r and r:IsShown()) and r:GetWidth() or 0)
            else
                edge = ix + ((f.fill and f.fill:IsShown()) and f.fill:GetWidth() or 0)
                local f2 = f.fill2
                if two and f2 then edge2 = ix + trackW - (f2:IsShown() and f2:GetWidth() or 0) end
            end
        end
        if two then
            local reach = trackW / 2 * (1 - share)
            x = q(ix + reach)
            x2 = q(ix + trackW - reach)
            if tick then
                xm = q(ix + trackW / 2 * tickAt)
                xm2 = q(ix + trackW - trackW / 2 * tickAt)
            end
        else
            x = q(ix + trackW * (1 - share))
            if tick and boukBands then
                xm = q(ix + trackW / 2 * (1 + tickAt))
                xm2 = q(ix + trackW / 2 * (1 - tickAt))
            elseif tick then
                xm = q(ix + trackW * tickAt)
            end
        end
    end
    return x, x2, xm, xm2, edge, edge2
end

-- A new line pops in; one that's already showing slides to its new spot.
local function MoveLine(f, x, x2, two, parts2, now)
    local s = f.wuSlide
    if s and x and not f.wuPopAt then
        local t = math.min(1, (now - s.at) / LINE_SLIDE)
        local e = t * (2 - t)  -- ease-out
        local q = addon_data.core.QuantizePx
        s.drawn = q(s.x + (x - s.x) * e)
        AnchorWindupLine(f, s.drawn, 1)
        if two and x2 then
            s.drawn2 = q((s.x2 or x2) + (x2 - (s.x2 or x2)) * e)
            f.asfLineX2 = s.drawn2
            AnchorWindupLine(f, s.drawn2, 1, parts2)
        end
        if t >= 1 then f.wuSlide = nil end
        return
    end
    if two and x2 and not f.wuPopAt then
        if x2 ~= f.asfLineX2 then
            f.asfLineX2 = x2
            AnchorWindupLine(f, x2, 1, parts2)
        end
    end
    if not f.wuPopAt then return end
    local t = (now - f.wuPopAt) / WINDUP_POP
    local grow = 1
    if t < 1 then
        grow = t * (1.15 - 0.15 * t)
    else
        f.wuPopAt = nil
    end
    AnchorWindupLine(f, x, grow)
    if two and x2 then
        f.asfLineX2 = x2
        AnchorWindupLine(f, x2, grow, parts2)
    end
end

-- Places the Auto Shot line and the move line every frame. The line only
-- actually moves when its spot changes.
local function PlaceWindupLine(f, trackW, inCombat, now)
    local parts = f.wuParts
    -- The spot is needed by the Auto Shot line, the move line and "Colour
    -- past line", and any of them can be on without the others.
    local lineOn = parts and parts[1] ~= nil
    local cfg = f.cfg
    local pastOn = cfg and cfg.past_on and not cfg.bouk_style
    local tickOn = cfg and cfg.move_tick == true
    -- Bouk's style always needs the spot for its zone, line or no line.
    local spotOn = pastOn or (cfg and cfg.bouk_style)
    if not (lineOn or spotOn or tickOn) then
        f.asfLineX, f.asfLineX2 = nil, nil
        PlaceMoveTick(f)
        return
    end
    local live = PollLiveReload(now)
    local st = swing.state.ranged
    -- Haste only moves the line on the next shot. While a reload runs, or its
    -- shot is still coming, the line stays where that reload put it;
    -- otherwise it jittered right before shots when Quick Shots came or went.
    -- The exception is a switch-on from idle, which takes the live speed
    -- (ApplyStart), so the line follows it instead of jumping to an old
    -- hasted reload and back.
    local on = player.pendingOn
    local fromIdle = on ~= nil and not st.active
        and on - player.autoOffAt >= P.AUTO_FLICKER and st.start + st.dur <= on
    local hold = st.dur > 0 and st.start > 0
        and (st.active or player.autoShotOn or (on ~= nil and not fromIdle) or inCombat)
    local dur = hold and st.dur or LineReload(f, st, live, inCombat)
    if hold then f.asfLineDur = st.dur end
    -- In two-band style each band is half the track.
    local parts2 = f.wuParts2
    local two = parts2 and parts2[1] ~= nil
    local wu, share
    if hold then
        wu, share = RunBlock(st)
    else
        wu, share = Windup(dur)
    end
    local x, x2, xm, xm2, edge, edge2 = LineSpots(f, st, dur, wu, share, two, trackW, inCombat, now)
    PlaceMoveTick(f, xm, xm2, edge, edge2)
    if not lineOn then
        if spotOn and x and f.asfLineX and x ~= f.asfLineX and swing.LogLineMove then
            swing.LogLineMove(f.asfLineX, x, trackW, (st.active and "running reload"
                or ((not hold and live) and "live speed" or "last reload")) .. ", no line drawn",
                dur, st.wuShift)
        end
        if spotOn then f.asfLineX, f.asfLineX2 = x, x2 else f.asfLineX, f.asfLineX2 = nil, nil end
        return
    end
    -- asfLineRedo: restyled, so show it again in place instead of popping in.
    if x ~= f.asfLineX or f.asfLineRedo then
        f.asfLineRedo = nil
        local old = f.asfLineX
        f.asfLineX = x
        if x and old and swing.LogLineMove then
            swing.LogLineMove(old, x, trackW, st.active and "running reload"
                or ((not hold and live) and "live speed" or "last reload"),
                dur, st.wuShift)
        end
        for i = 1, #parts do parts[i].tex:SetShown(x ~= nil) end
        if two then
            for i = 1, #parts2 do parts2[i].tex:SetShown(x2 ~= nil) end
        end
        if x and old and not f.wuPopAt then
            -- Reuse one table per bar.
            local s, n = f.wuSlide, f.wuSlideT or {}
            f.wuSlideT = n
            n.x, n.x2, n.at = s and s.drawn or old, s and s.drawn2 or f.asfLineX2, now
            n.drawn, n.drawn2 = nil, nil
            f.wuSlide = n
        else
            f.wuSlide = nil
            f.wuPopAt = x and now or nil
        end
    end
    MoveLine(f, x, x2, two, parts2, now)
end

P.Windup, P.RunBlock, P.PollLiveReload, P.MoveWindow = Windup, RunBlock, PollLiveReload, MoveWindow
P.TrustWindow, P.SHOT_NOISE = TrustWindow, SHOT_NOISE
P.StyleWindupLine, P.AnchorWindupLine, P.PlaceWindupLine = StyleWindupLine, AnchorWindupLine, PlaceWindupLine
