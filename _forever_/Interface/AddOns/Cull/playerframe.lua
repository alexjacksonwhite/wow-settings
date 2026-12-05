-- Cull/playerframe.lua
-- The forever player frame: XP bar, health-only chrome and fill, combat glow and name position.
-- main.lua applies it, through CullPlayerFrame, and shares its frame helpers through CullFrameUtil.

local ForceAlpha0 = CullFrameUtil.ForceAlpha0
local GetPlayerFrameContentMain = CullFrameUtil.GetPlayerFrameContentMain
local GetPlayerManaBar = CullFrameUtil.GetPlayerManaBar
local KillTexture = CullFrameUtil.KillTexture

-- ============
-- Custom XP bar under player portrait (replaces Blizzard's MainMenuExpBar).
-- Anchored to the health bar container, not PlayerFrame's outer bounds,
-- since PlayerFrame is sized for its widest chrome variant regardless of
-- current state and overshoots the visible art.
-- ============
-- Anchored from the bottom so growing XP_BAR_HEIGHT eats into the gap above
-- instead of pushing the bar down; keep BOTTOM_OFFSET at -8 when tuning height.
local XP_BAR_BOTTOM_OFFSET = -8
local XP_BAR_HEIGHT         = 8
-- Must stay >= 0 or the fill overlaps the portrait's gold ring.
local XP_BAR_LEFT_INSET   = 0
local XP_BAR_RIGHT_INSET  = 0
local XP_BAR_FRAME_LEVEL_BOOST = 20 -- keeps the bar drawn above PlayerFrame's ornate border art
local XP_BAR_COLOR        = CullColors.xpBar
local XP_BAR_RESTED_COLOR = CullColors.xpBarRested
local XP_BAR_BG_COLOR     = CullColors.xpBarBg
local XP_BAR_BORDER_COLOR = CullColors.black
local XP_BAR_BORDER_SIZE  = 1
local XP_BAR_BORDER_FILE  = "Interface\\Buttons\\WHITE8x8"
local XP_BAR_STRATA       = "MEDIUM"

-- Same fill texture Blizzard's own tracking bars use, so this reads as game chrome.
local XP_BAR_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"

local XP_TOOLTIP_TITLE          = "Experience"
local XP_TOOLTIP_RESTED_FORMAT  = "Rested bonus: %d"
local XP_TOOLTIP_ANCHOR         = "ANCHOR_BOTTOM"

local cullXPBar

-- Forever player frame changes (bigger health bar over the mana slot, Cull XP bar). Off leaves Blizzard's stock frame untouched.
local FOREVER_HEALTH_FILL_FIX = true
local function ForeverStockFrame()
  return not FOREVER_HEALTH_FILL_FIX and PlayerFrame_UpdateHealthBarVisuals ~= nil
end

local function CreateCullXPBar()
  if cullXPBar then return cullXPBar end
  if not CullFlags.XPBar then return end
  if not PlayerFrame then return end

  local f = CreateFrame("StatusBar", "CullXPBar", PlayerFrame, "BackdropTemplate")
  f:SetHeight(XP_BAR_HEIGHT)
  f:SetStatusBarTexture(XP_BAR_TEXTURE)
  f:SetStatusBarColor(unpack(XP_BAR_COLOR))
  f:SetMinMaxValues(0, 1)
  f:SetFrameStrata(XP_BAR_STRATA)

  local bg = f:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(f)
  bg:SetColorTexture(unpack(XP_BAR_BG_COLOR))

  f:SetBackdrop({
    edgeFile = XP_BAR_BORDER_FILE,
    edgeSize = XP_BAR_BORDER_SIZE,
  })
  f:SetBackdropBorderColor(unpack(XP_BAR_BORDER_COLOR))

  f:EnableMouse(true)
  f:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, XP_TOOLTIP_ANCHOR)
    GameTooltip:AddLine(XP_TOOLTIP_TITLE, unpack(CullColors.white))

    local xp = UnitXP("player")
    local xpMax = UnitXPMax("player")
    local pct = xpMax > 0 and (xp / xpMax * 100) or 0
    GameTooltip:AddLine(string.format("%d / %d (%.1f%%)", xp, xpMax, pct), unpack(CullColors.white))

    local rested = GetXPExhaustion and GetXPExhaustion()
    if rested and rested > 0 then
      GameTooltip:AddLine(string.format(XP_TOOLTIP_RESTED_FORMAT, rested), unpack(XP_BAR_RESTED_COLOR))
    end

    GameTooltip:Show()
  end)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)

  cullXPBar = f
  return f
