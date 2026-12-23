local addonName, DF = ...




local headerDebug = DF:MakeDebugPrinter("HEADERS")







DandersFrames = DF


local IteratePinnedFrames









local rosterThrottleFrame = CreateFrame("Frame")
rosterThrottleFrame:Hide()
DF._rosterThrottleFrame = rosterThrottleFrame
local gruEventCount = 0
local gruBurstCount = 0
rosterThrottleFrame:SetScript("OnUpdate", function(self)
    self:Hide()
    DF:Debug("ROSTER", "Throttle fired: processing %d coalesced GRU events (%d total since PEW)", gruBurstCount, gruEventCount)
    gruBurstCount = 0
    if not InCombatLockdown() then

        if DF.AutoProfilesUI and DF.AutoProfilesUI.RunPendingEval then
            DF.AutoProfilesUI:RunPendingEval()
        end
        DF:ProcessRosterUpdate()
    else



        local contentType = DF.GetContentType and DF:GetContentType()
        if contentType == "arena" then
            DF.pendingSortingUpdate = true
        else


            local raidDb = DF:GetRaidDB()
            if IsInRaid() and not raidDb.raidUseGroups then
                DF.pendingFlatLayoutRefresh = true
            else
                DF.pendingHeaderSettingsApply = true
            end
        end
    end
end)

local function QueueRosterUpdate()
    gruBurstCount = gruBurstCount + 1
    gruEventCount = gruEventCount + 1
    if DF:DebugActive("ROSTER") then
        DF:Debug("ROSTER", "QueueRosterUpdate: GRU #%d (burst #%d), members=%d", gruEventCount, gruBurstCount, GetNumGroupMembers())
    end
    rosterThrottleFrame:Show()
end














local arenaSortRetryPending = false
local arenaSortRetryCount = 0
local arenaNameListIncomplete = false

local function SetArenaNameListIncomplete(v)
    arenaNameListIncomplete = v
    if not v then
        arenaSortRetryCount = 0
    end
end

local function ScheduleArenaSortRetry()
    if arenaSortRetryPending then return end
    if arenaSortRetryCount >= 24 then return end
    arenaSortRetryPending = true
    arenaSortRetryCount = arenaSortRetryCount + 1
    C_Timer.After(0.5, function()
        arenaSortRetryPending = false
        if not (DF.GetContentType and DF:GetContentType() == "arena") then return end
        if InCombatLockdown() then

            DF.pendingSortingUpdate = true
        elseif DF.IsFrameSortActive and DF:IsFrameSortActive() then



            if DF.FrameSort and DF.FrameSort.RequestSort then
                DF.FrameSort:RequestSort()
            end
        elseif DF.ApplyArenaHeaderSorting then
            DF:ApplyArenaHeaderSorting()
        end
    end)
end





function DF:SetArenaSortIncomplete(incomplete)
    SetArenaNameListIncomplete(incomplete)
    if incomplete then
        ScheduleArenaSortRetry()
    end
end






local partySortRetryPending = false
local partySortRetryCount = 0
local partyNameListIncomplete = false

local function SchedulePartySortRetry()
    if partySortRetryPending then return end
    if partySortRetryCount >= 24 then return end
    partySortRetryPending = true
    partySortRetryCount = partySortRetryCount + 1
    C_Timer.After(0.5, function()
        partySortRetryPending = false
        if not partyNameListIncomplete then return end
        if IsInRaid() or (DF.GetContentType and DF:GetContentType() == "arena") then return end
        if InCombatLockdown() then

            DF.pendingSortingUpdate = true
        elseif DF.IsFrameSortActive and DF:IsFrameSortActive() then
            if DF.FrameSort and DF.FrameSort.RequestSort then
                DF.FrameSort:RequestSort()
            end
        elseif DF.ApplyPartyGroupSorting then
            DF:ApplyPartyGroupSorting()
        end
    end)
end

function DF:SetPartySortIncomplete(incomplete)
    partyNameListIncomplete = incomplete and true or false
    if incomplete then
        SchedulePartySortRetry()
    else
        partySortRetryCount = 0
    end
end


local roleThrottleFrame = CreateFrame("Frame")
roleThrottleFrame:Hide()
roleThrottleFrame:SetScript("OnUpdate", function(self)
    self:Hide()
    DF:ProcessRoleUpdate()
end)

local function QueueRoleUpdate()
    roleThrottleFrame:Show()
end







local followerRecheckTimer = nil
local FOLLOWER_RECHECK_DELAY = 2
local FOLLOWER_RECHECK_MAX = 3





local issecretvalue = issecretvalue or function() return false end
local unitGuidCache = {}
local unitRoleCache = {}
local unitLeaderCache = nil














local unitFrameMap = {}
DF.unitFrameMap = unitFrameMap













local function IsMapFrameUsable(frame)
    return frame.dfEventsEnabled ~= false and frame:IsVisible()
end





local function IsMapFrameActive(frame)
    if frame.dfEventsEnabled == false then return false end
    local parent = frame:GetParent()
    return not parent or parent:IsShown()
end











function DF:SetHeaderChildrenEventsEnabled(header, enabled)
    if not header then return end
    




    local claim = enabled and header:IsShown()
    for i = 1, 40 do
        local child = header:GetAttribute("child" .. i)
        if child then
            child.dfEventsEnabled = enabled
            if claim and child.unit and child:IsShown() and not child.dfStandalone
                and (not child.isPinnedFrame or child.isPinnedBossFrame) then
                unitFrameMap[child.unit] = child
            end
        end
    end
end








function DF:CountUnitFrameMap()
    local count = 0
    for _ in pairs(unitFrameMap) do count = count + 1 end
    return count
end

function DF:RebuildUnitFrameMap()



    for unit, frame in pairs(unitFrameMap) do
        if not frame:IsShown() or frame:GetAttribute("unit") ~= unit then
            unitFrameMap[unit] = nil
        end
    end










    local function ProcessChild(child)
        if not child or child.dfStandalone or (child.isPinnedFrame and not child.isPinnedBossFrame) then return end
        


        local unit = child:GetAttribute("unit")
        if unit and unit ~= "" then


            if child.unit ~= unit then
                child.unit = unit
            end
        else
            unit = child.unit
        end
        
        if not unit then return end

        if not child:IsShown() then return end








        local existing = unitFrameMap[unit]
        if not (existing and existing ~= child and IsMapFrameActive(existing)
            and not IsMapFrameActive(child)) then
            unitFrameMap[unit] = child
        end
        




        local guid = UnitGUID(unit)
        if guid and not issecretvalue(guid) then
            unitGuidCache[unit] = guid
        end
    end
    

    if DF.partyHeader then
        for i = 1, 5 do
            ProcessChild(DF.partyHeader:GetAttribute("child" .. i))
        end
    end
    

    if DF.arenaHeader then
        for i = 1, 5 do
            ProcessChild(DF.arenaHeader:GetAttribute("child" .. i))
        end
    end
    

    if DF.raidSeparatedHeaders then
        for group = 1, 8 do
            local header = DF.raidSeparatedHeaders[group]
            if header and header:IsShown() then
                for i = 1, 5 do
                    ProcessChild(header:GetAttribute("child" .. i))
                end
            end
        end
    end
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header and DF.FlatRaidFrames.header:IsShown() then
        for i = 1, 40 do
            ProcessChild(DF.FlatRaidFrames.header:GetAttribute("child" .. i))
        end
    end
end





local rosterMembershipCache = {}
local lastRosterCount = 0


local function GetRosterSnapshot()
    local snapshot = {}
    local count = 0
    
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            local name, _, subgroup = GetRaidRosterInfo(i)
            if name then
                snapshot[name] = subgroup
                count = count + 1
            end
        end
    elseif IsInGroup() then

        local playerName = UnitName("player")
        if playerName then
            snapshot[playerName] = 1
            count = count + 1
        end
        for i = 1, 4 do
            local unit = "party" .. i
            if UnitExists(unit) then
                local name = UnitName(unit)
                if name then
                    snapshot[name] = 1
                    count = count + 1
                end
            end
        end
    end
    
    return snapshot, count
end


local function HasRosterMembershipChanged()
    local newSnapshot, newCount = GetRosterSnapshot()
    

    if newCount ~= lastRosterCount then
        rosterMembershipCache = newSnapshot
        lastRosterCount = newCount
        if DF.RosterDebugCount then DF:RosterDebugCount("RosterMembership-CHANGED-count") end
        return true
    end
    

    for name, subgroup in pairs(newSnapshot) do
        if rosterMembershipCache[name] ~= subgroup then
            rosterMembershipCache = newSnapshot
            lastRosterCount = newCount
            if DF.RosterDebugCount then DF:RosterDebugCount("RosterMembership-CHANGED-member") end
            return true
        end
    end
    

    for name in pairs(rosterMembershipCache) do
        if not newSnapshot[name] then
            rosterMembershipCache = newSnapshot
            lastRosterCount = newCount
            if DF.RosterDebugCount then DF:RosterDebugCount("RosterMembership-CHANGED-removed") end
            return true
        end
    end
    
    if DF.RosterDebugCount then DF:RosterDebugCount("RosterMembership-SAME") end
    return false
end


local function InvalidateRosterSnapshot()
    lastRosterCount = -1
end



local function ClearUnitCache(unit)
    if unit then
        unitGuidCache[unit] = nil
        unitRoleCache[unit] = nil
        

        if DF.ClearRangeCacheForUnit then
            DF:ClearRangeCacheForUnit(unit)
        end
    end
end







local headerAttributeCache = {}


local function SetHeaderAttribute(header, attr, value)
    if not header then return end
    
    local headerName = header:GetName() or tostring(header)
    if not headerAttributeCache[headerName] then
        headerAttributeCache[headerName] = {}
    end
    
    local cache = headerAttributeCache[headerName]
    

    if cache[attr] == value then

        if DF and DF.RosterDebugCount then
            DF:RosterDebugCount("SetHeaderAttribute-SKIPPED")
        end
        return false
    end
    



    header:SetAttribute(attr, value)
    cache[attr] = value
    if DF and DF.RosterDebugCount then
        DF:RosterDebugCount("SetHeaderAttribute-CHANGED")
    end
    return true
end












local function ClearHeaderAttributeCache(header)
    if header then
        local headerName = header:GetName() or tostring(header)
        headerAttributeCache[headerName] = nil
    end
end







function DF:ClearHeaderAttributeCache(header)
    ClearHeaderAttributeCache(header)
end








local STRIP_REALMS_FROM_NAMELIST = false





local function ProcessNameList(nameList, stripRealms)
    if not nameList or nameList == "" then return nameList end
    if not stripRealms then return nameList end
    
    local names = {}
    for name in string.gmatch(nameList, "[^,]+") do

        local cleanName = name:match("([^%-]+)") or name
        table.insert(names, cleanName)
    end
    
    return table.concat(names, ",")
end






DF.RosterDebug = {
    enabled = false,
    startTime = 0,
    counts = {},
    events = {},
}

function DF:RosterDebugCount(funcName)
    if not DF.RosterDebug.enabled then return end
    DF.RosterDebug.counts[funcName] = (DF.RosterDebug.counts[funcName] or 0) + 1
end

function DF:RosterDebugEvent(eventName)
    if not DF.RosterDebug.enabled then return end
    DF.RosterDebug.events[eventName] = (DF.RosterDebug.events[eventName] or 0) + 1
end

