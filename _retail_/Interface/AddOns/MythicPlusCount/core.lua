-- MythicPlusCount - Core: init, saved vars, events, slash commands.
local ADDON_NAME, NS = ...

local MPC = {}
NS.MPC = MPC
MPC.NS = NS
local L = NS.L

NS.ApplyLocale(GetLocale())

MPC.VERSION = "2.0.0"

MPC.Data = {}
MPC.Util = {}
MPC.Tooltip = {}
MPC.Nameplates = {}
MPC.ProgressBar = {}
MPC.KeystoneTimer = {}
MPC.KeystoneFrame = {}
MPC.Options = {}
MPC.Adapters = {}

local issecretvalue = issecretvalue or function() return false end

local DEFAULTS = {
    tooltip = {
        enabled = true,
        showCount = false,
        showPercent = true,
        decimals = 2,
    },
    nameplates = {
        enabled = true,
        provider = "auto",
        showCount = false,
        showPercent = true,
        onlyInMythicPlus = true,
        fontSize = 9,
        font = "Friz Quadrata TT",
        fontColor = { r = 0.2, g = 1.0, b = 0.6, a = 1.0 },
        anchor = "BOTTOM",
        anchorTo = "TOP",
        offsetX = 0,
        offsetY = 2,
    },
    progressBar = {
        enabled = true,
        locked = true,
        width = 220,
        height = 18,
        fontSize = 10,
        font = "Friz Quadrata TT",
        showText = true,
        showOverflow = true,
        greenColor = { r = 0.1, g = 0.7, b = 0.1 },
        overflowColor = { r = 0.9, g = 0.2, b = 0.2 },
        barTexture = "Blizzard",
        borderEnabled = true,
        borderColor = { r = 0.3, g = 0.3, b = 0.3, a = 0.8 },
        borderTexture = "Blizzard Tooltip",
        bgAlpha = 0.8,
        milestones = {
            enabled = false,
            showDefaults = true,
            color = { r = 1.0, g = 1.0, b = 1.0, a = 0.8 },
            completionColor = { r = 0.3, g = 0.85, b = 0.4, a = 0.8 },
            showLabels = false,
            showPercent = false,
            labelFontSize = 7,
            labelColor = { r = 1.0, g = 1.0, b = 1.0, a = 0.9 },
            labelFont = "Friz Quadrata TT",
            dungeons = {},
        },
        point = nil,
    },
    keystoneTimer = {
        enabled = false,
        locked = true,
        hideBlizzardTimer = true,
        countDown = false,
        showMS = "main",
        frameWidth = 220,
        frameScale = 100,
        fontSize = 12,
        headerFontSize = 11,
        timerFontSize = 24,
        font = "Friz Quadrata TT",
        borderTexture = "Blizzard Tooltip",
        timerBar  = { height = 6,  texture = "Blizzard" },
        forcesBar = {
            height            = 14,
            texture           = "Blizzard",
            completeColor     = { r = 0.30, g = 0.85, b = 0.40, a = 1.00 },
            colorByMilestone  = false,
        },
        showBreakpointMarkers   = true,
        showBreakpointCountdown = true,
        showDeathCounter        = true,
        includeDeathsInTimer    = true,
        showForcesBar           = true,
        showBestPrev            = true,
        colors = {
            accent = { r = 0.30, g = 0.70, b = 1.00, a = 1.00 },
            bright = { r = 1.00, g = 1.00, b = 1.00, a = 1.00 },
            dim    = { r = 0.55, g = 0.55, b = 0.60, a = 1.00 },
            green  = { r = 0.30, g = 0.85, b = 0.40, a = 1.00 },
            yellow = { r = 1.00, g = 0.82, b = 0.00, a = 1.00 },
            red    = { r = 0.90, g = 0.35, b = 0.35, a = 1.00 },
            bg     = { r = 0.08, g = 0.08, b = 0.10, a = 0.95 },
            border = { r = 0.25, g = 0.25, b = 0.30, a = 1.00 },
        },
        position = nil,
        history  = {},
        timeLimitOverrides = {},
    },
    showOutsideMPlus = false,
    developerMode = false,
    optionsPanelScale = 100,
    nameplates_placement = "outside",
    minimap = { enabled = true, minimapPos = 220 },
    extras = {},
}

local function DeepCopy(src)
    if type(src) ~= "table" then return src end
    local copy = {}
    for k, v in pairs(src) do
        copy[k] = DeepCopy(v)
    end
    return copy
end

