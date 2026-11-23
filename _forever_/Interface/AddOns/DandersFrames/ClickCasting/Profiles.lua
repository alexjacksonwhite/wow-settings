local addonName, DF = ...


local CC = DF.ClickCast







local L = DF.L
local format = string.format


local DB_VERSION = CC.DB_VERSION
local PROFILE_TEMPLATE = CC.PROFILE_TEMPLATE


local function GetDefaultProfileName() return CC.GetDefaultProfileName and CC.GetDefaultProfileName() or "Default" end






local function GetCombatCondition(binding)

    if binding.combat then
        if binding.combat == "incombat" then
            return "combat"
        elseif binding.combat == "outofcombat" then
            return "nocombat"
        else
            return nil
        end
    end

    return binding.loadCombat
end







local function BuildModifierPrefix(modifiers)
    if not modifiers or modifiers == "" then
        return ""
    end
    

    local hasShift = modifiers:lower():find("shift") ~= nil
    local hasCtrl = modifiers:lower():find("ctrl") ~= nil
    local hasAlt = modifiers:lower():find("alt") ~= nil
    local hasMeta = modifiers:lower():find("meta") ~= nil
    
    local result = ""
    if hasAlt then result = result .. "alt-" end
    if hasCtrl then result = result .. "ctrl-" end
    if hasShift then result = result .. "shift-" end
    if hasMeta then result = result .. "meta-" end
    
    return result
end











local BUTTON_NUMBERS = {
    LeftButton = 1,
    RightButton = 2,
    MiddleButton = 3,
}


local function GetButtonNumber(button)
    if not button then return 1 end

    local num = BUTTON_NUMBERS[button]
    if not num then
        num = button:match("Button(%d+)")
        if num then
            num = tonumber(num)
        else






            return nil
        end
    end
    return num
end


CC.GetCombatCondition = GetCombatCondition
CC.BuildModifierPrefix = BuildModifierPrefix
CC.GetButtonNumber = GetButtonNumber






local function GetPlayerClass()
    local _, class = UnitClass("player")
    return class
end
CC.GetPlayerClass = GetPlayerClass








local function GetCurrentSpec()
    return C_SpecializationInfo.GetSpecialization()
end


local function GetCurrentLoadoutConfigID()

    if C_ClassTalents and C_ClassTalents.GetLastSelectedSavedConfigID then
        local specIndex = C_SpecializationInfo.GetSpecialization()
        if specIndex then
            local specID = C_SpecializationInfo.GetSpecializationInfo(specIndex)
            if specID then
                local savedConfigID = C_ClassTalents.GetLastSelectedSavedConfigID(specID)
                if savedConfigID and savedConfigID > 0 then
                    return savedConfigID
                end
            end
        end
    end
    

    if C_ClassTalents and C_ClassTalents.GetActiveConfigID then
        local activeID = C_ClassTalents.GetActiveConfigID() or 0
        return activeID
    end
    return 0
end


local function GetLoadoutName(configID)
    if not configID or configID <= 0 then
        return nil
    end
    

    if C_ClassTalents and C_ClassTalents.GetConfigIDsBySpecID then
        local specIndex = C_SpecializationInfo.GetSpecialization()
        if specIndex then
            local specID = C_SpecializationInfo.GetSpecializationInfo(specIndex)
            if specID then
                local configIDs = C_ClassTalents.GetConfigIDsBySpecID(specID)
                if configIDs then
                    for _, cid in ipairs(configIDs) do
                        if cid == configID then
                            local info = C_Traits and C_Traits.GetConfigInfo and C_Traits.GetConfigInfo(configID)
                            if info and info.name and info.name ~= "" then
                                return info.name
                            end
                        end
                    end
                end
            end
        end
    end
    

    if C_Traits and C_Traits.GetConfigInfo then
        local configInfo = C_Traits.GetConfigInfo(configID)
        if configInfo and configInfo.name and configInfo.name ~= "" then
            return configInfo.name
        end
    end
    

    return "Loadout " .. (configID % 10000)
end


CC.GetCurrentSpec = GetCurrentSpec
CC.GetCurrentLoadoutConfigID = GetCurrentLoadoutConfigID
CC.GetLoadoutName = GetLoadoutName


local function GetSpecName(specIndex)
    if not specIndex then return "Unknown" end
    local _, name = C_SpecializationInfo.GetSpecializationInfo(specIndex)
    return name or "Unknown"
end


