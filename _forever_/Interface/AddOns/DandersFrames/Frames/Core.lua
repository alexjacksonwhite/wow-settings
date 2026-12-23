local addonName, DF = ...















DF.playerFrame = nil
DF.partyFrames = setmetatable({}, {
    __index = function(_, k)
        if type(k) == "number" and DF.GetPartyFrame then
            return DF:GetPartyFrame(k)
        end
    end
})
DF.raidFrames = setmetatable({}, {
    __index = function(_, k)
        if type(k) == "number" and DF.GetRaidFrame then
            return DF:GetRaidFrame(k)
        end
    end
})

DF.container = nil
DF.testMode = false


DF.raidContainer = nil


DF.CurveCache = {}



















local function GetSafeHealthPercent(unit)

    return UnitHealthPercent(unit, true, CurveConstants.ScaleTo100)
end


DF.GetSafeHealthPercent = GetSafeHealthPercent















local function SetBarValueSmoothed(bar, value, smoothEnabled)
    if not bar or not bar.SetValue then return end
    if smoothEnabled and Enum and Enum.StatusBarInterpolation
        and Enum.StatusBarInterpolation.ExponentialEaseOut then
        bar:SetValue(value, Enum.StatusBarInterpolation.ExponentialEaseOut)
    else
        bar:SetValue(value)
    end
end
DF.SetBarValueSmoothed = SetBarValueSmoothed




local function SetHealthBarValue(bar, unit, frame)
    if not bar then return end


    local pct = GetSafeHealthPercent(unit)


    bar:SetMinMaxValues(0, 100)


    local db = DF.GetFrameDB and DF:GetFrameDB(frame)
    SetBarValueSmoothed(bar, pct, db and db.smoothBars)


    if frame then
        if DF.UpdateHealthFade then
            DF:UpdateHealthFade(frame)
        end
    end
end


DF.SetHealthBarValue = SetHealthBarValue




















local function SetMissingHealthBarValue(bar, unit, frame)
    if not bar then return end



    local db = (frame and DF.GetFrameDB and DF:GetFrameDB(frame))
        or (DF.GetDB and DF:GetDB())

    local backgroundMode = db and db.backgroundMode or "BACKGROUND"
    

    if backgroundMode == "BACKGROUND" then
        bar:Hide()
        return
    end
    



    local testPct = frame and frame.dfHealthPct
    local missingHealth
    if testPct then
        bar:SetMinMaxValues(0, 1)
        missingHealth = 1 - testPct
    else
        missingHealth = UnitHealthMissing(unit, true)
        bar:SetMinMaxValues(0, UnitHealthMax(unit))
    end

    SetBarValueSmoothed(bar, missingHealth, db and db.smoothBars)


    local texture = db and db.missingHealthTexture
    if not texture or texture == "" then
        texture = db and db.healthTexture or DF.STOCK_BAR_TEXTURE
    end
    DF:SafeSetStatusBarTexture(bar, texture)


    local colorMode = db and db.missingHealthColorMode or "CUSTOM"
    local r, g, b, a
    

    local isDeadOrOffline
    if frame and frame.dfIsDead ~= nil then
        isDeadOrOffline = frame.dfIsDead
    else

        isDeadOrOffline = unit and UnitExists(unit)
            and (UnitIsDeadOrGhost(unit)
                or (UnitIsPlayer(unit) and not UnitIsConnected(unit)))
    end
    local useDeadColor = isDeadOrOffline and db.fadeDeadFrames and db.fadeDeadUseCustomColor
    
    if useDeadColor then

        local c = db.fadeDeadBackgroundColor or {r = 0.3, g = 0, b = 0}
        r, g, b = c.r, c.g, c.b
        a = db.fadeDeadBackground or 0.4
    elseif colorMode == "PERCENT" and testPct then



        local color = DF:GetHealthGradientColor(testPct, db,
            frame and frame.dfClassToken, "missingHealthColor")
        if color then
            r, g, b = color.r, color.g, color.b
        else
            r, g, b = 0.5, 0, 0
        end
        a = db.missingHealthGradientAlpha or 0.8
    elseif colorMode == "PERCENT" and unit and UnitExists(unit) then

        local applied = false
        local curve = DF:GetCurveForUnit(unit, db, "missingHealthColor", DF.MissingHealthCurveCache)
        if curve and UnitHealthPercent then
            local color = UnitHealthPercent(unit, true, curve)
            local tex = bar:GetStatusBarTexture()
            if color and tex then
                tex:SetVertexColor(color:GetRGB())
                tex:SetAlpha(db.missingHealthGradientAlpha or 0.8)
                applied = true
            end
        end
        if not applied then
            r, g, b = 0.5, 0, 0
            a = db.missingHealthGradientAlpha or 0.8
        end
    elseif colorMode == "CLASS" and ((frame and frame.dfClassToken) or (unit and UnitExists(unit))) then

        local class = frame and frame.dfClassToken
        if not class then class = select(2, UnitClass(unit)) end
        if issecretvalue and issecretvalue(class) and DF.GetReactionHealthColor then


            r, g, b = DF:GetReactionHealthColor(unit, "REACTION", frame)
        else
            local classColor = DF:GetClassColor(class)
            if classColor then
                r, g, b = classColor.r, classColor.g, classColor.b
            else
                r, g, b = 0.5, 0, 0
            end
        end
        a = db and db.missingHealthClassAlpha or 0.8
    else

        local missingColor = db and db.missingHealthColor or {r = 0.5, g = 0, b = 0, a = 0.8}
        r, g, b, a = missingColor.r, missingColor.g, missingColor.b, missingColor.a or 0.8
    end
    if r then
        bar:SetStatusBarColor(r, g, b, a)
    end
    
    bar:Show()
