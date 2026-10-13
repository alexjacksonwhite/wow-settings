-- Cull: Notice Container
-- One shared stack for persistent screen-center notices. Features hand it content;
-- it owns position, font sizing, stacking order and dismissal. Nothing here is
-- secure or protected, so notices behave the same in and out of combat.
--
--   local notice = CullNotices.Create("mount-equipment", { priority = 20, dismissible = true })
--   notice:SetContent({
--     { text = "NO MOUNT EQUIPMENT APPLIED", style = "header" },
--     { text = "Saddlechute", style = "item", itemID = 168427 },
--   })
--   notice:Show()

local LAYOUT = {
  yOffsetRatio  = 0.26,
  noticeGapRate = 0.020,
  lineGapRatio  = 0.005,
}

local STYLES = {
  header = { fontSizeRatio = 0.040, color = { 1, 0.8, 0 } },
  item   = { fontSizeRatio = 0.022, color = { 1, 1, 1 } },
  hint   = { fontSizeRatio = 0.016, color = { 0.6, 0.6, 0.6 } },
}

local DEFAULT_STYLE = "header"
-- Line height comes from the font size rather than GetStringHeight, which can
-- read stale in the same frame as a SetText and collapse the stack.
local LINE_HEIGHT_RATIO = 1.3
local FRAME_LEVEL = 500
local CLOSE_BUTTON_RATIO = 0.9
local CLOSE_BUTTON_GAP = 2

local container = CreateFrame("Frame", "CullNoticesContainer", UIParent)
container:SetFrameStrata("HIGH")
container:SetFrameLevel(FRAME_LEVEL)
-- Deliberately mouse-transparent. Only individual notices take clicks, and only
-- over their own text, so the stack never swallows clicks on the world.
container:EnableMouse(false)
container:SetSize(1, 1)

-- Deliberately NOT in UISpecialFrames. CloseSpecialWindows fires while the game
-- closes its own windows (entering combat, for one), which would hide notices
-- that are meant to persist.

local notices = {}
local registrationCounter = 0

local function StyleFor(name)
  return STYLES[name] or STYLES[DEFAULT_STYLE]
end

local function FontSize(ratio)
  return math.max(1, math.floor(ratio * UIParent:GetHeight() + 0.5))
end

local Notice = {}
Notice.__index = Notice

