







local DF = DandersFrames
local L = DF.L
local GUI = DF.GUI
local tremove = table.remove
local Adapter = DF.AuraDesigner.Adapter
local S = DF.AuraDesigner._uiState
local P = DF.AuraDesigner._priv
local C_ELEMENT = GUI.Colors.element
local C_BORDER = GUI.Colors.border
local C_HOVER = GUI.Colors.hover
local C_TEXT = GUI.Colors.text
local C_TEXT_DIM = GUI.Colors.textDim
local OPTS = P.OPTS
local GetAuraDesignerDB = P.GetAuraDesignerDB
local GetThemeColor = P.GetThemeColor
local ApplyBackdrop = P.ApplyBackdrop
local CreateCardShell = P.CreateCardShell
local CreateCardStack = P.CreateCardStack
local ResolveSpec = P.ResolveSpec
local CreateDebuffGroup = P.CreateDebuffGroup
local IsOtherTab = P.IsOtherTab



local ShowsOthersOnly = P.ShowsOthersOnly
local CurrentAuraPool = P.CurrentAuraPool
local PoolKeyPrefix = P.PoolKeyPrefix
local DebuffGroupsRead = P.DebuffGroupsRead
local CurrentLayoutGroups = P.CurrentLayoutGroups


local VisibleLayoutGroups = P.VisibleLayoutGroups
local OtherPoolDisplayName = P.OtherPoolDisplayName
local RemoveIndicatorInstance = P.RemoveIndicatorInstance
local GetAuraIcon = P.GetAuraIcon
local expandedGroups = P.expandedGroups
local GroupExpandKey = P.GroupExpandKey
local CreateLayoutGroup = P.CreateLayoutGroup
local DeleteLayoutGroup = P.DeleteLayoutGroup
local DeleteDebuffGroup = P.DeleteDebuffGroup
local RemoveGroupMember = P.RemoveGroupMember
local SwapGroupMembers = P.SwapGroupMembers
local expandedCards = P.expandedCards
local tabButtons = P.tabButtons
local mainTabButtons = P.mainTabButtons
local effectCardPool = P.effectCardPool
local BADGE_COLORS = P.BADGE_COLORS
local placedIndicators = P.placedIndicators
local ClearPlacedIndicators = P.ClearPlacedIndicators
local RefreshPlacedIndicators = P.RefreshPlacedIndicators
local RefreshLiveFramesThrottled = P.RefreshLiveFramesThrottled
local RefreshPreviewEffects = P.RefreshPreviewEffects
local CreateEnableBanner = P.CreateEnableBanner
local CreateSpecDropdown = P.CreateSpecDropdown
local CreateFramePreview = P.CreateFramePreview
local CreateFrameTile = P.CreateFrameTile
local CreateNumberedHeading = P.CreateNumberedHeading
local UpdateLayoutTabState = P.UpdateLayoutTabState
local UpdateSpecDropdownState = P.UpdateSpecDropdownState
local SetMainTab = P.SetMainTab
local OpenGroupSpellPicker = P.OpenGroupSpellPicker
local OpenFilterPicker = P.OpenFilterPicker
local AddGroupAppearanceSection = P.AddGroupAppearanceSection









































local function CardPlace(body, bodyWidth, state)
    return function(widget, height, opts)
        opts = opts or {}
        local indent = opts.indent or 5
        if opts.gap then state.by = state.by - opts.gap end
        widget:SetPoint("TOPLEFT", body, "TOPLEFT", indent, state.by)
        if opts.stretch then
            widget:SetPoint("RIGHT", body, "RIGHT", -indent, 0)
        elseif opts.width ~= false and widget.SetWidth then
            widget:SetWidth(opts.width or (bodyWidth - indent * 2))
        end
        state.by = state.by - height
    end
end






local function RunCardSections(body, bodyWidth, by, sections, tabKey)
    tabKey = tabKey or "layout"
    for _, sec in ipairs(sections) do
        by = by - (sec.gap or 0)
        local caption, captionY
        if sec.caption then
            captionY = by
            caption = body:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(caption, 8, "")
            caption:SetPoint("TOPLEFT", 8, by)
            caption:SetText(sec.caption)
            caption:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            by = by - 18
        end
        local state = { by = by }
        sec.build({
            place = CardPlace(body, bodyWidth, state),
            host = body, caption = caption, captionY = captionY,
            bodyWidth = bodyWidth,
            Rebuild = function() S.SwitchTab(tabKey) end,
            Redraw  = function() S.SwitchTab(tabKey) end,
            Header  = function() end,
        })
        by = state.by
    end
    return by
end






local function MemberDisplayName(auraName)
    if IsOtherTab() then return OtherPoolDisplayName(auraName) end
    local spec = ResolveSpec()
    local trackable = spec and Adapter and Adapter:GetTrackableAuras(spec)
    if trackable then
        for _, info in ipairs(trackable) do
            if info.name == auraName then return info.display end
        end
    end
    return auraName
end







local function BuildLinkedFiltersSection(env, group)
    local place, host = env.place, env.host
    local R = DF.FilterRegistry
    local fsel = group.filterSelection
    if not fsel then fsel = {}; group.filterSelection = fsel end
    fsel.presets = fsel.presets or {}
    fsel.customs = fsel.customs or {}

    local function StructuralFilterRefresh()
        env.Rebuild()
        RefreshPlacedIndicators()
        DF:InvalidateAuraLayout()
        DF:UpdateAllFrames()
        if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
            DF.AuraDesigner.Engine:ForceRefreshAllFrames()
        end
    end
















    local LF_EDIT_W = 130
    local lfEdit = CreateFrame("Button", nil, host)
    lfEdit:SetSize(LF_EDIT_W, 16)
    local lfEditText = lfEdit:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(lfEditText, 10, "")
    lfEditText:SetPoint("RIGHT", 0, 0)
    lfEditText:SetJustifyH("RIGHT")
    lfEditText:SetText(L["Manage Filters"])
    local function PaintLink()
        local c = GUI.GetThemeColor()
        lfEditText:SetTextColor(c.r, c.g, c.b)
    end
    PaintLink()

    host.ThemeListeners = host.ThemeListeners or {}
    table.insert(host.ThemeListeners, { UpdateTheme = function()
        if not lfEdit:IsMouseOver() then PaintLink() end
    end })
    lfEdit:SetScript("OnEnter", function() lfEditText:SetTextColor(1, 1, 1) end)
    lfEdit:SetScript("OnLeave", PaintLink)
    lfEdit:SetScript("OnClick", function()
        if GUI.SelectTab then GUI.SelectTab("auras_filterdesigner") end
    end)





    if env.caption then
        lfEdit:SetPoint("TOPRIGHT", host, "TOPRIGHT", -8, env.captionY + 1)
    else
        place(lfEdit, 20, { stretch = true })
    end


    local function CustomFilterCount(cf)
        local n = 0
        if cf then
            for _ in pairs(cf.spells or {}) do n = n + 1 end
            for _ in pairs(cf.rawIDs or {}) do n = n + 1 end
        end
        return n
    end


    local linked = {}
    for _, cat in ipairs(R.Categories) do
        if fsel.presets[cat.key] then
            local enabled, total = R:PresetCounts(cat.key)
            tinsert(linked, { kind = "preset", key = cat.key,
                label = format("%s |cff888888(%d/%d)|r", L[cat.name], enabled, total) })
        end
    end
    local linkedCustoms = {}
    for cfId in pairs(fsel.customs) do tinsert(linkedCustoms, cfId) end
    sort(linkedCustoms, function(a, b)
        local fa, fb = R:GetCustomFilter(a), R:GetCustomFilter(b)
        local na, nb = (fa and fa.name or ""), (fb and fb.name or "")
        if na ~= nb then return na < nb end
        return a < b
    end)
    for _, cfId in ipairs(linkedCustoms) do
        local cf = R:GetCustomFilter(cfId)
        tinsert(linked, { kind = "custom", key = cfId,
            label = format("%s |cff888888(%d)|r", (cf and cf.name) or cfId, CustomFilterCount(cf)) })
    end

    if #linked > 0 then
        for _, link in ipairs(linked) do
            local chipRow = CreateFrame("Frame", nil, host, "BackdropTemplate")
            chipRow:SetHeight(24)
            ApplyBackdrop(chipRow,
                {r = 0.11, g = 0.11, b = 0.11, a = 1},
                {r = C_BORDER.r, g = C_BORDER.g, b = C_BORDER.b, a = 0.3})


            local remBtn = DF.GUI:CreateGlyphButton(chipRow, {
                size = 18, iconSize = 12,
                texture    = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png",
                color      = { 0.55, 0.30, 0.30 },
                hoverColor = { 1, 0.40, 0.40 },
            })
            remBtn:SetPoint("RIGHT", -4, 0)
            local capturedLink = link
            remBtn:SetScript("OnClick", function()
                if capturedLink.kind == "preset" then
                    fsel.presets[capturedLink.key] = nil
                else
                    fsel.customs[capturedLink.key] = nil
                end
                StructuralFilterRefresh()
            end)








            local editBtn = DF.GUI:CreateGlyphButton(chipRow, {
                size = 18, iconSize = 12,
                texture    = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\edit.png",
                color      = { C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b },
                hoverColor = { 1, 1, 1 },
                tooltip    = {
                    title = L["Edit this filter"],
                    lines = { L["Opens it in the Filter Designer, where you can change which auras it holds."] },
                },
                onClick    = function()
                    if GUI.OpenFilterInDesigner then
                        GUI:OpenFilterInDesigner(capturedLink.kind, capturedLink.key)
                    end
                end,
            })
            editBtn:SetPoint("RIGHT", remBtn, "LEFT", -2, 0)

            local chipText = chipRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            chipText:SetPoint("LEFT", 8, 0)
            chipText:SetPoint("RIGHT", editBtn, "LEFT", -4, 0)
            chipText:SetMaxLines(1)
            chipText:SetJustifyH("LEFT")
            chipText:SetText(link.label)
            chipText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

            place(chipRow, 28, { indent = 8, stretch = true })
        end
    else
        local noLinks = CreateFrame("Frame", nil, host)
        noLinks:SetHeight(16)
        local noLinksText = noLinks:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        noLinksText:SetPoint("TOPLEFT", 4, 0)
        noLinksText:SetText(L["No filters linked yet"])
        noLinksText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.6)
        place(noLinks, 20, { indent = 8, width = false })
    end


    local addFilterLinkBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
    addFilterLinkBtn:SetHeight(22)
    GUI:StyleButton(addFilterLinkBtn, { height = 22, primary = true, icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 11 }, text = L["Add Filter"] })
    GUI:SetSettingsFont(addFilterLinkBtn.Text, 9, "")
    addFilterLinkBtn:SetScript("OnClick", function()
        OpenFilterPicker({
            anchor = addFilterLinkBtn,
            isLinked = function(kind, key)
                if kind == "preset" then return fsel.presets[key] and true or false end
                return fsel.customs[key] and true or false
            end,
            onPick = function(kind, key)
                if kind == "preset" then fsel.presets[key] = true
                else fsel.customs[key] = true end
                StructuralFilterRefresh()
            end,
        })
    end)
    place(addFilterLinkBtn, 26, { indent = 8, stretch = true, gap = 6 })



    local createFilterBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
    createFilterBtn:SetHeight(22)
    GUI:StyleButton(createFilterBtn, { height = 22, text = L["Create Filter"] })
    GUI:SetSettingsFont(createFilterBtn.Text, 9, "")
    createFilterBtn:SetScript("OnClick", function()
        if GUI.SelectTab and GUI.Pages and GUI.Pages["auras_filterdesigner"] then
            GUI.SelectTab("auras_filterdesigner")




            local fdPage = GUI.Pages["auras_filterdesigner"]
            if fdPage and fdPage._fdFocusNewFilter then
                fdPage._fdFocusNewFilter()
            end
        end
    end)
    place(createFilterBtn, 28, { indent = 8, stretch = true })
