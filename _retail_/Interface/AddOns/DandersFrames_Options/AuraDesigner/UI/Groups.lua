







local DF = DandersFrames
local L = DF.L
local GUI = DF.GUI
local Adapter = DF.AuraDesigner.Adapter
local S = DF.AuraDesigner._uiState
local P = DF.AuraDesigner._priv
local OPTS = P.OPTS
local GetAuraDesignerDB = P.GetAuraDesignerDB
local GetThemeColor = P.GetThemeColor
local ApplyBackdrop = P.ApplyBackdrop
local ResolveSpec = P.ResolveSpec
local GetSpecAuras = P.GetSpecAuras
local GetOtherAuras = P.GetOtherAuras
local NextGroupName = P.NextGroupName
local GetSpecLayoutGroups = P.GetSpecLayoutGroups
local IsOtherTab = P.IsOtherTab
local IsPIHelperTab = P.IsPIHelperTab
local IsDebuffTab = P.IsDebuffTab
local EMPTY_POOL = P.EMPTY_POOL
local CurrentAuraPool = P.CurrentAuraPool
local PoolKeyPrefix = P.PoolKeyPrefix
local DebuffGroupsRead = P.DebuffGroupsRead
local GetOtherLayoutGroups = P.GetOtherLayoutGroups
local CurrentLayoutGroups = P.CurrentLayoutGroups



local VisibleLayoutGroups = P.VisibleLayoutGroups
local OtherPoolDisplayName = P.OtherPoolDisplayName
local EnsureAuraConfig = P.EnsureAuraConfig
local EnsureTypeConfig = P.EnsureTypeConfig
local TYPE_DEFAULTS = P.TYPE_DEFAULTS








local function CreateIndicatorInstance(auraName, typeKey)



    if P.RefuseNoSpecWrite and P.RefuseNoSpecWrite() then return nil end
    local auraCfg = EnsureAuraConfig(auraName)
    if not auraCfg.indicators then
        auraCfg.indicators = {}
    end
    if not auraCfg.nextIndicatorID then
        auraCfg.nextIndicatorID = 1
    end



    local defaults = TYPE_DEFAULTS[typeKey]


    local instance = {
        anchor = defaults and defaults.anchor or "TOPLEFT",
        offsetX = 0,
        offsetY = 0,
    }

    instance.id = auraCfg.nextIndicatorID
    instance.type = typeKey
    auraCfg.nextIndicatorID = auraCfg.nextIndicatorID + 1

    tinsert(auraCfg.indicators, instance)
    return instance
end
P.CreateIndicatorInstance = CreateIndicatorInstance



local function GetIndicatorByID(auraName, indicatorID, pool)
    local auraCfg = (pool or CurrentAuraPool())[auraName]
    if not auraCfg or not auraCfg.indicators then return nil end
    for _, inst in ipairs(auraCfg.indicators) do
        if inst.id == indicatorID then
            return inst
        end
    end
    return nil
end







local function MemberPacksInFlow(ind)
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    if Factory and Factory.MemberRenderable then return Factory:MemberRenderable(ind) end
    return false
end



local function RemoveIndicatorInstance(auraName, indicatorID)
    local auraCfg = CurrentAuraPool()[auraName]
    if not auraCfg or not auraCfg.indicators then return end
    for i, inst in ipairs(auraCfg.indicators) do
        if inst.id == indicatorID then
            table.remove(auraCfg.indicators, i)
            if S.CleanupAdHocAura then S.CleanupAdHocAura(auraName) end
            return
        end
    end
end
P.RemoveIndicatorInstance = RemoveIndicatorInstance



local COPY_SKIP_KEYS = { id = true, type = true, anchor = true, offsetX = true, offsetY = true, enabled = true }


local function DeepCopyValue(val)
    if type(val) == "table" then
        local copy = {}
        for k, v in pairs(val) do
            copy[k] = DeepCopyValue(v)
        end
        return copy
    end
    return val
end





local function CopyIndicatorAppearance(srcAuraName, srcIndicatorID, dstAuraName, dstIndicatorID)
    local src = GetIndicatorByID(srcAuraName, srcIndicatorID)
    local dst = GetIndicatorByID(dstAuraName, dstIndicatorID)
    if not src or not dst then return end
    if src.type ~= dst.type then return end


    local allKeys = {}
    for k in pairs(src) do
        if not COPY_SKIP_KEYS[k] then allKeys[k] = true end
    end
    for k in pairs(dst) do
        if not COPY_SKIP_KEYS[k] then allKeys[k] = true end
    end


    for k in pairs(allKeys) do
        if src[k] ~= nil then
            dst[k] = DeepCopyValue(src[k])
        else
            dst[k] = nil
        end
    end
end
P.CopyIndicatorAppearance = CopyIndicatorAppearance







S.pendingLiveRefresh = false
local function RefreshLiveFramesThrottled()
    if S.pendingLiveRefresh then return end
    S.pendingLiveRefresh = true
    C_Timer.After(0.1, function()
        S.pendingLiveRefresh = false
        local engine = DF.AuraDesigner and DF.AuraDesigner.Engine
        if engine and engine.ForceRefreshAllFrames then
            engine:ForceRefreshAllFrames()
        end
    end)
end
P.RefreshLiveFramesThrottled = RefreshLiveFramesThrottled


local GLOBAL_DEFAULT_MAP = {
    icon   = {
        size = "iconSize", scale = "iconScale", showDuration = "showDuration", showStacks = "showStacks",
        durationFont = "durationFont", durationScale = "durationScale", durationOutline = "durationOutline",
        durationAnchor = "durationAnchor", durationX = "durationX", durationY = "durationY",
        durationColorByTime = "durationColorByTime", durationColor = "durationColor",
        stackFont = "stackFont", stackScale = "stackScale", stackOutline = "stackOutline",
        stackAnchor = "stackAnchor", stackX = "stackX", stackY = "stackY",
        stackColor = "stackColor",
        hideSwipe = "hideSwipe", hideIcon = "hideIcon",
        frameLevel = "indicatorFrameLevel", frameStrata = "indicatorFrameStrata",
    },
    square = {
        size = "iconSize", scale = "iconScale", showDuration = "showDuration", showStacks = "showStacks",
        durationFont = "durationFont", durationScale = "durationScale", durationOutline = "durationOutline",
        durationAnchor = "durationAnchor", durationX = "durationX", durationY = "durationY",
        durationColorByTime = "durationColorByTime", durationColor = "durationColor",
        stackFont = "stackFont", stackScale = "stackScale", stackOutline = "stackOutline",
        stackAnchor = "stackAnchor", stackX = "stackX", stackY = "stackY",
        stackColor = "stackColor",
        hideSwipe = "hideSwipe", hideIcon = "hideIcon",
        frameLevel = "indicatorFrameLevel", frameStrata = "indicatorFrameStrata",
    },
    bar    = {
        durationFont = "durationFont", durationScale = "durationScale", durationOutline = "durationOutline",
        durationAnchor = "durationAnchor", durationX = "durationX", durationY = "durationY",
        durationColorByTime = "durationColorByTime",
        frameLevel = "indicatorFrameLevel", frameStrata = "indicatorFrameStrata",
    },
}














local function AddExpiryAlertControls(g, parent, proxy, include)
    GUI:CreateExpirationControls(g, proxy, {
        parent        = parent,
        anchorOptions = OPTS.ANCHOR_OPTIONS,
        include       = include,


        fullUpdate    = function()
            if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end
            RefreshLiveFramesThrottled()
        end,



        refreshStates = function()
            g:LayoutChildren()
            g:RefreshChildStates()
            if parent.dfAD_ReflowWidgets then parent.dfAD_ReflowWidgets() end
        end,
    })
    g:RefreshChildStates()
end
P.AddExpiryAlertControls = AddExpiryAlertControls












local function AddPandemicControls(g, parent, proxy, auraName)
    GUI:CreatePandemicControls(g, proxy, {
        parent          = parent,
        anchorOptions   = OPTS.ANCHOR_OPTIONS,













        trackedIds      = function()
            local spec = (not IsOtherTab()) and ResolveSpec() or nil
            local f = DF:BuildADIdentityFilters(spec, auraName, proxy)
            return f and f.includeSpellIDs
        end,



        expiryCollision = true,


        fullUpdate    = function()
            if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end
            RefreshLiveFramesThrottled()
        end,
        refreshStates = function()
            g:LayoutChildren()
            g:RefreshChildStates()
            if parent.dfAD_ReflowWidgets then parent.dfAD_ReflowWidgets() end
        end,
    })
    g:RefreshChildStates()
end
P.AddPandemicControls = AddPandemicControls






local function AddDurationColorsLink(g, parent)
    local innerW = GUI:GroupInnerWidth(g)
    local note = GUI:CreateColorsPageLink(parent, innerW)
    g:AddWidget(note, (note.layoutHeight or 16) + 2)
    return note
end
P.AddDurationColorsLink = AddDurationColorsLink













local function InstanceFallback(inst, k)
    if not inst or not inst.type then return nil end
    local gdMap = GLOBAL_DEFAULT_MAP[inst.type]
    if gdMap then
        local gdKey = gdMap[k]
        if gdKey then
            local adDB = GetAuraDesignerDB()
            local gd = adDB and adDB.defaults
            if gd and gd[gdKey] ~= nil then return gd[gdKey] end
        end
    end
    local defaults = TYPE_DEFAULTS[inst.type]
    if defaults then return defaults[k] end
    return nil
end
P.InstanceFallback = InstanceFallback