local function LayoutNotice(notice)
  local lineGap = LAYOUT.lineGapRatio * UIParent:GetHeight()
  local width, height = 0, 0

  for index, line in ipairs(notice.lines) do
    local style = StyleFor(line.style)
    local size = FontSize(style.fontSizeRatio)
    line.text:SetFont(STANDARD_TEXT_FONT, size, "OUTLINE")
    line.text:SetTextColor(style.color[1], style.color[2], style.color[3], 1)

    local w = math.max(math.ceil(line.text:GetStringWidth()), size)
    local h = math.ceil(size * LINE_HEIGHT_RATIO)
    line.frame:SetSize(w, h)
    line.frame:ClearAllPoints()
    line.frame:SetPoint("TOP", notice.frame, "TOP", 0, -height)

    height = height + h + (index < #notice.lines and lineGap or 0)
    width = math.max(width, w)
  end

  notice.frame:SetSize(math.max(width, 1), math.max(height, 1))

  if notice.closeButton then
    local size = FontSize(STYLES.header.fontSizeRatio) * CLOSE_BUTTON_RATIO
    notice.closeButton:SetSize(size, size)
  end
end

local function Relayout()
  local shown = {}
  for _, notice in ipairs(notices) do
    if notice.shown then shown[#shown + 1] = notice end
  end

  table.sort(shown, function(a, b)
    if a.priority ~= b.priority then return a.priority < b.priority end
    return a.order < b.order
  end)

  local h = UIParent:GetHeight()
  local gap = LAYOUT.noticeGapRate * h
  local y, width = 0, 0

  for index, notice in ipairs(shown) do
    LayoutNotice(notice)
    notice.frame:ClearAllPoints()
    notice.frame:SetPoint("TOP", container, "TOP", 0, -y)
    y = y + notice.frame:GetHeight() + (index < #shown and gap or 0)
    width = math.max(width, notice.frame:GetWidth())
  end

  container:SetSize(math.max(width, 1), math.max(y, 1))
  container:ClearAllPoints()
  container:SetPoint("TOP", UIParent, "CENTER", 0, LAYOUT.yOffsetRatio * h)
end

local function Dismiss(notice)
  notice:Hide()
  if notice.onDismiss then notice.onDismiss(notice) end
end

local function AttachDismissHandlers(notice, frame)
  frame:EnableMouse(true)
  frame:SetScript("OnMouseUp", function(_, button)
    if button == "RightButton" then Dismiss(notice) end
  end)
end

local function AttachTooltip(frame, itemID)
  C_Item.RequestLoadItemDataByID(itemID)
  frame:EnableMouse(true)
  frame:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(itemID)
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", GameTooltip_Hide)
end

-- Lines are pooled rather than recreated: SetContent runs on every equipment
-- change for some callers, and orphaned frames are never collected.
local function AcquireLine(notice, index)
  local line = notice.pool[index]
  if line then return line end

  local lineFrame = CreateFrame("Frame", nil, notice.frame)
  lineFrame:SetFrameLevel(notice.frame:GetFrameLevel() + 1)

  local text = lineFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
  text:SetPoint("CENTER")
  text:SetJustifyH("CENTER")
  text:SetJustifyV("MIDDLE")

  line = { frame = lineFrame, text = text }
  notice.pool[index] = line
  return line
end

function Notice:SetContent(spec)
  wipe(self.lines)

  for index, entry in ipairs(spec) do
    local line = AcquireLine(self, index)
    line.style = entry.style
    line.text:SetText(entry.text)

    line.frame:EnableMouse(false)
    line.frame:SetScript("OnEnter", nil)
    line.frame:SetScript("OnLeave", nil)
    line.frame:SetScript("OnMouseUp", nil)

    if entry.itemID then
      AttachTooltip(line.frame, entry.itemID)
      -- A mouse-enabled line would otherwise eat the right-click meant for the notice.
      if self.dismissible then AttachDismissHandlers(self, line.frame) end
    end

    line.frame:Show()
    self.lines[#self.lines + 1] = line
  end

  for index = #spec + 1, #self.pool do
    self.pool[index].frame:Hide()
  end

  if self.shown then Relayout() end
end

function Notice:Show()
  if self.shown then return end
  self.shown = true
  self.frame:Show()
  Relayout()
end

function Notice:Hide()
  if not self.shown then return end
  self.shown = false
  self.frame:Hide()
  Relayout()
end

function Notice:IsShown()
  return self.shown
end

CullNotices = {}

function CullNotices.Create(key, opts)
  opts = opts or {}
  registrationCounter = registrationCounter + 1

  local frame = CreateFrame("Frame", nil, container)
  frame:SetFrameLevel(container:GetFrameLevel() + 1)
  frame:Hide()

  local notice = setmetatable({
    key         = key,
    priority    = opts.priority or 100,
    order       = registrationCounter,
    dismissible = opts.dismissible or false,
    onDismiss   = opts.onDismiss,
    frame       = frame,
    lines       = {},
    pool        = {},
    shown       = false,
  }, Notice)

  if notice.dismissible then
    AttachDismissHandlers(notice, frame)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPLEFT", frame, "TOPRIGHT", CLOSE_BUTTON_GAP, 0)
    close:SetFrameLevel(frame:GetFrameLevel() + 2)
    close:SetScript("OnClick", function() Dismiss(notice) end)
    notice.closeButton = close
  end

  notices[#notices + 1] = notice
  return notice
end

local relayout = CreateFrame("Frame")
relayout:RegisterEvent("UI_SCALE_CHANGED")
relayout:RegisterEvent("DISPLAY_SIZE_CHANGED")
relayout:SetScript("OnEvent", Relayout)
-- GENERATED, edit src/modules/notices.lua
