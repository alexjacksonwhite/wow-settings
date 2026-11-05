local addonName, DF = ...








































DF.SecureSort = DF.SecureSort or {}
local SecureSort = DF.SecureSort











SecureSort.initialized = false








local SPEC_ROLE = {

    [250] = 1,
    [581] = 1,
    [73]  = 1,
    [104] = 1,
    [66]  = 1,
    [268] = 1,
    

    [259] = 2,
    [260] = 2,
    [261] = 2,
    [103] = 2,
    [269] = 2,
    [251] = 2,
    [252] = 2,
    [577] = 2,
    [71]  = 2,
    [72]  = 2,
    [70]  = 2,
    [255] = 2,
    [263] = 2,
    

    [65]   = 3,
    [105]  = 3,
    [270]  = 3,
    [257]  = 3,
    [256]  = 3,
    [264]  = 3,
    [1468] = 3,
    

    [102]  = 4,
    [253]  = 4,
    [254]  = 4,
    [62]   = 4,
    [63]   = 4,
    [64]   = 4,
    [258]  = 4,
    [262]  = 4,
    [265]  = 4,
    [266]  = 4,
    [267]  = 4,
    [1467] = 4,
    [1473] = 4,
    [1480] = 4,
}


SecureSort.specCache = {}


SecureSort.inspectQueue = {}
SecureSort.inspectInProgress = false
SecureSort.inspectAttempts = {}








local function InspectUIBusy()
    if InspectFrame and (InspectFrame.unit ~= nil or InspectFrame:IsShown()) then return true end
    if PlayerSpellsFrame and PlayerSpellsFrame.IsInspecting and PlayerSpellsFrame:IsInspecting() then
        return true
    end
    return false
end




local INSPECT_TIMEOUT = 5
local INSPECT_MAX_ATTEMPTS = 3






local issecretvalue = issecretvalue or function() return false end
local function canaccessvalue(v)
    return v ~= nil and not issecretvalue(v)
end








local DebugPrint = DF:MakeDebugPrinter("SECURESORT")
































local function GetCacheableName(unit)
    local name = GetUnitName(unit, true)
    return name
end


function SecureSort:GetSpecRole(specID)
    return SPEC_ROLE[specID] or 0
end


function SecureSort:CacheUnitSpec(unit, specID)
    local name = GetCacheableName(unit)
    if not name then return end
    
    local role = self:GetSpecRole(specID)
    if role > 0 then
        self.specCache[name] = {
            specID = specID,
            role = role,
        }

    end
end


function SecureSort:QueueInspect(unit)
    if not UnitExists(unit) then return end
    if not UnitIsPlayer(unit) then return end
    if DF.UnitIsUnit(unit, "player") then return end
    

    local guid = UnitGUID(unit)
    if not canaccessvalue(guid) then return end


    local name = GetCacheableName(unit)
    if name and self.specCache[name] then return end


    self.inspectQueue[guid] = unit
    

    if not self.inspectInProgress then
        self:ProcessInspectQueue()
    end
end


function SecureSort:ProcessInspectQueue()
    if InCombatLockdown() then

        return
    end
    

    local guid, unit = next(self.inspectQueue)
    if not guid then
        self.inspectInProgress = false
        return
    end
    




    local liveGuid = UnitGUID(unit)
    if not UnitExists(unit) or not canaccessvalue(liveGuid) or liveGuid ~= guid then
        self.inspectQueue[guid] = nil
        C_Timer.After(0.1, function() self:ProcessInspectQueue() end)
        return
    end
    

    if InspectUIBusy() then
        C_Timer.After(2, function() self:ProcessInspectQueue() end)
        return
    end



    if CanInspect and not CanInspect(unit) then
        self.inspectQueue[guid] = nil
        self.inspectAttempts[guid] = nil
        C_Timer.After(0.1, function() self:ProcessInspectQueue() end)
        return
    end

    local attempts = (self.inspectAttempts[guid] or 0) + 1
    if attempts > INSPECT_MAX_ATTEMPTS then
        self.inspectQueue[guid] = nil
        self.inspectAttempts[guid] = nil
        C_Timer.After(0.1, function() self:ProcessInspectQueue() end)
        return
    end
    self.inspectAttempts[guid] = attempts

    self.inspectInProgress = true

    local token = (self.inspectToken or 0) + 1
    self.inspectToken = token

    NotifyInspect(unit)


    C_Timer.After(INSPECT_TIMEOUT, function()
        if self.inspectToken ~= token then return end
        self.inspectToken = token + 1
        self:ProcessInspectQueue()
    end)
