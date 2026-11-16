-- Cull/xpframe.lua: experience on the player frame, as a ring around the portrait and as a fill behind the name.
-- Each is its own flag in CullFlags (main.lua). The ring textures come from scripts/gen_xp_frame.py.
if not (CullFlags and (CullFlags.XPOnName or CullFlags.XPOnPortrait)) then return end
if not (UnitXP and UnitXPMax and GetXPExhaustion) then return end

local ON_NAME = CullFlags.XPOnName
local ON_PORTRAIT = CullFlags.XPOnPortrait

local TEXTURES = CullAddonPath .. "textures\\"
local RING_BAND = TEXTURES .. "xp_ring_band"
local RING_GROOVE = TEXTURES .. "xp_ring_groove"
local RING_BACK = TEXTURES .. "xp_ring_back"

local XP_COLOR = CullColors.plum
local RESTED_COLOR = CullColors.azure
local RING_XP_BASE_COLOR = CullColors.plum
local RING_SOFTEN_TOWARD = 0.5
local RING_XP_SOFTEN = 0.5

local function Soften(color, amount)
  return {
    color[1] + (RING_SOFTEN_TOWARD - color[1]) * amount,
    color[2] + (RING_SOFTEN_TOWARD - color[2]) * amount,
    color[3] + (RING_SOFTEN_TOWARD - color[3]) * amount,
  }
end

local RING_XP_COLOR = Soften(RING_XP_BASE_COLOR, RING_XP_SOFTEN)
local RING_RESTED_COLOR = CullColors.sky
local RING_TRACK_COLOR = CullColorAlpha(CullColors.bronze, 1)
local RING_BACK_COLOR = CullColors.shadow
local RESTED_ALPHA = 0.45
local TOOLTIP_TITLE_COLOR = CullColors.gold
local TOOLTIP_TEXT_COLOR = CullColors.white
local TOOLTIP_DIM_COLOR = CullColors.silver
local TOOLTIP_RESTED_COLOR = CullColors.ice
local TOOLTIP_ANCHOR = "ANCHOR_RIGHT"

local RING_PORTRAIT_SCALE = 1.4
local RING_HOVER_INNER = 0.8
local HOVER_POLL_SECONDS = 0.05
local ARC_SPAN_SECONDS = 1000
local ARC_MAX = 0.9999
local HOVER_LEVEL_BOOST = 20
local ARC_LEVEL_STEP = 1
local LOWER_STRATA = { LOW = "BACKGROUND", MEDIUM = "LOW", HIGH = "MEDIUM", DIALOG = "HIGH" }
local DEFAULT_LOWER_STRATA = "BACKGROUND"

-- The name box above the health bar, in art units from the top left of Cull's player frame art. Mirrors
-- scripts/gen_xp_frame.py: a box with a border, in the corner of a power of two texture, the fill inside it.
local ART_WIDTH = 198
local NAME_BOX = {
  texture = TEXTURES .. "xp_name_box", textureSize = { 256, 64 }, pixels = { 252, 39 },
  x = 70, y = 0, w = 126, h = 19.5, border = 2,
}
local PLATE = {
  x = NAME_BOX.x + NAME_BOX.border, y = -(NAME_BOX.y + NAME_BOX.border),
  w = NAME_BOX.w - 2 * NAME_BOX.border, h = NAME_BOX.h - 2 * NAME_BOX.border,
}
local BOX_LAYER = "BORDER"
local PLATE_LAYER = "ARTWORK"
local PLATE_RESTED_SUBLEVEL, PLATE_FILL_SUBLEVEL, PLATE_SHADE_SUBLEVEL = 0, 1, 2
local SHADE_TOP = { alpha = 0.38, height = 2.2 }
local SHADE_BOTTOM = { alpha = 0.18, height = 1.7 }

local PLACE_DELAYS = { 0, 1, 2 }
local PLAYED_RESTORE_SECONDS = 10
local PLAYED_REQUEST_DELAY = 2

local levelTime, levelTimeAt, mutedChats
local ringPlaced = false
local ring, catcher, plate, hover
local platePending = false
local built = false