function CC:CreateEmptyProfile()
    return CopyTable(PROFILE_TEMPLATE)
end


function CC:CopyProfile(sourceProfile)
    if not sourceProfile then
        return self:CreateEmptyProfile()
    end
    return CopyTable(sourceProfile)
end


function CC:GetClassData()
    local class = GetPlayerClass()
    if not self.db.classes then
        self.db.classes = {}
    end
    if not self.db.classes[class] then
        self.db.classes[class] = {
            profiles = {},
            loadoutAssignments = {},
            activeProfile = GetDefaultProfileName(),
        }
    end
    return self.db.classes[class]
end


function CC:GetProfileList()
    local classData = self:GetClassData()
    local names = {}
    for name, _ in pairs(classData.profiles) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end










function CC:MigratePrioritiesLazy(profile)
    if type(profile) ~= "table" or profile._priorityHigherWinsV1 then return end
    if type(profile.bindings) == "table" then
        for _, binding in ipairs(profile.bindings) do
            if type(binding) == "table" and type(binding.priority) == "number" then
                local p = math.floor(binding.priority + 0.5)
                if p < 1 then p = 1 elseif p > 10 then p = 10 end
                binding.priority = 11 - p
            end
        end
    end
    profile._priorityHigherWinsV1 = true
end


function CC:GetActiveProfile()
    local classData = self:GetClassData()
    local defaultName = GetDefaultProfileName()
    local profileName = classData.activeProfile or defaultName


    if not classData.profiles[profileName] then
        classData.profiles[profileName] = self:CreateEmptyProfile()
    end

    self:MigratePrioritiesLazy(classData.profiles[profileName])
    return classData.profiles[profileName], profileName
end


function CC:GetActiveProfileName()
    local classData = self:GetClassData()
    return classData.activeProfile or GetDefaultProfileName()
end


function CC:SetActiveProfile(profileName)
    if InCombatLockdown() then

        self:Defer("profileSwitch", profileName)
        DF:Say(format(L["Profile switch to '%s' queued (in combat)"], profileName))
        return false
    end
    
    local classData = self:GetClassData()
    

    if not classData.profiles[profileName] then
        DF:Err(format(L["Profile '%s' does not exist."], profileName))
        return false
    end
    
    local oldProfile = classData.activeProfile
    classData.activeProfile = profileName


    self.profile = classData.profiles[profileName]


    self:MigratePrioritiesLazy(self.profile)
    

    self.db.bindings = self.profile.bindings
    self.db.customMacros = self.profile.customMacros
    self.db.options = self.profile.options
    local wasEnabled = self.db.enabled
    self.db.enabled = self.profile.options.enabled





    if not wasEnabled and self.db.enabled then
        self:CheckForConflictingAddons()
        if self.hasConflictingAddons and self.conflictingAddons then
            C_Timer.After(0.1, function()
                if CC.db.enabled and CC.hasConflictingAddons then


                    if CC.db.ignoreConflictWarning then return end



                    if not CC.ShowClickCastConflictPopup then
                        if not (DF.EnsureOptionsLoaded and DF:EnsureOptionsLoaded()) then return end
                    end
                    CC:ShowClickCastConflictPopup(CC.conflictingAddons, CC.enableCb)
                end
            end)
        end
    end

    if oldProfile ~= profileName then
        DF:Say(format(L["Switched to profile: %s"], profileName))
    end

    return true
end
















function CC:ResetActiveProfile()
    if InCombatLockdown() then
        DF:Err(L["Cannot use this action in combat."])
        return false
    end
    if not self.db then return false end
    local profile, profileName = self:GetActiveProfile()
    if type(profile) ~= "table" then return false end
    local enabled = type(profile.options) == "table" and profile.options.enabled

    local fresh = self:CreateEmptyProfile()
    for k in pairs(profile) do profile[k] = nil end
    for k, v in pairs(fresh) do profile[k] = v end
    profile.options.enabled = enabled and true or false

    self.profile = profile
    self.db.bindings = profile.bindings
    self.db.customMacros = profile.customMacros
    self.db.options = profile.options
    self.db.enabled = profile.options.enabled

    self:ApplyBindings()
    if self.RefreshUIIfLoaded then self:RefreshUIIfLoaded() end
    DF:Say(format(L["%s reset to defaults in profile %s."], L["Click-Casting"], profileName))
    return true
end


