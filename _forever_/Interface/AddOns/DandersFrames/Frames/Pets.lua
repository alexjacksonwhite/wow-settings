local addonName, DF = ...







DF.petFrames = DF.petFrames or {}
DF.partyPetFrames = DF.partyPetFrames or {}
DF.raidPetFrames = DF.raidPetFrames or {}




DF.arenaPetFrames = DF.arenaPetFrames or {}


DF.testPetFrames = DF.testPetFrames or {}
DF.testRaidPetFrames = DF.testRaidPetFrames or {}



















local PET_TRACK_PARTY = "party"
local PET_TRACK_RAID  = "raid"
local PET_TRACK_ARENA = "arena"




local PET_TRACK_TEST_PARTY = "test-party"
local PET_TRACK_TEST_RAID  = "test-raid"

local activePetTrack, activePetTrackFrameTime







function DF:ActivePetTrack()
    local now = GetTime()
    if activePetTrackFrameTime == now and activePetTrack then
        return activePetTrack
    end

    local track
    if DF.raidTestMode then
        track = PET_TRACK_TEST_RAID
    elseif DF.testMode then
        track = PET_TRACK_TEST_PARTY
    elseif DF.IsInArena and DF:IsInArena() then
        track = PET_TRACK_ARENA
    elseif IsInRaid() then
        track = PET_TRACK_RAID
    else
        track = PET_TRACK_PARTY
    end

    activePetTrack = track
    activePetTrackFrameTime = now
    return track
end







function DF:PetFrameTrackActive(frame)
    if not frame then return false end


    if not frame.dfPetTrack then return true end
    return frame.dfPetTrack == DF:ActivePetTrack()
end

















local petAnchorFrame = CreateFrame("Frame")
petAnchorFrame:Hide()
petAnchorFrame:SetScript("OnUpdate", function(self)
    self:Hide()
    if DF.UpdateAllPetFramePositions then DF:UpdateAllPetFramePositions() end
end)





function DF:InvalidatePetAnchors()
    petAnchorFrame:Show()
end





function DF:CreatePetFrame(unit, ownerFrame, isRaid, track)
    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local parent = ownerFrame or (isRaid and DF.raidContainer or DF.container)







    local frameName
    if track == PET_TRACK_ARENA then
        frameName = "DandersFrames_ArenaPet_" .. unit:gsub("pet", "Pet")
    else
        frameName = "DandersFrames_Pet_" .. unit:gsub("pet", "Pet")
    end

    local frame = CreateFrame("Button", frameName, parent, "SecureUnitButtonTemplate,SecureHandlerEnterLeaveTemplate")
    frame:SetSize(db.petFrameWidth or 80, db.petFrameHeight or 20)
    frame.unit = unit
    frame.ownerFrame = ownerFrame
    frame.isPetFrame = true
    frame.isRaidFrame = isRaid



    frame.dfPetTrack = track
    frame.dfIsDandersFrame = true
    

    frame:SetAttribute("unit", unit)

    

    frame.background = frame:CreateTexture(nil, "BACKGROUND")
    frame.background:SetAllPoints()
    frame.background:SetColorTexture(0.1, 0.1, 0.1, 0.8)
    

    frame.healthBar = CreateFrame("StatusBar", nil, frame)
    frame.healthBar:SetAllPoints()
    frame.healthBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    frame.healthBar:SetMinMaxValues(0, 100)
    frame.healthBar:SetValue(100)
    frame.healthBar:SetStatusBarColor(0, 0.8, 0)
    

    frame.healthBar.bg = frame.healthBar:CreateTexture(nil, "BACKGROUND")
    frame.healthBar.bg:SetAllPoints()
    frame.healthBar.bg:SetColorTexture(0.2, 0.2, 0.2, 0.8)



    frame.powerBar = CreateFrame("StatusBar", nil, frame)
    frame.powerBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    frame.powerBar:SetMinMaxValues(0, 100)
    frame.powerBar:SetValue(100)
    frame.powerBar:SetStatusBarColor(0.2, 0.4, 0.9)
    frame.powerBar.bg = frame.powerBar:CreateTexture(nil, "BACKGROUND")
    frame.powerBar.bg:SetAllPoints()
    frame.powerBar.bg:SetColorTexture(0.1, 0.1, 0.1, 0.8)
    frame.powerBar:Hide()
    













    frame.border = DF.Border:New(frame, { frameLevelOffset = 14 })
    


    frame.nameText = frame.healthBar:CreateFontString(nil, "OVERLAY")
    frame.nameText:SetFontObject(GameFontNormal)
    frame.nameText:SetPoint("CENTER", 0, 0)
    frame.nameText:SetTextColor(1, 1, 1)
    frame.nameText:SetText("")


    frame.healthText = frame.healthBar:CreateFontString(nil, "OVERLAY")
    frame.healthText:SetFontObject(GameFontNormal)
    frame.healthText:SetPoint("RIGHT", -2, 0)
    frame.healthText:SetTextColor(1, 1, 1)
    frame.healthText:SetText("")
    frame.healthText:Hide()
    

    local ownerUnit = unit:gsub("pet", "")
    if ownerUnit == "" then ownerUnit = "player" end
    frame.ownerUnit = ownerUnit
    

    frame:SetScript("OnEvent", function(self, event, ...)
        DF:OnPetFrameEvent(self, event, ...)
    end)
    




    frame:RegisterUnitEvent("UNIT_HEALTH", unit, ownerUnit)
    frame:RegisterUnitEvent("UNIT_MAXHEALTH", unit)
    frame:RegisterUnitEvent("UNIT_NAME_UPDATE", unit)
    frame:RegisterUnitEvent("UNIT_FLAGS", unit, ownerUnit)
    frame:RegisterUnitEvent("UNIT_PET", ownerUnit)
    frame:RegisterUnitEvent("UNIT_POWER_UPDATE", unit)
    frame:RegisterUnitEvent("UNIT_MAXPOWER", unit)
    frame:RegisterUnitEvent("UNIT_DISPLAYPOWER", unit)
    
    












    local function OnPetFrameEnter(self)
        local fdb = DF:GetFrameDB(self)
        if DF.NoteTooltipHover then DF:NoteTooltipHover(self, OnPetFrameEnter) end
        if not fdb or not fdb.tooltipFrameEnabled then return end
        if DF.TooltipAllowed and not DF:TooltipAllowed(fdb, "Frame", "pet") then
            if DF.HideOwnedTooltip then DF:HideOwnedTooltip(self, "pet") end
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetUnit(self.unit)
        GameTooltip:Show()
    end

    frame:HookScript("OnEnter", OnPetFrameEnter)

    frame:HookScript("OnLeave", function(self)
        if DF.ClearTooltipHover then DF:ClearTooltipHover(self) end
        GameTooltip:Hide()
    end)
    

    DF:RegisterFrameForPing(frame)
    

    DF:RegisterFrameWithClickCast(frame)
    

    frame:Hide()
    
    return frame
end






function DF:CreateTestPetFrame(unit, ownerTestFrame, isRaid)
    local db = isRaid and DF:GetRaidDB() or DF:GetDB()
    local parent = ownerTestFrame or (isRaid and DF.testRaidContainer or DF.testPartyContainer)


    local frameName = "DandersFrames_TestPet_" .. unit:gsub("pet", "Pet")



    local frame = CreateFrame("Button", frameName, parent)
    frame:SetSize(db.petFrameWidth or 80, db.petFrameHeight or 20)
    frame.unit = unit
    frame.ownerFrame = ownerTestFrame
    frame.isPetFrame = true
    frame.isRaidFrame = isRaid
    frame.dfIsTestFrame = true
    frame.dfIsDandersFrame = true


    local ownerUnit = unit:gsub("pet", "")
    if ownerUnit == "" then ownerUnit = "player" end
    frame.ownerUnit = ownerUnit


    frame.background = frame:CreateTexture(nil, "BACKGROUND")
    frame.background:SetAllPoints()
    frame.background:SetColorTexture(0.1, 0.1, 0.1, 0.8)


    frame.healthBar = CreateFrame("StatusBar", nil, frame)
    frame.healthBar:SetAllPoints()
    frame.healthBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    frame.healthBar:SetMinMaxValues(0, 100)
    frame.healthBar:SetValue(100)
    frame.healthBar:SetStatusBarColor(0, 0.8, 0)


    frame.healthBar.bg = frame.healthBar:CreateTexture(nil, "BACKGROUND")
    frame.healthBar.bg:SetAllPoints()
    frame.healthBar.bg:SetColorTexture(0.2, 0.2, 0.2, 0.8)



    frame.powerBar = CreateFrame("StatusBar", nil, frame)
    frame.powerBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    frame.powerBar:SetMinMaxValues(0, 100)
    frame.powerBar:SetValue(100)
    frame.powerBar:SetStatusBarColor(0.2, 0.4, 0.9)
    frame.powerBar.bg = frame.powerBar:CreateTexture(nil, "BACKGROUND")
    frame.powerBar.bg:SetAllPoints()
    frame.powerBar.bg:SetColorTexture(0.1, 0.1, 0.1, 0.8)
    frame.powerBar:Hide()














    frame.border = DF.Border:New(frame, { frameLevelOffset = 14 })



    frame.nameText = frame.healthBar:CreateFontString(nil, "OVERLAY")
    frame.nameText:SetFontObject(GameFontNormal)
    frame.nameText:SetPoint("CENTER", 0, 0)
    frame.nameText:SetTextColor(1, 1, 1)
    frame.nameText:SetText("")


    frame.healthText = frame.healthBar:CreateFontString(nil, "OVERLAY")
    frame.healthText:SetFontObject(GameFontNormal)
    frame.healthText:SetPoint("RIGHT", -2, 0)
    frame.healthText:SetTextColor(1, 1, 1)
    frame.healthText:SetText("")
    frame.healthText:Hide()





    frame:Hide()

    return frame
