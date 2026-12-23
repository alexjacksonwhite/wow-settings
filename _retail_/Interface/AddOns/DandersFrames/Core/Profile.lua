local addonName, DF = ...

local format = string.format



















function DF:DeepCopy(src, seen)
    if type(src) ~= "table" then return src end

    local mt = getmetatable(src)
    if mt then
        if mt.__isDBProxy then src = DF._realProfile end
        if mt.__realTable then src = mt.__realTable end
    end
    seen = seen or {}
    if seen[src] then return seen[src] end
    local dest = {}
    seen[src] = dest
    for k, v in pairs(src) do
        dest[k] = DF:DeepCopy(v, seen)
    end
    return dest
end





















local RAIL_OLD_DEFAULT_W, RAIL_NEW_DEFAULT_W, RAIL_MIN_W, RAIL_MIN_H = 640, 700, 580, 440
function DF:GetWindowState()
    if not DandersFramesDB_v2 then DandersFramesDB_v2 = {} end
    local ws = DandersFramesDB_v2.windowState
    if not ws then
        ws = {}
        DandersFramesDB_v2.windowState = ws
    end
    if not ws._railWidth700 then
        if ws.width == RAIL_OLD_DEFAULT_W then ws.width = RAIL_NEW_DEFAULT_W end
        ws._railWidth700 = true
    end
    if type(ws.width) == "number" and ws.width < RAIL_MIN_W then ws.width = RAIL_MIN_W end
    if type(ws.height) == "number" and ws.height < RAIL_MIN_H then ws.height = RAIL_MIN_H end
    return ws
end































DF.ProfileRootTables = DF.ProfileRootTables or {}
DF.ProfileRootTableOrder = DF.ProfileRootTableOrder or {}


local RESERVED_ROOT_KEYS = {
    party = true, raid = true, raidAutoProfiles = true, linkedSections = true,
    classColors = true, powerColors = true, roleColors = true, dispelColors = true,
    auraBlacklist = true, filterPresetOverrides = true, filterMutedSpellIDs = true,
    customAuraFilters = true, auraDesignerPresets = true, textDesignerPresets = true,
    partyEnabled = true, raidEnabled = true, settingsFont = true, settingsFontOutline = true,
    fontSlug = true, version = true, profileName = true, sourceFlavor = true, categories = true,
}

local function RootTableError(fmt, ...)
    if DF.DebugError then DF:DebugError("PROFILE", fmt, ...) end
end


function DF:ApplyProfileRootTable(profile, key)
    local spec = DF.ProfileRootTables[key]
    if not spec or type(profile) ~= "table" then return end
    local t = profile[key]
    if type(t) == "table" and spec.migrate then
        local ok, err = pcall(spec.migrate, t, profile)
        if not ok then RootTableError("profile-root table %s: migrate failed: %s", key, tostring(err)) end
    end
    t = profile[key]
    if type(t) ~= "table" then
        profile[key] = DF:DeepCopy(spec.defaults or {})
    elseif spec.defaults then
        for k, v in pairs(spec.defaults) do
            if t[k] == nil then t[k] = DF:DeepCopy(v) end
        end
    end
end


function DF:ApplyProfileRootDefaults(profile)
    for _, key in ipairs(DF.ProfileRootTableOrder) do
        DF:ApplyProfileRootTable(profile, key)
    end
end

function DF:RegisterProfileRootTable(key, spec)
    if type(key) ~= "string" or key == "" or key:sub(1, 1) == "_" or RESERVED_ROOT_KEYS[key] then
        RootTableError("RegisterProfileRootTable: '%s' cannot be registered", tostring(key))
        return false
    end
    if spec ~= nil and type(spec) ~= "table" then
        RootTableError("RegisterProfileRootTable: '%s' needs a spec table", key)
        return false
    end
    spec = spec or {}
    if spec.defaults ~= nil and type(spec.defaults) ~= "table" then
        RootTableError("RegisterProfileRootTable: '%s' defaults must be a table", key)
        return false
    end
    if spec.migrate ~= nil and type(spec.migrate) ~= "function" then
        RootTableError("RegisterProfileRootTable: '%s' migrate must be a function", key)
        return false
    end
    if not DF.ProfileRootTables[key] then
        table.insert(DF.ProfileRootTableOrder, key)
    end
    DF.ProfileRootTables[key] = {
        defaults = spec.defaults,
        migrate = spec.migrate,
        exportable = spec.exportable ~= false,
        exportCategory = spec.exportCategory,
    }
    if DF.db and DandersFramesDB_v2 and type(DandersFramesDB_v2.profiles) == "table" then
        for _, profile in pairs(DandersFramesDB_v2.profiles) do
            DF:ApplyProfileRootTable(profile, key)
        end
    end
    return true
end


local function HasProfileRootTable(data)
    for _, key in ipairs(DF.ProfileRootTableOrder) do
        if type(data[key]) == "table" then return true end
    end
    return false
end


local function RootTableTravels(spec, categorySet)
    if not spec.exportable then return false end
    if categorySet == nil then return true end
    return spec.exportCategory ~= nil and categorySet[spec.exportCategory] == true
end









function DF:SyncSettingsFont()
    local db = DF.db
    if not (db and DF.GUI and DF.GUI.RefreshSettingsFont) then return end
    local key = tostring(db.settingsFont) .. "\0" .. tostring(db.settingsFontOutline)
    if key == DF._settingsFontKey then return end
    DF._settingsFontKey = key
    DF.GUI:RefreshSettingsFont()
end



















function DF:ResetFullProfile()
    local L = DF.L
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    local name = DF:GetCurrentProfile()
    DandersFramesDB_v2.profiles[name] = DF:NewProfileTable()
    DF:ActivateProfile(name, format(L["Profile reset to defaults: %s"], name))


    if DF.TextDesigner and DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshAll then
        DF.TextDesigner.Preview:RefreshAll()
    end
end




























local GROUP_FRAMES_ROOT_KEYS = { "party", "raid", "raidAutoProfiles", "linkedSections" }
local GROUP_FRAMES_KEEP_MODE_KEYS = {

    "hideBlizzardPartyFrames", "hideBlizzardRaidFrames", "hideDefaultPlayerFrame",
    "hideDefaultPlayerFrameRaidOnly", "showBlizzardSideMenu", "pixelPerfect", "showMinimapButton",

    "fontShadowOffsetX", "fontShadowOffsetY", "fontShadowColor",

    "minimapIcon", "useSecureHeaders",
}
DF.GroupFramesResetKeepKeys = GROUP_FRAMES_KEEP_MODE_KEYS