end




function SecureSort:ScheduleInspectDrivenPartySort()
    if self.pendingInspectPartySortTimer then return end
    self.pendingInspectPartySortTimer = C_Timer.NewTimer(0.75, function()
        self.pendingInspectPartySortTimer = nil
        if InCombatLockdown() then
            self.pendingInspectPartySort = true
            return
        end
        if not IsInRaid() and DF.ApplyPartyGroupSorting then
            DF:ApplyPartyGroupSorting()
        end
    end)
end


function SecureSort:OnInspectReady(guid)


    if not canaccessvalue(guid) then return end

    local unit = self.inspectQueue[guid]
    if not unit then

        return
    end
    

    self.inspectToken = (self.inspectToken or 0) + 1



    local gotSpec = false
    local liveGuid = UnitGUID(unit)
    if UnitExists(unit) and canaccessvalue(liveGuid) and liveGuid == guid then
        local specID = (C_SpecializationInfo.GetInspectSpecialization or GetInspectSpecialization)(unit)
        if specID and specID > 0 then
            gotSpec = true
            self:CacheUnitSpec(unit, specID)
            

            if not InCombatLockdown() then


                if DF.FlatRaidFrames and DF.FlatRaidFrames.initialized then
                    local rdb = DF:GetRaidDB()
                    if rdb and not rdb.raidUseGroups then
                        DF.FlatRaidFrames:RequestSpecResort()
                    else
                        DF:Debug("FLATRAID", "Skipping UpdateNameList from inspect: grouped mode active")
                    end
                end



                if not IsInRaid() and DF.ApplyPartyGroupSorting then
                    self:ScheduleInspectDrivenPartySort()
                end
            else

                if DF.FlatRaidFrames and DF.FlatRaidFrames.initialized then
                    local rdb = DF:GetRaidDB()
                    if rdb and not rdb.raidUseGroups then
                        DF.FlatRaidFrames.pendingNameListUpdate = true
                    end
                end

                if not IsInRaid() then
                    self.pendingInspectPartySort = true
                end
            end
        end
    end
    




    if InspectUIBusy() then
        if gotSpec then
            self.inspectQueue[guid] = nil
            self.inspectAttempts[guid] = nil
        end
        C_Timer.After(0.5, function() self:ProcessInspectQueue() end)
        return
    end


    self.inspectQueue[guid] = nil
    self.inspectAttempts[guid] = nil


    ClearInspectPlayer()


    C_Timer.After(0.5, function() self:ProcessInspectQueue() end)
end


function SecureSort:ScanGroupForSpecs()
    if InCombatLockdown() then return end
    

    wipe(self.inspectQueue)
    wipe(self.inspectAttempts)
    

    local playerSpecID = C_SpecializationInfo.GetSpecializationInfo(C_SpecializationInfo.GetSpecialization() or 0)
    if playerSpecID then
        self:CacheUnitSpec("player", playerSpecID)
    end
    
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            local unit = "raid" .. i
            if UnitExists(unit) and not DF.UnitIsUnit(unit, "player") then
                self:QueueInspect(unit)
            end
        end
    elseif IsInGroup() then
        for i = 1, 4 do
            local unit = "party" .. i
            if UnitExists(unit) then
                self:QueueInspect(unit)
            end
        end
    end
end





