end


local function BuildMembersSection(env, group)
    local place, host = env.place, env.host
    local capturedGroupID = group.id
    local isOtherGroups = IsOtherTab()

    if group.members and #group.members > 0 then
        for mi, member in ipairs(group.members) do
            local memberRow = CreateFrame("Frame", nil, host, "BackdropTemplate")
            memberRow:SetHeight(34)
            ApplyBackdrop(memberRow,
                {r = 0.11, g = 0.11, b = 0.11, a = 1},
                {r = C_BORDER.r, g = C_BORDER.g, b = C_BORDER.b, a = 0.3})


            local canMoveUp = mi > 1
            local canMoveDown = mi < #group.members
            local capturedMi = mi

            if canMoveUp then

                local upBtn = DF.GUI:CreateGlyphButton(memberRow, {
                    width = 20, height = 16, iconSize = 14,
                    texture  = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png",
                    rotation = math.rad(180),
                })
                upBtn:SetPoint("TOPLEFT", 2, -1)
                upBtn:SetScript("OnClick", function()
                    SwapGroupMembers(capturedGroupID, capturedMi, capturedMi - 1)
                    env.Rebuild()
                    RefreshPlacedIndicators()

                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end)
            end
            if canMoveDown then
                local downBtn = DF.GUI:CreateGlyphButton(memberRow, {
                    width = 20, height = 16, iconSize = 14,
                    texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png",
                })
                downBtn:SetPoint("BOTTOMLEFT", 2, 1)
                downBtn:SetScript("OnClick", function()
                    SwapGroupMembers(capturedGroupID, capturedMi, capturedMi + 1)
                    env.Rebuild()
                    RefreshPlacedIndicators()

                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end)
            end



            local memberSpec = not isOtherGroups and ResolveSpec() or nil
            local memberIconTex = GetAuraIcon(memberSpec, member.auraName)
            local mSpellIcon = memberRow:CreateTexture(nil, "ARTWORK")
            mSpellIcon:SetSize(22, 22)
            mSpellIcon:SetPoint("LEFT", 26, 0)
            if memberIconTex then
                mSpellIcon:SetTexture(memberIconTex)
                mSpellIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            else

                local auraInfo2 = nil
                local trackable2 = memberSpec and Adapter and Adapter:GetTrackableAuras(memberSpec)
                if trackable2 then
                    for _, ai in ipairs(trackable2) do
                        if ai.name == member.auraName then auraInfo2 = ai; break end
                    end
                end
                if auraInfo2 then
                    mSpellIcon:SetColorTexture(auraInfo2.color[1] * 0.5, auraInfo2.color[2] * 0.5, auraInfo2.color[3] * 0.5, 1)
                else
                    mSpellIcon:SetColorTexture(0.25, 0.25, 0.25, 1)
                end
            end


            local memberType = nil
            local memberAuraCfg = CurrentAuraPool()[member.auraName]
            if memberAuraCfg and memberAuraCfg.indicators then
                for _, ind in ipairs(memberAuraCfg.indicators) do
                    if ind.id == member.indicatorID then
                        memberType = ind.type
                        break
                    end
                end
            end
            local mBadgeColor = BADGE_COLORS[memberType or "icon"] or BADGE_COLORS.icon
            local mBadgeLabel = S.PLACED_TYPE_LABELS[memberType or "icon"] or "Icon"

            local mBadge = CreateFrame("Frame", nil, memberRow, "BackdropTemplate")
            mBadge:SetHeight(16)
            mBadge:SetPoint("LEFT", mSpellIcon, "RIGHT", 4, 0)
            ApplyBackdrop(mBadge,
                {r = mBadgeColor.r * 0.20, g = mBadgeColor.g * 0.20, b = mBadgeColor.b * 0.20, a = 1},
                {r = mBadgeColor.r * 0.45, g = mBadgeColor.g * 0.45, b = mBadgeColor.b * 0.45, a = 0.6})
            local mBadgeText = mBadge:CreateFontString(nil, "OVERLAY")
            GUI:SetSettingsFont(mBadgeText, 8, "OUTLINE")
            mBadgeText:SetPoint("CENTER", 0, 0)
            mBadgeText:SetText(mBadgeLabel)
            mBadgeText:SetTextColor(1, 1, 1)
            mBadge:SetWidth(max(mBadgeText:GetStringWidth() + 12, 32))



            local remBtn = DF.GUI:CreateGlyphButton(memberRow, {
                size = 18, iconSize = 12,
                texture    = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png",
                color      = { 0.55, 0.30, 0.30 },
                hoverColor = { 1, 0.40, 0.40 },
            })
            remBtn:SetPoint("RIGHT", -4, 0)
            local capturedMember = member
            remBtn:SetScript("OnClick", function()
                RemoveGroupMember(capturedGroupID, capturedMember.auraName, capturedMember.indicatorID)

                RemoveIndicatorInstance(capturedMember.auraName, capturedMember.indicatorID)
                env.Rebuild()
                RefreshPlacedIndicators()
                RefreshPreviewEffects()


                DF:InvalidateAuraLayout()
                DF:UpdateAllFrames()
                if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end
            end)






            local custBtn = CreateFrame("Button", nil, memberRow, "BackdropTemplate")
            custBtn:SetPoint("RIGHT", remBtn, "LEFT", -4, 0)
            GUI:StyleButton(custBtn, {
                width = 56, height = 18,
                text = L["Customise"],
                tinted = true,
            })
            local capturedAuraName = member.auraName
            local capturedIndID = member.indicatorID
            custBtn:SetScript("OnClick", function()


                local cardKey = "placed:" .. PoolKeyPrefix() .. capturedAuraName .. "#" .. capturedIndID
                wipe(expandedCards)
                expandedCards[cardKey] = true
                S.activeTab = "effects"
                DF:AuraDesigner_RefreshPage()
            end)


            local mName = memberRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            mName:SetPoint("LEFT", mBadge, "RIGHT", 6, 0)
            mName:SetPoint("RIGHT", custBtn, "LEFT", -4, 0)
            mName:SetMaxLines(1)
            mName:SetText(MemberDisplayName(member.auraName))
            mName:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

            place(memberRow, 38, { indent = 8, stretch = true })
        end
    else
        local noMem = CreateFrame("Frame", nil, host)
        noMem:SetHeight(16)
        local noMemText = noMem:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        noMemText:SetPoint("TOPLEFT", 4, 0)
        noMemText:SetText(L["No members yet"])
        noMemText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.6)
        place(noMem, 20, { indent = 8, width = false })
    end


    local addMemBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
    addMemBtn:SetHeight(22)
    GUI:StyleButton(addMemBtn, { height = 22, primary = true, icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 11 }, text = L["Add aura"] })
    GUI:SetSettingsFont(addMemBtn.Text, 9, "")
    addMemBtn:SetScript("OnClick", function()



        OpenGroupSpellPicker(capturedGroupID)
    end)
    place(addMemBtn, 28, { indent = 8, stretch = true, gap = 6 })
end






local function GroupApply(kind)
    if kind == "debuff" then
        return function()
            RefreshPlacedIndicators()
            DF:InvalidateAuraLayout()
            DF:UpdateAllFrames()
            if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end
        end
    end
    return function()
        RefreshPlacedIndicators()
        DF.AuraDesigner.Engine:ForceRefreshAllFrames()
    end
end




local function GroupDrag(kind)
    return function()
        RefreshPlacedIndicators()
        if kind == "debuff" then DF:InvalidateAuraLayout() end
        RefreshLiveFramesThrottled()
    end
end



