





local DF = DandersFrames












local pairs, ipairs, type, next = pairs, ipairs, type, next
local tinsert = table.insert
local tsort = table.sort
local tconcat = table.concat
local format = string.format
local mmax = math.max
local CreateFrame = CreateFrame
local C_Timer = C_Timer
local InCombatLockdown = InCombatLockdown
local RAID_CLASS_COLORS = RAID_CLASS_COLORS
local LOCALIZED_CLASS_NAMES_MALE = LOCALIZED_CLASS_NAMES_MALE

local L = DF.L
local R = DF.FilterRegistry

local FALLBACK_ICON = 134400
local SPELL_ROW_H = 26
local CLASS_HEADER_H = 22

local function Trim(s)
    return (s or ""):match("^%s*(.-)%s*$")
end















local function ShowSpellTooltip(row, spellID, fallbackName, isCurrent, lines)
    local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
    if type(name) ~= "string" or name == "" then name = fallbackName end
    DF.GUI:ShowGameTooltip(row, {
        spellID   = spellID,



        fallbackTitle = name,
        isCurrent     = isCurrent,
        lines         = lines,
    })
end
R.ShowSpellTooltip = ShowSpellTooltip



local function PickerRowStillShows(row, spellID)
    return row._rec ~= nil and row._rec.id == spellID
end











local function RowIDText(inst, rec)
    if not (rec and rec.id and rec.id > 0) then return nil end
    local ids = inst.opts and inst.opts.rowSpellIDs and inst.opts.rowSpellIDs(rec)
    if not ids then
        local dbRec = (not rec.alts) and R.ByID and R.ByID[rec.id] or rec
        ids = { dbRec.id or rec.id }
        if dbRec.alts then
            for _, altID in ipairs(dbRec.alts) do ids[#ids + 1] = altID end
        end
    end
    if #ids == 0 then return nil end
    return format(L["Spell IDs: %s"], tconcat(ids, ", "))
end







local CLASS_ORDER = {
    "DEATHKNIGHT", "DEMONHUNTER", "DRUID", "EVOKER", "HUNTER", "MAGE",
    "MONK", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR",
}
R.PickerClassOrder = CLASS_ORDER



local function ClassDisplayName(token)
    if token == "ALL" then return L["All Classes"] end
    return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token]) or token
end
R.ClassDisplayName = ClassDisplayName






local function ApplyNameColor(fs, classToken, dim)
    local cc = classToken and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classToken]
    if cc then
        fs:SetTextColor(cc.r, cc.g, cc.b)
    elseif dim then
        fs:SetTextColor(0.62, 0.62, 0.62)
    else
        fs:SetTextColor(0.90, 0.90, 0.90)
    end
end
R.ApplyClassNameColor = ApplyNameColor





































































local PICKER_ALL_CLASSES = "ALLCLASSES"
local PICKER_ALL_CATS = "ALLCATS"

local instances = {}








