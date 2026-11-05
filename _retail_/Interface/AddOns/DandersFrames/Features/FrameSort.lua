local addonName, DF = ...








local InCombatLockdown = InCombatLockdown
local GetUnitName = GetUnitName
local GetNumGroupMembers = GetNumGroupMembers
local GetRaidRosterInfo = GetRaidRosterInfo
local IsInRaid = IsInRaid
local issecretvalue = issecretvalue
local wipe = wipe
local tconcat = table.concat
local tsort = table.sort

DF.FrameSort = DF.FrameSort or {}
local FrameSortMod = DF.FrameSort





local fs = nil
local registered = false


local namesBuf = {}
local unitOrderBuf = {}
local groupUnitsBuf = {}
local groupNamesBuf = {}





local function IsFrameSortAvailable()
    return FrameSortApi and FrameSortApi.v3 and FrameSortApi.v3.Sorting
end


function DF:IsFrameSortActive()
    if not fs then return false end
    local db = DF.db
    if not db then return false end

    local partyDB = db.party
    local raidDB = db.raid
    return (partyDB and partyDB.useFrameSort) or (raidDB and raidDB.useFrameSort)
end




local function UnitsToNameList(units)
    wipe(namesBuf)
    local complete = true
    for i = 1, #units do
        local unit = units[i]
        local name
        local raidIndex = unit:match("^raid(%d+)$")
        if raidIndex then








            name = GetRaidRosterInfo(tonumber(raidIndex))
            if not issecretvalue(name) and name == UNKNOWNOBJECT then
                name = nil
            end
        else
            name = GetUnitName(unit, true)
            if issecretvalue(name) or not name or name == UNKNOWNOBJECT then
                complete = false
                name = nil
            end
        end



        if not issecretvalue(name) and name then
            namesBuf[#namesBuf + 1] = name
        end
    end
    return tconcat(namesBuf, ","), complete
end












local function SortPartyFrames(units)
    if not DF.partyHeader then return false end
    if not DF.partyHeader:IsVisible() then return false end

    local nameList, complete = UnitsToNameList(units)


    if not complete then
        DF:Debug("FRAMESORT", "Party nameList incomplete - using INDEX + retry")
        DF.partyHeader:SetAttribute("nameList", nil)
        DF.partyHeader:SetAttribute("sortMethod", "INDEX")
        DF.partyHeader:SetAttribute("groupBy", nil)
        DF.partyHeader:SetAttribute("groupingOrder", nil)
        if DF.ClearHeaderAttributeCache then DF:ClearHeaderAttributeCache(DF.partyHeader) end
        if DF.SetPartySortIncomplete then DF:SetPartySortIncomplete(true) end
        return true
    end
    if nameList == "" then return false end
    if DF.SetPartySortIncomplete then DF:SetPartySortIncomplete(false) end

    DF:Debug("FRAMESORT", "Sorting party frames: %s", nameList)

    DF.partyHeader:SetAttribute("nameList", nameList)
    DF.partyHeader:SetAttribute("sortMethod", "NAMELIST")
    DF.partyHeader:SetAttribute("groupBy", nil)
    DF.partyHeader:SetAttribute("groupingOrder", nil)


    if DF.ClearHeaderAttributeCache then DF:ClearHeaderAttributeCache(DF.partyHeader) end
    return true
end


local function SortFlatRaidFrames(units)
    if not DF.FlatRaidFrames then return false end
    local header = DF.FlatRaidFrames.header
    if not header or not header:IsVisible() then return false end

    local nameList = UnitsToNameList(units)
    if nameList == "" then return false end

    DF:Debug("FRAMESORT", "Sorting flat raid frames: %s", nameList)


    header:SetAttribute("nameList", nameList)
    header:SetAttribute("sortMethod", "NAMELIST")
    header:SetAttribute("groupBy", nil)
    header:SetAttribute("groupingOrder", nil)
    header:SetAttribute("groupFilter", nil)
    return true
end


local function SortGroupedRaidFrames(units)
    if not DF.raidSeparatedHeaders then return false end


    wipe(unitOrderBuf)
    for i = 1, #units do
        unitOrderBuf[units[i]] = i
    end
    local unitOrder = unitOrderBuf


    local sorted = false
    for groupIndex = 1, 8 do
        local header = DF.raidSeparatedHeaders[groupIndex]
        if header and header:IsVisible() then

            wipe(groupUnitsBuf)
            for raidIndex = 1, GetNumGroupMembers() do
                local name, _, subgroup = GetRaidRosterInfo(raidIndex)







                if not issecretvalue(name) and type(name) == "string" and subgroup == groupIndex then
                    local unitToken = "raid" .. raidIndex
                    groupUnitsBuf[#groupUnitsBuf + 1] = {
                        name = name,
                        order = unitOrder[unitToken] or 999,
                    }
                end
            end


            tsort(groupUnitsBuf, function(a, b)
                return a.order < b.order
            end)


            wipe(groupNamesBuf)
            for i = 1, #groupUnitsBuf do
                groupNamesBuf[#groupNamesBuf + 1] = groupUnitsBuf[i].name
            end
            local nameList = tconcat(groupNamesBuf, ",")

            if nameList ~= "" then
                DF:Debug("FRAMESORT", "Sorting raid group %d: %s", groupIndex, nameList)

                header:SetAttribute("nameList", nameList)
                header:SetAttribute("sortMethod", "NAMELIST")
                header:SetAttribute("groupBy", nil)
                header:SetAttribute("groupingOrder", nil)
                header:SetAttribute("groupFilter", nil)




                header:SetAttribute("roleFilter", nil)
                header:SetAttribute("strictFiltering", nil)




                if DF.ClearHeaderAttributeCache then DF:ClearHeaderAttributeCache(header) end
                sorted = true
            end
        end
    end
    return sorted
end


















local function SortArenaFrames(units)
    if not DF.arenaHeader then return false end

    wipe(namesBuf)
    local complete = true
    for i = 1, #units do
        local unit = units[i]
        local name
        local raidIndex = unit:match("^raid(%d+)$")
        if raidIndex then
            name = GetRaidRosterInfo(tonumber(raidIndex))
        else
            name = GetUnitName(unit, true)
        end

        if issecretvalue(name) or not name or name == UNKNOWNOBJECT then
            complete = false
        else
            namesBuf[#namesBuf + 1] = name
        end
    end

    if not complete or #namesBuf == 0 then
        DF:Debug("FRAMESORT", "Arena nameList incomplete — using INDEX + retry")
        DF.arenaHeader:SetAttribute("nameList", nil)
        DF.arenaHeader:SetAttribute("sortMethod", "INDEX")
        DF.arenaHeader:SetAttribute("groupBy", nil)
        DF.arenaHeader:SetAttribute("groupingOrder", nil)
        if DF.SetArenaSortIncomplete then
            DF:SetArenaSortIncomplete(true)
        end
        return true
    end

    local nameList = tconcat(namesBuf, ",")
    DF:Debug("FRAMESORT", "Sorting arena frames: %s", nameList)

    DF.arenaHeader:SetAttribute("nameList", nameList)
    DF.arenaHeader:SetAttribute("sortMethod", "NAMELIST")
    DF.arenaHeader:SetAttribute("groupBy", nil)
    DF.arenaHeader:SetAttribute("groupingOrder", nil)
    if DF.SetArenaSortIncomplete then
        DF:SetArenaSortIncomplete(false)
    end
    return true
end







local function OnFrameSortRequest(self)
    if InCombatLockdown() then
        DF:DebugWarn("FRAMESORT", "Sort requested during combat, skipping")
        return false
    end

    if not fs then return false end

    local units = fs:GetFriendlyUnits()
    if not units or #units == 0 then
        DF:DebugWarn("FRAMESORT", "GetFriendlyUnits returned empty, skipping")
        return false
    end

    local sorted = false


    if DF.GetContentType and DF:GetContentType() == "arena" then
        sorted = SortArenaFrames(units)
    elseif IsInRaid() then
        local raidDB = DF:GetRaidDB()
        if raidDB and raidDB.raidUseGroups then
            sorted = SortGroupedRaidFrames(units)
        else
            sorted = SortFlatRaidFrames(units)
        end
    else
        sorted = SortPartyFrames(units)
    end

    return sorted
end





local provider = {
    Name = function()
        return "Danders Frames"
    end,
    Enabled = function()
        return DF:IsFrameSortActive()
    end,
    IsVisible = function()
        if DF.partyHeader and DF.partyHeader:IsVisible() then return true end
        if DF.arenaHeader and DF.arenaHeader:IsVisible() then return true end
        if DF.FlatRaidFrames and DF.FlatRaidFrames.header and DF.FlatRaidFrames.header:IsVisible() then return true end
        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                if DF.raidSeparatedHeaders[i] and DF.raidSeparatedHeaders[i]:IsVisible() then return true end
            end
        end
        return false
    end,
    IsSelfManaged = true,
    Sort = OnFrameSortRequest,
    Init = function() end,
}


function FrameSortMod:RequestSort()
    if registered and not InCombatLockdown() then
        OnFrameSortRequest(provider)
    end
end


local function IsFrameSortSettingEnabled()
    local db = DF.db
    if not db then return false end
    local partyDB = db.party
    local raidDB = db.raid
    return (partyDB and partyDB.useFrameSort) or (raidDB and raidDB.useFrameSort)
end

local function TryRegister()
    if registered then return end
    if not IsFrameSortAvailable() then return end
    if not IsFrameSortSettingEnabled() then return end

    fs = FrameSortApi.v3.Sorting
    fs:RegisterFrameProvider(provider)
    registered = true
    DF:Debug("FRAMESORT", "Registered as FrameSort provider")
end





local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "PLAYER_LOGIN" then
        TryRegister()
        if registered then
            self:UnregisterEvent("ADDON_LOADED")
        end
    elseif event == "ADDON_LOADED" and arg1 == "FrameSort" then

        C_Timer.After(0, function()
            TryRegister()
        end)
        self:UnregisterEvent("ADDON_LOADED")
    end
end)


function FrameSortMod:OnSettingChanged()
    if IsFrameSortSettingEnabled() then

        TryRegister()
        if registered and not InCombatLockdown() then
            OnFrameSortRequest(provider)
        end
    else


        if not InCombatLockdown() then


            local headers = {}
            if DF.partyHeader then headers[#headers + 1] = DF.partyHeader end
            if DF.arenaHeader then headers[#headers + 1] = DF.arenaHeader end
            if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
                headers[#headers + 1] = DF.FlatRaidFrames.header
            end
            if DF.raidSeparatedHeaders then
                for i = 1, 8 do
                    if DF.raidSeparatedHeaders[i] then
                        headers[#headers + 1] = DF.raidSeparatedHeaders[i]
                    end
                end
            end
            for _, header in ipairs(headers) do
                header:SetAttribute("nameList", nil)
                header:SetAttribute("sortMethod", nil)






                if DF.ClearHeaderAttributeCache then DF:ClearHeaderAttributeCache(header) end
            end


            if DF.ApplyPartyGroupSorting then
                DF:ApplyPartyGroupSorting()
            end
            if DF.ApplyArenaHeaderSorting then
                DF:ApplyArenaHeaderSorting()
            end
            if DF.ApplyRaidGroupSorting then
                DF:ApplyRaidGroupSorting()
            end
            if DF.FlatRaidFrames and DF.FlatRaidFrames.UpdateSorting then
                DF.FlatRaidFrames:UpdateSorting()
            end
        end
    end
end
