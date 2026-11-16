-- Cull/main.lua
local ADDON_NAME = ...
CullAddonPath = "Interface\\AddOns\\" .. ADDON_NAME .. "\\"

-- Feature flags, flipped by editing the defaults. XPBar is the old bar under the portrait, being sunset.
-- XPOnName and XPOnPortrait are alternatives: at most one is on, and if both are set the portrait ring wins.
-- A table already in CullFlags (the tests and scripts/fakewow.py set one) overrides the defaults.
local FLAG_DEFAULTS = {
  XPBar = false,
  XPOnName = false,
  XPOnPortrait = true,
  HealthClassColor = true,
}
CullFlags = CullFlags or {}
for flag, default in pairs(FLAG_DEFAULTS) do
  if CullFlags[flag] == nil then CullFlags[flag] = default end
end
if CullFlags.XPOnName and CullFlags.XPOnPortrait then CullFlags.XPOnName = false end

-- Every chat line Cull prints goes through here so they all start with "[Cull]".
-- With a color the whole line takes it; without one only the prefix is tinted.
local PREFIX = "[Cull] "

function CullPrint(message, color)
  if color then
    print(ColorCode(color) .. PREFIX .. message .. "|r")
  else
    print(ColorCode(CullColors.prefix) .. PREFIX .. "|r" .. message)
  end
end

-- Secret values (12.1) can't be compared or used in string ops; clients without the API never have any.
function IsSecret(value)
  return issecretvalue ~= nil and issecretvalue(value)
end

-- ============
-- Frame lists Cull hides
-- ============
local classResourceFrames = {
  "RogueComboPointBarFrame",
  "DruidComboPointBarFrame",
  "RuneFrame",
  "WarlockPowerFrame",
  "PaladinPowerBarFrame",
  "MonkHarmonyBarFrame",
  "MageArcaneChargesFrame",
  "EssencePlayerFrame",
  "TotemFrame",
  "InsanityBarFrame",
}

local alternatePowerBarFrames = {
  "MonkStaggerBar",
  "EvokerEbonMightBar",
  "DemonHunterSoulFragmentsBar",
}

-- ============
-- Events Cull listens to
-- ============
local EVENTS = {
  PLAYER_REGEN_DISABLED         = "entering combat",
  PLAYER_REGEN_ENABLED          = "leaving combat",
  PLAYER_ENTERING_WORLD         = "zone in / login / reload",
  PLAYER_SPECIALIZATION_CHANGED = "spec change",
  EDIT_MODE_LAYOUTS_UPDATED     = "edit mode change",
  UI_SCALE_CHANGED              = "scale change",
  GROUP_ROSTER_UPDATE           = "party change",
  PLAYER_UPDATE_RESTING         = "rested area change",
  PLAYER_XP_UPDATE             = "xp gained",
  PLAYER_LEVEL_UP              = "level up",
  UPDATE_EXHAUSTION            = "rested xp banked/consumed",
}

-- ============
-- Helpers
-- ============
local function IsInCombat()
  return InCombatLockdown and InCombatLockdown()
end

local function ForceAlpha0(frame)
  if not frame then return end
  if frame.SetAlpha then
    frame:SetAlpha(0)
  end
end

-- ============
-- Class resource bars below player portrait (combo points, runes, shards, etc.)
-- These sit in PlayerFrameBottomManagedFramesContainer.
-- ============
local function HideClassResourceBars()
  for _, name in ipairs(classResourceFrames) do
    local frame = _G[name]
    if frame then
      if frame.UnregisterAllEvents then frame:UnregisterAllEvents() end
      if not frame.__cullTicker then
        ForceAlpha0(frame)
        frame.__cullTicker = C_Timer.NewTicker(0.2, function()
          if frame then ForceAlpha0(frame) end
        end)
      end
    end
  end
end