local function BuildIndex(inst)
    local opts = inst.opts
    local records = (opts.records and opts.records()) or R.Spells
    local classLock = opts.classLock
    if inst.indexSource == records and inst.indexClassLock == classLock and inst.index then
        return
    end
    inst.indexSource = records
    inst.indexClassLock = classLock

    local index = {}
    for _, rec in ipairs(records) do
        local token = rec.class or "ALL"
        if token ~= "ALL" and not (RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]) then
            token = "ALL"
        end
        if not classLock or token == "ALL" or token == classLock then
            local g = index[token]
            if not g then
                g = {}
                index[token] = g
            end
            local name = rec.display
            if not name then name = R:GetSpellDisplay(rec) end



            if not name then name = "#" .. tostring(rec.id or "?") end
            g[#g + 1] = { rec = rec, name = name, lower = name:lower() }
        end
    end
    for _, g in pairs(index) do
        tsort(g, function(a, b)
            if a.name ~= b.name then return a.name < b.name end
            return (a.rec.id or 0) < (b.rec.id or 0)
        end)
    end
    inst.index = index
    inst.hasRecords = next(index) ~= nil




    local classOptions = inst.classOptions
    for k in pairs(classOptions) do classOptions[k] = nil end
    classOptions[PICKER_ALL_CLASSES] = L["All Classes"]
    classOptions._order = { PICKER_ALL_CLASSES }
    for _, token in ipairs(CLASS_ORDER) do
        if index[token] then
            classOptions[token] = {
                text = ClassDisplayName(token),
                color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[token] or nil,
            }
            tinsert(classOptions._order, token)
        end
    end
    if index.ALL then
        classOptions.ALL = L["General"]
        tinsert(classOptions._order, "ALL")
    end
    if inst.classDrop.RebuildOptions then
        inst.classDrop:RebuildOptions(classOptions)
    end
end


local function AcquireRow(inst, i)
    local row = inst.rows[i]
    if row then
        row:Show()
        return row
    end
    local GUI = DF.GUI
    row = CreateFrame("Button", nil, inst.content, "BackdropTemplate")
    row:SetHeight(SPELL_ROW_H - 2)
    DF.GUI:CreateElementBackdrop(row, {
        outline = false,
        bgColor     = { 0.08, 0.08, 0.08, 0.6 },
    })

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("LEFT", 6, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)



    row.letter = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    row.letter:SetPoint("CENTER", row.icon, "CENTER", 0, 0)


    row.check = row:CreateTexture(nil, "OVERLAY")
    row.check:SetSize(14, 14)
    row.check:SetPoint("RIGHT", -8, 0)
    row.check:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\check.png")
    row.check:SetVertexColor(0.4, 0.85, 0.5)



    row.blockText = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    row.blockText:SetPoint("RIGHT", -8, 0)
    row.blockText:SetJustifyH("RIGHT")
    row.blockText:SetTextColor(0.55, 0.55, 0.55)

    row.name = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    row.name:SetJustifyH("LEFT")

    row.actionBtns = {}

    row:SetScript("OnClick", function(self)
        if self._blocked or not self._rec then return end
        local actions = inst.opts and inst.opts.rowActions
        if not actions or #actions ~= 1 then return end
        actions[1].handler(self._rec, self._rec.id, inst)
    end)
    row:SetScript("OnEnter", function(self)
        if not self._blocked then
            self:SetBackdropColor(0.12, 0.12, 0.12, 0.8)
        end
        if self._rec and self._rec.id and self._rec.id > 0 then
            local ids = RowIDText(inst, self._rec)
            ShowSpellTooltip(self, self._rec.id, self._name, PickerRowStillShows,
                             ids and { ids } or nil)
        end
    end)
    row:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.08, 0.08, 0.08, 0.6)
        GUI:HideTooltip()
    end)

    inst.rows[i] = row
    return row
end






local function LayoutRowButtons(inst, row, actions)
    local GUI = DF.GUI
    for i = 1, #actions do
        local btn = row.actionBtns[i]
        if not btn then
            btn = GUI:CreateButton(row, "", 44, 18, function(self)
                local r = self:GetParent()
                if r._blocked or not r._rec or not self._action then return end
                self._action.handler(r._rec, r._rec.id, inst)
            end)
            row.actionBtns[i] = btn
        end
        local action = actions[i]
        btn._action = action
        btn.Text:SetText(action.label or "")
        if action.color then
            btn.Text:SetTextColor(action.color.r, action.color.g, action.color.b)
        end
        btn:Show()
    end
    for i = #actions, 1, -1 do
        local btn = row.actionBtns[i]
        btn:ClearAllPoints()
        if i == #actions then
            btn:SetPoint("RIGHT", -6, 0)
        else
            btn:SetPoint("RIGHT", row.actionBtns[i + 1], "LEFT", -4, 0)
        end
    end
    for j = #actions + 1, #row.actionBtns do
        row.actionBtns[j]:Hide()
    end
end

