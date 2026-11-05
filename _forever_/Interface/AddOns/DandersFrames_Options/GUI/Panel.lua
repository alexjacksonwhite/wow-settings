








local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L
local S = GUI._state
local C_PANEL, C_ELEMENT, C_BORDER, C_ACCENT, C_RAID, C_HOVER, C_TEXT, C_TEXT_DIM =
      GUI.Colors.panel, GUI.Colors.element, GUI.Colors.border, GUI.Colors.accent, GUI.Colors.raid, GUI.Colors.hover, GUI.Colors.text, GUI.Colors.textDim


local C_BACKGROUND = GUI.Colors.background




local C_CLICKS = { r = 0.2, g = 0.8, b = 0.4 }

local C_GLOBAL = GUI.GlobalAccent
local ResolveRowHeight = GUI.ResolveRowHeight
local GetThemeColor = GUI.GetThemeColor
local SnapLen = GUI.SnapLen
local SnapLenUp = GUI.SnapLenUp
local CreateElementBackdrop = GUI._priv.CreateElementBackdrop
local CreatePanelBackdrop = GUI._priv.CreatePanelBackdrop
local StyleScrollBar = GUI.StyleScrollBar
local RefreshAllOverrideIndicators = GUI.RefreshAllOverrideIndicators























local PageBox = {
    windowPad = 12,
    navGap    = 8,
    inset     = 8,
    gutter    = GUI.Scroll.gutter,
}
GUI.PageBox = PageBox


local SettingsBox = GUI.SettingsBox





function GUI.PageChildWidth(contentWidth)
    return (contentWidth or 0) - PageBox.inset - PageBox.gutter
end












function GUI.UsesTwoColumns()
    local contentWidth = GUI.contentFrame and GUI.contentFrame:GetWidth() or 540
    local childWidth = GUI.PageChildWidth(contentWidth)
    return contentWidth >= (GUI.SettingsBox.minCol * 2 + GUI.SettingsBox.colGutter)
       and (math.floor(contentWidth / 2) + GUI.SettingsBox.group) <= childWidth
end







function GUI.ColumnWidth()
    local usable = GUI.PageUsableWidth(GUI.PageChildWidth(
        GUI.contentFrame and GUI.contentFrame:GetWidth() or 0))
    return math.max(math.floor((usable - GUI.SettingsBox.colGutter) / 2),
                    GUI.SettingsBox.group)
end

function GUI.PageUsableWidth(childWidth)
    return (childWidth or 0) - 2 * SettingsBox.colMargin
end



function GUI.Column2X(contentWidth)
    return math.floor((contentWidth or 0) / 2)
end







function GUI.ColumnSplitX()
    if not GUI.UsesTwoColumns() then return nil end
    local contentWidth = GUI.contentFrame and GUI.contentFrame:GetWidth() or 540
    local col1Right = SettingsBox.colMargin + GUI.ColumnWidth()
    return (col1Right + GUI.Column2X(contentWidth)) / 2
end
























GUI._scaledSurfaces = GUI._scaledSurfaces or {}

