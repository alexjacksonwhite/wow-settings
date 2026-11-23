





local DF = DandersFrames






local Search = {}
DF.Search = Search

local L = DF.L




local C_BACKGROUND = {r = 0.11, g = 0.11, b = 0.11, a = 0.98}
local C_BORDER     = {r = 0, g = 0, b = 0, a = 1}
local C_ACCENT     = {r = 0.2, g = 0.6, b = 1.0, a = 1}
local C_RAID       = {r = 1.0, g = 0.4, b = 0.2, a = 1}









local SETTINGS_BOX = DF.GUI.SettingsBox

local CARD_PAD_X     = SETTINGS_BOX.pad
local CARD_CONTENT_Y = 28
local CARD_CHROME    = 38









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

function Search:SetCurrentSection(sectionName)
    self.CurrentSection = sectionName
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
    


    if entry.dbKey and type(entry.dbKey) == "string" and defaults then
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
end

















function Search:IsPageIndexed(page)
    if not page or page.skipSearchIndex then return false end
    if page.deferIndex and not self.deferredIndexOn then return false end
    return true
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

        local deadline = debugprofilestop() + budget
        while i <= n do
            local ok, err = pcall(ctx.steps[i])
            i = i + 1
            if not ok and err then geterrorhandler()(err) end
            if i <= n and debugprofilestop() > deadline then
                C_Timer.After(0, drain)
                return
            end
        end

        self:_FinishRegistryBuild()
        if onDone then onDone(true) end
    end

    C_Timer.After(0, drain)
end












function Search:ShowResultsAfterCombat()
    local f = self._afterCombatFrame
    if not f then
        f = CreateFrame("Frame")
        f:SetScript("OnEvent", function(frame)
            frame:UnregisterEvent("PLAYER_REGEN_ENABLED")
            if not (self.ResultsPanel and self.ResultsPanel:IsShown()) then return end
            local live = self.SearchBar and self.SearchBar.editbox:GetText()
            if live and live ~= "" then self:ShowResults(live) end
        end)
        self._afterCombatFrame = f
    end
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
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




Search.KeywordAliases = {

    ["transparency"] = {"alpha", "opacity", "fade"},
    ["alpha"] = {"transparency", "opacity", "fade"},
    ["opacity"] = {"alpha", "transparency", "fade"},
    ["fade"] = {"alpha", "transparency", "opacity"},
    

    ["size"] = {"width", "height", "scale", "thickness"},
    ["big"] = {"scale", "size", "large"},
    ["small"] = {"scale", "size"},
    

    ["position"] = {"anchor", "offset", "location"},
    ["move"] = {"position", "anchor", "offset"},
    ["location"] = {"position", "anchor"},
    

    ["color"] = {"colour", "rgb", "tint"},
    ["colour"] = {"color", "rgb", "tint"},
    

    ["text"] = {"font", "label"},
    ["font"] = {"text", "typeface"},
    

    ["hide"] = {"show", "visible", "hidden", "display"},
    ["show"] = {"hide", "visible", "display"},
    ["visible"] = {"hide", "show", "hidden"},
    

    ["bar"] = {"health", "resource", "power", "absorb"},
    ["health"] = {"hp", "life"},
    

    ["icon"] = {"aura", "role", "leader"},
    ["aura"] = {"icon"},
    

    ["frame"] = {"unit", "party", "raid", "layout"},
    ["unit"] = {"frame", "player", "target"},
    

    ["label"] = {"group", "text", "number"},
    ["group"] = {"raid", "label"},
}





function Search:StemWord(word)
    if not word or #word < 3 then return word end
    
    word = word:lower()
    


    if word:sub(-3) == "ies" and #word > 4 then
        return word:sub(1, -4) .. "y"
    elseif word:sub(-2) == "es" and #word > 3 then
        local stem = word:sub(1, -3)

        if word:sub(-3, -3):match("[sxz]") or word:sub(-4, -3) == "ch" or word:sub(-4, -3) == "sh" then
            return stem
        end
        return word:sub(1, -2)
    elseif word:sub(-1) == "s" and #word > 3 and not word:sub(-2, -2):match("[su]") then
        return word:sub(1, -2)
    elseif word:sub(-3) == "ing" and #word > 5 then
        return word:sub(1, -4)
    elseif word:sub(-2) == "ed" and #word > 4 then
        return word:sub(1, -3)
    end
    
    return word
