







local DF = DandersFrames
local L = DF.L
local GUI = DF.GUI
local Adapter = DF.AuraDesigner.Adapter
local S = DF.AuraDesigner._uiState
local P = DF.AuraDesigner._priv
local C_ELEMENT = GUI.Colors.element
local C_BORDER = GUI.Colors.border
local C_HOVER = GUI.Colors.hover
local C_TEXT = GUI.Colors.text
local C_TEXT_DIM = GUI.Colors.textDim

local C_NOTICE = GUI.Colors.notice
local OPTS = P.OPTS
local GetAuraDesignerDB = P.GetAuraDesignerDB
local GetThemeColor = P.GetThemeColor

local ApplyBackdrop = P.ApplyBackdrop
local CreateCardShell = P.CreateCardShell
local ShowBuffCoexistPopup = P.ShowBuffCoexistPopup
local ResolveSpec = P.ResolveSpec
local IsOtherTab = P.IsOtherTab
local IsPIHelperTab = P.IsPIHelperTab
local ShowsOthersOnly = P.ShowsOthersOnly
local IsDebuffTab = P.IsDebuffTab
local CurrentAuraPool = P.CurrentAuraPool
local PoolKeyPrefix = P.PoolKeyPrefix
local OtherPoolDisplayName = P.OtherPoolDisplayName
local CrossPoolTrackedIDs = P.CrossPoolTrackedIDs
local EnsureTypeConfig = P.EnsureTypeConfig
local TYPE_DEFAULTS = P.TYPE_DEFAULTS
local CreateIndicatorInstance = P.CreateIndicatorInstance
local RemoveIndicatorInstance = P.RemoveIndicatorInstance
local RefreshLiveFramesThrottled = P.RefreshLiveFramesThrottled
local AddDurationColorsLink = P.AddDurationColorsLink
local CreateInstanceProxy = P.CreateInstanceProxy
local CreateProxy = P.CreateProxy
local OpenFilterPicker = P.OpenFilterPicker
local CreateAuraProxy = P.CreateAuraProxy
local GetAuraWarningKey = P.GetAuraWarningKey
local AttachWarningBadge = P.AttachWarningBadge
local WithConfiguredAdHocAuras = P.WithConfiguredAdHocAuras
local GetAuraIcon = P.GetAuraIcon
local GetFrameEffectTriggers = P.GetFrameEffectTriggers
local GetEffectConditionGroups = P.GetEffectConditionGroups
local GetEffectConditionMode = P.GetEffectConditionMode
local SetEffectConditionMode = P.SetEffectConditionMode
local AddEffectConditionGroup = P.AddEffectConditionGroup
local RemoveEffectConditionGroup = P.RemoveEffectConditionGroup
local AddEffectTriggerToGroup = P.AddEffectTriggerToGroup
local RemoveEffectTriggerFromGroup = P.RemoveEffectTriggerFromGroup
local EffectChainLinkCount = P.EffectChainLinkCount
local CloseADPicker = P.CloseADPicker
local GetIndicatorLayoutGroup = P.GetIndicatorLayoutGroup
local GetLayoutGroupByID = P.GetLayoutGroupByID
local AddGroupMember = P.AddGroupMember
local anchorDots = P.anchorDots
local ANCHOR_POSITIONS = P.ANCHOR_POSITIONS
local expandedCards = P.expandedCards
local tabButtons = P.tabButtons
local mainTabButtons = P.mainTabButtons
local BADGE_COLORS = P.BADGE_COLORS
local CollectAllEffects = P.CollectAllEffects
local IsAuraTypePlaced = P.IsAuraTypePlaced
local dragState = P.dragState
local RefreshPlacedIndicators = P.RefreshPlacedIndicators
local RefreshPreviewEffects = P.RefreshPreviewEffects
local BuildTypeContent = P.BuildTypeContent






































local PIH_K = {}
PIH_K.FILTERS  = {
    cooldowns  = "Power Infusion Helper",
    amplifiers = "Power Infusion Helper (amplifiers)",
    infused    = "Power Infusion Helper (infused)",





    racials    = "Power Infusion Helper (racials)",
}

PIH_K.PI_SPELL_ID  = 10060
















PIH_K.RACIAL_IDS  = {
    273104,
    274739,
    20572,
    26297,
}

PIH_K.SEED  = {
    cooldowns  = { "offensiveCooldowns" },
    amplifiers = { potions = "consumables", trinkets = "trinketsItems" },
}






PIH_K.EXCLUDE  = {



    [442204] = true,


    [325153] = true,


    [1234189] = true,








    [202770] = true,
    [357210] = true,
    [204066] = true,
}




PIH_K.EXTRA_IDS  = {
    31884,
}