-- ============
-- Alternate power bars on player frame (stagger, soul fragments, ebon might, etc.)
-- These sit in PlayerFrameAlternatePowerBarArea and inherit
-- PlayerFrameAlternatePowerBarBaseTemplate. When active, Blizzard swaps the
-- player frame chrome from FrameTexture to AlternatePowerFrameTexture (a 2-bar
-- variant). Hiding the bar alone leaves the 2-bar chrome with an empty slot, so
-- we also swap the chrome back to the 1-bar variant.
-- ============
local function HideAlternatePowerBars()
  -- Hide each alternate bar (same pattern as class resource bars)
  for _, name in ipairs(alternatePowerBarFrames) do
    local frame = _G[name]
    if frame then
      if frame.UnregisterAllEvents then frame:UnregisterAllEvents() end
      if not frame.__cullTicker then
        ForceAlpha0(frame)
        frame.__cullTicker = C_Timer.NewTicker(0.2, function()
          if frame then ForceAlpha0(frame) end
        end)
      end
    end
  end

  -- Hide the container area
  local area = _G.PlayerFrameAlternatePowerBarArea
  if area and not area.__cullTicker then
    ForceAlpha0(area)
    area.__cullTicker = C_Timer.NewTicker(0.2, function()
      if area then ForceAlpha0(area) end
    end)
  end

  -- Clear the active alternate bar reference so PlayerFrame_ToPlayerArt always
  -- picks the 1-bar chrome path. Hook the enable callback to prevent it from
  -- being set again (Blizzard calls this when stagger/fragments/ebon might activate).
  if PlayerFrame then
    PlayerFrame.activeAlternatePowerBar = nil
  end
  if not _G.__CULL_AltBarEnableHooked and PlayerFrame_OnAlternatePowerBarEnabled then
    hooksecurefunc("PlayerFrame_OnAlternatePowerBarEnabled", function()
      PlayerFrame.activeAlternatePowerBar = nil
      PlayerFrame_UpdateArt(PlayerFrame)
    end)
    _G.__CULL_AltBarEnableHooked = true
  end

  -- Swap frame chrome back to 1-bar variant
  local container = PlayerFrame and PlayerFrame.PlayerFrameContainer
  if container and not container.__cullAltArtTicker then
    local function swapArt()
      if container.AlternatePowerFrameTexture then
        ForceAlpha0(container.AlternatePowerFrameTexture)
      end
      if container.FrameTexture then
        container.FrameTexture:SetAlpha(1)
        container.FrameTexture:Show()
      end
    end
    swapArt()
    container.__cullAltArtTicker = C_Timer.NewTicker(0.2, swapArt)
  end
end

local function HidePetPowerBar()
  if _G.__CULL_PetBarTicker then return end

  _G.__CULL_PetBarTicker = C_Timer.NewTicker(0.2, function()
    local bar = PetFrameManaBar
    if bar then
      ForceAlpha0(bar)
    end
  end)
end

-- Sizes are ratios of UIParent height so layout stays consistent across
-- resolutions and custom uiScale values. Recomputed on UI scale / display changes.
local COMBAT_NOTICE = {
  yOffsetRatio     = -0.04,
  glyphOffsetRatio = 0.18,
  slideFromRatio   = 0.08,
  fontSizeRatio    = 0.057,
  slideTime        = 0.25,
  fadeIn           = 0.15,
  hold             = 1.1,
  fadeOut          = 0.55,
  enterGlyphs      = { "››", "‹‹" },
  leaveGlyphs      = { "‹‹", "››" },
  enterColor       = CullColors.combatEnter,
  leaveColor       = CullColors.combatLeave,
}

-- Rested-area notices: slower, softer, smaller than combat notices.
-- Enter slides inward (settling in); leave slides outward (drifting away).
local RESTED_NOTICE = {
  yOffsetRatio     = -0.04,
  glyphOffsetRatio = 0.14,
  slideFromRatio   = 0.05,
  fontSizeRatio    = 0.03,
  slideTime        = 0.6,
  fadeIn           = 0.6,
  hold             = 1.6,
  fadeOut          = 1.2,
  glyphs           = { "Zz", "Zz" },
  color            = CullColors.restedEnter,
}

