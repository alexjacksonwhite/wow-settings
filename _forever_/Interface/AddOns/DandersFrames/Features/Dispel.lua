local addonName, DF = ...












local pairs, ipairs, type = pairs, ipairs, type
local min, max = math.min, math.max
local issecretvalue = issecretvalue




local EDGE_GRADIENT_TEXTURES = {
    TOP = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_V",
    BOTTOM = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_V_Rev",
    LEFT = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_H",
    RIGHT = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_H_Rev",
}











DF.dispelCurveGen = 0



function DF:InvalidateDispelColorCurve()
    DF.debuffBorderCurve = nil
    DF.dispelColorMap = nil









    DF.dispelCurveGen = (DF.dispelCurveGen or 0) + 1
    if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
end







local function GetTestDispelColor(dispelType)





    return DF:ResolveDispelColor(dispelType)
end





local function DispelBorderStyle()
    return DF:ResolveDispelTextureStyle("Color")
end







local function BadgeCarrierOptions()
    return {
        style = DF:ResolveDispelTextureStyle("Icon"),
        showWhenHarmful = true,
        showWhenHelpful = false,
    }
end













local function DispelBorderMapFor()
    if DF.GetDispelColorMap then return DF:GetDispelColorMap() end
    return nil
end













local function AttachDispelPulse(hostFrame)
    local anim = hostFrame:CreateAnimationGroup()
    anim:SetLooping("REPEAT")
    local fadeOut = anim:CreateAnimation("Alpha")
    fadeOut:SetFromAlpha(1); fadeOut:SetToAlpha(0.3); fadeOut:SetDuration(0.5)
    fadeOut:SetOrder(1); fadeOut:SetSmoothing("IN_OUT")
    local fadeIn = anim:CreateAnimation("Alpha")
    fadeIn:SetFromAlpha(0.3); fadeIn:SetToAlpha(1); fadeIn:SetDuration(0.5)
    fadeIn:SetOrder(2); fadeIn:SetSmoothing("IN_OUT")
    return anim
end




local function ApplySlotPulse(holder, on)
    if not holder then return end
    if not holder._dfDispelPulse then holder._dfDispelPulse = AttachDispelPulse(holder) end
    if on then
        if not holder._dfDispelPulse:IsPlaying() then holder._dfDispelPulse:Play() end
    else
        if holder._dfDispelPulse:IsPlaying() then holder._dfDispelPulse:Stop() end
        holder:SetAlpha(1)
    end
end




local function SetLegacyOverlayPulse(overlay, on)
    local groups = { overlay.pulseAnim, overlay.gradientPulse, overlay.iconPulse }
    for i = 1, #groups do
        local g = groups[i]
        if g then
            if on then
                if not g:IsPlaying() then g:Play() end
            elseif g:IsPlaying() then
                g:Stop()
            end
        end
    end
    if not on then
        overlay:SetAlpha(1)
        if overlay.gradientPulseHost then overlay.gradientPulseHost:SetAlpha(1) end
        if overlay.iconPulseHost then overlay.iconPulseHost:SetAlpha(1) end
    end
end




















































function DF:ResolveDispelOverlayLevel(frameLevel, db)
    return (frameLevel or 0) + ((db and db.dispelOverlayFrameLevel) or 16)
end

function DF:ResolveDispelGradientLevel(frameLevel, db)
    local style = (db and db.dispelGradientStyle) or "FULL"
    local onCurrentHealth = style == "FULL"
        and db and db.dispelGradientOnCurrentHealth ~= false







    if onCurrentHealth then return (frameLevel or 0) + 4 end


    return DF:ResolveDispelOverlayLevel(frameLevel, db) + 1
end

local function BuildDispelOverlayWidget(host, gradientHost, iconHost)
    local overlay = CreateFrame("Frame", nil, host)
    overlay:SetAllPoints(host)





















    overlay:SetFrameLevel(host:GetFrameLevel() + 16)
    







    overlay.borderRingHost = CreateFrame("Frame", nil, overlay)
    overlay.borderRingHost:SetAllPoints(overlay)
    overlay.borderRingHost:SetFrameLevel(overlay:GetFrameLevel() + 1)
    overlay.borderRing = overlay.borderRingHost:CreateTexture(nil, "ARTWORK")
    overlay.borderRing:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\DF_SquareBorder")
    overlay.borderRing:SetBlendMode("BLEND")
    overlay.borderRingHost:Hide()









    local gradientParent = gradientHost or overlay
    if gradientHost then
        local box = CreateFrame("Frame", nil, gradientHost)
        box:SetAllPoints(gradientHost)
        box:SetFrameLevel(gradientHost:GetFrameLevel())
        overlay.gradientPulseHost = box
        gradientParent = box
    end
    overlay.gradientDarken = gradientParent:CreateTexture(nil, "ARTWORK", nil, 1)
    overlay.gradientDarken:SetColorTexture(0, 0, 0, 0.5)
    overlay.gradientDarken:Hide()
    










    overlay.gradient = CreateFrame("StatusBar", nil, gradientParent)
    overlay.gradient:SetFrameLevel(gradientParent:GetFrameLevel() + 14)
    overlay.gradient:SetMinMaxValues(0, 1)
    overlay.gradient:SetValue(1)
    
    overlay.gradient:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    overlay.gradient:GetStatusBarTexture():SetBlendMode("ADD")














    overlay.gradient:Hide()
    

    overlay.gradientStyle = "FULL"
    

    overlay.gradientTop = gradientParent:CreateTexture(nil, "ARTWORK", nil, 2)
    overlay.gradientTop:SetTexture(EDGE_GRADIENT_TEXTURES.TOP)
    overlay.gradientTop:Hide()
    
    overlay.gradientBottom = gradientParent:CreateTexture(nil, "ARTWORK", nil, 2)
    overlay.gradientBottom:SetTexture(EDGE_GRADIENT_TEXTURES.BOTTOM)
    overlay.gradientBottom:Hide()
    
    overlay.gradientLeft = gradientParent:CreateTexture(nil, "ARTWORK", nil, 2)
    overlay.gradientLeft:SetTexture(EDGE_GRADIENT_TEXTURES.LEFT)
    overlay.gradientLeft:Hide()
    
    overlay.gradientRight = gradientParent:CreateTexture(nil, "ARTWORK", nil, 2)
    overlay.gradientRight:SetTexture(EDGE_GRADIENT_TEXTURES.RIGHT)
    overlay.gradientRight:Hide()
    





    




    local iconParent = iconHost or host
    if iconHost then
        local box = CreateFrame("Frame", nil, iconHost)
        box:SetAllPoints(iconHost)
        box:SetFrameLevel(iconHost:GetFrameLevel())
        overlay.iconPulseHost = box
        iconParent = box
    end
    local iconLevel = iconParent:GetFrameLevel() + 1
    

    local function CreateIconStatusBar(atlasName)
        local icon = CreateFrame("StatusBar", nil, iconParent)
        icon:SetFrameLevel(iconLevel)
        icon:SetMinMaxValues(0, 1)
        icon:SetValue(1)
        icon:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
        icon:GetStatusBarTexture():SetAtlas(atlasName)
        icon:Hide()
        return icon
    end
    

    local function CreateIconTexture(atlasName)
        local icon = CreateFrame("Frame", nil, iconParent)
        icon:SetFrameLevel(iconLevel)
        icon.texture = icon:CreateTexture(nil, "OVERLAY")
        icon.texture:SetAllPoints()
        icon.texture:SetAtlas(atlasName)
        icon:Hide()

        icon.GetStatusBarTexture = function(self) return self.texture end
        return icon
    end
    


    overlay.icons = {
        magic = CreateIconStatusBar("RaidFrame-Icon-DebuffMagic"),
        curse = CreateIconStatusBar("RaidFrame-Icon-DebuffCurse"),
        disease = CreateIconStatusBar("RaidFrame-Icon-DebuffDisease"),
        poison = CreateIconStatusBar("RaidFrame-Icon-DebuffPoison"),
        bleed = CreateIconTexture("RaidFrame-Icon-DebuffBleed"),
    }
    





    overlay.pulseAnim = AttachDispelPulse(overlay)
    if overlay.gradientPulseHost then
        overlay.gradientPulse = AttachDispelPulse(overlay.gradientPulseHost)
    end
    if overlay.iconPulseHost then
        overlay.iconPulse = AttachDispelPulse(overlay.iconPulseHost)
    end

    overlay:Hide()
    return overlay
end




local function CreateDispelOverlay(frame)
    if frame.dfDispelOverlay then
        return frame.dfDispelOverlay
    end
    local overlay = BuildDispelOverlayWidget(frame, frame.healthBar, frame.contentOverlay)
    frame.dfDispelOverlay = overlay
    return overlay
end
























local function SafeRectSize(region)
    if not region then return nil, nil end
    local okH, h = pcall(region.GetHeight, region)
    local okW, w = pcall(region.GetWidth, region)
    if not okH or not okW then return nil, nil end




    if issecretvalue(h) or issecretvalue(w) then
        return nil, nil
    end
    return h, w
end

