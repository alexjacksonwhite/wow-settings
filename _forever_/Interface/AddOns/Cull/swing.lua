-- Cull: Swing Timers (state)
-- Per-hand swing state from the forever client's PLAYER_SWING event, no frames. swingbars.lua draws it.
-- Adapted from AppelSwingsForever by Appel. Only forever lanes list this file. A swing duration or type is a
-- secret value in some instances, and those events are skipped.
-- Usage: CullSwing.Progress("mh") is 0 at swing start, 1 when due, nil when idle. Slots: mh, oh, ranged.

local SLOTS = { "mh", "oh", "ranged" }
local SLOT_BY_TYPE = { [0] = "mh", [1] = "oh", [2] = "ranged" }
local MAIN_HAND_INV, OFF_HAND_INV, RANGED_INV = 16, 17, 18
local SLOT_FOR_INV = { [MAIN_HAND_INV] = "mh", [OFF_HAND_INV] = "oh", [RANGED_INV] = "ranged" }
local RESTARTS = { mh = { "mh", "oh" }, oh = { "mh", "oh" }, ranged = { "ranged" } }
local OFF_HAND_WEAPONS = { INVTYPE_WEAPONOFFHAND = true, INVTYPE_WEAPON = true }
local OVERDUE_HOLD = 5
local AUTO_SHOT = 75
local FEIGN_DEATH = 5384
local SLICE_AND_DICE = 5171
local SLICE_AND_DICE_HASTE = 1.2
local SWING_JUST_STARTED = 0.05
local UNIT = "player"
local WINDUP_BASE, WINDUP_LIMIT, WINDUP_MAX_SHARE = 0.5, 2, 0.9
local PING_FALLBACK, PING_REFRESH, PING_MAX_MS, PING_SAVED_MAX = 0.12, 1, 2000, 2
local LATENCY_FACTOR, LATENCY_FLAT = 1.1, 0.11
local SPEED_MIN, SPEED_MAX, SPEED_TRIES, SPEED_RETRY = 0.5, 10, 10, 0.5

local issecretvalue = issecretvalue or function() return false end

local state = {}
for _, slot in ipairs(SLOTS) do state[slot] = { start = 0, dur = 0, active = false } end

local subscribers = {}
local feigning = false
local pingAt, ping = -1, nil
local speedKey, speedTries, speedRetryAt, weaponSpeed = nil, 0, 0, nil

local function Notify(slot)
    for _, fn in ipairs(subscribers) do fn(slot) end
end

local function SlotForType(swingType)
    if issecretvalue(swingType) then return nil end
    local E = Enum and Enum.PlayerSwingType
    if E then
        if swingType == E.MainHand then return "mh" end
        if swingType == E.OffHand then return "oh" end
        if swingType == E.Ranged then return "ranged" end
    end
    return SLOT_BY_TYPE[swingType]
end

local function SpellName(id)
    return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id) or nil
end

local function SameSpell(id, reference)
    if id == reference then return true end
    local name = SpellName(id)
    return name ~= nil and name == SpellName(reference)
end

-- The game's own answer: true, false, or nil when it will not say. Only false means out of reach.
local function InMeleeReach()
    local E = Enum and Enum.PlayerSwingType
    if not (E and C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange) then return nil end
    local ok, reach = pcall(C_SwingTimer.IsTargetWithinSwingRange, E.MainHand)
    if not ok or issecretvalue(reach) then return nil end
    if reach == true or reach == false then return reach end
    return nil
end

-- World latency in seconds, read at most once a second. It reads 0 for a while after login, so the last session's
-- value stands in until then.
local function Ping()
    local now = GetTime()
    if now - pingAt >= PING_REFRESH then
        pingAt = now
        if GetNetStats then
            local ok, _, _, _, world = pcall(GetNetStats)
            if ok and type(world) == "number" and not issecretvalue(world) and world > 0 and world < PING_MAX_MS then
                ping = world / 1000
                CullSwingDB = CullSwingDB or {}
                CullSwingDB.lastPing = ping
            end
        end
    end
    if ping then return ping end
    local saved = CullSwingDB and tonumber(CullSwingDB.lastPing)
    return saved and saved > 0 and saved < PING_SAVED_MAX and saved or PING_FALLBACK
