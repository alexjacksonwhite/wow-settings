-- MythicPlusCount - Keystone Timer state: elapsed, bosses, forces, best/prev runs.
local ADDON_NAME, NS = ...
local MPC = NS.MPC
local L = NS.L

local issecretvalue = issecretvalue or function() return false end

local KeystoneTimer = {}
MPC.KeystoneTimer = KeystoneTimer

local activeRun = nil
local timerTicker = nil
local blizzardHooked = false

local function GetTimeLimit()
    local mapID = C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID and C_ChallengeMode.GetActiveChallengeMapID()
    if mapID and not issecretvalue(mapID) then
        -- Per-map override wins over the API. Lets the user correct dungeons where
        -- C_ChallengeMode.GetMapUIInfo returns a stale/wrong limit.
        local db = MPC.db and MPC.db.keystoneTimer
        local override = db and db.timeLimitOverrides and db.timeLimitOverrides[mapID]
        if type(override) == "number" and override > 0 then return override end
        local _, _, timeLimit = C_ChallengeMode.GetMapUIInfo(mapID)
        if type(timeLimit) == "number" and timeLimit > 0 then return timeLimit end
    end
    return 0
end

local function FormatTime(seconds)
    if not seconds or seconds < 0 then seconds = 0 end
    return string.format("%d:%05.2f", math.floor(seconds / 60), seconds % 60)
end

local function FormatTimeMSOnly(seconds)
    if not seconds or seconds < 0 then seconds = 0 end
    return string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60))
end

-- Fallback timer scan — persists across zone transitions when GetActiveChallengeMapID() transiently returns nil.
local function HasActiveChallengeTimer()
    if not GetWorldElapsedTimers then return false, 0 end
    local timerIDs = { GetWorldElapsedTimers() }
    for _, timerID in ipairs(timerIDs) do
        local _, elapsedTime, timerType = GetWorldElapsedTime(timerID)
        if timerType == LE_WORLD_ELAPSED_TIMER_TYPE_CHALLENGE_MODE then
            return true, elapsedTime or 0
        end
    end
    return false, 0
end

local function GetRunKey(mapID, level) return mapID .. "-" .. level end

local function GetDB()
    return MPC.db and MPC.db.keystoneTimer or nil
end

function KeystoneTimer:GetSavedRun(mapID, level)
    local db = GetDB()
    if not db or not db.history then return nil end
    return db.history[GetRunKey(mapID, level)]
end

local function SaveRunData(runData)
    local db = GetDB()
    if not db then return end
    db.history = db.history or {}
    local key = GetRunKey(runData.mapID, runData.level)
    local existing = db.history[key]

    local entry = {
        previous = {
            totalTime    = runData.elapsed,
            bossTimes    = {},
            trashPercent = runData.trashPercent or 0,
            completed    = runData.completed or false,
            timestamp    = time(),
        },
        best = existing and existing.best or nil,
    }
    for i, boss in ipairs(runData.bosses) do
        entry.previous.bossTimes[i] = boss.killTime
    end

    if runData.completed then
        if not entry.best or runData.elapsed < entry.best.totalTime then
            entry.best = {
                totalTime    = runData.elapsed,
                bossTimes    = {},
                trashPercent = runData.trashPercent or 100,
                timestamp    = time(),
            }
            for i, boss in ipairs(runData.bosses) do
                entry.best.bossTimes[i] = boss.killTime
            end
        elseif existing and existing.best then
            entry.best = existing.best
        end
    elseif existing and existing.best then
        entry.best = existing.best
    end

    db.history[key] = entry
end

local function GetBossInfo()
    local bosses = {}
    if not C_ScenarioInfo or not C_ScenarioInfo.GetScenarioStepInfo then return bosses end
    local stepInfo = C_ScenarioInfo.GetScenarioStepInfo()
    if not stepInfo or not stepInfo.numCriteria or issecretvalue(stepInfo.numCriteria) then return bosses end

    for i = 1, stepInfo.numCriteria do
        local info = C_ScenarioInfo.GetCriteriaInfo(i)
        if info and not info.isWeightedProgress then
            bosses[#bosses + 1] = {
                name          = info.description or ("Boss " .. i),
                criteriaIndex = i,
                killed        = info.completed or false,
                killTime      = nil,
            }
        end
    end
    return bosses
