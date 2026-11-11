-- Cull: Action Bar Mouseover
-- Makes action bars, the bag bar, and micro menu invisible until moused over
-- (fade in/out), and hides the main bar's end-cap artwork entirely

-- ============
-- Config
-- ============
local FADE_IN_DURATION = 0.15
local FADE_OUT_DURATION = 0.3
local LEAVE_DELAY = 0.15

local barConfig = {
  { frame = "MainActionBar",       buttons = "ActionButton",              count = 12 },
  { frame = "MultiBarBottomLeft", buttons = "MultiBarBottomLeftButton",  count = 12 },
  { frame = "MultiBarBottomRight",buttons = "MultiBarBottomRightButton", count = 12 },
  { frame = "MultiBarRight",      buttons = "MultiBarRightButton",       count = 12 },
  { frame = "MultiBarLeft",       buttons = "MultiBarLeftButton",        count = 12 },
  { frame = "MultiBar6",          buttons = "MultiBar6Button",           count = 12 },
  { frame = "MultiBar7",          buttons = "MultiBar7Button",           count = 12 },
  { frame = "StanceBar",           buttons = "StanceButton",              count = 10 },
  { frame = "PetActionBar",       buttons = "PetActionButton",           count = 10 },
  -- Bag slot count and micro menu buttons both vary (reagent bag, expansion
  -- unlocks), so these hook every descendant recursively instead of a fixed
  -- name/count list.
  { frame = "BagsBar",             dynamic = true },
  { frame = "MicroMenuContainer",  dynamic = true },
}

local function InProtectedActionBarState()
  return C_ActionBar and C_ActionBar.HasOverrideActionBar and (
    C_ActionBar.HasOverrideActionBar()
    or C_ActionBar.HasVehicleActionBar()
    or C_ActionBar.HasTempShapeshiftActionBar())
end

-- ============
-- Fade Engine
-- ============
local activeFades = {}
local fadeDriver = CreateFrame("Frame", "CullFadeDriver", UIParent)
fadeDriver:Hide()

fadeDriver:SetScript("OnUpdate", function(_, dt)
  local any = false
  for bar, fade in pairs(activeFades) do
    fade.elapsed = fade.elapsed + dt
    local progress = fade.elapsed / fade.duration
    if progress >= 1 then
      bar:SetAlpha(fade.targetAlpha)
      activeFades[bar] = nil
    else
      local alpha = fade.startAlpha + (fade.targetAlpha - fade.startAlpha) * progress
      bar:SetAlpha(alpha)
      any = true
    end
  end
  if not any then
    fadeDriver:Hide()
  end
end)

local function FadeBar(bar, targetAlpha, duration)
  if InProtectedActionBarState() then return end
  local currentAlpha = bar:GetAlpha()
  if math.abs(currentAlpha - targetAlpha) < 0.01 then
    bar:SetAlpha(targetAlpha)
    activeFades[bar] = nil
    return
  end
  activeFades[bar] = {
    startAlpha = currentAlpha,
    targetAlpha = targetAlpha,
    duration = duration,
    elapsed = 0,
  }
  fadeDriver:Show()
end

-- ============
-- Hover Handlers
-- ============
local function OnEnterBar(bar)
  if bar.__cullLeaveTimer then
    bar.__cullLeaveTimer:Cancel()
    bar.__cullLeaveTimer = nil
  end
  bar.__cullHovered = true
  FadeBar(bar, 1, FADE_IN_DURATION)
end

local function OnLeaveBar(bar)
  if bar.__cullLeaveTimer then
    bar.__cullLeaveTimer:Cancel()
  end
  bar.__cullLeaveTimer = C_Timer.NewTimer(LEAVE_DELAY, function()
    bar.__cullLeaveTimer = nil
    if bar:IsMouseOver() then
      return
    end
    bar.__cullHovered = false
    FadeBar(bar, 0, FADE_OUT_DURATION)
  end)
end

-- ============
-- Setup
-- ============
local function HookChild(child, bar)
  if not child or child.__cullBarHooked then return end
  child.__cullBarHooked = true
  child:HookScript("OnEnter", function() OnEnterBar(bar) end)
  child:HookScript("OnLeave", function() OnLeaveBar(bar) end)
end

-- Recurses every descendant so dynamically-created buttons (bag slots,
-- micro menu buttons) get hooked without a fixed name/count list.
local function HookChildrenRecursive(frame, bar)
  if not frame then return end
  for _, child in ipairs({ frame:GetChildren() }) do
    HookChild(child, bar)
    HookChildrenRecursive(child, bar)
  end
end

local function SetupBar(cfg)
  local bar = _G[cfg.frame]
  if not bar then return end

  if not bar.__cullMouseoverHooked then
    if InCombatLockdown() or InProtectedActionBarState() then return end

    bar:SetAlpha(0)
    bar.__cullHovered = false
    bar.__cullMouseoverHooked = true

    bar:HookScript("OnEnter", function() OnEnterBar(bar) end)
    bar:HookScript("OnLeave", function() OnLeaveBar(bar) end)

    -- Enforcement ticker: snap to 0 if Blizzard resets alpha while not hovered
    bar.__cullTicker = C_Timer.NewTicker(0.2, function()
      if InProtectedActionBarState() then return end
      if not bar.__cullHovered and not activeFades[bar] then
        if bar:GetAlpha() > 0 then
          bar:SetAlpha(0)
        end
      end
    end)
  end

  if cfg.dynamic then
    HookChildrenRecursive(bar, bar)
  else
    for i = 1, cfg.count do
      local btn = _G[cfg.buttons .. i]
      HookChild(btn, bar)
    end
  end
end

-- Permanently kill the main bar's gryphon/wyvern end-cap art by hiding it and re-hiding it after Blizzard
-- shows it. Post-hooks only: replacing the methods taints Blizzard's secure code when it calls them.
local function HideActionBarArt()
  local endCaps = MainActionBar and MainActionBar.EndCaps
  if not endCaps or endCaps.__cullKilled then return end
  endCaps:SetAlpha(0)
  endCaps:Hide()
  hooksecurefunc(endCaps, "SetAlpha", function(self, alpha) if alpha ~= 0 then self:SetAlpha(0) end end)
  hooksecurefunc(endCaps, "Show", function(self) self:Hide() end)
  hooksecurefunc(endCaps, "SetShown", function(self) self:Hide() end)
  endCaps.__cullKilled = true
end

local function SetupAllBars()
  for _, cfg in ipairs(barConfig) do
    SetupBar(cfg)
  end
  HideActionBarArt()
end

-- ============
-- Events
-- ============
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
ev:RegisterEvent("PET_BAR_UPDATE")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function()
  SetupAllBars()
end)

C_Timer.After(1, SetupAllBars)

-- ============
-- Feature Registry
-- ============
table.insert(CullFeatures, {
  module = "ActionBars",
  label = "Mouseover Action Bars",
  description = "Hides all action bars, the bag bar, and micro menu until moused over (fade in/out)"
})
table.insert(CullFeatures, {
  module = "ActionBars",
  label = "Action Bar Artwork",
  description = "Hides the gryphon/wyvern end-cap art on the main action bar"
})
-- GENERATED, edit src/modules/actionbar.lua
