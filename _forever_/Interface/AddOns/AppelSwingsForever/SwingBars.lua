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
-- Never faster than PACE_CAP of its own pace either: a shot sooner than that
-- comes with the bar a little short of full instead of a sprint. After the
-- zone's first change of pace it only ever speeds up.
-- PACE_FLOOR 0.7 (was 0.8): in a 43-minute watch it cut time sat full by
-- 10% with no more sharp pace changes or short shots; 0.6 and 0.5 cut more
-- but changed pace noticeably more often.
local SPAM_KEEP, PACE_FLOOR, PACE_CAP = 0.5, 0.7, 1.25

-- Auto Shot going off after a press went through doesn't stop that press's
-- windup, the shot still fires (the game does this on "Target too close").
local function PressRun(rs, now)
    return rs.pressDue and rs.pressThroughAt and player.autoOffAt >= rs.pressThroughAt
        and now < rs.pressDue + 0.1 or false
end
-- Whether the bar is drawn at or past its Auto Shot line (in the windup box).
function swing.DrawnInBox(f)
    local bandW = f and f.asfTrackW and (f.twoBand and f.asfTrackW / 2 or f.asfTrackW)
    local ls = f and f.asfLineX and bandW and bandW > 0
        and (f.asfLineX - (f.track and f.track[1] or 0)) / bandW
    return ls and ls > 0 and ls < 1 and f.asfShownP and f.asfShownP >= ls - 0.01 or false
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
    -- Not for a stop close to the try (lapUnsure): it keeps its own pace
    -- until the game says, so it changes pace once at most, not slow then fast.
    local pace = not to and not rs.lapGuess and not rs.blocked and not rs.lapUnsure and rs.lapByServer and rs.lapEnd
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
    -- A capped glide can still be running after its shot was due.
    elseif to and (to > now or (f.asfGlideTo == to and f.asfGlideEnd > now))
        and (early or to >= rs.start + rs.dur) then
        if f.asfGlideTo ~= to then
            -- The pace that lands on the shot, kept between PACE_FLOOR (late
            -- shots, not while spamming; a press's shot never slows it) and
            -- PACE_CAP of the zone's own pace.
            -- Not the press that made this late shot (it failed and moved the
            -- server's try): that one won't beat it, and the zone filled at
            -- full pace and sat full ~0.5 s.
            local pressing = rs.lastPressAt and now - rs.lastPressAt < SPAM_KEEP
                and not (rs.lapByServer and rs.lapAt and math.abs(rs.lapAt - rs.lastPressAt) < 0.02)
            local lo = barV * ((pace and not pressing) and PACE_FLOOR or 1)
            local hi = barV * PACE_CAP
            if f.asfPacedFrom == f.asfZoneFrom then lo = math.max(lo, math.min(hi, f.asfHeldV or 0)) end
            f.asfPacedFrom = f.asfZoneFrom
            local s = math.max(lo, math.min(hi, (1 - shown) / math.max(to - now, 1e-3)))
            -- From a standstill (held at the line) it goes straight to that
            -- pace, not the zone's own pace first, which then braked down to it.
            local v = f.asfHeldV or 0
            if v <= 0 then v = s end
            -- shown is last frame's fill, so start there or this frame stands still.
            f.asfGlideTo, f.asfGlideAt, f.asfGlideP, f.asfGlideV = to, now - dt, shown, v
            f.asfGlideEnd = now + (1 - shown) / s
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
    -- A pull-back to the line while standing goes back at once, and every
    -- style fades the part it lost (DrawRanged's ghost, SwingBouk.lua's
    -- PULL_FADE) instead of sliding it back.
    local boukFade = true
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
    -- Gone out of reach just before the try (within REACH_EDGE): the
    -- server's view of where the target is lags ours a little, so its try can
    -- still go through. No telling yet: keep filling and wait for the game's
    -- answer, a failed try or a range error, as a move at the edge does. With
    -- one it holds at the line (fading what it lost); with none the shot fires
    -- on a full bar. In watched fights the answer came 0.2-0.45 s after the
    -- hold every time no shot came, and never when one did.
    local REACH_EDGE = 0.3
    local reachFrom = f.asfReach == true and f.asfReachFrom
    local edgeWait = reachFrom and autoOn and not player.moving and not rs.blocked
        and reachFrom >= lockDue - lockPure - REACH_EDGE and now < lockDue + LOCK_LATE
        and (player.serverFailAt or 0) < reachFrom and (player.rangeErrAt or 0) < reachFrom
        or false
    local close = not locked and ((f.asfReach == true and not windupRunning and not edgeWait)
        or ((rs.faceBlockAt ~= nil or swing.Channeling(now)) and autoOn))
    -- Spamming while facing away flips Auto Shot off and on every few frames
    -- and each press clears the error, so it stays held for a moment after
    -- one, longer while Auto Shot is still flipping. A press that went through
    -- after the error ends it; one before it was cancelled by turning away.
    local FACE_HOLD, FACE_FLIP, FACE_FLIP_MAX = 0.35, 0.5, 1
    local faceAge = rs.faceErrAt and now - rs.faceErrAt
    if not close and not locked and faceAge
        and (faceAge < FACE_HOLD or (faceAge < FACE_FLIP_MAX and now - player.autoOffAt < FACE_FLIP))
        and not (rs.pressDue and rs.pressThroughAt and rs.pressThroughAt >= rs.faceErrAt)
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
        -- Faded out instead of eased (see boukFade above).
        if boukFade and (player.inCombat or pastOn) and OffSettled(now) then
            want = ls
        elseif (player.inCombat or pastOn) and OffSettled(now) then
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
        -- Faded out instead (see boukFade above).
        if close and not player.moving and not boukFade then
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
    -- So does a press that went through, even in the error's own frame (the
    -- error was another spell's then).
    if rs.faceBlockAt and rs.pressThroughAt and rs.pressThroughAt >= rs.faceBlockAt then rs.faceBlockAt = nil end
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
    -- A switch-on filling from the line keeps it to its shot, even if the
    -- fight ends first: let go mid-windup, it dropped to the whole-bar cold start.
    local switching = player.pendingOn ~= nil
        or (rs.lapSolo and player.autoShotOn == true and rs.lapEnd and now < rs.lapEnd + 1) or false
    if hold and ((not player.inCombat and not switching) or (rs.swungAt and rs.swungAt > hold)) then
        f.asfOffHold, hold = nil, nil
    end
    local rangedFull = false
    -- A switch-on that hasn't counted yet keeps a zone just entered too, or
    -- the fill stood still from the reload's end until it counted. Not an
    -- old one from a reload long over: that's a first shot from rest.
    if not p and not blocked and not faced
        and (swing.RangedFull(now) or (player.pendingOn and f.asfLineT and f.asfZoneOf == rs.start
            and now - f.asfLineT < 0.5)) then
        p, rangedFull = 1, true
    end
    -- Blocked in combat also waits at the line, but only a bar that was in
    -- the windup box: one drawn below it (empty, or a first shot part way)
    -- would jump up to the line. It stays where it is instead.
    local atLine = hold or ((blocked or faced) and (f.asfInZone or swing.DrawnInBox(f))
        and player.inCombat and f.asfZoneMode and f.asfLineX
        and rs.dur > 0 and rs.start > 0)
    if not p and atLine then p = 1 end
    -- Let go of a hold at the line with the first shot's own fill long over:
    -- the windup zone carries on from the line, or that old fill showed full.
    if atLine and rs.lapSolo then f.asfBoxHeld = true end
    if f.asfBoxHeld and not atLine then
        f.asfBoxHeld = nil
        if rs.lapSolo and now >= math.max(rs.start + rs.dur, rs.lapEnd or 0) then rs.lapSolo = nil end
    end
    -- Second lap over a late shot; for the first shot from idle, only the lap.
    f.asfLap, f.asfLapSolo = swing.LapFill(f, rangedFull, now)
    if atLine or faced then f.asfLapSolo = nil end
    if faced then f.asfLap = nil end
    -- A first shot part way when a red error stops it eases back to empty
    -- (SOLO_DROP below) instead of vanishing in one frame.
    if faced and not atLine and not p and f.asfSoloP and f.asfSoloP > 0.02 then
        f.asfLap, f.asfLapSolo = 0, true
    end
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
    -- The cold start is drawn a little slower than its shot (COLD_SLOW), so
    -- the shot usually fires short of full: the bar then finishes at the pace
    -- it was going, then the reload shows. Only for a shot that came while it
    -- was drawn, from past halfway, and for COLD_FINISH at most. From further
    -- back that would be a whole fake fill, so the new reload just starts.
    local COLD_FINISH = 0.15
    if f.asfLapSolo then
        local prevP, prevT = f.asfSoloP, f.asfSoloT
        if prevP and prevT and now > prevT and p > prevP then f.asfSoloV = (p - prevP) / (now - prevT) end
        f.asfSoloP, f.asfSoloT = p, now
    elseif f.asfSoloP then
        local at = swing.state.ranged.swungAt
        local v, from = f.asfSoloV, f.asfSoloT
        local q = v and v > 0 and from and at and at >= from - 0.02 and now - at < COLD_FINISH
            and f.asfSoloP > 0.5 and f.asfSoloP + v * (now - from)
        if q and q < 1 then
            p = q
        else
            f.asfSoloP, f.asfSoloV = nil, nil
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
    -- A pull-back to the line while standing (out of reach, a red error,
    -- Auto Shot switched off) goes back at once (WindupZone), and the part
    -- it lost fades out over GHOST_FADE. Moves stay instant; a shot never
    -- starts it. Bouk's style fades its own shot phase (SwingBouk.lua).
    local GHOST_FADE = swing.PULL_FADE
    if cfg and not cfg.bouk_style then
        local prev = f.asfGhostPrevP
        local at = swing.state.ranged.swungAt
        local shot = at and now - at < 0.05
        if prev and prev > p + 0.02 and f.asfZoneHeld and not player.moving and not shot then
            f.asfGhostAt, f.asfGhostFrom = now, prev
        end
        f.asfGhostPrevP = p
        local k = f.asfGhostAt and (now - f.asfGhostAt) / GHOST_FADE
        if k and (k >= 1 or p >= f.asfGhostFrom or player.moving) then f.asfGhostAt, k = nil, nil end
        swing.DrawGhost(f, k and f.asfGhostFrom or nil, p, k and (1 - k) * (f.asfIdleA or 1) or 0, trackW, two)
    elseif f.asfGhostAt or f.asfGhostPrevP then
        f.asfGhostAt, f.asfGhostPrevP = nil, nil
        swing.DrawGhost(f, nil)
    end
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
-- It also keeps the raw events the addon got (trace.raw) and what the game
-- answered to the polled checks whenever that changed (trace.world), so a
-- fight can be played back through the addon outside the game. Secret
-- values are stored as "<s>", never read.
local TRACE_MAX = 60
local RAW_MAX = 60000
-- The recording running now: the trace or the watch, never both.
local rec
local trace, traceTimer
local TraceTick, StopWatch  -- below
local SECRET = "<s>"
local function IsSecret(v) return issecretvalue ~= nil and issecretvalue(v) end
local function SafeCopy(v, depth)
    if v == nil then return nil end
    if IsSecret(v) then return SECRET end
    local t = type(v)
    if t == "number" or t == "boolean" or t == "string" then return v end
    if t ~= "table" or depth >= 3 then return "<" .. t .. ">" end
    local ok, c = pcall(function()
        local c, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 40 then break end
            if not IsSecret(k) and (type(k) == "string" or type(k) == "number") then
                c[k] = SafeCopy(x, depth + 1)
            end
        end
        return c
    end)
    return ok and c or "<table>"
end
-- The watch stops when its record is full; the trace just stops adding.
local function RecFull(what)
    if rec and rec.isWatch and StopWatch then StopWatch("record", what) end
end
-- The watch packs its records as lines of text, PACK_N to a string: saved
-- as tables, an hour of entries made a settings file of 12 MB with ~150,000
-- separate values, near what the game's loader takes in one file. Line:
-- tab-separated fields; a value is #number, $text, T/F, _ (nil) or a table
-- written out as a Lua table ({...}). Values are already SafeCopy'd: no
-- secrets, no deeper than 3, at most 40 entries a table.
local PACK_N = 200
local ESC = { ["\\"] = "\\\\", ["\t"] = "\\t", ["\n"] = "\\n" }
local function Lit(v, depth)
    local t = type(v)
    if t == "number" then return (v == v and v ~= math.huge and v ~= -math.huge) and tostring(v) or "0" end
    if t == "boolean" then return v and "true" or "false" end
    if t == "string" then return string.format("%q", v) end
    if t == "table" and depth < 4 then
        local parts = {}
        for k, x in pairs(v) do
            local key = type(k) == "number" and ("[" .. Lit(k, depth) .. "]") or ("[" .. string.format("%q", tostring(k)) .. "]")
            parts[#parts + 1] = key .. "=" .. Lit(x, depth + 1)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return "nil"
end
local function Enc(r, v)
    local t = type(v)
    if v == nil then return "_" end
    if t == "number" then return "#" .. tostring(v) end
    if t == "boolean" then return v and "T" or "F" end
    if t == "string" then return "$" .. (v:gsub("[\\\t\n]", ESC)) end
    if t == "table" then return (Lit(v, 0):gsub("[\\\t\n]", ESC)) end
    return "$<" .. t .. ">"
end
local function Flush(r)
    if r.rawCur and #r.rawCur > 0 then
        r.rawText[#r.rawText + 1] = table.concat(r.rawCur, "\n")
        wipe(r.rawCur)
    end
    if r.worldCur and #r.worldCur > 0 then
        r.worldText[#r.worldText + 1] = table.concat(r.worldCur, "\n")
        wipe(r.worldCur)
    end
end
swing.WatchPack = Flush
local function RawRec(event, ...)
    local r = rec
    if not r or not (r.raw or r.rawText) then return end
    if r.skip and r.skip[event] then return end
    local raw = r.raw
    if (r.rawN or #raw) >= (r.rawMax or RAW_MAX) then return RecFull("events") end
    local n = select("#", ...)
    local a = {}
    for i = 1, math.min(n, 12) do a[i] = SafeCopy((select(i, ...)), 0) end
    local now = GetTime()
    -- The watch keeps one of a spammed error (held key, "Target too close"
    -- hundreds of times a second) per 0.1 s: the same error again only
    -- refreshes what the bar already knows.
    if r.spam and r.spam[event] then
        local key = event
        for i = 1, #a do key = key .. "|" .. tostring(a[i]) end
        local last = r.spamLast[key]
        if last and now - last < 0.1 then return end
        r.spamLast[key] = now
    end
    if r.rawText then
        local parts = { addon_data.core.frameNo, now, event, n }
        for i = 1, math.min(n, 12) do parts[4 + i] = Enc(r, a[i]) end
        r.rawCur[#r.rawCur + 1] = table.concat(parts, "\t")
        r.rawN = r.rawN + 1
        if #r.rawCur >= PACK_N then Flush(r) end
        return
    end
    raw[#raw + 1] = { f = addon_data.core.frameNo, t = now, e = event, n = n, a = a }
end
-- The polled checks, each asked safely; nil when the client lacks it.
local function Ask(fn, ...)
    if not fn then return nil end
    local ok, v = pcall(fn, ...)
    if not ok then return "<err>" end
    return SafeCopy(v, 0)
end
local function WorldNow()
    local E = Enum and Enum.PlayerSwingType
    local ST = C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange
    local ping
    if GetNetStats then
        local ok, _, _, _, world = pcall(GetNetStats)
        ping = ok and SafeCopy(world, 0) or nil
    end
    return {
        mov = Ask(IsPlayerMoving),
        rr = E and Ask(ST, E.Ranged),
        mr = E and Ask(ST, E.MainHand),
        sr = C_Spell and Ask(C_Spell.IsSpellInRange, 75, "target"),
        sr1 = Ask(IsSpellInRange, swing.SpellName and swing.SpellName(75) or "Auto Shot", "target"),
        fal = Ask(IsFalling),
        -- The range strip's own answers, which the bar's reach checks use.
        bim = addon_data.bands and Ask(addon_data.bands.InMelee),
        bsr = addon_data.bands and Ask(addon_data.bands.SpellInRange, 75, "target"),
        ar = Ask(IsAutoRepeatSpell, swing.SpellName and swing.SpellName(75) or "Auto Shot"),
        spd = Ask(UnitRangedDamage, "player"),
        ping = ping,
        cmb = Ask(InCombatLockdown),
        ctl = Ask(HasFullControl),
        tgt = Ask(UnitGUID, "target"),
        -- The range readout's band (Melee, Dead zone, 10 yd...).
        band = addon_data.bands and addon_data.bands.shownBand or nil,
    }
end
local function NoteWorld()
    local r = rec
    local w, last = r.world, r.lastWorld
    if not (w or r.worldText) or not last then return end
    if (r.worldN or #w) >= (r.rawMax or RAW_MAX) then return RecFull("game answers") end
    local now = WorldNow()
    local function Add(k, v)
        if r.worldText then
            r.worldCur[#r.worldCur + 1] = table.concat({ addon_data.core.frameNo, GetTime(), k, Enc(r, v) }, "\t")
            r.worldN = r.worldN + 1
            if #r.worldCur >= PACK_N then Flush(r) end
        else
            w[#w + 1] = { f = addon_data.core.frameNo, t = GetTime(), k = k, v = v }
        end
    end
    for k, v in pairs(now) do
        if last[k] ~= v then
            last[k] = v
            Add(k, v)
        end
    end
    -- A value gone nil is stored as "<nil>".
    for k in pairs(last) do
        if now[k] == nil and last[k] ~= "<nil>" then
            last[k] = "<nil>"
            Add(k, "<nil>")
        end
    end
end
-- One summary line from the range readout (a dead-zone visit, Bands.lua),
-- kept with the game's answers under "dz" while something records. Never
-- ends a recording: past the cap it is just left out.
function swing.NoteRange(text)
    local r = rec
    if not r or not r.lastWorld or not (r.world or r.worldText) then return end
    if (r.worldN or #r.world) >= (r.rawMax or RAW_MAX) then return end
    if r.worldText then
        r.worldCur[#r.worldCur + 1] = table.concat({ addon_data.core.frameNo, GetTime(), "dz", Enc(r, text) }, "\t")
        r.worldN = r.worldN + 1
        if #r.worldCur >= PACK_N then Flush(r) end
    else
        r.world[#r.world + 1] = { f = addon_data.core.frameNo, t = GetTime(), k = "dz", v = text }
    end
end
-- Shared start and end of a recording: raw events, the game's answers, the
-- bow's speed and the learned lags at the start (for playing it back), the
-- log (quiet for the watch: kept, not printed).
local function StartRec(r, quiet, packed)
    if packed then
        r.rawText, r.rawCur, r.rawN = {}, {}, 0
        r.worldText, r.worldCur, r.worldN = {}, {}, 0
    else
        r.raw, r.world = {}, {}
    end
    r.lastWorld = {}
    local ok, spd = pcall(swing.WeaponSpeed, 18)
    r.bowSpeed = ok and SafeCopy(spd, 0) or nil
    r.shotLags = SafeCopy(AppelSwingsForeverDB.shot_lags, 0)
    r.when = time and time() or nil
    rec = r
    addon_data.core.rawRec = RawRec
    -- A jump is a key press, not an event: kept as "ASF_JUMP".
    if not swing.traceJumpHooked and hooksecurefunc and JumpOrAscendStart then
        swing.traceJumpHooked = true
        hooksecurefunc("JumpOrAscendStart", function()
            if rec then pcall(RawRec, "ASF_JUMP") end
        end)
    end
    if not swing.logging then
        swing.logQuiet = quiet or nil
        swing.ToggleLog()
        r.ownLog = true
    end
end
local function EndRec(r)
    if r.ownLog and swing.logging then swing.ToggleLog() end
    swing.logQuiet = nil
    r.ownLog, r.lastWorld = nil, nil
    if rec == r then
        rec = nil
        addon_data.core.rawRec = nil
    end
end

local function StopTrace(msg)
    EndRec(trace)
    trace = nil
    if traceTimer then traceTimer:Hide() end
    print("|cFF33D94DASF|r " .. msg .. " /reload to save it.")
end
function swing.ToggleTrace()
    if trace then return StopTrace("trace stopped.") end
    if rec then
        print("|cFF33D94DASF|r /asf watch is on: stop it first (/asf watch).")
        return
    end
    trace = { started = date and date("%Y-%m-%d %H:%M:%S"), from = GetTime(), frames = {}, log = {},
        frameFrom = addon_data.core.frameNo }
    AppelSwingsForeverDB.trace = trace
    StartRec(trace, false)
    if not traceTimer then
        traceTimer = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        traceTimer:SetPoint("TOP", UIParent, "TOP", 0, -100)
    end
    traceTimer:SetText("")
    traceTimer:Show()
    print("|cFF33D94DASF|r trace on: play a fight, then /asf trace again (stops by itself after "
        .. TRACE_MAX .. "s), then /reload.")
    addon_data.core.tickers.trace = TraceTick
end
local WatchNote  -- below
function swing.TraceNote(s)
    if not rec then return end
    local clean = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    local line = string.format("%.3f ", GetTime()) .. clean
    if trace then trace.log[#trace.log + 1] = line end
    if rec.isWatch and WatchNote then
        local ok, err = pcall(WatchNote, line, clean)
        if not ok and swing.RecBroke then swing.RecBroke(err) end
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
-- This frame of the ranged bar as a trace line, and a "shot" line before it
-- when a shot came since the last one.
local function FrameLine(f, p, now, unseen)
    local st = swing.state.ranged
    local shotLine
    if st.swungAt and st.swungAt ~= rec.shot then
        rec.shot = st.swungAt
        shotLine = string.format("shot %.4f %.3f", st.swungAt, st.dur)
    end
    local ix = f.track and f.track[1] or 0
    local w = f.asfTrackW and (f.twoBand and f.asfTrackW / 2 or f.asfTrackW)
    local ls = f.asfLineX and w and w > 0 and (f.asfLineX - ix) / w or -1
    local lateAt = st.lapEnd and (st.lapByServer or st.blocked) and st.lapEnd - RunBlock(st)
    local mc = st.moveCheck
    local shown = f.asfTimerUnits and string.format(":%.2f", f.asfTimerUnits / (f.asfTimerScale or 10)) or ""
    local line = string.format("%.4f %.3f %.4f %.4f %s%s%s%s%s%s%s%s%s%s%s%s #%d", now, GetTime(), p or -1, ls,
        f.asfZoneHeld and "H" or "-", player.moving and "M" or "-", player.autoShotOn ~= false and "A" or "-",
        f.asfReach == true and "R" or "-", st.faceBlockAt and "F" or "-", st.blocked and "B" or "-",
        lateAt and now < lateAt and "L" or "-", mc and now < mc.by and "W" or "-",
        st.lapGuess and st.lapEnd and now < st.lapEnd and "C" or "-",
        not unseen and SPAM_FLAG[f.asfSpamLevel] or "-", not unseen and f.asfSpamOn and "S" or "-", shown,
        addon_data.core.frameNo)
    return shotLine, line
end

-- /asf watch: an hour or two of normal play, keeping only the moments where
-- the ranged bar looked wrong or might have. The last few seconds of frames
-- and log lines are kept in memory; when a check below trips, WATCH_BEFORE
-- before to WATCH_AFTER after it is saved with what tripped it. The raw
-- events and the game's answers are kept for the whole session (without the
-- health/power spam) so it can be played back outside the game.
-- Never grows past its caps: WATCH_MOMENTS moments, WATCH_RAW raw entries,
-- WATCH_SECS of play; it stops by itself and says so. A new watch replaces
-- the last, and a watch or trace older than KEEP_DAYS is deleted at login.
-- Severity: 3 an error, 2 looks wrong, 1 worth a look.
local WATCH_MOMENTS = 60
local WATCH_RAW = 60000
local WATCH_SECS = 2 * 3600
local WATCH_BEFORE, WATCH_AFTER = 2, 1
local WATCH_REPEAT = 3   -- the same kind of moment again within this counts once
local KEEP_DAYS = 3
local WATCH_SKIP = { UNIT_POWER_FREQUENT = true, UNIT_HEALTH = true, UNIT_MAXHEALTH = true,
    UNIT_MAXPOWER = true, UNIT_DISPLAYPOWER = true, NAME_PLATE_UNIT_ADDED = true, NAME_PLATE_UNIT_REMOVED = true }
local WATCH_SPAM = { UI_ERROR_MESSAGE = true, UNIT_SPELLCAST_FAILED = true }
local watch, watchText
-- Kept out of the saved table: the rings and what the checks remember.
local RING_N, LOG_N = 3000, 300
local ring, ringHead = {}, 0
local logRing, logHead = {}, 0
local ws = {}

local function ShowWatch(text, r, g, b)
    if not watchText then
        watchText = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        watchText:SetPoint("TOP", UIParent, "TOP", 0, -100)
    end
    watchText:SetText(text)
    watchText:SetTextColor(r or 0.2, g or 0.85, b or 0.3)
    watchText:Show()
end
local function WatchLabel()
    if not watch then return end
    local n, bad = #watch.moments, 0
    for i = 1, n do if (watch.moments[i].sev or 0) >= 2 then bad = bad + 1 end end
    ShowWatch(string.format("ASF watch on: %d/%d moments saved (%d look wrong)", n, WATCH_MOMENTS, bad))
end

local function Flag(kind, sev, text)
    if not watch then return end
    local now = GetTime()
    local m = ws.pending
    if m then
        if #m.why < 8 then m.why[#m.why + 1] = text end
        if sev > m.sev then m.sev = sev end
        return
    end
    local last = ws.lastKind[kind]
    if last and now - last.at < WATCH_REPEAT then
        last.at = now
        local saved = watch.moments[last.i]
        if saved then saved.repeats = (saved.repeats or 0) + 1 end
        return
    end
    m = { at = now, sev = sev, kind = kind, why = { text }, started = date and date("%H:%M:%S") }
    ws.pending, ws.pendingTo = m, now + WATCH_AFTER
    ws.lastKind[kind] = { at = now, i = #watch.moments + 1 }
end

local function SaveMoment(m)
    local from = m.at - WATCH_BEFORE
    local frames, log = {}, {}
    for k = 1, RING_N do
        local e = ring[(ringHead + k - 1) % RING_N + 1]
        if e and e.t and e.t >= from then
            -- Every frame near the moment, every third further out.
            if e.shot or math.abs(e.t - m.at) <= 0.4 or k % 3 == 0 then frames[#frames + 1] = e.line end
        end
    end
    for k = 1, LOG_N do
        local e = logRing[(logHead + k - 1) % LOG_N + 1]
        if e and e.t and e.t >= from then log[#log + 1] = e.line end
    end
    -- One string each, not one per line (see PACK_N).
    m.frameText, m.logText = table.concat(frames, "\n"), table.concat(log, "\n")
    watch.moments[#watch.moments + 1] = m
    if #watch.moments >= WATCH_MOMENTS then return StopWatch("full") end
    WatchLabel()
end

local function Remember(t, line, shot)
    ringHead = ringHead % RING_N + 1
    local e = ring[ringHead]
    if not e then e = {} ring[ringHead] = e end
    e.t, e.line, e.shot = t, line, shot
end

function WatchNote(line, s)
    logHead = logHead % LOG_N + 1
    local e = logRing[logHead]
    if not e then e = {} logRing[logHead] = e end
    e.t, e.line = GetTime(), line
    -- The log's own verdict on a shot: far off the bar's end.
    local off = s:find("shot") and tonumber(s:match("bar ([+-]%d+%.%d+)s"))
    if off then ws.off, ws.offAt = off, GetTime() end
    if off then
        local a = math.abs(off)
        if a >= 0.3 then Flag("late", 2, string.format("shot %+.2fs off the bar", off))
        elseif a >= 0.15 then Flag("late", 1, string.format("shot %+.2fs off the bar", off)) end
    end
    if s:find("Auto Shot off was wrong") or s:find("no shot came") or s:find("shot with Auto Shot off") then
        Flag("doubt", 1, (s:gsub("^%S+%s+", "")))
    end
end

-- The checks, once per ranged frame. Each compares with the frame before.
local function WatchFrame(f, p, now, shotLine, line)
    local st = swing.state.ranged
    local gt = GetTime()
    if shotLine then Remember(st.swungAt or gt, shotLine, true) end
    Remember(now, line, false)
    local pp = p or -1
    local held, moving = f.asfZoneHeld and true or false, player.moving and true or false
    -- A switch-on still settling counts as on.
    local on = player.autoShotOn ~= false or player.pendingOn ~= nil
    if player.pendingOn ~= nil or (on and ws.prev and not ws.prev.on) then ws.onAt = now end
    local prev = ws.prev
    -- A shot: the bar as it was just before it.
    if st.swungAt and st.swungAt ~= ws.judged then
        ws.judged = st.swungAt
        if prev and prev.p >= 0 then
            local short = 1 - prev.p
            if prev.held and short > 0.04 then
                Flag("held", 2, string.format("shot fired while the bar was held at the line (%d%% short)", short * 100 + 0.5))
            elseif prev.solo then
                if short > 0.25 then Flag("short", 1, string.format("first shot came %d%% short", short * 100 + 0.5)) end
            elseif short > 0.2 then
                Flag("short", 2, string.format("shot came with the bar %d%% short", short * 100 + 0.5))
            elseif short > 0.08 then
                Flag("short", 1, string.format("shot came with the bar %d%% short", short * 100 + 0.5))
            end
            -- Sitting full only counts when the shot was late too: the log's
            -- verdict on this shot (WatchNote, just before) says how far off.
            local wait = ws.fullFrom and st.swungAt - ws.fullFrom
            local off = ws.offAt and math.abs(ws.offAt - st.swungAt) < 0.1 and ws.off
            if off and math.abs(off) < 0.15 then wait = nil end
            if wait and wait > 0.6 then
                Flag("full", 2, string.format("bar sat full %d ms before the shot", wait * 1000 + 0.5))
            elseif wait and wait > 0.3 then
                Flag("full", 1, string.format("bar sat full %d ms before the shot", wait * 1000 + 0.5))
            end
        end
        ws.fullFrom = nil
    end
    local shotAge = st.swungAt and now - st.swungAt
    local restarted = ws.start ~= nil and st.start ~= ws.start
    if prev and prev.p >= 0 and pp >= 0 then
        local d, dt = pp - prev.p, now - prev.t
        -- A drop while standing that no shot, move, Auto Shot off or melee
        -- swing explains.
        -- After a shot a cold start finishes at its own pace (COLD_FINISH)
        -- before the new reload shows: up to 0.2 s.
        if -d > 0.04 and not (shotAge and shotAge < 0.2) and not moving and not prev.moving
            and on and prev.on and not restarted then
            -- A pull-back to the line (held) is the bar being right; only a shot
            -- firing during the hold is flagged (above).
            if not held then
                Flag("drop", 2, string.format("bar dropped %d%% -> %d%% while standing", prev.p * 100 + 0.5, pp * 100 + 0.5))
            end
        end
        -- A rise more than its own pace explains (a long frame alone isn't one).
        if d > 0.04 and dt > 0 and math.abs(d - (prev.v or 0) * dt) > 0.015 then
            if ws.onAt and now - ws.onAt < 0.4 then
                Flag("jump", 1, string.format("bar jumped %d%% -> %d%% at a switch-on", prev.p * 100 + 0.5, pp * 100 + 0.5))
            else
                Flag("jump", 2, string.format("bar jumped forward %d%% -> %d%%", prev.p * 100 + 0.5, pp * 100 + 0.5))
            end
        end
    end
    if pp >= 0.999 then ws.fullFrom = ws.fullFrom or now else ws.fullFrom = nil end
    -- Pace, smoothed, for the next frame's jump check.
    local v
    if prev and prev.p >= 0 and pp >= 0 and now > prev.t and math.abs(pp - prev.p) < 0.04 then
        local inst = (pp - prev.p) / (now - prev.t)
        v = prev.v and (prev.v * 0.7 + inst * 0.3) or inst
    end
    local n = ws.cur or {}
    ws.cur = prev or {}
    n.t, n.p, n.held, n.moving, n.on, n.v, n.solo = now, pp, held, moving, on, v, f.asfLapSolo and true or false
    ws.prev = n
    ws.start = st.start
end

-- The saving, the time limit and the label.
local function WatchTick()
    if not watch then addon_data.core.tickers.watch = nil return end
    local now = GetTime()
    if ws.pending and now >= ws.pendingTo then
        local m = ws.pending
        ws.pending = nil
        SaveMoment(m)
        if not watch then return end
    end
    if now - watch.from > WATCH_SECS then StopWatch("time") end
end

function StopWatch(why, what)
    if not watch then return end
    if ws.pending then
        local m = ws.pending
        ws.pending = nil
        watch.moments[#watch.moments + 1] = m
        m.frameText, m.logText = "", ""
    end
    local w = watch
    watch = nil
    w.stopped = date and date("%Y-%m-%d %H:%M:%S")
    w.stopReason = why
    w.isWatch, w.spam, w.spamLast, w.skip = nil, nil, nil, nil
    Flush(w)
    w.rawCur, w.worldCur = nil, nil
    EndRec(w)
    addon_data.core.onError = nil
    addon_data.core.tickers.watch = nil
    local n = #w.moments
    local msg
    -- Stopped by itself: the label stays up (orange) until the next watch
    -- or a reload, so it is not missed mid-fight.
    if why == "full" then
        msg = string.format("ASF watch full: %d moments saved, stopped. /reload to save it", n)
    elseif why == "record" then
        msg = string.format("ASF watch stopped: its record of %s is full (%d moments saved). /reload to save it",
            what or "events", n)
    elseif why == "time" then
        msg = string.format("ASF watch stopped after %d minutes (%d moments saved). /reload to save it", WATCH_SECS / 60, n)
    elseif why == "broke" then
        msg = string.format("ASF watch hit an error of its own and stopped (%d moments saved). /reload to save it", n)
    else
        msg = string.format("ASF watch stopped (%d moments saved). /reload to save it", n)
    end
    print("|cFF33D94DASF|r " .. msg:gsub("^ASF ", ""))
    if why == "stopped" then
        ShowWatch(msg)
        if C_Timer and C_Timer.After then
            C_Timer.After(10, function() if not watch and watchText then watchText:Hide() end end)
        end
    else
        ShowWatch(msg, 1, 0.55, 0.1)
    end
end

function swing.ToggleWatch(arg)
    if arg == "clear" then
        if watch then StopWatch("stopped") end
        AppelSwingsForeverDB.watch = nil
        if watchText then watchText:Hide() end
        print("|cFF33D94DASF|r watch data deleted.")
        return
    end
    if watch then return StopWatch("stopped") end
    if rec then
        print("|cFF33D94DASF|r /asf trace is on: stop it first (/asf trace).")
        return
    end
    watch = { started = date and date("%Y-%m-%d %H:%M:%S"), from = GetTime(), moments = {},
        isWatch = true, skip = WATCH_SKIP, rawMax = WATCH_RAW }
    AppelSwingsForeverDB.watch = watch
    -- Not saved (set after the saved table is handed over, cleared at the end).
    watch.spam, watch.spamLast = WATCH_SPAM, {}
    ws = { lastKind = {} }
    ring, ringHead, logRing, logHead = {}, 0, {}, 0
    StartRec(watch, true, true)
    addon_data.core.onError = function(err)
        if watch then Flag("error", 3, "Lua error: " .. tostring(err):sub(1, 300)) end
    end
    addon_data.core.tickers.watch = WatchTick
    WatchLabel()
    print(string.format("|cFF33D94DASF|r watch on: play normally (up to %d minutes). It keeps only moments where the "
        .. "bar looked wrong (up to %d). /asf watch again to stop, then /reload.", WATCH_SECS / 60, WATCH_MOMENTS))
end

-- One recorder, called once per ranged frame.
local function RecFrameNow(f, p, now, unseen)
    NoteWorld()
    local shotLine, line = FrameLine(f, p, now, unseen)
    if rec == trace then
        local out = trace.frames
        if shotLine then out[#out + 1] = shotLine end
        out[#out + 1] = line
    elseif watch then
        WatchFrame(f, p, now, shotLine, line)
    end
end
-- Never lets the recorder take the bar down: an error in it stops the
-- recording (one chat line) and the bar draws on.
local function RecBroke(err)
    local s = tostring(err):sub(1, 200)
    if watch then
        StopWatch("broke")
        print("|cFF33D94DASF|r watch error: " .. s)
    elseif trace then
        StopTrace("trace hit an error of its own (" .. s .. ") and stopped.")
    end
end
local function RecFrame(f, p, now, unseen)
    local ok, err = pcall(RecFrameNow, f, p, now, unseen)
    if not ok then RecBroke(err) end
end
swing.RecBroke = RecBroke
-- Packed before the game writes the settings, so a reload mid-watch keeps
-- the last lines too.
addon_data.core.RegisterEvent("PLAYER_LOGOUT", function()
    if watch then pcall(Flush, watch) end
end)

-- Old recordings go: a trace or watch saved more than KEEP_DAYS ago is
-- deleted at login, so neither sits in the settings file for good. One from
-- before they were dated starts its clock now.
addon_data.core.RegisterEvent("ADDON_LOADED", function(name)
    if name ~= "AppelSwingsForever" then return end
    local db = AppelSwingsForeverDB
    local now = time and time()
    if not (db and now) then return end
    for _, k in ipairs({ "trace", "watch" }) do
        local r = db[k]
        if type(r) == "table" then
            local when = tonumber(r.when)
            if not when then
                r.when = now
            elseif now - when > KEEP_DAYS * 86400 then
                db[k] = nil
                print("|cFF33D94DASF|r an old /asf " .. k .. " recording was deleted (older than "
                    .. KEEP_DAYS .. " days).")
            end
        end
    end
end)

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
                    and not (slot == "ranged" and (player.autoShotOn == true
                        or (player.pendingOn ~= nil and not swing.HiddenReload(player.pendingOn))))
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
                if slot == "ranged" and rec then RecFrame(f, traceP, now, unseen) end
                if slot == "ranged" then LineUnderPip(f) end
                if cfg and cfg.show_timer then UpdateTimer(f, cfg, slot, dropped, rangedFull, looping, now) end
            end
        end
    end
end

addon_data.core.tickers.swingbars = UpdateBars