end

-- Re-anchors to the health bar container's current bottom edge, so the bar
-- tracks it live through chrome swaps, edit mode, and scale changes.
local function AnchorCullXPBar(hbc)
  local f = CreateCullXPBar()
  if not f or not PlayerFrame then return end

  local main = GetPlayerFrameContentMain()
  local anchor = hbc or (main and main.HealthBarsContainer) or PlayerFrame

  f:ClearAllPoints()
  f:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", XP_BAR_LEFT_INSET, XP_BAR_BOTTOM_OFFSET)
  f:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -XP_BAR_RIGHT_INSET, XP_BAR_BOTTOM_OFFSET)
  f:SetFrameLevel(PlayerFrame:GetFrameLevel() + XP_BAR_FRAME_LEVEL_BOOST)
end

-- Purple normally, blue while resting or banking rested XP (GetXPExhaustion).
local function UpdateCullXPBar()
  if not UnitXPMax or ForeverStockFrame() then return end
  local f = CreateCullXPBar()
  if not f then return end
  AnchorCullXPBar()

  local maxXP = UnitXPMax("player")
  -- UnitXPMax stays nonzero at the level cap, so also check level directly.
  local atLevelCap = GetMaxPlayerLevel and UnitLevel("player") >= GetMaxPlayerLevel()
  local disabled = (IsXPUserDisabled and IsXPUserDisabled()) or not maxXP or maxXP == 0 or atLevelCap
  if disabled then
    f:Hide()
    return
  end

  f:Show()
  f:SetMinMaxValues(0, maxXP)
  f:SetValue(UnitXP("player"))

  local resting = IsResting and IsResting()
  local exhaustion = GetXPExhaustion and GetXPExhaustion()
  if resting or (exhaustion and exhaustion > 0) then
    f:SetStatusBarColor(unpack(XP_BAR_RESTED_COLOR))
  else
    f:SetStatusBarColor(unpack(XP_BAR_COLOR))
  end
end

-- MainMenuExpBar no longer exists; hides the two StatusTrackingBarManager
-- containers by name instead. This also hides reputation/honor bars whenever
-- they'd take the slot instead of XP, since the container is shared.
local FADE_ANIMATION_KEYS = { "FadeInAnimation", "FadeOutAnimation", "MaxLevelFadeOutAnimation" }

-- The containers are faded by Alpha animations that set alpha in the engine, so SetAlpha hooks never see them.
local function PinFadeAnimationsHidden(frame)
  for _, key in ipairs(FADE_ANIMATION_KEYS) do
    local group = frame[key]
    if group and group.GetAnimations then
      for _, anim in ipairs({ group:GetAnimations() }) do
        if anim.SetFromAlpha and anim.SetToAlpha then
          anim:SetFromAlpha(0)
          anim:SetToAlpha(0)
        end
      end
    end
  end
end

local function HideStatusTrackingContainer(name)
  local frame = _G[name]
  if not frame or frame.__cullPinned then return end
  frame.__cullPinned = true

  PinFadeAnimationsHidden(frame)
  ForceAlpha0(frame)
  CullLog("xpbar", "pinned fade animations on %s", name)
end

local function HideDefaultXPBar()
  if ForeverStockFrame() then return end
  if not (CullFlags.XPBar or CullFlags.XPOnName or CullFlags.XPOnPortrait) then return end
  HideStatusTrackingContainer("MainStatusTrackingBarContainer")
  HideStatusTrackingContainer("SecondaryStatusTrackingBarContainer")
end

HideDefaultXPBar()

