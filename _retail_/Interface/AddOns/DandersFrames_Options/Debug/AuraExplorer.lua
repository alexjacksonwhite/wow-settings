





local DF = DandersFrames

























local AE = {}
DF.AuraExplorer = AE

local GUI = DF.GUI

local DEFAULT_ROWS = 4
local IGAP       = 2
local GUTTER_W   = 208





AE.iconSize = 22
AE.fontSize = 10
AE.maxIcons = 10






AE.timerX, AE.timerY = 0, 0
AE.stackX, AE.stackY = -1, 1
AE.stackFontSize = 10

local function rowPitch() return AE.iconSize + 4 end


























AE.TOKENS = {
    "RAID",
    "!RAID",
    "PLAYER",
    "!PLAYER",
    "DISPELLABLE",
    "!DISPELLABLE",
    "CROWD_CONTROL",
    "!CROWD_CONTROL",
    "RAID_IN_COMBAT",
    "RAID_PLAYER_DISPELLABLE",
    "IMPORTANT",



    "!HELPFUL",
    "!HARMFUL",
    "INCLUDE_NAME_PLATE_ONLY",
    "CANCELABLE",
    "BIG_DEFENSIVE",
    "EXTERNAL_DEFENSIVE",
    "MAW",
}


AE.FLAGS = {
    "isBossAura",
    "isBossOrRoleAura",
    "isRoleAura",
    "isPriorityAura",
    "isStealable",
    "canApplyAura",
    "isFromPlayerOrPlayerPet",
    "nameplateShowAll",
    "nameplateShowPersonal",
}

AE.DISPEL_TYPES = { "Magic", "Curse", "Disease", "Poison" }



AE.ROW_COLORS = {
    { 0.25, 0.82, 0.45 },
    { 1.00, 0.42, 0.37 },
    { 1.00, 0.82, 0.00 },
    { 0.45, 0.45, 0.95 },
    { 0.40, 0.80, 1.00 },
}















AE.rows = {}
AE.active = false





local strips = setmetatable({}, { __mode = "k" })
local gutterRows = {}
local gutterHost






local ev = CreateFrame("Frame")

local function defaultRow(i)
    return {
        enabled  = i == 1,
        category = i == 1 and "HARMFUL" or "HELPFUL",
        tokens   = {},
        flags    = {},
    }
end




function AE:EnsureRows()
    if #self.rows > 0 then return end
    for i = 1, DEFAULT_ROWS do self.rows[i] = defaultRow(i) end
end



