

local DF = DandersFrames
local Search = DF.Search
local GUI = DF.GUI
local L = DF.L

local pairs, ipairs, type, rawget, rawset, next, pcall =
    pairs, ipairs, type, rawget, rawset, next, pcall
local gsub = string.gsub






























local FILTER_DEBOUNCE = 0.1

local F = {
    text     = "",
    active   = false,
    compiled = nil,
    hit      = {},
    indexed  = nil,
    inView   = {},
    pageHit  = {},
    pageWhole = {},
    any      = false,
    viewSig  = nil,
    gen      = 0,
}
Search.Filter = F




local function PageDB(page)
    local own = GUI.PageBuildDb and page and GUI.PageBuildDb(page)
    if own then return own end
    return DF.db and DF.db[GUI.SelectedMode]
end


local function CondHidden(w, db)
    local h = type(w) == "table" and rawget(w, "hideOn")
    if type(h) ~= "function" or not db then return false end
    local ok, r = pcall(h, db)
    return ok and r and true or false
end

local function PageTexts(page, name)
    name = name or (page and page.tabName) or ""
    local label = page and (page.searchTabLabel or page.tabLabel) or nil
    return label, (gsub(name, "_", " "))
end

local function PageHasFill(page)
    for _, w in ipairs(page.children or {}) do
        if type(w) == "table" and rawget(w, "layoutFill") then return true end
    end
    return false
end


local dbByTab = {}
local function EntryWouldShow(entry)
    local tab = entry.tab
    local db = dbByTab[tab]
    if db == nil then
        db = PageDB(GUI.Pages and GUI.Pages[tab]) or false
        dbByTab[tab] = db
    end

    if entry.prebuilt then
        return Search:PrebuiltShown(entry, db or nil)
    end
    local w = entry.sourceWidget
    if type(w) ~= "table" then return true end
    if not db then return true end
    if CondHidden(w, db) then return false end
    local g = rawget(w, "settingsGroup")
    if type(g) == "table" and CondHidden(g, db) then return false end
    return true
end






