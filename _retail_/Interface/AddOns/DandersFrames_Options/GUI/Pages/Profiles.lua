



local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L

local pairs, ipairs, type, tostring = pairs, ipairs, type, tostring
local format = string.format
local tinsert, tsort = table.insert, table.sort


















local function RefreshAfterRename()
    GUI:InvalidatePage("profiles_spec")
    GUI:InvalidatePage("profiles_importexport")
    local page = GUI.Pages and GUI.Pages.profiles_manage
    if page and page:IsShown() and page.Refresh then page:Refresh() end
end












local function Cards(self, Add)
    local tools = GUI:CreatePopoutPageTools(self)
    local K = {}
    function K.Open(label, key, col, kind, summaryFn, hideFn)
        return tools.OpenSection(Add, label, key, col, summaryFn, nil, hideFn, nil, nil, { kind = kind })
    end
    function K.Close(band) tools.CloseSection(Add, band) end
    function K.Header(label, col, hideOn)
        local h = GUI:CreateHeader(self.child, label)
        if hideOn then h.hideOn = hideOn end
        Add(h, 40, col)
        return h
    end
    return K
end






local function TintBanner(b, accentFn)
    local function Tint()
        local c = accentFn()
        if b.SetBackdropColor then b:SetBackdropColor(c.r, c.g, c.b, 0.09) end
        if b.SetBackdropBorderColor then b:SetBackdropBorderColor(c.r, c.g, c.b, 0.35) end
        if b.SetIconColor then b:SetIconColor(c.r, c.g, c.b) end
        local cc = GUI.Colors.textCaption or GUI.Colors.text
        if b.body then b.body:SetTextColor(cc.r, cc.g, cc.b) end
    end
    local base = b.UpdateTheme
    b.UpdateTheme = function()
        if base then base(b) end
        Tint()
    end
    Tint()
    return b
end


local function CreateSmallCheckbox(parent, label, initialChecked)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(100, 18)

    local cb = CreateFrame("CheckButton", nil, container, "BackdropTemplate")
    cb:SetPoint("LEFT", 0, 0)
    GUI:StyleCheckButton(cb, { size = 14, checkSize = 8, themeRoot = parent })

    local txt = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    txt:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    txt:SetText(label)
    txt:SetTextColor(0.85, 0.85, 0.85)
    cb.label = txt

    cb:SetChecked(initialChecked or false)

    container.checkbox = cb
    container.SetChecked = function(self, val) cb:SetChecked(val) end
    container.GetChecked = function(self) return cb:GetChecked() end
    container.Enable = function(self) cb:Enable(); container:SetAlpha(1) end
    container.Disable = function(self) cb:Disable(); container:SetAlpha(0.35) end

    return container
end

local function CreateSmallButton(parent, text, width)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    GUI:StyleButton(btn, { width = width, height = 20, text = text })
    btn.text = btn.Text
    return btn
end




local function CreateStatusLine(parent, width)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(width, 32)
    local fs = holder:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    fs:SetPoint("TOPLEFT", 0, -2)
    fs:SetPoint("TOPRIGHT", 0, -2)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    holder.Text = fs
    return holder
end

local function DimText(text)
    local c = GUI.Colors.textDim
    return format("|cff%02x%02x%02x%s|r", math.floor(c.r * 255), math.floor(c.g * 255), math.floor(c.b * 255), text)
end

local function ToneText(tone, text)
    return "|c" .. GUI:ToneHex(tone) .. text .. "|r"
end