function SecureSort:CalculateSlotPosition(slotIndex, frameCount, layoutParams)
    local horizontal = layoutParams.horizontal
    local spacing = layoutParams.spacing or 2
    local frameWidth = layoutParams.frameWidth or 80
    local frameHeight = layoutParams.frameHeight or 40
    local growthAnchor = layoutParams.growthAnchor or "START"
    

    local stride = horizontal and (frameWidth + spacing) or (frameHeight + spacing)
    



    local offset
    if growthAnchor == "START" then

        offset = slotIndex * stride
    elseif growthAnchor == "END" then


        offset = -(frameCount - 1 - slotIndex) * stride
    else

        offset = (slotIndex - (frameCount - 1) / 2) * stride
    end
    

    if horizontal then
        return offset, 0
    else
        return 0, -offset
    end
end



function SecureSort:GetSlotAnchors(layoutParams)
    local horizontal = layoutParams.horizontal
    local growthAnchor = layoutParams.growthAnchor or "START"
    
    if horizontal then
        if growthAnchor == "START" then
            return "LEFT", "LEFT"
        elseif growthAnchor == "END" then
            return "RIGHT", "RIGHT"
        else
            return "CENTER", "CENTER"
        end
    else
        if growthAnchor == "START" then
            return "TOP", "TOP"
        elseif growthAnchor == "END" then
            return "BOTTOM", "BOTTOM"
        else
            return "CENTER", "CENTER"
        end
    end
end


















function SecureSort:CalculateRaidSlotPosition(slotIndex, frameCount, layoutParams)
    local frameWidth = layoutParams.frameWidth or 80
    local frameHeight = layoutParams.frameHeight or 35
    local hSpacing = layoutParams.hSpacing or 2
    local vSpacing = layoutParams.vSpacing or 2
    local playersPerRow = layoutParams.playersPerRow or 5
    local horizontal = layoutParams.horizontal


    local growthAnchor = layoutParams.growthAnchor or "TOPLEFT"




    local frameAnchor = layoutParams.frameAnchor or "START"
    local columnAnchor = layoutParams.columnAnchor or "START"




    local numCols, numRows
    if horizontal then
        numCols = math.min(playersPerRow, frameCount)
        numRows = math.ceil(frameCount / playersPerRow)
    else
        numRows = math.min(playersPerRow, frameCount)
        numCols = math.ceil(frameCount / playersPerRow)
    end







    local cellCol, cellRow
    if horizontal then
        local u = slotIndex % playersPerRow
        local line = math.floor(slotIndex / playersPerRow)
        cellCol = (frameAnchor == "END") and ((numCols - 1) - u) or u
        cellRow = (columnAnchor == "END") and ((numRows - 1) - line) or line
    else
        local u = slotIndex % playersPerRow
        local line = math.floor(slotIndex / playersPerRow)
        cellRow = (frameAnchor == "END") and ((numRows - 1) - u) or u
        cellCol = (columnAnchor == "END") and ((numCols - 1) - line) or line
    end

    local cellX = cellCol * (frameWidth + hSpacing)
    local cellY = cellRow * (frameHeight + vSpacing)
    local gridWidth = numCols * frameWidth + (numCols - 1) * hSpacing
    local gridHeight = numRows * frameHeight + (numRows - 1) * vSpacing





    local x, y
    if growthAnchor == "CENTER" then
        x = cellX + (frameWidth / 2) - (gridWidth / 2)
        y = (gridHeight / 2) - cellY - (frameHeight / 2)
    elseif growthAnchor == "TOPRIGHT" then
        x = -(gridWidth - cellX - frameWidth)
        y = -cellY
    elseif growthAnchor == "BOTTOMLEFT" then
        x = cellX
        y = gridHeight - cellY - frameHeight
    elseif growthAnchor == "BOTTOMRIGHT" then
        x = -(gridWidth - cellX - frameWidth)
        y = gridHeight - cellY - frameHeight
    else

        x = cellX
        y = -cellY
    end

    return x, y
end




function SecureSort:GetRaidSlotAnchors(layoutParams)


    local growthAnchor = layoutParams.growthAnchor or "TOPLEFT"
    return growthAnchor, growthAnchor
end













