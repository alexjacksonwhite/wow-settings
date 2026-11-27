











local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L
local P = GUI._priv

local C_PANEL, C_ELEMENT, C_BORDER, C_HOVER, C_TEXT, C_TEXT_DIM =
      GUI.Colors.panel, GUI.Colors.element, GUI.Colors.border, GUI.Colors.hover, GUI.Colors.text, GUI.Colors.textDim
local C_NOTICE = GUI.Colors.notice
local GetThemeColor = GUI.GetThemeColor
local SnapLen = GUI.SnapLen
local AddOverrideIndicators = P.AddOverrideIndicators
local CreateElementBackdrop = P.CreateElementBackdrop
local CreatePanelBackdrop = P.CreatePanelBackdrop
local ConfirmDeletePreset = P.ConfirmDeletePreset
local PromptPresetName = P.PromptPresetName
local OUTLINE_FLAG_ORDER = P.OUTLINE_FLAG_ORDER
local LayoutPixelBorder = P.LayoutPixelBorder
local pixelBordered = P.pixelBordered



















local function RefreshOwnerStates(parent)
    if parent and rawget(parent, "RefreshStates") then parent:RefreshStates() end
end
P.RefreshOwnerStates = RefreshOwnerStates








function GUI:RelayoutHost(widget, slotHeight)
    if not widget then return end
    local g = widget.settingsGroup








    local trash = GUI._trashFrame
    if trash then
        local p = (g or widget)
        while p do
            if p == trash then return end
            p = p:GetParent()
        end
    end
    if g and g.LayoutChildren then
        for _, entry in ipairs(g.groupChildren or {}) do
            if entry.widget == widget then
                entry.height = slotHeight
                break
            end
        end
        g:LayoutChildren()
    end
    local p = (g or widget):GetParent()
    while p do









        if type(p.dfAD_ReflowWidgets) == "function" then
            p.dfAD_ReflowWidgets()
            return
        end









        if type(p.dfReflowPane) == "function" then
            p.dfReflowPane()
            return
        end
        if type(p.RefreshStates) == "function" and p.children then
            p:RefreshStates()
            return
        end
        p = p:GetParent()
    end
end





function GUI:AddSectionNewBadge(widget, tabName, sectionId)



    local anchor = widget and (widget.text or widget.label)
    if not anchor or not tabName or not sectionId then return end
    local key = tabName .. "." .. sectionId
    if not GUI.NewSections[key] then return end

    local seen = DandersFramesDB_v2 and DandersFramesDB_v2.seenSections
                 and DandersFramesDB_v2.seenSections[key]
    if seen then return end

    local badge = widget:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    badge:SetPoint("LEFT", anchor, "RIGHT", 6, 0)
    badge:SetText(L["New"])
    badge:SetTextColor(1, 0.82, 0)

    GUI.pendingSectionBadges[tabName] = GUI.pendingSectionBadges[tabName] or {}
    GUI.pendingSectionBadges[tabName][key] = badge
    return badge
end



function GUI:IsTabDisabledForCurrentMode(tabName)
    if not tabName then return false end
    if GUI.AlwaysAccessiblePages[tabName] then return false end

    if GUI.IsGlobalPage and GUI.IsGlobalPage(tabName) then return false end

    if GUI.ModulePageOwner and GUI.ModulePageOwner[tabName] then return false end



    if GUI.IsProfilesPage and GUI.IsProfilesPage(tabName) then
        if tabName == "profiles_auto" then
            return DF.db ~= nil and DF.db.raidEnabled == false
        end
        return false
    end
    if GUI.SelectedMode == "party" and DF.db and DF.db.partyEnabled == false then return true end
    if GUI.SelectedMode == "raid"  and DF.db and DF.db.raidEnabled  == false then return true end
    return false
end



function GUI:UpdateTabAvailability()
    if not GUI.Tabs then return end
    for name, btn in pairs(GUI.Tabs) do
        local disabled = GUI:IsTabDisabledForCurrentMode(name)
        btn.disabled = disabled
        if btn.Text then
            if disabled then
                btn.Text:SetTextColor(0.45, 0.45, 0.45)
            else
                btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            end
        end
        if disabled and not btn.isActive then
            btn:SetBackdropColor(0, 0, 0, 0)
        end
    end



    if GUI.UpdateTabLayout then GUI:UpdateTabLayout() end




    if not GUI._redirectingTab and GUI.CurrentPageName and GUI.IsTabInView and GUI.SelectTab then
        local cur = GUI.Tabs[GUI.CurrentPageName]
        if cur and not GUI:IsTabInView(cur) then
            local to = GUI:LastTabInView()
            if to then
                GUI._redirectingTab = true
                GUI.SelectTab(to)
                GUI._redirectingTab = false
            end
        end
    end
end



function GUI:RefreshPixelBorders()
    for frame in pairs(pixelBordered) do
        if frame:IsVisible() then LayoutPixelBorder(frame) end
    end
end




function GUI:CreateHeader(parent, text, opts)

    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(200, 25)
    container:Show()
    container.rowKind = "header"






    container.isSectionHeader = true





    container.preferredHeight = GUI.RowHeight.sectionHeader
    container.fixedRowHeight = true

    local h = container:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    h:SetPoint("BOTTOMLEFT", container, "BOTTOMLEFT", 0, 2)
    h:SetText(text)
    local c = GetThemeColor()
    h:SetTextColor(c.r, c.g, c.b)
    h:SetJustifyH("LEFT")
    h.UpdateTheme = function() local nc = GetThemeColor() h:SetTextColor(nc.r, nc.g, nc.b) end
    if not parent.ThemeListeners then parent.ThemeListeners = {} end
    table.insert(parent.ThemeListeners, h)
    

    container.text = h
    

    container.GetText = function() return h:GetText() end
    

    if DF.Search and not (opts and opts.keepSearchSection) then

        DF.Search:SetCurrentSection(text, container)
    end

    return container
end






































GUI.SectionCard = {
    header      = 40,
    edge        = 12,
    chevron     = 10,
    titleGap    = 8,
    icon        = 16,
    iconGlyph   = 14,
    iconGap     = 8,
    titleLead   = 12,









    iconAccent  = true,
    pad         = 12,
    gap         = 8,
    radius      = 6,
    pin         = 24,
    pinIcon     = 14,
    pinEdge     = 8,
    borderAlpha = 0.6,
    lineAlpha   = 0.4,



    hoverAlpha  = 0.6,




    headerAlpha = 0.35,
    cornersAll  = { tl = true, tr = true, bl = true, br = true },
    cornersTop  = { tl = true, tr = true },
}













do
    local ICONS = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
    GUI.SectionCard.kinds = {
        appearance = ICONS .. "palette.png",
        layout     = ICONS .. "grid_view.png",
        size       = ICONS .. "open_in_full.png",
        position   = ICONS .. "open_with.png",
        visibility = ICONS .. "visibility.png",
        text       = ICONS .. "text_fields.png",
        colours    = ICONS .. "format_color_fill.png",
        filters    = ICONS .. "filter_header.png",
        tooltips   = ICONS .. "chat_info.png",
        effects    = ICONS .. "auto_awesome.png",
        border     = ICONS .. "border_style.png",
        order      = ICONS .. "swap_vert.png",
        timer      = ICONS .. "timer.png",
        settings   = ICONS .. "tune.png",
        language   = ICONS .. "language.png",
        notifications = ICONS .. "notifications.png",
        colorpicker = ICONS .. "colorize.png",
        shield     = ICONS .. "shield.png",
        important  = ICONS .. "priority_high.png",
        minimap    = ICONS .. "map.png",
        framemodes = ICONS .. "dashboard.png",
        rendering  = ICONS .. "display_settings.png",
        autopopulate = ICONS .. "group_add.png",
        health     = ICONS .. "favorite.png",
        missinghealth = ICONS .. "heart_minus.png",
        healabsorb = ICONS .. "shield_with_heart.png",
        alpha      = ICONS .. "transition_fade.png",
        range      = ICONS .. "social_distance.png",
        interrupt  = ICONS .. "flash_off.png",


        dead       = ICONS .. "skull.png",

        profile    = ICONS .. "account_circle.png",
        character  = ICONS .. "person.png",
        clickcast  = ICONS .. "mouse.png",
        import     = ICONS .. "download.png",
        export     = ICONS .. "upload.png",
        copy       = ICONS .. "content_copy.png",
        changed    = ICONS .. "edit_square.png",
    }
end



















