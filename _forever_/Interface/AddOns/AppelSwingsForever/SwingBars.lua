local _, addon_data = ...
local swing = addon_data.swing
local player, P = swing.player, swing.P
local InMeleeReach, RunBlock, MoveWindow, PlaceWindupLine = P.InMeleeReach, P.RunBlock, P.MoveWindow, P.PlaceWindupLine
local OffSettled  -- below, with the windup zone

-- Per-frame drawing for every bar: fill, pip, timer, alpha (UpdateBars).

-- Bars show at once when combat starts and fade to their out-of-combat
-- alpha over BAR_FADE when it ends, in step with the fill fading out.
local BAR_FADE = 0.2

-- The addon's own fader, timed exactly as Blizzard's UIFrameFade (the alpha
-- moves by the frames' elapsed time, start set at once, end on the last
-- step), but its own: Blizzard's keeps one list for every fading frame in
-- the UI, which this left alone. A ticker that only runs while something fades.
local fading = {}   -- frame -> { from, to, dur, t, hide }
local finished = {}
local function FadeTick(elapsed)
    if not next(fading) then addon_data.core.tickers.fades = nil return end
    local frameNo = addon_data.core.frameNo
    for f, s in pairs(fading) do
        -- Its first step is the frame after it started, as Blizzard's.
        if s.at ~= frameNo then s.t = s.t + elapsed end
        if s.at == frameNo then
            -- started this frame: alpha already at its start
        elseif s.t < s.dur then
            f:SetAlpha(s.from + (s.to - s.from) * s.t / s.dur)
        else
            f:SetAlpha(s.to)
            fading[f] = nil
            if s.hide then finished[#finished + 1] = f end
        end
    end
    -- Hidden after the walk: a hide can start another fade.
    for i = #finished, 1, -1 do
        local f = table.remove(finished, i)
        f:Hide()
    end
end
local function Fade(f, from, to, hide)
    local s = fading[f] or {}
    s.from, s.to, s.dur, s.t, s.hide, s.at = from, to, BAR_FADE, 0, hide, addon_data.core.frameNo
    fading[f] = s
    f:SetAlpha(from)
    f:Show()
    addon_data.core.tickers.fades = FadeTick
end
-- Stops a fade where it is (the caller sets the alpha it wants).
function swing.StopFade(f) fading[f] = nil end

-- Fades f from `from` down to `to`. Returns false if it can't, so the caller
-- sets the alpha directly. The range strip uses it too.
local function FadeBarDown(f, from, to)
    if not f:IsVisible() then return false end
    Fade(f, from, to, false)
    return true
end
swing.FadeBarDown = FadeBarDown

-- Fades f out completely, then hides it.
function swing.FadeAway(f)
    if not f:IsVisible() then return f:Hide() end
    Fade(f, f:GetAlpha(), 0, true)
end

-- The bars always stay on screen (faded out of combat) so they can be found
-- and dragged. Only the fill width changes every frame; everything else is
-- only set when it changes, compared with what we set last time (f.asf*).
-- ApplyStyle clears those so a restyle redraws everything.
-- In edit mode every bar shows (switched-off ones dimmed), and idle bars
-- loop their fill so you can see how they look.
local PREVIEW_LOOP = 2
swing.preview = false
function swing.SetPreview(on)
    swing.preview = on and true or false
    for _, f in pairs(swing.bars) do
        f.asfShown, f.asfAlpha = nil, nil
    end
    -- Switched-off power/health bars show dimmed here, so give them a value.
    swing.RefreshPower()
    swing.RefreshHealth()
end

local function SetBarAlpha(f, cfg)
    local a = 1
    if swing.preview then
        a = (cfg and cfg.hidden) and 0.4 or 1
    elseif not player.inCombat and cfg then
        a = cfg.ooc_alpha or 1
        -- Fully shown during the windup, and while Auto Shot is on (pulling),
        -- whatever the out-of-combat alpha is.
        if a > 0 and f.asfInZone then a = 1 end
        if f.asfShooting or f.asfBkMulti or f.asfBkAimed then a = 1 end
        -- With the options open, keep it at least faintly visible.
        if swing.panelPreview then a = math.max(a, 0.4) end
    end
    -- "Hide when idle": only shown while the fill is moving, like Bouk's
    -- WeakAura, with no fade either way. Only on bars without a windup zone
    -- (melee bars and Bouk's style), and never in the options.
    local STILL_HIDE = 0.05
    local hide = cfg and cfg.hide_idle and not (swing.preview or swing.panelPreview)
        and (f ~= swing.bars.ranged or cfg.bouk_style)
        and not (f.asfBkMulti or f.asfBkAimed)
        and addon_data.core.DrawTime() - (f.asfMovedAt or 0) > STILL_HIDE
    if hide then a = 0 end
    if f == swing.bars.ranged and swing.ClipIdleHide then swing.ClipIdleHide(hide and true or false) end
    -- Compare with what we set, not GetAlpha(), which returns a float that
    -- never matches exactly.
    if f.asfAlpha ~= a then
        local was = f.asfAlpha
        f.asfAlpha = a
        -- Invisible bars can't be clicked, so they can't be dragged off unseen;
        -- nor can any bar while frames are locked.
        swing.SetClickable(f, a > 0)
        -- Going up is instant; going down out of combat fades.
        if not (not player.inCombat and not hide and was and a < was and FadeBarDown(f, was, a)) then
            swing.StopFade(f)
            f:SetAlpha(a)
        end
    end
end

-- The enemy bar's label and dimming.
local function SyncMobBar(f, cfg, mobStatus)
    -- The status shows even with the label off, since it says when the bar
    -- can't be trusted.
    if f.asfMobStatus ~= mobStatus then
        f.asfMobStatus = mobStatus
        local labelOn = not (cfg and cfg.show_label == false)
        f.text:SetText(labelOn and ((cfg and cfg.label or "") .. (mobStatus and ("  " .. mobStatus) or ""))
            or mobStatus or "")
        f.text:SetShown(labelOn or mobStatus ~= nil)
    end
    -- Dimmed while still learning the mob's rhythm, or with several on you.
    local dim = mobStatus == "learning" or mobStatus == "several on you"
    if f.asfMobDim ~= dim then
        f.asfMobDim = dim
        f.asfIdleA = nil
    end
end

-- Auto Shot is off for real: past the flicker window, or turned off by the
-- game with a reason.
function OffSettled(now)
    if player.autoShotOn ~= false or player.pendingOn then return false end
    return swing.state.ranged.blockedAt == player.autoOffAt or now - player.autoOffAt >= P.AUTO_FLICKER
end

-- The windup zone while you stand still: fills towards full at the bar's
-- own pace, or glides to an earlier shot one of your presses brought
-- forward, or (late: pace) to a late shot the game told us about.
-- rs: ranged state, ls: the line's share, zt: the zone's time,
-- shown/dt: last frame's fill and the time since.
-- While you're spamming the zone doesn't slow for a late shot, since a press
-- will likely beat it and the speed-up after a slowdown read as a rush. With
-- no press lately it paces to the shot, but never below PACE_FLOOR of its own
-- pace, so it stays close to flat and may wait a little at full.
local SPAM_KEEP, PACE_FLOOR = 0.5, 0.8

-- Auto Shot going off after a press went through doesn't stop that press's
-- windup, the shot still fires (the game does this on "Target too close").
local function PressRun(rs, now)
    return rs.pressDue and rs.pressThroughAt and player.autoOffAt >= rs.pressThroughAt
        and now < rs.pressDue + 0.1 or false
end
local function ZoneStanding(f, rs, ls, zt, lineT, shown, dt, now)
    local want
    f.asfZoneHeld = nil
    if not f.asfZoneFrom then
        f.asfZoneFrom = math.max(lineT, player.moveStopAt, f.asfCloseAt or 0)
    end
    -- A press moved the shot sooner: glide so it's full exactly then. Only
    -- ever faster, never slowed for a later shot (that felt laggy). Not for
    -- a shot time only guessed from movement.
    local to = not rs.lapGuess and rs.pressDue
        and rs.lapEnd == rs.pressDue and rs.lapEnd or nil
    -- Or one that went through before the reload's end, with no lap: its
    -- shot comes before the lap's end (SwingAutoShot.lua's PressesTick).
    local early = not to and not rs.lapEnd and rs.pressDue
        and rs.pressDue < rs.start + rs.dur and rs.pressDue or nil
    to = to or early
    -- "Late: pace" (the default; right-click the Auto Shot line): a late shot
    -- the game told us about gets the same glide, slower or faster, so the
    -- zone ends on it instead of waiting at the line.
    local pace = not to and not rs.lapGuess and not rs.blocked and rs.lapByServer and rs.lapEnd
        and not (f.cfg and f.cfg.late_wait) and rs.lapEnd or nil
    to = to or pace
    local barV = (1 - ls) / zt
    -- A shot the current pace already reaches in time (later than it would
    -- fill) keeps that pace, never slowing. Measured against the pace it's
    -- going now, not the zone's own: coming from a slow late-shot pace, the
    -- zone's pace filled it early and it sat full waiting.
    local cur = (f.asfHeldV or 0) > 0 and math.min(f.asfHeldV, barV) or barV
    local later = not pace and to and to > now and (to - now) * cur >= 1 - shown
    if later then
        f.asfGlideTo = nil
        want = math.min(1, shown + dt * cur)
        if f.asfZoneLogged ~= to and swing.LogZone then
            f.asfZoneLogged = to
            swing.LogZone(nil)
        end
    elseif to and to > now and (early or to >= rs.start + rs.dur) then
        if f.asfGlideTo ~= to then
            -- From a standstill (held at the line) it goes straight to the
            -- pace that lands on the shot, not the zone's own pace first,
            -- which then braked down to it.
            local v = f.asfHeldV or 0
            if v <= 0 then v = (1 - shown) / (to - now) end
            -- shown is last frame's fill, so start there or this frame stands still.
            f.asfGlideTo, f.asfGlideAt, f.asfGlideP, f.asfGlideV = to, now - dt, shown, v
            local pressing = rs.lastPressAt and now - rs.lastPressAt < SPAM_KEEP
            f.asfGlideEnd = pace and math.min(to, now + (1 - shown) / (barV * (pressing and 1 or PACE_FLOOR))) or to
            if f.asfZoneLogged ~= to and swing.LogZone then
                f.asfZoneLogged = to
                swing.LogZone(now + (1 - shown) / barV - to)
            end
        end
        -- A press's shot just picks up its pace; a late one eases in.
        want = swing.ZoneGlide(f.asfGlideP, f.asfGlideV,
            f.asfGlideEnd - f.asfGlideAt, now - f.asfGlideAt, not pace and swing.PRESS_EASE or nil)
    else
        f.asfGlideTo = nil
        want = ls + (1 - ls) * math.min(1, (now - f.asfZoneFrom) / zt)
        -- Carry on from where a drop left it, never jump back up.
        if want > shown + dt * (1 - ls) / zt + 1e-6 then
            want = math.min(want, shown + dt * (1 - ls) / zt)
        end
    end
    -- First shot from rest: follows the switch-on's timing while that's
    -- still the shot.
    if f.asfFreshTo then
        if rs.lapEnd == f.asfFreshTo or f.asfFreshPend then
            local span = f.asfFreshTo - f.asfFreshAt
            local share = f.asfFreshCold and swing.ColdShare(f.asfFreshAt, f.asfFreshTo, now)
                or math.min(1, (now - f.asfFreshAt) / span)
            local onTime = ls + (1 - ls) * share
            -- Fell behind after a hold (Auto Shot toggled quickly while the
            -- server kept shooting): catch up with a glide instead of a jump.
            if f.asfCatchTo ~= f.asfFreshTo and dt > 0 and f.asfDropAt and f.asfDropAt >= now - dt - 1e-6
                and onTime > shown + 1.5 * dt * (1 - ls) / span + 1e-6 then
                f.asfCatchTo, f.asfCatchAt, f.asfCatchP = f.asfFreshTo, now - dt, shown
            end
            if f.asfCatchTo == f.asfFreshTo then
                want = swing.ZoneGlide(f.asfCatchP, (1 - ls) / span,
                    f.asfFreshTo - f.asfCatchAt, now - f.asfCatchAt)
            else
                want = onTime
            end
        else
            f.asfFreshTo = nil
        end
    end
    want = math.min(1, math.max(shown, want))
    if dt > 0 then f.asfHeldV = (want - shown) / dt end
    return want
end

-- Whether Auto Shot can't reach a living, attackable target (dead zone or
-- too far). False when it can, or when the game doesn't say.
local SPELL_AUTO_SHOT = 75
-- The second value says which check answered, for /asf log.
local function ShotOutOfRange()
    -- The client's own Auto Shot range signal first; the spell range check
    -- can come back unanswered in combat. When the swing check answers "in
    -- range" that stands: near the minimum range the spell check can say
    -- "out" while the server still starts the windup.
    local out = swing.RangedOut()
    if out == true then return true, "swing range check" end
    if out == false then return false end
    local b = addon_data.bands
    if not (b and b.SpellInRange and b.ValidTarget and b.ValidTarget("target")) then return false end
    local r = b.SpellInRange(SPELL_AUTO_SHOT, "target")
    if r == false then return true, "spell range check" end
    -- No answer isn't "in range": keep whatever it said last.
    if r == nil then return nil end
    return false
