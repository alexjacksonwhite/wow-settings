local addonName, DF = ...






local format = string.format






local issecretvalue = issecretvalue or function() return false end

local PinnedFrames = {}
DF.PinnedFrames = PinnedFrames


PinnedFrames.containers = {}
PinnedFrames.headers = {}
PinnedFrames.labels = {}
PinnedFrames.bossFrames = {}
PinnedFrames.bossHandlers = {}
PinnedFrames.testFrames = {}
PinnedFrames.testContainers = {}
PinnedFrames.initialized = false
PinnedFrames.currentMode = nil










local function GetPinnedModeDB()
    return IsInRaid() and DF:GetRaidDB() or DF:GetDB()
end

local function GetPinnedDB()
    local db = GetPinnedModeDB()
    return db and db.pinnedFrames
end






PinnedFrames.MAX_SETS = 4







function PinnedFrames:ForEachActiveFrame(callback)
    if not self.initialized then return end
    local CHILD_ATTR = DF.CHILD_ATTR
    if self.headers and CHILD_ATTR then
        for setIndex = 1, (self.MAX_SETS or 4) do
            local header = self.headers[setIndex]
            if header and header:IsShown() then
                for i = 1, 40 do
                    local child = header:GetAttribute(CHILD_ATTR[i])
                    if child and child:IsVisible() and child.unit then
                        callback(child)
                    end
                end
            end
        end
    end
    if self.bossFrames then
        for setIndex = 1, (self.MAX_SETS or 4) do
            local frames = self.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    local f = frames[i]
                    if f and f:IsShown() and f.unit then callback(f) end
                end
            end
        end
    end
end



local function GetActualMode()
    return IsInRaid() and "raid" or "party"
end







local function PinnedSoloAllowed(set)
    if DF.testMode or DF.raidTestMode then return true end
    if IsInGroup() then return true end
    return set and set.showInSoloMode == true
end



local function PinnedSetLabel(set, setIndex, isRaidMode)
    local name = set and set.name
    if not name or name == "" then name = format(DF.L["Pinned %d"], setIndex or 1) end
    return name .. " (" .. (isRaidMode and DF.L["Raid"] or DF.L["Party"]) .. ")"
end






local function PinnedPvPDormant(hlDB)
    local inPvP = (DF.IsInArena and DF:IsInArena())
        or (DF.IsInBattleground and DF:IsInBattleground())
    if not inPvP then return false end
    local disableInPvP = hlDB and hlDB.disableInPvP
    if disableInPvP == nil then disableInPvP = true end
    return disableInPvP
end







function PinnedFrames:IsPvPPaused()
    return PinnedPvPDormant(GetPinnedDB()) and true or false
end




local function PinnedSetVisible(set)
    if not set or not set.enabled then return false end
    if not PinnedSoloAllowed(set) then return false end
    return not PinnedFrames:IsPvPPaused()
end








local function GetSetBaselineDB(set, activeDB)
    local m = set and set.matchMode
    if m == "party" then return DF:GetDB("party") end
    if m == "raid"  then return DF:GetRaidDB() end
    return activeDB
end






local function GetSetFrameSize(set, db)
    db = GetSetBaselineDB(set, db)
    local w = (set and set.customWidth) or (db and db.frameWidth) or 120
    local h = (set and set.customHeight) or (db and db.frameHeight) or 50
    return w, h
end





local function GetSetGrowDirection(set)
    return (set and set.growDirection) or "HORIZONTAL"
end







local function GetSetScale(set, db)
    if set and set.scale then return set.scale end
    local b = GetSetBaselineDB(set, db or GetPinnedModeDB())
    return (b and b.frameScale) or 1.0
end








local function GetSetSpacing(set, db)
    local b = GetSetBaselineDB(set, db or GetPinnedModeDB())
    local bh, bv
    if b and b.raidUseGroups == false then
        bh, bv = (b.raidFlatHorizontalSpacing or 2), (b.raidFlatVerticalSpacing or 2)
    else
        local s = (b and b.frameSpacing) or 2
        bh, bv = s, s
    end
    local h = set and set.horizontalSpacing
    local v = set and set.verticalSpacing
    return (h ~= nil) and h or bh, (v ~= nil) and v or bv
end




local function IsFrameBorderKey(key)
    if type(key) ~= "string" then return false end
    if key == "pixelPerfect" then return true end
    return key:find("^frame") ~= nil and key:find("Border") ~= nil
end





local function GetSetBorderDB(set, baselineDB)
    if set and set.borderOverride then return set end
    return baselineDB
end








local AURA_INDICATOR_ICON_KEYS = {
    defensiveIconEnabled   = true,
    missingBuffIconEnabled = true,
}






local function EnumerableDB(db)
    if db ~= nil and db == DF._raidProxy then
        return DF._realRaidDB or db
    end
    return db
end

local function BuildPinnedEffDB(base, hideAuras, hideIcons)
    if not base or not (hideAuras or hideIcons) then return nil end
    local t = setmetatable({}, { __index = base })
    if hideAuras then
        t.showBuffs = false
        t.showDebuffs = false
        t.defensiveIconEnabled = false
        t.missingBuffIconEnabled = false
    end
    if hideIcons then
        for k in pairs(EnumerableDB(base)) do
            if type(k) == "string" and k:find("IconEnabled", 1, true)
               and not AURA_INDICATOR_ICON_KEYS[k] then
                t[k] = false
            end
        end
    end
    return t
end






function PinnedFrames:SeedSetBorderOverride(set, force)
    if not set then return end
    local baseDB = GetSetBaselineDB(set, GetPinnedModeDB())
    if not baseDB then return end


    for key in pairs(EnumerableDB(baseDB)) do
        if IsFrameBorderKey(key) and (force or set[key] == nil) then
            local value = baseDB[key]
            if type(value) == "table" then
                set[key] = DF:DeepCopy(value)
            else
                set[key] = value
            end
        end
    end
end




local function BorderValEqual(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) == "table" then
        for k, v in pairs(a) do if b[k] ~= v then return false end end
        for k, v in pairs(b) do if a[k] ~= v then return false end end
        return true
    end
    return a == b
end



function PinnedFrames:IsBorderOverrideChanged(set)
    if not set or not set.borderOverride then return false end
    local baseDB = GetSetBaselineDB(set, GetPinnedModeDB())
    if not baseDB then return false end
    for key, val in pairs(set) do
        if IsFrameBorderKey(key) and not BorderValEqual(val, baseDB[key]) then
            return true
        end
    end
    return false
end


local function GetSetDB(setIndex)
    local hlDB = GetPinnedDB()
    return hlDB and hlDB.sets and hlDB.sets[setIndex]
end


local function IsBossSet(set)
    return set and set.frameType == "friendlyBoss"
end



local function BuildNameList(players)
    if not players or #players == 0 then
        return ""
    end
    

    return table.concat(players, ",")
end



local function GetGroupRoster()
    local roster = {}
    local rosterNames = {}
    local numMembers = GetNumGroupMembers()
    
    if numMembers == 0 then
        local name = GetUnitName("player", true)
        roster[name] = name
        table.insert(rosterNames, name)
        return roster, rosterNames
    end
    
    local isRaid = IsInRaid()
    
    if isRaid then

        for i = 1, numMembers do
            local name = GetRaidRosterInfo(i)




            if not issecretvalue(name) and name then






                roster[name] = name
                local shortName = name:match("([^%-]+)") or name
                if shortName ~= name and roster[shortName] == nil then
                    roster[shortName] = name
                end
                table.insert(rosterNames, name)
            end
        end
    else

        local playerName = GetUnitName("player", true)
        roster[playerName] = playerName
        table.insert(rosterNames, playerName)

        for i = 1, 4 do
            local unit = "party" .. i
            if UnitExists(unit) then
                local fullName = GetUnitName(unit, true)
                if fullName then
                    local name = fullName:match("([^%-]+)") or fullName
                    roster[fullName] = fullName
                    if roster[name] == nil then
                        roster[name] = fullName
                    end
                    table.insert(rosterNames, fullName)
                end
            end
        end
    end
    
    return roster, rosterNames
end


local function IsPlayerInGroup(fullName, roster)
    roster = roster or GetGroupRoster()
    

    if roster[fullName] then
        return roster[fullName]
    end
    

    local shortName = fullName:match("([^%-]+)") or fullName
    if roster[shortName] then
        return roster[shortName]
    end
    
    return nil
end






function PinnedFrames:AutoPopulateSet(set, roster)
    if not set then return false end

    local changed = false
    roster = roster or GetGroupRoster()



    if not set.manualPlayers then set.manualPlayers = {} end
    if not set.players then set.players = {} end

    local hasAnyAutoFilter = set.autoAddTanks or set.autoAddHealers or set.autoAddDPS


    local existingPlayers = {}
    for _, p in ipairs(set.players) do
        local name = p:match("([^%-]+)") or p
        existingPlayers[name] = true
    end


    local numMembers = GetNumGroupMembers()
    if numMembers == 0 then

        local fullName = GetUnitName("player", true)
        local shortName = fullName and fullName:match("([^%-]+)") or fullName



        if set.autoAddDPS and not set.excludeSelf and shortName and not existingPlayers[shortName] then
            table.insert(set.players, fullName)
            changed = true
        end


        if hasAnyAutoFilter then
            for i = #set.players, 1, -1 do
                local playerName = set.players[i]
                if not set.manualPlayers[playerName] then

                    local pShort = playerName:match("([^%-]+)") or playerName
                    if pShort == shortName then
                        if not set.autoAddDPS or set.excludeSelf then
                            table.remove(set.players, i)
                            changed = true
                        end
                    else


                    end
                end
            end
        end

        return changed
    end














    local rosterRoles = {}
    local assignedRoles = {}
    local isRaid = IsInRaid()


    local selfFull = GetUnitName("player", true)
    local selfShort = selfFull and selfFull:match("([^%-]+)") or selfFull
    local function IsSelfName(name)
        if not name then return false end
        return name == selfFull or (name:match("([^%-]+)") or name) == selfShort
    end
    for i = 1, numMembers do
        local unit = isRaid and ("raid" .. i) or (i == 1 and "player" or "party" .. (i - 1))
        local fullName = GetUnitName(unit, true)

        if fullName then
            local shortName = fullName:match("([^%-]+)") or fullName
            local rawRole = UnitGroupRolesAssigned(unit)
            if rawRole and rawRole ~= "NONE" then
                assignedRoles[shortName] = rawRole
                assignedRoles[fullName] = rawRole
            end
            local role = rawRole
            if role == "NONE" then role = "DAMAGER" end
            rosterRoles[shortName] = role
            rosterRoles[fullName] = role


            if not existingPlayers[shortName] then
                local shouldAdd = false
                if set.autoAddTanks and role == "TANK" then
                    shouldAdd = true
                elseif set.autoAddHealers and role == "HEALER" then
                    shouldAdd = true
                elseif set.autoAddDPS and role == "DAMAGER" then
                    shouldAdd = true
                end


                if shouldAdd and set.excludeSelf and DF.UnitIsUnit(unit, "player") then
                    shouldAdd = false
                end

                if shouldAdd then
                    table.insert(set.players, fullName)
                    existingPlayers[shortName] = true
                    changed = true
                end
            end
        end
    end



    if hasAnyAutoFilter then
        for i = #set.players, 1, -1 do
            local playerName = set.players[i]


            if set.manualPlayers[playerName] then

            else




                local role = assignedRoles[playerName]
                if role then
                    local matchesFilter = false
                    if set.autoAddTanks and role == "TANK" then
                        matchesFilter = true
                    elseif set.autoAddHealers and role == "HEALER" then
                        matchesFilter = true
                    elseif set.autoAddDPS and role == "DAMAGER" then
                        matchesFilter = true
                    end


                    if set.excludeSelf and IsSelfName(playerName) then matchesFilter = false end

                    if not matchesFilter then
                        table.remove(set.players, i)
                        changed = true
                    end
                end
            end
        end
    end

    return changed
end


function PinnedFrames:CleanOfflinePlayers(set, roster)
    if not set or set.keepOfflinePlayers then return false end









    local numMembers = GetNumGroupMembers()
    if numMembers == 0 then return false end

    roster = roster or GetGroupRoster()














    local rosterCount = 0
    for _ in pairs(roster) do
        rosterCount = rosterCount + 1
    end
    if rosterCount < numMembers then
        DF:Debug("PINNED", "CleanOfflinePlayers skipped — roster not populated (%d entries for %d members)",
            rosterCount, numMembers)
        return false
    end

    local manual = set.manualPlayers
    local changed = false

    for i = #set.players, 1, -1 do
        local fullName = set.players[i]





        if (not manual or not manual[fullName]) and not IsPlayerInGroup(fullName, roster) then
            table.remove(set.players, i)
            changed = true
        end
    end

    return changed
end








local processAllSetsPending = false
function PinnedFrames:RequestProcessAllSets()
    if processAllSetsPending then return end
    processAllSetsPending = true
    C_Timer.After(0.05, function()
        processAllSetsPending = false
        PinnedFrames:ProcessAllSets()
    end)
end



