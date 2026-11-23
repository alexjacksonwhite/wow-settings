local addonName, DF = ...





















local pairs, ipairs = pairs, ipairs

DF.DEFAULT_PRESET = "Default"








function DF:NewAuraDesignerConfig()
    local base = DF.PartyDefaults and DF.PartyDefaults.auraDesigner
    local cfg
    if base then
        cfg = DF:DeepCopy(base)
    else
        cfg = { enabled = false, spec = "auto", previewScale = 1.0, soundEnabled = true,
                defaults = {}, auras = {}, layoutGroups = {}, nextLayoutGroupID = 1 }
    end

    cfg.enabled = false
    cfg.auras = {}
    cfg.layoutGroups = {}
    cfg.nextLayoutGroupID = 1


    cfg._priorityHigherWinsV1 = true
    return cfg
end



function DF:NewTextDesignerConfig()





    if DF.BuildDefaultTextDesignerConfig then
        return DF:BuildDefaultTextDesignerConfig("party")
    end
    if DF.TextDesigner and DF.TextDesigner.EnsureDB then
        return DF.TextDesigner:EnsureDB({})
    end
    return { enabled = false, hideLegacyText = false, nextElementID = 1,
             elements = {}, previewScale = 1.0, globalDefaults = {} }
end







function DF:GetAuraDesignerPresets()
    if not DF.db then return nil end
    local lib = DF.db.auraDesignerPresets
    if not lib then
        lib = {}
        DF.db.auraDesignerPresets = lib
    end
    if not lib[DF.DEFAULT_PRESET] then
        lib[DF.DEFAULT_PRESET] = DF:NewAuraDesignerConfig()
    end
    return lib
end

function DF:GetTextDesignerPresets()
    if not DF.db then return nil end
    local lib = DF.db.textDesignerPresets
    if not lib then
        lib = {}
        DF.db.textDesignerPresets = lib
    end
    if not lib[DF.DEFAULT_PRESET] then
        lib[DF.DEFAULT_PRESET] = DF:NewTextDesignerConfig()
    end
    return lib
end



local function DefaultPresetNameForMode(mode)
    return mode == "raid" and "Raid" or "Party"
end
DF.DefaultPresetNameForMode = DefaultPresetNameForMode











local function ModeBaseDB(mode)
    if mode == "raid" then return DF._realRaidDB or DF:GetDB("raid") end
    return DF:GetDB(mode)
end








local function FrameMode(frame)
    if frame and DF.IsRaidFrame and DF:IsRaidFrame(frame) then
        return "raid"
    end
    return "party"
end

local function ResolvePreset(frame, lib, presetKey)
    if not lib then return nil end


    local override = frame and frame[presetKey == "auraDesignerPreset"
        and "dfAuraPresetOverride" or "dfTextPresetOverride"]
    if override and lib[override] then return lib[override] end





    local mode = FrameMode(frame)
    local modeDB = (frame and frame.dfStandalone and DF:GetFrameDB(frame)) or DF:GetDB(mode)
    local name = (modeDB and modeDB[presetKey]) or DefaultPresetNameForMode(mode)
    return lib[name] or lib[DF.DEFAULT_PRESET]
end

function DF:ResolveAuraDesigner(frame)
    local lib = DF:GetAuraDesignerPresets()
    if not lib then

        local db = DF.GetFrameDB and DF:GetFrameDB(frame)
        return db and db.auraDesigner or nil
    end
    return ResolvePreset(frame, lib, "auraDesignerPreset")
end

function DF:ResolveTextDesigner(frame)
    local lib = DF:GetTextDesignerPresets()
    if not lib then
        local db = DF.GetFrameDB and DF:GetFrameDB(frame)
        return db and db.textDesigner or nil
    end
    return ResolvePreset(frame, lib, "textDesignerPreset")
end






function DF:GetModeAuraDesigner(mode)
    local lib = DF:GetAuraDesignerPresets()
    if not lib then return nil end
    local modeDB = DF:GetDB(mode)
    local name = (modeDB and modeDB.auraDesignerPreset) or DefaultPresetNameForMode(mode)
    return lib[name] or lib[DF.DEFAULT_PRESET], (name or DF.DEFAULT_PRESET)
