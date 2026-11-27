





local DF = DandersFrames






local Search = {}
DF.Search = Search

local L = DF.L




local C_BACKGROUND = {r = 0.11, g = 0.11, b = 0.11, a = 0.98}
local C_BORDER     = {r = 0, g = 0, b = 0, a = 1}
local C_ACCENT     = {r = 0.2, g = 0.6, b = 1.0, a = 1}
local C_RAID       = {r = 1.0, g = 0.4, b = 0.2, a = 1}






local SETTINGS_BOX = DF.GUI.SettingsBox










local CARD_MAX_W = SETTINGS_BOX.group















local COL_LEFT  = SETTINGS_BOX.colMargin
local MIN_COL_W = SETTINGS_BOX.minCol




local SEARCH_DEBOUNCE = 0.25




local function EmptyMessage()
    return L["No settings found.\nTry different keywords."]
end

local function GetThemeColor()




    if DF.GUI and DF.GUI.GetThemeColor then return DF.GUI.GetThemeColor() end
    if DF.GUI and DF.GUI.SelectedMode == "raid" then return C_RAID else return C_ACCENT end
end

local function CreateBackdrop(frame, bgAlpha)


    DF.GUI:CreateElementBackdrop(frame, {
        inset       = 1,
        bgColor     = { C_BACKGROUND.r, C_BACKGROUND.g, C_BACKGROUND.b,
                        bgAlpha or C_BACKGROUND.a },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, C_BORDER.a },
    })
end




Search.Registry = {}
Search.CurrentTab = nil
Search.CurrentSection = nil
Search.RegistryBuilt = false




function Search:SetCurrentTab(tabName, tabLabel)
    self.CurrentTab = tabName
    self.CurrentTabLabel = tabLabel
    self.CurrentSection = nil
end







function Search:SetCurrentSection(sectionName, widget)
    self.CurrentSection = sectionName
    if widget and type(sectionName) == "string" and sectionName ~= "" and self.CurrentTab then
        local entry = self:Register({
            label = sectionName, searchKey = "section:" .. sectionName,
            isSection = true, type = "section",
        })
        if entry and entry.id then entry.sourceWidget = widget end
    end
end




function Search:_OwnPageDb()
    local tab = self.CurrentTab
    local GUI = DF.GUI
    local page = GUI and GUI.Pages and tab and GUI.Pages[tab]
    if not (page and GUI.PageBuildDb) then return nil end
    local ok, db = pcall(GUI.PageBuildDb, page)
    return (ok and type(db) == "table") and db or nil
end





local registrationId = 0




local function BuildKeywords(entry)
    if entry.label then
        entry.keywords = entry.keywords or {}
        for word in string.gmatch(entry.label:lower(), "%w+") do
            if #word > 2 then
                table.insert(entry.keywords, word)
            end
        end
    end

    if entry.section then
        for word in string.gmatch(entry.section:lower(), "%w+") do
            if #word > 2 then
                table.insert(entry.keywords, word)
            end
        end
    end

    if entry.tab then
        table.insert(entry.keywords, entry.tab:lower())
    end
end










