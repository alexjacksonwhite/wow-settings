local addonName, DF = ...






local FlatRaidFrames = {}
DF.FlatRaidFrames = FlatRaidFrames






FlatRaidFrames.header = nil
FlatRaidFrames.innerContainer = nil
FlatRaidFrames.initialized = false


FlatRaidFrames.pendingNameListUpdate = false
FlatRaidFrames.pendingLayoutUpdate = false
FlatRaidFrames.pendingVisibility = nil
FlatRaidFrames.pendingInitialize = false
FlatRaidFrames.pendingReinitialize = false








local DebugPrint = DF:MakeDebugPrinter("FLATRAID")



local function BuildGroupFilter()
    local db = DF:GetRaidDB()
    if not db or not db.raidGroupVisible then
        return "1,2,3,4,5,6,7,8"
    end
    local groups = {}
    for i = 1, 8 do
        local visible = db.raidGroupVisible[i]
        if visible == nil or visible then
            groups[#groups + 1] = tostring(i)
        end
    end
    if #groups == 0 then
        return "1,2,3,4,5,6,7,8"
    end
    return table.concat(groups, ",")
end






local function GetRaidDB()
    return DF:GetRaidDB()
end


local function ShouldBeActive()
    local db = GetRaidDB()
    return db and not db.raidUseGroups
end


local function FlatModeReachable()
    if ShouldBeActive() then return true end
    local real = DF._realRaidDB
    if real and real.raidUseGroups == false then return true end
    local ap = DF.db and DF.db.raidAutoProfiles
    if type(ap) ~= "table" or not ap.enabled then return false end
    local function flat(p)
        return type(p) == "table" and type(p.overrides) == "table" and p.overrides.raidUseGroups == false
    end
    if type(ap.mythic) == "table" and flat(ap.mythic.profile) then return true end
    for _, ct in ipairs({ "instanced", "openWorld" }) do
        local list = type(ap[ct]) == "table" and ap[ct].profiles
        if type(list) == "table" then
            for _, p in ipairs(list) do
                if flat(p) then return true end
            end
        end
    end
    return false
end







local function GetHeaderAnchorPoint(db)
    local horizontal = (db.growDirection == "HORIZONTAL")
    local frameAnchor = db.raidFlatFrameAnchor or "START"
    local columnAnchor = db.raidFlatColumnAnchor or "START"
    
    if horizontal then

        if frameAnchor == "END" then
            return (columnAnchor == "END") and "BOTTOMRIGHT" or "TOPRIGHT"
        else
            return (columnAnchor == "END") and "BOTTOMLEFT" or "TOPLEFT"
        end
    else

        if frameAnchor == "END" then
            return (columnAnchor == "END") and "BOTTOMRIGHT" or "BOTTOMLEFT"
        else
            return (columnAnchor == "END") and "TOPRIGHT" or "TOPLEFT"
        end
    end
end





local function GetGrowthAnchorPoint(db)
    local growthAnchor = db.raidFlatGrowthAnchor or "START"
    local horizontal = (db.growDirection == "HORIZONTAL")
    
    if growthAnchor == "START" then
        return "TOPLEFT"
    elseif growthAnchor == "CENTER" then
        return "CENTER"
    elseif growthAnchor == "END" then

        if horizontal then

            return "BOTTOMLEFT"
        else

            return "TOPRIGHT"
        end
    else

        return growthAnchor
    end
end





















local function WithPlaceholderToken(list, hidden, placeholderOutsideSet)
    if hidden or placeholderOutsideSet or not UNKNOWNOBJECT then return list end
    if list == "" then return UNKNOWNOBJECT end
    return list .. "," .. UNKNOWNOBJECT
end

function FlatRaidFrames:BuildSortedNameList()
    local db = GetRaidDB()
    if not db then return "" end
    
    local numMembers = GetNumGroupMembers()
    if numMembers == 0 then

        return DF:GetPartyHeaderName("player") or ""
    end
    

    local separateMeleeRanged = db.sortSeparateMeleeRanged
    local sortByClass = db.sortByClass
    local sortAlphabetical = db.sortAlphabetical
    

    local meleeSpecs = DF.MELEE_SPECS
    
    local meleeClasses = DF.MELEE_CLASSES
    

    local function GetMeleeRangedType(unit, role, class)
        if role ~= "DAMAGER" then return nil end
        








        local specID
        if DF.UnitIsUnit(unit, "player") then
            local spec = C_SpecializationInfo.GetSpecialization()
            if spec then
                specID = C_SpecializationInfo.GetSpecializationInfo(spec)
            end
        else
            local cache = DF.SecureSort and DF.SecureSort.specCache
            if cache then
                local name = GetUnitName(unit, true)
                local cached = name and cache[name]
                if cached and cached.specID and cached.specID > 0 then
                    specID = cached.specID
                end
            end
            if not specID then
                specID = (C_SpecializationInfo.GetInspectSpecialization or GetInspectSpecialization)(unit)
            end
        end
        

        if specID and specID > 0 and not DF.IS_FOREVER then
            return meleeSpecs[specID] and "MELEE" or "RANGED"
        end
        

        return meleeClasses[class] and "MELEE" or "RANGED"
    end
    

    local roleOrder = db.sortRoleOrder or {"TANK", "HEALER", "MELEE", "RANGED"}
    local rolePriority = {}
    
    for i, role in ipairs(roleOrder) do
        if separateMeleeRanged then

            rolePriority[role] = i
        else

            if role == "MELEE" or role == "RANGED" then
                if not rolePriority["DAMAGER"] then
                    rolePriority["DAMAGER"] = i
                end
            else
                rolePriority[role] = i
            end
        end
    end
    

    rolePriority["TANK"] = rolePriority["TANK"] or 1
    rolePriority["HEALER"] = rolePriority["HEALER"] or 2
    if separateMeleeRanged then
        rolePriority["MELEE"] = rolePriority["MELEE"] or 3
        rolePriority["RANGED"] = rolePriority["RANGED"] or 4
    else
        rolePriority["DAMAGER"] = rolePriority["DAMAGER"] or 3
    end
    rolePriority["NONE"] = 99
    

    local classOrder = db.sortClassOrder or {
        "DEATHKNIGHT", "DEMONHUNTER", "DRUID", "EVOKER", "HUNTER", 
        "MAGE", "MONK", "PALADIN", "PRIEST", "ROGUE", 
        "SHAMAN", "WARLOCK", "WARRIOR"
    }
    local classPriority = {}
    for i, className in ipairs(classOrder) do
        classPriority[className] = i
    end
    

    local members = {}
    local playerEntry = nil



    local issecretvalue = issecretvalue or function() return false end






    local hidden = DF.GetPinnedHiddenNames and DF:GetPinnedHiddenNames()
    local placeholderOutsideSet = false

    for i = 1, numMembers do
        local unit = "raid" .. i












        local fullName, _, subgroup = GetRaidRosterInfo(i)
        if not issecretvalue(fullName) and fullName == UNKNOWNOBJECT
            and subgroup and db.raidGroupVisible and db.raidGroupVisible[subgroup] == false then
            placeholderOutsideSet = true
        end

        if not issecretvalue(fullName) and fullName and fullName ~= UNKNOWNOBJECT then

            if subgroup and db.raidGroupVisible and db.raidGroupVisible[subgroup] == false then

            else
            local name = fullName:match("([^%-]+)") or fullName

            local role = UnitGroupRolesAssigned(unit)
            if role == "NONE" then role = "DAMAGER" end
            
            local _, class = UnitClass(unit)
            class = class or "UNKNOWN"
            

            local sortRole
            if separateMeleeRanged then
                local meleeRanged = GetMeleeRangedType(unit, role, class)
                sortRole = meleeRanged or role
            else
                sortRole = role
            end
            
            local isPlayer = DF.UnitIsUnit(unit, "player")
            



            local entry = {
                name = isPlayer and fullName or name,
                fullName = fullName,
                role = role,
                sortRole = sortRole,
                class = class,
                classPriority = classPriority[class] or 99,
                rolePriority = rolePriority[sortRole] or 99,
                isPlayer = isPlayer,
                unit = unit,
            }
            
            if isPlayer then
                if not (hidden and hidden.__hidePlayer) then
                    playerEntry = entry
                end
            else
                if not (hidden and hidden[fullName]) then
                    table.insert(members, entry)
                end
            end
            end
        end
    end
    





    if not db.sortEnabled then
        local ordered = {}
        if playerEntry then ordered[#ordered + 1] = playerEntry end
        for _, e in ipairs(members) do ordered[#ordered + 1] = e end
        table.sort(ordered, function(a, b)
            local ia = tonumber(string.match(a.unit or "", "%d+")) or 50
            local ib = tonumber(string.match(b.unit or "", "%d+")) or 50
            if ia ~= ib then return ia < ib end
            return (a.fullName or "") < (b.fullName or "")
        end)
        local idxNames = {}
        for _, e in ipairs(ordered) do
            idxNames[#idxNames + 1] = e.isPlayer and e.name or e.fullName
        end
        local idxResult = WithPlaceholderToken(table.concat(idxNames, ","), hidden, placeholderOutsideSet)
        DebugPrint("BuildSortedNameList (sorting off, index order):", idxResult)
        return idxResult
    end







    local function NameKey(m)
        local n = m.fullName or m.name
        if n == nil or issecretvalue(n) then return tostring(m.unit) end
        return n
    end


    local function sortFunc(a, b)

        if a.rolePriority ~= b.rolePriority then
            return a.rolePriority < b.rolePriority
        end


        if sortByClass then
            if a.classPriority ~= b.classPriority then
                return a.classPriority < b.classPriority
            end
        end

        local nameA, nameB = NameKey(a), NameKey(b)


        if sortAlphabetical then
            if sortAlphabetical == "ZA" then
                return nameA > nameB
            else
                return nameA < nameB
            end
        end






        if nameA ~= nameB then
            return nameA < nameB
        end
        return false
    end
    

    table.sort(members, sortFunc)
    

    local selfPosition = db.sortSelfPosition or "FIRST"
    local names = {}
    
    if selfPosition == "FIRST" and playerEntry then

        table.insert(names, playerEntry.name)
        for _, entry in ipairs(members) do
            table.insert(names, entry.fullName)
        end
    elseif selfPosition == "LAST" and playerEntry then

        for _, entry in ipairs(members) do
            table.insert(names, entry.fullName)
        end
        table.insert(names, playerEntry.name)
    else

        if playerEntry then
            table.insert(members, playerEntry)
            table.sort(members, sortFunc)
        end
        for _, entry in ipairs(members) do
            if entry.isPlayer then
                table.insert(names, entry.name)
            else
                table.insert(names, entry.fullName)
            end
        end
    end
    
    local result = WithPlaceholderToken(table.concat(names, ","), hidden, placeholderOutsideSet)
    DebugPrint("BuildSortedNameList result:", result)
    return result
end






function FlatRaidFrames:CreateFrames()
    if self.header then
        DebugPrint("Header already exists, skipping creation")
        return
    end
    
    if InCombatLockdown() then
        DebugPrint("In combat, cannot create frames")
        return
    end
    

    if not DF.raidContainer then
        DebugPrint("raidContainer doesn't exist yet, deferring creation")
        return
    end
    
    local db = GetRaidDB()
    if not db then
        DebugPrint("No raid DB available")
        return
    end
    
    DebugPrint("Creating FlatRaidFrames...")
    





    self.innerContainer = CreateFrame("Frame", "DandersFlatRaidInnerContainer", DF.raidContainer)
    self.innerContainer:SetSize(100, 100)
    

    local growthAnchor = GetGrowthAnchorPoint(db)
    self.innerContainer:SetPoint(growthAnchor, DF.raidContainer, growthAnchor, 0, 0)
    DebugPrint("InnerContainer anchored to:", growthAnchor)
    



    self.header = CreateFrame("Frame", "DandersFlatRaidHeader", self.innerContainer, "SecureGroupHeaderTemplate")
    

    self.header:SetAttribute("showPlayer", true)
    self.header:SetAttribute("showParty", false)
    self.header:SetAttribute("showRaid", true)
    self.header:SetAttribute("showSolo", true)
    self.header:SetAttribute("groupFilter", BuildGroupFilter())
    

    self.header:SetAttribute("template", "DandersUnitButtonTemplate")
    




    self:ApplyLayoutAttributesInternal()
    

    self.header:SetAttribute("frameWidth", db.frameWidth or 80)
    self.header:SetAttribute("frameHeight", db.frameHeight or 40)
    



    self.header:SetAttribute("startingIndex", -39)
    self.header:Show()
    self.header:SetAttribute("startingIndex", 1)

    

    local childCount = 0
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40
    for i = 1, 40 do
        local child = self.header:GetAttribute("child" .. i)
        if child then
            childCount = childCount + 1
            DF:SetPixelPerfectSize(child, frameWidth, frameHeight, db)
            child.isRaidFrame = true
            if DF.RegisterRaidFrame then DF:RegisterRaidFrame(child) end
        end
    end
    DebugPrint("Created", childCount, "child frames, sized to", frameWidth, "x", frameHeight)


    self.header:SetAttribute("sortMethod", "NAMELIST")
    self.header:SetAttribute("groupFilter", nil)
    self:UpdateNameList()
    

    self.header:Hide()
    self.innerContainer:Hide()
    
    DebugPrint("FlatRaidFrames creation complete")
end



function FlatRaidFrames:ApplyLayoutAttributesInternal()
    local header = self.header
    if not header then return end
    
    local db = GetRaidDB()
    if not db then return end
    
    local horizontal = (db.growDirection == "HORIZONTAL")
    local hSpacing = db.raidFlatHorizontalSpacing or 2
    local vSpacing = db.raidFlatVerticalSpacing or 2
    local unitsPerRow = db.raidPlayersPerRow or 5
    local frameAnchor = db.raidFlatFrameAnchor or "START"
    local columnAnchor = db.raidFlatColumnAnchor or "START"
    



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
    

    local headerAnchorPoint = GetHeaderAnchorPoint(db)
    header:ClearAllPoints()
    header:SetPoint(headerAnchorPoint, self.innerContainer, headerAnchorPoint, 0, 0)
    
    DebugPrint("ApplyLayoutAttributesInternal:")
    DebugPrint("  headerAnchor:", headerAnchorPoint)
    DebugPrint("  point:", point, "xOff:", xOff, "yOff:", yOff)
    DebugPrint("  columnAnchorPoint:", colAnchorPoint)
end






function FlatRaidFrames:ApplyLayoutSettings(skipRefresh)
    local header = self.header
    if not header then return end
    
    if InCombatLockdown() then
        self.pendingLayoutUpdate = true
        DebugPrint("Layout update deferred (combat)")
        return
    end
    
    local db = GetRaidDB()
    if not db then return end
    
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40
    
    local horizontal = (db.growDirection == "HORIZONTAL")
    local hSpacing = db.raidFlatHorizontalSpacing or 2
    local vSpacing = db.raidFlatVerticalSpacing or 2
    local unitsPerRow = db.raidPlayersPerRow or 5
    local frameAnchor = db.raidFlatFrameAnchor or "START"
    local columnAnchor = db.raidFlatColumnAnchor or "START"
    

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
    

    if self.innerContainer then
        local growthAnchor = GetGrowthAnchorPoint(db)
        self.innerContainer:ClearAllPoints()
        self.innerContainer:SetPoint(growthAnchor, DF.raidContainer, growthAnchor, 0, 0)
    end
    

    local headerAnchorPoint = GetHeaderAnchorPoint(db)
    header:ClearAllPoints()
    header:SetPoint(headerAnchorPoint, self.innerContainer, headerAnchorPoint, 0, 0)
    
    DebugPrint("ApplyLayoutSettings:")
    DebugPrint("  horizontal:", horizontal)
    DebugPrint("  frameAnchor:", frameAnchor, "columnAnchor:", columnAnchor)
    DebugPrint("  headerAnchor:", headerAnchorPoint)
    DebugPrint("  frameSize:", frameWidth, "x", frameHeight)
    DebugPrint("  spacing:", hSpacing, vSpacing)
    DebugPrint("  unitsPerRow:", unitsPerRow)
    






    if not skipRefresh and header:IsShown() then

        local currentNameList = header:GetAttribute("nameList")
        local currentGroupBy = header:GetAttribute("groupBy")
        local currentGroupingOrder = header:GetAttribute("groupingOrder")
        local currentGroupFilter = header:GetAttribute("groupFilter")
        local currentSortMethod = header:GetAttribute("sortMethod")
        

        header:SetAttribute("groupBy", nil)
        header:SetAttribute("nameList", "")
        


        for i = 1, 40 do
            local child = header:GetAttribute("child" .. i)
            if child then
                child:ClearAllPoints()
                child.isRaidFrame = true
                if DF.RegisterRaidFrame then DF:RegisterRaidFrame(child) end
            end
        end
        

        header:Hide()
        header:Show()
        

        if currentGroupBy then

            header:SetAttribute("groupingOrder", currentGroupingOrder)
            header:SetAttribute("groupFilter", currentGroupFilter)
            header:SetAttribute("sortMethod", currentSortMethod)
            header:SetAttribute("groupBy", currentGroupBy)
        elseif currentNameList and currentNameList ~= "" then

            header:SetAttribute("nameList", currentNameList)
            header:SetAttribute("sortMethod", "NAMELIST")
        end
        
        DebugPrint("  4-step refresh complete")
    end
    

    self:ResizeInnerContainer()
end



function FlatRaidFrames:RefreshLayout()
    local header = self.header
    if not header then return end
    
    if InCombatLockdown() then
        self.pendingLayoutUpdate = true
        return
    end
    
    local db = GetRaidDB()
    local frameWidth = db and db.frameWidth or 80
    local frameHeight = db and db.frameHeight or 40
    
    DebugPrint("RefreshLayout - resizing children and toggling startingIndex")
    

    for i = 1, 40 do
        local child = header:GetAttribute("child" .. i)
        if child then
            DF:SetPixelPerfectSize(child, frameWidth, frameHeight, db)
            child.isRaidFrame = true
            if DF.RegisterRaidFrame then DF:RegisterRaidFrame(child) end
        end
    end
    



    local currentStartingIndex = header:GetAttribute("startingIndex") or 1
    header:SetAttribute("startingIndex", currentStartingIndex == 1 and 2 or 1)
    header:SetAttribute("startingIndex", 1)
    
    DebugPrint("Layout refreshed - children resized, startingIndex toggled")
end




function FlatRaidFrames:ResizeInnerContainer()
    if not self.innerContainer or not self.header then return end


    
    local db = GetRaidDB()
    if not db then return end
    
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40
    local horizontal = (db.growDirection == "HORIZONTAL")
    local hSpacing = db.raidFlatHorizontalSpacing or 2
    local vSpacing = db.raidFlatVerticalSpacing or 2
    local unitsPerRow = db.raidPlayersPerRow or 5
    

    local visibleCount = 0
    for i = 1, 40 do
        local child = self.header:GetAttribute("child" .. i)
        if child and child:IsShown() then
            visibleCount = visibleCount + 1
        end
    end
    
    if visibleCount == 0 then
        self.innerContainer:SetSize(frameWidth, frameHeight)
        return
    end
    
    local rows = math.ceil(visibleCount / unitsPerRow)
    local cols = math.min(visibleCount, unitsPerRow)
    
    local width, height
    if horizontal then

        width = cols * frameWidth + (cols - 1) * hSpacing
        height = rows * frameHeight + (rows - 1) * vSpacing
    else

        width = rows * frameWidth + (rows - 1) * hSpacing
        height = cols * frameHeight + (cols - 1) * vSpacing
    end
    
    self.innerContainer:SetSize(width, height)
    DF:Debug("FLATRAID", "ResizeInnerContainer: %dx%d (%d visible, %d rows, %d cols)", width, height, visibleCount, rows, cols)
    



    local rdb = GetRaidDB()
    if rdb and not rdb.raidUseGroups then
        self:UpdateContainerSize()
        DF:SyncRaidMoverToContainer()
    else
        DF:Debug("FLATRAID", "ResizeInnerContainer: SKIPPING container resize (grouped mode active)")
    end
end


function FlatRaidFrames:UpdateContainerSize()
    if not DF.raidContainer then return end
    if InCombatLockdown() then return end
    
    local db = GetRaidDB()
    if not db then return end
    
    local horizontal = (db.growDirection == "HORIZONTAL")
    local hSpacing = db.raidFlatHorizontalSpacing or 2
    local vSpacing = db.raidFlatVerticalSpacing or 2
    local frameWidth = db.frameWidth or 80
    local frameHeight = db.frameHeight or 40
    local unitsPerRow = db.raidPlayersPerRow or 5
    local maxColumns = math.ceil(40 / unitsPerRow)
    
    local containerWidth, containerHeight
    if horizontal then
        containerWidth = unitsPerRow * frameWidth + (unitsPerRow - 1) * hSpacing
        containerHeight = maxColumns * frameHeight + (maxColumns - 1) * vSpacing
    else
        containerWidth = maxColumns * frameWidth + (maxColumns - 1) * hSpacing
        containerHeight = unitsPerRow * frameHeight + (unitsPerRow - 1) * vSpacing
    end
    
    local oldW, oldH = DF.raidContainer:GetSize()
    DF.raidContainer:SetSize(containerWidth, containerHeight)
    if DF:DebugActive("FLATRAID") then
        DF:Debug("FLATRAID", "UpdateContainerSize: %dx%d -> %dx%d (raidUseGroups=%s)",
            math.floor(oldW + 0.5), math.floor(oldH + 0.5),
            math.floor(containerWidth + 0.5), math.floor(containerHeight + 0.5),
            tostring(db.raidUseGroups))
    end


end






function FlatRaidFrames:UpdateSorting()
    local header = self.header
    if not header then
        DebugPrint("UpdateSorting: no header")
        return
    end


    local rdb = GetRaidDB()
    if rdb and rdb.raidUseGroups then
        DF:Debug("FLATRAID", "UpdateSorting: BLOCKED (grouped mode active, raidUseGroups=true)")
        return
    end

    if InCombatLockdown() then
        self.pendingNameListUpdate = true
        DF:Debug("FLATRAID", "UpdateSorting: deferred (combat lockdown)")
        return
    end






    if DF:IsFrameSortActive() then
        DF:Debug("FLATRAID", "UpdateSorting: yielding to FrameSort, not sorting here")
        return
    end

    DF:Debug("FLATRAID", "UpdateSorting: starting")

    local db = GetRaidDB()
    if not db then return end



    self:ApplyLayoutSettings(true)
    

    local sortEnabled = db.sortEnabled
    local selfPosition = db.sortSelfPosition or "SORTED"
    local separateMeleeRanged = db.sortSeparateMeleeRanged
    local sortByClass = db.sortByClass
    local sortAlphabetical = db.sortAlphabetical
    
    DebugPrint("UpdateSorting: sortEnabled=", sortEnabled, "selfPosition=", selfPosition)
    DebugPrint("  separateMeleeRanged=", separateMeleeRanged, "sortByClass=", sortByClass, "sortAlphabetical=", sortAlphabetical)






    local hasHidden = DF.GetPinnedHiddenNames and DF:GetPinnedHiddenNames() ~= nil



    if not sortEnabled and not hasHidden then
        DebugPrint("  Sorting DISABLED - using INDEX mode (clearing all attributes)")
        

        header:SetAttribute("nameList", nil)
        header:SetAttribute("groupBy", nil)
        header:SetAttribute("groupingOrder", nil)
        header:SetAttribute("roleFilter", nil)
        header:SetAttribute("strictFiltering", nil)
        header:SetAttribute("groupFilter", BuildGroupFilter())
        header:SetAttribute("sortMethod", "INDEX")
        

        if header:IsShown() then
            header:Hide()
            header:Show()
        end
        

        self:ResizeInnerContainer()
        return
    end
    


    local useGroupBy = selfPosition == "SORTED"
                       and not separateMeleeRanged
                       and not sortByClass
                       and not sortAlphabetical
                       and not hasHidden
    
    DebugPrint("  useGroupBy=", useGroupBy)
    
    if useGroupBy then


        

        local roleOrder = db.sortRoleOrder or {"TANK", "HEALER", "MELEE", "RANGED"}
        local groupingOrder = {}
        
        for _, role in ipairs(roleOrder) do
            if role == "MELEE" or role == "RANGED" then

                if not tContains(groupingOrder, "DAMAGER") then
                    table.insert(groupingOrder, "DAMAGER")
                end
            else
                table.insert(groupingOrder, role)
            end
        end
        
        local orderString = table.concat(groupingOrder, ",")
        DebugPrint("  Using groupBy mode, groupingOrder:", orderString)
        





        header:SetAttribute("groupBy", nil)
        header:SetAttribute("nameList", nil)
        header:SetAttribute("groupingOrder", orderString)
        header:SetAttribute("groupFilter", BuildGroupFilter())
        header:SetAttribute("sortMethod", "NAME")
        header:SetAttribute("groupBy", "ASSIGNEDROLE")
    else

        local nameList = self:BuildSortedNameList()
        DebugPrint("  Using nameList mode:", nameList ~= "" and nameList or "(empty)")






        header:SetAttribute("nameList", nameList)
        header:SetAttribute("sortMethod", "NAMELIST")
        header:SetAttribute("groupBy", nil)
        header:SetAttribute("groupingOrder", nil)
        header:SetAttribute("groupFilter", nil)
    end


    if header:IsShown() then
        header:Hide()
        header:Show()
    end
    


    self:ResizeInnerContainer()







    if not useGroupBy then
        C_Timer.After(0, function()
            if not InCombatLockdown() and FlatRaidFrames.header and FlatRaidFrames.header:IsShown() then

                local nameList = FlatRaidFrames:BuildSortedNameList()
                FlatRaidFrames.header:SetAttribute("nameList", nameList)
            end
        end)
    end

end


function FlatRaidFrames:UpdateNameList()
    self:UpdateSorting()
end






function FlatRaidFrames:RequestSpecResort()
    if self.pendingSpecResortTimer then return end
    self.pendingSpecResortTimer = C_Timer.NewTimer(0.75, function()
        self.pendingSpecResortTimer = nil
        local header = self.header
        if not header then return end
        if InCombatLockdown() then
            self.pendingNameListUpdate = true
            return
        end
        if header:GetAttribute("sortMethod") ~= "NAMELIST" then return end
        if header:GetAttribute("nameList") == self:BuildSortedNameList() then return end
        self:UpdateSorting()
    end)
end








function FlatRaidFrames:RefreshAllChildFrames()
    if not self.header then return end




    if DF._profileSweepPending == GetTime() then return end
    
    for i = 1, 40 do
        local child = self.header:GetAttribute("child" .. i)
        if child and child.unit and child:IsVisible() then

            if DF.FullFrameRefresh then
                DF:FullFrameRefresh(child)
            end
        end
    end
    DebugPrint("Refreshed all child frames")
end

function FlatRaidFrames:SetEnabled(enabled)
    DebugPrint("SetEnabled:", enabled)



    if self._settingEnabled then return end
    self._settingEnabled = true

    if not self.header then
        if enabled then
            self:CreateFrames()
        end

        if not self.header then
            DebugPrint("SetEnabled: no header available")
            self._settingEnabled = nil
            return
        end
    end

    if InCombatLockdown() then
        self.pendingVisibility = enabled
        DebugPrint("Visibility change deferred (combat)")
        self._settingEnabled = nil
        return
    end

    local header = self.header








    self.pendingVisibility = nil



    if DF.raidPositionHandler then
        DF.raidPositionHandler:SetAttribute("flatmodeactive", enabled and 1 or 0)
    end

    if enabled then



        if DF.raidSeparatedHeaders then
            for i = 1, 8 do
                local sepHeader = DF.raidSeparatedHeaders[i]
                if sepHeader then
                    sepHeader:Hide()
                    if DF.SetHeaderChildrenEventsEnabled then
                        DF:SetHeaderChildrenEventsEnabled(sepHeader, false)
                    end
                end
            end
        end




        if DF.raidGroupLabels then
            for i = 1, 8 do
                local label = DF.raidGroupLabels[i]
                if label then
                    label:Hide()
                    if label.shadow then label.shadow:Hide() end
                end
            end
        end




        if header:IsShown() and self.innerContainer and self.innerContainer:IsShown() then
            DF:Debug("FLATRAID", "SetEnabled(true): already visible, refreshing child sizes only")
            local db = GetRaidDB()
            local frameWidth = db and db.frameWidth or 80
            local frameHeight = db and db.frameHeight or 40
            for i = 1, 40 do
                local child = header:GetAttribute("child" .. i)
                if child then
                    DF:SetPixelPerfectSize(child, frameWidth, frameHeight, db)
                    child.isRaidFrame = true
                    if DF.RegisterRaidFrame then DF:RegisterRaidFrame(child) end
                end
            end

            self:ApplyLayoutSettings(true)
            self:ResizeInnerContainer()
            self._settingEnabled = nil
            return
        end

        DF:Debug("FLATRAID", "SetEnabled(true): performing full setup")


        self:ApplyLayoutSettings(true)
        

        local db = GetRaidDB()
        local frameWidth = db and db.frameWidth or 80
        local frameHeight = db and db.frameHeight or 40

        for i = 1, 40 do
            local child = header:GetAttribute("child" .. i)
            if child then
                DF:SetPixelPerfectSize(child, frameWidth, frameHeight, db)
                child.isRaidFrame = true
                if DF.RegisterRaidFrame then DF:RegisterRaidFrame(child) end
            end
        end


        self:UpdateNameList()
        

        if self.innerContainer then
            self.innerContainer:Show()
        end
        header:Show()
        

        self:ResizeInnerContainer()
        
        if DF.SetHeaderChildrenEventsEnabled then
            DF:SetHeaderChildrenEventsEnabled(header, true)
        end
        


        self:RefreshAllChildFrames()
        



        C_Timer.After(0.1, function()
            if self.header and self.header:IsShown() then
                if not InCombatLockdown() then
                    self:ResizeInnerContainer()
                else
                    self.pendingResize = true
                end
            end
        end)
    else
        DF:Debug("FLATRAID", "SetEnabled(false): hiding flat raid frames")
        header:Hide()
        if self.innerContainer then
            self.innerContainer:Hide()
        end
        if DF.SetHeaderChildrenEventsEnabled then
            DF:SetHeaderChildrenEventsEnabled(header, false)
        end







        local db = GetRaidDB()
        if db and db.raidUseGroups and DF.UpdateRaidHeaderVisibility
                and IsInRaid() and not InCombatLockdown() then
            DF:UpdateRaidHeaderVisibility()
        end
    end

    self._settingEnabled = nil
end





function FlatRaidFrames:Initialize()
    if self.initialized then
        DebugPrint("Already initialized")
        return
    end
    

    if not ShouldBeActive() then
        DebugPrint("Not in flat mode, skipping initialization")
        return
    end
    
    DebugPrint("Initializing FlatRaidFrames...")
    
    self:CreateFrames()
    self.initialized = true






    if self.header then
        DebugPrint("Initialization complete")
    else
        DebugPrint("WARNING: initialization finished with NO HEADER - CreateFrames bailed, flat raid will not render")
    end
end

function FlatRaidFrames:Reinitialize()
    DebugPrint("Reinitializing...")
    
    if InCombatLockdown() then
        DebugPrint("In combat, cannot reinitialize")
        self.pendingReinitialize = true
        return
    end
    

    if self.header then
        self.header:Hide()

        self.header = nil
    end
    
    if self.innerContainer then
        self.innerContainer:Hide()
        self.innerContainer = nil
    end
    
    self.initialized = false
    self:Initialize()
    

    if ShouldBeActive() and self.initialized then
        self:SetEnabled(true)
    end
end







local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")






eventFrame:SetScript("OnEvent", function(self, event, arg1, ...)









    if event == "PLAYER_ENTERING_WORLD" then
        if not FlatRaidFrames.header and not InCombatLockdown() and DF.db and DF.raidContainer
            and FlatModeReachable() then
            DebugPrint("PLAYER_ENTERING_WORLD: pre-creating flat raid frames")
            FlatRaidFrames:CreateFrames()



            if DF.RebuildUnitFrameMap then DF:RebuildUnitFrameMap() end
        end
        return
    end




    if event == "ADDON_LOADED" then
        if arg1 == "DandersFrames" then





            if DF.db and ShouldBeActive() and DF.raidContainer then
                DebugPrint("ADDON_LOADED: Initializing FlatRaidFrames")
                FlatRaidFrames:Initialize()
                if FlatRaidFrames.initialized then
                    FlatRaidFrames:SetEnabled(true)
                end
            else
                DebugPrint("ADDON_LOADED: Conditions not met, will initialize later")
                DebugPrint("  db:", DF.db and "yes" or "no")
                DebugPrint("  useNewFlatRaid:", "yes (always)")
                if DF:DebugActive("FLATRAID") then
                    DebugPrint("  ShouldBeActive:", ShouldBeActive() and "yes" or "no")
                end
                DebugPrint("  raidContainer:", DF.raidContainer and "yes" or "no")
            end
        end
        return
    end
    



    if event == "PLAYER_REGEN_ENABLED" then














        local function clearSubUpdates()
            FlatRaidFrames.pendingNameListUpdate = nil
            FlatRaidFrames.pendingLayoutUpdate = nil
            FlatRaidFrames.pendingVisibility = nil
            FlatRaidFrames.pendingResize = nil
        end

        if FlatRaidFrames.pendingInitialize then
            FlatRaidFrames.pendingInitialize = nil
            if ShouldBeActive() then
                FlatRaidFrames:Initialize()
                if FlatRaidFrames.initialized then
                    FlatRaidFrames:SetEnabled(true)
                end
            end
            clearSubUpdates()
            return
        end


        if FlatRaidFrames.pendingReinitialize then
            FlatRaidFrames.pendingReinitialize = nil
            FlatRaidFrames:Reinitialize()
            clearSubUpdates()
            return
        end
        

        if not DF.db or not FlatRaidFrames.initialized then
            return
        end
        if not ShouldBeActive() then return end
        

        if FlatRaidFrames.pendingNameListUpdate then
            FlatRaidFrames.pendingNameListUpdate = false
            C_Timer.After(0, function()
                if FlatRaidFrames.header and FlatRaidFrames.header:IsShown() then
                    FlatRaidFrames:UpdateNameList()
                end
            end)
        end
        
        if FlatRaidFrames.pendingLayoutUpdate then
            FlatRaidFrames:ApplyLayoutSettings()
            FlatRaidFrames.pendingLayoutUpdate = false
        end
        
        if FlatRaidFrames.pendingVisibility ~= nil then
            FlatRaidFrames:SetEnabled(FlatRaidFrames.pendingVisibility)
            FlatRaidFrames.pendingVisibility = nil
        end

        if FlatRaidFrames.pendingResize then
            FlatRaidFrames.pendingResize = false
            if FlatRaidFrames.header and FlatRaidFrames.header:IsShown() then
                FlatRaidFrames:ResizeInnerContainer()
            end
        end
        return
    end
    
end)





DF:RegisterDebugSlash("DFFLATRAID", "Flat raid debug / info / reinit", false, "/dfflatraid")
SlashCmdList["DFFLATRAID"] = function(msg)
    if msg == "debug" then
        DF:Say("Flat raid tracing is in the debug console", "enable the FLATRAID category", "NEUTRAL")

    elseif msg == "info" or msg == "" then


        FlatRaidFrames:DebugPrint()

    elseif msg == "reinit" then
        if InCombatLockdown() then
            DF:Err("Cannot reinitialise flat raid frames in combat")
        else
            FlatRaidFrames:Reinitialize()
            DF:Say("Flat raid frames reinitialised")
        end

    elseif msg == "test" then






        if InCombatLockdown() then
            DF:Err("Cannot initialise flat raid frames in combat")
        else
            FlatRaidFrames:Initialize()
            FlatRaidFrames:SetEnabled(true)
            DF:Say("Flat raid initialised and enabled")
        end

    else
        local o = DF:Out("Flat Raid")
        o:Section("Commands")
        o:Item("(no argument) or info", "full state dump: header, container and settings")
        o:Item("reinit", "reinitialise frames")
        o:Item("test", "initialise and enable")
        o:Line("Ongoing tracing is in the debug console — enable the FLATRAID category.", "NEUTRAL")
        o:Hints("/df debug flatraid info", "/df console")
    end
end


function FlatRaidFrames:DebugPrint()
    local o = DF:Out("Flat Raid")
    local active = ShouldBeActive()

    o:Section("Module state")
    o:Field("initialized", self.initialized, self.initialized and "GOOD" or "BAD")


    o:Field("should be active", active, "NEUTRAL")

    local pending = self.pendingNameListUpdate or self.pendingLayoutUpdate
        or self.pendingVisibility ~= nil
    o:Section("Pending updates", pending and "waiting on combat end" or "none")
    if pending then
        o:Field("nameList", self.pendingNameListUpdate, self.pendingNameListUpdate and "WARN" or "NEUTRAL")
        o:Field("layout", self.pendingLayoutUpdate, self.pendingLayoutUpdate and "WARN" or "NEUTRAL")
        o:Field("visibility", self.pendingVisibility ~= nil and tostring(self.pendingVisibility) or "none",
            self.pendingVisibility ~= nil and "WARN" or "NEUTRAL")
    end

    if not self.header then
        o:Section("Header")
        o:Line("missing", "BAD")
    else
        local childCount, shownCount = 0, 0
        for i = 1, 40 do
            local child = self.header:GetAttribute("child" .. i)
            if child then
                childCount = childCount + 1
                if child:IsShown() then shownCount = shownCount + 1 end
            end
        end
        o:Section("Header", self.header:IsShown() and "shown" or "hidden")
        o:Field("nameList", self.header:GetAttribute("nameList") or "(none)", "NEUTRAL")
        o:Field("sortMethod", self.header:GetAttribute("sortMethod") or "(none)", "NEUTRAL")
        o:Field("groupFilter", self.header:GetAttribute("groupFilter") or "(none)", "NEUTRAL")
        o:Field("point", self.header:GetAttribute("point") or "(none)", "NEUTRAL")
        o:Field("unitsPerColumn", self.header:GetAttribute("unitsPerColumn") or "(none)", "NEUTRAL")
        o:Field("maxColumns", self.header:GetAttribute("maxColumns") or "(none)", "NEUTRAL")


        o:Field("children", childCount .. " total, " .. shownCount .. " shown",
            childCount == 0 and "NEUTRAL" or (shownCount > 0 and "GOOD" or "BAD"))
    end

    local db = GetRaidDB()
    if not db then
        o:Section("Settings")
        o:Line("raid DB missing", "BAD")
    else
        o:Section("Settings")
        o:Field("raidUseGroups", db.raidUseGroups, "NEUTRAL")
        o:Field("growDirection", db.growDirection or "(none)", "NEUTRAL")
        o:Field("raidPlayersPerRow", db.raidPlayersPerRow or "(none)", "NEUTRAL")
        o:Field("raidFlatFrameAnchor", db.raidFlatFrameAnchor or "(none)", "NEUTRAL")
        o:Field("sortSelfPosition", db.sortSelfPosition or "(none)", "NEUTRAL")
    end




    if DF.DumpFlatLayoutState then DF:DumpFlatLayoutState(o) end

    o:Siblings("flatraid")
end
