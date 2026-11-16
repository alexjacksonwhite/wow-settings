local _, addon_data = ...

-- Parries and the enemy swing bar: parry haste on your main-hand bar, the
-- mob's swing rhythm behind it, the enemy bar's fill, and /asf log.
-- Swing.lua calls swing.OnMhSwing on every swing.
local swing = addon_data.swing
local SpellName = swing.SpellName

-- /asf log prints a line per Auto Shot, plus your parries and how the
-- main-hand bar handled them:
--   white   a parry, what the bar did with it and how it was timed
--   yellow  same, when the bar ignored it or hit the 20% floor; also a swing
--           that came early with no parry seen yet
--   green   the swing after a parry came when the bar said
--   red     it didn't (worth reporting, with the lines above it)
swing.logging = false
local YELLOW, GREEN, RED = "|cffffd100", "|cff40ff40", "|cffff4040"
local function Log(fmt, ...)
    local s = string.format(fmt, ...)
    -- /asf watch runs the log quietly: kept, not printed.
    if not swing.logQuiet then print("|cFF33D94DASF|r " .. s .. "|r") end
    if swing.TraceNote then swing.TraceNote(s) end
end

function swing.ToggleLog()
    swing.logging = not swing.logging
    Log("parry + Auto Shot log %s", swing.logging
        and "ON - bar +/-s per shot (green within 0.1s, yellow 0.25s, red more), stop -> try gaps, bar jumps. /asf log again to stop"
        or "off")
end

local TAG_WINDOW = 0.15
local RIGHT = 0.12  -- after a parry, a swing this close to the bar counts as right
local lastCast, lastCastAt = nil, 0
local parryAt  -- a logged parry waiting for the next swing
local parryIgnored  -- and whether the bar ignored it


-- Only prints for a swing after a parry (the verdict), or one that came
-- early with no parry seen. Normal swings print nothing.
local function LogSwing(slot, now)
    if slot ~= "mh" then return end
    local st = swing.state.mh
    local tag = ""
    if lastCast and now - lastCastAt <= TAG_WINDOW then
        tag = string.format(" (right after %s)", lastCast)
        lastCast = nil
    end
    -- A parry from an earlier fight.
    if parryAt and now - parryAt > st.dur + 1 then parryAt = nil end
    if st.dur > 0 then
        local off = now - (st.start + st.dur)
        local early = st.earlyAt == now
        if parryAt and early then
            Log("%s%.2f  next swing came %.2fs early: %s", YELLOW, now, -off, parryIgnored
                and "the parry the bar ignored probably counted after all"
                or "another parry, not reported by the game yet (no addon can see it in time)")
        elseif parryAt and math.abs(off) <= RIGHT then
            Log("%s%.2f  next swing: bar was RIGHT (%+.2fs)", GREEN, now, off)
        elseif parryAt then
            Log("%s%.2f  next swing: bar was OFF by %+.2fs%s - worth reporting", RED, now, off, tag)
        elseif early then
            Log("%s%.2f  swing came %.2fs early, no parry seen yet (the game reports them late)",
                YELLOW, now, -off)
        end
    end
    parryAt, parryIgnored = nil, nil
end

-- Auto Shot casts come with every shot, not worth tagging.
local AUTO_SHOT = 75

-- Tracked even with the log off: a cast right before a swing (Raptor Strike)
-- explains an early swing, so it isn't mistaken for an unseen parry.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, spellID)
    if issecretvalue and issecretvalue(spellID) then return end
    local name = SpellName(spellID)
    if spellID == AUTO_SHOT or name == SpellName(AUTO_SHOT) then return end
    lastCast, lastCastAt = name, GetTime()
end)

-- Parry haste: UNIT_COMBAT on the player with PARRY means you parried. Same
-- rule as Classic: your next main-hand swing comes 40% of the swing time
-- sooner, but never sooner than 20% after the parry.
-- The catch on Forever is that the message arrives late, anywhere from
-- 0.15 to 1.2s after the parry, depending on the mob's attack animation.
-- Special attacks have no animation, so theirs arrive at once. So we first
-- work out when the parry really happened, best method first:
--   - a special attack (off the mob's rhythm): at the message
--   - on the beat: mobs swing on a steady rhythm, and your health drops
--     exactly when their hits land, so the parry is the mob swing just
--     before the message
--   - this fight's typical delay (median of the last 3)
--   - before the mob has hit you at all: the delay for that kind of mob,
--     or a guess
-- Then: if it landed before your last swing, that swing already got it and
-- it's ignored; otherwise cut 40%, never below 20% after the real parry.
-- A swing that comes early with no cast to explain it had a parry the game
-- hasn't reported yet, so that message is ignored when it shows up (unless
-- the timing clearly puts it after the swing).
local PARRY_CUT, PARRY_FLOOR = 0.40, 0.20
-- Default delay for the 20% floor when nothing better is known.
local LATE_GUESS = 0.47
-- Before the mob's first hit, with nothing known about its kind, parries
-- are judged against your swing using this delay.
local GUESS_CUTOFF = 0.40
-- A parry this close before your swing still counts for the new one.
local TIE = 0.01
-- On the beat a parry has to be this far after your swing to count (health
-- reads a little behind the real hit).
local BEAT_TIE = 0.05
-- A swing message this far off the known rhythm is a special attack.
local SPECIAL_OFF = 0.45
local EARLY, EARLY_WINDOW = 0.25, 1.1
-- An instant physical hit under this share of a normal swing is a bleed tick.
local BLEED_SHARE = 0.6
-- Message delays: the range a health drop is matched over, and how far one
-- swing's delay can stray from the fight's.
local LATE_MIN, LATE_MAX, LATE_SPREAD = 0.15, 1.2, 0.4
local lastHealthAt = 0
swing.prevHealthAt = 0  -- the drop before it
local mob = { lates = {}, hits = {} }

