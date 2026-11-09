-- Cull: Five-Second Rule Timer
-- A marker that sweeps from the right edge of the mana bar to the left over the five seconds after a spell spends
-- mana, when spirit regeneration is paused. The idea follows LH_MP5, which is an estimate from spell costs alone,
-- so this differs where that breaks: a free cast (Clearcasting) is not counted when mana can be read and did not
-- drop, a cast that costs mana is remembered while another resource is shown (a druid shifting form), and death and
-- loading screens clear it. Mana and spell IDs are secret in some instances and then the spell cost is trusted.
-- Forever lanes only. Usage: CullMP5.Remaining() is seconds left, nil when the rule is not running.

if not (CullResourceBars and CullResourceBars.PrimaryBar) then return end

local UNIT = "player"
local MANA = 0
local DURATION = 5
local CONFIRM_WINDOW = 0.4
local LINE_WIDTH = 2
local LINE_COLOR = { 1, 1, 1, 0.9 }
local FLAT_TEXTURE = [[Interface\Buttons\WHITE8X8]]
local LEVEL_ABOVE_POWER = 3

local startedAt, pendingAt, lastDropAt, lastMana = nil, nil, -math.huge, nil

local function Readable(value)
    if issecretvalue and issecretvalue(value) then return false end
    if canaccessvalue and not canaccessvalue(value) then return false end
    return true
end

local function CostsMana(spellID)
    if type(spellID) ~= "number" or not Readable(spellID) then return false end
    local getCosts = C_Spell and C_Spell.GetSpellPowerCost or GetSpellPowerCost
    if not getCosts then return false end
    local costs = getCosts(spellID)
    if type(costs) ~= "table" or not Readable(costs) then return false end
    for _, info in ipairs(costs) do
        if Readable(info.type) and info.type == MANA and Readable(info.cost)
            and type(info.cost) == "number" and info.cost > 0 then
            return true
        end
    end
    return false
end

local function ReadMana()
    local mana = UnitPower(UNIT, MANA)
    if type(mana) == "number" and Readable(mana) then return mana end
    return nil
end

local function Start(now)
    startedAt, pendingAt = now, nil
end

local function Reset()
    startedAt, pendingAt, lastMana = nil, nil, nil
end

-- Last casts and what was decided, written to CullSwingDB.mp5 at logout for debugging from the saved file.
local castLog = {}
local LOG_MAX = 30

local function Note(now, spellID, readable, result)
    local secret = type(spellID) ~= "number" or not Readable(spellID)
    castLog[#castLog + 1] = { t = now, spell = not secret and spellID or nil, manaReadable = readable, result = result }
    if #castLog > LOG_MAX then table.remove(castLog, 1) end
end

-- A cast that costs mana starts the rule at once when mana cannot be read, or when it was seen to drop just now.
-- Otherwise it waits CONFIRM_WINDOW for the drop, and a cast that never spends (Clearcasting) is dropped.
local function OnCast(spellID)
    local costs = CostsMana(spellID)
    local now = GetTime()
    if not costs then
        Note(now, spellID, false, "free or unknown")
        return
    end
    local mana = ReadMana()
    if mana == nil or now - lastDropAt <= CONFIRM_WINDOW then
        Start(now)
        Note(now, spellID, mana ~= nil, mana == nil and "started, mana hidden" or "started, mana dropped")
    else
        pendingAt = now
        Note(now, spellID, true, "waiting for a mana drop")
    end
end

local function OnPower()
    local mana = ReadMana()
    if mana == nil then
        lastMana = nil
        return
    end
    if lastMana and mana < lastMana then
        lastDropAt = GetTime()
        if pendingAt and lastDropAt - pendingAt <= CONFIRM_WINDOW then
            Start(pendingAt)
            Note(lastDropAt, nil, true, "confirmed by a later drop")
        end
    end
    lastMana = mana
end

local function Remaining(now)
    if not startedAt then return nil end
    local left = startedAt + DURATION - (now or GetTime())
    if left <= 0 then
        startedAt = nil
        return nil
    end
    return left
end

local bar = CullResourceBars.PrimaryBar()
local overlay = CreateFrame("Frame", nil, bar)
overlay:SetAllPoints()
overlay:SetFrameLevel(bar:GetFrameLevel() + LEVEL_ABOVE_POWER)
local line = overlay:CreateTexture(nil, "OVERLAY")
line:SetTexture(FLAT_TEXTURE)
line:SetVertexColor(unpack(LINE_COLOR))
line:SetWidth(LINE_WIDTH)
line:Hide()

local function Draw()
    local now = GetTime()
    if pendingAt and now - pendingAt > CONFIRM_WINDOW then
        Note(now, nil, true, "no mana drop, ignored")
        pendingAt = nil
    end
    local left = Remaining(now)
    local primaryID = CullResourceBars.Current()
    if not left or primaryID ~= MANA or not bar:IsShown() then
        line:Hide()
        return
    end
    local x = floor(bar:GetWidth() * left / DURATION + 0.5)
    if x ~= line.x then
        line.x = x
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", overlay, "TOPLEFT", x, 0)
        line:SetPoint("BOTTOMLEFT", overlay, "BOTTOMLEFT", x, 0)
    end
    line:Show()
end

local ev = CreateFrame("Frame")
for _, event in ipairs({
    "UNIT_SPELLCAST_SUCCEEDED", "UNIT_POWER_UPDATE", "PLAYER_DEAD", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT",
}) do
    pcall(ev.RegisterEvent, ev, event)
end
ev:SetScript("OnEvent", function(_, event, unit, _, spellID)
    if event == "PLAYER_LOGOUT" then
        CullSwingDB = CullSwingDB or {}
        CullSwingDB.mp5 = castLog
    elseif event == "PLAYER_DEAD" or event == "PLAYER_ENTERING_WORLD" then
        Reset()
    elseif unit == UNIT and Readable(unit) then
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            OnCast(spellID)
        else
            OnPower()
        end
    end
end)
ev:SetScript("OnUpdate", Draw)

CullMP5 = {
    Remaining = Remaining,
    Draw = Draw,
    LineShown = function() return line:IsShown() end,
}

table.insert(CullFeatures, {
    module = "Five-Second Rule",
    label = "Mana regeneration timer",
    description = "A marker sweeping across the mana bar for the five seconds after a spell spends mana. An estimate: spell costs decide it, and a cast that spends nothing is ignored when mana can be read",
})
-- GENERATED, edit src/modules/mp5.lua