local function BuildManage(self, db, Add, AddSpace, AddSyncPoint)
    local currentProfile = DF:GetCurrentProfile()
    local profiles = DF:GetProfiles()
    
    local K = Cards(self, Add)




    K.Header(L["Active"], "both")



    local listGroup = K.Open(L["Current Profile"], "profiles_manage_current", 1, "profile",
        function() return DF:GetCurrentProfile() or "" end)
    listGroup:AddWidget(GUI:CreateLabel(self.child, "|cff00ff00" .. currentProfile .. "|r", 240), 25)
    listGroup:AddWidget(GUI:CreateLabel(self.child, L["Available Profiles"], 240), 22)
    


    local maxListHeight = 180
    local contentHeight = #profiles * 28 + 10
    local listHeight = math.min(contentHeight, maxListHeight)
    local listContainer = CreateFrame("Frame", nil, self.child, "BackdropTemplate")
    local listWidth = GUI:GroupInnerWidth(listGroup)
    listContainer:SetSize(listWidth, listHeight)
    GUI:CreateElementBackdrop(listContainer, { bgColor = {0, 0, 0, 0.3}, borderColor = {0.3, 0.3, 0.3, 1} })
    listGroup:AddWidget(listContainer, listHeight + 5)
    

    local profileScroll = CreateFrame("ScrollFrame", nil, listContainer, "ScrollFrameTemplate")
    profileScroll:SetPoint("TOPLEFT", 2, -2)
    profileScroll:SetPoint("BOTTOMRIGHT", -22, 2)
    
    GUI.StyleScrollBar(profileScroll)






    local rightInset = 22
    if contentHeight <= maxListHeight and profileScroll.ScrollBar then
        profileScroll.ScrollBar:Hide()
        profileScroll:SetPoint("BOTTOMRIGHT", -4, 2)
        rightInset = 4
    end


    local profileScrollChild = CreateFrame("Frame", nil, profileScroll)
    profileScrollChild:SetSize(listWidth - 2 - rightInset, contentHeight)
    profileScroll:SetScrollChild(profileScrollChild)
    

    local py = -3
    for i, p in ipairs(profiles) do








        local btn = CreateFrame("Button", nil, profileScrollChild, "BackdropTemplate")
        btn:SetPoint("TOPLEFT", 2, py)
        btn:SetPoint("TOPRIGHT", -2, py)
        DF.GUI:StyleButton(btn, {
            height = 24,
            text = p, font = "DFFontHighlightSmall",
        })
        btn:SetActive(p == currentProfile)
        btn:SetScript("OnClick", function() 
            DF:SetProfile(p) 

            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
        end)
        py = py - 28
    end
    
    K.Close(listGroup)
    

    local createGroup = K.Open(L["Create New Profile"], "profiles_manage_create", 2, "profile")
    
    local input = GUI:CreateInput(self.child, L["Profile Name"], 240)
    createGroup:AddWidget(input, 50)
    

    local btnRow = CreateFrame("Frame", nil, self.child)
    btnRow:SetSize(240, 28)
    
    local createBtn = GUI:CreateButton(self.child, L["Create Empty"], 115, 24, function()
        local text = input.EditBox:GetText()
        if not text or text == "" then
            DF:Err("Please enter a profile name.")
            return
        end
        DF:SetProfile(text) 
        input.EditBox:SetText("")

        if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
    end)
    createBtn:SetParent(btnRow)
    createBtn:SetPoint("LEFT", 0, 0)
    
    local dupeBtn = GUI:CreateButton(self.child, L["Duplicate Current"], 115, 24, function()
        local text = input.EditBox:GetText()
        if not text or text == "" then
            DF:Err("Please enter a name for the duplicated profile.")
            return
        end
        if DF:DuplicateProfile(text) then
            input.EditBox:SetText("")

            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
        end
    end)
    dupeBtn:SetParent(btnRow)
    dupeBtn:SetPoint("LEFT", createBtn, "RIGHT", 10, 0)
    
    createGroup:AddWidget(btnRow, 32)
    K.Close(createGroup)




    AddSyncPoint()
    K.Header(L["Actions"], "both")

    local actionsGroup = K.Open(L["Profile Actions"], "profiles_manage_actions", 1, "settings")
    
    actionsGroup:AddWidget(GUI:CreateIconButton(self.child, "delete", L["Delete Current Profile"], 240, 26, function()
        local p = DF:GetCurrentProfile()
        if p == "Default" then
            DF:Err("Cannot delete Default profile.")
            return
        end
        DF:ShowPopupAlert({
            title   = L["Delete Profile"],
            message = format(L["Delete profile '%s'?\n\nThis cannot be undone."], p),
            buttons = {
                {
                    label = L["Delete"],
                    onClick = function()
                        DF:SetProfile("Default")
                        DF:DeleteProfile(p)
                        if GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                    end,
                },
                { label = L["Cancel"] },
            },
        })
    end, nil, "left"), 32)




    actionsGroup:AddWidget(GUI:CreateIconButton(self.child, "edit", L["Rename Current Profile"], 240, 26, function()
        local p = DF:GetCurrentProfile()
        if p == "Default" then
            DF:Err(L["The Default profile can't be renamed."])
            return
        end
        GUI:PromptName({
            title       = L["Rename Profile"],
            message     = format(L["Enter new name for '%s':"], p) .. "\n\n"
                .. L["Other characters using this profile switch to Default at their next login."],
            default     = p,
            acceptLabel = L["Rename"],
            onAccept    = function(name)
                if name == "" or name == p then return end
                if DF:RenameProfile(p, name) then RefreshAfterRename() end
            end,
        })
    end, nil, "left"), 32)

    actionsGroup:AddWidget(GUI:CreateIconButton(self.child, "refresh", L["Reset Profile to Defaults"], 240, 26, function()
        DF:ShowPopupAlert({
            title   = L["Reset Profile to Defaults"],
            message = L["Reset current profile to defaults?\nEverything in it goes back to how a new profile starts, including Party, Raid, colours and auto layouts."],
            buttons = {
                {
                    label = L["Reset"],
                    onClick = function()
                        DF:ResetFullProfile()

                        if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                    end,
                },
                { label = L["Cancel"] },
            },
        })
    end, nil, "left"), 32)
    
    K.Close(actionsGroup)
    

    local copyGroup = K.Open(L["Copy Settings"], "profiles_manage_copy", 2, "copy")
    copyGroup:AddWidget(GUI:CreateLabel(self.child, L["Copy all settings between Party and Raid modes."], 240), 25)
    

    local function ConfirmCopyProfile(src, dest, message)
        DF:ShowPopupAlert({
            title   = L["Copy Settings"],
            message = message,
            buttons = {
                {
                    label = L["Copy"],
                    onClick = function()
                        DF:CopyProfile(src, dest)

                        if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() elseif GUI.RefreshCurrentPage then GUI:RefreshCurrentPage() end
                    end,
                },
                { label = L["Cancel"] },
            },
        })
    end

    copyGroup:AddWidget(GUI:CreateIconButton(self.child, "chevron_right", L["Party to Raid"], 240, 26, function()
        ConfirmCopyProfile("party", "raid",
            L["Copy Party settings to Raid?\n\nThis will overwrite all Raid settings with your current Party settings."])
    end, nil, "left"), 32)

    copyGroup:AddWidget(GUI:CreateIconButton(self.child, "chevron_right", L["Raid to Party"], 240, 26, function()
        ConfirmCopyProfile("raid", "party",
            L["Copy Raid settings to Party?\n\nThis will overwrite all Party settings with your current Raid settings."])
    end, nil, "left"), 32)
    
    K.Close(copyGroup)
    

    AddSpace(GUI.Space.block, "both")
    Add(GUI:CreateSeeAlso(self.child, {
        {pageId = "profiles_spec", label = L["Spec & Character"]},
        {pageId = "profiles_importexport", label = L["Import/Export"]},
    }), 30, "both")
end






