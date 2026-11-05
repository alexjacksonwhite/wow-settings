





local DF = DandersFrames
local L = DF.L
local GUI = DF.GUI
local S = DF.AuraDesigner._uiState
local P = DF.AuraDesigner._priv

local ipairs = ipairs
local wipe = wipe

local C_TEXT_DIM = GUI.Colors.textDim



local CreateSpecDropdown       = P.CreateSpecDropdown
local SetMainTab               = P.SetMainTab
local UpdateSpecDropdownState  = P.UpdateSpecDropdownState
local mainTabButtons           = P.mainTabButtons


local BUFFTAB_H = 30

local LABEL_GAP  = 8














local function PoolDefs()
    local defs = {
        { key = "my",      label = L["My Buffs"], tooltip = {
            L["Buffs from your own class, and only when you cast them."],
            L["Set up separately for each specialization."],
        } },
        { key = "debuffs", label = L["Debuffs"], tooltip = {
            L["Groups of debuffs picked by category — boss, crowd control, dispellable and so on — rather than one spell at a time."],
            L["Shared across all your specializations."],
        } },
        { key = "other",   label = L["Any Buff"], tooltip = {
            L["Any buff in the spell database, from any caster — including your own."],
            L["Turn on Others Only for an effect to ignore your own casts."],
            L["Shared across all your specializations."],
        } },
    }





    if DF.IsPIHelperAvailable and DF.IsPIHelperAvailable() then






        defs[#defs + 1] = { key = "pihelper", label = L["PI Helper"],
            tooltipTitle = L["Power Infusion Helper"], tooltip = {
            L["Who is worth casting Power Infusion on, and how that shows on the frame."],
            L["Set up its Triggers, then add effects the same way as any other pool."],
            L["Shared across all your specializations."],
        } }
    end
    return defs
end

S.BuildPoolStrip = function(buffTabBar)
    local MAIN_TAB_DEFS = PoolDefs()
    wipe(mainTabButtons)
    local prevMainBtn
    for _, def in ipairs(MAIN_TAB_DEFS) do
        local btn = CreateFrame("Button", nil, buffTabBar, "BackdropTemplate")
        GUI:StyleButton(btn, { height = BUFFTAB_H - 4, text = def.label, font = "DFFontHighlight" })
        btn.Text:ClearAllPoints()
        btn.Text:SetPoint("CENTER", 0, 0)



        if prevMainBtn then
            btn:SetPoint("LEFT", prevMainBtn, "RIGHT", 4, 0)
        else
            btn:SetPoint("LEFT", buffTabBar, "LEFT", 0, 0)
        end
        local capturedKey = def.key
        btn:SetScript("OnClick", function() SetMainTab(capturedKey) end)




        local tipTitle, tipLines = def.tooltipTitle or def.label, def.tooltip
        btn:HookScript("OnEnter", function(self)
            GUI:ShowTooltip(self, { title = tipTitle, lines = tipLines })
        end)
        btn:HookScript("OnLeave", function() GUI:HideTooltip() end)
        btn:SetActive(S.activeBuffTab == def.key)
        mainTabButtons[def.key] = btn
        prevMainBtn = btn
    end






    local nTabs = #MAIN_TAB_DEFS
    buffTabBar:SetScript("OnSizeChanged", function(self, w)
        if not w or w < 10 then return end
        local tabW = (w - (nTabs - 1) * 4) / nTabs
        for i = 1, nTabs do
            local b = mainTabButtons[MAIN_TAB_DEFS[i].key]
            if b then b:SetWidth(tabW) end
        end
    end)
    local w0 = buffTabBar:GetWidth()
    if w0 and w0 > 10 then
        local tabW = (w0 - (nTabs - 1) * 4) / nTabs
        for i = 1, nTabs do
            local b = mainTabButtons[MAIN_TAB_DEFS[i].key]
            if b then b:SetWidth(tabW) end
        end
    end
end










S.BuildSpecPicker = function(host)
    local specLabel = host:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    specLabel:SetText(L["Spec:"])
    specLabel:SetTextColor(C_TEXT_DIM.r, C_TEXT_DIM.g, C_TEXT_DIM.b)
    specLabel:SetPoint("LEFT", host, "LEFT", 2, 0)

    S.specDropdown, S.specDropdownUpdate = CreateSpecDropdown(host)
    S.specDropdown:SetHeight(22)




    S.specDropdown:SetPoint("LEFT", specLabel, "RIGHT", LABEL_GAP, 0)
    S.specDropdown:SetPoint("RIGHT", host, "RIGHT", -2, 0)
    UpdateSpecDropdownState()
end
