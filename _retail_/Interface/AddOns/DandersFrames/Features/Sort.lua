local addonName, DF = ...







local ipairs, wipe = ipairs, wipe
local sort = table.sort
local tinsert = table.insert
local UnitExists = UnitExists
local UnitGUID = UnitGUID
local UnitGroupRolesAssigned = UnitGroupRolesAssigned
local UnitClass = UnitClass
local issecretvalue = issecretvalue or function() return false end





local issecretvalue = issecretvalue or function() return false end
local function canaccessvalue(v)
    return v ~= nil and not issecretvalue(v)
end




DF.Sort = {}
local Sort = DF.Sort





local MELEE_SPECS = DF.MELEE_SPECS


Sort.UnitCache = {}















function Sort:GetUnitRole(unit, db)
    if not unit or not UnitExists(unit) then return "DAMAGER" end
    





    local guid = UnitGUID(unit)
    local cacheKey = canaccessvalue(guid) and guid or nil
    if cacheKey and self.UnitCache[cacheKey] then
        return self.UnitCache[cacheKey].role
    end
    

    local role = UnitGroupRolesAssigned(unit)
    

    if role == "DAMAGER" or role == "NONE" then
        db = db or DF:GetDB()
        if db.sortSeparateMeleeRanged then
            local specID = nil
            



            if DF.UnitIsUnit(unit, "player") and not DF.IS_FOREVER then
                specID = C_SpecializationInfo.GetSpecializationInfo(C_SpecializationInfo.GetSpecialization() or 1)
            else






                local _, class = UnitClass(unit)
                if class then
                    role = DF.MELEE_CLASSES[class] and "MELEE" or "RANGED"
                else
                    role = "DAMAGER"
                end
            end
            

            if specID then
                if MELEE_SPECS[specID] then
                    role = "MELEE"
                else
                    role = "RANGED"
                end
            end
        else
            role = "DAMAGER"
        end
    end
    

    if cacheKey then
        self.UnitCache[cacheKey] = self.UnitCache[cacheKey] or {}
        self.UnitCache[cacheKey].role = role
    end
    
    return role
end


function Sort:GetRolePriority(role, db)
    local roleOrder = db.sortRoleOrder or { "TANK", "HEALER", "MELEE", "RANGED" }
    
    for i, r in ipairs(roleOrder) do
        if r == role then
            return i
        end

        if role == "DAMAGER" and (r == "MELEE" or r == "RANGED") then
            return i
        end
    end
    
    return 100
end






function Sort:GetClassPriority(class, db)
    if not class then return 100 end
    
    local classOrder = db.sortClassOrder
    if not classOrder then return 100 end
    
    for i, c in ipairs(classOrder) do
        if c == class then
            return i
        end
    end
    
    return 100
end


function Sort:CompareUnits(unitA, unitB, db)
    local roleA = self:GetUnitRole(unitA, db)
    local roleB = self:GetUnitRole(unitB, db)
    
    local prioA = self:GetRolePriority(roleA, db)
    local prioB = self:GetRolePriority(roleB, db)
    

    if prioA ~= prioB then
        return prioA < prioB
    end
    

    if db.sortByClass then
        local _, classA = UnitClass(unitA)
        local _, classB = UnitClass(unitB)
        
        local classPrioA = self:GetClassPriority(classA, db)
        local classPrioB = self:GetClassPriority(classB, db)
        
        if classPrioA ~= classPrioB then
            return classPrioA < classPrioB
        end
    end
    





    local nameA = UnitName(unitA)
    local nameB = UnitName(unitB)
    if nameA == nil or issecretvalue(nameA) then nameA = unitA end
    if nameB == nil or issecretvalue(nameB) then nameB = unitB end



    local alpha = db.sortAlphabetical
    if alpha and alpha ~= false then
        if alpha == "ZA" then
            return nameA > nameB
        else
            return nameA < nameB
        end
    end




    if nameA ~= nameB then return nameA < nameB end
    return false
end


function Sort:CompareTestData(dataA, dataB, db)

    local roleA = dataA.role or "DAMAGER"
    local roleB = dataB.role or "DAMAGER"
    

    local function MapTestRole(data)
        local role = data.role or "DAMAGER"
        if role == "TANK" or role == "HEALER" then return role end
        

        if db.sortSeparateMeleeRanged then

            local specID = data.specID

            if specID and specID > 0 and not DF.IS_FOREVER then
                return MELEE_SPECS[specID] and "MELEE" or "RANGED"
            end
            


            local class = data.class
            if class then
                return DF.MELEE_CLASSES[class] and "MELEE" or "RANGED"
            end
        end
        
        return "DAMAGER"
    end
    
    roleA = MapTestRole(dataA)
    roleB = MapTestRole(dataB)
    
    local prioA = self:GetRolePriority(roleA, db)
    local prioB = self:GetRolePriority(roleB, db)
    

    if prioA ~= prioB then
        return prioA < prioB
    end
    

    if db.sortByClass then
        local classA = dataA.class
        local classB = dataB.class
        
        local classPrioA = self:GetClassPriority(classA, db)
        local classPrioB = self:GetClassPriority(classB, db)
        
        if classPrioA ~= classPrioB then
            return classPrioA < classPrioB
        end
    end
    


    local alpha = db.sortAlphabetical
    if alpha and alpha ~= false then
        local nameA = dataA.name or ""
        local nameB = dataB.name or ""
        if alpha == "ZA" then
            return nameA > nameB
        else
            return nameA < nameB
        end
    end



    local tieA = dataA.name or ""
    local tieB = dataB.name or ""
    if tieA ~= tieB then return tieA < tieB end
    return false
