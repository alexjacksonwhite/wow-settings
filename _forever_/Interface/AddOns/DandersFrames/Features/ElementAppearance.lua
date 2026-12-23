local addonName, DF = ...


























local pairs, ipairs = pairs, ipairs
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsConnected = UnitIsConnected
local UnitIsPlayer = UnitIsPlayer
local UnitExists = UnitExists
local UnitIsUnit = UnitIsUnit
local UnitClass = UnitClass
local UnitAffectingCombat = UnitAffectingCombat
local IsInInstance = IsInInstance
local CreateColor = CreateColor
local issecretvalue = issecretvalue







local reusableInRangeColor = CreateColor(1, 1, 1, 1)
local reusableOutOfRangeColor = CreateColor(1, 1, 1, 1)






local DEFAULT_COLOR_GRAY = {r = 0.5, g = 0.5, b = 0.5}
local DEFAULT_COLOR_HEALTH = {r = 0.2, g = 0.8, b = 0.2}
local DEFAULT_COLOR_DEAD_BG = {r = 0.3, g = 0, b = 0}
local DEFAULT_COLOR_BACKGROUND = {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
local DEFAULT_COLOR_WHITE = {r = 1, g = 1, b = 1}






local function IsDandersFrame(frame)
    return frame and frame.dfIsDandersFrame
end


local function GetDB(frame)
    return DF:GetFrameDB(frame)
end




local function GetInRange(frame)


    local inRange = frame.dfInRange
    if issecretvalue and issecretvalue(inRange) then
        return inRange
    end
    if inRange ~= nil then
        return inRange
    end
    

    local unit = frame.unit
    if not unit then return true end
    
    if not UnitExists(unit) then
        return true
    elseif DF.UnitIsUnit(unit, "player") then
        return true
    end
    

    return true
end



















DF._frameFadeHoveredFrame = nil

local function AnyFrameHovered()
    local f = DF._frameFadeHoveredFrame
    return f ~= nil and f.dfIsHovered == true
end

function DF:GetFrameBaseAlpha(db, frame)
    if not db then return 1 end






    if db.frameFadeEnabled == false then return 1 end




    if db.frameFadeRevealUnhappyPet and frame then
        local PH = DF.PetHappiness
        local mood = PH and PH.fadeMood
        if mood and mood < 3 and PH.IsOwnPetFrame and PH.IsOwnPetFrame(frame) then
            return DF:GetFrameRevealAlpha(db)
        end
    end
    if db.frameFadeSplitCombat then




        if UnitAffectingCombat("player")
            or (db.frameFadeInstanceUsesCombat and IsInInstance()) then
            return db.frameFadeAlphaInCombat or 1
        end
        if db.frameFadeHoverUsesCombat then


            local hovered = (db.frameFadeHoverScope == "FRAME")
                and (frame and frame.dfIsHovered)
                or (db.frameFadeHoverScope ~= "FRAME" and AnyFrameHovered())
            if hovered then return db.frameFadeAlphaInCombat or 1 end
        end
        return db.frameFadeAlphaOutOfCombat or 1
    end



    if db.frameFadeHoverUsesCombat then
        local hovered = (db.frameFadeHoverScope == "FRAME")
            and (frame and frame.dfIsHovered)
            or (db.frameFadeHoverScope ~= "FRAME" and AnyFrameHovered())
        if hovered then return 1 end
    end
    return db.frameFadeAlpha or 1
end




function DF:GetFrameRevealAlpha(db)
    if not db or db.frameFadeEnabled == false then return 1 end
    if db.frameFadeSplitCombat then return db.frameFadeAlphaInCombat or 1 end
    return 1
end






function DF:GetStatusIconBaseAlpha(db, frame)
    if db and db.healthFadeEnabled and db.healthFadeRevealsFrame then
        return DF:GetFrameRevealAlpha(db)
    end
    return DF:GetFrameBaseAlpha(db, frame)
end



local function RefreshFrameFadeOn(f)
    DF:UpdateFrameAppearance(f)
    if DF.UpdateStatusIconsAppearance then DF:UpdateStatusIconsAppearance(f) end
end
DF.RefreshFrameFadeOn = RefreshFrameFadeOn



local function SweepFrameFade()
    if DF.IterateAllFrames then
        DF:IterateAllFrames(function(f)
            if f and f.dfIsDandersFrame then RefreshFrameFadeOn(f) end
        end)
    end


    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(function(child)
            if child and child.dfIsDandersFrame then RefreshFrameFadeOn(child) end
        end)
    end


    for f in pairs(DF.StandaloneFrames or {}) do
        if not f.dfPreview and f.dfIsDandersFrame then RefreshFrameFadeOn(f) end
    end
end














local function SweepIfNothingHovered()
    if DF._frameFadeHoveredFrame == nil and not UnitAffectingCombat("player") then
        SweepFrameFade()
    end
end
local function SweepIfNothingHoveredAnyTime()
    if DF._frameFadeHoveredFrame == nil then SweepFrameFade() end
end
function DF:RefreshFrameFadeForHover(frame)
    if not (frame and frame.dfIsDandersFrame) then return end
    local db = DF:GetFrameDB(frame)
    if not (db and db.frameFadeHoverUsesCombat and db.frameFadeEnabled ~= false) then return end
    local skipInCombat = db.frameFadeSplitCombat
    if db.frameFadeHoverScope == "FRAME" then
        if skipInCombat and UnitAffectingCombat("player") then return end
        RefreshFrameFadeOn(frame)
        return
    end
    if frame.dfIsHovered then
        local wasNone = DF._frameFadeHoveredFrame == nil
        DF._frameFadeHoveredFrame = frame
        if wasNone and not (skipInCombat and UnitAffectingCombat("player")) then SweepFrameFade() end
    elseif DF._frameFadeHoveredFrame == frame then
        DF._frameFadeHoveredFrame = nil
        C_Timer.After(0, skipInCombat and SweepIfNothingHovered or SweepIfNothingHoveredAnyTime)
    end
end


















local function ApplyOORAlpha(element, inRange, inAlpha, oorAlpha)
    if not element then return end
    if not (issecretvalue and issecretvalue(inRange)) then

        element:SetAlpha(inRange and inAlpha or oorAlpha)
        return
    end
    if element.SetAlphaFromBoolean then
        element:SetAlphaFromBoolean(inRange, inAlpha, oorAlpha)
    else


        element:SetAlpha(inAlpha)
    end
end















local function IsDeadOrOffline(frame)
    if frame.dfIsDead ~= nil then return frame.dfIsDead end
    local unit = frame.unit
    if not unit or not UnitExists(unit) then return false end




    return UnitIsDeadOrGhost(unit)
        or (UnitIsPlayer(unit) and not UnitIsConnected(unit))
end



















local STATUS_ICON_NO_OOR_FADE = {
    summonIcon        = true,
    resurrectionIcon  = true,
}




local STATUS_ICON_PREFIXES = {
    "summonIcon", "resurrectionIcon", "phasedIcon", "afkIcon",
    "vehicleIcon", "raidRoleIcon", "bgCarrierIcon", "combatIcon",
    "pingIcon",
}

function DF:GetStatusIconFadeAlpha(frame, prefix)
    if not frame then return 1.0 end
    local db = GetDB(frame)
    if not db then return 1.0 end




    local alpha = DF:GetStatusIconBaseAlpha(db, frame)

    local dead = IsDeadOrOffline(frame)
    if dead and db.fadeDeadFrames then
        alpha = alpha * (db.fadeDeadIcons or 1.0)
    end

    if not STATUS_ICON_NO_OOR_FADE[prefix] then
        local inRange = GetInRange(frame)


        if not (issecretvalue and issecretvalue(inRange)) and inRange == false then





            alpha = alpha * (db.oorEnabled and (db.oorIconsAlpha or 0.5)
                or (db.rangeFadeAlpha or db.rangeAlpha or 0.4))
        end
    end
    return alpha
end






















function DF:UpdateStatusIconsAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local db = GetDB(frame)
    if not db then return end

    for i = 1, #STATUS_ICON_PREFIXES do
        local prefix = STATUS_ICON_PREFIXES[i]
        local icon = frame[prefix]


        if icon and icon.IsShown and icon:IsShown() then
            icon:SetAlpha((db[prefix .. "Alpha"] or 1) * DF:GetStatusIconFadeAlpha(frame, prefix))
        end
    end
end


local function IsOffline(frame)
    if frame.dfIsOffline ~= nil then return frame.dfIsOffline end
    local unit = frame.unit
    if not unit or not UnitExists(unit) then return false end

    return UnitIsPlayer(unit) and not UnitIsConnected(unit)
end


local function IsHealthFadeEnabled(db)
    return db and db.healthFadeEnabled
end






local secretClassColor = { r = 0.5, g = 0.5, b = 0.5 }
local function GetClassColor(frame)
    local class = frame.dfClassToken
    if not class then
        local unit = frame.unit
        if not unit or not UnitExists(unit) then
            return DEFAULT_COLOR_GRAY
        end
        local _
        _, class = UnitClass(unit)
        if issecretvalue and issecretvalue(class) and DF.GetReactionHealthColor then
            local c = secretClassColor
            c.r, c.g, c.b = DF:GetReactionHealthColor(unit, "REACTION", frame)
            return c
        end
    end
    return DF:GetClassColor(class)
end







function DF:UpdateHealthBarAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.healthBar then return end
    
    local db = GetDB(frame)
    if not db then return end
    




    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local unit = frame.unit
    local deadOrOffline = IsDeadOrOffline(frame)
    local offline = IsOffline(frame)
    local inRange = GetInRange(frame)
    local aggroActive = frame.dfAggroActive and frame.dfAggroColor


    local tex = frame.healthBar:GetStatusBarTexture()
    if not tex then return end




    local colorMode = db.healthColorMode or "CLASS"
    local alpha
    if colorMode == "CUSTOM" then
        local c = db.healthColor
        alpha = (c and c.a) or 1.0
    else
        alpha = db.classColorAlpha or 1.0
    end

    if deadOrOffline and db.fadeDeadFrames then
        alpha = db.fadeDeadHealthBar or 1
    end












    local adHealthBarActive = frame.dfAD and frame.dfAD.healthbar
    local adHealthBarMode   = adHealthBarActive and frame.dfAD.healthbarMode

    if adHealthBarMode == "replace" then

    elseif aggroActive then

        local c = frame.dfAggroColor
        tex:SetVertexColor(c.r, c.g, c.b)
    elseif deadOrOffline then

        if offline then
            tex:SetVertexColor(0.5, 0.5, 0.5)
        else
            tex:SetVertexColor(0.3, 0.3, 0.3)
        end
    else

        if colorMode == "PERCENT" then





            local testPct = frame.dfHealthPct
            if testPct and DF.GetHealthGradientColor then
                local c = DF:GetHealthGradientColor(testPct, db, frame.dfClassToken, "healthColor")
                if c then
                    tex:SetVertexColor(c.r, c.g, c.b)
                    return
                end
            end
            local curve = DF:GetCurveForUnit(unit, db)
            if curve and unit and UnitHealthPercent then
                local color = UnitHealthPercent(unit, true, curve)
                if color then
                    tex:SetVertexColor(color:GetRGB())
                else

                    local classColor = GetClassColor(frame)
                    tex:SetVertexColor(classColor.r, classColor.g, classColor.b)
                end
            else

                local classColor = GetClassColor(frame)
                tex:SetVertexColor(classColor.r, classColor.g, classColor.b)
            end
        elseif colorMode == "CLASS" then
            local classColor = GetClassColor(frame)
            tex:SetVertexColor(classColor.r, classColor.g, classColor.b)
        elseif colorMode == "CUSTOM" then
            local c = db.healthColor or DEFAULT_COLOR_HEALTH
            tex:SetVertexColor(c.r, c.g, c.b)
        elseif colorMode == "REACTION" or colorMode == "CLASS_REACTION" then


            tex:SetVertexColor(DF:GetReactionHealthColor(unit, colorMode, frame))
        elseif colorMode == "HAPPINESS" then




            local c = frame.dfHappinessHealth
            if not c then c = GetClassColor(frame) end
            tex:SetVertexColor(c.r, c.g, c.b)
        else

            tex:SetVertexColor(0, 0.8, 0)
        end
    end




    if adHealthBarMode == "replace" then







        local ad = frame.dfAD
        local adAlpha = ad.healthbarEffectiveBlend or ad.healthbarBlend or alpha




        if not ad.healthbarPulseOn then
            tex:SetAlpha(adAlpha)
        end
    elseif db.oorEnabled then

        local oorAlpha = db.oorHealthBarAlpha or 0.2
        ApplyOORAlpha(tex, inRange, alpha, oorAlpha)
    else

        tex:SetAlpha(alpha)
    end
end






function DF:UpdateMissingHealthBarAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.missingHealthBar then return end





    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local unit = frame.unit
    if not unit then return end


    local db = GetDB(frame)
    if db and db.oorEnabled then
        local inRange = GetInRange(frame)
        local oorAlpha = db.oorMissingHealthAlpha or 0.2
        ApplyOORAlpha(frame.missingHealthBar, inRange, 1.0, oorAlpha)
    end


    DF.SetMissingHealthBarValue(frame.missingHealthBar, unit, frame)
end






function DF:UpdateBackgroundAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.background then return end
    
    local db = GetDB(frame)
    if not db then return end
    




    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    

    if DF.isAdjustingBackgroundColor then return end
    

    local backgroundMode = db.backgroundMode or "BACKGROUND"
    if backgroundMode == "MISSING_HEALTH" then

        frame.background:SetAlpha(0)
        return
    end

    
    local unit = frame.unit
    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)
    

    local bgTexture = db.backgroundTexture or "Solid"
    local isTexturedBg = bgTexture ~= "Solid" and bgTexture ~= ""
    



    local r, g, b = 0.1, 0.1, 0.1
    local baseAlpha = 0.8
    
    local bgMode = db.backgroundColorMode or "CUSTOM"
    

    local useDeadColor = deadOrOffline and db.fadeDeadFrames and db.fadeDeadUseCustomColor
    
    if useDeadColor then

        local c = db.fadeDeadBackgroundColor or DEFAULT_COLOR_DEAD_BG
        r, g, b = c.r, c.g, c.b
        baseAlpha = 0.8







    elseif bgMode == "CLASS"
        and ((frame and frame.dfClassToken) or (unit and UnitExists(unit))) then
        local classColor = GetClassColor(frame)
        r, g, b = classColor.r, classColor.g, classColor.b
        baseAlpha = db.backgroundClassAlpha or 0.3
    elseif bgMode == "CUSTOM" then
        local c = db.backgroundColor or DEFAULT_COLOR_BACKGROUND
        r, g, b = c.r, c.g, c.b
        baseAlpha = c.a or 0.8
    else

        local c = db.backgroundColor or DEFAULT_COLOR_BACKGROUND
        r, g, b = c.r, c.g, c.b
        baseAlpha = c.a or 0.8
    end
    



    local finalAlpha = baseAlpha
    
    if deadOrOffline and db.fadeDeadFrames then
        finalAlpha = db.fadeDeadBackground or 1
    end
    



    if db.oorEnabled then

        local oorBgAlpha = db.oorBackgroundAlpha or 0.1
        
        if isTexturedBg then

            frame.background:SetAlpha(1.0)
            if frame.background.SetVertexColorFromBoolean then

                reusableInRangeColor:SetRGBA(r, g, b, finalAlpha)
                reusableOutOfRangeColor:SetRGBA(r, g, b, oorBgAlpha)
                frame.background:SetVertexColorFromBoolean(inRange, reusableInRangeColor, reusableOutOfRangeColor)
            else
                local effectiveAlpha = inRange and finalAlpha or oorBgAlpha
                frame.background:SetVertexColor(r, g, b, effectiveAlpha)
            end
        else

            frame.background:SetColorTexture(r, g, b, 1.0)
            ApplyOORAlpha(frame.background, inRange, finalAlpha, oorBgAlpha)
        end
    else

        if isTexturedBg then
            frame.background:SetAlpha(1.0)
            frame.background:SetVertexColor(r, g, b, finalAlpha)
        else
            frame.background:SetColorTexture(r, g, b, 1.0)
            frame.background:SetAlpha(finalAlpha)
        end
    end