local function BuildGroupPlacement(env, group, kind)
    local place, host = env.place, env.host
    local apply = GroupApply(kind)
    place(GUI:CreateDropdown(host, L["Anchor"], OPTS.ANCHOR_OPTIONS, group, "anchor", apply), 54)
    place(GUI:CreateSlider(host, L["Offset X"], -150, 150, 1, group, "offsetX", apply, GroupDrag(kind)), 54)
    place(GUI:CreateSlider(host, L["Offset Y"], -150, 150, 1, group, "offsetY", apply, GroupDrag(kind)), 54)
end





local function BuildGroupGrowth(env, group, kind)
    local place, host = env.place, env.host
    local apply = GroupApply(kind)


    local gd = group.growDirection or "RIGHT"
    if not gd:find("_") then
        local LEGACY_MAP = { RIGHT = "RIGHT_DOWN", LEFT = "LEFT_DOWN", UP = "UP_RIGHT", DOWN = "DOWN_RIGHT" }
        group.growDirection = LEGACY_MAP[gd] or "RIGHT_DOWN"
    end

    place(GUI:CreateGrowthControl(host, group, "growDirection", apply), 158)
    place(GUI:CreateSlider(host, L["Icons Per Row"], 1, 20, 1, group, "iconsPerRow", apply, GroupDrag(kind)), 54)
    place(GUI:CreateSlider(host, L["Spacing"], -5, 20, 1, group, "spacing", apply, GroupDrag(kind)), 54)
    if kind == "members" then return end



    place(GUI:CreateSlider(host, L["Icon Size"], 8, 64, 1, group, "iconSize", apply, GroupDrag(kind)), 54)


    place(GUI:CreateSlider(host, L["Max Icons"], 1, 20, 1, group, "maxIcons", apply, GroupDrag(kind)), 54)








    local famSort = (kind == "debuff") and "TIME" or "DEFAULT"
    local sortMineCb
    place(GUI:CreateDropdown(host, L["Sort Order"], OPTS.SORT_OPTIONS, nil, nil, function()
        apply()
        if sortMineCb then sortMineCb:SetEnabled(DF:SortOrderSupportsMineFirst(group.sortOrder or famSort)) end
    end, function() return group.sortOrder or famSort end,
       function(v) group.sortOrder = v end), 54)

    sortMineCb = GUI:CreateCheckbox(host, L["My Auras First"], group, "sortMineFirst", apply)
    sortMineCb.tooltip = L["Sort your own auras before other players'. Unavailable on Default (which already shows yours first) and on Order Applied (which keeps one fixed order)."]
    sortMineCb:SetEnabled(DF:SortOrderSupportsMineFirst(group.sortOrder or famSort))
    place(sortMineCb, 26, { indent = 8 })

    local sortRevCb = GUI:CreateCheckbox(host, L["Reverse Order"], group, "sortReverse", apply)
    sortRevCb.tooltip = L["Reverse the sort direction."]
    place(sortRevCb, 30, { indent = 8 })









    if kind == "filter" and ShowsOthersOnly() then
        local ooCb = GUI:CreateCheckbox(host, L["Others Only"], group, "othersOnly", function()
            env.Rebuild()
            RefreshPlacedIndicators()
            DF:InvalidateAuraLayout()
            DF:UpdateAllFrames()
            if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end
        end)
        ooCb.tooltip = L["Only show other players' casts of these buffs."]
        place(ooCb, 34, { indent = 8 })
    end
end


local function CollectLayoutGroupSections(group)
    local isFilterGroup = (group.kind == "filter")
    local out = {}
    if isFilterGroup then
        out[#out + 1] = { header = L["Filters"], caption = L["LINKED FILTERS"],
                          build = function(env) BuildLinkedFiltersSection(env, group) end }
    else
        out[#out + 1] = { header = L["Members"], caption = L["MEMBERS"],
                          build = function(env) BuildMembersSection(env, group) end }
    end
    out[#out + 1] = { header = L["Placement"], caption = L["PLACEMENT"], gap = 10,
                      build = function(env) BuildGroupPlacement(env, group, isFilterGroup and "filter" or "members") end }
    out[#out + 1] = { header = L["Growth"], caption = L["GROWTH"], gap = 10,
                      build = function(env)
                          BuildGroupGrowth(env, group, isFilterGroup and "filter" or "members")
                      end }
    return out
end
P.CollectLayoutGroupSections = CollectLayoutGroupSections


















local function AddGroupOfKind(kind)
    local group = CreateLayoutGroup(nil, kind)
    if group then
        expandedGroups[GroupExpandKey(group.id)] = true
        S.SwitchTab("layout")
        RefreshPlacedIndicators()
    end
end

local function LayoutGroupCards()
    return {
        {

            key   = "spell",
            title = L["Spell Group"],
            desc  = L["Spells you choose yourself"],
            art   = { kind = "iconRow", ghost = true,
                      colors = { {0.45,0.45,0.95}, {0.30,0.61,0.36}, {0.91,0.66,0.25} } },
            onClick = function() AddGroupOfKind(nil) end,
        },
        {
            key   = "filter",
            title = L["Filter Group"],
            desc  = L["Follows one of your filters"],
            art   = { kind = "iconRow", ghost = true,
                      colors = { {0.30,0.61,0.36}, {0.30,0.61,0.36}, {0.30,0.61,0.36} } },
            onClick = function() AddGroupOfKind("filter") end,


        },
    }
end

















local GROUP_ICON_SIZE, GROUP_ICON_GAP, GROUP_ICON_MAX = 24, 2, 4

local function PaintIconRowOnThumb(pv, colors, ghost)
    local mock = pv and pv.mockFrame
    if not mock then return end
    local x = 0
    for i = 1, GROUP_ICON_MAX do
        local col = colors[i]
        if not col and not (ghost and i == #colors + 1) then break end
        local ring = mock:CreateTexture(nil, "OVERLAY", nil, 1)
        ring:SetColorTexture(0, 0, 0, 0.85)
        ring:SetSize(GROUP_ICON_SIZE + 2, GROUP_ICON_SIZE + 2)
        ring:SetPoint("TOPLEFT", mock, "TOPLEFT", x, 0)
        local sq = mock:CreateTexture(nil, "OVERLAY", nil, 2)
        sq:SetSize(GROUP_ICON_SIZE, GROUP_ICON_SIZE)
        sq:SetPoint("CENTER", ring, "CENTER", 0, 0)
        if col then
            sq:SetColorTexture(col[1], col[2], col[3], 1)
        else


            sq:SetColorTexture(1, 1, 1, 0.10)
        end
        x = x + GROUP_ICON_SIZE + GROUP_ICON_GAP
    end
end


P.PaintGroupIconRow = PaintIconRowOnThumb






local function JumpToNewFilter()
    if not (GUI.SelectTab and GUI.Pages and GUI.Pages["auras_filterdesigner"]) then return end
    GUI.SelectTab("auras_filterdesigner")




    local fdPage = GUI.Pages["auras_filterdesigner"]
    if fdPage and fdPage._fdFocusNewFilter then fdPage._fdFocusNewFilter() end
end
P.JumpToNewFilter = JumpToNewFilter






local function BuildFilterFooter(host, y, W)
    local sep = host:CreateTexture(nil, "ARTWORK")
    sep:SetColorTexture(1, 1, 1, 0.08)
    sep:SetHeight(1)
    sep:SetPoint("TOPLEFT", 0, y)
    sep:SetPoint("TOPRIGHT", 0, y)
    y = y - 9

    local half = floor((W - 6) / 2)
    local createBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
    createBtn:SetSize(half, 22)
    createBtn:SetPoint("TOPLEFT", 0, y)
    GUI:StyleButton(createBtn, { width = half, height = 22, text = L["Create Filter"] })
    createBtn:SetScript("OnClick", JumpToNewFilter)

    local manageBtn = CreateFrame("Button", nil, host, "BackdropTemplate")
    manageBtn:SetSize(W - half - 6, 22)
    manageBtn:SetPoint("TOPLEFT", half + 6, y)
    GUI:StyleButton(manageBtn, { width = W - half - 6, height = 22, text = L["Manage Filters"] })
    manageBtn:SetScript("OnClick", function()
        if GUI.OpenFilterInDesigner then GUI:OpenFilterInDesigner() end
    end)
    manageBtn:HookScript("OnEnter", function(self)
        GUI:ShowTooltip(self, {
            title = L["Manage Filters"],
            lines = { L["Build and edit your buff filters in the Filter Designer."] },
        })
    end)
    manageBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)

    return y - 26
end
























local GROUP_TILE_PIC_H, GROUP_TILE_GAP = 40, 6


P.GroupTileMetrics = { picH = GROUP_TILE_PIC_H, gap = GROUP_TILE_GAP }