-- Health-only player frame geometry in UI units: the layout where the big bar fills the whole slot on forever.
local HEALTH_MASK_ATLAS = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health-Mask"
local HEALTH_CONTAINER_HEIGHT = 30
local HEALTH_FILL_HEIGHT = 35
local HEALTH_FILL_TOP_Y = 9.5
local HEALTH_CONTAINER_X = 89.5
local HEALTH_CONTAINER_Y = -46
local HEALTH_FILL_LEFT_X = 0
local HEALTH_FILL_WIDTH = 119
local HEALTH_FILL_TEXTURE = CullAddonPath .. "textures\\health_fill.tga"
local HEALTH_GREEN_TINT = CullColors.green
local HEALTH_MASK_LEFT_OFFSET = -2
local HEALTH_TEXT_Y = 6
local HEALTH_TEXT_SIDE_INSET = 6
local PLAYER_NAME_Y = -27.5
local PLAYER_NAME_IN_BOX_Y = -24.25
local MAINLINE_MASK_OPAQUE_FRACTION = 0.4
local MAINLINE_MASK_EXTRA_WIDTH = 4
local MAINLINE_HEALTH_OVERSHOOT = 2

-- Generated by scripts/gen_player_frame.py: ring and one big bar box, no mana slot or divider.
local PLAYER_FRAME_ART = CullAddonPath .. "textures\\player_frame.tga"
local PLAYER_FRAME_ART_SIZE = { 198, 71 }
local PLAYER_FRAME_ART_PIXELS = { 396, 142 }
local PLAYER_FRAME_ART_TEXTURE_PIXELS = { 512, 256 }

local function ApplyPlayerFrameArt()
  local container = PlayerFrame and PlayerFrame.PlayerFrameContainer
  local tex = container and container.FrameTexture
  if not tex then return end
  tex:SetTexture(PLAYER_FRAME_ART)
  tex:SetTexCoord(
    0, PLAYER_FRAME_ART_PIXELS[1] / PLAYER_FRAME_ART_TEXTURE_PIXELS[1],
    0, PLAYER_FRAME_ART_PIXELS[2] / PLAYER_FRAME_ART_TEXTURE_PIXELS[2]
  )
  tex:SetSize(PLAYER_FRAME_ART_SIZE[1], PLAYER_FRAME_ART_SIZE[2])
  if not tex.__cullArtHooked then
    tex.__cullArtHooked = true
    hooksecurefunc(tex, "SetAtlas", ApplyPlayerFrameArt)
  end
end

-- Solid backdrop painted under the health fill to hide the chrome's baked-in
-- health/mana divider line when health depletes. Uses the same rounded atlas
-- as the fill so it matches the bar's corner shape.
local HEALTH_BAR_ATLAS             = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health"
local HEALTH_BACKDROP_COLOR        = CullColors.black
local HEALTH_BACKDROP_INSET_LEFT   = -0.25
local HEALTH_BACKDROP_INSET_RIGHT  = 0.0
local HEALTH_BACKDROP_INSET_TOP    = 0.0
local HEALTH_BACKDROP_INSET_BOTTOM = 1.5

-- Blizzard's own mask is resized so the loss bar, absorbs and glows clip with the fill.
-- SetAtlas with the atlas size comes first, then the anchor and size.
local function FitHealthMask(hbc, hb, y, width, height)
  local mask = hbc.HealthBarMask
  if not mask then return end
  mask:SetAtlas(HEALTH_MASK_ATLAS, true)
  mask:ClearAllPoints()
  mask:SetPoint("TOPLEFT", hb, "TOPLEFT", HEALTH_MASK_LEFT_OFFSET, y)
  mask:SetSize(width, height)
end

-- Mainline keeps its stock chrome and fills the mana slot: the bar runs from its own top to just past the mana bar.
-- The mask art is only opaque over part of its height, so it is sized from the bar and centred on it.
local function FitMainlineHealthBar(hbc, hb, manaBar)
  local _, _, _, _, containerY = hbc:GetPoint(1)
  local _, _, _, _, barY = hb:GetPoint(1)
  local _, _, _, _, manaY = manaBar:GetPoint(1)
  if not (containerY and barY and manaY) then return end
  local bottom = manaY - manaBar:GetHeight() - MAINLINE_HEALTH_OVERSHOOT
  local barHeight = containerY + barY - bottom
  hb:SetHeight(barHeight)
  hbc:SetHeight(barHeight - barY)
  local point, relativeTo, relativePoint, x, y = hb:GetPoint(1)
  hb:ClearAllPoints()
  hb:SetPoint(point, relativeTo, relativePoint, x, y)
  local maskHeight = barHeight / MAINLINE_MASK_OPAQUE_FRACTION
  FitHealthMask(hbc, hb, (maskHeight - barHeight) / 2, hb:GetWidth() + MAINLINE_MASK_EXTRA_WIDTH, maskHeight)