local function BindRow(inst, row, y, entry)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", 0, -y)
    row:SetPoint("TOPRIGHT", 0, -y)

    local rec = entry.rec




    local icon = rec.icon
    if not icon and rec.id and rec.id > 0 then
        local ic = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(rec.id)
        if type(ic) == "number" then icon = ic end
    end
    if icon then
        row.icon:SetTexture(icon)
        row.letter:Hide()
    elseif type(rec.iconColor) == "table" then
        local c = rec.iconColor
        row.icon:SetColorTexture(c[1] * 0.4, c[2] * 0.4, c[3] * 0.4, 1)
        row.letter:SetText(entry.name:sub(1, 1))
        row.letter:SetTextColor(c[1], c[2], c[3])
        row.letter:Show()
    else
        row.icon:SetTexture(FALLBACK_ICON)
        row.letter:Hide()
    end
    row.name:SetText(entry.name)
    row._rec, row._name = rec, entry.name

    local blocked = inst.opts.isBlocked and inst.opts.isBlocked(rec) or nil
    row._blocked = blocked and true or false

    local actions = inst.opts.rowActions
    local multi = actions and #actions > 1

    row.check:SetShown(blocked == true)
    if type(blocked) == "string" then
        row.blockText:SetText(blocked)
        row.blockText:Show()
    else
        row.blockText:Hide()
    end
    if multi and not blocked then
        LayoutRowButtons(inst, row, actions)
    else
        for _, btn in ipairs(row.actionBtns) do btn:Hide() end
    end


    row.name:ClearAllPoints()
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    if type(blocked) == "string" then
        row.name:SetPoint("RIGHT", row.blockText, "LEFT", -6, 0)
    elseif multi and not blocked then
        row.name:SetPoint("RIGHT", row.actionBtns[1], "LEFT", -6, 0)
    else
        row.name:SetPoint("RIGHT", row.check, "LEFT", -6, 0)
    end

    local dim = blocked and true or false
    row.icon:SetAlpha(dim and 0.4 or 1)
    row.icon:SetDesaturated(dim)
    row.letter:SetAlpha(dim and 0.4 or 1)
    row.name:SetAlpha(dim and 0.5 or 1)
    ApplyNameColor(row.name, rec.class, dim)
    row:SetBackdropColor(0.08, 0.08, 0.08, 0.6)
end


local function RefreshInstance(inst)
    local opts = inst.opts
    if opts.isValid and not opts.isValid() then
        inst.frame:Hide()
        return
    end
    local GUI = DF.GUI
    local tc = GUI.GetThemeColor()
    inst.title:SetTextColor(tc.r, tc.g, tc.b)
    local sub = opts.subtitle
    if type(sub) == "function" then sub = sub() end
    inst.subtitle:SetText(sub or "")




    local index = inst.index
    local y = 4
    local usedHeaders, usedRows = 0, 0
    local function RenderGroup(token)
        if inst.classFilter ~= PICKER_ALL_CLASSES and token ~= inst.classFilter then return end
        local g = index and index[token]
        if not g then return end
        local headerPlaced = false
        for _, entry in ipairs(g) do
            if (inst.search == "" or entry.lower:find(inst.search, 1, true))
                and (inst.catFilter == PICKER_ALL_CATS
                    or (entry.rec.cats and entry.rec.cats[inst.catFilter])) then
                if not headerPlaced then
                    headerPlaced = true
                    usedHeaders = usedHeaders + 1
                    local hdr = inst.headers[usedHeaders]
                    if not hdr then
                        hdr = inst.content:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
                        hdr:SetJustifyH("LEFT")
                        inst.headers[usedHeaders] = hdr
                    end
                    hdr:Show()
                    hdr:ClearAllPoints()
                    hdr:SetPoint("TOPLEFT", 6, -(y + 6))
                    hdr:SetText(ClassDisplayName(token))
                    local cc = token ~= "ALL" and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
                    if cc then
                        hdr:SetTextColor(cc.r, cc.g, cc.b)
                    else
                        hdr:SetTextColor(0.65, 0.65, 0.65)
                    end
                    y = y + CLASS_HEADER_H
                end
                usedRows = usedRows + 1
                BindRow(inst, AcquireRow(inst, usedRows), y, entry)
                y = y + SPELL_ROW_H
            end
        end
        if headerPlaced then y = y + 4 end
    end
    for _, token in ipairs(CLASS_ORDER) do
        RenderGroup(token)
    end
    RenderGroup("ALL")


    for j = usedHeaders + 1, #inst.headers do
        inst.headers[j]:Hide()
    end
    for j = usedRows + 1, #inst.rows do
        inst.rows[j]:Hide()
    end


    inst.empty:SetText((not inst.hasRecords and opts.emptyText) or L["No results found"])
    inst.empty:SetShown(usedRows == 0)
    inst.content:SetHeight(mmax(1, y + 4))
end









local function SubmitAddByID(inst, action)
    local opts = inst.opts
    if not (opts and opts.allowAddByID and opts.onAddByID) then return end
    local text = Trim(inst.addBox.EditBox:GetText())
    if text == "" then return end
    if not text:match("^%d+$") then
        inst:Echo(L["Enter a valid spell ID."])
        return
    end
    text = text:match("^0*(%d+)$") or text


    if #text > 10 then
        inst:Echo(L["Enter a valid spell ID."])
        return
    end





    local idNum = tonumber(text)
    if not idNum or idNum < 1 or idNum > (DF.FilterRegistry and DF.FilterRegistry.MAX_SPELL_ID or 2147483647) then
        inst:Echo(L["Enter a valid spell ID."])
        return
    end
    if opts.onAddByID(idNum, action, inst, text) then
        inst.addBox.EditBox:SetText("")
    end