end





function DF:InitializeTestPetFrames()

    for i = 0, 4 do
        if not DF.testPetFrames[i] and DF.testPartyFrames[i] then
            local unit = i == 0 and "pet" or ("partypet" .. i)
            DF.testPetFrames[i] = DF:CreateTestPetFrame(unit, DF.testPartyFrames[i], false)
        end
    end
end

function DF:InitializeTestRaidPetFrames()

    for i = 1, 40 do
        if not DF.testRaidPetFrames[i] and DF.testRaidFrames[i] then
            DF.testRaidPetFrames[i] = DF:CreateTestPetFrame("raidpet" .. i, DF.testRaidFrames[i], true)
        end
    end
end





function DF:HideAllTestPetFrames()
    for i = 0, 4 do
        if DF.testPetFrames[i] then DF.testPetFrames[i]:Hide() end
    end

    DF:HidePetGroupContainer(DF.petGroupContainer)
end

function DF:HideAllTestRaidPetFrames()
    for i = 1, 40 do
        if DF.testRaidPetFrames[i] then DF.testRaidPetFrames[i]:Hide() end
    end
    DF:HidePetGroupContainer(DF.raidPetGroupContainer)
end









local RefreshPetFrame




local function recoverIfHidden(frame)
    if frame.dfPetHidden and UnitExists(frame.unit)
        and not UnitIsDeadOrGhost(frame.ownerUnit) then
        RefreshPetFrame(frame)

        DF:RefreshPetAuraRows(frame)
        return true
    end
    return false
end

function DF:OnPetFrameEvent(frame, event, unit, ...)










    if not DF:PetFrameTrackActive(frame) then return end


    if event == "UNIT_PET" then
        if unit == frame.ownerUnit then

            if UnitExists(frame.unit) and not UnitIsDeadOrGhost(frame.ownerUnit) then
                DF:SetPetFrameVisible(frame, true)
                DF:UpdatePetHealth(frame)
                DF:UpdatePetName(frame)


                DF:UpdatePetAuras(frame)
                DF:RefreshPetAuraRows(frame)
            else
                DF:SetPetFrameVisible(frame, false)
            end
        end
        return
    end
    



















    if unit == frame.ownerUnit then
        if event == "UNIT_HEALTH" or event == "UNIT_FLAGS" then

            if UnitIsDeadOrGhost(frame.ownerUnit) then
                DF:SetPetFrameVisible(frame, false)
            else



                if not recoverIfHidden(frame) and UnitExists(frame.unit) then
                    DF:SetPetFrameVisible(frame, true)
                    DF:UpdatePetHealth(frame)
                end
            end
        end
        return
    end


    if unit ~= frame.unit then return end

    if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then

        if not recoverIfHidden(frame) then
            DF:UpdatePetHealth(frame)
        end
    elseif event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" or event == "UNIT_DISPLAYPOWER" then
        DF:UpdatePetPower(frame)
    elseif event == "UNIT_NAME_UPDATE" then
        DF:UpdatePetName(frame)
    elseif event == "UNIT_FLAGS" then


        if not UnitExists(frame.unit) then
            DF:SetPetFrameVisible(frame, false)
        else
            recoverIfHidden(frame)
        end
    end
end










function DF:HidePetGroupContainer(container)
    if container and not InCombatLockdown() then container:Hide() end
end



function DF:SetPetFrameVisible(frame, visible)
    if not frame then return end




    if visible then
        local db = DF:GetFrameDB(frame)
        if not (db and db.petEnabled) then
            visible = false
        end
    end

    if visible then

        frame.dfPetHidden = false

        frame:SetAlpha(1)




















        if not InCombatLockdown() then
            local owner = frame.ownerFrame
            if owner then




                local okS = pcall(frame.SetFrameStrata, frame, owner:GetFrameStrata())
                local okL = pcall(frame.SetFrameLevel, frame, owner:GetFrameLevel() + 15)
                if not (okS and okL) and not frame._dfPetLayerWarned then
                    frame._dfPetLayerWarned = true
                    if DF:DebugActive("PET") then
                        DF:DebugWarn("PET", "SetPetFrameVisible: %s layering refused (strata=%s level=%s) - pet may render under a neighbour",
                            frame.unit or "?", tostring(okS), tostring(okL))
                    end
                end
            end
            frame:Show()



            frame._dfPetLockdownWarned = nil
        else






            if not frame._dfPetLockdownWarned then
                frame._dfPetLockdownWarned = true
                DF:Debug("PET", "SetPetFrameVisible: %s wants SHOW but InCombatLockdown - using alpha only", frame.unit or "?")
            end
        end
    else

        frame.dfPetHidden = true
        frame:SetAlpha(0)

        if not InCombatLockdown() then
            frame:Hide()
        end
    end








    if InCombatLockdown() then
        DF.pendingPetVisibilityUpdate = true
    end
end











function DF:ApplyPetHealthText(frame, db, testPct)
    if not frame or not frame.healthText then return end

    local hideLegacyText = DF:IsLegacyTextHidden(frame)
    if db.petShowHealthText and not hideLegacyText then
        if testPct then
            frame.healthText:SetFormattedText("%.0f%%", testPct)
        else


            local success = pcall(function()
                frame.healthText:SetFormattedText("%.0f%%", DF.GetSafeHealthPercent(frame.unit))
            end)
            if not success then
                frame.healthText:SetText("")
            end
        end
        frame.healthText:Show()
    else
        frame.healthText:Hide()
    end
end

function DF:UpdatePetHealth(frame)
    if not frame or not frame.unit then return end
    
    local unit = frame.unit
    local db = DF:GetFrameDB(frame)
    

    if not UnitExists(unit) then 
        DF:SetPetFrameVisible(frame, false)
        return 
    end
    

    local ownerUnit = unit:gsub("pet", "")
    if ownerUnit == "" then ownerUnit = "player" end
    if UnitIsDeadOrGhost(ownerUnit) then
        DF:SetPetFrameVisible(frame, false)
        return
    end
    

    DF:SetPetFrameVisible(frame, true)
    

    DF.SetHealthBarValue(frame.healthBar, unit, frame)
    
    DF:ApplyPetHealthText(frame, db)

    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "health") end


    DF:ApplyPetHealthColor(frame, db, ownerUnit, unit)
end












local PET_HEALTH_STOPS = {
    { pos = 0.0, r = 1, g = 0,   b = 0 },
    { pos = 0.5, r = 1, g = 0.8, b = 0 },
    { pos = 1.0, r = 0, g = 0.8, b = 0 },
}