local function ViewPages()
    local inView, names = {}, {}
    for name, btn in pairs(GUI.Tabs or {}) do
        if GUI.Pages and GUI.Pages[name] and GUI:IsTabInView(btn) then
            inView[name] = true
            names[#names + 1] = name
        end
    end
    table.sort(names)
    return inView, table.concat(names, ",")
end

local function Deactivate()
    F.active, F.compiled, F.any = false, nil, false
    F.hit, F.pageHit, F.pageWhole, F.indexed = {}, {}, {}, nil
    F.memo = nil
end





local function MemoKey(sig)
    local src = F.source
    local ix = Search._filterIndex
    return F.text .. "|" .. sig .. "|" .. tostring(GUI.SelectedMode) .. "|"
        .. tostring(src) .. "|" .. tostring(ix and ix.n or 0)
end

function Search:_FilterCompute()
    if F.text == "" then Deactivate() return true end

    local inView, sig = ViewPages()
    F.inView = inView
    local viewMoved = (sig ~= F.viewSig)
    F.viewSig = sig




    F.source = self:_FilterSource(inView)
    if F.memo and F.memo == MemoKey(sig) then
        return true, viewMoved
    end
    local compiled = self:CompileQuery(F.text, F.source, "_filterIndex")
    if not compiled then Deactivate() return true, viewMoved end


    F.partial = not (compiled.index and compiled.index.complete)

    F.gen = F.gen + 1
    F.keepCache = {}
    dbByTab = {}
    F.compiled = compiled
    F.pageWhole = {}
    F.indexed = compiled.index and compiled.index.indexed or nil
    F.hit = self:MatchEntries(compiled, function(e) return e.tab ~= nil and inView[e.tab] == true end)

    local pageHit, pageWhole = {}, {}

    for name in pairs(inView) do
        local label, spaced = PageTexts(GUI.Pages[name], name)
        if self:TextMatchesAll(compiled, { { label, literal = true }, { spaced, literal = true } }) then
            pageWhole[name] = true
            pageHit[name] = true
        end
    end
    F.pageWhole = pageWhole
    local candidate = {}
    for entry in pairs(F.hit) do
        if not candidate[entry.tab] and EntryWouldShow(entry) then candidate[entry.tab] = true end
    end


    local cur = GUI.CurrentPageName
    local curPage = cur and inView[cur] and GUI.Pages[cur]
    if curPage and type(curPage.children) == "table" and #curPage.children > 0 then candidate[cur] = true end




    for tab in pairs(candidate) do
        local page = GUI.Pages and GUI.Pages[tab]
        local kids = page and page.children
        if type(kids) == "table" and #kids > 0 then
            local ok, shows = pcall(self._FilterPage, self, page, PageDB(page), true)
            if not ok then geterrorhandler()(shows) end
            if ok and shows then pageHit[tab] = true end
        else
            pageHit[tab] = true
        end
    end
    F.pageHit, F.pageWhole = pageHit, pageWhole
    F.any = next(pageHit) ~= nil
    if F.partial and not F.any then
        Deactivate()
        F.partial = true
        return false, viewMoved
    end
    F.active = true
    F.memo = (not F.partial) and MemoKey(sig) or nil
    return true, viewMoved
end





local function ClearGroup(g)
    if g.ClearChildFilter then g:ClearChildFilter() end
    for _, e in ipairs(rawget(g, "groupChildren") or {}) do
        local cw = e.widget
        if type(cw) == "table" and rawget(cw, "groupChildren") then ClearGroup(cw) end
    end
end



local function RestoreCard(section)
    local moved = false
    if rawget(section, "dfFilterOpened") then
        section.dfFilterOpened = nil
        section.expanded = false
        if section.ShowFold then section:ShowFold() end
        moved = true
    end
    section.dfFilterUser = nil
    return moved
end

local function OpenCard(section)
    if section.expanded or rawget(section, "dfFilterUser") then return false end
    section.dfFilterOpened = true
    section.expanded = true
    if section.ShowFold then section:ShowFold() end
    return true
end

function Search:_UnfilterPage(page)
    for _, w in ipairs(page.children or {}) do
        if type(w) == "table" then
            if rawget(w, "dfFilterHidden") then rawset(w, "dfFilterHidden", nil) end
            if rawget(w, "groupChildren") then ClearGroup(w) end
            if rawget(w, "sectionChildren") then RestoreCard(w) end
        end
    end


    for _, w in ipairs(page.children or {}) do
        if type(w) == "table" and rawget(w, "dfFoldBodyHidden") then
            rawset(w, "dfFoldBodyHidden", nil)
            if w.ShowFold then w:ShowFold() end
        end
    end
    page._dfFiltered = nil
    return true
end

local function SameCol(a, b)
    return a == b or a == "both" or b == "both"
end







function Search:_FilterPage(page, db, dry)
    local name = page.tabName
    if dry then
        if F.pageWhole[name] or PageHasFill(page) then return true end
    elseif not (F.active and name and F.inView[name]) or F.pageWhole[name] or PageHasFill(page) then




        page._dfShows = (F.active and name and F.inView[name]) and true or nil
        if page._dfFiltered then return self:_UnfilterPage(page) end
        return false
    end
    local moved = false
    local anyShown = false
    local dryHidden = dry and {} or nil
    if not dry then
        moved = not page._dfFiltered
        page._dfFiltered = true
    end
    local keepCache = F.keepCache or {}
    F.keepCache = keepCache
    local function Mark(w, hidden)
        if dry then
            dryHidden[w] = hidden or false
        elseif rawget(w, "dfFilterHidden") ~= hidden then
            rawset(w, "dfFilterHidden", hidden)
            moved = true
        end
    end
    local function IsHidden(w)
        if dry then return dryHidden[w] == true end
        return rawget(w, "dfFilterHidden") and true or false
    end

    local compiled = F.compiled
    local label, spaced = PageTexts(page, name)
    local cardMatch = {}
    local function CardMatched(section)
        if type(section) ~= "table" then return false end
        local m = cardMatch[section]
        if m == nil then
            m = self:TextMatchesAll(compiled, { rawget(section, "sectionTitleText"),
                { label, literal = true }, { spaced, literal = true } })
            cardMatch[section] = m
        end
        return m
    end





    local function Matches(w, section)
        local c = keepCache[w]
        if c ~= nil then return c end
        if CardMatched(section) then
            c = true
        else
            local e = rawget(w, "searchEntry")
            if type(e) ~= "table" then
                c = false
            elseif F.hit[e] then
                c = true
            elseif F.indexed and F.indexed[e] then
                c = false
            else
                c = self:EntryMatchesAll(compiled, e, section and rawget(section, "sectionTitleText"), label, name)
                    and true or false
            end
        end
        keepCache[w] = c
        return c
    end


    local function Keep(w, section, forced)
        if not (forced or Matches(w, section)) then return false end
        return not CondHidden(w, db)
    end



    local function DecideGroup(g, section, forced)
        local kids = rawget(g, "groupChildren") or {}
        local keep, any = {}, false
        for j, e in ipairs(kids) do
            local cw = e.widget
            if type(cw) == "table" and not rawget(cw, "isSectionHeader") then
                local k
                if rawget(cw, "groupChildren") then
                    k = not CondHidden(cw, db) and DecideGroup(cw, section, forced)
                else
                    k = Keep(cw, section, forced)
                end
                keep[j] = k and true or false
                if k then any = true end
            end
        end
        for j, e in ipairs(kids) do
            local cw = e.widget
            if type(cw) == "table" and rawget(cw, "isSectionHeader") then
                local k = false
                for n = j + 1, #kids do
                    local nw = kids[n].widget
                    if type(nw) == "table" and rawget(nw, "isSectionHeader") then break end
                    if keep[n] then k = true break end
                end
                keep[j] = k
            end
        end
        if g.SetChildFiltered and not dry then
            for j, e in ipairs(kids) do
                if e.widget then
                    local want = (not keep[j]) or nil
                    if e.filterHidden ~= want then moved = true end
                    g:SetChildFiltered(e.widget, not keep[j])
                end
            end
        end
        return any
    end

    local children = page.children or {}
    local cardKept = {}





    local underMatched = {}
    do
        local cur = {}
        for _, w in ipairs(children) do
            if type(w) == "table" and not rawget(w, "settingsGroup") then
                local col = rawget(w, "layoutCol") or 1
                if rawget(w, "isSectionHeader") then
                    local gt = rawget(w, "GetText")
                    local title = (type(gt) == "function" and gt(w)) or rawget(w, "title")
                    local m = type(title) == "string" and not CondHidden(w, db) and CardMatched({ sectionTitleText = title })
                    if col == "both" then cur[1], cur[2] = m, m else cur[col] = m end
                else
                    local m
                    if col == "both" then m = cur[1] or cur[2] else m = cur[col] end
                    if m then underMatched[w] = true end
                end
            end
        end
    end
    for _, w in ipairs(children) do
        if type(w) == "table" and not rawget(w, "settingsGroup") then
            local hidden = nil
            local section = rawget(w, "collapsibleSection")
            local later = rawget(w, "sectionChildren") or rawget(w, "isSectionHeader")
            if later or rawget(w, "rightAlign") or rawget(w, "isSyncPoint") then
                hidden = nil
            elseif rawget(w, "isPageFooter") then
                hidden = true
            elseif type(section) == "table" and CondHidden(section, db) then


                hidden = true
            elseif rawget(w, "isSettingsGroup") then
                local any = not CondHidden(w, db) and DecideGroup(w, section, underMatched[w])
                if any then
                    if section then cardKept[section] = true end
                else
                    hidden = true
                end
            elseif Keep(w, section, underMatched[w]) then
                if section then cardKept[section] = true end
            else
                hidden = true
            end


            if not later then
                Mark(w, hidden)
                if not hidden and not (rawget(w, "rightAlign") or rawget(w, "isSyncPoint"))
                    and not CondHidden(w, db) then
                    anyShown = true
                end
            end
        end
    end





    for _, w in ipairs(children) do
        if type(w) == "table" and rawget(w, "sectionChildren") then
            local tick = rawget(w, "headerToggle")
            local keep = not CondHidden(w, db) and (cardKept[w] or CardMatched(w) or underMatched[w]
                or (type(tick) == "table" and Matches(tick, nil)))
            if keep then
                Mark(w, nil)
                anyShown = true
                if not dry then




                    local body = rawget(w, "cardBody")
                    local bodyHidden = type(body) == "table" and IsHidden(body) or false
                    if bodyHidden then
                        if RestoreCard(w) then moved = true end
                    elseif OpenCard(w) then
                        moved = true
                    end



                    if (rawget(w, "dfFoldBodyHidden") or false) ~= bodyHidden then
                        rawset(w, "dfFoldBodyHidden", bodyHidden or nil)
                        if w.ShowFold then w:ShowFold() end
                        moved = true
                    end
                end
            else
                Mark(w, true)
                if not dry and RestoreCard(w) then moved = true end
            end
        end
    end



    for i, h in ipairs(children) do
        if type(h) == "table" and rawget(h, "isSectionHeader") and not rawget(h, "settingsGroup") then
            local col = rawget(h, "layoutCol") or 1
            local keep = false
            for j = i + 1, #children do
                local w = children[j]
                if type(w) == "table" and not rawget(w, "settingsGroup") then
                    local wcol = rawget(w, "layoutCol") or 1
                    if SameCol(col, wcol) then
                        if rawget(w, "isSectionHeader") then break end
                        if not (rawget(w, "rightAlign") or rawget(w, "isSyncPoint"))
                            and not IsHidden(w) then
                            keep = true
                            break
                        end
                    end
                end
            end
            Mark(h, (not keep) or nil)
        end
    end
    if dry then return anyShown end





    if #children > 0 then page._dfShows = anyShown else page._dfShows = nil end
    return moved
end

GUI.FilterPagePass = function(page, db)
    local ok, err = pcall(Search._FilterPage, Search, page, db)
    if not ok and err then geterrorhandler()(err) end
    if page and page.tabName and page.tabName == GUI.CurrentPageName and Search._FilterNote then
        Search:_ReconcileCurrentPage(page)
        Search:_FilterNote()
    end
end




local afterView



local function MoveOffEmptyPage()
    if not (F.active and F.any) then return end
    local cur = GUI.CurrentPageName
    if not cur or not F.inView[cur] or F.pageHit[cur] then return end
    local best, bestY
    for name, btn in pairs(GUI.Tabs or {}) do
        if F.pageHit[name] and btn:IsShown() then
            local _, _, _, _, y = btn:GetPoint(1)
            if y and (not bestY or y > bestY) then best, bestY = name, y end
        end
    end
    if best and GUI.SelectTab then GUI.SelectTab(best) end
end

GUI.FilterNavPrepare = function()
    if F.text == "" then
        if F.active then Deactivate() end
        return false
    end
    local _, viewMoved = Search:_FilterCompute()
    if viewMoved and F.active and not afterView then


        afterView = true
        C_Timer.After(0, function()
            afterView = nil
            MoveOffEmptyPage()
            Search:RefreshFilter(false)
        end)
    end
    return F.active
end

GUI.FilterNavHides = function(btn)
    return F.active and not F.pageHit[btn.tabName]
end

local emptyText
GUI.FilterNavDone = function()
    local show = F.active and not F.any
    if show and not emptyText and GUI.tabContainer then
        emptyText = GUI.tabContainer:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
        emptyText:SetPoint("TOPLEFT", GUI.tabContainer, "TOPLEFT", 8, -12)
        emptyText:SetPoint("TOPRIGHT", GUI.tabContainer, "TOPRIGHT", -8, -12)
        emptyText:SetJustifyH("LEFT")
        emptyText:SetWordWrap(true)
    end
    if emptyText then
        if show then emptyText:SetText(L["No settings found.\nTry different keywords."]) end
        emptyText:SetShown(show)
    end
end







local noteText
function Search:_FilterNote()
    local cur = GUI.CurrentPageName
    local page = cur and GUI.Pages and GUI.Pages[cur]

    local show = F.active and cur and F.inView[cur] and page
        and rawget(page, "_dfShows") == false and true or false
    if show and not noteText and GUI.contentFrame then
        noteText = GUI.contentFrame:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
        noteText:SetPoint("TOPLEFT", GUI.contentFrame, "TOPLEFT", 16, -16)
        noteText:SetPoint("TOPRIGHT", GUI.contentFrame, "TOPRIGHT", -16, -16)
        noteText:SetJustifyH("LEFT")
        noteText:SetWordWrap(true)
        noteText:SetText(L["Nothing on this page matches."])
    end
    if noteText then noteText:SetShown(show) end
end






local navFixQueued
function Search:_ReconcileCurrentPage(page)
    if not F.active then return end
    local name = page and page.tabName
    if not (name and F.inView[name]) then return end
    local shows = rawget(page, "_dfShows")
    if shows == nil or (F.pageHit[name] and true or false) == shows then return end
    F.pageHit[name] = shows or nil
    F.any = next(F.pageHit) ~= nil
    if navFixQueued or not GUI.UpdateTabLayout then return end
    navFixQueued = true

    C_Timer.After(0, function()
        navFixQueued = nil
        F.navDrawn = nil
        if GUI.UpdateTabLayout then GUI:UpdateTabLayout() end
    end)
end


local function NavSig()
    if not F.active then return "off" end
    if not F.any then return "none" end
    local names = {}
    for name in pairs(F.pageHit) do names[#names + 1] = name end
    table.sort(names)
    return table.concat(names, ",")
end









function Search:RefreshFilter(moved)
    local before = F.navDrawn
    if F.text ~= "" then self:_FilterCompute() else Deactivate() end
    local after = NavSig()
    if after ~= before or moved then
        F.navDrawn = after
        if GUI.UpdateTabLayout then GUI:UpdateTabLayout() end
    end
    local cur = GUI.CurrentPageName
    local page = cur and GUI.Pages and GUI.Pages[cur]
    if page then
        local ok, changed = pcall(self._FilterPage, self, page, PageDB(page))
        if not ok then
            geterrorhandler()(changed)
        elseif changed and page.RefreshStates then
            page:RefreshStates()

            if rawget(page, "SetVerticalScroll") or (type(page.SetVerticalScroll) == "function") then
                pcall(page.SetVerticalScroll, page, 0)
            end
        end
        self:_ReconcileCurrentPage(page)
    end
    self:_FilterNote()
end




local PROGRESS_EVERY = 0.15
local function QueueProgressRefresh()
    if F.progressQueued then return end
    F.progressQueued = true
    C_Timer.After(PROGRESS_EVERY, function()
        F.progressQueued = nil
        if F.text ~= "" then Search:RefreshFilter(false) end
    end)
end

local function QueueHomeRefresh()
    if F.homeQueued then return end
    F.homeQueued = true
    C_Timer.After(PROGRESS_EVERY, function()
        F.homeQueued = nil
        if Search.RefreshIfActive then Search:RefreshIfActive() end
    end)
end
function Search:_OnIndexProgress(complete, slot)
    if slot == "_filterIndex" then
        QueueProgressRefresh()
    elseif slot == "_homeIndex" then
        QueueHomeRefresh()
    end
end



function Search:WarmFilterIndex()
    if not (GUI.Tabs and GUI.Pages) then return end
    local inView = ViewPages()
    F.source = self:_FilterSource(inView)
    self:_MatchIndexFor(F.source, "_filterIndex", self.INDEX_SLICE_MS)
end




function Search:ClearFilter()
    if self._filterTimer then self._filterTimer:Cancel(); self._filterTimer = nil end
    local had = F.text ~= "" or F.active
    F.text = ""
    Deactivate()
    F.navDrawn = nil
    for _, page in pairs(GUI.Pages or {}) do
        if page._dfFiltered then self:_UnfilterPage(page) end
    end
    local bar = F.bar
    if bar and bar.editbox and bar.editbox:GetText() ~= "" then
        bar.editbox:SetText("")
        bar.editbox:ClearFocus()
    end
    if had then
        if GUI.UpdateTabLayout then GUI:UpdateTabLayout() end
        local cur = GUI.CurrentPageName
        local page = cur and GUI.Pages and GUI.Pages[cur]
        if page and page.RefreshStates then page:RefreshStates() end
    end
    self:_FilterNote()
end

function Search:FilterActive()
    return F.active
end

function Search:SetFilterText(text)
    text = gsub(gsub(text or "", "^%s+", ""), "%s+$", "")
    if text == F.text then return end
    if text == "" then
        self:ClearFilter()
        return
    end
    F.text = text
    if self._filterTimer then return end
    self._filterTimer = C_Timer.NewTimer(FILTER_DEBOUNCE, function()
        self._filterTimer = nil
        if F.text ~= "" then self:RefreshFilter(true) end
    end)
end


function Search:CreateFilterBar(parent)
    local bar = self:CreateSearchBar(parent, {
        onChange = function(text) Search:SetFilterText(text) end,
        onFocus  = function() Search:WarmFilterIndex() end,
    })
    F.bar = bar
    if parent and type(parent.HookScript) == "function" then
        parent:HookScript("OnShow", function()
            C_Timer.After(1, function()
                if parent:IsVisible() then Search:WarmFilterIndex() end
            end)
        end)
    end
    return bar
end




do
    local baseLink = GUI.LinkToSetting
    if type(baseLink) == "function" then
        GUI.LinkToSetting = function(self, target)
            if F.text ~= "" or F.active then Search:ClearFilter() end
            return baseLink(self, target)
        end
    end
end
