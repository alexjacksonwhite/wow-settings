-- CullDev: runs script.lua once through Cull's debug eval. The result is saved by the next /reload.
-- Needs /cull debug on. A script runs once per id. ReloadUI is protected from addon code and from key bindings, so reload with /reload.
-- Install and write scripts with scripts/cull_dev.py. Design in docs/debug-mode.md.

local SCRIPT_DELAY = 3

local function PendingScript()
  local script = CullDevScript
  if not (CullDebug and CullDebug.enabled and CullDebugRunScript and type(script) == "table") then return end
  if script.id == nil or script.id == "" or script.id == CullDebug.scriptDone then return end
  if type(script.snippets) ~= "table" or #script.snippets == 0 then return end
  return script
end

local function RunScript()
  local script = PendingScript()
  if not script then return end
  CullDebugRunScript(script.snippets)
  CullDebug.scriptDone = script.id
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function()
  C_Timer.After(SCRIPT_DELAY, RunScript)
end)