function GUI:AttachCardModifiedMark(section, clickArea)
    local DOT = GUI.ModifiedDotTopLeft
    local mark = section:CreateTexture(nil, "OVERLAY")
    mark:SetSize(DOT.size, DOT.size)
    mark:SetTexture(GUI.MEDIA .. "Icons\\dot.png")
    mark:SetVertexColor(C_NOTICE.r, C_NOTICE.g, C_NOTICE.b)
    mark:SetPoint("CENTER", section.title, "TOPLEFT", DOT.x, DOT.y)
    mark:Hide()
    section.modifiedMark = mark

    local changedCount, overrideCount, runtimeCount = 0, 0, 0

    local markHit = CreateFrame("Frame", nil, section)
    markHit:SetSize(DOT.hit, DOT.hit)
    markHit:SetPoint("CENTER", mark, "CENTER", 0, 0)
    markHit:SetFrameLevel(clickArea:GetFrameLevel() + 3)
    markHit:EnableMouse(true)
    markHit:SetMouseClickEnabled(false)
    markHit:SetScript("OnEnter", function(self)

        local lines = {}
        local defaultCount = changedCount - overrideCount - runtimeCount
        if defaultCount > 0 then lines[#lines + 1] = format(L["%d changed from default"], defaultCount) end
        if overrideCount > 0 then lines[#lines + 1] = format(L["%d set by this auto layout"], overrideCount) end
        if runtimeCount > 0 then lines[#lines + 1] = format(L["%d set by the active auto layout"], runtimeCount) end
        GUI:ShowTooltip(self, { title = L["Changed in this section"], lines = lines })
    end)
    markHit:SetScript("OnLeave", function() GUI:HideTooltip() end)
    markHit:Hide()
    section.modifiedMarkHit = markHit

    local walking, queued = false, false
    local scan
    local function each(...)
        for i = 1, select("#", ...) do scan((select(i, ...))) end
    end
    scan = function(frame)
        if rawget(frame, "UpdateModifiedDot") then
            local on, kind = frame:UpdateModifiedDot()
            if on then
                changedCount = changedCount + 1
                if kind == "overridden" then
                    overrideCount = overrideCount + 1
                elseif kind == "runtime" then
                    runtimeCount = runtimeCount + 1
                end
            end
            return
        end
        each(frame:GetChildren())
    end
    section.RefreshModifiedMark = function(self)
        walking = true
        changedCount, overrideCount, runtimeCount = 0, 0, 0
        for _, child in ipairs(self.sectionChildren) do scan(child) end
        local tick = rawget(self, "headerToggle")
        local tickChanged = tick and rawget(tick, "UpdateModifiedDot") and tick:UpdateModifiedDot() or false
        walking = false
        local show = changedCount > 0 and not tickChanged
        if show then
            local c = (overrideCount + runtimeCount > 0) and GUI:Call("accentFor", true) or C_NOTICE
            mark:SetVertexColor(c.r, c.g, c.b)
        end
        mark:SetShown(show)
        markHit:SetShown(show)
    end

    section.QueueModifiedMark = function(self)
        if walking or queued then return end
        queued = true
        C_Timer.After(0, function()
            queued = false
            self:RefreshModifiedMark()
        end)
    end

    section:QueueModifiedMark()
    section:HookScript("OnShow", function(self) self:QueueModifiedMark() end)
end

function GUI:CreateCollapsibleSection(parent, text, defaultExpanded, width, opts)
    local section = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    section:SetSize(width or 500, 28)
    local CARD = opts and opts.card and GUI.SectionCard or nil
    section.isCard = CARD and true or false
    if CARD then section:SetHeight(CARD.header) end


    section.collapseKey = opts and opts.collapseKey or nil
    local stateKey = section.collapseKey or text

    local savedStates = GUI:GetCollapsedGroups()
    if stateKey and savedStates[stateKey] ~= nil then
        section.expanded = not savedStates[stateKey]
    else
        section.expanded = defaultExpanded ~= false
    end
    section.sectionTitleText = text
    section.sectionChildren = {}






    section.GetText = function(self) return self.sectionTitleText end
    section.paddingAfter = 8
    



    local cardRect, cardSurface, cardHover, cardLine
    if not CARD then
        GUI:CreateElementBackdrop(section, {
            bgColor     = { r = C_PANEL.r,  g = C_PANEL.g,  b = C_PANEL.b,  a = 0.8 },
            borderColor = { r = C_BORDER.r, g = C_BORDER.g, b = C_BORDER.b, a = 0.5 },
        })
    else



        cardRect = CreateFrame("Frame", nil, section)
        cardRect:SetPoint("TOPLEFT", section, "TOPLEFT", 0, 0)
        cardRect:SetPoint("BOTTOMRIGHT", section, "BOTTOMRIGHT", 0, 0)



        local style = GUI:GetSurfaceStyle()
        local bw = style and (style.rowBorderWidth or style.borderWidth) or 1
        cardSurface = GUI:CreateRoundedSurface(section, {
            radius      = CARD.radius,
            borderWidth = bw,
            fill        = { C_PANEL.r, C_PANEL.g, C_PANEL.b, 1 },
            border      = { C_BORDER.r, C_BORDER.g, C_BORDER.b, CARD.borderAlpha },
            anchorTo    = cardRect,
        })





        cardHover = GUI:CreateRoundedSurface(section, {
            radius   = CARD.radius,
            border   = false,
            fill     = { C_HOVER.r, C_HOVER.g, C_HOVER.b, CARD.headerAlpha },
            sublevel = GUI.RoundStripSublevel,
        })



        cardLine = section:CreateTexture(nil, "BORDER")
        cardLine:SetPoint("BOTTOMLEFT", section, "BOTTOMLEFT", bw, 0)
        cardLine:SetPoint("BOTTOMRIGHT", section, "BOTTOMRIGHT", -bw, 0)
        cardLine:SetHeight(1)
        cardLine:Hide()
    end

    local cardHovered = false
    local function SetCardHover(on)
        if not cardHover then return end
        cardHovered = on and true or false
        cardHover:SetFillColor(C_HOVER.r, C_HOVER.g, C_HOVER.b,
            cardHovered and CARD.hoverAlpha or CARD.headerAlpha)
    end


    local clickArea = CreateFrame("Button", nil, section)
    clickArea:SetAllPoints()
    clickArea:EnableMouse(true)
    

    section.arrow = section:CreateTexture(nil, "OVERLAY")
    section.arrow:SetPoint("LEFT", CARD and CARD.edge or 8, 0)
    section.arrow:SetSize(CARD and CARD.chevron or 12, CARD and CARD.chevron or 12)
    if section.expanded then
        section.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
    else
        section.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
    end
    section.arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    




    local toggleOpts = opts and type(opts.toggle) == "table" and type(opts.toggle.key) == "string"
        and type(opts.toggle.db) == "table" and opts.toggle or nil
    local TICK_SIZE = 18

    local TICK_X = CARD and (CARD.edge + CARD.chevron + CARD.titleGap) or 26









    if CARD then
        local iconX = TICK_X
        section._dfIconSlotX = iconX
        TICK_X = iconX + CARD.icon + CARD.iconGap
        local tex = opts.kind and CARD.kinds and CARD.kinds[opts.kind]
        if tex then
            section.kind = opts.kind
            section.kindIcon = section:CreateTexture(nil, "OVERLAY")
            section.kindIcon:SetSize(CARD.iconGlyph, CARD.iconGlyph)
            section.kindIcon:SetPoint("LEFT", section, "LEFT", iconX + (CARD.icon - CARD.iconGlyph) / 2, 0)
            section.kindIcon:SetTexture(tex)
        end
    end






    local TITLE_X = TICK_X
    if CARD or toggleOpts then TITLE_X = TICK_X + TICK_SIZE + (CARD and CARD.titleLead or 8) end
    section.title = section:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    section.title:SetPoint("LEFT", TITLE_X, 0)
    section.title:SetText(text)
    local c = GetThemeColor()
    section.title:SetTextColor(c.r, c.g, c.b)
    section.title.UpdateTheme = function()
        if section.previewDimmed then
            section.title:SetTextColor(0.5, 0.5, 0.5)
        else
            local nc = GetThemeColor()
            section.title:SetTextColor(nc.r, nc.g, nc.b)
        end
    end


    section.SetPreviewDimmed = function(self, dimmed)
        self.previewDimmed = dimmed and true or false
        self.title.UpdateTheme()
    end
    if not parent.ThemeListeners then parent.ThemeListeners = {} end
    table.insert(parent.ThemeListeners, section.title)






    if CARD then
        section.title.UpdateTheme = function()
            local icon = section.kindIcon
            if section.previewDimmed then
                section.title:SetTextColor(0.5, 0.5, 0.5)
                section.arrow:SetVertexColor(0.5, 0.5, 0.5)
                if icon then icon:SetVertexColor(0.5, 0.5, 0.5) end
            else
                section.title:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                local nc = GetThemeColor()
                section.arrow:SetVertexColor(nc.r, nc.g, nc.b)


                if icon then
                    local ic = CARD.iconAccent and nc or C_TEXT_DIM
                    icon:SetVertexColor(ic.r, ic.g, ic.b)
                end
            end
            cardSurface:SetFillColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 1)
            cardSurface:SetBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, CARD.borderAlpha)
            SetCardHover(cardHovered)
            cardLine:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, CARD.lineAlpha)
        end
        section.title.UpdateTheme()
    end




    section.tag = section:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    section.tag:SetPoint("LEFT", section.title, "RIGHT", 8, 0)
    section.tag:SetTextColor(1, 0.82, 0, 1)
    section.tag:SetText("")
    section.SetTag = function(self, text)
        if text and text ~= "" then
            self.tag:SetText(text)
            self.tag:Show()
        else
            self.tag:SetText("")
            self.tag:Hide()
        end
        if self._dfApplyHeaderWidths then self._dfApplyHeaderWidths() end
    end




































    local pinOpts = opts and type(opts.pin) == "table" and opts.pin or nil
    local pinRightInset
    if pinOpts and type(pinOpts.build) == "function" then
        local PIN_SIZE, PIN_EDGE = 14, 10


        if CARD then PIN_SIZE, PIN_EDGE = CARD.pin, CARD.pinEdge end






        local row
        local function ensureRow()
            if row then return row end



            if type(GUI.CreatePopoutRow) ~= "function" then return nil end
            row = GUI:CreatePopoutRow(section, {
                label   = section.sectionTitleText,
                title   = pinOpts.title or section.sectionTitleText,
                db      = pinOpts.db,
                window  = pinOpts.window,
                clipTo  = pinOpts.clipTo,
                accent  = pinOpts.accent,
                build   = pinOpts.build,




                tetherTo = section,




                recyclePinned = true,




                onClose = function() section:SetPinLit(false) end,
            })


            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", section, "TOPLEFT", 0, 0)
            row:Hide()
            row:SetOnPanelPinned(function() section:SetPinLit(true) end)
            return row
        end









        local pinBtn = GUI:CreateGlyphButton(section, {


            texture = LibStub("DandersUI-1.0").MEDIA .. "Icons\\pin.png",
            size    = PIN_SIZE,
            iconSize = CARD and CARD.pinIcon or nil,
            tooltip = { title = L["Pin settings in popout"] },
            onClick = function()
                local r = ensureRow()
                if not r then return end
                r:TogglePopout()




                local po = r.popout
                if po and not po.closed and not po.pinned then po:Pin(true) end




                local rec = po and not po.closed and rawget(po, "_rowActive")
                local pane = rec and rec.pane
                if pane and type(rawget(pane, "dfReflowPane")) == "function" then
                    pane.dfReflowPane()
                end
                section:SetPinLit(po and not po.closed and true or false)
            end,
        })
        pinBtn:SetPoint("RIGHT", section, "RIGHT", -PIN_EDGE, 0)
        pinBtn:SetFrameLevel(clickArea:GetFrameLevel() + 2)
        section.pinBtn = pinBtn




        section.SetPinLit = function(self, lit)
            self.pinLit = lit and true or false
            if self.pinLit then
                self.pinBtn:SetGlyph(nil, GetThemeColor())
            else
                self.pinBtn:SetGlyph(nil, C_TEXT_DIM)
            end


            if self.isCard then
                if self.pinLit then
                    local ac = GetThemeColor()
                    GUI:ApplyPixelBorder(self.pinBtn, { ac.r, ac.g, ac.b, 1 })
                else
                    GUI:HidePixelBorder(self.pinBtn)
                end
            end
        end
        section:SetPinLit(false)
        table.insert(parent.ThemeListeners, {
            UpdateTheme = function() section:SetPinLit(section.pinLit) end,
        })




        pinRightInset = PIN_EDGE + PIN_SIZE + 6
    end

















    local summaryFn = opts and opts.summary or nil
    local dimFn     = opts and opts.dimOn or nil

    if summaryFn or dimFn or toggleOpts then
        if summaryFn or toggleOpts then



            section.summary = section:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")










            if section.pinBtn then
                section.summary:SetPoint("RIGHT", section.pinBtn, "LEFT", -6, 0)
            else
                section.summary:SetPoint("LEFT", section.tag, "RIGHT", 8, 0)
                section.summary:SetPoint("RIGHT", section, "RIGHT", -10, 0)
            end
            section.summary:SetJustifyH("RIGHT")
            section.summary:SetWordWrap(false)
            section.summary:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            section.summary:SetText("")
        end








        section.refreshContent = function(self, d)
            if dimFn then self:SetPreviewDimmed(dimFn(d) and true or false) end



            local tick = self.headerToggle
            local tickOff = false
            if tick then
                tick:Refresh()
                local tdb = d or toggleOpts.db
                if toggleOpts.isOn then
                    tickOff = not toggleOpts.isOn(tdb)
                else
                    tickOff = not tdb[toggleOpts.key]
                end
                local enabled = not (toggleOpts.disableOn and toggleOpts.disableOn(tdb))
                if self._dfTickEnabled ~= enabled then
                    self._dfTickEnabled = enabled
                    tick:SetEnabled(enabled)
                end
            end
            local fs = self.summary
            if not fs then return end
            local text = ""



            if not self.expanded and tickOff then
                text = L["Off"]
            elseif not self.expanded and summaryFn then
                text = summaryFn(d) or ""
            end
            if self._dfSummaryText ~= text then
                self._dfSummaryText = text
                fs:SetText(text)
                if self._dfApplyHeaderWidths then self._dfApplyHeaderWidths() end
            end



            if self.previewDimmed and not self.isCard then
                fs:SetTextColor(0.5, 0.5, 0.5)
            else
                fs:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            end
        end
    end

















    section.SetHeaderRightInset = function(self, inset)
        self.headerRightInset = tonumber(inset) or 0
        local function apply()
            local w = self:GetWidth() or 0
            local free = w - TITLE_X - self.headerRightInset
            if free < 40 then return end








            local function shown(fs)
                local t = fs and fs:GetText()
                if not t or t == "" then return 0 end
                return (fs:GetUnboundedStringWidth() or 0) + 8
            end
            local tagW = shown(self.tag)
            local sumW = (self.summary and self.pinBtn) and shown(self.summary) or 0
            local titleNat = math.ceil(self.title:GetUnboundedStringWidth() or 0)
            local avail = free - tagW - sumW
            local titleW = avail
            if avail < titleNat then
                titleW = math.max(math.min(titleNat, math.floor(free * 0.55)), avail)
            end
            titleW = math.max(40, math.min(free, titleW))
            self.title:SetWordWrap(false)


            self.title:SetJustifyH("LEFT")
            self.title:SetWidth(titleW)
            self.tag:SetWordWrap(false)
            self.tag:SetJustifyH("LEFT")
            self.tag:ClearAllPoints()
            self.tag:SetPoint("LEFT", self.title, "RIGHT", 8, 0)
            if self.summary and self.pinBtn then


                self.summary:SetWidth(math.max(20, free - titleW - tagW - 8))
                self.tag:SetPoint("RIGHT", self.summary, "LEFT", -8, 0)
            else
                self.tag:SetPoint("RIGHT", self, "RIGHT", -self.headerRightInset, 0)
            end
        end
        self:HookScript("OnSizeChanged", apply)
        self._dfApplyHeaderWidths = apply




        if not self._dfWidthTextHooked then
            self._dfWidthTextHooked = true
            local function reapply()
                if self._dfApplyHeaderWidths then self._dfApplyHeaderWidths() end
            end
            for _, fs in ipairs({ self.title, self.tag, self.summary }) do
                hooksecurefunc(fs, "SetText", reapply)
            end
        end
        apply()


        if self._previewIconData then self:SetPreviewIcons(self._previewIconData) end
    end




    if pinRightInset then section:SetHeaderRightInset(pinRightInset) end


    if DF.Search then
        DF.Search:SetCurrentSection(text, section)
    end






















    if toggleOpts then
        local tick = GUI:CreateCheckbox(section, toggleOpts.label, toggleOpts.db,
            toggleOpts.key, toggleOpts.onChanged)
        local box = tick.checkButton
        tick:SetSize(TICK_SIZE, TICK_SIZE)
        tick:ClearAllPoints()
        tick:SetPoint("LEFT", section, "LEFT", TICK_X, 0)
        tick:SetFrameLevel(clickArea:GetFrameLevel() + 2)
        if box then box:SetFrameLevel(tick:GetFrameLevel() + 1) end
        if tick.label then tick.label:Hide() end
        if tick.dfTooltipHit then tick.dfTooltipHit:Hide() end
        tick.tooltip = toggleOpts.tooltip
        if box then
            local spec = type(toggleOpts.tooltip) == "table" and toggleOpts.tooltip
                or { title = toggleOpts.label,
                     lines = type(toggleOpts.tooltip) == "string" and { toggleOpts.tooltip } or nil }
            if spec.title == nil then spec.title = toggleOpts.label end
            box:HookScript("OnEnter", function(self) GUI:ShowTooltip(self, spec) end)
            box:HookScript("OnLeave", function() GUI:HideTooltip() end)


            if not parent.ThemeListeners then parent.ThemeListeners = {} end
            table.insert(parent.ThemeListeners, box)
        end
        section.headerToggle = tick


        tick.dfDotTopLeftOf = section.title
        if CARD then tick.dfCardSection = section end
        if rawget(tick, "UpdateModifiedDot") then tick:UpdateModifiedDot() end
    end

    if CARD then GUI:AttachCardModifiedMark(section, clickArea) end

















    section.ShowFold = function(self)
        if self.expanded then
            self.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
        else
            self.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
        end
        if self._ApplyCardFold then self:_ApplyCardFold() end
    end

    section.SetExpanded = function(self, want)
        want = want and true or false


        if self.dfFilterOpened then
            self.dfFilterOpened = nil
            self.dfFilterUser = true
        end
        if self.expanded == want then return false end
        self.expanded = want
        if self.expanded then
            self.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
        else
            self.arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
        end


        local persistKey = self.collapseKey or self.sectionTitleText
        if persistKey then
            local saved = GUI:GetCollapsedGroups()
            saved[persistKey] = (not self.expanded) or nil
        end
        if self._ApplyCardFold then self:_ApplyCardFold() end
        return true
    end


    section.Toggle = function(self)
        self:SetExpanded(not self.expanded)


        if parent.RefreshStates then
            parent:RefreshStates()
        end
    end
    

    section.RegisterChild = function(self, widget)
        table.insert(self.sectionChildren, widget)
        widget.parentSection = self
        

        widget.collapsibleSection = self





        if self._ApplyCardFold and widget.isSettingsGroup and not self.cardBody then
            self.cardBody = widget
            widget.padding = CARD.pad
            widget.margin = CARD.gap
            self:_ApplyCardFold()
        end
    end












    if CARD then
        section.fixedRowHeight = true
        section._ApplyCardFold = function(self)
            local body = self.cardBody






            local open = (body and self.expanded and not rawget(body, "dfFilterHidden")) and true or false
            cardRect:ClearAllPoints()
            cardRect:SetPoint("TOPLEFT", self, "TOPLEFT", 0, 0)
            cardRect:SetPoint("BOTTOMRIGHT", open and body or self, "BOTTOMRIGHT", 0, 0)
            cardLine:SetShown(open)
            cardHover:SetCorners(open and CARD.cornersTop or CARD.cornersAll)
            local slot = open and CARD.header or (CARD.header + CARD.gap)
            self.preferredHeight = slot
            self.layoutHeight = slot


            self.title.UpdateTheme()
        end
        section:_ApplyCardFold()
    end
    












    section.previewIcons = {}
    section.SetPreviewIcons = function(self, icons)
        local pool = self.previewIcons



        self._previewIconData = icons












        if CARD then
            local pick
            for _, e in ipairs(icons or {}) do
                local drawable = e.texture or e.layers
                if drawable and not pick then pick = e end
                if drawable and not e.desaturate then pick = e break end
            end
            local layers = pick and (pick.layers or { pick }) or {}
            local pool = self.previewLayers or {}
            self.previewLayers = pool
            local dim = pick and pick.desaturate and true or false
            for i, layer in ipairs(layers) do
                local tex = pool[i]
                if not tex then

                    tex = self:CreateTexture(nil, "OVERLAY", nil, i)
                    pool[i] = tex
                end
                local size = (pick.size or CARD.icon) - 2 * (pick.inset or 0)
                tex:SetSize(size, size)
                tex:ClearAllPoints()
                tex:SetPoint("CENTER", self, "LEFT", (self._dfIconSlotX or 0) + CARD.icon / 2, 0)
                local co = layer.coords
                DF:SetIconTextureOrAtlas(tex, layer.texture, co and co[1], co and co[2], co and co[3], co and co[4])
                tex:SetDesaturated(dim)

                local c = layer.color
                if c and dim then
                    local grey = 0.3 * (c.r or 1) + 0.59 * (c.g or 1) + 0.11 * (c.b or 1)
                    tex:SetVertexColor(grey, grey, grey, c.a or 1)
                elseif c then
                    tex:SetVertexColor(c.r or 1, c.g or 1, c.b or 1, c.a or 1)
                else
                    tex:SetVertexColor(1, 1, 1, 1)
                end
                tex:Show()
            end
            for i = #layers + 1, #pool do pool[i]:Hide() end
            self.previewSlot = pool[1]
            if self.kindIcon then self.kindIcon:SetShown(not pick) end









            local TIP_ICON = CARD.icon
            local all = {}
            for _, e in ipairs(icons or {}) do
                if e.texture then
                    all[#all + 1] = { texture = e.texture, coords = e.coords, color = e.color,
                                      desaturate = e.desaturate, inset = e.inset }
                end
            end
            self._previewAll = all
            local hit = self.previewHit
            if #all > 1 and not hit then
                hit = CreateFrame("Frame", nil, self)
                hit:SetSize(CARD.icon + 4, CARD.icon + 4)
                hit:SetPoint("CENTER", self, "LEFT", (self._dfIconSlotX or 0) + CARD.icon / 2, 0)
                hit:SetFrameLevel(clickArea:GetFrameLevel() + 3)
                hit:EnableMouse(true)
                hit:SetMouseClickEnabled(false)
                hit:SetScript("OnEnter", function(h)
                    SetCardHover(true)
                    GUI:ShowTooltip(h, { title = self.sectionTitleText, icons = self._previewAll, iconSize = TIP_ICON })
                end)
                hit:SetScript("OnLeave", function()
                    GUI:HideTooltip()
                    if not clickArea:IsMouseOver() then SetCardHover(false) end
                end)
                self.previewHit = hit
            end
            if hit then hit:SetShown(#all > 1) end
            return
        end
        local n = icons and #icons or 0
        local SIZE, GAP, RIGHT_INSET = 18, 4, -10





        local x = RIGHT_INSET - (self.headerRightInset or 0)
        for i = n, 1, -1 do
            local data = icons[i]
            local slot = pool[i]
            if not slot then
                slot = CreateFrame("Frame", nil, self)
                slot:SetHeight(SIZE)
                slot.tex = slot:CreateTexture(nil, "OVERLAY")
                slot.tex:SetAllPoints()
                slot.fs = slot:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                slot.fs:SetAllPoints()
                slot.fs:SetJustifyH("CENTER")
                pool[i] = slot
            end
            local dim = data.desaturate and true or false
            local w = SIZE
            if data.text and data.text ~= "" then
                slot.tex:Hide()
                slot.fs:SetText(data.text)
                if dim then
                    slot.fs:SetTextColor(0.5, 0.5, 0.5, 1)
                elseif data.color then
                    slot.fs:SetTextColor(data.color.r or 1, data.color.g or 1, data.color.b or 1, data.color.a or 1)
                else
                    slot.fs:SetTextColor(1, 0.82, 0, 1)
                end
                slot.fs:Show()
                w = math.max(SIZE, (slot.fs:GetStringWidth() or 0) + 4)
            else
                slot.fs:Hide()


                local co = data.coords
                DF:SetIconTextureOrAtlas(slot.tex, data.texture, co and co[1], co and co[2], co and co[3], co and co[4])
                slot.tex:SetDesaturated(dim)




                if not dim and data.color then
                    slot.tex:SetVertexColor(data.color.r or 1, data.color.g or 1, data.color.b or 1, data.color.a or 1)
                else
                    slot.tex:SetVertexColor(1, 1, 1, 1)
                end



                local pad = data.inset or 0
                slot.tex:ClearAllPoints()
                slot.tex:SetPoint("TOPLEFT", slot, "TOPLEFT", pad, -pad)
                slot.tex:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -pad, pad)
                slot.tex:Show()
            end
            slot:SetWidth(w)
            slot:ClearAllPoints()
            slot:SetPoint("RIGHT", self, "RIGHT", x, 0)
            slot:Show()
            x = x - w - GAP
        end
        for i = n + 1, #pool do pool[i]:Hide() end
    end



    clickArea:SetScript("OnEnter", function(self)
        if section.title:IsTruncated() then
            GUI:ShowTooltip(self, { title = section.title:GetText() })
        end
        if cardHover then SetCardHover(true) return end
        section:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 0.8)
    end)
    clickArea:SetScript("OnLeave", function()
        GUI:HideTooltip()
        if cardHover then SetCardHover(false) return end
        section:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.8)
    end)
    clickArea:SetScript("OnClick", function()
        section:Toggle()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)
    
    return section
