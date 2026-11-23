-- Cull: Sparkles
-- Twinkling sparkles on the herb or ore the game picks as your interact target.
-- Ported from NodeSight Sparkles: they sit on the soft interact target's nameplate.

if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlates and C_CVar
  and NamePlateDriverFrame and UnitIsGameObject) then return end

local random = math.random
local floor, max, min = math.floor, math.max, math.min

local PICTURE = 984391
local CORE = 0.45
local CORE_LIGHT = 0.6
local APPEAR_TIME = 1
local FADE_TIME = 0.3
local MAX_FRAME_STEP = 0.1
local TWINKLE_RISE, TWINKLE_MIN_SCALE = 0.1, 0.3
local ZOOM_AT, NODE_AWAY = 15, 10
local ZOOM_MIN, ZOOM_MAX = 0.4, 2.5
local ZOOM_CHECK = 0.1
local SIZE_MIN, SIZE_MAX = 30, 300
local HEIGHT_MIN, HEIGHT_MAX = -150, 150
local COUNT_MIN, COUNT_MAX = 1, 20
local DEFAULTS = { enabled = true, size = 100, height = -60, count = 9 }
local INTERACT_RANGE, INTERACT_RANGE_LEAST = "30", 15
local CVARS = {
  { "SoftTargetIconGameObject", "1" },
  { "SoftTargetInteractArc", "2" },
  { "SoftTargetInteractRange", INTERACT_RANGE, least = INTERACT_RANGE_LEAST },
}

local sparkles, spare, leaving, hidden = {}, {}, {}, {}
local pendingSetup = false
local zoomScale = 1
local Recycle

local function DB()
  CullSparklesDB = CullSparklesDB or {}
  local db = CullSparklesDB
  for key, value in pairs(DEFAULTS) do
    if db[key] == nil then db[key] = value end
  end
  db.saved, db.applied = db.saved or {}, db.applied or {}
  return db
end

local function Lighter(r, g, b)
  return r + (1 - r) * CORE_LIGHT, g + (1 - g) * CORE_LIGHT, b + (1 - b) * CORE_LIGHT
end

local function Twinkle(texture, time, delay)
  local group = texture:CreateAnimationGroup()
  group:SetLooping("REPEAT")
  group:SetToFinalAlpha(true)
  local function Step(kind, order, startDelay)
    local animation = group:CreateAnimation(kind)
    animation:SetDuration(time)
    animation:SetOrder(order)
    if startDelay then animation:SetStartDelay(startDelay) end
    return animation
  end
  local fadeIn = Step("Alpha", 1, delay)
  fadeIn:SetFromAlpha(0)
  fadeIn:SetToAlpha(1)
  local growIn = Step("Scale", 1, delay)
  growIn:SetScaleFrom(TWINKLE_MIN_SCALE, TWINKLE_MIN_SCALE)
  growIn:SetScaleTo(1, 1)
  local fadeOut = Step("Alpha", 2)
  fadeOut:SetFromAlpha(1)
  fadeOut:SetToAlpha(0)
  local shrink = Step("Scale", 2)
  shrink:SetScaleFrom(1, 1)
  shrink:SetScaleTo(TWINKLE_MIN_SCALE, TWINKLE_MIN_SCALE)
  return group, Step("Translation", 1, delay), Step("Translation", 2)
end

local function Place(frame, part)
  local size = DB().size
  local s = size * (0.2 + 0.2 * random())
  local x, y = (random() - 0.5) * size, (random() - 0.5) * size
  for texture, scale in pairs({ [part.texture] = 1, [part.core] = CORE }) do
    texture:SetSize(s * scale, s * scale)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", frame, "CENTER", x, y)
  end
end

local function NewTwinkle(frame)
  local texture = frame:CreateTexture(nil, "OVERLAY")
  texture:SetTexture(PICTURE)
  texture:SetBlendMode("ADD")
  local core = frame:CreateTexture(nil, "OVERLAY", nil, 1)
  core:SetTexture(PICTURE)
  core:SetBlendMode("ADD")
  core:SetVertexColor(Lighter(1, 1, 1))
  local part = { texture = texture, core = core }
  local time, delay = 0.5 + 0.7 * random(), random()
  local group, riseIn, riseOut = Twinkle(texture, time, delay)
  local coreGroup, coreRiseIn, coreRiseOut = Twinkle(core, time, delay)
  part.group, part.coreGroup = group, coreGroup
  local function Respawn()
    Place(frame, part)
    for _, rise in ipairs({ riseIn, riseOut, coreRiseIn, coreRiseOut }) do rise:SetOffset(0, DB().size * TWINKLE_RISE) end
  end
  group:SetScript("OnLoop", Respawn)
  Respawn()
  return part