local function CreateInstanceProxy(auraName, indicatorID)



    local otherPool = IsOtherTab()
    local function pool() return otherPool and GetOtherAuras() or GetSpecAuras() end



    local _inst = GetIndicatorByID(auraName, indicatorID, pool())
    local _typeDefaults = _inst and TYPE_DEFAULTS[_inst.type] or nil














    local adapter = {
        GetDefault = function(k)
            return InstanceFallback(GetIndicatorByID(auraName, indicatorID, pool()), k)
        end,
        GetStored = function(k)
            local inst = GetIndicatorByID(auraName, indicatorID, pool())
            if not inst then return nil end
            return rawget(inst, k)
        end,



        ClearKey = function(k)
            local inst = GetIndicatorByID(auraName, indicatorID, pool())
            if not inst then return end
            inst[k] = nil
            if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end
            RefreshLiveFramesThrottled()
        end,
    }
    return setmetatable({
        _skipOverrideIndicators = true,
        __dfDefaults = _typeDefaults,
        __dfDefaultsAdapter = adapter,
    }, {
        __index = function(_, k)
            local inst = GetIndicatorByID(auraName, indicatorID, pool())
            if inst then
                local val = inst[k]
                if val ~= nil then return val end
            end

            local fallback = InstanceFallback(inst, k)


            if type(fallback) == "table" and inst then
                local copy = {}
                for fk, fv in pairs(fallback) do copy[fk] = fv end
                inst[k] = copy
                return copy
            end
            return fallback
        end,
        __newindex = function(_, k, v)
            local inst = GetIndicatorByID(auraName, indicatorID, pool())
            if not inst then return end
            inst[k] = v
            if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end
            RefreshLiveFramesThrottled()
        end,
    })
end
P.CreateInstanceProxy = CreateInstanceProxy


local function CreateProxy(auraName, typeKey)
    local defaults = TYPE_DEFAULTS[typeKey]

    local otherPool = IsOtherTab()
    local function pool() return otherPool and GetOtherAuras() or GetSpecAuras() end





    local adapter = {
        GetDefault = function(k)
            if not defaults then return nil end
            return defaults[k]
        end,
        GetStored = function(k)
            local auraCfg = pool()[auraName]
            local typeCfg = auraCfg and auraCfg[typeKey]
            if not typeCfg then return nil end
            return rawget(typeCfg, k)
        end,
        ClearKey = function(k)
            local auraCfg = pool()[auraName]
            local typeCfg = auraCfg and auraCfg[typeKey]
            if not typeCfg then return end
            typeCfg[k] = nil
            if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end
            RefreshLiveFramesThrottled()
        end,
    }
    return setmetatable({
        _skipOverrideIndicators = true,
        __dfDefaults = defaults,
        __dfDefaultsAdapter = adapter,
    }, {
        __index = function(_, k)
            local auraCfg = pool()[auraName]
            if auraCfg and auraCfg[typeKey] then
                local val = auraCfg[typeKey][k]
                if val ~= nil then return val end
            end

            local fallback = defaults and defaults[k] or nil


            if type(fallback) == "table" then


                if not otherPool and P.RefuseNoSpecWrite and P.RefuseNoSpecWrite(true) then
                    local copy = {}
                    for fk, fv in pairs(fallback) do copy[fk] = fv end
                    return copy
                end
                local typeCfg = EnsureTypeConfig(auraName, typeKey, pool())
                local copy = {}
                for fk, fv in pairs(fallback) do copy[fk] = fv end
                typeCfg[k] = copy
                return copy
            end
            return fallback
        end,
        __newindex = function(_, k, v)
            if not otherPool and P.RefuseNoSpecWrite and P.RefuseNoSpecWrite() then return end
            local typeCfg = EnsureTypeConfig(auraName, typeKey, pool())
            typeCfg[k] = v
            if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end
            RefreshLiveFramesThrottled()
        end,
    })
end
P.CreateProxy = CreateProxy


local function CreateAuraProxy(auraName)

    local otherPool = IsOtherTab()
    local function pool() return otherPool and GetOtherAuras() or GetSpecAuras() end
    return setmetatable({ _skipOverrideIndicators = true }, {
        __index = function(_, k)
            local auraCfg = pool()[auraName]
            if auraCfg then return auraCfg[k] end
            return nil
        end,
        __newindex = function(_, k, v)
            if not otherPool and P.RefuseNoSpecWrite and P.RefuseNoSpecWrite() then return end
            local auraCfg = EnsureAuraConfig(auraName, pool())
            auraCfg[k] = v
            if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end
            RefreshLiveFramesThrottled()
        end,
    })
end
P.CreateAuraProxy = CreateAuraProxy









local WARNING_TEXTURE = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\warning.png"




local function GetWarningText(warningKey)
    if not warningKey then return nil end
    local L = DF.L or setmetatable({}, { __index = function(_, k) return k end })
    if warningKey == "HolyArmamentsMerge" then
        return L["Holy Bulwark and Sacred Weapon share the same aura signature and cannot be tracked separately. Both buffs will trigger this single indicator."]
    end
    return nil
end


local function GetAuraWarningKey(specKey, auraName)
    local specList = DF.AuraDesigner.TrackableAuras and DF.AuraDesigner.TrackableAuras[specKey]
    if not specList then return nil end
    for _, entry in ipairs(specList) do
        if entry.name == auraName then return entry.warningKey end
    end
    return nil
end
P.GetAuraWarningKey = GetAuraWarningKey


















local function AttachWarningBadge(host, warnKey, opts)
    if not host then return end
    local badge = host.dfWarningBadge
    local supplied = opts and opts.text
    if not warnKey and not supplied then
        if badge then badge:Hide() end
        return
    end
    local tooltipText = warnKey and GetWarningText(warnKey) or supplied
    if not tooltipText then
        if badge then badge:Hide() end
        return
    end

    if not badge then
        badge = CreateFrame("Frame", nil, host)
        badge:SetFrameLevel(host:GetFrameLevel() + 5)
        local tex = badge:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints(badge)
        tex:SetTexture(WARNING_TEXTURE)
        badge.texture = tex
        badge:SetScript("OnEnter", function(self)
            GUI:ShowTooltip(self, { title = self.tooltipText or "" })
        end)
        badge:SetScript("OnLeave", function() GUI:HideTooltip() end)
        host.dfWarningBadge = badge
    end

    opts = opts or {}
    local size = opts.size or 16
    local color = opts.color or { 1.0, 0.25, 0.25 }
    badge:SetSize(size, size)
    badge:ClearAllPoints()
    badge:SetPoint(
        opts.point or "TOPRIGHT",
        opts.relativeTo or host,
        opts.relativePoint or "TOPRIGHT",
        opts.offsetX or 3,
        opts.offsetY or 3
    )
    badge.texture:SetVertexColor(color[1], color[2], color[3])
    badge.tooltipText = tooltipText
    badge:Show()
end
P.AttachWarningBadge = AttachWarningBadge





local function AdHocSpellID(auraName)
    if type(auraName) ~= "string" then return nil end
    local id = auraName:match("^#(%d+)$")
    return id and tonumber(id) or nil
end






local AD_HOC_COLOR = { 0.62, 0.62, 0.62 }
local function WithConfiguredAdHocAuras(list, spec)
    local out = {}
    for i, info in ipairs(list) do out[i] = info end
    local adHoc = {}


    for auraName in pairs(CurrentAuraPool(spec)) do
        local id = AdHocSpellID(auraName)
        if id then tinsert(adHoc, { name = auraName, id = id }) end
    end
    sort(adHoc, function(a, b) return a.id < b.id end)
    for _, e in ipairs(adHoc) do
        local display = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(e.id)
        tinsert(out, {
            name = e.name,
            display = display or e.name,
            color = AD_HOC_COLOR,
            spellID = e.id,
            class = "ALL",
        })
    end
    return out
end
P.WithConfiguredAdHocAuras = WithConfiguredAdHocAuras




local function GetAuraIcon(specKey, auraName)



    if DF.ParseADFilterRef and DF:ParseADFilterRef(auraName) then


        return "Interface\\AddOns\\DandersFrames\\Media\\Icons\\filter_list.png"
    end

    local icons = DF.AuraDesigner.IconTextures
    if icons and icons[auraName] then
        return icons[auraName]
    end

    local spellIDs = DF.AuraDesigner.SpellIDs
    local specIDs = spellIDs and specKey and spellIDs[specKey]
    local spellID = specIDs and specIDs[auraName]
    if not spellID or spellID == 0 then

        spellID = AdHocSpellID(auraName)
    end
    if not spellID or spellID == 0 then


        local R = DF.FilterRegistry
        local rec = R and R.GetSpellByName and R:GetSpellByName(auraName)
        spellID = rec and rec.id
    end
    if not spellID or spellID == 0 then return nil end
    if C_Spell and C_Spell.GetSpellTexture then
        return C_Spell.GetSpellTexture(spellID)
    elseif GetSpellTexture then
        return GetSpellTexture(spellID)
    end
    return nil
end
P.GetAuraIcon = GetAuraIcon







local function GetFrameEffectTriggers(auraName, typeKey)
    local auraCfg = CurrentAuraPool()[auraName]
    local typeCfg = auraCfg and auraCfg[typeKey]
    if typeCfg and typeCfg.triggers then
        return typeCfg.triggers
    end
    return { auraName }
end
P.GetFrameEffectTriggers = GetFrameEffectTriggers













local AD_MAX_COND_GROUPS = 5


local function GetEffectConditionGroups(auraName, typeKey)
    local auraCfg = CurrentAuraPool()[auraName]
    local typeCfg = auraCfg and auraCfg[typeKey]
    local c = typeCfg and typeCfg.conditions
    if type(c) == "table" and type(c.groups) == "table" and #c.groups > 0 then
        return c.groups
    end
    return { { triggers = GetFrameEffectTriggers(auraName, typeKey) } }
end
P.GetEffectConditionGroups = GetEffectConditionGroups


local function GetEffectConditionMode(auraName, typeKey)
    local auraCfg = CurrentAuraPool()[auraName]
    local typeCfg = auraCfg and auraCfg[typeKey]
    local c = typeCfg and typeCfg.conditions
    return (type(c) == "table" and c.mode) or "ALL"
end
P.GetEffectConditionMode = GetEffectConditionMode

local function SetEffectConditionMode(auraName, typeKey, mode, pool)
    local typeCfg = EnsureTypeConfig(auraName, typeKey, pool)
    if type(typeCfg.conditions) ~= "table" then return end
    typeCfg.conditions.mode = mode
end
P.SetEffectConditionMode = SetEffectConditionMode



local function AddEffectConditionGroup(auraName, typeKey, pool)
    local typeCfg = EnsureTypeConfig(auraName, typeKey, pool)
    if type(typeCfg.conditions) ~= "table" then


        typeCfg.conditions = {
            mode = "ALL",
            groups = { { triggers = typeCfg.triggers or { auraName } } },
        }
    end
    local groups = typeCfg.conditions.groups
    if #groups >= AD_MAX_COND_GROUPS then return nil end
    tinsert(groups, { triggers = {} })
    return #groups
