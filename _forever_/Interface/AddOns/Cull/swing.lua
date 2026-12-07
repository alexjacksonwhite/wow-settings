local SLOTS = { "mh", "oh", "ranged" }
local SLOT_BY_TYPE = { [0] = "mh", [1] = "oh", [2] = "ranged" }
local MAIN_HAND_INV, OFF_HAND_INV, RANGED_INV = 16, 17, 18
local SLOT_FOR_INV = { [MAIN_HAND_INV] = "mh", [OFF_HAND_INV] = "oh", [RANGED_INV] = "ranged" }
local RESTARTS = { mh = { "mh", "oh" }, oh = { "mh", "oh" }, ranged = { "ranged" } }
local OFF_HAND_WEAPONS = { INVTYPE_WEAPONOFFHAND = true, INVTYPE_WEAPON = true }
local RANGED_WEAPONS = { INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true }
local OVERDUE_HOLD = 5
local CASTER_MELEE_LINGER = 4
local CLASS_SWINGS = {
    HUNTER = { offHand = true, ranged = true },
    WARRIOR = { offHand = true, ranged = false },
    ROGUE = { offHand = true, ranged = false },
    SHAMAN = { offHand = true, ranged = false },
    PALADIN = { offHand = false, ranged = false },
    DRUID = { offHand = false, ranged = false },
    PRIEST = { offHand = false, ranged = true, melee = false },
    MAGE = { offHand = false, ranged = true, melee = false },
    WARLOCK = { offHand = false, ranged = true, melee = false },
}
local AUTO_SHOT = 75
local FEIGN_DEATH = 5384
local SLICE_AND_DICE = 5171
local SLICE_AND_DICE_HASTE = 1.2
local SWING_JUST_STARTED = 0.05
local PARRY_HASTE, PARRY_FLOOR, PARRY_BACKDATE, PARRY_BACKDATE_MAX = 0.4, 0.2, 0.65, 2
local COMBAT_PRINTED = { PARRY = true, DODGE = true, MISS = true, BLOCK = true, RESIST = true }
local UNIT = "player"
local WINDUP_BASE, WINDUP_LIMIT, WINDUP_MAX_SHARE = 0.5, 2, 0.9
local PING_FALLBACK, PING_REFRESH, PING_MAX_MS, PING_SAVED_MAX = 0.12, 1, 2000, 2
local LATENCY_FACTOR, LATENCY_FLAT = 1.1, 0.11
local SPEED_MIN, SPEED_MAX, SPEED_TRIES, SPEED_RETRY = 0.5, 10, 10, 0.5

local state = {}
for _, slot in ipairs(SLOTS) do state[slot] = { start = 0, dur = 0, active = false } end

local feigning = false
local pingAt, ping = -1, nil
local speedKey, speedTries, speedRetryAt, weaponSpeed = nil, 0, 0, nil

local function SlotForType(swingType)
    if IsSecret(swingType) then return nil end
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

local function InMeleeReach()
    local E = Enum and Enum.PlayerSwingType
    if not (E and C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange) then return nil end
    local ok, reach = pcall(C_SwingTimer.IsTargetWithinSwingRange, E.MainHand)
    if not ok or IsSecret(reach) then return nil end
    if reach == true or reach == false then return reach end
    return nil
end

local function Ping()
    local now = GetTime()
    if now - pingAt >= PING_REFRESH then
        pingAt = now
        if GetNetStats then
            local ok, _, _, _, world = pcall(GetNetStats)
            if ok and type(world) == "number" and not IsSecret(world) and world > 0 and world < PING_MAX_MS then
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

local function AutoShotOn()
    local IsCurrent = (C_Spell and C_Spell.IsCurrentSpell) or IsCurrentSpell
    if not IsCurrent then return false end
    local ok, current = pcall(IsCurrent, AUTO_SHOT)
    return ok and current == true
end

local function ArrivalGrace()
    return Ping() * LATENCY_FACTOR + LATENCY_FLAT
end

local function HoldsFull(slot, overdue)
    if overdue < ArrivalGrace() then return true end
    if overdue >= OVERDUE_HOLD or not (UnitAffectingCombat and UnitAffectingCombat(UNIT)) then return false end
    if slot == "ranged" then return AutoShotOn() end
    return InMeleeReach() ~= false
end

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

local function SetEnd(slot, now, newEnd)
    local st = state[slot]
    local p = Progress(slot, now)
    if p and p > 0 and p < 1 then st.rescaleStart, st.rescaleAt, st.rescaleFrom = st.start, now, p end
    st.dur = newEnd - st.start