DF:RegisterDebugSlash("DFROSTER", "Roster / unit map dump", false, "/dfroster")
SlashCmdList["DFROSTER"] = function(msg)
    if not DF.RosterDebug.enabled then

        wipe(DF.RosterDebug.counts)
        wipe(DF.RosterDebug.events)
        DF.RosterDebug.startTime = GetTime()
        DF.RosterDebug.enabled = true


        DF:Say("Started monitoring. Join/leave groups, then run "
            .. DF:CmdPath("roster") .. " again to see results.")
    else

        DF.RosterDebug.enabled = false
        local elapsed = GetTime() - DF.RosterDebug.startTime
        local o = DF:Out("Roster", string.format("results after %.1fs", elapsed))

        local eventList = {}
        for event, count in pairs(DF.RosterDebug.events) do
            table.insert(eventList, {name = event, count = count})
        end
        table.sort(eventList, function(a, b) return a.count > b.count end)
        o:Section("Events", #eventList)
        for _, item in ipairs(eventList) do
            o:Field(item.name, item.count)
        end

        local funcList = {}
        for func, count in pairs(DF.RosterDebug.counts) do
            table.insert(funcList, {name = func, count = count})
        end
        table.sort(funcList, function(a, b) return a.count > b.count end)
        o:Section("Function calls", #funcList)
        for _, item in ipairs(funcList) do


            o:Field(item.name, item.count,
                item.count > 50 and "bad" or (item.count > 10 and "warn" or "good"))
        end

        if #eventList == 0 and #funcList == 0 then
            o:Line("no activity recorded", "neutral")
        end
    end
end


local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown
local UnregisterStateDriver = UnregisterStateDriver
























local menuClassifierHooked = false
function DF:InstallUnitMenuClassifierFix()
    if menuClassifierHooked or type(UnitPopup_OpenMenu) ~= "function" then return end
    menuClassifierHooked = true
    local reopening = false
    hooksecurefunc("UnitPopup_OpenMenu", function(which, contextData)
        if reopening then return end
        if which ~= "PET" and which ~= "OTHERPET" and which ~= "OTHERBATTLEPET" then return end
        local unit = contextData and contextData.unit
        if type(unit) ~= "string" then return end
        local lu = unit:lower()
        local isRaidToken = lu:match("^raid[0-9]+$") ~= nil
        if not isRaidToken and not lu:match("^party[0-9]+$") then return end
        local guid = UnitGUID(unit)
        if issecretvalue and issecretvalue(guid) then return end
        if type(guid) ~= "string" or not guid:find("^Player%-") then return end
        DF:Debug("HEADERS", "UnitMenuClassifierFix: %s menu opened for player token %s - reopening as %s",
            which, unit, isRaidToken and "RAID_PLAYER" or "PARTY")
        reopening = true



        UnitPopup_OpenMenu(isRaidToken and "RAID_PLAYER" or "PARTY", { unit = unit })
        reopening = false
    end)
end






function DF:InitializeHeaderChild(frame)
    if not frame then return end
    if frame.dfInitialized then return end
    

    frame.dfIsDandersFrame = true
    frame.dfIsHeaderChild = true
    

    local parent = frame:GetParent()
    local isRaid = false
    local isArena = false
    local isRaidCombined = false
    local isPinned = false
    if parent then
        local parentName = parent:GetName() or ""
        isArena = parentName:find("Arena") ~= nil
        isPinned = parentName:find("Pinned") ~= nil
        isRaid = parentName:find("Raid") ~= nil and not isArena and not isPinned



        isRaidCombined = (parentName:find("RaidGroup") ~= nil) or (parentName:find("RaidCombined") ~= nil)
    end




    if isPinned then
        isRaid = IsInRaid()
    end

    frame.isRaidFrame = isRaid
    frame.isArenaFrame = isArena
    frame.isPinnedFrame = isPinned
    frame.dfIsRaidCombinedChild = isRaidCombined


    if isRaid and DF.RegisterRaidFrame then
        DF:RegisterRaidFrame(frame)
    end

    if DF:DebugActive("LAYOUT") then
        DF:Debug("LAYOUT", "InitializeHeaderChild: parent=%s isRaid=%s isArena=%s isPinned=%s",
            frame:GetParent() and frame:GetParent():GetName() or "nil",
            tostring(isRaid), tostring(isArena), tostring(isPinned))
    end
    


    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local frameWidth = db.frameWidth or (isRaid and 80 or 120)
    local frameHeight = db.frameHeight or (isRaid and 40 or 50)


    DF:SetPixelPerfectSize(frame, frameWidth, frameHeight, db)
    

    DF:CreateFrameElements(frame)
    

    frame:RegisterForClicks("AnyUp")
    



    frame:SetAttribute("type1", "target")
    frame:SetAttribute("type2", "togglemenu")




    DF:InstallUnitMenuClassifierFix()
    

    DF:RegisterFrameForPing(frame)
    






    frame.dfEventsEnabled = true




    local function QueueFullFrameRefresh(self)
        if self._dfFullRefreshQueued then return end
        self._dfFullRefreshQueued = true



        local queuedAt = debugprofilestop()
        C_Timer.After(0, function()
            self._dfFullRefreshQueued = nil



            if self._dfFullRefreshAt and self._dfFullRefreshAt >= queuedAt
                and self._dfFullRefreshUnit == self.unit then
                return
            end
            if self:IsVisible() and self.unit then

                if DF.FullFrameRefresh then
                    DF:FullFrameRefresh(self)
                else

                    if DF.UpdateUnitFrame then DF:UpdateUnitFrame(self) end
                    if DF.UpdateAuras then DF:UpdateAuras(self) end
                    if DF.UpdateDefensiveBar then DF:UpdateDefensiveBar(self) end
                    if DF.UpdateRoleIcon then DF:UpdateRoleIcon(self) end
                end
            end
        end)
    end




    frame:HookScript("OnAttributeChanged", function(self, name, value)
        if name == "unit" then
            DF:RosterDebugCount("OnAttributeChanged(unit)")
            

            local actualUnit = value and SecureButton_GetModifiedUnit(self) or nil
            local oldUnit = self.unit
            

            local rawNewGuid = actualUnit and UnitGUID(actualUnit) or nil
            local newGuid = (rawNewGuid and not issecretvalue(rawNewGuid)) and rawNewGuid or nil
            local oldGuid = oldUnit and unitGuidCache[oldUnit] or nil





            if not oldUnit and not actualUnit then
                return
            end



            if oldUnit == actualUnit then
                if newGuid and newGuid == oldGuid then

                    DF:RosterDebugCount("OnAttributeChanged(unit)-SKIPPED-same")



                    if not self.dfStandalone and (not self.isPinnedFrame or self.isPinnedBossFrame)
                        and unitFrameMap[actualUnit] ~= self and IsMapFrameUsable(self) then
                        unitFrameMap[actualUnit] = self
                    end
                    return
                end

                DF:RosterDebugCount("OnAttributeChanged(unit)-SAME-UNIT-NEW-GUID")

            end



            if actualUnit and oldUnit and newGuid and newGuid == oldGuid then

                DF:RosterDebugCount("OnAttributeChanged(unit)-SKIPPED-same-guid")




                if not self.dfStandalone and (not self.isPinnedFrame or self.isPinnedBossFrame) then
                    if unitFrameMap[oldUnit] == self then
                        unitFrameMap[oldUnit] = nil
                    end
                    unitFrameMap[actualUnit] = self
                end
                self.unit = actualUnit
                ClearUnitCache(oldUnit)
                ClearUnitCache(actualUnit)
                unitGuidCache[actualUnit] = newGuid

                if DF.ResetPhasedCache then
                    DF:ResetPhasedCache(oldUnit)
                    DF:ResetPhasedCache(actualUnit)
                end
                







                if DF.InvalidatePetAnchors then DF:InvalidatePetAnchors() end




                if self.isPinnedFrame then DF:InvalidatePinnedUnitCache() end




                QueueFullFrameRefresh(self)
                return
            end

            DF:RosterDebugCount("OnAttributeChanged(unit)-PROCESSED")
            if DF:DebugActive("ROSTER") then
                DF:Debug("ROSTER", "OnAttributeChanged: %s -> %s (isRaid=%s)",
                    tostring(oldUnit), tostring(actualUnit), tostring(self.isRaidFrame))
            end
            

            if oldUnit then


                if not self.dfStandalone and (not self.isPinnedFrame or self.isPinnedBossFrame)
                    and unitFrameMap[oldUnit] == self then
                    unitFrameMap[oldUnit] = nil
                end

                if oldUnit == "player" and DF.playerFrame == self then
                    DF.playerFrame = nil
                end
                ClearUnitCache(oldUnit)

                if DF.ResetPhasedCache then DF:ResetPhasedCache(oldUnit) end


            end
            
            self.unit = actualUnit









            if DF.InvalidatePetAnchors then DF:InvalidatePetAnchors() end


            if self.isPinnedFrame then DF:InvalidatePinnedUnitCache() end




            self.dfInRange = nil

            if actualUnit then

                ClearUnitCache(actualUnit)



                if DF.UpdateRange then
                    DF:UpdateRange(self)
                end

                if DF.ResetPhasedCache then DF:ResetPhasedCache(actualUnit) end


                if not self.dfStandalone and (not self.isPinnedFrame or self.isPinnedBossFrame) then
                    unitFrameMap[actualUnit] = self
                end
                local cacheGuid = UnitGUID(actualUnit)
                if cacheGuid and not issecretvalue(cacheGuid) then
                    unitGuidCache[actualUnit] = cacheGuid
                end

                local num = actualUnit:match("%d+")
                if num then
                    self.index = tonumber(num)
                elseif actualUnit == "player" then
                    self.index = 0











                    if not self.isPinnedFrame and not self.dfStandalone then
                        DF.playerFrame = self
                    end
                end











                if DF.ClickCast and DF.ClickCast.EnsureRegistered then
                    DF.ClickCast:EnsureRegistered(self)
                end
                


            end
            
            if actualUnit then
                QueueFullFrameRefresh(self)



                pcall(DF.UpdateName, DF, self)
                pcall(DF.UpdateHealthFast, DF, self)
                pcall(DF.ApplyHealthColors, DF, self)
                pcall(DF.UpdateFrameBorderUnitColor, DF, self)
                if DF.RenderTextDesignerNow then pcall(DF.RenderTextDesignerNow, DF, self) end
            end







            if not self.dfStandalone then
                local sortType
                if self.isArenaFrame then
                    sortType = "arena"
                elseif self.isRaidFrame then
                    sortType = "raid"
                else
                    sortType = "party"
                end
                DF._sortCallbackPending = DF._sortCallbackPending or {}
                if not DF._sortCallbackPending[sortType] then
                    DF._sortCallbackPending[sortType] = true
                    C_Timer.After(0, function()
                        DF._sortCallbackPending[sortType] = nil
                        if DF.FireAPICallback then
                            DF:FireAPICallback("OnFramesSorted", sortType)
                        end
                    end)
                end
            end
        end
    end)


    local currentUnit = frame:GetAttribute("unit")
    if currentUnit then
        frame.unit = currentUnit


        if not frame.dfStandalone and (not frame.isPinnedFrame or frame.isPinnedBossFrame) then
            unitFrameMap[currentUnit] = frame
        end
        local num = currentUnit:match("%d+")
        if num then
            frame.index = tonumber(num)
        elseif currentUnit == "player" then
            frame.index = 0
        end
        


    end
    

    frame.dfInitialized = true
    

    DF:RegisterFrameWithClickCast(frame)











    local function OnHeaderChildEnter(self)
        local frameDb = DF:GetFrameDB(self)
        if DF.NoteTooltipHover then DF:NoteTooltipHover(self, OnHeaderChildEnter) end


        self.dfIsHovered = true
        if DF.UpdateHighlights then
            DF:UpdateHighlights(self)
        end

        if DF.RefreshFrameFadeForHover then DF:RefreshFrameFadeForHover(self) end

        if DF.OnFrameHoverChanged then DF:OnFrameHoverChanged(self, self.dfIsHovered) end


        if DF.ShowBindingTooltip then DF:ShowBindingTooltip(self) end


        local focus = GetMouseFocus and GetMouseFocus() or GetMouseFoci and GetMouseFoci()[1]
        if focus and focus ~= self and focus.unitFrame == self then
            return
        end


        if not frameDb.tooltipFrameEnabled then return end









        if DF.TooltipAllowed and not DF:TooltipAllowed(frameDb, "Frame", "header") then
            if DF.HideOwnedTooltip then DF:HideOwnedTooltip(self, "header") end
            return
        end


        if self.unit and UnitExists(self.unit) then
            local anchorType = frameDb.tooltipFrameAnchor or "CURSOR"
            if anchorType == "CURSOR" then
                GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
            elseif anchorType == "FRAME" then
                local anchorPos = frameDb.tooltipFrameAnchorPos or "BOTTOMRIGHT"
                local offsetX = frameDb.tooltipFrameX or 0
                local offsetY = frameDb.tooltipFrameY or 0
                GameTooltip:SetOwner(self, "ANCHOR_NONE")
                GameTooltip:ClearAllPoints()
                GameTooltip:SetPoint(anchorPos, self, anchorPos, offsetX, offsetY)
            else
                GameTooltip_SetDefaultAnchor(GameTooltip, self)
            end
            GameTooltip:SetUnit(self.unit)

            if DF.ShowRaiderIOFallback then DF:ShowRaiderIOFallback(GameTooltip, self.unit) end


            if DF.StartTooltipRefresh then DF:StartTooltipRefresh(self) end
        end
    end

    frame:HookScript("OnEnter", OnHeaderChildEnter)

    frame:HookScript("OnLeave", function(self)
        if DF.ClearTooltipHover then DF:ClearTooltipHover(self) end

        self.dfIsHovered = false
        if DF.UpdateHighlights then
            DF:UpdateHighlights(self)
        end
        if DF.RefreshFrameFadeForHover then DF:RefreshFrameFadeForHover(self) end

        if DF.OnFrameHoverChanged then DF:OnFrameHoverChanged(self, self.dfIsHovered) end


        if DF.StopTooltipRefresh then DF:StopTooltipRefresh() end


        local focus = GetMouseFocus and GetMouseFocus() or GetMouseFoci and GetMouseFoci()[1]
        if focus and focus.unitFrame == self then
            return
        end
        GameTooltip:Hide()
        if DFBindingTooltip and focus ~= self then DFBindingTooltip:Hide(); DFBindingTooltip.anchorFrame = nil end
    end)


    if DF.ApplyFrameLayout then
        DF:ApplyFrameLayout(frame)
    end
    




    frame:HookScript("OnShow", function(self)








        if self.unit and not self.dfStandalone and (not self.isPinnedFrame or self.isPinnedBossFrame) then
            local owner = unitFrameMap[self.unit]
            if not (self.dfEventsEnabled == false and owner and owner ~= self
                and IsMapFrameUsable(owner)) then
                unitFrameMap[self.unit] = self
            end
        end







        if self._dfShowRefreshQueued then return end
        self._dfShowRefreshQueued = true
        C_Timer.After(0.05, function()
            self._dfShowRefreshQueued = nil
            if self and self.unit and self:IsVisible() then
                if DF:DebugActive("LAYOUT") then
                    DF:Debug("LAYOUT", "OnShow refresh: %s (headerChild=%s isRaid=%s)",
                        self.unit or "?", tostring(self.dfIsHeaderChild), tostring(self.isRaidFrame))
                end





                if DF.ApplyFrameLayout and not self.dfIsRaidCombinedChild then
                    DF:ApplyFrameLayout(self)
                end

                if DF.UpdateUnitFrame then
                    DF:UpdateUnitFrame(self)
                end

                if DF.UpdateAuras then
                    DF:UpdateAuras(self)
                end

                if DF.UpdateDefensiveBar then
                    DF:UpdateDefensiveBar(self)
                end

                if DF.UpdateMissingBuffIcon then
                    DF:UpdateMissingBuffIcon(self)
                end

                if DF.UpdateRoleIcon then DF:UpdateRoleIcon(self) end
                if DF.UpdateLeaderIcon then DF:UpdateLeaderIcon(self) end
                if DF.UpdateRaidTargetIcon then DF:UpdateRaidTargetIcon(self) end

                if DF.UpdateDispelOverlay then
                    DF:UpdateDispelOverlay(self)
                end

                if DF.UpdateHighlights then
                    DF:UpdateHighlights(self)
                end

                if DF.ApplyResourceBarLayout then
                    DF:ApplyResourceBarLayout(self)
                end
                if DF.UpdateResourceBar then
                    DF:UpdateResourceBar(self)
                end
            end
        end)
    end)
    


    C_Timer.After(0.1, function()
        if frame and frame.unit and frame:IsVisible() then
            if DF.UpdateRoleIcon then DF:UpdateRoleIcon(frame) end
            if DF.UpdateLeaderIcon then DF:UpdateLeaderIcon(frame) end
            if DF.UpdateRaidTargetIcon then DF:UpdateRaidTargetIcon(frame) end
            if DF.UpdateReadyCheckIcon then DF:UpdateReadyCheckIcon(frame) end
            if DF.UpdatePingIcon then DF:UpdatePingIcon(frame) end
        end
    end)
    

    if DF:DebugActive("HEADERS") then
        headerDebug("Initialized child frame:", frame:GetName(), "Size:", frameWidth, "x", frameHeight)
    end
end























function DF:InitStandaloneFrame(frame, db)
    if not frame or type(db) ~= "table" then
        DF:DebugError("LAYOUT", "InitStandaloneFrame: needs a frame and a settings table")
        return nil
    end
    frame.dfStandalone = true
    frame.dfDB = db


    DF.StandaloneFrames = DF.StandaloneFrames or setmetatable({}, { __mode = "k" })
    DF.StandaloneFrames[frame] = true
    frame.isRaidFrame = false
    frame.isArenaFrame = false
    frame.isPinnedFrame = false
    frame.isPinnedBossFrame = nil
    frame.dfIsRaidCombinedChild = false
    if DF.raidFrameRegistry then DF.raidFrameRegistry[frame] = nil end


    local released = false
    for unit, f in pairs(unitFrameMap) do
        if f == frame then
            unitFrameMap[unit] = nil
            released = true
        end
    end
    if DF.playerFrame == frame then DF.playerFrame = nil end
    if released and DF.RebuildUnitFrameMap then DF:RebuildUnitFrameMap() end


    if DF.ApplyFrameLayout and not InCombatLockdown() then
        DF:ApplyFrameLayout(frame)
    end
    DF:Debug("LAYOUT", "InitStandaloneFrame: %s", frame.GetName and frame:GetName() or "?")
    return frame
end






function DF:CreateContainers()
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    


    if not DF.partyContainer then
        local parent = DF.container or UIParent
        if DF:DebugActive("HEADERS") then
            headerDebug("Creating partyContainer, parent:", parent:GetName() or "UIParent")
        end
        

        if DF.container then
            DF.container:Show()
        end
        
        DF.partyContainer = CreateFrame("Frame", "DandersPartyContainer", parent, "SecureFrameTemplate")
        


        if DF.container then
            DF.partyContainer:SetAllPoints(DF.container)
        else
            local partyScale = db.frameScale or 1.0
            DF.partyContainer:SetScale(partyScale)
            DF.partyContainer:SetPoint("CENTER", UIParent, "CENTER", (db.anchorX or 0) / partyScale, (db.anchorY or 0) / partyScale)
        end
        DF.partyContainer:SetSize(500, 200)
        DF.partyContainer:Show()
    end
    

    if not DF.raidContainer then
        local raidScale = raidDb.frameScale or 1.0
        DF.raidContainer = CreateFrame("Frame", "DandersRaidContainer", UIParent, "SecureFrameTemplate")
        DF.raidContainer:SetScale(raidScale)
        DF.raidContainer:SetPoint("CENTER", UIParent, "CENTER", (raidDb.raidAnchorX or 0) / raidScale, (raidDb.raidAnchorY or 0) / raidScale)
        DF.raidContainer:SetSize(600, 400)
        DF.raidContainer:SetMovable(true)
        DF.raidContainer:Hide()
    end
end





function DF:CreatePartyHeader()
    if DF.partyHeader then return end
    
    local db = DF:GetDB()
    
    DF.partyHeader = CreateFrame("Frame", "DandersPartyHeader", DF.partyContainer, "SecureGroupHeaderTemplate")
    

    DF.partyHeader:SetAttribute("showPlayer", not db.hidePlayerFrame)
    DF.partyHeader:SetAttribute("showParty", true)
    DF.partyHeader:SetAttribute("showRaid", false)
    DF.partyHeader:SetAttribute("showSolo", db.soloMode or false)
    

    DF.partyHeader:SetAttribute("template", "DandersUnitButtonTemplate")
















    local horizontal = (db.growDirection == "HORIZONTAL")











    local function snapInit(value)
        if db.pixelPerfect and DF.PixelPerfect then
            return DF:PixelPerfect(value)
        end
        return value
    end
    local spacing = snapInit(db.frameSpacing or 2)
    DF.partyHeader:SetAttribute("point", horizontal and "LEFT" or "TOP")

    if horizontal then
        DF.partyHeader:SetAttribute("xOffset", spacing)
        DF.partyHeader:SetAttribute("yOffset", 0)
    else
        DF.partyHeader:SetAttribute("xOffset", 0)
        DF.partyHeader:SetAttribute("yOffset", -spacing)
    end
    DF.partyHeader:SetAttribute("maxColumns", 1)
    DF.partyHeader:SetAttribute("unitsPerColumn", 5)
    

    DF.partyHeader:SetAttribute("frameWidth", snapInit(db.frameWidth or 120))
    DF.partyHeader:SetAttribute("frameHeight", snapInit(db.frameHeight or 50))
    DF.partyHeader:SetAttribute("spacing", spacing)
    DF.partyHeader:SetAttribute("horizontal", horizontal)




    if DF.partyHeader.SetFrameRef then
        DF.partyHeader:SetFrameRef("container", DF.partyContainer)
    end
    

    if horizontal then
        DF.partyHeader:SetPoint("LEFT", DF.partyContainer, "LEFT", 0, 0)
    else
        DF.partyHeader:SetPoint("TOP", DF.partyContainer, "TOP", 0, 0)
    end
    




    DF.partyHeader:SetAttribute("startingIndex", -4)
    DF.partyHeader:Show()
    DF.partyHeader:SetAttribute("startingIndex", 1)
    
    if DF:DebugActive("HEADERS") then
        headerDebug("Created party header (includes player)")

        C_Timer.After(0.1, function()
            for i = 1, 10 do
                local child = DF.partyHeader:GetAttribute("child" .. i)
                if child then
                    if DF:DebugActive("HEADERS") then
                        headerDebug("  Child " .. i .. ":", child:GetName())
                    end
                end
            end
        end)
    end
end







function DF:CreateArenaHeader()
    if DF.arenaHeader then return end
    

    local db = DF:GetDB()
    

    DF.arenaHeader = CreateFrame("Frame", "DandersArenaHeader", DF.partyContainer, "SecureGroupHeaderTemplate")
    


    DF.arenaHeader:SetAttribute("showPlayer", true)
    DF.arenaHeader:SetAttribute("showParty", false)
    DF.arenaHeader:SetAttribute("showRaid", true)
    DF.arenaHeader:SetAttribute("showSolo", false)
    

    DF.arenaHeader:SetAttribute("template", "DandersUnitButtonTemplate")
    















    local horizontal = (db.growDirection == "HORIZONTAL")



    local function snapInit(value)
        if db.pixelPerfect and DF.PixelPerfect then
            return DF:PixelPerfect(value)
        end
        return value
    end
    local spacing = snapInit(db.frameSpacing or 2)
    DF.arenaHeader:SetAttribute("point", horizontal and "LEFT" or "TOP")
    if horizontal then
        DF.arenaHeader:SetAttribute("xOffset", spacing)
        DF.arenaHeader:SetAttribute("yOffset", 0)
    else
        DF.arenaHeader:SetAttribute("xOffset", 0)
        DF.arenaHeader:SetAttribute("yOffset", -spacing)
    end
    DF.arenaHeader:SetAttribute("maxColumns", 1)
    DF.arenaHeader:SetAttribute("unitsPerColumn", 5)
    

    DF.arenaHeader:SetAttribute("frameWidth", snapInit(db.frameWidth or 120))
    DF.arenaHeader:SetAttribute("frameHeight", snapInit(db.frameHeight or 50))
    DF.arenaHeader:SetAttribute("spacing", spacing)
    DF.arenaHeader:SetAttribute("horizontal", horizontal)


    if DF.arenaHeader.SetFrameRef then
        DF.arenaHeader:SetFrameRef("container", DF.partyContainer)
    end
    

    if horizontal then
        DF.arenaHeader:SetPoint("LEFT", DF.partyContainer, "LEFT", 0, 0)
    else
        DF.arenaHeader:SetPoint("TOP", DF.partyContainer, "TOP", 0, 0)
    end
    




    DF.arenaHeader:SetAttribute("startingIndex", -4)
    DF.arenaHeader:Show()
    DF.arenaHeader:SetAttribute("startingIndex", 1)
    DF.arenaHeader:Hide()
    
    if DF:DebugActive("HEADERS") then
        headerDebug("Created arena header (raid units 1-5)")
        C_Timer.After(0.1, function()
            for i = 1, 10 do
                local child = DF.arenaHeader:GetAttribute("child" .. i)
                if child then
                    if DF:DebugActive("HEADERS") then
                        headerDebug("  Arena Child " .. i .. ":", child:GetName())
                    end
                end
            end
        end)
    end
end






function DF:CreateRaidHeaders()
    local db = DF:GetRaidDB()
    


    local containerWasHidden = not DF.raidContainer:IsShown()
    if containerWasHidden then
        DF.raidContainer:Show()
    end
    

    DF:CreateRaidCombinedHeader()
    DF:CreateRaidSeparatedHeaders()



    DF:CreateRaidPositionHandler()
    


    C_Timer.After(0.1, function()

        if InCombatLockdown() then
            DF.pendingRaidHide = true
            return
        end
        

        if not IsInRaid() then
            if DF.raidContainer then
                DF.raidContainer:Hide()
            end
            if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
                DF.FlatRaidFrames.header:Hide()
            end
            for i = 1, 8 do
                if DF.raidSeparatedHeaders and DF.raidSeparatedHeaders[i] then
                    DF.raidSeparatedHeaders[i]:Hide()
                end
            end
        end
        

        if DF:DebugActive("HEADERS") then
            local flatCount = 0
            if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
                for i = 1, 40 do
                    if DF.FlatRaidFrames.header:GetAttribute("child" .. i) then
                        flatCount = flatCount + 1
                    end
                end
            end
            headerDebug("FlatRaidFrames header children after delay:", flatCount)
            

            if DF.raidSeparatedHeaders then
                for g = 1, 8 do
                    local header = DF.raidSeparatedHeaders[g]
                    if header then
                        local count = 0
                        for i = 1, 5 do
                            if header:GetAttribute("child" .. i) then
                                count = count + 1
                            end
                        end
                        if count > 0 then
                            DF:Debug("HEADERS", "  Group %s header children: %s", g, count)
                        end
                    end
                end
            end
        end
    end)
end






function DF:ApplyFlatLayoutAttributes()

    if DF.FlatRaidFrames and DF.FlatRaidFrames.initialized then
        DF.FlatRaidFrames:ApplyLayoutSettings()
    end
end

function DF:CreateRaidCombinedHeader()


    headerDebug("CreateRaidCombinedHeader: Legacy system removed, using FlatRaidFrames")
end









function DF:InstallFlatLayoutDebugHooks()











    DF._flatDbgHooked = DF._flatDbgHooked or {}
    local hooked = DF._flatDbgHooked

    local function traceWrite(label)
        return function(_, a, b)
            if not DF:DebugActive("FLATRAID") then return end
            DF:Debug("FLATRAID", "HOOK %s(%s%s) from\n%s", label, tostring(a),
                b ~= nil and (", " .. tostring(b)) or "", debugstack(2, 20, 0) or "unknown")
        end
    end

    local added = 0

    if DF.raidContainer and not hooked.container then
        hooksecurefunc(DF.raidContainer, "SetSize", traceWrite("raidContainer:SetSize"))
        hooksecurefunc(DF.raidContainer, "SetPoint", traceWrite("raidContainer:SetPoint"))
        hooksecurefunc(DF.raidContainer, "ClearAllPoints", traceWrite("raidContainer:ClearAllPoints"))
        hooked.container = true
        added = added + 1
    end

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header and not hooked.header then
        local header = DF.FlatRaidFrames.header
        hooksecurefunc(header, "SetSize", traceWrite("header:SetSize"))
        hooksecurefunc(header, "SetPoint", traceWrite("header:SetPoint"))
        hooksecurefunc(header, "ClearAllPoints", traceWrite("header:ClearAllPoints"))
        hooksecurefunc(header, "SetWidth", traceWrite("header:SetWidth"))
        hooksecurefunc(header, "SetHeight", traceWrite("header:SetHeight"))
        hooked.header = true
        added = added + 1
    end


    DF.flatLayoutDebugHooksInstalled = (hooked.container or hooked.header) and true or false
    return added
end


DF:RegisterDebugSlash("DFFLATDEBUG", "Trace every write to the raid container/header (until reload)", true, "/dfflatdebug")
SlashCmdList["DFFLATDEBUG"] = function()



    local added = DF:InstallFlatLayoutDebugHooks()

    if added > 0 then
        DF:Say("Call-stack hooks armed", added .. " surface(s)", "GOOD")
        DF:Say("Enable the FLATRAID category in the debug console to see them.")
    elseif DF.flatLayoutDebugHooksInstalled then
        DF:Say("Call-stack hooks are already armed. Reload to remove them.")
    else
        DF:Say("No raid container or flat header exists yet — nothing to hook.")
    end
end







function DF:DumpFlatLayoutState(o)
    if not o then return end
    local db = DF:GetRaidDB()

    o:Section("Layout")
    o:Field("innerContainer", DF.FlatRaidFrames and DF.FlatRaidFrames.innerContainer and "exists" or "none",
        (DF.FlatRaidFrames and DF.FlatRaidFrames.innerContainer) and "GOOD" or "NEUTRAL")
    o:Field("growth anchor", db.raidFlatGrowthAnchor or "TOPLEFT", "NEUTRAL")
    o:Field("frame anchor", db.raidFlatFrameAnchor or "START", "NEUTRAL")
    o:Field("column anchor", db.raidFlatColumnAnchor or "START", "NEUTRAL")
    o:Field("spacing", (db.raidFlatHorizontalSpacing or 0) .. " h, " .. (db.raidFlatVerticalSpacing or 0) .. " v", "NEUTRAL")
    o:Field("frame size", (db.frameWidth or "?") .. " x " .. (db.frameHeight or "?"), "NEUTRAL")

    if not DF.raidContainer then
        o:Section("Raid container")
        o:Line("none", "BAD")
        return
    end
    local w, h = DF.raidContainer:GetSize()
    local point, _, relativePoint, x, y = DF.raidContainer:GetPoint(1)
    o:Section("Raid container", DF.raidContainer:IsShown() and "shown" or "hidden")
    o:Field("size", string.format("%.0f x %.0f", w, h), "NEUTRAL")
    o:Field("anchor", string.format("%s -> %s at %.0f, %.0f",
        tostring(point), tostring(relativePoint), x or 0, y or 0), "NEUTRAL")
end








DF:RegisterDebugSlash("DFFLATOVERLAY", "Flat raid debug overlay", true, "/dfflatoverlay")
SlashCmdList["DFFLATOVERLAY"] = function()
    DF:ToggleFlatDebugOverlay()
end

function DF:ToggleFlatDebugOverlay()
    if DF.flatDebugOverlay and DF.flatDebugOverlay:IsShown() then
        DF.flatDebugOverlay:Hide()
        DF:Say("Overlay HIDDEN")
        return
    end
    
    DF:CreateFlatDebugOverlay()
    DF.flatDebugOverlay:Show()
    DF:Say("Overlay SHOWN - Magenta = expected positions, Cyan = actual child positions")
end

function DF:CreateFlatDebugOverlay()
    if not DF.raidContainer then
        DF:Say("No raidContainer exists!")
        return
    end
    
    local db = DF:GetRaidDB()
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40
    local hSpacing = db.raidFlatHorizontalSpacing or 2
    local vSpacing = db.raidFlatVerticalSpacing or 2
    local horizontal = (db.growDirection == "HORIZONTAL")
    local playersPerUnit = db.raidPlayersPerRow or 5
    local reverseFill = db.raidFlatReverseFillOrder or false
    local anchor = db.raidFlatFrameAnchor or "START"
    local maxColumns = math.ceil(40 / playersPerUnit)
    

    if not DF.flatDebugOverlay then
        DF.flatDebugOverlay = CreateFrame("Frame", "DFDebugOverlay", UIParent)
        DF.flatDebugOverlay:SetFrameStrata("HIGH")
        DF.flatDebugOverlay.expectedBoxes = {}
        DF.flatDebugOverlay.actualBoxes = {}
    end
    
    local overlay = DF.flatDebugOverlay
    

    overlay:ClearAllPoints()
    overlay:SetAllPoints(DF.raidContainer)
    

    for _, box in ipairs(overlay.expectedBoxes) do
        box:Hide()
    end
    for _, box in ipairs(overlay.actualBoxes) do
        box:Hide()
    end
    

    local containerWidth, containerHeight
    if horizontal then
        containerWidth = playersPerUnit * frameWidth + (playersPerUnit - 1) * hSpacing
        containerHeight = maxColumns * frameHeight + (maxColumns - 1) * vSpacing
    else
        containerWidth = maxColumns * frameWidth + (maxColumns - 1) * hSpacing
        containerHeight = playersPerUnit * frameHeight + (playersPerUnit - 1) * vSpacing
    end
    
    overlay:SetSize(containerWidth, containerHeight)
    

    if not overlay.border then
        overlay.border = CreateFrame("Frame", nil, overlay, "BackdropTemplate")
        overlay.border:SetAllPoints()
        overlay.border:SetBackdrop({
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 2,
        })
        overlay.border:SetBackdropBorderColor(1, 1, 0, 1)
    end
    overlay.border:Show()
    
    local o = DF:Out("Flat Overlay", "geometry")
    o:Field("Container size", containerWidth .. " x " .. containerHeight)
    o:Field("horizontal", tostring(horizontal))
    o:Field("playersPerUnit", playersPerUnit)
    o:Field("spacing", hSpacing .. " h, " .. vSpacing .. " v")
    o:Field("anchor", anchor)
    o:Field("reverseFill", tostring(reverseFill))
    


    for i = 1, 40 do
        local box = overlay.expectedBoxes[i]
        if not box then
            box = CreateFrame("Frame", nil, overlay, "BackdropTemplate")
            box:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            box:SetBackdropColor(1, 0, 1, 0.3)
            box:SetBackdropBorderColor(1, 0, 1, 1)
            overlay.expectedBoxes[i] = box
            

            box.text = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            box.text:SetPoint("CENTER")
            box.text:SetTextColor(1, 1, 1, 1)
        end
        
        box:SetSize(frameWidth - 4, frameHeight - 4)
        box.text:SetText(i)
        

        local col, row
        if horizontal then

            col = ((i - 1) % playersPerUnit)
            row = math.floor((i - 1) / playersPerUnit)
        else

            row = ((i - 1) % playersPerUnit)
            col = math.floor((i - 1) / playersPerUnit)
        end
        

        local x, y
        
        if horizontal then

            if reverseFill then
                x = containerWidth - (col + 1) * frameWidth - col * hSpacing
            else
                x = col * (frameWidth + hSpacing)
            end
            

            if anchor == "END" then
                y = -(containerHeight - (row + 1) * frameHeight - row * vSpacing)
            else
                y = -(row * (frameHeight + vSpacing))
            end
        else


            if anchor == "END" then
                x = containerWidth - (col + 1) * frameWidth - col * hSpacing
            else
                x = col * (frameWidth + hSpacing)
            end
            

            if reverseFill then
                y = -(containerHeight - (row + 1) * frameHeight - row * vSpacing)
            else
                y = -(row * (frameHeight + vSpacing))
            end
        end
        
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", overlay, "TOPLEFT", x + 2, y - 2)
        box:Show()
    end
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        for i = 1, 40 do
            local child = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if child then
                local box = overlay.actualBoxes[i]
                if not box then
                    box = CreateFrame("Frame", nil, overlay, "BackdropTemplate")
                    box:SetBackdrop({
                        edgeFile = "Interface\\Buttons\\WHITE8x8",
                        edgeSize = 2,
                    })
                    box:SetBackdropBorderColor(0, 1, 1, 1)
                    overlay.actualBoxes[i] = box
                    

                    box.text = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    box.text:SetPoint("BOTTOMRIGHT", -2, 2)
                    box.text:SetTextColor(0, 1, 1, 1)
                end
                

                local childLeft = child:GetLeft()
                local childTop = child:GetTop()
                local containerLeft = DF.raidContainer:GetLeft()
                local containerTop = DF.raidContainer:GetTop()
                
                if childLeft and childTop and containerLeft and containerTop then
                    local relX = childLeft - containerLeft
                    local relY = childTop - containerTop
                    
                    box:SetSize(child:GetWidth(), child:GetHeight())
                    box:ClearAllPoints()
                    box:SetPoint("TOPLEFT", overlay, "TOPLEFT", relX, relY)
                    box.text:SetText("c" .. i)
                    box:Show()
                else
                    box:Hide()
                end
            end
        end
    end
    
    DF:Say("Overlay created with 40 expected (magenta) + actual (cyan) boxes")
end

function DF:CreateRaidSeparatedHeaders()
    if DF.raidSeparatedHeaders and DF.raidSeparatedHeaders[1] then return end
    
    local db = DF:GetRaidDB()
    local horizontal = (db.growDirection == "HORIZONTAL")
    
    DF.raidSeparatedHeaders = {}
    

    local groupColors = {
        {1, 0, 0, 0.3},
        {0, 1, 0, 0.3},
        {0, 0, 1, 0.3},
        {1, 1, 0, 0.3},
        {1, 0, 1, 0.3},
        {0, 1, 1, 0.3},
        {1, 0.5, 0, 0.3},
        {0.5, 0, 1, 0.3},
    }
    
    for group = 1, 8 do
        local header = CreateFrame("Frame", "DandersRaidGroup" .. group .. "Header", DF.raidContainer, "SecureGroupHeaderTemplate")
        

        header:SetAttribute("showPlayer", true)
        header:SetAttribute("showParty", false)
        header:SetAttribute("showRaid", true)
        header:SetAttribute("showSolo", false)





        SetHeaderAttribute(header, "groupFilter", tostring(group))
        

        header:SetAttribute("template", "DandersUnitButtonTemplate")
        









        local spacing = db.frameSpacing or 2
        if db.pixelPerfect and DF.PixelPerfect then spacing = DF:PixelPerfect(spacing) end
        if horizontal then

            header:SetAttribute("point", "TOP")
            header:SetAttribute("columnAnchorPoint", "LEFT")
            header:SetAttribute("xOffset", 0)
            header:SetAttribute("yOffset", -spacing)
        else

            header:SetAttribute("point", "LEFT")
            header:SetAttribute("columnAnchorPoint", "TOP")
            header:SetAttribute("xOffset", spacing)
            header:SetAttribute("yOffset", 0)
        end
        header:SetAttribute("unitsPerColumn", 5)
        header:SetAttribute("maxColumns", 1)
        

        header:SetAttribute("groupIndex", group)
        header:SetAttribute("frameWidth", db.frameWidth or 80)
        header:SetAttribute("frameHeight", db.frameHeight or 40)
        header:SetAttribute("spacing", db.frameSpacing or 2)
        

        local debugBg = header:CreateTexture(nil, "BACKGROUND")
        debugBg:SetAllPoints()
        debugBg:SetColorTexture(unpack(groupColors[group]))
        debugBg:Hide()
        header.debugBackground = debugBg
        

        local label = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("TOP", header, "TOP", 0, -2)
        label:SetText(group)
        label:Hide()
        header.debugLabel = label
        

        if header.SetFrameRef then
            header:SetFrameRef("container", DF.raidContainer)
        end
        

        header:SetAttribute("startingIndex", -4)
        header:Show()
        header:SetAttribute("startingIndex", 1)

        
        DF.raidSeparatedHeaders[group] = header
    end
    
    headerDebug("Created 8 separated raid headers")
end



















function DF:ComputeRaidContainerCompensation()
    return 0, 0
end





















function DF:ComputeRaidMainGroupAnchorOffset()
    local db = DF:GetRaidDB()
    if not db then return 0, 0 end
    if not db.raidUseGroups then return 0, 0 end
    if (db.raidGroupAnchor or "START") ~= "CENTER" then return 0, 0 end
    if (db.raidGroupCenterMode or "ALL") ~= "MAIN" then return 0, 0 end

    local groupsPerRow = db.raidGroupsPerRow or 8
    if groupsPerRow < 1 then groupsPerRow = 1 end
    if groupsPerRow > 8 then groupsPerRow = 8 end
    local rem8 = 8 % groupsPerRow
    local fullGridRC = (8 - rem8) / groupsPerRow
    if rem8 > 0 then fullGridRC = fullGridRC + 1 end

    if fullGridRC <= 1 then return 0, 0 end



    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40
    local spacing = db.frameSpacing or 2
    local rowColSpacing = db.raidRowColSpacing or 30
    if db.pixelPerfect and DF.PixelPerfect then
        frameWidth = DF:PixelPerfect(frameWidth)
        frameHeight = DF:PixelPerfect(frameHeight)
        spacing = DF:PixelPerfect(spacing)
        rowColSpacing = DF:PixelPerfect(rowColSpacing)
    end

    local isHorizontal = (db.growDirection or "HORIZONTAL") == "HORIZONTAL"
    local groupDim
    if isHorizontal then
        groupDim = 5 * frameHeight + 4 * spacing
    else
        groupDim = 5 * frameWidth + 4 * spacing
    end
    local total = fullGridRC * groupDim + (fullGridRC - 1) * rowColSpacing
    local m = (total - groupDim) / 2




    local playersEnd = (db.raidPlayerAnchor or "START") == "END"
    local wrapEnd = (db.raidGroupRowGrowth or "START") == "END"
    local mainAtNear = (playersEnd == wrapEnd)

    if isHorizontal then


        return 0, mainAtNear and -m or m
    else


        return mainAtNear and m or -m, 0
    end
end

function DF:CreateRaidPositionHandler()
    if DF.raidPositionHandler then return end
    if not DF.raidContainer then return end
    if not DF.raidSeparatedHeaders then return end
    

    if InCombatLockdown() then
        DF:Err("Cannot create raid position handler in combat")
        DF.pendingRaidPositionHandler = true
        return
    end
    
    local db = DF:GetRaidDB()
    

    DF.raidPositionHandler = CreateFrame("Frame", "DandersRaidPositionHandler", UIParent, "SecureHandlerBaseTemplate")
    local handler = DF.raidPositionHandler
    

    SecureHandlerSetFrameRef(handler, "container", DF.raidContainer)
    for i = 1, 8 do
        if DF.raidSeparatedHeaders[i] then
            SecureHandlerSetFrameRef(handler, "group" .. i, DF.raidSeparatedHeaders[i])
        end
    end
    









    local function snapInit(value)
        if db.pixelPerfect and DF.PixelPerfect then
            return DF:PixelPerfect(value)
        end
        return value
    end
    handler:SetAttribute("framewidth", snapInit(db.frameWidth or 80))
    handler:SetAttribute("frameheight", snapInit(db.frameHeight or 40))
    handler:SetAttribute("spacing", snapInit(db.frameSpacing or 2))
    handler:SetAttribute("groupspacing", snapInit(db.raidGroupSpacing or 10))
    handler:SetAttribute("playergrowfrom", db.raidPlayerAnchor or "START")
    handler:SetAttribute("groupsgrowfrom", db.raidGroupAnchor or "START")
    handler:SetAttribute("growdirection", db.growDirection or "HORIZONTAL")
    handler:SetAttribute("groupsperrow", db.raidGroupsPerRow or 8)
    handler:SetAttribute("rowcolspacing", snapInit(db.raidRowColSpacing or 30))
    handler:SetAttribute("grouprowgrowth", db.raidGroupRowGrowth or "START")



    handler:SetAttribute("anchortomain", ((db.raidGroupCenterMode or "ALL") == "MAIN") and 1 or 0)
    handler:SetAttribute("flatmodeactive", (not db.raidUseGroups) and 1 or 0)





    local displayOrder = DF:GetEffectiveRaidGroupOrder(db)
    for i = 1, 8 do
        handler:SetAttribute("displayorder" .. i, displayOrder[i] or i)
    end
    



    local positionSnippet = [[
        local handler = self
        local container = handler:GetFrameRef("container")
        if not container then return end

        -- Batch mode: skip repositioning until all group counts are synced
        local suppress = handler:GetAttribute("suppressreposition")
        if suppress and suppress == 1 then return end

        -- Flat mode: flat raid manages its own container sizing — grouped
        -- repositioning must not stomp on it
        local flatActive = handler:GetAttribute("flatmodeactive")
        if flatActive and flatActive == 1 then return end

        -- Get all group refs explicitly (no string concat in loop)
        local group1 = handler:GetFrameRef("group1")
        local group2 = handler:GetFrameRef("group2")
        local group3 = handler:GetFrameRef("group3")
        local group4 = handler:GetFrameRef("group4")
        local group5 = handler:GetFrameRef("group5")
        local group6 = handler:GetFrameRef("group6")
        local group7 = handler:GetFrameRef("group7")
        local group8 = handler:GetFrameRef("group8")
        
        -- Read layout attributes
        local frameWidth = handler:GetAttribute("framewidth") or 80
        local frameHeight = handler:GetAttribute("frameheight") or 40
        local spacing = handler:GetAttribute("spacing") or 2
        local groupSpacing = handler:GetAttribute("groupspacing") or 10
        local playerGrowFrom = handler:GetAttribute("playergrowfrom") or "START"
        local groupsGrowFrom = handler:GetAttribute("groupsgrowfrom") or "START"
        local growDirection = handler:GetAttribute("growdirection") or "HORIZONTAL"
        local groupsPerRow = handler:GetAttribute("groupsperrow") or 8
        local rowColSpacing = handler:GetAttribute("rowcolspacing") or 30
        local groupRowGrowth = handler:GetAttribute("grouprowgrowth") or "START"
        local anchorToMain = handler:GetAttribute("anchortomain") or 0

        if groupsPerRow < 1 then groupsPerRow = 1 end
        if groupsPerRow > 8 then groupsPerRow = 8 end
        
        local isHorizontal = (growDirection == "HORIZONTAL")
        
        -- Group dimensions depend on layout direction
        local groupWidth, groupHeight
        if isHorizontal then
            groupWidth = frameWidth
            groupHeight = 5 * frameHeight + 4 * spacing
        else
            groupWidth = 5 * frameWidth + 4 * spacing
            groupHeight = frameHeight
        end
        
        -- Full grid rows/cols: ceil(8 / groupsPerRow)
        local rem8 = 8 % groupsPerRow
        local fullGridRC = (8 - rem8) / groupsPerRow
        if rem8 > 0 then fullGridRC = fullGridRC + 1 end
        
        -- Container size based on full grid with row/column wrapping
        local totalWidth, totalHeight
        if isHorizontal then
            totalWidth = groupsPerRow * groupWidth + (groupsPerRow - 1) * groupSpacing
            totalHeight = fullGridRC * groupHeight + (fullGridRC - 1) * rowColSpacing
        else
            totalWidth = fullGridRC * groupWidth + (fullGridRC - 1) * rowColSpacing
            totalHeight = groupsPerRow * groupHeight + (groupsPerRow - 1) * groupSpacing
        end
        container:SetWidth(totalWidth)
        container:SetHeight(totalHeight)
        
        -- Read child counts from handler attributes
        local g1count = handler:GetAttribute("group1count") or 0
        local g2count = handler:GetAttribute("group2count") or 0
        local g3count = handler:GetAttribute("group3count") or 0
        local g4count = handler:GetAttribute("group4count") or 0
        local g5count = handler:GetAttribute("group5count") or 0
        local g6count = handler:GetAttribute("group6count") or 0
        local g7count = handler:GetAttribute("group7count") or 0
        local g8count = handler:GetAttribute("group8count") or 0
        
        -- Read custom display order (which group goes in each display position)
        local d1 = handler:GetAttribute("displayorder1") or 1
        local d2 = handler:GetAttribute("displayorder2") or 2
        local d3 = handler:GetAttribute("displayorder3") or 3
        local d4 = handler:GetAttribute("displayorder4") or 4
        local d5 = handler:GetAttribute("displayorder5") or 5
        local d6 = handler:GetAttribute("displayorder6") or 6
        local d7 = handler:GetAttribute("displayorder7") or 7
        local d8 = handler:GetAttribute("displayorder8") or 8
        
        -- Get count for each display position's group (inline lookups)
        local c1 = 0
        if d1 == 1 then c1 = g1count elseif d1 == 2 then c1 = g2count elseif d1 == 3 then c1 = g3count elseif d1 == 4 then c1 = g4count
        elseif d1 == 5 then c1 = g5count elseif d1 == 6 then c1 = g6count elseif d1 == 7 then c1 = g7count elseif d1 == 8 then c1 = g8count end
        
        local c2 = 0
        if d2 == 1 then c2 = g1count elseif d2 == 2 then c2 = g2count elseif d2 == 3 then c2 = g3count elseif d2 == 4 then c2 = g4count
        elseif d2 == 5 then c2 = g5count elseif d2 == 6 then c2 = g6count elseif d2 == 7 then c2 = g7count elseif d2 == 8 then c2 = g8count end
        
        local c3 = 0
        if d3 == 1 then c3 = g1count elseif d3 == 2 then c3 = g2count elseif d3 == 3 then c3 = g3count elseif d3 == 4 then c3 = g4count
        elseif d3 == 5 then c3 = g5count elseif d3 == 6 then c3 = g6count elseif d3 == 7 then c3 = g7count elseif d3 == 8 then c3 = g8count end
        
        local c4 = 0
        if d4 == 1 then c4 = g1count elseif d4 == 2 then c4 = g2count elseif d4 == 3 then c4 = g3count elseif d4 == 4 then c4 = g4count
        elseif d4 == 5 then c4 = g5count elseif d4 == 6 then c4 = g6count elseif d4 == 7 then c4 = g7count elseif d4 == 8 then c4 = g8count end
        
        local c5 = 0
        if d5 == 1 then c5 = g1count elseif d5 == 2 then c5 = g2count elseif d5 == 3 then c5 = g3count elseif d5 == 4 then c5 = g4count
        elseif d5 == 5 then c5 = g5count elseif d5 == 6 then c5 = g6count elseif d5 == 7 then c5 = g7count elseif d5 == 8 then c5 = g8count end
        
        local c6 = 0
        if d6 == 1 then c6 = g1count elseif d6 == 2 then c6 = g2count elseif d6 == 3 then c6 = g3count elseif d6 == 4 then c6 = g4count
        elseif d6 == 5 then c6 = g5count elseif d6 == 6 then c6 = g6count elseif d6 == 7 then c6 = g7count elseif d6 == 8 then c6 = g8count end
        
        local c7 = 0
        if d7 == 1 then c7 = g1count elseif d7 == 2 then c7 = g2count elseif d7 == 3 then c7 = g3count elseif d7 == 4 then c7 = g4count
        elseif d7 == 5 then c7 = g5count elseif d7 == 6 then c7 = g6count elseif d7 == 7 then c7 = g7count elseif d7 == 8 then c7 = g8count end
        
        local c8 = 0
        if d8 == 1 then c8 = g1count elseif d8 == 2 then c8 = g2count elseif d8 == 3 then c8 = g3count elseif d8 == 4 then c8 = g4count
        elseif d8 == 5 then c8 = g5count elseif d8 == 6 then c8 = g6count elseif d8 == 7 then c8 = g7count elseif d8 == 8 then c8 = g8count end
        
        -- Count populated groups in DISPLAY ORDER and assign slots
        -- popN = "what slot is group N in?" (0 if not populated)
        local numPopulated = 0
        local pop1, pop2, pop3, pop4, pop5, pop6, pop7, pop8 = 0, 0, 0, 0, 0, 0, 0, 0
        
        -- Check display position 1 (group d1)
        if c1 > 0 then
            numPopulated = numPopulated + 1
            if d1 == 1 then pop1 = numPopulated
            elseif d1 == 2 then pop2 = numPopulated
            elseif d1 == 3 then pop3 = numPopulated
            elseif d1 == 4 then pop4 = numPopulated
            elseif d1 == 5 then pop5 = numPopulated
            elseif d1 == 6 then pop6 = numPopulated
            elseif d1 == 7 then pop7 = numPopulated
            elseif d1 == 8 then pop8 = numPopulated
            end
        end
        
        -- Check display position 2 (group d2)
        if c2 > 0 then
            numPopulated = numPopulated + 1
            if d2 == 1 then pop1 = numPopulated
            elseif d2 == 2 then pop2 = numPopulated
            elseif d2 == 3 then pop3 = numPopulated
            elseif d2 == 4 then pop4 = numPopulated
            elseif d2 == 5 then pop5 = numPopulated
            elseif d2 == 6 then pop6 = numPopulated
            elseif d2 == 7 then pop7 = numPopulated
            elseif d2 == 8 then pop8 = numPopulated
            end
        end
        
        -- Check display position 3 (group d3)
        if c3 > 0 then
            numPopulated = numPopulated + 1
            if d3 == 1 then pop1 = numPopulated
            elseif d3 == 2 then pop2 = numPopulated
            elseif d3 == 3 then pop3 = numPopulated
            elseif d3 == 4 then pop4 = numPopulated
            elseif d3 == 5 then pop5 = numPopulated
            elseif d3 == 6 then pop6 = numPopulated
            elseif d3 == 7 then pop7 = numPopulated
            elseif d3 == 8 then pop8 = numPopulated
            end
        end
        
        -- Check display position 4 (group d4)
        if c4 > 0 then
            numPopulated = numPopulated + 1
            if d4 == 1 then pop1 = numPopulated
            elseif d4 == 2 then pop2 = numPopulated
            elseif d4 == 3 then pop3 = numPopulated
            elseif d4 == 4 then pop4 = numPopulated
            elseif d4 == 5 then pop5 = numPopulated
            elseif d4 == 6 then pop6 = numPopulated
            elseif d4 == 7 then pop7 = numPopulated
            elseif d4 == 8 then pop8 = numPopulated
            end
        end
        
        -- Check display position 5 (group d5)
        if c5 > 0 then
            numPopulated = numPopulated + 1
            if d5 == 1 then pop1 = numPopulated
            elseif d5 == 2 then pop2 = numPopulated
            elseif d5 == 3 then pop3 = numPopulated
            elseif d5 == 4 then pop4 = numPopulated
            elseif d5 == 5 then pop5 = numPopulated
            elseif d5 == 6 then pop6 = numPopulated
            elseif d5 == 7 then pop7 = numPopulated
            elseif d5 == 8 then pop8 = numPopulated
            end
        end
        
        -- Check display position 6 (group d6)
        if c6 > 0 then
            numPopulated = numPopulated + 1
            if d6 == 1 then pop1 = numPopulated
            elseif d6 == 2 then pop2 = numPopulated
            elseif d6 == 3 then pop3 = numPopulated
            elseif d6 == 4 then pop4 = numPopulated
            elseif d6 == 5 then pop5 = numPopulated
            elseif d6 == 6 then pop6 = numPopulated
            elseif d6 == 7 then pop7 = numPopulated
            elseif d6 == 8 then pop8 = numPopulated
            end
        end
        
        -- Check display position 7 (group d7)
        if c7 > 0 then
            numPopulated = numPopulated + 1
            if d7 == 1 then pop1 = numPopulated
            elseif d7 == 2 then pop2 = numPopulated
            elseif d7 == 3 then pop3 = numPopulated
            elseif d7 == 4 then pop4 = numPopulated
            elseif d7 == 5 then pop5 = numPopulated
            elseif d7 == 6 then pop6 = numPopulated
            elseif d7 == 7 then pop7 = numPopulated
            elseif d7 == 8 then pop8 = numPopulated
            end
        end
        
        -- Check display position 8 (group d8)
        if c8 > 0 then
            numPopulated = numPopulated + 1
            if d8 == 1 then pop1 = numPopulated
            elseif d8 == 2 then pop2 = numPopulated
            elseif d8 == 3 then pop3 = numPopulated
            elseif d8 == 4 then pop4 = numPopulated
            elseif d8 == 5 then pop5 = numPopulated
            elseif d8 == 6 then pop6 = numPopulated
            elseif d8 == 7 then pop7 = numPopulated
            elseif d8 == 8 then pop8 = numPopulated
            end
        end
        
        -- Populated grid dimensions for CENTER alignment
        -- popRows = ceil(numPopulated / groupsPerRow)
        local popRem = numPopulated % groupsPerRow
        local popRows = 0
        if numPopulated > 0 then
            popRows = (numPopulated - popRem) / groupsPerRow
            if popRem > 0 then popRows = popRows + 1 end
        end
        local popCols = groupsPerRow
        if numPopulated > 0 and numPopulated < groupsPerRow then popCols = numPopulated end
        if numPopulated == 0 then popCols = 0 end
        
        local populatedWidth, populatedHeight
        if isHorizontal then
            populatedWidth = popCols > 0 and (popCols * groupWidth + (popCols - 1) * groupSpacing) or 0
            populatedHeight = popRows > 0 and (popRows * groupHeight + (popRows - 1) * rowColSpacing) or 0
        else
            populatedWidth = popRows > 0 and (popRows * groupWidth + (popRows - 1) * rowColSpacing) or 0
            populatedHeight = popCols > 0 and (popCols * groupHeight + (popCols - 1) * groupSpacing) or 0
        end
        
        -- Position group 1
        if group1 then
            group1:ClearAllPoints()
            local slot = pop1
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group1:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group1:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group1:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group1:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group1:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group1:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group1:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group1:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group1:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group1:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group1:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group1:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Position group 2
        if group2 then
            group2:ClearAllPoints()
            local slot = pop2
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group2:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group2:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group2:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group2:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group2:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group2:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group2:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group2:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group2:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group2:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group2:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group2:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Position group 3
        if group3 then
            group3:ClearAllPoints()
            local slot = pop3
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group3:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group3:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group3:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group3:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group3:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group3:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group3:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group3:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group3:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group3:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group3:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group3:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Position group 4
        if group4 then
            group4:ClearAllPoints()
            local slot = pop4
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group4:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group4:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group4:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group4:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group4:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group4:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group4:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group4:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group4:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group4:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group4:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group4:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Position group 5
        if group5 then
            group5:ClearAllPoints()
            local slot = pop5
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group5:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group5:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group5:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group5:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group5:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group5:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group5:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group5:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group5:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group5:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group5:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group5:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Position group 6
        if group6 then
            group6:ClearAllPoints()
            local slot = pop6
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group6:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group6:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group6:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group6:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group6:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group6:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group6:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group6:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group6:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group6:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group6:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group6:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Position group 7
        if group7 then
            group7:ClearAllPoints()
            local slot = pop7
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group7:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group7:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group7:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group7:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group7:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group7:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group7:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group7:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group7:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group7:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group7:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group7:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Position group 8
        if group8 then
            group8:ClearAllPoints()
            local slot = pop8
            if slot > 0 then
            local slotIndex = slot - 1
            local rcIdx = (slotIndex - slotIndex % groupsPerRow) / groupsPerRow
            local posInRC = slotIndex % groupsPerRow
            local isPartialRow = popRem > 0 and rcIdx == popRows - 1
            if groupRowGrowth == "END" then
                rcIdx = (fullGridRC - 1) - rcIdx
            end

            if isHorizontal then
                local xOff = posInRC * (groupWidth + groupSpacing)
                local yOff = rcIdx * (groupHeight + rowColSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) + posInRC * (groupWidth + groupSpacing)
                    if playerGrowFrom == "END" then
                        group8:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group8:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcW = gInRC * groupWidth + (gInRC - 1) * groupSpacing
                    xOff = (totalWidth - rcW) / 2 + posInRC * (groupWidth + groupSpacing)
                    local yStart = (totalHeight - populatedHeight) / 2
                    -- ☠ CENTER CENTRES THE POPULATED BLOCK, SO THE ROW INDEX MUST BE
                    -- RELATIVE TO THAT BLOCK, NOT TO THE FULL GRID. rcIdx was already
                    -- flipped over fullGridRC above, and adding that on top of yStart
                    -- compounds: with one populated row in a two-row grid it pushed the
                    -- groups half a group plus half the wrap spacing BELOW the container.
                    -- Recover the populated-row index from the flipped one --
                    -- (popRows-1) - ((fullGridRC-1) - rcIdx) collapses to the line below.
                    -- START needs no correction: rcIdx is already the raw index there.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: FIXED slots, no populated centring. Every term
                    -- is a constant of the settings, so nothing moves with the roster; the
                    -- full-grid flip is correct here, exactly as in the START and END arms.
                    if anchorToMain == 1 then yStart = 0 rcCentered = rcIdx end
                    yOff = yStart + rcCentered * (groupHeight + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group8:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group8:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group8:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", xOff, yOff)
                    else
                        group8:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            else
                local xOff = rcIdx * (groupWidth + rowColSpacing)
                local yOff = posInRC * (groupHeight + groupSpacing)
                if slot > 0 and groupsGrowFrom == "END" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) + posInRC * (groupHeight + groupSpacing)
                    if playerGrowFrom == "END" then
                        group8:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group8:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                elseif slot > 0 and groupsGrowFrom == "CENTER" then
                    local gInRC = groupsPerRow
                    if isPartialRow then gInRC = popRem end
                    local rcH = gInRC * groupHeight + (gInRC - 1) * groupSpacing
                    yOff = (totalHeight - rcH) / 2 + posInRC * (groupHeight + groupSpacing)
                    local xStart = (totalWidth - populatedWidth) / 2
                    -- Same correction as the horizontal arm above: the wrap axis is X in
                    -- VERTICAL growth, so a centred block gets the same compounding.
                    local rcCentered = rcIdx
                    if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
                    -- Anchor To Main Group: fixed slots, as in the horizontal arm above.
                    if anchorToMain == 1 then xStart = 0 rcCentered = rcIdx end
                    xOff = xStart + rcCentered * (groupWidth + rowColSpacing)
                    if playerGrowFrom == "END" then
                        group8:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group8:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                else
                    if playerGrowFrom == "END" then
                        group8:SetPoint("TOPRIGHT", container, "TOPRIGHT", -xOff, -yOff)
                    else
                        group8:SetPoint("TOPLEFT", container, "TOPLEFT", xOff, -yOff)
                    end
                end
            end
            end -- slot > 0
        end

        -- Debug info
        handler:SetAttribute("debugpopulated", numPopulated)
        handler:SetAttribute("debugdirection", growDirection)
        handler:SetAttribute("debugplayergrow", playerGrowFrom)
        handler:SetAttribute("debuggroupsgrow", groupsGrowFrom)
        handler:SetAttribute("debuggroupsperrow", groupsPerRow)
        handler:SetAttribute("debugpoprows", popRows)
    ]]
    

    SecureHandlerWrapScript(handler, "OnAttributeChanged", handler, [[
        if name == "triggerposition" then
            ]] .. positionSnippet .. [[
        end
    ]])
    

    for i = 1, 8 do
        local groupHeader = DF.raidSeparatedHeaders[i]
        if groupHeader then
            SecureHandlerSetFrameRef(groupHeader, "positionHandler", handler)
            groupHeader:SetAttribute("groupIndex", i)
            


            SecureHandlerWrapScript(groupHeader, "OnAttributeChanged", groupHeader, [[
                if name and name:match("^child%d+$") then
                    local posHandler = self:GetFrameRef("positionHandler")
                    local groupIndex = self:GetAttribute("groupIndex")
                    if not posHandler or not groupIndex then return end

                    -- Count our own children using frameref-child prefix
                    local count = 0
                    local c1 = self:GetAttribute("frameref-child1")
                    local c2 = self:GetAttribute("frameref-child2")
                    local c3 = self:GetAttribute("frameref-child3")
                    local c4 = self:GetAttribute("frameref-child4")
                    local c5 = self:GetAttribute("frameref-child5")
                    if c1 and c1:IsShown() then count = count + 1 end
                    if c2 and c2:IsShown() then count = count + 1 end
                    if c3 and c3:IsShown() then count = count + 1 end
                    if c4 and c4:IsShown() then count = count + 1 end
                    if c5 and c5:IsShown() then count = count + 1 end

                    -- Report our count (always update, even when suppressed)
                    if groupIndex == 1 then posHandler:SetAttribute("group1count", count)
                    elseif groupIndex == 2 then posHandler:SetAttribute("group2count", count)
                    elseif groupIndex == 3 then posHandler:SetAttribute("group3count", count)
                    elseif groupIndex == 4 then posHandler:SetAttribute("group4count", count)
                    elseif groupIndex == 5 then posHandler:SetAttribute("group5count", count)
                    elseif groupIndex == 6 then posHandler:SetAttribute("group6count", count)
                    elseif groupIndex == 7 then posHandler:SetAttribute("group7count", count)
                    elseif groupIndex == 8 then posHandler:SetAttribute("group8count", count)
                    end

                    -- Trigger reposition (skip if batching — caller will trigger once at end)
                    local suppress = posHandler:GetAttribute("suppressreposition")
                    if not suppress or suppress ~= 1 then
                        local v = posHandler:GetAttribute("triggerposition") or 0
                        posHandler:SetAttribute("triggerposition", v + 1)
                    end
                end
            ]])
            

            local count = 0
            for j = 1, 5 do
                local child = groupHeader:GetAttribute("child" .. j)
                if child and child:IsShown() then
                    count = count + 1
                end
            end
            handler:SetAttribute("group" .. i .. "count", count)
            
            DF:Debug("HEADERS", "Group %s initial count: %s", i, count)
        end
    end
    




    


    if db.raidPlayerGroupFirst then
        DF.cachedPlayerGroup = DF:GetPlayerRaidGroup()
    end

    DF:UpdateRaidGroupOrderAttributes()
    
    DF:TriggerRaidPosition()
    DF:HookRaidChildrenForRepositioning()
    
    headerDebug("Created secure raid position handler")
end


function DF:HookRaidChildrenForRepositioning()
    if InCombatLockdown() then return end
    if not DF.raidSeparatedHeaders then return end
    if not DF.raidPositionHandler then return end
    
    DF.hookedRaidChildren = DF.hookedRaidChildren or {}
    
    for groupIndex = 1, 8 do
        local groupHeader = DF.raidSeparatedHeaders[groupIndex]
        if groupHeader then
            for j = 1, 5 do
                local child = groupHeader:GetAttribute("child" .. j)
                if child and not DF.hookedRaidChildren[child] then
                    DF.hookedRaidChildren[child] = true
                    

                    SecureHandlerSetFrameRef(child, "positionHandler", DF.raidPositionHandler)
                    SecureHandlerSetFrameRef(child, "parentGroup", groupHeader)
                    child:SetAttribute("parentGroupIndex", groupIndex)
                    

                    SecureHandlerWrapScript(child, "OnShow", child, [[
                        local posHandler = self:GetFrameRef("positionHandler")
                        local parentGroup = self:GetFrameRef("parentGroup")
                        local groupIndex = self:GetAttribute("parentGroupIndex")
                        if not posHandler or not parentGroup or not groupIndex then return end

                        -- Count parent's children using frameref-child prefix
                        local count = 0
                        local c1 = parentGroup:GetAttribute("frameref-child1")
                        local c2 = parentGroup:GetAttribute("frameref-child2")
                        local c3 = parentGroup:GetAttribute("frameref-child3")
                        local c4 = parentGroup:GetAttribute("frameref-child4")
                        local c5 = parentGroup:GetAttribute("frameref-child5")
                        if c1 and c1:IsShown() then count = count + 1 end
                        if c2 and c2:IsShown() then count = count + 1 end
                        if c3 and c3:IsShown() then count = count + 1 end
                        if c4 and c4:IsShown() then count = count + 1 end
                        if c5 and c5:IsShown() then count = count + 1 end

                        -- Set count based on index (always update, even when suppressed)
                        if groupIndex == 1 then posHandler:SetAttribute("group1count", count)
                        elseif groupIndex == 2 then posHandler:SetAttribute("group2count", count)
                        elseif groupIndex == 3 then posHandler:SetAttribute("group3count", count)
                        elseif groupIndex == 4 then posHandler:SetAttribute("group4count", count)
                        elseif groupIndex == 5 then posHandler:SetAttribute("group5count", count)
                        elseif groupIndex == 6 then posHandler:SetAttribute("group6count", count)
                        elseif groupIndex == 7 then posHandler:SetAttribute("group7count", count)
                        elseif groupIndex == 8 then posHandler:SetAttribute("group8count", count)
                        end

                        -- Trigger reposition (skip if batching — caller will trigger once at end)
                        local suppress = posHandler:GetAttribute("suppressreposition")
                        if not suppress or suppress ~= 1 then
                            local v = posHandler:GetAttribute("triggerposition") or 0
                            posHandler:SetAttribute("triggerposition", v + 1)
                        end
                    ]])
                    

                    SecureHandlerWrapScript(child, "OnHide", child, [[
                        local posHandler = self:GetFrameRef("positionHandler")
                        local parentGroup = self:GetFrameRef("parentGroup")
                        local groupIndex = self:GetAttribute("parentGroupIndex")
                        if not posHandler or not parentGroup or not groupIndex then return end

                        -- Count parent's children, excluding self since we're hiding
                        local count = 0
                        local c1 = parentGroup:GetAttribute("frameref-child1")
                        local c2 = parentGroup:GetAttribute("frameref-child2")
                        local c3 = parentGroup:GetAttribute("frameref-child3")
                        local c4 = parentGroup:GetAttribute("frameref-child4")
                        local c5 = parentGroup:GetAttribute("frameref-child5")
                        if c1 and c1:IsShown() and c1 ~= self then count = count + 1 end
                        if c2 and c2:IsShown() and c2 ~= self then count = count + 1 end
                        if c3 and c3:IsShown() and c3 ~= self then count = count + 1 end
                        if c4 and c4:IsShown() and c4 ~= self then count = count + 1 end
                        if c5 and c5:IsShown() and c5 ~= self then count = count + 1 end

                        -- Set count based on index (always update, even when suppressed)
                        if groupIndex == 1 then posHandler:SetAttribute("group1count", count)
                        elseif groupIndex == 2 then posHandler:SetAttribute("group2count", count)
                        elseif groupIndex == 3 then posHandler:SetAttribute("group3count", count)
                        elseif groupIndex == 4 then posHandler:SetAttribute("group4count", count)
                        elseif groupIndex == 5 then posHandler:SetAttribute("group5count", count)
                        elseif groupIndex == 6 then posHandler:SetAttribute("group6count", count)
                        elseif groupIndex == 7 then posHandler:SetAttribute("group7count", count)
                        elseif groupIndex == 8 then posHandler:SetAttribute("group8count", count)
                        end

                        -- Trigger reposition (skip if batching — caller will trigger once at end)
                        local suppress = posHandler:GetAttribute("suppressreposition")
                        if not suppress or suppress ~= 1 then
                            local v = posHandler:GetAttribute("triggerposition") or 0
                            posHandler:SetAttribute("triggerposition", v + 1)
                        end
                    ]])
                    
                    DF:Debug("HEADERS", "Hooked child %s of group %s", j, groupIndex)
                end
            end
        end
    end
end






local lastLayoutHorizontal = nil
local lastLayoutSpacing = nil

function DF:UpdateRaidHeaderLayoutAttributes()
    if InCombatLockdown() then return end
    if not DF.raidSeparatedHeaders then return end

    local db = DF:GetRaidDB()
    local horizontal = (db.growDirection == "HORIZONTAL")



    local spacing = db.frameSpacing or 2
    if db.pixelPerfect and DF.PixelPerfect then spacing = DF:PixelPerfect(spacing) end


    if horizontal == lastLayoutHorizontal and spacing == lastLayoutSpacing then
        DF:Debug("ROSTER", "UpdateRaidHeaderLayoutAttributes: no change, skipping")
        return
    end

    if DF:DebugActive("ROSTER") then
        DF:Debug("ROSTER", "UpdateRaidHeaderLayoutAttributes: layout changed (horizontal=%s->%s, spacing=%s->%s)",
            tostring(lastLayoutHorizontal), tostring(horizontal),
            tostring(lastLayoutSpacing), tostring(spacing))
    end
    lastLayoutHorizontal = horizontal
    lastLayoutSpacing = spacing

    for group = 1, 8 do
        local header = DF.raidSeparatedHeaders[group]
        if header then


            for i = 1, 5 do
                local child = header:GetAttribute("child" .. i)
                if child then
                    child:ClearAllPoints()
                end
            end



            if horizontal then

                header:SetAttribute("point", "TOP")
                header:SetAttribute("columnAnchorPoint", "LEFT")
                header:SetAttribute("xOffset", 0)
                header:SetAttribute("yOffset", -spacing)
            else

                header:SetAttribute("point", "LEFT")
                header:SetAttribute("columnAnchorPoint", "TOP")
                header:SetAttribute("xOffset", spacing)
                header:SetAttribute("yOffset", 0)
            end
        end
    end

    if DF:DebugActive("HEADERS") then
        DF:Debug("HEADERS", "Updated header layout attributes: horizontal=%s", tostring(horizontal))
    end
end


function DF:UpdateRaidPositionAttributes()
    if not DF.raidPositionHandler then


        DF:Debug("HEADERS", "UpdateRaidPositionAttributes: no raid position handler (raid frames disabled?)")
        return
    end
    
    local db = DF:GetRaidDB()
    local handler = DF.raidPositionHandler
    

    DF:UpdateRaidHeaderLayoutAttributes()
    



















    local function snap(value)
        if db.pixelPerfect and DF.PixelPerfect then
            return DF:PixelPerfect(value)
        end
        return value
    end


    if not InCombatLockdown() then
        handler:SetAttribute("framewidth", snap(db.frameWidth or 80))
        handler:SetAttribute("frameheight", snap(db.frameHeight or 40))
        handler:SetAttribute("spacing", snap(db.frameSpacing or 2))
        handler:SetAttribute("groupspacing", snap(db.raidGroupSpacing or 10))
        handler:SetAttribute("playergrowfrom", db.raidPlayerAnchor or "START")
        handler:SetAttribute("groupsgrowfrom", db.raidGroupAnchor or "START")
        handler:SetAttribute("growdirection", db.growDirection or "HORIZONTAL")
        handler:SetAttribute("groupsperrow", db.raidGroupsPerRow or 8)
        handler:SetAttribute("rowcolspacing", snap(db.raidRowColSpacing or 30))
        handler:SetAttribute("grouprowgrowth", db.raidGroupRowGrowth or "START")
        handler:SetAttribute("anchortomain", ((db.raidGroupCenterMode or "ALL") == "MAIN") and 1 or 0)


        DF:UpdateRaidGroupOrderAttributes()
    end
    

    DF:TriggerRaidPosition()
    
    headerDebug("UpdateRaidPositionAttributes triggered secure positioning")
end


function DF:TriggerRaidPosition()

    if InCombatLockdown() then
        DF:Debug("POSITION", "TriggerRaidPosition: deferred (combat)")
        DF.pendingRaidPositionTrigger = true
        return
    end




    local raidDb = DF:GetRaidDB()
    if raidDb and not raidDb.raidUseGroups then
        DF:Debug("POSITION", "TriggerRaidPosition: skipped (flat mode active)")
        return
    end

    if DF.raidPositionHandler then
        local v = DF.raidPositionHandler:GetAttribute("triggerposition") or 0
        DF:Debug("POSITION", "TriggerRaidPosition: firing (counter=%d)", v + 1)
        DF.raidPositionHandler:SetAttribute("triggerposition", v + 1)
        
        if DF:DebugActive("HEADERS") then

            C_Timer.After(0.01, function()
                local numPop = DF.raidPositionHandler:GetAttribute("debugpopulated") or "nil"
                local dir = DF.raidPositionHandler:GetAttribute("debugdirection") or "nil"
                local playerGrow = DF.raidPositionHandler:GetAttribute("debugplayergrow") or "nil"
                local groupsGrow = DF.raidPositionHandler:GetAttribute("debuggroupsgrow") or "nil"
                local gpr = DF.raidPositionHandler:GetAttribute("debuggroupsperrow") or "nil"
                local prows = DF.raidPositionHandler:GetAttribute("debugpoprows") or "nil"
                DF:Debug("HEADERS", "Secure: pop=%s dir=%s playerGrow=%s groupsGrow=%s gpr=%s popRows=%s", tostring(numPop), tostring(dir), tostring(playerGrow), tostring(groupsGrow), tostring(gpr), tostring(prows))
            end)
        end
    end
end


DF.cachedPlayerGroup = nil

function DF:UpdatePlayerGroupTracking()
    if InCombatLockdown() then
        DF.pendingPlayerGroupUpdate = true
        return
    end
    
    local oldGroup = DF.cachedPlayerGroup
    DF.cachedPlayerGroup = DF:GetPlayerRaidGroup()
    
    if DF:DebugActive("HEADERS") then
        DF:Debug("HEADERS", "Player group tracking: %s -> %s", tostring(oldGroup), tostring(DF.cachedPlayerGroup))
    end
    

    if oldGroup ~= DF.cachedPlayerGroup and DF.raidPositionHandler then
        DF:UpdateRaidGroupOrderAttributes()
    end
end






function DF:UpdateRaidGroupOrderAttributes()
    if InCombatLockdown() then
        DF.pendingGroupOrderUpdate = true
        return
    end
    
    if not DF.raidPositionHandler then return end
    
    local handler = DF.raidPositionHandler
    local effectiveOrder = DF:GetEffectiveRaidGroupOrder()



    for displayPos = 1, 8 do
        local groupNum = effectiveOrder[displayPos]
        if not groupNum then
            DF:DebugWarn("ROSTER", "UpdateRaidGroupOrderAttributes: effectiveOrder[%d] is nil, falling back", displayPos)
            groupNum = displayPos
        end
        handler:SetAttribute("displayorder" .. displayPos, groupNum)
    end
    


    for displayPos, groupNum in ipairs(effectiveOrder) do
        handler:SetAttribute("groupdisplaypos" .. groupNum, displayPos)
    end
    




    if DF:DebugActive("ROSTER") then
        local orderStr = table.concat(effectiveOrder, ",")
        DF:Debug("ROSTER", "UpdateRaidGroupOrderAttributes: group display order: %s", orderStr)
    end
end







local raidRosterCache = {}
local raidRosterCacheValid = false

local function CacheRaidRosterInfo()
    wipe(raidRosterCache)
    local numMembers = GetNumGroupMembers()
    local playerName = UnitName("player")
    
    for i = 1, numMembers do
        local name, rank, subgroup, level, classLoc, class, zone, online, isDead, role, isML, combatRole = GetRaidRosterInfo(i)
        if name then
            raidRosterCache[i] = {
                name = name,
                rank = rank,
                subgroup = subgroup,
                level = level,
                classLoc = classLoc,
                class = class,
                zone = zone,
                online = online,
                isDead = isDead,
                role = role,
                isML = isML,
                combatRole = combatRole,
                isPlayer = (name == playerName),
                raidIndex = i
            }
        end
    end
    raidRosterCacheValid = true
end

local function ClearRaidRosterCache()
    wipe(raidRosterCache)
    raidRosterCacheValid = false
end


function DF:ApplyRaidGroupSorting()
    if InCombatLockdown() then return end
    if not DF.raidSeparatedHeaders then return end


    local db = DF:GetRaidDB()
    if not db.raidUseGroups then return end

    if DF:DebugActive("RAIDPOS") then
        DF:Debug("RAIDPOS", "ApplyRaidGroupSorting ENTRY: members=%d anchor=(%.1f,%.1f)",
            GetNumGroupMembers(), db.raidAnchorX or 0, db.raidAnchorY or 0)
    end


    if DF:IsFrameSortActive() then return end





    DF:Debug("ROSTER", "ApplyRaidGroupSorting: suppressing reposition, configuring 8 groups")
    if DF.raidPositionHandler then
        DF.raidPositionHandler:SetAttribute("suppressreposition", 1)
    end


    CacheRaidRosterInfo()
    
    local selfPosition = db.sortSelfPosition or "FIRST"
    local sortEnabled = db.sortEnabled
    local separateMeleeRanged = db.sortSeparateMeleeRanged
    local sortByClass = db.sortByClass
    local sortAlphabetical = db.sortAlphabetical
    

    local playerGroup = DF:GetPlayerRaidGroup()
    

    local previousGroup = DF.lastPlayerRaidGroup
    local groupChanged = previousGroup and playerGroup and previousGroup ~= playerGroup
    DF.lastPlayerRaidGroup = playerGroup
    
    if groupChanged and DF:DebugActive("HEADERS") then
        headerDebug("Player changed groups:", previousGroup, "->", playerGroup)
    end
    




    local needsAdvancedSorting = separateMeleeRanged or sortByClass or sortAlphabetical
    local playerNeedsNameList = (selfPosition ~= "SORTED")





    local hasHidden = DF.GetPinnedHiddenNames and DF:GetPinnedHiddenNames() ~= nil

    if DF:DebugActive("HEADERS") then
        headerDebug("ApplyRaidGroupSorting:")
        headerDebug("  playerGroup=", playerGroup, "selfPosition=", selfPosition)
        DF:Debug("HEADERS", "  sortEnabled= %s separateMeleeRanged= %s sortByClass= %s", tostring(sortEnabled), tostring(separateMeleeRanged), tostring(sortByClass))
        DF:Debug("HEADERS", "  needsAdvancedSorting= %s playerNeedsNameList= %s", tostring(needsAdvancedSorting), tostring(playerNeedsNameList))
    end
    

    if DF.raidPlayerHeader then
        DF.raidPlayerHeader:Hide()
    end
    

    local roleOrder = db.sortRoleOrder or {"TANK", "HEALER", "MELEE", "RANGED"}
    local groupingOrder = {}
    for _, role in ipairs(roleOrder) do
        if role == "MELEE" or role == "RANGED" then
            if not tContains(groupingOrder, "DAMAGER") then
                table.insert(groupingOrder, "DAMAGER")
            end
        else
            table.insert(groupingOrder, role)
        end
    end
    local roleOrderString = table.concat(groupingOrder, ",")
    



    DF._lastGroupSortKey = DF._lastGroupSortKey or {}




    local prevSortKeys = {}
    for gi = 1, 8 do prevSortKeys[gi] = DF._lastGroupSortKey[gi] end
    local layoutSig = table.concat({
        db.frameWidth or 80, db.frameHeight or 40, db.frameSpacing or 2,
        db.raidRowColSpacing or 30, db.raidGroupsPerRow or 8,
        db.growDirection or "HORIZONTAL", db.raidGroupAnchor or "START",
        db.raidAnchorX or 0, db.raidAnchorY or 0, db.frameScale or 1,
    }, ":")


    for i = 1, 8 do
        local header = DF.raidSeparatedHeaders[i]
        if header then

            local showGroup = db.raidGroupVisible and db.raidGroupVisible[i]
            if showGroup == nil then showGroup = true end

            if not showGroup then











                SetHeaderAttribute(header, "showRaid", false)
                SetHeaderAttribute(header, "showParty", false)
                SetHeaderAttribute(header, "showPlayer", false)
                SetHeaderAttribute(header, "nameList", "")
                SetHeaderAttribute(header, "sortMethod", "NAMELIST")
                SetHeaderAttribute(header, "groupFilter", nil)
                SetHeaderAttribute(header, "groupBy", nil)
                SetHeaderAttribute(header, "groupingOrder", nil)
                SetHeaderAttribute(header, "roleFilter", nil)
                SetHeaderAttribute(header, "strictFiltering", nil)

                if header:IsShown() then header:Hide() end
                if DF.raidPositionHandler then
                    DF.raidPositionHandler:SetAttribute("group" .. i .. "count", 0)
                end
                DF:SetHeaderChildrenEventsEnabled(header, false)


                DF._lastGroupSortKey[i] = "HIDDEN"

                DF:Debug("ROSTER", "  Group %d: hidden (user setting, attrs cleared)", i)
            else

                SetHeaderAttribute(header, "showPlayer", true)
                SetHeaderAttribute(header, "showRaid", true)
                SetHeaderAttribute(header, "showParty", false)







                local sortKey



                if not sortEnabled and not hasHidden then
                    sortKey = "INDEX:" .. i



                    SetHeaderAttribute(header, "nameList", nil)
                    SetHeaderAttribute(header, "groupBy", nil)
                    SetHeaderAttribute(header, "groupingOrder", nil)
                    SetHeaderAttribute(header, "roleFilter", nil)
                    SetHeaderAttribute(header, "strictFiltering", nil)
                    SetHeaderAttribute(header, "groupFilter", tostring(i))
                    SetHeaderAttribute(header, "sortMethod", "INDEX")

                    headerDebug("  Group", i, ": sorting DISABLED, using INDEX")
                else




                    local isPlayerGroup = (i == playerGroup)
                    local useNameList = needsAdvancedSorting or (isPlayerGroup and playerNeedsNameList) or hasHidden

                    if useNameList then



                        local groupSelfPosition = isPlayerGroup and selfPosition or "SORTED"
                        local nameList = DF:BuildRaidGroupNameList(i, groupSelfPosition)
                        sortKey = "NL:" .. (nameList or "")


                        SetHeaderAttribute(header, "groupBy", nil)
                        SetHeaderAttribute(header, "groupingOrder", nil)
                        SetHeaderAttribute(header, "groupFilter", nil)
                        SetHeaderAttribute(header, "roleFilter", nil)
                        SetHeaderAttribute(header, "strictFiltering", nil)

                        SetHeaderAttribute(header, "nameList", nameList)
                        SetHeaderAttribute(header, "sortMethod", "NAMELIST")

                        if DF:DebugActive("HEADERS") then
                            local tag = isPlayerGroup and "(player)" or ""
                            headerDebug("  Group", i, tag, ": nameList mode -", nameList)
                        end
                    else
                        sortKey = "ROLE:" .. i .. ":" .. roleOrderString


                        SetHeaderAttribute(header, "nameList", nil)
                        SetHeaderAttribute(header, "groupFilter", tostring(i))
                        SetHeaderAttribute(header, "groupingOrder", roleOrderString)
                        SetHeaderAttribute(header, "groupBy", "ASSIGNEDROLE")
                        SetHeaderAttribute(header, "sortMethod", "NAME")

                        headerDebug("  Group", i, ": native role sorting, groupFilter=", i)
                    end
                end





                local sortChanged = (sortKey ~= DF._lastGroupSortKey[i])
                DF._lastGroupSortKey[i] = sortKey

                if not sortChanged and header:IsShown() then

                    DF:Debug("ROSTER", "  Group %d: sort unchanged, skipping Hide/Show", i)
                else

                    header:Hide()
                    header:Show()
                    DF:SetHeaderChildrenEventsEnabled(header, true)
                    local childCountAfter = 0
                    for ci = 1, 5 do
                        local ch = header:GetAttribute("child" .. ci)
                        if ch and ch:IsShown() then childCountAfter = childCountAfter + 1 end
                    end
                    if DF:DebugActive("ROSTER") then
                        DF:Debug("ROSTER", "  Group %d: Hide/Show (sortChanged=%s), children -> %d", i, tostring(sortChanged), childCountAfter)
                    end
                end
            end
        end
    end
    







    do
        DF._lastGroupCount = DF._lastGroupCount or {}
        local counts, countChanged = {}, false
        for gi = 1, 8 do
            local header = DF.raidSeparatedHeaders[gi]
            local count = 0
            if header then
                for ci = 1, 5 do
                    local ch = header:GetAttribute("child" .. ci)
                    if ch and ch:IsShown() then count = count + 1 end
                end
            end
            counts[gi] = count
            if DF._lastGroupCount[gi] ~= count then countChanged = true end
        end

        local sortChangedAny = false
        for gi = 1, 8 do
            if DF._lastGroupSortKey[gi] ~= prevSortKeys[gi] then
                sortChangedAny = true
                break
            end
        end














        local headerUnanchored = false
        for gi = 1, 8 do
            local gh = DF.raidSeparatedHeaders[gi]
            if gh and counts[gi] > 0 and gh:IsShown() and not gh:GetLeft() then
                headerUnanchored = true
                break
            end
        end

        local changed = sortChangedAny or countChanged or headerUnanchored
            or (DF._lastRaidLayoutSig ~= layoutSig)
            or (not DF._raidSortApplied)

        if not changed then
            if DF.raidPositionHandler then
                DF.raidPositionHandler:SetAttribute("suppressreposition", 0)
            end
            DF:Debug("ROSTER", "ApplyRaidGroupSorting: no positional change, skipping reposition")
            return
        end

        for gi = 1, 8 do DF._lastGroupCount[gi] = counts[gi] end
        DF._lastRaidLayoutSig = layoutSig
        DF._raidSortApplied = true
    end














    lastLayoutHorizontal = nil
    lastLayoutSpacing = nil
    DF:UpdateRaidPositionAttributes()


    DF:Debug("ROSTER", "ApplyRaidGroupSorting: unsuppressing, triggering authoritative reposition")
    if DF.raidPositionHandler then
        DF.raidPositionHandler:SetAttribute("suppressreposition", 0)
    end






    if DF.raidPositionHandler then
        for i = 1, 8 do
            local header = DF.raidSeparatedHeaders[i]
            if header then
                local count = 0
                for ci = 1, 5 do
                    local ch = header:GetAttribute("child" .. ci)
                    if ch and ch:IsShown() then count = count + 1 end
                end
                DF.raidPositionHandler:SetAttribute("group" .. i .. "count", count)
            end
        end
    end

    DF:TriggerRaidPosition()




    C_Timer.After(0.05, function()
        if not InCombatLockdown() then
            DF:TriggerRaidPosition()
        end
    end)



    C_Timer.After(0.1, function()
        if not InCombatLockdown() and DF.UpdateRaidContainerPosition then
            DF:Debug("ROSTER", "ApplyRaidGroupSorting: re-anchoring raidContainer after resize")
            DF:UpdateRaidContainerPosition()
        end
    end)


    if DF.raidSeparatedHeaders then
        for i = 1, 8 do
            local h = DF.raidSeparatedHeaders[i]
            if h and h:IsShown() then
                local point, relativeTo, relativePoint, x, y = h:GetPoint(1)
                local childCount = 0
                for ci = 1, 5 do
                    local ch = h:GetAttribute("child" .. ci)
                    if ch and ch:IsShown() then childCount = childCount + 1 end
                end
                DF:Debug("ROSTER", "  Final G%d: %d children, pos=(%s, %.0f, %.0f)",
                    i, childCount, point or "nil", x or 0, y or 0)
            end
        end
    end
    

    ClearRaidRosterCache()
    



    headerDebug("Raid group sorting applied")


end



function DF:FullFrameRefresh(frame)
    DF:RosterDebugCount("FullFrameRefresh")
    if not frame or not frame.unit then return end
    frame._dfFullRefreshAt, frame._dfFullRefreshUnit = debugprofilestop(), frame.unit
    


    frame.dfCurrentBgTexture = nil
    frame.dfAggroActive = nil
    frame.dfAggroColor = nil
    


    if DF.UpdateUnitFrame then DF:UpdateUnitFrame(frame, "FullFrameRefresh") end





    if frame.border and frame.border.SetBorderColor and DF.GetFrameBorderColor then
        frame.border:SetBorderColor(DF:GetFrameBorderColor(frame, DF:GetFrameDB(frame)))
    end


    if DF.UpdateAuras then DF:UpdateAuras(frame) end





    if DF.UpdateDefensiveBar then DF:UpdateDefensiveBar(frame) end


    if DF.UpdateRoleIcon then DF:UpdateRoleIcon(frame, "FullFrameRefresh") end
    if DF.UpdateLeaderIcon then DF:UpdateLeaderIcon(frame) end
    if DF.UpdateRaidTargetIcon then DF:UpdateRaidTargetIcon(frame) end
    if DF.UpdateReadyCheckIcon then DF:UpdateReadyCheckIcon(frame) end
    if DF.UpdatePingIcon then DF:UpdatePingIcon(frame) end
    if DF.UpdateCenterStatusIcon then DF:UpdateCenterStatusIcon(frame) end
    

    if DF.UpdateMissingBuffIcon then DF:UpdateMissingBuffIcon(frame) end
    







    if DF.UpdateDispelOverlay then pcall(DF.UpdateDispelOverlay, DF, frame) end


    if DF.UpdateHighlights then DF:UpdateHighlights(frame) end
    

    if DF.UpdateAllStatusIcons then DF:UpdateAllStatusIcons(frame) end
    



    if DF.ApplyResourceBarLayout then DF:ApplyResourceBarLayout(frame) end
    if DF.UpdateResourceBar then DF:UpdateResourceBar(frame) end
    if DF.UpdateAbsorb then DF:UpdateAbsorb(frame) end
    if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(frame) end
    if DF.UpdateHealPrediction then DF:UpdateHealPrediction(frame) end
end



function DF:RefreshLiveFrames()

    if DF.testMode or DF.raidTestMode then
        return
    end
    

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(function(frame)
            if frame and frame.unit then
                DF:FullFrameRefresh(frame)
            end
        end)
    end
    

    if DF.IterateArenaFrames then
        DF:IterateArenaFrames(function(frame)
            if frame and frame.unit then
                DF:FullFrameRefresh(frame)
            end
        end)
    end
    

    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(function(frame)
            if frame and frame.unit then
                DF:FullFrameRefresh(frame)
            end
        end)
    end





    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(function(frame)
            if frame and frame.unit then
                DF:FullFrameRefresh(frame)
            end
        end)
    end
end





function DF:RefreshAllVisibleFrames_Now()
    if DF.testMode or DF.raidTestMode then

        if DF.RefreshTestFrames then
            DF:RefreshTestFrames()
        end
    else

        DF:RefreshLiveFrames()
    end
end


















function DF:BuildRaidGroupNameList(groupIndex, selfPosition)

    if raidRosterCacheValid then
        local members = {}
        local playerInGroup = false
        
        for _, info in pairs(raidRosterCache) do
            if info.subgroup == groupIndex then
                if info.isPlayer then
                    playerInGroup = true
                end
                table.insert(members, {
                    unit = info.isPlayer and "player" or ("raid" .. info.raidIndex),
                    name = info.name,
                    isPlayer = info.isPlayer
                })
            end
        end
        
        return DF:BuildSortedNameList(members, DF:GetRaidDB(), selfPosition, playerInGroup)
    end
    

    local members = {}
    local playerName = UnitName("player")
    local playerInGroup = false
    
    for i = 1, GetNumGroupMembers() do
        local name, _, subgroup, _, _, class, _, _, _, _, _, role = GetRaidRosterInfo(i)
        if subgroup == groupIndex and name then

            local namePart = name:match("([^%-]+)") or name
            local isPlayer = (namePart == playerName)
            if isPlayer then
                playerInGroup = true
            end
            table.insert(members, {
                unit = isPlayer and "player" or ("raid" .. i),

                name = isPlayer and playerName or name,
                isPlayer = isPlayer
            })
        end
    end
    

    return DF:BuildSortedNameList(members, DF:GetRaidDB(), selfPosition, playerInGroup)
end








function DF:GetPartyHeaderName(unit)
    local name, second = UnitName(unit)
    if issecretvalue(name) or issecretvalue(second) or not name or name == UNKNOWNOBJECT then
        return nil
    end
    if second and second ~= "" then
        return name .. "-" .. second
    end
    return name
end


function DF:BuildPartyNameList(selfPosition)

    local members = {}



    local complete = true

    local playerName = DF:GetPartyHeaderName("player")
    if playerName then
        table.insert(members, {
            unit = "player",
            name = playerName,
            isPlayer = true
        })
    else
        complete = false
    end

    for i = 1, 4 do
        local unit = "party" .. i
        if UnitExists(unit) then
            local fullName = DF:GetPartyHeaderName(unit)
            if fullName then
                table.insert(members, {
                    unit = unit,
                    name = fullName,
                    isPlayer = false
                })
            else
                complete = false
            end
        end
    end


    return DF:BuildSortedNameList(members, DF:GetDB(), selfPosition, true), complete
end










function DF:BuildSortedNameList(members, db, selfPosition, includesPlayer)





    local hidden = DF.GetPinnedHiddenNames and DF:GetPinnedHiddenNames()
    if hidden then
        local kept = {}
        for _, m in ipairs(members) do
            local hide
            if m.isPlayer then
                hide = hidden.__hidePlayer
            else
                hide = hidden[m.name]
            end
            if not hide then
                kept[#kept + 1] = m
            end
        end
        members = kept
    end










    if not db.sortEnabled then
        local ordered = {}
        for _, m in ipairs(members) do ordered[#ordered + 1] = m end
        local function UnitIndex(m)
            if m.isPlayer then return 0 end
            return tonumber(string.match(m.unit or "", "%d+")) or 50
        end
        table.sort(ordered, function(a, b)
            local ia, ib = UnitIndex(a), UnitIndex(b)
            if ia ~= ib then return ia < ib end
            return (a.name or "") < (b.name or "")
        end)
        local idxNames = {}
        for _, m in ipairs(ordered) do idxNames[#idxNames + 1] = m.name end
        local idxResult = ProcessNameList(table.concat(idxNames, ","), STRIP_REALMS_FROM_NAMELIST)
        headerDebug("  Sorting OFF + hide active: preserving index order:", idxResult)
        return idxResult
    end

    local roleOrder = db.sortRoleOrder or {"TANK", "HEALER", "MELEE", "RANGED"}
    local separateMeleeRanged = db.sortSeparateMeleeRanged
    local sortByClass = db.sortByClass
    local sortAlphabetical = db.sortAlphabetical
    
    if DF:DebugActive("HEADERS") then
        headerDebug("=== BuildSortedNameList ===")
        headerDebug("  selfPosition:", selfPosition, "members:", #members)
        DF:Debug("HEADERS", "  separateMeleeRanged: %s", tostring(separateMeleeRanged))
        DF:Debug("HEADERS", "  sortByClass: %s", tostring(sortByClass))
        DF:Debug("HEADERS", "  sortAlphabetical: %s", tostring(sortAlphabetical))
        if DF:DebugActive("HEADERS") then
            headerDebug("  roleOrder:", table.concat(roleOrder, ", "))
        end
    end
    

    local rolePriority = {}
    for i, role in ipairs(roleOrder) do
        if role == "MELEE" or role == "RANGED" then
            if separateMeleeRanged then
                rolePriority[role] = i
            else
                if not rolePriority["DAMAGER"] then
                    rolePriority["DAMAGER"] = i
                end
            end
        else
            rolePriority[role] = i
        end
    end

    rolePriority["TANK"] = rolePriority["TANK"] or 1
    rolePriority["HEALER"] = rolePriority["HEALER"] or 2
    if separateMeleeRanged then
        rolePriority["MELEE"] = rolePriority["MELEE"] or 3
        rolePriority["RANGED"] = rolePriority["RANGED"] or 4
    else
        rolePriority["DAMAGER"] = rolePriority["DAMAGER"] or 3
    end
    rolePriority["NONE"] = 99
    

    local classOrder = db.sortClassOrder or {
        "DEATHKNIGHT", "DEMONHUNTER", "DRUID", "EVOKER", "HUNTER", 
        "MAGE", "MONK", "PALADIN", "PRIEST", "ROGUE", 
        "SHAMAN", "WARLOCK", "WARRIOR"
    }
    local classPriority = {}
    for i, className in ipairs(classOrder) do
        classPriority[className] = i
    end
    


    local meleeSpecs = DF.MELEE_SPECS
    
    local meleeClasses = DF.MELEE_CLASSES
    





    local function GetMeleeRangedType(unit, role)
        if role ~= "DAMAGER" then return nil end

        local specID
        if DF.UnitIsUnit(unit, "player") then
            specID = C_SpecializationInfo.GetSpecializationInfo(C_SpecializationInfo.GetSpecialization())
        else
            local cache = DF.SecureSort and DF.SecureSort.specCache
            if cache then
                local name = GetUnitName(unit, true)
                local cached = name and cache[name]
                if cached and cached.specID and cached.specID > 0 then
                    specID = cached.specID
                end
            end
            if not specID then
                specID = (C_SpecializationInfo.GetInspectSpecialization or GetInspectSpecialization)(unit)
            end
        end


        if specID and specID > 0 and not DF.IS_FOREVER then
            return meleeSpecs[specID] and "MELEE" or "RANGED"
        end

        local _, class = UnitClass(unit)
        return meleeClasses[class] and "MELEE" or "RANGED"
    end
    

    local sortedMembers = {}
    local playerEntry = nil
    
    for _, member in ipairs(members) do
        local role = UnitGroupRolesAssigned(member.unit) or "NONE"
        local _, class = UnitClass(member.unit)
        local meleeRanged = separateMeleeRanged and GetMeleeRangedType(member.unit, role) or nil
        local sortRole = meleeRanged or role
        
        local entry = {
            name = member.name,
            isPlayer = member.isPlayer,
            role = role,
            sortRole = sortRole,
            class = class or "UNKNOWN",
            classPriority = classPriority[class] or 99,
            rolePriority = rolePriority[sortRole] or 99
        }
        
        if member.isPlayer then
            playerEntry = entry
        else
            table.insert(sortedMembers, entry)
        end
        
        if DF:DebugActive("HEADERS") then
            local tag = member.isPlayer and "Player" or member.unit
            if DF:DebugActive("HEADERS") then
                headerDebug("  " .. tag .. ":", member.name, 
                      "role=", role, "sortRole=", sortRole,
                      "class=", class, "classPri=", entry.classPriority, "rolePri=", entry.rolePriority)
            end
        end
    end
    





    local function NameKey(m)
        local n = m.name
        if n == nil or issecretvalue(n) then return tostring(m.unit) end
        return n
    end


    local function SortMembers(a, b)
        if a.rolePriority ~= b.rolePriority then
            return a.rolePriority < b.rolePriority
        end
        if sortByClass and a.classPriority ~= b.classPriority then
            return a.classPriority < b.classPriority
        end
        local nameA, nameB = NameKey(a), NameKey(b)
        if sortAlphabetical and nameA ~= nameB then
            if sortAlphabetical == "ZA" then
                return nameA > nameB
            else
                return nameA < nameB
            end
        end







        if nameA ~= nameB then
            return nameA < nameB
        end
        return false
    end


    table.sort(sortedMembers, SortMembers)
    

    local names = {}
    
    if selfPosition == "FIRST" and playerEntry then

        table.insert(names, playerEntry.name)
        for _, entry in ipairs(sortedMembers) do
            table.insert(names, entry.name)
        end
        headerDebug("  Mode: FIRST - player at position 1")
        
    elseif selfPosition == "LAST" and playerEntry then

        for _, entry in ipairs(sortedMembers) do
            table.insert(names, entry.name)
        end
        table.insert(names, playerEntry.name)
        headerDebug("  Mode: LAST - player at last position")
        
    else

        if playerEntry then
            table.insert(sortedMembers, playerEntry)
            table.sort(sortedMembers, SortMembers)
        end
        for _, entry in ipairs(sortedMembers) do
            table.insert(names, entry.name)
        end
        headerDebug("  Mode: SORTED - player sorted with group")
    end
    
    local result = table.concat(names, ",")
    


    result = ProcessNameList(result, STRIP_REALMS_FROM_NAMELIST)
    
    headerDebug("  Final nameList:", result)
    
    return result
end



function DF:ApplyRaidFlatSorting()
    if InCombatLockdown() then return end


    if DF.FlatRaidFrames then
        DF.FlatRaidFrames:UpdateNameList()
    end

end


function DF:ToggleRaidDebugBackgrounds()
    if not DF.raidSeparatedHeaders then
        DF:Err("No raid headers exist")
        return
    end
    
    if InCombatLockdown() then
        DF:Err("Cannot toggle in combat")
        return
    end
    
    DF.raidDebugBgVisible = not DF.raidDebugBgVisible
    
    local db = DF:GetRaidDB()
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40
    local spacing = db.frameSpacing or 2
    local groupHeight = 5 * frameHeight + 4 * spacing
    

    if DF.raidContainer then
        if DF.raidDebugBgVisible then
            DF.raidContainer:Show()
        elseif not IsInRaid() then
            DF.raidContainer:Hide()
        end
    end
    
    for i = 1, 8 do
        local header = DF.raidSeparatedHeaders[i]
        if header then

            header:SetSize(frameWidth, groupHeight)
            

            if DF.raidDebugBgVisible then
                header:Show()
            elseif not IsInRaid() then
                header:Hide()
            end
            
            if header.debugBackground then
                if DF.raidDebugBgVisible then
                    header.debugBackground:Show()
                else
                    header.debugBackground:Hide()
                end
            end
            if header.debugLabel then
                if DF.raidDebugBgVisible then
                    header.debugLabel:Show()
                else
                    header.debugLabel:Hide()
                end
            end
        end
    end
    

    if DF.raidDebugBgVisible then
        DF:PositionRaidHeaders()
    end
    
    DF:Say("Raid debug backgrounds", DF.raidDebugBgVisible and "on" or "off",
        DF.raidDebugBgVisible and "GOOD" or "NEUTRAL")
end






function DF:GetPlayerFrame()


    if DF.partyHeader then
        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child then
                local unit = child:GetAttribute("unit")
                if unit == "player" then
                    return child
                end
            end
        end
    end
    return nil
end

function DF:GetPartyFrame(index)


    if DF.partyHeader then
        local targetUnit = "party" .. index
        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child then
                local unit = child:GetAttribute("unit")
                if unit == targetUnit then
                    return child
                end
            end
        end
    end
    return nil
end

function DF:GetRaidFrame(index)

    local db = DF:GetRaidDB()
    
    if db.raidUseGroups and DF.raidSeparatedHeaders then








        local wanted = "raid" .. index
        local group = math.ceil(index / 5)
        local indexInGroup = ((index - 1) % 5) + 1
        local header = DF.raidSeparatedHeaders[group]
        if header then
            local guess = header:GetAttribute("child" .. indexInGroup)
            if guess and guess.unit == wanted then return guess end
        end


        for g = 1, 8 do
            local h = DF.raidSeparatedHeaders[g]
            if h then
                for i = 1, 5 do
                    local child = h:GetAttribute("child" .. i)
                    if child and child.unit == wanted then return child end
                end
            end
        end
        return nil
    elseif DF.FlatRaidFrames and DF.FlatRaidFrames.header then

        return DF.FlatRaidFrames.header:GetAttribute("child" .. index)
    end
    
    return nil
end


function DF:IteratePartyFrames(callback)

    local playerFrame = DF:GetPlayerFrame()
    if playerFrame then
        if callback(playerFrame, 0, "player") then return true end
    end
    

    for i = 1, 4 do
        local frame = DF:GetPartyFrame(i)
        if frame then
            if callback(frame, i, "party" .. i) then return true end
        end
    end
end


function DF:IterateArenaFrames(callback)
    if not DF.arenaHeader then return end
    
    for i = 1, 5 do
        local frame = DF.arenaHeader:GetAttribute("child" .. i)
        if frame then
            if callback(frame, i, "raid" .. i) then return true end
        end
    end
end

function DF:IterateRaidFrames(callback)
    local db = DF:GetRaidDB()
    
    if db.raidUseGroups and DF.raidSeparatedHeaders then

        local index = 1
        for group = 1, 8 do
            local header = DF.raidSeparatedHeaders[group]
            if header then
                for i = 1, 5 do
                    local frame = header:GetAttribute("child" .. i)
                    if frame then
                        if callback(frame, index, "raid" .. index) then return true end
                        index = index + 1
                    end
                end
            end
        end
    elseif DF.FlatRaidFrames and DF.FlatRaidFrames.header then

        for i = 1, 40 do
            local frame = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if frame then
                if callback(frame, i, "raid" .. i) then return true end
            end
        end
    end
end

function DF:IterateAllFrames(callback)
    if DF:IsInArena() then


        if DF:IterateArenaFrames(callback) then return true end
    else
        if DF:IteratePartyFrames(callback) then return true end
        if DF:IterateRaidFrames(callback) then return true end
    end
end





function DF:UpdateHeaderVisibility(skipRaidReposition)
    if InCombatLockdown() then


        DF.pendingVisibilityUpdate = true
        DF.pendingStateDrivers = not DF.testModeStateDriversActive and not DF.testMode and not DF.raidTestMode
        return
    end
    

    if DF.testMode or DF.raidTestMode then
        return
    end
    
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    

    local contentType = DF:GetContentType()
    local inArena = (contentType == "arena")
    local inRaid = IsInRaid() and not inArena
    local inParty = IsInGroup() and not IsInRaid()




    if DF:DebugActive("VISIBILITY") then
        DF:Debug("VISIBILITY", "UpdateHeaderVisibility: content=%s inRaid=%s inParty=%s skipRaidRepos=%s caller=%s",
            tostring(contentType), tostring(inRaid), tostring(inParty), tostring(skipRaidReposition),
            debugstack(2, 1, 0) or "?")
    end


    local showSolo = db.soloMode and not inParty and not inRaid and not inArena
    





    if inArena then
        if DF.partyContainer then
            UnregisterStateDriver(DF.partyContainer, "visibility")
        end
        if DF.partyHeader then
            UnregisterStateDriver(DF.partyHeader, "visibility")
        end
        if DF.raidContainer then
            UnregisterStateDriver(DF.raidContainer, "visibility")
        end
        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                if DF.raidSeparatedHeaders[i] then
                    UnregisterStateDriver(DF.raidSeparatedHeaders[i], "visibility")
                end
            end
        end
        if DF.FlatRaidFrames then
            if DF.FlatRaidFrames.header then
                UnregisterStateDriver(DF.FlatRaidFrames.header, "visibility")
            end
            if DF.FlatRaidFrames.innerContainer then
                UnregisterStateDriver(DF.FlatRaidFrames.innerContainer, "visibility")
            end
        end
        DF.testModeStateDriversActive = false
    end
    



    if DF.arenaHeader then
        if inArena then
            if not DF.arenaHeader:IsShown() then
                DF.arenaHeader:Show()
            end
        else
            DF.arenaHeader:Hide()
        end
    end
    




    if DF.partyHeader then
        if (inParty or showSolo) and not inArena then







            if not DF.partyHeader:IsShown() then
                DF.partyHeader:Show()
            end
            DF.partyHeader:SetAttribute("showSolo", showSolo)
        else


            DF.partyHeader:SetAttribute("showSolo", showSolo)
            DF.partyHeader:Hide()
        end
    end
    



    if inRaid then

        if DF.AutoProfilesUI and DF.AutoProfilesUI.ApplyBeforeRaidShown then
            DF.AutoProfilesUI:ApplyBeforeRaidShown()
        end
        DF:UpdateRaidHeaderVisibility(skipRaidReposition)
    else


        if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
            DF.FlatRaidFrames.header:Hide()
            DF:SetHeaderChildrenEventsEnabled(DF.FlatRaidFrames.header, false)
        end
        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                if DF.raidSeparatedHeaders[i] then
                    DF.raidSeparatedHeaders[i]:Hide()
                    DF:SetHeaderChildrenEventsEnabled(DF.raidSeparatedHeaders[i], false)
                end
            end
        end
        if DF.raidContainer then
            DF.raidContainer:Hide()
        end
    end
    



    if DF.partyContainer then
        if inArena then

            if DF.container then
                DF.container:Show()
            end
            DF.partyContainer:Show()

            if DF.arenaHeader then
                DF:SetHeaderChildrenEventsEnabled(DF.arenaHeader, true)
            end

            DF:SetHeaderChildrenEventsEnabled(DF.partyHeader, false)
        elseif inParty or showSolo then
            if DF.container then
                DF.container:Show()
            end
            DF.partyContainer:Show()

            DF:SetHeaderChildrenEventsEnabled(DF.partyHeader, true)

            if DF.arenaHeader then
                DF:SetHeaderChildrenEventsEnabled(DF.arenaHeader, false)
            end
        elseif inRaid then


            DF.partyContainer:Hide()
            DF:SetHeaderChildrenEventsEnabled(DF.partyHeader, false)
            if DF.arenaHeader then
                DF:SetHeaderChildrenEventsEnabled(DF.arenaHeader, false)
            end
        else
            DF.partyContainer:Hide()
            DF:SetHeaderChildrenEventsEnabled(DF.partyHeader, false)
            if DF.arenaHeader then
                DF:SetHeaderChildrenEventsEnabled(DF.arenaHeader, false)
            end
        end
    end



    if DF.UpdatePermanentMoverVisibility then
        DF:UpdatePermanentMoverVisibility()
    end
end

function DF:UpdateRaidHeaderVisibility(skipReposition)





    if InCombatLockdown() then
        DF.pendingRaidHeaderVisibility = true
        DF:Debug("VISIBILITY", "UpdateRaidHeaderVisibility: in combat, deferred to regen")
        return
    end


    if DF._updatingRaidHeaderVisibility then
        DF:Debug("VISIBILITY", "UpdateRaidHeaderVisibility: re-entered while running, dropped")
        return
    end
    DF._updatingRaidHeaderVisibility = true

    if DF:DebugActive("VISIBILITY") then
        DF:Debug("VISIBILITY", "UpdateRaidHeaderVisibility: skipReposition=%s", tostring(skipReposition))
    end




    if DF.testMode or DF.raidTestMode then
        DF._updatingRaidHeaderVisibility = nil
        DF:Debug("VISIBILITY", "UpdateRaidHeaderVisibility: test mode active, live frames left hidden")
        return
    end












    local db = DF:GetRaidDB()


    if DF.raidContainer then
        DF.raidContainer:Show()
    end
    


    if DF.raidPositionHandler then
        DF.raidPositionHandler:SetAttribute("suppressreposition", 1)
    end

    if db.raidUseGroups then
        DF:Debug("VISIBILITY", "  Raid mode: GROUPED (separated headers)")



        if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
            DF.FlatRaidFrames:SetEnabled(false)
        end

        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                local header = DF.raidSeparatedHeaders[i]
                if header then

                    local showGroup = db.raidGroupVisible and db.raidGroupVisible[i]
                    if showGroup == nil then showGroup = true end

                    if showGroup then

                        if not header:IsShown() then
                            header:Show()
                            DF:SetHeaderChildrenEventsEnabled(header, true)
                        end

                        if DF.raidPositionHandler then
                            local count = 0
                            for j = 1, 5 do
                                local child = header:GetAttribute("child" .. j)
                                if child and child:IsShown() then
                                    count = count + 1
                                end
                            end
                            DF.raidPositionHandler:SetAttribute("group" .. i .. "count", count)
                        end
                    else


                        header:SetAttribute("showRaid", false)
                        header:SetAttribute("showParty", false)
                        header:SetAttribute("showPlayer", false)
                        header:SetAttribute("nameList", "")
                        header:SetAttribute("sortMethod", "NAMELIST")
                        header:SetAttribute("groupFilter", nil)






                        header:SetAttribute("groupBy", nil)
                        header:SetAttribute("groupingOrder", nil)
                        header:SetAttribute("roleFilter", nil)
                        header:SetAttribute("strictFiltering", nil)



                        ClearHeaderAttributeCache(header)

                        header:Hide()
                        DF:SetHeaderChildrenEventsEnabled(header, false)

                        if DF.raidPositionHandler then
                            DF.raidPositionHandler:SetAttribute("group" .. i .. "count", 0)
                        end
                    end
                end
            end
        end
    else
        DF:Debug("VISIBILITY", "  Raid mode: FLAT (FlatRaidFrames)")





        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                local header = DF.raidSeparatedHeaders[i]
                if header then
                    header:SetAttribute("showRaid", false)
                    header:SetAttribute("showParty", false)
                    header:SetAttribute("showPlayer", false)
                    header:SetAttribute("nameList", "")
                    header:SetAttribute("sortMethod", "NAMELIST")
                    header:SetAttribute("groupFilter", nil)




                    header:SetAttribute("groupBy", nil)
                    header:SetAttribute("groupingOrder", nil)
                    header:SetAttribute("roleFilter", nil)
                    header:SetAttribute("strictFiltering", nil)



                    ClearHeaderAttributeCache(header)
                    header:Hide()
                    DF:SetHeaderChildrenEventsEnabled(header, false)
                end
            end
        end


        if DF.FlatRaidFrames then
            DF.FlatRaidFrames:SetEnabled(true)
        end
    end

    DF._updatingRaidHeaderVisibility = nil






    if not skipReposition then
        if DF.raidPositionHandler then
            DF.raidPositionHandler:SetAttribute("suppressreposition", 0)
        end
        DF:Debug("VISIBILITY", "  Triggering raid reposition (authoritative)")
        DF:TriggerRaidPosition()
    else
        DF:Debug("VISIBILITY", "  Leaving suppressreposition=1 (sorting will unsuppress)")
    end


    if DF.raidSeparatedHeaders then
        local vis = {}
        for i = 1, 8 do
            local h = DF.raidSeparatedHeaders[i]
            if h then
                local count = 0
                for ci = 1, 5 do
                    local ch = h:GetAttribute("child" .. ci)
                    if ch and ch:IsShown() then count = count + 1 end
                end
                vis[i] = h:IsShown() and count or -1
            end
        end
        DF:Debug("VISIBILITY", "  Header states: G1=%d G2=%d G3=%d G4=%d G5=%d G6=%d G7=%d G8=%d (shown children, -1=hidden)",
            vis[1] or 0, vis[2] or 0, vis[3] or 0, vis[4] or 0, vis[5] or 0, vis[6] or 0, vis[7] or 0, vis[8] or 0)
    end
end


function DF:PositionRaidHeaders()
    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "PositionRaidHeaders: called from\n%s", debugstack(2, 10, 0) or "unknown")
    end
    
    local db = DF:GetRaidDB()

    if not DF.raidContainer then return end


    if not db.raidUseGroups then
        if DF.FlatRaidFrames then
            DF.FlatRaidFrames:ApplyLayoutSettings()
        end
        return
    end




    DF:UpdateRaidPositionAttributes()
    
    headerDebug("PositionRaidHeaders: delegated to secure handler")
end


function DF:UpdateRaidGroupFrameSizes()
    if InCombatLockdown() then return end

    local db = DF:GetRaidDB()
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40

    DF:Debug("HEADERS", "UpdateRaidGroupFrameSizes: width=%s height=%s", frameWidth, frameHeight)


    if DF.raidPlayerHeader then
        local child = DF.raidPlayerHeader:GetAttribute("child1")
        if child then
            DF:SetPixelPerfectSize(child, frameWidth, frameHeight, db)
        end
    end









    if DF.raidSeparatedHeaders then
        for g = 1, 8 do
            local header = DF.raidSeparatedHeaders[g]
            if header then
                for i = 1, 5 do
                    local child = header:GetAttribute("child" .. i)
                    if child then
                        DF:SetPixelPerfectSize(child, frameWidth, frameHeight, db)
                    end
                end
            end
        end
    end


    DF:PositionRaidHeaders()
end


function DF:UpdateRaidFlatFrameSizes()
    if InCombatLockdown() then return end

    local db = DF:GetRaidDB()
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40

    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "UpdateRaidFlatFrameSizes: %s x %s", tostring(frameWidth), tostring(frameHeight))
    end

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        for i = 1, 40 do
            local child = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if child then


                DF:SetPixelPerfectSize(child, frameWidth, frameHeight, db)
            end
        end
    end


    DF:PositionRaidHeaders()
end


function DF:GetPlayerRaidGroup()
    if not IsInRaid() then 
        headerDebug("GetPlayerRaidGroup: Not in raid")
        return nil 
    end
    

    local playerName = UnitName("player")
    local playerFullName = GetUnitName("player", true)
    
    headerDebug("GetPlayerRaidGroup: Looking for player:", playerName, "/", playerFullName)
    

    for i = 1, 40 do
        local name, _, subgroup = GetRaidRosterInfo(i)
        if name then

            if name == playerName or name == playerFullName or (playerFullName and name:find(playerName, 1, true)) then
                headerDebug("GetPlayerRaidGroup: Found player at index", i, "name=", name, "subgroup=", subgroup)
                return subgroup
            end
        end
    end
    

    for i = 1, 40 do
        local name, _, subgroup = GetRaidRosterInfo(i)
        if name and DF.UnitIsUnit("raid" .. i, "player") then
            headerDebug("GetPlayerRaidGroup: Found via UnitIsUnit at raid", i, "subgroup=", subgroup)
            return subgroup
        end
    end
    
    headerDebug("GetPlayerRaidGroup: Could not find player's group")
    
    return nil
end





function DF:UpdatePartyHeaderLayout()
    if InCombatLockdown() then
        DF.pendingLayoutUpdate = true
        return
    end
    
    local db = DF:GetDB()
    














    local horizontal = (db.growDirection == "HORIZONTAL")





    local function snapUpd(value)
        if db.pixelPerfect and DF.PixelPerfect then
            return DF:PixelPerfect(value)
        end
        return value
    end
    local spacing = snapUpd(db.frameSpacing or 2)
    local updW, updH = snapUpd(db.frameWidth or 120), snapUpd(db.frameHeight or 50)




    if DF.partyHeader then

        DF.partyHeader:SetAttribute("showSolo", db.soloMode or false)
        

        DF.partyHeader:SetAttribute("point", horizontal and "LEFT" or "TOP")

        if horizontal then
            DF.partyHeader:SetAttribute("xOffset", spacing)
            DF.partyHeader:SetAttribute("yOffset", 0)
        else
            DF.partyHeader:SetAttribute("xOffset", 0)
            DF.partyHeader:SetAttribute("yOffset", -spacing)
        end
        

        DF.partyHeader:SetAttribute("frameWidth", updW)
        DF.partyHeader:SetAttribute("frameHeight", updH)
        DF.partyHeader:SetAttribute("spacing", spacing)
        DF.partyHeader:SetAttribute("horizontal", horizontal)


        DF.partyHeader:ClearAllPoints()
        if horizontal then
            DF.partyHeader:SetPoint("LEFT", DF.partyContainer, "LEFT", 0, 0)
        else
            DF.partyHeader:SetPoint("TOP", DF.partyContainer, "TOP", 0, 0)
        end
        

        DF:IteratePartyFrames(function(frame)
            if frame then
                DF:SetPixelPerfectSize(frame, db.frameWidth or 120, db.frameHeight or 50, db)
            end
        end)
    end
    



    if DF.arenaHeader then

        DF.arenaHeader:SetAttribute("point", horizontal and "LEFT" or "TOP")
        if horizontal then
            DF.arenaHeader:SetAttribute("xOffset", spacing)
            DF.arenaHeader:SetAttribute("yOffset", 0)
        else
            DF.arenaHeader:SetAttribute("xOffset", 0)
            DF.arenaHeader:SetAttribute("yOffset", -spacing)
        end
        

        DF.arenaHeader:SetAttribute("frameWidth", updW)
        DF.arenaHeader:SetAttribute("frameHeight", updH)
        DF.arenaHeader:SetAttribute("spacing", spacing)
        DF.arenaHeader:SetAttribute("horizontal", horizontal)


        DF.arenaHeader:ClearAllPoints()
        if horizontal then
            DF.arenaHeader:SetPoint("LEFT", DF.partyContainer, "LEFT", 0, 0)
        else
            DF.arenaHeader:SetPoint("TOP", DF.partyContainer, "TOP", 0, 0)
        end
        

        DF:IterateArenaFrames(function(frame)
            if frame then
                DF:SetPixelPerfectSize(frame, db.frameWidth or 120, db.frameHeight or 50, db)
            end
        end)
    end
    

    DF:UpdateHeaderVisibility()
end

function DF:UpdateRaidHeaderLayout()
    if InCombatLockdown() then
        DF.pendingLayoutUpdate = true
        return
    end
    
    local db = DF:GetRaidDB()
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then

        local playersPerUnit = db.raidPlayersPerRow or 5
        local hSpacing = db.raidFlatHorizontalSpacing or 2
        local vSpacing = db.raidFlatVerticalSpacing or 2
        local horizontal = (db.growDirection == "HORIZONTAL")
        local maxColumns = math.ceil(40 / playersPerUnit)
        


        DF.FlatRaidFrames.header:SetAttribute("frameWidth", db.frameWidth or 80)
        DF.FlatRaidFrames.header:SetAttribute("frameHeight", db.frameHeight or 40)
    end
    

    if DF.raidSeparatedHeaders then
        for i = 1, 8 do
            local header = DF.raidSeparatedHeaders[i]
            if header then






                local sp = db.frameSpacing or 2
                if db.pixelPerfect and DF.PixelPerfect then sp = DF:PixelPerfect(sp) end
                header:SetAttribute("yOffset", -sp)
                header:SetAttribute("frameWidth", db.frameWidth or 80)
                header:SetAttribute("frameHeight", db.frameHeight or 40)
                header:SetAttribute("spacing", sp)
            end
        end
    end
    

    DF:IterateRaidFrames(function(frame)
        if frame then
            DF:SetPixelPerfectSize(frame, db.frameWidth or 80, db.frameHeight or 40, db)
        end
    end)
end





DF.headerCombatQueue = {}

function DF:ProcessHeaderCombatQueue()
    if InCombatLockdown() then return end
    
    if DF.headerCombatQueue.visibility then
        DF:UpdateHeaderVisibility()
    end
    
    if DF.headerCombatQueue.partyLayout then
        DF:UpdatePartyHeaderLayout()
    end
    
    if DF.headerCombatQueue.raidLayout then
        DF:UpdateRaidHeaderLayout()
    end
    
    wipe(DF.headerCombatQueue)
end


local headerCombatFrame = CreateFrame("Frame")
headerCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
headerCombatFrame:SetScript("OnEvent", function()


    if DF.testModeStateDriversActive then
        DF:ClearTestModeStateDrivers()
    end
    
    DF:ProcessHeaderCombatQueue()
    
    if DF.pendingVisibilityUpdate then
        DF.pendingVisibilityUpdate = nil
        DF.pendingRaidHeaderVisibility = nil
        DF.pendingRaidVisibilityUpdate = nil

        if DF.pendingStateDrivers then
            DF.pendingStateDrivers = nil
            if DF.SetGroupTransitionStateDrivers then
                DF:SetGroupTransitionStateDrivers()
            end
        end
        DF:UpdateHeaderVisibility()
    end



    if DF.pendingRaidHeaderVisibility then
        DF.pendingRaidHeaderVisibility = nil
        DF:UpdateRaidHeaderVisibility()
    end



    if DF.pendingRaidVisibilityUpdate then
        DF.pendingRaidVisibilityUpdate = nil

        if IsInRaid() and DF.raidContainer then
            DF.raidContainer:Show()
        end
        DF:UpdateRaidHeaderVisibility()
    end

    local raidDb = DF:GetRaidDB()
    local isFlatRaid = IsInRaid() and not raidDb.raidUseGroups
    
    if DF.pendingLayoutUpdate then
        DF.pendingLayoutUpdate = nil
        DF:UpdatePartyHeaderLayout()
        



        if isFlatRaid then
            C_Timer.After(0, function()
                if not InCombatLockdown() then
                    DF:ApplyFlatLayoutAttributes()
                end
            end)
        else
            DF:UpdateRaidHeaderLayout()
        end
    end
    

    if DF.pendingFlatLayoutRefresh then
        DF.pendingFlatLayoutRefresh = false

        if DF.FlatRaidFrames then
            DF.FlatRaidFrames.pendingNameListUpdate = false
            DF.FlatRaidFrames.pendingLayoutUpdate = false
        end
        DF:UpdateHeaderVisibility()




        if isFlatRaid then
            DF:ApplyRaidFlatSorting()
        end
    end
    


    DF:RebuildUnitFrameMap()
end)















function DF:SetPartySorting(sortMethod, groupBy, groupingOrder)
    if InCombatLockdown() then
        DF:Err("Cannot change sorting in combat")
        return
    end
    

    if DF.partyHeader then



        DF.partyHeader:SetAttribute("groupingOrder", groupingOrder or "")
        DF.partyHeader:SetAttribute("groupBy", groupBy or "")
        if sortMethod then
            DF.partyHeader:SetAttribute("sortMethod", sortMethod)
        end



        ClearHeaderAttributeCache(DF.partyHeader)


        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child then
                child:ClearAllPoints()
            end
        end
        DF.partyHeader:SetAttribute("unitsPerColumn", 5)
        
        headerDebug("Party sorting:", sortMethod or "nil", groupBy or "nil", groupingOrder or "nil")
    end
end




function DF:ApplyPartyGroupSorting()
    if InCombatLockdown() then return end
    if not DF.partyHeader then return end




    if DF.GetContentType and DF:GetContentType() == "arena" then return end


    if DF:IsFrameSortActive() then return end

    local db = DF:GetDB()
    local selfPosition = db.sortSelfPosition or "FIRST"
    local sortEnabled = db.sortEnabled
    local separateMeleeRanged = db.sortSeparateMeleeRanged
    local sortByClass = db.sortByClass
    local sortAlphabetical = db.sortAlphabetical
    

    local needsNameList = (selfPosition ~= "SORTED") or separateMeleeRanged or sortByClass or sortAlphabetical






    local hasHidden = DF.GetPinnedHiddenNames and DF:GetPinnedHiddenNames() ~= nil

    if DF:DebugActive("HEADERS") then
        headerDebug("ApplyPartyGroupSorting:")
        DF:Debug("HEADERS", "  selfPosition= %s sortEnabled= %s hasHidden= %s", selfPosition, tostring(sortEnabled), tostring(hasHidden))
        DF:Debug("HEADERS", "  needsNameList= %s", tostring(needsNameList))
    end

    if not needsNameList and sortEnabled and not hasHidden then

        SetHeaderAttribute(DF.partyHeader, "nameList", nil)
        

        local roleOrder = db.sortRoleOrder or {"TANK", "HEALER", "MELEE", "RANGED"}
        local groupingOrder = {}
        for _, role in ipairs(roleOrder) do
            if role == "MELEE" or role == "RANGED" then
                if not tContains(groupingOrder, "DAMAGER") then
                    table.insert(groupingOrder, "DAMAGER")
                end
            else
                table.insert(groupingOrder, role)
            end
        end
        local roleOrderString = table.concat(groupingOrder, ",")
        
        SetHeaderAttribute(DF.partyHeader, "groupingOrder", roleOrderString)
        SetHeaderAttribute(DF.partyHeader, "groupBy", "ASSIGNEDROLE")
        SetHeaderAttribute(DF.partyHeader, "sortMethod", "NAME")
        
        headerDebug("  Using native role sorting (combat-safe)")
    elseif not sortEnabled and not hasHidden then


        SetHeaderAttribute(DF.partyHeader, "nameList", nil)
        SetHeaderAttribute(DF.partyHeader, "groupBy", nil)
        SetHeaderAttribute(DF.partyHeader, "groupingOrder", nil)
        SetHeaderAttribute(DF.partyHeader, "groupFilter", nil)
        SetHeaderAttribute(DF.partyHeader, "roleFilter", nil)
        SetHeaderAttribute(DF.partyHeader, "strictFiltering", nil)
        SetHeaderAttribute(DF.partyHeader, "sortMethod", "INDEX")
        


        DF.partyHeader:Hide()
        DF.partyHeader:Show()
        
        headerDebug("  Sorting disabled, using INDEX (cleared all attributes)")
    else

        local nameList, complete = DF:BuildPartyNameList(selfPosition)


        SetHeaderAttribute(DF.partyHeader, "groupBy", nil)
        SetHeaderAttribute(DF.partyHeader, "groupingOrder", nil)
        SetHeaderAttribute(DF.partyHeader, "groupFilter", nil)
        SetHeaderAttribute(DF.partyHeader, "roleFilter", nil)
        SetHeaderAttribute(DF.partyHeader, "strictFiltering", nil)

        if not complete then


            SetHeaderAttribute(DF.partyHeader, "nameList", nil)
            SetHeaderAttribute(DF.partyHeader, "sortMethod", "INDEX")
            DF:SetPartySortIncomplete(true)
            headerDebug("  Party nameList INCOMPLETE (unresolved name) - using INDEX + retry")
        else
            DF:SetPartySortIncomplete(false)

            SetHeaderAttribute(DF.partyHeader, "nameList", nameList)
            SetHeaderAttribute(DF.partyHeader, "sortMethod", "NAMELIST")
            headerDebug("  Using nameList mode:", nameList)
        end



        DF.partyHeader:Hide()
        DF.partyHeader:Show()
    end
    






end




















function DF:BuildArenaNameList(selfPosition)
    local members = {}
    local complete = true

    for i = 1, 5 do
        local unit = "raid" .. i
        if UnitExists(unit) then


            local name = GetRaidRosterInfo(i)

            if issecretvalue(name) or not name or name == UNKNOWNOBJECT then
                complete = false
            else
                table.insert(members, {
                    unit = unit,
                    name = name,
                    isPlayer = DF.UnitIsUnit(unit, "player")
                })
            end
        end
    end



    return DF:BuildSortedNameList(members, DF:GetDB(), selfPosition, true), complete
end


function DF:ApplyArenaHeaderSorting()
    if InCombatLockdown() then


        DF.pendingSortingUpdate = true
        return
    end
    if not DF.arenaHeader then return end












    if DF:IsFrameSortActive() then
        DF.arenaHeader:SetAttribute("nameList", nil)
        DF.arenaHeader:SetAttribute("sortMethod", "INDEX")
        DF.arenaHeader:SetAttribute("groupBy", nil)
        DF.arenaHeader:SetAttribute("groupingOrder", nil)
        DF.arenaHeader:SetAttribute("groupFilter", nil)
        DF.arenaHeader:SetAttribute("roleFilter", nil)
        DF.arenaHeader:SetAttribute("strictFiltering", nil)
        return
    end

    local db = DF:GetDB()
    local selfPosition = db.sortSelfPosition or "FIRST"
    local sortEnabled = db.sortEnabled
    local separateMeleeRanged = db.sortSeparateMeleeRanged
    local sortByClass = db.sortByClass
    local sortAlphabetical = db.sortAlphabetical
    

    local needsNameList = (selfPosition ~= "SORTED") or separateMeleeRanged or sortByClass or sortAlphabetical
    
    if DF:DebugActive("HEADERS") then
        headerDebug("ApplyArenaHeaderSorting:")
        DF:Debug("HEADERS", "  selfPosition= %s sortEnabled= %s", selfPosition, tostring(sortEnabled))
        DF:Debug("HEADERS", "  needsNameList= %s", tostring(needsNameList))
    end
    
    if not needsNameList and sortEnabled then

        DF.arenaHeader:SetAttribute("nameList", nil)
        

        local roleOrder = db.sortRoleOrder or {"TANK", "HEALER", "MELEE", "RANGED"}
        local groupingOrder = {}
        for _, role in ipairs(roleOrder) do
            if role == "MELEE" or role == "RANGED" then
                if not tContains(groupingOrder, "DAMAGER") then
                    table.insert(groupingOrder, "DAMAGER")
                end
            else
                table.insert(groupingOrder, role)
            end
        end
        local roleOrderString = table.concat(groupingOrder, ",")
        
        DF.arenaHeader:SetAttribute("groupingOrder", roleOrderString)
        DF.arenaHeader:SetAttribute("groupBy", "ASSIGNEDROLE")
        DF.arenaHeader:SetAttribute("sortMethod", "NAME")
        SetArenaNameListIncomplete(false)

        headerDebug("  Arena using native role sorting")
    elseif not sortEnabled then


        DF.arenaHeader:SetAttribute("nameList", nil)
        DF.arenaHeader:SetAttribute("groupBy", nil)
        DF.arenaHeader:SetAttribute("groupingOrder", nil)
        DF.arenaHeader:SetAttribute("groupFilter", nil)
        DF.arenaHeader:SetAttribute("roleFilter", nil)
        DF.arenaHeader:SetAttribute("strictFiltering", nil)
        DF.arenaHeader:SetAttribute("sortMethod", "INDEX")
        SetArenaNameListIncomplete(false)


        DF.arenaHeader:Hide()
        DF.arenaHeader:Show()

        headerDebug("  Arena sorting disabled, using INDEX (cleared all attributes)")
    else

        local nameList, complete = DF:BuildArenaNameList(selfPosition)


        DF.arenaHeader:SetAttribute("groupBy", nil)
        DF.arenaHeader:SetAttribute("groupingOrder", nil)
        DF.arenaHeader:SetAttribute("groupFilter", nil)
        DF.arenaHeader:SetAttribute("roleFilter", nil)
        DF.arenaHeader:SetAttribute("strictFiltering", nil)

        if not complete then





            DF.arenaHeader:SetAttribute("nameList", nil)
            DF.arenaHeader:SetAttribute("sortMethod", "INDEX")
            SetArenaNameListIncomplete(true)
            ScheduleArenaSortRetry()
            headerDebug("  Arena nameList INCOMPLETE (unresolved name) — using INDEX + retry")
        else

            DF.arenaHeader:SetAttribute("nameList", nameList)
            DF.arenaHeader:SetAttribute("sortMethod", "NAMELIST")
            SetArenaNameListIncomplete(false)
            headerDebug("  Arena using nameList mode:", nameList)
        end


        DF.arenaHeader:Hide()
        DF.arenaHeader:Show()
    end


end




function DF:SetRaidSorting(sortMethod, groupBy, groupingOrder)
    if InCombatLockdown() then
        DF:Err("Cannot change sorting in combat")
        return
    end
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then


        DF.FlatRaidFrames.header:SetAttribute("groupingOrder", groupingOrder or "")
        DF.FlatRaidFrames.header:SetAttribute("groupBy", groupBy or "")
        if sortMethod then
            DF.FlatRaidFrames.header:SetAttribute("sortMethod", sortMethod)
        end
        

        for i = 1, 40 do
            local child = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if child then
                child:ClearAllPoints()
            end
        end
        local upc = DF.FlatRaidFrames.header:GetAttribute("unitsPerColumn") or 5
        DF.FlatRaidFrames.header:SetAttribute("unitsPerColumn", upc)
    end
    

    if DF.raidSeparatedHeaders then
        for i = 1, 8 do
            local header = DF.raidSeparatedHeaders[i]
            if header then





                header:SetAttribute("groupingOrder", groupingOrder)
                header:SetAttribute("groupBy", groupBy)
                if sortMethod then
                    header:SetAttribute("sortMethod", sortMethod)
                end


                ClearHeaderAttributeCache(header)


                for j = 1, 5 do
                    local child = header:GetAttribute("child" .. j)
                    if child then
                        child:ClearAllPoints()
                    end
                end
                header:SetAttribute("unitsPerColumn", 5)
            end
        end
    end
    
    headerDebug("Raid sorting:", sortMethod or "nil", groupBy or "nil", groupingOrder or "nil")
end


function DF:SetSortByRole()

    DF:SetPartySorting("NAME", "ASSIGNEDROLE", "TANK,HEALER,DAMAGER")
    DF:SetRaidSorting("NAME", "ASSIGNEDROLE", "TANK,HEALER,DAMAGER")
    DF:Say("Sorting by ROLE (Tank > Healer > DPS)")
end

function DF:SetSortByName()
    DF:SetPartySorting("NAME", nil, nil)
    DF:SetRaidSorting("NAME", nil, nil)
    DF:Say("Sorting by NAME")
end

function DF:SetSortByIndex()
    DF:SetPartySorting("INDEX", nil, nil)
    DF:SetRaidSorting("INDEX", nil, nil)
    DF:Say("Sorting by INDEX (group order)")
end

function DF:SetSortByGroup()

    DF:SetRaidSorting("INDEX", "GROUP", "1,2,3,4,5,6,7,8")
    DF:Say("Raid sorting by GROUP")
end






function DF:SetPartyOrientation(horizontal, growFrom, selfPosition)
    if InCombatLockdown() then
        DF:Err("Cannot change orientation in combat")
        return
    end
    
    local db = DF:GetDB()
    local spacing = db.frameSpacing or 2
    local frameWidth = db.frameWidth or 120
    local frameHeight = db.frameHeight or 50
    

    growFrom = growFrom or db.growthAnchor or "START"
    selfPosition = selfPosition or db.sortSelfPosition or "FIRST"
    

    local maxFrameCount = 5
    local maxWidth = maxFrameCount * (frameWidth + spacing) - spacing
    local maxHeight = maxFrameCount * (frameHeight + spacing) - spacing
    

    if DF.container then
        if horizontal then
            DF.container:SetSize(maxWidth, frameHeight)
        else
            DF.container:SetSize(frameWidth, maxHeight)
        end
    end
    

    local headerPoint, containerPoint, childPoint, xOff, yOff
    
    if horizontal then
        if growFrom == "END" then
            headerPoint = "RIGHT"
            containerPoint = "RIGHT"
            childPoint = "RIGHT"
            xOff = -spacing
            yOff = 0
        else
            headerPoint = "LEFT"
            containerPoint = "LEFT"
            childPoint = "LEFT"
            xOff = spacing
            yOff = 0
        end
    else
        if growFrom == "END" then
            headerPoint = "BOTTOM"
            containerPoint = "BOTTOM"
            childPoint = "BOTTOM"
            xOff = 0
            yOff = spacing
        else
            headerPoint = "TOP"
            containerPoint = "TOP"
            childPoint = "TOP"
            xOff = 0
            yOff = -spacing
        end
    end
    
    headerDebug("SetPartyOrientation: horizontal=", horizontal, "growFrom=", growFrom, "selfPosition=", selfPosition)
    

    if DF.partyHeader then
        DF.partyHeader:SetAttribute("showPlayer", not db.hidePlayerFrame)
        DF.partyHeader:SetAttribute("point", childPoint)
        DF.partyHeader:SetAttribute("xOffset", xOff)
        DF.partyHeader:SetAttribute("yOffset", yOff)
        
        if growFrom == "END" then
            DF.partyHeader:SetAttribute("sortDir", "DESC")
        else
            DF.partyHeader:SetAttribute("sortDir", "ASC")
        end
        

        DF.partyHeader:ClearAllPoints()
        if growFrom == "CENTER" then

            if horizontal then
                DF.partyHeader:SetPoint("LEFT", DF.partyContainer, "LEFT", 0, 0)
            else
                DF.partyHeader:SetPoint("TOP", DF.partyContainer, "TOP", 0, 0)
            end
        else

            DF.partyHeader:SetPoint(headerPoint, DF.partyContainer, containerPoint, 0, 0)
        end
        

        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child then
                child:ClearAllPoints()
            end
        end
        DF.partyHeader:SetAttribute("unitsPerColumn", 5)
    end
    

    if DF.arenaHeader then
        DF.arenaHeader:SetAttribute("showPlayer", true)
        DF.arenaHeader:SetAttribute("point", childPoint)
        DF.arenaHeader:SetAttribute("xOffset", xOff)
        DF.arenaHeader:SetAttribute("yOffset", yOff)
        
        if growFrom == "END" then
            DF.arenaHeader:SetAttribute("sortDir", "DESC")
        else
            DF.arenaHeader:SetAttribute("sortDir", "ASC")
        end
        

        DF.arenaHeader:ClearAllPoints()
        if growFrom == "CENTER" then
            if horizontal then
                DF.arenaHeader:SetPoint("LEFT", DF.partyContainer, "LEFT", 0, 0)
            else
                DF.arenaHeader:SetPoint("TOP", DF.partyContainer, "TOP", 0, 0)
            end
        else
            DF.arenaHeader:SetPoint(headerPoint, DF.partyContainer, containerPoint, 0, 0)
        end
        

        for i = 1, 5 do
            local child = DF.arenaHeader:GetAttribute("child" .. i)
            if child then
                child:ClearAllPoints()
            end
        end
        DF.arenaHeader:SetAttribute("unitsPerColumn", 5)
    end
    

    DF:ApplyPartyGroupSorting()
    

    if growFrom == "CENTER" then
        DF:SetGrowFromCenter(true, selfPosition)
    else
        DF:SetGrowFromCenter(false, selfPosition)
    end
    
    headerDebug("Party orientation:", horizontal and "HORIZONTAL" or "VERTICAL", "growFrom:", growFrom, "selfPosition:", selfPosition)
end

function DF:SetRaidOrientation(horizontal, growFrom)
    if InCombatLockdown() then
        DF:Err("Cannot change orientation in combat")
        return
    end
    
    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "SetRaidOrientation: horizontal=%s growFrom=%s, called from\n%s",
            tostring(horizontal), tostring(growFrom), debugstack(2, 10, 0) or "unknown")
    end
    
    local db = DF:GetRaidDB()
    






    growFrom = growFrom or db.raidFlatFrameAnchor or "START"
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        local combinedSortDir = (growFrom == "END") and "DESC" or "ASC"
        DF.FlatRaidFrames.header:SetAttribute("sortDir", combinedSortDir)
        
        DF:Debug("FLATRAID", "SetRaidOrientation:   -> set sortDir=%s", combinedSortDir)
    end

    DF:Debug("FLATRAID", "SetRaidOrientation:   -> calling PositionRaidHeaders")



    DF:PositionRaidHeaders()

    headerDebug("Raid orientation:", horizontal and "HORIZONTAL" or "VERTICAL", "growFrom:", growFrom)
end

























function DF:SetupSecurePositioning(header)
    if not header then return end


    SecureHandlerSetFrameRef(header, "container", DF.partyContainer)


    header:SetAttribute("maxChildren", 5)




    local positionSnippet = [[
            local header = self
            local selfCentering = header:GetAttribute("selfCentering")
            
            -- Only do positioning if selfCentering is enabled
            if not selfCentering then
                return
            end
            
            local container = self:GetFrameRef("container")
            if not container then return end
            
            local horizontal = header:GetAttribute("horizontal")
            local frameWidth = header:GetAttribute("frameWidth") or 120
            local frameHeight = header:GetAttribute("frameHeight") or 50
            local spacing = header:GetAttribute("spacing") or 2
            local extraFrameCount = header:GetAttribute("extraFrameCount") or 0
            
            -- Read the pre-computed child count (set by OnShow/OnHide hooks)
            local childCount = header:GetAttribute("childCount") or 0
            
            -- Total frames to consider for centering
            local totalFrameCount = childCount + extraFrameCount
            
            -- Store debug info
            header:SetAttribute("debugChildCount", childCount)
            header:SetAttribute("debugExtraCount", extraFrameCount)
            header:SetAttribute("debugTotalCount", totalFrameCount)
            
            -- Don't reposition if no frames
            if totalFrameCount < 1 then
                header:SetAttribute("debugSkipped", "no frames")
                return
            end
            
            header:ClearAllPoints()
            
            -- Calculate total size for all frames
            local totalSize
            if horizontal then
                totalSize = totalFrameCount * frameWidth + (totalFrameCount - 1) * spacing
            else
                totalSize = totalFrameCount * frameHeight + (totalFrameCount - 1) * spacing
            end
            
            header:SetAttribute("debugTotalSize", totalSize)
            header:SetAttribute("debugSkipped", "none")
            
            -- Position header so children are centered
            -- Children grow from header's anchor point (LEFT for horizontal, TOP for vertical)
            -- So we position that anchor point at -totalSize/2 from container center
            if horizontal then
                local offsetX = -totalSize / 2
                header:SetAttribute("debugOffsetX", offsetX)
                header:SetPoint("LEFT", container, "CENTER", offsetX, 0)
            else
                local offsetY = totalSize / 2
                header:SetAttribute("debugOffsetY", offsetY)
                header:SetPoint("TOP", container, "CENTER", 0, offsetY)
            end
    ]]



    SecureHandlerWrapScript(header, "OnAttributeChanged", header, [[
        if name == "triggerposition" then
            ]] .. positionSnippet .. [[
        end
    ]])
    
    if DF:DebugActive("HEADERS") then
        headerDebug("Set up secure positioning for:", header:GetName())
    end
end


function DF:TriggerSecurePosition(header)
    if not header then return end

    local current = header:GetAttribute("triggerposition") or 0
    header:SetAttribute("triggerposition", current + 1)
end



function DF:SetGrowFromCenter(enabled, selfPosition)
    if InCombatLockdown() then
        DF:Err("Cannot change grow-from-center in combat")
        return
    end
    
    local db = DF:GetDB()
    local horizontal = (db.growDirection == "HORIZONTAL")


    local function snapGC(value)
        if db.pixelPerfect and DF.PixelPerfect then
            return DF:PixelPerfect(value)
        end
        return value
    end
    local spacing = snapGC(db.frameSpacing or 2)
    local frameWidth = snapGC(db.frameWidth or 120)
    local frameHeight = snapGC(db.frameHeight or 50)
    selfPosition = selfPosition or "FIRST"
    

    local partyChildCount = 0
    if DF.partyHeader then
        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child and child:IsShown() then
                partyChildCount = partyChildCount + 1
            end
        end
    end
    

    local arenaChildCount = 0
    if DF.arenaHeader then
        for i = 1, 5 do
            local child = DF.arenaHeader:GetAttribute("child" .. i)
            if child and child:IsShown() then
                arenaChildCount = arenaChildCount + 1
            end
        end
    end
    
    headerDebug("SetGrowFromCenter:", enabled and "ENABLED" or "DISABLED", "selfPosition:", selfPosition, "partyChildCount:", partyChildCount, "arenaChildCount:", arenaChildCount)
    


    if DF.partyHeader then
        DF.partyHeader:SetAttribute("selfCentering", enabled)
        DF.partyHeader:SetAttribute("extraFrameCount", 0)
        DF.partyHeader:SetAttribute("childCount", partyChildCount)
        DF.partyHeader:SetAttribute("horizontal", horizontal)
        DF.partyHeader:SetAttribute("frameWidth", frameWidth)
        DF.partyHeader:SetAttribute("frameHeight", frameHeight)
        DF.partyHeader:SetAttribute("spacing", spacing)
    end
    

    if DF.arenaHeader then
        DF.arenaHeader:SetAttribute("selfCentering", enabled)
        DF.arenaHeader:SetAttribute("extraFrameCount", 0)
        DF.arenaHeader:SetAttribute("childCount", arenaChildCount)
        DF.arenaHeader:SetAttribute("horizontal", horizontal)
        DF.arenaHeader:SetAttribute("frameWidth", frameWidth)
        DF.arenaHeader:SetAttribute("frameHeight", frameHeight)
        DF.arenaHeader:SetAttribute("spacing", spacing)
    end
    

    if enabled then
        DF:TriggerSecurePosition(DF.partyHeader)
        DF:TriggerSecurePosition(DF.arenaHeader)
    end
    
    headerDebug("Secure position triggered for center mode")
end


function DF:InitSecurePositioning()
    if InCombatLockdown() then
        DF:Err("Cannot init secure positioning in combat")
        return
    end
    

    if DF.partyHeader then
        DF:SetupSecurePositioning(DF.partyHeader)
        


        SecureHandlerWrapScript(DF.partyHeader, "OnAttributeChanged", DF.partyHeader, [[
            if name and name:match("^child%d+$") then
                -- Count our own visible children using frameref-child prefix
                local count = 0
                local c1 = self:GetAttribute("frameref-child1")
                local c2 = self:GetAttribute("frameref-child2")
                local c3 = self:GetAttribute("frameref-child3")
                local c4 = self:GetAttribute("frameref-child4")
                local c5 = self:GetAttribute("frameref-child5")
                if c1 and c1:IsShown() then count = count + 1 end
                if c2 and c2:IsShown() then count = count + 1 end
                if c3 and c3:IsShown() then count = count + 1 end
                if c4 and c4:IsShown() then count = count + 1 end
                if c5 and c5:IsShown() then count = count + 1 end
                
                -- Set our own childCount
                self:SetAttribute("childCount", count)
                
                -- Trigger reposition
                local v = self:GetAttribute("triggerposition") or 0
                self:SetAttribute("triggerposition", v + 1)
            end
        ]])
    end
    

    if DF.arenaHeader then
        DF:SetupSecurePositioning(DF.arenaHeader)
        
        SecureHandlerWrapScript(DF.arenaHeader, "OnAttributeChanged", DF.arenaHeader, [[
            if name and name:match("^child%d+$") then
                local count = 0
                local c1 = self:GetAttribute("frameref-child1")
                local c2 = self:GetAttribute("frameref-child2")
                local c3 = self:GetAttribute("frameref-child3")
                local c4 = self:GetAttribute("frameref-child4")
                local c5 = self:GetAttribute("frameref-child5")
                if c1 and c1:IsShown() then count = count + 1 end
                if c2 and c2:IsShown() then count = count + 1 end
                if c3 and c3:IsShown() then count = count + 1 end
                if c4 and c4:IsShown() then count = count + 1 end
                if c5 and c5:IsShown() then count = count + 1 end
                
                self:SetAttribute("childCount", count)
                
                local v = self:GetAttribute("triggerposition") or 0
                self:SetAttribute("triggerposition", v + 1)
            end
        ]])
    end
    

    DF:HookPartyChildrenForRepositioning()
    

    DF:HookArenaChildrenForRepositioning()
    





    DF:Debug("HEADERS", "Secure positioning initialized")
end


function DF:HookPartyChildrenForRepositioning()
    if InCombatLockdown() then return end
    if not DF.partyHeader then return end
    

    DF.hookedChildren = DF.hookedChildren or {}
    

    for i = 1, 5 do
        local child = DF.partyHeader:GetAttribute("child" .. i)
        if child and not DF.hookedChildren[child] then
            DF.hookedChildren[child] = true
            
            SecureHandlerSetFrameRef(child, "partyHeader", DF.partyHeader)
            

            SecureHandlerWrapScript(child, "OnShow", child, [[
                local partyHeader = self:GetFrameRef("partyHeader")
                if partyHeader then
                    -- Count visible children using frameref-child prefix
                    local count = 0
                    local c1 = partyHeader:GetAttribute("frameref-child1")
                    local c2 = partyHeader:GetAttribute("frameref-child2")
                    local c3 = partyHeader:GetAttribute("frameref-child3")
                    local c4 = partyHeader:GetAttribute("frameref-child4")
                    local c5 = partyHeader:GetAttribute("frameref-child5")
                    if c1 and c1:IsShown() then count = count + 1 end
                    if c2 and c2:IsShown() then count = count + 1 end
                    if c3 and c3:IsShown() then count = count + 1 end
                    if c4 and c4:IsShown() then count = count + 1 end
                    if c5 and c5:IsShown() then count = count + 1 end
                    
                    -- Update partyHeader childCount
                    partyHeader:SetAttribute("childCount", count)
                    
                    -- Trigger repositioning
                    local v = partyHeader:GetAttribute("triggerposition") or 0
                    partyHeader:SetAttribute("triggerposition", v + 1)
                end
            ]])
            

            SecureHandlerWrapScript(child, "OnHide", child, [[
                local partyHeader = self:GetFrameRef("partyHeader")
                if partyHeader then
                    -- Count visible children, excluding self since we're hiding
                    local count = 0
                    local c1 = partyHeader:GetAttribute("frameref-child1")
                    local c2 = partyHeader:GetAttribute("frameref-child2")
                    local c3 = partyHeader:GetAttribute("frameref-child3")
                    local c4 = partyHeader:GetAttribute("frameref-child4")
                    local c5 = partyHeader:GetAttribute("frameref-child5")
                    if c1 and c1:IsShown() and c1 ~= self then count = count + 1 end
                    if c2 and c2:IsShown() and c2 ~= self then count = count + 1 end
                    if c3 and c3:IsShown() and c3 ~= self then count = count + 1 end
                    if c4 and c4:IsShown() and c4 ~= self then count = count + 1 end
                    if c5 and c5:IsShown() and c5 ~= self then count = count + 1 end
                    
                    -- Update partyHeader childCount
                    partyHeader:SetAttribute("childCount", count)
                    
                    -- Trigger repositioning
                    local v = partyHeader:GetAttribute("triggerposition") or 0
                    partyHeader:SetAttribute("triggerposition", v + 1)
                end
            ]])
            
            if DF:DebugActive("HEADERS") then
                headerDebug("Hooked child", i, "for repositioning:", child:GetName())
            end
        end
    end
    
    DF.partyChildrenHooked = true
    
    headerDebug("Party children hooked for repositioning")
end


function DF:HookArenaChildrenForRepositioning()
    if InCombatLockdown() then return end
    if not DF.arenaHeader then return end
    

    DF.hookedArenaChildren = DF.hookedArenaChildren or {}
    

    for i = 1, 5 do
        local child = DF.arenaHeader:GetAttribute("child" .. i)
        if child and not DF.hookedArenaChildren[child] then
            DF.hookedArenaChildren[child] = true
            
            SecureHandlerSetFrameRef(child, "arenaHeader", DF.arenaHeader)
            

            SecureHandlerWrapScript(child, "OnShow", child, [[
                local arenaHeader = self:GetFrameRef("arenaHeader")
                if arenaHeader then
                    local count = 0
                    local c1 = arenaHeader:GetAttribute("frameref-child1")
                    local c2 = arenaHeader:GetAttribute("frameref-child2")
                    local c3 = arenaHeader:GetAttribute("frameref-child3")
                    local c4 = arenaHeader:GetAttribute("frameref-child4")
                    local c5 = arenaHeader:GetAttribute("frameref-child5")
                    if c1 and c1:IsShown() then count = count + 1 end
                    if c2 and c2:IsShown() then count = count + 1 end
                    if c3 and c3:IsShown() then count = count + 1 end
                    if c4 and c4:IsShown() then count = count + 1 end
                    if c5 and c5:IsShown() then count = count + 1 end
                    
                    arenaHeader:SetAttribute("childCount", count)
                    
                    local v = arenaHeader:GetAttribute("triggerposition") or 0
                    arenaHeader:SetAttribute("triggerposition", v + 1)
                end
            ]])
            

            SecureHandlerWrapScript(child, "OnHide", child, [[
                local arenaHeader = self:GetFrameRef("arenaHeader")
                if arenaHeader then
                    local count = 0
                    local c1 = arenaHeader:GetAttribute("frameref-child1")
                    local c2 = arenaHeader:GetAttribute("frameref-child2")
                    local c3 = arenaHeader:GetAttribute("frameref-child3")
                    local c4 = arenaHeader:GetAttribute("frameref-child4")
                    local c5 = arenaHeader:GetAttribute("frameref-child5")
                    if c1 and c1:IsShown() and c1 ~= self then count = count + 1 end
                    if c2 and c2:IsShown() and c2 ~= self then count = count + 1 end
                    if c3 and c3:IsShown() and c3 ~= self then count = count + 1 end
                    if c4 and c4:IsShown() and c4 ~= self then count = count + 1 end
                    if c5 and c5:IsShown() and c5 ~= self then count = count + 1 end
                    
                    arenaHeader:SetAttribute("childCount", count)
                    
                    local v = arenaHeader:GetAttribute("triggerposition") or 0
                    arenaHeader:SetAttribute("triggerposition", v + 1)
                end
            ]])
            
            if DF:DebugActive("HEADERS") then
                headerDebug("Hooked arena child", i, "for repositioning:", child:GetName())
            end
        end
    end
    






    headerDebug("Arena children hooked for repositioning")
end












function DF:DumpHeaderInfo()
    local o = DF:Out("Headers", "state dump")

    o:Section("Group status")
    print("  IsInRaid:", IsInRaid() and "true" or "false")
    print("  IsInGroup:", IsInGroup() and "true" or "false")
    print("  GetNumGroupMembers:", GetNumGroupMembers())
    

    o:Section("Init state")
    print("  headersCreated:", DF.headersCreated and "true" or "false")
    print("  headersInitialized:", DF.headersInitialized and "true" or "false")
    print("  partyChildrenHooked:", DF.partyChildrenHooked and "true" or "false")
    print("  pendingHeaderSettingsApply:", DF.pendingHeaderSettingsApply and "true" or "false")
    

    o:Section("Containers")
    print("  partyContainer:", DF.partyContainer and (DF.partyContainer:IsShown() and "VISIBLE" or "hidden") or "nil")
    print("  raidContainer:", DF.raidContainer and (DF.raidContainer:IsShown() and "VISIBLE" or "hidden") or "nil")
    

    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    o:Section("Party settings")
    print("  growDirection:", db.growDirection or "nil")
    print("  growthAnchor:", db.growthAnchor or "nil")
    print("  sortSelfPosition:", db.sortSelfPosition or "nil")
    print("  sortEnabled:", db.sortEnabled and "true" or "false")
    o:Section("Raid settings")
    print("  raidUseGroups:", raidDb.raidUseGroups and "true" or "false")




    print("  raidEnabled:", (DF.db and DF.db.raidEnabled ~= false) and "true" or "false")
    print("  sortEnabled:", raidDb.sortEnabled and "true" or "false")
    print("  sortSelfPosition:", raidDb.sortSelfPosition or "nil")
    print("  sortSeparateMeleeRanged:", raidDb.sortSeparateMeleeRanged and "true" or "false")
    print("  sortByClass:", raidDb.sortByClass and "true" or "false")
    print("  sortAlphabetical:", tostring(raidDb.sortAlphabetical))
    
    if DF.partyHeader then
        print("Party Header:", DF.partyHeader:GetName())
        print("  showPlayer:", DF.partyHeader:GetAttribute("showPlayer") and "true" or "false")
        print("  showSolo:", DF.partyHeader:GetAttribute("showSolo") and "true" or "false")
        print("  sortMethod:", DF.partyHeader:GetAttribute("sortMethod") or "nil")
        print("  nameList:", DF.partyHeader:GetAttribute("nameList") or "nil")
        

        print("  Positioning Debug:")
        print("    selfCentering:", DF.partyHeader:GetAttribute("selfCentering") and "true" or "false")
        print("    extraFrameCount:", DF.partyHeader:GetAttribute("extraFrameCount") or "nil")
        print("    childCount (attr):", DF.partyHeader:GetAttribute("childCount") or "nil")
        print("    debugChildCount:", DF.partyHeader:GetAttribute("debugChildCount") or "nil")
        print("    debugExtraCount:", DF.partyHeader:GetAttribute("debugExtraCount") or "nil")
        print("    debugTotalCount:", DF.partyHeader:GetAttribute("debugTotalCount") or "nil")
        print("    debugTotalSize:", DF.partyHeader:GetAttribute("debugTotalSize") or "nil")
        print("    debugOffsetX:", DF.partyHeader:GetAttribute("debugOffsetX") or "nil")
        print("    debugOffsetY:", DF.partyHeader:GetAttribute("debugOffsetY") or "nil")
        print("    debugSkipped:", DF.partyHeader:GetAttribute("debugSkipped") or "nil")
        print("    frameWidth:", DF.partyHeader:GetAttribute("frameWidth") or "nil")
        print("    frameHeight:", DF.partyHeader:GetAttribute("frameHeight") or "nil")
        print("    spacing:", DF.partyHeader:GetAttribute("spacing") or "nil")
        print("    horizontal:", DF.partyHeader:GetAttribute("horizontal") and "true" or "false")
        
        local visibleCount = 0
        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child then
                local isShown = child:IsShown()
                if isShown then visibleCount = visibleCount + 1 end
                print("  Child " .. i .. ":", child:GetName(), "Unit:", child:GetAttribute("unit") or "none", "Shown:", isShown and "yes" or "no")
            end
        end
        print("  Visible children:", visibleCount)
    end
    
    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        local count = 0
        local visCount = 0
        for i = 1, 40 do
            local child = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if child then
                count = count + 1
                if child:IsShown() then visCount = visCount + 1 end
            end
        end
        print("Raid Combined Header:", DF.FlatRaidFrames.header:IsShown() and "VISIBLE" or "hidden", count .. " children (" .. visCount .. " visible)")
    else
        print("Raid Combined Header: nil")
    end
    
    if DF.raidSeparatedHeaders then
        for g = 1, 8 do
            local header = DF.raidSeparatedHeaders[g]
            if header then
                local count = 0
                local visCount = 0
                for i = 1, 5 do
                    local child = header:GetAttribute("child" .. i)
                    if child then
                        count = count + 1
                        if child:IsShown() then visCount = visCount + 1 end
                    end
                end
                if count > 0 or header:IsShown() then
                    print("Raid Group " .. g .. " Header:", header:IsShown() and "VISIBLE" or "hidden", count .. " children (" .. visCount .. " visible)")
                    print("    sortMethod:", header:GetAttribute("sortMethod") or "nil")
                    print("    groupFilter:", header:GetAttribute("groupFilter") or "nil")
                    local nl = header:GetAttribute("nameList")
                    print("    nameList:", nl and (string.len(nl) > 50 and string.sub(nl, 1, 50) .. "..." or nl) or "nil")
                end
            end
        end
    else
        print("  " .. DF.OUT.NEUTRAL .. "Raid separated headers: none|r")
    end

    o:Siblings("headers")
end








function DF:GroupHeadersReady()
    if DF.partyHeader or DF.arenaHeader then return true end
    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then return true end
    if DF.raidSeparatedHeaders and next(DF.raidSeparatedHeaders) then return true end
    return false
end



function DF:ApplyHeaderSettings_Now()
    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "ApplyHeaderSettings: called from\n%s", debugstack(2, 10, 0) or "unknown")
    end
    
    if InCombatLockdown() then

        DF.pendingHeaderSettingsApply = true
        return
    end
    

    if not DF.headersCreated then
        headerDebug("ApplyHeaderSettings skipped - headers not created yet")
        return
    end
    

    if not DF:GroupHeadersReady() then
        headerDebug("ApplyHeaderSettings skipped - no group header exists")
        return
    end
    
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    
    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "ApplyHeaderSettings: raidUseGroups=%s growDirection=%s raidFlatFrameAnchor=%s",
            tostring(raidDb.raidUseGroups), tostring(raidDb.growDirection), tostring(raidDb.raidFlatFrameAnchor))
    end
    

    local horizontal = (db.growDirection == "HORIZONTAL")
    local growFrom = db.growthAnchor or "START"
    local selfPosition = db.sortSelfPosition or "FIRST"
    DF:SetPartyOrientation(horizontal, growFrom, selfPosition)
    



    local raidHorizontal = (raidDb.growDirection == "HORIZONTAL")

    if raidDb.raidUseGroups then

        local raidGrowFrom = raidDb.raidGroupAnchor or "START"
        DF:SetRaidOrientation(false, raidGrowFrom)
    else

        local raidGrowFrom = raidDb.raidFlatFrameAnchor or "START"
        if DF:DebugActive("FLATRAID") then
            DF:Debug("FLATRAID", "ApplyHeaderSettings:   FLAT MODE: SetRaidOrientation(%s, %s)",
                tostring(raidHorizontal), raidGrowFrom)
        end
        DF:SetRaidOrientation(raidHorizontal, raidGrowFrom)
    end


    DF:HookPartyChildrenForRepositioning()













    local contentType = DF.GetContentType and DF:GetContentType()
    if contentType == "arena" then
        return
    end



    if raidDb.raidUseGroups then
        DF:UpdateRaidGroupFrameSizes()
        DF:ApplyRaidGroupSorting()
    else
        DF:UpdateRaidFlatFrameSizes()
        DF:Debug("FLATRAID", "ApplyHeaderSettings:   -> calling ApplyRaidFlatSorting")
        DF:ApplyRaidFlatSorting()
        





    end
    
end








function DF:CreateHeaderFrames()
    if DF.headersCreated then return end
    

    local db = DF:GetDB()
    if db and db.useSecureHeaders == false then
        headerDebug("Secure headers disabled in settings")
        return
    end
    

    DF:CreateContainers()

    if DF.db and DF.db.partyEnabled ~= false then
        DF:CreatePartyHeader()

        DF:CreateArenaHeader()
    end

    if DF.db and DF.db.raidEnabled ~= false then
        DF:CreateRaidHeaders()
    end
    

    if not InCombatLockdown() then
        DF:InitSecurePositioning()
    else
        DF.pendingSecurePositioningInit = true
    end
    
    DF.headersCreated = true
end


function DF:FinalizeHeaderInit()
    if DF.headersInitialized then return end
    if not DF.headersCreated then return end
    
    if InCombatLockdown() then
        DF.pendingHeaderFinalize = true
        return
    end
    


    if DF.container then
        DF.container:Show()
    end
    

    if DF.pendingSecurePositioningInit then
        DF:InitSecurePositioning()
        DF.pendingSecurePositioningInit = false
    end
    




    DF:ApplyHeaderSettings_Now()










    DF:UpdateHeaderVisibility()

    DF.headersInitialized = true
    





    DF.initialized = true


    if DF.UpdateAllMissingBuffIcons then
        DF:UpdateAllMissingBuffIcons()
    end
    

    if DF.InitTargetedSpells then
        DF:InitTargetedSpells()
    end
    

    if DF.RegisterClickCastFrames then
        DF:RegisterClickCastFrames()
    end
    




    DF:ApplyPartyGroupSorting()
    local db = DF:GetRaidDB()
    if db.raidUseGroups then
        DF:ApplyRaidGroupSorting()
    else
        DF:ApplyRaidFlatSorting()
    end
    

    if DF.UpdateRaidGroupLabels then
        DF:UpdateRaidGroupLabels()
    end
    




    DF:RefreshAllHeaderChildFrames()
end






function DF:RefreshAllHeaderChildFrames()
    local function RefreshFrame(frame)
        if not frame then return end
        if not frame.dfIsHeaderChild then return end
        if not frame.unit then return end
        if not frame:IsVisible() then return end
        

        if DF.UpdateUnitFrame then
            DF:UpdateUnitFrame(frame)
        end
        

        if DF.UpdateAuras then
            DF:UpdateAuras(frame)
        end
        

        if DF.UpdateRoleIcon then
            DF:UpdateRoleIcon(frame)
        end
        

        if DF.UpdateAbsorb then
            DF:UpdateAbsorb(frame)
        end
        if DF.UpdateHealAbsorb then
            DF:UpdateHealAbsorb(frame)
        end
        

        if DF.UpdateRaidTargetIcon then
            DF:UpdateRaidTargetIcon(frame)
        end
        

        if DF.UpdateReadyCheckIcon then
            DF:UpdateReadyCheckIcon(frame)
        end
        

        if DF.UpdateLeaderIcon then
            DF:UpdateLeaderIcon(frame)
        end
        

        if DF.UpdateDispelOverlay then
            DF:UpdateDispelOverlay(frame)
        end
        

        if DF.UpdateMissingBuffIcon then
            DF:UpdateMissingBuffIcon(frame)
        end
        

        if DF.UpdateExternalDefIcon then
            DF:UpdateExternalDefIcon(frame)
        end
        

        if DF.UpdateHighlights then
            DF:UpdateHighlights(frame)
        end
    end
    

    if DF.partyHeader then
        for i = 1, 5 do
            local child = DF.partyHeader:GetAttribute("child" .. i)
            if child then
                RefreshFrame(child)
            end
        end
    end
    

    if DF.arenaHeader then
        for i = 1, 40 do
            local child = DF.arenaHeader:GetAttribute("child" .. i)
            if child then
                RefreshFrame(child)
            end
        end
    end
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        for i = 1, 40 do
            local child = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if child then
                RefreshFrame(child)
            end
        end
    end
    

    if DF.raidSeparatedHeaders then
        for g = 1, 8 do
            local header = DF.raidSeparatedHeaders[g]
            if header then
                for i = 1, 5 do
                    local child = header:GetAttribute("child" .. i)
                    if child then
                        RefreshFrame(child)
                    end
                end
            end
        end
    end
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        for i = 1, 40 do
            local child = DF.FlatRaidFrames.header:GetAttribute("child" .. i)
            if child then
                RefreshFrame(child)
            end
        end
    end
    




    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(RefreshFrame)
    end
end


local headerEventFrame = CreateFrame("Frame")
headerEventFrame:RegisterEvent("ADDON_LOADED")
headerEventFrame:RegisterEvent("PLAYER_LOGIN")
headerEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
headerEventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
headerEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
headerEventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
headerEventFrame:RegisterEvent("ARENA_PREP_OPPONENT_SPECIALIZATIONS")

headerEventFrame:SetScript("OnEvent", function(self, event, arg1, arg2)
    



    if event == "ADDON_LOADED" and arg1 == "DandersFrames" then
        DF:CreateHeaderFrames()
        


        if UnitExists("player") then

            DF:FinalizeHeaderInit()
        end
        return
    end
    

    if event == "PLAYER_LOGIN" then


        if not DF.headersInitialized then
            C_Timer.After(0.3, function()
                DF:FinalizeHeaderInit()
            end)
        end
        return
    end
    

    if event == "PLAYER_REGEN_ENABLED" then

        if DF.pendingHeaderFinalize then
            DF.pendingHeaderFinalize = false
            DF:FinalizeHeaderInit()
        end
        

        if DF.pendingHeaderSettingsApply then
            DF.pendingHeaderSettingsApply = false
            local raidDb = DF:GetRaidDB()
            local contentType = DF.GetContentType and DF:GetContentType()



            local isFlatRaid = IsInRaid() and not raidDb.raidUseGroups and contentType ~= "arena"
            if not isFlatRaid then

                DF:UpdateHeaderVisibility()
                DF:ApplyHeaderSettings()
            end
        end
        

        if DF.pendingSecurePositioningInit and DF.headersCreated then
            DF.pendingSecurePositioningInit = false
            DF:InitSecurePositioning()
        end
        

        if DF.pendingRaidPositionHandler then
            DF.pendingRaidPositionHandler = false
            DF:CreateRaidPositionHandler()
        end
        

        if DF.pendingRaidPositionTrigger then
            DF.pendingRaidPositionTrigger = false
            DF:TriggerRaidPosition()
        end
        

        if DF.pendingPlayerGroupUpdate then
            DF.pendingPlayerGroupUpdate = false
            DF:UpdatePlayerGroupTracking()
        end
        

        if DF.pendingGroupOrderUpdate then
            DF.pendingGroupOrderUpdate = false
            DF:UpdateRaidGroupOrderAttributes()
        end
        

        if DF.pendingRaidHide and not IsInRaid() then
            DF.pendingRaidHide = false
            if DF.raidContainer then
                DF.raidContainer:Hide()
            end
            if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
                DF.FlatRaidFrames.header:Hide()
            end
            for i = 1, 8 do
                if DF.raidSeparatedHeaders and DF.raidSeparatedHeaders[i] then
                    DF.raidSeparatedHeaders[i]:Hide()
                end
            end
        end
        

        if DF.pendingSortingUpdate then
            DF.pendingSortingUpdate = false
            headerDebug("Applying queued sorting update after combat")







            if not DF:IsFrameSortActive() then
                DF:ProcessRosterUpdate()
            end



            if DF.RefreshLiveFrames then
                DF:RefreshLiveFrames()
            end
        end
        







        DF:RebuildUnitFrameMap()
        
        return
    end
    




    if event == "ARENA_PREP_OPPONENT_SPECIALIZATIONS" then
        if not DF.headersInitialized then return end
        local contentType = DF:GetContentType()
        if contentType == "arena" and DF.arenaHeader and not DF.arenaHeader:IsShown() then
            if not InCombatLockdown() then
                DF:UpdateHeaderVisibility()

                DF.arenaHeader:SetAttribute("nameList", nil)
                DF.arenaHeader:SetAttribute("groupBy", nil)
                DF.arenaHeader:SetAttribute("groupingOrder", nil)
                DF.arenaHeader:SetAttribute("groupFilter", nil)
                DF.arenaHeader:SetAttribute("roleFilter", nil)
                DF.arenaHeader:SetAttribute("strictFiltering", nil)
                DF.arenaHeader:SetAttribute("sortMethod", "INDEX")
                DF:RebuildUnitFrameMap()
                if DF.RefreshLiveFrames then
                    DF:RefreshLiveFrames()
                end
                QueueRosterUpdate()
                headerDebug("ARENA_PREP: corrected header visibility")
            else
                DF.pendingVisibilityUpdate = true
                DF.pendingSortingUpdate = true
            end
        end
        return
    end
    







    if event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        if DF:DebugActive("ROSTER") then
            DF:Debug("ROSTER", "EVENT: %s, members=%d, inRaid=%s, combat=%s",
                event, GetNumGroupMembers(), tostring(IsInRaid()), tostring(InCombatLockdown()))
        end
        DF:RosterDebugEvent("Headers.lua:" .. event)
        

        if not DF.headersInitialized then return end








        if event == "GROUP_ROSTER_UPDATE" and IsInRaid() and not InCombatLockdown()
            and DF.partyHeader and DF.partyHeader:IsShown()
            and not (DF.testMode or DF.raidTestMode) then
            local contentType = DF.GetContentType and DF:GetContentType()
            if contentType ~= "arena" then
                DF.partyHeader:Hide()
                DF:Debug("VISIBILITY", "raid formed: party header hidden in the roster event")
            end
        end





        if event == "PLAYER_ENTERING_WORLD" and arg2 then
            DF.useContentTypeFallback = true
        end
        



        if event == "PLAYER_ENTERING_WORLD" and (DF.testMode or DF.raidTestMode) then
            if DF.testMode then
                DF.testMode = false







                if DF.ClearTestModeOwners then DF:ClearTestModeOwners("party") end
                DF:StopTestAnimation()
                if DF.testPartyFrames then
                    for i = 0, 4 do
                        local frame = DF.testPartyFrames[i]
                        if frame then frame:Hide() end
                    end
                end
                if DF.testPartyContainer then DF.testPartyContainer:Hide() end
            end
            if DF.raidTestMode then
                DF.raidTestMode = false

                if DF.ClearTestModeOwners then DF:ClearTestModeOwners("raid") end
                DF:StopTestAnimation()
                if DF.testRaidContainer then DF.testRaidContainer:Hide() end
            end




            if DF.TeardownTestModeEngines then DF:TeardownTestModeEngines() end





            if DF.TeardownTestFrameVisuals then DF:TeardownTestFrameVisuals() end

            if not InCombatLockdown() and DF.testModeStateDriversActive then
                DF:ClearTestModeStateDrivers()
            end
            DF.testModeInterruptedByCombat = false

            if DF.GUI then
                if DF.GUI.UpdateTestButtonState then DF.GUI.UpdateTestButtonState() end
                if DF.GUI.UpdateLockButtonState then DF.GUI.UpdateLockButtonState() end
            end

            if DF.TestPanel and DF.TestPanel:IsShown() then
                DF.TestPanel:Hide()
            end
        end
        

        if InCombatLockdown() then

            local contentType = DF:GetContentType()
            if contentType == "arena" then

                DF.pendingSortingUpdate = true
            else

                local raidDb = DF:GetRaidDB()
                if IsInRaid() and raidDb and not raidDb.raidUseGroups then
                    DF.pendingFlatLayoutRefresh = true
                else
                    DF.pendingHeaderSettingsApply = true
                end
            end


            if DF.UpdateHeaderVisibility then
                DF:UpdateHeaderVisibility()
            end

            if IsInRaid() and DF.UpdateRaidGroupLabels then
                C_Timer.After(0.1, function()
                    if DF.UpdateRaidGroupLabels then
                        DF:UpdateRaidGroupLabels()
                    end
                end)
            end
            return
        end
        


        if event == "GROUP_ROSTER_UPDATE" or event == "ZONE_CHANGED_NEW_AREA" then
            QueueRosterUpdate()
            return
        end
        

        gruEventCount = 0
        local isInInstance, instanceType = IsInInstance()
        if DF:DebugActive("ROSTER") then
            DF:Debug("ROSTER", "PEW: isInitialLogin=%s, isReload=%s, inRaid=%s, inGroup=%s, members=%d, inInstance=%s, instanceType=%s",
                tostring(arg1), tostring(arg2), tostring(IsInRaid()), tostring(IsInGroup()),
                GetNumGroupMembers(), tostring(isInInstance), tostring(instanceType or "nil"))
        end




        

        wipe(unitGuidCache)
        


        wipe(rosterMembershipCache)
        lastRosterCount = 0




        if DF._lastGroupSortKey then wipe(DF._lastGroupSortKey) end

        lastLayoutHorizontal = nil
        lastLayoutSpacing = nil
        









        DF.lastMapRebuild = nil


        if DF.WipePhasedCache then DF:WipePhasedCache() end




        DF.followerRecheckCount = 0
        if followerRecheckTimer then
            followerRecheckTimer:Cancel()
            followerRecheckTimer = nil
        end
        





        DF:Debug("ROSTER", "PEW: calling UpdateHeaderVisibility()")
        DF:UpdateHeaderVisibility()
        DF:Debug("ROSTER", "PEW: UpdateHeaderVisibility() complete, calling ApplyHeaderSettings()")











        local contentType = DF:GetContentType()
        if contentType == "arena" and DF.arenaHeader and not InCombatLockdown() then
            DF.arenaHeader:SetAttribute("nameList", nil)
            DF.arenaHeader:SetAttribute("groupBy", nil)
            DF.arenaHeader:SetAttribute("groupingOrder", nil)
            DF.arenaHeader:SetAttribute("groupFilter", nil)
            DF.arenaHeader:SetAttribute("roleFilter", nil)
            DF.arenaHeader:SetAttribute("strictFiltering", nil)
            DF.arenaHeader:SetAttribute("sortMethod", "INDEX")
        end
        




        DF:ApplyHeaderSettings_Now()
        DF:Debug("ROSTER", "PEW: ApplyHeaderSettings() complete")






        DF:RebuildUnitFrameMap()
        if DF:DebugActive("ROSTER") then
            DF:Debug("ROSTER", "PEW: initial RebuildUnitFrameMap done, mapSize=%d", DF.unitFrameMap and DF:CountUnitFrameMap() or -1)
        end
        



        C_Timer.After(0.1, function()


            if DF:DebugActive("ROSTER") then
                DF:Debug("ROSTER", "PEW +0.1s: rebuilding unitFrameMap, members=%d, GRUs so far=%d", GetNumGroupMembers(), gruEventCount)
            end
            DF:RebuildUnitFrameMap()
            if DF:DebugActive("ROSTER") then
                DF:Debug("ROSTER", "PEW +0.1s: mapSize=%d", DF.unitFrameMap and DF:CountUnitFrameMap() or -1)
            end
            if DF.RefreshLiveFrames then
                DF:RefreshLiveFrames()
            end






            if not IsInRaid() and IsInGroup() and GetNumGroupMembers() < 5 and not InCombatLockdown() then
                if DF:DebugActive("ROSTER") then
                    DF:Debug("ROSTER", "PEW: incomplete party (%d members), scheduling follower recheck", GetNumGroupMembers())
                end

                C_Timer.After(FOLLOWER_RECHECK_DELAY, function()
                    if not InCombatLockdown() and IsInGroup() and GetNumGroupMembers() < 5 then
                        if DF:DebugActive("ROSTER") then
                            DF:Debug("ROSTER", "PEW follower recheck — group has %d members", GetNumGroupMembers())
                        end
                        rosterMembershipCache = {}
                        lastRosterCount = 0
                        QueueRosterUpdate()
                    end
                end)
            end
        end)





        if IsInRaid() then
            C_Timer.After(1.0, function()
                if InCombatLockdown() then
                    DF:Debug("ROSTER", "PEW +1.0s: skipped (combat lockdown)")
                    return
                end
                if DF:DebugActive("ROSTER") then
                    DF:Debug("ROSTER", "PEW +1.0s: rebuilding unitFrameMap, members=%d, GRUs so far=%d", GetNumGroupMembers(), gruEventCount)
                end
                DF:RebuildUnitFrameMap()
                if DF:DebugActive("ROSTER") then
                    DF:Debug("ROSTER", "PEW +1.0s: mapSize=%d", DF.unitFrameMap and DF:CountUnitFrameMap() or -1)
                end
                if DF.RefreshLiveFrames then
                    DF:RefreshLiveFrames()
                end
            end)
        end








        local function ArenaDetectionRetry()
            if not DF.headersInitialized then return end
            local ct = DF:GetContentType()
            if ct == "arena" and DF.arenaHeader and not DF.arenaHeader:IsShown() then
                if not InCombatLockdown() then
                    DF:UpdateHeaderVisibility()

                    DF.arenaHeader:SetAttribute("nameList", nil)
                    DF.arenaHeader:SetAttribute("groupBy", nil)
                    DF.arenaHeader:SetAttribute("groupingOrder", nil)
                    DF.arenaHeader:SetAttribute("groupFilter", nil)
                    DF.arenaHeader:SetAttribute("roleFilter", nil)
                    DF.arenaHeader:SetAttribute("strictFiltering", nil)
                    DF.arenaHeader:SetAttribute("sortMethod", "INDEX")
                    DF:RebuildUnitFrameMap()
                    if DF.RefreshLiveFrames then
                        DF:RefreshLiveFrames()
                    end

                    QueueRosterUpdate()
                    headerDebug("Arena detection retry: corrected header visibility")
                else

                    DF.pendingVisibilityUpdate = true
                    DF.pendingSortingUpdate = true
                end
            end
        end
        C_Timer.After(0.5, ArenaDetectionRetry)
        C_Timer.After(1.5, ArenaDetectionRetry)
        
        return
    end
end)







function DF:RefreshMainFrameSorting()
    if InCombatLockdown() then



        DF.pendingSortingUpdate = true
        return
    end




    local contentType = DF.GetContentType and DF:GetContentType()
    if contentType == "arena" then return end
    if DF.ApplyPartyGroupSorting then DF:ApplyPartyGroupSorting() end
    if not IsInRaid() then return end
    local rdb = DF.GetRaidDB and DF:GetRaidDB()
    if rdb and rdb.raidUseGroups then
        if DF.ApplyRaidGroupSorting then DF:ApplyRaidGroupSorting() end
    elseif DF.ApplyRaidFlatSorting then
        DF:ApplyRaidFlatSorting()
    end
end

function DF:ProcessRosterUpdate()
    DF:RosterDebugEvent("Headers.lua:ProcessRosterUpdate")


    DF:InvalidatePinnedUnitCache()
    local numGroup = GetNumGroupMembers()
    local inRaid = IsInRaid()
    if DF:DebugActive("ROSTER") then
        DF:Debug("ROSTER", "ProcessRosterUpdate: %d members, inRaid=%s", numGroup, tostring(inRaid))
    end




    if DF.raidContainer and DF.Debug then
        local rdb = DF:GetRaidDB()
        local activeAuto = (DF.AutoProfilesUI and DF.AutoProfilesUI.activeRuntimeProfile
            and DF.AutoProfilesUI.activeRuntimeProfile.name) or "none"
        if DF:DebugActive("RAIDPOS") then
            DF:Debug("RAIDPOS", "ProcessRosterUpdate ENTRY: members=%d inRaid=%s anchor=(%.1f,%.1f) scale=%.3f autoProfile=%s",
                numGroup, tostring(inRaid),
                rdb and rdb.raidAnchorX or 0, rdb and rdb.raidAnchorY or 0,
                rdb and rdb.frameScale or 1.0, activeAuto)
        end
    end



    if DF.ClearRangeCache then
        DF:ClearRangeCache()
    end






    if DF.UpdateLeaderIcon then
        local function refreshLeader(frame)
            if frame.dfIsHeaderChild and frame.unit then
                DF:UpdateLeaderIcon(frame)
            end
        end
        DF:IteratePartyFrames(refreshLeader)
        DF:IterateRaidFrames(refreshLeader)
        if IteratePinnedFrames then
            IteratePinnedFrames(function(frame)
                if frame.unit then
                    DF:UpdateLeaderIcon(frame)
                end
            end)
        end
    end





    if DF.UpdateName then
        local function refreshName(frame)
            if frame.unit then
                DF:UpdateName(frame)

                DF:UpdateFrameBorderUnitColor(frame)



                if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "name") end
            end
        end
        DF:IteratePartyFrames(refreshName)
        DF:IterateRaidFrames(refreshName)
        if IteratePinnedFrames then
            IteratePinnedFrames(refreshName)
        end
    end

    local raidDb = DF:GetRaidDB()
    

    local contentType = DF:GetContentType()
    local inArena = (contentType == "arena")
    

    if inArena then
        DF:Debug("ROSTER", "  Path: ARENA")

        DF:UpdateHeaderVisibility()
        

        if InCombatLockdown() then
            DF.pendingSortingUpdate = true
            headerDebug("Arena sorting update queued (combat lockdown)")
            return
        end
        


        if DF.arenaHeader then
            DF:ApplyArenaHeaderSorting()
        end
        
        return
    end
    

    if IsInRaid() and not raidDb.raidUseGroups then
        DF:Debug("ROSTER", "  Path: FLAT RAID")

        if InCombatLockdown() then
            DF:Debug("ROSTER", "  Deferred: combat lockdown (pendingFlatLayoutRefresh)")
            DF.pendingFlatLayoutRefresh = true
            return
        end


        DF:UpdateHeaderVisibility(true)

        if not HasRosterMembershipChanged() then
            DF:Debug("ROSTER", "  Flat raid: roster unchanged, skipping sorting")



            DF:RebuildUnitFrameMap()
            return
        end
        


        DF:Debug("ROSTER", "  Flat raid: roster changed, applying sorting")
        DF:ApplyRaidFlatSorting()
        

        if DF.UpdateRestedIndicator then
            DF:UpdateRestedIndicator()
        end
        
        if DF.UpdateDefaultPlayerFrame then
            DF:UpdateDefaultPlayerFrame()
        end
        
        return
    end
    





    DF:Debug("ROSTER", "  Path: PARTY/GROUPED RAID (skipRaidReposition=true)")
    DF:UpdateHeaderVisibility(true)
    

    if IsInRaid() and not inArena and raidDb.raidPlayerGroupFirst then
        DF:UpdatePlayerGroupTracking()
    end
    


    local groupedHeadersEmpty = false
    if IsInRaid() and raidDb and raidDb.raidUseGroups and DF.raidPositionHandler then
        local totalCount = 0
        for i = 1, 8 do
            totalCount = totalCount + (DF.raidPositionHandler:GetAttribute("group" .. i .. "count") or 0)
        end
        if totalCount == 0 and GetNumGroupMembers() > 0 then
            groupedHeadersEmpty = true
            DF:Debug("ROSTER", "  Grouped headers empty despite active raid — forcing sort")
        end
    end




    if not groupedHeadersEmpty and not HasRosterMembershipChanged() then
        DF:Debug("ROSTER", "  Roster unchanged — skipping sorting, rebuilding unitFrameMap")



        DF:RebuildUnitFrameMap()



        if DF.raidPositionHandler then
            DF.raidPositionHandler:SetAttribute("suppressreposition", 0)
        end



        if IsInRaid() and raidDb and raidDb.raidUseGroups then
            DF:TriggerRaidPosition()

            C_Timer.After(0.05, function()
                if not InCombatLockdown() then
                    DF:TriggerRaidPosition()
                end
            end)
        end
        return
    end

    DF:Debug("ROSTER", "  Roster CHANGED — applying sorting")



    if InCombatLockdown() then
        DF.pendingSortingUpdate = true



        InvalidateRosterSnapshot()
        headerDebug("Sorting update queued (combat lockdown)")
        return
    end
    
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    


    if DF.partyHeader then
        DF:ApplyPartyGroupSorting()
    end
    

    if IsInRaid() and not inArena then

        if raidDb.raidUseGroups then
            DF:Debug("ROSTER", "  Applying grouped raid sorting")
            DF:ApplyRaidGroupSorting()
        else
            DF:Debug("ROSTER", "  Applying flat raid sorting")
            DF:ApplyRaidFlatSorting()
        end
        





        if DF.UpdateRaidGroupLabels then
            C_Timer.After(0.1, function()
                if DF.UpdateRaidGroupLabels then
                    DF:UpdateRaidGroupLabels()
                end
            end)
        end
    end
    

    if DF.UpdateRestedIndicator then
        DF:UpdateRestedIndicator()
    end
    

    if DF.UpdateDefaultPlayerFrame then
        DF:UpdateDefaultPlayerFrame()
    end
    


    if db.petEnabled and DF.UpdateAllPetFrames then
        DF:UpdateAllPetFrames()
    end
    if raidDb.petEnabled and DF.UpdateAllRaidPetFrames then
        DF:UpdateAllRaidPetFrames()
    end



    if DF.UpdateSummonIcon and DF.IterateAllFrames then
        DF:IterateAllFrames(function(frame)
            if frame and frame.unit then
                DF:UpdateSummonIcon(frame)
            end
        end)

        IteratePinnedFrames(function(frame)
            if frame and frame.unit then
                DF:UpdateSummonIcon(frame)
            end
        end)
    end










    if not IsInRaid() and IsInGroup() then
        local groupSize = GetNumGroupMembers()
        if groupSize < 5 then

            if followerRecheckTimer then
                followerRecheckTimer:Cancel()
                followerRecheckTimer = nil
            end

            local retryCount = (DF.followerRecheckCount or 0) + 1
            DF.followerRecheckCount = retryCount
            if retryCount <= FOLLOWER_RECHECK_MAX then
                followerRecheckTimer = C_Timer.NewTimer(FOLLOWER_RECHECK_DELAY, function()
                    followerRecheckTimer = nil
                    if not InCombatLockdown() and IsInGroup() and GetNumGroupMembers() < 5 then
                        if DF:DebugActive("ROSTER") then
                            DF:Debug("ROSTER", "Follower dungeon recheck %d/%d — group has %d members", retryCount, FOLLOWER_RECHECK_MAX, GetNumGroupMembers())
                        end

                        rosterMembershipCache = {}
                        lastRosterCount = 0
                        QueueRosterUpdate()
                    end
                end)
            end
        else

            DF.followerRecheckCount = 0
            if followerRecheckTimer then
                followerRecheckTimer:Cancel()
                followerRecheckTimer = nil
            end
        end
    end

    headerDebug("Roster update processed")
