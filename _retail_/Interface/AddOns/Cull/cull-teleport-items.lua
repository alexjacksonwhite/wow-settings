-- cull-teleport-items.lua
-- Persistent center-screen warning when a teleport item is equipped.
-- Works in combat, out of combat, dungeons — no taint (read-only equipment check).

local SLOT = {
  HEAD     = 1,
  NECK     = 2,
  SHOULDER = 3,
  SHIRT    = 4,
  CHEST    = 5,
  WAIST    = 6,
  LEGS     = 7,
  FEET     = 8,
  WRIST    = 9,
  HAND     = 10,
  FINGER1  = 11,
  FINGER2  = 12,
  TRINKET1 = 13,
  TRINKET2 = 14,
  BACK     = 15,
  MAINHAND = 16,
  OFFHAND  = 17,
  RANGED   = 18,
  TABARD   = 19,
}

-- Lookup: itemID -> {slots, label}
local TELEPORT_ITEMS = {
  -- Horde guild cloaks
  [65274] = { slots = {SLOT.BACK}, label = "Cloak of Coordination" },
  [63207] = { slots = {SLOT.BACK}, label = "Wrap of Unity" },
  [63353] = { slots = {SLOT.BACK}, label = "Shroud of Cooperation" },
  -- Alliance guild cloaks
  [65360] = { slots = {SLOT.BACK}, label = "Cloak of Coordination" },
  [63206] = { slots = {SLOT.BACK}, label = "Wrap of Unity" },
  [63352] = { slots = {SLOT.BACK}, label = "Shroud of Cooperation" },
  -- Other
  [40586] = { slots = {SLOT.FINGER1, SLOT.FINGER2}, label = "Band of the Kirin Tor" },
}

-- Build reverse: slot -> { [itemID] = label }
local WATCHED_SLOTS = {}
for itemID, info in pairs(TELEPORT_ITEMS) do
  for _, slot in ipairs(info.slots) do
    WATCHED_SLOTS[slot] = WATCHED_SLOTS[slot] or {}
    WATCHED_SLOTS[slot][itemID] = info.label
  end
end

-- UI: persistent center-screen warning (created lazily).
-- Sizes are ratios of UIParent height so layout stays consistent across
-- resolutions and custom uiScale values.
local TELEPORT_WARNING = {
  yOffsetRatio   = 0.26,
  widthRatio     = 0.8,
  fontSizeRatio  = 0.04,
  color          = { 1, 0.8, 0 },
}

local warning

local function LayoutWarning(f)
  local cfg = TELEPORT_WARNING
  local h = UIParent:GetHeight()
  local w = UIParent:GetWidth()
  local fontSize = math.floor(cfg.fontSizeRatio * h + 0.5)

  f:SetSize(w * cfg.widthRatio, fontSize + 20)
  f:ClearAllPoints()
  f:SetPoint("CENTER", UIParent, "CENTER", 0, cfg.yOffsetRatio * h)
  f.text:SetFont(STANDARD_TEXT_FONT, fontSize, "OUTLINE")
end

local function EnsureWarning()
  if warning then return warning end
  local cfg = TELEPORT_WARNING

  local f = CreateFrame("Frame", nil, UIParent)
  f:SetFrameStrata("HIGH")
  f:SetFrameLevel(500)

  local t = f:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
  t:SetPoint("CENTER")
  t:SetJustifyH("CENTER")
  t:SetJustifyV("MIDDLE")
  t:SetTextColor(cfg.color[1], cfg.color[2], cfg.color[3], 1)
  f.text = t

  LayoutWarning(f)

  local relayout = CreateFrame("Frame")
  relayout:RegisterEvent("UI_SCALE_CHANGED")
  relayout:RegisterEvent("DISPLAY_SIZE_CHANGED")
  relayout:SetScript("OnEvent", function() LayoutWarning(f) end)

  f:Hide()
  warning = f
  return f
end

local function CheckEquipped()
  for slot, items in pairs(WATCHED_SLOTS) do
    local equipped = GetInventoryItemID("player", slot)
    if equipped and items[equipped] then
      local f = EnsureWarning()
      f.text:SetText("TELEPORT ITEM EQUIPPED: " .. items[equipped])
      f:Show()
      return
    end
  end
  if warning then warning:Hide() end
end

-- Events
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
ev:SetScript("OnEvent", function(_, event, equipmentSlot)
  if event == "PLAYER_EQUIPMENT_CHANGED" then
    if WATCHED_SLOTS[equipmentSlot] then
      CheckEquipped()
    end
  else
    CheckEquipped()
  end
end)

-- Feature registry
table.insert(CullFeatures, {
  module = "Teleport Items",
  label = "Teleport Item Warning",
  description = "Shows persistent center-screen warning when a teleport item is equipped",
})