end

local function Rescale(slot, now)
    local st = state[slot]
    if not st.active or st.dur <= 0 then return end
    local left = st.start + st.dur - now
    if left <= 0 or now - st.start <= SWING_JUST_STARTED then return end
    SetEnd(slot, now, now + left / SLICE_AND_DICE_HASTE)
    st.speed = st.speed and st.speed / SLICE_AND_DICE_HASTE
end

local function BowKey()
    return GetInventoryItemID and GetInventoryItemID(UNIT, RANGED_INV) or nil
end

local function NoteReload(duration)
    local key = BowKey()
    if not key then return end
    CullSwingDB = CullSwingDB or {}
    CullSwingDB.reload = CullSwingDB.reload or {}
    local known = CullSwingDB.reload[key]
    if not known or duration > known then CullSwingDB.reload[key] = duration end
end

local function SavedReload()
    local saved = CullSwingDB and CullSwingDB.reload
    local key = BowKey()
    return saved and key and saved[key] or nil
end

local function ParseSpeed(text, bare)
    if type(text) ~= "string" or IsSecret(text) then return nil end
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

local function WindupExtra()
    local lag = CullSwingDB and tonumber(CullSwingDB.lagMs) or 0
    return math.max(0, (state.ranged.ping or Ping()) * LATENCY_FACTOR + LATENCY_FLAT + lag / 1000)
end

local function Windup(duration)
    local base, extra = WindupBase(), WindupExtra()
    if not duration or duration <= 0 then return base + extra, nil, base end
    local speed = WeaponSpeed()
    if not speed then return base + extra, (base + extra) / duration, base end
    local windup = base * duration / speed
    local block = windup + extra
    return block, math.min(block / duration, WINDUP_MAX_SHARE), windup
end

local function ClassSwings()
    local _, class = UnitClass(UNIT)
    if not class or IsSecret(class) then return nil end
    return CLASS_SWINGS[class]
end

local function CanUseRanged()
    local swings = ClassSwings()
    return swings == nil or swings.ranged
end

local function CanUseOffHand()
    local swings = ClassSwings()
    return swings == nil or swings.offHand
end

local function EquipLoc(inventorySlot)
    local id = GetInventoryItemID and GetInventoryItemID(UNIT, inventorySlot)
    if not (id and C_Item and C_Item.GetItemInfoInstant) then return nil end
    local ok, _, _, _, equipLoc = pcall(C_Item.GetItemInfoInstant, id)
    return ok and equipLoc or nil
end

local function HasRangedWeapon()
    return CanUseRanged() and RANGED_WEAPONS[EquipLoc(RANGED_INV)] == true
end

local function RestartRanged(now)
    if not HasRangedWeapon() then return end
    local st = state.ranged
    if st.dur <= 0 then st.dur = SavedReload() or 0 end
    if st.dur > 0 then st.start, st.active, st.ping = now, true, Ping() end
end

local function MeleeResetsRanged()
    return not (CullSwingDB and CullSwingDB.meleeReset == false)
end

local swingLog = {}
local LOG_MAX = 120