end

local function SetHealthTextOffset(hbc, y)
  local texts = { hbc.HealthBarText, hbc.LeftText, hbc.RightText }
  if not CullFlags.HealthText then
    for _, text in pairs(texts) do ForceAlpha0(text) end
    return
  end
  if hbc.HealthBarText then hbc.HealthBarText:SetPoint("CENTER", hbc, "CENTER", 0, y) end
  if hbc.LeftText then hbc.LeftText:SetPoint("LEFT", hbc, "LEFT", HEALTH_TEXT_SIDE_INSET, y) end
  if hbc.RightText then hbc.RightText:SetPoint("RIGHT", hbc, "RIGHT", -HEALTH_TEXT_SIDE_INSET, y) end
end

local COMBAT_GLOW_TEXTURE = CullAddonPath .. "textures\\combat_glow.tga"
local COMBAT_GLOW_COLOR = CullColors.red
local COMBAT_GLOW_SCALE = 1.3
local combatGlow

local function UpdateCombatGlow()
  if combatGlow then combatGlow:SetShown(UnitAffectingCombat("player") and true or false) end
end

-- Cull draws its own steady ring in combat, sized from the portrait, because the stock glows pulse on auto-attack and spill over the bar.
local function PlaceCombatGlow(container)
  local portrait = container and container.PlayerPortrait
  if not (portrait and container.CreateTexture) then return end
  if not combatGlow then
    combatGlow = container:CreateTexture(nil, "OVERLAY")
    combatGlow:SetTexture(COMBAT_GLOW_TEXTURE)
    combatGlow:SetVertexColor(unpack(COMBAT_GLOW_COLOR))
    combatGlow:SetPoint("CENTER", portrait, "CENTER")
  end
  local size = portrait:GetWidth() * COMBAT_GLOW_SCALE
  combatGlow:SetSize(size, size)
  UpdateCombatGlow()
end

local function HideStockPlayerGlows()
  local container = PlayerFrame and PlayerFrame.PlayerFrameContainer
  local main = GetPlayerFrameContentMain()
  KillTexture(main and main.StatusTexture)
  KillTexture(container and container.FrameFlash)
  PlaceCombatGlow(container)
end

local function RaisePlayerName()
  local main = GetPlayerFrameContentMain()
  local name = main and (main.Name or main.PlayerName) or _G.PlayerName
  if not name then return end
  if not CullFlags.PlayerName then
    ForceAlpha0(name)
    return
  end
  local _, relativeTo, relativePoint, x = name:GetPoint(1)
  name:ClearAllPoints()
  name:SetPoint("CENTER", relativeTo, relativePoint, x, CullFlags.XPOnName and PLAYER_NAME_IN_BOX_Y or PLAYER_NAME_Y)
end

-- Forever's atlas fills have 15% transparent rows top and bottom (65% solid), so stretched over the bar they fall short of a
-- full-height fill. Cull's fill and the segment fills use unpadded textures, with the masks released.
local HEALTH_SEGMENT_FILL_TEXTURE = "Interface\\Buttons\\WHITE8X8"
local HEALTH_LOSS_BAR = "PlayerFrameHealthBarAnimatedLoss"
local HEALTH_MASKED_BARS = { HEALTH_LOSS_BAR, "PlayerFrameTempMaxHealthLoss" }
local HEALTH_MASKED_BAR_TEXTURES = { "Background", "OverAbsorbGlow", "OverHealAbsorbGlow" }
local HEALTH_MASKED_SEGMENTS = { "MyHealPredictionBar", "OtherHealPredictionBar", "TotalAbsorbBar", "HealAbsorbBar" }
local HEALTH_MASKED_SEGMENT_TEXTURES = { "Fill", "TiledFillOverlay", "LeftShadow", "RightShadow" }

