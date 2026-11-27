local addonName, DF = ...



























local math_max = math.max








function DF:GetResourceBarRoomEdge(db, frame)
    if not (db and db.resourceBarEnabled) then return nil end
    local p = db.resourceBarPlacement
    if p ~= "BOTTOM" and p ~= "TOP" and p ~= "LEFT" and p ~= "RIGHT" then return nil end
    if frame then
        if DF.IsResourceBarDetached and DF:IsResourceBarDetached(frame, db) then return nil end
    elseif db.resourceBarDetached then


        return nil
    end
    return p
end


local function RunsAlongFill(db, side)
    local o = db.healthOrientation
    if o == "VERTICAL" or o == "VERTICAL_INV" then return side == "LEFT" or side == "RIGHT" end
    return side == "TOP" or side == "BOTTOM"
end










function DF:GetResourceBarCutEdge(db, frame)
    local side = DF:GetResourceBarRoomEdge(db, frame)
    if side and RunsAlongFill(db, side) then return side end
    return nil
end






function DF:BarsInsideFrameBorder(db)
    return (db and db.healthInsideFrameBorder and db.frameShowBorder ~= false) and true or false
end



function DF:GetFrameBorderBandInset(db)
    local pad = db.framePadding or 0
    local border = db.frameBorderSize or 1
    if db.pixelPerfect and DF.PixelPerfect then
        pad = DF:PixelPerfect(pad)
        border = DF:PixelPerfect(border)
    end
    return math_max(pad, border)
end




function DF:GetResourceBarStripInset(db)
    local showBorder = db.frameShowBorder ~= false
    if showBorder and (db.resourceBarMatchAdjustFrameBorder or DF:BarsInsideFrameBorder(db)) then
        return DF:GetFrameBorderBandInset(db)
    end
    local pad = db.framePadding or 0
    if db.pixelPerfect and DF.PixelPerfect then pad = DF:PixelPerfect(pad) end
    return pad
end







function DF:NoteResourceBarWanted(frame, wanted)
    if frame then frame.dfResourceBarWanted = wanted and true or false end
end








local function StripInnerEdge(db, side)
    local thickness = tonumber(db.resourceBarHeight) or 4
    if db.pixelPerfect and DF.PixelPerfect then thickness = DF:PixelPerfect(thickness) end
    local inward
    if side == "BOTTOM" then inward = tonumber(db.resourceBarStripY) or 0
    elseif side == "TOP" then inward = -(tonumber(db.resourceBarStripY) or 0)
    elseif side == "LEFT" then inward = tonumber(db.resourceBarStripX) or 0
    else inward = -(tonumber(db.resourceBarStripX) or 0) end
    return DF:GetResourceBarStripInset(db) + thickness + inward
end



















local function Insets(frame, db, visible)
    local base = (db and db.framePadding) or 0
    if DF:BarsInsideFrameBorder(db) then base = DF:GetFrameBorderBandInset(db) end
    local l, r, t, b = base, base, base, base
    if not (frame and frame.dfResourceBarWanted) then return l, r, t, b end
    local side = DF:GetResourceBarRoomEdge(db, frame)
    if not side then return l, r, t, b end
    if not visible and RunsAlongFill(db, side) then return l, r, t, b end

    local edge = math_max(base, StripInnerEdge(db, side))

    if side == "TOP" or side == "BOTTOM" then
        local h = frame.dfPinnedHeight or db.frameHeight or 50
        local limit = h - base - 1
        if edge > limit then edge = math_max(base, limit) end
        if side == "TOP" then t = edge else b = edge end
    else
        local w = frame.dfPinnedWidth or db.frameWidth or 120
        local limit = w - base - 1
        if edge > limit then edge = math_max(base, limit) end
        if side == "LEFT" then l = edge else r = edge end
    end
    return l, r, t, b
end


function DF:GetHealthBarInsets(frame, db)
    return Insets(frame, db, false)
end


function DF:GetHealthVisibleInsets(frame, db)
    return Insets(frame, db, true)
end