end


DF.SetMissingHealthBarValue = SetMissingHealthBarValue















function DF:ApplyHealthText(frame, db, hideLegacyText)
    local fs = frame and frame.healthText
    if not fs then return end

    local fmt = db.healthTextFormat or "PERCENT"
    if hideLegacyText or fmt == "NONE" then
        fs:Hide()
        return
    end

    local unit = frame.unit
    local testPct = frame.dfHealthPct
    local abbreviate = db.healthTextAbbreviate and AbbreviateNumbers

    if fmt == "PERCENT" then
        local pct = testPct and (testPct * 100) or DF.GetSafeHealthPercent(unit)
        fs:SetFormattedText(db.healthTextHidePercent and "%.0f" or "%.0f%%", pct)

    elseif fmt == "CURRENT" then
        local curr = testPct and frame.dfTestCurrentHealth or UnitHealth(unit, true)
        if curr then
            if abbreviate then
                fs:SetText(AbbreviateNumbers(curr))
            else
                fs:SetFormattedText("%s", curr)
            end
        end

    elseif fmt == "DEFICIT" then
        local deficit
        if testPct then
            deficit = (frame.dfTestMaxHealth or 0) - (frame.dfTestCurrentHealth or 0)
            if deficit <= 0 then deficit = nil end
        else
            deficit = UnitHealthMissing(unit, true)
        end
        if deficit then
            if not testPct and C_StringUtil and C_StringUtil.TruncateWhenZero and C_StringUtil.WrapString then
                fs:SetText(C_StringUtil.WrapString(C_StringUtil.TruncateWhenZero(deficit), "-"))
                if abbreviate and fs:GetText() then
                    fs:SetFormattedText("-%s", AbbreviateNumbers(deficit))
                end
            elseif abbreviate then
                fs:SetFormattedText("-%s", AbbreviateNumbers(deficit))
            else
                fs:SetFormattedText("-%s", deficit)
            end
        else
            fs:SetText("")
        end

    elseif fmt == "CURRENTMAX" or fmt == "CURRENT_MAX" then
        local curr = testPct and frame.dfTestCurrentHealth or UnitHealth(unit, true)
        local maxHp = testPct and frame.dfTestMaxHealth or UnitHealthMax(unit, true)
        if curr and maxHp then
            if abbreviate then
                fs:SetFormattedText("%s/%s", AbbreviateNumbers(curr), AbbreviateNumbers(maxHp))
            else
                fs:SetFormattedText("%s/%s", curr, maxHp)
            end
        end

    elseif fmt == "CURRENT_PERCENT" then


        local curr = testPct and frame.dfTestCurrentHealth or UnitHealth(unit, true)
        local pct = testPct and (testPct * 100) or DF.GetSafeHealthPercent(unit)
        local pctFmt = db.healthTextHidePercent and " %.0f" or " %.0f%%"
        if curr then
            fs:SetFormattedText("%s" .. pctFmt, abbreviate and AbbreviateNumbers(curr) or curr, pct)
        end
    end

    fs:Show()
end






local cachedPixelScale = nil



