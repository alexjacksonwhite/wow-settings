-- Cull/questlog.lua
-- Warns when quest log is nearly full (3 or fewer slots remaining), and puts a gold coin on the quest reward choice that
-- sells for the most: one coin, first on a tie, none with fewer than two choices.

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

-- ============
-- Best reward coin
-- ============
local REWARD_CHOICE = "choice"
local MIN_CHOICES = 2
local ITEM_INFO_SELL_PRICE_INDEX = 11
local COIN_ATLAS = "bags-junkcoin"
local COIN_TEXTURE = "Interface\\MoneyFrame\\UI-GoldIcon"
local COIN_SIZE = 20
local COIN_OFFSET = 2
local COIN_SUBLEVEL = 7
local QUEST_UI_ADDON = "Blizzard_UIPanels_Game"

local rewardsPending = false

-- The quest log hands out item IDs directly, the turn-in window only links.
local function ChoiceRef(button, linkOf)
  local index = button:GetID()
  if QuestInfoFrame.questLog and GetQuestLogChoiceInfo then
    local itemId = select(6, GetQuestLogChoiceInfo(index))
    if type(itemId) == "number" and not IsSecret(itemId) and itemId > 0 then return itemId end
  end
  return linkOf(REWARD_CHOICE, index)
end

-- GetItemInfo alone does not always queue the load for a quest reward, so ask for it by ID.
local function RequestItem(ref)
  local itemId = type(ref) == "number" and ref or C_Item.GetItemInfoInstant and C_Item.GetItemInfoInstant(ref)
  if itemId and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemId) end
end

-- Nil while the item or its price has not loaded, so a late item cannot leave the coin on the wrong choice.
local function ChoiceValue(button, linkOf)
  local ref = ChoiceRef(button, linkOf)
  if not ref then return nil end
  if IsSecret(ref) then return 0 end
  local price = select(ITEM_INFO_SELL_PRICE_INDEX, C_Item.GetItemInfo(ref))
  if IsSecret(price) then return 0 end
  if type(price) ~= "number" then
    RequestItem(ref)
    return nil
  end
  return price * (tonumber(button.count) or 1)
end

local function SetCoin(button, shown)
  local coin = button.CullBestCoin
  if not coin then
    if not shown then return end
    coin = button:CreateTexture(nil, "OVERLAY", nil, COIN_SUBLEVEL)
    coin:SetSize(COIN_SIZE, COIN_SIZE)
    coin:SetPoint("CENTER", button.Icon or button, "TOPRIGHT", -COIN_OFFSET, -COIN_OFFSET)
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(COIN_ATLAS) then
      coin:SetAtlas(COIN_ATLAS)
    else
      coin:SetTexture(COIN_TEXTURE)
    end
    button.CullBestCoin = coin
  end
  coin:SetShown(shown)
end

local function MarkBestReward()
  local rewards = QuestInfoFrame and QuestInfoFrame.rewardsFrame
  local buttons = rewards and rewards.RewardButtons
  if not buttons then return end
  local linkOf = QuestInfoFrame.questLog and GetQuestLogItemLink or GetQuestItemLink

  local choices, best, bestValue, pending = 0, nil, 0, false
  for _, button in ipairs(buttons) do
    ---@diagnostic disable-next-line: undefined-field
    if button.type == REWARD_CHOICE and button:IsShown() then
      choices = choices + 1
      local value = ChoiceValue(button, linkOf)
      CullLog("quest", "choice %s value=%s", button:GetID(), value)
      if not value then
        pending = true
      elseif value > bestValue then
        best, bestValue = button, value
      end
    end
  end
  rewardsPending = pending
  local mark = choices >= MIN_CHOICES and not pending
  CullLog("quest", "mark: questLog=%s choices=%s pending=%s coin=%s value=%s", QuestInfoFrame.questLog, choices, pending, mark and best ~= nil, bestValue)
  for _, button in ipairs(buttons) do SetCoin(button, mark and button == best) end
end

if GetQuestItemLink and C_Item and C_Item.GetItemInfo then
  -- Blizzard's quest templates keep their own reference to QuestInfo_ShowRewards, so hooking it by name never fires.
  local function InstallRewardHook()
    CullLog("quest", "install hook, QuestInfo_Display=%s", QuestInfo_Display ~= nil)
    if QuestInfo_Display then hooksecurefunc("QuestInfo_Display", MarkBestReward) end
  end
  if QuestInfo_Display then
    InstallRewardHook()
  else
    EventUtil.ContinueOnAddOnLoaded(QUEST_UI_ADDON, InstallRewardHook)
  end

  local itemEvents = CreateFrame("Frame")
  for _, event in ipairs({ "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT", "QUEST_ITEM_UPDATE" }) do
    CullRegisterEvent(itemEvents, event)
  end
  itemEvents:SetScript("OnEvent", function(_, event)
    CullLog("quest", "item event %s, pending=%s", event, rewardsPending)
    if rewardsPending then MarkBestReward() end
  end)

  CullQuestRewards = { Mark = MarkBestReward }
end

-- Feature Registry
table.insert(CullFeatures, {
  module = "QuestLog",
  label = "Quest Log Warning",
  description = "Warns when quest log has 3 or fewer slots remaining",
})

table.insert(CullFeatures, {
  module = "QuestLog",
  label = "Best quest reward",
  description = "Marks the quest reward choice with the highest vendor sell price with a gold coin",
})
-- GENERATED, edit src/modules/questlog.lua
