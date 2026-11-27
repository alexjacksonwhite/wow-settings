





local DF = DandersFrames


local CC = DF.ClickCast
local L = DF.L
local format = string.format


local DEFAULT_BINDING_SCOPE = CC.DEFAULT_BINDING_SCOPE
local DEFAULT_BINDING_COMBAT = CC.DEFAULT_BINDING_COMBAT
local DEFAULT_TARGET_TYPE = CC.DEFAULT_TARGET_TYPE
local TARGET_INFO = CC.TARGET_INFO


local SCOPE_LABEL = {
    party = L["Party"], raid = L["Raid"],
    player = L["Player"], target = L["Target"], targettarget = L["Target of Target"],
    focus = L["Focus"], focustarget = L["Focus Target"], pet = L["Pet"], boss = L["Boss"],
}
local FAMILY_INFO = {
    group = { name = L["Group Frames"], desc = L["Your party and raid frames, including pinned, arena and group pet frames."] },
    unit  = { name = L["Unit Frames"],  desc = L["The DandersFrames unit frames: player, target, focus, pet, boss and the rest."] },
}



local function FramesSummary(binding)
    local parts = {}
    for _, fam in ipairs(CC.FRAME_SCOPE_FAMILIES) do
        local on = {}
        for _, scope in ipairs(fam.members) do
            if CC:BindingScopeOn(binding, scope) then on[#on + 1] = SCOPE_LABEL[scope] or scope end
        end
        if #on == #fam.members then
            parts[#parts + 1] = FAMILY_INFO[fam.key].name
        else
            for _, label in ipairs(on) do parts[#parts + 1] = label end
        end
    end
    if CC:BindingScopeOn(binding, "other") then parts[#parts + 1] = L["Other Frames"] end
    return #parts > 0 and table.concat(parts, ", ") or L["None"]
end
CC.FramesSummary = FramesSummary
local FALLBACK_INFO = CC.FALLBACK_INFO
local COMBAT_INFO = CC.COMBAT_INFO

local DEFAULT_PRIORITY = 5





local BINDING_ROW_HEIGHT = CC.BINDING_ROW_HEIGHT or 48


local function GetSpellDisplayInfo(a, b) 
    if CC.GetSpellDisplayInfo then 
        return CC.GetSpellDisplayInfo(a, b) 
    else

        local name = b or (a and C_Spell.GetSpellName and C_Spell.GetSpellName(a)) or "Unknown"
        local icon = a and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(a) or 134400
        return name, icon, a
    end
end


local function GetFallbackDisplayText(f) return CC.GetFallbackDisplayText and CC.GetFallbackDisplayText(f) or nil end








local function BindingTooltipLines(bindings, color, hint)
    local lines = {}
    if bindings and #bindings > 0 then
        local keys = {}
        for _, b in ipairs(bindings) do
            keys[#keys + 1] = CC:GetBindingKeyText(b, true)
        end
        lines[#lines + 1] = " "
        lines[#lines + 1] = { text = format(L["Bound: %s"], table.concat(keys, ", ")), color = color }
    end
    if hint then
        lines[#lines + 1] = " "


        lines[#lines + 1] = { text = hint, hint = true }
    end
    return lines
end




local function MacroTooltipLines(macroData, bindings, color)
    local lines = {}
    if macroData.source == "global_import" then
        lines[1] = { text = L["General Import"], color = { 0.6, 0.8, 1 } }
    elseif macroData.source == "char_import" then
        lines[1] = { text = L["Character Import"], color = { 0.8, 0.6, 1 } }
    else
        lines[1] = { text = L["Custom Macro"], color = { 0.6, 1, 0.6 } }
    end
    for _, line in ipairs(BindingTooltipLines(bindings, color)) do
        lines[#lines + 1] = line
    end
    local body = macroData.body or ""
    if #body > 100 then body = body:sub(1, 100) .. "..." end
    lines[#lines + 1] = " "
    lines[#lines + 1] = body
    lines[#lines + 1] = " "
    lines[#lines + 1] = { text = L["Left-click: Bind"], hint = true }
    lines[#lines + 1] = { text = L["Right-click: Edit/View"], hint = true }
    return lines
end









function CC:CreateBindingRow(parent, binding, index)
    local C = self.UI_COLORS
    local themeColor = C.theme
    
    local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
    row:SetHeight(BINDING_ROW_HEIGHT - 2)
    DF.GUI:CreateElementBackdrop(row, {
        bgColor     = { C.element.r, C.element.g, C.element.b, 0.8 },
        borderColor = { C.border.r, C.border.g, C.border.b, 0.5 },
    })
    

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(32, 32)
    icon:SetPoint("LEFT", 4, 0)
    

    icon:SetTexture(CC:GetBindingDisplayIcon(binding))
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.icon = icon
    

    local deleteBtn = CreateFrame("Button", nil, row)
    deleteBtn:SetSize(20, 20)
    deleteBtn:SetPoint("RIGHT", -4, 0)
    
    local deleteIcon = deleteBtn:CreateTexture(nil, "OVERLAY")
    deleteIcon:SetPoint("CENTER")
    deleteIcon:SetSize(10, 10)
    deleteIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
    deleteIcon:SetVertexColor(C.textDim.r, C.textDim.g, C.textDim.b)
    
    deleteBtn:SetScript("OnEnter", function()
        deleteIcon:SetVertexColor(1, 0.3, 0.3)
    end)
    deleteBtn:SetScript("OnLeave", function()
        deleteIcon:SetVertexColor(C.textDim.r, C.textDim.g, C.textDim.b)
    end)
    deleteBtn:SetScript("OnClick", function()
        for i, b in ipairs(CC.db.bindings) do
            if b == binding then
                table.remove(CC.db.bindings, i)
                break
            end
        end
        CC:ApplyBindings()
        CC:RefreshActiveBindings()
        CC:RefreshSpellGrid(true)
    end)
    row.deleteBtn = deleteBtn
    

    local bindText = ""
    if binding.bindType == "mouse" then
        local modDisplay = ""
        if binding.modifiers and binding.modifiers ~= "" then
            local mods = binding.modifiers:lower()
            if mods:find("shift") then modDisplay = modDisplay .. "Shift+" end
            if mods:find("ctrl") then modDisplay = modDisplay .. "Ctrl+" end
            if mods:find("alt") then modDisplay = modDisplay .. "Alt+" end
            if mods:find("meta") then modDisplay = modDisplay .. "Cmd+" end
        end
        local buttonName = CC.BUTTON_DISPLAY_NAMES[binding.button] or binding.button
        bindText = modDisplay .. buttonName
    elseif binding.bindType == "key" then
        local modDisplay = ""
        if binding.modifiers and binding.modifiers ~= "" then
            local mods = binding.modifiers:lower()
            if mods:find("shift") then modDisplay = modDisplay .. "Shift+" end
            if mods:find("ctrl") then modDisplay = modDisplay .. "Ctrl+" end
            if mods:find("alt") then modDisplay = modDisplay .. "Alt+" end
            if mods:find("meta") then modDisplay = modDisplay .. "Cmd+" end
        end
        local keyName = CC.KEY_DISPLAY_NAMES[binding.key] or binding.key
        bindText = modDisplay .. keyName
    elseif binding.bindType == "scroll" then
        local modDisplay = ""
        if binding.modifiers and binding.modifiers ~= "" then
            local mods = binding.modifiers:lower()
            if mods:find("shift") then modDisplay = modDisplay .. "Shift+" end
            if mods:find("ctrl") then modDisplay = modDisplay .. "Ctrl+" end
            if mods:find("alt") then modDisplay = modDisplay .. "Alt+" end
            if mods:find("meta") then modDisplay = modDisplay .. "Cmd+" end
        end
        local scrollName = CC.SCROLL_DISPLAY_NAMES[binding.key] or binding.key
        bindText = modDisplay .. scrollName
    end
    

    local keybind = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    keybind:SetPoint("TOPRIGHT", row, "TOPRIGHT", -28, -6)
    keybind:SetJustifyH("RIGHT")
    keybind:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
    keybind:SetText(bindText)
    row.keybind = keybind
    row.keybindText = bindText
    

    local displayName = CC:GetActionDisplayString(binding)
    

    local name = row:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 6, -4)
    name:SetPoint("RIGHT", keybind, "LEFT", -8, 0)
    name:SetJustifyH("LEFT")
    name:SetText(displayName)
    name:SetTextColor(C.text.r, C.text.g, C.text.b)
    name:SetWordWrap(false)
    row.name = name
    


    local actionType = binding.actionType or ""
    local isMacro = (actionType == "macro") or (binding.macroId ~= nil)
    local fallback = binding.fallback or {}


    local fallbackText
    if not isMacro then fallbackText = GetFallbackDisplayText(fallback) end


    local combatSetting = binding.combat
        or (binding.loadCombat == "combat" and "incombat")
        or (binding.loadCombat == "nocombat" and "outofcombat")
        or "always"
    
    local targetingInfo = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    targetingInfo:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
    targetingInfo:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -28, 4)
    targetingInfo:SetJustifyH("LEFT")
    targetingInfo:SetJustifyV("TOP")
    targetingInfo:SetTextColor(C.textDim.r, C.textDim.g, C.textDim.b)
    targetingInfo:SetWordWrap(true)
    

    local targetParts = {}
    if fallbackText then
        table.insert(targetParts, fallbackText)
    end
    

    if combatSetting == "incombat" then
        table.insert(targetParts, L["Combat Only"])
    elseif combatSetting == "outofcombat" then
        table.insert(targetParts, L["Out of combat"])
    end
    
    if #targetParts > 0 then
        targetingInfo:SetText(table.concat(targetParts, " • "))
    else
        targetingInfo:SetText("")
    end
    row.targetingInfo = targetingInfo
    
    row.binding = binding
    row.bindingIndex = index
    

    row:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C.element.r + 0.08, C.element.g + 0.08, C.element.b + 0.08, 1)
        self:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 0.8)
        local lines = { { text = bindText, color = themeColor } }

        if fallbackText and not isMacro then
            lines[#lines + 1] = { text = format(L["Targeting: %s"], fallbackText), color = C.textDim }
        end
        if combatSetting == "incombat" then
            lines[#lines + 1] = { text = L["Combat Only"], color = C.combat }
        elseif combatSetting == "outofcombat" then
            lines[#lines + 1] = { text = L["Out of Combat Only"], color = C.nocombat }
        end

        lines[#lines + 1] = {
            text  = format(L["Frames: %s"], FramesSummary(binding)),
            color = { 0.6, 0.6, 0.6 },
        }
        lines[#lines + 1] = " "
        lines[#lines + 1] = { text = L["Click to edit"], hint = true }

        DF.GUI:ShowTooltip(self, { title = displayName, lines = lines })
    end)
    row:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C.element.r, C.element.g, C.element.b, 0.8)
        self:SetBackdropBorderColor(C.border.r, C.border.g, C.border.b, 0.5)
        DF.GUI:HideTooltip()
    end)
    

    row:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then

            local bindingIcon = nil
            local actionType = binding.actionType or CC.ACTION_TYPES.SPELL
            
            if actionType == "target" then
                bindingIcon = "Interface\\CURSOR\\Crosshairs"
            elseif actionType == "menu" then
                bindingIcon = "Interface\\Buttons\\UI-GuildButton-OfficerNote-Up"
            elseif actionType == "focus" then
                bindingIcon = "Interface\\Icons\\Ability_Hunter_MasterMarksman"
            elseif actionType == "assist" then
                bindingIcon = "Interface\\Icons\\Ability_Hunter_SniperShot"
            elseif binding.spellId or binding.spellName then

                local _, displayIcon = GetSpellDisplayInfo(binding.spellId, binding.spellName)
                bindingIcon = displayIcon
            elseif binding.macroId then
                local macro = CC:GetMacroById(binding.macroId)
                if macro then

                    bindingIcon = CC:GetIconFromMacroBody(macro.body)
                    if not bindingIcon and macro.icon and type(macro.icon) == "number" and macro.icon > 0 then
                        bindingIcon = macro.icon
                    end
                end
            end
            

            local displayName, displayIcon, displaySpellId = GetSpellDisplayInfo(binding.spellId, binding.spellName)
            local spellInfo = {
                name = displayName or binding.spellName or binding.macroName or binding.actionType,
                spellId = binding.spellId,
                spellName = binding.spellName,
                icon = displayIcon or bindingIcon,
                isMacro = actionType == CC.ACTION_TYPES.MACRO,
                macroId = binding.macroId,
                actionType = actionType,
                displaySpellId = displaySpellId,
            }
            

            CC:ShowEditBindingPanel(spellInfo, binding, self.bindingIndex)
        end
    end)
    
    return row
end






function CC:CreateEditBindingPanel()
    if self.editBindingPanel then return end
    
    local themeColor = CC.ACCENT

    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim


    local panel = CreateFrame("Frame", "DFEditBindingPanel", UIParent, "BackdropTemplate")

    if DF.GUI and DF.GUI.RegisterScaledSurface then DF.GUI:RegisterScaledSurface(panel) end
    panel:SetSize(320, 480)
    panel:SetFrameStrata("FULLSCREEN_DIALOG")
    panel:SetFrameLevel(100)
    DF.GUI:CreatePanelBackdrop(panel, {
        bgAlpha = 0.98,
        borderColor = themeColor,
    })
    panel:Hide()
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    

    local titleBar = CreateFrame("Frame", nil, panel)
    titleBar:SetPoint("TOPLEFT", 0, 0)
    titleBar:SetPoint("TOPRIGHT", 0, 0)
    titleBar:SetHeight(28)
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() panel:StartMoving() end)
    titleBar:SetScript("OnDragStop", function() panel:StopMovingOrSizing() end)
    
    local title = titleBar:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
    title:SetPoint("CENTER", titleBar, "CENTER", 0, 0)
    title:SetText(L["Edit Binding"])
    title:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
    panel.title = title
    

    local closeBtn = DF.GUI:CreateCloseButton(titleBar, {
        size = 20,
        onClick = function() CC:HideEditBindingPanel() end,
    })
    closeBtn:SetPoint("RIGHT", -4, 0)


    local iconFrame = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    iconFrame:SetPoint("TOPLEFT", 12, -36)
    iconFrame:SetSize(36, 36)
    DF.GUI:CreateElementBackdrop(iconFrame, {
        bgColor = {0, 0, 0, 1},
        borderColor = {C_BORDER.r, C_BORDER.g, C_BORDER.b, 1},
    })
    
    local icon = iconFrame:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", -2, 2)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    panel.icon = icon
    
    local spellName = panel:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
    spellName:SetPoint("LEFT", iconFrame, "RIGHT", 10, 0)
    spellName:SetPoint("RIGHT", -12, 0)
    spellName:SetJustifyH("LEFT")
    spellName:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    panel.spellName = spellName
    

    local div1 = panel:CreateTexture(nil, "ARTWORK")
    div1:SetPoint("TOPLEFT", 12, -80)
    div1:SetPoint("TOPRIGHT", -12, -80)
    div1:SetHeight(1)
    div1:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
    

    local bindLabel = panel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    bindLabel:SetPoint("TOPLEFT", 12, -90)
    bindLabel:SetText(L["Binding:"])
    bindLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    






    local bindButton = CreateFrame("Button", nil, panel, "BackdropTemplate")
    bindButton:SetPoint("LEFT", bindLabel, "RIGHT", 10, 0)
    DF.GUI:StyleButton(bindButton, {
        width = 150, height = 26,
        accent = CC.ACCENT,
        text = L["Click to bind..."],
        font = "DFFontHighlight",
    })
    local bindText = bindButton.Text
    bindText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    panel.bindText = bindText



    bindButton:HookScript("OnLeave", function(self)
        if panel.isCapturing then
            self:SetBackdropBorderColor(0.2, 0.8, 0.4, 1)
        end
    end)

    bindButton:RegisterForClicks("AnyDown")
    bindButton:SetScript("OnClick", function(self, button)
        if panel.isCapturing then

            CC:CaptureBinding("mouse", button)
        else

            CC:StartBindingCapture()
        end
    end)
    bindButton:EnableMouseWheel(true)
    bindButton:SetScript("OnMouseWheel", function(self, delta)
        if panel.isCapturing then
            local scrollKey = delta > 0 and "SCROLLUP" or "SCROLLDOWN"
            CC:CaptureBinding("scroll", scrollKey)
        end
    end)
    panel.bindButton = bindButton
    

    local clearBindBtn = CreateFrame("Button", nil, panel, "BackdropTemplate")
    clearBindBtn:SetPoint("LEFT", bindButton, "RIGHT", 6, 0)
    clearBindBtn:SetSize(60, 26)
    DF.GUI:StyleButton(clearBindBtn, {
        tone = "danger",
        text = L["Unbind"],
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png", size = 14 },
    })
    clearBindBtn:SetScript("OnClick", function()
        panel.pendingBinding.bindType = nil
        panel.pendingBinding.button = nil
        panel.pendingBinding.key = nil
        panel.pendingBinding.modifiers = ""
        panel.bindText:SetText(L["Click to bind..."])
        panel.bindText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    end)
    

    local macWarning = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    macWarning:SetPoint("TOPLEFT", bindButton, "BOTTOMLEFT", 0, -2)
    macWarning:SetPoint("RIGHT", clearBindBtn, "RIGHT", 0, 0)
    macWarning:SetJustifyH("LEFT")
    macWarning:SetWordWrap(false)
    macWarning:SetText(("|c" .. DF.GUI:ToneHex("caution") .. L["Note"] .. ":|r ") .. L["Cmd + Left Click unavailable on Mac"])
    macWarning:SetTextColor(0.6, 0.6, 0.6)
    if IsMacClient and IsMacClient() then
        macWarning:Show()
    else
        macWarning:Hide()
    end
    panel.macWarning = macWarning
    









    local function CreateRadioButton(parent, text, desc)
        return DF.GUI:CreateCheckRow(parent, {
            label       = text,
            accent      = themeColor,
            nativeCheck = true,
            tooltip     = desc and { title = text, lines = { desc } } or nil,
        })
    end
    

    local framesLabel = panel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    framesLabel:SetPoint("TOPLEFT", 12, -125)
    framesLabel:SetText(L["Apply to Frames:"])
    framesLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    

    local framesSubtitle = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    framesSubtitle:SetPoint("TOPLEFT", framesLabel, "BOTTOMLEFT", 0, -1)
    framesSubtitle:SetWidth(295)
    framesSubtitle:SetJustifyH("LEFT")
    framesSubtitle:SetWordWrap(true)
    framesSubtitle:SetText(L["Works when hovering frames. Action bars work when not hovering."])
    framesSubtitle:SetTextColor(0.5, 0.5, 0.5)
    panel.framesSubtitle = framesSubtitle
    







    local function CreateCheckbox(parent, text, desc)
        return DF.GUI:CreateCheckRow(parent, {
            label   = text,
            accent  = themeColor,
            sound   = true,
            tooltip = { title = text, lines = desc and { desc } or nil },
        })
    end
    









    local SCOPE_ROW_TOP, SCOPE_ROW_STEP = -168, 22

    local SCOPE_BASE_ROWS = 2
    local ICON_CHEVRON = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png"
    local ICON_EXPANDED = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png"



    local lower = CreateFrame("Frame", nil, panel)
    lower:SetSize(1, 1)
    lower:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    panel.lower = lower
    panel.scopeShift = 0
    panel.baseHeight = 502


    function panel:SetBaseHeight(h)
        self.baseHeight = h
        self:SetHeight(h + (self.scopeShift or 0))
    end


    local function PendingFrames()
        local b = panel.pendingBinding
        if type(b.frames) ~= "table" or type(b.frames.scopes) ~= "table" then
            CC:NormalizeBindingScopes(b)
        end
        return b.frames
    end



    local function ScopeBlockedReason(scope)
        local GUI = DF.GUI
        if scope == "party" or scope == "raid" then
            local GF = GUI and GUI.GroupFrames
            local isOn = GF and ((scope == "raid") and GF.RaidOn or GF.PartyOn)
            if isOn and not isOn() then
                return format(L["%s are turned off on the Modules page."],
                    (scope == "raid") and L["Raid Frames"] or L["Party Frames"])
            end
            return nil
        end
        local UFO = GUI and GUI.UnitFrameOptions
        if not UFO then return nil end
        if UFO.SubSwitchesDisabled then
            local off, reason = UFO.SubSwitchesDisabled()
            if off then return reason end
        end
        local source = UFO.GetSource and UFO.GetSource(scope) or "DF"
        if source == "Blizzard" then
            return format(L["%s uses Blizzard's frame, so Other Frames covers it."], SCOPE_LABEL[scope] or scope)
        elseif source == "Hidden" then
            return format(L["%s is hidden by its Frame Source."], SCOPE_LABEL[scope] or scope)
        end
        return nil
    end
    panel.ScopeBlockedReason = ScopeBlockedReason

    panel.scopeFamilies = {}
    panel.scopeMemberCBs = {}
    panel.scopeExpanded = {}

    local RefreshScopeRows, LayoutScopeRows

    for _, fam in ipairs(CC.FRAME_SCOPE_FAMILIES) do
        local info = FAMILY_INFO[fam.key]
        local famCB = CreateCheckbox(panel, info.name, info.desc)
        famCB.familyKey = fam.key
        famCB.onClick = function(val)
            local frames = PendingFrames()
            for _, scope in ipairs(fam.members) do
                if not ScopeBlockedReason(scope) then frames.scopes[scope] = val end
            end
            RefreshScopeRows()
        end


        local chevron = CreateFrame("Button", nil, panel, "BackdropTemplate")
        DF.GUI:StyleButton(chevron, {
            width = 18, height = 18,
            accent = CC.ACCENT,
            icon = { texture = ICON_CHEVRON, size = 12, color = C_TEXT_DIM },
        })
        chevron:SetPoint("LEFT", famCB.label, "RIGHT", 4, 0)
        chevron:SetScript("OnClick", function()
            panel.scopeExpanded[fam.key] = not panel.scopeExpanded[fam.key]
            LayoutScopeRows()
        end)
        famCB.chevron = chevron

        local members = {}
        for _, scope in ipairs(fam.members) do
            local key = scope
            local cb = CreateCheckbox(panel, SCOPE_LABEL[key] or key, nil)
            cb.scopeKey = key
            cb.onClick = function(val)
                PendingFrames().scopes[key] = val
                RefreshScopeRows()
            end
            members[#members + 1] = cb
            panel.scopeMemberCBs[key] = cb
        end
        famCB.members = members
        panel.scopeFamilies[#panel.scopeFamilies + 1] = famCB
    end


    local otherFramesCB = CreateCheckbox(panel, L["Other Frames"],
        L["Blizzard's frames (player, target, focus, pet, boss, arena), other addons' unit frames, and nameplates."])
    otherFramesCB.onClick = function(val)
        PendingFrames().otherFrames = val
    end
    panel.otherFramesCB = otherFramesCB


    RefreshScopeRows = function()
        if not panel.pendingBinding then return end
        local frames = PendingFrames()
        for _, famCB in ipairs(panel.scopeFamilies) do
            local on, total, blocked = 0, 0, 0
            for _, cb in ipairs(famCB.members) do
                local v = frames.scopes[cb.scopeKey] == true
                cb:SetChecked(v)
                local reason = ScopeBlockedReason(cb.scopeKey)
                cb:SetBlocked(reason)
                total = total + 1
                if v then on = on + 1 end
                if reason then blocked = blocked + 1 end
            end
            famCB:SetChecked(on == total)
            if on > 0 and on < total then famCB:SetMixed(true) end
            famCB:SetBlocked((blocked == total) and ScopeBlockedReason(famCB.members[1].scopeKey) or nil)
        end
        otherFramesCB:SetChecked(frames.otherFrames == true)
    end
    panel.RefreshScopeRows = RefreshScopeRows


    LayoutScopeRows = function()
        local y = SCOPE_ROW_TOP
        local rows = 0
        local function place(cb, x)
            cb:ClearAllPoints()
            cb:SetPoint("TOPLEFT", panel, "TOPLEFT", x, y)
            cb:Show()
            y = y - SCOPE_ROW_STEP
            rows = rows + 1
        end
        for _, famCB in ipairs(panel.scopeFamilies) do
            place(famCB, 30)
            local open = panel.scopeExpanded[famCB.familyKey] and true or false
            famCB.chevron.Icon:SetTexture(open and ICON_EXPANDED or ICON_CHEVRON)
            for _, cb in ipairs(famCB.members) do
                if open then place(cb, 48) else cb:Hide() end
            end
        end
        place(otherFramesCB, 30)
        panel.scopeShift = (rows - SCOPE_BASE_ROWS) * SCOPE_ROW_STEP
        lower:ClearAllPoints()
        lower:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -panel.scopeShift)
        panel:SetBaseHeight(panel.baseHeight)
    end
    panel.LayoutScopeRows = LayoutScopeRows
    LayoutScopeRows()
    

    local targetLabel = panel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    targetLabel:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -218)
    targetLabel:SetText(L["Target Type:"])
    targetLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    panel.targetLabel = targetLabel
    
    local targetRadios = {}
    local targetOptions = {
        {key = "all", text = L["Any Target"], desc = TARGET_INFO.all.desc},
        {key = "friendly", text = L["Friendly Only"], desc = TARGET_INFO.friendly.desc},
        {key = "hostile", text = L["Hostile Only"], desc = TARGET_INFO.hostile.desc},
    }
    
    for i, opt in ipairs(targetOptions) do
        local radio = CreateRadioButton(panel, opt.text, opt.desc)
        radio:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 30, -236 - ((i-1) * 20))
        radio.key = opt.key
        
        radio:SetScript("OnClick", function(self)
            for _, r in ipairs(targetRadios) do
                r:SetChecked(r == self)
            end
            panel.pendingBinding.targetType = self.key
        end)
        
        table.insert(targetRadios, radio)
    end
    panel.targetRadios = targetRadios
    

    local combatLabel = panel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    combatLabel:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -302)
    combatLabel:SetText(L["Active:"])
    combatLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    panel.combatLabel = combatLabel
    
    local combatRadios = {}
    local combatOptions = {
        {key = "always", text = L["Always"], desc = COMBAT_INFO.always.desc},
        {key = "incombat", text = L["In Combat Only"], desc = COMBAT_INFO.incombat.desc},
        {key = "outofcombat", text = L["Out of Combat Only"], desc = COMBAT_INFO.outofcombat.desc},
    }
    
    for i, opt in ipairs(combatOptions) do
        local radio = CreateRadioButton(panel, opt.text, opt.desc)
        radio:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 30, -320 - ((i-1) * 20))
        radio.key = opt.key
        
        radio:SetScript("OnClick", function(self)
            for _, r in ipairs(combatRadios) do
                r:SetChecked(r == self)
            end
            panel.pendingBinding.combat = self.key
        end)
        
        table.insert(combatRadios, radio)
    end
    panel.combatRadios = combatRadios
    



    
    local COLLAPSED_HEIGHT = 502
    local EXPANDED_HEIGHT = 707
    

    local advancedToggle = CreateFrame("Button", nil, panel, "BackdropTemplate")
    advancedToggle:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -385)




    DF.GUI:StyleButton(advancedToggle, {
        width = 296, height = 22,
        accent = CC.ACCENT,
        align = "left", leftPad = 6,
        text = L["Advanced"],
        font = "DFFontNormal",
        icon = {
            texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png",
            size = 12,
            color = C_TEXT_DIM,
        },
    })


    local advancedArrow = advancedToggle.Icon
    advancedToggle.Text:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)

    panel.advancedToggle = advancedToggle
    panel.advancedArrow = advancedArrow
    panel.advancedExpanded = false
    

    local advancedContent = CreateFrame("Frame", nil, panel)
    advancedContent:SetPoint("TOPLEFT", advancedToggle, "BOTTOMLEFT", 0, -8)
    advancedContent:SetSize(296, 162)
    advancedContent:Hide()
    panel.advancedContent = advancedContent
    

    local fallbackLabel = advancedContent:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    fallbackLabel:SetPoint("TOPLEFT", 0, 0)
    fallbackLabel:SetText(L["Targeting Fallback:"])
    fallbackLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    panel.fallbackLabel = fallbackLabel
    

    local fallbackSubtitle = advancedContent:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    fallbackSubtitle:SetPoint("TOPLEFT", fallbackLabel, "BOTTOMLEFT", 0, -1)
    fallbackSubtitle:SetWidth(280)
    fallbackSubtitle:SetJustifyH("LEFT")
    fallbackSubtitle:SetWordWrap(true)
    fallbackSubtitle:SetText(format(L["For nameplates & world units. %sDoes not work with action bar binds.%s"], "|c" .. DF.GUI:ToneHex("caution"), "|r"))
    fallbackSubtitle:SetTextColor(0.5, 0.5, 0.5)
    panel.fallbackSubtitle = fallbackSubtitle
    








    local function ConfirmGlobalKeyCapture(cb, flagKey)
        if not cb:GetChecked() then return end
        local b = panel.pendingBinding
        if not b or (b.bindType ~= "key" and b.bindType ~= "scroll") then return end
        local keyString = CC:GetBindingKeyString(b)
        if not keyString or keyString == "" then return end
        local action = GetBindingAction and GetBindingAction(keyString)
        if not action or action == "" then return end
        local actionName = (GetBindingText and GetBindingText(action)) or action
        DF:ShowPopupAlert({
            title = L["Key Used Elsewhere"],
            message = format(L["This will capture %s everywhere — even away from the frames — and replace its current action:"], keyString)
                .. "\n\n|cffffcc00" .. actionName .. "|r",
            buttons = {
                { label = L["Enable Anyway"], onClick = nil },
                { label = L["Cancel"], onClick = function()
                    cb:SetChecked(false)
                    if panel.pendingBinding and panel.pendingBinding.fallback then
                        panel.pendingBinding.fallback[flagKey] = false
                    end
                end },
            },
        })
    end


    local mouseoverCB = CreateCheckbox(advancedContent, FALLBACK_INFO.mouseover.name, FALLBACK_INFO.mouseover.desc)
    mouseoverCB:SetPoint("TOPLEFT", 18, -38)
    mouseoverCB.onClick = function(val)
        panel.pendingBinding.fallback = panel.pendingBinding.fallback or {}
        panel.pendingBinding.fallback.mouseover = val
        ConfirmGlobalKeyCapture(mouseoverCB, "mouseover")
    end
    panel.mouseoverCB = mouseoverCB
    

    local targetFallbackCB = CreateCheckbox(advancedContent, FALLBACK_INFO.target.name, FALLBACK_INFO.target.desc)
    targetFallbackCB:SetPoint("TOPLEFT", 18, -60)
    targetFallbackCB.onClick = function(val)
        panel.pendingBinding.fallback = panel.pendingBinding.fallback or {}
        panel.pendingBinding.fallback.target = val
        ConfirmGlobalKeyCapture(targetFallbackCB, "target")
    end
    panel.targetFallbackCB = targetFallbackCB
    

    local selfCB = CreateCheckbox(advancedContent, FALLBACK_INFO.selfCast.name, FALLBACK_INFO.selfCast.desc)
    selfCB:SetPoint("TOPLEFT", 18, -82)
    selfCB.onClick = function(val)
        panel.pendingBinding.fallback = panel.pendingBinding.fallback or {}
        panel.pendingBinding.fallback.selfCast = val
        ConfirmGlobalKeyCapture(selfCB, "selfCast")
    end
    panel.selfCB = selfCB


    local alwaysCastCB = CreateCheckbox(advancedContent, FALLBACK_INFO.alwaysCast.name, FALLBACK_INFO.alwaysCast.desc)
    alwaysCastCB:SetPoint("TOPLEFT", 18, -104)
    alwaysCastCB.onClick = function(val)
        panel.pendingBinding.fallback = panel.pendingBinding.fallback or {}
        panel.pendingBinding.fallback.alwaysCast = val
        ConfirmGlobalKeyCapture(alwaysCastCB, "alwaysCast")
    end
    panel.alwaysCastCB = alwaysCastCB


    local macroOptionsLabel = advancedContent:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    macroOptionsLabel:SetPoint("TOPLEFT", 0, -130)
    macroOptionsLabel:SetText(L["Macro Options:"])
    macroOptionsLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    panel.macroOptionsLabel = macroOptionsLabel


    local stopSpellTargetCB = CreateCheckbox(advancedContent, FALLBACK_INFO.stopSpellTarget.name, FALLBACK_INFO.stopSpellTarget.desc)
    stopSpellTargetCB:SetPoint("TOPLEFT", 18, -150)
    stopSpellTargetCB.onClick = function(val)
        panel.pendingBinding.fallback = panel.pendingBinding.fallback or {}
        panel.pendingBinding.fallback.stopSpellTarget = val
    end
    panel.stopSpellTargetCB = stopSpellTargetCB


    local targetOnCastCB = CreateCheckbox(advancedContent, L["Target on cast"], L["Also make this unit your target when you click-cast on it. Overrides the global 'Target unit when click-casting' setting."])
    targetOnCastCB:SetPoint("TOPLEFT", 18, -172)
    targetOnCastCB.onClick = function(val)
        panel.pendingBinding.targetOnCast = val
    end
    panel.targetOnCastCB = targetOnCastCB


    local priorityLabel = advancedContent:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    priorityLabel:SetPoint("TOPLEFT", 0, -180)
    priorityLabel:SetText(L["Priority:"])
    priorityLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    panel.priorityLabel = priorityLabel








    local prioritySlider = DF.GUI:CreateSlider(
        advancedContent,
        "",
        1,
        10,
        1,
        nil,
        nil,
        nil,
        false,
        false,
        function()


            return (panel.pendingBinding and panel.pendingBinding.priority) or DEFAULT_PRIORITY
        end,
        function(v)
            if panel.pendingBinding then panel.pendingBinding.priority = v end
        end,
        CC.ACCENT
    )
    prioritySlider:SetPoint("TOPLEFT", 68, -177)







    local priNote = DF.GUI:CreateLabel(advancedContent, L["Higher priority wins"], 248)
    priNote:SetPoint("TOPLEFT", prioritySlider, "TOPLEFT", -68, -28)

    panel.prioritySlider = prioritySlider
    



    

    local globalBindLabel = panel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    globalBindLabel:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -302)
    globalBindLabel:SetText(L["Global Keybind:"])
    globalBindLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    globalBindLabel:Hide()
    panel.globalBindLabel = globalBindLabel
    

    local globalBindDesc = panel:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    globalBindDesc:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -318)
    globalBindDesc:SetWidth(280)
    globalBindDesc:SetJustifyH("LEFT")
    globalBindDesc:SetWordWrap(true)
    globalBindDesc:SetText(L["For items/macros that need @cursor, @mouseover, etc. Consumes the keybind and prevents action bar use."])
    globalBindDesc:SetTextColor(0.5, 0.5, 0.5)
    globalBindDesc:Hide()
    panel.globalBindDesc = globalBindDesc
    

    local globalBindCB = CreateCheckbox(panel, L["Enable"], L["Makes this binding work everywhere, consuming the keybind."])
    globalBindCB:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 30, -350)
    globalBindCB.onClick = function(val)
        panel.pendingBinding.useGlobalBind = val
    end
    globalBindCB:Hide()
    panel.globalBindCB = globalBindCB
    

    local function ToggleAdvanced()
        panel.advancedExpanded = not panel.advancedExpanded
        


        local isMacroOnly = panel.pendingBinding and
            (panel.pendingBinding.actionType == CC.ACTION_TYPES.MACRO or
             panel.pendingBinding.macroId)

        local collapsedHeight = isMacroOnly and 475 or COLLAPSED_HEIGHT
        local expandedHeight = isMacroOnly and 540 or EXPANDED_HEIGHT
        
        if panel.advancedExpanded then
            advancedArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
            advancedContent:Show()
            panel:SetBaseHeight(expandedHeight)
        else
            advancedArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
            advancedContent:Hide()
            panel:SetBaseHeight(collapsedHeight)
        end
    end
    
    advancedToggle:SetScript("OnClick", ToggleAdvanced)
    panel.ToggleAdvanced = ToggleAdvanced
    

    panel:SetBaseHeight(COLLAPSED_HEIGHT)
    

    local saveBtn = CreateFrame("Button", nil, panel, "BackdropTemplate")
    saveBtn:SetPoint("BOTTOMRIGHT", -12, 12)
    DF.GUI:StyleButton(saveBtn, {
        width = 90, height = 28, tone = "success", accent = CC.ACCENT,
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\save.png", size = 18 },
        text = L["Save"],
    })
    saveBtn:SetScript("OnClick", function()
        CC:SaveEditBindingPanel()
    end)

    local cancelBtn = CreateFrame("Button", nil, panel, "BackdropTemplate")
    cancelBtn:SetPoint("RIGHT", saveBtn, "LEFT", -8, 0)
    DF.GUI:StyleButton(cancelBtn, { width = 90, height = 28, text = L["Cancel"], accent = CC.ACCENT })
    cancelBtn:SetScript("OnClick", function()
        CC:HideEditBindingPanel()
    end)


    local deleteBtn = CreateFrame("Button", nil, panel, "BackdropTemplate")
    deleteBtn:SetPoint("BOTTOMLEFT", 12, 12)
    DF.GUI:StyleButton(deleteBtn, {
        width = 80, height = 28,
        tone = "danger",
        text = L["Delete"],
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\delete.png", size = 18 },
    })
    deleteBtn:SetScript("OnClick", function()
        CC:DeleteFromEditBindingPanel()
    end)
    panel.deleteBtn = deleteBtn
    

    panel:SetScript("OnKeyDown", function(self, key)
        if not self.isCapturing then return end
        
        if key == "ESCAPE" then
            CC:StopBindingCapture()
            return
        end
        

        if key == "LSHIFT" or key == "RSHIFT" or key == "LCTRL" or key == "RCTRL" or key == "LALT" or key == "RALT" or key == "LMETA" or key == "RMETA" then
            return
        end
        


        if key and key ~= "" then
            CC:CaptureBinding("key", key)
        end
    end)
    
    panel:SetScript("OnMouseDown", function(self, button)
        if not self.isCapturing then return end
        
        if button == "LeftButton" or button == "RightButton" or button == "MiddleButton" or button:match("^Button%d+$") then
            CC:CaptureBinding("mouse", button)
        end
    end)
    
    panel:SetScript("OnMouseWheel", function(self, delta)
        if not self.isCapturing then return end
        
        local scrollKey = delta > 0 and "SCROLLUP" or "SCROLLDOWN"
        CC:CaptureBinding("scroll", scrollKey)
    end)
    
    self.editBindingPanel = panel
end

function CC:StartBindingCapture()
    local panel = self.editBindingPanel
    if not panel then return end
    
    panel.isCapturing = true
    panel:EnableKeyboard(true)
    panel:EnableMouseWheel(true)
    panel.bindButton:SetBackdropBorderColor(0.2, 0.8, 0.4, 1)
    panel.bindText:SetText(L["Press key/click/scroll..."])
    panel.bindText:SetTextColor(0.2, 0.8, 0.4)
    

    panel.captureUpdateTimer = C_Timer.NewTicker(0.05, function()
        if not panel.isCapturing then return end
        local mods = ""
        if IsShiftKeyDown() then mods = mods .. "Shift + " end
        if IsControlKeyDown() then mods = mods .. "Ctrl + " end
        if IsAltKeyDown() then mods = mods .. "Alt + " end
        if IsMetaKeyDown() then mods = mods .. "Cmd + " end
        if mods ~= "" then
            panel.bindText:SetText(mods .. "...")
        else
            panel.bindText:SetText(L["Press key/click/scroll..."])
        end
    end)
end

function CC:StopBindingCapture()
    local panel = self.editBindingPanel
    if not panel then return end
    
    panel.isCapturing = false
    panel:EnableKeyboard(false)
    panel.bindButton:SetBackdropBorderColor(0.25, 0.25, 0.25, 1)
    
    if panel.captureUpdateTimer then
        panel.captureUpdateTimer:Cancel()
        panel.captureUpdateTimer = nil
    end
    

    CC:UpdateBindingButtonText()
end

function CC:CaptureBinding(bindType, key)
    local panel = self.editBindingPanel
    if not panel then return end
    

    local mods = ""
    if IsShiftKeyDown() then mods = mods .. "shift-" end
    if IsControlKeyDown() then mods = mods .. "ctrl-" end
    if IsAltKeyDown() then mods = mods .. "alt-" end
    if IsMetaKeyDown() then mods = mods .. "meta-" end
    
    panel.pendingBinding.bindType = bindType
    panel.pendingBinding.modifiers = mods
    
    if bindType == "mouse" then
        panel.pendingBinding.button = key
        panel.pendingBinding.key = nil
        

        if mods:find("meta") and key == "LeftButton" then
            CC:ShowMacMetaClickWarning()
        end
    else
        panel.pendingBinding.key = key
        panel.pendingBinding.button = nil
    end
    
    CC:StopBindingCapture()
end


function CC:ShowMacMetaClickWarning()


    DF:ShowPopupAlert({
        title   = L["Mac Limitation"],
        tone    = "caution",
        message = L["Command + Left Click bindings do not work on macOS. "] ..
                  L["This is a World of Warcraft client limitation, not an addon bug."] .. "\n\n" ..
                  L["The binding will be saved, but it will not trigger in-game."] .. "\n\n" ..
                  "|c" .. DF.GUI:ToneHex("success") .. L["Recommendation:"] .. "|r " .. L["Use "] .. "|cffffffff" .. L["Option (Alt)"] .. "|r " .. L["or "] .. "|cffffffff" .. L["Control"] .. "|r " .. L["instead of Command for left click modifiers."],
        buttons = { { label = L["OK"] } },
    })
end

function CC:UpdateBindingButtonText()
    local panel = self.editBindingPanel
    if not panel then return end
    
    local binding = panel.pendingBinding
    if binding.bindType and (binding.button or binding.key) then
        local text = CC:GetBindingKeyText(binding)
        panel.bindText:SetText(text)
        panel.bindText:SetTextColor(0.9, 0.9, 0.9)
    else
        panel.bindText:SetText(L["Click to bind..."])
        panel.bindText:SetTextColor(0.5, 0.5, 0.5)
    end
end

function CC:ShowEditBindingPanel(spellData, existingBinding, existingIndex)
    if not self.editBindingPanel then
        self:CreateEditBindingPanel()
    end
    
    local panel = self.editBindingPanel
    

    panel.spellData = spellData
    panel.existingIndex = existingIndex
    panel.isEditing = existingIndex ~= nil
    

    if existingBinding then
        panel.pendingBinding = CopyTable(existingBinding)



        CC:NormalizeBindingScopes(panel.pendingBinding)
        panel.pendingBinding.fallback = panel.pendingBinding.fallback or { mouseover = false, target = false, selfCast = false }
    else
        panel.pendingBinding = {
            enabled = true,
            bindType = nil,
            button = nil,
            key = nil,
            modifiers = "",
            frames = nil,
            fallback = { mouseover = false, target = false, selfCast = false },
            combat = DEFAULT_BINDING_COMBAT,
            actionType = spellData.actionType or self.ACTION_TYPES.SPELL,
            spellId = spellData.spellId,
            spellName = spellData.spellName or spellData.name,
            priority = DEFAULT_PRIORITY,
        }
        self:ApplySpellRank(panel.pendingBinding, spellData)
        self:NormalizeBindingScopes(panel.pendingBinding)
        
        if spellData.isMacro then
            panel.pendingBinding.actionType = self.ACTION_TYPES.MACRO
            panel.pendingBinding.macroId = spellData.macroId
            panel.pendingBinding.macroName = spellData.name
        elseif spellData.isItem then
            panel.pendingBinding.actionType = self.ACTION_TYPES.ITEM
            panel.pendingBinding.itemType = spellData.itemType
            if spellData.itemType == "slot" then
                panel.pendingBinding.itemSlot = spellData.itemSlot
                panel.pendingBinding.itemName = spellData.slotName or spellData.name
            else
                panel.pendingBinding.itemId = spellData.itemId
                panel.pendingBinding.itemName = spellData.name
            end
        end
    end
    

    if panel.isEditing then
        panel.title:SetText(L["Edit Binding"])
    else
        panel.title:SetText(L["New Binding"])
    end
    

    local iconTexture = spellData.icon
    if not iconTexture and existingBinding then
        local actionType = existingBinding.actionType
        if actionType == "target" then
            iconTexture = "Interface\\CURSOR\\Crosshairs"
        elseif actionType == "menu" then
            iconTexture = "Interface\\Buttons\\UI-GuildButton-OfficerNote-Up"
        elseif actionType == "focus" then
            iconTexture = "Interface\\Icons\\Ability_Hunter_MasterMarksman"
        elseif actionType == "assist" then
            iconTexture = "Interface\\Icons\\Ability_Hunter_SniperShot"
        elseif actionType == CC.ACTION_TYPES.ITEM then

            if existingBinding.itemType == "slot" and existingBinding.itemSlot then
                local itemInfo = CC:GetSlotItemInfo(existingBinding.itemSlot)
                if itemInfo and itemInfo.icon then
                    iconTexture = itemInfo.icon
                end
            elseif existingBinding.itemId then
                local itemInfo = CC:GetItemInfoById(existingBinding.itemId)
                if itemInfo and itemInfo.icon then
                    iconTexture = itemInfo.icon
                end
            end
        elseif existingBinding.spellId then
            iconTexture = C_Spell.GetSpellTexture(existingBinding.spellId)
        elseif existingBinding.macroId then

            local macro = CC:GetMacroById(existingBinding.macroId)
            if macro then
                iconTexture = CC:GetIconFromMacroBody(macro.body)
                if not iconTexture and macro.icon and type(macro.icon) == "number" and macro.icon > 0 then
                    iconTexture = macro.icon
                end
            end
        end
    end
    if not iconTexture then
        iconTexture = "Interface\\Icons\\INV_Misc_QuestionMark"
    end
    panel.icon:SetTexture(iconTexture)
    

    local displayName = spellData.name or spellData.spellName
    if spellData.spellId and not spellData.isMacro and not spellData.isItem then
        displayName = GetSpellDisplayInfo(spellData.spellId, displayName) or displayName
    elseif existingBinding and existingBinding.spellId then
        displayName = GetSpellDisplayInfo(existingBinding.spellId, existingBinding.spellName) or displayName
    end
    local rank = spellData.rank or (existingBinding and existingBinding.lowRank and existingBinding.spellRank)
    panel.spellName:SetText(CC:FormatSpellRankLabel(displayName, rank) or L["Unknown"])
    

    CC:UpdateBindingButtonText()
    

    local actionType = panel.pendingBinding.actionType
    local isMacro = (actionType == CC.ACTION_TYPES.MACRO)
    local isItem = (actionType == CC.ACTION_TYPES.ITEM)


    local hideTargeting = isMacro



    local isMenuOrTarget = (actionType == CC.ACTION_TYPES.TARGET or actionType == CC.ACTION_TYPES.MENU)
    


    panel.scopeExpanded = {}
    for _, fam in ipairs(CC.FRAME_SCOPE_FAMILIES) do
        local on, total = 0, #fam.members
        for _, scope in ipairs(fam.members) do
            if CC:BindingScopeOn(panel.pendingBinding, scope) then on = on + 1 end
        end
        if on > 0 and on < total then panel.scopeExpanded[fam.key] = true end
    end
    panel.RefreshScopeRows()
    panel.LayoutScopeRows()
    

    local fallback = panel.pendingBinding.fallback or { mouseover = false, target = false, selfCast = false }
    local hasAdvancedOptions = fallback.mouseover or fallback.target or fallback.selfCast or fallback.stopSpellTarget
        or fallback.alwaysCast or panel.pendingBinding.targetOnCast ~= nil
    local currentPriority = panel.pendingBinding.priority or DEFAULT_PRIORITY
    if currentPriority ~= DEFAULT_PRIORITY then
        hasAdvancedOptions = true
    end
    



    if hideTargeting then

        if panel.advancedToggle then
            panel.advancedToggle:Show()
        end
        

        if panel.fallbackLabel then panel.fallbackLabel:Hide() end
        if panel.fallbackSubtitle then panel.fallbackSubtitle:Hide() end
        if panel.mouseoverCB then panel.mouseoverCB:Hide() end
        if panel.targetFallbackCB then panel.targetFallbackCB:Hide() end
        if panel.selfCB then panel.selfCB:Hide() end
        if panel.alwaysCastCB then panel.alwaysCastCB:Hide() end
        if panel.macroOptionsLabel then panel.macroOptionsLabel:Hide() end
        if panel.stopSpellTargetCB then panel.stopSpellTargetCB:Hide() end
        if panel.targetOnCastCB then panel.targetOnCastCB:Hide() end
        


        if panel.globalBindLabel then
            panel.globalBindLabel:Show()
            panel.globalBindLabel:ClearAllPoints()
            panel.globalBindLabel:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -218)
        end
        if panel.globalBindDesc then
            panel.globalBindDesc:Show()
            panel.globalBindDesc:ClearAllPoints()
            panel.globalBindDesc:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -234)
        end
        if panel.globalBindCB then
            panel.globalBindCB:Show()
            panel.globalBindCB:SetChecked(panel.pendingBinding.useGlobalBind == true)
            panel.globalBindCB:ClearAllPoints()
            panel.globalBindCB:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 30, -270)
        end
        

        if panel.priorityLabel then
            panel.priorityLabel:ClearAllPoints()
            panel.priorityLabel:SetPoint("TOPLEFT", panel.advancedContent, "TOPLEFT", 0, -4)
        end
        if panel.prioritySlider then
            panel.prioritySlider:ClearAllPoints()
            panel.prioritySlider:SetPoint("TOPLEFT", panel.advancedContent, "TOPLEFT", 68, -1)
        end
        

        local currentPriority = panel.pendingBinding.priority or DEFAULT_PRIORITY
        if currentPriority ~= DEFAULT_PRIORITY and not panel.advancedExpanded then
            panel.advancedExpanded = true
            if panel.advancedArrow then
                panel.advancedArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
            end
            if panel.advancedContent then
                panel.advancedContent:Show()
            end
        end
    else

        if panel.advancedToggle then
            panel.advancedToggle:Show()
        end
        

        if panel.fallbackLabel then panel.fallbackLabel:Show() end
        if panel.fallbackSubtitle then panel.fallbackSubtitle:Show() end
        if panel.mouseoverCB then panel.mouseoverCB:Show() end
        if panel.targetFallbackCB then panel.targetFallbackCB:Show() end
        if panel.selfCB then panel.selfCB:Show() end
        if panel.alwaysCastCB then panel.alwaysCastCB:Show() end
        if panel.macroOptionsLabel then panel.macroOptionsLabel:Show() end
        if panel.stopSpellTargetCB then panel.stopSpellTargetCB:Show() end
        if panel.targetOnCastCB then panel.targetOnCastCB:Show() end
        

        if panel.globalBindLabel then
            panel.globalBindLabel:Hide()
        end
        if panel.globalBindCB then
            panel.globalBindCB:Hide()
        end
        if panel.globalBindDesc then
            panel.globalBindDesc:Hide()
        end
        


        if panel.priorityLabel then
            panel.priorityLabel:ClearAllPoints()
            panel.priorityLabel:SetPoint("TOPLEFT", panel.advancedContent, "TOPLEFT", 0, -204)
        end
        if panel.prioritySlider then
            panel.prioritySlider:ClearAllPoints()
            panel.prioritySlider:SetPoint("TOPLEFT", panel.advancedContent, "TOPLEFT", 68, -201)
        end
        

        if hasAdvancedOptions and not panel.advancedExpanded then
            panel.advancedExpanded = true
            if panel.advancedArrow then
                panel.advancedArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\expand_more.png")
            end
            if panel.advancedContent then
                panel.advancedContent:Show()
            end
        elseif not hasAdvancedOptions and panel.advancedExpanded then

            panel.advancedExpanded = false
            if panel.advancedArrow then
                panel.advancedArrow:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\chevron_right.png")
            end
            if panel.advancedContent then
                panel.advancedContent:Hide()
            end
        end
    end
    

    panel.targetLabel:SetShown(not hideTargeting)
    for _, radio in ipairs(panel.targetRadios) do
        radio:SetShown(not hideTargeting)
        if radio.label then
            radio.label:SetShown(not hideTargeting)
        end
    end
    


    if hideTargeting then


        

        panel.combatLabel:ClearAllPoints()
        panel.combatLabel:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -295)
        

        for i, radio in ipairs(panel.combatRadios) do
            radio:ClearAllPoints()
            radio:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 30, -313 - ((i-1) * 20))
        end
        

        panel.advancedToggle:ClearAllPoints()
        panel.advancedToggle:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -380)
    else

        panel.combatLabel:ClearAllPoints()
        panel.combatLabel:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -302)
        
        for i, radio in ipairs(panel.combatRadios) do
            radio:ClearAllPoints()
            radio:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 30, -320 - ((i-1) * 20))
        end
        
        panel.advancedToggle:ClearAllPoints()
        panel.advancedToggle:SetPoint("TOPLEFT", panel.lower, "TOPLEFT", 12, -385)
    end





    if isMenuOrTarget then
        panel.advancedExpanded = false
        if panel.advancedToggle then panel.advancedToggle:Hide() end
        if panel.advancedContent then panel.advancedContent:Hide() end
    end


    local SPELL_COLLAPSED_HEIGHT = 502
    local SPELL_EXPANDED_HEIGHT = 707
    local MACRO_COLLAPSED_HEIGHT = 475
    local MACRO_EXPANDED_HEIGHT = 540
    local SPECIAL_COLLAPSED_HEIGHT = 450

    if hideTargeting then

        if panel.advancedExpanded then
            panel:SetBaseHeight(MACRO_EXPANDED_HEIGHT)
        else
            panel:SetBaseHeight(MACRO_COLLAPSED_HEIGHT)
        end
    elseif isMenuOrTarget then

        panel:SetBaseHeight(SPECIAL_COLLAPSED_HEIGHT)
    elseif panel.advancedExpanded then
        panel:SetBaseHeight(SPELL_EXPANDED_HEIGHT)
    else
        panel:SetBaseHeight(SPELL_COLLAPSED_HEIGHT)
    end
    



    panel.prioritySlider.slider:SetValue(currentPriority)
    

    if not isMacro then
        panel.mouseoverCB:SetChecked(fallback.mouseover == true)
        panel.targetFallbackCB:SetChecked(fallback.target == true)
        panel.selfCB:SetChecked(fallback.selfCast == true)
        panel.alwaysCastCB:SetChecked(fallback.alwaysCast == true)
        panel.stopSpellTargetCB:SetChecked(fallback.stopSpellTarget == true)


        panel.targetOnCastCB:SetChecked(CC:GetEffectiveTargetOnCast(panel.pendingBinding))
    end
    

    if not isMacro then
        local currentTargetType = panel.pendingBinding.targetType or DEFAULT_TARGET_TYPE
        for _, radio in ipairs(panel.targetRadios) do
            radio:SetChecked(radio.key == currentTargetType)
        end
    end
    

    local currentCombat = panel.pendingBinding.combat or DEFAULT_BINDING_COMBAT
    for _, radio in ipairs(panel.combatRadios) do
        radio:SetChecked(radio.key == currentCombat)
    end
    

    panel.deleteBtn:SetShown(panel.isEditing)
    

    panel:ClearAllPoints()
    if self.clickCastUIFrame then
        panel:SetPoint("CENTER", self.clickCastUIFrame, "CENTER", 0, 0)
    else
        panel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    
    panel:Show()
    panel:Raise()
