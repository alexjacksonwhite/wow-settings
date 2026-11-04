





local DF = DandersFrames


local CC = DF.ClickCast
local L = DF.L
local format = string.format


local IsDefaultProfile = function(name) return CC.IsDefaultProfile(name) end




function CC:CreateProfilesPanelContent()
    local panel = self.profilesPanel
    if not panel then return end
    
    local C = self.UI_COLORS
    local themeColor = C.theme
    

    local leftCol = CreateFrame("Frame", nil, panel)
    leftCol:SetPoint("TOPLEFT", 10, -10)
    leftCol:SetPoint("BOTTOMLEFT", 10, 10)
    leftCol:SetWidth(200)
    
    local rightCol = CreateFrame("Frame", nil, panel)
    rightCol:SetPoint("TOPLEFT", leftCol, "TOPRIGHT", 10, 0)
    rightCol:SetPoint("BOTTOMRIGHT", -10, 10)
    

    local profilesLabel = leftCol:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    profilesLabel:SetPoint("TOPLEFT", 0, 0)
    profilesLabel:SetText(L["YOUR PROFILES"])
    profilesLabel:SetTextColor(C.textDim.r, C.textDim.g, C.textDim.b)
    
    local profileList = CreateFrame("Frame", nil, leftCol, "BackdropTemplate")
    profileList:SetPoint("TOPLEFT", profilesLabel, "BOTTOMLEFT", 0, -4)
    profileList:SetPoint("RIGHT", 0, 0)
    profileList:SetHeight(180)
    DF.GUI:CreatePanelBackdrop(profileList, { borderColor = { r = C.border.r, g = C.border.g, b = C.border.b, a = 0.5 } })
    profileList:SetBackdropColor(0.06, 0.06, 0.06, 1)
    CC.profileListFrame = profileList
    

    local profileScroll = CreateFrame("ScrollFrame", nil, profileList, "ScrollFrameTemplate")
    profileScroll:SetPoint("TOPLEFT", 2, -2)
    profileScroll:SetPoint("BOTTOMRIGHT", -22, 2)
    DF.GUI.StyleScrollBar(profileScroll)

    local profileContent = CreateFrame("Frame", nil, profileScroll)
    profileContent:SetWidth(profileScroll:GetWidth())
    profileContent:SetHeight(1)
    profileScroll:SetScrollChild(profileContent)
    CC.profileListContent = profileContent
    

    local btnRow = CreateFrame("Frame", nil, leftCol)
    btnRow:SetPoint("TOPLEFT", profileList, "BOTTOMLEFT", 0, -8)
    btnRow:SetPoint("RIGHT", 0, 0)
    btnRow:SetHeight(22)
    
    local function CreateSmallButton(parent, text, width)
        local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
        DF.GUI:StyleButton(btn, { width = width, height = 22, text = text, accent = themeColor })
        btn.text = btn.Text
        return btn
    end
    

    local newBtn = CreateSmallButton(btnRow, L["New"], 10)
    newBtn:SetPoint("LEFT", 0, 0)
    newBtn:SetPoint("RIGHT", btnRow, "CENTER", -2, 0)

    DF.GUI:StyleButton(newBtn, {
        text = L["New"], accent = themeColor, tinted = true,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 12, color = C.text },
    })
    newBtn:SetScript("OnClick", function()
        CC:ShowNewProfileDialog()
    end)
    
    local copyBtn = CreateSmallButton(btnRow, L["Copy"], 10)
    copyBtn:SetPoint("LEFT", btnRow, "CENTER", 2, 0)
    copyBtn:SetPoint("RIGHT", 0, 0)
    DF.GUI:StyleButton(copyBtn, {
        text = L["Copy"], accent = themeColor,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\content_copy.png", size = 12, color = C.text },
    })
    copyBtn:SetScript("OnClick", function()
        if CC.selectedProfileName then
            CC:ShowCopyProfileDialog(CC.selectedProfileName)
        end
    end)
    CC.profileCopyBtn = copyBtn
    

    local btnRow2 = CreateFrame("Frame", nil, leftCol)
    btnRow2:SetPoint("TOPLEFT", btnRow, "BOTTOMLEFT", 0, -3)
    btnRow2:SetPoint("RIGHT", btnRow, "RIGHT", 0, 0)
    btnRow2:SetHeight(22)
    
    local renameBtn = CreateSmallButton(btnRow2, L["Rename"], 10)
    renameBtn:SetPoint("LEFT", 0, 0)
    renameBtn:SetPoint("RIGHT", btnRow2, "CENTER", -2, 0)
    DF.GUI:StyleButton(renameBtn, {
        text = L["Rename"], accent = themeColor,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\edit.png", size = 12, color = C.text },
    })
    renameBtn:SetScript("OnClick", function()
        if CC.selectedProfileName then
            CC:ShowRenameProfileDialog(CC.selectedProfileName)
        end
    end)
    CC.profileRenameBtn = renameBtn
    
    local deleteBtn = CreateSmallButton(btnRow2, L["Delete"], 10)
    deleteBtn:SetPoint("LEFT", btnRow2, "CENTER", 2, 0)
    deleteBtn:SetPoint("RIGHT", 0, 0)



    DF.GUI:StyleButton(deleteBtn, {
        text = L["Delete"], tone = "danger",
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\delete.png", size = 12, color = { r = 1, g = 0.5, b = 0.5 } },
    })
    deleteBtn.text:SetTextColor(1, 0.5, 0.5)
    deleteBtn:SetScript("OnClick", function()
        if CC.selectedProfileName and not IsDefaultProfile(CC.selectedProfileName) then
            CC:ShowDeleteProfileDialog(CC.selectedProfileName)
        end
    end)
    CC.profileDeleteBtn = deleteBtn
    

    local ioLabel = leftCol:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    ioLabel:SetPoint("TOPLEFT", btnRow2, "BOTTOMLEFT", 0, -12)
    ioLabel:SetText(L["Import/Export"])
    ioLabel:SetTextColor(C.textDim.r, C.textDim.g, C.textDim.b)
    
    local ioRow = CreateFrame("Frame", nil, leftCol)
    ioRow:SetPoint("TOPLEFT", ioLabel, "BOTTOMLEFT", 0, -4)
    ioRow:SetPoint("RIGHT", 0, 0)
    ioRow:SetHeight(22)
    
    local exportBtn = CreateSmallButton(ioRow, L["Export"], 10)
    exportBtn:SetPoint("LEFT", 0, 0)
    exportBtn:SetPoint("RIGHT", ioRow, "CENTER", -2, 0)

    DF.GUI:StyleButton(exportBtn, {
        text = L["Export"], accent = themeColor, tinted = true,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\upload.png", size = 12, color = C.text },
    })
    exportBtn:SetScript("OnClick", function()
        CC:ShowExportDialog()
    end)
    
    local importBtn = CreateSmallButton(ioRow, L["Import"], 10)
    importBtn:SetPoint("LEFT", ioRow, "CENTER", 2, 0)
    importBtn:SetPoint("RIGHT", 0, 0)
    DF.GUI:StyleButton(importBtn, {
        text = L["Import"], accent = themeColor,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\download.png", size = 12, color = C.text },
    })
    importBtn:SetScript("OnClick", function()
        CC:ShowImportDialog()
    end)
    

    local autoCreateCb = DF.GUI:CreateCheckRow(leftCol, {
        label  = L["Auto-create profiles for loadouts"],
        accent = CC.ACCENT,
        get = function()
            local v = CC.db and CC.db.global and CC.db.global.autoCreateProfiles
            if v == nil then v = true end
            return v
        end,
        set = function(val)
            if CC.db and CC.db.global then CC.db.global.autoCreateProfiles = val end
        end,
        onClick = function(val)
            if val then
                DF:Say(L["Auto-create profiles enabled."])
            else
                DF:Say(L["Auto-create profiles disabled. Profiles will not be created for new loadouts."], nil, "WARN")
            end

            CC:RefreshProfilesPanel()
        end,
        tooltip = {
            title = L["Auto-Create Profiles"],
            anchor = "ANCHOR_RIGHT",
            lines = {
                L["When enabled, a new profile will be automatically"],
                L["created when you switch to a talent loadout that"],
                L["doesn't have a profile assigned."],
                " ",
                L["Disable this if you want to use the same profile"],
                L["for all your loadouts."],
            },
        },
    })
    autoCreateCb:SetPoint("TOPLEFT", ioRow, "BOTTOMLEFT", 0, -12)

    CC.autoCreateCb = autoCreateCb
    

    local mountCb = DF.GUI:CreateCheckRow(leftCol, {
        label  = L["Disable while mounted/flying"],
        accent = CC.ACCENT,
        get = function()
            return CC.db and CC.db.global and CC.db.global.disableWhileMounted or false
        end,
        set = function(val)



            local disableFlying = CC.db and CC.db.global and CC.db.global.disableWhileFlying or false
            if val and disableFlying then
                disableFlying = false
                if CC.flyingCb then CC.flyingCb:Apply(false) end
            end
            if CC.db and CC.db.global then
                CC.db.global.disableWhileMounted = val
                CC.db.global.disableWhileFlying  = disableFlying
            end
        end,
        onClick = function(val)
            if val then
                DF:Say(L["Click-casting will be disabled while mounted/flying."])
            else
                DF:Say(L["Click-casting will stay active while mounted/flying."], nil, "WARN")
            end

            if not InCombatLockdown() then
                CC:ApplyBindings()
            else
                CC:Defer("bindingRefresh")
            end
        end,
        tooltip = {
            title = L["Disable While Mounted"],
            anchor = "ANCHOR_RIGHT",
            lines = {
                L["When enabled, click-casting bindings will be temporarily disabled while you are mounted or in druid flight form."],
                " ",
                L["This allows normal clicking on unit frames to select targets while traveling."],
            },
        },
    })
    mountCb:SetPoint("TOPLEFT", autoCreateCb, "BOTTOMLEFT", 0, -8)

    CC.mountCb = mountCb


    local flyingCb = DF.GUI:CreateCheckRow(leftCol, {
        label  = L["Disable Only While Flying"],
        accent = CC.ACCENT,
        get = function()
            return CC.db and CC.db.global and CC.db.global.disableWhileFlying or false
        end,
        set = function(val)

            local disableMounted = CC.db and CC.db.global and CC.db.global.disableWhileMounted or false
            if val and disableMounted then
                disableMounted = false
                if CC.mountCb then CC.mountCb:Apply(false) end
            end
            if CC.db and CC.db.global then
                CC.db.global.disableWhileFlying  = val
                CC.db.global.disableWhileMounted = disableMounted
            end
        end,
        onClick = function(val)
            if val then
                DF:Say(L["Click-casting will be disabled only while flying."])
            else
                DF:Say(L["Click-casting will stay active while flying."], nil, "WARN")
            end
            if not InCombatLockdown() then
                CC:ApplyBindings()
            else
                CC:Defer("bindingRefresh")
            end
        end,
        tooltip = {
            title = L["Disable Only While Flying"],
            anchor = "ANCHOR_RIGHT",
            lines = {
                L["When enabled, click-casting bindings will be temporarily disabled while you are in a flying state."],
                L["This includes druid flight form, but not ground mounts."],
                " ",
                L["This allows normal clicking on unit frames to select targets while traveling."],
            },
        },
    })
    flyingCb:SetPoint("TOPLEFT", mountCb, "BOTTOMLEFT", 0, -8)

    CC.flyingCb = flyingCb


    local targetCb = DF.GUI:CreateCheckRow(leftCol, {
        label  = L["Target unit when click-casting"],
        accent = CC.ACCENT,
        get = function()
            return CC.db and CC.db.global and CC.db.global.targetOnCast or false
        end,
        set = function(val)
            if CC.db and CC.db.global then CC.db.global.targetOnCast = val end
        end,
        onClick = function(val)
            if val then
                DF:Say(L["Click-casting will now also target the unit you cast on."])
            else
                DF:Say(L["Click-casting will no longer change your target."], nil, "WARN")
            end
            if not InCombatLockdown() then
                CC:ApplyBindings()
            else
                CC:Defer("bindingRefresh")
            end
        end,
        tooltip = {
            title = L["Target unit when click-casting"],
            anchor = "ANCHOR_RIGHT",
            lines = { L["When enabled, click-casting a spell on a frame also makes that unit your target. Individual bindings can override this in the binding editor."] },
        },
    })
    targetCb:SetPoint("TOPLEFT", flyingCb, "BOTTOMLEFT", 0, -8)

    CC.targetCb = targetCb


    local loadoutLabel = rightCol:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    loadoutLabel:SetPoint("TOPLEFT", 0, 0)
    loadoutLabel:SetText(L["LOADOUT ASSIGNMENTS"])
    loadoutLabel:SetTextColor(C.textDim.r, C.textDim.g, C.textDim.b)
    
    local loadoutContainer = CreateFrame("Frame", nil, rightCol, "BackdropTemplate")
    loadoutContainer:SetPoint("TOPLEFT", loadoutLabel, "BOTTOMLEFT", 0, -4)
    loadoutContainer:SetPoint("RIGHT", 0, 0)
    loadoutContainer:SetPoint("BOTTOM", 0, 0)
    DF.GUI:CreatePanelBackdrop(loadoutContainer, { borderColor = { r = C.border.r, g = C.border.g, b = C.border.b, a = 0.5 } })
    loadoutContainer:SetBackdropColor(0.06, 0.06, 0.06, 1)
    

    local loadoutScroll = CreateFrame("ScrollFrame", nil, loadoutContainer, "ScrollFrameTemplate")
    loadoutScroll:SetPoint("TOPLEFT", 2, -2)
    loadoutScroll:SetPoint("BOTTOMRIGHT", -22, 2)
    DF.GUI.StyleScrollBar(loadoutScroll)

    local loadoutContent = CreateFrame("Frame", nil, loadoutScroll)
    loadoutContent:SetHeight(1)
    loadoutScroll:SetScrollChild(loadoutContent)
    CC.loadoutContent = loadoutContent
    CC.loadoutScroll = loadoutScroll
    

    loadoutContainer:SetScript("OnSizeChanged", function()
        loadoutContent:SetWidth(math.max(loadoutScroll:GetWidth() - 10, 100))
    end)
    

    local autoLinkInfo = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    autoLinkInfo:SetPoint("BOTTOMLEFT", 10, 10)
    autoLinkInfo:SetPoint("RIGHT", panel, "RIGHT", -220, 0)
    autoLinkInfo:SetJustifyH("LEFT")
    autoLinkInfo:SetTextColor(C.textDim.r, C.textDim.g, C.textDim.b)
    CC.autoLinkInfo = autoLinkInfo