local function LayoutStateChanged(overlay, db, frame)


    local gradientParent = overlay.dfGradientAnchorProxy or overlay.gradientAnchorTarget
        or (overlay.gradient and overlay.gradient:GetParent())
    local parentH, parentW = SafeRectSize(gradientParent)
    parentH = parentH or 40
    parentW = parentW or 80
    return overlay.dfL_borderSize              ~= db.dispelBorderSize
        or overlay.dfL_framePadding            ~= db.framePadding


        or (frame and (overlay.dfL_rectL ~= frame.dfHealthVisL or overlay.dfL_rectR ~= frame.dfHealthVisR
            or overlay.dfL_rectT ~= frame.dfHealthVisT or overlay.dfL_rectB ~= frame.dfHealthVisB))
        or overlay.dfL_borderInset             ~= db.dispelBorderInset
        or overlay.dfL_pixelPerfect            ~= db.pixelPerfect
        or overlay.dfL_iconSize                ~= db.dispelIconSize
        or overlay.dfL_iconAlpha               ~= db.dispelIconAlpha
        or overlay.dfL_iconPosition            ~= db.dispelIconPosition
        or overlay.dfL_iconOffsetX             ~= db.dispelIconOffsetX
        or overlay.dfL_iconOffsetY             ~= db.dispelIconOffsetY
        or overlay.dfL_showIcon                ~= db.dispelShowIcon
        or overlay.dfL_gradientStyle           ~= db.dispelGradientStyle
        or overlay.dfL_gradientSize            ~= db.dispelGradientSize
        or overlay.dfL_gradientOnCurrentHealth ~= db.dispelGradientOnCurrentHealth
        or overlay.dfL_healthOrientation       ~= db.healthOrientation



        or overlay.dfL_overlayFrameLevel       ~= db.dispelOverlayFrameLevel
        or overlay.dfL_parentH                 ~= parentH
        or overlay.dfL_parentW                 ~= parentW
end

local function CacheLayoutState(overlay, db, frame)
    local gradientParent = overlay.dfGradientAnchorProxy or overlay.gradientAnchorTarget
        or (overlay.gradient and overlay.gradient:GetParent())
    overlay.dfL_framePadding            = db.framePadding
    if frame then
        overlay.dfL_rectL, overlay.dfL_rectR = frame.dfHealthVisL, frame.dfHealthVisR
        overlay.dfL_rectT, overlay.dfL_rectB = frame.dfHealthVisT, frame.dfHealthVisB
    end
    overlay.dfL_borderSize              = db.dispelBorderSize
    overlay.dfL_borderInset             = db.dispelBorderInset
    overlay.dfL_pixelPerfect            = db.pixelPerfect
    overlay.dfL_iconSize                = db.dispelIconSize
    overlay.dfL_iconAlpha               = db.dispelIconAlpha
    overlay.dfL_iconPosition            = db.dispelIconPosition
    overlay.dfL_iconOffsetX             = db.dispelIconOffsetX
    overlay.dfL_iconOffsetY             = db.dispelIconOffsetY
    overlay.dfL_showIcon                = db.dispelShowIcon
    overlay.dfL_gradientStyle           = db.dispelGradientStyle
    overlay.dfL_gradientSize            = db.dispelGradientSize
    overlay.dfL_gradientOnCurrentHealth = db.dispelGradientOnCurrentHealth
    overlay.dfL_healthOrientation       = db.healthOrientation
    overlay.dfL_overlayFrameLevel       = db.dispelOverlayFrameLevel
    local parentH, parentW = SafeRectSize(gradientParent)
    overlay.dfL_parentH                 = parentH or 40
    overlay.dfL_parentW                 = parentW or 80
end















local RING_ART_BAND = 0.25
local function ApplyDispelRingGeometry(ring, anchorTo, db, rectW, rectH)
    if not ring then return end
    local thickness = db.dispelBorderSize or 2
    local inset = db.dispelBorderInset or 0
    if db.pixelPerfect then
        thickness = DF:PixelPerfect(thickness)
        inset = DF:PixelPerfect(inset)
    end

    ring:ClearAllPoints()
    ring:SetPoint("TOPLEFT", anchorTo, "TOPLEFT", -inset, inset)
    ring:SetPoint("BOTTOMRIGHT", anchorTo, "BOTTOMRIGHT", inset, -inset)
    local rw = (rectW or 80) + 2 * inset
    local rh = (rectH or 40) + 2 * inset
    local function cropFor(dim)
        local f = thickness / math.max(dim, 1)
        if f >= RING_ART_BAND then return 0 end
        return (RING_ART_BAND - f) / (1 - 2 * f)
    end
    local cx, cy = cropFor(rw), cropFor(rh)
    ring:SetTexCoord(cx, 1 - cx, cy, 1 - cy)
end

local function ApplyOverlayLayout(overlay, db, frame)
    if not overlay then return end



    if not LayoutStateChanged(overlay, db, frame) then return end

    ApplyDispelRingGeometry(overlay.borderRing, overlay, db,
        (frame and frame:GetWidth()) or overlay:GetWidth(),
        (frame and frame:GetHeight()) or overlay:GetHeight())


    local iconSize = db.dispelIconSize or 20
    local iconAlpha = db.dispelIconAlpha or 1.0
    local iconPosition = db.dispelIconPosition or "CENTER"
    local iconOffsetX = db.dispelIconOffsetX or 0
    local iconOffsetY = db.dispelIconOffsetY or 0
    local showIcon = db.dispelShowIcon ~= false


    if db.pixelPerfect then
        iconSize = DF:PixelPerfect(iconSize)
    end
    
    if overlay.icons and showIcon then

        local anchorPoint = iconPosition
        local relativePoint = iconPosition
        
        for _, icon in pairs(overlay.icons) do
            icon:ClearAllPoints()
            icon:SetPoint(anchorPoint, overlay, relativePoint, iconOffsetX, iconOffsetY)
            icon:SetSize(iconSize, iconSize)
            icon:SetAlpha(iconAlpha)
        end
    end
    










    local gradientStyle = db.dispelGradientStyle or "FULL"
    local gradientSize = db.dispelGradientSize or 0.3
    local gradientParent
    if frame then
        gradientParent = overlay.dfGradientAnchorProxy
        if not gradientParent then
            gradientParent = CreateFrame("Frame", nil, overlay)
            overlay.dfGradientAnchorProxy = gradientParent
        end
        local l, r, t, b = DF:GetHealthVisibleInsets(frame, db)
        gradientParent:ClearAllPoints()










        gradientParent:SetPoint("TOPLEFT", overlay, "TOPLEFT", l, -t)
        gradientParent:SetPoint("BOTTOMRIGHT", overlay, "BOTTOMRIGHT", -r, b)
    else
        gradientParent = overlay.gradientAnchorTarget or overlay.gradient:GetParent()
    end
    local parentHeight, parentWidth = SafeRectSize(gradientParent)
    parentHeight = parentHeight or 40
    parentWidth = parentWidth or 80
    
    overlay.gradient:ClearAllPoints()
    if overlay.gradientDarken then
        overlay.gradientDarken:ClearAllPoints()
    end
    

    if overlay.gradientTop then overlay.gradientTop:ClearAllPoints() end
    if overlay.gradientBottom then overlay.gradientBottom:ClearAllPoints() end
    if overlay.gradientLeft then overlay.gradientLeft:ClearAllPoints() end
    if overlay.gradientRight then overlay.gradientRight:ClearAllPoints() end
    

    overlay.gradientTracksHealth = false










    overlay.gradient:SetOrientation("HORIZONTAL")
    overlay.gradient:SetReverseFill(false)
    overlay.gradient:SetMinMaxValues(0, 1)
    overlay.gradient:SetValue(1)

    if gradientStyle == "EDGE" then

        local edgeSize = parentHeight * gradientSize
        local edgeWidth = parentWidth * gradientSize
        
        if overlay.gradientTop then
            overlay.gradientTop:SetPoint("TOPLEFT", gradientParent, "TOPLEFT", 0, 0)
            overlay.gradientTop:SetPoint("TOPRIGHT", gradientParent, "TOPRIGHT", 0, 0)
            overlay.gradientTop:SetHeight(edgeSize)
        end
        
        if overlay.gradientBottom then
            overlay.gradientBottom:SetPoint("BOTTOMLEFT", gradientParent, "BOTTOMLEFT", 0, 0)
            overlay.gradientBottom:SetPoint("BOTTOMRIGHT", gradientParent, "BOTTOMRIGHT", 0, 0)
            overlay.gradientBottom:SetHeight(edgeSize)
        end
        
        if overlay.gradientLeft then
            overlay.gradientLeft:SetPoint("TOPLEFT", gradientParent, "TOPLEFT", 0, 0)
            overlay.gradientLeft:SetPoint("BOTTOMLEFT", gradientParent, "BOTTOMLEFT", 0, 0)
            overlay.gradientLeft:SetWidth(edgeWidth)
        end
        
        if overlay.gradientRight then
            overlay.gradientRight:SetPoint("TOPRIGHT", gradientParent, "TOPRIGHT", 0, 0)
            overlay.gradientRight:SetPoint("BOTTOMRIGHT", gradientParent, "BOTTOMRIGHT", 0, 0)
            overlay.gradientRight:SetWidth(edgeWidth)
        end
        

        if overlay.gradientDarken then
            overlay.gradientDarken:Hide()
        end
    elseif gradientStyle == "TOP" then
        overlay.gradient:SetPoint("TOPLEFT", gradientParent, "TOPLEFT")
        overlay.gradient:SetPoint("TOPRIGHT", gradientParent, "TOPRIGHT")
        overlay.gradient:SetHeight(parentHeight * gradientSize)
        if overlay.gradientDarken then
            overlay.gradientDarken:SetPoint("TOPLEFT", gradientParent, "TOPLEFT")
            overlay.gradientDarken:SetPoint("TOPRIGHT", gradientParent, "TOPRIGHT")
            overlay.gradientDarken:SetHeight(parentHeight * gradientSize)
        end
    elseif gradientStyle == "BOTTOM" then
        overlay.gradient:SetPoint("BOTTOMLEFT", gradientParent, "BOTTOMLEFT")
        overlay.gradient:SetPoint("BOTTOMRIGHT", gradientParent, "BOTTOMRIGHT")
        overlay.gradient:SetHeight(parentHeight * gradientSize)
        if overlay.gradientDarken then
            overlay.gradientDarken:SetPoint("BOTTOMLEFT", gradientParent, "BOTTOMLEFT")
            overlay.gradientDarken:SetPoint("BOTTOMRIGHT", gradientParent, "BOTTOMRIGHT")
            overlay.gradientDarken:SetHeight(parentHeight * gradientSize)
        end
    elseif gradientStyle == "LEFT" then
        overlay.gradient:SetPoint("TOPLEFT", gradientParent, "TOPLEFT")
        overlay.gradient:SetPoint("BOTTOMLEFT", gradientParent, "BOTTOMLEFT")
        overlay.gradient:SetWidth(parentWidth * gradientSize)
        if overlay.gradientDarken then
            overlay.gradientDarken:SetPoint("TOPLEFT", gradientParent, "TOPLEFT")
            overlay.gradientDarken:SetPoint("BOTTOMLEFT", gradientParent, "BOTTOMLEFT")
            overlay.gradientDarken:SetWidth(parentWidth * gradientSize)
        end
    elseif gradientStyle == "RIGHT" then
        overlay.gradient:SetPoint("TOPRIGHT", gradientParent, "TOPRIGHT")
        overlay.gradient:SetPoint("BOTTOMRIGHT", gradientParent, "BOTTOMRIGHT")
        overlay.gradient:SetWidth(parentWidth * gradientSize)
        if overlay.gradientDarken then
            overlay.gradientDarken:SetPoint("TOPRIGHT", gradientParent, "TOPRIGHT")
            overlay.gradientDarken:SetPoint("BOTTOMRIGHT", gradientParent, "BOTTOMRIGHT")
            overlay.gradientDarken:SetWidth(parentWidth * gradientSize)
        end
    else

        local onCurrentHealth = gradientStyle == "FULL" and db.dispelGradientOnCurrentHealth ~= false










        if onCurrentHealth and frame then




















            local healthAnchor = frame.healthBar
            local anchored = false
            if healthAnchor then
                anchored = pcall(function()
                    overlay.gradient:SetAllPoints(healthAnchor)
                    if overlay.gradientDarken then
                        overlay.gradientDarken:SetAllPoints(healthAnchor)
                    end
                end)
            end
            if not anchored then
                overlay.gradient:SetAllPoints(gradientParent)
                if overlay.gradientDarken then
                    overlay.gradientDarken:SetAllPoints(gradientParent)
                end
            end
            

            local healthOrient = db.healthOrientation or "HORIZONTAL"
            if healthOrient == "HORIZONTAL" then
                overlay.gradient:SetOrientation("HORIZONTAL")
                overlay.gradient:SetReverseFill(false)
            elseif healthOrient == "HORIZONTAL_INV" then
                overlay.gradient:SetOrientation("HORIZONTAL")
                overlay.gradient:SetReverseFill(true)
            elseif healthOrient == "VERTICAL" then
                overlay.gradient:SetOrientation("VERTICAL")
                overlay.gradient:SetReverseFill(false)
            elseif healthOrient == "VERTICAL_INV" then
                overlay.gradient:SetOrientation("VERTICAL")
                overlay.gradient:SetReverseFill(true)
            end
            

            overlay.gradientTracksHealth = true
        else


            overlay.gradient:SetAllPoints(gradientParent)
            if overlay.gradientDarken then
                overlay.gradientDarken:SetAllPoints(gradientParent)
            end
            overlay.gradientTracksHealth = false
        end
    end
















    do
        local levelHost = frame or overlay:GetParent()
        local hostLvl = levelHost and levelHost:GetFrameLevel() or 0
        local gradientLvl = DF:ResolveDispelGradientLevel(hostLvl, db)
        pcall(overlay.SetFrameLevel, overlay, DF:ResolveDispelOverlayLevel(hostLvl, db))










        if overlay.gradientPulseHost then
            overlay.gradientPulseHost:SetFrameLevel(gradientLvl)
        end
        overlay.gradient:SetFrameLevel(gradientLvl)
        if overlay.borderRingHost then
            overlay.borderRingHost:SetFrameLevel(overlay:GetFrameLevel() + 1)
        end
    end


    CacheLayoutState(overlay, db, frame)
