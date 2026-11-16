local _, addon_data = ...

local swing = {}
addon_data.swing = swing

-- mob is the enemy swing bar; power and health are plain status bars.
swing.SLOTS = { "mh", "oh", "ranged", "mob", "power", "health" }

swing.state = {
    mh     = { start = 0, dur = 0, active = false },
    oh     = { start = 0, dur = 0, active = false },
    ranged = { start = 0, dur = 0, active = false },
    mob    = { start = 0, dur = 0, active = false },
    power  = { start = 0, dur = 0, active = false },
    health = { start = 0, dur = 0, active = false },
}

-- Player state shared by the Swing*.lua files. Each field is only written by
-- one file: moving/moveStopAt in SwingWindup, the combat and Auto Shot ones
-- in SwingAutoShot.
swing.player = {}

-- Shared helpers, each set by the file that defines it.
swing.P = {}

-- A colour from the settings, or fallback when it is not one: three numbers
-- and an optional alpha. A value pasted from another player or edited by hand
-- in the saved file would otherwise break drawing (c[1] on a number).
function swing.Col(c, fallback)
    if type(c) == "table" and type(c[1]) == "number" and type(c[2]) == "number"
        and type(c[3]) == "number" and (c[4] == nil or type(c[4]) == "number") then
        return c
    end
    return fallback
end

-- PLAYER_SWING types on Forever: 0 = main hand, 2 = ranged (already hasted).
-- 1 should be the off hand but I haven't seen it yet.
local SLOT_BY_TYPE = { [0] = "mh", [1] = "oh", [2] = "ranged" }

local function SlotForType(t)
    -- Can be hidden in dungeons and raids, and then can't be compared.
    if issecretvalue and issecretvalue(t) then return nil end
    local E = Enum and Enum.PlayerSwingType
    if E then
        if t == E.MainHand then return "mh" end
        if t == E.OffHand  then return "oh" end
        if t == E.Ranged   then return "ranged" end
    end
    return SLOT_BY_TYPE[t]
end

-- Cached because C_Spell.GetSpellInfo builds a new table every call. Names
-- that haven't loaded yet aren't cached.
local SpellName
do
    local names = {}
    function SpellName(spellID)
        if issecretvalue and issecretvalue(spellID) then return "?" end
        local n = names[spellID]
        if n then return n end
        if C_Spell and C_Spell.GetSpellInfo then
            local info = C_Spell.GetSpellInfo(spellID)
            if info and info.name then
                names[spellID] = info.name
                return info.name
            end
        end
        return tostring(spellID)
    end
end
swing.SpellName = SpellName

-- We only learn the reload from a shot, so it's saved between sessions: per
-- bow, the slowest one seen (so never a hasted one), plus "any" as a fallback.
local RANGED_SLOT = 18
local sessionReload, lastBowKey = {}, nil

-- The equipped bow's item ID, or "any". Cached until gear changes.
local bowKey
local function BowKey()
    if bowKey == nil then
        local id = GetInventoryItemID and GetInventoryItemID("player", RANGED_SLOT)
        bowKey = id or "any"
    end
    return bowKey
end
local function ForgetBow() bowKey = nil end
addon_data.core.RegisterEvent("PLAYER_EQUIPMENT_CHANGED", ForgetBow)
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", ForgetBow)

local function NoteReload(dur)
    local k = BowKey()
    if not sessionReload[k] or dur > sessionReload[k] then sessionReload[k] = dur end
    lastBowKey = k
end

-- Best guess at the reload before the first shot. The live speed comes
-- first since it's exact out of combat (at login it's just your bow and its
-- haste). In combat on Forever it's hidden, so a /reload mid-fight falls
-- back to the saved values.
local function SavedReload()
    local live = swing.P.PollLiveReload and swing.P.PollLiveReload(GetTime())
    if live then return live end
    -- UnitAttackSpeed's third value is Forever only. Check for hidden first.
    local ok, _, _, v = pcall(UnitAttackSpeed, "player")
    if ok and type(v) == "number" and not (issecretvalue and issecretvalue(v)) and v > 0.5 and v < 10 then
        return v
    end
    local saved = AppelSwingsForeverDB and AppelSwingsForeverDB.ranged_reload
    if type(saved) ~= "table" then saved = {} end
    return saved[BowKey()] or saved.any
