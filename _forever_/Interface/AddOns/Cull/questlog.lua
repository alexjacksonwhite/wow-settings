-- Cull/questlog.lua
-- Warns when quest log is nearly full (3 or fewer slots remaining)

local SLOTS_REMAINING_WARNING = 3

-- All of this is quest log work, so sit out where the namespace is missing.
if not C_QuestLog then return end

local hasAccountQuest = C_QuestLog.IsAccountQuest ~= nil

local function GetStandardQuestCount()
  local count = 0
  local numEntries = C_QuestLog.GetNumQuestLogEntries()
  for i = 1, numEntries do
    local info = C_QuestLog.GetInfo(i)
    if info and not info.isHeader and not info.isHidden
       and not (hasAccountQuest and C_QuestLog.IsAccountQuest(info.questID)) then
      count = count + 1
    end
  end
  return count
end

local function CheckQuestLogCapacity(threshold)
  local count = GetStandardQuestCount()
  local max = C_QuestLog.GetMaxNumQuestsCanAccept()
  local remaining = max - count
  if remaining <= (threshold or SLOTS_REMAINING_WARNING) then
    local color = remaining <= 0 and CullColors.red or CullColors.warn
    CullPrint("Quests: " .. count .. "/" .. max, color)
  end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("QUEST_ACCEPTED")
ev:RegisterEvent("QUEST_REMOVED")
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_ENTERING_WORLD" then
    C_Timer.After(2, CheckQuestLogCapacity)
  else
    CheckQuestLogCapacity()
  end
end)

-- A full log rejects the accept server side, so QUEST_ACCEPTED never fires.
if AcceptQuest then
  hooksecurefunc("AcceptQuest", function() CheckQuestLogCapacity(0) end)
end

-- Slash command: /cull questlog — dumps all quest data to SavedVariables
SLASH_CULLQUEST1 = "/cullquest"
SlashCmdList["CULLQUEST"] = function()
  local quests = {}
  for i = 1, C_QuestLog.GetNumQuestLogEntries() do
    local info = C_QuestLog.GetInfo(i)
    if info and not info.isHeader then
      local tag = C_QuestLog.GetQuestTagInfo(info.questID)
      quests[#quests + 1] = {
        questLogIndex = i,
        questID = info.questID,
        title = info.title,
        level = info.level,
        difficultyLevel = info.difficultyLevel,
        frequency = info.frequency,
        questClassification = info.questClassification,
        campaignID = info.campaignID,
        isHidden = info.isHidden,
        isTask = info.isTask,
        isBounty = info.isBounty,
        isStory = info.isStory,
        isScaling = info.isScaling,
        isAutoComplete = info.isAutoComplete,
        isInternalOnly = info.isInternalOnly,
        isAccountQuest = hasAccountQuest and C_QuestLog.IsAccountQuest(info.questID) or false,
        isComplete = C_QuestLog.IsComplete(info.questID),
        isFailed = C_QuestLog.IsFailed(info.questID),
        isWorldQuest = C_QuestLog.IsWorldQuest(info.questID),
        tagName = tag and tag.tagName or nil,
        tagID = tag and tag.tagID or nil,
      }
    end
  end
  CullQuestDump = quests
  CullPrint("Dumped " .. #quests .. " quests to SavedVariables. /reload to flush.")
end

-- Feature Registry
table.insert(CullFeatures, {
  module = "QuestLog",
  label = "Quest Log Warning",
  description = "Warns when quest log has 3 or fewer slots remaining",
})
-- GENERATED, edit src/modules/questlog.lua
