local addonName, DF = ...




















local pairs, ipairs, type = pairs, ipairs, type
local tinsert = table.insert
local floor = math.floor

local Adapter = DF.AuraDesigner.Adapter





local function MigrateToSpecScoped(adDB)
    if not adDB then return end


    if not adDB._specScopedV1 then
        if adDB.auras then
            local isFlat = false
            for _, val in pairs(adDB.auras) do





                if type(val) == "table"
                    and (val.priority ~= nil or val.indicators ~= nil or val.border ~= nil) then
                    isFlat = true
                    break
                end
            end
            if isFlat then
                local oldAuras = adDB.auras
                local newAuras = {}
                local auraToSpecs = {}






                local AD = DF.AuraDesigner
                local adapter = AD and AD.Adapter
                if adapter and adapter.GetTrackableAuras and AD.SpecInfo then
                    for specKey in pairs(AD.SpecInfo) do
                        local ok, list = pcall(adapter.GetTrackableAuras, adapter, specKey)
                        if ok and type(list) == "table" then
                            for _, info in ipairs(list) do
                                if info.name then
                                    if not auraToSpecs[info.name] then auraToSpecs[info.name] = {} end
                                    tinsert(auraToSpecs[info.name], specKey)
                                end
                            end
                        end
                    end
                end


                local trackable = AD and AD.TrackableAuras
                if trackable then
                    for specKey, auraList in pairs(trackable) do
                        for _, info in ipairs(auraList) do
                            local seen = auraToSpecs[info.name]
                            if not seen then
                                auraToSpecs[info.name] = { specKey }
                            else
                                local dup = false
                                for _, s in ipairs(seen) do
                                    if s == specKey then dup = true; break end
                                end
                                if not dup then tinsert(seen, specKey) end
                            end
                        end
                    end
                end

                local orphans, orphanCount = nil, 0
                for auraName, auraCfg in pairs(oldAuras) do
                    local specs = auraToSpecs[auraName]
                    if specs then
                        for _, specKey in ipairs(specs) do
                            if not newAuras[specKey] then newAuras[specKey] = {} end
                            newAuras[specKey][auraName] = DF:DeepCopy(auraCfg)
                        end
                    else




                        orphans = orphans or {}
                        orphans[auraName] = DF:DeepCopy(auraCfg)
                        orphanCount = orphanCount + 1
                    end
                end
                if orphans then
                    adDB._unscopedAuras = orphans
                    if DF.DebugWarn then
                        DF:DebugWarn("AD",
                            "spec-scope migration: %d aura config(s) matched no spec; parked in _unscopedAuras",
                            orphanCount)
                    end
                end
                adDB.auras = newAuras
            end
        end
        adDB._specScopedV1 = true
    end


    if not adDB._specScopedV2 then
        if adDB.layoutGroups then

            local isFlat = false
            for k, v in pairs(adDB.layoutGroups) do
                if type(k) == "number" and type(v) == "table" and v.id ~= nil then
                    isFlat = true
                    break
                end
            end
            if isFlat then
                local oldGroups = adDB.layoutGroups
                local newGroups = {}

                local auraToSpecs = {}
                if adDB.auras then
                    for specKey, specAuras in pairs(adDB.auras) do
                        if type(specAuras) == "table" then
                            for auraName in pairs(specAuras) do
                                if not auraToSpecs[auraName] then auraToSpecs[auraName] = {} end
                                auraToSpecs[auraName][specKey] = true
                            end
                        end
                    end
                end
                for _, group in ipairs(oldGroups) do

                    local targetSpecs = {}
                    if group.members then
                        for _, member in ipairs(group.members) do
                            local specs = auraToSpecs[member.auraName]
                            if specs then
                                for specKey in pairs(specs) do
                                    targetSpecs[specKey] = true
                                end
                            end
                        end
                    end

                    for specKey in pairs(targetSpecs) do
                        if not newGroups[specKey] then newGroups[specKey] = {} end
                        local groupCopy = DF:DeepCopy(group)

                        if groupCopy.members then
                            local filtered = {}
                            for _, member in ipairs(groupCopy.members) do
                                local specs = auraToSpecs[member.auraName]
                                if specs and specs[specKey] then
                                    tinsert(filtered, member)
                                end
                            end
                            groupCopy.members = filtered
                        end
                        tinsert(newGroups[specKey], groupCopy)
                    end
                end
                adDB.layoutGroups = newGroups
            end
        end

        adDB._specScopedV2 = true
    end