local function PetGradientRGB(pct)
    pct = math.max(0, math.min(1, pct or 1))
    for i = 1, #PET_HEALTH_STOPS - 1 do
        local a, b = PET_HEALTH_STOPS[i], PET_HEALTH_STOPS[i + 1]
        if pct <= b.pos then
            local span = b.pos - a.pos
            local t = span > 0 and ((pct - a.pos) / span) or 0
            return a.r + (b.r - a.r) * t,
                   a.g + (b.g - a.g) * t,
                   a.b + (b.b - a.b) * t
        end
    end
    local last = PET_HEALTH_STOPS[#PET_HEALTH_STOPS]
    return last.r, last.g, last.b
end

function DF:ApplyPetHealthColor(frame, db, ownerUnit, unit, test)
    if not (frame and frame.healthBar and db) then return end

    local mode = db.petHealthColorMode





    if mode == "HAPPINESS" then
        local c = frame.dfHappinessHealth
        if c then
            frame.healthBar:SetStatusBarColor(c.r, c.g, c.b)
            return
        end
        mode = "HEALTH"
    end

    if mode == "CLASS" then
        local class = test and test.class
        if not class and ownerUnit then
            local _, c = UnitClass(ownerUnit)
            class = c
        end
        if class then
            local color = DF:GetClassColor(class)
            if color then
                frame.healthBar:SetStatusBarColor(color.r, color.g, color.b)
                return
            end
        end
    elseif mode == "HEALTH" then
        if test then
            local tex = frame.healthBar:GetStatusBarTexture()
            if tex then
                tex:SetVertexColor(PetGradientRGB(test.pct))
                return
            end
        else

            local curve = DF:GetPetHealthGradientCurve()
            if curve then
                local success = pcall(function()
                    local color = UnitHealthPercent(unit, true, curve)
                    if color and color.GetRGB then
                        local tex = frame.healthBar:GetStatusBarTexture()
                        if tex then
                            tex:SetVertexColor(color:GetRGB())
                        end
                    end
                end)
                if success then
                    return
                end
            end
        end

        frame.healthBar:SetStatusBarColor(0, 0.8, 0)
        return
    elseif mode == "CUSTOM" then
        local c = db.petHealthColor or {r = 0, g = 0.8, b = 0}
        frame.healthBar:SetStatusBarColor(c.r, c.g, c.b)
        return
    end


    frame.healthBar:SetStatusBarColor(0, 0.8, 0)
end


function DF:GetPetHealthGradientCurve()
    if not DF.petHealthCurve then

        if C_CurveUtil and C_CurveUtil.CreateColorCurve then
            local curve = C_CurveUtil.CreateColorCurve()
            curve:SetType(Enum.LuaCurveType.Linear)
            

            local red = CreateColor(1, 0, 0, 1)
            local yellow = CreateColor(1, 0.8, 0, 1)
            local green = CreateColor(0, 0.8, 0, 1)
            
            curve:AddPoint(0, red)
            curve:AddPoint(0.5, yellow)
            curve:AddPoint(1, green)
            
            DF.petHealthCurve = curve
        end
    end
    return DF.petHealthCurve
end


function DF:GetPetPowerColor(unit, db)
    if db.petPowerColorMode == "CUSTOM" then
        local c = db.petPowerColor or {r = 0.2, g = 0.4, b = 0.9}
        return c.r, c.g, c.b
    end

    local _, token = UnitPowerType(unit)
    local c = token and PowerBarColor and PowerBarColor[token]
    if c then return c.r, c.g, c.b end
    return 0.2, 0.4, 0.9
end



function DF:UpdatePetPower(frame)
    if not frame or not frame.unit or not frame.powerBar then return end

    local db = DF:GetFrameDB(frame)
    if not db.petShowPowerBar then
        frame.powerBar:Hide()
        return
    end

    local unit = frame.unit
    if not UnitExists(unit) then
        frame.powerBar:Hide()
        return
    end

    local power = UnitPower(unit)
    local maxPower = UnitPowerMax(unit)





    if type(power) ~= "number" or type(maxPower) ~= "number" then
        frame.powerBar:Hide()
        return
    end

    frame.powerBar:SetMinMaxValues(0, maxPower)
    frame.powerBar:SetValue(power)

    local r, g, b = DF:GetPetPowerColor(unit, db)
    frame.powerBar:SetStatusBarColor(r, g, b, 1)
    frame.powerBar:Show()
end


function DF:ApplyPetFrameStyle(frame)
    if not frame then return end
    if InCombatLockdown() then return end

    local db = DF:GetFrameDB(frame)


    local width = db.petFrameWidth or 80
    local height = db.petFrameHeight or 20
    

    local isGroupedMode = db.petGroupMode == "GROUPED"
    
    if not isGroupedMode and frame.ownerFrame then
        if db.petMatchOwnerWidth then
            width = frame.ownerFrame:GetWidth()
        end
        if db.petMatchOwnerHeight then
            height = frame.ownerFrame:GetHeight()
        end
    end

    frame:SetSize(width, height)










    if frame.ownerFrame then
        pcall(function()
            frame:SetFrameStrata(frame.ownerFrame:GetFrameStrata())
            frame:SetFrameLevel(frame.ownerFrame:GetFrameLevel() + 15)
        end)
    end
    

    local texture = db.petTexture or "Interface\\TargetingFrame\\UI-StatusBar"
    DF:SafeSetStatusBarTexture(frame.healthBar, texture)
    DF:SafeSetTexture(frame.healthBar.bg, texture)
    

    local bgColor = db.petBackgroundColor or {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
    frame.background:SetColorTexture(bgColor.r, bgColor.g, bgColor.b, bgColor.a or 0.8)
    

    local healthBgColor = db.petHealthBgColor or {r = 0.2, g = 0.2, b = 0.2, a = 0.8}
    frame.healthBar.bg:SetVertexColor(healthBgColor.r, healthBgColor.g, healthBgColor.b, healthBgColor.a or 0.8)



    if frame.powerBar then
        frame.healthBar:ClearAllPoints()
        if db.petShowPowerBar then
            local powerHeight = db.petPowerBarHeight or 4
            frame.healthBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
            frame.healthBar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, powerHeight)
            frame.powerBar:ClearAllPoints()
            frame.powerBar:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, powerHeight)
            frame.powerBar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
            DF:SafeSetStatusBarTexture(frame.powerBar, texture)
            DF:SafeSetTexture(frame.powerBar.bg, texture)
            frame.powerBar:Show()
        else
            frame.healthBar:SetAllPoints(frame)
            frame.powerBar:Hide()
        end
    end







    if frame.border then
        DF.Border:Apply(frame.border, DF.Border:BuildSpec(db, "pet"))


        if frame.dfHappinessBorder and DF.PetHappiness then
            DF.PetHappiness.PaintBorder(frame.border, frame.dfHappinessBorder, db.petBorderColor)
        end
    end
    

    local nameFont = db.petNameFont or "Fonts\\FRIZQT__.TTF"
    local nameFontSize = db.petNameFontSize or 9
    local nameFontOutline = db.petNameFontOutline or "OUTLINE"
    DF:SafeSetFont(frame.nameText, nameFont, nameFontSize, nameFontOutline)


    frame.nameText:ClearAllPoints()
    local nameAnchor = db.petNameAnchor or "CENTER"
    local nameX = db.petNameX or 0
    local nameY = db.petNameY or 0
    frame.nameText:SetPoint(nameAnchor, frame.healthBar, nameAnchor, nameX, nameY)
    


    local nameColor = frame.dfHappinessName or db.petNameColor or {r = 1, g = 1, b = 1}
    frame.nameText:SetTextColor(nameColor.r, nameColor.g, nameColor.b)
    

    if frame.healthText then
        local healthFont = db.petHealthFont or "Fonts\\ARIALN.TTF"
        local healthFontSize = db.petHealthFontSize or 8
        local healthFontOutline = db.petHealthFontOutline or "OUTLINE"
        DF:SafeSetFont(frame.healthText, healthFont, healthFontSize, healthFontOutline)
        

        frame.healthText:ClearAllPoints()
        local healthAnchor = db.petHealthAnchor or "RIGHT"
        local healthX = db.petHealthX or -2
        local healthY = db.petHealthY or 0
        frame.healthText:SetPoint(healthAnchor, frame.healthBar, healthAnchor, healthX, healthY)
        

        local healthColor = db.petHealthTextColor or {r = 1, g = 1, b = 1}
        frame.healthText:SetTextColor(healthColor.r, healthColor.g, healthColor.b)
    end


    if DF.IS_FOREVER and DF.PetHappiness then DF.PetHappiness:UpdateGroupFrame(frame) end
end




function DF:UpdatePetName(frame, testName)
    if not frame or not frame.unit then return end
    if testName == nil and not UnitExists(frame.unit) then return end


    if DF:IsLegacyTextHidden(frame) then
        if frame.nameText then frame.nameText:Hide() end
        return
    elseif frame.nameText and not frame.nameText:IsShown() then
        frame.nameText:Show()
    end

    local name = testName or GetUnitName(frame.unit, true)
    if name then





        local db = DF:GetFrameDB(frame)
        local maxLen = db.petNameMaxLength or 12
        if maxLen > 0 and DF:UTF8Len(name) > maxLen then
            name = DF:UTF8Sub(name, 1, maxLen) .. "..."
        end
        frame.nameText:SetText(name)
    end

    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "name") end