end






function DF:UpdateNameTextAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.nameText then return end






    local db = GetDB(frame)
    if not db then return end

    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)




    local r, g, b = 1, 1, 1
    local baseAlpha = 1.0

    if db.nameTextUseClassColor then

        local classColor = GetClassColor(frame)
        r, g, b = classColor.r, classColor.g, classColor.b
    elseif deadOrOffline then

        r, g, b = 0.5, 0.5, 0.5
    else
        local c = db.nameTextColor or DEFAULT_COLOR_WHITE
        r, g, b = c.r, c.g, c.b
        baseAlpha = c.a or 1.0
    end






    local alpha = baseAlpha

    if deadOrOffline and db.fadeDeadFrames then
        alpha = db.fadeDeadName or 1.0
    end






    frame.nameText:SetTextColor(r, g, b, 1.0)

    if db.oorEnabled then
        local oorAlpha = db.oorTextAlpha or 0.55
        ApplyOORAlpha(frame.nameText, inRange, alpha, oorAlpha)
    else
        frame.nameText:SetAlpha(alpha)
    end
end





function DF:UpdateHealthTextAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.healthText then return end

    local db = GetDB(frame)
    if not db then return end



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)




    local r, g, b = 1, 1, 1
    local baseAlpha = 1.0

    if db.healthTextUseClassColor then
        local classColor = GetClassColor(frame)
        r, g, b = classColor.r, classColor.g, classColor.b
    else
        local c = db.healthTextColor or DEFAULT_COLOR_WHITE
        r, g, b = c.r, c.g, c.b
        baseAlpha = c.a or 1.0
    end





    local alpha = baseAlpha

    if deadOrOffline and db.fadeDeadFrames then
        alpha = db.fadeDeadHealthBar or 1
    end






    frame.healthText:SetTextColor(r, g, b, 1.0)

    if db.oorEnabled then
        local oorAlpha = db.oorTextAlpha or 0.55
        ApplyOORAlpha(frame.healthText, inRange, alpha, oorAlpha)
    else
        frame.healthText:SetAlpha(alpha)
    end
