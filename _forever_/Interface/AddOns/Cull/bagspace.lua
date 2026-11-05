-- Cull/bagspace.lua
-- Warns in chat when general bag space is nearly full, scaled to however many slots this character has

local FREE_RATIO_WARNING = 0.10
local FREE_MIN_WARNING = 3
local LOGIN_DELAY = 2
local GENERAL_BAG_FAMILY = 0

if not (C_Container and C_Container.GetContainerNumFreeSlots) then return end

local LEVEL_OK, LEVEL_LOW, LEVEL_FULL = 0, 1, 2

local function CountGeneralSlots()
  local total, free = 0, 0
  for bag = 0, NUM_BAG_SLOTS do
    local bagFree, family = C_Container.GetContainerNumFreeSlots(bag)
    if (family or GENERAL_BAG_FAMILY) == GENERAL_BAG_FAMILY then
      total = total + C_Container.GetContainerNumSlots(bag)
      free = free + bagFree
    end
  end
  return total, free
end

local function LevelFor(total, free)
  if free <= 0 then return LEVEL_FULL end
  if free <= math.max(FREE_MIN_WARNING, math.ceil(total * FREE_RATIO_WARNING)) then return LEVEL_LOW end
  return LEVEL_OK
end

local lastLevel = LEVEL_OK
local lastFree
local ready = false
local itemArrived = false
local atMerchant = false

local function CheckBagSpace(force)
  local total, free = CountGeneralSlots()
  if total == 0 then return end
  local level = LevelFor(total, free)
  local message = "Bags: " .. (total - free) .. "/" .. total
  if level ~= LEVEL_OK then
    if force or level ~= lastLevel then
      CullPrint(message, level == LEVEL_FULL and "|cffff0000" or "|cffffcc00")
    end
  elseif lastLevel ~= LEVEL_OK or (atMerchant and free ~= lastFree) then
    CullPrint(message)
  end
  lastLevel, lastFree = level, free
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("ITEM_PUSH")
ev:RegisterEvent("LOOT_OPENED")
ev:RegisterEvent("MERCHANT_SHOW")
ev:RegisterEvent("MERCHANT_CLOSED")
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_ENTERING_WORLD" then
    ready = false
    C_Timer.After(LOGIN_DELAY, function()
      ready = true
      CheckBagSpace(true)
    end)
  elseif event == "MERCHANT_SHOW" then
    atMerchant = true
    if ready then CheckBagSpace(true) end
  elseif event == "MERCHANT_CLOSED" then
    atMerchant = false
  elseif event == "ITEM_PUSH" then
    itemArrived = true
  elseif event == "LOOT_OPENED" then
    local total, free = CountGeneralSlots()
    if ready and total > 0 and free <= 0 then CheckBagSpace(true) end
  elseif ready then
    local force = itemArrived
    itemArrived = false
    CheckBagSpace(force)
  end
end)

table.insert(CullFeatures, {
  module = "BagSpace",
  label = "Bag Space Warning",
  description = "Warns when free general bag slots run low, scaled to your bag size",
})
-- GENERATED, edit src/modules/bagspace.lua
