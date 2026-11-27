local addonName, NS = ...
local UI = NS.__DandersUI
if not UI then return end






















local S = UI._state
local P = UI._priv
local C_BACKGROUND, C_TEXT, C_TEXT_DIM =
      UI.Colors.background, UI.Colors.text, UI.Colors.textDim




local C_ELEMENT, C_BORDER = UI.Colors.element, UI.Colors.border
local ResolveRowHeight = UI.ResolveRowHeight
local SnapLen = UI.SnapLen
local CreateElementBackdrop = UI._priv.CreateElementBackdrop



local PLATE = UI.PopoutRow
local POPOUT_PAD = UI.PopoutPad


local INFO_BANNER_TONES = P.INFO_BANNER_TONES
local AddTooltipLines = P.AddTooltipLines

local CURSOR_LIFT_X, CURSOR_LIFT_Y = P.CURSOR_LIFT_X, P.CURSOR_LIFT_Y

local ICON_PATH = UI.MEDIA .. "Icons\\"

local CreateFrame, GameTooltip, UIParent = CreateFrame, GameTooltip, UIParent
local C_Timer, Spell, _G = C_Timer, Spell, _G
local ipairs, type, pcall = ipairs, type, pcall
local format, strsplit, string = string.format, strsplit, string
local math, table = math, table





























local function ContentInsetX(group)



    local pad = (group and group.padding) or UI.SettingsBox.pad
    if group and group.bandStyle then return pad + PLATE.padX end
    return pad
end




























function UI:NotifyLayoutHidden(widget)
    if type(widget) ~= "table" then return end



    local fn = rawget(widget, "_OnLayoutHidden")
    if type(fn) == "function" then fn(widget) end
end



local function notifyHidden(widget)
    UI.NotifyLayoutHidden(UI, widget)
end




















local function EntryVisible(group, entry, index, layoutDB, ignoreHostHidden)
    if group.collapsed and index > 1 then return false end
    local w = entry and entry.widget
    if not w then return false end





    if entry.hostHidden and not ignoreHostHidden then return false end



    if entry.filterHidden then return false end
    if w.hideOn and layoutDB and w.hideOn(layoutDB) then return false end


    if rawget(w, "layoutSkip") then return false end
    return true
end