end





function DF:UpdateStatusTextAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.statusText then return end

    local db = GetDB(frame)
    if not db then return end



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local deadOrOffline = IsDeadOrOffline(frame)


    local c = db.statusTextColor or DEFAULT_COLOR_WHITE
    local r, g, b = c.r, c.g, c.b
    local baseAlpha = c.a or 1.0

    local alpha = baseAlpha
    if deadOrOffline and db.fadeDeadFrames then
        alpha = db.fadeDeadStatusText or 1.0
    end


    frame.statusText:SetTextColor(r, g, b, 1.0)
    frame.statusText:SetAlpha(alpha)
end





function DF:UpdatePowerBarAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.dfPowerBar then return end
    
    local db = GetDB(frame)
    if not db then return end
    


    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    
    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)
    


    
    local alpha = 1.0
    
    if deadOrOffline and db.fadeDeadFrames then
        alpha = db.fadeDeadPowerBar or 0
    end
    
    if db.oorEnabled then
        local oorAlpha = db.oorPowerBarAlpha or 0.2
        ApplyOORAlpha(frame.dfPowerBar, inRange, alpha, oorAlpha)
    else
        frame.dfPowerBar:SetAlpha(alpha)
    end
end








function DF:UpdateBorderAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.border then return end

    local db = GetDB(frame)
    if not db then return end



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local inRange = GetInRange(frame)
    local alpha = 1.0

    if db.oorEnabled then
        local oorAlpha = db.oorBorderAlpha or 0.2
        ApplyOORAlpha(frame.border, inRange, alpha, oorAlpha)













        frame.border.dfOORActive  = true
        frame.border.dfOORInRange = inRange
        frame.border.dfOORAlpha   = oorAlpha
    else


        frame.border:SetAlpha(alpha)
        frame.border.dfOORActive = false
    end
