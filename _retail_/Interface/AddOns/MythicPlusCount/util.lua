local ADDON_NAME, NS = ...
local MPC = NS.MPC

local Util = {}
MPC.Util = Util

local currentMapID
local inMythicPlus = false
local simulatedCompletedPct

local issecretvalue = issecretvalue or function() return false end

-- Midnight M+ returns most scenario values as SecretValues. We can check ~= nil
-- and pass them unchanged to Blizzard APIs; we cannot arithmetic, tostring, or
-- tonumber them without tainting.
function Util:GetUnitForcesInfo(unitToken)
    if not unitToken then return nil end
    if not C_ScenarioInfo or not C_ScenarioInfo.GetUnitCriteriaProgressValues then return nil end
    local ok, plainValue, percent, percentStr = pcall(C_ScenarioInfo.GetUnitCriteriaProgressValues, unitToken)
    if not ok or percentStr == nil then return nil end
    return { value = plainValue, percent = percent, pctStr = percentStr }
end

function Util:SafeUnitGUID(unit)
    if not unit then return nil end
    local guid = UnitGUID(unit)
    if guid and type(guid) == "string" and not issecretvalue(guid) then return guid end
    return nil
end

function Util:GetActiveChallengeMapID()
    if C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID then
        local mapID = C_ChallengeMode.GetActiveChallengeMapID()
        if mapID and not issecretvalue(mapID) then return mapID end
    end
    return nil
end

function Util:IsInMythicPlus() return inMythicPlus end
function Util:GetCurrentMapID() return currentMapID end

function Util:UpdateDungeonState()
    local mapID = self:GetActiveChallengeMapID()
    if mapID then
        currentMapID = mapID
        inMythicPlus = true
        return
    end
    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive
       and C_ChallengeMode.IsChallengeModeActive() then
        inMythicPlus = true
        return
    end
    inMythicPlus = false
    if not InCombatLockdown() then currentMapID = nil end
end

-- First isWeightedProgress criterion is the Enemy Forces counter in M+ scenarios.
function Util:FindEnemyForcesCriteria()
    if not C_ScenarioInfo or not C_ScenarioInfo.GetScenarioStepInfo then return nil end
    local stepInfo = C_ScenarioInfo.GetScenarioStepInfo()
    if not stepInfo or not stepInfo.numCriteria or issecretvalue(stepInfo.numCriteria) then return nil end
    for i = 1, stepInfo.numCriteria do
        local cInfo = C_ScenarioInfo.GetCriteriaInfo(i)
        if cInfo and cInfo.isWeightedProgress then return cInfo end
    end
    return nil
end

function Util:GetCompletedPercent()
    if simulatedCompletedPct then return simulatedCompletedPct end
    if not self:IsInMythicPlus() then return 0 end
    return self:ReadEnemyForcesPercent()
end

-- AngryKeystones pattern: grab first integer from quantityString
-- ("196/607", "65%", "72.00%") and divide by totalQuantity.
function Util:ReadEnemyForcesPercent()
    local cInfo = self:FindEnemyForcesCriteria()
    if not cInfo then return 0 end
    local qStr    = cInfo.quantityString
    local total   = cInfo.totalQuantity
    local current = qStr and tonumber(qStr:match("%d+"))
    if current and total and total > 0 then return (current / total) * 100 end
    return 0
end

function Util:ReadEnemyForcesRaw()
    local cInfo = self:FindEnemyForcesCriteria()
    if not cInfo then return 0, 0 end
    local qStr    = cInfo.quantityString
    local total   = cInfo.totalQuantity or 0
    local current = qStr and tonumber(qStr:match("%d+")) or 0
    return current, total
end

function Util:SetSimulatedPercent(pct) simulatedCompletedPct = pct end
function Util:ClearSimulation()        simulatedCompletedPct = nil end
function Util:IsSimulating()           return simulatedCompletedPct ~= nil end

function Util:FormatPercent(value, decimals)
    return string.format("%." .. (decimals or 2) .. "f%%", value)
end

local bootFrame = CreateFrame("Frame")
bootFrame:RegisterEvent("PLAYER_LOGIN")
bootFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    local ef = CreateFrame("Frame")
    ef:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    ef:RegisterEvent("PLAYER_ENTERING_WORLD")
    ef:RegisterEvent("CHALLENGE_MODE_START")
    ef:RegisterEvent("CHALLENGE_MODE_COMPLETED")
    ef:RegisterEvent("CHALLENGE_MODE_RESET")
    ef:SetScript("OnEvent", function() Util:UpdateDungeonState() end)
    Util:UpdateDungeonState()
end)
