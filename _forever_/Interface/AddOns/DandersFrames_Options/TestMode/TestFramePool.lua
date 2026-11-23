











local DF = DandersFrames


DF.testPartyFrames = {}
DF.testRaidFrames = {}


DF.testPartyContainer = nil
DF.testRaidContainer = nil


DF.testFramePoolInitialized = false




local function CreateTestContainers()
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    

    if not DF.testPartyContainer then
        local scale = db.frameScale or 1.0
        DF.testPartyContainer = CreateFrame("Frame", "DandersTestPartyContainer", UIParent)
        DF.testPartyContainer:SetScale(scale)
        DF.testPartyContainer:SetPoint("CENTER", UIParent, "CENTER", (db.anchorX or 0) / scale, (db.anchorY or 0) / scale)
        DF.testPartyContainer:SetSize(500, 200)
        DF.testPartyContainer:Hide()
    end


    if not DF.testRaidContainer then
        local raidScale = raidDb.frameScale or 1.0
        DF.testRaidContainer = CreateFrame("Frame", "DandersTestRaidContainer", UIParent)
        DF.testRaidContainer:SetScale(raidScale)
        DF.testRaidContainer:SetPoint("CENTER", UIParent, "CENTER", (raidDb.raidAnchorX or 0) / raidScale, (raidDb.raidAnchorY or 0) / raidScale)
        DF.testRaidContainer:SetSize(600, 400)
        DF.testRaidContainer:Hide()
    end
end




local function CreateTestFrame(index, isRaid)
    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local parent = isRaid and DF.testRaidContainer or DF.testPartyContainer
    

    local frameName
    if isRaid then
        frameName = "DandersTestRaidFrame" .. index
    else
        frameName = "DandersTestPartyFrame" .. index
    end
    


    local frame = CreateFrame("Button", frameName, parent)
    frame:SetSize(db.frameWidth or 120, db.frameHeight or 50)
    

    frame.index = index
    frame.isRaidFrame = isRaid
    frame.dfIsTestFrame = true
    frame.dfIsDandersFrame = true
    

    if isRaid then
        frame.unit = "raid" .. index
    else
        frame.unit = index == 0 and "player" or ("party" .. index)
    end
    

    frame:EnableMouse(true)
    frame:RegisterForClicks("AnyUp")
    


    if DF.CreateFrameElements then
        DF:CreateFrameElements(frame, isRaid)
    end
    


    if DF.ApplyFrameStyle then
        DF:ApplyFrameStyle(frame)
    end
    









    frame:SetScript("OnEnter", function(self)
        self.dfIsHovered = true
        if DF.UpdateHighlights then DF:UpdateHighlights(self) end
        if DF.RefreshFrameFadeForHover then DF:RefreshFrameFadeForHover(self) end
        if DF.ShowBindingTooltip then DF:ShowBindingTooltip(self) end
    end)
    frame:SetScript("OnLeave", function(self)
        self.dfIsHovered = false
        if DF.UpdateHighlights then DF:UpdateHighlights(self) end
        if DF.RefreshFrameFadeForHover then DF:RefreshFrameFadeForHover(self) end
        if DFBindingTooltip then DFBindingTooltip:Hide(); DFBindingTooltip.anchorFrame = nil end
    end)




    frame:SetScript("OnClick", function(self, button)
        local TL = DF.TestLabels
        if TL and TL.HandleClick then TL:HandleClick(self, button) end
    end)


    frame:Hide()

    return frame
end




function DF:CreateTestFramePool()
    if DF.testFramePoolInitialized then return end
    

    CreateTestContainers()
    

    for i = 0, 4 do
        DF.testPartyFrames[i] = CreateTestFrame(i, false)
    end
    

    for i = 1, 40 do
        DF.testRaidFrames[i] = CreateTestFrame(i, true)
    end
    
    DF.testFramePoolInitialized = true
end




function DF:PositionTestPartyContainer()
    if not DF.testPartyContainer then return end

    local db = DF:GetDB()
    local scale = db.frameScale or 1.0
    DF.testPartyContainer:SetScale(scale)
    DF.testPartyContainer:ClearAllPoints()
    DF.testPartyContainer:SetPoint("CENTER", UIParent, "CENTER", (db.anchorX or 0) / scale, (db.anchorY or 0) / scale)
end






function DF:PositionTestRaidContainer()
    if not DF.testRaidContainer then return end

    if DF.raidContainer and DF.UpdateRaidContainerPosition then
        DF:UpdateRaidContainerPosition()
        return
    end



    local db = DF:GetRaidDB()
    local raidScale = db.frameScale or 1.0
    local ax, ay = 0, 0
    if DF.ComputeRaidMainGroupAnchorOffset then
        ax, ay = DF:ComputeRaidMainGroupAnchorOffset()
    end
    DF.testRaidContainer:SetScale(raidScale)
    DF.testRaidContainer:ClearAllPoints()
    DF.testRaidContainer:SetPoint("CENTER", UIParent, "CENTER",
        ((db.raidAnchorX or 0) + ax) / raidScale, ((db.raidAnchorY or 0) + ay) / raidScale)
end