end
P.AddEffectConditionGroup = AddEffectConditionGroup



local function RemoveEffectConditionGroup(auraName, typeKey, index)
    local auraCfg = CurrentAuraPool()[auraName]
    local typeCfg = auraCfg and auraCfg[typeKey]
    local c = typeCfg and typeCfg.conditions
    if type(c) ~= "table" or type(c.groups) ~= "table" then return end
    if #c.groups <= 1 then return end
    tremove(c.groups, index)
    if #c.groups == 1 then
        typeCfg.triggers = c.groups[1].triggers
        typeCfg.conditions = nil
    end
end
P.RemoveEffectConditionGroup = RemoveEffectConditionGroup



local function AddEffectTriggerToGroup(auraName, typeKey, index, triggerName, pool)
    local typeCfg = EnsureTypeConfig(auraName, typeKey, pool)
    local c = typeCfg.conditions
    if type(c) ~= "table" or type(c.groups) ~= "table" then
        return P.AddFrameEffectTrigger(auraName, typeKey, triggerName, pool)
    end
    local g = c.groups[index]
    if not g then return end
    g.triggers = g.triggers or {}
    for _, t in ipairs(g.triggers) do
        if t == triggerName then return end
    end
    tinsert(g.triggers, triggerName)
end
P.AddEffectTriggerToGroup = AddEffectTriggerToGroup

local function RemoveEffectTriggerFromGroup(auraName, typeKey, index, triggerName)
    local auraCfg = CurrentAuraPool()[auraName]
    local typeCfg = auraCfg and auraCfg[typeKey]
    local c = typeCfg and typeCfg.conditions
    if type(c) ~= "table" or type(c.groups) ~= "table" then
        return P.RemoveFrameEffectTrigger(auraName, typeKey, triggerName)
    end
    local g = c.groups[index]
    if not g or type(g.triggers) ~= "table" then return end


    for i, t in ipairs(g.triggers) do
        if t == triggerName then tremove(g.triggers, i); return end
    end
end
P.RemoveEffectTriggerFromGroup = RemoveEffectTriggerFromGroup



local function EffectChainLinkCount(auraName, typeKey)
    local groups = GetEffectConditionGroups(auraName, typeKey)
    if #groups < 2 then return 1 end
    if GetEffectConditionMode(auraName, typeKey) == "ALL" then return #groups end
    local n = 1
    for _, g in ipairs(groups) do n = n * math.max(1, #(g.triggers or {})) end
    return n
end
P.EffectChainLinkCount = EffectChainLinkCount

local function AddFrameEffectTrigger(auraName, typeKey, triggerName, pool)
    local typeCfg = EnsureTypeConfig(auraName, typeKey, pool)
    if not typeCfg.triggers then
        typeCfg.triggers = { auraName }
    end

    for _, t in ipairs(typeCfg.triggers) do
        if t == triggerName then return end
    end
    tinsert(typeCfg.triggers, triggerName)
end
P.AddFrameEffectTrigger = AddFrameEffectTrigger


local function RemoveFrameEffectTrigger(auraName, typeKey, triggerName)
    local auraCfg = CurrentAuraPool()[auraName]
    local typeCfg = auraCfg and auraCfg[typeKey]
    if not typeCfg or not typeCfg.triggers or #typeCfg.triggers <= 1 then return end
    for i, t in ipairs(typeCfg.triggers) do
        if t == triggerName then
            tremove(typeCfg.triggers, i)
            break
        end
    end
end
P.RemoveFrameEffectTrigger = RemoveFrameEffectTrigger










S.adPickerDirty = false





local function CloseADPicker()
    if S.adPickerHandle and S.adPickerHandle:IsOpen() then
        S.adPickerHandle:Close()
    end
end
P.CloseADPicker = CloseADPicker













local function OpenFilterPicker(opts)
    local R = DF.FilterRegistry
    if not R or not opts or not opts.anchor then return end
    local anchor = opts.anchor
    local isLinked = opts.isLinked or function() return false end







    local candidates = {}
    for _, e in ipairs(R:ListFilters(isLinked)) do
        local label
        if e.custom then
            label = format("%s |c%s(%s)|r", e.name, GUI:ToneHex("info"), L["Custom"])
        else
            label = format("%s |cff888888(%d/%d)|r", L[e.name], e.enabled, e.total)
        end
        tinsert(candidates, { kind = e.kind, key = e.key, label = label })
    end

    local dropName = "DFADFilterGroupPicker"
    local drop = _G[dropName]
    if not drop then
        drop = CreateFrame("Frame", dropName, UIParent, "BackdropTemplate")
        drop:SetFrameStrata("FULLSCREEN_DIALOG")
        drop:SetClampedToScreen(true)



        if GUI.RegisterScaledSurface then GUI:RegisterScaledSurface(drop) end
        local overlay = CreateFrame("Button", nil, UIParent)
        overlay:SetAllPoints(UIParent)
        overlay:SetFrameStrata("FULLSCREEN")
        overlay:Hide()
        overlay:SetScript("OnClick", function()
            drop:Hide()
            overlay:Hide()
        end)
        drop._overlay = overlay



        if not InCombatLockdown() then
            drop:EnableKeyboard(true)
            drop:SetPropagateKeyboardInput(true)
        end
        drop:SetScript("OnKeyDown", function(self, key)
            if key == "ESCAPE" then
                if not InCombatLockdown() then self:SetPropagateKeyboardInput(false) end
                self:Hide()
            else
                if not InCombatLockdown() then self:SetPropagateKeyboardInput(true) end
            end
        end)
        drop:SetScript("OnHide", function(self)
            self._ownerBtn = nil
            if self._overlay then self._overlay:Hide() end
        end)
    end
    if drop:IsShown() and drop._ownerBtn == anchor then
        drop:Hide()
        return
    end
    drop._ownerBtn = anchor

    local DROP_W = 240
    local MAX_H = 300
    drop:SetWidth(DROP_W)
    ApplyBackdrop(drop, GUI.Colors.background, GUI.Colors.border)





    local SEARCH_H = 26
    if not drop._scrollFrame then
        local sb = CreateFrame("EditBox", nil, drop, "BackdropTemplate")
        sb:SetPoint("TOPLEFT", 4, -4)
        sb:SetPoint("TOPRIGHT", -4, -4)
        sb:SetHeight(22)
        sb:SetAutoFocus(false)
        sb:SetFontObject(DFFontHighlightSmall)
        sb:SetTextInsets(24, 8, 0, 0)
        ApplyBackdrop(sb, GUI.Colors.background, GUI.Colors.border)
        sb:SetBackdropColor(0.1, 0.1, 0.1, 1)
        drop._searchBox = sb

        local icon = sb:CreateTexture(nil, "OVERLAY")
        icon:SetPoint("LEFT", 6, 0)
        icon:SetSize(12, 12)
        icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png")
        local dim = GUI.Colors.textDim
        icon:SetVertexColor(dim.r, dim.g, dim.b)

        local ph = sb:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        ph:SetPoint("LEFT", 24, 0)
        ph:SetText(L["Search..."])
        ph:SetTextColor(dim.r, dim.g, dim.b, 0.6)
        drop._searchPlaceholder = ph

        sb:SetScript("OnEditFocusGained", function() ph:Hide() end)
        sb:SetScript("OnEditFocusLost", function()
            if sb:GetText() == "" then ph:Show() end
        end)
        sb:SetScript("OnEscapePressed", function() drop:Hide() end)

        local sf = CreateFrame("ScrollFrame", nil, drop, "ScrollFrameTemplate")
        sf:SetPoint("TOPLEFT", 2, -(SEARCH_H + 4))
        sf:SetPoint("BOTTOMRIGHT", -20, 2)
        drop._scrollFrame = sf
        local sc = CreateFrame("Frame", nil, sf)
        sc:SetWidth(DROP_W - 22)
        sf:SetScrollChild(sc)
        drop._scrollChild = sc
        if GUI.StyleScrollBar then GUI.StyleScrollBar(sf) end
    end
    local scrollChild = drop._scrollChild
    local scrollFrame = drop._scrollFrame
    scrollFrame:Show()

    local C_TEXT, C_TEXT_DIM = GUI.Colors.text, GUI.Colors.textDim



    local function buildRows(filterText)
        for _, child in ipairs({scrollChild:GetChildren()}) do child:Hide(); child:SetParent(nil) end
        for _, rgn in ipairs({scrollChild:GetRegions()}) do
            if rgn:GetObjectType() == "FontString" or rgn:GetObjectType() == "Texture" then rgn:Hide() end
        end


        local filter = filterText and filterText ~= "" and filterText:lower() or nil
        local dy2 = -4
        local shownAny = false
        for _, cand in ipairs(candidates) do
            local plain = cand.label:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            if not filter or plain:lower():find(filter, 1, true) then
                shownAny = true
                local ROW_H = 24
                local row = CreateFrame("Button", nil, scrollChild)
                row:SetHeight(ROW_H)
                row:SetPoint("TOPLEFT", 4, dy2)
                row:SetPoint("RIGHT", scrollChild, "RIGHT", -4, 0)

                local rName = row:CreateFontString(nil, "OVERLAY")
                GUI:SetSettingsFont(rName, 9, "")
                rName:SetPoint("LEFT", 8, 0)
                rName:SetText(cand.label)
                rName:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

                local hl = row:CreateTexture(nil, "BACKGROUND")
                hl:SetAllPoints()
                hl:SetColorTexture(1, 1, 1, 0)
                row:SetScript("OnEnter", function() hl:SetColorTexture(1, 1, 1, 0.03) end)
                row:SetScript("OnLeave", function() hl:SetColorTexture(1, 1, 1, 0) end)

                local capturedCand = cand
                row:SetScript("OnClick", function()
                    drop:Hide()
                    if opts.onPick then opts.onPick(capturedCand.kind, capturedCand.key, capturedCand.label) end
                end)
                dy2 = dy2 - ROW_H
            end
        end
        if not shownAny then
            local none = scrollChild:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(none, 9, "")
            none:SetPoint("TOPLEFT", 8, dy2 - 4)
            none:SetText(opts.emptyText or L["No filters available"])
            none:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.7)
            dy2 = dy2 - 24
        end
        local totalH = -dy2 + 4
        scrollChild:SetHeight(totalH)
        scrollFrame:SetVerticalScroll(0)
        drop:SetHeight(math.min(totalH, MAX_H) + SEARCH_H + 4)
    end

    drop._searchBox:SetText("")
    drop._searchPlaceholder:Show()

    drop._searchBox:SetScript("OnTextChanged", function(self2, userInput)
        if userInput then buildRows(self2:GetText()) end
    end)
    buildRows(nil)

    drop:ClearAllPoints()
    drop:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    drop:Show()
    if drop._overlay then drop._overlay:Show() end