end



function GUI:GetCollapsedGroups()
    if not DandersFramesDB_v2 then return {} end
    if not DandersFramesDB_v2.collapsedGroups then
        DandersFramesDB_v2.collapsedGroups = {}
    end
    return DandersFramesDB_v2.collapsedGroups
end




































function GUI:CreateCardChrome(card, header, opts)
    local CARD = GUI.SectionCard
    opts = opts or {}
    local chrome = { expanded = opts.expanded and true or false, summaryText = "" }
    header:SetHeight(CARD.header)

    local style = GUI:GetSurfaceStyle()
    local bw = style and (style.rowBorderWidth or style.borderWidth) or 1

    local rect = CreateFrame("Frame", nil, card)
    chrome.rect = rect
    chrome.surface = GUI:CreateRoundedSurface(card, {
        radius      = CARD.radius,
        borderWidth = bw,
        fill        = { C_PANEL.r, C_PANEL.g, C_PANEL.b, 1 },
        border      = { C_BORDER.r, C_BORDER.g, C_BORDER.b, CARD.borderAlpha },
        anchorTo    = rect,
    })



    chrome.hover = GUI:CreateRoundedSurface(card, {
        radius   = CARD.radius,
        border   = false,
        fill     = { C_HOVER.r, C_HOVER.g, C_HOVER.b, CARD.headerAlpha },
        sublevel = GUI.RoundStripSublevel,
        anchorTo = header,
    })
    chrome.line = card:CreateTexture(nil, "BORDER")
    chrome.line:SetPoint("TOPLEFT", header, "BOTTOMLEFT", bw, 0)
    chrome.line:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -bw, 0)
    chrome.line:SetHeight(1)
    chrome.line:Hide()

    chrome.chevron = header:CreateTexture(nil, "OVERLAY")
    chrome.chevron:SetPoint("LEFT", header, "LEFT", CARD.edge, 0)
    chrome.chevron:SetSize(CARD.chevron, CARD.chevron)

    chrome.title = header:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    chrome.title:SetJustifyH("LEFT")
    chrome.title:SetWordWrap(false)
    chrome.summary = header:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    chrome.summary:SetJustifyH("RIGHT")
    chrome.summary:SetWordWrap(false)

    function chrome:Paint()
        if self.dimmed then
            self.title:SetTextColor(0.5, 0.5, 0.5)
            self.chevron:SetVertexColor(0.5, 0.5, 0.5)
        else
            local tc = self.titleColor or C_TEXT
            self.title:SetTextColor(tc.r, tc.g, tc.b)
            local nc = GetThemeColor()
            self.chevron:SetVertexColor(nc.r, nc.g, nc.b)
        end


        self.summary:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        self.surface:SetFillColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 1)
        self.surface:SetBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, CARD.borderAlpha)
        self.hover:SetFillColor(C_HOVER.r, C_HOVER.g, C_HOVER.b,
            self.hovered and CARD.hoverAlpha or CARD.headerAlpha)
        self.line:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, CARD.lineAlpha)
    end

    function chrome:SetDimmed(on)
        self.dimmed = on and true or false
        self:Paint()
    end



    function chrome:FitSummary()
        local fs = self.summary
        local text = (not self.expanded) and self.summaryText or ""
        fs:SetText(text)
        if text == "" then
            fs:SetWidth(1)
            return
        end
        local sw = (fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth() or 0
        local hw = header:GetWidth() or 0
        local cap = (hw > 0) and math.floor(hw * 0.45) or 160
        fs:SetWidth(math.max(1, math.min(math.ceil(sw) + 1, cap)))
    end

    function chrome:SetSummary(text)
        self.summaryText = text or ""
        self:FitSummary()
    end

    function chrome:LayoutText(after, gap, rightInset)
        self.summary:ClearAllPoints()
        self.summary:SetPoint("RIGHT", header, "RIGHT", -(rightInset or CARD.edge), 0)
        self.title:ClearAllPoints()
        self.title:SetPoint("LEFT", after or self.chevron, "RIGHT", gap or CARD.titleGap, 0)
        self.title:SetPoint("RIGHT", self.summary, "LEFT", -8, 0)
        self:FitSummary()
    end

    function chrome:SetExpanded(open, body)
        self.expanded = open and true or false
        self.chevron:SetTexture(self.expanded
            and "Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png"
            or  "Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
        local withBody = (self.expanded and body) and true or false
        rect:ClearAllPoints()
        rect:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
        rect:SetPoint("RIGHT", card, "RIGHT", 0, 0)
        rect:SetPoint("BOTTOM", withBody and body or header, "BOTTOM", 0, 0)
        self.line:SetShown(withBody)
        self.hover:SetCorners(withBody and CARD.cornersTop or CARD.cornersAll)
        self:FitSummary()

        self:Paint()
    end

    header:HookScript("OnEnter", function() chrome.hovered = true; chrome:Paint() end)
    header:HookScript("OnLeave", function() chrome.hovered = false; chrome:Paint() end)
    header:HookScript("OnSizeChanged", function() chrome:FitSummary() end)

    chrome:LayoutText()
    chrome:SetExpanded(chrome.expanded)
    return chrome
end


function GUI:CreateButton(parent, text, width, height, func, iconName)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    local opts = { width = width or 120, height = height or 22, text = text }

    if iconName then
        opts.icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. iconName .. ".png", size = 14 }
    end
    GUI:StyleButton(btn, opts)
    btn:SetScript("OnClick", function(self)
        if func then func(self) end
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)
    return btn
end











function GUI:CreateButtonRow(parent, buttons, opts)
    opts = opts or {}
    local gap, h = opts.gap or 6, opts.height or 24
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(opts.width or 540, opts.rowHeight or (h + 4))
    row.buttons = {}
    local prev
    for i, spec in ipairs(buttons) do
        local btn = GUI:CreateButton(row, spec.label, spec.width or 80, h, spec.onClick, spec.icon)
        if prev then
            btn:SetPoint("LEFT", prev, "RIGHT", gap, 0)
        else
            btn:SetPoint("LEFT", 0, 0)
        end
        if spec.tooltip then
            btn:HookScript("OnEnter", function(self) GUI:ShowTooltip(self, spec.tooltip) end)
            btn:HookScript("OnLeave", function() GUI:HideTooltip() end)
        end
        row.buttons[spec.key or i] = btn
        prev = btn
    end
    return row
end


















function GUI:CreateDesignerPresetBar(parent, opts)
    opts = opts or {}
    local kind = opts.kind or "aura"
    local getMode = opts.getMode or function() return "party" end
    local onChange = opts.onChange or function() end
    local getRef, setRef = opts.getRef, opts.setRef
    if not (getRef and setRef) then getRef, setRef = nil, nil end

    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(24)

    local label = bar:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    label:SetPoint("LEFT", 0, 0)
    label:SetText(L["Template:"])
    label:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    local function CurrentName()
        if getRef then return getRef() or DF.DEFAULT_PRESET end
        return DF:GetModeDesignerPresetName(kind, getMode())
    end


    local function SetCurrent(name)
        if setRef then return setRef(name) end
        DF:SetModeDesignerPreset(kind, getMode(), name)
    end







    local function IsEditingLayout()
        if getRef then return false end
        return getMode() == "raid"
            and DF.AutoProfilesUI and DF.AutoProfilesUI.IsEditing and DF.AutoProfilesUI:IsEditing()
    end



    local function CurrentLabel()
        if IsEditingLayout() and DF.IsLayoutDesignerInheriting and DF:IsLayoutDesignerInheriting(kind) then
            return L["Inherit (Global)"]
        end
        if opts.getLabel then
            local text = opts.getLabel()
            if text then return text end
        end
        return CurrentName()
    end








    local ddBtn = CreateFrame("Button", nil, bar, "BackdropTemplate")
    ddBtn:SetHeight(22)
    ddBtn:SetPoint("LEFT", label, "RIGHT", 6, 0)
    CreateElementBackdrop(ddBtn)
    ddBtn.text = ddBtn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    ddBtn.text:SetPoint("LEFT", 6, 0)
    ddBtn.text:SetPoint("RIGHT", -16, 0)
    ddBtn.text:SetJustifyH("LEFT")
    ddBtn.text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    local arrow = ddBtn:CreateTexture(nil, "OVERLAY")
    arrow:SetPoint("RIGHT", -4, 0)
    arrow:SetSize(10, 10)
    arrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
    arrow:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    local menu = CreateFrame("Frame", nil, ddBtn, "BackdropTemplate")
    menu:SetFrameStrata("FULLSCREEN_DIALOG")
    GUI:RegisterMenu(menu)
    menu:SetPoint("TOPLEFT", ddBtn, "BOTTOMLEFT", 0, -1)


    menu:SetPoint("TOPRIGHT", ddBtn, "BOTTOMRIGHT", 0, -1)
    CreatePanelBackdrop(menu)
    menu:Hide()




    local menuRows = {}
    local function BuildMenu()
        for _, row in ipairs(menuRows) do row:Hide() end
        local used = 0
        local y = -4
        local function AddItem(label, onClick)
            used = used + 1
            local item = menuRows[used]
            if not item then
                item = CreateFrame("Button", nil, menu)
                item:SetHeight(20)
                item.text = item:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                item.text:SetPoint("LEFT", 4, 0)
                item:SetScript("OnEnter", function(s) s.text:SetTextColor(1, 1, 1) end)
                item:SetScript("OnLeave", function(s) s.text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b) end)
                item:SetScript("OnClick", function(s)
                    s.onClick()
                    menu:Hide()
                    bar:Refresh()
                    onChange()
                end)
                menuRows[used] = item
            end
            item:ClearAllPoints()
            item:SetPoint("TOPLEFT", 4, y)
            item:SetPoint("TOPRIGHT", -4, y)
            item.text:SetText(label)
            item.text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            item.onClick = onClick
            item:Show()
            y = y - 20
        end


        if IsEditingLayout() then
            AddItem(L["Inherit (Global)"], function()
                if DF.InheritLayoutDesignerPreset then DF:InheritLayoutDesignerPreset(kind) end
            end)
        end
        for _, item in ipairs(opts.leadItems or {}) do AddItem(item.label, item.onClick) end
        for _, name in ipairs(DF:ListDesignerPresets(kind)) do
            AddItem(name, function() SetCurrent(name) end)
        end
        for _, item in ipairs(opts.tailItems or {}) do AddItem(item.label, item.onClick) end
        menu:SetHeight(-y + 4)
    end
    ddBtn:SetScript("OnClick", function()
        if menu:IsShown() then
            menu:Hide()
        else
            BuildMenu()




            if GUI.RaiseMenuOverOpener then GUI:RaiseMenuOverOpener(menu, ddBtn) end
            menu:Show()
        end
    end)







    local shareIcon = ddBtn:CreateTexture(nil, "OVERLAY")
    shareIcon:SetSize(12, 12)
    shareIcon:SetPoint("RIGHT", arrow, "LEFT", -3, 0)
    shareIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\sync.png")
    shareIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    shareIcon:Hide()




    local function SharedWith()
        if IsEditingLayout() and DF.IsLayoutDesignerInheriting and DF:IsLayoutDesignerInheriting(kind) then
            return {}
        end
        if opts.listUsers then return opts.listUsers(CurrentName()) or {} end
        return (DF.ListDesignerPresetUsers and DF:ListDesignerPresetUsers(kind, CurrentName(), getMode())) or {}
    end







    ddBtn:SetScript("OnEnter", function(self)
        local lines = {
            L["Templates can be used by Party, Raid, Auto Layouts and Pinned Frames."],
        }
        local shared = SharedWith()
        if #shared > 0 then
            lines[#lines + 1] = " "
            lines[#lines + 1] = { text = format(L["Also used by: %s"], table.concat(shared, ", ")), accent = true }




            lines[#lines + 1] = L["Edits apply there too."]
        end
        GUI:ShowTooltip(self, { title = L["Templates"], lines = lines })
    end)
    ddBtn:SetScript("OnLeave", function() GUI:HideTooltip() end)





    local function EditingLayoutName()
        if not IsEditingLayout() then return nil end
        local apu = DF.AutoProfilesUI
        if apu and apu.editingProfile then
            return apu.editingProfile.name
        end
        return nil
    end





    local function CreateAction(labelText, iconName, width, onClick)
        if opts.iconButtons then
            local b = CreateFrame("Button", nil, bar, "BackdropTemplate")
            GUI:StyleButton(b, {
                width = 22, height = 22,
                icon = {
                    texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. iconName .. ".png",
                    size = 14, color = C_TEXT,
                },
            })
            b:SetScript("OnClick", function(self)
                onClick(self)
                PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            end)
            b:HookScript("OnEnter", function(self)
                GUI:ShowTooltip(self, { title = labelText})
            end)
            b:HookScript("OnLeave", function() GUI:HideTooltip() end)
            return b
        end
        return GUI:CreateButton(bar, labelText, width, 22, onClick)
    end

    local newBtn = CreateAction(L["New"], "add", 48, function()
        PromptPresetName(L["Name the new template:"], EditingLayoutName() or "", L["Create"], function(text)
            local n = DF:CreateDesignerPreset(kind, text)
            if n then
                SetCurrent(n)
                bar:Refresh(); onChange()
            end
        end)
    end)

    local dupBtn = CreateAction(L["Duplicate"], "content_copy", 72, function()
        local cur = CurrentName()


        PromptPresetName(L["Name the duplicated template:"], cur .. " copy", L["Duplicate"], function(text)
            local n = DF:DuplicateDesignerPreset(kind, cur, text)
            if n then
                SetCurrent(n)
                bar:Refresh(); onChange()
            end
        end)
    end)

    local renameBtn = CreateAction(L["Rename"], "edit", 62, function()
        local cur = CurrentName()
        if cur == DF.DEFAULT_PRESET then return end
        PromptPresetName(L["Rename template:"], cur, L["Rename"], function(text)
            DF:RenameDesignerPreset(kind, cur, text)
            bar:Refresh(); onChange()
        end)
    end)

    local delBtn = CreateAction(L["Delete"], "delete", 56, function()
        local cur = CurrentName()
        if cur == DF.DEFAULT_PRESET then return end
        ConfirmDeletePreset(kind, cur, function() bar:Refresh(); onChange() end)
    end)















    local overflowBtn, overflowMenu
    if opts.overflowActions then
        overflowBtn = GUI:CreateGlyphButton(bar, {
            size = 22, iconSize = 14,




            texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\menu.png",
            tooltip = { title = L["Templates"],
                        lines = { L["Create, duplicate, rename or delete a template."] } },
        })
        CreateElementBackdrop(overflowBtn)

        overflowMenu = CreateFrame("Frame", nil, overflowBtn, "BackdropTemplate")
        overflowMenu:SetFrameStrata("FULLSCREEN_DIALOG")
        GUI:RegisterMenu(overflowMenu)


        overflowMenu:SetPoint("TOPRIGHT", overflowBtn, "BOTTOMRIGHT", 0, -1)
        overflowMenu:SetWidth(130)
        CreatePanelBackdrop(overflowMenu)
        overflowMenu:Hide()

        local overflowRows = {}
        local ACTIONS = {
            { label = L["New"],       btn = function() return newBtn    end },
            { label = L["Duplicate"], btn = function() return dupBtn    end },
            { label = L["Rename"],    btn = function() return renameBtn end },
            { label = L["Delete"],    btn = function() return delBtn    end },
        }
        local function BuildOverflow()
            local y = -4
            for i, def in ipairs(ACTIONS) do
                local item = overflowRows[i]
                if not item then
                    item = CreateFrame("Button", nil, overflowMenu)
                    item:SetHeight(20)
                    item.text = item:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
                    item.text:SetPoint("LEFT", 6, 0)
                    item:SetScript("OnEnter", function(s)
                        if s.dfOff then return end
                        s.text:SetTextColor(1, 1, 1)
                    end)
                    item:SetScript("OnLeave", function(s)
                        s.text:SetTextColor(s.dfOff and 0.4 or C_TEXT.r,
                                            s.dfOff and 0.4 or C_TEXT.g,
                                            s.dfOff and 0.4 or C_TEXT.b)
                    end)




                    item:SetScript("OnClick", function(s)
                        if s.dfOff then return end
                        overflowMenu:Hide()
                        local b = s.dfBtn and s.dfBtn()
                        if b and b:GetScript("OnClick") then b:GetScript("OnClick")(b) end
                    end)
                    overflowRows[i] = item
                end
                item:ClearAllPoints()
                item:SetPoint("TOPLEFT", 4, y)
                item:SetPoint("TOPRIGHT", -4, y)
                item.text:SetText(def.label)
                item.dfBtn = def.btn




                local b = def.btn()
                item.dfOff = (b and b.IsEnabled and not b:IsEnabled()) or false
                if item.dfOff then
                    item.text:SetTextColor(0.4, 0.4, 0.4)
                else
                    item.text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                end
                item:Show()
                y = y - 20
            end
            overflowMenu:SetHeight(-y + 4)
        end
        overflowBtn:SetScript("OnClick", function()
            if overflowMenu:IsShown() then
                overflowMenu:Hide()
            else
                BuildOverflow()

                if GUI.RaiseMenuOverOpener then GUI:RaiseMenuOverOpener(overflowMenu, overflowBtn) end
                overflowMenu:Show()
            end
        end)




        for _, b in ipairs({ newBtn, dupBtn, renameBtn, delBtn }) do
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
            b:Hide()
        end
    end









    if overflowBtn then
        overflowBtn:SetPoint("RIGHT", bar, "RIGHT", 0, 0)
        ddBtn:SetPoint("RIGHT", overflowBtn, "LEFT", -6, 0)
    else
    delBtn:SetPoint("RIGHT", bar, "RIGHT", 0, 0)
    renameBtn:SetPoint("RIGHT", delBtn, "LEFT", -4, 0)
    dupBtn:SetPoint("RIGHT", renameBtn, "LEFT", -4, 0)
    newBtn:SetPoint("RIGHT", dupBtn, "LEFT", -4, 0)
    ddBtn:SetPoint("RIGHT", newBtn, "LEFT", -6, 0)
    end

    local function SetActionEnabled(btn, on)
        if on then
            btn:Enable()
            if btn.Text then btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b) end
            if btn.Icon then btn.Icon:SetVertexColor(C_TEXT.r, C_TEXT.g, C_TEXT.b) end
        else
            btn:Disable()

            if btn.Text then btn.Text:SetTextColor(0.4, 0.4, 0.4) end
            if btn.Icon then btn.Icon:SetVertexColor(0.4, 0.4, 0.4) end
        end
    end

    function bar:Refresh()
        ddBtn.text:SetText(CurrentLabel())


        local isShared = #SharedWith() > 0
        shareIcon:SetShown(isShared)
        ddBtn.text:ClearAllPoints()
        ddBtn.text:SetPoint("LEFT", 6, 0)
        ddBtn.text:SetPoint("RIGHT", isShared and -30 or -16, 0)



        local inheriting = IsEditingLayout() and DF.IsLayoutDesignerInheriting
            and DF:IsLayoutDesignerInheriting(kind)
        local canModify = (CurrentName() ~= DF.DEFAULT_PRESET) and not inheriting
        SetActionEnabled(renameBtn, canModify)
        SetActionEnabled(delBtn, canModify)
    end

    bar:Refresh()







    GUI._designerPresetBars = GUI._designerPresetBars or {}
    GUI._designerPresetBars[opts.registryKey or kind] = bar
    return bar
end

function GUI:RefreshDesignerPresetBars()
    for _, bar in pairs(GUI._designerPresetBars or {}) do
        if bar.Refresh and bar:IsShown() then bar:Refresh() end
    end
end














function GUI:OpenFilterInDesigner(kind, key)
    if not (GUI.SelectTab and GUI.Pages and GUI.Pages["auras_filterdesigner"]) then return false end
    GUI.SelectTab("auras_filterdesigner")
    local page = GUI.Pages["auras_filterdesigner"]
    if page and page._fdFocusFilter and kind and key then
        page._fdFocusFilter(kind, key)
    end
    return true
end






function GUI:CreateIconButton(parent, iconName, text, width, height, func, iconSize, align)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    GUI:StyleButton(btn, {
        width = width or 120, height = height or 22,
        text = text,
        align = align,
        icon = {
            texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. iconName .. ".png",
            size = iconSize or 18,
            color = C_TEXT,
        },
    })

    btn:SetScript("OnClick", function(self)
        if func then func(self) end
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)
    return btn
end





























local ICON_ESCAPE_PATH   = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
local ICON_ESCAPE_TEXELS = 64

function GUI:InlineIcon(name, size, color)
    size = size or 12
    local c = color or C_TEXT
    local function byte(v)
        v = math.floor((v or 1) * 255 + 0.5)
        if v < 0 then return 0 elseif v > 255 then return 255 end
        return v
    end
    return format("|T%s%s.png:%d:%d:0:0:%d:%d:0:%d:0:%d:%d:%d:%d|t",
        ICON_ESCAPE_PATH, name, size, size,
        ICON_ESCAPE_TEXELS, ICON_ESCAPE_TEXELS,
        ICON_ESCAPE_TEXELS, ICON_ESCAPE_TEXELS,
        byte(c.r), byte(c.g), byte(c.b))
end

















function GUI:CreateSeparator(parent, opts)
    opts = opts or {}
    local inset = opts.inset or 0
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(opts.width or 260, 1)
    local tex = f:CreateTexture(nil, "OVERLAY")
    tex:SetColorTexture(1, 1, 1, opts.alpha or 0.08)
    tex:SetPoint("LEFT", inset, 0)
    tex:SetPoint("RIGHT", -inset, 0)
    tex:SetHeight(1)
    f.Texture = tex
    return f
end



function GUI:CreateSeeAlso(parent, links)
    local container = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    container:SetHeight(32)



    container.isPageFooter = true


    container.dfLinks = links
    CreateElementBackdrop(container, {
        bgColor     = { 0.1, 0.1, 0.1, 0.5 },
        borderColor = { 0.3, 0.3, 0.3, 0.8 },
    })
    
    local label = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    label:SetPoint("TOPLEFT", 8, -10)
    label:SetText(L["See Also:"])
    label:SetTextColor(0.7, 0.7, 0.7)
    
    local linkButtons = {}
    local separators = {}
    
    for i, linkData in ipairs(links) do
        local link = CreateFrame("Button", nil, container)
        link:SetHeight(16)
        
        local linkText = link:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        linkText:SetPoint("TOPLEFT", 0, -1)
        linkText:SetText(linkData.label)
        local c = GetThemeColor()
        linkText:SetTextColor(c.r, c.g, c.b)
        link.text = linkText
        link.textWidth = linkText:GetStringWidth() + 4
        link:SetWidth(link.textWidth)
        
        link:SetScript("OnEnter", function(self)
            local h = GUI:LinkHoverColor(c)
            linkText:SetTextColor(h.r, h.g, h.b)
        end)
        link:SetScript("OnLeave", function(self)
            linkText:SetTextColor(c.r, c.g, c.b)
        end)
        link:SetScript("OnClick", function()
            if GUI.SelectTab then
                GUI.SelectTab(linkData.pageId)
            end
        end)
        
        table.insert(linkButtons, link)
        

        if i < #links then
            local sep = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            sep:SetText("•")
            sep:SetTextColor(0.5, 0.5, 0.5)
            table.insert(separators, sep)
        end
    end
    

    local function LayoutLinks()
        local containerWidth = container:GetWidth()
        if containerWidth < 50 then return end
        
        local labelWidth = label:GetStringWidth() + 16
        local firstLinkX = labelWidth
        local xOffset = labelWidth
        local yOffset = -9
        local lineHeight = 18
        local maxX = containerWidth - 10
        local rowCount = 1
        

        local linkRows = {}
        local tempX = labelWidth
        local currentRow = 1
        
        for i, link in ipairs(linkButtons) do
            local linkWidth = link.textWidth
            local sepWidth = (i < #linkButtons) and 14 or 0
            

            if tempX + linkWidth > maxX and tempX > labelWidth then
                currentRow = currentRow + 1
                tempX = firstLinkX
            end
            
            linkRows[i] = currentRow
            tempX = tempX + linkWidth + sepWidth
        end
        
        rowCount = currentRow
        

        xOffset = labelWidth
        local lastRowForLink = 1
        
        for i, link in ipairs(linkButtons) do
            local linkWidth = link.textWidth
            

            if linkRows[i] > lastRowForLink then
                xOffset = firstLinkX
                yOffset = yOffset - lineHeight
                lastRowForLink = linkRows[i]
            end
            
            link:ClearAllPoints()
            link:SetPoint("TOPLEFT", container, "TOPLEFT", xOffset, yOffset)
            
            xOffset = xOffset + linkWidth + 2
            

            if separators[i] then
                if linkRows[i + 1] == linkRows[i] then
                    separators[i]:ClearAllPoints()
                    separators[i]:SetPoint("TOPLEFT", container, "TOPLEFT", xOffset, yOffset - 1)
                    separators[i]:Show()
                    xOffset = xOffset + 12
                else
                    separators[i]:Hide()
                end
            end
        end
        









        local newHeight = SnapLen(container, 10 + (rowCount * lineHeight))
        container:SetHeight(newHeight)
        container.layoutHeight = newHeight + 5
    end
    
    container:SetScript("OnSizeChanged", LayoutLinks)
    

    C_Timer.After(0, LayoutLinks)
    
    return container
end
































function GUI:CreateRowToggle(parent, opts)
    opts = opts or {}
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    GUI:StyleCheckButton(btn, {
        size        = opts.size or 16,
        checkSize   = opts.checkSize or 9,
        manualCheck = true,
    })

    btn.checked = false
    function btn:SetChecked(on)
        self.checked = on and true or false






        self.ApplyThemeColor(GetThemeColor())
        self.Check:SetShown(self.checked)
    end

    btn:SetScript("OnClick", function(s)
        if s.onClick then s.onClick(not s.checked) end
    end)
    btn:SetScript("OnEnter", function(s)
        if s.tooltipText then
            GUI:ShowTooltip(s, { title = s.tooltipText, lines = s.tooltipDesc and { s.tooltipDesc } or nil })
        end
    end)
    btn:SetScript("OnLeave", function() GUI:HideTooltip() end)

    btn.onClick = opts.onClick
    btn.tooltipText = opts.tooltip
    btn.tooltipDesc = opts.tooltipDesc
    btn:SetChecked(false)
    return btn
end

































function GUI:CreateCheckRow(parent, opts)
    opts = opts or {}
    local cb = CreateFrame("CheckButton", nil, parent, "BackdropTemplate")


    local manual = not opts.nativeCheck
    cb.check = GUI:StyleCheckButton(cb, { accent = opts.accent, manualCheck = manual })
    cb.manualCheck = manual






    local txt = cb:CreateFontString(nil, "OVERLAY", opts.font or "DFFontHighlightSmall")
    txt:SetPoint("LEFT", cb, "RIGHT", opts.labelGap or 8, 0)
    txt:SetText(opts.label or "")


    local lc = opts.labelColor or C_TEXT
    txt:SetTextColor(lc.r or lc[1], lc.g or lc[2], lc.b or lc[3])
    cb.label = txt















    if manual then
        local baseSetChecked = cb.SetChecked
        cb.SetChecked = function(self, on)
            on = on and true or false
            baseSetChecked(self, on)
            self.check:SetShown(on)

            self.mixed = nil
            self.check:SetAlpha(self.blockedReason and 0.4 or 1)
        end





        function cb:SetMixed(on)
            if not on then return end
            baseSetChecked(self, false)
            self.mixed = true
            self.check:Show()
            self.check:SetAlpha(0.4)
        end
    end






    function cb:SetBlocked(reason)
        self.blockedReason = reason
        local col = reason and C_TEXT_DIM or (opts.labelColor or C_TEXT)
        self.label:SetTextColor(col.r or col[1], col.g or col[2], col.b or col[3])
        self.check:SetAlpha((reason or self.mixed) and 0.4 or 1)
    end



    function cb:Apply(on)
        self:SetChecked(on and true or false)
    end



    function cb:Refresh()
        if opts.get then self:Apply(opts.get()) end
    end




    cb.onClick = opts.onClick







    cb:SetScript("OnClick", function(self)
        local val = self:GetChecked() and true or false
        if self.blockedReason then

            local wasMixed = self.mixed
            self:SetChecked(not val)
            if wasMixed and self.SetMixed then self:SetMixed(true) end
            return
        end
        if self.manualCheck then
            self.check:SetShown(val)
            self.mixed = nil
            self.check:SetAlpha(1)
        end



        if opts.sound then PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) end
        if opts.set then opts.set(val) end
        if self.onClick then self.onClick(val) end
    end)

    if opts.tooltip then
        cb:SetScript("OnEnter", function(self)
            if self.blockedReason then

                local t = opts.tooltip
                local lines = {}
                for _, line in ipairs(t.lines or {}) do lines[#lines + 1] = line end
                lines[#lines + 1] = " "
                lines[#lines + 1] = { text = self.blockedReason, color = C_TEXT_DIM }
                GUI:ShowTooltip(self, { title = t.title, lines = lines, anchor = t.anchor })
            else
                GUI:ShowTooltip(self, opts.tooltip)
            end
        end)
        cb:SetScript("OnLeave", function() GUI:HideTooltip() end)
    end

    cb:Refresh()
    return cb
end

function GUI:CreateCheckbox(parent, label, dbTable, dbKey, callback, customGet, customSet, overrideKey, opts)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(220, 24)
    container.preferredHeight = GUI.RowHeight.checkbox
    container.rowKind = "checkbox"
    container.fixedRowHeight = true

    local cb = CreateFrame("CheckButton", nil, container, "BackdropTemplate")
    cb:SetPoint("LEFT", 0, 0)

    GUI:StyleCheckButton(cb, { themeRoot = parent })


    container.checkButton = cb


    local txt = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    txt:SetPoint("LEFT", cb, "RIGHT", 12, 0)
    txt:SetText(label)
    txt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    container.label = txt



    container.NaturalWidth = function()
        return cb:GetWidth() + 12 + txt:GetStringWidth()
    end


    local effectiveOverrideKey = overrideKey or dbKey
    

    if effectiveOverrideKey and type(effectiveOverrideKey) == "string" then
        local function onReset()
            if DF.AutoProfilesUI then
                DF.AutoProfilesUI:ResetProfileSetting(effectiveOverrideKey)

                local globalVal = DF.AutoProfilesUI:GetGlobalValue(effectiveOverrideKey)
                cb:SetChecked(globalVal)
                if dbTable and dbKey then
                    dbTable[dbKey] = globalVal
                elseif customSet then
                    customSet(globalVal)
                end
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(globalVal)
                end
                DF:UpdateAll()
                if callback then callback() end
            end
        end
        AddOverrideIndicators(GUI, container, txt, effectiveOverrideKey, onReset, nil, nil, dbTable)
        GUI:PinModifiedDotTopLeft(container, txt)
    end
    
    local function UpdateState()
        local val = false
        if customGet then val = customGet() elseif dbTable and dbKey then val = dbTable[dbKey] end
        cb:SetChecked(val)

        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(val)
        end
    end
    
    container:SetScript("OnShow", UpdateState)



    container.Refresh = UpdateState



    container.refreshValue = UpdateState


    local function OnCheckClick(self)
        local val = self:GetChecked()
        if DF:DebugActive("GUI") then
            DF:Debug("GUI", "checkbox OnClick: dbKey=%s overrideKey=%s value=%s",
                tostring(dbKey), tostring(overrideKey), tostring(val))
        end





















        local stored = val
        if opts and opts.storedValue then stored = opts.storedValue(val) end
        if GUI:Call("interceptWrite", dbTable, effectiveOverrideKey, stored) then
            if container.UpdateOverrideIndicators then container:UpdateOverrideIndicators(stored) end
            return
        end

        if customSet then customSet(val) elseif dbTable and dbKey then dbTable[dbKey] = val end





        GUI:Call("onSettingWritten", dbTable, effectiveOverrideKey, stored, label, callback)


        if container.UpdateOverrideIndicators then
            container:UpdateOverrideIndicators(stored)
        end
        




        if callback then 
            callback() 
        end
        if parent.RefreshStates then
            parent:RefreshStates()
        end
        DF:UpdateAll()
    end
    cb:SetScript("OnClick", OnCheckClick)





    container.DotWrite = function(v)
        cb:SetChecked(v and true or false)
        OnCheckClick(cb)
    end
    container.DotAccepts = function(v) return type(v) == "boolean" end
    container.DotReadValue = function()
        if customGet then return customGet() end
        return dbTable and dbKey and dbTable[dbKey]
    end
    container.FormatDotValue = function(v)
        if type(v) == "boolean" then return v and L["On"] or L["Off"] end
    end

    container.SetEnabled = function(self, enabled)



        self.dotLocked = not enabled
        self:SetAlpha(enabled and 1 or 0.4)
        cb:SetEnabled(enabled)
        if enabled then
            txt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else
            txt:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
    end





    GUI:AttachTooltip(container, label, txt)

    UpdateState()
    





    if DF.Search and not (opts and opts.noSearch) then
        local hasCustomGetSet = (customGet ~= nil or customSet ~= nil)
        if dbKey and type(dbKey) == "string" then
            container.searchEntry = DF.Search:RegisterCheckbox(label, dbKey, nil, false, callback)
        elseif hasCustomGetSet then
            container.searchEntry = DF.Search:RegisterCheckbox(label, nil, nil, true, callback)
        end


        DF.Search:LinkSourceWidget(container)
    end
    
    return container
end

function GUI:CreateSegmentToggle(parent, segments, dbTable, dbKey, callback, opts)
    opts = opts or {}
    local segW = opts.segmentWidth or 26
    local h = opts.height or 18





    local rounded = opts.rounded and true or false
    local pad = rounded and 2 or 1
    local segGap = rounded and 2 or 0

    local container = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    container:SetSize(segW * #segments + segGap * math.max(#segments - 1, 0) + pad * 2, h + pad * 2)
    if rounded then
        local ground, edge = GUI.Colors.background, C_BORDER
        GUI:CreateRoundedSurface(container, {
            radius = 6, borderWidth = 1,
            fill   = { ground.r, ground.g, ground.b, 1 },
            border = { edge.r, edge.g, edge.b, 1 },
        })
    else
        CreateElementBackdrop(container)
    end
    container.dfSegmentRounded = rounded




    local function GetValue()
        if opts.customGet then return opts.customGet() end
        if dbTable and dbKey then return dbTable[dbKey] end
    end
    local function SetValue(v)
        if opts.customSet then opts.customSet(v) return true end
        if dbTable and dbKey then dbTable[dbKey] = v return true end
        return false
    end







    local function TooltipSpec(seg)
        local t = seg.tooltip
        if type(t) == "function" then t = t() end
        if type(t) == "table" then return t.title and t or nil end
        if type(t) == "string" then return { title = t, lines = opts.tooltipLines } end
        return nil
    end

    local buttons = {}
    for i, seg in ipairs(segments) do
        local btn = CreateFrame("Button", nil, container, "BackdropTemplate")


        local look = { width = segW, height = h, text = seg.label, accent = seg.accent }
        if rounded then look.segment, look.rounded, look.fitText = true, 4, false end
        GUI:StyleButton(btn, look)
        GUI:SetSettingsFont(btn.Text, opts.fontSize or 9, "")
        btn:SetPoint("TOPLEFT", container, "TOPLEFT", pad + (i - 1) * (segW + segGap), -pad)
        btn.value = seg.value
        if seg.tooltip then
            btn:HookScript("OnEnter", function(self)
                local spec = TooltipSpec(seg)
                if spec then GUI:ShowTooltip(self, spec) end
            end)
            btn:HookScript("OnLeave", function() GUI:HideTooltip() end)
        end
        btn:SetScript("OnClick", function(self)
            if GetValue() == self.value then return end
            if not SetValue(self.value) then return end
            container:Refresh()
            if callback then callback(self.value) end
        end)
        buttons[i] = btn
    end




    function container:Refresh()
        local cur = GetValue()
        local matched = false
        for _, b in ipairs(buttons) do if b.value == cur then matched = true end end
        if not matched then cur = opts.fallbackValue end
        for _, b in ipairs(buttons) do
            local on = (b.value == cur)
            b:SetActive(on)
            if b.Text then
                local c = on and C_TEXT or C_TEXT_DIM
                b.Text:SetTextColor(c.r, c.g, c.b)
            end
        end
    end
    container.refreshContent = function(self) self:Refresh() end


    container.refreshValue = function(self) self:Refresh() end

    container.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1 or 0.4)
        for _, b in ipairs(buttons) do b:EnableMouse(enabled) end
    end

    container.UpdateTheme = function() container:Refresh() end
    if not parent.ThemeListeners then parent.ThemeListeners = {} end
    table.insert(parent.ThemeListeners, container)

    container:Refresh()
    return container
end





local function BracketWrite(dbTable, key, value, label, callback, plain)
    if plain then
        dbTable[key] = value
        return
    end
    if GUI:Call("interceptWrite", dbTable, key, value) then return end
    dbTable[key] = value
    GUI:Call("onSettingWritten", dbTable, key, value, label, callback)
end










local SHOWHIDE_HIDE_X, SHOWHIDE_SHOW_X = 14, 60

function GUI:CreateShowHideRow(parent, label, dbTable, showKey, hideKey, callback, opts)
    opts = opts or {}
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(260, 22)
    row.preferredHeight = 26
    row.fixedRowHeight = true
    row.rowKind = "showhide"

    local txt = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    txt:SetPoint("LEFT", 0, 0)
    txt:SetText(label)
    txt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    row.label = txt

    local function Box(key, otherKey, x)
        local cb = CreateFrame("CheckButton", nil, row, "BackdropTemplate")
        GUI:StyleCheckButton(cb, { themeRoot = parent })
        cb:SetPoint("CENTER", row, "RIGHT", -x, 0)
        cb:SetScript("OnClick", function(self)
            local on = self:GetChecked() and true or false
            BracketWrite(dbTable, key, on, label, callback, opts.plain)
            if on and otherKey and dbTable[otherKey] then
                BracketWrite(dbTable, otherKey, false, label, callback, opts.plain)
            end
            row:Refresh()
            if callback then callback() end
        end)
        return cb
    end
    local hideBox = Box(hideKey, showKey, SHOWHIDE_HIDE_X)
    local showBox = showKey and Box(showKey, hideKey, SHOWHIDE_SHOW_X) or nil
    row.showBox, row.hideBox = showBox, hideBox

    local function PaintShow()
        if showBox and opts.showOffWhen then showBox:SetShown(not opts.showOffWhen(dbTable)) end
        if opts.hideOffWhen then hideBox:SetShown(not opts.hideOffWhen(dbTable)) end
    end
    row.Refresh = function()
        if showBox then showBox:SetChecked(dbTable[showKey] and true or false) end
        hideBox:SetChecked(dbTable[hideKey] and true or false)
        PaintShow()
    end
    row.refreshValue = row.Refresh

    row.disableOn = function()
        PaintShow()
        return opts.offWhen and opts.offWhen(dbTable) and true or false
    end
    row.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1 or 0.4)
        hideBox:EnableMouse(enabled)
        if showBox then showBox:EnableMouse(enabled) end
        if enabled then PaintShow() end
    end
    row.NaturalWidth = function() return txt:GetStringWidth() + 12 + SHOWHIDE_SHOW_X + 8 end
    row:SetScript("OnShow", row.Refresh)
    GUI:AttachTooltip(row, label, txt)
    row:Refresh()
    if opts.offWhen and opts.offWhen(dbTable) then row:SetEnabled(false) end
    return row
end




function GUI:CreateShowHideHeader(parent, caption, dbTable, opts)
    opts = opts or {}
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(260, 18)
    row.preferredHeight = 22
    row.fixedRowHeight = true
    row.rowKind = "showhideheader"
    local function Cap(text, point, x)
        local title = point == "LEFT"
        local fs = row:CreateFontString(nil, "OVERLAY", title and "DFFontNormal" or "DFFontHighlightSmall")
        if title then
            fs:SetPoint("LEFT", row, "LEFT", 0, 0)
        else
            fs:SetPoint("CENTER", row, "RIGHT", -x, 0)
        end
        fs:SetText(text)
        local c = title and C_TEXT or C_TEXT_DIM
        fs:SetTextColor(c.r, c.g, c.b)
        return fs
    end
    if caption then row.label = Cap(caption, "LEFT") end
    local showCap = Cap(L["Show"], nil, SHOWHIDE_SHOW_X)
    Cap(L["Hide"], nil, SHOWHIDE_HIDE_X)
    local function PaintShow()
        if dbTable and opts.showOffWhen then showCap:SetShown(not opts.showOffWhen(dbTable)) end
    end


    row.refreshContent = function() PaintShow() end
    row:SetScript("OnShow", PaintShow)
    PaintShow()
    return row
end






function GUI:CreateDebugCategoryRow(parent, categoryKey, description, width, noisy)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width or 520, 28)
    row:EnableMouse(true)


    row.hoverBg = row:CreateTexture(nil, "BACKGROUND")
    row.hoverBg:SetAllPoints()
    row.hoverBg:SetColorTexture(1, 1, 1, 0.05)
    row.hoverBg:Hide()


    local cb = CreateFrame("CheckButton", nil, row, "BackdropTemplate")
    cb:SetPoint("LEFT", 4, 0)
    GUI:StyleCheckButton(cb, { size = 16, checkSize = 9, themeRoot = parent })
    cb:EnableMouse(false)


    local nameTxt = row:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    nameTxt:SetPoint("LEFT", cb, "RIGHT", 8, 0)
    nameTxt:SetWidth(86)
    nameTxt:SetJustifyH("LEFT")
    nameTxt:SetText(categoryKey)
    nameTxt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)





    local noisyIcon
    if noisy then
        noisyIcon = CreateFrame("Frame", nil, row)
        noisyIcon:SetSize(14, 14)
        noisyIcon:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        noisyIcon:EnableMouse(true)
        noisyIcon:SetFrameLevel(row:GetFrameLevel() + 2)
        local tex = noisyIcon:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints()
        tex:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\warning.png")







        local ic = GUI._priv.INFO_BANNER_TONES.caution.iconColor
        tex:SetVertexColor(ic[1], ic[2], ic[3])
        noisyIcon:SetScript("OnEnter", function(self)


            row.hoverBg:Show()
            GUI:ShowTooltip(self, {
                title = L["Noisy category"],
                lines = { L["This category can fill the log very quickly, burying the entries you are looking for."],
                          L["Turn it on only while reproducing the bug it relates to."] },
                tone = "caution",
            })
        end)
        noisyIcon:SetScript("OnLeave", function()
            row.hoverBg:Hide()
            GUI:HideTooltip()
        end)
        row.noisyIcon = noisyIcon
    end


    if description and description ~= "" then
        local descTxt = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        descTxt:SetPoint("LEFT", nameTxt, "RIGHT", 12, 0)

        if noisyIcon then
            descTxt:SetPoint("RIGHT", noisyIcon, "LEFT", -6, 0)
        else
            descTxt:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        end
        descTxt:SetJustifyH("LEFT")
        descTxt:SetText(description)
        descTxt:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        row.descTxt = descTxt
    end



    row.RefreshState = function()
        local filters = DandersFramesDB_v2 and DandersFramesDB_v2.debug and DandersFramesDB_v2.debug.filters
        local checked = (not filters) or filters[categoryKey] ~= false
        cb:SetChecked(checked)
    end

    local function ToggleState()
        local filters = DandersFramesDB_v2 and DandersFramesDB_v2.debug and DandersFramesDB_v2.debug.filters
        if not filters then return end

        if filters[categoryKey] == false then
            filters[categoryKey] = true
        else
            filters[categoryKey] = false
        end
        row.RefreshState()
        if DF.DebugConsole then DF.DebugConsole:RefreshDisplay() end
    end

    row:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then ToggleState() end
    end)

    row:SetScript("OnEnter", function(self)
        self.hoverBg:Show()
        if description and description ~= "" then
            GUI:ShowTooltip(self, { title = categoryKey, lines = { description } })
        end
    end)
    row:SetScript("OnLeave", function(self)
        self.hoverBg:Hide()
        GUI:HideTooltip()
    end)

    row:SetScript("OnShow", row.RefreshState)
    row.RefreshState()

    return row
end

function GUI:CreateInput(parent, label, width)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(width or 180, 44)
    
    local lbl = frame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)
    lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    
    local editbox = CreateFrame("EditBox", nil, frame)



    local ebY = SnapLen(editbox, -15) or -15
    editbox:SetPoint("TOPLEFT", 0, ebY)
    editbox:SetPoint("TOPRIGHT", 0, ebY)
    editbox:SetHeight(SnapLen(editbox, 24) or 24)
    GUI:StyleEditBox(editbox)
    editbox:SetAutoFocus(false)
    editbox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    editbox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)



    frame.SetEnabled = function(self, enabled)
        self:SetAlpha(enabled and 1 or 0.4)
        editbox:SetEnabled(enabled)
        if enabled then
            lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else
            lbl:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
    end

    frame.EditBox = editbox


    GUI:AttachTooltip(frame, label, lbl)
    return frame