function SecureSort:PositionFrameToSlot(frame, slotIndex, frameCount, layoutParams, container)
    if not frame or not container then
        DebugPrint("ERROR: PositionFrameToSlot - frame or container is nil")
        return false
    end
    
    local x, y = self:CalculateSlotPosition(slotIndex, frameCount, layoutParams)
    local anchor, relativeAnchor = self:GetSlotAnchors(layoutParams)
    
    frame:ClearAllPoints()
    frame:SetPoint(anchor, container, relativeAnchor, x, y)



    DF:SnapPointToPixelGrid(frame, (DF:GetFrameDB(frame) or {}).pixelPerfect)

    DF:Debug("SECURESORT", "Positioned frame to slot %s at (%s, %s)", slotIndex, x, y)
    return true
end














function SecureSort:PositionRaidFrameToSlot(frame, slotIndex, frameCount, layoutParams, container)
    if not frame or not container then
        return false
    end





    if container == DF.raidContainer then
        return false
    end

    local x, y = self:CalculateRaidSlotPosition(slotIndex, frameCount, layoutParams)
    local anchor, relativeAnchor = self:GetRaidSlotAnchors(layoutParams)
    

    local currentAnchor, currentRelTo, currentRelAnchor, currentX, currentY = frame:GetPoint(1)
    if currentAnchor == anchor and currentRelAnchor == relativeAnchor 
       and currentX and currentY
       and math.abs(currentX - x) <= 0.5 and math.abs(currentY - y) <= 0.5 then

        return false
    end
    
    frame:ClearAllPoints()
    frame:SetPoint(anchor, container, relativeAnchor, x, y)



    DF:SnapPointToPixelGrid(frame, (DF:GetFrameDB(frame) or {}).pixelPerfect)

    return true
end






SecureSort.layoutParams = {
    frameWidth = 80,
    frameHeight = 40,
    spacing = 2,
    horizontal = false,
    growthAnchor = "START",
}


function SecureSort:UpdateLayoutParams(mode)
    mode = mode or "party"
    local db = DF:GetDB(mode)
    if not db then
        DF:Debug("SECURESORT", "WARNING: No db for mode '%s', using defaults", mode)
        return
    end
    
    self.layoutParams = {
        frameWidth = db.frameWidth or 80,
        frameHeight = db.frameHeight or 40,
        spacing = db.frameSpacing or 2,
        horizontal = db.growDirection == "HORIZONTAL",
        growthAnchor = db.growthAnchor or "START",
    }
    

    if db.pixelPerfect and DF.PixelPerfect then
        self.layoutParams.frameWidth = DF:PixelPerfect(self.layoutParams.frameWidth)
        self.layoutParams.frameHeight = DF:PixelPerfect(self.layoutParams.frameHeight)
        self.layoutParams.spacing = DF:PixelPerfect(self.layoutParams.spacing)
    end
    




end





function SecureSort:MapGrowthAnchor(growthAnchor, horizontal)
    if growthAnchor == "START" then
        return "TOPLEFT"
    elseif growthAnchor == "CENTER" then
        return "CENTER"
    elseif growthAnchor == "END" then

        if horizontal then

            return "BOTTOMLEFT"
        else

            return "TOPRIGHT"
        end
    else

        return growthAnchor
    end
end


