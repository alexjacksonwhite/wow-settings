local addonName, DF = ...




























local pairs, ipairs, wipe = pairs, ipairs, wipe
local GetTime = GetTime
local UnitExists = UnitExists
local UnitIsUnit = UnitIsUnit
local UnitCastingInfo = UnitCastingInfo
local UnitChannelInfo = UnitChannelInfo
local UnitCastingDuration = UnitCastingDuration
local UnitChannelDuration = UnitChannelDuration
local UnitCanAttack = UnitCanAttack
local C_Spell = C_Spell
local C_CVar = C_CVar




local activeCasters = {}















local personalContainer = nil
local personalIcons = {}
local personalActiveSpells = {}



local castHistory = {}
local MAX_HISTORY = 50


local eventFrame = CreateFrame("Frame")
eventFrame:Hide()










local function GetContentType()
    local inInstance, instanceType = IsInInstance()
    
    if not inInstance then
        return "openworld"
    end
    
    if instanceType == "party" then
        return "dungeon"
    elseif instanceType == "raid" then
        return "raid"
    elseif instanceType == "arena" then
        return "arena"
    elseif instanceType == "pvp" then
        return "battleground"
    elseif instanceType == "scenario" then
        return "dungeon"
    end
    
    return "openworld"
end




local function ShouldShowPersonalTargetedSpells(db)
    if not db.personalTargetedSpellEnabled then
        return false, "Personal Targeted Spells is off in settings"
    end

    local contentType = GetContentType()

    local allowed, key
    if contentType == "openworld" then
        allowed, key = db.personalTargetedSpellInOpenWorld ~= false, "Open World"
    elseif contentType == "dungeon" then
        allowed, key = db.personalTargetedSpellInDungeons ~= false, "Dungeons"
    elseif contentType == "raid" then
        allowed, key = db.personalTargetedSpellInRaids ~= false, "Raids"
    elseif contentType == "arena" then
        allowed, key = db.personalTargetedSpellInArena ~= false, "Arena"
    elseif contentType == "battleground" then
        allowed, key = db.personalTargetedSpellInBattlegrounds ~= false, "Battlegrounds"
    else
        return true
    end
    if not allowed then
        return false, "content-type checkbox for " .. key .. " is off"
    end
    return true
end









local function GetPersonalDB()
    return (IsInRaid() or DF.raidTestMode) and DF:GetRaidDB() or DF:GetDB()
end




function DF:GetPersonalTargetedDB()
    return GetPersonalDB()
end












local function IsValidCasterUnit(unit)
    if not unit then return false end
    

    if string.find(unit, "nameplate") then
        return true
    end
    
    return false
end



local function GetEnemyUnits()
    local units = {}
    

    for i = 1, 40 do
        local unit = "nameplate" .. i
        if UnitExists(unit) then
            table.insert(units, unit)
        end
    end
    
    return units
end






local function ProcessCastInternal(casterUnit, isChannel)
    if not casterUnit or not UnitExists(casterUnit) then return end
    





    if not IsValidCasterUnit(casterUnit) then return end
    

    if not UnitCanAttack("player", casterUnit) then return end
    

    local name, displayName, texture, startTimeMS, endTimeMS, isTradeSkill, castID, notInterruptible, spellID
    local durationObject
    
    if isChannel then
        name, displayName, texture, startTimeMS, endTimeMS, isTradeSkill, notInterruptible, spellID = UnitChannelInfo(casterUnit)
        durationObject = UnitChannelDuration(casterUnit)
    else
        name, displayName, texture, startTimeMS, endTimeMS, isTradeSkill, castID, notInterruptible, spellID = UnitCastingInfo(casterUnit)
        durationObject = UnitCastingDuration(casterUnit)
    end
    

    if not name or not durationObject then return end
    

    local startTime = GetTime()
    

    

    activeCasters[casterUnit] = {
        startTime = startTime,
        spellID = spellID,
        isChannel = isChannel
    }
    
















    local personalOk, personalWhy = ShouldShowPersonalTargetedSpells(GetPersonalDB())
    if personalOk and UnitShouldDisplaySpellTargetName
        and not UnitShouldDisplaySpellTargetName(casterUnit) then
        personalOk, personalWhy = false, "cast has no target"
    end
    if personalOk then
        if DF.DebugActive and DF:DebugActive("PERSONALTARGET") then
            DF:Debug("PERSONALTARGET", "pickup %s (channel=%s)", casterUnit, isChannel and "y" or "n")
        end

        DF:ShowPersonalTargetedSpellIcon(casterUnit, casterUnit, spellID, texture, durationObject, isChannel, startTime)
    elseif DF.DebugActive and DF:DebugActive("PERSONALTARGET") then
        DF:Debug("PERSONALTARGET", "skip %s: %s", casterUnit, personalWhy)
    end
    


    
    local entryID = tostring(GetTime()) .. "_" .. tostring(casterUnit or "unknown") .. "_" .. tostring(math.random(10000))
    

    if not DF.castHistorySecrets then
        DF.castHistorySecrets = {}
    end
    
    local secrets = {
        targets = {},
        isImportant = nil,
    }
    


    secrets.targets["player"] = UnitIsUnit(casterUnit .. "target", "player")





    

    if C_Spell and C_Spell.IsSpellImportant and spellID then
        secrets.isImportant = C_Spell.IsSpellImportant(spellID)
    end
    
    DF.castHistorySecrets[entryID] = secrets
    

    local targetNames = {}
    targetNames["player"] = UnitName("player")
    for i = 1, 4 do
        local unit = "party" .. i
        if UnitExists(unit) then
            targetNames[unit] = UnitName(unit)
        end
    end
    
    local historyEntry = {
        entryID = entryID,
        spellID = spellID,
        name = name,
        texture = texture,
        timestamp = GetTime(),
        isChannel = isChannel,
        casterUnit = casterUnit,
        casterName = UnitName(casterUnit),
        targetNames = targetNames,
        interrupted = false,
    }
    
    table.insert(castHistory, 1, historyEntry)
    

    while #castHistory > MAX_HISTORY do
        local removed = table.remove(castHistory)
        if removed and removed.entryID then
            DF.castHistorySecrets[removed.entryID] = nil
        end
    end
end







local CAST_PROCESS_DELAY = 0.2

local function ProcessCast(casterUnit, isChannel)
    if not casterUnit then return end
    if not IsValidCasterUnit(casterUnit) then return end
    
    C_Timer.After(CAST_PROCESS_DELAY, function()





        local function endedEarly()
            if DF.DebugActive and DF:DebugActive("PERSONALTARGET") then
                DF:Debug("PERSONALTARGET", "drop %s: cast ended inside the 0.2s pickup delay", casterUnit)
            end
        end
        if isChannel then
            if not UnitChannelInfo(casterUnit) then endedEarly() return end
        else
            if not UnitCastingInfo(casterUnit) then endedEarly() return end
        end

        ProcessCastInternal(casterUnit, isChannel)
    end)
end


local function HandleTargetChange(casterUnit)
    if not casterUnit or not UnitExists(casterUnit) then return end
    if not IsValidCasterUnit(casterUnit) then return end
    if not UnitCanAttack("player", casterUnit) then return end
    

    if not activeCasters[casterUnit] then return end
    
    local db = GetPersonalDB()





    if db.personalTargetedSpellEnabled then
        local iconIndex = personalActiveSpells[casterUnit]
        if iconIndex then
            local icon = personalIcons[iconIndex]
            if icon and icon.isActive and not icon.isInterrupted then
                local isTargetingPlayer = UnitIsUnit(casterUnit .. "target", "player")
                icon:SetAlphaFromBoolean(isTargetingPlayer, 1, 0)
            end
        end
    end
end


local function HandleCastStop(casterUnit, wasInterrupted)
    if not casterUnit then return end
    if not IsValidCasterUnit(casterUnit) then return end
    


    if wasInterrupted then
        local casterInfo = activeCasters[casterUnit]
        if casterInfo then

            for _, entry in ipairs(castHistory) do
                if entry.casterUnit == casterUnit and entry.timestamp == casterInfo.startTime and not entry.interrupted then
                    entry.interrupted = true
                    break
                end
            end
        end
    end
    




    activeCasters[casterUnit] = nil


    if GetPersonalDB().personalTargetedSpellEnabled then
        if wasInterrupted and GetPersonalDB().personalTargetedSpellShowInterrupted then

            DF:HidePersonalTargetedSpellIcon(casterUnit, false)
        else
            DF:HidePersonalTargetedSpellIcon(casterUnit, true)
        end
    end
end






local function ScanAllEnemyCasts()
    local enemyUnits = GetEnemyUnits()
    
    for _, unit in ipairs(enemyUnits) do
        if UnitExists(unit) then

            local castName = UnitCastingInfo(unit)
            if castName then
                ProcessCast(unit, false)
            else

                local channelName = UnitChannelInfo(unit)
                if channelName then
                    ProcessCast(unit, true)
                end
            end
        end
    end
end





local function OnEvent(self, event, unit, ...)



    if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_EMPOWER_START" then
        ProcessCast(unit, false)
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        ProcessCast(unit, true)
    elseif event == "UNIT_SPELLCAST_INTERRUPTED" then
        HandleCastStop(unit, true)
    elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_FAILED" or
           event == "UNIT_SPELLCAST_FAILED_QUIET" or
           event == "UNIT_SPELLCAST_SUCCEEDED" or
           event == "UNIT_SPELLCAST_CHANNEL_STOP" or event == "UNIT_SPELLCAST_EMPOWER_STOP" then
        HandleCastStop(unit, false)
    elseif event == "UNIT_TARGET" then

        HandleTargetChange(unit)
    elseif event == "NAME_PLATE_UNIT_ADDED" then

        local castName = UnitCastingInfo(unit)
        if castName then
            ProcessCast(unit, false)
        else
            local channelName = UnitChannelInfo(unit)
            if channelName then
                ProcessCast(unit, true)
            end
        end
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        HandleCastStop(unit, false)
    elseif event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED" then
        ScanAllEnemyCasts()
    end













    if event == "UNIT_SPELLCAST_START"
       or event == "UNIT_SPELLCAST_CHANNEL_START"
       or event == "UNIT_SPELLCAST_EMPOWER_START" then
        if DF._TargetedListProcessCastStart then
            DF._TargetedListProcessCastStart(unit, event, ...)
        end
    elseif event == "NAME_PLATE_UNIT_ADDED" then




        if DF._TargetedListPickupInProgressCast then
            DF._TargetedListPickupInProgressCast(unit)
        end
    elseif event == "UNIT_SPELLCAST_STOP"
           or event == "UNIT_SPELLCAST_FAILED"
           or event == "UNIT_SPELLCAST_FAILED_QUIET"
           or event == "UNIT_SPELLCAST_SUCCEEDED"
           or event == "UNIT_SPELLCAST_INTERRUPTED"
           or event == "UNIT_SPELLCAST_CHANNEL_STOP"
           or event == "UNIT_SPELLCAST_EMPOWER_STOP"
           or event == "NAME_PLATE_UNIT_REMOVED" then
        if DF._TargetedListOnCastStop then
            DF._TargetedListOnCastStop(unit, event, ...)
        end
    elseif event == "UNIT_SPELLCAST_DELAYED"
           or event == "UNIT_SPELLCAST_CHANNEL_UPDATE"
           or event == "UNIT_SPELLCAST_EMPOWER_UPDATE" then




        if DF._TargetedListOnCastUpdate then
            DF._TargetedListOnCastUpdate(unit, event, ...)
        end
    elseif event == "UNIT_SPELLCAST_INTERRUPTIBLE" then
        if DF._TargetedListOnInterruptibilityChange then
            DF._TargetedListOnInterruptibilityChange(unit, true)
        end
    elseif event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" then
        if DF._TargetedListOnInterruptibilityChange then
            DF._TargetedListOnInterruptibilityChange(unit, false)
        end
    elseif event == "UNIT_TARGET" then





        if DF._TargetedListOnTargetChange then
            DF._TargetedListOnTargetChange(unit)
        end
    elseif event == "LOADING_SCREEN_DISABLED"
           or event == "ZONE_CHANGED_NEW_AREA"
           or event == "UPDATE_INSTANCE_INFO" then


        if DF._TargetedListValidateAll then
            DF._TargetedListValidateAll()
        end
    elseif event == "CVAR_UPDATE" then

        local cvar = ...
        if cvar == "nameplateShowEnemies" then
            local val = C_CVar and C_CVar.GetCVar and C_CVar.GetCVar("nameplateShowEnemies")
            if val == "0" then
                if DF._TargetedListReleaseAllBars then
                    DF._TargetedListReleaseAllBars()
                end
            end
        end
    end
end

eventFrame:SetScript("OnEvent", OnEvent)

















function DF:SetNameplateOffscreen(enabled)
    if C_CVar and C_CVar.SetCVar then
        C_CVar.SetCVar("nameplateShowOffscreen", enabled and "1" or "0")
    end
end

function DF:GetNameplateOffscreen()
    if C_CVar and C_CVar.GetCVarBool then
        return C_CVar.GetCVarBool("nameplateShowOffscreen")
    end
    return false
end








local function RegisterTargetedSpellEvents()
    eventFrame:RegisterEvent("UNIT_SPELLCAST_START")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_STOP")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_FAILED")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_FAILED_QUIET")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_EMPOWER_START")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_EMPOWER_STOP")




    eventFrame:RegisterEvent("UNIT_SPELLCAST_DELAYED")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_UPDATE")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_EMPOWER_UPDATE")

    eventFrame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTIBLE")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_NOT_INTERRUPTIBLE")
    eventFrame:RegisterEvent("UNIT_TARGET")
    eventFrame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    eventFrame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
    eventFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")

    eventFrame:RegisterEvent("LOADING_SCREEN_DISABLED")
    eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    eventFrame:RegisterEvent("UPDATE_INSTANCE_INFO")

    eventFrame:RegisterEvent("CVAR_UPDATE")




    eventFrame:Show()
end





local function NeedsCastEvents()
    if not DF.db then return false end
    local function modeNeeds(modeDb)
        if not modeDb then return false end
        return modeDb.personalTargetedSpellEnabled and true or false
    end
    if modeNeeds(DF.db.party) or modeNeeds(DF.db.raid) then return true end

    if DF.TargetedListNeedsCastEvents and DF:TargetedListNeedsCastEvents() then
        return true
    end
    return false
end













