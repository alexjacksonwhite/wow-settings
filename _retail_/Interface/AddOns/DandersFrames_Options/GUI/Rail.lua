


local DF = DandersFrames
local GUI = DF.GUI
local L = DF.L

local ipairs, pairs, type, tostring = ipairs, pairs, type, tostring
local CreateFrame = CreateFrame
local concat = table.concat




















GUI.RailWidth = 62

local C_PANEL, C_BORDER = GUI.Colors.panel, GUI.Colors.border

local railKey
local deckCrumb
local underline
local deckFrame

local function Resolve(v)
    if type(v) == "function" then return v() end
    return v
end




local function InRail(def)
    return def.alwaysInRail or not def.isEnabled or def.isEnabled() and true or false
end

function GUI:IsModuleInRail(id)
    local def = GUI:GetModule(id)
    return def ~= nil and InRail(def)
end


local function SyncRailItems(rail)
    local ids, items = {}, {}
    for _, def in ipairs(GUI:GetModules()) do
        if InRail(def) then
            ids[#ids + 1] = def.id
            items[#items + 1] = {
                id = def.id,
                icon = def.icon,
                slot = def.slot,
                label = function() return Resolve(def.railLabel) or GUI:ModuleLabel(def) end,
                tooltip = function() return GUI:ModuleLabel(def) end,
                accent = def.accent,
                dividerAfter = def.dividerAfter,
            }
        end
    end



    local key = concat(ids, ",") .. "#" .. tostring(GUI._moduleGen or 0)
    if key ~= railKey then
        railKey = key
        rail:SetItems(items)
        for _, id in ipairs(ids) do rail:SetDisabled(id, GUI:IsModuleLocked(id)) end
    end
end






function GUI:RefreshRailBadges()
    local rail = GUI.ModuleRail
    if not rail then return end
    local seen = DandersFramesDB_v2 and DandersFramesDB_v2.seenTabs
    local new = {}
    for name in pairs(GUI.NewTabs or {}) do
        if not (seen and seen[name]) and GUI.Tabs and GUI.Tabs[name] then
            local id = GUI:ModuleForPage(name)
            if id then new[id] = true end
        end
    end
    local attention = GUI.Home and GUI.Home.BadgeCount and GUI.Home.BadgeCount() or 0
    for _, id in ipairs(rail:GetItemIds()) do
        if id == "home" and attention > 0 then
            rail:SetBadge(id, tostring(attention))
        else
            rail:SetBadge(id, new[id] and L["New"] or nil)
        end
    end
end








local function BuildDeckTabs(def)
    if not def.tabs or def._deckTabs or not deckFrame then return end
    def._deckTabs = {}
    local prev
    for _, tab in ipairs(def.tabs) do
        local b = CreateFrame("Button", nil, deckFrame, "BackdropTemplate")


        if prev then
            b:SetPoint("LEFT", prev, "RIGHT", GUI.SnapLen(b, GUI.DECK_TAB_GAP), 0)
        else
            b:SetPoint("LEFT", deckFrame, "LEFT", GUI.SnapLen(b, GUI.DECK_TAB_LEFT), 1)
        end
        GUI:StyleButton(b, {
            tab = true, tabStripe = false,
            text = Resolve(tab.deckLabel or tab.label),
            accent = Resolve(tab.accent),


            width = tab.width or def.tabWidth or 70, height = 24, font = "DFFontHighlight",
        })
        local moduleId, tabId = def.id, tab.id
        b:SetScript("OnClick", function() GUI:SelectModule(moduleId, tabId) end)
        GUI:AttachModuleButton(moduleId, tabId, b)
        def._deckTabs[tabId] = b
        prev = b
    end
end









GUI.DECK_TAB_LEFT, GUI.DECK_TAB_GAP, GUI.DECK_ROW_GAP = 12, 4, 12


GUI.DECK_CLUSTER_MARGIN, GUI.DECK_CLUSTER_GAP, GUI.DECK_UNDO_GAP = 33, 4, 12

function GUI:ModuleDeckTabsWidth(def)
    local tabs = def and def.tabs and def._deckTabs
    if not tabs then return 0 end
    local w, n = GUI.DECK_TAB_LEFT, 0
    for _, tab in ipairs(def.tabs) do
        local b = tabs[tab.id]
        if b then
            w = w + (b:GetWidth() or 0)
            n = n + 1
        end
    end
    if n == 0 then return 0 end
    return w + GUI.DECK_TAB_GAP * (n - 1)
end

function GUI:DeckClusterWidth()
    local lock, test = GUI.LockButton, GUI.TestButton
    if not (lock and test) then return 0 end
    local w = GUI.DECK_CLUSTER_MARGIN + lock:GetWidth() + GUI.DECK_CLUSTER_GAP + test:GetWidth()
    local undo, redo = GUI.UndoButton, GUI.RedoButton
    if undo and redo and undo:IsShown() then
        w = w + GUI.DECK_UNDO_GAP + redo:GetWidth() + GUI.DECK_CLUSTER_GAP + undo:GetWidth()
    end
    return w
end

function GUI:ModuleDeckMinWidth(def)
    local tabs = GUI:ModuleDeckTabsWidth(def)
    local floor = def and def.minWindowWidth
    if tabs <= 0 then return floor end
    local want = (GUI.RailWidth or 0) + tabs + GUI.DECK_ROW_GAP + GUI:DeckClusterWidth()
    if floor and floor > want then want = floor end
    return math.ceil(want)
end







function GUI:BuildModuleShell(frame, deck2, saveWindowPos)
    local W = GUI.RailWidth

    local rail = GUI:CreateIconRail(frame, {
        width = W - 1,
        onSelect = function(id)


            local overlay = GUI.changelogOverlay
            if overlay and overlay:IsShown() then overlay:Hide() end
            if id == GUI.CurrentModuleId() or GUI:IsModuleLocked(id) then return end
            GUI:SelectModule(id)
        end,
    })
    rail:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -30)
    rail:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 36)
    rail:SetFrameLevel(frame:GetFrameLevel() + 1)
    local bg = rail:CreateTexture(nil, "BACKGROUND", nil, -1)
    bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    bg:SetAllPoints(rail)
    bg:SetVertexColor(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.35)
    local divider = rail:CreateTexture(nil, "BORDER")
    divider:SetTexture("Interface\\Buttons\\WHITE8x8")
    divider:SetPoint("TOPRIGHT", rail, "TOPRIGHT", 0, 0)
    divider:SetPoint("BOTTOMRIGHT", rail, "BOTTOMRIGHT", 0, 0)
    divider:SetWidth(1)
    divider:SetVertexColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.6)

    rail:EnableMouse(true)
    rail:RegisterForDrag("LeftButton")
    rail:SetScript("OnDragStart", function() frame:StartMoving() end)
    if saveWindowPos then rail:SetScript("OnDragStop", saveWindowPos) end
    GUI.ModuleRail = rail


    GUI.OnModuleLockChanged = function(id, locked) rail:SetDisabled(id, locked) end


    deckFrame = deck2
    for _, def in ipairs(GUI:GetModules()) do BuildDeckTabs(def) end
    local group = GUI:GetModule("group")
    if group and group._deckTabs then
        GUI.PartyButton = group._deckTabs.party
        GUI.RaidButton = group._deckTabs.raid
    end
    underline = GUI:CreateSelectionMarker(deck2, { axis = "x", thickness = 3 })
    GUI.ModeUnderline = underline


    deckCrumb = deck2:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    deckCrumb:SetPoint("LEFT", deck2, "LEFT", 14, 1)
    deckCrumb:SetJustifyH("LEFT")
    deckCrumb:SetWordWrap(false)
    deckCrumb:Hide()
    GUI.ModuleCrumb = deckCrumb

    SyncRailItems(rail)
    return rail