end

function CC:HideEditBindingPanel()
    if self.editBindingPanel then
        CC:StopBindingCapture()
        self.editBindingPanel:Hide()
        self.editBindingPanel.spellData = nil
        self.editBindingPanel.existingIndex = nil
        self.editBindingPanel.pendingBinding = nil
    end
end

function CC:SaveEditBindingPanel()
    local panel = self.editBindingPanel
    if not panel or not panel.pendingBinding then return end
    
    local binding = panel.pendingBinding
    

    if not binding.bindType or (not binding.button and not binding.key) then
        DF:Err(L["Please set a binding key first."])
        return
    end
    

    self:FinalizeSaveBinding()
end

function CC:FinalizeSaveBinding()
    local panel = self.editBindingPanel
    if not panel or not panel.pendingBinding then return end
    
    local binding = panel.pendingBinding



    self:NormalizeBindingScopes(binding)


    if binding.actionType == self.ACTION_TYPES.MACRO or binding.actionType == "macro" then
        binding.fallback = {
            mouseover = false,
            target = false,
            selfCast = false,
        }
    end
    

    local excludeIndex = panel.isEditing and panel.existingIndex or nil
    local duplicateIndex = self:FindDuplicateBinding(binding, excludeIndex)
    if duplicateIndex then
        DF:Say(L["That binding already exists."])
        return
    end


    local conflicts = self:FindKeyConflicts(binding, excludeIndex)
    if #conflicts > 0 then

        local conflictDesc = ""
        for i, conflict in ipairs(conflicts) do
            local existingBinding = conflict.binding
            local actionName = self:GetBindingActionText(existingBinding) or "Unknown"
            if i > 1 then conflictDesc = conflictDesc .. "\n" end
            conflictDesc = conflictDesc .. "• " .. actionName
            if i >= 3 and #conflicts > 3 then
                conflictDesc = conflictDesc .. "\n• ... and " .. (#conflicts - 3) .. " more"
                break
            end
        end
        
        local keyText = self:GetBindingKeyText(binding)
        

        DF:ShowPopupAlert({
            title   = L["Key Already Bound"],
            tone    = "danger",
            message = keyText .. " " .. L["is already bound to:"] .. "\n\n" .. conflictDesc .. "\n\n" ..
                      L["Multiple bindings on the same key may not work as expected. Save anyway?"],
            buttons = {
                { label = L["Save Anyway"], onClick = function() CC:CommitBindingSave() end },
                { label = L["Cancel"] },
            },
        })
        return
    end
    

    self:CommitBindingSave()
end


function CC:CommitBindingSave()
    local panel = self.editBindingPanel
    if not panel or not panel.pendingBinding then return end
    
    local binding = panel.pendingBinding
    
    if panel.isEditing then

        self.db.bindings[panel.existingIndex] = binding
    else

        table.insert(self.db.bindings, binding)
    end
    
    self:HideEditBindingPanel()
    self:UpdateBlizzardFrameRegistration()
    self:ApplyBindings()
    self:RefreshActiveBindings()
    self:RefreshSpellGrid(true)
end

function CC:DeleteFromEditBindingPanel()
    local panel = self.editBindingPanel
    if not panel or not panel.isEditing then return end
    
    local binding = self.db.bindings[panel.existingIndex]
    if not binding then return end
    
    DF:ShowPopupAlert({
        title   = L["Delete Binding"],
        message = format(L["Delete binding for %s?"], self:GetBindingKeyText(binding)),
        buttons = {
            {
                label = L["Delete"],
                onClick = function()
                    table.remove(CC.db.bindings, panel.existingIndex)
                    CC:HideEditBindingPanel()
                    CC:UpdateBlizzardFrameRegistration()
                    CC:ApplyBindings()
                    CC:RefreshActiveBindings()
                    CC:RefreshSpellGrid(true)
                end,
            },
            { label = L["Cancel"] },
        },
    })
end


function CC:ProcessKeybind(bindType, key)
    if not self.pendingSpellData then return end
    
    local spellData = self.pendingSpellData
    

    local mods = ""
    if IsShiftKeyDown() then mods = mods .. "shift-" end
    if IsControlKeyDown() then mods = mods .. "ctrl-" end
    if IsAltKeyDown() then mods = mods .. "alt-" end
    if IsMetaKeyDown() then mods = mods .. "meta-" end
    

    local defaultScope = DEFAULT_BINDING_SCOPE
    local defaultCombat = DEFAULT_BINDING_COMBAT
    

    local newBinding = {
        enabled = true,
        bindType = bindType,
        modifiers = mods,
        scope = defaultScope,
        combat = defaultCombat,
        priority = DEFAULT_PRIORITY,

        frames = {
            dandersFrames = true,
            otherFrames = true,
        },

        fallback = {
            mouseover = false,
            target = false,
            selfCast = false,
        },

        targetType = "all",
    }
    
    if bindType == "mouse" then
        newBinding.button = key
    else
        newBinding.key = key
    end
    

    if spellData.isMacro then

        newBinding.actionType = self.ACTION_TYPES.MACRO
        newBinding.macroId = spellData.macroId
        newBinding.macroName = spellData.name

        newBinding.fallback = {
            mouseover = false,
            target = false,
            selfCast = false,
        }
    elseif spellData.isItem then

        newBinding.actionType = self.ACTION_TYPES.ITEM
        newBinding.itemType = spellData.itemType
        if spellData.itemType == "slot" then
            newBinding.itemSlot = spellData.itemSlot
            newBinding.itemName = spellData.slotName or spellData.name
        else
            newBinding.itemId = spellData.itemId
            newBinding.itemName = spellData.name
        end
    elseif spellData.actionType and not spellData.spellName then
        newBinding.actionType = spellData.actionType
    else
        newBinding.actionType = self.ACTION_TYPES.SPELL
        newBinding.spellId = spellData.spellId
        newBinding.spellName = spellData.spellName or spellData.name
        self:ApplySpellRank(newBinding, spellData)
    end
    

    self:HideKeybindPopup()
    

    local duplicateIndex = self:FindDuplicateBinding(newBinding)
    if duplicateIndex then
        DF:Say(L["That binding already exists."])
        return
    end


    local conflicts = self:FindKeyConflicts(newBinding, nil)
    if #conflicts > 0 then

        self.pendingQuickBinding = newBinding
        

        local conflictDesc = ""
        for i, conflict in ipairs(conflicts) do
            local existingBinding = conflict.binding
            local actionName = self:GetBindingActionText(existingBinding) or "Unknown"
            if i > 1 then conflictDesc = conflictDesc .. "\n" end
            conflictDesc = conflictDesc .. "• " .. actionName
            if i >= 3 and #conflicts > 3 then
                conflictDesc = conflictDesc .. "\n• ... and " .. (#conflicts - 3) .. " more"
                break
            end
        end
        
        local keyText = self:GetBindingKeyText(newBinding)
        

        DF:ShowPopupAlert({
            title   = L["Key Already Bound"],
            tone    = "danger",
            message = keyText .. " " .. L["is already bound to:"] .. "\n\n" .. conflictDesc .. "\n\n" ..
                      L["Multiple bindings on the same key may not work as expected. Save anyway?"],
            buttons = {
                { label = L["Save Anyway"], onClick = function() CC:CommitQuickBinding() end },
                { label = L["Cancel"] },
            },
        })
        return
    end
    

    self:CommitQuickBindingDirect(newBinding)
end


function CC:CommitQuickBinding()
    if not self.pendingQuickBinding then return end
    self:CommitQuickBindingDirect(self.pendingQuickBinding)
    self.pendingQuickBinding = nil
end


function CC:CommitQuickBindingDirect(newBinding)

    table.insert(self.db.bindings, newBinding)
    

    if newBinding.actionType == self.ACTION_TYPES.ITEM then
        DF:Say("Item binding added: " .. (newBinding.itemName or "?") .. " (" .. (newBinding.itemType or "?") .. "), total=" .. #self.db.bindings)
    end
    
    self:UpdateBlizzardFrameRegistration()
    self:ApplyBindings()
    self:RefreshSpellGrid(true)
end

function CC:GetBindingsForSpell(spellName, displaySpellId, spellData)
    local bindings = {}



    if DF.IS_FOREVER and spellData then
        for _, binding in ipairs(self.db.bindings) do
            if binding.spellName and self:BindingMatchesRankedSpell(binding, spellData) then
                table.insert(bindings, binding)
            end
        end
        return bindings
    end
    



    for i, binding in ipairs(self.db.bindings) do
        if binding.spellName then

            if binding.spellName == spellName then
                table.insert(bindings, binding)

            elseif displaySpellId and binding.spellId then
                local _, _, bindingDisplayId = GetSpellDisplayInfo(binding.spellId, binding.spellName)
                if bindingDisplayId and bindingDisplayId == displaySpellId then
                    table.insert(bindings, binding)
                else


                    local bindingRootId = binding.spellId
                    if C_Spell.GetBaseSpell then
                        local baseId = C_Spell.GetBaseSpell(binding.spellId)
                        if baseId then
                            bindingRootId = baseId
                        end
                    end
                    

                    local targetRootId = displaySpellId
                    if C_Spell.GetBaseSpell then
                        local baseId = C_Spell.GetBaseSpell(displaySpellId)
                        if baseId then
                            targetRootId = baseId
                        end
                    end
                    

                    if bindingRootId == targetRootId then
                        table.insert(bindings, binding)
                    end
                end
            end
        end
    end
    return bindings
end

function CC:GetBindingsForAction(actionType)
    local bindings = {}
    for i, binding in ipairs(self.db.bindings) do
        if binding.actionType == actionType and not binding.spellName then
            table.insert(bindings, binding)
        end
    end
    return bindings
end

function CC:CreateSpellCell(parent, spellData, index)
    local themeColor = CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    
    local cellWidth = 85
    local cellHeight = 75
    
    local cell = CreateFrame("Button", nil, parent, "BackdropTemplate")
    cell:SetSize(cellWidth, cellHeight)
    DF.GUI:CreateElementBackdrop(cell, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.8 },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
    })
    cell:RegisterForClicks("AnyDown")
    

    local displayName, displayIcon, displaySpellId
    if spellData.spellId then
        displayName, displayIcon, displaySpellId = GetSpellDisplayInfo(spellData.spellId, spellData.name)
    else
        displayName = spellData.name
        displayIcon = spellData.icon
        displaySpellId = spellData.spellId
    end
    

    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOP", 0, -5)
    icon:SetSize(40, 40)
    icon:SetTexture(displayIcon or spellData.icon)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    

    local name = cell:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    name:SetPoint("TOP", icon, "BOTTOM", 0, -2)
    name:SetPoint("BOTTOM", 0, 3)
    name:SetWidth(cellWidth - 4)
    name:SetText(CC:FormatSpellRankLabel(displayName or spellData.name, spellData.rank))
    name:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    name:SetWordWrap(true)
    name:SetMaxLines(2)
    


    local existingBindings = CC:GetBindingsForSpell(spellData.name, displaySpellId, spellData)
    if #existingBindings > 0 then
        cell:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
    end
    
    cell.spellData = spellData
    cell.existingBindings = existingBindings
    cell.displaySpellId = displaySpellId
    

    cell:SetScript("OnEnter", function(self)
        self:SetBackdropColor(themeColor.r * 0.3, themeColor.g * 0.3, themeColor.b * 0.3, 1)
        


        local bindings = self.existingBindings or CC:GetBindingsForSpell(spellData.name, self.displaySpellId, spellData)
        DF.GUI:ShowGameTooltip(self, {
            spellID       = self.displaySpellId or spellData.spellId,
            fallbackTitle = spellData.name,
            lines         = BindingTooltipLines(bindings, themeColor, L["Left-click to add/edit binding"]),
        })
    end)
    
    cell:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.8)
        DF.GUI:HideTooltip()
    end)
    

    cell:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then

            local spellInfo = {
                spellName = spellData.name,
                spellId = spellData.spellId,
                name = spellData.name,
                icon = spellData.icon,
                rank = spellData.rank,
                lowRank = spellData.lowRank,
            }
            
            if CC.db.options.quickBindEnabled then

                CC:ShowKeybindPopup(spellInfo)
            else

                CC:ShowEditBindingPanel(spellInfo, nil, nil)
            end
        end
    end)
    
    return cell
