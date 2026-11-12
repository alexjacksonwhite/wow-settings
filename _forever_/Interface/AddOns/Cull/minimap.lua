-- Cull/minimap.lua
-- Forever only: adds Target and Focus to the minimap tracking menu and keeps them on per character

local FILTER_KEYS = { "Target", "Focus" }
local DEFAULT_ON = { Target = true }
local SHOW_ALL_CVAR = "minimapTrackingShowAll"
local MENU_TAG = "MENU_MINIMAP_TRACKING"
local REAPPLY_DELAY = 3
local ICON_SIZE = 20
local ROW_PADDING = 60

if not (Menu and Menu.ModifyMenu and C_Minimap and C_Minimap.SetTracking and Enum.MinimapTrackingFilter) then return end

local function ShowAll()
  return C_CVar.GetCVarBool(SHOW_ALL_CVAR)
end

local function FindIndex(key)
  local filterID = Enum.MinimapTrackingFilter[key]
  for index = 1, C_Minimap.GetNumTrackingTypes() do
    local filter = C_Minimap.GetTrackingFilter(index)
    if filter and filter.filterID == filterID then return index end
  end
end

local function IsActive(key)
  local index = FindIndex(key)
  local info = index and C_Minimap.GetTrackingInfo(index)
  return info ~= nil and info.active == true
end

local function SetActive(key, active)
  local index = FindIndex(key)
  if index and IsActive(key) ~= active then C_Minimap.SetTracking(index, active) end
end

local function Apply()
  if ShowAll() or not CullMinimapDB then return end
  for _, key in ipairs(FILTER_KEYS) do
    if CullMinimapDB[key] ~= nil then SetActive(key, CullMinimapDB[key]) end
  end
end

local function Toggle(key)
  CullMinimapDB[key] = not IsActive(key)
  SetActive(key, CullMinimapDB[key])
end

local function AddCheckbox(rootDescription, key, info)
  local checkbox = rootDescription:CreateCheckbox(info.name, IsActive, Toggle, key)
  checkbox:AddInitializer(function(button)
    local icon = button:AttachTexture()
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("RIGHT")
    icon:SetTexture(info.texture)
    button.fontString:SetPoint("RIGHT", icon, "LEFT")
    return button.fontString:GetUnboundedStringWidth() + ROW_PADDING, ICON_SIZE
  end)
end

Menu.ModifyMenu(MENU_TAG, function(_, rootDescription)
  if ShowAll() or not CullMinimapDB then return end
  local entries = {}
  for _, key in ipairs(FILTER_KEYS) do
    local index = FindIndex(key)
    if index then table.insert(entries, { key = key, info = C_Minimap.GetTrackingInfo(index) }) end
  end
  if #entries == 0 then return end
  rootDescription:CreateDivider()
  for _, entry in ipairs(entries) do AddCheckbox(rootDescription, entry.key, entry.info) end
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
  CullMinimapDB = CullMinimapDB or {}
  for key, value in pairs(DEFAULT_ON) do
    if CullMinimapDB[key] == nil then CullMinimapDB[key] = value end
  end
  Apply()
  C_Timer.After(REAPPLY_DELAY, Apply)
end)

table.insert(CullFeatures, {
  module = "Minimap",
  label = "Minimap Target and Focus",
  description = "Adds Target and Focus to the minimap tracking menu and keeps them on for each character",
})
-- GENERATED, edit src/modules/minimap.lua