end

function DF:UpdatePetFrame(frame)
    if not frame then return end

    local db = DF:GetFrameDB(frame)


    local ownerUnit = frame.unit:gsub("pet", "")
    if ownerUnit == "" then ownerUnit = "player" end


    local isInTestMode = DF:FrameInTestScope(frame, frame.isRaidFrame and "raid" or "party")

    if isInTestMode then

        if db.testShowPets == false then
            DF:Debug("PET", "UpdatePetFrame: %s HIDDEN (testShowPets=false)", frame.unit)
            DF:SetPetFrameVisible(frame, false)
            return
        end

        DF:ApplyPetFrameStyle(frame)
        DF:UpdatePetFrameTestMode(frame)
        DF:SetPetFrameVisible(frame, true)
        DF:UpdatePetAuras(frame)

        if DF.IS_FOREVER and DF.PetHappiness then DF.PetHappiness:UpdateGroupFrame(frame) end
        return
    end


    local unitExists = UnitExists(frame.unit)
    local ownerDead = UnitIsDeadOrGhost(ownerUnit)
    local shouldShow = unitExists and not ownerDead
    if shouldShow then

        DF:ApplyPetFrameStyle(frame)

        DF:UpdatePetHealth(frame)
        DF:UpdatePetName(frame)
        DF:UpdatePetPower(frame)
        DF:SetPetFrameVisible(frame, true)
        DF:UpdatePetAuras(frame)


        if DF.IS_FOREVER and DF.PetHappiness then DF.PetHappiness:UpdateGroupFrame(frame) end
    else
        DF:SetPetFrameVisible(frame, false)
    end


    if frame.dfLastPetVisible ~= shouldShow then
        frame.dfLastPetVisible = shouldShow
        if DF:DebugActive("PET") then
            DF:Debug("PET", "UpdatePetFrame: %s %s (unitExists=%s ownerDead=%s)",
                tostring(frame.unit), shouldShow and "VISIBLE" or "HIDDEN",
                tostring(unitExists), tostring(ownerDead))
        end
    end
end