end





function DF:UpdateBuffIconsAppearance(frame)
    if not IsDandersFrame(frame) then return end



    local row = frame.buffFactory and frame.buffFactory:GetFrame()
    if not row then return end

    local db = GetDB(frame)
    if not db then return end



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)








    local base = db.buffAlpha or 1
    local alpha = base
    if deadOrOffline and db.fadeDeadFrames then
        alpha = alpha * (db.fadeDeadAuras or 1.0)
    end

    if db.oorEnabled then
        ApplyOORAlpha(row, inRange, alpha, base * (db.oorAurasAlpha or 0.2))
    else
        row:SetAlpha(alpha)
    end
end





function DF:UpdateDebuffIconsAppearance(frame)
    if not IsDandersFrame(frame) then return end

    local row = frame.debuffFactory and frame.debuffFactory:GetFrame()
    if not row then return end

    local db = GetDB(frame)
    if not db then return end



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)








    local base = db.debuffAlpha or 1
    local alpha = base
    if deadOrOffline and db.fadeDeadFrames then
        alpha = alpha * (db.fadeDeadAuras or 1.0)
    end

    if db.oorEnabled then
        ApplyOORAlpha(row, inRange, alpha, base * (db.oorAurasAlpha or 0.2))
    else
        row:SetAlpha(alpha)
    end
end






function DF:UpdateRoleIconAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.roleIcon then return end

    local db = GetDB(frame)
    if not db then return end

    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)
    
    local alpha = db.roleIconAlpha or 1.0
    if deadOrOffline and db.fadeDeadFrames then
        alpha = (db.fadeDeadIcons or 1.0) * (db.roleIconAlpha or 1.0)
    end

    if db.oorEnabled then
        local oorAlpha = db.oorIconsAlpha or 0.5
        ApplyOORAlpha(frame.roleIcon, inRange, alpha, oorAlpha)
    else
        frame.roleIcon:SetAlpha(alpha)
    end
end

function DF:UpdateLeaderIconAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.leaderIcon then return end
    
    local db = GetDB(frame)
    if not db then return end
    

    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    
    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)
    
    local alpha = db.leaderIconAlpha or 1.0
    if deadOrOffline and db.fadeDeadFrames then
        alpha = (db.fadeDeadIcons or 1.0) * (db.leaderIconAlpha or 1.0)
    end

    if db.oorEnabled then
        local oorAlpha = db.oorIconsAlpha or 0.5
        ApplyOORAlpha(frame.leaderIcon, inRange, alpha, oorAlpha)
    else
        frame.leaderIcon:SetAlpha(alpha)
    end
end

function DF:UpdateRaidTargetIconAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.raidTargetIcon then return end
    
    local db = GetDB(frame)
    if not db then return end
    

    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    
    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)
    
    local alpha = db.raidTargetIconAlpha or 1.0
    if deadOrOffline and db.fadeDeadFrames then
        alpha = (db.fadeDeadIcons or 1.0) * (db.raidTargetIconAlpha or 1.0)
    end

    if db.oorEnabled then
        local oorAlpha = db.oorIconsAlpha or 0.5
        ApplyOORAlpha(frame.raidTargetIcon, inRange, alpha, oorAlpha)
    else
        frame.raidTargetIcon:SetAlpha(alpha)
    end