end






function DF:UpdateDispelGradientHealth(frame)
    if not frame then return end








    local legacy = frame.dfDispelOverlay
    if legacy and not (legacy.gradient and legacy.gradientTracksHealth and legacy:IsShown()) then
        legacy = nil
    end
    if not legacy then return end

    local unit = frame.unit
    if not unit or not UnitExists(unit) then return end


    local db = DF.GetFrameDB and DF:GetFrameDB(frame)
    local smoothEnabled = db and db.smoothBars



    local maxHealth = UnitHealthMax(unit)
    local currentHealth = UnitHealth(unit, true)



    if legacy then
        legacy.gradient:SetMinMaxValues(0, maxHealth)
        DF.SetBarValueSmoothed(legacy.gradient, currentHealth, smoothEnabled)
    end









end




















function DF:ResolveDispelGradientAlpha(db)
    if not db then return 1.0 end








    return math.min(db.dispelGradientAlpha or 1, 1.0)
end

local function ResolveGradientAlpha(db)
    return DF:ResolveDispelGradientAlpha(db)
end

























local function DarkenAllDims(btn)
    if not btn then return end
    local w = btn.dfDispelWidget
    if w and w.nativeGradientDim then pcall(w.nativeGradientDim.SetAlpha, w.nativeGradientDim, 0) end
    if type(btn.dfDispelEdgeDim) == "table" then
        for _, dim in pairs(btn.dfDispelEdgeDim) do
            if dim then pcall(dim.SetAlpha, dim, 0) end
        end
    end
    if btn.dfDispelRingDim then pcall(btn.dfDispelRingDim.SetAlpha, btn.dfDispelRingDim, 0) end
    if btn.dfDispelBadgeDim then pcall(btn.dfDispelBadgeDim.SetAlpha, btn.dfDispelBadgeDim, 0) end
end

local function DispelCarriersBound(btn)
    local res = btn and btn._dfDispelBindRes
    return type(res) == "string" and res:match("^ok x%d+$") ~= nil
end

function DF:ApplyDispelOverlayAppearance(frame)
    if not frame or not frame.dfDispelOverlay then return end
    
    local overlay = frame.dfDispelOverlay
    if not overlay:IsShown() then return end
    
    local db = DF:GetFrameDB(frame)
    if not db then return end
    
    local gradientStyle = db.dispelGradientStyle or "FULL"
    


    if gradientStyle ~= "EDGE" then return end
    if not db.dispelShowGradient then return end
    

    local inRange = frame.dfInRange
    if not (issecretvalue and issecretvalue(inRange)) and inRange == nil then inRange = true end
    local oorAlpha = db.oorDispelOverlayAlpha or 0.2
    

    local dispelType = overlay.currentDispelType
    if not dispelType then return end
    


    local key = dispelType == "Enrage" and "Bleed" or dispelType
    local pal = (DF.db and type(DF.db.dispelColors) == "table" and DF.db.dispelColors)
        or (DF.GetGameDispelPalette and DF:GetGameDispelPalette()) or DF.DispelDefaultColors
    local c = pal[key]
    if not c or not c.r then return end

    local r, g, b = c.r, c.g, c.b

    local gradientAlpha = ResolveGradientAlpha(db)
    local blendMode = db.dispelGradientBlendMode or "ADD"
    local ri, gi, bi = r, g, b
    

    local finalAlpha = gradientAlpha
    if db.oorEnabled and not inRange then
        finalAlpha = gradientAlpha * oorAlpha
    end
    

    if overlay.gradientTop then
        overlay.gradientTop:SetTexture(EDGE_GRADIENT_TEXTURES.TOP)
        overlay.gradientTop:SetVertexColor(ri, gi, bi, finalAlpha)
        overlay.gradientTop:SetBlendMode(blendMode)
    end
    
    if overlay.gradientBottom then
        overlay.gradientBottom:SetTexture(EDGE_GRADIENT_TEXTURES.BOTTOM)
        overlay.gradientBottom:SetVertexColor(ri, gi, bi, finalAlpha)
        overlay.gradientBottom:SetBlendMode(blendMode)
    end
    
    if overlay.gradientLeft then
        overlay.gradientLeft:SetTexture(EDGE_GRADIENT_TEXTURES.LEFT)
        overlay.gradientLeft:SetVertexColor(ri, gi, bi, finalAlpha)
        overlay.gradientLeft:SetBlendMode(blendMode)
    end
    
    if overlay.gradientRight then
        overlay.gradientRight:SetTexture(EDGE_GRADIENT_TEXTURES.RIGHT)
        overlay.gradientRight:SetVertexColor(ri, gi, bi, finalAlpha)
        overlay.gradientRight:SetBlendMode(blendMode)
    end
end








local GRADIENT_TEXTURES = {
    LEFT = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_H",
    RIGHT = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_H_Rev",
    TOP = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_V",
    BOTTOM = "Interface\\AddOns\\DandersFrames\\Media\\DF_Gradient_V_Rev",
    FULL = "Interface\\Buttons\\WHITE8x8",
}