end

function CC:RefreshSpellGrid(skipScrollReset)
    if not self.scrollContent then return end
    

    self._savedScrollPos = nil
    if skipScrollReset and self.scrollFrame then
        self._savedScrollPos = self.scrollFrame:GetVerticalScroll()
    end
    

    self:RefreshActiveBindings()
    

    if self.enableCb then
        self.enableCb:SetChecked(self.db.enabled)
    end
    if self.downCb then
        self.downCb:SetChecked(self.db.options.castOnDown)
    end
    if self.quickBindCb then
        self.quickBindCb:SetChecked(self.db.options.quickBindEnabled)
    end
    if self.UpdateSmartResText then
        self.UpdateSmartResText()
    end
    if self.UpdateProfileDropdown then
        self.UpdateProfileDropdown()
    end
    




    if self.spellGrid then self.spellGrid:Show() end
    

    if self.showDropdown and self.showDropdown.SetValue then
        self.showDropdown:SetValue(self.selectedSpellType or "all")
    end
    

    for _, cell in ipairs(CC.spellCells) do
        cell:Hide()
        cell:SetParent(nil)
    end
    wipe(CC.spellCells)
    

    if self.activeTab == "macros" then
        self:RefreshMacroGrid(skipScrollReset)
        return
    end
    
    if self.activeTab == "items" then
        self:RefreshItemsGrid(skipScrollReset)
        return
    end
    

    local searchFilter = self.searchBox and self.searchBox:GetText() or ""
    

    if self.SetActiveLayout then
        self.SetActiveLayout(self.viewLayout or "grid")
    end
    if self.SetActiveSort then
        self.SetActiveSort(self.viewSort or "sectioned")
    end
    

    local viewLayout = self.viewLayout or "grid"
    local viewSort = self.viewSort or "sectioned"
    

    local containerWidth = self.gridContainer:GetWidth() - 35
    local cellWidth, cellHeight, padding, cols
    
    if viewLayout == "list" then
        cellWidth = containerWidth
        cellHeight = 28
        padding = 2
        cols = 1
    else
        cellWidth = 85
        cellHeight = 75
        padding = 5
        cols = math.floor(containerWidth / (cellWidth + padding))
        if cols < 1 then cols = 1 end
    end
    
    local row, col = 0, 0
    local totalCells = 0
    local yOffset = 0
    

    local spellTypeFilter = self.selectedSpellType or "all"
    if (not searchFilter or searchFilter == "") and spellTypeFilter == "all" then










        local SPECIAL_ACTIONS = {
            { key = "target", name = "Target Unit", icon = "Interface\\CURSOR\\Crosshairs" },
            { key = "menu",   name = "Open Menu",   icon = "Interface\\Buttons\\UI-GuildButton-OfficerNote-Up" },
            { key = "focus",  name = "Set Focus",   icon = "Interface\\Icons\\Ability_Hunter_MasterMarksman" },
            { key = "assist", name = "Assist",      icon = "Interface\\Icons\\Ability_Hunter_SniperShot" },
        }
        for i, action in ipairs(SPECIAL_ACTIONS) do
            local cell
            if viewLayout == "list" then


                cell = self:CreateSpellListRow(self.scrollContent,
                    { name = L[action.name], icon = action.icon, spellId = nil },
                    i, true, action.key)
                cell:SetPoint("TOPLEFT", 0, -yOffset)
                yOffset = yOffset + cellHeight + padding
                row = row + 1
            else
                cell = self:CreateSpecialActionCell(self.scrollContent, action.key,
                    L[action.name], action.icon)
                cell:SetPoint("TOPLEFT", col * (cellWidth + padding), -row * (cellHeight + padding))
                col = col + 1
                if col >= cols then col = 0; row = row + 1 end
            end
            table.insert(CC.spellCells, cell)
            totalCells = totalCells + 1
        end
    end
    

    local spells = self:GetAllPlayerSpells()
    

    local filteredSpells = {}
    local lowerSearchFilter = searchFilter:lower()
    
    for _, spell in ipairs(spells) do

        local baseName = spell.name or ""
        local displayName = spell.displayName or baseName
        local passesSearch = (searchFilter == "") or 
            baseName:lower():find(lowerSearchFilter, 1, true) or
            displayName:lower():find(lowerSearchFilter, 1, true)
        

        local passesTypeFilter = true
        if spellTypeFilter ~= "all" and spell.spellId then
            local isHelpful = C_Spell.IsSpellHelpful(spell.spellId)
            local isHarmful = C_Spell.IsSpellHarmful(spell.spellId)
            
            if spellTypeFilter == "helpful" then
                passesTypeFilter = isHelpful
            elseif spellTypeFilter == "harmful" then
                passesTypeFilter = isHarmful
            end
        end
        
        if passesSearch and passesTypeFilter then
            table.insert(filteredSpells, spell)
        end
    end
    

    table.sort(filteredSpells, function(a, b)
        if viewSort == "sectioned" then


            local aPriority = a.categoryPriority or 99
            local bPriority = b.categoryPriority or 99
            
            if aPriority ~= bPriority then
                return aPriority < bPriority
            end
            

            return a.name < b.name
        elseif viewSort == "alphabetical" then

            return a.name < b.name
        else


            local _, _, aDisplayId = GetSpellDisplayInfo(a.spellId, a.name)
            local _, _, bDisplayId = GetSpellDisplayInfo(b.spellId, b.name)
            local aBindings = CC:GetBindingsForSpell(a.name, aDisplayId, a)
            local bBindings = CC:GetBindingsForSpell(b.name, bDisplayId, b)
            local aHasBinding = #aBindings > 0
            local bHasBinding = #bBindings > 0
            

            if aHasBinding and not bHasBinding then
                return true
            elseif not aHasBinding and bHasBinding then
                return false
            end
            

            local aPriority = a.categoryPriority or 99
            local bPriority = b.categoryPriority or 99
            
            if aPriority ~= bPriority then
                return aPriority < bPriority
            end
            
            return a.name < b.name
        end
    end)
    

    local function CreateSectionHeader(parent, text, yPos)
        local header = CreateFrame("Frame", nil, parent)
        header:SetSize(containerWidth, 24)
        header:SetPoint("TOPLEFT", 0, -yPos)
        
        local label = header:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        label:SetPoint("LEFT", 5, 0)
        label:SetText(text)
        label:SetTextColor(0.2, 0.8, 0.4, 1)
        
        local line = header:CreateTexture(nil, "ARTWORK")
        line:SetHeight(1)
        line:SetPoint("LEFT", label, "RIGHT", 8, 0)
        line:SetPoint("RIGHT", header, "RIGHT", -5, 0)
        line:SetColorTexture(0.3, 0.3, 0.3, 0.8)
        
        return header
    end
    

    local categoryNames = {
        [1] = L["Specialization"],
        [2] = L["Class"],
        [3] = L["Racial"],
        [4] = L["Other"],
        [5] = L["Guild"],
    }
    

    if viewSort == "sectioned" then

        local currentSection = nil
        local headerHeight = 24
        
        if viewLayout == "list" then

            for i, spell in ipairs(filteredSpells) do
                local spellCategory = spell.categoryPriority or 99
                

                local sectionKey = spellCategory
                

                if sectionKey ~= currentSection then
                    currentSection = sectionKey
                    local headerText = categoryNames[sectionKey] or L["Other"]
                    local header = CreateSectionHeader(self.scrollContent, headerText, yOffset)
                    table.insert(CC.spellCells, header)
                    yOffset = yOffset + headerHeight + padding
                end
                
                local cell = self:CreateSpellListRow(self.scrollContent, spell, i, false, nil)
                cell:SetPoint("TOPLEFT", 0, -yOffset)
                table.insert(CC.spellCells, cell)
                totalCells = totalCells + 1
                yOffset = yOffset + cellHeight + padding
            end
            
            self.scrollContent:SetHeight(math.max(200, yOffset + padding))
            self.scrollContent:SetWidth(containerWidth)
        else

            local gridYOffset = 0
            local gridHeaderHeight = 28
            
            for i, spell in ipairs(filteredSpells) do
                local spellCategory = spell.categoryPriority or 99
                

                local sectionKey = spellCategory
                

                if sectionKey ~= currentSection then

                    if col > 0 then
                        gridYOffset = gridYOffset + cellHeight + padding
                        col = 0
                    end
                    
                    currentSection = sectionKey
                    local headerText = categoryNames[sectionKey] or L["Other"]
                    local header = CreateSectionHeader(self.scrollContent, headerText, gridYOffset)
                    table.insert(CC.spellCells, header)
                    gridYOffset = gridYOffset + gridHeaderHeight
                end
                
                local cell = self:CreateSpellCell(self.scrollContent, spell, i)
                cell:SetPoint("TOPLEFT", col * (cellWidth + padding), -gridYOffset)
                table.insert(CC.spellCells, cell)
                totalCells = totalCells + 1
                col = col + 1
                if col >= cols then
                    col = 0
                    gridYOffset = gridYOffset + cellHeight + padding
                end
            end
            

            if col > 0 then 
                gridYOffset = gridYOffset + cellHeight + padding
            end
            self.scrollContent:SetHeight(math.max(200, gridYOffset + padding))
            self.scrollContent:SetWidth(containerWidth)
        end
    else

        if viewLayout == "list" then
            for i, spell in ipairs(filteredSpells) do
                local cell = self:CreateSpellListRow(self.scrollContent, spell, i, false, nil)
                cell:SetPoint("TOPLEFT", 0, -yOffset)
                table.insert(CC.spellCells, cell)
                totalCells = totalCells + 1
                yOffset = yOffset + cellHeight + padding
            end
            
            self.scrollContent:SetHeight(math.max(200, yOffset + padding))
            self.scrollContent:SetWidth(containerWidth)
        else

            for i, spell in ipairs(filteredSpells) do
                local cell = self:CreateSpellCell(self.scrollContent, spell, i)
                cell:SetPoint("TOPLEFT", col * (cellWidth + padding), -row * (cellHeight + padding))
                table.insert(CC.spellCells, cell)
                totalCells = totalCells + 1
                col = col + 1
                if col >= cols then
                    col = 0
                    row = row + 1
                end
            end
            

            if col > 0 then row = row + 1 end
            self.scrollContent:SetHeight(math.max(200, row * (cellHeight + padding) + padding))
            self.scrollContent:SetWidth(containerWidth)
        end
    end
    

    if self._savedScrollPos and self.scrollFrame then
        C_Timer.After(0, function()
            if CC.scrollFrame then
                CC.scrollFrame:SetVerticalScroll(CC._savedScrollPos or 0)
            end
        end)
    elseif not self._savedScrollPos and self.scrollFrame then

        self.scrollFrame:SetVerticalScroll(0)
    end