end

function DF:UpdateReadyCheckIconAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.readyCheckIcon then return end
    
    local db = GetDB(frame)
    if not db then return end
    

    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    
    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)
    
    local alpha = db.readyCheckIconAlpha or 1.0
    if deadOrOffline and db.fadeDeadFrames then
        alpha = (db.fadeDeadIcons or 1.0) * (db.readyCheckIconAlpha or 1.0)
    end

    if db.oorEnabled then
        local oorAlpha = db.oorIconsAlpha or 0.5
        ApplyOORAlpha(frame.readyCheckIcon, inRange, alpha, oorAlpha)
    else
        frame.readyCheckIcon:SetAlpha(alpha)
    end
end





function DF:UpdateDispelOverlayAppearance(frame)
    if not IsDandersFrame(frame) then return end

    local db = GetDB(frame)
    if not db then return end


    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end










    for _, h in ipairs({ frame.dispelFactory, frame.dispelIconRow }) do
        if h and h.GetFrame then
            local w = h:GetFrame()
            if w then
                local fDeadAlpha = 1.0
                if IsDeadOrOffline(frame) and db.fadeDeadFrames then
                    fDeadAlpha = db.fadeDeadBackground or 1
                end
                if db.oorEnabled then
                    local fInRange = GetInRange(frame)
                    local fOorAlpha = db.oorDispelOverlayAlpha or 0.2
                    ApplyOORAlpha(w, fInRange, fDeadAlpha, fDeadAlpha * fOorAlpha)
                else
                    w:SetAlpha(fDeadAlpha)
                end
            end
        end
    end

    if not frame.dfDispelOverlay then return end

    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)
    local overlay = frame.dfDispelOverlay


    local deadAlpha = 1.0
    if deadOrOffline and db.fadeDeadFrames then
        deadAlpha = db.fadeDeadBackground or 1
    end











    local gradAlpha = 1.0 * deadAlpha
    local brdAlpha  = 1.0 * deadAlpha
    local icnAlpha  = (db.dispelIconAlpha or 1) * deadAlpha

    if db.oorEnabled then
        local oorAlpha = db.oorDispelOverlayAlpha or 0.2
        ApplyOORAlpha(overlay.gradient,     inRange, gradAlpha, gradAlpha * oorAlpha)

        ApplyOORAlpha(overlay.borderRingHost, inRange, brdAlpha, brdAlpha * oorAlpha)
        if overlay.icons then
            for _, icon in pairs(overlay.icons) do
                ApplyOORAlpha(icon, inRange, icnAlpha, icnAlpha * oorAlpha)
            end
        end
        if DF.ApplyDispelOverlayAppearance then
            DF:ApplyDispelOverlayAppearance(frame)
        end
    else
        if overlay.gradient     then overlay.gradient:SetAlpha(gradAlpha) end
        if overlay.borderRingHost then overlay.borderRingHost:SetAlpha(brdAlpha) end
        if overlay.icons then
            for _, icon in pairs(overlay.icons) do
                icon:SetAlpha(icnAlpha)
            end
        end
    end
end





function DF:UpdateMissingBuffAppearance(frame)
    if not IsDandersFrame(frame) then return end




    local strip = frame.missingBuffStrip














    if not strip then return end

    local db = GetDB(frame)
    if not db then return end





    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local deadOrOffline = IsDeadOrOffline(frame)
    local inRange = GetInRange(frame)

    local alpha = 1.0
    if deadOrOffline and db.fadeDeadFrames then
        alpha = db.fadeDeadIcons or 1.0
    end

    if db.oorEnabled then
        ApplyOORAlpha(strip, inRange, alpha, db.oorMissingBuffAlpha or 0.5)
    else
        strip:SetAlpha(alpha)
    end
end





function DF:UpdateAbsorbBarAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.dfAbsorbBar then return end










    local db = GetDB(frame)
    if not db then return end




    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    if not db.oorEnabled then return end

    local inRange = GetInRange(frame)
    local oorAlpha = db.oorAbsorbBarAlpha or 0.5
    local mode = db.absorbBarMode or "OVERLAY"

    if mode == "ATTACHED_OVERFLOW" then











        if DF.RefreshAbsorbBarVisibility then
            DF:RefreshAbsorbBarVisibility(frame)
        else
            ApplyOORAlpha(frame.dfAbsorbBar, inRange, 1.0, oorAlpha)
        end
    else

        ApplyOORAlpha(frame.dfAbsorbBar, inRange, 1.0, oorAlpha)
    end
end





function DF:UpdateHealAbsorbBarAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.dfHealAbsorbBar then return end




    local db = GetDB(frame)
    if not db then return end
    



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    
    local inRange = GetInRange(frame)
    
    if db.oorEnabled then
        local oorAlpha = db.oorAbsorbBarAlpha or 0.5
        ApplyOORAlpha(frame.dfHealAbsorbBar, inRange, 1.0, oorAlpha)
    end
end





function DF:UpdateHealPredictionBarAppearance(frame)
    if not IsDandersFrame(frame) then return end
    if not frame.dfHealPredictionBar then return end




    local db = GetDB(frame)
    if not db then return end
    



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    
    local inRange = GetInRange(frame)
    
    if db.oorEnabled then
        local oorAlpha = db.oorAbsorbBarAlpha or 0.5
        ApplyOORAlpha(frame.dfHealPredictionBar, inRange, 1.0, oorAlpha)



        if frame.dfHealPredictionBar2 then
            ApplyOORAlpha(frame.dfHealPredictionBar2, inRange, 1.0, oorAlpha)
        end
    end
end