local lastPausedNotified
local function NotifyPvPPauseChanged(paused)
    if paused == lastPausedNotified then return end
    lastPausedNotified = paused
    local cb = PinnedFrames.onPvPPauseChanged
    if cb then pcall(cb, paused) end
end









function PinnedFrames:ApplyPvPPause()
    local paused = self:IsPvPPaused()
    NotifyPvPPauseChanged(paused)
    if paused == (self.pvpHidden == true) then
        self.pendingPvPPause = nil
        return paused
    end
    if InCombatLockdown() then
        self.pendingPvPPause = true
        return paused
    end
    self.pendingPvPPause = nil

    local hlDB = GetPinnedDB()
    if paused then
        for i = 1, PinnedFrames.MAX_SETS do
            local set = hlDB and hlDB.sets and hlDB.sets[i]
            if set then self:SetEnabled(i, set.enabled) end

            if self.containers[i] then self.containers[i]:Hide() end
            if self.headers[i] then self.headers[i]:Hide() end
            if self.labels[i] then self.labels[i]:Hide() end
        end
        self.pvpHidden = true

        if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
        DF:Debug("PINNED", "PvP pause: pinned frames hidden")
    else
        self.pvpHidden = nil
        for i = 1, PinnedFrames.MAX_SETS do
            local set = hlDB and hlDB.sets and hlDB.sets[i]
            if set then self:SetEnabled(i, set.enabled) end
        end
        DF:Debug("PINNED", "PvP pause lifted: pinned frames restored")
    end
    return paused
end


function PinnedFrames:ProcessAllSets()
    local hlDB = GetPinnedDB()
    if not hlDB or not hlDB.sets then return false end















    if self:ApplyPvPPause() then return false end


    local anyEnabled = false
    for i = 1, PinnedFrames.MAX_SETS do
        if hlDB.sets[i] and hlDB.sets[i].enabled then
            anyEnabled = true
            break
        end
    end
    if not anyEnabled then return false end

    local roster = GetGroupRoster()
    local changed = false
    
    for i = 1, PinnedFrames.MAX_SETS do
        local set = hlDB.sets[i]
        if set then
            if self:AutoPopulateSet(set, roster) then
                changed = true
            end
            if self:CleanOfflinePlayers(set, roster) then
                changed = true
            end
        end
    end
    
    if changed then



        self:InvalidateHiddenNames()
        self:UpdateAllHeaders()
    end

    return changed
end


function PinnedFrames:UpdateBossFrameMapEntries(setIndex)
    if not DF.unitFrameMap then return end
    local frames = self.bossFrames[setIndex]
    if not frames then return end



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end

    for i = 1, 8 do
        local f = frames[i]
        if f then
            local unit = "boss" .. i
            if f:IsShown() then
                DF.unitFrameMap[unit] = f
                f.dfEventsEnabled = true
            else
                if DF.unitFrameMap[unit] == f then
                    DF.unitFrameMap[unit] = nil
                end
                f.dfEventsEnabled = false
            end
        end
    end
end


function PinnedFrames:OnBossFramesChanged()
    if not self.initialized then return end



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end

    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set and set.enabled and IsBossSet(set) then

            self:UpdateBossFrameMapEntries(setIndex)
            self:RefreshChildFrames(setIndex)



            C_Timer.After(0.05, function()
                if not InCombatLockdown() then
                    self:ApplyBossLayout(setIndex)
                    self:ResizeContainer(setIndex)
                end
            end)
        end
    end
end








local function GetContainerAnchorPoint(set)
    local horizontal = GetSetGrowDirection(set) == "HORIZONTAL"
    local frameAnchor = set.frameAnchor or "START"
    local columnAnchor = set.columnAnchor or "START"


    local xPart, yPart
    if horizontal then

        xPart = (frameAnchor == "END") and "RIGHT" or (frameAnchor == "CENTER") and "" or "LEFT"
        yPart = (columnAnchor == "END") and "BOTTOM" or (columnAnchor == "CENTER") and "" or "TOP"
    else

        yPart = (frameAnchor == "END") and "BOTTOM" or (frameAnchor == "CENTER") and "" or "TOP"
        xPart = (columnAnchor == "END") and "RIGHT" or (columnAnchor == "CENTER") and "" or "LEFT"
    end

    local anchor = yPart .. xPart
    if anchor == "" then anchor = "CENTER" end
    return anchor
end



local function AnchorFractions(point)
    local fx = (point:find("LEFT") and -0.5) or (point:find("RIGHT") and 0.5) or 0
    local fy = (point:find("TOP") and 0.5) or (point:find("BOTTOM") and -0.5) or 0
    return fx, fy
end



local FRAMES_ANCHOR_POINTS = {
    FRAMES_TOPLEFT     = "TOPLEFT",
    FRAMES_TOP         = "TOP",
    FRAMES_TOPRIGHT    = "TOPRIGHT",
    FRAMES_LEFT        = "LEFT",
    FRAMES_CENTER      = "CENTER",
    FRAMES_RIGHT       = "RIGHT",
    FRAMES_BOTTOMLEFT  = "BOTTOMLEFT",
    FRAMES_BOTTOM      = "BOTTOM",
    FRAMES_BOTTOMRIGHT = "BOTTOMRIGHT",
}























local FRAMES_TARGET_MODE = {
    ["DandersFrames:party"] = "party",
    ["DandersFrames:raid"]  = "raid",
    ["DandersFrames:group"] = "group",
}


local function FramesGlue(a)
    return type(a) == "table" and a.mode == "point" and FRAMES_TARGET_MODE[a.target] ~= nil
end


local function MirrorAnchorTo(a)
    if not FramesGlue(a) then return nil end
    local key = "FRAMES_" .. tostring(a.relPoint or "CENTER")
    return FRAMES_ANCHOR_POINTS[key] and key or nil
end

local function CopyAnchor(a)
    if type(a) ~= "table" then return nil end
    return { target = a.target, mode = a.mode, edge = a.edge, align = a.align,
             point = a.point, relPoint = a.relPoint, offsetX = a.offsetX, offsetY = a.offsetY,
             mirrorX = a.mirrorX, mirrorY = a.mirrorY, mirrorPosX = a.mirrorPosX, mirrorPosY = a.mirrorPosY }
end





function PinnedFrames.ReadXY(pos)
    local a = pos and pos.anchor
    if FramesGlue(a) then return a.offsetX or 0, a.offsetY or 0 end
    return (pos and pos.x) or 0, (pos and pos.y) or 0
end

function PinnedFrames.WriteXY(set, point, x, y)
    if not set then return end
    local pos = set.position
    if type(pos) ~= "table" then pos = {}; set.position = pos end
    if FramesGlue(pos.anchor) then
        pos.anchor.offsetX, pos.anchor.offsetY = x, y
    else
        pos.point = point or pos.point
        pos.x, pos.y = x, y
        pos.pendingRef = nil
    end
end








local function ResolveFramesAnchorTarget()
    if PinnedFrames.testModeActive then
        local raid = DF.raidTestMode and true or false
        return raid and DF.testRaidContainer or DF.testPartyContainer
    end
    return IsInRaid() and DF.raidContainer or DF.container
end



local function ResolveGlueTarget(target)
    local m = FRAMES_TARGET_MODE[target]
    if not m then return nil end
    if m == "group" then return ResolveFramesAnchorTarget() end
    if PinnedFrames.testModeActive then
        return (m == "raid") and DF.testRaidContainer or DF.testPartyContainer
    end
    return (m == "raid") and DF.raidContainer or DF.container
end













local function PositionPinnedContainer(container, set, pos, frameW, frameH)
    if not container then return end
    local growth = GetContainerAnchorPoint(set)
    local s = container:GetScale() or 1

    local a = pos and pos.anchor
    local gluePoint, glueRel, glueX, glueY
    if FramesGlue(a) then
        gluePoint, glueRel = a.point or growth, a.relPoint or "CENTER"
        glueX, glueY = a.offsetX or 0, a.offsetY or 0
    elseif a == nil then
        local relPoint = FRAMES_ANCHOR_POINTS[pos and pos.anchorTo or ""]
        if relPoint then
            gluePoint, glueRel = growth, relPoint
            glueX, glueY = (pos and pos.x) or 0, (pos and pos.y) or 0
        end
    end
    if gluePoint then
        local target = FramesGlue(a) and ResolveGlueTarget(a.target) or ResolveFramesAnchorTarget()
        if target and target ~= container then


            container:ClearAllPoints()
            container:SetPoint(gluePoint, target, glueRel, glueX / s, glueY / s)
            if FramesGlue(a) then



                local cx, cy = container:GetCenter()
                local ux, uy = UIParent:GetCenter()
                if cx and ux then
                    local ratio = container:GetEffectiveScale() / UIParent:GetEffectiveScale()
                    pos.point, pos.x, pos.y = "CENTER", cx * ratio - ux, cy * ratio - uy
                end
            end
            return
        end
    end

    local point = (pos and pos.point) or growth
    local x = ((pos and pos.x) or 0) / s
    local y = ((pos and pos.y) or 0) / s
    container:ClearAllPoints()



    container:SetPoint(point, UIParent, (pos and pos.pendingRef) or "CENTER", x, y)
end


















function PinnedFrames.NormaliseLegacyRecord(pos, growth, frameW, frameH, s, uiW, uiH)
    local ref = pos.point or growth
    local gfx, gfy = AnchorFractions(growth)
    local rfx, rfy = AnchorFractions(ref)
    pos.point = growth
    pos.x = (tonumber(pos.x) or 0) + (gfx - rfx) * (frameW or 0) * (s or 1)
    pos.y = (tonumber(pos.y) or 0) + (gfy - rfy) * (frameH or 0) * (s or 1)
    pos.pendingRef = nil
    if rfx ~= 0 or rfy ~= 0 then
        pos.pendingRef = ref
        PinnedFrames.FoldPendingRef(pos, uiW, uiH)
    end
end





function PinnedFrames.FoldPendingRef(pos, uiW, uiH)
    local ref = pos and pos.pendingRef
    if not ref then return false end
    if type(uiW) ~= "number" or type(uiH) ~= "number" or uiW <= 0 or uiH <= 0 then return false end
    local rfx, rfy = AnchorFractions(ref)
    pos.x = (tonumber(pos.x) or 0) + rfx * uiW
    pos.y = (tonumber(pos.y) or 0) + rfy * uiH
    pos.pendingRef = nil
    return true
end




function PinnedFrames.ConvertLegacyAnchorTo(pos, growth, mode)
    local relPoint = FRAMES_ANCHOR_POINTS[pos.anchorTo or ""]
    if not relPoint then return false end
    pos.anchor = { target = "DandersFrames:" .. mode, mode = "point", point = growth, relPoint = relPoint,
                   offsetX = tonumber(pos.x) or 0, offsetY = tonumber(pos.y) or 0 }
    pos.point = growth
    return true
end









function PinnedFrames.MigrateProfileRecords(profile, uiW, uiH)
    if type(profile) ~= "table" then return end
    for _, mode in ipairs({ "party", "raid" }) do
        local modeDB = profile[mode]
        local pf = type(modeDB) == "table" and modeDB.pinnedFrames
        if type(pf) == "table" and type(pf.sets) == "table" then
            for _, set in pairs(pf.sets) do
                local pos = type(set) == "table" and set.position
                if type(pos) == "table" then
                    local growth = GetContainerAnchorPoint(set)
                    if pos.anchor == nil and pos.anchorTo and FRAMES_ANCHOR_POINTS[pos.anchorTo] then
                        PinnedFrames.ConvertLegacyAnchorTo(pos, growth, mode)
                    elseif pos.pendingRef then
                        PinnedFrames.FoldPendingRef(pos, uiW, uiH)
                    elseif pos.anchor == nil and not pf.positionsV2 then
                        local base = profile[set.matchMode or mode]
                        if type(base) ~= "table" then base = modeDB end
                        local frameW = set.customWidth or base.frameWidth or 120
                        local frameH = set.customHeight or base.frameHeight or 50
                        local s = set.scale or base.frameScale or 1
                        PinnedFrames.NormaliseLegacyRecord(pos, growth, frameW, frameH, s, uiW, uiH)
                    end
                end
            end
            pf.positionsV2 = true
        end
    end
end
