end


















local function BuildOverlayShell(parent, inst)
    local GUI = DF.GUI

    local picker = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    GUI:CreatePanelBackdrop(picker, { bgAlpha = 0.98, borderColor = { r = 0.20, g = 0.20, b = 0.20, a = 1 } })
    picker:EnableMouse(true)
    picker:Hide()
    inst.frame = picker





    if not InCombatLockdown() then
        picker:EnableKeyboard(true)
        picker:SetPropagateKeyboardInput(true)
    end
    picker:SetScript("OnKeyDown", function(self, key)
        if key == "ESCAPE" then
            if not InCombatLockdown() then self:SetPropagateKeyboardInput(false) end
            self:Hide()
        else
            if not InCombatLockdown() then self:SetPropagateKeyboardInput(true) end
        end
    end)











    picker:SetScript("OnHide", function(self)
        self:Hide()
        if inst.opts and inst.opts.onClose then inst.opts.onClose() end
    end)

    inst.title = picker:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    inst.title:SetPoint("TOPLEFT", 10, -11)

    inst.subtitle = picker:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    inst.subtitle:SetPoint("LEFT", inst.title, "RIGHT", 10, 0)
    inst.subtitle:SetTextColor(0.5, 0.5, 0.5)

    local closeBtn = GUI:CreateCloseButton(picker, {
        size = 20,
        onClick = function() picker:Hide() end,
    })
    closeBtn:SetPoint("TOPRIGHT", -8, -8)


    local searchBox = GUI:CreateEditBox(picker, "", nil, nil, nil, 170, L["Search..."])
    searchBox:SetPoint("TOPLEFT", 10, -18)
    searchBox:SetPoint("TOPRIGHT", -36, -18)
    inst.searchBox = searchBox



    searchBox.EditBox:HookScript("OnTextChanged", function(eb)
        local q = (eb:GetText() or ""):lower()
        if q == inst.search then return end
        inst.search = q
        if picker:IsShown() and inst.Render then inst.Render(inst) end
    end)



    local listBg = CreateFrame("Frame", nil, picker, "BackdropTemplate")
    GUI:CreatePanelBackdrop(listBg, { borderColor = { r = 0.20, g = 0.20, b = 0.20, a = 1 } })
    inst.listBg = listBg

    local scroll = CreateFrame("ScrollFrame", nil, listBg, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -24, 4)
    DF.GUI.StyleScrollBar(scroll)
    inst.scroll = scroll

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(400, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function(_, w)
        if w and w > 0 then content:SetWidth(w) end
    end)
    inst.content = content

    inst.empty = listBg:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    inst.empty:SetPoint("CENTER", listBg, "CENTER", 0, 0)
    inst.empty:SetJustifyH("CENTER")
    inst.empty:SetText(L["No results found"])
    inst.empty:Hide()

    function inst:Close()
        self.frame:Hide()
    end
    function inst:IsOpen()
        return self.frame:IsShown()
    end
    function inst:Refresh()
        if self.frame:IsShown() and self.Render then self.Render(self) end
    end

    return inst
end





local function OpenOverlayShell(inst, opts, listTop)
    local picker = inst.frame
    local parent = opts.parent






    if not picker:IsKeyboardEnabled() and not InCombatLockdown() then
        picker:EnableKeyboard(true)
        picker:SetPropagateKeyboardInput(true)
    end

    picker:ClearAllPoints()
    if opts.points then
        for _, p in ipairs(opts.points) do
            picker:SetPoint(p[1], p[2], p[3], p[4], p[5])
        end
    else
        picker:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
        picker:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    end
    picker:SetFrameLevel(parent:GetFrameLevel() + 30)

    inst.title:SetText(opts.title or L["Add from Database"])
    local sc = opts.subtitleColor
    inst.subtitle:SetTextColor(sc and sc.r or 0.5, sc and sc.g or 0.5, sc and sc.b or 0.5)
    local sub = opts.subtitle
    if type(sub) == "function" then sub = sub() end
    inst.subtitle:SetText(sub or "")



    inst.search = ""
    if inst.searchBox.EditBox:GetText() ~= "" then
        inst.searchBox.EditBox:SetText("")
    end

    inst.listBg:ClearAllPoints()
    inst.listBg:SetPoint("TOPLEFT", 10, listTop)
    inst.listBg:SetPoint("BOTTOMRIGHT", -10, 10)