function DF:UpdateTargetedSpellEventRegistration()
    local needed = NeedsCastEvents()
    if DF.DebugActive and DF:DebugActive("PERSONALTARGET") then
        DF:Debug("PERSONALTARGET", "cast events %s (db=%s, personal party=%s raid=%s, list=%s)",
            needed and "REGISTERED" or "unregistered",
            DF.db and "y" or "NO",
            (DF.db and DF.db.party and DF.db.party.personalTargetedSpellEnabled) and "y" or "n",
            (DF.db and DF.db.raid and DF.db.raid.personalTargetedSpellEnabled) and "y" or "n",
            (DF.db and DF.db.party and DF.db.party.targetedListEnabled) and "y" or "n")
    end
    if needed then
        RegisterTargetedSpellEvents()
    else
        eventFrame:UnregisterAllEvents()
        eventFrame:Hide()
        wipe(activeCasters)
    end
end









local function GetPersonalMoverSize()
    local db = GetPersonalDB()
    local iconSize = db.personalTargetedSpellSize or 40
    local scale = db.personalTargetedSpellScale or 1.0
    local maxIcons = db.personalTargetedSpellMaxIcons or 5
    local spacing = db.personalTargetedSpellSpacing or 4
    local growthDirection = db.personalTargetedSpellGrowth or "RIGHT"
    
    local scaledSize = iconSize * scale
    local scaledSpacing = spacing * scale
    
    local width, height
    if growthDirection == "LEFT" or growthDirection == "RIGHT" or growthDirection == "CENTER_H" then
        width = maxIcons * scaledSize + (maxIcons - 1) * scaledSpacing
        height = scaledSize
    else
        width = scaledSize
        height = maxIcons * scaledSize + (maxIcons - 1) * scaledSpacing
    end
    
    return math.max(width, 50), math.max(height, 50)
end






local function GetPersonalContainerPoint(x, y)
    local db = GetPersonalDB()
    local iconSize = db.personalTargetedSpellSize or 40
    local scale = db.personalTargetedSpellScale or 1.0
    local maxIcons = db.personalTargetedSpellMaxIcons or 5
    local spacing = db.personalTargetedSpellSpacing or 4
    local growthDirection = db.personalTargetedSpellGrowth or "RIGHT"

    local scaledSize = iconSize * scale
    local scaledSpacing = spacing * scale
    local halfBlock = (maxIcons - 1) / 2 * (scaledSize + scaledSpacing)

    local cx, cy = x, y
    if growthDirection == "RIGHT" then
        cx = x - halfBlock
    elseif growthDirection == "LEFT" then
        cx = x + halfBlock
    elseif growthDirection == "UP" then
        cy = y - halfBlock
    elseif growthDirection == "DOWN" then
        cy = y + halfBlock

    end
    return cx, cy
end


local function CreatePersonalContainer()
    if personalContainer then return personalContainer end

    local db = GetPersonalDB()
    local x = db.personalTargetedSpellX or 0
    local y = db.personalTargetedSpellY or -150

    local container = CreateFrame("Frame", "DandersFramesPersonalTargetedSpells", UIParent)
    local w, h = GetPersonalMoverSize()
    container:SetSize(w, h)
    local cx, cy = GetPersonalContainerPoint(x, y)
    container:SetPoint("CENTER", UIParent, "CENTER", cx, cy)
    container:SetFrameStrata("HIGH")
    container:Hide()
    container:EnableMouse(false)
    container:SetHitRectInsets(10000, 10000, 10000, 10000)
    
    personalContainer = container



    return container
end


local function CreatePersonalIcon(index)
    CreatePersonalContainer()
    
    local icon = CreateFrame("Frame", nil, personalContainer)
    icon:SetSize(40, 40)
    icon:Hide()
    icon.index = index
    icon:EnableMouse(false)
    icon:SetHitRectInsets(10000, 10000, 10000, 10000)
    

    local importanceFilterFrame = CreateFrame("Frame", nil, icon)
    importanceFilterFrame:SetAllPoints()
    importanceFilterFrame:EnableMouse(false)
    importanceFilterFrame:SetHitRectInsets(10000, 10000, 10000, 10000)
    icon.importanceFilterFrame = importanceFilterFrame
    

    local iconFrame = CreateFrame("Frame", nil, importanceFilterFrame)
    iconFrame:SetAllPoints()
    iconFrame:EnableMouse(false)
    iconFrame:SetHitRectInsets(10000, 10000, 10000, 10000)
    icon.iconFrame = iconFrame
    


    icon.border = DF.Border:New(iconFrame)
    

    local highlightFrame = CreateFrame("Frame", nil, iconFrame)
    highlightFrame:SetPoint("TOPLEFT", -5, 5)
    highlightFrame:SetPoint("BOTTOMRIGHT", 5, -5)
    highlightFrame:SetFrameLevel(iconFrame:GetFrameLevel() + 5)
    highlightFrame:Hide()
    highlightFrame:EnableMouse(false)
    highlightFrame:SetHitRectInsets(10000, 10000, 10000, 10000)
    icon.highlightFrame = highlightFrame

    icon.highlightBorder = DF.Border:New(highlightFrame)






    local defBorderSize = 2
    local texture = iconFrame:CreateTexture(nil, "ARTWORK")
    texture:SetPoint("TOPLEFT", defBorderSize, -defBorderSize)
    texture:SetPoint("BOTTOMRIGHT", -defBorderSize, defBorderSize)
    texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon.texture = texture
    icon.icon = texture
    

    local cooldown = CreateFrame("Cooldown", nil, iconFrame, "CooldownFrameTemplate")
    cooldown:SetPoint("TOPLEFT", texture, "TOPLEFT", 0, 0)
    cooldown:SetPoint("BOTTOMRIGHT", texture, "BOTTOMRIGHT", 0, 0)
    cooldown:SetDrawEdge(false)
    cooldown:SetDrawBling(false)
    cooldown:SetDrawSwipe(true)
    cooldown:SetReverse(true)
    cooldown:SetHideCountdownNumbers(true)
    cooldown:EnableMouse(false)
    cooldown:SetHitRectInsets(10000, 10000, 10000, 10000)
    icon.cooldown = cooldown
    

    local textOverlay = CreateFrame("Frame", nil, iconFrame)
    textOverlay:SetAllPoints()
    textOverlay:SetFrameLevel(cooldown:GetFrameLevel() + 5)
    textOverlay:EnableMouse(false)
    textOverlay:SetHitRectInsets(10000, 10000, 10000, 10000)
    icon.textOverlay = textOverlay
    

    local durationText = textOverlay:CreateFontString(nil, "OVERLAY")
    DF.GUI:SetSettingsFont(durationText, 12, "OUTLINE")
    durationText:SetPoint("CENTER", iconFrame, "CENTER", 0, 0)
    durationText:SetTextColor(1, 1, 1, 1)
    icon.durationText = durationText
    

    local interruptOverlay = CreateFrame("Frame", nil, iconFrame)
    interruptOverlay:SetAllPoints()
    interruptOverlay:SetFrameLevel(cooldown:GetFrameLevel() + 10)
    interruptOverlay:Hide()
    interruptOverlay:EnableMouse(false)
    interruptOverlay:SetHitRectInsets(10000, 10000, 10000, 10000)
    icon.interruptOverlay = interruptOverlay
    
    local interruptTint = interruptOverlay:CreateTexture(nil, "OVERLAY")
    interruptTint:SetAllPoints()
    interruptTint:SetColorTexture(1, 0, 0, 0.5)
    icon.interruptTint = interruptTint
    
    local interruptX = interruptOverlay:CreateFontString(nil, "OVERLAY")
    DF.GUI:SetSettingsFont(interruptX, 20, "OUTLINE")
    interruptX:SetPoint("CENTER", iconFrame, "CENTER", 0, 0)
    interruptX:SetText("X")
    interruptX:SetTextColor(1, 0, 0, 1)
    icon.interruptX = interruptX
    

    local durationThrottle = 0
    icon:SetScript("OnUpdate", function(self, elapsed)
        if not self.isActive then return end
        

        if self.isTestIcon then

            durationThrottle = durationThrottle + elapsed
            if durationThrottle < 0.1 then return end
            durationThrottle = 0
            

            if self.testTimeRemaining and self.durationText and self.durationText:IsShown() then
                self.testTimeRemaining = self.testTimeRemaining - elapsed * 10
                if self.testTimeRemaining < 0 then self.testTimeRemaining = 3.0 end
                self.durationText:SetFormattedText("%.1f", self.testTimeRemaining)
            end
            return
        end
        

        if self.isInterrupted then
            self.interruptTimer = (self.interruptTimer or 0) + elapsed
            local db = GetPersonalDB()
            local duration = db.personalTargetedSpellInterruptedDuration or 0.5
            
            if self.interruptTimer >= duration then
                DF:HidePersonalTargetedSpellIcon(self.casterKey, true, true)
            end
            return
        end
        

        durationThrottle = durationThrottle + elapsed
        if durationThrottle < 0.1 then return end
        durationThrottle = 0
        


        if self.durationObject and self.durationText and self.durationText:IsShown() then






            if self.durationObject.IsActive and self.durationText.SetAlphaFromBoolean then
                self.durationText:SetAlphaFromBoolean(self.durationObject:IsActive(), 1, 0)
            end
            local ok, remaining = pcall(self.durationObject.GetRemainingDuration, self.durationObject)






            if ok then
                self.durationText:SetFormattedText("%.1f", remaining)
                if self.durationColor then
                    self.durationText:SetTextColor(self.durationColor.r, self.durationColor.g, self.durationColor.b, 1)
                end
            end
        end
        


    end)
    
    return icon
end


local function GetPersonalIcon(index)
    if not personalIcons[index] then
        personalIcons[index] = CreatePersonalIcon(index)
    end
    return personalIcons[index]
end









local function ApplyPersonalIconSettings(icon, db, spellID, importantOverride)


    local borderSize = db.personalTargetedSpellBorderSize or 2
    local showBorder = db.personalTargetedSpellShowBorder ~= false
    local showSwipe = db.personalTargetedSpellShowSwipe ~= false
    local showDuration = db.personalTargetedSpellShowDuration ~= false
    local durationFont = db.personalTargetedSpellDurationFont or "Fonts\\FRIZQT__.TTF"
    local durationScale = db.personalTargetedSpellDurationScale or 1.2
    local durationOutline = db.personalTargetedSpellDurationOutline or "OUTLINE"
    local durationX = db.personalTargetedSpellDurationX or 0
    local durationY = db.personalTargetedSpellDurationY or 0
    local durationColor = db.personalTargetedSpellDurationColor or {r = 1, g = 1, b = 1}
    local highlightImportant = db.personalTargetedSpellHighlightImportant ~= false


    local importantOnly = db.personalTargetedSpellImportantOnly
    
    if durationOutline == "NONE" then durationOutline = "" end
    

    if db.pixelPerfect then
        borderSize = DF:PixelPerfect(borderSize)
    end
    
    icon.durationColor = durationColor
    

    if icon.importanceFilterFrame then
        if importantOnly and spellID then
            if importantOverride ~= nil then
                icon.importanceFilterFrame:SetAlpha(importantOverride and 1 or 0)
            else
                icon.importanceFilterFrame:SetAlphaFromBoolean(C_Spell.IsSpellImportant(spellID))
            end
        else
            icon.importanceFilterFrame:SetAlpha(1)
        end
    end
    




    if icon.highlightFrame then
        local hlSize  = db.personalTargetedSpellImportantBorderSize or 3
        local offset  = borderSize + hlSize
        icon.highlightFrame:ClearAllPoints()
        icon.highlightFrame:SetPoint("TOPLEFT", icon.iconFrame, "TOPLEFT", -offset, offset)
        icon.highlightFrame:SetPoint("BOTTOMRIGHT", icon.iconFrame, "BOTTOMRIGHT", offset, -offset)
        if highlightImportant and spellID and icon.highlightBorder then
            local spec = DF.Border:BuildSpec(db, "personalTargetedSpellImportant", { iconMode = true })
            spec.enabled = true
            DF.Border:Apply(icon.highlightBorder, spec)
            icon.highlightFrame:Show()
            if importantOverride ~= nil then
                icon.highlightFrame:SetAlpha(importantOverride and 1 or 0)
            else
                icon.highlightFrame:SetAlphaFromBoolean(C_Spell.IsSpellImportant(spellID))
            end
        else
            if icon.highlightBorder then DF.Border:Apply(icon.highlightBorder, { enabled = false }) end
            icon.highlightFrame:Hide()
        end
    end
    





    if icon.border then
        local spec = DF.Border:BuildSpec(db, "personalTargetedSpell", { iconMode = true })
        spec.enabled = showBorder
        spec.size    = borderSize
        DF.Border:Apply(icon.border, spec)
    end

    local artInset = showBorder and borderSize or 0
    if icon.icon then
        icon.icon:ClearAllPoints()
        icon.icon:SetPoint("TOPLEFT", icon.iconFrame, "TOPLEFT", artInset, -artInset)
        icon.icon:SetPoint("BOTTOMRIGHT", icon.iconFrame, "BOTTOMRIGHT", -artInset, artInset)
    end
    if icon.cooldown then
        icon.cooldown:ClearAllPoints()
        icon.cooldown:SetPoint("TOPLEFT", icon.iconFrame, "TOPLEFT", artInset, -artInset)
        icon.cooldown:SetPoint("BOTTOMRIGHT", icon.iconFrame, "BOTTOMRIGHT", -artInset, artInset)
    end
    

    if icon.cooldown then
        icon.cooldown:SetDrawSwipe(showSwipe)
        icon.cooldown:SetHideCountdownNumbers(true)
    end
    

    if icon.durationText then
        if showDuration then
            icon.durationText:Show()
            local fontSize = 10 * durationScale
            DF:SafeSetFont(icon.durationText, durationFont, fontSize, durationOutline)
            icon.durationText:ClearAllPoints()
            icon.durationText:SetPoint("CENTER", icon.iconFrame, "CENTER", durationX, durationY)
            icon.durationText:SetTextColor(durationColor.r, durationColor.g, durationColor.b, 1)
        else
            icon.durationText:Hide()
        end
    end
    

    local interruptTintColor = db.personalTargetedSpellInterruptedTintColor or {r = 1, g = 0, b = 0}
    local interruptTintAlpha = db.personalTargetedSpellInterruptedTintAlpha or 0.5
    local interruptShowX = db.personalTargetedSpellInterruptedShowX ~= false
    local interruptXColor = db.personalTargetedSpellInterruptedXColor or {r = 1, g = 0, b = 0}
    local interruptXSize = db.personalTargetedSpellInterruptedXSize or 20
    

    if icon.interruptTint then
        icon.interruptTint:SetColorTexture(interruptTintColor.r, interruptTintColor.g, interruptTintColor.b, interruptTintAlpha)
    end
    

    if icon.interruptX then
        if interruptShowX then
            icon.interruptX:Show()
            icon.interruptX:SetTextColor(interruptXColor.r, interruptXColor.g, interruptXColor.b, 1)
            DF.GUI:SetSettingsFont(icon.interruptX, interruptXSize, "OUTLINE")
        else
            icon.interruptX:Hide()
        end
    end