function DF:UpdateDefensiveIconAppearance(frame)
    if not IsDandersFrame(frame) then return end

    local row = frame.defensiveFactory and frame.defensiveFactory:GetFrame()
    if not row then return end

    local db = GetDB(frame)
    if not db then return end





    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local inRange = GetInRange(frame)

    if db.oorEnabled then
        ApplyOORAlpha(row, inRange, 1.0, db.oorDefensiveIconAlpha or 0.5)
    else
        row:SetAlpha(1.0)
    end
end




























local AD_STORE_KEYS = { "healthbar", "background", "border", "placed",
                        "nametext", "healthtext", "fgroups", "dgroups" }


























function DF:ForEachAuraDesignerAlphaHost(frame, fn, retryDenied)
    local store = frame and frame.dfADFactory
    if not (store and fn) then return end
    for _, storeKey in ipairs(AD_STORE_KEYS) do
        local t = store[storeKey]
        if t then
            for _, entry in pairs(t) do
                local h = entry and entry.handle



















                local ver = DF.auraLayoutVersion or 0
                local denied = h and h._dfAlphaHostDeniedVer == ver and not retryDenied
                if retryDenied and h then h._dfAlphaHostDeniedVer = nil end
                local f = (h and not denied and h.GetAlphaHost) and h:GetAlphaHost() or nil
                if f then
                    local ok, err = pcall(fn, f, h._dfADBaseAlpha or 1.0, h)
                    if not ok then




















                        local okPlain = pcall(f.SetAlpha, f, h._dfADBaseAlpha or 1.0)
                        if not okPlain then
                            h._dfAlphaHostDeniedVer = ver







                            DF._adDeniedHostFrames = DF._adDeniedHostFrames or {}
                            DF._adDeniedHostFrames[frame] = true
                        end




                        if not DF._warnedADAlphaHost then
                            DF._warnedADAlphaHost = true




                            local okName, name = pcall(f.GetDebugName, f)
                            if DF:DebugActive("AURACONTAINER") then
                                DF:DebugWarn("AURACONTAINER",
                                    "AD alpha host refused a tainted write. plainSetAlphaOK=%s readableName=%s host=%s err=%s",
                                    tostring(okPlain), tostring(okName),
                                    okName and tostring(name) or "<refused>",
                                    tostring(err))
                            end
                        end
                    end
                end
            end
        end
    end
end

function DF:UpdateAuraDesignerAppearance(frame, forceRetryDenied)
    if not IsDandersFrame(frame) then return end




    if not frame.dfADFactory then return end

    local db = GetDB(frame)
    if not db then return end





    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local inRange = GetInRange(frame)
    local oorOn = db.oorEnabled
    local oorAlpha = db.oorAuraDesignerAlpha or 0.2











    local rangeEdge = false
    if not (issecretvalue and issecretvalue(inRange)) then
        local now = inRange and true or false
        rangeEdge = (frame._dfADLastInRange ~= nil) and (frame._dfADLastInRange ~= now)
        frame._dfADLastInRange = now
    end

    DF:ForEachAuraDesignerAlphaHost(frame, function(f, base, h)







        if h and h.button then
            f:SetAlpha(base)
        elseif oorOn then
            ApplyOORAlpha(f, inRange, base, oorAlpha)
        else
            f:SetAlpha(base)
        end
    end, rangeEdge or forceRetryDenied)









    local slotHost = DF.AuraContainer and DF.AuraContainer.GetSlotOwnerAlphaHost
        and DF.AuraContainer:GetSlotOwnerAlphaHost(frame)
    if slotHost then






        local okSlot
        if oorOn then
            okSlot = pcall(ApplyOORAlpha, slotHost, inRange, 1.0, oorAlpha)
        else
            okSlot = pcall(slotHost.SetAlpha, slotHost, 1.0)
        end
        if not okSlot then
            DF._adDeniedHostFrames = DF._adDeniedHostFrames or {}
            DF._adDeniedHostFrames[frame] = true
        end
    end
end



