local RESTED_LEAVE_NOTICE = {
  yOffsetRatio     = -0.04,
  glyphOffsetRatio = 0.14,
  slideFromRatio   = 0.05,
  fontSizeRatio    = 0.03,
  slideTime        = 0.9,
  fadeIn           = 0.4,
  hold             = 0.8,
  fadeOut          = 0.9,
  glyphs           = { "Zz", "Zz" },
  color            = CullColors.combatLeave,
  slideOutward     = true,
}

local function LayoutCombatNotice(f, cfg)
  cfg = cfg or COMBAT_NOTICE
  local h = UIParent:GetHeight()
  local yOffset     = cfg.yOffsetRatio * h
  local glyphOffset = cfg.glyphOffsetRatio * h
  local slideFrom   = cfg.slideFromRatio * h
  local fontSize    = math.floor(cfg.fontSizeRatio * h + 0.5)
  local width       = glyphOffset * 2 + fontSize * 2

  f:SetSize(width, fontSize + 20)
  f:ClearAllPoints()
  f:SetPoint("CENTER", UIParent, "CENTER", 0, yOffset)

  f.left:SetFont(STANDARD_TEXT_FONT, fontSize, "OUTLINE")
  f.right:SetFont(STANDARD_TEXT_FONT, fontSize, "OUTLINE")
  f.left:ClearAllPoints()
  f.left:SetPoint("CENTER", f, "CENTER", -glyphOffset, 0)
  f.right:ClearAllPoints()
  f.right:SetPoint("CENTER", f, "CENTER", glyphOffset, 0)

  f.glyphOffset = glyphOffset
  f.slideFrom   = slideFrom
end

local combatNotice

local function EnsureCombatNotice()
  if combatNotice then return combatNotice end

  local f = CreateFrame("Frame", nil, UIParent)
  f:SetFrameStrata("HIGH")
  f:SetFrameLevel(500)

  f.left  = f:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
  f.right = f:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")

  LayoutCombatNotice(f)

  local relayout = CreateFrame("Frame")
  relayout:RegisterEvent("UI_SCALE_CHANGED")
  relayout:RegisterEvent("DISPLAY_SIZE_CHANGED")
  relayout:SetScript("OnEvent", function() LayoutCombatNotice(f) end)

  f:Hide()
  combatNotice = f
  return f
end

-- Ease-out-back: slight overshoot past the target before settling.
-- c1 controls overshoot magnitude; ~1.1 gives ~6% overshoot.
local function EaseOutBack(t)
  local c1 = 1.1
  local c3 = c1 + 1
  local u = t - 1
  return 1 + c3 * u * u * u + c1 * u * u
end

local function StartSlide(f, duration, outward)
  f.__slideElapsed = 0
  f.__slideDuration = duration
  f:SetScript("OnUpdate", function(self, dt)
    self.__slideElapsed = self.__slideElapsed + dt
    local t = self.__slideElapsed / self.__slideDuration
    if t >= 1 then t = 1 end
    local x
    if outward then
      x = self.glyphOffset + self.slideFrom * t
    else
      x = (self.glyphOffset + self.slideFrom) - self.slideFrom * EaseOutBack(t)
    end
    self.left:ClearAllPoints()
    self.left:SetPoint("CENTER", self, "CENTER", -x, 0)
    self.right:ClearAllPoints()
    self.right:SetPoint("CENTER", self, "CENTER", x, 0)
    if t >= 1 then self:SetScript("OnUpdate", nil) end
  end)
end