end



function DF:ProcessRoleUpdate()
    DF:RosterDebugEvent("Headers.lua:ProcessRoleUpdate")
    
    if not DF.UpdateRoleIcon then return end
    
    local function updateFrameRole(frame)
        if not frame.dfIsHeaderChild or not frame.unit or not frame:IsVisible() then
            return
        end
        
        local unit = frame.unit




        local newRole = DF:GetRoleIconRole(unit)
        local oldRole = unitRoleCache[unit]
        

        if newRole ~= oldRole then
            unitRoleCache[unit] = newRole
            DF:UpdateRoleIcon(frame, "headerChild-cached")
            DF:RosterDebugCount("UpdateRoleIcon:ROLE_CHANGED")
        else
            DF:RosterDebugCount("UpdateRoleIcon:ROLE_SAME-skipped")
        end
    end
    
    DF:IteratePartyFrames(updateFrameRole)
    DF:IterateRaidFrames(updateFrameRole)
end









local headerChildEventFrame = CreateFrame("Frame")

headerChildEventFrame:RegisterEvent("UNIT_HEALTH")
headerChildEventFrame:RegisterEvent("UNIT_MAXHEALTH")
headerChildEventFrame:RegisterEvent("UNIT_NAME_UPDATE")
headerChildEventFrame:RegisterEvent("UNIT_LEVEL")
headerChildEventFrame:RegisterEvent("UNIT_POWER_UPDATE")
headerChildEventFrame:RegisterEvent("UNIT_MAXPOWER")
headerChildEventFrame:RegisterEvent("UNIT_DISPLAYPOWER")
headerChildEventFrame:RegisterEvent("UNIT_CONNECTION")