end


function CC:RefreshMacroGrid(skipScrollReset)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    

    local searchFilter = self.searchBox and self.searchBox:GetText() or ""
    local lowerSearchFilter = searchFilter:lower()
    

    if self.SetActiveLayout then
        self.SetActiveLayout(self.viewLayout or "grid")
    end
    if self.SetActiveSort then
        self.SetActiveSort(self.viewSort or "sectioned")
    end
    

    local viewLayout = self.viewLayout or "grid"
    local containerWidth = self.gridContainer:GetWidth() - 35
    local cellWidth, cellHeight, padding, cols
    
    if viewLayout == "list" then
        cellWidth = containerWidth
        cellHeight = 32
        padding = 2
        cols = 1
    else
        cellWidth = 100
        cellHeight = 95
        padding = 5
        cols = math.floor(containerWidth / (cellWidth + padding))
        if cols < 1 then cols = 1 end
    end
    

    local sourceFilter = self.selectedMacroSource or "all"
    local allMacros = self:GetMacrosBySource(sourceFilter)
    

    local filteredMacros = {}
    for _, macro in ipairs(allMacros) do
        local passesSearch = (searchFilter == "") or macro.name:lower():find(lowerSearchFilter, 1, true)
        if passesSearch then
            table.insert(filteredMacros, macro)
        end
    end
    

    local viewSort = self.viewSort or "sectioned"
    

    if viewSort == "sectioned" or viewSort == "categories" then

        table.sort(filteredMacros, function(a, b)

            local sourceOrder = { custom = 1, global_import = 2, char_import = 3 }
            local aOrder = sourceOrder[a.source] or 4
            local bOrder = sourceOrder[b.source] or 4
            
            if aOrder ~= bOrder then
                return aOrder < bOrder
            end
            

            local aBindings = self:GetBindingsForMacro(a.id)
            local bBindings = self:GetBindingsForMacro(b.id)
            local aHasBinding = #aBindings > 0
            local bHasBinding = #bBindings > 0
            
            if aHasBinding and not bHasBinding then return true end
            if not aHasBinding and bHasBinding then return false end
            
            return a.name < b.name
        end)
    else

        table.sort(filteredMacros, function(a, b)
            return a.name < b.name
        end)
    end
    
    local row, col = 0, 0
    local yOffset = 0
    

    local currentSource = nil
    local sourceNames = {
        custom = L["Custom Macros"],
        global_import = L["General Imports"],
        char_import = L["Character Imports"],
    }
    

    local function CreateCategoryHeader(parent, text, y)
        local headerFrame = CreateFrame("Frame", nil, parent)
        headerFrame:SetSize(containerWidth, 20)
        headerFrame:SetPoint("TOPLEFT", 0, -y)
        
        local header = headerFrame:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        header:SetPoint("LEFT", 4, 0)
        header:SetText(text)
        header:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
        

        local line = headerFrame:CreateTexture(nil, "ARTWORK")
        line:SetPoint("BOTTOMLEFT", 0, 0)
        line:SetPoint("BOTTOMRIGHT", 0, 0)
        line:SetHeight(1)
        line:SetColorTexture(themeColor.r * 0.5, themeColor.g * 0.5, themeColor.b * 0.5, 0.5)
        
        return headerFrame
    end
    

    if #filteredMacros == 0 then
        local emptyMsg = self.scrollContent:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        emptyMsg:SetPoint("CENTER", 0, 0)
        if #self:GetAllMacros() == 0 then
            emptyMsg:SetText(L["No macros yet.\nClick '+ New' to create one or 'Import' to import from WoW."])
        else
            emptyMsg:SetText(L["No macros match the current filter."])
        end
        emptyMsg:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
        table.insert(CC.spellCells, emptyMsg)
        self.scrollContent:SetHeight(200)
        return
    end
    

    local showCategoryHeaders = (viewSort == "sectioned" or viewSort == "categories")
    local headerHeight = 22
    
    if viewLayout == "list" then
        for i, macro in ipairs(filteredMacros) do

            if showCategoryHeaders and macro.source ~= currentSource then
                currentSource = macro.source
                local headerText = sourceNames[macro.source] or L["Other"]
                local header = CreateCategoryHeader(self.scrollContent, headerText, yOffset)
                table.insert(CC.spellCells, header)
                yOffset = yOffset + headerHeight
            end
            
            local listRow = self:CreateMacroListRow(self.scrollContent, macro, i)
            listRow:SetPoint("TOPLEFT", 0, -yOffset)
            table.insert(CC.spellCells, listRow)
            yOffset = yOffset + cellHeight + padding
        end
        self.scrollContent:SetHeight(math.max(200, yOffset + padding))
    else
        local gridYOffset = 0
        for i, macro in ipairs(filteredMacros) do

            if showCategoryHeaders and macro.source ~= currentSource then

                if col > 0 then
                    col = 0
                    gridYOffset = gridYOffset + cellHeight + padding
                end
                
                currentSource = macro.source
                local headerText = sourceNames[macro.source] or L["Other"]
                local header = CreateCategoryHeader(self.scrollContent, headerText, gridYOffset)
                table.insert(CC.spellCells, header)
                gridYOffset = gridYOffset + headerHeight
            end
            
            local cell = self:CreateMacroCell(self.scrollContent, macro, i)
            cell:SetPoint("TOPLEFT", col * (cellWidth + padding), -gridYOffset)
            table.insert(CC.spellCells, cell)
            col = col + 1
            if col >= cols then
                col = 0
                gridYOffset = gridYOffset + cellHeight + padding
            end
        end
        if col > 0 then gridYOffset = gridYOffset + cellHeight + padding end
        self.scrollContent:SetHeight(math.max(200, gridYOffset + padding))
    end
    
    self.scrollContent:SetWidth(containerWidth)
    

    if self._savedScrollPos and self.scrollFrame then
        C_Timer.After(0, function()
            if CC.scrollFrame then
                CC.scrollFrame:SetVerticalScroll(CC._savedScrollPos or 0)
            end
        end)
    end