function PinnedFrames:CreateBossSecureHandler(setIndex, container, bossFrames)
    if self.bossHandlers[setIndex] then return self.bossHandlers[setIndex] end
    if InCombatLockdown() then return nil end






    local handler = CreateFrame("Frame",
        "DandersBossPositionHandler" .. setIndex,
        container,
        "SecureHandlerStateTemplate")
    handler:SetAllPoints(container)
    handler:Hide()




    for i = 1, 8 do
        local f = bossFrames[i]
        if f then
            SecureHandlerSetFrameRef(handler, "boss" .. i, f)
        end
    end










    handler:SetAttribute("onBossShow", [[
        local bossIndex = ...
        local f = self:GetFrameRef("boss" .. bossIndex)
        if not f then return end

        local slot = tonumber(f:GetAttribute("assignedSlot"))
        if not slot then
            for i = 1, 8 do
                if not self:GetAttribute("slotTaken" .. i) then
                    slot = i
                    break
                end
            end
            if not slot then return end
            self:SetAttribute("slotTaken" .. slot, true)
            f:SetAttribute("assignedSlot", slot)
        end

        local anchor = self:GetAttribute("anchor") or "TOPLEFT"
        local x = tonumber(self:GetAttribute("slot" .. slot .. "x")) or 0
        local y = tonumber(self:GetAttribute("slot" .. slot .. "y")) or 0
        f:ClearAllPoints()
        f:SetPoint(anchor, self, anchor, x, y)
    ]])



    handler:SetAttribute("onBossHide", [[
        local bossIndex = ...
        local f = self:GetFrameRef("boss" .. bossIndex)
        if not f then return end

        local slot = tonumber(f:GetAttribute("assignedSlot"))
        if slot then
            self:SetAttribute("slotTaken" .. slot, false)
            f:SetAttribute("assignedSlot", nil)
        end
    ]])



    handler:SetAttribute("resetAllocState", [[
        for i = 1, 8 do
            self:SetAttribute("slotTaken" .. i, false)
            local f = self:GetFrameRef("boss" .. i)
            if f then f:SetAttribute("assignedSlot", nil) end
        end
    ]])




    handler.dfBossGuidElapsed = 0
    handler:SetScript("OnUpdate", function(self, elapsed)
        self.dfBossGuidElapsed = (self.dfBossGuidElapsed or 0) + elapsed
        if self.dfBossGuidElapsed < 0.25 then return end
        self.dfBossGuidElapsed = 0

        local frames = PinnedFrames.bossFrames[setIndex]
        if not frames then return end
        for i = 1, 8 do
            local f = frames[i]
            if f and f:IsShown() and f.unit then



                local guid = UnitGUID(f.unit)
                if not issecretvalue(guid) and not issecretvalue(f.dfLastBossGUID)
                   and guid and guid ~= f.dfLastBossGUID then
                    f.dfLastBossGUID = guid
                    if DF.FullFrameRefresh then DF:FullFrameRefresh(f) end
                end
            end
        end
    end)

    self.bossHandlers[setIndex] = handler

    DF:Debug("PINNED", "Set %d created secure position handler", setIndex)

    return handler
end



function PinnedFrames:UpdateBossHandlerConfig(setIndex)
    local handler = self.bossHandlers[setIndex]
    local set = GetSetDB(setIndex)
    if not handler or not set then return end
    if InCombatLockdown() then return end

    local db = GetPinnedModeDB()
    if not db then return end

    local frameWidth, frameHeight = GetSetFrameSize(set, db)
    local hSpacing, vSpacing = GetSetSpacing(set, db)
    local unitsPerRow   = set.unitsPerRow or 5
    local horizontal    = (GetSetGrowDirection(set) == "HORIZONTAL")
    local frameAnchor   = set.frameAnchor or "START"
    local columnAnchor  = set.columnAnchor or "START"
    local anchor        = GetContainerAnchorPoint(set)

    handler:SetAttribute("anchor", anchor)



    local borderDB = GetSetBorderDB(set, GetSetBaselineDB(set, db))
    local effDB = BuildPinnedEffDB(db, set.hideAuras, set.hideIcons)
    local frames = self.bossFrames[setIndex]
    if frames then
        for i = 1, 8 do
            local f = frames[i]
            if f then
                f.dfPinnedWidth, f.dfPinnedHeight = frameWidth, frameHeight
                f.dfPinnedBorderDB = borderDB



                f.dfDB = effDB


                f.dfAuraPresetOverride = set.auraDesignerPreset
                f.dfTextPresetOverride = set.textDesignerPreset
                DF:SetPixelPerfectSize(f, frameWidth, frameHeight, effDB or db)
                DF:SetRaidFrameFlag(f, IsInRaid())
            end
        end
    end




    local xStep = frameWidth + hSpacing
    local yStep = frameHeight + vSpacing

    for slot = 1, 8 do
        local slotIndex = slot - 1
        local row = math.floor(slotIndex / unitsPerRow)
        local col = slotIndex - row * unitsPerRow

        local xOff, yOff
        if horizontal then
            if frameAnchor  == "END" then xOff = -col * xStep else xOff =  col * xStep end
            if columnAnchor == "END" then yOff =  row * yStep else yOff = -row * yStep end
        else
            if frameAnchor  == "END" then yOff =  col * yStep else yOff = -col * yStep end
            if columnAnchor == "END" then xOff = -row * xStep else xOff =  row * xStep end
        end

        handler:SetAttribute("slot" .. slot .. "x", xOff)
        handler:SetAttribute("slot" .. slot .. "y", yOff)
    end
end




local BOSS_UNIT_EVENTS = {
    "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_MAX_HEALTH_MODIFIERS_CHANGED",
    "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER",
    "UNIT_AURA", "UNIT_NAME_UPDATE", "UNIT_FACTION",
    "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_PREDICTION",
}

function PinnedFrames:CreateBossFrames(setIndex, container)
    if self.bossFrames[setIndex] then return end
    if InCombatLockdown() then
        DF:DebugWarn("PINNED", "CreateBossFrames: in combat, cannot create frames")
        return
    end

    local modeSuffix = IsInRaid() and "Raid" or "Party"
    local frames = {}

    for i = 1, 8 do
        local name = "DandersPinnedBoss" .. setIndex .. modeSuffix .. "_" .. i
        local frame = CreateFrame(
            "Button",
            name,
            container,
            "DandersUnitButtonTemplate,SecureUnitButtonTemplate"
        )
        frame:SetAttribute("unit", "boss" .. i)
        frame.unit = "boss" .. i
        frame.isPinnedFrame = true
        frame.isPinnedBossFrame = true
        frame.bossIndex = i

        if DF.InitializeHeaderChild then
            DF:InitializeHeaderChild(frame)
        end





        RegisterStateDriver(frame, "visibility", "[@boss" .. i .. ",help]show;hide")








        local bossUnit = "boss" .. i





        local function setBossEvents(self, on)
            for _, ev in ipairs(BOSS_UNIT_EVENTS) do
                if on then self:RegisterUnitEvent(ev, bossUnit) else self:UnregisterEvent(ev) end
            end
        end
        frame:HookScript("OnShow", function(self) setBossEvents(self, true) end)
        frame:HookScript("OnHide", function(self) setBossEvents(self, false) end)
        if frame:IsVisible() then setBossEvents(frame, true) end

        frame:SetScript("OnEvent", function(self, event, unit, updateInfo)





            if not self:IsVisible() then return end

            if event == "UNIT_HEALTH"
                    or event == "UNIT_MAXHEALTH"
                    or event == "UNIT_MAX_HEALTH_MODIFIERS_CHANGED" then
                if DF.UpdateHealthFast then DF:UpdateHealthFast(self) end
                if event == "UNIT_MAX_HEALTH_MODIFIERS_CHANGED" and DF.UpdateReducedMaxHealth then
                    DF:UpdateReducedMaxHealth(self)



                    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(self, "health") end
                end

            elseif event == "UNIT_POWER_UPDATE"
                    or event == "UNIT_MAXPOWER"
                    or event == "UNIT_DISPLAYPOWER" then
                if DF.UpdatePower then DF:UpdatePower(self) end

            elseif event == "UNIT_AURA" then




                if DF.UpdateAuras then DF:UpdateAuras(self) end
                if DF.UpdateDefensiveBar then DF:UpdateDefensiveBar(self) end
                if DF.UpdateDispelOverlay then DF:UpdateDispelOverlay(self) end

            elseif event == "UNIT_NAME_UPDATE" then
                if DF.UpdateName then DF:UpdateName(self) end

            elseif event == "UNIT_FACTION" then


                if DF.FullFrameRefresh then DF:FullFrameRefresh(self) end

            elseif event == "UNIT_ABSORB_AMOUNT_CHANGED" then
                if DF.UpdateAbsorb then DF:UpdateAbsorb(self) end

            elseif event == "UNIT_HEAL_ABSORB_AMOUNT_CHANGED" then
                if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(self) end

            elseif event == "UNIT_HEAL_PREDICTION" then
                if DF.UpdateHealPrediction then DF:UpdateHealPrediction(self) end
            end
        end)





        frame:HookScript("OnShow", function(self)
            if DF.unitFrameMap and self.unit then
                DF.unitFrameMap[self.unit] = self
                self.dfEventsEnabled = true
                self.dfLastBossGUID = UnitGUID(self.unit)
            end
            C_Timer.After(0.1, function()
                if self and self.unit and self:IsVisible() then


                    if DF.FullFrameRefresh then DF:FullFrameRefresh(self) end
                    self.dfLastBossGUID = UnitGUID(self.unit)
                end
            end)
        end)





        frame:HookScript("OnHide", function(self)
            if DF.unitFrameMap and self.unit and DF.unitFrameMap[self.unit] == self then
                DF.unitFrameMap[self.unit] = nil
            end
            self.dfEventsEnabled = false

            self.dfLastBossGUID = nil
        end)





        local helper = CreateFrame("Frame", nil, frame, "SecureHandlerShowHideTemplate")
        helper:SetAttribute("bossIndex", i)
        helper:SetAttribute("_onshow", [[
            local h = self:GetFrameRef("bossHandler")
            if h then
                self:RunFor(h, h:GetAttribute("onBossShow"),
                    self:GetAttribute("bossIndex"))
            end
        ]])
        helper:SetAttribute("_onhide", [[
            local h = self:GetFrameRef("bossHandler")
            if h then
                self:RunFor(h, h:GetAttribute("onBossHide"),
                    self:GetAttribute("bossIndex"))
            end
        ]])
        frame.bossHelper = helper


        if ClickCastFrames then
            ClickCastFrames[frame] = true
        end

        frame:Hide()
        frames[i] = frame
    end

    self.bossFrames[setIndex] = frames


    self:CreateBossSecureHandler(setIndex, container, frames)


    local handler = self.bossHandlers[setIndex]
    if handler then
        for i = 1, 8 do
            local f = frames[i]
            if f and f.bossHelper then
                SecureHandlerSetFrameRef(f.bossHelper, "bossHandler", handler)
            end
        end
    end

    DF:Debug("PINNED", "Set %d created 8 boss frames", setIndex)
end

function PinnedFrames:CreateSetFrames(setIndex)
    if self.containers[setIndex] then return end
    

    if InCombatLockdown() then
        DF:DebugWarn("PINNED", "CreateSetFrames: in combat, cannot create frames")
        return
    end
    
    local set = GetSetDB(setIndex)
    if not set then return end

    local modeSuffix = IsInRaid() and "Raid" or "Party"
    

    local container = CreateFrame("Frame", "DandersPinned" .. setIndex .. modeSuffix .. "Container", UIParent)
    container:SetSize(200, 100)
    container:SetFrameStrata("MEDIUM")
    container:SetClampedToScreen(true)
    


    local containerAnchor = GetContainerAnchorPoint(set)
    local pos = set.position or { point = containerAnchor, x = 0, y = 200 * (setIndex == 1 and 1 or -1) }
    local initScale = GetSetScale(set)
    container:SetScale(initScale)
    local initW, initH = GetSetFrameSize(set, GetPinnedModeDB())
    PositionPinnedContainer(container, set, pos, initW, initH)
    

    local label = UIParent:CreateFontString("DandersPinned" .. setIndex .. "Label", "OVERLAY")
    DF.GUI:SetSettingsFont(label, 12, "")
    label:SetPoint("BOTTOM", container, "TOP", 0, 2)
    local labelText = set.name
    if not labelText or labelText == "" then
        labelText = format(DF.L["Pinned %d"], setIndex)
    end
    label:SetText(labelText)
    label:SetTextColor(0.8, 0.8, 1.0)
    label:SetShown(set.enabled and set.showLabel)
    
    self.containers[setIndex] = container
    self.labels[setIndex] = label

    if IsBossSet(set) then

        self:CreateBossFrames(setIndex, container)
        self:ApplyBossLayout(setIndex)


        if set.enabled then
            container:Show()
            if label then label:SetShown(set.showLabel) end
        else
            container:Hide()
            if label then label:Hide() end
        end

        if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
        return
    end


    local header = CreateFrame("Frame", "DandersPinned" .. setIndex .. modeSuffix .. "Header", container, "SecureGroupHeaderTemplate")
    

    header:SetAttribute("showPlayer", true)
    header:SetAttribute("showParty", true)
    header:SetAttribute("showRaid", true)
    header:SetAttribute("showSolo", true)
    

    header:SetAttribute("template", "DandersUnitButtonTemplate")
    

    header:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)

    self.headers[setIndex] = header














    self:ApplyLayoutSettings(setIndex)
    



    header:SetAttribute("groupFilter", "1,2,3,4,5,6,7,8")
    header:SetAttribute("startingIndex", -39)
    header:Show()
    header:SetAttribute("startingIndex", 1)
    

    header:SetAttribute("sortMethod", "NAMELIST")
    header:SetAttribute("groupFilter", nil)
    

    self:UpdateHeaderNameList(setIndex)
    

    local childCount = 0
    for i = 1, 40 do
        if header:GetAttribute("child" .. i) then childCount = childCount + 1 end
    end
    DF:Debug("PINNED", "Set %d created %d child frames", setIndex, childCount)
    

    if set.enabled then
        container:Show()
        header:Show()
        if label then
            label:SetShown(set.showLabel)
        end
    else
        container:Hide()
        header:Hide()
        if label then
            label:Hide()
        end

        if DF.SetHeaderChildrenEventsEnabled then
            DF:SetHeaderChildrenEventsEnabled(header, false)
        end
    end



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
end






