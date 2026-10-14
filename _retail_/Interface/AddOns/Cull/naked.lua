-- Cull: Naked Toggle
-- /naked — unequips all gear except shirt and tabard
-- Run again to re-equip from in-memory snapshot (lost on reload)

local SKIP_SLOTS = {
  [INVSLOT_BODY] = true,
  [INVSLOT_TABARD] = true,
}

local savedGear = {}
local isNaked = false

local function BuildFreeBagSlots()
  local free = {}
  for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS do
    for slot = 1, C_Container.GetContainerNumSlots(bag) do
      if not C_Container.GetContainerItemID(bag, slot) then
        free[#free + 1] = { bag = bag, slot = slot }
      end
    end
  end
  return free
end

local function StripGear()
  if InCombatLockdown() then
    print("|cffff6060[Cull]|r Cannot unequip in combat.")
    return
  end

  wipe(savedGear)
  local equipSlots = {}
  for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
    if not SKIP_SLOTS[slot] then
      local link = GetInventoryItemLink("player", slot)
      if link then
        savedGear[slot] = link
        equipSlots[#equipSlots + 1] = slot
      end
    end
  end

  if #equipSlots == 0 then
    print("|cff00ccff[Cull]|r No gear to remove.")
    return
  end

  local freeSlots = BuildFreeBagSlots()
  if #freeSlots < #equipSlots then
    print("|cffff6060[Cull]|r Not enough bag space (" .. #freeSlots .. " free, need " .. #equipSlots .. ").")
    return
  end

  local i = 1
  local ticker
  ticker = C_Timer.NewTicker(0.1, function()
    if i > #equipSlots then
      ticker:Cancel()
      isNaked = true
      print("|cff00ccff[Cull]|r Gear unequipped. /naked again to re-equip.")
      return
    end
    local slot = equipSlots[i]
    if not IsInventoryItemLocked(slot) then
      local dest = freeSlots[i]
      ClearCursor()
      PickupInventoryItem(slot)
      if CursorHasItem() then
        C_Container.PickupContainerItem(dest.bag, dest.slot)
      end
      i = i + 1
    end
  end)
end

local function ReequipGear()
  if InCombatLockdown() then
    print("|cffff6060[Cull]|r Cannot equip in combat.")
    return
  end

  for slot, link in pairs(savedGear) do
    C_Item.EquipItemByName(link, slot)
  end
  wipe(savedGear)
  isNaked = false
  print("|cff00ccff[Cull]|r Gear re-equipped.")
end

SLASH_CULLNAKED1 = "/naked"
SlashCmdList["CULLNAKED"] = function()
  if isNaked then
    ReequipGear()
  else
    StripGear()
  end
end

table.insert(CullFeatures, {
  module = "Naked",
  label = "Naked Toggle",
  description = "/naked to strip gear, /naked again to re-equip",
})
-- GENERATED, edit src/modules/naked.lua