local function StyleOverlayRegions(overlay, r, g, b, db, dispelType, oorAlphaMultiplier, frame)
    if not overlay then return end


    overlay.currentDispelType = dispelType
    

    oorAlphaMultiplier = oorAlphaMultiplier or 1.0
    
    local borderAlpha = (db.dispelBorderAlpha or 0.8) * oorAlphaMultiplier

    local gradientAlpha = ResolveGradientAlpha(db) * oorAlphaMultiplier
    local showBorder = db.dispelShowBorder ~= false
    local showGradient = db.dispelShowGradient ~= false
    local showIcon = db.dispelShowIcon ~= false
    
    ApplyOverlayLayout(overlay, db, frame)
    


    if overlay.borderRingHost then
        if showBorder then
            overlay.borderRing:SetVertexColor(r, g, b, borderAlpha)
            overlay.borderRingHost:Show()
        else
            overlay.borderRingHost:Hide()
        end
    end
    
    if showGradient then
        local gradientStyle = db.dispelGradientStyle or "FULL"
        local blendMode = db.dispelGradientBlendMode or "ADD"
        local darkenEnabled = db.dispelGradientDarkenEnabled
        local darkenAlpha = db.dispelGradientDarkenAlpha or 0.5
        
        if gradientStyle == "EDGE" then


            overlay.gradient:Hide()
            if overlay.gradientDarken then
                overlay.gradientDarken:Hide()
            end
            
            

            if overlay.gradientTop then
                overlay.gradientTop:SetTexture(EDGE_GRADIENT_TEXTURES.TOP)
                overlay.gradientTop:SetVertexColor(r, g, b, gradientAlpha)
                overlay.gradientTop:SetBlendMode(blendMode)
                overlay.gradientTop:Show()
            end
            
            if overlay.gradientBottom then
                overlay.gradientBottom:SetTexture(EDGE_GRADIENT_TEXTURES.BOTTOM)
                overlay.gradientBottom:SetVertexColor(r, g, b, gradientAlpha)
                overlay.gradientBottom:SetBlendMode(blendMode)
                overlay.gradientBottom:Show()
            end
            
            if overlay.gradientLeft then
                overlay.gradientLeft:SetTexture(EDGE_GRADIENT_TEXTURES.LEFT)
                overlay.gradientLeft:SetVertexColor(r, g, b, gradientAlpha)
                overlay.gradientLeft:SetBlendMode(blendMode)
                overlay.gradientLeft:Show()
            end
            
            if overlay.gradientRight then
                overlay.gradientRight:SetTexture(EDGE_GRADIENT_TEXTURES.RIGHT)
                overlay.gradientRight:SetVertexColor(r, g, b, gradientAlpha)
                overlay.gradientRight:SetBlendMode(blendMode)
                overlay.gradientRight:Show()
            end
        else


            if overlay.gradientTop then overlay.gradientTop:Hide() end
            if overlay.gradientBottom then overlay.gradientBottom:Hide() end
            if overlay.gradientLeft then overlay.gradientLeft:Hide() end
            if overlay.gradientRight then overlay.gradientRight:Hide() end
            

            if overlay.gradientDarken then
                if darkenEnabled then
                    overlay.gradientDarken:SetColorTexture(0, 0, 0, darkenAlpha * oorAlphaMultiplier)
                    overlay.gradientDarken:Show()
                else
                    overlay.gradientDarken:Hide()
                end
            end
            

            local texturePath = GRADIENT_TEXTURES[gradientStyle] or GRADIENT_TEXTURES.FULL
            overlay.gradient:SetStatusBarTexture(texturePath)
            
            local tex = overlay.gradient:GetStatusBarTexture()
            tex:SetVertexColor(r, g, b, gradientAlpha)
            tex:SetBlendMode(blendMode)
            overlay.gradient:Show()
        end
    else
        overlay.gradient:Hide()
        if overlay.gradientDarken then
            overlay.gradientDarken:Hide()
        end

        if overlay.gradientTop then overlay.gradientTop:Hide() end
        if overlay.gradientBottom then overlay.gradientBottom:Hide() end
        if overlay.gradientLeft then overlay.gradientLeft:Hide() end
        if overlay.gradientRight then overlay.gradientRight:Hide() end
    end
    

    if showIcon and overlay.icons and dispelType then
        local iconAlpha = (db.dispelIconAlpha or 1.0) * oorAlphaMultiplier
        

        for _, icon in pairs(overlay.icons) do
            icon:Hide()
        end
        

        local iconKey = string.lower(dispelType)
        if iconKey == "enrage" then iconKey = "bleed" end
        
        if overlay.icons[iconKey] then
            local tex = overlay.icons[iconKey]:GetStatusBarTexture()

            if iconKey == "bleed" then
                tex:SetVertexColor(r, g, b, 1)
            else
                tex:SetVertexColor(1, 1, 1, 1)
            end
            overlay.icons[iconKey]:SetAlpha(iconAlpha)
            overlay.icons[iconKey]:Show()
        end
    elseif overlay.icons then
        for _, icon in pairs(overlay.icons) do
            icon:Hide()
        end
    end



    SetLegacyOverlayPulse(overlay, db.dispelAnimate)
end




local function ShowOverlayWithRGB(overlay, r, g, b, db, dispelType, oorAlphaMultiplier, frame, testData)
    if not overlay then return end

    StyleOverlayRegions(overlay, r, g, b, db, dispelType, oorAlphaMultiplier, frame)

    overlay:Show()
    

    if overlay.gradientTracksHealth and frame then

        local testHealth = (testData and testData.healthPercent) or 0.75
        overlay.gradient:SetMinMaxValues(0, 1)
        overlay.gradient:SetValue(testHealth)
    end

end





local function HideOverlay(overlay)
    if not overlay then return end
    







    SetLegacyOverlayPulse(overlay, false)

    if overlay.borderRingHost then overlay.borderRingHost:Hide() end
    

    overlay.gradient:Hide()
    if overlay.gradientDarken then
        overlay.gradientDarken:Hide()
    end
    

    if overlay.gradientTop then overlay.gradientTop:Hide() end
    if overlay.gradientBottom then overlay.gradientBottom:Hide() end
    if overlay.gradientLeft then overlay.gradientLeft:Hide() end
    if overlay.gradientRight then overlay.gradientRight:Hide() end
    

    if overlay.icons then
        for _, icon in pairs(overlay.icons) do
            icon:Hide()
        end
    end
    

    overlay:Hide()
end












local function HideDispelAndInvalidate(frame)
    if frame.dfDispelOverlay then
        HideOverlay(frame.dfDispelOverlay)
    end
    frame.dfLastDispelAuraID = nil
end




















local warnedTintBind = false




local warnedSlotReinit = false
local warnedSlotStyle = false



local warnedSlotInit = false






local playerIsDwarf
local function RacialGapPossible()
    if playerIsDwarf == nil then
        local _, race = UnitRace("player")
        if race == nil then return false end
        playerIsDwarf = race == "Dwarf"
    end
    return playerIsDwarf
end




local OVERLAY_HIDE_KEYS = {
    Magic = "dispelOverlayHideMagic", Curse = "dispelOverlayHideCurse", Poison = "dispelOverlayHidePoison",
    Disease = "dispelOverlayHideDisease", Bleed = "dispelOverlayHideBleed",
}
local function overlayHiddenTypes(db)
    local hidden
    for t, key in pairs(OVERLAY_HIDE_KEYS) do
        if db[key] then
            hidden = hidden or {}
            hidden[t] = true
        end
    end
    return hidden
end