end


function GUI:CreateEditBox(parent, label, dbTable, dbKey, callback, width, placeholder)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(width or 180, 44)
    frame.preferredHeight = GUI.RowHeight.editbox
    frame.rowKind = "editbox"
    frame.fixedRowHeight = true
    
    local lbl = frame:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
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
                if frame.EditBox then
                    frame.EditBox:SetText(globalVal or "")
                end
                if frame.UpdateOverrideIndicators then
                    frame:UpdateOverrideIndicators(globalVal)
                end
                DF:UpdateAll()
                if callback then callback() end
            end
        end
        AddOverrideIndicators(GUI, frame, lbl, dbKey, onReset, 6, nil, dbTable)
        GUI:PinModifiedDotTopLeft(frame, lbl)
    end
    
    local editbox = CreateFrame("EditBox", nil, frame)



    local ebY = SnapLen(editbox, -15) or -15
    editbox:SetPoint("TOPLEFT", 0, ebY)
    editbox:SetPoint("TOPRIGHT", 0, ebY)
    editbox:SetHeight(SnapLen(editbox, 24) or 24)
    GUI:StyleEditBox(editbox)
    editbox:SetAutoFocus(false)


    if dbTable and dbKey then
        editbox:SetText(dbTable[dbKey] or "")
    end
    

    local function SaveValue()
        if dbTable and dbKey then
            local val = editbox:GetText()










            if GUI:Call("interceptWrite", dbTable, dbKey, val) then
                if frame.UpdateOverrideIndicators then frame:UpdateOverrideIndicators(val) end
                return
            end
            dbTable[dbKey] = val


            GUI:Call("onSettingWritten", dbTable, dbKey, val, label, callback)
            if frame.UpdateOverrideIndicators then
                frame:UpdateOverrideIndicators(val)
            end
            if callback then callback() end
        end
    end
    
    editbox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    editbox:SetScript("OnEnterPressed", function(self)
        SaveValue()
        self:ClearFocus()
    end)
    editbox:SetScript("OnEditFocusLost", SaveValue)





    frame.DotWrite = function(v)
        editbox:SetText(v)
        SaveValue()
    end
    frame.DotAccepts = function(v) return type(v) == "string" end
    frame.FormatDotValue = function(v)
        if v == "" then return L["None"] end
    end



    if placeholder and placeholder ~= "" then
        local ph = editbox:CreateFontString(nil, "ARTWORK", "DFFontHighlightSmall")
        ph:SetPoint("LEFT", 5, 0)
        ph:SetPoint("RIGHT", -5, 0)
        ph:SetJustifyH("LEFT")
        ph:SetText(placeholder)
        ph:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.55)
        local function UpdatePlaceholder()
            ph:SetShown(not editbox:HasFocus() and editbox:GetText() == "")
        end


        editbox.Placeholder = ph
        editbox.UpdatePlaceholder = UpdatePlaceholder
        editbox:HookScript("OnTextChanged", UpdatePlaceholder)
        editbox:HookScript("OnEditFocusGained", UpdatePlaceholder)
        editbox:HookScript("OnEditFocusLost", UpdatePlaceholder)
        UpdatePlaceholder()
    end


    local function RefreshDisplay()
        if dbTable and dbKey then
            editbox:SetText(dbTable[dbKey] or "")
        end
        if frame.UpdateOverrideIndicators then
            frame:UpdateOverrideIndicators(dbTable and dbTable[dbKey])
        end
        if editbox.UpdatePlaceholder then editbox.UpdatePlaceholder() end
    end
    frame:SetScript("OnShow", RefreshDisplay)










    frame.refreshValue = RefreshDisplay



    frame.SetEnabled = function(self, enabled)
        self.dotLocked = not enabled
        self:SetAlpha(enabled and 1 or 0.4)
        editbox:SetEnabled(enabled)
        if enabled then
            lbl:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else
            lbl:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        end
    end

    frame.EditBox = editbox
    return frame