local function Clamp(p)
  if p < 0 then return 0 end
  if p > ARC_MAX then return ARC_MAX end
  return p
end

-- Current experience, the rested bonus, or nil when the player earns none (level cap, XP turned off).
local function XPState()
  local max = UnitXPMax("player")
  if not max or max <= 0 then return nil end
  if IsXPUserDisabled and IsXPUserDisabled() then return nil end
  if GetMaxPlayerLevel and UnitLevel("player") >= GetMaxPlayerLevel() then return nil end
  return UnitXP("player"), max, GetXPExhaustion() or 0
end

-- Blue while any rested XP is banked, or the game says the player is rested.
local function IsRested(rested)
  return rested > 0 or (GetRestState ~= nil and GetRestState() == 1)
end

-- ============
-- Time at this level, asked of the game once without printing to chat
-- ============
local function RestorePlayedDisplay()
  for _, chat in ipairs(mutedChats or {}) do chat:RegisterEvent("TIME_PLAYED_MSG") end
  mutedChats = nil
end

-- Chat frames that show the played message sit this one request out; the global display function is left alone.
local function RequestPlayedQuietly()
  if not RequestTimePlayed or mutedChats then return end
  mutedChats = {}
  for i = 1, NUM_CHAT_WINDOWS or 0 do
    local chat = _G["ChatFrame" .. i]
    if chat and chat:IsEventRegistered("TIME_PLAYED_MSG") then
      chat:UnregisterEvent("TIME_PLAYED_MSG")
      mutedChats[#mutedChats + 1] = chat
    end
  end
  RequestTimePlayed()
  C_Timer.After(PLAYED_RESTORE_SECONDS, RestorePlayedDisplay)
end

local function OnTimePlayed(levelSeconds)
  levelTime, levelTimeAt = tonumber(levelSeconds), GetTime()
  if mutedChats then C_Timer.After(0, RestorePlayedDisplay) end
end

-- ============
-- Tooltip
-- ============
local function TooltipLines(cur, max, rested)
  local lines = {}
  local function add(text, color) lines[#lines + 1] = { text = text, color = color } end
  add(string.format("XP: %s / %s (%.1f%%)", BreakUpLargeNumbers(cur), BreakUpLargeNumbers(max), cur / max * 100),
    TOOLTIP_TEXT_COLOR)
  add(string.format("%s to level %d", BreakUpLargeNumbers(max - cur), UnitLevel("player") + 1), TOOLTIP_DIM_COLOR)
  if rested > 0 then
    add(string.format("Rested: %s (%.0f%% of level)", BreakUpLargeNumbers(rested), rested / max * 100),
      TOOLTIP_RESTED_COLOR)
  end
  if levelTime then
    add(string.format("Time at this level: %s", SecondsToTime(levelTime + (GetTime() - levelTimeAt), true)),
      TOOLTIP_DIM_COLOR)
  end
  return lines
end

local function ShowTooltip(owner)
  local cur, max, rested = XPState()
  if not cur then return end
  GameTooltip:SetOwner(owner, TOOLTIP_ANCHOR)
  GameTooltip:SetText("Experience", unpack(TOOLTIP_TITLE_COLOR))
  for _, line in ipairs(TooltipLines(cur, max, rested)) do
    GameTooltip:AddLine(line.text, unpack(line.color))
  end
  GameTooltip:Show()
end

-- ============
-- Ring around the portrait: a paused cooldown swipe drawn with the band texture, so the arc is smooth
-- ============
local function MakeArc(parent, color, alpha)
  local cd = CreateFrame("Cooldown", nil, parent)
  cd:SetAllPoints()
  ---@diagnostic disable-next-line: missing-parameter
  cd:SetSwipeTexture(RING_BAND)
  cd:SetSwipeColor(color[1], color[2], color[3], alpha)
  cd:SetDrawEdge(false)
  if cd.SetDrawBling then cd:SetDrawBling(false) end
  cd:SetHideCountdownNumbers(true)
  cd:SetReverse(true)
  if cd.SetUseCircularEdge then cd:SetUseCircularEdge(true) end
  cd.noCooldownCount = true
  return cd
end

local function SetArc(cd, p, color, alpha)
  p = Clamp(p)
  if p <= 0 then cd:Hide(); return end
  cd:SetSwipeColor(color[1], color[2], color[3], alpha)
  cd:Show()
  cd:SetCooldown(GetTime() - ARC_SPAN_SECONDS * p, ARC_SPAN_SECONDS)
  if cd.Pause then cd:Pause() end
end

-- The ring sits behind the player frame and the frame would swallow the mouse, so an invisible frame on top
-- only takes it while the cursor is on the ring's band, leaving the portrait its own tooltip and clicks.
local function MakeCatcher()
  local f = CreateFrame("Frame", nil, PlayerFrame)
  f.elapsed = 0
  f.on = false
  f:SetScript("OnEnter", function(self) ShowTooltip(self) end)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)
  f:SetScript("OnUpdate", function(self, dt)
    self.elapsed = self.elapsed + dt
    if self.elapsed < HOVER_POLL_SECONDS then return end
    self.elapsed = 0
    local cx, cy = self:GetCenter()
    if not cx then return end
    local scale = self:GetEffectiveScale()
    local mx, my = GetCursorPosition()
    local distance = math.sqrt((mx / scale - cx) ^ 2 + (my / scale - cy) ^ 2)
    local radius = self:GetWidth() / 2
    local on = distance >= radius * RING_HOVER_INNER and distance <= radius
    if on ~= self.on then
      self.on = on
      self:SetMouseMotionEnabled(on)
      if not on and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
  end)
  return f
end

local function BuildRing()
  local f = CreateFrame("Frame", nil, UIParent)
  f:Hide()
  f.back = f:CreateTexture(nil, "BACKGROUND")
  f.back:SetAllPoints()
  f.back:SetTexture(RING_BACK)
  f.back:SetVertexColor(unpack(RING_BACK_COLOR))
  f.track = f:CreateTexture(nil, "BORDER")
  f.track:SetAllPoints()
  f.track:SetTexture(RING_GROOVE)
  f.track:SetVertexColor(unpack(RING_TRACK_COLOR))
  f.rested = MakeArc(f, RING_RESTED_COLOR, RESTED_ALPHA)
  f.fill = MakeArc(f, RING_XP_COLOR, 1)
  ring = f
  catcher = MakeCatcher()
  catcher:Hide()
end

local function GetPortrait()
  local container = PlayerFrame and PlayerFrame.PlayerFrameContainer
  ---@diagnostic disable-next-line: undefined-field
  return (container and container.PlayerPortrait) or _G.PlayerPortrait
end

local function PlaceRing()
  local portrait = GetPortrait()
  if not portrait then return false end
  local size = portrait:GetWidth() * RING_PORTRAIT_SCALE * portrait:GetEffectiveScale() / UIParent:GetEffectiveScale()
  ring:SetParent(UIParent)
  ring:ClearAllPoints()
  ring:SetSize(size, size)
  ring:SetPoint("CENTER", portrait, "CENTER")
  ring:SetFrameStrata(LOWER_STRATA[PlayerFrame:GetFrameStrata()] or DEFAULT_LOWER_STRATA)
  ring:SetFrameLevel(math.max(0, PlayerFrame:GetFrameLevel()))
  ring.rested:SetFrameLevel(ring:GetFrameLevel() + ARC_LEVEL_STEP)
  ring.fill:SetFrameLevel(ring:GetFrameLevel() + 2 * ARC_LEVEL_STEP)
  catcher:SetParent(PlayerFrame)
  catcher:ClearAllPoints()
  catcher:SetAllPoints(ring)
  catcher:SetFrameLevel(PlayerFrame:GetFrameLevel() + HOVER_LEVEL_BOOST)
  catcher:SetMouseClickEnabled(false)
  catcher:SetMouseMotionEnabled(false)
  catcher.on = false
  ringPlaced = true
  return true
end

local function UpdateRing(cur, max, rested)
  local placeable = ringPlaced
  if not InCombatLockdown() then placeable = PlaceRing() end
  if not (ring and PlayerFrame and cur and PlayerFrame:IsVisible()) or not placeable then
    if ring then ring:Hide(); catcher:Hide() end
    return
  end
  local fill = IsRested(rested) and RING_RESTED_COLOR or RING_XP_COLOR
  SetArc(ring.fill, cur / max, fill, 1)
  SetArc(ring.rested, (cur + rested) / max, RING_RESTED_COLOR, RESTED_ALPHA)
  ring:Show()
  catcher:Show()
end

-- ============
-- Fill behind the name: a layer on the frame that owns the chrome, above the art and below the name
-- ============
local function GetArt()
  local container = PlayerFrame and PlayerFrame.PlayerFrameContainer
  return container and container.FrameTexture
end

local function ShadeRamp(owner, topAlpha, bottomAlpha)
  local t = owner:CreateTexture(nil, PLATE_LAYER, nil, PLATE_SHADE_SUBLEVEL)
  t:SetColorTexture(unpack(CullColors.white))
  if CreateColor and t.SetGradient then
    pcall(t.SetGradient, t, "VERTICAL", CreateColor(unpack(CullColorAlpha(CullColors.black, bottomAlpha))), CreateColor(unpack(CullColorAlpha(CullColors.black, topAlpha))))
  end
  t:Hide()
  return t
end

local function BuildPlate()
  local art = GetArt()
  local owner = art and art:GetParent()
  if not owner then return false end
  plate = { art = art }
  plate.box = owner:CreateTexture(nil, BOX_LAYER)
  plate.box:SetTexture(NAME_BOX.texture)
  plate.box:SetTexCoord(0, NAME_BOX.pixels[1] / NAME_BOX.textureSize[1], 0, NAME_BOX.pixels[2] / NAME_BOX.textureSize[2])
  plate.box:Hide()
  plate.rested = owner:CreateTexture(nil, PLATE_LAYER, nil, PLATE_RESTED_SUBLEVEL)
  plate.fill = owner:CreateTexture(nil, PLATE_LAYER, nil, PLATE_FILL_SUBLEVEL)
  plate.shadeTop = ShadeRamp(owner, SHADE_TOP.alpha, 0)
  plate.shadeBottom = ShadeRamp(owner, 0, SHADE_BOTTOM.alpha)
  plate.rested:Hide()
  plate.fill:Hide()
  hover = CreateFrame("Frame", nil, PlayerFrame)
  hover:SetFrameLevel(PlayerFrame:GetFrameLevel() + HOVER_LEVEL_BOOST)
  hover:SetMouseClickEnabled(false)
  hover:SetMouseMotionEnabled(true)
  hover:SetScript("OnEnter", function(self) ShowTooltip(self) end)
  hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
  hover:Hide()
  return true
end

local function HidePlate()
  if not plate then return end
  plate.box:Hide(); plate.rested:Hide(); plate.fill:Hide(); plate.shadeTop:Hide(); plate.shadeBottom:Hide()
  hover:Hide()
end

local function UpdatePlate(cur, max, rested)
  if InCombatLockdown() then platePending = true; return end
  platePending = false
  if not plate and not BuildPlate() then return end
  if not cur then HidePlate(); return end
  local k = plate.art:GetWidth() / ART_WIDTH
  local width, height = PLATE.w * k, PLATE.h * k
  plate.box:ClearAllPoints()
  plate.box:SetPoint("TOPLEFT", plate.art, "TOPLEFT", NAME_BOX.x * k, -NAME_BOX.y * k)
  plate.box:SetSize(NAME_BOX.w * k, NAME_BOX.h * k)
  plate.box:Show()
  local function place(t, fraction)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", plate.art, "TOPLEFT", PLATE.x * k, PLATE.y * k)
    t:SetSize(math.max(0.01, width * math.min(1, fraction)), height)
  end
  local color = IsRested(rested) and RESTED_COLOR or XP_COLOR
  local fillFraction = cur / max
  local restedFraction = (cur + rested) / max
  place(plate.rested, restedFraction)
  plate.rested:SetColorTexture(RESTED_COLOR[1], RESTED_COLOR[2], RESTED_COLOR[3], RESTED_ALPHA)
  plate.rested:SetShown(rested > 0)
  place(plate.fill, fillFraction)
  plate.fill:SetColorTexture(color[1], color[2], color[3], 1)
  plate.fill:SetShown(fillFraction > 0)
  local fillWidth = math.max(0.01, width * math.min(1, fillFraction))
  plate.shadeTop:ClearAllPoints()
  plate.shadeTop:SetPoint("TOPLEFT", plate.fill, "TOPLEFT")
  plate.shadeTop:SetSize(fillWidth, SHADE_TOP.height * k)
  plate.shadeBottom:ClearAllPoints()
  plate.shadeBottom:SetPoint("BOTTOMLEFT", plate.fill, "BOTTOMLEFT")
  plate.shadeBottom:SetSize(fillWidth, SHADE_BOTTOM.height * k)
  plate.shadeTop:SetShown(fillFraction > 0)
  plate.shadeBottom:SetShown(fillFraction > 0)
  hover:ClearAllPoints()
  hover:SetPoint("TOPLEFT", plate.art, "TOPLEFT", PLATE.x * k, PLATE.y * k)
  hover:SetSize(width, height)
  hover:Show()
end

-- ============
-- Wiring
-- ============
local function Refresh()
  if not PlayerFrame then return end
  local cur, max, rested = XPState()
  if ON_PORTRAIT then
    if not ring then BuildRing() end
    UpdateRing(cur, max, rested)
  end
  if ON_NAME then UpdatePlate(cur, max, rested) end
end

local function RefreshSoon()
  for _, delay in ipairs(PLACE_DELAYS) do C_Timer.After(delay, Refresh) end
end

local function HookPlayerFrame()
  if built or not PlayerFrame then return end
  built = true
  PlayerFrame:HookScript("OnShow", function() C_Timer.After(0, Refresh) end)
  PlayerFrame:HookScript("OnHide", function()
    if ring then ring:Hide(); catcher:Hide() end
  end)
end

local EVENTS = {
  "PLAYER_ENTERING_WORLD", "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "UPDATE_EXHAUSTION",
  "PLAYER_UPDATE_RESTING", "PLAYER_REGEN_ENABLED", "TIME_PLAYED_MSG",
}
local OPTIONAL_EVENTS = { "ENABLE_XP_GAIN", "DISABLE_XP_GAIN", "EDIT_MODE_LAYOUTS_UPDATED" }

local frame = CreateFrame("Frame")
for _, event in ipairs(EVENTS) do frame:RegisterEvent(event) end
for _, event in ipairs(OPTIONAL_EVENTS) do pcall(frame.RegisterEvent, frame, event) end

local requestedPlayed = false
frame:SetScript("OnEvent", function(_, event, _, levelSeconds)
  if event == "TIME_PLAYED_MSG" then
    OnTimePlayed(levelSeconds)
  elseif event == "PLAYER_REGEN_ENABLED" then
    if platePending then Refresh() end
  elseif event == "PLAYER_ENTERING_WORLD" then
    HookPlayerFrame()
    RefreshSoon()
    if not requestedPlayed then
      requestedPlayed = true
      C_Timer.After(PLAYED_REQUEST_DELAY, RequestPlayedQuietly)
    end
  elseif event == "PLAYER_LEVEL_UP" then
    levelTime, levelTimeAt = 0, GetTime()
    RefreshSoon()
  elseif event == "EDIT_MODE_LAYOUTS_UPDATED" or event == "ENABLE_XP_GAIN" or event == "DISABLE_XP_GAIN" then
    RefreshSoon()
  else
    Refresh()
  end
end)

CullXPFrame = { TooltipLines = TooltipLines, XPState = XPState }

if ON_PORTRAIT then
  table.insert(CullFeatures, { module = "XP", label = "XP Ring", description = "Experience ring around the player portrait, with a rested arc; hover for XP, rested and time at level" })
end
if ON_NAME then
  table.insert(CullFeatures, { module = "XP", label = "XP Name Bar", description = "Experience fill behind the player name, with a rested fill; hover for XP, rested and time at level" })
end
-- GENERATED, edit src/modules/xpframe.lua