end

-- Auto Shot is the spell being repeated: the game's current spell while it is toggled on.
local function AutoShotOn()
    local IsCurrent = (C_Spell and C_Spell.IsCurrentSpell) or IsCurrentSpell
    if not IsCurrent then return false end
    local ok, current = pcall(IsCurrent, AUTO_SHOT)
    return ok and current == true
end

-- The next swing starts when its event arrives, a ping after the client's own end. The fill waits full for that
-- instead of emptying and refilling.
local function ArrivalGrace()
    return Ping() * LATENCY_FACTOR + LATENCY_FLAT
end

-- True while a due swing should keep showing full: a ping's grace, a held-up melee swing in reach, or a ranged shot
-- that is waiting on a stop or retry while Auto Shot is still on.
local function HoldsFull(slot, overdue)
    if overdue < ArrivalGrace() then return true end
    if overdue >= OVERDUE_HOLD or not (UnitAffectingCombat and UnitAffectingCombat(UNIT)) then return false end
    if slot == "ranged" then return AutoShotOn() end
    return InMeleeReach() ~= false
end

-- The fill is the share of the swing elapsed. After a mid-swing speed change (Slice and Dice) it carries on from
-- where it was at the pace that reaches the new end, instead of stepping back.
local function Progress(slot, now)
    local st = state[slot]
    if not st.active or st.dur <= 0 then return nil end
    now = now or GetTime()
    local p = (now - st.start) / st.dur
    if st.rescaleStart == st.start and st.rescaleAt and now >= st.rescaleAt then
        local left = st.start + st.dur - st.rescaleAt
        p = left > 0 and st.rescaleFrom + (1 - st.rescaleFrom) * (now - st.rescaleAt) / left or 1
    end
    if p < 0 then return 0 end
    if p >= 1 then
        if HoldsFull(slot, now - st.start - st.dur) then return 1 end
        st.active, st.endedAt = false, now
        return nil
    end
    return p
end

local function Rescale(slot, now)
    local st = state[slot]
    if not st.active or st.dur <= 0 then return end
    local left = st.start + st.dur - now
    if left <= 0 or now - st.start <= SWING_JUST_STARTED then return end
    local p = Progress(slot, now)
    if p and p > 0 and p < 1 then st.rescaleStart, st.rescaleAt, st.rescaleFrom = st.start, now, p end
    st.dur = st.dur - left + left / SLICE_AND_DICE_HASTE
end

local function BowKey()
    return GetInventoryItemID and GetInventoryItemID(UNIT, RANGED_INV) or "any"
end

-- Only a shot teaches the reload, so the slowest one seen per bow is kept: never a hasted one.
local function NoteReload(duration)
    CullSwingDB = CullSwingDB or {}
    CullSwingDB.reload = CullSwingDB.reload or {}
    local key = BowKey()
    local known = CullSwingDB.reload[key]
    if not known or duration > known then CullSwingDB.reload[key] = duration end
    if not CullSwingDB.reload.any or duration > CullSwingDB.reload.any then CullSwingDB.reload.any = duration end
end

local function SavedReload()
    local saved = CullSwingDB and CullSwingDB.reload
    return saved and (saved[BowKey()] or saved.any) or nil
end

-- The right-hand column of the tooltip only, since the left one has the DPS line. First the "Speed" label, then a
-- bare number.
local function ParseSpeed(text, bare)
    if type(text) ~= "string" or issecretvalue(text) then return nil end
    text = text:gsub(",", ".")
    local number
    if bare then
        number = text:match("^%s*(%d+%.%d+)%s*$")
    else
        local at = (SPEED and text:find(SPEED, 1, true)) or text:find("Speed", 1, true)
        number = at and text:match("(%d+%.?%d*)", at)
    end
    number = tonumber(number)
    if number and number > SPEED_MIN and number < SPEED_MAX then return number end
end