end

function CC:RefreshProfilesPanel()
    if not self.profilesPanel or not self.profilesPanel:IsShown() then return end
    
    local C = self.UI_COLORS
    local themeColor = C.theme
    

    if self.profileListContent then
        for _, child in ipairs({self.profileListContent:GetChildren()}) do
            child:Hide()
            child:SetParent(nil)
        end




        self.profileListContent.ThemeListeners = nil
    end
    


    for _, cb in ipairs({ self.autoCreateCb, self.mountCb, self.flyingCb, self.targetCb }) do
        if cb and cb.Refresh then cb:Refresh() end
    end


    local profiles = self:GetProfileList()
    local activeProfile = self:GetActiveProfileName()
    local yOffset = 0
    







    local ACTIVE_BORDER = { r = 0.4, g = 0.85, b = 0.5, a = 0.8 }


    for _, profileName in ipairs(profiles) do
        local isActive = (profileName == activeProfile)
        local isSelected = (profileName == self.selectedProfileName)

        local item = CreateFrame("Button", nil, self.profileListContent, "BackdropTemplate")
        item:SetPoint("TOPLEFT", 0, -yOffset)
        item:SetPoint("RIGHT", 0, 0)
        item:SetHeight(28)
        DF.GUI:StyleButton(item, {
            restBorderColor = isActive and ACTIVE_BORDER or nil,
        })
        item:SetActive(isSelected)


        if isActive then
            local dot = item:CreateTexture(nil, "OVERLAY")
            dot:SetSize(8, 8)
            dot:SetPoint("LEFT", 6, 0)
            dot:SetTexture("Interface\\Buttons\\WHITE8x8")
            dot:SetVertexColor(themeColor.r, themeColor.g, themeColor.b)
        end
        

        local classData = self:GetClassData()
        local profile = classData.profiles[profileName]
        local bindCount = profile and profile.bindings and #profile.bindings or 0
        
        local countText = item:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        countText:SetPoint("RIGHT", -6, 0)
        countText:SetText(format(L["%d binds"], bindCount))
        countText:SetTextColor(C.textDim.r, C.textDim.g, C.textDim.b)
        
        local nameText = item:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        nameText:SetPoint("LEFT", isActive and 18 or 6, 0)
        nameText:SetPoint("RIGHT", countText, "LEFT", -8, 0)
        nameText:SetJustifyH("LEFT")
        nameText:SetWordWrap(false)
        nameText:SetText(profileName)
        nameText:SetTextColor(C.text.r, C.text.g, C.text.b)
        

        item.fullProfileName = profileName
        
        item:SetScript("OnClick", function()
            self.selectedProfileName = profileName

            if profileName ~= activeProfile and not InCombatLockdown() then
                if self:SetActiveProfile(profileName) then
                    self:ApplyBindings()
                    self:RefreshClickCastingUI()
                end
            elseif InCombatLockdown() then
                DF:Say(L["Cannot switch profiles during combat"], nil, "WARN")
            else

                self:RefreshProfilesPanel()
            end
        end)
        
        item:SetScript("OnDoubleClick", function()

        end)
        


        item:HookScript("OnEnter", function(self)

            if self.fullProfileName and #self.fullProfileName > 20 then
                DF.GUI:ShowTooltip(self, { title = self.fullProfileName, anchor = "ANCHOR_RIGHT" })
            end
        end)

        item:HookScript("OnLeave", function(self)
            DF.GUI:HideTooltip()
        end)



        yOffset = yOffset + 32
    end
    
    self.profileListContent:SetHeight(math.max(yOffset, 1))
    

    local canModify = self.selectedProfileName and not IsDefaultProfile(self.selectedProfileName)
    if self.profileDeleteBtn then
        self.profileDeleteBtn:SetEnabled(canModify)
        self.profileDeleteBtn:SetAlpha(canModify and 1 or 0.5)
    end
    if self.profileRenameBtn then
        self.profileRenameBtn:SetEnabled(canModify)
        self.profileRenameBtn:SetAlpha(canModify and 1 or 0.5)
    end
    

    self:RefreshLoadoutAssignments()
    

    if self.autoLinkInfo then



        local specIndex = C_SpecializationInfo.GetSpecialization()
        local loadoutID = 0
        if C_ClassTalents and C_ClassTalents.GetActiveConfigID then
            loadoutID = C_ClassTalents.GetActiveConfigID() or 0
        end
        local assignedProfile, isSpecific
        if specIndex then
            assignedProfile, isSpecific = self:GetProfileForLoadout(specIndex, loadoutID)
        end


        local autoCreate = self.db and self.db.global and self.db.global.autoCreateProfiles
        if autoCreate == nil then autoCreate = true end

        if not specIndex then
            self.autoLinkInfo:SetText("|cff888888" .. L["[Unassigned]"] .. "|r " .. L["No loadout detected"])
        elseif isSpecific and assignedProfile and assignedProfile == activeProfile then
            self.autoLinkInfo:SetText("|cff33cc33" .. L["[Linked]"] .. "|r " .. L["Profile matched to loadout"])
        elseif isSpecific and assignedProfile then
            self.autoLinkInfo:SetText("|cffff9900" .. L["[Override]"] .. "|r " .. format(L["Loadout expects: %s"], assignedProfile))
        elseif not isSpecific and loadoutID > 0 then
            if autoCreate then
                self.autoLinkInfo:SetText("|cff888888" .. L["[Unassigned]"] .. "|r " .. L["Will auto-create on switch"])
            else
                self.autoLinkInfo:SetText("|cff888888" .. L["[Unassigned]"] .. "|r " .. L["Auto-create disabled"])
            end
        else
            self.autoLinkInfo:SetText("|cff888888" .. L["[Unassigned]"] .. "|r " .. L["No loadout detected"])
        end
    end