end

local function GetTrashPercent()
    if not MPC.Util or not MPC.Util.ReadEnemyForcesPercent then return 0 end
    return math.min(MPC.Util:ReadEnemyForcesPercent() or 0, 999)
end

function KeystoneTimer:StartRun()
    local mapID = C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID and C_ChallengeMode.GetActiveChallengeMapID()
    if not mapID or issecretvalue(mapID) then return end

    if activeRun and activeRun.mapID == mapID then
        local _, elapsedTime = GetWorldElapsedTime(1)
        if elapsedTime and elapsedTime > 0 then
            activeRun.startTime = GetTime() - elapsedTime
            activeRun.elapsed   = elapsedTime
        end
        return
    end

    local mapName          = C_ChallengeMode.GetMapUIInfo(mapID) or "Unknown"
    local level, affixes   = C_ChallengeMode.GetActiveKeystoneInfo()
    local timeLimit        = GetTimeLimit()

    activeRun = {
        mapID        = mapID,
        mapName      = mapName,
        level        = level or 0,
        affixes      = affixes or {},
        timeLimit    = timeLimit,
        startTime    = GetTime(),
        elapsed      = 0,
        bosses       = GetBossInfo(),
        trashPercent = GetTrashPercent(),
        completed    = false,
        failed       = false,
        plus3Time    = timeLimit > 0 and timeLimit * 0.6 or 0,
        plus2Time    = timeLimit > 0 and timeLimit * 0.8 or 0,
    }

    if MPC.KeystoneFrame and MPC.KeystoneFrame.OnRunStart then
        MPC.KeystoneFrame:OnRunStart(activeRun)
    end
end

function KeystoneTimer:EndRun(completed)
    if not activeRun then return end
    activeRun.completed = completed or false

    local _, elapsedTime = GetWorldElapsedTime(1)
    if elapsedTime and elapsedTime > 0 then
        activeRun.elapsed = elapsedTime
    else
        activeRun.elapsed = GetTime() - activeRun.startTime
    end

    activeRun.trashPercent = GetTrashPercent()
    SaveRunData(activeRun)

    if MPC.KeystoneFrame and MPC.KeystoneFrame.OnRunEnd then
        MPC.KeystoneFrame:OnRunEnd(activeRun)
    end
end

function KeystoneTimer:ResetRun()
    activeRun = nil
    if MPC.KeystoneFrame and MPC.KeystoneFrame.OnRunReset then
        MPC.KeystoneFrame:OnRunReset()
    end
end

function KeystoneTimer:UpdateCriteria()
    if not activeRun then return end

    local _, elapsedTime = GetWorldElapsedTime(1)
    if elapsedTime and elapsedTime > 0 then
        activeRun.elapsed = elapsedTime
    else
        activeRun.elapsed = GetTime() - activeRun.startTime
    end
    local elapsed = activeRun.elapsed

    for _, boss in ipairs(activeRun.bosses) do
        if not boss.killed then
            local info = C_ScenarioInfo and C_ScenarioInfo.GetCriteriaInfo(boss.criteriaIndex)
            if info and info.completed then
                boss.killed   = true
                boss.killTime = elapsed
            end
        end
    end

    activeRun.trashPercent = GetTrashPercent()

    if MPC.KeystoneFrame and MPC.KeystoneFrame.OnUpdate then
        MPC.KeystoneFrame:OnUpdate(activeRun)
    end
end

function KeystoneTimer:GetActiveRun() return activeRun end

local function OnTimerUpdate()
    if not activeRun then return end
    activeRun.elapsed = GetTime() - activeRun.startTime
    activeRun.trashPercent = GetTrashPercent()
    if MPC.KeystoneFrame and MPC.KeystoneFrame.OnTimerTick then
        MPC.KeystoneFrame:OnTimerTick(activeRun)
    end
end

local function StartTicker()
    if timerTicker then return end
    timerTicker = C_Timer.NewTicker(0.1, OnTimerUpdate)
end

local function StopTicker()
    if not timerTicker then return end
    timerTicker:Cancel()
    timerTicker = nil