end

-- Only a clear "in range" from either check, never an unanswered one.
local function InShotRange()
    if swing.RangedOut() == false then return true end
    local b = addon_data.bands
    return b and b.SpellInRange and b.SpellInRange(SPELL_AUTO_SHOT, "target") == true or false
end

-- The windup zone, done the way HunterSwing does it: past the Auto Shot
-- line the fill only grows while you stand still, from when it reached the
-- line or you stopped (whichever was later), at the bar's own pace. Moving
-- drops it back to the line; full, it waits for the shot. Moving after the
-- move line leaves it alone, since that shot still fires.
-- Returns the ranged bar's fill.
local function WindupZone(f, p, now)
    local rs = swing.state.ranged
    -- In melee reach or out of Auto Shot range, no shot can fire. The game's
    -- answer flickers right at the edge, so a change only counts once it has
    -- held for REACH_SETTLE (except on a new target).
    -- Only asked while a reload runs or its shot is due, the only time the
    -- zone can come (an idle bar asked the game every frame for nothing).
    -- Picking up again starts from a fresh answer, as a new target does.
    -- Coming back in reach has to hold longer (BACK_SETTLE): at the edge of
    -- range the spell check flips to "in" for moments with no shot possible,
    -- and each one started the zone filling again.
    local REACH_SETTLE, BACK_SETTLE = 0.1, 0.3
    if p and rs.dur > 0 and rs.start > 0 and f.asfZoneMode then
        local reach, why = InMeleeReach(), "melee reach"
        if not reach then reach, why = ShotOutOfRange() end
        if reach == nil then reach = f.asfReachRaw or false end
        -- Which check said so, for /asf log.
        if reach then f.asfReachWhy = why end
        if f.asfReachGen ~= swing.reachGen or not f.asfReachOn then
            f.asfReachGen, f.asfReachRaw, f.asfReachAt, f.asfReach = swing.reachGen, reach, now, reach
            -- The first answer isn't a change, so not known to be from before a windup.
            f.asfReachOn, f.asfReachFrom = true, nil
        end
        if reach ~= f.asfReachRaw then f.asfReachRaw, f.asfReachAt = reach, now end
        local settle = (f.asfReach == true and not reach) and BACK_SETTLE or REACH_SETTLE
        if now - f.asfReachAt >= settle then
            -- When it went out of reach, from the game's first word on it.
            if reach == true and f.asfReach == false then f.asfReachFrom = f.asfReachAt end
            if reach ~= true then f.asfReachFrom = nil end
            f.asfReach = reach
        end
    else
        f.asfReachOn = nil
    end
    -- The line's share of the fill (of one band's half with two bands).
    local bandW = f.asfTrackW and (f.twoBand and f.asfTrackW / 2 or f.asfTrackW)
    local ls = f.asfLineX and bandW and bandW > 0
        and (f.asfLineX - (f.track and f.track[1] or 0)) / bandW
    -- Only while a reload runs or its shot is due.
    local zoneOn = p and ls and ls > 0 and ls < 1 and rs.dur > 0 and rs.start > 0
        and f.asfZoneMode and not f.asfLapSolo
    -- When the fill reached the line this reload, backdated slightly to when
    -- it actually crossed so the zone's first frame doesn't stutter.
    if f.asfZoneOf ~= rs.start then f.asfZoneOf, f.asfLineT = rs.start, nil end
    local crossed = zoneOn and not f.asfLineT and p >= ls
    if crossed then
        f.asfLineT = now >= rs.start + rs.dur and now or now - math.min((p - ls) * rs.dur, 0.1)
    end
    local lineT = zoneOn and f.asfLineT
    f.asfInZone = lineT and true or nil
    -- Shooting, so show the bar fully even out of combat.
    f.asfShooting = (player.autoShotOn == true or player.pendingOn ~= nil) or nil
    if not lineT then
        local prevP, prevT = f.asfHeldP, f.asfHeldT
        f.asfHeldP, f.asfHeldT, f.asfZoneFrom, f.asfGlideTo, f.asfHeldV = nil, nil, nil, nil, nil
        f.asfFreshTo, f.asfZoneHeld = nil, nil
        -- A press the game confirmed before the line: pick up its pace now, or
        -- the bar only finds out at the line and sprints. Stays up briefly
        -- past the estimate, since the shot can land a little late.
        local due = zoneOn and not player.moving and not rs.lapGuess and rs.pressDue
        if due and due > now - 0.3 and (not rs.lapEnd or rs.lapEnd == due) then
            if f.asfPreTo ~= due then
                f.asfPreTo, f.asfPreAt, f.asfPreP = due, now - 0.01, f.asfShownP or p
            end
            local want = math.max(p, swing.ZoneGlide(f.asfPreP, 1 / rs.dur, due - f.asfPreAt,
                now - f.asfPreAt, swing.PRESS_EASE))
            f.asfHeldV = prevT and now > prevT and (want - prevP) / (now - prevT) or 1 / rs.dur
            f.asfHeldP, f.asfHeldT = want, now
            return want
        end
        f.asfPreTo = nil
        return p
    end
    -- Came into the zone after the reload ended (switching on from a bar
    -- resting full): start from the line.
    local fresh = crossed and now >= rs.start + rs.dur
    if fresh then f.asfHeldP, f.asfHeldV = ls, 0 end
    -- That first shot is timed from your press to the switch-on's shot.
    if fresh then
        f.asfFreshAt, f.asfFreshTo = rs.lapAt, rs.lapAt and rs.lapEnd and rs.lapEnd > rs.lapAt and rs.lapEnd or nil
        f.asfFreshCold = rs.waited == "lap: switch-on"
    end
    -- After frames out of the zone (a switch-on still settling as the reload
    -- ends), carry on from what was drawn, not from a full bar.
    local shown = f.asfHeldP or (f.asfShownP and math.max(ls, f.asfShownP)) or p or 1
    -- From the line's crossing on the zone's first frame, or that frame stands
    -- still. Coming back to the zone it just carries on from what's drawn.
    local dt = now - (f.asfHeldT or (crossed and lineT) or now)
    -- Zone time: from the line to the reload's end, or the zone's normal
    -- length when coming in after the end.
    local zt = rs.start + rs.dur - lineT
    if zt < 0.5 * rs.dur * (1 - ls) then zt = rs.dur * (1 - ls) end
    -- Locked: you're moving, but the coming shot fires anyway, so the bar
    -- keeps filling. Either the move started past the move line's edge (the
    -- same rule as LapOnMove), held a while past the expected shot since one
    -- after a move right at the edge can land late; or a move during the
    -- windup is waiting on the game's answer (rs.moveCheck), and only an
    -- Auto Shot interrupt drops the bar. Timed from the clock, not the drawn
    -- fill, which can be a frame behind. Never while standing (nothing to
    -- hold; it would only override "out of reach") or with Auto Shot off
    -- (no shot to hold for). On the retry timer only the edge holds it, not
    -- the wait for an answer (LapOnMove's doubt).
    local LOCK_LATE = 0.4
    local _, _, lockPure = RunBlock(rs)
    local lockDue = math.max(rs.start + rs.dur, rs.lapEnd or 0)
    local mc = rs.moveCheck
    local asking = mc and not mc.doubt and rs.start <= mc.at and now < mc.by
    local pressRun = PressRun(rs, now)
    local autoOn = player.autoShotOn ~= false or player.pendingOn ~= nil or pressRun
    local edgeLock = player.moveStopAt <= lockDue - lockPure
        and player.moveStartAt >= lockDue - P.TrustWindow() and player.moveStartAt < lockDue + P.SHOT_NOISE
        and now < lockDue + LOCK_LATE
    local locked = player.moving and autoOn and not rs.blocked and (asking or edgeLock)
    local want
    -- No shot possible from here: held at the line as if moving. Only before
    -- the windup starts, though: the server checks reach when it begins, and
    -- once it runs the shot fires even with the target slipping out of reach.
    -- If the shot doesn't come after all, the failed try or Auto Shot going
    -- off says so.
    -- Gone out of reach before it was due to begin, it never began. Only a
    -- change seen from in reach counts; the check's first answer can be wrong.
    local windupRunning = autoOn and now >= lockDue - lockPure and now < lockDue + LOCK_LATE
        and player.moveStopAt <= lockDue - lockPure
        and not (f.asfReach == true and f.asfReachFrom and f.asfReachFrom < lockDue - lockPure)
    local close = not locked and ((f.asfReach == true and not windupRunning)
        or ((rs.faceBlockAt ~= nil or swing.Channeling(now)) and autoOn))
    -- Spamming while facing away flips Auto Shot off and on every few frames
    -- and each press clears the error, so it stays held for a moment after
    -- one, longer while Auto Shot is still flipping. A press that went through
    -- after the error ends it; one before it was cancelled by turning away.
    local FACE_HOLD, FACE_FLIP, FACE_FLIP_MAX = 0.35, 0.5, 1
    local faceAge = rs.faceErrAt and now - rs.faceErrAt
    if not close and not locked and faceAge
        and (faceAge < FACE_HOLD or (faceAge < FACE_FLIP_MAX and now - player.autoOffAt < FACE_FLIP))
        and not (rs.pressDue and rs.pressThroughAt and rs.pressThroughAt > rs.faceErrAt)
        and not (rs.swungAt and rs.swungAt > rs.faceErrAt) then
        close = true
    end
    if close then f.asfCloseAt = now end
    -- Auto Shot switched off before this shot's move line: no shot is coming,
    -- so hold where it is. An ability cast's quick flicker doesn't count.
    -- Also once a new target has cleared the switch-off's time (autoOffAt 0),
    -- and while the bar waits at the line for Auto Shot (asfOffHold): either
    -- way no shot is coming, but the zone filled and dropped again with every
    -- stop and move.
    local due = math.max(rs.start + rs.dur, rs.lapEnd or 0)
    local dropped = player.autoShotOn == false and not player.pendingOn and not pressRun
        and ((player.autoOffAt > 0 and player.autoOffAt < due - MoveWindow() and not swing.OffByCast())
            or player.autoOffAt == 0 or f.asfOffHold ~= nil)
    -- A late shot the game told us about (a failed try), with "late: wait"
    -- picked: in combat the zone waits at the line, then fills over a normal
    -- windup block, ending on the shot. The default paces the zone to it
    -- instead (ZoneStanding). Not for late shots only guessed from movement,
    -- since those can go either way, nor for a shot your press brought
    -- forward (ZoneStanding speeds up to it). A blocked bar always waits:
    -- it is idle until then and fills the same way.
    local block = RunBlock(rs)
    -- Blocked: no stop to wait for, so the fill only starts with the try
    -- itself. A block early would fill it a little before each failed try.
    local lateAt = rs.lapEnd and rs.lapEnd - (rs.blocked and lockPure or block)
    local waitLate = f.cfg and f.cfg.late_wait
    local late = lateAt and (rs.blocked or (player.inCombat and rs.lapByServer and waitLate))
        and not (rs.pressDue and rs.lapEnd == rs.pressDue)
    -- Don't freeze a windup that's already growing; let it run and wait full.
    if late and shown > ls + 0.01 and f.asfFreshTo ~= rs.lapEnd then late = false end
    if late then f.asfFreshAt, f.asfFreshTo, f.asfFreshCold = lateAt, rs.lapEnd, false end
    -- Switched back on from the line in combat, before it counts: fill on the
    -- press's timing.
    f.asfFreshPend = nil
    if f.asfOffHold and player.pendingOn then
        local at, len = swing.PendingSpan()
        if at then f.asfFreshAt, f.asfFreshTo, f.asfFreshPend, f.asfFreshCold = at, at + len, true, true end
    end
    if not dropped then f.asfEaseAt = nil end
    if not close or player.moving then f.asfReachEaseAt = nil end
    if dropped then
        f.asfDropAt, f.asfCatchTo = now, nil
        f.asfGlideTo, f.asfHeldV = nil, 0
        f.asfZoneHeld = true
        -- Once the switch-off is definite, ease back to the line (in combat,
        -- or out of combat with "Colour past line", since there's no windup
        -- coming).
        local pastOn = f.cfg and f.cfg.past_on and not f.cfg.bouk_style
        if pastOn and crossed and shown > ls then shown = ls end
        if (player.inCombat or pastOn) and OffSettled(now) then
            local DROP_EASE = 0.1
            if not f.asfEaseAt and shown > ls + 1e-6 then f.asfEaseAt, f.asfEaseFrom = now, shown end
            local k = f.asfEaseAt and (now - f.asfEaseAt) / DROP_EASE or 1
            if k >= 1 then
                want = ls
            else
                want = f.asfEaseFrom + (ls - f.asfEaseFrom) * k * (2 - k)  -- ease-out
            end
        else
            want = shown
        end
    elseif (player.moving or close) and not locked then
        -- Straight back to the line; easing it felt like lag.
        f.asfZoneFrom, f.asfGlideTo, f.asfHeldV = nil, nil, 0
        f.asfFreshTo = nil
        f.asfZoneHeld = true
        f.asfDropAt, f.asfCatchTo = now, nil
        want = ls
        -- Out of reach, standing: the game says so late, often with the bar
        -- already past the line, so glide back instead of jumping.
        if close and not player.moving then
            local REACH_EASE = 0.25
            if not f.asfReachEaseAt and shown > ls + 1e-6 then f.asfReachEaseAt, f.asfReachEaseFrom = now, shown end
            local k = f.asfReachEaseAt and (now - f.asfReachEaseAt) / REACH_EASE or 1
            if k < 1 then want = f.asfReachEaseFrom + (ls - f.asfReachEaseFrom) * k * (2 - k) end
        end
    elseif late and now < lateAt and not locked then
        -- Waiting for the late shot's windup: hold at the line.
        f.asfGlideTo, f.asfHeldV, f.asfZoneHeld = nil, 0, true
        want = ls
    else
        want = ZoneStanding(f, rs, ls, zt, lineT, shown, dt, now)
    end
    f.asfHeldP, f.asfHeldT = want, now
    return want
end

-- The ranged bar's fill: full while its shot is coming, the cold start, the
-- windup zone and Classic look. Returns the fill and whether the bar is full
-- waiting on a shot.
local function RangedProgress(f, cfg, p, now)
    -- Blocked (failed tries while standing still) after the reload: no shot
    -- until the next try, so the bar goes idle like Auto Shot being off.
    local rs = swing.state.ranged
    local blocked = false
    -- Your press failed with a facing or range error: no shot until something
    -- changes, so no cold start and no waiting full. A shot ends it too.
    if rs.faceBlockAt and rs.swungAt and rs.swungAt > rs.faceBlockAt then rs.faceBlockAt = nil end
    -- A range hold ends once the game says the target is in reach again.
    if rs.faceBlockAt and rs.faceBlockWhy == "range" and InShotRange() then rs.faceBlockAt = nil end
    -- Only while Auto Shot is on: off, a red error from another ability
    -- (melee in the dead zone) would pull the idle bar up to the line.
    -- Channeling (Mend Pet) holds it the same way: no shot until it ends.
    local faced = (rs.faceBlockAt ~= nil or swing.Channeling(now))
        and (player.autoShotOn ~= false or player.pendingOn ~= nil)
    if not p and rs.blocked and rs.lapEnd and not player.moving then
        local _, _, pure = RunBlock(rs)
        if now < rs.lapEnd - pure then blocked, f.asfLineT = true, nil end
    end
    -- Auto Shot off in combat: the bar stops at the Auto Shot line and stays
    -- there until the next shot or the end of combat. Switching on again fills
    -- from the line.
    -- Only when it was switched off during this fight: one already off when
    -- combat starts (your pet pulling) leaves the bar idle, and the first
    -- shot draws from empty as any first shot does. Nor from a first shot
    -- (cold start), running or just cancelled, nor a bar all but empty: it
    -- jumped from nothing to the line.
    if player.inCombat and player.autoShotOn == false and not player.pendingOn and f.asfZoneMode
        and not PressRun(rs, now)
        and player.autoOffAt >= (player.combatStartAt or 0)
        and f.asfLineX and rs.dur > 0 and rs.start > 0
        and (f.asfOffHold or ((f.asfShownP or 0) > 0.02 and not f.asfLapSolo and not rs.lapSolo)) then
        f.asfOffHold = f.asfOffHold or now
    end
    -- /asf log: Auto Shot off in a fight but not held, once per switch-off,
    -- with what kept it from holding. Not a flicker straight back on, nor a
    -- dead target (its new target resets the switch-off, on purpose).
    if swing.logging and player.inCombat and player.autoShotOn == false and not f.asfOffHold
        and not player.pendingOn and player.autoOffAt > 0 and not PressRun(rs, now)
        and f.asfOffWhyAt ~= player.autoOffAt and swing.LogBarNote then
        f.asfOffWhyAt = player.autoOffAt
        swing.LogBarNote(string.format("Auto Shot off, not held at the line: zone %s, "
            .. "off since combat %s, line %s, reload %s",
            tostring(f.asfZoneMode and true or false), tostring(player.autoOffAt >= (player.combatStartAt or 0)),
            tostring(f.asfLineX ~= nil), tostring(rs.dur > 0 and rs.start > 0)))
    end
    local hold = f.asfOffHold
    if hold and (not player.inCombat or (rs.swungAt and rs.swungAt > hold)) then f.asfOffHold, hold = nil, nil end
    local rangedFull = false
    -- A switch-on that hasn't counted yet keeps a zone just entered too, or
    -- the fill stood still from the reload's end until it counted. Not an
    -- old one from a reload long over: that's a first shot from rest.
    if not p and not blocked and not faced
        and (swing.RangedFull(now) or (player.pendingOn and f.asfLineT and f.asfZoneOf == rs.start
            and now - f.asfLineT < 0.5)) then
        p, rangedFull = 1, true
    end
    -- Blocked in combat also waits at the line.
    local atLine = hold or ((blocked or faced) and player.inCombat and f.asfZoneMode and f.asfLineX
        and rs.dur > 0 and rs.start > 0)
    if not p and atLine then p = 1 end
    -- Second lap over a late shot; for the first shot from idle, only the lap.
    f.asfLap, f.asfLapSolo = swing.LapFill(f, rangedFull, now)
    if atLine or faced then f.asfLapSolo = nil end
    if faced then f.asfLap = nil end
    -- The cold start is drawn from the press, before the switch-on counts.
    if not p and not faced and not f.asfLapSolo and cfg and not cfg.start_full then
        local pl = swing.PendingLap(now)
        if pl then f.asfLap, f.asfLapSolo = pl, true end
    end
    -- The windup zone draws late shots on every style. Bouk's style always
    -- uses it, since its page has no checkbox for it.
    f.asfZoneMode = cfg and (cfg.show_lap ~= false or cfg.bouk_style) or nil
    -- The cold start is the bar's own fill, so it gets the pip too.
    if f.asfLapSolo then p = f.asfLap or 0 end
    -- A cold start that restarts (its press failed, the try comes later), or
    -- one starting under a bar still showing (held at the line), drops back
    -- over SOLO_DROP instead of in one frame, fast first, and the new lap
    -- takes over as soon as it has risen past it. Not on a shot, nor when
    -- your move cancelled it: that drops in the same frame, as the zone does.
    local SOLO_DROP = 0.12
    if f.asfLapSolo then
        local last = f.asfSoloP or ((f.asfIdleA or 1) >= 1 and f.asfShownP) or nil
        local shotNow = rs.swungAt and now - rs.swungAt < 0.05
        if player.moving then f.asfSoloDropAt = nil end
        if not f.asfSoloDropAt and last and p < last - 0.05 and not shotNow and not player.moving then
            f.asfSoloDropAt, f.asfSoloDropFrom = now, last
        end
        local at = f.asfSoloDropAt
        if at then
            local k = (now - at) / SOLO_DROP
            local down = k < 1 and f.asfSoloDropFrom * (1 - k) * (1 - k) or 0
            if down <= p then f.asfSoloDropAt = nil else p = down end
        end
    else
        f.asfSoloDropAt = nil
    end
    p = WindupZone(f, p, now)
    -- If the shot arrives just before the cold start's fill reaches the end,
    -- glide it to full over 0.05s instead of jumping. From further back that
    -- glide would be a whole fake fill in a blink, so the new reload just starts.
    if f.asfLapSolo then
        f.asfSoloP, f.asfSoloT = p, now
    elseif f.asfSoloP then
        local at = swing.state.ranged.swungAt
        if f.asfSoloP < 1 and f.asfSoloP > 0.75 and at and now - at < 0.05 then
            local from = math.min(f.asfSoloT or at, at)
            p = f.asfSoloP + (1 - f.asfSoloP) * (now - from) / (at + 0.05 - from)
        else
            f.asfSoloP = nil
        end
    end
    return p, rangedFull
end

-- An idle bar. With "Start at 100%" it rests full (filling back up at the
-- bar's pace if it went idle short of full); without it, any fill left
-- fades out instead of vanishing. Returns the fill and the fade alpha.
local function IdleFill(f, cfg, slot, p, now)
    local fadeA
    -- Let a fade that's under way finish.
    if p == 0 and f.asfOutAt and not (cfg and cfg.start_full) then p = nil end
    f.asfRest = (not p and cfg and cfg.start_full) and true or nil
    -- If the cold start drawn last frame is gone (a move cancelled it), go to
    -- the Auto Shot line, where that shot will start from.
    local wasPending = f.asfPendingDrawn
    f.asfPendingDrawn = nil
    -- With "Colour past line" and "Start at 100%", the ranged bar rests at
    -- the Auto Shot line instead of full.
    local restLine
    if slot == "ranged" and cfg and cfg.start_full and cfg.past_on and not cfg.bouk_style
        and cfg.past_rest ~= false and f.asfZoneMode and f.asfLineX and f.asfTrackW then
        local bw = f.twoBand and f.asfTrackW / 2 or f.asfTrackW
        local l = bw > 0 and (f.asfLineX - (f.track and f.track[1] or 0)) / bw
        if l and l > 0 and l < 1 then restLine = l end
    end
    if not p then
        p = (cfg and cfg.start_full) and 1 or 0
        -- Just switched on from rest: the first shot fills from the line,
        -- starting at the press.
        if p == 1 and slot == "ranged" and f.asfZoneMode and f.asfLineX and f.asfTrackW then
            local pl = swing.PendingLap(now)
            local bw = f.twoBand and f.asfTrackW / 2 or f.asfTrackW
            local lsh = bw > 0 and (f.asfLineX - (f.track and f.track[1] or 0)) / bw
            if pl and lsh and lsh > 0 and lsh < 1 then
                p, f.asfRest, f.asfPendingDrawn = lsh + (1 - lsh) * pl, nil, true
            elseif lsh and lsh > 0 and lsh < 1 and player.pendingOn and (player.moveStartAt > player.pendingOn
                or (swing.state.ranged.lapAt and swing.state.ranged.lapAt >= player.pendingOn)) then
                -- Cancelled by a move or a failed press: sit at the line.
                p, f.asfRest, f.asfPendingDrawn = lsh, nil, true
            end
        end
        local prev = f.asfShownP
        -- Resting at the line: fill up to it at the bar's pace from below,
        -- ease down to it from above.
        if restLine and p == 1 and not wasPending then
            local REST_EASE = 0.1
            p = restLine
            if prev and prev < restLine - 1e-6 then
                f.asfRestEaseAt = nil
                local d = swing.state.ranged.dur
                if d <= 0 then d = 2 end
                p = math.min(restLine, prev + (now - (f.asfShownT or now)) / d)
            elseif prev and prev > restLine + 1e-6 then
                if not f.asfRestEaseAt then f.asfRestEaseAt, f.asfRestEaseFrom = now, prev end
                local k = (now - f.asfRestEaseAt) / REST_EASE
                if k < 1 then p = f.asfRestEaseFrom + (restLine - f.asfRestEaseFrom) * k * (2 - k) end
            else
                f.asfRestEaseAt = nil
            end
        elseif p == 1 and prev and prev < 1 and not wasPending then
            local d = swing.state[slot] and swing.state[slot].dur or 0
            if d <= 0 then d = 2 end
            p = math.min(1, prev + (now - (f.asfShownT or now)) / d)
        elseif p == 0 and (f.asfOutAt or (prev and prev > 0)) then
            local IDLE_FADE = 0.2  -- = BAR_FADE
            -- Keep drawing it the way it was (cold start or not) while it fades.
            if not f.asfOutAt then
                f.asfOutAt, f.asfOutP = now, prev
                f.asfOutSolo, f.asfOutSoloP = f.asfLastSolo, f.asfLastSoloP
            end
            local k = (now - f.asfOutAt) / IDLE_FADE
            if k < 1 then
                p, fadeA = f.asfOutP, 1 - k
                if slot == "ranged" then f.asfLapSolo, f.asfSoloP = f.asfOutSolo, f.asfOutSoloP end
            else
                f.asfOutAt = nil
            end
        end
    else
        f.asfOutAt = nil
    end
    return p, fadeA
end


-- Fill and pip alpha while fading. The enemy bar's dimming rides on it.
local function SetFillAlpha(f, wantA)
    if f.asfIdleA == wantA then return end
    f.asfIdleA = wantA
    f.fill:SetAlpha(wantA * (f.asfMobDim and 0.4 or 1))
    if f.fill.boost then f.fill.boost:SetAlpha(wantA) end
    if f.fill2 then
        f.fill2:SetAlpha(wantA)
        if f.fill2.boost then f.fill2.boost:SetAlpha(wantA) end
    end
    if f.spark then f.spark:SetAlpha(wantA) end
    if f.spark2 then f.spark2:SetAlpha(wantA) end
end

-- When the fill last grew, for "Hide when idle". Only growth towards a
-- shot or swing that's actually coming counts, not refilling to rest.
local function NoteMotion(f, slot, p, now)
    if p == f.asfMoveP then return end
    local coming = not f.asfRest
        and (slot ~= "ranged" or swing.state.ranged.active or f.asfShooting)
    if coming and p > (f.asfMoveP or 1) then f.asfMovedAt = now end
    f.asfMoveP = p
end

-- Draws the fill at p (two bands fill from both ends). Returns its width,
-- whether anything shows, how far the real edge is past each band's pixel
-- edge (for the pip), and the right band's width.
local function DrawFill(f, two, p, trackW)
    local fw = two and trackW * p / 2 or trackW * p
    -- Only hidden at exactly 0. Under a pixel the soft edge still draws it,
    -- so the pip doesn't blink at the start of every reload.
    local filled = fw > 0
    local off1, off2, w2 = 0, 0, 0
    if filled then
        -- Exact widths, not whole pixels: at high frame rates a reload moves
        -- less than a pixel per frame. Except where two bands are about to
        -- meet, which would leave a see-through line down the middle.
        local meet = two and 2 * fw >= trackW - addon_data.core.PixelSize()
        local exact = not meet
        local q1 = swing.SetFillWidth(f.fill, fw, trackW, f.fromRight, exact)
        off1 = math.min(fw, trackW) - q1
        -- The right band gets at most what's left, so full bands meet exactly.
        if two then
            w2 = meet and trackW - q1 or math.min(fw, trackW - q1)
            off2 = w2 - swing.SetFillWidth(f.fill2, w2, trackW, true, exact)
        end
    end
    -- The pip only glides while the edge moves; at rest it sits on a whole
    -- pixel, or the game blends it and the two bands' pips look different.
    swing.TrailBar(f, f.track and f.track[1] or 0, trackW, two, filled and fw or 0, w2)
    local still = f.asfLastFw and math.abs(fw - f.asfLastFw) < 0.001
    f.asfLastFw = fw
    if still then off1, off2 = 0, 0 end
    if f.asfFill ~= filled then
        f.asfFill = filled
        f.fill:SetShown(filled)
        if two then f.fill2:SetShown(filled) end
    end
    return fw, filled, off1, off2, w2
end

-- Spam cue's word. Its own font, size and outline from the Fonts page;
-- unset, the label's font, nearly the bar's height and a thick outline.
-- a: its opacity. cx: its centre from the bar's left (nil: the bar's
-- middle). maxW: the room it has; a word wider than that shrinks to fit.
local SPAM_TEXT_COLOR = { 1, 0.78, 0.78, 1 }
local function DrawSpamText(f, cfg, on, a, cx, maxW)
    local t = f.asfSpamText
    if not on then
        if t and t:IsShown() then t:Hide() end
        return
    end
    if not t then
        -- Inherits a font, so it always has one: text on a font string
        -- without one is an error.
        t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.asfSpamText = t
    end
    cx = cx and math.floor(cx + 0.5)
    local size = tonumber(cfg.spam_size) or swing.SpamAutoSize(f:GetHeight() - 2 * (f.track and f.track[2] or 0))
    -- All capitals: the text box keeps room below for letters like g and p,
    -- so centring the box sits the word high. A tenth of its size down puts
    -- the capitals in the middle.
    local dy = -size * 0.1
    local pos, ox, oy = cfg.spam_pos, cfg.spam_x or 0, cfg.spam_y or 0
    if t.asfCx ~= cx or t.asfDy ~= dy or not t.asfPlaced or t.asfPos ~= pos or t.asfOx ~= ox or t.asfOy ~= oy then
        t.asfCx, t.asfDy, t.asfPlaced, t.asfPos, t.asfOx, t.asfOy = cx, dy, true, pos, ox, oy
        if pos then
            swing.PlaceText(t, f, pos, ox, oy + dy, (f.track and f.track[1] or 0) + 4)
        else
            t:ClearAllPoints()
            if cx then t:SetPoint("CENTER", f, "LEFT", cx + ox, dy + oy) else t:SetPoint("CENTER", f, "CENTER", ox, dy + oy) end
        end
    end
    local font = cfg.spam_font_path or cfg.font_path or STANDARD_TEXT_FONT
    local flags = cfg.spam_flags or "THICKOUTLINE"
    maxW = maxW and not pos and math.floor(maxW) or nil
    if t.asfSize ~= size or t.asfFont ~= font or t.asfFlags ~= flags or t.asfMaxW ~= maxW then
        t.asfSize, t.asfFont, t.asfFlags, t.asfMaxW = size, font, flags, maxW
        swing.SetFontSafe(t, font, size, flags, false)
        t:SetTextColor(SPAM_TEXT_COLOR[1], SPAM_TEXT_COLOR[2], SPAM_TEXT_COLOR[3], SPAM_TEXT_COLOR[4])
        t:SetText("SPAM")
        local w = t:GetStringWidth()
        if maxW and w and w > maxW and maxW > 0 then
            swing.SetFontSafe(t, font, math.max(6, math.floor(size * maxW / w)), flags, false)
            t:SetText("SPAM")
        end
    end
    t:SetAlpha(a)
    t:Show()
end

-- The ranged bar's extra layers: the second lap, "Colour past line", the
-- spam cue and the shot glow.
local function DrawRanged(f, cfg, p, fw, filled, trackW, two, rangedFull, now, w2)
    -- Not while held out of reach (pressing can't help there).
    local level, leaving, sayWord
    if cfg and cfg.spam_cue ~= false and f.asfReach ~= true and swing.SpamCue then
        level, leaving, sayWord = swing.SpamCue(now)
    end
    local spam = level ~= nil
    -- Second lap only without the zone, and never on the cold start.
    swing.DrawLap(f, not f.asfZoneMode and not f.asfLapSolo and filled and f.asfLap or nil,
        trackW, two, now)
    local ix = f.track and f.track[1] or 0
    local lineX = f.asfLineX and f.asfLineX - ix
    -- Drawn from the fill's drawn width, so it sits under the soft edge.
    local lineR = two and f.asfLineX2 and ix + trackW - f.asfLineX2
    swing.DrawPast(f, cfg and cfg.past_on and not cfg.bouk_style and not spam, lineX,
        filled and f.fill:GetWidth() or 0, trackW, two, lineR, filled and f.fill2 and f.fill2:GetWidth() or 0)
    -- The red fills the windup box, from the Auto Shot line to the end, at
    -- both levels ("box" and "bar"). It lies under the fill, which covers it
    -- as it grows. Bouk's style has no box on its bar, so there it shows on
    -- the whole empty bar. Two bands: both bands, whose boxes meet in the
    -- middle, the word across them.
    local half = two and trackW / 2 or trackW
    local box = spam and lineX and not cfg.bouk_style and lineX < half - 1
        and (not two or lineR ~= nil)
    local drawn = filled and f.fill:GetWidth() or 0
    local drawn2 = filled and f.fill2 and f.fill2:GetWidth() or 0
    if box then drawn, drawn2 = math.max(drawn, lineX), math.max(drawn2, lineR or 0) end
    swing.DrawRoad(f, spam, drawn, trackW, two, drawn2)
    -- Right-click on the option turns the word off; the red stays. The word
    -- only when it's time to press (SwingAutoShot.lua's SpamWord). A press
    -- that goes through doesn't cut it off: one already up stays and fades
    -- out with the fill as it hurries to the shot.
    local word = spam and (sayWord or (leaving and f.asfSpamA ~= nil)) and cfg.spam_text ~= false
    -- The word follows the fill through the windup: whole at the Auto Shot
    -- line, gone at the bar's end, and back up if the fill drops back. In
    -- Bouk's style that's its shot phase crossing the bar (the plain fill is
    -- empty there, so it's read from the bar's own progress).
    local wordA = 1
    if word and lineX and lineX < half - 1 then
        local k
        if cfg.bouk_style then
            local ls = lineX / half
            k = ((f.asfShownP or 0) - ls) / (1 - ls)
        else
            k = ((filled and fw or 0) - lineX) / (half - lineX)
        end
        k = math.max(0, math.min(1, k))
        -- Strong for most of the box, dropping off near its end: at half
        -- strength the word was already hard to read on the red.
        wordA = 1 - k * k * k
        if wordA <= 0 then word = false end
    end
    -- With the options or edit mode open it stays up, to see where it sits.
    if (swing.preview or swing.panelPreview) and not player.inCombat
        and cfg.spam_cue ~= false and cfg.spam_text ~= false then
        word, wordA = true, 1
    end
    f.asfSpamA = word and wordA or nil
    f.asfSpamOn = word or nil
    f.asfSpamLevel = level
    -- The word always sits in the windup box where there is one, the whole
    -- bar's level too: by then the fill is at the line or past it anyway.
    -- A timer on the bar sits in a single bar's box, so the word goes mid-bar.
    local timerInBox = cfg.show_timer and (cfg.timer_pos or "RIGHT") == "RIGHT" and not two
    local hasBox = lineX and not cfg.bouk_style and lineX < half - 1 and (not two or lineR ~= nil)
        and not timerInBox
    -- The box starts where the line's drawn edge ends, not at its spot, and
    -- the word keeps SPAM_PAD clear of both sides.
    local px = addon_data.core.PixelSize()
    local lineEnd = 0
    local parts = f.wuParts
    if parts and parts[1] and parts[1].tex:IsShown() then
        for i = 1, #parts do lineEnd = math.max(lineEnd, parts[i].dx + parts[i].w) end
    end
    local SPAM_PAD = 3 * px
    if hasBox and two then
        DrawSpamText(f, cfg, word, wordA, ix + half, (half - lineX) + (half - lineR) - 2 * lineEnd - 2 * SPAM_PAD)
    elseif hasBox then
        local boxL, boxR = lineX + lineEnd, trackW
        DrawSpamText(f, cfg, word, wordA, ix + (boxL + boxR) / 2, boxR - boxL - 2 * SPAM_PAD)
    else
        DrawSpamText(f, cfg, word, wordA)
    end
    swing.DrawGlow(f, trackW, now)
end

-- An atlas fill's brightening copy shows with the fill.
local function ShowBoosts(f, two, filled)
    local boost = f.fill.boost
    if boost then
        local on = f.fill.boostOn and filled or false
        if f.asfBoost ~= on then
            f.asfBoost = on
            boost:SetShown(on)
        end
    end
    local boost2 = two and f.fill2.boost
    if boost2 then
        local on = f.fill2.boostOn and filled or false
        if f.asfBoost2 ~= on then
            f.asfBoost2 = on
            boost2:SetShown(on)
        end
    end
end

-- The pip at the fill's edge (Bouk's style places its own).
local function PlacePip(f, p, fw, filled, trackW, off1, off2, w2, now)
    local spark = f.spark
    if not (f.showSpark and spark and not f.asfBoukOn) then return end
    -- No pip on an empty or full bar. Out of combat only while shooting,
    -- but always in the options and edit mode.
    local on = p < 1 and filled
        and (player.inCombat or f.asfShooting or swing.preview or swing.panelPreview) and true or false
    if f.asfSpark ~= on then
        f.asfSpark = on
        spark:SetShown(on)
        if f.spark2 then f.spark2:SetShown(on) end
    end
    -- The pip sits at the real edge rather than the pixel edge, so a slow
    -- fill doesn't step. Only clipped at the bar's ends, not where two
    -- bands meet.
    if on then
        local w1 = math.min(fw, trackW)
        if f.fromRight then
            spark:Place(f.fill, "LEFT", -off1, trackW - w1, w1)
        else
            spark:Place(f.fill, "RIGHT", off1, w1, trackW - w1)
        end
        if f.spark2 then f.spark2:Place(f.fill2, "LEFT", -off2, trackW - w2, w2) end
    end
