local _, ns = ...

-- Flight time. A route flown before is timed from its last measurement. A new
-- one is estimated as it goes: the rider's speed and the distance left on the
-- route are both in taxi-map coordinates, so no yard conversion is needed.

local Flight = {}
ns.Flight = Flight

local EVERY = 0.5          -- seconds between position samples
local BLEND = 0.3          -- how much each new speed reading counts
local ENOUGH = 4           -- readings before the live estimate is trusted
local CURVE = 1.1          -- routes are drawn straight; the flight bends a little

local planned              -- the route chosen at the flight master, until takeoff

local function distance(a, b)
    local dx, dy = a[1] - b[1], a[2] - b[2]
    return math.sqrt(dx * dx + dy * dy)
end

local function taxiMap()
    if GetTaxiMapID then
        local id = GetTaxiMapID()
        if id and id > 0 then return id end
    end
    local map = C_Map.GetBestMapForUnit("player")
    while map do
        local info = C_Map.GetMapInfo(map)
        if not info then return nil end
        if info.mapType == Enum.UIMapType.Continent then return map end
        map = info.parentMapID
    end
end

-- The route to taxi node `node` as a list of {x, y} points, start to finish.
local function routePoints(node)
    local hops = GetNumRoutes(node)
    if not hops or hops < 1 then return nil end
    local points = { { TaxiGetSrcX(node, 1), TaxiGetSrcY(node, 1) } }
    for hop = 1, hops do points[#points + 1] = { TaxiGetDestX(node, hop), TaxiGetDestY(node, hop) } end
    for _, p in ipairs(points) do
        if type(p[1]) ~= "number" or type(p[2]) ~= "number" then return nil end
    end
    return points
end

local function length(points)
    local total = 0
    for i = 2, #points do total = total + distance(points[i - 1], points[i]) end
    return total
end

-- How much route is left from `here`: from its nearest point on the path to the end.
local function remaining(points, here)
    local segment, nearest, foot = 1, math.huge, points[1]
    for i = 1, #points - 1 do
        local a, b = points[i], points[i + 1]
        local dx, dy = b[1] - a[1], b[2] - a[2]
        local span = dx * dx + dy * dy
        local t = span > 0 and ((here[1] - a[1]) * dx + (here[2] - a[2]) * dy) / span or 0
        t = math.max(0, math.min(1, t))
        local point = { a[1] + dx * t, a[2] + dy * t }
        local gap = distance(here, point)
        if gap < nearest then segment, nearest, foot = i, gap, point end
    end
    local left = distance(foot, points[segment + 1])
    for i = segment + 2, #points do left = left + distance(points[i - 1], points[i]) end
    return left
end

local function plan(node)
    local from
    for i = 1, NumTaxiNodes() do
        if TaxiNodeGetType(i) == "CURRENT" then from = i end
    end
    local route = { from = from and TaxiNodeName(from) or "?", to = TaxiNodeName(node) }
    route.key = route.from .. " > " .. route.to
    route.known = ns.db.flights[route.key]
    local mapOk, map = pcall(taxiMap)
    local pointsOk, points = pcall(routePoints, node)
    if mapOk and map and pointsOk and points then
        route.mapID, route.points, route.length = map, points, length(points)
    end
    return route
end

function Flight:Init()
    hooksecurefunc("TakeTaxiNode", function(node)
        local ok, route = pcall(plan, node)
        planned = ok and route or nil
    end)
end

function Flight:Start()
    self.current = planned or {}
    self.current.startTime = GetTime()
    self.current.samples = 0
    planned = nil
    if self.ticker then self.ticker:Cancel() end
    self.ticker = C_Timer.NewTicker(EVERY, function() ns.SafeCall("Flight", self.Sample, self) end)
end

function Flight:Finish()
    local flight = self.current
    self.current = nil
    if self.ticker then self.ticker:Cancel(); self.ticker = nil end
    if not (flight and flight.key and flight.startTime) then return end
    local took = GetTime() - flight.startTime
    if took < 10 then return end
    ns.db.flights[flight.key] = took
    if flight.mapID and flight.length and flight.length > 0 then
        local pace = took / flight.length
        local before = ns.db.flightRate[flight.mapID]
        ns.db.flightRate[flight.mapID] = before and (before * 0.6 + pace * 0.4) or pace
    end
end

local function whereAmI(map)
    local ok, position = pcall(C_Map.GetPlayerMapPosition, map, "player")
    if not (ok and position) then return nil end
    local gotXY, x, y = pcall(position.GetXY, position)
    -- a hidden position (in combat) cannot be measured
    if issecretvalue and (issecretvalue(x) or issecretvalue(y)) then return nil end
    if gotXY and type(x) == "number" and type(y) == "number" and (x > 0 or y > 0) then return { x, y } end
end

-- Reads the rider's position and updates the speed estimate.
function Flight:Sample()
    local flight = self.current
    if not (flight and flight.points) then return end
    local now = GetTime()
    if flight.lastTime and now - flight.lastTime < EVERY then return end
    local here = whereAmI(flight.mapID)
    if not here then return end
    if flight.lastPos then
        local speed = distance(here, flight.lastPos) / (now - flight.lastTime)
        if speed > 0 then
            flight.speed = flight.speed and (flight.speed * (1 - BLEND) + speed * BLEND) or speed
            flight.samples = flight.samples + 1
        end
    end
    flight.lastPos, flight.lastTime = here, now
    flight.left = remaining(flight.points, here)
end

-- Destination, seconds (left, or elapsed when nothing is known), whether it is
-- exact, and whether there is an estimate at all.
function Flight:Status()
    local flight = self.current
    if not flight then return nil end
    local elapsed = GetTime() - (flight.startTime or GetTime())
    local to = flight.to or ""
    if flight.known then return to, math.max(0, flight.known - elapsed), true, true end
    if flight.speed and flight.samples >= ENOUGH and flight.left then
        return to, flight.left * CURVE / flight.speed, false, true
    end
    local pace = flight.mapID and ns.db.flightRate[flight.mapID]
    if pace and flight.length then return to, math.max(0, flight.length * pace - elapsed), false, true end
    return to, elapsed, false, false
end
