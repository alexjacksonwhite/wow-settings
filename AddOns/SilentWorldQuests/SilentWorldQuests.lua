-- Silent World Quests Addon
local SilentWorldQuests = {}
SilentWorldQuests.originalObjectiveTrackerUpdate = nil
SilentWorldQuests.originalTalkingHeadFrame_Show = nil

-- Function to keep the Objective Tracker update function disabled
local function DisableObjectiveTrackerUpdate()
    if ObjectiveTracker_Update then
        SilentWorldQuests.originalObjectiveTrackerUpdate = ObjectiveTracker_Update
        ObjectiveTracker_Update = function() end -- Overwrite with an empty function to prevent updates
    end
end

-- Function to override Talking Head's Show method
local function DisableTalkingHead()
    if TalkingHeadFrame and TalkingHeadFrame.Show then
        TalkingHeadFrame:UnregisterEvent("TALKINGHEAD_REQUESTED") -- Prevents the event from triggering
        SilentWorldQuests.originalTalkingHeadFrame_Show = TalkingHeadFrame.Show
        TalkingHeadFrame.Show = function() end -- Prevent the Talking Head from showing
    end
end

-- Function to persistently disable popups on zone change and tracker update
local function OnZoneOrTrackerUpdate()
    DisableObjectiveTrackerUpdate() -- Re-disable the popups whenever a zone or tracker update occurs
    DisableTalkingHead() -- Ensure Talking Head stays disabled
end

-- Initialize the addon
local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        local message = "|cffffd700Silent World Quests:|r |cff32cd32Popups and Talking Head are permanently disabled.|r"
        print(message)
        -- Disable the popups and Talking Head on login
        DisableObjectiveTrackerUpdate()
        DisableTalkingHead()
        -- Register events to listen for zone changes and objective updates
        self:RegisterEvent("ZONE_CHANGED")
        self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
        self:RegisterEvent("QUEST_LOG_UPDATE")
        self:RegisterEvent("QUEST_POI_UPDATE")
        self:RegisterEvent("TALKINGHEAD_REQUESTED") -- Listen for Talking Head events directly
    end

    -- Reapply the disabling logic on zone changes, quest log updates, or Talking Head requests
    if event == "ZONE_CHANGED" or event == "ZONE_CHANGED_NEW_AREA" or event == "QUEST_LOG_UPDATE" or event == "QUEST_POI_UPDATE" or event == "TALKINGHEAD_REQUESTED" then
        OnZoneOrTrackerUpdate()
    end
end)

frame:RegisterEvent("PLAYER_LOGIN")















