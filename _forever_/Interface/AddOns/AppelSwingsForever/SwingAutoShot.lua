local _, addon_data = ...
local swing = addon_data.swing
local player, P = swing.player, swing.P
local SpellName, SavedReload = P.SpellName, P.SavedReload
local Windup, RunBlock, PollLiveReload, MoveWindow = P.Windup, P.RunBlock, P.PollLiveReload, P.MoveWindow

-- Combat and off-hand state, Auto Shot on/off, presses and retries.

-- The off-hand bar only shows for an actual off-hand weapon, not a shield or
-- held item.
local INVSLOT_OFF = 17
player.hasOffhandWeapon = false

local function RefreshOffhand()
    player.hasOffhandWeapon = false
    local id = GetInventoryItemID and GetInventoryItemID("player", INVSLOT_OFF)
    if not id then return end

    local instant = C_Item and C_Item.GetItemInfoInstant
    if not instant then
        -- Can't tell, so show it rather than hide a bar that should be there.
        player.hasOffhandWeapon = true
        return
    end
    local ok, _, _, _, equipLoc = pcall(instant, id)
    if not ok then
        player.hasOffhandWeapon = true
        return
    end
    player.hasOffhandWeapon = (equipLoc == "INVTYPE_WEAPONOFFHAND" or equipLoc == "INVTYPE_WEAPON")
end

addon_data.core.RegisterEvent("PLAYER_EQUIPMENT_CHANGED", RefreshOffhand)
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", RefreshOffhand)

-- Combat state from events instead of polling every frame. combatEndAt lets
-- the bars fade out together when a fight ends.
player.inCombat = false
local function RefreshCombat()
    local was = player.inCombat
    player.inCombat = UnitAffectingCombat("player") and true or false
    if was and not player.inCombat then player.combatEndAt = GetTime() end
    if player.inCombat and not was then player.combatStartAt = GetTime() end
end
addon_data.core.RegisterEvent("PLAYER_REGEN_DISABLED", RefreshCombat)
addon_data.core.RegisterEvent("PLAYER_REGEN_ENABLED", RefreshCombat)
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", RefreshCombat)
addon_data.core.RegisterPlayerEvent("UNIT_FLAGS", RefreshCombat)

-- Channeling (Mend Pet): Auto Shot can't fire, so the server's tries fail
-- every half second; pressing !Auto Shot would cancel the channel. The bar
-- holds at the line and the spam cue stays off (SwingBars.lua). Given up
-- after CHANNEL_MAX in case the stop never comes.
local CHANNEL_MAX = 15
player.channelAt = nil
function swing.Channeling(now)
    local at = player.channelAt
    if at and (now or GetTime()) - at > CHANNEL_MAX then player.channelAt, at = nil, nil end
    return at ~= nil
end
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_CHANNEL_START", function() player.channelAt = GetTime() end)
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_CHANNEL_STOP", function() player.channelAt = nil end)
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", function() player.channelAt = nil end)

-- The ranged bar fills over the reload from PLAYER_SWING and stays full while
-- a shot is still coming. When the shot is late, the "second lap" runs over
-- the full bar up to it (SwingLap.lua).