local function pihSeedRecords()
    local R = DF.FilterRegistry
    local out, seen = {}, {}
    for _, catKey in ipairs(PIH_K.SEED.cooldowns) do
        for _, rec in ipairs((R and R.ByCategory and R.ByCategory[catKey]) or {}) do
            if rec.id and not PIH_K.EXCLUDE[rec.id] and not seen[rec.id] then
                seen[rec.id] = true
                out[#out + 1] = rec
            end
        end
    end
    for _, id in ipairs(PIH_K.EXTRA_IDS) do
        local rec = R and R.ByID and R.ByID[id]
        if rec and rec.id and not seen[rec.id] then
            seen[rec.id] = true
            out[#out + 1] = rec
        end
    end
    return out
end







local function pihSeedIDs()
    local out = {}
    for _, rec in ipairs(pihSeedRecords()) do out[#out + 1] = rec.id end
    return out
end


















PIH_K.SIGNALS  = {
    burst   = { surface = "border", color = { 1.00, 0.82, 0.25 }, list = "cooldowns" },
    infused = { surface = "icon",   color = { 0.55, 0.35, 0.95 }, list = "infused"   },
}









local function pihColorKey(surface)
    return (surface == "border") and "BorderColor" or "color"
end




































local function pihLabel(key, cfg)
    if key == "infused" then return L["PI Helper — Already has active Power Infusion"] end
    if key ~= "burst" then return nil end
    if type(cfg) == "table" and cfg.type == "icon" then
        return cfg.staticSpellID and L["PI Helper — PI Icon"] or L["PI Helper — Icon"]
    end
    return L["PI Helper"]
end



P.PIH_SignalLabel = pihLabel

local function pihFilterIdByName(name)
    local R = DF.FilterRegistry
    if not (R and R.ReadStore) then return nil end
    local store = R:ReadStore()
    for id, f in pairs((store and store.customFilters) or {}) do
        if f and f.name == name then return id end
    end
    return nil
end







local function pihEnsureFilter(name, presetKeys, extraIDs, wipeFirst)
    local R = DF.FilterRegistry
    if not (R and R.CreateCustomFilter) then return nil end
    local existing = pihFilterIdByName(name)
    local id = existing or R:CreateCustomFilter(name)
    if not id then return nil end
    if wipeFirst then
        local f = R:GetCustomFilter(id)
        if f then f.spells, f.rawIDs = {}, {} end
    end



    if (not existing) or wipeFirst then
        for _, catKey in ipairs(presetKeys or {}) do
            local recs = R.ByCategory and R.ByCategory[catKey]
            for _, rec in ipairs(recs or {}) do R:AddSpellToCustom(id, rec.id) end
        end
        for _, sid in ipairs(extraIDs or {}) do R:AddSpellToCustom(id, sid) end
    end










    do
        local defaults = {}
        for _, catKey in ipairs(presetKeys or {}) do
            for _, rec in ipairs((R.ByCategory and R.ByCategory[catKey]) or {}) do
                defaults[#defaults + 1] = rec.id
            end
        end
        for _, sid in ipairs(extraIDs or {}) do defaults[#defaults + 1] = sid end
        if R.SetCuratedDefaults then R:SetCuratedDefaults(id, defaults) end
    end
    return id
end









local function pihEnsureRacialFilter()
    return pihEnsureFilter(PIH_K.FILTERS.racials, nil, PIH_K.RACIAL_IDS)
end









local function pihCustomFilterIDs(cfId, everything)
    local R = DF.FilterRegistry
    local f = cfId and R and R.GetCustomFilter and R:GetCustomFilter(cfId)
    if not f then return nil end
    local out = {}
    for _, bucket in ipairs({ f.spells, f.rawIDs }) do
        for sid in pairs(bucket or {}) do
            if everything or not R.IsCustomSpellEnabled or R:IsCustomSpellEnabled(cfId, sid) then
                out[#out + 1] = sid
            end
        end
    end
    return out
end




















local function pihOtherPoolRead()
    local adDB = GetAuraDesignerDB()
    local pool = adDB and adDB.otherAuras
    return (type(pool) == "table") and pool or nil
end

local function pihOtherPoolWrite()
    return P.GetOtherAuras and P.GetOtherAuras() or nil
end











PIH_K.RANK  = {
    border = 1, healthbar = 2, background = 3, nametext = 4, healthtext = 5,
    icon = 6, square = 7, bar = 8,
}
local function pihSurfaceRank(typeKey) return PIH_K.RANK[typeKey] or 99 end

local function pihFoundAll()
    local out = {}
    local pool = pihOtherPoolRead()
    if type(pool) ~= "table" then return out end
    local keys = P.FRAME_LEVEL_TYPE_KEYS or {}
    for auraName, auraCfg in pairs(pool) do
        if type(auraCfg) == "table" then
            for _, typeKey in ipairs(keys) do
                local cfg = auraCfg[typeKey]
                if type(cfg) == "table" and cfg.pihSignal then
                    local l = out[cfg.pihSignal] or {}
                    l[#l + 1] = { auraName = auraName, typeKey = typeKey, cfg = cfg }
                    out[cfg.pihSignal] = l
                end
            end
            for _, inst in ipairs(auraCfg.indicators or {}) do
                if type(inst) == "table" and inst.pihSignal then
                    local l = out[inst.pihSignal] or {}
                    l[#l + 1] = { auraName = auraName, typeKey = inst.type,
                                  cfg = inst, indicatorID = inst.id }
                    out[inst.pihSignal] = l
                end
            end
        end
    end
    for _, l in pairs(out) do
        table.sort(l, function(a, b) return pihSurfaceRank(a.typeKey) < pihSurfaceRank(b.typeKey) end)
    end
    return out
end

local function pihFound()
    local out = {}
    local pool = pihOtherPoolRead()
    if type(pool) ~= "table" then return out end
    local keys = P.FRAME_LEVEL_TYPE_KEYS or {}
    for auraName, auraCfg in pairs(pool) do
        if type(auraCfg) == "table" then
            for _, typeKey in ipairs(keys) do
                local cfg = auraCfg[typeKey]
                if type(cfg) == "table" and cfg.pihSignal then
                    out[cfg.pihSignal] = { auraName = auraName, typeKey = typeKey, cfg = cfg }
                end
            end



            for _, inst in ipairs(auraCfg.indicators or {}) do
                if type(inst) == "table" and inst.pihSignal then
                    out[inst.pihSignal] = { auraName = auraName, typeKey = inst.type,
                                            cfg = inst, indicatorID = inst.id }
                end
            end
        end
    end
    return out
end






























local function pihAllGroupStores(adDB)
    local out = {}
    if type(adDB.otherLayoutGroups) == "table" then out[#out + 1] = adDB.otherLayoutGroups end
    local lg = adDB.layoutGroups
    if type(lg) == "table" then



        if type(lg[1]) == "table" and lg[1].id then
            out[#out + 1] = lg
        else
            for _, arr in pairs(lg) do
                if type(arr) == "table" then out[#out + 1] = arr end
            end
        end
    end
    return out
end

local function pihAllAuraPools(adDB)
    local out = {}
    if type(adDB.otherAuras) == "table" then out[#out + 1] = adDB.otherAuras end
    if type(adDB.auras) == "table" then

        for _, poolT in pairs(adDB.auras) do
            if type(poolT) == "table" then out[#out + 1] = poolT end
        end
    end
    return out
end

















function S.PIH_PreviewPool()
    local out = {}
    local pool = pihOtherPoolRead()
    if type(pool) ~= "table" then return out end
    local keys = P.FRAME_LEVEL_TYPE_KEYS or {}
    for auraName, auraCfg in pairs(pool) do
        if type(auraCfg) == "table" then
            local mine = false
            for _, typeKey in ipairs(keys) do
                local cfg = auraCfg[typeKey]
                if type(cfg) == "table" and cfg.pihSignal then mine = true break end
            end
            if not mine then
                for _, inst in ipairs(auraCfg.indicators or {}) do
                    if type(inst) == "table" and inst.pihSignal then mine = true break end
                end
            end
            if mine then out[auraName] = auraCfg end
        end
    end
    return out
end



function P.PIH_Exists()
    return next(pihFound()) ~= nil
end








function P.PIH_Settings()
    local adDB = GetAuraDesignerDB()
    if not adDB then return {} end



    adDB.pihelper = adDB.pihelper or
        { roles = { TANK = true, HEALER = true }, gateEnabled = true }
    adDB.pihelper.roles = adDB.pihelper.roles or {}
    return adDB.pihelper
end



















function P.PIH_IsEnabled()
    local s = P.PIH_Settings()
    if s.enabled == nil then s.enabled = P.PIH_Exists() end
    return s.enabled and true or false
end

function P.PIH_Apply()
    local s = P.PIH_Settings()
    if DF.AuraContainer and DF.AuraContainer.SetHelperExcludedRoles then
        local any = false
        for _ in pairs(s.roles or {}) do any = true break end
        DF.AuraContainer.SetHelperExcludedRoles(any and s.roles or nil)
    end











    if DF.AuraContainer and DF.AuraContainer.SetHelperAllowedPlayers then
        local map
        if s.playersOn ~= false then
            for _, fullName in ipairs(s.players or {}) do
                if type(fullName) == "string" and fullName ~= "" then
                    map = map or {}
                    map[fullName] = true
                end
            end
        end
        DF.AuraContainer.SetHelperAllowedPlayers(map)
    end
    local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine




    if Engine and Engine.PIH_SetCombatOnly then Engine:PIH_SetCombatOnly(s.combatOnly == true) end

    if Engine and Engine.PIH_SetGateEnabled then Engine:PIH_SetGateEnabled(s.gateEnabled ~= false) end



    if Engine and Engine.PIH_SetEnabled then Engine:PIH_SetEnabled(P.PIH_IsEnabled()) end


    if P.PIH_ApplySound then P.PIH_ApplySound() end

    if Engine and Engine.PIH_SyncWatcher then Engine:PIH_SyncWatcher() end
end


















local function pihRefresh()








    if not P.PIH_Exists() then
        local E2 = DF.AuraDesigner and DF.AuraDesigner.Engine
        if E2 and E2.PIH_ApplySaved then E2:PIH_ApplySaved() end
    end
    if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
    if DF.UpdateAllFrames then DF:UpdateAllFrames() end
    local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine
    if Engine and Engine.ForceRefreshAllFrames then Engine:ForceRefreshAllFrames() end




    if RefreshPlacedIndicators then RefreshPlacedIndicators() end
    if RefreshPreviewEffects then RefreshPreviewEffects() end
end


















local function pihAmplifierIDs(s, everything)
    local R = DF.FilterRegistry
    local out = {}






    local function addCat(catKey)
        for _, rec in ipairs((R and R.ByCategory and R.ByCategory[catKey]) or {}) do
            if rec.id and (everything or not R.IsSpellEnabled
                or R:IsSpellEnabled(catKey, rec)) then
                out[#out + 1] = rec.id
            end
        end
    end
    if s.potions  then addCat(PIH_K.SEED.amplifiers.potions)  end
    if s.trinkets then addCat(PIH_K.SEED.amplifiers.trinkets) end
    if s.racials  then





        local rids = pihCustomFilterIDs(pihFilterIdByName(PIH_K.FILTERS.racials), everything)
        for _, id in ipairs(rids or PIH_K.RACIAL_IDS) do out[#out + 1] = id end
    end
    return out
end

PIH_K.ALL_AMPLIFIERS  = { potions = true, trinkets = true, racials = true }
























P.PIH_PI_SPELL_ID = PIH_K.PI_SPELL_ID




















function P.PIH_SourceIDs(key)
    if key == "cooldowns" then return pihSeedIDs() end
    local one = { trinkets = false, potions = false, racials = false }
    one[key] = true
    return pihAmplifierIDs(one, true)
end





function P.PIH_IconSourceOn(rec, key)
    if not P.PIH_IconSourceAvailable(key) then return false end
    local ids = P.PIH_SourceIDs(key)
    if not ids[1] then return false end
    local m = type(rec) == "table" and rec.mutedSpellIDs
    if type(m) ~= "table" then return true end
    for _, id in ipairs(ids) do
        if not m[id] then return true end
    end
    return false
end



function P.PIH_IconSourceAvailable(key)
    if key == "cooldowns" then return true end
    return P.PIH_Settings()[key] == true
end

function P.PIH_SetIconSourceOn(rec, key, on)
    if type(rec) ~= "table" then return end
    local ids = P.PIH_SourceIDs(key)
    if on then
        if type(rec.mutedSpellIDs) == "table" then
            for _, id in ipairs(ids) do rec.mutedSpellIDs[id] = nil end


            if not next(rec.mutedSpellIDs) then rec.mutedSpellIDs = nil end
        end
    else
        rec.mutedSpellIDs = rec.mutedSpellIDs or {}
        for _, id in ipairs(ids) do rec.mutedSpellIDs[id] = true end
    end
    pihRefresh()
end













function P.PIH_SetIconShowsAura(rec, on)
    if type(rec) ~= "table" then return end



    if on then
        rec.staticSpellID = nil
    else
        rec.staticSpellID = PIH_K.PI_SPELL_ID
    end
    pihRefresh()
end
























local function pihSyncTriggerExtras(s)
    local R = DF.FilterRegistry
    if not R then return end
    local id = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
    local f = id and R.GetCustomFilter and R:GetCustomFilter(id)
    if not f then return end
    local presets, customs = {}, {}
    if s.trinkets then presets[PIH_K.SEED.amplifiers.trinkets] = true end
    if s.potions  then presets[PIH_K.SEED.amplifiers.potions]  = true end
    if s.racials  then
        local rid = pihFilterIdByName(PIH_K.FILTERS.racials)




        if rid then customs[rid] = true end
    end


    local want = (next(presets) or next(customs))
        and { presets = presets, customs = customs } or nil















    local function sameSet(a, b)
        for k in pairs(a or {}) do if not (b and b[k]) then return false end end
        for k in pairs(b or {}) do if not (a and a[k]) then return false end end
        return true
    end
    local had = f.includes
    local changed = (had == nil) ~= (want == nil)
        or (had and want and not (sameSet(had.presets, want.presets)
                                  and sameSet(had.customs, want.customs)))
    f.includes = want
    if changed and DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
end

local function pihCreateSignal(key, surfaceOverride, showsAura)
    local def = PIH_K.SIGNALS[key]
    if not def then return false, "no such signal" end

















    local existing = pihFoundAll()[key]
    if surfaceOverride then
        for _, hit in ipairs(existing or {}) do
            if hit.typeKey == surfaceOverride then
                if surfaceOverride ~= "icon" then return true, "already on" end


                local pinned = (type(hit.cfg) == "table") and hit.cfg.staticSpellID ~= nil
                if pinned == (not showsAura) then return true, "already on" end
            end
        end
    elseif existing and existing[1] then
        return true, "already on"
    end

    local s = P.PIH_Settings()



    local tgt = surfaceOverride or def.surface

    local cdId = pihEnsureFilter(PIH_K.FILTERS.cooldowns, nil, pihSeedIDs())
    if not cdId then return false, "could not build the cooldown list" end



    pihEnsureRacialFilter()




    s.cooldownFilterID = cdId






    pihSyncTriggerExtras(s)
    local cdRef = DF:MakeADFilterRef("custom", cdId)
    if not cdRef then return false, "could not name the cooldown list" end

    local ref = cdRef
    if def.list == "infused" then
        local infId = pihEnsureFilter(PIH_K.FILTERS.infused, nil, { PIH_K.PI_SPELL_ID })
        if not infId then return false, "could not build the infused list" end
        ref = DF:MakeADFilterRef("custom", infId)
        if not ref then return false, "could not name the infused list" end
    end














    if tgt == "icon" or tgt == "square" or tgt == "bar" then


        local siblings = 0
        if tgt == "icon" then
            for _, hit in ipairs(pihFoundAll()[key] or {}) do
                if hit.typeKey == "icon" then siblings = siblings + 1 end
            end
        end
        local inst = CreateIndicatorInstance and CreateIndicatorInstance(ref, tgt)
        if not inst then return false, "could not create the indicator" end
        inst.pihSignal = key




        inst.othersOnly = (key ~= "infused") or nil

        if tgt == "square" or tgt == "bar" then
            inst.color = { r = def.color[1], g = def.color[2], b = def.color[3], a = 1 }
        end











        if tgt == "icon" then
            inst.staticSpellID = (not showsAura) and PIH_K.PI_SPELL_ID or nil
        end






        if siblings > 0 then
            local step = ((TYPE_DEFAULTS and TYPE_DEFAULTS.icon and TYPE_DEFAULTS.icon.size)
                or 24) + 2
            local a = inst.anchor or ""
            inst.offsetX = (inst.offsetX or 0)
                + (a:find("RIGHT") and -step or step) * siblings
        end






        inst.showStacks = false









        if key == "infused" then inst.anchor = "TOPRIGHT" end
        return true
    end




    local pool = pihOtherPoolRead()
    local occupant = pool and pool[ref] and pool[ref][tgt]
    if type(occupant) == "table" and occupant.pihSignal and occupant.pihSignal ~= key then
        return false, "that surface is already taken by another signal"
    end

    local cfg = EnsureTypeConfig(ref, tgt, pihOtherPoolWrite())
    if not cfg then return false, "could not create the effect" end

    cfg.pihSignal = key
    cfg[pihColorKey(tgt)] = { r = def.color[1], g = def.color[2], b = def.color[3], a = 1 }



    if tgt == "healthbar" then cfg.mode = "Tint" end







    cfg.othersOnly = (key ~= "infused") or nil
    cfg.enabled = true


    cfg.conditions = nil
    return true
end

















local function pihPurgeStrayMarks()
    local adDB = GetAuraDesignerDB()
    if type(adDB) ~= "table" then return 0, 0 end
    local groups, effects = 0, 0














    local keepGroup = P.PIH_IconGroup and P.PIH_IconGroup() or nil
    for _, store in ipairs(pihAllGroupStores(adDB)) do
        for i = #store, 1, -1 do
            local g = store[i]
            if type(g) == "table" and g.pihSignal and g ~= keepGroup then
                table.remove(store, i)


                if P.ForgetGroupExpandState and g.id then P.ForgetGroupExpandState(g.id) end
                groups = groups + 1
            end
        end
    end

    local home = adDB.otherAuras
    for _, poolT in ipairs(pihAllAuraPools(adDB)) do
        if poolT ~= home then
            for auraName, auraCfg in pairs(poolT) do
                if type(auraCfg) == "table" then
                    for _, typeKey in ipairs(P.FRAME_LEVEL_TYPE_KEYS or {}) do
                        local cfg = auraCfg[typeKey]
                        if type(cfg) == "table" and cfg.pihSignal then
                            auraCfg[typeKey] = nil
                            effects = effects + 1
                        end
                    end
                    for i = #(auraCfg.indicators or {}), 1, -1 do
                        local inst = auraCfg.indicators[i]
                        if type(inst) == "table" and inst.pihSignal then
                            table.remove(auraCfg.indicators, i)
                            effects = effects + 1
                        end
                    end



                    if P.AuraHoldsNoEffects and P.AuraHoldsNoEffects(auraCfg) then
                        poolT[auraName] = nil
                    end
                end
            end
        end
    end

    return groups, effects
end










PIH_K.CONTENDED  = { border = true, nametext = true, healthtext = true }








local function pihContends(surface, cfg)
    if type(cfg) ~= "table" or cfg.enabled == false then return false end
    if surface == "border" then
        return cfg.ShowBorder ~= false and cfg.borderMode ~= "custom"
    end
    return cfg.color ~= nil and not cfg.showWhenMissing
end




local function pihPools()
    local out = {}
    local adDB = GetAuraDesignerDB()
    if not adDB then return out end
    local spec = ResolveSpec and ResolveSpec()
    local mine = spec and adDB.auras and adDB.auras[spec]
    if type(mine) == "table" then out[#out + 1] = mine end
    if type(adDB.otherAuras) == "table" then out[#out + 1] = adDB.otherAuras end
    return out
end




local function pihEffectName(auraName, cfg)

    if type(cfg) == "table" and cfg.pihSignal then return pihLabel(cfg.pihSignal) end
    local named = DF.ADFilterRefDisplayName and DF:ADFilterRefDisplayName(auraName)
    return named or auraName
end









function P.PIH_ClashOn(surface)
    if not PIH_K.CONTENDED[surface] then return 0, nil end
    local n, name = 0, nil
    for _, pool in ipairs(pihPools()) do
        for auraName, auraCfg in pairs(pool) do
            if type(auraCfg) == "table" then
                local cfg = auraCfg[surface]
                if type(cfg) == "table" and not cfg.pihSignal and pihContends(surface, cfg) then
                    n = n + 1
                    if not name then name = pihEffectName(auraName, cfg) end
                end
            end
        end
    end
    return n, name
end

































function P.PIH_ClashText(cfg, surface)
    if not PIH_K.CONTENDED[surface] then return nil end
    if not pihContends(surface, cfg) then return nil end
    local n, name = P.PIH_ClashOn(surface)
    if n == 0 then return nil end
    local who = name or L["Another effect"]
    if n > 1 then who = format(L["%s and %d more"], who, n - 1) end
    if surface == "border" then
        return format(
            L["%s already colours the border. Only one can show — tick '%s' on one of them, or move this signal somewhere else."],
            who, L["Give this aura its own border"])
    end
    return format(
        L["%s already colours this text. Only one can show — raise this signal's priority, or move it somewhere else."],
        who)
end












local function pihPlace(key, auraName, surface, carried)


    if surface == "icon" or surface == "square" or surface == "bar" then
        local inst = CreateIndicatorInstance and CreateIndicatorInstance(auraName, surface)
        if not inst then return false end
        inst.pihSignal  = key
        inst.othersOnly = (key ~= "infused") or nil


        if key == "infused" then inst.anchor = "TOPRIGHT" end
        if surface == "icon" then inst.staticSpellID = PIH_K.PI_SPELL_ID end
        if surface == "square" or surface == "bar" then


            local c = carried and carried.colour
            if not c then
                local d = PIH_K.SIGNALS[key] and PIH_K.SIGNALS[key].color
                c = d and { r = d[1], g = d[2], b = d[3], a = 1 } or nil
            end
            if c then inst.color = { r = c.r, g = c.g, b = c.b, a = c.a or 1 } end
        end
        return true
    end
    local cfg = EnsureTypeConfig(auraName, surface, pihOtherPoolWrite())
    if not cfg then return false end
    cfg.pihSignal  = key
    cfg.othersOnly = (key ~= "infused") or nil
    cfg.enabled    = true
    cfg.conditions = carried and carried.conditions or nil




    local c = carried and carried.colour
    if not c then
        local d = PIH_K.SIGNALS[key] and PIH_K.SIGNALS[key].color
        c = d and { r = d[1], g = d[2], b = d[3], a = 1 } or nil
    end
    if c then cfg[pihColorKey(surface)] = { r = c.r, g = c.g, b = c.b, a = c.a or 1 } end
    if surface == "healthbar" then cfg.mode = "Tint" end
    return true
end














function P.PIH_AddSurface(key, surface, showsAura)
    if not PIH_K.SIGNALS[key] then return false, "no such signal" end
    if not surface or surface == "none" then return false, "no surface" end





    local ok, why = pihCreateSignal(key, surface, showsAura)
    if ok then P.PIH_Apply() end
    pihRefresh()
    return ok, why
end

















function P.PIH_ReDerive()
    if P.PIH_Exists() then return end
    local E = DF.AuraDesigner and DF.AuraDesigner.Engine
    if E and E.PIH_ApplySaved then E:PIH_ApplySaved() end
end























PIH_K.ICON_GROUP_NAME  = "PI Helper — Icons"

function P.PIH_IconGroup()
    for _, g in ipairs((P.GetOtherLayoutGroups and P.GetOtherLayoutGroups(false)) or {}) do
        if type(g) == "table" and g.pihSignal then return g end
    end
    return nil
end







function P.PIH_GroupSourceSection(group)
    return {
        header  = L["Show"],
        caption = L["SHOW"],
        build   = function(env)
            local place, host = env.place, env.host
            local defs = {
                { key = "cooldowns", label = L["Class Cooldowns"] },
                { key = "trinkets",  label = L["Trinkets"] },
                { key = "potions",   label = L["Potions"] },
                { key = "racials",   label = L["Racials"] },
            }
            for _, d in ipairs(defs) do
                local key = d.key
                local cb = GUI:CreateCheckbox(host, d.label, nil, nil, nil,
                    function() return P.PIH_GroupSources(group)[key] end,
                    function(v)
                        P.PIH_SetGroupSource(group, key, v)


                        env.Rebuild()
                    end)
                place(cb, 26, { indent = 8 })
            end




            if P.PIH_GroupFollowsTriggers(group) then
                local note = GUI:CreateNote(host, L["Following the Triggers tab. Changing one of these stops that."])
                note.fullRow = true
                place(note, 34, { indent = 8, stretch = true })
            else
                local btn = GUI:CreateButton(host, L["Follow Triggers"], 120, 20, function()
                    P.PIH_ResetGroupSources(group)
                    env.Rebuild()
                end)
                place(btn, 28, { indent = 8, width = false })
            end
        end,
    }
end













function P.PIH_IconGroupSummary(group)
    local n = P.PIH_WatchedCount and P.PIH_WatchedCount(P.PIH_GroupSources(group)) or 0
    if P.PIH_GroupFollowsTriggers(group) then
        return format(L["%d spells, from your Triggers"], n)
    end
    return format(L["%d spells"], n)
end
























function P.PIH_GroupSources(g)
    local st = P.PIH_Settings()
    local src = type(g) == "table" and g.pihSources or nil
    if type(src) == "table" then
        return {
            cooldowns = src.cooldowns ~= false,
            trinkets  = src.trinkets  == true,
            potions   = src.potions   == true,
            racials   = src.racials   == true,
        }
    end
    return {
        cooldowns = true,
        trinkets  = st.trinkets == true,
        potions   = st.potions  == true,
        racials   = st.racials  == true,
    }
end

function P.PIH_GroupFollowsTriggers(g)
    return not (type(g) == "table" and type(g.pihSources) == "table")
end



local function pihApplyGroupSelection(g)
    if type(g) ~= "table" then return end
    local cdId = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
    if P.PIH_GroupFollowsTriggers(g) then

        g.filterSelection = { presets = {}, customs = cdId and { [cdId] = true } or {} }
        return
    end
    local s = P.PIH_GroupSources(g)
    local presets, customs = {}, {}
    if s.cooldowns and cdId then customs[cdId] = true end
    if s.trinkets then presets[PIH_K.SEED.amplifiers.trinkets] = true end
    if s.potions  then presets[PIH_K.SEED.amplifiers.potions]  = true end
    if s.racials then
        local rid = pihFilterIdByName(PIH_K.FILTERS.racials)
        if rid then customs[rid] = true end
    end


    g.filterSelection = { presets = presets, customs = customs, noIncludes = true }
end
P.PIH_ApplyGroupSelection = pihApplyGroupSelection

function P.PIH_SetGroupSource(g, key, on)
    if type(g) ~= "table" then return end


    local s = P.PIH_GroupSources(g)
    s[key] = on and true or false
    g.pihSources = s
    pihApplyGroupSelection(g)
    pihRefresh()
end



function P.PIH_ResetGroupSources(g)
    if type(g) ~= "table" then return end
    g.pihSources = nil
    pihApplyGroupSelection(g)
    pihRefresh()
end

function P.PIH_AddIconGroup()
    if P.PIH_IconGroup() then return true end
    local adDB = GetAuraDesignerDB()
    if not adDB then return false, "no config" end
    local cdId = pihEnsureFilter(PIH_K.FILTERS.cooldowns, nil, pihSeedIDs())
    if not cdId then return false, "could not build the cooldown list" end



    pihEnsureRacialFilter()


    local groups = P.GetOtherLayoutGroups and P.GetOtherLayoutGroups(true)
    if not groups then return false, "layout groups unavailable" end
    if not adDB.nextOtherLayoutGroupID then adDB.nextOtherLayoutGroupID = 1 end
    local id = adDB.nextOtherLayoutGroupID
    adDB.nextOtherLayoutGroupID = id + 1









    local g = P.NewLayoutGroupRecord(id, PIH_K.ICON_GROUP_NAME, "filter")


    g.pihSignal = "burst"



    g.othersOnly = true



    pihApplyGroupSelection(g)



    g.anchor = "TOPRIGHT"
    g.growDirection = "LEFT_DOWN"
    groups[#groups + 1] = g
    pihRefresh()
    return true
end







function P.PIH_IconArtHeld(key)
    local pinned, dynamic = false, false
    for _, hit in ipairs(pihFoundAll()[key] or {}) do
        if hit.typeKey == "icon" and type(hit.cfg) == "table" then
            if hit.cfg.staticSpellID ~= nil then pinned = true else dynamic = true end
        end
    end
    return pinned, dynamic
end




function P.PIH_SurfacesOf(key)
    local out = {}
    for _, hit in ipairs(pihFoundAll()[key] or {}) do out[#out + 1] = hit.typeKey end
    return out
end










function P.PIH_ApplySound()
    local s = P.PIH_Settings()
    local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine
    if Engine and Engine.PIH_SetSound then
        Engine:PIH_SetSound(s.soundOn and s.soundLSMKey or nil)
    end
end

function P.PIH_SetSoundOn(on)
    P.PIH_Settings().soundOn = on and true or nil
    P.PIH_ApplySound()
end









local function pihClassList()
    local R = DF.FilterRegistry
    local present = {}
    for _, rec in ipairs(pihSeedRecords()) do
        if rec.class and rec.class ~= "ALL" then present[rec.class] = true end
    end
    local out = {}



    for _, token in ipairs((R and R.PickerClassOrder) or {}) do
        if present[token] then out[#out + 1] = token end
    end


    return out
end
P.PIH_ClassList = pihClassList






function P.PIH_ClassOn(classFile)
    local R = DF.FilterRegistry
    local id = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
    local f = id and R and R.GetCustomFilter and R:GetCustomFilter(id)

    if not f then return true end
    for _, rec in ipairs(pihSeedRecords()) do
        if rec.class == classFile and (f.spells[rec.id] or f.rawIDs[rec.id]) then
            return true
        end
    end
    return false
end




local function pihApplyClass(classFile, on)
    local R = DF.FilterRegistry
    local id = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
    if not (id and R) then return end
    for _, rec in ipairs(pihSeedRecords()) do
        if rec.class == classFile then
            if on then R:AddSpellToCustom(id, rec.id)
            else R:RemoveSpellFromCustom(id, rec.id) end
        end
    end
end




function P.PIH_SetClassOn(classFile, on)
    pihApplyClass(classFile, on)
    pihRefresh()
end


























function P.PIH_SetEnabled(on)
    local s = P.PIH_Settings()
    s.enabled = on and true or false
    if s.enabled and not P.PIH_Exists() then
        local ok, why = pihCreateSignal("burst")
        if not ok then
            if DF:DebugActive("AURADESIGNER") then
                DF:DebugWarn("AURADESIGNER", "PIH: could not seed the helper -- %s", tostring(why))
            end
        end
    end
    P.PIH_Apply()
    pihRefresh()
    return s.enabled
end












function P.PIH_SetRole(role, on)
    local s = P.PIH_Settings()


    s.roles = s.roles or {}
    s.roles[role] = on and true or nil
    P.PIH_Apply()
end






















function P.PIH_CooldownCounts()
    local R = DF.FilterRegistry
    local id = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
    local f = id and R and R.GetCustomFilter and R:GetCustomFilter(id)
    local ids = pihSeedIDs()
    if not f then return 0, #ids end
    local on = 0
    for _, sid in ipairs(ids) do
        if (f.spells[sid] or f.rawIDs[sid])
            and (not R.IsCustomSpellEnabled or R:IsCustomSpellEnabled(id, sid)) then
            on = on + 1
        end
    end
    return on, #ids
end

function P.PIH_SetAmplifier(which, on)
    local s = P.PIH_Settings()
    s[which] = on and true or false
    pihSyncTriggerExtras(s)
    pihRefresh()
end

function P.PIH_SetGateEnabled(on)
    P.PIH_Settings().gateEnabled = on and true or false
    P.PIH_Apply()
end





function P.PIH_SetCombatOnly(on)
    P.PIH_Settings().combatOnly = on and true or nil
    P.PIH_Apply()
end











function P.PIH_Players()
    return P.PIH_Settings().players or {}
end

function P.PIH_SetPlayers(list)
    local s = P.PIH_Settings()
    local out
    for _, fullName in ipairs(list or {}) do
        if type(fullName) == "string" and fullName ~= "" then
            out = out or {}
            out[#out + 1] = fullName
        end
    end
    s.players = out
    P.PIH_Apply()
end













function P.PIH_PlayersOn()
    return P.PIH_Settings().playersOn ~= false
end

function P.PIH_SetPlayersOn(on)


    if on then
        P.PIH_Settings().playersOn = nil
    else
        P.PIH_Settings().playersOn = false
    end
    P.PIH_Apply()
end



function P.PIH_CooldownFilterID()
    return pihFilterIdByName(PIH_K.FILTERS.cooldowns)
end



function P.PIH_RacialFilterID()
    return pihFilterIdByName(PIH_K.FILTERS.racials)
end






function P.PIH_PresetCounts(catKey)
    local R = DF.FilterRegistry
    local recs = (R and R.ByCategory and R.ByCategory[catKey]) or {}
    local on = 0
    for _, rec in ipairs(recs) do
        if not R.IsSpellEnabled or R:IsSpellEnabled(catKey, rec) then on = on + 1 end
    end
    return on, #recs
end












function P.PIH_WatchedCount(sources)
    local R = DF.FilterRegistry
    local s = sources
    if not s then
        local st = P.PIH_Settings()
        s = { cooldowns = true, trinkets = st.trinkets == true,
              potions = st.potions == true, racials = st.racials == true }
    end
    local total = 0
    local id = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
    if s.cooldowns and id and R and R.CustomFilterCounts then
        total = R:CustomFilterCounts(id)
    end
    if s.trinkets then total = total + P.PIH_PresetCounts(PIH_K.SEED.amplifiers.trinkets) end
    if s.potions  then total = total + P.PIH_PresetCounts(PIH_K.SEED.amplifiers.potions)  end
    if s.racials  then total = total + P.PIH_RacialCounts() end
    return total
end




function P.PIH_RacialCounts()
    local R = DF.FilterRegistry
    local id = pihFilterIdByName(PIH_K.FILTERS.racials)
    if id and R and R.CustomFilterCounts then
        local on, total = R:CustomFilterCounts(id)
        if total > 0 then return on, total end
    end
    return #PIH_K.RACIAL_IDS, #PIH_K.RACIAL_IDS
end






local GLOBAL_DEFAULTS_FALLBACK = {
    iconSize = 24, iconScale = 1.0,
    showDuration = true, showStacks = true,
    durationFont = "DF Roboto SemiBold", durationScale = 1.2,
    durationOutline = "SHADOW;OUTLINE", durationAnchor = "CENTER",
    durationX = 0, durationY = 0, durationColorByTime = true,
    durationColor = {r = 1, g = 1, b = 1, a = 1},
    durationHideAboveEnabled = false, durationHideAboveThreshold = 10,
    stackFont = "DF Roboto SemiBold", stackScale = 1.0,
    stackOutline = "SHADOW;OUTLINE", stackAnchor = "BOTTOMRIGHT",
    stackX = 2, stackY = -2,
    stackColor = {r = 1, g = 1, b = 1, a = 1},
    iconBorderEnabled = true, iconBorderThickness = 1,
    hideSwipe = false, hideIcon = false,















    indicatorFrameLevel = 40,
}
P.GLOBAL_DEFAULTS_FALLBACK = GLOBAL_DEFAULTS_FALLBACK
































local function CreateGlobalDefaultsProxy()
    local function stored()
        local adDB = GetAuraDesignerDB()
        return adDB and adDB.defaults
    end
    local function refresh()
        RefreshPlacedIndicators()
        RefreshPreviewEffects()
        RefreshLiveFramesThrottled()
    end
    local adapter = {
        GetDefault = function(k) return GLOBAL_DEFAULTS_FALLBACK[k] end,
        GetStored  = function(k)
            local t = stored()
            if not t then return nil end
            return rawget(t, k)
        end,
        ClearKey = function(k)
            local t = stored()
            if not t then return end
            t[k] = nil
            refresh()
        end,
    }

    return setmetatable({ _skipOverrideIndicators = true,
                          __dfDefaults = GLOBAL_DEFAULTS_FALLBACK,
                          __dfDefaultsAdapter = adapter }, {
        __index = function(_, k)
            local t = stored()
            local v = t and t[k]
            if v ~= nil then return v end
            return GLOBAL_DEFAULTS_FALLBACK[k]
        end,
        __newindex = function(_, k, v)
            local t = stored()
            if not t then return end
            t[k] = v
            refresh()
        end,
    })
end
P.CreateGlobalDefaultsProxy = CreateGlobalDefaultsProxy

local function BuildGlobalView(parent)
    local defaults = CreateGlobalDefaultsProxy()

    local parentW = parent:GetWidth()
    if parentW < 50 then parentW = 280 end
    local contentWidth = parentW - 16
    local totalHeight = 8
    local widgets = {}
    local function RPL() if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end RefreshLiveFramesThrottled() end

    local function AddWidget(widget, height)
        widget:SetPoint("TOPLEFT", parent, "TOPLEFT", 5, -totalHeight)
        if widget.SetWidth then widget:SetWidth(contentWidth - 10) end
        tinsert(widgets, widget)
        totalHeight = totalHeight + (height or 30)
    end



    local GLOBAL_KIND = {
        [L["General"]] = "settings", [L["Sound Alerts"]] = "notifications",
        [L["Duration Text"]] = "text", [L["Stack Text"]] = "text",
        [L["Import from Buffs Tab"]] = "autopopulate", [L["Standard Buffs"]] = "filters",
        [L["Actions"]] = "settings",
    }
    local function AddGroup(header, buildFn)
        local section, group = P.ADCardSection(parent, header, contentWidth - 10,
            GLOBAL_KIND[header], "adGlobal:" .. header)
        AddWidget(section, section.layoutHeight)
        if section.expanded then
            buildFn(group)
            AddWidget(group, P.ADCardFinish(group))
        end
    end


    AddGroup(L["General"], function(g)
        g:AddWidget(GUI:CreateSlider(parent, L["Default Icon Size"], 8, 64, 1, defaults, "iconSize"), 50)
        g:AddWidget(GUI:CreateSlider(parent, L["Default Scale"], 0.5, 3.0, 0.05, defaults, "iconScale"), 50)






        g:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Default Frame Level"], 0, 100, 1, defaults, "indicatorFrameLevel")), 50)
        g:AddWidget(GUI:CreateCheckbox(parent, L["Show Duration"], defaults, "showDuration"), 24)
        g:AddWidget(GUI:CreateCheckbox(parent, L["Show Stacks"], defaults, "showStacks"), 24)
        g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Cooldown Swipe"], defaults, "hideSwipe"), 24)
        g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Icon (Text Only)"], defaults, "hideIcon"), 24)
    end)






    AddGroup(L["Sound Alerts"], function(g)
        local SOUND_CHANNELS = {
            Master   = L["Master"],
            SFX      = L["Sound Effects"],
            Music    = L["Music"],
            Ambience = L["Ambience"],
            Dialog   = L["Dialog"],
            _order   = { "Master", "SFX", "Music", "Ambience", "Dialog" },
        }
        g:AddWidget(GUI:CreateCheckbox(parent, L["Enabled"], nil, nil, nil,
            function() return GetAuraDesignerDB().soundEnabled ~= false end,
            function(v)
                local adDB = GetAuraDesignerDB()
                adDB.soundEnabled = v and true or false





                if DF.AuraDesigner.SoundEngine and not adDB.soundEnabled then
                    DF.AuraDesigner.SoundEngine:StopAll()
                end
                local SoundFactory = DF.AuraDesigner and DF.AuraDesigner.Factory
                if SoundFactory and SoundFactory.SyncSound and DF.IterateAllFrames then
                    DF:IterateAllFrames(function(frame)
                        if frame and frame.dfADFactory then SoundFactory:SyncSound(frame) end
                    end)
                end
            end), 24)
        g:AddWidget(GUI:CreateDropdown(parent, L["Channel"], SOUND_CHANNELS,
            nil, nil, nil,
            function() return (GetAuraDesignerDB().soundChannel) or "Master" end,
            function(key) GetAuraDesignerDB().soundChannel = key end), 50)
    end)


    AddGroup(L["Duration Text"], function(g)
        g:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], defaults, "durationFont"), 50)
        g:AddWidget(GUI:CreateSlider(parent, L["Scale"], 0.5, 2.0, 0.1, defaults, "durationScale"), 50)
        g:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], defaults, "durationOutline"), 54)
        g:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], defaults, "durationOutline"), 28)
        g:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], OPTS.ANCHOR_OPTIONS, defaults, "durationAnchor"), 54)
        g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, defaults, "durationX"), 50)
        g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, defaults, "durationY"), 50)
        g:AddWidget(GUI:CreateCheckbox(parent, L["Color by Time Remaining"], defaults, "durationColorByTime"), 24)
        AddDurationColorsLink(g, parent)
        g:AddWidget(GUI:CreateColorPicker(parent, L["Duration Text Color"], defaults, "durationColor", true, RPL, RPL, true), 32)
        local hideAboveSlider
        local function UpdateHideAboveState()
            if not hideAboveSlider then return end
            if defaults.durationHideAboveEnabled then
                hideAboveSlider:SetAlpha(1)
                hideAboveSlider:EnableMouse(true)
            else
                hideAboveSlider:SetAlpha(0.4)
                hideAboveSlider:EnableMouse(false)
            end
        end
        g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Duration Above Threshold"], defaults, "durationHideAboveEnabled", UpdateHideAboveState), 24)
        hideAboveSlider = GUI:CreateSlider(parent, L["Hide Above (seconds)"], 1, 60, 1, defaults, "durationHideAboveThreshold")
        g:AddWidget(hideAboveSlider, 50)
        UpdateHideAboveState()
    end)


    AddGroup(L["Stack Text"], function(g)
        g:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], defaults, "stackFont"), 50)
        g:AddWidget(GUI:CreateSlider(parent, L["Scale"], 0.5, 2.0, 0.1, defaults, "stackScale"), 50)
        g:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], defaults, "stackOutline"), 54)
        g:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], defaults, "stackOutline"), 28)
        g:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], OPTS.ANCHOR_OPTIONS, defaults, "stackAnchor"), 54)
        g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, defaults, "stackX"), 50)
        g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, defaults, "stackY"), 50)
        g:AddWidget(GUI:CreateColorPicker(parent, L["Stack Text Color"], defaults, "stackColor", true, RPL, RPL, true), 32)
    end)


    AddGroup(L["Import from Buffs Tab"], function(g)
        local descFrame = CreateFrame("Frame", nil, parent)
        descFrame:SetHeight(36)
        local descText = descFrame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        descText:SetPoint("TOPLEFT", 0, 0)
        descText:SetPoint("RIGHT", descFrame, "RIGHT", 0, 0)
        descText:SetJustifyH("LEFT")
        descText:SetWordWrap(true)
        descText:SetText(L["Import your existing Buffs tab settings as defaults for all auras. Compatible settings will be applied automatically."])
        descText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        g:AddWidget(descFrame, 36)


        local compatItems = {
            {true,  L["Icon size, scale & border"]},
            {true,  L["Duration & stack display"]},
            {true,  L["Font Settings"]},
            {false, L["Position & anchors"]},
            {false, L["Per-aura overrides"]},
        }
        for _, item in ipairs(compatItems) do
            local isCompat = item[1]
            local row = CreateFrame("Frame", nil, parent)
            row:SetHeight(16)
            local lbl = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            lbl:SetPoint("TOPLEFT", 8, 0)
            if isCompat then
                lbl:SetText("|TInterface\\AddOns\\DandersFrames\\Media\\Icons\\check.png:12:12|t  " .. item[2])
            else
                lbl:SetText("|TInterface\\AddOns\\DandersFrames\\Media\\Icons\\close.png:12:12|t  " .. item[2])
            end
            lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            g:AddWidget(row, 16)
        end


        local importBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        DF.GUI:StyleButton(importBtn, { height = 26, text = L["Import Buffs Tab Defaults"] })
        importBtn:SetScript("OnClick", function()

            local buffsDB = P.EditTarget().db
            if buffsDB and defaults then
                if buffsDB.buffSize then defaults.iconSize = buffsDB.buffSize end
                if buffsDB.buffScale then defaults.iconScale = buffsDB.buffScale end
                if buffsDB.buffShowDuration ~= nil then defaults.showDuration = buffsDB.buffShowDuration end
                if buffsDB.buffShowStacks ~= nil then defaults.showStacks = buffsDB.buffShowStacks end
                if buffsDB.buffBorder ~= nil then defaults.iconBorderEnabled = buffsDB.buffBorder end
                if buffsDB.buffDurationFont then defaults.durationFont = buffsDB.buffDurationFont end
                if buffsDB.buffDurationScale then defaults.durationScale = buffsDB.buffDurationScale end
                if buffsDB.buffDurationOutline then defaults.durationOutline = buffsDB.buffDurationOutline end
                if buffsDB.buffStackFont then defaults.stackFont = buffsDB.buffStackFont end
                if buffsDB.buffStackScale then defaults.stackScale = buffsDB.buffStackScale end
                if buffsDB.buffStackOutline then defaults.stackOutline = buffsDB.buffStackOutline end
                DF:Debug("AD", "Imported Buffs tab defaults")
                importBtn.Text:SetText(L["Imported!"])
                C_Timer.After(1.5, function() importBtn.Text:SetText(L["Import Buffs Tab Defaults"]) end)
                DF:AuraDesigner_RefreshPage()
            end
        end)
        g:AddWidget(importBtn, 32)
    end)




    AddGroup(L["Standard Buffs"], function(g)
        local descFrame = CreateFrame("Frame", nil, parent)
        descFrame:SetHeight(24)
        local descText = descFrame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        descText:SetPoint("TOPLEFT", 0, 0)
        descText:SetPoint("RIGHT", descFrame, "RIGHT", 0, 0)
        descText:SetJustifyH("LEFT")
        descText:SetWordWrap(true)
        descText:SetText(L["Standard buff visibility is managed on the Buff Bar page."])
        descText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        g:AddWidget(descFrame, 24)

        local filtersBtn = GUI:CreateButton(parent, L["Filter Designer"], 140, 22, function()
            if GUI.SelectTab and GUI.Pages and GUI.Pages["auras_filterdesigner"] then
                GUI.SelectTab("auras_filterdesigner")
            end
        end)
        if not (GUI.Pages and GUI.Pages["auras_filterdesigner"]) then
            filtersBtn:Disable()
            filtersBtn.Text:SetTextColor(0.4, 0.4, 0.4)
        end
        g:AddWidget(filtersBtn, 28)
    end)


    AddGroup(L["Actions"], function(g)


        local currentMode = P.EditTarget().mode
        local targetMode = (currentMode == "party") and "raid" or "party"
        local targetLabel = (targetMode == "raid") and L["Raid"] or L["Party"]

        local copyBtn = currentMode and CreateFrame("Button", nil, parent, "BackdropTemplate")
        if copyBtn then
            DF.GUI:StyleButton(copyBtn, { height = 26, text = format(L["Copy Settings to %s"], targetLabel) })
            copyBtn:SetScript("OnClick", function()
                local srcMode = P.EditTarget().mode
                if not srcMode then return end
                local dstMode = (srcMode == "party") and "raid" or "party"






                local source = (DF.GetModeBaseAuraDesigner and DF:GetModeBaseAuraDesigner(srcMode))
                    or (DF.GetModeAuraDesigner and DF:GetModeAuraDesigner(srcMode))
                    or (DF:GetDB(srcMode) and DF:GetDB(srcMode).auraDesigner)
                local dest = (DF.GetModeBaseAuraDesigner and DF:GetModeBaseAuraDesigner(dstMode))
                    or (DF.GetModeAuraDesigner and DF:GetModeAuraDesigner(dstMode))
                    or (DF:GetDB(dstMode) and DF:GetDB(dstMode).auraDesigner)
                if source and dest and source ~= dest then
                    local function DeepCopy(src)
                        if type(src) ~= "table" then return src end
                        local copy = {}
                        for k, v in pairs(src) do copy[k] = DeepCopy(v) end
                        return copy
                    end

                    for k in pairs(dest) do dest[k] = nil end
                    for k, v in pairs(source) do dest[k] = DeepCopy(v) end
                end
                if DF:DebugActive("AD") then
                    DF:Debug("AD", "Copied %s settings to %s", tostring(srcMode), tostring(dstMode))
                end
            end)
            g:AddWidget(copyBtn, 32)
        end


        local resetBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        resetBtn:SetHeight(26)


        DF.GUI:StyleButton(resetBtn, { height = 26, primary = true, accent = { r = 0.8, g = 0.25, b = 0.25 }, text = L["Reset All Aura Configs"] })
        resetBtn:SetScript("OnClick", function()
            DF:ShowPopupAlert({
                title = L["Reset All Aura Configs"],
                message = L["Reset ALL aura configurations to defaults?\n\nThis cannot be undone."],
                buttons = {
                    {
                        label = L["Reset"],
                        onClick = function()
                            wipe(GetAuraDesignerDB().auras)

                            if GetAuraDesignerDB().otherAuras then
                                wipe(GetAuraDesignerDB().otherAuras)
                            end
                            DF:AuraDesigner_RefreshPage()
                            RefreshLiveFramesThrottled()
                            DF:Debug("AD", "Reset all aura configurations")
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end)
        g:AddWidget(resetBtn, 32)
    end)

    parent:SetHeight(totalHeight + 10)
end
P.BuildGlobalView = BuildGlobalView





local function CreateEnableBanner(parent)
    local banner = CreateFrame("Frame", nil, parent, "BackdropTemplate")




    banner:SetHeight(68)
    banner:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    banner:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    GUI:CreatePanelBackdrop(banner, {borderColor = {r = 0.30, g = 0.30, b = 0.30, a = 0.5}})


    local rowDivider = banner:CreateTexture(nil, "BACKGROUND")
    rowDivider:SetHeight(1)
    rowDivider:SetPoint("TOPLEFT", banner, "TOPLEFT", 0, -36)
    rowDivider:SetPoint("TOPRIGHT", banner, "TOPRIGHT", 0, -36)
    rowDivider:SetColorTexture(0.25, 0.25, 0.25, 1)




    local cb = CreateFrame("CheckButton", nil, banner, "BackdropTemplate")
    cb:SetPoint("LEFT", banner, "LEFT", 10, 16)
    DF.GUI:StyleCheckButton(cb)




    local adDB = GetAuraDesignerDB()
    cb:SetChecked(P.EditTargetEnabled())

    cb:SetScript("OnClick", function(self)
        local checked = self:GetChecked()



        local clickDB = GetAuraDesignerDB()
        if not clickDB then
            self:SetChecked(false)
            return
        end
        if checked then




            if P.EditTargetEnabled() then
                self:SetChecked(true)
                return
            end







            local targetDB = S.db
            local targetEdit = P.EditTarget()

            ShowBuffCoexistPopup(function(keepBuffs)


                P.SetEditTargetEnabled(targetEdit, true)



                local buffsChanged = false
                if targetDB.showBuffs ~= keepBuffs then
                    targetDB.showBuffs = keepBuffs
                    buffsChanged = true
                    DF:Say(keepBuffs and L["Buffs kept alongside Aura Designer."]
                        or L["Buffs turned off — Aura Designer is replacing them."])

                    local tgt = targetEdit.target
                    if tgt and tgt.onChange then tgt.onChange() end
                end
                DF:AuraDesigner_RefreshPage()
                DF:InvalidateAuraLayout()
                DF:UpdateAllFrames()










                if buffsChanged and DF.RefreshAllVisibleFrames then
                    DF:RefreshAllVisibleFrames()
                end
                if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end
            end, function()

                self:SetChecked(false)
            end)
        else


            if not P.EditTargetEnabled() then
                self:SetChecked(false)
                return
            end
            P.SetEditTargetEnabled(nil, false)
            DF:AuraDesigner_RefreshPage()
            DF:InvalidateAuraLayout()
            DF:UpdateAllFrames()


            if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end
        end
    end)

    local cbLabel = banner:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    cbLabel:SetPoint("LEFT", cb, "RIGHT", 8, 0)
    cbLabel:SetText(L["Enable Aura Designer"])
    cbLabel:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

    banner.checkbox = cb
    return banner
end
P.CreateEnableBanner = CreateEnableBanner







local function CreateSpecDropdown(parent)







    local SPEC_ORDER = {
        "auto",

        "ArmsWarrior", "FuryWarrior", "ProtectionWarrior",
        "HolyPaladin", "ProtectionPaladin", "RetributionPaladin",
        "BeastMasteryHunter", "MarksmanshipHunter", "SurvivalHunter",
        "AssassinationRogue", "OutlawRogue", "SubtletyRogue",
        "DisciplinePriest", "HolyPriest", "ShadowPriest",
        "BloodDeathKnight", "FrostDeathKnight", "UnholyDeathKnight",
        "ElementalShaman", "EnhancementShaman", "RestorationShaman",
        "ArcaneMage", "FireMage", "FrostMage",
        "AfflictionWarlock", "DemonologyWarlock", "DestructionWarlock",
        "BrewmasterMonk", "MistweaverMonk", "WindwalkerMonk",
        "BalanceDruid", "FeralDruid", "GuardianDruid", "RestorationDruid",
        "HavocDemonHunter", "VengeanceDemonHunter", "DevourerDemonHunter",
        "DevastationEvoker", "PreservationEvoker", "AugmentationEvoker",
    }
    local function SpecOptionText(specKey)
        if specKey == "auto" then
            local autoSpec = Adapter:GetPlayerSpec()
            if autoSpec then
                return format(L["Auto (%s)"], Adapter:GetSpecDisplayName(autoSpec))
            end
            return L["Auto (detect spec)"]
        end
        return Adapter:GetSpecDisplayName(specKey)
    end
    local function SpecOptionColor(specKey)
        local resolved = specKey
        if specKey == "auto" then resolved = Adapter:GetPlayerSpec() end
        local info = resolved and DF.AuraDesigner.SpecInfo and DF.AuraDesigner.SpecInfo[resolved]
        local cc = info and info.class and RAID_CLASS_COLORS[info.class]
        if cc then return { r = cc.r, g = cc.g, b = cc.b } end
        return nil
    end



    local function BuildSpecOptions()
        local order = {}
        local options = { _order = order }
        tinsert(order, "auto")
        options.auto = {
            value = "auto",
            text = SpecOptionText("auto"),
            color = SpecOptionColor("auto"),
        }
        local lastClass
        for _, specKey in ipairs(SPEC_ORDER) do
            if specKey ~= "auto" then
                local info = DF.AuraDesigner.SpecInfo and DF.AuraDesigner.SpecInfo[specKey]
                local classToken = info and info.class
                if classToken and classToken ~= lastClass then
                    lastClass = classToken
                    local hdrKey = "__hdr_" .. classToken
                    local cc = RAID_CLASS_COLORS[classToken]
                    tinsert(order, hdrKey)
                    options[hdrKey] = {
                        header = true,
                        text = (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classToken]) or classToken,
                        color = cc and { r = cc.r, g = cc.g, b = cc.b } or nil,
                    }
                end
                tinsert(order, specKey)
                options[specKey] = {
                    value = specKey,
                    text = SpecOptionText(specKey),
                    color = SpecOptionColor(specKey),
                }
            end
        end
        return options
    end

    local specDrop = GUI:CreateDropdown(
        parent, "", BuildSpecOptions(),
        nil, nil, nil,
        function() return GetAuraDesignerDB().spec or "auto" end,
        function(key)
            GetAuraDesignerDB().spec = key



            wipe(expandedCards)
            CloseADPicker()
            DF:AuraDesigner_RefreshPage()
        end,



        { inline = true, optionsFunc = BuildSpecOptions, searchable = true, menuAlign = "RIGHT" }
    )

    local function UpdateSpecText()
        if specDrop.RebuildOptions then specDrop:RebuildOptions(BuildSpecOptions()) end
        if specDrop.UpdateText then specDrop:UpdateText() end
    end

    return specDrop, UpdateSpecText
end
P.CreateSpecDropdown = CreateSpecDropdown





































































local CANVAS_FURNITURE, CANVAS_PAD, CANVAS_DY = 22, 10, 6









local scaleHosts   = {}
local scaleProxies = {}
local function ScaleProxy(key)
    local proxy = scaleProxies[key]
    if not proxy then
        proxy = setmetatable({}, {
            __index = function(_, k)
                local h = scaleHosts[key]
                return h and h.db and h.db[k] or nil
            end,
            __newindex = function(_, k, v)
                local h = scaleHosts[key]
                if h and h.db then h.db[k] = v end
            end,
        })
        scaleProxies[key] = proxy
    end
    return proxy
end




















local function MakeMouseInert(f)
    if not f then return end
    if f.EnableMouse then f:EnableMouse(false) end
    if f.EnableMouseMotion then f:EnableMouseMotion(false) end

    if f.SetMouseClickEnabled then f:SetMouseClickEnabled(false) end
    if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(false) end
    if f.GetChildren then
        for i = 1, select("#", f:GetChildren()) do
            MakeMouseInert((select(i, f:GetChildren())))
        end
    end
end
P.MakeMouseInert = MakeMouseInert


local THUMB_PAD = 4

local function CreateFramePreview(parent, yOffset, rightPanelRef, opts)
    local compact = opts and opts.compact or false

    local placement = not (opts and opts.placement == false)
    local unitText  = not (opts and opts.unitText == false)
    local thumb     = opts and opts.thumb or nil


    local frameDB = P.EditTarget().db or DF.PartyDefaults
    local FRAME_W = frameDB.frameWidth or 125
    local FRAME_H = frameDB.frameHeight or 64
    local POWER_H = frameDB.powerBarHeight or 4
    local showPower = frameDB.showPowerBar


    local adDB = GetAuraDesignerDB()
    local scaleDB = (opts and opts.scaleDB) or adDB
    local previewScale = (scaleDB.previewScale or 1.0) * (GUI.PreviewUnscale and GUI.PreviewUnscale() or 1)


    local container = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    if thumb then




        container:SetSize(thumb.w or 76, thumb.h or 44)
        container:SetPoint("TOPLEFT", parent, "TOPLEFT", thumb.x or 0, yOffset)
    else
    local rightInset = rightPanelRef and (rightPanelRef:GetWidth() + 6) or 0
    container:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yOffset)
    container:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -rightInset, yOffset)
    container:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    container:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -rightInset, 0)

    ApplyBackdrop(container, {r = 0.10, g = 0.10, b = 0.10, a = 1}, {r = C_BORDER.r, g = C_BORDER.g, b = C_BORDER.b, a = 0.5})




    local cbSpec = ResolveSpec()
    local cbInfo = cbSpec and DF.AuraDesigner.SpecInfo and DF.AuraDesigner.SpecInfo[cbSpec]
    local cbColor = cbInfo and cbInfo.class and RAID_CLASS_COLORS[cbInfo.class]
    if cbColor then
        container:SetBackdropBorderColor(cbColor.r, cbColor.g, cbColor.b, 0.5)
    end
    end







    container:SetClipsChildren(true)


    local previewLabel = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    previewLabel:SetPoint("TOPLEFT", 8, -4)
    previewLabel:SetText(L["FRAME PREVIEW"])
    previewLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)




    if thumb or (opts and opts.hideLabel) then previewLabel:Hide() end


    local mockFrame = CreateFrame("Frame", nil, container, "BackdropTemplate")
    mockFrame:SetSize(FRAME_W, FRAME_H)





    mockFrame:SetPoint("CENTER", container, "CENTER", 0,
                       thumb and 0 or (compact and -CANVAS_DY or -4))
    mockFrame:SetScale(previewScale)
    ApplyBackdrop(mockFrame, {r = 0.07, g = 0.07, b = 0.07, a = 1}, {r = 0.27, g = 0.27, b = 0.27, a = 1})
    container.mockFrame = mockFrame













    container.RefreshGeometry = function()
        local fdb = P.EditTarget().db or DF.PartyDefaults
        local w = fdb.frameWidth or 125
        local h = fdb.frameHeight or 64
        mockFrame:SetSize(w, h)


        local want = ((scaleDB or {}).previewScale or 1.0) * (GUI.PreviewUnscale and GUI.PreviewUnscale() or 1)






        local function place(scale)
            mockFrame:SetScale(scale)
            if compact then
                mockFrame:ClearAllPoints()
                mockFrame:SetPoint("CENTER", container, "CENTER", 0, -CANVAS_DY / scale)
            end
        end

        local cw, ch = container:GetWidth() or 0, container:GetHeight() or 0








        if thumb then
            if cw < 2 or ch < 2 then place(0.5) return end
            place(math.max(0.1, math.min((cw - THUMB_PAD * 2) / w,
                                         (ch - THUMB_PAD * 2) / h)))
            return
        end




        if cw < 2 or ch < 2 then
            place(want)
            return
        end






        local fit = compact and ((cw - 16) / w)
                            or math.min((cw - 16) / w, (ch - 28) / h)







        place(math.max(0.2, math.min(want, fit)))
    end























    function container.DisableMouseTree()
        MakeMouseInert(container)
    end

    container:SetScript("OnSizeChanged", function() container.RefreshGeometry() end)
    if not thumb and GUI.OnWindowScaleChanged then
        GUI.OnWindowScaleChanged(container, container.RefreshGeometry)
    end






    if thumb then container.RefreshGeometry() end










    container.WantedHeight = function() return P.CanvasWantedHeight(compact, scaleDB) end


    local healthTexPath = frameDB.healthTexture or DF.STOCK_BAR_TEXTURE


    local healthBg = mockFrame:CreateTexture(nil, "BACKGROUND")
    healthBg:SetPoint("TOPLEFT", 1, -1)
    if showPower then
        healthBg:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, POWER_H + 1)
    else
        healthBg:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, 1)
    end
    healthBg:SetColorTexture(0, 0, 0, 0.4)


    container.healthBg = healthBg


    local healthFill = mockFrame:CreateTexture(nil, "ARTWORK")
    healthFill:SetPoint("TOPLEFT", 1, -1)
    if showPower then
        healthFill:SetPoint("BOTTOMLEFT", mockFrame, "BOTTOMLEFT", 1, POWER_H + 1)
    else
        healthFill:SetPoint("BOTTOMLEFT", mockFrame, "BOTTOMLEFT", 1, 1)
    end
    healthFill:SetWidth(FRAME_W * 0.72)
    healthFill:SetTexture(healthTexPath)
    healthFill:SetVertexColor(0.18, 0.80, 0.44, 0.85)
    container.healthFill = healthFill


    local missingHealth = mockFrame:CreateTexture(nil, "ARTWORK")
    missingHealth:SetPoint("TOPRIGHT", mockFrame, "TOPRIGHT", -1, -1)
    if showPower then
        missingHealth:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, POWER_H + 1)
    else
        missingHealth:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, 1)
    end
    missingHealth:SetWidth(FRAME_W * 0.28)
    missingHealth:SetColorTexture(0, 0, 0, 0.4)


    container.missingHealth = missingHealth


    if showPower then
        local powerBg = mockFrame:CreateTexture(nil, "ARTWORK")
        powerBg:SetPoint("BOTTOMLEFT", 1, 1)
        powerBg:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, 0)
        powerBg:SetHeight(POWER_H)
        powerBg:SetColorTexture(0.07, 0.07, 0.07, 1)

        local powerFill = mockFrame:CreateTexture(nil, "ARTWORK", nil, 1)
        powerFill:SetPoint("BOTTOMLEFT", 1, 1)
        powerFill:SetHeight(POWER_H)
        powerFill:SetWidth(FRAME_W * 0.85)
        powerFill:SetColorTexture(0.27, 0.53, 1, 0.9)


        local powerBorder = mockFrame:CreateTexture(nil, "ARTWORK", nil, 2)
        powerBorder:SetPoint("BOTTOMLEFT", mockFrame, "BOTTOMLEFT", 1, POWER_H)
        powerBorder:SetPoint("BOTTOMRIGHT", mockFrame, "BOTTOMRIGHT", -1, POWER_H)
        powerBorder:SetHeight(1)
        powerBorder:SetColorTexture(0.2, 0.2, 0.2, 1)
    end



    if unitText then

    local nameFontPath = DF:GetFontPath(frameDB.nameFont) or "Fonts\\FRIZQT__.TTF"
    local nameFontSize = frameDB.nameFontSize or 11
    local healthFontPath = DF:GetFontPath(frameDB.healthFont) or "Fonts\\FRIZQT__.TTF"
    local healthFontSize = frameDB.healthFontSize or 10


    local nameAnchor = frameDB.nameTextAnchor or "TOP"
    local nameOffX = frameDB.nameTextX or 0
    local nameOffY = frameDB.nameTextY or -10

    local nameText = mockFrame:CreateFontString(nil, "OVERLAY")
    nameText:SetFont(nameFontPath, nameFontSize, "OUTLINE")
    nameText:SetPoint(nameAnchor, mockFrame, nameAnchor, nameOffX, nameOffY)
    nameText:SetText("Danders")
    nameText:SetTextColor(0.18, 0.80, 0.44, 1)
    container.nameText = nameText


    local healthAnchor = frameDB.healthTextAnchor or "CENTER"
    local healthOffX = frameDB.healthTextX or 0
    local healthOffY = frameDB.healthTextY or 4

    if frameDB.showHealthText ~= false then
        local hpText = mockFrame:CreateFontString(nil, "OVERLAY")
        hpText:SetFont(healthFontPath, healthFontSize, "OUTLINE")
        hpText:SetPoint(healthAnchor, mockFrame, healthAnchor, healthOffX, healthOffY)
        hpText:SetText("72%")
        hpText:SetTextColor(0.87, 0.87, 0.87, 1)
        container.hpText = hpText
    end
    end



    container.borderOverlay = DF.Border:New(mockFrame, { frameLevelOffset = 5, layer = "OVERLAY" })


    local bgClick = CreateFrame("Button", nil, mockFrame)
    bgClick:SetAllPoints()
    bgClick:SetFrameLevel(mockFrame:GetFrameLevel() + 1)
    bgClick:RegisterForClicks("LeftButtonUp")






    if placement then
    wipe(anchorDots)
    for anchorName, pos in pairs(ANCHOR_POSITIONS) do
        local dotFrame = CreateFrame("Frame", nil, mockFrame)
        dotFrame:SetSize(20, 20)
        dotFrame:SetFrameLevel(mockFrame:GetFrameLevel() + 10)


        dotFrame:SetPoint(pos.ax, mockFrame, pos.ay, 0, 0)


        local dc = GetThemeColor()
        local dot = dotFrame:CreateTexture(nil, "OVERLAY")
        dot:SetSize(6, 6)
        dot:SetPoint("CENTER", 0, 0)
        dot:SetColorTexture(dc.r, dc.g, dc.b, 0.3)
        dotFrame.dot = dot


        local hoverBtn = CreateFrame("Button", nil, dotFrame)
        hoverBtn:SetAllPoints()
        local capturedAnchorName = anchorName
        hoverBtn:SetScript("OnEnter", function()
            if dragState.isDragging then

                local tc = GetThemeColor()
                dot:SetSize(14, 14)
                dot:SetColorTexture(tc.r, tc.g, tc.b, 0.9)
                dragState.dropAnchor = capturedAnchorName

                if S.dragHintText and dragState.auraInfo then
                    S.dragHintText:SetText(format(L["Place %s at %s"], dragState.auraInfo.display, capturedAnchorName))
                end
            else
                local tc = GetThemeColor()
                dot:SetSize(10, 10)
                dot:SetColorTexture(tc.r, tc.g, tc.b, 0.7)
            end
        end)
        hoverBtn:SetScript("OnLeave", function()
            if dragState.isDragging then

                local tc = GetThemeColor()
                dot:SetSize(10, 10)
                dot:SetColorTexture(tc.r, tc.g, tc.b, 0.5)
                dragState.dropAnchor = nil

                if S.dragHintText and dragState.auraInfo then
                    S.dragHintText:SetText(format(L["Drop on an anchor point to place %s"], dragState.auraInfo.display))
                    S.dragHintText:SetTextColor(tc.r, tc.g, tc.b, 0.9)
                end
            else
                local tc = GetThemeColor()
                dot:SetSize(6, 6)
                dot:SetColorTexture(tc.r, tc.g, tc.b, 0.3)
            end
        end)

        dotFrame.anchorName = anchorName
        dotFrame:Hide()
        anchorDots[anchorName] = dotFrame
    end
    end


    local instrRows = {
        { key = L["Click"],       desc = L["an indicator on the frame to expand its settings"] },
        { key = L["Drag"],        desc = L["a placed indicator to reposition it on the frame"] },
        { key = L["Right-click"], desc = L["a placed indicator to remove it from the frame"] },
    }


    if not placement then instrRows = {} end



    if compact and placement then
        local lines = {}
        for _, row in ipairs(instrRows) do
            lines[#lines + 1] = row.key .. " " .. row.desc
        end
        container:EnableMouse(true)
        container:SetScript("OnEnter", function(self)
            GUI:ShowTooltip(self, { title = L["FRAME PREVIEW"], lines = lines })
        end)
        container:SetScript("OnLeave", function() GUI:HideTooltip() end)
        instrRows = {}
    end

    local instrCount = #instrRows
    for i, row in ipairs(instrRows) do
        local rowBottomOffset = 10 + (instrCount - i) * 18


        local badge = CreateFrame("Frame", nil, container, "BackdropTemplate")
        badge:SetHeight(13)
        badge:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 8, rowBottomOffset)
        ApplyBackdrop(badge, C_ELEMENT, C_BORDER)

        local keyText = badge:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        keyText:SetPoint("CENTER", 0, 0)
        keyText:SetText(row.key)
        keyText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        local keyWidth = keyText:GetStringWidth()
        badge:SetWidth(max(keyWidth + 10, 20))


        local descText = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        descText:SetPoint("LEFT", badge, "RIGHT", 5, 0)
        descText:SetPoint("RIGHT", container, "RIGHT", -8, 0)
        descText:SetWordWrap(true)
        descText:SetJustifyH("LEFT")
        descText:SetText(row.desc)
        descText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.8)
    end







    local function ApplyPreviewScale()
        if container.RefreshGeometry then container.RefreshGeometry() end





        if container.onWantHeight then container.onWantHeight(container.WantedHeight()) end
    end
    if compact then







        local popKey = (opts and opts.scaleKey) or "df.previewscale.aura"


        scaleHosts[popKey] = { db = scaleDB, apply = ApplyPreviewScale }

        local scaleBtn = GUI:CreateGlyphButton(container, {
            size = 20, iconSize = 13,
            texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\open_in_full.png",
            tooltip = { title = L["Preview Scale"],
                        lines = { L["How large the mock frame is drawn here. Changes nothing in game."] } },
        })
        scaleBtn:SetPoint("TOPRIGHT", container, "TOPRIGHT", -6, -2)
        container.scaleButton = scaleBtn

        local pop
        scaleBtn:SetScript("OnClick", function(self)

            if pop and not pop.closed and pop:IsShown() then
                pop:Close("api")
                return
            end
            pop = GUI:CreatePopout({
                key   = popKey,
                title = L["Preview Scale"],
                icon  = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\open_in_full.png",
                width = 190,
                build = function(po, content)
                    local sl = GUI:CreateSlider(content, L["Preview Scale"], 0.75, 2.5, 0.05,
                        ScaleProxy(popKey), "previewScale",
                        function() local h = scaleHosts[popKey]; if h and h.apply then h.apply() end end,
                        function() local h = scaleHosts[popKey]; if h and h.apply then h.apply() end end)
                    sl:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
                    sl:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, 0)
                    sl:SetHeight(30)
                    po.dfScaleSlider = sl


                    content:SetHeight(30)
                end,
            })



            if pop.dfScaleSlider and pop.dfScaleSlider.RefreshValue then
                pop.dfScaleSlider:RefreshValue()
            end
            pop:Follow(self, { outsideOf = DF.GUIFrame })
            container.scalePopout = pop
        end)





        container:HookScript("OnHide", function()
            if pop and not pop.closed then pop:Close("source") end
        end)
    elseif not thumb then














        local scaleSlider = GUI:CreateSlider(container, L["Preview Scale"], 0.75, 2.5, 0.05, scaleDB, "previewScale",
            ApplyPreviewScale,
            ApplyPreviewScale
        )
        scaleSlider:SetPoint("TOPLEFT", previewLabel, "BOTTOMLEFT", -4, -4)
        scaleSlider:SetSize(220, 30)
    end



    if placement then
    S.dragHintText = container:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(S.dragHintText, 9, "OUTLINE")
    S.dragHintText:SetPoint("TOP", mockFrame, "BOTTOM", 0, -6)
    S.dragHintText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.8)
    S.dragHintText:SetText("")
    end

    return container
