







local DF = DandersFrames
local format = string.format
function DF._SetupGUIPagesPart3(GUI, CreateCategory, CreateSubTab, BuildPage, L, AddColorsPageLink, CreateCopyButton, pagePinnedFrames, pageBuffs, pageIcons)
    pagePinnedFrames:SetScript("OnHide", function()
        if DF.PinnedFrames then
            DF.PinnedFrames:HidePreview()
        end
    end)


    local pageSorting = CreateSubTab("general", "general_sorting", L["Sorting"])
    BuildPage(pageSorting, function(self, db, Add, AddSpace, AddSyncPoint)





        Add(CreateCopyButton(self.child, {"sort", "useFrameSort", "selfPosition", "rolePriority", "classPriority"}, L["Sorting"], "general_sorting"), 25, 2)
        
        local function TriggerSortForCurrentMode()
            if DF.testMode or DF.raidTestMode then
                if DF.RefreshTestFramesWithLayout then DF:RefreshTestFramesWithLayout() end
                return
            end
            if DF.headersInitialized then DF:ApplyHeaderSettings() end


            if DF.IsInArena and DF:IsInArena() then
                if not InCombatLockdown() and DF.ApplyArenaHeaderSorting then
                    DF:ApplyArenaHeaderSorting()
                end
            elseif GUI.SelectedMode == "raid" then



            else
                if DF.Sort then DF.Sort:TriggerResort() end
            end
        end
        



        local function HideSortOptions(d)
            return d.useFrameSort and FrameSortApi
        end
        local function DisableSortOptions(d)
            return not d.sortEnabled
        end
        

        local roleOrderWidget = nil
        

        local combatBanner = GUI:CreateInfoBanner(self.child, { dismissKey = "combat_lockout", notice = true, fontTemplate = "DFFontNormal" })



        local function HidesPinnedMembers(d)
            local sets = d.pinnedFrames and d.pinnedFrames.sets
            if type(sets) ~= "table" then return false end
            for _, set in pairs(sets) do
                if type(set) == "table" and set.enabled and set.hideFromMainFrames
                   and set.frameType ~= "friendlyBoss" then
                    return true
                end
            end
            return false
        end





        local function UpdateCombatBanner()
            local hidesPinned = HidesPinnedMembers(db)
            if not db.sortEnabled and not hidesPinned then
                combatBanner:Hide()
                return
            end
            combatBanner:Show()

            local selfPos = db.sortSelfPosition or "SORTED"
            local sorting = db.sortEnabled
            local hasAdvancedOptions = sorting
                and (db.sortSeparateMeleeRanged or db.sortByClass or db.sortAlphabetical)
            local selfListed = sorting and (selfPos == "FIRST" or selfPos == "LAST")
            local selfListsOwnGroupOnly = GUI.SelectedMode == "raid" and db.raidUseGroups

            if hasAdvancedOptions or (selfListed and not selfListsOwnGroupOnly) then
                combatBanner:SetTone("danger")
                combatBanner:SetText(L["Combat Limitation: Players who join during combat appear when combat ends."])
            elseif hidesPinned then
                combatBanner:SetTone("danger")
                combatBanner:SetText(L["Combat Limitation: With Hide from Main Frames on, players who join during combat appear when combat ends."])
            elseif selfListed then
                combatBanner:SetTone("caution")

                combatBanner:SetIconTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\info.png")
                combatBanner:SetText(L["Combat Limitation: Players who join your group during combat appear when combat ends."])
            else
                combatBanner:SetTone("success")
                combatBanner:SetText(L["Fully Combat Safe: Frames will update normally during combat."])
            end
        end




        combatBanner.hideOn = function(d)
            return HideSortOptions(d) or not (d.sortEnabled or HidesPinnedMembers(d))
        end



        combatBanner.refreshContent = UpdateCombatBanner
        Add(combatBanner, combatBanner.layoutHeight, "both")


        UpdateCombatBanner()
        























        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end



        local selfPosValues = {
            ["FIRST"] = L["Always First"],
            ["LAST"] = L["Always Last"],
            ["SORTED"] = L["Sorted with Group"],
            ["NORMAL"] = L["Sorted with Group"],
            _order = {"FIRST", "LAST", "SORTED"},
        }




        local function ApplySelfPosition()
            TriggerSortForCurrentMode()
            UpdateCombatBanner()
        end




        local function BuildSortOptionsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Sort party members by role, class, and name.\n\nSort order: Self Position > Role > Class > Name"], 250), 60)

            local raidSortNote = group:AddWidget(GUI:CreateLabel(parent, L["Raid: Group layout sorts within each group.\nFlat grid layout sorts all players together."], 250), 35)
            raidSortNote.hideOn = function() return GUI.SelectedMode ~= "raid" end



            if not tools2.hoistToggle then
                local sortEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Custom Sorting"], db, "sortEnabled", function()
                    TriggerSortForCurrentMode()
                    UpdateCombatBanner()
                    self:RefreshStates()
                end), 30)
                sortEnable.keepEnabled = true
            end
            group.disableChildrenOn = DisableSortOptions

            local sortMeleeRanged = group:AddWidget(GUI:CreateCheckbox(parent, L["Separate Melee & Ranged DPS"], db, "sortSeparateMeleeRanged", function()
                TriggerSortForCurrentMode()





                if roleOrderWidget and roleOrderWidget.Refresh then roleOrderWidget.Refresh() end
                if tools2.reflowValues then tools2.reflowValues() end
                UpdateCombatBanner()
                if tools2.refreshStates then tools2.refreshStates() end
            end), 30)
            sortMeleeRanged.hideOn = HideSortOptions
            sortMeleeRanged.tooltip = L["Splits damage dealers into melee and ranged, so each gets its own place in Role Priority. Your own spec is read directly, but other players are judged by class, so melee specs of hybrid classes such as Feral or Enhancement count as ranged."]

            local sortByClass = group:AddWidget(GUI:CreateCheckbox(parent, L["Sort by Class (within role)"], db, "sortByClass", function()
                TriggerSortForCurrentMode()
                if tools2.refreshStates then tools2.refreshStates() end
                UpdateCombatBanner()
            end), 30)
            sortByClass.hideOn = HideSortOptions

            local sortAlphaValues = {
                [false] = L["Off"],
                ["AZ"] = L["A to Z"],
                ["ZA"] = L["Z to A"],
                _order = {false, "AZ", "ZA"},
            }
            local sortAlpha = group:AddWidget(GUI:CreateDropdown(parent, L["Alphabetical (within class/role)"], sortAlphaValues, db, "sortAlphabetical", function()
                TriggerSortForCurrentMode()
                UpdateCombatBanner()
                if tools2.refreshStates then tools2.refreshStates() end
            end), 55)
            sortAlpha.hideOn = HideSortOptions
        end
















        local function SortOptionsSummary(d)
            if not d then return "" end
            if not d.sortEnabled then return L["Off"] end
            local parts = { L["Role"] }
            if d.sortByClass then parts[#parts + 1] = L["Class"] end
            local alpha = d.sortAlphabetical
            if alpha == "AZ" then parts[#parts + 1] = L["A to Z"]
            elseif alpha == "ZA" then parts[#parts + 1] = L["Z to A"] end
            return table.concat(parts, " \194\183 ")
        end



        Add(tools.SectionControls(self.child), 24, "both")


        Add(GUI:CreateHeader(self.child, L["Sorting"]), 40, 1)
        local band = OpenSection(L["Unit Frame Sorting"], "sorting_unitframes", 1, SortOptionsSummary)
        BuildSortOptionsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })





        local selfPos = band:AddWidget(GUI:CreateDropdown(self.child, L["Self Position"], selfPosValues, db, "sortSelfPosition", ApplySelfPosition), 55)
        selfPos.hideOn = HideSortOptions
        selfPos.tooltip = L["Where your own frame goes. Always First or Always Last keeps you at that end, and Sorted with Group places you by the same rules as everyone else."]
        CloseSection(band)





        local function UseFrameSortChanged()

            local partyDB = DF:GetDB("party")
            local raidDB = DF:GetDB("raid")
            if partyDB then partyDB.useFrameSort = db.useFrameSort end
            if raidDB then raidDB.useFrameSort = db.useFrameSort end

            if DF.FrameSort and DF.FrameSort.OnSettingChanged then
                DF.FrameSort:OnSettingChanged()
            end

            TriggerSortForCurrentMode()

            self:RefreshStates()
        end

        local function BuildFrameSortGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateLabel(parent, format(L["FrameSort addon detected. Enable to let FrameSort control frame ordering.\n\n%sExperimental:%s This feature is new and may not work perfectly in all scenarios. Please report any issues."], "|c" .. GUI:ToneHex("caution"), "|r"), 250), 70)

            if not tools2.hoistToggle then
                group:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(parent, L["Use FrameSort Addon"], db, "useFrameSort", UseFrameSortChanged), L["Lets the FrameSort addon decide the order of your frames, for party and raid alike. The sorting options on this page are hidden while it is on."]), 30)
            end
        end




        if FrameSortApi then




            local band = OpenSection(L["FrameSort Integration"], "sorting_framesort", 1, nil, nil, nil, nil, {
                db = db, key = "useFrameSort", label = L["Use FrameSort Addon"],
                tooltip = L["Lets the FrameSort addon decide the order of your frames, for party and raid alike. The sorting options on this page are hidden while it is on."],
                onChanged = UseFrameSortChanged,
            })
            BuildFrameSortGroup({ group = band, parent = self.child, hoistToggle = true })
            CloseSection(band)
        end







        local function BuildRolePriorityGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Drag to reorder. Top = first."], 250), 25)

            roleOrderWidget = GUI:CreateRoleOrderList(parent, db, "sortRoleOrder", function()
                TriggerSortForCurrentMode()
            end, "sortSeparateMeleeRanged")
            group:AddWidget(roleOrderWidget, 135)
            group.disableChildrenOn = DisableSortOptions
        end


        local function BuildClassPriorityGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Drag to reorder. Top = first."], 250), 25)

            local classOrderWidget = GUI:CreateClassOrderList(parent, db, "sortClassOrder", function()
                TriggerSortForCurrentMode()
            end)
            group:AddWidget(classOrderWidget, 320)
            group.disableChildrenOn = DisableSortOptions
        end











        local function RoleWord(role, separate)
            if role == "TANK" then return L["Tank"] end
            if role == "HEALER" then return L["Healer"] end
            if not separate then return L["DPS"] end
            if role == "MELEE" then return L["Melee DPS"] end
            if role == "RANGED" then return L["Ranged DPS"] end
            return L["DPS"]
        end

        local function RolePrioritySummary(d)
            if not d then return "" end
            local order = d.sortRoleOrder
            local top = type(order) == "table" and order[1] or nil
            if type(top) ~= "string" then return "" end
            return RoleWord(top, d.sortSeparateMeleeRanged) or ""
        end

        local function ClassPrioritySummary(d)
            if not d then return "" end
            local order = d.sortClassOrder
            local top = type(order) == "table" and order[1] or nil
            if type(top) ~= "string" then return "" end
            local names = LOCALIZED_CLASS_NAMES_MALE
            return (names and names[top]) or ""
        end




        local priorityHeader = GUI:CreateHeader(self.child, L["Priority"])
        priorityHeader.hideOn = HideSortOptions
        Add(priorityHeader, 40, 2)





        local band = OpenSection(L["Role Priority"], "sorting_rolepriority", 2, RolePrioritySummary,
            DisableSortOptions, HideSortOptions)
        BuildRolePriorityGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        local band = OpenSection(L["Class Priority"], "sorting_classpriority", 2, ClassPrioritySummary,
            DisableSortOptions, function(d) return (d.useFrameSort and FrameSortApi) or not d.sortByClass end)
        BuildClassPriorityGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "general_frame", label = L["Frame"]},
            {pageId = "general_labels", label = L["Group Labels"]},
        }), 30, "both")
    end)
    

    local pageNicknames = CreateSubTab("general", "general_nicknames", L["Nicknames"])




    if pageNicknames then pageNicknames.singleModeBuild = true end
    BuildPage(pageNicknames, function(self, db, Add, AddSpace, AddSyncPoint)
        if DF.BuildNicknamesPage then
            DF.BuildNicknamesPage(GUI, self, db, Add, AddSpace)
        end
    end)


    local pageIntegrations = CreateSubTab("general", "general_integrations", L["Integrations"])
    BuildPage(pageIntegrations, function(self, db, Add, AddSpace, AddSyncPoint)









        local pickerDB = DF:GetGlobalDB()






        local tools = GUI:CreatePopoutPageTools(self)


        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end








        local function BuildColorPickerGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateCheckbox(parent, L["Use DF Color Picker"], pickerDB, "colorPickerOverride", function()
                if pickerDB.colorPickerOverride or pickerDB.colorPickerGlobalOverride then
                    GUI:InstallColorPickerHook()
                else
                    GUI:UninstallColorPickerHook()
                end
                if pickerDB.colorPickerOverride then
                    DF:Say("Color picker override enabled")
                else
                    DF:Say("Color picker override disabled", nil, "WARN")
                end
            end), 30)
            group:AddWidget(GUI:CreateLabel(parent, L["Replace Blizzard's color picker with the DandersFrames color picker for this addon."], 250), 40)

            group:AddWidget(GUI:CreateCheckbox(parent, L["Use DF Color Picker for All Addons"], pickerDB, "colorPickerGlobalOverride", function()
                if pickerDB.colorPickerOverride or pickerDB.colorPickerGlobalOverride then
                    GUI:InstallColorPickerHook()
                else
                    GUI:UninstallColorPickerHook()
                end
                if pickerDB.colorPickerGlobalOverride then
                    DF:Say("Custom color picker enabled for all addons")
                else
                    DF:Say("Custom color picker disabled for all addons", nil, "WARN")
                end
            end), 30)
            group:AddWidget(GUI:CreateLabel(parent, L["Show the DF color picker when any addon opens a color picker."], 250), 30)
        end








        local function ColorPickerSummary()
            local g = DF:GetGlobalDB()
            if not g then return "" end
            if g.colorPickerGlobalOverride then return L["All Addons"] end
            if g.colorPickerOverride then return format(L["%s only"], "DandersFrames") end
            return L["Blizzard"]
        end



        Add(tools.SectionControls(self.child), 24, "both")


        local band = OpenSection(L["Color Picker"], "integrations_colorpicker", 1, ColorPickerSummary)
        BuildColorPickerGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)











        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "auras_buffs", label = L["Buff Bar"]},
            {pageId = "auras_debuffs", label = L["Debuff Bar"]},
            {pageId = "auras_defensiveicon", label = L["Defensive Icon"]},

        }), 30, "both")
    end)
    




    local pageColors = CreateSubTab("display", "display_classcolors", L["Colors"])
    BuildPage(pageColors, function(self, db, Add, AddSpace, AddSyncPoint)

        local classColorsDB = DF.db.classColors
        if not classColorsDB then
            DF.db.classColors = {}
            classColorsDB = DF.db.classColors
        end



        local roleColorsDB = DF.db.roleColors
        if not roleColorsDB then
            DF.db.roleColors = {}
            roleColorsDB = DF.db.roleColors
        end


        local CLASS_LIST = {
            { token = "WARRIOR",      name = L["Warrior"] },
            { token = "PALADIN",      name = L["Paladin"] },
            { token = "HUNTER",       name = L["Hunter"] },
            { token = "ROGUE",        name = L["Rogue"] },
            { token = "PRIEST",       name = L["Priest"] },
            { token = "DEATHKNIGHT",  name = L["Death Knight"] },
            { token = "SHAMAN",       name = L["Shaman"] },
            { token = "MAGE",         name = L["Mage"] },
            { token = "WARLOCK",      name = L["Warlock"] },
            { token = "MONK",         name = L["Monk"] },
            { token = "DRUID",        name = L["Druid"] },
            { token = "DEMONHUNTER",  name = L["Demon Hunter"] },
            { token = "EVOKER",       name = L["Evoker"] },
        }

        local ROLE_LIST = {
            { token = "TANK",    name = L["Tank"]    },
            { token = "HEALER",  name = L["Healer"]  },
            { token = "DAMAGER", name = L["Damager"] },
        }
        local ROLE_DEFAULTS = {
            TANK    = {r = 0.20, g = 0.55, b = 0.95, a = 1},
            HEALER  = {r = 0.20, g = 0.80, b = 0.30, a = 1},
            DAMAGER = {r = 0.85, g = 0.20, b = 0.20, a = 1},
        }















        local dispelColorsDB = DF.db.dispelColors
        if type(dispelColorsDB) ~= "table" then
            DF.db.dispelColors = {}
            dispelColorsDB = DF.db.dispelColors
        end
        local dispelGamePalette = DF:GetGameDispelPalette()
        local DISPEL_LIST = {
            { key = "Magic",   name = L["Magic"] },
            { key = "Curse",   name = L["Curse"] },
            { key = "Disease", name = L["Disease"] },
            { key = "Poison",  name = L["Poison"] },
            { key = "Bleed",   name = L["Bleed / Enrage"] },
        }



        local function DispelColorChanged()
            if DF.InvalidateDispelColorCurve then DF:InvalidateDispelColorCurve() end
            if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
            if DF.UpdateAllFrames then DF:UpdateAllFrames() end
            if DF.LightweightUpdateDispelOverlay then DF:LightweightUpdateDispelOverlay() end
        end



        local function DispelColorLive()
            if DF.InvalidateDispelColorCurve then DF:InvalidateDispelColorCurve() end
            if DF.LightweightUpdateDispelOverlay then DF:LightweightUpdateDispelOverlay() end
        end




        local function PaletteSummary(store, list, keyField, defaultOf)
            local n = 0
            for _, info in ipairs(list) do
                local c, d = store[info[keyField]], defaultOf(info[keyField])
                if type(c) == "table" and type(d) == "table"
                    and (math.abs((c.r or 0) - (d.r or 0)) > 0.005
                      or math.abs((c.g or 0) - (d.g or 0)) > 0.005
                      or math.abs((c.b or 0) - (d.b or 0)) > 0.005) then
                    n = n + 1
                end
            end
            if n == 0 then return L["Default"] end
            return format(L["%d custom"], n)
        end

        local function ClassColorsSummary()
            return PaletteSummary(classColorsDB, CLASS_LIST, "token",
                function(t) return RAID_CLASS_COLORS and RAID_CLASS_COLORS[t] end)
        end
        local function RoleColorsSummary()
            return PaletteSummary(roleColorsDB, ROLE_LIST, "token", function(t) return ROLE_DEFAULTS[t] end)
        end
        local function DispelColorsSummary()
            return PaletteSummary(dispelColorsDB, DISPEL_LIST, "key", function(k) return dispelGamePalette[k] end)
        end


























        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end


        local cbtColumn = 2












        local function RepaintSwatches(tools2)
            if not tools2.popout then tools2.group:RefreshChildValues() end
            tools.ReflowMounted(true)
        end










        local function BuildClassColorsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Customize class colors used throughout DandersFrames. Changes apply to health bars, name text, borders, and all other class-colored elements."], 260), 50)

            local resetAllBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            GUI:StyleButton(resetAllBtn, { width = 260, height = 24, text = L["Reset All to Default"] })
            resetAllBtn:SetScript("OnClick", function()

                for _, info in ipairs(CLASS_LIST) do
                    local default = RAID_CLASS_COLORS[info.token]
                    if default then
                        classColorsDB[info.token] = { r = default.r, g = default.g, b = default.b, a = 1 }
                    end
                end
                DF:RefreshAllVisibleFrames()

                RepaintSwatches(tools2)
            end)
            group:AddWidget(resetAllBtn, 30)


            for i = 1, #CLASS_LIST do
                local info = CLASS_LIST[i]
                local token = info.token

                if not classColorsDB[token] then
                    local default = RAID_CLASS_COLORS[token]
                    if default then
                        classColorsDB[token] = { r = default.r, g = default.g, b = default.b, a = 1 }
                    end
                end
                group:AddWidget(GUI:CreateColorPicker(parent, info.name, classColorsDB, token, false, function()
                    DF:RefreshAllVisibleFrames()
                end, function()
                    DF:RefreshAllVisibleFrames()
                end, true), 30)
            end
        end



        Add(tools.SectionControls(self.child), 24, "both")
        Add(GUI:CreateHeader(self.child, L["Unit Colors"]), 40, 1)

        local band = OpenSection(L["Class Colors"], "colors_class", 1, ClassColorsSummary, nil, nil, BuildClassColorsGroup)
        BuildClassColorsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)




        local function BuildRoleColorsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Customize role colors used by any border whose Color Source is set to Role. Applies to Tank, Healer, and Damager assignments."], 260), 50)

            local roleResetBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            GUI:StyleButton(roleResetBtn, { width = 260, height = 24, text = L["Reset All to Default"] })
            roleResetBtn:SetScript("OnClick", function()
                for _, info in ipairs(ROLE_LIST) do
                    local d = ROLE_DEFAULTS[info.token]
                    if d then roleColorsDB[info.token] = { r = d.r, g = d.g, b = d.b, a = d.a } end
                end
                DF:RefreshAllVisibleFrames()
                RepaintSwatches(tools2)
            end)
            group:AddWidget(roleResetBtn, 30)

            for i = 1, #ROLE_LIST do
                local info = ROLE_LIST[i]
                if not roleColorsDB[info.token] then
                    local d = ROLE_DEFAULTS[info.token]
                    if d then roleColorsDB[info.token] = { r = d.r, g = d.g, b = d.b, a = d.a } end
                end
                group:AddWidget(GUI:CreateColorPicker(parent, info.name, roleColorsDB, info.token, false, function()
                    DF:RefreshAllVisibleFrames()
                end, function()
                    DF:RefreshAllVisibleFrames()
                end, true), 30)
            end
        end


        local band = OpenSection(L["Role Colors"], "colors_role", 1, RoleColorsSummary, nil, nil, BuildRoleColorsGroup)
        BuildRoleColorsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)










        do
            local PH = DF.IS_FOREVER and DF.PetHappiness
            if PH and PH.COLOR_ORDER and type(DF.db.petHappinessColors) == "table" then
                local function PetHappinessChanged()
                    PH:ColorsChanged()
                end
                local function BuildPetHappinessColorsGroup(tools2)
                    local group, parent = tools2.group, tools2.parent
                    local store = DF.db.petHappinessColors
                    group:AddWidget(GUI:CreateLabel(parent, L["The colors your hunter pet's frame takes when it is happy, content or unhappy, wherever Color by Pet Happiness is on."], 260), 50)
                    local resetBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
                    GUI:StyleButton(resetBtn, { width = 260, height = 24, text = L["Reset All to Default"] })
                    resetBtn:SetScript("OnClick", function()
                        for _, key in ipairs(PH.COLOR_ORDER) do
                            local d = PH.COLOR_DEFAULTS[key]
                            store[key] = { r = d.r, g = d.g, b = d.b }
                        end
                        PetHappinessChanged()
                        RepaintSwatches(tools2)
                    end)
                    group:AddWidget(resetBtn, 30)
                    local labels = { happy = L["Happy"], content = L["Content"], unhappy = L["Unhappy"] }
                    for _, key in ipairs(PH.COLOR_ORDER) do
                        if type(store[key]) ~= "table" then
                            local d = PH.COLOR_DEFAULTS[key]
                            store[key] = { r = d.r, g = d.g, b = d.b }
                        end
                        group:AddWidget(GUI:CreateColorPicker(parent, labels[key], store, key, false,
                            PetHappinessChanged, PetHappinessChanged, true), 30)
                    end
                end
                local function PetHappinessColorsSummary()
                    local list = {}
                    for i, key in ipairs(PH.COLOR_ORDER) do list[i] = { key = key } end
                    return PaletteSummary(DF.db.petHappinessColors, list, "key", function(k) return PH.COLOR_DEFAULTS[k] end)
                end
                local petBand = OpenSection(L["Pet Happiness"], "colors_pet_happiness", 1, PetHappinessColorsSummary, nil, nil,
                    BuildPetHappinessColorsGroup)
                BuildPetHappinessColorsGroup({
                    group = petBand, parent = self.child,
                    refreshStates = function() self:RefreshStates() end,
                })
                CloseSection(petBand)
            end
        end





        local function BuildDispelColorsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group:AddWidget(GUI:CreateLabel(parent, L["Colours for each dispel type, used by the dispel overlay and the debuff-icon border (when Color by Dispel Type is on). Reset restores the game's colours."], 260), 55)
            local dispelResetBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            GUI:StyleButton(dispelResetBtn, { width = 260, height = 24, text = L["Reset All to Default"] })
            dispelResetBtn:SetScript("OnClick", function()
                for _, info in ipairs(DISPEL_LIST) do
                    local d = dispelGamePalette[info.key]
                    if d then dispelColorsDB[info.key] = { r = d.r, g = d.g, b = d.b } end
                end
                DispelColorChanged()
                RepaintSwatches(tools2)
            end)
            group:AddWidget(dispelResetBtn, 30)
            for i = 1, #DISPEL_LIST do
                local info = DISPEL_LIST[i]
                if type(dispelColorsDB[info.key]) ~= "table" then
                    local d = dispelGamePalette[info.key]
                    if d then dispelColorsDB[info.key] = { r = d.r, g = d.g, b = d.b } end
                end
                group:AddWidget(GUI:CreateColorPicker(parent, info.name, dispelColorsDB, info.key, false, DispelColorChanged, DispelColorLive, true), 30)
            end
        end




        Add(GUI:CreateHeader(self.child, L["Aura Colors"]), 40, 2)
        local band = OpenSection(L["Dispel Type Colors"], "colors_dispel", 2, DispelColorsSummary, nil, nil, BuildDispelColorsGroup)
        BuildDispelColorsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)



















































        local cbtGlobalDB = DF:GetGlobalDB()
        local iconPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"

        local CBT_UNITS = {
            SECONDS = { maxT = nil, capT = 600,
                        above = L["%ds and above"], under = L["under %ds"], range = L["%d-%ds"] },
            PERCENT = { maxT = 100, capT = 100,
                        above = L["%d%% and above"], under = L["under %d%%"], range = L["%d-%d%%"] },
        }







        local CBT_RAMPS = {
            SECONDS = { bpKey = "durationColorByTimeBreakpoints" },
            PERCENT = { bpKey = "durationColorByPercentBreakpoints" },
        }

        local function ApplyColorByTime()
            if DF.InvalidateDurationFormatters then DF:InvalidateDurationFormatters() end
            if DF.InvalidateAuraLayout then DF:InvalidateAuraLayout() end
            if DF.UpdateAllFrames then DF:UpdateAllFrames() end
            if DF.AuraDesigner and DF.AuraDesigner.Engine and DF.AuraDesigner.Engine.ForceRefreshAllFrames then
                DF.AuraDesigner.Engine:ForceRefreshAllFrames()
            end


            if DF.AuraDesigner_RefreshPage then DF:AuraDesigner_RefreshPage() end
        end




        local cbtApplyTimer
        local function ScheduleColorApply()
            if cbtApplyTimer then cbtApplyTimer:Cancel() end
            cbtApplyTimer = C_Timer.NewTimer(0.2, function()
                cbtApplyTimer = nil
                ApplyColorByTime()
            end)
        end









        local function BuildSection()
        local editUnit = (self._cbtEditUnit == "PERCENT") and "PERCENT" or "SECONDS"
        self._cbtEditUnit = editUnit
        local scale = CBT_UNITS[editUnit]
        local bpKey = CBT_RAMPS[editUnit].bpKey




        for _, ramp in pairs(CBT_RAMPS) do
            if type(cbtGlobalDB[ramp.bpKey]) ~= "table" or #cbtGlobalDB[ramp.bpKey] == 0 then
                cbtGlobalDB[ramp.bpKey] = DF:DeepCopy(DF.GlobalDefaults[ramp.bpKey])
            end
        end
        local bps = cbtGlobalDB[bpKey]

        local function cbtT(s) return math.max(0, tonumber(s and s.threshold) or 0) end
        local function cbtSorted(descending)
            local out = {}
            for _, s in ipairs(bps) do out[#out + 1] = s end
            table.sort(out, function(a, b)
                if descending then return cbtT(a) > cbtT(b) else return cbtT(a) < cbtT(b) end
            end)
            return out
        end







        local cbtGroup = OpenSection(L["Color by Time"], "colors_bytime", cbtColumn)









        local tabRow = CreateFrame("Frame", nil, self.child)
        tabRow:SetSize(260, 24)
        local prevTab
        for _, def in ipairs({
            { key = "SECONDS", label = L["Seconds"] },
            { key = "PERCENT", label = L["Percent"] },
        }) do
            local tabBtn = CreateFrame("Button", nil, tabRow, "BackdropTemplate")
            GUI:StyleButton(tabBtn, { tab = true, width = 128, height = 24, text = def.label, font = "DFFontHighlight" })
            tabBtn:ClearAllPoints()
            if prevTab then
                tabBtn:SetPoint("TOPLEFT", tabRow, "TOP", 2, 0)
                tabBtn:SetPoint("BOTTOMRIGHT", tabRow, "BOTTOMRIGHT", 0, 0)
            else
                tabBtn:SetPoint("TOPLEFT", tabRow, "TOPLEFT", 0, 0)
                tabBtn:SetPoint("BOTTOMRIGHT", tabRow, "BOTTOM", -2, 0)
            end
            local key = def.key
            tabBtn:SetScript("OnClick", function()
                if self._cbtEditUnit ~= key then
                    self._cbtEditUnit = key
                    if pageColors and pageColors.Refresh then pageColors:Refresh() end
                end
            end)
            tabBtn:SetActive(editUnit == key)
            prevTab = tabBtn
        end
        cbtGroup:AddWidget(tabRow, 30)









        local previewW, stripH = 256, 18
        local strips = {}
        local function BuildStrip(w, h, smoothMode, unit)
            local f = CreateFrame("Frame", nil, self.child)
            f:SetSize(w, h)
            f.segs, f.smoothMode = {}, smoothMode
            local asc = {}
            for _, s2 in ipairs(cbtGlobalDB[CBT_RAMPS[unit].bpKey]) do asc[#asc + 1] = s2 end
            table.sort(asc, function(a, b) return cbtT(a) < cbtT(b) end)
            local maxT = CBT_UNITS[unit].maxT or math.max(12, cbtT(asc[#asc]) + 2)
            for k = 1, #asc do
                local lo = cbtT(asc[k])
                local hi = (k < #asc) and cbtT(asc[k + 1]) or maxT
                if hi > lo then
                    local tex = f:CreateTexture(nil, "ARTWORK")
                    tex:SetColorTexture(1, 1, 1, 1)
                    f.segs[#f.segs + 1] = { tex = tex, from = asc[k], to = asc[k + 1], lo = lo, hi = hi }
                end
            end
            local function place(width)
                width = (width and width > 0) and width or w
                for _, seg in ipairs(f.segs) do
                    seg.tex:ClearAllPoints()
                    seg.tex:SetPoint("TOPLEFT", f, "TOPLEFT", (seg.lo / maxT) * width, 0)
                    seg.tex:SetSize(((seg.hi - seg.lo) / maxT) * width, h)
                end
            end
            place(w)
            f:SetScript("OnSizeChanged", function(_, width) place(width) end)
            strips[#strips + 1] = f
            return f
        end
        local function RefreshPreview()
            for _, f in ipairs(strips) do
                local sm = f.smoothMode and (cbtGlobalDB.durationTextColorSmooth ~= false)
                for _, seg in ipairs(f.segs) do







                    local a = seg.from.color or { r = 1, g = 1, b = 1 }
                    local b = (sm and seg.to and seg.to.color) or a
                    seg.tex:SetColorTexture(1, 1, 1, 1)
                    seg.tex:SetGradient("HORIZONTAL",
                        CreateColor(a.r or 1, a.g or 1, a.b or 1, 1),
                        CreateColor(b.r or 1, b.g or 1, b.b or 1, 1))
                end
            end
        end



        cbtGroup:AddWidget(BuildStrip(previewW, stripH, false, editUnit), 24)
        RefreshPreview()








        local desc = cbtSorted(true)
        for i = 1, #desc do
            local bp = desc[i]
            if type(bp.color) ~= "table" then bp.color = { r = 1, g = 1, b = 1 } end
            local t = cbtT(bp)
            local above = (i > 1) and cbtT(desc[i - 1]) or nil
            local rangeLabel
            if i == 1 then
                rangeLabel = format(scale.above, t)
            elseif t == 0 then
                rangeLabel = format(scale.under, above or 0)
            else
                rangeLabel = format(scale.range, t, above or t)
            end

            local row = CreateFrame("Frame", nil, self.child)
            row:SetSize(previewW, 24)

            local chip = GUI:CreateColorPicker(self.child, "", bp, "color", false, function()
                RefreshPreview()
                ScheduleColorApply()
            end, nil, false)
            chip:SetParent(row)
            chip:SetSize(52, 24)
            chip:SetPoint("LEFT", row, "LEFT", 0, 0)

            local cap = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            cap:SetPoint("LEFT", chip, "RIGHT", 8, 0)
            cap:SetText(rangeLabel)
            cap:SetTextColor(0.85, 0.85, 0.85)
            cap:SetWordWrap(false)
            cap:SetJustifyH("LEFT")



            if t ~= 0 then
                local lowerBound = (i < #desc) and (cbtT(desc[i + 1]) + 1) or 1


                local upperBound = (i > 1) and (cbtT(desc[i - 1]) - 1) or scale.capT

                local eb
                local function commitTo(nt)
                    nt = math.floor(tonumber(nt) or cbtT(bp))
                    nt = math.max(lowerBound, math.min(upperBound, nt))
                    if nt == cbtT(bp) then
                        if eb then eb:SetText(tostring(cbtT(bp))) end
                        return
                    end
                    bp.threshold = nt
                    ApplyColorByTime()
                    if pageColors and pageColors.Refresh then pageColors:Refresh() end
                end



                local rightAnchor, rightPoint, rightOff = row, "RIGHT", -2
                if #bps > 2 then



                    local remBtn = GUI:CreateCloseButton(row, {
                        size = 20,
                        onClick = function()
                            for idx, s in ipairs(bps) do
                                if s == bp then table.remove(bps, idx) break end
                            end
                            ApplyColorByTime()
                            if pageColors and pageColors.Refresh then pageColors:Refresh() end
                        end,
                    })
                    remBtn:SetPoint("RIGHT", row, "RIGHT", -2, 0)
                    rightAnchor, rightPoint, rightOff = remBtn, "LEFT", -6
                end

                local plus = CreateFrame("Button", nil, row, "BackdropTemplate")
                GUI:StyleButton(plus, { width = 22, height = 20, icon = { texture = iconPath .. "add.png", size = 12, color = { r = 0.85, g = 0.85, b = 0.85 } } })
                plus:SetPoint("RIGHT", rightAnchor, rightPoint, rightOff, 0)
                plus:SetScript("OnClick", function() commitTo(cbtT(bp) + 1) end)

                eb = CreateFrame("EditBox", nil, row)
                GUI:StyleEditBox(eb)
                eb:SetSize(42, 20)
                eb:SetPoint("RIGHT", plus, "LEFT", -4, 0)
                eb:SetAutoFocus(false)
                eb:SetNumeric(true)
                eb:SetMaxLetters(4)
                eb:SetJustifyH("CENTER")
                eb:SetText(tostring(t))
                eb:SetCursorPosition(0)
                eb:SetScript("OnEnterPressed", function(self)
                    local text = self:GetText()
                    self:ClearFocus()
                    commitTo(text)
                end)
                eb:SetScript("OnEscapePressed", function(self)
                    self:SetText(tostring(cbtT(bp)))
                    self:ClearFocus()
                end)
                eb:SetScript("OnEditFocusLost", function(self)
                    self:SetText(tostring(cbtT(bp)))
                end)

                local minus = CreateFrame("Button", nil, row, "BackdropTemplate")
                GUI:StyleButton(minus, { width = 22, height = 20, icon = { texture = iconPath .. "remove.png", size = 12, color = { r = 0.85, g = 0.85, b = 0.85 } } })
                minus:SetPoint("RIGHT", eb, "LEFT", -4, 0)
                minus:SetScript("OnClick", function() commitTo(cbtT(bp) - 1) end)



                eb:HookScript("OnEnter", function() GUI:ShowTooltip(eb, { title = L["Starts at"] }) end)
                eb:HookScript("OnLeave", function() GUI:HideTooltip() end)
                cap:SetPoint("RIGHT", minus, "LEFT", -6, 0)
            else
                cap:SetPoint("RIGHT", row, "RIGHT", -6, 0)
            end
            cbtGroup:AddWidget(row, 28)
        end



        local stopBtnRow = CreateFrame("Frame", nil, self.child)
        stopBtnRow:SetSize(260, 24)
        local addStopBtn = CreateFrame("Button", nil, stopBtnRow, "BackdropTemplate")
        GUI:StyleButton(addStopBtn, { width = 127, height = 24, text = L["Add Color Stop"] })
        addStopBtn:SetPoint("LEFT", stopBtnRow, "LEFT", 0, 0)
        addStopBtn:SetScript("OnClick", function()

            local a2 = cbtSorted(false)
            local mx = scale.maxT or math.max(12, cbtT(a2[#a2]) + 2)
            local bestT, bestGap = nil, -1
            for k = 1, #a2 do
                local lo = cbtT(a2[k])
                local hi = (k < #a2) and cbtT(a2[k + 1]) or mx
                local mid = math.floor((lo + hi) / 2)
                if (hi - lo) > bestGap and mid > lo and mid < hi then
                    bestGap = hi - lo
                    bestT = mid
                end
            end
            if bestT then bps[#bps + 1] = { threshold = bestT, color = { r = 1, g = 1, b = 1 } } end
            ApplyColorByTime()
            if pageColors and pageColors.Refresh then pageColors:Refresh() end
        end)

        local resetStopsBtn = CreateFrame("Button", nil, stopBtnRow, "BackdropTemplate")
        GUI:StyleButton(resetStopsBtn, { width = 127, height = 24, text = L["Reset to Default"] })
        resetStopsBtn:SetPoint("RIGHT", stopBtnRow, "RIGHT", 0, 0)
        resetStopsBtn:SetScript("OnClick", function()
            wipe(bps)
            for _, dv in ipairs(DF.GlobalDefaults[bpKey]) do
                bps[#bps + 1] = { threshold = dv.threshold, color = { r = dv.color.r, g = dv.color.g, b = dv.color.b } }
            end
            ApplyColorByTime()
            if pageColors and pageColors.Refresh then pageColors:Refresh() end
        end)
        cbtGroup:AddWidget(stopBtnRow, 30)





        cbtGroup:AddWidget(GUI:CreateExpiringSubheader(self.child, L["How this renders"]), 26)





        local textRow = CreateFrame("Frame", nil, self.child)
        textRow:SetSize(260, 22)
        local textLbl = textRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        textLbl:SetPoint("LEFT", 0, 0)
        textLbl:SetText(L["Duration Text"])
        textLbl:SetTextColor(0.85, 0.85, 0.85)
        local textUnitNow = (cbtGlobalDB.durationTextColorScale == "SECONDS") and "SECONDS" or "PERCENT"
        local textStrip = BuildStrip(108, 14, true, textUnitNow)
        textStrip:SetParent(textRow)
        textStrip:SetPoint("LEFT", textRow, "LEFT", 88, 0)
        local textUnit = GUI:CreateSegmentToggle(self.child, {
            { value = "SECONDS", label = L["s"], tooltip = L["Seconds"] },
            { value = "PERCENT", label = L["%"], tooltip = L["Percent"] },
        }, cbtGlobalDB, "durationTextColorScale", function()
            ApplyColorByTime()
            if pageColors and pageColors.Refresh then pageColors:Refresh() end
        end, { segmentWidth = 26, height = 18 })
        textUnit:SetParent(textRow)
        textUnit:SetPoint("RIGHT", textRow, "RIGHT", 0, 0)
        cbtGroup:AddWidget(textRow, 26)





        cbtGroup:AddWidget(GUI:CreateCheckbox(self.child, L["Blend Colors Smoothly"], cbtGlobalDB,
            "durationTextColorSmooth", function()
                ApplyColorByTime()
                RefreshPreview()
            end), 30)




        cbtGroup:AddWidget(GUI:CreateNote(self.child, L["Shared by all duration text."],
            { width = 260 }))



        local borderRow = CreateFrame("Frame", nil, self.child)
        borderRow:SetSize(260, 22)
        local borderLbl = borderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        borderLbl:SetPoint("LEFT", 0, 0)
        borderLbl:SetText(L["Border & Tint"])
        borderLbl:SetTextColor(0.85, 0.85, 0.85)
        local borderStrip = BuildStrip(108, 14, false, editUnit)
        borderStrip:SetParent(borderRow)
        borderStrip:SetPoint("LEFT", borderRow, "LEFT", 88, 0)
        local borderTag = borderRow:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        borderTag:SetPoint("RIGHT", borderRow, "RIGHT", -2, 0)
        borderTag:SetText(L["steps"])
        borderTag:SetTextColor(0.55, 0.55, 0.55)
        cbtGroup:AddWidget(borderRow, 26)
        cbtGroup:AddWidget(GUI:CreateNote(self.child,
            L["Set per indicator. Can't blend colors — always steps."],
            { width = 260 }))

        RefreshPreview()
        CloseSection(cbtGroup)
        end

        BuildSection()
    end)




    CreateCategory("bars", L["Bars"])
    

    local pageHealthBar = CreateSubTab("bars", "bars_health", L["Health Bar"])
    BuildPage(pageHealthBar, function(self, db, Add, AddSpace, AddSyncPoint)

        Add(CreateCopyButton(self.child, {"healthColor", "healthOrientation", "healthTexture", "classColor", "smoothBars", "background", "missingHealth", "reducedMaxHealth"}, L["Health Bar"], "bars_health"), 25, 2)





























        local tools = GUI:CreatePopoutPageTools(self)




        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end







        local colorModes = { CLASS= L["Class Color"], CUSTOM= L["Custom Color"], PERCENT= L["Health Gradient"] }



        if type(self.extraHealthColorModes) == "table" then
            for k, v in pairs(self.extraHealthColorModes) do colorModes[k] = v end
        end
        local orientOptions = {
            HORIZONTAL= L["Left to Right"], HORIZONTAL_INV= L["Right to Left"],
            VERTICAL= L["Bottom to Top"], VERTICAL_INV= L["Top to Bottom"],
        }
        local bgModes = { CUSTOM= L["Custom Color"], CLASS= L["Class Color"] }
        local bgFillModes = { BACKGROUND= L["Background Only"], MISSING_HEALTH= L["Missing Health Only"], BOTH= L["Both"] }
        local missingHealthColorModes = { CUSTOM= L["Custom Color"], CLASS= L["Class Color"], PERCENT= L["Health Gradient"] }
        local reducedBlendOpts = { BLEND = L["Blend"], ADD = L["Add"], MOD = L["Modulate"] }





        local function TextureName(path)
            local name = DF.GetTextureNameFromPath and DF:GetTextureNameFromPath(path)
            if type(name) == "string" and name ~= "" then return name end
            return nil
        end









        local function BuildHealthColorGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateDropdown(parent, L["Color Mode"], colorModes, db, "healthColorMode", function()
                tools2.refreshStates()
                DF:UpdateColorCurve()

                DF:RefreshAllVisibleFrames()
            end), 55)

            local classAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Health Bar Alpha"], 0, 1, 0.05, db, "classColorAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)

            classAlpha.hideOn = function(d)
                return d.healthColorMode ~= "CLASS" and d.healthColorMode ~= "PERCENT" and d.healthColorMode ~= "HAPPINESS"
            end

            local customColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Custom Health Color"], db, "healthColor", true, nil, function() DF:LightweightUpdateHealthColor() end, true), 35)
            customColor.hideOn = function(d) return d.healthColorMode ~= "CUSTOM" end




            if type(self.extraHealthColorModes) == "table" and DF.db and type(DF.db.reactionColors) == "table" then
                for _, rc in ipairs({ { "hostile", L["Hostile"] }, { "neutral", L["Neutral"] },
                                      { "friendly", L["Friendly"] }, { "tapped", L["Tapped"] } }) do
                    local swatch = group:AddWidget(GUI:CreateColorPicker(parent, rc[2], DF.db.reactionColors, rc[1],
                        false, nil, function() DF:RefreshAllVisibleFrames() end, true), 35)
                    swatch.hideOn = function(d)
                        local modes = DF.StandaloneHealthColorModes
                        return not (modes and d and modes[d.healthColorMode])
                    end
                end
            end
        end





        local function HealthColorSummary(d)
            if not d then return "" end
            local parts = {}
            local mode = colorModes[d.healthColorMode]
            if mode then parts[#parts + 1] = mode end
            if d.healthColorMode ~= "CUSTOM" then
                local a = tonumber(d.classColorAlpha)
                if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            end
            return table.concat(parts, " \194\183 ")
        end


        local function BuildHealthTextureGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateTextureDropdown(parent, L["Texture"], db, "healthTexture",
                function() DF:UpdateAllFrames() tools2.refreshStates() end), 55)
            GUI:AddBarTileControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "health",
                { refreshStates = tools2.refreshStates })
            group:AddWidget(GUI:CreateDropdown(parent, L["Fill Direction"], orientOptions, db, "healthOrientation", function() DF:UpdateAllFrames() end), 55)
            group:AddWidget(GUI:CreateCheckbox(parent, L["Smooth Bar Animation"], db, "smoothBars", function() DF:UpdateAllFrames() end), 30)

            GUI:AddTextureLayerControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "health",
                { baseSize = false, refreshStates = tools2.refreshStates })
        end




        local function HealthTextureSummary(d)
            if not d then return "" end
            local parts = {}
            local name = TextureName(d.healthTexture)
            if name then parts[#parts + 1] = name end
            if d.healthOrientation and d.healthOrientation ~= "HORIZONTAL" then
                local dir = orientOptions[d.healthOrientation]
                if dir then parts[#parts + 1] = dir end
            end
            return table.concat(parts, " \194\183 ")
        end

































        local function BuildGradientStopBox(prefix, hideOn)
        local listKey = prefix .. "Stops"






        local gradGroup = OpenSection((prefix == "healthColor") and L["Health Gradient"] or L["Missing Health Gradient"],
                (prefix == "healthColor") and "health_gradient" or "health_missinggradient",
                1, nil, nil, hideOn)
        local gradInner = GUI:GroupInnerWidth(gradGroup)


        local gradIconPath = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"






        local function GradDefaults()
            local d = (db == DF.db.raid) and DF.RaidDefaults or DF.PartyDefaults
            return DF:DeepCopy(d[listKey])
        end

        local function GradStops()
            local s = db[listKey]
            if type(s) ~= "table" or #s < 2 then





                s = DF.LegacyStopsFor and DF:LegacyStopsFor(db, prefix)
                db[listKey] = s or GradDefaults()
                s = db[listKey]
            end
            table.sort(s, function(a, b)
                return (tonumber(a.threshold) or 0) < (tonumber(b.threshold) or 0)
            end)
            return s
        end

        local gradBar = GUI:CreateGradientBar(self.child, gradInner, 18, db, prefix)
        gradGroup:AddWidget(gradBar, 24)



        local function GradRepaint() if gradBar.UpdatePreview then gradBar.UpdatePreview() end end
        local function GradApply()
            GradRepaint()
            DF:UpdateColorCurve()
            DF:RefreshAllVisibleFrames()
        end





        local function GradRebuild()
            GradApply()
            local pg = self or pageHealthBar
            if pg and pg.Refresh then pg:Refresh() end
        end

        do
            local stops = GradStops()
            for i, stop in ipairs(stops) do
                local row = CreateFrame("Frame", nil, self.child)
                row:SetSize(gradInner, 24)










                local chip = GUI:CreateColorPicker(self.child, "", stop, "color", false,
                    GradRepaint, GradApply, true)
                chip:SetParent(row)
                chip:SetSize(52, 24)
                chip:SetPoint("LEFT", row, "LEFT", 0, 0)

                local classBtn = CreateFrame("Button", nil, row, "BackdropTemplate")
                classBtn:SetSize(20, 24)
                classBtn:SetPoint("LEFT", chip, "RIGHT", 0, 0)
                GUI:CreateElementBackdrop(classBtn, {
                    fill        = true,
                    outline     = true,
                    bgColor     = { 0.14, 0.14, 0.14, 1 },
                    borderColor = { 0.23, 0.23, 0.23, 1 },
                })



                local _, rowClass = UnitClass("player")
                local rowCC = rowClass and DF:GetClassColor(rowClass)
                local classTex = classBtn:CreateTexture(nil, "ARTWORK")
                classTex:SetPoint("TOPLEFT", 3, -3)
                classTex:SetPoint("BOTTOMRIGHT", -3, 3)
                classTex:SetColorTexture((rowCC and rowCC.r) or 0.6, (rowCC and rowCC.g) or 0.6,
                                         (rowCC and rowCC.b) or 0.6, 1)

                local function PaintClassPair()
                    local on = stop.useClass and true or false



                    chip:SetAlpha(on and 0.35 or 1)
                    classTex:SetAlpha(on and 1 or 0.25)
                end
                PaintClassPair()

                classBtn:SetScript("OnClick", function()
                    stop.useClass = not stop.useClass
                    PaintClassPair()
                    GradApply()
                end)
                classBtn:HookScript("OnEnter", function()
                    GUI:ShowTooltip(classBtn, { title = L["Use Class Color"],
                        lines = { L["Color this stop by each unit's own class."] } })
                end)
                classBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)

                local cap = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                cap:SetPoint("LEFT", classBtn, "RIGHT", 8, 0)
                cap:SetText(format("%d%%", math.floor(tonumber(stop.threshold) or 0)))
                cap:SetTextColor(0.85, 0.85, 0.85)
                cap:SetWordWrap(false)
                cap:SetJustifyH("LEFT")




                local isEnd = (i == 1) or (i == #stops)
                local rightAnchor, rightPoint, rightOff = row, "RIGHT", -2

                if not isEnd then
                    local remBtn = GUI:CreateCloseButton(row, {
                        size = 20,
                        onClick = function()
                            for idx, s in ipairs(db[listKey]) do
                                if s == stop then table.remove(db[listKey], idx) break end
                            end
                            GradRebuild()
                        end,



                        tooltip = L["Remove this stop"],
                    })
                    remBtn:SetPoint("RIGHT", row, "RIGHT", -2, 0)
                    rightAnchor, rightPoint, rightOff = remBtn, "LEFT", -4
                end

                if not isEnd then
                    local cur = math.floor(tonumber(stop.threshold) or 0)
                    local lower = math.floor(tonumber(stops[i - 1].threshold) or 0) + 1
                    local upper = math.floor(tonumber(stops[i + 1].threshold) or 100) - 1
                    local eb
                    local function commitTo(nt)
                        nt = math.floor(tonumber(nt) or cur)
                        nt = math.max(lower, math.min(upper, nt))
                        if nt == cur then


                            if eb then eb:SetText(tostring(cur)) end
                            return
                        end
                        stop.threshold = nt
                        GradRebuild()
                    end

                    local plus = CreateFrame("Button", nil, row, "BackdropTemplate")
                    GUI:StyleButton(plus, { width = 22, height = 20, icon = { texture = gradIconPath .. "add.png", size = 12, color = { r = 0.85, g = 0.85, b = 0.85 } } })
                    plus:SetPoint("RIGHT", rightAnchor, rightPoint, rightOff, 0)
                    plus:SetScript("OnClick", function() commitTo(cur + 1) end)





                    eb = CreateFrame("EditBox", nil, row)
                    GUI:StyleEditBox(eb)
                    eb:SetSize(38, 20)
                    eb:SetPoint("RIGHT", plus, "LEFT", -4, 0)
                    eb:SetAutoFocus(false)
                    eb:SetNumeric(true)
                    eb:SetMaxLetters(3)
                    eb:SetJustifyH("CENTER")
                    eb:SetText(tostring(cur))
                    eb:SetCursorPosition(0)







                    eb:SetScript("OnEnterPressed", function(s)
                        s:ClearFocus()
                    end)
                    eb:SetScript("OnEscapePressed", function(s)
                        s:SetText(tostring(cur))
                        s:ClearFocus()
                    end)



                    eb:SetScript("OnEditFocusLost", function(s) commitTo(s:GetText()) end)
                    eb:HookScript("OnEnter", function()
                        GUI:ShowTooltip(eb, { title = L["Starts at"] })
                    end)
                    eb:HookScript("OnLeave", function() GUI:HideTooltip() end)

                    local minus = CreateFrame("Button", nil, row, "BackdropTemplate")
                    GUI:StyleButton(minus, { width = 22, height = 20, icon = { texture = gradIconPath .. "remove.png", size = 12, color = { r = 0.85, g = 0.85, b = 0.85 } } })
                    minus:SetPoint("RIGHT", eb, "LEFT", -4, 0)
                    minus:SetScript("OnClick", function() commitTo(cur - 1) end)

                    cap:SetPoint("RIGHT", minus, "LEFT", -6, 0)
                else
                    cap:SetPoint("RIGHT", row, "RIGHT", -6, 0)
                end

                gradGroup:AddWidget(row, 28)
            end
















            local footer = CreateFrame("Frame", nil, self.child)
            footer:SetSize(gradInner, 24)

            local addBtn = CreateFrame("Button", nil, footer, "BackdropTemplate")


            GUI:StyleButton(addBtn, { width = 100, height = 22, text = L["Add Color Stop"], fitText = true })
            addBtn:SetPoint("LEFT", footer, "LEFT", 0, 0)
            addBtn:SetScript("OnClick", function()
                local s = GradStops()
                local bestGap, bestAt = -1, nil
                for i = 1, #s - 1 do
                    local a = math.floor(tonumber(s[i].threshold) or 0)
                    local b = math.floor(tonumber(s[i + 1].threshold) or 0)
                    if (b - a) > bestGap then bestGap, bestAt = b - a, math.floor((a + b) / 2) end
                end
                if not bestAt or bestGap < 2 then return end
                local c = DF:GetHealthGradientColor(bestAt / 100, db, nil, prefix)
                table.insert(s, { threshold = bestAt,
                                  color = { r = c.r, g = c.g, b = c.b, a = 1 },
                                  useClass = false })
                GradRebuild()
            end)

            local resetBtn = CreateFrame("Button", nil, footer, "BackdropTemplate")
            GUI:StyleButton(resetBtn, { width = 100, height = 22, text = L["Reset"], fitText = true })
            resetBtn:SetPoint("LEFT", addBtn, "RIGHT", 6, 0)
            resetBtn:SetScript("OnClick", function()
                db[listKey] = GradDefaults()
                GradRebuild()
            end)

            gradGroup:AddWidget(footer, 28)
        end

        gradGroup.hideOn = hideOn
        CloseSection(gradGroup)
        end


        local function BuildHealthBackgroundGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            group:AddWidget(GUI:CreateDropdown(parent, L["Background Mode"], bgModes, db, "backgroundColorMode", function()
                tools2.refreshStates()
                DF:LightweightUpdateBackgroundColor()
            end), 55)

            local bgTextureOptions = DF:GetTextureList(true)
            group:AddWidget(GUI:CreateTextureDropdown(parent, L["Background Texture"], db, "backgroundTexture", function()
                DF:LightweightUpdateBackgroundColor()
            end, bgTextureOptions), 55)

            local bgColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Background Color"], db, "backgroundColor", true, nil, function() DF:LightweightUpdateBackgroundColor() end, true), 35)
            bgColor.hideOn = function(d) return d.backgroundColorMode ~= "CUSTOM" end

            local bgClassAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Background Alpha"], 0, 1, 0.05, db, "backgroundClassAlpha", nil, function() DF:LightweightUpdateBackgroundColor() end, true), 55)
            bgClassAlpha.hideOn = function(d) return d.backgroundColorMode ~= "CLASS" end
        end



        local function HealthBackgroundSummary(d)
            if not d then return "" end
            local parts = {}
            local mode = bgModes[d.backgroundColorMode]
            if mode then parts[#parts + 1] = mode end
            local name = TextureName(d.backgroundTexture)
            if name then parts[#parts + 1] = name end
            return table.concat(parts, " \194\183 ")
        end










        local function HealthGradientHiddenOn(d) return d.healthColorMode ~= "PERCENT" end



        Add(tools.SectionControls(self.child), 24, "both")


        Add(GUI:CreateHeader(self.child, L["Appearance"]), 40, "both")


        local band = OpenSection(L["Color"], "health_color", 1, HealthColorSummary, nil, nil,
            BuildHealthColorGroup)
        BuildHealthColorGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)

        local band = OpenSection(L["Texture"], "health_texture", 2, HealthTextureSummary, nil, nil,
            BuildHealthTextureGroup)
        BuildHealthTextureGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        BuildGradientStopBox("healthColor", HealthGradientHiddenOn)

        local band = OpenSection(L["Background"], "health_background", 2, HealthBackgroundSummary, nil, nil,
            BuildHealthBackgroundGroup)
        BuildHealthBackgroundGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        local function BuildMissingHealthGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            local bgFillMode = group:AddWidget(GUI:CreateDropdown(parent, L["Background Fill"], bgFillModes, db, "backgroundMode", function()
                tools2.refreshStates()
                DF:UpdateAllFrames()
            end), 55)
            bgFillMode.tooltip = L["Background Only: Normal solid background\nMissing Health Only: Shows colored bar where health is missing\nBoth: Shows both"]

            local missingHealthTextureOptions = DF:GetTextureList(false)
            local missingHealthTexture = group:AddWidget(GUI:CreateTextureDropdown(parent, L["Missing Health Texture"], db, "missingHealthTexture", function()
                DF:UpdateAllFrames()
            end, missingHealthTextureOptions), 55)
            missingHealthTexture.hideOn = function(d) return d.backgroundMode == "BACKGROUND" end

            local missingHealthColorMode = group:AddWidget(GUI:CreateDropdown(parent, L["Color Mode"], missingHealthColorModes, db, "missingHealthColorMode", function()
                tools2.refreshStates()
                DF:UpdateColorCurve()
                DF:UpdateAllFrames()
            end), 55)
            missingHealthColorMode.hideOn = function(d) return d.backgroundMode == "BACKGROUND" end

            local missingHealthColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Missing Health Color"], db, "missingHealthColor", true, nil, function() DF:UpdateAllFrames() end, true), 35)
            missingHealthColor.hideOn = function(d) return d.backgroundMode == "BACKGROUND" or d.missingHealthColorMode ~= "CUSTOM" end

            local missingHealthClassAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Class Color Alpha"], 0, 1, 0.05, db, "missingHealthClassAlpha", nil, function() DF:UpdateAllFrames() end, true), 55)
            missingHealthClassAlpha.hideOn = function(d) return d.backgroundMode == "BACKGROUND" or d.missingHealthColorMode ~= "CLASS" end

            local missingHealthGradientAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Gradient Color Alpha"], 0, 1, 0.05, db, "missingHealthGradientAlpha", nil, function() DF:RefreshAllVisibleFrames() end, true), 55)
            missingHealthGradientAlpha.hideOn = function(d) return d.backgroundMode == "BACKGROUND" or d.missingHealthColorMode ~= "PERCENT" end
        end





        local function MissingHealthSummary(d)
            if not d then return "" end
            local parts = {}
            local fill = bgFillModes[d.backgroundMode]
            if fill then parts[#parts + 1] = fill end
            if d.backgroundMode ~= "BACKGROUND" then
                local mode = missingHealthColorModes[d.missingHealthColorMode]
                if mode then parts[#parts + 1] = mode end
            end
            return table.concat(parts, " \194\183 ")
        end








        local function MissingGradientHiddenOn(d)
            return d.backgroundMode == "BACKGROUND" or d.missingHealthColorMode ~= "PERCENT"
        end





        local band = OpenSection(L["Missing Health"], "health_missing", 1, MissingHealthSummary, nil, nil,
            BuildMissingHealthGroup)
        BuildMissingHealthGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        BuildGradientStopBox("missingHealthColor", MissingGradientHiddenOn)







        local function BuildReducedMaxHealthGroup(tools2)
            local group, parent = tools2.group, tools2.parent


            if not tools2.hoistToggle then
                local reducedEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable"], db, "reducedMaxHealthEnabled", function() tools2.refreshStates() DF:UpdateAllFrames() end), 30)
                reducedEnable.keepEnabled = true
            end
            group.disableChildrenOn = function(d) return not d.reducedMaxHealthEnabled end

            group:AddWidget(GUI:WithTooltip(GUI:CreateCheckbox(parent, L["Clip Health Bar"], db, "reducedMaxHealthClipHealthBar", function() DF:UpdateAllFrames() end), L["Shortens the health bar so it stops where the reduced section begins, instead of drawing the reduced section over the end of it."]), 30)
            group:AddWidget(GUI:CreateTextureDropdown(parent, L["Texture"], db, "reducedMaxHealthTexture", function() DF:UpdateAllFrames() tools2.refreshStates() end), 55)
            GUI:AddBarTileControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "reducedMaxHealth",
                { baseSize = true, refreshStates = tools2.refreshStates })
            group:AddWidget(GUI:CreateColorPicker(parent, L["Bar Color"], db, "reducedMaxHealthColor", true, nil, function() DF:LightweightUpdateReducedMaxHealthColor() end, true), 35)
            group:AddWidget(GUI:WithTooltip(GUI:CreateDropdown(parent, L["Blend Mode"], reducedBlendOpts, db, "reducedMaxHealthBlendMode", function() DF:UpdateAllFrames() end), L["How the reduced section's colour mixes with what is under it. Blend draws the colour as picked, Add brightens it into a glow, and Modulate darkens what is underneath."]), 55)

            GUI:AddTextureLayerControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "reducedMaxHealth",
                { baseSize = true, refreshStates = tools2.refreshStates })
        end




        local function ReducedMaxHealthSummary(d)
            if not d then return "" end
            local parts = {}
            local name = TextureName(d.reducedMaxHealthTexture)
            if name then parts[#parts + 1] = name end
            if d.reducedMaxHealthBlendMode and d.reducedMaxHealthBlendMode ~= "BLEND" then
                local blend = reducedBlendOpts[d.reducedMaxHealthBlendMode]
                if blend then parts[#parts + 1] = blend end
            end
            return table.concat(parts, " \194\183 ")
        end




        Add(GUI:CreateHeader(self.child, L["Reduced Max Health"]), 40, 1)
        local band = OpenSection(L["Settings"], "health_reduced", 1, ReducedMaxHealthSummary, nil, nil,
            BuildReducedMaxHealthGroup)
        BuildReducedMaxHealthGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "general_frame", label = L["Frame"]},
            {pageId = "bars_absorbs", label = L["Absorbs"]},
        }), 30, "both")
    end)
    

    local pageResource = CreateSubTab("bars", "bars_resource", L["Resource Bar"])
    BuildPage(pageResource, function(self, db, Add, AddSpace, AddSyncPoint)
        Add(CreateCopyButton(self.child, {"resourceBar"}, L["Resource Bar"], "bars_resource"), 25, 2)

























        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end









        local function ResourceOffRow(d) return not (d or db).resourceBarEnabled end










        local RB_CLASS_LIST = {
            { token = "WARRIOR",      name = L["Warrior"] },
            { token = "PALADIN",      name = L["Paladin"] },
            { token = "HUNTER",       name = L["Hunter"] },
            { token = "ROGUE",        name = L["Rogue"] },
            { token = "PRIEST",       name = L["Priest"] },
            { token = "DEATHKNIGHT",  name = L["Death Knight"] },
            { token = "SHAMAN",       name = L["Shaman"] },
            { token = "MAGE",         name = L["Mage"] },
            { token = "WARLOCK",      name = L["Warlock"] },
            { token = "MONK",         name = L["Monk"] },
            { token = "DRUID",        name = L["Druid"] },
            { token = "DEMONHUNTER",  name = L["Demon Hunter"] },
            { token = "EVOKER",       name = L["Evoker"] },
        }

        local anchorOptions = {
            TOP= L["Top"], BOTTOM= L["Bottom"], LEFT= L["Left"], RIGHT= L["Right"], CENTER= L["Center"],
            TOPLEFT= L["Top Left"], TOPRIGHT= L["Top Right"], BOTTOMLEFT= L["Bottom Left"], BOTTOMRIGHT= L["Bottom Right"],
        }



        local placementOptions = {
            OVER = L["On Top of Health Bar"], BOTTOM = L["Below Health Bar"], TOP = L["Above Health Bar"],
            LEFT = L["Left of Health Bar"], RIGHT = L["Right of Health Bar"],
            _order = { "OVER", "BOTTOM", "TOP", "LEFT", "RIGHT" },
        }




        local orientOptions = { HORIZONTAL = L["Horizontal"], VERTICAL = L["Vertical"] }


        local RESOURCE_COLOR_MODES = {
            POWER_TYPE = L["Power Type"], CLASS = L["Class"], CUSTOM = L["Custom"],
            _order = { "POWER_TYPE", "CLASS", "CUSTOM" },
        }





        local function TextureName(path)
            local name = DF.GetTextureNameFromPath and DF:GetTextureNameFromPath(path)
            if type(name) == "string" and name ~= "" then return name end
            return nil
        end





        local function BuildResourceSettingsGroup(tools2)
            local group, parent = tools2.group, tools2.parent




            if not tools2.hoistToggle then
                local resourceBarEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Resource Bar"], db, "resourceBarEnabled", function()
                    DF:UpdateAllPowerEventRegistration()
                    DF:UpdateAllFrames()
                    tools2.refreshStates()
                end), 30)
                resourceBarEnable.keepEnabled = true
            end
            group.disableChildrenOn = function(d) return not d.resourceBarEnabled end

            group:AddWidget(GUI:CreateCheckbox(parent, L["Healers"], db, "resourceBarShowHealer", function() DF:UpdateAllFrames() end), 30)
            group:AddWidget(GUI:CreateCheckbox(parent, L["Tanks"], db, "resourceBarShowTank", function() DF:UpdateAllFrames() end), 30)
            group:AddWidget(GUI:CreateCheckbox(parent, L["DPS"], db, "resourceBarShowDPS", function() DF:UpdateAllFrames() end), 30)
            local showInSolo = group:AddWidget(GUI:CreateCheckbox(parent, L["Show in Solo Mode"], db, "resourceBarShowInSoloMode", function() DF:UpdateAllFrames() end), 30)
            showInSolo.hideOn = function() return GUI.SelectedMode == "raid" end









            local function PowerSpecOptions()
                local key = DF:GetBarPowerSpecKey()
                local class = key == DF.BAR_POWER_FOREVER_KEY and "DRUID" or DF.BAR_POWER_SPECS[key]
                local matchLabel = L["Match Form"]
                if class == "PRIEST" then
                    matchLabel = _G.INSANITY or L["Insanity"]
                elseif class == "SHAMAN" then
                    matchLabel = _G.MAELSTROM or L["Maelstrom"]
                end
                return { MATCH = matchLabel, MANA = _G.MANA or L["Mana"], _order = { "MATCH", "MANA" } }
            end
            local powerSpec = group:AddWidget(GUI:CreateDropdown(parent, L["Power Type"], PowerSpecOptions(), nil, nil,
                function() DF:UpdateAllFrames() end,
                function()
                    local key = DF:GetBarPowerSpecKey()
                    local t = db.resourceBarPowerBySpec
                    return (key ~= nil and type(t) == "table" and t[key] == "MANA") and "MANA" or "MATCH"
                end,
                function(value)
                    local key = DF:GetBarPowerSpecKey()
                    if key == nil then return end
                    if type(db.resourceBarPowerBySpec) ~= "table" then db.resourceBarPowerBySpec = {} end
                    db.resourceBarPowerBySpec[key] = (value == "MANA") and "MANA" or nil
                end), 55)
            powerSpec.tooltip = L["Saved for your current specialization. Match Form follows your form: Energy in Cat Form, Rage in Bear Form. Mana keeps the bar on mana in every form."]
            local ufUnit = rawget(self, "dfUFUnit")
            powerSpec.hideOn = function()
                if ufUnit and ufUnit ~= "player" then return true end
                return DF:GetBarPowerSpecKey() == nil
            end
            powerSpec.refreshContent = function(w)
                if w.RebuildOptions then w:RebuildOptions(PowerSpecOptions()) end
            end
            if DF.WatchBarPowerSpec then DF:WatchBarPowerSpec(powerSpec, tools2.refreshStates) end





            local function ManaStripHidden()
                return ufUnit ~= nil and ufUnit ~= "player"
            end
            local function ManaStripOff(d) return not d.resourceBarManaStripEnabled end
            local manaStrip = group:AddWidget(GUI:CreateCheckbox(parent, L["Show Mana in Forms"], db, "resourceBarManaStripEnabled", function()
                DF:UpdateAllFrames()
                tools2.refreshStates()
            end), 30)
            manaStrip.tooltip = L["Adds a thin mana bar to your own power bar while it shows another power: druid forms, Shadow, Elemental or a vehicle. Only on the frame that shows you."]
            manaStrip.hideOn = ManaStripHidden
            local manaStripHeight = group:AddWidget(GUI:CreateSlider(parent, L["Height"], 1, 10, 1, db, "resourceBarManaStripHeight", nil, function() DF:LightweightUpdatePowerBarSize() end, true), 55)
            manaStripHeight.hideOn = ManaStripHidden
            manaStripHeight.disableOn = ManaStripOff
            local manaStripPosition = group:AddWidget(GUI:CreateDropdown(parent, L["Position"],
                { ABOVE = L["Above"], BELOW = L["Below"], _order = { "ABOVE", "BELOW" } },
                db, "resourceBarManaStripPosition", function() DF:UpdateAllFrames() end), 55)
            manaStripPosition.tooltip = L["Which side of the power bar the mana bar sits on. On a bar that runs up and down, Above is its left side and Below its right."]
            manaStripPosition.hideOn = ManaStripHidden
            manaStripPosition.disableOn = ManaStripOff
        end




        local function ResourceSettingsSummary(d)
            if not d then return "" end
            local parts = {}
            if d.resourceBarShowHealer then parts[#parts + 1] = L["Healers"] end
            if d.resourceBarShowTank   then parts[#parts + 1] = L["Tanks"] end
            if d.resourceBarShowDPS    then parts[#parts + 1] = L["DPS"] end
            return table.concat(parts, " \194\183 ")
        end


        local function ResourceSettingsCardSummary(d)
            if d and not d.resourceBarEnabled then return L["Off"] end
            return ResourceSettingsSummary(d)
        end


        local function BuildResourceClassFilterGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group.disableChildrenOn = function(d) return not d.resourceBarEnabled end

            if not db.resourceBarClassFilter then
                db.resourceBarClassFilter = {}
                for _, info in ipairs(RB_CLASS_LIST) do
                    db.resourceBarClassFilter[info.token] = true
                end
            end

            for _, info in ipairs(RB_CLASS_LIST) do
                group:AddWidget(
                    GUI:CreateCheckbox(parent, info.name, db.resourceBarClassFilter, info.token, function()
                        DF:UpdateAllFrames()
                    end), 25
                )
            end
        end





        local function ResourceClassFilterSummary(d)
            local filter = d and d.resourceBarClassFilter
            local on = 0
            for _, info in ipairs(RB_CLASS_LIST) do
                if type(filter) ~= "table" or filter[info.token] ~= false then on = on + 1 end
            end
            return format("%d/%d", on, #RB_CLASS_LIST)
        end









        local function StripOn(d) return DF:GetResourceBarRoomEdge(d) ~= nil end


        local function LengthVertical(d)
            local edge = DF:GetResourceBarRoomEdge(d)
            if edge then return edge == "LEFT" or edge == "RIGHT" end
            return d.resourceBarOrientation == "VERTICAL"
        end



















        local function BuildResourceSizeGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group.disableChildrenOn = function(d) return not d.resourceBarEnabled end

            local rbMatch = group:AddWidget(GUI:CreateCheckbox(parent, L["Match Health Bar Width"], db, "resourceBarMatchWidth", function()



                tools2.refreshStates()
                tools.ReflowMounted()
                DF:UpdateAllFrames()
            end), 30)








            rbMatch.tooltip = L["Keeps the resource bar exactly as long as the health bar, following the frame when it resizes. The matched size slider greys out while this is on; Thickness stays yours. Because the bar is pinned by its ends, the Anchor only takes effect along the other axis."]
            rbMatch.refreshContent = function(w, d)
                if w.label then
                    w.label:SetText(LengthVertical(d)
                        and L["Match Health Bar Height"] or L["Match Health Bar Width"])
                end
            end










            local rbAdjust = group:AddWidget(GUI:CreateCheckbox(parent, L["Adjust For Frame Border"], db, "resourceBarMatchAdjustFrameBorder", function() DF:UpdateAllFrames() end), 30)
            rbAdjust.tooltip = L["Keeps the bar inside the frame border. Leave off to keep the bar as long as the health bar, overlapping the frame border where the two meet."]
            rbAdjust.hideOn = function(d) return not (d.resourceBarMatchWidth or StripOn(d)) end


            rbAdjust.disableOn = function(d) return DF:BarsInsideFrameBorder(d) end
            rbAdjust.disableReason = function(d)
                return DF:BarsInsideFrameBorder(d)
                    and L["Keep Health Bar Inside Border is on (Frame page), so the resource bar keeps inside the border too"]
                    or nil
            end

            local widthSlider = group:AddWidget(GUI:CreateSlider(parent, L["Width"], 10, 200, 1, db, "resourceBarWidth", nil, function() DF:LightweightUpdatePowerBarSize() end, true), 55)
            widthSlider.disableOn = function(d) return d.resourceBarMatchWidth end
            widthSlider.refreshContent = function(w, d)
                if w.label then
                    w.label:SetText(LengthVertical(d) and L["Height"] or L["Width"])
                end
            end
            group:AddWidget(GUI:CreateSlider(parent, L["Thickness"], 1, 20, 1, db, "resourceBarHeight", nil, function() DF:LightweightUpdatePowerBarSize() end, true), 55)
        end






        local function ResourceSizeSummary(d)
            if not d then return "" end
            local vertical = LengthVertical(d)
            local parts = {}
            if d.resourceBarMatchWidth then
                parts[#parts + 1] = vertical and L["Match Health Bar Height"] or L["Match Health Bar Width"]
            else
                parts[#parts + 1] = format("%s %d", vertical and L["Height"] or L["Width"],
                                           math.floor(tonumber(d.resourceBarWidth) or 0))
            end
            parts[#parts + 1] = format("%s %d", L["Thickness"], math.floor(tonumber(d.resourceBarHeight) or 0))
            return table.concat(parts, " \194\183 ")
        end



        local function BuildResourcePositionGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group.disableChildrenOn = function(d) return not d.resourceBarEnabled end

            local placement = group:AddWidget(GUI:CreateDropdown(parent, L["Placement"], placementOptions, db, "resourceBarPlacement", function()
                tools2.refreshStates()
                tools.ReflowMounted()
                DF:UpdateAllFrames()
            end), 55)
            placement.tooltip = L["On Top of Health Bar draws the resource bar over the health bar, wherever Anchor and the offsets put it. The other choices run it along that side of the frame and shorten the health bar to make room, so the health bar can't show through when the frame fades. Frames that don't show a resource bar keep the whole health bar."]

            placement.disableOn = function(d) return d.resourceBarDetached and true or false end
            placement.disableReason = function(d)
                return d.resourceBarDetached and format(L["Turn off %s to change this"], L["Detach"]) or nil
            end

            local anchor = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorOptions, db, "resourceBarAnchor", function() DF:UpdateAllFrames() end), 55)


            anchor.tooltip = L["Where the bar sits on the frame. Along a side (Placement), only the Anchor's part along that side counts, and only for a bar shorter than the side: left, centre or right on a top or bottom side; top, middle or bottom on a left or right side."]
            anchor.disableOn = function(d) return StripOn(d) and d.resourceBarMatchWidth end
            anchor.disableReason = function(d)
                return (StripOn(d) and d.resourceBarMatchWidth)
                    and L["The bar runs the whole side while it matches the health bar"] or nil
            end


            local offX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "resourceBarX", nil, function() DF:LightweightUpdatePowerBarPosition() end, true), 55)
            offX.hideOn = StripOn
            local offY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "resourceBarY", nil, function() DF:LightweightUpdatePowerBarPosition() end, true), 55)
            offY.hideOn = StripOn
            local function NotStrip(d) return not StripOn(d) end
            local stripX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "resourceBarStripX", nil, function() DF:LightweightUpdatePowerBarPosition() end, true), 55)
            stripX.hideOn = NotStrip
            local stripY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "resourceBarStripY", nil, function() DF:LightweightUpdatePowerBarPosition() end, true), 55)
            stripY.hideOn = NotStrip
        end






        local function BuildResourcePositionCardGroup(tools2)
            BuildResourcePositionGroup(tools2)

            local level = tools2.group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(tools2.parent, L["Frame Level"], 0, 100, 1, db, "resourceBarFrameLevel", nil, function() DF:LightweightUpdateResourceBarFrameLevel() end, true)), 55)
            level.hideOn = StripOn
            local stripLevel = tools2.group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(tools2.parent, L["Frame Level"], 0, 100, 1, db, "resourceBarStripFrameLevel", nil, function() DF:LightweightUpdateResourceBarFrameLevel() end, true)), 55)
            stripLevel.hideOn = function(d) return not StripOn(d) end
        end






        local function ResourcePositionSummary(d)
            if not d then return "" end
            local strip = StripOn(d)
            local parts = {}
            if strip then parts[#parts + 1] = placementOptions[d.resourceBarPlacement] end
            local anchor = anchorOptions[d.resourceBarAnchor]
            if anchor and not (strip and d.resourceBarMatchWidth) then parts[#parts + 1] = anchor end
            local x = math.floor(tonumber(d[strip and "resourceBarStripX" or "resourceBarX"]) or 0)
            local y = math.floor(tonumber(d[strip and "resourceBarStripY" or "resourceBarY"]) or 0)
            if x ~= 0 or y ~= 0 then parts[#parts + 1] = format("%d, %d", x, y) end
            return table.concat(parts, " \194\183 ")
        end

















        local function OrientationChanged(tools2)
            tools2.refreshStates()
            tools.ReflowMounted()
        end

        local function BuildResourceAppearanceGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group.disableChildrenOn = function(d) return not d.resourceBarEnabled end

            group:AddWidget(GUI:CreateTextureDropdown(parent, L["Texture"], db, "resourceBarTexture", function() DF:UpdateAllFrames() tools2.refreshStates() end), 55)
            GUI:AddBarTileControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "resourceBar",
                { refreshStates = tools2.refreshStates })

            group:AddWidget(GUI:CreateDropdown(parent, L["Orientation"], orientOptions, db, "resourceBarOrientation", function()


                OrientationChanged(tools2)
                DF:UpdateAllFrames()
            end), 55)
            group:AddWidget(GUI:CreateCheckbox(parent, L["Reverse Fill Direction"], db, "resourceBarReverseFill", function() DF:UpdateAllFrames() end), 30)

            group:AddWidget(GUI:CreateCheckbox(parent, L["Smooth Bar Animation"], db, "resourceBarSmooth", function() DF:UpdateAllFrames() end), 30)

            GUI:AddTextureLayerControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "resourceBar",
                { baseSize = false, refreshStates = tools2.refreshStates })
        end




        local function ResourceAppearanceSummary(d)
            if not d then return "" end
            local parts = {}
            local name = TextureName(d.resourceBarTexture)
            if name then parts[#parts + 1] = name end
            if d.resourceBarOrientation and d.resourceBarOrientation ~= "HORIZONTAL" then
                local o = orientOptions[d.resourceBarOrientation]
                if o then parts[#parts + 1] = o end
            end
            return table.concat(parts, " \194\183 ")
        end





        local function BuildResourceBackgroundGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group.disableChildrenOn = function(d) return not d.resourceBarEnabled end


            if not tools2.hoistToggle then
                group:AddWidget(GUI:CreateCheckbox(parent, L["Show Background"], db, "resourceBarBackgroundEnabled", function()
                    tools2.refreshStates()
                    DF:UpdateAllFrames()
                end), 30)
            end
            local bgColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Background Color"], db, "resourceBarBackgroundColor", true, nil, function() DF:LightweightUpdateResourceBarBackgroundColor() end, true), 35)
            bgColor.disableOn = function(d) return not d.resourceBarBackgroundEnabled end
        end
















        local function BuildResourceBorderGroup(tools2)
            GUI:CreateBorderControls(tools2.group, db, "resourceBar", {
                parent       = tools2.parent,
                include      = { alpha = true, inset = true, blendMode = true,
                                 gradient = true, shadow = true,
                                 classColor = true, roleColor = true },
                fullUpdate   = function() DF:LightweightUpdateResourceBarBorder() end,
                lightUpdate  = function() DF:LightweightUpdateResourceBarBorder() end,
                lightColors  = function() DF:LightweightUpdateResourceBarBorderColor() end,
                refreshStates = tools2.refreshStates,
                sizeMin = 1, sizeMax = 6, sizeStep = 1,
                noShowToggle = tools2.hoistToggle or nil,







                disableWhen  = ResourceOffRow,
            })
        end



        local function ApplyResourceBorder()
            DF:LightweightUpdateResourceBarBorder()
            DF:LightweightUpdateResourceBarBorderColor()
        end






        local function ResourceBorderSummary(d)
            if not d then return "" end
            local parts = {}
            local size = tonumber(d.resourceBarBorderSize)
            if size then parts[#parts + 1] = format("%dpx", math.floor(size)) end
            local style = d.resourceBarBorderStyle
            parts[#parts + 1] = (style == "GRADIENT" and L["Gradient"])
                             or (style == "TEXTURE" and L["Texture"])
                             or L["Solid"]
            local src = d.resourceBarBorderColorSource
            if style ~= "GRADIENT" then
                if src == "CLASS" then parts[#parts + 1] = L["Class"]
                elseif src == "ROLE" then parts[#parts + 1] = L["Role"] end
            end
            local c = d.resourceBarBorderColor
            local a = type(c) == "table" and tonumber(c.a) or nil
            if a and a < 1 then parts[#parts + 1] = format("%s %.2f", L["Alpha"], a) end
            return table.concat(parts, " \194\183 ")
        end






        local function BuildResourceColorsGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            group.disableChildrenOn = function(d) return not d.resourceBarEnabled end

            group:AddWidget(GUI:CreateLabel(parent, L["Customize resource bar colors per power type. Shared across party and raid frames."], 260), 40)
            local rbColorMode = group:AddWidget(GUI:CreateDropdown(parent, L["Color Mode"], RESOURCE_COLOR_MODES, db, "resourceBarColorMode", function()
                DF:RefreshAllVisibleFrames()
                tools2.refreshStates()
            end), 54)
            rbColorMode.fullRow = true
            rbColorMode.tooltip = L["Power Type gives each resource its own game colour — blue mana, yellow energy, red rage. Class colours every bar by the unit's class instead, and Custom uses one fixed colour for everyone."]


            local resourceCustomColor = GUI:CreateColorPicker(parent, L["Custom Color"], db, "resourceBarCustomColor", false, function() DF:RefreshAllVisibleFrames() end, function() DF:RefreshAllVisibleFrames() end, true)
            resourceCustomColor.hideOn = function() return (db.resourceBarColorMode or "POWER_TYPE") ~= "CUSTOM" end
            resourceCustomColor.fullRow = true
            group:AddWidget(resourceCustomColor, 30)






            local powerColorsDB = DF.db.powerColors
            if not powerColorsDB then
                DF.db.powerColors = {}
                powerColorsDB = DF.db.powerColors
            end






            local POWER_LIST = {
                { token = "MANA",         name = _G.MANA        or L["Mana"] },
                { token = "RAGE",         name = _G.RAGE        or L["Rage"] },
                { token = "FOCUS",        name = _G.FOCUS       or L["Focus"] },
                { token = "ENERGY",       name = _G.ENERGY      or L["Energy"] },
                { token = "RUNIC_POWER",  name = _G.RUNIC_POWER or L["Runic Power"] },
                { token = "INSANITY",     name = _G.INSANITY    or L["Insanity"] },
                { token = "FURY",         name = _G.FURY        or L["Fury"] },
                { token = "PAIN",         name = _G.PAIN        or L["Pain"] },
                { token = "LUNAR_POWER",  name = _G.LUNAR_POWER or L["Lunar Power"] },
                { token = "MAELSTROM",    name = _G.MAELSTROM   or L["Maelstrom"] },
            }

            for _, info in ipairs(POWER_LIST) do
                local token = info.token
                if not powerColorsDB[token] then
                    local default = PowerBarColor[token]
                    if default then
                        powerColorsDB[token] = { r = default.r, g = default.g, b = default.b, a = 1 }
                    end
                end
                group:AddWidget(GUI:CreateColorPicker(parent, info.name, powerColorsDB, token, false, function()
                    DF:RefreshAllVisibleFrames()
                end, function()
                    DF:RefreshAllVisibleFrames()
                end, true), 30)
            end

            local resetPowerBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            GUI:StyleButton(resetPowerBtn, { width = 260, height = 24, text = L["Reset All to Default"] })
            resetPowerBtn:SetScript("OnClick", function()
                for _, info in ipairs(POWER_LIST) do
                    local default = PowerBarColor[info.token]
                    if default then
                        powerColorsDB[info.token] = { r = default.r, g = default.g, b = default.b, a = 1 }
                    end
                end
                DF:RefreshAllVisibleFrames()








                if not tools2.popout then group:RefreshChildValues() end
                tools.ReflowMounted(true)
            end)
            group:AddWidget(resetPowerBtn, 30)
        end





        local function ResourceColorsSummary(d)
            if not d then return "" end
            return RESOURCE_COLOR_MODES[d.resourceBarColorMode] or ""
        end







        Add(tools.SectionControls(self.child), 24, "both")

        Add(GUI:CreateHeader(self.child, L["Content"]), 40, 1)



        local band = OpenSection(L["Settings"], "resource_settings", 1, ResourceSettingsCardSummary)
        BuildResourceSettingsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)



        local band = OpenSection(L["Class Filter"], "resource_classfilter", 1, ResourceClassFilterSummary, ResourceOffRow)
        BuildResourceClassFilterGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)

        Add(GUI:CreateHeader(self.child, L["Layout"]), 40, 1)

        local band = OpenSection(L["Size"], "resource_size", 1, ResourceSizeSummary, ResourceOffRow, nil,
            BuildResourceSizeGroup)
        BuildResourceSizeGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)



        local band = OpenSection(L["Position"], "resource_position", 1, ResourcePositionSummary, ResourceOffRow, nil,
            BuildResourcePositionCardGroup)
        BuildResourcePositionCardGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)




        local ufCards = rawget(self, "dfExtraCards")
        local detachedCard = type(ufCards) == "table" and ufCards.resource_detached
        if detachedCard then
            detachedCard({ OpenSection = OpenSection, CloseSection = CloseSection, db = db,
                           offRow = ResourceOffRow, col = 1 })
        end


        Add(GUI:CreateHeader(self.child, L["Appearance"]), 40, 2)
        local band = OpenSection(L["Bar Style"], "resource_appearance", 2, ResourceAppearanceSummary, ResourceOffRow, nil,
            BuildResourceAppearanceGroup)
        BuildResourceAppearanceGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)






        local function ResourceBackgroundSummary(d)
            local c = d and d.resourceBarBackgroundColor
            if type(c) ~= "table" then return "" end
            return format("%s %.2f", L["Alpha"], tonumber(c.a) or 1)
        end
        local band = OpenSection(L["Background"], "resource_background", 2, ResourceBackgroundSummary, ResourceOffRow, nil,
            BuildResourceBackgroundGroup, {
                db = db, key = "resourceBarBackgroundEnabled", label = L["Show Background"],
                disableOn = ResourceOffRow,
                onChanged = function()
                    self:RefreshStates()
                    DF:UpdateAllFrames()
                    tools.ReflowMounted()
                end,
            })
        BuildResourceBackgroundGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)






        local band = OpenSection(L["Border"], "resource_border", 2, ResourceBorderSummary, ResourceOffRow, nil,
            BuildResourceBorderGroup, {
                db = db, key = "resourceBarShowBorder", label = L["Show Border"],
                disableOn = ResourceOffRow,
                onChanged = function()
                    ApplyResourceBorder()
                    self:RefreshStates()
                    tools.ReflowMounted()
                end,
            })
        BuildResourceBorderGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
            hoistToggle = true,
        })
        CloseSection(band)


        local band = OpenSection(L["Resource Colors"], "resource_colors", 2, ResourceColorsSummary, ResourceOffRow, nil,
            BuildResourceColorsGroup)
        BuildResourceColorsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)
    end)
    

    local pageAbsorb = CreateSubTab("bars", "bars_absorb", L["Absorbs"])
    BuildPage(pageAbsorb, function(self, db, Add, AddSpace)
        Add(CreateCopyButton(self.child, {"absorbBar", "healAbsorb"}, L["Absorbs"], "bars_absorb"), 25, 2)
















        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end











        local modeOptions = {
            OVERLAY = L["Overlay on Health"],
            ATTACHED = L["Attached (overflows)"],
            ATTACHED_OVERFLOW = L["Attached (wraps back)"],
            FLOATING = L["Floating Bar"],
        }
        local healModeOptions = {
            OVERLAY = L["Overlay on Health"],
            ATTACHED = L["Attached (into health)"],
            FLOATING = L["Floating Bar"],
        }
        local orientOptions = { HORIZONTAL= L["Horizontal"], VERTICAL= L["Vertical"] }
        local anchorOptions = {
            TOP= L["Top"], BOTTOM= L["Bottom"], LEFT= L["Left"], RIGHT= L["Right"], CENTER= L["Center"],
            TOPLEFT= L["Top Left"], TOPRIGHT= L["Top Right"], BOTTOMLEFT= L["Bottom Left"], BOTTOMRIGHT= L["Bottom Right"],
        }





        local function TextureName(path)
            local name = DF.GetTextureNameFromPath and DF:GetTextureNameFromPath(path)
            if type(name) == "string" and name ~= "" then return name end
            return nil
        end












        local function BuildAbsorbShieldGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local function add(w, h) return group:AddWidget(w, h) end

            local absorbModeDropdown = add(GUI:CreateDropdown(parent, L["Display Mode"], modeOptions, db, "absorbBarMode", function()
                tools2.refreshStates()
                DF:UpdateAllFrames()
            end), 55, 1)
            absorbModeDropdown.tooltip = L["Overlay on Health: the whole shield is drawn over the health bar from its empty end.\nAttached (overflows): the shield fills the missing health and, with Overflow above 0, runs on past the end of the bar. Show Overshield Glow marks when it reaches the end.\nAttached (wraps back): the shield fills the missing health, and once it no longer fits the whole shield is drawn back over the health from the end of the bar.\nFloating Bar: a separate bar you place anywhere on the frame.\nOnly Attached (overflows) draws past the end of the bar."]


            local absorbBreakout = add(GUI:CreateSlider(parent, L["Overflow (%)"], 0, 100, 5, db, "absorbBarBreakout", nil, function() DF:UpdateAllFrames() end, true), 55, 1)
            absorbBreakout.hideOn = function(d) return d.absorbBarMode ~= "ATTACHED" end
            absorbBreakout.tooltip = L["How far the shield may run past the end of the health bar, as a share of the bar's length. 0 keeps it inside the bar."]

            local textureOptions = DF:GetTextureList()
            local stripeTextures = {
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft"]= "DF Stripes Soft",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft_Wide"]= "DF Stripes Soft Wide",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes"]= "DF Stripes",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Sparse"]= "DF Stripes Sparse",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Medium"]= "DF Stripes Medium",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Dense"]= "DF Stripes Dense",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Very_Dense"]= "DF Stripes Very Dense",
            }
            for path, name in pairs(stripeTextures) do
                if not textureOptions[path] then
                    textureOptions[path] = name
                end
            end
            add(GUI:CreateTextureDropdown(parent, L["Texture"], db, "absorbBarTexture", function() DF:UpdateAllFrames() tools2.refreshStates() end, textureOptions), 55, 1)
            GUI:AddBarTileControls(function(w, h) return add(w, h, 1) end, parent, db, "absorbBar",
                { baseSize = true, refreshStates = tools2.refreshStates })

            add(GUI:CreateColorPicker(parent, L["Bar Color"], db, "absorbBarColor", true, nil, function() DF:LightweightUpdateAbsorbBarColor() end, true), 35, 1)

            local blendOptions = { BLEND= L["Normal (BLEND)"], ADD= L["Additive (ADD)"] }
            add(GUI:WithTooltip(GUI:CreateDropdown(parent, L["Blend Mode"], blendOptions, db, "absorbBarBlendMode", function() DF:UpdateAllFrames() end), L["How the bar's colour mixes with the health bar under it. Normal draws the colour as picked. Additive brightens what it covers for a glowing look, and shows best over dark bars."]), 55, 1)

            local overlayRev = add(GUI:CreateCheckbox(parent, L["Reverse Overlay Fill"], db, "absorbBarOverlayReverse", function() DF:UpdateAllFrames() end), 25, 1)
            overlayRev.hideOn = function(d) return d.absorbBarMode ~= "OVERLAY" and d.absorbBarMode ~= "ATTACHED_OVERFLOW" end

            local absorbShowOvershield = add(GUI:CreateCheckbox(parent, L["Show Overshield Glow"], db, "absorbBarShowOvershield", function() DF:UpdateAllFrames() end), 25, 1)
            absorbShowOvershield.hideOn = function(d) return d.absorbBarMode ~= "ATTACHED" end
            absorbShowOvershield.tooltip = L["Shows a glow at the end of the health bar when the absorb is bigger than the missing health."]

            local absorbOvershieldStyleOptions = {
                SPARK = L["Spark"],
                LINE = L["Line"],
                GRADIENT = L["Gradient"],
                GLOW = L["Glow"],
            }


            local absorbOvershieldStyle = add(GUI:CreateDropdown(parent, L["Glow Style"], absorbOvershieldStyleOptions, db, "absorbBarOvershieldStyle", function() DF:UpdateAllFrames() end), 55, 1)
            absorbOvershieldStyle.hideOn = function(d) return d.absorbBarMode ~= "ATTACHED" end
            absorbOvershieldStyle.disableOn = function(d) return not d.absorbBarShowOvershield end

            local absorbOvershieldColor = add(GUI:CreateColorPicker(parent, L["Glow Color"], db, "absorbBarOvershieldColor", false, nil, function() DF:UpdateAllFrames() end), 35, 1)
            absorbOvershieldColor.hideOn = function(d) return d.absorbBarMode ~= "ATTACHED" end
            absorbOvershieldColor.disableOn = function(d) return not d.absorbBarShowOvershield end

            local absorbOvershieldAlpha = add(GUI:CreateSlider(parent, L["Glow Alpha"], 0.1, 1, 0.05, db, "absorbBarOvershieldAlpha", nil, function() DF:UpdateAllFrames() end, true), 55, 1)
            absorbOvershieldAlpha.hideOn = function(d) return d.absorbBarMode ~= "ATTACHED" end
            absorbOvershieldAlpha.disableOn = function(d) return not d.absorbBarShowOvershield end

            local absorbOvershieldReverse = add(GUI:CreateCheckbox(parent, L["Reverse Position"], db, "absorbBarOvershieldReverse", function() DF:UpdateAllFrames() end), 25, 1)
            absorbOvershieldReverse.hideOn = function(d) return d.absorbBarMode ~= "ATTACHED" end
            absorbOvershieldReverse.disableOn = function(d) return not d.absorbBarShowOvershield end
            absorbOvershieldReverse.tooltip = L["Moves the glow to the opposite side (no HP side instead of max HP side)."]


            local floatingHeader = add(GUI:CreateHeader(parent, L["Floating Bar Position"]), 45, 2)
            floatingHeader.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local orientDropdown = add(GUI:CreateDropdown(parent, L["Orientation"], orientOptions, db, "absorbBarOrientation", function() DF:UpdateAllFrames() end), 55, 1)
            orientDropdown.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local revFill = add(GUI:CreateCheckbox(parent, L["Reverse Fill"], db, "absorbBarReverse", function() DF:UpdateAllFrames() end), 25, 2)
            revFill.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local widthSlider = add(GUI:CreateSlider(parent, L["Width"], 10, 200, 1, db, "absorbBarWidth", nil, function() DF:LightweightUpdateAbsorbBar() end, true), 55, 1)
            widthSlider.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local heightSlider = add(GUI:CreateSlider(parent, L["Height"], 1, 30, 1, db, "absorbBarHeight", nil, function() DF:LightweightUpdateAbsorbBar() end, true), 55, 1)
            heightSlider.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local anchorDropdown = add(GUI:CreateDropdown(parent, L["Anchor"], anchorOptions, db, "absorbBarAnchor", function() DF:UpdateAllFrames() end), 55, 1)
            anchorDropdown.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local xSlider = add(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "absorbBarX", nil, function() DF:LightweightUpdateAbsorbBar() end, true), 55, 1)
            xSlider.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local ySlider = add(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "absorbBarY", nil, function() DF:LightweightUpdateAbsorbBar() end, true), 55, 1)
            ySlider.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local bgColorPicker = add(GUI:CreateColorPicker(parent, L["Background Color"], db, "absorbBarBackgroundColor", true, nil, function() DF:LightweightUpdateAbsorbBarColor() end, true), 35, 2)
            bgColorPicker.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            local levelSlider = add(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, db, "absorbBarFrameLevel", nil, function() DF:LightweightUpdateFrameLevel("absorb") end, true)), 55, 1)
            levelSlider.hideOn = function(d) return d.absorbBarMode ~= "FLOATING" end

            GUI:AddTextureLayerControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "absorbBar",
                { baseSize = true, refreshStates = tools2.refreshStates })
        end





        local function AbsorbShieldSummary(d)
            if not d then return "" end
            local parts = {}
            local mode = modeOptions[d.absorbBarMode]
            if mode then parts[#parts + 1] = mode end
            local name = TextureName(d.absorbBarTexture)
            if name then parts[#parts + 1] = name end
            return table.concat(parts, " \194\183 ")
        end



        Add(tools.SectionControls(self.child), 24, "both")

        local band = OpenSection(L["Absorb Shield"], "absorbs_shield", 1, AbsorbShieldSummary, nil, nil,
            BuildAbsorbShieldGroup)
        BuildAbsorbShieldGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)






        local function BuildHealAbsorbGroup(tools2)
            local group, parent = tools2.group, tools2.parent
            local function add(w, h) return group:AddWidget(w, h) end

            add(GUI:CreateLabel(parent, L["Shows effects that reduce incoming healing (like Necrotic stacks)."], 260), 25, 1)

            local healAbsorbModeDropdown = add(GUI:CreateDropdown(parent, L["Display Mode"], healModeOptions, db, "healAbsorbBarMode", function()
                tools2.refreshStates()
                DF:UpdateAllFrames()
            end), 55, 1)
            healAbsorbModeDropdown.tooltip = L["Overlay on Health: the heal absorb is drawn over the health bar from its start.\nAttached (into health): the heal absorb runs back from the end of the current health and never goes past zero.\nFloating Bar: a separate bar you place anywhere on the frame."]

            local healTextureOptions = DF:GetTextureList()
            local healStripeTextures = {
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft"]= "DF Stripes Soft",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Soft_Wide"]= "DF Stripes Soft Wide",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes"]= "DF Stripes",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Sparse"]= "DF Stripes Sparse",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Medium"]= "DF Stripes Medium",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Dense"]= "DF Stripes Dense",
                ["Interface\\AddOns\\DandersFrames\\Media\\DF_Stripes_Very_Dense"]= "DF Stripes Very Dense",
            }
            for path, name in pairs(healStripeTextures) do
                if not healTextureOptions[path] then
                    healTextureOptions[path] = name
                end
            end
            add(GUI:CreateTextureDropdown(parent, L["Texture"], db, "healAbsorbBarTexture", function() DF:UpdateAllFrames() tools2.refreshStates() end, healTextureOptions), 55, 1)
            GUI:AddBarTileControls(function(w, h) return add(w, h, 1) end, parent, db, "healAbsorbBar",
                { baseSize = true, refreshStates = tools2.refreshStates })

            add(GUI:CreateColorPicker(parent, L["Bar Color"], db, "healAbsorbBarColor", true, nil, function() DF:LightweightUpdateHealAbsorbBarColor() end, true), 35, 1)

            local healBlendOptions = { BLEND= L["Normal (BLEND)"], ADD= L["Additive (ADD)"] }
            add(GUI:WithTooltip(GUI:CreateDropdown(parent, L["Blend Mode"], healBlendOptions, db, "healAbsorbBarBlendMode", function() DF:UpdateAllFrames() end), L["How the bar's colour mixes with the health bar under it. Normal draws the colour as picked. Additive brightens what it covers for a glowing look, and shows best over dark bars."]), 55, 1)

            local healOverlayRev = add(GUI:CreateCheckbox(parent, L["Reverse Overlay Fill"], db, "healAbsorbBarOverlayReverse", function() DF:UpdateAllFrames() end), 25, 1)
            healOverlayRev.hideOn = function(d) return d.healAbsorbBarMode ~= "OVERLAY" end


            local healFloatingHeader = add(GUI:CreateHeader(parent, L["Floating Bar Position"]), 45, 2)
            healFloatingHeader.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healOrientDropdown = add(GUI:CreateDropdown(parent, L["Orientation"], orientOptions, db, "healAbsorbBarOrientation", function() DF:UpdateAllFrames() end), 55, 1)
            healOrientDropdown.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healRevFill = add(GUI:CreateCheckbox(parent, L["Reverse Fill"], db, "healAbsorbBarReverse", function() DF:UpdateAllFrames() end), 25, 2)
            healRevFill.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healWidthSlider = add(GUI:CreateSlider(parent, L["Width"], 10, 200, 1, db, "healAbsorbBarWidth", nil, function() DF:LightweightUpdateHealAbsorbBar() end, true), 55, 1)
            healWidthSlider.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healHeightSlider = add(GUI:CreateSlider(parent, L["Height"], 1, 30, 1, db, "healAbsorbBarHeight", nil, function() DF:LightweightUpdateHealAbsorbBar() end, true), 55, 1)
            healHeightSlider.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healAnchorDropdown = add(GUI:CreateDropdown(parent, L["Anchor"], anchorOptions, db, "healAbsorbBarAnchor", function() DF:UpdateAllFrames() end), 55, 1)
            healAnchorDropdown.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healXSlider = add(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "healAbsorbBarX", nil, function() DF:LightweightUpdateHealAbsorbBar() end, true), 55, 1)
            healXSlider.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healYSlider = add(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "healAbsorbBarY", nil, function() DF:LightweightUpdateHealAbsorbBar() end, true), 55, 1)
            healYSlider.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            local healBgColorPicker = add(GUI:CreateColorPicker(parent, L["Background Color"], db, "healAbsorbBarBackgroundColor", true, nil, function() DF:LightweightUpdateHealAbsorbBarColor() end, true), 35, 2)
            healBgColorPicker.hideOn = function(d) return d.healAbsorbBarMode ~= "FLOATING" end

            GUI:AddTextureLayerControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "healAbsorbBar",
                { baseSize = true, refreshStates = tools2.refreshStates })
        end



        local function HealAbsorbSummary(d)
            if not d then return "" end
            local parts = {}
            local mode = healModeOptions[d.healAbsorbBarMode]
            if mode then parts[#parts + 1] = mode end
            local name = TextureName(d.healAbsorbBarTexture)
            if name then parts[#parts + 1] = name end
            return table.concat(parts, " \194\183 ")
        end


        local band = OpenSection(L["Heal Absorb"], "absorbs_healabsorb", 2, HealAbsorbSummary, nil, nil,
            BuildHealAbsorbGroup)
        BuildHealAbsorbGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)

    end)
    

    local pageHealPrediction = CreateSubTab("bars", "bars_healpred", L["Heal Prediction"])
    BuildPage(pageHealPrediction, function(self, db, Add, AddSpace, AddSyncPoint)

        Add(CreateCopyButton(self.child, {"healPrediction"}, L["Heal Prediction"], "bars_healpred"), 25, 2)

























        local tools = GUI:CreatePopoutPageTools(self)



        local function OpenSection(label, key, col, summaryFn, dimFn, hideFn, builder, toggle)
            return tools.OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle,
                { twoTrack = true, quietLabels = true })
        end

        local function CloseSection(band)
            tools.CloseSection(Add, band)
        end



        local function HealPredOffRow(d) return not (d or db).healPredictionEnabled end
        local function HealPredFloatingHiddenOn(d) return d.healPredictionMode ~= "FLOATING" end






        local modeOptions = { OVERLAY= L["Attached to Health"], FLOATING= L["Floating Bar"] }
        local showModeOptions = {
            ALL = L["All Incoming"], MINE = L["My Heals"], OTHERS = L["Others' Heals"],
            SPLIT = L["Split (Mine + Others)"],
            _order = { "ALL", "MINE", "OTHERS", "SPLIT" },
        }
        local orientOptions = { HORIZONTAL= L["Horizontal"], VERTICAL= L["Vertical"] }
        local anchorOptions = {
            CENTER= L["Center"], TOP= L["Top"], BOTTOM= L["Bottom"], LEFT= L["Left"], RIGHT= L["Right"],
            TOPLEFT= L["Top Left"], TOPRIGHT= L["Top Right"], BOTTOMLEFT= L["Bottom Left"], BOTTOMRIGHT= L["Bottom Right"],
        }









        local function BuildHealPredictionSettingsGroup(tools2)
            local group, parent = tools2.group, tools2.parent


            if not tools2.hoistToggle then
                local hpEnable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable Heal Prediction"], db, "healPredictionEnabled", function()
                    tools2.refreshStates()
                    DF:UpdateAllFrames()
                end), 30)
                hpEnable.keepEnabled = true
            end

            local overhealCheckbox = group:AddWidget(GUI:CreateCheckbox(parent, L["Show Overheal"], db, "healPredictionShowOverheal", function() DF:UpdateAllFrames() end), 30)
            overhealCheckbox.disableOn = function(d) return not d.healPredictionEnabled end

            overhealCheckbox.hideOn = function(d) return d.healPredictionMode == "FLOATING" end
            overhealCheckbox.tooltip = L["When enabled, a spark at the end of the health bar shows when incoming heals would overheal."]

            local healBreakout = group:AddWidget(GUI:CreateSlider(parent, L["Overflow (%)"], 0, 100, 5, db, "healPredictionBreakout", nil, function() DF:UpdateAllFrames() end, true), 55)
            healBreakout.disableOn = function(d) return not d.healPredictionEnabled end
            healBreakout.hideOn = function(d) return d.healPredictionMode == "FLOATING" end
            healBreakout.tooltip = L["How far incoming heals may run past the end of the health bar, as a share of the bar's length. 0 keeps them inside the bar."]






            local modeDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Display Mode"], modeOptions, db, "healPredictionMode", function()
                tools2.refreshStates()
                DF:UpdateAllFrames()
            end), 55)
            modeDropdown.disableOn = function(d) return not d.healPredictionEnabled end

            local showModeDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Show Heals From"], showModeOptions, db, "healPredictionShowMode", function()



                tools2.refreshStates()
                DF:UpdateAllFrames()
            end), 55)
            showModeDropdown.disableOn = function(d) return not d.healPredictionEnabled end
            showModeDropdown.tooltip = L["Which incoming heals the bar shows: all sources, only yours, or only from others."]

            local textureOptions = DF:GetTextureList()
            local texDropdown = group:AddWidget(GUI:CreateTextureDropdown(parent, L["Texture"], db, "healPredictionTexture", function() DF:UpdateAllFrames() tools2.refreshStates() end, textureOptions), 55)
            texDropdown.disableOn = function(d) return not d.healPredictionEnabled end
            GUI:AddBarTileControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "healPrediction",
                { baseSize = true, refreshStates = tools2.refreshStates,
                  disableOn = HealPredOffRow })



            local myColor = group:AddWidget(GUI:CreateColorPicker(parent, L["My Heals Color"], db, "healPredictionMyColor", true, nil, function() DF:UpdateAllFrames() end, true), 35)
            myColor.disableOn = function(d) return not d.healPredictionEnabled end
            myColor.hideOn = function(d)
                return d.healPredictionShowMode ~= "SPLIT" and d.healPredictionShowMode ~= "MINE"
            end

            local othersColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Others' Heals Color"], db, "healPredictionOthersColor", true, nil, function() DF:UpdateAllFrames() end, true), 35)
            othersColor.disableOn = function(d) return not d.healPredictionEnabled end
            othersColor.hideOn = function(d)
                return d.healPredictionShowMode ~= "SPLIT" and d.healPredictionShowMode ~= "OTHERS"
            end

            local allColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Heal Prediction Color"], db, "healPredictionAllColor", true, nil, function() DF:UpdateAllFrames() end, true), 35)
            allColor.disableOn = function(d) return not d.healPredictionEnabled end
            allColor.hideOn = function(d) return d.healPredictionShowMode ~= "ALL" end

            local blendOptions = { BLEND= L["Normal (BLEND)"], ADD= L["Additive (ADD)"] }
            local blendDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Blend Mode"], blendOptions, db, "healPredictionBlendMode", function() DF:UpdateAllFrames() end), 55)
            blendDropdown.tooltip = L["How the bar's colour mixes with the health bar under it. Normal draws the colour as picked. Additive brightens what it covers for a glowing look, and shows best over dark bars."]
            blendDropdown.disableOn = function(d) return not d.healPredictionEnabled end

            GUI:AddTextureLayerControls(function(w, h) return group:AddWidget(w, h) end, parent, db, "healPrediction",
                { baseSize = true, refreshStates = tools2.refreshStates })
        end





        local function HealPredictionSettingsSummary(d)
            if not d then return "" end
            local parts = {}
            local mode = modeOptions[d.healPredictionMode]
            if mode then parts[#parts + 1] = mode end
            local from = showModeOptions[d.healPredictionShowMode]
            if from then parts[#parts + 1] = from end
            return table.concat(parts, " \194\183 ")
        end


        local function HealPredictionCardSummary(d)
            if d and not d.healPredictionEnabled then return L["Off"] end
            return HealPredictionSettingsSummary(d)
        end



        Add(tools.SectionControls(self.child), 24, "both")





        Add(GUI:CreateHeader(self.child, L["Content"]), 40, 1)
        local band = OpenSection(L["Settings"], "healpred_settings", 1, HealPredictionCardSummary, nil, nil,
            BuildHealPredictionSettingsGroup)
        BuildHealPredictionSettingsGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        local function BuildHealPredictionFloatingGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            local orientDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Orientation"], orientOptions, db, "healPredictionOrientation", function() DF:UpdateAllFrames() end), 55)
            orientDropdown.disableOn = function(d) return not d.healPredictionEnabled end

            local revFill = group:AddWidget(GUI:CreateCheckbox(parent, L["Reverse Fill"], db, "healPredictionReverse", function() DF:UpdateAllFrames() end), 30)
            revFill.disableOn = function(d) return not d.healPredictionEnabled end

            local widthSlider = group:AddWidget(GUI:CreateSlider(parent, L["Width"], 10, 200, 1, db, "healPredictionWidth", nil, function() DF:UpdateAllFrames() end, true), 55)
            widthSlider.disableOn = function(d) return not d.healPredictionEnabled end

            local heightSlider = group:AddWidget(GUI:CreateSlider(parent, L["Height"], 1, 30, 1, db, "healPredictionHeight", nil, function() DF:UpdateAllFrames() end, true), 55)
            heightSlider.disableOn = function(d) return not d.healPredictionEnabled end
        end





        local function HealPredictionFloatingSummary(d)
            if not d then return "" end
            local parts = {}
            if d.healPredictionOrientation and d.healPredictionOrientation ~= "HORIZONTAL" then
                local o = orientOptions[d.healPredictionOrientation]
                if o then parts[#parts + 1] = o end
            end
            parts[#parts + 1] = format("%s %d", L["Width"], math.floor(tonumber(d.healPredictionWidth) or 0))
            parts[#parts + 1] = format("%s %d", L["Height"], math.floor(tonumber(d.healPredictionHeight) or 0))
            return table.concat(parts, " \194\183 ")
        end





        local layoutHeader = GUI:CreateHeader(self.child, L["Layout"])
        layoutHeader.hideOn = HealPredFloatingHiddenOn
        Add(layoutHeader, 40, 2)
        local band = OpenSection(L["Floating Bar Position"], "healpred_floating", 2, HealPredictionFloatingSummary,
            HealPredOffRow, HealPredFloatingHiddenOn, BuildHealPredictionFloatingGroup)
        BuildHealPredictionFloatingGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)


        local function BuildHealPredictionAnchorGroup(tools2)
            local group, parent = tools2.group, tools2.parent

            local anchorDropdown = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorOptions, db, "healPredictionAnchor", function() DF:UpdateAllFrames() end), 55)
            anchorDropdown.disableOn = function(d) return not d.healPredictionEnabled end

            local xSlider = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -50, 50, 1, db, "healPredictionX", nil, function() DF:UpdateAllFrames() end, true), 55)
            xSlider.disableOn = function(d) return not d.healPredictionEnabled end

            local ySlider = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -50, 50, 1, db, "healPredictionY", nil, function() DF:UpdateAllFrames() end, true), 55)
            ySlider.disableOn = function(d) return not d.healPredictionEnabled end

            local bgColorPicker = group:AddWidget(GUI:CreateColorPicker(parent, L["Background Color"], db, "healPredictionBackgroundColor", true, nil, function() DF:UpdateAllFrames() end, true), 35)
            bgColorPicker.disableOn = function(d) return not d.healPredictionEnabled end





            local hpLevel = group:AddWidget(GUI:SetFrameLevelTooltip(GUI:CreateSlider(parent, L["Frame Level"], 0, 100, 1, db, "healPredictionFrameLevel", nil, function() DF:UpdateAllFrames() end, true)), 55)
            hpLevel.disableOn = function(d) return not d.healPredictionEnabled end
        end





        local function HealPredictionAnchorSummary(d)
            if not d then return "" end
            local parts = {}
            local anchor = anchorOptions[d.healPredictionAnchor]
            if anchor then parts[#parts + 1] = anchor end
            local x = math.floor(tonumber(d.healPredictionX) or 0)
            local y = math.floor(tonumber(d.healPredictionY) or 0)
            if x ~= 0 or y ~= 0 then parts[#parts + 1] = format("%d, %d", x, y) end
            return table.concat(parts, " \194\183 ")
        end



        local band = OpenSection(L["Floating Bar Anchor"], "healpred_anchor", 2, HealPredictionAnchorSummary,
            HealPredOffRow, HealPredFloatingHiddenOn, BuildHealPredictionAnchorGroup)
        BuildHealPredictionAnchorGroup({
            group = band, parent = self.child,
            refreshStates = function() self:RefreshStates() end,
        })
        CloseSection(band)
    end)
    



    CreateCategory("text", L["Text"])
    

    local pageTextDesigner = CreateSubTab("text", "text_designer", L["Text Designer"])





    if pageTextDesigner then pageTextDesigner.singleModeBuild = true end


    BuildPage(pageTextDesigner, function(self, db, Add, AddSpace, AddSyncPoint)
        if DF.BuildTextDesignerPage then
            DF.BuildTextDesignerPage(GUI, self, db, Add, AddSpace)
        end
    end)




    CreateCategory("auras", L["Auras"])














    if GUI.SetNavOrder then
        GUI:SetNavOrder("auras", {
            { caption = L["FILTERS"] },
            "auras_filterdesigner",
            { caption = L["DISPLAYS"] },
            "auras_buffs",
            "auras_debuffs",
            "auras_defensiveicon",
            "auras_missingbuffs",
            "auras_dispel",
            { caption = L["ADVANCED"] },
            "auras_auradesigner",
        })
    end













    local pageFilterDesigner = CreateSubTab("auras", "auras_filterdesigner", L["Filter Designer"])





    if pageFilterDesigner then pageFilterDesigner.singleModeBuild = true end
    BuildPage(pageFilterDesigner, function(self, db, Add, AddSpace, AddSyncPoint)






        if DF.IsPIHelperAvailable and DF.IsPIHelperAvailable()
            and DF.AuraDesigner and DF.AuraDesigner._priv
            and DF.AuraDesigner._priv.PIH_Sweep then
            DF.AuraDesigner._priv.PIH_Sweep()
        end











        Add(CreateCopyButton(self.child, {}, L["Filter Designer"], "auras_filterdesigner"), 0, 2)




        if DF.BuildFilterDesignerPage then
            DF.BuildFilterDesignerPage(GUI, self, db, Add, AddSpace)
        end
















        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateSeeAlso(self.child, {
            {pageId = "auras_buffs", label = L["Buff Bar"]},
            {pageId = "auras_debuffs", label = L["Debuff Bar"]},
            {pageId = "auras_defensiveicon", label = L["Defensive Icon"]},
            {pageId = "auras_auradesigner", label = L["Aura Designer"]},
        }), 30, "both")
    end)


    local pageAuraDesigner = CreateSubTab("auras", "auras_auradesigner", L["Aura Designer"])




    if pageAuraDesigner then pageAuraDesigner.singleModeBuild = true end


    BuildPage(pageAuraDesigner, function(self, db, Add, AddSpace, AddSyncPoint)
        if DF.BuildAuraDesignerPage then
            DF.BuildAuraDesignerPage(GUI, self, db, Add, AddSpace)
        end
    end)

















    local pageBuffs = CreateSubTab("auras", "auras_buffs", L["Buff Bar"])
    DF._SetupGUIPagesPart4(GUI, CreateCategory, CreateSubTab, BuildPage, L, AddColorsPageLink, CreateCopyButton, pagePinnedFrames, pageBuffs, pageIcons)
end





function DF:WatchBarPowerSpec(widget, refresh)
    if not (widget and type(refresh) == "function") then return end
    local watch = DF._barPowerSpecWatch
    if not watch then
        watch = { widgets = setmetatable({}, { __mode = "k" }) }
        DF._barPowerSpecWatch = watch
        local f = CreateFrame("Frame")
        f:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
        f:SetScript("OnEvent", function(_, _, unit)
            if unit and unit ~= "player" then return end
            if DF.InvalidateBarPowerSpec then DF:InvalidateBarPowerSpec() end
            if watch.pending then return end
            watch.pending = true

            C_Timer.After(0.2, function()
                watch.pending = false
                if DF.InvalidateBarPowerSpec then DF:InvalidateBarPowerSpec() end
                for w, fn in pairs(watch.widgets) do
                    local host = w.GetParent and w:GetParent()
                    if host and host:IsVisible() then pcall(fn) end
                end
            end)
        end)
    end
    watch.widgets[widget] = refresh
end
