local addonName, DF = ...













































local pairs, next, type = pairs, next, type
local CreateFrame = CreateFrame
local IsInRaid = IsInRaid
local IsInGroup = IsInGroup
local GetNumGroupMembers = GetNumGroupMembers






local frames



local events = {}




local rosterUnits = {}












local function BuildRosterSet()
    local set = { player = true }

    if IsInRaid() then
        local n = GetNumGroupMembers() or 0
        for i = 1, n do
            set["raid" .. i] = true
        end
    elseif IsInGroup() then
        local n = GetNumGroupMembers() or 0

        for i = 1, n - 1 do
            set["party" .. i] = true
        end
    end

    return set
end













local function RouteEvent(self, event, ...)
    local subscribers = events[event]
    if not subscribers then return end

    for object, handler in pairs(subscribers) do
        local ok, err = pcall(handler, object, event, ...)
        if not ok and DF.DebugError then
            if DF:DebugActive("ROSTER") then
                DF:DebugError("ROSTER", "Handler error for %s: %s", event, tostring(err))
            end
        end
    end
end








DF._RouteRosterEvent = RouteEvent

local function DispatchTrampoline(self, event, ...)
    return DF._RouteRosterEvent(self, event, ...)
end










frames = setmetatable({}, {
    __index = function(t, unit)
        local f = CreateFrame("Frame")
        f:Hide()
        f:SetScript("OnEvent", DispatchTrampoline)
        t[unit] = f
        return f
    end,
})








local function RebuildRoster()
    local newRoster = BuildRosterSet()





    for unit in pairs(rosterUnits) do
        if not newRoster[unit] then
            local frame = rawget(frames, unit)
            if frame then
                for event in pairs(events) do
                    frame:UnregisterEvent(event)
                end
            end
        end
    end




    for unit in pairs(newRoster) do
        if not rosterUnits[unit] then
            local frame = frames[unit]
            for event in pairs(events) do
                frame:RegisterUnitEvent(event, unit)
            end
        end
    end

    rosterUnits = newRoster
end




local controlFrame = CreateFrame("Frame")
controlFrame:Hide()
controlFrame:SetScript("OnEvent", function(self, event)
    RebuildRoster()
end)
controlFrame:RegisterEvent("PLAYER_LOGIN")
controlFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
controlFrame:RegisterEvent("GROUP_ROSTER_UPDATE")












function DF:RegisterRosterUnitEvent(object, event, method)
    if type(object) ~= "table" then
        if DF.DebugError then
            DF:DebugError("ROSTER", "RegisterRosterUnitEvent: object must be a table")
        end
        return
    end
    if type(event) ~= "string" then
        if DF.DebugError then
            DF:DebugError("ROSTER", "RegisterRosterUnitEvent: event must be a string")
        end
        return
    end

    local methodName = method or event
    local handler = object[methodName]
    if type(handler) ~= "function" then
        if DF.DebugError then
            if DF:DebugActive("ROSTER") then
                DF:DebugError("ROSTER", "RegisterRosterUnitEvent: %s.%s is not a function", tostring(object), tostring(methodName))
            end
        end
        return
    end


    if not events[event] then
        events[event] = {}




        for unit in pairs(rosterUnits) do
            frames[unit]:RegisterUnitEvent(event, unit)
        end
    end

    events[event][object] = handler
end



function DF:UnregisterRosterUnitEvent(object, event)
    local subscribers = events[event]
    if not subscribers then return end

    subscribers[object] = nil


    if next(subscribers) == nil then
        events[event] = nil
        for unit in pairs(rosterUnits) do
            local frame = rawget(frames, unit)
            if frame then
                frame:UnregisterEvent(event)
            end
        end
    end
end



function DF:UnregisterAllRosterUnitEvents(object)


    local toRemove = {}
    for event, subscribers in pairs(events) do
        if subscribers[object] then
            toRemove[#toRemove + 1] = event
        end
    end
    for i = 1, #toRemove do
        DF:UnregisterRosterUnitEvent(object, toRemove[i])
    end
end





















local selfTestProbe = {}
function selfTestProbe:UNIT_AURA(event, unit, info)
    if DF.Debug then
        if DF:DebugActive("ROSTER") then
            DF:Debug("ROSTER", "Self-test: %s on %s", event, tostring(unit))
        end
    end
end

function DF:EnableRosterEventsSelfTest()
    DF:RegisterRosterUnitEvent(selfTestProbe, "UNIT_AURA")
    if DF.Debug then
        DF:Debug("ROSTER", "Self-test ENABLED. Watch /df console ROSTER category for UNIT_AURA events.")
    end
end

function DF:DisableRosterEventsSelfTest()
    DF:UnregisterRosterUnitEvent(selfTestProbe, "UNIT_AURA")
    if DF.Debug then
        DF:Debug("ROSTER", "Self-test DISABLED.")
    end
end



DF.rosterSelfTestActive = false



DF:RegisterDebugSlash("DFROSTERTEST", "Roster unit-event dispatcher self-test", true, "/dfrostertest")
SlashCmdList["DFROSTERTEST"] = function()
    DF.rosterSelfTestActive = not DF.rosterSelfTestActive
    if DF.rosterSelfTestActive then
        DF:EnableRosterEventsSelfTest()
    else
        DF:DisableRosterEventsSelfTest()
    end
    DF:Say("Roster self-test "
        .. (DF.rosterSelfTestActive and "|cff00ff00ENABLED|r" or "|cffff9900DISABLED|r")
        .. " (watch the ROSTER category in /df console)")
end