function SecureSort:UpdateRaidLayoutParams()
    local db = DF:GetRaidDB()
    if not db then
        DebugPrint("WARNING: No raid db, using defaults")
        return
    end
    
    local horizontal = db.growDirection == "HORIZONTAL"
    local frameAnchor = db.raidFlatFrameAnchor or "START"
    local columnAnchor = db.raidFlatColumnAnchor or "START"
    

    local headerAnchorPoint
    if horizontal then

        if frameAnchor == "END" then
            headerAnchorPoint = (columnAnchor == "END") and "BOTTOMRIGHT" or "TOPRIGHT"
        else
            headerAnchorPoint = (columnAnchor == "END") and "BOTTOMLEFT" or "TOPLEFT"
        end
    else

        if frameAnchor == "END" then
            headerAnchorPoint = (columnAnchor == "END") and "BOTTOMRIGHT" or "BOTTOMLEFT"
        else
            headerAnchorPoint = (columnAnchor == "END") and "TOPRIGHT" or "TOPLEFT"
        end
    end
    
    self.raidLayoutParams = {
        frameWidth = db.frameWidth or 80,
        frameHeight = db.frameHeight or 35,
        hSpacing = db.raidFlatHorizontalSpacing or 2,
        vSpacing = db.raidFlatVerticalSpacing or 2,
        playersPerRow = db.raidPlayersPerRow or 5,
        horizontal = horizontal,

        frameAnchor = frameAnchor,
        columnAnchor = columnAnchor,

        growthAnchor = self:MapGrowthAnchor(db.raidFlatGrowthAnchor or "START", horizontal),

        headerAnchorPoint = headerAnchorPoint,





        gridAnchor = db.raidFlatGrowthAnchor or "START",
        reverseFill = db.raidFlatReverseFillOrder and true or false,
    }
    

    if db.pixelPerfect and DF.PixelPerfect then
        self.raidLayoutParams.frameWidth = DF:PixelPerfect(self.raidLayoutParams.frameWidth)
        self.raidLayoutParams.frameHeight = DF:PixelPerfect(self.raidLayoutParams.frameHeight)
        self.raidLayoutParams.hSpacing = DF:PixelPerfect(self.raidLayoutParams.hSpacing)
        self.raidLayoutParams.vSpacing = DF:PixelPerfect(self.raidLayoutParams.vSpacing)
    end
    
    if DF:DebugActive("SECURESORT") then
        DebugPrint("Raid layout params updated: " .. 
            self.raidLayoutParams.frameWidth .. "x" .. self.raidLayoutParams.frameHeight .. 
            " hSpacing=" .. self.raidLayoutParams.hSpacing ..
            " vSpacing=" .. self.raidLayoutParams.vSpacing ..
            " playersPerRow=" .. self.raidLayoutParams.playersPerRow ..
            " horizontal=" .. tostring(self.raidLayoutParams.horizontal) ..
            " headerAnchorPoint=" .. self.raidLayoutParams.headerAnchorPoint)
    end
end






SecureSort.raidGroupLayoutParams = {
    frameWidth = 80,
    frameHeight = 35,
    playerSpacing = 2,
    groupSpacing = 10,
    rowColSpacing = 15,
    groupsPerRowCol = 2,
    horizontal = true,
    groupAnchor = "CENTER",
    playerAnchor = "START",
}


function SecureSort:UpdateRaidGroupLayoutParams()
    local db = DF:GetRaidDB()
    if not db then
        DebugPrint("WARNING: No raid db, using defaults for group layout")

        if DF.debugLeakTest then
            DF:Say(string.format(
                "LEAK-TEST: UpdateRaidGroupLayoutParams EARLY RETURN (no db) -- table NOT replaced. Existing testMode=%s",
                tostring(self.raidGroupLayoutParams and self.raidGroupLayoutParams.testMode)
            ))
        end
        return
    end



    if DF.debugLeakTest then
        DF:Say(string.format(
            "LEAK-TEST: UpdateRaidGroupLayoutParams REPLACING table  old.testMode=%s",
            tostring(self.raidGroupLayoutParams and self.raidGroupLayoutParams.testMode)
        ))
    end

    self.raidGroupLayoutParams = {
        frameWidth = db.frameWidth or 80,
        frameHeight = db.frameHeight or 40,
        playerSpacing = db.frameSpacing or 2,
        groupSpacing = db.raidGroupSpacing or 10,
        rowColSpacing = db.raidRowColSpacing or 30,
        groupsPerRowCol = db.raidGroupsPerRow or 8,
        horizontal = db.growDirection == "HORIZONTAL",
        groupAnchor = db.raidGroupAnchor or "START",
        playerAnchor = db.raidPlayerAnchor or "START",
        groupRowGrowth = db.raidGroupRowGrowth or "START",



        anchorToMain = (db.raidGroupCenterMode or "ALL") == "MAIN",
    }
    

    if db.pixelPerfect and DF.PixelPerfect then
        self.raidGroupLayoutParams.frameWidth = DF:PixelPerfect(self.raidGroupLayoutParams.frameWidth)
        self.raidGroupLayoutParams.frameHeight = DF:PixelPerfect(self.raidGroupLayoutParams.frameHeight)
        self.raidGroupLayoutParams.playerSpacing = DF:PixelPerfect(self.raidGroupLayoutParams.playerSpacing)
        self.raidGroupLayoutParams.groupSpacing = DF:PixelPerfect(self.raidGroupLayoutParams.groupSpacing)
        self.raidGroupLayoutParams.rowColSpacing = DF:PixelPerfect(self.raidGroupLayoutParams.rowColSpacing)
    end
    
    if DF:DebugActive("SECURESORT") then
        DebugPrint("Raid GROUP layout params updated: " .. 
            self.raidGroupLayoutParams.frameWidth .. "x" .. self.raidGroupLayoutParams.frameHeight .. 
            " playerSpacing=" .. self.raidGroupLayoutParams.playerSpacing ..
            " groupSpacing=" .. self.raidGroupLayoutParams.groupSpacing ..
            " rowColSpacing=" .. self.raidGroupLayoutParams.rowColSpacing ..
            " groupsPerRowCol=" .. self.raidGroupLayoutParams.groupsPerRowCol ..
            " horizontal=" .. tostring(self.raidGroupLayoutParams.horizontal))
    end