end

function CC:RefreshLoadoutAssignments()
    if not self.loadoutContent then return end
    
    local C = self.UI_COLORS
    local themeColor = C.theme
    

    if self.loadoutScroll then
        local scrollWidth = self.loadoutScroll:GetWidth()
        if scrollWidth and scrollWidth > 0 then
            self.loadoutContent:SetWidth(scrollWidth - 10)
        else
            self.loadoutContent:SetWidth(200)
        end
    end
    

    for _, child in ipairs({self.loadoutContent:GetChildren()}) do
        child:Hide()
        child:SetParent(nil)
    end
    
    local yOffset = 0
    local profiles = self:GetProfileList()
    local numSpecs = self:GetNumSpecs()
    
    for specIndex = 1, numSpecs do
        local _, specName, _, specIcon = C_SpecializationInfo.GetSpecializationInfo(specIndex)
        if specName then

            local specHeader = CreateFrame("Frame", nil, self.loadoutContent, "BackdropTemplate")
            specHeader:SetPoint("TOPLEFT", 0, -yOffset)
            specHeader:SetPoint("RIGHT", 0, 0)
            specHeader:SetHeight(24)
            DF.GUI:CreateElementBackdrop(specHeader, {
                outline = false,
                bgColor     = { 0.12, 0.12, 0.12, 1 },
            })
            
            local icon = specHeader:CreateTexture(nil, "ARTWORK")
            icon:SetSize(18, 18)
            icon:SetPoint("LEFT", 4, 0)
            icon:SetTexture(specIcon)
            
            local specText = specHeader:CreateFontString(nil, "OVERLAY", "DFFontNormal")
            specText:SetPoint("LEFT", icon, "RIGHT", 6, 0)
            specText:SetText(specName)
            specText:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
            
            yOffset = yOffset + 26
            

            local loadouts = self:GetSpecLoadouts(specIndex)
            

            local row = self:CreateLoadoutRow(self.loadoutContent, specIndex, 0, L["Spec Default"], profiles, yOffset)
            yOffset = yOffset + 24
            

            for _, loadout in ipairs(loadouts) do
                local row = self:CreateLoadoutRow(self.loadoutContent, specIndex, loadout.configID, loadout.name, profiles, yOffset)
                yOffset = yOffset + 24
            end
            
            yOffset = yOffset + 4
        end
    end
    
    self.loadoutContent:SetHeight(math.max(yOffset, 1))
