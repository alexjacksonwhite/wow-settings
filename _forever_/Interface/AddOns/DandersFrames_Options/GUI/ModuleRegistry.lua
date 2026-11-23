



local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L

local ipairs, pairs, type, tostring, pcall = ipairs, pairs, type, tostring, pcall
local format = string.format
local tsort = table.sort



















local modules = {}
local ordered = {}
local locks = {}

local SLOT_RANK = { top = 1, bottom = 2 }



GUI.ClicksAccent = GUI.ClicksAccent or { r = 0.2, g = 0.8, b = 0.4 }


GUI.UnitsAccent = GUI.UnitsAccent or { r = 0.651, g = 0.420, b = 1.0 }



GUI.ModulePageOwner = GUI.ModulePageOwner or {}

local ICONS = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\"

local function Resort()
    tsort(ordered, function(a, b)
        local sa, sb = SLOT_RANK[a.slot] or 1, SLOT_RANK[b.slot] or 1
        if sa ~= sb then return sa < sb end
        if a.order ~= b.order then return a.order < b.order end
        return a.id < b.id
    end)
end


















function GUI:RegisterModule(def)
    if type(def) ~= "table" or type(def.id) ~= "string" then
        DF:DebugError("GUI", "RegisterModule: a module needs a string id")
        return nil
    end
    local old = modules[def.id]
    if old then
        for i = #ordered, 1, -1 do
            if ordered[i] == old then table.remove(ordered, i) end
        end
        def._buttons = def._buttons or old._buttons


        if old._deckTabs and old._deckTabs ~= def._deckTabs then
            for tabId, b in pairs(old._deckTabs) do
                if b.Hide then b:Hide() end
                if def._buttons[tabId] == b then def._buttons[tabId] = nil end
            end
        end
    end


    GUI._moduleGen = (GUI._moduleGen or 0) + 1
    def.order = def.order or 100
    def.slot = def.slot or "top"
    def._buttons = def._buttons or {}
    modules[def.id] = def
    ordered[#ordered + 1] = def
    Resort()
    return def
end


function GUI:GetModules()
    local out = {}
    for i = 1, #ordered do out[i] = ordered[i] end
    return out
end





local function CurrentModuleId()


    if GUI.PlaceholderView then return GUI.PlaceholderView end


    if GUI.ModuleView then return GUI.ModuleView end

    if GUI.ProfilesView then return "profiles" end
    if GUI.SelectedMode == "clicks" then return "clicks" end
    if GUI.GlobalView == true then return "global" end
    return "group"
end
GUI.CurrentModuleId = CurrentModuleId







function GUI:SyncSelectedModule()
    local id = CurrentModuleId()
    GUI.SelectedModule = id
    local f = DF.GUIFrame
    if f and f.IsShown and f:IsShown() and DF.GetWindowState then
        local ws = DF:GetWindowState()
        if ws then
            ws.lastModule = id
            ws.lastTab = (id == "group") and GUI.SelectedMode or nil
        end
    end
    return id
end


function GUI:GetModule(id)
    return modules[id or CurrentModuleId()]
end

function GUI:ModuleLabel(def)
    local label = def and def.label
    if type(label) == "function" then return label() end
    return label
end




function GUI:IsModuleOn(def)
    if type(def) == "string" then def = modules[def] end
    if not def or def.placeholder or def.comingSoon then return false end
    if def.isEnabled then return def.isEnabled() and true or false end
    return true
end



function GUI:ModuleStatus(def)
    if type(def) == "string" then def = modules[def] end
    local fn = def and def.status
    if type(fn) ~= "function" then return "" end
    local ok, text = pcall(fn)
    return (ok and type(text) == "string") and text or ""
end


function GUI:ModuleText(def, field)
    local v = def and def[field]
    if type(v) == "function" then return v() end
    return v
end




















function GUI:GetModuleReset(def)
    if type(def) == "string" then def = modules[def] end
    if not def or def.placeholder or def.comingSoon then return nil end
    local r = def.reset
    if type(r) ~= "table" or type(r.run) ~= "function" or type(r.covers) ~= "function" then return nil end
    if type(r.available) == "function" then
        local ok, yes = pcall(r.available)
        if not (ok and yes) then return nil end
    end
    return r
end



function GUI:ModuleForPage(name)
    local owner = name and GUI.ModulePageOwner and GUI.ModulePageOwner[name]
    if owner and modules[owner] then return owner end
    for i = 1, #ordered do
        local def = ordered[i]
        if def.ownsPage and def.ownsPage(name) then return def.id end
    end
end











function GUI:RefreshPageMarks()
    if not (GUI.Tabs and GUI.SetLabelMark) then return end
    local owners = GUI.ModulePageOwner or {}
    for name, btn in pairs(GUI.Tabs) do
        local def = owners[name] and modules[owners[name]]
        local fn = def and def.pageMark
        local spec
        if fn then
            local ok, s = pcall(fn, name)
            spec = ok and s or nil
        end
        if spec or rawget(btn, "dfLabelMark") then GUI:SetLabelMark(btn, spec) end
    end
end










local function LockKey(id, tabId)
    return tabId and (id .. ":" .. tostring(tabId)) or id
end



local function PaintLocked(btn, locked)
    if locked then
        btn.disabled = true
        btn:EnableMouse(false)
        btn.Text:SetTextColor(0.2, 0.2, 0.2)
        btn.Text:SetAlpha(0.8)
        btn:SetBackdropColor(0.1, 0.1, 0.1, 0.5)
        btn:SetBackdropBorderColor(0.2, 0.2, 0.2, 0.5)
    else
        btn.disabled = false
        btn:EnableMouse(true)
        btn.Text:SetAlpha(1)
    end
end




function GUI:SetModuleLocked(id, locked, tabId)
    local def = modules[id]
    if not def then return end
    locks[LockKey(id, tabId)] = locked and true or nil
    for key, btn in pairs(def._buttons) do
        if tabId == nil or key == tabId then
            local isLocked = locks[id] or (key ~= "_" and locks[LockKey(id, key)]) or false
            PaintLocked(btn, isLocked)
        end
    end
    if tabId == nil and GUI.OnModuleLockChanged then
        GUI.OnModuleLockChanged(id, locks[id] == true)
    end


    if GUI.RefreshHomeView then GUI:RefreshHomeView() end
    if GUI.RefreshModulesView then GUI:RefreshModulesView() end
end

function GUI:IsModuleLocked(id, tabId)
    if locks[id] then return true end
    return tabId ~= nil and locks[LockKey(id, tabId)] == true
end







function GUI:IsModulePickLocked(id, tabId)
    local def = modules[id]
    if not def then return false end
    if tabId == nil and def.defaultTab then tabId = def.defaultTab() end
    return GUI:IsModuleLocked(id, tabId)
end




function GUI:AttachModuleButton(id, tabId, btn)
    local def = modules[id]
    if not def or not btn then return end
    def._buttons[tabId or "_"] = btn
end

















local function DeferForMoverSession(id, tabId)
    if GUI._moverOwnedClick then return false end
    if tabId and id == CurrentModuleId() and GUI.SelectedMode == tabId then return false end
    local B = DF.MoverBridge
    if not (B and B.IsSessionActive and B:IsSessionActive()) then return false end
    B:EndSessionThen(function() GUI:SelectModule(id, tabId) end)
    return true
end

function GUI:SelectModule(id, tabId, opts)
    local def = modules[id]
    if not def then
        DF:DebugWarn("GUI", "SelectModule: no module '%s'", tostring(id))
        return false
    end

    if tabId == nil and def.defaultTab then tabId = def.defaultTab() end
    local forPage = opts and opts.forPage

    if not forPage and def.endsMoverSession and DeferForMoverSession(id, tabId) then
        return false
    end

    local fromId = CurrentModuleId()
    local paintsBefore = GUI._shellPaints
    if fromId ~= id then
        local from = modules[fromId]
        if from and from.onLeave then from.onLeave() end
    end

    if forPage then
        if def.onEnterForPage then def.onEnterForPage(tabId, forPage) end
    elseif def.onEnter then
        def.onEnter(tabId)
    end


    GUI._leavingProfiles = nil
    GUI:SyncSelectedModule()




    if GUI.UpdateTestButtonState then GUI.UpdateTestButtonState() end
    if DF.TestPanel and DF.TestPanel:IsShown() then DF.TestPanel:UpdateStateNoCallback() end








    if not forPage and GUI.RefreshModuleShell and GUI._shellPaints == paintsBefore then
        local f = DF.GUIFrame
        GUI:RefreshModuleShell(not (f and f.IsShown and f:IsShown()))
    end
    return true
end













local function LeaveGlobalTo(mode)
    if not ((GUI.GlobalView or GUI._leavingProfiles) and GUI.SelectedMode == mode) then return false end
    GUI:EnterView(false)
    GUI.SelectTab(GUI:LastTabInView())
    return true
end

local function EnterParty()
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
    GUI.UpdateThemeColors()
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
end

local function EnterRaid()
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
    GUI.UpdateThemeColors()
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
end

GUI:RegisterModule({
    id = "group",
    label = function() return L["Group Frames"] end,
    railLabel = function() return L["Groups"] end,
    icon = ICONS .. "groups.png",
    order = 10,
    slot = "top",
    tabs = {
        { id = "party", label = function() return L["Party"] end,
          deckLabel = function() return L["PARTY"] end,
          accent = function() return GUI.GetThemeColorFor(false) end },
        { id = "raid",  label = function() return L["Raid"] end,
          deckLabel = function() return L["RAID"] end,
          accent = function() return GUI.GetThemeColorFor(true) end },
    },

    activeTab = function() return GUI.SelectedMode end,
    sidebar = true,
    endsMoverSession = true,
    accent = function() return GUI.GetThemeColorFor(GUI.SelectedMode == "raid") end,


    isEnabled = function()
        local db = DF.db
        return not db or db.partyEnabled ~= false or db.raidEnabled ~= false
    end,


    status = function()
        local db = DF.db
        local party = not db or db.partyEnabled ~= false
        local raid = not db or db.raidEnabled ~= false
        if party and raid then return format("%s \194\183 %s", L["Party"], L["Raid"]) end
        if party then return format(L["%s only"], L["Party"]) end
        if raid then return format(L["%s only"], L["Raid"]) end
        return L["Off"]
    end,
    description = function() return L["Party and raid frames: layout, bars, auras and indicators."] end,


    ownsPage = function(name)
        return not GUI.IsGlobalPage(name)
            and not (GUI.IsProfilesPage and GUI.IsProfilesPage(name))
            and not (GUI.ModulePageOwner and GUI.ModulePageOwner[name])
    end,

    defaultTab = function()
        if GUI.SelectedMode == "party" or GUI.SelectedMode == "raid" then return GUI.SelectedMode end
        return GUI._lastFrameMode or "party"
    end,
    onEnter = function(tabId)
        if tabId == "raid" then EnterRaid() else EnterParty() end
    end,

    onEnterForPage = function() GUI:EnterView(false) end,



    reset = {
        covers = function()
            return {
                L["All party and raid frame settings, including positions, pinned frames, auto layouts and synced sections"],
                L["The Party and Raid Aura Designer and Text Designer setups"],
            }
        end,
        keeps = function()
            return {
                L["whether Party and Raid are on, settings on the Global page, and designer presets saved under other names"],
            }
        end,
        run = function() return DF:ResetGroupFrames() end,
    },
})






local function EnterClicks()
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
    GUI.UpdateThemeColors()
    GUI:ShowClickCastingContent()
end

GUI:RegisterModule({
    id = "clicks",
    label = function() return L["Click-Casting"] end,
    railLabel = function() return L["Binds"] end,
    icon = ICONS .. "mouse.png",
    order = 20,
    slot = "top",
    sidebar = false,
    endsMoverSession = true,


    accent = function() return GUI.ClicksAccent end,



    isEnabled = function()
        local CC = DF.ClickCast
        return not (CC and CC.db) or CC.db.enabled and true or false
    end,
    status = function()
        local CC = DF.ClickCast
        if CC and CC.db and not CC.db.enabled then return L["Off"] end
        local list = CC and CC.db and CC.db.bindings
        if type(list) ~= "table" then return L["On"] end
        return format(L["%d bindings"], #list)
    end,
    description = function() return L["Click-cast bindings for every frame."] end,
    onEnter = EnterClicks,



    reset = {
        available = function()
            local CC = DF.ClickCast
            return CC and CC.db and CC.ResetActiveProfile and CC.GetActiveProfileName and true or false
        end,
        covers = function()
            return {
                L["All bindings, custom macros and saved consumables in the profile, and its options"],
            }
        end,
        keeps = function()
            return {
                L["whether click-casting is on, and the settings every click-casting profile shares"],
            }
        end,
        scope = function()
            local CC = DF.ClickCast
            local name = CC and CC.GetActiveProfileName and CC:GetActiveProfileName() or ""
            return format(L["Only the current click-casting profile, %s, is reset. Your other click-casting profiles are untouched."], name)
        end,
        run = function()
            local CC = DF.ClickCast
            return CC and CC.ResetActiveProfile and CC:ResetActiveProfile() or false
        end,
    },
})








GUI:RegisterModule({
    id = "global",
    label = function() return L["Global"] end,
    railLabel = function() return L["Global"] end,
    icon = ICONS .. "settings.png",
    order = 90,
    slot = "bottom",
    sidebar = true,
    accent = function() return GUI.GlobalAccent end,

    noTile = true,
    isEnabled = function() return true end,
    status = function() return L["Fonts, colors and integrations"] end,
    ownsPage = function(name) return GUI.IsGlobalPage(name) end,
    onEnter = function()


        if GUI.GlobalView and not GUI._leavingProfiles then return end
        GUI:EnterView(true)
        GUI.SelectTab(GUI:LastTabInView())
    end,
    onEnterForPage = function() GUI:EnterView(true) end,
})














local function ViewModule(def)
    if not def.view then def.placeholder = true end
    def.sidebar = false
    def.accent = def.accent or function() return GUI.Colors.text end
    def.onEnter = function()
        GUI.PlaceholderView = def.id
        GUI:ShowPlaceholderContent(def)
        GUI.UpdateThemeColors()
    end
    def.onLeave = function()
        GUI.PlaceholderView = nil
        if def.hideView then def.hideView() end
        GUI:ShowNormalContent()
    end
    GUI:RegisterModule(def)
end

ViewModule({
    id = "home",
    label = function() return L["Home"] end,
    icon = ICONS .. "home.png",
    order = 0,
    slot = "top",
    dividerAfter = true,
    noTile = true,
    view = true,

    showView = function() if GUI.ShowHomeView then GUI:ShowHomeView() end end,
    hideView = function() if GUI.HideHomeView then GUI:HideHomeView() end end,
})

ViewModule({
    id = "units",
    label = function() return L["Unit Frames"] end,
    railLabel = function() return L["Units"] end,
    icon = ICONS .. "person.png",
    order = 15,
    slot = "top",
    accent = function() return GUI.UnitsAccent end,
    comingSoon = true,
    status = function() return L["Coming in a later update."] end,
    description = function() return L["Player, target, target of target, focus, pet and boss frames."] end,
})

ViewModule({
    id = "modules",
    label = function() return L["Modules"] end,
    icon = ICONS .. "extension.png",
    order = 80,
    slot = "bottom",
    noTile = true,
    view = true,
    showView = function() if GUI.ShowModulesView then GUI:ShowModulesView() end end,
    hideView = function() if GUI.HideModulesView then GUI:HideModulesView() end end,
})














local function EnterProfilesView()
    if GUI.SelectedMode == "clicks" then
        GUI.SelectedMode = GUI._lastFrameMode or "party"

        if DF.Search and DF.Search.InvalidateRegistry then DF.Search:InvalidateRegistry() end
    end
    GUI.ProfilesView = true
    GUI:SyncSelectedModule()
    if GUI.CurrentAccent then GUI:SetAccent(GUI.CurrentAccent()) end


    local held = GUI._redirectingTab
    GUI._redirectingTab = true
    GUI:ShowNormalContent()
    GUI._redirectingTab = held
end

GUI:RegisterModule({
    id = "profiles",
    label = function() return L["Profiles"] end,
    icon = ICONS .. "account_circle.png",
    order = 85,
    slot = "bottom",
    noTile = true,
    sidebar = true,


    accent = function()
        if GUI.ProfilesView and GUI.CurrentAccent then return GUI.CurrentAccent() end
        return GUI.GlobalAccent or GUI.Colors.text
    end,
    isEnabled = function() return true end,
    ownsPage = function(name) return GUI.IsProfilesPage and GUI.IsProfilesPage(name) or false end,


    onEnter = function(tabId)
        local want = tabId and GUI.IsProfilesPage and GUI.IsProfilesPage(tabId)
            and GUI.Tabs and GUI.Tabs[tabId] and tabId or nil
        if GUI.ProfilesView and not want then return end
        EnterProfilesView()
        local page = want or GUI:LastTabInView()
        if page then GUI.SelectTab(page) end
    end,
    onEnterForPage = function() EnterProfilesView() end,
    onLeave = function()
        GUI.ProfilesView = false
        GUI._leavingProfiles = true
    end,
})








function GUI:SetUnderlyingFrameMode(mode)
    if mode ~= "party" and mode ~= "raid" then return false end
    if GUI.SelectedMode == mode then return true end
    if GUI:IsModuleLocked("group", mode) then return false end
    local B = DF.MoverBridge
    if B and B.IsSessionActive and B:IsSessionActive() and B.EndSessionThen then
        B:EndSessionThen(function() GUI:SetUnderlyingFrameMode(mode) end)
        return false
    end
    if mode == "raid" then EnterRaid() else EnterParty() end
    GUI:SyncSelectedModule()

    if GUI.ProfilesView and GUI.CurrentAccent then
        GUI:SetAccent(GUI.CurrentAccent())
        GUI.UpdateThemeColors()
    end
    return GUI.SelectedMode == mode
end

































function GUI:SetPageModule(pageName, moduleId)
    if type(pageName) ~= "string" then return end
    GUI.ModulePageOwner[pageName] = moduleId
end




function GUI:ModulePageInView(name)
    local owner = name and GUI.ModulePageOwner[name]
    local def = owner and modules[owner]
    if def and def.pageInView then return def.pageInView(name) ~= false end
    return true
end

function GUI:PageWantsOtherTab(name)
    local owner = name and GUI.ModulePageOwner[name]
    local def = owner and modules[owner]
    if not (def and def.tabForPage and def.activeTab) then return false end
    local want = def.tabForPage(name)
    return want ~= nil and want ~= def.activeTab()
end




function GUI:EnterModuleView(id)
    if GUI.SelectedMode == "clicks" then
        GUI.SelectedMode = GUI._lastFrameMode or "party"
        if DF.Search and DF.Search.InvalidateRegistry then DF.Search:InvalidateRegistry() end
    end
    GUI.ModuleView = id
    GUI:SyncSelectedModule()
    if GUI.CurrentAccent then GUI:SetAccent(GUI.CurrentAccent()) end
    local held = GUI._redirectingTab
    GUI._redirectingTab = true
    GUI:ShowNormalContent()
    GUI._redirectingTab = held
end

function GUI:SidebarModule(def)
    if type(def) ~= "table" or type(def.id) ~= "string" then
        DF:DebugError("GUI", "SidebarModule: a module needs a string id")
        return nil
    end
    local id = def.id
    def.sidebar = true
    def.sidebarModule = true
    def.placeholder, def.comingSoon, def.view = nil, nil, nil
    def.ownsPage = def.ownsPage or function(name) return GUI.ModulePageOwner[name] == id end
    def.onEnter = function(tabId)
        local entering = GUI.ModuleView ~= id
        local from = (not entering) and GUI.CurrentPageName or nil
        if entering then GUI:EnterModuleView(id) end
        if tabId ~= nil and def.onTab then def.onTab(tabId) end


        if def.pageInView and GUI.UpdateTabLayout then GUI:UpdateTabLayout() end
        if def.pageForTab then
            local page = def.pageForTab(tabId, from or GUI:LastTabInView())
            if page then GUI.SelectTab(page) end
            if not entering then GUI.UpdateThemeColors() end
        elseif entering then
            local page = GUI:LastTabInView()
            if page then GUI.SelectTab(page) end
        else


            GUI:RefreshCurrentPageForModeSwitch()
            GUI.UpdateThemeColors()
        end
    end
    def.onEnterForPage = function(tabId, forPage)

        if forPage and def.tabForPage then tabId = def.tabForPage(forPage) or tabId end
        if GUI.ModuleView ~= id then GUI:EnterModuleView(id) end
        if tabId ~= nil and def.onTab then def.onTab(tabId) end
        if def.pageInView and GUI.UpdateTabLayout then GUI:UpdateTabLayout() end
    end
    def.onLeave = function()
        GUI.ModuleView = nil


        GUI._leavingProfiles = true
    end
    return GUI:RegisterModule(def)
end



local function PageBuildFn(page, field)
    local fn = page[field]
    if fn == nil then
        local owner = page.tabName and GUI.ModulePageOwner[page.tabName]
        local def = owner and modules[owner]
        fn = def and def[field]
    end
    return fn
end

function GUI.PageBuildKey(page)
    local fn = page and PageBuildFn(page, "buildKey")
    if fn then return fn(page.tabName, page) end
end

function GUI.PageBuildDb(page)
    local fn = page and PageBuildFn(page, "buildDb")
    if fn then return fn(page.tabName, page) end
end







function GUI.PageLinkFor(page, id)
    local map = type(page) == "table" and rawget(page, "mapPageLink")
    if type(map) == "function" then
        local mapped = map(id)
        if mapped ~= nil then return mapped end
    end
    return id
end




function GUI:RunPageProviders(CreateCategory, CreateSubTab, BuildPage)
    local list = DF.GUIPageProviders
    if type(list) ~= "table" then return end
    for i = 1, #list do
        local provider = list[i]
        if type(provider) == "function" then
            local ok, err = pcall(provider, GUI, CreateCategory, CreateSubTab, BuildPage, L)
            if not ok then
                DF:DebugError("GUI", "page provider %d failed: %s", i, tostring(err))
            end
        end
    end
end

GUI:SyncSelectedModule()