end








function SecureSort:CalculateRaidGroupPosition(groupNum, posInGroup, playersInGroup, activeGroupList, layoutParams)
    local lp = layoutParams
    local frameWidth = lp.frameWidth
    local frameHeight = lp.frameHeight
    local playerSpacing = lp.playerSpacing
    local groupSpacing = lp.groupSpacing
    local rowColSpacing = lp.rowColSpacing
    local groupsPerRowCol = lp.groupsPerRowCol
    local horizontal = lp.horizontal
    local groupAnchor = lp.groupAnchor
    local playerAnchor = lp.playerAnchor












    local groupW, groupH
    if horizontal then
        groupW = frameWidth
        groupH = 5 * frameHeight + 4 * playerSpacing
    else
        groupW = 5 * frameWidth + 4 * playerSpacing
        groupH = frameHeight
    end


    local slot = 0
    for idx, g in ipairs(activeGroupList) do
        if g == groupNum then slot = idx; break end
    end
    if slot == 0 then return 0, 0 end
    local numPop = #activeGroupList

    local fullGridRC = math.ceil(8 / groupsPerRowCol)
    local totalWidth, totalHeight
    if horizontal then
        totalWidth = groupsPerRowCol * groupW + (groupsPerRowCol - 1) * groupSpacing
        totalHeight = fullGridRC * groupH + (fullGridRC - 1) * rowColSpacing
    else
        totalWidth = fullGridRC * groupW + (fullGridRC - 1) * rowColSpacing
        totalHeight = groupsPerRowCol * groupH + (groupsPerRowCol - 1) * groupSpacing
    end


    local popRem = numPop % groupsPerRowCol
    local popRows = (numPop > 0) and math.ceil(numPop / groupsPerRowCol) or 0
    local popCols
    if numPop > 0 and numPop < groupsPerRowCol then popCols = numPop
    elseif numPop > 0 then popCols = groupsPerRowCol
    else popCols = 0 end
    local populatedWidth, populatedHeight
    if horizontal then
        populatedWidth = (popCols > 0) and (popCols * groupW + (popCols - 1) * groupSpacing) or 0
        populatedHeight = (popRows > 0) and (popRows * groupH + (popRows - 1) * rowColSpacing) or 0
    else
        populatedWidth = (popRows > 0) and (popRows * groupW + (popRows - 1) * rowColSpacing) or 0
        populatedHeight = (popCols > 0) and (popCols * groupH + (popCols - 1) * groupSpacing) or 0
    end

    local slotIndex = slot - 1
    local rcIdx = math.floor(slotIndex / groupsPerRowCol)
    local posInRC = slotIndex % groupsPerRowCol
    local isPartialRow = (popRem > 0 and rcIdx == popRows - 1)
    local groupRowGrowth = lp.groupRowGrowth or "START"
    if groupRowGrowth == "END" then
        rcIdx = (fullGridRC - 1) - rcIdx
    end
    local gInRC = isPartialRow and popRem or groupsPerRowCol









    local x, yDown
    if horizontal then
        local xOff = posInRC * (groupW + groupSpacing)
        local yOff = rcIdx * (groupH + rowColSpacing)
        if groupAnchor == "END" then
            local rcW = gInRC * groupW + (gInRC - 1) * groupSpacing
            xOff = (totalWidth - rcW) + posInRC * (groupW + groupSpacing)
        elseif groupAnchor == "CENTER" then
            local rcW = gInRC * groupW + (gInRC - 1) * groupSpacing
            xOff = (totalWidth - rcW) / 2 + posInRC * (groupW + groupSpacing)





            local rcCentered = rcIdx
            if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
            local wStart = (totalHeight - populatedHeight) / 2


            if lp.anchorToMain then wStart = 0; rcCentered = rcIdx end
            yOff = wStart + rcCentered * (groupH + rowColSpacing)
        end
        x = xOff
        local hdrTop
        if playerAnchor == "END" then

            local actualGroupHeight = playersInGroup * frameHeight + (playersInGroup - 1) * playerSpacing
            hdrTop = (totalHeight - yOff) - actualGroupHeight
        else
            hdrTop = yOff
        end
        yDown = hdrTop + posInGroup * (frameHeight + playerSpacing)
    else
        local xOff = rcIdx * (groupW + rowColSpacing)
        local yOff = posInRC * (groupH + groupSpacing)
        if groupAnchor == "END" then
            local rcH = gInRC * groupH + (gInRC - 1) * groupSpacing
            yOff = (totalHeight - rcH) + posInRC * (groupH + groupSpacing)
        elseif groupAnchor == "CENTER" then
            local rcH = gInRC * groupH + (gInRC - 1) * groupSpacing
            yOff = (totalHeight - rcH) / 2 + posInRC * (groupH + groupSpacing)

            local rcCentered = rcIdx
            if groupRowGrowth == "END" then rcCentered = rcIdx + popRows - fullGridRC end
            local wStart = (totalWidth - populatedWidth) / 2

            if lp.anchorToMain then wStart = 0; rcCentered = rcIdx end
            xOff = wStart + rcCentered * (groupW + rowColSpacing)
        end
        yDown = yOff
        local hdrLeft
        if playerAnchor == "END" then

            local actualGroupWidth = playersInGroup * frameWidth + (playersInGroup - 1) * playerSpacing
            hdrLeft = (totalWidth - xOff) - actualGroupWidth
        else
            hdrLeft = xOff
        end
        x = hdrLeft + posInGroup * (frameWidth + playerSpacing)
    end

    local retY = -yDown










    return x, retY