end


local function BuildInstance(parent)
    local GUI = DF.GUI
    local inst = BuildOverlayShell(parent, {
        rows = {},
        headers = {},
        addBtns = {},
        search = "",
        classFilter = PICKER_ALL_CLASSES,
        catFilter = PICKER_ALL_CATS,
        echoGen = 0,
        classOptions = {},
    })
    inst.Render = RefreshInstance
    local picker = inst.frame





    inst.classDrop = GUI:CreateDropdown(picker, "", inst.classOptions, nil, nil, nil,
        function() return inst.classFilter end,
        function(v)
            inst.classFilter = v or PICKER_ALL_CLASSES
            if picker:IsShown() then RefreshInstance(inst) end
        end,
        { inline = true })
    inst.classDrop:SetSize(160, 22)
    inst.classDrop:SetPoint("TOPLEFT", 10, -62)

    local catOptions = { [PICKER_ALL_CATS] = L["All Categories"], _order = { PICKER_ALL_CATS } }
    for _, cat in ipairs(R.Categories) do
        catOptions[cat.key] = L[cat.name]
        tinsert(catOptions._order, cat.key)
    end
    inst.catDrop = GUI:CreateDropdown(picker, "", catOptions, nil, nil, nil,
        function() return inst.catFilter end,
        function(v)
            inst.catFilter = v or PICKER_ALL_CATS
            if picker:IsShown() then RefreshInstance(inst) end
        end,
        { inline = true })
    inst.catDrop:SetSize(160, 22)



    local addBox = GUI:CreateEditBox(picker, "", nil, nil, nil, 90, L["Spell ID"])
    addBox:SetPoint("TOPLEFT", 10, -75)
    addBox:Hide()
    inst.addBox = addBox



    addBox.EditBox:HookScript("OnEnterPressed", function()
        local actions = inst.opts and inst.opts.rowActions
        SubmitAddByID(inst, actions and actions[1] or nil)
    end)




    local echoText = picker:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    echoText:SetJustifyH("LEFT")
    echoText:SetWordWrap(false)
    echoText:SetTextColor(0.6, 0.6, 0.6)
    echoText:Hide()
    inst.echoText = echoText




    function inst:RefreshRecords()
        if self.frame:IsShown() then
            self.indexSource = nil
            BuildIndex(self)
            RefreshInstance(self)
        end
    end
    function inst:Echo(msg)
        self.echoGen = self.echoGen + 1
        local gen = self.echoGen
        self.echoText:SetText(msg)
        self.echoText:Show()
        C_Timer.After(4, function()
            if self.echoGen == gen then self.echoText:Hide() end
        end)
    end

    return inst
end