end






local function PersonalIconOrder(a, b)
    local sa, sb = a.startTime or 0, b.startTime or 0
    if sa ~= sb then return sa < sb end
    return (a.casterKey or "") < (b.casterKey or "")
end


local personalOrderBuf = {}


local function PositionPersonalIcons()
    local db = GetPersonalDB()
    if not personalContainer then return end
    
    local iconSize = db.personalTargetedSpellSize or 40
    local scale = db.personalTargetedSpellScale or 1.0
    local growthDirection = db.personalTargetedSpellGrowth or "RIGHT"
    local spacing = db.personalTargetedSpellSpacing or 4


    if db.pixelPerfect then
        iconSize = DF:PixelPerfect(iconSize)
        spacing = DF:PixelPerfect(spacing)
    end
    
    local scaledSize = iconSize * scale
    local scaledSpacing = spacing * scale
    























    wipe(personalOrderBuf)
    for _, iconIndex in pairs(personalActiveSpells) do
        local icon = personalIcons[iconIndex]
        if icon and icon.isActive then
            personalOrderBuf[#personalOrderBuf + 1] = icon
        end
    end
    table.sort(personalOrderBuf, PersonalIconOrder)

    local step = scaledSize + scaledSpacing
    local centerOffset = (#personalOrderBuf - 1) * step / 2

    for i = 1, #personalOrderBuf do
        local icon = personalOrderBuf[i]
        local offsetX, offsetY = 0, 0
        local index = i - 1

        if growthDirection == "UP" then
            offsetY = index * step
        elseif growthDirection == "DOWN" then
            offsetY = -index * step
        elseif growthDirection == "LEFT" then
            offsetX = -index * step
        elseif growthDirection == "RIGHT" then
            offsetX = index * step
        elseif growthDirection == "CENTER_H" then
            offsetX = index * step - centerOffset
        elseif growthDirection == "CENTER_V" then
            offsetY = index * step - centerOffset
        end

        icon:ClearAllPoints()
        icon:SetPoint("CENTER", personalContainer, "CENTER", offsetX, offsetY)
        DF:SnapPointToPixelGrid(icon, db.pixelPerfect)
        icon:SetSize(scaledSize, scaledSize)
        icon.iconFrame:SetAllPoints(icon)

        icon:Show()
    end
end


function DF:ShowPersonalTargetedSpellIcon(casterUnit, casterKey, spellID, texture, durationObject, isChannel, startTime)
    local db = GetPersonalDB()
    if not db.personalTargetedSpellEnabled then return end
    
    CreatePersonalContainer()
    

    if personalActiveSpells[casterKey] then
        return
    end
    

    local iconIndex = nil
    for i = 1, db.personalTargetedSpellMaxIcons or 5 do
        local icon = GetPersonalIcon(i)
        if not icon.isActive then
            iconIndex = i
            break
        end
    end
    
    if not iconIndex then
        iconIndex = #personalIcons + 1
        GetPersonalIcon(iconIndex)
    end
    
    local icon = personalIcons[iconIndex]
    personalActiveSpells[casterKey] = iconIndex


    icon.casterUnit = casterUnit
    icon.casterKey = casterKey
    icon.spellID = spellID
    icon.isChannel = isChannel
    icon.durationObject = durationObject


    icon.startTime = startTime or GetTime()
    icon.isActive = true
    icon.isInterrupted = false
    icon.interruptTimer = 0
    icon.isTestIcon = false
    

    if icon.interruptOverlay then
        icon.interruptOverlay:Hide()
    end
    

    if texture and icon.icon then
        icon.icon:SetTexture(texture)
        icon.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        icon.icon:SetDesaturated(false)
    end
    

    ApplyPersonalIconSettings(icon, db, spellID)
    

    if icon.cooldown and durationObject then
        icon.cooldown:SetCooldownFromDurationObject(durationObject)
    end
    

    local isTargetingPlayer = UnitIsUnit(casterUnit .. "target", "player")
    icon:SetAlphaFromBoolean(isTargetingPlayer, 1, 0)
    

    personalContainer:Show()
    
    PositionPersonalIcons()
end


function DF:HidePersonalTargetedSpellIcon(casterKey, immediate, fromTimer)
    local iconIndex = personalActiveSpells[casterKey]
    if not iconIndex then return end
    
    local icon = personalIcons[iconIndex]
    if not icon then return end
    
    local db = GetPersonalDB()
    


    if icon.isInterrupted and not icon.isTestIcon and not fromTimer then
        return
    end
    

    if not immediate and db.personalTargetedSpellShowInterrupted and not icon.isInterrupted and not icon.isTestIcon then
        icon.isInterrupted = true
        icon.interruptTimer = 0
        icon.interruptOverlay:Show()
        icon.durationText:Hide()
        if icon.icon then
            icon.icon:SetDesaturated(true)
        end
        return
    end
    

    icon.isActive = false
    icon.isInterrupted = false
    icon:Hide()
    if icon.highlightFrame then
        icon.highlightFrame:Hide()
        if icon.highlightBorder then DF.Border:Apply(icon.highlightBorder, { enabled = false }) end
    end
    icon.interruptOverlay:Hide()
    if icon.icon then
        icon.icon:SetDesaturated(false)
    end
    
    personalActiveSpells[casterKey] = nil

    PositionPersonalIcons()


    local hasActive = false
    for _ in pairs(personalActiveSpells) do
        hasActive = true
        break
    end
    if not hasActive and personalContainer then
        personalContainer:Hide()
    end
end


function DF:HideAllPersonalTargetedSpells()
    for casterKey, iconIndex in pairs(personalActiveSpells) do
        local icon = personalIcons[iconIndex]
        if icon then
            icon.isActive = false
            icon.isInterrupted = false
            icon:Hide()
            if icon.highlightFrame then
                icon.highlightFrame:Hide()
                if icon.highlightBorder then DF.Border:Apply(icon.highlightBorder, { enabled = false }) end
            end
            icon.interruptOverlay:Hide()
            if icon.icon then
                icon.icon:SetDesaturated(false)
            end
        end
    end
    wipe(personalActiveSpells)
    
    if personalContainer then
        personalContainer:Hide()
    end
end


function DF:UpdatePersonalTargetedSpellsPosition()
    local db = GetPersonalDB()
    local x = db.personalTargetedSpellX or 0
    local y = db.personalTargetedSpellY or -150
    local iconAlpha = db.personalTargetedSpellAlpha or 1.0
    
    if personalContainer then
        personalContainer:ClearAllPoints()
        local cx, cy = GetPersonalContainerPoint(x, y)
        personalContainer:SetPoint("CENTER", UIParent, "CENTER", cx, cy)
        local w, h = GetPersonalMoverSize()
        personalContainer:SetSize(w, h)
        personalContainer:SetAlpha(iconAlpha)
    end
    

    for casterKey, iconIndex in pairs(personalActiveSpells) do
        local icon = personalIcons[iconIndex]
        if icon and icon.isActive then
            ApplyPersonalIconSettings(icon, db, icon.spellID)
            icon:SetAlpha(iconAlpha)
        end
    end
    
    PositionPersonalIcons()
end







function DF:GetPersonalTargetedSize()
    return GetPersonalMoverSize()
end



function DF:GetPersonalTargetedRect()
    if not personalContainer or not personalContainer:IsShown() then return nil end
    local rec = DF.GetPositionRecord and DF:GetPositionRecord("personal")
    if not rec then return nil end
    local w, h = GetPersonalMoverSize()
    return { x = rec.x or 0, y = rec.y or 0, w = w, h = h }
end


function DF:ShowTestPersonalTargetedSpells()
    local db = GetPersonalDB()
    if not db.personalTargetedSpellEnabled then return end
    
    CreatePersonalContainer()
    

    DF:HideAllPersonalTargetedSpells()
    
    local maxIcons = db.personalTargetedSpellMaxIcons or 5
    local numTestIcons = math.min(3, maxIcons)
    local iconAlpha = db.personalTargetedSpellAlpha or 1.0
    local importantOnly = db.personalTargetedSpellImportantOnly
    

    local testSpells = {
        {id = 686, texture = "Interface\\Icons\\Spell_Shadow_ShadowBolt", isImportant = true, isInterrupted = false},
        {id = 348, texture = "Interface\\Icons\\Spell_Fire_Immolation", isImportant = false, isInterrupted = false},
        {id = 172, texture = "Interface\\Icons\\Spell_Shadow_AbominationExplosion", isImportant = true, isInterrupted = db.personalTargetedSpellShowInterrupted},
    }
    
    for i = 1, numTestIcons do
        local testData = testSpells[i]
        

        if importantOnly and not testData.isImportant then

        else
            local testKey = "test-personal-" .. i
            
            local icon = GetPersonalIcon(i)
            personalActiveSpells[testKey] = i
            

            icon.casterUnit = nil
            icon.casterKey = testKey
            icon.spellID = testData.id
            icon.isChannel = false
            icon.durationObject = nil




            icon.startTime = GetTime() + i * 0.001
            icon.isActive = true
            icon.isInterrupted = false
            icon.interruptTimer = 0
            icon.isTestIcon = true
            icon.testTimeRemaining = 2.0 + i * 0.5
            

            if icon.icon then
                icon.icon:SetTexture(testData.texture)
                icon.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                icon.icon:SetDesaturated(testData.isInterrupted)
            end
            




            ApplyPersonalIconSettings(icon, db,
                testData.isImportant and testData.id or nil,
                testData.isImportant and not testData.isInterrupted)
            

            if icon.interruptOverlay then
                if testData.isInterrupted then
                    icon.interruptOverlay:Show()
                    icon.durationText:Hide()
                else
                    icon.interruptOverlay:Hide()
                end
            end
            

            if icon.cooldown then
                if testData.isInterrupted then

                    icon.cooldown:SetCooldown(GetTime() - 1.5, 3)
                else
                    icon.cooldown:SetCooldown(GetTime(), 3)
                end
            end
            

            icon:SetAlpha(iconAlpha)
            
            icon:Show()
        end
    end
    

    if personalContainer then
        personalContainer:SetAlpha(iconAlpha)
    end
    

    personalContainer:Show()
    
    PositionPersonalIcons()
end

function DF:HideTestPersonalTargetedSpells()
    DF:HideAllPersonalTargetedSpells()
end


function DF:UpdateTestPersonalTargetedSpells()

    local db = GetPersonalDB()



    local inTestMode = (DF.testMode or DF.raidTestMode) and db.personalTargetedSpellEnabled
    
    if inTestMode then
        DF:ShowTestPersonalTargetedSpells()
    end
end


function DF:TogglePersonalTargetedSpells(enabled)
    if enabled then
        CreatePersonalContainer()
    else
        DF:HideAllPersonalTargetedSpells()
    end


    DF:UpdateTargetedSpellEventRegistration()
end






function DF:ClearCastHistory()
    wipe(castHistory)

    if DF.castHistorySecrets then
        wipe(DF.castHistorySecrets)
    end
    DF:Say("Cast history cleared")

    if DF.castHistoryFrame and DF.castHistoryFrame:IsShown() then
        DF:RefreshCastHistoryUI()
    end
end


local castHistoryFrame = nil
local castHistoryRows = {}
local HISTORY_ROW_HEIGHT = 28
local ROWS_PER_PAGE = 10
local currentPage = 1


function DF:CreateCastHistoryUI()
    if castHistoryFrame then return castHistoryFrame end
    

    local C_BACKGROUND = {r = 0.08, g = 0.08, b = 0.08, a = 0.95}
    local C_PANEL      = {r = 0.12, g = 0.12, b = 0.12, a = 1}
    local C_ELEMENT    = {r = 0.18, g = 0.18, b = 0.18, a = 1}
    local C_BORDER     = {r = 0.25, g = 0.25, b = 0.25, a = 1}
    local C_ACCENT     = {r = 0.45, g = 0.45, b = 0.95, a = 1}
    local C_TEXT       = {r = 0.9, g = 0.9, b = 0.9, a = 1}
    local C_TEXT_DIM   = {r = 0.6, g = 0.6, b = 0.6, a = 1}
    

    local frame = CreateFrame("Frame", "DFCastHistoryFrame", UIParent, "BackdropTemplate")
    frame:SetSize(590, 404)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("HIGH")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetClampedToScreen(true)
    frame:Hide()
    

    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    frame:SetBackdropColor(C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b, C_BACKGROUND.a)
    frame:SetBackdropBorderColor(0, 0, 0, 1)
    

    local titleBar = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    titleBar:SetHeight(32)
    titleBar:SetPoint("TOPLEFT", 0, 0)
    titleBar:SetPoint("TOPRIGHT", 0, 0)
    titleBar:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    titleBar:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 1)
    titleBar:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
    
    local title = titleBar:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    title:SetPoint("LEFT", 10, 4)
    title:SetText("Cast History")
    title:SetTextColor(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b)
    

    local subtitle = titleBar:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, 0)
    subtitle:SetText("Persists through load screens, resets on /reload")
    subtitle:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.7)
    

    local closeBtn = CreateFrame("Button", nil, titleBar, "BackdropTemplate")
    closeBtn:SetSize(20, 20)
    closeBtn:SetPoint("RIGHT", -4, 0)
    closeBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    closeBtn:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
    closeBtn:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
    local closeIcon = closeBtn:CreateTexture(nil, "OVERLAY")
    closeIcon:SetPoint("CENTER", 0, 0)
    closeIcon:SetSize(12, 12)
    closeIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
    closeIcon:SetVertexColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    closeBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.4, 0.15, 0.15, 1)
        closeIcon:SetVertexColor(1, 0.3, 0.3)
    end)
    closeBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        closeIcon:SetVertexColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    end)
    closeBtn:SetScript("OnClick", function() frame:Hide() end)
    

    local clearBtn = CreateFrame("Button", nil, titleBar, "BackdropTemplate")
    clearBtn:SetSize(50, 20)
    clearBtn:SetPoint("RIGHT", closeBtn, "LEFT", -5, 0)
    clearBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    clearBtn:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
    clearBtn:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
    local clearTxt = clearBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    clearTxt:SetPoint("CENTER")
    clearTxt:SetText("Clear")
    clearTxt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    clearBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.25, 0.25, 0.25, 1)
    end)
    clearBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
    end)
    clearBtn:SetScript("OnClick", function()
        DF:ClearCastHistory()
    end)
    

    local headerFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    headerFrame:SetHeight(22)
    headerFrame:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, -2)
    headerFrame:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, -2)
    headerFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    headerFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 1)
    headerFrame:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.3)
    
    local headerTime = headerFrame:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    headerTime:SetPoint("LEFT", 5, 0)
    headerTime:SetWidth(30)
    headerTime:SetText("Time")
    headerTime:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    
    local headerSpell = headerFrame:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    headerSpell:SetPoint("LEFT", 40, 0)
    headerSpell:SetWidth(100)
    headerSpell:SetText("Spell")
    headerSpell:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    
    local headerCaster = headerFrame:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    headerCaster:SetPoint("LEFT", 165, 0)
    headerCaster:SetWidth(70)
    headerCaster:SetText("Caster")
    headerCaster:SetTextColor(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b)
    

    frame.playerHeaders = {}
    for i = 1, 5 do
        local header = headerFrame:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        header:SetPoint("LEFT", 240 + (i-1) * 65, 0)
        header:SetWidth(60)
        header:SetJustifyH("CENTER")
        header:SetTextColor(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b)
        header:Hide()
        frame.playerHeaders[i] = header
    end
    

    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", headerFrame, "BOTTOMLEFT", 0, -2)
    content:SetPoint("TOPRIGHT", headerFrame, "BOTTOMRIGHT", 0, -2)
    content:SetHeight(ROWS_PER_PAGE * HISTORY_ROW_HEIGHT)
    frame.content = content
    

    frame.themeColors = {
        C_BACKGROUND = C_BACKGROUND,
        C_PANEL = C_PANEL,
        C_ELEMENT = C_ELEMENT,
        C_BORDER = C_BORDER,
        C_ACCENT = C_ACCENT,
        C_TEXT = C_TEXT,
        C_TEXT_DIM = C_TEXT_DIM,
    }
    

    for i = 1, ROWS_PER_PAGE do
        local row = CreateFrame("Frame", nil, content, "BackdropTemplate")
        row:SetHeight(HISTORY_ROW_HEIGHT)
        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(i-1) * HISTORY_ROW_HEIGHT)
        row:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -(i-1) * HISTORY_ROW_HEIGHT)
        row:EnableMouse(true)
        row:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        row:SetBackdropColor(C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b, 0)
        row.rowIndex = i
        

        local timeText = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        timeText:SetPoint("LEFT", 5, 0)
        timeText:SetWidth(30)
        timeText:SetJustifyH("LEFT")
        timeText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        row.timeText = timeText
        

        local iconFrame = CreateFrame("Frame", nil, row, "BackdropTemplate")
        iconFrame:SetSize(22, 22)
        iconFrame:SetPoint("LEFT", 35, 0)
        iconFrame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        iconFrame:SetBackdropColor(0, 0, 0, 0.5)
        iconFrame:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 1)
        
        local icon = iconFrame:CreateTexture(nil, "ARTWORK")
        icon:SetPoint("TOPLEFT", 1, -1)
        icon:SetPoint("BOTTOMRIGHT", -1, 1)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.icon = icon
        row.iconFrame = iconFrame
        

        local interruptedX = iconFrame:CreateTexture(nil, "OVERLAY")
        interruptedX:SetAllPoints()
        interruptedX:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
        interruptedX:SetVertexColor(1, 0.3, 0.3, 0.9)
        interruptedX:Hide()
        row.interruptedX = interruptedX
        

        local importantBorder = CreateFrame("Frame", nil, row, "BackdropTemplate")
        importantBorder:SetPoint("TOPLEFT", iconFrame, "TOPLEFT", -2, 2)
        importantBorder:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", 2, -2)
        importantBorder:SetBackdrop({
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 2,
        })
        importantBorder:SetBackdropBorderColor(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b, 1)
        importantBorder:SetAlpha(0)
        row.importantBorder = importantBorder
        

        local nameText = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        nameText:SetPoint("LEFT", iconFrame, "RIGHT", 4, 0)
        nameText:SetWidth(100)
        nameText:SetJustifyH("LEFT")
        nameText:SetWordWrap(false)
        nameText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        row.nameText = nameText
        

        local casterText = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        casterText:SetPoint("LEFT", 165, 0)
        casterText:SetWidth(70)
        casterText:SetJustifyH("LEFT")
        casterText:SetWordWrap(false)
        casterText:SetTextColor(C_ACCENT.r, C_ACCENT.g, C_ACCENT.b)
        row.casterText = casterText
        

        row.targetIndicators = {}
        for j = 1, 5 do
            local container = CreateFrame("Frame", nil, row)
            container:SetSize(60, 20)
            container:SetPoint("LEFT", 240 + (j-1) * 65, 0)
            

            local yesFrame = CreateFrame("Frame", nil, container)
            yesFrame:SetAllPoints()
            local yesText = yesFrame:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
            yesText:SetAllPoints()
            yesText:SetText("|cffff6666YES|r")
            yesText:SetJustifyH("CENTER")
            container.yesFrame = yesFrame
            

            local noFrame = CreateFrame("Frame", nil, container)
            noFrame:SetAllPoints()
            local noText = noFrame:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
            noText:SetAllPoints()
            noText:SetText("|cff444444-|r")
            noText:SetJustifyH("CENTER")
            container.noFrame = noFrame
            

            local naText = container:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
            naText:SetAllPoints()
            naText:SetText("|cff222222--|r")
            naText:SetJustifyH("CENTER")
            naText:Hide()
            container.naText = naText
            
            container:Hide()
            row.targetIndicators[j] = container
        end
        

        row:SetScript("OnEnter", function(self)
            self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.8)

            if self.spellID and not InCombatLockdown() then
                GameTooltip:SetOwner(self.iconFrame, "ANCHOR_RIGHT")

                local success = pcall(function()
                    GameTooltip:SetSpellByID(self.spellID)
                end)
                if success then
                    GameTooltip:Show()
                else
                    GameTooltip:Hide()
                end
            end
        end)
        row:SetScript("OnLeave", function(self)

            if self.rowIndex % 2 == 0 then
                self:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.5)
            else
                self:SetBackdropColor(C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b, 0)
            end
            GameTooltip:Hide()
        end)
        
        row:Hide()
        castHistoryRows[i] = row
    end
    

    local pageFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    pageFrame:SetHeight(32)
    pageFrame:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    pageFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    pageFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    pageFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 1)
    pageFrame:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.3)
    

    local function CreateThemedButton(parent, text)
        local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        btn:SetSize(60, 22)
        btn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        btn:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        btn:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
        
        local btnText = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        btnText:SetPoint("CENTER")
        btnText:SetText(text)
        btnText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        btn.text = btnText
        btn.isEnabled = true
        
        btn:SetScript("OnEnter", function(self)
            if self.isEnabled then
                self:SetBackdropColor(C_ACCENT.r * 0.5, C_ACCENT.g * 0.5, C_ACCENT.b * 0.5, 1)
            end
        end)
        btn:SetScript("OnLeave", function(self)
            if self.isEnabled then
                self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
            end
        end)
        

        btn.SetEnabled = function(self, enabled)
            self.isEnabled = enabled
            if enabled then
                self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
                self:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
                self.text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                self:EnableMouse(true)
            else
                self:SetBackdropColor(0.1, 0.1, 0.1, 0.5)
                self:SetBackdropBorderColor(0.15, 0.15, 0.15, 0.3)
                self.text:SetTextColor(0.4, 0.4, 0.4)
                self:EnableMouse(false)
            end
        end
        
        return btn
    end
    
    local prevBtn = CreateThemedButton(pageFrame, "< Prev")
    prevBtn:SetPoint("LEFT", 10, 0)
    prevBtn:SetScript("OnClick", function()
        if currentPage > 1 then
            currentPage = currentPage - 1
            DF:RefreshCastHistoryUI()
        end
    end)
    frame.prevBtn = prevBtn
    
    local nextBtn = CreateThemedButton(pageFrame, "Next >")
    nextBtn:SetPoint("RIGHT", -10, 0)
    nextBtn:SetScript("OnClick", function()
        local maxPage = math.ceil(#castHistory / ROWS_PER_PAGE)
        if currentPage < maxPage then
            currentPage = currentPage + 1
            DF:RefreshCastHistoryUI()
        end
    end)
    frame.nextBtn = nextBtn
    
    local pageText = pageFrame:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    pageText:SetPoint("CENTER", 0, 0)
    pageText:SetText("Page 1 / 1")
    pageText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    frame.pageText = pageText
    
    castHistoryFrame = frame
    DF.castHistoryFrame = frame
    
    return frame
end


local function UpdatePlayerHeaders()
    if not castHistoryFrame then return end
    
    local headers = castHistoryFrame.playerHeaders
    local sortOrder = {"player", "party1", "party2", "party3", "party4"}
    
    local idx = 1
    for _, unit in ipairs(sortOrder) do
        if unit == "player" or UnitExists(unit) then
            local name = UnitName(unit) or unit
            if #name > 7 then
                name = name:sub(1, 6) .. ".."
            end
            headers[idx]:SetText(name)
            headers[idx]:Show()
            idx = idx + 1
        end
    end
    
    for i = idx, 5 do
        headers[i]:Hide()
    end
end


function DF:RefreshCastHistoryUI()
    if not castHistoryFrame then return end
    
    UpdatePlayerHeaders()
    
    local currentTime = GetTime()
    local totalEntries = #castHistory
    local maxPage = math.max(1, math.ceil(totalEntries / ROWS_PER_PAGE))
    

    if currentPage > maxPage then currentPage = maxPage end
    if currentPage < 1 then currentPage = 1 end
    

    castHistoryFrame.pageText:SetText(string.format("Page %d / %d  (%d casts)", currentPage, maxPage, totalEntries))
    

    castHistoryFrame.prevBtn:SetEnabled(currentPage > 1)
    castHistoryFrame.nextBtn:SetEnabled(currentPage < maxPage)
    

    local sortOrder = {"player", "party1", "party2", "party3", "party4"}
    local activeUnits = {}
    for _, unit in ipairs(sortOrder) do
        if unit == "player" or UnitExists(unit) then
            table.insert(activeUnits, unit)
        end
    end
    

    local startIdx = (currentPage - 1) * ROWS_PER_PAGE + 1
    

    for i, row in ipairs(castHistoryRows) do
        local entryIdx = startIdx + i - 1
        local entry = castHistory[entryIdx]
        
        if entry then

            local timeAgo = currentTime - entry.timestamp
            local timeStr
            if timeAgo < 60 then
                timeStr = string.format("%.0fs", timeAgo)
            elseif timeAgo < 3600 then
                timeStr = string.format("%.0fm", timeAgo / 60)
            else
                timeStr = string.format("%.0fh", timeAgo / 3600)
            end
            row.timeText:SetText(timeStr)
            

            row.icon:SetTexture(entry.texture)
            row.spellID = entry.spellID
            

            local secrets = DF.castHistorySecrets and DF.castHistorySecrets[entry.entryID]
            


            if secrets then
                row.importantBorder:SetAlphaFromBoolean(secrets.isImportant, 1, 0)
            else
                row.importantBorder:SetAlpha(0)
            end
            

            if i % 2 == 0 then
                row:SetBackdropColor(0.12, 0.12, 0.12, 0.5)
            else
                row:SetBackdropColor(0.08, 0.08, 0.08, 0)
            end
            

            if entry.interrupted then
                row.interruptedX:Show()
                row.icon:SetDesaturated(true)
                row.icon:SetVertexColor(0.6, 0.6, 0.6)
            else
                row.interruptedX:Hide()
                row.icon:SetDesaturated(false)
                row.icon:SetVertexColor(1, 1, 1)
            end
            

            row.nameText:SetText(entry.name)
            

            row.casterText:SetText(entry.casterName)
            

            for _, indicator in ipairs(row.targetIndicators) do
                indicator:Hide()
            end
            

            if entry.targetNames and secrets and secrets.targets then
                for idx, unit in ipairs(activeUnits) do
                    local hasName = entry.targetNames[unit]
                    local targetSecret = secrets.targets[unit]
                    local indicator = row.targetIndicators[idx]




                    if hasName and indicator and targetSecret ~= nil then

                        indicator.yesFrame:SetAlphaFromBoolean(targetSecret, 1, 0)
                        indicator.noFrame:SetAlphaFromBoolean(targetSecret, 0, 1)
                        indicator.naText:Hide()
                        indicator:Show()
                    elseif indicator then
                        indicator.yesFrame:SetAlpha(0)
                        indicator.noFrame:SetAlpha(0)
                        indicator.naText:Show()
                        indicator:Show()
                    end
                end
            end
            
            row:Show()
        else
            row:Hide()
        end
    end
end


function DF:ShowCastHistoryUI()
    local frame = DF:CreateCastHistoryUI()
    currentPage = 1
    DF:RefreshCastHistoryUI()
    frame:Show()
    

    if not frame.refreshTicker then
        frame.refreshTicker = C_Timer.NewTicker(1, function()
            if frame:IsShown() then
                DF:RefreshCastHistoryUI()
            end
        end)
    end
end


function DF:ShowCastHistory()
    DF:ShowCastHistoryUI()
end















local TL_UnitSpellTargetName = UnitSpellTargetName
local TL_UnitSpellTargetClass = UnitSpellTargetClass







local TL_UnitShouldDisplaySpellTargetName = UnitShouldDisplaySpellTargetName
local TL_UnitCastingInfo = UnitCastingInfo
local TL_UnitChannelInfo = UnitChannelInfo
local TL_UnitCastingDuration = UnitCastingDuration
local TL_UnitChannelDuration = UnitChannelDuration
local TL_UnitNameFromGUID = UnitNameFromGUID
local TL_UnitClassFromGUID = UnitClassFromGUID
local TL_UnitInParty = UnitInParty
local TL_UnitCanAttack = UnitCanAttack
local TL_UnitExists = UnitExists
local TL_UnitIsDead = UnitIsDead
local TL_IsInGroup = IsInGroup
local TL_IsInRaid = IsInRaid
local TL_GetTime = GetTime
local TL_C_Timer_After = C_Timer and C_Timer.After













local activeTargetedListCasts = {}




local targetedListContainer = nil











local TargetedList_StartFadeTicker






local TargetedList_StartLivenessTicker

















local TARGETEDLIST_CONTENT_TYPE_KEY = {
    openworld   = "targetedListInOpenWorld",
    dungeon     = "targetedListInDungeons",
    raid        = "targetedListInRaids",
    arena       = "targetedListInArena",
    battleground = "targetedListInBattlegrounds",
}




local function TargetedList_ContentTypeAllowed(party)
    if not party then return false end
    local contentType = GetContentType()
    local key = TARGETEDLIST_CONTENT_TYPE_KEY[contentType]
    if not key then return true end
    return party[key] ~= false
end














local function TargetedList_IsActive()
    if not DF.db then return false, "no profile loaded yet" end
    local party = DF.db.party
    if not party or not party.targetedListEnabled then return false, "Targeted List is off in settings" end
    if not TL_IsInGroup() then return false, "not in a group (party-only feature)" end
    if TL_IsInRaid() then return false, "in a raid (party-only feature)" end
    return true
end





local function TargetedList_ShouldPickup()
    local ok, why = TargetedList_IsActive()
    if not ok then return false, why end
    local party = DF.db.party
    if not TargetedList_ContentTypeAllowed(party) then
        return false, "content-type filter excludes this instance type"
    end
    return true
end



function DF:TargetedListNeedsCastEvents()
    if not DF.db then return false end



    local p = DF.db.party
    return p and p.targetedListEnabled == true
end






















local function TargetedList_CastTargetIsPartyMember(casterUnit)
    local target = casterUnit .. "target"
    if not TL_UnitExists(target) then return false, "cast has no target" end

    if TL_UnitCanAttack("player", target) then return false, "target is an enemy (mob vs mob)" end

    if TL_IsInGroup() and not TL_UnitInParty(target) then
        return false, "UnitInParty(<caster>target) false — not a party member, OR the API is sealed"
    end
    return true
end












local TARGETEDLIST_PICKUP_DELAY = 0.2












local function TargetedList_IsRelevantCaster(casterUnit)
    if type(casterUnit) ~= "string" then return false, "not a unit token" end
    if string.sub(casterUnit, 1, 9) ~= "nameplate" then return false, "not a nameplate unit" end
    if not TL_UnitExists(casterUnit) then return false, "nameplate gone (died / out of range)" end
    if not TL_UnitCanAttack("player", casterUnit) then return false, "caster not attackable" end

    if TL_UnitInParty(casterUnit) then return false, "caster is a party member" end
    return true
end


local TL_UnitAffectingCombat = UnitAffectingCombat
local TL_UnitCastingDuration_API = UnitCastingDuration
local TL_UnitChannelDuration_API = UnitChannelDuration
local TL_C_Spell_GetSpellName = C_Spell and C_Spell.GetSpellName
local TL_C_Spell_GetSpellTexture = C_Spell and C_Spell.GetSpellTexture
local TL_C_Spell_IsSpellImportant = C_Spell and C_Spell.IsSpellImportant
























local function TargetedList_DelayedPickup(casterUnit, isChannel, eventSpellId)




    local trace = DF.DebugActive and DF:DebugActive("TARGETEDLIST")
    local function drop(why)
        if trace then DF:Debug("TARGETEDLIST", "drop %s at pickup: %s", casterUnit, why) end
    end

    local pickupOk, pickupWhy = TargetedList_ShouldPickup()
    if not pickupOk then drop(pickupWhy) return end



    local relevantOk, relevantWhy = TargetedList_IsRelevantCaster(casterUnit)
    if not relevantOk then drop(relevantWhy .. " (during the 0.2s pickup delay)") return end






    local party = DF.db and DF.db.party
    local showUntargeted = party and party.targetedListShowUntargeted
    local target = casterUnit .. "target"
    local hasTarget = TL_UnitExists(target)
    local targetsPartyMember = false

    if hasTarget then

        local targetOk, targetWhy = TargetedList_CastTargetIsPartyMember(casterUnit)
        if not targetOk then
            drop(targetWhy)
            return
        end
        targetsPartyMember = true
    elseif not showUntargeted then

        drop("cast has no target and Show Untargeted is off")
        return
    end
















    if not targetsPartyMember and party and party.targetedListHideOutOfCombat then
        if not TL_UnitAffectingCombat(casterUnit) then
            drop("untargeted cast from a caster not in combat (Hide Out of Combat is on)")
            return
        end
    end

















    local spellId = eventSpellId
    if spellId == nil then
        drop("no spellId in the event payload")
        return
    end




    local notInterruptible
    if TL_UnitCastingInfo(casterUnit) ~= nil then
        isChannel = false
        notInterruptible = select(8, TL_UnitCastingInfo(casterUnit))
    elseif TL_UnitChannelInfo(casterUnit) ~= nil then
        isChannel = true
        notInterruptible = select(7, TL_UnitChannelInfo(casterUnit))
    else

        return
    end




    local duration = (TL_UnitCastingDuration_API and TL_UnitCastingDuration_API(casterUnit))
        or (TL_UnitChannelDuration_API and TL_UnitChannelDuration_API(casterUnit))

    activeTargetedListCasts[casterUnit] = {
        spellId         = spellId,
        isChannel       = isChannel,
        startTime       = TL_GetTime(),
        duration        = duration,
        uninterruptible = notInterruptible,
        casterUnit      = casterUnit,




    }






















    if TargetedList_StartLivenessTicker then
        TargetedList_StartLivenessTicker()
    end



    if DF.Debug then
        DF:Debug("TARGETEDLIST", "+cast %s%s",
            casterUnit,
            isChannel and " [channel]" or "")
    end
end











local function TargetedList_ProcessCastStart(casterUnit, event, ...)











    local relevant, relevantWhy = TargetedList_IsRelevantCaster(casterUnit)
    if not relevant then
        if relevantWhy == "not a nameplate unit"
           and type(casterUnit) == "string"
           and TL_UnitExists(casterUnit)
           and TL_UnitCanAttack("player", casterUnit)
           and DF.DebugActive and DF:DebugActive("TARGETEDLIST") then
            DF:Debug("TARGETEDLIST", "ignored %s: enemy cast arrived on a non-nameplate token", casterUnit)
        end
        return
    end

    local pickupOk, pickupWhy = TargetedList_ShouldPickup()
    if not pickupOk then
        if DF.DebugActive and DF:DebugActive("TARGETEDLIST") then
            DF:Debug("TARGETEDLIST", "skip %s at START: %s", casterUnit, pickupWhy)
        end
        return
    end
    if not TL_C_Timer_After then return end

    local isChannel
    if event == "UNIT_SPELLCAST_CHANNEL_START" then
        isChannel = true
    else
        isChannel = false
    end








    if isChannel then
        local existing = activeTargetedListCasts[casterUnit]
        if existing and not existing.fadingStartedAt and not existing.isChannel then
            local channelDuration = TL_UnitChannelDuration_API
                and TL_UnitChannelDuration_API(casterUnit)
            if channelDuration then
                existing.duration = channelDuration
                existing.isChannel = true
                existing.uninterruptible = select(7, TL_UnitChannelInfo(casterUnit))
                if DF._TargetedListTransitionToChannel then
                    DF._TargetedListTransitionToChannel(casterUnit, existing)
                end
                return
            end
        end
    end




    local _, eventSpellId = ...

    TL_C_Timer_After(TARGETEDLIST_PICKUP_DELAY, function()
        TargetedList_DelayedPickup(casterUnit, isChannel, eventSpellId)
    end)
end




















local function TargetedList_PickupInProgressCast(casterUnit)

    if not TargetedList_IsRelevantCaster(casterUnit) then return end




    local existing = activeTargetedListCasts[casterUnit]
    if existing and not existing.fadingStartedAt then return end

    local spellId, isChannel
    if TL_UnitCastingInfo(casterUnit) ~= nil then
        isChannel = false
        spellId = select(9, TL_UnitCastingInfo(casterUnit))
    elseif TL_UnitChannelInfo(casterUnit) ~= nil then
        isChannel = true
        spellId = select(8, TL_UnitChannelInfo(casterUnit))
    else
        return
    end
    if spellId == nil then return end

    if DF.DebugActive and DF:DebugActive("TARGETEDLIST") then
        DF:Debug("TARGETEDLIST", "recover %s: nameplate appeared mid-cast (channel=%s)",
            casterUnit, isChannel and "y" or "n")
    end
    TargetedList_DelayedPickup(casterUnit, isChannel, spellId)
end




local function TargetedList_OnCastStop(casterUnit, event, ...)
    if not TargetedList_IsActive() then return end

    local active = activeTargetedListCasts[casterUnit]
    if not active then return end












    if event == "NAME_PLATE_UNIT_REMOVED" then
        activeTargetedListCasts[casterUnit] = nil
        if DF._TargetedListRender then DF._TargetedListRender() end
        if DF.Debug then
            DF:Debug("TARGETEDLIST", "-cast %s: nameplate removed - dropped%s", casterUnit,
                active.fadingStartedAt and " (was fading)" or "")
        end
        return
    end






    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if TL_UnitChannelInfo(casterUnit) ~= nil then return end
    end



    if active.wasInterrupted and active.fadingStartedAt then return end






    local wasInterrupted = (event == "UNIT_SPELLCAST_INTERRUPTED")
    local active = activeTargetedListCasts[casterUnit]
    if not active then return end





































    local interrupterGuid = select(3, ...)

    local party = DF.db and DF.db.party
    local fadeDuration
    if wasInterrupted then
        fadeDuration = (party and party.targetedListInterruptedFlashDuration) or 1.0
    else
        fadeDuration = (party and party.targetedListFadeOutDuration) or 0.25
    end

    if fadeDuration and fadeDuration > 0 then
        active.fadingStartedAt = TL_GetTime()
        active.fadingDuration  = fadeDuration
        active.wasInterrupted  = wasInterrupted
        active.interrupterGuid = wasInterrupted and interrupterGuid or nil
        if TargetedList_StartFadeTicker then
            TargetedList_StartFadeTicker()
        end
    else
        activeTargetedListCasts[casterUnit] = nil
    end

    if DF.Debug then
        DF:Debug("TARGETEDLIST", "-cast %s: %s%s",
            casterUnit, event,
            wasInterrupted and " [interrupted]" or "")
    end
end




local function TargetedList_OnInterruptibilityChange(casterUnit, isInterruptible)
    if not TargetedList_IsActive() then return end
    local active = activeTargetedListCasts[casterUnit]
    if not active then return end


    active.uninterruptible = not isInterruptible
    if DF.Debug then
        if DF:DebugActive("TARGETEDLIST") then
            DF:Debug("TARGETEDLIST", "~cast %s: interruptible=%s",
                casterUnit, tostring(isInterruptible))
        end
    end

end










local casterToBar
local TargetedList_ApplyBarContent





local function TargetedList_OnCastUpdate(casterUnit, event, ...)
    if not TargetedList_IsActive() then return end
    local rec = activeTargetedListCasts[casterUnit]
    if not rec or rec.fadingStartedAt then return end


    local isChannel = rec.isChannel
    local newDuration
    if isChannel then
        newDuration = TL_UnitChannelDuration and TL_UnitChannelDuration(casterUnit)
    else
        newDuration = TL_UnitCastingDuration and TL_UnitCastingDuration(casterUnit)
    end
    if newDuration then
        rec.duration = newDuration
    end


    if isChannel then
        rec.uninterruptible = select(7, TL_UnitChannelInfo(casterUnit))
    else
        rec.uninterruptible = select(8, TL_UnitCastingInfo(casterUnit))
    end


    local bar = casterToBar and casterToBar[casterUnit]
    if bar then
        TargetedList_ApplyBarContent(bar, rec)
    end
end






local function TargetedList_OnTargetChange(casterUnit)
    if not TargetedList_IsActive() then return end
    local rec = activeTargetedListCasts[casterUnit]
    if not rec or rec.fadingStartedAt or rec.isTestCast then return end




    local target = casterUnit .. "target"
    local hasTarget = TL_UnitExists(target)
    local party = DF.db and DF.db.party

    if hasTarget then
        if not TargetedList_CastTargetIsPartyMember(casterUnit) then

            activeTargetedListCasts[casterUnit] = nil
        end


        if DF._TargetedListRender then DF._TargetedListRender() end
    elseif not (party and party.targetedListShowUntargeted) then

        activeTargetedListCasts[casterUnit] = nil
        if DF._TargetedListRender then DF._TargetedListRender() end
    end
end







local function TargetedList_ValidateTrackedBars()
    local anyRemoved = false
    for unit, rec in pairs(activeTargetedListCasts) do







        if rec.isTestCast then

        elseif rec.fadingStartedAt then





            if not TL_UnitExists(unit) or TL_UnitIsDead(unit) then
                activeTargetedListCasts[unit] = nil
                anyRemoved = true
                if DF.Debug then
                    if DF:DebugActive("TARGETEDLIST") then
                        DF:Debug("TARGETEDLIST", "sweep %s: fading + %s - culled after %.2fs of a %.2fs fade",
                            unit, TL_UnitExists(unit) and "dead" or "gone",
                            TL_GetTime() - (rec.fadingStartedAt or 0), rec.fadingDuration or 0)
                    end
                end
            end
        else

            if not TL_UnitExists(unit) then
                activeTargetedListCasts[unit] = nil
                anyRemoved = true





            elseif TL_UnitIsDead(unit) then
                activeTargetedListCasts[unit] = nil
                anyRemoved = true

            elseif TL_UnitCastingInfo(unit) == nil
               and TL_UnitChannelInfo(unit) == nil then
                activeTargetedListCasts[unit] = nil
                anyRemoved = true
            end
        end
    end
    if anyRemoved and DF._TargetedListRender then
        DF._TargetedListRender()
    end
end






















local targetedListLivenessTicker
local function TargetedList_StopLivenessTicker()
    if targetedListLivenessTicker then
        targetedListLivenessTicker:Cancel()
        targetedListLivenessTicker = nil
    end
end



TargetedList_StartLivenessTicker = function()
    if targetedListLivenessTicker then return end
    if not C_Timer or not C_Timer.NewTicker then return end
    targetedListLivenessTicker = C_Timer.NewTicker(0.25, function()










        local anyLive = false
        for _, rec in pairs(activeTargetedListCasts) do
            if not rec.isTestCast then anyLive = true break end
        end
        if not anyLive then
            TargetedList_StopLivenessTicker()
            return
        end
        TargetedList_ValidateTrackedBars()
    end)
end



local function TargetedList_ReleaseAllBars()
    wipe(activeTargetedListCasts)



    if TargetedList_StopLivenessTicker then TargetedList_StopLivenessTicker() end

    if DF.Debug then
        DF:Debug("TARGETEDLIST", "release all bars")
    end
end


DF._TargetedListProcessCastStart = TargetedList_ProcessCastStart
DF._TargetedListPickupInProgressCast = TargetedList_PickupInProgressCast
DF._TargetedListOnCastStop = TargetedList_OnCastStop
DF._TargetedListOnCastUpdate = TargetedList_OnCastUpdate
DF._TargetedListOnInterruptibilityChange = TargetedList_OnInterruptibilityChange
DF._TargetedListOnTargetChange = TargetedList_OnTargetChange
DF._TargetedListValidateAll = TargetedList_ValidateTrackedBars
DF._TargetedListReleaseAllBars = TargetedList_ReleaseAllBars


























local TL_C_ClassColor = C_ClassColor


local activeBars = {}







casterToBar = {}





local casterToSlot = {}
local nextFreeSlot = 1



local targetedListTestActive = false



local targetedListLayoutVersion = 0







local function TargetedList_ComputeContainerSize(db)
    local w = db.targetedListWidth or 240
    local h = db.targetedListHeight or 22
    local spacing = db.targetedListSpacing or 2
    local max = db.targetedListMaxBars or 6
    if max < 1 then max = 1 end
    local height = (h * max) + (spacing * (max - 1))
    return w, height
end

local function TargetedList_EnsureContainer()
    if targetedListContainer then return targetedListContainer end
    local c = CreateFrame("Frame", "DandersFramesTargetedListContainer", UIParent)
    c:SetFrameStrata("MEDIUM")
    c:Hide()
    targetedListContainer = c
    return c
end




function DF:GetTargetedListSize()
    local db = DF.db and DF.db.party
    if not db then return nil end
    return TargetedList_ComputeContainerSize(db)
end

function DF:GetTargetedListRect()
    if not targetedListContainer or not targetedListContainer:IsShown() then return nil end
    local db = DF.db and DF.db.party
    if not db then return nil end
    local rec = DF.GetPositionRecord and DF:GetPositionRecord("targetedList")
    if not rec then return nil end
    local w, h = TargetedList_ComputeContainerSize(db)
    return { x = rec.x or 0, y = rec.y or 0, w = w, h = h }
end




















local function TargetedList_BuildBar(parent)
    local bar = CreateFrame("Frame", nil, parent)
    bar:Hide()
    bar:SetFrameStrata("MEDIUM")



    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bg:SetColorTexture(0, 0, 0, 0.6)
    bar.bg = bg



    bar.border = DF.Border:New(bar)



    local icon = bar:CreateTexture(nil, "ARTWORK")
    bar.icon = icon



    local progress = CreateFrame("StatusBar", nil, bar)
    progress:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
    progress:SetMinMaxValues(0, 1)
    progress:SetValue(0)
    bar.progress = progress






    local selfFrame = CreateFrame("Frame", nil, bar)
    selfFrame:SetAllPoints(progress)
    selfFrame:SetFrameLevel(bar:GetFrameLevel() + 3)
    selfFrame:SetAlpha(0)
    local selfTex = selfFrame:CreateTexture(nil, "OVERLAY")
    selfTex:SetAllPoints()
    bar.selfTargetFrame = selfFrame
    bar.selfTargetTex = selfTex



    local textFrame = CreateFrame("Frame", nil, bar)
    textFrame:SetAllPoints(progress)
    textFrame:SetFrameLevel(selfFrame:GetFrameLevel() + 1)



    local spellName = textFrame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    spellName:SetJustifyV("MIDDLE")
    spellName:SetWordWrap(false)
    bar.spellName = spellName

    local targetName = textFrame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    targetName:SetJustifyV("MIDDLE")
    targetName:SetWordWrap(false)
    bar.targetName = targetName





    local durationText = textFrame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    durationText:SetJustifyV("MIDDLE")
    durationText:SetWordWrap(false)
    bar.duration = durationText






    bar._durationElapsed = 0
    bar:SetScript("OnUpdate", function(self, elapsed)
        self._durationElapsed = self._durationElapsed + elapsed
        if self._durationElapsed < 0.1 then return end
        self._durationElapsed = self._durationElapsed - 0.1
        if not self.duration:IsShown() then return end
        if self._testDuration then

            local td = self._testDuration
            local remaining = td.totalDuration - (TL_GetTime() - td.startTime)
            if remaining > 0 then
                self.duration:SetFormattedText("%.1f", remaining)
            else
                self.duration:SetText("")
            end
        elseif not self._hasTimerDuration then










            self.duration:SetText("")
        else

            local durationObj = self.progress:GetTimerDuration()
            if durationObj == nil then return end
            self.duration:SetFormattedText("%.1f", durationObj:GetRemainingDuration())





























            if durationObj.IsActive and self.duration.SetAlphaFromBoolean then
                self.duration:SetAlphaFromBoolean(durationObj:IsActive(), 1, 0)
            end
        end
    end)




    local interruptText = textFrame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    interruptText:SetPoint("CENTER", progress, "CENTER", 0, 0)
    interruptText:SetJustifyH("CENTER")
    interruptText:SetJustifyV("MIDDLE")
    interruptText:SetWordWrap(false)
    interruptText:Hide()
    bar.interruptText = interruptText





    local highlight = CreateFrame("Frame", nil, bar)
    highlight:SetAllPoints(bar)
    highlight:SetFrameLevel(bar:GetFrameLevel() + 5)
    highlight:Hide()
    bar.highlightFrame = highlight

    return bar
end


local function TargetedList_ResolveAnchorPoint(anchorName)
    if anchorName == "CENTER" then return "CENTER" end
    if anchorName == "RIGHT" then return "RIGHT" end
    return "LEFT"
end






local function TargetedList_ApplyTextLayout(bar, db)
    if not bar or not db then return end





    local barW = db.targetedListWidth or 240
    local barH = db.targetedListHeight or 22
    local showIcon = db.targetedListShowIcon ~= false
    local progressW = showIcon and (barW - barH) or (barW - 2)

    local function applyTextElement(fs, anchorKey, alignKey, widthKey, xKey, yKey, defaultAnchor, defaultAlign)
        if not fs then return end
        local point = TargetedList_ResolveAnchorPoint(db[anchorKey] or defaultAnchor)
        local align = db[alignKey] or defaultAlign or point
        local w = (widthKey and db[widthKey] or 0) or 0
        if w <= 0 then w = progressW end
        fs:ClearAllPoints()
        fs:SetPoint(point, bar.progress, point,
            db[xKey] or 0, db[yKey] or 0)
        fs:SetWidth(w)
        fs:SetJustifyH(align)
    end

    applyTextElement(bar.spellName,
        "targetedListSpellNameAnchor", "targetedListSpellNameAlign",
        "targetedListSpellNameWidth",
        "targetedListSpellNameX", "targetedListSpellNameY", "LEFT", "LEFT")
    applyTextElement(bar.targetName,
        "targetedListTargetNameAnchor", "targetedListTargetNameAlign",
        "targetedListTargetNameWidth",
        "targetedListTargetNameX", "targetedListTargetNameY", "RIGHT", "RIGHT")


    applyTextElement(bar.interruptText,
        "targetedListInterruptTextAnchor", "targetedListInterruptTextAlign",
        "targetedListInterruptTextWidth",
        "targetedListInterruptTextX", "targetedListInterruptTextY", "CENTER", "CENTER")


    applyTextElement(bar.duration,
        "targetedListDurationAnchor", "targetedListDurationAlign",
        nil,
        "targetedListDurationX", "targetedListDurationY", "RIGHT", "RIGHT")
end


























local function TargetedList_ApplyBarAppearance(bar, db)
    if not bar or not db then return end
    if bar._appearanceVersion == targetedListLayoutVersion then return end
    bar._appearanceVersion = targetedListLayoutVersion
    local barH = db.targetedListHeight or 22
    local showIcon = db.targetedListShowIcon ~= false
    local iconPos = db.targetedListIconPosition or "LEFT"


    bar.icon:ClearAllPoints()
    if showIcon then
        bar.icon:Show()
        bar.icon:SetHeight(barH - 2)
        bar.icon:SetWidth(barH - 2)
        if iconPos == "RIGHT" then
            bar.icon:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -1, -1)
            bar.icon:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -1, 1)
        else
            bar.icon:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1)
            bar.icon:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 1, 1)
        end
        if db.targetedListZoomIcon ~= false then
            bar.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        else
            bar.icon:SetTexCoord(0, 1, 0, 1)
        end
    else
        bar.icon:Hide()
    end


    bar.progress:ClearAllPoints()
    if showIcon and iconPos == "RIGHT" then
        bar.progress:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1)
        bar.progress:SetPoint("BOTTOMRIGHT", bar.icon, "BOTTOMLEFT", -1, 0)
    elseif showIcon then
        bar.progress:SetPoint("TOPLEFT", bar.icon, "TOPRIGHT", 1, 0)
        bar.progress:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -1, 1)
    else
        bar.progress:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, -1)
        bar.progress:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -1, 1)
    end





    local texturePath = db.targetedListTexture or DF.STOCK_BAR_TEXTURE
    if bar._lastTexturePath ~= texturePath then
        DF:SafeSetStatusBarTexture(bar.progress, texturePath)
        bar._lastTexturePath = texturePath
    end


    local bgAlpha = db.targetedListBackgroundAlpha or 0.6
    bar.bg:SetColorTexture(0, 0, 0, bgAlpha)





    if bar.border then
        DF.Border:Apply(bar.border, DF.Border:BuildSpec(db, "targetedList"))
    end


    local fontName = db.targetedListFont or "Friz Quadrata TT"
    local fontSize = db.targetedListFontSize or 12
    local outline = db.targetedListFontOutline or ""



    local spellNameFontSize = db.targetedListSpellNameFontSize
    if not spellNameFontSize or spellNameFontSize == 0 then spellNameFontSize = fontSize end
    local targetNameFontSize = db.targetedListTargetNameFontSize
    if not targetNameFontSize or targetNameFontSize == 0 then targetNameFontSize = fontSize end

    DF:SafeSetFont(bar.spellName, fontName, spellNameFontSize, outline)
    DF:SafeSetFont(bar.targetName, fontName, targetNameFontSize, outline)
    if bar.interruptText then
        local intFontSize = db.targetedListInterruptTextFontSize
        if not intFontSize or intFontSize == 0 then intFontSize = fontSize end
        DF:SafeSetFont(bar.interruptText, fontName, intFontSize, outline)
    end
    if bar.duration then
        local durFontSize = db.targetedListDurationFontSize
        if not durFontSize or durFontSize == 0 then durFontSize = fontSize end
        DF:SafeSetFont(bar.duration, fontName, durFontSize, outline)
    end






    bar.duration:SetShown(db.targetedListShowDuration ~= false)
