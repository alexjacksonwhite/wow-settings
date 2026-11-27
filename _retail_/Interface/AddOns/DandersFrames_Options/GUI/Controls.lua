








local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L
local S = GUI._state
local C_PANEL, C_ELEMENT, C_HOVER, C_TEXT, C_TEXT_DIM, C_TEXT_CAPTION =
      GUI.Colors.panel, GUI.Colors.element, GUI.Colors.hover, GUI.Colors.text, GUI.Colors.textDim,
      GUI.Colors.textCaption
local GetThemeColor = GUI.GetThemeColor
local SnapLen = GUI.SnapLen
local CreateElementBackdrop = GUI._priv.CreateElementBackdrop
local StyleScrollBar = GUI.StyleScrollBar
local AddOverrideIndicators = GUI._priv.AddOverrideIndicators
local AddOrderListOverrideIndicators = GUI._priv.AddOrderListOverrideIndicators



local RefreshOwnerStates = GUI._priv.RefreshOwnerStates









local MEDIA_GROUPS = {
    "\\addons\\dandersframes\\",
    "\\addons\\sharedmedia_mymedia\\",
}
local function MediaGroup(path)
    if path == "Solid" then return 0 end
    if type(path) ~= "string" then return #MEDIA_GROUPS + 1 end
    local p = path:lower():gsub("/", "\\")
    for i, home in ipairs(MEDIA_GROUPS) do
        if p:find(home, 1, true) then return i end
    end
    return #MEDIA_GROUPS + 1
end


local function SortMedia(list, pathOf)
    for _, o in ipairs(list) do o.group = MediaGroup(pathOf(o)) end
    table.sort(list, function(a, b)
        if a.group ~= b.group then return a.group < b.group end
        return a.value < b.value
    end)
end



local function MarkMediaGroup(row, list, i)
    local starts = i > 1 and list[i].group ~= list[i - 1].group
    if starts and not row.GroupDivider then
        local d = row:CreateTexture(nil, "OVERLAY")
        local ppu = GUI._priv.PixelsPerUnit and GUI._priv.PixelsPerUnit(row)
        d:SetPoint("TOPLEFT", 4, 0)
        d:SetPoint("TOPRIGHT", -4, 0)
        d:SetHeight((ppu and ppu > 0) and (1 / ppu) or 1)
        d:SetColorTexture(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.35)
        row.GroupDivider = d
    end
    if row.GroupDivider then row.GroupDivider:SetShown(starts) end
end





































function GUI:CreateExpirationControls(group, dbTable, opts)
    opts = opts or {}
    local parent        = opts.parent
    local include       = opts.include or {}
    local fullUpdate    = opts.fullUpdate or function() end
    local refreshStates = opts.refreshStates or function() end
    local L = DF.L




    local includeMatch = include.match ~= false
    local function enabled() return dbTable.expiryAlertEnabled and true or false end
    local function mode() return dbTable.expiryAlertMode or "BORDER" end
    local function isFrame() local m = mode(); return m == "BORDER" or m == "TINT" end


    local function onStructural() refreshStates(); fullUpdate() end

    local w = {}




    w.enable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable"], dbTable,
        "expiryAlertEnabled", onStructural), 28)
    w.enable.keepEnabled = true

















    w.threshold = group:AddWidget(GUI:CreateExpiringThresholdRow(parent, dbTable, {
        thresholdModeKey = "expiryAlertThresholdUnit",
        unitKeys  = { SECONDS = "expiryAlertThreshold", PERCENT = "expiryAlertThresholdPercent" },
        labels    = { SECONDS = L["Alert Below (seconds)"], PERCENT = L["Alert Below (%)"] },
        ranges    = { SECONDS = { min = 1, max = 60, step = 1 },
                      PERCENT = { min = 1, max = 100, step = 1 } },


        defaults  = { SECONDS = 5,
                      PERCENT = (DF.Expiration and DF.Expiration.PERCENT_THRESHOLD_DEFAULT) or 30 },
        refreshPage = onStructural,
    }), 54)



    local modeOptions = { _order = {} }
    local function addMode(key, label, on)
        if on == false then return end
        modeOptions[key] = label
        modeOptions._order[#modeOptions._order + 1] = key
    end
    addMode("BORDER", L["Border"], include.border)
    addMode("TINT", L["Tint"], include.tint)
    addMode("TEXT", L["Custom Text"], include.text)
    addMode("GLYPH", L["Glyph"], include.glyph)
    w.mode = group:AddWidget(GUI:CreateDropdown(parent, L["Type"], modeOptions,
        dbTable, "expiryAlertMode", onStructural), 54)


    w.text = group:AddWidget(GUI:CreateEditBox(parent, L["Alert Text"], dbTable, "expiryAlertText"), 48)
    w.text.hideOn = function() return mode() ~= "TEXT" end



    local glyphOptions = { _order = {} }
    for i, gl in ipairs(DF.ExpiryAlertGlyphs) do
        glyphOptions[gl.key] = DF:GetExpiryAlertGlyphEscape(gl.key, 16) .. " " .. L[gl.name]
        glyphOptions._order[i] = gl.key
    end
    w.glyph = group:AddWidget(GUI:CreateDropdown(parent, L["Glyph"], glyphOptions, dbTable, "expiryAlertGlyph"), 54)
    w.glyph.hideOn = function() return mode() ~= "GLYPH" end




    local function hideNonFrame() return not isFrame() end

    w.colorMode = group:AddWidget(GUI:CreateDropdown(parent, L["Color Mode"],
        { STATIC = L["Static"], BYTIME = L["Color by Time Remaining"] },
        dbTable, "expiryAlertBorderColorMode", onStructural), 54)
    w.colorMode.hideOn = hideNonFrame




    local expLinkW = GUI:GroupInnerWidth(group)
    w.colorsLink = GUI:CreateColorsPageLink(parent, expLinkW)
    group:AddWidget(w.colorsLink, (w.colorsLink.layoutHeight or 16) + 2)
    w.colorsLink.hideOn = hideNonFrame




    w.stepNote = group:AddWidget(GUI:CreateNote(parent,
        L["The expiry border and tint always step between colors."], { width = expLinkW }))
    w.stepNote.hideOn = function()
        return not isFrame() or dbTable.expiryAlertBorderColorMode ~= "BYTIME"
    end

    w.color = group:AddWidget(GUI:CreateColorPicker(parent, L["Border Color"], dbTable,
        "expiryAlertBorderColor", false, fullUpdate, fullUpdate, true), 28)
    w.color.hideOn = hideNonFrame


    w.color.disableOn = function() return dbTable.expiryAlertBorderColorMode == "BYTIME" end



    w.style = group:AddWidget(GUI:CreateDropdown(parent, L["Style"],
        { THIN = L["Thin"], MEDIUM = L["Medium"], THICK = L["Thick"], _order = { "THIN", "MEDIUM", "THICK" } },
        dbTable, "expiryAlertBorderThickness"), 54)
    w.style.hideOn = function() return mode() ~= "BORDER" end




    w.opacity = group:AddWidget(GUI:CreateSlider(parent, L["Opacity"], 0, 1, 0.05, dbTable, "expiryAlertBorderAlpha"), 54)
    w.opacity.hideOn = hideNonFrame




    if includeMatch then
        w.match = group:AddWidget(GUI:CreateCheckbox(parent, L["Match Icon Size"], dbTable,
            "expiryAlertBorderMatchIcon", onStructural), 28)
        w.match.hideOn = hideNonFrame
    end




    w.size = group:AddWidget(GUI:CreateSlider(parent, L["Size"], 6, 48, 1, dbTable, "expiryAlertSize"), 54)
    w.size.hideOn = function() return not includeMatch and isFrame() end
    w.size.disableOn = function() return includeMatch and isFrame() and dbTable.expiryAlertBorderMatchIcon ~= false end


    w.inset = group:AddWidget(GUI:CreateSlider(parent, L["Inset"], -10, 10, 1, dbTable, "expiryAlertBorderInset"), 54)
    w.inset.hideOn = hideNonFrame
    w.inset.tooltip = L["How far inside the icon edge the reveal sits. Negative values push it outward, so it rings the icon rather than sitting on it."]



    w.anchor = group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"],
        opts.anchorOptions or {
            CENTER = L["Center"], TOP = L["Top"], BOTTOM = L["Bottom"], LEFT = L["Left"], RIGHT = L["Right"],
            TOPLEFT = L["Top Left"], TOPRIGHT = L["Top Right"], BOTTOMLEFT = L["Bottom Left"], BOTTOMRIGHT = L["Bottom Right"],
            _order = { "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" },
        }, dbTable, "expiryAlertAnchor"), 54)
    w.anchor.hideOn = function() local m = mode(); return m ~= "TEXT" and m ~= "GLYPH" end



    w.offsetX = group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], -150, 150, 0.5, dbTable, "expiryAlertOffsetX"), 54)
    w.offsetY = group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], -150, 150, 0.5, dbTable, "expiryAlertOffsetY"), 54)



    group.disableChildrenOn = function() return not enabled() end

    return w
end




















































function GUI:CreatePandemicControls(group, dbTable, opts)
    opts = opts or {}
    local parent        = opts.parent
    local prefix        = opts.prefix
    local fullUpdate    = opts.fullUpdate or function() end
    local refreshStates = opts.refreshStates or function() end
    local L = DF.L
    local P = DF.Pandemic

    local function K(suffix) return P:Key(prefix, suffix) end





    local function mode() return dbTable[K("Mode")] or DF.Pandemic.DEFAULT_MODE end
    local function isTint() return mode() == "TINT" end
    local function isBorder() return mode() == "BORDER" end
    local function enabled() return dbTable[K("Enabled")] and true or false end
    local supported = P:IsSupported()

















    if P.SampleUnits then pcall(P.SampleUnits, P, "player", "target") end

    local function noWindow()
        if not opts.trackedIds then return false end
        local ok, ids = pcall(opts.trackedIds)
        if not ok then return false end
        return not P:MayHaveWindow(ids)
    end
    local masterGate = opts.masterGate
    local function gated(db) return masterGate and masterGate(db) or false end
    local function onStructural() refreshStates(); fullUpdate() end

    local w = {}
    local noteW = GUI:GroupInnerWidth(group)








    if not opts.noEnableToggle then
        w.enable = group:AddWidget(GUI:CreateCheckbox(parent, L["Enable"], dbTable,
            K("Enabled"), onStructural), 28)



        w.enable.keepEnabled = true



        w.enable.disableOn = function(db) return not supported or gated(db) or noWindow() end






        w.enable.tooltip = L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."]
    end




    w.explain = group:AddWidget(GUI:CreateNote(parent,
        L["Highlights an aura once you can refresh it without losing any of its remaining time. The game decides when that is, and it differs per spell — auras that can't be refreshed never light up."],
        { width = noteW }))



    w.unsupported = group:AddWidget(GUI:CreateNote(parent,
        L["This game build does not support refresh-window highlights."],
        { tone = "caution", prefix = "Note", width = noteW }))
    w.unsupported.hideOn = function() return supported end








    w.noWindow = group:AddWidget(GUI:CreateNote(parent,
        L["This aura has no refresh window, so a pandemic highlight would never appear. Use Expiration to warn when it is about to run out."],
        { tone = "caution", prefix = "Note", width = noteW }))
    w.noWindow.hideOn = function() return not noWindow() end

    w.mode = group:AddWidget(GUI:CreateDropdown(parent, L["Type"],
        { BORDER = L["Border"], TINT = L["Tint"], _order = { "BORDER", "TINT" } },
        dbTable, K("Mode"), onStructural), 54)














    w.flash = group:AddWidget(GUI:CreateCheckbox(parent, L["Flash"], dbTable,
        K("Flash"), onStructural), 28)
    w.flash.tooltip = L["Pulses the highlight in and out instead of holding it steady."]
    w.flashSpeed = group:AddWidget(GUI:CreateSlider(parent, L["Flash Speed"], 0.2, 3, 0.1,
        dbTable, K("FlashSpeed"), nil, onStructural, true), 54)
    w.flashSpeed.disableOn = function() return not dbTable[K("Flash")] end
    w.flashSpeed.tooltip = L["How long one pulse out and back takes, in seconds. Higher values pulse more slowly."]



    local function hideTint() return not isTint() end
    w.tintColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Color"], dbTable,
        K("TintColor"), false, fullUpdate, fullUpdate, true), 28)
    w.tintColor.hideOn = hideTint
    w.tintAlpha = group:AddWidget(GUI:CreateSlider(parent, L["Opacity"], 0, 1, 0.05,
        dbTable, K("TintAlpha")), 54)
    w.tintAlpha.hideOn = hideTint
    w.tintInset = group:AddWidget(GUI:CreateSlider(parent, L["Inset"], -10, 10, 1,
        dbTable, K("TintInset")), 54)
    w.tintInset.hideOn = hideTint
    w.tintInset.tooltip = L["How far inside the icon edge the highlight sits. Negative values push it outward, so it rings the icon rather than sitting on it."]





















    w.border = GUI:CreateBorderControls(group, dbTable, P:BorderPrefix(prefix), {
        parent       = parent,
        noShowToggle = true,














        include      = {
            inset = true, offset = true, blendMode = true,
            gradient = true, shadow = true, alpha = true,
            animate = true,
        },
        hideWhen     = function() return not isBorder() end,
        fullUpdate   = fullUpdate,
        refreshStates = refreshStates,
    })










    if opts.expiryCollision then
        local function bothOn()
            return (enabled() and dbTable.expiryAlertEnabled and dbTable.expiryAlertMode) and true or false
        end




        w.tintClash = group:AddWidget(GUI:CreateNote(parent,
            L["Expiration and Pandemic are both set to Tint. They cover the same area, so only one will ever be seen."],
            { tone = "caution", prefix = "Warning", width = noteW }))
        w.tintClash.hideOn = function()
            return not (bothOn() and isTint() and dbTable.expiryAlertMode == "TINT")
        end





        w.borderClash = group:AddWidget(GUI:CreateNote(parent,
            L["Expiration and Pandemic both draw a border at this inset. Give one of them a different Inset to show both at once."],
            { tone = "info", prefix = "Tip", width = noteW }))
        w.borderClash.hideOn = function()
            if not (bothOn() and isBorder() and dbTable.expiryAlertMode == "BORDER") then return true end
            local mine = tonumber(dbTable[P:BorderPrefix(prefix) .. "BorderInset"]) or 0
            return mine ~= (tonumber(dbTable.expiryAlertBorderInset) or 0)
        end
    end







    group.disableChildrenOn = function(db)
        return not supported or noWindow() or gated(db) or not enabled()
    end

    return w
end



function GUI:CreateExpiringSubheader(parent, text)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetHeight(18)
    local label = frame:CreateFontString(nil, "OVERLAY")
    GUI:SetSettingsFont(label, 8, "")
    label:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 2, 1)
    label:SetText(text)
    local c = GetThemeColor()
    label:SetTextColor(c.r, c.g, c.b, 0.75)
    return frame
end























function GUI:CreateExpiringThresholdRow(parent, dbTable, opts)
    opts = opts or {}
    local tKey = opts.thresholdKey
    local mKey = opts.thresholdModeKey
    local unitKeys = opts.unitKeys
    local refresh = opts.refreshPage or function() end
    local width = opts.width or 248
    local labels = opts.labels or {}
    local ranges = opts.ranges or {}
    local modeText = opts.modeText or {}
    local function secondsNow() return mKey and dbTable[mKey] == "SECONDS" or false end
    local isSeconds = secondsNow()

    local container = CreateFrame("Frame", nil, parent)
    container:SetHeight(54)
    container:SetWidth(width)



    local function unitSpec(sec)
        local r = ranges[sec and "SECONDS" or "PERCENT"]
        if sec then
            return labels.SECONDS or L["Expiring Threshold (seconds)"],
                   (r and r.min) or 1, (r and r.max) or 60, (r and r.step) or 1
        end
        return labels.PERCENT or L["Expiring Threshold (%)"],
               (r and r.min) or 5, (r and r.max) or 100, (r and r.step) or 5
    end

    local label, minV, maxV, step = unitSpec(isSeconds)
    local slider
    if unitKeys then


        local function keyNow() return secondsNow() and unitKeys.SECONDS or unitKeys.PERCENT end
        local function readValue()
            local k = keyNow()
            local v = tonumber(dbTable and dbTable[k])
            if v == nil then
                local _, dMin = unitSpec(secondsNow())
                v = (opts.defaults and opts.defaults[secondsNow() and "SECONDS" or "PERCENT"]) or dMin
                if dbTable then dbTable[k] = v end
            end
            return v
        end
        slider = GUI:CreateSlider(container, label, minV, maxV, step,
            nil, nil, nil, nil, nil,
            readValue, function(v) if dbTable then dbTable[keyNow()] = v end end)
        slider.refreshContent = function(self)
            local sec = secondsNow()
            local lbl, lo, hi = unitSpec(sec)
            if self.label then self.label:SetText(lbl) end
            self:SetRange(lo, hi)
        end
    else












        if isSeconds then
            if tKey and dbTable[tKey] and dbTable[tKey] > maxV then dbTable[tKey] = 10 end
        else
            if tKey and dbTable[tKey] and dbTable[tKey] < minV then dbTable[tKey] = 30 end
        end
        slider = GUI:CreateSlider(container, label, minV, maxV, step, dbTable, tKey)
    end
    slider:SetPoint("TOPLEFT", 0, 0)
    slider:SetWidth(width)




    local modeBtn = GUI:CreateSegmentToggle(container, {
        { value = "SECONDS", label = modeText.SECONDS or L["s"], tooltip = L["Seconds"] },
        { value = "PERCENT", label = modeText.PERCENT or L["%"], tooltip = L["Percent"] },
    }, dbTable, mKey, function(newVal)
        local toSeconds = (newVal == "SECONDS")


        if not unitKeys and tKey then
            local r = opts.resetValues or {}
            dbTable[tKey] = toSeconds and (r.SECONDS or 10) or (r.PERCENT or 30)
        end
        refresh()


        if slider.refreshContent then slider:refreshContent() end
    end, {
        segmentWidth = opts.modeSegmentWidth or 26,
        fallbackValue = "PERCENT",
        tooltipLines = { L["Threshold Mode"] },
    })
    modeBtn:SetPoint("BOTTOMRIGHT", slider, "TOPRIGHT", -10, 2)






    container.SetEnabled = function(_, enabled)
        container:SetAlpha(enabled and 1 or 0.4)
        if slider.SetEnabled then slider:SetEnabled(enabled) end
        modeBtn:SetEnabled(enabled)
    end

    container.refreshContent = function()
        modeBtn:Refresh()
        if slider.refreshContent then slider:refreshContent() end
    end

    return container
