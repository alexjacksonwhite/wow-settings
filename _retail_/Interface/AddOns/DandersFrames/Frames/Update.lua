local addonName, DF = ...








local L = DF.L







local pairs, type = pairs, type
local pcall = pcall
local InCombatLockdown = InCombatLockdown

local UnitExists = UnitExists
local UnitIsConnected = UnitIsConnected
local UnitIsPlayer = UnitIsPlayer
local UnitIsDead = UnitIsDead
local UnitIsGhost = UnitIsGhost
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local UnitIsUnit = UnitIsUnit
local UnitIsVisible = UnitIsVisible


local UnitGUID = UnitGUID


local playerGUID









local deathLatchedUnits = DF.AuraContainer and DF.AuraContainer._deathLatchedUnits
local invisibleUnits    = DF.AuraContainer and DF.AuraContainer._invisibleUnits


local issecretvalue = issecretvalue















function DF:AnchorHealthBarsToPadding(frame, db)
    if not (frame and frame.healthBar) then return end
    db = db or DF:GetFrameDB(frame)
    local padding = (db and db.framePadding) or 0
    frame.healthBar:ClearAllPoints()
    frame.healthBar:SetPoint("TOPLEFT", frame, "TOPLEFT", padding, -padding)
    frame.healthBar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -padding, padding)





    frame.dfReducedMaxHealthClipping = nil
    frame.dfRMClipOrient, frame.dfRMClipPad, frame.dfRMClipTex = nil, nil, nil


    if frame.missingHealthBar then
        frame.missingHealthBar:ClearAllPoints()
        frame.missingHealthBar:SetPoint("TOPLEFT", frame, "TOPLEFT", padding, -padding)
        frame.missingHealthBar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -padding, padding)
    end
end