local function MergeDefaults(target, defaults)
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            if type(target[k]) ~= "table" then target[k] = {} end
            MergeDefaults(target[k], v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local name = ...
        if name ~= ADDON_NAME then return end

        if not MythicPlusCountDB then
            MythicPlusCountDB = DeepCopy(DEFAULTS)
        else
            MergeDefaults(MythicPlusCountDB, DEFAULTS)
        end
        MPC.db = MythicPlusCountDB

        if MPC.db.localeOverride then
            NS.ApplyLocale(MPC.db.localeOverride)
        end

        if MPC.Tooltip.Init       then MPC.Tooltip:Init()       end
        if MPC.Nameplates.Init    then MPC.Nameplates:Init()    end
        if MPC.ProgressBar.Init   then MPC.ProgressBar:Init()   end
        if MPC.KeystoneTimer and MPC.KeystoneTimer.Init   then MPC.KeystoneTimer:Init()   end
        if MPC.MinimapButton and MPC.MinimapButton.Init   then MPC.MinimapButton:Init()   end
        if MPC.Extras        and MPC.Extras.Init          then MPC.Extras:Init()          end
        if MPC.Options.Init       then MPC.Options:Init()       end

        if MPC.KeystoneTimer and MPC.KeystoneTimer.ApplyEnabled then
            MPC.KeystoneTimer:ApplyEnabled()
        end

        MPC:Debug("Addon loaded, v" .. MPC.VERSION)
        self:UnregisterEvent("ADDON_LOADED")

    elseif event == "PLAYER_ENTERING_WORLD" then
        MPC.Util:UpdateDungeonState()
    end
end)

function MPC:Debug(...)
    if not self.db or not self.db.developerMode then return end
    local msg = "|cFF00CCFF[MPC Debug]|r"
    for i = 1, select("#", ...) do
        msg = msg .. " " .. tostring(select(i, ...))
    end
    print(msg)
end

function MPC:Print(...)
    local msg = "|cFF33FF99[MythicPlusCount]|r"
    for i = 1, select("#", ...) do
        msg = msg .. " " .. tostring(select(i, ...))
    end
    print(msg)
end

function MPC:SetLocked(locked)
    self.db.progressBar.locked = locked
    if self.ProgressBar.UpdateLock then self.ProgressBar:UpdateLock() end
    self:Debug(locked and "Frames locked." or "Frames unlocked - drag to reposition.")
end

SLASH_MYTHICPLUSCOUNT1 = "/mforces"
SLASH_MYTHICPLUSCOUNT2 = "/mpc"

SlashCmdList["MYTHICPLUSCOUNT"] = function(input)
    local cmd = (input or ""):trim():lower()

    if cmd == "" or cmd == "config" or cmd == "options" then
        MPC.Options:Toggle()

    elseif cmd == "lock" then
        MPC:SetLocked(true)

    elseif cmd == "unlock" then
        MPC:SetLocked(false)

    elseif cmd == "reset" then
        MPC.db.progressBar.point = nil
        if MPC.ProgressBar.RestorePosition then MPC.ProgressBar:RestorePosition() end
        MPC:Debug("Frame positions reset.")

    elseif cmd == "debug" then
        MPC.db.developerMode = not MPC.db.developerMode
        MPC:Print("Developer mode:", MPC.db.developerMode and "|cFF44FF44ON|r" or "|cFFFF4444OFF|r")
        if MPC.db.developerMode then MPC:PrintDebugInfo() end

    elseif cmd:match("^settime") then
        -- /mpc settime <mapID> <minutes>   sets a time limit override for a map
        -- /mpc settime <mapID> 0           clears the override for that map
        -- /mpc settime list                shows current overrides
        local rest = cmd:match("^settime%s+(.+)$") or ""
        if rest == "list" or rest == "" then
            local kt = MPC.db and MPC.db.keystoneTimer
            local overrides = kt and kt.timeLimitOverrides
            if not overrides or not next(overrides) then
                MPC:Print("No time-limit overrides set.")
            else
                MPC:Print("|cFFFFCC00Time-limit overrides:|r")
                for mapID, secs in pairs(overrides) do
                    local mins = math.floor(secs / 60 + 0.5)
                    MPC:Print(string.format("  mapID %d -> %d sec (%d min)", mapID, secs, mins))
                end
            end
        else
            local mapStr, valStr = rest:match("^(%S+)%s+(%S+)$")
            local mapID = tonumber(mapStr)
            local minutes = tonumber(valStr)
            if not mapID or not minutes then
                MPC:Print("Usage: /mpc settime <mapID> <minutes>   (use 0 to clear)")
                MPC:Print("       /mpc settime list")
            else
                MPC.db.keystoneTimer.timeLimitOverrides = MPC.db.keystoneTimer.timeLimitOverrides or {}
                if minutes <= 0 then
                    MPC.db.keystoneTimer.timeLimitOverrides[mapID] = nil
                    MPC:Print(string.format("Cleared override for mapID %d.", mapID))
                else
                    local secs = math.floor(minutes * 60 + 0.5)
                    MPC.db.keystoneTimer.timeLimitOverrides[mapID] = secs
                    MPC:Print(string.format("Set mapID %d -> %d min (%d sec). Effective on next run start.",
                        mapID, minutes, secs))
                end
            end
        end

    elseif cmd:match("^test") then
        local arg = cmd:match("^test%s+(.+)$")
        if arg == "off" or arg == "stop" or arg == "clear" then
            MPC.Util:ClearSimulation()
            MPC.db.showOutsideMPlus = false
            MPC:Print("Test mode |cFFFF4444OFF|r.")
            MPC.ProgressBar:Update()
        else
            MPC.db.showOutsideMPlus = true
            local pct = tonumber(arg)
            if not pct then
                local current = MPC.Util:IsSimulating() and MPC.Util:GetCompletedPercent() or 0
                if current < 30 then pct = 45
                elseif current < 60 then pct = 72
                elseif current < 90 then pct = 89
                else pct = 0
                end
            end
            MPC.Util:SetSimulatedPercent(pct)
            MPC:Print(string.format("Test mode |cFF44FF44ON|r. Simulated completed: |cFFFFCC00%.1f%%|r", pct))
            MPC:Print("  Use |cFFFFFFFF/mpc test off|r to stop.")
            MPC.ProgressBar:Update()
        end

    else
        MPC:Print("|cFFFFCC00" .. L["Commands:"] .. "|r")
        MPC:Print("  |cFFFFFFFF/mpc|r - " .. L["open settings panel"])
        MPC:Print("  |cFFFFFFFF/mpc lock|r / |cFFFFFFFF/mpc unlock|r - " .. L["lock/unlock frames"])
        MPC:Print("  |cFFFFFFFF/mpc reset|r - " .. L["reset frame positions"])
        MPC:Print("  |cFFFFFFFF/mpc debug|r - toggle developer mode")
        MPC:Print("  |cFFFFFFFF/mpc test [pct]|r - simulate dungeon progress")
        MPC:Print("  |cFFFFFFFF/mpc settime <mapID> <minutes>|r - override dungeon time limit")
        MPC:Print("  |cFFFFFFFF/mpc settime list|r - list current time-limit overrides")
    end
