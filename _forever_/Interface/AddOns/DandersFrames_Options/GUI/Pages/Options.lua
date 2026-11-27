





local DF = DandersFrames
local format = string.format





function DF:SetupGUIPages(GUI, CreateCategory, CreateSubTab, BuildPage)
    local L = DF.L





    local function AddColorsPageLink(group, parent)



        local note = GUI:CreateColorsPageLink(parent, GUI:GroupInnerWidth(group))
        group:AddWidget(note, (note.layoutHeight or 16) + 2)
        return note
    end










    local function CreateCopyButton(parent, prefixes, sectionName, pageId)
        if pageId then
            DF.SectionRegistry[pageId] = prefixes
        end











        if type(prefixes) ~= "table" or #prefixes == 0 then
            local empty = CreateFrame("Frame", nil, parent)
            empty:SetSize(1, 1)
            empty.layoutHeight = 0
            return empty
        end

        local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        btn:SetSize(115, 26)


        GUI:StyleButton(btn, {
            icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\content_copy.png", size = 18, color = { r = 0.9, g = 0.9, b = 0.9 } },
            text = L["Copy to Raid"],
        })
        

        local linkBtn
        if pageId then
            linkBtn = CreateFrame("Button", nil, btn, "BackdropTemplate")
            linkBtn:SetSize(120, 26)



            linkBtn:SetPoint("RIGHT", btn, "LEFT", GUI.SnapLen(linkBtn, -4), 0)


            GUI:StyleButton(linkBtn, {
                fadeActiveText = true,

                icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\sync_disabled.png", size = 18, color = { r = 0.9, g = 0.9, b = 0.9 } },
                text = L["Sync with Raid"],
            })
        end


        local function UpdateAppearance()
            local mode = GUI.SelectedMode or "party"

            if mode == "party" then
                btn.Text:SetText(L["Copy to Raid"])
            else
                btn.Text:SetText(L["Copy to Party"])
            end

            btn:SetWidth(GUI.SnapLenUp(btn, math.ceil(btn.Text:GetStringWidth()) + 36))


            btn.Text:SetTextColor(0.9, 0.9, 0.9)
            btn.Icon:SetVertexColor(0.9, 0.9, 0.9)

            if linkBtn then
                local dest = mode == "party" and L["Raid"] or L["Party"]
                local isLinked = DF.db and DF.db.linkedSections and DF.db.linkedSections[pageId]


                linkBtn:SetActive(isLinked)
                linkBtn.Icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. (isLinked and "sync" or "sync_disabled") .. ".png")
                linkBtn.Text:SetText(isLinked and format(L["Synced with %s"], dest) or format(L["Sync with %s"], dest))
                linkBtn.Text:SetTextColor(0.9, 0.9, 0.9)
                linkBtn.Icon:SetVertexColor(0.9, 0.9, 0.9)
                linkBtn:SetWidth(GUI.SnapLenUp(linkBtn, math.ceil(linkBtn.Text:GetStringWidth()) + 36))
            end
        end
        











        btn.refreshContent = UpdateAppearance
        btn.UpdateModeText = UpdateAppearance
        btn.rightAlign = true


        btn.dfCopyRow = { prefixes = prefixes, sectionName = sectionName, pageId = pageId }
        

        btn:HookScript("OnEnter", function(self)
            local mode = GUI.SelectedMode or "party"
            local src = mode == "party" and L["Party"] or L["Raid"]
            local dest = mode == "party" and L["Raid"] or L["Party"]
            GUI:ShowTooltip(self, {
                title = format(L["Copy %s Settings"], sectionName),
                lines = {
                    format(L["Copies these settings from %s to %s."], src, dest),
                },
            })
        end)
        btn:HookScript("OnLeave", function()
            GUI:HideTooltip()
            UpdateAppearance()
        end)
        
        btn:SetScript("OnClick", function()
            local mode = GUI.SelectedMode or "party"
            local dest = mode == "party" and L["Raid"] or L["Party"]
            DF:ShowPopupAlert({
                title = format(L["Copy %s Settings"], sectionName),
                message = format(L["Copy %s settings to %s?"], sectionName, dest),
                buttons = {
                    {
                        label = L["Copy"],
                        onClick = function()
                            DF:CopySectionSettings(prefixes, mode)

                            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end)


        if linkBtn then
            linkBtn:HookScript("OnEnter", function(self)
                local isLinked = DF.db and DF.db.linkedSections and DF.db.linkedSections[pageId]
                if isLinked then
                    GUI:ShowTooltip(self, {
                        title = format(L["Synced: %s"], sectionName),
                        lines = {
                            format(L["Party & Raid %s settings are synced.\nClick to stop syncing."], sectionName),
                        },
                    })
                else
                    GUI:ShowTooltip(self, {
                        title = format(L["Sync: %s"], sectionName),
                        lines = {
                            format(L["Click to sync Party & Raid %s settings.\nChanges in one mode will automatically apply to the other."], sectionName),
                        },
                    })
                end
            end)
            linkBtn:HookScript("OnLeave", function()
                GUI:HideTooltip()
                UpdateAppearance()
            end)

            linkBtn:SetScript("OnClick", function()
                if not DF.db then return end
                if not DF.db.linkedSections then DF.db.linkedSections = {} end

                if DF.db.linkedSections[pageId] then
                    DF.db.linkedSections[pageId] = nil
                    UpdateAppearance()
                else
                    local mode = GUI.SelectedMode or "party"
                    local dest = mode == "party" and L["Raid"] or L["Party"]
                    DF:ShowPopupAlert({
                        title = format(L["Sync: %s"], sectionName),
                        message = format(L["Sync %s settings?\n\nThis will copy current %s settings to %s and keep them in sync."], sectionName, sectionName, dest),
                        buttons = {
                            {
                                label = L["Sync"],
                                onClick = function()
                                    DF.db.linkedSections[pageId] = true
                                    DF:CopySectionSettings(prefixes, mode)

                                    if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                                end,
                            },
                            { label = L["Cancel"] },
                        },
                    })
                end
            end)
        end
        



        local resetBtn = CreateFrame("Button", nil, btn, "BackdropTemplate")
        resetBtn:SetSize(115, 26)
        local gap = GUI.SnapLen(resetBtn, -4)
        if linkBtn then
            resetBtn:SetPoint("RIGHT", linkBtn, "LEFT", gap, 0)
        else
            resetBtn:SetPoint("RIGHT", btn, "LEFT", gap, 0)
        end



        GUI:StyleButton(resetBtn, {
            tone = "danger",
            icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\refresh.png", size = 18 },
            text = L["Reset Page"],
        })
        resetBtn:SetWidth(GUI.SnapLenUp(resetBtn, math.ceil(resetBtn.Text:GetStringWidth()) + 36))

        resetBtn:HookScript("OnEnter", function(self)
            local mode = GUI.SelectedMode or "party"
            local m = (mode == "party") and L["Party"] or L["Raid"]
            GUI:ShowTooltip(self, {
                title = format(L["Reset: %s"], sectionName),
                lines = {
                    format(L["Reset %s settings on %s mode to defaults. Other settings are not affected."], sectionName, m),
                },
            })
        end)
        resetBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)

        resetBtn:SetScript("OnClick", function()
            local mode = GUI.SelectedMode or "party"
            local m = (mode == "party") and L["Party"] or L["Raid"]
            DF:ShowPopupAlert({
                title = format(L["Reset: %s"], sectionName),
                message = format(L["Reset %s settings to defaults?\n\nThis only affects %s settings on the current %s mode. This cannot be undone."], sectionName, sectionName, m),
                buttons = {
                    {
                        label = L["Reset"],
                        onClick = function()
                            DF:ResetSectionSettings(prefixes, mode)

                            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end)

        UpdateAppearance()


        if not parent.ThemeListeners then parent.ThemeListeners = {} end
        table.insert(parent.ThemeListeners, {UpdateTheme = UpdateAppearance})

        return btn
    end


    GUI.CreateCopyButton = CreateCopyButton










    local function CreateResetOnlyButton(parent, sectionName, onReset, warningText)
        local resetBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        resetBtn:SetSize(115, 26)
        resetBtn.rightAlign = true



        GUI:StyleButton(resetBtn, {
            tone = "danger",
            icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\refresh.png", size = 18 },
            text = L["Reset Page"],
        })
        resetBtn:SetWidth(GUI.SnapLenUp(resetBtn, math.ceil(resetBtn.Text:GetStringWidth()) + 36))

        resetBtn:HookScript("OnEnter", function(self)
            GUI:ShowTooltip(self, {
                title = format(L["Reset: %s"], sectionName),
                lines = {
                    format(L["Reset %s settings to defaults. This cannot be undone."], sectionName),
                },
            })
        end)
        resetBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)

        resetBtn:SetScript("OnClick", function()
            local message = format(L["Reset %s settings to defaults?\n\nThis cannot be undone."], sectionName)
            if warningText and warningText ~= "" then
                message = format(L["Reset %s settings to defaults?\n\n%s\n\nThis cannot be undone."], sectionName, warningText)
            end
            DF:ShowPopupAlert({
                title = format(L["Reset: %s"], sectionName),
                message = message,
                buttons = {
                    {
                        label = L["Reset"],
                        onClick = function()
                            if onReset then onReset() end
                            if GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end)

        return resetBtn
    end

    GUI.CreateResetOnlyButton = CreateResetOnlyButton



    GUI.CategoryOrder = {"general", "display", "bars", "text", "auras", "indicators", "profiles", "debug"}
    



    CreateCategory("general", L["General"])
    



    CreateCategory("display", L["Display"])
    

    local pageVisibility = CreateSubTab("display", "display_visibility", L["Visibility"])
    BuildPage(pageVisibility, function(self, db, Add, AddSpace, AddSyncPoint)
        Add(CreateCopyButton(self.child, {"soloMode", "hidePlayerFrame", "restedIndicator"}, L["Visibility"], "display_visibility"), 25, 2)





















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end








        local function BuildSoloModeGroup(tools2)
            local group, parent = tools2.group, tools2.parent


            if not tools2.hoistToggle then
                local soloMode = group:AddWidget(GUI:CreateCheckbox(parent, L["Solo Mode"], db, "soloMode", function()
                    DF:UpdateAllFrames()
                    DF:UpdateDefaultPlayerFrame()
                end), 30)
                soloMode.hideOn = function() return GUI.SelectedMode == "raid" end
            end

            local restedIndicator = group:AddWidget(GUI:CreateCheckbox(parent, L["Rested Indicator"], db, "restedIndicator", function()
                DF:UpdateRestedIndicator()
            end), 30)
            restedIndicator.hideOn = function() return GUI.SelectedMode == "raid" end
            restedIndicator.disableOn = function(d) return not d.soloMode end
            restedIndicator.tooltip = L["Show rested indicators when in a rested area (inn, city)."]

            local restedIcon = group:AddWidget(GUI:CreateCheckbox(parent, L["    Show ZZZ Icon"], db, "restedIndicatorIcon", function()
                DF:UpdateRestedIndicator()
            end), 30)
            restedIcon.hideOn = function() return GUI.SelectedMode == "raid" end
            restedIcon.disableOn = function(d) return not d.soloMode or not d.restedIndicator end
            restedIcon.tooltip = L["Show the animated ZZZ icon on the player frame."]

            local restedGlow = group:AddWidget(GUI:CreateCheckbox(parent, L["    Show Frame Glow"], db, "restedIndicatorGlow", function()
                DF:UpdateRestedIndicator()
            end), 30)
            restedGlow.hideOn = function() return GUI.SelectedMode == "raid" end
            restedGlow.disableOn = function(d) return not d.soloMode or not d.restedIndicator end
            restedGlow.tooltip = L["Show a pulsing yellow glow around the frame."]

            local soloNote = group:AddWidget(GUI:CreateLabel(parent, L["Solo Mode: Show your player frame when not in a group."], 250), 30)
            soloNote.hideOn = function() return GUI.SelectedMode == "raid" end
        end






        local function ApplyHideSelf()

            if not InCombatLockdown() and DF.partyHeader then
                DF.partyHeader:SetAttribute("showPlayer", not db.hidePlayerFrame)
            end

            if DF.ApplyHeaderSettings then
                DF:ApplyHeaderSettings()
            end
            DF:UpdateAllFrames()
        end

        local function BuildHideSelfGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local hidePlayer = group:AddWidget(GUI:CreateCheckbox(parent, L["Hide Self from Party Frames"], db, "hidePlayerFrame", ApplyHideSelf), 30)
            hidePlayer.hideOn = function() return GUI.SelectedMode == "raid" end
            hidePlayer.tooltip = L["Removes your player frame from the DandersFrames party display."]
        end













        local function SoloModeSummary(d)
            if not d then return "" end
            if not d.restedIndicator then return format("%s %s", L["Rested Indicator"], L["Off"]) end
            local parts = { L["Rested Indicator"] }
            if d.restedIndicatorIcon then parts[#parts + 1] = L["Icon"] end
            if d.restedIndicatorGlow then parts[#parts + 1] = L["Glow"] end
            return table.concat(parts, " \194\183 ")
        end




        Add(tools.SectionControls(self.child), 24, "both")






        local soloBand = OpenSection(L["Solo Mode"], "visibility_solo", 1, SoloModeSummary, nil, nil, nil, {
            db = db, key = "soloMode", label = L["Solo Mode"],
            onChanged = function()
                DF:UpdateAllFrames()
                DF:UpdateDefaultPlayerFrame()
                self:RefreshStates()
            end,
        })
        BuildSoloModeGroup({
            group = soloBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(soloBand)






        local function FrameDisplaySummary(d)
            if not d then return "" end
            return format(d.hidePlayerFrame and L["%s hidden"] or L["%s shown"], L["Self"])
        end
        local displayBand = OpenSection(L["Frame Display"], "visibility_framedisplay", 2, FrameDisplaySummary)
        BuildHideSelfGroup({
            group = displayBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(displayBand)
    end)

    if GUI.Tabs and GUI.Tabs["display_visibility"] then
        GUI.Tabs["display_visibility"].partyOnly = true
    end
    

    local pageTooltips = CreateSubTab("display", "display_tooltips", L["Tooltips"])
    BuildPage(pageTooltips, function(self, db, Add, AddSpace, AddSyncPoint)

        Add(CreateCopyButton(self.child, {"tooltip"}, L["Tooltips"], "display_tooltips"), 25, 2)
        




        local TIP_ANCHOR_TO = L["What the tooltip attaches to. Game Default hands it back to Blizzard's own placement; Cursor follows the mouse; Unit Frame pins it to the frame you are hovering."]
        local TIP_ANCHOR_POS = L["Which point of the thing above the tooltip hangs from. Greyed out under Game Default, because Blizzard is placing it."]


        local TIP_AURA_ANCHOR_TO = L["What the tooltip attaches to. Aura tooltips are drawn by the game and can only attach to the icon or follow the cursor."]
        local TIP_AURA_ANCHOR_POS = L["Which point of the icon the tooltip hangs from. Under Cursor, it picks which side of the cursor the tooltip opens on."]


        local anchorPositionValues = {
            TOPLEFT = L["Top Left"],
            TOP = L["Top"],
            TOPRIGHT = L["Top Right"],
            LEFT = L["Left"],
            CENTER = L["Center"],
            RIGHT = L["Right"],
            BOTTOMLEFT = L["Bottom Left"],
            BOTTOM = L["Bottom"],
            BOTTOMRIGHT = L["Bottom Right"],
        }
        












        local VIS_VALUES = {
            SHOW  = L["Always"],
            SHIFT = L["Hold Shift"],
            CTRL  = L["Hold Ctrl"],
            ALT   = L["Hold Alt"],
            HIDE  = L["Never"],
            _order = { "SHOW", "SHIFT", "CTRL", "ALT", "HIDE" },
        }
        local TIP_VIS_OOC = L["When this tooltip appears while you are out of combat. Always shows it on hover; a Hold option requires that key; Never suppresses it."]
        local TIP_VIS_COMBAT = L["When this tooltip appears while you are in combat, independently of the out-of-combat setting. Set this to Never and no key will reveal it mid-fight. Press or release a Hold key while already hovering and the tooltip follows immediately."]












        local frameAnchorValues = {
            DEFAULT = L["Game Default"],
            CURSOR = L["Cursor"],
            FRAME = L["Unit Frame"],
        }
        local bindAnchorValues = {
            DEFAULT = L["Game Default"],
            CURSOR = L["Cursor"],
            FRAME = L["Unit Frame"],
        }


        local buffAnchorValues = {
            CURSOR = L["Cursor"],
            FRAME = L["Buff Icon"],
        }
        local debuffAnchorValues = {
            CURSOR = L["Cursor"],
            FRAME = L["Debuff Icon"],
        }
        local defAnchorValues = {
            CURSOR = L["Cursor"],
            FRAME = L["Defensive Icon"],
        }
        local function AuraAnchorMode(v)
            if v == "CURSOR" then return "CURSOR" end
            return "FRAME"
        end
        local function AuraAnchorGet(key)
            return function() return AuraAnchorMode(db[key]) end
        end













        local RefreshAuraTooltips = function()
            if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
            DF:UpdateAllFrames()
        end





















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end












        local function AnchorGateRefresh(tools2)
            if tools2.popout then
                tools2.refreshStates()
            else
                GUI.RelayoutCurrentPage()
            end
        end























        local function HoverTipSummary(anchorValues, anchorKey, combatKey)
            return function(d)
                if not d then return "" end
                local parts = {}
                local anchor = anchorValues[d[anchorKey]]
                if anchor then parts[#parts + 1] = anchor end
                local combat = d[combatKey]
                if combat and combat ~= "SHOW" and VIS_VALUES[combat] then
                    parts[#parts + 1] = format("%s %s", L["Combat"], VIS_VALUES[combat])
                end
                return table.concat(parts, " \194\183 ")
            end
        end

        local function AuraTipSummary(anchorValues, anchorKey, combatKey)
            return function(d)
                if not d then return "" end
                local parts = {}
                local anchor = anchorValues[AuraAnchorMode(d[anchorKey])]
                if anchor then parts[#parts + 1] = anchor end
                if d[combatKey] then
                    parts[#parts + 1] = format("%s %s", L["Combat"], L["Never"])
                end
                return table.concat(parts, " \194\183 ")
            end
        end






        local function BuildFrameTooltipGroup(tools2)
            local group, parent = tools2.group, tools2.parent


            if not tools2.hoistToggle then
                local frameTooltipEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Frame Tooltips"], db, "tooltipFrameEnabled", nil), 30)
                frameTooltipEnable.keepEnabled = true
            end
            group.disableChildrenOn = function(d) return not d.tooltipFrameEnabled end

            local frameVisOOC = group:AddWidget(GUI:CreateDropdown(parent, L["Show Out of Combat"],
                VIS_VALUES, db, "tooltipFrameOutOfCombat", function() end), 55)
            frameVisOOC.tooltip = TIP_VIS_OOC

            local frameVisCombat = group:AddWidget(GUI:CreateDropdown(parent, L["Show In Combat"],
                VIS_VALUES, db, "tooltipFrameCombat", function() end), 55)
            frameVisCombat.tooltip = TIP_VIS_COMBAT

            local frameAnchorTo = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor To"], frameAnchorValues, db, "tooltipFrameAnchor", function() AnchorGateRefresh(tools2) end), 55)
            frameAnchorTo.tooltip = TIP_ANCHOR_TO

            local frameAnchorPos = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorPositionValues, db, "tooltipFrameAnchorPos", function() end), 55)
            frameAnchorPos.disableOn = function(d) return d.tooltipFrameAnchor == "DEFAULT" end
            frameAnchorPos.tooltip = TIP_ANCHOR_POS

            local frameOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -100, 100, 1, db, "tooltipFrameX", function() end), 55)
            frameOffsetX.disableOn = function(d) return d.tooltipFrameAnchor ~= "FRAME" end

            local frameOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -100, 100, 1, db, "tooltipFrameY", function() end), 55)
            frameOffsetY.disableOn = function(d) return d.tooltipFrameAnchor ~= "FRAME" end
        end




        Add(tools.SectionControls(self.child), 24, "both")



        Add(GUI:CreateHeader(self.child, L["Unit Frame"]), 40, 1)





        local band = OpenSection(L["Frame Tooltips"], "tooltips_frame", 1,
            HoverTipSummary(frameAnchorValues, "tooltipFrameAnchor", "tooltipFrameCombat"),
            nil, nil, nil, {
                db = db, key = "tooltipFrameEnabled", label = L["Enable Frame Tooltips"],
                onChanged = function() self:RefreshStates() end,
            })
        BuildFrameTooltipGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)




        local function BuildBindTooltipGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            if not tools2.hoistToggle then
                local bindTooltipEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Binding Tooltips"], db, "tooltipBindingEnabled", nil), 30)
                bindTooltipEnable.keepEnabled = true
                bindTooltipEnable.tooltip = L["When you hover a frame, shows a list of your click-casting bindings, so you can check what each click or key will cast."]
            end
            group.disableChildrenOn = function(d) return not d.tooltipBindingEnabled end

            local bindVisOOC = group:AddWidget(GUI:CreateDropdown(parent, L["Show Out of Combat"],
                VIS_VALUES, db, "tooltipBindingOutOfCombat", function() end), 55)
            bindVisOOC.tooltip = TIP_VIS_OOC

            local bindVisCombat = group:AddWidget(GUI:CreateDropdown(parent, L["Show In Combat"],
                VIS_VALUES, db, "tooltipBindingCombat", function() end), 55)
            bindVisCombat.tooltip = TIP_VIS_COMBAT

            local bindAnchorTo = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor To"], bindAnchorValues, db, "tooltipBindingAnchor", function() AnchorGateRefresh(tools2) end), 55)
            bindAnchorTo.tooltip = TIP_ANCHOR_TO

            local bindAnchorPos = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorPositionValues, db, "tooltipBindingAnchorPos", function() end), 55)
            bindAnchorPos.disableOn = function(d) return d.tooltipBindingAnchor == "DEFAULT" end
            bindAnchorPos.tooltip = TIP_ANCHOR_POS

            local bindOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -100, 100, 1, db, "tooltipBindingX", function() end), 55)
            bindOffsetX.disableOn = function(d) return d.tooltipBindingAnchor ~= "FRAME" end

            local bindOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -100, 100, 1, db, "tooltipBindingY", function() end), 55)
            bindOffsetY.disableOn = function(d) return d.tooltipBindingAnchor ~= "FRAME" end
        end



        local band = OpenSection(L["Binding Tooltips"], "tooltips_binding", 1,
            HoverTipSummary(bindAnchorValues, "tooltipBindingAnchor", "tooltipBindingCombat"),
            nil, nil, nil, {
                db = db, key = "tooltipBindingEnabled", label = L["Enable Binding Tooltips"],
                tooltip = L["When you hover a frame, shows a list of your click-casting bindings, so you can check what each click or key will cast."],
                onChanged = function() self:RefreshStates() end,
            })
        BuildBindTooltipGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        local function BuildBuffTooltipGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            if not tools2.hoistToggle then
                local buffTooltipEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Buff Tooltips"], db, "tooltipBuffEnabled", RefreshAuraTooltips), 30)
                buffTooltipEnable.keepEnabled = true
            end
            group.disableChildrenOn = function(d) return not d.tooltipBuffEnabled end
            group:AddWidget(GUI:CreateCheckbox(parent, L["Disable in Combat"], db, "tooltipBuffDisableInCombat", RefreshAuraTooltips), 30)

            local buffAnchorTo = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor To"], buffAnchorValues, db, "tooltipBuffAnchor", function() RefreshAuraTooltips() AnchorGateRefresh(tools2) end, AuraAnchorGet("tooltipBuffAnchor")), 55)
            buffAnchorTo.tooltip = TIP_AURA_ANCHOR_TO

            local buffAnchorPos = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorPositionValues, db, "tooltipBuffAnchorPos", RefreshAuraTooltips), 55)
            buffAnchorPos.tooltip = TIP_AURA_ANCHOR_POS

            local buffOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, db, "tooltipBuffX", RefreshAuraTooltips), 55)
            buffOffsetX.disableOn = function(d) return d.tooltipBuffAnchor == "CURSOR" end

            local buffOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, db, "tooltipBuffY", RefreshAuraTooltips), 55)
            buffOffsetY.disableOn = function(d) return d.tooltipBuffAnchor == "CURSOR" end
        end



        Add(GUI:CreateHeader(self.child, L["Auras"]), 40, 2)






        local band = OpenSection(L["Buff Tooltips"], "tooltips_buff", 2,
            AuraTipSummary(buffAnchorValues, "tooltipBuffAnchor", "tooltipBuffDisableInCombat"),
            nil, nil, nil, {
                db = db, key = "tooltipBuffEnabled", label = L["Enable Buff Tooltips"],
                onChanged = function()
                    RefreshAuraTooltips()
                    self:RefreshStates()
                end,
            })
        BuildBuffTooltipGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        local function BuildDebuffTooltipGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            if not tools2.hoistToggle then
                local debuffTooltipEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Debuff Tooltips"], db, "tooltipDebuffEnabled", RefreshAuraTooltips), 30)
                debuffTooltipEnable.keepEnabled = true
            end
            group.disableChildrenOn = function(d) return not d.tooltipDebuffEnabled end
            group:AddWidget(GUI:CreateCheckbox(parent, L["Disable in Combat"], db, "tooltipDebuffDisableInCombat", RefreshAuraTooltips), 30)

            local debuffAnchorTo = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor To"], debuffAnchorValues, db, "tooltipDebuffAnchor", function() RefreshAuraTooltips() AnchorGateRefresh(tools2) end, AuraAnchorGet("tooltipDebuffAnchor")), 55)
            debuffAnchorTo.tooltip = TIP_AURA_ANCHOR_TO

            local debuffAnchorPos = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorPositionValues, db, "tooltipDebuffAnchorPos", RefreshAuraTooltips), 55)
            debuffAnchorPos.tooltip = TIP_AURA_ANCHOR_POS

            local debuffOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 1, db, "tooltipDebuffX", RefreshAuraTooltips), 55)
            debuffOffsetX.disableOn = function(d) return d.tooltipDebuffAnchor == "CURSOR" end

            local debuffOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 1, db, "tooltipDebuffY", RefreshAuraTooltips), 55)
            debuffOffsetY.disableOn = function(d) return d.tooltipDebuffAnchor == "CURSOR" end
        end


        local band = OpenSection(L["Debuff Tooltips"], "tooltips_debuff", 2,
            AuraTipSummary(debuffAnchorValues, "tooltipDebuffAnchor", "tooltipDebuffDisableInCombat"),
            nil, nil, nil, {
                db = db, key = "tooltipDebuffEnabled", label = L["Enable Debuff Tooltips"],
                onChanged = function()
                    RefreshAuraTooltips()
                    self:RefreshStates()
                end,
            })
        BuildDebuffTooltipGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        local function BuildDefTooltipGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            if not tools2.hoistToggle then
                local defTooltipEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Defensive Icon Tooltips"], db, "tooltipDefensiveEnabled", RefreshAuraTooltips), 30)
                defTooltipEnable.keepEnabled = true
            end
            group.disableChildrenOn = function(d) return not d.tooltipDefensiveEnabled end
            group:AddWidget(GUI:CreateCheckbox(parent, L["Disable in Combat"], db, "tooltipDefensiveDisableInCombat", RefreshAuraTooltips), 30)

            local defAnchorTo = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor To"], defAnchorValues, db, "tooltipDefensiveAnchor", function() RefreshAuraTooltips() AnchorGateRefresh(tools2) end, AuraAnchorGet("tooltipDefensiveAnchor")), 55)
            defAnchorTo.tooltip = TIP_AURA_ANCHOR_TO

            local defAnchorPos = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorPositionValues, db, "tooltipDefensiveAnchorPos", RefreshAuraTooltips), 55)
            defAnchorPos.tooltip = TIP_AURA_ANCHOR_POS

            local defOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -100, 100, 1, db, "tooltipDefensiveX", RefreshAuraTooltips), 55)
            defOffsetX.disableOn = function(d) return d.tooltipDefensiveAnchor == "CURSOR" end

            local defOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -100, 100, 1, db, "tooltipDefensiveY", RefreshAuraTooltips), 55)
            defOffsetY.disableOn = function(d) return d.tooltipDefensiveAnchor == "CURSOR" end
        end



        local band = OpenSection(L["Defensive Icon Tooltips"], "tooltips_defensive", 2,
            AuraTipSummary(defAnchorValues, "tooltipDefensiveAnchor", "tooltipDefensiveDisableInCombat"),
            nil, nil, nil, {
                db = db, key = "tooltipDefensiveEnabled", label = L["Enable Defensive Icon Tooltips"],
                onChanged = function()
                    RefreshAuraTooltips()
                    self:RefreshStates()
                end,
            })
        BuildDefTooltipGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)





















        local function BuildADTooltipGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local adGroupsTip = group:AddWidget(GUI:CreateCheckbox(parent, L["Groups"], db, "tooltipADGroupsEnabled", RefreshAuraTooltips), 30)
            adGroupsTip.tooltip = L["Filter Groups and Debuff Groups. Their icons come from a filter rather than being placed one by one, so a tooltip is the only way to see what each one is."]
            local adIndTip = group:AddWidget(GUI:CreateCheckbox(parent, L["Indicators"], db, "tooltipADIndicatorsEnabled", RefreshAuraTooltips), 30)
            adIndTip.tooltip = L["Icons and squares you placed yourself. You already chose these, so tooltips add less here."]
            local adBarTip = group:AddWidget(GUI:CreateCheckbox(parent, L["Bars"], db, "tooltipADBarsEnabled", RefreshAuraTooltips), 30)
            adBarTip.tooltip = L["The Aura Designer bar."]
        end






        local function ADTooltipSummary(d)
            if not d then return "" end
            local parts = {}
            if d.tooltipADGroupsEnabled then parts[#parts + 1] = L["Groups"] end
            if d.tooltipADIndicatorsEnabled then parts[#parts + 1] = L["Indicators"] end
            if d.tooltipADBarsEnabled then parts[#parts + 1] = L["Bars"] end
            if #parts == 0 then return L["None"] end
            return table.concat(parts, " \194\183 ")
        end



        local band = OpenSection(L["Aura Designer Tooltips"], "tooltips_auradesigner", 2, ADTooltipSummary)
        BuildADTooltipGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)







        local function ResurrectionTooltipSummary(d)
            if not d then return "" end
            return d.tooltipResurrectionEnabled and L["On"] or L["Off"]
        end
        local band = OpenSection(L["Resurrection Icon Tooltips"], "tooltips_resurrection", 1, ResurrectionTooltipSummary)
        band:AddWidget(GUI:CreateCheckbox(self.child, L["Enable Resurrection Icon Tooltips"], db, "tooltipResurrectionEnabled", nil), 30)
        CloseSection(band)








        AddSyncPoint()
        AddSpace(GUI.Space.block, "both")


        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "auras_buffs", label = L["Buff Bar"]},
            {pageId = "auras_debuffs", label = L["Debuff Bar"]},
            {pageId = "auras_defensiveicon", label = L["Defensive Icon"]},
            {pageId = "auras_auradesigner", label = L["Aura Designer"]},
        }), 30, "both")
    end)


    local pageFading = CreateSubTab("display", "display_fading", L["Fading"])




    if pageFading then pageFading.modeBuildFields = { "rangeSpellInput", "rangeSpellInfoLabel" } end
    BuildPage(pageFading, function(self, db, Add, AddSpace, AddSyncPoint)






        Add(CreateCopyButton(self.child, {"frameFade", "rangeFade", "rangeCheck", "rangeUpdate", "oor", "fadeDead", "fadeUnhealable", "healthFade", "hf"}, L["Fading"], "display_fading"), 25, 2)



























        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end










        local ufRangeFade = rawget(self, "dfRangeFade")
        local RangeFadeOff = ufRangeFade and ufRangeFade.gate or nil
        local HideOOROptions = ufRangeFade and ufRangeFade.elementGate or function(d)
            return not d.oorEnabled
        end


        local function HideFrameLevelAlpha(d)
            return d.oorEnabled
        end










        local function RefreshRangeInfoLabel()
            if self.rangeSpellInfoLabel and self.rangeSpellInfoLabel.SetText and DF.GetCurrentRangeSpellInfo then
                local info = DF:GetCurrentRangeSpellInfo()
                self.rangeSpellInfoLabel:SetText("|cFFAAAAAA" .. L["Active:"] .. " " .. (info.spellName or "None") .. " (" .. (info.range or "?") .. ")|r")
            end
        end


        local function SetRangeSpellValue()
            local value = db.rangeCheckSpellID or 0
            if DF.SetRangeCheckSpell then
                DF:SetRangeCheckSpell(value)
            end
            RefreshRangeInfoLabel()
            if self.rangeSpellInput and self.rangeSpellInput.EditBox then
                self.rangeSpellInput.EditBox:SetText("")
            end
        end




        local function RefreshHealthFade()
            if DF.InvalidateHealthFadeCurve then DF:InvalidateHealthFadeCurve() end
            DF:RefreshAllVisibleFrames()
            if DF.UpdateAllFrameAppearances then DF:UpdateAllFrameAppearances() end
        end














        local function BuildRangeCheckGroup(tools2)
            local group, parent = tools2.group, tools2.parent


            local function GetRangeSpellDropdownOptions()
                local options = {}
                if DF.GetRangeSpellOptions then
                    local spellOptions = DF:GetRangeSpellOptions()
                    for _, opt in ipairs(spellOptions) do
                        options[opt.value] = opt.label
                    end
                else
                    options[0] = L["Auto (Spec Default)"]
                end
                return options
            end


            if db.rangeCheckSpellID == nil then
                db.rangeCheckSpellID = 0
            end


            local rangeSpellDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Range Check Spell"], GetRangeSpellDropdownOptions(), db, "rangeCheckSpellID", SetRangeSpellValue, nil, nil, { optionsFunc = GetRangeSpellDropdownOptions }), 55)
            rangeSpellDropdown.tooltip = L["Select which spell to use for range checking. Auto will use your spec's default healing/friendly spell."]


            local customSpellInput = group:AddWidget(GUI:CreateInput(parent, L["Custom Spell ID"], 120), 55)
            customSpellInput.tooltip = L["Enter any spell ID for range checking. Press Enter to apply. Leave empty to use dropdown selection."]
            self.rangeSpellInput = customSpellInput


            if db.rangeCheckSpellID and db.rangeCheckSpellID > 0 then
                local isInDropdown = false
                if DF.GetRangeSpellOptions then
                    for _, opt in ipairs(DF:GetRangeSpellOptions()) do
                        if opt.value == db.rangeCheckSpellID then
                            isInDropdown = true
                            break
                        end
                    end
                end
                if not isInDropdown then
                    customSpellInput.EditBox:SetText(tostring(db.rangeCheckSpellID))
                end
            end

            customSpellInput.EditBox:SetNumeric(true)
            customSpellInput.EditBox:SetMaxLetters(8)

            local function ApplyCustomSpellID()
                local text = customSpellInput.EditBox:GetText()
                local spellID = tonumber(text)

                if not text or text == "" then
                    return
                end

                if spellID and spellID > 0 then
                    local spellName = C_Spell.GetSpellName(spellID)
                    if spellName then
                        db.rangeCheckSpellID = spellID
                        if DF.SetRangeCheckSpell then
                            DF:SetRangeCheckSpell(spellID)
                        end
                        RefreshRangeInfoLabel()
                        DF:Say("Range spell set to " .. spellName, "ID " .. spellID)
                    else
                        DF:Err("Invalid spell ID: " .. spellID)
                        customSpellInput.EditBox:SetText("")
                    end
                end
            end

            customSpellInput.EditBox:SetScript("OnEnterPressed", function(self)
                ApplyCustomSpellID()
                self:ClearFocus()
            end)
            customSpellInput.EditBox:SetScript("OnEditFocusLost", function(self)
                ApplyCustomSpellID()
            end)


            local rangeInfoText = L["Loading..."]
            if DF.GetCurrentRangeSpellInfo then
                local rangeInfo = DF:GetCurrentRangeSpellInfo()
                rangeInfoText = (rangeInfo.spellName or "None") .. " (" .. (rangeInfo.range or "?") .. ")"
            end
            local infoLabel = group:AddWidget(GUI:CreateLabel(parent, "|cFFAAAAAA" .. L["Active:"] .. " " .. rangeInfoText .. "|r", 250), 25)
            self.rangeSpellInfoLabel = infoLabel






            local function RefreshRangeSpellDisplay()
                if rangeSpellDropdown.RebuildOptions then
                    rangeSpellDropdown:RebuildOptions(GetRangeSpellDropdownOptions())
                end
                RefreshRangeInfoLabel()
            end
            local baseRefresh = rangeSpellDropdown.refreshContent
            rangeSpellDropdown.refreshContent = function(w, ...)
                if baseRefresh then baseRefresh(w, ...) end
                RefreshRangeSpellDisplay()
            end
            GUI.rangeSpellDisplays = GUI.rangeSpellDisplays or setmetatable({}, { __mode = "k" })
            GUI.rangeSpellDisplays[infoLabel] = RefreshRangeSpellDisplay
            if not GUI.rangeSpellTalentWatch then
                local watch = CreateFrame("Frame")
                for _, event in ipairs({ "PLAYER_TALENT_UPDATE", "TRAIT_CONFIG_UPDATED",
                                          "PLAYER_SPECIALIZATION_CHANGED", "SPELLS_CHANGED" }) do
                    watch:RegisterEvent(event)
                end


                local pending = false
                watch:SetScript("OnEvent", function()
                    if pending then return end
                    pending = true
                    C_Timer.After(0, function()
                        pending = false
                        for label, refresh in pairs(GUI.rangeSpellDisplays) do
                            if label:IsVisible() then refresh() end
                        end
                    end)
                end)
                GUI.rangeSpellTalentWatch = watch
            end


            if db.rangeUpdateInterval == nil then
                db.rangeUpdateInterval = 0.5
            end
            local intervalSlider = group:AddWidget(GUI:CreateSlider(parent, L["Range Check Interval"], 0.1, 1.0, 0.05, db, "rangeUpdateInterval", nil, function()
                if DF.SetRangeUpdateInterval then
                    DF:SetRangeUpdateInterval(db.rangeUpdateInterval)
                end
            end, true), 55)
            intervalSlider.tooltip = L["How often to check range (seconds). Lower = more responsive but higher CPU. Default: 0.5s"]


            local frameLevelAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Frame Alpha (Out of Range)"], 0.1, 1.0, 0.05, db, "rangeFadeAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            frameLevelAlpha.hideOn = HideFrameLevelAlpha
            frameLevelAlpha.disableOn = RangeFadeOff
        end




        local function BuildElementAlphaGroup(tools2)
            local group, parent = tools2.group, tools2.parent







            if not tools2.hoistToggle then
                group:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(parent, L["Enable Element-Specific Alpha"], db, "oorEnabled", function()
                    tools2.refreshStates()
                end), L["Fades each part of an out-of-range frame by its own amount instead of the whole frame at once. Useful for keeping names readable while the health bar dims."]), 30)
            end


            local oorHealth = group:AddWidget(GUI:CreateSlider(parent, L["Health Bar Alpha"], 0.0, 1.0, 0.05, db, "oorHealthBarAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorHealth.disableOn = HideOOROptions

            local oorMissingHealth = group:AddWidget(GUI:CreateSlider(parent, L["Missing Health Alpha"], 0.0, 1.0, 0.05, db, "oorMissingHealthAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorMissingHealth.disableOn = HideOOROptions

            local oorBg = group:AddWidget(GUI:CreateSlider(parent, L["Background Alpha"], 0.0, 1.0, 0.05, db, "oorBackgroundAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorBg.disableOn = HideOOROptions

            local oorBorder = group:AddWidget(GUI:CreateSlider(parent, L["Border Alpha"], 0.0, 1.0, 0.05, db, "oorBorderAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorBorder.disableOn = HideOOROptions




            local oorText = group:AddWidget(GUI:CreateSlider(parent, L["Text Alpha"], 0.0, 1.0, 0.05, db, "oorTextAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorText.disableOn = HideOOROptions

            local oorAuras = group:AddWidget(GUI:CreateSlider(parent, L["Auras Alpha"], 0.0, 1.0, 0.05, db, "oorAurasAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorAuras.disableOn = HideOOROptions

            local oorIcons = group:AddWidget(GUI:CreateSlider(parent, L["Icons Alpha"], 0.0, 1.0, 0.05, db, "oorIconsAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorIcons.disableOn = HideOOROptions

            local oorDispel = group:AddWidget(GUI:CreateSlider(parent, L["Dispel Overlay Alpha"], 0.0, 1.0, 0.05, db, "oorDispelOverlayAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorDispel.disableOn = HideOOROptions

            local oorPower = group:AddWidget(GUI:CreateSlider(parent, L["Power Bar Alpha"], 0.0, 1.0, 0.05, db, "oorPowerBarAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorPower.disableOn = HideOOROptions


            local ufOOR = rawget(self, "dfOORExtras")
            if type(ufOOR) == "function" then ufOOR(group, parent, db, HideOOROptions) end

            local oorMissingBuff = group:AddWidget(GUI:CreateSlider(parent, L["Missing Buff Alpha"], 0.0, 1.0, 0.05, db, "oorMissingBuffAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorMissingBuff.disableOn = HideOOROptions

            local oorDefensive = group:AddWidget(GUI:CreateSlider(parent, L["Defensive Icon Alpha"], 0.0, 1.0, 0.05, db, "oorDefensiveIconAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorDefensive.disableOn = HideOOROptions

            local oorAuraDesigner = group:AddWidget(GUI:CreateSlider(parent, L["Aura Designer Alpha"], 0.0, 1.0, 0.05, db, "oorAuraDesignerAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            oorAuraDesigner.disableOn = HideOOROptions
        end











        local function OutOfRangeSummary(d)
            if not d then return "" end
            if d.oorEnabled then return "" end
            local a = tonumber(d.rangeFadeAlpha)
            if not a then return "" end
            return format("%s %.2f", L["Alpha"], a)
        end



        local function ElementAlphaSummary(d)
            if not d then return "" end
            local hp = tonumber(d.oorHealthBarAlpha)
            if not hp then return "" end
            return format("%s %.2f", L["Health Bar Alpha"], hp)
        end




        Add(tools.SectionControls(self.child), 24, "both")




        Add(GUI:CreateHeader(self.child, L["Frame"]), 40, 1)















        local function WithZeroNote(tip)
            local note = L["At 0% the frame is invisible but can still be clicked, hovered and click-cast."]
            return tip and format("%s\n\n%s", tip, note) or note
        end

        local function RefreshFrameFade()
            if DF.InvalidateHealthFadeCurve then DF:InvalidateHealthFadeCurve() end


            if DF.ClearRangeCache then DF:ClearRangeCache() end
            DF:RefreshAllVisibleFrames()
            if DF.UpdateAllFrameAppearances then DF:UpdateAllFrameAppearances() end
        end







        local function BuildFrameFadeGroup(tools2)
            local group, parent = tools2.group, tools2.parent


            if not tools2.hoistToggle then
                local ffEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Frame Fade"], db, "frameFadeEnabled", RefreshFrameFade), 30)
                ffEnable.keepEnabled = true
            end


            group.disableChildrenOn = function(d) return not d.frameFadeEnabled end

            local ffGlobal = group:AddWidget(GUI:CreateSlider(parent, L["Global Frame Fade"], 0, 1.0, 0.05, db, "frameFadeAlpha", nil, RefreshFrameFade, true), 55)
            ffGlobal.hideOn = function(d) return d.frameFadeSplitCombat end
            ffGlobal.tooltip = WithZeroNote(L["Opacity of every unit frame. Multiplies with the out-of-range and health fades."])
            group:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(parent, L["Separate Combat Fade"], db, "frameFadeSplitCombat", function()
                tools2.refreshStates()
                RefreshFrameFade()
            end), L["Uses one opacity out of combat and another in combat, in place of the single Global Frame Fade."]), 30)
            local ffOOC = group:AddWidget(GUI:CreateSlider(parent, L["Out of Combat Frame Fade"], 0, 1.0, 0.05, db, "frameFadeAlphaOutOfCombat", nil, RefreshFrameFade, true), 55)
            ffOOC.hideOn = function(d) return not d.frameFadeSplitCombat end
            ffOOC.tooltip = WithZeroNote(L["Frame opacity while you are out of combat. The preview shows this value while you configure it."])
            local ffCombat = group:AddWidget(GUI:CreateSlider(parent, L["In Combat Frame Fade"], 0, 1.0, 0.05, db, "frameFadeAlphaInCombat", nil, RefreshFrameFade, true), 55)
            ffCombat.hideOn = function(d) return not d.frameFadeSplitCombat end
            ffCombat.tooltip = WithZeroNote()
            local ffInstance = group:AddWidget(GUI:CreateCheckbox(parent, L["Use In-Combat Fade In Instances"], db, "frameFadeInstanceUsesCombat", RefreshFrameFade), 30)
            ffInstance.disableOn = function(d) return not d.frameFadeSplitCombat end
            ffInstance.tooltip = L["Inside dungeons, raids, arenas and battlegrounds the frames hold the in-combat opacity the whole visit — no fading out between pulls."]
            local ffHover = group:AddWidget(GUI:CreateCheckbox(parent, L["Show In-Combat Fade When Hovering"], db, "frameFadeHoverUsesCombat", RefreshFrameFade), 30)

            ffHover.tooltip = format("%s\n\n%s",
                L["Out of combat, a frame under the mouse uses the in-combat opacity so you can still read and interact with it."],
                L["Without Separate Combat Fade, the frame shows at full opacity instead."])
            local ffHoverScope = group:AddWidget(GUI:CreateDropdown(parent, L["Hover Applies To"], {
                ALL   = L["All Frames"],
                FRAME = L["Hovered Frame Only"],
            }, db, "frameFadeHoverScope", RefreshFrameFade), 55)
            ffHoverScope.disableOn = function(d) return not d.frameFadeHoverUsesCombat end
            ffHoverScope.tooltip = L["All Frames lifts every unit frame while the mouse is on any of them, so the whole group is readable and clickable."]



            if DF.IS_FOREVER then
                local ffPet = group:AddWidget(GUI:CreateCheckbox(parent, L["Show When Pet Is Not Happy"], db, "frameFadeRevealUnhappyPet", function()
                    local PH = DF.PetHappiness
                    if PH and PH.WatchFrameFade then PH:WatchFrameFade() end
                    RefreshFrameFade()
                end), 30)
                ffPet.tooltip = L["Shows your pet's frame through Frame Fade while it is Content or Unhappy."]
            end
        end







        local function FrameFadeSummary(d)
            if not d then return "" end
            local parts = {}
            local base = d.frameFadeSplitCombat and d.frameFadeAlphaOutOfCombat
                                                 or d.frameFadeAlpha
            base = tonumber(base)
            if base then parts[#parts + 1] = format("%s %.2f", L["Alpha"], base) end
            if d.frameFadeSplitCombat then
                local inc = tonumber(d.frameFadeAlphaInCombat)
                if inc then parts[#parts + 1] = format("%s %.2f", L["Combat"], inc) end
            end
            return table.concat(parts, " \194\183 ")
        end






        local band = OpenSection(L["Frame Fade"], "frame_fade", 1, FrameFadeSummary, nil, nil, BuildFrameFadeGroup, {
            db = db, key = "frameFadeEnabled", label = L["Enable Frame Fade"],
            onChanged = function()
                RefreshFrameFade()
                self:RefreshStates()
                tools.ReflowMounted()
            end,
        })
        BuildFrameFadeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)






        Add(GUI:CreateHeader(self.child, L["Range"]), 40, 1)
        if ufRangeFade then ufRangeFade.build(self, db, Add) end
        local rangeBand = OpenSection(L["Out of Range"], "fading_range", 1, OutOfRangeSummary, RangeFadeOff)
        BuildRangeCheckGroup({
            group = rangeBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(rangeBand)







        local elementBand = OpenSection(L["Element-Specific Alpha"], "fading_elements", 1, ElementAlphaSummary, RangeFadeOff, nil,
            BuildElementAlphaGroup, {
                db = db, key = "oorEnabled", label = L["Enable Element-Specific Alpha"],
                tooltip = L["Fades each part of an out-of-range frame by its own amount instead of the whole frame at once. Useful for keeping names readable while the health bar dims."],
                onChanged = function()
                    self:RefreshStates()
                    tools.ReflowMounted()
                end,
            })
        BuildElementAlphaGroup({
            group = elementBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(elementBand)








        local function BuildDeadFadeGroup(tools2)
            local group, parent = tools2.group, tools2.parent


            if not tools2.hoistToggle then
                local deadFadeEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Dead Fade"], db, "fadeDeadFrames", function()
                    tools2.refreshStates()
                    DF:UpdateAllFrames()
                    DF:RefreshAllVisibleFrames()
                end), 30)
                deadFadeEnable.keepEnabled = true
            end
            group.disableChildrenOn = function(d) return not d.fadeDeadFrames end


            group:AddWidget(GUI:CreateSlider(parent, L["Background Alpha"], 0.0, 1.0, 0.05, db, "fadeDeadBackground", function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Health Bar Alpha"], 0.0, 1.0, 0.05, db, "fadeDeadHealthBar", function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Name Text Alpha"], 0.0, 1.0, 0.05, db, "fadeDeadName", function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Power Bar Alpha"], 0.0, 1.0, 0.05, db, "fadeDeadPowerBar", function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Icons Alpha"], 0.0, 1.0, 0.05, db, "fadeDeadIcons", function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Auras Alpha"], 0.0, 1.0, 0.05, db, "fadeDeadAuras", function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Status Text Alpha"], 0.0, 1.0, 0.05, db, "fadeDeadStatusText", function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 55)




            group:AddWidget(GUI:CreateCheckbox(parent, L["Custom Dead Background"], db, "fadeDeadUseCustomColor", function()
                tools2.refreshStates()
                DF:UpdateAllFrames()
                DF:RefreshAllVisibleFrames()
            end), 30)



            local deadBgColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Dead Background Color"], db, "fadeDeadBackgroundColor", false, function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true), 35)
            deadBgColor.disableOn = function(d) return not d.fadeDeadUseCustomColor end
        end










        local DEAD_FADE_PARTS = {
            { "fadeDeadBackground", L["Background"] }, { "fadeDeadHealthBar", L["Health Bar"] },
            { "fadeDeadName", L["Name"] }, { "fadeDeadPowerBar", L["Power"] },
            { "fadeDeadIcons", L["Icons"] }, { "fadeDeadAuras", L["Auras"] },
            { "fadeDeadStatusText", L["Status Text"] },
        }
        local function DeadFadeSummary(d)
            if not d then return "" end
            local parts = {}
            for _, p in ipairs(DEAD_FADE_PARTS) do
                local a = tonumber(d[p[1]])
                if a and a < 1 and #parts < 3 then parts[#parts + 1] = format("%s %.2f", p[2], a) end
            end
            if #parts == 0 then parts[1] = L["None"] end
            if d.fadeDeadUseCustomColor then parts[#parts + 1] = L["Custom Dead Background"] end
            return table.concat(parts, " \194\183 ")
        end







        Add(GUI:CreateHeader(self.child, L["Unit State"]), 40, 2)
        local band = OpenSection(L["Dead/Offline Fading"], "fading_dead", 2, DeadFadeSummary, nil, nil,
            BuildDeadFadeGroup, {
                db = db, key = "fadeDeadFrames", label = L["Enable Dead Fade"],
                onChanged = function()
                    self:RefreshStates()
                    DF:UpdateAllFrames()
                    DF:RefreshAllVisibleFrames()
                    tools.ReflowMounted()
                end,
            })
        BuildDeadFadeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)



        local function BuildHealthFadeGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            if not tools2.hoistToggle then
                local hfEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Health Threshold Fade"], db, "healthFadeEnabled", function()
                    tools2.refreshStates()
                    DF:UpdateAllFrames()
                    DF:RefreshAllVisibleFrames()
                end), 30)
                hfEnable.keepEnabled = true


                hfEnable.tooltip = L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."]
            end
            group.disableChildrenOn = function(d) return not d.healthFadeEnabled end

            local hfThreshold = group:AddWidget(GUI:CreateSlider(parent, L["Health Threshold (%)"], 50, 100, 1, db, "healthFadeThreshold", function()
                DF:UpdateAllFrames()
                DF:RefreshAllVisibleFrames()
            end), 55)
            hfThreshold.tooltip = L["Units at or above this health percent are faded."]



            local hfReveal = group:AddWidget(GUI:CreateCheckbox(parent, L["Show Below Threshold Through Frame Fade"], db, "healthFadeRevealsFrame", function()
                RefreshHealthFade()
                DF:UpdateAllFrames()
            end), 30)
            hfReveal.tooltip = L["Below the threshold the frame ignores Frame Fade and shows at full opacity, or at your In Combat Frame Fade with Separate Combat Fade on. Use it to hide healthy frames out of combat but still see anyone who is hurt."]

            group:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(parent, L["Cancel Fade on Dispellable Debuff"], db, "hfCancelOnDispel", function()
                DF:UpdateAllFrames()
                DF:RefreshAllVisibleFrames()
            end), L["Brings a faded frame back to full view while that player has a debuff you can dispel, so the fade never hides it. Only works while the Dispel Overlay is turned on."]), 30)

            local hfFrameAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Frame Alpha (Above Threshold)"], 0, 1.0, 0.05, db, "healthFadeAlpha", nil, RefreshHealthFade, true), 55)
            hfFrameAlpha.tooltip = WithZeroNote(L["Frame opacity when health is above the threshold."])
        end







        local function HealthFadeSummary(d)
            if not d then return "" end
            local parts = {}
            local t = tonumber(d.healthFadeThreshold)
            if t then parts[#parts + 1] = format("%d%%", math.floor(t)) end
            local a = tonumber(d.healthFadeAlpha)
            if a then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            return table.concat(parts, " \194\183 ")
        end





        local band = OpenSection(L["Health Threshold Fading"], "fading_health", 2, HealthFadeSummary, nil, nil,
            BuildHealthFadeGroup, {
                db = db, key = "healthFadeEnabled", label = L["Enable Health Threshold Fade"],
                tooltip = L["Fade frames or elements when a unit's health is above the set threshold (e.g. 100% or 80%)."],
                onChanged = function()
                    DF:UpdateAllFrames()
                    DF:RefreshAllVisibleFrames()
                    self:RefreshStates()
                    tools.ReflowMounted()
                end,
            })
        BuildHealthFadeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)





        local function BuildUnhealableFadeGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local function apply() DF:RefreshUnhealableFade() end

            if not tools2.hoistToggle then
                local ufEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Fade Spirit of Redemption"], db, "fadeUnhealableEnabled", function()
                    tools2.refreshStates()
                    apply()
                end), 30)
                ufEnable.keepEnabled = true
                ufEnable.tooltip = L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."]
            end
            group.disableChildrenOn = function(d) return not d.fadeUnhealableEnabled end

            local ufAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Frame Alpha (Spirit of Redemption)"], 0.1, 1.0, 0.05, db, "fadeUnhealableAlpha", apply, apply, true), 55)
            ufAlpha.tooltip = L["How visible the frame stays while the priest is in Spirit of Redemption."]
            group:AddWidget(GUI:CreateColorPicker(parent, L["Fade Color"], db, "fadeUnhealableColor", false, apply, apply, true), 35)
        end

        local function UnhealableFadeSummary(d)
            if not d then return "" end
            local a = tonumber(d.fadeUnhealableAlpha)
            return a and format("%s %.2f", L["Alpha"], a) or ""
        end

        local band = OpenSection(L["Spirit of Redemption Fading"], "fading_unhealable", 2, UnhealableFadeSummary, nil, nil,
            BuildUnhealableFadeGroup, {
                db = db, key = "fadeUnhealableEnabled", label = L["Fade Spirit of Redemption"],
                tooltip = L["Dims a priest's frame while they are in Spirit of Redemption, since heals cannot land on them."],
                onChanged = function()
                    self:RefreshStates()
                    DF:RefreshUnhealableFade()
                    tools.ReflowMounted()
                end,
            })
        BuildUnhealableFadeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)








        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "display_visibility", label = L["Visibility"]},
        }), 30, "both")
    end)
    

    local pagePets = CreateSubTab("display", "display_pets", L["Pet Frames"])
    BuildPage(pagePets, function(self, db, Add, AddSpace, AddSyncPoint)

        Add(CreateCopyButton(self.child, {"pet"}, L["Pet Frames"], "display_pets"), 25, 2)
        

        local isGroupedMode = db.petGroupMode == "GROUPED"
        local isRaidMode = GUI.SelectedMode == "raid"
        




















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end









        local function PetsOffRow(d) return not (d or db).petEnabled end










        local function GateRefresh(tools2)
            if tools2.popout then
                tools2.refreshStates()
            else
                GUI.RelayoutCurrentPage()
            end
        end





        local textAnchorValues = {
            TOPLEFT= L["Top Left"], TOP= L["Top"], TOPRIGHT= L["Top Right"],
            LEFT= L["Left"], CENTER= L["Center"], RIGHT= L["Right"],
            BOTTOMLEFT= L["Bottom Left"], BOTTOM= L["Bottom"], BOTTOMRIGHT= L["Bottom Right"],
        }

        local groupModeValues = {
            ATTACHED = L["Attached to Owner"],
            GROUPED = L["Separate Pet Group"],
        }


        local groupAnchorValues = {
            BOTTOM = isRaidMode and L["Below Raid"] or L["Below Party"],
            TOP = isRaidMode and L["Above Raid"] or L["Above Party"],
            LEFT = isRaidMode and L["Left of Raid"] or L["Left of Party"],
            RIGHT = isRaidMode and L["Right of Raid"] or L["Right of Party"],
        }
        local growthValues = { HORIZONTAL= L["Horizontal"], VERTICAL= L["Vertical"] }

        local anchorValues = {
            BOTTOM = L["Below Owner"],
            TOP = L["Above Owner"],
            LEFT = L["Left of Owner"],
            RIGHT = L["Right of Owner"],
        }

        local healthColorValues = {
            GREEN = L["Always Green"],
            CLASS = L["Class Color"],
            HEALTH = L["Health Gradient"],
            CUSTOM = L["Custom Color"],
        }

        if DF.IS_FOREVER then healthColorValues.HAPPINESS = L["Pet Happiness"] end
        local powerColorValues = {
            POWER = L["By Power Type"],
            CUSTOM = L["Custom Color"],
        }



        local ApplyPetGroupLayout = isRaidMode
            and function() if DF.UpdateRaidPetGroupLayout then DF:UpdateRaidPetGroupLayout() end end
            or function() if DF.UpdatePetGroupLayout then DF:UpdatePetGroupLayout() end end





        local function BuildPetGeneralGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            local petEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Pet Frames"], db, "petEnabled", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
                tools2.refreshStates()
            end), 30)
            petEnable.keepEnabled = true
            group.disableChildrenOn = function(d) return not d.petEnabled end




            group:AddWidget(GUI:CreateLabel(parent, L["Show health bars for player and party/raid member pets, anchored to their owner's frame. Pet frames hide when owner dies."], 250))
        end


        local function BuildPetLayoutModeGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end












            local petLayoutMode = group:AddWidget(GUI:CreateDropdown(parent, L["Layout Mode"], groupModeValues, db, "petGroupMode", function()
                if DF.UpdateAllPetFrames then DF:UpdateAllPetFrames(true) end
                if DF.UpdateAllRaidPetFrames then DF:UpdateAllRaidPetFrames(true) end
                GUI:RefreshCurrentPage()
            end), 55)
            petLayoutMode.tooltip = L["Attached puts each pet beside its owner's frame, so you read them together. Separate Pet Group collects every pet into one block you can place anywhere. The rest of this page changes to match your choice."]

            if not isGroupedMode then
                group:AddWidget(GUI:CreateLabel(parent, L["Pet frames are positioned relative to their owner's frame."], 250))
            else
                group:AddWidget(GUI:CreateLabel(parent, L["Pet frames are grouped together in a separate container."], 250))
            end
        end




        Add(tools.SectionControls(self.child), 24, "both")






        Add(GUI:CreateHeader(self.child, L["Content"]), 40, 1)
        local function PetSettingsSummary(d)
            if not d then return "" end
            return d.petEnabled and L["On"] or L["Off"]
        end
        local settingsBand = OpenSection(L["Settings"], "pets_settings", 1, PetSettingsSummary)
        BuildPetGeneralGroup({
            group = settingsBand, parent = self.child,
            refreshStates = function() self:RefreshStates() tools.ReflowMounted() end,
        })
        CloseSection(settingsBand)


        Add(GUI:CreateHeader(self.child, L["Layout"]), 40, 1)






        local function PetLayoutModeSummary(d)
            return d and groupModeValues[d.petGroupMode] or ""
        end
        local modeBand = OpenSection(L["Layout Mode"], "pets_layoutmode", 1, PetLayoutModeSummary, PetsOffRow)
        BuildPetLayoutModeGroup({
            group = modeBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(modeBand)




        local function BuildPetGroupSettingsGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end

            local petGroupPos = group:AddWidget(GUI:CreateDropdown(parent, L["Group Position"], groupAnchorValues, db, "petGroupAnchor", ApplyPetGroupLayout), 55)
            petGroupPos.tooltip = L["Which side of your party or raid frames the whole pet block sits on. Use the offsets below to nudge it from there."]

            group:AddWidget(GUI:CreateDropdown(parent, L["Growth Direction"], growthValues, db, "petGroupGrowth", ApplyPetGroupLayout), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Spacing"], 0, 20, 1, db, "petGroupSpacing", ApplyPetGroupLayout, ApplyPetGroupLayout, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Group X Offset"], -100, 100, 1, db, "petGroupOffsetX", ApplyPetGroupLayout, ApplyPetGroupLayout, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Group Y Offset"], -100, 100, 1, db, "petGroupOffsetY", ApplyPetGroupLayout, ApplyPetGroupLayout, true), 55)

            if isRaidMode then
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Group Label"], db, "petGroupShowLabel", function()
                    if DF.UpdateRaidPetGroupLayout then DF:UpdateRaidPetGroupLayout() end
                end), 30)
            end
        end

        if isGroupedMode then




            local function PetGroupSummary(d)
                if not d then return "" end
                local parts = {}
                local pos = groupAnchorValues[d.petGroupAnchor]
                if pos then parts[#parts + 1] = pos end
                local growth = growthValues[d.petGroupGrowth]
                if growth then parts[#parts + 1] = growth end
                local ox = tonumber(d.petGroupOffsetX) or 0
                local oy = tonumber(d.petGroupOffsetY) or 0
                if ox ~= 0 or oy ~= 0 then
                    parts[#parts + 1] = format("%d, %d", math.floor(ox), math.floor(oy))
                end
                return table.concat(parts, " \194\183 ")
            end




            local band = OpenSection(L["Group Settings"], "pets_group", 1, PetGroupSummary, PetsOffRow, nil,
                BuildPetGroupSettingsGroup)
            BuildPetGroupSettingsGroup({
                group = band, parent = self.child,
                refreshStates = function() self:RefreshStates() end,
            })
            CloseSection(band)
        end


        local function BuildPetSizeGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end

            if not isGroupedMode then
                local petMatchW = group:AddWidget(GUI:CreateCheckbox(parent, L["Match Owner Width"], db, "petMatchOwnerWidth", function()
                    if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
                    GateRefresh(tools2)
                end), 30)
                petMatchW.tooltip = L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Width slider below greys out while this is on."]
                local petMatchH = group:AddWidget(GUI:CreateCheckbox(parent, L["Match Owner Height"], db, "petMatchOwnerHeight", function()
                    if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
                    GateRefresh(tools2)
                end), 30)
                petMatchH.tooltip = L["Sizes each pet frame to its owner's, so the pair stays aligned when you resize the unit frames. The Height slider below greys out while this is on."]
            end

            local widthSlider = group:AddWidget(GUI:CreateSlider(parent, L["Width"], 40, 150, 1, db, "petFrameWidth", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            if not isGroupedMode then
                widthSlider.disableOn = function(d) return d.petMatchOwnerWidth end
            end

            local heightSlider = group:AddWidget(GUI:CreateSlider(parent, L["Height"], 10, 40, 1, db, "petFrameHeight", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            if not isGroupedMode then
                heightSlider.disableOn = function(d) return d.petMatchOwnerHeight end
            end
        end







        local function PetSizeSummary(d)
            if not d then return "" end
            local parts = {}
            local attached = d.petGroupMode ~= "GROUPED"
            if not (attached and d.petMatchOwnerWidth) then
                local w = tonumber(d.petFrameWidth)
                if w then parts[#parts + 1] = format("%s %d", L["Width"], math.floor(w)) end
            end
            if not (attached and d.petMatchOwnerHeight) then
                local h = tonumber(d.petFrameHeight)
                if h then parts[#parts + 1] = format("%s %d", L["Height"], math.floor(h)) end
            end
            return table.concat(parts, " \194\183 ")
        end



        local band = OpenSection(L["Size"], "pets_size", 1, PetSizeSummary, PetsOffRow, nil,
            BuildPetSizeGroup)
        BuildPetSizeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        local function BuildPetAppearanceGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end

            group:AddWidget(GUI:CreateTextureDropdown(parent, L["Health Bar Texture"], db, "petTexture", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateColorPicker(parent, L["Background Color"], db, "petBackgroundColor", true, function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 35)
        end






        local function PetAppearanceSummary(d)
            if not d then return "" end
            local parts = {}
            local name = DF.GetTextureNameFromPath and DF:GetTextureNameFromPath(d.petTexture)
            if type(name) == "string" and name ~= "" then parts[#parts + 1] = name end
            return table.concat(parts, " \194\183 ")
        end




        Add(GUI:CreateHeader(self.child, L["Appearance"]), 40, 2)
        local band = OpenSection(L["Frame Style"], "pets_appearance", 2, PetAppearanceSummary, PetsOffRow, nil,
            BuildPetAppearanceGroup)
        BuildPetAppearanceGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)




















        local function BuildPetBorderGroup(tools2)
            GUI:CreateBorderControls(tools2.group, db, "pet", {
                parent       = tools2.parent,
                include      = { alpha = true, inset = true, blendMode = true,
                                 gradient = true, shadow = true },
                fullUpdate   = function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end,
                lightUpdate  = function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end,
                lightColors  = function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end,
                refreshStates = tools2.refreshStates,
                sizeMin = 1, sizeMax = 6, sizeStep = 1,
                noShowToggle = tools2.hoistToggle or nil,










                disableWhen  = tools2.popout and PetsOffRow or nil,
            })
        end



        local function ApplyPetBorder()
            if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
        end




        local function PetBorderSummary(d)
            if not d then return "" end
            local parts = {}
            local size = tonumber(d.petBorderSize)
            if size then parts[#parts + 1] = format("%dpx", math.floor(size)) end
            local style = d.petBorderStyle
            parts[#parts + 1] = (style == "GRADIENT" and L["Gradient"])
                             or (style == "TEXTURE" and L["Texture"])
                             or L["Solid"]
            local c = d.petBorderColor
            local a = type(c) == "table" and tonumber(c.a) or nil
            if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            return table.concat(parts, " \194\183 ")
        end












        local band = OpenSection(L["Border"], "pets_border", 2, PetBorderSummary, PetsOffRow, nil,
            BuildPetBorderGroup, {
                db = db, key = "petShowBorder", label = L["Show Border"],
                disableOn = PetsOffRow,
                onChanged = function()
                    ApplyPetBorder()
                    self:RefreshStates()
                    tools.ReflowMounted()
                end,
            })
        band.disableChildrenOn = function(d) return not d.petEnabled end
        BuildPetBorderGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        local function BuildPetHealthBarGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end

            group:AddWidget(GUI:CreateDropdown(parent, L["Health Bar Color"], healthColorValues, db, "petHealthColorMode", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
                GateRefresh(tools2)
            end), 55)

            local customHealthColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Custom Health Color"], db, "petHealthColor", false, function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 35)
            customHealthColor.hideOn = function(d) return d.petHealthColorMode ~= "CUSTOM" end

            group:AddWidget(GUI:CreateCheckbox(parent, L["Show Health Percentage"], db, "petShowHealthText", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end), 30)

            group:AddWidget(GUI:CreateCheckbox(parent, L["Show Power Bar"], db, "petShowPowerBar", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
                GateRefresh(tools2)
            end), 30)

            local petPowerHeight = group:AddWidget(GUI:CreateSlider(parent, L["Power Bar Height"], 1, 12, 1, db, "petPowerBarHeight", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            petPowerHeight.disableOn = function(d) return not d.petShowPowerBar end

            local petPowerColorMode = group:AddWidget(GUI:CreateDropdown(parent, L["Power Bar Color"], powerColorValues, db, "petPowerColorMode", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
                GateRefresh(tools2)
            end), 55)
            petPowerColorMode.disableOn = function(d) return not d.petShowPowerBar end

            local customPowerColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Custom Power Color"], db, "petPowerColor", false, function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 35)



            customPowerColor.disableOn = function(d) return not d.petShowPowerBar end
            customPowerColor.hideOn = function(d) return d.petPowerColorMode ~= "CUSTOM" end
        end











        local function PetHealthBarSummary(d)
            if not d then return "" end
            local parts = {}
            local mode = healthColorValues[d.petHealthColorMode]
            if mode then parts[#parts + 1] = mode end
            if d.petShowPowerBar then parts[#parts + 1] = L["Show Power Bar"] end
            return table.concat(parts, " \194\183 ")
        end


        local band = OpenSection(L["Health Bar"], "pets_healthbar", 2, PetHealthBarSummary, PetsOffRow, nil,
            BuildPetHealthBarGroup)
        BuildPetHealthBarGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)









        if DF.IS_FOREVER then
            local function ApplyPetHappiness()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end
            local function LivePetHappiness()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end
            local UFO = GUI.UnitFrameOptions
            local happinessPositions = UFO and UFO.HappinessPositionOptions and UFO.HappinessPositionOptions()
                or textAnchorValues
            local function HappinessOff(d) return not d.petHappinessIconEnabled end

            local function BuildPetHappinessGroup(tools2)
                local group, parent = tools2.group, tools2.parent

                group.disableChildrenOn = function(d) return not d.petEnabled end

                if not tools2.hoistToggle then
                    group:AddWidget(GUI:CreateCheckbox(parent, L["Show"], db, "petHappinessIconEnabled", function()
                        ApplyPetHappiness()
                        GateRefresh(tools2)
                    end), 30)
                end

                local size = group:AddWidget(GUI:CreateSlider(parent, L["Size"], 8, 32, 1, db, "petHappinessIconSize",
                    ApplyPetHappiness, LivePetHappiness, true), 55)
                size.disableOn = HappinessOff

                local position = group:AddWidget(GUI:CreateDropdown(parent, L["Position"], happinessPositions, db,
                    "petHappinessIconAnchor", ApplyPetHappiness), 55)
                position.disableOn = HappinessOff

                local offX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "petHappinessIconX",
                    ApplyPetHappiness, LivePetHappiness, true), 55)
                offX.disableOn = HappinessOff

                local offY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "petHappinessIconY",
                    ApplyPetHappiness, LivePetHappiness, true), 55)
                offY.disableOn = HappinessOff

                local tooltip = group:AddWidget(GUI:CreateCheckbox(parent, L["Show Tooltip"], db, "petHappinessIconTooltip",
                    ApplyPetHappiness), 30)
                tooltip.disableOn = HappinessOff
                tooltip.tooltip = L["Hover the face to see your pet's damage, loyalty, diet, training points and experience."]

                local PH = DF.PetHappiness
                if PH and PH.TrendOptions then
                    local trend = group:AddWidget(GUI:CreateDropdown(parent, L["Loyalty Arrow"], PH.TrendOptions(), db,
                        "petHappinessIconTrend", ApplyPetHappiness), 55)
                    trend.disableOn = HappinessOff
                    trend.tooltip = L["A small arrow on the face's corner while your pet is losing (or gaining) loyalty."]
                end

                local hideHappy = group:AddWidget(GUI:CreateCheckbox(parent, L["Hide While Happy"], db,
                    "petHappinessIconHideHappy", ApplyPetHappiness), 30)
                hideHappy.disableOn = HappinessOff
                hideHappy.tooltip = L["Show the face only when your pet is content or unhappy. Test mode always shows it."]
            end


            local function PetHappinessSummary(d)
                if not d then return "" end
                local where = happinessPositions[d.petHappinessIconAnchor]
                return where or ""
            end


            local happinessBand = OpenSection(L["Pet Happiness"], "pets_happiness", 2, PetHappinessSummary, PetsOffRow, nil,
                BuildPetHappinessGroup, {
                    db = db, key = "petHappinessIconEnabled", label = L["Show"],
                    disableOn = PetsOffRow,
                    onChanged = function()
                        ApplyPetHappiness()
                        self:RefreshStates()
                        tools.ReflowMounted()
                    end,
                })
            happinessBand.disableChildrenOn = function(d) return not d.petEnabled end
            BuildPetHappinessGroup({
                group = happinessBand, parent = self.child,
                refreshStates = function() self:RefreshStates() end,
                hoistToggle = true,
            })
            CloseSection(happinessBand)






            local colorKeys = { border = "petHappinessColorBorder", name = "petHappinessColorName",
                                only = "petHappinessColorOnlyUnhappy", mode = "petHealthColorMode" }
            local function BuildPetHappinessColorsGroup(tools2)
                local group, parent = tools2.group, tools2.parent
                group.disableChildrenOn = function(d) return not d.petEnabled end
                if UFO and UFO.AddHappinessColorControls then
                    UFO.AddHappinessColorControls(group, parent, db, colorKeys, function()
                        ApplyPetHappiness()
                        GateRefresh(tools2)
                    end, tools2.popout and PetsOffRow or nil)
                end
            end
            local function PetHappinessColorsSummary(d)
                if not (d and UFO and UFO.HappinessColorsText) then return "" end
                return UFO.HappinessColorsText(d.petHappinessColorBorder, d.petHappinessColorName, d.petHealthColorMode)
            end
            local colorsBand = OpenSection(L["Color by Pet Happiness"], "pets_happiness_colors", 2,
                PetHappinessColorsSummary, PetsOffRow, nil, BuildPetHappinessColorsGroup)
            BuildPetHappinessColorsGroup({
                group = colorsBand, parent = self.child,
                refreshStates = function() self:RefreshStates() end,
            })
            CloseSection(colorsBand)
        end












        if DF.FactoryOwnsBuffRow and DF:FactoryOwnsBuffRow(db) then
            Add(GUI:CreateHeader(self.child, L["Auras"]), 40, 2)




            local function ApplyPetAuras()
                if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
            end


            local PET_AURA_ROWS = {
                { title = L["Buffs"], key = "pets_buffs", show = "petShowBuffs", showLabel = L["Show Buffs"],
                  maxLabel = L["Max Buffs"], prefix = "petBuff" },
                { title = L["Debuffs"], key = "pets_debuffs", show = "petShowDebuffs", showLabel = L["Show Debuffs"],
                  maxLabel = L["Max Debuffs"], prefix = "petDebuff" },
            }

            for _, row in ipairs(PET_AURA_ROWS) do
                local function RowOff(d) return not d[row.show] end



                local function BuildPetAuraRowGroup(tools2)
                    local group, parent = tools2.group, tools2.parent

                    group.disableChildrenOn = function(d) return not d.petEnabled end

                    if not tools2.hoistToggle then
                        group:AddWidget(GUI:CreateCheckbox(parent, row.showLabel, db, row.show, function()
                            ApplyPetAuras()
                            GateRefresh(tools2)
                        end), 30)
                    end

                    local maxSlider = group:AddWidget(GUI:CreateSlider(parent, row.maxLabel, 0, 6, 1, db, row.prefix .. "Max",
                        ApplyPetAuras, ApplyPetAuras, true), 55)
                    maxSlider.disableOn = RowOff

                    local sizeSlider = group:AddWidget(GUI:CreateSlider(parent, L["Icon Size"], 8, 24, 1, db, row.prefix .. "Size",
                        ApplyPetAuras, ApplyPetAuras, true), 55)
                    sizeSlider.disableOn = RowOff

                    local anchor = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], textAnchorValues, db, row.prefix .. "Anchor",
                        ApplyPetAuras), 55)
                    anchor.disableOn = RowOff

                    local growth = group:AddWidget(GUI:CreateGrowthControl(parent, db, row.prefix .. "Growth", ApplyPetAuras), 155)
                    growth.disableOn = RowOff

                    local offX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, row.prefix .. "OffsetX",
                        ApplyPetAuras, ApplyPetAuras, true), 55)
                    offX.disableOn = RowOff

                    local offY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, row.prefix .. "OffsetY",
                        ApplyPetAuras, ApplyPetAuras, true), 55)
                    offY.disableOn = RowOff
                end


                local function PetAuraRowSummary(d)
                    if not d then return "" end
                    return format("%s %d", row.maxLabel, tonumber(d[row.prefix .. "Max"]) or 0)
                end


                local rowBand = OpenSection(row.title, row.key, 2, PetAuraRowSummary, PetsOffRow, nil,
                    BuildPetAuraRowGroup, {
                        db = db, key = row.show, label = row.showLabel,
                        disableOn = PetsOffRow,
                        onChanged = function()
                            ApplyPetAuras()
                            self:RefreshStates()
                            tools.ReflowMounted()
                        end,
                    })
                rowBand.disableChildrenOn = function(d) return not d.petEnabled end
                BuildPetAuraRowGroup({
                    group = rowBand, parent = self.child,
                    refreshStates = function() self:RefreshStates() end,
                    hoistToggle = true,
                })
                CloseSection(rowBand)
            end
        end



        local function BuildPetNameTextGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end

            group:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], db, "petNameFont", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Font Size"], 6, 16, 1, db, "petNameFontSize", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            group:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], db, "petNameFontOutline", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], db, "petNameFontOutline", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 30)
            group:AddWidget(GUI:CreateSlider(parent, L["Max Name Length"], 4, 20, 1, db, "petNameMaxLength", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end), 55)
            group:AddWidget(GUI:CreateDropdown(parent, L["Name Anchor"], textAnchorValues, db, "petNameAnchor", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateColorPicker(parent, L["Name Text Color"], db, "petNameColor", false, function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 35)
            group:AddWidget(GUI:CreateSlider(parent, L["Name X Offset"], -30, 30, 1, db, "petNameX", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Name Y Offset"], -15, 15, 1, db, "petNameY", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
        end








        local function TextRowSummary(fontKey, sizeKey, anchorKey)
            return function(d)
                if not d then return "" end
                local parts = {}
                local fontName = DF.GetFontNameFromPath and DF:GetFontNameFromPath(d[fontKey])
                if type(fontName) == "string" and fontName ~= "" then
                    parts[#parts + 1] = fontName
                end
                local size = tonumber(d[sizeKey])
                if size then parts[#parts + 1] = format("%d", math.floor(size)) end
                local anchor = textAnchorValues[d[anchorKey]]
                if anchor then parts[#parts + 1] = anchor end
                return table.concat(parts, " \194\183 ")
            end
        end




        local function BuildPetPositionGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end







            group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorValues, db, "petAnchor", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "petOffsetX", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "petOffsetY", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
        end

        if not isGroupedMode then




            local function PetPositionSummary(d)
                if not d then return "" end
                local parts = {}
                local anchor = anchorValues[d.petAnchor]
                if anchor then parts[#parts + 1] = anchor end
                local ox = tonumber(d.petOffsetX) or 0
                local oy = tonumber(d.petOffsetY) or 0
                if ox ~= 0 or oy ~= 0 then
                    parts[#parts + 1] = format("%d, %d", math.floor(ox), math.floor(oy))
                end
                return table.concat(parts, " \194\183 ")
            end



            local band = OpenSection(L["Position"], "pets_position", 1, PetPositionSummary, PetsOffRow, nil,
                BuildPetPositionGroup)
            BuildPetPositionGroup({
                group = band, parent = self.child,
                refreshStates = function() self:RefreshStates() end,
            })
            CloseSection(band)
        end








        Add(GUI:CreateHeader(self.child, L["Text"]), 40, 1)
        local band = OpenSection(L["Name Text"], "pets_nametext", 1,
            TextRowSummary("petNameFont", "petNameFontSize", "petNameAnchor"), PetsOffRow, nil,
            BuildPetNameTextGroup)
        BuildPetNameTextGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        local function BuildPetHealthTextGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group.disableChildrenOn = function(d) return not d.petEnabled end

            group:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], db, "petHealthFont", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Font Size"], 6, 14, 1, db, "petHealthFontSize", function()
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            group:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], db, "petHealthFontOutline", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], db, "petHealthFontOutline", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 30)
            group:AddWidget(GUI:CreateColorPicker(parent, L["Health Text Color"], db, "petHealthTextColor", false, function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 35)
            group:AddWidget(GUI:CreateDropdown(parent, L["Health Text Anchor"], textAnchorValues, db, "petHealthAnchor", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Health X Offset"], -30, 30, 1, db, "petHealthX", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Health Y Offset"], -15, 15, 1, db, "petHealthY", function()
                if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
            end, function() if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end end, true), 55)
        end




        local band = OpenSection(L["Health Text"], "pets_healthtext", 1,
            TextRowSummary("petHealthFont", "petHealthFontSize", "petHealthAnchor"), PetsOffRow, nil,
            BuildPetHealthTextGroup)
        BuildPetHealthTextGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)










    end)
    

    local pageGeneral = CreateSubTab("general", "general_settings", L["Settings"])
    BuildPage(pageGeneral, function(self, db, Add, AddSpace, AddSyncPoint)








        local function makeBlizGet(key)
            return function() return DF.db.party and DF.db.party[key] end
        end
        local function makeBlizSet(key, cb)
            return function(val)
                if DF.db.party then DF.db.party[key] = val end
                if DF.db.raid  then DF.db.raid[key]  = val end
                if cb then cb() end
            end
        end






        local function PromptReloadAfterModeToggle(mode)


            if GUI.GroupFrames and GUI.GroupFrames.Settle then GUI.GroupFrames.Settle() end
            if not DF:EnableFlagsDifferFromLoaded() then return end
            if not DF.ShowPopupAlert then return end




            local enabled
            if mode == "party" then
                enabled = DF.db.partyEnabled ~= false
            else
                enabled = DF.db.raidEnabled ~= false
            end
            local blizKey = (mode == "party") and "hideBlizzardPartyFrames" or "hideBlizzardRaidFrames"
            local blizCurrentlyHidden = DF.db.party and DF.db.party[blizKey]

            local buttons = {}
            if enabled and not blizCurrentlyHidden then


                buttons[#buttons + 1] = {
                    label = (mode == "party") and L["Reload & Disable Blizzard Party"] or L["Reload & Disable Blizzard Raid"],
                    onClick = function()
                        if DF.db.party then DF.db.party[blizKey] = true end
                        if DF.db.raid  then DF.db.raid[blizKey]  = true end
                        ReloadUI()
                    end,
                }
            elseif (not enabled) and blizCurrentlyHidden then


                buttons[#buttons + 1] = {
                    label = (mode == "party") and L["Reload & Enable Blizzard Party"] or L["Reload & Enable Blizzard Raid"],
                    onClick = function()
                        if DF.db.party then DF.db.party[blizKey] = false end
                        if DF.db.raid  then DF.db.raid[blizKey]  = false end
                        ReloadUI()
                    end,
                }
            end
            buttons[#buttons + 1] = { label = L["Just Reload"], onClick = function() ReloadUI() end }
            buttons[#buttons + 1] = { label = L["Reload Later"] }

            DF:ShowPopupAlert({
                title = L["Reload Required"],
                message = L["Enabling or disabling a frame mode requires a UI reload to take effect.\n\nReload now?"],
                width = 560,
                buttonWidth = 170,
                buttonHeight = 44,
                buttons = buttons,
            })
        end






        local function PromptReloadBlizzard()
            if not DF.ShowPopupAlert then return end
            DF:ShowPopupAlert({
                title = L["Reload Required"],
                message = L["Disabling or enabling the Blizzard frames requires a UI reload to take full effect.\n\nReload now?"],
                buttons = {
                    { label = L["Reload Now"], onClick = function() ReloadUI() end },
                    { label = L["Reload Later"] },
                },
            })
        end


























        local tools = GUI:CreatePopoutPageTools(self)













        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end



        Add(tools.SectionControls(self.child), 24, "both")








        local function BuildFrameModesGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Party Frames"], DF.db, "partyEnabled", function() PromptReloadAfterModeToggle("party") end), 30)
            group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Raid Frames"], DF.db, "raidEnabled", function() PromptReloadAfterModeToggle("raid") end), 30)
            group:AddWidget(GUI:CreateLabel(parent,
                L["Completely enable or disable the Party or Raid frame system. Disabled modes are never created, consuming zero performance in the background. Requires a UI reload to apply."],
                260), 80)



            local modulesLink = format("|cffffffff|HdfModules|h%s|h|r", L["Modules page"])
            local note = GUI:CreateLink(parent, format(L["Turn modules on or off on the %s."], modulesLink), {
                width = GUI:GroupInnerWidth(group),
                onLinkClick = function() GUI:SelectModule("modules") end,
            })
            group:AddWidget(note, (note.layoutHeight or 16) + 2)
        end







        local function FrameModesSummary(d)
            if not d then return "" end
            local party, raid = d.partyEnabled ~= false, d.raidEnabled ~= false
            if party and raid then return format("%s \194\183 %s", L["Party"], L["Raid"]) end
            if party then return format(L["%s only"], L["Party"]) end
            if raid then return format(L["%s only"], L["Raid"]) end
            return L["Off"]
        end








        Add(GUI:CreateHeader(self.child, L["Frames"]), 40, 1)
        local band = OpenSection(L["Frame Modes"], "general_framemodes", 1,
            function() return FrameModesSummary(DF.db) end)
        BuildFrameModesGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)









        local function BuildBlizzardFramesGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            local disablePartyCheck = group:AddWidget(GUI:CreateCheckbox(
                parent, L["Disable Blizzard Party Frames"],
                DF.db.party, "hideBlizzardPartyFrames",
                function() PromptReloadBlizzard() end,
                makeBlizGet("hideBlizzardPartyFrames"),
                makeBlizSet("hideBlizzardPartyFrames", function() DF:UpdateBlizzardFrameVisibility() end)
            ), 30)
            disablePartyCheck.tooltip = L["Hides and unregisters all events on the default Blizzard party frames so they consume no performance."]

            local disableRaidCheck = group:AddWidget(GUI:CreateCheckbox(
                parent, L["Disable Blizzard Raid Frames"],
                DF.db.party, "hideBlizzardRaidFrames",
                function() PromptReloadBlizzard() end,
                makeBlizGet("hideBlizzardRaidFrames"),
                makeBlizSet("hideBlizzardRaidFrames", function() DF:UpdateBlizzardFrameVisibility() end)
            ), 30)
            disableRaidCheck.tooltip = L["Hides and unregisters all events on the default Blizzard raid frames so they consume no performance."]


            group:AddWidget(GUI:CreateSeparator(parent), 14)

            local disablePlayerCheck = group:AddWidget(GUI:CreateCheckbox(
                parent, L["Hide Blizzard Player Frame"],
                nil, nil,
                function() DF:UpdateDefaultPlayerFrame() end,
                makeBlizGet("hideDefaultPlayerFrame"),
                makeBlizSet("hideDefaultPlayerFrame", function() DF:UpdateDefaultPlayerFrame() end),
                "hideDefaultPlayerFrame"
            ), 30)
            disablePlayerCheck.tooltip = L["Hides the default Blizzard player portrait and health bar."]




            local function PlayerOwnerNote()
                local fn = GUI.PlayerFrameOwnerNote
                local note = type(fn) == "function" and fn() or nil
                return type(note) == "string" and note or nil
            end
            disablePlayerCheck.hideOn = function() return PlayerOwnerNote() ~= nil end

            local playerRaidOnlyCheck = group:AddWidget(GUI:CreateCheckbox(
                parent, L["Only in a Raid Group"],
                nil, nil,
                function() DF:UpdateDefaultPlayerFrame() end,
                makeBlizGet("hideDefaultPlayerFrameRaidOnly"),
                makeBlizSet("hideDefaultPlayerFrameRaidOnly", function() DF:UpdateDefaultPlayerFrame() end),
                "hideDefaultPlayerFrameRaidOnly"
            ), 30)
            playerRaidOnlyCheck.disableOn = function()
                local p = DF.db.party
                return not (p and p.hideDefaultPlayerFrame)
            end
            playerRaidOnlyCheck.tooltip = L["Hides the Blizzard player frame only while you are in a raid group. In a party or solo it shows as normal."]
            playerRaidOnlyCheck.hideOn = function() return PlayerOwnerNote() ~= nil end
            local ownerNote = group:AddWidget(GUI:CreateLabel(parent, PlayerOwnerNote() or "", 250), 30)
            ownerNote.hideOn = function() return PlayerOwnerNote() == nil end
            ownerNote.refreshContent = function()
                local t = PlayerOwnerNote()
                if t then ownerNote:SetText(t) end
            end



            group:AddWidget(GUI:CreateSeparator(parent), 14)

            local sideMenuCheck = group:AddWidget(GUI:CreateCheckbox(
                parent, L["Show Party/Raid Side Menu"],
                DF.db.party, "showBlizzardSideMenu",
                function() PromptReloadBlizzard() end,
                makeBlizGet("showBlizzardSideMenu"),
                makeBlizSet("showBlizzardSideMenu", function() DF:UpdateBlizzardFrameVisibility() end)
            ), 30)












            sideMenuCheck.disableOn = function()
                local p = DF.db.party
                return not (p and (p.hideBlizzardPartyFrames or p.hideBlizzardRaidFrames))
            end
            sideMenuCheck.tooltip = L["Shows the ping wheel & party management menu when Blizzard frames are disabled."]
        end








        local function BlizzardFramesSummary(p)
            if not p then return "" end
            local hidden = {}
            if p.hideBlizzardPartyFrames then hidden[#hidden + 1] = L["Party"] end
            if p.hideBlizzardRaidFrames  then hidden[#hidden + 1] = L["Raid"] end
            if p.hideDefaultPlayerFrame  then
                hidden[#hidden + 1] = p.hideDefaultPlayerFrameRaidOnly and L["Player (in raid)"] or L["Player"]
            end
            if #hidden == 0 then return L["Shown"] end
            local text = format(L["%s hidden"], table.concat(hidden, " \194\183 "))
            if not p.showBlizzardSideMenu and (p.hideBlizzardPartyFrames or p.hideBlizzardRaidFrames) then
                text = format("%s \194\183 %s %s", text, L["Side Menu"], L["Off"])
            end
            return text
        end




        local band = OpenSection(L["Blizzard Frames"], "general_blizzard", 1,
            function() return BlizzardFramesSummary(DF.db.party) end)
        BuildBlizzardFramesGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)











        local function refreshPixelPerfect()


            if DF.headersInitialized and DF.ApplyHeaderSettings then DF:ApplyHeaderSettings() end
            if DF.UpdateAllFrames then DF:UpdateAllFrames() end
            if (DF.testMode or DF.raidTestMode) and DF.RefreshTestFramesWithLayout then
                DF:RefreshTestFramesWithLayout()
            end
        end









        local function BuildRenderingGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateCheckbox(parent, L["Pixel-Perfect Scaling"],
                nil, nil, refreshPixelPerfect,
                makeBlizGet("pixelPerfect"), makeBlizSet("pixelPerfect"), "pixelPerfect"), 30)




            group:AddWidget(GUI:CreateLabel(parent,
                L["Snaps sizes and borders to exact pixels for crisp rendering."], 250), 42)




            do
                local function computeScaleHint()
                    local _, physH = GetPhysicalScreenSize()
                    local recScale = (physH and physH > 0) and (768 / physH) or 1
                    local pp = (DF.GetPixelScale and DF:GetPixelScale()) or 1
                    if math.abs(pp - 1) < 0.01 then
                        return L["Your UI Scale is already pixel-perfect for this resolution."]
                    end
                    return string.format(
                        L["Tip: for the crispest result at this resolution, set your UI Scale to %.4f — type /console UIScale %.4f to apply it (it may be below the in-game slider's minimum)."],
                        recScale, recScale)
                end
                local scaleHint = GUI:CreateLabel(parent, computeScaleHint(), 250)



                scaleHint.refreshContent = function()
                    local t = computeScaleHint()
                    if t ~= scaleHint._dfLastHint then
                        scaleHint._dfLastHint = t
                        scaleHint:SetText(t)
                    end
                end

                group:AddWidget(scaleHint, 72)
            end





            local auraDurRateValues = {
                SMOOTH = L["Smooth"], NORMAL = L["Normal"], PERFORMANCE = L["Performance"],
                _order = { "SMOOTH", "NORMAL", "PERFORMANCE" },
            }
            group:AddWidget(GUI:CreateDropdown(parent, L["Aura Duration Update Rate"],
                auraDurRateValues, DF:GetGlobalDB(), "auraDurationUpdateInterval", function()
                    if DF.InvalidateAuraDurationUpdateInterval then DF:InvalidateAuraDurationUpdateInterval() end
                    if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
                    if DF.UpdateAllFrames then DF:UpdateAllFrames() end
                    if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                        DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                    end
                end), 55)
            group:AddWidget(GUI:CreateLabel(parent,
                L["How often aura countdown text refreshes. Smooth updates ten times a second, Performance once a second. Normal keeps the standard rate."],
                250), 52)
        end






        local function RenderingSummary(g, p)
            local parts = {}
            if p and p.pixelPerfect then parts[#parts + 1] = L["Pixel-Perfect"] end
            local rate = g and g.auraDurationUpdateInterval
            if rate == "SMOOTH" then parts[#parts + 1] = L["Smooth"]
            elseif rate == "PERFORMANCE" then parts[#parts + 1] = L["Performance"]
            else parts[#parts + 1] = L["Normal"]
            end
            return table.concat(parts, " \194\183 ")
        end



        local band = OpenSection(L["Rendering"], "general_rendering", 1,
            function() return RenderingSummary(DF:GetGlobalDB(), DF.db.party) end, nil, nil, BuildRenderingGroup)
        BuildRenderingGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)




        local function BuildPanelAppearanceGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateFontDropdown(parent, L["Settings Font"], DF.db, "settingsFont", function()
                DF:SyncSettingsFont()
            end), 55)
            group:AddWidget(GUI:CreateOutlineDropdown(parent, L["Settings Font Outline"], DF.db, "settingsFontOutline", function()
                DF:SyncSettingsFont()
            end), 55)
            group:AddWidget(GUI:CreateLabel(parent,
                L["Font used for this settings panel. Does not affect in-game frame text — use the Text Designer for those."],
                260), 60)






            group:AddWidget(GUI:CreateDropdown(parent, L["Page Tips"], {
                show = L["Show"], fold = L["Closed"], off = L["Hidden"],
                _order = { "show", "fold", "off" },
            }, DF:GetGlobalDB(), "pageTips", function()
                if DandersFramesDB_v2 and DandersFramesDB_v2.hiddenTips then
                    wipe(DandersFramesDB_v2.hiddenTips)
                end
                if GUI.RefreshTips then GUI:RefreshTips() end
            end), 55)
            group:AddWidget(GUI:CreateLabel(parent,
                L["Closed shows each tip as a small icon: hover it to read the tip, click it to open. Hidden removes tips entirely. Notices about what is happening now still show until you close them."],
                260), 46)

        end





        local function PanelAppearanceSummary(d)
            if not d then return "" end
            local parts = {}
            local name = DF.GetFontNameFromPath and DF:GetFontNameFromPath(d.settingsFont)
            if type(name) == "string" and name ~= "" then parts[#parts + 1] = name end
            if DF:OutlineFlag(d.settingsFontOutline) ~= "NONE" then
                parts[#parts + 1] = GUI:OutlineName(d.settingsFontOutline)
            end
            return table.concat(parts, " \194\183 ")
        end






        Add(GUI:CreateHeader(self.child, L["Interface"]), 40, 2)
        local band = OpenSection(L["Settings Panel Appearance"], "general_panelappearance", 2,
            function() return PanelAppearanceSummary(DF.db) end, nil, nil, BuildPanelAppearanceGroup)
        BuildPanelAppearanceGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)



        local languageValues = {
            AUTO  = L["Auto (use client language)"],
            enUS  = "English",
            deDE  = "Deutsch",
            esES  = "Español (ES)",
            esMX  = "Español (MX)",
            frFR  = "Français",
            itIT  = "Italiano",
            koKR  = "한국어",
            ptBR  = "Português (BR)",
            ruRU  = "Русский",
            zhCN  = "中文 (简体)",
            zhTW  = "中文 (繁體)",
        }




        local function PromptLanguageReload()
            if DF.ShowPopupAlert then
                DF:ShowPopupAlert({
                    title = L["Reload Required"],
                    message = L["Changing the addon language requires a UI reload to take effect.\n\nReload now?"],
                    buttons = {
                        { label = L["Reload Now"], onClick = function() ReloadUI() end },
                        { label = L["Later"] },
                    },
                })
            end
        end






        local function BuildNotificationsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateCheckbox(parent, L["Notify me when a newer version is available"],
                DF:GetGlobalDB(), "notifyOutdated", function()

                end), 30)
            local loginMsgCheck = group:AddWidget(GUI:CreateCheckbox(parent, L["Show the login message"],
                DF:GetGlobalDB(), "showLoginMessage", function()

                end), 30)
            loginMsgCheck.tooltip = L["The one-line greeting printed to chat when you log in. Takes effect at your next login."]
        end



        local function NotificationsSummary(g)
            if not g then return "" end
            if not g.notifyOutdated and not g.showLoginMessage then return L["Off"] end
            if not g.notifyOutdated then return format("%s %s", L["Updates"], L["Off"]) end
            if not g.showLoginMessage then return format("%s %s", L["Login Message"], L["Off"]) end
            return ""
        end




        local band = OpenSection(L["Notifications"], "general_notifications", 2,
            function() return NotificationsSummary(DF:GetGlobalDB()) end)
        BuildNotificationsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)













        local minimapCard = OpenSection(L["Minimap"], "general_minimap", 2,
            function() return DF.db.party and DF.db.party.showMinimapButton and L["Shown"] or L["Hidden"] end)
        minimapCard:AddWidget(GUI:CreateCheckbox(self.child, L["Show Minimap Button"], nil, nil, function()
            DF:UpdateMinimapButton()
        end, makeBlizGet("showMinimapButton"), makeBlizSet("showMinimapButton"), "showMinimapButton"), 30)
        CloseSection(minimapCard)






        local function LanguageSummary()
            local code = DandersFramesCharDB and DandersFramesCharDB.languageOverride
            if not code or code == "AUTO" then return L["Auto"] end
            return languageValues[code] or code
        end
        local languageCard = OpenSection(L["Language"], "general_language", 2, LanguageSummary)
        languageCard:AddWidget(GUI:CreateDropdown(self.child, L["Addon Language"], languageValues, DandersFramesCharDB, "languageOverride", PromptLanguageReload), 55)
        languageCard:AddWidget(GUI:CreateLabel(self.child,
            L["Override the addon's display language. Auto follows your WoW client language. Translations are community-contributed and may be incomplete."],
            GUI:GroupInnerWidth(languageCard)))
        CloseSection(languageCard)
    end)


    local pageFrame = CreateSubTab("general", "general_frame", L["Frame"])
    BuildPage(pageFrame, function(self, db, Add, AddSpace, AddSyncPoint)



































        Add(CreateCopyButton(self.child, {"frame", "permanentMover", "border", "anchor"}, L["Frame"], "general_frame"), 25, 2)
        








        local legacyGrowthAnchor = {
            TOPLEFT = "START", BOTTOMLEFT = "END", TOPRIGHT = "END", BOTTOMRIGHT = "END",
        }
        if db.raidFlatGrowthAnchor == nil then
            db.raidFlatGrowthAnchor = "START"
        elseif legacyGrowthAnchor[db.raidFlatGrowthAnchor] then
            db.raidFlatGrowthAnchor = legacyGrowthAnchor[db.raidFlatGrowthAnchor]
        end
        if db.raidFlatFrameAnchor == nil then db.raidFlatFrameAnchor = "START" end
        if db.raidFlatColumnAnchor == nil then db.raidFlatColumnAnchor = "START" end
        

        local function UpdateFrames()






            if DF.LightweightUpdateFrameSize then
                DF:LightweightUpdateFrameSize(true)
            end




            if GUI.SelectedMode == "raid" then
                DF._lastRaidLayoutSig = nil
                DF._raidSortApplied   = false
            end
            if DF.headersInitialized then
                DF:ApplyHeaderSettings()
            end
            if GUI.SelectedMode == "raid" then
                DF:UpdateRaidLayout()
                if DF.raidTestMode then DF:UpdateRaidTestFrames() end
            else
                DF:UpdateAllFrames()
            end





            if DF.LightweightUpdatePetFrames then DF:LightweightUpdatePetFrames() end
        end


        local groupsPerRowSlider, rowColSpacingSlider, playersPerRowSlider
        




        local function UpdateDynamicLabels()
            if playersPerRowSlider and playersPerRowSlider.label then
                playersPerRowSlider.label:SetText(db.growDirection == "VERTICAL" and L["Players Per Column"] or L["Players Per Row"])
            end
        end
        
        local function OnGrowthDirectionChanged()
            UpdateDynamicLabels()
            UpdateFrames()
            if GUI.SelectedMode == "raid" and not db.raidUseGroups and not InCombatLockdown() then
                C_Timer.After(0, function()
                    if not InCombatLockdown() then
                        if DF.headersInitialized then DF:ApplyHeaderSettings() end
                        if DF.UpdateRaidLayout then DF:UpdateRaidLayout() end
                    end
                end)
            end

            C_Timer.After(0, function()
                if DF.UpdateRaidGroupLabels then
                    DF:UpdateRaidGroupLabels()
                end
            end)










            C_Timer.After(0, function()
                if GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
            end)
        end
        





















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end








        local function ApplyGroupVisibility()
            if db.raidUseGroups then

                DF:UpdateRaidHeaderVisibility(); DF:PositionRaidHeaders()
            else

                if DF.FlatRaidFrames then
                    DF.FlatRaidFrames:UpdateContainerSize()
                    DF.FlatRaidFrames:UpdateSorting()
                end
            end
            UpdateFrames()
        end

        local function BuildGroupVisGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            local groupVisHintLabel = group:AddWidget(GUI:CreateLabel(parent, L["Choose which groups to display."], 250), 25)
            groupVisHintLabel.fullRow = true

            if not db.raidGroupVisible then
                db.raidGroupVisible = {[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true}
            end

            for i = 1, 8 do
                local groupIndex = i
                local overrideKey = "raidGroupVisible_" .. i
                group:AddWidget(GUI:CreateCheckbox(parent, L["Group"] .. " " .. i, nil, nil,
                    ApplyGroupVisibility,
                    function() return db.raidGroupVisible[groupIndex] ~= false end,
                    function(val) db.raidGroupVisible[groupIndex] = val end,
                    overrideKey
                ), 25)
            end
        end




        local function BuildFrameSizeGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateSlider(parent, L["Frame Width"], 60, 300, 1, db, "frameWidth", UpdateFrames, function() DF:LightweightUpdateFrameSize() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Frame Height"], 20, 300, 1, db, "frameHeight", UpdateFrames, function() DF:LightweightUpdateFrameSize() end, true), 55)
            group:AddWidget(GUI:WithTooltip(GUI:CreateSlider(parent, L["Frame Padding"], 0, 10, 1, db, "framePadding", UpdateFrames, function() DF:LightweightUpdateFrameSize() end, true),
                L["Space between the edge of the frame and its health bar on every side, so the frame background shows as a margin around the bar."]), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Frame Scale"], 0.5, 2.0, 0.05, db, "frameScale", function() DF:UpdateContainerPosition() DF:UpdateRaidContainerPosition() UpdateFrames() end, function() DF:LightweightUpdateFrameScale() end, true), 55)
            local frameSpacingSlider = group:AddWidget(GUI:CreateSlider(parent, L["Frame Spacing"], -5, 50, 1, db, "frameSpacing", UpdateFrames, function() DF:LightweightUpdateFrameSpacing() end, true), 55)
            frameSpacingSlider.hideOn = function() return GUI.SelectedMode == "raid" and not db.raidUseGroups end
        end









        local function FrameSizeSummary(d)
            if not d then return "" end
            local D = DF.Defaults
            local parts = {}
            local w, h = tonumber(d.frameWidth), tonumber(d.frameHeight)
            if w and h then
                parts[#parts + 1] = format("%dx%d", math.floor(w), math.floor(h))
            end



            local function changed(key) return D and D:IsModified(d, key) end
            local sc = tonumber(d.frameScale)
            if sc and changed("frameScale") then
                parts[#parts + 1] = format("%s %.2f", L["Scale"], sc)
            end
            local pad = tonumber(d.framePadding)
            if pad and changed("framePadding") then
                parts[#parts + 1] = format("%s %d", L["Padding"], math.floor(pad))
            end
            local sp = tonumber(d.frameSpacing)
            if sp and changed("frameSpacing") then
                parts[#parts + 1] = format("%s %d", L["Spacing"], math.floor(sp))
            end
            return table.concat(parts, " \194\183 ")
        end




        Add(tools.SectionControls(self.child), 24, "both")


        local contentHeader = GUI:CreateHeader(self.child, L["Content"])
        contentHeader.hideOn = function() return GUI.SelectedMode ~= "raid" end
        Add(contentHeader, 40, 1)
        do


            local function GroupVisSummary(d)
                if not d then return "" end
                local vis = d.raidGroupVisible
                local shown, hidden = 0, {}
                for i = 1, 8 do
                    if type(vis) ~= "table" or vis[i] ~= false then
                        shown = shown + 1
                    else
                        hidden[#hidden + 1] = i
                    end
                end
                local parts = { format("%d/8", shown) }
                if #hidden > 0 and #hidden <= 3 then
                    parts[#parts + 1] = format("%s %s", L["Hidden"], table.concat(hidden, ", "))
                end
                return table.concat(parts, " \194\183 ")
            end





            local band = OpenSection(L["Group Visibility"], "frame_groupvisibility", 1, GroupVisSummary, nil,
                function() return GUI.SelectedMode ~= "raid" end)
            BuildGroupVisGroup({
                group = band, parent = self.child,
                refreshStates = function() self:RefreshStates() end,
            })
            CloseSection(band)
        end

        Add(GUI:CreateHeader(self.child, L["Layout"]), 40, 1)


        local band = OpenSection(L["Frame Size"], "frame_size", 1, FrameSizeSummary, nil, nil, BuildFrameSizeGroup)
        BuildFrameSizeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)














        local function BuildBorderGroup(tools2)
            GUI:CreateBorderControls(tools2.group, db, "frame", {
                parent       = tools2.parent,
                include      = {



                    inset = true, offset = true, blendMode = true,
                    gradient = true,
                    classColor = true, roleColor = true,
                    alpha = true,
                },
                fullUpdate   = function() UpdateFrames() DF:LightweightUpdateBorder() end,
                lightUpdate  = function() DF:LightweightUpdateBorder() end,
                lightColors  = function() DF:LightweightUpdateBorderColor() end,
                refreshStates = tools2.refreshStates,
                sizeMin = 1, sizeMax = 16, sizeStep = 1,
                noShowToggle = tools2.hoistToggles or nil,
            })





            local inside = tools2.group:AddWidget(GUI:CreateCheckbox(tools2.parent, L["Keep Health Bar Inside Border"], db, "healthInsideFrameBorder", function()
                UpdateFrames()
                DF:LightweightUpdateBorder()
            end), 30)
            inside.tooltip = L["Stops the health bar at the inner edge of the frame border instead of running under it, so the border sits over the frame background rather than over health. The resource bar keeps inside the border too."]
            inside.disableOn = function(d) return d.frameShowBorder == false end
            inside.disableReason = L["Turn on Show Border to use this"]
        end
        local function BuildBorderShadowGroup(tools2)
            GUI:CreateBorderShadowControls(tools2.group, db, "frame", {
                parent       = tools2.parent,


                fullUpdate   = function() UpdateFrames() DF:LightweightUpdateBorder() end,
                lightUpdate  = function() DF:LightweightUpdateBorder() end,
                refreshStates = tools2.refreshStates,
                hideWhen     = tools2.shadowHideWhen,
                disableWhen  = tools2.shadowDisableWhen,
                noEnableToggle = tools2.hoistToggles or nil,
            })
        end




        local function BorderOff() return db.frameShowBorder == false end




        local function ApplyBorder()
            UpdateFrames()
            DF:LightweightUpdateBorder()
        end





        local function OnBorderToggle()
            ApplyBorder()
            self:RefreshStates()
            tools.ReflowMounted()
        end




        local function BorderSummary(d)
            if not d then return "" end
            local parts = {}
            local size = tonumber(d.frameBorderSize)
            if size then
                parts[#parts + 1] = format("%dpx", math.floor(size))
            end
            local style = d.frameBorderStyle
            parts[#parts + 1] = (style == "GRADIENT" and L["Gradient"])
                             or (style == "TEXTURE" and L["Texture"])
                             or L["Solid"]


            local src = d.frameBorderColorSource
            if src == "CLASS" then parts[#parts + 1] = L["Class"]
            elseif src == "ROLE" then parts[#parts + 1] = L["Role"] end



            local c = d.frameBorderColor
            local a = type(c) == "table" and tonumber(c.a) or nil
            if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            return table.concat(parts, " \194\183 ")
        end

        local function ShadowSummary(d)
            if not d then return "" end
            local parts = {}
            local size = tonumber(d.frameBorderShadowSize)
            if size then parts[#parts + 1] = format("%dpx", math.floor(size)) end
            local ox = tonumber(d.frameBorderShadowOffsetX) or 0
            local oy = tonumber(d.frameBorderShadowOffsetY) or 0
            if ox ~= 0 or oy ~= 0 then
                parts[#parts + 1] = format("%d, %d", math.floor(ox), math.floor(oy))
            end
            return table.concat(parts, " \194\183 ")
        end



        local function ShadowGatedOff(d) return (d or db).frameShowBorder == false end






        local function BuildBorderShadowPinned(tools2)
            tools2.shadowDisableWhen = BorderOff
            BuildBorderShadowGroup(tools2)
        end



        Add(GUI:CreateHeader(self.child, L["Appearance"]), 40, 2)





        local borderBand = OpenSection(L["Border"], "frame_border", 2, BorderSummary, nil, nil, BuildBorderGroup, {
            db = db, key = "frameShowBorder", label = L["Show Border"],
            isOn = function(d) return d.frameShowBorder ~= false end,
            onChanged = OnBorderToggle,
        })
        BuildBorderGroup({
            group = borderBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggles = true,
        })
        CloseSection(borderBand)




        local shadowBand = OpenSection(L["Border Shadow"], "frame_bordershadow", 2, ShadowSummary, ShadowGatedOff, nil,
            BuildBorderShadowPinned, {
                db = db, key = "frameBorderShadowEnabled", label = L["Border Shadow"],
                disableOn = ShadowGatedOff,
                onChanged = OnBorderToggle,
            })
        BuildBorderShadowGroup({
            group = shadowBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            shadowDisableWhen = BorderOff,
            hoistToggles = true,
        })
        CloseSection(shadowBand)





























































        local isVert = db.growDirection == "VERTICAL"
        local MAIN_START  = isVert and L["Top"]  or L["Left"]
        local MAIN_END    = isVert and L["Bottom"] or L["Right"]
        local CROSS_START = isVert and L["Left"] or L["Top"]
        local CROSS_END   = isVert and L["Right"] or L["Bottom"]














        local function GrowDirectionOptions(grouped)
            if grouped then
                return { _order = { "HORIZONTAL", "VERTICAL" }, HORIZONTAL = L["Columns"], VERTICAL = L["Rows"] }
            end
            return { _order = { "HORIZONTAL", "VERTICAL" }, HORIZONTAL = L["Rows"], VERTICAL = L["Columns"] }
        end



        local function GrowDirectionTooltip(grouped)
            if grouped then
                return L["The shape each raid group takes. Columns stack the five players downward and run the groups across; Rows lay them out sideways and stack the groups down.\n\nThe 'Groups Before Wrap' setting below counts the GROUPS, not the players."]
            end
            return L["The shape each line of frames takes. Rows run left to right, Columns run top to bottom."]
        end







        local function GrowthAnchorOptions()
            return { _order = { "START", "CENTER", "END" }, START= MAIN_START, CENTER= L["Center"], END= MAIN_END }
        end




        local function BuildLayoutDirectionGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local growOptions = GrowDirectionOptions(false)
            local growDrop = group:AddWidget(GUI:CreateDropdown(parent, L["Growth Direction"], growOptions, db, "growDirection", OnGrowthDirectionChanged), 55)
            growDrop.hideOn = function() return GUI.SelectedMode == "raid" and db.raidUseGroups end
            growDrop.tooltip = GrowDirectionTooltip(false)


            local groupGrowOptions = GrowDirectionOptions(true)
            local groupGrowDrop = group:AddWidget(GUI:CreateDropdown(parent, L["Growth Direction"], groupGrowOptions, db, "growDirection", OnGrowthDirectionChanged), 55)
            groupGrowDrop.hideOn = function() return not (GUI.SelectedMode == "raid" and db.raidUseGroups) end
            groupGrowDrop.tooltip = GrowDirectionTooltip(true)















            local anchorOptions = GrowthAnchorOptions()
            local anchorDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Frames Grow From"], anchorOptions, db, "growthAnchor", UpdateFrames), 55)
            anchorDropdown.hideOn = function() return GUI.SelectedMode == "raid" end
        end








        local function LayoutDirectionSummary(d)
            if not d then return "" end
            local parts = {}
            local vert    = d.growDirection == "VERTICAL"
            local grouped = GUI.SelectedMode == "raid" and d.raidUseGroups


            if grouped then
                parts[#parts + 1] = vert and L["Rows"] or L["Columns"]
            else
                parts[#parts + 1] = vert and L["Columns"] or L["Rows"]
            end
            if GUI.SelectedMode ~= "raid" then
                local a = d.growthAnchor or "START"
                parts[#parts + 1] = (a == "CENTER" and L["Center"])
                                 or (a == "END" and (vert and L["Bottom"] or L["Right"]))
                                 or (vert and L["Top"] or L["Left"])
            end
            return table.concat(parts, " \194\183 ")
        end






        local band = OpenSection(L["Layout Direction"], "frame_layoutdirection", 1, LayoutDirectionSummary)
        BuildLayoutDirectionGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)














        local function ApplyRaidUseGroups()




















            db.growDirection = (db.growDirection == "HORIZONTAL") and "VERTICAL" or "HORIZONTAL"
            UpdateFrames()






            if not db.raidUseGroups then
                if not InCombatLockdown() and DF.UpdateRaidGroupLabels then DF:UpdateRaidGroupLabels() end
                C_Timer.After(0, function()
                    if DF.FlatRaidFrames then
                        if not DF.FlatRaidFrames.initialized and not InCombatLockdown() then
                            DF.FlatRaidFrames:Initialize()
                        end
                        if DF.FlatRaidFrames.initialized then DF.FlatRaidFrames:SetEnabled(true) end
                    end
                    if not InCombatLockdown() then
                        if DF.headersInitialized then DF:ApplyHeaderSettings() end
                        if DF.UpdateRaidLayout then DF:UpdateRaidLayout() end
                    end
                end)
            else
                if DF.FlatRaidFrames and DF.FlatRaidFrames.initialized then
                    DF.FlatRaidFrames:SetEnabled(false)
                end
            end
        end



        local function BuildRaidModeGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            if not tools2.hoistToggle then
                group:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(parent, L["Use Group-Based Layout"], db, "raidUseGroups", function()
                    ApplyRaidUseGroups()
                    if GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                end), L["Lays the raid out as separate groups 1 to 8. Turn it off to put everyone in one grid that wraps after a set number of players and sorts the whole raid together."]), 30)
            end
            group:AddWidget(GUI:CreateLabel(parent, L["Enabled: Players organized by raid groups (1-8).\nDisabled: All players in one flat grid."], 250), 45)
        end



        local function RaidModeSummary(d)
            if not d then return "" end
            return d.raidUseGroups and L["Groups"] or L["Flat"]
        end







        local band = OpenSection(L["Raid Layout Mode"], "frame_raidmode", 1, RaidModeSummary, nil,
            function() return GUI.SelectedMode ~= "raid" end)
        BuildRaidModeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)











        local function BuildGroupLayoutGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local groupLayoutHint = db.growDirection == "VERTICAL" and L["Players stack horizontally, groups grow top-to-bottom."] or L["Players stack vertically, groups grow left-to-right."]


            group:AddWidget(GUI:CreateLabel(parent, groupLayoutHint, 250), 25)
        





            local groupSpacingSlider = group:AddWidget(GUI:CreateSlider(parent, L["Group Spacing"], -5, 100, 1, db, "raidGroupSpacing", UpdateFrames, function() DF:LightweightUpdateRaidLayout() end, true), 55)
            groupSpacingSlider.tooltip = isVert and L["Gap between one group and the next down the same column."]
                or L["Gap between one group and the next along the same row."]





            rowColSpacingSlider = group:AddWidget(GUI:CreateSlider(parent, L["Wrap Spacing"], -5, 100, 1, db, "raidRowColSpacing", UpdateFrames, function() DF:LightweightUpdateRaidLayout() end, true), 55)
            rowColSpacingSlider.tooltip = isVert and L["Gap between one column of groups and the column beside it."]
                or L["Gap between one row of groups and the row below it."]








            local function UpdateFramesAndGates()
                UpdateFrames()
                if group.RefreshChildStates then group:RefreshChildStates() end
            end
            groupsPerRowSlider = group:AddWidget(GUI:CreateSlider(parent, L["Groups Before Wrap"], 1, 8, 1, db, "raidGroupsPerRow", UpdateFramesAndGates, function()
                DF:LightweightUpdateRaidLayout()
                if group.RefreshChildStates then group:RefreshChildStates() end
            end, true), 55)
            groupsPerRowSlider.tooltip = isVert and L["How many groups sit in a column before a new column starts. At 8, every group shares one column."]
                or L["How many groups sit on a row before a new row starts. At 8, every group shares one row."]



















            local groupAnchorGrid = group:AddWidget(



                GUI:CreateAnchorGrid(parent, L["Groups Anchor"], db, "raidGroupAnchor", "raidGroupRowGrowth", UpdateFramesAndGates, {
                    verticalInertFn = function(d) return (d.raidGroupsPerRow or 8) >= 8 end,




                    transposedFn = function(d) return d.growDirection == "VERTICAL" end,











                    wrapMirroredFn = function(d)
                        local playersEnd = (d.raidPlayerAnchor or "START") == "END"
                        if (d.raidGroupCenterMode or "ALL") == "MAIN" and (d.raidGroupAnchor or "START") == "CENTER" then
                            return not playersEnd
                        end
                        return playersEnd
                    end,
                }))





            groupAnchorGrid.tooltip = L["Which corner of the frame area the groups start from, and which way they fill. The area is always sized for all eight groups, so the unused space falls on the opposite side."]
















            local function UpdatePinMainGroup()
                UpdateFrames()
                if DF.UpdateRaidContainerPosition then DF:UpdateRaidContainerPosition() end
                if groupAnchorGrid and groupAnchorGrid.Refresh then groupAnchorGrid:Refresh() end
            end









            local centerModeOptions = { _order = { "ALL", "MAIN" },
                ALL = L["Default"], MAIN = L["Fixed"] }
            local centerModeDrop = group:AddWidget(GUI:CreateDropdown(parent, L["Center Mode"], centerModeOptions, db, "raidGroupCenterMode", UpdatePinMainGroup), 55)
            centerModeDrop.disableOn = function(d)
                d = d or db
                return (d.raidGroupAnchor or "START") ~= "CENTER" or (d.raidGroupsPerRow or 8) >= 8
            end
            centerModeDrop.tooltip = L["What happens when your groups wrap onto more than one row. Needs Groups Anchor on a centre position.\n\nDefault: all groups stay centred together, so they shift sideways as the raid fills up.\n\nFixed: the first groups stay put, and extra groups appear to one side of them."]




            local playerAnchorOptions = { _order = { "START", "END" }, START= CROSS_START, END= CROSS_END }


















            local function SetPlayerAnchorKeepingBlock(v)
                local prev = db.raidPlayerAnchor or "START"
                db.raidPlayerAnchor = v
                if prev ~= v and (db.raidGroupsPerRow or 8) < 8 then
                    db.raidGroupRowGrowth = (db.raidGroupRowGrowth == "END") and "START" or "END"
                end
            end








            local function PlayerAnchorRuntimeWrite(v, prevGlobal)
                local AP = DF.AutoProfilesUI
                if not AP or (prevGlobal or "START") == v then return end
                local base = DF._realRaidDB
                if not base or (base.raidGroupsPerRow or 8) >= 8 then return end
                if AP.IsOverriddenByRuntime and AP:IsOverriddenByRuntime("raidGroupRowGrowth") then
                    AP:HandleRuntimeWrite("raidGroupRowGrowth",
                        (base.raidGroupRowGrowth == "END") and "START" or "END")
                end
            end


            local playerAnchorDrop = group:AddWidget(GUI:CreateDropdown(parent, L["Players Grow From"], playerAnchorOptions, db, "raidPlayerAnchor", UpdateFramesAndGates, nil, SetPlayerAnchorKeepingBlock,
                { onRuntimeWrite = PlayerAnchorRuntimeWrite }), 55)
            playerAnchorDrop.tooltip = L["Which end of a group its players fill from. A group with fewer than five players leaves its empty space at the opposite end."]
        
        end






        local function GroupLayoutSummary(d)
            if not d then return "" end
            local parts = {}
            parts[#parts + 1] = format("%s %d", L["Wrap"], tonumber(d.raidGroupsPerRow) or 8)
            local gap = tonumber(d.raidGroupSpacing)
            if gap then parts[#parts + 1] = format("%s %d", L["Gap"], math.floor(gap)) end
            if (d.raidGroupCenterMode or "ALL") == "MAIN" then
                parts[#parts + 1] = L["Fixed"]
            end
            return table.concat(parts, " \194\183 ")
        end





        local band = OpenSection(L["Group Layout Settings"], "frame_grouplayout", 1, GroupLayoutSummary, nil,
            function() return GUI.SelectedMode ~= "raid" or not db.raidUseGroups end, BuildGroupLayoutGroup)
        BuildGroupLayoutGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)

















        local function BuildGroupOrderGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Drag to reorder groups. Top = first."], 250), 25)

            local playerGroupFirstCheck = group:AddWidget(GUI:CreateCheckbox(parent, L["My Group First"], db, "raidPlayerGroupFirst", function()
                if DF.UpdatePlayerGroupTracking then DF:UpdatePlayerGroupTracking() end
                if DF.UpdateRaidGroupOrderAttributes then DF:UpdateRaidGroupOrderAttributes() end
                DF:TriggerRaidPosition()
                UpdateFrames()
            end), 25)
            playerGroupFirstCheck.tooltip = L["When enabled, the group you are in will always be displayed first."]

            if not db.raidGroupDisplayOrder then
                db.raidGroupDisplayOrder = {1, 2, 3, 4, 5, 6, 7, 8}
            end

            local groupOrderWidget = GUI:CreateGroupOrderList(parent, db, "raidGroupDisplayOrder", function()
                if DF.UpdateRaidGroupOrderAttributes then DF:UpdateRaidGroupOrderAttributes() end
                DF:TriggerRaidPosition()
                UpdateFrames()
            end)
            group:AddWidget(groupOrderWidget, 230)
        end



        local function GroupOrderSummary(d)
            if not d then return "" end
            local order = d.raidGroupDisplayOrder
            local parts = {}
            if type(order) == "table" and #order > 0 then
                local seen, out = {}, {}
                for _, n in ipairs(order) do
                    n = tonumber(n)
                    if n and n >= 1 and n <= 8 and not seen[n] then
                        seen[n] = true
                        out[#out + 1] = n
                    end
                end
                for i = 1, 8 do
                    if not seen[i] then out[#out + 1] = i end
                end
                parts[#parts + 1] = table.concat(out, " ")
            end
            if d.raidPlayerGroupFirst then parts[#parts + 1] = L["My Group First"] end
            return table.concat(parts, " \194\183 ")
        end




        local band = OpenSection(L["Group Display Order"], "frame_grouporder", 1, GroupOrderSummary, nil,
            function() return GUI.SelectedMode ~= "raid" or not db.raidUseGroups end)
        BuildGroupOrderGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)





        local function UpdateFlatLayoutFull()
            if InCombatLockdown() then return end
            if DF.headersInitialized then DF:ApplyHeaderSettings() end
            if GUI.SelectedMode == "raid" then DF:UpdateRaidLayout() end
        end

        local function BuildFlatGridGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["All players in a unified grid. Sorting applies raid-wide."], 250), 25)

            local playersPerLabel = db.growDirection == "VERTICAL" and L["Players Per Column"] or L["Players Per Row"]
            playersPerRowSlider = group:AddWidget(GUI:CreateSlider(parent, playersPerLabel, 1, 40, 1, db, "raidPlayersPerRow", UpdateFlatLayoutFull, UpdateFlatLayoutFull, true), 55)









            local growthAnchorOptions = { _order = { "START", "CENTER", "END" }, START= CROSS_START, CENTER= L["Center"], END= CROSS_END }
            group:AddWidget(GUI:WithTooltip(GUI:CreateDropdown(parent, L["Grid Alignment"], growthAnchorOptions, db, "raidFlatGrowthAnchor", UpdateFrames),
                L["Where the grid sits inside the space kept for a full 40-player raid when fewer players are shown. Center keeps it in the middle, and the other options push it to that edge."]), 55)



            local flatColumnLabel = db.growDirection == "VERTICAL" and L["Columns Grow From"] or L["Rows Grow From"]
            local flatColumnTip = db.growDirection == "VERTICAL"
                and L["Which side the first column starts at. New columns are added towards the other side as the raid fills."]
                or L["Which edge the first row starts at. New rows are added towards the other edge as the raid fills."]
            local flatColumnOptions = { _order = { "START", "END" }, START= CROSS_START, END= CROSS_END }
            group:AddWidget(GUI:WithTooltip(GUI:CreateDropdown(parent, flatColumnLabel, flatColumnOptions, db, "raidFlatColumnAnchor", UpdateFrames), flatColumnTip), 55)





            local flatFillOptions = { _order = { "START", "END" }, START= MAIN_START, END= MAIN_END }
            group:AddWidget(GUI:CreateDropdown(parent, L["Players Grow From"], flatFillOptions, db, "raidFlatFrameAnchor", UpdateFrames), 55)

            group:AddWidget(GUI:CreateSlider(parent, L["Horizontal Spacing"], -5, 100, 1, db, "raidFlatHorizontalSpacing", UpdateFrames, function() DF:LightweightUpdateFrameSize() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Vertical Spacing"], -5, 100, 1, db, "raidFlatVerticalSpacing", UpdateFrames, function() DF:LightweightUpdateFrameSize() end, true), 55)
        end







        local function FlatGridSummary(d)
            if not d then return "" end
            local parts = {}
            parts[#parts + 1] = format("%s %d", L["Wrap"], tonumber(d.raidPlayersPerRow) or 1)
            local vert = d.growDirection == "VERTICAL"
            local a = d.raidFlatGrowthAnchor or "START"
            parts[#parts + 1] = (a == "CENTER" and L["Center"])
                             or (a == "END" and (vert and L["Right"] or L["Bottom"]))
                             or (vert and L["Left"] or L["Top"])
            return table.concat(parts, " \194\183 ")
        end





        local band = OpenSection(L["Flat Grid Settings"], "frame_flatgrid", 1, FlatGridSummary, nil,
            function() return GUI.SelectedMode ~= "raid" or db.raidUseGroups end, BuildFlatGridGroup)
        BuildFlatGridGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)
        






        if groupsPerRowSlider and groupsPerRowSlider.label then
            groupsPerRowSlider:HookScript("OnShow", UpdateDynamicLabels)
        end
        if rowColSpacingSlider and rowColSpacingSlider.label then
            rowColSpacingSlider:HookScript("OnShow", UpdateDynamicLabels)
        end
        if playersPerRowSlider and playersPerRowSlider.label then
            playersPerRowSlider:HookScript("OnShow", UpdateDynamicLabels)
        end








        local moverAnchorValues = {
            TOPLEFT= L["Top Left"], TOP= L["Top"], TOPRIGHT= L["Top Right"],
            LEFT= L["Left"], RIGHT= L["Right"],
            BOTTOMLEFT= L["Bottom Left"], BOTTOM= L["Bottom"], BOTTOMRIGHT= L["Bottom Right"],
        }





        local function BuildPermanentMoverGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            if not tools2.hoistToggle then
                group:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(parent, L["Enable Permanent Mover"], db, "permanentMover", function()
                    DF:UpdatePermanentMoverVisibility()
                end), L["Adds a handle beside your frames that stays on screen while they are locked. Drag it to move the frames, or click it to run the actions set below."]), 30)
            end

            local permMoverAnchor = group:AddWidget(
                GUI:CreateDropdown(parent, L["Handle Position"], moverAnchorValues, db, "permanentMoverAnchor", function()
                    DF:UpdatePermanentMoverAnchor(GUI.SelectedMode)
                end), 55)
            permMoverAnchor.disableOn = function(d) return not d.permanentMover end

            local attachValues = { CONTAINER= L["Container"], FIRST= L["First Unit"], LAST= L["Last Unit"] }
            local permAttach = group:AddWidget(
                GUI:CreateDropdown(parent, L["Attach To"], attachValues, db, "permanentMoverAttachTo", function()
                    DF:UpdatePermanentMoverAnchor(GUI.SelectedMode)
                end), 55)
            permAttach.disableOn = function(d) return not d.permanentMover end
            permAttach.tooltip = L["Attach the handle to the container, the first visible unit, or the last visible unit."]

            local function PermMoverAnchorUpdate() DF:UpdatePermanentMoverAnchor(GUI.SelectedMode) end
            local function PermMoverSizeUpdate() DF:UpdatePermanentMoverSize(GUI.SelectedMode) end

            local permOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -500, 500, 1, db, "permanentMoverOffsetX", PermMoverAnchorUpdate, PermMoverAnchorUpdate), 55)
            permOffsetX.disableOn = function(d) return not d.permanentMover end

            local permOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -500, 500, 1, db, "permanentMoverOffsetY", PermMoverAnchorUpdate, PermMoverAnchorUpdate), 55)
            permOffsetY.disableOn = function(d) return not d.permanentMover end

            local permWidth = group:AddWidget(GUI:CreateSlider(parent, L["Handle Width"], 5, 500, 1, db, "permanentMoverWidth", PermMoverSizeUpdate, PermMoverSizeUpdate), 55)
            permWidth.disableOn = function(d) return not d.permanentMover end

            local permHeight = group:AddWidget(GUI:CreateSlider(parent, L["Handle Height"], 5, 500, 1, db, "permanentMoverHeight", PermMoverSizeUpdate, PermMoverSizeUpdate), 55)
            permHeight.disableOn = function(d) return not d.permanentMover end

            local permHover = group:AddWidget(GUI:CreateCheckbox(parent, L["Show on Hover Only"], db, "permanentMoverShowOnHover", function()
                DF:UpdatePermanentMoverVisibility()
            end), 30)
            permHover.disableOn = function(d) return not d.permanentMover end
            permHover.tooltip = L["Handle is invisible until you hover over it. Fades in and out smoothly."]

            local permCombat = group:AddWidget(GUI:CreateCheckbox(parent, L["Hide in Combat"], db, "permanentMoverHideInCombat", function()
                DF:UpdatePermanentMoverCombatState()
            end), 30)
            permCombat.disableOn = function(d) return not d.permanentMover end
            permCombat.tooltip = L["Hides the handle during combat. If disabled, the handle changes color to indicate it is locked."]

            local permColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Handle Color"], db, "permanentMoverColor", false, function()
                DF:UpdatePermanentMoverColor(GUI.SelectedMode)
            end), 35)
            permColor.disableOn = function(d) return not d.permanentMover end

            local permCombatColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Combat Color"], db, "permanentMoverCombatColor", false, nil), 35)
            permCombatColor.disableOn = function(d) return not d.permanentMover end
            permCombatColor.tooltip = L["Color shown when in combat to indicate the handle is locked."]


            local actionValues = {}
            for id, data in pairs(DF.PERM_MOVER_ACTIONS) do
                actionValues[id] = data.label
            end

            local actionTip = L["What clicking the handle this way does: Quick Switch opens a list of profiles to pick from, and Cycle Next moves straight to the next one. In combat only Open Settings, Reload UI, Ready Check and Pull Timer work."]

            local permActionLeft = group:AddWidget(GUI:CreateDropdown(parent, L["Left Click"], actionValues, db, "permanentMoverActionLeft"), 55)
            permActionLeft.disableOn = function(d) return not d.permanentMover end
            permActionLeft.tooltip = actionTip

            local permActionRight = group:AddWidget(GUI:CreateDropdown(parent, L["Right Click"], actionValues, db, "permanentMoverActionRight"), 55)
            permActionRight.disableOn = function(d) return not d.permanentMover end
            permActionRight.tooltip = actionTip

            local permActionShiftLeft = group:AddWidget(GUI:CreateDropdown(parent, L["Shift+Left Click"], actionValues, db, "permanentMoverActionShiftLeft"), 55)
            permActionShiftLeft.disableOn = function(d) return not d.permanentMover end
            permActionShiftLeft.tooltip = actionTip

            local permActionShiftRight = group:AddWidget(GUI:CreateDropdown(parent, L["Shift+Right Click"], actionValues, db, "permanentMoverActionShiftRight"), 55)
            permActionShiftRight.disableOn = function(d) return not d.permanentMover end
            permActionShiftRight.tooltip = actionTip

            local permPullTimer = group:AddWidget(GUI:CreateSlider(parent, L["Pull Timer Duration"], 3, 30, 1, db, "permanentMoverPullTimerDuration"), 55)
            permPullTimer.disableOn = function(d) return not d.permanentMover end
            permPullTimer.tooltip = L["Duration in seconds for the Pull Timer quick action."]
        end





        local function PermMoverSummary(d)
            if not d then return "" end
            local parts = {}
            local pos = d.permanentMoverAnchor and moverAnchorValues[d.permanentMoverAnchor]
            if pos then parts[#parts + 1] = pos end
            local w, h = tonumber(d.permanentMoverWidth), tonumber(d.permanentMoverHeight)
            if w and h then
                parts[#parts + 1] = format("%dx%d", math.floor(w), math.floor(h))
            end
            local attach = d.permanentMoverAttachTo
            if attach == "FIRST" then parts[#parts + 1] = L["First Unit"]
            elseif attach == "LAST" then parts[#parts + 1] = L["Last Unit"] end
            return table.concat(parts, " \194\183 ")
        end




        Add(GUI:CreateHeader(self.child, L["Movement"]), 40, 1)





        local band = OpenSection(L["Permanent Mover"], "frame_permanentmover", 1, PermMoverSummary, nil, nil, nil, {
            db = db, key = "permanentMover", label = L["Enable Permanent Mover"],
            tooltip = L["Adds a handle beside your frames that stays on screen while they are locked. Drag it to move the frames, or click it to run the actions set below."],
            onChanged = function()
                DF:UpdatePermanentMoverVisibility()
                self:RefreshStates()
            end,
        })
        BuildPermanentMoverGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "general_sorting", label = L["Sorting"]},
            {pageId = "bars_health", label = L["Health Bar"]},
        }), 30, "both")
    end)
    


    DF._SetupGUIPagesPart2(GUI, CreateCategory, CreateSubTab, BuildPage, L, AddColorsPageLink, CreateCopyButton)
end