local function ShowCombatNotice(glyphs, color, cfg)
  cfg = cfg or COMBAT_NOTICE
  local f = EnsureCombatNotice()
  LayoutCombatNotice(f, cfg)

  f.left:SetText(glyphs[1])
  f.right:SetText(glyphs[2])
  f.left:SetTextColor(unpack(color))
  f.right:SetTextColor(unpack(color))

  if f.__holdTimer then f.__holdTimer:Cancel() end
  if f.__hideTimer then f.__hideTimer:Cancel() end
  if UIFrameFadeRemoveFrame then UIFrameFadeRemoveFrame(f) end

  StartSlide(f, cfg.slideTime, cfg.slideOutward)

  f:SetAlpha(0)
  f:Show()
  UIFrameFadeIn(f, cfg.fadeIn, 0, 1)
  f.__holdTimer = C_Timer.NewTimer(cfg.hold, function()
    UIFrameFadeOut(f, cfg.fadeOut, 1, 0)
    f.__hideTimer = C_Timer.NewTimer(cfg.fadeOut, function()
      if f then f:Hide() end
    end)
  end)
end

local function ShowCombatEnter()
  ShowCombatNotice(COMBAT_NOTICE.enterGlyphs, COMBAT_NOTICE.enterColor)
end

local function ShowCombatLeave()
  ShowCombatNotice(COMBAT_NOTICE.leaveGlyphs, COMBAT_NOTICE.leaveColor)
end

local function ShowRestedEnter()
  ShowCombatNotice(RESTED_NOTICE.glyphs, RESTED_NOTICE.color, RESTED_NOTICE)
end

local function ShowRestedLeave()
  ShowCombatNotice(RESTED_LEAVE_NOTICE.glyphs, RESTED_LEAVE_NOTICE.color, RESTED_LEAVE_NOTICE)
end

local function HideTargetComboPoints()
  ---@type table?
  local tf = TargetFrame
  if not tf then return end

  local cp =
      tf.ComboPoints
      ---@diagnostic disable-next-line: undefined-field
      or _G.TargetFrameComboPoints
      or (tf.TargetFrameContent
          and tf.TargetFrameContent.TargetFrameContentMain
          and tf.TargetFrameContent.TargetFrameContentMain.ComboPoints)

  if not cp then return end
  if cp.__ticker then return end

  cp.__ticker = C_Timer.NewTicker(0.2, function()
    if cp then
      ForceAlpha0(cp)
    end
  end)
end

-- Shared accessor for the health bar / mana bar / hit indicator container.
local function GetPlayerFrameContentMain()
  return PlayerFrame
    and PlayerFrame.PlayerFrameContent
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
end

-- ============
-- Power bar visuals (energy fill) + feedback flash
-- ============
local function GetPlayerManaBar()
  local main = GetPlayerFrameContentMain()
  return main and main.ManaBarArea and main.ManaBarArea.ManaBar
end

-- Permanently kill a texture by hiding it and re-hiding it after Blizzard shows it. Post-hooks only:
-- replacing the methods makes Blizzard's secure code call Cull's functions, which taints whatever runs next.
---@param tex table
local function KillTexture(tex)
  if not tex or tex.__cullKilled then return end
  tex.__cullKilled = true
  ---@diagnostic disable-next-line: redundant-parameter
  tex:SetAlpha(0)
  tex:Hide()
  hooksecurefunc(tex, "SetAlpha", function(self, alpha) if alpha ~= 0 then self:SetAlpha(0) end end)
  hooksecurefunc(tex, "Show", function(self) self:Hide() end)
  hooksecurefunc(tex, "SetShown", function(self) self:Hide() end)
end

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
    GameTooltip:AddLine(XP_TOOLTIP_TITLE, 1, 1, 1)

    local xp = UnitXP("player")
    local xpMax = UnitXPMax("player")
    local pct = xpMax > 0 and (xp / xpMax * 100) or 0
    GameTooltip:AddLine(string.format("%d / %d (%.1f%%)", xp, xpMax, pct), 1, 1, 1)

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
local function HideStatusTrackingContainer(name)
  local frame = _G[name]
  if not frame or frame.__cullTicker then return end

  frame.__cullTicker = C_Timer.NewTicker(0.2, function()
    if frame then ForceAlpha0(frame) end
  end)
end

