







local DF = DandersFrames
local L = DF.L
local GUI = DF.GUI
local Adapter = DF.AuraDesigner.Adapter
local S = DF.AuraDesigner._uiState
local P = DF.AuraDesigner._priv
local C_TEXT_DIM = GUI.Colors.textDim


local C_NOTICE = GUI.Colors.notice
local OPTS = P.OPTS
local ResolveSpec = P.ResolveSpec
local IsOtherTab = P.IsOtherTab
local CurrentAuraPool = P.CurrentAuraPool
local OtherPoolDisplayName = P.OtherPoolDisplayName
local CopyIndicatorAppearance = P.CopyIndicatorAppearance
local RefreshLiveFramesThrottled = P.RefreshLiveFramesThrottled
local AddExpiryAlertControls = P.AddExpiryAlertControls
local AddPandemicControls = P.AddPandemicControls
local AddDurationColorsLink = P.AddDurationColorsLink
local CreateProxy = P.CreateProxy






local function CountTypeColorConfigs(typeKey)
    local n = 0
    local adDB = P.GetAuraDesignerDB()
    if not adDB then return 0 end
    local spec = ResolveSpec()
    local function countPool(pool)
        if not pool then return end
        for _, auraCfg in pairs(pool) do
            local c = (type(auraCfg) == "table") and auraCfg[typeKey]
            if c and c.enabled ~= false and c.color then n = n + 1 end
        end
    end
    countPool(spec and P.GetSpecAuras(spec))
    countPool(adDB.otherAuras and P.GetOtherAuras())
    return n
end









local function ADStructuralRedraw(host)
    DF:AuraDesigner_RefreshPage()
end
P.ADStructuralRedraw = ADStructuralRedraw








local function ADCardSection(parent, header, width, kind, collapseKey)
    local section = GUI:CreateCollapsibleSection(parent, header, true, width, {
        card = true, collapseKey = collapseKey, kind = kind,
    })
    section.Toggle = function(self)
        self:SetExpanded(not self.expanded)
        ADStructuralRedraw(parent)
    end
    local body = GUI:CreateSettingsGroup(parent, width, { chromeless = true })
    section:RegisterChild(body)
    if not section.expanded then body:Hide() end
    return section, body
end



local function ADCardFinish(body)
    if GUI.StampFullRows then
        GUI.StampFullRows(body)
        GUI.QuietLabels(body)
        GUI.WireTwoTrack(body)
    end
    return body:LayoutChildren()
end
P.ADCardSection = ADCardSection
P.ADCardFinish = ADCardFinish














local function AddPandemicColor(g, parent, proxy, RPL)
    local AC = DF.AuraContainer
    if not (AC and AC.HasPandemic and AC.HasPandemic()) then return end
    local cb = GUI:CreateCheckbox(parent, L["Different color in pandemic window"], proxy, "pandemicColorEnabled", function()


        DF.AuraDesigner.Engine:ForceRefreshAllFrames()
        ADStructuralRedraw(parent)
    end)
    cb.hideOn = function() return proxy.showWhenMissing and true or false end
    cb.tooltip = L["Switches to a second color while the buff is inside its refresh window — the moment when recasting wastes none of the remaining time. The game sets this window per spell, so there is no threshold to choose. Buffs you cannot refresh never have one."]
    g:AddWidget(cb, 28)

    local pick = GUI:CreateColorPicker(parent, L["Pandemic Color"], proxy, "pandemicColor", true, RPL, RPL, true)
    pick.hideOn = function()
        return (proxy.showWhenMissing or not proxy.pandemicColorEnabled) and true or false
    end
    g:AddWidget(pick, 28)
end