end


DF.MigrateAuraDesignerSpecScope = MigrateToSpecScoped




























local function renameIconBorderKeys(t)
    if type(t) ~= "table" then return end
    if t.borderEnabled ~= nil then
        if t.ShowBorder == nil then t.ShowBorder = t.borderEnabled end
        t.borderEnabled = nil
    end
    if t.borderThickness ~= nil then
        if t.BorderSize == nil then t.BorderSize = t.borderThickness end
        t.borderThickness = nil
    end
    if t.borderInset ~= nil then
        if t.BorderInset == nil then t.BorderInset = t.borderInset end
        t.borderInset = nil
    end
end





local function renameSquareBorderKeys(t)
    if type(t) ~= "table" then return end

    if t.showBorder ~= nil then
        if t.ShowBorder == nil then t.ShowBorder = t.showBorder end
        t.showBorder = nil
    end
    if t.borderThickness ~= nil then
        if t.BorderSize == nil then t.BorderSize = t.borderThickness end
        t.borderThickness = nil
    end
    if t.borderInset ~= nil then
        if t.BorderInset == nil then t.BorderInset = t.borderInset end
        t.borderInset = nil
    end
end




local function renameBarBorderKeys(t)
    if type(t) ~= "table" then return end

    if t.showBorder ~= nil then
        if t.ShowBorder == nil then t.ShowBorder = t.showBorder end
        t.showBorder = nil
    end
    if t.borderThickness ~= nil then
        if t.BorderSize == nil then t.BorderSize = t.borderThickness end
        t.borderThickness = nil
    end
    if t.borderColor ~= nil then
        if t.BorderColor == nil then t.BorderColor = t.borderColor end
        t.borderColor = nil
    end
end





local function renameBorderTypeKeys(t)
    if type(t) ~= "table" then return end





    if t.style == nil then return end
    local thickness = t.thickness or 2
    local inset     = t.inset or 0
    local color     = t.color or { r = 0, g = 0, b = 0, a = 1 }
    local legacy    = { Solid = "SOLID", Glow = "GLOW", Pulse = "SOLID" }
    local style     = legacy[t.style] or t.style or "SOLID"


    if t.ShowBorder  == nil then t.ShowBorder  = true  end
    if t.BorderInset == nil then t.BorderInset = inset end
    if t.BorderColor == nil then t.BorderColor = color end
    if t.BorderStyle == nil then
        if style == "GLOW" then
            t.BorderStyle = "TEXTURE"
            if t.BorderTexture == nil then t.BorderTexture = "DF Glow" end
            if t.BorderSize    == nil then t.BorderSize    = thickness end
        elseif style == "DASHED" or style == "ANIMATED" then




            t.BorderStyle = "SOLID"
            if t.BorderSize == nil then t.BorderSize = thickness end
        elseif style == "CORNERS" then
            t.BorderStyle = "SOLID"
            if t.BorderSize == nil then t.BorderSize = 0 end
            if t.BorderAnimationType == nil then
                t.BorderAnimationType      = "CORNERS_ONLY"
                t.BorderAnimationThickness = thickness
                t.BorderAnimationColor     = color
            end
        else
            t.BorderStyle = "SOLID"
            if t.BorderSize == nil then t.BorderSize = thickness end
        end
    elseif t.BorderSize == nil then

        t.BorderSize = thickness
    end

    t.style = nil; t.thickness = nil; t.inset = nil; t.color = nil
end

local function MigrateIconBorderKeysOnAuras(specAuras)
    if type(specAuras) ~= "table" then return end
    for _, auraCfg in pairs(specAuras) do
        if type(auraCfg) == "table" then

            if auraCfg.icon then renameIconBorderKeys(auraCfg.icon) end
            if auraCfg.square then renameSquareBorderKeys(auraCfg.square) end
            if auraCfg.bar then renameBarBorderKeys(auraCfg.bar) end
            if auraCfg.border then renameBorderTypeKeys(auraCfg.border) end


            if auraCfg.indicators then
                for _, ind in ipairs(auraCfg.indicators) do
                    if ind.type == "icon" then
                        renameIconBorderKeys(ind)
                    elseif ind.type == "square" then
                        renameSquareBorderKeys(ind)
                    elseif ind.type == "bar" then
                        renameBarBorderKeys(ind)
                    elseif ind.type == "border" then
                        renameBorderTypeKeys(ind)
                    end
                end
            end
        end
    end
