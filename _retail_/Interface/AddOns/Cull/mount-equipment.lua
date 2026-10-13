-- Cull: Mount Equipment Reminder
-- Mount equipment unlocks at level 10 and is easy to never notice. Tells the
-- player once per session, at login or the moment they hit the unlock level,
-- that the slot is empty. Dismiss with the X or a right-click.
--
-- Session only by design: dismissing does not persist, so a fresh login on a
-- character with an empty slot says it again.

-- The full roster. Mount equipment shipped in Battle for Azeroth and no items
-- have been added since.
local EQUIPMENT_ITEMS = {
  { itemID = 168419, name = "Comfortable Rider's Barding" },
  { itemID = 168412, name = "Light-Step Hoofplates" },
  { itemID = 168417, name = "Inflatable Mount Shoes" },
  { itemID = 168427, name = "Saddlechute" },
}

local HEADER_TEXT = "NO MOUNT EQUIPMENT APPLIED"
local HINT_TEXT = "right-click or X to dismiss"
local NOTICE_PRIORITY = 20
local LOGIN_CHECK_DELAY = 2

local notice
local firedThisSession = false

local function BuildContent()
  local content = { { text = HEADER_TEXT, style = "header" } }
  for _, item in ipairs(EQUIPMENT_ITEMS) do
    content[#content + 1] = { text = item.name, style = "item", itemID = item.itemID }
  end
  content[#content + 1] = { text = HINT_TEXT, style = "hint" }
  return content
end

local function EnsureNotice()
  if notice then return notice end
  notice = CullNotices.Create("mount-equipment", {
    priority = NOTICE_PRIORITY,
    dismissible = true,
  })
  notice:SetContent(BuildContent())
  return notice
end

local function SlotIsEmptyAndUnlocked()
  if not C_PlayerInfo.CanPlayerUseMountEquipment() then return false end
  return C_MountJournal.GetAppliedMountEquipmentID() == nil
end

local function ShowReminder()
  EnsureNotice():Show()
end

-- Both triggers are one-shot: once the reminder has fired for this session it
-- never comes back, whether the player dismissed it or not.
local function TryShow()
  if firedThisSession then return end
  if not SlotIsEmptyAndUnlocked() then return end
  firedThisSession = true
  ShowReminder()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("MOUNT_EQUIPMENT_APPLY_RESULT")
ev:SetScript("OnEvent", function(self, event, arg1)
  if event == "PLAYER_ENTERING_WORLD" then
    local isInitialLogin = arg1
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    if not isInitialLogin then return end
    -- Equipment state is not warm on the first frame after login.
    C_Timer.After(LOGIN_CHECK_DELAY, TryShow)
  elseif event == "PLAYER_LEVEL_UP" then
    local level = arg1
    if level and level >= C_MountJournal.GetMountEquipmentUnlockLevel() then
      TryShow()
    end
  elseif event == "MOUNT_EQUIPMENT_APPLY_RESULT" then
    if notice and notice:IsShown() and not SlotIsEmptyAndUnlocked() then
      notice:Hide()
    end
  end
end)

-- Verification aid: forces the reminder up regardless of state, so testing does
-- not need a character sitting at the unlock level with an empty slot.
SLASH_CULLMOUNTEQ1 = "/cullmounteq"
SlashCmdList["CULLMOUNTEQ"] = function()
  local n = EnsureNotice()
  if n:IsShown() then n:Hide() else n:Show() end
end

table.insert(CullFeatures, {
  module = "Mount Equipment",
  label = "Empty Slot Reminder",
  description = "Names the four mount equipment items once at login or on reaching the unlock level",
})
-- GENERATED, edit src/modules/mount-equipment.lua
