





local DF = DandersFrames









local pairs, ipairs, type = pairs, ipairs, type
local format = string.format
local tinsert = table.insert
local tsort = table.sort
local mmax = math.max
local mfloor = math.floor

local mceil = math.ceil
local CreateFrame = CreateFrame
local C_Timer = C_Timer
local GetBuildInfo = GetBuildInfo
local RAID_CLASS_COLORS = RAID_CLASS_COLORS

local L = DF.L

local FALLBACK_ICON = 134400

local function Trim(s)
    return (s or ""):match("^%s*(.-)%s*$")
end











local function SpellRowStillShows(row, spellID)
    return row._spellID == spellID and not row._raw
end









local function PromptFilterName(message, default, acceptLabel, callback)
    DF.GUI:PromptName({
        title       = L["Filter Name"],
        message     = message,
        default     = default,
        acceptLabel = acceptLabel,
        onAccept    = callback,
    })
end

local function ConfirmDeleteFilter(displayName, onAccept)
    DF:ShowPopupAlert({
        title   = L["Delete Filter"],
        message = format(L["Delete filter \"%s\"? It will also be removed from every profile that uses it."], displayName),
        buttons = {
            { label = L["Delete"], onClick = onAccept },
            { label = L["Cancel"] },
        },
    })
end





local function FilterStringError(errKey)
    if errKey == "profile" then
        return L["That's a profile string. Import it from the Profiles page instead."]
    elseif errKey == "clickcasting" then
        return L["That's a click casting string. Import it from the Click Casting page instead."]
    elseif errKey == "wizard" then
        return L["That's a setup wizard string, not a filter."]
    elseif errKey == "newer" then
        return L["This filter was exported by a newer version of DandersFrames."]
    elseif errKey == "tooLarge" then
        return L["That filter string is too large."]
    elseif errKey == "corrupt" then
        return L["That filter string is corrupt or incomplete."]
    end


    return L["That doesn't look like a filter string."]
end






local function ChainPopup(fn)
    C_Timer.After(0, fn)
end
















local SelectFilter





local function ShowImported(id, outside)
    if SelectFilter then
        SelectFilter("custom", id)
        if not outside then return end
    end
    local R = DF.FilterRegistry
    local f = R and id and R:GetCustomFilter(id)
    DF:Say(format(L["Filter imported: %s. Find it in the Filter Designer."], (f and f.name) or tostring(id)))
end

local function ImportNamed(def, outside)
    local R = DF.FilterRegistry
    if not R then return end
    if not R:IsCustomFilterNameTaken(def.name) then
        ShowImported(R:ImportFilterPayload(def), outside)
        return
    end
    ChainPopup(function()
        PromptFilterName(
            L["You already have a filter with that name. Name the imported filter:"],
            R:SuggestUniqueFilterName(def.name),
            L["Import"],
            function(text)
                text = Trim(text or "")
                if text == "" then return end
                def.name = text
                ShowImported(R:ImportFilterPayload(def), outside)
            end)
    end)
end

local function ShowFilterStringError(title, errKey)
    local message = FilterStringError(errKey)
    ChainPopup(function()
        DF:ShowPopupAlert({
            title   = title,
            tone    = "danger",
            message = message,
            buttons = { { label = L["OK"] } },
        })
    end)
end








function DF.ImportFilterString(text, outside)
    local R = DF.FilterRegistry
    if not R or not text or Trim(text) == "" then return false end
    local def, err = R:DecodeFilterString(text)
    if not def then
        ShowFilterStringError(L["Import Filter"], err)
        return false
    end



    local match = R:FindContentMatch(def)
    if not match then



        ImportNamed(def, outside)
        return true
    end



    local existing = R:GetCustomFilter(match)
    local message = format(
        L["You already have a filter with these spells: \"%s\". Import a separate copy anyway?"],
        (existing and existing.name) or match)
    ChainPopup(function()
        DF:ShowPopupAlert({
            title   = L["Import Filter"],
            message = message,
            buttons = {
                { label = L["Import as Copy"], onClick = function()
                    ImportNamed(def, outside)
                end },
                { label = L["Use Existing"], onClick = function()
                    if SelectFilter then SelectFilter("custom", match) end
                end },
                { label = L["Cancel"] },
            },
        })
    end)
    return true
end








local function ScrubDeletedFilter(cfId)
    local sv = DandersFramesDB_v2
    local profiles = sv and sv.profiles
    if type(profiles) ~= "table" then return end






    local ParseRef = DF.ParseADFilterRef
    if not ParseRef then
        if DF:DebugActive("FILTER") then
            DF:DebugWarn("FILTER", "ScrubDeletedFilter: DF:ParseADFilterRef unavailable -- @custom: references in AD effect keys, triggers and conditions were NOT scrubbed for '%s'", tostring(cfId))
        end
    end



    local function scrubGroupArray(groups)
        for _, g in ipairs(groups) do
            if type(g) == "table" then
                local sel = g.filterSelection
                if type(sel) == "table" and type(sel.customs) == "table" then
                    sel.customs[cfId] = nil
                end
            end
        end
    end


    local function scrubLayoutGroups(lg)
        if type(lg) ~= "table" then return end
        if lg[1] ~= nil then scrubGroupArray(lg) end
        for k, v in pairs(lg) do
            if type(k) == "string" and type(v) == "table" then
                scrubGroupArray(v)
            end
        end
    end











    local function scrubRefList(list)
        if not ParseRef or type(list) ~= "table" then return end
        for i = #list, 1, -1 do
            local kind, key = DF:ParseADFilterRef(list[i])
            if kind == "custom" and key == cfId then table.remove(list, i) end
        end
    end
    local function scrubAuraCfg(auraCfg)
        if type(auraCfg) ~= "table" then return end
        for _, typeCfg in pairs(auraCfg) do
            if type(typeCfg) == "table" then
                scrubRefList(typeCfg.triggers)
                local conds = typeCfg.conditions
                if type(conds) == "table" and type(conds.groups) == "table" then
                    for _, grp in pairs(conds.groups) do
                        if type(grp) == "table" then scrubRefList(grp.triggers) end
                    end
                end
            end
        end
    end
    local function scrubAuraStore(store)
        if not ParseRef or type(store) ~= "table" then return end
        for auraName, auraCfg in pairs(store) do
            scrubAuraCfg(auraCfg)


            local kind, key = DF:ParseADFilterRef(auraName)
            if kind == "custom" and key == cfId then store[auraName] = nil end
        end
    end
    local function scrubADConfig(cfg)
        if type(cfg) == "table" then
            scrubLayoutGroups(cfg.layoutGroups)


            if type(cfg.otherLayoutGroups) == "table" then
                scrubGroupArray(cfg.otherLayoutGroups)
            end


            local auras = cfg.auras
            if type(auras) == "table" then
                local flat = false
                for _, v in pairs(auras) do
                    if type(v) == "table" and (v.priority ~= nil or v.indicators ~= nil or v.border ~= nil) then
                        flat = true
                    end
                    break
                end
                if flat then
                    scrubAuraStore(auras)
                else
                    for _, specAuras in pairs(auras) do scrubAuraStore(specAuras) end
                end
            end
            scrubAuraStore(cfg.otherAuras)
        end
    end







    local function scrubSelection(sel)
        if type(sel) == "table" and type(sel.customs) == "table" then
            sel.customs[cfId] = nil
        end
    end
    local function scrubAutoLayouts(autoDb)
        if type(autoDb) ~= "table" then return end
        local function scrubLayout(layout)
            local ov = type(layout) == "table" and layout.overrides
            if type(ov) == "table" then
                scrubSelection(ov.buffFilterSelection)
                scrubSelection(ov.defensiveFilterSelection)









                scrubADConfig(ov.auraDesigner)
            end
        end
        for _, ct in pairs(autoDb) do
            if type(ct) == "table" then
                if type(ct.profiles) == "table" then
                    for _, layout in pairs(ct.profiles) do scrubLayout(layout) end
                end
                scrubLayout(ct.profile)
            end
        end
    end

    for _, profile in pairs(profiles) do
        if type(profile) == "table" then
            for i = 1, 2 do
                local mode = (i == 1) and profile.party or profile.raid
                if type(mode) == "table" then
                    scrubSelection(mode.buffFilterSelection)
                    scrubSelection(mode.defensiveFilterSelection)

                    scrubADConfig(mode.auraDesigner)
                end
            end

            if type(profile.auraDesignerPresets) == "table" then
                for _, preset in pairs(profile.auraDesignerPresets) do
                    scrubADConfig(preset)
                end
            end
            scrubAutoLayouts(profile.raidAutoProfiles)
        end
    end




    local live = DF.raidOverrides
    if type(live) == "table" then
        scrubSelection(live.buffFilterSelection)
        scrubSelection(live.defensiveFilterSelection)
    end
end