function DF:ApplyFrameLayout(frame)
    if not frame then return end



    local isSecureChild = frame.dfIsHeaderChild
    local skipResize = isSecureChild and InCombatLockdown()
    
    local db = DF:GetFrameDB(frame)



    if not skipResize then




        local frameWidth = frame.dfPinnedWidth or db.frameWidth or 120
        local frameHeight = frame.dfPinnedHeight or db.frameHeight or 50
        DF:SetPixelPerfectSize(frame, frameWidth, frameHeight, db)
    end
    

    



    local healthBar = frame.healthBar
    if healthBar then

        local healthTex = db.healthTexture or DF.STOCK_BAR_TEXTURE




        local prevFill = healthBar:GetStatusBarTexture()
        DF:SafeSetStatusBarTexture(healthBar, healthTex)













        local newFill = healthBar:GetStatusBarTexture()
        if newFill ~= prevFill then
            local isTest = (DF.testMode or DF.raidTestMode) and frame.dfIsTestFrame
            local ti = nil
            if isTest and DF.GetTestUnitData and frame.index ~= nil then









                if frame.isPinnedFrame then
                    local pIdx = frame.dfTestIndex or frame.index
                    ti = DF:GetTestUnitData(pIdx, false, frame.isPinnedBossFrame)
                else
                    ti = DF:GetTestUnitData(frame.index, frame.isRaidFrame)
                end
            end
            if not isTest or ti then

                if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(frame, ti) end
                if DF.UpdateHealPrediction then DF:UpdateHealPrediction(frame, ti) end
                if DF.UpdateAbsorb then DF:UpdateAbsorb(frame, ti) end
            end
        end
        










        local orientation = db.healthOrientation or "HORIZONTAL"
        if orientation == "HORIZONTAL" then
            healthBar:SetOrientation("HORIZONTAL")
            healthBar:SetReverseFill(false)
            DF:ApplyBarFillOrientation(healthBar, false)
        elseif orientation == "HORIZONTAL_INV" then
            healthBar:SetOrientation("HORIZONTAL")
            healthBar:SetReverseFill(true)
            DF:ApplyBarFillOrientation(healthBar, false)
        elseif orientation == "VERTICAL" then
            healthBar:SetOrientation("VERTICAL")
            healthBar:SetReverseFill(false)
            DF:ApplyBarFillOrientation(healthBar, true)
        elseif orientation == "VERTICAL_INV" then
            healthBar:SetOrientation("VERTICAL")
            healthBar:SetReverseFill(true)
            DF:ApplyBarFillOrientation(healthBar, true)
        end
        

        if frame.missingHealthBar then
            if orientation == "HORIZONTAL" then
                frame.missingHealthBar:SetOrientation("HORIZONTAL")
                frame.missingHealthBar:SetReverseFill(true)
                DF:ApplyBarFillOrientation(frame.missingHealthBar, false)
            elseif orientation == "HORIZONTAL_INV" then
                frame.missingHealthBar:SetOrientation("HORIZONTAL")
                frame.missingHealthBar:SetReverseFill(false)
                DF:ApplyBarFillOrientation(frame.missingHealthBar, false)
            elseif orientation == "VERTICAL" then
                frame.missingHealthBar:SetOrientation("VERTICAL")
                frame.missingHealthBar:SetReverseFill(true)
                DF:ApplyBarFillOrientation(frame.missingHealthBar, true)
            elseif orientation == "VERTICAL_INV" then
                frame.missingHealthBar:SetOrientation("VERTICAL")
                frame.missingHealthBar:SetReverseFill(false)
                DF:ApplyBarFillOrientation(frame.missingHealthBar, true)
            end
        end



        if DF:BarTextureLayersWanted(healthBar, db, "health") then
            DF:ApplyBarTextureLayers(healthBar, "health", db, {
                span = healthBar,
                isVertical = (orientation == "VERTICAL" or orientation == "VERTICAL_INV"),
            })
        end
    end
    





    DF:ApplyResourceBarLayout(frame)
    



    local absorbBar = frame.dfAbsorbBar
    if absorbBar then
        local absorbMode = db.absorbBarMode or "OVERLAY"


        local absorbTex = DF:ResolveBarTextureForFill(db,
            db.absorbBarTexture or DF.STOCK_BAR_TEXTURE, absorbMode, "absorbBarOrientation")
        local absorbColor = db.absorbBarColor or {r = 0, g = 0.835, b = 1, a = 0.7}

        DF:SafeSetStatusBarTexture(absorbBar, absorbTex)
        absorbBar:SetStatusBarColor(absorbColor.r, absorbColor.g, absorbColor.b, absorbColor.a)
        
        if absorbMode == "FLOATING" then

            absorbBar:ClearAllPoints()
            local anchor = db.absorbBarAnchor or "BOTTOM"
            absorbBar:SetPoint(anchor, frame, anchor, db.absorbBarX or 0, db.absorbBarY or 0)
            

            local absorbWidth = db.absorbBarWidth or 50
            local absorbHeight = db.absorbBarHeight or 6
            if db.pixelPerfect then
                absorbWidth = DF:PixelPerfect(absorbWidth)
                absorbHeight = DF:PixelPerfect(absorbHeight)
            end
            absorbBar:SetSize(absorbWidth, absorbHeight)
            
            local orient = db.absorbBarOrientation or "HORIZONTAL"
            absorbBar:SetOrientation(orient)
            absorbBar:SetReverseFill(db.absorbBarReverse or false)
            DF:ApplyBarFillOrientation(absorbBar, orient == "VERTICAL")
            
            if absorbBar.bg then
                local bgC = db.absorbBarBackgroundColor or {r = 0, g = 0, b = 0, a = 0.5}
                absorbBar.bg:SetColorTexture(bgC.r, bgC.g, bgC.b, bgC.a)
            end
        end
    end
    



    local healAbsorbBar = frame.dfHealAbsorbBar
    if healAbsorbBar then
        local healAbsorbMode = db.healAbsorbBarMode or "OVERLAY"
        local healAbsorbTex = db.healAbsorbBarTexture or DF.STOCK_BAR_TEXTURE
        local healAbsorbColor = db.healAbsorbBarColor or {r = 0.4, g = 0.1, b = 0.1, a = 0.7}
        
        DF:SafeSetStatusBarTexture(healAbsorbBar, healAbsorbTex)
        healAbsorbBar:SetStatusBarColor(healAbsorbColor.r, healAbsorbColor.g, healAbsorbColor.b, healAbsorbColor.a)
        
        if healAbsorbMode == "FLOATING" then

            healAbsorbBar:ClearAllPoints()
            local anchor = db.healAbsorbBarAnchor or "BOTTOM"
            healAbsorbBar:SetPoint(anchor, frame, anchor, db.healAbsorbBarX or 0, db.healAbsorbBarY or -10)
            

            local healAbsorbWidth = db.healAbsorbBarWidth or 50
            local healAbsorbHeight = db.healAbsorbBarHeight or 6
            if db.pixelPerfect then
                healAbsorbWidth = DF:PixelPerfect(healAbsorbWidth)
                healAbsorbHeight = DF:PixelPerfect(healAbsorbHeight)
            end
            healAbsorbBar:SetSize(healAbsorbWidth, healAbsorbHeight)
            
            local orient = db.healAbsorbBarOrientation or "HORIZONTAL"
            healAbsorbBar:SetOrientation(orient)
            healAbsorbBar:SetReverseFill(db.healAbsorbBarReverse or false)
            
            if healAbsorbBar.bg then
                local bgC = db.healAbsorbBarBackgroundColor or {r = 0, g = 0, b = 0, a = 0.5}
                healAbsorbBar.bg:SetColorTexture(bgC.r, bgC.g, bgC.b, bgC.a)
            end
        end
    end
    



    if frame.border then
        DF:ApplyFrameBorder(frame, db)
    end
    



    if frame.nameText then
        local nameFont = db.nameFont or "Fonts\\FRIZQT__.TTF"
        local nameFontSize = db.nameFontSize or 11
        local nameOutline = db.nameTextOutline or "OUTLINE"
        if nameOutline == "NONE" then nameOutline = "" end
        
        DF:SafeSetFont(frame.nameText, nameFont, nameFontSize, nameOutline)
        
        local nameAnchor = db.nameTextAnchor or "TOP"
        frame.nameText:ClearAllPoints()
        frame.nameText:SetPoint(nameAnchor, frame, nameAnchor, db.nameTextX or 0, db.nameTextY or -2)
        

        if DF.UpdateNameTextAppearance then
            DF:UpdateNameTextAppearance(frame)
        elseif not db.nameTextUseClassColor then
            local nameColor = db.nameTextColor or {r = 1, g = 1, b = 1, a = 1}
            frame.nameText:SetTextColor(nameColor.r, nameColor.g, nameColor.b, nameColor.a or 1)
        end
    end
    



    if frame.healthText then
        local healthFont = db.healthFont or "Fonts\\FRIZQT__.TTF"
        local healthFontSize = db.healthFontSize or 10
        local healthOutline = db.healthTextOutline or "OUTLINE"
        if healthOutline == "NONE" then healthOutline = "" end
        
        DF:SafeSetFont(frame.healthText, healthFont, healthFontSize, healthOutline)
        
        local healthAnchor = db.healthTextAnchor or "CENTER"
        frame.healthText:ClearAllPoints()
        frame.healthText:SetPoint(healthAnchor, frame, healthAnchor, db.healthTextX or 0, db.healthTextY or 0)
        
        if DF.UpdateHealthTextAppearance then
            DF:UpdateHealthTextAppearance(frame)
        elseif not db.healthTextUseClassColor then
            local healthTextColor = db.healthTextColor or {r = 1, g = 1, b = 1, a = 1}
            frame.healthText:SetTextColor(healthTextColor.r, healthTextColor.g, healthTextColor.b, healthTextColor.a or 1)
        end
    end
    



    if frame.statusText then
        local statusFont = db.statusTextFont or "Fonts\\FRIZQT__.TTF"
        local statusFontSize = db.statusTextFontSize or 10
        local statusOutline = db.statusTextOutline or "OUTLINE"
        if statusOutline == "NONE" then statusOutline = "" end
        
        DF:SafeSetFont(frame.statusText, statusFont, statusFontSize, statusOutline)
        
        local statusAnchor = db.statusTextAnchor or "CENTER"
        frame.statusText:ClearAllPoints()
        frame.statusText:SetPoint(statusAnchor, frame, statusAnchor, db.statusTextX or 0, db.statusTextY or 0)
        
        if DF.UpdateStatusTextAppearance then
            DF:UpdateStatusTextAppearance(frame)
        else
            local statusColor = db.statusTextColor or {r = 1, g = 1, b = 1, a = 1}
            frame.statusText:SetTextColor(statusColor.r, statusColor.g, statusColor.b, statusColor.a or 1)
        end
    end
    








    if frame.roleIcon then
        local roleAnchor = db.roleIconAnchor or "TOPLEFT"
        local roleX = db.roleIconX or 2
        local roleY = db.roleIconY or -2

        local roleSize = 18
        if db.pixelPerfect then
            roleSize = DF:PixelPerfect(roleSize)
        end
        frame.roleIcon:SetSize(roleSize, roleSize)
        frame.roleIcon:ClearAllPoints()
        frame.roleIcon:SetPoint(roleAnchor, frame, roleAnchor, roleX, roleY)
    end




    if frame.raidTargetIcon then
        local raidTargetAnchor = db.raidTargetIconAnchor or "TOP"
        local raidTargetX = db.raidTargetIconX or 0
        local raidTargetY = db.raidTargetIconY or 2

        local raidTargetSize = 16
        if db.pixelPerfect then
            raidTargetSize = DF:PixelPerfect(raidTargetSize)
        end
        frame.raidTargetIcon:SetSize(raidTargetSize, raidTargetSize)
        frame.raidTargetIcon:ClearAllPoints()
        frame.raidTargetIcon:SetPoint(raidTargetAnchor, frame, raidTargetAnchor, raidTargetX, raidTargetY)
    end
    




    if frame.leaderIcon then
        local leaderSize = 12
        if db.pixelPerfect then
            leaderSize = DF:PixelPerfect(leaderSize)
        end
        frame.leaderIcon:SetSize(leaderSize, leaderSize)

        if DF.UpdateLeaderIcon then
            DF:UpdateLeaderIcon(frame)
        end
    end
    



    if frame.readyCheckIcon then
        local readyCheckSize = 16
        if db.pixelPerfect then
            readyCheckSize = DF:PixelPerfect(readyCheckSize)
        end
        frame.readyCheckIcon:SetSize(readyCheckSize, readyCheckSize)
    end
    



    if frame.restedIndicator then
        local restedSize = db.restedIndicatorSize or 20

        local restedX = db.restedIndicatorOffsetX
        local restedY = db.restedIndicatorOffsetY

        if not restedX or restedX > -10 then restedX = -18 end
        if not restedY or restedY > -10 then restedY = -14 end
        
        if db.pixelPerfect then
            restedSize = DF:PixelPerfect(restedSize)
        end

        frame.restedIndicator:SetSize(restedSize * 1.2, restedSize * 0.9)
        frame.restedIndicator:ClearAllPoints()
        frame.restedIndicator:SetPoint("BOTTOMLEFT", frame, "TOPRIGHT", restedX, restedY)
    end
    



    if frame.background then
        local bgTexture = db.backgroundTexture or "Solid"
        

        if bgTexture == "Solid" or bgTexture == "" then

            frame.dfCurrentBgTexture = "Solid"
        else

            if frame.dfCurrentBgTexture ~= bgTexture then
                DF:SafeSetTexture(frame.background, bgTexture)
                frame.dfCurrentBgTexture = bgTexture
            end
            

            frame.background:SetAlpha(1.0)
        end
        

        DF:UpdateBackgroundAppearance(frame)
    end

















    if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(frame) end
    if DF.UpdateHealPrediction then DF:UpdateHealPrediction(frame) end
    if DF.UpdateAbsorb then DF:UpdateAbsorb(frame) end