local function HealthFillColor()
  if CullFlags.HealthClassColor then
    local r, g, b = CullBarStyle.UnitClassColor("player")
    if r then return r, g, b end
  end
  return unpack(HEALTH_GREEN_TINT)
end

local function UseCullHealthFill(hbc, hb)
  hb:SetStatusBarTexture(HEALTH_FILL_TEXTURE)
  hb:SetStatusBarColor(HealthFillColor())
  local mask = hbc.HealthBarMask
  if not mask then return end
  local function release(texture)
    if texture and texture.RemoveMaskTexture then texture:RemoveMaskTexture(mask) end
  end
  release(hb:GetStatusBarTexture())
  local loss = hbc[HEALTH_LOSS_BAR]
  if loss then
    local r, g, b, a = loss:GetStatusBarColor()
    loss:SetStatusBarTexture(HEALTH_FILL_TEXTURE)
    loss:SetStatusBarColor(r, g, b, a)
  end
  for _, key in ipairs(HEALTH_MASKED_BARS) do
    local sibling = hbc[key]
    release(sibling and sibling:GetStatusBarTexture())
  end
  for _, key in ipairs(HEALTH_MASKED_BAR_TEXTURES) do release(hb[key]) end
  for _, key in ipairs(HEALTH_MASKED_SEGMENTS) do
    local segment = hb[key]
    if segment then
      if segment.Fill then segment.Fill:SetTexture(HEALTH_SEGMENT_FILL_TEXTURE) end
      for _, textureKey in ipairs(HEALTH_MASKED_SEGMENT_TEXTURES) do release(segment[textureKey]) end
    end
  end
end

local TEMP_LOSS_BAR = "PlayerFrameTempMaxHealthLoss"
local TEMP_LOSS_DIVIDER = "TempMaxHealthLossDivider"
local TEMP_LOSS_DIVIDER_OVERSHOOT = 2

-- Blizzard sizes the fill as container width * (1 - loss), so the container is the fill's width and the trails sit on it.
local function PinToContainer(frame, hbc, top, height)
  frame:ClearAllPoints()
  frame:SetPoint("TOPLEFT", hbc, "TOPLEFT", 0, top)
  frame:SetPoint("TOPRIGHT", hbc, "TOPRIGHT", 0, top)
  frame:SetHeight(height)
end

local function FitTempMaxHealthLoss(hbc)
  local loss = hbc[TEMP_LOSS_BAR]
  if loss then PinToContainer(loss, hbc, HEALTH_FILL_TOP_Y, HEALTH_FILL_HEIGHT) end
  local divider = hbc[TEMP_LOSS_DIVIDER]
  if divider then
    PinToContainer(divider, hbc, HEALTH_FILL_TOP_Y + TEMP_LOSS_DIVIDER_OVERSHOOT, HEALTH_FILL_HEIGHT + 2 * TEMP_LOSS_DIVIDER_OVERSHOOT)
  end
end

-- Forever gets the generated chrome (one big bar box), so the slot is exactly the fill.
local function FitForeverHealthBar(hbc, hb)
  hbc:SetWidth(HEALTH_FILL_WIDTH)
  hbc:SetHeight(HEALTH_CONTAINER_HEIGHT)
  hbc:SetPoint("TOPLEFT", HEALTH_CONTAINER_X, HEALTH_CONTAINER_Y)
  hb:SetHeight(HEALTH_CONTAINER_HEIGHT)
  hb:ClearAllPoints()
  hb:SetPoint("TOPLEFT", hbc, "TOPLEFT", HEALTH_FILL_LEFT_X, HEALTH_FILL_TOP_Y)
  hb:SetWidth(HEALTH_FILL_WIDTH)
  hb:SetHeight(HEALTH_FILL_HEIGHT)
  ApplyPlayerFrameArt()
  HideStockPlayerGlows()
  UseCullHealthFill(hbc, hb)
  FitTempMaxHealthLoss(hbc)
  SetHealthTextOffset(hbc, HEALTH_TEXT_Y)
  RaisePlayerName()