end

local function ShowTwinkles(frame, count)
  local parts = frame.parts
  for i = 1, count do
    local part = parts[i]
    if not part then
      part = NewTwinkle(frame)
      parts[i] = part
    end
    part.texture:Show()
    part.core:Show()
    if not part.group:IsPlaying() then part.group:Play() end
    if not part.coreGroup:IsPlaying() then part.coreGroup:Play() end
  end
  for i = count + 1, #parts do
    parts[i].group:Stop()
    parts[i].coreGroup:Stop()
    parts[i].texture:Hide()
    parts[i].core:Hide()
  end
end

local function Animate(frame, elapsed)
  elapsed = min(elapsed, MAX_FRAME_STEP)
  local goal = frame.leaving and 0 or 1
  local step = elapsed / (frame.leaving and FADE_TIME or APPEAR_TIME)
  frame.fade = frame.fade < goal and min(goal, frame.fade + step) or max(goal, frame.fade - step)
  frame:SetAlpha(frame.fade)
  if frame.leaving and frame.fade == 0 then return Recycle(frame) end
  if not frame.leaving and frame.fade == 1 then frame:SetScript("OnUpdate", nil) end
end

Recycle = function(frame)
  frame:Hide()
  ShowTwinkles(frame, 0)
  frame:ClearAllPoints()
  frame:SetParent(nil)
  if leaving[frame.plate] == frame then leaving[frame.plate] = nil end
  frame.leaving = nil
  spare[#spare + 1] = frame
end

local function ZoomScale()
  local zoom = GetCameraZoom and GetCameraZoom()
  if type(zoom) ~= "number" or IsSecret(zoom) then return 1 end
  return min(ZOOM_MAX, max(ZOOM_MIN, (ZOOM_AT + NODE_AWAY) / (max(0, zoom) + NODE_AWAY)))
end

local zoomWatch = CreateFrame("Frame")
zoomWatch:Hide()
zoomWatch.wait = 0
zoomWatch:SetScript("OnUpdate", function(self, elapsed)
  self.wait = self.wait - elapsed
  if self.wait > 0 then return end
  self.wait = ZOOM_CHECK
  local scale = ZoomScale()
  if scale == zoomScale then return end
  zoomScale = scale
  for _, frame in pairs(sparkles) do frame:SetScale(scale) end
end)

local function ShowSparkles(plate)
  local frame = sparkles[plate]
  if not frame and leaving[plate] then
    frame, leaving[plate] = leaving[plate], nil
    frame.leaving, sparkles[plate] = nil, frame
  end
  if not frame then
    frame = table.remove(spare)
    if not frame then
      frame = CreateFrame("Frame")
      frame.parts = {}
    end
    frame:SetParent(plate)
    frame.fade = 0
    sparkles[plate] = frame
  end
  local db = DB()
  frame.plate = plate
  zoomScale = ZoomScale()
  frame:SetScale(zoomScale)
  frame:SetSize(db.size, db.size)
  frame:ClearAllPoints()
  frame:SetPoint("CENTER", plate, "BOTTOM", 0, db.height)
  ShowTwinkles(frame, db.count)
  frame:SetScript("OnUpdate", Animate)
  frame:SetAlpha(frame.fade)
  frame:Show()
  zoomWatch:Show()
end

local function HideSparkles(plate, gently)
  local frame = sparkles[plate]
  if not frame then
    if not gently and leaving[plate] then Recycle(leaving[plate]) end
    return
  end
  sparkles[plate] = nil
  if gently and frame:IsVisible() then
    frame.leaving, leaving[plate] = true, frame
    frame:SetScript("OnUpdate", Animate)
  else
    Recycle(frame)
  end
  if not next(sparkles) then zoomWatch:Hide() end
end

local function HasName(name, needle, other)
  if IsSecret(name) or type(name) ~= "string" then return false end
  name = name:lower()
  return name:find(needle, 1, true) ~= nil or (other ~= nil and name:find(other, 1, true) ~= nil)
end

local function IsNodeIcon(icon)
  if not icon:IsShown() then return false end
  local texture, atlas = icon:GetTexture(), icon:GetAtlas()
  return HasName(texture, "herb") or HasName(atlas, "herb")
    or HasName(texture, "mine", "mining") or HasName(atlas, "mine", "mining")
end

local function SetHidden(unitFrame, hide)
  unitFrame:SetAlpha(hide and 0 or 1)
  hidden[unitFrame] = hide or nil
end

local function Update(unit)
  if not unit:find("^nameplate%d+$") then return end
  local plate = C_NamePlate.GetNamePlateForUnit(unit)
  local unitFrame = plate and plate.UnitFrame
  if not unitFrame then return end
  if DB().enabled and UnitIsGameObject(unit) then
    SetHidden(unitFrame, true)
    local softTarget = unitFrame["SoftTargetFrame"]
    if softTarget and IsNodeIcon(softTarget.Icon) then ShowSparkles(plate) else HideSparkles(plate, true) end
  else
    if hidden[unitFrame] then SetHidden(unitFrame, false) end
    HideSparkles(plate)
  end
end

local function UpdateAll()
  for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
    local unit = plate.UnitFrame and plate.UnitFrame["unit"]
    if unit then Update(unit) end
  end
end

hooksecurefunc(NamePlateDriverFrame, "OnNamePlateAdded", function(_, unit) Update(unit) end)
hooksecurefunc(NamePlateDriverFrame, "OnSoftTargetUpdate", UpdateAll)
if CompactUnitFrame_UpdateCenterStatusIcon then
  hooksecurefunc("CompactUnitFrame_UpdateCenterStatusIcon", function(frame)
    if hidden[frame] then frame:SetAlpha(0) end
  end)
end

local function Same(a, b)
  return a == b or (tonumber(a) ~= nil and tonumber(a) == tonumber(b))
end

local function PutBack(db, cvar)
  local old, mine = db.saved[cvar], db.applied[cvar]
  if old ~= nil and mine ~= nil and Same(C_CVar.GetCVar(cvar), mine) then C_CVar.SetCVar(cvar, old) end
  db.saved[cvar], db.applied[cvar] = nil, nil
end

local function Setup()
  if InCombatLockdown() then
    pendingSetup = true
    return
  end
  pendingSetup = false
  local db = DB()
  for _, entry in ipairs(CVARS) do
    local cvar, value = entry[1], entry[2]
    local old = C_CVar.GetCVar(cvar)
    if not db.enabled then
      PutBack(db, cvar)
    elseif old ~= nil and not Same(old, value) and not (entry.least and (tonumber(old) or 0) >= entry.least) then
      C_CVar.SetCVar(cvar, value)
      if Same(C_CVar.GetCVar(cvar), value) then
        if db.saved[cvar] == nil then db.saved[cvar] = old end
        db.applied[cvar] = value
      end
    end
  end
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("PLAYER_LOGOUT")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
watcher:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGOUT" then
    local db = DB()
    if not InCombatLockdown() then
      for _, entry in ipairs(CVARS) do PutBack(db, entry[1]) end
    end
  elseif event ~= "PLAYER_REGEN_ENABLED" or pendingSetup then
    Setup()
    UpdateAll()
  end
end)

