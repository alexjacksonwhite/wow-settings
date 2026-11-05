











local DF = DandersFrames
local L = DF.L
local format = string.format
local AutoProfilesUI = DF.AutoProfilesUI
local P = AutoProfilesUI._priv
local CONTENT_TYPES = P.CONTENT_TYPES
local CountDisplayedOverrides = P.CountDisplayedOverrides
local DeepCopyValue = P.DeepCopyValue
local GetOverrideTabId = P.GetOverrideTabId
local GroupOverridesByTab = P.GroupOverridesByTab
local KeyLabel = P.KeyLabel
local WalkOverrideDiff = P.WalkOverrideDiff






function AutoProfilesUI:BuildPage(GUI, pageFrame, db, Add, AddSpace)
    local self = AutoProfilesUI
    self:InitDefaults()
    
    local autoDb = DF.db.raidAutoProfiles
    

    if GUI.SelectedMode ~= "raid" then



        if pageFrame.autoDisabledOverlay then pageFrame.autoDisabledOverlay:Hide() end
        Add(GUI:CreateHeader(pageFrame.child, L["Raid Auto Layouts"]), 40, "both")
        Add(GUI:CreateLabel(pageFrame.child,
            L["Auto Layouts is a Raid-only feature. Switch to Raid mode to configure automatic layout switching based on content type and group size."],
            500, {r = 0.6, g = 0.6, b = 0.6}), 60, "both")
        return
    end




    local enableCheck = GUI:CreateCheckbox(pageFrame.child, L["Enable Raid Auto-Switching Layouts"],
        nil, nil,
        function() pageFrame:Refresh() end,
        function() return autoDb.enabled end,
        function(val)
            autoDb.enabled = val
            if not val then
                AutoProfilesUI:RemoveRuntimeProfile()
            else
                AutoProfilesUI:EvaluateAndApply()
            end
        end
    )
    Add(enableCheck, 30, "both")

    AddSpace(5, "both")







    local autoOff = not autoDb.enabled




    local statusContainer = CreateFrame("Frame", nil, pageFrame.child)
    statusContainer:SetSize(500, 55)
    DF.GUI:CreateElementBackdrop(statusContainer, {
        bgColor = { 0.1, 0.1, 0.1, 0.8 },
        borderColor = { 0.25, 0.25, 0.25, 1 },
    })
    
    local statusTitle = statusContainer:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    statusTitle:SetPoint("TOPLEFT", 10, -8)
    statusTitle:SetText(L["CURRENT STATUS"])
    statusTitle:SetTextColor(0.5, 0.5, 0.5)
    
    local statusLine1 = statusContainer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    statusLine1:SetPoint("TOPLEFT", 10, -24)
    
    local statusLine2 = statusContainer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    statusLine2:SetPoint("TOPLEFT", 10, -38)
    

    if not autoDb.enabled then
        statusLine1:SetText("|cff666666" .. L["Auto-switching disabled"] .. "|r")
        statusLine2:SetText("")
    elseif not IsInRaid() then
        statusLine1:SetText("|cff999999" .. L["Not in a raid group"] .. "|r")
        statusLine2:SetText("")
    else

        local contentType = DF:GetContentType()
        local raidSize = GetNumGroupMembers()


        local contentNames = {
            mythic = L["Mythic"],
            instanced = L["Instanced / PvP"],
            battleground = L["Instanced / PvP"],
            openWorld = L["Open World"],
            arena = L["Arena"],
        }
        local contentDisplay = contentNames[contentType] or L["Unknown"]


        local instanceName = select(1, GetInstanceInfo())
        local difficultyName = select(4, GetInstanceInfo())
        local contentDetail = ""
        if instanceName and instanceName ~= "" and contentType ~= "openWorld" then
            contentDetail = " |cff666666— " .. instanceName
            if difficultyName and difficultyName ~= "" then
                contentDetail = contentDetail .. " (" .. difficultyName .. ")"
            end
            contentDetail = contentDetail .. "|r"
        end

        statusLine1:SetText("|cff66ff66" .. L["Content:"] .. "|r |cffffffff" .. contentDisplay .. "|r" .. contentDetail .. "  |cff666666(" .. format(L["%d players"], raidSize) .. ")|r")


        local profile, profileKey = self:GetActiveProfile()
        if profile then
            local rangeText = ""
            if profileKey == "mythic" then
                rangeText = L["20 (Fixed)"]
            elseif profile.min and profile.max then
                rangeText = profile.min .. "-" .. profile.max
            end
            local overrideCount = CountDisplayedOverrides(profile.overrides)
            statusLine2:SetText("|cff66ff66" .. L["Layout:"] .. "|r |cffffffff\"" .. (profile.name or L["Unnamed"]) .. "\"|r |cff666666— " .. rangeText .. " · " .. format(overrideCount ~= 1 and L["%d overrides"] or L["%d override"], overrideCount) .. "|r")
        else
            statusLine2:SetText("|cff66ff66" .. L["Layout:"] .. "|r |cff999999" .. L["None active (using global settings)"] .. "|r")
        end
    end
    



    statusContainer:SetAlpha(autoOff and 0.4 or 1)

    Add(statusContainer, 60, "both")

    AddSpace(5, "both")
    



    local infoHeaderHeight = 28
    local infoBodyHeight = 206
    local infoCollapsed = autoDb.howItWorksCollapsed
    
    local infoContainer = CreateFrame("Frame", nil, pageFrame.child, "BackdropTemplate")
    infoContainer:SetSize(500, infoHeaderHeight + (infoCollapsed and 0 or infoBodyHeight))
    DF.GUI:CreateElementBackdrop(infoContainer, {
        bgColor     = { 0.15, 0.1, 0.05, 0.5 },
        borderColor = { 0.4, 0.25, 0.1, 0.5 },
    })
    

    local infoHeader = CreateFrame("Button", nil, infoContainer)
    infoHeader:SetPoint("TOPLEFT", 0, 0)
    infoHeader:SetPoint("TOPRIGHT", 0, 0)
    infoHeader:SetHeight(infoHeaderHeight)
    
    local infoArrow = infoHeader:CreateTexture(nil, "OVERLAY")
    infoArrow:SetPoint("LEFT", 10, 0)
    infoArrow:SetSize(12, 12)
    infoArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. (infoCollapsed and "chevron_right" or "expand_more") .. ".png")
    infoArrow:SetVertexColor(0.6, 0.6, 0.6)
    
    local howTitle = infoHeader:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    howTitle:SetPoint("LEFT", 28, 0)
    howTitle:SetText(L["How it works"])
    howTitle:SetTextColor(1, 1, 1)
    
    infoHeader:SetScript("OnEnter", function() infoArrow:SetVertexColor(1, 0.8, 0.2) end)
    infoHeader:SetScript("OnLeave", function() infoArrow:SetVertexColor(0.6, 0.6, 0.6) end)
    

    local infoBody = CreateFrame("Frame", nil, infoContainer)
    infoBody:SetPoint("TOPLEFT", 0, -infoHeaderHeight)
    infoBody:SetPoint("TOPRIGHT", 0, -infoHeaderHeight)
    infoBody:SetHeight(infoBodyHeight)
    if infoCollapsed then infoBody:Hide() end
    

    infoHeader:SetScript("OnClick", function()
        autoDb.howItWorksCollapsed = not autoDb.howItWorksCollapsed
        if autoDb.howItWorksCollapsed then
            infoArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
            infoBody:Hide()
        else
            infoArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
            infoBody:Show()
        end

        if pageFrame.Refresh then pageFrame:Refresh() end
    end)
    
    local yOff = -4
    

    local step1 = infoBody:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    step1:SetPoint("TOPLEFT", 10, yOff)
    step1:SetPoint("RIGHT", infoBody, "RIGHT", -10, 0)
    step1:SetJustifyH("LEFT")
    step1:SetText("|cffff8020" .. "1.|r " .. format(L["Create layouts below for different player ranges within each content type. Layouts only store settings that %sdiffer%s from your global settings — everything else is inherited automatically."], "|cffffffff", "|r"))
    step1:SetTextColor(0.65, 0.65, 0.65)
    yOff = yOff - 30
    

    local step2 = infoBody:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    step2:SetPoint("TOPLEFT", 10, yOff)
    step2:SetPoint("RIGHT", infoBody, "RIGHT", -10, 0)
    step2:SetJustifyH("LEFT")
    step2:SetText("|cffff8020" .. "2.|r " .. format(L["Click %sEdit Settings%s on a profile to customise it. This takes you to the settings tabs with an editing banner at the top. While editing, any setting you change is stored as an override for that profile only."], "|cffffffff", "|r"))
    step2:SetTextColor(0.65, 0.65, 0.65)
    yOff = yOff - 30
    

    local step3 = infoBody:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    step3:SetPoint("TOPLEFT", 10, yOff)
    step3:SetPoint("RIGHT", infoBody, "RIGHT", -10, 0)
    step3:SetJustifyH("LEFT")
    step3:SetText("|cffff8020" .. "3.|r " .. L["While editing, each setting shows its override status:"])
    step3:SetTextColor(0.65, 0.65, 0.65)
    yOff = yOff - 16
    

    local exRow1 = CreateFrame("Frame", nil, infoBody)
    exRow1:SetPoint("TOPLEFT", 24, yOff)
    exRow1:SetSize(460, 16)
    
    local ex1Check = exRow1:CreateTexture(nil, "OVERLAY")
    ex1Check:SetPoint("LEFT", 0, 0)
    ex1Check:SetSize(10, 10)
    ex1Check:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\check.png")
    ex1Check:SetVertexColor(0.3, 0.7, 0.3)
    
    local ex1Text = exRow1:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    ex1Text:SetPoint("LEFT", ex1Check, "RIGHT", 4, 0)
    ex1Text:SetText(format(L["%sGlobal: 80%s %s— Setting matches global, no override stored%s"], "|cff4db84d", "|r", "|cff666666", "|r"))
    yOff = yOff - 18
    

    local exRow2 = CreateFrame("Frame", nil, infoBody)
    exRow2:SetPoint("TOPLEFT", 24, yOff)
    exRow2:SetSize(460, 16)
    
    local ex2Star = exRow2:CreateTexture(nil, "OVERLAY")
    ex2Star:SetPoint("LEFT", 0, 0)
    ex2Star:SetSize(12, 12)
    ex2Star:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\dot.png")
    ex2Star:SetVertexColor(1, 0.8, 0.2)
    
    local ex2ResetBg = exRow2:CreateTexture(nil, "ARTWORK")
    ex2ResetBg:SetPoint("LEFT", ex2Star, "RIGHT", 4, 0)
    ex2ResetBg:SetSize(14, 14)
    ex2ResetBg:SetColorTexture(0.1, 0.1, 0.1, 0.8)
    
    local ex2Reset = exRow2:CreateTexture(nil, "OVERLAY")
    ex2Reset:SetPoint("CENTER", ex2ResetBg, "CENTER", 0, 0)
    ex2Reset:SetSize(10, 10)
    ex2Reset:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\refresh.png")
    ex2Reset:SetVertexColor(0.9, 0.45, 0.45)
    
    local ex2Text = exRow2:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    ex2Text:SetPoint("LEFT", ex2ResetBg, "RIGHT", 6, 0)
    ex2Text:SetText(format(L["%sModified%s %s— Setting differs from global. Click%s %sreset%s %sto revert.%s"], "|cffe6cc80", "|r", "|cff666666", "|r", "|cffffffff", "|r", "|cff666666", "|r"))
    yOff = yOff - 22
    

    local step4 = infoBody:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    step4:SetPoint("TOPLEFT", 10, yOff)
    step4:SetPoint("RIGHT", infoBody, "RIGHT", -10, 0)
    step4:SetJustifyH("LEFT")
    step4:SetText("|cffff8020" .. "4.|r " .. format(L["Click %sExit Editing%s when done. Your overrides are saved to the profile. If you change a setting back to match global, the override is automatically removed."], "|cffffffff", "|r"))
    step4:SetTextColor(0.65, 0.65, 0.65)
    yOff = yOff - 30
    

    local step5 = infoBody:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    step5:SetPoint("TOPLEFT", 10, yOff)
    step5:SetPoint("RIGHT", infoBody, "RIGHT", -10, 0)
    step5:SetJustifyH("LEFT")
    step5:SetText("|cffff8020" .. "5.|r " .. L["When you enter matching content, the layout's overrides are applied on top of your global settings. If no layout matches, global settings are used as-is."])
    step5:SetTextColor(0.65, 0.65, 0.65)
    
    Add(infoContainer, infoHeaderHeight + (infoCollapsed and 0 or infoBodyHeight), "both")
    
    AddSpace(GUI.Space.section, "both")
    



    local firstSection
    for _, ct in ipairs(CONTENT_TYPES) do
        local section = self:CreateContentTypeSection(GUI, pageFrame, ct)
        firstSection = firstSection or section

        Add(section, section.totalHeight, "both")
        AddSpace(8, "both")
    end














    if firstSection then
        if not pageFrame.autoDisabledOverlay then
            pageFrame.autoDisabledOverlay = GUI:CreateDisabledOverlay(pageFrame.child, {
                label = L["Auto Layouts is disabled"],
            })





            pageFrame.autoDisabledOverlay.Label:ClearAllPoints()
            pageFrame.autoDisabledOverlay.Label:SetPoint("TOP", 0, -40)
        end
        local overlay = pageFrame.autoDisabledOverlay
        overlay:ClearAllPoints()
        overlay:SetPoint("TOPLEFT", firstSection, "TOPLEFT", 0, 0)
        overlay:SetPoint("BOTTOMRIGHT", pageFrame.child, "BOTTOMRIGHT", 0, 0)
        overlay:SetShown(autoOff)
    elseif pageFrame.autoDisabledOverlay then
        pageFrame.autoDisabledOverlay:Hide()
    end