end


function Search:WordsMatch(word1, word2)
    if not word1 or not word2 then return false end
    
    word1 = word1:lower()
    word2 = word2:lower()
    

    if word1 == word2 then return true end
    

    local stem1 = self:StemWord(word1)
    local stem2 = self:StemWord(word2)
    
    if stem1 == stem2 then return true end
    

    if stem1:find(stem2, 1, true) or stem2:find(stem1, 1, true) then
        return true
    end
    
    return false
end



function Search:WordInText(word, text)
    if not word or not text then return false, false, false end
    
    word = word:lower()
    text = text:lower()
    local stemmedWord = self:StemWord(word)
    

    for textWord in text:gmatch("%w+") do
        local stemmedTextWord = self:StemWord(textWord)
        

        if textWord == word or stemmedTextWord == stemmedWord then
            return true, true, false
        end
        


        if #textWord > #word and textWord:find(word, 1, true) then


            return true, false, true
        end
    end
    
    return false, false, false
end






function Search:Find(query)
    if not query or query == "" then return {} end
    

    self:IncludeDeferredPages()
    self:EnsureRegistry()
    
    query = query:lower():gsub("^%s+", ""):gsub("%s+$", "")
    if #query < 2 then return {} end
    
    local results = {}
    local queryWords = {}
    local queryWordsStemmed = {}
    local numQueryWords = 0
    

    for word in string.gmatch(query, "%w+") do
        table.insert(queryWords, word)
        table.insert(queryWordsStemmed, self:StemWord(word))
        numQueryWords = numQueryWords + 1
    end
    

    local exactWords = {}
    local aliasWords = {}
    
    for i, word in ipairs(queryWords) do
        exactWords[word] = true
        exactWords[queryWordsStemmed[i]] = true
        
        if self.KeywordAliases[word] then
            for _, alias in ipairs(self.KeywordAliases[word]) do
                if not exactWords[alias] then
                    aliasWords[alias] = true
                end
            end
        end

        if self.KeywordAliases[queryWordsStemmed[i]] then
            for _, alias in ipairs(self.KeywordAliases[queryWordsStemmed[i]]) do
                if not exactWords[alias] then
                    aliasWords[alias] = true
                end
            end
        end
    end
    
    for _, entry in ipairs(self.Registry) do

        local score = 0
        local exactWordsMatched = 0
        
        local labelLower = entry.label and entry.label:lower() or ""
        local sectionLower = entry.section and entry.section:lower() or ""
        local dbKeyLower = (entry.dbKey and type(entry.dbKey) == "string") and entry.dbKey:lower() or ""
        




        if labelLower:find(query, 1, true) then
            score = score + 1000
            exactWordsMatched = numQueryWords
        else



            for i, word in ipairs(queryWords) do
                local found, isWholeWord, isPartOfAnotherWord = self:WordInText(word, labelLower)
                
                if found then
                    if isPartOfAnotherWord then

                        score = score + 5
                    elseif isWholeWord or #word >= 4 then
                        score = score + 200
                        exactWordsMatched = exactWordsMatched + 1
                    else
                        score = score + 100
                        exactWordsMatched = exactWordsMatched + 1
                    end
                end
            end
            



            for word in pairs(aliasWords) do
                local found, isWholeWord, isPartOfAnotherWord = self:WordInText(word, labelLower)
                if found and not isPartOfAnotherWord then
                    score = score + 30
                end
            end
        end
        



        if numQueryWords > 1 and exactWordsMatched >= numQueryWords then
            score = score + 500
        elseif numQueryWords > 1 and exactWordsMatched > 1 then
            score = score + (exactWordsMatched * 100)
        end
        



        for _, word in ipairs(queryWords) do
            local found, isWholeWord, isPartOfAnotherWord = self:WordInText(word, sectionLower)
            if found and not isPartOfAnotherWord then
                score = score + 50
            elseif found and isPartOfAnotherWord then
                score = score + 5
            end
        end
        



        if entry.keywords then
            for _, keyword in ipairs(entry.keywords) do
                for _, word in ipairs(queryWords) do
                    if self:WordsMatch(keyword, word) then
                        score = score + 40
                    elseif keyword:find(word, 1, true) and #keyword > #word then

                        score = score + 5
                    end
                end
                for alias in pairs(aliasWords) do
                    if self:WordsMatch(keyword, alias) then
                        score = score + 10
                    end
                end
            end
        end
        



        if dbKeyLower ~= "" then
            for _, word in ipairs(queryWords) do
                if dbKeyLower:find(word, 1, true) then
                    score = score + 25
                end
            end
        end
        
        if score > 0 then
            table.insert(results, {entry = entry, score = score})
        end
    end
    
    table.sort(results, function(a, b) return a.score > b.score end)
    
    local finalResults = {}
    for _, result in ipairs(results) do
        table.insert(finalResults, result.entry)
    end
    
    return finalResults