end

-- While the shot is held at the Auto Shot line, the pip rests right on it.
-- Drawn on top of each other they looked messy, so the line hides under
-- the pip until the bar moves again.
local function LineUnderPip(f)
    if f.asfBoukOn then f.asfLineHid = nil return end
    local hide = (f.asfZoneHeld and f.asfSpark) and true or false
    if f.asfLineHid == hide then return end
    f.asfLineHid = hide
    for _, parts in ipairs({ f.wuParts, f.wuParts2 }) do
        for i = 1, #parts do parts[i].tex:SetAlpha(hide and 0 or 1) end
    end
end

-- The time left, rounded, and only re-set when the shown digits change.
local function UpdateTimer(f, cfg, slot, dropped, rangedFull, looping, now)
    local st = swing.state[slot]
    local scale = f.asfTimerScale or 10
    local units
    local rem
    if st.active and not dropped then
        rem = st.start + st.dur - now
    elseif rangedFull and st.lapEnd then
        rem = st.lapEnd - now
    elseif looping then
        rem = PREVIEW_LOOP - now % PREVIEW_LOOP
    end
    if not rem and slot == "ranged" then rem = swing.PendingLeft(now) end
    -- The ranged number is read off the fill, so it only runs while the bar
    -- does, stands still with it and can't climb when a shot moves later.
    -- Not the cold start, whose fill covers just the windup.
    if slot == "ranged" and (rem or f.asfInZone) and st.dur > 0 and f.asfShownP
        and not looping and not f.asfLapSolo and not f.asfSoloP then
        local p = f.asfShownP
        rem = (1 - p) * st.dur
        -- Past the line the bar also holds the stop margin, but the number
        -- is the shot's own windup: down to it at the line, then to 0 at full.
        local _, share, pure = RunBlock(st)
        local bw = f.asfTrackW and (f.twoBand and f.asfTrackW / 2 or f.asfTrackW)
        local ls = f.asfLineX and bw and bw > 0 and (f.asfLineX - (f.track and f.track[1] or 0)) / bw
            or (share and 1 - share)
        if ls and ls > 0 and ls < 1 then
            rem = p < ls and (ls - p) * st.dur + pure or (1 - p) / (1 - ls) * pure
            -- Held at the line it shows the windup rounded up, the soonest a
            -- shot can come once it's free to. A late shot's number then glides
            -- to the game's shot time, so a later retry slows it down instead
            -- of making it climb.
            if p >= ls and f.asfZoneHeld then
                rem = math.ceil(pure * scale - 1e-6) / scale
                f.asfTimerMoved, f.asfTimerLateTo = rem, nil
            elseif p >= ls and not player.moving and not f.asfZoneHeld
                and st.lapEnd and (st.lapByServer or st.pressDue == st.lapEnd) then
                if f.asfTimerLateTo ~= st.lapEnd then
                    f.asfTimerLateRem = f.asfTimerLateTo and f.asfTimerLast or f.asfTimerMoved or rem
                    f.asfTimerLateTo, f.asfTimerLateAt, f.asfTimerMoved = st.lapEnd, now, nil
                end
                local span = st.lapEnd - f.asfTimerLateAt
                rem = span > 0 and f.asfTimerLateRem * math.max(st.lapEnd - now, 0) / span or 0
                f.asfTimerLast = rem
            else
                f.asfTimerMoved, f.asfTimerLateTo = nil, nil
            end
        end
    elseif slot == "ranged" and not looping and f.asfShownP == f.asfTimerP then
        -- Timed by the clock (a cold start), so only while the bar is moving.
        rem = nil
    end
    if slot == "ranged" then f.asfTimerP = f.asfShownP end
    if slot == "ranged" and cfg.bouk_style then
        rem = (cfg.bouk_multi == true and swing.MultiLeft(now))
            or (cfg.bouk_aimed == true and swing.AimedLeft(now)) or rem    end
    if rem and (rem > 0 or f.asfInZone) then units = math.floor(math.max(rem, 0) * scale + 0.5) end
    if units ~= f.asfTimerUnits then
        f.asfTimerUnits = units
        f.timer:SetText(units and string.format(f.asfTimerFmt or "%.1f", units / scale) or "")
    end