function AE:RowColor(i)
    return AE.ROW_COLORS[((i - 1) % #AE.ROW_COLORS) + 1]
end

function AE:AddRow()
    self.rows[#self.rows + 1] = defaultRow(#self.rows + 1)
    self:Rebuild()
end

function AE:RemoveRow(i)
    if not self.rows[i] then return end
    table.remove(self.rows, i)


    if self._editor then self._editor:Hide() end
    self:Rebuild()
end








function AE:FilterString(row)
    local s = row.category or "HELPFUL"
    for _, tok in ipairs(AE.TOKENS) do
        if row.tokens and row.tokens[tok] then s = s .. "|" .. tok end
    end
    return s
end





function AE:CandidateFilters(row)
    local cf, any = {}, false










    for _, flag in ipairs(AE.FLAGS) do
        if row.flags and row.flags[flag] ~= nil then cf[flag] = row.flags[flag]; any = true end
    end






    if row.maxDuration ~= nil then cf.maxDuration = row.maxDuration; any = true end
    if row.includeDispel and next(row.includeDispel) then
        cf.includeDispelTypes = row.includeDispel; any = true
    end
    if row.excludeDispel and next(row.excludeDispel) then
        cf.excludeDispelTypes = row.excludeDispel; any = true
    end



    local sel = self:DFSelection(row)
    if sel and DF.FilterRegistry then
        local res = DF.FilterRegistry:ResolveSelection(sel, false)
        if res and res.kind == "include" and res.map and next(res.map) then
            cf.includeSpellIDs = res.map; any = true
        elseif res and res.kind == "exclude" and res.map and next(res.map) then
            cf.excludeSpellIDs = res.map; any = true
        end
    end

    return any and cf or nil
end


function AE:DFSelection(row)
    if row.dfPreset then return { presets = { [row.dfPreset] = true } } end
    if row.dfCustom then return { customs = { [row.dfCustom] = true } } end
    return nil
end





function AE:RowGated(row)
    if row.category ~= "HARMFUL" then return false end
    return self:DFSelection(row) ~= nil
end


function AE:RowSummary(row)
    local bits = {}
    for _, flag in ipairs(AE.FLAGS) do



        local v = row.flags and row.flags[flag]
        if v ~= nil then bits[#bits + 1] = (v and flag or ("NOT " .. flag)) end
    end
    if row.maxDuration ~= nil then bits[#bits + 1] = "maxDuration " .. row.maxDuration end
    if row.includeDispel and next(row.includeDispel) then
        local t = {}
        for k in pairs(row.includeDispel) do t[#t + 1] = k end
        table.sort(t)
        bits[#bits + 1] = "+dispel " .. table.concat(t, ",")
    end
    if row.excludeDispel and next(row.excludeDispel) then
        local t = {}
        for k in pairs(row.excludeDispel) do t[#t + 1] = k end
        table.sort(t)
        bits[#bits + 1] = "-dispel " .. table.concat(t, ",")
    end
    if row.dfPreset then
        bits[#bits + 1] = "DF: " .. (AE:PresetName(row.dfPreset) or row.dfPreset)
    elseif row.dfCustom and DF.FilterRegistry then
        local f = DF.FilterRegistry:GetCustomFilter(row.dfCustom)
        bits[#bits + 1] = "DF: " .. ((f and f.name) or "custom")
    end
    if #bits == 0 then return "no candidate filters" end
    return table.concat(bits, " · ")
end

function AE:PresetName(key)
    local R = DF.FilterRegistry
    if not (R and R.Categories) then return nil end
    for _, cat in ipairs(R.Categories) do
        if cat.key == key then return cat.name end
    end
    return nil
end























local function styleButton(button)
    local sz = AE.iconSize
    button:SetSize(sz, sz)
    pcall(function()
        button:SetMouseClickEnabled(false)
        button:SetMouseMotionEnabled(true)
    end)

    if not button.dfaeBack then
        button.dfaeBack = button:CreateTexture(nil, "BACKGROUND", nil, -8)
        button.dfaeBack:SetAllPoints(button)
        button.dfaeBack:SetColorTexture(0, 0, 0, 0.9)
    end
    if not button.dfaeIcon then
        button.dfaeIcon = button:CreateTexture(nil, "BACKGROUND", nil, 0)
        button.dfaeIcon:SetPoint("TOPLEFT", 1, -1)
        button.dfaeIcon:SetPoint("BOTTOMRIGHT", -1, 1)
        button.dfaeIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        if button.SetIcon then pcall(function() button:SetIcon(button.dfaeIcon) end) end
    end
    if button.SetDurationCooldown and not button.dfaeCD then
        button.dfaeCD = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        pcall(function() button:SetDurationCooldown(button.dfaeCD) end)
        button.dfaeCD:SetAllPoints(button.dfaeIcon or button)
        button.dfaeCD:SetDrawEdge(false)




        if button.dfaeCD.SetHideCountdownNumbers then
            button.dfaeCD:SetHideCountdownNumbers(true)
        end
    end








    if not button.dfaeTextHolder then
        button.dfaeTextHolder = CreateFrame("Frame", nil, button)
        button.dfaeTextHolder:SetAllPoints(button)
        button.dfaeTextHolder:SetFrameLevel(math.max(0, button:GetFrameLevel() + 4))
    end



    if button.SetDurationText and not button.dfaeDur then
        button.dfaeDur = button.dfaeTextHolder:CreateFontString(nil, "OVERLAY")
        button.dfaeDur:SetJustifyH("CENTER")
    end
    if button.dfaeDur then
        button.dfaeDur:ClearAllPoints()
        button.dfaeDur:SetPoint("CENTER", button, "CENTER", AE.timerX, AE.timerY)
        DF:SafeSetFont(button.dfaeDur, STANDARD_TEXT_FONT, AE.fontSize, "OUTLINE")
        if not button._dfaeBoundDur then






            local formatter = DF.GetDurationFormatFields
                and DF:GetDurationFormatFields("NUMBER", nil, nil)
            local bound = false
            if C_AuraContainerUtil
                and type(C_AuraContainerUtil.ProcessCustomAuraButtonDurationTextOptions) == "function"
                and C_DurationUtil and C_DurationUtil.CreateDurationTextBinding then
                bound = pcall(function()
                    local b = C_DurationUtil.CreateDurationTextBinding()
                    if formatter then b:SetFormatter(formatter) end
                    b:SetEnabled(true)
                    button:SetDurationText(button.dfaeDur, { binding = b })
                end)
            end
            if not bound then
                bound = pcall(function()
                    button:SetDurationText(button.dfaeDur, { formatter = formatter })
                end)
            end


            button._dfaeBoundDur = bound or nil
        end
    end
    if button.SetApplicationCount and not button.dfaeStack then
        button.dfaeStack = button.dfaeTextHolder:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
        pcall(function() button:SetApplicationCount(button.dfaeStack, {}) end)
    end
    if button.dfaeStack then
        button.dfaeStack:ClearAllPoints()
        button.dfaeStack:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", AE.stackX, AE.stackY)


        DF:SafeSetFont(button.dfaeStack, STANDARD_TEXT_FONT, AE.stackFontSize, "OUTLINE")
    end
end




local function makeStrip(parent, unit, row, rowIndex, yOffset)
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    if not ok or not c or type(c.AddAuraGroup) ~= "function" then return nil end

    c:ClearAllPoints()
    c:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", 0, yOffset)
    c:SetSize(AE.maxIcons * (AE.iconSize + IGAP), AE.iconSize)
    pcall(function() c:SetUnit(unit) end)

    pcall(function() c:SetFlowLayoutAnchorPoint("TOPLEFT") end)
    pcall(function()
        if AnchorUtil and AnchorUtil.FlowDirection then
            c:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right or 0,
                                           AnchorUtil.FlowDirection.Down or 1)
        end
    end)

    local filter = AE:FilterString(row)
    local opts = {
        maxFrameCount   = AE.maxIcons,
        initializeFrame = function(button) pcall(styleButton, button) end,
        layout = {
            elementWidth   = AE.iconSize,
            elementHeight  = AE.iconSize,
            elementSpacing = IGAP,
            lineSpacing    = IGAP,
        },
    }
    local cf = AE:CandidateFilters(row)
    if cf then opts.candidateFilters = cf end



    if AuraUtil and AuraUtil.IsValidFilterString and not AuraUtil.IsValidFilterString(filter) then
        DF:DebugWarn("AURAROW", "AuraExplorer row %d: filter string REJECTED: %s", rowIndex, filter)
    end

    local built, err = pcall(function()
        c:AddAuraGroup("dfae_" .. rowIndex, filter, opts)
    end)
    if not built then
        if DF:DebugActive("AURAROW") then
            DF:DebugWarn("AURAROW", "AuraExplorer row %d: AddAuraGroup failed: %s", rowIndex, tostring(err))
        end
        return nil
    end
    pcall(function() c:SetEnabled(true) end)
    return c
end

local function teardownFrame(frame)
    local set = strips[frame]
    if not set then return end
    for i, c in pairs(set) do
        pcall(function() c:SetEnabled(false) end)
        c:Hide()
        c:ClearAllPoints()
        c:SetParent(nil)
        set[i] = nil
    end
    strips[frame] = nil
end

function AE:TeardownAll()
    for frame in pairs(strips) do teardownFrame(frame) end
    wipe(strips)
    if gutterHost then gutterHost:Hide() end
end











local function ensureGutterRow(i)
    if not gutterHost then
        gutterHost = CreateFrame("Frame", "DFAuraExplorerGutter", UIParent)
        gutterHost:SetSize(GUTTER_W, 10)
        gutterHost:SetFrameStrata("HIGH")
    end
    local g = gutterRows[i]
    if g then return g end

    g = CreateFrame("Frame", nil, gutterHost, "BackdropTemplate")
    g:SetSize(GUTTER_W, AE.iconSize)

    local idx = g:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    idx:SetPoint("LEFT", 6, 0)
    g.idx = idx

    local head = g:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    head:SetPoint("LEFT", idx, "RIGHT", 6, 5)
    head:SetJustifyH("LEFT")
    g.head = head

    local sub = g:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    sub:SetPoint("LEFT", idx, "RIGHT", 6, -5)
    sub:SetJustifyH("LEFT")
    sub:SetTextColor(0.55, 0.55, 0.66)
    g.sub = sub

    gutterRows[i] = g
    g:Hide()
    return g
end




local function paintGutterRow(g, i)
    local col = AE:RowColor(i)
    GUI:CreateElementBackdrop(g, {
        bgColor     = { 0.04, 0.04, 0.06, 0.86 },
        borderColor = { col[1], col[2], col[3], 0.9 },
    })
    g.idx:SetText(tostring(i))
    g.idx:SetTextColor(col[1], col[2], col[3])
end

local function layoutGutter(anchorFrame)
    if not anchorFrame then
        if gutterHost then gutterHost:Hide() end
        return
    end
    ensureGutterRow(1)
    gutterHost:ClearAllPoints()
    gutterHost:SetPoint("BOTTOMRIGHT", anchorFrame, "TOPLEFT", -6, 0)
    gutterHost:Show()

    local shown = 0
    for i = 1, #AE.rows do
        local row = AE.rows[i]
        local g = ensureGutterRow(i)
        if row and row.enabled then
            shown = shown + 1
            paintGutterRow(g, i)
            g:ClearAllPoints()
            g:SetPoint("BOTTOMLEFT", gutterHost, "BOTTOMLEFT", 0, (shown - 1) * rowPitch())
            local gated = AE:RowGated(row) and "  |cffffd100(gated)|r" or ""
            g.head:SetText(AE:FilterString(row) .. gated)
            g.head:SetTextColor(1, 1, 1)
            g.sub:SetText(AE:RowSummary(row))
            g:Show()
        else
            g:Hide()
        end
    end

    for i = #AE.rows + 1, #gutterRows do
        if gutterRows[i] then gutterRows[i]:Hide() end
    end
end





local function eachFrame(fn)
    if DF.IteratePartyFrames then DF:IteratePartyFrames(fn) end
    if DF.IterateRaidFrames then DF:IterateRaidFrames(fn) end
end

function AE:Rebuild()
    self:TeardownAll()


    if self.panel and self.panel:IsShown() then self.panel:Rebuild() end
    if not self.active then return end
    if not (DF.AuraContainer and DF.AuraContainer.IsSupported and DF.AuraContainer.IsSupported()) then
        DF:Err("Aura Explorer needs the 12.1 container API.")
        return
    end
    self:EnsureRows()

    local leftmost, leftX
    eachFrame(function(frame)
        if not frame or not frame.unit or not frame:IsShown() then return end
        local set = {}
        local shown = 0
        for i = 1, #self.rows do
            local row = self.rows[i]
            if row and row.enabled then
                shown = shown + 1
                local y = (shown - 1) * rowPitch() + 4
                local c = makeStrip(frame, frame.unit, row, i, y)
                if c then set[i] = c end
            end
        end
        if next(set) then strips[frame] = set end

        local x = frame:GetLeft()
        if x and (not leftX or x < leftX) then leftX, leftmost = x, frame end
    end)

    layoutGutter(leftmost)
end

function AE:SetActive(on)
    self.active = on and true or false
    if self.active then



        ev:RegisterEvent("GROUP_ROSTER_UPDATE")
        ev:RegisterEvent("PLAYER_REGEN_ENABLED")
        self:Rebuild()
        DF:Say("Aura Explorer", "ON", "GOOD")
    else
        ev:UnregisterAllEvents()
        self:TeardownAll()
        DF:Say("Aura Explorer", "OFF", "NEUTRAL")
    end
end







local PANEL_W = 840

local function toneHex(t) return GUI:ToneHex(t) end

local function buildRowCard(parent, i, y)
    local row = AE.rows[i]
    local col = AE:RowColor(i)

    local card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    card:SetSize(PANEL_W - 28, 34)
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, y)
    GUI:CreateElementBackdrop(card, {
        bgColor     = { 0.10, 0.10, 0.13, 0.9 },
        borderColor = { col[1], col[2], col[3], row.enabled and 0.9 or 0.25 },
    })


    local cb = CreateFrame("CheckButton", nil, card, "BackdropTemplate")
    cb:SetPoint("LEFT", 8, 0)
    GUI:StyleCheckButton(cb)
    cb:SetChecked(row.enabled)
    cb:SetScript("OnClick", function(self)
        row.enabled = self:GetChecked() and true or false
        AE:Rebuild()
    end)

    local idx = card:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    idx:SetPoint("LEFT", cb, "RIGHT", 6, 0)
    idx:SetText(tostring(i))
    idx:SetTextColor(col[1], col[2], col[3])


    local cat = GUI:CreateButton(card, row.category or "HELPFUL", 78, 20, function(self)
        row.category = (row.category == "HARMFUL") and "HELPFUL" or "HARMFUL"
        self:SetText(row.category)
        AE:Rebuild()
    end)
    cat:SetPoint("LEFT", idx, "RIGHT", 8, 0)


    local spec = card:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    spec:SetPoint("LEFT", cat, "RIGHT", 10, 6)
    spec:SetJustifyH("LEFT")
    spec:SetText(AE:FilterString(row))
    spec:SetTextColor(0.6, 0.8, 1)

    local summ = card:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    summ:SetPoint("LEFT", cat, "RIGHT", 10, -6)
    summ:SetJustifyH("LEFT")
    summ:SetText(AE:RowSummary(row))
    summ:SetTextColor(0.5, 0.5, 0.6)


    local del = GUI:CreateCloseButton(card, {
        size    = 18,
        tone    = "danger",
        tooltip = "Remove row " .. i,
        onClick = function() AE:RemoveRow(i) end,
    })
    del:SetPoint("RIGHT", card, "RIGHT", -8, 0)


    local edit = GUI:CreateButton(card, "Edit…", 60, 20, function()
        AE:ShowRowEditor(i)
    end)
    edit:SetPoint("RIGHT", del, "LEFT", -6, 0)

    if AE:RowGated(row) then
        local warn = card:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        warn:SetPoint("RIGHT", edit, "LEFT", -10, 0)
        warn:SetText("|c" .. toneHex("caution") .. "gated|r")
    end

    return card
end




function AE:CreatePanel()
    if self.panel then return self.panel end
    self:EnsureRows()

    local f = CreateFrame("Frame", "DFAuraExplorerPanel", UIParent, "BackdropTemplate")
    f:SetSize(PANEL_W, 100)
    f:SetPoint("CENTER", 0, 200)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    GUI:CreatePanelBackdrop(f)

    local title = f:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Aura Explorer")
    do
        local tc = GUI.GetThemeColor and GUI.GetThemeColor()
        if tc then title:SetTextColor(tc.r, tc.g, tc.b) end
    end

    local close = GUI:CreateCloseButton(f, { onClick = function() f:Hide() end, tooltip = "Close" })
    close:SetPoint("TOPRIGHT", -8, -8)

    local onBtn = GUI:CreateButton(f, AE.active and "Rows ON" or "Rows OFF", 90, 22, function(self)
        AE:SetActive(not AE.active)
        self:SetText(AE.active and "Rows ON" or "Rows OFF")
    end)



    onBtn:SetPoint("RIGHT", close, "LEFT", -8, 0)
    f.onBtn = onBtn



























    local SLIDER_W, SLIDER_H, PER_LINE = 260, 34, 3
    local HEADER_H = 24
    local CARD_GAP = 6
    local y, col = -30, 0

    local function group(title)
        if col ~= 0 then y = y - SLIDER_H; col = 0 end
        local h = GUI:CreateHeader(f, title)
        h:SetPoint("TOPLEFT", f, "TOPLEFT", 14, y)
        y = y - HEADER_H
    end
    local function addSlider(label, minV, maxV, get, set)
        local s = GUI:CreateSlider(f, label, minV, maxV, 1, nil, nil,
            function() AE:Rebuild() end, nil, nil, get, set)
        s:SetPoint("TOPLEFT", f, "TOPLEFT", 14 + col * (SLIDER_W + 16), y)
        col = col + 1
        if col >= PER_LINE then col = 0; y = y - SLIDER_H end
        return s
    end

    group("Strip")
    addSlider("Icon Size", 10, 48,
        function() return AE.iconSize end,
        function(v) AE.iconSize = math.floor(tonumber(v) or 22) end)



    addSlider("Buttons per Unit", 1, 24,
        function() return AE.maxIcons end,
        function(v) AE.maxIcons = math.floor(tonumber(v) or 10) end)

    group("Timer text")
    addSlider("Font Size", 6, 24,
        function() return AE.fontSize end,
        function(v) AE.fontSize = math.floor(tonumber(v) or 10) end)
    addSlider("X Offset", -24, 24,
        function() return AE.timerX end,
        function(v) AE.timerX = math.floor(tonumber(v) or 0) end)
    addSlider("Y Offset", -24, 24,
        function() return AE.timerY end,
        function(v) AE.timerY = math.floor(tonumber(v) or 0) end)

    group("Stack text")
    addSlider("Font Size", 6, 24,
        function() return AE.stackFontSize end,
        function(v) AE.stackFontSize = math.floor(tonumber(v) or 10) end)
    addSlider("X Offset", -24, 24,
        function() return AE.stackX end,
        function(v) AE.stackX = math.floor(tonumber(v) or -1) end)
    addSlider("Y Offset", -24, 24,
        function() return AE.stackY end,
        function(v) AE.stackY = math.floor(tonumber(v) or 1) end)




    f.cardTop = y - (col ~= 0 and SLIDER_H or 0) - CARD_GAP

    local cards = {}
    local addBtn
    function f:Rebuild()
        for _, c in ipairs(cards) do c:Hide(); c:SetParent(nil) end
        wipe(cards)
        AE:EnsureRows()
        local y = f.cardTop or -100
        for i = 1, #AE.rows do
            cards[#cards + 1] = buildRowCard(f, i, y)
            y = y - 38
        end



        if addBtn then addBtn:Hide(); addBtn:SetParent(nil) end
        addBtn = GUI:CreateButton(f, "+ Add row", 100, 22, function() AE:AddRow() end)
        addBtn:SetPoint("TOPLEFT", f, "TOPLEFT", 14, y - 2)
        y = y - 30

        f:SetHeight(-y + 14)
        if f.onBtn then f.onBtn:SetText(AE.active and "Rows ON" or "Rows OFF") end
    end

    self.panel = f
    f:Rebuild()






    f:Hide()
    return f
end








function AE:ShowRowEditor(index)
    self:EnsureRows()
    local row = self.rows[index]
    if not row then return end

    local ed = self._editor
    if not ed then
        ed = CreateFrame("Frame", "DFAuraExplorerRowEditor", UIParent, "BackdropTemplate")



        ed:SetSize(920, 560)
        ed:SetFrameStrata("FULLSCREEN_DIALOG")
        ed:SetMovable(true)
        ed:EnableMouse(true)
        ed:RegisterForDrag("LeftButton")
        ed:SetScript("OnDragStart", ed.StartMoving)
        ed:SetScript("OnDragStop", ed.StopMovingOrSizing)
        ed:SetClampedToScreen(true)
        GUI:CreatePanelBackdrop(ed)

        ed.title = ed:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
        ed.title:SetPoint("TOPLEFT", 14, -12)

        local c = GUI:CreateCloseButton(ed, { onClick = function() ed:Hide() end, tooltip = "Close" })
        c:SetPoint("TOPRIGHT", -8, -8)

        ed.widgets = {}
        self._editor = ed
    end

    ed:ClearAllPoints()
    ed:SetPoint("CENTER", 260, 0)
    ed.title:SetText("Row " .. index)
    local col = AE:RowColor(index)
    ed.title:SetTextColor(col[1], col[2], col[3])

    for _, w in ipairs(ed.widgets) do w:Hide(); w:SetParent(nil) end
    wipe(ed.widgets)






    local COL_X = { 14, 310, 606 }
    local colY  = { -46, -46, -46 }
    local col   = 1
    local function useColumn(n) col = n end
    local function header(text)
        local h = GUI:CreateHeader(ed, text)
        h:SetPoint("TOPLEFT", COL_X[col], colY[col])
        ed.widgets[#ed.widgets + 1] = h
        colY[col] = colY[col] - 24
    end
    local function check(label, get, set)
        local cb = GUI:CreateCheckbox(ed, label, nil, nil,
            function() AE:Rebuild() end, get, set)
        cb:SetPoint("TOPLEFT", COL_X[col], colY[col])
        ed.widgets[#ed.widgets + 1] = cb
        colY[col] = colY[col] - 22
    end

    header("Tokens")
    for _, tok in ipairs(AE.TOKENS) do
        check(tok,
            function() return row.tokens and row.tokens[tok] end,
            function(v) row.tokens = row.tokens or {}; row.tokens[tok] = v or nil end)
    end

    useColumn(2)




    header("Candidate filters  = true")
    for _, flag in ipairs(AE.FLAGS) do
        check(flag,
            function() return row.flags and row.flags[flag] == true end,
            function(v) row.flags = row.flags or {}; row.flags[flag] = v and true or nil end)
    end

    header("Candidate filters  = false")
    for _, flag in ipairs(AE.FLAGS) do
        check("NOT " .. flag,
            function() return row.flags and row.flags[flag] == false end,
            function(v) row.flags = row.flags or {}; row.flags[flag] = v and false or nil end)
    end





    header("maxDuration")
    for _, v in ipairs({ 0, 60, 300 }) do
        local val = v
        check("maxDuration = " .. val .. (val == 0 and "  (park lock)" or "s"),
            function() return row.maxDuration == val end,
            function(on) row.maxDuration = on and val or nil end)
    end

    useColumn(3)
    header("Dispel types")
    for _, dt in ipairs(AE.DISPEL_TYPES) do
        check("include " .. dt,
            function() return row.includeDispel and row.includeDispel[dt] end,
            function(v) row.includeDispel = row.includeDispel or {}; row.includeDispel[dt] = v or nil end)
    end






    header("DF filter  (one per row)")
    local R = DF.FilterRegistry
    if R and R.Categories then
        for _, cat in ipairs(R.Categories) do
            local key = cat.key
            check(cat.name,
                function() return row.dfPreset == key end,
                function(v)
                    row.dfPreset = v and key or nil
                    if v then row.dfCustom = nil end
                end)
        end
        local store = R.ReadStore and R:ReadStore()
        local customs = store and store.customFilters
        if customs and next(customs) then
            header("DF custom filters")
            for id, f in pairs(customs) do
                local cid = id
                check(f.name or ("custom " .. tostring(id)),
                    function() return row.dfCustom == cid end,
                    function(v)
                        row.dfCustom = v and cid or nil
                        if v then row.dfPreset = nil end
                    end)
            end
        end
    end

    ed:SetHeight(math.max(-colY[1], -colY[2], -colY[3]) + 30)
    ed:Show()
end



















AE.EXPERIMENTS = {
    {
        key = "caster",
        title = "isFromPlayerOrPlayerPet: ANY player, or only you?",
        where = "an ALLY carrying buffs from OTHER players that you did not cast",
        read = "Row 2 is your own casts. If row 3 shows buffs row 2 does NOT, the flag "
            .. "matches any player. If rows 2 and 3 are identical, it means 'cast by you'.",
        rows = {
            { category = "HELPFUL" },
            { category = "HELPFUL", tokens = { PLAYER = true } },
            { category = "HELPFUL", flags = { isFromPlayerOrPlayerPet = true } },
            { category = "HELPFUL", flags = { isFromPlayerOrPlayerPet = false } },
        },
    },
    {
        key = "dispel",
        title = "The three dispel tiers, and 'All Dispellable shows nothing'",
        where = "a unit carrying several debuff types (a trash pack does nicely)",
        read = "Expect nesting: row 2 within row 3 within row 4. Row 5 is the map form "
            .. "of row 4 and should match it. Row 4 EMPTY while row 5 has icons "
            .. "reproduces the standing undiagnosed report.",
        rows = {
            { category = "HARMFUL" },
            { category = "HARMFUL", tokens = { RAID = true } },
            { category = "HARMFUL", tokens = { RAID_PLAYER_DISPELLABLE = true } },
            { category = "HARMFUL", tokens = { DISPELLABLE = true } },
            { category = "HARMFUL", includeDispel = { Magic = true, Curse = true,
                                                      Disease = true, Poison = true } },
        },
    },
    {
        key = "park",
        title = "Does a parked slot actually render nothing?",
        where = "anyone with buffs — row 1 must show icons or the test proves nothing",
        read = "Row 2 is DF's live park lock and MUST be empty. Row 3 is the retired "
            .. "string park; icons there are the 5.3.1 fail-open reproduced, and the "
            .. "reason the lock is a candidateFilter now.",
        rows = {
            { category = "HELPFUL" },
            { category = "HELPFUL", maxDuration = 0 },
            { category = "HELPFUL", tokens = { ["!HELPFUL"] = true } },
        },
    },
    {
        key = "dedup",
        title = "Do the dedup negations actually subtract?",
        where = "a unit with a boss or role debuff that is also dispellable",
        read = "Row 3 is row 2 with the claim subtraction the debuff row now emits. It "
            .. "should be row 2 MINUS anything dispellable. Identical rows mean the "
            .. "negation is not biting and the dedup is not working.",
        rows = {
            { category = "HARMFUL" },
            { category = "HARMFUL", flags = { isBossOrRoleAura = true } },
            { category = "HARMFUL", tokens = { ["!DISPELLABLE"] = true },
              flags = { isBossOrRoleAura = true } },
        },
    },
}

function AE:ExperimentKeys()
    local keys = {}
    for _, e in ipairs(AE.EXPERIMENTS) do keys[#keys + 1] = e.key end
    return keys
end





function AE:LoadExperiment(key)
    local exp
    for _, e in ipairs(AE.EXPERIMENTS) do
        if e.key == key then exp = e break end
    end
    if not exp then return false end

    wipe(self.rows)
    for i, spec in ipairs(exp.rows) do



        local r = { enabled = true, category = spec.category or "HELPFUL",
                    tokens = {}, flags = {} }
        if spec.tokens then for k, v in pairs(spec.tokens) do r.tokens[k] = v end end
        if spec.flags  then for k, v in pairs(spec.flags)  do r.flags[k]  = v end end
        if spec.maxDuration ~= nil then r.maxDuration = spec.maxDuration end
        if spec.includeDispel then
            r.includeDispel = {}
            for k, v in pairs(spec.includeDispel) do r.includeDispel[k] = v end
        end
        self.rows[i] = r
    end





    if self._editor then self._editor:Hide() end






    self:SetActive(true)

    DF:Say("Aura Explorer", exp.title, "NEUTRAL")
    DF:Say("Aura Explorer", "Look at: " .. exp.where, "NEUTRAL")
    DF:Say("Aura Explorer", exp.read, "NEUTRAL")
    for i, spec in ipairs(exp.rows) do
        local r = self.rows[i]
        DF:Say("Aura Explorer", format("row %d: %s   %s", i,
            self:FilterString(r), self:RowSummary(r) or ""), "NEUTRAL")
    end
    return true
end











ev:SetScript("OnEvent", function()
    if AE.active then AE:Rebuild() end
end)





DF:RegisterDebugSlash("DFAURAEXP", "Aura filter row explorer", true, "/dfauraexp")
SlashCmdList["DFAURAEXP"] = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "off" then
        AE:SetActive(false)
        return
    elseif msg == "on" then
        AE:SetActive(true)
        return
    elseif msg == "rebuild" then
        AE:Rebuild()
        DF:Say("Aura Explorer", "rebuilt", "NEUTRAL")
        return
    elseif msg ~= "" then



        if AE:LoadExperiment(msg) then return end
        DF:Say("Aura Explorer", "experiments: "
            .. table.concat(AE:ExperimentKeys(), ", "), "NEUTRAL")
        for _, e in ipairs(AE.EXPERIMENTS) do
            DF:Say("Aura Explorer", format("  %s — %s", e.key, e.title), "NEUTRAL")
        end
        return
    end
    local p = AE:CreatePanel()
    if p:IsShown() then p:Hide() else p:Rebuild(); p:Show() end
end