end





function SecureSort:CalculateRaidGroupContainerSize(activeGroupCount, layoutParams)
    local lp = layoutParams
    local frameWidth = lp.frameWidth
    local frameHeight = lp.frameHeight
    local playerSpacing = lp.playerSpacing
    local groupSpacing = lp.groupSpacing
    local rowColSpacing = lp.rowColSpacing
    local groupsPerRowCol = lp.groupsPerRowCol
    local horizontal = lp.horizontal
    

    local maxGroupWidth, maxGroupHeight
    if horizontal then
        maxGroupWidth = frameWidth
        maxGroupHeight = 5 * frameHeight + 4 * playerSpacing
    else
        maxGroupWidth = 5 * frameWidth + 4 * playerSpacing
        maxGroupHeight = frameHeight
    end
    

    local totalGroups = 8
    local numRowsCols = math.ceil(totalGroups / groupsPerRowCol)
    local maxCols = horizontal and groupsPerRowCol or numRowsCols
    local maxRows = horizontal and numRowsCols or groupsPerRowCol
    
    local totalWidth, totalHeight
    if horizontal then
        totalWidth = maxCols * maxGroupWidth + (maxCols - 1) * groupSpacing
        totalHeight = maxRows * maxGroupHeight + (maxRows - 1) * rowColSpacing
    else
        totalWidth = maxCols * maxGroupWidth + (maxCols - 1) * rowColSpacing
        totalHeight = maxRows * maxGroupHeight + (maxRows - 1) * groupSpacing
    end
    
    return totalWidth, totalHeight