function PinnedFrames:UpdateHeaderNameList(setIndex)
    local header = self.headers[setIndex]
    local set = GetSetDB(setIndex)
    
    if not header or not set then return end
    




    if self:IsPvPPaused() then return end


    local roster = GetGroupRoster()
    local validRosterNames = {}
    

    for _, storedName in ipairs(set.players) do
        local rosterName = IsPlayerInGroup(storedName, roster)
        if rosterName then

            table.insert(validRosterNames, rosterName)
        end
    end
    
    local nameList = BuildNameList(validRosterNames)
    
    if DF:DebugActive("PINNED") then
        DF:Debug("PINNED", "Set %d updating nameList (%d players in set, %d valid, list=%s)",
            setIndex, #set.players, #validRosterNames,
            nameList ~= "" and nameList or "(empty)")
    end
    

    if InCombatLockdown() then
        self.pendingNameListUpdate = self.pendingNameListUpdate or {}
        self.pendingNameListUpdate[setIndex] = true
        return
    end
    


    header:SetAttribute("groupBy", nil)
    header:SetAttribute("groupingOrder", nil)
    header:SetAttribute("groupFilter", nil)
    header:SetAttribute("roleFilter", nil)
    header:SetAttribute("strictFiltering", nil)
    
    header:SetAttribute("nameList", nameList)
    header:SetAttribute("sortMethod", "NAMELIST")
    

    if set.enabled then
        header:Hide()
        header:Show()
    end



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end


    self:ResizeContainer(setIndex)
    



    C_Timer.After(0.1, function()
        if header and set.enabled then
            PinnedFrames:RefreshChildFrames(setIndex)
        end
    end)





    if set.hideFromMainFrames and DF.RefreshMainFrameSorting then
        self:InvalidateHiddenNames()
        DF:RefreshMainFrameSorting()
    end
end







local function ComputeHiddenNames()
    if PinnedFrames.testModeActive then return nil end
    local hlDB = GetPinnedDB()
    if not hlDB or not hlDB.sets then return nil end


    if PinnedPvPDormant(hlDB) then return nil end
    local result, roster
    for i = 1, PinnedFrames.MAX_SETS do
        local set = hlDB.sets[i]




        if set and set.enabled and set.hideFromMainFrames and not IsBossSet(set)
           and PinnedSoloAllowed(set)
           and set.players and #set.players > 0 then
            roster = roster or GetGroupRoster()
            for _, storedName in ipairs(set.players) do
                local rosterName = IsPlayerInGroup(storedName, roster)
                if rosterName then
                    result = result or {}
                    result[rosterName] = true
                end
            end
        end
    end




    if result then
        roster = roster or GetGroupRoster()
        local selfRoster = IsPlayerInGroup(GetUnitName("player", true), roster)
        if selfRoster and result[selfRoster] then
            result.__hidePlayer = true
        end
    end
    return result
end








local hiddenNamesCache
local hiddenNamesValid = false
function DF:GetPinnedHiddenNames()
    if hiddenNamesValid then return hiddenNamesCache end
    local result = ComputeHiddenNames()
    hiddenNamesCache = result
    hiddenNamesValid = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function() hiddenNamesValid = false; hiddenNamesCache = nil end)
    end
    return result
end






function PinnedFrames:InvalidateHiddenNames()
    hiddenNamesValid = false
    hiddenNamesCache = nil
end


function PinnedFrames:ApplyLayoutSettings(setIndex)
    local set = GetSetDB(setIndex)
    if not set then return end





    if InCombatLockdown() then
        self.pendingLayoutUpdate = self.pendingLayoutUpdate or {}
        self.pendingLayoutUpdate[setIndex] = true
        return
    end






    if self.testModeActive then
        self:ExitTestMode()
        self:EnterTestMode()
    end

    if IsBossSet(set) then
        self:ApplyBossLayout(setIndex)
        self:ResizeContainer(setIndex)
        return
    end

    local header = self.headers[setIndex]
    if not header then return end
    
    local db = GetPinnedModeDB()
    if not db then
        DF:DebugError("PINNED", "ApplyLayoutSettings: db is nil")
        return
    end
    
    local frameWidth, frameHeight = GetSetFrameSize(set, db)



    local borderDB = GetSetBorderDB(set, GetSetBaselineDB(set, db))

    local effDB = BuildPinnedEffDB(db, set.hideAuras, set.hideIcons)



    for i = 1, 40 do
        local child = header:GetAttribute("child" .. i)
        if child then


            child.dfPinnedWidth, child.dfPinnedHeight = frameWidth, frameHeight
            child.dfPinnedBorderDB = borderDB
            child.dfDB = effDB

            child.dfAuraPresetOverride = set.auraDesignerPreset
            child.dfTextPresetOverride = set.textDesignerPreset
            DF:SetPixelPerfectSize(child, frameWidth, frameHeight, effDB or db)

            DF:SetRaidFrameFlag(child, IsInRaid())


            if DF.ApplyFrameBorder then DF:ApplyFrameBorder(child, borderDB) end
        end
    end
    
    local horizontal = GetSetGrowDirection(set) == "HORIZONTAL"
    local hSpacing, vSpacing = GetSetSpacing(set, db)
    local unitsPerRow = set.unitsPerRow or 5
    local columnAnchor = set.columnAnchor or "START"
    local frameAnchor = set.frameAnchor or "START"
    




    local point, xOff, yOff
    if horizontal then
        if frameAnchor == "END" then
            point = "RIGHT"
            xOff = -hSpacing
        else
            point = "LEFT"
            xOff = hSpacing
        end
        yOff = 0
    else
        if frameAnchor == "END" then
            point = "BOTTOM"
            yOff = vSpacing
        else
            point = "TOP"
            yOff = -vSpacing
        end
        xOff = 0
    end












    for i = 1, 40 do
        local child = header:GetAttribute("child" .. i)
        if child then child:ClearAllPoints() end
    end

    header:SetAttribute("point", point)
    header:SetAttribute("xOffset", xOff)
    header:SetAttribute("yOffset", yOff)



    local colAnchorPoint, colSpacing
    if horizontal then
        colSpacing = vSpacing
        colAnchorPoint = (columnAnchor == "END") and "BOTTOM" or "TOP"
    else
        colSpacing = hSpacing
        colAnchorPoint = (columnAnchor == "END") and "RIGHT" or "LEFT"
    end
    header:SetAttribute("columnSpacing", colSpacing)
    header:SetAttribute("columnAnchorPoint", colAnchorPoint)
    
    header:SetAttribute("maxColumns", math.ceil(40 / unitsPerRow))
    header:SetAttribute("unitsPerColumn", unitsPerRow)
    

    header:SetAttribute("frameWidth", frameWidth)
    header:SetAttribute("frameHeight", frameHeight)
    

    local containerAnchorPoint = GetContainerAnchorPoint(set)
    

    local container = self.containers[setIndex]
    if container then
        container:SetScale(GetSetScale(set))
    end
    

    if container then
        header:ClearAllPoints()
        header:SetPoint(containerAnchorPoint, container, containerAnchorPoint, 0, 0)





        local pos = set.position
        if pos then
            PositionPinnedContainer(container, set, pos, frameWidth, frameHeight)
        end
    end
    
    if DF:DebugActive("PINNED") then
        DF:Debug("PINNED", "ApplyLayoutSettings set=%d horizontal=%s frameAnchor=%s columnAnchor=%s containerAnchor=%s size=%dx%d spacing=%d,%d",
            setIndex, tostring(horizontal), tostring(frameAnchor), tostring(columnAnchor),
            tostring(containerAnchorPoint), frameWidth, frameHeight, hSpacing, vSpacing)
    end
    




    if set.enabled and header:IsShown() then
        local currentNameList = header:GetAttribute("nameList")
        

        header:SetAttribute("nameList", "")
        

        for i = 1, 40 do
            local child = header:GetAttribute("child" .. i)
            if child then
                child:ClearAllPoints()
            end
        end
        

        header:Hide()
        header:Show()
        

        if currentNameList and currentNameList ~= "" then
            header:SetAttribute("nameList", currentNameList)
        end



        if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
    end
    

    self:ResizeContainer(setIndex)
end



function PinnedFrames:ApplyBossLayout(setIndex)
    local set = GetSetDB(setIndex)
    local container = self.containers[setIndex]
    if not set or not container then return end
    if InCombatLockdown() then return end


    container:SetScale(GetSetScale(set))



    local pos = set.position
    if pos then
        local bw, bh = GetSetFrameSize(set, GetPinnedModeDB())
        PositionPinnedContainer(container, set, pos, bw, bh)
    end



    self:UpdateBossHandlerConfig(setIndex)




    local handler = self.bossHandlers[setIndex]
    if handler then
        handler:Execute([[
            local anchor = self:GetAttribute("anchor") or "TOPLEFT"
            for i = 1, 8 do
                local f = self:GetFrameRef("boss" .. i)
                if f then
                    local slot = tonumber(f:GetAttribute("assignedSlot"))
                    if slot then
                        local x = tonumber(self:GetAttribute("slot" .. slot .. "x")) or 0
                        local y = tonumber(self:GetAttribute("slot" .. slot .. "y")) or 0
                        f:ClearAllPoints()
                        f:SetPoint(anchor, self, anchor, x, y)
                    end
                end
            end
        ]])
    end
end


function PinnedFrames:ResizeContainer(setIndex)

    if InCombatLockdown() then return end
    
    local container = self.containers[setIndex]
    local header = self.headers[setIndex]
    local set = GetSetDB(setIndex)
    
    if not container or not set then return end
    if not IsBossSet(set) and not header then return end


    if not set.enabled then return end

    local db = GetPinnedModeDB()
    local frameWidth, frameHeight = GetSetFrameSize(set, db)

    if IsBossSet(set) then
        local frames = self.bossFrames[setIndex]
        if not frames then return end

        local visibleCount = 0
        for i = 1, 8 do
            if frames[i] and frames[i]:IsShown() then
                visibleCount = visibleCount + 1
            end
        end

        if visibleCount == 0 then
            container:SetSize(frameWidth, frameHeight)
            return
        end

        local horizontal = GetSetGrowDirection(set) == "HORIZONTAL"
        local hSp, vSp = GetSetSpacing(set, db)
        local spacing = horizontal and hSp or vSp
        local unitsPerRow = set.unitsPerRow or 5

        local rows = math.ceil(visibleCount / unitsPerRow)
        local cols = math.min(visibleCount, unitsPerRow)

        local width, height
        if horizontal then
            width = cols * frameWidth + (cols - 1) * spacing
            height = rows * frameHeight + (rows - 1) * vSp
        else
            width = rows * frameWidth + (rows - 1) * hSp
            height = cols * frameHeight + (cols - 1) * spacing
        end

        container:SetSize(math.max(width, 50), math.max(height, 30))
        return
    end


    local visibleCount = 0
    for i = 1, 40 do
        local child = header:GetAttribute("child" .. i)
        if child and child:IsShown() then
            visibleCount = visibleCount + 1
        end
    end
    
    if visibleCount == 0 then
        container:SetSize(frameWidth, frameHeight)
        return
    end
    
    local horizontal = GetSetGrowDirection(set) == "HORIZONTAL"
    local hSp, vSp = GetSetSpacing(set, db)
    local spacing = horizontal and hSp or vSp
    local unitsPerRow = set.unitsPerRow or 5
    
    local rows = math.ceil(visibleCount / unitsPerRow)
    local cols = math.min(visibleCount, unitsPerRow)
    
    local width, height
    if horizontal then
        width = cols * frameWidth + (cols - 1) * spacing
        height = rows * frameHeight + (rows - 1) * vSp
    else
        width = rows * frameWidth + (rows - 1) * hSp
        height = cols * frameHeight + (cols - 1) * spacing
    end
    
    container:SetSize(math.max(width, 50), math.max(height, 30))
end


function PinnedFrames:UpdateAllHeaders()
    for i = 1, PinnedFrames.MAX_SETS do
        self:UpdateHeaderNameList(i)
    end
end






local function SetChildFrameEvents(header, enabled)
    if DF.SetHeaderChildrenEventsEnabled then
        DF:SetHeaderChildrenEventsEnabled(header, enabled)
    end
end



