local addonName, DF = ...








local type = type
local UnitExists = UnitExists
local UnitIsAFK = UnitIsAFK
local UnitHasVehicleUI = UnitHasVehicleUI
local UnitHasIncomingResurrection = UnitHasIncomingResurrection
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local GetPartyAssignment = GetPartyAssignment
local GetRaidRosterInfo = GetRaidRosterInfo
local IsInRaid = IsInRaid
local IsInInstance = IsInInstance
local UnitPvpClassification = UnitPvpClassification
local InCombatLockdown = InCombatLockdown
local CreateFrame = CreateFrame


local resCache = {}


local issecretvalue = issecretvalue or function() return false end
local canaccessvalue = function(v)
    return v ~= nil and not issecretvalue(v)
end





local function CreateStatusIcon(parent, size)
    local icon = CreateFrame("Frame", nil, parent)
    icon:SetSize(size or 16, size or 16)
    icon:SetFrameLevel(parent:GetFrameLevel() + 5)
    icon:Hide()
    icon:SetIgnoreParentAlpha(true)

    icon.texture = icon:CreateTexture(nil, "OVERLAY")
    icon.texture:SetAllPoints()
    icon.texture:SetDrawLayer("OVERLAY", 6)


    icon.text = icon:CreateFontString(nil, "OVERLAY")
    DF:SafeSetFont(icon.text, nil, 10, "OUTLINE")
    icon.text:SetPoint("CENTER")
    icon.text:SetTextColor(1, 1, 1, 1)
    icon.text:Hide()
    
    return icon
end






local function ShowIconAsText(icon, text, showText)
    if showText then
        icon.texture:Hide()
        icon.text:SetText(text)
        icon.text:Show()
    else
        icon.text:Hide()
        icon.texture:Show()
    end
end





function DF:CreateStatusIcons(frame)
    if not frame or not frame.contentOverlay then return end
    
    local overlay = frame.contentOverlay
    



    frame.summonIcon = CreateStatusIcon(overlay, 16)
    frame.summonIcon:SetPoint("CENTER", frame, "CENTER", 0, 0)
    DF:SetUpgradedStatusIcon(frame.summonIcon.texture, "Interface\\RaidFrame\\Raid-Icon-SummonPending")
    frame.summonIcon.text:SetTextColor(0.6, 0.2, 1, 1)
    



    frame.resurrectionIcon = CreateStatusIcon(overlay, 16)
    frame.resurrectionIcon:SetPoint("CENTER", frame, "CENTER", 0, 10)
    DF:SetUpgradedStatusIcon(frame.resurrectionIcon.texture, "Interface\\RaidFrame\\Raid-Icon-Rez")
    frame.resurrectionIcon.text:SetTextColor(0.2, 1, 0.2, 1)
    frame.resurrectionIcon.unitFrame = frame
    frame.resurrectionIcon:EnableMouse(true)





    if not InCombatLockdown() then
        if frame.resurrectionIcon.SetPropagateMouseMotion then
            frame.resurrectionIcon:SetPropagateMouseMotion(true)
        end
        if frame.resurrectionIcon.SetPropagateMouseClicks then
            frame.resurrectionIcon:SetPropagateMouseClicks(true)
        end
    end
    if frame.resurrectionIcon.SetMouseClickEnabled then
        frame.resurrectionIcon:SetMouseClickEnabled(false)
    end
    frame.resurrectionIcon:SetScript("OnEnter", function(self)
        local db = DF:GetFrameDB(self.unitFrame)
        if not db or not db.tooltipResurrectionEnabled then return end
        local unit = self.unitFrame and self.unitFrame.unit
        local state = unit and resCache[unit]



        local L = DF.L
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        GameTooltip:ClearLines()
        if state == 1 then
            GameTooltip:AddLine(L["Resurrection Incoming"], 0.2, 1, 0.2)
            GameTooltip:AddLine(L["A resurrection is being cast on this player."], 0.8, 0.8, 0.8, true)
        elseif type(state) == "number" then
            GameTooltip:AddLine(L["Resurrection Pending"], 1, 1, 0)
            GameTooltip:AddLine(L["Waiting for this player to accept the resurrection."], 0.8, 0.8, 0.8, true)
        else
            GameTooltip:AddLine(L["Resurrection"], 1, 1, 1)
        end
        GameTooltip:Show()
    end)
    frame.resurrectionIcon:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)




    frame.phasedIcon = CreateStatusIcon(overlay, 16)
    frame.phasedIcon:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
    DF:SetUpgradedStatusIcon(frame.phasedIcon.texture, "Interface\\TargetingFrame\\UI-PhasingIcon")
    frame.phasedIcon.text:SetTextColor(0.5, 0.5, 1, 1)
    



    frame.afkIcon = CreateStatusIcon(overlay, 32)
    frame.afkIcon:SetPoint("CENTER", frame, "CENTER", 0, 0)
    DF:SetUpgradedStatusIcon(frame.afkIcon.texture, "Interface\\FriendsFrame\\StatusIcon-Away")
    DF:SafeSetFont(frame.afkIcon.text, nil, 12, "OUTLINE")
    frame.afkIcon.text:SetTextColor(1, 0.5, 0, 1)

    frame.afkIcon.timerText = frame.afkIcon:CreateFontString(nil, "OVERLAY")
    DF:SafeSetFont(frame.afkIcon.timerText, nil, 10, "OUTLINE")
    frame.afkIcon.timerText:SetPoint("TOP", frame.afkIcon.text, "BOTTOM", 0, -1)
    frame.afkIcon.timerText:SetTextColor(1, 0.5, 0, 1)
    frame.afkIcon.timerText:Hide()
    



    frame.vehicleIcon = CreateStatusIcon(overlay, 16)
    frame.vehicleIcon:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
    DF:SetUpgradedStatusIcon(frame.vehicleIcon.texture, "Interface\\Vehicles\\UI-Vehicles-Raid-Icon")
    frame.vehicleIcon.text:SetTextColor(0.4, 0.8, 1, 1)
    



    frame.raidRoleIcon = CreateStatusIcon(overlay, 12)
    frame.raidRoleIcon:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 2, 2)
    frame.raidRoleIcon.text:SetTextColor(1, 1, 0, 1)





    frame.bgCarrierIcon = CreateStatusIcon(overlay, 18)



    frame.bgCarrierIcon:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
    DF:SetUpgradedStatusIcon(frame.bgCarrierIcon.texture, "Interface\\Icons\\inv_bannerpvp_03")
    frame.bgCarrierIcon.text:SetTextColor(1, 0.82, 0, 1)




    frame.combatIcon = CreateStatusIcon(overlay, 16)
    frame.combatIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)




    frame.combatIcon.texture:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
    frame.combatIcon.texture:SetTexCoord(0.5, 1.0, 0, 0.49)