end


function CC:RefreshItemsGrid(skipScrollReset)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim


    if self.SetActiveLayout then
        self.SetActiveLayout(self.viewLayout or "grid")
    end
    

    local viewLayout = self.viewLayout or "grid"
    local containerWidth = self.gridContainer:GetWidth() - 35
    local cellWidth, cellHeight, padding, cols
    
    if viewLayout == "list" then
        cellWidth = containerWidth
        cellHeight = 36
        padding = 2
        cols = 1
    else
        cellWidth = 100
        cellHeight = 95
        padding = 5
        cols = math.floor(containerWidth / (cellWidth + padding))
        if cols < 1 then cols = 1 end
    end
    
    local yOffset = 0
    local col = 0
    

    local function CreateSectionHeader(parent, text, y)
        local headerFrame = CreateFrame("Frame", nil, parent)
        headerFrame:SetSize(containerWidth, 22)
        headerFrame:SetPoint("TOPLEFT", 0, -y)
        
        local headerText = headerFrame:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        headerText:SetPoint("LEFT", 4, 0)
        headerText:SetText(text)
        headerText:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
        
        local line = headerFrame:CreateTexture(nil, "ARTWORK")
        line:SetHeight(1)
        line:SetPoint("LEFT", headerText, "RIGHT", 8, 0)
        line:SetPoint("RIGHT", -4, 0)
        line:SetColorTexture(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
        
        return headerFrame
    end
    

    local equipHeader = CreateSectionHeader(self.scrollContent, L["Equipment Slots"], yOffset)
    table.insert(CC.spellCells, equipHeader)
    yOffset = yOffset + 26
    col = 0
    
    for i, slotData in ipairs(self.EQUIPMENT_SLOTS) do
        local slotInfo = self:GetSlotItemInfo(slotData.slot)
        local itemData = {
            slot = slotData.slot,
            slotName = slotData.name,
            defaultIcon = slotData.icon,
            itemInfo = slotInfo,
        }
        
        local cell
        if viewLayout == "list" then
            cell = self:CreateItemListRow(self.scrollContent, itemData, i)
            cell:SetPoint("TOPLEFT", 0, -yOffset)
            yOffset = yOffset + cellHeight + padding
        else
            cell = self:CreateItemCell(self.scrollContent, itemData, i)
            cell:SetPoint("TOPLEFT", col * (cellWidth + padding), -yOffset)
            col = col + 1
            if col >= cols then
                col = 0
                yOffset = yOffset + cellHeight + padding
            end
        end
        table.insert(CC.spellCells, cell)
    end
    

    if viewLayout ~= "list" and col > 0 then
        yOffset = yOffset + cellHeight + padding
    end
    

    yOffset = yOffset + 10
    

    local consumHeader = CreateSectionHeader(self.scrollContent, L["Consumables (Drag items here)"], yOffset)
    table.insert(CC.spellCells, consumHeader)
    yOffset = yOffset + 26
    col = 0
    

    local consumables = self.db.savedConsumables or {}
    

    local seenItems = {}
    for _, cons in ipairs(consumables) do
        seenItems[cons.itemId] = true
    end
    

    for i, cons in ipairs(consumables) do
        local itemInfo = self:GetItemInfoById(cons.itemId)
        local itemData = {
            itemType = "consumable",
            itemId = cons.itemId,
            itemInfo = itemInfo,
            savedIndex = i,


            name = cons.name,
        }
        
        local cell
        if viewLayout == "list" then
            cell = self:CreateConsumableListRow(self.scrollContent, itemData, i)
            cell:SetPoint("TOPLEFT", 0, -yOffset)
            yOffset = yOffset + cellHeight + padding
        else
            cell = self:CreateConsumableCell(self.scrollContent, itemData, i)
            cell:SetPoint("TOPLEFT", col * (cellWidth + padding), -yOffset)
            col = col + 1
            if col >= cols then
                col = 0
                yOffset = yOffset + cellHeight + padding
            end
        end
        table.insert(CC.spellCells, cell)
    end
    

    if viewLayout ~= "list" and col > 0 then
        yOffset = yOffset + cellHeight + padding
        col = 0
    end
    

    local dropZone = CreateFrame("Button", nil, self.scrollContent, "BackdropTemplate")
    if viewLayout == "list" then
        dropZone:SetSize(containerWidth, 40)
    else
        dropZone:SetSize(cellWidth, cellHeight)
    end
    dropZone:SetPoint("TOPLEFT", col * (cellWidth + padding), -yOffset)
    DF.GUI:CreateElementBackdrop(dropZone, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.5 },
        borderColor = { themeColor.r, themeColor.g, themeColor.b, 0.3 },
    })
    
    local dropText = dropZone:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    dropText:SetPoint("CENTER")
    dropText:SetText(L["+ Drop Item"])
    dropText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    

    dropZone:SetScript("OnReceiveDrag", function()
        local infoType, itemId = GetCursorInfo()
        if infoType == "item" and itemId then
            ClearCursor()

            if not self.db.savedConsumables then
                self.db.savedConsumables = {}
            end

            for _, cons in ipairs(self.db.savedConsumables) do
                if cons.itemId == itemId then
                    DF:Say(L["Item already in list"])
                    return
                end
            end
            local itemName = C_Item.GetItemInfo(itemId)
            table.insert(self.db.savedConsumables, {
                itemId = itemId,
                name = itemName or L["Unknown Item"],
            })
            self:RefreshSpellGrid(true)
        end
    end)
    
    dropZone:SetScript("OnClick", function()

        local infoType, itemId = GetCursorInfo()
        if infoType == "item" and itemId then
            ClearCursor()
            if not self.db.savedConsumables then
                self.db.savedConsumables = {}
            end
            for _, cons in ipairs(self.db.savedConsumables) do
                if cons.itemId == itemId then
                    DF:Say(L["Item already in list"])
                    return
                end
            end
            local itemName = C_Item.GetItemInfo(itemId)
            table.insert(self.db.savedConsumables, {
                itemId = itemId,
                name = itemName or L["Unknown Item"],
            })
            self:RefreshSpellGrid(true)
        end
    end)
    
    dropZone:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 0.8)
        dropText:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
    end)
    dropZone:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 0.3)
        dropText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    end)
    
    table.insert(CC.spellCells, dropZone)
    
    if viewLayout == "list" then
        yOffset = yOffset + 44
    else
        yOffset = yOffset + cellHeight + padding
    end
    
    self.scrollContent:SetHeight(math.max(200, yOffset + padding))
    self.scrollContent:SetWidth(containerWidth)
    

    if self._savedScrollPos and self.scrollFrame then
        C_Timer.After(0, function()
            if CC.scrollFrame then
                CC.scrollFrame:SetVerticalScroll(CC._savedScrollPos or 0)
            end
        end)
    end