end

function CC:CreateLoadoutRow(parent, specIndex, configID, loadoutName, profiles, yOffset)
    local C = self.UI_COLORS

    local row = CreateFrame("Frame", nil, parent)
    row:SetPoint("TOPLEFT", 12, -yOffset)
    row:SetPoint("RIGHT", -4, 0)
    row:SetHeight(22)
    


    local assignedProfile = self:GetProfileForLoadout(specIndex, configID, true)


    local function TruncText(text, maxLen)
        if not text or #text <= maxLen then return text or "" end
        return string.sub(text, 1, maxLen - 2) .. ".."
    end




    local CLEAR_KEY = "\0__df_clear__"




    local function BuildProfileOptions()
        local options = {}
        local order = {}
        local hasAssignment = self:GetProfileForLoadout(specIndex, configID, true)
        if hasAssignment then
            options[CLEAR_KEY] = { text = "|cff888888"..L["Clear Assignment"].."|r" }
            table.insert(order, CLEAR_KEY)
        else

            options[CLEAR_KEY] = { text = L["Not Set"] }
            table.insert(order, CLEAR_KEY)
        end
        for _, profileName in ipairs(self:GetProfileList()) do

            options[profileName] = { text = TruncText(profileName, 14) }
            table.insert(order, profileName)
        end
        options._order = order
        return options
    end


    local function GetAssigned()
        return self:GetProfileForLoadout(specIndex, configID, true) or CLEAR_KEY
    end

    local dropdown = DF.GUI:CreateDropdown(row, nil, BuildProfileOptions(), nil, nil,
        nil,
        GetAssigned,
        function(key)
            local profileName = (key ~= CLEAR_KEY) and key or nil
            CC:AssignProfileToLoadout(specIndex, configID, profileName)
            CC:RefreshLoadoutAssignments()
        end,
        { accent = CC.ACCENT, inline = true, optionsFunc = BuildProfileOptions })

    local dropBtn = dropdown
    dropBtn:ClearAllPoints()
    dropBtn:SetPoint("RIGHT", 0, 0)
    dropBtn:SetSize(115, 18)


    local nameText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    nameText:SetPoint("LEFT", 0, 0)
    nameText:SetPoint("RIGHT", dropBtn, "LEFT", -4, 0)
    nameText:SetJustifyH("LEFT")
    nameText:SetWordWrap(false)

    local displayName = loadoutName
    if #loadoutName > 12 then
        displayName = string.sub(loadoutName, 1, 10) .. ".."
    end
    nameText:SetText(displayName)
    nameText:SetTextColor(C.text.r, C.text.g, C.text.b)
    



    local openerBtn = select(1, dropBtn:GetChildren())
    if openerBtn then
        openerBtn:HookScript("OnEnter", function(btn)
            if assignedProfile then
                DF.GUI:ShowTooltip(btn, {
                    title = format(L["Profile: %s"], assignedProfile),
                    lines = { L["Click to change assignment"] },
                })
            elseif configID == 0 then
                DF.GUI:ShowTooltip(btn, {
                    title = L["No default profile set"],
                    lines = {
                        L["Click to assign a profile that activates"],
                        L["when switching to this spec"],
                    },
                })
            else
                DF.GUI:ShowTooltip(btn, {
                    title = L["Using spec default"],
                    lines = { L["Click to assign a specific profile"] },
                })
            end
        end)
        openerBtn:HookScript("OnLeave", function()
            DF.GUI:HideTooltip()
        end)
    end

    return row