end







function DF:ApplyTimerTextSettings(icon, db, prefix)
    local t = icon and icon.timerText
    if not t or not db or not prefix then return end

    local font    = db[prefix .. "TimerFont"]     or db.statusIconFont or "Fonts\\FRIZQT__.TTF"
    local size    = db[prefix .. "TimerFontSize"] or ((db.statusIconFontSize or 12) - 2)
    local outline = db[prefix .. "TimerOutline"]  or db.statusIconFontOutline or "OUTLINE"



    local cr, cg, cb, ca = t:GetTextColor()
    DF:SafeSetFont(t, font, size, outline)

    local c = db[prefix .. "TimerColor"] or db[prefix .. "TextColor"]
    if c then
        t:SetTextColor(c.r or 1, c.g or 1, c.b or 1, c.a or 1)
    else
        t:SetTextColor(cr, cg, cb, ca)
    end









    t:SetJustifyH("LEFT")













    local cur = t:GetText() or ""
    local sample = (#cur >= 8) and "00:00:00" or "00:00"
    t:SetText(sample)
    local w = t:GetStringWidth() or 0
    t:SetText(cur)
    if w <= 0 then w = size * 2.4 end


    t:SetWidth(w + 1)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", icon, "BOTTOM", (db[prefix .. "TimerX"] or 0) - w / 2, db[prefix .. "TimerY"] or -1)
end











function DF:ApplyStableTextAnchor(fs, icon)
    if not fs or not icon then return end
    fs:SetJustifyH("LEFT")
    local text = fs:GetText() or ""
    if fs._dfStableLen ~= #text then
        local w = fs:GetStringWidth()
        if w and w > 0 then
            fs._dfStableLen = #text
            fs._dfStableNudge = w / 2
        end
    end
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", icon, "CENTER", -(fs._dfStableNudge or 0), 0)
end







local function ApplyIconSettings(icon, db, prefix)
    if not icon or not db then return end
    
    local scale = db[prefix .. "Scale"] or 1
    local anchor = db[prefix .. "Anchor"] or "CENTER"
    local x = db[prefix .. "X"] or 0
    local y = db[prefix .. "Y"] or 0
    local alpha = db[prefix .. "Alpha"] or 1
    local frameLevel = db[prefix .. "FrameLevel"] or 30
    
    icon:SetScale(scale)
    icon:ClearAllPoints()

    local frame = icon:GetParent() and icon:GetParent():GetParent()
    icon:SetPoint(anchor, frame, anchor, x, y)





    if DF.GetStatusIconFadeAlpha then
        alpha = alpha * DF:GetStatusIconFadeAlpha(frame, prefix)
    end
    icon:SetAlpha(alpha)

    icon:SetFrameLevel(frame:GetFrameLevel() + frameLevel)
    



    if icon.text then
        local font = db.statusIconFont or "Fonts\\FRIZQT__.TTF"
        local fontSize = db.statusIconFontSize or 12
        local outline = db.statusIconFontOutline or "OUTLINE"



        local cr, cg, cb, ca = icon.text:GetTextColor()
        DF:SafeSetFont(icon.text, font, fontSize, outline)


        local textColor = db[prefix .. "TextColor"]
        if textColor then
            icon.text:SetTextColor(textColor.r or 1, textColor.g or 1, textColor.b or 1, 1)
        else
            icon.text:SetTextColor(cr, cg, cb, ca)
        end
    end
    

    if icon.timerText then
        DF:ApplyTimerTextSettings(icon, db, prefix)
    end
end





function DF:ApplyStatusIconSettings(icon, db, prefix)
    ApplyIconSettings(icon, db, prefix)
end
function DF:ShowStatusIconAsText(icon, text, showText)
    ShowIconAsText(icon, text, showText)
end





function DF:UpdateSummonIcon(frame)
    if not frame or not frame.unit or not frame.summonIcon then return end
    
    local db = DF:GetFrameDB(frame)
    

    if not db.summonIconEnabled then
        frame.summonIcon:Hide()
        return
    end
    

    if db.summonIconHideInCombat and DF.playerInCombat then
        frame.summonIcon:Hide()
        return
    end
    
    local unit = frame.unit
    local showIcon = false
    local texture = nil
    local statusText = nil


    if not UnitExists(unit) then
        frame.summonIcon:Hide()
        return
    end


    if not IsInGroup() then
        frame.summonIcon:Hide()
        return
    end


    if C_IncomingSummon and C_IncomingSummon.HasIncomingSummon then
        local hasSummon = nil
        pcall(function()
            hasSummon = C_IncomingSummon.HasIncomingSummon(unit)
        end)
        
        if canaccessvalue(hasSummon) and hasSummon then
            local summonStatus = nil
            pcall(function()
                summonStatus = C_IncomingSummon.IncomingSummonStatus(unit)
            end)
            
            if canaccessvalue(summonStatus) then
                if summonStatus == Enum.SummonStatus.Pending then
                    texture = "Interface\\RaidFrame\\Raid-Icon-SummonPending"
                    statusText = db.summonIconTextPending or "Summon"
                    showIcon = true
                elseif summonStatus == Enum.SummonStatus.Accepted then
                    texture = "Interface\\RaidFrame\\Raid-Icon-SummonAccepted"
                    statusText = db.summonIconTextAccepted or "Accepted"
                    showIcon = true
                elseif summonStatus == Enum.SummonStatus.Declined then
                    texture = "Interface\\RaidFrame\\Raid-Icon-SummonDeclined"
                    statusText = db.summonIconTextDeclined or "Declined"
                    showIcon = true
                end
            end
        end
    end
    
    if showIcon then
        DF:SetUpgradedStatusIcon(frame.summonIcon.texture, texture)
        ApplyIconSettings(frame.summonIcon, db, "summonIcon")
        

        ShowIconAsText(frame.summonIcon, statusText, db.summonIconShowText)
        frame.summonIcon:Show()
    else
        frame.summonIcon:Hide()
    end
end









local resTimer

local RES_ACCEPT_TIMEOUT = 60

local function ResTimerCleanup()
    local hasEntries = false
    local now = GetTime()
    for unit, value in next, resCache do
        if not (UnitExists(unit) and UnitIsDeadOrGhost(unit)) then

            resCache[unit] = nil
            local frame = DF.unitFrameMap and DF.unitFrameMap[unit]
            if frame and frame.resurrectionIcon then
                frame.resurrectionIcon:Hide()
            end
        elseif value ~= 1 and (now - value) > RES_ACCEPT_TIMEOUT then

            resCache[unit] = nil
            local frame = DF.unitFrameMap and DF.unitFrameMap[unit]
            if frame and frame.resurrectionIcon then
                frame.resurrectionIcon:Hide()
            end
        else
            hasEntries = true
        end
    end
    if not hasEntries and resTimer then
        resTimer:Cancel()
        resTimer = nil
    end
end

function DF:UpdateResurrectionIcon(frame)
    if not frame or not frame.unit or not frame.resurrectionIcon then return end
    
    local db = DF:GetFrameDB(frame)
    
    if not db.resurrectionIconEnabled then
        frame.resurrectionIcon:Hide()
        return
    end
    
    local unit = frame.unit
    

    if UnitIsDeadOrGhost(unit) then
        if UnitHasIncomingResurrection(unit) then

            if resCache[unit] ~= 1 then
                resCache[unit] = 1
                resTimer = resTimer or C_Timer.NewTicker(0.25, ResTimerCleanup)
            end
            DF:SetUpgradedStatusIcon(frame.resurrectionIcon.texture, "Interface\\RaidFrame\\Raid-Icon-Rez")
            frame.resurrectionIcon.texture:SetVertexColor(0, 1, 0, 1)
            ApplyIconSettings(frame.resurrectionIcon, db, "resurrectionIcon")





            ShowIconAsText(frame.resurrectionIcon, db.resurrectionIconTextCasting or "Res...", db.resurrectionIconShowText)
            frame.resurrectionIcon:Show()
            return
        elseif resCache[unit] == 1 then


            resCache[unit] = GetTime()
            DF:SetUpgradedStatusIcon(frame.resurrectionIcon.texture, "Interface\\RaidFrame\\Raid-Icon-Rez")
            frame.resurrectionIcon.texture:SetVertexColor(1, 1, 0, 0.75)
            ApplyIconSettings(frame.resurrectionIcon, db, "resurrectionIcon")

            ShowIconAsText(frame.resurrectionIcon, db.resurrectionIconTextCasting or "Res...", db.resurrectionIconShowText)
            frame.resurrectionIcon:Show()
            return
        elseif resCache[unit] and resCache[unit] ~= 1 then

            if (GetTime() - resCache[unit]) <= RES_ACCEPT_TIMEOUT then
                DF:SetUpgradedStatusIcon(frame.resurrectionIcon.texture, "Interface\\RaidFrame\\Raid-Icon-Rez")
                frame.resurrectionIcon.texture:SetVertexColor(1, 1, 0, 0.75)
                ApplyIconSettings(frame.resurrectionIcon, db, "resurrectionIcon")

                ShowIconAsText(frame.resurrectionIcon, db.resurrectionIconTextCasting or "Res...", db.resurrectionIconShowText)
                frame.resurrectionIcon:Show()
                return
            else
                resCache[unit] = nil
            end
        end
    else

        resCache[unit] = nil
    end
    
    frame.resurrectionIcon:Hide()
end

function DF:HasPendingResurrection(unit)
    return resCache[unit] ~= nil
end















local UnitDistanceSquared = UnitDistanceSquared
local UnitInOtherParty = UnitInOtherParty
local UnitPhaseReason = UnitPhaseReason
local UnitInPhase = UnitInPhase
local IsInInstance = IsInInstance




local phasedCache = {}
local phasedRange = {}
local phasedTicker = nil
local phasedTimerRunning = false


function DF:ResetPhasedCache(unit)
    if unit then
        phasedCache[unit] = nil
        phasedRange[unit] = nil
    end
end


function DF:WipePhasedCache()
    wipe(phasedCache)
    wipe(phasedRange)
end




local function CheckUnitPhase(unit)
    local phased = false
    



    if UnitInOtherParty then
        local ok, inOther = pcall(UnitInOtherParty, unit)
        if ok and canaccessvalue(inOther) and inOther then
            phased = -1
        end
    end
    

    if phased == false then
        if UnitPhaseReason then
            local ok, result = pcall(UnitPhaseReason, unit)
            if ok and canaccessvalue(result) and result then
                phased = result
            end
        elseif UnitInPhase then
            local ok, result = pcall(UnitInPhase, unit)
            if ok and canaccessvalue(result) and not result then
                phased = true
            end
        end
    end
    

    if phased ~= phasedCache[unit] then
        phasedCache[unit] = phased
        return true
    end
    return false
end



function DF:UpdatePhasedCacheForUnit(unit)
    if not unit then return end
    if CheckUnitPhase(unit) then

        local frame = DF.unitFrameMap and DF.unitFrameMap[unit]
        if frame and frame.phasedIcon and frame.dfEventsEnabled ~= false then
            DF:UpdatePhasedIcon(frame)
        end
    end
end




local function PhasedTimerUpdate()
    if not DF.IterateAllFrames then return end
    
    local inInstance = IsInInstance()
    
    DF:IterateAllFrames(function(frame)
        if not frame or not frame:IsShown() or not frame.unit or not frame.phasedIcon then return end
        local unit = frame.unit
        
        if inInstance then



            if CheckUnitPhase(unit) then
                DF:UpdatePhasedIcon(frame)
            end
        else





            local ok, distSq, valid = pcall(UnitDistanceSquared, unit)
            if ok and valid and canaccessvalue(distSq) then
                local inrange = distSq < 62500
                if inrange ~= phasedRange[unit] then
                    phasedRange[unit] = inrange

                    if CheckUnitPhase(unit) then
                        DF:UpdatePhasedIcon(frame)
                    end
                end
            else


                if CheckUnitPhase(unit) then
                    DF:UpdatePhasedIcon(frame)
                end
            end
        end
    end)
end


function DF:StartPhasedTimer()
    if phasedTimerRunning then return end
    phasedTicker = C_Timer.NewTicker(1, PhasedTimerUpdate)
    phasedTimerRunning = true
end



local phasedTimerStartFrame = CreateFrame("Frame")
phasedTimerStartFrame:RegisterEvent("PLAYER_LOGIN")
phasedTimerStartFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
phasedTimerStartFrame:SetScript("OnEvent", function(self, event)
    if not phasedTimerRunning and DF.StartPhasedTimer then
        DF:StartPhasedTimer()

        self:UnregisterAllEvents()
    end
end)





function DF:UpdatePhasedIcon(frame)
    if not frame or not frame.unit or not frame.phasedIcon then return end
    
    local db = DF:GetFrameDB(frame)
    

    if not db.phasedIconEnabled then
        frame.phasedIcon:Hide()
        return
    end
    

    if db.phasedIconHideInCombat and DF.playerInCombat then
        frame.phasedIcon:Hide()
        return
    end
    
    local unit = frame.unit
    



    if phasedCache[unit] == nil and UnitExists(unit) then
        CheckUnitPhase(unit)
    end
    
    local cached = phasedCache[unit]
    
    if cached then

        local isLFG = (cached == -1)
        if isLFG and db.phasedIconShowLFGEye then
            DF:SetUpgradedStatusIcon(frame.phasedIcon.texture, "Interface\\LFGFrame\\LFG-Eye")
        else
            DF:SetUpgradedStatusIcon(frame.phasedIcon.texture, "Interface\\TargetingFrame\\UI-PhasingIcon")
        end
        ApplyIconSettings(frame.phasedIcon, db, "phasedIcon")
        ShowIconAsText(frame.phasedIcon, db.phasedIconText or "Phased", db.phasedIconShowText)
        frame.phasedIcon:Show()
    else
        frame.phasedIcon:Hide()
    end
end







local afkStartTimes = {}


local afkStateCache = {}

local function GetAFKKey(unit)





    local guid = UnitGUID(unit)
    if canaccessvalue(guid) and guid then return guid end
    return unit
end





local function FormatAFKTime(seconds)
    if seconds < 3600 then
        return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
    else
        local hours = math.floor(seconds / 3600)
        local mins = math.floor((seconds % 3600) / 60)
        local secs = seconds % 60
        return string.format("%02d:%02d:%02d", hours, mins, secs)
    end
end




function DF:FormatAFKTime(seconds)
    return FormatAFKTime(seconds)
end











function DF:UpdateAFKIcon(frame, isAFKOverride)
    if not frame or not frame.unit or not frame.afkIcon then return end
    
    local db = DF:GetFrameDB(frame)
    

    if not db.afkIconEnabled then
        frame.afkIcon:Hide()
        if frame.afkIcon.timerText then frame.afkIcon.timerText:Hide() end
        return
    end
    

    if db.afkIconHideInCombat and DF.playerInCombat then
        frame.afkIcon:Hide()
        if frame.afkIcon.timerText then frame.afkIcon.timerText:Hide() end
        return
    end
    
    local unit = frame.unit
    local showIcon = false












    local afkKey = frame.dfIsTestFrame and ("test:" .. unit) or GetAFKKey(unit)
    local isAFK = nil
    if isAFKOverride ~= nil then


        isAFK = isAFKOverride and true or false
    else
        pcall(function() isAFK = UnitIsAFK(unit) end)
    end
    if canaccessvalue(isAFK) then
        afkStateCache[afkKey] = isAFK and "AFK" or false
    end

    if afkStateCache[afkKey] == "AFK" then
        if not afkStartTimes[afkKey] then
            afkStartTimes[afkKey] = GetTime()
        end
        showIcon = true
    else
        afkStartTimes[afkKey] = nil
    end

    if showIcon then
        ApplyIconSettings(frame.afkIcon, db, "afkIcon")

        local statusText = db.afkIconText or "AFK"

        do
            local showTimer = db.afkIconShowTimer ~= false


            if showTimer and afkStartTimes[afkKey] then
                local elapsed = math.floor(GetTime() - afkStartTimes[afkKey])
                local timerStr = FormatAFKTime(elapsed)

                if db.afkIconShowText then

                    statusText = statusText .. " " .. timerStr
                    if frame.afkIcon.timerText then frame.afkIcon.timerText:Hide() end
                else

                    if frame.afkIcon.timerText then
                        frame.afkIcon.timerText:SetText(timerStr)
                        frame.afkIcon.timerText:Show()
                    end
                end
            else
                if frame.afkIcon.timerText then frame.afkIcon.timerText:Hide() end
            end
        end

        ShowIconAsText(frame.afkIcon, statusText, db.afkIconShowText)
        if db.afkIconShowText and frame.afkIcon.text then
            DF:ApplyStableTextAnchor(frame.afkIcon.text, frame.afkIcon)
        end
        frame.afkIcon:Show()
    else
        frame.afkIcon:Hide()
        if frame.afkIcon.timerText then frame.afkIcon.timerText:Hide() end
    end
end






function DF:UpdateVehicleIcon(frame)
    if not frame or not frame.unit or not frame.vehicleIcon then return end
    
    local db = DF:GetFrameDB(frame)
    

    if not db.vehicleIconEnabled then
        frame.vehicleIcon:Hide()
        return
    end
    

    if db.vehicleIconHideInCombat and DF.playerInCombat then
        frame.vehicleIcon:Hide()
        return
    end
    
    local unit = frame.unit
    local showIcon = false
    

    local hasVehicle = nil
    pcall(function()
        hasVehicle = UnitHasVehicleUI(unit)
    end)
    
    if canaccessvalue(hasVehicle) and hasVehicle then
        showIcon = true
    end
    
    if showIcon then
        ApplyIconSettings(frame.vehicleIcon, db, "vehicleIcon")
        ShowIconAsText(frame.vehicleIcon, db.vehicleIconText or "Vehicle", db.vehicleIconShowText)
        frame.vehicleIcon:Show()
    else
        frame.vehicleIcon:Hide()
    end
end






function DF:UpdateRaidRoleIcon(frame)
    if not frame or not frame.unit or not frame.raidRoleIcon then return end
    
    local db = DF:GetFrameDB(frame)
    

    if not db.raidRoleIconEnabled then
        frame.raidRoleIcon:Hide()
        return
    end
    





    if db.raidRoleIconHideInCombat and DF.playerInCombat then
        frame.raidRoleIcon:Hide()
        return
    end
    
    local unit = frame.unit
    local showIcon = false
    local role = nil
    

    if IsInRaid() then

        for i = 1, 40 do
            local raidUnit = "raid" .. i
            if UnitExists(raidUnit) then
                local isSameUnit = nil
                pcall(function()

                    isSameUnit = (raidUnit == unit)
                end)
                
                if isSameUnit then
                    local _, _, _, _, _, _, _, _, _, raidRole = GetRaidRosterInfo(i)
                    if raidRole == "MAINTANK" and db.raidRoleIconShowTank then
                        role = "MAINTANK"
                        showIcon = true
                    elseif raidRole == "MAINASSIST" and db.raidRoleIconShowAssist then
                        role = "MAINASSIST"
                        showIcon = true
                    end
                    break
                end
            end
        end
    else

        if GetPartyAssignment then
            local isTank = nil
            local isAssist = nil
            pcall(function()
                isTank = GetPartyAssignment("MAINTANK", unit)
                isAssist = GetPartyAssignment("MAINASSIST", unit)
            end)
            
            if canaccessvalue(isTank) and isTank and db.raidRoleIconShowTank then
                role = "MAINTANK"
                showIcon = true
            elseif canaccessvalue(isAssist) and isAssist and db.raidRoleIconShowAssist then
                role = "MAINASSIST"
                showIcon = true
            end
        end
    end
    
    if showIcon and role then
        local statusText = nil
        if role == "MAINTANK" then
            DF:SetUpgradedStatusIcon(frame.raidRoleIcon.texture, "Interface\\GroupFrame\\UI-Group-MainTankIcon")
            statusText = db.raidRoleIconTextTank or "MT"
        else
            DF:SetUpgradedStatusIcon(frame.raidRoleIcon.texture, "Interface\\GroupFrame\\UI-Group-MainAssistIcon")
            statusText = db.raidRoleIconTextAssist or "MA"
        end
        ApplyIconSettings(frame.raidRoleIcon, db, "raidRoleIcon")
        ShowIconAsText(frame.raidRoleIcon, statusText, db.raidRoleIconShowText)
        frame.raidRoleIcon:Show()
    else
        frame.raidRoleIcon:Hide()
    end
end












DF.PVP_CARRIER_TEXTURES = {
    [0]  = "Interface\\Icons\\inv_bannerpvp_01",
    [1]  = "Interface\\Icons\\inv_bannerpvp_02",
    [2]  = "Interface\\Icons\\inv_bannerpvp_03",
    [7]  = 1119885,
    [8]  = 1119886,
    [9]  = 1119887,
    [10] = 1119887,
}

function DF:UpdateBGCarrierIcon(frame)
    if not frame or not frame.unit or not frame.bgCarrierIcon then return end

    local db = DF:GetFrameDB(frame)
    if not db or not db.bgCarrierIconEnabled then
        frame.bgCarrierIcon:Hide()
        return
    end

    local unit = frame.unit
    if not UnitExists(unit) or not UnitPvpClassification then
        frame.bgCarrierIcon:Hide()
        return
    end

    local classification
    pcall(function() classification = UnitPvpClassification(unit) end)


    if not canaccessvalue(classification) or type(classification) ~= "number" then
        frame.bgCarrierIcon:Hide()
        return
    end

    local texture = DF.PVP_CARRIER_TEXTURES[classification]
    if not texture then
        frame.bgCarrierIcon:Hide()
        return
    end

    DF:SetUpgradedStatusIcon(frame.bgCarrierIcon.texture, texture)
    ApplyIconSettings(frame.bgCarrierIcon, db, "bgCarrierIcon")
    ShowIconAsText(frame.bgCarrierIcon, db.bgCarrierIconText or "FC", db.bgCarrierIconShowText)
    frame.bgCarrierIcon:Show()
end




function DF:UpdateCombatIcon(frame)
    if not frame or not frame.unit or not frame.combatIcon then return end

    local db = DF:GetFrameDB(frame)
    if not db or not db.combatIconEnabled then
        frame.combatIcon:Hide()
        return
    end

    local unit = frame.unit
    if not UnitExists(unit) or not UnitAffectingCombat then
        frame.combatIcon:Hide()
        return
    end

    local inCombat
    pcall(function() inCombat = UnitAffectingCombat(unit) end)


    if not canaccessvalue(inCombat) or not inCombat then
        frame.combatIcon:Hide()
        return
    end

    ApplyIconSettings(frame.combatIcon, db, "combatIcon")
    frame.combatIcon:Show()
end





function DF:UpdateAllStatusIcons(frame)
    if not frame then return end

    DF:UpdateSummonIcon(frame)
    DF:UpdateResurrectionIcon(frame)
    DF:UpdatePhasedIcon(frame)
    DF:UpdateAFKIcon(frame)
    DF:UpdateVehicleIcon(frame)
    DF:UpdateRaidRoleIcon(frame)
    DF:UpdateBGCarrierIcon(frame)
    DF:UpdateCombatIcon(frame)
end





function DF:UpdateAllFramesStatusIcons()





    if DF.IterateAllFrames then
        DF:IterateAllFrames(function(frame)
            if frame.unit then
                DF:UpdateAllStatusIcons(frame)
            end
        end)
    end


    if DF.testMode or DF.raidTestMode then
        DF:RefreshTestFrames()
    end
end










function DF:UpdateAllCombatGatedIcons()
    local function regate(frame)
        if not frame or not frame.unit then return end
        if DF.UpdateRoleIcon then DF:UpdateRoleIcon(frame, "CombatTransition") end
        if DF.UpdateLeaderIcon then DF:UpdateLeaderIcon(frame) end
        if DF.UpdateRaidTargetIcon then DF:UpdateRaidTargetIcon(frame) end
        if DF.UpdateReadyCheckIcon then DF:UpdateReadyCheckIcon(frame) end
        if DF.UpdatePingIcon then DF:UpdatePingIcon(frame) end

        if DF.UpdateAllStatusIcons then DF:UpdateAllStatusIcons(frame) end
    end
    if DF.IterateAllFrames then DF:IterateAllFrames(regate) end




    if DF.IteratePinnedFrames then DF.IteratePinnedFrames(regate) end
end





local afkTickerFrame = CreateFrame("Frame")
local afkTickerInterval = 1.0
local afkTickerElapsed = 0

afkTickerFrame:SetScript("OnUpdate", function(self, elapsed)
    afkTickerElapsed = afkTickerElapsed + elapsed
    if afkTickerElapsed < afkTickerInterval then return end
    afkTickerElapsed = 0
    

    local partyDb = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    






    local partyTimerEnabled = partyDb and partyDb.afkIconEnabled and partyDb.afkIconShowTimer ~= false
    local raidTimerEnabled = raidDb and raidDb.afkIconEnabled and raidDb.afkIconShowTimer ~= false
    
    if not partyTimerEnabled and not raidTimerEnabled then return end
    







    local function tickAFK(frame, skipHidden)
        if not frame.unit or not frame.afkIcon then return end
        if skipHidden and not frame.afkIcon:IsShown() then return end
        local db = DF:GetFrameDB(frame)
        if not db then return end
        local isParty = not frame.isRaidFrame
        if (isParty and partyTimerEnabled) or (not isParty and raidTimerEnabled) then
            DF:UpdateAFKIcon(frame)
        end
    end

    if DF.IterateAllFrames then
        DF:IterateAllFrames(function(f) tickAFK(f, true) end)
    end


    if DF.IteratePinnedFrames then
        DF.IteratePinnedFrames(function(f) tickAFK(f, false) end)
    end


    if DF.testMode then
        for i = 0, 4 do
            local frame = DF.testPartyFrames and DF.testPartyFrames[i]
            if frame and frame.afkIcon and frame.afkIcon:IsShown() then
                local testData = DF:GetTestUnitData(i)
                if testData and testData.isAFK then
                    DF:UpdateTestStatusIcons(frame, testData)
                end
            end
        end
    end
    
    if DF.raidTestMode then
        for i = 1, 40 do
            local frame = DF.testRaidFrames and DF.testRaidFrames[i]
            if frame and frame.afkIcon and frame.afkIcon:IsShown() then
                local testData = DF:GetTestUnitData(i, true)
                if testData and testData.isAFK then
                    DF:UpdateTestStatusIcons(frame, testData)
                end
            end
        end
    end





    if DF.PinnedFrames and DF.PinnedFrames.IsTestModeActive and DF.PinnedFrames:IsTestModeActive() then
        local pools = DF.PinnedFrames.testFrames
        if pools then
            for setIndex = 1, (DF.PinnedFrames.MAX_SETS or 4) do
                local pool = pools[setIndex]
                if pool then
                    for i = 1, #pool do
                        local frame = pool[i]
                        if frame and frame.dfTestIndex and frame.afkIcon and frame.afkIcon:IsShown() then
                            local testData = DF:GetTestUnitData(frame.dfTestIndex, frame.isRaidFrame, frame.isPinnedBossFrame)
                            if testData and testData.isAFK then
                                DF:UpdateTestStatusIcons(frame, testData)
                            end
                        end
                    end
                end
            end
        end
    end
end)







local bgCarrierTickerFrame = CreateFrame("Frame")
local bgCarrierInterval = 0.5
local bgCarrierElapsed = 0

bgCarrierTickerFrame:SetScript("OnUpdate", function(self, elapsed)
    bgCarrierElapsed = bgCarrierElapsed + elapsed
    if bgCarrierElapsed < bgCarrierInterval then return end
    bgCarrierElapsed = 0


    local inInstance, instanceType = IsInInstance()
    if not inInstance or (instanceType ~= "pvp" and instanceType ~= "arena") then return end

    local partyDb = DF:GetDB()
    local raidDb = DF:GetRaidDB()
    local partyEnabled = partyDb and partyDb.bgCarrierIconEnabled
    local raidEnabled = raidDb and raidDb.bgCarrierIconEnabled
    if not partyEnabled and not raidEnabled then return end

    if DF.IterateAllFrames then
        DF:IterateAllFrames(function(frame)
            if not frame.unit or not frame.bgCarrierIcon then return end
            local isParty = not frame.isRaidFrame
            if (isParty and partyEnabled) or (not isParty and raidEnabled) then
                DF:UpdateBGCarrierIcon(frame)
            end
        end)
    end
end)