end

function GUI:AddEditBoxIcon(editbox, texture, size)
    if not editbox or not texture then return end
    size = size or 14
    local icon = editbox:CreateTexture(nil, "OVERLAY")
    icon:SetSize(size, size)
    icon:SetPoint("LEFT", 6, 0)
    icon:SetTexture(texture)
    icon:SetVertexColor(0.72, 0.72, 0.72)
    editbox.Icon = icon

    local left = 6 + size + 5
    local _, right, top, bottom = editbox:GetTextInsets()
    editbox:SetTextInsets(left, right, top, bottom)
    if editbox.Placeholder then
        editbox.Placeholder:SetPoint("LEFT", left, 0)
    end
    return icon
end










function GUI:FrameLevelTooltip()
    return {
        title = L["Frame Level"],
        lines = { L["Higher numbers draw on top of lower ones. Every Frame Level in DandersFrames uses the same scale, counted up from the unit frame, so you can compare them directly."] },
    }
end





function GUI:SetFrameLevelTooltip(container)
    if not container then return end
    local spec = GUI:FrameLevelTooltip()
    container.tooltipText    = spec.title
    container.tooltipSubText = spec.lines[1]
    return container
end







function GUI:WithTooltip(w, text)
    if w then w.tooltip = text end
    return w
end
