end



function P.CanvasWantedHeight(compact, scaleDB)
    if not compact then return 132 end
    local fdb  = P.EditTarget().db or DF.PartyDefaults or {}
    local fh   = fdb.frameHeight or 64


    local want = (((scaleDB or GetAuraDesignerDB()) or {}).previewScale or 1.0)
        * (GUI.PreviewUnscale and GUI.PreviewUnscale() or 1)













    local top    = 2 * CANVAS_FURNITURE - 2 * CANVAS_DY + fh * want
    local bottom = 2 * CANVAS_PAD       + 2 * CANVAS_DY + fh * want
    return math.max(132, math.ceil(math.max(top, bottom)))
end

P.CreateFramePreview = CreateFramePreview














local spellPickerBlockCache = {}






local function IsCandidateCrossBlocked(auraName, spec)
    if not S.spellPickerBlockedIDs or not next(S.spellPickerBlockedIDs) then return false end





    local effSpec = (not IsOtherTab()) and spec or nil
    local key = tostring(effSpec) .. "\0" .. tostring(auraName)
    local cached = spellPickerBlockCache[key]
    if cached ~= nil then return cached end
    local blocked = false







    local f = DF:BuildADIdentityFilters(effSpec, auraName)
    local map = f and f.includeSpellIDs
    if map then
        for id in pairs(map) do
            if S.spellPickerBlockedIDs[id] then blocked = true; break end
        end
    end
    spellPickerBlockCache[key] = blocked
    return blocked
end


local function HasFrameEffect(auraName, typeKey)
    local auraCfg = CurrentAuraPool()[auraName]
    return auraCfg and auraCfg[typeKey] ~= nil
end


local function ClearTabContent()
    if not S.tabContentFrame then return end
    local children = { S.tabContentFrame:GetChildren() }
    for _, child in ipairs(children) do
        child:Hide()
        child:ClearAllPoints()
    end
    local regions = { S.tabContentFrame:GetRegions() }
    for _, region in ipairs(regions) do
        region:Hide()
    end
end





