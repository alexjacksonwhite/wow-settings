local addonName, DF = ...









local CreateFrame = CreateFrame
local UnitExists, UnitIsDead, UnitIsGhost, UnitIsConnected =
      UnitExists, UnitIsDead, UnitIsGhost, UnitIsConnected
local GetUnitTotalModifiedMaxHealthPercent = GetUnitTotalModifiedMaxHealthPercent
local issecretvalue = issecretvalue or function() return false end

local DEFAULT_BAR_COLOR = { r = 0.2, g = 0.2, b = 0.2, a = 0.85 }

function DF:CreateReducedMaxHealthBar(frame, db)
    if not frame or not frame.healthBar or frame.dfReducedMaxHealthBar then return end

    local bar = CreateFrame("StatusBar", nil, frame)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)

    DF:AnchorToHealthRect(bar, frame, DF:GetHealthBarInsets(frame, db))
    bar:SetReverseFill(true)
    bar:SetFrameLevel(frame.healthBar:GetFrameLevel() + 6)
    bar:Hide()

    frame.dfReducedMaxHealthBar = bar
    if DF.HoleBarToResourceBar then DF:HoleBarToResourceBar(frame, bar) end
end

function DF:RestoreHealthBarFromReducedMax(frame)
    if not frame or not frame.dfReducedMaxHealthClipping then return end
    if not frame.healthBar then
        frame.dfReducedMaxHealthClipping = nil
        return
    end


    DF:AnchorHealthBarsToPadding(frame, DF:GetFrameDB(frame))



    frame.dfAbsorbState = nil
end