function PinnedFrames:RefreshChildFrames(setIndex)
    local set = GetSetDB(setIndex)
    if not set then return end

    if IsBossSet(set) then
        local frames = self.bossFrames[setIndex]
        if not frames then return end
        for i = 1, 8 do
            local f = frames[i]
            if f and f.unit and f:IsVisible() then
                if DF.FullFrameRefresh then
                    DF:FullFrameRefresh(f)
                end
            end
        end
        return
    end

    local header = self.headers[setIndex]
    if not header then return end

    for i = 1, 40 do
        local child = header:GetAttribute("child" .. i)
        if child and child.unit and child:IsVisible() then
            if DF.FullFrameRefresh then
                DF:FullFrameRefresh(child)
            end
        end
    end

    DF:Debug("PINNED", "Set %d refreshed all child frames", setIndex)
end

function PinnedFrames:SetEnabled(setIndex, enabled)
    local set = GetSetDB(setIndex)
    if not set then return end

    set.enabled = enabled







    local visible = PinnedSetVisible(set)

    local container = self.containers[setIndex]
    local header = self.headers[setIndex]
    local isBoss = IsBossSet(set)

    if not container or (not isBoss and not header) then
        if visible then





            if InCombatLockdown() then
                DF:DebugWarn("PINNED", "SetEnabled: in combat, deferring build of set %d", setIndex)
                self.pendingVisibilityUpdate = self.pendingVisibilityUpdate or {}
                self.pendingVisibilityUpdate[setIndex] = enabled
                return
            end
            self:CreateSetFrames(setIndex)
        end
        return
    end

    if InCombatLockdown() then
        self.pendingVisibilityUpdate = self.pendingVisibilityUpdate or {}
        self.pendingVisibilityUpdate[setIndex] = enabled
        return
    end


    if not isBoss and header then
        SetChildFrameEvents(header, visible)
    end

    local label = self.labels[setIndex]

    if visible then



        local inTest = self.testModeActive

        if not inTest then
            container:Show()
            if header then header:Show() end
        end

        if isBoss then
            self:ApplyBossLayout(setIndex)
            self:ResizeContainer(setIndex)
        else
            self:UpdateHeaderNameList(setIndex)
            self:ApplyLayoutSettings(setIndex)
        end

        self:UpdateLabel(setIndex)
        if not inTest then
            if label then label:SetShown(set.showLabel) end
        end

        self:RefreshChildFrames(setIndex)
    else
        container:Hide()
        if header then header:Hide() end
        if label then label:Hide() end






        if not isBoss and set.hideFromMainFrames and DF.RefreshMainFrameSorting then
            self:InvalidateHiddenNames()
            DF:RefreshMainFrameSorting()
        end
    end



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
end






function PinnedFrames:RefreshEnabledState()
    if not self.initialized then return end
    for i = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(i)
        if set then self:SetEnabled(i, set.enabled) end
    end
end




local GetSetDBForMode




local function PositionTargetIsRaid(self)
    if self.testModeActive then return DF.raidTestMode and true or false end
    return IsInRaid()
end





function PinnedFrames:GetSetForPosition(setIndex)
    if self.testModeActive then
        return GetSetDBForMode(setIndex, PositionTargetIsRaid(self))
    end
    return GetSetDB(setIndex)
end


function PinnedFrames:IsPositionTargetRaid()
    return PositionTargetIsRaid(self)
end


function PinnedFrames:GetPositionPanelLabel(setIndex)
    return PinnedSetLabel(self:GetSetForPosition(setIndex), setIndex, PositionTargetIsRaid(self))
end





function PinnedFrames:ApplySetPosition(setIndex)
    if InCombatLockdown() then return end
    local set = self:GetSetForPosition(setIndex)
    if not set then return end

    local pos = set.position
    if not pos then return end

    local raid = PositionTargetIsRaid(self)
    local db = raid and DF:GetRaidDB() or DF:GetDB()
    local w, h = GetSetFrameSize(set, db)





    local container = self.testModeActive and self.testContainers[setIndex]
        or self.containers[setIndex]
    PositionPinnedContainer(container, set, pos, w, h)





    if raid then
        local realSet = DF._realRaidDB and DF._realRaidDB.pinnedFrames
            and DF._realRaidDB.pinnedFrames.sets and DF._realRaidDB.pinnedFrames.sets[setIndex]
        if realSet and realSet.position ~= pos then
            realSet.position = realSet.position or {}
            realSet.position.point = pos.point or GetContainerAnchorPoint(set)
            realSet.position.x = pos.x
            realSet.position.y = pos.y
            realSet.position.anchorTo = pos.anchorTo
            realSet.position.anchor = CopyAnchor(pos.anchor)
            realSet.position.pendingRef = pos.pendingRef
        end
    end
end











function PinnedFrames:GetSetForMode(setIndex, isRaid)
    return GetSetDBForMode(setIndex, isRaid and true or false)
end

function PinnedFrames:GetContainerForMode(setIndex, isRaid)
    if PositionTargetIsRaid(self) ~= (isRaid and true or false) then return nil end
    return self.testModeActive and self.testContainers[setIndex] or self.containers[setIndex]
end



function PinnedFrames:GetContainerRect(setIndex, isRaid)
    local c = self:GetContainerForMode(setIndex, isRaid)
    if not c or not c:IsShown() then return nil end
    local cx, cy = c:GetCenter()
    if not cx then return nil end
    local w, h = c:GetSize()
    if not w or w <= 0 or h <= 0 then return nil end
    local ratio = c:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    return { x = cx * ratio - ux, y = cy * ratio - uy, w = w * ratio, h = h * ratio }
end




function PinnedFrames:GetPositionRecord(setIndex, isRaid)
    local set = GetSetDBForMode(setIndex, isRaid and true or false)
    if not set then return nil end
    local pos = set.position
    if type(pos) ~= "table" then
        pos = { point = GetContainerAnchorPoint(set), x = 0, y = 0 }
        set.position = pos
    end
    if pos.anchor == nil and pos.anchorTo and FRAMES_ANCHOR_POINTS[pos.anchorTo] then
        PinnedFrames.ConvertLegacyAnchorTo(pos, GetContainerAnchorPoint(set), isRaid and "raid" or "party")
    end
    return pos
end



function PinnedFrames:ApplySetPositionForMode(setIndex, isRaid)
    if PositionTargetIsRaid(self) ~= (isRaid and true or false) then return end
    self:ApplySetPosition(setIndex)
end







function PinnedFrames:CommitSetPosition(setIndex, isRaid, pos, reason)
    isRaid = isRaid and true or false
    local set = GetSetDBForMode(setIndex, isRaid)
    if not set then return end
    local rec = self:GetPositionRecord(setIndex, isRaid)
    if type(pos) == "table" and pos ~= rec then
        if pos.anchor ~= nil then rec.anchor = CopyAnchor(pos.anchor) end
        PinnedFrames.WriteXY(set, pos.point, tonumber(pos.x) or 0, tonumber(pos.y) or 0)
    elseif reason and reason ~= "reapply" and reason ~= "parent" then


        rec.pendingRef = nil
    end
    local growth = GetContainerAnchorPoint(set)
    if rec.anchor == nil and rec.point ~= growth then
        local c = self:GetContainerForMode(setIndex, isRaid)
        local w, h
        if c then w, h = c:GetSize() end
        if w and w > 0 and h and h > 0 then
            local ratio = c:GetEffectiveScale() / UIParent:GetEffectiveScale()
            w, h = w * ratio, h * ratio
            local gfx, gfy = AnchorFractions(growth)
            local rfx, rfy = AnchorFractions(rec.point or "CENTER")
            rec.x = (rec.x or 0) + (gfx - rfx) * w
            rec.y = (rec.y or 0) + (gfy - rfy) * h
            rec.point = growth
        end
    end
    rec.anchorTo = MirrorAnchorTo(rec.anchor)
    self:ApplySetPositionForMode(setIndex, isRaid)
end


function PinnedFrames:SetShowLabel(setIndex, show)
    local set = GetSetDB(setIndex)
    local label = self.labels[setIndex]
    
    if not set or not label then return end
    
    set.showLabel = show


    label:SetShown(show and PinnedSetVisible(set) and not self.testModeActive)
end


function PinnedFrames:UpdateLabel(setIndex)
    local set = GetSetDB(setIndex)
    local label = self.labels[setIndex]
    
    if not set or not label then return end
    
    local labelText = set.name
    if not labelText or labelText == "" then
        labelText = format(DF.L["Pinned %d"], setIndex)
    end
    label:SetText(labelText)
end





function PinnedFrames:ShowPreview(_) end
function PinnedFrames:HidePreview() end
function PinnedFrames:UpdatePreviewSet(_) end





function PinnedFrames:Initialize()
    if self.initialized then return end
    

    if InCombatLockdown() then
        DF:DebugWarn("PINNED", "Initialize: in combat, deferring")
        self.pendingInitialize = true
        return
    end


    if not DF.db then
        DF:DebugWarn("PINNED", "Initialize: DF.db not ready, deferring")
        self.pendingInitialize = true
        return
    end


    self.currentMode = GetActualMode()


    local hlDB = GetPinnedDB()
    if not hlDB then
        DF:DebugError("PINNED", "Initialize: no pinnedFrames config found")
        return
    end

    if DF:DebugActive("PINNED") then
        DF:Debug("PINNED", "Initializing pinned frames (mode=%s)", tostring(self.currentMode))
    end









    for i = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(i)
        if set and set.enabled then
            self:CreateSetFrames(i)
        end
    end
    
    self.initialized = true



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end




    for i = 1, PinnedFrames.MAX_SETS do
        local header = self.headers[i]
        local set = GetSetDB(i)
        if set and set.enabled and (header or IsBossSet(set)) then
            self:ApplyLayoutSettings(i)
        end
    end




    self.wasInGroup = IsInGroup()
    for i = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(i)
        if set then self:SetEnabled(i, set.enabled) end
    end





    self:PruneOrphanedSets()

    DF:Debug("PINNED", "Initialized pinned frames")
end





















local PRUNE_MODE_SUFFIXES = { "Party", "Raid" }





local function hideContainerSafe(self, f)
    if not f then return end
    if InCombatLockdown() then
        if f:IsShown() then self.pendingPrune = true end
        return
    end
    f:Hide()
end

function PinnedFrames:PruneOrphanedSets()
    if self.testModeActive then return end
    local inCombat = InCombatLockdown()
    local activeSuffix = (GetActualMode() == "raid") and "Raid" or "Party"

    for i = 1, PinnedFrames.MAX_SETS do


        for _, suffix in ipairs(PRUNE_MODE_SUFFIXES) do
            if suffix ~= activeSuffix then
                hideContainerSafe(self, _G["DandersPinned" .. i .. suffix .. "Container"])
            end
        end

        local set = GetSetDB(i)
        local label = _G["DandersPinned" .. i .. "Label"]
        local activeC = _G["DandersPinned" .. i .. activeSuffix .. "Container"]

        if not set then




            if self.headers[i] or self.containers[i] or self.labels[i] then
                DF:Debug("PINNED", "prune: set %d has no config in this mode%s - hiding and untracking",
                    i, inCombat and " (in combat: hide deferred, tracking kept)" or "")
            end
            if self.headers[i] then
                if inCombat then
                    self.pendingPrune = true
                else
                    self.headers[i]:Hide()
                    self.headers[i] = nil
                end
            end
            if self.containers[i] then
                if inCombat then
                    self.pendingPrune = true
                else
                    self.containers[i]:Hide()
                    self.containers[i] = nil
                end
            end
            if self.labels[i] then self.labels[i]:Hide() end
            if not inCombat then self.labels[i] = nil end
            if label then label:Hide() end
            hideContainerSafe(self, activeC)
        else


            local visible = PinnedSetVisible(set)
            if label and (not visible or not set.showLabel) then label:Hide() end
            if activeC and not visible then hideContainerSafe(self, activeC) end
        end
    end



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
end

function PinnedFrames:Reinitialize()

    if InCombatLockdown() then
        DF:DebugWarn("PINNED", "Reinitialize: in combat, deferring")
        self.pendingReinitialize = true
        return
    end















    local anyEnabled = false
    for i = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(i)
        if set and set.enabled then
            anyEnabled = true
            break
        end
    end
    if not anyEnabled then
        self.currentMode = GetActualMode()









        self:PruneOrphanedSets()




        self:RefreshTestModeSets()
        if DF:DebugActive("PINNED") then
            DF:Debug("PINNED", "Reinitialize: skipped - no set enabled (mode now %s), pruned",
                tostring(self.currentMode))
        end
        return
    end


    for i = 1, PinnedFrames.MAX_SETS do
        if self.bossHandlers[i] then
            self.bossHandlers[i]:Hide()
            self.bossHandlers[i] = nil
        end

        if self.testFrames[i] then
            for _, f in ipairs(self.testFrames[i]) do
                if f then f:Hide() end
            end
            self.testFrames[i] = nil
        end
        if self.testContainers[i] then
            if self.testContainers[i].testLabel then
                self.testContainers[i].testLabel:Hide()
            end
            self.testContainers[i]:Hide()
            self.testContainers[i] = nil
        end
        if self.bossFrames[i] then
            for j = 1, 8 do
                local f = self.bossFrames[i][j]
                if f then
                    UnregisterStateDriver(f, "visibility")
                    f:UnregisterAllEvents()
                    f:Hide()
                end
            end
            self.bossFrames[i] = nil
        end
        if self.containers[i] then
            self.containers[i]:Hide()
            self.containers[i] = nil
        end
        if self.headers[i] then
            self.headers[i]:Hide()
            self.headers[i] = nil
        end
        if self.labels[i] then
            self.labels[i]:Hide()
        end
        self.labels[i] = nil
    end

    self.initialized = false



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end

    self:Initialize()




    if self.testModeActive then
        self.testModeActive = false
        self:EnterTestMode()
    end