end








local function DecomposeGrowth(growth)
    local primary, secondary = strsplit("_", growth or "LEFT_UP")
    if not secondary then

        return "HORIZONTAL", "UP", "LEFT"
    end
    if primary == "CENTER" then
        if secondary == "UP" or secondary == "DOWN" then
            return "HORIZONTAL", secondary, "CENTER"
        else
            return "VERTICAL", secondary, "CENTER"
        end
    elseif primary == "LEFT" or primary == "RIGHT" then
        return "HORIZONTAL", secondary, primary
    else
        return "VERTICAL", secondary, primary
    end
end


local function ComposeGrowth(orientation, wrap, direction)

    if not wrap then
        wrap = (orientation == "HORIZONTAL") and "UP" or "LEFT"
    end
    if direction == "CENTER" then
        return "CENTER_" .. wrap
    else
        return direction .. "_" .. (wrap or "UP")
    end
end


local ORIENTATION_MAP = {
    UP = "LEFT", DOWN = "RIGHT", LEFT = "UP", RIGHT = "DOWN",
}

function GUI:CreateGrowthControl(parent, db, dbKey, callback)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 155)


    local curOrientation, curWrap, curDirection = DecomposeGrowth(db[dbKey] or "LEFT_UP")




    local ORIENT_OPTIONS = {
        HORIZONTAL = L["Horizontal"],
        VERTICAL = L["Vertical"],
        _order = {"HORIZONTAL", "VERTICAL"},
    }
    local WRAP_OPTIONS = {
        HORIZONTAL = { UP = L["Up"], DOWN = L["Down"], _order = {"UP", "DOWN"} },
        VERTICAL = { LEFT = L["Left"], RIGHT = L["Right"], _order = {"LEFT", "RIGHT"} },
    }




    local DIR_OPTIONS = {
        HORIZONTAL = { LEFT = L["Left"], CENTER = L["From Center"], RIGHT = L["Right"], _order = {"LEFT", "CENTER", "RIGHT"} },
        VERTICAL = { UP = L["Up"], CENTER = L["From Center"], DOWN = L["Down"], _order = {"UP", "CENTER", "DOWN"} },
    }


    local function WriteBack()
        db[dbKey] = ComposeGrowth(curOrientation, curWrap, curDirection)
        DF:UpdateAll()
        if callback then callback() end
        if parent.RefreshStates then parent:RefreshStates() end
    end


    local function BuildMiniDropdown(yOffset, label, options, getValue, setValue)
        local frame = CreateFrame("Frame", nil, container)
        frame:SetPoint("TOPLEFT", 0, yOffset)
        frame:SetPoint("TOPRIGHT", 0, yOffset)
        frame:SetHeight(50)

        local lbl = frame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        lbl:SetPoint("TOPLEFT", 0, 0)
        lbl:SetText(label)
        lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

        local btn = CreateFrame("Button", nil, frame, "BackdropTemplate")
        btn:SetPoint("TOPLEFT", 0, -16)
        btn:SetPoint("TOPRIGHT", 0, -16)
        btn:SetHeight(24)
        CreateElementBackdrop(btn)

        btn.Text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        btn.Text:SetPoint("LEFT", 8, 0)
        btn.Text:SetPoint("RIGHT", -20, 0)
        btn.Text:SetJustifyH("LEFT")
        btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

        local arrow = btn:CreateTexture(nil, "OVERLAY")
        arrow:SetPoint("RIGHT", -8, 0)
        arrow:SetSize(12, 12)
        arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
        arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

        local menuFrame = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        menuFrame:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
        menuFrame:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", 0, -2)
        menuFrame:SetFrameStrata("FULLSCREEN_DIALOG")





        menuFrame:EnableMouse(true)
        GUI:RegisterMenu(menuFrame)
        menuFrame:SetClampedToScreen(true)
        CreateElementBackdrop(menuFrame)
        menuFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.98)
        menuFrame:Hide()

        menuFrame:SetScript("OnHide", function()
            if S.currentOpenDropdown == menuFrame then
                S.currentOpenDropdown = nil
            end
        end)

        local menuButtons = {}




        local pool = {}


        frame.Rebuild = function(self, newOptions)
            for _, mb in ipairs(pool) do mb:Hide() end
            wipe(menuButtons)

            local sorted = {}
            if newOptions._order then
                for _, k in ipairs(newOptions._order) do
                    if newOptions[k] then
                        sorted[#sorted + 1] = { key = k, value = newOptions[k] }
                    end
                end
            else
                for k, v in pairs(newOptions) do
                    if k ~= "_order" then
                        sorted[#sorted + 1] = { key = k, value = v }
                    end
                end
                table.sort(sorted, function(a, b) return a.value < b.value end)
            end

            local menuHeight = 0
            for i, opt in ipairs(sorted) do
                local menuBtn = pool[i]
                if not menuBtn then
                    menuBtn = CreateFrame("Button", nil, menuFrame)
                    menuBtn:SetPoint("TOPLEFT", 2, -2 - (i - 1) * 22)
                    menuBtn:SetPoint("TOPRIGHT", -2, -2 - (i - 1) * 22)
                    menuBtn:SetHeight(22)
                    menuBtn.Text = menuBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                    menuBtn.Text:SetPoint("LEFT", 8, 0)
                    menuBtn.Highlight = menuBtn:CreateTexture(nil, "HIGHLIGHT")
                    menuBtn.Highlight:SetAllPoints()
                    pool[i] = menuBtn
                end
                menuBtn:Show()
                menuBtn.Text:SetText(opt.value)
                menuBtn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                local c = GetThemeColor()
                menuBtn.Highlight:SetColorTexture(c.r, c.g, c.b, 0.3)

                menuBtn:SetScript("OnClick", function()
                    setValue(opt.key)
                    WriteBack()
                    btn.Text:SetText(opt.value)
                    menuFrame:Hide()
                end)

                menuButtons[#menuButtons + 1] = menuBtn
                menuHeight = menuHeight + 22
            end
            menuFrame:SetHeight(menuHeight + 4)


            local curVal = getValue()
            btn.Text:SetText(newOptions[curVal] or tostring(curVal) or L["Select..."])
        end

        btn:SetScript("OnEnter", function(self)
            self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)
        end)
        btn:SetScript("OnLeave", function(self)
            self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        end)

        btn:SetScript("OnClick", function(self)
            if menuFrame:IsShown() then
                menuFrame:Hide()
                S.currentOpenDropdown = nil
            else
                GUI:CloseAllMenus()

                local curVal = getValue()
                local curDisplay = options[curVal]
                for _, mb in ipairs(menuButtons) do
                    if mb.Text:GetText() == curDisplay then
                        mb.Text:SetTextColor(GetThemeColor().r, GetThemeColor().g, GetThemeColor().b)
                    else
                        mb.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                    end
                end

                if GUI.RaiseMenuOverOpener then GUI:RaiseMenuOverOpener(menuFrame, btn) end
                menuFrame:Show()
                S.currentOpenDropdown = menuFrame
            end
        end)




        frame.btn = btn
        frame.Label = lbl
        frame:Rebuild(options)
        return frame
    end


    local wrapDD, dirDD
    local orientDD = BuildMiniDropdown(0, L["Orientation"], ORIENT_OPTIONS,
        function() return curOrientation end,
        function(val)
            if val ~= curOrientation then

                curWrap = ORIENTATION_MAP[curWrap] or curWrap
                curDirection = (curDirection == "CENTER") and "CENTER" or (ORIENTATION_MAP[curDirection] or curDirection)
                curOrientation = val

                wrapDD:Rebuild(WRAP_OPTIONS[curOrientation])
                dirDD:Rebuild(DIR_OPTIONS[curOrientation])
            end
        end
    )

    wrapDD = BuildMiniDropdown(-50, L["Wrap"], WRAP_OPTIONS[curOrientation],
        function() return curWrap end,
        function(val) curWrap = val end
    )




    dirDD = BuildMiniDropdown(-100, L["Grow"], DIR_OPTIONS[curOrientation],
        function() return curDirection end,
        function(val) curDirection = val end
    )


    container.SetEnabled = function(self, enabled)
        local alpha = enabled and 1.0 or 0.4
        self:SetAlpha(alpha)
        orientDD.btn:SetEnabled(enabled)
        wrapDD.btn:SetEnabled(enabled)
        dirDD.btn:SetEnabled(enabled)
    end


    container.refreshContent = function(self)
        curOrientation, curWrap, curDirection = DecomposeGrowth(db[dbKey] or "LEFT_UP")
        orientDD:Rebuild(ORIENT_OPTIONS)
        wrapDD:Rebuild(WRAP_OPTIONS[curOrientation])
        dirDD:Rebuild(DIR_OPTIONS[curOrientation])
    end









    GUI:AttachTooltip(container, L["Growth Direction"], orientDD.Label)

    return container
end





function GUI:CreateTextureDropdown(parent, label, dbTable, dbKey, callback, customOptions)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 50)


    local lbl = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)


    if dbKey and type(dbKey) == "string" then
        local function onReset()
            if DF.AutoProfilesUI then
                DF.AutoProfilesUI:ResetProfileSetting(dbKey)
                local globalVal = DF.AutoProfilesUI:GetGlobalValue(dbKey)
                if dbTable and dbKey then
                    dbTable[dbKey] = globalVal
                end
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(globalVal)
                end
                DF:UpdateAll()
                if callback then callback() end
            end
        end
        AddOverrideIndicators(GUI, container, lbl, dbKey, onReset, 6, nil, dbTable)
        GUI:PinModifiedDotTopLeft(container, lbl)
    end
    

    local btn = CreateFrame("Button", nil, container, "BackdropTemplate")
    btn:SetPoint("TOPLEFT", 0, -16)
    btn:SetPoint("TOPRIGHT", 0, -16)
    btn:SetHeight(24)
    CreateElementBackdrop(btn)
    

    btn.Preview = btn:CreateTexture(nil, "ARTWORK")
    btn.Preview:SetPoint("LEFT", 4, 0)
    btn.Preview:SetSize(80, 16)
    
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    btn.Text:SetPoint("LEFT", btn.Preview, "RIGHT", 6, 0)
    btn.Text:SetPoint("RIGHT", -20, 0)
    btn.Text:SetJustifyH("LEFT")

    btn.Text:SetWordWrap(false)
    btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)





    btn:SetScript("OnSizeChanged", function(self, w)
        self.Preview:SetWidth(math.max(40, math.min(80, math.floor(((w or 0) - 100) / 2))))
    end)
    

    local arrow = btn:CreateTexture(nil, "OVERLAY")
    arrow:SetPoint("RIGHT", -8, 0)
    arrow:SetSize(12, 12)
    arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
    arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    
    local function UpdateText()
        if dbTable and dbKey then
            local val = dbTable[dbKey]
            local displayName
            if customOptions then

                displayName = customOptions[val]
            else

                displayName = DF:GetTextureNameFromPath(val)
            end

















            local isMissing = type(val) == "string" and val ~= "" and val ~= "Solid"
                and DF.IsTexturePresent and DF.IsTexturePresent(val) == false
            local shown = displayName
            if not shown and type(val) == "string" and val ~= "" and val ~= "Solid" then
                shown = val:match("([^\\]+)$") or val
            end
            if shown and isMissing then
                btn.Text:SetText(("|cffff7f3f%s|r %s"):format(shown, L["(missing)"]))
            else
                btn.Text:SetText(shown or L["Select..."])
            end

            if val == "Solid" then
                btn.Preview:SetColorTexture(0.3, 0.3, 0.3, 1)
            else












                DF:SafeSetTexture(btn.Preview, val)
                btn.Preview:SetVertexColor(0.3, 0.7, 0.3)
            end
        end
    end
    

    local menuFrame = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    menuFrame:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
    menuFrame:SetFrameStrata("FULLSCREEN_DIALOG")





    menuFrame:EnableMouse(true)
    GUI:RegisterMenu(menuFrame)
    menuFrame:SetClampedToScreen(true)
    CreateElementBackdrop(menuFrame)
    menuFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.98)
    menuFrame:Hide()
    

    local SEARCH_HEIGHT = 26
    local searchBox = CreateFrame("EditBox", nil, menuFrame, "BackdropTemplate")
    searchBox:SetPoint("TOPLEFT", 4, -4)
    searchBox:SetPoint("TOPRIGHT", -4, -4)
    searchBox:SetHeight(22)
    searchBox:SetAutoFocus(false)
    searchBox:SetFontObject(DFFontHighlightSmall)
    searchBox:SetTextInsets(24, 8, 0, 0)
    CreateElementBackdrop(searchBox)
    searchBox:SetBackdropColor(0.1, 0.1, 0.1, 1)
    

    local searchIcon = searchBox:CreateTexture(nil, "OVERLAY")
    searchIcon:SetPoint("LEFT", 6, 0)
    searchIcon:SetSize(12, 12)
    searchIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png")
    searchIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    

    local placeholder = searchBox:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    placeholder:SetPoint("LEFT", 24, 0)
    placeholder:SetText(L["Search textures..."])
    placeholder:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.6)
    
    searchBox:SetScript("OnEditFocusGained", function() placeholder:Hide() end)
    searchBox:SetScript("OnEditFocusLost", function() 
        if searchBox:GetText() == "" then placeholder:Show() end
    end)
    

    menuFrame:SetScript("OnHide", function()
        if S.currentOpenDropdown == menuFrame then
            S.currentOpenDropdown = nil
        end
        searchBox:SetText("")
        searchBox:ClearFocus()
        placeholder:Show()
    end)
    

    local scrollFrame = CreateFrame("ScrollFrame", nil, menuFrame, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 2, -(SEARCH_HEIGHT + 4))
    scrollFrame:SetPoint("BOTTOMRIGHT", -20, 2)
    
    local scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetWidth(234)
    scrollFrame:SetScrollChild(scrollChild)
    
    StyleScrollBar(scrollFrame)



    local function SelectTexture(key)




        if GUI:Call("interceptWrite", dbTable, dbKey, key) then
            UpdateText()
            menuFrame:Hide()
            if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators(key) end
            return
        end
        dbTable[dbKey] = key


        GUI:Call("onSettingWritten", dbTable, dbKey, key, label, callback)
        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(key)
        end
        UpdateText()
        menuFrame:Hide()
        DF:UpdateAll()
        if callback then callback() end
        RefreshOwnerStates(parent)
    end



    container.DotWrite = SelectTexture
    container.DotAccepts = function(v) return type(v) == "string" end
    container.FormatDotValue = function(v)
        if type(v) ~= "string" then return nil end
        if customOptions then return customOptions[v] end
        return DF:GetTextureNameFromPath(v) or v:match("([^\\]+)$") or v
    end

    local menuButtons = {}
    local ITEM_HEIGHT = 28
    local MAX_VISIBLE = 8





    local rowPool = {}
    local function RebuildMenu(filterText)
        for _, menuBtn in ipairs(menuButtons) do menuBtn:Hide() end
        wipe(menuButtons)


        local options = customOptions or DF:GetTextureList()
        local sortedOptions = {}
        

        filterText = filterText and filterText:lower() or ""
        
        for k, v in pairs(options) do
            if filterText == "" or v:lower():find(filterText, 1, true) then
                table.insert(sortedOptions, {key = k, value = v})
            end
        end
        SortMedia(sortedOptions, function(o) return o.key end)
        

        local menuHeight = math.min(#sortedOptions, MAX_VISIBLE) * ITEM_HEIGHT + SEARCH_HEIGHT + 8
        menuFrame:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", 0, -2)
        menuFrame:SetHeight(menuHeight)
        scrollChild:SetHeight(#sortedOptions * ITEM_HEIGHT)
        

        for i, opt in ipairs(sortedOptions) do
            local menuBtn = rowPool[i]
            if not menuBtn then
                menuBtn = CreateFrame("Button", nil, scrollChild)
                menuBtn:SetSize(234, ITEM_HEIGHT)
                menuBtn:SetPoint("TOPLEFT", 0, -(i - 1) * ITEM_HEIGHT)
                menuBtn.Preview = menuBtn:CreateTexture(nil, "ARTWORK")
                menuBtn.Preview:SetPoint("LEFT", 4, 0)
                menuBtn.Preview:SetSize(80, 18)
                menuBtn.Text = menuBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                menuBtn.Text:SetPoint("LEFT", 90, 0)
                menuBtn.Highlight = menuBtn:CreateTexture(nil, "HIGHLIGHT")
                menuBtn.Highlight:SetAllPoints()
                rowPool[i] = menuBtn
            end
            menuBtn:Show()
            MarkMediaGroup(menuBtn, sortedOptions, i)



            if opt.key == "Solid" then
                menuBtn.Preview:SetColorTexture(0.3, 0.3, 0.3, 1)
                menuBtn.Preview:SetVertexColor(1, 1, 1)
            else




                DF:SafeSetTexture(menuBtn.Preview, opt.key)
                menuBtn.Preview:SetVertexColor(0.3, 0.7, 0.3)
            end

            menuBtn.Text:SetText(opt.value)
            

            if dbTable[dbKey] == opt.key then
                menuBtn.Text:SetTextColor(GetThemeColor().r, GetThemeColor().g, GetThemeColor().b)
            else
                menuBtn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            end
            
            local c = GetThemeColor()
            menuBtn.Highlight:SetColorTexture(c.r, c.g, c.b, 0.3)

            menuBtn:SetScript("OnClick", function()
                SelectTexture(opt.key)
            end)

            table.insert(menuButtons, menuBtn)
        end
    end


    searchBox:SetScript("OnTextChanged", function(self)
        RebuildMenu(self:GetText())
    end)


    searchBox:SetScript("OnEscapePressed", function()
        menuFrame:Hide()
    end)

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
    end)

    btn:SetScript("OnClick", function(self)
        if menuFrame:IsShown() then
            menuFrame:Hide()
            S.currentOpenDropdown = nil
        else

            GUI:CloseAllMenus()

            RebuildMenu()





            if GUI.RaiseMenuOverOpener then GUI:RaiseMenuOverOpener(menuFrame, btn) end
            menuFrame:Show()
            S.currentOpenDropdown = menuFrame

            searchBox:SetFocus()
        end
    end)

    btn:SetScript("OnShow", UpdateText)
    UpdateText()


























    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()

            if btn and btn.Preview then UpdateText() end
        end)
    end





    local function RefreshDisplay()
        UpdateText()
        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(dbTable and dbTable[dbKey])
        end
    end


    container:SetScript("OnShow", RefreshDisplay)













    container.refreshValue = RefreshDisplay

    container.SetEnabled = function(self, enabled)


        self.dotLocked = not enabled
        self:SetAlpha(enabled and 1 or 0.4)
        btn:SetEnabled(enabled)
        if enabled then
            lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else
            lbl:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            btn.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
    end


    if DF.Search and dbKey and type(dbKey) == "string" then
        local currentOptions = customOptions or DF:GetTextureList()
        container.searchEntry = DF.Search:RegisterDropdown(label, dbKey, currentOptions, nil, callback)
        DF.Search:LinkSourceWidget(container)
    end



    GUI:AttachTooltip(container, label or L["Texture"], lbl)

    return container