end

function MPC:PrintDebugInfo()
    local mapID = MPC.Util:GetCurrentMapID()
    local instanceName = GetInstanceInfo()
    local inMP = MPC.Util:IsInMythicPlus()

    self:Print("--- Debug Info ---")
    self:Print("  Challenge Map ID:", mapID or "none")
    self:Print("  Instance:", instanceName or "none")
    self:Print("  In Mythic+:", tostring(inMP))
    self:Print("  API: GetUnitCriteriaProgressValues:", (C_ScenarioInfo and C_ScenarioInfo.GetUnitCriteriaProgressValues) and "available" or "MISSING")

    if mapID and C_ChallengeMode and C_ChallengeMode.GetMapUIInfo then
        local name, _, apiLimit = C_ChallengeMode.GetMapUIInfo(mapID)
        local override = MPC.db and MPC.db.keystoneTimer
            and MPC.db.keystoneTimer.timeLimitOverrides
            and MPC.db.keystoneTimer.timeLimitOverrides[mapID]
        local apiSecs  = (type(apiLimit) == "number") and apiLimit or 0
        self:Print(string.format("  Time limit: %s -> API=%ds (%dm %ds)%s",
            tostring(name), apiSecs, math.floor(apiSecs / 60), apiSecs % 60,
            override and string.format("  OVERRIDE=%ds (%dm)", override, math.floor(override / 60 + 0.5)) or ""))
    end

    if C_ScenarioInfo and C_ScenarioInfo.GetScenarioStepInfo then
        local step = C_ScenarioInfo.GetScenarioStepInfo()
        if step and step.numCriteria and not issecretvalue(step.numCriteria) then
            self:Print(string.format("  Scenario criteria count: %d", step.numCriteria))
            for i = 1, step.numCriteria do
                local c = C_ScenarioInfo.GetCriteriaInfo(i)
                if c then
                    local desc   = issecretvalue(c.description)    and "(SECRET)" or tostring(c.description)
                    local qStr   = issecretvalue(c.quantityString) and "(SECRET)" or tostring(c.quantityString)
                    local qtyStr = issecretvalue(c.quantity)       and "(SECRET)" or tostring(c.quantity)
                    local totStr = issecretvalue(c.totalQuantity)  and "(SECRET)" or tostring(c.totalQuantity)
                    self:Print(string.format("    [%d] %s  isWP=%s  qty=%s  tot=%s  qStr=%s",
                        i, desc, tostring(c.isWeightedProgress), qtyStr, totStr, qStr))
                end
            end
        end
    end

    if UnitExists("target") then
        self:Print("  --- Target ---")
        local guid = UnitGUID("target")
        self:Print("    GUID:", (guid and issecretvalue(guid)) and "(SECRET)" or (guid or "nil"))
        self:Print("    UnitToken: target")

        local info = MPC.Util:GetUnitForcesInfo("target")
        if info then
            self:Print("    Forces value:  ", issecretvalue(info.value)   and "(SECRET)" or tostring(info.value))
            self:Print("    Forces percent:", issecretvalue(info.percent) and "(SECRET)" or tostring(info.percent))
            self:Print("    Forces pctStr: ", issecretvalue(info.pctStr)  and "(SECRET)" or tostring(info.pctStr))
        else
            self:Print("    Forces: nil (not in M+ or unit has no forces value)")
        end
    else
        self:Print("  No target")
    end

    local completed = MPC.Util:GetCompletedPercent()
    self:Print("  Completed:", string.format("%.2f%%", completed))
    self:Print("--- End Debug ---")
end