end
P.OpenFilterPicker = OpenFilterPicker







local expandedGroups = {}
P.expandedGroups = expandedGroups





local function GroupExpandKey(groupID)
    if IsOtherTab() then return "othergroup:" .. groupID end
    return groupID
end
P.GroupExpandKey = GroupExpandKey





local function GetIndicatorLayoutGroup(auraName, indicatorID)
    local groups = CurrentLayoutGroups()
    for _, group in ipairs(groups) do
        if group.members then
            for _, member in ipairs(group.members) do
                if member.auraName == auraName and member.indicatorID == indicatorID then
                    return group
                end
            end
        end
    end
    return nil
end
P.GetIndicatorLayoutGroup = GetIndicatorLayoutGroup

















local function NewLayoutGroupRecord(id, name, kind)
    local group = {
        id = id,
        name = name,
        anchor = "TOPLEFT",
        offsetX = 0,
        offsetY = 0,
        growDirection = "RIGHT_DOWN",
        iconsPerRow = 8,
        spacing = 2,
    }
    if kind == "filter" then
        group.kind = "filter"
        group.filterSelection = { presets = {}, customs = {} }
        group.iconSize = 24


        group.iconsPerRow = 4
        group.maxIcons = 4
    else
        group.members = {}
    end
    return group
end
P.NewLayoutGroupRecord = NewLayoutGroupRecord



local function CreateLayoutGroup(name, kind)
    local adDB = GetAuraDesignerDB()
    if not adDB then return nil end


    local groups, id
    if IsOtherTab() then
        groups = GetOtherLayoutGroups(true)
        if not adDB.nextOtherLayoutGroupID then adDB.nextOtherLayoutGroupID = 1 end
        id = adDB.nextOtherLayoutGroupID
        adDB.nextOtherLayoutGroupID = id + 1
    else


        if P.RefuseNoSpecWrite and P.RefuseNoSpecWrite() then return nil end
        groups = GetSpecLayoutGroups()
        if not adDB.nextLayoutGroupID then adDB.nextLayoutGroupID = 1 end
        id = adDB.nextLayoutGroupID
        adDB.nextLayoutGroupID = id + 1
    end
    local group = NewLayoutGroupRecord(id,
        name or NextGroupName(groups, (kind == "filter") and "Filter Group" or "Group"), kind)
    tinsert(groups, group)
    return group
end
P.CreateLayoutGroup = CreateLayoutGroup





local function ForgetGroupExpandState(groupID)
    expandedGroups[GroupExpandKey(groupID)] = nil
end
P.ForgetGroupExpandState = ForgetGroupExpandState




local function DeleteLayoutGroup(groupID)
    local groups = CurrentLayoutGroups()
    for i, group in ipairs(groups) do
        if group.id == groupID then

            if group.members then
                for _, member in ipairs(group.members) do
                    RemoveIndicatorInstance(member.auraName, member.indicatorID)
                end
            end
            tremove(groups, i)
            break
        end
    end
    expandedGroups[GroupExpandKey(groupID)] = nil
end
P.DeleteLayoutGroup = DeleteLayoutGroup





local function DeleteDebuffGroup(groupID)
    local groups = DebuffGroupsRead()
    for i, group in ipairs(groups) do
        if group.id == groupID then
            tremove(groups, i)
            break
        end
    end
    expandedGroups["dgroup:" .. groupID] = nil
end
P.DeleteDebuffGroup = DeleteDebuffGroup


local function GetLayoutGroupByID(groupID)
    local groups = CurrentLayoutGroups()
    for _, group in ipairs(groups) do
        if group.id == groupID then return group end
    end
    return nil
end
P.GetLayoutGroupByID = GetLayoutGroupByID


local function AddGroupMember(groupID, auraName, indicatorID)
    local group = GetLayoutGroupByID(groupID)
    if not group then return end
    if not group.members then group.members = {} end

    for _, m in ipairs(group.members) do
        if m.auraName == auraName and m.indicatorID == indicatorID then return end
    end
    tinsert(group.members, { auraName = auraName, indicatorID = indicatorID })
end
P.AddGroupMember = AddGroupMember


local function RemoveGroupMember(groupID, auraName, indicatorID)
    local group = GetLayoutGroupByID(groupID)
    if not group or not group.members then return end
    for i, m in ipairs(group.members) do
        if m.auraName == auraName and m.indicatorID == indicatorID then
            tremove(group.members, i)
            break
        end
    end
end
P.RemoveGroupMember = RemoveGroupMember


local function SwapGroupMembers(groupID, idx1, idx2)
    local group = GetLayoutGroupByID(groupID)
    if not group or not group.members then return end
    if idx1 < 1 or idx1 > #group.members or idx2 < 1 or idx2 > #group.members then return end
    group.members[idx1], group.members[idx2] = group.members[idx2], group.members[idx1]
end
P.SwapGroupMembers = SwapGroupMembers


local anchorDots = {}
P.anchorDots = anchorDots


local ANCHOR_POSITIONS = {
    TOPLEFT     = { x = 0,   y = 0,    ax = "TOPLEFT",     ay = "TOPLEFT"     },
    TOP         = { x = 0.5, y = 0,    ax = "TOP",         ay = "TOP"         },
    TOPRIGHT    = { x = 1,   y = 0,    ax = "TOPRIGHT",    ay = "TOPRIGHT"    },
    LEFT        = { x = 0,   y = 0.5,  ax = "LEFT",        ay = "LEFT"        },
    CENTER      = { x = 0.5, y = 0.5,  ax = "CENTER",      ay = "CENTER"      },
    RIGHT       = { x = 1,   y = 0.5,  ax = "RIGHT",       ay = "RIGHT"       },
    BOTTOMLEFT  = { x = 0,   y = 1,    ax = "BOTTOMLEFT",  ay = "BOTTOMLEFT"  },
    BOTTOM      = { x = 0.5, y = 1,    ax = "BOTTOM",      ay = "BOTTOM"      },
    BOTTOMRIGHT = { x = 1,   y = 1,    ax = "BOTTOMRIGHT", ay = "BOTTOMRIGHT" },
}
P.ANCHOR_POSITIONS = ANCHOR_POSITIONS















S.activeTab = "effects"
S.activeFilter = "all"
local expandedCards = {}
P.expandedCards = expandedCards



local tabButtons = {}
P.tabButtons = tabButtons
local mainTabButtons = {}
P.mainTabButtons = mainTabButtons




local effectCardPool = {}
P.effectCardPool = effectCardPool











local FRAME_LEVEL_TYPE_KEYS = P.FRAME_LEVEL_TYPE_KEYS
local AuraHoldsNoEffects = P.AuraHoldsNoEffects








S.CleanupAdHocAura = function(auraName)



    local isSynthetic = AdHocSpellID(auraName)
        or (DF.ParseADFilterRef and DF:ParseADFilterRef(auraName) ~= nil)
    if not isSynthetic then return end
    local auras = CurrentAuraPool()
    local auraCfg = auras and auras[auraName]
    if type(auraCfg) ~= "table" then return end
    if not AuraHoldsNoEffects(auraCfg) then return end
    auras[auraName] = nil
end




S.FRAME_LEVEL_LABELS = {}
S.PLACED_TYPE_LABELS = {}

local function RefreshEffectLabels()
    S.FRAME_LEVEL_LABELS = {
        border     = L["Border"],
        healthbar  = L["Health Bar"],
        background  = L["Background"],
        nametext   = L["Name Text"],
        healthtext = L["Health Text"],
        sound      = L["Sound Alert"],
    }

    S.PLACED_TYPE_LABELS = {
        icon   = L["Icon"],
        square = L["Square"],
        bar    = L["Bar"],
    }
end

RefreshEffectLabels()
DF:RegisterLocaleRefresh(RefreshEffectLabels)

local BADGE_COLORS = {
    icon       = { r = 0.36, g = 0.72, b = 0.94 },
    square     = { r = 0.51, g = 0.86, b = 0.51 },
    bar        = { r = 0.94, g = 0.71, b = 0.24 },
    border     = { r = 0.80, g = 0.50, b = 0.80 },
    healthbar  = { r = 0.94, g = 0.31, b = 0.31 },
    background = { r = 0.40, g = 0.55, b = 0.65 },
    nametext   = { r = 0.72, g = 0.72, b = 0.94 },
    healthtext = { r = 0.72, g = 0.72, b = 0.94 },
    sound      = { r = 0.94, g = 0.76, b = 0.24 },
}
P.BADGE_COLORS = BADGE_COLORS






























local function PIHShowsMark(marked)
    return ((marked and true or false) == IsPIHelperTab())
end
P.PIHShowsMark = PIHShowsMark











local function PIHVisibleRecord(auraCfg)
    local hide
    for _, typeKey in ipairs(FRAME_LEVEL_TYPE_KEYS) do
        local cfg = auraCfg[typeKey]
        if type(cfg) == "table" and not PIHShowsMark(cfg.pihSignal) then
            hide = hide or {}
            hide[typeKey] = true
        end
    end
    if not hide then return auraCfg end
    local out = {}
    for k, v in pairs(auraCfg) do
        if not hide[k] then out[k] = v end
    end
    return out
end
P.PIHVisibleRecord = PIHVisibleRecord

