-- Cull: Action Bar Mouseover
-- Makes action bars invisible until moused over (fade in/out)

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
}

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

local function SetupBar(cfg)
  local bar = _G[cfg.frame]
  if not bar or bar.__cullMouseoverHooked then return end

  bar:SetAlpha(0)
  bar.__cullHovered = false
  bar.__cullMouseoverHooked = true

  bar:HookScript("OnEnter", function() OnEnterBar(bar) end)
  bar:HookScript("OnLeave", function() OnLeaveBar(bar) end)

  for i = 1, cfg.count do
    local btn = _G[cfg.buttons .. i]
    HookChild(btn, bar)
  end

  -- MainActionBar extras: micro menu, bags
  if cfg.frame == "MainActionBar" then
    for _, name in ipairs({ "MicroMenuContainer", "BagsBar" }) do
      HookChild(_G[name], bar)
    end
  end

  -- Enforcement ticker: snap to 0 if Blizzard resets alpha while not hovered
  if not bar.__cullTicker then
    bar.__cullTicker = C_Timer.NewTicker(0.2, function()
      if not bar.__cullHovered and not activeFades[bar] then
        if bar:GetAlpha() > 0 then
          bar:SetAlpha(0)
        end
      end
    end)
  end
end

local function SetupAllBars()
  for _, cfg in ipairs(barConfig) do
    SetupBar(cfg)
  end
end

-- ============
-- Events
-- ============
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
ev:RegisterEvent("PET_BAR_UPDATE")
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
  description = "Hides all action bars until moused over (fade in/out)"
})