function GUI:RegisterScaledSurface(f)
    if not f then return end
    for _, existing in ipairs(GUI._scaledSurfaces) do
        if existing == f then return end
    end
    GUI._scaledSurfaces[#GUI._scaledSurfaces + 1] = f



    local ws = DF.GetWindowState and DF:GetWindowState()
    f:SetScale((ws and ws.scale) or 1)
end


















local function ApplyGUIScale(frame, value, keepPlace)
    local cx, cy, ue
    if frame and keepPlace and frame.GetCenter then
        local fx, fy = frame:GetCenter()
        ue = UIParent:GetEffectiveScale()
        if fx and ue and ue > 0 then
            local fe = frame:GetEffectiveScale()

            cx, cy = fx * fe / ue, fy * fe / ue
        end
    end
    if frame then frame:SetScale(value) end
    if cx then
        local fe = frame:GetEffectiveScale()
        local ux, uy = UIParent:GetCenter()
        if fe and fe > 0 and ux then
            frame:ClearAllPoints()
            frame:SetPoint("CENTER", UIParent, "CENTER",
                           (cx - ux) * ue / fe, (cy - uy) * ue / fe)
        end
    end
    if DF.TestPanel then DF.TestPanel:SetScale(value) end
    local popup = _G and _G.DFPopupFrame
    if popup then popup:SetScale(value) end
    for _, f in ipairs(GUI._scaledSurfaces) do
        f:SetScale(value)
    end
    for _, fn in pairs(GUI._windowScaleListeners) do pcall(fn) end
end






GUI._windowScaleListeners = GUI._windowScaleListeners or setmetatable({}, { __mode = "k" })

function GUI.PreviewUnscale()
    local ws = DF.GetWindowState and DF:GetWindowState()
    local s = tonumber(ws and ws.scale) or 1
    return (s > 0) and (1 / s) or 1
end

function GUI.OnWindowScaleChanged(owner, fn)
    if owner and fn then GUI._windowScaleListeners[owner] = fn end
end















local function LayoutWidthFor(widget, usesTwoColumns, usableWidth)

    local indentOffset = 0
    if widget.indent then
        indentOffset = type(widget.indent) == "number" and widget.indent * 20 or 20
    end
    if widget.layoutCol == "both" then
        return usableWidth - indentOffset
    elseif indentOffset > 0 then

        return math.floor((usableWidth - SettingsBox.colGutter) / 2) - indentOffset
    elseif widget.layoutColFill then
        return usesTwoColumns and GUI.ColumnWidth() or usableWidth
    end
    return nil
end














local function PageRefreshStates(self)
    if not self.children then return end
    local db = DF.db[GUI.SelectedMode]
    if not db then return end





    local usesTwoColumns = GUI.UsesTwoColumns()
    local contentWidth = GUI.contentFrame and GUI.contentFrame:GetWidth() or 540
    local childWidth = GUI.PageChildWidth(contentWidth)







    local usableWidth = GUI.PageUsableWidth(childWidth)


    for _, widget in ipairs(self.children) do
        if widget.isSettingsGroup then


            local w = LayoutWidthFor(widget, usesTwoColumns, usableWidth)
            if w then widget:SetWidth(SnapLen(widget, w)) end

            widget:LayoutChildren()

            widget:RefreshChildStates()
        end
    end
    

    for _, widget in ipairs(self.children) do


        if widget.settingsGroup then

        elseif widget.isSettingsGroup then

            local shouldHide = false
            

            if widget.collapsibleSection and not widget.collapsibleSection.expanded then
                shouldHide = true
            end
            

            if not shouldHide and widget.hideOn then
                shouldHide = widget.hideOn(db)
            end
            
            if shouldHide then








                local wasShown = widget:IsShown()
                widget:Hide()
                if wasShown and GUI.NotifyLayoutHidden then
                    GUI:NotifyLayoutHidden(widget)
                end
            else
                widget:Show()
            end
        else

            if widget.disableOn then
                local shouldDisable = widget.disableOn(db)
                if widget.SetEnabled then
                    widget:SetEnabled(not shouldDisable)
                end
            end
            

            local shouldHide = false
            

            if widget.collapsibleSection and not widget.collapsibleSection.expanded then
                shouldHide = true
            end
            

            if not shouldHide and widget.hideOn then
                shouldHide = widget.hideOn(db)
            end
            
            if shouldHide then



                local wasShown = widget:IsShown()
                widget:Hide()
                if wasShown and GUI.NotifyLayoutHidden then
                    GUI:NotifyLayoutHidden(widget)
                end
            else
                widget:Show()

                if widget.refreshContent then
                    widget:refreshContent(db)
                end
            end
        end
    end
    



























    local bannerOffset = 0
    if DF.AutoProfilesUI and DF.AutoProfilesUI:IsEditing() then
        bannerOffset = 50
    end
    

    local x1, maxY = SettingsBox.colMargin, 0
    local col2X = usesTwoColumns and GUI.Column2X(contentWidth) or x1



    local y1, y2 = -5 - bannerOffset, -5 - bannerOffset
    

    for _, widget in ipairs(self.children) do
        if widget.rightAlign and widget:IsShown() then
            widget:ClearAllPoints()



            widget:SetPoint("TOPRIGHT", self.child, "TOPRIGHT",
                SnapLen(self.child, -10), SnapLen(self.child, -5 - bannerOffset))
        end
    end
    








    local RIGHT_ROW_PAD = 14
    local rightRowH = 0
    for _, widget in ipairs(self.children) do
        if widget.rightAlign and widget:IsShown() then
            rightRowH = math.max(rightRowH, widget:GetHeight() or 0)
        end
    end
    if rightRowH > 0 then


        local reserve = SnapLen(self.child, rightRowH + RIGHT_ROW_PAD)
        y1 = y1 - reserve
        y2 = y2 - reserve
    end
    
    for _, widget in ipairs(self.children) do

        if widget.settingsGroup then

        elseif widget.rightAlign then

        elseif widget.isSyncPoint then

            local syncY = math.min(y1, y2)
            y1 = syncY
            y2 = syncY
        elseif widget:IsShown() then

            local h = widget.layoutHeight or 0
            if widget.isSettingsGroup and widget.calculatedHeight then
                h = widget.calculatedHeight
            end
            
            widget:ClearAllPoints()


            if widget.text and widget.SetHeight and h > 0 then
                widget:SetHeight(h)
            end
            


            local indentOffset = 0
            if widget.indent then
                if type(widget.indent) == "number" then
                    indentOffset = widget.indent * 20
                else
                    indentOffset = 20
                end
            end
            





            local snapX = SnapLen(widget, x1 + indentOffset)

            if widget.layoutCol == "both" then
                local startY = math.min(y1, y2)
                widget:SetPoint("TOPLEFT", snapX, SnapLen(widget, startY))
                y1 = startY - h
                y2 = startY - h
            elseif widget.layoutCol == 2 and usesTwoColumns then
                widget:SetPoint("TOPLEFT", SnapLen(widget, col2X + indentOffset),
                                SnapLen(widget, y2))
                y2 = y2 - h
            else

                widget:SetPoint("TOPLEFT", snapX, SnapLen(widget, y1))
                y1 = y1 - h
            end
            local w = LayoutWidthFor(widget, usesTwoColumns, usableWidth)
            if w then widget:SetWidth(SnapLen(widget, w)) end
            
            local currentBottom = math.min(y1, y2)
            if math.abs(currentBottom) > maxY then maxY = math.abs(currentBottom) end
        end
    end
    local contentH = maxY + 40 + bannerOffset













    local footer
    for _, w in ipairs(self.children) do
        if w.isPageFooter and w:IsShown() then footer = w break end
    end






    if footer then
        local _, _, _, fx, fy = footer:GetPoint(1)
        self._footerFit = { footer = footer, flowH = contentH, x = fx, y = fy,
            x1 = x1, width = usableWidth }
        if not self._footerFitHooked then
            self._footerFitHooked = true
            self:HookScript("OnSizeChanged", function(page) GUI.FitPageFooter(page) end)
        end
    else
        self._footerFit = nil
    end
    self.child:SetHeight(contentH)
    if footer then GUI.FitPageFooter(self) end





    if self.child and GUI.contentFrame then
        self.child:SetWidth(GUI.PageChildWidth(GUI.contentFrame:GetWidth()))
    end
end
GUI.PageRefreshStates = PageRefreshStates








local designerPreviewW, designerPreviewProbe
function GUI.DesignerPreviewWidth()
    if designerPreviewW then return designerPreviewW end
    local probe = designerPreviewProbe
    if not probe then
        probe = UIParent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        probe:Hide()
        designerPreviewProbe = probe
    end
    local need = 300
    for _, row in ipairs({
        { L["Click"],       L["an indicator on the frame to expand its settings"] },
        { L["Drag"],        L["a placed indicator to reposition it on the frame"] },
        { L["Right-click"], L["a placed indicator to remove it from the frame"] },
    }) do
        probe:SetText(row[1])
        local badgeW = math.max((probe:GetStringWidth() or 0) + 10, 20)
        probe:SetText(row[2])
        local w = 8 + badgeW + 5 + math.ceil(probe:GetUnboundedStringWidth() or 0) + 8
        if w > need then need = w end
    end

    if need > 300 then designerPreviewW = need end
    return need
end





function GUI.PinChildToViewport(page)
    if not page or page._childPinned then return end
    page._childPinned = true
    page:HookScript("OnSizeChanged", function(p)
        if p.child then p.child:SetHeight(p:GetHeight()) end
    end)
end




function GUI.FitPageFooter(page)
    local fit = page and page._footerFit
    if not (fit and page.child) then return end
    local footer = fit.footer
    local viewH = page:GetHeight() or 0
    footer:ClearAllPoints()
    if viewH > fit.flowH then
        page.child:SetHeight(viewH)
        footer:SetPoint("BOTTOMLEFT", page.child, "BOTTOMLEFT",
            SnapLen(page.child, fit.x1), SnapLen(page.child, GUI.Space.footer))
        footer:SetWidth(SnapLen(footer, fit.width))
    else
        page.child:SetHeight(fit.flowH)
        footer:SetPoint("TOPLEFT", fit.x or 0, fit.y or 0)
    end
end

function DF:CreateGUI()
    if DF.GUIFrame then return end
    






















    local defaultWidth  = GUI.WindowDefaults.width
    local defaultHeight = GUI.WindowDefaults.height
    local minWidth, minHeight = 520, 400
    local maxWidth, maxHeight = 1200, 900
    


    local guiDb = DF:GetWindowState()
    local savedScale = guiDb.scale or 1.0
    local savedWidth = guiDb.width or defaultWidth
    local savedHeight = guiDb.height or defaultHeight
    

    local frame = CreateFrame("Frame", "DandersFramesGUI", UIParent)
    frame:SetSize(savedWidth, savedHeight)













    frame:SetClampedToScreen(true)

    if guiDb.point and guiDb.x then
        frame:SetPoint(guiDb.point, UIParent, guiDb.relPoint or "CENTER", guiDb.x, guiDb.y)
    else
        frame:SetPoint("CENTER")
    end
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:SetResizable(true)
    frame:SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)
    frame:EnableMouse(true)
    ApplyGUIScale(frame, savedScale)
















    local SURFACE = GUI:GetSurfaceStyle()
    if SURFACE then
        GUI:ApplyRoundedChrome(frame, {
            radius      = SURFACE.radius,
            borderWidth = SURFACE.borderWidth,
            fill        = { C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b,
                            C_BACKGROUND.a or 0.95 },
            border      = { 0, 0, 0, 1 },
        })
    else
        CreatePanelBackdrop(frame)
    end
    frame:Hide()
    DF.GUIFrame = frame
    GUI:AddFontRoot(frame)
















    frame:HookScript("OnShow", function(f)
        if GUI.AdoptPage and GUI.Pages and GUI.CurrentPageName then
            GUI:AdoptPage(GUI.Pages[GUI.CurrentPageName])
        end
        GUI.Fx.FadeIn(f, 0.3)
    end)
    

    tinsert(UISpecialFrames, "DandersFramesGUI")
    

    frame:SetScript("OnHide", function()
        local AutoProfilesUI = DF.AutoProfilesUI


        if AutoProfilesUI and AutoProfilesUI:IsEditing() and not DF._guiHiddenForMoverSession then
            AutoProfilesUI:ExitEditing(true)




            if GUI.InvalidateAllPages then GUI:InvalidateAllPages() end
        end







        if GUI.CloseAllPopoutRows then GUI:CloseAllPopoutRows("windowClosed") end






        if GUI.ScalePopout and not GUI.ScalePopout.closed then
            GUI.ScalePopout:Close("windowClosed")
        end






        if GUI.ParkPage and GUI.Pages and GUI.CurrentPageName then
            GUI:ParkPage(GUI.Pages[GUI.CurrentPageName])
        end



        if GUI._pageCover then GUI._pageCover:Hide() end
    end)
    


























    local function SaveWindowPos()
        frame:StopMovingOrSizing()

        local point, _, relPoint, x, y = frame:GetPoint()
        local ws = DF:GetWindowState()
        ws.point, ws.relPoint, ws.x, ws.y = point, relPoint, x, y
    end

    local titleBar = CreateFrame("Frame", nil, frame)
    titleBar:SetHeight(30)
    titleBar:SetPoint("TOPLEFT", 0, 0)



    titleBar:SetPoint("TOPRIGHT", 0, 0)
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
    titleBar:SetScript("OnDragStop", SaveWindowPos)
    titleBar:SetFrameStrata("FULLSCREEN_DIALOG")
    titleBar:SetFrameLevel(200)
    GUI.HeaderDeck1 = titleBar


















    local titleFill = frame:CreateTexture(nil, "ARTWORK", nil, 1)
    titleFill:SetPoint("TOPLEFT", titleBar, "TOPLEFT", 0, 0)
    titleFill:SetPoint("BOTTOMRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)
    titleFill:SetColorTexture(C_PANEL.r, C_PANEL.g, C_PANEL.b, GUI.PopoutTitle.fill)
    GUI.HeaderDeck1Fill = titleFill

    local titleSep = frame:CreateTexture(nil, "ARTWORK", nil, 2)
    titleSep:SetPoint("BOTTOMLEFT", titleBar, "BOTTOMLEFT", 0, 0)
    titleSep:SetPoint("BOTTOMRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)
    titleSep:SetHeight(1)
    titleSep:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, GUI.PopoutTitle.sepAlpha)
    GUI.HeaderDeck1Sep = titleSep

    if SURFACE then
        titleFill:Hide()
        GUI:ApplyRoundedStrip(frame, titleBar, SURFACE.radius,
            { C_PANEL.r, C_PANEL.g, C_PANEL.b, GUI.PopoutTitle.fill })
    end






    local title = titleBar:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    title:SetPoint("LEFT", 12, 0)
    title:SetText("DandersFrames")
    GUI.HeaderProductLabel = title
    local versionStr = DF.VERSION or "Unknown"
    local channelTags = { alpha = " |cffff8800alpha|r", beta = " |cffff8800beta|r" }
    local channelTag = channelTags[DF.RELEASE_CHANNEL] or ""
    local versionTag = titleBar:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    versionTag:SetPoint("LEFT", title, "RIGHT", 6, 0)
    versionTag:SetText(versionStr .. channelTag)
    versionTag:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    local c = GetThemeColor()
    title:SetTextColor(c.r, c.g, c.b)
    title.UpdateTheme = function()
        local nc = GetThemeColor()
        title:SetTextColor(nc.r, nc.g, nc.b)
    end


    local closeBtn = GUI:CreateCloseButton(frame, { size = 20, onClick = function()


        GUI.Fx.FadeOut(frame, 0.25, function() frame:Hide() end)
    end })



    closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -8, -5)
    closeBtn:SetFrameStrata("FULLSCREEN_DIALOG")
    closeBtn:SetFrameLevel(210)


    local infoBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
    infoBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -32, -5)
    infoBtn:SetFrameStrata("FULLSCREEN_DIALOG")
    infoBtn:SetFrameLevel(210)


    GUI:StyleButton(infoBtn, {
        width = 20, height = 20,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\notes.png", size = 16, color = C_TEXT_DIM },
    })
    infoBtn:HookScript("OnEnter", function(self)
        local tc = GetThemeColor()
        self.Icon:SetVertexColor(tc.r, tc.g, tc.b)
    end)
    infoBtn:HookScript("OnLeave", function(self)
        self.Icon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    end)












    GUI:InsetTitleButton(closeBtn, SURFACE and SURFACE.radius or nil)
    GUI:InsetTitleButton(infoBtn,  SURFACE and SURFACE.radius or nil)












    local OpenScalePopout
    local scaleBtn = GUI:CreateGlyphButton(frame, {
        texture  = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\open_in_full.png",
        width = 20, height = 20, iconSize = 15,
        color    = C_TEXT_DIM,
        tooltip  = { title = L["Scale"], lines = { L["Scale the settings window."] } },
        onClick  = function() OpenScalePopout() end,
    })
    scaleBtn:SetPoint("TOPRIGHT", infoBtn, "TOPLEFT", -4, 0)
    scaleBtn:SetFrameStrata("FULLSCREEN_DIALOG")
    scaleBtn:SetFrameLevel(210)
    GUI.ScaleButton = scaleBtn











    local function BuildProfileOptions()
        local order = {}
        local options = { _order = order }
        for _, name in ipairs(DF:GetProfiles()) do
            order[#order + 1] = name
            options[name] = { value = name, text = name }
        end
        return options
    end
    local profileChip = GUI:CreateDropdown(
        titleBar, "", BuildProfileOptions(),
        nil, nil, nil,
        function() return DF:GetCurrentProfile() end,
        function(name)
            if name == DF:GetCurrentProfile() then return end
            DF:SetProfile(name)

            if GUI.RefreshCurrentPageAfterFullRefresh then GUI.RefreshCurrentPageAfterFullRefresh() end
        end,
        { inline = true, optionsFunc = BuildProfileOptions, menuAlign = "RIGHT" }
    )
    profileChip:SetSize(126, 20)
    profileChip:SetPoint("TOPRIGHT", scaleBtn, "TOPLEFT", -8, 0)
    profileChip.openerTooltip = { title = L["Quick Switch Profile"] }
    GUI.ProfileChip = profileChip






    local profileOverrideStar = GUI:CreateOverrideMarker(titleBar, 12)
    profileOverrideStar:SetPoint("RIGHT", profileChip, "LEFT", -2, 0)
    profileOverrideStar.tooltipText = L["Set by the active auto layout"]




    local function UpdateProfileChip()





        if profileChip.UpdateText then profileChip:UpdateText() end
        local AP = DF.AutoProfilesUI
        local layout = AP and AP.IsLayoutActive and AP:IsLayoutActive()
            and AP.GetActiveLayoutName and AP:GetActiveLayoutName()
        if layout then
            profileOverrideStar.tooltipSubText = format(L["Layout: %s"], layout)
        end
        GUI:ShowLayoutOverrideMarker(profileOverrideStar, layout)
    end
    GUI.UpdateProfileChip = UpdateProfileChip




    versionTag:SetPoint("RIGHT", profileOverrideStar, "LEFT", -8, 0)
    versionTag:SetJustifyH("LEFT")
    versionTag:SetWordWrap(false)


    local changelogOverlay = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    changelogOverlay:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -30)
    changelogOverlay:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    changelogOverlay:SetFrameStrata("FULLSCREEN_DIALOG")
    changelogOverlay:SetFrameLevel(300)
    CreatePanelBackdrop(changelogOverlay)
    changelogOverlay:Hide()
    GUI.changelogOverlay = changelogOverlay


    local changelogHeader = CreateFrame("Frame", nil, changelogOverlay)
    changelogHeader:SetPoint("TOPLEFT", 8, -8)
    changelogHeader:SetPoint("TOPRIGHT", -8, -8)
    changelogHeader:SetHeight(24)

    local changelogTitle = changelogHeader:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    changelogTitle:SetPoint("LEFT", 4, 0)
    changelogTitle:SetText(L["Changelog"] .. " — " .. versionStr)
    changelogTitle:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)

    local backBtn = CreateFrame("Button", nil, changelogHeader, "BackdropTemplate")
    backBtn:SetPoint("RIGHT", 0, 0)
    GUI:StyleButton(backBtn, { width = 60, height = 22, text = L["Close"] })
    backBtn:SetScript("OnClick", function() changelogOverlay:Hide() end)

















    local CL_INITIAL_VERSIONS = 5
    local CL_BATCH_VERSIONS   = 5


    local function ParseChangelog(text)
        local versions = {}
        if not text or text == "" then return versions end
        local cur, sec
        for line in text:gmatch("[^\n]*") do
            local v = line:match("^##%s+%[?([^%]]+)%]?%s*$")
            if v then
                cur = { version = v, sections = {} }
                versions[#versions + 1] = cur
                sec = nil
            elseif cur then
                local h = line:match("^###%s+(.-)%s*$")
                if h then
                    sec = { name = h, entries = {} }
                    cur.sections[#cur.sections + 1] = sec
                else
                    local body = line:match("^[%*%-]%s+(.-)%s*$")
                    if body and body ~= "" then
                        if not sec then
                            sec = { name = "", entries = {} }
                            cur.sections[#cur.sections + 1] = sec
                        end
                        local category, rest = body:match("^%(([^%)]+)%)%s*(.*)$")
                        if not category then category, rest = nil, body end



                        local author = rest:match("%(by%s+([^%)]+)%)%s*$")
                        rest = rest:gsub("%s*%(by%s+[^%)]+%)%s*$", "")
                        sec.entries[#sec.entries + 1] = { category = category, text = rest, author = author }
                    end
                end
            end
        end
        return versions
    end









    local CL_NAV = {
        auradesigner = "auras_auradesigner",
        auras = "auras_buffs", buffs = "auras_buffs", buffbar = "auras_buffs",
        buffsdebuffs = "auras_buffs", buffsanddebuffs = "auras_buffs",
        debuffs = "auras_debuffs", debuffbar = "auras_debuffs",
        defensiveicons = "auras_defensiveicon", defensiveicon = "auras_defensiveicon",
        dispelhighlight = "auras_dispel", dispel = "auras_dispel",
        filterdesigner = "auras_filterdesigner", filters = "auras_filterdesigner",
        missingbuffs = "auras_missingbuffs",
        bars = "bars_health", healthbar = "bars_health", healthbars = "bars_health",
        absorbs = "bars_absorb", absorb = "bars_absorb",
        healprediction = "bars_healpred", resourcebar = "bars_resource", powerbar = "bars_resource",
        pinnedframes = "general_pinnedframes", friendlybossnpcframes = "general_pinnedframes",
        petframes = "display_pets", pets = "display_pets",
        fonts = "general_fonts", globalfonts = "general_fonts",
        nicknames = "general_nicknames", sorting = "general_sorting",
        frames = "general_frame", layout = "general_frame", raidframes = "general_frame",
        partyframes = "general_frame", frameborder = "general_frame",
        settings = "general_settings", general = "general_settings",
        integrations = "general_integrations",
        indicators = "indicators_icons", icons = "indicators_icons", statusicons = "indicators_icons",
        highlights = "indicators_highlights", targetedspells = "indicators_personal_targeted",
        textdesigner = "text_designer", text = "text_designer",
        range = "display_fading", fading = "display_fading", classcolors = "display_classcolors",
        tooltips = "display_tooltips", visibility = "display_visibility",
        profiles = "profiles_manage", importexport = "profiles_importexport",
        debug = "debug_console", wizards = "wizards",
        clickcasting = "clicks",
    }
    local function navTargetFor(category)
        if type(category) ~= "string" then return nil end
        return CL_NAV[(category:lower():gsub("[^%w]", ""))]
    end
    local function navigateTo(target)
        if not target then return end
        changelogOverlay:Hide()
        if target == "clicks" then
            if GUI.ClicksButton then GUI.ClicksButton:Click() end
            return
        end


        if GUI.SelectedMode == "clicks" and GUI.PartyButton then GUI.PartyButton:Click() end
        C_Timer.After(0, function()
            if GUI.LinkToSetting then GUI:LinkToSetting({ page = target, flash = false }) end
        end)
    end


    local clScroll = CreateFrame("ScrollFrame", nil, changelogOverlay, "ScrollFrameTemplate")
    clScroll:SetPoint("TOPLEFT", 8, -38)
    clScroll:SetPoint("BOTTOMRIGHT", -26, 8)
    StyleScrollBar(clScroll)
    local clChild = CreateFrame("Frame", nil, clScroll)
    clChild:SetWidth(100)
    clScroll:SetScrollChild(clChild)



    local clPool, clUsed = {}, {}
    local function acquire(kind)
        local p = clPool[kind]; if not p then p = {}; clPool[kind] = p end
        local u = clUsed[kind] or 0; u = u + 1; clUsed[kind] = u
        local obj = p[u]
        if not obj then
            if kind == "fs" then
                obj = clChild:CreateFontString(nil, "OVERLAY")
            elseif kind == "tex" then
                obj = clChild:CreateTexture(nil, "ARTWORK")
            elseif kind == "card" then







                obj = CreateFrame("Button", nil, clChild)


                obj.fill = obj:CreateTexture(nil, "BACKGROUND")
                obj.fill:SetAllPoints()
                obj.fill:SetColorTexture(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.35)
                obj.rail = obj:CreateTexture(nil, "ARTWORK")
                obj.rail:SetPoint("TOPLEFT", 0, 0)
                obj.rail:SetPoint("BOTTOMLEFT", 0, 0)
                obj.rail:SetWidth(3)
                obj.star = obj:CreateTexture(nil, "OVERLAY")
                obj.star:SetSize(14, 14)
                obj.star:SetPoint("TOPLEFT", 10, -9)
                obj.star:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\star.png")
                obj.chev = obj:CreateTexture(nil, "OVERLAY")
                obj.chev:SetSize(14, 14)
                obj.chev:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
                obj.title = obj:CreateFontString(nil, "OVERLAY")
                obj.body  = obj:CreateFontString(nil, "OVERLAY")
                obj.by    = obj:CreateFontString(nil, "OVERLAY")
                obj:SetScript("OnEnter", function(self)
                    if not self.navTarget then return end
                    local c = self.railColor
                    self.fill:SetColorTexture(C_HOVER.r, C_HOVER.g, C_HOVER.b, 0.55)
                    self.rail:SetColorTexture(c.r, c.g, c.b, 1)
                    self.chev:SetVertexColor(c.r, c.g, c.b, 1)
                    self.title:SetTextColor(c.r, c.g, c.b, 1)
                end)
                obj:SetScript("OnLeave", function(self)
                    if not self.navTarget then return end
                    local c = self.railColor
                    self.fill:SetColorTexture(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.35)
                    self.rail:SetColorTexture(c.r, c.g, c.b, 0.7)
                    self.chev:SetVertexColor(c.r, c.g, c.b, 0.6)
                    self.title:SetTextColor(c.r, c.g, c.b, 0.9)
                end)
                obj:SetScript("OnClick", function(self) navigateTo(self.navTarget) end)
            elseif kind == "sep" then
                obj = GUI:CreateSeparator(clChild, { width = 100, alpha = 0.10 })
            elseif kind == "band" then



                obj = CreateFrame("Frame", nil, clChild)
                obj.fill = obj:CreateTexture(nil, "BACKGROUND")
                obj.fill:SetAllPoints()
                obj.line = obj:CreateTexture(nil, "ARTWORK")
                obj.line:SetPoint("BOTTOMLEFT", 0, 0)
                obj.line:SetPoint("BOTTOMRIGHT", 0, 0)
                obj.line:SetHeight(2)
                obj.text = obj:CreateFontString(nil, "OVERLAY")
                obj.text:SetPoint("LEFT", 12, 1)
                obj.text:SetJustifyH("LEFT")
            end
            p[u] = obj
        end
        obj:ClearAllPoints()


        if kind == "fs" then obj:SetWidth(0); obj:SetHeight(0); obj:SetSpacing(0) end
        obj:Show()
        return obj
    end
    local function releaseAll()
        for kind, p in pairs(clPool) do
            for i = 1, #p do p[i]:Hide(); p[i]:ClearAllPoints() end
            clUsed[kind] = 0
        end
    end


    local function sectionLabel(name)
        local key = name and L[name]
        return (type(key) == "string" and key ~= name and key) or name or ""
    end

    local clParsed, clShown, clBuiltWidth = nil, CL_INITIAL_VERSIONS, nil
    local clMoreBtn

    local function BuildChangelog()
        clParsed = clParsed or ParseChangelog(DF.CHANGELOG_TEXT)
        releaseAll()
        local tc = GetThemeColor()
        local W = math.floor(clScroll:GetWidth())
        if W < 100 then W = 400 end
        clChild:SetWidth(W)
        clBuiltWidth = W
        local PAD = 6
        local innerW = W - PAD * 2
        local y = -4

        if #clParsed == 0 then
            local fs = acquire("fs")
            GUI:SetSettingsFont(fs, 11, "")
            fs:SetPoint("TOPLEFT", PAD, y)
            fs:SetText(L["No changelog available."])
            fs:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            clChild:SetHeight(40)
            if clMoreBtn then clMoreBtn:Hide() end
            return
        end

        for vi = 1, math.min(#clParsed, clShown) do
            local ver = clParsed[vi]


            if vi > 1 then y = y - 18 end
            local band = acquire("band")
            local bandH = vi == 1 and 34 or 30
            band:SetPoint("TOPLEFT", PAD, y)
            band:SetSize(innerW, bandH)
            band.fill:SetColorTexture(tc.r, tc.g, tc.b, 0.12)
            band.line:SetColorTexture(tc.r, tc.g, tc.b, 0.85)
            GUI:SetSettingsFont(band.text, vi == 1 and 17 or 15, "")
            band.text:SetText(ver.version)
            band.text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 1)
            y = y - bandH - 14

            for _, sec in ipairs(ver.sections) do
                if #sec.entries > 0 then



                    if sec.name ~= "" then
                        local lab = acquire("fs")
                        GUI:SetSettingsFont(lab, 13, "")
                        lab:SetPoint("TOPLEFT", PAD, y)
                        lab:SetText(sectionLabel(sec.name):upper())
                        lab:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 0.95)
                        y = y - 20
                        local ssep = acquire("sep")
                        ssep:SetWidth(innerW)
                        ssep:SetPoint("TOPLEFT", PAD, y)
                        y = y - 12
                    end
                    local isFeatures = sec.name:lower():find("feature", 1, true) ~= nil
                    if isFeatures then


                        local RAIL_X = 32
                        local TOP_PAD, BOT_PAD = 9, 9
                        local dimRail = { r = C_TEXT_DIM.r, g = C_TEXT_DIM.g, b = C_TEXT_DIM.b }
                        for _, e in ipairs(sec.entries) do
                            local co = acquire("card")
                            co:SetPoint("TOPLEFT", PAD, y)
                            co:SetWidth(innerW)
                            local target = navTargetFor(e.category)
                            co.navTarget = target
                            co:EnableMouse(target ~= nil)
                            local rc = target and tc or dimRail
                            co.railColor = rc
                            co.fill:SetColorTexture(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.35)
                            co.rail:SetColorTexture(rc.r, rc.g, rc.b, target and 0.7 or 0.45)
                            co.star:SetVertexColor(tc.r, tc.g, tc.b, 0.95)

                            GUI:SetSettingsFont(co.title, 11, "")
                            co.title:ClearAllPoints()
                            co.title:SetPoint("TOPLEFT", RAIL_X, -TOP_PAD)
                            co.title:SetWidth(innerW - RAIL_X - 30)
                            co.title:SetJustifyH("LEFT")
                            co.title:SetWordWrap(false)
                            co.title:SetText((e.category or L["New Feature"]):upper())
                            co.title:SetTextColor(rc.r, rc.g, rc.b, target and 0.9 or 0.85)
                            co.chev:ClearAllPoints()
                            co.chev:SetPoint("TOPRIGHT", -8, -TOP_PAD + 1)
                            co.chev:SetVertexColor(rc.r, rc.g, rc.b, 0.6)
                            co.chev:SetShown(target ~= nil)






                            GUI:SetSettingsFont(co.body, 11, "")
                            co.body:ClearAllPoints()
                            co.body:SetPoint("TOPLEFT", co.title, "BOTTOMLEFT", 0, -5)
                            co.body:SetWidth(innerW - RAIL_X - 14)
                            co.body:SetJustifyH("LEFT")
                            co.body:SetJustifyV("TOP")
                            co.body:SetWordWrap(true)
                            co.body:SetNonSpaceWrap(false)
                            co.body:SetSpacing(2)
                            local by = e.author and format("  |cff%02x%02x%02x%s|r",
                                C_TEXT_DIM.r * 255, C_TEXT_DIM.g * 255, C_TEXT_DIM.b * 255, e.author) or ""
                            co.body:SetText(e.text .. by)
                            co.body:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 0.82)
                            co.by:Hide()
                            local bh = math.ceil(co.body:GetStringHeight() or 14)
                            local h = TOP_PAD + 14 + 5 + bh + BOT_PAD
                            co:SetHeight(h)
                            y = y - h - 10
                        end
                        y = y - 4
                    else





                        local ordered = {}
                        for i, e in ipairs(sec.entries) do ordered[i] = { e = e, i = i } end
                        table.sort(ordered, function(a, b)
                            local ac, bc = a.e.category or "\255", b.e.category or "\255"
                            if ac ~= bc then return ac < bc end
                            return a.i < b.i
                        end)
                        local dimHex = format("%02x%02x%02x",
                            C_TEXT_DIM.r * 255, C_TEXT_DIM.g * 255, C_TEXT_DIM.b * 255)
                        local lastCat = false
                        for _, o in ipairs(ordered) do
                            local e = o.e
                            local cat = e.category
                            if cat ~= lastCat then
                                if lastCat ~= false then y = y - 6 end
                                lastCat = cat
                                if cat then
                                    local sub = acquire("fs")
                                    GUI:SetSettingsFont(sub, 10, "")
                                    sub:SetPoint("TOPLEFT", PAD + 2, y)
                                    sub:SetWidth(innerW - 2)
                                    sub:SetJustifyH("LEFT")
                                    sub:SetWordWrap(false)
                                    sub:SetText(cat:upper())
                                    sub:SetTextColor(tc.r, tc.g, tc.b, 0.9)
                                    y = y - 17
                                end
                            end
                            local dot = acquire("tex")
                            dot:SetColorTexture(tc.r, tc.g, tc.b, 0.55)
                            dot:SetSize(4, 4)
                            dot:SetPoint("TOPLEFT", PAD + 8, y - 6)
                            local fs = acquire("fs")
                            GUI:SetSettingsFont(fs, 11, "")
                            fs:SetPoint("TOPLEFT", PAD + 20, y)
                            fs:SetWidth(innerW - 20)
                            fs:SetJustifyH("LEFT")
                            fs:SetJustifyV("TOP")
                            fs:SetWordWrap(true)
                            fs:SetNonSpaceWrap(false)
                            fs:SetSpacing(2)
                            local by = e.author and format("  |cff%s%s|r", dimHex, e.author) or ""
                            fs:SetText(e.text .. by)
                            fs:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 0.75)
                            local h = math.ceil(fs:GetStringHeight() or 14)
                            y = y - h - 9
                        end
                        y = y - 8
                    end
                end
            end
            y = y - 14
        end


        if #clParsed > clShown then
            if not clMoreBtn then
                clMoreBtn = CreateFrame("Button", nil, clChild, "BackdropTemplate")
                GUI:StyleButton(clMoreBtn, { width = 160, height = 22, text = L["Show older releases"] })
                clMoreBtn:SetScript("OnClick", function()
                    clShown = clShown + CL_BATCH_VERSIONS
                    BuildChangelog()
                end)
            end
            clMoreBtn:ClearAllPoints()
            clMoreBtn:SetPoint("TOP", clChild, "TOP", 0, y)
            clMoreBtn:Show()
            y = y - 30
        elseif clMoreBtn then
            clMoreBtn:Hide()
        end

        clChild:SetHeight(-y + 8)
        clScroll:SetVerticalScroll(0)
    end


    function GUI:ShowChangelog()
        clShown = CL_INITIAL_VERSIONS


        changelogOverlay:Show()
        BuildChangelog()
    end

    changelogOverlay:SetScript("OnSizeChanged", function()
        if changelogOverlay:IsShown() and clBuiltWidth
            and math.abs(math.floor(clScroll:GetWidth()) - clBuiltWidth) >= 2 then
            BuildChangelog()
        end
    end)

    infoBtn:SetScript("OnClick", function()
        if changelogOverlay:IsShown() then
            changelogOverlay:Hide()
        else
            GUI:ShowChangelog()
        end
    end)




    local resizeHandle = CreateFrame("Button", nil, frame)
    resizeHandle:SetSize(16, 16)
    resizeHandle:SetPoint("BOTTOMRIGHT", -2, 2)
    resizeHandle:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resizeHandle:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resizeHandle:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")



    local lastW, lastH
    local function InnerTracks(cardW)
        local min = GUI.SectionTwoTrackMin
        local pad = GUI.SectionCard and GUI.SectionCard.pad or 12
        if not min then return 1 end
        return ((cardW or 0) - 2 * pad >= min) and 2 or 1
    end







    local splitGuide, splitLine






    local function PageUsesColumn2()
        local page = GUI.CurrentPageName and GUI.Pages and GUI.Pages[GUI.CurrentPageName]
        if not (page and page.children) then return false end
        for _, widget in ipairs(page.children) do
            if widget.layoutCol == 2 and not widget.rightAlign
               and not widget.settingsGroup and widget:IsShown() then
                local h = widget.layoutHeight or 0
                if widget.isSettingsGroup and widget.calculatedHeight then
                    h = widget.calculatedHeight
                end
                if h > 0 then return true end
            end
        end
        return false
    end
    local function UpdateSplitGuide()
        local content = GUI.contentFrame

        local x = content and GUI.SelectedMode ~= "clicks" and GUI.ColumnSplitX
                  and PageUsesColumn2() and GUI.ColumnSplitX() or nil
        if not x then
            if splitGuide then splitGuide:Hide() end
            return
        end
        if not splitGuide then
            splitGuide = CreateFrame("Frame", nil, content)
            splitGuide:EnableMouse(false)
            splitGuide:SetAllPoints(content)
            splitLine = splitGuide:CreateTexture(nil, "OVERLAY")
        end

        splitGuide:SetFrameLevel(content:GetFrameLevel() + 100)
        local c = GetThemeColor()
        splitLine:SetColorTexture(c.r, c.g, c.b, 0.35)


        local ppu = GUI._priv.PixelsPerUnit and GUI._priv.PixelsPerUnit(splitGuide)
        local lineW = (ppu and ppu > 0) and (1 / ppu) or 1
        local inset = SnapLen(content, PageBox.inset) or PageBox.inset
        local left = SnapLen(splitGuide, inset + x - lineW / 2)
        splitLine:ClearAllPoints()
        splitLine:SetPoint("TOPLEFT", content, "TOPLEFT", left, -inset)
        splitLine:SetPoint("BOTTOMLEFT", content, "BOTTOMLEFT", left, inset)
        splitLine:SetWidth(lineW)
        splitGuide:Show()
    end
    local function HideSplitGuide()
        if splitGuide then splitGuide:Hide() end
    end

    local function ShowSizeReadout(owner)
        local w, h = math.floor(frame:GetWidth() + 0.5), math.floor(frame:GetHeight() + 0.5)
        if w == lastW and h == lastH then return end
        lastW, lastH = w, h

        UpdateSplitGuide()
        local cols = GUI.UsesTwoColumns and GUI.UsesTwoColumns() and 2 or 1

        local half = GUI.ColumnWidth and GUI.ColumnWidth() or 0
        local colW = (cols == 2) and half or (2 * half + (GUI.SettingsBox and GUI.SettingsBox.colGutter or 0))
        GUI:ShowTooltip(owner, {
            title = format("%d × %d", w, h),
            anchor = "ANCHOR_TOPLEFT",
            lines = {
                format("%s: %d · %d px", L["Columns"], cols, math.floor(colW)),


                format(L["Inside cards: %d per row"], InnerTracks(colW)),
            },
        })
    end
    resizeHandle:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then
            frame:StartSizing("BOTTOMRIGHT")
            lastW, lastH = nil, nil
            self:SetScript("OnUpdate", ShowSizeReadout)
        end
    end)


    resizeHandle:HookScript("OnHide", HideSplitGuide)
    resizeHandle:SetScript("OnMouseUp", function(self, button)
        self:SetScript("OnUpdate", nil)
        HideSplitGuide()
        GUI:HideTooltip()
        frame:StopMovingOrSizing()
        local ws = DF:GetWindowState()
        ws.width, ws.height = frame:GetWidth(), frame:GetHeight()

        if GUI.SelectedMode == "clicks" then

            if DF.ClickCast and DF.ClickCast.RefreshSpellGrid then
                DF.ClickCast:RefreshSpellGrid(true)
            end
        elseif GUI.RelayoutCurrentPage then



            GUI.RelayoutCurrentPage()
        end
    end)
    












    local deck2 = CreateFrame("Frame", nil, frame)
    deck2:SetPoint("TOPLEFT", 0, -30)
    deck2:SetPoint("TOPRIGHT", 0, -30)
    deck2:SetHeight(30)
    deck2:EnableMouse(true)
    deck2:RegisterForDrag("LeftButton")
    deck2:SetScript("OnDragStart", function() frame:StartMoving() end)
    deck2:SetScript("OnDragStop", SaveWindowPos)
    deck2:SetFrameLevel(frame:GetFrameLevel() + 1)
    GUI.HeaderDeck2 = deck2


    local btnGlobal = CreateFrame("Button", nil, deck2, "BackdropTemplate")



    btnGlobal:SetPoint("LEFT", deck2, "LEFT", SnapLen(btnGlobal, 12), 1)




    GUI:StyleButton(btnGlobal, { tab = true, tabStripe = false, text = L["GLOBAL"], accent = C_GLOBAL, width = 70, height = 24, font = "DFFontHighlight" })
    GUI.GlobalButton = btnGlobal

    local btnParty = CreateFrame("Button", nil, deck2, "BackdropTemplate")
    btnParty:SetPoint("LEFT", btnGlobal, "RIGHT", SnapLen(btnParty, 4), 0)
    GUI:StyleButton(btnParty, { tab = true, tabStripe = false, text = L["PARTY"], accent = C_ACCENT, width = 70, height = 24, font = "DFFontHighlight" })
    GUI.PartyButton = btnParty

    local btnRaid = CreateFrame("Button", nil, deck2, "BackdropTemplate")
    btnRaid:SetPoint("LEFT", btnParty, "RIGHT", SnapLen(btnRaid, 4), 0)
    GUI:StyleButton(btnRaid, { tab = true, tabStripe = false, text = L["RAID"], accent = C_RAID, width = 70, height = 24, font = "DFFontHighlight" })
    GUI.RaidButton = btnRaid


    local btnClicks = CreateFrame("Button", nil, deck2, "BackdropTemplate")
    btnClicks:SetPoint("LEFT", btnRaid, "RIGHT", SnapLen(btnClicks, 4), 0)
    GUI:StyleButton(btnClicks, { tab = true, tabStripe = false, text = L["BINDS"], accent = C_CLICKS, width = 70, height = 24, font = "DFFontHighlight" })
    GUI.ClicksButton = btnClicks





    local modeUnderline = GUI:CreateSelectionMarker(deck2, { axis = "x", thickness = 3 })
    GUI.ModeUnderline = modeUnderline




















    local btnLock = CreateFrame("Button", nil, deck2, "BackdropTemplate")
    btnLock:SetPoint("RIGHT", deck2, "RIGHT", SnapLen(btnLock, -33), 1)
    GUI:StyleButton(btnLock, {
        width = 80, height = 24,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\lock.png", size = 18, color = C_TEXT_DIM },
        text = L["Unlock"],
    })
    GUI:SetSettingsFont(btnLock.Text, 11, "")
    btnLock.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)


    btnLock:SetWidth(SnapLenUp(btnLock, math.ceil(btnLock.Text:GetStringWidth()) + 38))
    GUI.LockButton = btnLock




    local positionOverrideStar = GUI:CreateOverrideMarker(deck2, 14)
    positionOverrideStar:SetPoint("LEFT", btnLock, "RIGHT", SnapLen(positionOverrideStar, 4), 0)
    positionOverrideStar.tooltipText = L["Set by this auto layout"]
    positionOverrideStar.tooltipSubText = L["This layout moves the frames."]
    GUI.PositionOverrideStar = positionOverrideStar

    local btnTest = CreateFrame("Button", nil, deck2, "BackdropTemplate")
    btnTest:SetPoint("RIGHT", btnLock, "LEFT", SnapLen(btnTest, -4), 0)
    GUI:StyleButton(btnTest, {
        width = 75, height = 24,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\preview_off.png", size = 18, color = C_TEXT_DIM },
        text = L["Test"],
    })
    GUI:SetSettingsFont(btnTest.Text, 11, "")
    btnTest.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    btnTest:SetWidth(SnapLenUp(btnTest, math.ceil(btnTest.Text:GetStringWidth()) + 38))
    GUI.TestButton = btnTest












    local DoUndo, DoRedo
    local btnRedo = GUI:CreateGlyphButton(deck2, {
        texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\redo.png",
        width = 22, height = 22, iconSize = 16,
        color = C_TEXT_DIM,
        tooltip = { title = L["Redo"] },
        onClick = function() if DoRedo then DoRedo() end end,
    })
    btnRedo:SetPoint("RIGHT", btnTest, "LEFT", SnapLen(btnRedo, -12), 0)
    local btnUndo = GUI:CreateGlyphButton(deck2, {
        texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\undo.png",
        width = 22, height = 22, iconSize = 16,
        color = C_TEXT_DIM,
        tooltip = { title = L["Undo"] },
        onClick = function() if DoUndo then DoUndo() end end,
    })
    btnUndo:SetPoint("RIGHT", btnRedo, "LEFT", SnapLen(btnUndo, -4), 0)
    GUI.UndoButton, GUI.RedoButton = btnUndo, btnRedo
    if not DF.SettingsUndo then
        btnUndo:Hide()
        btnRedo:Hide()
    else
        local Undo = DF.SettingsUndo




















        local toastArrow = GUI:InlineIcon("chevron_right", 10, C_TEXT_DIM)
        local function Detail(entry)
            if type(entry.old) == "number" and type(entry.new) == "number" then
                return string.format(" (%.4g %s %.4g)", entry.old, toastArrow, entry.new)
            end
            return ""
        end

        local function Announce(pattern, entry)
            if not entry then return end
            GUI:ShowToast({
                parent = frame,
                text = string.format(pattern, entry.label or "") .. Detail(entry),
            })
        end

        function DoUndo()
            local ok, entry = Undo:Undo()
            if ok then Announce(L["Undid: %s"], entry) end
        end

        function DoRedo()
            local ok, entry = Undo:Redo()
            if ok then Announce(L["Redid: %s"], entry) end
        end






        local undoOwner = {}
        local function RefreshUndoButtons()
            btnUndo:SetGlyphEnabled(Undo:CanUndo())
            btnRedo:SetGlyphEnabled(Undo:CanRedo())
        end
        RefreshUndoButtons()
        local stack = Undo:GetStack()
        if stack and stack.RegisterCallback then
            stack.RegisterCallback(undoOwner, "Changed", RefreshUndoButtons)
        end





















        local function OnUndoKeyDown(f, key)
            local handled = false
            if IsControlKeyDown() then
                if key == "Z" then
                    if IsShiftKeyDown() then DoRedo() else DoUndo() end
                    handled = true
                elseif key == "Y" then
                    DoRedo()
                    handled = true
                end
            end
            f:SetPropagateKeyboardInput(not handled)
        end

        local function ArmUndoKeys(on)
            if on and InCombatLockdown() then on = false end
            frame:EnableKeyboard(on and true or false)
            frame:SetScript("OnKeyDown", on and OnUndoKeyDown or nil)
        end

        frame:HookScript("OnShow", function() ArmUndoKeys(true) end)
        frame:HookScript("OnHide", function() ArmUndoKeys(false) end)

        local undoCombatWatcher = CreateFrame("Frame")
        undoCombatWatcher:RegisterEvent("PLAYER_REGEN_DISABLED")
        undoCombatWatcher:RegisterEvent("PLAYER_REGEN_ENABLED")
        undoCombatWatcher:SetScript("OnEvent", function(_, event)
            if event == "PLAYER_REGEN_DISABLED" then
                ArmUndoKeys(false)
            elseif frame:IsShown() then
                ArmUndoKeys(true)
            end
        end)
    end


    local function UpdatePositionOverrideIndicator()

        if S.overrideDebugMode then
            GUI:ShowLayoutOverrideMarker(positionOverrideStar, true)
            return
        end
        
        if GUI.SelectedMode ~= "raid" then
            positionOverrideStar:Hide()
            return
        end
        
        local AutoProfilesUI = DF.AutoProfilesUI
        if not AutoProfilesUI or not AutoProfilesUI:IsEditing() then
            positionOverrideStar:Hide()
            return
        end
        

        local xOverridden = AutoProfilesUI:IsSettingOverridden("raidAnchorX")
        local yOverridden = AutoProfilesUI:IsSettingOverridden("raidAnchorY")
        
        GUI:ShowLayoutOverrideMarker(positionOverrideStar, xOverridden or yOverridden)
    end
    GUI.UpdatePositionOverrideIndicator = UpdatePositionOverrideIndicator
    

    local UpdateTestButtonState
    
    local function UpdateLockButtonState()
        local db = DF.db[GUI.SelectedMode]



        local isLocked
        if db then
            if GUI.SelectedMode == "raid" then isLocked = db.raidLocked else isLocked = db.locked end
        end






        local layoutActive = (GUI.SelectedMode == "raid") and DF.AutoProfilesUI
            and DF.AutoProfilesUI.IsLayoutActive and DF.AutoProfilesUI:IsLayoutActive()
        if layoutActive and isLocked then
            btnLock.dfDisabled = true
            btnLock.Text:SetText(L["Unlock"])
            btnLock.Icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\lock.png")
            btnLock:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.5)
            btnLock:SetBackdropBorderColor(0.3, 0.3, 0.3, 0.5)
            btnLock.Text:SetTextColor(0.4, 0.4, 0.4)
            btnLock.Icon:SetVertexColor(0.4, 0.4, 0.4)
            UpdatePositionOverrideIndicator()
            return
        end
        btnLock.dfDisabled = false

        btnLock.Text:SetText(isLocked and L["Unlock"] or L["Lock"])
        btnLock.Icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\" .. (isLocked and "lock" or "lock_open") .. ".png")
        
        if not isLocked then

            btnLock:SetActive(true)
            btnLock.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            btnLock.Icon:SetVertexColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        else

            btnLock:SetActive(false)
            btnLock.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            btnLock.Icon:SetVertexColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        end
        
        UpdatePositionOverrideIndicator()
    end
    GUI.UpdateLockButtonState = UpdateLockButtonState
    


    btnLock:HookScript("OnEnter", function(self)
        if self.dfDisabled then
            local name = DF.AutoProfilesUI and DF.AutoProfilesUI.GetActiveLayoutName
                and DF.AutoProfilesUI:GetActiveLayoutName()
            GUI:ShowTooltip(self, {
                title = L["Locked by Auto Layout"],
                tone = "warning",
                lines = { format(L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."], name or "?") },
            })
        end
    end)
    btnLock:HookScript("OnLeave", function() GUI:HideTooltip() end)

    btnLock:SetScript("OnClick", function()
        if btnLock.dfDisabled then
            local name = DF.AutoProfilesUI and DF.AutoProfilesUI.GetActiveLayoutName
                and DF.AutoProfilesUI:GetActiveLayoutName()
            DF:Say(format(L["Auto layout \"%s\" is active. Unlock it from the Auto Layouts page to move its frames."], name or "?"))
            return
        end

        local db = DF.db[GUI.SelectedMode]
        if not db then return end



        local isLocked
        if GUI.SelectedMode == "raid" then isLocked = db.raidLocked else isLocked = db.locked end
        
        if GUI.SelectedMode == "raid" then
            if isLocked then
                DF:UnlockRaidFrames()
            else
                DF:LockRaidFrames()
            end
        else
            if isLocked then
                DF:UnlockFrames()
            else
                DF:LockFrames()
            end
        end
        


        UpdateLockButtonState()
        UpdateTestButtonState()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)
    






















    local scalePopout
    OpenScalePopout = function()

        if scalePopout and not scalePopout.closed and scalePopout:IsShown() then
            scalePopout:Close("api")
            return
        end
        scalePopout = GUI:CreatePopout({
            key      = "df.uiscale",
            title    = L["Scale"],
            icon     = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\open_in_full.png",
            width    = 150,
            pinnable = true,
            build    = function(po, content)
                local current = (DF:GetWindowState().scale) or 1

                local scaleSlider = CreateFrame("Slider", nil, content, "BackdropTemplate")
                scaleSlider:SetHeight(14)
                scaleSlider:SetOrientation("HORIZONTAL")
                scaleSlider:SetMinMaxValues(0.6, 1.4)
                scaleSlider:SetValueStep(0.05)
                scaleSlider:SetObeyStepOnDrag(true)
                scaleSlider:SetValue(current)
                CreateElementBackdrop(scaleSlider)


                local thumb = scaleSlider:CreateTexture(nil, "OVERLAY")
                thumb:SetSize(12, 14)
                thumb:SetColorTexture(0.5, 0.5, 0.5, 1)
                scaleSlider:SetThumbTexture(thumb)

                local scaleValue = content:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")





                scaleValue:SetWidth(34)
                scaleValue:SetJustifyH("RIGHT")




                scaleValue:SetPoint("RIGHT", content, "RIGHT", 0, 0)
                scaleSlider:SetPoint("LEFT", content, "LEFT", 0, 0)
                scaleSlider:SetPoint("RIGHT", scaleValue, "LEFT", -6, 0)
                scaleValue:SetText(string.format("%.0f%%", current * 100))
                scaleValue:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)



                scaleSlider:SetScript("OnValueChanged", function(self, value)
                    value = math.floor(value * 20 + 0.5) / 20
                    scaleValue:SetText(string.format("%.0f%%", value * 100))

                    ApplyGUIScale(nil, value)
                end)


                scaleSlider:SetScript("OnMouseUp", function(self)
                    local value = math.floor(self:GetValue() * 20 + 0.5) / 20


                    ApplyGUIScale(frame, value, true)


                    SaveWindowPos()
                    DF:GetWindowState().scale = value




                    GUI:RefreshPixelBorders()










                    if GUI.RelayoutCurrentPage then GUI.RelayoutCurrentPage() end
                end)



                content:SetHeight(20)




                GUI.ScaleSlider = scaleSlider
            end,
        })





        scalePopout:Follow(scaleBtn, { outsideOf = frame })
        GUI.ScalePopout = scalePopout
    end



    



    local switchMarks
    local function SwitchMark(label)
        if not switchMarks then return end
        local t = debugprofilestop()
        switchMarks[#switchMarks + 1] = format("%s %.1f", label, t - switchMarks.last)
        switchMarks.last = t
    end


    local repaintNodes = 0
    local function RepaintTree(frame, depth)
        if type(frame) ~= "table" or depth > 40 then return end
        repaintNodes = repaintNodes + 1
        local list = rawget(frame, "ThemeListeners")
        if type(list) == "table" then
            for _, w in ipairs(list) do
                if type(w) == "table" and w.UpdateTheme then w:UpdateTheme() end
            end
        end
        if frame.GetChildren then
            local kids = { frame:GetChildren() }
            for i = 1, #kids do RepaintTree(kids[i], depth + 1) end
        end
    end

    local function UpdateThemeColors()




        local globalView = GUI.GlobalView and true or false
        btnGlobal:SetActive(globalView)
        btnParty:SetActive(not globalView and GUI.SelectedMode == "party")
        btnRaid:SetActive(not globalView and GUI.SelectedMode == "raid")
        btnClicks:SetActive(not globalView and GUI.SelectedMode == "clicks")

        if GUI.SelectedMode == "party" or GUI.SelectedMode == "raid" then
            GUI._lastFrameMode = GUI.SelectedMode
        end







        local activeMode = (globalView and btnGlobal)
            or (GUI.SelectedMode == "raid" and btnRaid)
            or (GUI.SelectedMode == "clicks" and btnClicks)
            or btnParty
        local activeModeAccent = (activeMode == btnGlobal and C_GLOBAL)
            or (activeMode == btnRaid and C_RAID)
            or (activeMode == btnClicks and C_CLICKS)
            or C_ACCENT
        modeUnderline:SetTo(activeMode, activeModeAccent, not frame:IsShown())
        SwitchMark("t:modes")




        if UpdateTestButtonState then UpdateTestButtonState() end






        if btnTest.UpdateTheme then btnTest.UpdateTheme() end
        if btnLock.UpdateTheme then btnLock.UpdateTheme() end



        if infoBtn and infoBtn.UpdateTheme then infoBtn.UpdateTheme() end
        SwitchMark("t:toolbar")
        

        if GUI.SelectedMode == "clicks" then
            btnTest:Hide()
            btnLock:Hide()
        else
            btnTest:Show()
            btnLock:Show()
        end
        
        title.UpdateTheme()
        SwitchMark("t:title")





        UpdateProfileChip()
        SwitchMark("t:profile")


        local nc = GetThemeColor()





        local rail = GUI.navMarker
        for name, btn in pairs(GUI.Tabs) do
            if btn.isActive and not btn.disabled then


                if rail then rail:SetTo(btn, nc, true) end
                btn.Text:SetTextColor(nc.r, nc.g, nc.b)
                btn.Text:SetAlpha(1)
            elseif btn.disabled then
                btn.Text:SetTextColor(0.4, 0.4, 0.4)
                btn.Text:SetAlpha(1)
                if rail then rail:ClearIf(btn) end
            end
        end
        
        SwitchMark("t:nav")








        if GUI.CurrentPageName and GUI.Pages[GUI.CurrentPageName] then
            local page = GUI.Pages[GUI.CurrentPageName]
            local built = page.children
            local stamp = format("%.3f,%.3f,%.3f", nc.r, nc.g, nc.b)



            GUI._lastRepaintNodes = nil
            if built and not GUI._holdPageRepaint and built._themedAccent ~= stamp then
                built._themedAccent = stamp
                repaintNodes = 0






                if page.child then RepaintTree(page.child, 0) end
                for _, slot in pairs(page._modeBuilds or {}) do
                    if slot.children then slot.children._themedAccent = nil end
                end
                GUI._lastRepaintNodes = repaintNodes
            end
            SwitchMark("t:page")
        end
        

        if DF.TestPanel and DF.TestPanel:IsShown() then
            DF.TestPanel:UpdateStateNoCallback()
        end
        SwitchMark("t:testpanel")
        

        UpdateLockButtonState()
        SwitchMark("t:lock")
    end
    GUI.UpdateThemeColors = UpdateThemeColors









    frame:HookScript("OnShow", function() UpdateThemeColors() end)


    UpdateTestButtonState = function()







        local panelOpen = DF.TestPanel and DF.TestPanel:IsShown()
        local scope = (GUI.SelectedMode == "raid") and "raid" or "party"
        local userWants = DF.IsTestModeOwnedBy and DF:IsTestModeOwnedBy(scope, "user")
        btnTest:SetActive(panelOpen)
        btnTest.Icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\"
            .. (userWants and "preview" or "preview_off") .. ".png")

        btnTest.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
        btnTest.Icon:SetVertexColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    end
    GUI.UpdateTestButtonState = UpdateTestButtonState
    

    btnTest:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btnTest:SetScript("OnClick", function(self, button)
        if button == "RightButton" then

            DF:ToggleTestMode()
            UpdateThemeColors()
        else

            DF:ToggleTestPanel()
            UpdateTestButtonState()
        end
    end)
    






    btnGlobal:SetScript("OnClick", function()
        if GUI.GlobalView then return end
        GUI:EnterView(true)
        GUI.SelectTab(GUI:LastTabInView())
    end)













    local function DeferForMoverSession(btn, mode)
        if GUI._moverOwnedClick then return false end
        if mode and GUI.SelectedMode == mode and not GUI.GlobalView then return false end
        local B = DF.MoverBridge
        if not (B and B.IsSessionActive and B:IsSessionActive()) then return false end
        B:EndSessionThen(function() btn:Click() end)
        return true
    end
    local function LeaveGlobalTo(mode)
        if not (GUI.GlobalView and GUI.SelectedMode == mode) then return false end
        GUI:EnterView(false)
        GUI.SelectTab(GUI:LastTabInView())
        return true
    end

    btnParty:SetScript("OnClick", function()
        if DeferForMoverSession(btnParty, "party") then return end
        if LeaveGlobalTo("party") then return end


        GUI.GlobalView = false


        DF:SyncLinkedSections()


        local carryTest = false

        if GUI.SelectedMode == "raid" then








            local raidDb = DF:GetRaidDB()
            if not raidDb.raidLocked then
                if DF.LockRaidFrames then DF:LockRaidFrames() end
            end

            if DF.raidTestMode then
                carryTest = true



                DF._testModeHandover = true
                DF:HideRaidTestFrames(true)


                if DF.ClearTestModeOwners then DF:ClearTestModeOwners("raid") end
            end
        end

        GUI.SelectedMode = "party"
        GUI:SetAccent(GUI.GetThemeColorFor(false))
        if DF.Search then
            DF.Search:InvalidateRegistry()
            DF.Search:RefreshIfActive()
        end


        GUI._holdPageRepaint = true
        UpdateThemeColors()
        GUI._holdPageRepaint = nil
        GUI:ShowNormalContent()
        GUI:UpdateTabAvailability()


        GUI:RefreshCurrentPageForModeSwitch()




        if carryTest and DF.SetTestModeOwner then
            DF:SetTestModeOwner("party", "user", true, true)



            if DF.TestPanel and DF.TestPanel:IsShown() then
                DF.TestPanel:UpdateStateNoCallback()
            end
        end
        if carryTest then




            DF._testModeHandover = nil
            if DF.TeardownTestModeEngines then DF:TeardownTestModeEngines() end
        end
    end)
    btnRaid:SetScript("OnClick", function()
        if DeferForMoverSession(btnRaid, "raid") then return end
        if LeaveGlobalTo("raid") then return end

        GUI.GlobalView = false


        DF:SyncLinkedSections()


        local carryTest = false

        if GUI.SelectedMode == "party" then

            local partyDb = DF:GetDB()
            if not partyDb.locked then
                partyDb.locked = true
                if DF.partyContainer then
                    DF.partyContainer:EnableMouse(false)
                    DF.partyContainer:SetMovable(false)
                end
                if DF.LockFrames then DF:LockFrames() end
            end

            if DF.testMode then
                carryTest = true

                DF._testModeHandover = true
                DF:HideTestFrames(true)


                if DF.ClearTestModeOwners then DF:ClearTestModeOwners("party") end
            end
        end

        GUI.SelectedMode = "raid"
        GUI:SetAccent(GUI.GetThemeColorFor(true))
        if DF.Search then
            DF.Search:InvalidateRegistry()
            DF.Search:RefreshIfActive()
        end

        GUI._holdPageRepaint = true
        UpdateThemeColors()
        GUI._holdPageRepaint = nil
        GUI:ShowNormalContent()
        GUI:UpdateTabAvailability()


        GUI:RefreshCurrentPageForModeSwitch()




        if carryTest and DF.SetTestModeOwner then
            DF:SetTestModeOwner("raid", "user", true, true)
        elseif carryTest and DF.ShowRaidTestFrames then
            DF:ShowRaidTestFrames()
        end
        if carryTest then

            DF._testModeHandover = nil
            if DF.TeardownTestModeEngines then DF:TeardownTestModeEngines() end
        end
    end)
    

    btnClicks:SetScript("OnClick", function()
        if DeferForMoverSession(btnClicks) then return end
        GUI.GlobalView = false

        if GUI.SelectedMode == "party" then
            local partyDb = DF:GetDB()
            if partyDb and not partyDb.locked then
                partyDb.locked = true
                if DF.LockFrames then DF:LockFrames() end
            end
            if DF.testMode then DF:HideTestFrames(true) end


            if DF.ClearTestModeOwners then DF:ClearTestModeOwners("party") end
        elseif GUI.SelectedMode == "raid" then
            local raidDb = DF:GetRaidDB()
            if raidDb and not raidDb.raidLocked then
                raidDb.raidLocked = true
                if DF.LockRaidFrames then DF:LockRaidFrames() end
            end
            if DF.raidTestMode then DF:HideRaidTestFrames(true) end

            if DF.ClearTestModeOwners then DF:ClearTestModeOwners("raid") end
        end

        GUI.SelectedMode = "clicks"
        GUI:SetAccent(GUI.GetThemeColorFor(false))
        if DF.Search then 
            DF.Search:HideResults()
        end
        UpdateThemeColors()
        GUI:ShowClickCastingContent()
    end)
    











    local tabFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    tabFrame:SetPoint("TOPLEFT", SnapLen(frame, PageBox.windowPad), SnapLen(frame, -64))
    tabFrame:SetPoint("BOTTOMLEFT", SnapLen(frame, PageBox.windowPad), SnapLen(frame, 36))
    tabFrame:SetWidth(SnapLen(frame, 155))
    CreateElementBackdrop(tabFrame)
    tabFrame:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.5)
    



    local searchBar = nil





    local navPad = SnapLen(tabFrame, GUI.Scroll.pad) or GUI.Scroll.pad
    local navRight = SnapLen(tabFrame, -GUI.Scroll.gutter) or -GUI.Scroll.gutter
    local tabScrollStartY = -navPad
    if DF.Search then
        searchBar = DF.Search:CreateSearchBar(tabFrame)
        searchBar:SetPoint("TOPLEFT", navPad, -navPad)
        searchBar:SetPoint("TOPRIGHT", navRight, -navPad)
        tabScrollStartY = SnapLen(tabFrame, -36) or -36
    end

    local tabScroll = CreateFrame("ScrollFrame", nil, tabFrame, "ScrollFrameTemplate")
    tabScroll:SetPoint("TOPLEFT", navPad, tabScrollStartY)
    tabScroll:SetPoint("BOTTOMRIGHT", navRight, navPad)







    StyleScrollBar(tabScroll, { overlay = true })

    if tabScroll.ScrollBar then
        tabScroll.ScrollBar:ClearAllPoints()
        tabScroll.ScrollBar:SetPoint("TOPRIGHT", tabFrame, "TOPRIGHT", -navPad, tabScrollStartY)
        tabScroll.ScrollBar:SetPoint("BOTTOMRIGHT", tabFrame, "BOTTOMRIGHT", -navPad, navPad)
    end

    local tabContainer = CreateFrame("Frame", nil, tabScroll)
    tabContainer:SetWidth(SnapLen(tabScroll, 130) or 130)
    tabContainer:SetHeight(600)
    tabScroll:SetScrollChild(tabContainer)
    GUI.tabContainer = tabContainer
    GUI.tabScroll = tabScroll
















    local navHover = CreateFrame("Frame", nil, tabContainer, "BackdropTemplate")
    navHover:EnableMouse(false)


    navHover:SetFrameLevel(math.max(0, tabContainer:GetFrameLevel() or 1))
    CreateElementBackdrop(navHover, { outline = false, bgColor = { 0, 0, 0, 0 } })
    navHover:Hide()
    GUI.navHover = navHover

    local function NavHoverShow(row, alpha)
        navHover.owner = row
        navHover:ClearAllPoints()
        navHover:SetAllPoints(row)
        navHover:SetBackdropColor(C_HOVER.r, C_HOVER.g, C_HOVER.b, alpha)
        navHover:Show()
    end






    local function NavHoverHide(row)
        if navHover.owner ~= row then return end
        C_Timer.After(0, function()
            if navHover.owner == row then
                navHover:Hide()
                navHover.owner = nil
            end
        end)
    end
    GUI.HideNavHover = function()
        navHover:Hide()
        navHover.owner = nil
    end










    local navMarker = GUI:CreateSelectionMarker(tabContainer, { axis = "y", thickness = 3 })
    GUI.navMarker = navMarker





















    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", tabFrame, "TOPRIGHT", SnapLen(frame, PageBox.navGap), 0)
    content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT",
        SnapLen(frame, -PageBox.windowPad), SnapLen(frame, 36))
    CreateElementBackdrop(content)
    content:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.3)
    GUI.contentFrame = content





    local pageCover = CreateFrame("Frame", nil, content)
    local coverInset = SnapLen(content, 1) or 1
    pageCover:SetPoint("TOPLEFT", coverInset, -coverInset)
    pageCover:SetPoint("BOTTOMRIGHT", -coverInset, coverInset)
    pageCover:SetFrameLevel(content:GetFrameLevel() + 500)
    pageCover:EnableMouse(false)
    local coverBg = pageCover:CreateTexture(nil, "BACKGROUND")
    coverBg:SetAllPoints()
    local coverTint = pageCover:CreateTexture(nil, "BORDER")
    coverTint:SetAllPoints()
    pageCover:Hide()
    GUI._pageCover = pageCover
    local function PlayPageCover()



        local r, g, b, a
        if frame.GetBackdropColor then
            r, g, b, a = frame:GetBackdropColor()
        else
            r, g, b, a = C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b, C_BACKGROUND.a or 0.95
        end
        coverBg:SetColorTexture(r or 0, g or 0, b or 0, a or 1)
        local cr, cg, cb, ca = content:GetBackdropColor()
        coverTint:SetColorTexture(cr or 0, cg or 0, cb or 0, ca or 0)
        pageCover:SetAlpha(1)
        pageCover:Show()
        GUI.Fx.FadeOut(pageCover, 0.12, function() pageCover:Hide() end)
    end

    GUI.tabFrame = tabFrame

























    GUI._pageDock = CreateFrame("Frame")
    GUI._pageDock:Hide()
    GUI._pageDock:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
    GUI._pageDock:SetSize(1, 1)
    GUI:AddFontRoot(GUI._pageDock)








    function GUI:ParkPage(page)
        if not page or page._parked then return end
        if GUI.Fx and GUI.Fx.Cancel then GUI.Fx.Cancel(page) end
        local w, h = page:GetWidth(), page:GetHeight()
        if not (w and w > 0 and h and h > 0) then
            local inset = page._contentInset or PageBox.inset
            local gutter = page._contentGutter or PageBox.gutter
            w = (content:GetWidth() or 0) - inset - gutter
            h = (content:GetHeight() or 0) - 2 * inset
        end
        page:SetParent(GUI._pageDock)
        page:ClearAllPoints()
        page:SetPoint("TOPLEFT", GUI._pageDock, "TOPLEFT", 0, 0)
        page:SetSize(w, h)
        page._parked = true
        page._parkedW = w
    end
















    function GUI:AdoptPage(page)
        if not page or not page._parked then return false end
        page:SetParent(content)
        page._parked = nil
        local inset = page._contentInset or PageBox.inset




        local gutter = page._contentGutter or PageBox.gutter
        page:ClearAllPoints()
        page:SetPoint("TOPLEFT", content, "TOPLEFT", inset, -inset)
        page:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -gutter, inset)
        local w = page:GetWidth()
        return (w and page._parkedW and math.abs(w - page._parkedW) > 0.5) and true or false
    end




    local clickCastPanel = CreateFrame("Frame", nil, frame)
    clickCastPanel:SetPoint("TOPLEFT", 12, -64)
    clickCastPanel:SetPoint("BOTTOMRIGHT", -12, 36)
    CreateElementBackdrop(clickCastPanel)
    clickCastPanel:SetBackdropColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.3)
    clickCastPanel:Hide()
    GUI.clickCastPanel = clickCastPanel






    local bottomBar = CreateFrame("Frame", nil, frame)
    bottomBar:SetHeight(30)
    bottomBar:SetPoint("BOTTOMLEFT", 0, 0)
    bottomBar:SetPoint("BOTTOMRIGHT", -16, 0)
    bottomBar:EnableMouse(true)
    bottomBar:RegisterForDrag("LeftButton")
    bottomBar:SetScript("OnDragStart", function() frame:StartMoving() end)
    bottomBar:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local point, _, relPoint, x, y = frame:GetPoint()
        local ws = DF:GetWindowState()
        ws.point, ws.relPoint, ws.x, ws.y = point, relPoint, x, y
    end)

    local footer = CreateFrame("Frame", nil, bottomBar)
    footer:SetPoint("BOTTOMLEFT", 12, 8)
    footer:SetPoint("BOTTOMRIGHT", -12, 8)
    footer:SetHeight(22)
    

    local function ShowURLPopup(url, label)
        local popup = GUI.urlPopup
        if not popup then
            popup = CreateFrame("Frame", "DFURLPopup", UIParent, "BackdropTemplate")


            GUI:RegisterScaledSurface(popup)
            popup:SetSize(380, 80)
            popup:SetPoint("CENTER")
            GUI:CreatePanelBackdrop(popup, { bgAlpha = 0.98, borderColor = C_ACCENT })
            popup:SetFrameStrata("FULLSCREEN_DIALOG")
            popup:SetFrameLevel(250)
            popup:EnableMouse(true)
            
            local popupTitle = popup:CreateFontString(nil, "OVERLAY", "DFFontNormal")
            popupTitle:SetPoint("TOP", 0, -10)
            popupTitle:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
            popup.title = popupTitle
            
            local editBox = CreateFrame("EditBox", nil, popup, "BackdropTemplate")
            editBox:SetPoint("TOPLEFT", 12, -30)
            editBox:SetPoint("TOPRIGHT", -12, -30)
            editBox:SetHeight(22)
            GUI:StyleEditBox(editBox)
            editBox:SetAutoFocus(true)
            editBox:SetScript("OnEscapePressed", function() popup:Hide() end)
            editBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
            popup.editBox = editBox
            
            local hint = popup:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
            hint:SetPoint("BOTTOM", 0, 8)
            hint:SetText(L["Press Ctrl+C to copy, then Escape to close"])
            hint:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            
            GUI.urlPopup = popup
        end
        
        popup.title:SetText(label)
        popup.editBox:SetText(url)
        popup:Show()
        popup.editBox:SetFocus()
        popup.editBox:HighlightText()
    end
    GUI.ShowURLPopup = ShowURLPopup


    local function CreateFooterLink(parent, text, color, url, popupLabel)
        local btn = CreateFrame("Button", nil, parent)
        btn:SetHeight(22)
        
        local label = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        label:SetPoint("CENTER")
        label:SetText(text)
        label:SetTextColor(color.r, color.g, color.b)
        btn:SetWidth(label:GetStringWidth() + 10)
        btn.label = label
        
        btn:SetScript("OnEnter", function()
            local h = GUI:LinkHoverColor(color)
            label:SetTextColor(h.r, h.g, h.b)
        end)
        btn:SetScript("OnLeave", function()
            label:SetTextColor(color.r, color.g, color.b)
        end)
        btn:SetScript("OnClick", function()
            ShowURLPopup(url, popupLabel)
        end)
        
        return btn
    end
    

    local discordColor = { r = 0.45, g = 0.53, b = 0.85 }
    local discordBtn = CreateFooterLink(footer, L["Need support? Join our Discord"], discordColor,
        "https://discord.gg/SDWtduCqnT", L["Join the DandersFrames Discord"])
    discordBtn:SetPoint("LEFT", footer, "LEFT", 2, 0)
    

    local sep = footer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    sep:SetPoint("LEFT", discordBtn, "RIGHT", 8, 0)
    sep:SetText("|")
    sep:SetTextColor(C_BORDER.r, C_BORDER.g, C_BORDER.b)
    

    local paypalColor = { r = 0.35, g = 0.65, b = 0.45 }
    local donateBtn = CreateFooterLink(footer, L["Support with PayPal"], paypalColor,
        "https://paypal.me/dandersframesaddon", L["Support DandersFrames Development"])
    donateBtn:SetPoint("LEFT", sep, "RIGHT", 8, 0)


    local sep2 = footer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    sep2:SetPoint("LEFT", donateBtn, "RIGHT", 8, 0)
    sep2:SetText("|")
    sep2:SetTextColor(C_BORDER.r, C_BORDER.g, C_BORDER.b)


    local patreonColor = { r = 0.90, g = 0.35, b = 0.30 }
    local patreonBtn = CreateFooterLink(footer, L["Support with Patreon"], patreonColor,
        "https://www.patreon.com/DandersFrames", L["Support DandersFrames on Patreon"])
    patreonBtn:SetPoint("LEFT", sep2, "RIGHT", 8, 0)


    local versionText = footer:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    versionText:SetPoint("RIGHT", footer, "RIGHT", -2, 0)
    versionText:SetText(versionStr .. channelTag)
    versionText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b, 0.5)
    

    if DF.ClickCast then
        DF.ClickCast:CreateClickCastUI(clickCastPanel)
    end
    

    local normalMinWidth = minWidth


    local wideMinWidth = 850








    local WIDE_PAGES = {
        auras_auradesigner   = true,
        auras_filterdesigner = true,
        text_designer        = true,
        general_pinnedframes = true,
        general_nicknames    = true,
    }



    local function ApplyPageWidthBounds(name)
        local wanted = WIDE_PAGES[name] and wideMinWidth or normalMinWidth
        frame:SetResizeBounds(wanted, minHeight, maxWidth, maxHeight)
        local widened = false
        if frame:GetWidth() < wanted then
            frame:SetWidth(wanted)
            widened = true
        end
        return WIDE_PAGES[name], widened
    end


    function GUI:ShowNormalContent()
        if clickCastPanel then clickCastPanel:Hide() end
        if tabFrame then tabFrame:Show() end
        if content then content:Show() end




        ApplyPageWidthBounds(GUI.CurrentPageName)


        GUI:UpdateTabAvailability()
    end
    

    function GUI:ShowClickCastingContent()
        if tabFrame then tabFrame:Hide() end
        if content then content:Hide() end
        

        frame:SetResizeBounds(wideMinWidth, minHeight, maxWidth, maxHeight)
        

        local currentWidth = frame:GetWidth()
        if currentWidth < wideMinWidth then
            frame:SetWidth(wideMinWidth)
        end
        
        if clickCastPanel then 
            clickCastPanel:Show()

            if DF.ClickCast and DF.ClickCast.RefreshSpellGrid then
                DF.ClickCast:RefreshSpellGrid()
            end
        end
    end
    





    function GUI:IsTabInView(btn)
        if btn.partyOnly and GUI.SelectedMode == "raid" then return false end
        return GUI.IsGlobalPage(btn.tabName) == (GUI.GlobalView == true)
    end



    local function TabsInOrder(cat)
        local placeable, out, taken = {}, {}, {}
        for _, btn in ipairs(cat.children) do placeable[btn] = true end
        for _, entry in ipairs(cat.navSpec or {}) do
            local btn = type(entry) == "string" and GUI.Tabs[entry]
            if btn and placeable[btn] then out[#out + 1] = btn; taken[btn] = true end
        end
        for _, btn in ipairs(cat.children) do
            if not taken[btn] then out[#out + 1] = btn end
        end
        return out
    end

    function GUI:FirstTabInView()
        for _, catName in ipairs(GUI.CategoryOrder or {}) do
            local cat = GUI.Categories[catName]
            if cat then
                for _, btn in ipairs(TabsInOrder(cat)) do
                    if GUI:IsTabInView(btn) then return btn.tabName end
                end
            end
        end
    end


    function GUI:LastTabInView()
        local last = GUI.GlobalView and GUI._lastGlobalPage or GUI._lastModePage
        local btn = last and GUI.Tabs[last]
        if btn and GUI:IsTabInView(btn) then return last end
        return GUI:FirstTabInView()
    end





    function GUI:EnterView(global)
        if GUI.SelectedMode == "clicks" then
            GUI.SelectedMode = GUI._lastFrameMode or "party"
        end
        if not switchMarks and DF.DebugActive and DF:DebugActive("GUI") then
            local t0 = debugprofilestop()
            switchMarks = { last = t0, t0 = t0 }
        end
        GUI.GlobalView = global and true or false
        GUI:SetAccent(GUI.CurrentAccent())
        SwitchMark("accent")
        local held = GUI._redirectingTab
        GUI._redirectingTab = true
        GUI:ShowNormalContent()
        GUI._redirectingTab = held
        SwitchMark("sidebar")



    end




    if DF.Search then
        DF.Search:CreateResultsPanel(content)
    end
    
    GUI.Tabs = {}
    GUI.Pages = {}
    
    local function SelectTab(name)


        local ownsTrace = false
        if DF.DebugActive and DF:DebugActive("GUI") then
            if not switchMarks then
                local t0 = debugprofilestop()
                switchMarks = { last = t0, t0 = t0, owned = true }
                ownsTrace = true
            elseif not switchMarks.owned then
                switchMarks.owned = true
                ownsTrace = true
            end
        end



        if GUI.Tabs[name] and (GUI.IsGlobalPage(name) ~= (GUI.GlobalView == true)
                               or GUI.SelectedMode == "clicks") then
            GUI:EnterView(GUI.IsGlobalPage(name))
            SwitchMark("view")
        end








        if GUI.CloseAllMenus then GUI:CloseAllMenus() end


        if DF.Search then
            DF.Search:HideResults()
        end




        local leavingTab = GUI.CurrentPageName
        if leavingTab and leavingTab ~= name and GUI.pendingSectionBadges[leavingTab] then
            for key, badge in pairs(GUI.pendingSectionBadges[leavingTab]) do
                if badge and badge.Hide then badge:Hide() end
                if DandersFramesDB_v2 then
                    DandersFramesDB_v2.seenSections = DandersFramesDB_v2.seenSections or {}
                    DandersFramesDB_v2.seenSections[key] = true
                end
            end
            GUI.pendingSectionBadges[leavingTab] = nil
        end







        if GUI.CloseUnpinnedPopoutRows then GUI:CloseUnpinnedPopoutRows("pageSwitch") end
















        local leaving = leavingTab and GUI.Pages[leavingTab]
        local crossfade = frame:IsShown() and leavingTab ~= name
            and leaving and leaving:IsShown() and true or false





        for k, page in pairs(GUI.Pages) do
            page:Hide()
            if k ~= name then GUI:ParkPage(page) end
        end
        SwitchMark("leave")



        for k, btn in pairs(GUI.Tabs) do

            if btn.disabled then
                btn.Text:SetTextColor(0.4, 0.4, 0.4)
                btn.Text:SetAlpha(1)
            else
                btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
                btn.Text:SetAlpha(1)
            end
            btn.isActive = false
            btn:SetBackdropColor(0, 0, 0, 0)
        end
        

        local tab = GUI.Tabs[name]
        if tab and tab.categoryName then
            local cat = GUI.Categories[tab.categoryName]
            if cat and not cat.expanded then
                cat.expanded = true
                cat.arrow:SetText("-")

                if DF.db and DF.db.party then
                    if not DF.db.party.guiExpandedCategories then
                        DF.db.party.guiExpandedCategories = {}
                    end
                    DF.db.party.guiExpandedCategories[cat.name] = true
                end
                GUI:UpdateTabLayout()
            end
        end
        




        local isWide, widened = ApplyPageWidthBounds(name)
        local pageNow = GUI.Pages[name]



        if isWide and (widened or (pageNow and not pageNow._widthSettled)) then
            if pageNow then pageNow._widthSettled = true end




            C_Timer.After(0, function()
                if GUI.CurrentPageName ~= name or not frame:IsShown() then return end
                local w = frame:GetWidth()
                frame:SetWidth(w + 1)
                frame:SetWidth(w)
            end)
        end

        if GUI.Pages[name] then

            if DF.Search then
                local page = GUI.Pages[name]
                DF.Search:SetCurrentTab(page.tabName, page.tabLabel)
                DF.Search.CurrentSection = nil
            end
            



            SwitchMark("bounds")
            local resized = GUI:AdoptPage(GUI.Pages[name])
            GUI.Pages[name]:Show()
            SwitchMark("show")

            local before = GUI.Pages[name].children
            GUI.Pages[name]:RefreshCached()


            SwitchMark((GUI.Pages[name].children == before) and "cached"
                or (GUI._lastBuildReason and ("BUILT(" .. GUI._lastBuildReason .. ")"))
                or "swapped")
            GUI._lastBuildReason = nil
            if GUI.Pages[name].RefreshStates then
                GUI.Pages[name]:RefreshStates()

                if resized then GUI.Pages[name]:RefreshStates() end
            end
            SwitchMark("states")
        end







        if crossfade then
            PlayPageCover()
            SwitchMark("cover")
        end
        local nc = GetThemeColor()
        if GUI.Tabs[name] then



            navMarker:SetTo(GUI.Tabs[name], nc, not frame:IsShown())
            GUI.Tabs[name].Text:SetTextColor(nc.r, nc.g, nc.b)
            GUI.Tabs[name].isActive = true

            if GUI.Tabs[name].newBadge and GUI.Tabs[name].newBadge:IsShown() then
                GUI.Tabs[name].newBadge:Hide()
                if DandersFramesDB_v2 then
                    DandersFramesDB_v2.seenTabs = DandersFramesDB_v2.seenTabs or {}
                    DandersFramesDB_v2.seenTabs[name] = true
                end

                local catName = GUI.Tabs[name].categoryName
                local cat = catName and GUI.Categories[catName]
                if cat and cat.newBadge and cat.newBadge:IsShown() then
                    local anyNew = false
                    for _, child in ipairs(cat.children) do
                        if child.newBadge and child.newBadge:IsShown() then
                            anyNew = true
                            break
                        end
                    end
                    if not anyNew then cat.newBadge:Hide() end
                end
            end
        end
        GUI.CurrentPageName = name

        if GUI.Tabs[name] then
            if GUI.IsGlobalPage(name) then GUI._lastGlobalPage = name else GUI._lastModePage = name end
        end
        SwitchMark("nav")
        UpdateThemeColors()
        if ownsTrace and switchMarks then
            SwitchMark(GUI._lastRepaintNodes and format("theme(walked %d)", GUI._lastRepaintNodes) or "theme")
            local t0 = switchMarks.t0
            DF:Debug("GUI", "switch to %s: %s | total %.1fms", name,
                table.concat(switchMarks, " | "), debugprofilestop() - t0)
            switchMarks = nil
            C_Timer.After(0, function()
                DF:Debug("GUI", "switch to %s: next frame began at +%.1fms", name, debugprofilestop() - t0)
            end)
        end
    end
    GUI.SelectTab = SelectTab

























    GUI.RelayoutCurrentPage = function()
        if DF.Search and DF.Search.LayoutResults
            and DF.Search.ResultsPanel and DF.Search.ResultsPanel:IsShown() then
            DF.Search:LayoutResults()
        end
        if GUI.SelectedMode == "clicks" then return end
        local page = GUI.CurrentPageName and GUI.Pages[GUI.CurrentPageName]
        if not page then return end
        GUI:AdoptPage(page)
        if page.RefreshStates then
            page:RefreshStates()
            page:RefreshStates()
        end










        if page.GetVerticalScroll and C_Timer and C_Timer.After then
            C_Timer.After(0, function()
                if not page:IsVisible() then return end
                local v = page:GetVerticalScroll() or 0
                page:SetVerticalScroll(v > 0 and v - 1 or v + 1)
                page:SetVerticalScroll(v)
            end)
        end
    end

    GUI.RefreshCurrentPage = function()



        local cached = GUI._refreshCurrentPageCached
        GUI._refreshCurrentPageCached = nil








        if DF.Search and DF.Search.LayoutResults
            and DF.Search.ResultsPanel and DF.Search.ResultsPanel:IsShown() then
            DF.Search:LayoutResults()
        end


        if GUI.SelectedMode == "clicks" then
            return
        end
        if GUI.CurrentPageName and GUI.Pages[GUI.CurrentPageName] then





            GUI:AdoptPage(GUI.Pages[GUI.CurrentPageName])
            local page = GUI.Pages[GUI.CurrentPageName]


            if cached and (cached == "all" or not page.singleModeBuild) and page.RefreshCached then
                page:RefreshCached()
            else
                page:Refresh()
            end
            if GUI.Pages[GUI.CurrentPageName].RefreshStates then
                GUI.Pages[GUI.CurrentPageName]:RefreshStates()
            end
            UpdateThemeColors()
        end

        RefreshAllOverrideIndicators()


        if GUI.RefreshDesignerPresetBars then GUI:RefreshDesignerPresetBars() end
    end








    GUI.RefreshCurrentPageForModeSwitch = function()
        GUI._refreshCurrentPageCached = true
        GUI:RefreshCurrentPage()
        GUI._refreshCurrentPageCached = nil
    end

















    GUI.RefreshCurrentPageCached = function()
        GUI._refreshCurrentPageCached = true
        GUI:RefreshCurrentPage()
        GUI._refreshCurrentPageCached = nil
    end








    GUI.RefreshCurrentPageAfterFullRefresh = function()
        if InCombatLockdown() then
            GUI:RefreshCurrentPage()
            return
        end
        GUI._refreshCurrentPageCached = "all"
        GUI:RefreshCurrentPage()
        GUI._refreshCurrentPageCached = nil
    end














    GUI.Categories = {}
    local categoryY = -8
    
    local function CreateCategory(name, label)
        local cat = CreateFrame("Button", nil, tabContainer, "BackdropTemplate")
        cat:SetPoint("TOPLEFT", 4, categoryY)
        cat:SetPoint("TOPRIGHT", -4, categoryY)




        cat:SetHeight(SnapLen(cat, 30) or 30)

        CreateElementBackdrop(cat, { outline = false, bgColor = { 0, 0, 0, 0 } })
        cat.name = name
        cat.children = {}
        

        local savedStates = DF.db and DF.db.party and DF.db.party.guiExpandedCategories
        cat.expanded = savedStates and savedStates[name] or false
        

        cat.arrow = cat:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        cat.arrow:SetPoint("LEFT", 6, 0)
        cat.arrow:SetText(cat.expanded and "-" or "+")
        cat.arrow:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        
        cat.Text = cat:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        cat.Text:SetPoint("LEFT", 20, 0)
        cat.Text:SetText(label)
        cat.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)


        local catNewBadge = cat:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        catNewBadge:SetPoint("RIGHT", cat, "RIGHT", -8, 0)
        catNewBadge:SetText(L["New"])
        catNewBadge:SetTextColor(1, 0.82, 0)
        catNewBadge:Hide()
        cat.newBadge = catNewBadge




        cat:SetScript("OnEnter", function(self) NavHoverShow(self, 0.3) end)
        cat:SetScript("OnLeave", function(self) NavHoverHide(self) end)
        cat:SetScript("OnClick", function(self)
            self.expanded = not self.expanded
            self.arrow:SetText(self.expanded and "-" or "+")

            if DF.db and DF.db.party then
                if not DF.db.party.guiExpandedCategories then
                    DF.db.party.guiExpandedCategories = {}
                end
                DF.db.party.guiExpandedCategories[self.name] = self.expanded or nil
            end
            GUI:UpdateTabLayout()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        end)
        
        GUI.Categories[name] = cat

        local found = false
        for _, v in ipairs(GUI.CategoryOrder) do
            if v == name then found = true break end
        end
        if not found then
            tinsert(GUI.CategoryOrder, name)
        end
        categoryY = categoryY - 30
        return cat
    end
    





    local function CreateSubTab(categoryName, name, label, hidden)
        local cat = GUI.Categories[categoryName]
        if not cat then return end
        
        local btn = CreateFrame("Button", nil, tabContainer, "BackdropTemplate")
        btn:SetHeight(SnapLen(btn, 28) or 28)

        CreateElementBackdrop(btn, { outline = false, bgColor = { 0, 0, 0, 0 } })
        btn.isTab = true
        btn.tabName = name
        btn.categoryName = categoryName
        





        btn.Text = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        btn.Text:SetPoint("LEFT", 24, 0)
        btn.Text:SetText(label)
        btn.Text:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)


        local newBadge = btn:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        newBadge:SetPoint("RIGHT", btn, "RIGHT", -8, 0)
        newBadge:SetText(L["New"])
        newBadge:SetTextColor(1, 0.82, 0)
        newBadge:Hide()
        btn.newBadge = newBadge
        if GUI.NewTabs[name]
           and not (DandersFramesDB_v2 and DandersFramesDB_v2.seenTabs
                    and DandersFramesDB_v2.seenTabs[name]) then
            newBadge:Show()

            if cat and cat.newBadge then
                cat.newBadge:Show()
            end
        end




        btn:SetScript("OnEnter", function(self)
            if not self.isActive then NavHoverShow(self, 0.5) end
        end)
        btn:SetScript("OnLeave", function(self) NavHoverHide(self) end)
        btn:SetScript("OnClick", function(self)
            if self.disabled then return end
            SelectTab(name)
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        end)
        

        local page = CreateFrame("ScrollFrame", nil, content, "ScrollFrameTemplate")




























        local inset = SnapLen(content, PageBox.inset) or PageBox.inset
        local gutter = SnapLen(content, PageBox.gutter) or PageBox.gutter
        page._contentInset = inset
        page._contentGutter = gutter
        page:SetPoint("TOPLEFT", content, "TOPLEFT", inset, -inset)
        page:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -gutter, inset)




        StyleScrollBar(page, { overlay = true })





        GUI.PinScrollBar(page, content, -inset, inset)

        local child = CreateFrame("Frame", nil, page)



        child:SetSize(SnapLen(page, GUI.PageChildWidth(content:GetWidth() or 0)) or 1, 1)
        page:SetScrollChild(child)
        page.child = child
        page.tabName = name
        page.tabLabel = label
        page:Hide()
        page.Refresh = function() end
        
        GUI.Tabs[name] = btn
        GUI.Pages[name] = page
        if hidden then



            btn:Hide()
        else
            table.insert(cat.children, btn)
        end

        return page
    end
    












    function GUI:SetNavOrder(categoryName, spec)
        local cat = self.Categories[categoryName]
        if cat then cat.navSpec = spec end
    end


    function GUI:UpdateTabLayout()




















        if GUI.HideNavHover then GUI.HideNavHover() end

        local container = GUI.tabContainer
        local y = SnapLen(container, -8) or -8
        local catStride = SnapLen(container, 30) or 30
        local tabStride = SnapLen(container, 28) or 28


        local capStride = SnapLen(container, 20) or 20








        local function NavRows(cat)
            if not cat.navSpec then return cat.children end
            local placeable, rows, taken = {}, {}, {}
            for _, btn in ipairs(cat.children) do placeable[btn] = true end
            cat.navCaptions = cat.navCaptions or {}
            for i, entry in ipairs(cat.navSpec) do
                if type(entry) == "table" and entry.caption then


                    local f = cat.navCaptions[i]
                    if not f then
                        f = CreateFrame("Frame", nil, container)
                        f.isNavCaption = true
                        f.Text = f:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")





                        GUI:SetSettingsFont(f.Text, 9, "")
                        f.Text:SetPoint("BOTTOMLEFT", 14, 3)
                        f.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
                        cat.navCaptions[i] = f
                    end
                    f.Text:SetText(entry.caption)
                    rows[#rows + 1] = f
                else
                    local btn = GUI.Tabs[entry]
                    if btn and placeable[btn] then
                        taken[btn] = true
                        rows[#rows + 1] = btn
                    end
                end
            end



            for _, btn in ipairs(cat.children) do
                if not taken[btn] then rows[#rows + 1] = btn end
            end
            return rows
        end






        local function ViewRows(rows)
            local out, caption = {}, nil
            for _, btn in ipairs(rows) do
                if btn.isNavCaption then
                    caption = btn
                elseif GUI:IsTabInView(btn) then
                    if caption then out[#out + 1] = caption; caption = nil end
                    out[#out + 1] = btn
                end
            end
            return out
        end

        for _, catName in ipairs(GUI.CategoryOrder) do
            local cat = GUI.Categories[catName]
            if cat then
                local rows = NavRows(cat)
                for _, btn in ipairs(rows) do btn:Hide() end
                local shown = ViewRows(rows)
                cat:SetShown(#shown > 0)
                if #shown > 0 then
                    cat:ClearAllPoints()
                    cat:SetPoint("TOPLEFT", 0, y)
                    cat:SetPoint("TOPRIGHT", 0, y)
                    cat:SetHeight(catStride)
                    y = y - catStride
                    if cat.expanded then
                        for _, btn in ipairs(shown) do
                            local stride = btn.isNavCaption and capStride or tabStride
                            btn:Show()
                            btn:ClearAllPoints()
                            btn:SetPoint("TOPLEFT", 0, y)
                            btn:SetPoint("TOPRIGHT", 0, y)
                            btn:SetHeight(stride)
                            y = y - stride
                        end
                    end
                end
            end
        end
        

        local totalHeight = math.abs(y) + 20
        GUI.tabContainer:SetHeight(totalHeight)
    end





    function GUI:RefreshCategoryStates()
        local saved = DF.db and DF.db.party and DF.db.party.guiExpandedCategories
        for name, cat in pairs(self.Categories) do
            cat.expanded = (saved and saved[name]) or false
            if cat.arrow then cat.arrow:SetText(cat.expanded and "-" or "+") end
        end
        self:UpdateTabLayout()
    end


    GUI.CategoryOrder = {}
    








































    local MODE_BUILD_FIELDS = {
        "children", "builtForMode", "builtForDisabled", "builtCacheKey", "cacheValid",
        "_builtDb", "_popoutHolders", "_pendingShown",


        "_searchEntries",
        "_builtRealDb",
    }








    local function RealModeTable(db)
        local mt = getmetatable(db)
        return (mt and mt.__realTable) or db
    end
    local function BuildDbMatches(build, db)
        return build._builtDb == db and build._builtRealDb == RealModeTable(db)
    end





    local function RetireChildren(children)
        if not children then return end
        local trash = GUI._trashFrame
        for _, child in ipairs(children) do
            child:Hide()
            child:ClearAllPoints()
            if trash then child:SetParent(trash) end
        end
    end











    local SINGLE_MODE_TABS = {
        profiles_auto = true,
        profiles_importexport = true,
        debug_console = true,
    }

    local function BuildPage(page, builderFunc)
        if page and SINGLE_MODE_TABS[page.tabName] then page.singleModeBuild = true end


        local function StashActiveBuild(self)
            local mode = self.builtForMode
            if not self.children then return end
            if not mode then

                RetireChildren(self.children)
                self.children = nil
                return
            end
            local slot = {}
            for _, k in ipairs(MODE_BUILD_FIELDS) do slot[k] = self[k] end
            if self.modeBuildFields then
                for _, k in ipairs(self.modeBuildFields) do slot[k] = self[k] end
            end
            slot.themeListeners = self.child and self.child.ThemeListeners




            if not slot._pendingShown then
                local shown = {}
                for i, child in ipairs(self.children) do
                    shown[i] = child:IsShown() and true or false
                end
                slot._pendingShown = shown
            end
            for _, child in ipairs(self.children) do child:Hide() end
            self._modeBuilds = self._modeBuilds or {}
            self._modeBuilds[mode] = slot
        end




        local function LoadModeBuild(self, mode)
            local slots = self._modeBuilds
            local slot = slots and slots[mode]
            if slots then slots[mode] = nil end
            slot = slot or {}
            for _, k in ipairs(MODE_BUILD_FIELDS) do self[k] = slot[k] end
            if self.modeBuildFields then
                for _, k in ipairs(self.modeBuildFields) do self[k] = slot[k] end
            end
            if self.child then self.child.ThemeListeners = slot.themeListeners or {} end
        end


        local function SwapToMode(self, mode)
            if self.builtForMode == mode then return end
            if self.children then




                if GUI.CloseAllPopoutRows then GUI:CloseAllPopoutRows("modeSwitch") end
                StashActiveBuild(self)
            end
            LoadModeBuild(self, mode)
        end


        local function RestorePendingShown(self)
            local shown = self._pendingShown
            if not shown then return end
            self._pendingShown = nil
            for i, child in ipairs(self.children or {}) do
                if shown[i] then child:Show() end
            end
        end




        local function DoBuild(self)
            local db = DF.db[GUI.SelectedMode]
            if not db then return end



            if not self.singleModeBuild then
                SwapToMode(self, GUI.SelectedMode)
                self._pendingShown = nil
            end

            RetireChildren(self.children)
            self.children = {}


            self._searchEntries = nil
            if not self.singleModeBuild then



                self.builtForMode = GUI.SelectedMode
                self.cacheValid = false
            end
            self.child.ThemeListeners = {}

            self.child.RefreshStates = function() self:RefreshStates() end
            local parent = self.child



































            local function Add(widget, height, col)
                table.insert(self.children, widget)
                widget:SetParent(parent)
                widget.layoutHeight = ResolveRowHeight(widget, height)
                widget.layoutCol = col or 1
                return widget
            end





            if GUI:IsTabDisabledForCurrentMode(self.tabName) then
                local banner = GUI:CreateInfoBanner(parent, { dismissKey = "mode_disabled", notice = true, tone = "info" })
                banner:SetText(GUI.SelectedMode == "raid"
                    and (L["Raid frames are currently disabled. Changes here will apply after re-enabling Raid in the General tab and reloading."])
                    or  (L["Party frames are currently disabled. Changes here will apply after re-enabling Party in the General tab and reloading."]))
                table.insert(self.children, banner)
                banner.layoutCol = "both"
                self.builtForMode = GUI.SelectedMode
                self.builtForDisabled = true
                self.cacheValid = true
                self._builtDb = db
                self._builtRealDb = RealModeTable(db)

                self._searchEntries = {}
                self:RefreshStates()
                return
            end

            local function AddSpace(h, col)
                local spacer = CreateFrame("Frame", nil, parent)
                spacer:SetSize(1, h)
                spacer.layoutHeight = h
                spacer.layoutCol = col or "both"
                table.insert(self.children, spacer)
                return spacer
            end


            local function AddSyncPoint()
                local sync = CreateFrame("Frame", nil, parent)
                sync:SetSize(1, 1)
                sync.isSyncPoint = true
                sync.layoutHeight = 0
                sync.layoutCol = "both"
                table.insert(self.children, sync)
            end










            local Search = DF.Search
            local capture = {}
            local prevCapture, prevTab, prevTabLabel, prevSection
            if Search then
                prevCapture = Search._captureEntries
                prevTab, prevTabLabel, prevSection =
                    Search.CurrentTab, Search.CurrentTabLabel, Search.CurrentSection
                Search._captureEntries = capture
                Search.CurrentTab = self.tabName
                Search.CurrentTabLabel = self.tabLabel or self.tabName
                Search.CurrentSection = nil
            end
            builderFunc(self, db, Add, AddSpace, AddSyncPoint)
            if Search then
                Search._captureEntries = prevCapture
                Search.CurrentTab, Search.CurrentTabLabel, Search.CurrentSection =
                    prevTab, prevTabLabel, prevSection
            end
            self._searchEntries = capture
            self.builtForMode = GUI.SelectedMode
            self.builtForDisabled = false
            self.cacheValid = true
            self._builtDb = db
            self._builtRealDb = RealModeTable(db)




            local keyFn = GUI.PageCacheKeys and GUI.PageCacheKeys[self.tabName]
            self.builtCacheKey = keyFn and keyFn() or nil
            self:RefreshStates()
        end





        page.Invalidate = function(self, mode)
            if self.singleModeBuild then
                self.cacheValid = false
                self.builtForMode = nil
                return
            end


            if mode == nil or self.builtForMode == mode then self.cacheValid = false end
            if self._modeBuilds then
                for m, slot in pairs(self._modeBuilds) do
                    if mode == nil or m == mode then slot.cacheValid = false end
                end
            end
        end





        page.RefreshCached = function(self)
            local db = DF.db[GUI.SelectedMode]

            if not db then return end



            if not self.singleModeBuild then SwapToMode(self, GUI.SelectedMode) end

            local isDisabled = GUI:IsTabDisabledForCurrentMode(self.tabName)


            local keyFn = GUI.PageCacheKeys and GUI.PageCacheKeys[self.tabName]
            if self.cacheValid
               and self.builtForMode == GUI.SelectedMode
               and self.builtForDisabled == isDisabled
               and (self.singleModeBuild or BuildDbMatches(self, db))
               and (not keyFn or keyFn() == self.builtCacheKey) then


                RestorePendingShown(self)
                self:RefreshStates()
                return
            end




            GUI._lastBuildReason = (not self.cacheValid and "invalid")
                or (self.builtForMode ~= GUI.SelectedMode and "mode")
                or (self.builtForDisabled ~= isDisabled and "disabled")
                or (not self.singleModeBuild and not BuildDbMatches(self, db) and "db")
                or "key"
            DoBuild(self)
        end








        page.Refresh = function(self)
            local db = DF.db[GUI.SelectedMode]

            if not db then return end
            DoBuild(self)
            if self._modeBuilds then
                for _, slot in pairs(self._modeBuilds) do slot.cacheValid = false end
            end
        end




        page.RefreshForIndex = function(self)
            local db = DF.db[GUI.SelectedMode]
            if not db then return end
            DoBuild(self)
        end









        page.GetIndexEntries = function(self)
            local mode = GUI.SelectedMode
            local db = DF.db[mode]
            if not db then return nil end
            if GUI.PageCacheKeys and GUI.PageCacheKeys[self.tabName] then return nil end
            local build
            if self.builtForMode == mode then
                build = self
            elseif self._modeBuilds then
                build = self._modeBuilds[mode]
            end
            if not build or not build.cacheValid or build.builtForMode ~= mode then return nil end
            if not self.singleModeBuild and not BuildDbMatches(build, db) then return nil end
            if build.builtForDisabled ~= GUI:IsTabDisabledForCurrentMode(self.tabName) then return nil end
            return build._searchEntries
        end






        page.RefreshStates = function(self) return GUI.PageRefreshStates(self) end
    end
    



    GUI._trashFrame = CreateFrame("Frame")
    GUI._trashFrame:Hide()







    function GUI:InvalidateAllPages(mode)
        if not self.Pages then return end
        for _, page in pairs(self.Pages) do
            if page.Invalidate then page:Invalidate(mode) end
        end
    end



    function GUI:InvalidatePage(name)
        local page = self.Pages[name]
        if page and page.Invalidate then page:Invalidate() end
    end


    if DF.SetupGUIPages then
        DF:SetupGUIPages(GUI, CreateCategory, CreateSubTab, BuildPage)
    end
    

    if DF.AutoProfilesUI and DF.AutoProfilesUI.SetupEditingBanner then
        DF.AutoProfilesUI:SetupEditingBanner()
    end
    

    GUI:UpdateTabLayout()

    UpdateThemeColors()


    GUI:UpdateTabAvailability()



    local first = GUI:FirstTabInView()
    if first then SelectTab(first) end
end
















local origToggleGUI = DF.ToggleGUI
function DF:ToggleGUI(...)
    local f = DF.GUIFrame
    if f and f:IsShown() then
        if f.fxOut and f.fxOut:IsPlaying() then
            GUI.Fx.FadeIn(f, 0.3)
            return
        end
        GUI.Fx.FadeOut(f, 0.25, function() f:Hide() end)
        return
    end
    return origToggleGUI(self, ...)
end
























do
    local function ReplaceInPlace(dst, src, seen)
        if seen[dst] then return end
        seen[dst] = true
        for k, v in pairs(src) do
            local cur = rawget(dst, k)
            if type(v) == "table" and type(cur) == "table" and cur ~= v then
                ReplaceInPlace(cur, v, seen)
            else
                dst[k] = v
            end
        end
        for k in pairs(dst) do
            if src[k] == nil then dst[k] = nil end
        end
    end

    local origCopySectionSettingsRaw = DF.CopySectionSettingsRaw
    if origCopySectionSettingsRaw then
        function DF:CopySectionSettingsRaw(prefixes, srcMode, ...)
            local db = DF.db
            local destMode = ((srcMode or "party") == "party") and "raid" or "party"
            local dest = db and db[destMode]
            if type(dest) ~= "table" then
                return origCopySectionSettingsRaw(self, prefixes, srcMode, ...)
            end
            local mt = getmetatable(dest)
            local real = (mt and mt.__realTable) or dest



            local owns = DF.SectionOwnsKey
            local before
            for k, v in pairs(real) do
                if type(v) == "table" and (not owns or owns(DF, prefixes, k)) then
                    before = before or {}
                    before[k] = v
                end
            end
            local r1, r2 = origCopySectionSettingsRaw(self, prefixes, srcMode, ...)
            if before then
                for k, old in pairs(before) do
                    local new = rawget(real, k)
                    if type(new) == "table" and new ~= old then
                        ReplaceInPlace(old, new, {})
                        real[k] = old
                    end
                end
            end
            return r1, r2
        end
    end
end