local function BuildSpec(self, db, Add, AddSpace, AddSyncPoint)
    local profiles = DF:GetProfiles()
    local K = Cards(self, Add)
    K.Header(L["Automatic"], "both")

    local charGroup = K.Open(L["Character"], "profiles_spec_character", 1, "character",
        function() return DF:GetCurrentProfile() or "" end)
    charGroup:AddWidget(GUI:CreateLabel(self.child,
        format(L["This character uses the profile: %s"], DF:GetCurrentProfile()), 240), nil)
    charGroup:AddWidget(GUI:CreateLabel(self.child,
        L["Everything on this page is saved for this character only."], 240), nil)
    K.Close(charGroup)


    local specGroup = K.Open(L["Auto-Switch by Spec"], "profiles_spec_auto", 2, "character", function()
        return (DandersFramesCharDB and DandersFramesCharDB.enableSpecSwitch) and L["On"] or L["Off"]
    end)
    

    if not DandersFramesCharDB then 
        DandersFramesCharDB = { enableSpecSwitch = false, specProfiles = {} } 
    end
    
    local specEnableCb = specGroup:AddWidget(GUI:CreateCheckbox(self.child, L["Enable Spec Auto-Switch"], DandersFramesCharDB, "enableSpecSwitch"), 30)
    specEnableCb.keepEnabled = true


    specGroup.disableChildrenOn = function() return not (DandersFramesCharDB and DandersFramesCharDB.enableSpecSwitch) end

    local numSpecs = GetNumSpecializations and GetNumSpecializations() or 0
    if numSpecs > 0 then

        local pList = { [""]= L["None"] }
        for _, p in ipairs(profiles) do 
            pList[p] = p 
        end
        
        if not DandersFramesCharDB.specProfiles then 
            DandersFramesCharDB.specProfiles = {} 
        end
        
        for i = 1, numSpecs do
            local _, name = C_SpecializationInfo.GetSpecializationInfo(i)
            if name then
                local specIdx = i




                specGroup:AddWidget(GUI:CreateDropdown(self.child, name, pList, nil, nil, nil,
                    function() return DandersFramesCharDB.specProfiles[specIdx] or "" end,
                    function(v) DandersFramesCharDB.specProfiles[specIdx] = (v ~= "" and v) or nil end), 55)
            end
        end
    else
        specGroup:AddWidget(GUI:CreateLabel(self.child, L["Specialization data not available."], 240), 25)
    end

    K.Close(specGroup)
end










local CLICKCAST_PANEL_H = 500

local function BuildClickCast(self, db, Add, AddSpace)

    local note = TintBanner(GUI:CreateInfoBanner(self.child, {
        tone = "info", notice = true, dismissKey = "profiles_clickcast_note",
        text = L["Click-cast profiles are saved per class and switch with your talent loadout. They are separate from the profiles on the Manage page."],
    }), function() return GUI.ProfilesAccentFor("profiles_clickcast") end)
    Add(note, note.layoutHeight or 44, "both")
    AddSpace(GUI.Space.block, "both")

    local K = Cards(self, Add)
    local band = K.Open(L["Click-Cast Profiles"], "profiles_clickcast_panel", "both", "clickcast")
    local CC = DF.ClickCast
    if not (CC and CC.db and CC.profilesPanel) then
        band:AddWidget(GUI:CreateLabel(self.child, L["Click casting is not available."]), nil)
        K.Close(band)
        return
    end

    local holder = CreateFrame("Frame", nil, self.child)
    holder:SetSize(400, CLICKCAST_PANEL_H)
    band:AddWidget(holder, CLICKCAST_PANEL_H)




    local function Adopt()
        local panel = CC.profilesPanel
        if not panel then return end
        if panel:GetParent() ~= holder then
            panel:SetParent(holder)
            panel:SetFrameLevel(holder:GetFrameLevel() + 1)
            panel:ClearAllPoints()
            panel:SetAllPoints(holder)
        end
        panel:Show()
        if CC.RefreshProfilesPanel then CC:RefreshProfilesPanel() end
    end
    holder:SetScript("OnShow", Adopt)
    Adopt()
    K.Close(band)
end















local function ImportErrorText(parsed)
    local err = parsed and parsed.err
    if err == "empty" then return L["Paste a string first."] end
    if err == "wizard" then return L["Setup wizard strings are no longer supported."] end
    if err == "unknown" then return L["That doesn't look like a DandersFrames string."] end
    if err == "unavailable" then
        if parsed.kind == "clickcast" then return L["Click casting is not available."] end
        return L["Import failed. Please try again or check for errors."]
    end
    if parsed.kind == "filter" then
        if err == "newer" then return L["This filter was exported by a newer version of DandersFrames."] end
        if err == "tooLarge" then return L["That filter string is too large."] end
        return L["That filter string is corrupt or incomplete."]
    end
    if parsed.kind == "clickcast" then return L["Failed to decode import data"] end


    return tostring(err)
end

local EXPORT_KINDS = { "profile", "clickcast", "filter" }