end

-- /asf trace: every frame of the ranged bar for up to TRACE_MAX seconds,
-- kept in the character's settings to read after a /reload. A line a frame:
-- the drawing clock, the game's clock, the fill, the Auto Shot line's share
-- of the bar, then H (held at the line), M (moving), A (Auto Shot on), and
-- what can hold the bar at the line: R (out of reach), F (a red error),
-- B (blocked), L (waiting for a late try), then W (a move in the windup
-- waiting on the game's answer), C (that windup counted as cancelled), then
-- the spam cue as drawn: b (red in the box) or w (whole bar), and S (word),
-- then ":" and the timer's number when it shows one. Shots get a line of their own. /asf log runs along and its lines are kept
-- in trace.log, so one /reload brings back both.
local TRACE_MAX = 60
local trace, traceTimer
local TraceTick  -- below
local function StopTrace(msg)
    if trace.ownLog and swing.logging then swing.ToggleLog() end
    trace = nil
    if traceTimer then traceTimer:Hide() end
    print("|cFF33D94DASF|r " .. msg .. " /reload to save it.")
end
function swing.ToggleTrace()
    if trace then return StopTrace("trace stopped.") end
    trace = { started = date and date("%Y-%m-%d %H:%M:%S"), from = GetTime(), frames = {}, log = {} }
    AppelSwingsForeverDB.trace = trace
    if not traceTimer then
        traceTimer = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        traceTimer:SetPoint("TOP", UIParent, "TOP", 0, -100)
    end
    traceTimer:SetText("")
    traceTimer:Show()
    print("|cFF33D94DASF|r trace on: play a fight, then /asf trace again (stops by itself after "
        .. TRACE_MAX .. "s), then /reload.")
    if not swing.logging then
        swing.ToggleLog()
        trace.ownLog = true
    end
    addon_data.core.tickers.trace = TraceTick
end
function swing.TraceNote(s)
    if trace then
        trace.log[#trace.log + 1] = string.format("%.3f ", GetTime()) .. s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    end
end
-- Its own ticker, so the countdown and the stop run even with the ranged bar hidden.
function TraceTick()
    if not trace then addon_data.core.tickers.trace = nil return end
    local left = TRACE_MAX - (GetTime() - trace.from)
    if left < 0 then
        addon_data.core.tickers.trace = nil
        return StopTrace("trace full and stopped.")
    end
    local secs = math.ceil(left)
    if secs ~= trace.shownSecs then
        trace.shownSecs = secs
        traceTimer:SetFormattedText("ASF trace %ds", secs)
    end
end
local SPAM_FLAG = { box = "b", bar = "w" }
local function TraceFrame(f, p, now, unseen)
    local out, st = trace.frames, swing.state.ranged
    if st.swungAt and st.swungAt ~= trace.shot then
        trace.shot = st.swungAt
        out[#out + 1] = string.format("shot %.4f %.3f", st.swungAt, st.dur)
    end
    local ix = f.track and f.track[1] or 0
    local w = f.asfTrackW and (f.twoBand and f.asfTrackW / 2 or f.asfTrackW)
    local ls = f.asfLineX and w and w > 0 and (f.asfLineX - ix) / w or -1
    local lateAt = st.lapEnd and (st.lapByServer or st.blocked) and st.lapEnd - RunBlock(st)
    local mc = st.moveCheck
    local shown = f.asfTimerUnits and string.format(":%.2f", f.asfTimerUnits / (f.asfTimerScale or 10)) or ""
    out[#out + 1] = string.format("%.4f %.3f %.4f %.4f %s%s%s%s%s%s%s%s%s%s%s%s", now, GetTime(), p or -1, ls,
        f.asfZoneHeld and "H" or "-", player.moving and "M" or "-", player.autoShotOn ~= false and "A" or "-",
        f.asfReach == true and "R" or "-", st.faceBlockAt and "F" or "-", st.blocked and "B" or "-",
        lateAt and now < lateAt and "L" or "-", mc and now < mc.by and "W" or "-",
        st.lapGuess and st.lapEnd and now < st.lapEnd and "C" or "-",
        not unseen and SPAM_FLAG[f.asfSpamLevel] or "-", not unseen and f.asfSpamOn and "S" or "-", shown)
end

local function UpdateBars()
    local now = addon_data.core.DrawTime()

    for i = 1, #swing.SLOTS do
        local slot = swing.SLOTS[i]
        local f = swing.bars[slot]
        if f then
            local cfg = f.cfg
            local show = swing.preview or not ((cfg and cfg.hidden) or (slot == "oh" and not player.hasOffhandWeapon))
            -- Enemy bar: only with a live NPC target, or in the options.
            local mobStatus
            if slot == "mob" then
                if show and not swing.preview and not swing.panelPreview and not swing.LiveNpcTarget() then
                    show = false
                end
                if show then mobStatus = swing.SyncMob(now) end
            end
            if f.asfShown ~= show then
                f.asfShown = show
                f:SetShown(show)
            end
            -- Power and health bars are status bars updated by events; here
            -- they just glide and fade.
            if show and slot == "power" then
                swing.GlidePower(f, now)
                SetBarAlpha(f, cfg)
            elseif show and slot == "health" then
                SetBarAlpha(f, cfg)
            elseif show then
                if slot == "mob" then SyncMobBar(f, cfg, mobStatus) end
                -- Track width first; the ranged fill needs it.
                if not f.asfTrackW then
                    local _
                    _, f.asfTrackW = swing.Track(f)
                end
                local p = swing.Progress(slot, now)
                -- When combat ends, timers from that fight all let go together,
                -- so the bars fade in sync. Not the ranged one if you're
                -- already shooting again, since that reload is still running.
                -- They stay gone if the next fight starts while one still runs,
                -- or it would pop back up mid-way.
                local dropped = p and player.combatEndAt and not swing.preview
                    and (slot == "mh" or slot == "oh" or slot == "ranged")
                    and swing.state[slot].start <= player.combatEndAt
                    and not (slot == "ranged" and (player.autoShotOn == true or player.pendingOn ~= nil))
                if dropped then p = nil end
                local rangedFull = false
                if slot == "ranged" then p, rangedFull = RangedProgress(f, cfg, p, now) end
                -- Options preview: idle bars loop their fill. Never in combat,
                -- where an idle bar has to stay a real timer.
                local looping = false
                if not p and not player.inCombat and (swing.preview or swing.panelPreview) and not swing.loopOff then
                    p, looping = (now % PREVIEW_LOOP) / PREVIEW_LOOP, true
                end
                local fadeA
                p, fadeA = IdleFill(f, cfg, slot, p, now)
                if slot == "ranged" then f.asfLastSolo, f.asfLastSoloP = f.asfLapSolo, f.asfSoloP end
                SetFillAlpha(f, fadeA or 1)
                -- /asf log: a jump in the drawn fill (Mob.lua's LogBarJump).
                if slot == "ranged" and swing.logging and swing.LogBarJump and f.asfShownP and p
                    and math.abs(p - f.asfShownP) > 0.04 then
                    swing.LogBarJump(f, f.asfShownP, p)
                end
                f.asfShownP, f.asfShownT = p, now
                NoteMotion(f, slot, p, now)
                -- Its alpha for this frame first (nothing below changes what
                -- it depends on), so a bar no one can see skips the drawing.
                SetBarAlpha(f, cfg)
                local trackW = f.asfTrackW
                if not trackW then
                    local _
                    _, trackW = swing.Track(f)
                    f.asfTrackW = trackW
                end
                local traceP = p
                if slot == "ranged" then
                    PlaceWindupLine(f, trackW, player.inCombat, now)
                    -- Bouk's style draws itself; the plain fill stays empty.
                    local bouk = cfg and cfg.bouk_style and true or false
                    swing.DrawBouk(f, bouk, p, trackW)
                    if bouk then p = 0 end
                end
                local two = f.twoBand
                if slot == "ranged" then
                    -- Clip timer "In the windup": centred in the part past the
                    -- line. Not on the bar (it outlives it), so placed even
                    -- while the bar cannot be seen.
                    local ix = f.track and f.track[1] or 0
                    local lineX = f.asfLineX and f.asfLineX - ix
                    swing.PlaceClipZone(cfg and cfg.clip_zone and lineX and not two
                        and ix + (lineX + trackW) / 2 or nil)
                end
                -- Out-of-combat alpha 0 or Hide when idle: everything above
                -- (the timing, the zone, the Auto Shot line's spot) ran as
                -- always; only the textures wait until it shows again.
                local unseen = f:GetAlpha() <= 0
                -- Skip redrawing a melee or enemy bar that looks exactly like
                -- last frame (mostly idle out of combat). The ranged bar always
                -- redraws because its lines and lights move on their own.
                local settled = slot ~= "ranged" and not fadeA and f.asfFill ~= nil
                    and f.asfDrawnP == p and f.asfDrawnW == trackW and f.asfDrawnTwo == two
                    and f.asfDrawnGen == f.asfStyleGen and f.asfDrawnPaint == f.fill.asfPaintGen
                    and f.asfDrawnPaint2 == (f.fill2 and f.fill2.asfPaintGen)
                if not settled and not unseen then
                    local fw, filled, off1, off2, w2 = DrawFill(f, two, p, trackW)
                    if slot == "ranged" then DrawRanged(f, cfg, p, fw, filled, trackW, two, rangedFull, now, w2) end
                    ShowBoosts(f, two, filled)
                    PlacePip(f, p, fw, filled, trackW, off1, off2, w2, now)
                    -- Fading frames are never treated as settled.
                    f.asfDrawnP = not fadeA and p or nil
                    f.asfDrawnW, f.asfDrawnTwo, f.asfDrawnGen = trackW, two, f.asfStyleGen
                    f.asfDrawnPaint, f.asfDrawnPaint2 = f.fill.asfPaintGen, f.fill2 and f.fill2.asfPaintGen
                end
                -- After drawing, so the spam cue is this frame's.
                if slot == "ranged" and trace then TraceFrame(f, traceP, now, unseen) end
                if slot == "ranged" then LineUnderPip(f) end
                if cfg and cfg.show_timer then UpdateTimer(f, cfg, slot, dropped, rangedFull, looping, now) end
            end
        end
    end
end

addon_data.core.tickers.swingbars = UpdateBars