function CC:CreateProfile(profileName, copyFrom)
    local classData = self:GetClassData()
    
    if classData.profiles[profileName] then
        DF:Err(format(L["Profile '%s' already exists."], profileName))
        return false
    end
    
    if copyFrom and classData.profiles[copyFrom] then
        classData.profiles[profileName] = self:CopyProfile(classData.profiles[copyFrom])
    else
        classData.profiles[profileName] = self:CreateEmptyProfile()
    end
    
    DF:Say(format(L["Created profile: %s"], profileName))
    return true
end


function CC:DeleteProfile(profileName)
    local classData = self:GetClassData()
    local defaultName = GetDefaultProfileName()
    

    if profileName == defaultName or profileName == "Default" then
        DF:Err(L["Cannot delete the default profile"])
        return false
    end
    
    if not classData.profiles[profileName] then
        DF:Err(format(L["Profile '%s' does not exist."], profileName))
        return false
    end
    

    if classData.activeProfile == profileName then
        self:SetActiveProfile(defaultName)
        self:ApplyBindings()
    end
    

    for specIndex, loadouts in pairs(classData.loadoutAssignments) do
        for loadoutID, assignedProfile in pairs(loadouts) do
            if assignedProfile == profileName then
                loadouts[loadoutID] = nil
            end
        end
    end
    
    classData.profiles[profileName] = nil
    DF:Say(format(L["Deleted profile: %s"], profileName))
    return true
end


function CC:RenameProfile(oldName, newName)
    local classData = self:GetClassData()
    local defaultName = GetDefaultProfileName()
    

    if oldName == defaultName or oldName == "Default" then
        DF:Err(L["Cannot rename the default profile"])
        return false
    end
    
    if not classData.profiles[oldName] then
        DF:Err(format(L["Profile '%s' does not exist."], oldName))
        return false
    end
    
    if classData.profiles[newName] then
        DF:Err(format(L["Profile '%s' already exists."], newName))
        return false
    end
    

    classData.profiles[newName] = classData.profiles[oldName]
    classData.profiles[oldName] = nil
    

    if classData.activeProfile == oldName then
        classData.activeProfile = newName
    end
    

    for specIndex, loadouts in pairs(classData.loadoutAssignments) do
        for loadoutID, assignedProfile in pairs(loadouts) do
            if assignedProfile == oldName then
                loadouts[loadoutID] = newName
            end
        end
    end
    
    DF:Say(format(L["Renamed profile: %s → %s"], oldName, newName))
    return true
end


function CC:AssignProfileToLoadout(specIndex, loadoutConfigID, profileName)
    local classData = self:GetClassData()
    
    if not classData.loadoutAssignments[specIndex] then
        classData.loadoutAssignments[specIndex] = {}
    end
    
    if profileName then
        classData.loadoutAssignments[specIndex][loadoutConfigID] = profileName
    else
        classData.loadoutAssignments[specIndex][loadoutConfigID] = nil
    end
end


function CC:GetProfileForLoadout(specIndex, loadoutConfigID, noFallback)
    local classData = self:GetClassData()
    
    if classData.loadoutAssignments[specIndex] then

        if classData.loadoutAssignments[specIndex][loadoutConfigID] then
            return classData.loadoutAssignments[specIndex][loadoutConfigID], true
        end

        if not noFallback and classData.loadoutAssignments[specIndex][0] then
            return classData.loadoutAssignments[specIndex][0], false
        end
    end
    
    return nil, false
end


function CC:CheckLoadoutProfileSwitch()
    if InCombatLockdown() then




        self:Defer("loadoutCheck")
        return
    end









    if not C_SpecializationInfo.GetSpecialization() then
        self.loadoutCheckUnresolved = true
        DF:Debug("CLICK", "CheckLoadoutProfileSwitch: spec data not ready — deferred to resolve watchers")
        return
    end
    self.loadoutCheckUnresolved = nil

    local specIndex = GetCurrentSpec()
    local loadoutID = GetCurrentLoadoutConfigID()
    local assignedProfile, isSpecific = self:GetProfileForLoadout(specIndex, loadoutID)
    local currentProfile = self:GetActiveProfileName()
    local loadoutName = GetLoadoutName(loadoutID) or "Default"
    

    
    if assignedProfile and assignedProfile ~= currentProfile then

        if self:SetActiveProfile(assignedProfile) then
            self:ApplyBindings()
            self:RefreshUIIfLoaded()
            local source = isSpecific and "loadout: " .. loadoutName or "spec default"
            DF:Say(format(L["Switched to profile: %s (%s)"], assignedProfile, source))
        end
    elseif not assignedProfile and loadoutID > 0 then


        local autoCreate = self.db and self.db.global and self.db.global.autoCreateProfiles
        if autoCreate == nil then autoCreate = true end
        
        if not autoCreate then

            return
        end
        

        local specName = GetSpecName(specIndex)
        local newProfileName = loadoutName and (specName .. " - " .. loadoutName) or specName
        

        local classData = self:GetClassData()
        local baseName = newProfileName
        local counter = 1
        while classData.profiles[newProfileName] do
            counter = counter + 1
            newProfileName = baseName .. " " .. counter
        end
        

        if self:CreateProfile(newProfileName, currentProfile) then

            self:AssignProfileToLoadout(specIndex, loadoutID, newProfileName)

            if self:SetActiveProfile(newProfileName) then
                self:ApplyBindings()
                self:RefreshUIIfLoaded()
            end
            

            self:ShowProfileCreatedNotification(newProfileName)
        end
    end
