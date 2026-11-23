local addonName, DF = ...












local pairs, ipairs = pairs, ipairs

DF.AuraDesigner = DF.AuraDesigner or {}

local AuraAdapter = {}
DF.AuraDesigner.Adapter = AuraAdapter


local identityCache = {}


local selfOnlyCache = {}



local trackableCache = {}



local allTrackableCache = nil



function AuraAdapter:InvalidateSpecCache()
    identityCache = {}
    selfOnlyCache = {}
    trackableCache = {}
    allTrackableCache = nil
end


























function AuraAdapter:GetSpecIdentity(spec)
    if not spec then return nil end
    local cached = identityCache[spec]
    if cached then return cached end

    local AD = DF.AuraDesigner
    local specIDs = AD.SpellIDs and AD.SpellIDs[spec]
    local alts = AD.AlternateSpellIDs and AD.AlternateSpellIDs[spec]
    if not specIDs and not alts then return nil end

    local byName, byID = {}, {}

    local function add(name, id)
        if type(id) ~= "number" then return end
        local set = byName[name]
        if not set then set = {}; byName[name] = set end
        for _, have in ipairs(set) do
            if have == id then return end
        end
        set[#set + 1] = id


        if byID[id] == nil then byID[id] = name end
    end



    if specIDs then
        for name, id in pairs(specIDs) do
            if type(id) == "table" then
                for _, sub in ipairs(id) do add(name, sub) end
            else
                add(name, id)
            end
        end
    end



    local hasCuratedAlts = {}
    if alts then
        for altID, name in pairs(alts) do
            hasCuratedAlts[name] = true
            add(name, altID)
        end
    end








    local R = DF.FilterRegistry
    if not (R and R.ByID) then
        return { byName = byName, byID = byID }
    end





    local names = {}
    for name in pairs(byName) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        if not hasCuratedAlts[name] then
            local ids = byName[name]


            local rec = R.ByID[ids[1]]
            if rec then





                add(name, rec.id)
                if rec.alts then
                    for _, altID in ipairs(rec.alts) do add(name, altID) end
                end
            end
        end
    end

    identityCache[spec] = { byName = byName, byID = byID }
    return identityCache[spec]
end



function AuraAdapter:GetAuraSpellIDs(spec, auraName)
    local ident = self:GetSpecIdentity(spec)
    return ident and ident.byName[auraName] or nil
end



function AuraAdapter:GetAuraNameForSpellID(spec, spellID)
    local ident = self:GetSpecIdentity(spec)
    return ident and ident.byID[spellID] or nil
end











function AuraAdapter:IsSelfOnlyAura(spec, auraName)
    if not (spec and auraName) then return false end
    local names = selfOnlyCache[spec]
    if not names then
        names = {}
        local t = DF.AuraDesigner.SelfOnlySpellIDs and DF.AuraDesigner.SelfOnlySpellIDs[spec]
        if t then
            for _, name in pairs(t) do names[name] = true end
        end
        selfOnlyCache[spec] = names
    end
    return names[auraName] == true
end






function AuraAdapter:GetSpecDisplayName(specKey)
    local info = DF.AuraDesigner.SpecInfo[specKey]
    return info and info.display or specKey
end



local POOL_COLOR = { 0.62, 0.62, 0.62 }














function AuraAdapter:GetTrackableAuras(specKey)
    if not specKey then return {} end
    local cached = trackableCache[specKey]
    if cached then return cached end

    local list = {}
    local usedIDs, usedNames = {}, {}


    local curated = DF.AuraDesigner.TrackableAuras[specKey]
    if curated then
        for _, info in ipairs(curated) do
            list[#list + 1] = info
            usedNames[info.name] = true
            if info.display then usedNames[info.display] = true end
        end
        local specIDs = DF.AuraDesigner.SpellIDs[specKey]
        if specIDs then
            for _, id in pairs(specIDs) do usedIDs[id] = true end
        end
        local alts = DF.AuraDesigner.AlternateSpellIDs[specKey]
        if alts then
            for altID in pairs(alts) do usedIDs[altID] = true end
        end
    end


    local R = DF.FilterRegistry
    local info = DF.AuraDesigner.SpecInfo[specKey]
    local class = info and info.class
    if class and R and R.Spells and R.GetSpellDisplay then
        for _, rec in ipairs(R.Spells) do
            if rec.class == class or rec.class == "ALL" then
                local dup = usedIDs[rec.id]
                if not dup and rec.alts then
                    for _, altID in ipairs(rec.alts) do
                        if usedIDs[altID] then dup = true; break end
                    end
                end
                if not dup then
                    local display, icon = R:GetSpellDisplay(rec)
                    if not usedNames[rec.n] and not usedNames[display] then
                        list[#list + 1] = {
                            name = rec.n,
                            display = display,
                            color = POOL_COLOR,
                            icon = icon,
                            spellID = rec.id,
                            class = rec.class,
                        }
                        usedNames[rec.n] = true
                        usedNames[display] = true
                    end
                end
            end
        end
    end

    trackableCache[specKey] = list
    return list
end








function AuraAdapter:GetAllTrackableAuras()
    if allTrackableCache then return allTrackableCache end
    local list = {}
    local R = DF.FilterRegistry
    if R and R.Spells and R.GetSpellDisplay then
        for _, rec in ipairs(R.Spells) do
            local display, icon = R:GetSpellDisplay(rec)
            list[#list + 1] = {
                name = rec.n,
                display = display,
                color = POOL_COLOR,
                icon = icon,
                spellID = rec.id,
                class = rec.class or "ALL",
            }
        end
    end
    allTrackableCache = list
    return list
end






function AuraAdapter:GetPlayerSpec()
    local _, englishClass = UnitClass("player")
    local specIndex = C_SpecializationInfo.GetSpecialization() or nil
    if not englishClass or not specIndex then return nil end

    local key = englishClass .. "_" .. specIndex
    return DF.AuraDesigner.SpecMap[key]
end
















function DF:IsAuraDesignerEnabled(frame)
    if not frame then return false end





    if frame.isPetFrame then return false end




    if frame.dfStandalone and type(frame.dfDB) == "table" then
        return frame.dfDB.auraDesignerEnabled == true
    end
    if frame.dfAuraPresetOverride then
        local adDB = DF.ResolveAuraDesigner and DF:ResolveAuraDesigner(frame)
        return (adDB and adDB.enabled) and true or false
    end
    if not DF.IsAuraDesignerEnabledForMode then return false end
    local mode = (DF.DesignerFrameMode and DF:DesignerFrameMode(frame)) or "party"
    return DF:IsAuraDesignerEnabledForMode(mode)
end