end





function DF:UpdateUnitFrame(frame, source)
    if DF.RosterDebugCount then 
        DF:RosterDebugCount("UpdateUnitFrame")
        if source then
            DF:RosterDebugCount("UpdateUnitFrame:" .. source)
        end
    end
    if not frame or not frame.unit then return end
    

    local isRaid = DF:IsRaidFrame(frame)
    if isRaid and DF.raidTestMode then return end
    if not isRaid and DF.testMode then return end
    
    local unit = frame.unit
    if not UnitExists(unit) then return end

    local db = DF:GetFrameDB(frame)



    local hideLegacyText = DF:IsLegacyTextHidden(frame)






























    if DF.AuraContainer and DF.AuraContainer.SetUnitVisibilityLatched and UnitExists(unit) then
        local invisible = false










        if not playerGUID then
            local okMine, g = pcall(UnitGUID, "player")
            local gSecret = issecretvalue and issecretvalue(g) or false
            if okMine and not gSecret and type(g) == "string" then playerGUID = g end
        end
        local myGUID = playerGUID
        local okThem, uGUID = pcall(UnitGUID, unit)
        local themSecret = issecretvalue and issecretvalue(uGUID) or false
        local settled = myGUID and okThem and not themSecret and type(uGUID) == "string"
        if settled and uGUID ~= myGUID then
            local okv, vis = pcall(UnitIsVisible, unit)
            local secret = issecretvalue and issecretvalue(vis) or false
            if okv and not secret and not vis then invisible = true end
        end













        local wasLatched = (invisibleUnits and invisibleUnits[unit]) and true or false
        if invisible ~= wasLatched then
            DF.AuraContainer.SetUnitVisibilityLatched(unit, invisible or nil)
        end
    end

    local isConnected = UnitIsConnected(unit)
    if not isConnected and UnitIsPlayer(unit) then

        if frame.healthBar then


            frame.healthBar:SetMinMaxValues(0, 100)
            frame.healthBar:SetValue(100)
        end
        if frame.nameText then
            if hideLegacyText then
                frame.nameText:Hide()
            else
                local name = DF:GetFrameName(unit) or unit

                local nameLength = db.nameTextLength or 0
                if nameLength > 0 and DF:UTF8Len(name) > nameLength then
                    if db.nameTextTruncateMode == "ELLIPSIS" then
                        name = DF:UTF8Sub(name, 1, nameLength) .. "..."
                    else
                        name = DF:UTF8Sub(name, 1, nameLength)
                    end
                end
                frame.nameText:SetText(name)
                frame.nameText:Show()
            end
        end
        if frame.statusText then
            if hideLegacyText or db.statusTextEnabled == false then
                frame.statusText:Hide()
            else
                frame.statusText:SetText(L["Offline"])
                frame.statusText:Show()
            end
        end
        if frame.healthText then
            frame.healthText:Hide()
        end
        if frame.dfPowerBar then
            frame.dfPowerBar:Hide()
        end
        if frame.dfAbsorbBar then
            frame.dfAbsorbBar:Hide()
        end
        if frame.dfHealAbsorbBar then
            frame.dfHealAbsorbBar:Hide()
        end
        if frame.dfReducedMaxHealthBar then
            frame.dfReducedMaxHealthBar:Hide()
            if DF.RestoreHealthBarFromReducedMax then DF:RestoreHealthBarFromReducedMax(frame) end
        end

        DF:ApplyDeadFade(frame, "Offline")
        frame.dfLastKnownConnected = false




        if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "all") end
        if DF.RefreshMissingBuffVisibility then DF:RefreshMissingBuffVisibility(frame) end
        return
    end




    local isDead = UnitIsDead(unit)
    local isGhost = UnitIsGhost(unit)

    if isDead or isGhost then
        if frame.healthBar then
            frame.healthBar:SetMinMaxValues(0, 100)
            frame.healthBar:SetValue(0)
        end
        if frame.nameText then
            if hideLegacyText then
                frame.nameText:Hide()
            else
                local name = DF:GetFrameName(unit) or unit

                local nameLength = db.nameTextLength or 0
                if nameLength > 0 and DF:UTF8Len(name) > nameLength then
                    if db.nameTextTruncateMode == "ELLIPSIS" then
                        name = DF:UTF8Sub(name, 1, nameLength) .. "..."
                    else
                        name = DF:UTF8Sub(name, 1, nameLength)
                    end
                end
                frame.nameText:SetText(name)
                frame.nameText:Show()
            end
        end
        if frame.statusText then
            if hideLegacyText or db.statusTextEnabled == false then
                frame.statusText:Hide()
            else
                frame.statusText:SetText(isGhost and L["Ghost"] or L["Dead"])
                frame.statusText:Show()
            end
        end
        if frame.healthText then
            frame.healthText:Hide()
        end
        if frame.dfPowerBar then
            frame.dfPowerBar:Hide()
        end
        if frame.dfAbsorbBar then
            frame.dfAbsorbBar:Hide()
        end
        if frame.dfHealAbsorbBar then
            frame.dfHealAbsorbBar:Hide()
        end
        if frame.dfReducedMaxHealthBar then
            frame.dfReducedMaxHealthBar:Hide()
            if DF.RestoreHealthBarFromReducedMax then DF:RestoreHealthBarFromReducedMax(frame) end
        end


        DF:UpdateLeaderIcon(frame)
        DF:UpdateRaidTargetIcon(frame)

        DF:ApplyDeadFade(frame, "Dead")





        frame.dfLastKnownDead = true


        if deathLatchedUnits and not deathLatchedUnits[unit] then
            local set = DF.AuraContainer.SetUnitDeathLatched
            if set then set(unit, true) end
        end



        if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "all") end
        if DF.RefreshMissingBuffVisibility then DF:RefreshMissingBuffVisibility(frame) end
        return
    end


    DF:ResetDeadFade(frame)



    if deathLatchedUnits and deathLatchedUnits[unit] then
        local set = DF.AuraContainer.SetUnitDeathLatched
        if set then set(unit, nil) end
    end
    frame.dfLastKnownDead = nil
    frame.dfLastKnownConnected = true







    if DF.RefreshMissingBuffVisibility then DF:RefreshMissingBuffVisibility(frame) end


    if frame.statusText then
        frame.statusText:SetText("")
        frame.statusText:Hide()
    end




    if frame.healthBar then

        DF.SetHealthBarValue(frame.healthBar, unit, frame)




        DF:UpdateHealthBarAppearance(frame)
    end
    



    if frame.missingHealthBar then
        DF.SetMissingHealthBarValue(frame.missingHealthBar, unit, frame)
    end
    





    DF:UpdateBackgroundAppearance(frame)




    DF:UpdateName(frame)
    



    DF:ApplyHealthText(frame, db, hideLegacyText)





    local showPower = DF:ShouldShowResourceBar(unit, db, nil, nil, nil, frame)


    DF:AnchorHealthBarsToPadding(frame, db)

    if frame.dfPowerBar then
        if showPower then
            local power = UnitPower(unit)
            local maxPower = UnitPowerMax(unit)



            if type(power) ~= "number" or type(maxPower) ~= "number" then
                frame.dfPowerBar:Hide()
            else
                frame.dfPowerBar:SetMinMaxValues(0, maxPower)
                frame.dfPowerBar:SetValue(power)




                local cr, cg, cb = DF:GetResourceBarColor(unit, db)
                frame.dfPowerBar:SetStatusBarColor(cr, cg, cb, 1)
                frame.dfPowerBar:Show()

                if DF.UpdatePowerBarAppearance then
                    DF:UpdatePowerBarAppearance(frame)
                end
            end
        else
            frame.dfPowerBar:Hide()
        end
    end
    



    DF:UpdateAbsorb(frame)
    



    DF:UpdateHealAbsorb(frame)
    



    DF:UpdateHealPrediction(frame)




    if DF.UpdateReducedMaxHealth then DF:UpdateReducedMaxHealth(frame) end








    DF:UpdateLeaderIcon(frame)
    DF:UpdateRaidTargetIcon(frame)
    




    if DF.UpdateDispelGradientHealth then
        DF:UpdateDispelGradientHealth(frame)
    end
    








    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "all") end
