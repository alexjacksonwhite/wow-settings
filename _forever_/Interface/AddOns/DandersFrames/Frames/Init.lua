local addonName, DF = ...


local headerDebug = DF:MakeDebugPrinter("HEADERS")







local pairs, ipairs, type, wipe = pairs, ipairs, type, wipe
local ceil, max = math.ceil, math.max
local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown
local IsInRaid = IsInRaid
local GetRaidRosterInfo = GetRaidRosterInfo
local UnitExists = UnitExists
local L = DF.L


local reusableGroupPlayerCounts = {}
local reusableActiveGroups = {}
local reusableActiveGroupList = {}
local reusableFrameToGroup = {}

local Mover = LibStub and LibStub("DandersMover-1.0", true)

local reusableGroupCurrentPos = {}








function DF:SyncRaidMoverToContainer()
end





function DF:InitializeFrames()
    if DF.container then return end
    






    
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    

    db.locked = true
    raidDb.raidLocked = true
    DF.testMode = false
    DF.raidTestMode = false
    




    headerDebug("Header mode - creating container and mover only")
    

    DF.container = CreateFrame("Frame", "DandersFramesContainer", UIParent)
    local partyScale = db.frameScale or 1.0
    DF.container:SetScale(partyScale)
    DF.container:SetPoint("CENTER", UIParent, "CENTER", (db.anchorX or 0) / partyScale, (db.anchorY or 0) / partyScale)
    DF.container:SetSize(500, 200)


    if DF.db and DF.db.partyEnabled ~= false then
        DF:CreatePermanentMover(DF.container, "party")
    end


    DF:InitializeRaidFrames()
end





function DF:InitializeRaidFrames()
    if DF.raidContainer then return end
    






    
    local db = DF:GetRaidDB()
    


    DF.raidContainer = CreateFrame("Frame", "DandersRaidFramesContainer", UIParent, "SecureFrameTemplate")
    local raidScale = db.frameScale or 1.0
    DF.raidContainer:SetScale(raidScale)
    DF.raidContainer:SetPoint("CENTER", UIParent, "CENTER", (db.raidAnchorX or 0) / raidScale, (db.raidAnchorY or 0) / raidScale)
    DF.raidContainer:SetSize(400, 300)
    DF.raidContainer:SetMovable(true)
    DF.raidContainer:Hide()
    


    

    if DF.db and DF.db.raidEnabled ~= false then
        DF:CreatePermanentMover(DF.raidContainer, "raid")
    end
end




function DF:UpdateRaidLayout_Now()
    local db = DF:GetRaidDB()
    
    if not DF.raidContainer then return end
    

    if InCombatLockdown() then


        if not db.raidUseGroups then
            DF.pendingFlatLayoutRefresh = true
        else
            DF.needsUpdate = true
        end
        return
    end
    

    if not db.raidUseGroups then
        return DF:UpdateRaidFlatLayout()
    end
    

    return DF:UpdateRaidGroupedLayout()
end