end

















local function WireItemHandlers(widget, itemData, itemInfo)
    local Colors = DF.GUI.Colors
    local C_ELEMENT, C_BORDER = Colors.element, Colors.border
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT

    widget:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_ELEMENT.r + 0.08, C_ELEMENT.g + 0.08, C_ELEMENT.b + 0.08, 1)

        local lines = BindingTooltipLines(self.existingBindings, themeColor,
            L["Left-click to add/edit binding"])
        if itemInfo then
            DF.GUI:ShowGameTooltip(self, { inventorySlot = itemData.slot, lines = lines })
        else


            table.insert(lines, 1, { text = L["No item equipped"], color = { 0.5, 0.5, 0.5 } })
            DF.GUI:ShowTooltip(self, { title = itemData.slotName, lines = lines })
        end
    end)
    widget:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        if #(self.existingBindings or {}) == 0 then
            self:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
        end
        DF.GUI:HideTooltip()
    end)
    widget:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            CC:ShowItemKeybindPopup(itemData)
        end
    end)
end


function CC:CreateItemCell(parent, itemData, index)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    
    local cellWidth = 85
    local cellHeight = 75
    
    local cell = CreateFrame("Button", nil, parent, "BackdropTemplate")
    cell:SetSize(cellWidth, cellHeight)
    DF.GUI:CreateElementBackdrop(cell, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1 },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
    })
    

    local iconSize = 40
    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("TOP", 0, -5)
    
    local itemInfo = itemData.itemInfo
    if itemInfo and itemInfo.icon then
        icon:SetTexture(itemInfo.icon)
    else
        icon:SetTexture(itemData.defaultIcon)
        icon:SetVertexColor(0.5, 0.5, 0.5, 0.8)
    end
    

    local nameText = cell:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    nameText:SetPoint("TOP", icon, "BOTTOM", 0, -2)
    nameText:SetPoint("BOTTOM", 0, 3)
    nameText:SetWidth(cellWidth - 4)
    nameText:SetJustifyH("CENTER")
    nameText:SetWordWrap(true)
    nameText:SetMaxLines(2)
    
    if itemInfo and itemInfo.name then
        nameText:SetText(itemInfo.name)
        nameText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    else
        nameText:SetText(itemData.slotName)
        nameText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    end
    


    if itemInfo and itemInfo.hasOnUse then
        local onUseBadge = cell:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        onUseBadge:SetDrawLayer("OVERLAY", 7)
        onUseBadge:SetPoint("TOPLEFT", 4, -4)
        onUseBadge:SetText(L["USE"])
        onUseBadge:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
        local onUseBg = cell:CreateTexture(nil, "OVERLAY")
        onUseBg:SetDrawLayer("OVERLAY", 6)
        onUseBg:SetColorTexture(0, 0, 0, 0.7)
        onUseBg:SetPoint("TOPLEFT", onUseBadge, "TOPLEFT", -3, 2)
        onUseBg:SetPoint("BOTTOMRIGHT", onUseBadge, "BOTTOMRIGHT", 3, -2)
    end
    

    local bindings = self:GetBindingsForItem(itemData.slot)
    if #bindings > 0 then
        cell:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
    end
    
    cell.itemData = itemData
    cell.existingBindings = bindings
    

    WireItemHandlers(cell, itemData, itemInfo)

    return cell