function DF:DebugADAlphaHosts(unit)
    unit = (unit and unit ~= "" and unit) or "player"
    local o = DF:Out("AD Alpha Hosts", "unit " .. unit)






    local frame
    if unit == "last" then
        frame = DF._lastHoverFrame
        if not frame then
            o:Line("No DF frame has been hovered yet — put the mouse over the frame whose "
                .. "indicator is not fading, then run this again.", "WARN")
            return
        end
        unit = frame.unit or "?"
        o:Line("Using the last hovered frame — unit " .. tostring(unit), "NEUTRAL")
    end
    if not frame and DF.IterateAllFrames then
        DF:IterateAllFrames(function(f) if not frame and f.unit == unit then frame = f end end)
        if not frame then
            DF:IterateAllFrames(function(f)
                if not frame and f.unit then
                    local ok, same = pcall(UnitIsUnit, f.unit, unit)
                    if ok and same then frame = f end
                end
            end)
        end
    end
    if not frame then
        o:Line("No DF party/raid/arena frame is currently driving that unit.", "WARN")
        o:Line("Try `last` (the frame you most recently hovered), a partyN/raidN token, "
            .. "target, or a player name.", "NEUTRAL")
        return
    end



    o:Line("Reporting on unit: " .. tostring(unit), "NEUTRAL")



    local function probe(f)
        if not f then return "absent" end
        local okW = pcall(f.SetAlpha, f, f.dfProbeBase or 1.0)
        local okR = pcall(f.GetDebugName, f)
        return (okW and "write OK" or "WRITE REFUSED") .. " / " .. (okR and "name OK" or "name refused")
    end

    o:Section("Baseline (DF-owned)")
    o:Field("unit frame", probe(frame), "NEUTRAL")
    o:Field("contentOverlay", probe(frame.contentOverlay), "NEUTRAL")
    local slotHost = DF.AuraContainer and DF.AuraContainer.GetSlotOwnerAlphaHost
        and DF.AuraContainer:GetSlotOwnerAlphaHost(frame)
    o:Field("slot-owner anchor", probe(slotHost), "NEUTRAL")











    local pdb = GetDB(frame)
    o:Section("Alpha readings")
    o:Line(string.format("mode: %s", (pdb and pdb.oorEnabled)
        and "ELEMENT (per-element fades)" or "WHOLE-FRAME (cascade)"))
    o:Line(string.format("configured AD out-of-range alpha: %s",
        tostring((pdb and pdb.oorAuraDesignerAlpha) or 0.2)))
    local function alphaOf(f, label)
        if not f then o:Field(label, "absent", "NEUTRAL") return end
        local okA, a = pcall(f.GetAlpha, f)
        local okE, e = pcall(f.GetEffectiveAlpha, f)
        o:Field(label, string.format("alpha=%s effective=%s",
            okA and string.format("%.2f", a or 0) or "unreadable",
            okE and string.format("%.2f", e or 0) or "n/a"), "NEUTRAL")
    end
    alphaOf(frame, "unit frame")
    alphaOf(slotHost, "slot-owner anchor")
    local astore = frame.dfADFactory
    if astore then
        for _, storeKey in ipairs(AD_STORE_KEYS) do
            local t = astore[storeKey]
            if t then
                for entryKey, entry in pairs(t) do
                    local h = entry and entry.handle
                    local f = (h and h.GetAlphaHost) and h:GetAlphaHost() or nil
                    if f then alphaOf(f, storeKey .. "/" .. tostring(entryKey)) end
                end
            end
        end
    end
    o:Line("⚠ Compare the effective alphas against the configured value above. Anchor faded "
        .. "but an indicator not = the cascade breaks between them. Anchor itself unfaded = "
        .. "the one write that should have faded it never landed.", "NEUTRAL")





    o:Section("Why")
    local ir = frame.dfInRange
    if issecretvalue and issecretvalue(ir) then
        o:Field("frame.dfInRange", "SECRET — ApplyOORAlpha is forced onto "
            .. "SetAlphaFromBoolean, the one setter these hosts refuse", "WARN")
    else
        o:Field("frame.dfInRange", tostring(ir),
            (ir == false) and "GOOD" or "NEUTRAL")
    end


    o:Field("AD pass has run?", frame._dfADLastInRange == nil and "NO — never"
        or ("yes, last saw inRange=" .. tostring(frame._dfADLastInRange)),
        frame._dfADLastInRange == nil and "BAD" or "NEUTRAL")
    o:Field("frame queued for restriction-lift retry?",
        (DF._adDeniedHostFrames and DF._adDeniedHostFrames[frame]) and "YES — a write was "
            .. "refused and is waiting on combat end" or "no", "NEUTRAL")
    o:Line("Read it as: pass never ran => trigger. Pass ran with inRange=true while the "
        .. "unit is out of range => the range value is wrong, not the alpha. Pass ran with "
        .. "inRange=false and the anchor still 1.00 => the write itself was rejected.",
        "NEUTRAL")










    if slotHost then
        local oorAlpha = (pdb and pdb.oorAuraDesignerAlpha) or 0.2
        local okForce = pcall(ApplyOORAlpha, slotHost, frame.dfInRange, 1.0, oorAlpha)
        local okRead, after = pcall(slotHost.GetAlpha, slotHost)
        o:Section("Forced write")
        o:Line(string.format("wrote via ApplyOORAlpha: %s   anchor now: %s",
            okForce and "accepted" or "REFUSED",
            okRead and string.format("%.2f", after or 0) or "unreadable"),
            (okForce and okRead and after and after < 0.99) and "GOOD" or "BAD")
        o:Line("Faded now => timing, not writability: the write never ran on the range edge. "
            .. "Still 1.00 => the setter executes and does nothing, and the fade needs a "
            .. "DF-owned dim layer instead.", "NEUTRAL")
    end

    local store = frame.dfADFactory
    if not store then
        o:Line("This frame has no Aura Designer factory store — nothing to probe.", "WARN")
        return
    end

    local ver = DF.auraLayoutVersion or 0
    local total, refused, slotBacked = 0, 0, 0
    for _, storeKey in ipairs(AD_STORE_KEYS) do
        local t = store[storeKey]
        if t then
            local shown = false
            for entryKey, entry in pairs(t) do
                local h = entry and entry.handle
                local f = (h and h.GetAlphaHost) and h:GetAlphaHost() or nil
                if f then
                    if not shown then o:Section(storeKey); shown = true end
                    total = total + 1



                    local kind = h.button and "slot-backed (child of an aura button)"
                                           or "standalone (DF-created)"
                    if h.button then slotBacked = slotBacked + 1 end
                    local okW = pcall(f.SetAlpha, f, h._dfADBaseAlpha or 1.0)
                    if not okW then refused = refused + 1 end
                    local okR = pcall(f.GetDebugName, f)
                    local latched = (h._dfAlphaHostDeniedVer == ver) and " LATCHED-DENIED" or ""
                    o:Line(string.format("%s: %s | write %s, name %s | isHandleFrame=%s%s",
                        tostring(entryKey), kind,
                        okW and "OK" or "REFUSED", okR and "OK" or "refused",
                        tostring(rawequal(f, h.frame)), latched),

                        (not okW) and "BAD" or nil)
                end
            end
        end
    end

    o:Section("Verdict")
    o:Line(string.format("%d host%s probed, %d slot-backed, %d refused",
        total, total == 1 and "" or "s", slotBacked, refused))
    if refused == 0 then
        o:Line("Every host accepts a plain write — the restriction is NOT descending right "
            .. "now. A fade stuck on screen is then a TRIGGER problem, not a writability "
            .. "one: check the range edge, not this.", "GOOD")
    elseif slotBacked > 0 and refused >= slotBacked then
        o:Line("Slot-backed hosts are refusing while DF-owned frames above them accept. "
            .. "That is the access restriction DESCENDING TO CHILDREN — the case the walk's "
            .. "header warns about, and the fade has to move to the DF-owned ancestor.", "BAD")
    else
        o:Line("Mixed result: some hosts refuse and the split does not follow slot-backing. "
            .. "Capture this alongside combat state — the restriction is aura-secrecy "
            .. "scoped, so in and out of combat can differ.", "WARN")
    end
    o:Line("⚠ Run this BOTH in and out of combat on the same unit: the restriction is tied "
        .. "to aura secrecy, so an out-of-combat run alone can read clean while the fade is "
        .. "broken in a fight.", "NEUTRAL")