end








function GUI:CreateFontDropdown(parent, label, dbTable, dbKey, callback, inheritKey)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 50)


    local lbl = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)


    if dbKey and type(dbKey) == "string" then
        local function onReset()
            if DF.AutoProfilesUI then
                DF.AutoProfilesUI:ResetProfileSetting(dbKey)
                local globalVal = DF.AutoProfilesUI:GetGlobalValue(dbKey)
                if dbTable and dbKey then
                    dbTable[dbKey] = globalVal
                end
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(globalVal)
                end
                DF:UpdateAll()
                if callback then callback() end
            end
        end
        AddOverrideIndicators(GUI, container, lbl, dbKey, onReset, 6, nil, dbTable)
        GUI:PinModifiedDotTopLeft(container, lbl)
    end
    

    local btn = CreateFrame("Button", nil, container, "BackdropTemplate")
    btn:SetPoint("TOPLEFT", 0, -16)
    btn:SetPoint("TOPRIGHT", 0, -16)
    btn:SetHeight(24)
    CreateElementBackdrop(btn)
    
    btn.Text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -20, 0)
    btn.Text:SetJustifyH("LEFT")

    btn.Text:SetWordWrap(false)
    btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    

    local arrow = btn:CreateTexture(nil, "OVERLAY")
    arrow:SetPoint("RIGHT", -8, 0)
    arrow:SetSize(12, 12)
    arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
    arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    
    local function UpdateText()
        if dbTable and dbKey then
            local val = dbTable[dbKey] or (inheritKey and dbTable[inheritKey])

            local displayName = DF:GetFontNameFromPath(val)
            btn.Text:SetText(displayName or L["Select..."])

            local fontPath = DF:GetFontPath(val)
            if fontPath then
                local success = pcall(function()
                    btn.Text:SetFont(fontPath, 12, "")
                end)
                if not success then
                    btn.Text:SetFontObject(DFFontHighlightSmall)
                end
            end
        end
    end
    

    local menuFrame = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    menuFrame:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
    menuFrame:SetFrameStrata("FULLSCREEN_DIALOG")





    menuFrame:EnableMouse(true)
    GUI:RegisterMenu(menuFrame)
    menuFrame:SetClampedToScreen(true)
    CreateElementBackdrop(menuFrame)
    menuFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.98)
    menuFrame:Hide()
    

    local SEARCH_HEIGHT = 26
    local searchBox = CreateFrame("EditBox", nil, menuFrame, "BackdropTemplate")
    searchBox:SetPoint("TOPLEFT", 4, -4)
    searchBox:SetPoint("TOPRIGHT", -4, -4)
    searchBox:SetHeight(22)
    searchBox:SetAutoFocus(false)
    searchBox:SetFontObject(DFFontHighlightSmall)
    searchBox:SetTextInsets(24, 8, 0, 0)
    CreateElementBackdrop(searchBox)
    searchBox:SetBackdropColor(0.1, 0.1, 0.1, 1)
    

    local searchIcon = searchBox:CreateTexture(nil, "OVERLAY")
    searchIcon:SetPoint("LEFT", 6, 0)
    searchIcon:SetSize(12, 12)
    searchIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png")
    searchIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    

    local placeholder = searchBox:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    placeholder:SetPoint("LEFT", 24, 0)
    placeholder:SetText(L["Search fonts..."])
    placeholder:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.6)
    
    searchBox:SetScript("OnEditFocusGained", function() placeholder:Hide() end)
    searchBox:SetScript("OnEditFocusLost", function() 
        if searchBox:GetText() == "" then placeholder:Show() end
    end)
    

    menuFrame:SetScript("OnHide", function()
        if S.currentOpenDropdown == menuFrame then
            S.currentOpenDropdown = nil
        end
        searchBox:SetText("")
        searchBox:ClearFocus()
        placeholder:Show()
    end)
    

    local scrollFrame = CreateFrame("ScrollFrame", nil, menuFrame, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 2, -(SEARCH_HEIGHT + 4))
    scrollFrame:SetPoint("BOTTOMRIGHT", -20, 2)
    
    local scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetWidth(234)
    scrollFrame:SetScrollChild(scrollChild)
    
    StyleScrollBar(scrollFrame)



    local function SelectFont(key)


        if GUI:Call("interceptWrite", dbTable, dbKey, key) then
            UpdateText()
            menuFrame:Hide()
            if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators(key) end
            return
        end

        dbTable[dbKey] = key


        GUI:Call("onSettingWritten", dbTable, dbKey, key, label, callback)
        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(key)
        end
        UpdateText()
        menuFrame:Hide()
        DF:UpdateAll()
        if callback then callback() end
        RefreshOwnerStates(parent)
    end



    container.DotWrite = SelectFont
    container.DotAccepts = function(v) return type(v) == "string" end
    container.FormatDotValue = function(v)
        if type(v) == "string" then return DF:GetFontNameFromPath(v) or v end
    end

    local menuButtons = {}
    local ITEM_HEIGHT = 24
    local MAX_VISIBLE = 10





    local rowPool = {}
    local function RebuildMenu(filterText)
        for _, menuBtn in ipairs(menuButtons) do menuBtn:Hide() end
        wipe(menuButtons)


        local options = DF:GetFontList()
        local sortedOptions = {}
        

        filterText = filterText and filterText:lower() or ""
        
        for k, v in pairs(options) do
            if filterText == "" or v:lower():find(filterText, 1, true) then
                table.insert(sortedOptions, {key = k, value = v})
            end
        end
        SortMedia(sortedOptions, function(o) return DF:GetFontPath(o.key) end)
        

        local menuHeight = math.min(#sortedOptions, MAX_VISIBLE) * ITEM_HEIGHT + SEARCH_HEIGHT + 8
        menuFrame:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", 0, -2)
        menuFrame:SetHeight(menuHeight)
        scrollChild:SetHeight(#sortedOptions * ITEM_HEIGHT)
        

        for i, opt in ipairs(sortedOptions) do
            local menuBtn = rowPool[i]
            if not menuBtn then
                menuBtn = CreateFrame("Button", nil, scrollChild)
                menuBtn:SetSize(234, ITEM_HEIGHT)
                menuBtn:SetPoint("TOPLEFT", 0, -(i - 1) * ITEM_HEIGHT)
                menuBtn.Text = menuBtn:CreateFontString(nil, "OVERLAY")
                menuBtn.Text:SetPoint("LEFT", 8, 0)
                menuBtn.Text:SetPoint("RIGHT", -8, 0)
                menuBtn.Text:SetJustifyH("LEFT")
                menuBtn.Highlight = menuBtn:CreateTexture(nil, "HIGHLIGHT")
                menuBtn.Highlight:SetAllPoints()
                rowPool[i] = menuBtn
            end
            menuBtn:Show()
            MarkMediaGroup(menuBtn, sortedOptions, i)
            

            menuBtn.Text:SetFontObject(DFFontHighlightSmall)
            

            local LSM = DF.GetLSM and DF.GetLSM()
            if LSM then
                local fontPath = LSM:Fetch("font", opt.key)
                if fontPath then
                    pcall(function()
                        menuBtn.Text:SetFont(fontPath, 12, "")
                    end)
                end
            end
            
            menuBtn.Text:SetText(opt.value)
            

            local currentValue = dbTable[dbKey]
            local currentName = DF:GetFontNameFromPath(currentValue)
            if currentName == opt.key or currentValue == opt.key then
                menuBtn.Text:SetTextColor(GetThemeColor().r, GetThemeColor().g, GetThemeColor().b)
            else
                menuBtn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            end
            
            local c = GetThemeColor()
            menuBtn.Highlight:SetColorTexture(c.r, c.g, c.b, 0.3)

            menuBtn:SetScript("OnClick", function()
                SelectFont(opt.key)
            end)
            
            table.insert(menuButtons, menuBtn)
        end
    end
    

    searchBox:SetScript("OnTextChanged", function(self)
        RebuildMenu(self:GetText())
    end)
    

    searchBox:SetScript("OnEscapePressed", function()
        menuFrame:Hide()
    end)
    
    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
    end)
    
    btn:SetScript("OnClick", function(self)
        if menuFrame:IsShown() then
            menuFrame:Hide()
            S.currentOpenDropdown = nil
        else

            GUI:CloseAllMenus()

            RebuildMenu()

            if GUI.RaiseMenuOverOpener then GUI:RaiseMenuOverOpener(menuFrame, btn) end
            menuFrame:Show()
            S.currentOpenDropdown = menuFrame

            searchBox:SetFocus()
        end
    end)
    
    btn:SetScript("OnShow", UpdateText)
    UpdateText()





    local function RefreshDisplay()
        UpdateText()
        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(dbTable and dbTable[dbKey])
        end
    end


    container:SetScript("OnShow", RefreshDisplay)












    container.refreshValue = RefreshDisplay

    container.SetEnabled = function(self, enabled)


        self.dotLocked = not enabled
        self:SetAlpha(enabled and 1 or 0.4)
        btn:SetEnabled(enabled)
        if enabled then
            lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else
            lbl:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            btn.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
    end
    

    if DF.Search and dbKey and type(dbKey) == "string" then
        container.searchEntry = DF.Search:RegisterDropdown(label, dbKey, DF:GetFontList(), nil, callback)
        DF.Search:LinkSourceWidget(container)
    end



    GUI:AttachTooltip(container, label or L["Font"], lbl)

    return container
end





function GUI:CreateSoundDropdown(parent, label, dbTable, dbKey, callback)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 50)


    local lbl = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)


    local btn = CreateFrame("Button", nil, container, "BackdropTemplate")
    btn:SetPoint("TOPLEFT", 0, -16)
    btn:SetPoint("TOPRIGHT", 0, -16)
    btn:SetHeight(24)
    CreateElementBackdrop(btn)

    btn.Text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    btn.Text:SetPoint("LEFT", 8, 0)
    btn.Text:SetPoint("RIGHT", -20, 0)
    btn.Text:SetJustifyH("LEFT")
    btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)


    local arrow = btn:CreateTexture(nil, "OVERLAY")
    arrow:SetPoint("RIGHT", -8, 0)
    arrow:SetSize(12, 12)
    arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
    arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    local function UpdateText()
        if dbTable and dbKey then
            local val = dbTable[dbKey]
            btn.Text:SetText(val or L["Select..."])
        end
    end


    local menuFrame = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    menuFrame:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
    menuFrame:SetFrameStrata("FULLSCREEN_DIALOG")





    menuFrame:EnableMouse(true)
    GUI:RegisterMenu(menuFrame)
    menuFrame:SetClampedToScreen(true)
    CreateElementBackdrop(menuFrame)
    menuFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.98)
    menuFrame:Hide()


    local SEARCH_HEIGHT = 26
    local searchBox = CreateFrame("EditBox", nil, menuFrame, "BackdropTemplate")
    searchBox:SetPoint("TOPLEFT", 4, -4)
    searchBox:SetPoint("TOPRIGHT", -4, -4)
    searchBox:SetHeight(22)
    searchBox:SetAutoFocus(false)
    searchBox:SetFontObject(DFFontHighlightSmall)
    searchBox:SetTextInsets(24, 8, 0, 0)
    CreateElementBackdrop(searchBox)
    searchBox:SetBackdropColor(0.1, 0.1, 0.1, 1)


    local searchIcon = searchBox:CreateTexture(nil, "OVERLAY")
    searchIcon:SetPoint("LEFT", 6, 0)
    searchIcon:SetSize(12, 12)
    searchIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png")
    searchIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)


    local searchPlaceholder = searchBox:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    searchPlaceholder:SetPoint("LEFT", 24, 0)
    searchPlaceholder:SetText(L["Search sounds..."])
    searchPlaceholder:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.6)

    searchBox:SetScript("OnEditFocusGained", function() searchPlaceholder:Hide() end)
    searchBox:SetScript("OnEditFocusLost", function()
        if searchBox:GetText() == "" then searchPlaceholder:Show() end
    end)

    menuFrame:SetScript("OnHide", function()
        if S.currentOpenDropdown == menuFrame then
            S.currentOpenDropdown = nil
        end
        searchBox:SetText("")
        searchBox:ClearFocus()
        searchPlaceholder:Show()
    end)


    local scrollFrame = CreateFrame("ScrollFrame", nil, menuFrame, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 2, -(SEARCH_HEIGHT + 4))
    scrollFrame:SetPoint("BOTTOMRIGHT", -20, 2)

    local scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetWidth(234)
    scrollFrame:SetScrollChild(scrollChild)

    StyleScrollBar(scrollFrame)

    local menuButtons = {}
    local ITEM_HEIGHT = 22
    local MAX_VISIBLE = 10




    local rowPool = {}
    local function RebuildMenu(filterText)
        for _, menuBtn in ipairs(menuButtons) do menuBtn:Hide() end
        wipe(menuButtons)

        local options = DF:GetSoundList()
        local sortedOptions = {}

        filterText = filterText and filterText:lower() or ""

        for k, v in pairs(options) do
            if filterText == "" or v:lower():find(filterText, 1, true) then
                table.insert(sortedOptions, {key = k, value = v})
            end
        end
        SortMedia(sortedOptions, function(o) return DF:GetSoundPath(o.key) end)

        local menuHeight = math.min(#sortedOptions, MAX_VISIBLE) * ITEM_HEIGHT + SEARCH_HEIGHT + 8
        menuFrame:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", 0, -2)
        menuFrame:SetHeight(menuHeight)
        scrollChild:SetHeight(#sortedOptions * ITEM_HEIGHT)

        for i, opt in ipairs(sortedOptions) do
            local menuBtn = rowPool[i]
            if not menuBtn then
                menuBtn = CreateFrame("Button", nil, scrollChild)
                menuBtn:SetSize(234, ITEM_HEIGHT)
                menuBtn:SetPoint("TOPLEFT", 0, -(i - 1) * ITEM_HEIGHT)
                menuBtn.Text = menuBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                menuBtn.Text:SetPoint("LEFT", 8, 0)
                menuBtn.Text:SetPoint("RIGHT", -8, 0)
                menuBtn.Text:SetJustifyH("LEFT")
                menuBtn.Highlight = menuBtn:CreateTexture(nil, "HIGHLIGHT")
                menuBtn.Highlight:SetAllPoints()
                rowPool[i] = menuBtn
            end
            menuBtn:Show()
            MarkMediaGroup(menuBtn, sortedOptions, i)
            menuBtn.Text:SetText(opt.value)


            local currentValue = dbTable[dbKey]
            if currentValue == opt.key then
                menuBtn.Text:SetTextColor(GetThemeColor().r, GetThemeColor().g, GetThemeColor().b)
            else
                menuBtn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            end

            local c = GetThemeColor()
            menuBtn.Highlight:SetColorTexture(c.r, c.g, c.b, 0.3)

            menuBtn:SetScript("OnClick", function()
                dbTable[dbKey] = opt.key
                UpdateText()
                menuFrame:Hide()
                DF:UpdateAll()
                if callback then callback() end
                RefreshOwnerStates(parent)
            end)

            table.insert(menuButtons, menuBtn)
        end
    end

    searchBox:SetScript("OnTextChanged", function(self)
        RebuildMenu(self:GetText())
    end)

    searchBox:SetScript("OnEscapePressed", function()
        menuFrame:Hide()
    end)

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
    end)

    btn:SetScript("OnClick", function(self)
        if menuFrame:IsShown() then
            menuFrame:Hide()
            S.currentOpenDropdown = nil
        else
            GUI:CloseAllMenus()
            RebuildMenu()

            if GUI.RaiseMenuOverOpener then GUI:RaiseMenuOverOpener(menuFrame, btn) end
            menuFrame:Show()
            S.currentOpenDropdown = menuFrame
            searchBox:SetFocus()
        end
    end)

    btn:SetScript("OnShow", UpdateText)
    UpdateText()

    return container
end





function GUI:CreateRoleOrderList(parent, dbTable, dbKey, callback, separateMeleeRangedKey)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(220, 130)
    

    local ROLE_INFO = {
        TANK = { name = L["Tank"], color = {0.53, 0.77, 0.84}, coords = {0, 19/64, 22/64, 41/64} },
        HEALER = { name = L["Healer"], color = {0.25, 0.78, 0.25}, coords = {20/64, 39/64, 1/64, 20/64} },
        MELEE = { name = L["Melee DPS"], color = {0.82, 0.65, 0.47}, coords = {20/64, 39/64, 22/64, 41/64} },
        RANGED = { name = L["Ranged DPS"], color = {1.0, 0.49, 0.04}, coords = {20/64, 39/64, 22/64, 41/64} },
        DAMAGER = { name = L["DPS"], color = {0.82, 0.65, 0.47}, coords = {20/64, 39/64, 22/64, 41/64} },
    }
    
    local roleItems = {}




    local ITEM_HEIGHT = SnapLen(parent, 30) or 30
    local ITEM_GAP = SnapLen(parent, 2) or 2
    local draggingItem = nil
    local dragOffsetY = 0
    
    local function IsSeparateMeleeRanged()
        if separateMeleeRangedKey and dbTable then
            return dbTable[separateMeleeRangedKey]
        end
        return true
    end
    
    local function GetDisplayRoles()
        if IsSeparateMeleeRanged() then
            return { "TANK", "HEALER", "MELEE", "RANGED" }
        else
            return { "TANK", "HEALER", "DAMAGER" }
        end
    end
    

    local function GetCurrentOrder()
        local displayRoles = GetDisplayRoles()
        if dbTable and dbKey and dbTable[dbKey] then
            local order = {}
            for _, role in ipairs(dbTable[dbKey]) do
                for _, displayRole in ipairs(displayRoles) do
                    if role == displayRole or 
                       (displayRole == "DAMAGER" and (role == "MELEE" or role == "RANGED" or role == "DAMAGER")) then
                        local found = false
                        for _, existing in ipairs(order) do
                            if existing == displayRole then found = true break end
                        end
                        if not found then
                            table.insert(order, displayRole)
                        end
                        break
                    end
                end
            end
            for _, displayRole in ipairs(displayRoles) do
                local found = false
                for _, existing in ipairs(order) do
                    if existing == displayRole then found = true break end
                end
                if not found then
                    table.insert(order, displayRole)
                end
            end
            return order
        end
        return displayRoles
    end
    
    local function SaveOrder(newOrder)
        if dbTable and dbKey then
            local saveOrder = {}
            for _, role in ipairs(newOrder) do
                if role == "DAMAGER" then
                    table.insert(saveOrder, "MELEE")
                    table.insert(saveOrder, "RANGED")
                else
                    table.insert(saveOrder, role)
                end
            end
            dbTable[dbKey] = saveOrder

            if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() and dbKey then
                local copy = {}
                for i, v in ipairs(saveOrder) do copy[i] = v end
                DF.AutoProfilesUI:SetProfileSetting(dbKey, copy)
            end
            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(saveOrder)
            end
            if callback then callback() end
            RefreshOwnerStates(parent)
        end
    end
    
    local function GetIndexFromY(y)
        local containerTop = container:GetTop()
        if not containerTop then return 1 end
        local relativeY = containerTop - y
        local index = math.floor(relativeY / ITEM_HEIGHT) + 1
        local order = GetCurrentOrder()
        return math.max(1, math.min(index, #order))
    end
    
    local function UpdateItemPositions()
        local order = GetCurrentOrder()
        local numRoles = #order
        
        container:SetHeight(numRoles * ITEM_HEIGHT + (SnapLen(container, 5) or 5))
        
        for _, item in pairs(roleItems) do
            item:Hide()
        end
        
        for i, role in ipairs(order) do
            local item = roleItems[role]
            if item then
                item:Show()
                item.posIndex = i
                item.numText:SetText(i .. ".")
                if item ~= draggingItem then




                    item:ClearAllPoints()
                    item:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -((i - 1) * ITEM_HEIGHT))
                    item:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -((i - 1) * ITEM_HEIGHT))
                end
            end
        end
    end
    

    local function CreateGripTexture(parentFrame)
        local grip = CreateFrame("Frame", nil, parentFrame)
        grip:SetSize(12, 16)
        
        local icon = grip:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(grip)
        icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\reorder.png")
        icon:SetVertexColor(0.5, 0.5, 0.5, 1)
        grip.icon = icon
        
        grip.SetGripColor = function(self, r, g, b)
            self.icon:SetVertexColor(r, g, b, 1)
        end
        
        return grip
    end
    
    local function CreateRoleItem(role)
        local info = ROLE_INFO[role]
        if not info then return nil end
        
        local item = CreateFrame("Frame", nil, container, "BackdropTemplate")
        item:SetHeight(ITEM_HEIGHT - ITEM_GAP)
        item:EnableMouse(true)
        CreateElementBackdrop(item, {
            bgColor     = { 0.12, 0.12, 0.12, 0.9 },
            borderColor = { 0.3, 0.3, 0.3, 1 },
        })
        

        local grip = CreateGripTexture(item)
        grip:SetPoint("LEFT", 6, 0)
        item.grip = grip
        

        local numText = item:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
        numText:SetPoint("LEFT", grip, "RIGHT", 6, 0)
        numText:SetWidth(18)
        numText:SetJustifyH("LEFT")
        item.numText = numText
        

        local icon = item:CreateTexture(nil, "ARTWORK")
        icon:SetSize(16, 16)
        icon:SetPoint("LEFT", numText, "RIGHT", 2, 0)
        icon:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES")
        icon:SetTexCoord(unpack(info.coords))
        item.icon = icon
        

        local text = item:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        text:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        text:SetText(info.name)
        text:SetTextColor(info.color[1], info.color[2], info.color[3])
        item.text = text
        
        item.role = role
        item.posIndex = 1
        

        item:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then
                draggingItem = self
                local cursorY = select(2, GUI:CursorPos(self))
                local itemTop = self:GetTop()
                dragOffsetY = itemTop - cursorY
                
                local tc = GetThemeColor()
                self:SetBackdropColor(tc.r * 0.6, tc.g * 0.6, tc.b * 0.6, 0.9)
                self:SetBackdropBorderColor(tc.r, tc.g, tc.b, 1)
                self:SetFrameLevel(container:GetFrameLevel() + 10)
                self.grip:SetGripColor(1, 1, 1)
            end
        end)
        
        item:SetScript("OnMouseUp", function(self, button)
            if button == "LeftButton" and draggingItem == self then
                local cursorY = select(2, GUI:CursorPos(self))
                local dropIndex = GetIndexFromY(cursorY)
                
                local order = GetCurrentOrder()
                local currentIdx = self.posIndex
                
                if currentIdx ~= dropIndex then
                    local draggedRole = self.role
                    table.remove(order, currentIdx)
                    table.insert(order, dropIndex, draggedRole)
                    SaveOrder(order)
                end
                
                self:SetBackdropColor(0.12, 0.12, 0.12, 0.9)
                self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
                self:SetFrameLevel(container:GetFrameLevel() + 1)
                self.grip:SetGripColor(0.5, 0.5, 0.5)
                
                draggingItem = nil
                UpdateItemPositions()
            end
        end)
        
        item:SetScript("OnUpdate", function(self)
            if draggingItem ~= self then return end
            
            local cursorY = select(2, GUI:CursorPos(self))
            local containerTop = container:GetTop()
            local containerBottom = container:GetBottom()
            
            if not containerTop or not containerBottom then return end
            
            local targetY = cursorY + dragOffsetY
            local offsetFromTop = containerTop - targetY
            
            local maxOffset = (containerTop - containerBottom) - ITEM_HEIGHT + 5
            offsetFromTop = math.max(0, math.min(offsetFromTop, maxOffset))
            
            self:ClearAllPoints()
            self:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -offsetFromTop)
            self:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -offsetFromTop)
            

            local dropIndex = GetIndexFromY(cursorY)
            local order = GetCurrentOrder()
            
            local tempOrder = {}
            for i, r in ipairs(order) do
                if roleItems[r] ~= self then
                    table.insert(tempOrder, r)
                end
            end
            table.insert(tempOrder, dropIndex, self.role)
            
            for i, r in ipairs(tempOrder) do
                local otherItem = roleItems[r]
                if otherItem and otherItem ~= self then
                    otherItem:ClearAllPoints()
                    otherItem:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -((i - 1) * ITEM_HEIGHT))
                    otherItem:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -((i - 1) * ITEM_HEIGHT))
                    otherItem.numText:SetText(i .. ".")
                end
            end
        end)
        

        item:SetScript("OnEnter", function(self)
            if not draggingItem then
                self:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
                self.grip:SetGripColor(0.8, 0.8, 0.8)
            end
        end)
        
        item:SetScript("OnLeave", function(self)
            if draggingItem ~= self then
                self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
                self.grip:SetGripColor(0.5, 0.5, 0.5)
            end
        end)
        
        return item
    end
    
    for _, role in ipairs({"TANK", "HEALER", "MELEE", "RANGED", "DAMAGER"}) do
        roleItems[role] = CreateRoleItem(role)
    end
    

    UpdateItemPositions()
    

    container.Refresh = function()
        UpdateItemPositions()
    end






    container.refreshValue = container.Refresh


    if dbKey and type(dbKey) == "string" and not (dbTable and rawget(dbTable, "_skipOverrideIndicators")) then
        local function onReset()
            if DF.AutoProfilesUI then
                DF.AutoProfilesUI:ResetProfileSetting(dbKey)
                local globalVal = DF.AutoProfilesUI:GetGlobalValue(dbKey)
                if dbTable and type(globalVal) == "table" then
                    local copy = {}
                    for i, v in ipairs(globalVal) do copy[i] = v end
                    dbTable[dbKey] = copy
                end
                UpdateItemPositions()
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(dbTable[dbKey])
                end
                if callback then callback() end
            end
        end
        AddOrderListOverrideIndicators(GUI, container, dbKey, onReset, dbTable)

        container:SetScript("OnShow", function()
            UpdateItemPositions()
            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(dbTable and dbTable[dbKey])
            end
        end)
    end

    return container