end


function CC:CreateItemListRow(parent, itemData, index)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    
    local containerWidth = self.gridContainer:GetWidth() - 35
    
    local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
    row:SetSize(containerWidth, 28)
    DF.GUI:CreateElementBackdrop(row, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1 },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
    })
    

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(22, 22)
    icon:SetPoint("LEFT", 4, 0)
    
    local itemInfo = itemData.itemInfo
    if itemInfo and itemInfo.icon then
        icon:SetTexture(itemInfo.icon)
    else
        icon:SetTexture(itemData.defaultIcon)
        icon:SetVertexColor(0.5, 0.5, 0.5, 0.8)
    end
    

    local slotText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    slotText:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    slotText:SetText(itemData.slotName)
    slotText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    

    local nameText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    nameText:SetPoint("LEFT", slotText, "RIGHT", 8, 0)
    if itemInfo and itemInfo.name then
        nameText:SetText(itemInfo.name)
        nameText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    else
        nameText:SetText(L["(Empty)"])
        nameText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    end
    

    if itemInfo and itemInfo.hasOnUse then
        local onUseBadge = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        onUseBadge:SetPoint("LEFT", nameText, "RIGHT", 8, 0)
        onUseBadge:SetText("[" .. L["USE"] .. "]")
        onUseBadge:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
    end
    

    local bindings = self:GetBindingsForItem(itemData.slot)
    if #bindings > 0 then
        row:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
    end
    
    row.itemData = itemData
    row.existingBindings = bindings
    
    WireItemHandlers(row, itemData, itemInfo)

    return row
end


function CC:CreateConsumableCell(parent, itemData, index)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    
    local cellWidth = 85
    local cellHeight = 75
    
    local cell = CreateFrame("Button", nil, parent, "BackdropTemplate")
    cell:SetSize(cellWidth, cellHeight)
    DF.GUI:CreateElementBackdrop(cell, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1 },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
    })
    

    local iconSize = 40
    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("TOP", 0, -5)
    
    local itemInfo = itemData.itemInfo
    if itemInfo and itemInfo.icon then
        icon:SetTexture(itemInfo.icon)
    else
        icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
    

    local nameText = cell:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    nameText:SetPoint("TOP", icon, "BOTTOM", 0, -2)
    nameText:SetPoint("BOTTOM", 0, 3)
    nameText:SetWidth(cellWidth - 4)
    nameText:SetJustifyH("CENTER")
    nameText:SetWordWrap(true)
    nameText:SetMaxLines(2)
    
    if itemInfo and itemInfo.name then
        nameText:SetText(itemInfo.name)
    else
        nameText:SetText(L["Loading..."])
    end
    nameText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    

    local count = self:GetItemCount(itemData.itemId)
    if count > 0 then
        local countText = cell:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -2, 2)
        countText:SetText(count)
        countText:SetTextColor(1, 1, 1)
    end
    

    local deleteBtn = CreateFrame("Button", nil, cell)
    deleteBtn:SetSize(14, 14)
    deleteBtn:SetPoint("TOPRIGHT", -2, -2)
    local deleteIcon = deleteBtn:CreateTexture(nil, "OVERLAY")
    deleteIcon:SetPoint("CENTER")
    deleteIcon:SetSize(8, 8)
    deleteIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
    deleteIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    deleteBtn:SetScript("OnEnter", function() deleteIcon:SetVertexColor(1, 0.3, 0.3) end)
    deleteBtn:SetScript("OnLeave", function() deleteIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b) end)
    deleteBtn:SetScript("OnClick", function()
        if itemData.savedIndex and self.db.savedConsumables then
            table.remove(self.db.savedConsumables, itemData.savedIndex)
            self:RefreshSpellGrid(true)
        end
    end)
    

    local bindings = self:GetBindingsForConsumable(itemData.itemId)
    if #bindings > 0 then
        cell:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
    end
    
    cell.itemData = itemData
    cell.existingBindings = bindings
    

    cell:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_ELEMENT.r + 0.08, C_ELEMENT.g + 0.08, C_ELEMENT.b + 0.08, 1)
        
        DF.GUI:ShowGameTooltip(self, {
            itemID        = itemData.itemId,
            fallbackTitle = itemData.name,
            lines         = BindingTooltipLines(self.existingBindings, themeColor,
                L["Left-click to add/edit binding"]),
        })
    end)
    cell:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        if #(self.existingBindings or {}) == 0 then
            self:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
        end
        DF.GUI:HideTooltip()
    end)
    

    cell:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            CC:ShowConsumableKeybindPopup(itemData)
        end
    end)
    
    return cell
end


function CC:CreateConsumableListRow(parent, itemData, index)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    
    local containerWidth = self.gridContainer:GetWidth() - 35
    
    local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
    row:SetSize(containerWidth, 36)
    DF.GUI:CreateElementBackdrop(row, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1 },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
    })
    

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(28, 28)
    icon:SetPoint("LEFT", 4, 0)
    
    local itemInfo = itemData.itemInfo
    if itemInfo and itemInfo.icon then
        icon:SetTexture(itemInfo.icon)
    else
        icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
    

    local nameText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlight")
    nameText:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    if itemInfo and itemInfo.name then
        nameText:SetText(itemInfo.name)
    else
        nameText:SetText(L["Loading..."])
    end
    nameText:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    

    local count = self:GetItemCount(itemData.itemId)
    if count > 0 then
        local countText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        countText:SetPoint("LEFT", nameText, "RIGHT", 8, 0)
        countText:SetText("(" .. count .. ")")
        countText:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    end
    

    local deleteBtn = CreateFrame("Button", nil, row)
    deleteBtn:SetSize(20, 20)
    deleteBtn:SetPoint("RIGHT", -4, 0)
    local deleteIcon = deleteBtn:CreateTexture(nil, "OVERLAY")
    deleteIcon:SetPoint("CENTER")
    deleteIcon:SetSize(10, 10)
    deleteIcon:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\close.png")
    deleteIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    deleteBtn:SetScript("OnEnter", function() deleteIcon:SetVertexColor(1, 0.3, 0.3) end)
    deleteBtn:SetScript("OnLeave", function() deleteIcon:SetVertexColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b) end)
    deleteBtn:SetScript("OnClick", function()
        if itemData.savedIndex and self.db.savedConsumables then
            table.remove(self.db.savedConsumables, itemData.savedIndex)
            self:RefreshSpellGrid(true)
        end
    end)
    

    local bindings = self:GetBindingsForConsumable(itemData.itemId)
    if #bindings > 0 then
        local bindText = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        bindText:SetPoint("RIGHT", deleteBtn, "LEFT", -8, 0)
        bindText:SetText(self:GetBindingDisplayText(bindings[1]))
        bindText:SetTextColor(themeColor.r, themeColor.g, themeColor.b)
    end
    

    row:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
        if itemData.itemId then
            DF.GUI:ShowGameTooltip(self, { itemID = itemData.itemId })
        end
    end)
    row:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
        DF.GUI:HideTooltip()
    end)
    

    row:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            CC:ShowConsumableKeybindPopup(itemData)
        end
    end)
    
    return row
end


function CC:GetBindingsForItem(slotId)
    local bindings = {}
    if not self.db or not self.db.bindings then return bindings end
    
    for _, binding in ipairs(self.db.bindings) do
        if binding.actionType == self.ACTION_TYPES.ITEM and 
           binding.itemType == "slot" and 
           binding.itemSlot == slotId then
            table.insert(bindings, binding)
        end
    end
    return bindings
end


function CC:GetBindingsForConsumable(itemId)
    local bindings = {}
    if not self.db or not self.db.bindings then return bindings end
    
    for _, binding in ipairs(self.db.bindings) do
        if binding.actionType == self.ACTION_TYPES.ITEM and 
           binding.itemType == "consumable" and 
           binding.itemId == itemId then
            table.insert(bindings, binding)
        end
    end
    return bindings
end


function CC:ShowItemKeybindPopup(itemData)
    local itemInfo = itemData.itemInfo
    local displayName = (itemInfo and itemInfo.name) or itemData.slotName
    local displayIcon = (itemInfo and itemInfo.icon) or itemData.defaultIcon
    

    local itemAsSpell = {
        name = displayName,
        icon = displayIcon,
        isItem = true,
        itemType = "slot",
        itemSlot = itemData.slot,
        slotName = itemData.slotName,
    }
    
    if self.db.options.quickBindEnabled then

        self:ShowKeybindPopup(itemAsSpell)
    else

        self:ShowEditBindingPanel(itemAsSpell, nil, nil)
    end
end


function CC:ShowConsumableKeybindPopup(itemData)
    local itemInfo = itemData.itemInfo
    local displayName = (itemInfo and itemInfo.name) or L["Unknown Item"]
    local displayIcon = (itemInfo and itemInfo.icon) or "Interface\\Icons\\INV_Misc_QuestionMark"
    
    local itemAsSpell = {
        name = displayName,
        icon = displayIcon,
        isItem = true,
        itemType = "consumable",
        itemId = itemData.itemId,
    }
    
    if self.db.options.quickBindEnabled then

        self:ShowKeybindPopup(itemAsSpell)
    else

        self:ShowEditBindingPanel(itemAsSpell, nil, nil)
    end
end


function CC:CreateMacroCell(parent, macroData, index)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    
    local cellWidth = 85
    local cellHeight = 75
    
    local cell = CreateFrame("Button", nil, parent, "BackdropTemplate")
    cell:SetSize(cellWidth, cellHeight)
    DF.GUI:CreateElementBackdrop(cell, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1 },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
    })
    cell:RegisterForClicks("AnyDown")
    

    local iconToUse = nil
    if macroData.body then
        iconToUse = CC:GetIconFromMacroBody(macroData.body)
    end
    if not iconToUse and macroData.icon and type(macroData.icon) == "number" and macroData.icon > 0 then
        iconToUse = macroData.icon
    end
    

    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetSize(40, 40)
    icon:SetPoint("TOP", 0, -5)
    if iconToUse then
        icon:SetTexture(iconToUse)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    

    local sourceBadge = cell:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    sourceBadge:SetPoint("TOPRIGHT", -3, -3)
    if macroData.source == "global_import" then
        sourceBadge:SetText(L["[Gen]"])
        sourceBadge:SetTextColor(0.6, 0.8, 1)
    elseif macroData.source == "char_import" then
        sourceBadge:SetText(L["[Char]"])
        sourceBadge:SetTextColor(0.8, 0.6, 1)
    else
        sourceBadge:SetText(L["[Cus]"])
        sourceBadge:SetTextColor(1, 0.9, 0.4)
    end
    

    if macroData.source == "global_import" or macroData.source == "char_import" then
        if CC:IsMacroOutOfSync(macroData.id) then
            local syncIcon = cell:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
            syncIcon:SetPoint("TOPLEFT", 3, -3)
            syncIcon:SetText("!")
            syncIcon:SetTextColor(1, 0.8, 0)
        end
    end
    

    local name = cell:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    name:SetPoint("TOP", icon, "BOTTOM", 0, -2)
    name:SetPoint("BOTTOM", 0, 3)
    name:SetWidth(cellWidth - 4)
    name:SetText(macroData.name)
    name:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    name:SetWordWrap(true)
    name:SetMaxLines(2)
    

    local bindings = CC:GetBindingsForMacro(macroData.id)
    if #bindings > 0 then
        cell:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 0.8)
    end
    
    cell.macroData = macroData
    cell.existingBindings = bindings
    

    cell:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_ELEMENT.r + 0.08, C_ELEMENT.g + 0.08, C_ELEMENT.b + 0.08, 1)
        
        DF.GUI:ShowTooltip(self, {
            title = macroData.name,
            lines = MacroTooltipLines(macroData, self.existingBindings, themeColor),
        })
    end)

    cell:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        DF.GUI:HideTooltip()
    end)
    
    cell:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then

            CC:ShowKeybindPopupForMacro(macroData)
        elseif button == "RightButton" then

            CC:ShowMacroEditorDialog(macroData)
        end
    end)
    
    return cell
end