end


function AutoProfilesUI:CreateContentTypeSection(GUI, pageFrame, contentType)
    local self = AutoProfilesUI
    local autoDb = DF.db.raidAutoProfiles
    
    local profiles = self:GetProfiles(contentType.key)
    local numProfiles = #profiles
    

    local headerHeight = 32
    local rowHeight = 32
    local addButtonHeight = 32
    local bodyPadding = 10
    local bodyHeight = (numProfiles * rowHeight) + addButtonHeight + bodyPadding
    

    if contentType.key == "mythic" and numProfiles == 0 then
        bodyHeight = 60
    elseif contentType.isFixed and numProfiles > 0 then

        bodyHeight = (numProfiles * rowHeight) + bodyPadding
    end
    
    local section = CreateFrame("Frame", nil, pageFrame.child, "BackdropTemplate")
    section:SetSize(500, headerHeight)
    DF.GUI:CreateElementBackdrop(section, {
        bgColor     = { 0.12, 0.12, 0.12, 1 },
        borderColor = { 0.25, 0.25, 0.25, 1 },
    })
    section.expanded = true
    section.contentKey = contentType.key
    section.totalHeight = headerHeight + (section.expanded and bodyHeight or 0)
    

    local header = CreateFrame("Button", nil, section)
    header:SetPoint("TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", 0, 0)
    header:SetHeight(headerHeight)
    

    section.arrow = header:CreateTexture(nil, "OVERLAY")
    section.arrow:SetPoint("LEFT", 10, 0)
    section.arrow:SetSize(12, 12)
    section.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
    section.arrow:SetVertexColor(0.6, 0.6, 0.6)
    

    local titleText = header:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    titleText:SetPoint("LEFT", 28, 0)
    titleText:SetText(contentType.title)
    titleText:SetTextColor(1, 0.5, 0.2)
    

    local descText = header:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    descText:SetPoint("RIGHT", -10, 0)
    descText:SetText(contentType.description)
    descText:SetTextColor(0.5, 0.5, 0.5)
    

    section.body = CreateFrame("Frame", nil, section)
    section.body:SetPoint("TOPLEFT", 0, -headerHeight)
    section.body:SetPoint("TOPRIGHT", 0, -headerHeight)
    section.body:SetHeight(bodyHeight)
    

    header:SetScript("OnClick", function()
        section.expanded = not section.expanded
        if section.expanded then
            section.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
            section.body:Show()
            section.totalHeight = headerHeight + bodyHeight
        else
            section.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
            section.body:Hide()
            section.totalHeight = headerHeight
        end

        section.layoutHeight = section.totalHeight
        section:SetHeight(section.totalHeight)

        if pageFrame.RefreshStates then pageFrame:RefreshStates() end
    end)
    

    header:SetScript("OnEnter", function()
        section:SetBackdropColor(0.16, 0.16, 0.16, 1)
    end)
    header:SetScript("OnLeave", function()
        section:SetBackdropColor(0.12, 0.12, 0.12, 1)
    end)
    

    local y = -5
    for i, profile in ipairs(profiles) do
        local row = self:CreateProfileRow(GUI, pageFrame, section.body, contentType, profile, i)
        row:SetPoint("TOPLEFT", 10, y)
        row:SetPoint("TOPRIGHT", -10, y)
        y = y - rowHeight
    end
    

    if contentType.key == "mythic" and numProfiles == 0 then
        local emptyText = section.body:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        emptyText:SetPoint("TOP", 0, -10)
        emptyText:SetText("|cff666666" .. L["No layout set. Using global settings."] .. "|r")
        

        local addBtn = self:CreateAddButton(GUI, pageFrame, section.body, contentType)
        addBtn:SetPoint("TOPLEFT", 10, -32)
        addBtn:SetPoint("TOPRIGHT", -10, -32)
    elseif not contentType.isFixed then

        local addBtn = self:CreateAddButton(GUI, pageFrame, section.body, contentType)
        addBtn:SetPoint("TOPLEFT", 10, y - 5)
        addBtn:SetPoint("TOPRIGHT", -10, y - 5)
    end
    
    section:SetHeight(section.totalHeight)
    return section