local function Median(t)
    local s = {}
    for i = 1, #t do s[i] = t[i] end
    table.sort(s)
    return s[math.ceil(#s / 2)]
end

-- Only drops count, not heals. If health is hidden in combat we can't
-- compare, so every change counts, except one in the same frame as a heal
-- (potions and HoT ticks would otherwise read as mob swings).
local lastHP, healAt = nil, -1
local function Hidden(v) return issecretvalue ~= nil and issecretvalue(v) end
addon_data.core.RegisterPlayerEvent("UNIT_HEALTH", function()
    local now = GetTime()
    local hp = UnitHealth and UnitHealth("player")
    local drop
    if hp == nil or lastHP == nil or Hidden(hp) or Hidden(lastHP) then
        drop = healAt ~= now
    else
        drop = hp < lastHP
    end
    lastHP = hp
    if drop then swing.prevHealthAt, lastHealthAt = lastHealthAt, now end
end)

-- Saved per character, keyed by "Name (level)": each mob's swing speed as the
-- game reports it (mob_speeds), and its last 10 message delays (mob_delays).
local function KnownPeriods()
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local t = AppelSwingsForeverDB.mob_speeds
    if type(t) ~= "table" then
        t = {}
        AppelSwingsForeverDB.mob_speeds = t
    end
    return t
end
-- Swing speeds learned from the rhythm, for mobs the game never showed us.
-- Only a starting point; the rhythm can still correct it.
local function LearnedPeriods()
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local t = AppelSwingsForeverDB.mob_learned
    if type(t) ~= "table" then
        t = {}
        AppelSwingsForeverDB.mob_learned = t
    end
    return t
end
-- create: make the list if it doesn't exist yet.
local function KindDelays(key, create)
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local all = AppelSwingsForeverDB.mob_delays
    if type(all) ~= "table" then
        all = {}
        AppelSwingsForeverDB.mob_delays = all
    end
    if key and create and type(all[key]) ~= "table" then all[key] = {} end
    return key and type(all[key]) == "table" and all[key] or nil
end

-- Only the most recently met mobs are kept, so saved data doesn't keep
-- growing while levelling.
function swing.NoteSeen(key)
    AppelSwingsForeverDB = AppelSwingsForeverDB or {}
    local db = AppelSwingsForeverDB
    db.mob_seen = type(db.mob_seen) == "table" and db.mob_seen or {}
    db.mob_order = (tonumber(db.mob_order) or 0) + 1
    db.mob_seen[key] = db.mob_order
end
function swing.PruneMobs()
    local MOB_KEEP = 300
    local db = AppelSwingsForeverDB
    if type(db) ~= "table" then return end
    local seen = type(db.mob_seen) == "table" and db.mob_seen or {}
    local keys, have = {}, {}
    -- mob_seen too: a mob met only while its speed was hidden is listed
    -- there alone, and was never pruned.
    for _, name in ipairs({ "mob_speeds", "mob_learned", "mob_delays", "mob_seen" }) do
        if type(db[name]) == "table" then
            for k in pairs(db[name]) do
                if not have[k] then have[k] = true; keys[#keys + 1] = k end
            end
        end
    end
    if #keys <= MOB_KEEP then return end
    -- Oldest first. Entries from before this was tracked count as oldest.
    table.sort(keys, function(a, b) return (seen[a] or 0) < (seen[b] or 0) end)
    for i = 1, #keys - MOB_KEEP do
        local k = keys[i]
        for _, name in ipairs({ "mob_speeds", "mob_learned", "mob_delays", "mob_seen", "mob_dual" }) do
            if type(db[name]) == "table" then db[name][k] = nil end
        end
    end
end
-- A mob kind's quick delay: the second quickest once there are 4, so one odd
-- reading can't set it.
local function QuickDelay(t)
    if not t or #t == 0 then return nil end
    local s = {}
    for i = 1, #t do s[i] = t[i] end
    table.sort(s)
    return s[#s >= 4 and 2 or 1]
end

-- "Name (level)" for an attackable target, or nil (also if anything's hidden).
local function TargetKey()
    local ok, key = pcall(function()
        if not (UnitExists("target") and UnitCanAttack("player", "target")) then return nil end
        local name, lvl = UnitName("target"), UnitLevel("target")
        if not name then return nil end
        -- A hidden name or level can't be used as a key.
        if issecretvalue and (issecretvalue(name) or issecretvalue(lvl)) then return nil end
        return string.format("%s (%s)", name, lvl and lvl > 0 and lvl or "??")
    end)
    if ok and issecretvalue and issecretvalue(key) then return nil end
    return ok and key or nil
end
-- The target's melee speed from the game. Hidden in combat, readable before
-- the pull.
local function TargetSpeed()
    local ok, s = pcall(function()
        local mh = UnitAttackSpeed and UnitAttackSpeed("target")
        if mh == nil or (issecretvalue and issecretvalue(mh)) then return nil end
        if mh >= 0.5 and mh <= 6 then return mh end
    end)
    return ok and s or nil
end

-- Against players none of the rhythm stuff is used: they move, dual wield,
-- swap weapons and gain haste, so a rhythm or saved speed would mislead and
-- could wrongly cut your bar. Parries just use the fight's measured delay.
local function TargetIsPlayer()
    local ok, p = pcall(UnitIsPlayer, "target")
    return ok and p == true
end

-- Whether your target is attacking you. false if it's on someone else (so
-- the hits on you are another mob's), nil if unknown.
local function OnMeNow()
    if not (UnitExists("target") and UnitCanAttack("player", "target")) then return nil end
    if not UnitExists("targettarget") then return false end
    local v = UnitIsUnit("targettarget", "player")
    if issecretvalue and issecretvalue(v) then return nil end
    return v == true
end
function swing.TargetOnMe()
    local ok, r = pcall(OnMeNow)
    if ok then return r end
end

-- How many enemies besides your target are attacking you, from nameplates
-- (0 if they're turned off; there's no other way to tell). Hits on you
-- don't say who did them, so with a second mob on you they no longer
-- belong to your target's rhythm.
local CROWD_EVERY = 0.2
local crowdAt, crowd = -1, 0
-- Just the nameplates currently shown: unit -> its target token.
local plates = {}
addon_data.core.RegisterEvent("NAME_PLATE_UNIT_ADDED", function(u)
    if type(u) == "string" and not (issecretvalue and issecretvalue(u)) then plates[u] = u .. "target" end
end)
addon_data.core.RegisterEvent("NAME_PLATE_UNIT_REMOVED", function(u)
    if type(u) == "string" and not (issecretvalue and issecretvalue(u)) then plates[u] = nil end
end)
-- Plates already up after a loading screen never sent ADDED.
addon_data.core.RegisterEvent("PLAYER_ENTERING_WORLD", function()
    wipe(plates)
    for i = 1, 40 do
        local u = "nameplate" .. i
        if UnitExists(u) then plates[u] = u .. "target" end
    end
end)
-- Called in a pcall: a hidden answer errors and counts as no.
local function OnMe(u, ut)
    if not UnitExists(u) or UnitIsUnit(u, "target") or not UnitCanAttack("player", u)
        or UnitIsDead(u) then return false end
    local v = UnitIsUnit(ut, "player")
    return not (issecretvalue and issecretvalue(v)) and v == true
end
function swing.OthersOnMe(now)
    if now - crowdAt < CROWD_EVERY then return crowd end
    crowdAt = now
    local n = 0
    for u, ut in pairs(plates) do
        local ok, on = pcall(OnMe, u, ut)
        if ok and on == true then n = n + 1 end
    end
    crowd = n
    return n
end

-- A new fight or a different kind of mob: start its rhythm over. A speed from
-- the game (or saved for that kind) is used as is; a learned one is a
-- starting point. Only the game's own figure is saved.
local function ForgetMob()
    local key = TargetKey()
    -- Names can be hidden at the pull in instances. The target from before
    -- is still the same one, so keep its kind and speed.
    if not key and mob.key and UnitExists("target") then
        local speed = not mob.player and (mob.game or KnownPeriods()[mob.key]) or nil
        local learned = not mob.player and not speed and LearnedPeriods()[mob.key] or nil
        mob = { lates = {}, hits = {}, key = mob.key, player = mob.player,
                game = speed, period = speed or learned or nil }
        return
    end
    local player = key and TargetIsPlayer()
    local game = key and not player and TargetSpeed()
    if game then KnownPeriods()[key] = game end
    if key and not player then
        swing.NoteSeen(key)
    end
    local speed, learned
    if key and not player then
        speed = game or KnownPeriods()[key]
        learned = not speed and LearnedPeriods()[key]
    end
    mob = { lates = {}, hits = {}, key = key, player = player or nil,
            game = speed, period = speed or learned or nil }
end
addon_data.core.RegisterEvent("PLAYER_REGEN_DISABLED", ForgetMob)
-- Losing your target or tabbing back to the same kind of mob keeps the
-- rhythm; only a different kind starts over.
addon_data.core.RegisterEvent("PLAYER_TARGET_CHANGED", function()
    local key = TargetKey()
    if not key or key == mob.key then return end
    ForgetMob()
end)
-- Forget where the mob is in its rhythm, but keep its speed and delays.
local function LoseBeat()
    mob.hits, mob.phase, mob.tick, mob.streak, mob.outlier = {}, nil, nil, 0, nil
    mob.offCount, mob.lastNormalAt, mob.lastSpecialAt = 0, nil, nil
end
-- When the target dies its rhythm ends straight away.
local function TargetDead() return UnitExists("target") and UnitIsDead("target") end
-- Only runs while there's a rhythm to track.
local function DeathTick()
    -- Out of combat nothing more can die mid-rhythm; the next pull starts a
    -- fresh one (ForgetMob). It ran every frame until then.
    if not mob.tick or not swing.player.inCombat then addon_data.core.tickers.mobDeath = nil return end
    local ok, dead = pcall(TargetDead)
    if ok and dead == true then
        LoseBeat()
        mob.lastMsgAt = nil
        -- Any slow or enrage died with it.
        mob.slowKnown, mob.slowUntil, mob.anchorAt, mob.free = nil, nil, nil, nil
        if mob.game then mob.period = mob.game end
    end
end
-- The mob parried you, so its next swing comes early and off the beat.
local targetFrame = CreateFrame("Frame")
if targetFrame.RegisterUnitEvent then targetFrame:RegisterUnitEvent("UNIT_COMBAT", "target") end
targetFrame:SetScript("OnEvent", function(_, _, _, action)
    if not (issecretvalue and issecretvalue(action)) and action == "PARRY" then LoseBeat() end
end)

-- The rhythm: the mob's hits since it last broke, each numbered by swings
-- since the first (a miss skips a number), with a straight line fitted
-- through them: phase + n * period. Single hits are about 0.1s off either
-- way, and the fit averages that out.
-- A known speed is used as is while the mob swings at it. A slow or enrage
-- changes it in combat (where the game hides it); then mob.free is set and
-- the hits learn the new speed until it's back to normal. mob.slowKnown is
-- a slow you applied yourself, read from the spell's text.
function swing.FixedSpeed() return mob.slowKnown or (not mob.free and mob.game) or nil end

local function FitBeat()
    local hits = mob.hits
    if #hits == 1 then mob.phase, mob.lastN = hits[1], 0 return end
    -- With a known speed, hits only place the rhythm. Otherwise start from
    -- the shortest gap, since misses only ever make gaps longer.
    local fixed = swing.FixedSpeed()
    local p = fixed or mob.period
    if not fixed then
        for i = 2, #hits do
            local g = hits[i] - hits[i - 1]
            if g >= 0.8 and g <= 4 and (not p or g < p * 0.75) then p = g end
        end
    end
    if not p then return end
    local n, sn, st, snn, snt = 0, 0, 0, 0, 0
    for i = 1, #hits do
        if i > 1 then n = n + math.max(1, math.floor((hits[i] - hits[i - 1]) / p + 0.5)) end
        sn, st, snn, snt = sn + n, st + hits[i], snn + n * n, snt + n * hits[i]
    end
    local c = #hits
    if fixed then
        mob.period, mob.phase, mob.lastN = p, (st - p * sn) / c, n
        return
    end
    local d = c * snn - sn * sn
    if d <= 0 then return end
    mob.period = (c * snt - sn * st) / d
    mob.phase = (st - mob.period * sn) / c
    mob.lastN = n
    -- Back to its normal speed (the slow wore off): fixed again.
    if mob.free and c >= 3 and math.abs(mob.period - mob.game) <= mob.game * 0.03 then
        mob.free = nil
        FitBeat()
    end
end

-- How far a real hit time is off the rhythm, or nil without one.
local function BeatOff(real)
    if not (mob.period and mob.phase) then return nil end
    local k = math.floor((real - mob.phase) / mob.period + 0.5)
    return real - (mob.phase + k * mob.period)
end

-- A mob hit message. Its health drop places it on the rhythm, and the gap
-- to the message is this swing's delay. Returns the delay, or nil.
local function NoteMobHit(now)
    local h = now - lastHealthAt
    if h < LATE_MIN or h > LATE_MAX then return nil end
    local real = now - h
    -- The hit landed before a speed change but its message came after; the
    -- change already accounted for that swing, so only keep the delay.
    local stale = mob.anchorAt and real < mob.anchorAt
    if stale then
        mob.lates[#mob.lates + 1] = h
        if #mob.lates > 3 then table.remove(mob.lates, 1) end
        mob.late = Median(mob.lates)
        return h
    end
    mob.anchorAt = nil
    mob.beatOff = BeatOff(real)
    if not mob.beatOff then mob.streak = 0 end
    if mob.beatOff then
        -- Hits in a row on the beat.
        mob.streak = math.abs(mob.beatOff) <= 0.15 and (mob.streak or 0) + 1 or 0
        -- A gap clearly shorter than a learned swing time means some swings
        -- (misses, parries) left no health drop and the speed was read too
        -- long. Start over from the last hit.
        local gap = #mob.hits > 0 and real - mob.hits[#mob.hits]
        local shorter = not swing.FixedSpeed() and gap and gap >= 0.8 and gap < mob.period * 0.75
        if shorter then
            mob.streak, mob.hits, mob.period = 0, { mob.hits[#mob.hits] }, nil
        end
        -- One gap matching the game's own speed is enough to switch back to
        -- it (a slow dropped off).
        local n = #mob.hits
        local cur = swing.FixedSpeed() or mob.period
        local g2 = n >= 1 and real - mob.hits[n]
        if not shorter and cur and mob.game and g2 and math.abs(g2 - mob.game) <= 0.08
            and math.abs(cur - mob.game) > 0.12 then
            mob.hits = { mob.hits[n] }
            mob.free, mob.period, mob.slowKnown, mob.slowUntil = nil, mob.game, nil, nil
            mob.outlier, mob.offCount, mob.streak = nil, 0, 1
            shorter = true  -- skip the rules below
        end
        -- Two gaps in a row, one swing each, agreeing on a different speed:
        -- the mob really swings at that now (slowed before the pull, an
        -- enrage, a slow that missed). One gap alone isn't trusted, since the
        -- first swings can be off while the mob closes in.
        if not shorter and cur and mob.game and n >= 2 then
            local g1 = mob.hits[n] - mob.hits[n - 1]
            -- 0.6x allows a strong enrage; two mobs hitting in turn look like 0.5x.
            local function One(g) return g >= mob.game * 0.6 and g <= mob.game * 1.3 end
            if One(g1) and One(g2) and math.abs(g1 - g2) <= 0.1 and math.abs((g1 + g2) / 2 - cur) > 0.12 then
                mob.hits = { mob.hits[n - 1], mob.hits[n] }
                mob.free, mob.period, mob.slowKnown, mob.slowUntil = true, (g1 + g2) / 2, nil, nil
                mob.outlier, mob.offCount, mob.streak = nil, 0, 2
                shorter = true
            end
        end
        -- Off the beat: set it aside once. Two that agree on a new beat at the
        -- same speed (another mob took over, or this one was held up) move
        -- the rhythm there. Three that fit nothing start over, keeping a
        -- known speed and relearning a learned one.
        if not shorter and #mob.hits >= (mob.game and 2 or 3) and math.abs(mob.beatOff) > 0.25 then
            local o = mob.outlier
            local g = o and real - o
            if g and math.abs(g - mob.period * math.max(1, math.floor(g / mob.period + 0.5))) < 0.15 then
                mob.hits, mob.outlier, mob.streak, mob.offCount = { o }, nil, 0, 0
            elseif g and mob.game and g >= mob.game * 0.6 and g <= mob.game * 1.3 then
                -- One swing apart at a different speed than the game said:
                -- slowed or enraged. Learn it from here.
                mob.hits, mob.outlier, mob.streak, mob.offCount = { o }, nil, 0, 0
                mob.free, mob.period, mob.slowKnown, mob.slowUntil = true, g, nil, nil
            else
                mob.outlier = real
                mob.offCount = (mob.offCount or 0) + 1
                if mob.offCount < 3 then return h end
                mob.hits, mob.outlier, mob.offCount, mob.streak = {}, nil, 0, 0
                mob.slowKnown, mob.slowUntil = nil, nil
                if mob.game then mob.free, mob.period = nil, mob.game else mob.period = nil end
            end
        else
            mob.outlier, mob.offCount = nil, 0
        end
    end
    mob.lates[#mob.lates + 1] = h
    if #mob.lates > 3 then table.remove(mob.lates, 1) end
    mob.late = Median(mob.lates)
    local kind = mob.key and not mob.player and KindDelays(mob.key, true)
    if kind then
        kind[#kind + 1] = h
        if #kind > 10 then table.remove(kind, 1) end
    end
    mob.hits[#mob.hits + 1] = real
    if #mob.hits > 12 then table.remove(mob.hits, 1) end
    FitBeat()
    mob.tick = mob.phase and mob.phase + mob.lastN * (mob.period or 0) or real
    -- Three hits in a row on a learned speed: save it.
    if mob.key and not mob.player and not mob.game and mob.period and (mob.streak or 0) >= 3 then
        LearnedPeriods()[mob.key] = mob.period
    end
    return h
end

-- When the mob really swung, for a parry message arriving now. nil if the
-- rhythm can't tell.
local function OnTheBeat(now, late)
    if mob.player or not mob.key then return nil end
    if not (mob.tick and mob.period) then return nil end
    -- A mob's first swings can be off rhythm while it closes in, so a second
    -- hit has to land on the beat first, even with a known speed.
    if (mob.streak or 0) < (swing.FixedSpeed() and 1 or 2) then return nil end
    local k = math.floor((now - late - mob.tick) / mob.period + 0.5)
    if k < 1 or k > 4 then return nil end
    local t = mob.tick + k * mob.period
    local d = now - t
    if d < LATE_MIN or d > LATE_MAX or math.abs(d - late) > LATE_SPREAD then return nil end
    return t
end

-- Your own attack-speed slows (Thunder Clap and the like). The mob's speed is
-- hidden in combat, but your cast is seen right away. The amount and
-- duration come from the spell's text, so every rank works without a list.
-- Cached per spell; false means not a slow. Text that hasn't loaded yet is
-- tried again on the next cast.
swing.slowText = {}
function swing.AttackSlow(spellID)
    local known = swing.slowText[spellID]
    if known ~= nil then return known and known[1], known and known[2] end
    local ok, desc = pcall(function()
        return C_Spell and C_Spell.GetSpellDescription and C_Spell.GetSpellDescription(spellID)
            or GetSpellDescription and GetSpellDescription(spellID)
    end)
    if not ok or type(desc) ~= "string" or desc == "" then return nil end
    local text = desc:lower()
    -- Only effects on enemies; a buff on yourself isn't their slow.
    local onThem = text:match("enem") or text:match("target") or text:match("their")
    local pct = onThem and text:match("time between [%a ]-attacks by (%d+)%%")
        or onThem and (text:match("reduc") or text:match("slow")) and text:match("attack speed[%a ]- by (%d+)%%")
    local dur = text:match("for (%d+%.?%d*) sec")
    pct, dur = tonumber(pct), tonumber(dur)
    swing.slowText[spellID] = (pct and dur and pct > 0 and pct < 100) and { pct / 100, dur } or false
    return swing.slowText[spellID] and pct / 100, dur
end
-- A speed change rescales the swing that's already running, like the game
-- does: half done stays half done. The rhythm restarts from where that swing
-- began at the new speed. Hits that landed before now (messages still on
-- the way) aren't used for it.
function swing.RescaleMob(period)
    local now = GetTime()
    if mob.tick and mob.period then
        local f = ((now - mob.tick) / mob.period) % 1
        local t = now - f * period
        mob.hits, mob.phase, mob.lastN, mob.tick = { t }, t, 0, t
    end
    mob.period, mob.anchorAt, mob.outlier, mob.offCount = period, now, nil, 0
    if mob.tick then addon_data.core.tickers.mobDeath = DeathTick end
end
local SlowTick  -- below
-- If the slow missed, hits that disagree undo it.
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, spellID)
    if not (mob.game and mob.tick) then return end
    -- A hidden spell ID cannot be a table key (AttackSlow caches by it).
    if spellID == nil or (issecretvalue and issecretvalue(spellID)) then return end
    local slow, dur = swing.AttackSlow(spellID)
    if not slow then return end
    mob.slowKnown, mob.slowUntil, mob.free = mob.game * (1 + slow), GetTime() + dur, nil
    addon_data.core.tickers.mobSlow = SlowTick
    swing.RescaleMob(mob.slowKnown)
    mob.streak = math.max(mob.streak or 0, 1)
end)
-- The slow wore off: back to normal speed. Only runs while a slow is active.
function SlowTick()
    if not mob.slowUntil then addon_data.core.tickers.mobSlow = nil return end
    if GetTime() <= mob.slowUntil then return end
    addon_data.core.tickers.mobSlow = nil
    mob.slowKnown, mob.slowUntil = nil, nil
    if mob.game and not mob.free then swing.RescaleMob(mob.game) end
end

-- Enemy swing bar: fills towards the mob's next swing, timed to when its hit
-- really lands (your health drops), not the animation or numbers that come
-- later. Every mob swing sends some message (hit, miss, dodge, parry,
-- block). If the next one is PAUSE_SLACK overdue, the mob has stopped
-- (fleeing, stunned, moving) and the bar pauses until it swings again.
local PAUSE_SLACK = 0.5
local function MobPaused(now)
    return mob.period and mob.lastMsgAt and now - mob.lastMsgAt > mob.period + PAUSE_SLACK
end

-- Read-only view of what we know about the target, for testing.
function swing.MobInfo() return mob end

-- 0..1 towards the next swing plus "ok" or "learning"; nil and "paused"; or
-- nil with no rhythm yet.
function swing.MobProgress(now)
    local p, t = mob.period, mob.tick
    if not (p and t) then return nil end
    if MobPaused(now) then return nil, "paused" end
    local nextAt = t + (math.floor((now - t) / p) + 1) * p
    local sure = (mob.streak or 0) >= (swing.FixedSpeed() and 1 or 2)
    return 1 - (nextAt - now) / p, sure and "ok" or "learning"
end

-- The enemy bar is a normal swing bar (slot "mob"); UpdateBars sets its
-- state from here every frame. Returns the text that goes after its label:
-- "learning" until the rhythm is trusted, "not on you" when your target is
-- attacking someone else (no fill then), "several on you" when another
-- enemy is on you too (the rhythm keeps going, dimmed).
function swing.SyncMob(now)
    local st = swing.state.mob
    local frac, state = swing.MobProgress(now)
    if swing.TargetOnMe() == false then
        frac, state = nil, "not on you"
    elseif swing.OthersOnMe(now) > 0 then
        state = "several on you"
    end
    if frac and mob.period then
        st.active, st.dur, st.start = true, mob.period, now - frac * mob.period
    else
        st.active = false
    end
    return state ~= "ok" and state ~= "paused" and state or nil
end

-- Only shown for a live, attackable NPC target. Players don't have a usable
-- rhythm, and an empty bar is just clutter.
local function LiveNpc()
    return UnitExists("target") and UnitCanAttack("player", "target") and not UnitIsDead("target")
        and not UnitIsPlayer("target")
end
function swing.LiveNpcTarget()
    local ok, live = pcall(LiveNpc)
    return ok and live == true
end

-- /asf mob: shortcut for "Show this bar" on its page.
function swing.ToggleMobBar()
    local config = addon_data.config
    local cfg = config.DB().bars.mob
    cfg.hidden = not cfg.hidden
    config.ApplySettings()
    if config.RefreshPanel then config.RefreshPanel() end
    Log("enemy swing bar %s", cfg.hidden and "off"
        or "on: shows while you target an enemy (works on NPCs only, not players). Options: /asf, Enemy swing")
end

local MOB_SWING = { WOUND = true, MISS = true, DODGE = true, BLOCK = true, PARRY = true }

-- Whether a gap between messages fits the rhythm: a whole number of swings,
-- give or take a delay's spread.
local function FitsRhythm(gap, p)
    local k = math.max(1, math.floor(gap / p + 0.5))
    return math.abs(gap - k * p) <= SPECIAL_OFF
end

addon_data.core.RegisterPlayerEvent("UNIT_COMBAT", function(_, action, _, amount, school)
    if issecretvalue and issecretvalue(action) then return end
    local now = GetTime()
    -- A heal: its health change wasn't a hit. UNIT_HEALTH can come before or
    -- after this in the same frame.
    if action == "HEAL" then
        healAt = now
        if lastHealthAt == now then lastHealthAt, swing.prevHealthAt = swing.prevHealthAt, 0 end
        return
    end
    -- The damage amount, when it's readable.
    if type(amount) ~= "number" or (issecretvalue and issecretvalue(amount)) then amount = nil end
    local swingMsg = MOB_SWING[action]
    -- Melee swings are physical (school 1). Spells and DoT ticks aren't swings.
    if swingMsg and action == "WOUND" and type(school) == "number"
        and not (issecretvalue and issecretvalue(school)) and school ~= 0 and school ~= 1 then
        swingMsg = false
        -- Its message is instant, so the health drop just before it was this
        -- tick. Give it back so the next swing message times from a real hit.
        if now - lastHealthAt < LATE_MIN then lastHealthAt, swing.prevHealthAt = swing.prevHealthAt, 0 end
    end
    -- Bleed ticks are physical too, but their message is instant (a swing's
    -- comes at least 0.2s after the hit). Spotted by being much smaller than
    -- the mob's swings, or by repeating every 3s.
    if swingMsg and action == "WOUND" and now - lastHealthAt < LATE_MIN then
        local g = swing.lastInstantAt and now - swing.lastInstantAt
        swing.lastInstantAt = now
        local k = g and math.floor(g / 3 + 0.5)
        local small = amount and mob.swingDmg and amount < mob.swingDmg * BLEED_SHARE
        if small or (k and k >= 1 and k <= 3 and math.abs(g - 3 * k) <= 0.2) then
            swingMsg = false
            lastHealthAt, swing.prevHealthAt = swing.prevHealthAt, 0
        end
    end
    -- Your target is on someone else, so these hits are another mob's.
    local offTarget = swingMsg and swing.TargetOnMe() == false
    -- Another enemy is on you too, so these might be its hits. Not used, but
    -- the fight isn't paused either.
    if swingMsg and not offTarget and swing.OthersOnMe(now) > 0 then
        offTarget, mob.lastMsgAt = true, now
    end
    if offTarget then swingMsg = false end
    -- Off a known rhythm means a special attack, not used for the rhythm or
    -- the delays. Never two in a row (except a second message for the same
    -- attack), because some specials reset the mob's swing timer, so the
    -- message after one is treated as a normal swing.
    local special = false
    if swingMsg and mob.game and mob.lastNormalAt and not MobPaused(now) then
        if mob.lastSpecialAt then
            special = now - mob.lastSpecialAt < 0.3
        else
            local gap = now - mob.lastNormalAt
            special = gap < 0.3 or not FitsRhythm(gap, swing.FixedSpeed() or mob.period)
        end
    end
    -- After a pause the next swing restarts the rhythm, unless it still fits
    -- the old one (just a slow message, not a real pause).
    local resumed = swingMsg and not special and MobPaused(now)
    if resumed and mob.lastNormalAt and FitsRhythm(now - mob.lastNormalAt, mob.period) then
        resumed = false
    end
    if resumed then mob.hits, mob.phase, mob.outlier = {}, nil, nil end
    local g = swingMsg and not special and not resumed and mob.lastNormalAt and now - mob.lastNormalAt
    local h = swingMsg and action == "WOUND" and not special and NoteMobHit(now)
    -- Typical swing damage (median of the last 5), used to spot bleed ticks.
    if h and amount then
        local d = mob.dmgs or {}
        mob.dmgs = d
        d[#d + 1] = amount
        if #d > 5 then table.remove(d, 1) end
        mob.swingDmg = Median(d)
    end
    -- Swing messages closer together than a learned speed: we only saw every
    -- other hit (the rest missed or were parried), so the speed is too long.
    -- Split it the fewest times that fit.
    if g and mob.period and not mob.game and g >= 0.8 and g < mob.period * 0.75 then
        local n = math.ceil(mob.period / (g + LATE_SPREAD) - 0.001)
        if n >= 2 and mob.period / n >= 0.8 then
            mob.period, mob.streak = mob.period / n, 0
            FitBeat()
            if mob.phase then mob.tick = mob.phase + mob.lastN * mob.period end
        end
    end
    if resumed then
        if not h then  -- no health drop to place it, so use the delay
            local a = now - (mob.late or LATE_GUESS)
            mob.hits = { a }
            mob.phase, mob.lastN, mob.tick = a, 0, a
        end
        mob.streak = 2
    end
    if swingMsg then mob.lastMsgAt = now end
    -- A special that resets the mob's swing timer starts a new rhythm from
    -- its hit, so keep it as the set-aside hit; the next hit that agrees
    -- moves the rhythm there.
    if special and action == "WOUND" and mob.phase and not mob.lastSpecialAt then
        local hs = now - lastHealthAt
        mob.outlier = (hs >= LATE_MIN and hs <= LATE_MAX) and now - hs or now
    end
    if swingMsg then
        if special then
            mob.lastSpecialAt = now
        else
            mob.lastSpecialAt, mob.lastNormalAt = nil, now
        end
    end
    if mob.tick then addon_data.core.tickers.mobDeath = DeathTick end
    if action ~= "PARRY" then return end

    local st = swing.state.mh
    local left = (st.active and st.dur > 0) and (st.start + st.dur - now) or 0
    -- From another mob, your target's rhythm and kind don't tell us anything.
    local beat = not (special or offTarget) and OnTheBeat(now, mob.late or LATE_GUESS)
    local kind = not (special or beat or mob.late or mob.player or offTarget) and mob.key and KindDelays(mob.key)
    local kindQuick = kind and QuickDelay(kind)
    -- The delay for the 20% floor, and when the parry really happened.
    local late = special and 0 or beat and now - beat or mob.late
        or kindQuick and Median(kind) or LATE_GUESS
    local real = now - ((special or beat or mob.late) and late or kindQuick or GUESS_CUTOFF)
    local exact = special or beat
    local note, notable, beforeSwing
    -- After an early swing: if we know exactly when the parry was, that
    -- says whether it caused the swing. Otherwise assume it did.
    local early = st.earlyAt and now - st.earlyAt <= EARLY_WINDOW
    if early then st.earlyAt = nil end
    if early and not exact then
        note, notable = "ignored: it already sped up your early swing", true
    elseif st.swungAt and real < st.swungAt + (beat and BEAT_TIE or -TIE) then
        note, notable = "ignored: that swing already had it", true
        beforeSwing = true
    elseif left > 0 then
        local cut = left - PARRY_CUT * st.dur
        local newLeft = math.min(left, math.max(cut, PARRY_FLOOR * st.dur - late, 0))
        st.start = st.start - (left - newLeft)
        notable = newLeft > cut + 0.001  -- anything but the plain 40%
        note = not notable and string.format("swing 40%% sooner, %.2fs left", newLeft)
            or newLeft > 0 and string.format("held at the 20%% floor, %.2fs left", newLeft)
            or "swings now"
    else
        note = "no swing running"
    end
    if swing.logging then
        -- A special or the rhythm place it exactly; a delay or a guess only
        -- roughly.
        local d = st.swungAt and real - st.swungAt
        local when = not d and "before any swing"
            or d >= 0 and string.format("%.2fs after your swing", d)
            or string.format("%.2fs before your swing", -d)
        Log("%s%.2f  PARRY %s: %s  [placed by %s]",
            notable and YELLOW or "", now, when, note,
            special and "a special attack" or beat and "the mob's rhythm" or mob.late and "this fight's delay"
                or kindQuick and "its kind's delay" or "a guess")
        -- No verdict if no swing was running, since the parry couldn't move it.
        parryAt = left > 0 and now or nil
        parryIgnored = beforeSwing and not exact
    end
end)

-- /asf log, ranged: one line per Auto Shot with how far off the bar was
-- ("bar +0.05s" means the shot came 0.05s after the bar said), what started
-- it, and why it waited.
local stopAt, moveAt, autoAt = 0, 0, 0
local lastShotAt = 0
-- Spamming !Auto Shot sends START again while it's on, so track the real state.
local autoOn = false
-- Every move with Auto Shot on is logged, to check stop timing against the
-- server's tries.
local SinceShot  -- below
-- From SwingWindup.lua once a move or stop has settled (a stop that flips
-- straight back to moving doesn't count), with when it happened.
function swing.LogMove(moving, at)
    if moving then moveAt = at else stopAt = at end
    if swing.logging and autoOn then
        Log("%.2f  %s, %s", at, moving and "moving" or "stopped", SinceShot())
    end
end
-- Move starts the bar threw away ("cut": a stop came within START_SETTLE;
-- "aimed": during an Aimed Shot cast). The game sends them every frame for
-- a while, so a burst is one line, printed once it's over.
local FLIP_GAP = 0.1
local flips
local function FlushFlips()
    local b = flips
    if not b then return end
    flips = nil
    Log("%.2f  game: %d fake move starts over %.2fs (%d cut by a stop, %d during Aimed Shot), %s",
        b.from, b.cut + b.aimed, b.last - b.from, b.cut, b.aimed, b.since)
end
function swing.LogMoveStart(at, kind)
    if not (swing.logging and autoOn) then return end
    if flips and at - flips.last > FLIP_GAP then FlushFlips() end
    if not flips then flips = { from = at, last = at, cut = 0, aimed = 0, since = SinceShot() } end
    flips.last = at
    flips[kind] = flips[kind] + 1
end
addon_data.core.tickers.logflips = function()
    if flips and GetTime() - flips.last > FLIP_GAP then FlushFlips() end
end
-- Jumping or falling (counts as moving). running: still moving on landing.
function swing.LogAir(up, now, running)
    if up then moveAt = now elseif not running then stopAt = now end
    if swing.logging and autoOn then
        Log("%.2f  %s, %s", now, up and "jumped" or "landed", SinceShot())
    end
end
local gapFor, gapFail = 0, nil  -- LogGap, below
addon_data.core.RegisterEvent("START_AUTOREPEAT_SPELL", function()
    if not autoOn then autoAt = GetTime() end
    autoOn = true
    if swing.logging then Log("%.2f  Auto Shot on", GetTime()) end
end)
addon_data.core.RegisterEvent("STOP_AUTOREPEAT_SPELL", function()
    autoOn = false
    gapFail = nil
    if swing.logging then Log("%.2f  Auto Shot off", GetTime()) end
end)

-- How long before the server's first try after a stop you stopped, and
-- whether that try went through. Once per stop. Measures how early a stop
-- has to be for the try to count.
-- A failed one waits for the next shot: only if the retry right after it
-- fires was the stop to blame. Range, facing or Auto Shot going off fail the
-- retry too, or hold the bar, and then it's dropped.
local function PrintGap(gap, ok)
    Log("%s%.2f  stop -> server's try: %.2fs, %s (ping %.0fms)", ok and GREEN or RED, GetTime(),
        gap, ok and "went through" or "failed", swing.Ping() * 1000)
end
-- Only a stop after switching on, close to the try: one from long before
-- (standing around before the pull) says nothing about stop timing.
local GAP_MAX = 1.5
local function LogGap(tryAt, ok)
    if stopAt <= lastShotAt or stopAt <= autoAt or tryAt - stopAt > GAP_MAX or gapFor == stopAt then return end
    gapFor = stopAt
    if ok then PrintGap(tryAt - stopAt, true) else gapFail = { at = tryAt, gap = tryAt - stopAt } end
end

-- /asf log, Aimed Shot and Multi-Shot: every event of each cast with the time
-- since its press, red errors right after a press, and on the next Auto Shot
-- how long before it the cast ended (does a cast push the shot back?).
local CAST_ERR_WINDOW = 0.5
local casts = {}  -- by cast GUID: { name, at = press time }
local castRun     -- the cast believed to be going: { name, at, guid }
local castEndAt, castEndName = 0, nil
local castSentAt, castSentName = -1, nil
-- An interrupted Multi-Shot never sends its end, so it's over once its
-- cast time has passed.
local function CastStale(now)
    if not castRun then return end
    local len = castRun.name == "Multi-Shot" and swing.MultiCastLen and swing.MultiCastLen() + 0.3 or 4
    if now - castRun.at > len then castRun = nil end
end
local lastEvt, lastEvtAt
local function CastKind(id)
    if id == nil or (issecretvalue and issecretvalue(id)) then return nil end
    if swing.IsMultiShot and swing.IsMultiShot(id) then return "Multi-Shot" end
    if swing.IsAimedShot and swing.IsAimedShot(id) then return "Aimed Shot" end
end
local function GuidKey(guid)
    if guid == nil or (issecretvalue and issecretvalue(guid)) then return "?" end
    return guid
end
local function CastEvent(what, ended, failed)
    return function(_, guid, id)
        local name = CastKind(id)
        if not name then return end
        local now, key = GetTime(), GuidKey(guid)
        local c = casts[key]
        -- STOP and SUCCEEDED both end a cast, and INTERRUPTED can follow a
        -- quiet failure: only what comes before the end is news.
        if not c then return end
        -- The game sends INTERRUPTED a few times in one frame.
        if lastEvt == key .. what and lastEvtAt == now then return end
        lastEvt, lastEvtAt = key .. what, now
        local since = string.format("%.3fs after its press", now - c.at)
        if ended then
            casts[key] = nil
            if castRun and castRun.guid == key then
                castRun = nil
                if not failed then castEndAt, castEndName = now, name end
            end
        end
        if what == "started" and name == "Aimed Shot" then
            castRun = { name = name, at = now, guid = key }
            local _, _, _, s, e = UnitCastingInfo("player")
            if s and e and not (issecretvalue and (issecretvalue(s) or issecretvalue(e))) then
                since = since .. string.format(", cast %.2fs", (e - s) / 1000)
            end
        end
        if swing.logging then
            Log("%s%.2f  %s %s, %s, %s", failed and YELLOW or "", now, name, what, since, SinceShot())
        end
    end
end
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SENT", function(_, _, guid, id)
    local name = CastKind(id)
    if not name then return end
    local now, key = GetTime(), GuidKey(guid)
    casts[key] = { name = name, at = now }
    castSentAt, castSentName = now, name
    -- Multi-Shot gets no start event: its press is the start. A press during
    -- a cast is refused, so it doesn't replace the cast.
    CastStale(now)
    if name == "Multi-Shot" and not swing.player.moving and not castRun then
        castRun = { name = name, at = now, guid = key }
    end
    if swing.logging then
        Log("%.2f  %s press, %s%s, Auto Shot %s, %s", now, name,
            swing.player.moving and "moving" or "standing",
            (name == "Multi-Shot" and swing.player.moving) and " (castbar won't draw it)" or "",
            autoOn and "on" or "off", SinceShot())
    end
end)
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_START", CastEvent("started"))
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_DELAYED", CastEvent("pushed back"))
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", CastEvent("went off", true))
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_STOP", CastEvent("stopped", true))
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED", CastEvent("failed", true, true))
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED_QUIET", CastEvent("failed quietly", true, true))
addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_INTERRUPTED", CastEvent("interrupted", false, true))
addon_data.core.RegisterEvent("UI_ERROR_MESSAGE", function(a, b)
    if not swing.logging or GetTime() - castSentAt > CAST_ERR_WINDOW then return end
    local text = type(b) == "string" and b or a
    if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) then return end
    Log("%s%.2f  game error %.3fs after a %s press: %s", YELLOW, GetTime(),
        GetTime() - castSentAt, castSentName, text)
end)

local function LogShot(st, now, dur)
    local prev = lastShotAt
    local f = swing.bars and swing.bars.ranged
    if gapFail then
        local _, _, pure = swing.RunBlock(st)
        -- A shot your press started says nothing about the stop.
        if swing.logging and now - gapFail.at <= 0.5 + pure + 0.15
            and not (f and f.asfCloseAt and f.asfCloseAt > gapFail.at)
            and not (st.pressThroughAt and st.pressThroughAt > gapFail.at) then
            PrintGap(gapFail.gap, false)
        end
        gapFail = nil
    end
    if swing.logging and moveAt <= stopAt and stopAt > prev and stopAt > autoAt
        and not (st.pressThroughAt and st.pressThroughAt > stopAt) then
        -- The try that went through started the windup.
        local _, _, pure = swing.RunBlock(st)
        LogGap(now - pure, true)
    end
    lastShotAt = now
    if not swing.logging then return end
    local gate = math.max(stopAt, autoAt)
    local how = (moveAt > stopAt and "fired while moving")
        or (gate > prev and (gate == stopAt and "after a stop" or "after switching on"))
        or "standing"
    -- Where the bar (or the lap, for a late shot) said the shot would come.
    local bar = "bar idle"
    local due = st.start + st.dur
    if st.lapEnd and st.lapEnd > due then due = st.lapEnd end
    -- A press that went through before the reload's end brings it sooner.
    if not st.lapEnd and st.pressDue and st.pressDue < due then due = st.pressDue end
    -- Only a hold that lasted into this shot's windup: one that ended
    -- earlier left the bar timing the shot as usual.
    local _, _, heldWu = swing.RunBlock(st)
    if st.lapSolo and not st.lapEnd then
        -- Switched on while moving: the bar drew nothing to time it by.
        bar = "cold start"
    elseif f and f.asfCloseAt and f.asfCloseAt > math.max(prev, now - heldWu - 0.15) then
        -- Held at the line for range: the bar wasn't calling a time.
        bar = "bar held (out of reach or facing)"
    elseif st.dur > 0 and st.start > 0 and now - due < 5 then
        local off = now - due
        local c = math.abs(off) <= 0.1 and GREEN or math.abs(off) <= 0.25 and YELLOW or RED
        bar = string.format("%sbar %+.2fs|r", c, off)
    end
    local tags = {}
    if st.waited then tags[#tags + 1] = st.waited end
    if st.qsNote then tags[#tags + 1] = st.qsNote end
    CastStale(now)
    if castRun then
        tags[#tags + 1] = string.format("during %s (pressed %.2fs before)", castRun.name, now - castRun.at)
    elseif castEndAt > prev then
        tags[#tags + 1] = string.format("after %s (ended %.2fs before)", castEndName, now - castEndAt)
    end
    local speed = swing.WeaponSpeed and swing.WeaponSpeed(18)
    if speed then tags[#tags + 1] = string.format("haste x%.2f", speed / dur) end
    Log("%.2f  shot %s, %s  [%s]", now, how, bar, table.concat(tags, ", "))
end

function SinceShot()
    if lastShotAt <= 0 then return "no shot yet" end
    return string.format("%.2fs after shot", GetTime() - lastShotAt)
end

-- Once per press that went through: how much sooner the windup zone fills
-- than at the bar's own speed (nil if it didn't change). Shows how often
-- the speed-up actually kicks in.
function swing.LogZone(sooner)
    if not swing.logging then return end
    if not sooner then return end
    Log("%s%.2f  zone %+.2fs, %s", GREEN, GetTime(), -sooner, SinceShot())
end

-- Each !Auto Shot press, and when one went through and the lap followed it.
function swing.LogPress(moving, through)
    if not swing.logging then return end
    Log("%s%.2f  %s, %s, %s", through and YELLOW or "", GetTime(),
        through and "press went through" or "press",
        SinceShot(), moving and "moving" or "standing")
end

-- A failed Auto Shot try that changed the bar (what nil: print nothing).
-- server: it was the server's own try, so it counts for the stop gap.
function swing.LogTry(what, moving, server)
    if not swing.logging then return end
    if what then
        Log("%s%.2f  try failed: %s, %s, %s", YELLOW, GetTime(), what, SinceShot(),
            moving and "moving" or "standing")
    end
    if server and gapFail and GetTime() - gapFail.at > 0.1 then gapFail = nil end
    if server and not moving then LogGap(GetTime(), false) end
end

-- When the Auto Shot line moves: by how much, and what placed it.
function swing.LogLineMove(oldX, newX, trackW, from, dur, shift)
    if not swing.logging then return end
    Log("%s%.2f  Auto Shot line moved %+.1f%% of the bar (%s, reload %.3fs%s, ping %.0fms), %.2fs after the last shot",
        YELLOW, GetTime(), (newX - oldX) / trackW * 100, from, dur,
        shift and string.format(", Quick Shots %+.3fs", shift) or "", swing.Ping() * 1000,
        GetTime() - lastShotAt)
end

-- /asf windup: what the bar is using right now.
function swing.WindupReport()
    Log("windup %.2fs / haste, ping %.0fms; latency compensation adds %.2fs", swing.WindupBase(),
        swing.Ping() * 1000, swing.WindupExtra())
end

-- Called on every swing before it restarts the bar. A main-hand swing that
-- comes early with no cast to explain it had a parry the game hasn't
-- reported yet. A ranged one gets its log line.
function swing.OnMhSwing(slot, st, now, dur)
    if slot == "mh" and swing.LogMelee then swing.LogMelee(st, now) end
    if slot == "mh" then
        local early = st.active and st.dur > 0 and st.start + st.dur - now >= EARLY
            and now - lastCastAt > TAG_WINDOW
        st.earlyAt = early and now or nil
    end
    if slot == "ranged" then LogShot(st, now, dur) end
    if swing.logging then LogSwing(slot, now) end
end

-- /asf log, ranged bar: a line whenever the drawn fill jumps more than 4% of
-- the bar in one frame (not the shot's own reset), with what the bar was
-- doing then, to find what makes it flicker.
function swing.LogBarJump(f, from, to)
    if not swing.logging then return end
    local st, pl, now = swing.state.ranged, swing.player, GetTime()
    if st.swungAt and now - st.swungAt < 0.06 then return end
    -- Nor a reload restarted by a melee swing ("Melee resets bar").
    if st.start > 0 and now - st.start < 0.06 then return end
    -- Nor the bar hiding itself after combat.
    if to == 0 and not UnitAffectingCombat("player") then return end
    -- Nor a restarted cold start dipping back (SwingBars.lua's SOLO_DROP):
    -- quick on purpose, so at a high frame rate every frame is a big step.
    if f.asfSoloDropAt then return end
    local why = {}
    local function Add(c, s) if c then why[#why + 1] = s end end
    Add(f.asfZoneHeld, "held at the line")
    Add(pl.moving, "moving")
    Add(f.asfReach == true, "out of Auto Shot's reach: " .. (f.asfReachWhy or "?"))
    Add(st.moveCheck ~= nil, "moved in the windup: waiting on the game")
    Add(f.asfOffHold, "Auto Shot off: waiting at the line")
    Add(st.blockedAt and st.blockedAt == pl.autoOffAt, "switched off by the game (facing, range)")
    Add(pl.autoShotOn == false and not pl.pendingOn, "Auto Shot off")
    Add(pl.pendingOn ~= nil, "switching on")
    Add(st.blocked, "blocked")
    Add(st.faceBlockAt, "your press got a red error: held")
    Add(f.asfLapSolo, "cold start")
    Add(f.asfRest, "resting")
    Add(f.asfOutAt, "fading out")
    Add(not st.active, "reload over")
    Add(not UnitExists("target"), "no target")
    Add(not pl.inCombat, "out of combat for the bar")
    Add(pl.autoOffAt == 0 and pl.autoShotOn == false, "new target since Auto Shot off")
    Add(pl.autoShotOn == false and pl.autoOffAt > 0 and pl.autoOffAt < (pl.combatStartAt or 0),
        "combat started again after Auto Shot off")
    Add(not f.asfLineX, "no line spot")
    Add(swing.Channeling and swing.Channeling(now), "channeling")
    Add(st.lapEnd and st.lapEnd > now, string.format("late shot due in %.2fs", (st.lapEnd or now) - now))
    Add(st.pressDue and st.pressDue > now, string.format("press's shot due in %.2fs", (st.pressDue or now) - now))
    Log("%s%.2f  bar jumped %d%% -> %d%% (%s), %s", YELLOW, now, math.floor(from * 100 + 0.5),
        math.floor(to * 100 + 0.5), #why > 0 and table.concat(why, ", ") or "no state", SinceShot())
end

-- A one-off note about how the bar is drawn (Bouk's style switching looks).
function swing.LogBarNote(s)
    if swing.logging then Log("%.2f  %s, %s", GetTime(), s, SinceShot()) end
end

-- /asf log, melee: attack on and off, Raptor Strike from the press to its
-- swing, and every main-hand swing with how long it waited, to see what
-- holds up the first swing when you run in from range.
do
    local RAPTOR = 2973
    local attackAt, raptorAt = nil, nil
    local function Plain(v) return v ~= nil and not (issecretvalue and issecretvalue(v)) end
    local function IsRaptor(id) return Plain(id) and SpellName(id) == SpellName(RAPTOR) end
    local function Reach()
        local E = Enum and Enum.PlayerSwingType
        if not (E and C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange) then return "reach ?" end
        local ok, r = pcall(C_SwingTimer.IsTargetWithinSwingRange, E.MainHand)
        if not ok or not Plain(r) then return "reach ?" end
        return (r == true or r == 1) and "in melee" or "out of melee"
    end
    -- How long until the main hand may swing, from the bar.
    local function Ready(now)
        local st = swing.state.mh
        if not st.active or st.dur <= 0 then return "swing ready" end
        local left = st.start + st.dur - now
        return left <= 0 and "swing ready" or string.format("swing ready in %.2fs", left)
    end
    local function Since(at, now, what)
        return at and string.format(", %.2fs after %s", now - at, what) or ""
    end

    addon_data.core.RegisterEvent("PLAYER_ENTER_COMBAT", function()
        local now = GetTime()
        attackAt = now
        if swing.logging then Log("%.2f  melee attack on, %s, %s", now, Reach(), Ready(now)) end
    end)
    addon_data.core.RegisterEvent("PLAYER_LEAVE_COMBAT", function()
        local now = GetTime()
        attackAt = nil
        if swing.logging then Log("%.2f  melee attack off, %s", now, Reach()) end
    end)
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SENT", function(_, _, _, spellID)
        if not IsRaptor(spellID) then return end
        local now = GetTime()
        raptorAt = now
        if swing.logging then
            Log("%.2f  Raptor Strike pressed, %s, %s, attack %s", now, Reach(), Ready(now), attackAt and "on" or "off")
        end
    end)
    local function Failed(what)
        return function(_, _, spellID)
            if not IsRaptor(spellID) then return end
            local now = GetTime()
            if swing.logging then Log("%s%.2f  Raptor Strike %s%s", YELLOW, now, what, Since(raptorAt, now, "the press")) end
            raptorAt = nil
        end
    end
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_FAILED", Failed("failed"))
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_INTERRUPTED", Failed("interrupted"))
    addon_data.core.RegisterPlayerEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, _, spellID)
        if not IsRaptor(spellID) then return end
        local now = GetTime()
        if swing.logging then Log("%.2f  Raptor Strike went off%s", now, Since(raptorAt, now, "the press")) end
    end)

    -- Called from OnMhSwing before the bar restarts, so st still holds when
    -- this swing was due.
    function swing.LogMelee(st, now)
        if swing.logging then
            local due = (st.active and st.dur > 0) and string.format(", %+.2fs vs ready", now - st.start - st.dur) or ""
            Log("%s%.2f  melee swing%s%s%s%s", GREEN, now, raptorAt and " (Raptor queued)" or "", due,
                Since(attackAt, now, "attack on"), Since(raptorAt, now, "Raptor press"))
        end
        raptorAt = nil
    end
end