function DF:UpdateReducedMaxHealth(frame)
    if not frame or not frame.dfReducedMaxHealthBar then return end
    local bar = frame.dfReducedMaxHealthBar
    local db = DF:GetFrameDB(frame)

    if not db or not db.reducedMaxHealthEnabled then
        bar:Hide()
        DF:RestoreHealthBarFromReducedMax(frame)
        return
    end

    local unit = frame.unit
    if not frame.dfIsTestFrame then
        if not unit or not UnitExists(unit) or UnitIsDead(unit)
                or UnitIsGhost(unit) or not UnitIsConnected(unit) then
            bar:Hide()
            DF:RestoreHealthBarFromReducedMax(frame)
            return
        end
    end

    local pct
    if frame.dfIsTestFrame then
        pct = frame.dfTestReducedMaxPct or 0
    elseif GetUnitTotalModifiedMaxHealthPercent then
        pct = GetUnitTotalModifiedMaxHealthPercent(unit)
    end









    local pctIsSecret = issecretvalue(pct)
    if not pct or (not pctIsSecret and pct <= 0) then
        bar:Hide()
        DF:RestoreHealthBarFromReducedMax(frame)
        return
    end

    local texturePath = db.reducedMaxHealthTexture
    if texturePath then
        DF:SafeSetStatusBarTexture(bar, texturePath)
    end

    local c = db.reducedMaxHealthColor or DEFAULT_BAR_COLOR
    bar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)








    local orientation = db.healthOrientation or "HORIZONTAL"
    local isVertical = (orientation == "VERTICAL" or orientation == "VERTICAL_INV")
    bar:SetOrientation(isVertical and "VERTICAL" or "HORIZONTAL")
    bar:SetReverseFill(orientation == "HORIZONTAL" or orientation == "VERTICAL")
    DF:ApplyBarFillOrientation(bar, isVertical)

    local tex = bar:GetStatusBarTexture()
    if tex then
        tex:SetBlendMode(db.reducedMaxHealthBlendMode or "BLEND")
    end

    if DF:BarTextureLayersWanted(bar, db, "reducedMaxHealth") then
        DF:ApplyBarTextureLayers(bar, "reducedMaxHealth", db, DF:BarLayerOpts(
            bar, isVertical, c, db.reducedMaxHealthBlendMode or "BLEND"))
    end












    local l, r, t, b = DF:GetHealthBarInsets(frame, db)
    DF:AnchorToHealthRect(bar, frame, l, r, t, b)

    bar:SetMinMaxValues(0, 1)
    bar:SetValue(pct)
    bar:Show()

    if db.reducedMaxHealthClipHealthBar and frame.healthBar and tex then

























        local needClip = not (frame.dfReducedMaxHealthClipping
            and frame.dfRMClipOrient == orientation
            and frame.dfRMClipL == l and frame.dfRMClipR == r
            and frame.dfRMClipT == t and frame.dfRMClipB == b
            and frame.dfRMClipTex == tex)
        if needClip then
            local clipped = pcall(function()
                frame.healthBar:ClearAllPoints()
                if orientation == "HORIZONTAL_INV" then
                    frame.healthBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -r, -t)
                    frame.healthBar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -r, b)
                    frame.healthBar:SetPoint("TOPLEFT", tex, "TOPRIGHT")
                    frame.healthBar:SetPoint("BOTTOMLEFT", tex, "BOTTOMRIGHT")
                elseif orientation == "VERTICAL" then
                    frame.healthBar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", l, b)
                    frame.healthBar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -r, b)
                    frame.healthBar:SetPoint("TOPLEFT", tex, "BOTTOMLEFT")
                    frame.healthBar:SetPoint("TOPRIGHT", tex, "BOTTOMRIGHT")
                elseif orientation == "VERTICAL_INV" then
                    frame.healthBar:SetPoint("TOPLEFT", frame, "TOPLEFT", l, -t)
                    frame.healthBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -r, -t)
                    frame.healthBar:SetPoint("BOTTOMLEFT", tex, "TOPLEFT")
                    frame.healthBar:SetPoint("BOTTOMRIGHT", tex, "TOPRIGHT")
                else
                    frame.healthBar:SetPoint("TOPLEFT", frame, "TOPLEFT", l, -t)
                    frame.healthBar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", l, b)
                    frame.healthBar:SetPoint("TOPRIGHT", tex, "TOPLEFT")
                    frame.healthBar:SetPoint("BOTTOMRIGHT", tex, "BOTTOMLEFT")
                end
            end)
            if not clipped then



                if DF:DebugActive("HEALTH") then
                    DF:DebugWarn("HEALTH", "ReducedMaxHealth: health-bar clip refused on unit=%s; "
                        .. "falling back to the unclipped rect", tostring(unit or "(test)"))
                end
                DF:AnchorHealthBarsToPadding(frame, db)
                frame.dfAbsorbState = nil
                return
            end
            frame.dfReducedMaxHealthClipping = true














            frame.dfAbsorbState = nil
            frame.dfRMClipOrient, frame.dfRMClipTex = orientation, tex
            frame.dfRMClipL, frame.dfRMClipR, frame.dfRMClipT, frame.dfRMClipB = l, r, t, b
        end
    else
        DF:RestoreHealthBarFromReducedMax(frame)
    end

    if DF.Debug then

        if DF:DebugActive("HEALTH") then
            DF:Debug("HEALTH", "ReducedMaxHealth updated: unit=%s pct=%s",
                tostring(unit or "(test)"), tostring(pctIsSecret and "<secret>" or pct))
        end
    end
end

function DF:UpdateAllVisibleReducedMaxHealth(unit)
    local function updateFrame(frame)
        if frame and frame:IsShown() and (not unit or frame.unit == unit) then
            DF:UpdateReducedMaxHealth(frame)



            if DF.UpdateTextDesigner then DF:UpdateTextDesigner(frame, "health") end
        end
    end








    if unit and DF.unitFrameMap then
        local mapped = DF.unitFrameMap[unit]
        if mapped then
            updateFrame(mapped)
            return
        end
    end

    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(updateFrame)
    end
    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(updateFrame)
    end
    if DF.IterateAllFrames and not (DF.IteratePartyFrames or DF.IterateRaidFrames) then
        DF:IterateAllFrames(updateFrame)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        self:RegisterEvent("UNIT_MAX_HEALTH_MODIFIERS_CHANGED")
    elseif event == "UNIT_MAX_HEALTH_MODIFIERS_CHANGED" then
        local unit = ...
        if DF.UpdateAllVisibleReducedMaxHealth then
            DF:UpdateAllVisibleReducedMaxHealth(unit)
        end
    end
end)
