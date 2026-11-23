local addonName, DF = ...




























local Mover = LibStub and LibStub("DandersMover-1.0", true)
if not Mover then return end

local L = DF.L
local UIParent = UIParent
local ipairs, wipe, tostring = ipairs, wipe, tostring
local max, min, format = math.max, math.min, string.format
local C_Timer, UnitInRaid = C_Timer, UnitInRaid

local ADDON_KEY = "DandersFrames"








local PARTY_ELEMENT = ADDON_KEY .. ":party"
local RAID_ELEMENT  = ADDON_KEY .. ":raid"

local MT = {}
DF.MoverTargets = MT



MT.registered = { party = {}, raid = {} }


local SEMANTIC = {
    party = { "party.me", "party.first", "party.last" },
    raid  = { "raid.me",  "raid.first",  "raid.last"  },
}

local Bridge = DF.MoverBridge











local function frameRect(f)
    if not f or not f.IsShown or not f:IsShown() then return nil end
    local cx, cy = f:GetCenter()
    if not cx then return nil end
    local w, h = f:GetSize()
    if not w or w <= 0 or h <= 0 then return nil end
    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    return cx * ratio - ux, cy * ratio - uy, w * ratio, h * ratio
end

















local rects = {}
local function rectFor(key)
    local t = rects[key]
    if not t then t = {}; rects[key] = t end
    return t
end


local function rectInto(t, f)
    local cx, cy, w, h = frameRect(f)
    if not cx then return nil end
    t.x, t.y, t.w, t.h = cx, cy, w, h
    return t
end



local CHILD_ATTR = { "child1", "child2", "child3", "child4", "child5" }













local function testParty()
    if not (DF.IsTestModeActive and DF:IsTestModeActive("party")) then return nil end
    return DF.testPartyFrames
end

local function testRaid()
    if not (DF.IsTestModeActive and DF:IsTestModeActive("raid")) then return nil end
    return DF.testRaidFrames
end




local function partyMeFrame()
    local pool = testParty()
    local f = pool and pool[0]
    if f then return f end
    return DF.GetPlayerFrame and DF:GetPlayerFrame() or nil
end



local function partySlotFrame(n)
    local pool = testParty()
    local f = pool and pool[n - 1]
    if f then return f end
    local map = DF.unitFrameMap
    if not map then return nil end
    if n == 1 then return map["player"] end
    return map["party" .. (n - 1)]
end




local function partyEdgeFrame(wantLast)
    local pool = testParty()
    if pool then
        local found
        for i = 0, 4 do
            local f = pool[i]
            if f and f.IsShown and f:IsShown() then
                if not wantLast then return f end
                found = f
            end
        end
        if found then return found end
    end
    local header = DF.partyHeader
    if not header then return nil end
    local found
    for i = 1, 5 do
        local f = header:GetAttribute("child" .. i)
        if f and f.IsShown and f:IsShown() then
            if not wantLast then return f end
            found = f
        end
    end
    return found
end

local function raidSlotFrame(n)
    local pool = testRaid()
    local f = pool and pool[n]
    if f then return f end
    local map = DF.unitFrameMap
    return map and map["raid" .. n] or nil
end








local function raidMeFrame()
    local pool = testRaid()
    local f = pool and pool[1]
    if f then return f end
    local map = DF.unitFrameMap
    if not map then return nil end
    local idx = UnitInRaid and UnitInRaid("player")
    if idx then
        local raidFrame = map["raid" .. idx]
        if raidFrame then return raidFrame end
    end
    return map["player"]
end





local function raidEdgeFrame(wantLast)
    local pool = testRaid()
    if pool then
        local found
        for i = 1, 40 do
            local f = pool[i]
            if f and f.IsShown and f:IsShown() then
                if not wantLast then return f end
                found = f
            end
        end
        if found then return found end
    end
    local map = DF.unitFrameMap
    if not map then return nil end
    local found
    for i = 1, 40 do
        local f = map["raid" .. i]
        if f and f.IsShown and f:IsShown() then
            if not wantLast then return f end
            found = f
        end
    end
    return found
end

local function partyRelevant() return DF.MoverBridge and DF.MoverBridge:IsScopeRelevant("party") or false end
local function raidRelevant()  return DF.MoverBridge and DF.MoverBridge:IsScopeRelevant("raid")  or false end