S.BuildAddLayoutGroupPane = function(host, opts)
    opts = opts or {}
    local W = opts.width or 260
    local gc = { r = 0.91, g = 0.66, b = 0.25 }

    local y = 0
    if not opts.onPage then
        CreateNumberedHeading(host, 1, L["WHICH KIND OF GROUP?"], y, W)
        y = y - 20
    end

    local defs = LayoutGroupCards()
    local tileW = floor((W - GROUP_TILE_GAP * (#defs - 1)) / #defs)
    local rowH = 0
    for i, def in ipairs(defs) do
        local onPick = def.onClick
        local colors, ghost = def.art.colors, def.art.ghost
        local tile = CreateFrameTile(host, {
            width = tileW, picHeight = GROUP_TILE_PIC_H,
            label = def.title, accent = gc,
            tooltip = { title = def.title, lines = { def.desc } },
            Paint = function(pv) PaintIconRowOnThumb(pv, colors, ghost) end,










            onClick = function()
                if opts.gate and not opts.gate() then return end
                if opts.Close then opts.Close() end
                onPick()
            end,
        })
        tile:SetPoint("TOPLEFT", (i - 1) * (tileW + GROUP_TILE_GAP), y)
        if opts.blocked then tile:SetTileState("disabled") end
        rowH = max(rowH, tile.layoutHeight or 68)
    end
    y = y - (rowH + 10)


    y = BuildFilterFooter(host, y, W)

    local h = max(-y + 2, 1)
    host:SetHeight(h)
    if opts.SetHeight then opts.SetHeight(h) end
    return h
end








S.BuildLayoutGroupsHeadArea = function(parent, yPos)


    local hasGroups = #VisibleLayoutGroups() > 0






    yPos = S.BuildAddTiles(parent, yPos, "layout")




    if not hasGroups then
        local intro = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        intro:SetPoint("TOPLEFT", 8, yPos)
        intro:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
        intro:SetJustifyH("LEFT")
        intro:SetWordWrap(true)
        intro:SetText(L["A row of icons that arranges itself as auras come and go."])
        intro:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        yPos = yPos - 34
    end

    if not hasGroups then



        local hint = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(hint, 8, "")
        hint:SetPoint("TOPLEFT", 8, yPos - 4)
        hint:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
        hint:SetJustifyH("LEFT")
        hint:SetWordWrap(true)
        hint:SetText(L["Debuff rows are set up on the Debuffs tab."])
        hint:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.8)
        yPos = yPos - 22
    end

    return yPos
end




S.LayoutGroupSummary = function(group)
    if group.kind == "filter" then
        local linkCount = 0
        local fsel = group.filterSelection
        if fsel then
            for _ in pairs(fsel.presets or {}) do linkCount = linkCount + 1 end
            for _ in pairs(fsel.customs or {}) do linkCount = linkCount + 1 end
        end
        local info = linkCount .. (linkCount ~= 1 and L[" filters"] or L[" filter"])



        if ShowsOthersOnly() and group.othersOnly then
            info = info .. "  -  " .. L["Others Only"]
        end
        return info
    end
    local memberCount = group.members and #group.members or 0
    return memberCount .. (memberCount ~= 1 and L[" indicators"] or L[" indicator"])
end































S.CreateLayoutGroupCard = function(parent, yPos, group, stack, opts)
    opts = opts or {}


    local refreshTab = opts.refreshTab or "layout"
    local function Redraw() S.SwitchTab(refreshTab) end





    local expandKey = GroupExpandKey(group.id)
    local isExpanded = expandedGroups[expandKey] or false


    local card, header, chevron, chrome = CreateCardShell(parent, {
        yPos          = yPos,
        expanded      = isExpanded,
    })
    if stack then stack:Add(card) end


    local isFilterGroup = (group.kind == "filter")
    local nameText = chrome.title
    nameText:SetText(group.name)
    chrome:SetSummary((opts.Summary and opts.Summary(group)) or S.LayoutGroupSummary(group))

    chrome:LayoutText(chevron, GUI.SectionCard.titleGap, isFilterGroup and 52 or 30)


    local capturedGroupID = group.id
    local delBtn = GUI:CreateCloseButton(header, {
        size = 22,
        onClick = function()
            DeleteLayoutGroup(capturedGroupID)
            Redraw()
            RefreshPlacedIndicators()


            DF:InvalidateAuraLayout()
            DF:UpdateAllFrames()
            if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end
        end,
    })
    delBtn:SetPoint("RIGHT", -4, 0)
    delBtn:SetFrameLevel(header:GetFrameLevel() + 2)





    if isFilterGroup then
        local mediaPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
        local eyeBtn = DF.GUI:CreateGlyphButton(header, { size = 18 })
        eyeBtn:SetPoint("RIGHT", delBtn, "LEFT", -4, 0)
        local function shown() return group.enabled ~= false end


        local function updateEyeIcon()
            if shown() then
                eyeBtn:SetGlyph(mediaPath .. "visibility.png", { 0.95, 0.95, 0.95 })
            else
                eyeBtn:SetGlyph(mediaPath .. "visibility_off.png", { 0.45, 0.45, 0.45 })
            end
            eyeBtn:SetGlyphHover(shown())
        end
        updateEyeIcon()
        eyeBtn:RegisterForClicks("LeftButtonUp")
        eyeBtn:SetFrameLevel(header:GetFrameLevel() + 2)
        eyeBtn:SetScript("OnClick", function()
            group.enabled = (group.enabled == false) and true or false
            updateEyeIcon()
            Redraw()
            RefreshPlacedIndicators()
            DF:InvalidateAuraLayout()
            DF:UpdateAllFrames()
            if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end
        end)
        if not shown() then
            chrome:SetDimmed(true)
        end
    end


    header:SetScript("OnClick", function()
        expandedGroups[expandKey] = not expandedGroups[expandKey]
        Redraw()
    end)

    local totalCardH = P.CardHeaderHeight()
    local cardHeaderH = totalCardH


    if isExpanded then
        local body = P.CreateCardBody(card, header)

        local by = -10
        local bodyWidth = (S.tabContentFrame and S.tabContentFrame:GetWidth() or 260) - 24
        if bodyWidth < 100 then bodyWidth = 240 end


        local nameLabel = body:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(nameLabel, 8, "")
        nameLabel:SetPoint("TOPLEFT", 8, by)
        nameLabel:SetText(L["GROUP NAME"])
        nameLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        by = by - 16

        local nameEdit = CreateFrame("EditBox", nil, body, "BackdropTemplate")
        nameEdit:SetHeight(22)
        nameEdit:SetPoint("TOPLEFT", 8, by)
        nameEdit:SetPoint("RIGHT", body, "RIGHT", -8, 0)
        nameEdit:SetAutoFocus(false)
        nameEdit:SetText(group.name)
        nameEdit:SetMaxLetters(30)
        GUI:StyleEditBox(nameEdit, {})
        nameEdit:SetScript("OnEnterPressed", function(self)
            local val = self:GetText()
            if val and val ~= "" then
                group.name = val
            end
            self:ClearFocus()
            Redraw()
        end)
        nameEdit:SetScript("OnEscapePressed", function(self)
            self:SetText(group.name)
            self:ClearFocus()
        end)
        by = by - 32



        local sections = CollectLayoutGroupSections(group)







        if isFilterGroup and (opts.omitFilters or opts.filtersSection) then
            if opts.filtersSection then sections[1] = opts.filtersSection
            else tremove(sections, 1) end
        end
        by = RunCardSections(body, bodyWidth, by, sections, refreshTab)

        if isFilterGroup then

            by = by - 10
            by = AddGroupAppearanceSection(body, group, bodyWidth, by, expandKey)






            body.dfAD_ReflowCard = function(newBy)
                local h = -newBy + 12
                body:SetHeight(h)
                card:SetHeight(cardHeaderH + h)
                if stack then stack:Reflow() end
            end
        end

        local bodyH = -by + 12
        body:SetHeight(bodyH)
        totalCardH = totalCardH + bodyH
    end

    card:SetHeight(totalCardH)
    return yPos - totalCardH - P.CardGap()
end

S.BuildLayoutGroupsTab = function()
    if not S.tabContentFrame then return end
    local parent = S.tabContentFrame
    local yPos = S.BuildLayoutGroupsHeadArea(parent, -10)

    local groups = VisibleLayoutGroups()

    if #groups > 0 then




        local groupsHeader = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(groupsHeader, 9, "")
        groupsHeader:SetPoint("TOPLEFT", 8, yPos)
        groupsHeader:SetText(L["LAYOUT GROUPS"])
        groupsHeader:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        yPos = yPos - 16




        local stack = CreateCardStack(parent, yPos)

        for _, group in ipairs(groups) do
            yPos = S.CreateLayoutGroupCard(parent, yPos, group, stack)
        end
    end

    parent:SetHeight(max(-yPos + 20, 200))
end





















local function DebuffCategoryDefs()
    return {
        { key = "boss",         label = L["Boss Debuffs"],        tooltip = L["Debuffs applied by dungeon and raid bosses."] },
        { key = "role",         label = L["Role Debuffs"],        tooltip = L["Debuffs Blizzard flags as important for your role."] },
        { key = "priority",     label = L["Priority Debuffs"],    tooltip = L["Debuffs Blizzard flags as high priority."] },
        { key = "crowdControl", label = L["Crowd Control"],       tooltip = L["CC effects like stuns, roots, and incapacitates."] },
        { key = "dispellable",  label = L["Dispellable Debuffs"], tooltip = L["Debuffs that can be dispelled. Use the dropdown below to choose which dispels count."] },
        { key = "important",    label = L["Important"],      tooltip = L["Debuffs Blizzard flags as important (its IMPORTANT filter). Not the same set as the Highlight card, which marks boss, role and priority debuffs."] },
        { key = "raidInCombat", label = L["Raid In Combat"], tooltip = L["Debuffs Blizzard flags to show on raid frames in combat."] },
        { key = "magic",   label = L["Magic"],   tooltip = L["Magic debuffs, whoever can dispel them."] },
        { key = "curse",   label = L["Curse"],   tooltip = L["Curse debuffs, whoever can dispel them."] },
        { key = "poison",  label = L["Poison"],  tooltip = L["Poison debuffs, whoever can dispel them."] },
        { key = "disease", label = L["Disease"], tooltip = L["Disease debuffs, whoever can dispel them."] },
        { key = "bleed",   label = L["Bleed"],   tooltip = L["Bleed effects."] },
        { key = "nonPlayer",  label = L["Non-Player"],      tooltip = L["Debuffs no player or pet applied: from bosses, mobs and the environment. Show adds them; Hide removes them, leaving only player-cast debuffs."] },
        { key = "fromPlayer", label = L["From Any Player"], tooltip = L["Debuffs a player or their pet applied, including you: Sated, Forbearance and the like. Show adds them; Hide removes them."] },
        { key = "mine",       label = L["Cast By You"],     tooltip = L["Debuffs you or your pet applied. Show adds them; Hide removes them."] },
    }
end
P.DebuffCategoryDefs = DebuffCategoryDefs


local DEBUFF_HIDE_KEYS = {
    "hideBoss", "hideRole", "hidePriority", "hideImportant", "hideRaidInCombat",
    "hideCrowdControl", "hideDispellable",
    "hideMagic", "hideCurse", "hidePoison", "hideDisease", "hideBleed",
    "hideNonPlayer", "hidePlayer", "hideMine",
}




local function EnsureDebuffSelection(group)
    local sel = group.selection
    if not sel then
        sel = { dispellableMode = "PLAYER", hideLongMinutes = 5, keepImportant = true }
        group.selection = sel
    end
    return sel
end
P.EnsureDebuffSelection = EnsureDebuffSelection





local function DebuffRowSections()
    local tips = {}
    for _, d in ipairs(DebuffCategoryDefs()) do tips[d.key] = d.tooltip end
    local function R(label, show, hide, tip, extra)
        local r = { label = label, show = show, hide = hide, tooltip = tip or tips[show] }
        for k, v in pairs(extra or {}) do r[k] = v end
        return r
    end


    local function NonPlayerHideOff(s) return s.hidePlayer and not s.hideNonPlayer end
    local function PlayerHideOff(s) return s.hideNonPlayer and not s.hidePlayer end
    local function MineOff(s) return s.hidePlayer and true or false end
    return {
        { caption = L["Blizzard Flags"], rows = {
            R(L["Boss"], "boss", "hideBoss"), R(L["Role"], "role", "hideRole"),
            R(L["Priority"], "priority", "hidePriority"), R(L["Important"], "important", "hideImportant"),
            R(L["Raid In Combat"], "raidInCombat", "hideRaidInCombat"),
            R(L["Crowd Control"], "crowdControl", "hideCrowdControl"),
        } },
        { caption = L["Dispels"], rows = {
            R(L["Dispellable"], "dispellable", "hideDispellable"),
        } },
        { caption = L["Dispel Type"], byAll = true, rows = {
            R(L["Magic"], "magic", "hideMagic"), R(L["Curse"], "curse", "hideCurse"),
            R(L["Poison"], "poison", "hidePoison"), R(L["Disease"], "disease", "hideDisease"),
            R(L["Bleed"], "bleed", "hideBleed"),
        } },
        { caption = L["Who Cast It"], rows = {
            R(L["Non-Player"], "nonPlayer", "hideNonPlayer", nil, { hideOffWhen = NonPlayerHideOff }),
            R(L["From Any Player"], "fromPlayer", "hidePlayer", nil, { hideOffWhen = PlayerHideOff }),
            R(L["Cast By You"], "mine", "hideMine", nil, { offWhen = MineOff }),
        } },
    }
end



S.DebuffGroupSummary = function(group)
    local selectedNames = {}
    local selRead = group.selection
    if selRead then
        for _, def in ipairs(DebuffCategoryDefs()) do
            if selRead[def.key] then tinsert(selectedNames, def.label) end
        end
    end
    if #selectedNames > 0 then
        local hidden = 0
        for _, k in ipairs(DEBUFF_HIDE_KEYS) do
            if selRead[k] then hidden = hidden + 1 end
        end

        local joined = table.concat(selectedNames, selRead.matchAll and " + " or ", ")
        if hidden > 0 then joined = joined .. ", " .. format(L["Hiding %d"], hidden) end
        return joined
    end
    return L["No categories selected"]
end








local function BuildDebuffCategories(env, group)
    local place, host = env.place, env.host
    local sel = EnsureDebuffSelection(group)

    if DF.MigrateRaidDebuffRow and (sel.raid or sel.hideRaid) then DF:MigrateRaidDebuffRow(sel, true) end

    local function StructuralDebuffGroupRefresh()
        env.Redraw()
        env.Header()
        RefreshPlacedIndicators()
        DF:InvalidateAuraLayout()
        DF:UpdateAllFrames()
        if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
            DF.AuraDesigner.Engine:ForceRefreshAllFrames()
        end
    end


    local function LayoutDebuffGroupRefresh()
        RefreshPlacedIndicators()
        DF:InvalidateAuraLayout()
        DF:UpdateAllFrames()
        if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
            DF.AuraDesigner.Engine:ForceRefreshAllFrames()
        end
    end



    local rowWidth = env.bodyWidth and (env.bodyWidth - 10) or nil




    local matchDB = setmetatable({}, {
        __index = function(_, k) if k == "match" then return sel.matchAll and "ALL" or "ANY" end end,
        __newindex = function(_, k, v) if k == "match" then sel.matchAll = (v == "ALL") or nil end end,
    })
    local matchOptions = { ANY = L["Any"], ALL = L["All"], _order = { "ANY", "ALL" } }
    local matchDrop = GUI:CreateDropdown(host, L["Match"], matchOptions, matchDB, "match", StructuralDebuffGroupRefresh)
    matchDrop.tooltip = "|cffffffff" .. L["Any"] .. ":|r " .. L["a debuff shows if it fits any ticked Show row."]
        .. "\n|cffffffff" .. L["All"] .. ":|r " .. L["it must fit every ticked Show row. Boss and Magic shows only magic boss debuffs; ticked dispel types count as one."]
        .. "\n" .. L["Hide rows remove debuffs either way."]
    place(matchDrop, 54, { indent = 8, width = env.bodyWidth and (env.bodyWidth - 10) or nil })

    local function AnyoneShown()

        return not sel.matchAll and sel.dispellable and (sel.dispellableMode == "ALL" or sel.dispellableMode == "ANY")
    end

    local function MatchShowOff(r)
        if not sel.matchAll then return nil end
        if r.show == "nonPlayer" then
            return function() return (sel.fromPlayer or sel.mine) and not sel.nonPlayer end
        elseif r.show == "fromPlayer" or r.show == "mine" then
            return function() return sel.nonPlayer and not sel[r.show] end
        end
    end

    local function AllDispelHidden()
        return sel.hideDispellable and (sel.dispellableMode == "ALL" or sel.dispellableMode == "ANY") and true or false
    end
    for i, section in ipairs(DebuffRowSections()) do
        if i > 1 then place(GUI:CreateSeparator(host, { width = rowWidth }), 12, { indent = 8 }) end
        local moot = section.byAll and AnyoneShown or nil
        place(GUI:CreateShowHideHeader(host, section.caption, sel, { showOffWhen = moot }), 24,
            { indent = 8, gap = 4, width = rowWidth })
        for _, r in ipairs(section.rows) do
            local row = GUI:CreateShowHideRow(host, r.label, sel, r.show, r.hide, StructuralDebuffGroupRefresh,
                { plain = true, showOffWhen = (section.byAll and AnyoneShown) or MatchShowOff(r), hideOffWhen = r.hideOffWhen,
                  offWhen = r.offWhen or (section.byAll and AllDispelHidden) or nil })
            row.tooltip = r.tooltip
            place(row, 26, { indent = 8, width = rowWidth })
            if r.show == "dispellable" then







                if sel.dispellableMode == "ANY" then
                    sel.dispellableMode = "ALL"
                end
                local modeDrop = GUI:CreateDropdown(host, L["Dispellable"], {
                    PLAYER = L["By Me"],
                    ALL    = L["All"],
                    _order = { "PLAYER", "ALL" },
                }, sel, "dispellableMode", StructuralDebuffGroupRefresh)
                modeDrop.tooltip = L["Which debuffs the Dispellable row means."]
                    .. "\n|cffffffff" .. L["By Me"] .. ":|r " .. L["ones you can dispel."]
                    .. "\n|cffffffff" .. L["All"] .. ":|r " .. L["any debuff with a dispel type."]

                modeDrop.disableOn = function() return not (sel.dispellable or sel.hideDispellable) end
                modeDrop:SetEnabled(not not (sel.dispellable or sel.hideDispellable))
                place(modeDrop, 54, { indent = 8, width = env.bodyWidth and (env.bodyWidth - 30) or nil })
            end
        end
    end
    place(GUI:CreateSeparator(host, { width = rowWidth }), 12, { indent = 8 })

    local hideLongCb = GUI:CreateCheckbox(host, L["Hide Long Debuffs"], sel, "hideLong", StructuralDebuffGroupRefresh)
    hideLongCb.tooltip = L["Hide debuffs whose total duration is longer than the threshold. Debuffs with no duration (permanent auras) are also hidden while this is on."]
    place(hideLongCb, 26, { indent = 8, width = false, gap = 4 })




    local unitDB = setmetatable({}, {
        __index = function(_, k) if k == "hideLongUnit" then return sel.hideLongUnit or "MINUTES" end end,
        __newindex = function(_, k, v) sel[k] = v end,
    })
    local unitDrop = GUI:CreateDropdown(host, L["Threshold Unit"], {
        MINUTES = L["Minutes"],
        SECONDS = L["Seconds"],
        _order = { "MINUTES", "SECONDS" },
    }, unitDB, "hideLongUnit", StructuralDebuffGroupRefresh)
    unitDrop.disableOn = function() return not sel.hideLong end
    unitDrop:SetEnabled(not not sel.hideLong)
    place(unitDrop, 54, { indent = 8, width = env.bodyWidth and (env.bodyWidth - 10) or nil })

    local minSlider
    if sel.hideLongUnit == "SECONDS" then
        minSlider = GUI:CreateSlider(host, L["Hide Longer Than (seconds)"], 1, 60, 1,
            sel, "hideLongSeconds", LayoutDebuffGroupRefresh)
    else
        minSlider = GUI:CreateSlider(host, L["Hide Longer Than (minutes)"], 1, 30, 1,
            sel, "hideLongMinutes", LayoutDebuffGroupRefresh)
    end
    minSlider.disableOn = function() return not sel.hideLong end
    minSlider:SetEnabled(not not sel.hideLong)
    place(minSlider, 54, { indent = 8, width = env.bodyWidth and (env.bodyWidth - 10) or nil })


    local keepCb = GUI:CreateCheckbox(host, L["Keep important debuffs"], sel, "keepImportant", StructuralDebuffGroupRefresh)
    keepCb.tooltip = L["Boss, Role, and Priority debuffs stay visible even when their duration is over the threshold."]

    local function KeepOff() return not sel.hideLong or not (sel.boss or sel.role or sel.priority) end
    keepCb.disableOn = KeepOff
    keepCb:SetEnabled(not KeepOff())
    place(keepCb, 26, { indent = 8, width = false })

    local permCb = GUI:CreateCheckbox(host, L["Hide Permanent Auras"], sel, "hidePermanent", StructuralDebuffGroupRefresh)
    permCb.tooltip = L["Hide debuffs with no duration, such as auras that last until cancelled. Hide Long Debuffs also hides these while it is on."]

    permCb.disableOn = function() return sel.hideLong end
    permCb:SetEnabled(not sel.hideLong)
    place(permCb, 26, { indent = 8, width = false })
end


local function CollectDebuffGroupSections(group)
    local out = {}
    out[#out + 1] = { header = L["Categories"], caption = L["CATEGORIES"],
                      build = function(env) BuildDebuffCategories(env, group) end }
    out[#out + 1] = { header = L["Placement"], caption = L["PLACEMENT"], gap = 10,
                      build = function(env) BuildGroupPlacement(env, group) end }
    out[#out + 1] = { header = L["Growth"], caption = L["GROWTH"], gap = 10,
                      build = function(env) BuildGroupGrowth(env, group, "debuff") end }
    return out
end
P.CollectDebuffGroupSections = CollectDebuffGroupSections















local function AddDebuffGroup()
    local group = CreateDebuffGroup()
    if group then
        expandedGroups["dgroup:" .. group.id] = true


        S.SwitchTab("layout")
        RefreshPlacedIndicators()
        DF:InvalidateAuraLayout()
        DF:UpdateAllFrames()
        if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
            DF.AuraDesigner.Engine:ForceRefreshAllFrames()
        end
    end
end

local function DebuffGroupCards()
    return {
        {
            key   = "debuff",
            title = L["Debuff Group"],
            desc  = L["Blizzard's debuff categories"],
            art   = { kind = "iconRow", ghost = true,
                      colors = { {0.66,0.27,0.25}, {0.66,0.27,0.25}, {0.66,0.27,0.25} } },
            onClick = AddDebuffGroup,
        },
    }
end

















S.BuildAddDebuffGroupPane = function(host, opts)
    opts = opts or {}
    local W = opts.width or 260
    local gc = { r = 0.91, g = 0.66, b = 0.25 }

    local y = 0
    if not opts.onPage then
        CreateNumberedHeading(host, 1, L["WHICH KIND OF GROUP?"], y, W)
        y = y - 20
    end




    local defs = DebuffGroupCards()


    local cols = opts.onPage and max(#defs, 2) or #defs
    local tileW = floor((W - GROUP_TILE_GAP * (cols - 1)) / cols)
    local rowH = 0
    for i, def in ipairs(defs) do
        local onPick = def.onClick
        local colors, ghost = def.art.colors, def.art.ghost
        local tile = CreateFrameTile(host, {
            width = tileW, picHeight = GROUP_TILE_PIC_H,
            label = def.title, accent = gc,
            tooltip = { title = def.title, lines = { def.desc } },
            Paint = function(pv) PaintIconRowOnThumb(pv, colors, ghost) end,
            onClick = function()
                if opts.gate and not opts.gate() then return end
                if opts.Close then opts.Close() end
                onPick()
            end,
        })
        tile:SetPoint("TOPLEFT", (i - 1) * (tileW + GROUP_TILE_GAP), y)
        if opts.blocked then tile:SetTileState("disabled") end
        rowH = max(rowH, tile.layoutHeight or 68)
    end
    y = y - (rowH + 2)

    local h = max(-y + 2, 1)
    host:SetHeight(h)
    if opts.SetHeight then opts.SetHeight(h) end
    return h
end







S.BuildDebuffGroupsHeadArea = function(parent, yPos)



    local hasGroups = #DebuffGroupsRead() > 0





    yPos = S.BuildAddTiles(parent, yPos, "debuff")


    if not hasGroups then
        local intro = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        intro:SetPoint("TOPLEFT", 8, yPos)
        intro:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
        intro:SetJustifyH("LEFT")
        intro:SetWordWrap(true)
        intro:SetText(L["A row of icons that arranges itself as auras come and go."])
        intro:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        yPos = yPos - 34
    end

    if hasGroups then



        local dedupHint = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        dedupHint:SetPoint("TOPLEFT", 8, yPos)
        dedupHint:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
        dedupHint:SetJustifyH("LEFT")
        dedupHint:SetWordWrap(true)
        dedupHint:SetText(L["Categories shown here are hidden from the main debuff bar automatically."])
        dedupHint:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        yPos = yPos - 30


















        local adDBForDedup = GetAuraDesignerDB()
        if adDBForDedup then


            local function StructuralDedupRefresh()
                S.SwitchTab("layout")
                RefreshPlacedIndicators()
                DF:InvalidateAuraLayout()
                DF:UpdateAllFrames()
                local E = DF.AuraDesigner and DF.AuraDesigner.Engine
                if E and E.ForceRefreshAllFrames then E:ForceRefreshAllFrames() end
            end
            local dgDedup = GUI:CreateCheckbox(parent, L["Hide Duplicates Between Groups"], nil, nil,
                StructuralDedupRefresh,
                function() return adDBForDedup.debuffGroupDedup ~= false end,
                function(v) adDBForDedup.debuffGroupDedup = v and true or false end)
            dgDedup.tooltip = L["When a group shows all of a category, groups further down the list leave it out. A group that narrows a category (with Hide ticks, Hide Long Debuffs or Hide Permanent Auras) does not, so its debuffs can also appear in later groups. Turn off to let every matching group show them."]
            dgDedup:SetPoint("TOPLEFT", 8, yPos)
            yPos = yPos - 28
        end
    end

    return yPos
end

S.BuildDebuffGroupsTab = function()
    if not S.tabContentFrame then return end
    local parent = S.tabContentFrame
    local yPos = S.BuildDebuffGroupsHeadArea(parent, -10)




    local function StructuralDebuffGroupRefresh()
        S.SwitchTab("layout")
        RefreshPlacedIndicators()
        DF:InvalidateAuraLayout()
        DF:UpdateAllFrames()
        if DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
            DF.AuraDesigner.Engine:ForceRefreshAllFrames()
        end
    end

    local groups = DebuffGroupsRead()

    if #groups > 0 then

        local groupsHeader = parent:CreateFontString(nil, "OVERLAY")
        GUI:SetSettingsFont(groupsHeader, 9, "")
        groupsHeader:SetPoint("TOPLEFT", 8, yPos)
        groupsHeader:SetText(L["DEBUFF GROUPS"])
        groupsHeader:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        yPos = yPos - 16


        local stack = CreateCardStack(parent, yPos)

        for _, group in ipairs(groups) do
            local cardKey = "dgroup:" .. group.id
            local isExpanded = expandedGroups[cardKey] or false
            local capturedGroupID = group.id


            local card, header, chevron, chrome = CreateCardShell(parent, {
                yPos          = yPos,
                expanded      = isExpanded,
            })
            stack:Add(card)


            chrome.title:SetText(group.name)
            chrome:SetSummary(S.DebuffGroupSummary(group))

            chrome:LayoutText(chevron, GUI.SectionCard.titleGap, 52)



            local delBtn = GUI:CreateCloseButton(header, {
                size = 22,
                onClick = function()
                    DeleteDebuffGroup(capturedGroupID)
                    StructuralDebuffGroupRefresh()
                end,
            })
            delBtn:SetPoint("RIGHT", -4, 0)
            delBtn:SetFrameLevel(header:GetFrameLevel() + 2)




            local mediaPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
            local eyeBtn = DF.GUI:CreateGlyphButton(header, { size = 18 })
            eyeBtn:SetPoint("RIGHT", delBtn, "LEFT", -4, 0)
            local function shown() return group.enabled ~= false end


            local function updateEyeIcon()
                if shown() then
                    eyeBtn:SetGlyph(mediaPath .. "visibility.png", { 0.95, 0.95, 0.95 })
                else
                    eyeBtn:SetGlyph(mediaPath .. "visibility_off.png", { 0.45, 0.45, 0.45 })
                end
                eyeBtn:SetGlyphHover(shown())
            end
            updateEyeIcon()
            eyeBtn:RegisterForClicks("LeftButtonUp")
            eyeBtn:SetFrameLevel(header:GetFrameLevel() + 2)
            eyeBtn:SetScript("OnClick", function()
                group.enabled = (group.enabled == false) and true or false
                updateEyeIcon()
                StructuralDebuffGroupRefresh()
            end)
            if not shown() then
                chrome:SetDimmed(true)
            end


            header:SetScript("OnClick", function()
                expandedGroups[cardKey] = not expandedGroups[cardKey]
                S.SwitchTab("layout")
            end)

            local totalCardH = P.CardHeaderHeight()
            local cardHeaderH = totalCardH


            if isExpanded then
                local body = P.CreateCardBody(card, header)

                local by = -10
                local bodyWidth = (S.tabContentFrame and S.tabContentFrame:GetWidth() or 260) - 24
                if bodyWidth < 100 then bodyWidth = 240 end

                EnsureDebuffSelection(group)


                local nameLabel = body:CreateFontString(nil, "OVERLAY")
                GUI:SetSettingsFont(nameLabel, 8, "")
                nameLabel:SetPoint("TOPLEFT", 8, by)
                nameLabel:SetText(L["GROUP NAME"])
                nameLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                by = by - 16

                local nameEdit = CreateFrame("EditBox", nil, body, "BackdropTemplate")
                nameEdit:SetHeight(22)
                nameEdit:SetPoint("TOPLEFT", 8, by)
                nameEdit:SetPoint("RIGHT", body, "RIGHT", -8, 0)
                nameEdit:SetAutoFocus(false)
                nameEdit:SetText(group.name)
                nameEdit:SetMaxLetters(30)
                GUI:StyleEditBox(nameEdit, {})
                nameEdit:SetScript("OnEnterPressed", function(self)
                    local val = self:GetText()
                    if val and val ~= "" then
                        group.name = val
                    end
                    self:ClearFocus()

                    S.SwitchTab("layout")
                    RefreshPlacedIndicators()
                end)
                nameEdit:SetScript("OnEscapePressed", function(self)
                    self:SetText(group.name)
                    self:ClearFocus()
                end)
                by = by - 32



                by = RunCardSections(body, bodyWidth, by, CollectDebuffGroupSections(group))


                by = by - 10
                by = AddGroupAppearanceSection(body, group, bodyWidth, by, cardKey, true)


                body.dfAD_ReflowCard = function(newBy)
                    local h = -newBy + 12
                    body:SetHeight(h)
                    card:SetHeight(cardHeaderH + h)
                    stack:Reflow()
                end

                local bodyH = -by + 12
                body:SetHeight(bodyH)
                totalCardH = totalCardH + bodyH
            end

            card:SetHeight(totalCardH)
            yPos = yPos - totalCardH - P.CardGap()
        end
    end

    parent:SetHeight(max(-yPos + 20, 200))
end
















local function ApplyEnabledState()
    if not S.mainFrame then return end
    local adEnabled = P.EditTargetEnabled()
    if S.enableBanner then
        S.enableBanner.checkbox:SetChecked(adEnabled)
    end
    local split = S.mainFrame.splitContainer
    if not split then return end
    if not adEnabled then
        if not S.mainFrame.disabledOverlay then


            local overlay = GUI:CreateDisabledOverlay(split, {
                label = L["Aura Designer is disabled"],
            })
            overlay:SetAllPoints()
            S.mainFrame.disabledOverlay = overlay
        end
        S.mainFrame.disabledOverlay:Show()
    elseif S.mainFrame.disabledOverlay then
        S.mainFrame.disabledOverlay:Hide()
    end
end








local function BuildAuraDesignerIsland(guiRef, pageRef, dbRef, opts)
    local prevDB = S.db
    local prevTarget = S.editTarget
    S.page = pageRef
    S.db = dbRef



    S.editTarget = opts and opts.target or nil
    S.buildOpts = opts
    pageRef.dfADArgs = { db = dbRef, opts = opts }
    local edit = P.EditTarget()

    local parent = S.page.child








    local _adFDB = edit.db or {}
    local _adW, _adH = _adFDB.frameWidth or 125, _adFDB.frameHeight or 64



    local _adLayout = edit.mode and (DF.AutoProfilesUI and (DF.AutoProfilesUI.editingProfile or DF.AutoProfilesUI.activeRuntimeProfile)) or nil


    local _adPreset = edit.name





    local _adEditing = edit.mode and (DF.AutoProfilesUI and DF.AutoProfilesUI.IsEditing and DF.AutoProfilesUI:IsEditing()) or false










    local sameOwner = (S.mainFrameOwner == pageRef)
    if S.mainFrame and sameOwner and prevDB == dbRef and prevTarget == S.editTarget
       and S.mainFrame.dfBuiltFrameW == _adW and S.mainFrame.dfBuiltFrameH == _adH
       and S.mainFrame.dfBuiltLayout == _adLayout
       and S.mainFrame.dfBuiltPreset == _adPreset
       and S.mainFrame.dfBuiltEditing == _adEditing then








        if S.pendingBuffTab then
            S.activeBuffTab = S.pendingBuffTab
            S.pendingBuffTab = nil
        end
        S.mainFrame:SetParent(parent)
        S.mainFrame:SetAllPoints()
        S.mainFrame:Show()
        DF:AuraDesigner_RefreshPage()
        return
    end


    if S.mainFrame then
        S.rebuilding = true
        S.mainFrame:Hide()
        S.mainFrame:SetParent(nil)
        S.rebuilding = nil
    end
    wipe(placedIndicators)
    wipe(expandedCards)
    wipe(effectCardPool)




    if DF.IsPIHelperAvailable and DF.IsPIHelperAvailable() and P.PIH_Sweep then P.PIH_Sweep() end

    S.activeTab = "effects"







    S.activeBuffTab = S.pendingBuffTab or "my"
    S.pendingBuffTab = nil
    S.activeFilter = "all"



    S.adPickerDirty = false
    S.adPickerHandle = nil


    local BANNER_H = 68
    local BUFFTAB_H = 30
    local SECTION_GAP = 8




    S.mainFrame = CreateFrame("Frame", nil, parent)
    S.mainFrame:SetAllPoints()


    S.mainFrame.dfBuiltFrameW = _adW
    S.mainFrame.dfBuiltFrameH = _adH
    S.mainFrame.dfBuiltLayout = _adLayout
    S.mainFrame.dfBuiltPreset = _adPreset
    S.mainFrame.dfBuiltEditing = _adEditing



    S.mainFrameOwner = pageRef








    S.mainFrame:HookScript("OnHide", ClearPlacedIndicators)






    S.mainFrame:HookScript("OnHide", function()
        if not S.rebuilding then S.editTarget = nil end
    end)



















    if GUI.PinChildToViewport then GUI.PinChildToViewport(S.page) end
    S.page.RefreshStates = function(self)
        local pageH = self:GetHeight()
        self.child:SetHeight(pageH)





        local args = self.dfADArgs
        if S.mainFrameOwner ~= self then
            BuildAuraDesignerIsland(GUI, self, args and args.db, args and args.opts)
            return
        end



        local want = args and args.opts and args.opts.target or nil
        if S.editTarget ~= want then
            S.editTarget, S.buildOpts = want, args and args.opts
            self._lastRefreshStatesH = nil
        end



        local newW = GUI.contentFrame and GUI.PageChildWidth(GUI.contentFrame:GetWidth()) or nil
        if self.child and newW then
            self.child:SetWidth(newW)
        end

        local parentScroll = self:GetParent()
        if parentScroll and parentScroll.SetVerticalScroll then
            parentScroll:SetVerticalScroll(0)
        end



        if self._lastRefreshStatesH == pageH and self._lastRefreshStatesW == newW then





            if S.placedCleared then
                RefreshPlacedIndicators()
                RefreshPreviewEffects()
            end
            return
        end
        self._lastRefreshStatesH = pageH
        self._lastRefreshStatesW = newW
        DF:AuraDesigner_RefreshPage()
    end

    local yPos = -8




    if _adEditing then
        yPos = -56
    end




    S.enableBanner = CreateEnableBanner(S.mainFrame)
    S.enableBanner:SetPoint("TOPLEFT", S.mainFrame, "TOPLEFT", 0, yPos)
    S.enableBanner:SetPoint("TOPRIGHT", S.mainFrame, "TOPRIGHT", 0, yPos)












    if GUI.CreateDesignerPresetBar then
        local barOpts = {
            kind = "aura",
            iconButtons = true,
            getMode = function() return P.EditTarget().mode or "party" end,
            onChange = function()
                local tgt = S.editTarget
                if tgt and tgt.onChange then tgt.onChange() end




                if C_Timer and C_Timer.After then
                    C_Timer.After(0, function()
                        if DF.BuildAuraDesignerPage then DF.BuildAuraDesignerPage(GUI, S.page, S.db, nil, nil, S.buildOpts) end
                        DF:InvalidateAuraLayout()
                        DF:UpdateAllFrames()
                        local E = DF.AuraDesigner and DF.AuraDesigner.Engine
                        if E and E.ForceRefreshAllFrames then E:ForceRefreshAllFrames() end
                    end)
                end
            end,
        }

        for k, v in pairs(S.editTarget and S.editTarget.bar or {}) do barOpts[k] = v end
        local presetBar = GUI:CreateDesignerPresetBar(S.enableBanner, barOpts)


        presetBar:SetPoint("LEFT", S.enableBanner, "LEFT", 10, -18)
        presetBar:SetPoint("RIGHT", S.enableBanner, "RIGHT", -10, -18)
        S.enableBanner.presetBar = presetBar
    end

    yPos = yPos - (BANNER_H + SECTION_GAP)








    local buffTabBar = CreateFrame("Frame", nil, S.mainFrame)
    buffTabBar:SetHeight(BUFFTAB_H)
    buffTabBar:SetPoint("TOPLEFT", S.mainFrame, "TOPLEFT", 0, yPos)
    buffTabBar:SetPoint("TOPRIGHT", S.mainFrame, "TOPRIGHT", 0, yPos)







    local SPEC_W_MAX, SPEC_W_MIN, SPEC_GAP = 215, 150, 8
    local function SpecSliceWidth(w)
        return max(SPEC_W_MIN, min(SPEC_W_MAX, floor((w or 0) * 0.35)))
    end
    local specHost = CreateFrame("Frame", nil, buffTabBar)
    specHost:SetPoint("TOPRIGHT", buffTabBar, "TOPRIGHT", -3, 0)
    specHost:SetPoint("BOTTOMRIGHT", buffTabBar, "BOTTOMRIGHT", -3, 0)
    specHost:SetWidth(SpecSliceWidth(buffTabBar:GetWidth()))
    buffTabBar:SetScript("OnSizeChanged", function(_, w)
        if w and w > 10 then specHost:SetWidth(SpecSliceWidth(w)) end
    end)
    local poolHost = CreateFrame("Frame", nil, buffTabBar)
    poolHost:SetPoint("TOPLEFT", buffTabBar, "TOPLEFT", 0, 0)
    poolHost:SetPoint("BOTTOMLEFT", buffTabBar, "BOTTOMLEFT", 0, 0)
    poolHost:SetPoint("RIGHT", specHost, "LEFT", -SPEC_GAP, 0)


    S.BuildPoolStrip(poolHost)
    S.BuildSpecPicker(specHost)

    yPos = yPos - (BUFFTAB_H + SECTION_GAP)








    local SPLIT_GAP, LEFT_FLOOR = 6, 300
    local function SplitLeftWidth(total)
        local need = max(LEFT_FLOOR, GUI.DesignerPreviewWidth and GUI.DesignerPreviewWidth() or 0)
        if total - SPLIT_GAP - need < need then return floor((total - SPLIT_GAP) / 2) end
        return need
    end
    local function SplitRightWidth(total) return total - SPLIT_GAP - SplitLeftWidth(total) end
    local splitContainer = CreateFrame("Frame", nil, S.mainFrame)
    splitContainer:SetPoint("TOPLEFT", S.mainFrame, "TOPLEFT", 0, yPos)
    splitContainer:SetPoint("BOTTOMRIGHT", S.mainFrame, "BOTTOMRIGHT", 0, 0)
    S.mainFrame.splitContainer = splitContainer


    S.leftPanel = CreateFrame("Frame", nil, splitContainer, "BackdropTemplate")
    S.leftPanel:SetPoint("TOPLEFT", 0, 0)
    S.leftPanel:SetPoint("BOTTOMLEFT", 0, 0)



    GUI:CreatePanelBackdrop(S.leftPanel, {border = false})


    S.framePreview = CreateFramePreview(S.leftPanel, 0, nil)


    S.rightPanel = CreateFrame("Frame", nil, splitContainer, "BackdropTemplate")
    S.rightPanel:SetPoint("TOPRIGHT", 0, 0)
    S.rightPanel:SetPoint("BOTTOMRIGHT", 0, 0)
    S.rightPanel:SetPoint("LEFT", S.leftPanel, "RIGHT", SPLIT_GAP, 0)

    local function ApplySplit(total)
        if not total or total < 100 then return end
        S.leftPanel:SetWidth(SplitLeftWidth(total))
    end
    local splitStartW = parent:GetWidth()
    if splitStartW < 100 then
        splitStartW = GUI.PageChildWidth(GUI.contentFrame and GUI.contentFrame:GetWidth() or 600)
    end
    ApplySplit(splitStartW)
    splitContainer:SetScript("OnSizeChanged", function(_, w) ApplySplit(w) end)
    GUI:CreatePanelBackdrop(S.rightPanel, {borderColor = {r = C_BORDER.r, g = C_BORDER.g, b = C_BORDER.b, a = 0.5}})





    S.tabBar = CreateFrame("Frame", nil, S.rightPanel, "BackdropTemplate")
    S.tabBar:SetHeight(28)

    S.tabBar:SetPoint("TOPLEFT", 4, -4)
    S.tabBar:SetPoint("TOPRIGHT", -4, -4)


    local tabBaseline = S.tabBar:CreateTexture(nil, "ARTWORK")
    tabBaseline:SetTexture("Interface\\Buttons\\WHITE8x8")
    tabBaseline:SetHeight(1)
    tabBaseline:SetPoint("BOTTOMLEFT", 0, 0)
    tabBaseline:SetPoint("BOTTOMRIGHT", 0, 0)
    tabBaseline:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)









    local TAB_GAP = 4
    local TAB_DEFS = {
        { key = "effects", label = L["Effects"],       accent = nil },
        { key = "layout",  label = L["Layout Groups"], accent = { r = 0.91, g = 0.66, b = 0.25 } },
        { key = "global",  label = L["Global"],        accent = { r = 0.51, g = 0.86, b = 0.51 } },
    }

    wipe(tabButtons)
    for i, def in ipairs(TAB_DEFS) do
        local btn = CreateFrame("Button", nil, S.tabBar, "BackdropTemplate")
        btn:SetHeight(28)
        if i == 1 then
            btn:SetPoint("TOPLEFT", 0, 0)
        else
            btn:SetPoint("TOPLEFT", tabButtons[TAB_DEFS[i-1].key], "TOPRIGHT", TAB_GAP, 0)
        end
        local provW = parent:GetWidth()
        if provW < 100 and GUI and GUI.contentFrame then provW = GUI.contentFrame:GetWidth() end
        if provW < 100 then provW = 600 end
        btn:SetWidth(max(60, floor((SplitRightWidth(provW) - (#TAB_DEFS - 1) * TAB_GAP) / #TAB_DEFS)))


        GUI:StyleButton(btn, { tab = true, text = def.label, accent = def.accent, font = "DFFontHighlight" })
        btn.label = btn.Text

        btn.tabKey = def.key
        btn:SetScript("OnClick", function(self)
            if self.dfDisabled then return end
            S.SwitchTab(self.tabKey)
        end)



        if def.key == "effects" then
            btn:HookScript("OnEnter", function(self)
                if self.dfDisabled then
                    GUI:ShowTooltip(self, {
                        title = L["Effects"],
                        lines = { L["Not available for Debuffs. Use Layout Groups instead."] },
                    })
                end
            end)
            btn:HookScript("OnLeave", function() GUI:HideTooltip() end)
        end

        tabButtons[def.key] = btn
    end
    UpdateLayoutTabState()





    S.tabBar:SetScript("OnSizeChanged", function()
        if P.ApplySubTabStrip then P.ApplySubTabStrip() end
    end)


    S.tabScrollFrame = CreateFrame("ScrollFrame", nil, S.rightPanel, "ScrollFrameTemplate")
    S.tabScrollFrame:SetPoint("TOPLEFT", S.tabBar, "BOTTOMLEFT", 0, 0)
    S.tabScrollFrame:SetPoint("BOTTOMRIGHT", -22, 0)

    S.tabContentFrame = CreateFrame("Frame", nil, S.tabScrollFrame)


    local earlyW = parent:GetWidth()
    if earlyW < 100 then
        earlyW = GUI.PageChildWidth(GUI.contentFrame and GUI.contentFrame:GetWidth() or 600)
    end
    S.tabContentFrame:SetWidth(max(1, SplitRightWidth(earlyW) - 22))
    S.tabContentFrame:SetHeight(800)
    S.tabScrollFrame:SetScrollChild(S.tabContentFrame)
    DF.GUI.StyleScrollBar(S.tabScrollFrame)


    S.tabScrollFrame:SetScript("OnSizeChanged", function(self, w, h)
        S.tabContentFrame:SetWidth(w)
    end)


    local SCROLL_STEP = 30
    S.tabScrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local maxScroll = max(0, self:GetVerticalScrollRange())
        local newScroll = max(0, min(maxScroll, current - (delta * SCROLL_STEP)))
        self:SetVerticalScroll(newScroll)
    end)
    S.tabContentFrame:EnableMouseWheel(true)
    S.tabContentFrame:SetScript("OnMouseWheel", function(self, delta)
        local p = self:GetParent()
        if p and p:GetScript("OnMouseWheel") then
            p:GetScript("OnMouseWheel")(p, delta)
        end
    end)











    local parentW = parent:GetWidth()
    if parentW < 100 and GUI and GUI.contentFrame then parentW = GUI.contentFrame:GetWidth() end
    if parentW < 100 then parentW = UIParent:GetWidth() / 2 end
    local initW = SplitRightWidth(parentW) - 22
    if initW > 50 then
        S.tabContentFrame:SetWidth(initW)
    end





    S.SwitchTab((P.CoerceTabForPool and P.CoerceTabForPool("effects")) or "effects")
    C_Timer.After(0, function()


        if S.tabBar and S.tabBar:IsVisible() and P.ApplySubTabStrip then
            P.ApplySubTabStrip()
        end
    end)
    RefreshPlacedIndicators()
    RefreshPreviewEffects()

    ApplyEnabledState()
end









function DF.BuildAuraDesignerPage(guiRef, pageRef, dbRef, Add, AddSpace, opts)
    return BuildAuraDesignerIsland(guiRef, pageRef, dbRef, opts)
end







function DF:AuraDesigner_IsPageShown()
    local f = S.mainFrame
    return f and f.IsVisible and f:IsVisible() and true or false
end

function DF:AuraDesigner_RefreshPage()
    if not S.mainFrame then return end




    if S.framePreview and S.framePreview.RefreshGeometry then
        S.framePreview.RefreshGeometry()
    end


    local editingOffset = 0
    if not S.editTarget and DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then
        editingOffset = 50
    end
    S.mainFrame:ClearAllPoints()
    S.mainFrame:SetPoint("TOPLEFT", S.mainFrame:GetParent(), "TOPLEFT", 0, -editingOffset)
    S.mainFrame:SetPoint("BOTTOMRIGHT", S.mainFrame:GetParent(), "BOTTOMRIGHT", 0, 0)


    local currentSpec = ResolveSpec()
    if currentSpec ~= S.selectedSpec then
        S.selectedSpec = currentSpec
    end



    if S.framePreview then
        local resolvedSpec = currentSpec or S.selectedSpec
        local specInfoEntry = resolvedSpec and DF.AuraDesigner.SpecInfo[resolvedSpec]
        local classToken = specInfoEntry and specInfoEntry.class
        local classColor = classToken and RAID_CLASS_COLORS[classToken]
        if classColor then
            S.framePreview:SetBackdropBorderColor(classColor.r, classColor.g, classColor.b, 0.5)
        else
            S.framePreview:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
        end
    end







    if P.SyncPoolTabs then P.SyncPoolTabs() end
    if P.UpdateLayoutTabState then P.UpdateLayoutTabState() end


    if S.activeTab and S.SwitchTab then
        S.SwitchTab(S.activeTab)
    end


    RefreshPlacedIndicators()
    RefreshPreviewEffects()

    ApplyEnabledState()


    UpdateSpecDropdownState()


    local buffsPage = GUI and GUI.Pages and GUI.Pages["auras_buffs"]
    if buffsPage and buffsPage.RefreshStates then
        buffsPage:RefreshStates()
    end







    if DF.AuraContainer and DF.AuraContainer.IsSupported and DF.AuraContainer.IsSupported()
        and DF.InvalidateAuraLayout then
        DF:InvalidateAuraLayout()
    end
end
