





local DF = DandersFrames



















local ipairs = ipairs
local format = string.format
local tconcat = table.concat
local CreateFrame = CreateFrame
local mmax = math.max

local L = DF.L
local ICON = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"



local function patternLabel(e)
    if e.kind == "bnet" then return e.pattern or "B.net" end
    if e.kind == "wildcard" then
        if e.wild == "prefix" then return e.pattern .. "*" end
        if e.wild == "suffix" then return "*" .. e.pattern end
        return "*" .. e.pattern .. "*"
    end








    if e.realm and e.realm ~= "" and e.pattern then
        local suffix = "-" .. e.realm
        if e.pattern:sub(-#suffix) ~= suffix then
            return e.pattern .. suffix
        end
    end
    return e.pattern
end

local function trim(s)
    if not s then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function indexList(t)
    local parts = {}
    for _, k in ipairs(t) do parts[#parts + 1] = "#" .. k end
    return tconcat(parts, ", ")
end

function DF.BuildNicknamesPage(guiRef, pageRef, dbRef, Add, AddSpace)
    local GUI = guiRef
    local parent = pageRef.child






    local NK = DF.Nicknames


    local Refresh, updateModeHint, refreshReceived
    local editingIndex, editingKind = nil, nil
    local matchType = "exact"
    local draggingRow, dragOffsetY = nil, 0


    Add(GUI:CreateInfoBanner(parent, {
        tone = "info", dismissKey = "nicknames_scope",
        text = L["Nicknames are account-wide — shared across every character and profile, on both Party and Raid."],
    }), 44, "both")



    AddSpace(GUI.Space.section)
    local introGroup = GUI:CreateSettingsGroup(parent, 560)
    introGroup:AddWidget(GUI:CreateHeader(parent, L["Nickname Settings"]), 40)

    local enable = GUI:CreateCheckbox(parent, L["Enable Nicknames"], nil, nil, nil,
        function()
            local d = NK:GetDB()
            return d and d.enabled
        end,
        function(val)
            local d = NK:GetDB()
            if d then d.enabled = val and true or false end
            NK:RefreshAllFrames()

            if pageRef.RefreshStates then pageRef:RefreshStates() end
        end)
    introGroup:AddWidget(enable, 30)

    introGroup:AddWidget(GUI:CreateLabel(parent, L["Replace character names with custom nicknames on party and raid frames."], 520), 30)
    Add(introGroup, nil, "both")




    local gateStart = #pageRef.children + 1
    AddSpace(GUI.Space.section)




    local addGroup = GUI:CreateSettingsGroup(parent, 560)
    addGroup:AddWidget(GUI:CreateHeader(parent, L["Add Nickname"]), 40)



    local addBox = CreateFrame("Frame", nil, parent)
    addBox:SetSize(502, 64)




    local matchOptions = {
        exact    = L["Exact name"],
        prefix   = L["Starts with"],
        suffix   = L["Ends with"],
        contains = L["Contains"],
        _order   = { "exact", "prefix", "suffix", "contains" },
    }
    local matchDropdown = GUI:CreateDropdown(addBox, L["Match"], matchOptions, nil, nil, nil,
        function() return matchType end,
        function(v) matchType = v or "exact"; if updateModeHint then updateModeHint() end end)
    matchDropdown:SetSize(100, 50)
    matchDropdown:SetPoint("TOPLEFT", addBox, "TOPLEFT", 0, -10)

    local charInput = GUI:CreateInput(addBox, L["Character / text"], 130)
    charInput:SetPoint("TOPLEFT", matchDropdown, "TOPRIGHT", 10, 0)

    local nickInput = GUI:CreateInput(addBox, L["Nickname"], 95)
    nickInput:SetPoint("TOPLEFT", charInput, "TOPRIGHT", 10, 0)

    local addBtn = GUI:CreateButton(addBox, L["Add"], 65, 24, nil)
    addBtn:SetPoint("LEFT", nickInput.EditBox, "RIGHT", 10, 0)

    local cancelBtn = GUI:CreateButton(addBox, L["Cancel"], 56, 24, nil)
    cancelBtn:SetPoint("LEFT", addBtn, "RIGHT", 6, 0)
    cancelBtn:Hide()

    local function clearInputs()
        charInput.EditBox:SetText("")
        nickInput.EditBox:SetText("")
        charInput.EditBox:ClearFocus()
        nickInput.EditBox:ClearFocus()
    end



    local function setAddControlsEnabled(on)
        if on then charInput.EditBox:Enable() else charInput.EditBox:Disable() end
        if matchDropdown.SetEnabled then matchDropdown:SetEnabled(on) end
    end


    local function setMatchType(t)
        matchType = t or "exact"
        if matchDropdown.UpdateText then matchDropdown.UpdateText() end
        if updateModeHint then updateModeHint() end
    end


    local function setEditMode(on)
        if on then
            addBtn.Text:SetText(L["Save"])
            cancelBtn:Show()
        else
            addBtn.Text:SetText(L["Add"])
            cancelBtn:Hide()
            editingIndex = nil
            editingKind = nil
        end
    end

    local function commit()
        local nick = trim(nickInput.EditBox:GetText())
        if editingIndex and editingKind == "bnet" then

            if nick == "" then return end
            NK:SetNickname(editingIndex, nick)
        else
            local who = trim(charInput.EditBox:GetText())
            if who == "" or nick == "" then return end
            if editingIndex then
                NK:SetEntryTyped(editingIndex, matchType, who, nick)
            else
                NK:AddTyped(matchType, who, nick)
            end
        end
        clearInputs()
        setEditMode(false)
        setMatchType("exact")
        setAddControlsEnabled(true)
        if Refresh then Refresh() end
    end

    local function enterEdit(i)
        local d = NK:GetDB()
        local e = d and d.entries[i]
        if not e then return end
        editingIndex = i
        editingKind = e.kind
        if e.kind == "bnet" then
            setMatchType("exact")
            charInput.EditBox:SetText(e.pattern or "")
            setAddControlsEnabled(false)
            nickInput.EditBox:SetText(e.nickname or "")
            setEditMode(true)
            nickInput.EditBox:SetFocus()
            return
        elseif e.kind == "wildcard" then
            setAddControlsEnabled(true)
            setMatchType(e.wild)
            charInput.EditBox:SetText(e.pattern or "")
        else
            setAddControlsEnabled(true)
            setMatchType("exact")
            charInput.EditBox:SetText(patternLabel(e))
        end
        nickInput.EditBox:SetText(e.nickname or "")
        setEditMode(true)
        charInput.EditBox:SetFocus()
    end

    addBtn:SetScript("OnClick", function() commit() end)
    cancelBtn:SetScript("OnClick", function() clearInputs(); setEditMode(false); setMatchType("exact"); setAddControlsEnabled(true) end)
    charInput.EditBox:SetScript("OnEnterPressed", function(self) self:ClearFocus(); commit() end)
    nickInput.EditBox:SetScript("OnEnterPressed", function(self) self:ClearFocus(); commit() end)






    addBox.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1.0 or 0.5)
        if enabled then charInput.EditBox:Enable() else charInput.EditBox:Disable() end
        if enabled then nickInput.EditBox:Enable() else nickInput.EditBox:Disable() end
        if matchDropdown.SetEnabled then matchDropdown:SetEnabled(enabled) end
        if addBtn.SetEnabled then addBtn:SetEnabled(enabled) end
        if cancelBtn.SetEnabled then cancelBtn:SetEnabled(enabled) end
    end

    addGroup:AddWidget(addBox, 64)


    local hint = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    hint:SetWidth(460)
    hint:SetJustifyH("LEFT")
    hint:SetTextColor(0.6, 0.6, 0.6, 1)
    updateModeHint = function()
        if matchType == "prefix" then
            hint:SetText(L["Starts with: matches any character whose name begins with this text."])
        elseif matchType == "suffix" then
            hint:SetText(L["Ends with: matches any character whose name ends with this text."])
        elseif matchType == "contains" then
            hint:SetText(L["Contains: matches any character whose name contains this text."])
        else
            hint:SetText(L["Exact: matches only this character. Add a realm as Name-Realm."])
        end
    end
    updateModeHint()
    addGroup:AddWidget(hint, 24)



    local sourceBox = CreateFrame("Frame", nil, parent)
    sourceBox:SetSize(560, 26)

    local addFromLabel = sourceBox:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    addFromLabel:SetPoint("LEFT", sourceBox, "LEFT", 0, 0)
    addFromLabel:SetText(L["Add from:"])
    addFromLabel:SetTextColor(0.6, 0.6, 0.6, 1)

    local function srcButton(text, key, anchorTo)
        local b = GUI:CreateButton(sourceBox, text, 78, 22, function()
            if DF.OpenNicknamePicker then DF.OpenNicknamePicker(key) end
        end)
        if anchorTo then
            b:SetPoint("LEFT", anchorTo, "RIGHT", 6, 0)
        else
            b:SetPoint("LEFT", addFromLabel, "RIGHT", 8, 0)
        end
        return b
    end
    local bGroup = srcButton(L["Group"], "group", nil)
    local bGuild = srcButton(L["Guild"], "guild", bGroup)
    local bFriends = srcButton(L["Friends"], "friends", bGuild)
    local bBnet = srcButton(L["B.net"], "bnet", bFriends)


    sourceBox.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1.0 or 0.5)
        for _, b in ipairs({ bGroup, bGuild, bFriends, bBnet }) do
            if b and b.SetEnabled then b:SetEnabled(enabled) end
        end
    end
    addGroup:AddWidget(sourceBox, 30)
    Add(addGroup, nil, "both")


    AddSpace(8)
    local title = GUI:CreateHeader(parent, L["Saved Nicknames"])
    local countText = title:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    countText:SetPoint("LEFT", title.text, "RIGHT", 10, 0)
    countText:SetTextColor(0.5, 0.5, 0.5)
    Add(title, 30, "both")


    local ROW_HEIGHT = 26
    local LIST_WIDTH = 502
    local LIST_HEIGHT = 230

    local listBg = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    listBg:SetSize(LIST_WIDTH, LIST_HEIGHT)
    GUI:CreateElementBackdrop(listBg, { bgColor = { 0.06, 0.06, 0.06, 0.95 }, borderColor = { 0.20, 0.20, 0.20, 1 } })


    local function colHeader(text, x)
        local fs = parent:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        fs:SetPoint("BOTTOMLEFT", listBg, "TOPLEFT", x, 3)
        fs:SetText(text)
        fs:SetTextColor(0.55, 0.55, 0.55)
        return fs
    end
    colHeader(L["Character"], 28)
    colHeader(L["Nickname"], 214)
    colHeader(L["Source"], 322)

    local scrollFrame = CreateFrame("ScrollFrame", nil, listBg, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 4, -4)
    scrollFrame:SetPoint("BOTTOMRIGHT", -24, 4)
    if DF.GUI and DF.GUI.StyleScrollBar then DF.GUI.StyleScrollBar(scrollFrame) end

    local scrollContent = CreateFrame("Frame", nil, scrollFrame)
    scrollContent:SetSize(LIST_WIDTH - 28, 1)
    scrollFrame:SetScrollChild(scrollContent)







    local applyRowsEnabled
    listBg.SetEnabled = function(self, enabled)
        local alpha = enabled and 1.0 or 0.5
        self:SetAlpha(alpha)
        self:EnableMouse(enabled)
        scrollContent:EnableMouse(enabled)
        scrollFrame:EnableMouse(enabled)
        if applyRowsEnabled then applyRowsEnabled(enabled) end
    end

    local emptyText = listBg:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    emptyText:SetPoint("CENTER", 0, 0)
    emptyText:SetText(L["No nickname rules yet. Add one above."])

    local rowPool = {}




    applyRowsEnabled = function(enabled)
        for _, row in ipairs(rowPool) do
            row:EnableMouse(enabled)
            if row.del then row.del:SetEnabled(enabled) end
            if row.edit then row.edit:SetEnabled(enabled) end
        end
    end


    local function indexFromY(cursorY)
        local top = scrollContent:GetTop()
        local d = NK:GetDB()
        local n = (d and #d.entries) or 0
        if not top or n == 0 then return 1 end
        local idx = math.floor((top - cursorY) / ROW_HEIGHT) + 1
        if idx < 1 then idx = 1 elseif idx > n then idx = n end
        return idx
    end



    local function dragFollow(self)
        if draggingRow ~= self then return end
        local cursorY = select(2, GUI:CursorPos(scrollContent))
        local top = scrollContent:GetTop()
        if not top then return end
        local d = NK:GetDB()
        local n = (d and #d.entries) or 0

        local off = top - (cursorY + dragOffsetY)
        local maxOff = math.max(0, n - 1) * ROW_HEIGHT
        if off < 0 then off = 0 elseif off > maxOff then off = maxOff end
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", 0, -off)
        self:SetPoint("TOPRIGHT", 0, -off)

        local drop = indexFromY(cursorY)
        local pos = 0
        for i = 1, n do
            local r = rowPool[i]
            if r and r ~= self and r:IsShown() then
                pos = pos + 1
                if pos == drop then pos = pos + 1 end
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 0, -((pos - 1) * ROW_HEIGHT))
                r:SetPoint("TOPRIGHT", 0, -((pos - 1) * ROW_HEIGHT))
            end
        end
    end



    local function getRow(slot)
        local row = rowPool[slot]
        if row then return row end

        row = CreateFrame("Frame", nil, scrollContent)
        row:SetSize(LIST_WIDTH - 30, ROW_HEIGHT)
        row:EnableMouse(true)


        row.dragHL = row:CreateTexture(nil, "BACKGROUND")
        row.dragHL:SetAllPoints()
        row.dragHL:SetColorTexture(1, 1, 1, 0.08)
        row.dragHL:Hide()


        row.grip = row:CreateTexture(nil, "ARTWORK")
        row.grip:SetSize(12, 12)
        row.grip:SetPoint("LEFT", 2, 0)
        row.grip:SetTexture(ICON .. "reorder.png")
        row.grip:SetVertexColor(0.4, 0.4, 0.4)


        row.numFS = row:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
        row.numFS:SetPoint("LEFT", row.grip, "RIGHT", 2, 0)
        row.numFS:SetWidth(16)
        row.numFS:SetJustifyH("RIGHT")


        row.charFS = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        row.charFS:SetPoint("LEFT", row.numFS, "RIGHT", 4, 0)
        row.charFS:SetWidth(150)
        row.charFS:SetJustifyH("LEFT")


        row.arrow = row:CreateTexture(nil, "OVERLAY")
        row.arrow:SetSize(10, 10)
        row.arrow:SetPoint("LEFT", row.charFS, "RIGHT", 2, 0)
        row.arrow:SetTexture(ICON .. "chevron_right.png")
        row.arrow:SetVertexColor(0.5, 0.5, 0.5)





        row.flag = CreateFrame("Button", nil, row)
        row.flag:SetSize(16, 16)
        row.flag:SetPoint("LEFT", row.arrow, "RIGHT", 4, 0)
        row.flag.tex = row.flag:CreateTexture(nil, "OVERLAY")
        row.flag.tex:SetSize(12, 12)
        row.flag.tex:SetPoint("CENTER")
        row.flag.tex:SetTexture(ICON .. "warning.png")
        row.flag:SetScript("OnEnter", function(self)
            if not self.tipTitle then return end
            GUI:ShowTooltip(self, {
                title = self.tipTitle,
                lines = self.tipBody and { self.tipBody } or nil,
            })
        end)
        row.flag:SetScript("OnLeave", function() GUI:HideTooltip() end)


        row.nickFS = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        row.nickFS:SetPoint("LEFT", row.flag, "RIGHT", 4, 0)
        row.nickFS:SetWidth(100)
        row.nickFS:SetJustifyH("LEFT")


        row.srcFS = row:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
        row.srcFS:SetPoint("LEFT", row.nickFS, "RIGHT", 8, 0)
        row.srcFS:SetWidth(56)
        row.srcFS:SetJustifyH("LEFT")




        row.del = CreateFrame("Button", nil, row, "BackdropTemplate")
        GUI:StyleButton(row.del, {
            width = 26, height = 22, tone = "danger",
            icon = { texture = ICON .. "delete.png", size = 12 },
        })
        row.del.Icon:ClearAllPoints()
        row.del.Icon:SetPoint("CENTER")
        row.del:SetPoint("RIGHT", -2, 0)
        row.del:SetScript("OnClick", function()
            local i = row.entryIndex
            if not i then return end
            if editingIndex then clearInputs(); setEditMode(false) end
            NK:RemoveAt(i)
            if Refresh then Refresh() end
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        end)


        row.edit = GUI:CreateIconButton(row, "edit", "", 26, 22, function()
            if row.entryIndex then enterEdit(row.entryIndex) end
        end, 12)
        row.edit:SetPoint("RIGHT", row.del, "LEFT", -4, 0)
        row.edit.Icon:ClearAllPoints()
        row.edit.Icon:SetPoint("CENTER")


        row:SetScript("OnEnter", function(self)
            if draggingRow then return end
            self.grip:SetVertexColor(0.85, 0.85, 0.85)
            self.dragHL:Show()
        end)
        row:SetScript("OnLeave", function(self)
            if draggingRow == self then return end
            self.grip:SetVertexColor(0.4, 0.4, 0.4)
            self.dragHL:Hide()
        end)
        row:SetScript("OnMouseDown", function(self, button)
            if button ~= "LeftButton" or not self.entryIndex then return end
            draggingRow = self
            local cursorY = select(2, GUI:CursorPos(self))
            dragOffsetY = (self:GetTop() or 0) - cursorY
            self:SetFrameLevel(scrollContent:GetFrameLevel() + 10)
            self.dragHL:Show()
            self.grip:SetVertexColor(1, 1, 1)
            self:SetScript("OnUpdate", dragFollow)
        end)
        row:SetScript("OnMouseUp", function(self, button)
            if button ~= "LeftButton" or draggingRow ~= self then return end
            self:SetScript("OnUpdate", nil)
            local cursorY = select(2, GUI:CursorPos(self))
            local drop = indexFromY(cursorY)
            local from = self.entryIndex
            draggingRow = nil
            self.dragHL:Hide()
            self.grip:SetVertexColor(0.4, 0.4, 0.4)
            self:SetFrameLevel(scrollContent:GetFrameLevel() + 1)
            if from and drop ~= from then
                NK:MoveEntry(from, drop)
            elseif Refresh then
                Refresh()
            end
        end)

        rowPool[slot] = row
        return row
    end

    Refresh = function()
        local data = NK:GetDB()
        local entries = (data and data.entries) or {}
        local n = #entries
        local conflicts = NK:AnalyzeConflicts()

        emptyText:SetShown(n == 0)
        local overridden = 0
        for _, c in ipairs(conflicts) do
            if c.shadowedBy then overridden = overridden + 1 end
        end
        local baseCount = (n == 1) and L["1 rule"] or format(L["%d rules"], n)
        if overridden > 0 then
            countText:SetText(baseCount .. "  |cffff8888" .. format(L["%d overridden"], overridden) .. "|r")
        else
            countText:SetText(baseCount)
        end

        for _, r in ipairs(rowPool) do r:Hide() end

        for i, e in ipairs(entries) do
            local row = getRow(i)
            row.entryIndex = i
            row.numFS:SetText(i .. ".")
            row.charFS:SetText(patternLabel(e))
            row.nickFS:SetText(e.nickname or "")
            row.srcFS:SetText(e.source or "")

            local c = conflicts[i]
            if e.needsRelink then
                row.flag.tex:SetVertexColor(1, 0.55, 0.1)
                row.flag.tipTitle = L["Needs re-link"]
                row.flag.tipBody = L["This Battle.net friend could not be matched after an update. Remove this rule and add them again."]
                row.flag:Show()
                row.charFS:SetTextColor(0.5, 0.5, 0.5)
                row.nickFS:SetTextColor(0.5, 0.5, 0.5)
            elseif c and c.shadowedBy then
                row.flag.tex:SetVertexColor(1, 0.35, 0.35)
                row.flag.tipTitle = L["Overridden"]
                row.flag.tipBody = format(
                    L["Rule #%d (%s) is higher in the list and already matches these names, so this rule never applies. Move it above #%d to use it."],
                    c.shadowedBy, patternLabel(entries[c.shadowedBy]), c.shadowedBy)
                row.flag:Show()
                row.charFS:SetTextColor(0.5, 0.5, 0.5)
                row.nickFS:SetTextColor(0.5, 0.5, 0.5)
            elseif c and #c.overlaps > 0 then
                row.flag.tex:SetVertexColor(1, 0.95, 0.2)
                row.flag.tipTitle = L["Overlapping rule"]
                row.flag.tipBody = format(
                    L["Overlaps with rule(s) %s. For names they share, the rule higher in the list wins."],
                    indexList(c.overlaps))
                row.flag:Show()
                row.charFS:SetTextColor(0.9, 0.9, 0.9)
                row.nickFS:SetTextColor(0.9, 0.9, 0.9)
            else
                row.flag:Hide()
                row.flag.tipTitle = nil
                row.flag.tipBody = nil
                row.charFS:SetTextColor(0.9, 0.9, 0.9)
                row.nickFS:SetTextColor(0.9, 0.9, 0.9)
            end

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_HEIGHT)
            row:Show()
        end

        scrollContent:SetHeight(mmax(1, n * ROW_HEIGHT))


        applyRowsEnabled((data and data.enabled) and true or false)
        if refreshReceived then refreshReceived() end
    end

    pageRef._nkRefresh = Refresh



    AddSpace(18)
    Add(listBg, LIST_HEIGHT, "both")



    local priorityNote = parent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    priorityNote:SetJustifyH("LEFT")
    priorityNote:SetTextColor(0.6, 0.6, 0.6, 1)
    priorityNote:SetText(L["Rules are checked top to bottom — the first one that matches a name wins. Drag a row by its grip to change priority."])
    Add(priorityNote, 24, "both")
    AddSpace(GUI.Space.section)





    local markGroup = GUI:CreateSettingsGroup(parent, 560)
    markGroup:AddWidget(GUI:CreateHeader(parent, L["Marker"]), 40)


    local markScopeDD, markStyleDD
    local function updateMarkControls()
        local d = NK:GetDB()
        local on = (d and d.markEnabled) and true or false
        if markScopeDD and markScopeDD.SetEnabled then markScopeDD:SetEnabled(on) end
        if markStyleDD and markStyleDD.SetEnabled then markStyleDD:SetEnabled(on) end
    end

    local markEnable = GUI:CreateCheckbox(parent, L["Mark nicknames"], nil, nil, nil,
        function() local d = NK:GetDB(); return d and d.markEnabled end,
        function(val)
            local d = NK:GetDB(); if d then d.markEnabled = val and true or false end
            updateMarkControls()
            NK:RefreshAllFrames()
        end)
    markGroup:AddWidget(markEnable, 30)



    local markDDRow = CreateFrame("Frame", nil, parent)
    markDDRow:SetSize(560, 56)

    local markScopeOpts = {
        all = L["All nicknames"], mine = L["My added"], received = L["Received only"],
        _order = { "all", "mine", "received" },
    }
    markScopeDD = GUI:CreateDropdown(markDDRow, L["Apply to"], markScopeOpts, nil, nil, nil,
        function() local d = NK:GetDB(); return d and d.markScope or "all" end,
        function(v) local d = NK:GetDB(); if d then d.markScope = v end; NK:RefreshAllFrames() end)
    markScopeDD:SetSize(150, 50)
    markScopeDD:SetPoint("TOPLEFT", markDDRow, "TOPLEFT", 0, 0)

    local markStyleOpts = {
        brackets = L["Brackets  [name]"],
        parens   = L["Parentheses  (name)"],
        angle    = L["Angle  <name>"],
        asterisk = L["Asterisk  name*"],
        _order   = { "brackets", "parens", "angle", "asterisk" },
    }
    markStyleDD = GUI:CreateDropdown(markDDRow, L["Marker style"], markStyleOpts, nil, nil, nil,
        function() local d = NK:GetDB(); return d and d.markStyle or "brackets" end,
        function(v) local d = NK:GetDB(); if d then d.markStyle = v end; NK:RefreshAllFrames() end)
    markStyleDD:SetSize(190, 50)
    markStyleDD:SetPoint("TOPLEFT", markScopeDD, "TOPRIGHT", 10, 0)
    updateMarkControls()



    markDDRow.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1.0 or 0.5)
        if enabled then
            updateMarkControls()
        else
            if markScopeDD and markScopeDD.SetEnabled then markScopeDD:SetEnabled(false) end
            if markStyleDD and markStyleDD.SetEnabled then markStyleDD:SetEnabled(false) end
        end
    end
    markGroup:AddWidget(markDDRow, 60)
    Add(markGroup, nil, "both")
    AddSpace(GUI.Space.section)


    local shareGroup = GUI:CreateSettingsGroup(parent, 560)
    shareGroup:AddWidget(GUI:CreateHeader(parent, L["Sharing & Sync"]), 40)

    local shareBox = CreateFrame("Frame", nil, parent)
    shareBox:SetSize(560, 80)

    local selfInput = GUI:CreateInput(shareBox, L["Your nickname (broadcast)"], 160)
    selfInput:SetPoint("TOPLEFT", shareBox, "TOPLEFT", 0, 0)
    do local d = NK:GetDB(); selfInput.EditBox:SetText((d and d.selfNick) or "") end
    local function saveSelfNick()
        local d = NK:GetDB(); if not d then return end
        d.selfNick = (selfInput.EditBox:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
        selfInput.EditBox:ClearFocus()
        if DF.NicknamesComm then DF.NicknamesComm:BroadcastSelfNick() end
    end
    selfInput.EditBox:SetScript("OnEnterPressed", function() saveSelfNick() end)
    selfInput.EditBox:SetScript("OnEditFocusLost", function() saveSelfNick() end)

    local shareChannelOpts = {
        off = L["Off"], raid = L["Raid/Party"], guild = L["Guild"], both = L["Both"],
        _order = { "off", "raid", "guild", "both" },
    }
    local shareViaDD = GUI:CreateDropdown(shareBox, L["Share via"], shareChannelOpts, nil, nil, nil,
        function() local d = NK:GetDB(); return d and d.shareVia or "off" end,
        function(v) local d = NK:GetDB(); if d then d.shareVia = v end
            if DF.NicknamesComm then DF.NicknamesComm:BroadcastSelfNick() end end)
    shareViaDD:SetSize(120, 50)
    shareViaDD:SetPoint("TOPLEFT", selfInput, "TOPRIGHT", 12, 0)

    local acceptDD = GUI:CreateDropdown(shareBox, L["Accept from"], shareChannelOpts, nil, nil, nil,
        function() local d = NK:GetDB(); return d and d.acceptFrom or "off" end,
        function(v) local d = NK:GetDB(); if d then d.acceptFrom = v end end)
    acceptDD:SetSize(120, 50)
    acceptDD:SetPoint("TOPLEFT", shareViaDD, "TOPRIGHT", 12, 0)

    local autoCB = GUI:CreateCheckbox(shareBox, L["Auto-share on group join"], nil, nil, nil,
        function() local d = NK:GetDB(); return d and d.autoSync end,
        function(val) local d = NK:GetDB(); if d then d.autoSync = val and true or false end end)
    autoCB:SetPoint("TOPLEFT", selfInput, "BOTTOMLEFT", 0, -10)

    local shareNowBtn = GUI:CreateButton(shareBox, L["Share now"], 90, 22, function()
        if DF.NicknamesComm then DF.NicknamesComm:BroadcastSelfNick() end
    end)
    shareNowBtn:SetPoint("LEFT", autoCB, "RIGHT", 20, 0)

    local requestBtn = GUI:CreateButton(shareBox, L["Request"], 90, 22, function()
        if DF.NicknamesComm then DF.NicknamesComm:RequestFromGroup() end
    end)
    requestBtn:SetPoint("LEFT", shareNowBtn, "RIGHT", 8, 0)


    shareBox.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1.0 or 0.5)
        if enabled then selfInput.EditBox:Enable() else selfInput.EditBox:Disable() end
        for _, c in ipairs({ shareViaDD, acceptDD, autoCB, shareNowBtn, requestBtn }) do
            if c and c.SetEnabled then c:SetEnabled(enabled) end
        end
    end
    shareGroup:AddWidget(shareBox, 80)
    Add(shareGroup, nil, "both")


    AddSpace(GUI.Space.section)
    local recvTitle = GUI:CreateHeader(parent, L["Received Nicknames"])
    local recvCount = recvTitle:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    recvCount:SetPoint("LEFT", recvTitle.text, "RIGHT", 10, 0)
    recvCount:SetTextColor(0.5, 0.5, 0.5)
    Add(recvTitle, 30, "both")

    local recvBg = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    recvBg:SetSize(LIST_WIDTH, 120)
    GUI:CreateElementBackdrop(recvBg, { bgColor = { 0.06, 0.06, 0.06, 0.95 }, borderColor = { 0.20, 0.20, 0.20, 1 } })

    local recvScroll = CreateFrame("ScrollFrame", nil, recvBg, "ScrollFrameTemplate")
    recvScroll:SetPoint("TOPLEFT", 4, -4)
    recvScroll:SetPoint("BOTTOMRIGHT", -24, 4)
    if DF.GUI and DF.GUI.StyleScrollBar then DF.GUI.StyleScrollBar(recvScroll) end

    local recvContent = CreateFrame("Frame", nil, recvScroll)
    recvContent:SetSize(LIST_WIDTH - 28, 1)
    recvScroll:SetScrollChild(recvContent)






    local applyRecvRowsEnabled
    recvBg.SetEnabled = function(self, enabled)
        local alpha = enabled and 1.0 or 0.5
        self:SetAlpha(alpha)
        self:EnableMouse(enabled)
        recvContent:EnableMouse(enabled)
        recvScroll:EnableMouse(enabled)
        if applyRecvRowsEnabled then applyRecvRowsEnabled(enabled) end
    end

    local recvEmpty = recvBg:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    recvEmpty:SetPoint("CENTER", 0, 0)
    recvEmpty:SetText(L["No nicknames received yet."])

    local recvRows = {}




    local function applyRecvRowsEnabledImpl(enabled)
        for _, r in ipairs(recvRows) do
            r:EnableMouse(enabled)
            if r.del then r.del:SetEnabled(enabled) end
            if r.block then r.block:SetEnabled(enabled) end
            if r.status then r.status:EnableMouse(enabled) end
        end
    end
    applyRecvRowsEnabled = applyRecvRowsEnabledImpl

    local function getRecvRow(i)
        local r = recvRows[i]
        if r then return r end
        r = CreateFrame("Frame", nil, recvContent)
        r:SetSize(LIST_WIDTH - 30, ROW_HEIGHT)


        r.status = CreateFrame("Button", nil, r)
        r.status:SetSize(14, 14)
        r.status:SetPoint("LEFT", 4, 0)
        r.status.tex = r.status:CreateTexture(nil, "OVERLAY")
        r.status.tex:SetAllPoints()
        r.status.tex:SetTexture(ICON .. "warning.png")
        r.status.tex:SetVertexColor(1, 0.35, 0.35)
        r.status:SetScript("OnEnter", function(self)
            if not self.tip then return end
            GUI:ShowTooltip(self, { title = self.tip })
        end)
        r.status:SetScript("OnLeave", function() GUI:HideTooltip() end)

        r.who = r:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        r.who:SetPoint("LEFT", r.status, "RIGHT", 4, 0); r.who:SetWidth(170); r.who:SetJustifyH("LEFT")
        r.who:SetTextColor(0.8, 0.8, 0.8)
        r.arrow = r:CreateTexture(nil, "OVERLAY")
        r.arrow:SetSize(10, 10); r.arrow:SetPoint("LEFT", r.who, "RIGHT", 2, 0)
        r.arrow:SetTexture(ICON .. "chevron_right.png"); r.arrow:SetVertexColor(0.5, 0.5, 0.5)
        r.nick = r:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        r.nick:SetPoint("LEFT", r.arrow, "RIGHT", 6, 0); r.nick:SetWidth(110); r.nick:SetJustifyH("LEFT")
        r.nick:SetTextColor(0.9, 0.9, 0.9)

        r.del = GUI:CreateIconButton(r, "close", "", 24, 20, function()
            if r.sender then NK:RemoveReceived(r.sender) end
        end, 11)
        r.del:SetPoint("RIGHT", -2, 0); r.del.Icon:ClearAllPoints(); r.del.Icon:SetPoint("CENTER")


        r.block = GUI:CreateIconButton(r, "lock_open", "", 24, 20, function()
            if not r.sender then return end
            if r.isBlocked then NK:UnblockSender(r.sender) else NK:BlockSender(r.sender) end
        end, 12)
        r.block:SetPoint("RIGHT", r.del, "LEFT", -4, 0)
        r.block.Icon:ClearAllPoints(); r.block.Icon:SetPoint("CENTER")

        recvRows[i] = r
        return r
    end

    local RECV_REASON_TEXT = {
        profanity = L["Blocked: contains a filtered word"],
        escape    = L["Blocked: contained formatting codes"],
        toolong   = L["Blocked: too long"],
        empty     = L["Blocked: empty"],
        user      = L["Blocked by you"],
    }

    refreshReceived = function()
        local list = NK:GetReceivedList()
        table.sort(list, function(a, b) return (a.sender or "") < (b.sender or "") end)
        local n = #list
        recvCount:SetText(n == 1 and L["1 received"] or format(L["%d received"], n))
        recvEmpty:SetShown(n == 0)
        for _, r in ipairs(recvRows) do r:Hide() end
        for i, item in ipairs(list) do
            local r = getRecvRow(i)
            r.sender = item.sender
            r.isBlocked = item.blocked and true or false
            r.who:SetText(item.sender or "?")
            r.nick:SetText(item.nick or "")
            if item.blocked then
                r.who:SetTextColor(0.5, 0.5, 0.5)
                r.nick:SetTextColor(0.5, 0.5, 0.5)
                r.status:Show()
                r.status.tip = RECV_REASON_TEXT[item.reason] or L["Blocked"]
                if item.reason == "user" then
                    r.block.Icon:SetTexture(ICON .. "lock.png"); r.block.Icon:SetVertexColor(1, 0.8, 0.2); r.block:Show()
                else
                    r.block:Hide()
                end
            else
                r.who:SetTextColor(0.8, 0.8, 0.8)
                r.nick:SetTextColor(0.9, 0.9, 0.9)
                r.status:Hide(); r.status.tip = nil
                r.block.Icon:SetTexture(ICON .. "lock_open.png"); r.block.Icon:SetVertexColor(0.6, 0.6, 0.6); r.block:Show()
            end
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_HEIGHT)
            r:SetPoint("TOPRIGHT", 0, -(i - 1) * ROW_HEIGHT)
            r:Show()
        end
        recvContent:SetHeight(mmax(1, n * ROW_HEIGHT))

        local d = NK:GetDB()
        applyRecvRowsEnabled((d and d.enabled) and true or false)
    end

    Add(recvBg, 120, "both")





    if C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("NorthernSkyRaidTools") then
        AddSpace(GUI.Space.section)
        local precGroup = GUI:CreateSettingsGroup(parent, 560)
        precGroup:AddWidget(GUI:CreateHeader(parent, L["Name Precedence"]), 40)

        local precBox = CreateFrame("Frame", nil, parent)
        precBox:SetSize(560, 80)

        local precDesc = precBox:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
        precDesc:SetPoint("TOPLEFT", precBox, "TOPLEFT", 0, 0)
        precDesc:SetWidth(LIST_WIDTH)
        precDesc:SetJustifyH("LEFT")
        precDesc:SetText(L["Northern Sky Raid Tools can also show nicknames on DandersFrames frames. Choose which one decides the names shown here."])

        local precOpts = {
            self = "DandersFrames", nsrt = "Northern Sky Raid Tools",
            _order = { "self", "nsrt" },
        }
        local precDD = GUI:CreateDropdown(precBox, L["Names on frames decided by"], precOpts, nil, nil, nil,
            function() local d = NK:GetDB(); return (d and d.framePrecedence == "nsrt") and "nsrt" or "self" end,
            function(v)
                local d = NK:GetDB(); if d then d.framePrecedence = v end
                NK:RefreshAllFrames()
            end)
        precDD:SetSize(220, 50)
        precDD:SetPoint("TOPLEFT", precDesc, "BOTTOMLEFT", 0, -8)


        precBox.SetEnabled = function(self, enabled)
            self:SetAlpha(enabled and 1.0 or 0.5)
            if precDD.SetEnabled then precDD:SetEnabled(enabled) end
        end
        precGroup:AddWidget(precBox, 80)
        Add(precGroup, nil, "both")
    end











    local function NicknamesDisabled()
        local d = NK:GetDB()
        return not (d and d.enabled)
    end
    for i = gateStart, #pageRef.children do
        local w = pageRef.children[i]
        if w.isSettingsGroup then
            local prev = w.disableChildrenOn
            w.disableChildrenOn = function(db) return NicknamesDisabled() or (prev and prev(db)) end
        elseif w.SetEnabled then
            local prev = w.disableOn
            w.disableOn = function(db) return NicknamesDisabled() or (prev and prev(db)) end
        end

    end


    NK.onChange = Refresh
    Refresh()
end