local function registerSemantic()

    local rPartyMe, rPartyFirst, rPartyLast =
        rectFor("party.me"), rectFor("party.first"), rectFor("party.last")
    local rRaidMe, rRaidFirst, rRaidLast =
        rectFor("raid.me"), rectFor("raid.first"), rectFor("raid.last")

    Mover:RegisterAnchorTarget(ADDON_KEY, "party.me", {
        title    = L["My Party Frame"],
        group    = L["Party Frames"],
        getFrame = partyMeFrame,
        getRect  = function() return rectInto(rPartyMe, partyMeFrame()) end,
        isRelevant = partyRelevant,
        partOf   = PARTY_ELEMENT,
    })

    Mover:RegisterAnchorTarget(ADDON_KEY, "party.first", {
        title    = L["First Party Frame"],
        group    = L["Party Frames"],
        getFrame = function() return partyEdgeFrame(false) end,
        getRect  = function() return rectInto(rPartyFirst, partyEdgeFrame(false)) end,
        isRelevant = partyRelevant,
        partOf   = PARTY_ELEMENT,
    })

    Mover:RegisterAnchorTarget(ADDON_KEY, "party.last", {
        title    = L["Last Party Frame"],
        group    = L["Party Frames"],
        getFrame = function() return partyEdgeFrame(true) end,
        getRect  = function() return rectInto(rPartyLast, partyEdgeFrame(true)) end,
        isRelevant = partyRelevant,
        partOf   = PARTY_ELEMENT,
    })

    Mover:RegisterAnchorTarget(ADDON_KEY, "raid.me", {
        title    = L["My Raid Frame"],
        group    = L["Raid Frames"],
        getFrame = raidMeFrame,
        getRect  = function() return rectInto(rRaidMe, raidMeFrame()) end,
        isRelevant = raidRelevant,
        partOf   = RAID_ELEMENT,
    })

    Mover:RegisterAnchorTarget(ADDON_KEY, "raid.first", {
        title    = L["First Raid Frame"],
        group    = L["Raid Frames"],
        getFrame = function() return raidEdgeFrame(false) end,
        getRect  = function() return rectInto(rRaidFirst, raidEdgeFrame(false)) end,
        isRelevant = raidRelevant,
        partOf   = RAID_ELEMENT,
    })

    Mover:RegisterAnchorTarget(ADDON_KEY, "raid.last", {
        title    = L["Last Raid Frame"],
        group    = L["Raid Frames"],
        getFrame = function() return raidEdgeFrame(true) end,
        getRect  = function() return rectInto(rRaidLast, raidEdgeFrame(true)) end,
        isRelevant = raidRelevant,
        partOf   = RAID_ELEMENT,
    })
end