end










function SecureSort:PositionRaidFrameToGroupSlot(frame, groupNum, posInGroup, playersInGroup, activeGroupList, layoutParams, container)



    if DF.debugLeakTest then
        local frameName = (frame and frame.GetName and frame:GetName()) or "?"
        local containerName = (container and container.GetName and container:GetName()) or "?"
        local isTestFrame = frame and frame.dfIsTestFrame and true or false
        DF:Say(string.format(
            "LEAK-TEST: PositionRaidFrameToGroupSlot frame=%s container=%s dfIsTestFrame=%s lp.testMode=%s DF.raidTestMode=%s",
            tostring(frameName),
            tostring(containerName),
            tostring(isTestFrame),
            tostring(layoutParams and layoutParams.testMode),
            tostring(DF.raidTestMode)
        ))
    end

    if not frame or not container then
        return false
    end







    if container == DF.raidContainer and DF.raidSeparatedHeaders then
        return false
    end

    local x, y = self:CalculateRaidGroupPosition(groupNum, posInGroup, playersInGroup, activeGroupList, layoutParams)






    local currentAnchor, _, currentRelAnchor, currentX, currentY = frame:GetPoint(1)
    if currentAnchor == "TOPLEFT" and currentRelAnchor == "TOPLEFT"
       and currentX and currentY
       and math.abs(currentX - x) <= 0.5 and math.abs(currentY - y) <= 0.5 then
        return false
    end

    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", container, "TOPLEFT", x, y)



    DF:SnapPointToPixelGrid(frame, (DF:GetFrameDB(frame) or {}).pixelPerfect)

    return true
end






local roleUpdateFrame = CreateFrame("Frame")
roleUpdateFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
roleUpdateFrame:RegisterEvent("INSPECT_READY")
roleUpdateFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
roleUpdateFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
roleUpdateFrame:SetScript("OnEvent", function(self, event, arg1)

    if event == "INSPECT_READY" then
        if arg1 then
            SecureSort:OnInspectReady(arg1)
        end
        return
    end
    



    if event == "PLAYER_SPECIALIZATION_CHANGED" then

        local playerSpecID = C_SpecializationInfo.GetSpecializationInfo(C_SpecializationInfo.GetSpecialization() or 0)
        if playerSpecID then
            SecureSort:CacheUnitSpec("player", playerSpecID)
        end

        if not InCombatLockdown() then


            if DF.FlatRaidFrames and DF.FlatRaidFrames.initialized then
                local rdb = DF:GetRaidDB()
                if rdb and not rdb.raidUseGroups then
                    DF.FlatRaidFrames:RequestSpecResort()
                else
                    DF:Debug("FLATRAID", "Skipping UpdateNameList from spec change: grouped mode active")
                end
            end
        end
        return
    end


    if event == "GROUP_ROSTER_UPDATE" then
        if not InCombatLockdown() then

            C_Timer.After(0.5, function()
                if not InCombatLockdown() then
                    SecureSort:ScanGroupForSpecs()
                end
            end)
        end
        return
    end
    

    if event == "PLAYER_REGEN_ENABLED" then

        if SecureSort.pendingInspectPartySort and not IsInRaid() then
            SecureSort.pendingInspectPartySort = false
            if DF.ApplyPartyGroupSorting then
                DF:ApplyPartyGroupSorting()
                DebugPrint("Applied pending inspect-driven party sort after combat")
            end
        end
        

        SecureSort:ProcessInspectQueue()
    end
end)



















local specScanFrame = CreateFrame("Frame")
specScanFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
specScanFrame:SetScript("OnEvent", function()

    C_Timer.After(2, function()
        if not InCombatLockdown() and (IsInGroup() or IsInRaid()) then
            SecureSort:ScanGroupForSpecs()
        end
    end)
end)