end









function CC:ShowNewProfileDialog()
    DF.GUI:PromptName({
        title       = L["New Profile"],
        message     = L["Enter new profile name:"],
        acceptLabel = L["Create"],
        onAccept    = function(name)
            if name == "" then return end
            if CC:CreateProfile(name, CC:GetActiveProfileName()) then
                CC:RefreshProfilesPanel()
            end
        end,
    })
end

function CC:ShowCopyProfileDialog(sourceName)
    DF.GUI:PromptName({
        title       = L["Copy Profile"],
        message     = format(L["Enter name for copy of '%s':"], sourceName),
        default     = sourceName .. " Copy",
        acceptLabel = L["Copy"],
        onAccept    = function(name)
            if name == "" then return end
            if CC:CreateProfile(name, sourceName) then
                CC:RefreshProfilesPanel()
            end
        end,
    })
end

function CC:ShowRenameProfileDialog(oldName)
    DF.GUI:PromptName({
        title       = L["Rename Profile"],
        message     = format(L["Enter new name for '%s':"], oldName),
        default     = oldName,
        acceptLabel = L["Rename"],
        onAccept    = function(name)
            if name == "" or name == oldName then return end
            if CC:RenameProfile(oldName, name) then
                CC.selectedProfileName = name
                CC:RefreshProfilesPanel()
            end
        end,
    })
