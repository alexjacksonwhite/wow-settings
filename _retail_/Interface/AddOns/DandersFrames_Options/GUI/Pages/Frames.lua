







local DF = DandersFrames
local format = string.format
function DF._SetupGUIPagesPart2(GUI, CreateCategory, CreateSubTab, BuildPage, L, AddColorsPageLink, CreateCopyButton, pagePinnedFrames, pageBuffs, pageIcons)
    local pageGlobalFonts = CreateSubTab("general", "general_fonts", L["Fonts"])
    BuildPage(pageGlobalFonts, function(self, db, Add, AddSpace, AddSyncPoint)



        Add(CreateCopyButton(self.child, {}, L["Fonts"], "general_fonts"), 0, 2)






        if not DF.GlobalFontTemp then
            DF.GlobalFontTemp = {
                font = db.nameFont or "Fonts\\FRIZQT__.TTF",
                outline = db.nameTextOutline or "OUTLINE",
                scope = "all",
            }
        end

















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end










        local function MirrorShadowToRaid()
            local p, r = DF.db and DF.db.party, DF.db and DF.db.raid
            if not (p and r) then return end
            r.fontShadowOffsetX, r.fontShadowOffsetY = p.fontShadowOffsetX, p.fontShadowOffsetY
            local c = p.fontShadowColor
            r.fontShadowColor = c and { r = c.r, g = c.g, b = c.b, a = c.a } or nil
        end

        local function UpdateShadowSettings()
            MirrorShadowToRaid()

            if DF.ClearFontCache then DF:ClearFontCache() end
            DF:UpdateAllFrames()
            if GUI.SelectedMode == "raid" and DF.UpdateRaidLayout then DF:UpdateRaidLayout() end
            if DF.ApplyPetSettings then DF:ApplyPetSettings() end

            if DF.RefreshPinnedFonts then DF:RefreshPinnedFonts() end


            if DF.TextDesigner and DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshLiveFrames then
                DF.TextDesigner.Preview:RefreshLiveFrames()
            end
        end

        local function LightweightShadowUpdate()
            MirrorShadowToRaid()
            if DF.LightweightUpdateFontShadows then DF:LightweightUpdateFontShadows() end
        end









        local function BuildFontSelectionGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Set a font and outline style, then click Apply to update ALL text elements."], 250), 40)

            group:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], DF.GlobalFontTemp, "font", function() end), 55)

            group:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], DF.GlobalFontTemp, "outline", function() end), 55)
            group:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], DF.GlobalFontTemp, "outline", function() end), 30)


            local scopeOptions = { all = L["All"], party = L["Party"], raid = L["Raid"],
                _order = { "all", "party", "raid" } }
            if DF.UnitFrames and DF.UnitFrames.ApplyGlobalFont then
                scopeOptions.unitframes = L["Unit Frames"]
                scopeOptions._order[#scopeOptions._order + 1] = "unitframes"
            end
            group:AddWidget(GUI:CreateDropdown(parent, L["Apply to"], scopeOptions, DF.GlobalFontTemp, "scope", function() end), 55)


            local applyBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            GUI:StyleButton(applyBtn, { width = 120, height = 28, text = L["Apply to All"] })
            applyBtn.text = applyBtn.Text



            local function ApplyFontToMode(db, font, outline)
                db.nameFont = font; db.nameTextOutline = outline
                db.healthFont = font; db.healthTextOutline = outline
                db.statusTextFont = font; db.statusTextOutline = outline
                db.buffStackFont = font; db.buffStackOutline = outline
                db.buffDurationFont = font; db.buffDurationOutline = outline
                db.debuffStackFont = font; db.debuffStackOutline = outline
                db.debuffDurationFont = font; db.debuffDurationOutline = outline
                db.petNameFont = font; db.petNameFontOutline = outline
                db.petHealthFont = font; db.petHealthFontOutline = outline
                db.personalTargetedSpellDurationFont = font; db.personalTargetedSpellDurationOutline = outline
                db.targetedListFont = font; db.targetedListFontOutline = outline
                db.defensiveIconDurationFont = font; db.defensiveIconDurationOutline = outline
                db.statusIconFont = font; db.statusIconFontOutline = outline


                db.afkIconTimerFont = nil; db.afkIconTimerOutline = nil
                if db.groupLabelFont ~= nil then
                    db.groupLabelFont = font; db.groupLabelOutline = outline
                end














                local _adMode = (db == DF.db.raid) and "raid" or "party"
                local _adCfg = (DF.GetModeBaseAuraDesigner and DF:GetModeBaseAuraDesigner(_adMode))
                    or (DF.GetModeAuraDesigner and DF:GetModeAuraDesigner(_adMode))
                if _adCfg then
                    if not _adCfg.defaults then _adCfg.defaults = {} end
                    local adDefaults = _adCfg.defaults
                    adDefaults.durationFont = font; adDefaults.durationOutline = outline
                    adDefaults.stackFont = font; adDefaults.stackOutline = outline




                    local function _clearAuraRecord(rec)
                        if type(rec) ~= "table" then return end
                        if type(rec.indicators) == "table" then
                            for _, inst in ipairs(rec.indicators) do
                                if type(inst) == "table" then
                                    inst.durationFont = nil; inst.durationOutline = nil
                                    inst.stackFont = nil; inst.stackOutline = nil
                                end
                            end
                        end


                        for _, tk in pairs({ "icon", "square", "bar" }) do
                            local t = rec[tk]
                            if type(t) == "table" then
                                t.durationFont = nil; t.durationOutline = nil
                                t.stackFont = nil; t.stackOutline = nil
                            end
                        end
                    end
                    if type(_adCfg.auras) == "table" then
                        for _, specAuras in pairs(_adCfg.auras) do
                            if type(specAuras) == "table" then
                                for _, rec in pairs(specAuras) do _clearAuraRecord(rec) end
                            end
                        end
                    end
                    if type(_adCfg.otherAuras) == "table" then
                        for _, rec in pairs(_adCfg.otherAuras) do _clearAuraRecord(rec) end
                    end



                    local function _styleGroup(g)
                        if type(g) ~= "table" then return end
                        local s = g.style
                        if type(s) ~= "table" then s = {}; g.style = s end
                        s.durationFont = font; s.durationOutline = outline
                        s.stackFont = font; s.stackOutline = outline
                    end
                    if type(_adCfg.layoutGroups) == "table" then
                        for _, v in pairs(_adCfg.layoutGroups) do
                            if type(v) == "table" and v.id ~= nil then
                                _styleGroup(v)
                            elseif type(v) == "table" then
                                for _, g in pairs(v) do _styleGroup(g) end
                            end
                        end
                    end
                    if type(_adCfg.otherLayoutGroups) == "table" then
                        for _, g in pairs(_adCfg.otherLayoutGroups) do _styleGroup(g) end
                    end
                    if type(_adCfg.debuffGroups) == "table" then
                        for _, g in pairs(_adCfg.debuffGroups) do _styleGroup(g) end
                    end
                end






                local _tdMode = (db == DF.db.raid) and "raid" or "party"
                local _tdCfg = (DF.GetModeBaseTextDesigner and DF:GetModeBaseTextDesigner(_tdMode))
                    or (DF.GetModeTextDesigner and DF:GetModeTextDesigner(_tdMode))
                if _tdCfg then
                    if _tdCfg.elements then
                        for _, el in ipairs(_tdCfg.elements) do
                            el.font = font; el.outline = outline
                        end
                    end

                    if not _tdCfg.globalDefaults then _tdCfg.globalDefaults = {} end
                    _tdCfg.globalDefaults.font = font
                    _tdCfg.globalDefaults.outline = outline
                end
            end

            applyBtn:SetScript("OnClick", function()
                local font = DF.GlobalFontTemp.font
                local outline = DF.GlobalFontTemp.outline
                local scope = DF.GlobalFontTemp.scope or "all"

                if scope == "both" then scope = "all" end


                if DF.ClearFontCache then DF:ClearFontCache() end

                for _, mode in ipairs({ "party", "raid" }) do
                    if (scope == "all" or scope == mode) and DF.db and DF.db[mode] then
                        ApplyFontToMode(DF.db[mode], font, outline)
                    end
                end

                local UF = DF.UnitFrames
                if (scope == "all" or scope == "unitframes") and UF and UF.ApplyGlobalFont then
                    UF:ApplyGlobalFont(font, outline)
                end

                DF:UpdateAllFrames()
                if (scope == "all" or scope == "raid") and DF.UpdateRaidLayout then DF:UpdateRaidLayout() end
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
                if (DF.testMode or DF.raidTestMode) and DF.UpdateAllTestTargetedSpell then DF:UpdateAllTestTargetedSpell() end
                if DF.UpdateTestPersonalTargetedSpells then DF:UpdateTestPersonalTargetedSpells() end
                if DF.UpdateTargetedListLayout then DF:UpdateTargetedListLayout() end
                if DF.UpdateAllFramesStatusIcons then DF:UpdateAllFramesStatusIcons() end


                if DF.RefreshTestFrames then DF:RefreshTestFrames() end


                if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                    DF.AuraDesigner.Engine:ForceRefreshAllFrames()
                end

                if DF.AuraDesigner_RefreshPage then DF:AuraDesigner_RefreshPage() end


                if DF.TextDesigner and DF.TextDesigner.Preview and DF.TextDesigner.Preview.RefreshLiveFrames then
                    DF.TextDesigner.Preview:RefreshLiveFrames()
                end

                DF:Say("Applied global font settings to all text elements.")
            end)
            group:AddWidget(applyBtn, 35)

            group:AddWidget(GUI:CreateCheckbox(parent, L["Crisp Font Rendering (SDF)"], DF.db, "fontSlug", function()
                if DF.ClearFontCache then DF:ClearFontCache() end
                DF:UpdateAllFrames()
                if GUI.SelectedMode == "raid" and DF.UpdateRaidLayout then DF:UpdateRaidLayout() end
                if DF.ApplyPetSettings then DF:ApplyPetSettings() end
                if DF.RefreshTestFrames then DF:RefreshTestFrames() end
            end), 30)
            group:AddWidget(GUI:CreateLabel(parent, L["Renders text with signed-distance-field smoothing for sharper edges at any size. Applies to None and Outline styles only (not Monochrome, Thick, or Shadow)."], 250), 50)
        end


        local function BuildShadowSettingsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local shadowDB = DF:GetDB("party")
            group:AddWidget(GUI:CreateLabel(parent, L["These settings apply when using 'Shadow' outline style. Use larger offsets for more dramatic shadows."], 250), 40)

            group:AddWidget(GUI:CreateSlider(parent, L["Shadow X Offset"], -10, 10, 0.5, shadowDB, "fontShadowOffsetX", UpdateShadowSettings, LightweightShadowUpdate), 50)
            group:AddWidget(GUI:CreateSlider(parent, L["Shadow Y Offset"], -10, 10, 0.5, shadowDB, "fontShadowOffsetY", UpdateShadowSettings, LightweightShadowUpdate), 50)
            group:AddWidget(GUI:CreateColorPicker(parent, L["Shadow Color"], shadowDB, "fontShadowColor", true, UpdateShadowSettings, LightweightShadowUpdate, true), 40)
        end




        Add(tools.SectionControls(self.child), 24, "both")
















        Add(GUI:CreateHeader(self.child, L["Text"]), 40, "both")



        local function GlobalFontSummary()
            return format("SDF %s", DF.db.fontSlug and L["On"] or L["Off"])
        end
        local fontCard = OpenSection(L["Font Settings"], "fonts_global", 1, GlobalFontSummary)
        BuildFontSelectionGroup({
            group = fontCard, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(fontCard)







        local function ShadowSettingsSummary(d)
            if not d then return "" end
            local parts = {}
            local ox = tonumber(d.fontShadowOffsetX) or 0
            local oy = tonumber(d.fontShadowOffsetY) or 0
            if ox ~= 0 or oy ~= 0 then
                parts[#parts + 1] = format("%g, %g", ox, oy)
            end
            return table.concat(parts, " \194\183 ")
        end












        local shadowCard = OpenSection(L["Shadow Settings"], "fonts_shadow", 1,
            function() return ShadowSettingsSummary(DF:GetDB("party")) end, nil, nil, BuildShadowSettingsGroup)
        BuildShadowSettingsGroup({
            group = shadowCard, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(shadowCard)


        local INFO_LIST = L["• Text Designer (Name, Health, Status & custom text)\n• Buff Stack & Duration\n• Debuff Stack & Duration\n• Pet Frame Text\n• Targeted Spell Duration\n• Defensive Icon Duration\n• All Icon Text (Res, Summon, etc.)\n• Group Labels (Raid)\n• Targeted List\n• Personal Targeted Spell\n• Aura Designer Indicators\n• Pinned Frames"]
        local INFO_NOTE = L["Font sizes are not changed. Adjust sizes in each element's page."]










        local infoGroup = GUI:CreateSettingsGroup(self.child, 280)
        infoGroup:AddWidget(GUI:CreateHeader(self.child, L["Affected Elements"]), 40)
        local infoInner = GUI:GroupInnerWidth(infoGroup)
        infoGroup:AddWidget(GUI:CreateLabel(self.child, INFO_LIST, infoInner))
        infoGroup:AddWidget(GUI:CreateNote(self.child, INFO_NOTE, {tone = "caution", prefix = "Note", width = infoInner}), 40)
        Add(infoGroup, nil, 2)
    end)
    

    local pageGroupLabels = CreateSubTab("general", "general_labels", L["Group Labels"])
    BuildPage(pageGroupLabels, function(self, db, Add, AddSpace, AddSyncPoint)
        Add(CreateCopyButton(self.child, {"groupLabel"}, L["Group Labels"], "general_labels"), 25, 2)



        local function HideGroupLabelOptions()
            return GUI.SelectedMode ~= "raid" or not db.raidUseGroups
        end
        local function DisableGroupLabelOptions(d)
            return not d.groupLabelEnabled
        end

        local function UpdateLabels()
            if DF.UpdateRaidGroupLabels then DF:UpdateRaidGroupLabels() end
        end















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end





        local function BuildLabelSettingsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Display labels above or beside each raid group."], 250), 25)


            if not tools2.hoistToggle then
                local groupLabelEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Group Labels"], db, "groupLabelEnabled", function()
                    UpdateLabels()
                    self:RefreshStates()
                end), 30)
                groupLabelEnable.keepEnabled = true
            end
        end




        local function BuildFontGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], db, "groupLabelFont", UpdateLabels), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Font Size"], 8, 24, 1, db, "groupLabelFontSize", UpdateLabels, function() DF:LightweightUpdateGroupLabels() end, true), 55)

            group:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], db, "groupLabelOutline", UpdateLabels), 55)
            group:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], db, "groupLabelOutline", UpdateLabels), 30)
            group:AddWidget(GUI:CreateColorPicker(parent, L["Label Color"], db, "groupLabelColor", true, UpdateLabels, function() DF:LightweightUpdateGroupLabelColor() end, true), 35)
            group.disableChildrenOn = DisableGroupLabelOptions
        end


        local function BuildPositionGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local positionOptions = {
                ["START"] = L["Start of Group"],
                ["CENTER"] = L["Center of Group"],
                ["END"] = L["End of Group"],
            }
            group:AddWidget(GUI:CreateDropdown(parent, L["Label Position"], positionOptions, db, "groupLabelPosition", UpdateLabels), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -100, 100, 1, db, "groupLabelOffsetX", UpdateLabels, function() DF:LightweightUpdateGroupLabels() end, true), 55)
            group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -100, 100, 1, db, "groupLabelOffsetY", UpdateLabels, function() DF:LightweightUpdateGroupLabels() end, true), 55)
            group:AddWidget(GUI:CreateLabel(parent, L["Start: Above/left of groups.\nCenter: Middle of the group.\nEnd: Below/right of groups."], 250), 50)
            group.disableChildrenOn = DisableGroupLabelOptions
        end





        local strip = Add(tools.SectionControls(self.child), 24, "both")
        strip.hideOn = HideGroupLabelOptions





        do
            local header = GUI:CreateHeader(self.child, L["Content"])
            header.hideOn = HideGroupLabelOptions
            Add(header, 40, 1)
        end
        local function GroupLabelsSummary(d)
            if not d then return "" end
            return d.groupLabelEnabled and L["On"] or L["Off"]
        end
        local band = OpenSection(L["Raid Group Labels"], "grouplabels_settings", 1, GroupLabelsSummary, nil, HideGroupLabelOptions)
        BuildLabelSettingsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        local formatOptions = {
            ["GROUP_NUM"] = L["Group 1"],
            ["SHORT"] = L["G1"],
            ["NUM_ONLY"] = L["1"],
            ["ROMAN"] = L["I, II, III..."],
        }


        local function BuildTextFormatGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateDropdown(parent, L["Label Format"], formatOptions, db, "groupLabelFormat", UpdateLabels), 55)
            group.disableChildrenOn = DisableGroupLabelOptions
        end





        do
            local header = GUI:CreateHeader(self.child, L["Text"])
            header.hideOn = HideGroupLabelOptions
            Add(header, 40, 2)
        end
        local function LabelFormatSummary(d)
            return d and formatOptions[d.groupLabelFormat] or ""
        end
        local band = OpenSection(L["Text Format"], "grouplabels_format", 2, LabelFormatSummary,
            DisableGroupLabelOptions, HideGroupLabelOptions, BuildTextFormatGroup)
        BuildTextFormatGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)






        local function FontSettingsSummary(d)
            if not d then return "" end
            local parts = {}
            local fontName = DF.GetFontNameFromPath and DF:GetFontNameFromPath(d.groupLabelFont)
            if type(fontName) == "string" and fontName ~= "" then
                parts[#parts + 1] = fontName
            end
            local size = tonumber(d.groupLabelFontSize)
            if size then parts[#parts + 1] = format("%d", math.floor(size)) end
            local flag = DF.OutlineFlag and DF:OutlineFlag(d.groupLabelOutline) or nil
            if flag == "OUTLINE" then parts[#parts + 1] = L["Outline"]
            elseif flag == "THICKOUTLINE" then parts[#parts + 1] = L["Thick Outline"]
            elseif flag == "MONOCHROME" then parts[#parts + 1] = L["Monochrome"]
            elseif flag == "MONOCHROME, OUTLINE" then parts[#parts + 1] = L["Monochrome Outline"]
            elseif flag == "MONOCHROME, THICKOUTLINE" then parts[#parts + 1] = L["Monochrome Thick Outline"]
            end
            return table.concat(parts, " \194\183 ")
        end




        local fontBand = OpenSection(L["Font Settings"], "grouplabels_font", 2, FontSettingsSummary,
            DisableGroupLabelOptions, HideGroupLabelOptions, BuildFontGroup)
        BuildFontGroup({
            group = fontBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(fontBand)




        local function PositionSummary(d)
            if not d then return "" end
            local parts = {}
            local pos = d.groupLabelPosition
            if pos == "START" then parts[#parts + 1] = L["Start"]
            elseif pos == "CENTER" then parts[#parts + 1] = L["Center"]
            elseif pos == "END" then parts[#parts + 1] = L["End"]
            end
            local ox = tonumber(d.groupLabelOffsetX) or 0
            local oy = tonumber(d.groupLabelOffsetY) or 0
            if ox ~= 0 or oy ~= 0 then
                parts[#parts + 1] = format("%d, %d", math.floor(ox), math.floor(oy))
            end
            return table.concat(parts, " \194\183 ")
        end




        do
            local header = GUI:CreateHeader(self.child, L["Layout"])
            header.hideOn = HideGroupLabelOptions
            Add(header, 40, 1)
        end
        local positionBand = OpenSection(L["Position"], "grouplabels_position", 1, PositionSummary,
            DisableGroupLabelOptions, HideGroupLabelOptions, BuildPositionGroup)
        BuildPositionGroup({
            group = positionBand, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(positionBand)


        local partyMsg = Add(GUI:CreateLabel(self.child, L["Group labels are only available for raid frames.\n\nSwitch to Raid mode using the toggle at the top\nof the settings panel to configure group labels."], 400), 80, "both")
        partyMsg.hideOn = function() return GUI.SelectedMode == "raid" end
        

        local flatMsg = Add(GUI:CreateNote(self.child, L["Group labels are not available in Flat Grid layout.\n\nEnable 'Use Group-Based Layout' in Frame settings\nto use group labels."], {tone = "caution", width = 400}), 80, "both")
        flatMsg.hideOn = function() return GUI.SelectedMode ~= "raid" or db.raidUseGroups end
    end)
    

    local pagePinnedFrames = CreateSubTab("general", "general_pinnedframes", L["Pinned Frames"])
    BuildPage(pagePinnedFrames, function(self, db, Add, AddSpace, AddSyncPoint)
        Add(CreateCopyButton(self.child, {"pinnedFrames"}, L["Pinned Frames"], "general_pinnedframes"), 25, 2)

















        local tools = GUI:CreatePopoutPageTools(self)


        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end


        local HIGHLIGHT_MAX_SETS = (DF.PinnedFrames and DF.PinnedFrames.MAX_SETS) or 4
        

        if not db.pinnedFrames then
            db.pinnedFrames = {
                disableInPvP = true,
                sets = {
                    [1] = {
                        enabled = false, name = "Pinned 1", players = {},
                        growDirection = "HORIZONTAL", unitsPerRow = 5,
                        horizontalSpacing = 2, verticalSpacing = 2, scale = 1.0,
                        position = { point = "CENTER", x = 0, y = 200 },
                        showLabel = false,
                        autoAddTanks = false, autoAddHealers = false, autoAddDPS = false,
                        keepOfflinePlayers = false,
                    },
                    [2] = {
                        enabled = false, name = "Pinned 2", players = {},
                        growDirection = "HORIZONTAL", unitsPerRow = 5,
                        horizontalSpacing = 2, verticalSpacing = 2, scale = 1.0,
                        position = { point = "CENTER", x = 0, y = -200 },
                        showLabel = false,
                        autoAddTanks = false, autoAddHealers = false, autoAddDPS = false,
                        keepOfflinePlayers = false,
                    },
                },
            }
        end
        


        if db.pinnedFrames.disableInPvP == nil then db.pinnedFrames.disableInPvP = true end


        for i = 1, #db.pinnedFrames.sets do
            local set = db.pinnedFrames.sets[i]
            if set then
                if set.autoAddTanks == nil then set.autoAddTanks = false end
                if set.autoAddHealers == nil then set.autoAddHealers = false end
                if set.autoAddDPS == nil then set.autoAddDPS = false end



                if set.keepOfflinePlayers == nil then set.keepOfflinePlayers = false end
                if set.columnAnchor == nil then set.columnAnchor = "START" end
                if set.frameAnchor == nil then set.frameAnchor = "START" end


                if set.columnAnchor == "CENTER" then set.columnAnchor = "START" end
                if set.frameAnchor == "CENTER" then set.frameAnchor = "START" end

                set.locked = nil
                if set.showLabel == nil then set.showLabel = false end
                if set.players == nil then set.players = {} end
                if set.manualPlayers == nil then set.manualPlayers = {} end
                if set.frameType == nil then set.frameType = "player" end
                if set.testCount == nil then set.testCount = 3 end
            end
        end
        



        pagePinnedFrames.persistedTab = pagePinnedFrames.persistedTab or 1


        local setCount = #db.pinnedFrames.sets
        if pagePinnedFrames.persistedTab > setCount then pagePinnedFrames.persistedTab = setCount end
        if pagePinnedFrames.persistedTab < 1 then pagePinnedFrames.persistedTab = 1 end
        local activeHighlightTab = pagePinnedFrames.persistedTab






        pagePinnedFrames.persistedSubTab = pagePinnedFrames.persistedSubTab or "setup"
        local activeSubTab = pagePinnedFrames.persistedSubTab
        local tabButtons = {}
        local controlsToRefresh = {}

        local tabContainer, addSetBtn, setMeta



        local function RebuildPinnedPage()
            if GUI.InvalidatePage then GUI:InvalidatePage(GUI.CurrentPageName) end
            if GUI.RefreshCurrentPage then GUI.RefreshCurrentPage() end
        end

        local function DoAddSet()
            if not DF.PinnedFrames then return end

            local newIndex = DF.PinnedFrames:AddSet(GUI.SelectedMode)
            if newIndex then
                pagePinnedFrames.persistedTab = newIndex
                RebuildPinnedPage()
            end
        end

        local function DoRemoveSet(idx)
            if not DF.PinnedFrames then return end


            local mode = GUI.SelectedMode
            DF:ShowPopupAlert({
                title   = L["Remove Pinned Set"],
                message = L["Remove this pinned set? Its members and settings will be lost."],
                buttons = {
                    {
                        label = L["Remove"],
                        onClick = function()
                            if DF.PinnedFrames:RemoveSet(idx, mode) then
                                if pagePinnedFrames.persistedTab > 1 then
                                    pagePinnedFrames.persistedTab = pagePinnedFrames.persistedTab - 1
                                end
                                RebuildPinnedPage()
                            end
                        end,
                    },
                    { label = L["Cancel"] },
                },
            })
        end














        local function GetCurrentSet()
            local sets = db.pinnedFrames and db.pinnedFrames.sets
            if type(sets) ~= "table" then return nil end
            local n = #sets
            if n == 0 then return nil end
            if activeHighlightTab > n then activeHighlightTab = n end
            if activeHighlightTab < 1 then activeHighlightTab = 1 end


            pagePinnedFrames.persistedTab = activeHighlightTab
            return sets[activeHighlightTab]
        end

        local function IsCurrentBossMode()
            local s = GetCurrentSet()
            return s and s.frameType == "friendlyBoss"
        end




        local function PinnedSetDisabled()
            local s = GetCurrentSet()
            return not (s and s.enabled)
        end




        local RefreshSubTabs

        local function RefreshControls()
            for _, ctrl in ipairs(controlsToRefresh) do
                if ctrl.Refresh then ctrl:Refresh() end
            end
        end
        


        local TAB_LABEL_LEFT, TAB_LABEL_RIGHT = 22, 24
        local TAB_MIN_W, TAB_MAX_W = 96, 160
        local function RefreshTabs()
            local count = #db.pinnedFrames.sets





            local TAB_GAP = 4



            local cw = tabContainer:GetWidth() or 560
            if cw < 100 then cw = 560 end
            local stripW = cw - 84
            if count < HIGHLIGHT_MAX_SETS then stripW = stripW - 70 end



            local maxPerTab = math.min(TAB_MAX_W, math.floor((stripW - (count - 1) * TAB_GAP) / math.max(count, 1)))
            if maxPerTab < TAB_MIN_W then maxPerTab = TAB_MIN_W end

            local x = 0
            for i, tab in ipairs(tabButtons) do
                local set = db.pinnedFrames.sets[i]
                if not set then

                    tab:Hide()
                else
                    tab:Show()
                    local isActive = (i == activeHighlightTab)
                    tab:SetActive(isActive)


                    local displayName = set.name
                    if displayName == L["Pinned"] .. " " .. i or displayName == "" then displayName = L["Pinned"] .. " " .. i end


                    if set.frameType ~= "friendlyBoss" then
                        displayName = displayName .. "  (" .. #(set.players or {}) .. ")"
                    end
                    tab.text:SetText(displayName)



                    local naturalW = math.ceil(tab.text:GetStringWidth()) + TAB_LABEL_LEFT + TAB_LABEL_RIGHT
                    local tabW = math.max(TAB_MIN_W, math.min(maxPerTab, naturalW))
                    tab:SetWidth(tabW)
                    tab:SetPoint("LEFT", tabContainer, "LEFT", x, 0)
                    x = x + tabW + TAB_GAP


                    if tab.statusDot then
                        if set.enabled then
                            tab.statusDot:SetVertexColor(0.30, 0.82, 0.38)
                        else
                            tab.statusDot:SetVertexColor(0.32, 0.32, 0.32)
                        end
                    end


                    if tab.removeBtn then
                        if isActive and count > 1 then tab.removeBtn:Show() else tab.removeBtn:Hide() end
                    end
                end
            end

            if addSetBtn then
                if count < HIGHLIGHT_MAX_SETS then
                    addSetBtn:ClearAllPoints()
                    addSetBtn:SetPoint("LEFT", tabContainer, "LEFT", x + 4, 0)
                    addSetBtn:Show()
                else
                    addSetBtn:Hide()
                end
            end

            if setMeta then
                local active = 0
                for _, s in ipairs(db.pinnedFrames.sets) do if s.enabled then active = active + 1 end end
                setMeta:SetText(count .. "/" .. HIGHLIGHT_MAX_SETS .. "   " .. active .. " " .. L["active"])
                if active >= 4 then setMeta:SetTextColor(0.95, 0.7, 0.2) else setMeta:SetTextColor(0.45, 0.45, 0.45) end
            end
        end
        

        local pinnedIntro = GUI:CreateInfoBanner(self.child, {
            tone = "info", dismissKey = "pinned_intro",
            text = L["Create separate frame groups to pin specific players like tanks, healers, or key raid members, or to track NPC frames. Add players using the Members tab."],
        })
        Add(pinnedIntro, pinnedIntro.layoutHeight, "both")





        local pinnedPvPNote = GUI:CreateInfoBanner(self.child, {
            tone = "caution", notice = true, dismissKey = "pinned_pvp_paused",
            text = L["Pinned frames are paused in arenas and battlegrounds. Untick Disable in PvP to use them here."],
        })
        pinnedPvPNote.hideOn = function()
            return not (DF.PinnedFrames and DF.PinnedFrames.IsPvPPaused and DF.PinnedFrames:IsPvPPaused())
        end
        Add(pinnedPvPNote, pinnedPvPNote.layoutHeight, "both")
        if DF.PinnedFrames then
            DF.PinnedFrames.onPvPPauseChanged = function()
                local page = pagePinnedFrames
                if page and page.RefreshStates and (not page.IsVisible or page:IsVisible()) then
                    page:RefreshStates()
                end
            end
        end


        tabContainer = CreateFrame("Frame", nil, self.child)
        tabContainer:SetSize(560, 32)
        Add(tabContainer, 32, "both")




        local tabBaseline = tabContainer:CreateTexture(nil, "ARTWORK")
        tabBaseline:SetTexture("Interface\\Buttons\\WHITE8x8")
        tabBaseline:SetHeight(1)
        tabBaseline:SetPoint("BOTTOMLEFT", tabContainer, "BOTTOMLEFT", 0, 1)
        tabBaseline:SetPoint("BOTTOMRIGHT", tabContainer, "BOTTOMRIGHT", 0, 1)
        local tabBaseClr = (GUI.Colors and GUI.Colors.border) or { r = 0.25, g = 0.25, b = 0.25 }
        tabBaseline:SetColorTexture(tabBaseClr.r, tabBaseClr.g, tabBaseClr.b, 0.5)




        tabContainer:SetScript("OnSizeChanged", function() RefreshTabs() end)

        for i = 1, HIGHLIGHT_MAX_SETS do
            local tab = CreateFrame("Button", nil, tabContainer, "BackdropTemplate")
            tab:SetSize(120, 30)
            tab:SetPoint("LEFT", tabContainer, "LEFT", (i - 1) * 120, 0)

            GUI:StyleButton(tab, { tab = true, text = L["Pinned"] .. " " .. i, font = "DFFontHighlight" })
            tab.text = tab.Text



            tab.text:ClearAllPoints()
            tab.text:SetPoint("LEFT", tab, "LEFT", TAB_LABEL_LEFT, 0)
            tab.text:SetPoint("RIGHT", tab, "RIGHT", -TAB_LABEL_RIGHT, 0)
            tab.text:SetJustifyH("CENTER")
            tab.text:SetWordWrap(false)



            tab.statusDot = tab:CreateTexture(nil, "OVERLAY")
            tab.statusDot:SetTexture("Interface\\Buttons\\WHITE8x8")
            tab.statusDot:SetSize(7, 7)
            tab.statusDot:SetPoint("LEFT", tab, "LEFT", 8, 0)


            tab.removeBtn = GUI:CreateCloseButton(tab, { size = 16, onClick = function() DoRemoveSet(i) end })
            tab.removeBtn:SetPoint("RIGHT", tab, "RIGHT", -4, 0)
            tab.removeBtn:Hide()
            tab:SetScript("OnClick", function()
                local oldSet = GetCurrentSet()
                local oldType = oldSet and oldSet.frameType






                local oldDir = oldSet and oldSet.growDirection
                activeHighlightTab = i
                pagePinnedFrames.persistedTab = i
                local newSet = GetCurrentSet()
                local newType = newSet and newSet.frameType
                local newDir = newSet and newSet.growDirection
                RefreshTabs()
                if (oldType ~= newType or oldDir ~= newDir) and GUI.RefreshCurrentPage then


                    if GUI.InvalidatePage then GUI:InvalidatePage(GUI.CurrentPageName) end
                    GUI.RefreshCurrentPage()
                else
                    RefreshControls()


                    if RefreshSubTabs then RefreshSubTabs() end
                    self:RefreshStates()
                    if GUI.RefreshAllOverrideIndicators then GUI.RefreshAllOverrideIndicators() end
                end
            end)
            tabButtons[i] = tab
        end



        addSetBtn = CreateFrame("Button", nil, tabContainer, "BackdropTemplate")
        addSetBtn:SetSize(64, 28)


        GUI:StyleButton(addSetBtn, { ghost = true, icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 14 }, text = L["Add"], font = "DFFontHighlight" })
        addSetBtn:SetScript("OnClick", DoAddSet)



        setMeta = tabContainer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        setMeta:SetPoint("RIGHT", tabContainer, "RIGHT", -2, 0)
        setMeta:SetTextColor(0.45, 0.45, 0.45)

        RefreshTabs()







        if activeSubTab == "members" and IsCurrentBossMode() then activeSubTab = "setup" end
        local subTabDefs = { { key = "setup", label = L["Setup"] }, { key = "appearance", label = L["Appearance"] } }
        if not IsCurrentBossMode() then
            table.insert(subTabDefs, { key = "members", label = L["Members"] })
        end
        local subTabButtons = {}
        local subTabContainer = CreateFrame("Frame", nil, self.child)
        subTabContainer:SetSize(460, 24)
        RefreshSubTabs = function()


            local disabled = PinnedSetDisabled()
            if disabled then activeSubTab = "setup" end
            local x = 0
            for _, b in ipairs(subTabButtons) do
                b:Show()
                b:ClearAllPoints()
                b:SetPoint("LEFT", subTabContainer, "LEFT", x, 0)
                x = x + b:GetWidth() + 6
                b:SetActive(b.key == activeSubTab)





                local greyTab = disabled and b.key ~= "setup"
                b:EnableMouse(not greyTab)
                b:SetAlpha(greyTab and 0.4 or 1)
            end
        end
        local subX = 0
        for i, def in ipairs(subTabDefs) do
            local b = CreateFrame("Button", nil, subTabContainer, "BackdropTemplate")
            b.key = def.key
            b:SetHeight(22)

            GUI:StyleButton(b, { text = def.label })


            b:SetWidth(math.ceil(b.Text:GetStringWidth()) + 24)
            b:SetPoint("LEFT", subTabContainer, "LEFT", subX, 0)
            subX = subX + b:GetWidth() + 6
            b:SetScript("OnClick", function(self)
                if self.dfDisabled then return end
                activeSubTab = def.key
                pagePinnedFrames.persistedSubTab = def.key
                RefreshSubTabs()
                pagePinnedFrames:RefreshStates()
            end)
            subTabButtons[i] = b
        end
        RefreshSubTabs()
        AddSpace(6, "both")
        Add(subTabContainer, 26, "both")

        AddSpace(GUI.Space.section, "both")



        Add(tools.SectionControls(self.child), 24, "both")


        local function GetPinnedKey(dbKey)
            return "pinned." .. activeHighlightTab .. "." .. dbKey
        end
        

        local function AddPinnedOverrideIndicators(container, lbl, dbKey, onReset)
            local AutoProfilesUI = DF.AutoProfilesUI
            if not AutoProfilesUI then return end
            

            local resetBtn = GUI:CreateOverrideResetButton(container, {
                tooltip = L["Reset to Global"],
                tooltipDesc = L["Reset this setting to its global value."],
                onClick = function() if onReset then onReset() end end,
            })
            resetBtn:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, 0)
            container.overrideResetBtn = resetBtn

            local starFrame = GUI:CreateOverrideMarker(container)
            starFrame:SetPoint("RIGHT", resetBtn, "LEFT", -2, 0)
            container.overrideStar = starFrame
            

            local globalText = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            globalText:SetPoint("LEFT", lbl, "RIGHT", 4, 0)
            globalText:SetTextColor(0.4, 0.4, 0.4)
            globalText:Hide()
            container.overrideGlobalText = globalText
            

            local checkIcon = container:CreateTexture(nil, "OVERLAY")
            checkIcon:SetSize(8, 8)
            checkIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\check.png")
            checkIcon:SetVertexColor(0.3, 0.7, 0.3)
            checkIcon:Hide()
            container.overrideCheckIcon = checkIcon
            
            container.UpdateOverrideIndicators = function(self)



                if not (DF.AutoProfilesUI and DF.AutoProfilesUI.IsPinnedSettingOverridable
                        and DF.AutoProfilesUI:IsPinnedSettingOverridable(dbKey)) then
                    self.overrideStar:Hide(); self.overrideResetBtn:Hide()
                    self.overrideGlobalText:Hide(); self.overrideCheckIcon:Hide()
                    return
                end

                if GUI.IsOverrideDebugMode and GUI.IsOverrideDebugMode() then
                    self.overrideStar:Show()
                    self.overrideResetBtn:Show()
                    self.overrideGlobalText:SetText("(debug)")
                    self.overrideGlobalText:SetTextColor(1, 0.8, 0.2)
                    self.overrideGlobalText:Show()
                    self.overrideCheckIcon:Hide()
                    return
                end
                

                if not GUI or GUI.SelectedMode ~= "raid" then
                    self.overrideStar:Hide(); self.overrideResetBtn:Hide()
                    self.overrideGlobalText:Hide(); self.overrideCheckIcon:Hide()
                    return
                end
                
                local isEditing = AutoProfilesUI and AutoProfilesUI:IsEditing()
                local pinnedKey = GetPinnedKey(dbKey)
                local isRuntimeOverridden = AutoProfilesUI and AutoProfilesUI:IsOverriddenByRuntime(pinnedKey)


                if not isEditing and not isRuntimeOverridden then
                    self.overrideStar:Hide(); self.overrideResetBtn:Hide()
                    self.overrideGlobalText:Hide(); self.overrideCheckIcon:Hide()
                    return
                end


                if isRuntimeOverridden and not isEditing then
                    self.overrideStar.tooltipText = L["Set by the active auto layout"]
                    self.overrideStar.tooltipSubText = L["To change this, edit the layout in Auto Layouts."]
                    GUI:ShowLayoutOverrideMarker(self.overrideStar, true)
                    self.overrideResetBtn:Hide()
                    self.overrideCheckIcon:Hide()

                    local globalValue = AutoProfilesUI:GetRuntimeGlobalValue(pinnedKey)
                    local globalDisplay
                    if type(globalValue) == "boolean" then
                        globalDisplay = globalValue and L["Yes"] or L["No"]
                    elseif type(globalValue) == "number" then
                        if globalValue == math.floor(globalValue) then
                            globalDisplay = tostring(globalValue)
                        else
                            globalDisplay = string.format("%.2f", globalValue)
                        end
                    elseif type(globalValue) == "table" then
                        globalDisplay = "..."
                    else
                        globalDisplay = tostring(globalValue or "None")
                    end

                    self.overrideGlobalText:SetText(L["Global: "] .. globalDisplay)
                    self.overrideGlobalText:SetTextColor(0.5, 0.5, 0.5)
                    self.overrideGlobalText:Show()
                    return
                end


                local isOverridden = AutoProfilesUI:IsSettingOverridden(pinnedKey)
                local globalValue = AutoProfilesUI:GetGlobalValue(pinnedKey)

                if isOverridden then
                    self.overrideStar.tooltipText = L["Set by this auto layout"]
                    self.overrideStar.tooltipSubText = L["Use the reset button to go back to your global value."]
                    GUI:ShowLayoutOverrideMarker(self.overrideStar, true)
                    self.overrideResetBtn:Show()
                else
                    self.overrideStar:Hide()
                    self.overrideResetBtn:Hide()
                end


                local globalDisplay
                if type(globalValue) == "boolean" then
                    globalDisplay = globalValue and L["Yes"] or L["No"]
                elseif type(globalValue) == "number" then
                    if globalValue == math.floor(globalValue) then
                        globalDisplay = tostring(globalValue)
                    else
                        globalDisplay = string.format("%.2f", globalValue)
                    end
                elseif type(globalValue) == "table" then
                    globalDisplay = "..."
                else
                    globalDisplay = tostring(globalValue or "None")
                end


                if isOverridden then
                    self.overrideGlobalText:SetText(L["Global: "] .. globalDisplay)
                    self.overrideGlobalText:SetTextColor(0.4, 0.4, 0.4)
                    self.overrideGlobalText:Show()
                    self.overrideCheckIcon:Hide()
                else
                    self.overrideGlobalText:SetText(L["Global: "] .. globalDisplay)
                    self.overrideGlobalText:SetTextColor(0.3, 0.7, 0.3)
                    self.overrideGlobalText:Show()
                    self.overrideCheckIcon:SetPoint("RIGHT", self.overrideGlobalText, "LEFT", -2, 0)
                    self.overrideCheckIcon:Show()
                end
            end
            

            if GUI.RegisterOverrideWidget then
                GUI.RegisterOverrideWidget(container)
            end
        end
        

        local function CreateRefreshableCheckbox(parent, label, dbKey, callback, tooltip)
            local container = CreateFrame("Frame", nil, parent)
            container:SetSize(250, 24)
            local cb = CreateFrame("CheckButton", nil, container, "BackdropTemplate")
            cb:SetPoint("LEFT", 0, 0)
            GUI:StyleCheckButton(cb, { themeRoot = parent })
            local txt = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            txt:SetPoint("LEFT", cb, "RIGHT", 12, 0)
            txt:SetText(label)
            txt:SetTextColor(0.8, 0.8, 0.8)
            if tooltip then
                cb:SetScript("OnEnter", function(s)
                    GUI:ShowTooltip(s, {
                        title = label,
                        lines = { tooltip },
                    })
                end)
                cb:SetScript("OnLeave", function() GUI:HideTooltip() end)
            end
            cb:SetScript("OnClick", function(s)
                local val = s:GetChecked()

                if GUI.SelectedMode == "raid" and DF.AutoProfilesUI
                   and DF.AutoProfilesUI:HandleRuntimeWrite(GetPinnedKey(dbKey), val) then
                    if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
                    return
                end
                GetCurrentSet()[dbKey] = val
                if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then
                    DF.AutoProfilesUI:SetProfileSetting(GetPinnedKey(dbKey), val)
                end
                if callback then callback(GetCurrentSet()) end
                DF:UpdateAll()
                if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
            end)
            container.Refresh = function()
                cb:SetChecked(GetCurrentSet()[dbKey])
                if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
            end
            

            AddPinnedOverrideIndicators(container, txt, dbKey, function()
                local AutoProfilesUI = DF.AutoProfilesUI
                if AutoProfilesUI then
                    AutoProfilesUI:ResetProfileSetting(GetPinnedKey(dbKey))
                    cb:SetChecked(GetCurrentSet()[dbKey])
                    if callback then callback(GetCurrentSet()) end
                    DF:UpdateAll()
                    if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
                end
            end)
            


            container.SetEnabled = function(_, enabled)
                if enabled then cb:Enable() else cb:Disable() end
                txt:SetTextColor(0.8, 0.8, 0.8)
                txt:SetAlpha(enabled and 1 or 0.4)
                cb:SetAlpha(enabled and 1 or 0.4)
            end

            container.Refresh()
            table.insert(controlsToRefresh, container)
            return container
        end









        local function CreateRefreshableSlider(parent, label, minVal, maxVal, step, dbKey, callback)
            local container
            local function customGet()
                return GetCurrentSet()[dbKey] or minVal
            end
            local function customSet(value)


                if GUI.SelectedMode == "raid" and DF.AutoProfilesUI
                   and DF.AutoProfilesUI:HandleRuntimeWrite(GetPinnedKey(dbKey), value) then
                    if container and container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
                    return
                end
                GetCurrentSet()[dbKey] = value
                if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then
                    DF.AutoProfilesUI:SetProfileSetting(GetPinnedKey(dbKey), value)
                end
                if container and container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
            end
            container = GUI:CreateSlider(parent, label, minVal, maxVal, step, nil, nil, callback, nil, nil, customGet, customSet)





            container.Refresh = function()
                container.slider:SetValue(GetCurrentSet()[dbKey] or minVal)
                if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
            end
            container.SetValue = function(_, val)
                container.slider:SetValue(val)
            end


            AddPinnedOverrideIndicators(container, container.label, dbKey, function()
                local AutoProfilesUI = DF.AutoProfilesUI
                if AutoProfilesUI then
                    AutoProfilesUI:ResetProfileSetting(GetPinnedKey(dbKey))
                    container.slider:SetValue(GetCurrentSet()[dbKey] or minVal)
                    if callback then callback() end
                    DF:UpdateAll()
                    if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
                end
            end)

            container.Refresh()
            table.insert(controlsToRefresh, container)
            return container
        end









        local function CreateMatchOverrideSlider(parent, label, minVal, maxVal, step, overrideKey, baselineKey, callback)





            local container

            local function MatchValue()
                local set = GetCurrentSet()
                local mode = (set and set.matchMode) or GUI.SelectedMode
                local mdb = DF:GetDB(mode)



                if type(baselineKey) == "function" then
                    return baselineKey(mdb, set) or minVal
                end
                return (mdb and mdb[baselineKey]) or minVal
            end




            local function MatchesBaseline(v)
                local m = MatchValue()
                return v ~= nil and m ~= nil and math.abs(v - m) < (step * 0.5)
            end
            local function IsOverridden()
                local set = GetCurrentSet()
                return set ~= nil and set[overrideKey] ~= nil and not MatchesBaseline(set[overrideKey])
            end
            local function EffectiveValue()
                local set = GetCurrentSet()
                return (set and set[overrideKey]) or MatchValue()
            end


            local function SetOverride(v)
                if MatchesBaseline(v) then GetCurrentSet()[overrideKey] = nil
                else GetCurrentSet()[overrideKey] = v end
            end
            local function FmtVal(v) return step < 1 and string.format("%.1f", v) or string.format("%d", v) end



            local UpdateIndicators





            local function customGet() return EffectiveValue() end
            local function customSet(v)
                SetOverride(v)
                if UpdateIndicators then UpdateIndicators() end
            end
            container = GUI:CreateSlider(parent, label, minVal, maxVal, step, nil, nil, callback, nil, nil, customGet, customSet)






            local resetBtn = GUI:CreateOverrideResetButton(container, { tooltip = L["Reset to inherited value"] })
            resetBtn:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, 0)

            local starFrame = GUI:CreateOverrideMarker(container)
            starFrame:SetPoint("RIGHT", resetBtn, "LEFT", -2, 0)
            starFrame:SetScript("OnEnter", function(s)
                GUI:ShowTooltip(s, {
                    title = L["Set for this pinned set"],
                    lines = { string.format(L["Inherited value: %s"], FmtVal(MatchValue())) },
                })
            end)
            starFrame:SetScript("OnLeave", function() GUI:HideTooltip() end)

            UpdateIndicators = function()
                if IsOverridden() then starFrame:Show(); resetBtn:Show() else starFrame:Hide(); resetBtn:Hide() end
            end

            container.UpdateOverrideIndicators = UpdateIndicators




            resetBtn:SetScript("OnClick", function()
                GetCurrentSet()[overrideKey] = nil
                container.slider:SetValue(EffectiveValue())
                if callback then callback() end
                UpdateIndicators()
            end)

            container.Refresh = function()
                container.slider:SetValue(EffectiveValue())
                UpdateIndicators()
            end
            container.Refresh()
            table.insert(controlsToRefresh, container)
            return container
        end










        local function CreateRefreshableDropdown(parent, label, options, dbKey, callback)
            local container
            local function customGet()
                return GetCurrentSet()[dbKey]
            end
            local function customSet(value)


                if GUI.SelectedMode == "raid" and DF.AutoProfilesUI
                   and DF.AutoProfilesUI:HandleRuntimeWrite(GetPinnedKey(dbKey), value) then
                    if container and container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
                    return
                end
                GetCurrentSet()[dbKey] = value
                if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then
                    DF.AutoProfilesUI:SetProfileSetting(GetPinnedKey(dbKey), value)
                end
                if container and container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
            end
            container = GUI:CreateDropdown(parent, label, options, nil, nil, callback, customGet, customSet)




            container.Refresh = function()
                container:UpdateText()
                if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
            end


            AddPinnedOverrideIndicators(container, container.label, dbKey, function()
                local AutoProfilesUI = DF.AutoProfilesUI
                if AutoProfilesUI then
                    AutoProfilesUI:ResetProfileSetting(GetPinnedKey(dbKey))
                    container:UpdateText()
                    if callback then callback() end
                    if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators() end
                end
            end)

            container.Refresh()
            table.insert(controlsToRefresh, container)
            return container
        end








        local function CreatePinnedPresetDropdown(parent, label, kind, dbKey, callback)
            local container



            local INHERIT = "__inherit__"

            local function InheritLabel()
                local modeName = (DF.GetModeDesignerPresetName and DF:GetModeDesignerPresetName(kind, GUI.SelectedMode))
                    or DF.DEFAULT_PRESET
                return L["Inherit"] .. " (" .. tostring(modeName) .. ")"
            end





            local function BuildOptions()
                local opts = { [INHERIT] = InheritLabel() }
                local order = { INHERIT }
                for _, name in ipairs(DF:ListDesignerPresets(kind)) do
                    opts[name] = name
                    order[#order + 1] = name
                end
                opts._order = order
                return opts
            end





            local function customGet()
                local set = GetCurrentSet()
                local cur = set and set[dbKey]
                return cur or INHERIT
            end
            local function customSet(value)
                local set = GetCurrentSet()
                if set then set[dbKey] = (value ~= INHERIT) and value or nil end
            end

            container = GUI:CreateDropdown(parent, label, BuildOptions(), nil, nil, callback,
                customGet, customSet, { optionsFunc = BuildOptions })




            container.Refresh = function()
                container:UpdateText()
            end

            container.Refresh()
            table.insert(controlsToRefresh, container)
            return container
        end


        local function UpdateHighlightLayout()
            if DF.PinnedFrames then
                DF.PinnedFrames:ApplyLayoutSettings(activeHighlightTab)
                DF.PinnedFrames:ResizeContainer(activeHighlightTab)

                DF.PinnedFrames:UpdatePreviewSet(activeHighlightTab)
            end
        end
        

        local rosterWidget
        local unitSelHeader
        

        local function SyncPlayersOverride()
            if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then
                local players = GetCurrentSet().players
                local copy = {}
                for i, v in ipairs(players) do copy[i] = v end
                DF.AutoProfilesUI:SetProfileSetting(GetPinnedKey("players"), copy)
                if unitSelHeader and unitSelHeader.UpdateOverrideIndicators then
                    unitSelHeader:UpdateOverrideIndicators()
                end
            end
        end
        



        local settingsGroup


        settingsGroup = OpenSection(L["Settings"], "pinned_settings", 1, function()
            local set = GetCurrentSet()
            if not set then return "" end
            return set.enabled and L["On"] or L["Off"]
        end, nil,
            function() return activeSubTab ~= "setup" end)




        local pinnedLayoutNote = GUI:CreateInfoBanner(self.child, {
            tone = "info", dismissKey = "pinned_layoutnote",
            text = L["Auto layouts can only change whether pinned frames are shown (Enable). All other pinned frame settings are shared across layouts."],
        })
        pinnedLayoutNote.hideOn = function()
            return not (GUI.SelectedMode == "raid" and DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing())
        end
        settingsGroup:AddWidget(pinnedLayoutNote, pinnedLayoutNote.layoutHeight or 44)






        local function IsEditingActiveMode()
            local actualMode = IsInRaid() and "raid" or "party"
            return GUI.SelectedMode == actualMode
        end



        local function RefreshTestModeIfActive()
            if DF.PinnedFrames.IsTestModeActive and DF.PinnedFrames:IsTestModeActive() then
                DF.PinnedFrames:ExitTestMode()
                DF.PinnedFrames:EnterTestMode()
            end
        end

        local pinnedEnableCheck = settingsGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Enable"], "enabled", function()

            RefreshSubTabs()
            self:RefreshStates()
            if not DF.PinnedFrames then return end
            if IsEditingActiveMode() then
                DF.PinnedFrames:SetEnabled(activeHighlightTab, GetCurrentSet().enabled)
            end
            DF.PinnedFrames:UpdatePreviewSet(activeHighlightTab)
            RefreshTestModeIfActive()
            RefreshTabs()
        end), 28)


        pinnedEnableCheck.keepEnabled = true



        settingsGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Show Label"], "showLabel", function()
            if not DF.PinnedFrames then return end
            if IsEditingActiveMode() then
                DF.PinnedFrames:SetShowLabel(activeHighlightTab, GetCurrentSet().showLabel)
            end
            DF.PinnedFrames:UpdatePreviewSet(activeHighlightTab)
            RefreshTestModeIfActive()
        end), 28)




        local soloCheck = settingsGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Show in Solo Mode"], "showInSoloMode", function()
            if not DF.PinnedFrames then return end








            if IsEditingActiveMode() then
                DF.PinnedFrames:SetEnabled(activeHighlightTab, GetCurrentSet().enabled)
            end
            RefreshTestModeIfActive()
        end), 28)
        soloCheck.hideOn = function() return GUI.SelectedMode == "raid" end



        local function RefreshPinnedDisplay()
            UpdateHighlightLayout()
            if DF.UpdateAll then DF:UpdateAll() end
            if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end
            RefreshTestModeIfActive()
        end
        settingsGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Hide Auras"], "hideAuras", RefreshPinnedDisplay), 28)
        settingsGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Hide Status Icons"], "hideIcons", RefreshPinnedDisplay), 28)





        local hideMainCheck = settingsGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Hide from Main Frames"], "hideFromMainFrames", function()
            RefreshPinnedDisplay()


            C_Timer.After(0, function()
                if DF.RefreshMainFrameSorting then DF:RefreshMainFrameSorting() end
            end)
        end, L["Removes this set's pinned members from your main party/raid frames so they appear only in the pinned set. Applies out of combat. Your frame sorting setting is preserved. Players who join during combat appear on the main frames when combat ends."]), 28)
        hideMainCheck.hideOn = function() return IsCurrentBossMode() end














        local function GetDisableInPvP()
            local v = db.pinnedFrames.disableInPvP
            if v == nil then return true end
            return v
        end
        local function SetDisableInPvP(val)
            for _, m in ipairs({ "party", "raid" }) do
                local mdb = DF.db and DF.db[m]
                if mdb and mdb.pinnedFrames then
                    mdb.pinnedFrames.disableInPvP = val
                end
            end
        end
        local disablePvPContainer = CreateFrame("Frame", nil, self.child)
        disablePvPContainer:SetSize(250, 24)
        local dpvpCB = CreateFrame("CheckButton", nil, disablePvPContainer, "BackdropTemplate")
        dpvpCB:SetPoint("LEFT", 0, 0)
        GUI:StyleCheckButton(dpvpCB, { themeRoot = self.child })
        local dpvpTxt = disablePvPContainer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        dpvpTxt:SetPoint("LEFT", dpvpCB, "RIGHT", 8, 0)
        dpvpTxt:SetTextColor(0.8, 0.8, 0.8)
        dpvpCB:SetScript("OnClick", function(s)
            SetDisableInPvP(s:GetChecked() and true or false)



            if DF.PinnedFrames and DF.PinnedFrames.RequestProcessAllSets then
                DF.PinnedFrames:RequestProcessAllSets()
            end

            self:RefreshStates()
        end)
        dpvpCB:SetScript("OnEnter", function(s)
            GUI:ShowTooltip(s, {
                title = L["Disable in PvP"],
                lines = {
                    L["Pinned frames are a party/raid feature. Leave on to keep them hidden in arena and battlegrounds, where the constant unit churn can hurt performance. Applies to both party and raid pinned sets."],
                },
            })
        end)
        dpvpCB:SetScript("OnLeave", function() GUI:HideTooltip() end)
        disablePvPContainer.Refresh = function()
            dpvpTxt:SetText(L["Disable in PvP"])
            dpvpCB:SetChecked(GetDisableInPvP())
        end


        disablePvPContainer.SetEnabled = function(_, enabled)
            dpvpCB:SetEnabled(enabled)
            dpvpTxt:SetTextColor(0.8, 0.8, 0.8)
            dpvpTxt:SetAlpha(enabled and 1 or 0.4)
            dpvpCB:SetAlpha(enabled and 1 or 0.4)
        end


        disablePvPContainer.hideOn = function()
            return DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing()
        end
        disablePvPContainer.Refresh()
        table.insert(controlsToRefresh, disablePvPContainer)
        settingsGroup:AddWidget(disablePvPContainer, 28)


        local resetPosBtn = CreateFrame("Button", nil, self.child, "BackdropTemplate")
        GUI:StyleButton(resetPosBtn, { width = 130, height = 22, text = L["Reset Position"] })


        resetPosBtn.SetEnabled = function(self, enabled) self:SetDisabled(not enabled) end
        resetPosBtn:SetScript("OnClick", function(self)
            if self.dfDisabled then return end
            local set = GetCurrentSet()
            if not set or not DF.PinnedFrames then return end


            set.position = { point = "CENTER", x = 0, y = 0 }


            local actualMode = IsInRaid() and "raid" or "party"
            if GUI.SelectedMode == actualMode then
                local container = DF.PinnedFrames.containers[activeHighlightTab]
                if container then
                    container:ClearAllPoints()
                    container:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
                    DF.PinnedFrames:ApplyLayoutSettings(activeHighlightTab)
                end
            end


            DF.PinnedFrames:UpdatePreviewSet(activeHighlightTab)
        end)
        settingsGroup:AddWidget(resetPosBtn, 28)


        local nameInputContainer = CreateFrame("Frame", nil, self.child)
        nameInputContainer:SetSize(250, 44)
        local nameLabel = nameInputContainer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        nameLabel:SetPoint("TOPLEFT", 0, 0)
        nameLabel:SetText(L["Label Name"])
        nameLabel:SetTextColor(0.8, 0.8, 0.8)
        local nameInput = CreateFrame("EditBox", nil, nameInputContainer, "BackdropTemplate")
        nameInput:SetPoint("TOPLEFT", 0, -15)
        nameInput:SetSize(220, 24)
        GUI:StyleEditBox(nameInput)
        nameInput:SetAutoFocus(false)
        nameInput:SetMaxLetters(30)
        nameInput:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
        nameInput:SetScript("OnEnterPressed", function(s) s:ClearFocus() end)
        nameInput:SetScript("OnEditFocusLost", function(s)
            GetCurrentSet().name = s:GetText()
            RefreshTabs()
            if DF.PinnedFrames then
                DF.PinnedFrames:UpdateLabel(activeHighlightTab)

                DF.PinnedFrames:UpdatePreviewSet(activeHighlightTab)
            end
        end)
        nameInputContainer.Refresh = function()
            local s = GetCurrentSet()
            nameInput:SetText((s and s.name) or "")
        end

        nameInputContainer.SetEnabled = function(_, enabled)
            nameInput:EnableMouse(enabled)
            nameInput:EnableKeyboard(enabled)
            if not enabled then nameInput:ClearFocus() end
            nameInput:SetAlpha(enabled and 1 or 0.4)
            nameLabel:SetAlpha(enabled and 1 or 0.4)
        end
        table.insert(controlsToRefresh, nameInputContainer)
        settingsGroup:AddWidget(nameInputContainer, 48)

        CloseSection(settingsGroup)
        settingsGroup.hideOn = function() return activeSubTab ~= "setup" end





        settingsGroup.disableChildrenOn = function() return PinnedSetDisabled() end


        local frameTypeGroup





        frameTypeGroup = OpenSection(L["Frame Type"], "pinned_frametype", 2, function()
            local set = GetCurrentSet()
            if not set then return "" end
            return set.frameType == "friendlyBoss" and L["Friendly Boss NPCs"] or L["Player Frames"]
        end,
            function() return PinnedSetDisabled() end,
            function() return activeSubTab ~= "setup" end)

        local frameTypeOptions = {
            player = L["Player Frames"],
            friendlyBoss = L["Friendly Boss NPCs"],
        }

        local function OnFrameTypeChanged()
            if not DF.PinnedFrames then return end





            DF.PinnedFrames:Reinitialize()
            if GUI.RefreshCurrentPage then GUI.RefreshCurrentPage() end
        end

        frameTypeGroup:AddWidget(
            GUI:WithTooltip(CreateRefreshableDropdown(self.child, L["Frame Type"], frameTypeOptions, "frameType", OnFrameTypeChanged),
                L["Player Frames shows the group members you choose. Friendly Boss NPCs shows friendly encounter NPCs instead, such as an ally you must keep alive during a boss fight."]),
            55
        )





        local function OnTestCountChanged()
            if not DF.PinnedFrames then return end
            if DF.PinnedFrames.IsTestModeActive and DF.PinnedFrames:IsTestModeActive() then
                DF.PinnedFrames:ExitTestMode()
                DF.PinnedFrames:EnterTestMode()
            end
        end
        local testMax = IsCurrentBossMode() and 8 or (GUI.SelectedMode == "raid" and 10 or 5)
        frameTypeGroup:AddWidget(
            CreateRefreshableSlider(self.child, L["Test Count"], 1, testMax, 1, "testCount", OnTestCountChanged),
            55
        )

        CloseSection(frameTypeGroup)
        frameTypeGroup.hideOn = function() return activeSubTab ~= "setup" end
        frameTypeGroup.disableChildrenOn = function() return PinnedSetDisabled() end


        local layoutGroup



        layoutGroup = OpenSection(L["Frame Style"], "pinned_framestyle", 1, function()
            local set = GetCurrentSet()
            if not set then return "" end
            local m = set.matchMode or ((db == DF.db.raid) and "raid" or "party")
            return format(L["Sized as %s"], m == "raid" and L["Raid"] or L["Party"])
        end, nil,
            function() return activeSubTab ~= "appearance" end)




        local matchInfoBanner = GUI:CreateInfoBanner(self.child, {
            tone = "info", dismissKey = "pinned_matchsize",
            text = L["Width, height, scale, spacing and border follow your Party or Raid frames — choose which below. Change any of them to override it for these frames; use the reset button beside an overridden setting to revert it. Auras are not affected: they come from the Aura Designer Template below, or from the group you are in when it is left on Inherit."],
        })
        layoutGroup:AddWidget(matchInfoBanner, matchInfoBanner.layoutHeight or 44)








        do
            local pf = DF:GetDB(GUI.SelectedMode)
            pf = pf and pf.pinnedFrames
            if pf and pf.sets then
                for _, s in pairs(pf.sets) do
                    if s.matchMode ~= "party" and s.matchMode ~= "raid" then
                        s.matchMode = GUI.SelectedMode
                    end
                end
            end
        end



        local pinnedWidthSlider, pinnedHeightSlider, pinnedScaleSlider
        local pinnedHSpacingSlider, pinnedVSpacingSlider
        local function RefreshMatchOverrides()
            if pinnedWidthSlider then pinnedWidthSlider.Refresh() end
            if pinnedHeightSlider then pinnedHeightSlider.Refresh() end
            if pinnedScaleSlider then pinnedScaleSlider.Refresh() end
            if pinnedHSpacingSlider then pinnedHSpacingSlider.Refresh() end
            if pinnedVSpacingSlider then pinnedVSpacingSlider.Refresh() end
        end

        local matchOptions = { party = L["Party"], raid = L["Raid"] }
        layoutGroup:AddWidget(GUI:WithTooltip(CreateRefreshableDropdown(self.child, L["Size & Spacing From"], matchOptions, "matchMode", function()
            UpdateHighlightLayout()
            RefreshMatchOverrides()
        end), L["Which of your frame setups, party or raid, these frames copy their width, height, scale, spacing and border from. Change any of them below to override it for these frames only."]), 55)




        pinnedWidthSlider = CreateMatchOverrideSlider(self.child, L["Width"], 20, 300, 1, "customWidth", "frameWidth", UpdateHighlightLayout)
        layoutGroup:AddWidget(pinnedWidthSlider, 55)
        pinnedHeightSlider = CreateMatchOverrideSlider(self.child, L["Height"], 10, 200, 1, "customHeight", "frameHeight", UpdateHighlightLayout)
        layoutGroup:AddWidget(pinnedHeightSlider, 55)


        pinnedScaleSlider = CreateMatchOverrideSlider(self.child, L["Scale"], 0.5, 2.0, 0.1, "scale", "frameScale", UpdateHighlightLayout)
        layoutGroup:AddWidget(pinnedScaleSlider, 55)






        layoutGroup:AddWidget(GUI:WithTooltip(CreatePinnedPresetDropdown(self.child, L["Aura Designer Template"], "aura", "auraDesignerPreset", RefreshPinnedDisplay),
            L["Which Aura Designer template sets the auras on these frames. Inherit uses the one your party or raid frames use, named in brackets."]), 55)
        if DF.TextDesigner then
            layoutGroup:AddWidget(GUI:WithTooltip(CreatePinnedPresetDropdown(self.child, L["Text Designer Template"], "text", "textDesignerPreset", RefreshPinnedDisplay),
                L["Which Text Designer template sets the text on these frames. Inherit uses the one your party or raid frames use, named in brackets."]), 55)
        end





        local borderSetProxy = setmetatable({}, {
            __index = function(_, k) local s = GetCurrentSet(); return s and s[k] end,
            __newindex = function(_, k, v) local s = GetCurrentSet(); if s then s[k] = v end end,
        })


        local borderResetIcon
        local function refreshBorderReset()
            if borderResetIcon then
                borderResetIcon:SetShown(DF.PinnedFrames and DF.PinnedFrames:IsBorderOverrideChanged(GetCurrentSet()) or false)
            end
        end

        local borderCheck = CreateRefreshableCheckbox(self.child, L["Override Border"], "borderOverride", function()
            if GetCurrentSet().borderOverride and DF.PinnedFrames then
                DF.PinnedFrames:SeedSetBorderOverride(GetCurrentSet())
            end
            UpdateHighlightLayout()




            refreshBorderReset()
            GUI.RelayoutCurrentPage()
        end)




        do
            local rb = GUI:CreateOverrideResetButton(borderCheck, {
                tooltip = L["Reset Border to Inherited"],
                onClick = function()
                    if DF.PinnedFrames then DF.PinnedFrames:SeedSetBorderOverride(GetCurrentSet(), true) end
                    UpdateHighlightLayout()
                    if GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                end,
            })
            rb:SetPoint("TOPRIGHT", borderCheck, "TOPRIGHT", 0, -2)
            borderResetIcon = rb
            local origRefresh = borderCheck.Refresh
            borderCheck.Refresh = function(...) if origRefresh then origRefresh(...) end refreshBorderReset() end
            refreshBorderReset()
        end
        layoutGroup:AddWidget(borderCheck, 28)
        GUI:CreateBorderControls(layoutGroup, borderSetProxy, "frame", {
            parent  = self.child,
            include = {
                inset = true, offset = true, blendMode = true,
                gradient = true, shadow = true,
                classColor = true, roleColor = true,
                alpha = true,
            },
            fullUpdate  = function() UpdateHighlightLayout(); refreshBorderReset() end,
            lightUpdate = function() UpdateHighlightLayout(); refreshBorderReset() end,
            lightColors = function() UpdateHighlightLayout(); refreshBorderReset() end,

            refreshStates = function() GUI.RelayoutCurrentPage() end,
            hideWhen   = function() return not (GetCurrentSet() and GetCurrentSet().borderOverride) end,
            sizeMin = 1, sizeMax = 16, sizeStep = 1,
        })

        CloseSection(layoutGroup)
        layoutGroup.hideOn = function() return activeSubTab ~= "appearance" end






        local arrangeGroup


        arrangeGroup = OpenSection(L["Layout"], "pinned_layout", 2, function()
            local set = GetCurrentSet()
            if not set then return "" end
            local dir = set.growDirection == "VERTICAL" and L["Vertical"] or L["Horizontal"]
            local per = tonumber(set.unitsPerRow)
            if not per then return dir end
            return format("%s \194\183 %s %d", dir, L["Wrap"], math.floor(per))
        end, nil,
            function() return activeSubTab ~= "appearance" end)









        local pinnedSet = GetCurrentSet()
        local pinVert = (pinnedSet and pinnedSet.growDirection or "HORIZONTAL") == "VERTICAL"
        local PIN_MAIN_START  = pinVert and L["Top"]  or L["Left"]
        local PIN_MAIN_END    = pinVert and L["Bottom"] or L["Right"]
        local PIN_CROSS_START = pinVert and L["Left"] or L["Top"]
        local PIN_CROSS_END   = pinVert and L["Right"] or L["Bottom"]










        local function OnPinnedDirectionChanged()
            UpdateHighlightLayout()
            C_Timer.After(0, function()
                if GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
            end)
        end



        local directionOptions = { _order = { "HORIZONTAL", "VERTICAL" }, HORIZONTAL= L["Horizontal"], VERTICAL= L["Vertical"] }
        arrangeGroup:AddWidget(CreateRefreshableDropdown(self.child, L["Direction"], directionOptions, "growDirection", OnPinnedDirectionChanged), 55)




        local frameAnchorOptions = { _order = { "START", "END" }, START= PIN_MAIN_START, END= PIN_MAIN_END }
        arrangeGroup:AddWidget(CreateRefreshableDropdown(self.child, L["Frames Grow From"], frameAnchorOptions, "frameAnchor", UpdateHighlightLayout), 55)




        local columnAnchorLabel = pinVert and L["Columns Grow From"] or L["Rows Grow From"]
        local columnAnchorOptions = { _order = { "START", "END" }, START= PIN_CROSS_START, END= PIN_CROSS_END }
        arrangeGroup:AddWidget(CreateRefreshableDropdown(self.child, columnAnchorLabel, columnAnchorOptions, "columnAnchor", UpdateHighlightLayout), 55)

        local unitsPerLabel = pinVert and L["Units Per Column"] or L["Units Per Row"]
        arrangeGroup:AddWidget(CreateRefreshableSlider(self.child, unitsPerLabel, 1, 10, 1, "unitsPerRow", UpdateHighlightLayout), 55)


        local function SpacingBaseline(flatKey)
            return function(mdb)
                if mdb and mdb.raidUseGroups == false then return mdb[flatKey] or 2 end
                return (mdb and mdb.frameSpacing) or 2
            end
        end
        pinnedHSpacingSlider = CreateMatchOverrideSlider(self.child, L["Horizontal Spacing"], -5, 50, 1, "horizontalSpacing", SpacingBaseline("raidFlatHorizontalSpacing"), UpdateHighlightLayout)
        arrangeGroup:AddWidget(pinnedHSpacingSlider, 55)
        pinnedVSpacingSlider = CreateMatchOverrideSlider(self.child, L["Vertical Spacing"], -5, 50, 1, "verticalSpacing", SpacingBaseline("raidFlatVerticalSpacing"), UpdateHighlightLayout)
        arrangeGroup:AddWidget(pinnedVSpacingSlider, 55)
        CloseSection(arrangeGroup)
        arrangeGroup.hideOn = function() return activeSubTab ~= "appearance" end

        if not IsCurrentBossMode() then



        local membersHideOn = function() return activeSubTab ~= "members" end


        unitSelHeader = CreateFrame("Frame", nil, self.child)
        unitSelHeader:SetSize(500, 40)
        unitSelHeader.hideOn = membersHideOn
        local unitSelTitle = unitSelHeader:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        unitSelTitle:SetPoint("LEFT", 0, 0)
        unitSelTitle:SetText(L["Unit Selection"])



        local _utc = GUI.GetThemeColor()
        unitSelTitle:SetTextColor(_utc.r, _utc.g, _utc.b)
        unitSelTitle.UpdateTheme = function()
            local nc = GUI.GetThemeColor()
            unitSelTitle:SetTextColor(nc.r, nc.g, nc.b)
        end
        if not self.child.ThemeListeners then self.child.ThemeListeners = {} end
        table.insert(self.child.ThemeListeners, unitSelTitle)


        local unitSelCount = unitSelHeader:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        unitSelCount:SetPoint("LEFT", unitSelTitle, "RIGHT", 8, 0)
        local function PaintUnitSelCount()
            local tc = GUI.GetThemeColor()
            unitSelCount:SetTextColor(tc.r, tc.g, tc.b)
        end
        local function UpdateUnitSelCount()
            local n = #((GetCurrentSet() and GetCurrentSet().players) or {})
            unitSelCount:SetText(n .. " " .. L["pinned"])
            PaintUnitSelCount()
        end
        UpdateUnitSelCount()

        table.insert(self.child.ThemeListeners, { UpdateTheme = PaintUnitSelCount })


        AddPinnedOverrideIndicators(unitSelHeader, unitSelTitle, "players", function()
            local AutoProfilesUI = DF.AutoProfilesUI
            if AutoProfilesUI then
                AutoProfilesUI:ResetProfileSetting(GetPinnedKey("players"))
                if rosterWidget and rosterWidget.Refresh then rosterWidget:Refresh() end
                if DF.PinnedFrames then DF.PinnedFrames:UpdateHeaderNameList(activeHighlightTab) end
                if unitSelHeader.UpdateOverrideIndicators then unitSelHeader:UpdateOverrideIndicators() end
            end
        end)
        unitSelHeader.Refresh = function(self)
            if self.UpdateOverrideIndicators then self:UpdateOverrideIndicators() end
            UpdateUnitSelCount()
        end

        Add(unitSelHeader, 40, "both")

        rosterWidget = GUI:CreateHighlightRosterWidget(
            self.child,


            function() local s = GetCurrentSet() return s and s.players or {} end,
            function(players)
                local set = GetCurrentSet()
                set.players = players


                if not set.manualPlayers then set.manualPlayers = {} end
                local newManual = {}
                for _, name in ipairs(players) do

                    newManual[name] = true
                end
                set.manualPlayers = newManual
                if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then

                    local copy = {}
                    for i, v in ipairs(players) do copy[i] = v end
                    DF.AutoProfilesUI:SetProfileSetting(GetPinnedKey("players"), copy)
                    if unitSelHeader.UpdateOverrideIndicators then unitSelHeader:UpdateOverrideIndicators() end
                end
            end,
            function()
                if DF.PinnedFrames then DF.PinnedFrames:UpdateHeaderNameList(activeHighlightTab) end
            end
        )

        local originalRefresh = rosterWidget.Refresh
        rosterWidget.Refresh = function(s)
            if originalRefresh then originalRefresh(s) end
            if unitSelHeader.UpdateOverrideIndicators then unitSelHeader:UpdateOverrideIndicators() end
            UpdateUnitSelCount()
            RefreshTabs()
        end
        table.insert(controlsToRefresh, rosterWidget)
        table.insert(controlsToRefresh, unitSelHeader)




        Add(rosterWidget, 378, "both")
        rosterWidget.hideOn = membersHideOn


        local autoPopGroup


        autoPopGroup = OpenSection(L["Auto-Populate"], "pinned_autopopulate", "both", function()
            local set = GetCurrentSet()
            if not set then return "" end
            local parts = {}
            if set.autoAddTanks then parts[#parts + 1] = L["Tanks"] end
            if set.autoAddHealers then parts[#parts + 1] = L["Healers"] end
            if set.autoAddDPS then parts[#parts + 1] = L["DPS"] end
            if #parts == 0 then return L["Off"] end
            return table.concat(parts, " \194\183 ")
        end, nil, membersHideOn)
        autoPopGroup:AddWidget(GUI:CreateLabel(self.child, L["Automatically add players by role when they join your group."], 510), 20)














        autoPopGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Auto-add Tanks"], "autoAddTanks", function()
            if IsEditingActiveMode() and GetCurrentSet().autoAddTanks and DF.PinnedFrames then
                DF.PinnedFrames:AutoPopulateSet(GetCurrentSet())
                DF.PinnedFrames:UpdateHeaderNameList(activeHighlightTab)
                if rosterWidget then rosterWidget:Refresh() end
                SyncPlayersOverride()
            end
        end), 28)
        autoPopGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Auto-add Healers"], "autoAddHealers", function()
            if IsEditingActiveMode() and GetCurrentSet().autoAddHealers and DF.PinnedFrames then
                DF.PinnedFrames:AutoPopulateSet(GetCurrentSet())
                DF.PinnedFrames:UpdateHeaderNameList(activeHighlightTab)
                if rosterWidget then rosterWidget:Refresh() end
                SyncPlayersOverride()
            end
        end), 28)
        autoPopGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Auto-add DPS"], "autoAddDPS", function()
            if IsEditingActiveMode() and GetCurrentSet().autoAddDPS and DF.PinnedFrames then
                DF.PinnedFrames:AutoPopulateSet(GetCurrentSet())
                DF.PinnedFrames:UpdateHeaderNameList(activeHighlightTab)
                if rosterWidget then rosterWidget:Refresh() end
                SyncPlayersOverride()
            end
        end), 28)


        autoPopGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Exclude Self"], "excludeSelf", function()
            if IsEditingActiveMode() and DF.PinnedFrames then
                DF.PinnedFrames:AutoPopulateSet(GetCurrentSet())
                DF.PinnedFrames:UpdateHeaderNameList(activeHighlightTab)
                if rosterWidget then rosterWidget:Refresh() end
                SyncPlayersOverride()
            end
        end), 28)
        autoPopGroup:AddWidget(CreateRefreshableCheckbox(self.child, L["Keep when offline/left"], "keepOfflinePlayers", function() end, L["Players you add yourself (drag, the role buttons, or Add Offline Player) always stay pinned. This only affects members added automatically by role: leave it on to keep them after they go offline or leave the group, or off to drop them from the set."]), 28)

        CloseSection(autoPopGroup)
        autoPopGroup.hideOn = membersHideOn
        end

        RefreshControls()




        if DF.PinnedFrames then
            DF.PinnedFrames:ShowPreview(GUI.SelectedMode)
        end
    end)

    DF._SetupGUIPagesPart3(GUI, CreateCategory, CreateSubTab, BuildPage, L, AddColorsPageLink, CreateCopyButton, pagePinnedFrames, pageBuffs, pageIcons)
end