local function HideDefaultXPBar()
  if ForeverStockFrame() then return end
  if not (CullFlags.XPBar or CullFlags.XPOnName or CullFlags.XPOnPortrait) then return end
  HideStatusTrackingContainer("MainStatusTrackingBarContainer")
  HideStatusTrackingContainer("SecondaryStatusTrackingBarContainer")
end

-- Health-only player frame geometry in UI units: the layout where the big bar fills the whole slot on forever.
local HEALTH_MASK_ATLAS = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health-Mask"
local HEALTH_CONTAINER_HEIGHT = 30
local HEALTH_FILL_HEIGHT = 35
local HEALTH_FILL_TOP_Y = 9.5
local HEALTH_FILL_LEFT_X = 2.5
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
  local _, relativeTo, relativePoint, x = name:GetPoint(1)
  name:ClearAllPoints()
  name:SetPoint("CENTER", relativeTo, relativePoint, x, CullFlags.XPOnName and PLAYER_NAME_IN_BOX_Y or PLAYER_NAME_Y)
end

-- Forever's atlas fills have 15% transparent rows top and bottom (65% solid), so stretched over the bar they fall short of a
-- full-height fill. Cull's fill and the segment fills use unpadded textures, with the masks released.
local HEALTH_SEGMENT_FILL_TEXTURE = "Interface\\Buttons\\WHITE8X8"
local HEALTH_MASKED_BARS = { "PlayerFrameHealthBarAnimatedLoss", "PlayerFrameTempMaxHealthLoss" }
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

-- Forever gets the generated chrome (one big bar box), so the slot is exactly the fill.
local function FitForeverHealthBar(hbc, hb)
  hbc:SetHeight(HEALTH_CONTAINER_HEIGHT)
  hb:SetHeight(HEALTH_CONTAINER_HEIGHT)
  hb:ClearAllPoints()
  hb:SetPoint("TOPLEFT", hbc, "TOPLEFT", HEALTH_FILL_LEFT_X, HEALTH_FILL_TOP_Y)
  hb:SetWidth(HEALTH_FILL_WIDTH)
  hb:SetHeight(HEALTH_FILL_HEIGHT)
  ApplyPlayerFrameArt()
  HideStockPlayerGlows()
  UseCullHealthFill(hbc, hb)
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

-- Optional: hide only visuals (fill texture + mask) instead of the full bar.
local function HidePowerBarVisuals()
  local b = GetPlayerManaBar()
  if not b then return end

  ---@param obj table?
  local function kill(obj)
    if not obj or obj.__killed then return end
    obj.__killed = true
    ForceAlpha0(obj)
    if obj.SetAlpha then
      hooksecurefunc(obj, "SetAlpha", function(self, alpha) if alpha ~= 0 then self:SetAlpha(0) end end)
    end
  end

  ---@diagnostic disable-next-line: undefined-field
  kill(b.texture)
  kill(b.ManaBarMask)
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

-- ============
-- Portrait hit/heal numbers overlay
-- ============
local function HideHitIndicator(h)
  if not h or h.__ticker then return end
  h.__ticker = C_Timer.NewTicker(0.2, function()
    if h then ForceAlpha0(h) end
  end)
end

local function HidePlayerHitIndicator()
  local main = GetPlayerFrameContentMain()
  HideHitIndicator(main and main.HitIndicator)
end

local function HidePlayerAttackIcon()
  local contextual = PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual
  KillTexture(contextual and contextual.AttackIcon)
end

local REST_LEVEL_TEXT = "Zz"

local function ShowRestLevelText()
  local text = _G.PlayerLevelText
  if text and IsResting and IsResting() then text:SetText(REST_LEVEL_TEXT) end
end

local function UpdateRestLevelText()
  local text = _G.PlayerLevelText
  if not text then return end
  if IsResting and IsResting() then
    ShowRestLevelText()
  else
    text:SetText(tostring((UnitEffectiveLevel or UnitLevel)("player")))
  end
end