end

local function ShouldHideBlizzard()
    local db = GetDB()
    return db and db.enabled and db.hideBlizzardTimer
end

local function HideBlizzardFrame(frame)
    if not frame then return end
    frame:Hide()
    frame:SetAlpha(0)
end

local function ShowBlizzardFrame(frame)
    if not frame then return end
    frame:Show()
    frame:SetAlpha(1)
end

local function InstallBlizzardHooks()
    if blizzardHooked then return end
    blizzardHooked = true

    if ScenarioBlocksFrame then
        hooksecurefunc(ScenarioBlocksFrame, "Show", function(self)
            if ShouldHideBlizzard() then self:Hide(); self:SetAlpha(0) end
        end)
    end
    if ScenarioTimerFrame then
        hooksecurefunc(ScenarioTimerFrame, "Show", function(self)
            if ShouldHideBlizzard() then self:SetAlpha(0) end
        end)
    end
    if ObjectiveTrackerFrame and ObjectiveTrackerFrame.Update then
        hooksecurefunc(ObjectiveTrackerFrame, "Update", function()
            if not ShouldHideBlizzard() then return end
            if ScenarioObjectiveTracker then
                if ScenarioObjectiveTracker.Header        then ScenarioObjectiveTracker.Header:Hide()        end
                if ScenarioObjectiveTracker.ContentsFrame then ScenarioObjectiveTracker.ContentsFrame:Hide() end
            end
        end)
    end
    if ScenarioObjectiveTracker and ScenarioObjectiveTracker.Show then
        hooksecurefunc(ScenarioObjectiveTracker, "Show", function(self)
            if ShouldHideBlizzard() then
                if self.Header        then self.Header:Hide()        end
                if self.ContentsFrame then self.ContentsFrame:Hide() end
            end
        end)
    end
end

function KeystoneTimer:HideBlizzardTracker()
    if not ShouldHideBlizzard() then return end
    InstallBlizzardHooks()
    HideBlizzardFrame(ScenarioBlocksFrame)
    if ScenarioTimerFrame then ScenarioTimerFrame:SetAlpha(0) end
    if ScenarioObjectiveTracker then
        if ScenarioObjectiveTracker.Header        then ScenarioObjectiveTracker.Header:Hide()        end
        if ScenarioObjectiveTracker.ContentsFrame then ScenarioObjectiveTracker.ContentsFrame:Hide() end
    end
end

function KeystoneTimer:ShowBlizzardTracker()
    ShowBlizzardFrame(ScenarioBlocksFrame)
    if ScenarioTimerFrame then ScenarioTimerFrame:SetAlpha(1) end
    if ScenarioObjectiveTracker then
        if ScenarioObjectiveTracker.Header        then ScenarioObjectiveTracker.Header:Show()        end
        if ScenarioObjectiveTracker.ContentsFrame then ScenarioObjectiveTracker.ContentsFrame:Show() end
    end
end

function KeystoneTimer:ApplyEnabled()
    local db = GetDB()
    if not db or not db.enabled then
        StopTicker()
        self:ShowBlizzardTracker()
        if MPC.KeystoneFrame and MPC.KeystoneFrame.Hide then MPC.KeystoneFrame:Hide() end
        if MPC.ProgressBar   and MPC.ProgressBar.Update then MPC.ProgressBar:Update() end
        return
    end

    local hasTimer = HasActiveChallengeTimer()
    local mapID = C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID and C_ChallengeMode.GetActiveChallengeMapID()
    if (hasTimer or mapID) and not activeRun then
        self:StartRun()
    end
    if activeRun then
        StartTicker()
        self:HideBlizzardTracker()
        if MPC.KeystoneFrame and MPC.KeystoneFrame._frame then
            MPC.KeystoneFrame._frame:Show()
        end
    end

    if MPC.ProgressBar and MPC.ProgressBar.Update then
        MPC.ProgressBar:Update()
    end
end