end


local function TargetedList_ResetBar(pool, bar)
    bar:Hide()
    bar:SetAlpha(1)
    bar:ClearAllPoints()
    bar.casterUnit = nil
    bar.spellId = nil
    bar.isChannel = nil
    bar.testAnim = nil
    bar.progress:SetValue(0)
    bar.progress:SetStatusBarColor(1, 0.2, 0.2, 1)
    bar.spellName:SetText("")
    bar.targetName:SetText("")
    if bar.duration then
        bar.duration:SetText("")





        bar.duration:SetAlpha(1)
    end
    bar._testDuration = nil





    bar._hasTimerDuration = nil
    bar.icon:SetTexture(nil)
    bar._lastTexturePath = nil



    bar._appearanceVersion = nil
    if bar.highlightFrame then
        bar.highlightFrame:Hide()
    end
    if bar.selfTargetFrame then
        bar.selfTargetFrame:SetAlpha(0)
    end
    if bar.interruptText then
        bar.interruptText:SetText("")
        bar.interruptText:Hide()
    end
end





local targetedListBarPoolAvailable = {}

local function TargetedList_AcquireBar()
    local parent = TargetedList_EnsureContainer()
    local bar = table.remove(targetedListBarPoolAvailable)
    if not bar then
        bar = TargetedList_BuildBar(parent)
    end

    local db = DF.db and DF.db.party
    if db then TargetedList_ApplyBarAppearance(bar, db) end
    return bar