function DF:GetResourceStripReachPast(frame, db, side)
    if not (frame and frame.dfResourceBarWanted) then return 0 end
    if DF:GetResourceBarRoomEdge(db, frame) ~= side then return 0 end
    local healthEdge
    if side == "LEFT" then healthEdge = frame.dfHealthRectL
    elseif side == "RIGHT" then healthEdge = frame.dfHealthRectR
    elseif side == "TOP" then healthEdge = frame.dfHealthRectT
    else healthEdge = frame.dfHealthRectB end
    if not healthEdge then return 0 end
    local thickness = tonumber(db.resourceBarHeight) or 4
    if db.pixelPerfect and DF.PixelPerfect then thickness = DF:PixelPerfect(thickness) end
    local outer = StripInnerEdge(db, side) - thickness
    local reach = healthEdge - outer
    return reach > 0 and reach or 0
end


function DF:AnchorToHealthRect(region, frame, l, r, t, b)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", frame, "TOPLEFT", l, -t)
    region:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -r, b)
end









function DF:AnchorHealthBarsToPadding(frame, db)
    if not (frame and frame.healthBar) then return end
    db = db or DF:GetFrameDB(frame)
    local l, r, t, b = DF:GetHealthBarInsets(frame, db)
    DF:AnchorToHealthRect(frame.healthBar, frame, l, r, t, b)
    frame.dfHealthRectL, frame.dfHealthRectR, frame.dfHealthRectT, frame.dfHealthRectB = l, r, t, b
    frame.dfReducedMaxHealthClipping = nil
    frame.dfRMClipOrient, frame.dfRMClipTex = nil, nil
    frame.dfRMClipL, frame.dfRMClipR, frame.dfRMClipT, frame.dfRMClipB = nil, nil, nil, nil
    if frame.missingHealthBar then
        DF:AnchorToHealthRect(frame.missingHealthBar, frame, l, r, t, b)
    end
    frame.dfHealthVisL, frame.dfHealthVisR, frame.dfHealthVisT, frame.dfHealthVisB =
        DF:GetHealthVisibleInsets(frame, db)
    if DF.SyncResourceBarHole then DF:SyncResourceBarHole(frame, db) end
end




local pendingRefresh = {}
local function RefreshMeasuredBars()
    for frame in pairs(pendingRefresh) do
        pendingRefresh[frame] = nil
        frame.dfAbsorbState = nil
        if frame.dfIsTestFrame then


            if DF.UpdateTestFrameHealthOnly and frame:IsShown()
                and (frame.dfTestIndex or frame.dfUFPreview) then
                DF:UpdateTestFrameHealthOnly(frame, frame.dfTestIndex or frame.index)
            end
        elseif frame.unit then
            if DF.UpdateAbsorb then DF:UpdateAbsorb(frame) end
            if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(frame) end
            if DF.UpdateHealPrediction then DF:UpdateHealPrediction(frame) end
        end
    end
end






function DF:SyncHealthBarRect(frame, db)
    if not (frame and frame.healthBar) then return end
    db = db or DF:GetFrameDB(frame)
    if not db then return end

    if DF.SyncResourceBarHole then DF:SyncResourceBarHole(frame, db) end



    frame.dfHealthVisL, frame.dfHealthVisR, frame.dfHealthVisT, frame.dfHealthVisB =
        DF:GetHealthVisibleInsets(frame, db)
    local l, r, t, b = DF:GetHealthBarInsets(frame, db)
    if l == frame.dfHealthRectL and r == frame.dfHealthRectR
        and t == frame.dfHealthRectT and b == frame.dfHealthRectB then
        return
    end
    DF:AnchorHealthBarsToPadding(frame, db)


    if frame.dfReducedMaxHealthBar and DF.UpdateReducedMaxHealth then
        DF:UpdateReducedMaxHealth(frame)
    end
    frame.dfAbsorbState = nil
    if C_Timer and C_Timer.After then
        local first = next(pendingRefresh) == nil
        pendingRefresh[frame] = true
        if first then C_Timer.After(0, RefreshMeasuredBars) end
    end
end