end














function DF:UpdateHealthFast(frame)
    if not frame or not frame.unit then return end




    if frame.dfIsTestFrame then return end


    local isRaidHF = DF:IsRaidFrame(frame)
    if isRaidHF and DF.raidTestMode then return end
    if not isRaidHF and DF.testMode then return end

    local unit = frame.unit
    if not UnitExists(unit) then return end

    local db = DF:GetFrameDB(frame)




    local hideLegacyText = DF:IsLegacyTextHidden(frame)






    local isConnected = UnitIsConnected(unit)
    if not isConnected and UnitIsPlayer(unit) then
        if frame.healthBar then
            frame.healthBar:SetMinMaxValues(0, 100)
            frame.healthBar:SetValue(100)
        end
        if frame.statusText then
            if hideLegacyText or db.statusTextEnabled == false then
                frame.statusText:Hide()
            else
                frame.statusText:SetText(L["Offline"])
                frame.statusText:Show()
            end
        end
        if frame.healthText then
            frame.healthText:Hide()
        end
        if frame.dfPowerBar then
            frame.dfPowerBar:Hide()
        end
        if frame.dfAbsorbBar then
            frame.dfAbsorbBar:Hide()
        end
        if frame.dfHealAbsorbBar then
            frame.dfHealAbsorbBar:Hide()
        end
        if frame.dfReducedMaxHealthBar then
            frame.dfReducedMaxHealthBar:Hide()
            if DF.RestoreHealthBarFromReducedMax then DF:RestoreHealthBarFromReducedMax(frame) end
        end

        if frame.dfHealPredictionBar then frame.dfHealPredictionBar:Hide() end
        if frame.dfHealPredictionBar2 then frame.dfHealPredictionBar2:Hide() end
        if frame.dfOverhealSpark then frame.dfOverhealSpark:Hide() end
        DF:ApplyDeadFade(frame, "Offline")
        frame.dfLastKnownConnected = false

        if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "all") end
        if DF.RefreshMissingBuffVisibility then DF:RefreshMissingBuffVisibility(frame) end
        return
    end




    local isDead = UnitIsDead(unit)
    local isGhost = UnitIsGhost(unit)

    if isDead or isGhost then
        if frame.healthBar then
            frame.healthBar:SetMinMaxValues(0, 100)
            frame.healthBar:SetValue(0)
        end
        if frame.statusText then
            if hideLegacyText or db.statusTextEnabled == false then
                frame.statusText:Hide()
            else
                frame.statusText:SetText(isGhost and L["Ghost"] or L["Dead"])
                frame.statusText:Show()
            end
        end
        if frame.healthText then
            frame.healthText:Hide()
        end
        if frame.dfPowerBar then
            frame.dfPowerBar:Hide()
        end
        if frame.dfAbsorbBar then
            frame.dfAbsorbBar:Hide()
        end
        if frame.dfHealAbsorbBar then
            frame.dfHealAbsorbBar:Hide()
        end
        if frame.dfReducedMaxHealthBar then
            frame.dfReducedMaxHealthBar:Hide()
            if DF.RestoreHealthBarFromReducedMax then DF:RestoreHealthBarFromReducedMax(frame) end
        end

        if frame.dfHealPredictionBar then frame.dfHealPredictionBar:Hide() end
        if frame.dfHealPredictionBar2 then frame.dfHealPredictionBar2:Hide() end
        if frame.dfOverhealSpark then frame.dfOverhealSpark:Hide() end
        DF:ApplyDeadFade(frame, "Dead")








        if not frame.dfLastKnownDead then
            frame.dfLastKnownDead = true
            if DF.UpdateAuras_Enhanced then DF:UpdateAuras_Enhanced(frame) end
        end




        if deathLatchedUnits and not deathLatchedUnits[unit] then
            local set = DF.AuraContainer.SetUnitDeathLatched
            if set then set(unit, true) end
        end




        if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "all") end
        if DF.RefreshMissingBuffVisibility then DF:RefreshMissingBuffVisibility(frame) end
        return
    end


    DF:ResetDeadFade(frame)









    local wasGone = frame.dfLastKnownDead or frame.dfLastKnownConnected == false















    if deathLatchedUnits and deathLatchedUnits[unit] then
        local set = DF.AuraContainer.SetUnitDeathLatched
        if set then set(unit, nil) end
    end
    frame.dfLastKnownDead = nil
    frame.dfLastKnownConnected = true
    if wasGone and DF.RefreshMissingBuffVisibility then
        DF:RefreshMissingBuffVisibility(frame)
    end


    if DF.HasPendingResurrection and DF:HasPendingResurrection(unit) then
        DF:UpdateResurrectionIcon(frame)

        if DF.UpdateAuras_Enhanced then DF:UpdateAuras_Enhanced(frame) end
    end


    if frame.statusText then
        frame.statusText:SetText("")
        frame.statusText:Hide()
    end




    if frame.healthBar then
        DF.SetHealthBarValue(frame.healthBar, unit, frame)
        DF:UpdateHealthBarAppearance(frame)
    end




    if frame.missingHealthBar then
        DF.SetMissingHealthBarValue(frame.missingHealthBar, unit, frame)
    end




    DF:ApplyHealthText(frame, db, hideLegacyText)












    local absorbMode = db.absorbBarMode or "OVERLAY"
    if absorbMode == "ATTACHED" or absorbMode == "ATTACHED_OVERFLOW" then
        DF:UpdateAbsorb(frame)
    end









    if wasGone or (frame.dfHealPredictionBar and frame.dfHealPredictionBar:IsShown()) then
        DF:UpdateHealPrediction(frame)
    end






    if DF.UpdateReducedMaxHealth then DF:UpdateReducedMaxHealth(frame) end




    if DF.UpdateDispelGradientHealth then
        DF:UpdateDispelGradientHealth(frame)
    end
    