function DF:UpdatePetFrameTestMode(frame)
    if not frame then return end




    local petNames = {"Wolf", "Cat", "Bear", "Imp", "Voidwalker", "Felguard", "Water Elemental", "Ghoul", "Treant", "Earth Elemental"}
    local index = 1
    if frame.unit:match("partypet(%d+)") then
        index = tonumber(frame.unit:match("partypet(%d+)")) or 1
    elseif frame.unit:match("raidpet(%d+)") then
        index = tonumber(frame.unit:match("raidpet(%d+)")) or 1
    end
    DF:UpdatePetName(frame, petNames[((index - 1) % #petNames) + 1])


    local healthPercent = 0.6 + (math.random() * 0.4)
    frame.healthBar:SetMinMaxValues(0, 1)
    frame.healthBar:SetValue(healthPercent)




    local ownerTest = frame.ownerFrame and DF:GetTestDataForFrame(frame.ownerFrame)
    DF:ApplyPetHealthColor(frame, DF:GetFrameDB(frame), frame.ownerUnit, frame.unit,
        { pct = healthPercent, class = ownerTest and ownerTest.class })


    if frame.powerBar then
        local db = DF:GetFrameDB(frame)
        if db.petShowPowerBar then
            local powerPercent = 0.4 + (math.random() * 0.6)
            frame.powerBar:SetMinMaxValues(0, 1)
            frame.powerBar:SetValue(powerPercent)
            local r, g, b = DF:GetPetPowerColor(frame.unit, db)
            frame.powerBar:SetStatusBarColor(r, g, b)
            frame.powerBar:Show()
        else
            frame.powerBar:Hide()
        end
    end



    DF:ApplyPetHealthText(frame, DF:GetFrameDB(frame), healthPercent * 100)



    if DF.UpdateTextDesigner then
        DF:UpdateTextDesigner(frame, "health")
    end
end


function DF:LightweightUpdatePetFrames()

    if DF.testMode then
        for i = 0, 4 do
            if DF.testPetFrames[i] then
                DF:ApplyPetFrameStyle(DF.testPetFrames[i])
                DF:PositionPetFrame(DF.testPetFrames[i])
            end
        end
    elseif DF:ActivePetTrack() == PET_TRACK_PARTY then




        if DF.petFrames.player then
            DF:ApplyPetFrameStyle(DF.petFrames.player)
            DF:PositionPetFrame(DF.petFrames.player)
        end
        for i = 1, 4 do
            if DF.partyPetFrames[i] then
                DF:ApplyPetFrameStyle(DF.partyPetFrames[i])
                DF:PositionPetFrame(DF.partyPetFrames[i])
            end
        end
    end


    if DF.raidTestMode then
        for i = 1, 40 do
            if DF.testRaidPetFrames[i] then
                DF:ApplyPetFrameStyle(DF.testRaidPetFrames[i])
                DF:PositionPetFrame(DF.testRaidPetFrames[i])
            end
        end
    else




        local track = DF:ActivePetTrack()


        if track == PET_TRACK_RAID then
            for i = 1, 40 do
                if DF.raidPetFrames[i] then
                    DF:ApplyPetFrameStyle(DF.raidPetFrames[i])
                    DF:PositionPetFrame(DF.raidPetFrames[i])
                end
            end
        end



        if track == PET_TRACK_ARENA then
            for i = 1, 5 do
                if DF.arenaPetFrames[i] then
                    DF:ApplyPetFrameStyle(DF.arenaPetFrames[i])
                    DF:PositionPetFrame(DF.arenaPetFrames[i])
                end
            end
        end
    end
end





function DF:PositionPetFrame(frame)
    if not frame then return end










    if not frame.dfIsTestFrame and InCombatLockdown() then
        DF.pendingPetPositionUpdate = true
        return
    end

    local db = DF:GetFrameDB(frame)


    if db.petGroupMode == "GROUPED" then

        return
    end
    





    if not (DF.testMode or DF.raidTestMode) and frame.ownerUnit and DF.GetFrameForUnit then
        frame.ownerFrame = DF:GetFrameForUnit(frame.ownerUnit) or frame.ownerFrame
    end
    if not frame.ownerFrame then return end

    local anchor = db.petAnchor or "BOTTOM"
    local offsetX = db.petOffsetX or 0
    local offsetY = db.petOffsetY or -2
    
    frame:ClearAllPoints()
    frame:SetParent(frame.ownerFrame:GetParent())
    
    if anchor == "BOTTOM" then
        frame:SetPoint("TOP", frame.ownerFrame, "BOTTOM", offsetX, offsetY)
    elseif anchor == "TOP" then
        frame:SetPoint("BOTTOM", frame.ownerFrame, "TOP", offsetX, -offsetY)
    elseif anchor == "LEFT" then
        frame:SetPoint("RIGHT", frame.ownerFrame, "LEFT", offsetX, offsetY)
    elseif anchor == "RIGHT" then
        frame:SetPoint("LEFT", frame.ownerFrame, "RIGHT", offsetX, offsetY)
    end
end





function DF:CreatePetGroupContainer()
    if DF.petGroupContainer then return DF.petGroupContainer end
    
    local container = CreateFrame("Frame", "DandersFrames_PetGroupContainer", UIParent)
    container:SetSize(200, 50)
    container:SetPoint("CENTER", UIParent, "CENTER", 0, -200)
    container:Hide()
    
    DF.petGroupContainer = container
    return container
end

function DF:UpdatePetGroupLayout()
    local db = DF:GetDB()
    local isTestMode = DF.testMode


    local petsEnabled = isTestMode and (db.petEnabled and db.testShowPets ~= false) or (not isTestMode and db.petEnabled)
    if db.petGroupMode ~= "GROUPED" or not petsEnabled then
        DF:HidePetGroupContainer(DF.petGroupContainer)
        return
    end





    if not isTestMode and InCombatLockdown() then
        DF.pendingPetPositionUpdate = true
        return
    end


    if not DF.petGroupContainer then
        DF:CreatePetGroupContainer()
    end

    local container = DF.petGroupContainer


    if not isTestMode and not DF.container then return end


    local petFrames = {}
    local testFrameCount = db.testFrameCount or 5

    if isTestMode then

        if testFrameCount >= 1 and DF.testPetFrames[0] then
            table.insert(petFrames, DF.testPetFrames[0])
        end
        for i = 1, 4 do
            if (i + 1) <= testFrameCount and DF.testPetFrames[i] then
                table.insert(petFrames, DF.testPetFrames[i])
            end
        end
    elseif DF.IsInArena and DF:IsInArena() then






        for i = 1, 5 do
            if DF.arenaPetFrames[i] and UnitExists("raidpet" .. i) then
                table.insert(petFrames, DF.arenaPetFrames[i])
            end
        end
    else

        if DF.petFrames.player and UnitExists("pet") then
            table.insert(petFrames, DF.petFrames.player)
        end
        for i = 1, 4 do
            if DF.partyPetFrames[i] and UnitExists("partypet" .. i) then
                table.insert(petFrames, DF.partyPetFrames[i])
            end
        end
    end

    if #petFrames == 0 then
        DF:HidePetGroupContainer(container)
        return
    end


    local growth = db.petGroupGrowth or "HORIZONTAL"
    local spacing = db.petGroupSpacing or 2
    local anchor = db.petGroupAnchor or "BOTTOM"
    local offsetX = db.petGroupOffsetX or 0
    local offsetY = db.petGroupOffsetY or -5


    local petWidth = db.petFrameWidth or 80
    local petHeight = db.petFrameHeight or 18

    local containerWidth, containerHeight

    if growth == "HORIZONTAL" then
        containerWidth = (#petFrames * petWidth) + ((#petFrames - 1) * spacing)
        containerHeight = petHeight
    else
        containerWidth = petWidth
        containerHeight = (#petFrames * petHeight) + ((#petFrames - 1) * spacing)
    end

    container:SetSize(containerWidth, containerHeight)


    local visibleFrames = {}

    if isTestMode then

        for i = 0, 4 do
            local frame = DF.testPartyFrames[i]
            if frame and frame:IsShown() and (i < testFrameCount) then
                table.insert(visibleFrames, frame)
            end
        end
    elseif DF.IteratePartyFrames then

        DF:IteratePartyFrames(function(frame)
            if frame and frame:IsShown() then
                table.insert(visibleFrames, frame)
            end
        end)
    end
    

    container:ClearAllPoints()
    
    if #visibleFrames > 0 then
        local partyGrowth = db.growDirection or "HORIZONTAL"
        


        local minX, maxX, minY, maxY
        local leftmostFrame, rightmostFrame, topmostFrame, bottommostFrame
        
        for _, frame in ipairs(visibleFrames) do
            local left, bottom, width, height = frame:GetRect()
            if left and bottom and width and height then
                local right = left + width
                local top = bottom + height
                
                if not minX or left < minX then 
                    minX = left 
                    leftmostFrame = frame
                end
                if not maxX or right > maxX then 
                    maxX = right 
                    rightmostFrame = frame
                end
                if not minY or bottom < minY then 
                    minY = bottom 
                    bottommostFrame = frame
                end
                if not maxY or top > maxY then 
                    maxY = top 
                    topmostFrame = frame
                end
            end
        end
        
        if minX and maxX and minY and maxY and leftmostFrame then
            local totalPartyWidth = maxX - minX
            local totalPartyHeight = maxY - minY
            

            local centerOffsetX = (totalPartyWidth - containerWidth) / 2
            local centerOffsetY = (totalPartyHeight - containerHeight) / 2
            

            if anchor == "BOTTOM" then
                if partyGrowth == "HORIZONTAL" then
                    container:SetPoint("TOPLEFT", leftmostFrame, "BOTTOMLEFT", centerOffsetX + offsetX, offsetY)
                else
                    container:SetPoint("TOP", bottommostFrame, "BOTTOM", offsetX, offsetY)
                end
            elseif anchor == "TOP" then
                if partyGrowth == "HORIZONTAL" then
                    container:SetPoint("BOTTOMLEFT", leftmostFrame, "TOPLEFT", centerOffsetX + offsetX, -offsetY)
                else
                    container:SetPoint("BOTTOM", topmostFrame, "TOP", offsetX, -offsetY)
                end
            elseif anchor == "LEFT" then
                if partyGrowth == "HORIZONTAL" then
                    container:SetPoint("RIGHT", leftmostFrame, "LEFT", offsetX, offsetY)
                else
                    container:SetPoint("TOPRIGHT", topmostFrame, "TOPLEFT", offsetX, -centerOffsetY + offsetY)
                end
            elseif anchor == "RIGHT" then
                if partyGrowth == "HORIZONTAL" then
                    container:SetPoint("LEFT", rightmostFrame, "RIGHT", offsetX, offsetY)
                else
                    container:SetPoint("TOPLEFT", topmostFrame, "TOPRIGHT", offsetX, -centerOffsetY + offsetY)
                end
            end
            
            container:Show()
            

            for i, frame in ipairs(petFrames) do
                frame:ClearAllPoints()
                frame:SetParent(container)
                
                if i == 1 then
                    if growth == "HORIZONTAL" then
                        frame:SetPoint("LEFT", container, "LEFT", 0, 0)
                    else
                        frame:SetPoint("TOP", container, "TOP", 0, 0)
                    end
                else
                    local prevFrame = petFrames[i - 1]
                    if growth == "HORIZONTAL" then
                        frame:SetPoint("LEFT", prevFrame, "RIGHT", spacing, 0)
                    else
                        frame:SetPoint("TOP", prevFrame, "BOTTOM", 0, -spacing)
                    end
                end
            end
            return
        end
    end
    










    local partyContainer = isTestMode and DF.testPartyContainer or DF.partyContainer
    if partyContainer then
        if anchor == "BOTTOM" then
            container:SetPoint("TOP", partyContainer, "BOTTOM", offsetX, offsetY)
        elseif anchor == "TOP" then
            container:SetPoint("BOTTOM", partyContainer, "TOP", offsetX, -offsetY)
        elseif anchor == "LEFT" then
            container:SetPoint("RIGHT", partyContainer, "LEFT", offsetX, offsetY)
        elseif anchor == "RIGHT" then
            container:SetPoint("LEFT", partyContainer, "RIGHT", -offsetX, offsetY)
        end
    end
    

    for i, frame in ipairs(petFrames) do
        frame:ClearAllPoints()
        frame:SetParent(container)
        
        if i == 1 then
            if growth == "HORIZONTAL" then
                frame:SetPoint("LEFT", container, "LEFT", 0, 0)
            else
                frame:SetPoint("TOP", container, "TOP", 0, 0)
            end
        else
            local prevFrame = petFrames[i - 1]
            if growth == "HORIZONTAL" then
                frame:SetPoint("LEFT", prevFrame, "RIGHT", spacing, 0)
            else
                frame:SetPoint("TOP", prevFrame, "BOTTOM", 0, -spacing)
            end
        end
    end
    
    container:Show()
end





function DF:CreateRaidPetGroupContainer()
    if DF.raidPetGroupContainer then return DF.raidPetGroupContainer end
    
    local container = CreateFrame("Frame", "DandersFrames_RaidPetGroupContainer", DF.raidContainer or UIParent)
    container:SetSize(200, 100)
    container:Hide()
    

    container.label = container:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    container.label:SetPoint("BOTTOM", container, "TOP", 0, 2)
    container.label:SetText("Pets")
    
    DF.raidPetGroupContainer = container
    return container
end

function DF:UpdateRaidPetGroupLayout()
    local db = DF:GetRaidDB()
    local isTestMode = DF.raidTestMode


    local petsEnabled = isTestMode and (db.petEnabled and db.testShowPets ~= false) or (not isTestMode and db.petEnabled)
    if db.petGroupMode ~= "GROUPED" or not petsEnabled then
        DF:HidePetGroupContainer(DF.raidPetGroupContainer)
        return
    end



    if not isTestMode and InCombatLockdown() then
        DF.pendingPetPositionUpdate = true
        return
    end


    if not DF.raidPetGroupContainer then
        DF:CreateRaidPetGroupContainer()
    end

    local container = DF.raidPetGroupContainer


    if not isTestMode and not DF.raidContainer then return end
    local raidContainer = isTestMode and DF.testRaidContainer or DF.raidContainer


    local petFrames = {}
    local maxPets = 10

    if isTestMode then

        local testFrameCount = math.min(db.raidTestFrameCount or 10, maxPets)
        for i = 1, testFrameCount do
            if DF.testRaidPetFrames[i] then
                table.insert(petFrames, DF.testRaidPetFrames[i])
            end
        end
    else
        for i = 1, 40 do
            if DF.raidPetFrames[i] and UnitExists("raidpet" .. i) then
                table.insert(petFrames, DF.raidPetFrames[i])
            end
        end
    end

    if #petFrames == 0 then
        DF:HidePetGroupContainer(container)
        return
    end


    local petFrameWidth = db.petFrameWidth or 72
    local petFrameHeight = db.petFrameHeight or 18
    local petSpacing = db.petGroupSpacing or 2
    local petGrowth = db.petGroupGrowth or "VERTICAL"
    local petAnchor = db.petGroupAnchor or "RIGHT"
    local offsetX = db.petGroupOffsetX or 5
    local offsetY = db.petGroupOffsetY or 0


    local containerWidth, containerHeight
    if petGrowth == "HORIZONTAL" then
        containerWidth = (#petFrames * petFrameWidth) + ((#petFrames - 1) * petSpacing)
        containerHeight = petFrameHeight
    else
        containerWidth = petFrameWidth
        containerHeight = (#petFrames * petFrameHeight) + ((#petFrames - 1) * petSpacing)
    end
    container:SetSize(containerWidth, containerHeight)


    local minX, maxX, minY, maxY
    local leftmostFrame, rightmostFrame, topmostFrame, bottommostFrame


    local function processFrameBounds(frame)
        if frame and frame:IsShown() then
            local left, bottom, width, height = frame:GetRect()
            if left and bottom and width and height then
                local right = left + width
                local top = bottom + height

                if not minX or left < minX then
                    minX = left
                    leftmostFrame = frame
                end
                if not maxX or right > maxX then
                    maxX = right
                    rightmostFrame = frame
                end
                if not minY or bottom < minY then
                    minY = bottom
                    bottommostFrame = frame
                end
                if not maxY or top > maxY then
                    maxY = top
                    topmostFrame = frame
                end
            end
        end
    end

    if isTestMode then

        local testFrameCount = db.raidTestFrameCount or 10
        for i = 1, testFrameCount do
            processFrameBounds(DF.testRaidFrames[i])
        end
    elseif DF.IterateRaidFrames then
        DF:IterateRaidFrames(function(frame)
            processFrameBounds(frame)
        end)
    end
    

    container:ClearAllPoints()
    container:SetParent(raidContainer)
    
    if minX and maxX and minY and maxY and leftmostFrame and rightmostFrame and topmostFrame and bottommostFrame then
        local raidWidth = maxX - minX
        local raidHeight = maxY - minY
        

        local centerOffsetX = (raidWidth - containerWidth) / 2
        local centerOffsetY = (raidHeight - containerHeight) / 2
        
        if petAnchor == "RIGHT" then


            local rmLeft, rmBottom, rmWidth, rmHeight = rightmostFrame:GetRect()
            local rmTop = rmBottom + rmHeight
            local yAdjust = maxY - rmTop
            container:SetPoint("TOPLEFT", rightmostFrame, "TOPRIGHT", offsetX, yAdjust - centerOffsetY + offsetY)
            
        elseif petAnchor == "LEFT" then


            local lmLeft, lmBottom, lmWidth, lmHeight = leftmostFrame:GetRect()
            local lmTop = lmBottom + lmHeight
            local yAdjust = maxY - lmTop
            container:SetPoint("TOPRIGHT", leftmostFrame, "TOPLEFT", -offsetX, yAdjust - centerOffsetY + offsetY)
            
        elseif petAnchor == "BOTTOM" then


            local bmLeft = select(1, bottommostFrame:GetRect())
            local xAdjust = bmLeft - minX
            container:SetPoint("TOPLEFT", bottommostFrame, "BOTTOMLEFT", -xAdjust + centerOffsetX + offsetX, -offsetY)
            
        elseif petAnchor == "TOP" then


            local tmLeft = select(1, topmostFrame:GetRect())
            local xAdjust = tmLeft - minX
            container:SetPoint("BOTTOMLEFT", topmostFrame, "TOPLEFT", -xAdjust + centerOffsetX + offsetX, offsetY)
        end
    else

        container:SetPoint("TOPLEFT", raidContainer, "TOPRIGHT", offsetX, offsetY)
    end
    

    if db.petGroupShowLabel ~= false then
        container.label:SetText(db.petGroupLabel or "Pets")
        container.label:Show()
        

        local labelFont = db.groupLabelFont or "Fonts\\FRIZQT__.TTF"
        local labelSize = db.groupLabelFontSize or 12
        local labelOutline = db.groupLabelOutline or "OUTLINE"
        DF:SafeSetFont(container.label, labelFont, labelSize, labelOutline)
        
        local labelColor = db.groupLabelColor or {r = 1, g = 1, b = 1}
        container.label:SetTextColor(labelColor.r, labelColor.g, labelColor.b)
    else
        container.label:Hide()
    end
    

    for i, frame in ipairs(petFrames) do
        frame:ClearAllPoints()
        frame:SetParent(container)
        
        if i == 1 then
            if petGrowth == "HORIZONTAL" then
                frame:SetPoint("LEFT", container, "LEFT", 0, 0)
            else
                frame:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
            end
        else
            local prevFrame = petFrames[i - 1]
            if petGrowth == "HORIZONTAL" then
                frame:SetPoint("LEFT", prevFrame, "RIGHT", petSpacing, 0)
            else
                frame:SetPoint("TOP", prevFrame, "BOTTOM", 0, -petSpacing)
            end
        end
    end
    
    container:Show()
end





function DF:InitializePetFrames()
    local db = DF:GetDB()

    if DF:DebugActive("PET") then
        DF:Debug("PET", "InitializePetFrames called. petEnabled=%s petFramesInitialized=%s", tostring(db.petEnabled), tostring(DF.petFramesInitialized))
    end


    if not db.petEnabled then
        DF:Debug("PET", "InitializePetFrames: SKIPPED - pets disabled")
        return
    end





    if InCombatLockdown() then
        DF:DebugWarn("PET", "InitializePetFrames: in combat, deferring")
        DF.pendingPetVisibilityUpdate = true
        return
    end


    local playerFrame = DF:GetPlayerFrame()
    if not DF.petFrames.player and playerFrame then
        DF.petFrames.player = DF:CreatePetFrame("pet", playerFrame, false, PET_TRACK_PARTY)
        DF:Debug("PET", "InitializePetFrames: created player pet frame")
    end
    if DF:DebugActive("PET") then
        DF:Debug("PET", "InitializePetFrames: playerFrame=%s petFrames.player=%s", tostring(playerFrame ~= nil), tostring(DF.petFrames.player ~= nil))
    end


    local partyCount = 0
    for i = 1, 4 do
        local partyFrame = DF:GetPartyFrame(i)
        if not DF.partyPetFrames[i] and partyFrame then
            DF.partyPetFrames[i] = DF:CreatePetFrame("partypet" .. i, partyFrame, false, PET_TRACK_PARTY)
            partyCount = partyCount + 1
        end
    end
    DF:Debug("PET", "InitializePetFrames: created %d new party pet frames", partyCount)



    if DF.petFrames.player or next(DF.partyPetFrames) then
        DF.petFramesInitialized = true
        DF:Debug("PET", "InitializePetFrames: marked as initialized, positioning frames")

        DF:UpdateAllPetFramePositions()
    else
        DF:Debug("PET", "InitializePetFrames: NO frames created - will retry later")
    end
end





local lastPetUpdateTime = 0

function DF:UpdateAllPetFrames(force)

    local now = GetTime()
    if not force and now == lastPetUpdateTime then return end
    lastPetUpdateTime = now

    local db = DF:GetDB()

    if DF:DebugActive("PET") then
        DF:Debug("PET", "UpdateAllPetFrames called. testMode=%s raidTestMode=%s petEnabled=%s testShowPets=%s",
            tostring(DF.testMode), tostring(DF.raidTestMode), tostring(db.petEnabled), tostring(db.testShowPets))
    end


    if DF.raidTestMode then
        DF:Debug("PET", "UpdateAllPetFrames: hiding party pets (raid test mode active)")
        if DF.petFrames.player then DF:SetPetFrameVisible(DF.petFrames.player, false) end
        for i = 1, 4 do
            if DF.partyPetFrames[i] then DF:SetPetFrameVisible(DF.partyPetFrames[i], false) end
        end
        DF:HideAllTestPetFrames()
        return
    end









    if not DF.testMode and IsInRaid() then
        DF:Debug("PET", "UpdateAllPetFrames: hiding party pets (live raid active)")
        if DF.petFrames.player then DF:SetPetFrameVisible(DF.petFrames.player, false) end
        for i = 1, 4 do
            if DF.partyPetFrames[i] then DF:SetPetFrameVisible(DF.partyPetFrames[i], false) end
        end







        if not (DF.IsInArena and DF:IsInArena()) then
            DF:HidePetGroupContainer(DF.petGroupContainer)
        end
        return
    end


    local shouldShowPets
    if DF.testMode then
        shouldShowPets = db.petEnabled and (db.testShowPets ~= false)
    else
        shouldShowPets = db.petEnabled
    end

    if DF:DebugActive("PET") then
        DF:Debug("PET", "UpdateAllPetFrames: shouldShowPets=%s", tostring(shouldShowPets))
    end

    if not shouldShowPets then

        if DF.testMode then
            DF:HideAllTestPetFrames()
        else
            if DF.petFrames.player then DF:SetPetFrameVisible(DF.petFrames.player, false) end
            for i = 1, 4 do
                if DF.partyPetFrames[i] then DF:SetPetFrameVisible(DF.partyPetFrames[i], false) end
            end
            DF:HidePetGroupContainer(DF.petGroupContainer)
        end
        return
    end


    if DF.testMode then

        DF:InitializeTestPetFrames()

        local testFrameCount = db.testFrameCount or 5


        for i = 0, 4 do
            if DF.testPetFrames[i] then
                if i < testFrameCount then
                    DF:UpdatePetFrame(DF.testPetFrames[i])
                    DF:PositionPetFrame(DF.testPetFrames[i])
                else
                    DF.testPetFrames[i]:Hide()
                end
            end
        end


        if db.petGroupMode == "GROUPED" then
            DF:UpdatePetGroupLayout()
        end
        return
    end



    DF:Debug("PET", "UpdateAllPetFrames: LIVE MODE - calling InitializePetFrames")
    DF:InitializePetFrames()

    if DF:DebugActive("PET") then
        DF:Debug("PET", "UpdateAllPetFrames: LIVE MODE - playerPet=%s partyPets=%d",
            tostring(DF.petFrames.player ~= nil),
            (DF.partyPetFrames[1] and 1 or 0) + (DF.partyPetFrames[2] and 1 or 0) + (DF.partyPetFrames[3] and 1 or 0) + (DF.partyPetFrames[4] and 1 or 0))
    end


    if DF.petFrames.player then
        DF:UpdatePetFrame(DF.petFrames.player)
        DF:PositionPetFrame(DF.petFrames.player)
    end


    for i = 1, 4 do
        if DF.partyPetFrames[i] then
            DF:UpdatePetFrame(DF.partyPetFrames[i])
            DF:PositionPetFrame(DF.partyPetFrames[i])
        end
    end


    if db.petGroupMode == "GROUPED" then
        DF:UpdatePetGroupLayout()
    end
end

local lastRaidPetUpdateTime = 0


local function HideArenaPetFrames()
    for i = 1, 5 do
        if DF.arenaPetFrames[i] then DF:SetPetFrameVisible(DF.arenaPetFrames[i], false) end
    end
end












local function UpdateArenaPetFrames()
    local db = DF:GetDB()

    if not db.petEnabled then
        HideArenaPetFrames()




        DF:HidePetGroupContainer(DF.petGroupContainer)
        return
    end











    if InCombatLockdown() then
        DF.pendingArenaPetUpdate = true
        return
    end
    DF.pendingArenaPetUpdate = nil



    local idx = 0
    if DF.IterateArenaFrames then
        DF:IterateArenaFrames(function(frame)
            idx = idx + 1
            if frame and not DF.arenaPetFrames[idx] then



                DF.arenaPetFrames[idx] = DF:CreatePetFrame("raidpet" .. idx, frame, false, PET_TRACK_ARENA)
            end
        end)
    end

    for i = 1, 5 do
        if DF.arenaPetFrames[i] then
            DF:UpdatePetFrame(DF.arenaPetFrames[i])
            DF:PositionPetFrame(DF.arenaPetFrames[i])
        end
    end




    if db.petGroupMode == "GROUPED" then
        DF:UpdatePetGroupLayout()
    end
end

function DF:UpdateAllRaidPetFrames(force)

    local now = GetTime()
    if not force and now == lastRaidPetUpdateTime then return end
    lastRaidPetUpdateTime = now



    if not (DF.testMode or DF.raidTestMode) and DF.IsInArena and DF:IsInArena() then
        for i = 1, 40 do
            if DF.raidPetFrames[i] then DF:SetPetFrameVisible(DF.raidPetFrames[i], false) end
        end
        UpdateArenaPetFrames()
        return
    end


    HideArenaPetFrames()

    local db = DF:GetRaidDB()


    if DF.testMode and not DF.raidTestMode then
        for i = 1, 40 do
            if DF.raidPetFrames[i] then DF:SetPetFrameVisible(DF.raidPetFrames[i], false) end
        end
        DF:HideAllTestRaidPetFrames()
        return
    end


    local shouldShowPets
    if DF.raidTestMode then
        shouldShowPets = db.petEnabled and (db.testShowPets ~= false)
    else
        shouldShowPets = db.petEnabled
    end

    if not shouldShowPets then
        if DF.raidTestMode then
            DF:HideAllTestRaidPetFrames()
        else
            for i = 1, 40 do
                if DF.raidPetFrames[i] then DF:SetPetFrameVisible(DF.raidPetFrames[i], false) end
            end
            DF:HidePetGroupContainer(DF.raidPetGroupContainer)
        end
        return
    end


    if DF.raidTestMode then
        DF:InitializeTestRaidPetFrames()

        local testFrameCount = db.raidTestFrameCount or 10

        for i = 1, 40 do
            if DF.testRaidPetFrames[i] then
                if i <= testFrameCount then
                    DF:UpdatePetFrame(DF.testRaidPetFrames[i])
                    DF:PositionPetFrame(DF.testRaidPetFrames[i])
                else
                    DF.testRaidPetFrames[i]:Hide()
                end
            end
        end

        if db.petGroupMode == "GROUPED" then
            DF:UpdateRaidPetGroupLayout()
        end
        return
    end


















    local frameIdx = 0
    if DF.IterateRaidFrames then
        local inCombat = InCombatLockdown()
        DF:IterateRaidFrames(function(frame)
            frameIdx = frameIdx + 1
            if frame and not DF.raidPetFrames[frameIdx] then
                if inCombat then
                    DF.pendingPetVisibilityUpdate = true
                else
                    DF.raidPetFrames[frameIdx] = DF:CreatePetFrame("raidpet" .. frameIdx, frame, true, PET_TRACK_RAID)
                end
            end
        end)
    end


    for i = 1, 40 do
        if DF.raidPetFrames[i] then
            DF:UpdatePetFrame(DF.raidPetFrames[i])
            DF:PositionPetFrame(DF.raidPetFrames[i])
        end
    end


    if db.petGroupMode == "GROUPED" then
        DF:UpdateRaidPetGroupLayout()
    end
end

function DF:UpdateAllPetFramePositions()





    local track = DF:ActivePetTrack()


    if track == PET_TRACK_PARTY then
        if DF.petFrames.player then
            DF:PositionPetFrame(DF.petFrames.player)
        end

        for i = 1, 4 do
            if DF.partyPetFrames[i] then
                DF:PositionPetFrame(DF.partyPetFrames[i])
            end
        end
    end


    if track == PET_TRACK_RAID then
        for i = 1, 40 do
            if DF.raidPetFrames[i] then
                DF:PositionPetFrame(DF.raidPetFrames[i])
            end
        end
    end



    if track == PET_TRACK_ARENA then
        for i = 1, 5 do
            if DF.arenaPetFrames[i] then
                DF:PositionPetFrame(DF.arenaPetFrames[i])
            end
        end
    end
end









local function PetSetForRaidIndex()
    if DF.IsInArena and DF:IsInArena() then return DF.arenaPetFrames end
    return DF.raidPetFrames
end






function RefreshPetFrame(frame)
    if not frame then return end
    DF:UpdatePetFrame(frame)




    DF:PositionPetFrame(frame)
end

function DF:OnPetChanged(unit)














    local track = DF:ActivePetTrack()
    local partySide = (track == PET_TRACK_PARTY)
    local raidSide  = (track == PET_TRACK_RAID) or (track == PET_TRACK_ARENA)


    if unit == "player" or unit == "pet" then
        if partySide and DF.petFrames.player then
            RefreshPetFrame(DF.petFrames.player)
        end
    elseif unit:match("^party%d$") then
        local index = tonumber(unit:match("party(%d)"))
        if partySide and index then
            RefreshPetFrame(DF.partyPetFrames[index])
        end
    elseif unit:match("^partypet%d$") then
        local index = tonumber(unit:match("partypet(%d)"))
        if partySide and index then
            RefreshPetFrame(DF.partyPetFrames[index])
        end
    elseif unit:match("^raid%d+$") then
        local index = tonumber(unit:match("raid(%d+)"))
        if raidSide and index then
            RefreshPetFrame(PetSetForRaidIndex()[index])
        end
    elseif unit:match("^raidpet%d+$") then
        local index = tonumber(unit:match("raidpet(%d+)"))
        if raidSide and index then
            RefreshPetFrame(PetSetForRaidIndex()[index])
        end
    end
end



function DF:HandleUnitPetEvent(unit)
    local db = DF:GetDB()

    if DF:DebugActive("PET") then
        DF:Debug("PET", "HandleUnitPetEvent: unit=%s petEnabled=%s petFramesInitialized=%s", tostring(unit), tostring(db.petEnabled), tostring(DF.petFramesInitialized))
    end



    if db.petEnabled and not DF.petFramesInitialized then
        DF:Debug("PET", "HandleUnitPetEvent: lazy-loading pet frames")
        DF:InitializePetFrames()
    end

    DF:OnPetChanged(unit)
end























local PET_AURA_MAP = {
    showBuffs = "petShowBuffs", buffMax = "petBuffMax", buffWrap = "petBuffMax",
    buffSize = "petBuffSize", buffAnchor = "petBuffAnchor", buffGrowth = "petBuffGrowth",
    buffOffsetX = "petBuffOffsetX", buffOffsetY = "petBuffOffsetY",
    showDebuffs = "petShowDebuffs", debuffMax = "petDebuffMax", debuffWrap = "petDebuffMax",
    debuffSize = "petDebuffSize", debuffAnchor = "petDebuffAnchor", debuffGrowth = "petDebuffGrowth",
    debuffOffsetX = "petDebuffOffsetX", debuffOffsetY = "petDebuffOffsetY",
}









local PET_AURA_FORCED = {
    buffScale = 1, debuffScale = 1,
    buffCasterName = false, debuffCasterName = false,
    defensiveIconEnabled = false, missingBuffIconEnabled = false,
    buffDeduplicateDefensives = false,
    debuffImportantHighlight = false,
}




function DF:GetPetAuraDB(frame)
    local src = frame and DF:GetFrameDB(frame)
    if not src then return nil end
    if frame.dfPetAuraSrc == src and frame.dfPetAuraDB then return frame.dfPetAuraDB end
    local view = setmetatable({}, {
        __index = function(_, key)
            local forced = PET_AURA_FORCED[key]
            if forced ~= nil then return forced end
            local petKey = PET_AURA_MAP[key]
            if petKey then return src[petKey] end
            return src[key]
        end,
        __newindex = function(_, key, value)
            src[PET_AURA_MAP[key] or key] = value
        end,
    })
    frame.dfPetAuraSrc, frame.dfPetAuraDB = src, view
    return view
end



local function HidePetAuraRow(frame, isDebuff)
    if isDebuff then
        if frame.debuffFactory then
            frame.debuffFactory:SetIntentShown(false)
            frame.dfDebuffFactoryShown = false
        end
    elseif frame.buffFactory then
        frame.buffFactory:SetIntentShown(false)
        frame.dfBuffFactoryShown = false
    end
end



function DF:UpdatePetAuras(frame)
    if not (frame and frame.unit) then return end
    local AC = DF.AuraContainer
    if not (AC and AC.IsSupported and AC.IsSupported()) then return end
    local db = DF:GetPetAuraDB(frame)
    if not db then return end

    if frame.dfIsTestFrame then



        local showAuras = db.testShowAuras ~= false
        local buffCount = math.min(db.testBuffCount or 2, db.buffMax or 2)
        local debuffCount = math.min(db.testDebuffCount or 2, db.debuffMax or 2)
        if db.showBuffs and showAuras and buffCount > 0 then
            DF:DriveBuffFactory(frame, db)
            if frame.buffFactory and frame.buffFactory.SetTestMax then
                frame.buffFactory:SetTestMax(buffCount)
            end
        else
            HidePetAuraRow(frame, false)
        end
        if db.showDebuffs and showAuras and debuffCount > 0 then
            DF:DriveDebuffFactory(frame, db)
            if frame.debuffFactory and frame.debuffFactory.SetTestMax then
                frame.debuffFactory:SetTestMax(debuffCount)
            end
        else
            HidePetAuraRow(frame, true)
        end
        return
    end



    if db.showBuffs and DF:UseFactoryForBuffs(frame, db) then
        DF:DriveBuffFactory(frame, db)
    else
        HidePetAuraRow(frame, false)
    end
    if db.showDebuffs and DF:UseFactoryForDebuffs(frame, db) then
        DF:DriveDebuffFactory(frame, db)
    else
        HidePetAuraRow(frame, true)
    end
end





function DF:RefreshPetAuraRows(frame)
    if not frame then return end
    local b, d = frame.buffFactory, frame.debuffFactory
    if b and b.Refresh then pcall(b.Refresh, b) end
    if d and d.Refresh then pcall(d.Refresh, d) end
end





local function DrivePetAurasIn(frames, first, last)
    for i = first, last do
        local f = frames[i]
        if f and f:IsShown() then DF:UpdatePetAuras(f) end
    end
end



function DF:RefreshPetAuras()
    if DF.testMode then DrivePetAurasIn(DF.testPetFrames, 0, 4) end
    if DF.raidTestMode then DrivePetAurasIn(DF.testRaidPetFrames, 1, 40) end
    if DF.testMode or DF.raidTestMode then return end
    local track = DF:ActivePetTrack()
    if track == PET_TRACK_PARTY then
        local p = DF.petFrames.player
        if p and p:IsShown() then DF:UpdatePetAuras(p) end
        DrivePetAurasIn(DF.partyPetFrames, 1, 4)
    elseif track == PET_TRACK_RAID then
        DrivePetAurasIn(DF.raidPetFrames, 1, 40)
    elseif track == PET_TRACK_ARENA then
        DrivePetAurasIn(DF.arenaPetFrames, 1, 5)
    end
end





function DF:ApplyPetSettings()
    local db = DF:GetDB()
    local raidDb = DF:GetRaidDB()

    if DF:DebugActive("PET") then
        DF:Debug("PET", "ApplyPetSettings called. testMode=%s raidTestMode=%s petEnabled=%s raidPetEnabled=%s",
            tostring(DF.testMode), tostring(DF.raidTestMode), tostring(db.petEnabled), tostring(raidDb.petEnabled))
    end


    local partyPetsEnabled = DF.testMode and (db.petEnabled and db.testShowPets ~= false) or (not DF.testMode and db.petEnabled)
    if partyPetsEnabled then
        if DF.testMode then
            DF:InitializeTestPetFrames()
        else
            DF:InitializePetFrames()
        end
        DF:UpdateAllPetFrames(true)
    else



        if DF.petFrames.player then DF:SetPetFrameVisible(DF.petFrames.player, false) end
        for i = 1, 4 do
            if DF.partyPetFrames[i] then DF:SetPetFrameVisible(DF.partyPetFrames[i], false) end
        end
        DF:HideAllTestPetFrames()
    end


    local raidPetsEnabled = DF.raidTestMode and (raidDb.petEnabled and raidDb.testShowPets ~= false) or (not DF.raidTestMode and raidDb.petEnabled)
    if raidPetsEnabled then
        if DF.raidTestMode then
            DF:InitializeTestRaidPetFrames()
        end
        DF:UpdateAllRaidPetFrames(true)
    else
        for i = 1, 40 do
            if DF.raidPetFrames[i] then DF:SetPetFrameVisible(DF.raidPetFrames[i], false) end
        end
        DF:HideAllTestRaidPetFrames()
    end









    if not (DF.testMode or DF.raidTestMode) and DF.IsInArena and DF:IsInArena() then
        if db.petEnabled then

            DF:UpdateAllRaidPetFrames(true)
        else
            for i = 1, 5 do
                if DF.arenaPetFrames[i] then DF:SetPetFrameVisible(DF.arenaPetFrames[i], false) end
            end


            DF:HidePetGroupContainer(DF.petGroupContainer)
        end
    end
end
