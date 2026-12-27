-- Cull/flighttimes.lua
-- Prints the expected flight time in chat when a flight is taken (docs/flight-times.md)

local SECONDS_PER_MINUTE = 60
local TYPE_CURRENT = "CURRENT"
local TYPE_REACHABLE = "REACHABLE"
local ESTIMATE_MARK = "~"
local CLOCK_FORMAT = "%H:%M:%S"

local routes = {}

local function IsUsable()
  return C_TaxiMap and C_TaxiMap.GetAllTaxiNodes and GetTaxiMapID and NumTaxiNodes and TaxiNodeGetType
    and TaxiNodeName and TaxiGetNodeSlot and GetNumRoutes and UnitFactionGroup and GetZoneText
end

local function FormatDuration(seconds)
  return string.format("%d:%02d", math.floor(seconds / SECONDS_PER_MINUTE), seconds % SECONDS_PER_MINUTE)
end

local function NodeIdsBySlot()
  local ids = {}
  for _, node in ipairs(C_TaxiMap.GetAllTaxiNodes(GetTaxiMapID()) or {}) do
    ids[node.slotIndex] = node.nodeID
  end
  return ids
end

local function CurrentNode(ids)
  for slot = 1, NumTaxiNodes() do
    if TaxiNodeGetType(slot) == TYPE_CURRENT then return ids[slot], TaxiNodeName(slot) end
  end
end

-- Node names read "Orgrimmar, Durotar"; the zone is what follows the comma.
local function ZoneFromName(name)
  return name and name:match(",%s*(.+)$") or name or ""
end

local function LegSeconds(times, from, to)
  local row = times[from]
  return row and row[to]
end

-- The direct time if known, else the sum of every hop's time; nil when any hop is unknown.
local function RouteSeconds(times, ids, source, slot)
  local destination = ids[slot]
  if not (source and destination) then return nil end
  local direct = LegSeconds(times, source, destination)
  if direct then return direct, false end

  local hops = GetNumRoutes(slot)
  if hops < 2 then return nil end
  local nodes = { source, [hops + 1] = destination }
  ---@diagnostic disable-next-line: redundant-parameter
  for hop = 2, hops do nodes[hop] = ids[TaxiGetNodeSlot(slot, hop, true)] end

  local total = 0
  for hop = 1, hops do
    local seconds = nodes[hop] and nodes[hop + 1] and LegSeconds(times, nodes[hop], nodes[hop + 1])
    if not seconds then return nil end
    total = total + seconds
  end
  return total, true
end

local function DurationText(route)
  return (route.estimated and ESTIMATE_MARK or "") .. FormatDuration(route.seconds)
end

local function CacheRoutes()
  wipe(routes)
  if not IsUsable() then return end
  local times = CullFlightTimes and CullFlightTimes[UnitFactionGroup("player")] or {}
  local ids = NodeIdsBySlot()
  local source, sourceName = CurrentNode(ids)
  local currentZone = GetZoneText()
  local sourceZone = currentZone ~= "" and currentZone or ZoneFromName(sourceName)
  for slot = 1, NumTaxiNodes() do
    if TaxiNodeGetType(slot) == TYPE_REACHABLE then
      local seconds, estimated = RouteSeconds(times, ids, source, slot)
      routes[slot] = {
        name = TaxiNodeName(slot), zone = ZoneFromName(TaxiNodeName(slot)), sourceZone = sourceZone,
        source = source, destination = ids[slot], seconds = seconds, estimated = estimated,
      }
    end
  end
end

local function AnnounceRoute(slot)
  local route = routes[slot]
  if not route then return end
  if not route.seconds then
    CullLog("flighttimes", "no time for %s -> %s (%s)", route.source, route.destination, route.name)
    return
  end
  CullLog("flighttimes", "%s -> %s: %d seconds%s", route.source, route.destination, route.seconds,
    route.estimated and " (summed)" or "")
  CullPrint(string.format("Flight: %s (%s)", DurationText(route), date(CLOCK_FORMAT, time() + route.seconds)))
  CullLog("flighttimes", "zones: %s -> %s", route.sourceZone, route.zone)
  CullPrint(string.format("Flight: [%s] -> [%s]", route.sourceZone, route.zone))
end

local ev = CreateFrame("Frame")
CullRegisterEvent(ev, "TAXIMAP_OPENED")
ev:SetScript("OnEvent", CacheRoutes)

if TakeTaxiNode then hooksecurefunc("TakeTaxiNode", AnnounceRoute) end

local function AddTooltipTime(button)
  local route = routes[button:GetID()]
  if not (route and route.seconds) then return end
  GameTooltip:AddLine("Flight time: " .. DurationText(route), unpack(CullColors.silver))
  GameTooltip:Show()
end

if TaxiNodeOnButtonEnter then hooksecurefunc("TaxiNodeOnButtonEnter", AddTooltipTime) end

table.insert(CullFeatures, {
  module = "Flight Times",
  label = "Flight Time in Chat and Tooltip",
  description = "Prints the expected duration in chat when you take a flight and on the flight map tooltip before you do, from a table of known flight times",
})
-- GENERATED, edit src/modules/flighttimes.lua