end

addon_data.core.RegisterEvent("PLAYER_LOGOUT", function()
    if not lastBowKey or type(AppelSwingsForeverDB) ~= "table" then return end
    local saved = AppelSwingsForeverDB.ranged_reload
    if type(saved) ~= "table" then
        saved = {}
        AppelSwingsForeverDB.ranged_reload = saved
    end
    for k, d in pairs(sessionReload) do saved[k] = d end
    saved.any = sessionReload[lastBowKey]
end)
addon_data.core.RegisterEvent("PLAYER_LOGOUT", function() swing.PruneMobs() end)

-- The reload restarted without a shot (a melee swing, getting up from Feign
-- Death). The old lap and Quick Shots shift don't carry over.
local function RestartRanged(r, now)
    r.dur = r.dur - (r.wuShift or 0)
    r.wuShift, r.qsNote, r.lapAt, r.lapEnd = nil, nil, nil, nil
    r.lapT0, r.lapP0, r.pressDue, r.lapSolo = nil, nil, nil, nil
    r.lapPace, r.lapUnsure, r.hiddenEnd = nil, nil, nil
    r.blocked, r.lapGuess, r.lapByServer, r.lapByCast, r.pressThroughAt = nil, nil, nil, nil, nil
    if r.dur <= 0 then r.dur = SavedReload() or 0 end
    -- The new reload runs at the haste now, not the last shot's: a buff that
    -- ran out since slows it, a Rapid Fire or Quick Shots up since speeds it.
    if swing.QsUnhaste then swing.QsUnhaste(r) end
    if swing.RfUnhaste then swing.RfUnhaste(r) end
    if r.dur > 0 and swing.QsColdReload then
        local hasted
        r.dur, hasted = swing.QsColdReload(r, r.dur)
        if hasted then r.qsHasted = true end
        r.dur, hasted = swing.RfColdReload(r, r.dur)
        if hasted then r.rfHasted = true end
    end
    if r.dur > 0 then r.start, r.active, r.ping = now, true, swing.Ping() end
end

function swing.OnPlayerSwing(dur, swingType)
    if issecretvalue and issecretvalue(dur) then return end
    if type(dur) ~= "number" or dur <= 0 then return end
    local slot = SlotForType(swingType)
    if not slot then return end
    local now = GetTime()
    local st = swing.state[slot]
    -- Parry haste and the log (Mob.lua).
    swing.OnMhSwing(slot, st, now, dur)
    -- If you stood through the last reload, the move line stays on over the shot.
    st.stoodLast = st.swungAt ~= nil and not st.movedSince
    if slot == "ranged" and swing.LearnShot then swing.LearnShot(st, now) end
    if slot == "ranged" and swing.ShotWhileOff then swing.ShotWhileOff(st, now) end
    st.swungAt = now
    if slot == "ranged" then st.prevDur = st.dur > 0 and st.dur - (st.wuShift or 0) or nil end
    st.start, st.dur, st.active = now, dur, true
    st.waited, st.lapAt, st.lapEnd, st.wuShift, st.qsNote, st.onAt = nil, nil, nil, nil, nil, nil
    st.lapT0, st.lapP0, st.pressDue, st.lapSolo, st.pressThroughAt = nil, nil, nil, nil, nil
    st.lapPace, st.hiddenEnd = nil, nil
    -- The lap's marks go with it, or they stick until the next lap starts.
    st.blocked, st.lapGuess, st.lapByServer, st.lapByCast, st.lapUnsure = nil, nil, nil, nil, nil
    -- The shot is reported about half a ping after it fired, so a move in
    -- that gap belongs to the new reload.
    st.movedSince = slot == "ranged" and swing.MovedJustNow and swing.MovedJustNow(now) or nil
    if slot == "ranged" then
        st.ping = swing.Ping()  -- kept for the whole reload
        if swing.ForgetWindup then swing.ForgetWindup() end
        NoteReload(dur)
        swing.NoteShot(now, dur)
        swing.QuickShotsShot(now)
    end

    -- On Forever every melee swing restarts the ranged reload, and there's no
    -- ranged event for it. ("Melee resets bar" on the Ranged page.)
    local rcfg = swing.bars.ranged and swing.bars.ranged.cfg
    if slot ~= "ranged" and not (rcfg and rcfg.melee_reset == false) then
        local r = swing.state.ranged
        RestartRanged(r, now)
        if r.dur > 0 then r.waited = "melee swing restarted the reload" end
    end
