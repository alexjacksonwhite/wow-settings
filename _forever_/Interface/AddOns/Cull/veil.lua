-- Cull: Veil
-- Holds the UI at zero alpha after a reload or login until the cooldown manager has its icons, then fades it in.

local COOLDOWN_VIEWER_CVAR = "cooldownViewerEnabled"
local DATA_LOADED_EVENT = "COOLDOWN_VIEWER_DATA_LOADED"
local SETTLE_SECONDS = 0.25
local FAILSAFE_SECONDS = 4
local FADE_SECONDS = 0.3

if not (C_CVar and C_CVar.GetCVar and C_CooldownViewer and C_CooldownViewer.IsCooldownViewerAvailable and C_Timer) then return end
if C_CVar.GetCVar(COOLDOWN_VIEWER_CVAR) ~= "1" then return end

local veiled = true
local enteredWorld, dataLoaded = false, false
local restoreAlpha = UIParent:GetAlpha()
UIParent:SetAlpha(0)

local ev = CreateFrame("Frame")

local function Release(reason)
  if not veiled then return end
  veiled = false
  ev:UnregisterAllEvents()
  CullLog("veil", "released: %s", reason)
  if UIFrameFadeIn then
    UIFrameFadeIn(UIParent, FADE_SECONDS, 0, restoreAlpha)
  else
    UIParent:SetAlpha(restoreAlpha)
  end
end

local function ReleaseWhenSettled()
  if not (enteredWorld and dataLoaded) then return end
  C_Timer.After(SETTLE_SECONDS, function() Release("cooldown manager data loaded") end)
end

ev:RegisterEvent("PLAYER_ENTERING_WORLD")
CullRegisterEvent(ev, DATA_LOADED_EVENT)
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_ENTERING_WORLD" then
    enteredWorld = true
    if not C_CooldownViewer.IsCooldownViewerAvailable() then return Release("cooldown manager unavailable") end
    C_Timer.After(FAILSAFE_SECONDS, function() Release("timed out") end)
  else
    dataLoaded = true
  end
  ReleaseWhenSettled()
end)

table.insert(CullFeatures, {
  module = "Core",
  label = "Reload Veil",
  description = "Hides the UI after a reload until the cooldown manager has its icons, then fades it in",
})
-- GENERATED, edit src/modules/veil.lua