end







function DF:UpdatePower(frame)
    if not frame or not frame.unit then return end
    if not frame.dfPowerBar then return end
    
    local unit = frame.unit
    local db = DF:GetFrameDB(frame)
    


    local showPower = DF:ShouldShowResourceBar(unit, db, nil, nil, nil, frame)

    if not showPower then
        frame.dfPowerBar:Hide()
        return
    end
    

    if not UnitExists(unit) then return end
    
    local power = UnitPower(unit)
    local maxPower = UnitPowerMax(unit)



    if type(power) ~= "number" or type(maxPower) ~= "number" then
        frame.dfPowerBar:Hide()
        return
    end

    frame.dfPowerBar:SetMinMaxValues(0, maxPower)
    frame.dfPowerBar:SetValue(power)




    local cr, cg, cb = DF:GetResourceBarColor(unit, db)
    frame.dfPowerBar:SetStatusBarColor(cr, cg, cb, 1)
    frame.dfPowerBar:Show()
end




function DF:UpdateFrame(frame)
    if not DF.initialized then return end
    if not frame or not frame.unit then return end
    

    if not frame.isRaidFrame then
        DF:UpdateUnitFrame(frame)

        DF:UpdateAuras(frame)
        DF:UpdateReadyCheckIcon(frame)
        if DF.UpdatePingIcon then DF:UpdatePingIcon(frame) end
        DF:UpdateCenterStatusIcon(frame)

        if DF.UpdatePower then
            DF:UpdatePower(frame)
        end
    end









    if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(frame) end
    if DF.UpdateHealPrediction then DF:UpdateHealPrediction(frame) end
    if DF.UpdateAbsorb then DF:UpdateAbsorb(frame) end