end






local function MigrateBorderKeysOnAurasTable(auras)
    if type(auras) ~= "table" then return end
    for _, val in pairs(auras) do
        if type(val) == "table" then
            if val.priority ~= nil or val.indicators ~= nil or val.icon ~= nil then
                MigrateIconBorderKeysOnAuras(auras)
            else
                for _, specAuras in pairs(auras) do
                    MigrateIconBorderKeysOnAuras(specAuras)
                end
            end
        end
        break
    end
end

local function MigrateAuraDesignerIconBorderKeys(modeDb)
    local adDB = modeDb and modeDb.auraDesigner
    if adDB and adDB.auras then
        MigrateBorderKeysOnAurasTable(adDB.auras)
    end
end






local function MigrateAuraDesignerPresetBorderKeys(profile)
    local presets = profile and profile.auraDesignerPresets
    if type(presets) ~= "table" then return end
    for _, preset in pairs(presets) do
        if type(preset) == "table" then
            MigrateBorderKeysOnAurasTable(preset.auras)
        end
    end
end

DF.MigrateAuraDesignerIconBorderKeys   = MigrateAuraDesignerIconBorderKeys
DF.MigrateAuraDesignerPresetBorderKeys = MigrateAuraDesignerPresetBorderKeys









local function MigrateBorderKeysLazy(adDB)
    if type(adDB) ~= "table" or adDB._borderKeysFoldedV1 then return end
    if adDB.auras then MigrateBorderKeysOnAurasTable(adDB.auras) end
    adDB._borderKeysFoldedV1 = true
end
DF.MigrateAuraDesignerBorderKeysLazy = MigrateBorderKeysLazy









local function MigrateInstancesLazy(adDB)
    if type(adDB) ~= "table" or adDB._instancesFoldedV1 then return end
    if DF.MigrateAuraDesignerToInstances and adDB.auras then
        DF.MigrateAuraDesignerToInstances({ auraDesigner = adDB })
    end
    adDB._instancesFoldedV1 = true
end
DF.MigrateAuraDesignerInstancesLazy = MigrateInstancesLazy








local function FlipAuraPriority(auraCfg)
    if type(auraCfg) == "table" and type(auraCfg.priority) == "number" then
        local p = math.floor(auraCfg.priority + 0.5)
        if p < 1 then p = 1 elseif p > 10 then p = 10 end
        auraCfg.priority = 11 - p
    end
end
local function MigratePrioritiesLazy(adDB)
    if type(adDB) ~= "table" or adDB._priorityHigherWinsV1 then return end
    local auras = adDB.auras
    if type(auras) == "table" then

        for _, val in pairs(auras) do
            if type(val) == "table" then
                if val.priority ~= nil or val.indicators ~= nil or val.icon ~= nil then
                    for _, auraCfg in pairs(auras) do FlipAuraPriority(auraCfg) end
                else
                    for _, specAuras in pairs(auras) do
                        if type(specAuras) == "table" then
                            for _, auraCfg in pairs(specAuras) do FlipAuraPriority(auraCfg) end
                        end
                    end
                end
            end
            break
        end
    end
    adDB._priorityHigherWinsV1 = true
end
DF.MigrateAuraDesignerPrioritiesLazy = MigratePrioritiesLazy





local function ShiftIndicatorLevels(auraCfg)
    if type(auraCfg) ~= "table" then return end
    local inds = auraCfg.indicators
    if type(inds) ~= "table" then return end
    for _, ind in pairs(inds) do
        if type(ind) == "table" and tonumber(ind.frameLevel) then
            ind.frameLevel = tonumber(ind.frameLevel) + 40
        end
    end
end
local function MigrateAbsoluteLevelsLazy(adDB)
    if type(adDB) ~= "table" or adDB._absoluteFrameLevelV1 then return end
    local auras = adDB.auras
    if type(auras) == "table" then

        for _, val in pairs(auras) do
            if type(val) == "table" then
                if val.priority ~= nil or val.indicators ~= nil or val.icon ~= nil then
                    for _, auraCfg in pairs(auras) do ShiftIndicatorLevels(auraCfg) end
                else
                    for _, specAuras in pairs(auras) do
                        if type(specAuras) == "table" then
                            for _, auraCfg in pairs(specAuras) do ShiftIndicatorLevels(auraCfg) end
                        end
                    end
                end
            end
            break
        end
    end
    adDB._absoluteFrameLevelV1 = true