end




function Sort:SortFrameList(frameList, db, isTestMode)
    if not db.sortEnabled then return frameList end
    
    local playerEntry = nil
    local otherEntries = {}
    

    for _, entry in ipairs(frameList) do
        if entry.isPlayer then
            playerEntry = entry
        else
            tinsert(otherEntries, entry)
        end
    end
    

    if isTestMode then

        sort(otherEntries, function(a, b)
            local dataA = a.testData or {}
            local dataB = b.testData or {}
            return self:CompareTestData(dataA, dataB, db)
        end)
    else

        sort(otherEntries, function(a, b)
            return self:CompareUnits(a.unit, b.unit, db)
        end)
    end
    

    local sortedList = {}
    local selfPos = db.sortSelfPosition or "SORTED"
    

    local numericPos = tonumber(selfPos)
    
    if numericPos and playerEntry then

        local inserted = false
        for i, entry in ipairs(otherEntries) do

            if i == numericPos and not inserted then
                tinsert(sortedList, playerEntry)
                inserted = true
            end
            tinsert(sortedList, entry)
        end

        if not inserted then
            tinsert(sortedList, playerEntry)
        end
    elseif selfPos == "FIRST" and playerEntry then
        tinsert(sortedList, playerEntry)
        for _, entry in ipairs(otherEntries) do
            tinsert(sortedList, entry)
        end
    elseif selfPos == "LAST" and playerEntry then
        for _, entry in ipairs(otherEntries) do
            tinsert(sortedList, entry)
        end
        tinsert(sortedList, playerEntry)
    else

        if playerEntry then
            local inserted = false
            
            for i, entry in ipairs(otherEntries) do
                local playerFirst
                if isTestMode then
                    local playerData = playerEntry.testData or {}
                    local entryData = entry.testData or {}
                    playerFirst = self:CompareTestData(playerData, entryData, db)
                else
                    playerFirst = self:CompareUnits("player", entry.unit, db)
                end
                
                if playerFirst and not inserted then
                    tinsert(sortedList, playerEntry)
                    inserted = true
                end
                tinsert(sortedList, entry)
            end
            
            if not inserted then
                tinsert(sortedList, playerEntry)
            end
        else

            return otherEntries
        end
    end
    
    return sortedList
end





function Sort:ClearCache()
    wipe(self.UnitCache)
end

function Sort:TriggerResort()
    self:ClearCache()



end











DF:RegisterDebugSlash("DFSORT", "Frame sorting diagnostics", false, "/dfsort")
SlashCmdList["DFSORT"] = function(msg)
    if msg == "refresh" or msg == "resort" then
        Sort:TriggerResort()
        DF:Say("Re-sorted frames.")
    elseif msg == "clear" then
        Sort:ClearCache()
        DF:Say("Cleared sort cache.")





    elseif msg == "debug" or msg == "" then









        local o = DF:Out("Sort")
        local db = DF:GetDB()
        o:Field("sortEnabled", tostring(db.sortEnabled))
        o:Field("sortSelfPosition", tostring(db.sortSelfPosition))
        o:Field("sortByClass", tostring(db.sortByClass))
        o:Field("sortAlphabetical", tostring(db.sortAlphabetical))
        o:Field("sortSeparateMeleeRanged", tostring(db.sortSeparateMeleeRanged))
        o:Field("sortRoleOrder", table.concat(db.sortRoleOrder or {}, ", "))
        if db.sortByClass then
            o:Field("sortClassOrder", table.concat(db.sortClassOrder or {}, ", "))
        end


        o:Section("Unit Info")
        local function unitRow(unit)
            local _, unitClass = UnitClass(unit)
            o:Field(unit, string.format("%s - %s - %s",
                tostring(Sort:GetUnitRole(unit)), tostring(unitClass), tostring(UnitName(unit))))
        end
        unitRow("player")
        for i = 1, 4 do
            local unit = "party" .. i
            if UnitExists(unit) then
                unitRow(unit)
            end
        end
        o:Siblings("sort")
    else
        local o = DF:Out("Sort")
        o:Section("Commands")
        o:Item("(no argument)", "sort config, roles and classes")
        o:Item("refresh", "re-sort frames")
        o:Item("clear", "clear the role cache")
    end
end