end








local function MakeDefaultSet(index)
    return {
        enabled = false,
        frameType = "player",
        testCount = 3,
        name = "Pinned " .. index,
        players = {},
        growDirection = "HORIZONTAL",
        unitsPerRow = 5,



        position = { point = "CENTER", x = 0, y = 250 - (index - 1) * 130 },
        showLabel = false,
        columnAnchor = "START",
        frameAnchor = "START",
        autoAddTanks = false,
        autoAddHealers = false,
        autoAddDPS = false,
        keepOfflinePlayers = false,
        manualPlayers = {},
    }
end



local function ModePinnedDB(mode)
    local md = DF.GetDB and DF:GetDB(mode)
    return md and md.pinnedFrames
end











function PinnedFrames:EnsureSetUid(setIndex, mode)
    if type(mode) == "boolean" then mode = mode and "raid" or "party" end
    mode = mode or GetActualMode()
    local pf = ModePinnedDB(mode)
    local set = pf and pf.sets and pf.sets[setIndex]
    if not set then return nil end
    if set.uid then return set.uid end

    local uid = pf.nextUid
    if not uid then




        local floor = 0
        for _, s in ipairs(pf.sets) do
            if type(s.uid) == "number" and s.uid > floor then floor = s.uid end
        end
        if #pf.sets > floor then floor = #pf.sets end
        uid = floor + 1
    end
    set.uid = uid
    pf.nextUid = uid + 1
    return uid
end






function PinnedFrames:AddSet(mode)
    mode = mode or GetActualMode()
    local pf = ModePinnedDB(mode)
    if not pf or not pf.sets then return nil end
    if #pf.sets >= self.MAX_SETS then return nil end
    local newIndex = #pf.sets + 1
    pf.sets[newIndex] = MakeDefaultSet(newIndex)


    self:EnsureSetUid(newIndex, mode)




    if mode ~= GetActualMode() then
        self:RefreshTestModeSets()
        return newIndex
    end
    if InCombatLockdown() then
        self.pendingReinitialize = true
        return newIndex
    end
    self:CreateSetFrames(newIndex)
    self:ApplyLayoutSettings(newIndex)
    local set = GetSetDB(newIndex)
    self:SetEnabled(newIndex, set and set.enabled)



    self:RefreshTestModeSets()
    return newIndex
end





function PinnedFrames:RemoveSet(setIndex, mode)
    mode = mode or GetActualMode()
    local pf = ModePinnedDB(mode)
    if not pf or not pf.sets then return false end
    if #pf.sets <= 1 then return false end
    if setIndex < 1 or setIndex > #pf.sets then return false end

    table.remove(pf.sets, setIndex)






    if mode == "raid" then
        local rsets = DF._realRaidDB and DF._realRaidDB.pinnedFrames and DF._realRaidDB.pinnedFrames.sets
        if rsets and rsets ~= pf.sets and rsets[setIndex] then
            table.remove(rsets, setIndex)
        end
    end






    if mode ~= GetActualMode() then
        self:RefreshTestModeSets()
        return true
    end
    if InCombatLockdown() then






        local c = self.containers[setIndex]
        if c then
            hideContainerSafe(self, c)
        end
        hideContainerSafe(self, self.headers[setIndex])
        if self.labels[setIndex] then self.labels[setIndex]:Hide() end
        self.pendingReinitialize = true

        if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
        return true
    end

    self:Reinitialize()
    return true
end


function PinnedFrames:RefreshAllChildFrames()
    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set then
            if IsBossSet(set) then
                local frames = self.bossFrames[setIndex]
                if frames then
                    for i = 1, 8 do
                        local f = frames[i]
                        if f and f:IsShown() and f.unit then
                            if DF.FullFrameRefresh then
                                DF:FullFrameRefresh(f)
                            end
                        end
                    end
                end
            else
                local header = self.headers[setIndex]
                if header then
                    for i = 1, 40 do
                        local child = header:GetAttribute("child" .. i)
                        if child and child:IsShown() and child.unit then
                            if DF.FullFrameRefresh then
                                DF:FullFrameRefresh(child)
                            end
                        end
                    end
                end
            end
        end
    end
end










function PinnedFrames:RefreshTextDesigner()
    if not DF.UpdateTextDesigner then return end


    if self.testModeActive then
        for setIndex = 1, PinnedFrames.MAX_SETS do
            local pool = self.testFrames[setIndex]
            if pool then
                for i = 1, #pool do
                    local f = pool[i]
                    if f and f:IsShown() and f.unit then
                        DF:UpdateTextDesigner(f, "all")
                    end
                end
            end
        end
        return
    end


    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set then
            if IsBossSet(set) then
                local frames = self.bossFrames[setIndex]
                if frames then
                    for i = 1, 8 do
                        local f = frames[i]
                        if f and f:IsShown() and f.unit then
                            DF:UpdateTextDesigner(f, "all")
                        end
                    end
                end
            else
                local header = self.headers[setIndex]
                if header then
                    for i = 1, 40 do
                        local child = header:GetAttribute("child" .. i)
                        if child and child:IsShown() and child.unit then
                            DF:UpdateTextDesigner(child, "all")
                        end
                    end
                end
            end
        end
    end
end







function PinnedFrames:RefreshFonts()
    if not DF.RefreshFrameFonts then return end
    local function refont(f)
        if f and f:IsShown() then
            DF.RefreshFrameFonts(f, DF:GetFrameDB(f))
        end
    end

    if self.testModeActive then
        for setIndex = 1, PinnedFrames.MAX_SETS do
            local pool = self.testFrames[setIndex]
            if pool then
                for i = 1, #pool do refont(pool[i]) end
            end
        end
        return
    end

    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set then
            if IsBossSet(set) then
                local frames = self.bossFrames[setIndex]
                if frames then
                    for i = 1, 8 do refont(frames[i]) end
                end
            else
                local header = self.headers[setIndex]
                if header then
                    for i = 1, 40 do refont(header:GetAttribute("child" .. i)) end
                end
            end
        end
    end
end

DF.RefreshPinnedFonts = function() PinnedFrames:RefreshFonts() end







local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
eventFrame:RegisterEvent("ROLE_CHANGED_INFORM")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
eventFrame:RegisterEvent("UNIT_TARGETABLE_CHANGED")
eventFrame:RegisterEvent("UNIT_FACTION")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

eventFrame:SetScript("OnEvent", function(self, event, arg1, ...)
    if event == "ADDON_LOADED" then
        if arg1 == "DandersFrames" then



            if DF.db then
                PinnedFrames:Initialize()
                

                if PinnedFrames.initialized then
                    PinnedFrames:ProcessAllSets()
                    PinnedFrames:UpdateAllHeaders()
                    

                    PinnedFrames:RefreshAllChildFrames()
                end
            end
        end
        return
    end
    
    if not DF.db then return end
    
    if event == "PLAYER_REGEN_DISABLED" then
        return
    end
    
    if event == "PLAYER_REGEN_ENABLED" then



        if PinnedFrames.pendingExitTestMode then
            PinnedFrames:ExitTestMode()
        end


        if PinnedFrames.pendingReinitialize then
            PinnedFrames.pendingReinitialize = nil
            PinnedFrames:Reinitialize()
            PinnedFrames:ProcessAllSets()
            return
        end
        



        if PinnedFrames.pendingInitialize then
            PinnedFrames.pendingInitialize = nil
            DF:Debug("PINNED", "regen: resuming deferred Initialize")
            PinnedFrames:Initialize()
            PinnedFrames:ProcessAllSets()
        end


        if PinnedFrames.pendingPvPPause then
            DF:Debug("PINNED", "regen: replaying deferred PvP pause change")
            PinnedFrames:ApplyPvPPause()
        end


        if PinnedFrames.pendingNameListUpdate then
            local n = 0
            for setIndex, _ in pairs(PinnedFrames.pendingNameListUpdate) do
                n = n + 1
                PinnedFrames:UpdateHeaderNameList(setIndex)
            end
            PinnedFrames.pendingNameListUpdate = nil
            DF:Debug("PINNED", "regen: resumed %d deferred name-list update(s)", n)
        end

        if PinnedFrames.pendingVisibilityUpdate then
            local n = 0
            for setIndex, enabled in pairs(PinnedFrames.pendingVisibilityUpdate) do
                n = n + 1
                PinnedFrames:SetEnabled(setIndex, enabled)
            end
            PinnedFrames.pendingVisibilityUpdate = nil
            DF:Debug("PINNED", "regen: resumed %d deferred visibility change(s)", n)
        end




        if PinnedFrames.pendingPrune then
            PinnedFrames.pendingPrune = nil
            DF:Debug("PINNED", "regen: replaying deferred prune")
            PinnedFrames:PruneOrphanedSets()
        end




        if PinnedFrames.pendingLayoutUpdate then
            local n = 0
            for idx in pairs(PinnedFrames.pendingLayoutUpdate) do
                n = n + 1
                PinnedFrames:ApplyLayoutSettings(idx)
            end
            PinnedFrames.pendingLayoutUpdate = nil
            DF:Debug("PINNED", "regen: resumed %d deferred layout update(s)", n)
        end




        if PinnedFrames.initialized then
            for setIndex = 1, PinnedFrames.MAX_SETS do
                local set = GetSetDB(setIndex)
                if set and set.enabled and IsBossSet(set) then
                    local handler = PinnedFrames.bossHandlers[setIndex]
                    if handler then
                        handler:Execute([[ self:RunAttribute("resetAllocState") ]])
                    end
                    PinnedFrames:ApplyBossLayout(setIndex)
                    PinnedFrames:ResizeContainer(setIndex)




                    if handler then
                        handler:Execute([[
                            for i = 1, 8 do
                                local f = self:GetFrameRef("boss" .. i)
                                if f and f:IsShown() then
                                    self:RunAttribute("onBossShow", i)
                                end
                            end
                        ]])
                    end
                end
            end
        end
        return
    end
    
    if event == "PLAYER_ENTERING_WORLD" then









        NotifyPvPPauseChanged(PinnedFrames:IsPvPPaused())
        if PinnedFrames.initialized then
            if InCombatLockdown() then

                PinnedFrames.pendingReinitialize = true
            else
                local actualMode = GetActualMode()
                if PinnedFrames.currentMode and actualMode ~= PinnedFrames.currentMode then
                    PinnedFrames:Reinitialize()
                    PinnedFrames:ProcessAllSets()
                else


                    for i = 1, PinnedFrames.MAX_SETS do
                        local set = GetSetDB(i)
                        if set then PinnedFrames:SetEnabled(i, set.enabled) end
                    end


                    PinnedFrames:PruneOrphanedSets()
                    PinnedFrames:RequestProcessAllSets()
                end
            end
        end
        return
    end

    if event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        if PinnedFrames.initialized then
            PinnedFrames:OnBossFramesChanged()
        end
        return
    end

    if event == "UNIT_TARGETABLE_CHANGED" then
        if type(arg1) == "string" and arg1:match("^boss%d$") then
            if PinnedFrames.initialized then
                PinnedFrames:OnBossFramesChanged()
            end
        end
        return
    end

    if event == "UNIT_FACTION" then
        if type(arg1) == "string" and arg1:match("^boss%d$") then
            if PinnedFrames.initialized then
                PinnedFrames:OnBossFramesChanged()
            end
        end
        return
    end


    if PinnedFrames.initialized then

        local actualMode = GetActualMode()
        if PinnedFrames.currentMode and actualMode ~= PinnedFrames.currentMode then
            if DF:DebugActive("PINNED") then
                DF:Debug("PINNED", "Mode changed from %s to %s — reinitializing",
                    tostring(PinnedFrames.currentMode), tostring(actualMode))
            end
            PinnedFrames:Reinitialize()
            return
        end




        local inGroup = IsInGroup()
        if PinnedFrames.wasInGroup == nil then PinnedFrames.wasInGroup = inGroup end
        if inGroup ~= PinnedFrames.wasInGroup then
            PinnedFrames.wasInGroup = inGroup
            for i = 1, PinnedFrames.MAX_SETS do
                local set = GetSetDB(i)
                if set then PinnedFrames:SetEnabled(i, set.enabled) end
            end
        end



        PinnedFrames:RequestProcessAllSets()
    end
end)