local function CollectAllEffects(opts)
    local effects = {}
    local includePIH = opts and opts.includePIH and true or false

    local spec = ResolveSpec()
    local trackable = spec and Adapter and Adapter:GetTrackableAuras(spec)

    local displayNames = {}
    if trackable then
        for _, info in ipairs(trackable) do
            displayNames[info.name] = info.display
        end
    end

    local isOther = IsOtherTab()
    for auraName, auraCfg in pairs(CurrentAuraPool(spec)) do





        local adHocID = AdHocSpellID(auraName)
        local displayName




        displayName = DF.ADFilterRefDisplayName and DF:ADFilterRefDisplayName(auraName)
        if displayName then

        elseif isOther then
            displayName = OtherPoolDisplayName(auraName)
        else
            displayName = displayNames[auraName]
            if not displayName and adHocID then
                displayName = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(adHocID) or auraName
            end







            if not displayName then
                local ids = Adapter and Adapter.GetAuraSpellIDs
                    and Adapter:GetAuraSpellIDs(spec, auraName)
                local id = ids and ids[1]
                displayName = (id and C_Spell and C_Spell.GetSpellName
                    and C_Spell.GetSpellName(id)) or auraName
            end
        end
        if type(auraCfg) == "table" and displayName then

            if auraCfg.indicators then
                for _, indicator in ipairs(auraCfg.indicators) do
                    if includePIH or not indicator.pihSignal then
                    tinsert(effects, {
                        source      = "placed",
                        auraName    = auraName,




                        displayName = (indicator.pihSignal and P.PIH_SignalLabel
                            and P.PIH_SignalLabel(indicator.pihSignal, indicator)) or displayName,
                        indicatorID = indicator.id,
                        typeKey     = indicator.type,
                        config      = indicator,
                        anchor      = indicator.anchor or "CENTER",
                    })
                    end
                end
            end




            local isFilterOwned = DF.ParseADFilterRef and DF:ParseADFilterRef(auraName) ~= nil
            for _, typeKey in ipairs(FRAME_LEVEL_TYPE_KEYS) do
                if auraCfg[typeKey] and not (isFilterOwned and typeKey == "sound")
                    and (includePIH or not auraCfg[typeKey].pihSignal) then
                    tinsert(effects, {
                        source      = "frame",
                        auraName    = auraName,






                        displayName = (auraCfg[typeKey].pihSignal and P.PIH_SignalLabel
                            and P.PIH_SignalLabel(auraCfg[typeKey].pihSignal, auraCfg[typeKey])) or displayName,
                        typeKey     = typeKey,
                        config      = auraCfg[typeKey],
                    })
                end
            end
        end
    end


    sort(effects, function(a, b)

        if a.source ~= b.source then
            return a.source == "placed"
        end

        if a.source == "placed" and b.source == "placed" then
            return (a.indicatorID or 0) > (b.indicatorID or 0)
        end

        return a.typeKey < b.typeKey
    end)

    return effects
end
P.CollectAllEffects = CollectAllEffects


local function IsAuraTypePlaced(auraName, typeKey)
    local auraCfg = CurrentAuraPool()[auraName]
    if not auraCfg or not auraCfg.indicators then return false end
    for _, indicator in ipairs(auraCfg.indicators) do
        if indicator.type == typeKey then return true end
    end
    return false
end
P.IsAuraTypePlaced = IsAuraTypePlaced









local dragState = {
    isDragging = false,
    auraName = nil,
    auraInfo = nil,
    specKey = nil,
    dropAnchor = nil,
    moveIndicatorID = nil,
    indicatorType = nil,
}
P.dragState = dragState

S.dragGhost = nil
S.dragUpdateFrame = nil

local function CreateDragGhost()
    if S.dragGhost then return S.dragGhost end

    S.dragGhost = CreateFrame("Frame", "DFAuraDesignerDragGhost", UIParent, "BackdropTemplate")
    S.dragGhost:SetSize(36, 36)
    S.dragGhost:SetFrameStrata("TOOLTIP")
    S.dragGhost:SetFrameLevel(1000)
    S.dragGhost:EnableMouse(false)



    if GUI.RegisterScaledSurface then GUI:RegisterScaledSurface(S.dragGhost) end
    S.dragGhost:Hide()

    if not S.dragGhost.SetBackdrop then Mixin(S.dragGhost, BackdropTemplateMixin) end
    DF.GUI:CreateElementBackdrop(S.dragGhost, {
        edgeSize = 2,
        bgColor     = { 0.05, 0.05, 0.05, 0.9 },
    })


    local icon = S.dragGhost:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 3, -3)
    icon:SetPoint("BOTTOMRIGHT", -3, 3)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    S.dragGhost.icon = icon


    local label = S.dragGhost:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    label:SetPoint("TOP", S.dragGhost, "BOTTOM", 0, -2)
    label:SetTextColor(1, 1, 1, 0.8)
    S.dragGhost.label = label

    return S.dragGhost
end






local function StartMoveDrag(auraName, indicatorID, specKey)
    if dragState.isDragging then return end

    dragState.isDragging = true
    dragState.auraName = auraName
    dragState.moveIndicatorID = indicatorID
    dragState.specKey = specKey
    dragState.dropAnchor = nil


    local adDB = GetAuraDesignerDB()
    local displayName = auraName
    if IsOtherTab() then

        displayName = OtherPoolDisplayName(auraName)
    else
        local auraList = Adapter and Adapter:GetTrackableAuras(ResolveSpec())
        if auraList then
            for _, info in ipairs(auraList) do
                if info.name == auraName then
                    dragState.auraInfo = info
                    displayName = info.display or auraName
                    break
                end
            end
        end
    end


    local ghost = CreateDragGhost()
    local tc = GetThemeColor()
    ghost:SetBackdropBorderColor(tc.r, tc.g, tc.b, 1)

    local iconTex = GetAuraIcon(specKey, auraName)
    if iconTex then
        ghost.icon:SetTexture(iconTex)
    else
        ghost.icon:SetColorTexture(0.3, 0.3, 0.3, 1)
    end
    ghost.label:SetText(displayName)
    ghost:Show()


    if S.dragHintText then
        S.dragHintText:SetText(format(L["Drop on an anchor point to move %s"], displayName))
        S.dragHintText:SetTextColor(tc.r, tc.g, tc.b, 0.9)
    end


    local dc = GetThemeColor()
    for _, dotFrame in pairs(anchorDots) do
        dotFrame:Show()
        dotFrame.dot:SetSize(10, 10)
        dotFrame.dot:SetColorTexture(dc.r, dc.g, dc.b, 0.5)
    end


    if not S.dragUpdateFrame then
        S.dragUpdateFrame = CreateFrame("Frame")
    end
    S.dragUpdateFrame:SetScript("OnUpdate", function()
        if not dragState.isDragging then
            S.dragUpdateFrame:Hide()
            return
        end

        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        local cursorX, cursorY = x / scale, y / scale

        ghost:ClearAllPoints()
        ghost:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", cursorX + 10, cursorY - 10)

        if not IsMouseButtonDown("LeftButton") then
            S.EndDrag()
        end
    end)
    S.dragUpdateFrame:Show()
end