-- The level badge says Zz while resting, so the looping rest icon is hidden. Blizzard rewrites the level on its own updates; the hook puts the Zz back.
local function UseRestLevelText()
  local contextual = PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual
  KillTexture(contextual and contextual.PlayerRestLoop)
  if not _G.__CULL_RestLevelHooked and PlayerFrame_UpdateLevel then
    hooksecurefunc("PlayerFrame_UpdateLevel", ShowRestLevelText)
    _G.__CULL_RestLevelHooked = true
  end
  UpdateRestLevelText()
end

local function HidePetHitIndicator()
  HideHitIndicator(PetHitIndicator)
end

-- ============
-- UI error messages (Out of range, Not enough mana, etc.)
-- ============
local function HideUIErrors()
  if not UIErrorsFrame then return end
  UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE")
end

-- ============
-- Auto-mark square in 5-man content as tank
-- NOTE: SetRaidTarget() is protected for addons in 12.0.1.
--       Blizzard's /tm slash command still works. Leaving stub for future approach.
-- ============

-- ============
-- PVP art on player + target frames (faction icons, prestige portraits/badges, timer text)
-- ============
local function HidePvpElements(container)
  if not container then return end
  local keys = { "PVPIcon", "PvpIcon", "PrestigePortrait", "PrestigeBadge" }
  for _, key in ipairs(keys) do
    local tex = container[key]
    if tex then
      ForceAlpha0(tex)
    end
  end
end

local function HidePvpArt()
  -- Player frame
  if not ForeverStockFrame() then
    local playerCtx = PlayerFrame
      and PlayerFrame.PlayerFrameContent
      and PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual
    HidePvpElements(playerCtx)

    local timerText = _G.PlayerPVPTimerText
    if timerText then
      ForceAlpha0(timerText)
    end

    if not _G.__CULL_PvpPlayerHooked and PlayerFrame_UpdatePvPStatus then
      hooksecurefunc("PlayerFrame_UpdatePvPStatus", function()
        HidePvpElements(playerCtx)
        if timerText then ForceAlpha0(timerText) end
      end)
      _G.__CULL_PvpPlayerHooked = true
    end
  end

  -- Target frame
  local targetCtx = TargetFrame
    and TargetFrame.TargetFrameContent
    and TargetFrame.TargetFrameContent.TargetFrameContentContextual
  HidePvpElements(targetCtx)

  if not _G.__CULL_PvpTargetHooked and TargetFrame and TargetFrame.CheckFaction then
    hooksecurefunc(TargetFrame, "CheckFaction", function(self)
      local ctx = self.TargetFrameContent
        and self.TargetFrameContent.TargetFrameContentContextual
      HidePvpElements(ctx)
    end)
    _G.__CULL_PvpTargetHooked = true
  end
end

-- ============
-- Extra action button art (ornamental frame around the button)
-- ============
local function HideExtraActionButtonArt()
  local bar = ExtraActionBarFrame
  if not bar or not bar.button then return end

  local style = bar.button.style
  if not style then return end

  ForceAlpha0(style)

  if not bar.__cullStyleHooked then
    hooksecurefunc("ExtraActionBar_Update", function()
      ForceAlpha0(style)
    end)
    bar.__cullStyleHooked = true
  end
end

-- ============
-- PTR/Beta feedback prompt (PTR_IssueReporter). Its own SetFrameLocation
-- re-anchors it on every OnShow, so we HookScript to re-apply ours after.
-- ============
local PTR_FEEDBACK_X_PADDING = 8
local PTR_FEEDBACK_Y_PADDING = 8

local function RepositionPTRFeedback()
  local f = _G.PTR_IssueReporter
  if not f then return end

  local function reposition()
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", PTR_FEEDBACK_X_PADDING, -PTR_FEEDBACK_Y_PADDING)
  end

  reposition()
  if not f.__cullOnShowHooked then
    f:HookScript("OnShow", reposition)
    f.__cullOnShowHooked = true
  end
end