end


function CC:ShowProfileCreatedNotification(profileName)



    DF:Say(format(L["Auto-created profile: %s"], "|cffffffff" .. profileName .. "|r"))
    DF:Say("|cff888888" .. L["Your bindings were copied to this new profile. You can customize it in the Profiles tab."] .. "|r")
end


function CC:GetSpecLoadouts(specIndex)
    local loadouts = {}
    
    if C_ClassTalents and C_ClassTalents.GetConfigIDsBySpecID then
        local specID = C_SpecializationInfo.GetSpecializationInfo(specIndex)
        if specID then
            local configIDs = C_ClassTalents.GetConfigIDsBySpecID(specID)
            if configIDs then
                for _, configID in ipairs(configIDs) do

                    local configInfo = C_Traits and C_Traits.GetConfigInfo and C_Traits.GetConfigInfo(configID)
                    local loadoutName = "Loadout " .. configID
                    if configInfo then
                        loadoutName = configInfo.name or loadoutName
                    end
                    table.insert(loadouts, {
                        configID = configID,
                        name = loadoutName,
                    })
                end
            end
        end
    end
    
    return loadouts
end


function CC:GetNumSpecs()
    return GetNumSpecializations and GetNumSpecializations() or 4
end







local function SerializeTable(tbl)
    if not tbl then
        return nil, "No data to serialize"
    end
    
    local LibSerialize = LibStub and LibStub("LibSerialize", true)
    local LibDeflate = LibStub and LibStub("LibDeflate", true)
    
    if not LibSerialize or not LibDeflate then
        return nil, "Missing required libraries"
    end
    
    local serialized = LibSerialize:Serialize(tbl)
    local compressed = LibDeflate:CompressDeflate(serialized)
    local encoded = LibDeflate:EncodeForPrint(compressed)
    
    return encoded
end


function CC:DeserializeString(encoded)
    if not encoded or encoded == "" then
        return nil
    end
    
    local LibSerialize = LibStub and LibStub("LibSerialize", true)
    local LibDeflate = LibStub and LibStub("LibDeflate", true)
    
    if not LibSerialize or not LibDeflate then
        return nil
    end
    
    local compressed = LibDeflate:DecodeForPrint(encoded)
    if not compressed then
        return nil
    end
    
    local serialized = LibDeflate:DecompressDeflate(compressed)
    if not serialized then
        return nil
    end
    
    local success, result = LibSerialize:Deserialize(serialized)
    if success and result then
        return result
    end
    
    return nil
end