function DF.BuildFilterDesignerPage(guiRef, pageRef, dbRef, Add, AddSpace)




    if pageRef._filterDesignerBuilt then
        local p = pageRef.child
        p.ThemeListeners = p.ThemeListeners or {}
        table.insert(p.ThemeListeners, pageRef._fdThemeListener)
        if pageRef._fdSpacer and pageRef.children then
            pageRef._fdSpacer:SetParent(p)
            table.insert(pageRef.children, pageRef._fdSpacer)
        end



        if pageRef._fdResolvePanelHeight then pageRef._fdResolvePanelHeight() end
        if pageRef._fdRefreshAll then pageRef._fdRefreshAll() end
        return
    end
    pageRef._filterDesignerBuilt = true

    local GUI = guiRef
    local parent = pageRef.child
    local R = DF.FilterRegistry



    local CLASS_ORDER = R.PickerClassOrder
    local ClassDisplayName = R.ClassDisplayName
    local ApplyNameColor = R.ApplyClassNameColor
    local ShowSpellTooltip = R.ShowSpellTooltip

















    local CHIP_H = 22
    local CHIP_ROW_H = CHIP_H + 10






















    local TOP_INSET = 0
    local BELOW_PANELS_H = 44
    local PANEL_CHROME_H = 22 + TOP_INSET + CHIP_ROW_H
    local PANEL_H_MIN = 320





    local PANEL_H_FRACTION = 0.90
    local PANEL_H = 490


    local LEFT_W = 270
    local LEFT_ROW_H = 24


    local ACCENT_X, ACCENT_W = 2, 3












    local C = GUI.Colors
    local ROW_REST_R,  ROW_REST_G,  ROW_REST_B  = C.background.r, C.background.g, C.background.b
    local ROW_HOVER_R, ROW_HOVER_G, ROW_HOVER_B = C.hover.r, C.hover.g, C.hover.b
    local ROW_REST_A, ROW_HOVER_A = 0.6, 1



























    local ROW_CTRL_BORDER = 0.40


    local function ShadeControl(btn, r, g, b, a)


        if btn and not btn.dfDisabled then btn:SetBackdropBorderColor(r, g, b, a) end
    end
    local function ShadeRowControls(row, hovered)
        local r, g, b, a
        if hovered then
            r, g, b, a = ROW_CTRL_BORDER, ROW_CTRL_BORDER, ROW_CTRL_BORDER, 1
        else
            r, g, b, a = C.border.r, C.border.g, C.border.b, 0.5
        end
        ShadeControl(row.remove, r, g, b, a)
    end
    local SECTION_H = 26
    local SPELL_ROW_H = 26
    local CLASS_HEADER_H = 22


    local STATUS_ROW_H = 18



    local EYEBROW_H = 13
    local HEADER_H = 92 + STATUS_ROW_H + EYEBROW_H




    local selKind = "preset"
    local selKey = R.Categories[1] and R.Categories[1].key
    local searchText = ""





    local expandedRecords = {}

    local RefreshLeft, RefreshRight, RefreshAll, UpdateActionStates, OpenPicker




    local function DirectFilterChangedProxy()
        if DF.RebuildDirectFilterStrings then
            DF:RebuildDirectFilterStrings()
        end
        if DF.InvalidateAuraLayout then
            DF:InvalidateAuraLayout()
        end
    end
















    local SELECTABLE_KIND = { preset = true, custom = true }











    local function ModeDB()
        return DF.db and DF.db[GUI.SelectedMode or "party"]
    end



    local function BuffSelection()
        local mdb = ModeDB()
        if not mdb then return nil end
        mdb.buffFilterSelection = mdb.buffFilterSelection or {}
        local sel = mdb.buffFilterSelection
        sel.presets = sel.presets or {}
        sel.customs = sel.customs or {}
        return sel
    end




    local function GetFlag(key)
        local mdb = ModeDB()
        return (mdb and mdb[key]) and true or false
    end



    local function SortedCustomIDs()
        local ids = {}
        for cfId in pairs(R:ReadStore().customFilters) do
            ids[#ids + 1] = cfId
        end
        tsort(ids, function(a, b)
            local fa, fb = R:GetCustomFilter(a), R:GetCustomFilter(b)
            local na, nb = (fa and fa.name or ""), (fb and fb.name or "")
            if na ~= nb then return na < nb end
            return a < b
        end)
        return ids
    end







    local function CurrentDisplayName()
        if selKind == "preset" then
            for _, cat in ipairs(R.Categories) do
                if cat.key == selKey then return L[cat.name] end
            end
            return selKey and tostring(selKey) or ""
        end
        local f = R:GetCustomFilter(selKey)
        return f and (f.name or tostring(selKey)) or ""
    end










    local function fdBannerLink(text, pageId)
        local tc = (GUI.GetThemeColor and GUI.GetThemeColor()) or { r = 1, g = 0.82, b = 0 }
        local col = string.format("|cFF%02X%02X%02X",
            math.floor((tc.r or 1) * 255), math.floor((tc.g or 1) * 255), math.floor((tc.b or 1) * 255))
        return col .. "|HdfPage:" .. pageId .. "|h" .. text .. "|h|r"
    end




















    local BANNER_LINK_SECTION = {
        auras_buffs         = L["Buff Filters"],
        auras_debuffs       = L["Debuff Filters"],
        auras_defensiveicon = L["Defensive Filters"],
    }
    local function fdBannerLinkClick(pageId)




        if not (GUI.Pages and GUI.Pages[pageId]) then
            if DF:DebugActive("GUI") then
                DF:DebugWarn("GUI", "Filter Designer banner link points at unregistered page '%s'", tostring(pageId))
            end
            return
        end
        local section = BANNER_LINK_SECTION[pageId]
        if section and GUI.LinkToSetting then
            GUI:LinkToSetting({
                page    = pageId,
                section = section,
                flash   = { fill = false, border = true },
            })
        elseif GUI.SelectTab then
            GUI.SelectTab(pageId)
        end
    end



























































    local EMPH_BUFF   = "ff7be08c"
    local EMPH_DEBUFF = "ffff6247"












    local function fdEmph(text, hex)
        return (text:gsub("%S+", function(w) return "|c" .. hex .. w .. "|r" end))
    end
    local BUFF_BANNER = format(
        L["This page designs %s — lists of the buffs you want to see. Change what is in our built-in ones, or build your own. Then pick the ones you want on the %s, the %s, or in %s. %s are Blizzard's — they can't be edited, and you pick those on the %s page."],
        fdEmph(L["Buff Filters"], EMPH_BUFF),
        fdBannerLink(L["Buff Bar"], "auras_buffs"),
        fdBannerLink(L["Defensive Icon"], "auras_defensiveicon"),
        fdBannerLink(L["Aura Designer"], "auras_auradesigner"),
        fdEmph(L["Debuff Filters"], EMPH_DEBUFF),
        fdBannerLink(L["Debuff Bar"], "auras_debuffs"))












    local banner = GUI:CreateInfoBanner(parent, {
        tone = "info",
        html = true,
        dismissKey = "filterdesigner_intro",
        text = BUFF_BANNER,
        onLinkClick = fdBannerLinkClick,
    })



    banner:SetPoint("TOPLEFT", 10, -(10 + TOP_INSET))
    banner:SetPoint("RIGHT", -10, 0)































    local function CollectADFilters(cfg, out)
        if type(cfg) ~= "table" then return out end
        local function fromGroups(groups)
            for _, g in ipairs(groups) do
                local sel = type(g) == "table" and g.filterSelection
                if type(sel) == "table" then
                    for k in pairs(sel.presets or {}) do out["preset\0" .. tostring(k)] = true end
                    for k in pairs(sel.customs or {}) do out["custom\0" .. tostring(k)] = true end
                end
            end
        end
        local lg = cfg.layoutGroups
        if type(lg) == "table" then
            if lg[1] ~= nil then fromGroups(lg) end
            for k, v in pairs(lg) do
                if type(k) == "string" and type(v) == "table" then fromGroups(v) end
            end
        end
        if type(cfg.otherLayoutGroups) == "table" then fromGroups(cfg.otherLayoutGroups) end





        if DF.ParseADFilterRef then
            local function fromRef(name)
                if type(name) ~= "string" then return end
                local k, key = DF:ParseADFilterRef(name)
                if k and key then out[k .. "\0" .. tostring(key)] = true end
            end
            local function fromAuraStore(store)
                if type(store) ~= "table" then return end
                for auraName, auraCfg in pairs(store) do
                    fromRef(auraName)
                    if type(auraCfg) == "table" then
                        for _, typeCfg in pairs(auraCfg) do
                            if type(typeCfg) == "table" and type(typeCfg.triggers) == "table" then
                                for _, t in ipairs(typeCfg.triggers) do fromRef(t) end
                            end
                        end
                    end
                end
            end

            if type(cfg.auras) == "table" then
                for _, specAuras in pairs(cfg.auras) do fromAuraStore(specAuras) end
            end
            fromAuraStore(cfg.otherAuras)
        end
        return out
    end






















    local CHIP_DEFS_BUFF = {
        { key = "buff",      pageId = "auras_buffs",         label = L["Buff Bar"],
          tip = L["The Buff Bar picks its own filters, on its own page."] },
        { key = "defensive", pageId = "auras_defensiveicon", label = L["Defensive Icon"],
          tip = L["The Defensive Icon picks its own filters, on its own page."] },
        { key = "designer",  pageId = "auras_auradesigner",  label = L["Aura Designer"],
          tip = L["Aura Designer filter groups and effects can use any of these filters."] },
    }



    local CHIP_POOL_N = #CHIP_DEFS_BUFF
    local chipRow = CreateFrame("Frame", nil, parent)



    chipRow:SetPoint("TOPLEFT", banner, "BOTTOMLEFT", 0, -10)
    chipRow:SetPoint("TOPRIGHT", banner, "BOTTOMRIGHT", 0, -10)
    chipRow:SetHeight(CHIP_H)




    local CHIP_GAP  = 6
    local CHIP_MIN_W  = 92







    local chipButtons = {}
    for i = 1, CHIP_POOL_N do
        local b = CreateFrame("Button", nil, chipRow, "BackdropTemplate")
        GUI:StyleButton(b, { width = CHIP_MIN_W, height = CHIP_H, text = " " })


        if b.Text then b.Text:SetWordWrap(false) end


        b:SetPoint("TOPLEFT", chipRow, "TOPLEFT", 0, 0)


        b:SetScript("OnClick", function(self)
            if self.chipDef then fdBannerLinkClick(self.chipDef.pageId) end
        end)
        b:HookScript("OnEnter", function(self)
            if self.chipDef then
                GUI:ShowTooltip(self, { title = self.chipDef.label, lines = { self.chipDef.tip } })
            end
        end)
        b:HookScript("OnLeave", function() GUI:HideTooltip() end)
        b:Hide()
        chipButtons[i] = b
    end






    local function FilterCountText(n)
        if n <= 0 then return L["Not in use"] end
        if n == 1 then return L["1 filter"] end
        return format(L["%d filters"], n)
    end








    local function ADConfigsInScope()
        local out, seen = {}, {}
        local function take(c)
            if type(c) == "table" and not seen[c] then
                seen[c] = true
                out[#out + 1] = c
            end
        end
        take(DF.GetModeAuraDesigner and DF:GetModeAuraDesigner(GUI.SelectedMode or "party"))
        local mdb = ModeDB()
        local lib = DF.GetAuraDesignerPresets and DF:GetAuraDesignerPresets()
        local pf = mdb and mdb.pinnedFrames
        if lib and pf and type(pf.sets) == "table" then
            for _, s in pairs(pf.sets) do
                local name = type(s) == "table" and s.auraDesignerPreset
                if name then take(lib[name]) end
            end
        end
        return out
    end



    local function ChipDetail(key)
        if key == "buff" then


            if GetFlag("directBuffShowAll") then return L["All buffs"] end
            local sel = BuffSelection()
            local n = 0
            if sel then
                for _ in pairs(sel.presets or {}) do n = n + 1 end
                for _ in pairs(sel.customs or {}) do n = n + 1 end
            end
            return FilterCountText(n)
        elseif key == "defensive" then
            local mdb = ModeDB()
            local sel = mdb and mdb.defensiveFilterSelection
            local n = 0
            if type(sel) == "table" then
                for _ in pairs(sel.presets or {}) do n = n + 1 end
                for _ in pairs(sel.customs or {}) do n = n + 1 end
            end
            return FilterCountText(n)

        end


        local set = {}
        for _, cfg in ipairs(ADConfigsInScope()) do CollectADFilters(cfg, set) end
        local n = 0
        for _ in pairs(set) do n = n + 1 end
        return FilterCountText(n)
    end














    local function LayoutChips()
        local rowW = chipRow:GetWidth() or 0
        if rowW < 60 then return end
        local shown = {}
        for _, b in ipairs(chipButtons) do
            if b:IsShown() then shown[#shown + 1] = b end
        end
        local n = #shown
        if n == 0 then return end
        local avail = rowW



        local perRow = mmax(1, mfloor((avail + CHIP_GAP) / (CHIP_MIN_W + CHIP_GAP)))
        if perRow > n then perRow = n end
        local rows = mceil(n / perRow)



        local w = mmax(CHIP_MIN_W, mfloor((avail - CHIP_GAP * (perRow - 1)) / perRow))
        for i, b in ipairs(shown) do
            local col   = (i - 1) % perRow
            local rowIx = mfloor((i - 1) / perRow)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", chipRow, "TOPLEFT",
                       col * (w + CHIP_GAP), -(rowIx * (CHIP_H + CHIP_GAP)))
            b:SetWidth(w)
            if b.Text then b.Text:SetWidth(w - 10) end
        end
        local h = rows * CHIP_H + (rows - 1) * CHIP_GAP
        chipRow:SetHeight(h)
    end
    chipRow:SetScript("OnSizeChanged", LayoutChips)

    local function RefreshChips()
        local defs = CHIP_DEFS_BUFF
        for i, b in ipairs(chipButtons) do
            local def = defs[i]
            b.chipDef = def
            if def then
                b.Text:SetText(format("%s  |cff8a8f9f%s|r", def.label, ChipDetail(def.key)))
                b:Show()
            else


                b:Hide()
            end
        end


        LayoutChips()
    end


    local leftPanel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    leftPanel:SetPoint("TOPLEFT", chipRow, "BOTTOMLEFT", 0, -12)
    leftPanel:SetSize(LEFT_W, PANEL_H)
    GUI:CreatePanelBackdrop(leftPanel, { borderColor = { r = 0.20, g = 0.20, b = 0.20, a = 1 } })

    local leftScroll = CreateFrame("ScrollFrame", nil, leftPanel, "ScrollFrameTemplate")
    leftScroll:SetPoint("TOPLEFT", 4, -6)



    leftScroll:SetPoint("BOTTOMRIGHT", -24, 86)
    DF.GUI.StyleScrollBar(leftScroll)

    local leftContent = CreateFrame("Frame", nil, leftScroll)
    leftContent:SetSize(LEFT_W - 28, 1)
    leftScroll:SetScrollChild(leftContent)




    local function CreateSectionLabel(text)
        local fs = leftContent:CreateFontString(nil, "OVERLAY", "DFFontNormal")
        fs:SetJustifyH("LEFT")
        fs:SetText(text)
        return fs
    end












    local presetLabel = CreateSectionLabel(L["Built-In Filters"])
    local customLabel = CreateSectionLabel(L["Custom Buff Filters"])























    local function PlaceSectionLabel(fs, y)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", 6, -(y + 4))
        fs:Show()
        return y + SECTION_H
    end




    local function HideStandingRegions()
        for _, fs in ipairs({ presetLabel, customLabel }) do
            fs:Hide()
        end
    end


    local rightArea = CreateFrame("Frame", nil, parent)
    rightArea:SetPoint("TOPLEFT", leftPanel, "TOPRIGHT", 12, 0)
    rightArea:SetPoint("RIGHT", parent, "RIGHT", -10, 0)
    rightArea:SetHeight(PANEL_H)






    local headerPanel = CreateFrame("Frame", nil, rightArea, "BackdropTemplate")
    headerPanel:SetPoint("TOPLEFT", 0, 0)
    headerPanel:SetPoint("TOPRIGHT", 0, 0)
    headerPanel:SetHeight(HEADER_H)
    GUI:CreatePanelBackdrop(headerPanel, { borderColor = { r = 0.20, g = 0.20, b = 0.20, a = 1 } })









    local eyebrowText = headerPanel:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    eyebrowText:SetPoint("TOPLEFT", 10, -8)
    eyebrowText:SetJustifyH("LEFT")
    eyebrowText:SetTextColor(0.48, 0.48, 0.52)

    local titleText = headerPanel:CreateFontString(nil, "OVERLAY", "DFFontNormal")
    titleText:SetPoint("TOPLEFT", 10, -(8 + EYEBROW_H))
    titleText:SetJustifyH("LEFT")
    titleText:SetWordWrap(false)

    local countText = headerPanel:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    countText:SetPoint("LEFT", titleText, "RIGHT", 10, 0)
    countText:SetTextColor(0.5, 0.5, 0.5)





    local function ClampTitle()
        local panelW = headerPanel:GetWidth() or 0
        if panelW < 100 then return end




        titleText:SetWidth(0)
        local avail = panelW - 20 - math.ceil(countText:GetStringWidth())
        if titleText:GetStringWidth() > avail then
            titleText:SetWidth(math.max(40, avail))
        end
    end
    headerPanel:SetScript("OnSizeChanged", ClampTitle)














    local statusDot = headerPanel:CreateTexture(nil, "OVERLAY")
    statusDot:SetSize(8, 8)
    statusDot:SetPoint("TOPLEFT", titleText, "BOTTOMLEFT", 1, -8)
    statusDot:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\Icons\\dot.png")

    local statusText = headerPanel:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")


    statusText:SetPoint("LEFT", statusDot, "RIGHT", 6, 0)
    statusText:SetPoint("RIGHT", headerPanel, "RIGHT", -10, 0)
    statusText:SetJustifyH("LEFT")
    statusText:SetWordWrap(false)





    statusText:SetTextColor(GUI.Colors.text.r, GUI.Colors.text.g, GUI.Colors.text.b)



    local statusHit = CreateFrame("Frame", nil, headerPanel)
    statusHit:SetPoint("TOPLEFT", statusText, "TOPLEFT", 0, 2)
    statusHit:SetPoint("BOTTOMRIGHT", statusText, "BOTTOMRIGHT", 0, -2)
    statusHit:EnableMouse(true)
    statusHit:SetScript("OnEnter", function(s)
        if s.tooltipText then
            GUI:ShowTooltip(s, { title = s.tooltipText, lines = s.tooltipLines })
        end
    end)
    statusHit:SetScript("OnLeave", function() GUI:HideTooltip() end)





    local function ADConfigUses(cfg, kind, key)
        if type(cfg) ~= "table" then return false end
        return CollectADFilters(cfg, {})[kind .. "\0" .. tostring(key)] and true or false
    end


















    local USAGE_MODES = { "party", "raid" }

    local function UsedByBuffBar(mdb, kind, key)
        local sel = mdb and mdb.buffFilterSelection
        if type(sel) ~= "table" then return false end
        local t = (kind == "preset") and sel.presets or sel.customs
        return type(t) == "table" and t[key] and true or false
    end

    local function UsedByDefensive(mdb, kind, key)
        local sel = mdb and mdb.defensiveFilterSelection
        if type(sel) ~= "table" then return false end
        local t = (kind == "preset") and sel.presets or sel.customs
        return type(t) == "table" and t[key] and true or false
    end

    local function UsedByDesigner(mdb, mode, kind, key)
        if ADConfigUses(DF.GetModeAuraDesigner and DF:GetModeAuraDesigner(mode), kind, key) then
            return true
        end
        local lib = DF.GetAuraDesignerPresets and DF:GetAuraDesignerPresets()
        local pf = mdb and mdb.pinnedFrames
        if lib and pf and type(pf.sets) == "table" then
            for _, set in pairs(pf.sets) do
                local name = type(set) == "table" and set.auraDesignerPreset
                if name and ADConfigUses(lib[name], kind, key) then return true end
            end
        end
        return false
    end

    local function FilterConsumers(kind, key)
        local consumers = {
            { label = L["Buff Bar"],       modes = {}, test = UsedByBuffBar },
            { label = L["Defensive Icon"], modes = {}, test = UsedByDefensive },
            { label = L["Aura Designer"],  modes = {}, test = nil },
        }
        for _, mode in ipairs(USAGE_MODES) do
            local mdb = DF.db and DF.db[mode]
            if mdb then
                if UsedByBuffBar(mdb, kind, key) then
                    tinsert(consumers[1].modes, mode)
                end
                if UsedByDefensive(mdb, kind, key) then
                    tinsert(consumers[2].modes, mode)
                end
                if UsedByDesigner(mdb, mode, kind, key) then
                    tinsert(consumers[3].modes, mode)
                end
            end
        end
        local out = {}
        for _, c in ipairs(consumers) do
            if #c.modes > 0 then out[#out + 1] = c end
        end
        return out
    end





    local function UsageLabel(c)
        if #c.modes >= #USAGE_MODES then return c.label end
        local m = (c.modes[1] == "raid") and L["Raid"] or L["Party"]
        return format(L["%s (%s only)"], c.label, m)
    end







    local resetBtn = CreateFrame("Button", nil, leftPanel, "BackdropTemplate")
    GUI:StyleButton(resetBtn, {
        tone = "danger",
        icon = { texture = "Interface\\AddOns\\DandersFrames\\Media\\Icons\\refresh.png", size = 14 },
        text = L["Reset"],
    })





    resetBtn:HookScript("OnEnter", function(self)
        GUI:ShowTooltip(self, {
            title = format(L["Reset: %s"], CurrentDisplayName()),
            lines = {
                L["Restore this filter's spell list to its defaults. Other filters are not affected."],
            },
        })
    end)
    resetBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)
    resetBtn:Hide()






    resetBtn:SetScript("OnClick", function()
        if not selKey then return end
        if selKind == "preset" then
            R:ResetPreset(selKey)
        elseif selKind == "custom" and R.ResetCuratedFilter then
            if not R:ResetCuratedFilter(selKey) then return end
        else
            return
        end
        DirectFilterChangedProxy()
        RefreshAll()
    end)













    local ROW2_Y = 15 + STATUS_ROW_H + EYEBROW_H
    local ROW3_Y = 43 + STATUS_ROW_H + EYEBROW_H



    local BTN_ON_EB = 16



    local searchBox = GUI:CreateEditBox(headerPanel, "", nil, nil, nil, 170, L["Search..."])
    searchBox:SetPoint("TOPLEFT", 10, -ROW2_Y)
    searchBox:SetPoint("TOPRIGHT", -10, -ROW2_Y)



    GUI:AddEditBoxIcon(searchBox.EditBox, "Interface\\AddOns\\DandersFrames\\Media\\Icons\\search.png")





    local dbBtn = GUI:CreateButton(headerPanel, L["Add from Database"], 130, 22, function(self)
        if self.dfDisabled then return end
        if selKind ~= "custom" or not R:GetCustomFilter(selKey) then return end
        OpenPicker(selKey)
    end)




    local listBg = CreateFrame("Frame", nil, rightArea, "BackdropTemplate")
    listBg:SetPoint("TOPLEFT", headerPanel, "BOTTOMLEFT", 0, -8)
    listBg:SetPoint("BOTTOMRIGHT", 0, 0)
    GUI:CreatePanelBackdrop(listBg, { borderColor = { r = 0.20, g = 0.20, b = 0.20, a = 1 } })

    local scrollFrame = CreateFrame("ScrollFrame", nil, listBg, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 4, -4)
    scrollFrame:SetPoint("BOTTOMRIGHT", -24, 4)
    DF.GUI.StyleScrollBar(scrollFrame)

    local scrollContent = CreateFrame("Frame", nil, scrollFrame)
    scrollContent:SetSize(400, 1)
    scrollFrame:SetScrollChild(scrollContent)

    scrollFrame:SetScript("OnSizeChanged", function(_, w)
        if w and w > 0 then scrollContent:SetWidth(w) end
    end)

    local emptyText = listBg:CreateFontString(nil, "OVERLAY", "DFFontDisableSmall")
    emptyText:SetPoint("CENTER", listBg, "CENTER", 0, 0)





    local addBox = GUI:CreateEditBox(headerPanel, "", nil, nil, nil, 90, L["Spell ID"])
    addBox:SetPoint("TOPLEFT", 10, -ROW3_Y)


    local echoText = headerPanel:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
    echoText:SetJustifyH("LEFT")
    echoText:SetWordWrap(false)
    echoText:SetTextColor(0.6, 0.6, 0.6)
    echoText:Hide()



    local echoGen = 0
    local lastEchoSel
    local function HideEcho()
        echoGen = echoGen + 1
        echoText:Hide()
    end
    local function Echo(msg)
        echoGen = echoGen + 1
        local gen = echoGen
        echoText:SetText(msg)
        echoText:Show()
        C_Timer.After(4, function()
            if echoGen == gen then echoText:Hide() end
        end)
    end

    local function DoAddSpell()
        if selKind ~= "custom" or not R:GetCustomFilter(selKey) then return end
        local text = Trim(addBox.EditBox:GetText())
        if text == "" then return end


        if not text:match("^%d+$") then
            Echo(L["Enter a valid spell ID."])
            return
        end



        text = text:match("^0*(%d+)$") or text
        if #text > 10 then
            Echo(L["Enter a valid spell ID."])
            return
        end
        local idNum = tonumber(text)






        if not idNum or idNum < 1 or idNum > R.MAX_SPELL_ID then
            Echo(L["Enter a valid spell ID."])
            return
        end
        local result = R:AddSpellToCustom(selKey, idNum)
        if result == "spell" then
            local rec = R.ByID[idNum]
            Echo(format(L["Added %s."], (R:GetSpellDisplay(rec))))
        elseif result == "raw" then
            Echo(format(L["Added #%d as an unknown spell ID — name and icon will show if the ID is valid."], idNum))
        elseif result == "exists" then
            Echo(L["Already in this filter."])
            return
        else
            return
        end
        addBox.EditBox:SetText("")
        DirectFilterChangedProxy()
        RefreshAll()
    end

    local addBtn = GUI:CreateButton(headerPanel, L["Add"], 50, 22, function(self)
        if self.dfDisabled then return end
        DoAddSpell()
    end)
    addBtn:SetPoint("LEFT", addBox.EditBox, "RIGHT", 6, 0)

    addBtn:HookScript("OnEnter", function(self)
        if self.dfDisabled then
            GUI:ShowTooltip(self, { title = L["Built-in filters are curated"], lines = { L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."] } })
        end
    end)
    addBtn:HookScript("OnLeave", function() GUI:HideTooltip() end)



    addBox.EditBox:HookScript("OnEnterPressed", DoAddSpell)

















    local ROW3_ONE_LINE_W = 10 + 90 + 6 + 50 + 8 + 130 + 10
    local ROW4_H = 26
    local function LayoutHeaderRows()
        local w = headerPanel:GetWidth() or 0
        if w < 10 then return end
        local oneLine = w >= ROW3_ONE_LINE_W
        dbBtn:ClearAllPoints()
        echoText:ClearAllPoints()
        echoText:SetPoint("LEFT", addBtn, "RIGHT", 10, 0)
        if oneLine then
            dbBtn:SetPoint("TOPRIGHT", -10, -(ROW3_Y + BTN_ON_EB))
            echoText:SetPoint("RIGHT", dbBtn, "LEFT", -8, 0)
        else
            dbBtn:SetPoint("TOPLEFT", 10, -(ROW3_Y + BTN_ON_EB + ROW4_H))


            echoText:SetPoint("RIGHT", headerPanel, "RIGHT", -10, 0)
        end


        local wantH = HEADER_H + (oneLine and 0 or ROW4_H)
        if (headerPanel:GetHeight() or 0) ~= wantH then headerPanel:SetHeight(wantH) end
    end
    headerPanel:SetScript("OnSizeChanged", LayoutHeaderRows)
    LayoutHeaderRows()











    local ACT_BTN_W = (LEFT_W - 12 - 4) / 2




    function SelectFilter(kind, key)
        selKind, selKey = kind, key


        if searchBox.EditBox:GetText() ~= "" then
            searchBox.EditBox:SetText("")
        end
        RefreshAll()
    end




    local addRow = CreateFrame("Button", nil, leftContent, "BackdropTemplate")
    addRow:SetHeight(LEFT_ROW_H - 2)





    GUI:StyleButton(addRow, {
        tinted  = true,
        text    = L["+ New Buff Filter"],
        align   = "left",
        leftPad = 10,
        font    = "DFFontHighlightSmall",
    })
    addRow:SetScript("OnClick", function()
        PromptFilterName(L["Name the new filter:"], "", L["Create"], function(text)
            text = Trim(text)
            if text == "" then return end
            SelectFilter("custom", R:CreateCustomFilter(text))
        end)
    end)




    local addRowY = 0
    pageRef._fdFocusNewFilter = function()
        local range = leftScroll:GetVerticalScrollRange() or 0
        leftScroll:SetVerticalScroll(math.max(0, math.min(addRowY - 8, range)))
        if DF.HighlightWidget then DF:HighlightWidget(addRow) end
    end





    local importRow = CreateFrame("Button", nil, leftContent, "BackdropTemplate")
    importRow:SetHeight(LEFT_ROW_H - 2)
    GUI:StyleButton(importRow, {
        tinted  = true,
        text    = L["+ Import Filter"],
        align   = "left",
        leftPad = 10,
        font    = "DFFontHighlightSmall",
    })
    importRow:SetScript("OnClick", function()
        DF:ShowPopupInput({
            title       = L["Import Filter"],
            message     = L["Paste a filter string to import:"],
            multiline   = true,
            acceptLabel = L["Import"],

            onAccept    = function(text) DF.ImportFilterString(text) end,
        })
    end)

    local dupBtn = GUI:CreateButton(leftPanel, L["Duplicate"], ACT_BTN_W, 20, function(self)
        if self.dfDisabled or not selKey then return end
        local src = selKey
        PromptFilterName(L["Name the duplicated filter:"], CurrentDisplayName() .. " copy", L["Duplicate"], function(text)
            text = Trim(text)
            if text == "" then return end
            SelectFilter("custom", R:DuplicateFilter(src, text))
        end)
    end)

    local renameBtn = GUI:CreateButton(leftPanel, L["Rename"], ACT_BTN_W, 20, function(self)
        if self.dfDisabled then return end
        local id = selKey
        local f = R:GetCustomFilter(id)
        if not f then return end
        PromptFilterName(L["Rename filter:"], f.name or "", L["Rename"], function(text)
            text = Trim(text)
            if text == "" then return end
            R:RenameCustomFilter(id, text)
            RefreshAll()
        end)
    end)

    local delBtn = GUI:CreateButton(leftPanel, L["Delete"], ACT_BTN_W, 20, function(self)
        if self.dfDisabled then return end
        local id = selKey
        local f = R:GetCustomFilter(id)
        if not f then return end
        ConfirmDeleteFilter(f.name or tostring(id), function()
            R:DeleteCustomFilter(id)
            ScrubDeletedFilter(id)
            if selKind == "custom" and selKey == id then


                selKind = "preset"
                selKey = R.Categories[1] and R.Categories[1].key
            end
            DirectFilterChangedProxy()
            RefreshAll()
        end)
    end)




    local exportBtn = GUI:CreateButton(leftPanel, L["Export"], ACT_BTN_W, 20, function(self)



        if self.dfDisabled or not selKey then return end
        local str, err = R:ExportFilter(selKey, CurrentDisplayName())
        if not str then
            ShowFilterStringError(L["Export Failed"], err)
            return
        end


        DF:ShowPopupInput({
            title       = L["Export Filter"],


            message     = (selKind == "preset")
                and L["Copy this string to share this filter. It will import as a custom filter."]
                or L["Copy this string to share this filter:"],
            text        = str,
            multiline   = true,
            readOnly    = true,
            cancelLabel = L["Done"],
        })
    end)












    resetBtn:SetSize(ACT_BTN_W, 20)
    dupBtn:SetPoint("BOTTOMLEFT", leftPanel, "BOTTOMLEFT", 6, 54)
    renameBtn:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", -6, 54)
    exportBtn:SetPoint("BOTTOMLEFT", leftPanel, "BOTTOMLEFT", 6, 30)
    delBtn:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", -6, 30)
    resetBtn:SetPoint("BOTTOMLEFT", leftPanel, "BOTTOMLEFT", 6, 6)









    local function LayoutActionStrip()
        local w = leftPanel:GetWidth() or 0
        if w < 40 then return end
        local bw = mfloor((w - 12 - 4) / 2)
        dupBtn:SetWidth(bw)
        renameBtn:SetWidth(bw)
        exportBtn:SetWidth(bw)
        delBtn:SetWidth(bw)
        resetBtn:SetWidth(bw)
    end
    leftPanel:SetScript("OnSizeChanged", LayoutActionStrip)
    LayoutActionStrip()








    leftScroll:SetScript("OnSizeChanged", function(_, w)
        if w and w > 0 then leftContent:SetWidth(w) end
    end)



    local actRule = leftPanel:CreateTexture(nil, "ARTWORK")
    actRule:SetHeight(1)
    actRule:SetColorTexture(0.22, 0.22, 0.22, 1)
    actRule:SetPoint("BOTTOMLEFT", leftPanel, "BOTTOMLEFT", 6, 80)
    actRule:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", -6, 80)




    local dbFreshLabel




    do
        local stamp = R.DBStamp
        if stamp then
            local freshText


            if not stamp.gameBuild then
                freshText = L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."]
            else
                freshText = format(L["Spell database: %s (build %d)"], stamp.harvest, stamp.gameBuild)
                local clientBuild = tonumber((select(2, GetBuildInfo())))
                if clientBuild and clientBuild > stamp.gameBuild then
                    freshText = freshText .. "  |c" .. GUI:ToneHex("caution")
                        .. L["Spell database may be outdated."] .. "|r"
                end
            end
            local freshLabel = GUI:CreateLabel(leftPanel, freshText, LEFT_W)
            freshLabel:SetPoint("TOPLEFT", leftPanel, "BOTTOMLEFT", 0, -2)



            dbFreshLabel = freshLabel
        end
    end



    local function HookDisabledTooltip(btn, title, desc)
        btn:HookScript("OnEnter", function(self)
            if self.dfDisabled then
                GUI:ShowTooltip(self, { title = title, lines = desc and { desc } or nil })
            end
        end)
        btn:HookScript("OnLeave", function() GUI:HideTooltip() end)
    end
    HookDisabledTooltip(renameBtn, L["Built-in filters are curated"], L["Built-in filters can't be renamed or deleted."])
    HookDisabledTooltip(delBtn, L["Built-in filters are curated"], L["Built-in filters can't be renamed or deleted."])
    HookDisabledTooltip(dbBtn, L["Built-in filters are curated"], L["You can enable or disable the spells shown, but not add new ones. Create a custom filter to add your own."])









    local pickerTarget
    local pickerHandle

    OpenPicker = function(cfId)
        pickerTarget = cfId
        pickerHandle = R:OpenSpellPicker({
            parent = parent,
            points = {
                { "TOPLEFT", leftPanel, "TOPLEFT", 0, 0 },
                { "BOTTOMRIGHT", rightArea, "BOTTOMRIGHT", 0, 0 },
            },
            title = L["Add from Database"],


            subtitle = function()
                local f = R:GetCustomFilter(pickerTarget)
                return f and (f.name or tostring(pickerTarget)) or ""
            end,

            isValid = function()
                return R:GetCustomFilter(pickerTarget) ~= nil
            end,

            isBlocked = function(rec)
                local f = R:GetCustomFilter(pickerTarget)
                return (f and f.spells[rec.id] ~= nil) and true or nil
            end,
            rowActions = {
                {
                    handler = function(rec)
                        if R:AddSpellToCustom(pickerTarget, rec.id) then
                            DirectFilterChangedProxy()
                            RefreshAll()
                        end
                    end,
                },
            },
        })
    end

    UpdateActionStates = function()
        local isCustom = selKind == "custom" and R:GetCustomFilter(selKey) ~= nil
        dupBtn:SetDisabled(selKey == nil)
        renameBtn:SetDisabled(not isCustom)
        delBtn:SetDisabled(not isCustom)

        exportBtn:SetDisabled(selKey == nil)
        addBox:SetEnabled(isCustom)
        addBtn:SetDisabled(not isCustom)
        dbBtn:SetDisabled(not isCustom)


        searchBox:Show()
        dbBtn:Show()
        addBox:Show()
        addBtn:Show()





        local curatedModified = false
        if selKind == "custom" and selKey and R.IsCuratedFilter and R:IsCuratedFilter(selKey) then
            local cf = R:GetCustomFilter(selKey)
            curatedModified = (cf and cf.disabled and next(cf.disabled)) and true or false
        end
        resetBtn:SetShown((selKind == "preset" and selKey ~= nil and R:IsPresetModified(selKey))
            or curatedModified or false)
    end


    local leftRows = {}
    local function AcquireLeftRow(i)
        local row = leftRows[i]
        if row then
            row:Show()
            return row
        end
        row = CreateFrame("Button", nil, leftContent, "BackdropTemplate")
        row:SetHeight(LEFT_ROW_H - 2)
        DF.GUI:CreateElementBackdrop(row, {
            outline = false,
        })



        row.accent = row:CreateTexture(nil, "ARTWORK")
        row.accent:SetSize(ACCENT_W, LEFT_ROW_H - 7)
        row.accent:SetPoint("LEFT", ACCENT_X, 0)

        row.count = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        row.count:SetPoint("RIGHT", -8, 0)
        row.count:SetJustifyH("RIGHT")
        row.count:SetTextColor(0.5, 0.5, 0.5)





        row.dot = GUI:CreateOverrideMarker(row, 8)
        row.dot.icon:SetVertexColor(GUI.Colors.notice.r, GUI.Colors.notice.g, GUI.Colors.notice.b)
        row.dot:SetPoint("RIGHT", row.count, "LEFT", -3, 0)
        row.dot.tooltipText = L["Changed from default"]
        row.dot.tooltipSubText = L["This built-in filter has been changed from its defaults."]










        row.toggle = GUI:CreateRowToggle(row, {
            onClick = function(checked)
                if row._onToggle then row._onToggle(checked) end
            end,
        })
        row.toggle:SetPoint("LEFT", ACCENT_X + ACCENT_W + 6, 0)

        row.name = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        row.name:SetPoint("LEFT", row.toggle, "RIGHT", 4, 0)
        row.name:SetPoint("RIGHT", row.dot, "LEFT", -6, 0)
        row.name:SetJustifyH("LEFT")

        row:SetScript("OnClick", function(self)






            if not SELECTABLE_KIND[self._kind] then return end
            selKind, selKey = self._kind, self._key


            if searchBox.EditBox:GetText() ~= "" then
                searchBox.EditBox:SetText("")
            end
            RefreshAll()
        end)
        row:SetScript("OnEnter", function(self)
            if not self._selected then
                self:SetBackdropColor(ROW_HOVER_R, ROW_HOVER_G, ROW_HOVER_B, ROW_HOVER_A)
            end
        end)
        row:SetScript("OnLeave", function(self)
            if not self._selected then
                self:SetBackdropColor(ROW_REST_R, ROW_REST_G, ROW_REST_B, ROW_REST_A)
            end
        end)

        leftRows[i] = row
        return row
    end

    local function BindLeftRow(row, y, kind, key, nameStr, countStr, modified, selected)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        row:SetPoint("TOPRIGHT", 0, -y)



        row._kind, row._key, row._selected, row._y = kind, key, selected, y
        row.name:SetText(nameStr)
        row.count:SetText(countStr)
        row.dot:SetShown(modified)








        row.name:ClearAllPoints()
        row.name:SetPoint("RIGHT", row.dot, "LEFT", -6, 0)
        row.toggle:Hide()
        row.name:SetPoint("LEFT", 10, 0)

        local tc = GUI.GetThemeColor()
        row.accent:SetColorTexture(tc.r, tc.g, tc.b, 1)
        row.accent:SetShown(selected)
        if selected then
            row:SetBackdropColor(tc.r * 0.30, tc.g * 0.30, tc.b * 0.30, 0.9)
            row.name:SetTextColor(0.95, 0.95, 0.95)
        else
            row:SetBackdropColor(ROW_REST_R, ROW_REST_G, ROW_REST_B, ROW_REST_A)
            row.name:SetTextColor(0.70, 0.70, 0.70)
        end
        row.count:SetTextColor(0.5, 0.5, 0.5)
    end
















    pageRef._fdFocusFilter = function(kind, key)
        if not (kind and key) then return end
        SelectFilter(kind, key)
        for _, row in ipairs(leftRows) do
            if row:IsShown() and row._kind == kind and row._key == key then
                local range = leftScroll:GetVerticalScrollRange() or 0
                leftScroll:SetVerticalScroll(math.max(0, math.min((row._y or 0) - 8, range)))
                if DF.HighlightWidget then DF:HighlightWidget(row) end
                return
            end
        end



        if DF:DebugActive("GUI") then
            DF:DebugWarn("GUI", "Filter Designer: no row for %s filter '%s'", tostring(kind), tostring(key))
        end
    end



    local classHeaders = {}
    local function AcquireClassHeader(i)
        local fs = classHeaders[i]
        if fs then
            fs:Show()
            return fs
        end
        fs = scrollContent:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        fs:SetJustifyH("LEFT")
        classHeaders[i] = fs
        return fs
    end


    local spellRows = {}








    local function ApplyRowPropagation(row)
        if row._propagationApplied or InCombatLockdown() then return end
        local hot, chipHot = row.hot, row.chipHot
        if hot then
            if hot.SetPropagateMouseMotion then hot:SetPropagateMouseMotion(true) end
            if hot.SetPropagateMouseClicks then hot:SetPropagateMouseClicks(true) end
        end
        if chipHot and chipHot.SetPropagateMouseMotion then
            chipHot:SetPropagateMouseMotion(true)
        end
        row._propagationApplied = true
    end
    local function AcquireSpellRow(i)
        local row = spellRows[i]
        if row then
            ApplyRowPropagation(row)
            row:Show()
            return row
        end
        row = CreateFrame("Button", nil, scrollContent, "BackdropTemplate")
        row:SetHeight(SPELL_ROW_H - 2)
        DF.GUI:CreateElementBackdrop(row, {
            outline = false,
            bgColor     = { ROW_REST_R, ROW_REST_G, ROW_REST_B, ROW_REST_A },
        })


        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(20, 20)
        row.icon:SetPoint("LEFT", 6, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)






























        row.check = GUI:CreateRowToggle(row)
        row.check:EnableMouse(false)
        row.check:SetPoint("RIGHT", -6, 0)


        row.remove = GUI:CreateCloseButton(row, {
            size = 18,
            tone = "danger",
            onClick = function()
                if row._onRemove then row._onRemove() end
            end,
        })
        row.remove:SetPoint("RIGHT", -6, 0)







        row.chip = row:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        row.chip:SetJustifyH("RIGHT")
        row.chip:SetTextColor(0.5, 0.5, 0.5)


        row.name = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
        row.name:SetPoint("RIGHT", row.chip, "LEFT", -6, 0)
        row.name:SetJustifyH("LEFT")











        local hot = CreateFrame("Frame", nil, row)
        hot:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
        hot:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
        hot:EnableMouse(true)




        hot:SetScript("OnEnter", function()
            local lines
            local ids = row._infoIDs and format(L["Spell IDs: %s"], row._infoIDs)
            if ids then lines = { ids } end



            if row._infoNote then
                lines = lines or {}
                lines[#lines + 1] = row._infoNote
            end
            if row._spellID and not row._raw then
                ShowSpellTooltip(row, row._spellID, row._infoTitle, SpellRowStillShows, lines)
            elseif row._infoTitle then
                GUI:ShowTooltip(row, { title = row._infoTitle, lines = lines })
            end
        end)
        hot:SetScript("OnLeave", function() GUI:HideTooltip() end)
        row.hot = hot













        local chipHot = CreateFrame("Button", nil, row)
        chipHot:SetPoint("TOP", row, "TOP", 0, 0)
        chipHot:SetPoint("BOTTOM", row, "BOTTOM", 0, 0)
        chipHot:EnableMouse(true)

        chipHot:SetScript("OnClick", function()
            if row._onChip then row._onChip() end
        end)
        chipHot:SetScript("OnEnter", function(self)
            if not row._chipTip then return end
            GUI:ShowTooltip(self, { title = row._infoTitle, lines = { row._chipTip } })
        end)
        chipHot:SetScript("OnLeave", function() GUI:HideTooltip() end)
        row.chipHot = chipHot
        ApplyRowPropagation(row)


        row:SetScript("OnClick", function(self)
            if self._rowToggles and self._onAction then self._onAction() end
        end)
        row:SetScript("OnEnter", function(self)
            self:SetBackdropColor(ROW_HOVER_R, ROW_HOVER_G, ROW_HOVER_B, ROW_HOVER_A)
            ShadeRowControls(self, true)
        end)
        row:SetScript("OnLeave", function(self)
            self:SetBackdropColor(ROW_REST_R, ROW_REST_G, ROW_REST_B, ROW_REST_A)
            ShadeRowControls(self, false)
            GUI:HideTooltip()
        end)

        spellRows[i] = row
        return row
    end

    local function BindSpellRow(row, y, item, isPreset)













        local isChild = item.child and true or false




        local isCurated = (not isPreset) and selKind == "custom" and selKey
            and R.IsCuratedFilter and R:IsCuratedFilter(selKey) or false











        if isCurated and not isChild then
            local cf = R.GetCustomFilter and R:GetCustomFilter(selKey)
            local seeded = cf and cf.dfDefaults
            local sid = tonumber(item.id)
            if not (type(seeded) == "table" and sid and seeded[sid]) then isCurated = false end
        end
        local showCheck = isPreset or isChild or isCurated
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", isChild and 18 or 0, -y)
        row:SetPoint("TOPRIGHT", 0, -y)






        if not row:IsMouseOver() then ShadeRowControls(row, false) end

        row.icon:SetTexture(item.icon or FALLBACK_ICON)
        row.name:SetText(item.name)
        row.chip:SetText(item.chip or "")






        row.check:SetShown(showCheck)
        row.chip:ClearAllPoints()
        row.chip:SetPoint("RIGHT", showCheck and row.check or row.remove, "LEFT", -6, 0)




        row.hot:SetWidth(32 + (row.name:GetStringWidth() or 0) + 4)




        local chipIsControl = (not isChild) and item.rec
            and item.rec.alts and #item.rec.alts > 0



        if chipIsControl then
            if R:IsRecordNarrowed(item.rec) then
                local tc = (GUI.GetThemeColor and GUI.GetThemeColor()) or { r = 1, g = 0.82, b = 0 }
                row.chip:SetTextColor(tc.r, tc.g, tc.b)
            else
                row.chip:SetTextColor(0.68, 0.68, 0.68)
            end
        else
            row.chip:SetTextColor(0.5, 0.5, 0.5)
        end

        row.chipHot:SetShown(chipIsControl and true or false)
        if chipIsControl then
            row.chipHot:ClearAllPoints()
            row.chipHot:SetPoint("TOP", row, "TOP", 0, 0)
            row.chipHot:SetPoint("BOTTOM", row, "BOTTOM", 0, 0)
            row.chipHot:SetPoint("RIGHT", showCheck and row.check or row.remove, "LEFT", -2, 0)
            row.chipHot:SetWidth((row.chip:GetStringWidth() or 0) + 8)
            local chipRec = item.rec
            row._onChip = function()
                expandedRecords[chipRec.id] = (not expandedRecords[chipRec.id]) or nil
                RefreshRight()
            end
            row._chipTip = format(L["This spell has %d spell IDs. Click to choose which ones to track."],
                R:RecordIDCount(chipRec))
        else
            row._onChip = nil
            row._chipTip = nil
        end

        row._spellID = item.tooltipID
        row._raw = item.raw
        row._rowToggles = showCheck



        row._infoTitle = item.name
        local rec = item.rec
        row._infoNote = item.lastLive
            and L["At least one spell ID must stay ticked. Untick the spell itself to stop tracking it."]
            or nil
        if isChild then


            row._infoIDs = R:FormatSpellID(item.id)
        elseif rec and rec.alts and #rec.alts > 0 then
            row._infoIDs = rec.id .. ", " .. table.concat(rec.alts, ", ")
        else
            row._infoIDs = tostring(rec and rec.id or item.id)
        end





        local dim = showCheck and not item.enabled
        row.icon:SetAlpha(dim and 0.4 or 1)
        row.icon:SetDesaturated(dim)
        row.name:SetAlpha(dim and 0.5 or 1)
        ApplyNameColor(row.name, rec and rec.class, dim)

        row.remove:SetShown(not showCheck)

        if showCheck then
            row.check:SetChecked(item.enabled and true or false)
            if isChild then




                local childRec, sid, tracked = item.rec, item.id, item.enabled
                row._onAction = function()




                    if not R:SetSpellIDMuted(childRec, sid, tracked) then return end
                    DirectFilterChangedProxy()
                    RefreshAll()
                end
            elseif isCurated then


                local cfKey, sid = selKey, item.id
                row._onAction = function()
                    R:SetCustomSpellEnabled(cfKey, sid,
                        not R:IsCustomSpellEnabled(cfKey, sid))
                    DirectFilterChangedProxy()
                    RefreshAll()
                end
            else

                local key, prec = selKey, item.rec
                row._onAction = function()
                    R:SetSpellEnabled(key, prec, not R:IsSpellEnabled(key, prec))
                    DirectFilterChangedProxy()
                    RefreshAll()
                end
            end
            row._onRemove = nil
        else
            local key, id = selKey, item.id
            row._onAction = nil
            row._onRemove = function()
                R:RemoveSpellFromCustom(key, id)
                DirectFilterChangedProxy()
                RefreshAll()
            end
        end
    end


    RefreshLeft = function()
        local tc = GUI.GetThemeColor()
        presetLabel:SetTextColor(tc.r, tc.g, tc.b)
        customLabel:SetTextColor(tc.r, tc.g, tc.b)


















        for _, b in ipairs({ addRow, importRow, resetBtn }) do
            if b and b.UpdateTheme then b.UpdateTheme() end
        end
        for _, b in ipairs(chipButtons) do
            if b.UpdateTheme then b.UpdateTheme() end
        end


















        HideStandingRegions()














        local y, used = 4, 0

        y = PlaceSectionLabel(presetLabel, y)

        for _, cat in ipairs(R.Categories) do
            used = used + 1
            local row = AcquireLeftRow(used)
            local enabled, total = R:PresetCounts(cat.key)
            local key = cat.key
            BindLeftRow(row, y, "preset", key, L[cat.name],
                enabled .. "/" .. total,
                R:IsPresetModified(key),
                selKind == "preset" and selKey == key)
            y = y + LEFT_ROW_H
        end

        y = y + 8
        y = PlaceSectionLabel(customLabel, y)





        addRow:ClearAllPoints()
        addRow:SetPoint("TOPLEFT", 0, -y)
        addRow:SetPoint("TOPRIGHT", 0, -y)
        addRowY = y
        y = y + LEFT_ROW_H



        importRow:ClearAllPoints()
        importRow:SetPoint("TOPLEFT", 0, -y)
        importRow:SetPoint("TOPRIGHT", 0, -y)
        y = y + LEFT_ROW_H

        for _, cfId in ipairs(SortedCustomIDs()) do
            local f = R:GetCustomFilter(cfId)
            used = used + 1
            local row = AcquireLeftRow(used)
            local id = cfId




            local onN, totalN = R:CustomFilterCounts(id)
            BindLeftRow(row, y, "custom", id, f.name or id,
                (onN == totalN) and tostring(totalN) or (onN .. "/" .. totalN),
                R.IsCuratedFilterModified and R:IsCuratedFilterModified(id) or false,
                selKind == "custom" and selKey == id)
            y = y + LEFT_ROW_H
        end


        addRow:Show()
        importRow:Show()


        for j = used + 1, #leftRows do
            leftRows[j]:Hide()
        end

        leftContent:SetHeight(mmax(1, y + 4))
    end


    local rawResolveRepaint
    local rawResolveTried = {}
    RefreshRight = function()

        if selKind == "custom" and not R:GetCustomFilter(selKey) then
            selKind = "preset"
            selKey = R.Categories[1] and R.Categories[1].key
        end
        local isPreset = selKind == "preset"













        banner:SetTone("info")

        banner:SetHTML(BUFF_BANNER, fdBannerLinkClick)


        local selIdent = selKind .. "|" .. tostring(selKey)
        if selIdent ~= lastEchoSel then
            lastEchoSel = selIdent
            HideEcho()
        end

        local tc = GUI.GetThemeColor()
        titleText:SetTextColor(tc.r, tc.g, tc.b)













        if isPreset then
            local catName
            for _, cat in ipairs(R.Categories) do
                if cat.key == selKey then
                    catName = L[cat.name]
                    break
                end
            end
            eyebrowText:SetText(L["Editing built-in filter"])
            titleText:SetText(catName or selKey or "")
            local enabled, total = R:PresetCounts(selKey)
            countText:SetText(format(L["%d of %d tracked"], enabled, total))
        else
            eyebrowText:SetText(L["Editing custom filter"])
            local f = R:GetCustomFilter(selKey)
            titleText:SetText(f and (f.name or selKey) or "")


            local onN, totalN = R:CustomFilterCounts(selKey)
            countText:SetText((onN == totalN) and format(L["%d spells"], totalN)
                or format(L["%d of %d spells"], onN, totalN))
        end


        ClampTitle()










        statusDot:Show()


        local places = {}
        for _, c in ipairs(FilterConsumers(selKind, selKey)) do
            places[#places + 1] = UsageLabel(c)
        end

        if #places > 0 then


            statusDot:SetVertexColor(0.3, 0.8, 0.45)
            statusText:SetText(format(L["Used by: %s"], table.concat(places, ", ")))
        else






            local w = GUI.Colors.warning
            statusDot:SetVertexColor(w.r, w.g, w.b)
            statusText:SetText(L["Not used yet — pick it on a page that shows auras"])
        end







        statusHit.tooltipText = L["Where this applies"]
        statusHit.tooltipLines = {
            L["Each display picks its own filters on its own page — the Buff Bar, the Defensive Icon, and Aura Designer groups. This line lists the ones using it now, across both Party and Raid."],
            isPreset
                and L["Which filters a display uses is per mode, so Party and Raid keep separate choices. What a filter CONTAINS is not per mode: editing its spells changes both."]
                or  L["Which filters a display uses is per mode, so Party and Raid keep separate choices. A custom filter's spells are shared by every profile on the account."],
        }


        local groups = {}
        local function put(token, item)
            token = token or "ALL"
            if not RAID_CLASS_COLORS or not RAID_CLASS_COLORS[token] then
                if token ~= "ALL" then token = "ALL" end
            end
            local g = groups[token]
            if not g then
                g = {}
                groups[token] = g
            end
            g[#g + 1] = item
        end



        local function RecordChip(rec)
            if not (rec and rec.alts and #rec.alts > 0) then return nil end
            if R:IsRecordNarrowed(rec) then
                return format(L["%d of %d IDs"], #R:LiveRecordIDs(rec), R:RecordIDCount(rec))
            end
            return format("+%d", #rec.alts)
        end








        local function putRecordChildren(token, rec, parentName)
            if not (expandedRecords[rec.id] and rec.alts and #rec.alts > 0) then return end
            local ids = { rec.id }
            for _, alt in ipairs(rec.alts) do ids[#ids + 1] = alt end
            local live = #R:LiveRecordIDs(rec)
            for idx, sid in ipairs(ids) do
                local nm, icon
                if C_Spell then
                    if C_Spell.GetSpellName then
                        local ok, v = pcall(C_Spell.GetSpellName, sid)
                        if ok and type(v) == "string" and v ~= "" then nm = v end
                    end
                    if C_Spell.GetSpellTexture then
                        local ok, t = pcall(C_Spell.GetSpellTexture, sid)
                        if ok and type(t) == "number" then icon = t end
                    end
                end
                local tracked = not R:IsSpellIDMuted(sid)
                put(token, {
                    child = true, rec = rec, id = sid,

                    name = R:FormatRankedName(sid, nm or rec.n),
                    icon = icon or FALLBACK_ICON,
                    chip = R:FormatSpellID(sid),
                    enabled = tracked,

                    sortName = parentName, sortID = rec.id, childIndex = idx,


                    lastLive = tracked and live <= 1,
                    tooltipID = sid,
                })
            end
        end

        local function matches(name)
            if searchText == "" then return true end
            return name:lower():find(searchText, 1, true) ~= nil
        end
        local function putRaw(id)






            local name, icon
            if C_Spell and C_Spell.GetSpellName then
                local ok, v = pcall(C_Spell.GetSpellName, id)
                if ok and type(v) == "string" and v ~= "" then name = v end
                local okT, t = pcall(C_Spell.GetSpellTexture, id)
                if okT and type(t) == "number" then icon = t end
                if not name and C_Spell.RequestLoadSpellData and not rawResolveTried[id] then




                    rawResolveTried[id] = true
                    pcall(C_Spell.RequestLoadSpellData, id)
                    if not rawResolveRepaint then
                        rawResolveRepaint = true
                        C_Timer.After(0.8, function()
                            rawResolveRepaint = nil
                            RefreshRight()
                        end)
                    end
                end
            end





            local nm = name or ("#" .. R:FormatSpellID(id))
            if matches(nm) then
                put("ALL", {
                    id = id, name = nm, icon = icon or FALLBACK_ICON,
                    chip = name and L["not in database"] or L["unknown ID"],

                    enabled = (selKind == "custom" and selKey)
                        and R:IsCustomSpellEnabled(selKey, id) or nil,
                    raw = true, tooltipID = id,
                })
            end
        end

        if isPreset then
            for _, rec in ipairs(R.ByCategory[selKey] or {}) do
                local name, icon = R:GetSpellDisplay(rec)
                if matches(name) then
                    put(rec.class, {
                        rec = rec, id = rec.id, name = R:FormatRankSpan(rec, name), icon = icon, sortName = name,
                        chip = RecordChip(rec),
                        enabled = R:IsSpellEnabled(selKey, rec),
                        tooltipID = rec.id,
                    })
                    putRecordChildren(rec.class, rec, name)
                end
            end



        else
            local f = R:GetCustomFilter(selKey)
            if f then
                for sid in pairs(f.spells) do
                    local rec = R.ByID[sid]
                    if rec then
                        local name, icon = R:GetSpellDisplay(rec)
                        if matches(name) then
                            put(rec.class, {
                                rec = rec, id = sid, name = R:FormatRankSpan(rec, name), icon = icon, sortName = name,
                                chip = RecordChip(rec),



                                enabled = R:IsCustomSpellEnabled(selKey, sid),
                                tooltipID = rec.id,
                            })
                            putRecordChildren(rec.class, rec, name)
                        end
                    else

                        putRaw(sid)
                    end
                end
                for rid in pairs(f.rawIDs) do
                    putRaw(rid)
                end
            end
        end










        for _, g in pairs(groups) do
            tsort(g, function(a, b)
                if (a.raw or false) ~= (b.raw or false) then return not a.raw end


                local an, bn = a.sortName or a.name, b.sortName or b.name
                if an ~= bn then return an < bn end
                local ai, bi = a.sortID or a.id, b.sortID or b.id
                if ai ~= bi then return ai < bi end
                return (a.childIndex or 0) < (b.childIndex or 0)
            end)
        end


        local y = 4
        local usedHeaders, usedRows, shown = 0, 0, 0
        local function RenderGroup(token)
            local g = groups[token]
            if not g or #g == 0 then return end

            usedHeaders = usedHeaders + 1
            local hdr = AcquireClassHeader(usedHeaders)
            hdr:ClearAllPoints()
            hdr:SetPoint("TOPLEFT", 6, -(y + 6))
            hdr:SetText(ClassDisplayName(token))
            local cc = token ~= "ALL" and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
            if cc then
                hdr:SetTextColor(cc.r, cc.g, cc.b)
            else
                hdr:SetTextColor(0.65, 0.65, 0.65)
            end
            y = y + CLASS_HEADER_H

            for _, item in ipairs(g) do
                usedRows = usedRows + 1
                shown = shown + 1
                local row = AcquireSpellRow(usedRows)
                BindSpellRow(row, y, item, isPreset)
                y = y + SPELL_ROW_H
            end
            y = y + 4
        end
        for _, token in ipairs(CLASS_ORDER) do
            RenderGroup(token)
        end
        RenderGroup("ALL")


        for j = usedHeaders + 1, #classHeaders do
            classHeaders[j]:Hide()
        end
        for j = usedRows + 1, #spellRows do
            spellRows[j]:Hide()
        end

        emptyText:SetShown(shown == 0)
        emptyText:SetText(searchText ~= "" and L["No results found"]
            or (isPreset and DF.IS_FOREVER and L["No built-in spell list on WoW Forever yet. Create a custom filter, then add spells by ID."])
            or L["This filter is empty."])

        scrollContent:SetHeight(mmax(1, y + 4))
    end

    RefreshAll = function()
        RefreshLeft()
        RefreshRight()




        RefreshChips()
        UpdateActionStates()



        if pickerHandle and pickerHandle:IsOpen() then
            if selKind == "custom" and selKey == pickerTarget and R:GetCustomFilter(pickerTarget) then
                pickerHandle:Refresh()
            else
                pickerHandle:Close()
            end
        end
    end
    pageRef._fdRefreshAll = RefreshAll







    searchBox.EditBox:HookScript("OnTextChanged", function(eb)
        local q = (eb:GetText() or ""):lower()
        if q == searchText then return end
        searchText = q
        RefreshRight()
    end)



    local themeListener = { UpdateTheme = function() RefreshAll() end }
    if not parent.ThemeListeners then parent.ThemeListeners = {} end
    tinsert(parent.ThemeListeners, themeListener)
    pageRef._fdThemeListener = themeListener





    local spacer = CreateFrame("Frame", nil, parent)
    spacer:SetSize(1, 1)
    spacer.layoutCol = "both"
    pageRef._fdSpacer = spacer
    if pageRef.children then
        tinsert(pageRef.children, spacer)
    end




    local function ResolvePanelHeight()
        local bannerH = (banner:GetHeight() > 0) and banner:GetHeight()
                        or (banner.layoutHeight or 34)
        local viewport = GUI.contentFrame and GUI.contentFrame:GetHeight() or 0



        local belowH = dbFreshLabel and BELOW_PANELS_H or 0

        local h = PANEL_H_MIN
        if viewport > 0 then
            local available = viewport - PANEL_CHROME_H - belowH - bannerH
            h = mmax(PANEL_H_MIN, mfloor(available * PANEL_H_FRACTION))
        end
        if h ~= PANEL_H then
            PANEL_H = h
            leftPanel:SetHeight(PANEL_H)
            rightArea:SetHeight(PANEL_H)
        end







        spacer.layoutHeight = PANEL_CHROME_H + bannerH + PANEL_H + belowH
    end
    pageRef._fdResolvePanelHeight = ResolvePanelHeight



    if GUI.contentFrame and not GUI.contentFrame._fdHeightHooked then
        GUI.contentFrame._fdHeightHooked = true
        GUI.contentFrame:HookScript("OnSizeChanged", function()
            local p = GUI.Pages and GUI.Pages["auras_filterdesigner"]
            if p and p._fdResolvePanelHeight then
                p._fdResolvePanelHeight()
                if p.RefreshStates then p:RefreshStates() end
            end
        end)
    end

    ResolvePanelHeight()
    RefreshAll()


























    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if pageRef._fdResolvePanelHeight then
                pageRef._fdResolvePanelHeight()
                if pageRef.RefreshStates then pageRef:RefreshStates() end
            end
        end)
    end
end