-- ============
-- Apply (combat-safe)
-- ============
local function ApplyImpl()
  HidePetPowerBar()
  HideTargetComboPoints()
  HideUIErrors()

  if not ForeverStockFrame() then
    HideClassResourceBars()
    HideAlternatePowerBars()
    HidePowerBar()
    HidePowerFeedback()
    HidePlayerHitIndicator()
    HidePlayerAttackIcon()
    UseRestLevelText()
  end
  HidePetHitIndicator()
  HidePvpArt()
  HideExtraActionButtonArt()
  HideDefaultXPBar()
  UpdateCullXPBar()
  RepositionPTRFeedback()
end

local function ApplySafe()
  if InCombatLockdown() then return end
  ApplyImpl()
end

-- ============
-- Events
-- ============
local ev = CreateFrame("Frame")
for event in pairs(EVENTS) do
  ev:RegisterEvent(event)
end
ev:SetScript("OnEvent", function(_, event)
  UpdateCombatGlow()
  if event == "PLAYER_REGEN_DISABLED" then
    ShowCombatEnter()
    return
  elseif event == "PLAYER_REGEN_ENABLED" then
    ShowCombatLeave()
    -- fall through to ApplySafe()
  elseif event == "PLAYER_UPDATE_RESTING" then
    if IsResting and IsResting() then
      ShowRestedEnter()
    else
      ShowRestedLeave()
    end
    UpdateRestLevelText()
    UpdateCullXPBar()
    return
  end

  ApplySafe()

end)

C_Timer.After(1, ApplySafe)

-- ============
-- Slash commands
-- ============
SLASH_RL1 = "/rl"
SlashCmdList["RL"] = function() ReloadUI() end

-- ============
-- Feature Registry
-- ============
CullFeatures = {}
local mainFeatures = {
  { module = "Core", label = "Class Resource Bars", description = "Hides combo points, runes, shards, insanity, etc. below player portrait" },
  { module = "Core", label = "Alternate Power Bars", description = "Hides stagger, soul fragments, ebon might bars and swaps frame chrome to 1-bar variant" },
  { module = "Core", label = "Pet Power Bar", description = "Hides pet mana bar" },
  { module = "Core", label = "Target Combo Points", description = "Hides combo points on target frame" },
  { module = "Core", label = "Player Power Bar", description = "Hides energy/mana bar via alpha" },
  { module = "Core", label = "Power Feedback Flash", description = "Hides mana/energy feedback overlay" },
  { module = "Core", label = "Player Hit Indicator", description = "Hides hit/heal numbers on player portrait" },
  { module = "Core", label = "Pet Hit Indicator", description = "Hides hit/heal numbers on pet portrait" },
  { module = "Core", label = "UI Error Messages", description = "Suppresses \"Out of range\", \"Not enough mana\", etc." },
  { module = "Core", label = "PvP Art", description = "Hides faction icons, prestige badges on player and target frames" },
  { module = "Core", label = "Extra Action Button Art", description = "Hides ornamental frame around extra action button" },
  { module = "Core", label = "PTR Feedback Position", description = "Moves the PTR/Beta feedback prompt to the top-left corner" },
  { module = "Core", label = "Combat Notice", description = "Shows red/green text on combat enter/leave" },
  { module = "Core", label = "Rested Level Text", description = "Shows a still Zz in place of the player level while resting, and hides the looping rest icon" },
  { module = "Core", label = "/rl", description = "Reload UI shortcut" },
}
for _, entry in ipairs(mainFeatures) do
  table.insert(CullFeatures, entry)
end
if CullFlags.XPBar then
  table.insert(CullFeatures, { module = "Core", label = "Custom XP Bar", description = "Replaces the default experience bar with a purple bar (blue while rested) under the player portrait" })
end
if CullFlags.HealthClassColor then
  table.insert(CullFeatures, { module = "Core", label = "Class Colored Health Bar", description = "Tints the player frame health bar with your class color instead of green" })
end
-- GENERATED, edit src/modules/main.lua