end

-- Resize health bar to fill the power bar slot (health-only look).
local function EnlargeHealthBar()
  if ForeverStockFrame() then return end
  -- PlayerFrame is protected, and the PlayerFrame_ToPlayerArt hook fires in
  -- combat. PLAYER_REGEN_ENABLED falls through to ApplySafe, which reapplies.
  if InCombatLockdown() then return end

  local main = GetPlayerFrameContentMain()
  local hbc = main and main.HealthBarsContainer
  local manaBar = GetPlayerManaBar()
  if not (hbc and hbc.HealthBar and manaBar) then return end

  local hb = hbc.HealthBar
  if PlayerFrame_UpdateHealthBarVisuals then
    FitForeverHealthBar(hbc, hb)
  else
    FitMainlineHealthBar(hbc, hb, manaBar)
  end

  -- Something desaturates the forever fill; the colourful atlas turns dull mauve under it.
  local fill = hb:GetStatusBarTexture()
  if fill then fill:SetDesaturated(false) end

  -- Mainline only: paint a solid backdrop under the fill so the stock chrome's baked-in
  -- health/mana divider doesn't show through. Forever's generated chrome has no divider.
  if not PlayerFrame_UpdateHealthBarVisuals and not hbc.__cullBackdrop then
    local bd = hbc:CreateTexture(nil, "BACKGROUND")
    bd:SetAtlas(HEALTH_BAR_ATLAS)
    bd:SetVertexColor(unpack(HEALTH_BACKDROP_COLOR))
    bd:SetPoint("TOPLEFT", hb, "TOPLEFT", HEALTH_BACKDROP_INSET_LEFT, HEALTH_BACKDROP_INSET_TOP)
    bd:SetPoint("BOTTOMRIGHT", hb, "BOTTOMRIGHT", HEALTH_BACKDROP_INSET_RIGHT, HEALTH_BACKDROP_INSET_BOTTOM)
    hbc.__cullBackdrop = bd
  end

  AnchorCullXPBar(hbc)
end

-- Hides the power bar and frame chrome for a health-only player frame.
local function HidePowerBar()
  -- Enlarge health bar to fill the space
  EnlargeHealthBar()
  if not _G.__CULL_HealthBarHooked and PlayerFrame_ToPlayerArt then
    hooksecurefunc("PlayerFrame_ToPlayerArt", function() EnlargeHealthBar() end)
    _G.__CULL_HealthBarHooked = true
  end
  -- Blizzard resets the bar to its stock height from several callers, not just ToPlayerArt.
  if not _G.__CULL_HealthVisualsHooked and PlayerFrame_UpdateHealthBarVisuals then
    hooksecurefunc("PlayerFrame_UpdateHealthBarVisuals", function() EnlargeHealthBar() end)
    _G.__CULL_HealthVisualsHooked = true
  end

  -- Hide power bar content
  local b = GetPlayerManaBar()
  if not b then return end
  if b.__hideTicker then return end

  local function hideMana()
    ForceAlpha0(b) -- no :Hide()
    ForceAlpha0(b:GetParent())
  end
  hideMana()
  b.__hideTicker = C_Timer.NewTicker(0.2, hideMana)
end

-- Hides the feedback flash overlay (uses alpha; ticker keeps it off)
local function HidePowerFeedback()
  local b = GetPlayerManaBar()
  if not b then return end

  local f = b.FeedbackFrame
  if not f or f.__ticker then return end

  f.__ticker = C_Timer.NewTicker(0.2, function()
    if f then
      ForceAlpha0(f)
    end
  end)
end

CullPlayerFrame = {
  ForeverStockFrame = ForeverStockFrame,
  HideDefaultXPBar = HideDefaultXPBar,
  HidePowerBar = HidePowerBar,
  HidePowerFeedback = HidePowerFeedback,
  UpdateCombatGlow = UpdateCombatGlow,
  UpdateCullXPBar = UpdateCullXPBar,
}
-- GENERATED, edit src/modules/playerframe.lua