end





function GUI:RefreshModuleShell(instant)
    local rail = GUI.ModuleRail
    if not rail then return end

    GUI._shellPaints = (GUI._shellPaints or 0) + 1
    local cur = GUI.CurrentModuleId()
    SyncRailItems(rail)
    rail:Select(cur, instant)
    GUI:RefreshRailBadges()

    local curDef = GUI:GetModule(cur)
    local activeBtn, activeAccent
    for _, def in ipairs(GUI:GetModules()) do
        BuildDeckTabs(def)
        local tabs = def._deckTabs
        if tabs then
            local on = (def == curDef)
            local activeId = on and def.activeTab and def.activeTab() or nil
            for _, tab in ipairs(def.tabs) do
                local b = tabs[tab.id]
                if on then b:Show() else b:Hide() end
                local isActive = on and activeId == tab.id
                b:SetActive(isActive)


                if tab.mark or rawget(b, "dfLabelMark") then
                    local spec = on and Resolve(tab.mark) or nil
                    if spec and spec.grow == nil then spec.grow = true end
                    GUI:SetLabelMark(b, spec)
                end
                if isActive then activeBtn, activeAccent = b, Resolve(tab.accent) end
            end
        end
    end
    if activeBtn then
        underline:SetTo(activeBtn, activeAccent, instant)
    else
        underline:Clear()
    end

    if curDef and not curDef._deckTabs then
        local c = Resolve(curDef.accent) or GUI:GetAccent()
        deckCrumb:SetText(GUI:ModuleLabel(curDef) or "")
        deckCrumb:SetTextColor(c.r, c.g, c.b)
        deckCrumb:Show()
    else
        deckCrumb:Hide()
    end
end











function GUI:LastModuleOnOpen()
    local ws = DF.GetWindowState and DF:GetWindowState()
    return ws and ws.lastModule or nil
end