local function BuildImportExport(self, db, Add, AddSpace, AddSyncPoint)
    self.exportCheckboxes = {}
    self.importCheckboxes = {}
    self.exportFrameTypes = {party = true, raid = true}
    self.importFrameTypes = {party = true, raid = true}
    self.parsedImport = nil
    self.exportKind = self.exportKind or "profile"





    local categoryOrder = {}
    for cat in pairs(DF.ExportCategoryInfo) do
        if not DF.IsExportCategoryAvailable or DF:IsExportCategoryAvailable(cat) then
            tinsert(categoryOrder, cat)
        end
    end
    tsort(categoryOrder, function(a, b)
        return (DF.ExportCategoryInfo[a].order or 99) < (DF.ExportCategoryInfo[b].order or 99)
    end)



    local scopeBanner = GUI:CreateInfoBanner(self.child, {
        tone = "info", dismissKey = "importexport_scope",
        text = L["Profiles include both Party and Raid settings. Use the 'Export for' and 'Import for' checkboxes to choose which mode's settings are included."],
    })
    Add(scopeBanner, scopeBanner.layoutHeight or 44, "both")

    local K = Cards(self, Add)




    K.Header(L["Import"], "both")
    local importGroup = K.Open(L["Import String"], "profiles_ie_import", 1, "import")
    importGroup:AddWidget(GUI:CreateLabel(self.child,
        L["Paste any DandersFrames string: a profile, a click-cast profile or a filter."], 240), nil)

    local importArea = GUI:CreateTextArea(self.child, { width = 240, height = 80 })
    self.importEditBox = importArea.EditBox
    importGroup:AddWidget(importArea, 85)

    local status = CreateStatusLine(self.child, 240)
    local function SetStatus(text) status.Text:SetText(text or "") end
    SetStatus(DimText(L["Paste string above, then Parse"]))


    local function ResetProfileOptions()
        if self.importNameEdit then self.importNameEdit:SetText(L["Imported Profile"]) end
        if self.createNewProfileCheck then self.createNewProfileCheck:Disable(); self.createNewProfileCheck:SetChecked(true) end
        for _, cb in pairs(self.importCheckboxes) do cb:SetChecked(false); cb:Disable() end
        if self.importPartyCheck then self.importPartyCheck:Disable(); self.importPartyCheck:SetChecked(false) end
        if self.importRaidCheck then self.importRaidCheck:Disable(); self.importRaidCheck:SetChecked(false) end
    end


    importGroup:AddWidget(GUI:CreateButton(self.child, L["Parse String"], 240, 26, function()
        if not self.importEditBox then return end
        local parsed = DF.ImportRouter.Parse(self.importEditBox:GetText())
        self.parsedImport = parsed
        ResetProfileOptions()
        if not parsed.ok then
            local msg = ImportErrorText(parsed)
            SetStatus(ToneText("danger", msg))
            DF:Err(msg)
            self:RefreshStates()
            return
        end

        if parsed.kind == "clickcast" then
            SetStatus(format("%s %s", ToneText("success", L["OK"]),
                format(L["Click-cast profile: %s"], parsed.name or L["Imported Profile"])))
        elseif parsed.kind == "filter" then
            SetStatus(format("%s %s", ToneText("success", L["OK"]),
                format(L["Filter: %s"], parsed.name or "")))
        else
            local info = parsed.info or DF:GetImportInfo(parsed.data)
            parsed.info = info


            local carries = ""
            if not info.hasParty and not info.hasRaid then
                local names = {}
                for _, cat in ipairs(info.detectedCategories or {}) do
                    local ci = DF.ExportCategoryInfo[cat]
                    if ci and ci.modeless then names[#names + 1] = L[ci.name] end
                end
                if #names > 0 then carries = "[" .. table.concat(names, ", ") .. "]" end
            end
            SetStatus(format("%s v%s %s%s%s", ToneText("success", L["OK"]),
                (tostring(info.version):gsub("^[vV]", "")),
                info.hasParty and L["[Party]"] or "",
                info.hasRaid and L["[Raid]"] or "",
                carries))
            if self.importNameEdit and info.profileName then
                self.importNameEdit:SetText(info.profileName)
            end
            if self.createNewProfileCheck then
                self.createNewProfileCheck:Enable()
                self.createNewProfileCheck:SetChecked(true)
            end
            local availableCats = {}
            for _, cat in ipairs(info.detectedCategories or {}) do availableCats[cat] = true end
            for cat, cb in pairs(self.importCheckboxes) do
                if availableCats[cat] then cb:Enable(); cb:SetChecked(true)
                else cb:Disable(); cb:SetChecked(false) end
            end
            if self.importPartyCheck then
                if info.hasParty then self.importPartyCheck:Enable() else self.importPartyCheck:Disable() end
                self.importPartyCheck:SetChecked(info.hasParty)
            end
            if self.importRaidCheck then
                if info.hasRaid then self.importRaidCheck:Enable() else self.importRaidCheck:Disable() end
                self.importRaidCheck:SetChecked(info.hasRaid)
            end
        end

        self:RefreshStates()
    end), 30)
    importGroup:AddWidget(status, 34)
    K.Close(importGroup)



    local importSettingsGroup = K.Open(L["What to Import"], "profiles_ie_whatimport", 2, "import", nil, function()
        local p = self.parsedImport
        return not (p and p.ok and p.kind == "profile")
    end)

    local impNameInput = GUI:CreateInput(self.child, L["Profile Name"], 240)
    impNameInput.EditBox:SetText(L["Imported Profile"])
    self.importNameEdit = impNameInput.EditBox
    importSettingsGroup:AddWidget(impNameInput, 50)

    local createNewRow = CreateFrame("Frame", nil, self.child)
    createNewRow:SetSize(240, 20)
    local createNewCheck = CreateSmallCheckbox(createNewRow, L["Create New Profile"], true)
    createNewCheck:SetPoint("LEFT", 0, 0)
    createNewCheck:Disable()
    self.createNewProfileCheck = createNewCheck
    importSettingsGroup:AddWidget(createNewRow, 24)

    importSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Import for"], 240), 22)
    local ftRowImp = CreateFrame("Frame", nil, self.child)
    ftRowImp:SetSize(240, 20)
    local partyImp = CreateSmallCheckbox(ftRowImp, L["Party"], false)
    partyImp:SetPoint("LEFT", 0, 0)
    partyImp:Disable()
    partyImp.checkbox:SetScript("OnClick", function(s) self.importFrameTypes.party = s:GetChecked() end)
    self.importPartyCheck = partyImp
    local raidImp = CreateSmallCheckbox(ftRowImp, L["Raid"], false)
    raidImp:SetPoint("LEFT", 80, 0)
    raidImp:Disable()
    raidImp.checkbox:SetScript("OnClick", function(s) self.importFrameTypes.raid = s:GetChecked() end)
    self.importRaidCheck = raidImp
    importSettingsGroup:AddWidget(ftRowImp, 24)

    importSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Settings to include"], 240), 22)
    for _, cat in ipairs(categoryOrder) do
        local info = DF.ExportCategoryInfo[cat]
        local catRow = CreateFrame("Frame", nil, self.child)
        catRow:SetSize(240, 18)
        local cb = CreateSmallCheckbox(catRow, L[info.name], false)
        cb:SetPoint("LEFT", 0, 0)
        cb:Disable()
        self.importCheckboxes[cat] = cb
        importSettingsGroup:AddWidget(catRow, 20)
    end
    K.Close(importSettingsGroup)


    local function ImportProfile(parsed)
        local selectedCats = {}
        for _, cat in ipairs(categoryOrder) do
            if self.importCheckboxes[cat]:GetChecked() then tinsert(selectedCats, cat) end
        end
        if #selectedCats == 0 then
            DF:Err("Select at least one category.")
            return
        end
        local selectedFrameTypes = {
            party = self.importPartyCheck:GetChecked(),
            raid = self.importRaidCheck:GetChecked(),
        }


        if not selectedFrameTypes.party and not selectedFrameTypes.raid
            and not (DF.ExportCategoriesAreModeless and DF:ExportCategoriesAreModeless(selectedCats)) then
            DF:Err("Select Party or Raid.")
            return
        end

        local createNew = self.createNewProfileCheck and self.createNewProfileCheck:GetChecked()
        local profileName = self.importNameEdit and self.importNameEdit:GetText()
        if profileName == "" then profileName = nil end

        local confirmText
        if createNew then
            confirmText = L["Create new profile '"] .. (profileName or L["Imported Profile"]) .. L["'?\n\nThis will copy your current settings, then apply the selected import categories on top."]
        else
            local currentProfile = DF:GetCurrentProfile() or "Default"
            confirmText = L["Import settings into current profile?\n\n"] .. "|c" .. GUI:ToneHex("danger") .. L["WARNING: This will permanently overwrite settings in your '"] .. currentProfile .. L["' profile."] .. "|r\n\n" .. L["Tip: Check 'Create New Profile' to import without affecting your current settings."]
        end




        local importData = parsed.data
        DF:ShowPopupAlert({
            title   = L["Import Profile"],
            message = confirmText,
            buttons = {
                {
                    label = L["Import"],
                    onClick = function()
                        if not importData then return end



                        local ok, applied = pcall(DF.ApplyImportedProfile, DF, importData,
                            selectedCats, selectedFrameTypes, profileName, createNew)
                        if not ok then
                            DF:Err(L["Import failed. Please try again or check for errors."])
                        end



                        if ok and applied == true and GUI.RefreshCurrentPageAfterFullRefresh then
                            GUI.RefreshCurrentPageAfterFullRefresh()
                        elseif GUI.RefreshCurrentPage then
                            GUI:RefreshCurrentPage()
                        end
                    end,
                },
                { label = L["Cancel"] },
            },
        })
    end


    local function ImportClickCast(parsed)
        local CC = DF.ClickCast
        if not (CC and CC.ImportProfile) then
            DF:Err(L["Click casting is not available."])
            return
        end
        local okCall, success, result = pcall(CC.ImportProfile, CC, parsed.str)
        if not okCall then
            DF:Err(L["Import failed. Please try again or check for errors."])
        elseif success then


            if type(result) == "string" and result ~= "Showing import dialog" then
                DF:Say(format(L["Profile imported: %s"], result))
            end
            if CC.RefreshProfilesPanel then CC:RefreshProfilesPanel() end
        elseif result then
            DF:Err(format(L["Import failed: %s"], result))
        else
            DF:Err(L["Import failed. Please try again or check for errors."])
        end
    end

    local importActionsGroup = K.Open(L["Actions"], "profiles_ie_importactions", 2, "import")
    importActionsGroup:AddWidget(GUI:CreateIconButton(self.child, "download", L["Import"], 240, 26, function()
        local parsed = self.parsedImport

        local now = self.importEditBox and DF.ImportRouter.Trim(self.importEditBox:GetText()) or ""
        if not parsed or parsed.str ~= now then
            DF:Err(L["Parse a string first."])
            return
        end
        if not parsed.ok then
            DF:Err(ImportErrorText(parsed))
            return
        end
        if parsed.kind == "profile" then
            ImportProfile(parsed)
        elseif parsed.kind == "clickcast" then
            ImportClickCast(parsed)
        elseif parsed.kind == "filter" then
            if DF.ImportFilterString then

                DF.ImportFilterString(parsed.str, true)
            else
                DF:Err(L["Import failed. Please try again or check for errors."])
            end
        end
    end), 32)
    importActionsGroup:AddWidget(GUI:CreateIconButton(self.child, "close", L["Clear"], 240, 24, function()
        if self.importEditBox then self.importEditBox:SetText("") end
        SetStatus(DimText(L["Paste string above, then Parse"]))
        ResetProfileOptions()
        self.parsedImport = nil
        self:RefreshStates()
    end), 28)
    K.Close(importActionsGroup)

    AddSyncPoint()
    AddSpace(GUI.Space.block, "both")




    K.Header(L["Export"], "both")
    local kindGroup = K.Open(L["What to Export"], "profiles_ie_whatexport", 1, "export")
    local kindLabels = {
        profile   = L["Profile"],
        clickcast = L["Click-Cast Profile"],
        filter    = L["Filter"],
    }
    local kindOptions = { _order = { unpack(EXPORT_KINDS) } }
    for _, k in ipairs(EXPORT_KINDS) do kindOptions[k] = kindLabels[k] end
    kindGroup:AddWidget(GUI:CreateDropdown(self.child, L["Type"], kindOptions, nil, nil, nil,
        function() return self.exportKind end,
        function(v)
            self.exportKind = v
            if self.exportEditBox then self.exportEditBox:SetText("") end
            self:RefreshStates()
        end), 55)
    K.Close(kindGroup)


    local exportSettingsGroup = K.Open(L["Profile"], "profiles_ie_profile", 1, "profile", nil,
        function() return self.exportKind ~= "profile" end)

    local nameInput = GUI:CreateInput(self.child, L["Profile Name"], 240)


    nameInput.EditBox:SetText(DF:GetCurrentProfile() or "Default")
    self.exportNameEdit = nameInput.EditBox
    exportSettingsGroup:AddWidget(nameInput, 50)



    local presetRow = CreateFrame("Frame", nil, self.child)
    presetRow:SetSize(240, 24)
    local presets = {
        {name = "All", x = 0, frameTypes = true, cats = categoryOrder},
        {name = "Look", x = 60, cats = {"bars", "auras", "dispel", "missingBuffs", "defensives", "targetedSpells", "targetedList", "text", "textDesigner", "icons", "other"}},
        {name = "Layout", x = 120, cats = {"position", "layout"}},
        {name = "None", x = 180, frameTypes = false, cats = {}},
    }
    for _, p in ipairs(presets) do
        local btn = CreateSmallButton(presetRow, L[p.name], 56)
        btn:SetPoint("LEFT", p.x, 0)
        btn:SetScript("OnClick", function()
            local sel = {}
            for _, c in ipairs(p.cats) do sel[c] = true end
            for cat, cb in pairs(self.exportCheckboxes) do cb:SetChecked(sel[cat] or false) end


            if p.frameTypes ~= nil and self.exportFrameTypeBoxes then
                for ft, box in pairs(self.exportFrameTypeBoxes) do
                    box:SetChecked(p.frameTypes)
                    self.exportFrameTypes[ft] = p.frameTypes
                end
                if self.UpdateExportCategoryState then self.UpdateExportCategoryState() end
            end
        end)
    end
    exportSettingsGroup:AddWidget(presetRow, 28)

    exportSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Export for"], 240), 22)
    local ftRow = CreateFrame("Frame", nil, self.child)
    ftRow:SetSize(240, 20)
    local partyExp = CreateSmallCheckbox(ftRow, L["Party"], true)
    partyExp:SetPoint("LEFT", 0, 0)
    partyExp.checkbox:SetScript("OnClick", function(s)
        self.exportFrameTypes.party = s:GetChecked()
        if self.UpdateExportCategoryState then self.UpdateExportCategoryState() end
    end)
    local raidExp = CreateSmallCheckbox(ftRow, L["Raid"], true)
    raidExp:SetPoint("LEFT", 80, 0)
    raidExp.checkbox:SetScript("OnClick", function(s)
        self.exportFrameTypes.raid = s:GetChecked()
        if self.UpdateExportCategoryState then self.UpdateExportCategoryState() end
    end)
    self.exportFrameTypeBoxes = {party = partyExp, raid = raidExp}
    exportSettingsGroup:AddWidget(ftRow, 24)

    exportSettingsGroup:AddWidget(GUI:CreateLabel(self.child, L["Settings to include"], 240), 22)
    for _, cat in ipairs(categoryOrder) do
        local info = DF.ExportCategoryInfo[cat]
        local catRow = CreateFrame("Frame", nil, self.child)
        catRow:SetSize(240, 18)
        local cb = CreateSmallCheckbox(catRow, L[info.name], true)
        cb:SetPoint("LEFT", 0, 0)
        self.exportCheckboxes[cat] = cb
        exportSettingsGroup:AddWidget(catRow, 20)
    end


    self.UpdateExportCategoryState = function()
        local enabled = self.exportFrameTypes.party or self.exportFrameTypes.raid
        for cat, cb in pairs(self.exportCheckboxes) do
            local info = DF.ExportCategoryInfo[cat]
            if enabled or (info and info.modeless) then cb:Enable() else cb:Disable() end
        end
    end
    K.Close(exportSettingsGroup)


    local ccGroup = K.Open(L["Click-Cast Profile"], "profiles_ie_clickcast", 1, "clickcast", nil,
        function() return self.exportKind ~= "clickcast" end)
    local ccLine = CreateStatusLine(self.child, 240)

    local function PaintCCLine()
        local CC = DF.ClickCast
        local ok, name = false, nil
        if CC and CC.db and CC.GetActiveProfileName then ok, name = pcall(CC.GetActiveProfileName, CC) end
        if ok and type(name) == "string" then
            ccLine.Text:SetText(format(L["Exports your active click-cast profile: %s"], name))
        else
            ccLine.Text:SetText(L["Click casting is not available."])
        end
    end
    ccLine:SetScript("OnShow", PaintCCLine)
    PaintCCLine()
    ccGroup:AddWidget(ccLine, 34)
    K.Close(ccGroup)


    local filterGroup = K.Open(L["Filter"], "profiles_ie_filter", 1, "filters", nil,
        function() return self.exportKind ~= "filter" end)

    local filterRefs = {}
    local function FilterOptions()
        local opts = { _order = {} }
        wipe(filterRefs)
        local R = DF.FilterRegistry
        for _, entry in ipairs((R and R.ListFilters and R:ListFilters()) or {}) do
            local value = entry.kind .. ":" .. tostring(entry.key)
            local name = entry.custom and entry.name or L[entry.name]
            filterRefs[value] = { key = entry.key, name = name }
            opts[value] = name
            tinsert(opts._order, value)
        end
        return opts
    end
    filterGroup:AddWidget(GUI:CreateDropdown(self.child, L["Filter"], FilterOptions(), nil, nil, nil,
        function() return self.exportFilter end,
        function(v) self.exportFilter = v end,
        { optionsFunc = FilterOptions }), 55)
    K.Close(filterGroup)


    local exportActionsGroup = K.Open(L["Actions"], "profiles_ie_exportactions", 2, "export")

    local function ExportProfileString()
        local selectedCats = {}
        local allSelected = true
        for _, cat in ipairs(categoryOrder) do
            if self.exportCheckboxes[cat]:GetChecked() then
                tinsert(selectedCats, cat)
            else
                allSelected = false
            end
        end
        if allSelected then selectedCats = nil end
        local profileName = self.exportNameEdit:GetText()
        if profileName == "" then profileName = nil end
        return DF:ExportProfile(selectedCats, self.exportFrameTypes, profileName)
    end

    exportActionsGroup:AddWidget(GUI:CreateIconButton(self.child, "upload", L["Generate Export String"], 240, 26, function()
        local str
        if self.exportKind == "clickcast" then
            local CC = DF.ClickCast
            if not (CC and CC.ExportProfile) then
                DF:Err(L["Click casting is not available."])
                return
            end
            str = CC:ExportProfile()
            if not str then return end
        elseif self.exportKind == "filter" then
            local R = DF.FilterRegistry
            local ref = self.exportFilter and filterRefs[self.exportFilter]
            if not (R and ref) then
                DF:Err(L["Pick a filter first."])
                return
            end
            str = R:ExportFilter(ref.key, ref.name)
            if not str then
                DF:Err(L["That filter can't be exported."])
                return
            end
        else
            str = ExportProfileString()
            if not str then
                DF:Err("Export failed - no string returned")
                return
            end
        end
        if self.exportEditBox then
            self.exportEditBox:SetText(str)
            self.exportEditBox:HighlightText()
            self.exportEditBox:SetFocus()
            DF:Say("Export generated.")
        end
    end), 32)

    local exportArea = GUI:CreateTextArea(self.child, { width = 240, height = 100 })
    self.exportEditBox = exportArea.EditBox
    exportActionsGroup:AddWidget(exportArea, 105)

    exportActionsGroup:AddWidget(GUI:CreateButton(self.child, L["Select All Text"], 240, 24, function()
        if self.exportEditBox then
            self.exportEditBox:HighlightText()
            self.exportEditBox:SetFocus()
        end
    end), 28)
    K.Close(exportActionsGroup)


    AddSpace(GUI.Space.block, "both")
    Add(GUI:CreateSeeAlso(self.child, {
        {pageId = "profiles_manage", label = L["Manage Profiles"]},
        {pageId = DF.ChangedSettings.PAGE_ID, label = L["Changed Settings"]},
    }), 30, "both")
end









local function CreateScopePicker(page)
    local CS = DF.ChangedSettings
    local options = {
        party = L["Party"], raid = L["Raid"], global = L["Global"],
        _order = { "party", "raid", "global" },
    }

    for _, id in ipairs(CS.scopeOrder or {}) do
        local spec = CS:ModuleScope(id)
        if spec then
            options[id] = spec.label and spec.label() or id
            options._order[#options._order + 1] = id
        end
    end
    return GUI:CreateDropdown(page.child, L["Show"], options, nil, nil, nil,
        function()
            if CS.scope == "global" then return "global" end
            if CS.ModuleScope and CS:ModuleScope(CS.scope) then return CS.scope end
            return GUI.SelectedMode
        end,
        function(v)



            C_Timer.After(0, function()
                if v == "global" or (CS.ModuleScope and CS:ModuleScope(v)) then
                    CS.scope = v
                else
                    CS.scope = nil
                    if v ~= GUI.SelectedMode and GUI.SetUnderlyingFrameMode then
                        GUI:SetUnderlyingFrameMode(v)
                    end
                end
                if GUI.CurrentPageName == CS.PAGE_ID and page:IsShown() and page.RefreshCached then
                    page:RefreshCached()
                end
            end)
        end)
end









local function BuildChangedSettings(self, Add, AddSpace)
    local CS = DF.ChangedSettings


    local scope = CS.scope





    local report, reason = CS:BuildReport(GUI, scope)
    local isGlobal = (scope == "global")
    local moduleScope = CS.ModuleScope and CS:ModuleScope(scope)
    local modeLabel = isGlobal and L["Global"]
        or (moduleScope and (moduleScope.label and moduleScope.label() or scope))
        or (GUI.SelectedMode == "raid") and L["Raid"] or L["Party"]





    local cd = GUI.Colors.textDim
    local dimHex = format("%02x%02x%02x",
        math.floor(cd.r * 255), math.floor(cd.g * 255), math.floor(cd.b * 255))















    local arrow = GUI:InlineIcon("chevron_right", 10, cd)








    local function AddFootnote()
        AddSpace(GUI.Space.block, "both")
        Add(GUI:CreateLabel(self.child,
            L["Not everything is listed: a few controls and ordered lists are not tracked here."]),
            nil, "both")
    end



    local K = Cards(self, Add)
    K.Header(modeLabel, "both")



    local headerGroup = K.Open(L["Changed Settings"], "profiles_changed_header", "both", "changed", function()
        if report and report.count and report.count > 0 then
            return format(L["%d settings differ from defaults"], report.count)
        end
        return ""
    end)
    headerGroup:AddWidget(CreateScopePicker(self), 55)

    if not report then



        headerGroup:AddWidget(GUI:CreateLabel(self.child,
            (reason == "combat") and L["This list can't be built during combat."]
            or L["Building the list of settings..."]), nil)



        K.Close(headerGroup)
        return
    end

    headerGroup:AddWidget(GUI:CreateLabel(self.child, isGlobal
        and L["Showing the settings on the Global tab: account-wide ones, and those shared by Party and Raid. Click a row to jump to the setting."]
        or format(L["Showing %s settings in the current profile. Click a row to jump to the setting."],
            modeLabel)), nil)

    if report.count == 0 then
        headerGroup:AddWidget(GUI:CreateLabel(self.child, L["Everything is at its defaults."]), nil)
        K.Close(headerGroup)
        AddFootnote()
        return
    end

    headerGroup:AddWidget(GUI:CreateLabel(self.child,
        format(L["%d settings differ from defaults"], report.count)), nil)

    headerGroup:AddWidget(GUI:CreateIconButton(self.child, "content_copy", L["Copy as Text"], 240, 26, function()




        local fresh = CS:BuildReport(GUI, scope)
        DF:ShowPopupInput({
            title       = L["Changed Settings"],
            message     = L["Press Ctrl+A to select all, then Ctrl+C to copy"],
            text        = CS.BuildText(fresh, { modeLabel = modeLabel, version = DF.VERSION }),
            multiline   = true,
            readOnly    = true,
            cancelLabel = L["Close"],
        })
    end), 32)

    K.Close(headerGroup)



    for _, group in ipairs(report.groups) do
        local nRows = #group.rows
        local box = K.Open(group.label, "profiles_changed:" .. tostring(group.tab or group.label), "both", "changed",
            function() return tostring(nRows) end)

        for _, row in ipairs(group.rows) do





            local rowBtn = CreateFrame("Button", nil, self.child, "BackdropTemplate")
            rowBtn:SetSize(260, 22)
            GUI:StyleButton(rowBtn, { height = 22, align = "left" })

            local value = rowBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            value:SetPoint("RIGHT", rowBtn, "RIGHT", -8, 0)

















            value:SetPoint("LEFT", rowBtn, "CENTER", 0, 0)
            value:SetJustifyH("RIGHT")
            value:SetWordWrap(false)
            value:SetText(format("%s %s|cff%s%s|r",
                CS.FormatValue(row.current), arrow, dimHex, CS.FormatValue(row.default)))



            value:SetTextColor(GUI.Colors.text.r, GUI.Colors.text.g, GUI.Colors.text.b)

            local name = rowBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            name:SetPoint("LEFT", rowBtn, "LEFT", 8, 0)
            name:SetPoint("RIGHT", value, "LEFT", -10, 0)
            name:SetJustifyH("LEFT")
            name:SetWordWrap(false)
            name:SetText(row.label)
            local ct = GUI.Colors.text
            name:SetTextColor(ct.r, ct.g, ct.b)




            local where = group.label
            if row.section and row.section ~= "" then
                where = where .. "  >  " .. row.section
            end
            rowBtn:HookScript("OnEnter", function(s)
                GUI:ShowTooltip(s, { title = L["Show me"], lines = { where } })
            end)
            rowBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)








            local tab, section, key = group.tab, row.section, row.key
            rowBtn:SetScript("OnClick", function()
                DF.Search:NavigateToTab(tab, section, key)
                PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            end)

            box:AddWidget(rowBtn, 24)
        end

        K.Close(box)
    end

    AddFootnote()
end




function DF:SetupProfilesPages(_, CreateCategory, CreateSubTab, BuildPage)
    CreateCategory("profiles", L["Profiles"])

    local pageManage = CreateSubTab("profiles", "profiles_manage", L["Manage"])
    BuildPage(pageManage, BuildManage)

    local pageSpec = CreateSubTab("profiles", "profiles_spec", L["Spec & Character"])
    BuildPage(pageSpec, BuildSpec)





    local pageAutoProfiles = CreateSubTab("profiles", "profiles_auto", L["Auto Layouts"])
    local autoTab = GUI.Tabs and GUI.Tabs.profiles_auto
    if autoTab and autoTab.Text and not autoTab.raidTag then
        local tag = autoTab:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        GUI:SetSettingsFont(tag, 9)
        tag:SetPoint("LEFT", autoTab.Text, "RIGHT", 6, 0)
        tag:SetText(L["RAID"])
        local rc = GUI.GetThemeColorFor(true)
        tag:SetTextColor(rc.r, rc.g, rc.b)
        autoTab.raidTag = tag
    end
    BuildPage(pageAutoProfiles, function(self, db, Add, AddSpace)


        local banner = TintBanner(GUI:CreateInfoBanner(self.child, {
            tone = "info", notice = true, dismissKey = "profiles_auto_raidonly",
            text = L["Auto Layouts change your raid frames by content. Party frames are not affected."],
        }), function() return GUI.ProfilesAccentFor("profiles_auto") end)
        banner.isAutoLayoutsRaidBanner = true
        Add(banner, banner.layoutHeight or 44, "both")
        AddSpace(GUI.Space.block, "both")
        if DF.AutoProfilesUI and DF.AutoProfilesUI.BuildPage then
            DF.AutoProfilesUI:BuildPage(GUI, self, db, Add, AddSpace)
        else
            Add(GUI:CreateHeader(self.child, L["Auto Layouts"]), 40, "both")
            Add(GUI:CreateLabel(self.child, L["Auto Layouts module not loaded."], 400), 30, "both")
        end
    end)

    local pageClickCast = CreateSubTab("profiles", "profiles_clickcast", L["Click-Casting"])
    BuildPage(pageClickCast, BuildClickCast)

    local pageImportExport = CreateSubTab("profiles", "profiles_importexport", L["Import/Export"])
    BuildPage(pageImportExport, BuildImportExport)







    local pageChangedSettings = CreateSubTab("profiles", DF.ChangedSettings.PAGE_ID, L["Changed Settings"])
    if pageChangedSettings then pageChangedSettings.skipSearchIndex = true end
    BuildPage(pageChangedSettings, function(self, db, Add, AddSpace)
        BuildChangedSettings(self, Add, AddSpace)
    end)
end