end









local function EntryDB(entry)
    local GUI = DF.GUI
    local page = entry and entry.tab and GUI.Pages and GUI.Pages[entry.tab]
    local own = page and GUI.PageBuildDb and GUI.PageBuildDb(page)
    return own or DF.db[GUI.SelectedMode]
end

function Search:CreateInlineCheckbox(parent, entry)


    if entry.isCustom or not entry.dbKey then
        local container = CreateFrame("Frame", nil, parent)
        container:SetSize(340, 30)
        container.preferredHeight = DF.GUI.RowHeight.checkbox

        local text = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        text:SetPoint("LEFT", 0, 0)
        text:SetText(entry.label)
        local ct = DF.GUI.Colors.text
        text:SetTextColor(ct.r, ct.g, ct.b)

        local note = container:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        note:SetPoint("LEFT", text, "RIGHT", 10, 0)
        note:SetText(L["(click header to edit)"])
        local cd = DF.GUI.Colors.textDim
        note:SetTextColor(cd.r, cd.g, cd.b)

        return container
    end






    local db = EntryDB(entry)
    return DF.GUI:CreateCheckbox(parent, entry.label, db, entry.dbKey, entry.callback)
end

function Search:CreateInlineSlider(parent, entry)








    local db = EntryDB(entry)
    local minVal = entry.minVal or 0
    local maxVal = entry.maxVal or 100
    local step = entry.step or 1



    return DF.GUI:CreateSlider(parent, entry.label, minVal, maxVal, step,
        db, entry.dbKey, entry.callback)
end

function Search:CreateInlineColorPicker(parent, entry)





    local db = EntryDB(entry)
    return DF.GUI:CreateColorPicker(parent, entry.label, db, entry.dbKey,
        entry.hasAlpha, entry.callback)
end

function Search:CreateInlineDropdown(parent, entry)






    local db = EntryDB(entry)
    local values = entry.values or {}








    return DF.GUI:CreateDropdown(parent, entry.label, values,
        db, entry.dbKey, entry.callback)
end




function Search:CreateResultWidget(parent, entry, index)
    local widget = CreateFrame("Frame", nil, parent)


    local cardW = math.min((parent:GetWidth() or CARD_MAX_W) - 20, CARD_MAX_W)
    widget:SetSize(cardW, CARD_CHROME + DF.GUI.RowHeight.checkbox)




    local cP, cB = DF.GUI.Colors.panel, DF.GUI.Colors.border
    CreateBackdrop(widget)
    widget:SetBackdropColor(cP.r, cP.g, cP.b, 1)
    widget:SetBackdropBorderColor(cB.r, cB.g, cB.b, 1)


    local tabDisplay = entry.tabLabel or entry.tab or "Unknown"
    local sectionDisplay = entry.section or ""




    local breadcrumb = CreateFrame("Button", nil, widget, "BackdropTemplate")
    breadcrumb:SetPoint("TOPLEFT", 8, -5)

    local fullPath = tabDisplay .. (sectionDisplay ~= "" and ("  >  " .. sectionDisplay) or "")
    DF.GUI:StyleButton(breadcrumb, {
        height = 18,
        text = fullPath,
        align = "left",
        leftPad = 8,
    })
    local breadcrumbText = breadcrumb.Text


    local textWidth = breadcrumbText:GetStringWidth()
    breadcrumb:SetWidth(textWidth + 24)












    breadcrumb:HookScript("OnEnter", function(self)
        DF.GUI:ShowTooltip(self, {
            title = L["Show me"],
            lines = { L["Open this setting's own page and highlight it."] },
        })
    end)
    breadcrumb:HookScript("OnLeave", function()
        DF.GUI:HideTooltip()
    end)


    breadcrumb:SetScript("OnClick", function()
        Search:NavigateToTab(entry.tab, entry.section, entry.dbKey or entry.searchKey)
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end)
    

    local inlineWidget

    if entry.widgetType == "checkbox" then
        inlineWidget = self:CreateInlineCheckbox(widget, entry)
    elseif entry.widgetType == "slider" then
        inlineWidget = self:CreateInlineSlider(widget, entry)
    elseif entry.widgetType == "colorpicker" then
        inlineWidget = self:CreateInlineColorPicker(widget, entry)
    elseif entry.widgetType == "dropdown" then
        inlineWidget = self:CreateInlineDropdown(widget, entry)
    end





    local widgetHeight = (inlineWidget and inlineWidget.preferredHeight)
        or DF.GUI.RowHeight.checkbox
    
    if inlineWidget then
        inlineWidget:SetPoint("TOPLEFT", CARD_PAD_X, -CARD_CONTENT_Y)



        inlineWidget:SetWidth(widget:GetWidth() - CARD_PAD_X * 2)



        local src = entry.sourceWidget
        if src and src.tooltip ~= nil then
            inlineWidget.tooltip = src.tooltip
        end
    end

    local cardHeight = CARD_CHROME + widgetHeight
    widget:SetHeight(cardHeight)

    widget.entry = entry
    widget.inlineWidget = inlineWidget
    widget.calculatedHeight = cardHeight
    return widget