end






function DF:ApplyFrameStyle(frame)
    if not frame then return end
    DF:ApplyFrameLayout(frame)
end








local function RefreshFrameFonts(frame, db)
    if not frame or not db then return end


    if frame.nameText then
        local nameFont = db.nameFont or "Fonts\\FRIZQT__.TTF"
        local nameFontSize = db.nameFontSize or 11
        local nameOutline = db.nameTextOutline or "OUTLINE"
        if nameOutline == "NONE" then nameOutline = "" end
        DF:SafeSetFont(frame.nameText, nameFont, nameFontSize, nameOutline)
    end
    

    if frame.healthText then
        local healthFont = db.healthFont or "Fonts\\FRIZQT__.TTF"
        local healthFontSize = db.healthFontSize or 10
        local healthOutline = db.healthTextOutline or "OUTLINE"
        if healthOutline == "NONE" then healthOutline = "" end
        DF:SafeSetFont(frame.healthText, healthFont, healthFontSize, healthOutline)
    end
    

    if frame.statusText then
        local statusFont = db.statusTextFont or "Fonts\\FRIZQT__.TTF"
        local statusFontSize = db.statusTextFontSize or 10
        local statusOutline = db.statusTextOutline or "OUTLINE"
        if statusOutline == "NONE" then statusOutline = "" end
        DF:SafeSetFont(frame.statusText, statusFont, statusFontSize, statusOutline)
    end