local function ReadWeaponSpeed()
    local data = C_TooltipInfo and C_TooltipInfo.GetInventoryItem and C_TooltipInfo.GetInventoryItem(UNIT, RANGED_INV)
    if not (data and data.lines) then return nil end
    for pass = 1, 2 do
        for _, line in ipairs(data.lines) do
            local speed = ParseSpeed(line.rightText, pass == 2)
            if speed then return speed end
        end
    end
end

-- The bow's tooltip speed, which haste is measured against since the live speed is hidden in combat. Retried while
-- item data loads, then left alone until the bow changes.
local function WeaponSpeed()
    local key = BowKey()
    if key ~= speedKey then speedKey, speedTries, weaponSpeed = key, 0, nil end
    if not weaponSpeed and speedTries < SPEED_TRIES and GetTime() >= speedRetryAt then
        local ok, speed = pcall(ReadWeaponSpeed)
        weaponSpeed = ok and speed or nil
        if not weaponSpeed then speedTries, speedRetryAt = speedTries + 1, GetTime() + SPEED_RETRY end
    end
    return weaponSpeed
end

local function WindupBase()
    local value = CullSwingDB and tonumber(CullSwingDB.windup)
    return value and value > 0 and value < WINDUP_LIMIT and value or WINDUP_BASE
end

-- How long before the server's try a stop has to be: the ping, a margin that grows with it, and the server's time
-- to act on the stop, plus the user's offset. The ping of the last shot is kept until the next one.
local function WindupExtra()
    local lag = CullSwingDB and tonumber(CullSwingDB.lagMs) or 0
    return math.max(0, (state.ranged.ping or Ping()) * LATENCY_FACTOR + LATENCY_FLAT + lag / 1000)
end

-- The Auto Shot windup: moving inside it holds the shot back. Returns the seconds it takes with latency, its share
-- of the reload, and the windup alone. Haste is this reload over the bow's tooltip speed.
local function Windup(duration)
    local base, extra = WindupBase(), WindupExtra()
    if not duration or duration <= 0 then return base + extra, nil, base end
    local speed = WeaponSpeed()
    if not speed then return base + extra, (base + extra) / duration, base end
    local windup = base * duration / speed
    local block = windup + extra
    return block, math.min(block / duration, WINDUP_MAX_SHARE), windup
end

-- The reload restarted without a shot: a melee swing, or getting up from Feign Death. Before the first shot of the
-- session the last reload saved for this bow stands in.
local function RestartRanged(now)
    local st = state.ranged
    if st.dur <= 0 then st.dur = SavedReload() or 0 end
    if st.dur > 0 then st.start, st.active, st.ping = now, true, Ping() end
end

local function MeleeResetsRanged()
    return not (CullSwingDB and CullSwingDB.meleeReset == false)
end

local swingLog = {}
local LOG_MAX = 40