end

local function TargetedList_ReleaseBar(bar)
    TargetedList_ResetBar(nil, bar)
    table.insert(targetedListBarPoolAvailable, bar)
end



local targetedListBarPool = {
    Acquire = function(self) return TargetedList_AcquireBar() end,
    Release = function(self, bar) return TargetedList_ReleaseBar(bar) end,
}












local function TargetedList_ShowBar(bar, db)
    if not bar then return end
    if db and db.targetedListImportantOnly
       and TL_C_Spell_IsSpellImportant
       and bar.SetShownFromBoolean
       and bar.spellId ~= nil then
        bar:SetShownFromBoolean(TL_C_Spell_IsSpellImportant(bar.spellId), true, false)
    else
        bar:Show()
    end
end

local function TargetedList_EnsureBarPool()
    TargetedList_EnsureContainer()
    return targetedListBarPool
end










local function TargetedList_ApplySelfTargetOverlay(bar, rec, party)
    if not bar.selfTargetFrame then return end


    if party and party.targetedListSelfTargetColorEnabled then
        local sc = party.targetedListSelfTargetColor or {r = 1, g = 0.85, b = 0.1, a = 0.4}
        bar.selfTargetTex:SetColorTexture(sc.r, sc.g, sc.b, sc.a or 0.4)
        if rec.isTestCast then
            bar.selfTargetFrame:SetAlpha(rec.testIsTargetingPlayer and 1 or 0)
        elseif bar.selfTargetFrame.SetAlphaFromBoolean then


            local isTargetingPlayer = UnitIsUnit(rec.casterUnit .. "target", "player")
            bar.selfTargetFrame:SetAlphaFromBoolean(isTargetingPlayer, 1, 0)
        else
            bar.selfTargetFrame:SetAlpha(0)
        end
    else
        bar.selfTargetFrame:SetAlpha(0)
    end
