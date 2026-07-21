-- MythicPlusCount - Tooltip: per-mob forces on mouseover.
local ADDON_NAME, NS = ...
local MPC = NS.MPC
local L = NS.L

local Tooltip = {}
MPC.Tooltip = Tooltip

function Tooltip:Init()
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip, data)
        self:OnTooltipSetUnit(tooltip, data)
    end)
end

function Tooltip:RefreshLive()
    if not GameTooltip or not GameTooltip:IsShown() then return end
    local _, unit = GameTooltip:GetUnit()
    if not unit then return end
    pcall(GameTooltip.SetUnit, GameTooltip, unit)
end

-- SecretValue pct/value pass through AddDoubleLine unchanged (Blizzard-side formatting).
-- We cannot append "%" on the Lua side without tainting.
function Tooltip:OnTooltipSetUnit(tooltip, data)
    if not MPC.db or not MPC.db.tooltip.enabled then return end
    if not MPC.db.developerMode then
        if MPC.db.nameplates.onlyInMythicPlus and not MPC.Util:IsInMythicPlus() then return end
        if not MPC.Util:IsInMythicPlus() and not MPC.db.showOutsideMPlus then return end
    end

    local info = MPC.Util:GetUnitForcesInfo("mouseover")
    if not info then return end

    local tdb = MPC.db.tooltip
    local showCount   = tdb.showCount
    local showPercent = tdb.showPercent
    if not showCount and not showPercent then return end

    local label    = "|cFF33FF99" .. L["Mythic+ Forces:"] .. "|r"
    local pctLabel = "|cFF33FF99" .. L["Percent:"] .. "|r"
    local added = false

    if showCount and info.value ~= nil then
        if pcall(tooltip.AddDoubleLine, tooltip, label, info.value, 1, 1, 1, 0.2, 1.0, 0.6) then
            added = true
        end
    end

    if showPercent and info.pctStr ~= nil then
        local leftText = added and pctLabel or label
        if pcall(tooltip.AddDoubleLine, tooltip, leftText, info.pctStr, 1, 1, 1, 0.2, 1.0, 0.6) then
            added = true
        end
    end

    if added then tooltip:Show() end
end
