-- Cull/bagspace.lua
-- Warns in chat when general bag space is nearly full, scaled to however many slots this character has, and on opening a vendor, loot or trade window

local FREE_RATIO_WARNING = 0.10
local FREE_MIN_WARNING = 3
local LOGIN_DELAY = 2
local GENERAL_BAG_FAMILY = 0
local TRADE_ITEM_SLOTS = 6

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

local lastTradeWarning

local function IncomingTradeStacks()
  local stacks = 0
  for slot = 1, TRADE_ITEM_SLOTS do
    local name = GetTradeTargetItemInfo(slot)
    if name and name ~= "" then stacks = stacks + 1 end
  end
  return stacks
end

local function CheckIncomingTrade(force)
  if not GetTradeTargetItemInfo then return end
  local _, free = CountGeneralSlots()
  local stacks = IncomingTradeStacks()
  if stacks <= free then
    lastTradeWarning = nil
    return
  end
  local message = "Trade: " .. stacks .. " incoming stacks, only " .. free .. " free bag slots"
  if force or message ~= lastTradeWarning then CullPrint(message, CullColors.red) end
  lastTradeWarning = message
end

local function CheckBagSpace(force)
  local total, free = CountGeneralSlots()
  if total == 0 then return end
  local level = LevelFor(total, free)
  local message = "Bags: " .. (total - free) .. "/" .. total
  if level ~= LEVEL_OK then
    if force or level ~= lastLevel then
      CullPrint(message, level == LEVEL_FULL and CullColors.red or CullColors.warn)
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
ev:RegisterEvent("TRADE_SHOW")
ev:RegisterEvent("TRADE_CLOSED")
ev:RegisterEvent("TRADE_TARGET_ITEM_CHANGED")
ev:RegisterEvent("TRADE_ACCEPT_UPDATE")
ev:RegisterEvent("MERCHANT_CLOSED")
ev:SetScript("OnEvent", function(_, event, playerAccepted)
  if event == "PLAYER_ENTERING_WORLD" then
    ready = false
    C_Timer.After(LOGIN_DELAY, function()
      ready = true
      CheckBagSpace(true)
    end)
  elseif event == "MERCHANT_SHOW" then
    atMerchant = true
    if ready then CheckBagSpace(true) end
  elseif event == "TRADE_SHOW" then
    lastTradeWarning = nil
    if ready then CheckBagSpace(true) end
  elseif event == "TRADE_CLOSED" then
    lastTradeWarning = nil
  elseif event == "TRADE_TARGET_ITEM_CHANGED" then
    if ready then CheckIncomingTrade(false) end
  elseif event == "TRADE_ACCEPT_UPDATE" then
    if ready and playerAccepted == 1 then CheckIncomingTrade(true) end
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
  description = "Warns when free general bag slots run low, scaled to your bag size, when a vendor, loot or trade window opens, and when a trade offers more stacks than you have room for",
})
-- GENERATED, edit src/modules/bagspace.lua