end












function TargetedList_ApplyBarContent(bar, activeRec)
    local casterUnit = activeRec.casterUnit
    local spellId = activeRec.spellId
    local isTest = activeRec.isTestCast



    bar.casterUnit = casterUnit


    bar.spellId = spellId



    if isTest and activeRec.testSpellName then
        bar.spellName:SetText(activeRec.testSpellName)
    elseif TL_C_Spell_GetSpellName then
        bar.spellName:SetText(TL_C_Spell_GetSpellName(spellId) or "")
    end


    if isTest and activeRec.testSpellTexture then
        bar.icon:SetTexture(activeRec.testSpellTexture)
    elseif TL_C_Spell_GetSpellTexture then
        bar.icon:SetTexture(TL_C_Spell_GetSpellTexture(spellId))
    end



    local party = DF.db and DF.db.party
    local arrowPrefix = (party and party.targetedListShowArrowPrefix) and "> " or ""
    local arrowSuffix = (party and party.targetedListShowArrowSuffix) and " <" or ""
    if isTest and activeRec.testTargetName then
        bar.targetName:SetText(arrowPrefix .. activeRec.testTargetName .. arrowSuffix)
    else





        if TL_UnitShouldDisplaySpellTargetName and TL_UnitShouldDisplaySpellTargetName(casterUnit) then
            local targetName = TL_UnitSpellTargetName(casterUnit)
            if arrowPrefix ~= "" or arrowSuffix ~= "" then
                bar.targetName:SetFormattedText("%s%s%s", arrowPrefix, targetName, arrowSuffix)
            else
                bar.targetName:SetText(targetName)
            end
        else
            bar.targetName:SetText("")
        end
    end



    local useClassColor = party and party.targetedListTargetNameClassColor
    if useClassColor and TL_C_ClassColor and TL_C_ClassColor.GetClassColor then




        local color
        if isTest then
            local targetClass = activeRec.testTargetClass
            if targetClass then
                color = TL_C_ClassColor.GetClassColor(targetClass)
            end
        elseif TL_UnitShouldDisplaySpellTargetName and TL_UnitShouldDisplaySpellTargetName(casterUnit) then
            color = TL_C_ClassColor.GetClassColor(TL_UnitSpellTargetClass(casterUnit))
        end
        if color then
            bar.targetName:SetTextColor(color.r, color.g, color.b, 1)
        else
            bar.targetName:SetTextColor(1, 1, 1, 1)
        end
    else
        bar.targetName:SetTextColor(1, 1, 1, 1)
    end




    if activeRec.testFrozenFill then
        bar.progress:SetMinMaxValues(0, 1)
        bar.progress:SetValue(activeRec.testFrozenFill)
        bar._testDuration = nil
    elseif activeRec.fadingStartedAt then

        bar._testDuration = nil
    elseif isTest and activeRec.testCastDuration then
        local cutoff = activeRec.testInterruptAt or activeRec.testCastDuration
        local elapsed = TL_GetTime() - activeRec.startTime
        local pct = math.min(1, math.max(0, elapsed / cutoff))
        bar.progress:SetMinMaxValues(0, 1)
        bar.progress:SetValue(pct)

        bar._testDuration = { startTime = activeRec.startTime, totalDuration = cutoff }
    elseif activeRec.duration and bar.progress.SetTimerDuration then
        local direction = (activeRec.isChannel)
            and Enum.StatusBarTimerDirection.RemainingTime
            or Enum.StatusBarTimerDirection.ElapsedTime
        bar.progress:SetTimerDuration(activeRec.duration,
            Enum.StatusBarInterpolation.Immediate, direction)
        bar._testDuration = nil





        bar._hasTimerDuration = true
    else




        bar._hasTimerDuration = nil
    end




    local interruptibleColor = party and party.targetedListInterruptibleColor
        or {r=1, g=0.2, b=0.2, a=1}
    local uninterruptibleColor = party and party.targetedListUninterruptibleColor
        or {r=0.5, g=0.5, b=0.5, a=1}
    if isTest then
        local c = activeRec.uninterruptible and uninterruptibleColor or interruptibleColor
        bar.progress:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
    elseif activeRec.uninterruptible ~= nil and bar.progress.GetStatusBarTexture then
        local tex = bar.progress:GetStatusBarTexture()
        if tex and tex.SetVertexColorFromBoolean then
            tex:SetVertexColorFromBoolean(activeRec.uninterruptible,
                uninterruptibleColor, interruptibleColor)
        else
            bar.progress:SetStatusBarColor(
                interruptibleColor.r, interruptibleColor.g,
                interruptibleColor.b, interruptibleColor.a)
        end
    else
        bar.progress:SetStatusBarColor(
            interruptibleColor.r, interruptibleColor.g,
            interruptibleColor.b, interruptibleColor.a)
    end






    if party and party.targetedListImportantOnly
       and TL_C_Spell_IsSpellImportant
       and bar.SetShownFromBoolean then









        if DF.DebugActive and DF:DebugActive("TARGETEDLIST") then
            DF:Debug("TARGETEDLIST", "  ^ important-only filter is ON: visibility set from a secret value we cannot read")
        end
        local isImportant = TL_C_Spell_IsSpellImportant(spellId)
        bar:SetShownFromBoolean(isImportant, true, false)
    else
        if bar.SetShownFromBoolean then
            bar:SetShownFromBoolean(true, true, false)
        end
    end






    if bar.highlightFrame then
        if party and party.targetedListHighlightImportant then
            local hc = party.targetedListHighlightColor or {r=1, g=0.8, b=0}
            bar.highlightBorder = bar.highlightBorder or DF.Border:New(bar.highlightFrame)



            DF.Border:Apply(bar.highlightBorder, {
                enabled = true, size = 2, inset = 0, style = "SOLID",
                color = { r = hc.r, g = hc.g, b = hc.b, a = hc.a or 1 },
            })
            bar.highlightFrame:Show()
            if isTest and activeRec.testIsImportant ~= nil then

                bar.highlightFrame:SetShown(activeRec.testIsImportant)
            elseif TL_C_Spell_IsSpellImportant then
                local isImportant = TL_C_Spell_IsSpellImportant(spellId)
                bar.highlightFrame:SetAlphaFromBoolean(isImportant)
            else
                bar.highlightFrame:Hide()
            end
        else
            bar.highlightFrame:Hide()
        end
    end



    if not activeRec.fadingStartedAt then
        if bar.interruptText then bar.interruptText:Hide() end
        bar.spellName:SetShown(party and party.targetedListShowSpellName ~= false)
        bar.targetName:SetShown(party and party.targetedListShowTargetName ~= false)
    end


    if not activeRec.fadingStartedAt then
        if party and party.targetedListHideOwnCasts
           and bar.SetAlphaFromBoolean then
            local isTargetingPlayer = UnitIsUnit(casterUnit .. "target", "player")
            bar:SetAlphaFromBoolean(isTargetingPlayer, 0, 1)
        else
            bar:SetAlpha(1)
        end
    end




    TargetedList_ApplySelfTargetOverlay(bar, activeRec, party)