local function ADPickerClosed()
    S.spellPickerBlockedIDs = nil



    GUI:ClearPopoutTetherOverride()
    if S.tabBar then S.tabBar:Show() end
    if S.tabScrollFrame then S.tabScrollFrame:Show() end
    if S.adPickerDirty then
        S.adPickerDirty = false
        S.SwitchTab(S.activeTab or "effects")
    end
end














local function SwapOutADPicker()
    local carry = S.adPickerDirty and true or false
    if S.adPickerHandle and S.adPickerHandle:IsOpen() then
        S.adPickerDirty = false
        S.adPickerHandle:Close()
    end
    return carry
end
local function OpenADPicker(opts)
    local carry = SwapOutADPicker()
    S.spellPickerBlockedIDs = CrossPoolTrackedIDs()
    wipe(spellPickerBlockCache)
    S.adPickerDirty = carry
    if S.tabBar then S.tabBar:Hide() end
    if S.tabScrollFrame then S.tabScrollFrame:Hide() end





    opts.parent = S.rightPanel or (GUI and GUI.contentFrame)
    opts.onClose = ADPickerClosed






    opts.rowSpellIDs = function(rec)
        local spec = (not IsOtherTab()) and ResolveSpec() or nil
        if not (spec and rec and rec.auraName and Adapter and Adapter.GetAuraSpellIDs) then
            return nil
        end
        return Adapter:GetAuraSpellIDs(spec, rec.auraName)
    end



    if not IsOtherTab() then
        opts.emptyText = L["No trackable spells found for this spec.\n\nYou can select a different spec using the dropdown above."]
    end
    S.adPickerHandle = DF.FilterRegistry:OpenSpellPicker(opts)







    GUI:SetPopoutTetherOverride(opts.parent)
end











local function OpenADFilterPicker(opts)
    S.adPickerDirty = SwapOutADPicker()
    if S.tabBar then S.tabBar:Hide() end
    if S.tabScrollFrame then S.tabScrollFrame:Hide() end
    opts.parent = S.rightPanel or (GUI and GUI.contentFrame)
    opts.onClose = ADPickerClosed
    S.adPickerHandle = DF.FilterRegistry:OpenFilterPicker(opts)
    GUI:SetPopoutTetherOverride(opts.parent)
end










local function BuildADPickerRecords(includeAdHoc)
    local isOther = IsOtherTab()
    local spec = (not isOther) and ResolveSpec() or nil
    local auras
    if isOther then
        auras = Adapter and Adapter.GetAllTrackableAuras and Adapter:GetAllTrackableAuras()
    else
        auras = spec and Adapter and Adapter:GetTrackableAuras(spec)
    end
    if not auras then return {} end
    if includeAdHoc then
        auras = WithConfiguredAdHocAuras(auras, spec)
    end
    local specInfo = spec and DF.AuraDesigner.SpecInfo[spec]
    local lockClass = specInfo and specInfo.class
    local R = DF.FilterRegistry
    local tooltipOverrides = DF.AuraDesigner.TooltipSpellIDs
    local specIDs = spec and DF.AuraDesigner.SpellIDs and DF.AuraDesigner.SpellIDs[spec]
    local out = {}
    for _, ai in ipairs(auras) do


        local id = (tooltipOverrides and tooltipOverrides[ai.name])
            or (specIDs and specIDs[ai.name]) or ai.spellID
        if type(id) == "table" then id = id[1] end
        local rec = R and R.ByID and id and R.ByID[id]
        out[#out + 1] = {
            id = id or 0,
            class = ai.class or lockClass or "ALL",
            cats = rec and rec.cats or nil,
            display = ai.display or ai.name,
            icon = GetAuraIcon(spec, ai.name),


            iconColor = type(ai.color) == "table" and ai.color or nil,
            auraName = ai.name,
        }
    end
    return out
end




local function ADCrossBlockText(rec)
    if IsCandidateCrossBlocked(rec.auraName, ResolveSpec()) then
        return IsOtherTab() and L["In My Buffs"] or L["In Any Buff"]
    end
    return nil
end



















local function SubTabDefs()
    if IsPIHelperTab() then




        return {
            { key = "global",  label = L["Triggers"], accent = { r = 0.51, g = 0.86, b = 0.51 } },
            { key = "effects", label = L["Effects"],  accent = nil },
        }
    end
    return {
        { key = "effects", label = L["Effects"],       accent = nil },
        { key = "layout",  label = L["Layout Groups"], accent = { r = 0.91, g = 0.66, b = 0.25 } },
        { key = "global",  label = L["Global"],        accent = { r = 0.51, g = 0.86, b = 0.51 } },
    }
end
P.SubTabDefs = SubTabDefs





local function CoerceTabForPool(tabKey)
    if IsPIHelperTab() then




        if tabKey == "effects" or tabKey == "layout" then return "effects" end
        return "global"
    end
    if tabKey == "effects" and IsDebuffTab() then return "layout" end
    return tabKey
end
P.CoerceTabForPool = CoerceTabForPool


S.SwitchTab = function(tabKey)




    tabKey = CoerceTabForPool(tabKey)


    local prevTab = S.activeTab
    local savedScroll = 0
    if tabKey == prevTab and S.tabScrollFrame then
        savedScroll = S.tabScrollFrame:GetVerticalScroll()
    end

    S.activeTab = tabKey


    S.adPickerDirty = false
    CloseADPicker()
    if GUI then GUI:CloseAllMenus() end



    if S.SyncAddFlow then S.SyncAddFlow(tabKey) end

    for key, btn in pairs(tabButtons) do
        btn:SetActive(key == tabKey)
    end

    ClearTabContent()

    if tabKey == "effects" then
        S.BuildEffectsTab()
    elseif tabKey == "layout" then



        if IsDebuffTab() then
            S.BuildDebuffGroupsTab()
        else
            S.BuildLayoutGroupsTab()
        end
    elseif tabKey == "global" then
        S.BuildGlobalTab()
    end

    if S.tabScrollFrame then
        if tabKey == prevTab then

            local maxScroll = S.tabScrollFrame:GetVerticalScrollRange()
            S.tabScrollFrame:SetVerticalScroll(min(savedScroll, maxScroll))
        else
            S.tabScrollFrame:SetVerticalScroll(0)
        end
    end
end



















local SUBTAB_GAP = 4
local function ApplySubTabStrip()
    if not (tabButtons and S.tabBar) then return end
    local defs = SubTabDefs()
    local wanted, prev = {}, nil
    for _, def in ipairs(defs) do
        local btn = tabButtons[def.key]
        if btn then
            wanted[def.key] = true
            btn:ClearAllPoints()
            if prev then
                btn:SetPoint("TOPLEFT", prev, "TOPRIGHT", SUBTAB_GAP, 0)
            else
                btn:SetPoint("TOPLEFT", S.tabBar, "TOPLEFT", 0, 0)
            end




            if btn.Text then btn.Text:SetText(def.label) end
            btn:Show()
            prev = btn
        end
    end




    for key, btn in pairs(tabButtons) do
        if not wanted[key] then
            btn:ClearAllPoints()
            btn:Hide()
        end
    end
    local w = S.tabBar:GetWidth() or 0
    local n = #defs
    if w > 10 and n > 0 then
        local tabW = (w - (n - 1) * SUBTAB_GAP) / n
        for _, def in ipairs(defs) do
            if tabButtons[def.key] then tabButtons[def.key]:SetWidth(tabW) end
        end
    end
end
P.ApplySubTabStrip = ApplySubTabStrip




local function SyncPoolTabs()
    for key, btn in pairs(mainTabButtons) do
        if btn.SetActive then btn:SetActive(key == S.activeBuffTab) end
    end
end
P.SyncPoolTabs = SyncPoolTabs

local function UpdateLayoutTabState()
    ApplySubTabStrip()
    local layoutBtn = tabButtons and tabButtons.layout
    if layoutBtn and layoutBtn.SetDisabled then
        layoutBtn:SetDisabled(false)
    end
    local effectsBtn = tabButtons and tabButtons.effects
    if effectsBtn and effectsBtn.SetDisabled then
        effectsBtn:SetDisabled(IsDebuffTab())
    end
end
P.UpdateLayoutTabState = UpdateLayoutTabState




local function UpdateSpecDropdownState()
    if not S.specDropdown then return end
    if IsOtherTab() or IsDebuffTab() then
        if S.specDropdown.SetDisplayOverride then
            S.specDropdown:SetDisplayOverride(L["— (shared across specs)"])
        end
        S.specDropdown:SetEnabled(false)
    else
        S.specDropdown:SetEnabled(true)
        if S.specDropdown.SetDisplayOverride then
            S.specDropdown:SetDisplayOverride(nil)
        end
        if S.specDropdownUpdate then S.specDropdownUpdate() end
    end
end
P.UpdateSpecDropdownState = UpdateSpecDropdownState

local function SetMainTab(tabKey)
    if S.activeBuffTab == tabKey then return end
    S.activeBuffTab = tabKey



    wipe(expandedCards)


    CloseADPicker()
    if GUI then GUI:CloseAllMenus() end
    SyncPoolTabs()
    UpdateSpecDropdownState()
    UpdateLayoutTabState()




    S.activeTab = CoerceTabForPool(S.activeTab)



    DF:AuraDesigner_RefreshPage()
end
P.SetMainTab = SetMainTab
















local function AddPickedSpell(auraName, typeKey, mode, anchor)
    if P.RefuseNoSpecWrite and P.RefuseNoSpecWrite() then return false end


    if mode == "placed" then
        local instance = CreateIndicatorInstance(auraName, typeKey)
        if instance then
            if anchor and ANCHOR_POSITIONS[anchor] then instance.anchor = anchor end
            expandedCards["placed:" .. PoolKeyPrefix() .. auraName .. "#" .. instance.id] = true
        end
    else
        EnsureTypeConfig(auraName, typeKey)
        expandedCards["frame:" .. typeKey .. ":" .. PoolKeyPrefix() .. auraName] = true
    end




    DF:InvalidateAuraLayout()
    DF:UpdateAllFrames()
    if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
        DF.AuraDesigner.Engine:ForceRefreshAllFrames()
    end
    return true
end








local function AddSpellToGroup(groupID, auraName, display, typeKey, skipEcho, picker)
    if not groupID then return end
    local instance = CreateIndicatorInstance(auraName, typeKey)
    if not instance then return end
    AddGroupMember(groupID, auraName, instance.id)
    S.adPickerDirty = true
    if not skipEcho and picker then
        local typeLabel = S.PLACED_TYPE_LABELS[typeKey] or typeKey
        picker:Echo(format(L["Added %s."],
            format("%s (%s)", display or auraName, typeLabel)))
    end
    RefreshPlacedIndicators()


    DF:InvalidateAuraLayout()
    DF:UpdateAllFrames()
    if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
        DF.AuraDesigner.Engine:ForceRefreshAllFrames()
    end
end




local function TrackableInfo(spec, auraName)
    local list = spec and Adapter and Adapter:GetTrackableAuras(spec)
    if not list then return nil end
    for _, info in ipairs(list) do
        if info.name == auraName then return info end
    end
    return nil
end





local function CuratedOwnerForRecord(spec, rec)
    if not (spec and rec and Adapter and Adapter.GetAuraNameForSpellID) then return nil end
    local owner = Adapter:GetAuraNameForSpellID(spec, rec.id)
    if owner then return owner end
    if rec.alts then
        for _, altID in ipairs(rec.alts) do
            owner = Adapter:GetAuraNameForSpellID(spec, altID)
            if owner then return owner end
        end
    end
    return nil
end



















local function ADResolveByID(idNum, idText)
    local isOther = IsOtherTab()
    local spec = ResolveSpec()

    if not spec and not isOther then return nil end





    local auraName
    if not isOther and Adapter and Adapter.GetAuraNameForSpellID then






        auraName = Adapter:GetAuraNameForSpellID(spec, idNum)
    end
    if not auraName then
        local R = DF.FilterRegistry
        local rec = R and R.ByID and R.ByID[idNum]
        if rec then
            auraName = rec.n









            if not isOther and not TrackableInfo(spec, auraName) then
                auraName = CuratedOwnerForRecord(spec, rec)
            end
        end
    end

    local isAdHoc = not auraName


    if isAdHoc then auraName = "#" .. idText end




    local crossBlocked = false
    if S.spellPickerBlockedIDs and next(S.spellPickerBlockedIDs) then
        if S.spellPickerBlockedIDs[idNum] then
            crossBlocked = true
        elseif not isAdHoc then
            crossBlocked = IsCandidateCrossBlocked(auraName, spec)
        end
    end
    if crossBlocked then
        return nil, nil, nil,
            (isOther and L["Already tracked in My Buffs."] or L["Already tracked in Any Buff."])
    end



    local display = auraName
    if not isAdHoc then
        if isOther then
            display = OtherPoolDisplayName(auraName)
        else
            local info = TrackableInfo(spec, auraName)
            if info then display = info.display or auraName end
        end
    end
    return auraName, display, isAdHoc, nil
end
P.ADResolveByID = ADResolveByID

local function ADAddByID(idNum, idText, picker, mode, typeKey, groupID)
    local auraName, display, isAdHoc, blocked = ADResolveByID(idNum, idText)
    if blocked then
        picker:Echo(blocked)
        return
    end
    if not auraName then return end


    if P.RefuseNoSpecWrite and P.RefuseNoSpecWrite(true) then
        picker:Echo(L["No trackable spells found for this spec.\n\nYou can select a different spec using the dropdown above."])
        return
    end



    if mode == "group" then
        AddSpellToGroup(groupID, auraName, display, typeKey or "icon", isAdHoc, picker)
        if isAdHoc then
            picker:Echo(format(L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."], idNum))
            picker:RefreshRecords()
        end
        return true
    end

    local alreadyUsed
    if mode == "placed" then
        alreadyUsed = IsAuraTypePlaced(auraName, typeKey)
    else
        alreadyUsed = HasFrameEffect(auraName, typeKey)
    end
    if alreadyUsed then
        picker:Echo(L["Already added."])
        return
    end

    AddPickedSpell(auraName, typeKey, mode)
    S.adPickerDirty = true
    if isAdHoc then
        picker:Echo(format(L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."], idNum))
    else
        picker:Echo(format(L["Added %s."], display))
    end
    picker:Refresh()
    RefreshPlacedIndicators()
    RefreshPreviewEffects()
    return true
end







local function OpenGroupSpellPicker(groupID)
    local isOther = IsOtherTab()
    local spec = (not isOther) and ResolveSpec() or nil
    local specInfo = spec and DF.AuraDesigner.SpecInfo[spec]
    local grp = groupID and GetLayoutGroupByID(groupID)
    OpenADPicker({
        title = L["Select a spell"],
        subtitle = grp and grp.name or "",
        subtitleColor = GetThemeColor(),
        records = function() return BuildADPickerRecords(true) end,
        classLock = (not isOther) and specInfo and specInfo.class or nil,


        isBlocked = ADCrossBlockText,
        rowActions = {
            {
                label = S.PLACED_TYPE_LABELS.icon or "Icon",
                color = BADGE_COLORS.icon,
                typeKey = "icon",
                handler = function(rec, _, picker)
                    AddSpellToGroup(groupID, rec.auraName, rec.display, "icon", false, picker)
                end,
            },
            {
                label = S.PLACED_TYPE_LABELS.square or "Square",
                color = BADGE_COLORS.square,
                typeKey = "square",
                handler = function(rec, _, picker)
                    AddSpellToGroup(groupID, rec.auraName, rec.display, "square", false, picker)
                end,
            },
        },
        allowAddByID = true,
        onAddByID = function(idNum, action, picker, idText)
            return ADAddByID(idNum, idText, picker, "group", (action and action.typeKey) or "icon", groupID)
        end,
    })
end
P.OpenGroupSpellPicker = OpenGroupSpellPicker














S.BuildEffectTriggersBlock = function(body, effect, bodyWidth, baseH)
    baseH = baseH or 0
    local triggersH = 0

        local condGroups = GetEffectConditionGroups(effect.auraName, effect.typeKey)
        local condMode   = GetEffectConditionMode(effect.auraName, effect.typeKey)
        local multiCond  = #condGroups > 1






        local innerOp = (multiCond and condMode == "ANY") and L["AND"] or L["OR"]
        local trigContainer = CreateFrame("Frame", nil, body)
        trigContainer:SetPoint("TOPLEFT", 8, -(baseH + 12))
        trigContainer:SetPoint("RIGHT", body, "RIGHT", -8, 0)

        local trigLabel = trigContainer:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(trigLabel, 9, "")
        trigLabel:SetPoint("TOPLEFT", 0, 0)
        trigLabel:SetText(L["TRIGGERED BY"])
        trigLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)







        local isOtherCard = IsOtherTab()
        local spec = (not isOtherCard) and ResolveSpec() or nil
        local trackable = spec and Adapter and Adapter:GetTrackableAuras(spec)
        local displayNames = {}
        if trackable then
            for _, info in ipairs(trackable) do
                displayNames[info.name] = info.display
            end
        end
        if isOtherCard then
            setmetatable(displayNames, { __index = function(_, name)
                return OtherPoolDisplayName(name)
            end })
        end












        local TAG_H = 20
        local TAG_GAP = 4
        local TAG_ROW_GAP = 3
        local tagX, tagY = 0, -(14 + 6)

        for gi = 1, #condGroups do
        local triggers = condGroups[gi].triggers or {}


        local canRemove = multiCond or #triggers > 1



        if multiCond and gi > 1 then
            tagY = tagY - 6



            local sep = trigContainer:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(sep, 9, "OUTLINE")
            sep:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", 0, tagY)
            sep:SetText(condMode == "ALL" and L["AND"] or L["OR"])
            sep:SetTextColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b)



            local delG = DF.GUI:CreateCloseButton(trigContainer, {
                size = 14, tone = "danger",
                onClick = function()
                    RemoveEffectConditionGroup(effect.auraName, effect.typeKey, gi)
                    S.SwitchTab("effects")
                    RefreshPreviewEffects()
                    RefreshLiveFramesThrottled()
                end,
            })
            delG:SetPoint("TOPRIGHT", trigContainer, "TOPRIGHT", 0, tagY - 1)
            delG.tooltip = L["Remove this condition group."]






            local rule = trigContainer:CreateTexture(nil, "ARTWORK")
            rule:SetPoint("LEFT", sep, "RIGHT", 8, 0)
            rule:SetPoint("RIGHT", delG, "LEFT", -8, 0)
            rule:SetHeight(1)
            rule:SetColorTexture(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b, 0.22)
            tagY = tagY - 22
            tagX = 0
        end

        for ti, trigName in ipairs(triggers) do
            local tagFrame = CreateFrame("Frame", nil, trigContainer, "BackdropTemplate")
            tagFrame:SetHeight(TAG_H)

            local tagText = tagFrame:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(tagText, 9, "")
            tagText:SetPoint("LEFT", 6, 0)


            tagText:SetText((DF.ADFilterRefDisplayName and DF:ADFilterRefDisplayName(trigName))
                or displayNames[trigName] or trigName)
            tagText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)











            local trigFKind, trigFKey
            if DF.ParseADFilterRef then
                trigFKind, trigFKey = DF:ParseADFilterRef(trigName)
            end

            local tagW = tagText:GetStringWidth() + 12
            if canRemove then tagW = tagW + 16 end
            if trigFKind then tagW = tagW + 16 end
            tagW = max(tagW, 40)


            local containerW = trigContainer:GetWidth()
            if containerW < 50 then containerW = bodyWidth - 16 end
            if tagX > 0 and (tagX + tagW) > containerW then
                tagX = 0
                tagY = tagY - (TAG_H + TAG_ROW_GAP)
            end

            tagFrame:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", tagX, tagY)
            tagFrame:SetWidth(tagW)
            ApplyBackdrop(tagFrame,
                {r = 0.14, g = 0.14, b = 0.17, a = 1},
                {r = 0.30, g = 0.30, b = 0.35, a = 0.8})









            local removeBtn
            if canRemove then
                local capturedTrigName = trigName

                removeBtn = DF.GUI:CreateCloseButton(tagFrame, {
                    size = 14,
                    tone = "danger",
                    onClick = function()
                        RemoveEffectTriggerFromGroup(effect.auraName, effect.typeKey, gi, capturedTrigName)
                        S.SwitchTab("effects")
                        RefreshPreviewEffects()
                        RefreshLiveFramesThrottled()
                    end,
                })
                removeBtn:SetPoint("RIGHT", -2, 0)
            end




            if trigFKind then
                local editBtn = CreateFrame("Button", nil, tagFrame)
                editBtn:SetSize(14, 14)
                if canRemove then
                    editBtn:SetPoint("RIGHT", removeBtn, "LEFT", -1, 0)
                else
                    editBtn:SetPoint("RIGHT", -2, 0)
                end
                local ei = editBtn:CreateTexture(nil, "OVERLAY")
                ei:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\edit.png")
                ei:SetSize(11, 11)
                ei:SetPoint("CENTER")
                ei:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                editBtn:SetScript("OnEnter", function(self)
                    ei:SetVertexColor(1, 1, 1)
                    GUI:ShowTooltip(self, {
                        title = L["Edit this filter"],
                        lines = { L["Opens it in the Filter Designer, where you can change which auras it holds."] },
                    })
                end)
                editBtn:SetScript("OnLeave", function()
                    ei:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                    GUI:HideTooltip()
                end)
                local ek, eq = trigFKind, trigFKey
                editBtn:SetScript("OnClick", function()
                    if GUI.OpenFilterInDesigner then GUI:OpenFilterInDesigner(ek, eq) end
                end)
            end

            tagX = tagX + tagW + TAG_GAP

            if ti < #triggers then
                local OP_W = 24
                if tagX > 0 and (tagX + OP_W) > containerW then
                    tagX = 0
                    tagY = tagY - (TAG_H + TAG_ROW_GAP)
                end
                local opTxt = trigContainer:CreateFontString(nil, "OVERLAY")
                GUI:SetSettingsFont(opTxt, 8, "")
                opTxt:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", tagX + 2, tagY - 5)
                opTxt:SetText(innerOp)
                opTxt:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                tagX = tagX + OP_W
            end
        end




        local addTrigW = 80
        tagX = 0
        tagY = tagY - (TAG_H + TAG_ROW_GAP)
        local addTrigBtn = CreateFrame("Button", nil, trigContainer, "BackdropTemplate")
        addTrigBtn:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", tagX, tagY)
        GUI:StyleButton(addTrigBtn, { width = addTrigW, height = TAG_H, primary = true, accent = { r = 0.25, g = 0.40, b = 0.25 }, icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 11 }, text = L["Add Trigger"] })
        GUI:SetSettingsFont(addTrigBtn.Text, 9, "")
        addTrigBtn.Text:SetTextColor(0.5, 0.8, 0.5)
        addTrigBtn.Icon:SetVertexColor(0.5, 0.8, 0.5)










        addTrigBtn:SetScript("OnClick", function()






            local capturedPool = CurrentAuraPool()
            local isOtherTrig = IsOtherTab()
            local trigSpec = (not isOtherTrig) and ResolveSpec() or nil
            local trigSpecInfo = trigSpec and DF.AuraDesigner.SpecInfo[trigSpec]






            local trigLookup = {}
            for _, t in ipairs(condGroups[gi].triggers or {}) do trigLookup[t] = true end

            OpenADPicker({
                title = format(L["Select trigger for %s"], S.FRAME_LEVEL_LABELS[effect.typeKey] or effect.typeKey),
                subtitle = effect.displayName,
                records = function() return BuildADPickerRecords(true) end,
                classLock = (not isOtherTrig) and trigSpecInfo and trigSpecInfo.class or nil,
                isBlocked = function(rec)
                    return trigLookup[rec.auraName] and true or nil
                end,
                rowActions = {
                    {
                        handler = function(rec, _, picker)
                            AddEffectTriggerToGroup(effect.auraName, effect.typeKey, gi, rec.auraName, capturedPool)
                            picker:Close()
                            S.SwitchTab("effects")
                            RefreshPreviewEffects()
                            RefreshLiveFramesThrottled()
                        end,
                    },
                },
            })
        end)







        tagX = tagX + addTrigW + TAG_GAP
        local addFilterW = 66
        local addTrigFilterBtn = CreateFrame("Button", nil, trigContainer, "BackdropTemplate")
        addTrigFilterBtn:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", tagX, tagY)
        GUI:StyleButton(addTrigFilterBtn, { width = addFilterW, height = TAG_H, primary = true,
            accent = { r = 0.25, g = 0.40, b = 0.25 },



            icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\filter_list.png", size = 11 },
            text = L["Filter"] })
        GUI:SetSettingsFont(addTrigFilterBtn.Text, 9, "")
        addTrigFilterBtn.Text:SetTextColor(0.5, 0.8, 0.5)
        addTrigFilterBtn.Icon:SetVertexColor(0.5, 0.8, 0.5)
        addTrigFilterBtn:SetScript("OnClick", function()

            local capturedPool = CurrentAuraPool()
            local existing = {}
            for _, t in ipairs(condGroups[gi].triggers or {}) do
                existing[t] = true
            end
            OpenFilterPicker({
                anchor = addTrigFilterBtn,
                isLinked = function(kind, key)
                    local ref = DF:MakeADFilterRef(kind, key)
                    return ref ~= nil and existing[ref] or false
                end,
                onPick = function(kind, key)
                    local ref = DF:MakeADFilterRef(kind, key)
                    if not ref then return end
                    AddEffectTriggerToGroup(effect.auraName, effect.typeKey, gi, ref, capturedPool)
                    S.SwitchTab("effects")
                    RefreshPreviewEffects()
                    RefreshLiveFramesThrottled()
                end,
            })
        end)

        tagX = 0
        tagY = tagY - (TAG_H + TAG_ROW_GAP + 4)
        end











        local trigColW = max((bodyWidth or 260) - 16, 60)
        if multiCond then
            local modeBtn = CreateFrame("Button", nil, trigContainer, "BackdropTemplate")
            modeBtn:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", 0, tagY)
            GUI:StyleButton(modeBtn, { width = 150, height = TAG_H, primary = true,
                accent = { r = 0.91, g = 0.66, b = 0.25 },
                text = condMode == "ALL" and L["Match ALL groups"] or L["Match ANY group"] })
            GUI:SetSettingsFont(modeBtn.Text, 9, "")
            modeBtn:SetScript("OnClick", function()
                SetEffectConditionMode(effect.auraName, effect.typeKey,
                    condMode == "ALL" and "ANY" or "ALL", CurrentAuraPool())
                S.SwitchTab("effects")
                RefreshPreviewEffects()
                RefreshLiveFramesThrottled()
            end)
            tagX = 154
        end

        if #condGroups < 5 then




            if tagX > 0 and (tagX + 110) > trigColW then
                tagX = 0
                tagY = tagY - (TAG_H + TAG_ROW_GAP)
            end
            local addGroupBtn = CreateFrame("Button", nil, trigContainer, "BackdropTemplate")
            addGroupBtn:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", tagX, tagY)
            GUI:StyleButton(addGroupBtn, { width = 110, height = TAG_H, primary = true,
                accent = { r = 0.25, g = 0.40, b = 0.25 },
                icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 11 },
                text = L["Condition"] })
            GUI:SetSettingsFont(addGroupBtn.Text, 9, "")
            addGroupBtn.Text:SetTextColor(0.5, 0.8, 0.5)
            addGroupBtn.Icon:SetVertexColor(0.5, 0.8, 0.5)
            addGroupBtn:SetScript("OnClick", function()
                AddEffectConditionGroup(effect.auraName, effect.typeKey, CurrentAuraPool())
                S.SwitchTab("effects")
                RefreshPreviewEffects()
                RefreshLiveFramesThrottled()
            end)
        end
        tagY = tagY - (TAG_H + TAG_ROW_GAP)



        if multiCond then
            local links = EffectChainLinkCount(effect.auraName, effect.typeKey)
            local emptyG = false
            for _, g in ipairs(condGroups) do
                if #(g.triggers or {}) == 0 then emptyG = true break end
            end
            if emptyG or links > 9 then
                local warn = trigContainer:CreateFontString(nil, "OVERLAY")
                GUI:SetSettingsFont(warn, 9, "")
                warn:SetPoint("TOPLEFT", trigContainer, "TOPLEFT", 0, tagY)




                warn:SetWidth(trigColW)
                warn:SetJustifyH("LEFT")
                warn:SetWordWrap(true)
                warn:SetText(emptyG and L["A condition group is empty and is being ignored."]
                    or format(L["Too many combinations (%d). Simplify the conditions."], links))
                warn:SetTextColor(0.95, 0.45, 0.35)


                tagY = tagY - (max(warn:GetStringHeight() or 0, 14) + 12)
            end
        end

        triggersH = -(tagY) + TAG_H + 8
        trigContainer:SetHeight(triggersH)
    return triggersH