function R:OpenSpellPicker(opts)
    local parent = opts.parent
    local inst = instances[parent]
    if not inst then
        inst = BuildInstance(parent)
        instances[parent] = inst
    end
    inst.opts = opts
    local picker = inst.frame




    OpenOverlayShell(inst, opts, opts.allowAddByID and -120 or -92)


    if inst.classFilter ~= PICKER_ALL_CLASSES or inst.catFilter ~= PICKER_ALL_CATS then
        inst.classFilter = PICKER_ALL_CLASSES
        inst.catFilter = PICKER_ALL_CATS
        inst.classDrop:UpdateText()
        inst.catDrop:UpdateText()
    end



    inst.catDrop:ClearAllPoints()
    if opts.classLock then
        inst.classDrop:Hide()
        inst.catDrop:SetPoint("TOPLEFT", 10, -62)
    else
        inst.classDrop:Show()
        inst.catDrop:SetPoint("TOPLEFT", inst.classDrop, "TOPRIGHT", 8, 0)
    end



    inst.echoGen = inst.echoGen + 1
    inst.echoText:Hide()
    if opts.allowAddByID then
        inst.addBox:Show()
        inst.addBox.EditBox:SetText("")
        local actions = opts.rowActions or {}
        local lastBtn
        for i, action in ipairs(actions) do
            local btn = inst.addBtns[i]
            if not btn then
                btn = DF.GUI:CreateButton(picker, "", 50, 22, function(self)
                    SubmitAddByID(inst, self._action)
                end)
                inst.addBtns[i] = btn
            end
            btn._action = action
            btn.Text:SetText(action.label or L["Add"])
            if action.color then
                btn.Text:SetTextColor(action.color.r, action.color.g, action.color.b)
            else
                btn.Text:SetTextColor(0.9, 0.9, 0.9)
            end
            btn:ClearAllPoints()
            if i == 1 then
                btn:SetPoint("LEFT", inst.addBox.EditBox, "RIGHT", 6, 0)
            else
                btn:SetPoint("LEFT", inst.addBtns[i - 1], "RIGHT", 4, 0)
            end
            btn:Show()
            lastBtn = btn
        end
        for j = #actions + 1, #inst.addBtns do
            inst.addBtns[j]:Hide()
        end
        inst.echoText:ClearAllPoints()
        if lastBtn then
            inst.echoText:SetPoint("LEFT", lastBtn, "RIGHT", 10, 0)
        else
            inst.echoText:SetPoint("LEFT", inst.addBox.EditBox, "RIGHT", 10, 0)
        end
        inst.echoText:SetPoint("RIGHT", picker, "TOPRIGHT", -10, -102)
    else
        inst.addBox:Hide()
        for _, btn in ipairs(inst.addBtns) do btn:Hide() end
    end

    BuildIndex(inst)
    picker:Show()
    RefreshInstance(inst)
    return inst
end












































local FILTER_ROW_H = 26
local PEEK_ROW_H   = 22
local PEEK_INDENT  = 22
local ICON_PATH    = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"

local filterInstances = {}



local RefreshFilterInstance





local function AcquireFilterRow(inst, i)
    local row = inst.filterRows[i]
    if row then
        row:Show()
        return row
    end
    local GUI = DF.GUI
    row = CreateFrame("Button", nil, inst.content, "BackdropTemplate")
    row:SetHeight(FILTER_ROW_H - 2)
    GUI:CreateElementBackdrop(row, { outline = false, bgColor = { 0.08, 0.08, 0.08, 0.6 } })

    row.chevron = row:CreateTexture(nil, "ARTWORK")
    row.chevron:SetSize(12, 12)
    row.chevron:SetPoint("LEFT", 6, 0)
    row.chevron:SetVertexColor(0.65, 0.65, 0.65)






    row.action = GUI:CreateButton(row, "", 52, 18, function(self)
        local r = self:GetParent()
        local e = r._entry
        if not e then return end
        local o = inst.opts
        inst.frame:Hide()
        if o and o.onPick then o.onPick(e.kind, e.key, r._label) end
    end)
    row.action:SetPoint("RIGHT", -6, 0)

    row.count = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    row.count:SetJustifyH("RIGHT")
    row.count:SetWordWrap(false)
    row.count:SetTextColor(0.55, 0.55, 0.55)
    row.count:SetPoint("RIGHT", row.action, "LEFT", -6, 0)

    row.name = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.name:SetPoint("LEFT", row.chevron, "RIGHT", 6, 0)
    row.name:SetPoint("RIGHT", row.count, "LEFT", -6, 0)

    row:SetScript("OnClick", function(self)
        local e = self._entry
        if not e then return end
        inst.expanded[e.key] = (not inst.expanded[e.key]) or nil
        RefreshFilterInstance(inst)
    end)
    row:SetScript("OnEnter", function(self) self:SetBackdropColor(0.12, 0.12, 0.12, 0.8) end)
    row:SetScript("OnLeave", function(self) self:SetBackdropColor(0.08, 0.08, 0.08, 0.6) end)

    inst.filterRows[i] = row
    return row
end