local function OnSwing(duration, swingType)
    local secret = issecretvalue(duration) or issecretvalue(swingType)
    swingLog[#swingLog + 1] = secret and { t = GetTime(), secret = true } or { t = GetTime(), type = swingType, dur = duration }
    if #swingLog > LOG_MAX then table.remove(swingLog, 1) end
    if secret or type(duration) ~= "number" or duration <= 0 then return end
    local slot = SlotForType(swingType)
    if not slot then return end
    local now = GetTime()
    local st = state[slot]
    st.start, st.dur, st.active = now, duration, true
    st.rescaleStart, st.rescaleAt, st.rescaleFrom = nil, nil, nil
    if slot == "ranged" then
        st.ping = Ping()
        NoteReload(duration)
    end
    if slot ~= "ranged" and MeleeResetsRanged() then RestartRanged(now) end
    Notify(slot)
end

local function HasOffHandWeapon()
    local id = GetInventoryItemID and GetInventoryItemID(UNIT, OFF_HAND_INV)
    if not id then return false end
    if not (C_Item and C_Item.GetItemInfoInstant) then return true end
    local ok, _, _, _, equipLoc = pcall(C_Item.GetItemInfoInstant, id)
    if not ok then return true end
    return OFF_HAND_WEAPONS[equipLoc] == true
end

local function KnowsAutoShot()
    if IsSpellKnown and IsSpellKnown(AUTO_SHOT) then return true end
    if C_SpellBook and C_SpellBook.IsSpellKnown and C_SpellBook.IsSpellKnown(AUTO_SHOT) then return true end
    return state.ranged.dur > 0
end

-- The hands this character has right now, from equipment and spells rather than from having swung.
local function Wanted()
    local wanted = { "mh" }
    if HasOffHandWeapon() then wanted[#wanted + 1] = "oh" end
    if KnowsAutoShot() then wanted[#wanted + 1] = "ranged" end
    return wanted
end

local function EnableRangeChecks()
    local E = Enum and Enum.PlayerSwingType
    if not (E and C_SwingTimer and C_SwingTimer.EnableRangeCheck) then return end
    pcall(C_SwingTimer.EnableRangeCheck, E.MainHand, true)
    pcall(C_SwingTimer.EnableRangeCheck, E.Ranged, true)
end

-- Blizzard's own swing bars switch the shared check off when one of their settings changes, and the reach answer
-- then stops coming. Switched straight back on.
if hooksecurefunc and C_SwingTimer and C_SwingTimer.EnableRangeCheck then
    hooksecurefunc(C_SwingTimer, "EnableRangeCheck", function(_, on)
        if not on then EnableRangeChecks() end
    end)
end

-- Feign Death restarts both melee swings on the cast, and the Auto Shot reload on getting up.
local function OnSpellSucceeded(unit, _, spellID)
    if unit ~= UNIT or issecretvalue(spellID) then return end
    local now = GetTime()
    if SameSpell(spellID, FEIGN_DEATH) then
        feigning = true
        for _, slot in ipairs(RESTARTS.mh) do
            local st = state[slot]
            if st.active and st.dur > 0 then st.start = now end
        end
    elseif SameSpell(spellID, SLICE_AND_DICE) then
        Rescale("mh", now)
        Rescale("oh", now)
    end
end

local function GetUp()
    if not feigning then return end
    feigning = false
    RestartRanged(GetTime())
end

-- A weapon swap restarts the swing at a speed that cannot be read in combat, so the bar goes idle until the
-- next real swing.
local function OnEquipmentChanged(inventorySlot)
    local slot = SLOT_FOR_INV[inventorySlot]
    if not slot then return end
    for _, restarted in ipairs(RESTARTS[slot]) do state[restarted].active, state[restarted].endedAt = false, nil end
    Notify(slot)
end

local ev = CreateFrame("Frame")
for _, event in ipairs({
    "PLAYER_SWING", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_START", "PLAYER_STARTED_MOVING",
    "PLAYER_EQUIPMENT_CHANGED", "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "PLAYER_DEAD",
}) do
    -- A client that lacks an event must not stop the others registering.
    pcall(ev.RegisterEvent, ev, event)
end
ev:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_SWING" then
        OnSwing(...)
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        OnSpellSucceeded(...)
    elseif event == "UNIT_SPELLCAST_START" then
        if ... == UNIT then feigning = false end
    elseif event == "PLAYER_STARTED_MOVING" then
        GetUp()
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        OnEquipmentChanged(...)
    elseif event == "PLAYER_DEAD" then
        feigning = false
    else
        EnableRangeChecks()
    end
end)
if hooksecurefunc and JumpOrAscendStart then hooksecurefunc("JumpOrAscendStart", GetUp) end

CullSwing = {
    Progress = Progress,
    Wanted = Wanted,
    State = function(slot) return state[slot] end,
    Log = function() return swingLog end,
    Windup = Windup,
    Ping = Ping,
    WindupShare = function()
        local duration = state.ranged.dur
        if duration <= 0 then return nil end
        local _, share = Windup(duration)
        return share
    end,
    Subscribe = function(fn) subscribers[#subscribers + 1] = fn end,
    ToggleMeleeReset = function()
        CullSwingDB = CullSwingDB or {}
        CullSwingDB.meleeReset = not MeleeResetsRanged()
        return MeleeResetsRanged()
    end,
}
-- GENERATED, edit src/modules/swing.lua