function CC:CreateMacroListRow(parent, macroData, index)
    local themeColor = DF.GUI and DF.GUI.GetThemeColor and DF.GUI.GetThemeColor() or CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    
    local containerWidth = self.gridContainer:GetWidth() - 35
    local rowHeight = 28
    
    local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
    row:SetSize(containerWidth, rowHeight)
    DF.GUI:CreateElementBackdrop(row, {
        bgColor     = { C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1 },
        borderColor = { C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5 },
    })
    row:RegisterForClicks("AnyDown")
    

    local iconToUse = nil
    if macroData.body then
        iconToUse = CC:GetIconFromMacroBody(macroData.body)
    end
    if not iconToUse and macroData.icon and type(macroData.icon) == "number" and macroData.icon > 0 then
        iconToUse = macroData.icon
    end
    

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(22, 22)
    icon:SetPoint("LEFT", 4, 0)
    if iconToUse then
        icon:SetTexture(iconToUse)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    

    local sourceBadge = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    sourceBadge:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    if macroData.source == "global_import" then
        sourceBadge:SetText(L["[Gen]"])
        sourceBadge:SetTextColor(0.6, 0.8, 1)
    elseif macroData.source == "char_import" then
        sourceBadge:SetText(L["[Char]"])
        sourceBadge:SetTextColor(0.8, 0.6, 1)
    else
        sourceBadge:SetText(L["[Cus]"])
        sourceBadge:SetTextColor(1, 0.9, 0.4)
    end
    

    local name = row:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    name:SetPoint("LEFT", sourceBadge, "RIGHT", 6, 0)
    name:SetText(macroData.name)
    name:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    

    local bindings = CC:GetBindingsForMacro(macroData.id)
    if #bindings > 0 then
        row:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 0.8)
    end
    
    row.macroData = macroData
    row.existingBindings = bindings
    

    if (macroData.source == "global_import" or macroData.source == "char_import") and CC:IsMacroOutOfSync(macroData.id) then
        local syncIcon = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        syncIcon:SetPoint("RIGHT", -8, 0)
        syncIcon:SetText("!")
        syncIcon:SetTextColor(1, 0.8, 0)
    end
    

    row:SetScript("OnEnter", function(self)
        self:SetBackdropColor(C_ELEMENT.r + 0.08, C_ELEMENT.g + 0.08, C_ELEMENT.b + 0.08, 1)
        
        DF.GUI:ShowTooltip(self, {
            title = macroData.name,
            lines = MacroTooltipLines(macroData, self.existingBindings, themeColor),
        })
    end)

    row:SetScript("OnLeave", function(self)
        self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 1)
        DF.GUI:HideTooltip()
    end)
    
    row:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            CC:ShowKeybindPopupForMacro(macroData)
        elseif button == "RightButton" then
            CC:ShowMacroEditorDialog(macroData)
        end
    end)
    
    return row
end


function CC:ShowKeybindPopupForMacro(macroData)
    if not macroData then return end
    
    local macroInfo = {
        name = macroData.name,
        icon = macroData.icon or "Interface\\Icons\\INV_Misc_QuestionMark",
        isMacro = true,
        macroId = macroData.id,
    }
    
    if self.db.options.quickBindEnabled then

        self.pendingMacroBinding = macroData
        self:ShowKeybindPopup(macroInfo)
    else

        self:ShowEditBindingPanel(macroInfo, nil, nil)
    end
end


function CC:CreateSpellListRow(parent, spellData, index, isSpecialAction, actionType)
    local themeColor = CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local C_TEXT_DIM = DF.GUI.Colors.textDim
    local specialColor = {r = 0.6, g = 0.6, b = 0.9}
    
    local containerWidth = self.gridContainer:GetWidth() - 35
    local rowHeight = 28
    
    local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
    row:SetSize(containerWidth, rowHeight)
    DF.GUI:CreateElementBackdrop(row, {
    })
    
    if isSpecialAction then
        row:SetBackdropColor(specialColor.r * 0.15, specialColor.g * 0.15, specialColor.b * 0.15, 0.8)
        row:SetBackdropBorderColor(specialColor.r * 0.5, specialColor.g * 0.5, specialColor.b * 0.5, 0.8)
    else
        row:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.8)
        row:SetBackdropBorderColor(C_BORDER.r, C_BORDER.g, C_BORDER.b, 0.5)
    end
    row:RegisterForClicks("AnyDown")
    

    local displayName, displayIcon, displaySpellId
    if not isSpecialAction and spellData.spellId then

        displayName, displayIcon, displaySpellId = GetSpellDisplayInfo(spellData.spellId, spellData.name)
        

        if spellData.displayName then
            displayName = spellData.displayName
        end
        if spellData.icon then
            displayIcon = spellData.icon
        end
    else
        displayName = spellData.name
        displayIcon = spellData.icon
        displaySpellId = spellData.spellId
    end
    

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("LEFT", 6, 0)
    icon:SetSize(22, 22)
    icon:SetTexture(displayIcon or spellData.icon)
    if not isSpecialAction then
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    

    local name = row:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    name:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    name:SetText(CC:FormatSpellRankLabel(displayName or spellData.name, spellData.rank))
    if isSpecialAction then
        name:SetTextColor(specialColor.r, specialColor.g, specialColor.b)
    else
        name:SetTextColor(C_TEXT.r, C_TEXT.g, C_TEXT.b)
    end
    


    local existingBindings
    if isSpecialAction then
        existingBindings = CC:GetBindingsForAction(actionType)
    else
        existingBindings = CC:GetBindingsForSpell(spellData.name, displaySpellId, spellData)
    end
    
    if #existingBindings > 0 then
        if isSpecialAction then
            row:SetBackdropBorderColor(specialColor.r, specialColor.g, specialColor.b, 1)
        else
            row:SetBackdropBorderColor(themeColor.r, themeColor.g, themeColor.b, 1)
        end
    end
    
    row.spellData = spellData
    row.existingBindings = existingBindings
    row.isSpecialAction = isSpecialAction
    row.actionType = actionType
    row.displaySpellId = displaySpellId
    

    row:SetScript("OnEnter", function(self)
        if isSpecialAction then
            self:SetBackdropColor(specialColor.r * 0.25, specialColor.g * 0.25, specialColor.b * 0.25, 1)
        else
            self:SetBackdropColor(themeColor.r * 0.3, themeColor.g * 0.3, themeColor.b * 0.3, 1)
        end
        



        local lines = BindingTooltipLines(self.existingBindings,
            isSpecialAction and specialColor or themeColor,
            L["Left-click to add/edit binding"])
        if isSpecialAction then
            DF.GUI:ShowTooltip(self, { title = spellData.name, lines = lines })
        else
            DF.GUI:ShowGameTooltip(self, {
                spellID       = self.displaySpellId or spellData.spellId,
                fallbackTitle = spellData.name,
                lines         = lines,
            })
        end
    end)
    
    row:SetScript("OnLeave", function(self)
        if isSpecialAction then
            self:SetBackdropColor(specialColor.r * 0.15, specialColor.g * 0.15, specialColor.b * 0.15, 0.8)
        else
            self:SetBackdropColor(C_ELEMENT.r, C_ELEMENT.g, C_ELEMENT.b, 0.8)
        end
        DF.GUI:HideTooltip()
    end)
    

    row:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            local info
            if isSpecialAction then
                info = {
                    actionType = actionType,
                    name = spellData.name,
                    icon = spellData.icon,
                }
            else
                info = {
                    spellName = spellData.name,
                    spellId = spellData.spellId,
                    name = spellData.name,
                    icon = spellData.icon,
                    rank = spellData.rank,
                    lowRank = spellData.lowRank,
                }
            end
            
            if CC.db.options.quickBindEnabled then

                CC:ShowKeybindPopup(info)
            else

                CC:ShowEditBindingPanel(info, nil, nil)
            end
        end
    end)
    
    return row
end

function CC:CreateSpecialActionCell(parent, actionType, label, iconPath)
    local themeColor = CC.ACCENT
    local C_ELEMENT = DF.GUI.Colors.element
    local C_BORDER = DF.GUI.Colors.border
    local C_TEXT = DF.GUI.Colors.text
    local specialColor = {r = 0.6, g = 0.6, b = 0.9}
    
    local cellWidth = 85
    local cellHeight = 75
    
    local cell = CreateFrame("Button", nil, parent, "BackdropTemplate")
    cell:SetSize(cellWidth, cellHeight)
    DF.GUI:CreateElementBackdrop(cell, {
        bgColor     = { specialColor.r * 0.15, specialColor.g * 0.15, specialColor.b * 0.15, 0.8 },
        borderColor = { specialColor.r * 0.5, specialColor.g * 0.5, specialColor.b * 0.5, 0.8 },
    })
    cell:RegisterForClicks("AnyDown")
    

    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOP", 0, -5)
    icon:SetSize(40, 40)
    icon:SetTexture(iconPath)
    

    local name = cell:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    name:SetPoint("TOP", icon, "BOTTOM", 0, -2)
    name:SetPoint("BOTTOM", 0, 3)
    name:SetWidth(cellWidth - 4)
    name:SetText(label)
    name:SetTextColor(specialColor.r, specialColor.g, specialColor.b)
    name:SetWordWrap(true)
    name:SetMaxLines(2)
    

    local existingBindings = {}
    for i, binding in ipairs(self.db.bindings) do
        if binding.actionType == actionType then
            table.insert(existingBindings, binding)
        end
    end
    
    if #existingBindings > 0 then
        cell:SetBackdropBorderColor(specialColor.r, specialColor.g, specialColor.b, 1)
    end
    
    cell.actionType = actionType
    cell.existingBindings = existingBindings
    

    cell:SetScript("OnEnter", function(self)
        self:SetBackdropColor(specialColor.r * 0.4, specialColor.g * 0.4, specialColor.b * 0.4, 1)
        
        DF.GUI:ShowTooltip(self, {
            title = label,
            lines = BindingTooltipLines(self.existingBindings, specialColor,
                L["Left-click to add/edit binding"]),
        })
    end)
    
    cell:SetScript("OnLeave", function(self)
        self:SetBackdropColor(specialColor.r * 0.15, specialColor.g * 0.15, specialColor.b * 0.15, 0.8)
        DF.GUI:HideTooltip()
    end)
    

    cell:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            local actionInfo = {
                actionType = actionType,
                name = label,
                icon = iconPath,
            }
            
            if CC.db.options.quickBindEnabled then

                CC:ShowKeybindPopup(actionInfo)
            else

                CC:ShowEditBindingPanel(actionInfo, nil, nil)
            end
        end
    end)
    
    return cell
end








SlashCmdList["DFCCSPELLS"] = function(msg)
    if msg == "raw" then

        DF:Say("Raw spellbook dump:")
        local bookType = Enum.SpellBookSpellBank.Player
        local numTabs = C_SpellBook.GetNumSpellBookSkillLines()
        

        local typeNames = {
            [Enum.SpellBookItemType.Spell] = "Spell",
            [Enum.SpellBookItemType.FutureSpell] = "FutureSpell",
            [Enum.SpellBookItemType.PetAction] = "PetAction",
            [Enum.SpellBookItemType.Flyout] = "Flyout",
        }
        
        for tabIndex = 1, numTabs do
            local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(tabIndex)
            if skillLineInfo and not skillLineInfo.shouldHide then
                local offset = skillLineInfo.itemIndexOffset
                local numSlots = skillLineInfo.numSpellBookItems
                local tabName = skillLineInfo.name or "Unknown"
                
                print("|cff00ff00Tab: " .. tabName .. "|r (" .. numSlots .. " slots)")
                
                for i = 1, numSlots do
                    local slotIndex = offset + i
                    local spellBookItemInfo = C_SpellBook.GetSpellBookItemInfo(slotIndex, bookType)
                    
                    if spellBookItemInfo then
                        local itemType = spellBookItemInfo.itemType
                        local spellId = spellBookItemInfo.spellID
                        local typeName = typeNames[itemType] or ("Unknown:" .. tostring(itemType))
                        local isPassive = C_SpellBook.IsSpellBookItemPassive(slotIndex, bookType)
                        local isKnown = spellId and C_SpellBook.IsSpellInSpellBook and 
                            C_SpellBook.IsSpellInSpellBook(spellId, bookType, true)
                        
                        local spellName = "?"
                        if spellId then
                            local spellInfo = C_Spell.GetSpellInfo(spellId)
                            if spellInfo then
                                spellName = spellInfo.name
                            end
                        end
                        
                        local flags = ""
                        if isPassive then flags = flags .. " [Passive]" end
                        if not isKnown then flags = flags .. " [NotKnown]" end
                        
                        print("  " .. typeName .. ": " .. spellName .. " (ID:" .. (spellId or "nil") .. ")" .. flags)
                    end
                end
            end
        end
    elseif msg == "types" then

        DF:Say("Spell counts by type:")
        local bookType = Enum.SpellBookSpellBank.Player
        local numTabs = C_SpellBook.GetNumSpellBookSkillLines()
        local typeCounts = {}
        local notKnownCount = 0
        local passiveCount = 0
        
        for tabIndex = 1, numTabs do
            local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(tabIndex)
            if skillLineInfo and not skillLineInfo.shouldHide then
                local offset = skillLineInfo.itemIndexOffset
                local numSlots = skillLineInfo.numSpellBookItems
                
                for i = 1, numSlots do
                    local slotIndex = offset + i
                    local spellBookItemInfo = C_SpellBook.GetSpellBookItemInfo(slotIndex, bookType)
                    
                    if spellBookItemInfo then
                        local itemType = spellBookItemInfo.itemType
                        typeCounts[itemType] = (typeCounts[itemType] or 0) + 1
                        
                        local spellId = spellBookItemInfo.spellID
                        if spellId and C_SpellBook.IsSpellInSpellBook and 
                            not C_SpellBook.IsSpellInSpellBook(spellId, bookType, true) then
                            notKnownCount = notKnownCount + 1
                        end
                        if C_SpellBook.IsSpellBookItemPassive(slotIndex, bookType) then
                            passiveCount = passiveCount + 1
                        end
                    end
                end
            end
        end
        
        local typeNames = {
            [Enum.SpellBookItemType.Spell] = "Spell",
            [Enum.SpellBookItemType.FutureSpell] = "FutureSpell", 
            [Enum.SpellBookItemType.PetAction] = "PetAction",
            [Enum.SpellBookItemType.Flyout] = "Flyout",
        }
        
        for itemType, count in pairs(typeCounts) do
            local name = typeNames[itemType] or ("Unknown:" .. tostring(itemType))
            print("  " .. name .. ": " .. count)
        end
        print("  Passive: " .. passiveCount)
        print("  NotKnown: " .. notKnownCount)
        
    elseif msg == "list" then
        local spells = CC:GetAllPlayerSpells()
        local byCategory = {}
        for _, spell in ipairs(spells) do
            local cat = spell.tabName or "Unknown"
            if not byCategory[cat] then
                byCategory[cat] = {}
            end
            table.insert(byCategory[cat], spell.name)
        end
        
        for cat, names in pairs(byCategory) do
            print("|cff00ff00" .. cat .. ":|r " .. #names .. " spells")
            for _, name in ipairs(names) do
                print("  - " .. name)
            end
        end
    else
        local spells = CC:GetAllPlayerSpells()
        DF:Out("Click-Casting", #spells .. " spells found")
        print("Commands:")
        print("  |cff00ff00/dfccspells list|r - Show included spells by category")
        print("  |cff00ff00/dfccspells types|r - Show counts by spell type")
        print("  |cff00ff00/dfccspells raw|r - Dump all spellbook entries with types")
    end
end