end

























local function AurasStillSecret()
    return C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() or false
end

local adRegenFrame = CreateFrame("Frame")
adRegenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
adRegenFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
adRegenFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
adRegenFrame:RegisterEvent("ENCOUNTER_END")
adRegenFrame:SetScript("OnEvent", function()
    local queued = DF._adDeniedHostFrames
    if not queued or not next(queued) then return end
    if AurasStillSecret() then return end
    DF._adDeniedHostFrames = nil
    for frame in pairs(queued) do
        if frame.dfIsDandersFrame then
            DF:UpdateAuraDesignerAppearance(frame, true)
        end
    end
end)





function DF:UpdateFrameAppearance(frame)
    if not IsDandersFrame(frame) then return end
    
    local db = GetDB(frame)
    if not db then return end
    



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end
    


    local base = DF:GetFrameBaseAlpha(db, frame)
    if db.oorEnabled then






        if IsHealthFadeEnabled(db) and frame.dfHealthFadeActive and DF.ApplyHealthFadeAlpha
            and DF:ApplyHealthFadeAlpha(frame) then
            return
        end
        ApplyOORAlpha(frame, true, base, base)
    else
        local inRange = GetInRange(frame)

        if IsHealthFadeEnabled(db) and frame.dfHealthFadeActive and DF.ApplyHealthFadeAlpha and DF:ApplyHealthFadeAlpha(frame) then

        else
            local outOfRangeAlpha = db.rangeFadeAlpha or 0.4
            ApplyOORAlpha(frame, inRange, base, outOfRangeAlpha * base)
        end
    end
end









local frameFadeCombatFrame = CreateFrame("Frame")
frameFadeCombatFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
frameFadeCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")


frameFadeCombatFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
frameFadeCombatFrame:SetScript("OnEvent", function()
    local partyDB = DF.GetDB and DF:GetDB()
    local raidDB = DF.GetRaidDB and DF:GetRaidDB()
    if not ((partyDB and partyDB.frameFadeSplitCombat) or (raidDB and raidDB.frameFadeSplitCombat)) then
        return
    end
    SweepFrameFade()
end)











function DF:UpdateRangeAppearance(frame)
    if not IsDandersFrame(frame) then return end
    
    local db = GetDB(frame)
    if not db then return end
    
    if db.oorEnabled then


        DF:UpdateAllElementAppearances(frame)
    else




        DF:UpdateFrameAppearance(frame)
    end





    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "range") end

















    if DF.RefreshMissingBuffVisibility then DF:RefreshMissingBuffVisibility(frame) end
end




















local ELEMENT_APPEARANCE_STEPS = {





    "UpdateFrameAppearance",
    "UpdateAuraDesignerAppearance",
    "UpdateHealthBarAppearance",
    "UpdateMissingHealthBarAppearance",
    "UpdateBackgroundAppearance",
    "UpdateBorderAppearance",
    "UpdateNameTextAppearance",
    "UpdateHealthTextAppearance",
    "UpdateStatusTextAppearance",
    "UpdatePowerBarAppearance",
    "UpdateBuffIconsAppearance",
    "UpdateDebuffIconsAppearance",
    "UpdateRoleIconAppearance",
    "UpdateLeaderIconAppearance",
    "UpdateRaidTargetIconAppearance",
    "UpdateReadyCheckIconAppearance",
    "UpdateDispelOverlayAppearance",
    "UpdateMissingBuffAppearance",
    "UpdateAbsorbBarAppearance",
    "UpdateHealAbsorbBarAppearance",
    "UpdateHealPredictionBarAppearance",
    "UpdateDefensiveIconAppearance",



    "UpdateStatusIconsAppearance",

    "UpdateFrameOwnedAppearance",
}

function DF:UpdateFrameOwnedAppearance(frame)
    local fn = rawget(frame, "dfOnElementAppearance")
    if type(fn) == "function" then fn(frame) end
end

function DF:UpdateAllElementAppearances(frame)
    if not IsDandersFrame(frame) then return end

    local failed = false
    for i = 1, #ELEMENT_APPEARANCE_STEPS do
        local name = ELEMENT_APPEARANCE_STEPS[i]
        local fn = DF[name]
        if fn then
            local ok, err = pcall(fn, DF, frame)
            if not ok then
                failed = true
                if not DF._warnedElementAppearance then
                    DF._warnedElementAppearance = true
                    if DF.DebugWarn then
                        if DF:DebugActive("RANGE") then
                            DF:DebugWarn("RANGE", "%s threw during the appearance pass on %s: %s",
                                name, tostring(frame.unit), tostring(err))
                        end
                    end
                end
            end
        end
    end



    if failed then frame.dfInRange = nil end
end





function DF:UpdateAllFrameAppearances()
    local function updateFrame(frame)
        if frame and frame.dfIsDandersFrame then
            DF:UpdateAllElementAppearances(frame)
        end
    end
    

    if DF.IterateAllFrames then
        DF:IterateAllFrames(updateFrame)
    end
    




    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(updateFrame)
    end



    for f in pairs(DF.StandaloneFrames or {}) do
        if not f.dfPreview and f.dfIsDandersFrame then
            if f.unit and f:IsVisible() then
                updateFrame(f)
            else
                DF:UpdateFrameAppearance(f)
            end
        end
    end
end