headerChildEventFrame:RegisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
headerChildEventFrame:RegisterEvent("UNIT_HEAL_ABSORB_AMOUNT_CHANGED")
headerChildEventFrame:RegisterEvent("UNIT_HEAL_PREDICTION")

headerChildEventFrame:RegisterEvent("INCOMING_SUMMON_CHANGED")
headerChildEventFrame:RegisterEvent("INCOMING_RESURRECT_CHANGED")
headerChildEventFrame:RegisterEvent("UNIT_PHASE")
headerChildEventFrame:RegisterEvent("UNIT_FLAGS")
headerChildEventFrame:RegisterEvent("UNIT_OTHER_PARTY_CHANGED")
headerChildEventFrame:RegisterEvent("UNIT_ENTERED_VEHICLE")
headerChildEventFrame:RegisterEvent("UNIT_EXITED_VEHICLE")
headerChildEventFrame:RegisterEvent("PLAYER_FLAGS_CHANGED")

headerChildEventFrame:RegisterEvent("RAID_TARGET_UPDATE")
headerChildEventFrame:RegisterEvent("PLAYER_ROLES_ASSIGNED")
headerChildEventFrame:RegisterEvent("READY_CHECK")
headerChildEventFrame:RegisterEvent("READY_CHECK_CONFIRM")
headerChildEventFrame:RegisterEvent("READY_CHECK_FINISHED")
headerChildEventFrame:RegisterEvent("PARTY_LEADER_CHANGED")