end

S.BuildEffectPriorityBlock = function(body, effect, proxy, bodyWidth, baseH)
    baseH = baseH or 0
    local h = 0

















        local priNote, SyncPriorityNote

        if effect.typeKey == "border" then
            local function OwnBorderOn()
                local a = CurrentAuraPool()[effect.auraName]
                local t = a and a[effect.typeKey]
                return (t and t.borderMode == "custom") and true or false
            end






            SyncPriorityNote = function()
                priNote:SetText(OwnBorderOn()
                    and L["This aura's border always shows. Priority still applies to its other effects."]
                    or L["Higher priority wins"])
            end



            local ownBorderCb = GUI:CreateCheckbox(body, L["Give this aura its own border"],
                nil, nil,
                function()
                    SyncPriorityNote()
                    S.SwitchTab("effects")
                    RefreshPreviewEffects()



                    RefreshLiveFramesThrottled()
                end,
                OwnBorderOn,
                function(val)
                    local cfg = EnsureTypeConfig(effect.auraName, effect.typeKey)
                    cfg.borderMode = val and "custom" or nil
                end)
            ownBorderCb:SetPoint("TOPLEFT", body, "TOPLEFT", 8, -(baseH + h + 10))
            ownBorderCb:SetWidth(bodyWidth - 16)
            ownBorderCb.tooltip = {
                title = L["Give this aura its own border"],
                lines = {
                    L["Off: this aura shares the frame's single border. If two auras both want it, the higher Priority one shows."],
                    L["On: it draws its own border alongside the others. Give them different Insets so they nest instead of covering each other."],
                },
            }
            h = h + 36
        end



        local auraProxy = CreateAuraProxy(effect.auraName)
        local priSlider = GUI:CreateSlider(body, L["Priority"], 1, 10, 1, auraProxy, "priority")





        priSlider:SetPoint("TOPLEFT", body, "TOPLEFT", 8, -(baseH + h + 14))
        priSlider:SetWidth(bodyWidth - 16)


        priNote = GUI:CreateLabel(body, L["Higher priority wins"], bodyWidth - 16)
        priNote:SetPoint("TOPLEFT", priSlider, "BOTTOMLEFT", 0, -2)



        if SyncPriorityNote then SyncPriorityNote() end
        h = h + 84
    return h
end








S.EffectOthersOnlyChanged = function(redraw)
    if type(redraw) == "function" then redraw() else DF:AuraDesigner_RefreshPage() end
    DF:InvalidateAuraLayout()
    DF:UpdateAllFrames()
    if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
        DF.AuraDesigner.Engine:ForceRefreshAllFrames()
    end
end

S.CreateEffectCard = function(parent, yPos, effect)
    local isPlaced = (effect.source == "placed")


    local keyPrefix = PoolKeyPrefix()
    local cardKey
    if isPlaced then
        cardKey = "placed:" .. keyPrefix .. effect.auraName .. "#" .. effect.indicatorID
    else
        cardKey = "frame:" .. effect.typeKey .. ":" .. keyPrefix .. effect.auraName
    end

    local isExpanded = expandedCards[cardKey] or false


    local card, header, chevron, chrome = CreateCardShell(parent, {
        yPos        = yPos,
        expanded    = isExpanded,
    })





    local spec
    if not IsOtherTab() then spec = ResolveSpec() end
    local iconTex = GetAuraIcon(spec, effect.auraName)





    local isGlyphIcon = (DF.ParseADFilterRef and DF:ParseADFilterRef(effect.auraName)) and true or false





    local iconSlot = CreateFrame("Frame", nil, header)
    iconSlot:SetSize(20, 20)
    iconSlot:SetPoint("LEFT", chevron, "RIGHT", GUI.SectionCard.titleGap, 0)

    local spellIcon = iconSlot:CreateTexture(nil, "ARTWORK")
    spellIcon:SetSize(isGlyphIcon and 13 or 20, isGlyphIcon and 13 or 20)
    spellIcon:SetPoint("CENTER")
    if iconTex then
        spellIcon:SetTexture(iconTex)
        if not isGlyphIcon then
            spellIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
    else

        local trackable3 = spec and Adapter and Adapter:GetTrackableAuras(spec)
        local auraColor = nil
        if trackable3 then
            for _, ai in ipairs(trackable3) do
                if ai.name == effect.auraName then auraColor = ai.color; break end
            end
        end
        if auraColor then
            spellIcon:SetColorTexture(auraColor[1] * 0.5, auraColor[2] * 0.5, auraColor[3] * 0.5, 1)
        else
            spellIcon:SetColorTexture(0.25, 0.25, 0.25, 1)
        end
    end


    local badgeColor = BADGE_COLORS[effect.typeKey] or BADGE_COLORS.icon
    local typeLabel = isPlaced
        and (S.PLACED_TYPE_LABELS[effect.typeKey] or effect.typeKey)
        or (S.FRAME_LEVEL_LABELS[effect.typeKey] or effect.typeKey)

    local badgeBg = CreateFrame("Frame", nil, header, "BackdropTemplate")
    badgeBg:SetHeight(16)
    badgeBg:SetPoint("LEFT", iconSlot, "RIGHT", 4, 0)
    ApplyBackdrop(badgeBg,
        {r = badgeColor.r * 0.20, g = badgeColor.g * 0.20, b = badgeColor.b * 0.20, a = 1},
        {r = badgeColor.r * 0.45, g = badgeColor.g * 0.45, b = badgeColor.b * 0.45, a = 0.8})

    local badgeText = badgeBg:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(badgeText, 8, "OUTLINE")
    badgeText:SetPoint("CENTER", 0, 0)
    badgeText:SetText(typeLabel)
    badgeText:SetTextColor(1, 1, 1)
    badgeBg:SetWidth(max(badgeText:GetStringWidth() + 12, 32))








    local warnKey = GetAuraWarningKey(spec, effect.auraName)
    local clashText = (effect.config and effect.config.pihSignal and P.PIH_ClashText)
        and P.PIH_ClashText(effect.config, effect.typeKey) or nil
    AttachWarningBadge(header, warnKey, {
        point = "LEFT",
        relativeTo = badgeBg,
        relativePoint = "RIGHT",
        offsetX = 4,
        offsetY = 0,
        size = 16,
        text = clashText,
    })




    local summaryStr = ""
    local function addFact(fact)
        summaryStr = (summaryStr == "") and fact or (summaryStr .. " · " .. fact)
    end
    local indicatorGroup = nil
    if isPlaced then
        indicatorGroup = GetIndicatorLayoutGroup(effect.auraName, effect.indicatorID)
        if indicatorGroup then
            addFact(indicatorGroup.name)
        elseif effect.anchor then
            addFact(OPTS.ANCHOR_OPTIONS[effect.anchor] or effect.anchor)
        end
    else

        local triggers = GetFrameEffectTriggers(effect.auraName, effect.typeKey)
        if #triggers > 1 then


            addFact(format(L["+%d triggers"], #triggers - 1))
        end
    end




    if ShowsOthersOnly() and effect.config and effect.config.othersOnly then
        addFact(L["Others Only"])
    end

    if not P.IsPIHelperTab() and effect.config and effect.config.onlyMyFrame then
        addFact(L["Only on My Frame"])
    end
    chrome.title:SetText(effect.displayName)

    if indicatorGroup then chrome.titleColor = C_TEXT_DIM end
    chrome:SetSummary(summaryStr)

    if warnKey and header.dfWarningBadge and header.dfWarningBadge:IsShown() then
        chrome:LayoutText(header.dfWarningBadge, 6, indicatorGroup and 30 or 52)
    else
        chrome:LayoutText(badgeBg, 6, indicatorGroup and 30 or 52)
    end
    chrome:Paint()


    local delBtn
    if not indicatorGroup then
        delBtn = GUI:CreateCloseButton(header, {
            size = 22,
            onClick = function()




                local wasPIH = effect.config and effect.config.pihSignal
                if isPlaced then
                    RemoveIndicatorInstance(effect.auraName, effect.indicatorID)
                else
                    local auraCfg = CurrentAuraPool()[effect.auraName]
                    if auraCfg then auraCfg[effect.typeKey] = nil end
                    S.CleanupAdHocAura(effect.auraName)
                end
                if wasPIH and P.PIH_ReDerive then P.PIH_ReDerive() end
                expandedCards[cardKey] = nil
                S.SwitchTab("effects")
                RefreshPlacedIndicators()
                RefreshPreviewEffects()





                DF:InvalidateAuraLayout()
                DF:UpdateAllFrames()
                if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end
            end,
        })
        delBtn:SetPoint("RIGHT", -4, 0)
        delBtn:SetFrameLevel(header:GetFrameLevel() + 2)
    end







    do
        local cfgTable = effect.config
        local mediaPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
        local eyeBtn = DF.GUI:CreateGlyphButton(header, { size = 18 })
        if delBtn then
            eyeBtn:SetPoint("RIGHT", delBtn, "LEFT", -4, 0)
        else
            eyeBtn:SetPoint("RIGHT", header, "RIGHT", -6, 0)
        end
        local function shown() return not cfgTable or cfgTable.enabled ~= false end








        local function tracksNothing()
            return DF.ADPlacementTracksNothing
                and DF:ADPlacementTracksNothing((not IsOtherTab()) and ResolveSpec() or nil,
                        effect.auraName, cfgTable) or false
        end


        local function updateEyeIcon()
            local dead = tracksNothing()
            if dead then
                eyeBtn:SetGlyph(mediaPath .. "visibility_off.png", { 0.3, 0.3, 0.3 })
            elseif shown() then
                eyeBtn:SetGlyph(mediaPath .. "visibility.png", { 0.95, 0.95, 0.95 })
            else
                eyeBtn:SetGlyph(mediaPath .. "visibility_off.png", { 0.45, 0.45, 0.45 })
            end
            eyeBtn:SetGlyphHover(shown() and not dead)


            eyeBtn.tooltip = dead and L["Nothing ticked — this indicator will not show."] or nil
        end
        updateEyeIcon()
        eyeBtn:RegisterForClicks("LeftButtonUp")
        eyeBtn:SetFrameLevel(header:GetFrameLevel() + 2)








        eyeBtn:SetScript("OnClick", function()
            if not cfgTable then return end
            if tracksNothing() then return end
            cfgTable.enabled = (cfgTable.enabled == false) and true or false
            updateEyeIcon()


            if effect.typeKey == "sound" and cfgTable.enabled == false
                and DF.AuraDesigner.SoundEngine then
                DF.AuraDesigner.SoundEngine:StopAura(effect.auraName)
            end



            S.SwitchTab("effects")
            RefreshPlacedIndicators()
            RefreshPreviewEffects()
            DF:InvalidateAuraLayout()
            DF:UpdateAllFrames()
            if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end
        end)







        if not shown() or tracksNothing() then
            spellIcon:SetAlpha(0.4)
            chrome:SetDimmed(true)
        end
    end


    header:SetScript("OnClick", function()
        expandedCards[cardKey] = not expandedCards[cardKey]
        S.SwitchTab("effects")
    end)

    local totalCardH = P.CardHeaderHeight()


    if isExpanded then
        local body = P.CreateCardBody(card, header)


        local proxy
        if isPlaced then
            proxy = CreateInstanceProxy(effect.auraName, effect.indicatorID)
        else
            proxy = CreateProxy(effect.auraName, effect.typeKey)
        end


        local bodyWidth = (S.tabContentFrame and S.tabContentFrame:GetWidth() or 260) - 24
        if bodyWidth < 100 then bodyWidth = 240 end

        local triggersH = 0


        if not isPlaced then
            triggersH = S.BuildEffectTriggersBlock(body, effect, bodyWidth, 0)
            triggersH = triggersH + S.BuildEffectPriorityBlock(body, effect, proxy, bodyWidth, triggersH)
        end










        if ShowsOthersOnly() and effect.typeKey ~= "sound" then
            local ooCb = GUI:CreateCheckbox(body, L["Others Only"], proxy, "othersOnly",
                                            S.EffectOthersOnlyChanged)
            ooCb:SetPoint("TOPLEFT", body, "TOPLEFT", 8, -(triggersH + 12))
            ooCb:SetWidth(bodyWidth - 16)
            ooCb.tooltip = L["Only show this effect for other players' casts of the buff."]
            triggersH = triggersH + 34
        end








        if not P.IsPIHelperTab() then
            local meCb = GUI:CreateCheckbox(body, L["Only on My Frame"], proxy, "onlyMyFrame",
                                            S.EffectOthersOnlyChanged)
            meCb:SetPoint("TOPLEFT", body, "TOPLEFT", 8, -(triggersH + 12))
            meCb:SetWidth(bodyWidth - 16)
            meCb.tooltip = L["Only show this effect on your own frame. Use it for self-buffs such as Inner Fire."]
            triggersH = triggersH + 34
        end

        local _, bodyH = BuildTypeContent(body, effect.typeKey, effect.auraName, bodyWidth, proxy, triggersH, indicatorGroup, effect.indicatorID)


        local collapseBarH = 14
        local collapseBar = CreateFrame("Button", nil, body)
        collapseBar:SetHeight(collapseBarH)
        collapseBar:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", 1, 1)
        collapseBar:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", -1, 1)

        local barBg = collapseBar:CreateTexture(nil, "BACKGROUND")
        barBg:SetAllPoints()
        barBg:SetColorTexture(1, 1, 1, 0.03)

        local barIcon = collapseBar:CreateTexture(nil, "OVERLAY")
        barIcon:SetSize(8, 8)
        barIcon:SetPoint("CENTER", 0, 0)
        barIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
        barIcon:SetVertexColor(1, 1, 1, 0.3)

        collapseBar:SetScript("OnEnter", function()
            barBg:SetColorTexture(1, 1, 1, 0.06)
            barIcon:SetVertexColor(1, 1, 1, 0.6)
        end)
        collapseBar:SetScript("OnLeave", function()
            barBg:SetColorTexture(1, 1, 1, 0.03)
            barIcon:SetVertexColor(1, 1, 1, 0.3)
        end)
        collapseBar:SetScript("OnClick", function()
            expandedCards[cardKey] = false
            S.SwitchTab("effects")
        end)

        local contentH = (bodyH or 50) + triggersH + collapseBarH
        body:SetHeight(contentH)
        totalCardH = totalCardH + contentH
    end

    card:SetHeight(totalCardH)
    return yPos - totalCardH - P.CardGap()
end




































































local function AddFlowEffects()
    return {
        { type = "icon",       mode = "placed", label = L["Icon"],
          desc = L["The spell's own artwork"],          filterable = false },
        { type = "square",     mode = "placed", label = L["Square"],
          desc = L["A small coloured square"],          filterable = false },
        { type = "bar",        mode = "placed", label = L["Bar"],
          desc = L["A bar that drains as it expires"],  filterable = false },
        { type = "border",     mode = "frame",  label = L["Border"],
          desc = L["Outlines the whole frame"],         filterable = true  },
        { type = "healthbar",  mode = "frame",  label = L["Health Bar Color"],
          desc = L["Recolours the health bar"],         filterable = true  },
        { type = "background", mode = "frame",  label = L["Background Color"],
          desc = L["Recolours the frame background"],   filterable = true  },
        { type = "nametext",   mode = "frame",  label = L["Name Text Color"],
          desc = L["Recolours the player's name"],      filterable = true  },
        { type = "healthtext", mode = "frame",  label = L["Health Text Color"],
          desc = L["Recolours the health numbers"],     filterable = true  },


        { type = "sound",      mode = "frame",  label = L["Sound Alert"],
          desc = L["Plays a sound. Nothing changes on the frame."], filterable = false },
    }
end
P.AddFlowEffects = AddFlowEffects







local DEFAULT_TILE_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"








local function PaintEffectOnThumb(pv, typeKey, staticSpellID)
    local mock = pv.mockFrame
    if not mock then return end
    local c = BADGE_COLORS[typeKey] or GetThemeColor()
    local defs = TYPE_DEFAULTS and TYPE_DEFAULTS[typeKey] or nil
    local anchorName = (defs and defs.anchor) or "TOPLEFT"
    local pos = ANCHOR_POSITIONS[anchorName] or ANCHOR_POSITIONS.TOPLEFT

    if typeKey == "icon" then
        local size = (defs and defs.size) or 24
        local ring = mock:CreateTexture(nil, "OVERLAY", nil, 1)
        ring:SetColorTexture(0, 0, 0, 0.85)
        ring:SetSize(size + 2, size + 2)
        ring:SetPoint(pos.ax, mock, pos.ay, 0, 0)
        local ico = mock:CreateTexture(nil, "OVERLAY", nil, 2)
        ico:SetSize(size, size)
        ico:SetPoint("CENTER", ring, "CENTER", 0, 0)
        local pinned = staticSpellID and C_Spell and C_Spell.GetSpellTexture
            and C_Spell.GetSpellTexture(staticSpellID) or nil
        ico:SetTexture(pinned or DEFAULT_TILE_ICON)
        ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)







        if not pinned then pv.spellIcon = ico end

    elseif typeKey == "square" then
        local size = (defs and defs.size) or 24
        local ring = mock:CreateTexture(nil, "OVERLAY", nil, 1)
        ring:SetColorTexture(0, 0, 0, 1)
        ring:SetSize(size + 2, size + 2)
        ring:SetPoint(pos.ax, mock, pos.ay, 0, 0)
        local sq = mock:CreateTexture(nil, "OVERLAY", nil, 2)
        sq:SetColorTexture(c.r, c.g, c.b, 1)
        sq:SetSize(size, size)
        sq:SetPoint("CENTER", ring, "CENTER", 0, 0)

    elseif typeKey == "bar" then

        local barH = (defs and defs.height) or 6
        local bg = mock:CreateTexture(nil, "OVERLAY", nil, 1)
        bg:SetColorTexture(0, 0, 0, 0.5)
        bg:SetHeight(barH)
        bg:SetPoint("BOTTOMLEFT", mock, "BOTTOMLEFT", 1, 1)
        bg:SetPoint("BOTTOMRIGHT", mock, "BOTTOMRIGHT", -1, 1)
        local fill = mock:CreateTexture(nil, "OVERLAY", nil, 2)
        fill:SetColorTexture(c.r, c.g, c.b, 1)
        fill:SetHeight(barH)
        fill:SetPoint("BOTTOMLEFT", bg, "BOTTOMLEFT", 0, 0)
        fill:SetPoint("TOPLEFT", bg, "TOPLEFT", 0, 0)


        fill:SetWidth(((mock:GetWidth() or 125) - 2) * 0.66)

    elseif typeKey == "border" then


        local T = 2
        for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, T }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, T },
                             { "TOPLEFT", "BOTTOMLEFT", T, nil }, { "TOPRIGHT", "BOTTOMRIGHT", T, nil } }) do
            local t = mock:CreateTexture(nil, "OVERLAY", nil, 3)
            t:SetColorTexture(c.r, c.g, c.b, 1)
            t:SetPoint(e[1], mock, e[1], 0, 0)
            t:SetPoint(e[2], mock, e[2], 0, 0)
            if e[3] then t:SetWidth(e[3]) end
            if e[4] then t:SetHeight(e[4]) end
        end

    elseif typeKey == "healthbar" then


        if pv.healthFill then pv.healthFill:SetVertexColor(c.r, c.g, c.b, 1) end

    elseif typeKey == "background" then



        if pv.healthBg then pv.healthBg:SetColorTexture(c.r, c.g, c.b, 0.85) end

    elseif typeKey == "nametext" then
        if pv.nameText then pv.nameText:SetTextColor(c.r, c.g, c.b, 1) end

    elseif typeKey == "healthtext" then
        if pv.hpText then pv.hpText:SetTextColor(c.r, c.g, c.b, 1) end

    elseif typeKey == "sound" then













        local size = 26


        local plate = mock:CreateTexture(nil, "OVERLAY", nil, 1)
        plate:SetColorTexture(0, 0, 0, 0.55)
        plate:SetSize(size + 6, size + 6)
        plate:SetPoint("CENTER", mock, "CENTER", 0, 0)
        local note = mock:CreateTexture(nil, "OVERLAY", nil, 2)
        note:SetSize(size, size)
        note:SetPoint("CENTER", plate, "CENTER", 0, 0)
        note:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\music_note.png")
        note:SetVertexColor(c.r, c.g, c.b, 1)

    end
end

















local TILE_PAD, TILE_PIC_H, TILE_LABEL_H = 3, 44, 22

local function CreateFrameTile(parent, opts)
    opts = opts or {}
    local W = opts.width or 82
    local picH = opts.picHeight or TILE_PIC_H
    local accent = opts.accent or GetThemeColor()

    local tile = CreateFrame("Button", nil, parent, "BackdropTemplate")
    tile:SetSize(W, TILE_PAD * 2 + picH + TILE_LABEL_H)
    GUI:StyleButton(tile, { accent = accent })



    tile.layoutHeight = tile:GetHeight()

    local pv = CreateFramePreview(tile, -TILE_PAD, nil, {
        thumb     = { w = W - TILE_PAD * 2, h = picH, x = TILE_PAD },
        placement = false,
        hideLabel = true,
    })
    tile.preview = pv
    if opts.Paint then opts.Paint(pv) end


    if pv.DisableMouseTree then pv.DisableMouseTree() end

    local lbl = tile:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(lbl, 10, "")
    lbl:SetPoint("TOPLEFT", TILE_PAD, -(TILE_PAD + picH))
    lbl:SetPoint("TOPRIGHT", -TILE_PAD, -(TILE_PAD + picH))
    lbl:SetHeight(TILE_LABEL_H)
    lbl:SetJustifyH("CENTER")
    lbl:SetJustifyV("TOP")
    lbl:SetWordWrap(true)
    lbl:SetText(opts.label or "")
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    tile.label = lbl





    tile.SetTileState = function(self, state)
        self.dfTileState = state
        if state == "disabled" then
            self:SetActive(false)
            self:SetDisabled(true)
        else
            self:SetDisabled(false)
            self:SetActive(state == "selected")
        end
        local a = (state == "disabled") and 0.35 or 1
        if pv then pv:SetAlpha(a) end
        lbl:SetAlpha(a)
    end
    tile:SetTileState("normal")










    local capFrame
    tile.SetCaption = function(self, text)
        local cap = capFrame
        if not (text and text ~= "") then
            if cap then cap:Hide() end
            return
        end
        if not cap then
            cap = CreateFrame("Frame", nil, self)
            cap:SetPoint("BOTTOMLEFT", self, "TOPLEFT", TILE_PAD, -(TILE_PAD + picH))
            cap:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", -TILE_PAD, -(TILE_PAD + picH))
            cap:SetHeight(14)
            local plate = cap:CreateTexture(nil, "BACKGROUND")
            plate:SetAllPoints(cap)
            plate:SetColorTexture(0, 0, 0, 0.75)
            local fs = cap:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(fs, 9, "")
            fs:SetPoint("LEFT", 2, 0)
            fs:SetPoint("RIGHT", -2, 0)
            fs:SetJustifyH("CENTER")
            fs:SetWordWrap(false)
            fs:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            cap.text = fs
            capFrame = cap
            self.dfCaption = cap
        end
        cap:SetFrameLevel(((pv and pv.GetFrameLevel and pv:GetFrameLevel()) or self:GetFrameLevel() or 1) + 5)
        cap.text:SetText(text)
        cap:Show()
    end

    tile:SetScript("OnClick", function(self)
        if self.dfDisabled then return end
        if opts.onClick then opts.onClick(self) end
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)


    tile.dfTooltip = opts.tooltip
    tile:HookScript("OnEnter", function(self)
        local t = self.dfTooltip
        if type(t) == "table" then GUI:ShowTooltip(self, t) end
    end)
    tile:HookScript("OnLeave", function() GUI:HideTooltip() end)

    return tile
end
P.CreateFrameTile = CreateFrameTile





local ANCHOR_GRID_ROWS = {
    { "TOPLEFT",    "TOP",    "TOPRIGHT"    },
    { "LEFT",       "CENTER", "RIGHT"       },
    { "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" },
}
local ANCHOR_CELL, ANCHOR_GUTTER = 18, 2