end

function CC:ShowDeleteProfileDialog(profileName)
    DF:ShowPopupAlert({
        title   = L["Delete Profile"],
        message = format(L["Delete profile '%s'?\n\nThis cannot be undone."], profileName),
        buttons = {
            {
                label = L["Delete"],
                onClick = function()
                    if CC:DeleteProfile(profileName) then
                        CC.selectedProfileName = nil
                        CC:RefreshProfilesPanel()
                    end
                end,
            },
            { label = L["Cancel"] },
        },
    })
end

function CC:ShowClearAllConfirmation()
    local bindingCount = self.profile and self.profile.bindings and #self.profile.bindings or 0
    local profileName = self.currentProfileName or "Default"
    
    if bindingCount == 0 then
        DF:Say(L["No bindings to clear."], nil, "WARN")
        return
    end
    
    DF:ShowPopupAlert({
        title   = L["Reset to Defaults"],
        message = format(L["Reset all bindings to defaults?\n\nThis will set:\n• Left Click = Target Unit\n• Right Click = Open Menu\n\n%sThis cannot be undone.%s"], "|c" .. DF.GUI:ToneHex("danger"), "|r"),
        buttons = {
            { label = L["Reset to Defaults"], onClick = function() CC:ResetBindingsToDefaults() end },
            { label = L["Cancel"] },
        },
        buttonWidth = 130,
    })