-- autoShotOn is nil until the client tells us. Off for less than
-- AUTO_FLICKER counts as a flicker (casting something turns it off and on).
player.autoOffAt = 0
local AUTO_FLICKER = 0.5
-- Right after a stop or a landing the server hasn't seen it yet: a press
-- then fails as if you were still moving and restarts its tries from the
-- press (see FAILED_QUIET). In a 43-minute watch, of the last presses
-- before a shot that failed within 0.15 s of a stop, 18 of 19 moved the
-- try; from 0.15-0.2 s only 2 of 10. At 0.14 it went both ways, and a wrong
-- guess leaves the bar short at the shot, so the edge is kept short of it.
local STOP_SEEN = 0.13
-- A switch-on only counts once Auto Shot has stayed on this long, so a press
-- the game turns straight back off (facing away) doesn't move the bar.
local ON_SETTLE = 0.15
-- Two shot times are learned from the real shots, since they're off by the
-- same amount every time: the first shot from rest (onLag, past the windup
-- and ping) and a shot after a press that went through (pressLag, against
-- PressesTick's guess). Plain averages for the first few, then each new one
-- moves it LAG_WEIGHT of the way, so an odd shot can't throw it far.
local onLag, pressLag = { v = 0.07, n = 0 }, { v = 0, n = 0 }
-- Under Quick Shots a press's shot comes about 0.05s later than the windup
-- math says, so it learns on its own. Sharing one value dragged the normal
-- shots off after every proc.
local pressLagQs = { v = 0.05, n = 0 }
local LAG_WEIGHT, LAG_AVERAGE = 0.3, 4
-- Kept with the character's settings (shot_lags), so the first pull after
-- a /reload starts from what was learned. A saved value outside what a shot
-- can teach (Learn's limits) is dropped and learned again.
local LAG_RANGE = { on = { -0.05, 0.3 }, press = { -0.15, 0.15 }, pressQs = { -0.15, 0.15 } }
addon_data.core.RegisterEvent("ADDON_LOADED", function(name)
    if name ~= "AppelSwingsForever" or type(AppelSwingsForeverDB) ~= "table" then return end
    local db = AppelSwingsForeverDB
    db.shot_lags = type(db.shot_lags) == "table" and db.shot_lags or {}
    local saved = db.shot_lags
    for key, fresh in pairs({ on = onLag, press = pressLag, pressQs = pressLagQs }) do
        local l, r = saved[key], LAG_RANGE[key]
        if not (type(l) == "table" and type(l.v) == "number" and type(l.n) == "number"
            and l.v >= r[1] and l.v <= r[2]) then
            l = fresh
            saved[key] = l
        end
        if key == "on" then onLag = l elseif key == "press" then pressLag = l else pressLagQs = l end
    end
end)
-- The press lag for a windup starting now.
local function PressLag()
    return swing.QsUp and swing.QsUp() and pressLagQs or pressLag
end
local function Learn(l, sample)
    l.n = l.n + 1
    l.v = l.v + (sample - l.v) * (l.n < LAG_AVERAGE and 1 / l.n or LAG_WEIGHT)
end
local function OnExtra()
    return swing.Ping() + onLag.v
end
-- Runs on a ranged shot, before the lap is cleared. A shot that went
-- through a retry or a move is skipped, as is anything far off.
function swing.LearnShot(st, now)
    local note
    -- Not one that waited out a hidden reload: its shot came at the reload's end.
    if st.lapSolo and st.waited == "lap: switch-on" and st.lapAt and st.lapEnd
        and player.moveStartAt <= st.lapAt and not st.hiddenEnd then
        local _, _, pure = RunBlock(st)
        local lag = now - st.lapAt - pure - swing.Ping()
        -- A hasted first shot comes earlier than the windup math says, and
        -- learning it dragged the normal first shots early too.
        local sped = (swing.QsUp and swing.QsUp()) or (swing.RfEndAt and st.lapAt < swing.RfEndAt())
        if sped then
            note = string.format("first shot %+.3fs off the estimate, hasted, not learned", now - st.lapEnd)
        elseif lag >= -0.05 and lag <= 0.3 then
            Learn(onLag, lag)
            note = string.format("first shot %+.3fs off the estimate, lag now %.3f", now - st.lapEnd, onLag.v)
        end
    elseif st.pressDue and math.abs(now - st.pressDue) <= 0.1 then
        -- Into the one the estimate used, with the value it used.
        local l = st.pressLagT or pressLag
        Learn(l, now - st.pressDue + (st.pressLagV or l.v))
        note = string.format("press shot %+.3fs off the estimate, %spress lag now %+.3f", now - st.pressDue,
            l == pressLagQs and "Quick Shots " or "", l.v)
    end
    if note and swing.LogBarNote then swing.LogBarNote(note) end
end

-- Right after a red range error the game can say Auto Shot went off while
-- the server keeps shooting, with no word that it's on. A shot whose windup
-- began after the switch-off means it's still on. One shot right after it
-- is only the windup that was already running.
function swing.ShotWhileOff(st, now)
    if player.autoShotOn ~= false or player.pendingOn then return end
    local _, _, pure = RunBlock(st)
    if now - player.autoOffAt <= pure + 0.2 then return end
    player.autoShotOn = true
    if swing.LogBarNote then swing.LogBarNote("shot with Auto Shot off: it's still on") end
end


-- When Auto Shot can't fire (moving, out of range) the game reports a failed
-- try and tries again every AUTO_RETRY.
local AUTO_RETRY, RETRY_SHOW = 0.5, 0
-- How long after a switch-on a failed press still counts as a failed try.
local ON_PRESS = 1

-- The lap runs from `at` (or the reload's end, if later) to the shot at `shot`.
local function StartLap(st, at, shot, why)
    st.lapAt, st.lapEnd, st.lapT0, st.lapP0 = at, shot, nil, nil
    st.waited = why  -- for /asf log
    st.lapGuess = nil  -- set by LapOnMove: only guessed from movement
    st.lapByServer = nil  -- set from a failed try the game reported
    st.lapByCast = nil  -- set from the client's own Auto Shot cast
    st.blocked = nil  -- a try failed while standing still
    st.moveCheck = nil  -- a move waiting on the game's answer (LapOnMove)
    st.lapUnsure = nil  -- a stop close to the try, waiting to see (UnsureTick)
end

-- The last red error for facing away, range or line of sight (UI_ERROR_MESSAGE, below).
local blockErrAt, BLOCK_NEAR = 0, 0.2
local blockErrText
local DoubtOff  -- below, with STOP_AUTOREPEAT_SPELL
-- How long after a macro's off-and-on in one frame (player.flipAt) its
-- switch-offs and failures are taken as noise.
local FLIP_NEAR = 0.3

-- Spam cue (SwingBars.lua's red road). Once a press or a try fails, the
-- server tries again every 0.5s from that failure, and the shot waits for
-- the first of those after the reload. Pressing until one goes through gets
-- it off right as the reload ends instead. Two levels:
-- "box": it failed during the reload. The press that fixes it is one as the
--   reload ends, so spam in the windup box.
-- "bar": the reload is over and the shot is waiting on the server's retry:
--   spam now. A box still up when the reload ends becomes this.
local function ArmSpam(st, now)
    -- Not from tries that fail because you're channeling.
    if swing.Channeling(now) then return end
    if not st.spamAt then st.spamAt = now end
end
-- A box only turns into the bar once a press there would have shown it went
-- through (PressOk, below), so spamming right at the end doesn't flicker it.
local SPAM_BAR_AFTER = 0.1
-- After a press goes through the red stays, word gone, until the shot: it
-- lies under the fill, which covers it as the windup runs, so it leaves in
-- step with the bar instead of in one frame. In case the shot is late, it
-- gives up a little after the windup.
local SPAM_TAIL_SLACK = 0.3
local function SpamTail(st, through)
    if not st.spamAt then return end
    local _, _, pure = RunBlock(st)
    st.spamTailFrom, st.spamTailTo, st.spamTailLevel = through, through + pure + SPAM_TAIL_SLACK, st.spamLevel
end
-- What the game state says, before SpamCue below keeps it from blinking.
local function SpamState(now)
    local st = swing.state.ranged
    local at = st.spamAt
    if at and st.pressThroughAt and st.pressThroughAt >= at then SpamTail(st, st.pressThroughAt) end
    if at and ((st.swungAt and st.swungAt >= at) or (st.pressThroughAt and st.pressThroughAt >= at)
        or player.autoShotOn == false) then
        st.spamAt, at = nil, nil
    end
    if st.faceBlockAt or st.blocked then st.spamTailFrom = nil return nil end
    if at then
        local level = (st.dur > 0 and st.start > 0 and now < st.start + st.dur + SPAM_BAR_AFTER) and "box" or "bar"
        st.spamLevel = level
        return level
    end
    local from = st.spamTailFrom
    if from then
        if (st.swungAt and st.swungAt >= from) or now > st.spamTailTo or player.moving
            or player.autoShotOn == false then
            st.spamTailFrom = nil
        else
            return st.spamTailLevel or "box", true
        end
    end
    return nil
end

-- The windup is short and people spam through it anyway, so the cue blinking
-- on and off helps no one: once up it stays SPAM_MIN_ON, and once gone it
-- stays away SPAM_COOLDOWN. Never past a shot, Auto Shot going off or a hold.
-- 0 and 0 turn it off (0.4 and 0.5 is the capped feel).
local SPAM_MIN_ON, SPAM_COOLDOWN = 0, 0
-- Whether the SPAM word shows: the red says a retry is armed, the word says
-- press now. In the box that's from the Auto Shot line, a little before the
-- windup would start; a press there lands right as the reload ends, and with
-- a retry armed the server's next try is later still, so there's time to
-- react. With the reload over (the whole bar) it's always now.
-- Not while moving or within STOP_SEEN of a stop: a press then fails and
-- pushes the shot a retry later (presses within 0.13 s of a stop cost 0.09 s
-- on average and often a whole retry), so the word asks for it only once a
-- press can go through.
local function SpamWord(st, level, leaving, now)
    if leaving then return false end
    if player.moving or now - player.moveStopAt < STOP_SEEN then return false end
    if level == "bar" then return true end
    return st.dur > 0 and st.start > 0 and now >= st.start + st.dur - RunBlock(st)
end
-- The level to show now ("box", "bar" or nil); true while that's only the
-- red leaving after a press went through; and whether the word shows. A
-- failure's cue ends with a press that went through, the shot, or Auto Shot
-- going off. Shown while moving too: already pressing when you stop, the
-- shot starts right away. Hidden while held, where it can't help.
function swing.SpamCue(now)
    local st = swing.state.ranged
    local level, leaving = SpamState(now)
    -- Never on a first shot from rest: everyone presses that one anyway. Out
    -- of combat, not while you run. Never while channeling: a press would
    -- cancel it.
    if st.lapSolo or (not player.inCombat and player.moving) or swing.Channeling(now) then
        level, leaving = nil, nil
    end
    local shown = st.spamShownAt
    if level then
        if not shown then
            if now - (st.spamHiddenAt or -1) < SPAM_COOLDOWN then return nil end
            st.spamShownAt = now
        end
        st.spamShownLevel = level
        return level, leaving, SpamWord(st, level, leaving, now)
    end
    if shown then
        local hard = (st.swungAt and st.swungAt >= shown) or player.autoShotOn == false
            or st.faceBlockAt or st.blocked
        if not hard and now - shown < SPAM_MIN_ON then return st.spamShownLevel, true end
        st.spamShownAt, st.spamHiddenAt = nil, now
    end
    return nil
end

-- A failed try: the shot is now a windup after the next try.
-- Two failures in a row while standing still means something else is in
-- the way (range, facing), so the bar is marked blocked instead of running
-- on to a shot that won't come. One failure isn't enough on its own, since
-- it's often a try from while you were still moving. If the game's range
-- check already says the target is out of reach, or it showed a facing or
-- range error with it, one is enough.
local function Retry(st, now)
    local _, _, pure = RunBlock(st)
    StartLap(st, now, now + AUTO_RETRY + pure + RETRY_SHOW,
        player.moving and "lap: Auto Shot retry, moving" or "lap: Auto Shot retry")
    -- Tries failing while you channel aren't "something in the way".
    local standing = not player.moving and now - player.moveStopAt > MoveWindow() and not swing.Channeling(now)
    local prev = st.standFailAt
    st.standFailAt = standing and now or nil
    local out = standing and (swing.RangedOut() == true or now - blockErrAt <= BLOCK_NEAR)
    st.blocked = (standing and (out or (prev and now - prev < AUTO_RETRY + 0.25))) or nil
    if out then st.waited = st.waited .. ", out of range" end  -- for /asf log
end

-- Moves the game doesn't report a failure for:
-- * Moving during the windup cancels it. The next try comes about
--   CANCEL_RETRY after you started moving.
-- * Moving before the windup and stopping too late for the stop to reach
--   the server in time: that try fails, often silently, and so does every
--   try after it until one comes after the stop.
local CANCEL_RETRY = 0.70
-- A move late in the windup: whether it cancelled the windup isn't
-- guessed (an early one is, see EARLY_MOVE). The game interrupts the Auto Shot cast about 0.2s after a move
-- that did (UNIT_SPELLCAST_INTERRUPTED below) and says nothing when the shot
-- still goes, so until then the shot counts as coming (st.moveCheck, which
-- holds the bar).
-- A move inside the move window waits up to MOVE_ANSWER past the shot, which
-- still fires without an answer. Any other move gets its answer within about
-- a round trip if a windup was running, so no answer by AnswerWait means
-- none ran and the shot isn't coming: it falls back to a cancel then.
local MOVE_ANSWER = 0.4
local function AnswerWait() return math.max(0.25, swing.Ping() + 0.15) end
-- How long past its expected time a waiting shot still counts as maybe
-- winding up: two server retries. Longer than that, something else holds it.
local OVERDUE_ASK = 2 * AUTO_RETRY
-- A move this long or more before the shot cancels it.
local EARLY_MOVE = 0.12
-- A stop this close before the server's try may or may not reach it in
-- time, and the try itself drifts a little.
local STOP_UNSURE = 0.17
-- How long after the try its failure would have shown up by.
local function UnsureAnswer() return math.max(0.15, swing.Ping() + 0.1) end

-- A stop close to the try (LapOnMove): no failure by UnsureAnswer after it
-- means the stop made it, so the shot is the one that was due.
local function UnsureTick()
    local st = swing.state.ranged
    local u = st.lapUnsure
    if not u then addon_data.core.tickers.unsure = nil return end
    if GetTime() < u.try + UnsureAnswer() then return end
    st.lapUnsure = nil
    addon_data.core.tickers.unsure = nil
    -- A press, a move or Auto Shot going off has its own say.
    if st.pressDue or player.moving or player.autoShotOn == false then return end
    st.lapAt, st.lapEnd, st.lapT0, st.lapP0 = u.try, u.shot, nil, nil
    st.waited = "lap: stop made the try"
end

local function CancelFromMove(st, c, why)
    StartLap(st, c.at, c.at + CANCEL_RETRY + c.pure + RETRY_SHOW, why)
    st.lapGuess = true
end

local function MoveCheckTick()
    local st = swing.state.ranged
    local c = st.moveCheck
    if not c then addon_data.core.tickers.movecheck = nil return end
    -- The shot came, or Auto Shot went off: nothing left to decide.
    if st.start > c.at or player.autoShotOn == false then
        st.moveCheck = nil
        return
    end
    if GetTime() < c.by then return end
    st.moveCheck = nil
    if not c.edge then CancelFromMove(st, c, "lap: windup cancelled (no answer, no shot)") end
end

-- Whether the coming shot waits on the server's retry timer: a late shot
-- after a failed try, or one guessed from movement. That timer drifts and
-- is never shown, so the bar's idea of its windup is a guess. Not a shot
-- your own press started, whose windup began when we saw it.
function swing.OnRetryTimer(st)
    if not st.lapEnd or (st.pressDue and st.lapEnd == st.pressDue) then return false end
    return (st.lapByServer or st.lapGuess) and true or false
end

function swing.LapOnMove(started, now)
    local st = swing.state.ranged
    if player.autoShotOn == false or st.dur <= 0 or st.start <= 0 then return end
    local _, _, pure = RunBlock(st)
    -- A hidden reload drawn as a cold start still runs to its own end.
    local shot = math.max(st.start + st.dur, st.lapEnd or 0, st.hiddenEnd or 0)
    local try = shot - pure - RETRY_SHOW
    if started then
        -- A second move before the answer keeps the first: that's the one
        -- that would have cancelled it.
        local c = st.moveCheck
        if c and st.start <= c.at then return end
        -- Past the shot the bar waited for, the shot is late for a reason we
        -- didn't see, so its windup may be running: ask too. No answer means
        -- none ran, and the next try is timed from the move.
        if now >= try and now < shot + OVERDUE_ASK then
            -- On the retry timer, on a first shot from rest, or past the
            -- expected shot (a retry we didn't see), a move before the edge
            -- nearly always cancels it, so the bar drops at once instead of
            -- waiting on the answer (doubt). So does any move more than
            -- EARLY_MOVE before the shot: every one seen got cancelled, and
            -- the bar ran up to full first while it waited.
            local doubt = swing.OnRetryTimer(st) or st.lapSolo or now >= shot
                or shot - now > EARLY_MOVE
            -- Past the move line's edge: without an answer the shot still
            -- fires, on a retry too.
            local edge = now < shot + P.SHOT_NOISE and shot - now < P.TrustWindow()
            st.moveCheck = { at = now, pure = pure, edge = edge, doubt = doubt,
                by = edge and shot + MOVE_ANSWER or now + AnswerWait() }
            addon_data.core.tickers.movecheck = MoveCheckTick
        end
        return
    end
    -- A stop reaches the server a little after you make it, so one just
    -- before the try can go either way (the server's retries also drift by
    -- about 0.1s). A stop well before the try counts as in time; one within
    -- STOP_UNSURE of it is waited on (below).
    -- player.moveStartAt, not a time kept here: a move that began before
    -- Auto Shot was on (right after a /reload) has to count too.
    if player.moveStartAt < try and now > try then
        local reached = try + math.ceil((now - try) / AUTO_RETRY) * AUTO_RETRY
        StartLap(st, reached - AUTO_RETRY, reached + pure + RETRY_SHOW, "lap: stop too late for the try")
        st.lapGuess = true
    elseif player.moveStartAt < try and now > try - STOP_UNSURE and not st.pressDue then
        -- Just before the try it's a coin flip. Guessing "in time" made the
        -- zone go fast, then slow when the try failed, then fast again on a
        -- press. So it paces later and only ever speeds up: when no failure
        -- comes (UnsureTick), or a press goes through. How much later goes
        -- with the odds, so a stop that nearly made it barely slows.
        local miss = 1 - (try - now) / STOP_UNSURE
        StartLap(st, try, shot + AUTO_RETRY * miss, "lap: stop close to the try")
        st.lapByServer = true
        st.lapUnsure = { try = try, shot = shot }
        addon_data.core.tickers.unsure = UnsureTick
    end
end

-- Auto Shot was switched on at `now` (called by SettleOn below).
-- Out of Auto Shot's reach right now, by the checks the bar's hold at the
-- line uses: melee reach, the swing range, the spell range (dead zone or too
-- far). nil when none answers, or for a target just picked (its first
-- answers aren't trusted, bands.Settling).
function swing.ReachOutNow()
    local b = addon_data.bands
    if b and b.Settling and b.Settling() then return nil end
    if P.InMeleeReach() == true then return true end
    local out = swing.RangedOut()
    if out ~= nil then return out end
    if not (b and b.SpellInRange and b.ValidTarget and b.ValidTarget("target")) then return nil end
    local r = b.SpellInRange(75, "target")
    if r == nil then return nil end
    return r == false
end
local ReachTick  -- below

local function ApplyStart(now)
    local st = swing.state.ranged
    -- Only off for a moment (an ability cast): the server kept shooting, so
    -- nothing restarts and a failed press here isn't a try either.
    if now - player.autoOffAt < AUTO_FLICKER then
        st.onFirstPress = false
        return
    end
    st.onAt = now
    -- An old lap is stale now. Keep one a failed press at this switch-on made.
    if st.lapAt and st.lapAt < now then st.lapAt, st.lapEnd = nil, nil end
    st.lapSolo = nil
    -- Quick Shots may have run out since that last hasted reload.
    if swing.QsUnhaste then swing.QsUnhaste(st) end
    if swing.RfUnhaste then swing.RfUnhaste(st) end
    if st.dur <= 0 then st.dur = SavedReload() or 0 end
    if st.dur <= 0 then return end
    -- A reload still running that the bar hid when the fight ended: drawn as
    -- a cold start from the switch-on that lands on that reload's own end,
    -- not shown popping up part way.
    -- Only for a clean switch-on (standing, no move since the press): the
    -- move and retry paths time from the faked reload end.
    local clean = not st.onMoving and not player.moving and player.moveStartAt <= now
    local hiddenEnd = clean and swing.HiddenReload(now) and st.start + st.dur or nil
    st.hiddenEnd = hiddenEnd
    if hiddenEnd then
        st.lapSolo = true
        st.start, st.active = now - st.dur, false
    elseif st.start <= 0 or st.start + st.dur <= now then
        -- From idle there's no reload to wait out: only the lap shows, up to
        -- the first shot. Drop any Quick Shots shift from the last reload and
        -- take the live speed.
        st.lapSolo = true
        if st.wuShift then st.dur, st.wuShift = st.dur - st.wuShift, nil end
        local hasted
        st.dur, hasted = swing.QsColdReload(st, st.dur)
        if hasted then st.qsHasted, st.qsNote = true, "Quick Shots still up from the last shot" end
        st.dur, hasted = swing.RfColdReload(st, st.dur)
        if hasted then st.rfHasted = true end
        local live = PollLiveReload(now) or swing.RecentLive(now)
        if live and math.abs(live - st.dur) >= 0.02 then st.dur = live end
        st.start, st.active = now - st.dur, false
    end
    -- The shot never comes sooner than the switch-on's own wait, even with a
    -- reload still running.
    -- Switched on while moving but stopped before the switch-on counted: that
    -- stop found Auto Shot not on yet and started nothing, so the first shot
    -- is timed from it here. A failed try still re-times it as usual.
    local from = now
    if st.lapSolo and st.onMoving and not player.moving and player.moveStopAt >= now then
        st.onMoving, from = false, player.moveStopAt
    end
    -- Switched on while moving: the first try fails, so show nothing until
    -- that failure (or a stop) starts the lap.
    if st.lapSolo and st.onMoving then return end
    -- Switched on out of reach (too close, too far): no try can start a
    -- windup, so show nothing until reach comes back (ReachTick), as a move
    -- waits for its stop. A switch-on with a press already fails at once; one
    -- without (a new target, a macro) had the first shot fill and sit full.
    st.reachWait = nil
    if st.lapSolo and swing.ReachOutNow() == true then
        st.reachWait = now
        addon_data.core.tickers.reachwait = ReachTick
        if swing.LogBarNote then swing.LogBarNote("switched on out of reach: first shot waits for reach") end
        return
    end
    local _, _, pure = RunBlock(st)
    -- Moved after the press but before the switch-on counted: that cancelled
    -- the windup the press started.
    if st.lapSolo and player.moveStartAt > now then
        local from = player.moveStartAt
        StartLap(st, from, from + CANCEL_RETRY + pure + RETRY_SHOW, "lap: windup cancelled before the switch-on counted")
        st.lapGuess = true
        return
    end
    local shot = from + pure + OnExtra()
    if hiddenEnd then shot = math.max(shot, hiddenEnd) end
    -- If the client reported its own cast, that wins over our estimate.
    if st.lapByCast and st.lapEnd then return end
    if shot > math.max(st.start + st.dur, st.lapEnd or 0) then StartLap(st, from, shot, "lap: switch-on") end
end

-- Whether Auto Shot can't reach the target right now: the game's ranged
-- swing range says no (dead zone or too far), or it's in melee reach.
-- Used for presses only. The cold start doesn't need it: out of reach the
-- switch-on press fails at once, and that already cancels it (PendingSpan's
-- lapAt check), while this check can read "out" with the shot about to fire.
function swing.ShotCantReach()
    if swing.RangedOut() == true then return true end
    return P.InMeleeReach() == true
end

-- A switch-on from idle only counts ON_SETTLE after the press, but its lap is
-- drawn from the press so it grows smoothly from the left.
-- Returns the press time and the lap's length, or nil.
-- A reload still running at `at` that the bar hid when the fight ended (as
-- SwingBars.lua's dropped bars), without "Start at 100%": a switch-on then
-- draws it as a cold start.
function swing.HiddenReload(at)
    local rb = swing.bars and swing.bars.ranged
    local cfg = rb and rb.cfg
    if not cfg or cfg.start_full or swing.preview then return false end
    local st, endAt = swing.state.ranged, player.combatEndAt
    return endAt ~= nil and st.start > 0 and st.dur > 0 and st.start <= endAt and st.start + st.dur > at
end

function swing.PendingSpan()
    local at = player.pendingOn
    if not at or at - player.autoOffAt < AUTO_FLICKER then return nil end
    local st = swing.state.ranged
    -- Drawn to the hidden reload's end, at the earliest.
    local hiddenEnd = swing.HiddenReload(at) and st.start + st.dur or nil
    if not hiddenEnd and st.start > 0 and st.start + st.dur > at then return nil end
    -- The press already failed, so the shot is a retry away.
    if st.lapAt and st.lapAt >= at then return nil end
    -- Switched on while moving, then stopped: drawn from the stop (as
    -- ApplyStart times it).
    local moved = st.onMoving
    if moved and not player.moving and player.moveStopAt >= at then at, moved = player.moveStopAt, false end
    -- Moving at or since the press: no shot coming yet.
    if moved or player.moving or player.moveStartAt > at then return nil end
    -- Out of reach: no shot either (ApplyStart then waits for reach).
    if swing.ReachOutNow() == true then return nil end
    -- Same reload ApplyStart will use.
    local dur = swing.QsColdReload(st, st.dur > 0 and st.dur - (st.wuShift or 0) or SavedReload() or 0)
    dur = swing.RfColdReload(st, dur)
    local live = PollLiveReload(at) or swing.RecentLive(at)
    if live and math.abs(live - dur) >= 0.02 then dur = live end
    if dur <= 0 then return nil end
    local _, _, pure = Windup(dur)
    local len = pure + OnExtra()
    if hiddenEnd then len = math.max(len, hiddenEnd - at) end
    if len <= 0 then return nil end
    return at, len
end
-- A first shot waiting for reach (ApplyStart): it starts once reach has
-- been back REACH_BACK, timed from the first "in reach" answer, as a stop
-- times one. Ends when Auto Shot goes off, a shot comes or a lap started.
local REACH_BACK = 0.1
function ReachTick()
    local st = swing.state.ranged
    if not st.reachWait or player.autoShotOn ~= true or not st.lapSolo or st.lapAt then
        st.reachWait, st.reachBackAt = nil, nil
        addon_data.core.tickers.reachwait = nil
        return
    end
    local now = GetTime()
    if swing.ReachOutNow() ~= false then st.reachBackAt = nil return end
    st.reachBackAt = st.reachBackAt or now
    if now - st.reachBackAt < REACH_BACK then return end
    local from = st.reachBackAt
    st.reachWait, st.reachBackAt = nil, nil
    addon_data.core.tickers.reachwait = nil
    -- Moving now: the stop starts it, as for a switch-on while moving.
    if player.moving then st.onMoving = true return end
    local _, _, pure = RunBlock(st)
    local shot = from + pure + OnExtra()
    if st.hiddenEnd then shot = math.max(shot, st.hiddenEnd) end
    if swing.LogBarNote then swing.LogBarNote("back in reach: first shot timed from now") end
    -- Drawn from empty now, landing on that shot (from `from` it would
    -- appear REACH_BACK of the way in at once).
    StartLap(st, math.min(now, shot - 0.05), shot, "lap: switch-on")
end

-- How long a fill pulled back to the line while standing takes to fade out.
-- One length for every style (SwingBars.lua's ghost, SwingBouk.lua).
swing.PULL_FADE = 0.15
-- How far a cold start (first shot from rest, press `at` to shot `to`) is
-- drawn, 0 to 1: one steady pace from the press, as the windup itself runs.
-- All cold start drawing goes through here so the pieces line up.
swing.COLD_SLOW = 1.1
function swing.ColdShare(at, to, now)
    -- Drawn COLD_SLOW slower than the shot's own time: the whole bar in
    -- under half a second read as rushed. The shot then usually fires a
    -- little short of full, and the bar finishes at its own pace
    -- (SwingBars.lua). Only the drawing; the shot's time stays as it is.
    local len = (to - at) * swing.COLD_SLOW
    if len <= 0 then return 1 end
    return math.max(0, math.min(1, (now - at) / len))
end
function swing.PendingLap(now)
    local at, len = swing.PendingSpan()
    if not at then return nil end
    return swing.ColdShare(at, at + len, now)
end
-- Time left to that shot, for the timer text.
function swing.PendingLeft(now)
    local at, len = swing.PendingSpan()
    return at and at + len - now or nil
end
local SettleOn  -- below
addon_data.core.RegisterEvent("START_AUTOREPEAT_SPELL", function()
    player.offDoubtAt = nil
    -- Off and back on in the same frame (a macro's melee ability does that on
    -- every press): the server never stopped, so nothing changes.
    if GetTime() == player.lastStopAt then
        player.flipAt = GetTime()
        -- A switch-on still settling just carries on.
        if player.pendingOn and player.pendingStopAt == GetTime() then
            player.pendingStopAt = nil
            return
        end
        if player.onBeforeStop then
            player.autoShotOn, player.autoOffAt, player.pendingOn = true, player.offBeforeStop, nil
            player.pendingStopAt = nil
            return
        end
    end
    -- Spamming !Auto Shot fires this again while it's already on.
    if player.autoShotOn then return end
    if not player.pendingOn then
        if GetTime() - player.autoOffAt < AUTO_FLICKER then
            swing.state.ranged.onFirstPress = false
        else
            swing.state.ranged.onFirstPress = nil
            -- A buff that ran out while idle slows the first shot. Known now,
            -- so the fill drawn from the press already has the right pace
            -- and line (ApplyStart did it only once the switch-on counted).
            local st = swing.state.ranged
            if swing.QsUnhaste then swing.QsUnhaste(st) end
            if swing.RfUnhaste then swing.RfUnhaste(st) end
        end
        swing.state.ranged.onMoving = player.moving
        -- Switching on is a new try, as a press is: an old facing or range
        -- error no longer holds the bar (it flashed full at the line until
        -- the press came through). A red error marks it again.
        swing.state.ranged.faceBlockAt = nil
    end
    if not player.pendingOn then player.pendingStopAt = nil end
    player.pendingOn = player.pendingOn or GetTime()
    addon_data.core.tickers.autoshoton = SettleOn
end)
-- Only runs while a switch-on is waiting to count.
function SettleOn()
    if not player.pendingOn then addon_data.core.tickers.autoshoton = nil return end
    -- Switched off again before it counted, with no switch-on in that frame:
    -- as if it never came on. Unless that came right after a macro's
    -- off-and-on, when the server never stopped.
    local cut = player.pendingStopAt
    if cut and GetTime() > cut then
        player.pendingStopAt = nil
        if not (player.flipAt and cut - player.flipAt <= FLIP_NEAR) then
            player.pendingOn = nil
            addon_data.core.tickers.autoshoton = nil
            return
        end
    end
    if GetTime() - player.pendingOn < ON_SETTLE then return end
    addon_data.core.tickers.autoshoton = nil
    local at = player.pendingOn
    player.pendingOn, player.autoShotOn = nil, true
    ApplyStart(at)
end
-- Switching Auto Shot off sends a failure in the same frame, just before
-- STOP_AUTOREPEAT_SPELL. That isn't a real try (the shot already winding up
-- still fires), so we remember the lap from before it and put it back.
local retryUndo
-- The game's red error text for facing away, out of range, line of sight.
-- Auto Shot turning off right after one isn't a flicker, so the bar drops
-- its windup straight away.
local BLOCK_ERRORS = nil
local ERR_LOG_EVERY = 1
local errLogText, errLogAt, errLogSkipped = nil, -1, 0
-- Errors the range check can see clearing ("range") and ones it can't.
local BLOCK_KIND = { SPELL_FAILED_OUT_OF_RANGE = "range", ERR_OUT_OF_RANGE = "range", SPELL_FAILED_TOO_CLOSE = "range" }
addon_data.core.RegisterEvent("UI_ERROR_MESSAGE", function(a, b)
    -- Built on the first error, when the client's strings are surely loaded.
    if not BLOCK_ERRORS then
        BLOCK_ERRORS = {}
        for _, k in ipairs({ "ERR_BADATTACKFACING", "SPELL_FAILED_UNIT_NOT_INFRONT", "SPELL_FAILED_OUT_OF_RANGE",
            "ERR_OUT_OF_RANGE", "SPELL_FAILED_LINE_OF_SIGHT", "SPELL_FAILED_TOO_CLOSE" }) do
            local s = _G[k]
            if type(s) == "string" then BLOCK_ERRORS[s] = BLOCK_KIND[k] or "facing" end
        end
    end
    -- Newer clients pass (type, text), older ones just (text). Hidden text
    -- can't be used as a table key, so it's skipped.
    local function Is(v)
        return type(v) == "string" and not (issecretvalue and issecretvalue(v)) and BLOCK_ERRORS[v]
    end
    local kind = Is(a) or Is(b)
    if kind then
        blockErrAt = GetTime()
        blockErrText = Is(a) and a or b
        local st = swing.state.ranged
        -- No shot is coming: your press got this (out of range it never even
        -- goes out), or the server's own try did. SwingBars.lua holds the bar.
        -- Except a range error once the windup runs: the server only checks
        -- range when it begins, so that shot still fires.
        local _, _, wu = RunBlock(st)
        local due = math.max(st.start + st.dur, st.lapEnd or 0)
        local running = kind == "range" and st.start > 0 and not player.moving
            and player.moveStopAt <= due - wu and blockErrAt >= due - wu and blockErrAt < due + 0.4
        if not running then st.faceBlockAt, st.faceBlockWhy = blockErrAt, kind end
        if kind ~= "range" then st.faceErrAt = blockErrAt end
        -- The game's word on range, for the bar's hold at the edge (WindupZone).
        if kind == "range" then player.rangeErrAt = blockErrAt end
        -- Holding a key down retries the cast every frame, and every retry
        -- sends the error again: log the same one once a second at most.
        local text = Is(a) and a or b
        if swing.LogBarNote and swing.logging then
            if text ~= errLogText or blockErrAt - errLogAt >= ERR_LOG_EVERY then
                local more = errLogSkipped > 0 and string.format(" (+%d more)", errLogSkipped) or ""
                swing.LogBarNote("game error: " .. text .. " (bar held)" .. more)
                errLogText, errLogAt, errLogSkipped = text, blockErrAt, 0
            else
                errLogSkipped = errLogSkipped + 1
            end
        end
        -- The error can come just after the failed try it belongs to.
        if st.standFailAt and blockErrAt - st.standFailAt <= BLOCK_NEAR and st.lapAt == st.standFailAt then
            st.blocked = true
        end
    end
end)
-- The client's own word on whether Auto Shot is repeating, or nil if it
-- can't be read.
local function ClientAutoOn()
    local ok, on
    if C_Spell and C_Spell.IsAutoRepeatSpell then
        ok, on = pcall(C_Spell.IsAutoRepeatSpell, 75)
    elseif IsAutoRepeatSpell then
        ok, on = pcall(IsAutoRepeatSpell, SpellName(75))
    end
    if ok and not (issecretvalue and issecretvalue(on)) and type(on) == "boolean" then return on end
    return nil
end
-- STOP_AUTOREPEAT_SPELL right after a red range error can be wrong (the
-- server keeps shooting and no START follows), so ask the client for a
-- little while after one.
local OFF_ASK, OFF_ASK_EVERY = 1.5, 0.1
local offAskAt, offAskYes = 0, 0
local function OffAskTick()
    local now = GetTime()
    if player.autoShotOn ~= false or player.pendingOn or now - player.autoOffAt > OFF_ASK then
        addon_data.core.tickers.offask = nil
        return
    end
    if now - offAskAt < OFF_ASK_EVERY then return end
    offAskAt = now
    -- Twice in a row, so a real switch-on's START has had time to come.
    offAskYes = ClientAutoOn() == true and offAskYes + 1 or 0
    if offAskYes >= 2 then
        addon_data.core.tickers.offask = nil
        player.autoShotOn = true
        if swing.LogBarNote then swing.LogBarNote("Auto Shot off was wrong: the client says it's still on") end
    end
end
-- A macro with a melee ability and !Auto Shot (Raptor Strike first) switches
-- Auto Shot off and on in one frame on every press, then off again a moment
-- later while the server keeps shooting, with no word that it's on. That
-- last switch-off is doubted: Auto Shot counts as on until a shot proves
-- it, or none comes in time.
local DOUBT_WAIT = 0.6
local RANGE_TEXTS
local doubtLogAt = -1
local function DoubtTick()
    local at = player.offDoubtAt
    if not at or player.autoShotOn ~= true then
        player.offDoubtAt = nil
        addon_data.core.tickers.offdoubt = nil
        return
    end
    local st, now = swing.state.ranged, GetTime()
    if st.swungAt and st.swungAt > at then
        player.offDoubtAt = nil
        addon_data.core.tickers.offdoubt = nil
        return
    end
    -- The server's own failed tries say it's still trying, so still on.
    local due = math.max(st.start + st.dur, st.lapEnd or 0, at, player.moveStopAt, player.serverFailAt or 0)
    if player.moving or (player.inCombat and now < due + DOUBT_WAIT) or ClientAutoOn() == true then return end
    player.offDoubtAt = nil
    addon_data.core.tickers.offdoubt = nil
    player.autoShotOn = false
    if swing.LogBarNote then swing.LogBarNote("no shot came: Auto Shot really was off") end
end
function DoubtOff(now)
    if player.autoShotOn ~= false or player.pendingOn or not player.inCombat then return end
    -- Only right after an off-and-on in one frame, which such a macro does
    -- on every press. A plain Auto Shot button never does that.
    if not (player.flipAt and now - player.flipAt <= FLIP_NEAR) then return end
    if not RANGE_TEXTS then
        RANGE_TEXTS = {}
        for _, k in ipairs({ "ERR_OUT_OF_RANGE", "SPELL_FAILED_OUT_OF_RANGE" }) do
            if type(_G[k]) == "string" then RANGE_TEXTS[_G[k]] = true end
        end
    end
    -- A red error just now other than "out of range" (too close, facing,
    -- line of sight) says Auto Shot really can't go.
    if now - blockErrAt <= BLOCK_NEAR and not (blockErrText and RANGE_TEXTS[blockErrText]) then return end
    -- A real "out of range" or the dead zone does stop it.
    if swing.RangedOut() == true or P.InMeleeReach() == true then return end
    local b = addon_data.bands
    if b and b.SpellInRange and b.SpellInRange(75, "target") == false then return end
    -- Only once Auto Shot had counted as on, or while shots are coming. A
    -- switch-on still settling has to set up its own first shot.
    local st = swing.state.ranged
    if st.dur <= 0 or st.start <= 0 then return end
    if not (player.onBeforeStop or (st.swungAt and now - st.swungAt <= st.dur + 1.5)) then return end
    player.autoShotOn, player.offDoubtAt = true, now
    addon_data.core.tickers.offdoubt = DoubtTick
    -- Every press of such a macro does it, so the log says it once a second.
    if swing.LogBarNote and now - doubtLogAt >= 1 then
        doubtLogAt = now
        swing.LogBarNote("Auto Shot off right after an off-and-on: kept on until a shot says")
    end
end
addon_data.core.RegisterEvent("STOP_AUTOREPEAT_SPELL", function()
    local now = GetTime()
    if now - blockErrAt <= BLOCK_NEAR then swing.state.ranged.blockedAt = now end
    local u = retryUndo
    retryUndo = nil
    if u and u.at == now then
        local st = swing.state.ranged
        st.lapAt, st.lapEnd, st.lapT0, st.lapP0 = u.lapAt, u.lapEnd, u.lapT0, u.lapP0
        st.waited, st.lapGuess, st.blocked = u.waited, u.lapGuess, u.blocked
        if swing.LogTry then swing.LogTry("that was Auto Shot going off, retry undone", player.moving) end
    end
    player.offDoubtAt, player.lastStopAt = nil, now
    player.onBeforeStop, player.offBeforeStop = player.autoShotOn == true, player.autoOffAt
    -- Turned off again before it counted: SettleOn decides, a frame later,
    -- once it's clear whether a switch-on came with it.
    if player.pendingOn then
        player.pendingStopAt = now
        return
    end
    player.autoShotOn, player.autoOffAt = false, now
    DoubtOff(now)
    if now - blockErrAt <= BLOCK_NEAR + 0.2 then
        offAskAt, offAskYes = 0, 0
        addon_data.core.tickers.offask = OffAskTick
    end
end)
-- New target while Auto Shot is off (usually the old one died): switching on
-- again is a fresh start, not a flicker.
addon_data.core.RegisterEvent("PLAYER_TARGET_CHANGED", function()
    if player.autoShotOn == false then player.autoOffAt = 0 end
    swing.state.ranged.faceBlockAt, swing.state.ranged.faceErrAt = nil, nil
    swing.state.ranged.spamAt = nil
end)
local function NoteRetry(st, now)
    -- Two failures in one frame: keep the state from before the first.
    if retryUndo and retryUndo.at == now then return end
    retryUndo = { at = now, lapAt = st.lapAt, lapEnd = st.lapEnd, lapT0 = st.lapT0,
        lapP0 = st.lapP0, waited = st.waited, lapGuess = st.lapGuess, blocked = st.blocked }
end

local function Readable(v) return v ~= nil and not (issecretvalue and issecretvalue(v)) end
local function IsAutoShot(id)
    return type(id) == "number" and Readable(id) and (id == 75 or SpellName(id) == SpellName(75))
end

-- Some clients report the windup as an actual Auto Shot cast. If so, use its
-- real start and end instead of our estimate. Forever doesn't.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_START", function(_, _, spellID)
    if not IsAutoShot(spellID) or not UnitCastingInfo then return end
    local _, _, _, s, f = UnitCastingInfo("player")
    if not (Readable(s) and Readable(f) and type(s) == "number" and type(f) == "number" and f > s) then return end
    s, f = s / 1000, f / 1000
    local st = swing.state.ranged
    if f <= st.start + st.dur then return end
    StartLap(st, s, f, "lap: client's Auto Shot cast")
    st.lapByCast = true
end)

-- Your own !Auto Shot presses fail the same way the server's tries do, even
-- when the shot is on time, so they have to be told apart. A press is always
-- SENT first and its failure has the same cast ID; the server's tries never
-- are. A press that goes through can bring the shot forward (see PressesTick).
local pressIDs, PRESS_KEEP, PRESS_NEAR = {}, 5, 0.05
local pendingPresses = {}  -- cast ID -> sent at, until we know if it failed
local PressesTick  -- below
-- When you last cast something other than Auto Shot. Casting turns Auto Shot
-- off and on for a moment while the server keeps shooting; OffByCast tells
-- that flicker apart from a real switch-off.
player.otherCastAt = -1
local CAST_NEAR = 0.1
-- The last frames another spell failed and Auto Shot failed. A red error in
-- a frame where another spell was tried and Auto Shot didn't fail is that
-- spell's (spamming it while facing away), not your Auto Shot press's.
local otherFailAt, autoFailAt = -1, -1
local function OthersError(at)
    return (player.otherCastAt == at or otherFailAt == at) and autoFailAt ~= at
end
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED", function(_, _, spellID)
    if not Readable(spellID) then return end
    if IsAutoShot(spellID) then autoFailAt = GetTime() else otherFailAt = GetTime() end
end)
function swing.OffByCast()
    return player.autoShotOn == false and math.abs(player.otherCastAt - player.autoOffAt) <= CAST_NEAR
        and GetTime() - player.autoOffAt < AUTO_FLICKER
end
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SENT", function(_, _, guid, spellID)
    if not IsAutoShot(spellID) then
        if Readable(spellID) then player.otherCastAt = GetTime() end
        return
    end
    if not Readable(guid) then return end
    local now = GetTime()
    -- A new press may well face the right way; a red error marks it again.
    -- Unless the reload and any lap are already over: then the bar would
    -- show that old lap full. The hold stays until the press goes through
    -- (PressesTick), which fills from the press instead: from empty, or on
    -- from the line for a bar held there.
    local held = swing.state.ranged
    local rb = swing.bars and swing.bars.ranged
    local drawnEmpty = not (rb and rb.asfShownP and rb.asfShownP > 0.02)
    local inBox = swing.DrawnInBox and swing.DrawnInBox(rb)
    if held.faceBlockAt and player.autoShotOn and held.dur > 0 and held.start > 0
        and now >= math.max(held.start + held.dur, held.lapEnd or 0)
        and (drawnEmpty or inBox or not held.lapSolo) then
        held.heldPressAt, held.heldInBox = now, inBox and not drawnEmpty
    else
        held.faceBlockAt = nil
    end
    for id, at in pairs(pressIDs) do
        if now - at > PRESS_KEEP then pressIDs[id] = nil end
    end
    pressIDs[guid] = now
    swing.state.ranged.lastPressAt = now
    if player.autoShotOn then
        pendingPresses[guid] = now
        addon_data.core.tickers.presses = PressesTick
    end
    -- Remember the first press of a switch-on.
    local st = swing.state.ranged
    if st.onFirstPress == nil and (player.pendingOn or st.onAt and player.autoShotOn and now - st.onAt < ON_PRESS) then
        st.onFirstPress = guid
    end
    if swing.LogPress then swing.LogPress(player.moving) end
end)
local function PressedNear(now, secs)
    for _, at in pairs(pressIDs) do
        if math.abs(now - at) <= secs then return true end
    end
    return false
end

-- Payload is unit, cast GUID, spell ID (plus one more that's nil on Forever),
-- so the spell ID isn't the last value.
local loggedTry
local function LogTry(guid, what, server)
    if guid == loggedTry or not swing.LogTry then return end
    loggedTry = guid
    swing.LogTry(what, player.moving, server)
end
-- The game's answer to a move during the windup (LapOnMove): the Auto Shot
-- cast is interrupted, so the shot isn't coming and the next try is timed
-- from the move. It comes three times; the first one settles it. A move a
-- little before our windup estimate counts too, as the server's windup can
-- start a bit sooner.
-- Not an interrupt of your own press: the client drops its copy of that
-- cast the moment you move, in the same frame, while the server's windup
-- can still fire. A real answer takes a trip to the server and back, so
-- one sooner than INTERRUPT_MIN_LAG after the move is the client's own.
local INTERRUPT_MIN_LAG = 0.04
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_INTERRUPTED", function(_, guid, spellID)
    if not IsAutoShot(spellID) then return end
    if Readable(guid) and pressIDs[guid] then return end
    local st, now = swing.state.ranged, GetTime()
    if st.dur <= 0 or st.start <= 0 then return end
    local c = st.moveCheck
    if not (c and st.start <= c.at) then
        local at = player.moveStartAt
        if not (at > st.start and now - at <= MOVE_ANSWER + swing.Ping()) then return end
        -- Already settled by an earlier copy.
        if st.lapGuess and st.lapAt == at then return end
        local _, _, pure = RunBlock(st)
        c = { at = at, pure = pure }
    end
    if now - c.at < INTERRUPT_MIN_LAG then return end
    CancelFromMove(st, c, "lap: windup cancelled (the game said so)")
    if swing.LogBarNote then swing.LogBarNote("Auto Shot interrupted by your move: windup cancelled") end
end)

-- The game sends every failure twice. Only the first copy is used.
local lastFailID
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED_QUIET", function(_, guid, spellID)
    if IsAutoShot(spellID) then autoFailAt = GetTime() end
    if not (IsAutoShot(spellID) and Readable(guid)) then return end
    if guid == lastFailID then return end
    lastFailID = guid
    local st, now = swing.state.ranged, GetTime()
    local pressAt = pressIDs[guid]
    -- Auto Shot switched off earlier in this frame (a macro's melee ability
    -- does that on every press): the failure only says so, it's no try.
    if player.lastStopAt == now then
        if pressAt then pendingPresses[guid] = nil end
        return LogTry(guid, "that was Auto Shot going off")
    end
    if not pressAt then player.serverFailAt = now end
    -- Standing, right after a macro's off-and-on: failures then, your
    -- press's or the server's, are noise. The shot still comes on time.
    if player.flipAt and now - player.flipAt <= FLIP_NEAR and not player.moving
        and now - player.moveStopAt > MoveWindow() then
        if pressAt then pendingPresses[guid] = nil end
        return LogTry(guid, "stale, right after an off-and-on", not pressAt)
    end
    if pressAt and now - pressAt <= PRESS_KEEP then
        pendingPresses[guid] = nil
        -- The first press of a switch-on failing right away counts as a real
        -- failed try: the server tries again AUTO_RETRY later. Later presses
        -- fail because the windup is already going, so they don't count.
        -- Not when this failure is just Auto Shot being switched off, or right
        -- after spamming while facing away, when it says nothing about the try.
        -- Right after a stop, a landing or a quick Auto Shot flip the windup is
        -- already running, and that's why the press failed.
        local _, _, wuOn = RunBlock(st)
        if st.onFirstPress == guid and now - pressAt <= PRESS_NEAR and st.dur > 0 and st.start > 0
            and (player.moving or (now - player.moveStopAt >= wuOn and now - player.autoOffAt >= wuOn))
            and not (player.autoShotOn == false and player.autoOffAt == now)
            and not (st.faceErrAt and now - st.faceErrAt < 1) then
            st.onFirstPress = false
            NoteRetry(st, now)
            Retry(st, now)
            st.lapByServer = true
            ArmSpam(st, now)
            return LogTry(guid, "press at switch-on, server retries 0.5s later")
        end
        -- A press that fails shortly before the windup would start also pushes
        -- the server's next try to AUTO_RETRY after the press. It has to be
        -- clearly before the windup (PRESS_CLEAR); right at the edge it goes
        -- either way, and missing it only makes the bar wait full. The
        -- server's windup can start up to about 0.13s before the bar's
        -- reload end, so a press later than that fails against it.
        -- Only during the reload; past it, only a press while moving does (below).
        if now - pressAt <= PRESS_NEAR and player.autoShotOn and st.dur > 0 and st.start > 0
            and not st.pressThroughAt and not st.pressDue then
            local PRESS_CLEAR = 0.15
            local _, _, wu = RunBlock(st)
            local base = st.start + st.dur
            local ws = base - wu - PRESS_CLEAR
            local shot = pressAt + AUTO_RETRY + wu + RETRY_SHOW
            if pressAt < ws and shot > base then
                -- Undone if this is only Auto Shot going off (STOP_AUTOREPEAT_SPELL).
                NoteRetry(st, now)
                StartLap(st, pressAt, shot, "lap: your press moved the server's try")
                -- The game said so as surely as with its own failed try: the
                -- zone glides to this shot instead of filling early and waiting.
                st.lapByServer = true
                ArmSpam(st, now)
                return LogTry(guid, (player.moving and "press while moving" or "press before the windup")
                    .. ", server retries 0.5s later")
            end
        end
        -- Within STOP_SEEN of a stop: its next try comes AUTO_RETRY after the
        -- press, whether in the reload or past it.
        local sinceStop = pressAt - player.moveStopAt
        if now - pressAt <= PRESS_NEAR and not player.moving and player.autoShotOn and st.dur > 0 and st.start > 0
            and sinceStop >= 0 and sinceStop < STOP_SEEN and not st.pressThroughAt and not st.pressDue then
            local _, _, wu = RunBlock(st)
            local shot = pressAt + AUTO_RETRY + wu + RETRY_SHOW
            if shot > math.max(st.start + st.dur, st.lapEnd or 0) then
                NoteRetry(st, now)
                StartLap(st, pressAt, shot, "lap: your press moved the server's try")
                st.lapByServer = true
                ArmSpam(st, now)
                return LogTry(guid, "press right after a stop, server retries 0.5s later")
            end
        end
        -- Past the reload, a press that fails because you're moving restarts
        -- the server's retries from the press too. Standing, a failed press
        -- there is only the windup already running, which it doesn't move.
        if now - pressAt <= PRESS_NEAR and player.moving and player.autoShotOn and st.dur > 0 and st.start > 0
            and pressAt >= st.start + st.dur and not st.pressDue then
            local _, _, wu = RunBlock(st)
            NoteRetry(st, now)
            StartLap(st, pressAt, pressAt + AUTO_RETRY + wu + RETRY_SHOW, "lap: your press moved the server's try")
            st.lapByServer = true
            ArmSpam(st, now)
            return LogTry(guid, "press while moving, server retries 0.5s later")
        end
        -- A press failing during the reload starts the retry chain too. One
        -- failing after it (or in the windup of a press that went through)
        -- is only the windup already running.
        local _, _, wuNow = RunBlock(st)
        if player.autoShotOn and st.dur > 0 and st.start > 0 and now < st.start + st.dur - wuNow
            and not (st.pressThroughAt and now - st.pressThroughAt < wuNow + 0.2) then
            ArmSpam(st, now)
        end
        return LogTry(guid, "press ignored")
    end
    -- The server is trying again, so the normal handling takes over. Unless
    -- the try came with a red error, which sometimes arrives first.
    if now - blockErrAt > BLOCK_NEAR then st.faceBlockAt = nil end
    if player.autoShotOn == false or st.dur <= 0 or st.start <= 0 then return end
    -- Same frame as a press: the press took over, so this isn't a try.
    if PressedNear(now, PRESS_NEAR) then return end
    -- A press already started the windup, so the server's retry failing
    -- during it is stale.
    if st.pressDue and now < st.pressDue + 0.1 then return end
    if not player.moving and st.pressThroughAt then
        local _, _, wu = RunBlock(st)
        if now - st.pressThroughAt <= wu + 0.1 then return end
    end
    -- After a stop the server starts the windup as soon as it sees the stop,
    -- but its retry timer can still report one more failure during that
    -- windup. So the first failure within a second of a stop is skipped. This
    -- only applies to a stop at or after the windup's start; a stop before it
    -- is followed by real tries.
    local _, _, pure = RunBlock(st)
    if not player.moving and now - player.moveStopAt > MoveWindow() + 0.15 and now - player.moveStopAt < 1
        and player.moveStopAt >= st.start + st.dur - pure
        and st.skippedFor ~= player.moveStopAt then
        st.skippedFor = player.moveStopAt
        return LogTry(guid, "stale, server already had your stop")
    end
    -- A failure mid-reload whose retry still lands before the reload ends
    -- changes nothing.
    ArmSpam(st, now)
    if now + AUTO_RETRY + pure + RETRY_SHOW <= st.start + st.dur then
        return LogTry(guid, nil, true)
    end
    NoteRetry(st, now)
    Retry(st, now)
    st.lapByServer = true
    LogTry(guid, "retry", true)
end)

-- A press that goes through starts the windup right away instead of waiting
-- for the server's next try, so the shot comes a windup after the press. A
-- failed press fails within the same frame, so one with no failure after
-- PressOk went through. The lap then speeds up to land on that shot.
-- If a press does fail late (rare), the shot just comes after the lap ends.
-- The wait is short so the speed-up starts sooner and stays gentle; a red
-- error comes from the server, so on a slow connection it covers the ping
-- (at most 0.1s).
local PRESS_SHOW = 0.02
local function PressOk()
    return math.min(0.1, math.max(0.04, swing.Ping() + 0.015))
end
function PressesTick()
    if not next(pendingPresses) then addon_data.core.tickers.presses = nil return end
    local now = GetTime()
    local through
    local wait = PressOk()
    for guid, at in pairs(pendingPresses) do
        if now - at >= wait then
            pendingPresses[guid] = nil
            -- A red error with no failure report still means it didn't go through.
            local errored = blockErrAt >= at and blockErrAt - at <= wait and not OthersError(blockErrAt)
            if not errored and (not through or at > through) then through = at end
        end
    end
    if not through or player.moving or not player.autoShotOn then return end
    -- Out of Auto Shot's reach a press can't start a windup. Its failure can
    -- come well after PRESS_OK, so it would pass as gone through.
    if swing.ShotCantReach() then
        if swing.LogBarNote then swing.LogBarNote("your press didn't count: target out of Auto Shot's reach") end
        return
    end
    local st = swing.state.ranged
    st.pressThroughAt = through
    SpamTail(st, through)
    st.spamAt = nil
    local _, _, pure = RunBlock(st)
    local lag = PressLag()
    local shot = through + pure + PRESS_SHOW + lag.v
    -- LearnShot learns into the one used here.
    st.pressLagT, st.pressLagV = lag, lag.v
    -- A press inside the running windup restarts it, unless it reached the
    -- server before the windup began (within about half a ping).
    -- Based on only a couple of cases so far.
    local cur = math.max(st.start + st.dur, st.lapEnd or 0)
    if shot > cur + 0.03 then
        if st.dur > 0 and st.start > 0 and through < cur and through >= cur - pure + swing.Ping() / 2 then
            StartLap(st, through, shot, "lap: your press restarted the windup")
            st.pressDue = shot
            if swing.LogPress then swing.LogPress(player.moving, true) end
        elseif st.heldPressAt == through and through >= cur then
            -- Held by a red error with nothing left to wait for: this press
            -- starts the shot, so the fill runs from it.
            st.faceBlockAt, st.faceErrAt, st.heldPressAt = nil, nil, nil
            -- Held at the line: the windup zone carries on from there.
            if st.heldInBox then st.lapSolo = nil end
            StartLap(st, through, shot, "lap: your press went through after a red error")
            st.pressDue = shot
            if swing.LogPress then swing.LogPress(player.moving, true) end
        end
        return
    end
    -- A press can go through a little before the reload's end, as the
    -- server's own try comes a bit after it: then the shot comes before the
    -- lap's end too (SwingBars.lua's ZoneStanding glides to it).
    if st.dur > 0 and st.start > 0 and through >= st.start and shot < st.start + st.dur - 0.03
        and not st.lapEnd then
        st.pressDue, st.blocked = shot, nil
        if swing.LogPress then swing.LogPress(player.moving, true) end
        return
    end
    local p = swing.LapProgress(now)
    if not p then return end
    -- The shot comes sooner: the lap follows it.
    if shot <= now or shot > st.lapEnd - 0.03 then return end
    st.pressDue, st.blocked = shot, nil
    local from = math.max(st.lapAt, st.start + st.dur)
    if shot <= from then
        -- Not showing yet, and the shot comes by the reload's end: no lap.
        st.lapAt, st.lapEnd = nil, nil
    elseif now < from then
        st.lapEnd = shot  -- not showing yet: it runs from the reload's end
    else
        st.lapT0, st.lapP0, st.lapEnd = now, p, shot
    end
    st.waited = (st.waited or "lap") .. ", your press went through"
    if swing.LogPress then swing.LogPress(player.moving, true) end
end

addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", function()
    local ok, speed = pcall(GetUnitSpeed, "player")
    -- Hidden mid-fight (after a /reload), and comparing it would error.
    if ok and issecretvalue and issecretvalue(speed) then ok = false end
    swing.ResetMoving(ok and type(speed) == "number" and speed > 0 or false)
    -- A loading screen can swallow STOP_AUTOREPEAT_SPELL, so ask the client.
    player.autoShotOn = ClientAutoOn()
end)

-- The reload can run out a little before the shot is reported. In combat the
-- bar stays full for this long so it doesn't blink at every shot.
local SHOT_GRACE = 0.25

-- Whether the ranged bar stays full after its reload ran out: a shot is still
-- coming while Auto Shot is on (or only flickered off), and briefly after the
-- reload's end in combat.
function swing.RangedFull(now)
    local st = swing.state.ranged
    if st.dur <= 0 or st.start <= 0 or now < st.start + st.dur then return false end
    -- Turned off by the game for a reason (facing, range): nothing to hold.
    -- Unless it came straight back on: a failed press can switch it off and
    -- on in one frame while the shot winding up still fires.
    local reArmed = player.pendingOn and player.pendingOn - player.autoOffAt < AUTO_FLICKER
    if player.autoShotOn or reArmed
        or (now - player.autoOffAt < AUTO_FLICKER and st.blockedAt ~= player.autoOffAt) then
        return true
    end
    if not player.inCombat then return false end
    if player.autoShotOn == nil then return true end
    -- Switched off: a shot only still comes if that was past the move line.
    local due = st.start + st.dur
    return now - due < SHOT_GRACE and player.autoOffAt >= due - MoveWindow()
end

P.AUTO_FLICKER, P.AUTO_RETRY = AUTO_FLICKER, AUTO_RETRY