end

-- Feign Death: getting up (moving or jumping) restarts the Auto Shot reload.
-- Starting a cast ends the feign without a restart. The cast itself also
-- restarts both melee swings.
do
    local FEIGN_DEATH = 5384
    local feigning = false
    local function GetUp()
        if not feigning then return end
        feigning = false
        RestartRanged(swing.state.ranged, GetTime())
    end
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, spellID)
        if issecretvalue and issecretvalue(spellID) then return end
        if spellID == FEIGN_DEATH or SpellName(spellID) == SpellName(FEIGN_DEATH) then
            feigning = true
            local now = GetTime()
            for _, s in ipairs({ "mh", "oh" }) do
                local st = swing.state[s]
                if st.active and st.dur > 0 then st.start = now end
            end
        end
    end)
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_START", function() feigning = false end)
    -- An instant (a trap) ends the feign with no cast start. A shot or swing
    -- after it means you're up, so a later move mustn't restart the reload.
    addon_data.core.RegisterEvent("PLAYER_SWING", function() feigning = false end)
    addon_data.core.RegisterEvent("PLAYER_STARTED_MOVING", GetUp)
    if hooksecurefunc and JumpOrAscendStart then hooksecurefunc("JumpOrAscendStart", GetUp) end
end

-- Slice and Dice (+20% attack speed) also speeds up the swing that's already
-- running: the rest of it is divided by 1.2, on both hands. Without this the
-- bar keeps the old speed until the next swing. Recasting while it's up does
-- nothing, so we only rescale once, until a main-hand swing comes back slower
-- than the hasted speed (buff gone).
-- Any other haste ending (Flurry) also looks like SnD ending, so a recast
-- after that rescales twice.
do
    local SND, SND_HASTE, YOUNG = 5171, 1.2, 0.05
    local hastedMh  -- main-hand speed with SnD up
    local function Rescale(slot, now)
        local st = swing.state[slot]
        if not st.active or st.dur <= 0 then return end
        local left = st.start + st.dur - now
        -- A swing that just started already has the new speed.
        if left <= 0 or now - st.start <= YOUNG then return end
        local p = swing.Progress(slot, now)
        if p and p > 0 and p < 1 then st.rbStart, st.rbT, st.rbP = st.start, now, p end
        st.dur = st.dur - left + left / SND_HASTE
    end
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, spellID)
        if issecretvalue and issecretvalue(spellID) then return end
        if hastedMh or not (spellID == SND or SpellName(spellID) == SpellName(SND)) then return end
        local now = GetTime()
        hastedMh = swing.state.mh.dur > 0 and swing.state.mh.dur / SND_HASTE or 0
        Rescale("mh", now)
        Rescale("oh", now)
    end)
    addon_data.core.RegisterEvent("PLAYER_SWING", function(dur, swingType)
        if not hastedMh or (issecretvalue and (issecretvalue(dur) or issecretvalue(swingType))) then return end
        if SlotForType(swingType) == "mh" and type(dur) == "number" and dur > hastedMh * 1.02 then
            hastedMh = nil
        end
    end)
    addon_data.core.RegisterEvent("PLAYER_DEAD", function() hastedMh = nil end)
end