function DF:GetEffectiveRaidGroupOrder(db)
    db = db or DF:GetRaidDB()





    local displayOrder = db and db.raidGroupDisplayOrder
    local isValid = type(displayOrder) == "table"
    if isValid then
        local seen = {}
        for i = 1, 8 do
            local v = displayOrder[i]
            if type(v) ~= "number" or v < 1 or v > 8 or seen[v] then
                isValid = false
                break
            end
            seen[v] = true
        end
    end
    if not isValid then
        if DF.DebugWarn then
            DF:DebugWarn("ROSTER", "GetEffectiveRaidGroupOrder: raidGroupDisplayOrder is invalid or missing, using default order")
        end
        displayOrder = {1, 2, 3, 4, 5, 6, 7, 8}
    end
    local effectiveOrder = {}
    if db and db.raidPlayerGroupFirst and DF.cachedPlayerGroup then
        effectiveOrder[1] = DF.cachedPlayerGroup
        for _, g in ipairs(displayOrder) do
            if g ~= DF.cachedPlayerGroup then effectiveOrder[#effectiveOrder + 1] = g end
        end
    else
        for _, g in ipairs(displayOrder) do effectiveOrder[#effectiveOrder + 1] = g end
    end
    return effectiveOrder
end





function DF:SortActiveGroupListByDisplayOrder(activeGroupList, db)
    local effectiveOrder = DF:GetEffectiveRaidGroupOrder(db)
    local rank = {}
    for pos, g in ipairs(effectiveOrder) do rank[g] = pos end
    table.sort(activeGroupList, function(a, b)
        return (rank[a] or a) < (rank[b] or b)
    end)
end


function DF:UpdateRaidGroupedLayout()
    local db = DF:GetRaidDB()
    if not DF.raidContainer then return end
    

    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        DF.FlatRaidFrames:SetEnabled(false)
    end
    
    local hasHeaders = DF.raidSeparatedHeaders or (DF.FlatRaidFrames and DF.FlatRaidFrames.header)
    local hasLegacy = DF.raidFrames and DF.raidFrames[1]
    
    if not hasHeaders and not hasLegacy then return end
    

    local SecureSort = DF.SecureSort
    if not SecureSort then
        return DF:UpdateRaidFlatLayout()
    end
    





    if hasHeaders and not hasLegacy then

        DF:UpdateRaidHeaderVisibility()
        DF:PositionRaidHeaders()
        DF:UpdateRaidGroupLabels()
        return
    end
    





















    if hasHeaders then
        DF:UpdateRaidHeaderVisibility()
        DF:PositionRaidHeaders()
        DF:UpdateRaidGroupLabels()
        return
    end




    SecureSort:UpdateRaidGroupLayoutParams()
    local lp = SecureSort.raidGroupLayoutParams



    if DF.debugLeakTest then
        DF:Say(string.format(
            "LEAK-TEST: UpdateRaidGroupedLayout -> Lua fallback  raidTestMode=%s  lp.testMode=%s  db.sortEnabled=%s",
            tostring(DF.raidTestMode),
            tostring(lp and lp.testMode),
            tostring(db and db.sortEnabled)
        ))
    end
    


    wipe(reusableGroupPlayerCounts)
    wipe(reusableActiveGroups)
    wipe(reusableActiveGroupList)
    wipe(reusableFrameToGroup)
    local groupPlayerCounts = reusableGroupPlayerCounts
    local activeGroups = reusableActiveGroups
    local activeGroupList = reusableActiveGroupList
    local frameToGroup = reusableFrameToGroup
    local visibleCount = 0
    


    local isTestMode = DF.raidTestMode
    
    for i = 1, 40 do
        local frame = DF.raidFrames[i]
        if frame and frame:IsShown() then
            visibleCount = visibleCount + 1
            
            local groupNum
            local posInGroup
            
            if isTestMode then

                groupNum = math.ceil(visibleCount / 5)
                posInGroup = (visibleCount - 1) % 5
            else

                local unit = frame:GetAttribute("unit") or frame.unit
                if unit and UnitExists(unit) then
                    local name, rank, subgroup = GetRaidRosterInfo(UnitInRaid(unit) or 0)
                    groupNum = subgroup or 1
                    

                    posInGroup = (groupPlayerCounts[groupNum] or 0)
                else

                    groupNum = math.ceil(i / 5)
                    posInGroup = (i - 1) % 5
                end
            end
            
            groupPlayerCounts[groupNum] = (groupPlayerCounts[groupNum] or 0) + 1

            if not frameToGroup[i] then
                frameToGroup[i] = { groupNum = 0, posInGroup = 0 }
            end
            frameToGroup[i].groupNum = groupNum
            frameToGroup[i].posInGroup = posInGroup
            
            if not activeGroups[groupNum] then
                activeGroups[groupNum] = true
                table.insert(activeGroupList, groupNum)
            end
        end
    end
    





    DF:SortActiveGroupListByDisplayOrder(activeGroupList, db)



    wipe(reusableGroupCurrentPos)
    local groupCurrentPos = reusableGroupCurrentPos
    for i = 1, 40 do
        local frame = DF.raidFrames[i]
        if frame and frame:IsShown() and frameToGroup[i] then
            local groupNum = frameToGroup[i].groupNum
            groupCurrentPos[groupNum] = groupCurrentPos[groupNum] or 0
            frameToGroup[i].posInGroup = groupCurrentPos[groupNum]
            groupCurrentPos[groupNum] = groupCurrentPos[groupNum] + 1
        end
    end
    

    local totalWidth, totalHeight = SecureSort:CalculateRaidGroupContainerSize(#activeGroupList, lp)
    DF.raidContainer:SetSize(totalWidth, totalHeight)
    DF:SyncRaidMoverToContainer()


    for i = 1, 40 do
        local frame = DF.raidFrames[i]
        if frame and frame:IsShown() and frameToGroup[i] then
            local groupInfo = frameToGroup[i]
            local groupNum = groupInfo.groupNum
            local posInGroup = groupInfo.posInGroup
            local playersInGroup = groupPlayerCounts[groupNum]
            

            frame:SetSize(lp.frameWidth, lp.frameHeight)
            

            SecureSort:PositionRaidFrameToGroupSlot(
                frame, 
                groupNum, 
                posInGroup, 
                playersInGroup, 
                activeGroupList, 
                lp, 
                DF.raidContainer
            )
        end
    end
    

    DF:UpdateRaidGroupLabels()
end






function DF:UpdateRaidFlatLayout()
    local db = DF:GetRaidDB()
    
    if not DF.raidContainer then return end
    

    if InCombatLockdown() then


        DF.pendingFlatLayoutRefresh = true
        return
    end
    


    if DF.raidSeparatedHeaders then
        for i = 1, 8 do
            if DF.raidSeparatedHeaders[i] then
                DF.raidSeparatedHeaders[i]:Hide()
                if DF.SetHeaderChildrenEventsEnabled then
                    DF:SetHeaderChildrenEventsEnabled(DF.raidSeparatedHeaders[i], false)
                end
            end
        end
    end
    

    if DF.FlatRaidFrames then
        if not DF.FlatRaidFrames.initialized then
            DF.FlatRaidFrames:Initialize()
        end
        DF.FlatRaidFrames:SetEnabled(true)
        DF.FlatRaidFrames:ApplyLayoutSettings()
        return
    end
end






DF.raidGroupLabels = {}


local function FormatGroupLabelText(groupNum, format)
    if format == "GROUP_NUM" then
        return "Group " .. groupNum
    elseif format == "SHORT" then
        return "G" .. groupNum
    elseif format == "NUM_ONLY" then
        return tostring(groupNum)
    elseif format == "ROMAN" then
        local romans = {"I", "II", "III", "IV", "V", "VI", "VII", "VIII"}
        return romans[groupNum] or tostring(groupNum)
    else
        return "Group " .. groupNum
    end
end



local function GetOrCreateGroupLabel(groupNum, container)

    local parentContainer = container or DF.raidContainer
    if not parentContainer then return nil end
    

    if DF.raidGroupLabels[groupNum] then
        local label = DF.raidGroupLabels[groupNum]

        if label:GetParent() ~= parentContainer then
            label:SetParent(parentContainer)
        end
        return label
    end

    local label = parentContainer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetDrawLayer("OVERLAY", 7)

    DF.raidGroupLabels[groupNum] = label
    return label
end




function DF:UpdateRaidGroupLabels(activeGroupsTable, db, horizontal)
    if not db then db = DF:GetRaidDB() end
    
    local isTestMode = DF.raidTestMode
    

    local container = isTestMode and DF.testRaidContainer or DF.raidContainer
    if not container then return end
    

    local useGroups = db.raidUseGroups
    local enabled = db.groupLabelEnabled and useGroups
    

    local activeGroups = {}
    local groupFirstFrame = {}
    
    if isTestMode then
        if DF.testGroupFirstFrame then

            for groupNum, frame in pairs(DF.testGroupFirstFrame) do
                activeGroups[groupNum] = true
                groupFirstFrame[groupNum] = frame
            end
        else

            local testFrameCount = db.raidTestFrameCount or 10
            for i = 1, testFrameCount do
                local frame = DF.testRaidFrames and DF.testRaidFrames[i]
                if frame then
                    local groupNum = math.ceil(i / 5)
                    if not activeGroups[groupNum] then
                        activeGroups[groupNum] = true
                        groupFirstFrame[groupNum] = frame
                    end
                end
            end
        end
    else

        if DF.raidSeparatedHeaders then
            for g = 1, 8 do
                local header = DF.raidSeparatedHeaders[g]
                if header and header:IsShown() then

                    local child1 = header:GetAttribute("child1")
                    if child1 and child1:IsShown() then
                        activeGroups[g] = true
                    end
                end
            end
        end
    end
    

    local isHorizontal = (db.growDirection == "HORIZONTAL")
    local labelPosition = db.groupLabelPosition or "START"
    local offsetX = db.groupLabelOffsetX or 0
    local offsetY = db.groupLabelOffsetY or 0
    
    for g = 1, 8 do
        local label = DF.raidGroupLabels[g]
        
        if not enabled or not activeGroups[g] then

            if label then
                label:Hide()
            end
        else

            if not label then
                label = GetOrCreateGroupLabel(g, container)
            end

            if label then

                if label:GetParent() ~= container then
                    label:SetParent(container)
                end


                local font = db.groupLabelFont or "Fonts\\FRIZQT__.TTF"
                local fontSize = db.groupLabelFontSize or 12
                local outline = db.groupLabelOutline or "OUTLINE"
                if outline == "NONE" then outline = "" end

                DF:SafeSetFont(label, font, fontSize, outline)


                local color = db.groupLabelColor or {r = 1, g = 1, b = 1, a = 1}
                label:SetTextColor(color.r, color.g, color.b, color.a or 1)


                local format = db.groupLabelFormat or "GROUP_NUM"
                local text = FormatGroupLabelText(g, format)
                label:SetText(text)
                

                local anchorFrame
                if isTestMode then





                    anchorFrame = (DF.testGroupExtent and DF.testGroupExtent[g])
                        or groupFirstFrame[g]
                else
                    anchorFrame = DF.raidSeparatedHeaders and DF.raidSeparatedHeaders[g]
                end
                
                if anchorFrame then

                    local labelAnchor, frameAnchor, anchorOffsetX, anchorOffsetY
                    
                    if labelPosition == "START" then
                        if isHorizontal then

                            labelAnchor = "BOTTOM"
                            frameAnchor = "TOP"
                            anchorOffsetX = offsetX
                            anchorOffsetY = offsetY
                        else

                            labelAnchor = "RIGHT"
                            frameAnchor = "LEFT"
                            anchorOffsetX = offsetX
                            anchorOffsetY = offsetY
                        end
                    elseif labelPosition == "END" then
                        if isHorizontal then

                            labelAnchor = "TOP"
                            frameAnchor = "BOTTOM"
                            anchorOffsetX = offsetX
                            anchorOffsetY = offsetY
                        else

                            labelAnchor = "LEFT"
                            frameAnchor = "RIGHT"
                            anchorOffsetX = offsetX
                            anchorOffsetY = offsetY
                        end
                    else
                        labelAnchor = "CENTER"
                        frameAnchor = "CENTER"
                        anchorOffsetX = offsetX
                        anchorOffsetY = offsetY
                    end
                    

                    label:ClearAllPoints()
                    label:SetPoint(labelAnchor, anchorFrame, frameAnchor, anchorOffsetX, anchorOffsetY)

                    label:Show()
                else

                    label:Hide()
                end
            end
        end
    end
end

function DF:UnlockRaidFrames()
    if InCombatLockdown() then
        DF:Err("Cannot unlock raid frames during combat.")
        return
    end


    if not Mover then
        DF:Say(L["DandersMover is disabled. Re-enable it in the AddOns list, or turn on Enable Permanent Mover under Frame options for a basic drag handle."])
        DF.unlockWithoutMover = true
        return
    end



    if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then
        return
    end



    local filter = DF.MoverBridge and DF.MoverBridge:SessionFilter("raid") or "DandersFrames"
    if type(filter) == "table" and #filter.keys == 0 then
        DF:Say(string.format(L["All %s movers are turned off under DandersFrames in /mover config."], L["Raid Frames"]))
        return
    end
    if DF.MoverBridge then DF.MoverBridge:RequestScope("raid") end
    Mover:Unlock(filter)
end

function DF:LockRaidFrames()


    if Mover and Mover:IsUnlocked() then
        Mover:Lock()
        return
    end

    if not DF.raidContainer then return end





    if InCombatLockdown() then
        DF:Err("Cannot lock raid frames during combat.")
        return
    end

    local db = DF:GetRaidDB()
    db.raidLocked = true


    DF:UpdatePermanentMoverVisibility()





    if DF.raidLayoutEditUnlock then
        DF.raidLayoutEditUnlock = nil
        if DF.AutoProfilesUI and DF.AutoProfilesUI.IsEditing and DF.AutoProfilesUI:IsEditing() then
            DF.AutoProfilesUI:ExitEditing()
        end
    end


    if DF.raidLockButton and DF.raidLockButton.Text then
        DF.raidLockButton.Text:SetText("Unlock Raid Frames")
    end
    if DF.displayLockButton and DF.displayLockButton.Text then
        DF.displayLockButton.Text:SetText("Unlock Frames")
    end


    if DF.GUI then
        if DF.GUI.UpdateLockButtonState then DF.GUI.UpdateLockButtonState() end
        if DF.GUI.UpdateTestButtonState then DF.GUI.UpdateTestButtonState() end
    end

    DF:Say("Raid frames locked.")
end




























function DF:RegisterFrameWithClickCast(frame)
    if not frame then return end
    if frame.dfClickCastRegistered then return end

    if DF.clickCastReady and ClickCastFrames then
        ClickCastFrames[frame] = true




        if DF.ClickCast and DF.ClickCast.EnsureRegistered then
            DF.ClickCast:EnsureRegistered(frame)
        end
        frame.dfClickCastRegistered = true
    else

        frame.dfNeedsClickCast = true
    end
end

function DF:UnregisterFrameWithClickCast(frame)
    if not frame then return end
    if ClickCastFrames then
        ClickCastFrames[frame] = false
    end
    frame.dfClickCastRegistered = nil
    frame.dfNeedsClickCast = nil
end









function DF:CommitAllClickCastRegistrations()
    DF.clickCastReady = true

    local function commitFrame(frame)
        if frame and frame.dfNeedsClickCast and not frame.dfClickCastRegistered then
            if ClickCastFrames then
                ClickCastFrames[frame] = true
            end
            frame.dfClickCastRegistered = true
            frame.dfNeedsClickCast = nil
        end
    end


    if DF.partyHeader then
        for i = 1, 5 do
            commitFrame(DF.partyHeader:GetAttribute("child" .. i))
        end
    end


    if DF.arenaHeader then
        for i = 1, 5 do
            commitFrame(DF.arenaHeader:GetAttribute("child" .. i))
        end
    end


    if DF.raidSeparatedHeaders then
        for g = 1, 8 do
            local header = DF.raidSeparatedHeaders[g]
            if header then
                for i = 1, 5 do
                    commitFrame(header:GetAttribute("child" .. i))
                end
            end
        end
    end


    if DF.FlatRaidFrames and DF.FlatRaidFrames.header then
        for i = 1, 40 do
            commitFrame(DF.FlatRaidFrames.header:GetAttribute("child" .. i))
        end
    end


    if DF.raidCombinedHeader then
        for i = 1, 40 do
            commitFrame(DF.raidCombinedHeader:GetAttribute("child" .. i))
        end
    end




    for _, petTable in ipairs({ DF.petFrames, DF.partyPetFrames, DF.raidPetFrames, DF.arenaPetFrames }) do
        for _, frame in pairs(petTable or {}) do
            commitFrame(frame)
        end
    end


    if DF.PinnedFrames and DF.PinnedFrames.initialized and DF.PinnedFrames.headers then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local header = DF.PinnedFrames.headers[setIndex]
            if header then
                for i = 1, 40 do
                    commitFrame(header:GetAttribute("child" .. i))
                end
            end
        end
    end


    if DF.PinnedFrames and DF.PinnedFrames.bossFrames then
        for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
            local frames = DF.PinnedFrames.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    commitFrame(frames[i])
                end
            end
        end
    end
end


function DF:RegisterRaidClickCastFrames()
    DF:CommitAllClickCastRegistrations()
end

function DF:RegisterClickCastFrames()
    DF:CommitAllClickCastRegistrations()
end




function DF:UpdateLiveRaidFrames()
    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "UpdateLiveRaidFrames: called from\n%s", debugstack(2, 10, 0) or "unknown")
    end
    

    if DF.testMode or DF.raidTestMode then
        return
    end
    

    if DF.headersCreated then



        if DF.IsInArena and DF:IsInArena() then
            return
        end
        


        if InCombatLockdown() then
            DF.pendingRaidVisibilityUpdate = true
            return
        end
        
        local db = DF:GetRaidDB()














        if DF.db and DF.db.raidEnabled == false then
            if DF.raidContainer then
                DF.raidContainer:Hide()
            end
            return
        end
        

        if DF.raidContainer then
            DF.raidContainer:Show()



        end
        

        DF:UpdateRaidHeaderVisibility()
        





        

        if DF.container then
            DF.container:Hide()
        end
        if DF.partyContainer then
            DF.partyContainer:Hide()
        end


        if DF.UpdateAllPetFrames then
            DF:UpdateAllPetFrames()
        end

        return
    end


    if not DF.raidContainer then return end
    if not DF.initialized then return end
    

    local contentType = DF:GetContentType()
    local inArena = (contentType == "arena")
    if inArena then
        DF.raidContainer:Hide()
        DF:UpdateAllFrames()
        return
    end
    

    if InCombatLockdown() then
        DF.needsUpdate = true
        return
    end
    
    local db = DF:GetRaidDB()




    if DF.db and DF.db.raidEnabled == false then
        DF.raidContainer:Hide()
        return
    end
    

    DF.raidContainer:Show()
    

    local raidScale = db.frameScale or 1.0
    DF.raidContainer:SetScale(raidScale)
    DF.raidContainer:ClearAllPoints()
    DF.raidContainer:SetPoint("CENTER", UIParent, "CENTER", (db.raidAnchorX or 0) / raidScale, (db.raidAnchorY or 0) / raidScale)
    

    if DF.raidFrames and DF.raidFrames[1] then

        if db.raidUseGroups then
            DF:UpdateRaidLayout()
        else
            DF:UpdateRaidFlatLayout()
        end
        

        for i = 1, 40 do
            local frame = DF.raidFrames[i]
            if frame then
                frame.unit = "raid" .. i
                

                DF:SafeRegisterUnitWatch(frame)
                

                DF:ApplyFrameStyle(frame)
                

                if UnitExists(frame.unit) then
                    DF:UpdateUnitFrame(frame)
                    if DF.UpdateAuras then DF:UpdateAuras(frame) end
                    if DF.UpdateRoleIcon then DF:UpdateRoleIcon(frame) end
                    if DF.UpdateLeaderIcon then DF:UpdateLeaderIcon(frame) end
                    if DF.UpdateRaidTargetIcon then DF:UpdateRaidTargetIcon(frame) end
                    if DF.UpdateReadyCheckIcon then DF:UpdateReadyCheckIcon(frame) end
                    if DF.UpdatePingIcon then DF:UpdatePingIcon(frame) end
                    if DF.UpdateCenterStatusIcon then DF:UpdateCenterStatusIcon(frame) end
                    if DF.UpdateMissingBuffIcon then DF:UpdateMissingBuffIcon(frame) end
                    if DF.UpdateExternalDefIcon then DF:UpdateExternalDefIcon(frame) end
                end
                
                DF:RegisterFrameWithClickCast(frame)
            end
        end
    end


    if DF.container then
        DF.container:Hide()
    end
    if DF.playerFrame then
        UnregisterUnitWatch(DF.playerFrame)
        DF.playerFrame:Hide()
    end
    for i = 1, 4 do
        local frame = DF.partyFrames[i]
        if frame then
            UnregisterUnitWatch(frame)
            frame:Hide()
        end
    end
    

    if DF.UpdateAllRaidPetFrames then
        DF:UpdateAllRaidPetFrames()
    end
end



function DF:UpdateAllFrames_Now()
    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "UpdateAllFrames: called from\n%s", debugstack(2, 10, 0) or "unknown")
    end











    if DF.InvalidateAuraLayout
        and DF.AuraContainer and DF.AuraContainer.IsSupported and DF.AuraContainer.IsSupported() then
        DF:InvalidateAuraLayout()
    end
    


    if DF.headersCreated then
        if InCombatLockdown() then
            DF.needsUpdate = true
            return
        end
        

        if DF.testMode or DF.raidTestMode then

            if DF.IterateAllFrames then
                DF:IterateAllFrames(function(frame)
                    if frame and DF.ApplyFrameLayout then
                        DF:ApplyFrameLayout(frame)
                    end
                end)
            end
            

            if DF.RefreshTestFramesWithLayout then
                DF:RefreshTestFramesWithLayout()
            end
            return
        end
        

        if DF.partyContainer then
            DF.partyContainer:Show()
        end
        

        if DF.UpdateHeaderVisibility then
            DF:UpdateHeaderVisibility()
        end
        








        if DF.IterateAllFrames then
            DF:IterateAllFrames(function(frame)
                if frame and frame.dfIsHeaderChild then
                    if DF.ApplyFrameLayout then
                        DF:ApplyFrameLayout(frame)
                    end
                end
            end)
        end
        








        if DF.UpdateAllPetFrames then
            DF:UpdateAllPetFrames()
        end

        return
    end
    

    if not DF.container then return end
    if not DF.initialized then return end
    

    if InCombatLockdown() then
        DF.needsUpdate = true
        return
    end
    


    local contentType = DF:GetContentType()
    local inArena = (contentType == "arena")
    if IsInRaid() and not inArena and not DF.testMode and not DF.raidTestMode then
        DF:UpdateLiveRaidFrames()
        return
    end
    
    local db = DF:GetDB()
    

    local inGroup = IsInGroup()
    local numPartyMembers = GetNumSubgroupMembers()
    
    if DF:DebugActive("VISIBILITY") then
        DF:Debug("VISIBILITY", "UpdateAllFrames: inGroup=%s party=%d testMode=%s soloMode=%s",
            tostring(inGroup), numPartyMembers or 0, tostring(DF.testMode), tostring(db.soloMode))
    end
    







    

    local showPlayerFrame = (DF.testMode and not DF.raidTestMode) or ((inGroup or (db.soloMode == true)) and not db.hidePlayerFrame and not DF.raidTestMode)
    local showPartyFrames = (DF.testMode and not DF.raidTestMode) or (inGroup and not DF.raidTestMode)
    
    if DF:DebugActive("VISIBILITY") then
        DF:Debug("VISIBILITY", "UpdateAllFrames: showPlayer=%s showParty=%s hidePlayer=%s raidTest=%s",
            tostring(showPlayerFrame), tostring(showPartyFrames),
            tostring(db.hidePlayerFrame), tostring(DF.raidTestMode))
    end
    

    local partyScale = db.frameScale or 1.0
    DF.container:SetScale(partyScale)
    DF.container:ClearAllPoints()
    DF.container:SetPoint("CENTER", UIParent, "CENTER", (db.anchorX or 0) / partyScale, (db.anchorY or 0) / partyScale)
    DF.container:Show()
    

    local spacing = db.frameSpacing or 4
    local horizontal = db.growDirection == "HORIZONTAL"
    

    local ppFrameWidth = db.pixelPerfect and DF:PixelPerfect(db.frameWidth or 120) or (db.frameWidth or 120)
    local ppFrameHeight = db.pixelPerfect and DF:PixelPerfect(db.frameHeight or 50) or (db.frameHeight or 50)
    local ppSpacing = db.pixelPerfect and DF:PixelPerfect(spacing) or spacing
    

    local growthAnchor = db.growthAnchor or "START"
    

    local testFrameCount = db.testFrameCount or 5
    local visibleFrames = {}
    


    local showPlayerInTest = DF.testMode and testFrameCount >= 1
    if showPlayerFrame or showPlayerInTest then
        local entry = {frame = DF.playerFrame, index = 0, isPlayer = true, unit = "player"}

        if DF.testMode then
            entry.testData = DF:GetTestUnitData(0, false)
        end
        table.insert(visibleFrames, entry)
    end
    

    for i = 1, 4 do
        local frame = DF.partyFrames[i]
        if frame then


            local showThisFrame
            if DF.testMode then
                showThisFrame = (i + 1) <= testFrameCount
            else
                showThisFrame = inGroup and i <= numPartyMembers
            end
            
            if showPartyFrames and showThisFrame then
                local entry = {frame = frame, index = i, isPlayer = false, unit = "party" .. i}

                if DF.testMode then
                    entry.testData = DF:GetTestUnitData(i, false)
                end
                table.insert(visibleFrames, entry)
            end
        end
    end
    


    local frameCount = #visibleFrames
    

    local maxFrameCount = 5
    local actualWidth = frameCount > 0 and (frameCount * (ppFrameWidth + ppSpacing) - ppSpacing) or 0
    local actualHeight = frameCount > 0 and (frameCount * (ppFrameHeight + ppSpacing) - ppSpacing) or 0
    local maxWidth = maxFrameCount * (ppFrameWidth + ppSpacing) - ppSpacing
    local maxHeight = maxFrameCount * (ppFrameHeight + ppSpacing) - ppSpacing
    

    if horizontal then
        DF.container:SetSize(maxWidth, ppFrameHeight)
    else
        DF.container:SetSize(ppFrameWidth, maxHeight)
    end
    


    if not DF.partyGroupContainer then
        DF.partyGroupContainer = CreateFrame("Frame", "DandersPartyGroupContainer", DF.container, "SecureFrameTemplate")
    end
    

    if frameCount > 0 then
        if horizontal then
            DF.partyGroupContainer:SetSize(actualWidth, ppFrameHeight)
        else
            DF.partyGroupContainer:SetSize(ppFrameWidth, actualHeight)
        end
        DF.partyGroupContainer:Show()
    else



        DF.partyGroupContainer:SetSize(1, 1)
        if DF.testMode then
            DF.partyGroupContainer:Hide()
        else
            DF.partyGroupContainer:Show()
        end
    end
    

    DF.partyGroupContainer:ClearAllPoints()
    if horizontal then

        if growthAnchor == "START" then
            DF.partyGroupContainer:SetPoint("LEFT", DF.container, "LEFT", 0, 0)
        elseif growthAnchor == "CENTER" then
            DF.partyGroupContainer:SetPoint("CENTER", DF.container, "CENTER", 0, 0)
        else
            DF.partyGroupContainer:SetPoint("RIGHT", DF.container, "RIGHT", 0, 0)
        end
    else

        if growthAnchor == "START" then
            DF.partyGroupContainer:SetPoint("TOP", DF.container, "TOP", 0, 0)
        elseif growthAnchor == "CENTER" then
            DF.partyGroupContainer:SetPoint("CENTER", DF.container, "CENTER", 0, 0)
        else
            DF.partyGroupContainer:SetPoint("BOTTOM", DF.container, "BOTTOM", 0, 0)
        end
    end
    

    for idx, frameData in ipairs(visibleFrames) do
        local frame = frameData.frame
        

        frame:SetParent(DF.partyGroupContainer)
        

        if frameData.isPlayer then
            if not DF.testMode then
                DF:SafeRegisterUnitWatch(frame)
            else
                UnregisterUnitWatch(frame)
            end
            frame:Show()

            DF:RegisterFrameWithClickCast(frame)
            DF:ApplyFrameStyle(frame)
            if DF.testMode then
                DF:UpdateTestFrame(frame, 0)
            else
                DF:UpdateFrame(frame)
            end
        else
            if DF.testMode then
                UnregisterUnitWatch(frame)
                frame:Show()

                DF:RegisterFrameWithClickCast(frame)
                DF:ApplyFrameStyle(frame)
                DF:UpdateTestFrame(frame, frameData.index)
            else
                DF:SafeRegisterUnitWatch(frame)

                DF:RegisterFrameWithClickCast(frame)
                DF:ApplyFrameStyle(frame)
                DF:UpdateFrame(frame)
            end
        end
    end
    




    if not DF.testMode then

        if DF.playerFrame then
            DF.playerFrame:SetParent(DF.partyGroupContainer)
            DF:ApplyFrameStyle(DF.playerFrame)
        end

        for i = 1, 4 do
            local frame = DF.partyFrames[i]
            if frame then
                frame:SetParent(DF.partyGroupContainer)
                DF:ApplyFrameStyle(frame)
            end
        end
    end
    




    



    if not DF.testMode then

        if DF.playerFrame then
            if showPlayerFrame then
                DF:SafeRegisterUnitWatch(DF.playerFrame)
            else
                DF:SafeUnregisterUnitWatch(DF.playerFrame)
                DF:UnregisterFrameWithClickCast(DF.playerFrame)
            end
        end


        for i = 1, 4 do
            local frame = DF.partyFrames[i]
            if frame then
                DF:SafeRegisterUnitWatch(frame)
            end
        end
    end
    







    if DF.testMode and not (testFrameCount >= 1) and DF.playerFrame then
        UnregisterUnitWatch(DF.playerFrame)
        DF.playerFrame:Hide()
        DF:UnregisterFrameWithClickCast(DF.playerFrame)
    end

    for i = 1, 4 do
        local frame = DF.partyFrames[i]
        if frame then

            local showThisFrame
            if DF.testMode then
                showThisFrame = (i + 1) <= testFrameCount
            else
                showThisFrame = inGroup and i <= numPartyMembers
            end
            
            if not (showPartyFrames and showThisFrame) then
                if DF.testMode then

                    UnregisterUnitWatch(frame)
                    frame:Hide()
                end



                DF:UnregisterFrameWithClickCast(frame)
            end
        end
    end
    

    if DF.UpdateAllRoleIcons and not DF.testMode then
        DF:UpdateAllRoleIcons()
    end
    

    if DF.raidTestMode then
        DF:UpdateRaidTestFrames()
    end
    

    if DF.UpdateAllPetFrames then
        DF:UpdateAllPetFrames()
    end
    













end