end




























local function ResetSeededIndicatorLevels(auraCfg)
    if type(auraCfg) ~= "table" then return end
    local inds = auraCfg.indicators
    if type(inds) ~= "table" then return end
    for _, ind in pairs(inds) do
        if type(ind) == "table" and tonumber(ind.frameLevel) == 70 then
            ind.frameLevel = 40
        end
    end
end
local function MigrateAbsoluteLevelsV2Lazy(adDB)
    if type(adDB) ~= "table" or adDB._absoluteFrameLevelV2 then return end

    local defs = adDB.defaults
    if type(defs) == "table" and tonumber(defs.indicatorFrameLevel) == 30 then
        defs.indicatorFrameLevel = 40
    end

    local auras = adDB.auras
    if type(auras) == "table" then

        for _, val in pairs(auras) do
            if type(val) == "table" then
                if val.priority ~= nil or val.indicators ~= nil or val.icon ~= nil then
                    for _, auraCfg in pairs(auras) do ResetSeededIndicatorLevels(auraCfg) end
                else
                    for _, specAuras in pairs(auras) do
                        if type(specAuras) == "table" then
                            for _, auraCfg in pairs(specAuras) do ResetSeededIndicatorLevels(auraCfg) end
                        end
                    end
                end
            end
            break
        end
    end

    adDB._absoluteFrameLevelV2 = true
end

DF.MigrateAuraDesignerAbsoluteLevelsLazy = MigrateAbsoluteLevelsLazy
DF.MigrateAuraDesignerAbsoluteLevelsV2Lazy = MigrateAbsoluteLevelsV2Lazy



















local BURYING_STRATA = { BACKGROUND = true, LOW = true }

local function ClearIndicatorStrata(auraCfg, counter)
    if type(auraCfg) ~= "table" then return end
    local inds = auraCfg.indicators
    if type(inds) == "table" then
        for _, ind in pairs(inds) do
            if type(ind) == "table" and BURYING_STRATA[ind.frameStrata] then
                ind.frameStrata = nil
                counter.n = counter.n + 1
            end
        end
    end
    for _, k in ipairs({ "icon", "square", "bar" }) do
        local t = auraCfg[k]
        if type(t) == "table" and BURYING_STRATA[t.frameStrata] then
            t.frameStrata = nil
            counter.n = counter.n + 1
        end
    end
end

local function MigrateIndicatorStrataLazy(adDB)
    if type(adDB) ~= "table" or adDB._indicatorStrataV1 then return end
    local counter = { n = 0 }




    local auras = adDB.auras
    if type(auras) == "table" then
        for _, val in pairs(auras) do
            if type(val) == "table" then
                if val.priority ~= nil or val.indicators ~= nil or val.icon ~= nil then
                    for _, auraCfg in pairs(auras) do ClearIndicatorStrata(auraCfg, counter) end
                else
                    for _, specAuras in pairs(auras) do
                        if type(specAuras) == "table" then
                            for _, auraCfg in pairs(specAuras) do ClearIndicatorStrata(auraCfg, counter) end
                        end
                    end
                end
            end
            break
        end
    end


    if type(adDB.otherAuras) == "table" then
        for _, auraCfg in pairs(adDB.otherAuras) do ClearIndicatorStrata(auraCfg, counter) end
    end



    local defs = adDB.defaults
    if type(defs) == "table" then
        if BURYING_STRATA[defs.indicatorFrameStrata] then
            defs.indicatorFrameStrata = "INHERIT"
            counter.n = counter.n + 1
        end
    end

    if counter.n > 0 and DF.Debug then
        DF:Debug("AD", "indicator strata: cleared %d stranded value(s) onto the frame's own strata", counter.n)
    end
    adDB._indicatorStrataV1 = true
end

DF.MigrateAuraDesignerIndicatorStrataLazy = MigrateIndicatorStrataLazy




