-- Seconds a due melee swing may keep the bar full.
local OVERDUE_HOLD = 5
-- Whether the target is in melee reach: the game's swing range check, then
-- its last range event (PLAYER_SWING_RANGE_UPDATE, once EnableRangeCheck is
-- on) while fresh, then the range bands.
do
    local function EnableChecks()
        local E = Enum and Enum.PlayerSwingType
        if E and C_SwingTimer and C_SwingTimer.EnableRangeCheck then
            pcall(C_SwingTimer.EnableRangeCheck, E.MainHand, true)
            pcall(C_SwingTimer.EnableRangeCheck, E.Ranged, true)
        end
    end
    local function AskRange()
        swing.mhInRange = nil
        -- A new target's reach counts straight away.
        swing.reachGen = (swing.reachGen or 0) + 1
        EnableChecks()
    end
    addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", AskRange)
    addon_data.core.RegisterEvent("PLAYER_TARGET_CHANGED", AskRange)
    -- The check is shared, and Blizzard's own swing timer bars switch it off
    -- when one of their settings changes, which stops the range events.
    -- Switched straight back on. Our own "on" calls pass through untouched.
    if hooksecurefunc and C_SwingTimer and C_SwingTimer.EnableRangeCheck then
        hooksecurefunc(C_SwingTimer, "EnableRangeCheck", function(_, on)
            if on then return end
            EnableChecks()
        end)
    end
    addon_data.core.RegisterEvent("PLAYER_SWING_RANGE_UPDATE", function(swingType, inRange, checks)
        local E = Enum and Enum.PlayerSwingType
        if not E or (issecretvalue and (issecretvalue(swingType) or issecretvalue(inRange)
            or issecretvalue(checks))) or swingType ~= E.MainHand then return end
        -- No check possible (no target or weapon) means unknown, not out of reach.
        if checks == false then swing.mhInRange = nil else swing.mhInRange = inRange == true end
        swing.mhRangeAt = GetTime()
    end)
end
-- True only when the game says the target is outside Auto Shot's reach (dead
-- zone or too far). nil when it doesn't know or won't say. Asked fresh each
-- time rather than cached, since the shared range check can get turned off.
function swing.RangedOut()
    local E = Enum and Enum.PlayerSwingType
    if not (E and E.Ranged and C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange) then return nil end
    local ok, r = pcall(C_SwingTimer.IsTargetWithinSwingRange, E.Ranged)
    if not ok or (issecretvalue and issecretvalue(r)) then return nil end
    if r == false or r == 0 then return true end
    if r == true or r == 1 then return false end
end

-- The game's direct answer first. The last range event only fills in when
-- there's none, and only while fresh: if the shared check gets switched
-- off, no more events come and the last one goes stale.
local RANGE_EVENT_FRESH = 0.3
local function InMeleeReach()
    if C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange and Enum and Enum.PlayerSwingType then
        local ok, r = pcall(C_SwingTimer.IsTargetWithinSwingRange, Enum.PlayerSwingType.MainHand)
        if ok and (r == true or r == false) then return r end
    end
    if swing.mhInRange ~= nil and GetTime() - (swing.mhRangeAt or 0) < RANGE_EVENT_FRESH then
        return swing.mhInRange
    end
    local b = addon_data.bands
    if b and b.InMelee then
        local ok, r = pcall(b.InMelee)
        return ok and r == true
    end
    return false
end
-- 0 at swing start, 1 when due, nil when nothing is running. A finished swing
-- clears instead of staying full, like the game's castbar.
function swing.Progress(slot, now)
    local st = swing.state[slot]
    if not st.active or st.dur <= 0 then return nil end
    now = now or GetTime()
    local p = (now - st.start) / st.dur
    -- If the end moved mid-reload (Quick Shots, SnD), carry on from where the
    -- fill was at the pace that reaches the new end, instead of stepping back.
    if st.rbStart == st.start and st.rbT and now >= st.rbT then
        local left = st.start + st.dur - st.rbT
        p = left > 0 and st.rbP + (1 - st.rbP) * (now - st.rbT) / left or 1
    end
    if p < 0 then return 0 end
    if p >= 1 then
        -- In combat, a melee swing that's due but held up (e.g. stunned) stays
        -- full while the target is in reach, since emptying would look like a
        -- swing. Out of reach it empties as normal.
        if slot ~= "ranged" and now - st.start - st.dur < OVERDUE_HOLD
            and UnitAffectingCombat and UnitAffectingCombat("player") and InMeleeReach() then
            return 1
        end
        st.active = false
        return nil
    end
    return p