function DF:UpdatePixelScale()
    local physicalWidth, physicalHeight = GetPhysicalScreenSize()
    local uiScale = UIParent:GetEffectiveScale()

    local pixelScale = 768 / physicalHeight
    local newScale = pixelScale / uiScale







    local changed = cachedPixelScale ~= nil and math.abs(cachedPixelScale - newScale) > 1e-6
    cachedPixelScale = newScale
    if changed and C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if DF.InvalidateAuraLayout then pcall(function() DF:InvalidateAuraLayout() end) end
        end)
    end
end


function DF:GetPixelScale()
    if not cachedPixelScale then
        self:UpdatePixelScale()
    end
    return cachedPixelScale
end



function DF:PixelPerfect(value)
    local scale = self:GetPixelScale()
    return math.floor(value / scale + 0.5) * scale
end


function DF:PixelPerfectThickness(value)
    local scale = self:GetPixelScale()
    local result = math.floor(value / scale + 0.5) * scale

    if result < scale then
        result = scale
    end
    return result
end










function DF:SnapPointToPixelGrid(frame, pp)
    if not pp or not frame or not frame.GetNumPoints or frame:GetNumPoints() ~= 1 then return end
    local point, relTo, relPoint, x, y = frame:GetPoint(1)
    if not x or not y then return end
    local eff = frame:GetEffectiveScale()
    local l, b = frame:GetLeft(), frame:GetBottom()
    local _, physH = GetPhysicalScreenSize()
    if not (l and b and eff and eff > 0 and physH and physH > 0) then return end
    local ppu = eff * physH / 768
    local dx = (math.floor(l * ppu + 0.5) - l * ppu) / ppu
    local dy = (math.floor(b * ppu + 0.5) - b * ppu) / ppu
    if dx ~= 0 or dy ~= 0 then
        frame:SetPoint(point, relTo, relPoint, x + dx, y + dy)
    end
end




function DF:SetPixelPerfectSize(frame, width, height, db)

    if frame.dfIsHeaderChild and InCombatLockdown() then
        return
    end
    
    if db and db.pixelPerfect then
        frame:SetSize(self:PixelPerfect(width), self:PixelPerfect(height))
    else
        frame:SetSize(width, height)
    end
end


local pixelScaleFrame = CreateFrame("Frame")
pixelScaleFrame:RegisterEvent("UI_SCALE_CHANGED")
pixelScaleFrame:RegisterEvent("DISPLAY_SIZE_CHANGED")
pixelScaleFrame:SetScript("OnEvent", function()
    DF:UpdatePixelScale()

    if DF.initialized then
        if DF.UpdateAllFrames then
            DF:UpdateAllFrames()
        end
        if DF.UpdateRaidLayout then
            DF:UpdateRaidLayout()
        end
    end
end)








local pixelSettleFrame = CreateFrame("Frame")
pixelSettleFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
pixelSettleFrame:SetScript("OnEvent", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(1.5, function() DF:UpdatePixelScale() end)
    end
end)









DF.raidFrameRegistry = DF.raidFrameRegistry or setmetatable({}, {__mode = "k"})


function DF:RegisterRaidFrame(frame)
    if frame then
        self.raidFrameRegistry[frame] = true
        frame.isRaidFrame = true
    end
end





function DF:SetRaidFrameFlag(frame, isRaid)
    if not frame then return end
    isRaid = isRaid and true or false
    frame.isRaidFrame = isRaid
    self.raidFrameRegistry[frame] = isRaid or nil
end


function DF:IsRaidFrame(frame)
    if not frame then return false end
    return frame.isRaidFrame or self.raidFrameRegistry[frame] or false
end


















function DF:FrameInTestScope(frame, scope)
    if frame and frame.dfStandalone then
        return frame.dfPreview and true or false
    end
    if scope == "any" then
        return (DF.testMode or DF.raidTestMode) and true or false
    end
    local isRaid
    if scope == "raid" then
        isRaid = true
    elseif scope == "party" then
        isRaid = false
    else
        isRaid = DF:IsRaidFrame(frame)
    end
    if isRaid then return DF.raidTestMode and true or false end
    return DF.testMode and true or false
end















function DF:GetTestDataForFrame(frame, ...)
    if frame and frame.dfTestData then return frame.dfTestData end
    if not DF.GetTestUnitData then return nil end
    if select("#", ...) > 0 then return DF:GetTestUnitData(...) end
    if not frame then return nil end
    return DF:GetTestUnitData(frame.index, frame.isRaidFrame, frame.isPinnedBossFrame)
