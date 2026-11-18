if not (CullResourceBars and CullResourceBars.PrimaryBar) then return end
if not (C_DurationUtil and C_DurationUtil.CreateDuration and Enum and Enum.StatusBarTimerDirection and Enum.StatusBarInterpolation) then return end

local UNIT = "player"
local MANA = 0
local DURATION = 5
local CONFIRM_WINDOW = 0.4
local LINE_PIXELS = 6
local LINE_TEXTURE = CullAddonPath .. "textures\\mp5_line.tga"
local LINE_COLOR = CullColors.barLine
local Style = CullBarStyle
local FLAT_TEXTURE = Style.FLAT_TEXTURE

local startedAt, pendingAt, lastDropAt, lastMana = nil, nil, -math.huge, nil

local Readable = Style.Readable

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

local bar = CullResourceBars.PrimaryBar()
local overlay = CreateFrame("StatusBar", nil, bar)
overlay:SetAllPoints()
overlay:SetFrameLevel(bar:GetFrameLevel() + Style.LEVEL_ABOVE_POWER)
overlay:SetStatusBarTexture(FLAT_TEXTURE)
local fill = overlay:GetStatusBarTexture()
fill:SetAlpha(0)
fill:SetSnapToPixelGrid(false)
fill:SetTexelSnappingBias(0)
local line = overlay:CreateTexture(nil, "OVERLAY")
line:SetTexture(LINE_TEXTURE)
line:SetVertexColor(unpack(LINE_COLOR))
line:SetSnapToPixelGrid(false)
line:SetTexelSnappingBias(0)
line:SetPoint("TOP", fill, "TOPRIGHT")
line:SetPoint("BOTTOM", fill, "BOTTOMRIGHT")
line:Hide()
local sweep = C_DurationUtil.CreateDuration()

local function Start(now)
    startedAt, pendingAt = now, nil
    sweep:SetTimeFromStart(now, DURATION)
    overlay:SetTimerDuration(sweep, Enum.StatusBarInterpolation.Immediate, Enum.StatusBarTimerDirection.RemainingTime)
end

local function Reset()
    startedAt, pendingAt, lastMana = nil, nil, nil
end

local castLog = {}
local LOG_MAX = 30

local function Note(now, spellID, readable, result)
    local secret = type(spellID) ~= "number" or not Readable(spellID)
    castLog[#castLog + 1] = { t = now, spell = not secret and spellID or nil, manaReadable = readable, result = result }
    if #castLog > LOG_MAX then table.remove(castLog, 1) end
end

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

local function IsEnabled()
    return not (CullSwingDB and CullSwingDB.enabled and CullSwingDB.enabled.mp5 == false)
end

local function Draw()
    if not IsEnabled() then
        pendingAt = nil
        line:Hide()
        return
    end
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
    local scale = overlay:GetEffectiveScale()
    if scale ~= line.scale then
        line.scale = scale
        line:SetWidth(LINE_PIXELS / scale)
    end
    line:Show()
end

local ev = CreateFrame("Frame")
for _, event in ipairs({
    "UNIT_SPELLCAST_SUCCEEDED", "UNIT_POWER_UPDATE", "PLAYER_DEAD", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT",
}) do
    CullRegisterEvent(ev, event)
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

local function HandleMP5(_, words)
    local action = words[2] and words[2]:lower()
    if action == "enable" or action == "disable" then
        CullSwingDB = CullSwingDB or {}
        CullSwingDB.enabled = CullSwingDB.enabled or {}
        CullSwingDB.enabled.mp5 = action == "enable"
        Draw()
        CullPrint("five-second rule marker " .. (action == "enable" and "enabled" or "disabled"))
    elseif action == "status" then
        CullPrint("five-second rule marker " .. (IsEnabled() and "enabled" or "disabled"))
    else
        CullPrint("Usage: /cull mp5 " .. CullCommandUsage["mp5"])
    end
end

CullCommands = CullCommands or {}
CullCommands["mp5"] = HandleMP5
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["mp5"] = "enable, disable, status"

CullMP5 = {
    Remaining = Remaining,
    Draw = Draw,
    IsEnabled = IsEnabled,
    LineShown = function() return line:IsShown() end,
}

table.insert(CullFeatures, {
    module = "Five-Second Rule",
    label = "Mana regeneration timer",
    description = "A marker sweeping across the mana bar for the five seconds after a spell spends mana. An estimate: spell costs decide it, and a cast that spends nothing is ignored when mana can be read. /cull mp5 enable or disable",
})
-- GENERATED, edit src/modules/mp5.lua