end

addon_data.core.RegisterEvent("PLAYER_SWING", swing.OnPlayerSwing)

-- Swapping weapons restarts the swing, at a speed we can't read in combat.
-- Like WeaponSwingTimer, estimate it from the new weapon's tooltip speed and
-- the haste of the last swing; the next real swing corrects it. Only running
-- bars restart, and either melee hand restarts both. With no estimate the
-- bar just goes idle.
local SLOT_FOR_INV = { [16] = "mh", [17] = "oh", [RANGED_SLOT] = "ranged" }
local RESTARTS = { mh = { "mh", "oh" }, oh = { "mh", "oh" }, ranged = { "ranged" } }
local heldSpeed = {}

local function NoteHeld(inv)
    heldSpeed[inv] = swing.WeaponSpeed and swing.WeaponSpeed(inv) or nil
end
local function NoteAllHeld()
    for inv in pairs(SLOT_FOR_INV) do NoteHeld(inv) end
end
-- Item data may not be loaded at login, so try again on entering combat.
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", NoteAllHeld)
addon_data.core.RegisterEvent("PLAYER_REGEN_DISABLED", NoteAllHeld)

local function Haste(slot, inv)
    local st = swing.state[slot]
    if st.dur > 0 and heldSpeed[inv] then return st.dur / heldSpeed[inv] end
end

addon_data.core.RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function(inv)
    local slot = SLOT_FOR_INV[inv]
    if not slot then return end
    -- Haste is the same for both hands, so the main hand can stand in.
    local ratio = Haste(slot, inv) or (slot == "oh" and Haste("mh", 16)) or nil
    NoteHeld(inv)
    local newDur = ratio and heldSpeed[inv] and heldSpeed[inv] * ratio
    local now = GetTime()
    for _, s in ipairs(RESTARTS[slot]) do
        local st = swing.state[s]
        if st.active then
            -- Not an and/or: a nil estimate has to idle, not keep the old speed.
            local d = st.dur
            if s == slot then d = newDur end
            if d and d > 0 then
                st.start, st.dur, st.wuShift = now, d, nil
            else
                st.active, st.start = false, 0
            end
        end
    end
end)