end




function DF:DesignerFrameMode(frame)
    return FrameMode(frame)
end



















function DF:IsAuraDesignerEnabledForMode(mode)
    if not DF.db then return false end
    local modeDB = DF:GetDB(mode)
    if not modeDB then return false end
    if modeDB.auraDesignerEnabled == nil then
        local cfg = DF:GetModeAuraDesigner(mode)
        modeDB.auraDesignerEnabled = (cfg and cfg.enabled) and true or false
    end
    return modeDB.auraDesignerEnabled and true or false
end





function DF:IsAuraDesignerEnabledForDB(d)
    local db = DF.db
    if type(d) == "table" and db and d ~= db.party and d ~= db.raid and d ~= DF._realRaidDB then
        return d.auraDesignerEnabled == true
    end
    return DF:IsAuraDesignerEnabledForMode((db and d == db.raid) and "raid" or "party")
end






function DF:SetAuraDesignerEnabledForMode(mode, on)
    if not DF.db then return end
    local modeDB = DF:GetDB(mode)
    if not modeDB then return end
    modeDB.auraDesignerEnabled = on and true or false
end

function DF:GetModeTextDesigner(mode)
    local lib = DF:GetTextDesignerPresets()
    if not lib then return nil end
    local modeDB = DF:GetDB(mode)
    local name = (modeDB and modeDB.textDesignerPreset) or DefaultPresetNameForMode(mode)
    return lib[name] or lib[DF.DEFAULT_PRESET], (name or DF.DEFAULT_PRESET)
end







function DF:GetModeBaseAuraDesigner(mode)
    local lib = DF:GetAuraDesignerPresets()
    if not lib then return nil end
    local modeDB = ModeBaseDB(mode)
    local name = (modeDB and modeDB.auraDesignerPreset) or DefaultPresetNameForMode(mode)
    return lib[name] or lib[DF.DEFAULT_PRESET], (name or DF.DEFAULT_PRESET)
end

function DF:GetModeBaseTextDesigner(mode)
    local lib = DF:GetTextDesignerPresets()
    if not lib then return nil end
    local modeDB = ModeBaseDB(mode)
    local name = (modeDB and modeDB.textDesignerPreset) or DefaultPresetNameForMode(mode)
    return lib[name] or lib[DF.DEFAULT_PRESET], (name or DF.DEFAULT_PRESET)
end

















local function UniquePresetName(lib, base)
    base = (type(base) == "string" and base ~= "" and base) or "Layout"
    if not lib[base] then return base end
    local i = 2
    while lib[base .. " " .. i] do i = i + 1 end
    return base .. " " .. i
end






















DF.DesignerRefCarriers = DF.DesignerRefCarriers or {}