end







local function TargetedList_LayoutBars()
    if not targetedListContainer then return end
    local db = DF.db and DF.db.party
    if not db then return end

    local cw, ch = TargetedList_ComputeContainerSize(db)
    local x = db.targetedListX or 0
    local y = db.targetedListY or -10
    targetedListContainer:ClearAllPoints()
    targetedListContainer:SetPoint("CENTER", UIParent, "CENTER", x, y)
    targetedListContainer:SetSize(cw, ch)

    local barW = db.targetedListWidth or 240
    local barH = db.targetedListHeight or 22
    local spacing = db.targetedListSpacing or 2
    local growth = db.targetedListGrowth or "DOWN"





    local maxBarsLocal = db.targetedListMaxBars or 6
    local maxSlot = #activeBars


    for i = maxBarsLocal, 1, -1 do
        if activeBars[i] then maxSlot = i; break end
    end

    for i = 1, maxSlot do
        local bar = activeBars[i]
        if bar then
            bar:SetSize(barW, barH)
            bar:ClearAllPoints()
            if growth == "UP" then
                bar:SetPoint("BOTTOM", targetedListContainer, "BOTTOM",
                    0, (i - 1) * (barH + spacing))
            else
                bar:SetPoint("TOP", targetedListContainer, "TOP",
                    0, -(i - 1) * (barH + spacing))
            end
            TargetedList_ApplyBarAppearance(bar, db)
            TargetedList_ApplyTextLayout(bar, db)
            TargetedList_ShowBar(bar, db)
        end
    end
end











local function TargetedList_ReleaseAllActiveBars()
    for i = #activeBars, 1, -1 do
        local bar = activeBars[i]
        if bar then targetedListBarPool:Release(bar) end
        activeBars[i] = nil
    end
    wipe(casterToBar)
    wipe(casterToSlot)
    nextFreeSlot = 1
end










local TARGETEDLIST_STYLE_PRESETS = {
    DEFAULT = {
        targetedListWidth = 240,
        targetedListHeight = 22,
        targetedListSpacing = 2,
        targetedListShowIcon = true,
        targetedListIconPosition = "LEFT",
        targetedListZoomIcon = true,
        targetedListShowSpellName = true,
        targetedListShowTargetName = true,
        targetedListShowDuration = true,
        targetedListShowBorder = true,
        targetedListBackgroundAlpha = 0.6,
        targetedListFontSize = 12,
    },
    COMPACT = {
        targetedListWidth = 200,
        targetedListHeight = 16,
        targetedListSpacing = 1,
        targetedListShowIcon = true,
        targetedListIconPosition = "LEFT",
        targetedListZoomIcon = true,
        targetedListShowSpellName = true,
        targetedListShowTargetName = true,
        targetedListShowDuration = true,
        targetedListShowBorder = true,
        targetedListBackgroundAlpha = 0.6,
        targetedListFontSize = 10,
    },
    DETAILED = {
        targetedListWidth = 280,
        targetedListHeight = 30,
        targetedListSpacing = 3,
        targetedListShowIcon = true,
        targetedListIconPosition = "LEFT",
        targetedListZoomIcon = true,
        targetedListShowSpellName = true,
        targetedListShowTargetName = true,
        targetedListShowDuration = true,
        targetedListShowBorder = true,
        targetedListBackgroundAlpha = 0.7,
        targetedListFontSize = 14,
    },
    MINIMAL = {
        targetedListWidth = 180,
        targetedListHeight = 14,
        targetedListSpacing = 1,
        targetedListShowIcon = false,
        targetedListIconPosition = "LEFT",
        targetedListZoomIcon = true,
        targetedListShowSpellName = true,
        targetedListShowTargetName = true,
        targetedListShowDuration = false,
        targetedListShowBorder = false,
        targetedListBackgroundAlpha = 0.4,
        targetedListFontSize = 10,
    },
}

function DF:ApplyTargetedListPreset(presetName)
    local preset = TARGETEDLIST_STYLE_PRESETS[presetName]
    if not preset then return end
    local party = DF.db and DF.db.party
    if not party then return end

    for k, v in pairs(preset) do
        party[k] = v
    end
    party.targetedListStylePreset = presetName

    DF:UpdateTargetedListLayout()
end











local targetedListFadeTicker = nil

local function TargetedList_HasAnyFadingRecord()
    for _, rec in pairs(activeTargetedListCasts) do
        if rec.fadingStartedAt then return true end
    end
    return false
end




TargetedList_StartFadeTicker = function()
    if targetedListFadeTicker then return end
    if not C_Timer or not C_Timer.NewTicker then return end
    targetedListFadeTicker = C_Timer.NewTicker(0.05, function()
        if not TargetedList_HasAnyFadingRecord() then
            if targetedListFadeTicker then
                targetedListFadeTicker:Cancel()
                targetedListFadeTicker = nil
            end
            return
        end
        if DF._TargetedListRender then
            DF._TargetedListRender()
        end
    end)
end


local targetedListSortBuf = {}






local function TargetedList_SortNewestFirst(a, b)
    return (a.startTime or 0) > (b.startTime or 0)
end
local function TargetedList_SortOldestFirst(a, b)
    return (a.startTime or 0) < (b.startTime or 0)
end