function DF:ResetGroupFrames()
    local L = DF.L
    if InCombatLockdown() then
        DF:Err(L["Cannot use this action in combat."])
        return false
    end


    local APU = DF.AutoProfilesUI
    if APU and APU.IsEditing and APU:IsEditing() then
        DF:Err(L["Finish editing the auto layout first."])
        return false
    end
    if not (DandersFramesDB_v2 and DandersFramesDB_v2.profiles) then return false end
    local name = DF:GetCurrentProfile()

    local p = DandersFramesDB_v2.profiles[name]
    if type(p) ~= "table" then return false end
    local fresh = DF:NewProfileTable()

    for _, mode in ipairs({ "party", "raid" }) do
        local old, new = p[mode], fresh[mode]
        if type(old) == "table" and type(new) == "table" then
            for _, key in ipairs(GROUP_FRAMES_KEEP_MODE_KEYS) do
                local v = rawget(old, key)
                if v ~= nil then new[key] = DF:DeepCopy(v) end
            end
        end
    end
    for _, key in ipairs(GROUP_FRAMES_ROOT_KEYS) do
        p[key] = fresh[key]
    end




    local partyName = DF.DefaultPresetNameForMode and DF.DefaultPresetNameForMode("party") or "Party"
    local raidName = DF.DefaultPresetNameForMode and DF.DefaultPresetNameForMode("raid") or "Raid"
    for _, libKey in ipairs({ "auraDesignerPresets", "textDesignerPresets" }) do
        local lib = p[libKey]
        if type(lib) == "table" then
            lib[partyName], lib[raidName] = nil, nil
        end
    end
    p._designerPresetsMigratedV1 = nil



    DF:StampFreshProfileMigrations(p)

    DF:ActivateProfile(name, format(L["%s reset to defaults in profile %s."], L["Group Frames"], name))

    if DF.TextDesigner and DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshAll then
        DF.TextDesigner.Preview:RefreshAll()
    end
    return true
end


function DF:CopyProfile(srcMode, destMode)
    local L = DF.L
    if not DF.db or not DF.db[srcMode] or not DF.db[destMode] then return end
    DF.db[destMode] = DF:DeepCopy(DF.db[srcMode])
    DF:FullProfileRefresh()
    local s = srcMode == "party" and "Party" or "Raid"
    local d = destMode == "party" and "Party" or "Raid"
    DF:Say(format(L["Copied settings from %s to %s."], s, d))
end













function DF:SectionOwnsKey(prefixes, key)

    local own = 0
    for _, prefix in ipairs(prefixes) do
        if #prefix > own and key:sub(1, #prefix) == prefix then
            own = #prefix
        end
    end
    if own == 0 then return false end




    for _, otherPrefixes in pairs(DF.SectionRegistry or {}) do
        for _, prefix in ipairs(otherPrefixes) do
            if #prefix > own and key:sub(1, #prefix) == prefix then
                return false
            end
        end
    end
    return true
end



function DF:CopySectionSettingsRaw(prefixes, srcMode)
    if not DF.db then return end
    srcMode = srcMode or "party"
    local destMode = srcMode == "party" and "raid" or "party"
    if not DF.db[srcMode] or not DF.db[destMode] then return end


    local src = DF.db[srcMode]
    local mt = getmetatable(src)
    if mt and mt.__realTable then src = mt.__realTable end

    for key, value in pairs(src) do
        if DF:SectionOwnsKey(prefixes, key) then
            if type(value) == "table" then
                DF.db[destMode][key] = DF:DeepCopy(value)
            else
                DF.db[destMode][key] = value
            end
        end
    end
end





function DF:CopySectionSettings(prefixes, srcMode)
    if not DF.db then return end
    

    srcMode = srcMode or "party"
    local destMode = srcMode == "party" and "raid" or "party"
    
    if not DF.db[srcMode] or not DF.db[destMode] then return end


    local src = DF.db[srcMode]
    local mt = getmetatable(src)
    if mt and mt.__realTable then src = mt.__realTable end

    local count = 0
    for key, value in pairs(src) do
        if DF:SectionOwnsKey(prefixes, key) then

            if type(value) == "table" then
                DF.db[destMode][key] = DF:DeepCopy(value)
            else
                DF.db[destMode][key] = value
            end
            count = count + 1
        end
    end


    DF:FullProfileRefresh()

    local L = DF.L
    local s = srcMode == "party" and "Party" or "Raid"
    local d = destMode == "party" and "Party" or "Raid"
    DF:Say(format(L["Copied %d settings from %s to %s."], count, s, d))

    return srcMode, destMode
end