function DF:RegisterDesignerRefCarrier(walker)
    if type(walker) ~= "function" then return end
    for _, w in ipairs(DF.DesignerRefCarriers) do
        if w == walker then return end
    end
    DF.DesignerRefCarriers[#DF.DesignerRefCarriers + 1] = walker
end



local function ForEachExtraCarrier(profile, fn)
    if type(profile) ~= "table" then return end
    for _, walker in ipairs(DF.DesignerRefCarriers) do
        local ok, err = pcall(walker, profile, fn)
        if not ok and DF.DebugError then DF:DebugError("Designer", "ref carrier: %s", tostring(err)) end
    end
end








local function ForEachRaidLayoutOverride(profile, fn)
    local rap = profile.raidAutoProfiles
    if type(rap) ~= "table" then return end
    for _, ctKey in ipairs({ "instanced", "openWorld", "mythic" }) do
        local ct = rap[ctKey]
        if type(ct) == "table" then
            if type(ct.profiles) == "table" then
                for _, layout in pairs(ct.profiles) do
                    if type(layout) == "table" and type(layout.overrides) == "table" then
                        fn(layout)
                    end
                end
            end
            if type(ct.profile) == "table" and type(ct.profile.overrides) == "table" then
                fn(ct.profile)
            end
        end
    end
end
DF.ForEachRaidLayoutOverride = ForEachRaidLayoutOverride






local function DesignerConfigEqual(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        if not (type(k) == "string" and k:sub(1, 1) == "_") then
            if not DesignerConfigEqual(v, b[k]) then return false end
        end
    end
    for k in pairs(b) do
        if not (type(k) == "string" and k:sub(1, 1) == "_") then
            if a[k] == nil then return false end
        end
    end
    return true
end



local function RaidBasePreset(profile, libKey, refKey)
    local lib = profile[libKey]
    if not lib then return nil end
    local raid = profile.raid
    local name = (raid and raid[refKey]) or "Raid"
    return lib[name]
end

local function MigrateDesigner(profile, libKey, refKey, inlineKey, factory)
    profile[libKey] = profile[libKey] or {}
    local lib = profile[libKey]
    if not lib[DF.DEFAULT_PRESET] then
        lib[DF.DEFAULT_PRESET] = factory()
    end








    if not profile._designerPresetsMigratedV1 then
        for _, mode in ipairs({ "party", "raid" }) do
            local modeDb = profile[mode]
            if modeDb then
                local presetName = DefaultPresetNameForMode(mode)
                if not lib[presetName] then
                    if modeDb[inlineKey] then
                        lib[presetName] = modeDb[inlineKey]
                        modeDb[inlineKey] = nil
                    else
                        lib[presetName] = factory()
                    end
                elseif modeDb[inlineKey] then
                    modeDb[inlineKey] = nil
                end
                if not modeDb[refKey] then
                    modeDb[refKey] = presetName
                end
            end
        end
    else



        for _, mode in ipairs({ "party", "raid" }) do
            local modeDb = profile[mode]
            if modeDb then
                if modeDb[inlineKey] then modeDb[inlineKey] = nil end









                local presetName = DefaultPresetNameForMode(mode)
                local ref = modeDb[refKey]
                if not ref or not lib[ref] then
                    if not lib[presetName] then


                        lib[presetName] = lib[DF.DEFAULT_PRESET]
                            and DF:DeepCopy(lib[DF.DEFAULT_PRESET]) or factory()
                    end
                    modeDb[refKey] = presetName
                end
            end
        end
    end






    local base = RaidBasePreset(profile, libKey, refKey)
    ForEachRaidLayoutOverride(profile, function(layout)
        local ovr = layout.overrides
        if ovr[inlineKey] then
            if base and DesignerConfigEqual(ovr[inlineKey], base) then
                ovr[inlineKey] = nil
            else
                local name = UniquePresetName(lib, layout.name)
                lib[name] = ovr[inlineKey]
                ovr[inlineKey] = nil
                ovr[refKey] = name
            end
        end
    end)
end



local function PresetReferenced(profile, refKey, name)
    if profile.party and profile.party[refKey] == name then return true end
    if profile.raid and profile.raid[refKey] == name then return true end


    for _, mode in ipairs({ "party", "raid" }) do
        local modeDb = profile[mode]
        local pf = modeDb and modeDb.pinnedFrames
        if pf and pf.sets then
            for _, set in pairs(pf.sets) do
                if type(set) == "table" and set[refKey] == name then return true end
            end
        end
    end
    local found = false
    ForEachRaidLayoutOverride(profile, function(layout)
        if layout.overrides[refKey] == name then found = true end
    end)
    ForEachExtraCarrier(profile, function(t)
        if t[refKey] == name then found = true end
    end)
    return found
end





local function CleanupRedundantLayoutPresets(profile, libKey, refKey)
    local lib = profile[libKey]
    local base = RaidBasePreset(profile, libKey, refKey)
    if not lib or not base then return end
    local cleared = {}
    ForEachRaidLayoutOverride(profile, function(layout)
        local ovr = layout.overrides
        local name = ovr[refKey]
        if name and name ~= DF.DEFAULT_PRESET and name ~= "Party" and name ~= "Raid"
            and lib[name] and DesignerConfigEqual(lib[name], base) then
            ovr[refKey] = nil
            cleared[name] = true
        end
    end)
    for name in pairs(cleared) do
        if not PresetReferenced(profile, refKey, name) then
            lib[name] = nil
        end
    end
end

function DF:MigrateDesignerPresets()
    if not DandersFramesDB_v2 or not DandersFramesDB_v2.profiles then return end
    for _, profile in pairs(DandersFramesDB_v2.profiles) do
        if type(profile) == "table" then
            MigrateDesigner(profile, "auraDesignerPresets", "auraDesignerPreset",
                "auraDesigner", function() return DF:NewAuraDesignerConfig() end)
            MigrateDesigner(profile, "textDesignerPresets", "textDesignerPreset",
                "textDesigner", function() return DF:NewTextDesignerConfig() end)



            if not profile._designerLayoutCleanupV1 then
                CleanupRedundantLayoutPresets(profile, "auraDesignerPresets", "auraDesignerPreset")
                CleanupRedundantLayoutPresets(profile, "textDesignerPresets", "textDesignerPreset")
                profile._designerLayoutCleanupV1 = true
            end




            if not profile._designerPresetsMigratedV1 then
                profile._designerPresetsMigratedV1 = true
            end
        end
    end
end




























local function DesignerImportGate(categories)
    local wanted = nil
    if type(categories) == "table" then
        wanted = {}
        for _, cat in ipairs(categories) do wanted[cat] = true end
    end
    local importAura = (not wanted) or wanted.auraDesigner or wanted.autoLayout or wanted.pinnedFrames
    local importText = (not wanted) or wanted.textDesigner or wanted.text or wanted.autoLayout or wanted.pinnedFrames
    return importAura, importText
end

function DF:ImportDesignerPresets(importData, categories)
    if type(importData) ~= "table" then return end


    local prof = DF._realProfile or DF.db
    if not prof then return end

    local importAura, importText = DesignerImportGate(categories)

    local function mergeLib(libKey, src)
        if type(src) ~= "table" then return end
        prof[libKey] = prof[libKey] or {}
        local lib = prof[libKey]
        for name, preset in pairs(src) do
            if type(name) == "string" and type(preset) == "table" then
                lib[name] = preset
            end
        end
    end
    if importAura then mergeLib("auraDesignerPresets", importData.auraDesignerPresets) end
    if importText then mergeLib("textDesignerPresets", importData.textDesignerPresets) end


    local function materialize(libKey, refKey, inlineKey)
        for _, mode in ipairs({ "party", "raid" }) do
            local modeDb = prof[mode]
            local inline = modeDb and modeDb[inlineKey]
            if type(inline) == "table" then
                prof[libKey] = prof[libKey] or {}
                local name = modeDb[refKey] or DefaultPresetNameForMode(mode)
                if name == DF.DEFAULT_PRESET then


                    name = DefaultPresetNameForMode(mode)
                end
                prof[libKey][name] = inline
                modeDb[refKey] = name
                modeDb[inlineKey] = nil
            end
        end
    end
    if importAura then materialize("auraDesignerPresets", "auraDesignerPreset", "auraDesigner") end
    if importText then materialize("textDesignerPresets", "textDesignerPreset", "textDesigner") end
end









local DESIGNER_KINDS = {
    aura = { lib = "auraDesignerPresets", ref = "auraDesignerPreset" },
    text = { lib = "textDesignerPresets", ref = "textDesignerPreset" },
}

local function GetKindLib(kind)
    if kind == "aura" then return DF:GetAuraDesignerPresets() end
    return DF:GetTextDesignerPresets()
end

local function NewKindConfig(kind)
    if kind == "aura" then return DF:NewAuraDesignerConfig() end
    return DF:NewTextDesignerConfig()
end
























function DF:UniquifyImportedDesignerPresets(importData, categories)
    if type(importData) ~= "table" then return nil end
    local prof = DF._realProfile or DF.db
    if not prof then return nil end

    local importAura, importText = DesignerImportGate(categories)
    local doKind = { aura = importAura, text = importText }
    local renamedAny = nil

    for kind, spec in pairs(DESIGNER_KINDS) do
        local src = doKind[kind] and importData[spec.lib]
        if type(src) == "table" then
            local lib = prof[spec.lib]
            local renames = nil
            if type(lib) == "table" then
                for name, preset in pairs(src) do



                    if type(name) == "string" and type(preset) == "table"
                        and name ~= DF.DEFAULT_PRESET
                        and type(lib[name]) == "table"





                        and not DesignerConfigEqual(lib[name], preset)
                    then









                        local newName = name
                        if lib[newName] or src[newName] then
                            local i = 2
                            while lib[name .. " " .. i] or src[name .. " " .. i] do i = i + 1 end
                            newName = name .. " " .. i
                        end
                        renames = renames or {}
                        renames[name] = newName
                    end
                end
            end

            if renames then
                for old, new in pairs(renames) do
                    src[new] = src[old]
                    src[old] = nil
                end



                local refKey = spec.ref
                local function repoint(t)
                    if type(t) == "table" and t[refKey] and renames[t[refKey]] then
                        t[refKey] = renames[t[refKey]]
                    end
                end
                for _, mode in ipairs({ "party", "raid" }) do
                    local modeDb = importData[mode]
                    if type(modeDb) == "table" then
                        repoint(modeDb)
                        local pf = modeDb.pinnedFrames
                        if type(pf) == "table" and type(pf.sets) == "table" then
                            for _, set in pairs(pf.sets) do repoint(set) end
                        end
                    end
                end
                ForEachRaidLayoutOverride(importData, function(layout)
                    repoint(layout.overrides)
                end)
                ForEachExtraCarrier(importData, repoint)
                renamedAny = renamedAny or {}
                renamedAny[kind] = renames
            end
        end
    end

    return renamedAny
end









local function ForEachDesignerRef(fn)
    local prof = DF._realProfile or DF.db
    if not prof then return end



    local function withPinned(modeDB)
        if not modeDB then return end
        fn(modeDB, "mode")
        local pf = modeDB.pinnedFrames
        if pf and pf.sets then
            for _, set in pairs(pf.sets) do
                if type(set) == "table" then fn(set, "pinned") end
            end
        end
    end
    withPinned(prof.party)
    withPinned(DF._realRaidDB or prof.raid)
    ForEachRaidLayoutOverride(prof, function(layout) fn(layout.overrides, "layout") end)



    local apu = DF.AutoProfilesUI
    if apu and apu.globalSnapshot then fn(apu.globalSnapshot, "snapshot") end


    ForEachExtraCarrier(prof, function(t, holder) fn(t, holder or "extra") end)
end






local function RestampPinnedPresets()
    local pf = DF.PinnedFrames
    if pf and pf.initialized then
        for i = 1, (pf.MAX_SETS or 4) do
            if pf.ApplyLayoutSettings then pf:ApplyLayoutSettings(i) end
        end
    end
    if DF.GUI and DF.GUI.InvalidateAllPages then
        DF.GUI:InvalidateAllPages()
    end
end


function DF:ListDesignerPresets(kind)
    local names = {}
    local lib = GetKindLib(kind)
    if lib then
        for name in pairs(lib) do
            if name ~= DF.DEFAULT_PRESET then names[#names + 1] = name end
        end
        table.sort(names)
        table.insert(names, 1, DF.DEFAULT_PRESET)
    end
    return names
end


function DF:CreateDesignerPreset(kind, name)
    local lib = GetKindLib(kind)
    if not lib then return nil end









    if type(name) ~= "string" or name == "" then name = "Template" end
    name = UniquePresetName(lib, name)
    lib[name] = NewKindConfig(kind)
    return name
end


function DF:DuplicateDesignerPreset(kind, srcName, newName)
    local lib = GetKindLib(kind)
    if not lib or not lib[srcName] then return nil end
    newName = UniquePresetName(lib, newName or (srcName .. " copy"))
    lib[newName] = DF:DeepCopy(lib[srcName])
    return newName
end




function DF:RenameDesignerPreset(kind, oldName, newName)
    if oldName == DF.DEFAULT_PRESET then return false end
    local lib = GetKindLib(kind)
    if not lib or not lib[oldName] then return false end

    if type(newName) ~= "string" or newName == "" then newName = oldName end

    local saved = lib[oldName]
    lib[oldName] = nil
    newName = UniquePresetName(lib, newName)
    lib[newName] = saved
    if newName ~= oldName then
        local refKey = DESIGNER_KINDS[kind].ref
        ForEachDesignerRef(function(t)
            if t[refKey] == oldName then t[refKey] = newName end
        end)
        RestampPinnedPresets()
    end
    return newName
end






function DF:DeleteDesignerPreset(kind, name)
    if name == DF.DEFAULT_PRESET then return false end
    local lib = GetKindLib(kind)
    if not lib or not lib[name] then return false end
    lib[name] = nil
    local refKey = DESIGNER_KINDS[kind].ref
    ForEachDesignerRef(function(t, holder)
        if t[refKey] == name then
            if holder == "mode" or holder == "snapshot" then
                t[refKey] = DF.DEFAULT_PRESET
            else
                t[refKey] = nil
            end
        end
    end)
    RestampPinnedPresets()
    return true
end





function DF:GetModeDesignerPresetName(kind, mode)
    local refKey = DESIGNER_KINDS[kind] and DESIGNER_KINDS[kind].ref
    if not refKey then return DF.DEFAULT_PRESET end
    local modeDB = ModeBaseDB(mode)
    return (modeDB and modeDB[refKey]) or DefaultPresetNameForMode(mode)
end




function DF:SetModeDesignerPreset(kind, mode, name)
    local refKey = DESIGNER_KINDS[kind].ref
    if mode == "raid" then
        local raid = DF._realRaidDB or (DF.db and DF.db.raid)
        if raid then raid[refKey] = name end




        local apu = DF.AutoProfilesUI
        if apu and apu.IsEditing and apu:IsEditing() and apu.editingProfile then
            apu.editingProfile.overrides = apu.editingProfile.overrides or {}
            apu.editingProfile.overrides[refKey] = name
        end
    else
        local prof = DF._realProfile or DF.db
        if prof and prof[mode] then prof[mode][refKey] = name end
    end
end






function DF:ListDesignerPresetUsers(kind, name, excludeMode)
    local refKey = DESIGNER_KINDS[kind] and DESIGNER_KINDS[kind].ref
    if not refKey or not name then return {} end
    local L = DF.L
    local prof = DF._realProfile or DF.db


    if not prof or not L then return {} end
    local users = {}









    local function Kinded(itemName, kindLabel)
        return format(L["%s (%s)"], itemName, kindLabel)
    end

    local function visitMode(mode, modeDB, label)
        if not modeDB then return end
        if mode ~= excludeMode and (modeDB[refKey] or DefaultPresetNameForMode(mode)) == name then
            users[#users + 1] = label
        end


        local pf = modeDB.pinnedFrames
        if pf and pf.sets then
            for i, set in pairs(pf.sets) do
                if type(set) == "table" and set[refKey] == name then
                    users[#users + 1] = set.name and Kinded(set.name, L["Pinned"])
                        or format("%s %s", L["Pinned Frames"], tostring(i))
                end
            end
        end
    end

    visitMode("party", prof.party, L["Party"])
    visitMode("raid", DF._realRaidDB or prof.raid, L["Raid"])
    ForEachRaidLayoutOverride(prof, function(layout)
        if layout.overrides[refKey] == name then
            users[#users + 1] = layout.name and Kinded(layout.name, L["Auto Layout"])
                or L["Auto Layouts"]
        end
    end)
    ForEachExtraCarrier(prof, function(t, _, label, uses)
        local used = (type(uses) == "function" and uses(refKey)) or t[refKey]
        if used == name and label then users[#users + 1] = label end
    end)
    return users
end





function DF:IsLayoutDesignerInheriting(kind)
    local apu = DF.AutoProfilesUI
    if not (apu and apu.IsEditing and apu:IsEditing()) then return false end
    local refKey = DESIGNER_KINDS[kind] and DESIGNER_KINDS[kind].ref
    if not refKey then return false end
    local ovr = apu.editingProfile and apu.editingProfile.overrides
    return not (ovr and ovr[refKey] ~= nil)
end





function DF:InheritLayoutDesignerPreset(kind)
    local apu = DF.AutoProfilesUI
    if not (apu and apu.IsEditing and apu:IsEditing()) then return end
    local refKey = DESIGNER_KINDS[kind] and DESIGNER_KINDS[kind].ref
    if not refKey then return end
    if apu.editingProfile and apu.editingProfile.overrides then
        apu.editingProfile.overrides[refKey] = nil
    end
    local glob = apu.globalSnapshot and apu.globalSnapshot[refKey]
    if DF._realRaidDB then DF._realRaidDB[refKey] = glob end
end