end





function GUI:CreateClassOrderList(parent, dbTable, dbKey, callback)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(220, 340)
    

    local CLASS_INFO = {
        DEATHKNIGHT = { name = L["Death Knight"], color = {0.77, 0.12, 0.23} },
        DEMONHUNTER = { name = L["Demon Hunter"], color = {0.64, 0.19, 0.79} },
        DRUID = { name = L["Druid"], color = {1.0, 0.49, 0.04} },
        EVOKER = { name = L["Evoker"], color = {0.20, 0.58, 0.50} },
        HUNTER = { name = L["Hunter"], color = {0.67, 0.83, 0.45} },
        MAGE = { name = L["Mage"], color = {0.25, 0.78, 0.92} },
        MONK = { name = L["Monk"], color = {0.0, 1.0, 0.59} },
        PALADIN = { name = L["Paladin"], color = {0.96, 0.55, 0.73} },
        PRIEST = { name = L["Priest"], color = {1.0, 1.0, 1.0} },
        ROGUE = { name = L["Rogue"], color = {1.0, 0.96, 0.41} },
        SHAMAN = { name = L["Shaman"], color = {0.0, 0.44, 0.87} },
        WARLOCK = { name = L["Warlock"], color = {0.53, 0.53, 0.93} },
        WARRIOR = { name = L["Warrior"], color = {0.78, 0.61, 0.43} },
    }
    
    local ALL_CLASSES = {
        "DEATHKNIGHT", "DEMONHUNTER", "DRUID", "EVOKER", "HUNTER",
        "MAGE", "MONK", "PALADIN", "PRIEST", "ROGUE",
        "SHAMAN", "WARLOCK", "WARRIOR"
    }
    
    local classItems = {}

    local ITEM_HEIGHT = SnapLen(parent, 24) or 24
    local ITEM_GAP = SnapLen(parent, 2) or 2
    local draggingItem = nil
    local dragOffsetY = 0
    

    local function GetCurrentOrder()
        if dbTable and dbKey and dbTable[dbKey] then

            local order = {}
            local seen = {}
            for _, class in ipairs(dbTable[dbKey]) do
                if CLASS_INFO[class] and not seen[class] then
                    table.insert(order, class)
                    seen[class] = true
                end
            end

            for _, class in ipairs(ALL_CLASSES) do
                if not seen[class] then
                    table.insert(order, class)
                end
            end
            return order
        end
        return ALL_CLASSES
    end
    
    local function SaveOrder(newOrder)
        if dbTable and dbKey then
            dbTable[dbKey] = newOrder

            if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() and dbKey then
                local copy = {}
                for i, v in ipairs(newOrder) do copy[i] = v end
                DF.AutoProfilesUI:SetProfileSetting(dbKey, copy)
            end
            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(newOrder)
            end
            if callback then callback() end
            RefreshOwnerStates(parent)
        end
    end
    
    local function GetIndexFromY(y)
        local containerTop = container:GetTop()
        if not containerTop then return 1 end
        local relativeY = containerTop - y
        local index = math.floor(relativeY / ITEM_HEIGHT) + 1
        local order = GetCurrentOrder()
        return math.max(1, math.min(index, #order))
    end
    
    local function UpdateItemPositions()
        local order = GetCurrentOrder()
        local numClasses = #order
        
        container:SetHeight(numClasses * ITEM_HEIGHT + (SnapLen(container, 5) or 5))
        
        for _, item in pairs(classItems) do
            item:Hide()
        end
        
        for i, class in ipairs(order) do
            local item = classItems[class]
            if item then
                item:Show()
                item.posIndex = i
                item.numText:SetText(i .. ".")
                if item ~= draggingItem then




                    item:ClearAllPoints()
                    item:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -((i - 1) * ITEM_HEIGHT))
                    item:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -((i - 1) * ITEM_HEIGHT))
                end
            end
        end
    end
    

    local function CreateGripTexture(parentFrame)
        local grip = CreateFrame("Frame", nil, parentFrame)
        grip:SetSize(10, 12)
        
        local icon = grip:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(grip)
        icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\reorder.png")
        icon:SetVertexColor(0.5, 0.5, 0.5, 1)
        grip.icon = icon
        
        grip.SetGripColor = function(self, r, g, b)
            self.icon:SetVertexColor(r, g, b, 1)
        end
        
        return grip
    end
    
    local function CreateClassItem(class)
        local info = CLASS_INFO[class]
        if not info then return nil end
        
        local item = CreateFrame("Frame", nil, container, "BackdropTemplate")
        item:SetHeight(ITEM_HEIGHT - ITEM_GAP)
        item:EnableMouse(true)
        CreateElementBackdrop(item, {
            bgColor     = { 0.12, 0.12, 0.12, 0.9 },
            borderColor = { 0.3, 0.3, 0.3, 1 },
        })
        

        local grip = CreateGripTexture(item)
        grip:SetPoint("LEFT", 4, 0)
        item.grip = grip
        

        local numText = item:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        numText:SetPoint("LEFT", grip, "RIGHT", 4, 0)
        numText:SetWidth(20)
        numText:SetJustifyH("LEFT")
        item.numText = numText
        

        local colorBar = item:CreateTexture(nil, "ARTWORK")
        colorBar:SetSize(3, ITEM_HEIGHT - 6)
        colorBar:SetPoint("LEFT", numText, "RIGHT", 2, 0)
        colorBar:SetColorTexture(info.color[1], info.color[2], info.color[3], 1)
        item.colorBar = colorBar
        

        local text = item:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        text:SetPoint("LEFT", colorBar, "RIGHT", 6, 0)
        text:SetText(info.name)
        text:SetTextColor(info.color[1], info.color[2], info.color[3])
        item.text = text
        
        item.class = class
        item.posIndex = 1
        

        item:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then
                draggingItem = self
                local cursorY = select(2, GUI:CursorPos(self))
                local itemTop = self:GetTop()
                dragOffsetY = itemTop - cursorY
                
                local tc = GetThemeColor()
                self:SetBackdropColor(tc.r * 0.6, tc.g * 0.6, tc.b * 0.6, 0.9)
                self:SetBackdropBorderColor(tc.r, tc.g, tc.b, 1)
                self:SetFrameLevel(container:GetFrameLevel() + 10)
                self.grip:SetGripColor(1, 1, 1)
            end
        end)
        
        item:SetScript("OnMouseUp", function(self, button)
            if button == "LeftButton" and draggingItem == self then
                local cursorY = select(2, GUI:CursorPos(self))
                local dropIndex = GetIndexFromY(cursorY)
                
                local order = GetCurrentOrder()
                local currentIdx = self.posIndex
                
                if currentIdx ~= dropIndex then
                    local draggedClass = self.class
                    table.remove(order, currentIdx)
                    table.insert(order, dropIndex, draggedClass)
                    SaveOrder(order)
                end
                
                self:SetBackdropColor(0.12, 0.12, 0.12, 0.9)
                self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
                self:SetFrameLevel(container:GetFrameLevel() + 1)
                self.grip:SetGripColor(0.5, 0.5, 0.5)
                
                draggingItem = nil
                UpdateItemPositions()
            end
        end)
        
        item:SetScript("OnUpdate", function(self)
            if draggingItem ~= self then return end
            
            local cursorY = select(2, GUI:CursorPos(self))
            local containerTop = container:GetTop()
            local containerBottom = container:GetBottom()
            
            if not containerTop or not containerBottom then return end
            
            local targetY = cursorY + dragOffsetY
            local offsetFromTop = containerTop - targetY
            
            local maxOffset = (containerTop - containerBottom) - ITEM_HEIGHT + 5
            offsetFromTop = math.max(0, math.min(offsetFromTop, maxOffset))
            
            self:ClearAllPoints()
            self:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -offsetFromTop)
            self:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -offsetFromTop)
            

            local dropIndex = GetIndexFromY(cursorY)
            local order = GetCurrentOrder()
            
            local tempOrder = {}
            for i, c in ipairs(order) do
                if classItems[c] ~= self then
                    table.insert(tempOrder, c)
                end
            end
            table.insert(tempOrder, dropIndex, self.class)
            
            for i, c in ipairs(tempOrder) do
                local otherItem = classItems[c]
                if otherItem and otherItem ~= self then
                    otherItem:ClearAllPoints()
                    otherItem:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -((i - 1) * ITEM_HEIGHT))
                    otherItem:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -((i - 1) * ITEM_HEIGHT))
                    otherItem.numText:SetText(i .. ".")
                end
            end
        end)
        

        item:SetScript("OnEnter", function(self)
            if not draggingItem then
                self:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
                self.grip:SetGripColor(0.8, 0.8, 0.8)
            end
        end)
        
        item:SetScript("OnLeave", function(self)
            if draggingItem ~= self then
                self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
                self.grip:SetGripColor(0.5, 0.5, 0.5)
            end
        end)
        
        return item
    end
    
    for _, class in ipairs(ALL_CLASSES) do
        classItems[class] = CreateClassItem(class)
    end
    

    UpdateItemPositions()
    

    container.Refresh = function()
        UpdateItemPositions()
    end




    container.refreshValue = container.Refresh


    if dbKey and type(dbKey) == "string" and not (dbTable and rawget(dbTable, "_skipOverrideIndicators")) then
        local function onReset()
            if DF.AutoProfilesUI then
                DF.AutoProfilesUI:ResetProfileSetting(dbKey)
                local globalVal = DF.AutoProfilesUI:GetGlobalValue(dbKey)
                if dbTable and type(globalVal) == "table" then
                    local copy = {}
                    for i, v in ipairs(globalVal) do copy[i] = v end
                    dbTable[dbKey] = copy
                end
                UpdateItemPositions()
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(dbTable[dbKey])
                end
                if callback then callback() end
            end
        end
        AddOrderListOverrideIndicators(GUI, container, dbKey, onReset, dbTable)

        container:SetScript("OnShow", function()
            UpdateItemPositions()
            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(dbTable and dbTable[dbKey])
            end
        end)
    end

    return container