function GUI:CreateRangeSlider(parent, opts)
    opts = opts or {}
    local width = opts.width or 336
    local accent = opts.accent or GetThemeColor()

    local track = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    track:SetSize(width, 12)
    CreateElementBackdrop(track, {
        bgColor     = { 0.03, 0.03, 0.03, 1 },
        borderColor = { 0.2, 0.2, 0.2, 1 },
    })

    track.minRange = opts.minRange or 1
    track.maxRange = opts.maxRange or 40
    track.lo = opts.lo or track.minRange
    track.hi = opts.hi or track.maxRange

    local rangeFill = track:CreateTexture(nil, "ARTWORK")
    rangeFill:SetTexture("Interface\\Buttons\\WHITE8x8")
    rangeFill:SetVertexColor(accent.r, accent.g, accent.b, 0.5)
    rangeFill:SetHeight(10)
    rangeFill:SetPoint("TOP", 0, -1)

    local function MakeHandle()
        local h = CreateFrame("Button", nil, track)
        h:SetSize(8, 16)
        h:EnableMouse(true)
        local tex = h:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints()
        tex:SetTexture("Interface\\Buttons\\WHITE8x8")
        tex:SetVertexColor(accent.r, accent.g, accent.b, 1)
        return h
    end
    local minHandle, maxHandle = MakeHandle(), MakeHandle()
    track.minHandle, track.maxHandle = minHandle, maxHandle

    local function ValueToPos(value)
        local pct = (value - track.minRange) / (track.maxRange - track.minRange)
        return pct * (width - 4) + 2
    end
    local function PosToValue(pos)
        local pct = (pos - 2) / (width - 4)
        return math.floor(pct * (track.maxRange - track.minRange) + track.minRange + 0.5)
    end

    local function Redraw()
        local minPos, maxPos = ValueToPos(track.lo), ValueToPos(track.hi)
        minHandle:ClearAllPoints()
        minHandle:SetPoint("CENTER", track, "LEFT", minPos, 0)
        maxHandle:ClearAllPoints()
        maxHandle:SetPoint("CENTER", track, "LEFT", maxPos, 0)
        rangeFill:ClearAllPoints()
        rangeFill:SetPoint("LEFT", track, "LEFT", minPos, 0)
        rangeFill:SetWidth(math.max(maxPos - minPos, 2))
        if opts.display then
            if track.lo == track.hi then
                opts.display:SetText(opts.formatOne and opts.formatOne(track.lo) or tostring(track.lo))
            else
                opts.display:SetText(opts.formatRange and opts.formatRange(track.lo, track.hi)
                    or (track.lo .. " - " .. track.hi))
            end
        end
    end

    local dragging = nil
    local function ApplyCursor()
        local x = select(1, GUI:CursorPos(track))
        local trackLeft = track:GetLeft()
        if not trackLeft then return end
        local pos = math.max(2, math.min(x - trackLeft, width - 2))
        local value = math.max(track.minRange, math.min(PosToValue(pos), track.maxRange))
        if dragging == "min" then
            if value <= track.hi then track.lo = value end
        elseif dragging == "max" then
            if value >= track.lo then track.hi = value end
        end
        Redraw()
        if opts.onChange then opts.onChange(track.lo, track.hi) end
    end

    minHandle:SetScript("OnMouseDown", function(_, b) if b == "LeftButton" then dragging = "min" end end)
    maxHandle:SetScript("OnMouseDown", function(_, b) if b == "LeftButton" then dragging = "max" end end)
    track:SetScript("OnUpdate", function()
        if not dragging then return end
        if not IsMouseButtonDown("LeftButton") then dragging = nil; return end
        ApplyCursor()
    end)

    track:EnableMouse(true)
    track:SetScript("OnMouseDown", function(_, b)
        if b ~= "LeftButton" then return end
        local x = select(1, GUI:CursorPos(track))
        local trackLeft = track:GetLeft()
        if not trackLeft then return end
        local value = PosToValue(x - trackLeft)
        if math.abs(value - track.lo) <= math.abs(value - track.hi) then
            if value <= track.hi then track.lo = math.max(track.minRange, value) end
        else
            if value >= track.lo then track.hi = math.min(track.maxRange, value) end
        end
        Redraw()
        if opts.onChange then opts.onChange(track.lo, track.hi) end
    end)

    if opts.scaleLabels then
        local sMin = opts.scaleMin or track.minRange
        local sMax = opts.scaleMax or track.maxRange
        for _, num in ipairs(opts.scaleLabels) do
            local pct = (num - sMin) / (sMax - sMin)
            local xPos = pct * (width - 4) + 2
            local lbl = track:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            lbl:SetText(num)
            lbl:SetTextColor(0.35, 0.35, 0.35)
            lbl:SetPoint("TOP", track, "BOTTOM", xPos - width / 2, -2)
        end
    end

    function track:SetRange(minR, maxR)
        self.minRange, self.maxRange = minR, maxR
        self.lo = math.max(minR, math.min(self.lo, maxR))
        self.hi = math.max(minR, math.min(self.hi, maxR))
        Redraw()
    end
    function track:SetValues(lo, hi)
        self.lo = math.max(self.minRange, math.min(lo, self.maxRange))
        self.hi = math.max(self.minRange, math.min(hi, self.maxRange))
        Redraw()
    end
    function track:GetValues() return self.lo, self.hi end

    Redraw()
    return track
end























local pickerGestureOpen = false
local pickerCloseHooked = false







local function ClosePickerGesture()
    if not pickerGestureOpen then return end
    pickerGestureOpen = false
    local SU = DF.SettingsUndo
    if SU then SU:EndGesture() end
end




local function EnsurePickerCloseHook()
    if pickerCloseHooked then return end
    pickerCloseHooked = true
    ColorPickerFrame:HookScript("OnHide", ClosePickerGesture)
end

function GUI:CreateColorPicker(parent, label, dbTable, dbKey, hasAlpha, callback, lightweightCallback, useLightweight)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 28)
    container.preferredHeight = GUI.RowHeight.colorpicker
    container.rowKind = "colorpicker"
    container.fixedRowHeight = true
    

    local btn = CreateFrame("Button", nil, container, "BackdropTemplate")
    btn:SetPoint("TOPLEFT", 0, 0)
    btn:SetPoint("TOPRIGHT", 0, 0)
    btn:SetHeight(SnapLen(btn, 24) or 24)
    CreateElementBackdrop(btn)


    local txt = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    txt:SetPoint("LEFT", 8, 0)
    txt:SetText(label)
    txt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    

    local swatch = btn:CreateTexture(nil, "OVERLAY")
    swatch:SetSize(40, 16)
    swatch:SetPoint("RIGHT", -6, 0)
    

    if dbKey and type(dbKey) == "string" then
        local function onReset()
            if DF.AutoProfilesUI then
                DF.AutoProfilesUI:ResetProfileSetting(dbKey)

                local globalVal = DF.AutoProfilesUI:GetGlobalValue(dbKey)
                if globalVal then
                    dbTable[dbKey].r = globalVal.r
                    dbTable[dbKey].g = globalVal.g
                    dbTable[dbKey].b = globalVal.b
                    dbTable[dbKey].a = globalVal.a or 1
                end
                if container.UpdateSwatch then
                    container:UpdateSwatch()
                end
                if container.UpdateOverrideIndicators then
                    container:UpdateOverrideIndicators(dbTable[dbKey])
                end
                DF:UpdateAll()
            end
        end
        AddOverrideIndicators(GUI, container, txt, dbKey, onReset, nil, nil, dbTable)
    end
    
    local function UpdateSwatch()
        if dbTable and dbKey and dbTable[dbKey] then
            local c = dbTable[dbKey]
            swatch:SetColorTexture(c.r, c.g, c.b, c.a or 1)

            if container.UpdateOverrideIndicators then
                container:UpdateOverrideIndicators(c)
            end
        end
    end
    container.UpdateSwatch = UpdateSwatch


    container.refreshValue = UpdateSwatch













    local function CopyColor(c)
        local t = {}
        for k, v in pairs(c) do t[k] = v end
        return t
    end
    container.DotWrite = function(v)
        if GUI:Call("interceptWrite", dbTable, dbKey, CopyColor(v)) then
            UpdateSwatch()
            return
        end
        local c = dbTable[dbKey]
        if type(c) ~= "table" then
            c = {}
            dbTable[dbKey] = c
        end
        for k in pairs(c) do c[k] = nil end
        for k, val in pairs(v) do c[k] = val end
        GUI:Call("onSettingWritten", dbTable, dbKey, CopyColor(c), label, callback)
        UpdateSwatch()
        DF:UpdateAll()
        if callback then callback() end
        RefreshOwnerStates(parent)
    end
    container.DotAccepts = function(v) return type(v) == "table" and v.r ~= nil end
    container.FormatDotValue = function(v)
        if type(v) == "table" then return GUI.FormatColorValue(v) end
    end

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
    end)



    GUI:AttachTooltip(container, label, txt)

    btn:SetScript("OnClick", function()
        if not dbTable then return end
        local c = dbTable[dbKey]
        if not c then 
            c = {r = 1, g = 1, b = 1, a = 1}
            dbTable[dbKey] = c
        end
        

        local originalColor = {r = c.r, g = c.g, b = c.b, a = c.a or 1}





        EnsurePickerCloseHook()
        local SU = DF.SettingsUndo







        local settingUp = true
        
        local info = {
            swatchFunc = function()
                if settingUp then return end
                local r, g, b = ColorPickerFrame:GetColorRGB()
                local a = 1
                if hasAlpha and ColorPickerFrame.GetColorAlpha then
                    a = ColorPickerFrame:GetColorAlpha() or 1
                end



                if SU then SU:OnInterceptWrite(dbTable, dbKey, nil) end
                dbTable[dbKey].r = r
                dbTable[dbKey].g = g
                dbTable[dbKey].b = b
                dbTable[dbKey].a = a


                if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() and dbKey then
                    DF.AutoProfilesUI:SetProfileSetting(dbKey, {r = r, g = g, b = b, a = a})
                end








                if SU then SU:OnSettingWritten(dbTable, dbKey, dbTable[dbKey], label, callback) end

                UpdateSwatch()

                if useLightweight and lightweightCallback then
                    lightweightCallback()
                else
                    DF:ThrottledUpdateAll()
                    if callback then callback() end
                end
            end,
            hasOpacity = hasAlpha,
            opacityFunc = hasAlpha and function()
                if settingUp then return end
                if ColorPickerFrame.GetColorAlpha then
                    local a = ColorPickerFrame:GetColorAlpha()
                    if a then


                        if SU then SU:OnInterceptWrite(dbTable, dbKey, nil) end
                        dbTable[dbKey].a = a
                        if SU then SU:OnSettingWritten(dbTable, dbKey, dbTable[dbKey], label, callback) end
                        UpdateSwatch()

                        if useLightweight and lightweightCallback then
                            lightweightCallback()
                        else
                            DF:ThrottledUpdateAll()
                            if callback then callback() end
                        end
                    end
                end
            end or nil,
            cancelFunc = function(restore)






                if SU then SU:OnInterceptWrite(dbTable, dbKey, nil) end
                dbTable[dbKey].r = originalColor.r
                dbTable[dbKey].g = originalColor.g
                dbTable[dbKey].b = originalColor.b
                dbTable[dbKey].a = originalColor.a
                if SU then SU:OnSettingWritten(dbTable, dbKey, dbTable[dbKey], label, callback) end






                ClosePickerGesture()
                UpdateSwatch()
                DF:UpdateAll()
                if callback then callback() end
            end,
            r = c.r or 1, 
            g = c.g or 1, 
            b = c.b or 1, 
            opacity = hasAlpha and (c.a or 1) or nil,
        }
        










        if not container.colorPickerWatcher then
            container.colorPickerWatcher = CreateFrame("Frame")
        end
        container.colorPickerWatcher:SetScript("OnUpdate", function(self)
            if not ColorPickerFrame:IsShown() then
                self:SetScript("OnUpdate", nil)

                local cur = dbTable[dbKey]
                if cur.r ~= originalColor.r or cur.g ~= originalColor.g or 
                   cur.b ~= originalColor.b or cur.a ~= originalColor.a then
                    if useLightweight and lightweightCallback then
                        DF:UpdateAll()
                        if callback then callback() end
                    end
                    RefreshOwnerStates(parent)
                end
            end
        end)
        




        local defaultVal = (dbTable and rawget(dbTable, "__dfDefaults") and dbTable.__dfDefaults[dbKey])
                        or (DF.PartyDefaults and DF.PartyDefaults[dbKey])
                        or (DF.RaidDefaults  and DF.RaidDefaults[dbKey])

        if not defaultVal and PowerBarColor and dbKey then
            defaultVal = PowerBarColor[dbKey]
        end
        if defaultVal and type(defaultVal) == "table" and defaultVal.r then
            info.dfDefaultColor = {r = defaultVal.r or 1, g = defaultVal.g or 1, b = defaultVal.b or 1, a = defaultVal.a or 1}


            local elvDefault = _G["ColorPPDefault"]
            if elvDefault then
                elvDefault.colors = info.dfDefaultColor
            end
        end


        GUI:MarkColorPickerCall()
        ColorPickerFrame:SetupColorPickerAndShow(info)
        settingUp = false












        if SU then
            ClosePickerGesture()
            SU:BeginGesture()
            pickerGestureOpen = true
        end
    end)
    
    container.SetEnabled = function(self, enabled)


        self.dotLocked = not enabled
        self:SetAlpha(enabled and 1 or 0.4)
        btn:SetEnabled(enabled)
        if enabled then
            txt:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            swatch:SetDesaturated(false)
        else
            txt:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            swatch:SetDesaturated(true)
        end
    end
    
    btn:SetScript("OnShow", UpdateSwatch)
    UpdateSwatch()
    

    if DF.Search and dbKey and type(dbKey) == "string" then
        container.searchEntry = DF.Search:RegisterColorPicker(label, dbKey, hasAlpha, nil, callback)
        DF.Search:LinkSourceWidget(container)
    end
    
    return container