end


function DF:GetFrameDB(frame)







    if frame and frame.dfDB then return frame.dfDB end
    if frame and DF:IsRaidFrame(frame) then
        return DF:GetRaidDB()
    else
        return DF:GetDB()
    end
end





function DF:IsLegacyTextHidden(frame)












    if frame and frame.isPetFrame then return false end
    return true


end



function DF:FormatNumber(num)
    if not num then return "0" end
    

    if AbbreviateNumbers then
        return AbbreviateNumbers(num)
    elseif AbbreviateLargeNumbers then
        return AbbreviateLargeNumbers(num)
    end
    
    return tostring(num)
end









function DF:GetUnitName(unit)
    return UnitName(unit) or unit
end







function DF:GetFrameName(unit)
    local NK = DF.Nicknames
    if NK and NK.GetDisplayName then
        return NK:GetDisplayName(unit)
    end
    return DF:GetUnitName(unit)
end





function DF:IterateCompactFrames(callback)
    local frames = {}


    if DF.IsInArena and DF:IsInArena() then
        if DF.IterateArenaFrames then
            DF:IterateArenaFrames(function(frame)
                if frame then
                    table.insert(frames, frame)
                end
            end)
        end
    else

        if DF.IteratePartyFrames then
            DF:IteratePartyFrames(function(frame)
                if frame then
                    table.insert(frames, frame)
                end
            end)
        end


        if DF.IterateRaidFrames then
            DF:IterateRaidFrames(function(frame)
                if frame then
                    table.insert(frames, frame)
                end
            end)
        end
    end
    

    if callback and type(callback) == "function" then
        for _, frame in ipairs(frames) do
            callback(frame)
        end
        return
    end
    

    local i = 0
    return function()
        i = i + 1
        return frames[i]
    end
end


function DF:GetAllFrames()
    local frames = {}


    if DF.IsInArena and DF:IsInArena() then
        if DF.IterateArenaFrames then
            DF:IterateArenaFrames(function(frame)
                if frame and frame:IsShown() then
                    table.insert(frames, frame)
                end
            end)
        end
        return frames
    end


    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(function(frame)
            if frame and frame:IsShown() then
                table.insert(frames, frame)
            end
        end)
    end


    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(function(frame)
            if frame and frame:IsShown() then
                table.insert(frames, frame)
            end
        end)
    end

    return frames
end


function DF:GetFrameForUnit(unit)
    if not unit then return nil end

    local foundFrame = nil


    if DF.IsInArena and DF:IsInArena() then
        if DF.IterateArenaFrames then
            DF:IterateArenaFrames(function(frame)
                if frame and frame.unit == unit then
                    foundFrame = frame
                    return true
                end
            end)
        end
        return foundFrame
    end


    if DF.IteratePartyFrames then
        DF:IteratePartyFrames(function(frame)
            if frame and frame.unit == unit then
                foundFrame = frame
                return true
            end
        end)
        if foundFrame then return foundFrame end
    end


    if DF.IterateRaidFrames then
        DF:IterateRaidFrames(function(frame)
            if frame and frame.unit == unit then
                foundFrame = frame
                return true
            end
        end)
    end

    return foundFrame
end





local ROLE_ICON_TEXTURES = {
    TANK = "Interface\\AddOns\\DandersFrames\\Media\\DF_Tank",
    HEALER = "Interface\\AddOns\\DandersFrames\\Media\\DF_Healer",
    DAMAGER = "Interface\\AddOns\\DandersFrames\\Media\\DF_DPS",
}

local BLIZZARD_ROLE_COORDS = {
    TANK = {0, 0.296875, 0.296875, 0.65},
    HEALER = {0.296875, 0.59375, 0, 0.296875},
    DAMAGER = {0.296875, 0.59375, 0.296875, 0.65},
}




local BLIZZARD_ROLE_ATLAS = {
    TANK    = "UI-LFG-RoleIcon-Tank-Micro",
    HEALER  = "UI-LFG-RoleIcon-Healer-Micro",
    DAMAGER = "UI-LFG-RoleIcon-DPS-Micro",
}