function Search:Register(entry)




    local filter = self.EntryFilter
    if filter and entry and filter(entry) == false then
        entry.dfFilteredOut = true
        return entry
    end
    local capture = self._captureEntries
    if self.RegistryBuilt and not capture then
        return entry
    end












    if self.SuppressRegistration then
        return entry
    end



    local hasValidKey = (entry.dbKey and type(entry.dbKey) == "string") or 
                        (entry.searchKey and type(entry.searchKey) == "string")
    
    if not hasValidKey then
        return entry
    end
    

    local currentMode = DF.GUI and DF.GUI.SelectedMode or "party"
    local defaults = (currentMode == "raid") and DF.RaidDefaults or DF.PartyDefaults
    








    local ownDb = entry.dbKey and type(entry.dbKey) == "string" and self:_OwnPageDb()
    if ownDb then
        if ownDb[entry.dbKey] == nil then return entry end
    elseif entry.dbKey and type(entry.dbKey) == "string" and defaults then
        if defaults[entry.dbKey] == nil then

            return entry
        end
    end
    


    local partyOnlySettings = {

    }
    local raidOnlySettings = {

        ["hideBlizzardRaidFrames"] = true,
    }
    
    if currentMode == "party" and entry.dbKey and raidOnlySettings[entry.dbKey] then
        return entry
    end
    if currentMode == "raid" and entry.dbKey and partyOnlySettings[entry.dbKey] then
        return entry
    end
    
    registrationId = registrationId + 1
    entry.id = registrationId
    entry.tab = self.CurrentTab
    entry.tabLabel = self.CurrentTabLabel
    entry.section = self.CurrentSection or "General"

    entry.mode = currentMode
    

    BuildKeywords(entry)

    if capture then capture[#capture + 1] = entry end
    if not self.RegistryBuilt then
        table.insert(self.Registry, entry)
    end
    return entry
end




local function AppendIndexEntries(self, entries)
    for _, entry in ipairs(entries) do
        registrationId = registrationId + 1
        entry.id = registrationId
        self.Registry[#self.Registry + 1] = entry
    end
end











function Search:LinkSourceWidget(container)
    if container and container.searchEntry then
        container.searchEntry.sourceWidget = container
    end
end

function Search:InvalidateRegistry()
    self.RegistryBuilt = false





    self._buildToken = (self._buildToken or 0) + 1
    self.RegistryBuilding = false




    self._buildWaiters = nil
end

function Search:RefreshIfActive()

    if self.ResultsPanel and self.ResultsPanel:IsShown() and self.SearchBar then
        local query = self.SearchBar.editbox:GetText()
        if query and query ~= "" then

            if not InCombatLockdown() then
                self:ShowResults(query)
            end
        end
    end
end









function Search:RegistryIsStale()
    local currentMode = DF.GUI and DF.GUI.SelectedMode or "party"
    return (not self.RegistryBuilt) or #self.Registry == 0 or self.BuiltForMode ~= currentMode
        or (self.BuiltWithDeferred or false) ~= (self.deferredIndexOn or false)
        or (self.BuiltScopeEpoch or 0) ~= (self.scopeEpoch or 0)
end

















function Search:IsPageIndexed(page)
    if not page or page.skipSearchIndex then return false end
    if page.deferIndex and not self.deferredIndexOn
        and not (self.scopedPages and page.tabName and self.scopedPages[page.tabName]) then
        return false
    end
    return true
end







function Search:IncludeScopedPages(names)
    local added = false
    self.scopedPages = self.scopedPages or {}
    for name in pairs(names) do
        local page = DF.GUI and DF.GUI.Pages and DF.GUI.Pages[name]
        if page and page.deferIndex and not self.scopedPages[name] then
            self.scopedPages[name] = true
            added = true
        end
    end
    if added and not self.deferredIndexOn then
        self.scopeEpoch = (self.scopeEpoch or 0) + 1
    end
    return added
end

function Search:IncludeDeferredPages()
    if self.deferredIndexOn then return false end
    self.deferredIndexOn = true
    return true
end

function Search:EnsureRegistry()
    if self:RegistryIsStale() and not self:TryReuseRegistry() then
        self:BuildFullRegistry()
    end
end











function Search:TryReuseRegistry()
    if not self:RegistryIsStale() then return true end
    if self.RegistryBuilding then return false end
    local GUI = DF.GUI
    if not GUI or not GUI.Pages then return false end

    local lists = {}
    for _, page in pairs(GUI.Pages) do
        if self:IsPageIndexed(page) then
            local entries = page.GetIndexEntries and page:GetIndexEntries()
            if not entries then return false end
            lists[#lists + 1] = entries
        end
    end

    self.Registry = {}
    registrationId = 0
    self.BuiltForMode = GUI.SelectedMode
    self.BuiltWithDeferred = self.deferredIndexOn or false
    self.BuiltScopeEpoch = self.scopeEpoch or 0
    self._buildToken = (self._buildToken or 0) + 1
    for _, entries in ipairs(lists) do AppendIndexEntries(self, entries) end
    self.RegistryBuilt = true
    self.RegistryBuilding = false
    return not self:RegistryIsStale()
end








































local REGISTRY_BUILD_BUDGET_MS = 8




function Search:_BeginRegistryBuild()
    self.Registry = {}
    registrationId = 0



    self.RegistryBuilt = false

    if not DF.GUI or not DF.GUI.Pages then
        return nil
    end


    self.BuiltForMode = DF.GUI.SelectedMode

    self.BuiltWithDeferred = self.deferredIndexOn or false
    self.BuiltScopeEpoch = self.scopeEpoch or 0



    self._buildToken = (self._buildToken or 0) + 1

    local ctx = { token = self._buildToken, steps = {} }

    for tabName, page in pairs(DF.GUI.Pages) do










      if self:IsPageIndexed(page) then
        ctx.steps[#ctx.steps + 1] = function()




            local reuse = page.GetIndexEntries and page:GetIndexEntries()
            if reuse then
                AppendIndexEntries(self, reuse)
                return
            end

            self:SetCurrentTab(tabName, page.searchTabLabel or page.tabLabel or tabName)
            self.CurrentSection = nil

            local wasShown = page:IsShown()





            if page.RefreshForIndex then
                page:RefreshForIndex()
            elseif page.Refresh then
                page:Refresh()
            end

            if not wasShown then
                page:Hide()











                if DF.GUI.ParkPage then DF.GUI:ParkPage(page) end
            end
        end
      end
    end

    return ctx
end


function Search:_FinishRegistryBuild()





    local currentTab = DF.GUI and DF.GUI.CurrentPageName



    local ok, err = pcall(function()
        if currentTab and DF.GUI.Pages[currentTab] then




            if DF.GUI.AdoptPage then DF.GUI:AdoptPage(DF.GUI.Pages[currentTab]) end
            DF.GUI.Pages[currentTab]:Show()
            if DF.GUI.Pages[currentTab].RefreshStates then
                DF.GUI.Pages[currentTab]:RefreshStates()
            end
        end
    end)
    if not ok and err then geterrorhandler()(err) end

    self.RegistryBuilt = true
    self.RegistryBuilding = false
end






function Search:_FlushRegistryWaiters(ok)
    local waiters = self._buildWaiters
    self._buildWaiters = nil
    if not waiters then return end
    C_Timer.After(0, function()
        for _, fn in ipairs(waiters) do
            local pcOK, err = pcall(fn, ok)
            if not pcOK and err then geterrorhandler()(err) end
        end
    end)
end

function Search:BuildFullRegistry()
    local ctx = self:_BeginRegistryBuild()
    if not ctx then
        self.RegistryBuilding = false
        self:_FlushRegistryWaiters(false)
        return
    end

    for i = 1, #ctx.steps do
        local ok, err = pcall(ctx.steps[i])
        if not ok and err then geterrorhandler()(err) end
    end

    self:_FinishRegistryBuild()
    self:_FlushRegistryWaiters(true)
end




function Search:BuildFullRegistryBudgeted(onDone, msBudget)
    local ctx = self:_BeginRegistryBuild()
    if not ctx then
        self.RegistryBuilding = false



        if onDone then C_Timer.After(0, function() onDone(false) end) end
        return
    end

    self.RegistryBuilding = true

    local budget = msBudget or REGISTRY_BUILD_BUDGET_MS
    local i, n = 1, #ctx.steps

    local function drain()



        if self._buildToken ~= ctx.token then return end

        if InCombatLockdown and InCombatLockdown() then
            C_Timer.After(0.5, drain)
            return
        end

        local deadline = debugprofilestop() + budget
        while i <= n do
            local ok, err = pcall(ctx.steps[i])
            i = i + 1
            if not ok and err then geterrorhandler()(err) end
            if i <= n and debugprofilestop() > deadline then


                if self._OnBuildProgress then
                    local pOK, pErr = pcall(self._OnBuildProgress, self)
                    if not pOK and pErr then geterrorhandler()(pErr) end
                end
                C_Timer.After(0, drain)
                return
            end
        end

        self:_FinishRegistryBuild()
        if onDone then onDone(true) end
    end

    C_Timer.After(0, drain)
end










function Search:EnsureRegistryAsync(onReady)

    if self:TryReuseRegistry() then return "ready" end

    if onReady then
        self._buildWaiters = self._buildWaiters or {}
        self._buildWaiters[#self._buildWaiters + 1] = onReady
    end

    if not self.RegistryBuilding then
        self:BuildFullRegistryBudgeted(function(ok)
            self:_FlushRegistryWaiters(ok)
        end)
    end

    return "building"
end












function Search:Find(query)
    if not query or query == "" then return {} end
    if not self.RankedMatches then return {} end
    local src = self._HomeSource and self:_HomeSource() or self.Registry
    return self:RankedMatches(query, src, "_homeIndex")
end















local MAX_RESULTS = 60
local PATH_SEP = " \226\128\186 "


local function ModuleLabel(tab)
    local GUI = DF.GUI
    local id = GUI.ModuleForPage and GUI:ModuleForPage(tab)
    local def = id and GUI.GetModule and GUI:GetModule(id)
    local label = def and def.label
    if type(label) == "function" then
        local ok, v = pcall(label)
        label = ok and v or nil
    end
    return type(label) == "string" and label or nil
end


function Search:ResultRowModel(entry)
    local GUI = DF.GUI
    local tab = entry.tab
    local page = tab and GUI.Pages and GUI.Pages[tab]
    local parts = {}
    local mod = tab and ModuleLabel(tab)
    if mod then parts[#parts + 1] = mod end
    local pageLabel = (page and (page.searchTabLabel or page.tabLabel)) or entry.tabLabel
    if type(pageLabel) == "string" and pageLabel ~= "" then parts[#parts + 1] = pageLabel end
    local section = entry.section
    if type(section) == "string" and section ~= "" and section ~= "General" and section ~= entry.label then
        parts[#parts + 1] = section
    end
    local tip = self.EntryTooltipText and self.EntryTooltipText(entry) or nil
    return {
        label = entry.label or "",
        path = table.concat(parts, PATH_SEP),
        tip = (type(tip) == "string" and tip ~= "") and tip or nil,
        page = tab,
        section = (type(section) == "string" and section ~= "") and section or nil,
        key = entry.dbKey or entry.searchKey,
    }
end

local ROW_PAD_X, ROW_PAD_Y, ROW_GAP = 10, 8, 3

local function FitRow(row)
    local h = ROW_PAD_Y * 2
    h = h + math.max(row.label:GetStringHeight() or 0, 14)
    h = h + ROW_GAP + math.max(row.path:GetStringHeight() or 0, 12)
    if row.tip:IsShown() then
        h = h + ROW_GAP + math.max(row.tip:GetStringHeight() or 0, 12)
    end
    row:SetHeight(h)
    row.calculatedHeight = h
end

function Search:_AcquireRow(panel, i)
    panel.rowPool = panel.rowPool or {}
    local row = panel.rowPool[i]
    if row then return row end
    row = CreateFrame("Button", nil, panel.scrollChild, "BackdropTemplate")
    local cP, cB = DF.GUI.Colors.panel, DF.GUI.Colors.border
    CreateBackdrop(row)
    row:SetBackdropColor(cP.r, cP.g, cP.b, 1)
    row:SetBackdropBorderColor(cB.r, cB.g, cB.b, 1)

    row.label = row:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    row.label:SetPoint("TOPLEFT", ROW_PAD_X, -ROW_PAD_Y)
    row.label:SetPoint("RIGHT", row, "RIGHT", -ROW_PAD_X, 0)
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)

    local dim = DF.GUI.Colors.textDim
    row.path = row:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    row.path:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -ROW_GAP)
    row.path:SetPoint("RIGHT", row, "RIGHT", -ROW_PAD_X, 0)
    row.path:SetJustifyH("LEFT")
    row.path:SetWordWrap(false)
    row.path:SetTextColor(dim.r, dim.g, dim.b)

    row.tip = row:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    row.tip:SetPoint("TOPLEFT", row.path, "BOTTOMLEFT", 0, -ROW_GAP)
    row.tip:SetPoint("RIGHT", row, "RIGHT", -ROW_PAD_X, 0)
    row.tip:SetJustifyH("LEFT")
    row.tip:SetWordWrap(true)
    if row.tip.SetMaxLines then row.tip:SetMaxLines(2) end
    row.tip:SetTextColor(dim.r, dim.g, dim.b)



    row:SetScript("OnEnter", function(self)
        local c = GetThemeColor()
        self:SetBackdropBorderColor(c.r, c.g, c.b, 1)
        DF.GUI:ShowTooltip(self, {
            title = L["Show me"],
            lines = { L["Open this setting's own page and highlight it."] },
        })
    end)
    row:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(cB.r, cB.g, cB.b, 1)
        DF.GUI:HideTooltip()
    end)
    row:SetScript("OnClick", function(self)
        local m = self.model
        if not m then return end
        Search:NavigateToTab(m.page, m.section, m.key)
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)
    row.Refit = FitRow
    row.isResultRow = true
    panel.rowPool[i] = row
    return row
end

function Search:_FillRow(row, model)
    row.model = model
    row.label:SetText(model.label)
    row.path:SetText(model.path)
    if model.tip then
        row.tip:SetText(model.tip)
        row.tip:Show()
    else
        row.tip:SetText("")
        row.tip:Hide()
    end
    FitRow(row)
end






function Search:NavigateToTab(tabName, sectionName, settingKey)
    if not tabName then return end



    if self.SearchBar and self.SearchBar.editbox then
        self.SearchBar.editbox:SetText("")
        self.SearchBar.editbox:ClearFocus()
    end
    self:HideResults()









    if DF.GUI and DF.GUI.LinkToSetting then
        DF.GUI:LinkToSetting({
            page    = tabName,
            section = (sectionName ~= "" and sectionName) or nil,





            flash   = { fill = false, border = true },
        })
    else
        DF:DebugWarn("SEARCH", "LinkToSetting unavailable — breadcrumb cannot navigate")
    end
end

function Search:ScrollToSection(tabName, sectionName)
    if not DF.GUI or not DF.GUI.Pages then return end

    local page = DF.GUI.Pages[tabName]
    if not page or not page.children then return end






    local function matches(widget)
        return widget and widget.GetText and widget:GetText() == sectionName
    end
    local scrollTo, flashTarget
    for _, widget in ipairs(page.children) do
        if matches(widget) then
            scrollTo, flashTarget = widget, widget





            if widget.sectionChildren then
                if not widget.expanded and widget.Toggle then widget:Toggle() end
                flashTarget = widget.sectionChildren[1] or widget
            end
        elseif widget.isSettingsGroup and widget.groupChildren then
            for _, entry in ipairs(widget.groupChildren) do
                if matches(entry.widget) then
                    scrollTo, flashTarget = entry.widget, widget
                    break
                end
            end
        end
        if flashTarget then break end
    end



    if not flashTarget then
        if DF:DebugActive("SEARCH") then
            DF:DebugWarn("SEARCH", "ScrollToSection: %q not found on tab %q - jump did nothing",
                tostring(sectionName), tostring(tabName))
        end
        return
    end





















    local widgetTop = scrollTo:GetTop()
    local pageTop = page:GetTop()
    if widgetTop and pageTop and page.SetVerticalScroll then
        local current = page:GetVerticalScroll() or 0


        local target = current + (pageTop - widgetTop) - 20
        local maxScroll = math.max(0, (page.child:GetHeight() or 0) - (page:GetHeight() or 0))
        page:SetVerticalScroll(math.max(0, math.min(target, maxScroll)))
    end
    return flashTarget
end















function Search:CreateSearchBar(parent, opts)
    opts = opts or {}
    local onChange = opts.onChange
    local onFocus = opts.onFocus
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(150, 28)








    DF.GUI:StyleEditBox(frame, { skipFont = true })




    local surface
    local IC = DF.GUI.InputColors
    if opts.radius and IC and DF.GUI.ApplyRoundedChrome then
        surface = DF.GUI:ApplyRoundedChrome(frame, { radius = opts.radius, fill = IC.fill, border = IC.edge })
    end

    local iconSize = opts.iconSize or 15
    local iconX = opts.iconX or 6
    local textX = iconX + iconSize + (opts.radius and 12 or 5)
    local icon = frame:CreateTexture(nil, "OVERLAY")
    icon:SetPoint("LEFT", iconX, 0)
    icon:SetSize(iconSize, iconSize)
    icon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png")
    icon:SetVertexColor(0.72, 0.72, 0.72)

    local editbox = CreateFrame("EditBox", nil, frame)
    editbox:SetPoint("LEFT", textX, 0)
    editbox:SetPoint("RIGHT", -24, 0)
    editbox:SetHeight(opts.fontSize and (opts.fontSize + 8) or 20)
    if opts.fontSize then
        DF.GUI:SetSettingsFont(editbox, opts.fontSize)
    else
        editbox:SetFontObject(DFFontHighlightSmall)
    end
    editbox:SetAutoFocus(false)
    editbox:SetTextInsets(2, 2, 0, 0)

    local placeholder = frame:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    placeholder:SetPoint("LEFT", textX + 2, 0)
    if opts.fontSize then DF.GUI:SetSettingsFont(placeholder, opts.fontSize) end
    placeholder:SetText(L["Search..."])

    local cDim = DF.GUI.Colors.textDim
    placeholder:SetTextColor(cDim.r, cDim.g, cDim.b)
    


    local clearBtn = DF.GUI:CreateGlyphButton(frame, {
        texture    = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png",
        size       = 16,
        color      = { 0.5, 0.5, 0.5 },
        hoverColor = { 1, 0.3, 0.3 },
        onClick    = function()
            editbox:SetText("")
            editbox:ClearFocus()
            if onChange then onChange("") else Search:HideResults() end
        end,
    })
    clearBtn:SetPoint("RIGHT", -4, 0)
    clearBtn:Hide()
    
    editbox:SetScript("OnEditFocusGained", function()
        if onFocus then onFocus() end
        local c = GetThemeColor()
        if surface then
            surface:SetBorderColor(c.r, c.g, c.b, 1)
        else
            frame:SetBackdropBorderColor(c.r, c.g, c.b, 1)
        end
        placeholder:Hide()
    end)

    editbox:SetScript("OnEditFocusLost", function()





        if surface then
            local e = IC.edge
            surface:SetBorderColor(e[1], e[2], e[3], e[4])
        else
            DF.GUI:StyleEditBox(frame, { skipFont = true })
        end
        if editbox:GetText() == "" then
            placeholder:Show()
        end
    end)
    
    editbox:SetScript("OnTextChanged", function(self, userInput)
        local text = self:GetText()
        if onChange then
            placeholder:SetShown((not text or text == "") and not self:HasFocus())
            clearBtn:SetShown(text ~= nil and text ~= "")
            onChange(text or "")
            return
        end
        if text and text ~= "" then
            placeholder:Hide()
            clearBtn:Show()
            if userInput then


                if InCombatLockdown() then
                    Search:CancelQueuedSearch()
                    Search:ShowCombatMessage()
                else

                    Search:QueueSearch(text)
                end
            end
        else
            if not self:HasFocus() then
                placeholder:Show()
            end
            clearBtn:Hide()
            Search:HideResults()
        end
    end)
    
    editbox:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
        if onChange then onChange("") else Search:HideResults() end
    end)
    
    editbox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)
    
    frame.editbox = editbox
    frame.placeholder = placeholder
    frame.clearBtn = clearBtn

    if not onChange then self.SearchBar = frame end
    return frame
end




function Search:CreateResultsPanel(parent)
    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    panel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    
    CreateBackdrop(panel)



    local pB, pBorder = DF.GUI.Colors.background, DF.GUI.Colors.border
    panel:SetBackdropColor(pB.r, pB.g, pB.b, 1)
    panel:SetBackdropBorderColor(pBorder.r, pBorder.g, pBorder.b, 1)
    panel:Hide()
    
    local header = panel:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
    header:SetPoint("TOPLEFT", 15, -15)
    header:SetText(L["Search Results"])
    local c = GetThemeColor()
    header:SetTextColor(c.r, c.g, c.b)
    panel.header = header
    
    local countText = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    countText:SetPoint("LEFT", header, "RIGHT", 10, 0)

    local cCount = DF.GUI.Colors.textDim
    countText:SetTextColor(cCount.r, cCount.g, cCount.b)
    panel.countText = countText
    
    local noResults = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    noResults:SetPoint("CENTER", panel, "CENTER", 0, 0)
    noResults:SetText(EmptyMessage())
    local cd = DF.GUI.Colors.textDim
    noResults:SetTextColor(cd.r, cd.g, cd.b)
    noResults:Hide()
    panel.noResults = noResults
    




    local scroll = CreateFrame("ScrollFrame", nil, panel, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 10, -45)
    scroll:SetPoint("BOTTOMRIGHT", -DF.GUI.Scroll.gutter, 10)
    DF.GUI.StyleScrollBar(scroll)
    DF.GUI.PinScrollBar(scroll, panel, -45, 10)

    local scrollChild = CreateFrame("Frame", nil, scroll)
    scrollChild:SetSize(scroll:GetWidth(), 1)
    scroll:SetScrollChild(scrollChild)
    
    panel.scroll = scroll
    panel.scrollChild = scrollChild
    panel.resultWidgets = {}
    





    panel._home = parent
    self.ResultsPanel = panel
    return panel
end













function Search:_ParkResultsPanel()
    local panel = self.ResultsPanel
    if not panel or panel._parked then return end
    local dock = DF.GUI and DF.GUI._pageDock
    if not dock then return end


    local w, h = panel:GetWidth(), panel:GetHeight()
    panel:SetParent(dock)
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", dock, "TOPLEFT", 0, 0)
    if w and w > 0 and h and h > 0 then panel:SetSize(w, h) end
    panel._parked = true
end



function Search:_AdoptResultsPanel()
    local panel = self.ResultsPanel
    if not (panel and panel._parked) then return end
    panel:SetParent(panel._home)
    panel._parked = nil
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", panel._home, "TOPLEFT", 0, 0)
    panel:SetPoint("BOTTOMRIGHT", panel._home, "BOTTOMRIGHT", 0, 0)
end












function Search:QueueSearch(text)
    self._pendingQuery = text
    if self._searchTimer then return end
    self._searchTimer = C_Timer.NewTimer(SEARCH_DEBOUNCE, function()
        self._searchTimer = nil
        local q = self._pendingQuery
        self._pendingQuery = nil


        if q and q ~= "" and not InCombatLockdown() then
            self:ShowResults(q)
        end
    end)
end

function Search:CancelQueuedSearch()
    if self._searchTimer then
        self._searchTimer:Cancel()
        self._searchTimer = nil
    end
    self._pendingQuery = nil
end










function Search:LayoutResults()
    local panel = self.ResultsPanel
    if not (panel and panel.scrollChild and panel.resultWidgets) then return end
    local scrollChild = panel.scrollChild






    local viewW = (panel.scroll and panel.scroll:GetWidth()) or 0
    if viewW <= 0 then return end
    scrollChild:SetWidth(viewW)





    local cols  = (viewW >= MIN_COL_W * 2 + SETTINGS_BOX.colGutter) and 2 or 1
    local col2X = math.floor(viewW / 2)
    local avail = viewW - COL_LEFT
    local cardW = math.min(avail, CARD_MAX_W)






    local colY = {}
    for c = 1, cols do colY[c] = 0 end

    for i, widget in ipairs(panel.resultWidgets) do



        local col = ((i - 1) % cols) + 1
        local x = (col == 2) and col2X or COL_LEFT




        widget:SetWidth(cardW)
        if widget.Refit then widget:Refit() end



        widget:ClearAllPoints()
        widget:SetPoint("TOPLEFT", x, -colY[col])
        colY[col] = colY[col] + (widget.calculatedHeight or 75) + 5
    end


    local tallest = 0
    for c = 1, cols do
        if colY[c] > tallest then tallest = colY[c] end
    end
    scrollChild:SetHeight(tallest + 20)
end

function Search:ShowResults(query)
    if not self.ResultsPanel then return end

    self:_AdoptResultsPanel()




    local results = self:Find(query)
    local panel = self.ResultsPanel

    for _, widget in ipairs(panel.resultWidgets) do
        widget:Hide()
    end
    panel.resultWidgets = {}

    local c = GetThemeColor()
    panel.header:SetTextColor(c.r, c.g, c.b)

    if #results == 0 then
        panel.noResults:Show()
        panel.countText:SetText("")
        panel.scroll:Hide()
    else
        panel.noResults:Hide()
        panel.scroll:Show()


        for i = 1, math.min(#results, MAX_RESULTS) do
            local row = self:_AcquireRow(panel, i)
            self:_FillRow(row, self:ResultRowModel(results[i]))
            row:Show()
            panel.resultWidgets[#panel.resultWidgets + 1] = row
        end
        panel.countText:SetText(string.format(L["(%d found)"], #results))
        self:LayoutResults()
    end

    panel:Show()

    if DF.GUI and DF.GUI.Pages then
        for _, page in pairs(DF.GUI.Pages) do
            page:Hide()
        end
    end
end

function Search:HideResults()



    self:CancelQueuedSearch()
    if self.ResultsPanel then
        self.ResultsPanel:Hide()



        if self.ResultsPanel.noResults then
            self.ResultsPanel.noResults:SetText(EmptyMessage())
        end

        self:_ParkResultsPanel()
    end
    
    if DF.GUI and DF.GUI.CurrentPageName and DF.GUI.Pages then
        local currentPage = DF.GUI.Pages[DF.GUI.CurrentPageName]
        if currentPage then
            currentPage:Show()
        end
    end
end

function Search:ShowCombatMessage()
    self:ShowPanelMessage(L["Search unavailable during combat"])
end

function Search:ShowPanelMessage(text)
    if not self.ResultsPanel then return end

    local panel = self.ResultsPanel




    for _, widget in ipairs(panel.resultWidgets) do
        widget:Hide()
    end
    panel.resultWidgets = {}


    panel.noResults:SetText(text)
    panel.noResults:Show()
    panel.countText:SetText("")
    panel.scroll:Hide()
    self:_AdoptResultsPanel()
    

    if DF.GUI and DF.GUI.CurrentPageName and DF.GUI.Pages then
        local currentPage = DF.GUI.Pages[DF.GUI.CurrentPageName]
        if currentPage then
            currentPage:Hide()
        end
    end
    panel:Show()
end





function Search:RegisterCheckbox(label, dbKey, keywords, customGetSet, callback)
    return self:Register({
        label = label,
        dbKey = dbKey,
        searchKey = customGetSet and ("custom_" .. label:gsub("%s+", "_"):lower()) or nil,
        widgetType = "checkbox",
        keywords = keywords,
        isCustom = customGetSet or false,
        callback = callback,
    })
end

function Search:RegisterSlider(label, dbKey, minVal, maxVal, step, keywords, callback)
    return self:Register({
        label = label,
        dbKey = dbKey,
        widgetType = "slider",
        minVal = minVal,
        maxVal = maxVal,
        step = step,
        keywords = keywords,
        callback = callback,
    })
end

function Search:RegisterDropdown(label, dbKey, values, keywords, callback)
    return self:Register({
        label = label,
        dbKey = dbKey,
        widgetType = "dropdown",
        values = values,
        keywords = keywords,
        callback = callback,
    })
end

function Search:RegisterColorPicker(label, dbKey, hasAlpha, keywords, callback)
    return self:Register({
        label = label,
        dbKey = dbKey,
        widgetType = "colorpicker",
        hasAlpha = hasAlpha,
        keywords = keywords,
        callback = callback,
    })
end