S.EndDrag = function()
    if not dragState.isDragging then return end

    local auraName = dragState.auraName
    local dropAnchor = dragState.dropAnchor
    local moveID = dragState.moveIndicatorID
    local indicatorType = dragState.indicatorType or "icon"


    dragState.isDragging = false
    dragState.auraName = nil
    dragState.auraInfo = nil
    dragState.specKey = nil
    dragState.dropAnchor = nil
    dragState.moveIndicatorID = nil
    dragState.indicatorType = nil


    if S.dragGhost then S.dragGhost:Hide() end


    if S.dragUpdateFrame then
        S.dragUpdateFrame:Hide()
        S.dragUpdateFrame:SetScript("OnUpdate", nil)
    end


    if S.dragHintText then
        S.dragHintText:SetText("")
    end


    local dc = GetThemeColor()
    for _, dotFrame in pairs(anchorDots) do
        dotFrame:Hide()
        dotFrame.dot:SetSize(6, 6)
        dotFrame.dot:SetColorTexture(dc.r, dc.g, dc.b, 0.3)
    end


    if auraName and dropAnchor then
        if moveID then

            local inst = GetIndicatorByID(auraName, moveID)
            if inst then
                inst.anchor = dropAnchor
                inst.offsetX = 0
                inst.offsetY = 0
            end
        else

            local inst = CreateIndicatorInstance(auraName, indicatorType)
            if inst then
                inst.anchor = dropAnchor
            end
        end


        local auraCfg = CurrentAuraPool()[auraName]
        local lastInst = auraCfg and auraCfg.indicators and auraCfg.indicators[#auraCfg.indicators]
        if lastInst then
            local cardKey = "placed:" .. PoolKeyPrefix() .. auraName .. "#" .. lastInst.id
            expandedCards[cardKey] = true
        end
    end


    DF:AuraDesigner_RefreshPage()
end






local placedIndicators = {}
P.placedIndicators = placedIndicators








S.placedCleared = false

local function ClearPlacedIndicators()






    local B = DF.Border
    local function stopAnims(f)
        if not B then return end
        if f.dfBorder then B:StopAnimation(f.dfBorder) end
        local samples = f.sampleFrames
        if samples then
            for i = 1, #samples do
                if samples[i].dfBorder then B:StopAnimation(samples[i].dfBorder) end
            end
        end
    end
    for _, ind in ipairs(placedIndicators) do
        stopAnims(ind)
        ind:Hide()
    end
    wipe(placedIndicators)


    if S.framePreview and S.framePreview.mockFrame then
        local mock = S.framePreview.mockFrame
        if mock.dfADPreviewSlots then
            for _, rec in pairs(mock.dfADPreviewSlots) do
                stopAnims(rec.slot)
                rec.slot:Hide()


                if rec.alertSlot then rec.alertSlot:Hide() end
            end
        end




        if mock.dfADMemberGroupBoxes then
            for _, box in pairs(mock.dfADMemberGroupBoxes) do box:Hide() end
        end
        mock.dfAD = nil
    end
    S.placedCleared = true
end
P.ClearPlacedIndicators = ClearPlacedIndicators





















local function PreviewPixelPerfect(mockFrame)
    local db = DF.GetFrameDB and DF:GetFrameDB(mockFrame)
    return db and db.pixelPerfect and true or false
end





local function RenderPreviewIndicator(mockFrame, spec, auraName, info, indicator, effectiveConfig, instanceKey, flowParent)
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    local AC = DF.AuraContainer
    if not (Factory and Factory.BuildPreviewConfig and AC and AC.StylePreviewSlot) then return nil end




    local specIDs = DF.AuraDesigner.SpellIDs and DF.AuraDesigner.SpellIDs[spec]
    local spellID = specIDs and specIDs[auraName]
    if type(spellID) == "table" then spellID = spellID[1] end
    if not spellID then

        spellID = AdHocSpellID(auraName)
    end
    if not spellID then

        local R = DF.FilterRegistry
        local rec = R and R.GetSpellByName and R:GetSpellByName(auraName)
        spellID = rec and rec.id
    end








    if DF.ADPlacementTracksNothing and DF:ADPlacementTracksNothing(spec, auraName, indicator) then
        local store0 = mockFrame.dfADPreviewSlots
        local rec0 = store0 and store0[instanceKey]
        if rec0 then
            if rec0.slot.dfBorder and DF.Border then DF.Border:StopAnimation(rec0.slot.dfBorder) end
            rec0.slot:Hide()
            if rec0.alertSlot then rec0.alertSlot:Hide() end
        end
        return nil
    end




    local defs = Factory.ResolveDefaults and Factory.ResolveDefaults(GetAuraDesignerDB())


    if flowParent and Factory.MemberView then
        effectiveConfig = Factory:MemberView(effectiveConfig, defs)
    end
    local cfg, sig = Factory:BuildPreviewConfig(mockFrame, effectiveConfig, indicator.type or "icon", spellID, defs)
    if not (cfg.testEntries and cfg.testEntries[1]) then


        cfg.testEntries = { { name = (info and info.display) or auraName } }
    end
    do
        local e = cfg.testEntries[1]
        if not e.icon then e.icon = GetAuraIcon(spec, auraName) end
        e.duration = 15
        e.stacks = (indicator.type ~= "bar") and 3 or 0
    end

    local store = mockFrame.dfADPreviewSlots
    if not store then store = {}; mockFrame.dfADPreviewSlots = store end
    local rec = store[instanceKey]
    if rec and rec.sig ~= sig then


        if rec.slot.dfBorder and DF.Border then DF.Border:StopAnimation(rec.slot.dfBorder) end
        rec.slot:Hide()
        if rec.alertSlot then rec.alertSlot:Hide() end
        rec = nil
    end
    if not rec then
        rec = { slot = CreateFrame("Frame", nil, mockFrame), sig = sig }
        store[instanceKey] = rec
    end
    local slot = rec.slot
    AC.StylePreviewSlot(slot, cfg)

    local lay = cfg.layout or {}
    rec.layout = lay
    if lay.sizeX then
        slot:SetSize(lay.sizeX, lay.sizeY or lay.sizeX)
    else
        local s = lay.size or 24
        slot:SetSize(s, s)
    end




    if flowParent then




        if slot:GetParent() ~= flowParent then slot:SetParent(flowParent) end
        slot:SetFrameStrata(flowParent:GetFrameStrata())
        slot:SetFrameLevel(flowParent:GetFrameLevel() + 1)
    else
        if slot:GetParent() ~= mockFrame then slot:SetParent(mockFrame) end



        slot.dfImpRecStyle = nil
        AC.PinLayoutBox(slot, mockFrame, lay, PreviewPixelPerfect(mockFrame))
        slot:SetFrameStrata(mockFrame:GetFrameStrata())
        slot:SetFrameLevel(mockFrame:GetFrameLevel() + 8)
    end






    slot:SetAlpha(tonumber(indicator.alpha) or 1)
    AC.PaintPreviewSlot(slot, cfg, 1)
    slot:Show()














    local ap = cfg.alertPreview
    if ap then
        local ah = rec.alertSlot
        if not ah then
            ah = CreateFrame("Frame", nil, slot)
            rec.alertSlot = ah
        end



        ap.testEntries = cfg.testEntries
        AC.StylePreviewSlot(ah, ap)



        ah:ClearAllPoints()
        ah:SetAllPoints(slot)
        ah:SetFrameStrata(slot:GetFrameStrata())



        ah:SetFrameLevel(slot:GetFrameLevel()
            + ((Factory.AlertLift and Factory.AlertLift(indicator)) or Factory.ALERT_ROW_LIFT or 13))


        AC.PaintPreviewSlot(ah, ap, 1, slot._dfTestDurObj)
        ah:Show()
    elseif rec.alertSlot then
        rec.alertSlot:Hide()
    end
    return slot
end

local function WirePreviewIndicator(slot, capturedAura, capturedID, spec)
    slot:EnableMouse(true)
    if slot.SetMouseClickEnabled then slot:SetMouseClickEnabled(true) end
    slot:SetScript("OnMouseUp", function(_, button)
        if dragState.isDragging then return end
        if button == "RightButton" then

            if not GetIndicatorLayoutGroup(capturedAura, capturedID) then
                RemoveIndicatorInstance(capturedAura, capturedID)
                DF:AuraDesigner_RefreshPage()



                DF:InvalidateAuraLayout()
                DF:UpdateAllFrames()
                if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end
            end
        elseif button == "LeftButton" then



            local cardKey = "placed:" .. PoolKeyPrefix() .. capturedAura .. "#" .. capturedID
            wipe(expandedCards)
            expandedCards[cardKey] = true
            S.activeTab = "effects"
            DF:AuraDesigner_RefreshPage()
        end
    end)
    slot:RegisterForDrag("LeftButton")
    slot:SetScript("OnDragStart", function()

        if GetIndicatorLayoutGroup(capturedAura, capturedID) then return end
        StartMoveDrag(capturedAura, capturedID, spec)
    end)
end








local DEBUFF_CATEGORY_SAMPLES = {
    boss         = { "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8", -348 },
    role         = { -6343, -113746 },
    priority     = { -980, -34914 },
    crowdControl = { -118, -6770, -5782 },
    dispellable  = { -339, -51514 },
    important        = { -8122 },
    raidInCombat     = { -589 },
    magic            = { -118 },
    curse            = { -980 },
    poison           = { -2818 },
    disease          = { -55095 },
    bleed            = { -1943 },
    nonPlayer        = { "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8" },
    fromPlayer       = { -57724 },
    mine             = { -589 },
    _order = { "boss", "role", "priority", "crowdControl", "dispellable",
               "important", "raidInCombat", "magic", "curse", "poison", "disease", "bleed",
               "nonPlayer", "fromPlayer", "mine" },
}












local function GroupSampleIcons(group, maxDefault)
    local n = max(1, tonumber(group.maxIcons) or maxDefault)
    local icons = {}
    if group.selection then

        local cats = {}
        for _, key in ipairs(DEBUFF_CATEGORY_SAMPLES._order) do
            if group.selection[key] then tinsert(cats, DEBUFF_CATEGORY_SAMPLES[key]) end
        end
        if #cats == 0 then return nil end
        for i = 1, n do
            local samples = cats[(i - 1) % #cats + 1]
            local entry = samples[(floor((i - 1) / #cats) % #samples) + 1]
            if type(entry) == "number" and entry < 0 then
                entry = (C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(-entry)) or 134400
            end
            icons[i] = entry
        end
        return icons
    end
    if group.kind ~= "filter" then return nil end
    local R = DF.FilterRegistry
    if not R then return nil end
    local res = R:ResolveSelection(group.filterSelection, false)
    if res.kind == "all" then return nil end


    local ids, seen = {}, {}
    if res.kind == "include" then
        for id in pairs(res.map) do
            local rec = R.ByID and R.ByID[id]
            local cid = rec and rec.id or id
            if not seen[cid] then seen[cid] = true; tinsert(ids, cid) end
        end
    else
        for _, rec in ipairs(R.Spells) do
            if not res.map[rec.id] then tinsert(ids, rec.id) end
        end
    end
    if #ids == 0 then return nil end
    sort(ids)
    for i = 1, min(n, #ids) do
        local rec = R.ByID and R.ByID[ids[i]]
        if rec then
            local _, icon = R:GetSpellDisplay(rec)
            icons[i] = icon
        else
            icons[i] = (C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(ids[i])) or 134400
        end
    end
    return icons
end











local function DrawGroupPlaceholderSlot(mockFrame, pool, group, wrapDefault, maxDefault, icons)
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    local AC = DF.AuraContainer
    local slot = pool[group.id]
    if not slot then
        slot = CreateFrame("Frame", nil, mockFrame, "BackdropTemplate")



        slot.labelHost = CreateFrame("Frame", nil, slot)
        slot.labelHost:SetAllPoints(slot)
        slot.label = slot.labelHost:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(slot.label, 8, "OUTLINE")
        slot.label:SetPoint("CENTER", 0, 0)
        pool[group.id] = slot
    end
    local iconSize = max(8, tonumber(group.iconSize) or 24)
    local maxIcons = max(1, tonumber(group.maxIcons) or maxDefault)
    local wrap = max(1, tonumber(group.iconsPerRow) or wrapDefault)
    local spacing = tonumber(group.spacing) or 2
    local cols = min(maxIcons, wrap)
    local rows = floor((maxIcons - 1) / wrap) + 1





    slot:SetSize(max(cols * iconSize + (cols - 1) * spacing, 10),
                 max(rows * iconSize + (rows - 1) * spacing, 10))
    ApplyBackdrop(slot, {r = 0.91, g = 0.66, b = 0.25, a = 0.10},
        {r = GUI.Colors.notice.r, g = GUI.Colors.notice.g, b = GUI.Colors.notice.b, a = 0.8})
    slot.label:SetText(group.name)
    slot.label:SetTextColor(GUI.Colors.notice.r, GUI.Colors.notice.g, GUI.Colors.notice.b)
    slot.label:SetWidth(slot:GetWidth() - 4)
    slot.label:SetMaxLines(2)




    local pp = PreviewPixelPerfect(mockFrame)
    local gLayout = Factory and Factory.BuildGroupLayout
        and Factory:BuildGroupLayout(group, wrapDefault) or nil
    if gLayout and AC and AC.PinLayoutBox then
        AC.PinLayoutBox(slot, mockFrame, gLayout, pp)
    end
    slot:SetFrameStrata(mockFrame:GetFrameStrata())
    slot:SetFrameLevel(mockFrame:GetFrameLevel() + 8)


    slot.labelHost:SetFrameLevel(slot:GetFrameLevel() + 15)


















    local cfg, sig
    if icons and Factory and Factory.BuildGroupPreviewConfig and AC and AC.StylePreviewSlot then
        cfg, sig = Factory:BuildGroupPreviewConfig(mockFrame, group)
    end
    local framePool = slot.sampleFrames
    if framePool and slot.sampleSig ~= sig then





        for i = 1, #framePool do
            local f = framePool[i]
            if f.dfBorder and DF.Border then DF.Border:StopAnimation(f.dfBorder) end
            f:Hide()
        end
        framePool = nil
        slot.sampleFrames = nil
    end
    slot.sampleSig = sig
    if not framePool then framePool = {}; slot.sampleFrames = framePool end
    local count = (cfg and icons) and min(#icons, maxIcons) or 0
    if count > 0 then




        local entries = {}
        for i = 1, count do
            entries[i] = { icon = icons[i], duration = 15, stacks = 3 }
        end
        cfg.testEntries = entries
    end










    local flowBox = slot.flowBox
    if not flowBox then
        flowBox = CreateFrame("Frame", nil, slot)
        slot.flowBox = flowBox
    end
    flowBox:SetFrameStrata(mockFrame:GetFrameStrata())
    flowBox:SetFrameLevel(slot:GetFrameLevel() + 1)
    for i = 1, count do
        local f = framePool[i]
        if not f then
            f = CreateFrame("Frame", nil, flowBox)
            framePool[i] = f
        end
        AC.StylePreviewSlot(f, cfg)
        AC.PaintPreviewSlot(f, cfg, i)
        if f.dfIcon then f.dfIcon:SetDesaturated(true) end
        f:Show()
    end
    if count > 0 and gLayout and AC.FlowSlots then
        flowBox:Show()


        AC.FlowSlots(flowBox, mockFrame, framePool, count,
            { layout = gLayout, style = cfg and cfg.style or nil }, pp)
    else
        flowBox:Hide()
    end
    for i = count + 1, #framePool do
        local f = framePool[i]


        if f.dfBorder and DF.Border then DF.Border:StopAnimation(f.dfBorder) end
        f:Hide()
    end

    slot:Show()
    return slot
end



















local function ResolveMemberGroupPlacement(mockFrame, groups, spec, adDB, keyPrefix)
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    local positions, flows, parentOf = {}, {}, {}
    if not (Factory and Factory.MemberGridOffset) then return positions, flows, parentOf end
    local pool = CurrentAuraPool(spec)


    local defs = Factory.ResolveDefaults and Factory.ResolveDefaults(adDB) or nil
    local boxes = mockFrame.dfADMemberGroupBoxes
    if not boxes then boxes = {}; mockFrame.dfADMemberGroupBoxes = boxes end
    for _, group in ipairs(groups) do
        if group.members then
            local total = #group.members








            local groupFlows = group.enabled ~= false
            local packed
            for memberIdx, member in ipairs(group.members) do
                local key = keyPrefix .. member.auraName .. "#" .. member.indicatorID
                local indCfg = GetIndicatorByID(member.auraName, member.indicatorID, pool)
                if groupFlows and MemberPacksInFlow(indCfg) then
                    packed = packed or {}


                    packed[#packed + 1] = { key = key,
                        style = Factory.MemberRecordStyle
                            and Factory:MemberRecordStyle(indCfg, defs, memberIdx) or nil }
                else
                    local size = Factory.MemberSize and Factory:MemberSize(indCfg, defs)
                        or ((indCfg and indCfg.size) or (adDB.defaults and adDB.defaults.iconSize) or 24)
                    local scale = (indCfg and indCfg.scale) or (adDB.defaults and adDB.defaults.iconScale) or 1.0
                    local a, oX, oY = Factory:MemberGridOffset(group, size, scale, memberIdx, total)
                    positions[key] = { anchor = a, offsetX = oX, offsetY = oY }
                end
            end
            local keys = packed




            local boxKey = keyPrefix .. tostring(group.id)
            local box = boxes[boxKey]
            if keys then
                if not box then
                    box = CreateFrame("Frame", nil, mockFrame)
                    boxes[boxKey] = box
                end
                box.dfADGroup = group
                box:SetFrameStrata(mockFrame:GetFrameStrata())
                box:SetFrameLevel(mockFrame:GetFrameLevel() + 8)
                box:Show()
                flows[#flows + 1] = { group = group, box = box, keys = keys }
                for _, m in ipairs(keys) do parentOf[m.key] = box end
            elseif box then
                box:Hide()
            end
        end
    end
    return positions, flows, parentOf
end





local function ApplyMemberGroupFlows(mockFrame, flows)
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    local AC = DF.AuraContainer
    if not (flows and AC and AC.FlowSlots and Factory and Factory.BuildGroupLayout) then return end
    local store = mockFrame.dfADPreviewSlots
    if not store then return end
    local pp = PreviewPixelPerfect(mockFrame)
    for _, f in ipairs(flows) do
        local slots, n = {}, 0
        for _, m in ipairs(f.keys) do
            local rec = store[m.key]
            if rec and rec.slot and rec.slot:IsShown() then
                n = n + 1
                slots[n] = rec.slot





                rec.slot.dfImpRecStyle = m.style





                rec.slot:SetScale(1)
            end
        end
        if n > 0 then
            f.box:Show()





            local recStyles = {}
            for i, m in ipairs(f.keys) do recStyles[i] = { style = m.style } end
            local cfg = Factory.BuildGroupFlowConfig
                and Factory:BuildGroupFlowConfig(mockFrame, f.group, nil, recStyles)
                or { layout = Factory:BuildGroupLayout(f.group) }
            AC.FlowSlots(f.box, mockFrame, slots, n, cfg, pp)
        else
            f.box:Hide()
        end
    end
end


















local function DebugDumpCanvasPins()
    local AC = DF.AuraContainer
    local mockFrame = S.framePreview and S.framePreview.mockFrame
    local o = DF:Out("AD pin check")
    if not (AC and AC.ResolveLayoutPin) then
        o:Line("AuraContainer.ResolveLayoutPin unavailable", "BAD")
        return o:Siblings("adpin")
    end
    if not mockFrame then
        o:Line("the Aura Designer canvas is not built — open it first", "BAD")
        return o:Siblings("adpin")
    end
    local pp = PreviewPixelPerfect(mockFrame)
    local store = mockFrame.dfADPreviewSlots or {}
    local checked, bad, flowed = 0, 0, 0


    local findings = {}
    local function Mismatch(label, point, relPoint, x, y, offCanvas, wPoint, wAnchor, wx, wy)
        findings[#findings + 1] = { ("%s%s"):format(label, offCanvas and "  [anchored off-canvas]" or ""),
            ("  is   %s->%s (%.3f, %.3f)"):format(tostring(point), tostring(relPoint), x or 0, y or 0),
            ("  live %s->%s (%.3f, %.3f)"):format(tostring(wPoint), tostring(wAnchor), wx or 0, wy or 0) }
    end
    o:Field("pixel perfect", pp and true or false)
    for key, rec in pairs(store) do
        local slot = rec and rec.slot
        if slot and slot:IsShown() then
            if slot:GetParent() ~= mockFrame then


                flowed = flowed + 1
            else
                checked = checked + 1
                local lay = rec.layout
                local point, relTo, relPoint, x, y = slot:GetPoint(1)
                if not lay then
                    findings[#findings + 1] = { ("%s  no layout recorded — cannot check"):format(key) }
                else
                    local wPoint, wAnchor, wx, wy = AC.ResolveLayoutPin(mockFrame, lay, pp)
                    if point ~= wPoint or relPoint ~= wAnchor or relTo ~= mockFrame
                       or x ~= wx or y ~= wy then
                        bad = bad + 1
                        Mismatch(key, point, relPoint, x, y, relTo ~= mockFrame, wPoint, wAnchor, wx, wy)
                    end
                end
            end
        end
    end

    local boxes = mockFrame.dfADMemberGroupBoxes or {}
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    for boxKey, box in pairs(boxes) do
        if box:IsShown() and Factory and Factory.BuildGroupLayout then



            local group = box.dfADGroup
            if group then
                checked = checked + 1
                local lay = Factory:BuildGroupLayout(group)
                local point, relTo, relPoint, x, y = box:GetPoint(1)
                local wPoint, wAnchor, wx, wy = AC.ResolveLayoutPin(mockFrame, lay, pp)
                if point ~= wPoint or relPoint ~= wAnchor or relTo ~= mockFrame
                   or x ~= wx or y ~= wy then
                    bad = bad + 1
                    Mismatch("group box " .. tostring(boxKey), point, relPoint, x, y,
                        relTo ~= mockFrame, wPoint, wAnchor, wx, wy)
                end
            end
        end
    end
    if #findings > 0 then
        o:Section("Mismatches", #findings)
        for _, lines in ipairs(findings) do
            for i, text in ipairs(lines) do
                o:Line(text, (i == 1) and "BAD" or nil)
            end
        end
    end
    o:Section("Totals")
    o:Field("checked", checked)
    o:Field("flow-placed (not pinned)", flowed)
    o:Field("mismatched", bad, (bad > 0) and "BAD" or "GOOD")
    o:Siblings("adpin")
end
if DF.AuraDesigner then DF.AuraDesigner.DebugDumpCanvasPins = DebugDumpCanvasPins end

local function RefreshPlacedIndicators()
    ClearPlacedIndicators()
    S.placedCleared = false
    if not S.framePreview then return end

    local mockFrame = S.framePreview.mockFrame
    if not mockFrame then return end

    local adDB = GetAuraDesignerDB()
    local isOther = IsOtherTab()
    local isDebuffs = IsDebuffTab()
    local spec = ResolveSpec()


    if not spec and not (isOther or isDebuffs) then return end

    local auraList = (not isOther and not isDebuffs) and spec and Adapter and Adapter:GetTrackableAuras(spec) or nil
    if not auraList and not (isOther or isDebuffs) then return end


    local infoLookup = {}
    if auraList then
        for _, info in ipairs(auraList) do
            infoLookup[info.name] = info
        end
    end







    local keyPrefix = PoolKeyPrefix()
    local specGroups = isDebuffs and EMPTY_POOL or CurrentLayoutGroups()
    local groupPositions, groupFlows, groupFlowParent =
        ResolveMemberGroupPlacement(mockFrame, specGroups, spec, adDB, keyPrefix)






    do
        local fgPoolKey = isOther and "dfADOtherFilterGroupSlots" or "dfADFilterGroupSlots"
        local fgPool = mockFrame[fgPoolKey]
        if not fgPool then fgPool = {}; mockFrame[fgPoolKey] = fgPool end




        for _, group in ipairs(VisibleLayoutGroups()) do
            if group.kind == "filter" and group.enabled ~= false then
                tinsert(placedIndicators,
                    DrawGroupPlaceholderSlot(mockFrame, fgPool, group, 8, 8,
                        GroupSampleIcons(group, 8)))
            end
        end
    end







    if isDebuffs then
        local dgPool = mockFrame.dfADDebuffGroupSlots
        if not dgPool then dgPool = {}; mockFrame.dfADDebuffGroupSlots = dgPool end
        for _, group in ipairs(DebuffGroupsRead()) do
            if group.enabled ~= false then
                tinsert(placedIndicators,
                    DrawGroupPlaceholderSlot(mockFrame, dgPool, group, 4, 4,
                        GroupSampleIcons(group, 4)))
            end
        end
    end











    local idSpec
    if not isOther then idSpec = spec end
    for auraName, auraCfg in pairs(CurrentAuraPool(spec)) do
        local info = infoLookup[auraName]
        if type(auraCfg) == "table" and (isOther or info or AdHocSpellID(auraName)) and auraCfg.indicators then
            for _, indicator in ipairs(auraCfg.indicators) do



              if indicator.enabled ~= false and PIHShowsMark(indicator.pihSignal) then
                local instanceKey = keyPrefix .. auraName .. "#" .. indicator.id
                local capturedAura = auraName
                local capturedID = indicator.id


                local effectiveConfig = indicator
                local gPos = groupPositions[instanceKey]
                if gPos then
                    effectiveConfig = setmetatable({
                        anchor = gPos.anchor,
                        offsetX = gPos.offsetX,
                        offsetY = gPos.offsetY,
                    }, { __index = indicator })
                end

                local slot = RenderPreviewIndicator(mockFrame, idSpec, auraName, info, indicator,
                    effectiveConfig, instanceKey, groupFlowParent[instanceKey])
                if slot then
                    WirePreviewIndicator(slot, capturedAura, capturedID, idSpec)
                    tinsert(placedIndicators, slot)
                end
              end
            end
        end
    end


    ApplyMemberGroupFlows(mockFrame, groupFlows)
end
P.RefreshPlacedIndicators = RefreshPlacedIndicators







local function GetOrCreatePreviewCustomBorder(mockFrame, key)
    if not mockFrame.dfPreviewCustomBorders then
        mockFrame.dfPreviewCustomBorders = {}
    end
    local pool = mockFrame.dfPreviewCustomBorders
    if pool[key] then return pool[key] end


    pool[key] = DF.Border:New(mockFrame, { frameLevelOffset = 4, layer = "OVERLAY" })
    return pool[key]
end

local function RefreshPreviewEffects(opts)
    if not S.framePreview then return end
    local mockFrame = S.framePreview.mockFrame
    if not mockFrame then return end


    if S.framePreview.borderOverlay then
        DF.Border:Apply(S.framePreview.borderOverlay, { enabled = false })
    end

    if mockFrame.dfPreviewCustomBorders then
        for _, ch in pairs(mockFrame.dfPreviewCustomBorders) do
            DF.Border:Apply(ch, { enabled = false })
        end
    end
    if S.framePreview.healthFill then
        S.framePreview.healthFill:SetVertexColor(0.18, 0.80, 0.44, 0.85)
    end
    if S.framePreview.nameText then
        S.framePreview.nameText:SetTextColor(0.18, 0.80, 0.44, 1)
    end
    if S.framePreview.hpText then
        S.framePreview.hpText:SetTextColor(0.87, 0.87, 0.87, 1)
    end
    mockFrame:SetAlpha(1)



    if S.framePreview.healthBg then
        S.framePreview.healthBg:SetColorTexture(0, 0, 0, 0.4)
    end
    if S.framePreview.missingHealth then
        S.framePreview.missingHealth:SetColorTexture(0, 0, 0, 0.4)
    end














    local sortedAuras = {}
    for auraName, auraCfg in pairs((opts and opts.pool) or CurrentAuraPool()) do
        if type(auraCfg) == "table" then




            local cfg = PIHVisibleRecord(auraCfg)
            sortedAuras[#sortedAuras + 1] = { name = auraName, cfg = cfg, priority = cfg.priority or 5 }
        end
    end
    sort(sortedAuras, function(a, b)
        if a.priority ~= b.priority then return a.priority > b.priority end
        return a.name < b.name
    end)

    local claimed = {}
    for _, entry in ipairs(sortedAuras) do
    local auraName, auraCfg = entry.name, entry.cfg








    if auraCfg.border and auraCfg.border.enabled ~= false and auraCfg.border.ShowBorder ~= false then
        local spec = DF.Border:BuildSpec(auraCfg.border, "")







        if not spec.color then spec.color = { r = 1, g = 1, b = 1, a = 1 } end
        spec.enabled = true
        if auraCfg.border.borderMode == "custom" then
            DF.Border:Apply(GetOrCreatePreviewCustomBorder(mockFrame, auraName), spec)
        elseif not claimed.border and S.framePreview.borderOverlay then
            claimed.border = true
            DF.Border:Apply(S.framePreview.borderOverlay, spec)
        end
    end


    if not claimed.healthbar and auraCfg.healthbar and auraCfg.healthbar.enabled ~= false and S.framePreview.healthFill then
        claimed.healthbar = true
        local clr = auraCfg.healthbar.color or {r = 1, g = 1, b = 1, a = 1}
        local blend = auraCfg.healthbar.blend or 0.5
        if auraCfg.healthbar.mode == "Replace" then
            S.framePreview.healthFill:SetVertexColor(clr.r, clr.g, clr.b, clr.a or 1)
        else



            local effBlend = blend * (clr.a or 1)
            local r = 0.18 * (1 - effBlend) + clr.r * effBlend
            local g = 0.80 * (1 - effBlend) + clr.g * effBlend
            local b = 0.44 * (1 - effBlend) + clr.b * effBlend
            S.framePreview.healthFill:SetVertexColor(r, g, b, 1)


            if auraCfg.healthbar.tintWholeBar and S.framePreview.missingHealth then
                S.framePreview.missingHealth:SetColorTexture(clr.r * effBlend, clr.g * effBlend, clr.b * effBlend, 0.4 + 0.25 * effBlend)
            end
        end
    end



    if not claimed.background and auraCfg.background and auraCfg.background.enabled ~= false and S.framePreview.healthBg then
        claimed.background = true
        local clr = auraCfg.background.color or {r = 1, g = 1, b = 1, a = 1}
        if auraCfg.background.mode == "Replace" then
            local a = clr.a or 1
            S.framePreview.healthBg:SetColorTexture(clr.r, clr.g, clr.b, 0.4 + 0.6 * a)
        else
            local blend = (auraCfg.background.blend or 0.5) * (clr.a or 1)

            S.framePreview.healthBg:SetColorTexture(clr.r * blend, clr.g * blend, clr.b * blend, 0.4 + 0.4 * blend)
        end
    end


    if not claimed.nametext and auraCfg.nametext and auraCfg.nametext.enabled ~= false and S.framePreview.nameText then
        claimed.nametext = true
        local clr = auraCfg.nametext.color or {r = 1, g = 1, b = 1, a = 1}
        S.framePreview.nameText:SetTextColor(clr.r, clr.g, clr.b, clr.a or 1)
    end


    if not claimed.healthtext and auraCfg.healthtext and auraCfg.healthtext.enabled ~= false and S.framePreview.hpText then
        claimed.healthtext = true
        local clr = auraCfg.healthtext.color or {r = 1, g = 1, b = 1, a = 1}
        S.framePreview.hpText:SetTextColor(clr.r, clr.g, clr.b, clr.a or 1)
    end

    end
end
P.RefreshPreviewEffects = RefreshPreviewEffects








S.RefreshPreviewLightweight = function()
    if not S.framePreview or not S.framePreview.mockFrame then return end
    local mockFrame = S.framePreview.mockFrame

    local adDB = GetAuraDesignerDB()
    local isOther = IsOtherTab()
    local isDebuffs = IsDebuffTab()
    local spec = ResolveSpec()
    if not spec and not (isOther or isDebuffs) then return end









    local keyPrefix = PoolKeyPrefix()
    local specGroups2 = isDebuffs and EMPTY_POOL or CurrentLayoutGroups()
    local groupPositions, groupFlows, groupFlowParent =
        ResolveMemberGroupPlacement(mockFrame, specGroups2, spec, adDB, keyPrefix)






    local idSpec
    if not isOther then idSpec = spec end
    for auraName, auraCfg in pairs(CurrentAuraPool(spec)) do
        if type(auraCfg) == "table" and auraCfg.indicators then
            for _, indicator in ipairs(auraCfg.indicators) do






              if indicator.enabled ~= false and PIHShowsMark(indicator.pihSignal) then
                local instanceKey = keyPrefix .. auraName .. "#" .. indicator.id


                local effectiveConfig = indicator
                local gPos = groupPositions[instanceKey]
                if gPos then
                    effectiveConfig = setmetatable({
                        anchor = gPos.anchor, offsetX = gPos.offsetX, offsetY = gPos.offsetY,
                    }, { __index = indicator })
                end



                local infoLW = nil
                if not isOther and Adapter and Adapter.GetTrackableAuras then
                    for _, ti in ipairs(Adapter:GetTrackableAuras(spec)) do
                        if ti.name == auraName then infoLW = ti; break end
                    end
                end
                local slot = RenderPreviewIndicator(mockFrame, idSpec, auraName, infoLW, indicator,
                    effectiveConfig, instanceKey, groupFlowParent[instanceKey])
                if slot then
                    WirePreviewIndicator(slot, auraName, indicator.id, idSpec)
                end
              end
            end
        end
    end


    ApplyMemberGroupFlows(mockFrame, groupFlows)


    RefreshPreviewEffects()
end