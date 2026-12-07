-- Cull/main.lua
local ADDON_NAME = ...
CullAddonPath = "Interface\\AddOns\\" .. ADDON_NAME .. "\\"

-- Feature flags, flipped by editing this table. XPBar is the old bar under the portrait, being sunset.
-- TargetComboPoints true keeps Blizzard's combo points on the target frame, false (default) hides them.
-- XPOnName and XPOnPortrait are alternatives: at most one is on, and if both are set the portrait ring wins.
-- ShortChannelNames true shortens chat prefixes to [1] and [P] by replacing AddMessage, which taints chat (docs/chat-taint.md).
-- OffHandBar true shows an off hand swing timer row next to the main hand one on forever, false (default) hides it.
-- A table already in CullFlags (the tests and scripts/fakewow.py set one) replaces this one whole.
CullFlags = CullFlags or {
  TargetComboPoints = false,
  XPBar = false,
  XPOnName = false,
  XPOnPortrait = true,
  HealthClassColor = true,
  PlayerName = false,
  HealthText = false,
  CastFlash = true,
  ShortChannelNames = false,
  OffHandBar = false,
}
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

-- Registers an event the client may not have: an unknown name is skipped instead of raising.
function CullRegisterEvent(frame, event)
  return pcall(frame.RegisterEvent, frame, event)
end

-- ============
-- Debug log (docs/debug-mode.md). CullDebug.enabled and CullDebug.categories decide what is kept.
-- ============
local LOG_MAX_LINES = 2000
local LOG_MAX_AGE_DAYS = 3
local SECONDS_PER_DAY = 86400
local SECRET_TEXT = "secret"

-- True when debug mode and this category are on. Call it before building expensive arguments.
function CullLogActive(category)
  local debug = CullDebug
  return debug ~= nil and debug.enabled == true and debug.categories ~= nil and debug.categories[category] == true
end

-- Keeps "HH:MM:SS category message" when the category is on. Every argument is shown as text, secrets as "secret".
function CullLog(category, message, ...)
  if not CullLogActive(category) then return end
  local count = select("#", ...)
  local shown = {}
  for i = 1, count do
    local value = select(i, ...)
    shown[i] = IsSecret(value) and SECRET_TEXT or tostring(value)
  end
  local ok, text = pcall(string.format, message, unpack(shown, 1, count))
  if not ok then text = message .. " (bad format)" end
  local line = date("%H:%M:%S") .. " " .. category .. " " .. text
  local log = CullDebug.log or {}
  CullDebug.log = log
  table.insert(log, line)
  while #log > LOG_MAX_LINES do table.remove(log, 1) end
  CullDebug.logStamp = time()
  if CullDebug.echo then CullPrint(line) end
end

-- Drops a log nobody has written to for LOG_MAX_AGE_DAYS, so a forgotten one is not parsed at every login.
function CullLogExpire()
  local debug = CullDebug
  if debug and debug.log and debug.logStamp and time() - debug.logStamp > LOG_MAX_AGE_DAYS * SECONDS_PER_DAY then
    debug.log, debug.logStamp = nil, nil
  end
end
CullLogExpire()

local logLogin = CreateFrame("Frame")
CullRegisterEvent(logLogin, "PLAYER_LOGIN")
logLogin:SetScript("OnEvent", function()
  if CullDebug and CullDebug.enabled then
    CullPrint("Debug mode is on, " .. #(CullDebug.log or {}) .. " log lines. /cull debug off to stop.", CullColors.alert)
  end
end)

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

-- Shared accessor for the health bar / mana bar / hit indicator container.
---@return table?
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
---@param tex table?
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

local function HideTargetComboPoints()
  if CullFlags.TargetComboPoints then return end
  ---@type table
  local tf = TargetFrame or {}

  local cp =
      _G.ComboFrame
      or tf.ComboPoints
      ---@diagnostic disable-next-line: undefined-field
      or _G.TargetFrameComboPoints
      or (tf.TargetFrameContent
          and tf.TargetFrameContent.TargetFrameContentMain
          and tf.TargetFrameContent.TargetFrameContentMain.ComboPoints)

  KillTexture(cp)
end

-- Helpers playerframe.lua reads, which loads right after this file.
CullFrameUtil = {
  ForceAlpha0 = ForceAlpha0,
  GetPlayerFrameContentMain = GetPlayerFrameContentMain,
  GetPlayerManaBar = GetPlayerManaBar,
  KillTexture = KillTexture,
}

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
  if not CullPlayerFrame.ForeverStockFrame() then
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

  if not CullPlayerFrame.ForeverStockFrame() then
    HideClassResourceBars()
    HideAlternatePowerBars()
    CullPlayerFrame.HidePowerBar()
    CullPlayerFrame.HidePowerFeedback()
    HidePlayerHitIndicator()
    HidePlayerAttackIcon()
    UseRestLevelText()
  end
  HidePetHitIndicator()
  HidePvpArt()
  HideExtraActionButtonArt()
  CullPlayerFrame.HideDefaultXPBar()
  CullPlayerFrame.UpdateCullXPBar()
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
  CullPlayerFrame.UpdateCombatGlow()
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
    CullPlayerFrame.UpdateCullXPBar()
    return
  end

  ApplySafe()

end)

C_Timer.After(1, ApplySafe)

-- ============
-- Feature Registry
-- ============
CullFeatures = {}
local mainFeatures = {
  { module = "Core", label = "Class Resource Bars", description = "Hides combo points, runes, shards, insanity, etc. below player portrait" },
  { module = "Core", label = "Alternate Power Bars", description = "Hides stagger, soul fragments, ebon might bars and swaps frame chrome to 1-bar variant" },
  { module = "Core", label = "Pet Power Bar", description = "Hides pet mana bar" },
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
}
for _, entry in ipairs(mainFeatures) do
  table.insert(CullFeatures, entry)
end
if not CullFlags.TargetComboPoints then
  table.insert(CullFeatures, { module = "Core", label = "Target Combo Points", description = "Hides the stock combo points on the target frame" })
end
if CullFlags.XPBar then
  table.insert(CullFeatures, { module = "Core", label = "Custom XP Bar", description = "Replaces the default experience bar with a purple bar (blue while rested) under the player portrait" })
end
if CullFlags.HealthClassColor then
  table.insert(CullFeatures, { module = "Core", label = "Class Colored Health Bar", description = "Tints the player frame health bar with your class color instead of green" })
end
-- GENERATED, edit src/modules/main.lua