local function applyOverlayHides(slots, hidden)
    if not hidden then return slots end
    local kept = {}
    for _, s in ipairs(slots) do
        local cf = {}
        for k, v in pairs(s.candidateFilters or {}) do cf[k] = v end
        if cf.includeDispelTypes then
            local inc = {}
            for t in pairs(cf.includeDispelTypes) do
                if not hidden[t] then inc[t] = true end
            end
            if next(inc) then
                cf.includeDispelTypes = inc
                s.candidateFilters = cf
                kept[#kept + 1] = s
            end
        else
            local ex = {}
            for t in pairs(cf.excludeDispelTypes or {}) do ex[t] = true end
            for t in pairs(hidden) do ex[t] = true end
            cf.excludeDispelTypes = ex
            s.candidateFilters = cf
            kept[#kept + 1] = s
        end
    end




    if #kept == 0 then
        local main = slots[1]
        main.candidateFilters = { maxDuration = 0 }
        kept[1] = main
    end
    kept.mode = slots.mode
    return kept
end

local function dispelSlotPlan(db, selfOnly)
    local byMe = (db.dispelOverlayDispelType or 2) == 1
















    local allToken = not byMe and AuraUtil and AuraUtil.AuraFilters
        and AuraUtil.AuraFilters.Dispellable or nil
    local dispelTypes = DF.DispelTypeMap
    if not byMe and not allToken and type(dispelTypes) ~= "table" then





        if DF.DebugError then
            DF:DebugError("DISPEL", "DF.DispelTypeMap missing - 'All Dispellable' degraded to 'Dispellable By Me'")
        end
        byMe = true
    end

    local baseFilter, baseCF
    if byMe then

















        baseFilter = "HARMFUL|RAID"









        local exclude = DF.GetDispelTypesToExclude and DF:GetDispelTypesToExclude()
        if exclude then
            baseCF = { excludeDispelTypes = exclude }
        end
    elseif allToken then
        baseFilter = "HARMFUL|" .. allToken
    else
        baseFilter = "HARMFUL"
        baseCF = { includeDispelTypes = dispelTypes }
    end









    local gradientOn = db.dispelShowGradient ~= false
    local gradientStyle = db.dispelGradientStyle or "FULL"
    local roles = {






        gradient = (gradientStyle ~= "EDGE") and gradientStyle or nil,
        border   = db.dispelShowBorder ~= false or nil,




        edges    = (gradientOn and gradientStyle == "EDGE")
                   and { "TOP", "BOTTOM", "LEFT", "RIGHT" } or nil,

    }
    local slots = {}



    slots.mode = byMe and "byme" or "alltypes"
    slots[#slots + 1] = { key = "main", filter = baseFilter, candidateFilters = baseCF, roles = roles }









    if byMe and DF.GetEngineDispelFlagGaps then


        local gap = DF:GetEngineDispelFlagGaps(selfOnly)
        if gap then






            slots[#slots + 1] = { key = "gap", filter = "HARMFUL|!RAID",
                                  candidateFilters = { includeDispelTypes = gap }, roles = roles }
        end
    end
    return applyOverlayHides(slots, overlayHiddenTypes(db))
end




local function dispelFactoryPlanAndSig(db, selfOnly)
    local slots = dispelSlotPlan(db, selfOnly)
    if not slots then return nil end
















    local st = {}




    local tu = { slots.mode or "byme" }
    for i = 1, #slots do
        st[#st + 1] = slots[i].key
        tu[#tu + 1] = slots[i].key .. "=" .. slots[i].filter






















        local scf = slots[i].candidateFilters
        local edt = scf and scf.excludeDispelTypes
        if edt then
            local types = {}
            for k in pairs(edt) do types[#types + 1] = tostring(k) end
            table.sort(types)
            tu[#tu + 1] = slots[i].key .. ":edt=" .. table.concat(types, ",")
        end
        local idt = scf and scf.includeDispelTypes
        if idt then


            local types = {}
            for k in pairs(idt) do types[#types + 1] = tostring(k) end
            table.sort(types)
            tu[#tu + 1] = slots[i].key .. ":idt=" .. table.concat(types, ",")
        end

        if scf and scf.maxDuration then tu[#tu + 1] = slots[i].key .. ":md=" .. tostring(scf.maxDuration) end




        local r = slots[i].roles
        if r then
            st[#st + 1] = "r:g=" .. tostring(r.gradient)
                .. ",b=" .. tostring(r.border and true or false)
                .. ",e=" .. (r.edges and table.concat(r.edges, "/") or "none")
        end
    end















    st[#st + 1] = "gs=" .. tostring(db.dispelGradientStyle or "FULL")
    st[#st + 1] = "gh=" .. tostring(db.dispelGradientOnCurrentHealth ~= false)
    return table.concat(st, ";"), slots, table.concat(tu, ";")
end






local function EnsureSlotWidget(btn, frame)
    local w = btn.dfDispelWidget
    if not w then
        w = BuildDispelOverlayWidget(btn)
        btn.dfDispelWidget = w
        w:Show()
        local base = frame:GetFrameLevel()
        local hbLvl = (frame.healthBar and frame.healthBar:GetFrameLevel()) or (base + 3)













        local dispelDB = DF:GetFrameDB(frame)
        w:SetFrameLevel(DF:ResolveDispelOverlayLevel(base, dispelDB))







        w.gradient:SetFrameLevel(DF:ResolveDispelGradientLevel(base, dispelDB))
        if w.borderRingHost then w.borderRingHost:SetFrameLevel(base + 7) end
        local iconLevel = ((frame.contentOverlay and frame.contentOverlay:GetFrameLevel())
            or (base + 25)) + 1
        for _, icon in pairs(w.icons) do icon:SetFrameLevel(iconLevel) end
    end





    w.gradientAnchorTarget = frame.healthBar or w.gradientAnchorTarget
    return w
end







































function DF:RevealDispelCarriers(btn, db)
    if not btn or not db then return end
    local w = btn.dfDispelWidget
    if w and w.nativeGradientDim then
        w.nativeGradientDim:SetAlpha(db.dispelShowGradient ~= false and ResolveGradientAlpha(db) or 0)
    end
    if type(btn.dfDispelEdgeDim) == "table" then
        local a = ResolveGradientAlpha(db)
        for _, dim in pairs(btn.dfDispelEdgeDim) do
            if dim then dim:SetAlpha(a) end
        end
    end
    if btn.dfDispelRingDim then btn.dfDispelRingDim:SetAlpha(db.dispelBorderAlpha or 0.8) end
    if btn.dfDispelBadgeDim then btn.dfDispelBadgeDim:SetAlpha(db.dispelIconAlpha or 1) end
end

local function BindDispelCarriers(btn, carriers, db, key)









    if btn then
        btn._dfDispelBindRes = (carriers and carriers[1]) and "pending" or "no carriers built"
    end
    if not (btn and carriers and carriers[1]) then return end
    btn._dfDispelCarriers = carriers











    local tintOpts = {
        style = DispelBorderStyle(),
        customDispelColorMap = DispelBorderMapFor(),


















        customDispelColorCurve = DF.GetDispelColorCurve and DF:GetDispelColorCurve() or nil,
        showWhenHarmful = true,
        showWhenHelpful = false,
        showIcon = false,
    }



    local nBound = 0
    local ok, err = pcall(function()
        btn:ClearDispelTypeTextures()
        for i = 1, #carriers do
            local c = carriers[i]
            btn:AddDispelTypeTexture(c.tex, c.opts or tintOpts)
            nBound = i
        end
    end)


    ok = ok and nBound == #carriers
    DF._dispelBindErr = DF._dispelBindErr or {}
    DF._dispelBindErr[key or "?"] = ok and ("ok x" .. nBound)
        or (err and tostring(err) or ("partial bind " .. nBound .. "/" .. #carriers))
    btn._dfDispelBindRes = DF._dispelBindErr[key or "?"]
    if ok then
        btn._dfDispelCurveGen = DF.dispelCurveGen





        if DF.RevealDispelCarriers then DF:RevealDispelCarriers(btn, db) end
    else










        DarkenAllDims(btn)
        if not warnedTintBind then
            warnedTintBind = true
            if DF.DebugActive and DF:DebugActive("DISPEL") then DF:DebugWarn("DISPEL", "dispel bind %s failed: %s", tostring(key), tostring(err)) end
        end
    end
end
















local function DispelSlotSecureInit(btn, slotInfo, db, frame)
    if not (btn and btn.CreateTexture and btn.AddDispelTypeTexture) then return end
    local key = slotInfo.key
    local roles = slotInfo.roles
    if not roles then return end





    btn._dfDispelRoles = roles
    local hbLvl = (frame.healthBar and frame.healthBar:GetFrameLevel())
        or (frame:GetFrameLevel() + 3)









    local edgeLvl = DF:ResolveDispelGradientLevel(frame:GetFrameLevel(), DF:GetFrameDB(frame))
    local w = EnsureSlotWidget(btn, frame)
    local carriers = {}





    if roles.gradient then
        local style = roles.gradient
































        if not w.nativeGradientDim then
            w.nativeGradientDim = CreateFrame("Frame", nil, w)
            w.nativeGradientDim:SetAllPoints(btn)
            w.nativeGradientDim:SetFrameLevel(w:GetFrameLevel())
        end
        if not w.nativeGradient then
            w.nativeGradient = w.nativeGradientDim:CreateTexture(nil, "ARTWORK", nil, 2)
        end
        w.nativeGradient:SetTexture(GRADIENT_TEXTURES[style] or GRADIENT_TEXTURES.FULL)









        local hfBirth = style == "FULL" and db.dispelGradientOnCurrentHealth ~= false
            and frame.healthBar and frame.healthBar.GetStatusBarTexture
            and frame.healthBar:GetStatusBarTexture()
        if hfBirth then
            w.nativeGradient:SetAllPoints(hfBirth)
        else
            w.nativeGradient:SetAllPoints(btn)
        end
        w.nativeGradient:SetBlendMode(db.dispelGradientBlendMode or "ADD")












        w.nativeGradientDim:SetAlpha(0)
        carriers[#carriers + 1] = { tex = w.nativeGradient }



        btn._dfDispelGradientCarrier = carriers[#carriers].tex
    end



    if roles.edges then
        btn.dfDispelEdgeTex = btn.dfDispelEdgeTex or {}
        btn.dfDispelEdgeHolder = btn.dfDispelEdgeHolder or {}
        for _, edge in ipairs(roles.edges) do
            local holder = CreateFrame("Frame", nil, btn)
            holder:SetAllPoints(btn)
            holder:SetFrameLevel(edgeLvl)





            local dim = CreateFrame("Frame", nil, holder)
            dim:SetAllPoints(btn)
            dim:SetFrameLevel(edgeLvl)
            dim:SetAlpha(0)
            local tex = dim:CreateTexture(nil, "ARTWORK", nil, 2)
            tex:SetTexture(EDGE_GRADIENT_TEXTURES[edge])
            tex:SetAllPoints(btn)
            tex:SetBlendMode(db.dispelGradientBlendMode or "ADD")
            btn.dfDispelEdgeDim = btn.dfDispelEdgeDim or {}
            btn.dfDispelEdgeDim[edge] = dim
            btn.dfDispelEdgeHolder[edge] = holder
            btn.dfDispelEdgeTex[edge] = tex
            carriers[#carriers + 1] = { tex = tex }
        end
    end


    if roles.border then
        local holder = CreateFrame("Frame", nil, btn)
        holder:SetAllPoints(btn)
        holder:SetFrameLevel(hbLvl + 15)

        local ringDim = CreateFrame("Frame", nil, holder)
        ringDim:SetAllPoints(btn)
        ringDim:SetFrameLevel(hbLvl + 15)
        ringDim:SetAlpha(0)
        local ring = ringDim:CreateTexture(nil, "ARTWORK")
        ring:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\DF_SquareBorder")
        ring:SetAllPoints(btn)
        btn.dfDispelRingDim = ringDim
        btn.dfDispelRing = ring
        btn.dfDispelRingHolder = holder
        carriers[#carriers + 1] = { tex = ring }
    end


    BindDispelCarriers(btn, carriers, db, key)
















    if DF.DebugActive and DF:DebugActive("DISPEL") then
        local want = {}
        if roles.gradient then want[#want + 1] = "gradient=" .. tostring(roles.gradient) end
        if roles.border then want[#want + 1] = "border" end
        if roles.edges then want[#want + 1] = "edges" end
        DF:Debug("DISPEL", "slot %s unit=%s declares=[%s] carriers=%d result=%s",
            tostring(key), tostring(frame and frame.unit),
            table.concat(want, " "), #carriers, tostring(btn._dfDispelBindRes))
    end
end

local function StyleGameMainSlot(btn, frame, db)
    local w = EnsureSlotWidget(btn, frame)


    ApplyOverlayLayout(w, db, frame)
    if w.borderRingHost then w.borderRingHost:Hide() end
    if w.gradientTop then w.gradientTop:Hide() end
    if w.gradientBottom then w.gradientBottom:Hide() end
    if w.gradientLeft then w.gradientLeft:Hide() end
    if w.gradientRight then w.gradientRight:Hide() end
    for _, icon in pairs(w.icons) do icon:Hide() end

    local style = db.dispelGradientStyle or "FULL"
    local showGradient = db.dispelShowGradient ~= false





    if style == "EDGE" then


        w.gradient:Hide()
        if w.nativeGradient then w.nativeGradient:Hide() end
    else
        local carrier = btn._dfDispelGradientCarrier
        if carrier then


            w.gradient:Hide()
            carrier:ClearAllPoints()
            carrier:SetTexture(GRADIENT_TEXTURES[style] or GRADIENT_TEXTURES.FULL)
            carrier:SetTexCoord(0, 1, 0, 1)
            local healthFill = w.gradientTracksHealth and frame and frame.healthBar
                and frame.healthBar.GetStatusBarTexture and frame.healthBar:GetStatusBarTexture()
            if healthFill then





                carrier:SetAllPoints(healthFill)
            else

                carrier:SetAllPoints(w.gradient)
            end
            carrier:SetBlendMode(db.dispelGradientBlendMode or "ADD")




            if w.nativeGradientDim then


                w.nativeGradientDim:SetAlpha(
                    (showGradient and DispelCarriersBound(btn)) and ResolveGradientAlpha(db) or 0)
            end




            pcall(carrier.SetAlpha, carrier, 1)
        end
    end



    if w.gradientDarken then
        if showGradient and db.dispelGradientDarkenEnabled and style ~= "EDGE" then
            w.gradientDarken:SetColorTexture(0, 0, 0, db.dispelGradientDarkenAlpha or 0.5)
            w.gradientDarken:Show()
        else
            w.gradientDarken:Hide()
        end
    end




    if db.dispelAnimate then
        if not w.pulseAnim:IsPlaying() then w.pulseAnim:Play() end
    else
        if w.pulseAnim:IsPlaying() then w.pulseAnim:Stop() end
        w:SetAlpha(1)
    end
end
















local function DispelIconRowSecureInit(btn, db)
    if not (btn and btn.CreateTexture and btn.AddDispelTypeTexture) then return end
    local holder = CreateFrame("Frame", nil, btn)
    holder:SetAllPoints(btn)
    local badgeDim = CreateFrame("Frame", nil, holder)
    badgeDim:SetAllPoints(btn)
    badgeDim:SetAlpha(0)
    local badge = badgeDim:CreateTexture(nil, "OVERLAY")
    badge:SetAllPoints(btn)
    btn.dfDispelBadgeDim = badgeDim
    btn.dfDispelBadge = badge
    btn.dfDispelBadgeHolder = holder
    BindDispelCarriers(btn, { { tex = badge, opts = BadgeCarrierOptions() } }, db, "icons")
end



local function StyleDispelIconRowButton(btn, db)
    local badge = btn.dfDispelBadge
    if not badge then return end
    if btn.dfDispelBadgeDim then
        btn.dfDispelBadgeDim:SetAlpha(DispelCarriersBound(btn) and (db.dispelIconAlpha or 1) or 0)
    end
    pcall(badge.SetAlpha, badge, 1)
    ApplySlotPulse(btn.dfDispelBadgeHolder, db.dispelAnimate)
end







local function StyleGameBorderSlot(btn, frame, db)


    local ring = btn.dfDispelRing
    if not ring then return end




    ApplyDispelRingGeometry(ring, btn, db, frame:GetWidth(), frame:GetHeight())


    if btn.dfDispelRingDim then
        btn.dfDispelRingDim:SetAlpha(DispelCarriersBound(btn) and (db.dispelBorderAlpha or 0.8) or 0)
    end
    pcall(ring.SetAlpha, ring, 1)
    ring:SetBlendMode("BLEND")









    local ringHostLvl = (frame.healthBar and frame.healthBar:GetFrameLevel())
        or (frame:GetFrameLevel() + 3)
    local ringLvl = DF:ResolveDispelOverlayLevel(ringHostLvl, db) + 1
    if btn.dfDispelRingHolder then btn.dfDispelRingHolder:SetFrameLevel(ringLvl) end
    if btn.dfDispelRingDim then btn.dfDispelRingDim:SetFrameLevel(ringLvl) end
    ApplySlotPulse(btn.dfDispelRingHolder, db.dispelAnimate)
end






local function StyleGameEdgeSlot(btn, frame, db, edge)


    local tex = btn.dfDispelEdgeTex and btn.dfDispelEdgeTex[edge]
    if not tex then return end
    tex:SetTexture(EDGE_GRADIENT_TEXTURES[edge])
    local l, r, t, b = DF:GetHealthVisibleInsets(frame, db)
    local gradientSize = db.dispelGradientSize or 0.3
    local innerW = math.max((frame:GetWidth() or 80) - l - r, 1)
    local innerH = math.max((frame:GetHeight() or 40) - t - b, 1)
    local dH = innerH * gradientSize
    local dW = innerW * gradientSize






    tex:ClearAllPoints()
    if edge == "TOP" then
        tex:SetPoint("TOPLEFT", btn, "TOPLEFT", l, -t)
        tex:SetPoint("BOTTOMRIGHT", btn, "TOPRIGHT", -r, -(t + dH))
    elseif edge == "BOTTOM" then
        tex:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", l, b + dH)
        tex:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -r, b)
    elseif edge == "LEFT" then
        tex:SetPoint("TOPLEFT", btn, "TOPLEFT", l, -t)
        tex:SetPoint("BOTTOMRIGHT", btn, "BOTTOMLEFT", l + dW, b)
    else
        tex:SetPoint("TOPLEFT", btn, "TOPRIGHT", -(r + dW), -t)
        tex:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -r, b)
    end
    tex:SetBlendMode(db.dispelGradientBlendMode or "ADD")



    local dim = btn.dfDispelEdgeDim and btn.dfDispelEdgeDim[edge]
    if dim then dim:SetAlpha(DispelCarriersBound(btn) and ResolveGradientAlpha(db) or 0) end
    pcall(tex.SetAlpha, tex, 1)




    local lvl = DF:ResolveDispelGradientLevel(frame:GetFrameLevel(), db)
    local holder = btn.dfDispelEdgeHolder and btn.dfDispelEdgeHolder[edge]
    if holder then holder:SetFrameLevel(lvl) end
    if dim then dim:SetFrameLevel(lvl) end
    ApplySlotPulse(holder, db.dispelAnimate)
end



local function StyleOneSlot(btn, frame, db, info)








    if btn._dfDispelCarriers and btn._dfDispelCurveGen ~= DF.dispelCurveGen then
        BindDispelCarriers(btn, btn._dfDispelCarriers, db, info.key)
    end
    do






        StyleGameMainSlot(btn, frame, db)
        local r = info.roles
        if r and r.edges then
            for _, edge in ipairs(r.edges) do StyleGameEdgeSlot(btn, frame, db, edge) end
        end
        if r and r.border then StyleGameBorderSlot(btn, frame, db) end
    end
end

















local function ProbeSlotArt(w)
    return w:GetFrameLevel() and w.borderRingHost:GetFrameLevel()
end




local function ResetSlotArt(btn)
    DarkenAllDims(btn)
    btn.dfDispelWidget = nil
    btn._dfDispelCarriers = nil



    btn._dfDispelRoles = nil
    btn._dfDispelBindRes = nil
    btn._dfDispelCurveGen = nil
    btn._dfDispelGradientCarrier = nil
    btn.dfDispelEdgeTex = nil
    btn.dfDispelEdgeHolder = nil



    btn.dfDispelEdgeDim = nil
    btn.dfDispelRing = nil
    btn.dfDispelRingHolder = nil
    btn.dfDispelRingDim = nil
    btn.dfDispelBadge = nil
    btn.dfDispelBadgeHolder = nil
    btn.dfDispelBadgeDim = nil
end



local function StyleDispelSlots(frame, db, h, slots)
    local buttons = h.GetOverlaySlots and h:GetOverlaySlots()
    if not buttons or not next(buttons) then return false end
    local styled = false
    for i = 1, #slots do
        local info = slots[i]
        local btn = buttons[info.key]






        local artOK = true



































        local bindRes = btn and btn._dfDispelBindRes
        local bound = type(bindRes) == "string" and bindRes:match("^ok x%d+$") ~= nil
        local incomplete = btn and info.roles and next(info.roles) ~= nil
            and (btn._dfDispelCarriers == nil or not bound)
        local unreachable = btn and btn.dfDispelWidget
            and not pcall(ProbeSlotArt, btn.dfDispelWidget)
        if btn and (unreachable or incomplete) then
            if btn._dfDispelArtStale then
                artOK = false
                if not frame.dfDispelArtForbiddenLogged then
                    frame.dfDispelArtForbiddenLogged = true



                    if DF:DebugActive("AURACONTAINER") then
                        DF:DebugWarn("AURACONTAINER",
                            "StyleDispelSlots: slot %s still %s after a rebuild, "
                            .. "skipping the dispel overlay on %s", tostring(info.key),
                            unreachable and "forbidden" or "missing its carriers",
                            tostring(frame.unit))
                    end
                end
            else





                if DF:DebugActive("DISPEL") then
                    DF:Debug("DISPEL", "slot %s on %s found %s - rebuilding",
                        tostring(info.key), tostring(frame.unit),
                        unreachable and "forbidden" or "without carriers")
                end
                btn._dfDispelArtStale = true
                ResetSlotArt(btn)








                if info.roles then
                    local okInit, errInit = pcall(DispelSlotSecureInit, btn, info, db, frame)
                    if not okInit and not warnedSlotReinit then
                        warnedSlotReinit = true
                        if DF.DebugWarn then
                            if DF:DebugActive("DISPEL") then
                                DF:DebugWarn("DISPEL", "slot re-init %s failed: %s",
                                    tostring(info.key), tostring(errInit))
                            end
                        end
                    end
                end
            end
        elseif btn then
            btn._dfDispelArtStale = nil
        end
        if btn and artOK then







            styled = true






            local ok, err = pcall(StyleOneSlot, btn, frame, db, info)
            if not ok then
                btn._dfDispelStyleErr = tostring(err)
                if not warnedSlotStyle then
                    warnedSlotStyle = true
                    if DF.DebugWarn then
                        if DF:DebugActive("DISPEL") then
                            DF:DebugWarn("DISPEL", "slot style %s failed: %s",
                                tostring(info.key), tostring(err))
                        end
                    end
                end
            else
                btn._dfDispelStyleErr = nil
            end
        end
    end







    if styled and DF.UpdateDispelGradientHealth then
        pcall(DF.UpdateDispelGradientHealth, DF, frame)
    end
    return styled
end



function DF:UseFactoryForDispelOverlay(frame, db)
    return DF.AuraContainer and DF.AuraContainer.IsSupported()
        and not DF:FrameInTestScope(frame, "any")




        and not DF:MemTestDisabled("enableDispel")
end











local function dispelFilterRecords(slots, db, frame)
    local recs = {}
    for i = 1, #slots do
        local si = slots[i]
        recs[i] = { filter = si.filter, key = si.key,
                    candidateFilters = si.candidateFilters,















                    onInit = function(btn)
                        local okI, errI = pcall(DispelSlotSecureInit, btn, si, db, frame)
                        if not okI then
                            if btn then btn._dfDispelInitErr = tostring(errI) end
                            if not warnedSlotInit then
                                warnedSlotInit = true
                                if DF.DebugWarn then
                                    if DF:DebugActive("DISPEL") then
                                        DF:DebugWarn("DISPEL",
                                            "slot init %s refused at birth - carriers missing "
                                            .. "until the next out-of-combat rebuild: %s",
                                            tostring(si.key), tostring(errI))
                                    end
                                end
                            end
                        elseif btn then
                            btn._dfDispelInitErr = nil
                        end
















                        if si.roles and next(si.roles) ~= nil and frame
                            and (not okI or not DispelCarriersBound(btn)) then
                            frame.dfDispelFactoryVersion = nil
                        end








                        if okI and btn and frame then
                            if pcall(StyleOneSlot, btn, frame, db, si) and DF.UpdateDispelGradientHealth then
                                pcall(DF.UpdateDispelGradientHealth, DF, frame)
                            end
                        end
                    end }
    end
    return recs
end


local ICON_ROW_GROWTH = {
    TOPLEFT = "RIGHT_DOWN", TOP = "RIGHT_DOWN", TOPRIGHT = "LEFT_DOWN",
    LEFT = "RIGHT_DOWN", CENTER = "RIGHT_DOWN", RIGHT = "LEFT_DOWN",
    BOTTOMLEFT = "RIGHT_UP", BOTTOM = "RIGHT_UP", BOTTOMRIGHT = "LEFT_UP",
}
local ICON_ROW_MAX = 5

local warnedIconRowInit = false



local function dispelIconRowRecords(slots, db)
    local recs = {}
    for i = 1, #slots do
        local si = slots[i]
        recs[i] = { key = si.key, filter = si.filter, candidateFilters = si.candidateFilters,
                    onInit = function(btn)
                        local okI, errI = pcall(DispelIconRowSecureInit, btn, db)


                        if okI and btn then pcall(StyleDispelIconRowButton, btn, db) end
                        if not okI and not warnedIconRowInit then
                            warnedIconRowInit = true
                            if DF.DebugWarn then
                                if DF:DebugActive("DISPEL") then
                                    DF:DebugWarn("DISPEL", "icon row init refused at birth: %s",
                                        tostring(errI))
                                end
                            end
                        end
                    end }
    end
    return recs
end

local function dispelIconRowLayout(db, max)
    local pos = db.dispelIconPosition or "TOPRIGHT"
    return {
        size     = db.dispelIconSize or 20,
        scale    = 1,
        spacingX = 2,
        spacingY = 2,
        anchor   = pos,
        growth   = ICON_ROW_GROWTH[pos] or "LEFT_DOWN",
        wrap     = max,
        offsetX  = db.dispelIconOffsetX or 0,
        offsetY  = db.dispelIconOffsetY or 0,
    }
end



local function dispelIconRowLevelOffset(frame)
    local band = (frame.contentOverlay and frame.contentOverlay:GetFrameLevel())
        or (frame:GetFrameLevel() + 25)
    return band + 1 - frame:GetFrameLevel()
end






local function DriveDispelIconRow(frame, db, slots, tuneSig, ver)
    local h = frame.dispelIconRow
    if db.dispelShowIcon == false then
        if h then
            h:Destroy()
            frame.dispelIconRow = nil
            frame.dispelIconRowSig, frame.dispelIconRowTuneSig, frame.dispelIconRowLayoutSig = nil, nil, nil
        end
        return
    end
    local max = tonumber(db.dispelIconMax) or 1
    if max < 1 then max = 1 elseif max > ICON_ROW_MAX then max = ICON_ROW_MAX end
    local keys = {}
    for i = 1, #slots do keys[i] = slots[i].key end
    local single = max == 1
    local sig = "icons|" .. table.concat(keys, ",") .. (single and "|single" or "")
    local tune = tostring(tuneSig) .. "|max=" .. max
    local L = dispelIconRowLayout(db, max)
    local laySig = L.size .. "|" .. L.anchor .. "|" .. L.growth .. "|" .. L.offsetX .. "|" .. L.offsetY .. "|" .. L.wrap
    local lvlOff = dispelIconRowLevelOffset(frame)

    if h and frame.dispelIconRowSig ~= sig then
        if DF:DebugActive("DISPEL") then
            DF:Debug("DISPEL", "icon row: REBUILD unit=%s  %s -> %s",
                tostring(frame.unit), tostring(frame.dispelIconRowSig), sig)
        end
        h:Destroy()
        h = nil
    end
    if not h then
        h = DF.AuraContainer:Create(frame, {
            unit = frame.unit,
            mode = "row",
            max = max,
            singleSlot = single,
            stackSlots = true,
            filter = dispelIconRowRecords(slots, db),
            layout = L,

            style = { icon = { show = false }, cooldown = { show = false } },
            frameLevelOffset = lvlOff,
            enabled = true,
            onBuilt = function() DF:UpdateDispelOverlay(frame) end,
        })
        frame.dispelIconRow = h
        frame.dispelIconRowSig = h and sig or nil
        frame.dispelIconRowTuneSig = h and tune or nil
        frame.dispelIconRowLayoutSig = h and laySig or nil
        frame.dfDispelIconRowVersion = nil
        if not h then return end
    else
        if frame.dispelIconRowTuneSig ~= tune then
            if DF:DebugActive("DISPEL") then
                DF:Debug("DISPEL", "icon row: TUNE unit=%s  %s -> %s",
                    tostring(frame.unit), tostring(frame.dispelIconRowTuneSig), tune)
            end
            frame.dispelIconRowTuneSig = tune
            h:ApplyTuning({ filter = dispelIconRowRecords(slots, db), max = max })
        end
        if frame.dispelIconRowLayoutSig ~= laySig then
            frame.dispelIconRowLayoutSig = laySig
            h:ApplyStyle(nil, L)
        end
        if h.config.frameLevelOffset ~= lvlOff then
            h.config.frameLevelOffset = lvlOff
            if h.ApplyZOrder then h:ApplyZOrder() end
        end
    end
    if h:GetUnit() ~= frame.unit then h:SetUnit(frame.unit) end

    local gen = h._gen or 0

    if (frame.dfDispelIconRowVersion ~= ver or frame.dfDispelIconRowGen ~= gen)
        and not DF.AuraContainer.AurasRestricted() then
        local any = false
        for _, btn in ipairs(h.buttons or {}) do
            any = true
            pcall(StyleDispelIconRowButton, btn, db)
        end

        if any then
            frame.dfDispelIconRowVersion = ver
            frame.dfDispelIconRowGen = gen
        end
    end
end





function DF:DriveDispelOverlayFactory(frame, db)

    if frame.dfDispelOverlay and frame.dfDispelOverlay:IsShown() then
        HideOverlay(frame.dfDispelOverlay)
    end
    frame.dfLastDispelAuraID = nil

    local h = frame.dispelFactory
    local enabled = db.dispelOverlayEnabled ~= false
    if not enabled then
        if h then
            h:Destroy()
            frame.dispelFactory = nil
            frame.dispelFactorySig = nil
            frame.dispelFactoryTuneSig = nil
        end

        if frame.dispelIconRow then
            frame.dispelIconRow:Destroy()
            frame.dispelIconRow = nil
            frame.dispelIconRowSig, frame.dispelIconRowTuneSig, frame.dispelIconRowLayoutSig = nil, nil, nil
        end
        return
    end













    if not frame.unit then return end





    local ver = DF.auraLayoutVersion or 0










    local isSelf = RacialGapPossible() and DF.UnitIsUnit(frame.unit, "player") and true or false


    local row = frame.dispelIconRow
    local rowWanted = db.dispelShowIcon ~= false
    local rowCurrent
    if rowWanted then
        rowCurrent = row and frame.dfDispelIconRowVersion == ver
            and frame.dfDispelIconRowGen == (row._gen or 0)
    else
        rowCurrent = not row
    end
    if h and rowCurrent and frame.dfDispelFactoryVersion == ver
        and frame.dfDispelStyledGen == (h._gen or 0)
        and frame.dfDispelSelf == isSelf then
        if h:GetUnit() ~= frame.unit then h:SetUnit(frame.unit) end
        if row and row:GetUnit() ~= frame.unit then row:SetUnit(frame.unit) end
        return
    end

    local sig, slots, tuneSig = dispelFactoryPlanAndSig(db, isSelf)
    if not sig then return end


    frame.dfDispelSelf = isSelf

    if h and frame.dispelFactorySig == sig and frame.dispelFactoryTuneSig ~= tuneSig then










        if DF:DebugActive("DISPEL") then
            DF:Debug("DISPEL", "overlay: TUNE unit=%s racialSelf=%s  %s -> %s",
                tostring(frame.unit), tostring(isSelf),
                tostring(frame.dispelFactoryTuneSig), tostring(tuneSig))
        end
        frame.dispelFactoryTuneSig = tuneSig
        h:ApplyTuning({ filter = dispelFilterRecords(slots, db, frame) })

    elseif not h or frame.dispelFactorySig ~= sig then






        if DF:DebugActive("DISPEL") then
            DF:Debug("DISPEL", "overlay: %s unit=%s racialSelf=%s  %s -> %s",
                h and "REBUILD" or "BUILD", tostring(frame.unit), tostring(isSelf),
                tostring(frame.dispelFactorySig), tostring(sig))
        end
        if h then h:Destroy() end
        local filterRecords = dispelFilterRecords(slots, db, frame)
        h = DF.AuraContainer:Create(frame, {
            unit = frame.unit,
            mode = "overlay",
            filter = filterRecords,



            frameLevelOffset = 0,
            enabled = true,



            onBuilt = function() DF:UpdateDispelOverlay(frame) end,
        })
        frame.dispelFactory = h
        frame.dispelFactorySig = h and sig or nil



        frame.dispelFactoryTuneSig = h and tuneSig or nil
        frame.dfDispelFactoryVersion = nil
    end


    DriveDispelIconRow(frame, db, slots, tuneSig, ver)
    if not h then return end

    if h:GetUnit() ~= frame.unit then h:SetUnit(frame.unit) end








    local gen = h._gen or 0
    if (frame.dfDispelFactoryVersion ~= ver or frame.dfDispelStyledGen ~= gen)
        and not DF.AuraContainer.AurasRestricted() then
        if StyleDispelSlots(frame, db, h, slots) then
            frame.dfDispelFactoryVersion = ver
            frame.dfDispelStyledGen = gen
        end
    end
end

function DF:UpdateDispelOverlay(frame)
    if not frame then return end



    if DF.DriveUnhealableFade then DF:DriveUnhealableFade(frame) end


    if DF:MemTestDisabled("enableDispel") then
        HideDispelAndInvalidate(frame)
        return
    end


    local db = DF:GetFrameDB(frame)

    local isRaidFrame = frame.isRaidFrame
    local inRelevantTestMode = DF:FrameInTestScope(frame, isRaidFrame and "raid" or "party")




    if DF:UseFactoryForDispelOverlay(frame, db) then
        DF:DriveDispelOverlayFactory(frame, db)
        return
    end





    local shouldRun
    if inRelevantTestMode then
        shouldRun = db and db.testShowDispelGlow and db.dispelOverlayEnabled ~= false
    else
        shouldRun = db and db.dispelOverlayEnabled ~= false
    end

    if not shouldRun then





        local hasState = (frame.dfDispelOverlay and frame.dfDispelOverlay:IsShown())
                       or (frame.dfLastDispelAuraID ~= nil)
        if hasState then
            HideDispelAndInvalidate(frame)
        end
        return
    end

    local unit = frame.unit


    if inRelevantTestMode then
        local testIndex = frame.index
        if testIndex == nil then
            if frame.unit == "player" then
                testIndex = 0
            elseif frame.unit then
                testIndex = tonumber(frame.unit:match("%d+")) or 0
            else
                testIndex = 0
            end
        end

        local testData = DF:GetTestDataForFrame(frame, testIndex, frame.isRaidFrame)

        if testData and testData.dispelType then
            local overlay = CreateDispelOverlay(frame)








            local r, g, b = GetTestDispelColor(testData.dispelType, db)









            local oorMultiplier = 1.0
            if db.oorEnabled and db.testShowOutOfRange
                and testData.outOfRange and not testData.status then
                oorMultiplier = db.oorDispelOverlayAlpha or 0.2
            end

            ShowOverlayWithRGB(overlay, r, g, b, db, testData.dispelType, oorMultiplier, frame, testData)


            frame.dfLastDispelAuraID = nil
        else
            HideDispelAndInvalidate(frame)
        end
        return
    end


    if not frame.dfStandalone and ((DF.raidTestMode and not isRaidFrame) or (DF.testMode and isRaidFrame)) then
        HideDispelAndInvalidate(frame)
        return
    end




end





function DF:UpdateAllDispelOverlays()





    if DF.testMode or DF.raidTestMode then
        if DF.testMode and DF.testPartyFrames then
            local db = DF:GetDB()
            local count = db and db.testFrameCount or 5
            for i = 0, count - 1 do
                local frame = DF.testPartyFrames[i]
                if frame and frame:IsShown() then
                    DF:UpdateDispelOverlay(frame)
                end
            end
        end
        if DF.raidTestMode and DF.testRaidFrames then
            local raidDb = DF:GetRaidDB()
            local count = raidDb and raidDb.raidTestFrameCount or 10
            for i = 1, count do
                local frame = DF.testRaidFrames[i]
                if frame and frame:IsShown() then
                    DF:UpdateDispelOverlay(frame)
                end
            end
        end
        return
    end
    local function updateFrame(frame)
        if frame then
            DF:UpdateDispelOverlay(frame)
        end
    end
    DF:IterateAllFrames(updateFrame)



    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(updateFrame)
    end
end





local function FindFrameByUnit(unit)
    if not unit then return nil end
    

    if DF.unitFrameMap and DF.unitFrameMap[unit] then
        return DF.unitFrameMap[unit]
    end
    
    local foundFrame = nil
    
    DF:IterateAllFrames(function(frame)
        if frame and frame.unit == unit then
            foundFrame = frame
            return true
        end
    end)
    
    return foundFrame
end





local eventFrame = CreateFrame("Frame")



eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(0.5, function()
            DF:UpdateAllDispelOverlays()
        end)
    end
end)





function DF:DebugDispel(unit)
    unit = unit or "player"
    local o = DF:Out("Dispel", "unit " .. unit)
    
    local db = DF:GetDB()
    o:Section("Settings")
    o:Field("dispelOverlayEnabled", tostring(db and db.dispelOverlayEnabled))
    o:Field("dispelOverlayDispelType", tostring(db and db.dispelOverlayDispelType))
    

    local sortRule = Enum.UnitAuraSortRule and Enum.UnitAuraSortRule.Expiration or 3
    local auras = C_UnitAuras.GetUnitAuras(unit, "HARMFUL", nil, sortRule)
    
    if not auras or #auras == 0 then
        o:Line("No debuffs on this unit.", "NEUTRAL")
        o:Siblings("dispel")
        return
    end
    

    o:Section("Debuffs", #auras .. " sorted by expiration")
    local lastDispellable = nil
    for i, aura in ipairs(auras) do
        if i > 10 then break end
        local auraName = aura.name or "?"
        local dispelName = aura.dispelName
        
        if dispelName ~= nil then
            o:Item("[" .. i .. "] " .. auraName, dispelName, "GOOD")
            lastDispellable = aura
        else

            o:Item("[" .. i .. "] " .. auraName, "not dispellable", "NEUTRAL")
        end
    end
    
    if lastDispellable then
        o:Field("Last dispellable",
            (lastDispellable.name or "?") .. " (" .. lastDispellable.dispelName .. ")", "GOOD")
    else

        o:Line("No dispellable debuffs", "NEUTRAL")
    end

    o:Section("Frame / overlay status")
    local frame = FindFrameByUnit(unit)
    if frame then
        o:Field("Frame found", "yes", "GOOD")
        o:Field("Frame shown", tostring(frame:IsShown()))
        if frame.dfDispelOverlay then
            local overlay = frame.dfDispelOverlay
            o:Field("Overlay exists", "yes", "GOOD")
            o:Field("Overlay shown", overlay:IsShown() and "yes" or "no",
                overlay:IsShown() and "GOOD" or "NEUTRAL")
            o:Field("Overlay alpha", string.format("%.2f", overlay:GetAlpha()))
            if overlay.borderRingHost then
                o:Field("Border ring shown", tostring(overlay.borderRingHost:IsShown()))
            end
            if overlay.icons then
                local iconsShown = {}
                for name, icon in pairs(overlay.icons) do
                    if icon:IsShown() then
                        table.insert(iconsShown, name)
                    end
                end
                o:Field("Icons shown", #iconsShown > 0 and table.concat(iconsShown, ", ") or "none",
                #iconsShown > 0 and "GOOD" or "NEUTRAL")
            end
        else
            o:Field("Overlay exists", "no", "NEUTRAL")
        end
    else

        o:Field("Frame found", "no", "BAD")
    end
    

    o:Section("Forced update")
    if frame then
        DF:UpdateDispelOverlay(frame)
        C_Timer.After(0.1, function()
            if frame.dfDispelOverlay then
                o:Field("overlay shown after update", tostring(frame.dfDispelOverlay:IsShown()))
            end
        end)
    end
    o:Siblings("dispel")
end



DF:RegisterDebugSlash("DFDISPEL", "Dispel overlay state: [unit], or ids | render", false, "/dfdispel")
SlashCmdList["DFDISPEL"] = function(msg)
    local arg = msg and msg:match("^%s*(%S+)") or nil
    if arg == "ids" then
        SlashCmdList["DANDERSFRAMES"]("debug dispelids")
    elseif arg == "render" then
        SlashCmdList["DANDERSFRAMES"]("debug dispeldbg")
    elseif arg == nil or UnitExists(arg) then
        DF:DebugDispel(arg or "player")
    else
        local o = DF:Out("Dispel", "unknown argument '" .. arg .. "'")
        o:Item("[unit]", "overlay state for a unit (default: player)")
        o:Item("ids", "Enum.AuraDispelType field dump")
        o:Item("render", "overlay render + frame-level state")
        o:Line("Ongoing dispel tracing is in the debug console - enable the DISPEL category.", "NEUTRAL")
        o:Siblings("dispel")
    end
end