-- Heroic Strike, Cleave and Maul (and Raptor Strike if ticked) wait for the
-- next main-hand swing. While one is queued, the main-hand fill changes
-- colour. Set when the cast is sent, cleared when the swing lands, the
-- attack fails, or the game stops calling it current.
do
    -- Default: the bar's own colour pushed most of the way to white, so it
    -- works with any fill colour.
    local HOT = 0.75
    function swing.QueueColor(cfg)
        local q = swing.Col(cfg.queue_color)
        if q then return q end
        local c = swing.Col(cfg.color, { 0.20, 0.85, 0.30, 1 })
        return { c[1] + (1 - c[1]) * HOT, c[2] + (1 - c[2]) * HOT,
                 c[3] + (1 - c[3]) * HOT, c[4] or 1 }
    end
    -- Cleave gets its own colour (orange by default) so it's easy to tell
    -- apart from Heroic Strike.
    local CLEAVE = 845
    swing.CLEAVE_COLOR = { 1.00, 0.55, 0.15, 1 }
    function swing.CleaveColor(cfg)
        return swing.Col(cfg.queue_cleave_color, swing.CLEAVE_COLOR)
    end
    -- Matched by name so every rank of Cleave counts.
    function swing.QueuedColor(cfg)
        local id = swing.queuedID
        if id and SpellName(id) == SpellName(CLEAVE) then return swing.CleaveColor(cfg) end
        return swing.QueueColor(cfg)
    end
    local QUEUE_IDS = { 78, CLEAVE, 6807 }  -- Heroic Strike, Cleave, Maul
    -- IsCurrentSpell can lag the send a little.
    local GRACE = 0.2
    local IsCurrent = (C_Spell and C_Spell.IsCurrentSpell) or IsCurrentSpell
    local queueNames
    local queuedAt = 0

    -- By name, so every rank matches. Built once the names have loaded.
    local function IsQueueSpell(spellID)
        if not queueNames then
            local names = {}
            for _, id in ipairs(QUEUE_IDS) do
                local n = SpellName(id)
                if n ~= tostring(id) then names[n] = true end
            end
            if not next(names) then return false end
            queueNames = names
        end
        return queueNames[SpellName(spellID)] == true
    end

    local QueueTick  -- below
    local function SetQueued(id)
        if swing.queuedID == id then return end
        swing.queuedID = id
        queuedAt = GetTime()
        -- Only checked every frame while something is queued.
        if IsCurrent then addon_data.core.tickers.queue = id and QueueTick or nil end
        if swing.RepaintQueued then swing.RepaintQueued() end
    end

    -- Raptor Strike also waits for the next swing, but only counts with a
    -- hunter's "Show queued attack" ticked.
    local RAPTOR = 2973
    local function IsRaptor(spellID)
        local cfg = swing.bars and swing.bars.mh and swing.bars.mh.cfg
        return cfg and cfg.queue_raptor == true and SpellName(spellID) == SpellName(RAPTOR)
    end

    -- A hidden spell ID cannot be tested or compared (it throws), so it is
    -- checked for first, as the other spellcast handlers do.
    local function Plain(v) return v ~= nil and not (issecretvalue and issecretvalue(v)) end
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SENT", function(_, _, _, spellID)
        if Plain(spellID) and (IsQueueSpell(spellID) or IsRaptor(spellID)) then SetQueued(spellID) end
    end)
    local function Failed(_, _, spellID)
        if Plain(spellID) and spellID == swing.queuedID then SetQueued(nil) end
    end
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED", Failed)
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_INTERRUPTED", Failed)
    addon_data.core.RegisterEvent("PLAYER_SWING", function(_, swingType)
        if swing.queuedID and SlotForType(swingType) == "mh" then SetQueued(nil) end
    end)
    -- Without IsCurrentSpell, treat a target change as a cancel.
    if not IsCurrent then
        addon_data.core.RegisterEvent("PLAYER_TARGET_CHANGED", function() SetQueued(nil) end)
    end

    function QueueTick()
        local id = swing.queuedID
        if not (id and IsCurrent) then addon_data.core.tickers.queue = nil return end
        if GetTime() - queuedAt < GRACE then return end
        local ok, cur = pcall(IsCurrent, id)
        if ok and not cur then SetQueued(nil) end
    end
end