local function AcquirePeekRow(inst, i)
    local row = inst.peekRows[i]
    if row then
        row:Show()
        return row
    end
    row = CreateFrame("Button", nil, inst.content)
    row:SetHeight(PEEK_ROW_H - 2)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(16, 16)
    row.icon:SetPoint("LEFT", 4, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.state = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    row.state:SetPoint("RIGHT", -8, 0)
    row.state:SetJustifyH("RIGHT")
    row.state:SetWordWrap(false)
    row.state:SetTextColor(0.5, 0.5, 0.5)

    row.name = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.name:SetPoint("RIGHT", row.state, "LEFT", -6, 0)

    row:SetScript("OnEnter", function(self)
        if self._spellID then
            ShowSpellTooltip(self, self._spellID, self._name, nil, nil)
        end
    end)
    row:SetScript("OnLeave", function() DF.GUI:HideTooltip() end)

    inst.peekRows[i] = row
    return row
end


RefreshFilterInstance = function(inst)
    local opts = inst.opts or {}
    local GUI = DF.GUI
    local tc = GUI.GetThemeColor()
    inst.title:SetTextColor(tc.r, tc.g, tc.b)
    local sub = opts.subtitle
    if type(sub) == "function" then sub = sub() end
    inst.subtitle:SetText(sub or "")




    local entries = R:ListFilters(opts.isLinked)
    local search = inst.search or ""

    local y, usedFilter, usedPeek = 4, 0, 0
    local function PeekRow(indentY)
        usedPeek = usedPeek + 1
        local prow = AcquirePeekRow(inst, usedPeek)
        prow:ClearAllPoints()
        prow:SetPoint("TOPLEFT", PEEK_INDENT, -indentY)
        prow:SetPoint("TOPRIGHT", 0, -indentY)
        return prow
    end

    for _, e in ipairs(entries) do


        local label = e.custom and e.name or L[e.name]
        if search == "" or label:lower():find(search, 1, true) then
            usedFilter = usedFilter + 1
            local row = AcquireFilterRow(inst, usedFilter)
            local open = inst.expanded[e.key] and true or false
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            row:SetPoint("TOPRIGHT", 0, -y)
            row._entry, row._label = e, label
            row.chevron:SetTexture(ICON_PATH .. (open and "expand_less" or "expand_more") .. ".png")
            row.name:SetText(label)
            row.name:SetTextColor(0.90, 0.90, 0.90)



            row.count:SetText(e.custom and format("%d %s", e.total, L["Spells"])
                                        or format("%d/%d", e.enabled, e.total))
            row.action.Text:SetText(opts.actionLabel or L["Select"])
            row:SetBackdropColor(0.08, 0.08, 0.08, 0.6)
            y = y + FILTER_ROW_H

            if open then
                local list = R:FilterSpellList(e.key)
                if list and #list > 0 then
                    for _, item in ipairs(list) do
                        local prow = PeekRow(y)
                        prow.icon:SetTexture(item.icon or FALLBACK_ICON)
                        prow.icon:SetAlpha(item.enabled and 1 or 0.4)
                        prow.icon:SetDesaturated(not item.enabled)
                        prow.name:SetText(item.name)
                        prow.name:SetAlpha(item.enabled and 1 or 0.5)
                        ApplyNameColor(prow.name, item.class, not item.enabled)


                        prow.state:SetText(item.enabled and "" or L["Disabled"])
                        prow._spellID = (not item.raw) and item.id or nil
                        prow._name = item.name
                        y = y + PEEK_ROW_H
                    end
                else
                    local prow = PeekRow(y)
                    prow.icon:SetTexture(nil)
                    prow.name:SetText(L["This filter is empty."])
                    prow.name:SetAlpha(1)
                    prow.name:SetTextColor(0.55, 0.55, 0.55)
                    prow.state:SetText("")
                    prow._spellID, prow._name = nil, nil
                    y = y + PEEK_ROW_H
                end
                y = y + 4
            end
        end
    end

    for j = usedFilter + 1, #inst.filterRows do inst.filterRows[j]:Hide() end
    for j = usedPeek + 1, #inst.peekRows do inst.peekRows[j]:Hide() end



    inst.empty:SetText((#entries == 0 and (opts.emptyText or L["No filters available"]))
                       or L["No results found"])
    inst.empty:SetShown(usedFilter == 0)
    inst.content:SetHeight(mmax(1, y + 4))
end

function R:OpenFilterPicker(opts)
    local parent = opts and opts.parent
    if not parent then return nil end
    local inst = filterInstances[parent]
    if not inst then
        inst = BuildOverlayShell(parent, {
            filterRows = {},
            peekRows = {},
            expanded = {},
            search = "",
        })
        inst.Render = RefreshFilterInstance
        filterInstances[parent] = inst
    end
    inst.opts = opts




    OpenOverlayShell(inst, opts, -50)
    if not opts.title then inst.title:SetText(L["Filters"]) end




    for k in pairs(inst.expanded) do inst.expanded[k] = nil end

    inst.frame:Show()
    RefreshFilterInstance(inst)
    return inst
end