end


function GUI:CreateGroupOrderList(parent, dbTable, dbKey, callback, playerGroupFirstKey)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(180, 250)
    

    local GROUP_COLORS = {
        [1] = {0.95, 0.40, 0.40},
        [2] = {0.40, 0.95, 0.40},
        [3] = {0.40, 0.60, 0.95},
        [4] = {0.95, 0.95, 0.40},
        [5] = {0.95, 0.40, 0.95},
        [6] = {0.40, 0.95, 0.95},
        [7] = {0.95, 0.70, 0.40},
        [8] = {0.70, 0.40, 0.95},
    }
    
    local groupItems = {}

    local ITEM_HEIGHT = SnapLen(parent, 28) or 28
    local ITEM_GAP = SnapLen(parent, 2) or 2
    local draggingItem = nil
    local dragOffsetY = 0
    

    local function GetCurrentOrder()
        if dbTable and dbKey and dbTable[dbKey] then

            local order = {}
            local seen = {}
            for _, groupNum in ipairs(dbTable[dbKey]) do
                if groupNum >= 1 and groupNum <= 8 and not seen[groupNum] then
                    table.insert(order, groupNum)
                    seen[groupNum] = true
                end
            end

            for i = 1, 8 do
                if not seen[i] then
                    table.insert(order, i)
                end
            end
            return order
        end
        return {1, 2, 3, 4, 5, 6, 7, 8}
    end
    
    local function SaveOrder(newOrder)
        if dbTable and dbKey then
            dbTable[dbKey] = newOrder

            if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() and dbKey then
                local copy = {}
                for i, v in ipairs(newOrder) do copy[i] = v end
                DF.AutoProfilesUI:SetProfileSetting(dbKey, copy)
            end
            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(newOrder)
            end
            if callback then callback() end
            RefreshOwnerStates(parent)
        end
    end
    
    local function GetIndexFromY(y)
        local containerTop = container:GetTop()
        if not containerTop then return 1 end
        local relativeY = containerTop - y
        local index = math.floor(relativeY / ITEM_HEIGHT) + 1
        return math.max(1, math.min(index, 8))
    end
    
    local function UpdateItemPositions()
        local order = GetCurrentOrder()
        
        for _, item in pairs(groupItems) do
            item:Hide()
        end
        
        for displayPos, groupNum in ipairs(order) do
            local item = groupItems[groupNum]
            if item then
                item:Show()
                item.displayPos = displayPos
                item.numText:SetText(displayPos .. ".")
                if item ~= draggingItem then




                    item:ClearAllPoints()
                    item:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -((displayPos - 1) * ITEM_HEIGHT))
                    item:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -((displayPos - 1) * ITEM_HEIGHT))
                end
            end
        end
    end
    

    local function CreateGripTexture(parentFrame)
        local grip = CreateFrame("Frame", nil, parentFrame)
        grip:SetSize(12, 14)
        
        local icon = grip:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(grip)
        icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\reorder.png")
        icon:SetVertexColor(0.5, 0.5, 0.5, 1)
        grip.icon = icon
        
        grip.SetGripColor = function(self, r, g, b)
            self.icon:SetVertexColor(r, g, b, 1)
        end
        
        return grip
    end
    
    local function CreateGroupItem(groupNum)
        local color = GROUP_COLORS[groupNum]
        
        local item = CreateFrame("Frame", nil, container, "BackdropTemplate")
        item:SetHeight(ITEM_HEIGHT - ITEM_GAP)
        item:EnableMouse(true)
        CreateElementBackdrop(item, {
            bgColor     = { 0.12, 0.12, 0.12, 0.9 },
            borderColor = { 0.3, 0.3, 0.3, 1 },
        })
        

        local grip = CreateGripTexture(item)
        grip:SetPoint("LEFT", 6, 0)
        item.grip = grip
        

        local numText = item:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
        numText:SetPoint("LEFT", grip, "RIGHT", 6, 0)
        numText:SetWidth(18)
        numText:SetJustifyH("LEFT")
        item.numText = numText
        

        local swatch = item:CreateTexture(nil, "ARTWORK")
        swatch:SetSize(14, 14)
        swatch:SetPoint("LEFT", numText, "RIGHT", 4, 0)
        swatch:SetColorTexture(color[1], color[2], color[3], 1)
        item.swatch = swatch
        

        local text = item:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        text:SetPoint("LEFT", swatch, "RIGHT", 6, 0)
        text:SetText(string.format(L["Group %d"], groupNum))
        text:SetTextColor(color[1], color[2], color[3])
        item.text = text
        
        item.groupNum = groupNum
        item.displayPos = groupNum
        

        item:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then
                draggingItem = self
                local cursorY = select(2, GUI:CursorPos(self))
                local itemTop = self:GetTop()
                dragOffsetY = itemTop - cursorY
                
                local tc = GetThemeColor()
                self:SetBackdropColor(tc.r * 0.6, tc.g * 0.6, tc.b * 0.6, 0.9)
                self:SetBackdropBorderColor(tc.r, tc.g, tc.b, 1)
                self:SetFrameLevel(container:GetFrameLevel() + 10)
                self.grip:SetGripColor(1, 1, 1)
            end
        end)
        
        item:SetScript("OnMouseUp", function(self, button)
            if button == "LeftButton" and draggingItem == self then
                local cursorY = select(2, GUI:CursorPos(self))
                local newIndex = GetIndexFromY(cursorY)
                

                local currentOrder = GetCurrentOrder()
                local oldIndex = self.displayPos
                
                if newIndex ~= oldIndex then
                    table.remove(currentOrder, oldIndex)
                    table.insert(currentOrder, newIndex, self.groupNum)
                    SaveOrder(currentOrder)
                end
                
                draggingItem = nil
                self:SetBackdropColor(0.12, 0.12, 0.12, 0.9)
                self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
                self:SetFrameLevel(container:GetFrameLevel() + 1)
                self.grip:SetGripColor(0.5, 0.5, 0.5)
                
                UpdateItemPositions()
            end
        end)
        
        item:SetScript("OnUpdate", function(self)
            if draggingItem ~= self then return end
            
            local cursorY = select(2, GUI:CursorPos(self))
            local containerTop = container:GetTop()
            local containerBottom = container:GetBottom()
            
            if not containerTop or not containerBottom then return end
            
            local targetY = cursorY + dragOffsetY
            local offsetFromTop = containerTop - targetY
            
            local maxOffset = (containerTop - containerBottom) - ITEM_HEIGHT + 5
            offsetFromTop = math.max(0, math.min(offsetFromTop, maxOffset))
            
            self:ClearAllPoints()
            self:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -offsetFromTop)
            self:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -offsetFromTop)
            

            local dropIndex = GetIndexFromY(cursorY)
            local order = GetCurrentOrder()
            

            local tempOrder = {}
            for i, g in ipairs(order) do
                if groupItems[g] ~= self then
                    table.insert(tempOrder, g)
                end
            end
            table.insert(tempOrder, dropIndex, self.groupNum)
            

            for i, g in ipairs(tempOrder) do
                local otherItem = groupItems[g]
                if otherItem and otherItem ~= self then
                    otherItem:ClearAllPoints()
                    otherItem:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -((i - 1) * ITEM_HEIGHT))
                    otherItem:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -((i - 1) * ITEM_HEIGHT))
                    otherItem.numText:SetText(i .. ".")
                end
            end
        end)
        
        item:SetScript("OnEnter", function(self)
            if draggingItem ~= self then
                self:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
                self.grip:SetGripColor(0.8, 0.8, 0.8)
            end
        end)
        
        item:SetScript("OnLeave", function(self)
            if draggingItem ~= self then
                self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
                self.grip:SetGripColor(0.5, 0.5, 0.5)
            end
        end)
        
        return item
    end
    
    for i = 1, 8 do
        groupItems[i] = CreateGroupItem(i)
    end
    

    UpdateItemPositions()
    

    container.Refresh = function()
        UpdateItemPositions()
    end






    container.refreshValue = container.Refresh
    

    if dbKey and type(dbKey) == "string" and not (dbTable and rawget(dbTable, "_skipOverrideIndicators")) then
        local function onReset()
            if DF.AutoProfilesUI then
                DF.AutoProfilesUI:ResetProfileSetting(dbKey)
                local globalVal = DF.AutoProfilesUI:GetGlobalValue(dbKey)
                if dbTable and type(globalVal) == "table" then
                    local copy = {}
                    for i, v in ipairs(globalVal) do copy[i] = v end
                    dbTable[dbKey] = copy
                end
                UpdateItemPositions()
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(dbTable[dbKey])
                end
                if callback then callback() end
            end
        end
        AddOrderListOverrideIndicators(GUI, container, dbKey, onReset, dbTable)

        container:SetScript("OnShow", function()
            UpdateItemPositions()
            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(dbTable and dbTable[dbKey])
            end
        end)
    end

    return container
end








local ROSTER_ROLE_ICONS = {
    TANK = "Interface\\AddOns\\DandersFrames\\Media\\DF_Tank",
    HEALER = "Interface\\AddOns\\DandersFrames\\Media\\DF_Healer",
    DAMAGER = "Interface\\AddOns\\DandersFrames\\Media\\DF_DPS",
}
local ROSTER_ROLE_COLORS = {
    TANK = {0.35, 0.56, 0.82},
    HEALER = {0.29, 0.62, 0.29},
    DAMAGER = {0.70, 0.35, 0.35},
}


local ROSTER_ICON_ARROW = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png"
local ROSTER_ICON_CHECK = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\check.png"
local ROSTER_ICON_CLOSE = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png"









local function RosterSnapshot()
    local roster = {}
    local numMembers = GetNumGroupMembers()
    if numMembers == 0 then
        local name = UnitName("player")
        local _, class = UnitClass("player")
        roster[1] = { name = name, fullName = name .. "-" .. GetRealmName(),
                      class = class or "WARRIOR", role = "DAMAGER", group = 1 }
        return roster
    end
    local isRaid = IsInRaid()
    for i = 1, numMembers do
        local unit = isRaid and ("raid" .. i) or (i == 1 and "player" or "party" .. (i - 1))
        local name, realm = UnitName(unit)
        if name then




            if realm == "" then realm = nil end
            realm = realm or GetRealmName()
            local _, class = UnitClass(unit)
            local role = UnitGroupRolesAssigned(unit)
            if role == "NONE" then role = "DAMAGER" end
            local group = 1
            if isRaid then
                local raidIndex = UnitInRaid(unit)
                if raidIndex then
                    local _, _, subgroup = GetRaidRosterInfo(raidIndex)
                    group = subgroup or 1
                end
            end
            roster[#roster + 1] = { name = name, fullName = name .. "-" .. realm,
                                    class = class or "WARRIOR", role = role, group = group }
        end
    end
    table.sort(roster, function(a, b)
        if a.group ~= b.group then return a.group < b.group end
        local order = { TANK = 1, HEALER = 2, DAMAGER = 3 }
        local ar, br = order[a.role] or 3, order[b.role] or 3
        if ar ~= br then return ar < br end
        return a.name < b.name
    end)
    return roster
end
GUI.RosterSnapshot = RosterSnapshot