local function MigrateDefaultRefreshLazy(adDB)
    if type(adDB) ~= "table" or adDB._adDefaultRefreshV1 then return end
    local d = adDB.defaults
    if type(d) == "table" then
        if d.durationFont == "Friz Quadrata TT" then d.durationFont = "DF Roboto SemiBold" end
        if d.stackFont    == "Friz Quadrata TT" then d.stackFont    = "DF Roboto SemiBold" end
        if d.durationOutline == "OUTLINE" then d.durationOutline = "SHADOW;OUTLINE" end
        if d.stackOutline    == "OUTLINE" then d.stackOutline    = "SHADOW;OUTLINE" end
        if d.durationScale == 1 then d.durationScale = 1.2 end
        if d.stackX == 0 then d.stackX = 2 end
        if d.stackY == 0 then d.stackY = -2 end
    end
    adDB._adDefaultRefreshV1 = true
end





























local function MergeAuraConfig(dst, src)
    local remap = {}
    if type(src.indicators) == "table" then
        if type(dst.indicators) ~= "table" then dst.indicators = {} end



        local nextID = dst.nextIndicatorID or 1
        for _, inst in ipairs(dst.indicators) do
            if type(inst.id) == "number" and inst.id >= nextID then nextID = inst.id + 1 end
        end
        for _, inst in ipairs(src.indicators) do
            local oldID = inst.id
            inst.id = nextID
            if oldID ~= nil then remap[oldID] = nextID end
            nextID = nextID + 1
            tinsert(dst.indicators, inst)
        end
        dst.nextIndicatorID = nextID
    end



    for k, v in pairs(src) do
        if k ~= "indicators" and k ~= "nextIndicatorID" and dst[k] == nil then
            dst[k] = v
        end
    end
    return remap
end

local function MigrateOrphanAuraKeysLazy(adDB)
    if type(adDB) ~= "table" or adDB._adOrphanAuraKeysV1 then return end
    local auras = adDB.auras
    if type(auras) ~= "table" then
        adDB._adOrphanAuraKeysV1 = true
        return
    end
    local R = DF.FilterRegistry
    if not (R and R.GetSpellByName and Adapter and Adapter.GetSpecIdentity) then


        return
    end

    local repaired = 0
    for spec, pool in pairs(auras) do
        local ident = type(pool) == "table" and Adapter:GetSpecIdentity(spec)
        if ident then


            local moves
            for key, cfg in pairs(pool) do
                if type(key) == "string" and type(cfg) == "table"
                    and not ident.byName[key]
                    and not key:find("^#") and not key:find("^@") then
                    local rec = R:GetSpellByName(key)
                    if rec then
                        local owner = ident.byID[rec.id]
                        if not owner and rec.alts then
                            for _, altID in ipairs(rec.alts) do
                                owner = ident.byID[altID]
                                if owner then break end
                            end
                        end
                        if owner and owner ~= key then
                            moves = moves or {}
                            moves[#moves + 1] = { from = key, to = owner }
                        end
                    end
                end
            end

            for _, mv in ipairs(moves or {}) do
                local src = pool[mv.from]
                local remap
                if pool[mv.to] then
                    remap = MergeAuraConfig(pool[mv.to], src)
                else
                    pool[mv.to] = src
                end
                pool[mv.from] = nil
                repaired = repaired + 1


                local groups = adDB.layoutGroups and adDB.layoutGroups[spec]
                if type(groups) == "table" then
                    for _, group in pairs(groups) do
                        if type(group) == "table" and type(group.members) == "table" then
                            for _, m in ipairs(group.members) do
                                if m.auraName == mv.from then
                                    m.auraName = mv.to
                                    if remap and remap[m.indicatorID] then
                                        m.indicatorID = remap[m.indicatorID]
                                    end
                                end
                            end
                        end
                    end
                end

                if DF.DebugWarn then
                    if DF:DebugActive("AD") then
                        DF:DebugWarn("AD", "orphan aura key repaired: %s[%q] -> %q",
                            tostring(spec), mv.from, mv.to)
                    end
                end
            end
        end
    end

    if repaired > 0 and DF.Debug then
        DF:Debug("AD", "orphan aura keys: %d config(s) rekeyed onto their curated spell", repaired)
    end
    adDB._adOrphanAuraKeysV1 = true
end
DF.MigrateAuraDesignerDefaultRefreshLazy = MigrateDefaultRefreshLazy
DF.MigrateAuraDesignerOrphanAuraKeysLazy = MigrateOrphanAuraKeysLazy