local function BuildTypeContent(parent, typeKey, auraName, width, optProxy, yOffset, layoutGroup, indicatorID)
    local proxy = optProxy or CreateProxy(auraName, typeKey)
    local contentWidth = width or 248



    local widgets = {}
    local startY = 10 + (yOffset or 0)
    local totalHeight = startY






    local swmCheck, wholeBarCheck, swmGroup, durColorByTimeCtl










    local function GateSWM(cb)
        if not cb then return end





        if proxy and proxy.pihSignal then
            cb:SetEnabled(false)
            cb.tooltip = L["Not available on a Power Infusion Helper signal."]
            return
        end
        if not (auraName and P.GetEffectConditionGroups) then return end
        local groups = P.GetEffectConditionGroups(auraName, typeKey)
        if groups and #groups > 1 then
            cb:SetEnabled(false)
            cb.tooltip = L["Not available while this effect has more than one condition group."]
        end
    end












    local pihNoStacks = (proxy and proxy.pihSignal) and true or false

    local function AddWidget(widget, height)
        widget:SetPoint("TOPLEFT", parent, "TOPLEFT", 5, -totalHeight)
        if widget.SetWidth then widget:SetWidth(contentWidth - 10) end
        tinsert(widgets, { widget = widget, height = height or 30 })
        totalHeight = totalHeight + (height or 30)
    end










    parent.dfAD_ReflowWidgets = function()
        local y = startY
        for _, entry in ipairs(widgets) do
            local w = entry.widget
            local h
            if w.isCard then

                h = w.layoutHeight or entry.height
            elseif w.calculatedHeight then

                h = w.calculatedHeight
            else
                h = entry.height
            end
            w:ClearAllPoints()
            w:SetPoint("TOPLEFT", parent, "TOPLEFT", 5, -y)
            y = y + h
        end
        parent:SetHeight(y)
    end






    local SECTION_KIND = {
        [L["Position"]] = "position", [L["Appearance"]] = "appearance",
        [L["Border"]] = "border", [L["Duration Text"]] = "text", [L["Stack Count"]] = "text",
        [L["Expiration"]] = "timer", [L["Pandemic"]] = "effects", [L["Duration Bar"]] = "timer",
        [L["Show When Missing"]] = "visibility", [L["Tracked IDs"]] = "filters",
        [L["Size & Orientation"]] = "size", [L["Sound Alert"]] = "notifications",
        [L["Buff Dropped"]] = "notifications", [L["Stack Gained"]] = "notifications",
        [L["Power Infusion Helper"]] = "important",
    }
    local function AddGroup(header, buildFn, showSummary)
        local section, group = ADCardSection(parent, header, contentWidth - 10,
            SECTION_KIND[header], "adSection:" .. header)
        AddWidget(section, section.layoutHeight)
        if section.expanded then
            buildFn(group)
            AddWidget(group, ADCardFinish(group))
        end

        if header == L["Show When Missing"] then swmGroup = group end
        return group, section
    end



    if indicatorID and (typeKey == "icon" or typeKey == "square" or typeKey == "bar") then
        local function BuildCopyFrom()
            local copyContainer = CreateFrame("Frame", nil, parent)
            copyContainer:SetHeight(36)

            local copyLabel = copyContainer:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(copyLabel, 8, "")
            copyLabel:SetPoint("TOPLEFT", 1, -1)
            copyLabel:SetText(L["COPY APPEARANCE FROM"])
            copyLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

            local capturedAuraName = auraName
            local capturedIndicatorID = indicatorID
            local capturedTypeKey = typeKey







            local copySources = {}
            local function BuildCopyFromOptions()
                wipe(copySources)
                local isOther = IsOtherTab()
                local spec = (not isOther) and ResolveSpec() or nil
                local trackable = spec and Adapter and Adapter:GetTrackableAuras(spec)
                local displayNames = {}
                if trackable then
                    for _, info in ipairs(trackable) do
                        displayNames[info.name] = info.display
                    end
                end




                local sources = {}
                for srcAura, auraCfg in pairs(CurrentAuraPool(spec)) do
                    if type(auraCfg) == "table" and auraCfg.indicators then
                        for _, ind in ipairs(auraCfg.indicators) do
                            if ind.type == capturedTypeKey then

                                if not (srcAura == capturedAuraName and ind.id == capturedIndicatorID) then
                                    tinsert(sources, {
                                        auraName = srcAura,
                                        displayName = isOther and OtherPoolDisplayName(srcAura)
                                            or displayNames[srcAura] or srcAura,
                                        indicatorID = ind.id,
                                    })
                                end
                            end
                        end
                    end
                end
                sort(sources, function(a, b) return a.displayName < b.displayName end)

                local options = { _order = {} }
                for i, src in ipairs(sources) do
                    local key = "src" .. i
                    copySources[key] = src
                    options[key] = { text = src.displayName }
                    options._order[i] = key
                end
                return options
            end

            local copyDrop = GUI:CreateDropdown(
                copyContainer, "", BuildCopyFromOptions(),
                nil, nil, nil,
                function() return L["Select indicator..."] end,
                function(key)
                    local src = copySources[key]
                    if src then
                        CopyIndicatorAppearance(src.auraName, src.indicatorID, capturedAuraName, capturedIndicatorID)
                        ADStructuralRedraw(parent)
                    end
                end,
                { inline = true, optionsFunc = BuildCopyFromOptions }
            )
            copyDrop:SetPoint("TOPLEFT", 0, -12)
            copyDrop:SetPoint("RIGHT", copyContainer, "RIGHT", 0, 0)
            copyDrop:SetHeight(20)

            AddWidget(copyContainer, 38)
        end
        BuildCopyFrom()
    end


    local function RPL() if S.RefreshPreviewLightweight then S.RefreshPreviewLightweight() end RefreshLiveFramesThrottled() end





























    local isPlacedType = indicatorID and
        (typeKey == "icon" or typeKey == "square" or typeKey == "bar")
    local isFrameEffectType = typeKey == "healthbar" or typeKey == "background"
        or typeKey == "border" or typeKey == "nametext" or typeKey == "healthtext"
        or typeKey == "sound"
    if isPlacedType or isFrameEffectType then
        local indRec, idList
        local pool = CurrentAuraPool()
        local auraCfg = pool and pool[auraName]
        if isPlacedType then
            if type(auraCfg) == "table" and auraCfg.indicators then
                for _, x in ipairs(auraCfg.indicators) do
                    if x.id == indicatorID then indRec = x; break end
                end
            end
        else
            local typeCfg = type(auraCfg) == "table" and auraCfg[typeKey]
            if type(typeCfg) == "table"
                and not (type(typeCfg.triggers) == "table" and #typeCfg.triggers > 0)
                and type(typeCfg.conditions) ~= "table" then
                indRec = typeCfg
            end
        end



        if indRec then
            local specForIDs = (not IsOtherTab()) and ResolveSpec() or nil
            idList = Adapter and Adapter.GetAuraSpellIDs and Adapter:GetAuraSpellIDs(specForIDs, auraName)
            if not idList then
                local f = DF:BuildADIdentityFilters(specForIDs, auraName)
                local map = f and f.includeSpellIDs
                if map then
                    idList = {}
                    for id in pairs(map) do idList[#idList + 1] = id end
                    table.sort(idList)
                end
            end
        end
        if indRec and idList and #idList > 1 then
            AddGroup(L["Tracked IDs"], function(g)
                local note = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                note:SetWordWrap(true)
                note:SetWidth(contentWidth - 30)
                g:AddWidget(note, 30)















                local function LiveCount()
                    local muted, n = indRec.mutedSpellIDs, 0
                    for _, id in ipairs(idList) do
                        if not (muted and muted[id]) then n = n + 1 end
                    end
                    return n
                end






                local function UpdateNote()
                    local live = LiveCount()
                    if live == 0 then
                        note:SetTextColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b, 1)
                        note:SetText(L["Nothing ticked — this indicator will not show."])
                    else
                        note:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 1)
                        note:SetText(format(L["Showing %d of %d effects. Untick any you don't want this indicator to show."],
                            live, #idList))
                    end
                end
                UpdateNote()

                for _, id in ipairs(idList) do
                    local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)










                    local tex = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id)
                    local iconStr = tex and ("|T" .. tex .. ":14:14:0:0:64:64:5:59:5:59|t ") or ""
                    local label = iconStr ..
                        ((name and (name .. "  |cff808080" .. id .. "|r")) or tostring(id))
                    local cb
                    cb = GUI:CreateCheckbox(parent, label, nil, nil, nil,



                        function()
                            local muted = indRec.mutedSpellIDs
                            return not (muted and muted[id])
                        end,




                        function(checked)






                            local wasZero = (LiveCount() == 0)
                            if checked then
                                local muted = indRec.mutedSpellIDs
                                if muted then
                                    muted[id] = nil


                                    if not next(muted) then indRec.mutedSpellIDs = nil end
                                end
                            else
                                indRec.mutedSpellIDs = indRec.mutedSpellIDs or {}
                                indRec.mutedSpellIDs[id] = true
                            end
                            UpdateNote()





                            if isPlacedType and P.RefreshPlacedIndicators then P.RefreshPlacedIndicators() end
                            RefreshLiveFramesThrottled()
                            if (LiveCount() == 0) ~= wasZero and S.SwitchTab then
                                S.SwitchTab("effects")
                            end
                        end)




                    cb.tooltipSpellID = id
                    cb.tooltipSpellFallback = name or tostring(id)
                    g:AddWidget(cb, 28)
                end
            end)
        end
    end











    local function AddDurationBarGroup()
        AddGroup(L["Duration Bar"], function(g)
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
            g:AddWidget(GUI:CreateCheckbox(parent, L["Enable Duration Bar"], proxy, "durationBarEnabled", UpdateBarGrey), 28)
            local function barChild(widget, h) g:AddWidget(widget, h); dbWidgets[#dbWidgets + 1] = widget; return widget end
            barChild(GUI:CreateDropdown(parent, L["Position"], { BOTTOM = L["Bottom"], TOP = L["Top"] }, proxy, "durationBarPosition"), 54)
            barChild(GUI:CreateSlider(parent, L["Height"], 1, 12, 1, proxy, "durationBarHeight"), 54)
            barChild(GUI:CreateSlider(parent, L["Gap"], 0, 10, 1, proxy, "durationBarGap"), 54)
            barChild(GUI:CreateDropdown(parent, L["Color Mode"],
                DF:GetDurationBarColorModes(),
                proxy, "durationBarColorMode", UpdateBarGrey), 54)


            local texW = barChild(GUI:CreateTextureDropdown(parent, L["Bar Texture"], proxy, "durationBarTexture"), 54)
            local colW = barChild(GUI:CreateColorPicker(parent, L["Bar Color"], proxy, "durationBarColor", true, RPL, RPL, true), 28)
            curveGated[texW] = true; curveGated[colW] = true
            barChild(GUI:CreateColorPicker(parent, L["Background Color"], proxy, "durationBarBGColor", true, RPL, RPL, true), 28)
            barChild(GUI:CreateCheckbox(parent, L["Reverse Fill"], proxy, "durationBarReverseFill"), 28)
            UpdateBarGrey()
        end)
    end

    if typeKey == "icon" then











































        if pihNoStacks then
            local pihRec
            do
                local pool = CurrentAuraPool()
                local auraCfg = pool and pool[auraName]
                for _, x in ipairs((type(auraCfg) == "table" and auraCfg.indicators) or {}) do
                    if x.id == indicatorID then pihRec = x; break end
                end
            end
            if pihRec then
                AddGroup(L["Power Infusion Helper"], function(g)



                    local artCb = GUI:CreateCheckbox(parent,
                        L["Show the triggering cooldown's icon"], nil, nil,
                        function() if RPL then RPL() end end,
                        function() return pihRec.staticSpellID == nil end,
                        function(v) P.PIH_SetIconShowsAura(pihRec, v) end)
                    artCb.tooltip = L["Off: the Power Infusion icon, on everyone worth infusing. On: the buff they actually used — one of them, if several are up at once."]
                    g:AddWidget(artCb, 28)













                    for _, d in ipairs({
                        { key = "cooldowns", label = L["Class Cooldowns"] },
                        { key = "trinkets",  label = L["Trinkets"] },
                        { key = "potions",   label = L["Potions"] },
                        { key = "racials",   label = L["Racials"] },
                    }) do
                        local key = d.key
                        local cb = GUI:CreateCheckbox(parent, d.label, nil, nil,
                            function() if RPL then RPL() end end,
                            function() return P.PIH_IconSourceOn(pihRec, key) end,
                            function(v) P.PIH_SetIconSourceOn(pihRec, key, v) end)
                        if not P.PIH_IconSourceAvailable(key) then
                            if cb.SetEnabled then cb:SetEnabled(false) end
                            cb.tooltip = L["Switch this on under Triggers first — the helper is not watching it."]
                        end
                        g:AddWidget(cb, 28)
                    end
                    g:AddWidget(GUI:CreateNote(parent,
                        L["This icon only. It can show less than the Triggers tab watches, never more."]), 34)
                end)
            end
        end

        AddGroup(L["Show When Missing"], function(g)
            local desatCb
            local function UpdateDesatState()
                if not desatCb then return end
                if proxy.showWhenMissing then
                    desatCb:SetAlpha(1)
                    desatCb:EnableMouse(true)
                else
                    desatCb:SetAlpha(0.4)
                    desatCb:EnableMouse(false)
                end
            end
            g:AddWidget(GUI:CreateCheckbox(parent, L["Show When Missing"], proxy, "showWhenMissing", function()
                UpdateDesatState()
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end), 28)
            desatCb = GUI:CreateCheckbox(parent, L["Desaturate When Missing"], proxy, "missingDesaturate", function()
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end)
            g:AddWidget(desatCb, 28)
            UpdateDesatState()
        end)

        AddGroup(L["Position"], function(g)
            if layoutGroup then
                local groupNote = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                groupNote:SetTextColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b, 0.8)
                groupNote:SetText(format(L["Position managed by: %s"], layoutGroup.name or L["Layout Group"]))
                g:AddWidget(groupNote, 18)
            else
                g:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "anchor", function() ADStructuralRedraw(parent) end), 54)
                g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "offsetX"), 54)
                g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "offsetY"), 54)
            end
        end)

        AddGroup(L["Appearance"], function(g)
            g:AddWidget(GUI:CreateSlider(parent, L["Size"], 8, 64, 1, proxy, "size"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Scale"], 0.5, 3.0, 0.05, proxy, "scale"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Alpha"], 0, 1, 0.05, proxy, "alpha"), 54)
            g:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, proxy, "frameLevel")), 54)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Cooldown Swipe"], proxy, "hideSwipe"), 28)





            g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Icon (Text Only)"], proxy, "hideIcon", function()
                ADStructuralRedraw(parent)
            end), 28)
        end)











        if not proxy.hideIcon then
        AddGroup(L["Border"], function(g)
            GUI:CreateBorderControls(g, proxy, "", {
                parent  = parent,
                include = {
                    inset = true, offset = true, blendMode = true,
                    gradient = true, shadow = true, alpha = true,
                    animate = true,
                },
                animIntroInert = true,














                fullUpdate    = RPL,
                lightUpdate   = RPL,
                lightColors   = RPL,










                refreshStates = function()
                    g:LayoutChildren()
                    if parent.dfAD_ReflowWidgets then
                        parent.dfAD_ReflowWidgets()
                    end
                end,
                sizeMin = 1, sizeMax = 5, sizeStep = 1,
            })
        end)
        end






        AddGroup(L["Duration Text"], function(g)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Show Duration"], proxy, "showDuration"), 28)




            local UpdateHideAboveState
            GUI:CreateDurationFormatControls(parent, g, {

                NUMBER = L["Standard"], SHORT = L["Units"], TIMER = L["Timer"], PERCENT = L["Percent"],
                _order = { "NUMBER", "SHORT", "TIMER", "PERCENT" },
            }, proxy, "durationFormat", function() if UpdateHideAboveState then UpdateHideAboveState() end end)
            g:AddWidget(GUI:CreateFontDropdown(parent, L["Duration Font"], proxy, "durationFont"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Duration Scale"], 0.5, 2.0, 0.1, proxy, "durationScale"), 54)
            g:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], proxy, "durationOutline"), 54)
            g:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], proxy, "durationOutline"), 28)
            g:AddWidget(GUI:CreateDropdown(parent, L["Duration Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "durationAnchor"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "durationX"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "durationY"), 54)
            durColorByTimeCtl = GUI:CreateCheckbox(parent, L["Color by Time Remaining"], proxy, "durationColorByTime")
            g:AddWidget(durColorByTimeCtl, 28)
            AddDurationColorsLink(g, parent)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Duration Text Color"], proxy, "durationColor", true, RPL, RPL, true), 28)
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
            hideAboveCheck = GUI:CreateCheckbox(parent, L["Hide Duration Above Threshold"], proxy, "durationHideAboveEnabled", UpdateHideAboveState)
            g:AddWidget(hideAboveCheck, 28)
            hideAboveSlider = GUI:CreateSlider(parent, L["Hide Above (seconds)"], 1, 60, 1, proxy, "durationHideAboveThreshold")
            g:AddWidget(hideAboveSlider, 54)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Duration on Permanent Auras"], proxy, "durationHideOnPermanent"), 28)
            UpdateHideAboveState()
        end)



        if not pihNoStacks then
        AddGroup(L["Stack Count"], function(g)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Show Stacks"], proxy, "showStacks"), 28)
            g:AddWidget(GUI:CreateFontDropdown(parent, L["Stack Font"], proxy, "stackFont"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Stack Scale"], 0.5, 2.0, 0.1, proxy, "stackScale"), 54)
            g:AddWidget(GUI:CreateOutlineDropdown(parent, L["Stack Outline"], proxy, "stackOutline"), 54)
            g:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], proxy, "stackOutline"), 28)
            g:AddWidget(GUI:CreateDropdown(parent, L["Stack Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "stackAnchor"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "stackX"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "stackY"), 54)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Stack Text Color"], proxy, "stackColor", true, RPL, RPL, true), 28)
        end)
        end



        AddDurationBarGroup()





        AddGroup(L["Expiration"], function(g)
            AddExpiryAlertControls(g, parent, proxy)
        end)
        AddGroup(L["Pandemic"], function(g)
            AddPandemicControls(g, parent, proxy, auraName)
        end)

    elseif typeKey == "square" then





        AddGroup(L["Show When Missing"], function(g)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Show When Missing"], proxy, "showWhenMissing", function()
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end), 28)
        end)

        AddGroup(L["Position"], function(g)
            if layoutGroup then
                local groupNote = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                groupNote:SetTextColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b, 0.8)
                groupNote:SetText(format(L["Position managed by: %s"], layoutGroup.name or L["Layout Group"]))
                g:AddWidget(groupNote, 18)
            else
                g:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "anchor", function() ADStructuralRedraw(parent) end), 54)
                g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "offsetX"), 54)
                g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "offsetY"), 54)
            end
        end)

        AddGroup(L["Appearance"], function(g)
            g:AddWidget(GUI:CreateSlider(parent, L["Size"], 8, 64, 1, proxy, "size"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Scale"], 0.5, 3.0, 0.05, proxy, "scale"), 54)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Color"], proxy, "color", true, RPL, RPL, true), 28)
            g:AddWidget(GUI:CreateSlider(parent, L["Alpha"], 0, 1, 0.05, proxy, "alpha"), 54)
            g:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, proxy, "frameLevel")), 54)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Cooldown Swipe"], proxy, "hideSwipe"), 28)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Icon (Text Only)"], proxy, "hideIcon"), 28)
        end)



        AddGroup(L["Border"], function(g)
            GUI:CreateBorderControls(g, proxy, "", {
                parent  = parent,
                include = {
                    inset = true, offset = true, blendMode = true,
                    gradient = true, shadow = true, alpha = true,
                    animate = true,
                },
                animIntroInert = true,
                fullUpdate    = RPL,
                lightUpdate   = RPL,
                lightColors   = RPL,
                refreshStates = function()
                    g:LayoutChildren()
                    if parent.dfAD_ReflowWidgets then
                        parent.dfAD_ReflowWidgets()
                    end
                end,
                sizeMin = 1, sizeMax = 5, sizeStep = 1,
            })
        end)







        AddGroup(L["Duration Text"], function(g)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Show Duration"], proxy, "showDuration"), 28)

            local UpdateHideAboveState
            GUI:CreateDurationFormatControls(parent, g, {

                NUMBER = L["Standard"], SHORT = L["Units"], TIMER = L["Timer"], PERCENT = L["Percent"],
                _order = { "NUMBER", "SHORT", "TIMER", "PERCENT" },
            }, proxy, "durationFormat", function() if UpdateHideAboveState then UpdateHideAboveState() end end)
            g:AddWidget(GUI:CreateFontDropdown(parent, L["Duration Font"], proxy, "durationFont"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Duration Scale"], 0.5, 2.0, 0.1, proxy, "durationScale"), 54)
            g:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], proxy, "durationOutline"), 54)
            g:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], proxy, "durationOutline"), 28)
            g:AddWidget(GUI:CreateDropdown(parent, L["Duration Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "durationAnchor"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "durationX"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "durationY"), 54)
            durColorByTimeCtl = GUI:CreateCheckbox(parent, L["Color by Time Remaining"], proxy, "durationColorByTime")
            g:AddWidget(durColorByTimeCtl, 28)
            AddDurationColorsLink(g, parent)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Duration Text Color"], proxy, "durationColor", true, RPL, RPL, true), 28)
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
            hideAboveCheck = GUI:CreateCheckbox(parent, L["Hide Duration Above Threshold"], proxy, "durationHideAboveEnabled", UpdateHideAboveState)
            g:AddWidget(hideAboveCheck, 28)
            hideAboveSlider = GUI:CreateSlider(parent, L["Hide Above (seconds)"], 1, 60, 1, proxy, "durationHideAboveThreshold")
            g:AddWidget(hideAboveSlider, 54)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Duration on Permanent Auras"], proxy, "durationHideOnPermanent"), 28)
            UpdateHideAboveState()
        end)


        if not pihNoStacks then
        AddGroup(L["Stack Count"], function(g)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Show Stacks"], proxy, "showStacks"), 28)
            g:AddWidget(GUI:CreateFontDropdown(parent, L["Stack Font"], proxy, "stackFont"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Stack Scale"], 0.5, 2.0, 0.1, proxy, "stackScale"), 54)
            g:AddWidget(GUI:CreateOutlineDropdown(parent, L["Stack Outline"], proxy, "stackOutline"), 54)
            g:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], proxy, "stackOutline"), 28)
            g:AddWidget(GUI:CreateDropdown(parent, L["Stack Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "stackAnchor"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "stackX"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "stackY"), 54)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Stack Text Color"], proxy, "stackColor", true, RPL, RPL, true), 28)
        end)
        end

        AddDurationBarGroup()


        AddGroup(L["Expiration"], function(g)
            AddExpiryAlertControls(g, parent, proxy)
        end)
        AddGroup(L["Pandemic"], function(g)
            AddPandemicControls(g, parent, proxy, auraName)
        end)

    elseif typeKey == "bar" then

        AddGroup(L["Position"], function(g)
            if layoutGroup then
                local groupNote = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                groupNote:SetTextColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b, 0.8)
                groupNote:SetText(format(L["Position managed by: %s"], layoutGroup.name or L["Layout Group"]))
                g:AddWidget(groupNote, 18)
            else
                g:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "anchor", function() ADStructuralRedraw(parent) end), 54)
                g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "offsetX"), 54)
                g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "offsetY"), 54)
            end
        end)

        AddGroup(L["Size & Orientation"], function(g)
            g:AddWidget(GUI:CreateDropdown(parent, L["Orientation"], OPTS.BAR_ORIENT_OPTIONS, proxy, "orientation", function()
                local w = proxy.width
                local h = proxy.height
                proxy.width = h
                proxy.height = w
                local mw = proxy.matchFrameWidth
                local mh = proxy.matchFrameHeight
                proxy.matchFrameWidth = mh
                proxy.matchFrameHeight = mw
                ADStructuralRedraw(parent)
            end), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Width"], 0, 200, 1, proxy, "width"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Height"], 1, 30, 1, proxy, "height"), 54)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Match Frame Width"], proxy, "matchFrameWidth"), 28)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Match Frame Height"], proxy, "matchFrameHeight"), 28)





            local matchInset = g:AddWidget(GUI:CreateSlider(parent, L["Inset"], -20, 20, 1, proxy, "matchInset"), 54)
            matchInset.disableOn = function()
                local mw = proxy.matchFrameWidth; if mw == nil then mw = true end
                return not (mw or proxy.matchFrameHeight)
            end
            matchInset.tooltip = L["Trims the matched size on every side. Use it to clear an Aura Designer border indicator, which the frame's own border inset does not know about. Negative values push the bar back out past the health bar's edge."]
        end)




        local colorModeDrop
        local texColorsGroup, texColorsSection = AddGroup(L["Appearance"], function(g)



            local curveGated = {}
            local function UpdateColorModeGrey()
                local curve = DF:IsDurationBarCurveMode(proxy.barColorMode)
                for w in pairs(curveGated) do if w.SetEnabled then w:SetEnabled(not curve) end end
            end
            colorModeDrop = g:AddWidget(GUI:CreateDropdown(parent, L["Color Mode"],
                DF:GetDurationBarColorModes(), proxy, "barColorMode", UpdateColorModeGrey), 54)
            local texW = g:AddWidget(GUI:CreateTextureDropdown(parent, L["Bar Texture"], proxy, "texture"), 54)
            local colW = g:AddWidget(GUI:CreateColorPicker(parent, L["Fill Color"], proxy, "fillColor", true, RPL, RPL, true), 28)
            curveGated[texW] = true; curveGated[colW] = true
            g:AddWidget(GUI:CreateColorPicker(parent, L["Background Color"], proxy, "bgColor", true, RPL, RPL, true), 28)
            g:AddWidget(GUI:CreateSlider(parent, L["Alpha"], 0, 1, 0.05, proxy, "alpha"), 54)
            g:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, proxy, "frameLevel")), 54)
            UpdateColorModeGrey()
        end)




        AddGroup(L["Border"], function(g)
            GUI:CreateBorderControls(g, proxy, "", {
                parent  = parent,
                include = {
                    inset = true, blendMode = true, gradient = true,
                    shadow = true, alpha = true,
                    animate = true,
                },
                animIntroInert = true,
                fullUpdate    = RPL,
                lightUpdate   = RPL,
                lightColors   = RPL,
                refreshStates = function()
                    g:LayoutChildren()
                    if parent.dfAD_ReflowWidgets then
                        parent.dfAD_ReflowWidgets()
                    end
                end,
                sizeMin = 1, sizeMax = 5, sizeStep = 1,
            })
        end)

        AddGroup(L["Duration Text"], function(g)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Show Duration"], proxy, "showDuration"), 28)



            local UpdateHideAboveState
            GUI:CreateDurationFormatControls(parent, g, {



                NUMBER = L["Standard"], SHORT = L["Units"], TIMER = L["Timer"],
                FULL = L["Full"],
                PERCENT = L["Percent"], SECONDS_PERCENT = L["Units + %"],
                _order = { "NUMBER", "SHORT", "TIMER", "FULL", "PERCENT", "SECONDS_PERCENT" },
            }, proxy, "durationFormat", function() if UpdateHideAboveState then UpdateHideAboveState() end end)
            g:AddWidget(GUI:CreateFontDropdown(parent, L["Duration Font"], proxy, "durationFont"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Duration Scale"], 0.5, 2.0, 0.1, proxy, "durationScale"), 54)
            g:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], proxy, "durationOutline"), 54)
            g:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], proxy, "durationOutline"), 28)
            g:AddWidget(GUI:CreateDropdown(parent, L["Duration Anchor"], OPTS.ANCHOR_OPTIONS, proxy, "durationAnchor"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, proxy, "durationX"), 54)
            g:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, proxy, "durationY"), 54)
            durColorByTimeCtl = GUI:CreateCheckbox(parent, L["Color by Time Remaining"], proxy, "durationColorByTime")
            g:AddWidget(durColorByTimeCtl, 28)
            AddDurationColorsLink(g, parent)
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
            hideAboveCheck = GUI:CreateCheckbox(parent, L["Hide Duration Above Threshold"], proxy, "durationHideAboveEnabled", UpdateHideAboveState)
            g:AddWidget(hideAboveCheck, 28)
            hideAboveSlider = GUI:CreateSlider(parent, L["Hide Above (seconds)"], 1, 60, 1, proxy, "durationHideAboveThreshold")
            g:AddWidget(hideAboveSlider, 54)
            g:AddWidget(GUI:CreateCheckbox(parent, L["Hide Duration on Permanent Auras"], proxy, "durationHideOnPermanent"), 28)
            UpdateHideAboveState()
        end)






        AddGroup(L["Expiration"], function(g)




            local function scrollToTexColors()
                if not (S.tabScrollFrame and texColorsGroup and texColorsGroup.GetTop) then return end
                local sfTop, gTop = S.tabScrollFrame:GetTop(), texColorsGroup:GetTop()
                if not (sfTop and gTop) then return end
                local target = S.tabScrollFrame:GetVerticalScroll() + (sfTop - gTop) - 8
                local maxS = S.tabScrollFrame:GetVerticalScrollRange() or 0
                S.tabScrollFrame:SetVerticalScroll(math.max(0, math.min(maxS, target)))
            end
            local function jumpToColorMode()
                GUI:LinkToSetting({ widget = colorModeDrop or texColorsGroup, scrollTo = scrollToTexColors,
                    flash = { border = true } })
            end

            S.adJumpToColorMode = jumpToColorMode
            local link = format("|cffffffff|HdfADScroll:texcolors|h%s|h|r", L["Color Mode"])


            local innerW = GUI:GroupInnerWidth(g)
            local note = GUI:CreateLink(parent, format(L["For expiry colour, set the %s in Appearance."], link), {
                width = innerW,
                onLinkClick = function()



                    if texColorsSection and not texColorsSection.expanded then
                        texColorsSection:SetExpanded(true)
                        ADStructuralRedraw(parent)
                        C_Timer.After(0, function()
                            if S.adJumpToColorMode then S.adJumpToColorMode() end
                        end)
                        return
                    end



                    jumpToColorMode()
                end,
            })
            g:AddWidget(note, note.layoutHeight or 34)
            AddExpiryAlertControls(g, parent, proxy, { border = false, tint = false, match = false })
        end)




        AddGroup(L["Pandemic"], function(g)
            AddPandemicControls(g, parent, proxy, auraName)
        end)

    elseif typeKey == "border" then






        AddGroup(L["Appearance"], function(g)
            GUI:CreateBorderControls(g, proxy, "", {
                parent  = parent,
                include = {
                    inset = true, offset = true, blendMode = true,
                    gradient = true, shadow = true, alpha = true,







                    animate = true,
                },










                fullUpdate    = RPL,
                lightUpdate   = RPL,
                lightColors   = RPL,
                refreshStates = function()
                    g:LayoutChildren()
                    if parent.dfAD_ReflowWidgets then parent.dfAD_ReflowWidgets() end
                end,
                sizeMin = 0, sizeMax = 8, sizeStep = 1,
            })





            g:AddWidget(GUI:CreateCheckbox(parent, L["Draw above frame border"], proxy, "drawAboveFrameBorder", RPL), 28)
            AddPandemicColor(g, parent, proxy, RPL)
            swmCheck = GUI:CreateCheckbox(parent, L["Show When Missing"], proxy, "showWhenMissing", function()
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()






                ADStructuralRedraw(parent)
            end)
            g:AddWidget(swmCheck, 28)
            GateSWM(swmCheck)
        end)










    elseif typeKey == "healthbar" then

        AddGroup(L["Appearance"], function(g)





            if CountTypeColorConfigs("healthbar") >= 2 then
                local topSpacer = CreateFrame("Frame", nil, parent)
                topSpacer:SetHeight(4)
                g:AddWidget(topSpacer, 4)

                local banner = GUI:CreateInfoBanner(parent, { dismissKey = "ad_healthbar_multi",
                    tone = "info",
                    text = L["Multiple effects color the health bar. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."],
                })
                banner:SetWidth(contentWidth - 10)
                g:AddWidget(banner, banner.layoutHeight)

                local spacer = CreateFrame("Frame", nil, parent)
                spacer:SetHeight(6)
                g:AddWidget(spacer, 6)
            end
            g:AddWidget(GUI:CreateDropdown(parent, L["Mode"], OPTS.HEALTHBAR_MODE_OPTIONS, proxy, "mode", function()


                ADStructuralRedraw(parent)
            end), 54)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Color"], proxy, "color", true, RPL, RPL, true), 28)
            local blendSlider = GUI:CreateSlider(parent, L["Blend %"], 0, 1, 0.05, proxy, "blend")



            blendSlider.hideOn = function() return (proxy.mode or "Replace") == "Replace" end
            g:AddWidget(blendSlider, 54)



            wholeBarCheck = GUI:CreateCheckbox(parent, L["Tint Entire Bar"], proxy, "tintWholeBar", RPL)
            wholeBarCheck.hideOn = function() return (proxy.mode or "Replace") == "Replace" end
            g:AddWidget(wholeBarCheck, 28)
            AddPandemicColor(g, parent, proxy, RPL)
            swmCheck = GUI:CreateCheckbox(parent, L["Show When Missing"], proxy, "showWhenMissing", function()
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()






                ADStructuralRedraw(parent)
            end)
            g:AddWidget(swmCheck, 28)
            GateSWM(swmCheck)
        end)

    elseif typeKey == "background" then



        AddGroup(L["Appearance"], function(g)

            if CountTypeColorConfigs("background") >= 2 then
                local topSpacer = CreateFrame("Frame", nil, parent)
                topSpacer:SetHeight(4)
                g:AddWidget(topSpacer, 4)

                local banner = GUI:CreateInfoBanner(parent, { dismissKey = "ad_background_multi",
                    tone = "info",
                    text = L["Multiple effects color the background. Whichever buff is active shows; if several are active at once, the highest priority draws on top and translucent tints blend together."],
                })
                banner:SetWidth(contentWidth - 10)
                g:AddWidget(banner, banner.layoutHeight)

                local spacer = CreateFrame("Frame", nil, parent)
                spacer:SetHeight(6)
                g:AddWidget(spacer, 6)
            end
            g:AddWidget(GUI:CreateDropdown(parent, L["Mode"], OPTS.HEALTHBAR_MODE_OPTIONS, proxy, "mode", function()
                ADStructuralRedraw(parent)
            end), 54)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Color"], proxy, "color", true, RPL, RPL, true), 28)
            local blendSlider = GUI:CreateSlider(parent, L["Blend %"], 0, 1, 0.05, proxy, "blend")
            blendSlider.hideOn = function() return (proxy.mode or "Tint") == "Replace" end
            g:AddWidget(blendSlider, 54)
            AddPandemicColor(g, parent, proxy, RPL)
            swmCheck = GUI:CreateCheckbox(parent, L["Show When Missing"], proxy, "showWhenMissing", function()
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()






                ADStructuralRedraw(parent)
            end)
            g:AddWidget(swmCheck, 28)
            GateSWM(swmCheck)
        end)

    elseif typeKey == "nametext" then

        AddGroup(L["Appearance"], function(g)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Color"], proxy, "color", true, RPL, RPL, true), 28)
        end)

    elseif typeKey == "healthtext" then

        AddGroup(L["Appearance"], function(g)
            g:AddWidget(GUI:CreateColorPicker(parent, L["Color"], proxy, "color", true, RPL, RPL, true), 28)
        end)


    elseif typeKey == "sound" then

        AddGroup(L["Sound Alert"], function(g)

            do
                local topSpacer = CreateFrame("Frame", nil, parent)
                topSpacer:SetHeight(4)
                g:AddWidget(topSpacer, 4)

                local banner = GUI:CreateInfoBanner(parent, { dismissKey = "ad_sound_group",
                    tone = "caution",
                    text = L["Sound alerts only work when you are in a group."],
                })
                banner:SetWidth(contentWidth - 10)
                g:AddWidget(banner, banner.layoutHeight)

                local spacer = CreateFrame("Frame", nil, parent)
                spacer:SetHeight(6)
                g:AddWidget(spacer, 6)
            end




            if IsOtherTab() then
                local obBanner = GUI:CreateInfoBanner(parent, { dismissKey = "ad_sound_anyone",
                    tone = "info",
                    text = L["Sound alerts play when anyone gains this buff, including your own casts."],
                })
                obBanner:SetWidth(contentWidth - 10)
                g:AddWidget(obBanner, obBanner.layoutHeight)
                local obSpacer = CreateFrame("Frame", nil, parent)
                obSpacer:SetHeight(6)
                g:AddWidget(obSpacer, 6)
            end

            local soundOn = proxy.enabled ~= false
            g:AddWidget(GUI:CreateCheckbox(parent, L["Enable Sound Alert"], proxy, "enabled", function()

                if not proxy.enabled and DF.AuraDesigner.SoundEngine then
                    DF.AuraDesigner.SoundEngine:StopAura(auraName)
                end
                ADStructuralRedraw(parent)
            end), 28)



            if proxy.appliedEnabled == nil then proxy.appliedEnabled = true end
            g:AddWidget(GUI:CreateCheckbox(parent, L["Play when the buff is applied"], proxy, "appliedEnabled", function()
                ADStructuralRedraw(parent)
            end), 28)


            local soundDD = GUI:CreateSoundDropdown(parent, L["Sound"], proxy, "soundLSMKey", function()

                local path = DF:GetSoundPath(proxy.soundLSMKey)
                if path then
                    proxy.soundFile = path
                end
            end)
            g:AddWidget(soundDD, 54)


            local soundPathEB = GUI:CreateEditBox(parent, L["Custom Sound Path"], proxy, "soundFile", nil, 280)
            g:AddWidget(soundPathEB, 44)


            local previewBtn = GUI:CreateButton(parent, L["Preview Sound"], 120, 22, function()
                local soundFile = DF:GetSoundPath(proxy.soundLSMKey) or proxy.soundFile
                if not soundFile or soundFile == "" then
                    DF:Say(L["No sound file selected. Choose a sound from the dropdown or enter a custom path."])
                    return
                end
                local volume = proxy.volume or 0.8
                if DF.AuraDesigner.SoundEngine then
                    local willPlay = DF.AuraDesigner.SoundEngine:PlayWithVolume(soundFile, volume)
                    if not willPlay then
                        DF:Say(format(L["Sound file could not be played: %s"], tostring(soundFile)))
                    end
                end
            end)
            g:AddWidget(previewBtn, 28)


            local volumeSlider = GUI:CreateSlider(parent, L["Volume"], 0, 1, 0.05, proxy, "volume")
            g:AddWidget(volumeSlider, 54)


            if not soundOn then
                soundDD:SetAlpha(0.4)
                soundDD:EnableMouse(false)
                soundPathEB:SetAlpha(0.4)
                soundPathEB:EnableMouse(false)
                previewBtn:SetAlpha(0.4)
                previewBtn:EnableMouse(false)
                volumeSlider:SetAlpha(0.4)
                volumeSlider:EnableMouse(false)
            end
        end)





        local function AddEventSoundGroup(header, subKey, enableLabel)
            AddGroup(header, function(g)
                proxy[subKey] = proxy[subKey] or {}
                local ec = proxy[subKey]
                g:AddWidget(GUI:CreateCheckbox(parent, enableLabel, ec, "enabled", function()
                    ADStructuralRedraw(parent)
                end), 28)
                local dd = GUI:CreateSoundDropdown(parent, L["Sound"], ec, "soundLSMKey", function()
                    local path = DF:GetSoundPath(ec.soundLSMKey)
                    if path then ec.soundFile = path end
                end)
                g:AddWidget(dd, 54)
                local prev = GUI:CreateButton(parent, L["Preview Sound"], 120, 22, function()
                    local sf = DF:GetSoundPath(ec.soundLSMKey) or ec.soundFile
                    if not sf or sf == "" then
                        DF:Say(L["No sound file selected. Choose a sound from the dropdown or enter a custom path."])
                        return
                    end
                    if DF.AuraDesigner.SoundEngine then
                        DF.AuraDesigner.SoundEngine:PlayWithVolume(sf, proxy.volume or 0.8)
                    end
                end)
                g:AddWidget(prev, 28)
                if not (ec.enabled == true) then
                    dd:SetAlpha(0.4); dd:EnableMouse(false)
                    prev:SetAlpha(0.4); prev:EnableMouse(false)
                end
            end)
        end
        AddEventSoundGroup(L["Buff Dropped"], "dropped", L["Enable Buff-Dropped Sound"])
        AddEventSoundGroup(L["Stack Gained"], "stackGained", L["Enable Stack-Gained Sound"])


    end



















    totalHeight = totalHeight + 8
    parent:SetHeight(totalHeight)
    return widgets, totalHeight
end


P.BuildTypeContent = BuildTypeContent