function GUI:CreateHighlightRosterWidget(parent, getPlayersFunc, setPlayersFunc, onChangeCallback)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(460, 340)
    

    local ITEM_HEIGHT = SnapLen(parent, 26) or 26
    local ITEM_GAP = SnapLen(parent, 2) or 2
    local COL_WIDTH = 224
    local COL_GAP = 12
    

    local rosterItems = {}
    local highlightItems = {}
    local currentRoster = {}
    local draggingItem = nil
    local dragOffsetY = 0
    

    local ROLE_ICONS, ROLE_COLORS = ROSTER_ROLE_ICONS, ROSTER_ROLE_COLORS
    local ICON_ARROW, ICON_CHECK, ICON_CLOSE =
        ROSTER_ICON_ARROW, ROSTER_ICON_CHECK, ROSTER_ICON_CLOSE


    local leftHeader = container:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    leftHeader:SetPoint("TOPLEFT", 0, 0)
    leftHeader:SetText(L["Group Roster"])
    leftHeader:SetTextColor(0.7, 0.7, 0.7)
    
    local leftCount = container:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    leftCount:SetPoint("LEFT", leftHeader, "RIGHT", 8, 0)
    leftCount:SetTextColor(0.5, 0.5, 0.5)
    
    local leftBg = CreateFrame("Frame", nil, container, "BackdropTemplate")
    leftBg:SetPoint("TOPLEFT", 0, -18)
    leftBg:SetSize(COL_WIDTH, 240)
    GUI:CreateElementBackdrop(leftBg, { bgColor = GUI.Colors.background })
    
    local leftScroll = CreateFrame("ScrollFrame", nil, leftBg, "ScrollFrameTemplate")
    leftScroll:SetPoint("TOPLEFT", 4, -4)
    leftScroll:SetPoint("BOTTOMRIGHT", -24, 4)
    
    local leftContent = CreateFrame("Frame", nil, leftScroll)
    leftContent:SetSize(COL_WIDTH - 28, 1)
    leftScroll:SetScrollChild(leftContent)
    StyleScrollBar(leftScroll)


    local rightHeader = container:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    rightHeader:SetPoint("TOPLEFT", leftBg, "TOPRIGHT", COL_GAP, 18)
    rightHeader:SetText(L["Pinned Units"])
    rightHeader:SetTextColor(0.7, 0.7, 0.7)
    
    local rightCount = container:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    rightCount:SetPoint("LEFT", rightHeader, "RIGHT", 8, 0)
    rightCount:SetTextColor(0.5, 0.5, 0.5)
    
    local rightBg = CreateFrame("Frame", nil, container, "BackdropTemplate")
    rightBg:SetPoint("TOPLEFT", leftBg, "TOPRIGHT", COL_GAP, 0)
    rightBg:SetSize(COL_WIDTH, 240)
    GUI:CreateElementBackdrop(rightBg, { bgColor = GUI.Colors.background })
    
    local rightScroll = CreateFrame("ScrollFrame", nil, rightBg, "ScrollFrameTemplate")
    rightScroll:SetPoint("TOPLEFT", 4, -4)
    rightScroll:SetPoint("BOTTOMRIGHT", -24, 4)
    
    local rightContent = CreateFrame("Frame", nil, rightScroll)
    rightContent:SetSize(COL_WIDTH - 28, 1)
    rightScroll:SetScrollChild(rightContent)
    StyleScrollBar(rightScroll)


    
    local function GetGroupRoster()
        local roster = {}
        local numMembers = GetNumGroupMembers()
        if numMembers == 0 then

            local name = UnitName("player")
            local realm = GetRealmName()
            local _, class = UnitClass("player")
            table.insert(roster, {
                name = name,
                fullName = name .. "-" .. realm,
                class = class or "WARRIOR",
                role = "DAMAGER",
                group = 1,
            })
            return roster
        end
        
        local isRaid = IsInRaid()
        
        for i = 1, numMembers do
            local unit = isRaid and ("raid" .. i) or (i == 1 and "player" or "party" .. (i - 1))
            local name, realm = UnitName(unit)
            
            if name then










                if realm == "" then realm = nil end
                realm = realm or GetRealmName()
                local fullName = name .. "-" .. realm
                local _, class = UnitClass(unit)
                local role = UnitGroupRolesAssigned(unit)
                if role == "NONE" then role = "DAMAGER" end
                local group = 1
                if isRaid then
                    local raidIndex = UnitInRaid(unit)
                    if raidIndex then









                        local _, _, subgroup = GetRaidRosterInfo(raidIndex)
                        group = subgroup or 1
                    end
                end
                
                table.insert(roster, {
                    name = name,
                    fullName = fullName,
                    class = class or "WARRIOR",
                    role = role or "DAMAGER",
                    group = group,
                })
            end
        end
        

        table.sort(roster, function(a, b)
            if a.group ~= b.group then return a.group < b.group end
            local roleOrder = { TANK = 1, HEALER = 2, DAMAGER = 3 }
            local aRole = roleOrder[a.role] or 3
            local bRole = roleOrder[b.role] or 3
            if aRole ~= bRole then return aRole < bRole end
            return a.name < b.name
        end)
        
        return roster
    end
    
    local function IsPlayerHighlighted(fullName)
        local players = getPlayersFunc()
        for _, p in ipairs(players) do
            if p == fullName then return true end
        end
        return false
    end
    
    local function IsPlayerInGroup(fullName)
        for _, p in ipairs(currentRoster) do
            if p.fullName == fullName or p.name == fullName then
                return true, p
            end
        end
        return false, nil
    end
    
    local function AddPlayer(fullName)
        local players = getPlayersFunc()
        if not IsPlayerHighlighted(fullName) then
            table.insert(players, fullName)
            setPlayersFunc(players)
            if onChangeCallback then onChangeCallback() end
        end
    end
    
    local function RemovePlayer(fullName)
        local players = getPlayersFunc()
        for i, p in ipairs(players) do
            if p == fullName then
                table.remove(players, i)
                setPlayersFunc(players)
                if onChangeCallback then onChangeCallback() end
                break
            end
        end
    end
    
    local function CreateGripTexture(parentFrame)
        local grip = CreateFrame("Frame", nil, parentFrame)
        grip:SetSize(12, 14)
        
        local icon = grip:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(grip)
        icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\reorder.png")
        icon:SetVertexColor(0.5, 0.5, 0.5, 1)
        grip.icon = icon
        
        grip.SetGripColor = function(self, r, g, b)
            self.icon:SetVertexColor(r, g, b, 1)
        end
        
        return grip
    end
    

    local function CreateRoleIcon(parentFrame, role)
        local icon = parentFrame:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetTexture(ROLE_ICONS[role] or ROLE_ICONS.DAMAGER)
        return icon
    end
    

    local function CreateRosterItem(playerData, index)
        local item = CreateFrame("Frame", nil, leftContent, "BackdropTemplate")
        item:SetHeight(ITEM_HEIGHT - ITEM_GAP)
        item:SetPoint("TOPLEFT", 0, -((index - 1) * ITEM_HEIGHT))
        item:SetPoint("TOPRIGHT", 0, -((index - 1) * ITEM_HEIGHT))


        CreateElementBackdrop(item, { outline = false, bgColor = { 0, 0, 0, 0 } })
        
        item.playerData = playerData
        

        local roleIcon = CreateRoleIcon(item, playerData.role)
        roleIcon:SetPoint("LEFT", 4, 0)
        item.roleIcon = roleIcon
        

        local nameText = item:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        nameText:SetPoint("LEFT", roleIcon, "RIGHT", 6, 0)
        nameText:SetPoint("RIGHT", -70, 0)
        nameText:SetJustifyH("LEFT")
        nameText:SetText(playerData.name)
        local classColor = DF:GetClassColor(playerData.class)
        if classColor then
            nameText:SetTextColor(classColor.r, classColor.g, classColor.b)
        else
            nameText:SetTextColor(0.8, 0.8, 0.8)
        end
        item.nameText = nameText
        

        local groupText = item:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        groupText:SetPoint("RIGHT", -34, 0)
        groupText:SetText("G" .. playerData.group)
        groupText:SetTextColor(0.4, 0.4, 0.4)
        item.groupText = groupText
        

        local addBtn = CreateFrame("Button", nil, item, "BackdropTemplate")
        addBtn:SetSize(26, 20)
        addBtn:SetPoint("RIGHT", -4, 0)


        CreateElementBackdrop(addBtn)

        local themeColor = GetThemeColor()
        

        addBtn.icon = addBtn:CreateTexture(nil, "OVERLAY")
        addBtn.icon:SetSize(12, 12)
        addBtn.icon:SetPoint("CENTER", 0, 0)
        
        local function UpdateAddButton()
            local isHighlighted = IsPlayerHighlighted(playerData.fullName)
            if isHighlighted then
                addBtn:SetBackdropColor(0.15, 0.15, 0.15, 0.8)
                addBtn:SetBackdropBorderColor(0.3, 0.3, 0.3, 0.5)
                addBtn.icon:SetTexture(ICON_CHECK)
                addBtn.icon:SetVertexColor(0.4, 0.4, 0.4)
                item:SetBackdropColor(0.1, 0.1, 0.1, 0.5)
                nameText:SetAlpha(0.5)
                groupText:SetAlpha(0.5)
                roleIcon:SetAlpha(0.5)
            else
                addBtn:SetBackdropColor(themeColor.r * 0.2, themeColor.g * 0.2, themeColor.b * 0.2, 0.8)
                addBtn:SetBackdropBorderColor(themeColor.r * 0.5, themeColor.g * 0.5, themeColor.b * 0.5, 0.8)
                addBtn.icon:SetTexture(ICON_ARROW)
                addBtn.icon:SetVertexColor(themeColor.r, themeColor.g, themeColor.b)
                item:SetBackdropColor(0, 0, 0, 0)
                nameText:SetAlpha(1)
                groupText:SetAlpha(1)
                roleIcon:SetAlpha(1)
            end
        end
        
        addBtn:SetScript("OnClick", function()
            if not IsPlayerHighlighted(playerData.fullName) then
                AddPlayer(playerData.fullName)
                container:Refresh()
            end
        end)
        
        addBtn:SetScript("OnEnter", function(self)
            if not IsPlayerHighlighted(playerData.fullName) then
                self:SetBackdropColor(themeColor.r * 0.3, themeColor.g * 0.3, themeColor.b * 0.3, 1)
                self:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
            end
        end)
        
        addBtn:SetScript("OnLeave", function(self)
            UpdateAddButton()
        end)
        
        item.addBtn = addBtn
        item.UpdateAddButton = UpdateAddButton
        UpdateAddButton()
        
        return item
    end
    

    local function CreateHighlightItem(fullName, index, totalCount)
        local item = CreateFrame("Frame", nil, rightContent, "BackdropTemplate")
        item:SetHeight(ITEM_HEIGHT - ITEM_GAP)
        item:SetPoint("TOPLEFT", 0, -((index - 1) * ITEM_HEIGHT))
        item:SetPoint("TOPRIGHT", 0, -((index - 1) * ITEM_HEIGHT))
        item:EnableMouse(true)
        CreateElementBackdrop(item, {
            bgColor     = { 0.12, 0.12, 0.12, 0.9 },
            borderColor = { 0.25, 0.25, 0.25, 1 },
        })
        
        item.fullName = fullName
        item.index = index
        

        local inGroup, playerData = IsPlayerInGroup(fullName)
        

        local grip = CreateGripTexture(item)
        grip:SetPoint("LEFT", 4, 0)
        item.grip = grip
        

        local themeColor = GetThemeColor()
        local numText = item:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        numText:SetPoint("LEFT", grip, "RIGHT", 6, 0)
        numText:SetWidth(20)
        numText:SetJustifyH("LEFT")
        numText:SetText(index .. ".")
        numText:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
        item.numText = numText
        

        local role = playerData and playerData.role or "DAMAGER"
        local roleIcon = CreateRoleIcon(item, role)
        roleIcon:SetPoint("LEFT", numText, "RIGHT", 4, 0)
        item.roleIcon = roleIcon
        

        local displayName = fullName:match("([^%-]+)") or fullName
        local nameText = item:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        nameText:SetPoint("LEFT", roleIcon, "RIGHT", 6, 0)
        nameText:SetPoint("RIGHT", -34, 0)
        nameText:SetJustifyH("LEFT")
        
        if playerData then
            nameText:SetText(playerData.name)
            local classColor = DF:GetClassColor(playerData.class)
            if classColor then
                nameText:SetTextColor(classColor.r, classColor.g, classColor.b)
            end
        else

            nameText:SetText(displayName .. " " .. L["(offline)"])
            nameText:SetTextColor(0.5, 0.5, 0.5)
            item:SetBackdropColor(0.1, 0.1, 0.1, 0.7)
            grip:SetGripColor(0.35, 0.35, 0.35)
            roleIcon:SetAlpha(0.5)
        end
        item.nameText = nameText
        

        local removeBtn = CreateFrame("Button", nil, item, "BackdropTemplate")
        removeBtn:SetSize(26, 20)
        removeBtn:SetPoint("RIGHT", -4, 0)
        CreateElementBackdrop(removeBtn, {
            bgColor     = { 0.5, 0.15, 0.15, 0.5 },
            borderColor = { 0.6, 0.25, 0.25, 0.8 },
        })
        

        removeBtn.icon = removeBtn:CreateTexture(nil, "OVERLAY")
        removeBtn.icon:SetSize(12, 12)
        removeBtn.icon:SetPoint("CENTER", 0, 0)
        removeBtn.icon:SetTexture(ICON_CLOSE)
        removeBtn.icon:SetVertexColor(0.8, 0.3, 0.3)
        
        removeBtn:SetScript("OnClick", function()
            RemovePlayer(fullName)
            container:Refresh()
        end)
        
        removeBtn:SetScript("OnEnter", function(self)
            self:SetBackdropColor(0.6, 0.2, 0.2, 0.8)
            self:SetBackdropBorderColor(0.8, 0.3, 0.3, 1)
        end)
        
        removeBtn:SetScript("OnLeave", function(self)
            self:SetBackdropColor(0.5, 0.15, 0.15, 0.5)
            self:SetBackdropBorderColor(0.6, 0.25, 0.25, 0.8)
        end)
        
        item.removeBtn = removeBtn
        

        item:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then
                draggingItem = self
                local cursorY = select(2, GUI:CursorPos(self))
                local itemTop = self:GetTop()
                dragOffsetY = itemTop - cursorY
                
                self:SetBackdropColor(0.25, 0.25, 0.4, 0.95)
                self:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
                self:SetFrameLevel(rightContent:GetFrameLevel() + 10)
                self.grip:SetGripColor(1, 1, 1)
            end
        end)
        
        item:SetScript("OnMouseUp", function(self, button)
            if button == "LeftButton" and draggingItem == self then
                local cursorY = select(2, GUI:CursorPos(self))
                local contentTop = rightContent:GetTop()
                if contentTop then
                    local relativeY = contentTop - cursorY
                    local newIndex = math.floor(relativeY / ITEM_HEIGHT) + 1
                    newIndex = math.max(1, math.min(newIndex, totalCount))
                    
                    local oldIndex = self.index
                    if newIndex ~= oldIndex then

                        local players = getPlayersFunc()
                        local removed = table.remove(players, oldIndex)
                        table.insert(players, newIndex, removed)
                        setPlayersFunc(players)
                        if onChangeCallback then onChangeCallback() end
                    end
                end
                
                draggingItem = nil
                container:Refresh()
            end
        end)
        
        item:SetScript("OnUpdate", function(self)
            if draggingItem ~= self then return end
            
            local cursorY = select(2, GUI:CursorPos(self))
            local contentTop = rightContent:GetTop()
            local contentBottom = rightContent:GetBottom()
            
            if not contentTop or not contentBottom then return end
            
            local targetY = cursorY + dragOffsetY
            local offsetFromTop = contentTop - targetY
            
            local maxOffset = math.max(0, (totalCount - 1) * ITEM_HEIGHT)
            offsetFromTop = math.max(0, math.min(offsetFromTop, maxOffset))
            
            self:ClearAllPoints()
            self:SetPoint("TOPLEFT", rightContent, "TOPLEFT", 0, -offsetFromTop)
            self:SetPoint("TOPRIGHT", rightContent, "TOPRIGHT", 0, -offsetFromTop)
            

            local dropIndex = math.floor(offsetFromTop / ITEM_HEIGHT) + 1
            dropIndex = math.max(1, math.min(dropIndex, totalCount))
            
            for _, otherItem in ipairs(highlightItems) do
                if otherItem ~= self then
                    local visualIndex = otherItem.index
                    if self.index < dropIndex then

                        if otherItem.index > self.index and otherItem.index <= dropIndex then
                            visualIndex = otherItem.index - 1
                        end
                    else

                        if otherItem.index < self.index and otherItem.index >= dropIndex then
                            visualIndex = otherItem.index + 1
                        end
                    end
                    otherItem:ClearAllPoints()
                    otherItem:SetPoint("TOPLEFT", rightContent, "TOPLEFT", 0, -((visualIndex - 1) * ITEM_HEIGHT))
                    otherItem:SetPoint("TOPRIGHT", rightContent, "TOPRIGHT", 0, -((visualIndex - 1) * ITEM_HEIGHT))
                    otherItem.numText:SetText(visualIndex .. ".")
                end
            end
        end)
        

        item:SetScript("OnEnter", function(self)
            if draggingItem ~= self then
                self:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
                self.grip:SetGripColor(0.8, 0.8, 0.8)
            end
        end)
        
        item:SetScript("OnLeave", function(self)
            if draggingItem ~= self then
                self:SetBackdropBorderColor(0.25, 0.25, 0.25, 1)
                if inGroup then
                    self.grip:SetGripColor(0.5, 0.5, 0.5)
                else
                    self.grip:SetGripColor(0.35, 0.35, 0.35)
                end
            end
        end)
        
        return item
    end
    

    local buttonRow = CreateFrame("Frame", nil, container)
    buttonRow:SetSize(460, 28)
    buttonRow:SetPoint("TOPLEFT", leftBg, "BOTTOMLEFT", 0, -8)
    
    local function CreateQuickAddButton(text, role, color, xOffset)
        local btn = CreateFrame("Button", nil, buttonRow, "BackdropTemplate")
        btn:SetPoint("LEFT", xOffset, 0)


        GUI:StyleButton(btn, {
            width = 68, height = 24,
            tinted = true,
            accent = { r = color[1], g = color[2], b = color[3] },
            text = text,
        })
        btn:SetScript("OnClick", function()
            local players = getPlayersFunc()
            for _, player in ipairs(currentRoster) do
                if role == "ALL" or player.role == role then
                    if not IsPlayerHighlighted(player.fullName) then
                        table.insert(players, player.fullName)
                    end
                end
            end
            setPlayersFunc(players)
            if onChangeCallback then onChangeCallback() end
            container:Refresh()
        end)
        return btn
    end
    
    CreateQuickAddButton("+ " .. L["Tanks"], "TANK", ROLE_COLORS.TANK, 0)
    CreateQuickAddButton("+ " .. L["Healers"], "HEALER", ROLE_COLORS.HEALER, 72)
    CreateQuickAddButton("+ " .. L["DPS"], "DAMAGER", ROLE_COLORS.DAMAGER, 144)
    CreateQuickAddButton("+ " .. L["All"], "ALL", {0.6, 0.6, 0.6}, 216)
    

    local clearBtn = CreateFrame("Button", nil, buttonRow, "BackdropTemplate")
    clearBtn:SetPoint("RIGHT", 0, 0)
    GUI:StyleButton(clearBtn, {
        width = 68, height = 24,
        tinted = true,
        accent = { r = 0.85, g = 0.35, b = 0.35 },
        text = L["Clear All"],
    })
    clearBtn:SetScript("OnClick", function()
        setPlayersFunc({})
        if onChangeCallback then onChangeCallback() end
        container:Refresh()
    end)
    

    local removeOfflineBtn = CreateFrame("Button", nil, buttonRow, "BackdropTemplate")
    removeOfflineBtn:SetPoint("RIGHT", clearBtn, "LEFT", -6, 0)
    GUI:StyleButton(removeOfflineBtn, {
        width = 90, height = 24,
        tinted = true,
        accent = { r = 0.85, g = 0.65, b = 0.35 },
        text = L["Remove Offline"],
    })
    removeOfflineBtn:SetScript("OnClick", function()
        local players = getPlayersFunc()
        local newPlayers = {}
        

        for _, fullName in ipairs(players) do
            local inGroup = false
            for _, p in ipairs(currentRoster) do
                if p.fullName == fullName or p.name == fullName then
                    inGroup = true
                    break
                end
            end
            if inGroup then
                table.insert(newPlayers, fullName)
            end
        end
        
        setPlayersFunc(newPlayers)
        if onChangeCallback then onChangeCallback() end
        container:Refresh()
    end)


    local themeColor = GetThemeColor()
    local manualHeader = container:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    manualHeader:SetPoint("TOPLEFT", buttonRow, "BOTTOMLEFT", 0, -12)
    manualHeader:SetText(L["Add Offline Player"])
    manualHeader:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
    
    local manualHelp = container:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    manualHelp:SetPoint("TOPLEFT", manualHeader, "BOTTOMLEFT", 0, -2)
    manualHelp:SetText(L["Pre-configure players before they join the group"])
    manualHelp:SetTextColor(0.45, 0.45, 0.45)
    
    local manualInput = CreateFrame("EditBox", nil, container, "BackdropTemplate")
    manualInput:SetPoint("TOPLEFT", manualHelp, "BOTTOMLEFT", 0, -6)
    manualInput:SetSize(380, 24)
    GUI:StyleEditBox(manualInput, { skipFont = true })
    manualInput:SetFontObject(DFFontHighlight)
    manualInput:SetTextInsets(8, 8, 0, 0)
    manualInput:SetAutoFocus(false)
    manualInput:SetMaxLetters(50)
    
    manualInput:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)
    
    manualInput:SetScript("OnEnterPressed", function(self)
        local text = self:GetText():trim()
        if text ~= "" then

            if not text:find("-") then
                text = text .. "-" .. GetRealmName()
            end
            AddPlayer(text)
            self:SetText("")
            container:Refresh()
        end
        self:ClearFocus()
    end)
    
    local addManualBtn = CreateFrame("Button", nil, container, "BackdropTemplate")
    addManualBtn:SetPoint("LEFT", manualInput, "RIGHT", 6, 0)
    GUI:StyleButton(addManualBtn, {
        width = 54, height = 24,
        tinted = true,
        text = L["Add"],
    })
    addManualBtn:SetScript("OnClick", function()
        local text = manualInput:GetText():trim()
        if text ~= "" then
            if not text:find("-") then
                text = text .. "-" .. GetRealmName()
            end
            AddPlayer(text)
            manualInput:SetText("")
            container:Refresh()
        end
    end)


    function container:Refresh()

        currentRoster = GetGroupRoster()
        local players = getPlayersFunc()
        

        for _, item in ipairs(rosterItems) do
            item:Hide()
            item:SetParent(nil)
        end
        wipe(rosterItems)
        
        for _, item in ipairs(highlightItems) do
            item:Hide()
            item:SetParent(nil)
        end
        wipe(highlightItems)
        

        leftCount:SetText("(" .. #currentRoster .. ")")
        rightCount:SetText("(" .. #players .. ")")
        

        for i, playerData in ipairs(currentRoster) do
            local item = CreateRosterItem(playerData, i)
            table.insert(rosterItems, item)
        end
        leftContent:SetHeight(math.max(1, #currentRoster * ITEM_HEIGHT))
        

        for i, fullName in ipairs(players) do
            local item = CreateHighlightItem(fullName, i, #players)
            table.insert(highlightItems, item)
        end
        rightContent:SetHeight(math.max(1, #players * ITEM_HEIGHT))
        

        if #players == 0 then
            if not container.emptyHint then
                container.emptyHint = rightContent:CreateFontString(nil, "OVERLAY", "DFFontNormal")
                container.emptyHint:SetPoint("CENTER", rightBg, "CENTER", 0, 0)
                container.emptyHint:SetText(L["Add players from the roster\nor use quick add buttons"])
                container.emptyHint:SetTextColor(0.35, 0.35, 0.35)
                container.emptyHint:SetJustifyH("CENTER")
            end
            container.emptyHint:Show()
        elseif container.emptyHint then
            container.emptyHint:Hide()
        end
    end
    

    container:RegisterEvent("GROUP_ROSTER_UPDATE")
    container:RegisterEvent("PLAYER_ENTERING_WORLD")
    container:SetScript("OnEvent", function(self, event)
        self:Refresh()
    end)
    

    container:Refresh()

    return container
end






































function GUI:CreateCompactRosterWidget(parent, opts)
    opts = opts or {}
    local getPlayers = opts.getPlayers or function() return {} end
    local setPlayers = opts.setPlayers or function() end
    local onChange   = opts.onChange

    local W = opts.width or (parent:GetWidth() or 230)
    local ROW_H = SnapLen(parent, 22) or 22
    local ROWS = opts.rows or 6
    local LIST_H = ROW_H * ROWS + 8

    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(W, LIST_H + 30)

    local listBg = CreateFrame("Frame", nil, container, "BackdropTemplate")
    listBg:SetPoint("TOPLEFT", 0, 0)
    listBg:SetPoint("TOPRIGHT", 0, 0)
    listBg:SetHeight(LIST_H)
    GUI:CreateElementBackdrop(listBg, { bgColor = GUI.Colors.background })

    local scroll = CreateFrame("ScrollFrame", nil, listBg, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -22, 4)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(W - 30, 1)
    scroll:SetScrollChild(content)
    StyleScrollBar(scroll)

    local rows = {}

    local function IsChosen(fullName)
        for _, p in ipairs(getPlayers()) do
            if p == fullName then return true end
        end
        return false
    end




    local function Toggle(fullName)
        local out, found = {}, false
        for _, p in ipairs(getPlayers()) do
            if p == fullName then found = true else out[#out + 1] = p end
        end
        if not found then out[#out + 1] = fullName end
        setPlayers(out)
        if onChange then onChange() end
        container:Refresh()
    end


    local function BuildRow(data, index)
        local row = CreateFrame("Frame", nil, content, "BackdropTemplate")
        row:SetHeight(ROW_H - 2)
        row:SetPoint("TOPLEFT", 0, -((index - 1) * ROW_H))
        row:SetPoint("TOPRIGHT", 0, -((index - 1) * ROW_H))
        GUI:CreateElementBackdrop(row, { outline = false, bgColor = { 0, 0, 0, 0 } })

        local x = 4
        if not data.absent then
            local icon = row:CreateTexture(nil, "OVERLAY")
            icon:SetSize(14, 14)
            icon:SetPoint("LEFT", 4, 0)
            icon:SetTexture(ROSTER_ROLE_ICONS[data.role] or ROSTER_ROLE_ICONS.DAMAGER)
            local rc = ROSTER_ROLE_COLORS[data.role]
            if rc then icon:SetVertexColor(rc[1], rc[2], rc[3]) end
            row.icon = icon
            x = 22
        end

        local nameText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        nameText:SetPoint("LEFT", x, 0)
        nameText:SetPoint("RIGHT", -26, 0)
        nameText:SetJustifyH("LEFT")
        nameText:SetMaxLines(1)




        nameText:SetText(data.name or data.fullName)
        local cc = (not data.absent) and DF:GetClassColor(data.class) or nil
        if cc then nameText:SetTextColor(cc.r, cc.g, cc.b)
        else nameText:SetTextColor(0.62, 0.62, 0.62) end

        local chosen = IsChosen(data.fullName)
        local btn = CreateFrame("Button", nil, row, "BackdropTemplate")
        btn:SetSize(20, 18)
        btn:SetPoint("RIGHT", -2, 0)
        GUI:CreateElementBackdrop(btn)
        btn.icon = btn:CreateTexture(nil, "OVERLAY")
        btn.icon:SetSize(11, 11)
        btn.icon:SetPoint("CENTER", 0, 0)

        local tc = GetThemeColor()
        local function Paint()
            chosen = IsChosen(data.fullName)
            if chosen then
                btn:SetBackdropColor(tc.r * 0.25, tc.g * 0.25, tc.b * 0.25, 0.9)
                btn:SetBackdropBorderColor(tc.r * 0.6, tc.g * 0.6, tc.b * 0.6, 0.9)
                btn.icon:SetTexture(ROSTER_ICON_CHECK)
                btn.icon:SetVertexColor(tc.r, tc.g, tc.b)
                row:SetBackdropColor(tc.r * 0.12, tc.g * 0.12, tc.b * 0.12, 0.5)
                nameText:SetAlpha(1)
                if row.icon then row.icon:SetAlpha(1) end
            else
                btn:SetBackdropColor(0.15, 0.15, 0.15, 0.8)
                btn:SetBackdropBorderColor(0.3, 0.3, 0.3, 0.6)
                btn.icon:SetTexture(ROSTER_ICON_ARROW)
                btn.icon:SetVertexColor(0.5, 0.5, 0.5)
                row:SetBackdropColor(0, 0, 0, 0)
                nameText:SetAlpha(data.absent and 0.55 or 0.85)
                if row.icon then row.icon:SetAlpha(0.85) end
            end
        end
        Paint()

        btn:SetScript("OnClick", function() Toggle(data.fullName) end)
        btn:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(tc.r, tc.g, tc.b, 1)

            GUI:ShowTooltip(self, {
                title = data.fullName,
                lines = { chosen and L["Click to stop watching this player."]
                                 or L["Click to watch this player."] },
            })
        end)
        btn:SetScript("OnLeave", function() Paint(); GUI:HideTooltip() end)

        row.Paint = Paint
        return row
    end






    local input = CreateFrame("EditBox", nil, container, "BackdropTemplate")
    input:SetPoint("TOPLEFT", listBg, "BOTTOMLEFT", 0, -6)
    input:SetPoint("RIGHT", container, "RIGHT", -48, 0)
    input:SetHeight(22)
    GUI:StyleEditBox(input, { skipFont = true })
    input:SetFontObject(DFFontHighlight)
    input:SetTextInsets(6, 6, 0, 0)
    input:SetAutoFocus(false)
    input:SetMaxLetters(50)

    local function Commit()
        local text = input:GetText()
        text = text and text:trim() or ""
        if text ~= "" then
            if not text:find("-") then text = text .. "-" .. GetRealmName() end
            if not IsChosen(text) then Toggle(text) else container:Refresh() end
            input:SetText("")
        end
        input:ClearFocus()
    end
    input:SetScript("OnEnterPressed", Commit)
    input:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)

    local addBtn = CreateFrame("Button", nil, container, "BackdropTemplate")
    addBtn:SetPoint("LEFT", input, "RIGHT", 4, 0)
    GUI:StyleButton(addBtn, { width = 42, height = 22, tinted = true, text = L["Add"] })
    addBtn:SetScript("OnClick", Commit)

    function container:Refresh()
        for _, r in ipairs(rows) do r:Hide(); r:SetParent(nil) end
        wipe(rows)

        local roster = RosterSnapshot()
        local inGroup = {}
        for _, e in ipairs(roster) do inGroup[e.fullName] = true end

        local list = {}

        for _, p in ipairs(getPlayers()) do
            if not inGroup[p] then list[#list + 1] = { fullName = p, absent = true } end
        end
        for _, e in ipairs(roster) do list[#list + 1] = e end

        for i, data in ipairs(list) do rows[i] = BuildRow(data, i) end
        content:SetHeight(math.max(#list * ROW_H, 1))
    end

    container:SetScript("OnShow", function(self) self:Refresh() end)
    container:Refresh()
    return container
end


function GUI:CreateGradientBar(parent, width, height, db, prefix)
    prefix = prefix or "healthColor"
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetSize(width or 360, height or 24)
    CreateElementBackdrop(f)
    
    local lbl = f:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmallOutline")
    lbl:SetPoint("LEFT", f, "LEFT", 8, 0)
    lbl:SetText("0%")
    lbl:SetTextColor(1, 1, 1, 1)
    
    local lbl2 = f:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmallOutline")
    lbl2:SetPoint("RIGHT", f, "RIGHT", -8, 0)
    lbl2:SetText("100%")
    lbl2:SetTextColor(1, 1, 1, 1)
    
    f.TexPool = {}
    
    f.UpdatePreview = function()
        if not db then return end
        
        for _, tex in ipairs(f.TexPool) do tex:Hide() end
        










        local _, previewClass = UnitClass("player")
        local stops = DF.BuildColorStops and DF.BuildColorStops(db, prefix, previewClass)
        if not stops or #stops < 2 then return end







        local usable = (f:GetWidth() or 0) - 4
        if usable <= 0 then return end





        for i = 1, #stops - 1 do
            local s1, s2 = stops[i], stops[i + 1]
            local x0 = 2 + s1.pos * usable
            local segWidth = (s2.pos - s1.pos) * usable
            if segWidth < 1 then segWidth = 1 end

            local tex = f.TexPool[i]
            if not tex then
                tex = f:CreateTexture(nil, "ARTWORK")
                table.insert(f.TexPool, tex)
            end

            tex:Show()
            tex:ClearAllPoints()
            tex:SetPoint("LEFT", f, "LEFT", x0, 0)
            tex:SetSize(segWidth, f:GetHeight() - 4)

            local c1 = CreateColor(s1.r, s1.g, s1.b, 1)
            local c2 = CreateColor(s2.r, s2.g, s2.b, 1)
            
            tex:SetColorTexture(1, 1, 1, 1)
            tex:SetGradient("HORIZONTAL", c1, c2)
        end
    end
    












    f:SetScript("OnShow", f.UpdatePreview)
    f:SetScript("OnSizeChanged", f.UpdatePreview)
    f.UpdatePreview()
    return f
end













function DF:ToggleGUI()
    if DF.GUIFrame and DF.GUIFrame:IsShown() then
        DF.GUIFrame:Hide()
    else
        if not DF.GUIFrame then
            DF:CreateGUI()
        end



        local lastModule = GUI.LastModuleOnOpen and GUI:LastModuleOnOpen()
        



        if DF.IsInArena and DF:IsInArena() then
            GUI.SelectedMode = "party"
        elseif IsInRaid() then
            GUI.SelectedMode = "raid"
        else
            GUI.SelectedMode = "party"
        end

        GUI:SetAccent(GUI.CurrentAccent())
        
        if GUI.UpdateThemeColors then
            GUI.UpdateThemeColors()
        end
        
        if GUI.ShowNormalContent then
            GUI:ShowNormalContent()
        end
        

        local AutoProfilesUI = DF.AutoProfilesUI
        if AutoProfilesUI and AutoProfilesUI.RefreshEditingUI then
            AutoProfilesUI:RefreshEditingUI()
        end


        if AutoProfilesUI and AutoProfilesUI.RefreshTabOverrideStars then
            AutoProfilesUI:RefreshTabOverrideStars()
        end
        





        local updated = false
        if DandersFramesDB_v2 and DandersFramesDB_v2.lastSeenVersion ~= DF.VERSION then
            DandersFramesDB_v2.lastSeenVersion = DF.VERSION
            updated = true
        end
        if GUI.ModuleToOpen then lastModule = GUI:ModuleToOpen(lastModule, updated) end

        DF.GUIFrame:Show()


        if GUI.RestoreModuleOnOpen then GUI:RestoreModuleOnOpen(lastModule) end




        if GUI.RefreshCurrentPageCached then
            GUI.RefreshCurrentPageCached()
        else
            GUI:RefreshCurrentPage()
        end



        if updated and lastModule ~= "home" and GUI.ShowChangelog then GUI:ShowChangelog() end
    end
end






















local DURFMT_EXAMPLE_GAP = 16

function GUI:CreateDurationFormatControls(parent, group, options, dbTable, dbKey, callback, opts)
    opts = opts or {}
    local example
    local function CurrentFormat()
        if opts.get then return opts.get() end
        return dbTable and dbTable[dbKey] or "NUMBER"
    end
    local function RefreshExample()
        if not example then return end
        example:SetText(DF:GetDurationFormatExample(CurrentFormat()) or "")
    end

    local dd = GUI:CreateDropdown(parent, L["Duration Format"], options,
        dbTable, dbKey, function(...)


            RefreshExample()
            if callback then callback(...) end
        end, opts.customGet, opts.customSet)












    example = dd:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    example:SetPoint("TOPRIGHT", dd, "TOPRIGHT", 0, 0)
    example:SetPoint("LEFT", dd.label, "RIGHT", DURFMT_EXAMPLE_GAP, 0)
    example:SetJustifyH("RIGHT")


    example:SetWordWrap(false)
    example:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 1)
    RefreshExample()

    group:AddWidget(dd)







    local ddRefreshValue = dd.refreshValue
    dd.refreshValue = function()
        if ddRefreshValue then ddRefreshValue() end
        RefreshExample()
    end

    dd.dfExampleText = example
    dd.dfRefreshExample = RefreshExample
    return dd
end

















GUI.SectionKindByKey = {

    frame_size              = "size",
    frame_border            = "border",
    frame_bordershadow      = "border",
    frame_layoutdirection   = "layout",
    frame_raidmode          = "layout",
    frame_grouplayout       = "layout",
    frame_flatgrid          = "layout",
    frame_groupvisibility   = "visibility",
    frame_grouporder        = "order",
    frame_fade              = "visibility",

    visibility_solo         = "visibility",
    visibility_framedisplay = "visibility",
    tooltips_frame          = "tooltips",
    tooltips_binding        = "tooltips",
    tooltips_buff           = "tooltips",
    tooltips_debuff         = "tooltips",
    tooltips_defensive      = "tooltips",
    tooltips_auradesigner   = "tooltips",
    tooltips_resurrection   = "tooltips",
    general_panelappearance = "appearance",
    pets_layoutmode         = "layout",
    pets_size               = "size",
    pets_appearance         = "appearance",
    pets_border             = "border",
    pets_position           = "position",
    pets_nametext           = "text",
    pets_healthtext         = "text",

    buffs_visibility        = "visibility",
    buffs_filters           = "filters",
    buffs_order             = "order",
    buffs_appearance        = "appearance",
    buffs_layout            = "layout",
    buffs_position          = "position",
    buffs_border            = "border",
    buffs_duration          = "text",
    buffs_stack             = "text",
    buffs_caster            = "text",
    buffs_durationbar       = "timer",
    buffs_pandemic          = "effects",

    debuffs_visibility      = "visibility",
    debuffs_filters         = "filters",
    debuffs_blacklist       = "filters",
    debuffs_order           = "order",
    debuffs_appearance      = "appearance",
    debuffs_layout          = "layout",
    debuffs_position        = "position",
    debuffs_border          = "border",
    debuffs_duration        = "text",
    debuffs_stack           = "text",
    debuffs_dispeltext      = "text",
    debuffs_caster          = "text",
    debuffs_durationbar     = "timer",

    missingbuffs_appearance = "appearance",
    missingbuffs_position   = "position",
    missingbuffs_border     = "border",
    missingbuffs_buffs      = "filters",

    defensiveicon_filters     = "filters",
    defensiveicon_layout      = "layout",
    defensiveicon_appearance  = "appearance",
    defensiveicon_position    = "position",
    defensiveicon_border      = "border",
    defensiveicon_duration    = "text",
    defensiveicon_stack       = "text",
    defensiveicon_durationbar = "timer",

    targetedlist_layout         = "layout",
    targetedlist_barstyle       = "appearance",
    targetedlist_barcolor       = "colours",
    targetedlist_border         = "border",
    targetedlist_timing         = "timer",
    targetedlist_showtext       = "text",
    targetedlist_font           = "text",
    targetedlist_spellnamepos   = "position",
    targetedlist_targetnamepos  = "position",
    targetedlist_durationpos    = "position",
    targetedlist_interruptpos   = "position",

    personaltargeted_size            = "size",
    personaltargeted_content         = "filters",
    personaltargeted_border          = "border",
    personaltargeted_duration        = "text",
    personaltargeted_highlight       = "effects",
    personaltargeted_highlightshadow = "effects",
    personaltargeted_highlightanim   = "effects",
    personaltargeted_interrupt       = "interrupt",

    sorting_unitframes      = "order",
    sorting_rolepriority    = "order",
    sorting_classpriority   = "order",
    sorting_framesort       = "order",
    colors_class            = "colours",
    colors_role             = "colours",
    colors_dispel           = "colours",
    colors_bytime           = "colours",
    health_color            = "colours",
    health_texture          = "appearance",
    health_background       = "appearance",
    health_missing          = "missinghealth",
    absorbs_healabsorb      = "healabsorb",
    resource_classfilter    = "filters",
    resource_size           = "size",
    resource_position       = "position",
    resource_appearance     = "appearance",
    resource_background     = "appearance",
    resource_border         = "border",
    resource_colors         = "colours",
    healpred_floating       = "position",
    healpred_anchor         = "position",

    fonts_global            = "text",
    fonts_shadow            = "text",
    grouplabels_format      = "text",
    grouplabels_font        = "text",
    grouplabels_position    = "position",
    pinned_layout           = "layout",
    pinned_framestyle       = "size",
    pinned_autopopulate     = "autopopulate",

    icons_text              = "text",
    highlights_selection    = "effects",
    highlights_hover        = "effects",
    highlights_aggro        = "effects",
    highlights_threat       = "colours",
    dispel_border           = "border",
    dispel_gradient         = "colours",

    general_language        = "language",
    general_notifications   = "notifications",
    general_blizzard        = "visibility",
    general_minimap         = "minimap",
    general_framemodes      = "framemodes",


    general_rendering       = "rendering",

    frame_permanentmover    = "position",
    pets_healthbar          = "health",
    fading_health           = "health",
    fading_elements         = "alpha",
    fading_range            = "range",
    fading_dead             = "dead",

    integrations_colorpicker = "colorpicker",
    absorbs_shield          = "shield",

    debuffs_important       = "important",

    resource_settings         = "settings",
    healpred_settings         = "settings",
    pinned_settings           = "settings",
    missingbuffs_settings     = "settings",
    defensiveicon_settings    = "settings",
    targetedlist_settings     = "settings",
    personaltargeted_settings = "settings",
    dispel_settings           = "settings",
    pets_settings             = "settings",
    health_reduced            = "settings",
    grouplabels_settings      = "settings",
}











local SECTION_TWO_TRACK_MIN = 2 * 160 + (GUI.SettingsBox and GUI.SettingsBox.innerGap or 10)


GUI.SectionTwoTrackMin = SECTION_TWO_TRACK_MIN







local function StampFullRows(band)
    for _, entry in ipairs(band.groupChildren or {}) do
        local w = entry.widget
        if w and rawget(w, "refreshValue") == nil and rawget(w, "fullRow") == nil then
            w.fullRow = true
        end
    end
end








local function CentreShortSlots(group)
    local rows = {}
    for _, entry in ipairs(group.groupChildren or {}) do
        local w = entry.widget
        if w and w:IsShown() and not rawget(w, "fullRow") then
            local _, _, _, _, y = w:GetPoint(1)
            if y then
                local r = rows[y]
                if not r then r = { h = 0 }; rows[y] = r end
                r[#r + 1] = entry
                if (entry.height or 0) > r.h then r.h = entry.height or 0 end
            end
        end
    end
    for y, r in pairs(rows) do
        if #r > 1 then
            for _, entry in ipairs(r) do
                local dy = math.floor((r.h - (entry.height or 0)) / 2)
                if dy > 0 then
                    local w = entry.widget
                    local p, rel, rp, x = w:GetPoint(1)
                    w:ClearAllPoints()
                    w:SetPoint(p, rel, rp, x, SnapLen(w, y - dy) or (y - dy))
                end
            end
        end
    end
end

















local function WidestPairedRow(group)
    local widest = 0
    for _, entry in ipairs(group.groupChildren or {}) do
        local w = entry.widget
        local natural = w and rawget(w, "NaturalWidth")
        if natural and not rawget(w, "fullRow") then
            local n = natural(w) or 0
            if n > widest then widest = n end
        end
    end
    return widest
end

local function WireTwoTrack(band)
    band.dfTwoTrack = true
    local layout = band.LayoutChildren
    local gap = GUI.SettingsBox and GUI.SettingsBox.innerGap or 10
    band.LayoutChildren = function(self)
        local inner = (self:GetWidth() or 0) - 2 * (self.padding or 0)
        local fits = inner >= SECTION_TWO_TRACK_MIN
            and (inner - gap) / 2 >= WidestPairedRow(self)
        self.innerColumns = fits and 2 or nil
        local h = layout(self)
        if self.innerColumns then CentreShortSlots(self) end
        return h
    end
end



























local function near(a, b) return a and b and math.abs(a - b) < 0.01 end
local function QuietLabel(fs)
    if not fs or rawget(fs, "_dfQuiet") then return end
    fs._dfQuiet = true
    local set = fs.SetTextColor
    fs.SetTextColor = function(self, r, g, b, a)
        if near(r, C_TEXT.r) and near(g, C_TEXT.g) and near(b, C_TEXT.b) then
            return set(self, C_TEXT_CAPTION.r, C_TEXT_CAPTION.g, C_TEXT_CAPTION.b, a or 1)
        end
        return set(self, r, g, b, a or 1)
    end
    fs:SetTextColor(fs:GetTextColor())
end





local function firstString(frame)
    if not frame or not frame.GetRegions then return nil end
    for _, r in ipairs({ frame:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "FontString" then return r end
    end
    return nil
end
local function CaptionOf(w)
    local fs = rawget(w, "label")
    if fs and fs.GetObjectType and fs:GetObjectType() == "FontString" then return fs end
    if rawget(w, "rowKind") == "colorpicker" and w.GetChildren then
        return firstString((w:GetChildren()))
    end
    return firstString(w)
end
local function QuietLabels(band)
    for _, entry in ipairs(band.groupChildren or {}) do
        local w = entry.widget
        if w and rawget(w, "refreshValue") ~= nil and rawget(w, "rowKind") ~= "checkbox" then
            QuietLabel(CaptionOf(w))
        end
    end
end



GUI.WireTwoTrack  = WireTwoTrack
GUI.StampFullRows = StampFullRows
GUI.QuietLabels   = QuietLabels



























function GUI:CreatePopoutPageTools(page)
    if not page then return nil end










    if GUI.CloseAllPopoutRows then GUI:CloseAllPopoutRows("rebuild") end





    if page._popoutHolders then
        local trash = GUI._trashFrame
        for _, holder in ipairs(page._popoutHolders) do
            holder:Hide()
            holder:ClearAllPoints()
            if trash then holder:SetParent(trash) end
        end
    end
    page._popoutHolders = {}

    local POPOUT_W = GUI.PopoutContentWidth or 260






    local mounted = {}




    local function ReflowPane(st, values)
        local g = st.group
        if not g then return end
        g:LayoutChildren()
        g:RefreshChildStates()









        if values and g.RefreshChildValues then g:RefreshChildValues() end
        if st.pane then st.pane:SetHeight(math.max(g:GetHeight() or 1, 1)) end


        local po = st.po
        if po and not po.closed and po.SyncRowPaneHeight then po:SyncRowPaneHeight() end
    end



    local function ReflowMounted(values)
        for _, st in ipairs(mounted) do
            if not (st.po and st.po.closed) then ReflowPane(st, values) end
        end
    end




















    local function PopoutContent(buildInto, innerColumns)
        local function fresh()
            local st = {}
            local holder = CreateFrame("Frame", nil, page.child)
            st.holder = holder
            holder:SetSize(POPOUT_W, 1)
            holder:Hide()
            page._popoutHolders[#page._popoutHolders + 1] = holder




            st.group = GUI:CreateSettingsGroup(holder, POPOUT_W,
                                               { chromeless = true, padding = 0,
                                                 innerColumns = innerColumns })
            st.group:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)



            local reflow = function()
                ReflowPane(st)
                page:RefreshStates()
            end












            holder.RefreshStates = reflow

            buildInto(st.group, holder, reflow)
            return st
        end

        local pending = fresh()


        local eager = pending



        return function(po, pane)
            local st = pending or fresh()
            pending = nil
            st.po, st.pane = po, pane
            mounted[#mounted + 1] = st
            st.group:SetParent(pane)
            st.group:ClearAllPoints()
            st.group:SetPoint("TOPLEFT", pane, "TOPLEFT", 0, 0)
            st.group:SetWidth(POPOUT_W)











            pane.dfReflowPane = function() ReflowPane(st) end
            st.group:Show()
            ReflowPane(st)
        end, eager.group
    end






    local function RowDB()
        local own = GUI.PageBuildDb and GUI.PageBuildDb(page)
        if own then return own end
        return DF.db and DF.db[GUI.SelectedMode]
    end







    local function CardFilteredOut(key)
        return page.sectionFilter ~= nil and page.sectionFilter(key) == false
    end
    local function Never() return true end















    local function BandWidth(col)
        local full = math.max(
            GUI.PageUsableWidth(GUI.PageChildWidth(
                GUI.contentFrame and GUI.contentFrame:GetWidth() or 0)),
            GUI.SettingsBox.group)
        if col and GUI.UsesTwoColumns and GUI.UsesTwoColumns() then
            return GUI.ColumnWidth()
        end
        return full
    end































    local sections = {}
    local function RegisterSection(section)
        if section then sections[#sections + 1] = section end
        return section
    end





    local function eachVisibleSection(fn)
        local n = 0
        for _, s in ipairs(sections) do
            if s and s:IsShown() and s.SetExpanded then
                n = n + 1
                fn(s)
            end
        end
        return n
    end

    local function SectionControls(parent)
        local strip = CreateFrame("Frame", nil, parent)
        strip:SetHeight(22)

        local function ApplyAll(want)
            local moved = false
            eachVisibleSection(function(s)
                if s:SetExpanded(want) then moved = true end
            end)




            if moved and page.RefreshStates then page:RefreshStates() end
        end







        local function mk(text, want, icon)
            local b = CreateFrame("Button", nil, strip, "BackdropTemplate")
            b:SetSize(102, 20)
            GUI:StyleButton(b, {
                ghost = true, text = text, font = "DFFontHighlightSmall",
                icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. icon .. ".png", size = 12 },
            })
            b:SetScript("OnClick", function() ApplyAll(want) end)
            return b
        end
        local expandBtn   = mk(L["Expand All"], true, "expand_content")
        local collapseBtn = mk(L["Collapse All"], false, "collapse_content")






        expandBtn:SetPoint("LEFT", strip, "LEFT", 0, 0)
        collapseBtn:SetPoint("LEFT", expandBtn, "RIGHT", 6, 0)















        local tips = {}
        strip.AdoptTip = function(banner)
            local chip = banner and banner.tipChip
            if not chip then return end
            local prev = tips[#tips]
            chip:SetParent(strip)
            chip:ClearAllPoints()
            chip:SetPoint("LEFT", prev and prev.chip or collapseBtn, "RIGHT", 6, 0)
            banner._chipAway = true
            local own = banner.hideOn
            banner.hideOn = function(d) return banner._folded or (own and own(d)) or false end
            banner.onFoldChanged = function()
                if page.RefreshStates then page:RefreshStates() end
            end
            tips[#tips + 1] = { banner = banner, chip = chip, own = own }
        end

        strip.refreshContent = function(_, d)
            local shut, open = 0, 0
            local n = eachVisibleSection(function(s)
                if s.expanded then open = open + 1 else shut = shut + 1 end
            end)
            expandBtn:SetDisabled(n == 0 or shut == 0)
            collapseBtn:SetDisabled(n == 0 or open == 0)
            d = d or (DF.db and DF.db[GUI.SelectedMode])
            for _, t in ipairs(tips) do
                local b = t.banner
                t.chip:SetShown(b._folded and not b._tipsOff
                    and not (t.own and d and t.own(d)) or false)
            end
        end
        strip.refreshContent()
        return strip
    end












































    local function OpenSection(Add, label, key, col, summaryFn, dimFn, hideFn, builder, toggle, extra)
        local filtered = CardFilteredOut(key)
        if filtered then
            hideFn = Never
            builder = nil
        end
        local pin
        if builder then










            local Search = DF.Search
            local held = Search and Search.SuppressRegistration
            if Search then Search.SuppressRegistration = true end
            local mount = PopoutContent(function(group, holder, reflow)




                builder({ group = group, parent = holder, refreshStates = reflow, popout = true })
            end)
            if Search then Search.SuppressRegistration = held end
            pin = {
                build  = mount,





                title  = string.format("%s / %s", page.tabLabel or "", label),
                window = DF.GUIFrame,
                clipTo = page,
                db     = RowDB,
            }
        end







        local heldSuppress
        if filtered and DF.Search then
            heldSuppress = { held = DF.Search.SuppressRegistration }
            DF.Search.SuppressRegistration = true
        end


        local section = GUI:CreateCollapsibleSection(page.child, label, not (extra and extra.collapsed),
            BandWidth(col), { collapseKey = key, summary = summaryFn, dimOn = dimFn, pin = pin, card = true, toggle = toggle,
                           kind = (extra and extra.kind) or GUI.SectionKindByKey[key] })
        section.hideOn = hideFn


        if filtered then section.dfFilteredOut = true end




        section.layoutColFill = true


        RegisterSection(section)
        Add(section, 36, col)
        local band = GUI:CreateSettingsGroup(page.child, BandWidth(col), { chromeless = true })
        band.layoutColFill = true
        band.hideOn = hideFn
        if filtered then band.dfFilteredOut = true end
        band.dfSectionCol = col
        section:RegisterChild(band)
        if extra and extra.twoTrack then WireTwoTrack(band) end
        if extra and extra.quietLabels then band.dfQuietLabels = true end
        if heldSuppress then

            band.dfHeldSuppress = heldSuppress
        end
        return band
    end






    local function CloseSection(Add, band)
        if band.dfTwoTrack then StampFullRows(band) end
        if band.dfQuietLabels then QuietLabels(band) end
        local held = rawget(band, "dfHeldSuppress")
        if held then
            band.dfHeldSuppress = nil
            if DF.Search then DF.Search.SuppressRegistration = held.held end
        end
        Add(band, nil, band.dfSectionCol)
    end









    local deferredKeys, deferredMounts = {}, {}
    local function DeferCard(key, mount)
        deferredKeys[#deferredKeys + 1] = key
        deferredMounts[key] = mount
    end
    local function MountCardGroups(Add, groups)
        local mounted = {}
        for _, grp in ipairs(groups) do
            local header = GUI:CreateHeader(page.child, grp.label)
            if grp.hideOn then header.hideOn = grp.hideOn end

            if page.sectionFilter then
                local any = false
                for _, key in ipairs(grp.keys) do
                    if not CardFilteredOut(key) then any = true break end
                end
                if not any then header.hideOn = Never end
            end
            Add(header, 40, grp.col)
            for _, key in ipairs(grp.keys) do
                local mount = deferredMounts[key]
                if mount and not mounted[key] then
                    mounted[key] = true
                    mount()
                end
            end
        end
        for _, key in ipairs(deferredKeys) do
            if not mounted[key] then
                mounted[key] = true
                deferredMounts[key]()
            end
        end
    end

    return {
        PopoutContent         = PopoutContent,
        RowDB                 = RowDB,
        RegisterSection       = RegisterSection,
        SectionControls       = SectionControls,
        OpenSection           = OpenSection,
        CloseSection          = CloseSection,
        ReflowMounted         = ReflowMounted,
        BandWidth             = BandWidth,
        DeferCard             = DeferCard,
        MountCardGroups       = MountCardGroups,
    }
end