function PinnedFrames:DebugPrint()
    local o = DF:Out("Pinned Frames")

    o:Section("Module state")
    o:Field("initialized", self.initialized, self.initialized and "GOOD" or "BAD")
    o:Field("current mode", self.currentMode or "unknown", self.currentMode and "NEUTRAL" or "WARN")
    o:Field("actual mode", GetActualMode(), "NEUTRAL")

    o:Field("profile DB", DF.db ~= nil, DF.db and "GOOD" or "BAD")
    local hlDB = GetPinnedDB()
    o:Field("pinnedFrames DB", hlDB ~= nil, hlDB and "GOOD" or "BAD")

    local roster = GetGroupRoster()
    local names = {}
    for name in pairs(roster) do names[#names + 1] = name end
    table.sort(names)
    o:Section("Group roster", #names == 0 and "solo" or (#names .. " members"))
    o:More(names, 8, "/who")

    for i = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(i)
        if not set then
            o:Section("Set " .. i)
            o:Line("(no config)", "NEUTRAL")
        else
            o:Section("Set " .. i .. (set.name and (" — " .. set.name) or ""),
                set.enabled and "enabled" or "disabled")
            o:Field("show label", set.showLabel, "NEUTRAL")
            local players = {}
            for j, p in ipairs(set.players) do



                players[j] = IsPlayerInGroup(p, roster) and p or (p .. " " .. DF.OUT.WARN .. "(not in group)|r")
            end
            o:Field("players", #set.players, #set.players > 0 and "GOOD" or "NEUTRAL")
            o:More(players, 6, "/df debug pinned info")

            local container = self.containers[i]
            local header = self.headers[i]
            local label = self.labels[i]
            
            if not container then
                o:Field("container", "missing", "BAD")
            else
                o:Field("container", string.format("%s, %.0f x %.0f",
                    container:IsShown() and "shown" or "hidden",
                    container:GetWidth(), container:GetHeight()),
                    container:IsShown() and "GOOD" or "NEUTRAL")
            end

            if not header then
                o:Field("header", "missing", "BAD")
            else
                o:Field("header", header:IsShown() and "shown" or "hidden",
                    header:IsShown() and "GOOD" or "NEUTRAL")
                o:Field("nameList", header:GetAttribute("nameList") or "(none)", "NEUTRAL")
                o:Field("sortMethod", header:GetAttribute("sortMethod") or "(none)", "NEUTRAL")
                o:Field("template", header:GetAttribute("template") or "(none)", "NEUTRAL")


                local childCount = 0
                local shownChildren = 0
                for j = 1, 40 do
                    local child = header:GetAttribute("child" .. j)
                    if child then
                        childCount = childCount + 1
                        if child:IsShown() then
                            shownChildren = shownChildren + 1
                        end
                    end
                end
                o:Field("children", childCount .. " total, " .. shownChildren .. " shown",
                    childCount > 0 and (shownChildren > 0 and "GOOD" or "WARN") or "NEUTRAL")

                local kids = {}
                for j = 1, childCount do
                    local child = header:GetAttribute("child" .. j)
                    if child then
                        kids[#kids + 1] = string.format("child%d  %s %s— unit=%s, %s|r", j,
                            child:GetName() or "unnamed", DF.OUT.NEUTRAL,
                            child:GetAttribute("unit") or "none",
                            child:IsShown() and "shown" or "hidden")
                    end
                end
                o:More(kids, 5, "/df debug headers map")
            end

            if not label then
                o:Field("label", "none", "NEUTRAL")
            else
                o:Field("label", (label:IsShown() and "shown" or "hidden")
                    .. ": " .. (label:GetText() or "(no text)"),
                    label:IsShown() and "GOOD" or "NEUTRAL")
            end
        end
    end

    o:Siblings("pinned")
end


function PinnedFrames:Test()
    local set = GetSetDB(1)
    if not set then
        DF:Err("Pinned test: no set 1 config found")
        return
    end
    
    local fullName = GetUnitName("player", true)
    

    local found = false
    for _, p in ipairs(set.players) do
        if p == fullName then
            found = true
            break
        end
    end
    
    if not found then
        table.insert(set.players, fullName)
        DF:Say("Pinned test: added " .. fullName .. " to set 1")
    else
        DF:Say("Pinned test: " .. fullName .. " is already in set 1", nil, "NEUTRAL")
    end
    

    set.enabled = true
    self:SetEnabled(1, true)
    

    self:UpdateHeaderNameList(1)
    
    local o = DF:Out("Pinned Frames", "test")
    o:Line("Set 1 enabled with the player added.", "GOOD")
    o:Hints("/df debug pinned info")
end












function PinnedFrames:IsTestModeActive()
    return self.testModeActive == true
end




local function GetPinnedDBForMode(isRaidMode)
    local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
    return db and db.pinnedFrames
end



function GetSetDBForMode(setIndex, isRaidMode)
    local hlDB = GetPinnedDBForMode(isRaidMode)
    return hlDB and hlDB.sets and hlDB.sets[setIndex]
end







local function CreatePlayerTestFrame(setIndex, index, container, isRaidMode, isBossSet)
    local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
    local frame = CreateFrame(
        "Button",
        "DandersPinnedTest" .. setIndex .. "_" .. index,
        container
    )
    frame:SetSize(db.frameWidth or 120, db.frameHeight or 50)

    frame.index = index
    frame.dfTestIndex = index
    DF:SetRaidFrameFlag(frame, isRaidMode)
    frame.dfIsTestFrame = true
    frame.dfIsDandersFrame = true
    frame.dfIsPinnedTestFrame = true














    frame.isPinnedFrame = true
    frame.isPinnedBossFrame = isBossSet or false
    frame.pinnedSetIndex = setIndex





    if isBossSet then
        frame.unit = "boss" .. index
    else
        frame.unit = isRaidMode and ("raid" .. index) or (index == 1 and "player" or ("party" .. (index - 1)))
    end

    frame:EnableMouse(true)
    frame:RegisterForClicks("AnyUp")

    if DF.CreateFrameElements then
        DF:CreateFrameElements(frame, isRaidMode)
    end
    if DF.ApplyFrameStyle then
        DF:ApplyFrameStyle(frame)
    end

    frame:Hide()
    return frame
end





function PinnedFrames:EnsureTestContainer(setIndex, set, isRaidMode)
    local container = self.testContainers[setIndex]
    if not container then
        container = CreateFrame(
            "Frame",
            "DandersPinnedTestContainer" .. setIndex,
            UIParent
        )
        container:SetFrameStrata("MEDIUM")
        self.testContainers[setIndex] = container
    end

    local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
    local frameWidth, frameHeight = GetSetFrameSize(set, db)
    container:SetSize(frameWidth, frameHeight)




    local pos = set.position or {}
    local scale = GetSetScale(set, db)
    container:SetScale(scale)
    PositionPinnedContainer(container, set, pos, frameWidth, frameHeight)
    container:Show()





    local testLabel = container.testLabel
    if not testLabel then
        testLabel = UIParent:CreateFontString(
            "DandersPinnedTest" .. setIndex .. "Label",
            "OVERLAY"
        )
        DF.GUI:SetSettingsFont(testLabel, 12, "")
        testLabel:SetTextColor(0.8, 0.8, 1.0)
        container.testLabel = testLabel
    end
    testLabel:ClearAllPoints()
    testLabel:SetPoint("BOTTOM", container, "TOP", 0, 2)
    local labelText = set.name
    if not labelText or labelText == "" then
        labelText = format(DF.L["Pinned %d"], setIndex)
    end
    testLabel:SetText(labelText)
    testLabel:SetShown(set.showLabel)

    return container
end




function PinnedFrames:EnsurePlayerTestFramePool(setIndex, count, isRaidMode, isBossSet)
    local container = self.testContainers[setIndex]
    if not container then return end
    if count < 1 then count = 1 end


    local cap = isBossSet and 8 or (isRaidMode and 40 or 5)
    if count > cap then count = cap end

    self.testFrames[setIndex] = self.testFrames[setIndex] or {}
    local pool = self.testFrames[setIndex]

    for i = 1, count do
        if not pool[i] then
            pool[i] = CreatePlayerTestFrame(setIndex, i, container, isRaidMode, isBossSet)
        else


            pool[i]:SetParent(container)
            local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
            local setDB = GetSetDBForMode(setIndex, isRaidMode)
            local fw, fh = GetSetFrameSize(setDB, db)
            pool[i].dfPinnedWidth, pool[i].dfPinnedHeight = fw, fh
            pool[i].dfPinnedBorderDB = GetSetBorderDB(setDB, GetSetBaselineDB(setDB, db))
            pool[i].dfDB = setDB and BuildPinnedEffDB(db, setDB.hideAuras, setDB.hideIcons) or nil
            pool[i].dfAuraPresetOverride = setDB and setDB.auraDesignerPreset
            pool[i].dfTextPresetOverride = setDB and setDB.textDesignerPreset
            pool[i]:SetSize(fw, fh)
            DF:SetRaidFrameFlag(pool[i], isRaidMode)
            pool[i].isPinnedBossFrame = isBossSet or false
        end
    end
end



function PinnedFrames:ApplyPlayerTestLayout(setIndex, set, isRaidMode)
    local container = self.testContainers[setIndex]
    local pool = self.testFrames[setIndex]
    if not set or not container or not pool then return end

    local db = isRaidMode and DF:GetRaidDB() or DF:GetDB()
    local frameWidth, frameHeight = GetSetFrameSize(set, db)
    local borderDB = GetSetBorderDB(set, GetSetBaselineDB(set, db))
    local effDB = BuildPinnedEffDB(db, set.hideAuras, set.hideIcons)

    local hSpacing, vSpacing = GetSetSpacing(set, db)
    local unitsPerRow = set.unitsPerRow or 5
    local frameAnchor = set.frameAnchor or "START"
    local columnAnchor = set.columnAnchor or "START"
    local horizontal = GetSetGrowDirection(set) == "HORIZONTAL"
    local anchor = GetContainerAnchorPoint(set)

    local n = set.testCount or 3

    local maxN = IsBossSet(set) and 8 or (isRaidMode and 40 or 5)
    if n < 1 then n = 1 end
    if n > maxN then n = maxN end





    local rows = math.ceil(n / unitsPerRow)
    local cols = math.min(n, unitsPerRow)
    local containerWidth, containerHeight
    if horizontal then
        containerWidth = cols * frameWidth + math.max(0, cols - 1) * hSpacing
        containerHeight = rows * frameHeight + math.max(0, rows - 1) * vSpacing
    else
        containerWidth = rows * frameWidth + math.max(0, rows - 1) * hSpacing
        containerHeight = cols * frameHeight + math.max(0, cols - 1) * vSpacing
    end
    container:SetSize(math.max(containerWidth, 50), math.max(containerHeight, 30))

    for i = 1, 40 do
        local f = pool[i]
        if f then
            if i <= n then
                f.dfPinnedWidth, f.dfPinnedHeight = frameWidth, frameHeight
                f.dfPinnedBorderDB = borderDB
                f.dfDB = effDB
                f.dfAuraPresetOverride = set.auraDesignerPreset
                f.dfTextPresetOverride = set.textDesignerPreset
                DF:SetPixelPerfectSize(f, frameWidth, frameHeight, effDB or db)
                DF:SetRaidFrameFlag(f, isRaidMode)

                local slotIndex = i - 1
                local row = math.floor(slotIndex / unitsPerRow)
                local col = slotIndex - row * unitsPerRow

                local xStep = frameWidth + hSpacing
                local yStep = frameHeight + vSpacing
                local xOff, yOff
                if horizontal then
                    if frameAnchor == "END" then xOff = -col * xStep else xOff = col * xStep end
                    if columnAnchor == "END" then yOff = row * yStep else yOff = -row * yStep end
                else
                    if frameAnchor == "END" then yOff = col * yStep else yOff = -col * yStep end
                    if columnAnchor == "END" then xOff = -row * xStep else xOff = row * xStep end
                end

                f:ClearAllPoints()
                f:SetPoint(anchor, container, anchor, xOff, yOff)
                f:Show()
            else
                f:Hide()
            end
        end
    end
end


function PinnedFrames:HidePlayerTestFrames(setIndex)
    local pool = self.testFrames[setIndex]
    if pool then
        for i = 1, #pool do
            if pool[i] then pool[i]:Hide() end
        end
    end
    local container = self.testContainers[setIndex]
    if container then
        if container.testLabel then container.testLabel:Hide() end
        container:Hide()
    end
end







function PinnedFrames:EnterTestMode()
    if not self.initialized then return end
    if InCombatLockdown() then return end







    local isRaidMode
    if DF.raidTestMode then
        isRaidMode = true
    elseif DF.testMode then
        isRaidMode = false
    else
        return
    end

    self.testModeActive = true
    local actualModeMatches = (isRaidMode == IsInRaid())






    for setIndex = 1, PinnedFrames.MAX_SETS do
        if self.headers[setIndex] then self.headers[setIndex]:Hide() end
        if self.labels[setIndex] then self.labels[setIndex]:Hide() end
    end


    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end

    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDBForMode(setIndex, isRaidMode)
        if set and set.enabled then
            local isBossSet = IsBossSet(set)
            local n = set.testCount or 3
            local cap = isBossSet and 8 or (isRaidMode and 40 or 5)
            if n < 1 then n = 1 end
            if n > cap then n = cap end





            if actualModeMatches and self.headers[setIndex] and not isBossSet then
                self.headers[setIndex]:Hide()
            end





            if actualModeMatches then
                local realContainer = self.containers[setIndex]
                if realContainer then
                end
                local realLabel = self.labels[setIndex]
                if realLabel then
                    realLabel:Hide()
                end
            end

            self:EnsureTestContainer(setIndex, set, isRaidMode)

            self:EnsurePlayerTestFramePool(setIndex, n, isRaidMode, isBossSet)
            self:ApplyPlayerTestLayout(setIndex, set, isRaidMode)

            local pool = self.testFrames[setIndex]
            if pool then
                for i = 1, n do
                    if pool[i] and DF.UpdateTestFrame then











                        if DF.ApplyFrameLayout then DF:ApplyFrameLayout(pool[i]) end
                        DF:UpdateTestFrame(pool[i], i, true)
                    end
                end
            end
        end
    end
end









function PinnedFrames:RefreshTestMode(withLayout)
    if not self.testModeActive then return end








    local isRaidMode
    if DF.raidTestMode then
        isRaidMode = true
    elseif DF.testMode then
        isRaidMode = false
    else
        return
    end

    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDBForMode(setIndex, isRaidMode)
        local pool = set and set.enabled and self.testFrames[setIndex]
        if pool then
            if withLayout then
                self:ApplyPlayerTestLayout(setIndex, set, isRaidMode)
            end
            local n = set.testCount or 3
            local cap = IsBossSet(set) and 8 or (isRaidMode and 40 or 5)
            if n < 1 then n = 1 end
            if n > cap then n = cap end
            for i = 1, n do
                if pool[i] and DF.UpdateTestFrame then



                    if withLayout and DF.ApplyFrameLayout then
                        DF:ApplyFrameLayout(pool[i])
                    end
                    DF:UpdateTestFrame(pool[i], i, withLayout and true or false)
                end
            end
        end
    end
end























function PinnedFrames:RefreshTestModeSets()
    if not self.testModeActive then return end





    if InCombatLockdown() then return end
    for i = 1, PinnedFrames.MAX_SETS do
        self:HidePlayerTestFrames(i)
    end
    self.testModeActive = false
    self:EnterTestMode()
end





function PinnedFrames:ExitTestMode()
    if InCombatLockdown() then






        for setIndex = 1, PinnedFrames.MAX_SETS do
            self:HidePlayerTestFrames(setIndex)
        end



        if DF.TeardownTestFrameVisuals then DF:TeardownTestFrameVisuals() end




        self.pendingExitTestMode = true
        return
    end
    self.pendingExitTestMode = nil
    self.testModeActive = false


    for setIndex = 1, PinnedFrames.MAX_SETS do
        self:HidePlayerTestFrames(setIndex)
    end



    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)





        local visible = set and PinnedSetVisible(set)
        if set and not IsBossSet(set) and visible and self.headers[setIndex] then
            self.headers[setIndex]:Show()
        end


        if visible and self.containers[setIndex] then
            self.containers[setIndex]:Show()
        end


        if set then
            local realContainer = self.containers[setIndex]
            if realContainer then




                if set.position then
                    local cw, ch = GetSetFrameSize(set, GetPinnedModeDB())
                    PositionPinnedContainer(realContainer, set, set.position, cw, ch)
                end
            end
            local realLabel = self.labels[setIndex]
            if realLabel then
                realLabel:SetShown(visible and set.showLabel)
            end
        end
    end



    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end




    C_Timer.After(0.15, function()
        for setIndex = 1, PinnedFrames.MAX_SETS do
            local frames = self.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    local f = frames[i]
                    if f and f:IsShown() and f.unit and DF.FullFrameRefresh then
                        DF:FullFrameRefresh(f)
                    end
                end
            end
        end
    end)
end











local BOSS_SPAWN_DEMO = {
    { 1, "+",  0.5 },
    { 2, "+",  2.0 },
    { 3, "+",  4.0 },
    { 2, "-",  6.0 },
    { 4, "+",  7.5 },
    { 1, "-",  9.5 },
    { 5, "+", 11.0 },
    { 3, "-", 13.0 },
    { 6, "+", 14.5 },
    { 4, "-", 16.5 },
    { 5, "-", 18.5 },
    { 6, "-", 20.0 },
}



local function ParseBossSpawnScript(script)
    if type(script) ~= "string" or script == "" then
        return nil, "empty script"
    end
    local steps = {}
    for chunk in string.gmatch(script, "[^,]+") do
        local chunkTrim = chunk:match("^%s*(.-)%s*$")
        local idx, sign, t = chunkTrim:match("^(%d+)([%+%-]):(%-?%d+%.?%d*)$")
        if not idx then
            return nil, "bad step '" .. chunkTrim .. "' (expected form '1+:0')"
        end
        idx = tonumber(idx)
        t = tonumber(t)
        if not idx or idx < 1 or idx > 8 then
            return nil, "boss index " .. tostring(idx) .. " out of range 1..8"
        end
        if not t or t < 0 then
            return nil, "negative or invalid time in '" .. chunkTrim .. "'"
        end
        table.insert(steps, { idx, sign, t })
    end
    table.sort(steps, function(a, b) return a[3] < b[3] end)
    return steps
end




PinnedFrames.bossSpawnGeneration = 0



local function ForceBossFrameVisible(setIndex, bossIndex, show)



    if InCombatLockdown() then return end
    local frames = PinnedFrames.bossFrames[setIndex]
    if not frames then return end
    local f = frames[bossIndex]
    if not f then return end
    RegisterStateDriver(f, "visibility", show and "show" or "hide")
    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
end


local function RestoreBossFrameDrivers()
    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set and set.enabled and IsBossSet(set) then
            local frames = PinnedFrames.bossFrames[setIndex]
            if frames then
                for i = 1, 8 do
                    local f = frames[i]
                    if f then
                        RegisterStateDriver(f, "visibility",
                            "[@boss" .. i .. ",help]show;hide")
                    end
                end
            end
        end
    end
    if DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end
end


function PinnedFrames:RunBossSpawnScript(steps)
    self.bossSpawnGeneration = self.bossSpawnGeneration + 1
    local myGen = self.bossSpawnGeneration


    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set and set.enabled and IsBossSet(set) then
            for i = 1, 8 do
                ForceBossFrameVisible(setIndex, i, false)
            end
        end
    end

    local maxT = 0
    for _, step in ipairs(steps) do
        local bossIndex, sign, t = step[1], step[2], step[3]
        if t > maxT then maxT = t end
        C_Timer.After(t, function()
            if PinnedFrames.bossSpawnGeneration ~= myGen then return end
            for setIndex = 1, PinnedFrames.MAX_SETS do
                local set = GetSetDB(setIndex)
                if set and set.enabled and IsBossSet(set) then
                    ForceBossFrameVisible(setIndex, bossIndex, sign == "+")
                end
            end
        end)
    end


    C_Timer.After(maxT + 2, function()
        if PinnedFrames.bossSpawnGeneration ~= myGen then return end
        PinnedFrames:StopBossSpawn(true)
    end)
end


function PinnedFrames:StopBossSpawn(auto)
    self.bossSpawnGeneration = self.bossSpawnGeneration + 1
    RestoreBossFrameDrivers()
    if auto then
        DF:Say("bossspawn script finished", "real drivers restored")
    else
        DF:Say("bossspawn cancelled", "real drivers restored")
    end
end





function PinnedFrames:SetBossSpawnTest(arg)
    if not arg or arg == "" or arg == "off" then
        self:StopBossSpawn(false)
        return
    end

    local anyBossSet = false
    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set and set.enabled and IsBossSet(set) then
            anyBossSet = true
            break
        end
    end
    if not anyBossSet then
        DF:Err("No enabled boss-mode sets. Enable a pinned set and set its Frame Type to 'Friendly Boss NPCs' first.")
        return
    end

    local steps
    if arg == "demo" then
        steps = BOSS_SPAWN_DEMO
    else
        local parsed, err = ParseBossSpawnScript(arg)
        if not parsed then
            local o = DF:Out("Pinned Frames", "bossspawn")
            o:Line("Parse error: " .. err, "BAD")
            o:Line("Expected: 1+:0,3+:2,1-:5   (index <+|->:<seconds>)", "NEUTRAL")
            return
        end
        steps = parsed
    end

    DF:Say("bossspawn running", #steps .. " steps")
    self:RunBossSpawnScript(steps)
end









function PinnedFrames:SetBossTestMode(visibleCount)
    if InCombatLockdown() then
        DF:Err("Boss test mode cannot toggle during combat")
        return
    end

    local isDyn = (visibleCount == "dyn")
    if not isDyn then
        visibleCount = tonumber(visibleCount) or 0
        if visibleCount < 0 then visibleCount = 0 end
        if visibleCount > 8 then visibleCount = 8 end
    end

    self.bossTestMode = isDyn or (visibleCount > 0)
    self.bossTestCount = visibleCount

    local anyToggled = false
    for setIndex = 1, PinnedFrames.MAX_SETS do
        local set = GetSetDB(setIndex)
        if set and set.enabled and IsBossSet(set) then
            local frames = self.bossFrames[setIndex]
            if frames then
                if isDyn then








                    local conditions = {
                        [1] = "show",
                        [2] = "[mod:shift]show;hide",
                        [3] = "[mod:shift]show;hide",
                        [4] = "[mod:ctrl]show;hide",
                        [5] = "[mod:ctrl]show;hide",
                        [6] = "[mod:alt]show;hide",
                        [7] = "[mod:alt]show;hide",
                        [8] = "[mod:alt]show;hide",
                    }
                    for i = 1, 8 do
                        local f = frames[i]
                        if f then
                            RegisterStateDriver(f, "visibility", conditions[i])
                        end
                    end
                elseif visibleCount > 0 then



                    for i = 1, 8 do
                        local f = frames[i]
                        if i <= visibleCount then
                            RegisterStateDriver(f, "visibility", "show")
                        else
                            RegisterStateDriver(f, "visibility", "hide")
                        end
                    end
                else

                    for i = 1, 8 do
                        local f = frames[i]
                        if f then
                            RegisterStateDriver(f, "visibility", "[@boss" .. i .. ",help]show;hide")
                        end
                    end
                end
                anyToggled = true
            end
        end
    end



    if anyToggled and DF.InvalidatePinnedUnitCache then DF:InvalidatePinnedUnitCache() end

    if not anyToggled then
        DF:Err("No enabled boss-mode sets. Enable a pinned set and set its Frame Type to 'Friendly Boss NPCs' first.")
    elseif isDyn then
        local o = DF:Out("Pinned Frames", "boss test — dynamic")
        o:Line("boss1 always shown", "GOOD")
        o:Line("hold SHIFT for +2,3   CTRL for +4,5   ALT for +6,7,8", "NEUTRAL")
        o:Line("works in combat", "NEUTRAL")
        o:Hints("/df debug pinned bosstest off")
    elseif visibleCount > 0 then
        local o = DF:Out("Pinned Frames", "boss test")
        o:Line(format("Showing %d boss frames.", visibleCount), "GOOD")
        o:Hints("/df debug pinned bosstest off")
    else
        DF:Say("Boss test mode off", "real state drivers restored")
    end
end


DF:RegisterDebugSlash("DFPINNED", "Pinned frames diagnostics", false, "/dfpinned")
SlashCmdList["DFPINNED"] = function(msg)
    if msg == "info" then
        PinnedFrames:DebugPrint()
    elseif msg == "reinit" then
        PinnedFrames:Reinitialize()
        DF:Say("Pinned frames reinitialised")
    elseif msg == "test" then
        PinnedFrames:Test()
    elseif msg and msg:match("^bosstest") then

        local arg = msg:match("^bosstest%s+(%S+)")
        if arg == "off" or arg == "0" or arg == nil then
            PinnedFrames:SetBossTestMode(0)
        elseif arg == "dyn" then
            PinnedFrames:SetBossTestMode("dyn")
        else
            PinnedFrames:SetBossTestMode(tonumber(arg) or 0)
        end
    elseif msg and msg:match("^bossspawn") then
        local arg = msg:match("^bossspawn%s+(.+)$")
        PinnedFrames:SetBossSpawnTest(arg)
    else
        local o = DF:Out("Pinned Frames")
        o:Section("Commands")
        o:Item("info", "detailed state dump")
        o:Item("test", "add the player to set 1 and enable")
        o:Item("reinit", "reinitialise frames")
        o:Section("Boss frame testing")
        o:Item("bosstest <1-8>", "show N boss frames to test secure positioning")
        o:Item("bosstest dyn", "boss1 always, +2,3 SHIFT, +4,5 CTRL, +6,7,8 ALT", "GOOD")
        o:Line("works in combat", "NEUTRAL")
        o:Item("bosstest off", "leave boss test mode")
        o:Section("Spawn scripting")
        o:Item("bossspawn demo", "20s simulated spawn/despawn sequence")
        o:Item("bossspawn <script>", "custom timed script, e.g. 1+:0,3+:2,1-:5")
        o:Item("bossspawn off", "cancel a running script")
        o:Line("Ongoing tracing is in the debug console — enable the PINNED category.", "NEUTRAL")
        o:Hints("/df debug pinned info", "/df console")
    end
end
