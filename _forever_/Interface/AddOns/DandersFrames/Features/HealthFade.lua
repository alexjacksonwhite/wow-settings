local addonName, DF = ...













local UnitExists = UnitExists
local UnitHealthPercent = UnitHealthPercent
local CreateColor = CreateColor
local wipe = wipe
local issecretvalue = issecretvalue












local healthFadeCurveCache = {}

local function BuildHealthFadeCurve(threshold, belowAlpha, aboveAlpha)
    local byThreshold = healthFadeCurveCache[threshold]
    if byThreshold then
        local byBelow = byThreshold[belowAlpha]
        local hit = byBelow and byBelow[aboveAlpha]
        if hit then return hit end
    end

    local curve = C_CurveUtil.CreateColorCurve()
    curve:SetType(Enum.LuaCurveType.Linear)

    local pos = threshold / 100
    local belowColor = CreateColor(1, 1, 1, belowAlpha)
    local aboveColor = CreateColor(1, 1, 1, aboveAlpha)


    curve:AddPoint(0, belowColor)
    if pos > 0.001 then curve:AddPoint(pos - 0.001, belowColor) end
    if pos < 0.999 then curve:AddPoint(pos + 0.001, aboveColor) end
    curve:AddPoint(1, aboveColor)

    byThreshold = healthFadeCurveCache[threshold]
    if not byThreshold then
        byThreshold = {}
        healthFadeCurveCache[threshold] = byThreshold
    end
    local byBelow = byThreshold[belowAlpha]
    if not byBelow then
        byBelow = {}
        byThreshold[belowAlpha] = byBelow
    end
    byBelow[aboveAlpha] = curve
    return curve
end


function DF:InvalidateHealthFadeCurve()
    wipe(healthFadeCurveCache)
end









function DF:ApplyHealthFadeAlpha(frame)
    if not frame or not frame.unit then return false end

    local db = DF:GetFrameDB(frame)
    if not db or not db.healthFadeEnabled then return false end



    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return false end



    local belowAlpha = 1.0
    if not db.oorEnabled then
        local inRange = frame.dfInRange
        if not (issecretvalue and issecretvalue(inRange)) and inRange == false then
            belowAlpha = db.rangeFadeAlpha or 0.4
        end

    end






    local reveals = db.healthFadeRevealsFrame and true or false
    local reveal = reveals and (DF.GetFrameRevealAlpha and DF:GetFrameRevealAlpha(db) or 1) or nil



    if db.hfCancelOnDispel then
        if frame.dfDispelOverlay and frame.dfDispelOverlay:IsShown() then


            if reveals then
                frame:SetAlpha(belowAlpha * reveal)
                return true
            end
            return false
        end
    end

    local aboveAlpha = db.healthFadeAlpha or 0.5
    local threshold = db.healthFadeThreshold or 100




    local base = DF.GetFrameBaseAlpha and DF:GetFrameBaseAlpha(db, frame) or 1
    belowAlpha = belowAlpha * (reveal or base)
    aboveAlpha = aboveAlpha * base











    local alpha
    if frame.dfHealthPct then
        local pos = threshold / 100
        local above
        if pos >= 0.999 then above = frame.dfHealthPct >= 1 else above = frame.dfHealthPct > pos end
        alpha = above and aboveAlpha or belowAlpha
    else

        local curve = BuildHealthFadeCurve(threshold, belowAlpha, aboveAlpha)
        local color = UnitHealthPercent(frame.unit, true, curve)
        if not color then return false end









        local _, _, _, a = color:GetRGBA()
        frame:SetAlpha(a)
        return true
    end
    if not alpha then return false end

    frame:SetAlpha(alpha)
    return true
end






function DF:UpdateHealthFade(frame)
    if not frame or not frame.unit then return end

    if frame.isPetFrame then
        DF:UpdatePetHealthFade(frame)
        return
    end

    if DF:MemTestDisabled("enableHealthFade") then return end











    if DF:FrameInTestScope(frame, "any") and not frame.dfIsTestFrame then return end

    local db = DF:GetFrameDB(frame)
    if not db or not db.healthFadeEnabled then
        if frame.dfHealthFadeActive then
            frame.dfHealthFadeActive = false
            if DF.UpdateAllElementAppearances then
                DF:UpdateAllElementAppearances(frame)
            end
        end
        return
    end

    local applied = DF:ApplyHealthFadeAlpha(frame)
    local wasActive = frame.dfHealthFadeActive

    frame.dfHealthFadeActive = applied


    if wasActive and not applied then
        if DF.UpdateAllElementAppearances then
            DF:UpdateAllElementAppearances(frame)
        end
    end
end







function DF:UpdatePetHealthFade(frame)
    if not frame or not frame.unit then return end
    if not UnitExists(frame.unit) then return end

    local db = DF:GetFrameDB(frame)
    if not db or not db.healthFadeEnabled then
        frame.dfHealthFadeActive = false










        return
    end

    local threshold = db.healthFadeThreshold or 100
    local aboveAlpha = db.healthFadeAlpha or 0.5



    local base = DF.GetFrameBaseAlpha and DF:GetFrameBaseAlpha(db, frame) or 1
    local below = base
    if db.healthFadeRevealsFrame then
        below = DF.GetFrameRevealAlpha and DF:GetFrameRevealAlpha(db) or 1
    end
    local curve = BuildHealthFadeCurve(threshold, below, aboveAlpha * base)
    local color = UnitHealthPercent(frame.unit, true, curve)
    if not color then return end







    local _, _, _, alpha = color:GetRGBA()
    frame:SetAlpha(alpha)
end