IteratePinnedFrames = function(callback)
    if not DF.PinnedFrames or not DF.PinnedFrames.initialized then
        return
    end
    if DF.PinnedFrames.headers then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local header = DF.PinnedFrames.headers[setIndex]
            if header and header:IsShown() then
                for i = 1, 40 do
                    local child = header:GetAttribute("child" .. i)
                    if child and child:IsVisible() then
                        if callback(child) then return end
                    end
                end
            end
        end
    end
    if DF.PinnedFrames.bossFrames then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local frames = DF.PinnedFrames.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    local f = frames[i]
                    if f and f:IsShown() and f.unit then
                        if callback(f) then return end
                    end
                end
            end
        end
    end
end




DF.IteratePinnedFrames = IteratePinnedFrames











local CHILD_ATTR = DF.CHILD_ATTR







local pinnedUnitCache = {}
local pinnedUnitCacheTime = 0
function DF:InvalidatePinnedUnitCache()
    if next(pinnedUnitCache) then wipe(pinnedUnitCache) end
end

local function ScanPinnedFrameForUnit(unit)
    if not DF.PinnedFrames or not DF.PinnedFrames.initialized then
        return nil
    end

    if DF.PinnedFrames.headers then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local header = DF.PinnedFrames.headers[setIndex]
            if header and header:IsShown() then
                for i = 1, 40 do
                    local child = header:GetAttribute(CHILD_ATTR[i])
                    if child and child:IsVisible() and child.unit == unit then
                        return child
                    end
                end
            end
        end
    end

    if DF.PinnedFrames.bossFrames then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local frames = DF.PinnedFrames.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    local f = frames[i]
                    if f and f:IsVisible() and f.unit == unit then
                        return f
                    end
                end
            end
        end
    end
    return nil