local function OnSwing(duration, swingType)
    local secret = IsSecret(duration) or IsSecret(swingType)
    swingLog[#swingLog + 1] = secret and { t = GetTime(), secret = true } or { t = GetTime(), type = swingType, dur = duration }
    if #swingLog > LOG_MAX then table.remove(swingLog, 1) end
    if secret or type(duration) ~= "number" or duration <= 0 then return end
    local slot = SlotForType(swingType)
    if not slot then return end
    local now = GetTime()
    local st = state[slot]
    st.start, st.dur, st.speed, st.active = now, duration, duration, true
    st.rescaleStart, st.rescaleAt, st.rescaleFrom = nil, nil, nil
    if slot == "ranged" then
        st.ping = Ping()
        NoteReload(duration)
    end
    if slot ~= "ranged" and MeleeResetsRanged() then RestartRanged(now) end
end

local function HasOffHandWeapon()
    if not (CullFlags.OffHandBar and CanUseOffHand()) then return false end
    return OFF_HAND_WEAPONS[EquipLoc(OFF_HAND_INV)] == true
end

local function MeleeActive()
    local st = state.mh
    return st.active or (st.endedAt ~= nil and GetTime() - st.endedAt < CASTER_MELEE_LINGER)
end

local function MeleeGated()
    local swings = ClassSwings()
    return swings ~= nil and swings.melee == false
end

local function MeleeWanted(preview)
    return preview or not MeleeGated() or MeleeActive()
end

local function Wanted(preview)
    local wanted = {}
    if MeleeWanted(preview) then wanted[1] = "mh" end
    if HasOffHandWeapon() then wanted[#wanted + 1] = "oh" end
    if HasRangedWeapon() then wanted[#wanted + 1] = "ranged" end
    return wanted
end

local function EnableRangeChecks()
    local E = Enum and Enum.PlayerSwingType
    if not (E and C_SwingTimer and C_SwingTimer.EnableRangeCheck) then return end
    pcall(C_SwingTimer.EnableRangeCheck, E.MainHand, true)
    pcall(C_SwingTimer.EnableRangeCheck, E.Ranged, true)
end

if hooksecurefunc and C_SwingTimer and C_SwingTimer.EnableRangeCheck then
    hooksecurefunc(C_SwingTimer, "EnableRangeCheck", function(_, on)
        if not on then EnableRangeChecks() end
    end)
end

local function OnSpellSucceeded(unit, _, spellID)
    if unit ~= UNIT or IsSecret(spellID) then return end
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

local function OnEquipmentChanged(inventorySlot)
    local slot = SLOT_FOR_INV[inventorySlot]
    if not slot then return end
    for _, restarted in ipairs(RESTARTS[slot]) do state[restarted].active, state[restarted].endedAt = false, nil end
    if slot == "ranged" then state.ranged.dur, state.ranged.ping = 0, nil end
end

local function ParryBackdate()
    local value = CullSwingDB and tonumber(CullSwingDB.parryLag)
    return value and value >= 0 and value < PARRY_BACKDATE_MAX and value or PARRY_BACKDATE
end

local function ApplyParry(now, entry)
    local st = state.mh
    if not st.active or st.dur <= 0 or not st.speed then return "no main hand swing running" end
    local parriedAt = now - ParryBackdate()
    local left = st.start + st.dur - parriedAt
    local floor = PARRY_FLOOR * st.speed
    local detail = string.format("speed %.2f, %.2f left at the parry", st.speed, left)
    if parriedAt <= st.start then return "ignored, parry before this swing started (" .. detail .. ")" end
    if left <= floor then return "ignored, inside the 20% floor (" .. detail .. ")" end
    local newEnd = math.max(parriedAt + math.max(left - PARRY_HASTE * st.speed, floor), now)
    local oldEnd = st.start + st.dur
    if newEnd >= oldEnd then return "ignored, swing already due (" .. detail .. ")" end
    SetEnd("mh", now, newEnd)
    entry.pred = newEnd
    return string.format("%s, swing ends %.2f from now instead of %.2f", detail, newEnd - now, oldEnd - now)
end

local combatPrint = false

local function OnCombat(unit, event)
    if unit ~= UNIT or IsSecret(event) or not COMBAT_PRINTED[event] then return end
    local now = GetTime()
    local outcome
    if event == "PARRY" then
        state.mh.parriedAt = now
        local entry = { t = now, parry = true, since = state.mh.active and now - state.mh.start or nil }
        swingLog[#swingLog + 1] = entry
        if #swingLog > LOG_MAX then table.remove(swingLog, 1) end
        outcome = ApplyParry(now, entry)
    end
    if combatPrint then
        CullPrint(string.format("%s at %.3f%s", event, now, outcome and ": " .. outcome or ""), CullColors.warn)
    end
end

local ev = CreateFrame("Frame")
for _, event in ipairs({
    "PLAYER_SWING", "UNIT_COMBAT", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_START", "PLAYER_STARTED_MOVING",
    "PLAYER_EQUIPMENT_CHANGED", "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "PLAYER_DEAD",
}) do
    CullRegisterEvent(ev, event)
end
ev:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_SWING" then
        OnSwing(...)
    elseif event == "UNIT_COMBAT" then
        OnCombat(...)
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
    WINDUP_LIMIT = WINDUP_LIMIT,
    Progress = Progress,
    Wanted = Wanted,
    MeleeActive = MeleeActive,
    MeleeGated = MeleeGated,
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
    ToggleMeleeReset = function()
        CullSwingDB = CullSwingDB or {}
        CullSwingDB.meleeReset = not MeleeResetsRanged()
        return MeleeResetsRanged()
    end,
    ToggleCombatPrint = function()
        combatPrint = not combatPrint
        return combatPrint
    end,
}
-- GENERATED, edit src/modules/swing.lua