-- Auto Shot clip timer: after every shot, how much later than one reload
-- after the previous shot it fired, shown as "+0.00" and coloured at 0.25s
-- and 0.50s. Measured from the previous shot rather than the bar, so a
-- melee hit restarting the reload counts too. Stays up until the next
-- shot and clears when combat ends.
do
    -- Light colours, since the text sits on the green fill.
    swing.CLIP_COLORS = {
        good   = { 0.72, 1.00, 0.72, 1 },
        medium = { 1.00, 0.76, 0.25, 1 },
        bad    = { 1.00, 0.36, 0.30, 1 },
    }
    local lastShotAt, lastShotDur, lastClip = nil, nil, nil
    local previewing = false
    local text
    -- The ranged bar is hidden by "Hide when idle": the timer goes with it.
    local idleHidden = false

    -- Parented to UIParent rather than the ranged bar, so hiding the bar
    -- keeps the clip timer. Still anchored to the bar.
    local function Text()
        if text then return text end
        local holder = CreateFrame("Frame", nil, UIParent)
        holder:SetFrameStrata("HIGH")
        holder:SetSize(1, 1)
        text = holder:CreateFontString(nil, "OVERLAY")
        text:SetJustifyH("CENTER")
        text:Hide()
        return text
    end

    local function Show(delay)
        local cfg = swing.bars.ranged and swing.bars.ranged.cfg
        local fs = Text()
        -- Cancel an end-of-combat fade that's still running.
        local holder = fs:GetParent()
        if swing.StopFade then swing.StopFade(holder) end
        holder:SetAlpha(1)
        holder:SetShown(not idleHidden)
        if not (delay and cfg and cfg.clip_timer) then
            fs:Hide()
            return
        end
        -- Round first so the colour matches the number shown.
        delay = math.floor(delay * 100 + 0.5) / 100
        local C = swing.CLIP_COLORS
        local Col = swing.Col
        local c = (delay >= 0.50 and Col(cfg.clip_bad, C.bad))
            or (delay >= 0.25 and Col(cfg.clip_medium, C.medium))
            or Col(cfg.clip_good, C.good)
        fs:SetText(string.format("+%.2f", delay))
        fs:SetTextColor(c[1], c[2], c[3], c[4] or 1)
        fs:Show()
    end

    function swing.ClipIdleHide(on)
        if on == idleHidden then return end
        idleHidden = on
        Text():GetParent():SetShown(not on)
    end

    function swing.NoteShot(now, dur)
        local clip = 0
        -- Five reloads or more apart is a new fight, not a clip.
        if lastShotAt and now - lastShotAt < lastShotDur * 5 then
            clip = math.max(0, now - lastShotAt - lastShotDur)
        end
        lastShotAt, lastShotDur, lastClip = now, dur, clip
        if not previewing then Show(clip) end
    end

    -- Left and right from the bar's centre. Never moved (nil), it sits 145
    -- to the right, clear of the spam cue's SPAM in the middle; a timer
    -- someone placed keeps its spot. "In the windup" keeps 0 there.
    local CLIP_X_DEFAULT = 145
    function swing.ClipX(cfg)
        if cfg.clip_x ~= nil then return cfg.clip_x end
        return cfg.clip_zone and 0 or CLIP_X_DEFAULT
    end

    -- "In the windup": centred in the part of the bar past the Auto Shot
    -- line. Otherwise the bar's centre.
    local zoneAt
    local function Anchor(cfg)
        local fs = Text()
        fs:ClearAllPoints()
        local x = swing.ClipX(cfg)
        if cfg.clip_zone and zoneAt then
            fs:SetPoint("CENTER", swing.bars.ranged, "LEFT", zoneAt + x, cfg.clip_y or 0)
        else
            fs:SetPoint("CENTER", swing.bars.ranged, "CENTER", x, cfg.clip_y or 0)
        end
    end

    -- Called every frame; only moves the text when the line's spot changes.
    function swing.PlaceClipZone(x)
        if x == zoneAt then return end
        -- Stays put in combat, or it would jump every time haste moved the
        -- line.
        if zoneAt and (x == nil or swing.player.inCombat) then return end
        zoneAt = x
        local cfg = swing.bars.ranged and swing.bars.ranged.cfg
        if cfg and cfg.clip_zone then Anchor(cfg) end
    end

    -- Defaults: size 10, bar centre, the ranged bar's font.
    function swing.StyleClip(cfg)
        local fs = Text()
        swing.SetFontSafe(fs, cfg.clip_font_path or cfg.font_path or STANDARD_TEXT_FONT,
            cfg.clip_size or 10,
            cfg.clip_flags or (cfg.clip_thick and "THICKOUTLINE" or "OUTLINE"))
        Anchor(cfg)
        if not previewing then Show(lastClip) end
    end

    -- While its settings are open, cycle through the three colours.
    local DEMO = { 0.05, 0.35, 0.65 }
    function swing.SetClipPreview(on)
        previewing = on
        if not on then
            addon_data.core.tickers.clippreview = nil
            Show(lastClip)
            return
        end
        local i, wait = 0, 0
        addon_data.core.tickers.clippreview = function(elapsed)
            wait = wait - elapsed
            if wait > 0 then return end
            wait, i = 1, i % #DEMO + 1
            Show(DEMO[i])
        end
    end

    addon_data.core.RegisterEvent("PLAYER_REGEN_ENABLED", function()
        lastShotAt, lastShotDur, lastClip = nil, nil, nil
        -- Fade out with the bars instead of vanishing.
        if not previewing then swing.FadeAway(Text():GetParent()) end
    end)
end

local P = swing.P
P.SpellName, P.InMeleeReach = SpellName, InMeleeReach
P.RANGED_SLOT, P.BowKey, P.SavedReload, P.sessionReload = RANGED_SLOT, BowKey, SavedReload, sessionReload