end

local function FindPinnedFrameForUnit(unit)
    if not DF.PinnedFrames or not DF.PinnedFrames.initialized then
        return nil
    end
    local now = GetTime()
    if now - pinnedUnitCacheTime > 1.0 then
        if next(pinnedUnitCache) then wipe(pinnedUnitCache) end
        pinnedUnitCacheTime = now
    end
    local cached = pinnedUnitCache[unit]
    if cached ~= nil then
        if cached == false then return nil end


        if cached:IsVisible() and cached.unit == unit then return cached end
    end
    local frame = ScanPinnedFrameForUnit(unit)
    pinnedUnitCache[unit] = frame or false
    return frame
end






local function tdRefresh(frame, pinnedFrame, hint)
    if not DF.UpdateTextDesigner then return end
    if frame then DF:UpdateTextDesigner(frame, hint) end
    if pinnedFrame then DF:UpdateTextDesigner(pinnedFrame, hint) end
end










local function GetMappedFrame(unit)
    local frame = unitFrameMap[unit]
    if frame and IsMapFrameUsable(frame) then return frame end
    if unit == "player" or unit:find("^party%d") or unit:find("^raid%d") then
        local now = GetTime()
        if not DF.lastMapRebuild or (now - DF.lastMapRebuild) > 1.0 then
            DF.lastMapRebuild = now
            DF:RebuildUnitFrameMap()
            frame = unitFrameMap[unit]
        end
    end
    return frame