end



DF.RefreshFrameFonts = RefreshFrameFonts

function DF:RefreshAllFonts()
    local partyDb = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(function(frame)
            RefreshFrameFonts(frame, partyDb)
        end)
    end
    

    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(function(frame)
            RefreshFrameFonts(frame, raidDb)
        end)
    end
    

    local function RefreshPetFonts(frame, db)
        if not frame then return end
        if frame.nameText then
            local nameFont = db.petNameFont or "Fonts\\FRIZQT__.TTF"
            local nameFontSize = db.petNameFontSize or 9
            local nameFontOutline = db.petNameFontOutline or "OUTLINE"
            if nameFontOutline == "NONE" then nameFontOutline = "" end
            DF:SafeSetFont(frame.nameText, nameFont, nameFontSize, nameFontOutline)
        end
        if frame.healthText then
            local healthFont = db.petHealthFont or "Fonts\\ARIALN.TTF"
            local healthFontSize = db.petHealthFontSize or 8
            local healthFontOutline = db.petHealthFontOutline or "OUTLINE"
            if healthFontOutline == "NONE" then healthFontOutline = "" end
            DF:SafeSetFont(frame.healthText, healthFont, healthFontSize, healthFontOutline)
        end
    end


    if DF.petFrames and DF.petFrames.player then
        RefreshPetFonts(DF.petFrames.player, partyDb)
    end

    if DF.partyPetFrames then
        for _, frame in pairs(DF.partyPetFrames) do
            RefreshPetFonts(frame, partyDb)
        end
    end

    if DF.raidPetFrames then
        for _, frame in pairs(DF.raidPetFrames) do
            RefreshPetFonts(frame, raidDb)
        end
    end


    if DF.testMode and DF.testPetFrames then
        for i = 0, 4 do
            RefreshPetFonts(DF.testPetFrames[i], partyDb)
        end
    end

    if DF.raidTestMode and DF.testRaidPetFrames then
        for i = 1, 40 do
            RefreshPetFonts(DF.testRaidPetFrames[i], raidDb)
        end
    end


    if DF.testMode and DF.testPartyFrames then
        for i = 0, 4 do
            if DF.testPartyFrames[i] then
                RefreshFrameFonts(DF.testPartyFrames[i], partyDb)
            end
        end
    end

    if DF.raidTestMode and DF.testRaidFrames then
        for i = 1, 40 do
            if DF.testRaidFrames[i] then
                RefreshFrameFonts(DF.testRaidFrames[i], raidDb)
            end
        end
    end



    if DF.RefreshPinnedFonts then DF:RefreshPinnedFonts() end
end