-- Recovery after /reload mid-key.
local function CheckActiveRun()
    local mapID = C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID and C_ChallengeMode.GetActiveChallengeMapID()
    if mapID and not activeRun then
        KeystoneTimer:StartRun()
        if activeRun then
            local _, elapsedTime = GetWorldElapsedTime(1)
            if elapsedTime and elapsedTime > 0 then
                activeRun.startTime = GetTime() - elapsedTime
                activeRun.elapsed   = elapsedTime
            end
            KeystoneTimer:UpdateCriteria()
            StartTicker()
            KeystoneTimer:HideBlizzardTracker()
        end
    end
end

function KeystoneTimer:Init()
    if self._initialized then return end
    self._initialized = true

    if MPC.KeystoneFrame and MPC.KeystoneFrame.Init then
        MPC.KeystoneFrame:Init()
    end

    local f = CreateFrame("Frame")
    self._eventFrame = f
    f:RegisterEvent("CHALLENGE_MODE_START")
    f:RegisterEvent("CHALLENGE_MODE_COMPLETED")
    f:RegisterEvent("CHALLENGE_MODE_RESET")
    f:RegisterEvent("SCENARIO_CRITERIA_UPDATE")
    f:RegisterEvent("SCENARIO_POI_UPDATE")
    f:RegisterEvent("WORLD_STATE_TIMER_START")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")

    f:SetScript("OnEvent", function(_, event)
        local db = GetDB()
        if not db or not db.enabled then return end

        if event == "CHALLENGE_MODE_START" then
            KeystoneTimer:StartRun()
            KeystoneTimer:HideBlizzardTracker()
            StartTicker()

        elseif event == "CHALLENGE_MODE_COMPLETED" then
            KeystoneTimer:EndRun(true)
            StopTicker()

        elseif event == "CHALLENGE_MODE_RESET" then
            KeystoneTimer:ResetRun()
            KeystoneTimer:ShowBlizzardTracker()
            StopTicker()

        elseif event == "SCENARIO_CRITERIA_UPDATE" or event == "SCENARIO_POI_UPDATE" then
            KeystoneTimer:UpdateCriteria()

        elseif event == "WORLD_STATE_TIMER_START" then
            if activeRun then
                if activeRun.timeLimit == 0 then
                    activeRun.timeLimit = GetTimeLimit()
                    if activeRun.timeLimit > 0 then
                        activeRun.plus3Time = activeRun.timeLimit * 0.6
                        activeRun.plus2Time = activeRun.timeLimit * 0.8
                    end
                end
                local _, elapsedTime = GetWorldElapsedTime(1)
                if elapsedTime and elapsedTime > 0 then
                    activeRun.startTime = GetTime() - elapsedTime
                    activeRun.elapsed   = elapsedTime
                end
                KeystoneTimer:UpdateCriteria()
                StartTicker()
                KeystoneTimer:HideBlizzardTracker()
                if MPC.KeystoneFrame and MPC.KeystoneFrame._frame then
                    MPC.KeystoneFrame._frame:Show()
                end
            end

        elseif event == "PLAYER_ENTERING_WORLD" then
            local hasTimer = HasActiveChallengeTimer()
            local mapID = C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID and C_ChallengeMode.GetActiveChallengeMapID()
            if activeRun then
                if hasTimer or mapID then
                    local _, elapsedTime = GetWorldElapsedTime(1)
                    if elapsedTime and elapsedTime > 0 then
                        activeRun.startTime = GetTime() - elapsedTime
                        activeRun.elapsed   = elapsedTime
                    end
                    KeystoneTimer:UpdateCriteria()
                    StartTicker()
                    KeystoneTimer:HideBlizzardTracker()
                    if MPC.KeystoneFrame and MPC.KeystoneFrame._frame then
                        MPC.KeystoneFrame._frame:Show()
                    end
                else
                    StopTicker()
                    if MPC.KeystoneFrame and MPC.KeystoneFrame._frame then
                        MPC.KeystoneFrame._frame:Hide()
                    end
                end
            elseif hasTimer or mapID then
                CheckActiveRun()
            end
        end
    end)

    C_Timer.After(1, function()
        local db2 = GetDB()
        if db2 and db2.enabled then CheckActiveRun() end
    end)
end

KeystoneTimer.FormatTime       = FormatTime
KeystoneTimer.FormatTimeMSOnly = FormatTimeMSOnly