end

headerChildEventFrame:SetScript("OnEvent", function(self, event, arg1)

    if not DF.headersInitialized then return end




    if type(arg1) == "string" and arg1:find("^nameplate") then return end
    




    

    if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
        local unit = arg1
        if unit then


            local frame = GetMappedFrame(unit)

            if frame and frame.dfEventsEnabled ~= false then
                if DF.UpdateHealthFast then
                    DF:UpdateHealthFast(frame)
                end
            end
            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame and pinnedFrame.dfEventsEnabled ~= false then
                if DF.UpdateHealthFast then
                    DF:UpdateHealthFast(pinnedFrame)
                end
            end
            tdRefresh(frame, pinnedFrame, "health")
        end
        return
    end
    





    if event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" or event == "UNIT_DISPLAYPOWER" then
        local unit = arg1
        if unit then
            local frame = GetMappedFrame(unit)
            if frame and frame.dfEventsEnabled ~= false then
                if DF.UpdatePower then
                    DF:UpdatePower(frame)
                end
            end
            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame and pinnedFrame.dfEventsEnabled ~= false then
                if DF.UpdatePower then
                    DF:UpdatePower(pinnedFrame)
                end
            end
            tdRefresh(frame, pinnedFrame, "power")
        end
        return
    end
    

    if event == "UNIT_NAME_UPDATE" then
        local unit = arg1
        if unit then




            local frame = GetMappedFrame(unit)



            if frame and frame.dfEventsEnabled ~= false then
                if DF.UpdateName then
                    DF:UpdateName(frame)
                end
                DF:UpdateFrameBorderUnitColor(frame)
            end
            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame and pinnedFrame.dfEventsEnabled ~= false then
                if DF.UpdateName then
                    DF:UpdateName(pinnedFrame)
                end
                DF:UpdateFrameBorderUnitColor(pinnedFrame)
            end
            tdRefresh(frame, pinnedFrame, "name")






            if arenaNameListIncomplete and unit:match("^raid%d")
                and DF.GetContentType and DF:GetContentType() == "arena" then



                arenaSortRetryCount = 0
                ScheduleArenaSortRetry()
            end

            if partyNameListIncomplete and unit:match("^party%d") then
                partySortRetryCount = 0
                SchedulePartySortRetry()
            end
        end
        return
    end




    if event == "UNIT_LEVEL" then
        local unit = arg1
        if unit and DF.UpdateTextDesigner then
            tdRefresh(GetMappedFrame(unit), FindPinnedFrameForUnit(unit), "name")
        end
        return
    end
    

    if event == "UNIT_CONNECTION" then
        local unit = arg1
        if unit then


            local frame = GetMappedFrame(unit)

            if frame and frame.dfEventsEnabled ~= false then
                if DF.UpdateUnitFrame then
                    DF:UpdateUnitFrame(frame)
                end
            end
            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame and pinnedFrame.dfEventsEnabled ~= false then
                if DF.UpdateUnitFrame then
                    DF:UpdateUnitFrame(pinnedFrame)
                end
            end




            tdRefresh(frame, pinnedFrame, "all")





            C_Timer.After(0.5, function()
                if not UnitExists(unit) then return end
                local isConnected = UnitIsConnected(unit)
                local isDead = UnitIsDead(unit) or UnitIsGhost(unit)

                local recheckFrame = unitFrameMap[unit]


                if not recheckFrame or not IsMapFrameUsable(recheckFrame) then
                    DF:RebuildUnitFrameMap()
                    recheckFrame = unitFrameMap[unit]
                end
                if recheckFrame and recheckFrame.dfEventsEnabled ~= false then



                    local frameThinks = recheckFrame.dfLastKnownConnected
                    local stale = (frameThinks == nil) or (isConnected ~= frameThinks)
                    if stale and DF.UpdateUnitFrame then
                        DF:UpdateUnitFrame(recheckFrame)
                        if DF.UpdateTextDesigner then DF:UpdateTextDesigner(recheckFrame, "all") end
                    end
                end

                local recheckPinned = FindPinnedFrameForUnit(unit)
                if recheckPinned and recheckPinned.dfEventsEnabled ~= false then
                    local frameThinks = recheckPinned.dfLastKnownConnected
                    local stale = (frameThinks == nil) or (isConnected ~= frameThinks)
                    if stale and DF.UpdateUnitFrame then
                        DF:UpdateUnitFrame(recheckPinned)
                        if DF.UpdateTextDesigner then DF:UpdateTextDesigner(recheckPinned, "all") end
                    end
                end
            end)
        end
        return
    end
    



    

    if event == "RAID_TARGET_UPDATE" then
        if DF.UpdateRaidTargetIcon then
            DF:IteratePartyFrames(function(frame)
                if frame.dfIsHeaderChild then
                    DF:UpdateRaidTargetIcon(frame)
                end
            end)
            DF:IterateRaidFrames(function(frame)
                if frame.dfIsHeaderChild then
                    DF:UpdateRaidTargetIcon(frame)
                end
            end)

            IteratePinnedFrames(function(frame)
                DF:UpdateRaidTargetIcon(frame)
            end)
        end
        return
    end
    


    if event == "PLAYER_ROLES_ASSIGNED" then
        DF:RosterDebugEvent("Headers.lua:PLAYER_ROLES_ASSIGNED")
        QueueRoleUpdate()
        return
    end
    

    if event == "READY_CHECK" or event == "READY_CHECK_CONFIRM" then
        if DF.UpdateReadyCheckIcon then

            local only = event == "READY_CHECK_CONFIRM" and type(arg1) == "string" and arg1 or nil
            local function update(frame)

                if not only or (frame.unit and DF.UnitIsUnit(frame.unit, only) ~= false) then
                    DF:UpdateReadyCheckIcon(frame)
                end
            end
            DF:IteratePartyFrames(function(frame)
                if frame.dfIsHeaderChild then update(frame) end
            end)
            DF:IterateRaidFrames(function(frame)
                if frame.dfIsHeaderChild then update(frame) end
            end)

            IteratePinnedFrames(update)
        end
        return
    end
    
    if event == "READY_CHECK_FINISHED" then
        if DF.ScheduleReadyCheckHide then
            DF:IteratePartyFrames(function(frame)
                if frame.dfIsHeaderChild then
                    DF:ScheduleReadyCheckHide(frame)
                end
            end)
            DF:IterateRaidFrames(function(frame)
                if frame.dfIsHeaderChild then
                    DF:ScheduleReadyCheckHide(frame)
                end
            end)

            IteratePinnedFrames(function(frame)
                DF:ScheduleReadyCheckHide(frame)
            end)
        end
        return
    end
    


    if event == "PARTY_LEADER_CHANGED" then
        if DF.UpdateLeaderIcon then

            local newLeader = nil
            local function findLeader(frame)
                if frame.dfIsHeaderChild and frame.unit and UnitIsGroupLeader(frame.unit) then
                    newLeader = frame.unit
                    return true
                end
            end
            DF:IteratePartyFrames(findLeader)
            if not newLeader then
                DF:IterateRaidFrames(findLeader)
            end
            

            local oldLeader = unitLeaderCache
            if newLeader ~= oldLeader then
                unitLeaderCache = newLeader
                

                local function updateIfLeader(frame)
                    if frame.dfIsHeaderChild and frame.unit then
                        if not oldLeader or frame.unit == oldLeader or frame.unit == newLeader then
                            DF:UpdateLeaderIcon(frame)
                        end
                    end
                end
                DF:IteratePartyFrames(updateIfLeader)
                DF:IterateRaidFrames(updateIfLeader)

                IteratePinnedFrames(function(frame)
                    if not oldLeader or frame.unit == oldLeader or frame.unit == newLeader then
                        DF:UpdateLeaderIcon(frame)
                    end
                end)
            end
        end
        




        if not InCombatLockdown() then
            QueueRosterUpdate()
        else
            DF.pendingHeaderSettingsApply = true
        end
        return
    end
    

    if event == "UNIT_ABSORB_AMOUNT_CHANGED" then
        local unit = arg1
        if unit and DF.UpdateAbsorb then
            local frame = GetMappedFrame(unit)
            if frame and frame.dfEventsEnabled ~= false then
                DF:UpdateAbsorb(frame)
            end

            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame then
                DF:UpdateAbsorb(pinnedFrame)
            end
            tdRefresh(frame, pinnedFrame, "absorb")
        end
        return
    end
    

    if event == "UNIT_HEAL_ABSORB_AMOUNT_CHANGED" then
        local unit = arg1
        if unit and DF.UpdateHealAbsorb then
            local frame = GetMappedFrame(unit)
            if frame and frame.dfEventsEnabled ~= false then
                DF:UpdateHealAbsorb(frame)
            end
            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame then
                DF:UpdateHealAbsorb(pinnedFrame)
            end
            tdRefresh(frame, pinnedFrame, "absorb")
        end
        return
    end
    

    if event == "UNIT_HEAL_PREDICTION" then
        local unit = arg1
        if unit and DF.UpdateHealPrediction then
            local frame = GetMappedFrame(unit)
            if frame and frame.dfEventsEnabled ~= false then
                DF:UpdateHealPrediction(frame)
            end

            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame then
                DF:UpdateHealPrediction(pinnedFrame)
            end
            tdRefresh(frame, pinnedFrame, "heal")
        end
        return
    end
    

    if event == "INCOMING_SUMMON_CHANGED" then
        local unit = arg1
        if unit then
            local frame = GetMappedFrame(unit)
            if frame and frame.dfEventsEnabled ~= false then
                if DF.UpdateSummonIcon then DF:UpdateSummonIcon(frame) end
                if DF.UpdateCenterStatusIcon then DF:UpdateCenterStatusIcon(frame) end
            end
            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame then
                if DF.UpdateSummonIcon then DF:UpdateSummonIcon(pinnedFrame) end
                if DF.UpdateCenterStatusIcon then DF:UpdateCenterStatusIcon(pinnedFrame) end
            end
        end
        return
    end
    


















    if event == "INCOMING_RESURRECT_CHANGED" then
        if DF.UpdateResurrectionIcon then
            if DF.IterateAllFrames then
                DF:IterateAllFrames(function(frame)
                    if frame.unit and frame.dfEventsEnabled ~= false then
                        DF:UpdateResurrectionIcon(frame)
                    end
                end)
            end



            if IteratePinnedFrames then
                IteratePinnedFrames(function(frame)
                    if frame.unit then DF:UpdateResurrectionIcon(frame) end
                end)
            end
        end
        return
    end
    

    if event == "UNIT_PHASE" or event == "UNIT_FLAGS" or event == "UNIT_OTHER_PARTY_CHANGED" then
        local unit = arg1

        if event == "UNIT_FLAGS" and unit and DF.UpdateCombatIcon then
            local cFrame = GetMappedFrame(unit)
            if cFrame then DF:UpdateCombatIcon(cFrame) end
        end
        if unit and DF.UpdatePhasedCacheForUnit then

            DF:UpdatePhasedCacheForUnit(unit)


            local pinnedFrame = FindPinnedFrameForUnit(unit)
            if pinnedFrame and DF.UpdatePhasedIcon then
                DF:UpdatePhasedIcon(pinnedFrame)
            end
        end
        return
    end
    

    if event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        local unit = arg1
        if unit then
            if DF.UpdateVehicleIcon then
                local frame = GetMappedFrame(unit)
                if frame and frame.dfEventsEnabled ~= false then
                    DF:UpdateVehicleIcon(frame)

                    if DF.UpdateAuras_Enhanced then DF:UpdateAuras_Enhanced(frame) end
                    if DF.UpdateDefensiveBar then DF:UpdateDefensiveBar(frame) end




                    if DF.UpdateName then DF:UpdateName(frame) end
                    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "name") end
                end
                local pinnedFrame = FindPinnedFrameForUnit(unit)
                if pinnedFrame then
                    DF:UpdateVehicleIcon(pinnedFrame)
                    if DF.UpdateAuras_Enhanced then DF:UpdateAuras_Enhanced(pinnedFrame) end
                    if DF.UpdateDefensiveBar then DF:UpdateDefensiveBar(pinnedFrame) end
                    if DF.UpdateName then DF:UpdateName(pinnedFrame) end
                    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(pinnedFrame, "name") end
                end
            end
        end
        return
    end
    

    if event == "PLAYER_FLAGS_CHANGED" then
        local unit = arg1


        if unit and DF.UpdateTextDesigner then
            tdRefresh(unitFrameMap[unit], FindPinnedFrameForUnit(unit), "health")
        end
        if unit and DF.UpdateAFKIcon then
            local frame = GetMappedFrame(unit)
            if frame and frame.dfEventsEnabled ~= false then
                DF:UpdateAFKIcon(frame)
            end






            IteratePinnedFrames(function(pf)
                DF:UpdateAFKIcon(pf)
            end)
        end
        return
    end