local function Refresh()
  for plate, frame in pairs(sparkles) do
    sparkles[plate] = nil
    Recycle(frame)
  end
  UpdateAll()
end

local function Number(word, low, high)
  local value = tonumber(word)
  return value and min(high, max(low, value)) or nil
end

CullCommands = CullCommands or {}
CullCommandUsage = CullCommandUsage or {}
CullCommandUsage["sparkles"] = "on, off, size <n>, height <n>, count <n>, reset"
CullCommands["sparkles"] = function(_, words)
  local db, action, value = DB(), words[2] and words[2]:lower(), words[3]
  local number
  if action == "size" then number = Number(value, SIZE_MIN, SIZE_MAX) end
  if action == "height" then number = Number(value, HEIGHT_MIN, HEIGHT_MAX) end
  if action == "count" then number = Number(value, COUNT_MIN, COUNT_MAX) end
  if action == "on" or action == "off" then
    db.enabled = action == "on"
    Setup()
  elseif number then
    db[action] = floor(number)
  elseif action == "reset" then
    for _, key in ipairs({ "size", "height", "count" }) do db[key] = DEFAULTS[key] end
  else
    return CullPrint("Usage: /cull sparkles " .. CullCommandUsage["sparkles"])
  end
  Refresh()
  CullPrint(string.format("sparkles %s, size %d, height %d, count %d", db.enabled and "on" or "off", db.size, db.height, db.count))
end

table.insert(CullFeatures, {
  module = "Sparkles",
  label = "Herb and ore sparkles",
  description = "Twinkling sparkles on the herb or ore you can gather. /cull sparkles on or off",
})
-- GENERATED, edit src/modules/sparkles.lua