local function CreateAnchorPicker(parent, opts)
    opts = opts or {}
    local grid = CreateFrame("Frame", nil, parent)
    local span = ANCHOR_CELL * 3 + ANCHOR_GUTTER * 2

    grid:SetSize(span, span)

    local btns, current = {}, nil
    local function Paint()
        for point, b in pairs(btns) do
            b:SetActive(point == current)
        end
    end

    for row = 1, 3 do
        for col = 1, 3 do
            local point = ANCHOR_GRID_ROWS[row][col]
            local b = CreateFrame("Button", nil, grid, "BackdropTemplate")
            b:SetPoint("TOPLEFT", grid, "TOPLEFT",
                       (col - 1) * (ANCHOR_CELL + ANCHOR_GUTTER),
                       -((row - 1) * (ANCHOR_CELL + ANCHOR_GUTTER)))
            GUI:StyleButton(b, { width = ANCHOR_CELL, height = ANCHOR_CELL })
            btns[point] = b
            b:SetScript("OnClick", function(self)
                if self.dfDisabled then return end
                current = point
                Paint()
                if opts.onChanged then opts.onChanged(point) end
                PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            end)
            b:HookScript("OnEnter", function(self)
                GUI:ShowTooltip(self, { title = (OPTS.ANCHOR_OPTIONS or {})[point] or point })
            end)
            b:HookScript("OnLeave", function() GUI:HideTooltip() end)
        end
    end

    grid.Get = function() return current end
    grid.Set = function(_, point)
        current = point
        Paint()
    end
    grid.SetGridEnabled = function(_, enabled)
        for _, b in pairs(btns) do b:SetDisabled(not enabled) end


        if enabled then Paint() end
    end
    grid.buttons = btns
    return grid
end





local SECTION_HEAD_H = 16

local SOURCE_LINE_H = 18






















local SEC_TODO     = "todo"
local SEC_ACTIVE   = "active"
local SEC_ANSWERED = "answered"
local SEC_NA       = "na"
P.SectionStates = { TODO = SEC_TODO, ACTIVE = SEC_ACTIVE,
                    ANSWERED = SEC_ANSWERED, NA = SEC_NA }





local function CreateNumberedHeading(parent, number, caption, y, width, x)
    local head = CreateFrame("Frame", nil, parent)
    head:SetSize(width, SECTION_HEAD_H)
    head:SetPoint("TOPLEFT", x or 0, y)

    local num = head:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(num, 9, "")
    num:SetPoint("LEFT", 0, 0)
    num:SetText(tostring(number))
    local tc = GetThemeColor()
    num:SetTextColor(tc.r, tc.g, tc.b)







    local tag = head:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(tag, 9, "")
    tag:SetPoint("RIGHT", head, "RIGHT", 0, 0)
    tag:SetJustifyH("RIGHT")
    tag:SetWordWrap(false)
    tag:SetText("")
    tag:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    local cap = head:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(cap, 9, "")
    cap:SetPoint("LEFT", num, "RIGHT", 6, 0)
    cap:SetPoint("RIGHT", tag, "LEFT", -6, 0)
    cap:SetJustifyH("LEFT")
    cap:SetWordWrap(false)
    cap:SetText(caption)
    cap:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    head.caption = cap
    head.tag = tag




    local tick = head:CreateTexture(nil, "OVERLAY")
    tick:SetSize(12, 12)
    tick:SetPoint("RIGHT", head, "RIGHT", 0, 0)
    tick:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\check.png")
    tick:SetVertexColor(tc.r, tc.g, tc.b, 1)
    tick:Hide()
    head.tick = tick









    local speaks = false
    head.SetSpeaks = function(_, on) speaks = on and true or false end
    head.SetHeadState = function(self, state, tagText)
        state = state or SEC_TODO
        local speak = speaks


        local a = (state == SEC_TODO) and 0.4 or 1
        num:SetAlpha(a)
        cap:SetAlpha(a)
        tag:SetAlpha(a)


        if state == SEC_ACTIVE or state == SEC_NA then
            cap:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else
            cap:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end




        local tagStr = ""
        if state == SEC_NA then
            tagStr = tagText or ""
        elseif speak and state == SEC_ACTIVE then
            tagStr = L["Next"]
        end
        tag:SetText(tagStr)
        if speak and state == SEC_ACTIVE then
            tag:SetTextColor(tc.r, tc.g, tc.b)
        else
            tag:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
        local ticked = speak and state == SEC_ANSWERED
        if ticked then tick:Show() else tick:Hide() end

        cap:SetPoint("RIGHT", ticked and tick or tag, "LEFT", -6, 0)
        self.dfHeadState = state
    end




    head:SetHeadState(SEC_ANSWERED)
    return head
end
P.CreateNumberedHeading = CreateNumberedHeading

















































local PANE_GUTTER = 6
local SECTION_RING_PAD = PANE_GUTTER









local SECTION_GAP = PANE_GUTTER + 2
local SECTION_RING_LIFT = 6

local function CreateSectionOutline(parent, width)
    local ring = CreateFrame("Frame", nil, parent)
    ring:SetWidth(width)



    ring:SetHeight(1)
    local tc = GetThemeColor()





    local style = GUI.GetSurfaceStyle and GUI:GetSurfaceStyle() or nil
    GUI:CreateRoundedSurface(ring, {
        radius      = style and style.radius or 6,
        borderWidth = style and (style.rowBorderWidth or style.borderWidth) or 1,
        fill        = false,
        border      = { tc.r, tc.g, tc.b, 1 },
    })
    MakeMouseInert(ring)
    ring:Hide()




    ring.SetSpan = function(self, topY, bottomY)
        local top = min(topY + SECTION_RING_PAD, 0)
        local h = max((top - bottomY) + SECTION_RING_PAD, 1)
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", 0, top)
        self:SetHeight(h)
    end
    ring.Lift = function(self)
        local p = self:GetParent()
        local lvl = (p and p.GetFrameLevel and p:GetFrameLevel()) or 0
        self:SetFrameLevel(lvl + SECTION_RING_LIFT)
    end
    return ring
end
P.CreateSectionOutline = CreateSectionOutline




local function SetOutlineActive(ring, active)
    if active then



        ring:Lift()
        ring:Show()
    else
        ring:Hide()
    end
end



































S.BuildAddIndicatorPane = function(host, opts)
    opts = opts or {}
    local W = opts.width or 260
    local srcOnly = (opts.source == "spell" or opts.source == "filter") and opts.source or nil
    local inline = opts.inline and true or false




    local G = PANE_GUTTER
    local CW = W - G * 2
    local tc = GetThemeColor()
    local EFFECTS = AddFlowEffects()
    local EFFECT_BY_TYPE = {}
    for _, e in ipairs(EFFECTS) do EFFECT_BY_TYPE[e.type] = e end



    local source

    local selected


    local anchor
    local Sync

    local tiles = {}
    local sec1Head, sec2Head, sec3Head, grid, gridNote, addBtn, spellBtn, filterBtn, sourceText


    local sec1Ring, sec2Ring, sec3Ring, pointer



    local secTop, secEnd = {}, {}



    local sec2Note, tileBlock, tilesH, sec2BodyTop, sec3Line, noteBox, Relayout



    local function Finish()
        if opts.Close then opts.Close() end
        S.SwitchTab("effects")
        RefreshPlacedIndicators()
        RefreshPreviewEffects()
    end




    local function AlreadyHas(typeKey)
        if not source then return false end
        if source.kind == "filter" then
            return HasFrameEffect(source.ref, typeKey)
        end
        local eff = EFFECT_BY_TYPE[typeKey]
        if eff and eff.mode == "placed" then
            return IsAuraTypePlaced(source.auraName, typeKey)
        end
        return HasFrameEffect(source.auraName, typeKey)
    end



    local function Available(typeKey)
        if not source then return false end
        if source.kind ~= "filter" then return true end
        local eff = EFFECT_BY_TYPE[typeKey]
        return (eff and eff.filterable) or false
    end






    local function SelectType(typeKey)
        if not EFFECT_BY_TYPE[typeKey] then return false end
        if not source then return false end
        if not Available(typeKey) then return false end
        if AlreadyHas(typeKey) then
            DF:Say(L["Already added."])
            return false
        end
        selected = typeKey
        local defs = TYPE_DEFAULTS and TYPE_DEFAULTS[typeKey] or nil
        anchor = (defs and defs.anchor) or "TOPLEFT"
        Sync()
        return true
    end

    local function PickSpell(auraName, display)
        if not auraName then return false end
        source = { kind = "spell", auraName = auraName, display = display or auraName }


        Sync()
        return true
    end

    local function PickFilter(kind, key)
        local ref = DF:MakeADFilterRef(kind, key)
        if not ref then return false end
        source = { kind = "filter", ref = ref,
                   display = DF:ADFilterRefDisplayName(ref) or ref }
        Sync()
        return true
    end

    local function Commit()
        if not (source and selected) then return false end
        if not Available(selected) then return false end
        if AlreadyHas(selected) then



            DF:Say(L["Already added."])
            Sync()
            return false
        end
        local eff = EFFECT_BY_TYPE[selected]



        local ok
        if source.kind == "filter" then
            ok = AddPickedSpell(source.ref, selected, "frame")
        else
            ok = AddPickedSpell(source.auraName, selected, eff.mode,
                                (eff.mode == "placed") and anchor or nil)
        end
        if ok == false then return false end
        Finish()
        return true
    end







    local y = -SECTION_RING_PAD


    secTop[1] = y
    sec1Head = CreateNumberedHeading(host, 1, L["WHICH AURA?"], y, CW, G)
    y = y - (SECTION_HEAD_H + 4)

    local function OpenSpellStep()
        local isOther = IsOtherTab()
        local spec = (not isOther) and ResolveSpec() or nil
        local specInfo = spec and DF.AuraDesigner.SpecInfo[spec]
        OpenADPicker({
            title = L["Select a spell"],
            subtitle = L["Add Indicator"],
            subtitleColor = tc,
            records = function() return BuildADPickerRecords(false) end,
            classLock = (not isOther) and specInfo and specInfo.class or nil,




            isBlocked = ADCrossBlockText,
            rowActions = {
                {
                    label = L["Select"],
                    handler = function(rec, _, picker)
                        PickSpell(rec.auraName, rec.display or rec.auraName)
                        picker:Close()
                    end,
                },
            },
            allowAddByID = true,
            onAddByID = function(idNum, _, picker, idText)
                local auraName, display, _, blocked = ADResolveByID(idNum, idText)
                if blocked then picker:Echo(blocked) return end
                if not auraName then return end
                PickSpell(auraName, display or auraName)
                picker:Close()
                return true
            end,
        })
    end











    local function OpenFilterStep()
        OpenADFilterPicker({
            title = L["Filters"],
            subtitle = L["Add Indicator"],
            subtitleColor = tc,



            actionLabel = L["Select"],
            onPick = function(kind, key) PickFilter(kind, key) end,
        })
    end


















    local SRC_GAP = 7
    local SRC_W = floor((CW - SRC_GAP) / 2)





    if srcOnly ~= "filter" then
        spellBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
        spellBtn:SetPoint("TOPLEFT", G, y)
        GUI:StyleButton(spellBtn, {
            width = srcOnly and CW or SRC_W, height = 30, primary = true, align = "left",
            fitText = false,
            icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png", size = 14 },
            text = L["Select a spell"], font = "DFFontHighlight",
        })
        spellBtn:SetScript("OnClick", OpenSpellStep)
    end

    if srcOnly ~= "spell" then
        filterBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
        filterBtn:SetPoint("TOPLEFT", srcOnly and G or (G + SRC_W + SRC_GAP), y)
        GUI:StyleButton(filterBtn, {
            width = srcOnly and CW or (CW - SRC_W - SRC_GAP), height = 30, primary = true,
            align = "left", fitText = false,
            icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\filter_list.png", size = 14 },
            text = L["Select a filter"], font = "DFFontHighlight",
        })
        filterBtn:SetScript("OnClick", OpenFilterStep)
    end
    y = y - 34




    local srcBox = CreateFrame("Frame", nil, host)
    srcBox:SetSize(CW, SOURCE_LINE_H)
    srcBox:SetPoint("TOPLEFT", G, y)
    sourceText = srcBox:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(sourceText, 10, "")
    sourceText:SetPoint("LEFT", 0, 0)
    sourceText:SetPoint("RIGHT", 0, 0)
    sourceText:SetJustifyH("LEFT")
    sourceText:SetWordWrap(false)
    secEnd[1] = y - SOURCE_LINE_H
    y = y - (SOURCE_LINE_H + SECTION_GAP)


    secTop[2] = y
    sec2Head = CreateNumberedHeading(host, 2, L["HOW SHOULD IT SHOW?"], y, CW, G)
    y = y - (SECTION_HEAD_H + 4)






    local tileParent, tileX0, rowTop0 = host, G, y
    if inline then
        sec2BodyTop = y
        sec2Note = CreateFrame("Frame", nil, host)
        sec2Note:SetSize(CW, SOURCE_LINE_H)
        sec2Note:SetPoint("TOPLEFT", G, y)
        local nt = sec2Note:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(nt, 10, "")
        nt:SetPoint("LEFT", 0, 0)
        nt:SetPoint("RIGHT", 0, 0)
        nt:SetJustifyH("LEFT")
        nt:SetWordWrap(false)
        nt:SetText(L["Choose an aura first."])
        nt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        sec2Note.text = nt
        tileBlock = CreateFrame("Frame", nil, host)
        tileBlock:SetWidth(CW)
        tileBlock:SetHeight(1)
        tileBlock:SetPoint("TOPLEFT", G, y)
        tileParent, tileX0, rowTop0 = tileBlock, 0, 0
    end

    local TILE_COLS, TILE_GAP = 3, 7
    local TILE_PIC_FIT
    if opts.fitWidth then





        local fits = floor((CW + TILE_GAP) / (78 + TILE_GAP))
        local n = #EFFECTS
        if fits >= n then
            TILE_COLS = n
        elseif fits > 3 then
            local rows = math.ceil(n / fits)
            TILE_COLS = math.ceil(n / rows)
        end
    end
    local TILE_W = floor((CW - TILE_GAP * (TILE_COLS - 1)) / TILE_COLS)
    if opts.fitWidth then



        TILE_PIC_FIT = max(TILE_PIC_H, min(floor((TILE_W - TILE_PAD * 2) * 44 / 72), 64))
    end
    local rowTop, rowH = rowTop0, 0
    for i, eff in ipairs(EFFECTS) do
        local col = (i - 1) % TILE_COLS
        local capturedType = eff.type
        local tile = CreateFrameTile(tileParent, {
            width = TILE_W, picHeight = TILE_PIC_FIT,
            label = eff.label,
            accent = BADGE_COLORS[eff.type] or tc,
            tooltip = { title = eff.label, lines = { eff.desc } },
            Paint = function(pv) PaintEffectOnThumb(pv, capturedType) end,
            onClick = function() SelectType(capturedType) end,
        })
        tile:SetPoint("TOPLEFT", tileX0 + col * (TILE_W + TILE_GAP), rowTop)
        rowH = max(rowH, tile.layoutHeight or 72)
        tiles[eff.type] = tile
        if col == TILE_COLS - 1 or i == #EFFECTS then
            rowTop = rowTop - (rowH + TILE_GAP)
            rowH = 0
        end
    end
    if inline then

        tilesH = -(rowTop + TILE_GAP)
        tileBlock:SetHeight(max(tilesH, 1))
        rowTop = y + rowTop
    end

    secEnd[2] = rowTop + TILE_GAP


    y = rowTop + TILE_GAP - SECTION_GAP


    secTop[3] = y
    sec3Head = CreateNumberedHeading(host, 3, L["WHERE?"], y, CW, G)
    y = y - (SECTION_HEAD_H + 4)





    grid = CreateAnchorPicker(host, { onChanged = function(point)
        anchor = point
        Sync()
    end })
    grid:SetPoint("TOPLEFT", G, y)



    noteBox = CreateFrame("Frame", nil, host)
    noteBox:SetSize(CW - (ANCHOR_CELL * 3 + ANCHOR_GUTTER * 2) - 10,
                    ANCHOR_CELL * 3 + ANCHOR_GUTTER * 2)
    noteBox:SetPoint("TOPLEFT", G + ANCHOR_CELL * 3 + ANCHOR_GUTTER * 2 + 10, y)
    gridNote = noteBox:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(gridNote, 10, "")
    gridNote:SetPoint("TOPLEFT", 0, 0)
    gridNote:SetPoint("TOPRIGHT", 0, 0)
    gridNote:SetJustifyH("LEFT")
    gridNote:SetWordWrap(true)
    gridNote:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)






    if inline then
        sec3Line = CreateFrame("Frame", nil, host)
        sec3Line:SetSize(CW, SOURCE_LINE_H)
        sec3Line:SetPoint("TOPLEFT", G, y)
        local lt = sec3Line:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(lt, 10, "")
        lt:SetPoint("TOPLEFT", 0, -2)
        lt:SetPoint("TOPRIGHT", 0, -2)
        lt:SetJustifyH("LEFT")
        lt:SetWordWrap(true)
        sec3Line.text = lt
        sec3Line:Hide()
    end
    secEnd[3] = y - (ANCHOR_CELL * 3 + ANCHOR_GUTTER * 2)


    y = y - (ANCHOR_CELL * 3 + ANCHOR_GUTTER * 2 + SECTION_GAP)














    local POINTER_H = 14
    pointer = CreateFrame("Frame", nil, host)
    pointer:SetSize(CW, POINTER_H)
    pointer:SetPoint("TOPLEFT", G, y)
    local ptrText = pointer:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(ptrText, 10, "")
    ptrText:SetPoint("CENTER", pointer, "CENTER", -9, 0)
    ptrText:SetJustifyH("CENTER")
    ptrText:SetWordWrap(false)
    ptrText:SetText(L["Ready to add"])
    ptrText:SetTextColor(tc.r, tc.g, tc.b)



    local ptrArrow = pointer:CreateTexture(nil, "OVERLAY")
    ptrArrow:SetSize(12, 12)
    ptrArrow:SetPoint("LEFT", ptrText, "RIGHT", 4, 0)
    ptrArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
    ptrArrow:SetVertexColor(tc.r, tc.g, tc.b, 1)
    MakeMouseInert(pointer)
    pointer:Hide()
    y = y - (POINTER_H + 2)


    addBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
    addBtn:SetPoint("TOPLEFT", G, y)
    addBtn:SetPoint("TOPRIGHT", -G, y)
    GUI:StyleButton(addBtn, {
        height = 30, primary = true,
        text = L["Add to my frames"], font = "DFFontHighlight",
    })
    addBtn:SetScript("OnClick", function(self)
        if self.dfDisabled then return end
        Commit()
    end)
    y = y - 32











    sec1Ring = CreateSectionOutline(host, W)
    sec1Ring:SetSpan(secTop[1], secEnd[1])
    sec2Ring = CreateSectionOutline(host, W)
    sec2Ring:SetSpan(secTop[2], secEnd[2])
    sec3Ring = CreateSectionOutline(host, W)
    sec3Ring:SetSpan(secTop[3], secEnd[3])

    local paneH = max(-y + 2, 1)






    if inline then
        for _, e in ipairs({ sec1Head, sec2Head, sec3Head }) do e:SetSpeaks(true) end
        local GRID_SPAN = ANCHOR_CELL * 3 + ANCHOR_GUTTER * 2
        Relayout = function(noAura, placedPick)
            local ry = sec2BodyTop
            if noAura then
                sec2Note:Show()
                ry = ry - SOURCE_LINE_H
            else
                sec2Note:Hide()
            end
            tileBlock:ClearAllPoints()
            tileBlock:SetPoint("TOPLEFT", G, ry)
            ry = ry - tilesH
            secEnd[2] = ry
            ry = ry - SECTION_GAP

            secTop[3] = ry
            sec3Head:ClearAllPoints()
            sec3Head:SetPoint("TOPLEFT", G, ry)
            ry = ry - (SECTION_HEAD_H + 4)
            if placedPick then
                grid:ClearAllPoints()
                grid:SetPoint("TOPLEFT", G, ry)
                grid:Show()
                noteBox:ClearAllPoints()
                noteBox:SetPoint("TOPLEFT", G + GRID_SPAN + 10, ry)
                noteBox:Show()
                sec3Line:Hide()
                ry = ry - GRID_SPAN
            else
                grid:Hide()
                noteBox:Hide()
                sec3Line:ClearAllPoints()
                sec3Line:SetPoint("TOPLEFT", G, ry)
                local sh = sec3Line.text:GetStringHeight()
                local lineH = max(SOURCE_LINE_H, (type(sh) == "number" and math.ceil(sh) or 0) + 4)
                sec3Line:SetHeight(lineH)
                sec3Line:Show()
                ry = ry - lineH
            end
            secEnd[3] = ry
            ry = ry - SECTION_GAP

            pointer:ClearAllPoints()
            pointer:SetPoint("TOPLEFT", G, ry)
            ry = ry - (POINTER_H + 2)
            addBtn:ClearAllPoints()
            addBtn:SetPoint("TOPLEFT", G, ry)
            addBtn:SetPoint("TOPRIGHT", -G, ry)
            ry = ry - 32

            sec2Ring:SetSpan(secTop[2], secEnd[2])
            sec3Ring:SetSpan(secTop[3], secEnd[3])
            local h = max(-ry + 2, 1)
            host:SetHeight(h)
            if h ~= paneH then
                paneH = h
                if opts.SetHeight then opts.SetHeight(h) end
            end
        end
    end







    Sync = function()


        if selected and (not Available(selected) or AlreadyHas(selected)) then
            selected = nil
        end







        if source then
            sourceText:SetText(source.display or "")
            sourceText:SetTextColor(tc.r, tc.g, tc.b)
        else


            sourceText:SetText(inline and "" or L["Choose an aura first."])
            sourceText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
        if spellBtn then spellBtn:SetActive(source ~= nil and source.kind == "spell") end
        if filterBtn then filterBtn:SetActive(source ~= nil and source.kind == "filter") end


        local iconTile = tiles.icon
        local iconTex = iconTile and iconTile.preview and iconTile.preview.spellIcon
        if iconTex then
            if source and source.kind == "spell" then
                iconTex:SetTexture(GetAuraIcon(ResolveSpec(), source.auraName)
                                   or DEFAULT_TILE_ICON)
            else
                iconTex:SetTexture(DEFAULT_TILE_ICON)
            end
        end



        local blockDim = inline and not source
        if tileBlock then tileBlock:SetAlpha(blockDim and 0.4 or 1) end
        for _, eff in ipairs(EFFECTS) do
            local tile = tiles[eff.type]
            if tile then
                local state = "normal"
                if blockDim then
                    state = "normal"
                elseif not source or not Available(eff.type) or AlreadyHas(eff.type) then
                    state = "disabled"
                elseif selected == eff.type then
                    state = "selected"
                end
                tile:SetTileState(state)
                if inline then
                    tile:EnableMouse(not blockDim)


                    local caption
                    if source and not Available(eff.type) then
                        caption = L["Not for filters"]
                    elseif source and AlreadyHas(eff.type) then
                        caption = L["Added"]
                    end
                    tile:SetCaption(caption)
                end


                local lines = { eff.desc }
                if not source then
                    lines = { eff.desc, L["Choose an aura first."] }
                elseif not Available(eff.type) then
                    lines = { eff.desc, L["A filter cannot drive this effect."] }
                elseif AlreadyHas(eff.type) then
                    lines = { eff.desc, L["Already added."] }
                end
                tile.dfTooltip = { title = eff.label, lines = lines }
            end
        end

        local pick = selected and EFFECT_BY_TYPE[selected] or nil
        local placedPick = (pick and pick.mode == "placed") and true or false







        local sec3NA = (pick ~= nil) and not placedPick





        local s1 = source and SEC_ANSWERED or SEC_ACTIVE
        local s2 = (not source) and SEC_TODO
                   or (selected and SEC_ANSWERED or SEC_ACTIVE)
        local s3 = sec3NA and SEC_NA
                   or (placedPick and SEC_ANSWERED or SEC_TODO)
        sec1Head:SetHeadState(s1)
        sec2Head:SetHeadState(s2)
        sec3Head:SetHeadState(s3, L["Not needed"])



        SetOutlineActive(sec1Ring, s1 == SEC_ACTIVE)
        SetOutlineActive(sec2Ring, s2 == SEC_ACTIVE)
        SetOutlineActive(sec3Ring, s3 == SEC_ACTIVE)




        grid:Set(placedPick and anchor or nil)
        grid:SetGridEnabled(placedPick and true or false)
        if placedPick then
            gridNote:SetText((OPTS.ANCHOR_OPTIONS or {})[anchor] or anchor or "")
        else
            gridNote:SetText(selected and L["This effect changes the whole frame."]
                                       or L["Pick a look above."])
        end



        if sec3NA then
            gridNote:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else
            gridNote:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end

        if sec3Line then
            sec3Line.text:SetText(selected and L["This effect changes the whole frame."]
                                            or L["Pick a look above."])
            if sec3NA then
                sec3Line.text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            else
                sec3Line.text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            end
        end

        local ready = (source and selected) and true or false
        addBtn:SetDisabled(not ready)


        if ready then pointer:Show() else pointer:Hide() end


        if Relayout then Relayout(not source, placedPick) end
    end






    local r = opts.restore
    if type(r) == "table" and r.source and (not srcOnly or r.source.kind == srcOnly) then
        source, selected, anchor = r.source, r.selected, r.anchor
    end

    Sync()
    host:SetHeight(paneH)
    if opts.SetHeight then opts.SetHeight(paneH) end

    return {
        Sync = Sync, PickSpell = PickSpell, PickFilter = PickFilter,
        SelectType = SelectType, Commit = Commit,


        Snapshot = function()
            return { source = source, selected = selected, anchor = anchor }
        end,
    }
end










local function FilterChips()
    return {
        { key = "all",         label = L["All"]    },
        { key = "icon",        label = L["Icon"]   },
        { key = "square",      label = L["Square"] },
        { key = "bar",         label = L["Bar"]    },
        { key = "border",      label = L["Border"] },
        { key = "healthbar",   label = L["Health"] },
        { key = "nametext",    label = L["Name"]   },
        { key = "healthtext",  label = L["HP"]     },
    }
end
P.FilterChips = FilterChips

local CHIP_H, CHIP_GAP, CHIP_ROW_GAP = 22, 4, 4







S.BuildFilterChips = function(host, width)
    local chipBtns = {}
    for _, chip in ipairs(FilterChips()) do
        local chipBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
        chipBtn:SetHeight(CHIP_H)

        local chipTxt = chipBtn:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(chipTxt, 10, "OUTLINE")
        chipTxt:SetPoint("CENTER", 0, 0)
        chipTxt:SetText(chip.label)
        chipTxt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

        local tw = chipTxt:GetStringWidth()
        chipBtn:SetWidth(max(tw + 16, 32))



        GUI:StyleButton(chipBtn)
        chipBtn.dfChipKey = chip.key
        chipBtn:SetActive((S.activeFilter or "all") == chip.key)

        local capturedKey = chip.key
        chipBtn:SetScript("OnClick", function()
            S.activeFilter = capturedKey





            S.SwitchTab("effects")
        end)

        tinsert(chipBtns, chipBtn)
    end

    local function LayoutChips(w)
        local maxW = tonumber(w) or host:GetWidth() or 0
        if maxW < 20 then maxW = width or 260 end
        local cx, cy = 0, 0
        for _, btn in ipairs(chipBtns) do
            local bw = btn:GetWidth()
            if cx > 0 and (cx + bw) > maxW then
                cx = 0
                cy = cy - (CHIP_H + CHIP_ROW_GAP)
            end
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", host, "TOPLEFT", cx, cy)
            cx = cx + bw + CHIP_GAP
        end
        host:SetHeight(max(-cy + CHIP_H, CHIP_H))
    end
    LayoutChips(width)
    return LayoutChips