local function track(scope, key)
    local t = MT.registered[scope]
    t[#t + 1] = key
end

local function registerPartySlots()
    for n = 1, 5 do

        if partySlotFrame(n) then
            local key = "party.slot" .. n
            local r = rectFor(key)
            Mover:RegisterAnchorTarget(ADDON_KEY, key, {
                title    = format(L["Party Slot %d"], n),
                group    = L["Party Frames"],
                getFrame = function() return partySlotFrame(n) end,
                getRect  = function() return rectInto(r, partySlotFrame(n)) end,
                isRelevant = partyRelevant,
                partOf   = PARTY_ELEMENT,
                snappable = false,
            })
            track("party", key)
        end
    end
end

local function registerRaidSlots()
    for n = 1, 40 do
        if raidSlotFrame(n) then
            local key = "raid.slot" .. n
            local r = rectFor(key)
            Mover:RegisterAnchorTarget(ADDON_KEY, key, {
                title    = format(L["Raid Slot %d"], n),
                group    = L["Raid Frames"],
                getFrame = function() return raidSlotFrame(n) end,
                getRect  = function() return rectInto(r, raidSlotFrame(n)) end,
                isRelevant = raidRelevant,
                partOf   = RAID_ELEMENT,
                snappable = false,
            })
            track("raid", key)
        end
    end
end















local function registerRaidGroups()
    if testRaid() then return end
    local headers = DF.raidSeparatedHeaders
    if not headers then return end
    for N = 1, 8 do
        local header = headers[N]
        if header then
            local honest = header:GetAttribute("groupFilter") == tostring(N)


            local bucket = format(L["Raid Group %d"], N)
            local key = "raid.group" .. N
            local groupRect = rectFor(key)
            Mover:RegisterAnchorTarget(ADDON_KEY, key, {
                title    = honest and bucket or format(L["Raid Group %d (header)"], N),
                group    = bucket,
                getFrame = function()
                    local h = DF.raidSeparatedHeaders
                    return h and h[N] or nil
                end,



                getRect  = function()
                    local h = DF.raidSeparatedHeaders
                    h = h and h[N]
                    if not h then return nil end


                    local l, r, b, t
                    for i = 1, 5 do
                        local cx, cy, w, hh = frameRect(h:GetAttribute(CHILD_ATTR[i]))
                        if cx then
                            local cl, cr = cx - w / 2, cx + w / 2
                            local cb, ct = cy - hh / 2, cy + hh / 2
                            if l then
                                l, r = min(l, cl), max(r, cr)
                                b, t = min(b, cb), max(t, ct)
                            else
                                l, r, b, t = cl, cr, cb, ct
                            end
                        end
                    end
                    if not l then return nil end
                    groupRect.x, groupRect.y = (l + r) / 2, (b + t) / 2
                    groupRect.w, groupRect.h = r - l, t - b
                    return groupRect
                end,
                isRelevant = raidRelevant,
                partOf   = RAID_ELEMENT,
                snappable = false,
            })
            track("raid", key)

            for M = 1, 5 do
                if header:GetAttribute("child" .. M) then
                    local slotKey = key .. ".slot" .. M
                    local slotRect = rectFor(slotKey)
                    local function slotFrame()
                        local h = DF.raidSeparatedHeaders
                        h = h and h[N]
                        return h and h:GetAttribute("child" .. M) or nil
                    end
                    Mover:RegisterAnchorTarget(ADDON_KEY, slotKey, {
                        title    = honest and format(L["Group %d Slot %d"], N, M)
                                          or  format(L["Group %d Slot %d (header)"], N, M),
                        group    = bucket,
                        getFrame = slotFrame,
                        getRect  = function() return rectInto(slotRect, slotFrame()) end,
                        isRelevant = raidRelevant,
                        partOf   = RAID_ELEMENT,
                        snappable = false,
                    })
                    track("raid", slotKey)
                end
            end
        end
    end
end









local keyScratch = { party = {}, raid = {} }

function MT:SubTargetKeys(scope)
    scope = (scope == "raid") and "raid" or "party"
    local out = keyScratch[scope]
    wipe(out)
    for _, key in ipairs(self.registered[scope]) do out[#out + 1] = key end
    for _, key in ipairs(SEMANTIC[scope]) do out[#out + 1] = key end
    return out
end





function MT:RefreshUnitTargets(scope)
    scope = (scope == "raid") and "raid" or "party"
    local tracked = self.registered[scope]
    for _, key in ipairs(tracked) do Mover:Unregister(ADDON_KEY, key) end
    wipe(tracked)

    if scope == "party" then
        registerPartySlots()
    else
        registerRaidSlots()
        registerRaidGroups()
    end



    Mover:RefreshAnchorTargets(ADDON_KEY, self:SubTargetKeys(scope))
    if DF:DebugActive("LAYOUT") then
        DF:Debug("LAYOUT", "MoverTargets: rebuilt %s targets (%d registered)", scope, #tracked)
    end
end




function MT:RequestUnitTargetRefresh()
    if self.pending then return end
    self.pending = true
    C_Timer.After(0.1, function()
        MT.pending = false
        MT:RefreshUnitTargets("party")
        MT:RefreshUnitTargets("raid")
    end)
end



if Bridge then
    function Bridge:RefreshUnitTargets(scope) return MT:RefreshUnitTargets(scope) end
    function Bridge:RequestUnitTargetRefresh() return MT:RequestUnitTargetRefresh() end
    function Bridge:SubTargetKeys(scope) return MT:SubTargetKeys(scope) end
end





function MT:Init()
    if self.initialised then return end
    self.initialised = true
    registerSemantic()





    if DF.RegisterCallback then
        DF.RegisterCallback(MT, "OnFramesSorted", function() MT:RequestUnitTargetRefresh() end)
    end
    self:RefreshUnitTargets("party")
    self:RefreshUnitTargets("raid")
    DF:Debug("LAYOUT", "MoverTargets: per-unit and per-group anchor targets registered")
end