function DF:GetRoleIconTexture(db, role)
    local style = db.roleIconStyle or "BLIZZARD"

    if style == "EXTERNAL" then
        local path
        if role == "TANK" then path = db.roleIconExternalTank
        elseif role == "HEALER" then path = db.roleIconExternalHealer
        elseif role == "DAMAGER" then path = db.roleIconExternalDPS
        end

        if path and path ~= "" then

            path = path:gsub("^.*[/\\]([Ii]nterface)", "%1")

            path = path:gsub("%.[tT][gG][aA]$", "")
            path = path:gsub("%.[bB][lL][pP]$", "")
            path = path:gsub("%.[pP][nN][gG]$", "")
            return path, 0, 1, 0, 1
        end
        style = "CUSTOM"
    end

    if style == "CUSTOM" then
        return ROLE_ICON_TEXTURES[role], 0, 1, 0, 1
    else


        local atlas = BLIZZARD_ROLE_ATLAS[role]
        if atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then
            return atlas
        end
        local c = BLIZZARD_ROLE_COORDS[role]




        if not c then return nil end
        return "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES", c[1], c[2], c[3], c[4]
    end
end






function DF:SetIconTextureOrAtlas(region, value, l, r, t, b)
    if not region or not value then return end
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(value) then



        region:SetTexCoord(0, 1, 0, 1)
        region:SetAtlas(value)
    else
        region:SetTexture(value)
        if l then
            region:SetTexCoord(l, r, t, b)
        else
            region:SetTexCoord(0, 1, 0, 1)
        end
    end
end





local LEGACY_STATUS_ICON_ATLAS = {
    ["Interface\\RaidFrame\\ReadyCheck-Ready"]         = "UI-LFG-ReadyMark-Raid",
    ["Interface\\RaidFrame\\ReadyCheck-NotReady"]      = "UI-LFG-DeclineMark-Raid",
    ["Interface\\RaidFrame\\ReadyCheck-Waiting"]       = "UI-LFG-PendingMark-Raid",
    ["Interface\\RaidFrame\\Raid-Icon-SummonPending"]  = "RaidFrame-Icon-SummonPending",
    ["Interface\\RaidFrame\\Raid-Icon-SummonAccepted"] = "RaidFrame-Icon-SummonAccepted",
    ["Interface\\RaidFrame\\Raid-Icon-SummonDeclined"] = "RaidFrame-Icon-SummonDeclined",
    ["Interface\\RaidFrame\\Raid-Icon-Rez"]            = "RaidFrame-Icon-Rez",
    ["Interface\\TargetingFrame\\UI-PhasingIcon"]      = "RaidFrame-Icon-Phasing",
    ["Interface\\LFGFrame\\LFG-Eye"]                   = "RaidFrame-Icon-LFR",
    ["Interface\\FriendsFrame\\StatusIcon-Away"]       = "characterupdate_clock-icon",
    ["Interface\\Vehicles\\UI-Vehicles-Raid-Icon"]     = "RaidFrame-Icon-Vehicle",
    ["Interface\\GroupFrame\\UI-Group-MainTankIcon"]   = "RaidFrame-Icon-MainTank",
    ["Interface\\GroupFrame\\UI-Group-MainAssistIcon"] = "RaidFrame-Icon-MainAssist",
    ["Interface\\GroupFrame\\UI-Group-LeaderIcon"]     = "UI-HUD-UnitFrame-Player-Group-LeaderIcon",

}





function DF:SetUpgradedStatusIcon(region, legacyTexture)
    if not region or not legacyTexture then return end
    local atlas = LEGACY_STATUS_ICON_ATLAS[legacyTexture]
    if atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then

        region:SetTexCoord(0, 1, 0, 1)
        region:SetAtlas(atlas)
    else
        region:SetTexture(legacyTexture)
        region:SetTexCoord(0, 1, 0, 1)
    end
end




local COMBAT_ICON_ATLAS = "UI-HUD-UnitFrame-Player-CombatIcon"
function DF:SetCombatStatusIcon(region)
    if not region then return end
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(COMBAT_ICON_ATLAS) then
        region:SetTexCoord(0, 1, 0, 1)
        region:SetAtlas(COMBAT_ICON_ATLAS)
    else
        region:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
        region:SetTexCoord(0.5, 1.0, 0, 0.49)
    end
end





DF.iconPreviewRefreshers = {}
function DF:RefreshIconPreviews()
    local list = self.iconPreviewRefreshers
    if not list then return end
    for i = 1, #list do list[i]() end
end










DF.CHILD_ATTR = {}
for i = 1, 40 do
    DF.CHILD_ATTR[i] = "child" .. i
end