end







































PIH_K.SCHEMA  = 12

local function pihSweep()
    local s = P.PIH_Settings()
    if not s then return end







    local from = tonumber(s.schema) or 0
    if from == PIH_K.SCHEMA then return end















    local prevPool = S.activeBuffTab
    S.activeBuffTab = "other"

    local R = DF.FilterRegistry
    local pool = pihOtherPoolRead()






    if from < 4 then

    if type(pool) == "table" then
        for auraName, auraCfg in pairs(pool) do
            if type(auraCfg) == "table" then
                for _, typeKey in ipairs(P.FRAME_LEVEL_TYPE_KEYS or {}) do
                    local cfg = auraCfg[typeKey]
                    if type(cfg) == "table" and cfg.pihSignal == "strong" then
                        auraCfg[typeKey] = nil
                    end
                end
                for i = #(auraCfg.indicators or {}), 1, -1 do
                    local inst = auraCfg.indicators[i]
                    if type(inst) == "table" and inst.pihSignal == "strong" then
                        table.remove(auraCfg.indicators, i)
                    end
                end
            end

            if type(auraCfg) == "table" and not next(auraCfg) then pool[auraName] = nil end
        end
    end




    if R then
        local cdId = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
        local f = cdId and R.GetCustomFilter and R:GetCustomFilter(cdId)
        local had = false
        if f then
            for _, sid in ipairs(PIH_K.RACIAL_IDS) do
                if f.spells[sid] or f.rawIDs[sid] then had = true end
                if R.RemoveSpellFromCustom then R:RemoveSpellFromCustom(cdId, sid) end
            end
        end



        if had then s.racials = true end
    end



























    if type(pool) == "table" then
        for auraName, auraCfg in pairs(pool) do
            if type(auraCfg) == "table" then
                for i = #(auraCfg.indicators or {}), 1, -1 do
                    local inst = auraCfg.indicators[i]
                    if type(inst) == "table" and inst.pihSignal and inst.type == "icon" then
                        local sig = inst.pihSignal




                        local carried = { conditions = inst.conditions }
                        table.remove(auraCfg.indicators, i)
                        pihPlace(sig, auraName, "square", carried)
                    end
                end
            end
        end
    end









    end









    do
        local nGroups, nEffects = pihPurgeStrayMarks()


        if (nGroups + nEffects) > 0 then
            DF:Debug("AURADESIGNER",
                "PIH sweep: removed %d retired icon group(s) and %d unreachable effect(s)",
                nGroups, nEffects)
        end
        if s.retainedCfg then s.retainedCfg.iconGroups = nil end
    end







    pihSyncTriggerExtras(s)
    if R then
        local ampId = pihFilterIdByName(PIH_K.FILTERS.amplifiers)
        if ampId and R.DeleteCustomFilter then R:DeleteCustomFilter(ampId) end
    end







    do
        local adDB7 = GetAuraDesignerDB()
        for _, poolT in ipairs(adDB7 and pihAllAuraPools(adDB7) or {}) do
            for _, auraCfg in pairs(poolT) do
                if type(auraCfg) == "table" then
                    for _, inst in ipairs(auraCfg.indicators or {}) do
                        if type(inst) == "table" and inst.pihSignal then
                            inst.showStacks = false
                        end
                    end
                end
            end
        end
    end







    if R and R.SetCuratedDefaults and R.IsCuratedFilter then
        local cdId = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
        if cdId and not R:IsCuratedFilter(cdId) then
            R:SetCuratedDefaults(cdId, pihSeedIDs())
        end
        local infId = pihFilterIdByName(PIH_K.FILTERS.infused)
        if infId and not R:IsCuratedFilter(infId) then
            R:SetCuratedDefaults(infId, { PIH_K.PI_SPELL_ID })
        end
    end










    if pihFilterIdByName(PIH_K.FILTERS.cooldowns) then pihEnsureRacialFilter() end












    do
        local cdId = pihFilterIdByName(PIH_K.FILTERS.cooldowns)
        local f = cdId and R and R.GetCustomFilter and R:GetCustomFilter(cdId)
        if f and R.RemoveSpellFromCustom then
            local seeded = f.dfDefaults or {}
            local n = 0
            for _, sid in ipairs(pihAmplifierIDs(PIH_K.ALL_AMPLIFIERS, true)) do
                if not seeded[sid] and (f.spells[sid] or f.rawIDs[sid]) then
                    R:RemoveSpellFromCustom(cdId, sid)
                    if f.disabled then f.disabled[sid] = nil end
                    n = n + 1
                end
            end
            if f.disabled and not next(f.disabled) then f.disabled = nil end
            if n > 0 then
                if DF:DebugActive("AURADESIGNER") then
                    DF:Debug("AURADESIGNER",
                        "PIH sweep: removed %d amplifier spell(s) copied into the cooldown list; "
                        .. "they are referenced now", n)
                end
            end
        end
    end


    pihSyncTriggerExtras(s)













    do
        local g = P.PIH_IconGroup and P.PIH_IconGroup()
        if g and P.NewLayoutGroupRecord then
            local def = P.NewLayoutGroupRecord(g.id, g.name, "filter")
            for _, k in ipairs({ "iconSize", "maxIcons", "iconsPerRow", "spacing",
                                 "offsetX", "offsetY" }) do
                if g[k] == nil then g[k] = def[k] end
            end
        end
    end










    do
        local g = P.PIH_IconGroup and P.PIH_IconGroup()
        local RENAMED_FROM = {
            ["PI Helper — Cooldown icons"] = true,
            ["PI Helper — Cooldowns"]      = true,
        }
        if g and g.name and RENAMED_FROM[g.name] then
            g.name = PIH_K.ICON_GROUP_NAME
        end
    end

    s.schema = PIH_K.SCHEMA
    S.activeBuffTab = prevPool
    if P.RefreshPlacedIndicators then P.RefreshPlacedIndicators() end
end





P.PIH_Sweep = pihSweep

S.BuildPIHelperCard = function(parent, opts)
    opts = opts or {}


    pihSweep()





    pihSyncTriggerExtras(P.PIH_Settings())
    local yPos = opts.startY or 0
    local Refresh = opts.Refresh or function() end




    local enabled = P.PIH_IsEnabled()






    local banner = CreateFrame("Frame", nil, parent, "BackdropTemplate")





    banner:SetHeight(32)
    banner:SetPoint("TOPLEFT", 8, yPos)
    banner:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
    GUI:CreatePanelBackdrop(banner, { borderColor = { r = 0.30, g = 0.30, b = 0.30, a = 0.5 } })

    local cb = CreateFrame("CheckButton", nil, banner, "BackdropTemplate")
    cb:SetPoint("TOPLEFT", banner, "TOPLEFT", 10, -10)
    DF.GUI:StyleCheckButton(cb)
    cb:SetChecked(enabled)
    cb:SetScript("OnClick", function(self)




        P.PIH_SetEnabled(not P.PIH_IsEnabled())
        self:SetChecked(P.PIH_IsEnabled())
        Refresh()
    end)

    local cbLabel = banner:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    cbLabel:SetPoint("LEFT", cb, "RIGHT", 8, 0)
    cbLabel:SetText(L["Enable Power Infusion Helper"])
    cbLabel:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)



    banner:EnableMouse(true)
    banner:SetScript("OnEnter", function(self)
        GUI:ShowTooltip(self, {
            title = L["Power Infusion Helper"],
            lines = { L["Shows who is worth infusing, and goes dark while your Power Infusion is on cooldown."] },
        })
    end)
    banner:SetScript("OnLeave", function() GUI:HideTooltip() end)

    banner.checkbox = cb
    yPos = yPos - (banner:GetHeight() + GUI.Space.section)

    return yPos, enabled
end




















PIH_K.INDENT  = 20


PIH_K.NOTE_LINE  = 13
PIH_K.CB_TEXT  = 24




local function pihMakeTools(parent, opts)
    opts = opts or {}
    local t = {}
    t.Refresh = opts.Refresh or function() end
    t.indent  = opts.indent or PIH_K.INDENT
    t.groupW  = (parent:GetWidth() or 320) - (t.indent + 18)
    t.parent  = parent





    function t.group(header, buildFn, startY, gopts)
        if header and P.ADCardSection then
            local section, body = P.ADCardSection(parent, header, t.groupW, gopts and gopts.kind,
                (gopts and gopts.collapseKey) or ("pihelper:" .. header))
            section:SetPoint("TOPLEFT", t.indent, startY)
            section:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
            local y = startY - section.layoutHeight
            if not section.expanded then return y end
            buildFn(body, t)
            local h = body:LayoutChildren()
            body:SetPoint("TOPLEFT", t.indent, y)
            body:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
            return y - h
        end
        local group = GUI:CreateSettingsGroup(parent, t.groupW, gopts)
        group.padding = 10
        if header then
            group:AddWidget(GUI:CreateHeader(parent, header), GUI.RowHeight.sectionHeader)
        end
        buildFn(group, t)
        local h = group:LayoutChildren()
        group:SetPoint("TOPLEFT", t.indent, startY)
        group:SetPoint("RIGHT", parent, "RIGHT", -8, 0)



        return startY - (h + GUI.Space.section)
    end




























    t.noteW = t.groupW - 24















    function t.linesAt(text, w)
        local cpl = math.max(20, math.floor(w / 6))



        local plain = tostring(text):gsub("||r", "")
        return math.max(1, math.ceil(#plain / cpl))
    end
    function t.lines(text) return t.linesAt(text, t.noteW) end








    function t.note(g, text, tone)
        if not text or text == "" then return end




        local w = GUI:CreateNote(parent, text, { tone = tone })
        w.fullRow = true
        g:AddWidget(w, t.lines(text) * PIH_K.NOTE_LINE + (GUI.RowHeight.labelPad or 19))
        return w
    end














    function t.check(g, label, get, set, wrapW)
        local w = GUI:CreateCheckbox(parent, label, nil, nil, nil, get, set)
        w.label:SetPoint("RIGHT", w, "RIGHT", 0, 0)
        w.label:SetJustifyH("LEFT")
        w.label:SetWordWrap(true)
        local lines = t.linesAt(label, (wrapW or t.noteW) - PIH_K.CB_TEXT)
        if lines > 1 then
            w:SetHeight(24 + (lines - 1) * PIH_K.NOTE_LINE)
            w.preferredHeight = (GUI.RowHeight.checkbox or 35)
                + (lines - 1) * PIH_K.NOTE_LINE
        end
        g:AddWidget(w)
        return w
    end

















    function t.settingLabel(g, text)
        local w = GUI:CreateLabel(parent, text, nil, C_TEXT)
        w.fullRow = true
        g:AddWidget(w, t.lines(text) * PIH_K.NOTE_LINE + (GUI.RowHeight.labelPad or 19))
        return w
    end

    function t.subCheck(g, label, get, set)
        local w = t.check(g, label, get, set, (t.noteW or 0) - PIH_K.INDENT)
        w.indent = true
        return w
    end






























    return t
end










local function pihAddGateAndNotes(g, t)




























    local gateCb = t.check(g, L["Show when Power Infusion is on Cooldown"],
        function() return P.PIH_Settings().gateEnabled == false end,
        function(v) P.PIH_SetGateEnabled(not v) end)










    if gateCb then
        gateCb.tooltip = { lines = {
            L["Off: the helper's effects only appear while your Power Infusion is off cooldown."],
            L["On: they appear even while it is on cooldown."],
        } }
    end







    local combatCb = t.check(g, L["In Combat Only"],
        function() return P.PIH_Settings().combatOnly == true end,
        function(v) P.PIH_SetCombatOnly(v) end)
    if combatCb then
        combatCb.tooltip = { lines = {
            L["Off: the helper works wherever you are."],
            L["On: nothing shows until you are in combat. Independent of the cooldown setting above -- both have to pass."],
        } }
    end














end














local function pihAddRoles(g, t)
    local function roleCheck(label, token)
        t.check(g, label,
            function() return (P.PIH_Settings().roles or {})[token] ~= true end,
            function(v) P.PIH_SetRole(token, not v) end)
    end
    roleCheck(L["DPS"],     "DAMAGER")
    roleCheck(L["Tanks"],   "TANK")
    roleCheck(L["Healers"], "HEALER")
    t.note(g,
        L["Groups without assigned roles show everyone."])
end













local function pihOpenFilter(kind, key)
    if not (key and GUI.OpenFilterInDesigner and GUI.Pages and GUI.Pages["auras_filterdesigner"]) then
        return
    end
    GUI:OpenFilterInDesigner(kind, key)
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function() GUI:OpenFilterInDesigner(kind, key) end)
    end
end

local function pihAddClasses(g, t)
    local parent = t.parent
    t.settingLabel(g, L["Classes"])







    local wrapW
    if t.classColumns and t.classColumns > 1 then


        wrapW = ((t.groupW - 20) - (GUI.SettingsBox and GUI.SettingsBox.innerGap or 10)
            * (t.classColumns - 1)) / t.classColumns
    end
    for _, token in ipairs(P.PIH_ClassList()) do
        local classFile = token


        local name = (DF.FilterRegistry and DF.FilterRegistry.ClassDisplayName
            and DF.FilterRegistry.ClassDisplayName(classFile)) or classFile
        local w = t.check(g, name,
            function() return P.PIH_ClassOn(classFile) end,









            function(v) P.PIH_SetClassOn(classFile, v); t.Refresh() end,
            wrapW)







        local R2 = DF.FilterRegistry
        if w and w.label and R2 and R2.ApplyClassNameColor then
            R2.ApplyClassNameColor(w.label, classFile)
        end
    end
    t.note(g, L["Untick a class to stop watching its cooldowns."])








    local cdID = P.PIH_CooldownFilterID and P.PIH_CooldownFilterID()
    local cdBtn = GUI:CreateButton(parent, L["Edit Cooldowns"], 140, 22, function()
        pihOpenFilter("custom", cdID)
    end)
    if not (cdID and GUI.Pages and GUI.Pages["auras_filterdesigner"]) then




        if cdBtn.SetDisabled then cdBtn:SetDisabled(true)
        else cdBtn:Disable(); cdBtn.Text:SetTextColor(0.4, 0.4, 0.4) end
    end

    cdBtn.fullRow = true
    g:AddWidget(cdBtn, 28)


end


local function pihAddSound(g, t)
    local parent, Refresh = t.parent, t.Refresh










    local soundCb = t.check(g, L["Enable"],
        function() return P.PIH_Settings().soundOn == true end,
        function(v) P.PIH_SetSoundOn(v); Refresh() end)
    if soundCb then
        soundCb.tooltip = {
            title = L["Sound Alert"],
            lines = { L["Plays your chosen sound when a group member's cooldown makes them worth infusing."] },
        }
    end
    if P.PIH_Settings().soundOn then
        g:AddWidget(GUI:CreateSoundDropdown(parent, L["Sound"],
            P.PIH_Settings(), "soundLSMKey",
            function() P.PIH_ApplySound() end), GUI.RowHeight.dropdown)



        t.note(g,
            L["Only plays while the helper is showing."])
    end
end
































    local function pihCountLabel(text, a, b)
        if b and b ~= a then return text .. "   " .. a .. "/" .. b end
        return text .. "   " .. (b or a)
    end

    local function pihSourceRow(g, t, label, on, total, get, set, link)
        local w
        if set then
            w = t.subCheck(g, pihCountLabel(label, on, total), get, set)
        else
            w = t.settingLabel(g, pihCountLabel(label, on, total))
        end



        if w and link and GUI.CreateGlyphButton then
            local glyph = GUI:CreateGlyphButton(w, {
















                width = 26, height = 22, iconSize = 14,









                texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\edit.png",
                color   = C_TEXT_DIM,
                tooltip = { title = L["Edit this list"], lines = { L["Open it in the Filter Designer."] } },
                onClick = link,
            })
            glyph:SetPoint("RIGHT", w, "RIGHT", -2, 0)





            local base = w:GetFrameLevel() or 0
            local hit = w.dfTooltipHit
            if hit then base = max(base, hit:GetFrameLevel() or 0) end
            glyph:SetFrameLevel(base + 1)







            if hit and w.label then
                hit:ClearAllPoints()
                hit:SetPoint("TOPLEFT", w.label, "TOPLEFT", 0, 2)
                hit:SetPoint("BOTTOMRIGHT", w.label, "BOTTOMRIGHT", -30, -2)
            end
        end
        return w
    end

    local function pihAddTriggerSources(g, t)
        local st = P.PIH_Settings()








        local trink, potion = PIH_K.SEED.amplifiers.trinkets, PIH_K.SEED.amplifiers.potions
        local trinkOn, trinkAll = P.PIH_PresetCounts(trink)
        pihSourceRow(g, t, L["Trinkets"], trinkOn, trinkAll,
            function() return st.trinkets == true end,
            function(v) P.PIH_SetAmplifier("trinkets", v) end,
            function() pihOpenFilter("preset", trink) end)
        local potOn, potAll = P.PIH_PresetCounts(potion)
        pihSourceRow(g, t, L["Potions"], potOn, potAll,
            function() return st.potions == true end,
            function(v) P.PIH_SetAmplifier("potions", v) end,
            function() pihOpenFilter("preset", potion) end)







        local racOn, racAll = P.PIH_RacialCounts()
        local racID = P.PIH_RacialFilterID and P.PIH_RacialFilterID()
        pihSourceRow(g, t, L["Racials"], racOn, racAll,
            function() return st.racials == true end,
            function(v) P.PIH_SetAmplifier("racials", v) end,
            racID and function() pihOpenFilter("custom", racID) end or nil)
    end















    local function pihAddPlayers(g, t)







        local onCb = t.check(g, L["Only watch these players"],
            function() return P.PIH_PlayersOn() end,
            function(v) P.PIH_SetPlayersOn(v); t.Refresh() end)



        if onCb then
            onCb.tooltip = { lines = {
                L["Off: the helper watches everyone. Your list is kept for next time."],
                L["On: only the players listed below. An empty list still means everyone."],
            } }
        end
        t.note(g, L["Add players here to watch only them."])
        if not GUI.CreateCompactRosterWidget then return end
        local w = GUI:CreateCompactRosterWidget(t.parent, {
            width = (t.noteW or 230),
            rows = 6,
            getPlayers = function() return P.PIH_Players() end,
            setPlayers = function(list) P.PIH_SetPlayers(list) end,


            onChange = function() t.Refresh() end,
        })
        w.fullRow = true

        g:AddWidget(w, (w:GetHeight() or 160) + 6)
    end











local pihAddPick = nil
















local function pihExampleSpellIDs(n)
    local ids = pihSeedIDs()
    table.sort(ids)
    local out = {}
    for _, sid in ipairs(ids) do
        if C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(sid) then
            out[#out + 1] = sid
            if #out >= n then break end
        end
    end
    return out
end











local function PaintIconRowOnThumb(pv, ids, n)
    local mock = pv.mockFrame
    if not mock then return end
    local size = (TYPE_DEFAULTS and TYPE_DEFAULTS.icon and TYPE_DEFAULTS.icon.size) or 24
    local SPACING = 2
    for i = 1, (n or 3) do
        local x = -((i - 1) * (size + SPACING))
        local ring = mock:CreateTexture(nil, "OVERLAY", nil, 1)
        ring:SetColorTexture(0, 0, 0, 0.85)
        ring:SetSize(size + 2, size + 2)
        ring:SetPoint("TOPRIGHT", mock, "TOPRIGHT", x, 0)
        local ico = mock:CreateTexture(nil, "OVERLAY", nil, 2)
        ico:SetSize(size, size)
        ico:SetPoint("CENTER", ring, "CENTER", 0, 0)
        local sid = ids and ids[i]
        local tex = sid and C_Spell and C_Spell.GetSpellTexture
            and C_Spell.GetSpellTexture(sid) or nil
        ico:SetTexture(tex or DEFAULT_TILE_ICON)
        ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end



end

local function pihBuildAddTiles(parent, yPos, Refresh)
    local tc = GetThemeColor()
    local CW = (parent:GetWidth() or 320) - 16
    local TILE_COLS, TILE_GAP = 3, 7
    local TILE_W = math.floor((CW - TILE_GAP * (TILE_COLS - 1)) / TILE_COLS)










    if pihAddPick then
        local head = CreateFrame("Frame", nil, parent)
        head:SetHeight(22)
        head:SetPoint("TOPLEFT", 8, yPos)
        head:SetPoint("RIGHT", parent, "RIGHT", -8, 0)

        local headText = head:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        headText:SetPoint("LEFT", 0, 0)
        headText:SetText(L["Which icon?"])
        headText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

        local close = GUI:CreateCloseButton(head, { size = 18, iconSize = 11 })
        close:SetPoint("RIGHT", 0, 0)
        close:SetScript("OnClick", function()
            pihAddPick = nil
            if Refresh then Refresh() end
        end)
        yPos = yPos - 26
    else
        local head = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(head, 9, "")
        head:SetPoint("TOPLEFT", 8, yPos)
        head:SetText(L["ADD AN INDICATOR"])
        head:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        yPos = yPos - 18
    end




    local function grid(items, y)
        local rowTop, rowH = y, 0
        for i, it in ipairs(items) do
            local col = (i - 1) % TILE_COLS
            local tile = CreateFrameTile(parent, {
                width   = TILE_W,
                label   = it.label,
                accent  = it.accent or tc,


                tooltip = { title = it.label, lines = { it.desc, it.taken } },
                Paint   = it.Paint,
                onClick = it.onClick,
            })



            if it.taken then tile:SetTileState("disabled") end
            tile:SetPoint("TOPLEFT", 8 + col * (TILE_W + TILE_GAP), rowTop)
            rowH = math.max(rowH, tile.layoutHeight or 72)
            if col == TILE_COLS - 1 or i == #items then
                rowTop = rowTop - (rowH + TILE_GAP)
                rowH = 0
            end
        end
        return rowTop - 4
    end



    local held = {}
    for _, s in ipairs(P.PIH_SurfacesOf("burst")) do held[s] = true end
    local hasGroup = (P.PIH_IconGroup and P.PIH_IconGroup()) and true or false



    if pihAddPick == "icon" then
        local function add(showsAura)
            local ok, why = P.PIH_AddSurface("burst", "icon", showsAura)
            if not ok and DF:DebugActive("AURADESIGNER") then DF:DebugWarn("AURADESIGNER",
                "PIH: could not add the icon -- %s", tostring(why)) end
            pihAddPick = nil
            if Refresh then Refresh() end
        end
        local accent = BADGE_COLORS.icon or tc



        local egIDs = pihExampleSpellIDs(3)





        local pinnedHeld, dynamicHeld = P.PIH_IconArtHeld("burst")
        local alreadyAdded = L["Already added. Remove it from the list below to change it."]
        yPos = grid({
            { label = L["Power Infusion"], accent = accent,
              taken = pinnedHeld and alreadyAdded or nil,
              desc  = L["The same picture on everyone worth infusing."],
              Paint = function(pv) PaintEffectOnThumb(pv, "icon", PIH_K.PI_SPELL_ID) end,
              onClick = function() add(false) end },




            { label = L["Their cooldown"], accent = accent,
              taken = dynamicHeld and alreadyAdded or nil,
              desc  = L["The buff they actually used — one of them, if several are up at once."],
              Paint = function(pv) PaintEffectOnThumb(pv, "icon", egIDs[1]) end,
              onClick = function() add(true) end },



            { label = L["Cooldown Icons"], accent = accent,
              taken = hasGroup and L["Already added. Remove it from the list below to change it."] or nil,
              desc  = L["One icon per cooldown they have up, each showing its own."],
              Paint = function(pv) PaintIconRowOnThumb(pv, egIDs, 3) end,
              onClick = function()
                  local ok, why = P.PIH_AddIconGroup()
                  if not ok and DF:DebugActive("AURADESIGNER") then DF:DebugWarn("AURADESIGNER",
                      "PIH: could not add the cooldown icons -- %s", tostring(why)) end
                  pihAddPick = nil
                  if Refresh then Refresh() end
              end },
        }, yPos)


        return yPos
    end





    local items = {}
    for _, eff in ipairs(P.AddFlowEffects and P.AddFlowEffects() or {}) do
        local isIcon = eff.type == "icon"




        local exhausted
        if isIcon then
            local pinnedHeld, dynamicHeld = P.PIH_IconArtHeld("burst")
            exhausted = pinnedHeld and dynamicHeld and hasGroup
        else
            exhausted = held[eff.type]
        end
        if eff.type ~= "sound" and not exhausted then
            local capturedType = eff.type
            items[#items + 1] = {
                label  = eff.label,
                accent = BADGE_COLORS[eff.type] or tc,

                desc   = isIcon and L["Power Infusion, their cooldown, or one per cooldown they have up."] or eff.desc,
                Paint  = function(pv)
                    PaintEffectOnThumb(pv, capturedType, isIcon and PIH_K.PI_SPELL_ID or nil)
                end,
                onClick = function()
                    if isIcon then
                        pihAddPick = "icon"
                        if Refresh then Refresh() end
                        return
                    end
                    local ok, why = P.PIH_AddSurface("burst", capturedType)
                    if not ok and DF:DebugActive("AURADESIGNER") then DF:DebugWarn("AURADESIGNER",
                        "PIH: could not add %s -- %s", tostring(capturedType), tostring(why)) end
                    if Refresh then Refresh() end
                end,
            }
        end
    end

    if #items == 0 then


        local none = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        none:SetPoint("TOPLEFT", 8, yPos)
        none:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
        none:SetJustifyH("LEFT")
        none:SetText(L["Every indicator is already in use. Remove one below to add it again."])
        none:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.8)
        return yPos - (max(none:GetStringHeight(), 12) + 10)
    end

    return grid(items, yPos)
end








local function pihBuildSoundBox(parent, yPos, Refresh)
    local t = pihMakeTools(parent, { Refresh = Refresh, indent = 8 })
    return t.group(L["Sound Alert"], pihAddSound, yPos, { collapseKey = "pihelper:sound", kind = "notifications" })
end




S.BuildPIHelperAddArea = function(parent, yPos, Refresh)
    yPos = pihBuildAddTiles(parent, yPos, Refresh)
    return pihBuildSoundBox(parent, yPos, Refresh)
end









S.BuildPIHelperBody = function(parent, opts)
    opts = opts or {}
    local yPos = opts.startY or 0
    local t = pihMakeTools(parent, opts)

    do













        yPos = t.group(L["Roles"], function(g)
            pihAddRoles(g, t)
            pihAddGateAndNotes(g, t)
        end, yPos, { collapseKey = "pihelper:roles", kind = "filters" })


























        local cdOn, cdTotal = P.PIH_CooldownCounts()
        local cdHead = L["Classes and Cooldowns"] .. "   "
            .. ((cdOn == cdTotal) and tostring(cdTotal) or (cdOn .. "/" .. cdTotal))
        yPos = t.group(cdHead, function(g)
            pihAddClasses(g, t)
        end, yPos, { collapsible = true, collapseKey = "pihelper:onlywatch", kind = "filters" })

        yPos = t.group(L["Additional Filters"], function(g)
            pihAddTriggerSources(g, t)
        end, yPos, { collapseKey = "pihelper:sources", kind = "filters" })















        local pn = P.PIH_PlayersOn() and #P.PIH_Players() or 0
        local pHead = L["Players"] .. (pn > 0 and ("   " .. pn) or "")
        yPos = t.group(pHead, function(g)
            pihAddPlayers(g, t)
        end, yPos, { collapsible = true, collapseKey = "pihelper:players", kind = "autopopulate" })
    end

    return yPos
end




































S.AddContext = function()
    local shared = IsOtherTab() or IsDebuffTab()
    local edit = P.EditTarget()
    return tostring(edit.mode or ("@" .. tostring(edit.name))) .. "|" .. tostring(S.activeBuffTab)
        .. "|" .. (shared and "-" or tostring(ResolveSpec()))
end


S.AddEnabled = function()
    return P.EditTargetEnabled()
end









S.AddBlockReason = function(kind)
    if kind == "debuff" then return nil end
    if IsOtherTab() or IsDebuffTab() or IsPIHelperTab() then return nil end
    if ResolveSpec() then return nil end
    return L["No trackable spells found for this spec.\n\nYou can select a different spec using the dropdown above."]
end




S.AddGate = function(kind)
    if not S.AddEnabled() then return false end
    local blocked = S.AddBlockReason(kind)
    if blocked then
        DF:Say(blocked)
        return false
    end
    return true
end



S.AddFlowTab = function(kind)
    return (kind == "indicator") and "effects" or "layout"
end








S.AddSourceDefs = function()
    return {
        { source = "spell",  label = L["Add from a Spell"],
          desc = L["Any look, driven by one spell"],
          colors = { { 0.45, 0.45, 0.95 } }, ghost = false },
        { source = "filter", label = L["Add from a Filter"],
          desc = L["The same frame changes, driven by a whole filter"],
          colors = { { 0.30, 0.61, 0.36 }, { 0.30, 0.61, 0.36 }, { 0.30, 0.61, 0.36 } },
          ghost = true },
    }
end



S.SyncAddFlow = function(tabKey)


    S.addFlowStale = nil
    local flow = S.addFlow
    if not flow then return end
    if tabKey ~= S.AddFlowTab(flow.kind)
        or flow.ctx ~= S.AddContext()
        or not S.AddEnabled() then
        S.addFlow = nil
    end
end






S.EndAddFlow = function(rebuild, kind)
    local flow = S.addFlow
    S.addFlow = nil
    if flow and S.tabScrollFrame and flow.listScroll then
        S.tabScrollFrame:SetVerticalScroll(flow.listScroll)
    end
    kind = (flow and flow.kind) or kind
    if rebuild and kind and S.SwitchTab then S.SwitchTab(S.AddFlowTab(kind)) end
end



S.StartAddFlow = function(kind, source)

    if kind ~= "indicator" then return false end
    if not S.AddEnabled() then return false end
    if IsPIHelperTab() then return false end
    if not S.AddGate(kind) then return false end
    S.addFlow = {
        kind = kind, source = source, ctx = S.AddContext(),
        listScroll = S.tabScrollFrame and S.tabScrollFrame:GetVerticalScroll() or nil,
    }
    S.SwitchTab(S.AddFlowTab(kind))

    if S.tabScrollFrame then S.tabScrollFrame:SetVerticalScroll(0) end
    return true
end








S.WatchAddPage = function()
    local rp = S.rightPanel
    if rp and not rp.dfAddFlowHooked then
        rp.dfAddFlowHooked = true
        rp:HookScript("OnHide", function()
            if S.addFlow then
                S.addFlow = nil
                S.addFlowStale = true
            end
        end)
        rp:HookScript("OnShow", function()
            if not S.addFlowStale then return end
            S.addFlowStale = nil
            if S.rightPanel == rp and S.SwitchTab then
                S.SwitchTab(S.activeTab or "effects")
            end
        end)
    end
    local cf = S.tabContentFrame
    if cf and not cf.dfAddFlowSizeHooked then
        cf.dfAddFlowSizeHooked = true





        cf:HookScript("OnSizeChanged", function(self, w)
            local flow = S.addFlow
            if not (flow and flow.parentWidth and w) or math.abs(w - flow.parentWidth) < 1 then return end
            if flow.relayoutPending or not (C_Timer and C_Timer.After) then return end
            flow.relayoutPending = true
            C_Timer.After(0.15, function()
                flow.relayoutPending = nil
                if S.addFlow ~= flow or S.tabContentFrame ~= self then return end
                if math.abs((self:GetWidth() or 0) - flow.parentWidth) < 1 then return end
                S.SwitchTab(S.AddFlowTab(flow.kind))
            end)
        end)
    end
end










S.BuildAddTiles = function(parent, yPos, kind)


    local headText = (kind == "indicator") and L["ADD AN INDICATOR"]
        or ((kind == "debuff") and L["ADD A DEBUFF GROUP"] or L["ADD A LAYOUT GROUP"])
    local head = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    if GUI.SetSettingsFont then GUI:SetSettingsFont(head, 9, "") end
    head:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, yPos)
    head:SetText(headText)
    head:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    yPos = yPos - 18
    local blocked = S.AddBlockReason(kind)
    local enabled = S.AddEnabled() and not blocked
    local colW = floor((parent:GetWidth() or 0) - 16)
    if colW < 200 then colW = GUI.PopoutContentWidth or 260 end
    local host = CreateFrame("Frame", nil, parent)
    host:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, yPos)
    host:SetWidth(colW)
    host:SetHeight(1)
    local h
    if kind == "indicator" then
        local m = P.GroupTileMetrics or { picH = 40, gap = 6 }
        local tileW = floor((colW - m.gap) / 2)
        local rowH = 0
        for i, def in ipairs(S.AddSourceDefs()) do
            local colors, ghost, source = def.colors, def.ghost, def.source
            local tile = CreateFrameTile(host, {
                width = tileW, picHeight = m.picH,
                label = def.label,
                tooltip = { title = def.label, lines = { def.desc } },
                Paint = function(pv)
                    if P.PaintGroupIconRow then P.PaintGroupIconRow(pv, colors, ghost) end
                end,


                onClick = function() S.StartAddFlow(kind, source) end,
            })
            tile:SetPoint("TOPLEFT", (i - 1) * (tileW + m.gap), 0)
            if not enabled then tile:SetTileState("disabled") end
            rowH = max(rowH, tile.layoutHeight or 68)
        end
        h = rowH
        host:SetHeight(h)
    else


        local Build = (kind == "debuff") and S.BuildAddDebuffGroupPane or S.BuildAddLayoutGroupPane
        h = Build and Build(host, {
            width = colW, onPage = true, blocked = not enabled,
            gate = function() return S.AddGate(kind) end,
        }) or 0
    end
    S.WatchAddPage()
    yPos = yPos - ((h or 0) + 10)

    if blocked then
        local note = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        note:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, yPos)
        note:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
        note:SetJustifyH("LEFT")
        note:SetWordWrap(true)
        note:SetText(blocked)
        note:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        yPos = yPos - (math.ceil(note:GetStringHeight() or 28) + 12)
    end
    return yPos