function CC:DeserializeStringLegacy(encoded)
    if not encoded or encoded == "" then
        return nil
    end
    

    local AceSerializer = LibStub and LibStub("AceSerializer-3.0", true)
    local LibDeflate = LibStub and LibStub("LibDeflate", true)
    
    if AceSerializer and LibDeflate then
        local decoded = LibDeflate:DecodeForPrint(encoded)
        if decoded then
            local decompressed = LibDeflate:DecompressDeflate(decoded)
            if decompressed then
                local success, result = AceSerializer:Deserialize(decompressed)
                if success and result then
                    return result
                end
            end
        end
    end
    

    local isHex = #encoded % 2 == 0 and not string.find(encoded, "[^0-9A-Fa-f]")
    
    local luaStr
    if isHex then
        local parts = {}
        for i = 1, #encoded, 2 do
            local hex = string.sub(encoded, i, i + 1)
            local num = tonumber(hex, 16)
            if num then
                parts[#parts + 1] = string.char(num)
            else
                return nil
            end
        end
        if #parts > 0 then
            luaStr = table.concat(parts)
        end
    else
        luaStr = encoded
    end
    
    if not luaStr then
        return nil
    end
    
    local func = loadstring("return " .. luaStr)
    if not func then
        return nil
    end
    
    if setfenv then
        pcall(setfenv, func, {})
    end
    
    local success, result = pcall(func)
    if success and type(result) == "table" then
        return result
    end
    
    return nil
end


function CC:ExportProfile()
    local profile, profileName = self:GetActiveProfile()
    
    if not profile then
        DF:Err(L["No profile to export"])
        return nil
    end
    
    local exportData = {
        version = DB_VERSION,
        profileName = profileName,
        profile = CopyTable(profile),
        exportedAt = date("%Y-%m-%d %H:%M"),
        class = GetPlayerClass(),

        sourceFlavor = DF.CLIENT_FLAVOR,
    }
    
    local encoded, err = SerializeTable(exportData)
    if not encoded or encoded == "" then
        DF:Err(format(L["Export failed: %s"], err or L["unknown error"]))
        return nil
    end
    
    return "!DFC1!" .. encoded
end




function CC:GetSpellValidityStatus(spellName)
    if not spellName or spellName == "" then return "invalid" end
    

    local spellInfo = C_Spell.GetSpellInfo(spellName)
    if not spellInfo then return "invalid" end
    
    local spellId = spellInfo.spellID
    if not spellId then return "invalid" end
    
    local bookType = Enum.SpellBookSpellBank.Player
    


    if C_SpellBook and C_SpellBook.IsSpellInSpellBook then
        if C_SpellBook.IsSpellInSpellBook(spellId, bookType, true) then
            return "valid_spec"
        end
    end
    

    local usable = IsUsableSpell and IsUsableSpell(spellName)
    if usable then
        return "valid_spec"
    end
    





















    if C_SpellBook and C_SpellBook.GetSpellBookItemInfo
        and C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetSpellBookSkillLineInfo then
        for lineIndex = 1, (C_SpellBook.GetNumSpellBookSkillLines() or 0) do

            local line = C_SpellBook.GetSpellBookSkillLineInfo(lineIndex)
            if line and not line.offSpecID then
                local offset = line.itemIndexOffset or 0
                for slot = offset + 1, offset + (line.numSpellBookItems or 0) do
                    local info = C_SpellBook.GetSpellBookItemInfo(slot, Enum.SpellBookSpellBank.Player)
                    if info and info.name == spellName then
                        return "valid_spec"
                    end
                end
            end
        end
    end


    if C_SpellBook and C_SpellBook.GetSpellBookItemInfo and C_SpellBook.HasPetSpells then
        local numPetSpells = C_SpellBook.HasPetSpells()
        for slot = 1, (numPetSpells or 0) do
            local info = C_SpellBook.GetSpellBookItemInfo(slot, Enum.SpellBookSpellBank.Pet)
            if info and info.name == spellName then
                return "valid_spec"
            end
        end
    end
    



    if C_ClassTalents then



        local currentSpec = C_SpecializationInfo.GetSpecialization()
        local numSpecs = GetNumSpecializations and GetNumSpecializations() or 4
        
        for specIndex = 1, numSpecs do
            local specID = C_SpecializationInfo.GetSpecializationInfo(specIndex)
            if specID then

                local configID = C_ClassTalents.GetActiveConfigID()
                if configID then
                    local configInfo = C_Traits.GetConfigInfo(configID)
                    if configInfo then
                        for _, treeID in ipairs(configInfo.treeIDs or {}) do
                            local nodes = C_Traits.GetTreeNodes(treeID)
                            if nodes then
                                for _, nodeID in ipairs(nodes) do
                                    local nodeInfo = C_Traits.GetNodeInfo(configID, nodeID)
                                    if nodeInfo and nodeInfo.entryIDs then
                                        for _, entryID in ipairs(nodeInfo.entryIDs) do
                                            local entryInfo = C_Traits.GetEntryInfo(configID, entryID)
                                            if entryInfo and entryInfo.definitionID then
                                                local defInfo = C_Traits.GetDefinitionInfo(entryInfo.definitionID)
                                                if defInfo and defInfo.spellID == spellId then
                                                    if specIndex == currentSpec then
                                                        return "valid_spec"
                                                    else
                                                        return "valid_class"
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    return "invalid"
end