end


function AutoProfilesUI:CreateProfileRow(GUI, pageFrame, parent, contentType, profile, index)
    local self = AutoProfilesUI
    
    local row = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    row:SetHeight(28)
    DF.GUI:CreateElementBackdrop(row, {
        outline = false,
        bgColor     = { 0.08, 0.08, 0.08, 1 },
    })
    





    local nameText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    nameText:SetPoint("LEFT", 10, 0)
    nameText:SetText(profile.name or L["Unnamed"])
    nameText:SetWidth(100)
    nameText:SetJustifyH("LEFT")




    local function ShowRowEditTip(owner)
        GUI:ShowTooltip(owner, {
            title = L["Click to edit"],
            lines = { L["Change this layout's name, or the player range that activates it."] },
        })
    end

    if not contentType.isFixed then
        local nameBtn = CreateFrame("Button", nil, row)
        nameBtn:SetPoint("LEFT", nameText, "LEFT", -2, 0)
        nameBtn:SetSize(104, 22)
        nameBtn:SetScript("OnEnter", function(self)
            nameText:SetTextColor(1, 0.8, 0.2)
            ShowRowEditTip(self)
        end)
        nameBtn:SetScript("OnLeave", function()
            nameText:SetTextColor(1, 1, 1)
            GUI:HideTooltip()
        end)
        nameBtn:SetScript("OnClick", function()
            AutoProfilesUI:ShowProfileDialog(contentType, profile, index, pageFrame)
        end)
    end
    

    local rangeBadge = CreateFrame("Button", nil, row, "BackdropTemplate")
    rangeBadge:SetSize(65, 18)
    rangeBadge:SetPoint("LEFT", 115, 0)
    DF.GUI:CreateElementBackdrop(rangeBadge, {
        bgColor     = { 0.18, 0.18, 0.18, 1 },
        borderColor = { 0.3, 0.3, 0.3, 1 },
    })
    
    local rangeText = rangeBadge:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    rangeText:SetPoint("CENTER")
    
    if contentType.isFixed then
        rangeText:SetText(L["20 (Fixed)"])
        rangeText:SetTextColor(0.5, 0.5, 0.5)
    else
        rangeText:SetText((profile.min or 1) .. " - " .. (profile.max or 40))
        rangeText:SetTextColor(0.7, 0.7, 0.7)
        

        rangeBadge:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(1, 0.5, 0.2, 1)
            rangeText:SetTextColor(1, 1, 1)
            ShowRowEditTip(self)
        end)
        rangeBadge:SetScript("OnLeave", function(self)
            self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
            rangeText:SetTextColor(0.7, 0.7, 0.7)
            GUI:HideTooltip()
        end)
        rangeBadge:SetScript("OnClick", function()

            AutoProfilesUI:ShowProfileDialog(contentType, profile, index, pageFrame)
        end)
    end
    


    local overrideCount = CountDisplayedOverrides(profile.overrides)
    
    local overrideText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    overrideText:SetPoint("LEFT", 190, 0)
    if overrideCount > 0 then
        overrideText:SetText("|cffffaa00*|r " .. format(overrideCount > 1 and L["%d overrides"] or L["%d override"], overrideCount))
        overrideText:SetTextColor(1, 0.67, 0)
    else
        overrideText:SetText("")
    end
    overrideText:SetWidth(80)
    overrideText:SetJustifyH("LEFT")


    if overrideCount > 0 then
        local overrideBtn = CreateFrame("Button", nil, row)
        overrideBtn:SetPoint("LEFT", overrideText, "LEFT", -4, 0)
        overrideBtn:SetSize(88, 22)

        overrideBtn:SetScript("OnEnter", function(self)
            overrideText:SetTextColor(1, 0.8, 0.2)
            local lines = { " " }
            local groups, unknownKeys = GroupOverridesByTab(profile.overrides)
            local tabOrder = {}
            for tabId in pairs(groups) do tinsert(tabOrder, tabId) end
            table.sort(tabOrder)






            local realRaid = (AutoProfilesUI:IsEditing() and AutoProfilesUI.globalSnapshot) or DF._realRaidDB or (DF.db and DF.db.raid)




            local MAX_LINES = 40
            local shown, truncated = 0, false
            local function canEmit()
                if shown >= MAX_LINES then truncated = true return false end
                shown = shown + 1
                return true
            end
            local budget = { n = nil }



            local function emitTT(indent, label, val)
                if not canEmit() then return end
                if val == nil then
                    lines[#lines + 1] = { text = indent .. label, color = { 0.6, 0.6, 0.6 } }
                else
                    lines[#lines + 1] = {
                        text  = indent .. label .. "  |cffffffff" .. val .. "|r",
                        color = { 0.8, 0.8, 0.8 },
                    }
                end
            end


            local function renderKey(key, lr, lg, lb)
                local value = profile.overrides[key]
                if type(value) == "table" and not (value.r and value.g and value.b) then
                    if not canEmit() then return end
                    lines[#lines + 1] = { text = "  " .. KeyLabel(key) .. ":", color = { lr, lg, lb } }
                    WalkOverrideDiff(value, realRaid and realRaid[key], "", "    ", 1, 8, budget, emitTT)
                else
                    if not canEmit() then return end
                    local displayVal
                    if type(value) == "boolean" then
                        displayVal = value and "true" or "false"
                    elseif type(value) == "table" then
                        displayVal = string.format("(%.1f, %.1f, %.1f)", value.r, value.g, value.b)
                    else
                        displayVal = tostring(value)
                    end
                    lines[#lines + 1] = { left = "  " .. KeyLabel(key), right = displayVal, color = { lr, lg, lb } }
                end
            end

            for _, tabId in ipairs(tabOrder) do
                if not canEmit() then break end
                local group = groups[tabId]
                lines[#lines + 1] = {
                    text  = group.tabLabel .. " (" .. #group.keys .. ")",
                    color = { 1, 0.67, 0 },
                }
                table.sort(group.keys)
                for _, key in ipairs(group.keys) do
                    renderKey(key, 0.8, 0.8, 0.8)
                    if truncated then break end
                end
                if truncated then break end
            end

            if #unknownKeys > 0 and not truncated and canEmit() then
                lines[#lines + 1] = { text = format(L["Other (%d)"], #unknownKeys), color = { 0.5, 0.5, 0.5 } }
                table.sort(unknownKeys)
                for _, key in ipairs(unknownKeys) do
                    renderKey(key, 0.5, 0.5, 0.5)
                    if truncated then break end
                end
            end

            lines[#lines + 1] = " "
            if truncated then
                lines[#lines + 1] = { text = L["Too many to show here."], color = { 1, 0.6, 0.2 } }
            end


            lines[#lines + 1] = {
                text  = L["Use /df debug overrides for the full list — active layout, or Edit one to inspect it."],
                color = { 0.4, 0.4, 0.4 },
            }

            GUI:ShowTooltip(self, {
                title = L["Override Details"],
                tone  = "caution",
                lines = lines,
            })
        end)

        overrideBtn:SetScript("OnLeave", function()
            overrideText:SetTextColor(1, 0.67, 0)
            GUI:HideTooltip()
        end)
    end




    local copyBtn = CreateFrame("Button", nil, row, "BackdropTemplate")
    copyBtn:SetPoint("RIGHT", -120, 0)
    GUI:StyleButton(copyBtn, { width = 55, height = 20, text = L["Copy To"] })

    copyBtn:SetScript("OnClick", function()
        AutoProfilesUI:ShowCopyDialog(contentType, profile, index, pageFrame)
    end)







    if AutoProfilesUI.activeRuntimeProfile == profile then
        local unlockBtn = CreateFrame("Button", nil, row, "BackdropTemplate")
        unlockBtn:SetSize(80, 20)
        unlockBtn:SetPoint("RIGHT", copyBtn, "LEFT", -6, 0)

        GUI:StyleButton(unlockBtn, { accent = { r = 1, g = 0.5, b = 0.2 } })

        local unlockIcon = unlockBtn:CreateTexture(nil, "OVERLAY")
        unlockIcon:SetSize(12, 12)
        unlockBtn.Icon = unlockIcon

        local unlockText = unlockBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        unlockText:SetPoint("CENTER", unlockBtn, "CENTER", 8, 0)
        unlockIcon:SetPoint("RIGHT", unlockText, "LEFT", -4, 0)
        unlockText:SetTextColor(0.9, 0.9, 0.9)
        unlockBtn.Text = unlockText

        local function RefreshUnlockBtn()
            local locked = DF:GetRaidDB().raidLocked
            unlockText:SetText(locked and L["Unlock"] or L["Lock"])
            unlockIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. (locked and "lock" or "lock_open") .. ".png")
            unlockIcon:SetVertexColor(0.9, 0.9, 0.9)
            unlockBtn:SetActive(not locked)
        end
        RefreshUnlockBtn()

        unlockBtn:HookScript("OnEnter", function(self)
            GUI:ShowTooltip(self, {
                title = L["Unlock to Move"],
                tone = "warning",
                lines = {
                    L["Unlock this layout's frames to drag them. Changes save to this layout."],
                },
            })
        end)
        unlockBtn:HookScript("OnLeave", function()
            GUI:HideTooltip()
        end)
        unlockBtn:SetScript("OnClick", function()
            local locked = DF:GetRaidDB().raidLocked
            if locked then
                if InCombatLockdown() then
                    DF:Err("Cannot unlock during combat.")
                    return
                end



                local alreadyEditingThis = AutoProfilesUI:IsEditing()
                    and AutoProfilesUI.editingProfile == profile
                if not alreadyEditingThis then


                    if AutoProfilesUI:EnterEditing(contentType.key, index) == false then return end
                    DF.raidLayoutEditUnlock = true
                end
                if DF.UnlockRaidFrames then DF:UnlockRaidFrames() end
            else
                if DF.LockRaidFrames then DF:LockRaidFrames() end
            end
            RefreshUnlockBtn()
        end)
    end



    local editBtn = CreateFrame("Button", nil, row, "BackdropTemplate")
    editBtn:SetSize(75, 20)
    editBtn:SetPoint("RIGHT", -40, 0)
    GUI:StyleButton(editBtn, {
        text = L["Edit Settings"],
        accent = { r = 1, g = 0.5, b = 0.2 },
    })
    editBtn:SetScript("OnClick", function(self)
        if self.dfDisabled then return end
        AutoProfilesUI:EnterEditing(contentType.key, index)
    end)











    local blockEdit = (self.activeRuntimeProfile ~= profile)
        and (self.activeRuntimeProfile ~= nil or IsInRaid())
    if blockEdit then
        local tipLine
        if self.activeRuntimeProfile then
            tipLine = L["Only the active layout can be edited\nwhile auto layouts are running."]
        else
            tipLine = L["While in a raid group you can only edit the active layout. Leave the raid group to edit other layouts."]
        end
        editBtn:SetDisabled(true)
        editBtn:HookScript("OnEnter", function(btn)
            GUI:ShowTooltip(btn, {
                title = L["Cannot Edit"],
                tone = "danger",
                lines = { tipLine },
            })
        end)
        editBtn:HookScript("OnLeave", function()
            GUI:HideTooltip()
        end)
    end


    local deleteBtn = CreateFrame("Button", nil, row, "BackdropTemplate")
    deleteBtn:SetSize(22, 20)
    deleteBtn:SetPoint("RIGHT", -10, 0)
    GUI:StyleButton(deleteBtn, {
        accent = { r = 0.8, g = 0.2, b = 0.2 },
        icon = {
            texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\delete.png",
            size = 12,
            color = { r = 0.6, g = 0.6, b = 0.6 },
        },
    })

    deleteBtn:HookScript("OnEnter", function(self)
        self.Icon:SetVertexColor(1, 0.3, 0.3)
        GUI:ShowTooltip(self, { title = L["Delete Layout"] })
    end)
    deleteBtn:HookScript("OnLeave", function(self)
        self.Icon:SetVertexColor(0.6, 0.6, 0.6)
        GUI:HideTooltip()
    end)
    deleteBtn:SetScript("OnClick", function()
        DF:ShowPopupAlert({
            title   = L["Delete Layout"],
            message = format(L["Delete layout \"%s\"?"], profile.name),
            buttons = {
                {
                    label = L["Delete"],
                    onClick = function()
                        AutoProfilesUI:DeleteProfile(contentType.key, index)
                        if pageFrame.Refresh then pageFrame:Refresh() end
                    end,
                },
                { label = L["Cancel"] },
            },
        })
    end)
    
    return row
end


function AutoProfilesUI:CreateAddButton(GUI, pageFrame, parent, contentType)
    local self = AutoProfilesUI
    
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetHeight(24)

    GUI:StyleButton(btn, { height = 24, icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\add.png", size = 14 }, text = L["Add Layout"] })

    btn:SetScript("OnClick", function()
        if contentType.key == "mythic" then

            AutoProfilesUI:CreateProfile("mythic", "Mythic Setup")
            if pageFrame.Refresh then pageFrame:Refresh() end
        else

            AutoProfilesUI:ShowProfileDialog(contentType, nil, nil, pageFrame)
        end
    end)
    
    return btn
end






local profileDialog = nil

function AutoProfilesUI:CreateProfileDialog()
    if profileDialog then return profileDialog end
    

    local dialog = CreateFrame("Frame", "DandersAutoProfileDialog", UIParent, "BackdropTemplate")


    if DF.GUI and DF.GUI.RegisterScaledSurface then DF.GUI:RegisterScaledSurface(dialog) end
    dialog:SetSize(360, 240)
    dialog:SetPoint("CENTER", DF.GUIFrame or UIParent, "CENTER", 0, 0)
    DF.GUI:CreatePanelBackdrop(dialog, { bgAlpha = 0.98, borderColor = { 0, 0, 0, 1 } })
    dialog:SetFrameStrata("FULLSCREEN_DIALOG")
    dialog:SetFrameLevel(100)
    dialog:EnableMouse(true)
    dialog:SetMovable(true)
    dialog:RegisterForDrag("LeftButton")
    dialog:SetScript("OnDragStart", dialog.StartMoving)
    dialog:SetScript("OnDragStop", dialog.StopMovingOrSizing)
    dialog:Hide()


    local title = dialog:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    title:SetPoint("TOPLEFT", 12, -12)
    title:SetTextColor(0.9, 0.9, 0.9)
    dialog.title = title


    local closeBtn = DF.GUI:CreateCloseButton(dialog, { onClick = function() dialog:Hide() end })
    closeBtn:SetPoint("TOPRIGHT", -6, -6)
    



    local nameLabel = dialog:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    nameLabel:SetPoint("TOPLEFT", 12, -40)
    nameLabel:SetText(L["Layout Name"])
    nameLabel:SetTextColor(0.6, 0.6, 0.6)
    dialog.nameLabel = nameLabel

    local nameInput = CreateFrame("EditBox", nil, dialog, "BackdropTemplate")
    nameInput:SetSize(336, 26)
    nameInput:SetPoint("TOPLEFT", 12, -56)
    DF.GUI:StyleEditBox(nameInput, {})
    nameInput:SetAutoFocus(false)
    nameInput:SetMaxLetters(30)
    nameInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    nameInput:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    nameInput:SetScript("OnTextChanged", function(self)
        AutoProfilesUI:ValidateDialog()
    end)
    dialog.nameInput = nameInput
    



    local rangeLabel = dialog:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    rangeLabel:SetPoint("TOPLEFT", 12, -92)
    rangeLabel:SetText(L["Player Range"])
    rangeLabel:SetTextColor(0.6, 0.6, 0.6)
    dialog.rangeLabel = rangeLabel


    local rangeDisplay = dialog:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    rangeDisplay:SetPoint("TOPRIGHT", -12, -92)
    rangeDisplay:SetTextColor(1, 0.5, 0.2)
    dialog.rangeDisplay = rangeDisplay
    



    local slider = DF.GUI:CreateRangeSlider(dialog, {
        width = 336,
        accent = { r = 1, g = 0.5, b = 0.2 },
        minRange = 1, maxRange = 40,
        lo = dialog.currentMin or 1, hi = dialog.currentMax or 40,
        scaleLabels = {1, 10, 20, 30, 40}, scaleMin = 1, scaleMax = 40,
        display = rangeDisplay,
        formatOne   = function(v) return format(L["%d players"], v) end,
        formatRange = function(lo, hi) return format(L["%d - %d players"], lo, hi) end,
        onChange = function(lo, hi)
            dialog.currentMin, dialog.currentMax = lo, hi
            AutoProfilesUI:ValidateDialog()
        end,
    })
    slider:SetPoint("TOPLEFT", 12, -112)
    dialog.sliderTrack = slider

    dialog.UpdateSliderVisuals = function()
        local ct = dialog.contentType
        if not ct then return end
        slider:SetRange(ct.minRange, ct.maxRange)
        slider:SetValues(dialog.currentMin or ct.minRange, dialog.currentMax or ct.maxRange)
        AutoProfilesUI:ValidateDialog()
    end
    



    local validationIcon = dialog:CreateTexture(nil, "OVERLAY")
    validationIcon:SetSize(14, 14)
    validationIcon:SetPoint("TOPLEFT", 12, -152)
    dialog.validationIcon = validationIcon
    
    local validationMsg = dialog:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    validationMsg:SetPoint("LEFT", validationIcon, "RIGHT", 6, 0)
    validationMsg:SetWidth(310)
    validationMsg:SetJustifyH("LEFT")
    dialog.validationMsg = validationMsg
    



    local cancelBtn = CreateFrame("Button", nil, dialog, "BackdropTemplate")
    cancelBtn:SetPoint("BOTTOMLEFT", 12, 12)
    DF.GUI:StyleButton(cancelBtn, { width = 80, height = 26, text = L["Cancel"] })
    cancelBtn:SetScript("OnClick", function()
        dialog:Hide()
    end)

    local createBtn = CreateFrame("Button", nil, dialog, "BackdropTemplate")
    createBtn:SetPoint("BOTTOMRIGHT", -12, 12)


    DF.GUI:StyleButton(createBtn, {
        width = 100, height = 26, text = L["Create Layout"],
        primary = true, accent = { r = 1, g = 0.5, b = 0.2 },
    })
    dialog.createBtnText = createBtn.Text

    createBtn:SetScript("OnClick", function(self)
        if self.dfDisabled then return end
        AutoProfilesUI:SubmitDialog()
    end)
    dialog.createBtn = createBtn

    profileDialog = dialog
    return dialog
end

function AutoProfilesUI:ShowProfileDialog(contentType, profile, profileIndex, pageFrame)
    local dialog = self:CreateProfileDialog()
    

    if DF.GUIFrame then
        dialog:ClearAllPoints()
        dialog:SetPoint("CENTER", DF.GUIFrame, "CENTER", 0, 0)
    end
    

    dialog.contentType = contentType
    dialog.profile = profile
    dialog.profileIndex = profileIndex
    dialog.pageFrame = pageFrame
    dialog.isEditMode = (profile ~= nil)
    

    if dialog.isEditMode then





        dialog.title:SetText(L["Edit Layout"])
        dialog.createBtnText:SetText(L["Save Changes"])
        dialog.nameLabel:Show()
        dialog.nameInput:Show()
        dialog.rangeLabel:ClearAllPoints()
        dialog.rangeLabel:SetPoint("TOPLEFT", 12, -92)
        dialog.sliderTrack:ClearAllPoints()
        dialog.sliderTrack:SetPoint("TOPLEFT", 12, -112)
        dialog.validationIcon:ClearAllPoints()
        dialog.validationIcon:SetPoint("TOPLEFT", 12, -152)
        dialog:SetHeight(220)
    else
        dialog.title:SetText(L["Add Layout"])
        dialog.createBtnText:SetText(L["Create Layout"])
        dialog.nameLabel:Show()
        dialog.nameInput:Show()

        dialog.rangeLabel:ClearAllPoints()
        dialog.rangeLabel:SetPoint("TOPLEFT", 12, -92)
        dialog.sliderTrack:ClearAllPoints()
        dialog.sliderTrack:SetPoint("TOPLEFT", 12, -112)
        dialog.validationIcon:ClearAllPoints()
        dialog.validationIcon:SetPoint("TOPLEFT", 12, -152)
        dialog:SetHeight(220)
    end
    

    if dialog.isEditMode then
        dialog.nameInput:SetText(profile.name or "")
        dialog.currentMin = profile.min or contentType.minRange
        dialog.currentMax = profile.max or contentType.maxRange
    else
        dialog.nameInput:SetText("")
        local existingProfiles = self:GetProfiles(contentType.key)
        dialog.currentMin, dialog.currentMax = self:SuggestRange(contentType, existingProfiles)
    end
    

    dialog.UpdateSliderVisuals()
    self:ValidateDialog()
    dialog:Show()
    



    dialog.nameInput:SetFocus()
end

function AutoProfilesUI:SuggestRange(contentType, existingProfiles)
    if #existingProfiles == 0 then
        return 1, 20
    end
    
    local sorted = {}
    for _, p in ipairs(existingProfiles) do
        table.insert(sorted, {min = p.min, max = p.max})
    end
    table.sort(sorted, function(a, b) return a.min < b.min end)
    
    if sorted[1].min > contentType.minRange then
        return contentType.minRange, sorted[1].min - 1
    end
    
    for i = 1, #sorted - 1 do
        if sorted[i].max + 1 < sorted[i + 1].min then
            return sorted[i].max + 1, sorted[i + 1].min - 1
        end
    end
    
    if sorted[#sorted].max < contentType.maxRange then
        return sorted[#sorted].max + 1, contentType.maxRange
    end
    
    return contentType.minRange, contentType.maxRange
end

function AutoProfilesUI:ValidateDialog()
    local dialog = profileDialog
    if not dialog or not dialog:IsShown() then return false end
    
    local contentType = dialog.contentType
    local isValid = true
    local errorMsg = nil
    
    local name = strtrim(dialog.nameInput:GetText() or "")
    local minVal = dialog.currentMin or 1
    local maxVal = dialog.currentMax or 40
    






    if name == "" then
        isValid = false
        errorMsg = L["Enter a profile name"]
    else
        local profiles = self:GetProfiles(contentType.key)
        for i, p in ipairs(profiles) do
            if not (dialog.isEditMode and i == dialog.profileIndex)
                and p.name and p.name:lower() == name:lower() then
                isValid = false
                errorMsg = L["A profile with this name already exists"]
                break
            end
        end
    end


    if isValid then
        local excludeIndex = dialog.isEditMode and dialog.profileIndex or nil
        local overlap = self:CheckRangeOverlap(contentType.key, minVal, maxVal, excludeIndex)
        if overlap then
            isValid = false
            errorMsg = format(L["Overlaps with \"%s\" (%d-%d)"], overlap.name, overlap.min, overlap.max)
        end
    end


    if isValid then
        dialog.validationIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\check.png")
        dialog.validationIcon:SetVertexColor(0.3, 0.85, 0.3)
        dialog.validationMsg:SetText(L["Valid range"])
        dialog.validationMsg:SetTextColor(0.3, 0.85, 0.3)
    elseif errorMsg then
        dialog.validationIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
        dialog.validationIcon:SetVertexColor(0.85, 0.3, 0.3)
        dialog.validationMsg:SetText(errorMsg)
        dialog.validationMsg:SetTextColor(0.85, 0.3, 0.3)
    else
        dialog.validationIcon:SetTexture(nil)
        dialog.validationMsg:SetText("")
    end
    


    dialog.createBtn:SetDisabled(not isValid)

    return isValid
end

function AutoProfilesUI:SubmitDialog()
    local dialog = profileDialog
    if not dialog then return end
    
    local name = strtrim(dialog.nameInput:GetText() or "")
    local minVal = dialog.currentMin
    local maxVal = dialog.currentMax
    local contentType = dialog.contentType
    
    local success, err
    if dialog.isEditMode then





        success, err = self:RenameProfile(contentType.key, dialog.profileIndex, name)
        if success then
            success, err = self:UpdateProfileRange(contentType.key, dialog.profileIndex, minVal, maxVal)
        end
    else
        success, err = self:CreateProfile(contentType.key, name, minVal, maxVal)
    end
    
    if success then
        dialog:Hide()
        if dialog.pageFrame and dialog.pageFrame.Refresh then
            dialog.pageFrame:Refresh()
        end

        self:EvaluateAndApply()
    else
        dialog.validationIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
        dialog.validationIcon:SetVertexColor(0.85, 0.3, 0.3)
        dialog.validationMsg:SetText(err or L["Unknown error"])
        dialog.validationMsg:SetTextColor(0.85, 0.3, 0.3)
    end
end





local copyDialog = nil

function AutoProfilesUI:CreateCopyDialog()
    if copyDialog then return copyDialog end

    local dialog = CreateFrame("Frame", "DandersAutoProfileCopyDialog", UIParent, "BackdropTemplate")
    if DF.GUI and DF.GUI.RegisterScaledSurface then DF.GUI:RegisterScaledSurface(dialog) end
    dialog:SetSize(360, 280)
    dialog:SetPoint("CENTER", DF.GUIFrame or UIParent, "CENTER", 0, 0)
    DF.GUI:CreatePanelBackdrop(dialog, { bgAlpha = 0.98, borderColor = { 0, 0, 0, 1 } })
    dialog:SetFrameStrata("FULLSCREEN_DIALOG")
    dialog:SetFrameLevel(100)
    dialog:EnableMouse(true)
    dialog:SetMovable(true)
    dialog:RegisterForDrag("LeftButton")
    dialog:SetScript("OnDragStart", dialog.StartMoving)
    dialog:SetScript("OnDragStop", dialog.StopMovingOrSizing)
    dialog:Hide()


    local title = dialog:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    title:SetPoint("TOPLEFT", 12, -12)
    title:SetText(L["Copy Layout"])
    title:SetTextColor(0.9, 0.9, 0.9)
    dialog.title = title


    local closeBtn = DF.GUI:CreateCloseButton(dialog, { onClick = function() dialog:Hide() end })
    closeBtn:SetPoint("TOPRIGHT", -6, -6)




    local nameLabel = dialog:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    nameLabel:SetPoint("TOPLEFT", 12, -40)
    nameLabel:SetText(L["Layout Name"])
    nameLabel:SetTextColor(0.6, 0.6, 0.6)

    local nameInput = CreateFrame("EditBox", nil, dialog, "BackdropTemplate")
    nameInput:SetSize(336, 26)
    nameInput:SetPoint("TOPLEFT", 12, -56)
    DF.GUI:StyleEditBox(nameInput, {})
    nameInput:SetAutoFocus(false)
    nameInput:SetMaxLetters(30)
    nameInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    nameInput:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    nameInput:SetScript("OnTextChanged", function()
        AutoProfilesUI:ValidateCopyDialog()
    end)
    dialog.nameInput = nameInput




    local destLabel = dialog:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    destLabel:SetPoint("TOPLEFT", 12, -92)
    destLabel:SetText(L["Copy To"])
    destLabel:SetTextColor(0.6, 0.6, 0.6)

    local destButtons = {}
    local buttonWidth = 106
    local buttonSpacing = 6
    local startX = 12

    for i, ct in ipairs(CONTENT_TYPES) do
        local btn = CreateFrame("Button", nil, dialog, "BackdropTemplate")


        DF.GUI:StyleButton(btn, { width = buttonWidth, height = 24 })
        btn:SetPoint("TOPLEFT", startX + (i - 1) * (buttonWidth + buttonSpacing), -108)

        local btnText = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        btnText:SetPoint("CENTER")
        btnText:SetText(ct.title)
        btnText:SetTextColor(0.6, 0.6, 0.6)

        btn.contentType = ct
        btn.label = btnText

        btn:SetScript("OnClick", function(self)
            dialog.selectedDest = self.contentType.key
            AutoProfilesUI:UpdateCopyDestButtons()
            AutoProfilesUI:UpdateCopyRangeVisibility()
            AutoProfilesUI:ValidateCopyDialog()
        end)



        btn:HookScript("OnEnter", function(self)
            if self.contentType.key == "mythic" then
                local mythicProfile = DF.db.raidAutoProfiles.mythic.profile
                if mythicProfile then
                    DF.GUI:ShowTooltip(self, {
                        title = L["Will replace existing Mythic layout"],
                        tone = "warning",
                        lines = {
                            format(L["\"%s\" will be overwritten."], mythicProfile.name),
                        },
                    })
                end
            end
        end)

        btn:HookScript("OnLeave", function(self)
            DF.GUI:HideTooltip()
        end)

        destButtons[i] = btn
    end
    dialog.destButtons = destButtons




    local rangeLabel = dialog:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    rangeLabel:SetPoint("TOPLEFT", 12, -144)
    rangeLabel:SetText(L["Player Range"])
    rangeLabel:SetTextColor(0.6, 0.6, 0.6)
    dialog.rangeLabel = rangeLabel

    local rangeDisplay = dialog:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    rangeDisplay:SetPoint("TOPRIGHT", -12, -144)
    rangeDisplay:SetTextColor(1, 0.5, 0.2)
    dialog.rangeDisplay = rangeDisplay



    local slider = DF.GUI:CreateRangeSlider(dialog, {
        width = 336,
        accent = { r = 1, g = 0.5, b = 0.2 },
        minRange = 1, maxRange = 40,
        lo = dialog.currentMin or 1, hi = dialog.currentMax or 40,
        scaleLabels = {1, 10, 20, 30, 40}, scaleMin = 1, scaleMax = 40,
        display = rangeDisplay,
        formatOne   = function(v) return format(L["%d players"], v) end,
        formatRange = function(lo, hi) return format(L["%d - %d players"], lo, hi) end,
        onChange = function(lo, hi)
            dialog.currentMin, dialog.currentMax = lo, hi
            AutoProfilesUI:ValidateCopyDialog()
        end,
    })
    slider:SetPoint("TOPLEFT", 12, -164)
    dialog.sliderTrack = slider

    dialog.UpdateSliderVisuals = function()
        slider:SetRange(1, 40)
        slider:SetValues(dialog.currentMin or 1, dialog.currentMax or 40)
        AutoProfilesUI:ValidateCopyDialog()
    end


    local mythicFixedLabel = dialog:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    mythicFixedLabel:SetPoint("TOPLEFT", 12, -155)
    mythicFixedLabel:SetText(L["Fixed at 20 players (Mythic)"])
    mythicFixedLabel:SetTextColor(0.5, 0.5, 0.5)
    mythicFixedLabel:Hide()
    dialog.mythicFixedLabel = mythicFixedLabel




    local validationIcon = dialog:CreateTexture(nil, "OVERLAY")
    validationIcon:SetSize(14, 14)
    validationIcon:SetPoint("TOPLEFT", 12, -200)
    dialog.validationIcon = validationIcon

    local validationMsg = dialog:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    validationMsg:SetPoint("LEFT", validationIcon, "RIGHT", 6, 0)
    validationMsg:SetWidth(310)
    validationMsg:SetJustifyH("LEFT")
    dialog.validationMsg = validationMsg




    local cancelBtn = CreateFrame("Button", nil, dialog, "BackdropTemplate")
    cancelBtn:SetPoint("BOTTOMLEFT", 12, 12)
    DF.GUI:StyleButton(cancelBtn, { width = 80, height = 26, text = L["Cancel"] })
    cancelBtn:SetScript("OnClick", function()
        dialog:Hide()
    end)

    local createBtn = CreateFrame("Button", nil, dialog, "BackdropTemplate")
    createBtn:SetPoint("BOTTOMRIGHT", -12, 12)


    DF.GUI:StyleButton(createBtn, {
        width = 100, height = 26, text = L["Copy Layout"],
        primary = true, accent = { r = 1, g = 0.5, b = 0.2 },
    })
    dialog.createBtnText = createBtn.Text

    createBtn:SetScript("OnClick", function(self)
        if self.dfDisabled then return end
        AutoProfilesUI:SubmitCopyDialog()
    end)
    dialog.createBtn = createBtn

    copyDialog = dialog
    return dialog
end

function AutoProfilesUI:UpdateCopyDestButtons()
    local dialog = copyDialog
    if not dialog then return end

    for _, btn in ipairs(dialog.destButtons) do
        local isSelected = btn.contentType.key == dialog.selectedDest

        btn:SetActive(isSelected)

        if isSelected then
            local a = (DF.GUI.GetThemeColor and DF.GUI.GetThemeColor()) or { r = 1, g = 0.5, b = 0.2 }
            btn.label:SetTextColor(a.r, a.g, a.b)
        else
            btn.label:SetTextColor(0.6, 0.6, 0.6)
        end
    end
end

function AutoProfilesUI:UpdateCopyRangeVisibility()
    local dialog = copyDialog
    if not dialog then return end

    local isMythic = dialog.selectedDest == "mythic"

    if isMythic then
        dialog.rangeLabel:Hide()
        dialog.rangeDisplay:Hide()
        dialog.sliderTrack:Hide()
        dialog.mythicFixedLabel:Show()

        dialog.validationIcon:ClearAllPoints()
        dialog.validationIcon:SetPoint("TOPLEFT", 12, -175)
        dialog:SetHeight(250)
    else
        dialog.rangeLabel:Show()
        dialog.rangeDisplay:Show()
        dialog.sliderTrack:Show()
        dialog.mythicFixedLabel:Hide()
        dialog.validationIcon:ClearAllPoints()
        dialog.validationIcon:SetPoint("TOPLEFT", 12, -200)
        dialog:SetHeight(280)
    end
end

function AutoProfilesUI:ShowCopyDialog(contentType, profile, index, pageFrame)
    local dialog = self:CreateCopyDialog()


    if DF.GUIFrame then
        dialog:ClearAllPoints()
        dialog:SetPoint("CENTER", DF.GUIFrame, "CENTER", 0, 0)
    end


    dialog.sourceContentType = contentType.key
    dialog.sourceProfile = profile
    dialog.pageFrame = pageFrame


    dialog.nameInput:SetText(format(L["%s (Copy)"], profile.name or L["Unnamed"]))


    dialog.selectedDest = contentType.key


    if contentType.isFixed then
        dialog.currentMin = 1
        dialog.currentMax = 40
    else
        dialog.currentMin = profile.min or 1
        dialog.currentMax = profile.max or 40
    end


    self:UpdateCopyDestButtons()
    self:UpdateCopyRangeVisibility()
    dialog.UpdateSliderVisuals()
    self:ValidateCopyDialog()
    dialog:Show()
    dialog.nameInput:SetFocus()
end

function AutoProfilesUI:ValidateCopyDialog()
    local dialog = copyDialog
    if not dialog or not dialog:IsShown() then return false end

    local isValid = true
    local errorMsg = nil
    local name = strtrim(dialog.nameInput:GetText() or "")
    local destKey = dialog.selectedDest

    if not destKey then
        isValid = false
        errorMsg = L["Select a destination"]
    elseif name == "" then
        isValid = false
        errorMsg = L["Enter a layout name"]
    else

        local profiles = self:GetProfiles(destKey)
        for _, p in ipairs(profiles) do
            if p.name:lower() == name:lower() then
                if destKey == "mythic" then

                    break
                end
                isValid = false
                errorMsg = format(L["A layout with this name already exists in %s"], destKey)
                break
            end
        end


        if isValid and destKey ~= "mythic" then
            local minVal = dialog.currentMin or 1
            local maxVal = dialog.currentMax or 40
            local overlap = self:CheckRangeOverlap(destKey, minVal, maxVal)
            if overlap then
                isValid = false
                errorMsg = format(L["Overlaps with \"%s\" (%d-%d)"], overlap.name, overlap.min, overlap.max)
            end
        end
    end


    if isValid then
        dialog.validationIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\check.png")
        dialog.validationIcon:SetVertexColor(0.3, 0.85, 0.3)
        if destKey == "mythic" and DF.db.raidAutoProfiles.mythic.profile then
            dialog.validationMsg:SetText(L["Will replace existing Mythic layout"])
            dialog.validationMsg:SetTextColor(1, 0.67, 0)
        else
            dialog.validationMsg:SetText(L["Ready to copy"])
            dialog.validationMsg:SetTextColor(0.3, 0.85, 0.3)
        end
    elseif errorMsg then
        dialog.validationIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
        dialog.validationIcon:SetVertexColor(0.85, 0.3, 0.3)
        dialog.validationMsg:SetText(errorMsg)
        dialog.validationMsg:SetTextColor(0.85, 0.3, 0.3)
    else
        dialog.validationIcon:SetTexture(nil)
        dialog.validationMsg:SetText("")
    end



    dialog.createBtn:SetDisabled(not isValid)

    return isValid
end

function AutoProfilesUI:SubmitCopyDialog()
    local dialog = copyDialog
    if not dialog then return end

    local name = strtrim(dialog.nameInput:GetText() or "")
    local destKey = dialog.selectedDest
    local sourceProfile = dialog.sourceProfile


    local copiedOverrides = {}
    if sourceProfile.overrides then
        for k, v in pairs(sourceProfile.overrides) do
            copiedOverrides[k] = DeepCopyValue(v)
        end
    end

    if destKey == "mythic" then

        self:InitDefaults()
        DF.db.raidAutoProfiles.mythic.profile = {
            name = name,
            overrides = copiedOverrides,
        }
    else

        local minVal = dialog.currentMin or 1
        local maxVal = dialog.currentMax or 40
        local success, err = self:CreateProfile(destKey, name, minVal, maxVal)
        if not success then
            dialog.validationIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
            dialog.validationIcon:SetVertexColor(0.85, 0.3, 0.3)
            dialog.validationMsg:SetText(err or L["Unknown error"])
            dialog.validationMsg:SetTextColor(0.85, 0.3, 0.3)
            return
        end


        local profiles = DF.db.raidAutoProfiles[destKey].profiles
        for _, p in ipairs(profiles) do
            if p.name == name then
                p.overrides = copiedOverrides
                break
            end
        end
    end

    dialog:Hide()
    if dialog.pageFrame and dialog.pageFrame.Refresh then
        dialog.pageFrame:Refresh()
    end
    self:EvaluateAndApply()
end





local editingBanner = nil

function AutoProfilesUI:CreateEditingBanner(parent)
    if editingBanner then return editingBanner end
    
    local banner = CreateFrame("Frame", "DandersAutoProfilesEditingBanner", parent, "BackdropTemplate")
    banner:SetHeight(50)
    DF.GUI:CreateElementBackdrop(banner, {
        bgColor     = { 0.15, 0.08, 0.03, 1 },
        borderColor = { 1, 0.5, 0.2, 1 },
    })
    banner:SetFrameLevel(parent:GetFrameLevel() + 50)
    banner:Hide()
    

    local icon = banner:CreateTexture(nil, "OVERLAY")
    icon:SetPoint("LEFT", 12, 0)
    icon:SetSize(20, 20)
    icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\edit_square.png")
    icon:SetVertexColor(1, 0.5, 0.2)
    

    local editLabel = banner:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    editLabel:SetPoint("LEFT", icon, "RIGHT", 8, 6)
    editLabel:SetText(L["Editing:"])
    editLabel:SetTextColor(0.7, 0.7, 0.7)
    

    local profileText = banner:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    profileText:SetPoint("LEFT", editLabel, "RIGHT", 6, 0)
    profileText:SetTextColor(1, 0.5, 0.2)
    banner.profileText = profileText
    

    local infoText = banner:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    infoText:SetPoint("LEFT", icon, "RIGHT", 8, -10)
    infoText:SetTextColor(0.5, 0.5, 0.5)
    banner.infoText = infoText
    

    local exitBtn = CreateFrame("Button", nil, banner, "BackdropTemplate")
    exitBtn:SetPoint("RIGHT", -12, 0)


    DF.GUI:StyleButton(exitBtn, { width = 90, height = 26, text = L["Exit Editing"], accent = { r = 1, g = 0.5, b = 0.2 } })
    exitBtn:SetScript("OnClick", function()
        AutoProfilesUI:ExitEditing()
    end)

    editingBanner = banner
    return banner
end

function AutoProfilesUI:UpdateEditingBanner()
    if not editingBanner then return end

    local info = self:GetEditingInfo()
    if info then


        editingBanner.profileText:SetText(info.contentName .. " » \"" .. info.name .. "\"")




        local GUI = DF.GUI
        local pageName = GUI and GUI.CurrentPageName
        if pageName == "auras_auradesigner" then
            editingBanner.infoText:SetText(info.rangeText .. " · |cffffcc66" .. L["Pick an Aura Designer template below for this layout. 'Inherit (Global)' follows your global one."] .. "|r")
        elseif pageName == "text_designer" then
            editingBanner.infoText:SetText(info.rangeText .. " · |cffffcc66" .. L["Pick a Text Designer template below for this layout. 'Inherit (Global)' follows your global one."] .. "|r")
        else
            editingBanner.infoText:SetText(info.rangeText .. " · " .. L["Only changed settings will be saved"])
        end

        editingBanner:Show()
    else
        editingBanner:Hide()
    end
end

function AutoProfilesUI:RefreshEditingUI()
    local GUI = DF.GUI
    if not GUI then return end
    

    self:UpdateEditingBanner()
    

    local tabsToDisable = {"profiles_auto", "profiles_manage", "profiles_importexport"}
    for _, tabName in ipairs(tabsToDisable) do
        local tab = GUI.Tabs and GUI.Tabs[tabName]
        if tab then
            if self:IsEditing() then

                tab.disabled = true
                tab:EnableMouse(false)
                tab.Text:SetTextColor(0.2, 0.2, 0.2)
                tab.Text:SetAlpha(0.8)



                if GUI.navMarker then GUI.navMarker:ClearIf(tab) end
                tab.isActive = false
                tab:SetBackdropColor(0, 0, 0, 0)
            else

                tab.disabled = false
                tab:EnableMouse(true)
                tab.Text:SetTextColor(0.9, 0.9, 0.9)
                tab.Text:SetAlpha(1)
            end
        end
    end
    


    local buttonsToDisable = {GUI.GlobalButton, GUI.PartyButton, GUI.ClicksButton}
    for _, btn in ipairs(buttonsToDisable) do
        if btn then
            if self:IsEditing() then
                btn.disabled = true
                btn:EnableMouse(false)
                btn.Text:SetTextColor(0.2, 0.2, 0.2)
                btn.Text:SetAlpha(0.8)
                btn:SetBackdropColor(0.1, 0.1, 0.1, 0.5)
                btn:SetBackdropBorderColor(0.2, 0.2, 0.2, 0.5)
            else
                btn.disabled = false
                btn:EnableMouse(true)
                btn.Text:SetAlpha(1)

            end
        end
    end
    

    if not self:IsEditing() and GUI.UpdateThemeColors then
        GUI.UpdateThemeColors()
    end
    

    self:UpdatePageOffset()
    

    if GUI.RefreshAllOverrideIndicators then
        GUI.RefreshAllOverrideIndicators()
    end
end

function AutoProfilesUI:UpdatePageOffset()
    local GUI = DF.GUI
    if not GUI or not GUI.CurrentPageName then return end
    


    local page = GUI.Pages[GUI.CurrentPageName]
    if page and page.RefreshStates then
        page:RefreshStates()
    end
end





function AutoProfilesUI:SetupEditingBanner()
    local GUI = DF.GUI
    if not GUI or not GUI.contentFrame then return end


    local banner = self:CreateEditingBanner(GUI.contentFrame)
    banner:SetPoint("TOPLEFT", GUI.contentFrame, "TOPLEFT", 0, 0)
    banner:SetPoint("TOPRIGHT", GUI.contentFrame, "TOPRIGHT", 0, 0)






    local sidebarHint = CreateFrame("Frame", nil, GUI.tabFrame, "BackdropTemplate")
    sidebarHint:SetAllPoints(GUI.tabFrame)
    DF.GUI:CreateElementBackdrop(sidebarHint, {
        fill = false,
        borderColor = { 1, 0.5, 0.2, 0.8 },
    })
    sidebarHint:SetFrameLevel(GUI.tabFrame:GetFrameLevel() + 10)
    sidebarHint:EnableMouse(false)
    sidebarHint:Hide()


    local hintBg = CreateFrame("Frame", nil, sidebarHint, "BackdropTemplate")
    hintBg:SetPoint("TOPLEFT", sidebarHint, "TOPLEFT", 1, -1)
    hintBg:SetPoint("TOPRIGHT", sidebarHint, "TOPRIGHT", -1, -1)
    hintBg:SetHeight(32)
    DF.GUI:CreateElementBackdrop(hintBg, {
        outline = false,
        bgColor     = { 0.12, 0.06, 0.02, 0.95 },
    })
    hintBg:EnableMouse(false)

    local hintText = hintBg:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    hintText:SetPoint("CENTER", hintBg, "CENTER", 0, 0)
    hintText:SetWidth(140)
    hintText:SetJustifyH("CENTER")
    hintText:SetText("|cffff8020" .. L["Select any tab"] .. "|r " .. L["to customise\nthis profile's settings"])
    hintText:SetTextColor(0.75, 0.75, 0.75)


    local pulseAlpha = 0.4
    local pulseDir = 1
    sidebarHint:SetScript("OnUpdate", function(self, elapsed)
        pulseAlpha = pulseAlpha + elapsed * pulseDir * 0.6
        if pulseAlpha >= 0.8 then
            pulseAlpha = 0.8
            pulseDir = -1
        elseif pulseAlpha <= 0.3 then
            pulseAlpha = 0.3
            pulseDir = 1
        end
        self:SetBackdropBorderColor(1, 0.5, 0.2, pulseAlpha)
    end)

    self.sidebarHint = sidebarHint
    self.sidebarHintDismissed = false







    for tabName, tab in pairs(GUI.Tabs) do
        if not tab.overrideStar then
            local m = GUI:CreateOverrideMarker(tab, 8)
            m:SetPoint("LEFT", 12, 0)
            m.tooltipSubText = L["This page has settings the layout changes."]
            tab.overrideStar = m
        end
    end


    for catName, cat in pairs(GUI.Categories) do
        if not cat.overrideStar then
            local m = GUI:CreateOverrideMarker(cat, 8)
            m:SetPoint("RIGHT", -6, 0)
            m.tooltipSubText = L["A page in this category has settings the layout changes."]
            cat.overrideStar = m
        end
    end




    for _, btn in pairs(GUI.Tabs) do
        btn:HookScript("OnClick", function()
            if AutoProfilesUI:IsEditing() then
                if not AutoProfilesUI.sidebarHintDismissed
                   and not AutoProfilesUI.suppressHintDismiss then
                    AutoProfilesUI:HideSidebarHint()
                end

                AutoProfilesUI:UpdateEditingBanner()
            end
        end)
    end


    local originalSelectTab = GUI.SelectTab
    GUI.SelectTab = function(name)
        originalSelectTab(name)


        AutoProfilesUI:UpdateEditingBanner()
        AutoProfilesUI:UpdatePageOffset()


        if AutoProfilesUI:IsEditing() then
            local tabsToDisable = {"profiles_auto", "profiles_manage", "profiles_importexport"}
            for _, tabName in ipairs(tabsToDisable) do
                local tab = GUI.Tabs and GUI.Tabs[tabName]
                if tab then
                    tab.disabled = true
                    tab:EnableMouse(false)
                    tab.Text:SetTextColor(0.2, 0.2, 0.2)
                    tab.Text:SetAlpha(0.8)



                    if GUI.navMarker then GUI.navMarker:ClearIf(tab) end
                    tab.isActive = false
                    tab:SetBackdropColor(0, 0, 0, 0)
                end
            end
        end
    end


    local originalRefresh = GUI.RefreshCurrentPage
    GUI.RefreshCurrentPage = function()
        originalRefresh()
        AutoProfilesUI:UpdateEditingBanner()
        AutoProfilesUI:UpdatePageOffset()
    end
end

function AutoProfilesUI:ShowSidebarHint()
    if self.sidebarHint then
        self.sidebarHintDismissed = false
        self.sidebarHint:Show()
    end
end

function AutoProfilesUI:HideSidebarHint()
    if self.sidebarHint then
        self.sidebarHintDismissed = true
        self.sidebarHint:Hide()
    end
end



function AutoProfilesUI:RefreshTabOverrideStars()
    local GUI = DF.GUI
    if not GUI or not GUI.Tabs then return end


    local profile
    if self:IsEditing() then
        profile = self.editingProfile
    elseif self.activeRuntimeProfile and GUI.SelectedMode == "raid" then
        profile = self.activeRuntimeProfile
    end


    local tabsWithOverrides = {}
    if profile and profile.overrides then
        for key in pairs(profile.overrides) do
            local tabId = GetOverrideTabId(key)
            if tabId then
                tabsWithOverrides[tabId] = true
            end
        end
    end


    local title = self:IsEditing() and L["Set by this auto layout"] or L["Set by the active auto layout"]


    for tabName, tab in pairs(GUI.Tabs) do
        if tab.overrideStar then
            tab.overrideStar.tooltipText = title
            GUI:ShowLayoutOverrideMarker(tab.overrideStar, tabsWithOverrides[tabName])
        end
    end


    if GUI.Categories then
        for catName, cat in pairs(GUI.Categories) do
            if cat.overrideStar then
                cat.overrideStar.tooltipText = title
                local hasOverride = false
                if cat.children then
                    for _, childBtn in ipairs(cat.children) do
                        if childBtn.tabName and tabsWithOverrides[childBtn.tabName] then
                            hasOverride = true
                            break
                        end
                    end
                end
                GUI:ShowLayoutOverrideMarker(cat.overrideStar, hasOverride)
            end
        end
    end
end