end






































local function cardCacheKey(entry)
    local mode = (DF.GUI and DF.GUI.SelectedMode) or "party"


    local ident = entry.dbKey or entry.searchKey or entry.label
    return table.concat({
        mode,
        tostring(entry.tab),
        tostring(entry.section),
        tostring(entry.widgetType),
        tostring(ident),
    }, "\0")
end

function Search:AcquireResultWidget(parent, entry, index)
    local panel = self.ResultsPanel
    panel.cardCache = panel.cardCache or {}
    local key = cardCacheKey(entry)







    local liveDB = DF.db and DF.db[(DF.GUI and DF.GUI.SelectedMode) or "party"]

    local widget = panel.cardCache[key]
    if widget and widget.dfBoundDB ~= liveDB then



        widget:Hide()
        panel.cardCache[key] = nil
        widget = nil
    end

    if widget then




        widget.entry = entry
        local inline, src = widget.inlineWidget, entry.sourceWidget
        if inline and src and src.tooltip ~= nil then
            inline.tooltip = src.tooltip
        end
        return widget
    end

    widget = self:CreateResultWidget(parent, entry, index)
    widget.dfBoundDB = liveDB
    panel.cardCache[key] = widget
    return widget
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
            Search:HideResults()
        end,
    })
    clearBtn:SetPoint("RIGHT", -4, 0)
    clearBtn:Hide()
    
    editbox:SetScript("OnEditFocusGained", function()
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
        Search:HideResults()
    end)
    
    editbox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)
    
    frame.editbox = editbox
    frame.placeholder = placeholder
    frame.clearBtn = clearBtn
    
    self.SearchBar = frame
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
        if widget.inlineWidget then
            widget.inlineWidget:SetWidth(cardW - CARD_PAD_X * 2)
        end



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










    if query and query ~= "" then self:IncludeDeferredPages() end
    self:TryReuseRegistry()
    if self:RegistryIsStale() or self.RegistryBuilding then
        self:ShowBuildingMessage()
        self:EnsureRegistryAsync(function(ok)
            if not (ok and self.ResultsPanel and self.ResultsPanel:IsShown()) then return end
            if InCombatLockdown() then
                self:ShowResultsAfterCombat()
                return
            end
            local live = self.SearchBar and self.SearchBar.editbox:GetText()
            if live and live ~= "" then self:ShowResults(live) end
        end)
        return
    end

    local results = self:Find(query)
    local panel = self.ResultsPanel
    local scrollChild = panel.scrollChild
    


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









        local placed = {}
        for i, entry in ipairs(results) do
            local widget = self:AcquireResultWidget(scrollChild, entry, i)
            if not placed[widget] then
                placed[widget] = true
                widget:Show()
                table.insert(panel.resultWidgets, widget)
            end
        end



        panel.countText:SetText(string.format(L["(%d found)"], #panel.resultWidgets))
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





function Search:ShowBuildingMessage()
    self:ShowPanelMessage(L["Indexing settings..."])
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