end


local function OutlineNames()
    return {
        NONE = L["None"],
        OUTLINE = L["Outline"],
        THICKOUTLINE = L["Thick Outline"],
        MONOCHROME = L["Monochrome"],
        ["MONOCHROME, OUTLINE"] = L["Monochrome Outline"],
        ["MONOCHROME, THICKOUTLINE"] = L["Monochrome Thick Outline"],
    }
end



function GUI:OutlineName(stored)
    return OutlineNames()[DF:OutlineFlag(stored)]
end

function GUI:CreateOutlineDropdown(parent, label, dbTable, dbKey, callback, inheritKey)
    local options = OutlineNames()
    options._order = OUTLINE_FLAG_ORDER
    local get = function() return DF:OutlineFlag(dbTable[dbKey] or (inheritKey and dbTable[inheritKey])) end
    local set = function(flag) dbTable[dbKey] = DF:ComposeOutline(flag, DF:OutlineHasShadow(dbTable[dbKey] or (inheritKey and dbTable[inheritKey]))) end
    return GUI:CreateDropdown(parent, label or L["Outline"], options, dbTable, dbKey, callback, get, set)
end









function GUI:CreateShadowCheckbox(parent, label, dbTable, dbKey, callback, inheritKey)
    local function effective() return dbTable[dbKey] or (inheritKey and dbTable[inheritKey]) end
    local get = function() return DF:OutlineHasShadow(effective()) end
    local function compose(val) return DF:ComposeOutline(DF:OutlineFlag(effective()), val) end
    local set = function(val) dbTable[dbKey] = compose(val) end
    return GUI:CreateCheckbox(parent, label or L["Shadow"], dbTable, dbKey, callback, get, set, nil,
        { storedValue = compose })
end









function GUI:AnimationTypeNames()
    return {
        NONE = L["None"],
        DF_PULSATE = L["DF Pulsate"],
        DF_ORBIT = L["DF Chase"],
        DF_DASH = L["DF Dash"],
        DF_FLASH = L["DF Flash"],
        DF_PIXEL = L["DF Pixel"],
        DF_PROC = L["DF Proc"],
        BLINK = L["Blink"],




        MARCHING_ANTS = MarchingAnts_CreateAsChildOf and L["Marching Ants"] or nil,
    }
end

function GUI:CreateAnimationControls(group, dbTable, animPrefix, opts)
    opts = opts or {}
    local parent       = opts.parent
    local fullUpdate   = opts.fullUpdate or function() end
    local lightUpdate  = opts.lightUpdate
    local lightColors  = opts.lightColors
    local typeLabel    = opts.typeLabel or L["Border Animation"]
    local excludeTypes = opts.excludeTypes
    local hideExtra    = opts.hideExtra
    local onTypeChange = opts.onTypeChange or function() end
    local showPerfBanner = opts.perfBanner ~= false

    local function aKey(suffix) return animPrefix .. suffix end
    local animTypeKey = aKey("Type")
    local function animType() return dbTable[animTypeKey] or "NONE" end
    local function extraOff() return (hideExtra and hideExtra()) or false end
    local function animOff()  return extraOff() or animType() == "NONE" end










    local hasFrequency = { DF_PULSATE=1, MARCHING_ANTS=1,
                           DF_DASH=1, BLINK=1, DF_ORBIT=1, DF_PROC=1, DF_FLASH=1, DF_PIXEL=1 }
    local hasParticles = { DF_ORBIT=1, DF_PIXEL=1 }



    local hasThickness = { CORNERS_ONLY=1, DF_DASH=1, BLINK=1, DF_PIXEL=1, MARCHING_ANTS=1 }


    local hasPositioning = { CORNERS_ONLY=1, DF_DASH=1, BLINK=1, DF_ORBIT=1, DF_PROC=1, DF_FLASH=1, DF_PIXEL=1,
                             MARCHING_ANTS=1 }







    local hasScale     = { DF_ORBIT=1, DF_PROC=1, DF_FLASH=1 }

    local hasLength    = { DF_PIXEL=1 }



    local hasBlendMode = { DF_DASH=1, BLINK=1, DF_ORBIT=1, DF_PROC=1, DF_FLASH=1, DF_PIXEL=1 }
    local cornersOnly  = { CORNERS_ONLY=1 }
    local function hideUnless(set)
        return function()
            if animOff() then return true end
            return not set[animType()]
        end
    end

    local w = {}




    local animTypeOptions = GUI:AnimationTypeNames()


    animTypeOptions._order = { "NONE", "BLINK", "DF_ORBIT",
                               "DF_DASH", "DF_FLASH", "DF_PIXEL", "DF_PROC", "DF_PULSATE" }


    if animTypeOptions.MARCHING_ANTS then
        animTypeOptions._order[#animTypeOptions._order + 1] = "MARCHING_ANTS"
    end



    if excludeTypes then
        for k in pairs(excludeTypes) do animTypeOptions[k] = nil end
        local filteredOrder = {}
        for _, k in ipairs(animTypeOptions._order) do
            if not excludeTypes[k] then filteredOrder[#filteredOrder + 1] = k end
        end
        animTypeOptions._order = filteredOrder
    end
    w.animationType = group:AddWidget(GUI:CreateDropdown(parent, typeLabel,
        animTypeOptions,
        dbTable, animTypeKey, onTypeChange), 55)


    w.animationType.hideOn = hideExtra or function() return false end
    w.animationType.tooltip = L["Adds a moving effect to the border to draw the eye, such as a blink, a glow or sparkles running round it. Pick None to keep the border still."]


    if showPerfBanner then








        local reflowingHost = parent and parent.dfAD_ReflowWidgets ~= nil
        local perfBanner = GUI:CreateInfoBanner(parent, { dismissKey = "border_animation_perf",
            tone = "caution",
            text = L["Animations run per-border and may impact FPS in larger raids. Use sparingly on high-priority alerts."],
            staticHeight = reflowingHost or nil,
            minHeight    = 56,
        })
        w.animationPerfBanner = group:AddWidget(perfBanner, perfBanner.layoutHeight)
        w.animationPerfBanner.hideOn = animOff
    end




    w.animationColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Animation Color"],
        dbTable, aKey("Color"), true, fullUpdate, lightColors, lightColors ~= nil), 35)
    w.animationColor.hideOn = function()
        return animOff() or animType() == "DF_PULSATE"
    end



    w.animationFrequency = group:AddWidget(GUI:CreateSlider(parent, L["Animation Frequency"],
        0, 4, 0.05, dbTable, aKey("Frequency"),
        fullUpdate, lightUpdate, true), 55)
    w.animationFrequency.hideOn = hideUnless(hasFrequency)



    w.animationFrequency.tooltip = L["How fast the effect runs. On DF Dash this is how quickly the dashes march around the edge, and 0 holds them still. On the others it is the pulse rate, where 0 means the effect's own default speed."]

    w.animationParticles = group:AddWidget(GUI:CreateSlider(parent, L["Animation Particles"],
        1, 16, 1, dbTable, aKey("Particles"),
        fullUpdate, lightUpdate, true), 55)
    w.animationParticles.hideOn = hideUnless(hasParticles)
    w.animationParticles.tooltip = L["How many separate lights travel around the border. More reads as busier and costs a little more to draw."]

    w.animationLength = group:AddWidget(GUI:CreateSlider(parent, L["Animation Length"],
        1, 30, 1, dbTable, aKey("Length"),
        fullUpdate, lightUpdate, true), 55)
    w.animationLength.hideOn = hideUnless(hasLength)
    w.animationLength.tooltip = L["How long each moving segment is. Short values read as darting sparks, long ones as a sweeping tail."]

    w.animationThickness = group:AddWidget(GUI:CreateSlider(parent, L["Animation Thickness"],
        1, 12, 1, dbTable, aKey("Thickness"),
        fullUpdate, lightUpdate, true), 55)
    w.animationThickness.hideOn = hideUnless(hasThickness)
    w.animationThickness.tooltip = L["How heavy the moving effect is. Separate from Border Thickness — the animation draws on its own layer, so it can be thicker or thinner than the border underneath."]

    w.animationScale = group:AddWidget(GUI:CreateSlider(parent, L["Animation Scale"],
        0.5, 3, 0.05, dbTable, aKey("Scale"),
        fullUpdate, lightUpdate, true), 55)
    w.animationScale.hideOn = hideUnless(hasScale)



    w.animationScale.tooltip = format(L["How large the effect draws. On %s, the size of each sparkle; on %s and %s, how far the glow reaches beyond the border."],
        L["DF Chase"], L["DF Proc"], L["DF Flash"])

    w.animationInset = group:AddWidget(GUI:CreateSlider(parent, L["Animation Inset"],
        -50, 50, 1, dbTable, aKey("Inset"),
        fullUpdate, lightUpdate, true), 55)
    w.animationInset.hideOn = hideUnless(hasPositioning)
    w.animationInset.tooltip = L["Moves the effect in or out from the edge, independently of the border. Push it outward to make a glow spill past the frame."]

    w.animationOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Animation Offset X"],
        -50, 50, 1, dbTable, aKey("OffsetX"),
        fullUpdate, lightUpdate, true), 55)
    w.animationOffsetX.hideOn = hideUnless(hasPositioning)

    w.animationOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Animation Offset Y"],
        -50, 50, 1, dbTable, aKey("OffsetY"),
        fullUpdate, lightUpdate, true), 55)
    w.animationOffsetY.hideOn = hideUnless(hasPositioning)










    w.animationBlendMode = group:AddWidget(GUI:CreateDropdown(parent, L["Animation Blend Mode"],


        { DEFAULT = L["Default"], BLEND = L["Blend"], ADD = L["Add"],
          MOD = L["Modulate"], DISABLE = L["Disable"],
          _order = { "DEFAULT", "BLEND", "ADD", "MOD", "DISABLE" } },
        dbTable, aKey("BlendMode"), fullUpdate,



        function() return dbTable[aKey("BlendMode")] or "DEFAULT" end,
        function(v) dbTable[aKey("BlendMode")] = (v ~= "DEFAULT") and v or nil end), 55)
    w.animationBlendMode.hideOn = hideUnless(hasBlendMode)
    w.animationBlendMode.tooltip = L["How the effect's colour mixes with what is behind it. Add brightens whatever it crosses, so a red effect reads orange over a yellow border — it is what makes a glow glow. Blend draws the colour exactly as picked. Default keeps this effect's original look."]









    local hideIntroGet = opts.introInert and function() return true end or nil
    w.animationHideIntro = group:AddWidget(GUI:CreateCheckbox(parent, L["Hide Intro Flash"],
        dbTable, aKey("ProcStart"), fullUpdate, hideIntroGet), 30)
    w.animationHideIntro.hideOn = hideUnless({ DF_FLASH = 1, DF_PROC = 1 })
    w.animationHideIntro.tooltip = L["These effects open with a one-off burst before settling into their loop. Turn this on to skip the burst and go straight to the loop."]









    if opts.introInert then
        w.animationHideIntro.disableOn = function() return true end
        w.animationHideIntro:SetEnabled(false)
        w.animationHideIntro.tooltip = L["Aura icons can't play the intro flash, so the effect always starts on its loop. Only the frame-level border can show the intro."]
    end

    w.animationCornerLength = group:AddWidget(GUI:CreateSlider(parent, L["Corner Length"],
        2, 40, 1, dbTable, aKey("CornerLength"),
        fullUpdate, lightUpdate, true), 55)
    w.animationCornerLength.hideOn = hideUnless(cornersOnly)
    w.animationCornerLength.tooltip = L["How far the effect runs along each edge from the corner before stopping. Small values leave four short brackets instead of a full outline."]

    return w
end