function DF:ResetSectionSettings(prefixes, mode)
    if not DF.db then return end
    mode = mode or "party"
    if not DF.db[mode] then return end

    local defaults = (mode == "party") and DF.PartyDefaults or DF.RaidDefaults
    if not defaults then return end


    local src = DF.db[mode]
    local mt = getmetatable(src)
    if mt and mt.__realTable then src = mt.__realTable end

    local count = 0


    local keys = {}
    for key in pairs(src) do keys[#keys + 1] = key end

    for _, key in ipairs(keys) do
        if DF:SectionOwnsKey(prefixes, key) then
            local defaultVal = defaults[key]
            if defaultVal == nil then


                DF.db[mode][key] = nil
            elseif type(defaultVal) == "table" then
                DF.db[mode][key] = DF:DeepCopy(defaultVal)
            else
                DF.db[mode][key] = defaultVal
            end
            count = count + 1
        end
    end


    if DF.db.linkedSections then
        for pageId, prefixesForPage in pairs(DF.SectionRegistry or {}) do
            if DF.db.linkedSections[pageId] and prefixesForPage == prefixes then
                DF:CopySectionSettingsRaw(prefixes, mode)
                break
            end
        end
    end

    DF:FullProfileRefresh()

    local L = DF.L
    local m = (mode == "party") and "Party" or "Raid"
    DF:Say(format(L["Reset %d %s settings to defaults."], count, m))

    return count
end






function DF:GetProfiles()
    local profiles = {"Default"}
    if DandersFramesDB_v2 and DandersFramesDB_v2.profiles then
        for name, _ in pairs(DandersFramesDB_v2.profiles) do
            if name ~= "Default" then
                table.insert(profiles, name)
            end
        end
    end
    table.sort(profiles, function(a, b)
        if a == "Default" then return true end
        if b == "Default" then return false end
        return a < b
    end)
    return profiles
end


function DF:GetCurrentProfile()
    return DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile or "Default"
end



function DF:SaveCurrentProfile()
    if not DF.db then return end
    local currentName = DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile or "Default"
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end

    DandersFramesDB_v2.profiles[currentName] = DF:DeepCopy(DF.db)
end




function DF:NewProfileTable()
    local profile = {
        party = DF:DeepCopy(DF.PartyDefaults),
        raid = DF:DeepCopy(DF.RaidDefaults),
        raidAutoProfiles = DF:DeepCopy(DF.RaidAutoProfilesDefaults),
        classColors = {},
        powerColors = {},
        linkedSections = {},
        partyEnabled = true,
        raidEnabled = true,





        settingsFont = "DF Roboto SemiBold",
        settingsFontOutline = "NONE",
    }

    DF:ApplyProfileRootDefaults(profile)



    DF:StampFreshProfileMigrations(profile)
    return profile
end


function DF:SetProfile(name)
    local L = DF.L
    if not name or name == "" then return end


    if not DandersFramesDB_v2 then DandersFramesDB_v2 = {} end
    if not DandersFramesDB_v2.profiles then DandersFramesDB_v2.profiles = {} end


    DF:SaveCurrentProfile()


    if not DandersFramesDB_v2.profiles[name] then
        DandersFramesDB_v2.profiles[name] = DF:NewProfileTable()
        DF:Say(format(L["Created new profile: %s"], name))
    end

    DF:ActivateProfile(name, format(L["Switched to profile: %s"], name))
end





function DF:ActivateProfile(name, message)


    if DF.AutoProfilesUI then
        DF.AutoProfilesUI.activeRuntimeProfile = nil
        DF.AutoProfilesUI.activeRuntimeContentKey = nil
        DF.AutoProfilesUI.pendingAutoProfileEval = false
    end
    DF.raidOverrides = nil



    local SU = DF.SettingsUndo
    if SU then SU:Clear() end



    DF.GlobalFontTemp = nil
    if DF:DebugActive("PROFILE") then
        DF:Debug("PROFILE", "ActivateProfile: cleared runtime state before switching to " .. name)
    end


    local p = DandersFramesDB_v2.profiles[name]
    if p.partyEnabled        == nil then p.partyEnabled        = true end
    if p.raidEnabled         == nil then p.raidEnabled         = true end
    if p.settingsFont        == nil then p.settingsFont        = "DF Roboto SemiBold" end
    if p.settingsFontOutline == nil or p.settingsFontOutline == "" then p.settingsFontOutline = "NONE" end

    DF:ApplyProfileRootDefaults(p)


    DandersFramesDB_v2.currentProfile = name
    if DandersFramesCharDB then
        DandersFramesCharDB.currentProfile = name
    end
    DF.db = DandersFramesDB_v2.profiles[name]
    DF:WrapDB()













    if DF.MigrateDesignerPresets then
        DF:MigrateDesignerPresets()
    end

    if DF.MigrateTargetedSpellImportantBorder then
        DF:MigrateTargetedSpellImportantBorder()
    end

    if DF.MigrateTextDesignerFromLegacy then
        DF:MigrateTextDesignerFromLegacy()
    end


    if DF.CorrectStrayMigratedHealthText then
        DF:CorrectStrayMigratedHealthText()
    end



    if DF.CleanupLegacyTextLayoutOverrides then
        DF:CleanupLegacyTextLayoutOverrides()
    end


    if DF.MigrateBorderInsetFold then
        DF:MigrateBorderInsetFold()
    end
    if DF.MigrateOORTextAlpha then
        DF:MigrateOORTextAlpha()
    end
    if DF.MigrateHealthColorStops then
        DF:MigrateHealthColorStops()
    end
    if DF.MigrateDispelRingInset then
        DF:MigrateDispelRingInset()
    end
    if DF.MigrateHealPredictionBelowAbsorb then
        DF:MigrateHealPredictionBelowAbsorb()
    end
    if DF.MigrateRaidCenterMode then
        DF:MigrateRaidCenterMode()
    end








    if DF.InvalidateDispelColorCurve then DF:InvalidateDispelColorCurve() end



    DF:FullProfileRefresh()




    if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.PIH_ApplySaved then
        DF.AuraDesigner.Engine:PIH_ApplySaved()
    end






    if DF:DebugActive("PROFILE") then
        DF:Debug("PROFILE", "ActivateProfile: switch to %s complete", tostring(name))
    end

    DF:Say(message)



    if DF.PromptReloadIfEnableFlagsChanged then
        DF:PromptReloadIfEnableFlagsChanged()
    end



    C_Timer.After(0.1, function()
        if DF.AutoProfilesUI then
            DF.AutoProfilesUI:EvaluateAndApply()
        end
    end)



    if DF.FireAPICallback then DF:FireAPICallback("OnProfileChanged", name) end
end


function DF:DeleteProfile(name)
    local L = DF.L
    if name == "Default" then
        DF:Err(L["Cannot delete Default profile."])
        return
    end

    if DandersFramesDB_v2 and DandersFramesDB_v2.profiles and DandersFramesDB_v2.profiles[name] then
        DandersFramesDB_v2.profiles[name] = nil
        DF:Say(format(L["Deleted profile: %s"], name))
    end
end


function DF:DuplicateProfile(newName)
    local L = DF.L
    if not newName or newName == "" then
        DF:Err(L["Please enter a profile name."])
        return false
    end

    local currentName = DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile or "Default"


    if not DandersFramesDB_v2 then DandersFramesDB_v2 = {} end
    if not DandersFramesDB_v2.profiles then DandersFramesDB_v2.profiles = {} end


    if DandersFramesDB_v2.profiles[newName] then
        DF:Err(format(L["Profile '%s' already exists."], newName))
        return false
    end
    

    DF:SaveCurrentProfile()


    DandersFramesDB_v2.profiles[newName] = DF:DeepCopy(DF.db)


    DandersFramesDB_v2.currentProfile = newName
    if DandersFramesCharDB then
        DandersFramesCharDB.currentProfile = newName
    end
    DF.db = DandersFramesDB_v2.profiles[newName]
    DF:WrapDB()


    DF:FullProfileRefresh()
    
    DF:Say(format(L["Duplicated profile '%s' to '%s'."], currentName, newName))
    return true
end
















function DF:RenameProfile(oldName, newName)
    local L = DF.L
    if type(newName) == "string" then newName = newName:match("^%s*(.-)%s*$") end
    if type(newName) ~= "string" or newName == "" then
        DF:Err(L["Please enter a profile name."])
        return false, "empty"
    end
    if oldName == "Default" then
        DF:Err(L["The Default profile can't be renamed."])
        return false, "default"
    end
    local sv = DandersFramesDB_v2
    local profiles = sv and sv.profiles
    if type(oldName) ~= "string" or type(profiles) ~= "table" or profiles[oldName] == nil then
        return false, "missing"
    end
    if newName == oldName then return true end

    if newName == "Default" or profiles[newName] ~= nil then
        DF:Err(format(L["Profile '%s' already exists."], newName))
        return false, "exists"
    end

    profiles[newName] = profiles[oldName]
    profiles[oldName] = nil

    if sv.currentProfile == oldName then sv.currentProfile = newName end
    local char = DandersFramesCharDB
    if type(char) == "table" then
        if char.currentProfile == oldName then char.currentProfile = newName end
        if type(char.specProfiles) == "table" then
            for spec, name in pairs(char.specProfiles) do
                if name == oldName then char.specProfiles[spec] = newName end
            end
        end
    end


    local AP = DF.AutoProfilesUI
    if AP and AP.globalSnapshotOwner == oldName then AP.globalSnapshotOwner = newName end


    local GUI = DF.GUI
    if GUI and GUI.UpdateProfileChip then GUI.UpdateProfileChip() end

    DF:Say(format(L["Renamed profile '%s' to '%s'."], oldName, newName))
    return true
end





local b64chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

function DF:Base64Decode(data)
    data = string.gsub(data, '[^'..b64chars..'=]', '')
    return (data:gsub('.', function(x)
        if (x == '=') then return '' end
        local r,f='', (b64chars:find(x)-1)
        for i=6,1,-1 do r=r..(f%2^i-f%2^(i-1)>0 and '1' or '0') end
        return r;
    end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
        if (#x ~= 8) then return '' end
        local c=0
        for i=1,8 do c=c+(x:sub(i,i)=='1' and 2^(8-i) or 0) end
        return string.char(c)
    end))
end





function DF:Serialize(val)
    local t = type(val)
    if t == "number" or t == "boolean" then
        return tostring(val)
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "table" then
        local str = "{"
        for k, v in pairs(val) do
            str = str .. "[" .. DF:Serialize(k) .. "]=" .. DF:Serialize(v) .. ","
        end
        return str .. "}"
    else
        return "nil"
    end
end










local function StripInternalKeys(t)
    if type(t) ~= "table" then return t end
    t._skipOverrideIndicators = nil
    for _, v in pairs(t) do
        if type(v) == "table" then
            StripInternalKeys(v)
        end
    end
    return t
end








local function EmbedCustomFilterData(exportData, includeOverrides)






    if includeOverrides then
        exportData.filterPresetOverrides = DF:DeepCopy(DF.db.filterPresetOverrides or {})



        exportData.filterMutedSpellIDs = DF:DeepCopy(DF.db.filterMutedSpellIDs or {})
    end
    local refs = {}
    local function collectSel(sel)
        if type(sel) == "table" and type(sel.customs) == "table" then
            for cfId in pairs(sel.customs) do refs[cfId] = true end
        end
    end
    local function collectRefs(mode)
        if type(mode) ~= "table" then return end
        collectSel(mode.buffFilterSelection)
        collectSel(mode.defensiveFilterSelection)
    end
    collectRefs(exportData.party)
    collectRefs(exportData.raid)






    local function collectLayout(layout)
        local ov = type(layout) == "table" and layout.overrides
        if type(ov) == "table" then
            collectSel(ov.buffFilterSelection)
            collectSel(ov.defensiveFilterSelection)
        end
    end
    if type(exportData.raidAutoProfiles) == "table" then
        for _, ct in pairs(exportData.raidAutoProfiles) do
            if type(ct) == "table" then
                if type(ct.profiles) == "table" then
                    for _, layout in pairs(ct.profiles) do collectLayout(layout) end
                end
                collectLayout(ct.profile)
            end
        end
    end





    local function collectGroupArray(groups)
        for _, g in ipairs(groups) do
            if type(g) == "table" then collectSel(g.filterSelection) end
        end
    end
    if type(exportData.auraDesignerPresets) == "table" then
        for _, preset in pairs(exportData.auraDesignerPresets) do
            local lg = type(preset) == "table" and preset.layoutGroups
            if type(lg) == "table" then
                if lg[1] ~= nil then collectGroupArray(lg) end
                for k, v in pairs(lg) do
                    if type(k) == "string" and type(v) == "table" then
                        collectGroupArray(v)
                    end
                end
            end


            local olg = type(preset) == "table" and preset.otherLayoutGroups
            if type(olg) == "table" then collectGroupArray(olg) end






            local function collectAuraRefs(auraName, auraCfg)
                local kind, key = DF:ParseADFilterRef(auraName)
                if kind == "custom" then refs[key] = true end
                if type(auraCfg) ~= "table" then return end
                for _, typeCfg in pairs(auraCfg) do
                    if type(typeCfg) == "table" then
                        if type(typeCfg.triggers) == "table" then
                            for _, t in ipairs(typeCfg.triggers) do
                                local tk, tkey = DF:ParseADFilterRef(t)
                                if tk == "custom" then refs[tkey] = true end
                            end
                        end







                        local conds = typeCfg.conditions
                        if type(conds) == "table" and type(conds.groups) == "table" then
                            for _, grp in pairs(conds.groups) do
                                if type(grp) == "table" and type(grp.triggers) == "table" then
                                    for _, t in ipairs(grp.triggers) do
                                        local tk, tkey = DF:ParseADFilterRef(t)
                                        if tk == "custom" then refs[tkey] = true end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            local function collectAuraStore(store)
                if type(store) ~= "table" then return end
                for k, v in pairs(store) do collectAuraRefs(k, v) end
            end
            if type(preset) == "table" then













                local function looksLikeAuraConfig(v)
                    if type(v) ~= "table" then return false end
                    return v.priority ~= nil or v.indicators ~= nil or v.border ~= nil
                end
                if type(preset.auras) == "table" then
                    local flat = false
                    for _, v in pairs(preset.auras) do
                        if looksLikeAuraConfig(v) then flat = true end
                        break
                    end
                    if flat then
                        collectAuraStore(preset.auras)
                    else
                        for _, specAuras in pairs(preset.auras) do collectAuraStore(specAuras) end
                    end
                end
                collectAuraStore(preset.otherAuras)
            end
        end
    end
    if next(refs) and DF.FilterRegistry then



        local store = (DF.FilterRegistry.ReadStore and DF.FilterRegistry:ReadStore())
            or DF.FilterRegistry:GetStore()
        for cfId in pairs(refs) do
            if store.customFilters[cfId] then
                exportData.customAuraFilters = exportData.customAuraFilters or {}
                exportData.customAuraFilters[cfId] = DF:DeepCopy(store.customFilters[cfId])
            end
        end
    end
end














local PROFILE_ROOT_SCALARS = {
    "partyEnabled", "raidEnabled",
    "settingsFont", "settingsFontOutline", "fontSlug",
}

local function CopyProfileRootScalars(exportData)
    if not DF.db then return end
    for _, key in ipairs(PROFILE_ROOT_SCALARS) do
        if DF.db[key] ~= nil then exportData[key] = DF.db[key] end
    end
end








local function ApplyProfileRootScalars(importData)
    if not DF.db then return end
    for _, key in ipairs(PROFILE_ROOT_SCALARS) do
        if importData[key] ~= nil then DF.db[key] = importData[key] end
    end
end



local function ExportProfileRootTables(exportData, categorySet)
    if not DF.db then return end
    for _, key in ipairs(DF.ProfileRootTableOrder) do
        local spec = DF.ProfileRootTables[key]
        local t = DF.db[key]
        if spec and RootTableTravels(spec, categorySet) and type(t) == "table" and next(t) then
            exportData[key] = DF:DeepCopy(t)
        end
    end
end




local function ImportProfileRootTables(importData, categorySet)
    if not DF.db then return end
    for _, key in ipairs(DF.ProfileRootTableOrder) do
        local spec = DF.ProfileRootTables[key]
        if spec and RootTableTravels(spec, categorySet) and type(importData[key]) == "table" then
            DF.db[key] = importData[key]
        end
    end
end

function DF:ExportProfile(categories, frameTypes, profileName)
    local L = DF.L





    if categories and not DF.ExportCategories and DF.EnsureOptionsLoaded then
        if not DF:EnsureOptionsLoaded() then return nil end
    end
    local LibSerialize = LibStub and LibStub("LibSerialize", true)
    local LibDeflate = LibStub and LibStub("LibDeflate", true)

    if not LibSerialize or not LibDeflate then
        DF:Err("Missing required libraries")
        return nil
    end
    
    frameTypes = frameTypes or {party = true, raid = true}
    

    local exportProfileName = profileName
    if not exportProfileName then
        if DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile then
            exportProfileName = DandersFramesDB_v2.currentProfile
        else
            exportProfileName = "Exported Profile"
        end
    end
    




    local exportData = {
        version = DF.VERSION,
        profileName = exportProfileName,



        sourceFlavor = DF.CLIENT_FLAVOR,
    }
    
    if not DF.db then
        DF:Err("No database")
        return nil
    end
    

    if not categories or #categories == 0 then
        if frameTypes.party and DF.db.party then
            exportData.party = DF:DeepCopy(DF.db.party)
        end
        if frameTypes.raid and DF.db.raid then
            exportData.raid = DF:DeepCopy(DF.db.raid)
        end

        if DF.db.classColors and next(DF.db.classColors) then
            exportData.classColors = DF:DeepCopy(DF.db.classColors)
        end

        if DF.db.powerColors and next(DF.db.powerColors) then
            exportData.powerColors = DF:DeepCopy(DF.db.powerColors)
        end


        if DF.db.roleColors and next(DF.db.roleColors) then
            exportData.roleColors = DF:DeepCopy(DF.db.roleColors)
        end





        if DF.db.dispelColors and next(DF.db.dispelColors) then
            exportData.dispelColors = DF:DeepCopy(DF.db.dispelColors)
        end

        if DF.db.raidAutoProfiles then
            exportData.raidAutoProfiles = DF:DeepCopy(DF.db.raidAutoProfiles)
        end

        if DF.db.auraBlacklist then
            exportData.auraBlacklist = DF:DeepCopy(DF.db.auraBlacklist)
        end



        if DF.db.auraDesignerPresets then
            exportData.auraDesignerPresets = StripInternalKeys(DF:DeepCopy(DF.db.auraDesignerPresets))
        end
        if DF.db.textDesignerPresets then
            exportData.textDesignerPresets = StripInternalKeys(DF:DeepCopy(DF.db.textDesignerPresets))
        end


        EmbedCustomFilterData(exportData, true)

        if DF.db.linkedSections and next(DF.db.linkedSections) then
            exportData.linkedSections = DF:DeepCopy(DF.db.linkedSections)
        end
        CopyProfileRootScalars(exportData)

        ExportProfileRootTables(exportData, nil)
        exportData.categories = nil
    else

        exportData.categories = categories



        local namesModeKeys = false
        for _, cat in ipairs(categories) do
            if DF.ExportCategories and DF.ExportCategories[cat] then namesModeKeys = true break end
        end
        if frameTypes.party and DF.db.party then
            exportData.party = self:ExtractCategorySettings(DF.db.party, categories)
        end
        if frameTypes.raid and DF.db.raid then
            exportData.raid = self:ExtractCategorySettings(DF.db.raid, categories)
        end

        local categorySet = {}
        for _, cat in ipairs(categories) do categorySet[cat] = true end
        if categorySet.autoLayout and DF.db.raidAutoProfiles then
            exportData.raidAutoProfiles = DF:DeepCopy(DF.db.raidAutoProfiles)
        end

        if categorySet.auras and DF.db.auraBlacklist then
            exportData.auraBlacklist = DF:DeepCopy(DF.db.auraBlacklist)
        end



        if (categorySet.auraDesigner or categorySet.autoLayout or categorySet.pinnedFrames) and DF.db.auraDesignerPresets then
            exportData.auraDesignerPresets = StripInternalKeys(DF:DeepCopy(DF.db.auraDesignerPresets))
        end
        if (categorySet.textDesigner or categorySet.text or categorySet.autoLayout or categorySet.pinnedFrames) and DF.db.textDesignerPresets then
            exportData.textDesignerPresets = StripInternalKeys(DF:DeepCopy(DF.db.textDesignerPresets))
        end






        if categorySet.auras or exportData.auraDesignerPresets then
            EmbedCustomFilterData(exportData, categorySet.auras)
        end

        if categorySet.other and DF.db.linkedSections and next(DF.db.linkedSections) then
            exportData.linkedSections = DF:DeepCopy(DF.db.linkedSections)
        end


        if categorySet.other then CopyProfileRootScalars(exportData) end












        ExportProfileRootTables(exportData, categorySet)
        if categorySet.colors then
            if DF.db.classColors  and next(DF.db.classColors)  then exportData.classColors  = DF:DeepCopy(DF.db.classColors)  end
            if DF.db.powerColors  and next(DF.db.powerColors)  then exportData.powerColors  = DF:DeepCopy(DF.db.powerColors)  end
            if DF.db.roleColors   and next(DF.db.roleColors)   then exportData.roleColors   = DF:DeepCopy(DF.db.roleColors)   end
            if DF.db.dispelColors and next(DF.db.dispelColors) then exportData.dispelColors = DF:DeepCopy(DF.db.dispelColors) end
        end


        if not namesModeKeys and HasProfileRootTable(exportData) then
            if exportData.party and next(exportData.party) == nil then exportData.party = nil end
            if exportData.raid and next(exportData.raid) == nil then exportData.raid = nil end
        end
    end

    if not exportData.party and not exportData.raid and not HasProfileRootTable(exportData) then
        DF:Err(L["No data to export"])
        return nil
    end
    




    local serialized = LibSerialize:Serialize(exportData)
    local compressed = LibDeflate:CompressDeflate(serialized)
    local encoded = LibDeflate:EncodeForPrint(compressed)
    
    return "!DFP1!" .. encoded
end













local PAYLOAD_TABLE_KEYS = {
    "party", "raid", "raidAutoProfiles", "auraBlacklist", "linkedSections",
    "classColors", "powerColors", "roleColors", "dispelColors",
    "filterPresetOverrides", "filterMutedSpellIDs", "customAuraFilters",
    "auraDesignerPresets", "textDesignerPresets",
}

local function ValidatePayloadShape(data)
    if type(data) ~= "table" then return nil, "Corrupt data" end
    for _, key in ipairs(PAYLOAD_TABLE_KEYS) do
        local v = data[key]
        if v ~= nil and type(v) ~= "table" then
            return nil, "Corrupt data"
        end
    end




    for _, key in ipairs(PROFILE_ROOT_SCALARS) do
        local t = type(data[key])
        if data[key] ~= nil and t ~= "string" and t ~= "boolean" and t ~= "number" then
            return nil, "Corrupt data"
        end
    end



    for _, key in ipairs(DF.ProfileRootTableOrder) do
        local v = data[key]
        if v ~= nil and type(v) ~= "table" then
            return nil, "Corrupt data"
        end
    end

    if type(data.party) ~= "table" and type(data.raid) ~= "table" and not HasProfileRootTable(data) then
        return nil, "No profile data found"
    end








    local seen = {}
    local function hasCycle(t, depth)
        if type(t) ~= "table" then return false end
        if seen[t] then return true end
        if depth > 32 then return true end
        seen[t] = true
        for _, v in pairs(t) do
            if hasCycle(v, depth + 1) then return true end
        end
        seen[t] = nil
        return false
    end
    if hasCycle(data, 0) then
        return nil, "Corrupt data"
    end








    return data, nil
end


function DF:ValidateImportString(str)
    local LibSerialize = LibStub and LibStub("LibSerialize", true)
    local LibDeflate = LibStub and LibStub("LibDeflate", true)
    
    if not str or str == "" then 
        return nil, "Empty string"
    end
    

    if string.sub(str, 1, 6) == "!DFP1!" then
        if not LibSerialize or not LibDeflate then
            return nil, "Missing required libraries"
        end
        
        local encoded = string.sub(str, 7)
        

        local compressed = LibDeflate:DecodeForPrint(encoded)
        if not compressed then
            return nil, "Invalid encoding"
        end
        
        local serialized = LibDeflate:DecompressDeflate(compressed)
        if not serialized then
            return nil, "Decompression failed"
        end
        
        local success, data = LibSerialize:Deserialize(serialized)
        if not success then
            return nil, "Deserialization failed"
        end
        
        return ValidatePayloadShape(data)
    end
    

    if string.sub(str, 1, 5) == "!DF1!" then
        if not LibDeflate then
            return nil, "Missing LibDeflate"
        end
        
        local encoded = string.sub(str, 6)
        local compressed = LibDeflate:DecodeForPrint(encoded)
        if not compressed then
            return nil, "Invalid encoding"
        end
        
        local decoded = LibDeflate:DecompressDeflate(compressed)
        if not decoded then
            return nil, "Decompression failed"
        end
        

        local func, err = loadstring("return " .. decoded)
        if not func then
            return nil, "Invalid format"
        end













        if setfenv then
            pcall(setfenv, func, {})
        end

        local success, data = pcall(func)
        if not success or type(data) ~= "table" then
            return nil, "Corrupt data"
        end
        
        return ValidatePayloadShape(data)
    end
    

    if string.sub(str, 1, 5) == "!DF2!" or string.sub(str, 1, 5) == "!DF3!" or string.sub(str, 1, 5) == "DF02:" then
        return nil, "Legacy format - please re-export"
    end
    








    local decoded = DF:Base64Decode(str)
    if decoded and decoded ~= "" then
        local func = loadstring("return " .. decoded)
        if func then

            if setfenv then
                pcall(setfenv, func, {})
            end
            local success, data = pcall(func)
            if success then
                local ok = ValidatePayloadShape(data)
                if ok then return ok, nil end
            end
        end
    end
    
    return nil, "Invalid format"
end









local ValidateImportStringInner = DF.ValidateImportString
function DF:ValidateImportString(str)
    local data, err = ValidateImportStringInner(self, str)
    if not data then
        if DF:DebugActive("PROFILE") then
            DF:DebugWarn("PROFILE", "import rejected: %s (length=%s)",
                tostring(err), type(str) == "string" and #str or "not a string")
        end
    end
    return data, err
end


function DF:GetImportVersion(importData)
    if importData and importData.version then
        return importData.version
    end
    return "Unknown (legacy format)"
end


function DF:GetImportInfo(importData)
    if not importData then return nil end

    local info = {
        version = self:GetImportVersion(importData),
        hasParty = importData.party ~= nil,
        hasRaid = importData.raid ~= nil,
        isFullExport = importData.categories == nil,
        categories = importData.categories or {},
        profileName = importData.profileName or "Imported Profile",
    }
    

    if info.isFullExport then





        if not DF.ExportCategories and DF.EnsureOptionsLoaded then
            if not DF:EnsureOptionsLoaded() then return nil end
        end



        info.detectedCategories = {}
        local seen = {}
        for cat in pairs(DF.ExportCategories) do
            table.insert(info.detectedCategories, cat)
            seen[cat] = true
        end



        for _, key in ipairs(DF.ProfileRootTableOrder) do
            local spec = DF.ProfileRootTables[key]
            local cat = spec and spec.exportable and spec.exportCategory
            if cat and not seen[cat] and type(importData[key]) == "table" then
                table.insert(info.detectedCategories, cat)
                seen[cat] = true
            end
        end
        table.sort(info.detectedCategories, function(a, b)
            local ia = DF.ExportCategoryInfo[a] and DF.ExportCategoryInfo[a].order or 99
            local ib = DF.ExportCategoryInfo[b] and DF.ExportCategoryInfo[b].order or 99
            return ia < ib
        end)
    else
        info.detectedCategories = importData.categories
    end
    
    return info
end














local function ResetTDForLegacyImport(payloads)
    local any = false
    for mode, payload in pairs(payloads) do





        if type(payload) == "table" and payload.textDesigner == nil
            and payload.textDesignerPreset == nil
            and (payload.nameFont ~= nil or payload.nameFontSize ~= nil
                or payload.showHealthText ~= nil or payload.statusTextEnabled ~= nil) then
            local tdDB = DF.GetModeTextDesigner and DF:GetModeTextDesigner(mode)
            if not tdDB and DF.TextDesigner and DF.TextDesigner.EnsureDB then
                local db = DF:GetDB(mode)
                tdDB = db and DF.TextDesigner:EnsureDB(db)
            end
            if tdDB then
                tdDB.elements = {}
                tdDB.migratedFromLegacy = nil
                any = true
            end
        end
    end
    return any
end







function DF:ApplyImportedProfile(importData, selectedCategories, selectedFrameTypes, newProfileName, createNewProfile, allowOverwrite)
    local L = DF.L
    if not importData then return false end
















    importData = DF:DeepCopy(importData)
    if DF.ConvertPreV5FrameLevels then DF:ConvertPreV5FrameLevels(importData) end





    if importData.categories and not DF.ExportCategories and DF.EnsureOptionsLoaded then
        if not DF:EnsureOptionsLoaded() then return false end
    end

    local importInfo = self:GetImportInfo(importData)


    selectedFrameTypes = selectedFrameTypes or {
        party = importInfo.hasParty,
        raid = importInfo.hasRaid,
    }


    if createNewProfile then
        local profileName = newProfileName or importInfo.profileName or "Imported Profile"


        if not allowOverwrite then
            local baseName = profileName
            local counter = 1
            while DandersFramesDB_v2 and DandersFramesDB_v2.profiles and DandersFramesDB_v2.profiles[profileName] do
                counter = counter + 1
                profileName = baseName .. " " .. counter
            end
        end
        

        if not DandersFramesDB_v2 then DandersFramesDB_v2 = {} end
        if not DandersFramesDB_v2.profiles then DandersFramesDB_v2.profiles = {} end
        

        DF:SaveCurrentProfile()




        DandersFramesDB_v2.profiles[profileName] = {
            party = DF:DeepCopy(DF.db.party or DF.PartyDefaults),
            raid = DF:DeepCopy(DF.db.raid or DF.RaidDefaults),
            raidAutoProfiles = DF:DeepCopy(DF.db.raidAutoProfiles or DF.RaidAutoProfilesDefaults),
            classColors = DF:DeepCopy(DF.db.classColors or {}),
            powerColors = DF:DeepCopy(DF.db.powerColors or {}),
            roleColors = DF:DeepCopy(DF.db.roleColors or {}),
            dispelColors = DF:DeepCopy(DF.db.dispelColors or {}),
            auraBlacklist = DF:DeepCopy(DF.db.auraBlacklist or { buffs = {}, debuffs = {} }),
            filterPresetOverrides = DF:DeepCopy(DF.db.filterPresetOverrides or {}),
            filterMutedSpellIDs = DF:DeepCopy(DF.db.filterMutedSpellIDs or {}),



            auraDesignerPresets = DF:DeepCopy(DF.db.auraDesignerPresets or {}),
            textDesignerPresets = DF:DeepCopy(DF.db.textDesignerPresets or {}),


            linkedSections = DF:DeepCopy(DF.db.linkedSections or {}),
            partyEnabled = DF.db.partyEnabled ~= false,
            raidEnabled  = DF.db.raidEnabled  ~= false,




            settingsFont        = DF.db.settingsFont,
            settingsFontOutline = DF.db.settingsFontOutline,
            fontSlug            = DF.db.fontSlug,
        }


















        local srcProfile = DF._realProfile or DF.db
        local newProfile = DandersFramesDB_v2.profiles[profileName]
        if type(srcProfile) == "table" then
            for k, v in pairs(srcProfile) do
                if type(k) == "string" and k:sub(1, 1) == "_" and newProfile[k] == nil then
                    newProfile[k] = v
                end
            end
        end



        newProfile._parkedAD = nil
        newProfile._flavor = nil

        for _, key in ipairs(DF.ProfileRootTableOrder) do
            local cur = DF.db[key]
            if type(cur) == "table" then newProfile[key] = DF:DeepCopy(cur) end
        end


        DandersFramesDB_v2.currentProfile = profileName
        if DandersFramesCharDB then
            DandersFramesCharDB.currentProfile = profileName
        end
        DF.db = DandersFramesDB_v2.profiles[profileName]
        DF:WrapDB()
        
        DF:Say(format(L["Created new profile: %s"], profileName))
    end








    local aurasImported = importInfo.isFullExport and not selectedCategories
    if not aurasImported then
        for _, cat in ipairs(selectedCategories or importInfo.detectedCategories or {}) do
            if cat == "auras" then
                aurasImported = true
                break
            end
        end
    end





    local adPresetsImported = importInfo.isFullExport and not selectedCategories
    if not adPresetsImported then
        for _, cat in ipairs(selectedCategories or importInfo.detectedCategories or {}) do
            if cat == "auraDesigner" or cat == "autoLayout" or cat == "pinnedFrames" then
                adPresetsImported = true
                break
            end
        end
    end
    if aurasImported then






        if importData.filterPresetOverrides then
            DF.db.filterPresetOverrides = DF:DeepCopy(importData.filterPresetOverrides)
        end

        if importData.filterMutedSpellIDs then
            DF.db.filterMutedSpellIDs = DF:DeepCopy(importData.filterMutedSpellIDs)
        end
    end



    if adPresetsImported and not importData.auraDesignerPresets then
        adPresetsImported = false
    end
    if (aurasImported or adPresetsImported) and importData.customAuraFilters and DF.FilterRegistry then
        DF.FilterRegistry._lastImportPruned = 0
        local remap = DF.FilterRegistry:ImportCustomFilters(importData.customAuraFilters)
        local function remapCustoms(sel)
            if type(sel) == "table" and type(sel.customs) == "table" then
                local fixed = {}
                for cfId in pairs(sel.customs) do
                    fixed[remap[cfId] or cfId] = true
                end
                sel.customs = fixed
            end
        end
        local function remapSel(mode)
            if type(mode) ~= "table" then return end
            remapCustoms(mode.buffFilterSelection)
            remapCustoms(mode.defensiveFilterSelection)
        end
        remapSel(importData.party)
        remapSel(importData.raid)





        local function remapLayout(layout)
            local ov = type(layout) == "table" and layout.overrides
            if type(ov) == "table" then
                remapCustoms(ov.buffFilterSelection)
                remapCustoms(ov.defensiveFilterSelection)
            end
        end
        if type(importData.raidAutoProfiles) == "table" then
            for _, ct in pairs(importData.raidAutoProfiles) do
                if type(ct) == "table" then
                    if type(ct.profiles) == "table" then
                        for _, layout in pairs(ct.profiles) do remapLayout(layout) end
                    end
                    remapLayout(ct.profile)
                end
            end
        end





        local function remapGroupArray(groups)
            for _, g in ipairs(groups) do
                if type(g) == "table" then remapCustoms(g.filterSelection) end
            end
        end
        if type(importData.auraDesignerPresets) == "table" then
            for _, preset in pairs(importData.auraDesignerPresets) do
                local lg = type(preset) == "table" and preset.layoutGroups
                if type(lg) == "table" then
                    if lg[1] ~= nil then remapGroupArray(lg) end
                    for k, v in pairs(lg) do
                        if type(k) == "string" and type(v) == "table" then
                            remapGroupArray(v)
                        end
                    end
                end


                local olg = type(preset) == "table" and preset.otherLayoutGroups
                if type(olg) == "table" then remapGroupArray(olg) end




                local function remapRef(name)
                    local kind, key = DF:ParseADFilterRef(name)
                    if kind ~= "custom" then return name end
                    local newKey = remap[key]
                    if not newKey or newKey == key then return name end
                    return DF:MakeADFilterRef("custom", newKey) or name
                end
                local function remapAuraStore(store)
                    if type(store) ~= "table" then return end


                    local rekeyed, changed = {}, false
                    for auraName, auraCfg in pairs(store) do
                        if type(auraCfg) == "table" then
                            for _, typeCfg in pairs(auraCfg) do
                                if type(typeCfg) == "table" then
                                    if type(typeCfg.triggers) == "table" then
                                        for i, t in ipairs(typeCfg.triggers) do
                                            typeCfg.triggers[i] = remapRef(t)
                                        end
                                    end




                                    local conds = typeCfg.conditions
                                    if type(conds) == "table" and type(conds.groups) == "table" then
                                        for _, grp in pairs(conds.groups) do
                                            if type(grp) == "table" and type(grp.triggers) == "table" then
                                                for i, t in ipairs(grp.triggers) do
                                                    grp.triggers[i] = remapRef(t)
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        local newName = remapRef(auraName)
                        if newName ~= auraName then changed = true end
                        rekeyed[newName] = auraCfg
                    end
                    if changed then
                        wipe(store)
                        for k, v in pairs(rekeyed) do store[k] = v end
                    end
                end
                if type(preset) == "table" then




                    local function looksLikeAuraConfig(v)
                        if type(v) ~= "table" then return false end
                        return v.priority ~= nil or v.indicators ~= nil or v.border ~= nil
                    end
                    if type(preset.auras) == "table" then
                        local flat = false
                        for _, v in pairs(preset.auras) do
                            if looksLikeAuraConfig(v) then flat = true end
                            break
                        end
                        if flat then
                            remapAuraStore(preset.auras)
                        else
                            for _, specAuras in pairs(preset.auras) do remapAuraStore(specAuras) end
                        end
                    end
                    remapAuraStore(preset.otherAuras)
                end
            end
        end
    end












    if not createNewProfile and DF.UniquifyImportedDesignerPresets then
        local presetCats = selectedCategories
        if not presetCats and not importInfo.isFullExport then
            presetCats = importInfo.detectedCategories
        end
        local renamed = DF:UniquifyImportedDesignerPresets(importData, presetCats)
        if renamed and DF.Debug then
            for kind, map in pairs(renamed) do
                for old, new in pairs(map) do
                    DF:Debug("PROFILE", "import: %s preset name clash, %s -> %s", kind, old, new)
                end
            end
        end
    end








    local function importDispelColors()
        local wrote = false
        if importData.dispelColors then
            DF.db.dispelColors = importData.dispelColors
            wrote = true
        elseif DF.BuildDispelColorsFromLegacy then
            local legacy = DF:BuildDispelColorsFromLegacy(importData.party, importData.raid)
            if legacy then DF.db.dispelColors = legacy wrote = true end
        end





        if wrote and DF.InvalidateDispelColorCurve then DF:InvalidateDispelColorCurve() end
    end


    if importInfo.isFullExport and not selectedCategories then
        if importData.party and selectedFrameTypes.party then 
            DF.db.party = importData.party 
        end
        if importData.raid and selectedFrameTypes.raid then 
            DF.db.raid = importData.raid 
        end

        if importData.classColors then
            DF.db.classColors = importData.classColors
        end

        if importData.powerColors then
            DF.db.powerColors = importData.powerColors
        end

        if importData.roleColors then
            DF.db.roleColors = importData.roleColors
        end









        importDispelColors()

        if importData.raidAutoProfiles then
            DF.db.raidAutoProfiles = importData.raidAutoProfiles
        end

        if importData.auraBlacklist then
            DF.db.auraBlacklist = importData.auraBlacklist
        end

        if importData.linkedSections then
            DF.db.linkedSections = importData.linkedSections
        end
        ApplyProfileRootScalars(importData)
        ImportProfileRootTables(importData, nil)
    else

        local categoriesToImport = selectedCategories or importInfo.detectedCategories
        
        if importData.party and selectedFrameTypes.party then
            self:MergeCategorySettings(DF.db.party, importData.party, categoriesToImport, importData.categories)
        end
        if importData.raid and selectedFrameTypes.raid then
            self:MergeCategorySettings(DF.db.raid, importData.raid, categoriesToImport, importData.categories)
        end

        local importCategorySet = {}
        for _, cat in ipairs(categoriesToImport) do importCategorySet[cat] = true end
        if importCategorySet.autoLayout and importData.raidAutoProfiles then
            DF.db.raidAutoProfiles = importData.raidAutoProfiles
        end

        if importCategorySet.auras and importData.auraBlacklist then
            DF.db.auraBlacklist = importData.auraBlacklist
        end

        if importCategorySet.other and importData.linkedSections then
            DF.db.linkedSections = importData.linkedSections
        end

        if importCategorySet.other then ApplyProfileRootScalars(importData) end

        ImportProfileRootTables(importData, importCategorySet)










        if importData.classColors then DF.db.classColors = importData.classColors end
        if importData.powerColors then DF.db.powerColors = importData.powerColors end
        if importData.roleColors  then DF.db.roleColors  = importData.roleColors  end





        if importCategorySet.dispel or importCategorySet.auras or importCategorySet.colors then
            importDispelColors()
        end
    end




    if DF.ImportDesignerPresets then


        local presetCategories = selectedCategories
        if not presetCategories and not importInfo.isFullExport then
            presetCategories = importInfo.detectedCategories
        end
        DF:ImportDesignerPresets(importData, presetCategories)
    end







    local textImported = importInfo.isFullExport and not selectedCategories
    if not textImported then
        for _, cat in ipairs(selectedCategories or importInfo.detectedCategories or {}) do
            if cat == "text" then
                textImported = true
                break
            end
        end
    end
    if textImported and DF.MigrateTextDesignerFromLegacy then
        local payloads = {}
        if selectedFrameTypes.party then payloads.party = importData.party end
        if selectedFrameTypes.raid then payloads.raid = importData.raid end
        if ResetTDForLegacyImport(payloads) then
            DF:MigrateTextDesignerFromLegacy()
        end
    end


    if DF.MigrateBorderInsetFold then
        if DF.db then



            DF.db._borderInsetFoldV1 = nil















            local function payloadNeedsInsetZero(mode)
                if type(mode) ~= "table" then return false end
                return (tonumber(mode.buffBorderInset) or 0) ~= 0
                    or (tonumber(mode.debuffBorderInset) or 0) ~= 0
            end
            if (selectedFrameTypes.party and payloadNeedsInsetZero(importData.party))
                or (selectedFrameTypes.raid and payloadNeedsInsetZero(importData.raid)) then
                DF.db._buffDebuffInsetZeroV1 = nil
            end
        end
        DF:MigrateBorderInsetFold()
    end







    if DF.RunV5LegacyMigrations then
        DF:RunV5LegacyMigrations()
    end















































    if type(DF.db) == "table" and type(DF.db.raid) == "table"
        and DF.db.raid.raidGroupCenterMode == nil then
        DF.db._raidCenterModeV1 = nil
    end

    local function backfillDefaults(modeTable, defaults)
        if type(modeTable) ~= "table" or type(defaults) ~= "table" then return end
        for key, value in pairs(defaults) do
            if modeTable[key] == nil then
                modeTable[key] = DF:DeepCopy(value)
            end
        end
    end







    if DF.MigrateContainerPositionRecords and type(DF.db) == "table" then
        local p, r = DF.db.party, DF.db.raid
        if (type(p) == "table" and p.position == nil) or (type(r) == "table" and r.position == nil) then
            DF.db._moverPositionRecordsV1 = nil
        end

        if (type(p) == "table" and (p.personalTargetedPosition == nil or p.targetedListPosition == nil))
            or (type(r) == "table" and r.personalTargetedPosition == nil) then
            DF.db._moverPositionRecordsV2 = nil
        end



        local function carriesLegacyMoverPrefs(m)
            if type(m) ~= "table" then return false end
            return m.gridSize ~= nil or m.snapToGrid ~= nil or m.pinnedSnapToGrid ~= nil
                or m.pinnedHideMover ~= nil or m.hideDragOverlay ~= nil
                or m.permanentMoverActionLeft == "RESET_POSITION"
                or m.permanentMoverActionRight == "RESET_POSITION"
                or m.permanentMoverActionShiftLeft == "RESET_POSITION"
                or m.permanentMoverActionShiftRight == "RESET_POSITION"
        end
        if carriesLegacyMoverPrefs(p) or carriesLegacyMoverPrefs(r) then
            DF.db._moverLegacyPrefsRemovedV1 = nil
        end



        DF:MigrateContainerPositionRecords()
    end

    backfillDefaults(DF.db and DF.db.party, DF.PartyDefaults)
    backfillDefaults(DF.db and DF.db.raid, DF.RaidDefaults)

    if DF.db then DF:ApplyProfileRootDefaults(DF._realProfile or DF.db) end













    local p = DF.db
    if type(p) == "table" then
        p._personalTsImportantBorderV1 = nil
        p._legacyTextOverrideCleanupV1 = nil
        p._designerLayoutCleanupV1 = nil
    end

    if DF.MigrateDesignerPresets then DF:MigrateDesignerPresets() end
    if DF.MigrateTargetedSpellImportantBorder then DF:MigrateTargetedSpellImportantBorder() end
    if DF.CorrectStrayMigratedHealthText then DF:CorrectStrayMigratedHealthText() end
    if DF.CleanupLegacyTextLayoutOverrides then DF:CleanupLegacyTextLayoutOverrides() end
    if DF.MigrateOORTextAlpha then DF:MigrateOORTextAlpha() end

    if DF.MigrateHealPredictionBelowAbsorb then DF:MigrateHealPredictionBelowAbsorb() end


    if DF.MigrateRaidCenterMode then DF:MigrateRaidCenterMode() end



    if DF.MigrateHealthColorStops then DF:MigrateHealthColorStops() end

    if DF.MigrateDispelRingInset then DF:MigrateDispelRingInset() end
    if DF.MigrateAbsorbClampMode then DF:MigrateAbsorbClampMode() end






    local SU = DF.SettingsUndo
    if SU then SU:Clear() end




    local adReset = DF.FlavorCorrection
        and DF.FlavorCorrection.AfterImport(DF.db, importData, adPresetsImported)
    local pruned = DF.FilterRegistry and DF.FilterRegistry._lastImportPruned or 0
    if DF.FilterRegistry then DF.FilterRegistry._lastImportPruned = nil end

    DF:FullProfileRefresh()
    DF:Say(L["Profile imported successfully!"])
    if adReset then
        DF:Say(L["Aura Designer settings in this import came from a different version of the game and were reset, because spell IDs differ between versions."])
    end
    if pruned > 0 then
        DF:Say(format(L["%d spell IDs that don't exist on WoW Forever were left out of the import."], pruned))
    end



    if DF.PromptReloadIfEnableFlagsChanged then
        DF:PromptReloadIfEnableFlagsChanged()
    end



    if DF.FireAPICallback then
        DF:FireAPICallback("OnProfileChanged", DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile)
    end

    return true
end





function DF:CheckProfileAutoSwitch()

    if not DandersFramesCharDB then return end
    if not DandersFramesCharDB.enableSpecSwitch then return end
    
    local specIndex = C_SpecializationInfo.GetSpecialization()
    if not specIndex then return end
    
    local profileName = DandersFramesCharDB.specProfiles and DandersFramesCharDB.specProfiles[specIndex]
    

    if profileName and profileName ~= "" and profileName ~= DF:GetCurrentProfile() then

        local profiles = DF:GetProfiles()
        local exists = false
        for _, p in ipairs(profiles) do 
            if p == profileName then 
                exists = true 
                break 
            end 
        end
        
        if exists then
            local L = DF.L
            DF:SetProfile(profileName)
            DF:Say(format(L["Auto-switched to profile: %s"], profileName))

        end
    end
end