end









S.BuildAddFlow = function(parent, kind)
    local flow = S.addFlow
    if not (flow and parent and flow.kind == kind) then return false end
    S.WatchAddPage()
    local accent = GetThemeColor()
    local y = -10





    local backLabel = L["Back to Effects"]
    local back = CreateFrame("Button", nil, parent, "BackdropTemplate")
    back:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, y)
    GUI:StyleButton(back, {
        width = 170, height = 24, ghost = true, align = "left",
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_left.png", size = 14 },
        text = backLabel,
    })
    back:SetScript("OnClick", function() S.EndAddFlow(true, kind) end)
    y = y - 30




    local heading
    for _, def in ipairs(S.AddSourceDefs()) do
        if def.source == flow.source then heading = def.label end
    end
    local title = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    title:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, y)
    title:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    title:SetText(heading or "")
    title:SetTextColor(accent.r, accent.g, accent.b)
    y = y - 24





    local inset = 2
    local W = floor((parent:GetWidth() or 0) - inset * 2)
    if W < 200 then W = GUI.PopoutContentWidth or 260 end


    flow.hostTop = y
    local host = flow.host
    local restore
    if host and (host:GetParent() ~= parent or flow.width ~= W) then
        restore = flow.api and flow.api.Snapshot and flow.api.Snapshot() or nil
        host:Hide()
        host = nil
    end
    if host then
        host:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, y)
        host:Show()
        if flow.api and flow.api.Sync then flow.api.Sync() end
    else
        host = CreateFrame("Frame", nil, parent)
        host:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, y)
        host:SetWidth(W)
        local paneOpts = {
            width = W,
            source = flow.source, fitWidth = true, restore = restore,



            inline = true,
            SetHeight = function(h)
                if S.addFlow ~= flow then return end
                local p = host:GetParent()
                if not p then return end
                p:SetHeight(max(-(flow.hostTop or 0) + h + 20, 200))
                local sf = S.tabScrollFrame
                if sf and sf.GetVerticalScrollRange then
                    sf:SetVerticalScroll(min(sf:GetVerticalScroll(), sf:GetVerticalScrollRange()))
                end
            end,

            Close = function()
                if S.addFlow == flow then S.EndAddFlow(false) end
            end,
        }
        flow.api = nil
        flow.host = host
        flow.api = S.BuildAddIndicatorPane(host, paneOpts)
        flow.width = W
    end
    flow.parentWidth = parent:GetWidth() or 0
    y = y - (host:GetHeight() or 0)

    parent:SetHeight(max(-y + 20, 200))
    return true
end



S.BuildEffectsHeadArea = function(parent, yPos)






    local hostW = parent:GetWidth() or 0
    local COL_W = (hostW > 40) and (hostW - 16) or nil


















    if IsPIHelperTab() and S.BuildPIHelperAddArea then
        yPos = S.BuildPIHelperAddArea(parent, yPos, function() S.SwitchTab("effects") end)
        yPos = yPos - 4
    else
        yPos = S.BuildAddTiles(parent, yPos, "indicator")
    end











    local activeHeader = parent:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(activeHeader, 9, "")
    activeHeader:SetPoint("TOPLEFT", 8, yPos)
    activeHeader:SetText(L["ACTIVE INDICATORS"])
    activeHeader:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    yPos = yPos - 16


    local chipsFrame = CreateFrame("Frame", nil, parent)
    chipsFrame:SetPoint("TOPLEFT", 8, yPos)
    chipsFrame:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
    local Relayout = S.BuildFilterChips(chipsFrame, COL_W)
    chipsFrame:SetScript("OnSizeChanged", function(_, w) Relayout(w) end)
    yPos = yPos - (chipsFrame:GetHeight() + 10)










    local obHint
    if IsOtherTab() and not IsPIHelperTab() then
        obHint = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        obHint:SetPoint("TOPLEFT", chipsFrame, "BOTTOMLEFT", 0, -10)
        obHint:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
        obHint:SetJustifyH("LEFT")
        obHint:SetWordWrap(true)
        obHint:SetText(L["These indicators trigger no matter who casts the buff."])
        obHint:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.8)
        yPos = yPos - (max(obHint:GetStringHeight(), 12) + 10)
    end

    return yPos, false
end

S.BuildEffectsTab = function()
    if not S.tabContentFrame then return end
    local parent = S.tabContentFrame



    if S.BuildAddFlow and S.BuildAddFlow(parent, "indicator") then return end
    local yPos, pickerOpen = S.BuildEffectsHeadArea(parent, -10)

    if pickerOpen then return end









    local effects = CollectAllEffects({ includePIH = IsPIHelperTab() })

    local filtered = {}
    for _, effect in ipairs(effects) do
        if S.activeFilter == "all" or effect.typeKey == S.activeFilter then
            tinsert(filtered, effect)
        end
    end












    local pihGroup = nil
    if IsPIHelperTab() and P.PIH_IconGroup and S.CreateLayoutGroupCard then
        local af = S.activeFilter or "all"
        if af == "all" or af == "icon" then pihGroup = P.PIH_IconGroup() end
    end

    if #filtered == 0 and not pihGroup then
        local empty = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        empty:SetPoint("TOP", parent, "TOP", 0, yPos - 30)
        empty:SetWidth(220)
        local spec = ResolveSpec()
        local specAuras = spec and Adapter:GetTrackableAuras(spec)


        if not IsOtherTab() and (not spec or not specAuras or #specAuras == 0) then
            empty:SetText(L["No trackable spells found for this spec.\n\nYou can select a different spec using the dropdown above."])
        elseif S.activeFilter == "all" then


            empty:SetText(IsPIHelperTab()
                and L["No effects configured yet.\nPick a style above to get started."]
                or  L["No effects configured yet.\nAdd one from a spell or a filter above."])
        else
            empty:SetText(format(L["No %s effects configured."], (S.PLACED_TYPE_LABELS[S.activeFilter] or S.FRAME_LEVEL_LABELS[S.activeFilter] or S.activeFilter)))
        end
        empty:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.7)
        empty:SetJustifyH("CENTER")
    else
        for _, effect in ipairs(filtered) do
            yPos = S.CreateEffectCard(parent, yPos, effect)
        end
    end

    if pihGroup then





        local stack = P.CreateCardStack and P.CreateCardStack(parent, yPos)
        yPos = S.CreateLayoutGroupCard(parent, yPos, pihGroup, stack,
            { refreshTab = "effects", asEffect = true,
              filtersSection = P.PIH_GroupSourceSection(pihGroup),
              Summary = P.PIH_IconGroupSummary })
    end

    parent:SetHeight(max(-yPos + 20, 200))
end



S.BuildGlobalTab = function()
    if not S.tabContentFrame then return end








    if P.IsPIHelperTab and P.IsPIHelperTab() and S.BuildPIHelperCard then
        local parent = S.tabContentFrame
        local Refresh = function() if S.SwitchTab then S.SwitchTab("global") end end
        local yPos, open = S.BuildPIHelperCard(parent, { startY = -10, Refresh = Refresh })
        if open and S.BuildPIHelperBody then
            S.BuildPIHelperBody(parent, { startY = yPos, Refresh = Refresh })
        end
        return
    end
    BuildGlobalView(S.tabContentFrame)
end









local function CreateGroupStyleProxy(group)
    local s = group.style
    if type(s) ~= "table" then s = {}; group.style = s end





    local defaults = {


        shape = "icon", color = { r = 1, g = 1, b = 1, a = 1 },
        hideSwipe = false, showDuration = true, showStacks = true,
        durationFormat = "NUMBER",
        durationFont = "DF Roboto SemiBold", durationScale = 1.0, durationOutline = "SHADOW;OUTLINE",
        durationAnchor = "CENTER", durationX = 0, durationY = 0,
        durationColorByTime = false, durationColor = { r = 1, g = 1, b = 1, a = 1 },
        durationHideAboveEnabled = false, durationHideAboveThreshold = 10,
        durationHideOnPermanent = true,
        stackFont = "DF Roboto SemiBold", stackScale = 1.0, stackOutline = "SHADOW;OUTLINE",
        stackAnchor = "BOTTOMRIGHT", stackX = 2, stackY = -1,
        stackColor = { r = 1, g = 1, b = 1, a = 1 },
        ShowBorder = false,


        BorderColorByDispel = false, BorderDispelRingInset = 0,


        durationBarEnabled = false, durationBarPosition = "BOTTOM",
        durationBarHeight = 4, durationBarGap = 1, durationBarColorMode = "STATIC",
        durationBarTexture = "Interface\\AddOns\\DandersFrames\\Media\\DF_Minimalist",
        durationBarColor = { r = 0.2, g = 0.9, b = 0.3, a = 1 },
        durationBarBGColor = { r = 0, g = 0, b = 0, a = 0.8 },
        durationBarReverseFill = false,
    }
    for k, v in pairs(TYPE_DEFAULTS.icon) do
        if k:find("^Border") and defaults[k] == nil then defaults[k] = v end
    end













    local styleAdapter = {
        GetDefault = function(k) return defaults[k] end,
        GetStored  = function(k) return rawget(s, k) end,



        ClearKey   = function(k)
            s[k] = nil
            RefreshPlacedIndicators()
            RefreshLiveFramesThrottled()
        end,
    }
    local proxy = setmetatable({ _skipOverrideIndicators = true, __dfDefaults = defaults,
                                 __dfDefaultsAdapter = styleAdapter }, {
        __index = function(_, k)
            local val = s[k]
            if val ~= nil then return val end
            local fallback = defaults[k]
            if type(fallback) == "table" then
                local copy = {}
                for fk, fv in pairs(fallback) do copy[fk] = fv end
                s[k] = copy
                return copy
            end
            return fallback
        end,
        __newindex = function(_, k, v)
            s[k] = v
            RefreshPlacedIndicators()
            RefreshLiveFramesThrottled()
        end,
    })
    return proxy
end
P.CreateGroupStyleProxy = CreateGroupStyleProxy
























local function AddGroupAppearanceSection(body, group, bodyWidth, by, cardKey, isDebuffGroup)
    local proxy = CreateGroupStyleProxy(group)






    local function refresh()
        RefreshPlacedIndicators()
        RefreshLiveFramesThrottled()
    end
















    local sections = {}
    local sectionsStartBy = by

    local function ReflowSections()
        local y = sectionsStartBy
        for _, entry in ipairs(sections) do
            local g = entry.widget
            g:ClearAllPoints()
            g:SetPoint("TOPLEFT", body, "TOPLEFT", 5, y)

            y = y - ((g.isCard and g.layoutHeight) or g.calculatedHeight or entry.height)
        end
        if body.dfAD_ReflowCard then body.dfAD_ReflowCard(y) end
    end



    body.dfAD_ReflowWidgets = ReflowSections







    local GROUP_SECTION_KIND = {
        appearance = "appearance", border = "border", duration = "text",
        stacks = "text", durationbar = "timer",
    }
    local function AddSection(header, sectionKey, buildFn)
        local section, g = P.ADCardSection(body, header, bodyWidth - 10, GROUP_SECTION_KIND[sectionKey],
            "adGroupStyle:" .. tostring(cardKey) .. ":" .. sectionKey)
        section:SetPoint("TOPLEFT", body, "TOPLEFT", 5, by)
        tinsert(sections, { widget = section, height = section.layoutHeight })
        by = by - section.layoutHeight
        if not section.expanded then return end
        buildFn(g)
        local h = P.ADCardFinish(g)
        g:SetPoint("TOPLEFT", body, "TOPLEFT", 5, by)
        tinsert(sections, { widget = g, height = h })
        by = by - h
    end




    AddSection(L["Appearance"], "appearance", function(g)










        g:AddWidget(GUI:CreateDropdown(body, L["Shape"], {
            icon   = L["Spell Icon"],
            square = L["Solid Square"],
            _order = { "icon", "square" },
        }, proxy, "shape", refresh), 54)


        local sqColor = GUI:CreateColorPicker(body, L["Square Color"], proxy, "color", true, refresh, refresh, true)
        g:AddWidget(sqColor, 32)







        if sqColor and (proxy.shape or "icon") ~= "square" then
            if sqColor.SetEnabled then sqColor:SetEnabled(false)
            else
                sqColor:SetAlpha(0.4)
                if sqColor.EnableMouse then sqColor:EnableMouse(false) end
            end
        end
        g:AddWidget(GUI:CreateCheckbox(body, L["Hide Cooldown Swipe"], proxy, "hideSwipe", refresh), 28)
    end)







    AddSection(L["Border"], "border", function(g)
        GUI:CreateBorderControls(g, proxy, "", {
            parent  = body,
            include = {
                inset = true, offset = true, blendMode = true,
                gradient = true, shadow = true, alpha = true,
                animate = true,
            },
            animIntroInert = true,
            fullUpdate    = refresh,
            lightUpdate   = refresh,
            lightColors   = refresh,


            refreshStates = function()
                g:LayoutChildren()
                g:RefreshChildStates()
                ReflowSections()
            end,
            sizeMin = 1, sizeMax = 5, sizeStep = 1,
        })





        if isDebuffGroup then
            local byType = GUI:CreateCheckbox(body, L["Color by Dispel Type"], proxy, "BorderColorByDispel", function()
                g:RefreshChildStates()
                refresh()
            end)
            byType.disableOn = function() return proxy.ShowBorder ~= true end
            g:AddWidget(byType, 30)
            local dispelInset = GUI:CreateSlider(body, L["Dispel Border Inset"], -8, 8, 1, proxy, "BorderDispelRingInset", refresh, refresh, true)
            dispelInset.disableOn = function() return proxy.ShowBorder ~= true or not proxy.BorderColorByDispel end
            g:AddWidget(dispelInset, 55)
        end



        g:RefreshChildStates()
    end)


    AddSection(L["Duration Text"], "duration", function(g)
        g:AddWidget(GUI:CreateCheckbox(body, L["Show Duration"], proxy, "showDuration", refresh), 28)





        local UpdateHideAboveState
        GUI:CreateDurationFormatControls(body, g, {


            NUMBER = L["Standard"], SHORT = L["Units"], TIMER = L["Timer"], PERCENT = L["Percent"],
            _order = { "NUMBER", "SHORT", "TIMER", "PERCENT" },
        }, proxy, "durationFormat", function() if UpdateHideAboveState then UpdateHideAboveState() end end)
        GUI:CreateTextControls(g, proxy, "duration", {
            parent = body,
            include = { color = true },
            colorLabel = L["Duration Text Color"],
            colorDisableOn = function() return proxy.durationColorByTime and true or false end,
            onChange = refresh, onDrag = refresh,
        })
        g:AddWidget(GUI:CreateCheckbox(body, L["Color by Time Remaining"], proxy, "durationColorByTime", refresh), 28)
        AddDurationColorsLink(g, body)
        local hideAboveSlider, hideAboveCheck
        UpdateHideAboveState = function()
            if not hideAboveSlider then return end
            local pctFmt = DF.IsPercentDurationFormat and DF:IsPercentDurationFormat(proxy.durationFormat)
            if hideAboveCheck and hideAboveCheck.SetEnabled then hideAboveCheck:SetEnabled(not pctFmt) end
            if not pctFmt and proxy.durationHideAboveEnabled then
                hideAboveSlider:SetAlpha(1)
                hideAboveSlider:EnableMouse(true)
            else
                hideAboveSlider:SetAlpha(0.4)
                hideAboveSlider:EnableMouse(false)
            end
        end
        hideAboveCheck = GUI:CreateCheckbox(body, L["Hide Duration Above Threshold"], proxy, "durationHideAboveEnabled", function()
            UpdateHideAboveState()
            refresh()
        end)
        g:AddWidget(hideAboveCheck, 28)
        hideAboveSlider = GUI:CreateSlider(body, L["Hide Above (seconds)"], 1, 60, 1, proxy, "durationHideAboveThreshold", refresh, refresh, true)
        g:AddWidget(hideAboveSlider, 54)
        g:AddWidget(GUI:CreateCheckbox(body, L["Hide Duration on Permanent Auras"], proxy, "durationHideOnPermanent", refresh), 28)
        UpdateHideAboveState()
    end)



    AddSection(L["Stack Count"], "stacks", function(g)
        g:AddWidget(GUI:CreateCheckbox(body, L["Show Stacks"], proxy, "showStacks", refresh), 28)
        GUI:CreateTextControls(g, proxy, "stack", {
            parent = body,
            include = { color = true },
            colorLabel = L["Stack Text Color"],
            onChange = refresh, onDrag = refresh,
        })
    end)





    AddSection(L["Duration Bar"], "durationbar", function(g)





        local dbWidgets, curveGated = {}, {}
        local function UpdateBarGrey()
            local on = proxy.durationBarEnabled and true or false
            local curve = DF:IsDurationBarCurveMode(proxy.durationBarColorMode)
            for i = 1, #dbWidgets do
                local w = dbWidgets[i]
                local enable = on and not (curveGated[w] and curve)
                if w.SetEnabled then w:SetEnabled(enable)
                else
                    w:SetAlpha(enable and 1 or 0.4)
                    if w.EnableMouse then w:EnableMouse(enable) end
                end
            end
        end
        g:AddWidget(GUI:CreateCheckbox(body, L["Enable Duration Bar"], proxy, "durationBarEnabled", function()
            UpdateBarGrey()
            refresh()
        end), 28)
        local function barChild(widget, h)
            g:AddWidget(widget, h)
            dbWidgets[#dbWidgets + 1] = widget
            return widget
        end
        barChild(GUI:CreateDropdown(body, L["Position"], { BOTTOM = L["Bottom"], TOP = L["Top"] }, proxy, "durationBarPosition", refresh), 54)
        barChild(GUI:CreateSlider(body, L["Height"], 1, 12, 1, proxy, "durationBarHeight", refresh, refresh, true), 54)
        barChild(GUI:CreateSlider(body, L["Gap"], 0, 10, 1, proxy, "durationBarGap", refresh, refresh, true), 54)
        barChild(GUI:CreateDropdown(body, L["Color Mode"],
            DF:GetDurationBarColorModes(),
            proxy, "durationBarColorMode", function() UpdateBarGrey(); refresh() end), 54)



        local adBarTex = barChild(GUI:CreateTextureDropdown(body, L["Bar Texture"], proxy, "durationBarTexture", refresh), 54)
        local adBarCol = barChild(GUI:CreateColorPicker(body, L["Bar Color"], proxy, "durationBarColor", true, refresh, refresh, true), 28)
        curveGated[adBarTex] = true; curveGated[adBarCol] = true
        barChild(GUI:CreateColorPicker(body, L["Background Color"], proxy, "durationBarBGColor", true, refresh, refresh, true), 28)
        barChild(GUI:CreateCheckbox(body, L["Reverse Fill"], proxy, "durationBarReverseFill", refresh), 28)
        UpdateBarGrey()
    end)

    return by
end


P.AddGroupAppearanceSection = AddGroupAppearanceSection