end)










local externalDefSubscriber = {}
function externalDefSubscriber:OnUnitAura(event, unit)
    if not DF.headersInitialized then return end
    if not unit then return end

    local frame = GetMappedFrame(unit)
    if frame and frame.dfEventsEnabled ~= false then
        if DF.UpdateExternalDefIcon then
            DF:UpdateExternalDefIcon(frame)
        end
    end
    local pinnedFrame = FindPinnedFrameForUnit(unit)
    if pinnedFrame and pinnedFrame.dfEventsEnabled ~= false then
        if DF.UpdateExternalDefIcon then
            DF:UpdateExternalDefIcon(pinnedFrame)
        end
    end


    tdRefresh(frame, pinnedFrame, "health")
end
DF:RegisterRosterUnitEvent(externalDefSubscriber, "UNIT_AURA", "OnUnitAura")











DF:RegisterDebugSlash("DFHEADERS", "Secure header state dump: [cmd] for a subcommand", false, "/dfheaders")


local HEADER_MUTATORS = {
    init = true, refresh = true, apply = true, sort = true,
    horizontal = true, h = true, vertical = true, v = true,
    grow = true, center = true, self = true, selfpos = true,
}

SlashCmdList["DFHEADERS"] = function(msg)
    local args = {}
    for word in msg:gmatch("%S+") do
        table.insert(args, word:lower())
    end
    local cmd = args[1] or ""

    if HEADER_MUTATORS[cmd] and not DF:IsDevBuild() then
        local o = DF:Out("Headers", "'" .. cmd .. "' is a dev-build command")
        o:Line("It rewrites secure header state rather than reporting it, so it is not available on a release build.", "NEUTRAL")
        o:Line("The read-only views are:", "NEUTRAL")
        o:Item("(no argument) or info", "full state dump")
        o:Item("map", "unit-to-frame map")
        o:Hints("/df debug headers", "/df debug headers map")
        return
    end

    if cmd == "debug" then
        DF:Say("Header tracing moved to the debug console — enable the HEADERS category there.")

    elseif cmd == "init" then
        DF:CreateHeaderFrames()
        C_Timer.After(0.2, function()
            DF:FinalizeHeaderInit()
        end)
    
    elseif cmd == "refresh" or cmd == "apply" then
        DF:ApplyHeaderSettings()
        DF:Say("Settings applied from DB")
    

    elseif cmd == "sort" then
        local sortType = args[2]
        if sortType == "role" then
            DF:SetSortByRole()
        elseif sortType == "name" then
            DF:SetSortByName()
        elseif sortType == "index" then
            DF:SetSortByIndex()
        elseif sortType == "group" then
            DF:SetSortByGroup()
        else
            DF:Say("Sort options: role, name, index, group")
        end
    

    elseif cmd == "horizontal" or cmd == "h" then
        local db = DF:GetDB()
        local raidDb = DF:GetRaidDB()
        local growFrom = db.growthAnchor or "START"
        local selfPos = db.sortSelfPosition or "FIRST"

        local raidGrowFrom = raidDb.raidUseGroups and (raidDb.raidGroupAnchor or "START") or (raidDb.raidFlatFrameAnchor or "START")
        DF:SetPartyOrientation(true, growFrom, selfPos)
        DF:SetRaidOrientation(true, raidGrowFrom)
    
    elseif cmd == "vertical" or cmd == "v" then
        local db = DF:GetDB()
        local raidDb = DF:GetRaidDB()
        local growFrom = db.growthAnchor or "START"
        local selfPos = db.sortSelfPosition or "FIRST"

        local raidGrowFrom = raidDb.raidUseGroups and (raidDb.raidGroupAnchor or "START") or (raidDb.raidFlatFrameAnchor or "START")
        DF:SetPartyOrientation(false, growFrom, selfPos)
        DF:SetRaidOrientation(false, raidGrowFrom)
    

    elseif cmd == "grow" then
        local mode = args[2] and args[2]:upper() or "START"
        if mode == "START" or mode == "CENTER" or mode == "END" then
            local db = DF:GetDB()
            local horizontal = (db.growDirection == "HORIZONTAL")
            local selfPos = db.sortSelfPosition or "FIRST"
            DF:SetPartyOrientation(horizontal, mode, selfPos)

            local raidDb = DF:GetRaidDB()
            local raidHorizontal = (raidDb.growDirection == "HORIZONTAL")
            DF:SetRaidOrientation(raidHorizontal, mode)
            DF:Say("Grow from", mode, "NEUTRAL")
        else
            DF:Say("Grow options: start, center, end")
        end
    

    elseif cmd == "center" then
        local db = DF:GetDB()
        local horizontal = (db.growDirection == "HORIZONTAL")
        local selfPos = db.sortSelfPosition or "FIRST"
        if args[2] == "off" then
            DF:SetPartyOrientation(horizontal, "START", selfPos)
            DF:Say("Grow from: START")
        else
            DF:SetPartyOrientation(horizontal, "CENTER", selfPos)
            DF:Say("Grow from: CENTER")
        end
    

    elseif cmd == "self" or cmd == "selfpos" then
        local mode = args[2] and args[2]:upper() or "FIRST"
        if mode == "FIRST" or mode == "LAST" or mode == "SORTED" then
            local db = DF:GetDB()
            local horizontal = (db.growDirection == "HORIZONTAL")
            local growFrom = db.growthAnchor or "START"
            DF:SetPartyOrientation(horizontal, growFrom, mode)
            DF:Say("Self position", mode, "NEUTRAL")
        else
            DF:Say("Self options: first, last, sorted")
        end
    
    elseif cmd == "info" or cmd == "" then
        DF:DumpHeaderInfo()
    
    elseif cmd == "map" then

        local count = 0
        DF:Say("unitFrameMap contents:")
        for unit, frame in pairs(unitFrameMap) do
            local name = frame.unit and UnitName(frame.unit) or "?"
            local visible = frame:IsShown() and "shown" or "hidden"
            print("  " .. unit .. " => " .. (frame:GetName() or tostring(frame)) .. " (" .. name .. ", " .. visible .. ")")
            count = count + 1
        end
        print("  Total entries: " .. count)
    
    else
        local o = DF:Out("Headers")
        o:Section("Read-only")
        o:Item("(no argument) or info", "full state dump")
        o:Item("map", "unit-to-frame map (the O(1) lookup table)")
        o:Item("debug", "where header tracing went")



        if DF:IsDevBuild() then
            o:Section("Rewrites secure state", "dev builds only")
            o:Item("init", "create and initialise headers")
            o:Item("refresh / apply", "re-apply settings from the DB")
            o:Item("sort role|name|index|group", "change the sort")
            o:Item("horizontal / vertical", "change growth axis")
            o:Item("grow start|center|end", "change growth origin")
            o:Item("self first|last|sorted", "change the player position")
        end
        o:Siblings("headers")
    end
end