end



function CC:ResetBindingsToDefaults()
    if not self.profile then return end
    
    local count = #self.profile.bindings
    

    wipe(self.profile.bindings)
    


    table.insert(self.profile.bindings, {
        enabled = true,
        bindType = "mouse",
        button = "LeftButton",
        modifiers = "",
        actionType = "target",
        combat = "always",
        frames = { dandersFrames = true, otherFrames = true },
        fallback = { mouseover = false, target = false, selfCast = false },
    })
    

    table.insert(self.profile.bindings, {
        enabled = true,
        bindType = "mouse",
        button = "RightButton",
        modifiers = "",
        actionType = "menu",
        combat = "always",
        frames = { dandersFrames = true, otherFrames = true },
        fallback = { mouseover = false, target = false, selfCast = false },
    })
    

    self:RefreshKeyboardBindings()
    











    if not InCombatLockdown() then
        self:ApplyBindings()
    else
        self:Defer("bindingRefresh")
    end


    self:RefreshClickCastingUI()
    
    DF:Say(format(L["Reset bindings to defaults (Target + Menu). %d custom binding(s) removed."], count))
end

function CC:ShowExportDialog()
    local exportString = self:ExportProfile()
    
    if not exportString or exportString == "" then

        DF:ShowPopupAlert({
            title   = L["Export Failed"],
            tone    = "danger",
            message = L["Export failed. Please try again or check for errors."],
            buttons = { { label = L["OK"] } },
        })
        return
    end



    DF:ShowPopupInput({
        title       = L["Export Profile"],
        message     = L["Copy this string to share your profile:"],
        text        = exportString,
        multiline   = true,
        readOnly    = true,
        cancelLabel = L["Done"],
    })
end

function CC:ShowImportDialog()
    DF:ShowPopupInput({
        title       = L["Import Profile"],
        message     = L["Paste a profile string to import:"],
        multiline   = true,
        acceptLabel = L["Import"],
        onAccept    = function(importString)
            if not importString or importString == "" then return end
            local success, result = CC:ImportProfile(importString)
            if success then
                DF:Say(format(L["Profile imported: %s"], result))
                CC:RefreshProfilesPanel()
            elseif result then
                DF:Err(format(L["Import failed: %s"], result))
            else
                DF:Err(L["Import failed. Please try again or check for errors."])
            end
        end,
    })
end