local function BuildBorderShadowWidgets(group, dbTable, prefix, opts, hideOff)
    local parent        = opts.parent
    local fullUpdate    = opts.fullUpdate or function() end
    local lightUpdate   = opts.lightUpdate
    local refreshStates = opts.refreshStates

    local function key(suffix) return prefix .. suffix end
    local shadowOnKey = key("BorderShadowEnabled")
    local w = {}





    if not opts.noEnableToggle then
        w.shadowEnabled = group:AddWidget(GUI:CreateCheckbox(parent, L["Border Shadow"], dbTable, shadowOnKey, function()
            if refreshStates then refreshStates() end
            fullUpdate()
        end), 30)
        w.shadowEnabled.hideOn = hideOff
    end



    local function shadowOff() return dbTable[shadowOnKey] == false end

    w.shadowColor = group:AddWidget(GUI:CreateColorPicker(parent, L["Shadow Color"],
        dbTable, key("BorderShadowColor"), true, fullUpdate), 35)
    w.shadowColor.hideOn = hideOff
    w.shadowColor.disableOn = shadowOff
    w.shadowSize = group:AddWidget(GUI:CreateSlider(parent, L["Shadow Size"], 0, 10, 1,
        dbTable, key("BorderShadowSize"), fullUpdate, lightUpdate, true), 55)
    w.shadowSize.hideOn = hideOff
    w.shadowSize.disableOn = shadowOff
    w.shadowOffsetX = group:AddWidget(GUI:CreateSlider(parent, L["Shadow Offset X"], -10, 10, 1,
        dbTable, key("BorderShadowOffsetX"), fullUpdate, lightUpdate, true), 55)
    w.shadowOffsetX.hideOn = hideOff
    w.shadowOffsetX.disableOn = shadowOff
    w.shadowOffsetY = group:AddWidget(GUI:CreateSlider(parent, L["Shadow Offset Y"], -10, 10, 1,
        dbTable, key("BorderShadowOffsetY"), fullUpdate, lightUpdate, true), 55)
    w.shadowOffsetY.hideOn = hideOff
    w.shadowOffsetY.disableOn = shadowOff

    return w
end














function GUI:BorderStyleOptions(includeGradient)
    local L = DF.L
    if includeGradient then
        return { SOLID = L["Solid"], GRADIENT = L["Gradient"], TEXTURE = L["Texture"],
                 _order = { "SOLID", "GRADIENT", "TEXTURE" } }
    end
    return { SOLID = L["Solid"], TEXTURE = L["Texture"], _order = { "SOLID", "TEXTURE" } }
end






function GUI:SeedBorderTexture(dbTable, prefix)
    if type(dbTable) ~= "table" or type(prefix) ~= "string" then return end
    if dbTable[prefix .. "BorderStyle"] ~= "TEXTURE" then return end
    local list = DF.GetBorderList and DF:GetBorderList() or nil











    local first = list and next(list)
    local t = dbTable[prefix .. "BorderTexture"]
    if first and (not t or t == "" or t == "SOLID" or not list[t]) then
        dbTable[prefix .. "BorderTexture"] = first
    end
end

function GUI:CreateBorderControls(group, dbTable, prefix, opts)
    opts = opts or {}
    local parent       = opts.parent
    local include      = opts.include or {}
    local fullUpdate   = opts.fullUpdate or function() end
    local lightUpdate  = opts.lightUpdate
    local lightColors  = opts.lightColors
    local refreshStates = opts.refreshStates
    local hideWhen     = opts.hideWhen
    local disableWhen  = opts.disableWhen

    local sizeMin, sizeMax, sizeStep = opts.sizeMin or 0, opts.sizeMax or 8, opts.sizeStep or 1
    local offMin, offMax, offStep    = opts.offsetMin or -50, opts.offsetMax or 50, opts.offsetStep or 1

    local function key(suffix) return prefix .. suffix end
    local showKey = key("ShowBorder")











    local function hideShow() return hideWhen and hideWhen(dbTable) or false end



    local function hideOff()  return hideShow() end
    local function borderOff() return dbTable[showKey] == false end

    local w = {}






    if not opts.noShowToggle then
        w.show = group:AddWidget(GUI:CreateCheckbox(parent, L["Show Border"], dbTable, showKey, function()
            if refreshStates then refreshStates() end
            fullUpdate()
        end), 30)
        w.show.hideOn = hideShow
    end




    w.size = group:AddWidget(GUI:CreateSlider(parent, L["Border Thickness"], sizeMin, sizeMax, sizeStep,
        dbTable, key("BorderSize"), fullUpdate, lightUpdate, true), 55)
    w.size.hideOn = hideOff

    local styleOptions = GUI:BorderStyleOptions(include.gradient)
    w.style = group:AddWidget(GUI:CreateDropdown(parent, L["Border Style"],
        styleOptions, dbTable, key("BorderStyle"), function()
            GUI:SeedBorderTexture(dbTable, prefix)
            if refreshStates then refreshStates() end
            fullUpdate()
        end), 55)
    w.style.hideOn = hideOff






    local function isGradient() return dbTable[key("BorderStyle")] == "GRADIENT" end

    w.texture = group:AddWidget(GUI:CreateDropdown(parent, L["Border Texture"],
        DF:GetBorderList(), dbTable, key("BorderTexture"), fullUpdate), 55)
    w.texture.hideOn = function()
        return hideOff() or dbTable[key("BorderStyle")] ~= "TEXTURE"
    end








    if include.gradient then
        local function gradHide() return hideOff() or not isGradient() end

        w.gradientStart = group:AddWidget(GUI:CreateColorPicker(parent, L["Gradient Start Color"],
            dbTable, key("BorderGradientStartColor"), true, fullUpdate), 35)
        w.gradientStart.hideOn = gradHide
        w.gradientEnd = group:AddWidget(GUI:CreateColorPicker(parent, L["Gradient End Color"],
            dbTable, key("BorderGradientEndColor"), true, fullUpdate), 35)
        w.gradientEnd.hideOn = gradHide
        w.gradientDirection = group:AddWidget(GUI:CreateDropdown(parent, L["Gradient Direction"],
            { HORIZONTAL = L["Horizontal"], VERTICAL = L["Vertical"] },
            dbTable, key("BorderGradientDirection"), fullUpdate), 55)
        w.gradientDirection.hideOn = gradHide
    end







    local sourceKey = key("BorderColorSource")
    local hasSourceDropdown = include.classColor or include.roleColor
    if hasSourceDropdown then
        local sourceOptions = { STATIC = L["Static"], _order = { "STATIC" } }
        if include.classColor then
            sourceOptions.CLASS = L["Class"]
            sourceOptions._order[#sourceOptions._order + 1] = "CLASS"
        end
        if include.roleColor then
            sourceOptions.ROLE = L["Role"]
            sourceOptions._order[#sourceOptions._order + 1] = "ROLE"
        end

        if dbTable[sourceKey] == nil then
            if dbTable[key("BorderUseClassColor")]     then dbTable[sourceKey] = "CLASS"
            elseif dbTable[key("BorderUseRoleColor")]  then dbTable[sourceKey] = "ROLE"
            else                                            dbTable[sourceKey] = "STATIC" end
        end
        w.colorSource = group:AddWidget(GUI:CreateDropdown(parent, L["Border Color Source"],
            sourceOptions, dbTable, sourceKey, function()
                if refreshStates then refreshStates() end
                fullUpdate()
            end), 55)
        w.colorSource.hideOn = function() return hideOff() or isGradient() end
        w.colorSource.tooltip = L["Where the border colour comes from. Static uses the colour below; Class and Role read it from the unit, so the border tells you who you are looking at without reading the name."]
    end




    w.color = group:AddWidget(GUI:CreateColorPicker(parent, L["Border Color"], dbTable, key("BorderColor"),
        true, fullUpdate, lightColors, lightColors ~= nil), 35)
    w.color.hideOn = function()
        if hideOff() or isGradient() then return true end
        if hasSourceDropdown then
            local src = dbTable[sourceKey] or "STATIC"
            return src ~= "STATIC"
        end
        return false
    end








    if include.alpha then



        local c = dbTable[key("BorderColor")]
        if type(c) ~= "table" then
            c = { r = 0, g = 0, b = 0, a = 1 }
            dbTable[key("BorderColor")] = c
        end
        if c.a == nil then c.a = 1 end







        w.alpha = group:AddWidget(GUI:CreateSlider(parent, L["Border Alpha"], 0, 1, 0.05,
            nil, nil, fullUpdate, lightColors or lightUpdate, true,
            function()
                local bc = dbTable[key("BorderColor")]
                return (bc and bc.a) or 1
            end,
            function(v)
                local bc = dbTable[key("BorderColor")]
                if bc then bc.a = v end
            end), 55)
        w.alpha.hideOn = function() return hideOff() or isGradient() end
    end

    if include.inset then
        w.inset = group:AddWidget(GUI:CreateSlider(parent, L["Border Inset"], -20, 20, 1,
            dbTable, key("BorderInset"), fullUpdate, lightUpdate, true), 55)
        w.inset.hideOn = hideOff



        w.inset.tooltip = L["Pulls the border inward (positive) or pushes it outward (negative) from the edge. Thickness is how heavy the line is, Inset is how far in it sits, Offset slides the whole border sideways."]
    end

    if include.offset then
        w.offsetX = group:AddWidget(GUI:CreateSlider(parent, L["Border Offset X"], offMin, offMax, offStep,
            dbTable, key("BorderOffsetX"), fullUpdate, lightUpdate, true), 55)
        w.offsetX.hideOn = hideOff
        w.offsetY = group:AddWidget(GUI:CreateSlider(parent, L["Border Offset Y"], offMin, offMax, offStep,
            dbTable, key("BorderOffsetY"), fullUpdate, lightUpdate, true), 55)
        w.offsetY.hideOn = hideOff





    end

    if include.blendMode then
        w.blendMode = group:AddWidget(GUI:CreateDropdown(parent, L["Border Blend Mode"],
            { BLEND = L["Blend"], ADD = L["Add"], MOD = L["Modulate"], DISABLE = L["Disable"] },
            dbTable, key("BorderBlendMode"), fullUpdate), 55)
        w.blendMode.hideOn = hideOff
        w.blendMode.tooltip = L["How the border colour mixes with whatever is behind it. Blend is normal. Add brightens and is what makes a colour glow. Modulate darkens. Disable ignores opacity entirely and draws the colour flat."]
    end





    if include.shadow then
        local sw = BuildBorderShadowWidgets(group, dbTable, prefix, opts, hideOff)
        for k, v in pairs(sw) do w[k] = v end
    end








    if include.animate then
        local aw = GUI:CreateAnimationControls(group, dbTable, key("BorderAnimation"), {
            parent       = parent,
            fullUpdate   = fullUpdate,
            lightUpdate  = lightUpdate,
            lightColors  = lightColors,
            typeLabel    = L["Border Animation"],



            excludeTypes = opts.animExcludeTypes,


            introInert   = opts.animIntroInert,
            hideExtra    = hideOff,
            onTypeChange = function()
                if refreshStates then refreshStates() end
                fullUpdate()
            end,
        })
        for k, v in pairs(aw) do w[k] = v end
    end










































    for k, widget in pairs(w) do
        if type(widget) == "table" and widget.SetEnabled then
            local prev = widget.disableOn
            local isShow = (k == "show")
            widget.disableOn = function(d)
                if disableWhen and disableWhen(dbTable) then return true end
                if not isShow and borderOff() then return true end
                return (prev and prev(d)) or false
            end
        end
    end

    return w
end












function GUI:CreateBorderShadowControls(group, dbTable, prefix, opts)
    opts = opts or {}
    local hideWhen    = opts.hideWhen
    local disableWhen = opts.disableWhen



    local function hideOff() return hideWhen and hideWhen(dbTable) or false end

    local w = BuildBorderShadowWidgets(group, dbTable, prefix, opts, hideOff)



    for _, widget in pairs(w) do
        if type(widget) == "table" and widget.SetEnabled then
            local prev = widget.disableOn
            widget.disableOn = function(d)
                if disableWhen and disableWhen(dbTable) then return true end
                return (prev and prev(d)) or false
            end
        end
    end

    return w
end

function GUI:CreateTextControls(group, dbTable, prefix, opts)
    opts = opts or {}
    local parent   = opts.parent
    local include  = opts.include or {}
    local onChange = opts.onChange
    local onDrag   = opts.onDrag or onChange
    local L = DF.L

    local scaleMin, scaleMax, scaleStep = opts.scaleMin or 0.5, opts.scaleMax or 2.0, opts.scaleStep or 0.05
    local offMin, offMax = opts.offsetMin or -150, opts.offsetMax or 150

    local function key(suffix) return prefix .. suffix end
    local widgets = {}


    local function gate(w)
        if opts.disableOn then
            local prev = w.disableOn
            w.disableOn = function(d) return (opts.disableOn(d) or (prev and prev(d))) and true or false end
        end
        if opts.hideOn then w.hideOn = opts.hideOn end
        return w
    end

    widgets.font = gate(group:AddWidget(GUI:CreateFontDropdown(parent, L["Font"], dbTable, key("Font"), onChange), 55))
    widgets.scale = gate(group:AddWidget(GUI:CreateSlider(parent, L["Scale"], scaleMin, scaleMax, scaleStep, dbTable, key("Scale"), nil, onDrag, true), 55))
    widgets.outline = gate(group:AddWidget(GUI:CreateOutlineDropdown(parent, L["Outline"], dbTable, key("Outline"), onChange), 55))
    widgets.shadow = gate(group:AddWidget(GUI:CreateShadowCheckbox(parent, L["Shadow"], dbTable, key("Outline"), onChange), 30))

    if include.color then
        widgets.color = gate(group:AddWidget(GUI:CreateColorPicker(parent, opts.colorLabel or L["Text Color"], dbTable, key("Color"), false, onChange, onDrag, true), 35))
        if opts.colorDisableOn then
            local prev = widgets.color.disableOn
            widgets.color.disableOn = function(d) return (opts.colorDisableOn(d) or (prev and prev(d))) and true or false end
        end
    end

    if include.anchor ~= false then
        local anchorOptions = {
            CENTER = L["Center"], TOP = L["Top"], BOTTOM = L["Bottom"], LEFT = L["Left"], RIGHT = L["Right"],
            TOPLEFT = L["Top Left"], TOPRIGHT = L["Top Right"], BOTTOMLEFT = L["Bottom Left"], BOTTOMRIGHT = L["Bottom Right"],
        }
        widgets.anchor = gate(group:AddWidget(GUI:CreateDropdown(parent, L["Anchor"], anchorOptions, dbTable, key("Anchor"), onChange), 55))


        widgets.anchor.tooltip = L["Which part of the element the text is pinned to. Offset X and Y then nudge it from there."]
    end

    if include.offsets ~= false then
        widgets.offsetX = gate(group:AddWidget(GUI:CreateSlider(parent, L["Offset X"], offMin, offMax, 1, dbTable, key("X"), nil, onDrag, true), 55))
        widgets.offsetY = gate(group:AddWidget(GUI:CreateSlider(parent, L["Offset Y"], offMin, offMax, 1, dbTable, key("Y"), nil, onDrag, true), 55))
    end





    if include.justify then
        local justifyHOptions = { [""] = L["Default"], LEFT = L["Left"], CENTER = L["Center"], RIGHT = L["Right"] }
        local justifyVOptions = { [""] = L["Default"], TOP = L["Top"], MIDDLE = L["Middle"], BOTTOM = L["Bottom"] }
        widgets.justifyH = gate(group:AddWidget(GUI:CreateDropdown(parent, L["Justify H"], justifyHOptions, dbTable, key("JustifyH"), onChange), 55))
        widgets.justifyH.tooltip = L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."]
        widgets.justifyV = gate(group:AddWidget(GUI:CreateDropdown(parent, L["Justify V"], justifyVOptions, dbTable, key("JustifyV"), onChange), 55))
        widgets.justifyV.tooltip = L["How the text sits inside its own box, once Anchor has decided where that box goes. Only visible on text wide enough to have slack — Anchor is what moves it around the element."]
    end

    return widgets
end

