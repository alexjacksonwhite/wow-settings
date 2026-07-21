-- Cull/main.lua
local ADDON_NAME = ...
CullAddonPath = "Interface\\AddOns\\" .. ADDON_NAME .. "\\"

-- ============
-- CVars managed by Cull (forced on every apply; retried after combat via PLAYER_REGEN_ENABLED)
-- ============
local CVARS = {
  comboPointLocation = {
    force   = "0",
    desc    = "Location of combo point display (0=hidden, 1=target frame, 2=player frame)",
    possible_values = { "0", "1", "2" },
  },
  UnitNameFriendlyPetName = {
    force   = "0",
    default = "1",
    desc    = "Show persistent friendly pet names (hunter pets, warlock demons, DK ghoul); no UI checkbox",
    possible_values = { "0", "1" },
  },
  UnitNameFriendlyGuardianName = {
    force   = "0",
    default = "0",
    desc    = "Show temporary guardian names (short-lived summons); no UI checkbox",
    possible_values = { "0", "1" },
  },
  UnitNameFriendlyTotemName = {
    force   = "0",
    default = "0",
    desc    = "Show friendly totem and ground object names; no UI checkbox",
    possible_values = { "0", "1" },
  },
  UnitNameFriendlyMinionName = {
    force   = "0",
    default = "0",
    desc    = "Show bulk minion names (Army of the Dead ghouls, demonology wild imps)",
    possible_values = { "0", "1" },
  },
  UnitNamePlayerGuild = {
    force   = "0",
    desc    = "Show guild name under player nameplates",
    possible_values = { "0", "1" },
  },
  UnitNamePlayerPVPTitle = {
    force   = "0",
    desc    = "Show PvP title under player nameplates",
    possible_values = { "0", "1" },
  },
  UnitNameGuildTitle = {
    force   = "0",
    desc    = "Show guild title under player nameplates",
    possible_values = { "0", "1" },
  },
}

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
  CVAR_UPDATE                   = "cvar flipped",
  GROUP_ROSTER_UPDATE           = "party change",
  PLAYER_UPDATE_RESTING         = "rested area change",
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
  enterColor       = { 0.9, 0.3, 0.3 },
  leaveColor       = { 0.4, 0.8, 0.5 },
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
  color            = { 0.6, 0.75, 1.0 },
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
  color            = { 1.0, 0.85, 0.55 },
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
  f.left:SetTextColor(color[1], color[2], color[3], 1)
  f.right:SetTextColor(color[1], color[2], color[3], 1)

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

-- ============
-- CVar helpers (SetCVar is protected — never call during combat lockdown)
-- ============
-- Silently skips if called during combat lockdown. This is intentional —
-- PLAYER_REGEN_ENABLED triggers ApplySafe() -> ApplyCVars() after combat ends,
-- so any skipped writes are retried automatically.
local function SetCVarSafe(name, value)
  if not SetCVar then return end
  C_Timer.After(0, function()
    if InCombatLockdown() then return end
    SetCVar(name, value)
  end)
end

local function ApplyCVars()
  for name, cvar in pairs(CVARS) do
    SetCVarSafe(name, cvar.force)
  end
end

local function HideTargetComboPoints()
  local tf = TargetFrame
  if not tf then return end

  local cp =
      tf.ComboPoints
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

-- ============
-- Power bar visuals (energy fill) + feedback flash
-- ============
local function GetPlayerManaBar()
  return PlayerFrame
    and PlayerFrame.PlayerFrameContent
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.ManaBarArea.ManaBar
end

-- Permanently kill a texture by hiding it and neutering the methods Blizzard
-- uses to re-show it. No tickers, no fighting, no taint.
local function KillTexture(tex)
  if not tex or tex.__cullKilled then return end
  tex:SetAlpha(0)
  tex:Hide()
  tex.SetAlpha = function() end
  tex.Show = function() end
  tex.SetShown = function() end
  tex.__cullKilled = true
end

-- Health-only player frame dimensions (default: 19px bar, 31px mask, mask offset +6)
local HEALTH_ONLY_BAR_HEIGHT = 32
local HEALTH_ONLY_MASK_HEIGHT = 50
local HEALTH_ONLY_MASK_TOP_OFFSET = 10

-- Solid backdrop painted under the health fill to hide the chrome's baked-in
-- health/mana divider line when health depletes. Uses the same rounded atlas
-- as the fill so it matches the bar's corner shape.
local HEALTH_BACKDROP_ATLAS        = "UI-HUD-UnitFrame-Player-PortraitOn-Bar-Health"
local HEALTH_BACKDROP_COLOR        = { 0, 0, 0, 1 }
local HEALTH_BACKDROP_INSET_LEFT   = -0.25
local HEALTH_BACKDROP_INSET_RIGHT  = 0.0
local HEALTH_BACKDROP_INSET_TOP    = 0.0
local HEALTH_BACKDROP_INSET_BOTTOM = 1.5

