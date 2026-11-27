local _, DF = ...












local AutoProfilesUI = {}
DF.AutoProfilesUI = AutoProfilesUI

local L = DF.L
local format = string.format















local KEY_LABEL_OVERRIDES = {
    auraDesignerPreset = "Aura Designer Template",
    textDesignerPreset = "Text Designer Template",
}


local KEY_ACRONYMS = {
    oor = "OOR", bg = "BG", pvp = "PvP", ui = "UI", hp = "HP",
    dps = "DPS", afk = "AFK", cc = "CC", ad = "AD", td = "TD",
}

local keyLabelCache = {}

local function KeyLabel(key)
    if type(key) ~= "string" then return tostring(key) end
    local cached = keyLabelCache[key]
    if cached then return cached end

    local out
    local override = KEY_LABEL_OVERRIDES[key]
    if override then
        out = L[override] or override
    else

        local spaced = key:gsub("(%l)(%u)", "%1 %2"):gsub("(%a)(%d)", "%1 %2")
        local words = {}
        for w in spaced:gmatch("%S+") do
            words[#words + 1] = KEY_ACRONYMS[w:lower()] or (w:sub(1, 1):upper() .. w:sub(2))
        end
        out = table.concat(words, " ")
    end

    keyLabelCache[key] = out
    return out
end


local function DeepCopyValue(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = DeepCopyValue(v)
    end
    return copy
end





local CONTENT_TYPES = {}




local function RefreshContentTypes()
    local rebuilt = {
        {
            key = "instanced",
            title = L["Instanced / PvP"],
            description = L["Raids, battlegrounds (1-40)"],
            minRange = 1,
            maxRange = 40,
            isFixed = false,
        },
        {
            key = "mythic",
            title = L["Mythic"],
            description = L["20 players (fixed)"],
            minRange = 20,
            maxRange = 20,
            isFixed = true,
        },
        {
            key = "openWorld",
            title = L["Open World"],
            description = L["World bosses, outdoor raids (1-40)"],
            minRange = 1,
            maxRange = 40,
            isFixed = false,
        },
    }
    wipe(CONTENT_TYPES)
    for i = 1, #rebuilt do
        CONTENT_TYPES[i] = rebuilt[i]
    end
end

RefreshContentTypes()
DF:RegisterLocaleRefresh(RefreshContentTypes)







local function ParseTableKey(key)
    local tableName, index = key:match("^(.+)_(%d+)$")
    if tableName and index then
        return tableName, tonumber(index)
    end
    return nil, nil
end


local function ParsePinnedKey(key)
    local setIndex, setting = key:match("^pinned%.(%d+)%.(.+)$")
    if setIndex and setting then
        return tonumber(setIndex), setting
    end
    return nil, nil
end







local PINNED_OVERRIDABLE = {
    enabled = true,
}








local NON_OVERRIDABLE_KEYS = {
    raidLocked = true,
    locked = true,
}




local LAYOUT_POSITION_RECORDS = {
    { key = "position", xKey = "raidAnchorX", yKey = "raidAnchorY" },
    { key = "personalTargetedPosition", xKey = "personalTargetedSpellX", yKey = "personalTargetedSpellY" },
}







local GLOBAL_KEYS = {
    hideBlizzardPartyFrames = true,
    hideBlizzardRaidFrames = true,
    hideDefaultPlayerFrame = true,
    hideDefaultPlayerFrameRaidOnly = true,
    showBlizzardSideMenu = true,
    showMinimapButton = true,
    pixelPerfect = true,
    fontShadowOffsetX = true,
    fontShadowOffsetY = true,
    fontShadowColor = true,
}





local function IsKeyOverridable(key)
    local _, setting = ParsePinnedKey(key)
    if setting then
        return PINNED_OVERRIDABLE[setting] == true
    end
    if NON_OVERRIDABLE_KEYS[key] or GLOBAL_KEYS[key] then return false end
    return true
end












local function NormalizeLayoutPositionRecord(overrides, base, key, xKey, yKey)
    key, xKey, yKey = key or "position", xKey or "raidAnchorX", yKey or "raidAnchorY"
    local rec = overrides and overrides[key]
    if type(rec) ~= "table" or rec.anchor ~= nil or (rec.point or "CENTER") ~= "CENTER" then return end
    local ox, oy = overrides[xKey], overrides[yKey]
    if ox == nil and oy == nil then return end
    local ex = tonumber(ox) or tonumber(base and base[xKey])
    local ey = tonumber(oy) or tonumber(base and base[yKey])
    local rx, ry = tonumber(rec.x), tonumber(rec.y)
    if ex and ey and rx and ry and math.abs(rx - ex) < 0.001 and math.abs(ry - ey) < 0.001 then
        overrides[key] = nil
    end
end




function DF:StripGlobalLayoutOverrides(profile)
    if not (DF.ForEachRaidLayoutOverride and type(profile) == "table") then return end
    DF.ForEachRaidLayoutOverride(profile, function(holder)
        local o = holder and holder.overrides
        if type(o) == "table" then
            for key in pairs(GLOBAL_KEYS) do o[key] = nil end
        end
    end)
end










local OVERRIDE_TAB_MAP = {}

local function RefreshOverrideTabMap()
    OVERRIDE_TAB_MAP = {

    {"soloMode",            "display_visibility",   L["Visibility"]},
    {"showMinimapButton",   "display_visibility",   L["Visibility"]},
    {"restedIndicator",     "display_visibility",   L["Visibility"]},
    {"hidePlayerFrame",     "display_visibility",   L["Visibility"]},
    {"hideDefaultPlayerFrame", "display_visibility", L["Visibility"]},
    {"hideBlizzardPartyFrames", "display_visibility", L["Visibility"]},
    {"hideBlizzardRaidFrames", "display_visibility", L["Visibility"]},
    {"showBlizzardSideMenu", "display_visibility",  L["Visibility"]},
    {"tooltip",             "display_tooltips",     L["Tooltips"]},
    {"frameFade",           "display_fading",       L["Fading"]},
    {"rangeFade",           "display_fading",       L["Fading"]},
    {"oor",                 "display_fading",       L["Fading"]},
    {"dead",                "display_fading",       L["Fading"]},
    {"offline",             "display_fading",       L["Fading"]},
    {"fadeUnhealable",      "display_fading",       L["Fading"]},
    {"pet",                 "display_pets",         L["Pet Frames"]},

    {"fontShadow",          "general_fonts",        L["Fonts"]},
    {"groupLabel",          "general_labels",       L["Group Labels"]},
    {"raidTestFrameCount",  "general_frame",        L["Frame"]},
    {"raidUseGroups",       "general_frame",        L["Frame"]},
    {"raidGroupVisible",    "general_frame",        L["Frame"]},
    {"raidPlayerPerRow",    "general_frame",        L["Frame"]},
    {"raidFlat",            "general_frame",        L["Frame"]},
    {"frame",               "general_frame",        L["Frame"]},
    {"background",          "general_frame",        L["Frame"]},
    {"missingHealth",       "general_frame",        L["Frame"]},
    {"border",              "general_frame",        L["Frame"]},
    {"anchor",              "general_frame",        L["Frame"]},
    {"sort",                "general_sorting",      L["Sorting"]},
    {"selfPosition",        "general_sorting",      L["Sorting"]},
    {"rolePriority",        "general_sorting",      L["Sorting"]},
    {"classPriority",       "general_sorting",      L["Sorting"]},





    {"healthTexture",       "bars_health",          L["Health Bar"]},
    {"healthText",          "text_health",          L["Health Text"]},
    {"healthFont",          "text_health",          L["Health Text"]},
    {"health",              "bars_health",          L["Health Bar"]},
    {"classColor",          "bars_health",          L["Health Bar"]},
    {"smoothBars",          "bars_health",          L["Health Bar"]},
    {"resourceBar",         "bars_resource",        L["Resource Bar"]},
    {"absorbBar",           "bars_absorb",          L["Absorbs"]},
    {"healAbsorb",          "bars_absorb",          L["Absorbs"]},
    {"healPrediction",      "bars_healpred",        L["Heal Prediction"]},

    {"statusText",          "text_status",          L["Status Text"]},
    {"textDesigner",        "text_designer",        L["Text Designer"]},
    {"name",                "text_name",            L["Name Text"]},


    {"missingBuff",         "auras_missingbuffs",   L["Missing Buffs"]},
    {"defensiveIcon",       "auras_defensiveicon",  L["Defensive Icon"]},
    {"debuff",              "auras_debuffs",        L["Debuffs"]},
    {"buff",                "auras_buffs",          L["Buffs"]},
    {"dispel",              "auras_dispel",         L["Dispel Overlay"]},
    {"auraDesigner",        "auras_auradesigner",   L["Aura Designer"]},

    {"personalTargeted",    "indicators_personal_targeted", L["Personal Targeted"]},
    {"targetedList",        "indicators_targetedlist", L["Targeted List"]},




    {"targetedSpell",       "indicators_targetedspells", L["Targeted Spells"]},
    {"roleIcon",            "indicators_icons",     L["Icons"]},
    {"leaderIcon",          "indicators_icons",     L["Icons"]},
    {"raidTargetIcon",      "indicators_icons",     L["Icons"]},
    {"readyCheckIcon",      "indicators_icons",     L["Icons"]},
    {"pingIcon",            "indicators_icons",     L["Icons"]},
    {"summonIcon",          "indicators_icons",     L["Icons"]},
    {"resurrectionIcon",    "indicators_icons",     L["Icons"]},
    {"phasedIcon",          "indicators_icons",     L["Icons"]},
    {"afkIcon",             "indicators_icons",     L["Icons"]},
    {"vehicleIcon",         "indicators_icons",     L["Icons"]},
    {"raidRoleIcon",        "indicators_icons",     L["Icons"]},
    {"statusIconFont",      "indicators_icons",     L["Icons"]},
    {"selectionHighlight",  "indicators_highlights", L["Highlights"]},
    {"hoverHighlight",      "indicators_highlights", L["Highlights"]},
    {"aggroHighlight",      "indicators_highlights", L["Highlights"]},
    {"aggro",               "indicators_highlights", L["Highlights"]},

    {"pinned.",             "general_pinnedframes", L["Pinned Frames"]},
    }
end

RefreshOverrideTabMap()
DF:RegisterLocaleRefresh(RefreshOverrideTabMap)


local function GetOverrideTabId(key)

    local baseKey = key:match("^(.+)_%d+$") or key
    for _, entry in ipairs(OVERRIDE_TAB_MAP) do
        local prefix = entry[1]
        if baseKey:sub(1, #prefix) == prefix then
            return entry[2], entry[3]
        end
    end
    return nil, "Unknown"
end






















local LEGACY_TEXT_KEY_PREFIXES = {
    "nameText", "nameFont",
    "healthText", "healthFont",
    "statusText",
}
local LEGACY_TEXT_EXACT_KEYS = {
    showHealthText = true,
    nameColorClass = true,
}
local function IsLegacyTextOverrideKey(key)
    if type(key) ~= "string" then return false end

    local baseKey = key:match("^(.+)_%d+$") or key
    if LEGACY_TEXT_EXACT_KEYS[baseKey] then return true end
    for _, prefix in ipairs(LEGACY_TEXT_KEY_PREFIXES) do
        local n = #prefix
        if baseKey:sub(1, n) == prefix then
            local nextChar = baseKey:sub(n + 1, n + 1)
            if nextChar == "" or nextChar:match("^[%u%d]") then
                return true
            end
        end
    end
    return false
end

local function RaidTextMigrated()




    if DF.GetTextDesignerPresets then
        if DF.GetModeTextDesigner then
            local td = DF:GetModeTextDesigner("raid")
            if type(td) == "table" and td.migratedFromLegacy == true then return true end
        end
        local lib = DF:GetTextDesignerPresets()
        local raidPreset = lib and lib["Raid"]
        return type(raidPreset) == "table" and raidPreset.migratedFromLegacy == true
    end
    local rdb = DF.GetRaidDB and DF:GetRaidDB()
    local td = rdb and rdb.textDesigner
    return type(td) == "table" and td.migratedFromLegacy == true
end

function DF:CleanupLegacyTextLayoutOverrides()
    local prof = DF._realProfile or DF.db
    if not prof or prof._legacyTextOverrideCleanupV1 then return end
    local autoDb = prof.raidAutoProfiles
    if type(autoDb) ~= "table" then return end


    if not RaidTextMigrated() then return end

    local function stripLayout(layout)
        local ov = layout and layout.overrides
        if type(ov) ~= "table" then return end
        local toStrip
        for key in pairs(ov) do
            if IsLegacyTextOverrideKey(key) then
                toStrip = toStrip or {}
                toStrip[#toStrip + 1] = key
            end
        end
        if toStrip then for _, key in ipairs(toStrip) do ov[key] = nil end end
    end

    for _, ctKey in ipairs({ "instanced", "openWorld" }) do
        local ct = autoDb[ctKey]
        if type(ct) == "table" and type(ct.profiles) == "table" then
            for _, layout in pairs(ct.profiles) do stripLayout(layout) end
        end
    end
    if type(autoDb.mythic) == "table" then stripLayout(autoDb.mythic.profile) end

    prof._legacyTextOverrideCleanupV1 = true
end


local function GroupOverridesByTab(overrides)





    local wholeTableKeys = {}
    for key, val in pairs(overrides) do
        if type(val) == "table" then wholeTableKeys[key] = true end
    end
    local groups = {}
    local unknownKeys = {}
    for key, _ in pairs(overrides) do
        local base = key:match("^(.+)_%d+$")
        if base and wholeTableKeys[base] then

        else
            local tabId, tabLabel = GetOverrideTabId(key)
            if tabId then
                if not groups[tabId] then
                    groups[tabId] = { tabLabel = tabLabel, keys = {} }
                end
                tinsert(groups[tabId].keys, key)
            else
                tinsert(unknownKeys, key)
            end
        end
    end
    return groups, unknownKeys
end





local function CountDisplayedOverrides(overrides)
    if not overrides then return 0 end
    local groups, unknownKeys = GroupOverridesByTab(overrides)
    local n = #unknownKeys
    for _, group in pairs(groups) do n = n + #group.keys end
    return n
end


local function OverrideDeepEqual(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not OverrideDeepEqual(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end










local function WalkOverrideDiff(ovr, glob, prefix, indent, depth, maxDepth, budget, emit)

    local function disp(k)
        local ov = ovr[k]
        if type(ov) == "table" and ov.contentType and DF.TextDesigner and DF.TextDesigner.ElementDisplayName then
            return DF.TextDesigner.ElementDisplayName(ov) or tostring(k)
        end
        return tostring(k)
    end


    local diff = {}
    for k in pairs(ovr) do
        local gv = (type(glob) == "table") and glob[k] or nil
        if not OverrideDeepEqual(ovr[k], gv) then diff[#diff + 1] = k end
    end
    table.sort(diff, function(a, b) return tostring(a) < tostring(b) end)



    if #diff == 1 and depth < maxDepth then
        local k = diff[1]
        local ov = ovr[k]
        if type(ov) == "table" and not (ov.r and ov.g and ov.b) then
            local newPrefix = (prefix == "") and disp(k) or (prefix .. " > " .. disp(k))
            local gv = (type(glob) == "table") and glob[k] or nil
            return WalkOverrideDiff(ov, gv, newPrefix, indent, depth + 1, maxDepth, budget, emit)
        end
    end


    if prefix ~= "" then
        emit(indent, prefix, nil)
        indent = indent .. "  "
    end
    for _, k in ipairs(diff) do
        if budget.n and budget.n <= 0 then emit(indent, "…", nil) return end
        local ov = ovr[k]
        local gv = (type(glob) == "table") and glob[k] or nil
        if type(ov) == "table" and not (ov.r and ov.g and ov.b) then
            if depth >= maxDepth then
                emit(indent, disp(k), "{…}")
                if budget.n then budget.n = budget.n - 1 end
            else

                WalkOverrideDiff(ov, gv, disp(k), indent, depth + 1, maxDepth, budget, emit)
            end
        else
            local dv
            if type(ov) == "table" then dv = string.format("(%.2f, %.2f, %.2f)", ov.r, ov.g, ov.b)
            elseif type(ov) == "boolean" then dv = ov and "true" or "false"
            else dv = tostring(ov) end
            emit(indent, disp(k), dv)
            if budget.n then budget.n = budget.n - 1 end
        end
    end
end



local function GetRaidValue(key)
    local realRaid = DF._realRaidDB or (DF.db and DF.db.raid)
    if not realRaid then return nil end


    local setIndex, setting = ParsePinnedKey(key)
    if setIndex and setting then
        local pf = realRaid.pinnedFrames
        local sets = pf and pf.sets
        if sets and sets[setIndex] then
            return sets[setIndex][setting]
        end
        return nil
    end


    local tableName, index = ParseTableKey(key)
    if tableName and index then
        local tbl = realRaid[tableName]
        if type(tbl) == "table" then
            return tbl[index]
        end
        return nil
    end


    return realRaid[key]
end









local function DeepReplaceInPlace(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" then
            DeepReplaceInPlace(dst[k], v)
        else
            dst[k] = v
        end
    end
    for k in pairs(dst) do
        if src[k] == nil then dst[k] = nil end
    end
end



local function SetRaidValue(key, value)
    local realRaid = DF._realRaidDB or (DF.db and DF.db.raid)
    if not realRaid then return end


    local setIndex, setting = ParsePinnedKey(key)
    if setIndex and setting then
        local pf = realRaid.pinnedFrames
        local sets = pf and pf.sets
        if sets and sets[setIndex] then
            sets[setIndex][setting] = value
        end
        return
    end


    local tableName, index = ParseTableKey(key)
    if tableName and index then
        local tbl = realRaid[tableName]
        if type(tbl) == "table" then
            tbl[index] = value
        end
    else



        local existing = realRaid[key]
        if type(existing) == "table" and type(value) == "table" then
            DeepReplaceInPlace(existing, value)
        else
            realRaid[key] = value
        end
    end
end



local function GetSnapshotValue(snapshot, key)
    if not snapshot then return nil, false end
    

    if snapshot[key] ~= nil then
        return snapshot[key], true
    end
    

    local tableName, index = ParseTableKey(key)
    if tableName and index and type(snapshot[tableName]) == "table" then
        return snapshot[tableName][index], true
    end
    
    return nil, false
end



local function FindMatchingProfile(contentKey, raidSize)
    local autoDb = DF.db and DF.db.raidAutoProfiles
    if not autoDb then return nil end

    local ct = autoDb[contentKey]
    if not ct or not ct.profiles then return nil end

    for _, profile in ipairs(ct.profiles) do
        if raidSize >= profile.min and raidSize <= profile.max then
            DF:Debug("AUTOPROFILE", "FindMatchingProfile: matched \"%s\" for %s (size %d, range %d-%d)", profile.name or "?", contentKey, raidSize, profile.min, profile.max)
            return profile
        end
    end

    if DF:DebugActive("AUTOPROFILE") then
        DF:Debug("AUTOPROFILE", "FindMatchingProfile: no match for %s (size %d, %d profiles checked)", contentKey, raidSize, #ct.profiles)
    end
    return nil
end


function AutoProfilesUI:InitDefaults()
    if not DF.db.raidAutoProfiles then
        DF.db.raidAutoProfiles = {
            enabled = false,
            howItWorksCollapsed = false,
            instanced = { profiles = {} },
            mythic = { profile = nil },
            openWorld = { profiles = {} }
        }
    end

    if DF.db.raidAutoProfiles.howItWorksCollapsed == nil then
        DF.db.raidAutoProfiles.howItWorksCollapsed = false
    end











    local ap = DF.db.raidAutoProfiles
    if type(ap.instanced) ~= "table" then ap.instanced = { profiles = {} } end
    if type(ap.openWorld) ~= "table" then ap.openWorld = { profiles = {} } end
    if type(ap.mythic) ~= "table" then ap.mythic = {} end
    if type(ap.instanced.profiles) ~= "table" then ap.instanced.profiles = {} end
    if type(ap.openWorld.profiles) ~= "table" then ap.openWorld.profiles = {} end






    local ap = DF.db.raidAutoProfiles
    if not ap.nonOverridableCleanupDone then
        local function cleanOverrides(profile)
            if profile and profile.overrides then
                for key in pairs(NON_OVERRIDABLE_KEYS) do
                    profile.overrides[key] = nil
                end
            end
        end
        if ap.mythic then cleanOverrides(ap.mythic.profile) end
        for _, ct in ipairs({ "instanced", "openWorld" }) do
            if ap[ct] and ap[ct].profiles then
                for _, p in ipairs(ap[ct].profiles) do cleanOverrides(p) end
            end
        end
        ap.nonOverridableCleanupDone = true
    end
end


function AutoProfilesUI:GetProfiles(contentKey)
    self:InitDefaults()
    if contentKey == "mythic" then
        local profile = DF.db.raidAutoProfiles.mythic.profile
        return profile and {profile} or {}
    else
        return DF.db.raidAutoProfiles[contentKey].profiles or {}
    end
end


function AutoProfilesUI:CheckRangeOverlap(contentKey, min, max, excludeIndex)
    local profiles = self:GetProfiles(contentKey)
    for i, p in ipairs(profiles) do
        if i ~= excludeIndex then
            if min <= p.max and max >= p.min then
                return p
            end
        end
    end
    return nil
end


function AutoProfilesUI:CreateProfile(contentKey, name, min, max)
    self:InitDefaults()
    if DF:DebugActive("AUTOPROFILE") then
        DF:Debug("AUTOPROFILE", "CreateProfile: contentKey=%s name=\"%s\" min=%s max=%s", contentKey, name or "?", tostring(min), tostring(max))
    end

    if contentKey == "mythic" then
        DF.db.raidAutoProfiles.mythic.profile = {
            name = name or "Mythic Setup",
            overrides = {}
        }
        DF:Debug("AUTOPROFILE", "CreateProfile: mythic layout created")
        return true
    end


    local profiles = DF.db.raidAutoProfiles[contentKey].profiles
    for _, p in ipairs(profiles) do
        if p.name:lower() == name:lower() then
            DF:DebugWarn("AUTOPROFILE", "CreateProfile: name conflict with \"%s\"", name)
            return false, L["Name already exists"]
        end
    end


    local overlap = self:CheckRangeOverlap(contentKey, min, max)
    if overlap then
        return false, format(L["Overlaps with \"%s\""], overlap.name)
    end
    

    table.insert(profiles, {
        name = name,
        min = min,
        max = max,
        overrides = {}
    })
    

    table.sort(profiles, function(a, b) return a.min < b.min end)
    
    return true
end


function AutoProfilesUI:DeleteProfile(contentKey, index)
    self:InitDefaults()


    local deletedProfile
    if contentKey == "mythic" then
        deletedProfile = DF.db.raidAutoProfiles.mythic.profile
        DF.db.raidAutoProfiles.mythic.profile = nil
    else
        local profiles = DF.db.raidAutoProfiles[contentKey].profiles
        if profiles[index] then
            deletedProfile = profiles[index]
            table.remove(profiles, index)
        else
            if DF:DebugActive("AUTOPROFILE") then
                DF:DebugWarn("AUTOPROFILE", "DeleteProfile: index %s not found in %s", tostring(index), contentKey)
            end
            return false
        end
    end

    DF:Debug("AUTOPROFILE", "DeleteProfile: removed \"%s\" from %s", deletedProfile and deletedProfile.name or "?", contentKey)


    if deletedProfile and self.activeRuntimeProfile == deletedProfile then
        DF:Debug("AUTOPROFILE", "DeleteProfile: deleted layout was active, deactivating overlay")
        DF.raidOverrides = nil
        self.activeRuntimeProfile = nil
        self.activeRuntimeContentKey = nil
        if DF.FullProfileRefresh then
            DF:FullProfileRefresh()
        end
        DF:Say(L["Auto-profile deactivated (profile deleted)"])
    end

    return true
end


function AutoProfilesUI:UpdateProfileRange(contentKey, index, newMin, newMax)
    self:InitDefaults()
    if DF:DebugActive("AUTOPROFILE") then
        DF:Debug("AUTOPROFILE", "UpdateProfileRange: %s index=%s newMin=%d newMax=%d", contentKey, tostring(index), newMin, newMax)
    end

    if contentKey == "mythic" then
        return false, L["Mythic has fixed range"]
    end

    local profiles = DF.db.raidAutoProfiles[contentKey].profiles
    if not profiles[index] then
        return false, L["Profile not found"]
    end


    local overlap = self:CheckRangeOverlap(contentKey, newMin, newMax, index)
    if overlap then
        DF:DebugWarn("AUTOPROFILE", "UpdateProfileRange: overlap with \"%s\" (%d-%d)", overlap.name, overlap.min, overlap.max)
        return false, format(L["Overlaps with \"%s\""], overlap.name)
    end

    local oldMin, oldMax = profiles[index].min, profiles[index].max
    profiles[index].min = newMin
    profiles[index].max = newMax
    DF:Debug("AUTOPROFILE", "UpdateProfileRange: \"%s\" range %d-%d -> %d-%d", profiles[index].name or "?", oldMin, oldMax, newMin, newMax)


    table.sort(profiles, function(a, b) return a.min < b.min end)

    return true
end









function AutoProfilesUI:RenameProfile(contentKey, index, newName)
    self:InitDefaults()
    newName = type(newName) == "string" and strtrim(newName) or ""
    if newName == "" then
        return false, L["Enter a profile name"]
    end


    local profile
    if contentKey == "mythic" then
        profile = DF.db.raidAutoProfiles.mythic and DF.db.raidAutoProfiles.mythic.profile
    else
        local profiles = DF.db.raidAutoProfiles[contentKey]
            and DF.db.raidAutoProfiles[contentKey].profiles
        profile = profiles and profiles[index]
        if profile then
            for i, p in ipairs(profiles) do
                if i ~= index and p.name and p.name:lower() == newName:lower() then
                    DF:DebugWarn("AUTOPROFILE", "RenameProfile: name conflict with \"%s\"", p.name)
                    return false, L["Name already exists"]
                end
            end
        end
    end
    if not profile then
        return false, L["Profile not found"]
    end

    local oldName = profile.name
    if oldName == newName then return true end
    profile.name = newName
    if DF:DebugActive("AUTOPROFILE") then
        DF:Debug("AUTOPROFILE", "RenameProfile: \"%s\" -> \"%s\"", tostring(oldName), newName)
    end
    return true
end






AutoProfilesUI.editingProfile = nil
AutoProfilesUI.editingContentType = nil
AutoProfilesUI.editingProfileIndex = nil
AutoProfilesUI.globalSnapshot = nil


AutoProfilesUI.activeRuntimeProfile = nil
AutoProfilesUI.activeRuntimeContentKey = nil
AutoProfilesUI.pendingAutoProfileEval = false

function AutoProfilesUI:IsEditing()
    return self.editingProfile ~= nil
end




function AutoProfilesUI:IsLayoutActive()
    return self.activeRuntimeProfile ~= nil
end

function AutoProfilesUI:GetActiveLayoutName()
    return self.activeRuntimeProfile and self.activeRuntimeProfile.name or nil
end

function AutoProfilesUI:EnterEditing(contentType, profileIndex)
    if DF:DebugActive("AUTOPROFILE") then
        DF:Debug("AUTOPROFILE", "EnterEditing: contentType=%s profileIndex=%s", contentType, tostring(profileIndex))
    end









    do
        local apDb = DF.db.raidAutoProfiles
        local requested
        if contentType == "mythic" then
            requested = apDb.mythic and apDb.mythic.profile
        else
            local profiles = apDb[contentType] and apDb[contentType].profiles
            requested = profiles and profiles[profileIndex]
        end
        if requested and self.activeRuntimeProfile ~= requested
            and (self.activeRuntimeProfile ~= nil or IsInRaid()) then
            DF:DebugWarn("AUTOPROFILE", "EnterEditing: refused — only the active layout is editable in a raid group")





            local msg
            if self.activeRuntimeProfile then
                msg = (L["Only the active layout can be edited\nwhile auto layouts are running."] or ""):gsub("\n", " ")
            else
                msg = L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."]
            end
            DF:Say((msg or ""))
            local GUI = DF.GUI
            if GUI and GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
            return false, "Blocked: live raid frames"
        end
    end








    do
        local GUI = DF.GUI
        if GUI and GUI.SelectedMode ~= "raid" and GUI.SelectModule then
            GUI:SelectModule("group", "raid")
            if GUI.SelectedMode ~= "raid" then
                DF:DebugWarn("AUTOPROFILE", "EnterEditing: could not switch to Raid first")
                return false, "Not in Raid mode"
            end
        end
    end



    if self.activeRuntimeProfile then
        DF:Debug("AUTOPROFILE", "EnterEditing: clearing active runtime overlay before snapshot")
        DF.raidOverrides = nil
        self.activeRuntimeProfile = nil
        self.activeRuntimeContentKey = nil
    end

    local autoDb = DF.db.raidAutoProfiles

    if contentType == "mythic" then
        self.editingProfile = autoDb.mythic.profile
        self.editingProfileIndex = nil
    else
        local profiles = autoDb[contentType] and autoDb[contentType].profiles
        if profiles and profiles[profileIndex] then
            self.editingProfile = profiles[profileIndex]
            self.editingProfileIndex = profileIndex
        else
            if DF:DebugActive("AUTOPROFILE") then
                DF:DebugWarn("AUTOPROFILE", "EnterEditing: profile not found at index %s", tostring(profileIndex))
            end
            return false, "Profile not found"
        end
    end
    
    self.editingContentType = contentType
    DF:Debug("AUTOPROFILE", "EnterEditing: editing \"%s\" (%s)", self.editingProfile.name or "?", contentType)




    self.globalSnapshot = {}
    for key, value in pairs(DF._realRaidDB) do
        self.globalSnapshot[key] = DeepCopyValue(value)
    end







    self.globalSnapshotOwner = DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile or "Default"









    local PINNED_DEFAULTS = {
        enabled = false,
    }
    local pinnedFrames = DF._realRaidDB and DF._realRaidDB.pinnedFrames
    if pinnedFrames and pinnedFrames.sets then
        for setIdx, set in pairs(pinnedFrames.sets) do
            for setting, _ in pairs(PINNED_OVERRIDABLE) do
                local value = set[setting]

                if value == nil then
                    value = PINNED_DEFAULTS[setting]
                    set[setting] = DeepCopyValue(value)
                    value = set[setting]
                end
                local snapKey = "pinned." .. setIdx .. "." .. setting
                self.globalSnapshot[snapKey] = DeepCopyValue(value)
            end
        end
    end
    











    local recoveryKeys, recoveryValues = {}, {}
    for key, value in pairs(self.globalSnapshot) do
        recoveryKeys[#recoveryKeys + 1] = key
        recoveryValues[key] = value
    end
    DF.db.raidAutoEditingRecovery = {
        contentType = contentType,
        profileIndex = profileIndex,
        snapshotKeys = recoveryKeys,


        snapshotValues = recoveryValues,
    }







    local overrideCount = 0
    if self.editingProfile.overrides then
        for key, value in pairs(self.editingProfile.overrides) do
            if key == "pinnedFrames" then
                DF:DebugWarn("AUTOPROFILE", "EnterEditing: skipping stale pinnedFrames direct override key")
            elseif not IsKeyOverridable(key) then


                DF:DebugWarn("AUTOPROFILE", "EnterEditing: skipping non-overridable override \"%s\"", key)
            else
                SetRaidValue(key, DeepCopyValue(value))
                overrideCount = overrideCount + 1
            end
        end
    end
    DF:Debug("AUTOPROFILE", "EnterEditing: applied %d overrides for live preview", overrideCount)




    do
        local ov = self.editingProfile.overrides
        for _, r in ipairs(LAYOUT_POSITION_RECORDS) do
            if ov and ov[r.key] == nil and (ov[r.xKey] ~= nil or ov[r.yKey] ~= nil) then
                SetRaidValue(r.key, {
                    point = "CENTER",
                    x = tonumber(GetRaidValue(r.xKey)) or 0,
                    y = tonumber(GetRaidValue(r.yKey)) or 0,
                })
            end
        end
    end


















    if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end









    if DF.PinnedFrames and IsInRaid() then
        local pf = DF.db.raid and DF.db.raid.pinnedFrames
        for i = 1, DF.PinnedFrames.MAX_SETS do
            local setEnabled = pf and pf.sets and pf.sets[i] and pf.sets[i].enabled
            DF.PinnedFrames:SetEnabled(i, setEnabled or false)
            DF.PinnedFrames:ApplyLayoutSettings(i)
            DF.PinnedFrames:ResizeContainer(i)
            DF.PinnedFrames:UpdateHeaderNameList(i)
        end
    elseif DF.PinnedFrames and DF.raidTestMode then
        DF.PinnedFrames:ExitTestMode()
        DF.PinnedFrames:EnterTestMode()
    end







    if DF.raidTestMode then
        if DF.PositionTestRaidContainer then
            DF:PositionTestRaidContainer()
        end
        if DF.RefreshTestFramesWithLayout then
            DF:RefreshTestFramesWithLayout()
        end
    end


    self:RefreshEditingUI()
    


    self.suppressHintDismiss = true
    local GUI = DF.GUI




    if GUI and GUI.InvalidateAllPages then GUI:InvalidateAllPages() end
    if GUI and GUI.SelectTab then
        GUI.SelectTab("general_frame")
    end
    self.suppressHintDismiss = false


    self:ShowSidebarHint()


    self:RefreshTabOverrideStars()

    return true
end


local function DeepCompare(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do
        if not DeepCompare(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

function AutoProfilesUI:ExitEditing(skipUIUpdates)
    if DF:DebugActive("AUTOPROFILE") then
        DF:Debug("AUTOPROFILE", "ExitEditing: profile=\"%s\" skipUIUpdates=%s", self.editingProfile and self.editingProfile.name or "?", tostring(skipUIUpdates))
    end













    local snapOwner = self.globalSnapshotOwner
    local liveOwner = DandersFramesDB_v2 and DandersFramesDB_v2.currentProfile or "Default"
    if self.globalSnapshot and snapOwner and snapOwner ~= liveOwner then
        if DF:DebugActive("AUTOPROFILE") then
            DF:DebugWarn("AUTOPROFILE", "ExitEditing: profile changed during editing (%s -> %s); abandoning the diff rather than writing one profile's values into another", tostring(snapOwner), tostring(liveOwner))
        end









        self.editingProfile = nil
        self.globalSnapshot = nil
        self.globalSnapshotOwner = nil
    end

    if self.editingProfile and self.globalSnapshot then
        if not self.editingProfile.overrides then
            self.editingProfile.overrides = {}
        end
        local overrides = self.editingProfile.overrides
        local autoStored, autoCleaned = 0, 0

        for key, snapshotVal in pairs(self.globalSnapshot) do





            if key == "pinnedFrames" then

                if overrides[key] ~= nil then
                    overrides[key] = nil
                    autoCleaned = autoCleaned + 1
                    DF:DebugWarn("AUTOPROFILE", "ExitEditing: removed stale pinnedFrames direct override key")
                end
            elseif not IsKeyOverridable(key) then


                if GLOBAL_KEYS[key] then
                    self.globalSnapshot[key] = DeepCopyValue(GetRaidValue(key))
                end


                if overrides[key] ~= nil then
                    overrides[key] = nil
                    autoCleaned = autoCleaned + 1
                    DF:DebugWarn("AUTOPROFILE", "ExitEditing: removed non-overridable override \"%s\"", key)
                end
            else
                local currentVal = GetRaidValue(key)
                local matches = DeepCompare(snapshotVal, currentVal)






                local hasFlatSiblings = false
                if type(currentVal) == "table" then
                    for ok in pairs(overrides) do
                        if ok:match("^(.+)_%d+$") == key then hasFlatSiblings = true break end
                    end
                end

                if hasFlatSiblings then


                    if overrides[key] ~= nil then
                        overrides[key] = nil
                        autoCleaned = autoCleaned + 1
                        DF:DebugWarn("AUTOPROFILE", "ExitEditing: removed redundant whole-table override \"%s\" (tracked via flat keys)", key)
                    end
                elseif not matches then

                    if overrides[key] == nil or not DeepCompare(overrides[key], currentVal) then
                        overrides[key] = DeepCopyValue(currentVal)
                        autoStored = autoStored + 1
                    end
                elseif matches and overrides[key] ~= nil
                    and key ~= "textDesignerPreset" and key ~= "auraDesignerPreset" then






                    overrides[key] = nil
                    autoCleaned = autoCleaned + 1
                end
            end
        end

        for _, r in ipairs(LAYOUT_POSITION_RECORDS) do
            NormalizeLayoutPositionRecord(overrides, self.globalSnapshot, r.key, r.xKey, r.yKey)
        end


        local orphansRemoved = 0
        for key in pairs(DF._realRaidDB) do
            if self.globalSnapshot[key] == nil and not overrides[key] and not GLOBAL_KEYS[key] then
                DF._realRaidDB[key] = nil
                orphansRemoved = orphansRemoved + 1
            end
        end

        local totalOverrides = 0
        for _ in pairs(overrides) do totalOverrides = totalOverrides + 1 end
        DF:Debug("AUTOPROFILE", "ExitEditing: diff scan — autoStored=%d autoCleaned=%d orphansRemoved=%d totalOverrides=%d", autoStored, autoCleaned, orphansRemoved, totalOverrides)
    end
    


    if self.globalSnapshot then
        for key, originalValue in pairs(self.globalSnapshot) do
            SetRaidValue(key, DeepCopyValue(originalValue))
        end
    end
    
    self.editingProfile = nil
    self.editingContentType = nil
    self.editingProfileIndex = nil
    self.globalSnapshot = nil


    self.globalSnapshotOwner = nil


    if DF.db then
        DF.db.raidAutoEditingRecovery = nil
    end


    self:HideSidebarHint()


    self:RefreshTabOverrideStars()










    AutoProfilesUI:EvaluateAndApply()


    if DF.UpdateAll then DF:UpdateAll() end







    if DF.raidTestMode then
        if DF.PositionTestRaidContainer then
            DF:PositionTestRaidContainer()
        end
        if DF.RefreshTestFramesWithLayout then
            DF:RefreshTestFramesWithLayout()
        end
    elseif DF.testMode and DF.RefreshTestFramesWithLayout then
        DF:RefreshTestFramesWithLayout()
    end
    



    if DF.PinnedFrames and IsInRaid() then
        local pf = DF.db.raid and DF.db.raid.pinnedFrames
        for i = 1, DF.PinnedFrames.MAX_SETS do

            local setEnabled = pf and pf.sets and pf.sets[i] and pf.sets[i].enabled
            DF.PinnedFrames:SetEnabled(i, setEnabled or false)
            DF.PinnedFrames:ApplyLayoutSettings(i)
            DF.PinnedFrames:ResizeContainer(i)
            DF.PinnedFrames:UpdateHeaderNameList(i)
        end
    elseif DF.PinnedFrames and DF.raidTestMode then
        DF.PinnedFrames:ExitTestMode()
        DF.PinnedFrames:EnterTestMode()
    end
    

    self:RefreshEditingUI()


    if skipUIUpdates then return end


    local GUI = DF.GUI


    if GUI and GUI.InvalidateAllPages then GUI:InvalidateAllPages() end
    if GUI and GUI.SelectTab then
        GUI.SelectTab("profiles_auto")
    end
end

function AutoProfilesUI:GetEditingInfo()
    if not self:IsEditing() then return nil end
    
    local profile = self.editingProfile
    local contentType = self.editingContentType
    

    local contentName = "Unknown"
    for _, ct in ipairs(CONTENT_TYPES) do
        if ct.key == contentType then
            contentName = ct.title
            break
        end
    end
    

    local rangeText
    if contentType == "mythic" then
        rangeText = L["20 players (fixed)"]
    else
        rangeText = format(L["%d-%d players"], profile.min, profile.max)
    end
    

    local overrideCount = 0
    if profile.overrides then
        for _ in pairs(profile.overrides) do
            overrideCount = overrideCount + 1
        end
    end
    
    return {
        name = profile.name or L["Unnamed"],
        contentType = contentType,
        contentName = contentName,
        rangeText = rangeText,
        overrideCount = overrideCount,
    }
end





function AutoProfilesUI:SetProfileSetting(key, value)
    if not self.editingProfile then return false end




    if not IsKeyOverridable(key) then
        if self.editingProfile.overrides then
            self.editingProfile.overrides[key] = nil
        end
        return false
    end


    if not self.editingProfile.overrides then
        self.editingProfile.overrides = {}
    end











    local globalValue, found = GetSnapshotValue(self.globalSnapshot, key)
    if not found then
        local newValue = value
        if newValue ~= nil then
            self.editingProfile.overrides[key] = DeepCopyValue(newValue)
            DF:Debug("AUTOPROFILE", "SetProfileSetting: %s absent from snapshot -- stored as an override (no global to compare against)", key)
            return true
        end
        globalValue = GetRaidValue(key)
    end


    local valuesMatch = DeepCompare(value, globalValue)

    if valuesMatch then

        self.editingProfile.overrides[key] = nil
        DF:Debug("AUTOPROFILE", "SetProfileSetting: %s matches global, override removed", key)
    else

        self.editingProfile.overrides[key] = DeepCopyValue(value)
        if DF:DebugActive("AUTOPROFILE") then
            DF:Debug("AUTOPROFILE", "SetProfileSetting: %s overridden (value=%s)", key, tostring(value))
        end
    end


    self:RefreshTabOverrideStars()

    return true
end


function AutoProfilesUI:ResetProfileSetting(key)
    if not self.editingProfile then return false end
    DF:Debug("AUTOPROFILE", "ResetProfileSetting: %s — restoring to global", key)

    if self.editingProfile.overrides then
        self.editingProfile.overrides[key] = nil
    end
    














    SetRaidValue(key, self:GetGlobalValue(key))


    self:RefreshTabOverrideStars()

    return true
end





















local GROW_INVERSE = { HORIZONTAL = "VERTICAL", VERTICAL = "HORIZONTAL" }





function AutoProfilesUI:GrowDirectionModesDiffer()
    local profileGroups = GetRaidValue("raidUseGroups") and true or false
    local globalGroups  = self:GetGlobalValue("raidUseGroups") and true or false
    return profileGroups ~= globalGroups
end



function AutoProfilesUI:GetGlobalValue(key)

    local snapshotVal, found = GetSnapshotValue(self.globalSnapshot, key)
    local value
    if found then
        value = DeepCopyValue(snapshotVal)
    else
        value = GetRaidValue(key)
    end

    if key == "growDirection" and GROW_INVERSE[value] and self:GrowDirectionModesDiffer() then
        return GROW_INVERSE[value]
    end
    return value
end


function AutoProfilesUI:IsSettingOverridden(key)
    if not IsKeyOverridable(key) then return false end
    if not self.editingProfile or not self.editingProfile.overrides then
        return false
    end
    if self.editingProfile.overrides[key] == nil then return false end





    if key == "growDirection" then
        return GetRaidValue(key) ~= self:GetGlobalValue(key)
    end
    return true
end






function AutoProfilesUI:IsPinnedSettingOverridable(setting)
    return PINNED_OVERRIDABLE[setting] == true
end



function AutoProfilesUI:GetActiveProfile()
    local autoDb = DF.db.raidAutoProfiles
    if not autoDb or not autoDb.enabled then
        DF:Debug("AUTOPROFILE", "GetActiveProfile: disabled or no autoDb")
        return nil
    end


    if not IsInRaid() then
        DF:Debug("AUTOPROFILE", "GetActiveProfile: not in raid")
        return nil
    end


    local contentType = DF:GetContentType()
    if not contentType then
        DF:Debug("AUTOPROFILE", "GetActiveProfile: no content type detected")
        return nil
    end

    local raidSize = GetNumGroupMembers()
    DF:Debug("AUTOPROFILE", "GetActiveProfile: contentType=%s raidSize=%d", contentType, raidSize)


    if contentType == "mythic" then
        local mythicProfile = autoDb.mythic and autoDb.mythic.profile
        if mythicProfile then
            DF:Debug("AUTOPROFILE", "GetActiveProfile: matched mythic layout \"%s\"", mythicProfile.name or "?")
            return mythicProfile, "mythic"
        end
        DF:Debug("AUTOPROFILE", "GetActiveProfile: mythic content but no layout configured")
        return nil
    end
    


    local profileKey
    if contentType == "instanced" or contentType == "battleground" then
        profileKey = "instanced"
    elseif contentType == "openWorld" then
        profileKey = "openWorld"
    else
        DF:Debug("AUTOPROFILE", "GetActiveProfile: unmapped content type \"%s\", no layout", contentType)
        return nil
    end


    local profile = FindMatchingProfile(profileKey, raidSize)
    if profile then
        return profile, profileKey
    end

    DF:Debug("AUTOPROFILE", "GetActiveProfile: no matching range for %s (size %d)", profileKey, raidSize)
    return nil
end








local function GetContentDisplayName(contentKey)
    if contentKey == "mythic" then return L["Mythic"]
    elseif contentKey == "instanced" then return L["Instanced/PvP"]
    elseif contentKey == "openWorld" then return L["Open World"]
    end
    return contentKey or L["Unknown"]
end


function AutoProfilesUI:ApplyRuntimeProfile(profile, contentKey)
    if not profile or not profile.overrides then return end
    DF:Debug("AUTOPROFILE", "ApplyRuntimeProfile: \"%s\" (%s)", profile.name or "?", contentKey)



    local tableGroups = {}
    local pinnedGroups = {}
    local simpleKeys = {}

    for key, value in pairs(profile.overrides) do



        if not IsKeyOverridable(key) then

        else
            local setIndex, setting = ParsePinnedKey(key)
            if setIndex and setting then
                if not pinnedGroups[setIndex] then pinnedGroups[setIndex] = {} end
                pinnedGroups[setIndex][setting] = value
            else
                local tableName, index = ParseTableKey(key)
                if tableName and index then
                    if not tableGroups[tableName] then tableGroups[tableName] = {} end
                    tableGroups[tableName][index] = value
                else
                    simpleKeys[key] = value
                end
            end
        end
    end


    local overlay = {}


    for key, value in pairs(simpleKeys) do
        overlay[key] = DeepCopyValue(value)
    end






















    for tableName, indices in pairs(tableGroups) do
        local realParent = DF._realRaidDB[tableName]
        local view = {}
        for index, value in pairs(indices) do
            view[index] = DeepCopyValue(value)
        end
        if type(realParent) == "table" then
            overlay[tableName] = setmetatable(view, {
                __index = realParent,
                __newindex = function(_, key, value)
                    realParent[key] = value
                end,
            })
        else

            overlay[tableName] = view
        end
    end









    if next(pinnedGroups) then
        local realPF = DF._realRaidDB.pinnedFrames or {}
        local realSets = type(realPF.sets) == "table" and realPF.sets or {}
        local viewSets = {}
        for setIdx, realSet in pairs(realSets) do
            local ov = pinnedGroups[setIdx]
            if ov and ov.enabled ~= nil then








                viewSets[setIdx] = setmetatable(
                    { enabled = ov.enabled and true or false },
                    {
                        __index = realSet,
                        __newindex = function(_, key, value)
                            realSet[key] = value
                        end,
                    })
            else
                viewSets[setIdx] = realSet
            end
        end



        overlay.pinnedFrames = setmetatable({ sets = viewSets }, {
            __index = realPF,
            __newindex = function(_, key, value)
                realPF[key] = value
            end,
        })
    end


    DF.raidOverrides = overlay


    local overlayCount = 0
    for _ in pairs(overlay) do overlayCount = overlayCount + 1 end
    local totalOverrides = 0
    for _ in pairs(profile.overrides) do totalOverrides = totalOverrides + 1 end
    DF:Debug("AUTOPROFILE", "ApplyRuntimeProfile: overlay active — %d overrides, %d overlay keys", totalOverrides, overlayCount)


    self.activeRuntimeProfile = profile
    self.activeRuntimeContentKey = contentKey


    if DF.FullProfileRefresh then
        DF:FullProfileRefresh()
    end


    local raidSize = GetNumGroupMembers()
    local contentName = GetContentDisplayName(contentKey)
    DF:Say(format(L["Auto-profile \"%s\" activated (%s, %d players)"], profile.name or L["Unnamed"], contentName, raidSize))


    self:RefreshTabOverrideStars()



    if DF.GUI and DF.GUI.UpdateLockButtonState then DF.GUI.UpdateLockButtonState() end
end



function AutoProfilesUI:RemoveRuntimeProfile(callerRefreshes)
    if not self.activeRuntimeProfile then return end
    DF:Debug("AUTOPROFILE", "RemoveRuntimeProfile: deactivating \"%s\" (%s)", self.activeRuntimeProfile.name or "?", self.activeRuntimeContentKey or "?")


    DF.raidOverrides = nil


    self.activeRuntimeProfile = nil
    self.activeRuntimeContentKey = nil





    if not callerRefreshes and not InCombatLockdown() and DF.FullProfileRefresh then
        DF:FullProfileRefresh()
    end

    DF:Say(L["Auto-profile deactivated, using global settings"])
    self:RefreshTabOverrideStars()



    if DF.GUI and DF.GUI.UpdateLockButtonState then DF.GUI.UpdateLockButtonState() end
end












function AutoProfilesUI:SetActiveLayoutRaidPair(xKey, yKey, x, y)
    if self:IsEditing() then return false end
    local p = self.activeRuntimeProfile
    if not p then return false end
    p.overrides = p.overrides or {}
    p.overrides[xKey] = x
    p.overrides[yKey] = y

    if DF.raidOverrides then
        DF.raidOverrides[xKey] = x
        DF.raidOverrides[yKey] = y
    end
    return true
end





function AutoProfilesUI:SetActiveLayoutRaidRecord(rec, key, xKey, yKey)
    if self:IsEditing() then return false end
    local p = self.activeRuntimeProfile
    if not p or type(rec) ~= "table" then return false end
    key = key or "position"
    p.overrides = p.overrides or {}
    p.overrides[key] = DeepCopyValue(rec)
    NormalizeLayoutPositionRecord(p.overrides, DF._realRaidDB, key, xKey, yKey)
    return true
end

function AutoProfilesUI:SetActiveLayoutRaidPosition(x, y)
    if not self:SetActiveLayoutRaidPair("raidAnchorX", "raidAnchorY", x, y) then return false end
    if DF.UpdateRaidContainerPosition then DF:UpdateRaidContainerPosition() end
    return true
end













function AutoProfilesUI:HandleRuntimeWrite(key, value)
    if not key then return false end





    if self:IsEditing() then return false end
    if not self.activeRuntimeProfile or not DF.raidOverrides then return false end


    local setIndex, setting = ParsePinnedKey(key)
    if setIndex and setting then
        local pf = DF._realRaidDB.pinnedFrames
        if pf and pf.sets and pf.sets[setIndex] then
            pf.sets[setIndex][setting] = value
        end






        local isOverridden = false
        if setting == "enabled" then
            local overlayPF = DF.raidOverrides.pinnedFrames
            local overlaySet = overlayPF and overlayPF.sets and overlayPF.sets[setIndex]


            isOverridden = overlaySet ~= nil and getmetatable(overlaySet) ~= nil
        end



        if DF:DebugActive("AUTOPROFILE") then
            DF:Debug("AUTOPROFILE", "HandleRuntimeWrite: pinned key %s — overridden=%s, wrote=%s",
                key, tostring(isOverridden),
                tostring(pf ~= nil and pf.sets ~= nil and pf.sets[setIndex] ~= nil))
        end
        return isOverridden
    end

    local tableName, index = ParseTableKey(key)
    if tableName and index then
        local tbl = DF._realRaidDB[tableName]
        if type(tbl) == "table" then
            tbl[index] = value
        end







        local overlayTbl = DF.raidOverrides[tableName]
        local isOverridden = type(overlayTbl) == "table" and rawget(overlayTbl, index) ~= nil





        if DF:DebugActive("AUTOPROFILE") then
            DF:Debug("AUTOPROFILE", "HandleRuntimeWrite: table key %s — overridden=%s, wrote=%s",
                key, tostring(isOverridden), tostring(type(tbl) == "table"))
        end
        return isOverridden
    end


    if DF.raidOverrides[key] ~= nil then
        DF._realRaidDB[key] = value
        if DF:DebugActive("AUTOPROFILE") then
            DF:Debug("AUTOPROFILE", "HandleRuntimeWrite: %s — overridden, wrote value=%s to global", key, tostring(value))
        end
        return true
    end
    return false
end



function AutoProfilesUI:IsOverriddenByRuntime(key)
    if not self.activeRuntimeProfile or not DF.raidOverrides then return false end

    local setIndex, setting = ParsePinnedKey(key)
    if setIndex and setting then



        local overlayPF = DF.raidOverrides.pinnedFrames
        local realPF = DF._realRaidDB and DF._realRaidDB.pinnedFrames
        if not overlayPF or not realPF then return false end
        local overlaySet = overlayPF.sets and overlayPF.sets[setIndex]
        local realSet = realPF.sets and realPF.sets[setIndex]
        if not overlaySet or not realSet then return false end
        return not DeepCompare(overlaySet[setting], realSet[setting])
    end

    local tableName, index = ParseTableKey(key)
    if tableName and index then


        local overlayTbl = DF.raidOverrides[tableName]
        return type(overlayTbl) == "table" and rawget(overlayTbl, index) ~= nil
    end

    return DF.raidOverrides[key] ~= nil
end



function AutoProfilesUI:GetRuntimeGlobalValue(key)
    local setIndex, setting = ParsePinnedKey(key)
    if setIndex and setting then
        local pf = DF._realRaidDB and DF._realRaidDB.pinnedFrames
        local sets = pf and pf.sets
        if sets and sets[setIndex] then
            return sets[setIndex][setting]
        end
        return nil
    end

    local tableName, index = ParseTableKey(key)
    if tableName and index then
        local tbl = DF._realRaidDB[tableName]
        if type(tbl) == "table" then
            return tbl[index]
        end
        return nil
    end









    local value = DF._realRaidDB[key]
    if key == "growDirection" and GROW_INVERSE[value] then
        local liveGroups = GetRaidValue("raidUseGroups") and true or false
        local realGroups = DF._realRaidDB.raidUseGroups and true or false
        if liveGroups ~= realGroups then return GROW_INVERSE[value] end
    end
    return value
end
















local function MigrateAutoProfileOverrides()
    local autoDb = DF.db and DF.db.raidAutoProfiles
    if not autoDb then return end
    if autoDb._overrideCleanupV1 then return end
    autoDb._overrideCleanupV1 = true

    local cleaned = 0
    local contentTypes = { "mythic", "instanced", "openWorld" }
    for _, ct in ipairs(contentTypes) do
        local profiles = autoDb[ct] and autoDb[ct].profiles
        if profiles then
            for _, profile in ipairs(profiles) do
                if profile.overrides and profile.overrides.pinnedFrames ~= nil then
                    profile.overrides.pinnedFrames = nil
                    cleaned = cleaned + 1
                end
            end
        end

        local single = autoDb[ct] and autoDb[ct].profile
        if single and single.overrides and single.overrides.pinnedFrames ~= nil then
            single.overrides.pinnedFrames = nil
            cleaned = cleaned + 1
        end
    end

    if cleaned > 0 then
        DF:Debug("AUTOPROFILE", "MigrateAutoProfileOverrides: removed stale pinnedFrames key from %d profile(s)", cleaned)
    end
end









local SETTLE_SECONDS = 8
local settleUntil = 0
local settleRecheckArmed = false

function AutoProfilesUI:EvaluateAndApply()
    if not DF.initialized then return end
    if self:IsEditing() then
        DF:Debug("AUTOPROFILE", "EvaluateAndApply: skipped (editing mode)")
        return
    end

    MigrateAutoProfileOverrides()


    if InCombatLockdown() then
        DF:Debug("AUTOPROFILE", "EvaluateAndApply: in combat, queued for PLAYER_REGEN_ENABLED")
        self.pendingAutoProfileEval = true
        return
    end


    local newProfile, contentKey = self:GetActiveProfile()
    local oldName = self.activeRuntimeProfile and self.activeRuntimeProfile.name or "none"
    local newName = newProfile and newProfile.name or "none"


    if newProfile == self.activeRuntimeProfile then
        DF:Debug("AUTOPROFILE", "EvaluateAndApply: no change (active=\"%s\")", oldName)
        return
    end
    if newProfile == nil and self.activeRuntimeProfile == nil then return end

    if newProfile == nil and self.activeRuntimeProfile and GetTime() < settleUntil then
        DF:Debug("AUTOPROFILE", "EvaluateAndApply: \"%s\" -> none held while the group settles after the loading screen",
            oldName)
        if not settleRecheckArmed then
            settleRecheckArmed = true
            C_Timer.After(math.min(1, settleUntil - GetTime() + 0.05), function()
                settleRecheckArmed = false
                AutoProfilesUI:EvaluateAndApply()
            end)
        end
        return
    end







    local SU = DF.SettingsUndo
    if SU then SU:Clear() end

    DF:Debug("AUTOPROFILE", "EvaluateAndApply: switching \"%s\" -> \"%s\"", oldName, newName)
    if DF:DebugActive("RAIDPOS") then
        DF:Debug("RAIDPOS", "AutoProfile SWITCH: \"%s\" -> \"%s\" (raid size=%d)", oldName, newName, GetNumGroupMembers())
    end


    local oldWasActive = (self.activeRuntimeProfile ~= nil)



    if self.activeRuntimeProfile then
        self:RemoveRuntimeProfile(not newProfile or newProfile.overrides ~= nil)
    end


    if newProfile then
        self:ApplyRuntimeProfile(newProfile, contentKey)
    elseif oldWasActive then

        DF:FullProfileRefresh()
    end
end






local autoProfileEventFrame = CreateFrame("Frame")
autoProfileEventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
autoProfileEventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
autoProfileEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
autoProfileEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")


local autoProfileThrottleFrame = CreateFrame("Frame")
autoProfileThrottleFrame:Hide()
autoProfileThrottleFrame:SetScript("OnUpdate", function(self)
    self:Hide()


    local rosterPending = DF._rosterThrottleFrame and DF._rosterThrottleFrame:IsShown()
    if rosterPending then
        DF._rosterThrottleFrame:Hide()
    end

    if DF:DebugActive("RAIDPOS") then
        DF:Debug("RAIDPOS", "AutoProfile throttle FIRE: rosterPending=%s combat=%s", tostring(rosterPending), tostring(InCombatLockdown()))
    end

    AutoProfilesUI:EvaluateAndApply()


    if rosterPending then
        DF:Debug("RAIDPOS", "AutoProfile throttle: running deferred ProcessRosterUpdate after EvaluateAndApply")
        if not InCombatLockdown() then
            DF:ProcessRosterUpdate()
        else
            local raidDb = DF:GetRaidDB()
            if IsInRaid() and not raidDb.raidUseGroups then
                DF.pendingFlatLayoutRefresh = true
            else
                DF.pendingHeaderSettingsApply = true
            end
        end
    end
end)

local function QueueAutoProfileEval()
    autoProfileThrottleFrame:Show()
end













local lastPreShowKey
function AutoProfilesUI:ApplyBeforeRaidShown()
    if not DF.initialized or self.activeRuntimeProfile or InCombatLockdown() or self:IsEditing() then return end
    local autoDb = DF.db and DF.db.raidAutoProfiles
    if not (autoDb and autoDb.enabled) then return end
    local _, instanceType = IsInInstance()
    local key = tostring(GetNumGroupMembers()) .. ":" .. tostring(instanceType)
    if key == lastPreShowKey then return end
    lastPreShowKey = key
    self:EvaluateAndApply()
end

function AutoProfilesUI:RunPendingEval()
    if not autoProfileThrottleFrame:IsShown() then return false end
    autoProfileThrottleFrame:GetScript("OnUpdate")(autoProfileThrottleFrame)
    return true
end

autoProfileEventFrame:SetScript("OnEvent", function(self, event)
    if not DF.initialized then return end
    if event == "PLAYER_REGEN_ENABLED" then
        if AutoProfilesUI.pendingAutoProfileEval then
            DF:Debug("AUTOPROFILE", "Event: %s — processing queued evaluation", event)
            AutoProfilesUI.pendingAutoProfileEval = false
            QueueAutoProfileEval()
        end
        return
    end

    if event == "PLAYER_ENTERING_WORLD" then settleUntil = GetTime() + SETTLE_SECONDS end
    DF:Debug("AUTOPROFILE", "Event: %s — queuing evaluation", event)
    QueueAutoProfileEval()
end)






function AutoProfilesUI:PrintOverrides()

    local profile, source
    if self:IsEditing() then
        profile = self.editingProfile
        source = L["Editing"]
    elseif self.activeRuntimeProfile then
        profile = self.activeRuntimeProfile
        source = L["Runtime"]
    else
        local activeProfile = self:GetActiveProfile()
        if activeProfile then
            profile = activeProfile
            source = L["Matched (not applied)"]
        end
    end

    if not profile then
        DF:Say(L["No auto-profile is currently active or being edited."])
        return
    end

    if not profile.overrides or not next(profile.overrides) then
        DF:Say(format(L["Profile \"%s\" has no overrides."], profile.name or L["Unnamed"]))
        return
    end


    local groups, unknownKeys = GroupOverridesByTab(profile.overrides)


    local total = CountDisplayedOverrides(profile.overrides)

    local o = DF:Out(L["Auto-Profile Overrides"])
    o:Field(L["Profile:"], "\"" .. (profile.name or L["Unnamed"]) .. "\" (" .. source .. ")")
    o:Field(L["Total:"], format(total > 1 and L["%d overrides"] or L["%d override"], total))


    local tabOrder = {}
    for tabId in pairs(groups) do
        tinsert(tabOrder, tabId)
    end
    table.sort(tabOrder)





    local realRaid = (self:IsEditing() and self.globalSnapshot) or DF._realRaidDB or (DF.db and DF.db.raid)
    local budget = { n = nil }

    local function emitChat(indent, label, val)
        if val == nil then
            print(indent .. label)
        else
            print(indent .. label .. " = |cffffffff" .. val .. "|r")
        end
    end



    local function chatKey(key)
        local label = KeyLabel(key)
        if label == key then return key end
        return label .. " |cff808080(" .. key .. ")|r"
    end
    local function printKey(key, indentBase)
        local value = profile.overrides[key]
        if type(value) == "table" and not (value.r and value.g and value.b) then
            print(indentBase .. chatKey(key) .. ":")
            WalkOverrideDiff(value, realRaid and realRaid[key], "", indentBase .. "  ", 1, 8, budget, emitChat)
        else
            local displayValue
            if type(value) == "table" then
                displayValue = string.format("|cffffffff(%.2f, %.2f, %.2f)|r", value.r, value.g, value.b)
            elseif type(value) == "boolean" then
                displayValue = value and "|cff00ff00true|r" or "|cffff4444false|r"
            else
                displayValue = "|cffffffff" .. tostring(value) .. "|r"
            end
            print(indentBase .. chatKey(key) .. " = " .. displayValue)
        end
    end

    for _, tabId in ipairs(tabOrder) do
        local group = groups[tabId]
        print("  |cffffaa00" .. group.tabLabel .. "|r (" .. #group.keys .. "):")
        table.sort(group.keys)
        for _, key in ipairs(group.keys) do
            printKey(key, "    ")
        end
    end

    if #unknownKeys > 0 then
        print("  |cff999999" .. L["Other"] .. "|r (" .. #unknownKeys .. "):")
        table.sort(unknownKeys)
        for _, key in ipairs(unknownKeys) do
            printKey(key, "    ")
        end
    end
end








function AutoProfilesUI:ClearOverrideCommand(arg)
    local profile, editing
    if self:IsEditing() then
        profile, editing = self.editingProfile, true
    elseif self.activeRuntimeProfile then
        profile = self.activeRuntimeProfile
    else
        profile = self:GetActiveProfile()
    end

    if not profile or not profile.overrides or not next(profile.overrides) then
        DF:Say(L["No auto-profile is currently active or being edited."])
        return
    end

    if not arg or arg == "" then
        DF:Say(L["Usage: /df clearoverride <key|prefix|all>  (see /df debug overrides for keys)"])
        return
    end



    local argLower = arg:lower()
    local toClear = {}
    if argLower == "all" then
        for k in pairs(profile.overrides) do toClear[#toClear + 1] = k end
    else
        for k in pairs(profile.overrides) do
            local kl = k:lower()
            if kl == argLower or kl:sub(1, #argLower) == argLower then
                toClear[#toClear + 1] = k
            end
        end
    end

    if #toClear == 0 then
        DF:Say(format(L["No override matching \"%s\" on layout \"%s\"."], arg, profile.name or L["Unnamed"]))
        return
    end

    table.sort(toClear)
    for _, k in ipairs(toClear) do
        if editing then


            self:ResetProfileSetting(k)
        else
            profile.overrides[k] = nil
        end
    end

    local o = DF:Out("Auto Profiles", format(L["Cleared %d override(s) from layout \"%s\":"], #toClear, profile.name or L["Unnamed"]))
    o:More(toClear, 10)


    if editing then
        self:RefreshTabOverrideStars()
        local GUI = DF.GUI
        if GUI and GUI.InvalidateAllPages then GUI:InvalidateAllPages() end
        if GUI and GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
    elseif self.EvaluateAndApply then
        self:EvaluateAndApply()
    end
end









DF:RegisterDebugSlash("DFAUTOTEST", "Auto profiles test harness", true, "/dfautotest")
SlashCmdList["DFAUTOTEST"] = function()
    local autoDb = DF.db and DF.db.raidAutoProfiles
    local enabled = autoDb and autoDb.enabled
    local inRaid = IsInRaid()
    local contentType = DF.GetContentType and DF:GetContentType() or "N/A"
    local raidSize = GetNumGroupMembers()
    
    local o = DF:Out("Auto Profiles", "detection")


    o:Field("Enabled", enabled and "yes" or "no", enabled and "good" or "warn")
    o:Field("In raid", inRaid and "yes" or "no", inRaid and "good" or "neutral")
    o:Field("Content type", contentType)
    o:Field("Raid size", raidSize)

    local profile, profileKey = AutoProfilesUI:GetActiveProfile()
    o:Section("Active profile")
    if profile then
        local overrideCount = 0
        if profile.overrides then
            for _ in pairs(profile.overrides) do
                overrideCount = overrideCount + 1
            end
        end
        o:Field("Name", profile.name or "Unnamed", "good")
        o:Field("Matched key", profileKey)
        if profile.min and profile.max then
            o:Field("Range", profile.min .. "-" .. profile.max .. " players")
        end
        o:Field("Overrides", overrideCount)
    else
        o:Line("none - using global settings", "neutral")
    end

    o:Section("Runtime state")
    local rtProfile = AutoProfilesUI.activeRuntimeProfile
    if rtProfile then
        local rtOverrides = 0
        if rtProfile.overrides then
            for _ in pairs(rtProfile.overrides) do rtOverrides = rtOverrides + 1 end
        end
        local overlayKeys = 0
        if DF.raidOverrides then
            for _ in pairs(DF.raidOverrides) do overlayKeys = overlayKeys + 1 end
        end
        o:Field("Runtime profile", (rtProfile.name or "Unnamed")
            .. " (" .. tostring(AutoProfilesUI.activeRuntimeContentKey) .. ")", "good")
        o:Field("Applied overrides", rtOverrides)
        o:Field("Overlay keys", overlayKeys)
    else
        o:Field("Runtime profile", "none", "neutral")
    end

    o:Field("Pending combat eval", AutoProfilesUI.pendingAutoProfileEval and "yes" or "no",
        AutoProfilesUI.pendingAutoProfileEval and "warn" or "neutral")
    o:Field("Editing mode", AutoProfilesUI:IsEditing() and "yes" or "no",
        AutoProfilesUI:IsEditing() and "warn" or "neutral")


    if autoDb then
        local configured = {}
        for _, ctDef in ipairs(CONTENT_TYPES) do
            local key = ctDef.key
            if key == "mythic" then
                local mp = autoDb.mythic and autoDb.mythic.profile
                if mp then
                    configured[#configured + 1] = { "Mythic", (mp.name or "Unnamed") .. " (20 fixed)" }
                end
            else
                local profiles = autoDb[key] and autoDb[key].profiles or {}
                for _, p in ipairs(profiles) do
                    configured[#configured + 1] = { ctDef.title, p.name .. " (" .. p.min .. "-" .. p.max .. ")" }
                end
            end
        end
        o:Section("Configured profiles", #configured)
        for _, row in ipairs(configured) do
            o:Item(row[1], row[2])
        end
    end
end












function AutoProfilesUI:RefreshEditingUI() end
function AutoProfilesUI:RefreshTabOverrideStars() end
function AutoProfilesUI:ShowSidebarHint() end
function AutoProfilesUI:HideSidebarHint() end







local P = {}
AutoProfilesUI._priv = P
P.CONTENT_TYPES = CONTENT_TYPES
P.CountDisplayedOverrides = CountDisplayedOverrides
P.DeepCopyValue = DeepCopyValue
P.GetOverrideTabId = GetOverrideTabId
P.GroupOverridesByTab = GroupOverridesByTab
P.KeyLabel = KeyLabel
P.WalkOverrideDiff = WalkOverrideDiff