local function TargetedList_Render()
    TargetedList_EnsureBarPool()

    local db = DF.db and DF.db.party
    local maxBars = (db and db.targetedListMaxBars) or 6
    local now = TL_GetTime()



    for unit, rec in pairs(activeTargetedListCasts) do
        if rec.fadingStartedAt
           and (now - rec.fadingStartedAt) >= (rec.fadingDuration or 0) then
            activeTargetedListCasts[unit] = nil
            local bar = casterToBar[unit]
            if bar then
                targetedListBarPool:Release(bar)
                casterToBar[unit] = nil
            end
            casterToSlot[unit] = nil
        end
    end





    for unit, bar in pairs(casterToBar) do
        if not activeTargetedListCasts[unit] then
            targetedListBarPool:Release(bar)
            casterToBar[unit] = nil
            casterToSlot[unit] = nil
        end
    end




    for unit, rec in pairs(activeTargetedListCasts) do
        if not casterToBar[unit] then
            local bar = targetedListBarPool:Acquire()
            casterToBar[unit] = bar



            if not casterToSlot[unit] then
                local slot = 1
                local usedSlots = {}
                for _, s in pairs(casterToSlot) do usedSlots[s] = true end
                while usedSlots[slot] do slot = slot + 1 end
                casterToSlot[unit] = slot
            end

            TargetedList_ApplyBarContent(bar, rec)
        end
    end


    for unit, rec in pairs(activeTargetedListCasts) do
        if rec.fadingStartedAt then
            local bar = casterToBar[unit]
            if bar then



                local elapsed = now - rec.fadingStartedAt
                local dur = rec.fadingDuration or 0.25
                local pct = 1 - math.min(1, math.max(0, elapsed / dur))
                bar:SetAlpha(pct)
                if rec.wasInterrupted then




                    bar.progress:SetMinMaxValues(0, 1)
                    bar.progress:SetValue(1)
                    bar.progress:SetStatusBarColor(1, 0.95, 0.2, 1)
                    if bar.interruptText then
                        bar.spellName:Hide()
                        bar.targetName:Hide()
                        if bar.duration then bar.duration:Hide() end
                        if rec.isTestCast and rec.testInterrupterName then
                            bar.interruptText:SetFormattedText(DF.L["Interrupted: %s"],
                                rec.testInterrupterName)

                            if rec.testInterrupterClass and TL_C_ClassColor
                               and TL_C_ClassColor.GetClassColor then
                                local col = TL_C_ClassColor.GetClassColor(rec.testInterrupterClass)
                                if col then
                                    bar.interruptText:SetTextColor(col.r, col.g, col.b, 1)
                                end
                            end
                        elseif rec.interrupterGuid and TL_UnitNameFromGUID then


                            bar.interruptText:SetFormattedText(DF.L["Interrupted: %s"],
                                TL_UnitNameFromGUID(rec.interrupterGuid) or "")
                            if TL_UnitClassFromGUID and TL_C_ClassColor
                               and TL_C_ClassColor.GetClassColor then
                                local _, iClass = TL_UnitClassFromGUID(
                                    rec.interrupterGuid)
                                if iClass then
                                    local col = TL_C_ClassColor.GetClassColor(iClass)
                                    if col then
                                        bar.interruptText:SetTextColor(
                                            col.r, col.g, col.b, 1)
                                    end
                                end
                            end
                        end
                        bar.interruptText:Show()
                    end
                end
            end
        end
    end





    for unit, rec in pairs(activeTargetedListCasts) do
        if not rec.fadingStartedAt then
            local bar = casterToBar[unit]
            if bar then
                TargetedList_ApplySelfTargetOverlay(bar, rec, db)
            end
        end
    end


    local sortOrder = (db and db.targetedListSortOrder) or "NEWEST"

    wipe(activeBars)
    local count = 0

    if sortOrder == "STATIC" then



        for unit, rec in pairs(activeTargetedListCasts) do
            local slot = casterToSlot[unit]
            local bar = casterToBar[unit]
            if bar and slot and slot <= maxBars then
                activeBars[slot] = bar
                TargetedList_ShowBar(bar, db)
                if slot > count then count = slot end
            elseif bar then
                bar:Hide()
            end
        end
    else

        wipe(targetedListSortBuf)
        for unit, rec in pairs(activeTargetedListCasts) do
            targetedListSortBuf[#targetedListSortBuf + 1] = rec
        end

        if sortOrder == "OLDEST" then
            table.sort(targetedListSortBuf, TargetedList_SortOldestFirst)
        else
            table.sort(targetedListSortBuf, TargetedList_SortNewestFirst)
        end

        for i = 1, #targetedListSortBuf do
            local rec = targetedListSortBuf[i]
            local bar = casterToBar[rec.casterUnit]
            if bar then
                count = count + 1
                if count <= maxBars then
                    activeBars[count] = bar
                    TargetedList_ShowBar(bar, db)
                else
                    bar:Hide()
                end
            end
        end
        wipe(targetedListSortBuf)
    end


    if targetedListContainer then
        if count > 0 then
            targetedListContainer:Show()
        else
            targetedListContainer:Hide()
        end
    end

    TargetedList_LayoutBars()
end



DF._TargetedListRender = TargetedList_Render




DF._TargetedListTransitionToChannel = function(casterUnit, rec)
    local bar = casterToBar[casterUnit]
    if bar then
        TargetedList_ApplyBarContent(bar, rec)
    end
end














local TARGETED_LIST_TEST_SPELLS = {

    {spellId = 196408, isChannel = false, uninterruptible = false},
    {spellId = 260189, isChannel = true,  uninterruptible = false},
    {spellId = 204242, isChannel = false, uninterruptible = true},
    {spellId = 207982, isChannel = false, uninterruptible = false},
    {spellId = 205708, isChannel = true,  uninterruptible = false},
    {spellId = 229714, isChannel = false, uninterruptible = true},
}

local function TargetedList_GetTestTargetName(index)
    local units = DF.TestData and DF.TestData.units
    if not units or #units == 0 then return "Target" end
    local u = units[((index - 1) % #units) + 1]
    return u and u.name or "Target"
end

local function TargetedList_GetTestTargetClass(index)
    local units = DF.TestData and DF.TestData.units
    if not units or #units == 0 then return nil end
    local u = units[((index - 1) % #units) + 1]
    return u and u.class or nil
end











local targetedListTestTicker = nil
local targetedListTestNextId = 1


local function TargetedList_SpawnTestCast()
    local db = DF.db and DF.db.party
    if not db then return end


    local idx = ((targetedListTestNextId - 1) % #TARGETED_LIST_TEST_SPELLS) + 1
    local spec = TARGETED_LIST_TEST_SPELLS[idx]
    local tIdx = ((targetedListTestNextId - 1) % 5) + 1
    local targetName = TargetedList_GetTestTargetName(tIdx)
    local targetClass = TargetedList_GetTestTargetClass(tIdx)


    local spellName = TL_C_Spell_GetSpellName and TL_C_Spell_GetSpellName(spec.spellId) or "Test Spell"
    local spellTexture = TL_C_Spell_GetSpellTexture and TL_C_Spell_GetSpellTexture(spec.spellId)

    local castDuration = 2 + (targetedListTestNextId % 5) * 1.0
    local willInterrupt = (targetedListTestNextId % 3 == 0)
    local key = "test-" .. targetedListTestNextId
    targetedListTestNextId = targetedListTestNextId + 1



    local interruptAt = nil
    if willInterrupt then
        interruptAt = castDuration * (0.4 + (targetedListTestNextId % 5) * 0.1)
    end

    activeTargetedListCasts[key] = {
        isTestCast       = true,
        spellId          = spec.spellId,
        isChannel        = spec.isChannel or false,
        startTime        = TL_GetTime(),
        casterUnit       = key,
        uninterruptible  = spec.uninterruptible or false,

        testSpellName    = spellName,
        testSpellTexture = spellTexture,
        testTargetName   = targetName,
        testTargetClass  = targetClass,
        testCastDuration = castDuration,
        testWillInterrupt = willInterrupt,
        testInterruptAt  = interruptAt,

        testInterrupterName = willInterrupt and targetName or nil,
        testInterrupterClass = willInterrupt and targetClass or nil,

        testIsImportant = (targetedListTestNextId % 2 == 0),

        testIsTargetingPlayer = (targetedListTestNextId % 3 == 1),
    }




end




local function TargetedList_UpdateTestProgress()


    local now = TL_GetTime()
    for unit, bar in pairs(casterToBar) do
        local rec = activeTargetedListCasts[unit]
        if rec and rec.isTestCast and rec.testCastDuration
           and not rec.fadingStartedAt and not rec.testFrozenFill then
            local cutoff = rec.testInterruptAt or rec.testCastDuration
            local elapsed = now - rec.startTime
            local pct = math.min(1, math.max(0, elapsed / cutoff))
            bar.progress:SetMinMaxValues(0, 1)
            bar.progress:SetValue(pct)
        end
    end
end




local function TargetedList_UpdateTestCasts()
    local db = DF.db and DF.db.party
    if not db then return end
    local now = TL_GetTime()
    local fadeDuration = db.targetedListFadeOutDuration or 0.25
    local flashDuration = db.targetedListInterruptedFlashDuration or 1.0
    local needsRender = false

    for key, rec in pairs(activeTargetedListCasts) do
        if rec.isTestCast and not rec.fadingStartedAt then
            local elapsed = now - rec.startTime
            local cutoff = rec.testInterruptAt or rec.testCastDuration or 3
            if elapsed >= cutoff then
                local wasInt = rec.testWillInterrupt
                rec.fadingStartedAt = now
                rec.fadingDuration = wasInt and flashDuration or fadeDuration
                rec.wasInterrupted = wasInt
                needsRender = true
                TargetedList_StartFadeTicker()
            end
        end
    end



    if needsRender then
        TargetedList_Render()
    end
end

function DF:ShowTestTargetedList()



    if targetedListTestTicker then
        targetedListTestTicker:Cancel()
        targetedListTestTicker = nil
    end

    if targetedListFadeTicker then
        targetedListFadeTicker:Cancel()
        targetedListFadeTicker = nil
    end

    targetedListTestActive = true
    TargetedList_EnsureContainer()
    TargetedList_EnsureBarPool()


    for key in pairs(activeTargetedListCasts) do
        if type(key) == "string" and key:sub(1, 5) == "test-" then
            activeTargetedListCasts[key] = nil
            local bar = casterToBar[key]
            if bar then
                targetedListBarPool:Release(bar)
                casterToBar[key] = nil
            end
        end
    end
    wipe(activeBars)
    targetedListTestNextId = 1

    local db = DF.db and DF.db.party
    local maxBars = (db and db.targetedListMaxBars) or 6
    local animate = db and db.testAnimateTargetedList

    if animate then

        local initialCount = math.min(maxBars, 4)
        for i = 1, initialCount do
            TargetedList_SpawnTestCast()
        end
        TargetedList_Render()


        if not targetedListTestTicker and C_Timer and C_Timer.NewTicker then
            local spawnInterval = 2.0
            local spawnTimer = 0
            targetedListTestTicker = C_Timer.NewTicker(0.05, function()
                if not targetedListTestActive then
                    if targetedListTestTicker then
                        targetedListTestTicker:Cancel()
                        targetedListTestTicker = nil
                    end
                    return
                end


                TargetedList_UpdateTestCasts()


                TargetedList_UpdateTestProgress()


                spawnTimer = spawnTimer + 0.05
                if spawnTimer >= spawnInterval then
                    spawnTimer = 0
                    local count = 0
                    for _, rec in pairs(activeTargetedListCasts) do
                        if rec.isTestCast and not rec.fadingStartedAt then
                            count = count + 1
                        end
                    end
                    if count < ((DF.db and DF.db.party and DF.db.party.targetedListMaxBars) or 6) then
                        TargetedList_SpawnTestCast()
                        TargetedList_Render()
                    end
                end
            end)
        end
    else




        for i = 1, maxBars do
            TargetedList_SpawnTestCast()
            local key = "test-" .. (targetedListTestNextId - 1)
            local rec = activeTargetedListCasts[key]
            if rec then



                rec.testFrozenFill = 0.2 + ((i - 1) * 0.12) % 0.6
                rec.testCastDuration = 99999
                rec.testInterruptAt = nil
                rec.testWillInterrupt = false



                if maxBars >= 3 and i == 3 then
                    rec.fadingStartedAt = TL_GetTime()
                    rec.fadingDuration = 99999
                    rec.wasInterrupted = true
                    rec.testFrozenFill = 0.55
                    rec.testInterrupterName = TargetedList_GetTestTargetName(
                        ((i + 1) % 5) + 1)
                    rec.testInterrupterClass = TargetedList_GetTestTargetClass(
                        ((i + 1) % 5) + 1)
                elseif i == maxBars and maxBars ~= 3 then
                    rec.fadingStartedAt = TL_GetTime()
                    rec.fadingDuration = 99999
                    rec.wasInterrupted = true
                    rec.testFrozenFill = 0.7
                    rec.testInterrupterName = TargetedList_GetTestTargetName(
                        ((i + 2) % 5) + 1)
                    rec.testInterrupterClass = TargetedList_GetTestTargetClass(
                        ((i + 2) % 5) + 1)
                end
            end
        end
        TargetedList_Render()
    end
end

function DF:HideTestTargetedList()
    targetedListTestActive = false

    if targetedListTestTicker then
        targetedListTestTicker:Cancel()
        targetedListTestTicker = nil
    end

    for key in pairs(activeTargetedListCasts) do
        if type(key) == "string" and key:sub(1, 5) == "test-" then
            activeTargetedListCasts[key] = nil
            local bar = casterToBar[key]
            if bar then
                targetedListBarPool:Release(bar)
                casterToBar[key] = nil
            end
            casterToSlot[key] = nil
        end
    end

    wipe(activeBars)
    local count = 0
    for unit, bar in pairs(casterToBar) do
        count = count + 1
        activeBars[count] = bar
    end
    if targetedListContainer then
        if count > 0 then
            TargetedList_LayoutBars()
        else
            targetedListContainer:Hide()
        end
    end
end



local _TargetedList_ReleaseAllBars_Prev = TargetedList_ReleaseAllBars
TargetedList_ReleaseAllBars = function()
    _TargetedList_ReleaseAllBars_Prev()
    TargetedList_ReleaseAllActiveBars()
    if targetedListContainer then
        targetedListContainer:Hide()
    end
end
DF._TargetedListReleaseAllBars = TargetedList_ReleaseAllBars









local _TargetedList_DelayedPickup_Prev = TargetedList_DelayedPickup
TargetedList_DelayedPickup = function(...)
    _TargetedList_DelayedPickup_Prev(...)
    TargetedList_Render()
end

local _TargetedList_OnCastStop_Prev = TargetedList_OnCastStop
TargetedList_OnCastStop = function(...)
    _TargetedList_OnCastStop_Prev(...)
    TargetedList_Render()
end

local _TargetedList_OnInterruptibility_Prev = TargetedList_OnInterruptibilityChange
TargetedList_OnInterruptibilityChange = function(...)
    _TargetedList_OnInterruptibility_Prev(...)
    TargetedList_Render()
end

DF._TargetedListProcessCastStart = TargetedList_ProcessCastStart
DF._TargetedListPickupInProgressCast = TargetedList_PickupInProgressCast
DF._TargetedListOnCastStop = TargetedList_OnCastStop
DF._TargetedListOnCastUpdate = TargetedList_OnCastUpdate
DF._TargetedListOnInterruptibilityChange = TargetedList_OnInterruptibilityChange
DF._TargetedListOnTargetChange = TargetedList_OnTargetChange
DF._TargetedListValidateAll = TargetedList_ValidateTrackedBars













function DF:InitTargetedList()


    TargetedList_EnsureContainer()
end



function DF:UpdateTargetedListLayout()
    targetedListLayoutVersion = targetedListLayoutVersion + 1




    for unit, bar in pairs(casterToBar) do
        local rec = activeTargetedListCasts[unit]
        if rec then
            TargetedList_ApplyBarContent(bar, rec)
        end
    end
    TargetedList_Render()
end






function DF:LightweightUpdateTargetedListBarColor()
    local db = DF.db and DF.db.party
    if not db then return end
    local interColor = db.targetedListInterruptibleColor or {r=1, g=0.2, b=0.2, a=1}
    local uninterColor = db.targetedListUninterruptibleColor or {r=0.5, g=0.5, b=0.5, a=1}
    for unit, bar in pairs(casterToBar) do
        local rec = activeTargetedListCasts[unit]
        if rec and not rec.fadingStartedAt then
            if rec.isTestCast then
                local c = rec.uninterruptible and uninterColor or interColor
                bar.progress:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
            elseif rec.uninterruptible ~= nil then
                local tex = bar.progress:GetStatusBarTexture()
                if tex and tex.SetVertexColorFromBoolean then
                    tex:SetVertexColorFromBoolean(rec.uninterruptible,
                        uninterColor, interColor)
                end
            end
        end
    end
end

function DF:LightweightUpdateTargetedListBorderColor()
    local db = DF.db and DF.db.party
    if not db then return end


    for _, bar in pairs(casterToBar) do
        if bar.border then
            DF.Border:Apply(bar.border, DF.Border:BuildSpec(db, "targetedList"))
        end
    end
end

function DF:LightweightUpdateTargetedListHighlightColor()
    local db = DF.db and DF.db.party
    if not db then return end
    local hc = db.targetedListHighlightColor or {r=1, g=0.8, b=0}
    for _, bar in pairs(casterToBar) do
        if bar.highlightFrame and bar.highlightFrame:IsShown() and bar.highlightBorder then



            DF.Border:Apply(bar.highlightBorder, {
                enabled = true, size = 2, inset = 0, style = "SOLID",
                color = { r = hc.r, g = hc.g, b = hc.b, a = hc.a or 1 },
            })
        end
    end
end


function DF:ToggleTargetedList(enabled)
    if enabled then
        DF:InitTargetedList()
        TargetedList_Render()
    else
        TargetedList_ReleaseAllBars()
    end


    DF:UpdateTargetedSpellEventRegistration()
end





function DF:InitTargetedSpells()















    if GetPersonalDB().personalTargetedSpellEnabled then
        DF:TogglePersonalTargetedSpells(true)
    end





    if DF.InitTargetedList then
        DF:InitTargetedList()
    end

    DF:UpdateTargetedSpellEventRegistration()
end