-- Resize health bar to fill the power bar slot (health-only look).
local function EnlargeHealthBar()
  local hbc = PlayerFrame
    and PlayerFrame.PlayerFrameContent
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer
  if not hbc then return end

  local hb = hbc.HealthBar
  if hb then hb:SetHeight(HEALTH_ONLY_BAR_HEIGHT) end
  hbc:SetHeight(HEALTH_ONLY_BAR_HEIGHT)
  if hbc.HealthBarMask and hb then
    hbc.HealthBarMask:SetHeight(HEALTH_ONLY_MASK_HEIGHT)
    hbc.HealthBarMask:SetPoint("TOPLEFT", hb, "TOPLEFT", -2, HEALTH_ONLY_MASK_TOP_OFFSET)
  end

  -- Paint a solid backdrop under the health fill so the chrome's baked-in
  -- health/mana divider line doesn't show through when health depletes.
  if hb and not hbc.__cullBackdrop then
    local bd = hbc:CreateTexture(nil, "BACKGROUND")
    bd:SetAtlas(HEALTH_BACKDROP_ATLAS)
    bd:SetVertexColor(unpack(HEALTH_BACKDROP_COLOR))
    bd:SetPoint("TOPLEFT", hb, "TOPLEFT", HEALTH_BACKDROP_INSET_LEFT, HEALTH_BACKDROP_INSET_TOP)
    bd:SetPoint("BOTTOMRIGHT", hb, "BOTTOMRIGHT", HEALTH_BACKDROP_INSET_RIGHT, HEALTH_BACKDROP_INSET_BOTTOM)
    hbc.__cullBackdrop = bd
  end
end

-- Hides the power bar and frame chrome for a health-only player frame.
local function HidePowerBar()
  -- Enlarge health bar to fill the space
  EnlargeHealthBar()
  if not _G.__CULL_HealthBarHooked and PlayerFrame_ToPlayerArt then
    hooksecurefunc("PlayerFrame_ToPlayerArt", function() EnlargeHealthBar() end)
    _G.__CULL_HealthBarHooked = true
  end

  -- Hide power bar content
  local b = GetPlayerManaBar()
  if not b then return end
  if b.__hideTicker then return end

  b.__hideTicker = C_Timer.NewTicker(0.2, function()
    if b then
      ForceAlpha0(b) -- no :Hide()
    end
  end)
end

-- Optional: hide only visuals (fill texture + mask) instead of the full bar.
local function HidePowerBarVisuals()
  local b = GetPlayerManaBar()
  if not b then return end

  local function kill(obj)
    if not obj or obj.__killed then return end
    obj.__killed = true
    ForceAlpha0(obj)
    if obj.SetAlpha then obj.SetAlpha = function() end end
  end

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
  HideHitIndicator(PlayerFrame
    and PlayerFrame.PlayerFrameContent
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator)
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
-- Apply (combat-safe)
-- ============
local function ApplyImpl()
  ApplyCVars()
  HideClassResourceBars()
  HideAlternatePowerBars()
  HidePetPowerBar()
  HideTargetComboPoints()
  HideUIErrors()

  -- Choose ONE of these two:
  HidePowerBar()          -- hides the whole power bar (alpha=0)
  -- HidePowerBarVisuals() -- hides just the fill visuals (texture/mask)

  HidePowerFeedback()
  HidePlayerHitIndicator()
  HidePetHitIndicator()
  HidePvpArt()
  HideExtraActionButtonArt()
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
ev:SetScript("OnEvent", function(_, event, arg1)
  if event == "PLAYER_REGEN_DISABLED" then
    ShowCombatEnter()
    return
  elseif event == "PLAYER_REGEN_ENABLED" then
    ShowCombatLeave()
    -- fall through to ApplySafe() so CVars reapply after combat
  elseif event == "PLAYER_UPDATE_RESTING" then
    if IsResting and IsResting() then
      ShowRestedEnter()
    else
      ShowRestedLeave()
    end
    return
  elseif event == "CVAR_UPDATE" then
    if not CVARS[arg1] then return end
    -- fall through to ApplySafe() to re-enforce the forced value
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
  { module = "Core", label = "Target Combo Points", description = "Hides combo points on target frame and disables CVar" },
  { module = "Core", label = "Friendly Unit Names", description = "Disables floating name text above friendly pets, guardians, totems, and minions" },
  { module = "Core", label = "Player Power Bar", description = "Hides energy/mana bar via alpha" },
  { module = "Core", label = "Power Feedback Flash", description = "Hides mana/energy feedback overlay" },
  { module = "Core", label = "Player Hit Indicator", description = "Hides hit/heal numbers on player portrait" },
  { module = "Core", label = "Pet Hit Indicator", description = "Hides hit/heal numbers on pet portrait" },
  { module = "Core", label = "UI Error Messages", description = "Suppresses \"Out of range\", \"Not enough mana\", etc." },
  { module = "Core", label = "PvP Art", description = "Hides faction icons, prestige badges on player and target frames" },
  { module = "Core", label = "Extra Action Button Art", description = "Hides ornamental frame around extra action button" },
  { module = "Core", label = "Combat Notice", description = "Shows red/green text on combat enter/leave" },
  { module = "Core", label = "/rl", description = "Reload UI shortcut" },
}
for _, entry in ipairs(mainFeatures) do
  table.insert(CullFeatures, entry)
end