function UI:CreateSettingsGroup(parent, width, opts)













    if type(opts) == "boolean" then opts = { collapsible = opts } end
    opts = opts or {}




    local host = self

    local group = CreateFrame("Frame", nil, parent, "BackdropTemplate")



    group:SetSize(width or UI.SettingsBox.group, 10)
    group.groupChildren = {}
    group.isSettingsGroup = true
    group.collapsible = opts.collapsible or false
    group.showSummary = opts.showSummary or false



    group.collapseKey = opts.collapseKey
    group.collapsed = false



    group.bandStyle = (opts.bandStyle and not opts.chromeless) or false


























    local innerColumns = tonumber(opts.innerColumns)
    group.innerColumns = (innerColumns and innerColumns >= 2) and math.floor(innerColumns) or nil



















    local padding
    if type(opts.padding) == "number" then
        padding = opts.padding
    elseif opts.bandStyle and not opts.chromeless then
        padding = POPOUT_PAD
    else
        padding = UI.SettingsBox.pad
    end
    local margin = 10
    group.padding = padding
    group.margin = margin


































    if opts.bandStyle and not opts.chromeless then
        local plate = CreateFrame("Frame", nil, group, "BackdropTemplate")
        plate:SetFrameLevel(group:GetFrameLevel())



        plate:SetPoint("TOPLEFT", group, "TOPLEFT", 0, 0)
        plate:SetPoint("BOTTOMRIGHT", group, "BOTTOMRIGHT", 0, 0)
        plate:Show()
        group.bandPlate = plate

        local style = UI.ResolveSurfaceStyle(host, opts.surface)
        if style then
            UI:ApplyRoundedChrome(plate, {
                radius      = style.radius,
                borderWidth = style.rowBorderWidth or style.borderWidth,
                fill        = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, PLATE.restFill },
                border      = { C_BORDER.r, C_BORDER.g, C_BORDER.b, PLATE.restBorder },
            })
        else
            CreateElementBackdrop(plate, {
                bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, PLATE.restFill },
                borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, PLATE.restBorder },
            })
        end
    elseif not opts.chromeless then
        local style = UI.ResolveSurfaceStyle(host, opts.surface)
        if style then
            UI:ApplyRoundedChrome(group, {
                radius      = style.radius,



                borderWidth = style.rowBorderWidth or style.borderWidth,
                fill        = { 1, 1, 1, 0.03 },
                border      = { 1, 1, 1, 0.08 },
            })
        else
            CreateElementBackdrop(group, {
                bgColor     = { 1, 1, 1, 0.03 },
                borderColor = { 1, 1, 1, 0.08 },
            })
        end
    end




    local function CollapsedGroups()
        if host.GetCollapsedGroups then return host:GetCollapsedGroups() end
    end


    if group.collapsible then
        local collapseBar = CreateFrame("Button", nil, group)
        collapseBar:SetHeight(14)
        collapseBar:SetPoint("BOTTOMLEFT", group, "BOTTOMLEFT", 1, 1)
        collapseBar:SetPoint("BOTTOMRIGHT", group, "BOTTOMRIGHT", -1, 1)

        local barBg = collapseBar:CreateTexture(nil, "BACKGROUND")
        barBg:SetAllPoints()
        barBg:SetColorTexture(1, 1, 1, 0.03)

        local barIcon = collapseBar:CreateTexture(nil, "OVERLAY")
        barIcon:SetSize(12, 12)
        barIcon:SetPoint("CENTER", 0, 0)


        barIcon:SetTexture(ICON_PATH .. "expand_more.png")
        barIcon:SetRotation(math.pi)
        barIcon:SetVertexColor(1, 1, 1, 0.5)

        collapseBar:SetScript("OnEnter", function()
            barBg:SetColorTexture(1, 1, 1, 0.06)
            barIcon:SetVertexColor(1, 1, 1, 0.85)
        end)
        collapseBar:SetScript("OnLeave", function()
            barBg:SetColorTexture(1, 1, 1, 0.03)
            barIcon:SetVertexColor(1, 1, 1, 0.5)
        end)
        collapseBar:SetScript("OnClick", function()
            group.collapsed = true
            local headerText = group.headerWidget and group.headerWidget.text and group.headerWidget.text:GetText()
            local stateKey = group.collapseKey or headerText
            if stateKey then
                local saved = CollapsedGroups()
                if saved then saved[stateKey] = true end
            end
            if group.collapseArrow then
                group.collapseArrow:SetTexture(ICON_PATH .. "chevron_right.png")
            end


            host:Call("onSectionToggled", stateKey, false)
            local pageChild = group:GetParent()
            if pageChild and pageChild.RefreshStates then pageChild.RefreshStates() end
        end)

        collapseBar:Hide()
        group.collapseBar = collapseBar
    end















    group._OnLayoutHidden = function(self)
        for _, entry in ipairs(self.groupChildren) do
            notifyHidden(entry and entry.widget)
        end
    end


















    group.SetChildHidden = function(self, widget, hidden)
        if not widget then return self end
        for _, entry in ipairs(self.groupChildren) do
            if entry.widget == widget then


                entry.hostHidden = hidden and true or nil
                return self
            end
        end
        return self
    end





    group.SetChildFiltered = function(self, widget, filtered)
        if not widget then return self end
        for _, entry in ipairs(self.groupChildren) do
            if entry.widget == widget then
                entry.filterHidden = filtered and true or nil
                return self
            end
        end
        return self
    end
    group.ClearChildFilter = function(self)
        for _, entry in ipairs(self.groupChildren) do entry.filterHidden = nil end
        return self
    end

























    group.CountVisibleChildren = function(self, opts)
        local layoutDB = host:Call("getSettingsDB")
        local ignoreHost = opts and opts.ignoreHostHidden
        local skip = opts and opts.skip
        local n = 0
        for i, entry in ipairs(self.groupChildren) do
            if EntryVisible(self, entry, i, layoutDB, ignoreHost)
               and not (skip and skip(entry.widget)) then
                n = n + 1
            end
        end
        return n
    end


    group.AddWidget = function(self, widget, height)
        widget:SetParent(self)



        widget._slotHeightExplicit = (height ~= nil) or nil
        table.insert(self.groupChildren, {
            widget = widget,
            height = ResolveRowHeight(widget, height),
        })

        widget.settingsGroup = self


        if self.collapsible and #self.groupChildren == 1 and widget.text then
            self.headerWidget = widget


            local headerText = widget.text:GetText()
            local stateKey = self.collapseKey or headerText
            local savedStates = CollapsedGroups()
            if stateKey and savedStates and savedStates[stateKey] then
                self.collapsed = true
            else
                self.collapsed = false
            end


            widget.text:ClearAllPoints()
            widget.text:SetPoint("BOTTOMLEFT", widget, "BOTTOMLEFT", 14, 2)


            local arrow = widget:CreateTexture(nil, "OVERLAY")
            arrow:SetSize(10, 10)
            arrow:SetPoint("RIGHT", widget.text, "LEFT", -2, 0)
            arrow:SetTexture(self.collapsed and (ICON_PATH .. "chevron_right.png") or (ICON_PATH .. "expand_more.png"))
            local c = host:GetAccent()
            arrow:SetVertexColor(c.r, c.g, c.b)
            self.collapseArrow = arrow





            arrow.ApplyThemeColor = function(c)
                if c then arrow:SetVertexColor(c.r, c.g, c.b) end
            end


            arrow.UpdateTheme = function()
                arrow.ApplyThemeColor(host:GetAccent())
            end
            if not parent.ThemeListeners then parent.ThemeListeners = {} end
            table.insert(parent.ThemeListeners, arrow)


            widget:EnableMouse(true)
            widget:SetScript("OnMouseDown", function()
                self.collapsed = not self.collapsed

                if stateKey then
                    local saved = CollapsedGroups()

                    if saved then saved[stateKey] = self.collapsed or nil end
                end
                arrow:SetTexture(self.collapsed and (ICON_PATH .. "chevron_right.png") or (ICON_PATH .. "expand_more.png"))



                host:Call("onSectionToggled", stateKey, not self.collapsed)
                local pageChild = self:GetParent()
                if pageChild and pageChild.RefreshStates then pageChild.RefreshStates() end
            end)


            widget:SetScript("OnEnter", function()
                arrow:SetVertexColor(1, 1, 1)
            end)
            widget:SetScript("OnLeave", function()
                local nc = host:GetAccent()
                arrow:SetVertexColor(nc.r, nc.g, nc.b)
            end)
        end

        return widget
    end


    group.LayoutChildren = function(self)



        local padding = SnapLen(self, self.padding)
        local y = -padding
        local visibleCount = 0




        local plateTop = nil






        local innerWidth = SnapLen(self, (self:GetWidth() or 0) - (padding * 2))














        local plateInset = self.bandStyle and padding or 0
        local contentInset = SnapLen(self, ContentInsetX(self))
        local contentWidth = SnapLen(self, (self:GetWidth() or 0) - (contentInset * 2))
        local canSize = contentWidth > 0














        local columns = rawget(self, "innerColumns") or 1
        if columns < 1 then columns = 1 end
        local colGap = (columns > 1) and SnapLen(self, UI.SettingsBox.innerGap) or 0
        local colWidth = contentWidth
        if columns > 1 then
            colWidth = SnapLen(self, (contentWidth - colGap * (columns - 1)) / columns)
        end





        local layoutDB = host:Call("getSettingsDB")
        local function entryVisible(entry, index)
            return EntryVisible(self, entry, index, layoutDB)
        end












        local place, placed = {}, {}
        do
            local row, col = 1, 1
            for i, entry in ipairs(self.groupChildren) do


                if entry.widget then
                    entry.widget._rowTightened, entry.widget._rowNextKind = false, nil
                end
                if entryVisible(entry, i) then
                    local w = entry.widget


                    local full = (columns == 1) or rawget(w, "fullRow") or (w.rowKind == "header")
                    if full then
                        if col > 1 then row, col = row + 1, 1 end
                        place[i] = { row = row, col = 1, full = true }
                        row, col = row + 1, 1
                    else
                        place[i] = { row = row, col = col, full = false }
                        col = col + 1
                        if col > columns then row, col = row + 1, 1 end
                    end
                    placed[#placed + 1] = i
                end
            end
        end




        local rowHeights = {}
        for n, i in ipairs(placed) do
            local entry = self.groupChildren[i]
            local widget = entry.widget
            local height = entry.height
            local p = place[i]













            local kind = widget.rowKind
            widget._rowTightened, widget._rowNextKind = false, nil
            if kind and UI.RowCompact[kind] then
                for m = n + 1, #placed do
                    local q = place[placed[m]]



                    if q.row > p.row and (p.full or q.full or q.col == p.col) then






                        local nextWidget = self.groupChildren[placed[m]].widget
                        widget._rowNextKind = nextWidget.rowKind or "<none>"
                        if nextWidget.rowKind == kind then
                            height = height - (UI.RowGap - UI.RowGapTight)
                            widget._rowTightened = true
                        end
                        break
                    end
                end
            end

            if not rowHeights[p.row] or height > rowHeights[p.row] then
                rowHeights[p.row] = height
            end
        end
        local rowCount = #placed > 0 and place[placed[#placed]].row or 0





















        local plateAfterRow = place[1] and place[1].row or 0
        local function OpenPlate()
            if self.bandStyle and plateTop == nil and not self.collapsed then
                plateTop = y
                y = y - padding
            end
        end




        if plateAfterRow == 0 and #self.groupChildren > 0 then OpenPlate() end




        local rowY = {}
        for r = 1, rowCount do
            rowY[r] = y
            y = y - (rowHeights[r] or 0)
            if r == plateAfterRow then OpenPlate() end
        end

        for i, entry in ipairs(self.groupChildren) do
            local widget = entry.widget
            local p = place[i]
            if p then
                widget:ClearAllPoints()









                local outside = self.bandStyle and p.row <= plateAfterRow
                local originX = outside and padding or contentInset
                local fullWidth = outside and innerWidth or contentWidth
                local x = originX
                if p.col > 1 then x = SnapLen(self, originX + (p.col - 1) * (colWidth + colGap)) end
                widget:SetPoint("TOPLEFT", self, "TOPLEFT", x, SnapLen(self, rowY[p.row]))

                if canSize then widget:SetWidth(p.full and fullWidth or colWidth) end
                widget:Show()
                visibleCount = visibleCount + 1
            else










                local wasShown = widget.IsShown and widget:IsShown()
                widget:Hide()
                if wasShown then notifyHidden(widget) end
            end
        end







        local plate = rawget(self, "bandPlate")
        if plate then
            plate:ClearAllPoints()
            if plateTop then




                plate:SetPoint("TOPLEFT", self, "TOPLEFT", plateInset, SnapLen(self, plateTop))
                plate:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -plateInset, 0)
                plate:Show()
            else
                plate:Hide()
            end
        end


        if self.collapsible then
            if self.collapsed then
                if self.showSummary then

                    if not self.collapseSummary then
                        self.collapseSummary = self:CreateFontString(nil, "OVERLAY")







                        local setFont = host:Hook("safeSetFont")
                        local handled = false
                        if setFont then
                            local ok, res = pcall(setFont, self.collapseSummary, nil, 9, "")
                            handled = ok and res ~= false
                        end
                        if not handled then
                            pcall(self.collapseSummary.SetFont, self.collapseSummary, "Fonts\\FRIZQT__.TTF", 9, "")
                        end
                        self.collapseSummary:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b, 0.5)
                        self.collapseSummary:SetJustifyH("LEFT")
                        self.collapseSummary:SetWordWrap(true)
                    end


                    local labels = {}
                    for i = 2, #self.groupChildren do
                        local w = self.groupChildren[i].widget

                        for _, region in ipairs({w:GetRegions()}) do
                            if region.GetText and region:GetText() and region:GetText() ~= "" then
                                labels[#labels + 1] = region:GetText()
                                break
                            end
                        end
                    end

                    local summaryText = table.concat(labels, "  \194\183  ")
                    self.collapseSummary:SetText(summaryText)
                    self.collapseSummary:ClearAllPoints()
                    self.collapseSummary:SetPoint("TOPLEFT", self, "TOPLEFT", padding, SnapLen(self, y))
                    self.collapseSummary:SetWidth(innerWidth)
                    self.collapseSummary:Show()

                    local summaryHeight = self.collapseSummary:GetStringHeight() or 12
                    y = y - summaryHeight - 2
                else
                    if self.collapseSummary then self.collapseSummary:Hide() end
                end

                if self.collapseBar then self.collapseBar:Hide() end
            else
                if self.collapseSummary then self.collapseSummary:Hide() end
                if self.collapseBar then
                    self.collapseBar:Show()
                    y = y - self.collapseBar:GetHeight()
                end
            end
        end





        local totalHeight = SnapLen(self, math.abs(y) + padding)
        if totalHeight < 1 then totalHeight = 1 end
        self:SetHeight(totalHeight)

        self.calculatedHeight = totalHeight + self.margin

        return self.calculatedHeight
    end


    group.RefreshChildStates = function(self)
        local db = host:Call("getSettingsDB")
        if not db then return end
































        local hasGroupGate = self.disableChildrenOn ~= nil
        local groupOff = hasGroupGate and self.disableChildrenOn(db) or false

        for _, entry in ipairs(self.groupChildren) do
            local widget = entry.widget
            if widget.SetEnabled and (widget.disableOn or hasGroupGate) then
                local shouldDisable = (widget.disableOn and widget.disableOn(db)) or false
                if groupOff and not rawget(widget, "isSectionHeader")
                            and not rawget(widget, "keepEnabled") then
                    shouldDisable = true
                end
                widget:SetEnabled(not shouldDisable)



                rawset(widget, "dfGreyed", shouldDisable and true or nil)
            end
            if widget.refreshContent and widget:IsShown() then
                widget:refreshContent(db)
            end
        end
    end



















    group.RefreshChildValues = function(self)
        for _, entry in ipairs(self.groupChildren) do
            local widget = entry.widget
            if widget and widget.refreshValue then
                widget:refreshValue()
            end
        end
    end

    return group
end















function UI:GroupInnerWidth(group)
    local fallback = UI.PopoutContentWidth
    if not group then return fallback end
    return math.max(40, (group:GetWidth() or fallback) - 2 * ContentInsetX(group))
end






function UI:LinkHoverColor(c)
    c = c or self:GetAccent() or { r = 1, g = 1, b = 1 }
    local t = 0.45
    return { r = c.r + (1 - c.r) * t, g = c.g + (1 - c.g) * t, b = c.b + (1 - c.b) * t }
end










function UI:GetToneColor(toneName)
    local t = INFO_BANNER_TONES[toneName] or INFO_BANNER_TONES.caution
    return t.accent or t.iconColor or t.textColor or {1, 1, 1}
end

function UI:ToneHex(toneName)
    local t = INFO_BANNER_TONES[toneName] or INFO_BANNER_TONES.caution
    local c = t.accent or t.iconColor or t.textColor or {1, 1, 1}
    return string.format("ff%02x%02x%02x",
        math.floor((c[1] or 1) * 255 + 0.5),
        math.floor((c[2] or 1) * 255 + 0.5),
        math.floor((c[3] or 1) * 255 + 0.5))
end





local function ParseHTMLSegments(s)
    local segs = {}
    local function addWords(chunk)
        local pos = 1
        while pos <= #chunk do
            local nl = chunk:find("\n", pos, true)
            local line = nl and chunk:sub(pos, nl - 1) or chunk:sub(pos)
            for _, w in ipairs({ strsplit(" ", line) }) do
                if #w > 0 then segs[#segs + 1] = { type = "word", text = w } end
            end
            if nl then
                segs[#segs + 1] = { type = "newline" }
                pos = nl + 1
            else
                break
            end
        end
    end
    local rem = s
    while #rem > 0 do
        local pre, color, data, lt, rest =
            rem:match("^(.-)|c(%x%x%x%x%x%x%x%x)|H([^|]*)|h([^|]*)|h|r(.*)")
        if pre ~= nil then
            addWords(pre)
            segs[#segs + 1] = { type = "link", text = lt, data = data, color = color }
            rem = rest or ""
        else
            addWords(rem)
            break
        end
    end
    return segs
end










local function FlowSpaceWidth(host, tmpl, sizePx)
    tmpl = tmpl or "DFFontHighlightSmall"
    if not S._flowProbe then
        S._flowProbe = UIParent:CreateFontString(nil, "OVERLAY")
    end
    if sizePx then
        host:SetSettingsFont(S._flowProbe, sizePx, "")
    else
        S._flowProbe:SetFontObject(_G[tmpl] or _G.GameFontHighlight)
    end




    local N = 12
    S._flowProbe:SetText("m" .. string.rep(" m", N)); local wA = S._flowProbe:GetStringWidth()
    S._flowProbe:SetText("m" .. string.rep("m", N));  local wB = S._flowProbe:GetStringWidth()
    S._flowProbe:SetText("")
    local sp = (wA - wB) / N
    if not sp or sp <= 0 then sp = 3 end





    return sp
end

























function UI:CreateDisabledOverlay(parent, opts)
    opts = opts or {}
    local L = self.hooks.L
    local overlay = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    overlay:SetFrameLevel((parent:GetFrameLevel() or 0) + 50)
    overlay:EnableMouse(true)

    local bg = overlay:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b, 0.85)

    local label = overlay:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    label:SetPoint("CENTER", 0, 10)
    label:SetText(opts.label or "")
    label:SetTextColor(0.6, 0.6, 0.6, 1)
    overlay.Label = label

    local sub = overlay:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    sub:SetPoint("TOP", label, "BOTTOM", 0, -4)
    sub:SetText(L["Enable the checkbox above to use"])
    sub:SetTextColor(0.45, 0.45, 0.45, 1)
    overlay.SubLabel = sub

    return overlay
end

function UI:CreateInfoBanner(parent, opts)
    opts = opts or {}
    local host = self






    local tipFn = opts.dismissKey and host:Hook("tipStore")
    local tipStore = tipFn and tipFn() or nil
    local closeRoom = tipStore and 22 or 0

    local banner = CreateFrame("Frame", nil, parent, "BackdropTemplate")


    CreateElementBackdrop(banner)


    banner:SetHeight(opts.minHeight or 34)


    local icon = banner:CreateTexture(nil, "OVERLAY")
    icon:SetPoint("TOPLEFT", 12, -10)
    icon:SetSize(22, 22)
    banner.icon = icon





    local fontTemplate = opts.fontTemplate or "DFFontHighlight"
    local body = banner:CreateFontString(nil, "OVERLAY", fontTemplate)
    if not opts.fontTemplate then


        host:SetSettingsFont(body, 11, "")
    end



    body:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, -5)
    body:SetPoint("RIGHT", banner, "RIGHT", -12 - closeRoom, 0)
    body:SetJustifyH("LEFT")
    body:SetJustifyV("TOP")
    body:SetWordWrap(true)
    body:SetNonSpaceWrap(true)
    if body.SetMaxLines then body:SetMaxLines(0) end
    banner.body = body

    banner.layoutHeight = (opts.minHeight or 28) + 6

    local cachedH, recomputing = nil, false






    local function TriggerHostRelayout()
        if host.RelayoutHost then host:RelayoutHost(banner, banner.layoutHeight) end
    end

    local function MeasureContent()
        if banner._isHTML then



            return math.max(18, banner._DoFlowLayout and banner._DoFlowLayout() or 18)
        end
        return math.max(18, body:GetStringHeight())
    end

    local pending = false




    local deferredWhileHidden = false
    local function DoRecomputeHeight()
        pending = false
        if recomputing then return end

        if banner._folded then return end








        if not banner:IsVisible() then
            deferredWhileHidden = true
            return
        end
        local h = math.ceil(MeasureContent())







        local newH = SnapLen(banner, math.max(opts.minHeight or 28, h + 22))
        if cachedH ~= newH then
            cachedH = newH
            recomputing = true
            banner:SetHeight(newH)
            banner.layoutHeight = newH + 6
            TriggerHostRelayout()
            recomputing = false
        end




        if not banner._secondPassDone then
            banner._secondPassDone = true
            if C_Timer and C_Timer.After then
                C_Timer.After(0, DoRecomputeHeight)
            end
        end
    end





    local function RecomputeHeight()
        banner._secondPassDone = false
        if pending then return end
        pending = true
        if C_Timer and C_Timer.After then
            C_Timer.After(0, DoRecomputeHeight)
        else
            DoRecomputeHeight()
        end
    end









    if not opts.staticHeight then





        local lastMeasuredWidth
        banner:SetScript("OnSizeChanged", function(self, w, _)
            if w == lastMeasuredWidth then return end
            lastMeasuredWidth = w
            RecomputeHeight()
        end)





        banner:HookScript("OnShow", function()
            if deferredWhileHidden then
                deferredWhileHidden = false
                cachedH = nil
                lastMeasuredWidth = nil
                RecomputeHeight()
            end
        end)
    end
    banner._RecomputeHeight = RecomputeHeight

    function banner:SetIconTexture(path)
        self.icon:SetTexture(path)
    end

    function banner:SetIconColor(r, g, b)
        self.icon:SetVertexColor(r or 1, g or 1, b or 1)
    end

    function banner:SetIcon(path, r, g, b)
        self:SetIconTexture(path)
        if r then self:SetIconColor(r, g, b) end
    end

    function banner:SetTone(toneName)
        local tone = INFO_BANNER_TONES[toneName]
        if not tone then return end
        self._tone = toneName

        if self._folded then return end
        if tone.bg then self:SetBackdropColor(tone.bg[1], tone.bg[2], tone.bg[3], tone.bg[4] or 1) end
        if tone.useThemeBorder then
            local tc = host:GetAccent() or {r = 1, g = 1, b = 1}
            self:SetBackdropBorderColor(tc.r, tc.g, tc.b, tone.borderAlpha or 1)

            if not self._themeRegistered then
                self._themeRegistered = true
                local p = self:GetParent()
                if p then
                    p.ThemeListeners = p.ThemeListeners or {}
                    table.insert(p.ThemeListeners, self)
                end
            end
        elseif tone.border then
            self:SetBackdropBorderColor(tone.border[1], tone.border[2], tone.border[3], tone.border[4] or 1)
        end
        if tone.icon then
            self:SetIconTexture(ICON_PATH .. tone.icon .. ".png")
        end
        if tone.iconColor then
            self:SetIconColor(tone.iconColor[1], tone.iconColor[2], tone.iconColor[3])
        else
            self:SetIconColor(1, 1, 1)
        end
        if tone.textColor then
            self.body:SetTextColor(tone.textColor[1], tone.textColor[2], tone.textColor[3])
        end
    end

    function banner:SetText(text, color)
        text = text or ""





        if not self._isHTML and self._plainText == text then
            if color then
                local r = color[1] or color.r
                local g = color[2] or color.g
                local b = color[3] or color.b
                if r then self.body:SetTextColor(r, g, b) end
            end
            return
        end
        self._plainText = text

        if self._flowWidgets then
            for _, w in ipairs(self._flowWidgets) do w:Hide() end
        end
        self._isHTML = false
        self.body:SetShown(not self._folded)
        self.body:SetText(text)
        if color then
            local r = color[1] or color.r
            local g = color[2] or color.g
            local b = color[3] or color.b
            if r then self.body:SetTextColor(r, g, b) end
        end
        cachedH = nil
        banner._secondPassDone = false
        RecomputeHeight()
    end




    function banner:SetContent(title, body)
        self._contentTitle, self._contentBody = title, body
        if title and title ~= "" then
            local tc = host:GetAccent() or { r = 1, g = 1, b = 1 }
            local hex = string.format("ff%02x%02x%02x",
                math.floor(tc.r * 255), math.floor(tc.g * 255), math.floor(tc.b * 255))
            self:SetText("|c" .. hex .. title .. ":|r " .. (body or ""))
        else
            self:SetText(body or "")
        end
        if not self._themeRegistered then
            self._themeRegistered = true
            local p = self:GetParent()
            if p then
                p.ThemeListeners = p.ThemeListeners or {}
                table.insert(p.ThemeListeners, self)
            end
        end
    end

    function banner:UpdateTheme()
        if self._tone then self:SetTone(self._tone) end
        if self._contentTitle ~= nil or self._contentBody ~= nil then
            self:SetContent(self._contentTitle, self._contentBody)
        end
    end















    local FLOW_LINE_H = 14


    local flowSpaceW = FlowSpaceWidth(host, fontTemplate, (not opts.fontTemplate) and 11 or nil)
    local function DoFlowLayout()
        if not banner._flowSegs then return 0 end
        local availW = banner:GetWidth() - (12 + 18 + 8) - 12 - closeRoom
        if availW < 20 then return FLOW_LINE_H end
        local x, lineY = 0, -3
        for _, seg in ipairs(banner._flowSegs) do
            if seg.type == "newline" then
                x = 0; lineY = lineY - FLOW_LINE_H - 2
            elseif seg._widget then
                local w = seg._w



                local isPunct = seg.type == "word" and seg.text:match("^[%.%,%;%:%!%?%)%]%}]+$") and true or false
                local gap = (x > 0 and not isPunct) and flowSpaceW or 0
                if x > 0 and (x + gap + w) > availW then
                    x = 0; lineY = lineY - FLOW_LINE_H - 2; gap = 0
                end
                seg._widget:ClearAllPoints()
                seg._widget:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8 + x + gap, lineY)
                x = x + gap + w
            end
        end
        return math.abs(lineY - (-3)) + FLOW_LINE_H
    end
    banner._DoFlowLayout = DoFlowLayout

    function banner:SetHTML(text, onLinkClick)
        text = text or ""



        local _tc = host:GetAccent() or {r = 1, g = 0.82, b = 0}
        local themeKey = string.format("%.3f,%.3f,%.3f", _tc.r or 1, _tc.g or 1, _tc.b or 1)







        if self._isHTML and self._htmlText == text and self._htmlThemeKey == themeKey then
            self._onLinkClick = onLinkClick
            return
        end
        self._htmlThemeKey = themeKey
        self._htmlText = text
        self._onLinkClick = onLinkClick
        self._isHTML = true
        self.body:Hide()


        if self._flowWidgets then
            for _, w in ipairs(self._flowWidgets) do w:Hide() end
        end
        self._flowWidgets = {}

        local tc = host:GetAccent() or {r = 1, g = 0.82, b = 0}
        local segs = ParseHTMLSegments(self._htmlText)
        self._flowSegs = segs

        for _, seg in ipairs(segs) do
            if seg.type == "word" then
                local fs = self:CreateFontString(nil, "OVERLAY", fontTemplate)
                if not opts.fontTemplate then host:SetSettingsFont(fs, 11, "") end
                fs:SetText(seg.text)
                fs:SetTextColor(0.85, 0.85, 0.85)
                seg._w = fs:GetStringWidth()










                fs:SetHeight(FLOW_LINE_H)
                seg._widget = fs
                self._flowWidgets[#self._flowWidgets + 1] = fs
            elseif seg.type == "link" then
                local btn = CreateFrame("Button", nil, self)
                local fs = btn:CreateFontString(nil, "OVERLAY", fontTemplate)
                if not opts.fontTemplate then host:SetSettingsFont(fs, 11, "") end





                fs:SetPoint("LEFT", btn, "LEFT", 0, 0)
                fs:SetJustifyH("LEFT")
                fs:SetText(seg.text)
                fs:SetTextColor(tc.r, tc.g, tc.b)



                local rawW = fs:GetStringWidth()
                btn:SetSize(math.ceil(rawW), FLOW_LINE_H)
                btn:SetScript("OnEnter", function()
                    local h = host:LinkHoverColor(host:GetAccent() or tc)
                    fs:SetTextColor(h.r, h.g, h.b)
                end)
                btn:SetScript("OnLeave", function()
                    local c = host:GetAccent() or tc
                    fs:SetTextColor(c.r, c.g, c.b)
                end)
                local segData = seg.data
                btn:SetScript("OnClick", function()
                    if self._onLinkClick then
                        local _, pageId = strsplit(":", segData)
                        self._onLinkClick(pageId or segData)
                    end
                end)
                seg._widget = btn
                seg._w = rawW
                self._flowWidgets[#self._flowWidgets + 1] = btn
            end
        end

        DoFlowLayout()
        if self._folded then
            for _, w in ipairs(self._flowWidgets) do w:Hide() end
        end
        cachedH = nil
        banner._secondPassDone = false
        RecomputeHeight()
    end


    if opts.tone then banner:SetTone(opts.tone) end
    if opts.iconTexture then banner:SetIconTexture(opts.iconTexture) end
    if opts.iconColor then banner:SetIconColor(opts.iconColor[1], opts.iconColor[2], opts.iconColor[3]) end
    if opts.html then
        banner:SetHTML(opts.text, opts.onLinkClick)
    elseif opts.text then
        banner:SetText(opts.text, opts.textColor)
    end








    if tipStore then
        local L = host.hooks.L
        local key = opts.dismissKey
        local modeFn = host:Hook("tipMode")
        local CHIP_H = 24
        local staticH, staticLayoutH
        local ownFixed, ownPreferred = banner.fixedRowHeight, banner.preferredHeight



        local function Kind()
            local tone = banner._tone
            if opts.notice then return "notice" end
            if tone == "caution" or tone == "warning" or tone == "danger" then return "warning" end
            return "tip"
        end

        local close = host:CreateCloseButton(banner, {
            size = 18,
            onClick = function()
                tipStore[key] = true
                banner:ApplyTipState()
            end,
        })
        close:SetPoint("TOPRIGHT", banner, "TOPRIGHT", -6, -6)


        close:HookScript("OnEnter", function(self)
            local kind = Kind()
            host:ShowTooltip(self, {
                title = (kind == "notice" and L["Hide notice"]) or (kind == "warning" and L["Hide warning"])
                    or L["Hide tip"],
                lines = { { text = L["It shrinks to an icon you can hover or click to bring back."], hint = true } },
            })
        end)
        close:HookScript("OnLeave", function() host:HideTooltip() end)
        banner.closeButton = close




        local toneDef = INFO_BANNER_TONES[banner._tone or "info"] or {}
        local chip = CreateFrame("Button", nil, banner, "BackdropTemplate")
        chip:SetSize(CHIP_H, CHIP_H)
        host:StyleButton(chip, {
            ghost = true, width = CHIP_H, height = CHIP_H,
            icon = toneDef.icon and { texture = ICON_PATH .. toneDef.icon .. ".png", size = 18 } or nil,
        })

        chip:SetPoint("TOPRIGHT", banner, "TOPRIGHT", 0, 0)
        chip:Hide()




        chip:HookScript("OnEnter", function(self)
            local t = banner._isHTML and banner._htmlText or banner._plainText or ""
            t = t:gsub("|H.-|h(.-)|h", "%1"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            local kind = Kind()
            local title = (kind == "notice" and L["Notice"]) or (kind == "warning" and L["Warning"])
                or L["Tip"]
            host:ShowTooltip(self, { title = title, lines = {
                t, " ", { text = L["Click to show the full banner on the page again."], hint = true },
            } })
        end)
        chip:HookScript("OnLeave", function() host:HideTooltip() end)
        chip:SetScript("OnClick", function()
            tipStore[key] = false
            banner:ApplyTipState()
        end)
        banner.tipChip = chip




        function banner:ApplyTipState()
            local mode = (not opts.notice and modeFn) and modeFn() or "show"
            local choice = tipStore[key]
            local off = (mode == "off")
            local folded = off or choice == true or (mode == "fold" and choice ~= false)
            if self._folded == folded and self._tipsOff == off then return end
            self._folded, self._tipsOff = folded, off
            self.icon:SetShown(not folded)
            close:SetShown(not folded)
            if not self._chipAway then chip:SetShown(folded and not off) end
            if self._isHTML then
                for _, w in ipairs(self._flowWidgets or {}) do w:SetShown(not folded) end
            else
                self.body:SetShown(not folded)
            end
            if folded then


                self:SetBackdropColor(0, 0, 0, 0)
                self:SetBackdropBorderColor(0, 0, 0, 0)
                local h = (off or self._chipAway) and 0 or CHIP_H



                self:SetHeight(math.max(h, 1))
                self.layoutHeight = (h > 0) and (h + 6) or 0




                self.fixedRowHeight, self.preferredHeight = true, self.layoutHeight

                self.layoutSkip = (h == 0) or nil
                cachedH = nil
                TriggerHostRelayout()
            else
                self.fixedRowHeight, self.preferredHeight = ownFixed, ownPreferred


                local wasSkipped = self.layoutSkip
                self.layoutSkip = nil
                if wasSkipped then TriggerHostRelayout() end


                local iconTex = self.icon:GetTexture()
                local ir, ig, ib = self.icon:GetVertexColor()
                if self._tone then self:SetTone(self._tone) end
                self.icon:SetTexture(iconTex)
                self.icon:SetVertexColor(ir, ig, ib)
                if self._isHTML then DoFlowLayout() end
                if staticH then

                    self:SetHeight(staticH)
                    self.layoutHeight = staticLayoutH
                    TriggerHostRelayout()
                else
                    cachedH = nil
                    self._secondPassDone = false
                    RecomputeHeight()
                end
            end
            if self.onFoldChanged then self:onFoldChanged(folded) end
        end

        if opts.staticHeight then
            staticH, staticLayoutH = banner:GetHeight(), banner.layoutHeight
        end
        host._tipBanners = host._tipBanners or setmetatable({}, { __mode = "k" })
        host._tipBanners[banner] = true
        banner:ApplyTipState()
    end

    return banner
end


function UI:RefreshTips()
    for banner in pairs(self._tipBanners or {}) do
        if banner.ApplyTipState then banner:ApplyTipState() end
    end
end























function UI:CreateLink(parent, text, opts)
    opts = opts or {}
    local host = self
    local onLinkClick = opts.onLinkClick
    local fontTemplate = opts.fontTemplate or "DFFontHighlightSmall"
    local LINE_H = opts.lineHeight or 14
    local PAD_TOP = opts.padTop or 2
    local PAD_BOTTOM = opts.padBottom or 8
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetHeight(LINE_H)

    local segs = ParseHTMLSegments(text or "")
    local tc = host:GetAccent() or { r = 1, g = 0.82, b = 0 }

    for _, seg in ipairs(segs) do
        if seg.type == "word" then
            local fs = frame:CreateFontString(nil, "OVERLAY", fontTemplate)
            fs:SetText(seg.text)
            fs:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
            seg._w = fs:GetStringWidth()



            fs:SetHeight(LINE_H)
            seg._widget = fs
        elseif seg.type == "link" then
            local btn = CreateFrame("Button", nil, frame)
            local fs = btn:CreateFontString(nil, "OVERLAY", fontTemplate)


            fs:SetPoint("LEFT", btn, "LEFT", 0, 0)
            fs:SetJustifyH("LEFT")
            fs:SetText(seg.text)
            fs:SetTextColor(tc.r, tc.g, tc.b)


            local rawW = fs:GetStringWidth()
            btn:SetSize(math.ceil(rawW), LINE_H)
            btn:SetScript("OnEnter", function()
                local h = host:LinkHoverColor(host:GetAccent() or tc)
                fs:SetTextColor(h.r, h.g, h.b)
            end)
            btn:SetScript("OnLeave", function()
                local c = host:GetAccent() or tc
                fs:SetTextColor(c.r, c.g, c.b)
            end)
            local segData = seg.data
            btn:SetScript("OnClick", function() if onLinkClick then onLinkClick(segData) end end)
            seg._w = rawW
            seg._widget = btn
        end
    end





    local SPACE_W = FlowSpaceWidth(host, fontTemplate)



    local function doFlow(w)
        w = w or frame:GetWidth() or 0
        if w < 20 then return LINE_H end
        local x, lineY = 0, -PAD_TOP
        for _, seg in ipairs(segs) do
            if seg.type == "newline" then
                x = 0; lineY = lineY - LINE_H - 2
            elseif seg._widget then



                local isPunct = seg.type == "word" and seg.text:match("^[%.%,%;%:%!%?%)%]%}]+$") and true or false
                local gap = (x > 0 and not isPunct) and SPACE_W or 0
                if x > 0 and (x + gap + seg._w) > w then
                    x = 0; lineY = lineY - LINE_H - 2; gap = 0
                end
                seg._widget:ClearAllPoints()
                seg._widget:SetPoint("TOPLEFT", frame, "TOPLEFT", x + gap, lineY)
                x = x + gap + seg._w
            end
        end
        local h = math.abs(lineY) + LINE_H + PAD_BOTTOM
        frame:SetHeight(h); frame.layoutHeight = h
        return h
    end
    frame.Reflow = function(_, w) return doFlow(w) end

    if opts.width then
        frame:SetWidth(opts.width)
        doFlow(opts.width)
    else
        frame:SetScript("OnSizeChanged", function(self, w)
            if w and w > 20 and not self._flowed then
                self._flowed = true
                self:SetScript("OnSizeChanged", nil)
                doFlow(w)
            end
        end)
    end
    return frame
end











function UI:FlashWidget(widget, opts)
    if not widget or not widget.GetParent then return end
    opts = opts or {}
    local doFill   = opts.fill ~= false
    local doBorder = opts.border and true or false
    if not doFill and not doBorder then doFill = true end
    local hl = widget._dfFlashHL
    if not hl then
        local host = widget:GetParent() or widget
        hl = CreateFrame("Frame", nil, host, "BackdropTemplate")
        hl:SetPoint("TOPLEFT", widget, "TOPLEFT", -3, 3)
        hl:SetPoint("BOTTOMRIGHT", widget, "BOTTOMRIGHT", 3, -3)
        local wl = (widget.GetFrameLevel and widget:GetFrameLevel())
            or (host.GetFrameLevel and host:GetFrameLevel()) or 1
        hl:SetFrameLevel(wl + 4)
        widget._dfFlashHL = hl
    end
    local c = self:GetAccent() or { r = 1, g = 0.82, b = 0 }

    CreateElementBackdrop(hl, {
        fill        = doFill,
        outline     = doBorder,
        edgeSize    = opts.borderSize or 2,
        bgColor     = { c.r, c.g, c.b, opts.alpha or 0.35 },
        borderColor = { c.r, c.g, c.b, 1 },
    })





    local pulse = hl._dfPulse
    if not pulse then
        pulse = hl:CreateAnimationGroup()
        local PULSES, HALF = 4, 0.4
        for i = 1, PULSES do
            local up = pulse:CreateAnimation("Alpha")
            up:SetFromAlpha(0.3); up:SetToAlpha(1)
            up:SetDuration(HALF); up:SetOrder(i * 2 - 1)
            local down = pulse:CreateAnimation("Alpha")
            down:SetFromAlpha(1); down:SetToAlpha(0.3)
            down:SetDuration(HALF); down:SetOrder(i * 2)
        end
        local out = pulse:CreateAnimation("Alpha")
        out:SetFromAlpha(0.3); out:SetToAlpha(0)
        out:SetDuration(0.6); out:SetOrder(PULSES * 2 + 1)
        pulse:SetScript("OnFinished", function() hl:SetAlpha(0); hl:Hide() end)
        hl._dfPulse = pulse
    end
    pulse:Stop()
    hl:SetAlpha(1)
    hl:Show()
    pulse:Play()
end










function UI:LinkToSetting(target)
    if type(target) ~= "table" then return end
    local host = self
    local scrollToSection = host:Hook("scrollToSection")
    local function go()
        local w = target.widget
        if target.scrollTo then
            target.scrollTo()
        elseif target.page and target.section and scrollToSection then
            w = scrollToSection(target.page, target.section) or w
        end
        if w and target.flash ~= false then
            local fopts = type(target.flash) == "table" and target.flash or nil
            C_Timer.After(0.05, function() host:FlashWidget(w, fopts) end)
        end
    end
    if target.page and host.SelectTab then
        host.SelectTab(target.page)
        C_Timer.After(0.12, go)
    else
        go()
    end
end

















function UI:CreateColorsPageLink(parent, width)
    if not self:Hook("scrollToSection") then return nil end
    local host, L = self, self.hooks.L
    local link = string.format("|cffffffff|HdfColors|h%s|h|r", L["Colors page"])
    local text = string.format(L["Customize duration colors on the %s."], link)
    return host:CreateLink(parent, text, {
        width = width,
        onLinkClick = function()
            host:LinkToSetting({
                page    = "display_classcolors",
                section = L["Color by Time"],
                flash   = { border = true, fill = false },
            })
        end,
    })
end





function UI:CreateDispelColorsPageLink(parent, width)
    if not self:Hook("scrollToSection") then return nil end
    local host, L = self, self.hooks.L
    local link = string.format("|cffffffff|HdfColors|h%s|h|r", L["Colors page"])
    local text = string.format(L["Set the per-dispel-type colours on the %s."], link)
    return host:CreateLink(parent, text, {
        width = width,
        onLinkClick = function()
            host:LinkToSetting({
                page    = "display_classcolors",
                section = L["Dispel Type Colors"],
                flash   = { border = true, fill = false },
            })
        end,
    })
end







function UI:CreateGlobalFontsShadowLink(parent, width)
    if not self:Hook("scrollToSection") then return nil end
    local host, L = self, self.hooks.L
    local link = string.format("|cffffffff|HdfFonts|h%s|h|r", L["Shadow Settings"])
    local text = string.format(L["Shadow offset and colour are set in %s."], link)
    return host:CreateLink(parent, text, {
        width = width,
        onLinkClick = function()
            host:LinkToSetting({
                page    = "general_fonts",
                section = L["Shadow Settings"],
                flash   = { border = true, fill = false },
            })
        end,
    })
end

























local function SeedGameTooltip(opts)
    local ok
    if opts.spellID then


        ok = pcall(GameTooltip.SetSpellByID, GameTooltip, opts.spellID)
    elseif opts.itemID then
        ok = pcall(GameTooltip.SetItemByID, GameTooltip, opts.itemID)
    elseif opts.inventorySlot then
        ok = pcall(GameTooltip.SetInventoryItem, GameTooltip, opts.unit or "player", opts.inventorySlot)
    elseif opts.unit and opts.auraInstanceID then
        ok = pcall(GameTooltip.SetUnitAura, GameTooltip, opts.unit, opts.auraInstanceID)
    else
        return false
    end
    return ok and GameTooltip:NumLines() > 0
end

function UI:ShowGameTooltip(owner, opts)
    if not owner or not opts then return end
    local host, L = self, self.hooks.L




    local function Fill()
        local seeded = SeedGameTooltip(opts)
        if not seeded then
            if opts.fallbackTitle and opts.fallbackTitle ~= "" then
                GameTooltip:AddLine(opts.fallbackTitle, 1, 1, 1)
            end
            if opts.spellID then
                GameTooltip:AddLine(format(L["Spell IDs: %s"], tostring(opts.spellID)), 0.5, 0.5, 0.5)
            end
        end
        AddTooltipLines(host, opts.lines)
        GameTooltip:Show()
        return seeded
    end







    if P.SetTooltipOwner then
        P.SetTooltipOwner(host, owner, opts)
    elseif opts.anchor then
        GameTooltip:SetOwner(owner, opts.anchor)
    else
        GameTooltip:SetOwner(owner, "ANCHOR_CURSOR_RIGHT", CURSOR_LIFT_X, CURSOR_LIFT_Y)
    end
    if Fill() or not opts.spellID then return end





    local spell = Spell and Spell.CreateFromSpellID and Spell:CreateFromSpellID(opts.spellID)
    if not spell or spell:IsSpellEmpty() or spell:IsSpellDataCached() then return end
    local spellID, isCurrent = opts.spellID, opts.isCurrent
    spell:ContinueOnSpellLoad(function()
        if GameTooltip:IsShown() and GameTooltip:IsOwned(owner) and owner:IsMouseOver()
            and (not isCurrent or isCurrent(owner, spellID)) then
            GameTooltip:ClearLines()
            Fill()
        end
    end)
end