function GUI:ModuleToOpen(id, updated)
    if GUI.EvaluateAttention then GUI:EvaluateAttention() end
    if not GUI:GetModule("home") then return id end
    if updated then return "home" end
    if GUI.HomeHasConflict and GUI:HomeHasConflict() then return "home" end

    local effective = id or "group"
    if GUI:GetModule(effective) and not GUI:IsModuleInRail(effective) then return "home" end
    return id
end

function GUI:RestoreModuleOnOpen(id)
    local def = id and GUI:GetModule(id)
    if id == "global" then
        if not GUI.GlobalView and not GUI:IsModuleLocked("global") then
            GUI:SelectModule("global")
        end
    elseif id == "profiles" then


        if not GUI.ProfilesView and not GUI:IsModuleLocked("profiles") then
            GUI:SelectModule("profiles")
        end
    elseif def and (def.placeholder or def.view) then
        GUI:SelectModule(id)
    elseif def and def.sidebarModule then


        if GUI.ModuleView ~= id and not GUI:IsModulePickLocked(id) then
            GUI:SelectModule(id)
        end
    elseif id == "clicks" then



        if GUI:IsModuleLocked("clicks") or DF.testMode or DF.raidTestMode then return end
        local B = DF.MoverBridge
        if B and B.IsSessionActive and B:IsSessionActive() then return end
        if GUI.SelectedMode ~= "clicks" then GUI:SelectModule("clicks") end
    end


end






function GUI:GetPlaceholderPanel()
    local panel = GUI.PlaceholderPanel
    if panel then return panel end
    local frame = DF.GUIFrame
    if not frame then return nil end
    panel = CreateFrame("Frame", nil, frame)
    panel:SetPoint("TOPLEFT", GUI.RailWidth + 12, -64)
    panel:SetPoint("BOTTOMRIGHT", -12, 36)
    panel:SetFrameLevel(frame:GetFrameLevel() + 2)

    local icon = panel:CreateTexture(nil, "ARTWORK")
    icon:SetSize(48, 48)
    icon:SetPoint("CENTER", panel, "CENTER", 0, 40)
    local dim = GUI.Colors.textDim
    icon:SetVertexColor(dim.r, dim.g, dim.b)
    panel.Icon = icon

    local title = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    title:SetPoint("TOP", icon, "BOTTOM", 0, -12)
    panel.Title = title

    local note = panel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    note:SetPoint("TOP", title, "BOTTOM", 0, -6)
    note:SetTextColor(dim.r, dim.g, dim.b)
    note:SetText(L["Coming in a later update."])
    panel.Note = note


    local action = CreateFrame("Button", nil, panel, "BackdropTemplate")
    action:SetPoint("TOP", note, "BOTTOM", 0, -14)
    GUI:StyleButton(action, { width = 140, height = 26, text = "" })
    action:Hide()
    panel.Action = action

    panel:Hide()
    GUI.PlaceholderPanel = panel
    return panel
end



function GUI:HideModuleViews(keepId)
    for _, def in ipairs(GUI:GetModules()) do
        if def.view and def.id ~= keepId and def.hideView then def.hideView() end
    end
end

function GUI:PaintPlaceholderPanel(def)
    GUI:HideModuleViews(def and def.id)

    if def and def.view and def.showView then
        if GUI.PlaceholderPanel then GUI.PlaceholderPanel:Hide() end
        def.showView()
        return
    end
    local panel = GUI:GetPlaceholderPanel()
    if not panel then return end
    panel.Icon:SetTexture(def.icon)
    panel.Title:SetText(GUI:ModuleLabel(def) or "")




    local note = def.placeholderNote and def.placeholderNote()
    panel.Note:SetText(note or L["Coming in a later update."])
    local act = def.placeholderAction and def.placeholderAction()
    if panel.Action then
        if type(act) == "table" and act.label then
            if panel.Action.Text then panel.Action.Text:SetText(act.label) end
            panel.Action:SetScript("OnClick", act.onClick)
            panel.Action:Show()
        else
            panel.Action:SetScript("OnClick", nil)
            panel.Action:Hide()
        end
    end
    panel:Show()
end







function GUI:CreateModuleView(top)
    local frame = DF.GUIFrame
    if not frame then return nil end
    top = top or 0
    local view = CreateFrame("Frame", nil, frame)
    view:SetPoint("TOPLEFT", GUI.RailWidth + 12, -64)
    view:SetPoint("BOTTOMRIGHT", -12, 36)
    view:SetFrameLevel(frame:GetFrameLevel() + 2)
    view:Hide()

    local gutter = (GUI.Scroll and GUI.Scroll.gutter) or 14
    local scroll = CreateFrame("ScrollFrame", nil, view, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", view, "TOPLEFT", 0, -top)
    scroll:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -gutter, 0)
    if GUI.StyleScrollBar then GUI.StyleScrollBar(scroll) end
    if GUI.PinScrollBar then GUI.PinScrollBar(scroll, view, -top, 0) end
    local body = CreateFrame("Frame", nil, scroll)
    body:SetSize(1, 1)
    scroll:SetScrollChild(body)
    view.scroll, view.body = scroll, body
    return view
end
