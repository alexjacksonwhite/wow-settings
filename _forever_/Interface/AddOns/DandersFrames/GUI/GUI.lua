local addonName, DF = ...




















local L = DF.L
local format, rawget, rawset, tostring, type = string.format, rawget, rawset, tostring, type
local setmetatable = setmetatable

















local PICKER_KEYS = {
    saved  = "colorPickerSaved",
    recent = "colorPickerRecent",
    square = "colorPickerSquare",
}
local pickerStore = setmetatable({}, {
    __index = function(_, key)
        local mapped = PICKER_KEYS[key]
        if not mapped then return nil end
        return DandersFramesDB_v2 and DandersFramesDB_v2[mapped]
    end,
    __newindex = function(t, key, value)
        local mapped = PICKER_KEYS[key]
        if not mapped then return rawset(t, key, value) end
        if not DandersFramesDB_v2 then DandersFramesDB_v2 = {} end
        DandersFramesDB_v2[mapped] = value
    end,
})





local GUI
GUI = LibStub("DandersUI-1.0"):NewHost("DandersFrames", {
    L = L,

    print = function(msg) DF:Say(tostring(msg)) end,
    error = function(msg)
        if DF:DebugActive("GUI") then DF:DebugError("GUI", "%s", tostring(msg)) end
    end,


    getFontSetting = function()
        if not DF.db then return "DF Roboto SemiBold", "" end
        return DF.db.settingsFont or "DF Roboto SemiBold", DF.db.settingsFontOutline or ""
    end,
    resolveFontPath = function(name) return DF:GetFontPath(name) end,



    safeSetFont = function(obj, name, size, flags)
        if not DF.SafeSetFont then return false end
        DF:SafeSetFont(obj, name, size, flags)
        return true
    end,
    fontFamily = function(path, outline, size)
        return DF.GetSettingsFontFamilyName and DF:GetSettingsFontFamilyName(path, outline, size)
    end,


    getScale = function()
        local ws = DF.GetWindowState and DF:GetWindowState()
        return (ws and ws.scale) or 1
    end,


    accentFor = function(isRaid) return GUI.GetThemeColorFor(isRaid) end,


    tipStore = function()
        if not DandersFramesDB_v2 then return nil end
        DandersFramesDB_v2.hiddenTips = DandersFramesDB_v2.hiddenTips or {}
        return DandersFramesDB_v2.hiddenTips
    end,

    tipMode = function()
        local g = DF.GetGlobalDB and DF:GetGlobalDB()
        return (g and g.pageTips) or "show"
    end,
    onPopupOpen = function() DF:ClearSettingHighlights() end,






    getOverrideState = function(db, key)
        if not key or type(key) ~= "string" then return "none" end




        local D = DF.Defaults
        if db and D and D.GetAdapter and D:GetAdapter(db) then return "none" end
        if GUI.SelectedMode ~= "raid" then return "none" end
        local AP = DF.AutoProfilesUI
        if not AP then return "none" end
        if db and rawget(db, "_skipOverrideIndicators") then return "none" end
        local editing = AP:IsEditing()
        local runtime = AP:IsOverriddenByRuntime(key)
        if not editing and not runtime then return "none" end
        if runtime and not editing then
            return "runtime", AP:GetRuntimeGlobalValue(key)
        end
        if AP:IsSettingOverridden(key) then
            return "overridden", AP:GetGlobalValue(key)
        end
        return "editing", AP:GetGlobalValue(key)
    end,







    isModifiedDefault = function(db, key)
        local D = DF.Defaults
        if not (D and key) then return false end
        return D:IsModified(db, key)
    end,







    getDefaultValue = function(db, key)
        local D = DF.Defaults
        if not (D and D.GetDefaultFor and key) then return nil end
        local v = D:GetDefaultFor(db, key)
        if type(v) == "table" then return DF:DeepCopy(v) end
        return v
    end,




    isPresetBaseline = function(db, key)
        return key ~= nil and DF.DEFAULT_BASELINES ~= nil and DF.DEFAULT_BASELINES[key] ~= nil
    end,



    resetOverride = function(db, key)

        local D = DF.Defaults
        if db and key and D and D.ResetOverride and D:ResetOverride(db, key) then
            return db[key]
        end
        local AP = DF.AutoProfilesUI
        if not AP or not key then return nil end
        AP:ResetProfileSetting(key)
        local globalVal = AP:GetGlobalValue(key)
        if db then db[key] = globalVal end
        return globalVal
    end,




    interceptWrite = function(db, key, value)
        if not key then return false end






        local SU = DF.SettingsUndo
        if SU then SU:OnInterceptWrite(db, key, value) end
        if GUI.SelectedMode ~= "raid" then return false end






        if not db or not (DF.db and (db == DF.db.raid or db == DF._realRaidDB)) then return false end
        local AP = DF.AutoProfilesUI
        if not AP then return false end
        return AP:HandleRuntimeWrite(key, value) and true or false
    end,

















    onSettingWritten = function(db, key, value, label, applyFn)
        local AP = DF.AutoProfilesUI
        if AP and key and AP:IsEditing() then
            AP:SetProfileSetting(key, value)
        end
        local SU = DF.SettingsUndo
        if SU then SU:OnSettingWritten(db, key, value, label, applyFn) end
    end,

    onIndicatorsRefreshed = function()
        local AP = DF.AutoProfilesUI
        if AP and AP.RefreshTabOverrideStars then AP:RefreshTabOverrideStars() end
    end,










    refresh    = function() DF:ThrottledUpdateAll() end,
    refreshNow = function() DF:UpdateAll() end,




    onDragStart = function(lightFn, name, previewMode)
        DF:OnSliderDragStart(lightFn, name, previewMode)
        local SU = DF.SettingsUndo
        if SU then SU:OnDragStart() end
    end,
    onDragStop  = function()
        DF:OnSliderDragStop()
        local SU = DF.SettingsUndo
        if SU then SU:OnDragStop() end
    end,
    isDragging  = function() return DF.sliderDragging and true or false end,




    registerSearch = function(kind, label, key, widget, meta)
        local Search = DF.Search
        if not Search then return end
        meta = meta or {}
        local entry
        if kind == "slider" and Search.RegisterSlider then
            entry = Search:RegisterSlider(label, key, meta.minVal, meta.maxVal, meta.step, nil, meta.callback)
        elseif kind == "dropdown" and Search.RegisterDropdown then
            entry = Search:RegisterDropdown(label, key, meta.options, nil, meta.callback)
        end
        if entry then
            widget.searchEntry = entry


            if Search.LinkSourceWidget then Search:LinkSourceWidget(widget) end
        end
    end,











    pickerStore = function() return pickerStore end,







    pickerTitle = function() return L["DandersFrames Color Picker"] end,


    debug = function(cat) return DF:MakeDebugPrinter(cat) end,








    getSettingsDB = function()


        local page = GUI.StatesPage
        if not page then
            local name = GUI.CurrentPageName
            page = name and GUI.Pages and GUI.Pages[name]
        end
        local own = page and GUI.PageBuildDb and GUI.PageBuildDb(page)
        if own then return own end
        return DF.db and DF.db[GUI.SelectedMode]
    end,




    onSectionToggled = function(key, expanded)



        if DF.AuraDesigner_IsPageShown and not DF:AuraDesigner_IsPageShown() then return end
        if DF.AuraDesigner_RefreshPage then DF:AuraDesigner_RefreshPage() end
    end,




    scrollToSection = function(page, section)
        if DF.Search and DF.Search.ScrollToSection then
            return DF.Search:ScrollToSection(page, section)
        end
    end,
})
DF.GUI = GUI






















GUI:SetSurfaceStyle(GUI.SurfaceStyle)












function GUI:DebugDumpWidths()
    local page = GUI.CurrentPageName and GUI.Pages[GUI.CurrentPageName]
    if not page or not page.children then
        DF:Say("GUI width", "no built page on screen", "WARN")
        return
    end
    local content = GUI.contentFrame and GUI.contentFrame:GetWidth() or -1
    local o = DF:Out("GUI Width", ("page '%s'"):format(GUI.CurrentPageName))
    o:Section("Widths")
    o:Field("content frame", ("%.0f"):format(content), content > 0 and "GOOD" or "BAD")
    o:Field("scroll child", ("%.0f"):format(page.child and page.child:GetWidth() or -1), "NEUTRAL")

    o:Section("Widgets")
    local bad = 0
    local function flag(w, limit)
        if not w or w <= 0 then bad = bad + 1; return "|cffff4444 <== NON-POSITIVE|r" end
        if limit and w < limit - 1 then bad = bad + 1; return "|cffffcc00 <== NARROW|r" end
        return ""
    end
    for i, widget in ipairs(page.children) do
        if widget.isSettingsGroup then
            local gw = widget:GetWidth() or 0




            local inner = GUI.GroupInnerWidth and GUI:GroupInnerWidth(widget)
                          or (gw - (widget.padding or 10) * 2)
            print(("  [%d] group  w=%.0f inner=%.0f col=%s shown=%s%s")
                :format(i, gw, inner, tostring(widget.layoutCol), tostring(widget:IsShown()), flag(gw)))
            for j, entry in ipairs(widget.groupChildren or {}) do
                local c = entry.widget
                local cw = c and c:GetWidth() or 0
                print(("      (%d) w=%.0f h=%.0f shown=%s%s")
                    :format(j, cw, entry.height or -1, tostring(c and c:IsShown()), flag(cw, inner)))
            end
        else
            local w = widget:GetWidth() or 0
            print(("  [%d] widget w=%.0f col=%s shown=%s%s")
                :format(i, w, tostring(widget.layoutCol), tostring(widget:IsShown()), flag(w)))
        end
    end
    o:Section("Result")
    o:Field("suspect frames", bad, bad > 0 and "WARN" or "GOOD")
    o:Siblings("guiwidth")
end















DF.SECTION_PREFIXES = {



    auras_buffs                  = { "buff", "showBuffs", "directBuff", "buffFilterSelection" },
    auras_debuffs                = { "debuff", "showDebuffs", "directDebuff", "debuffBlacklist" },
    auras_defensiveicon          = { "defensiveIcon", "defensiveFilterSelection", "defensiveSortOrder", "defensiveDurationBar", "defensiveBar" },
    auras_dispel                 = { "dispel" },








    auras_filterdesigner         = {},
    auras_missingbuffs           = { "missingBuff" },
    bars_absorb                  = { "absorbBar", "healAbsorb" },
    bars_healpred                = { "healPrediction" },
    bars_health                  = { "healthColor", "healthOrientation", "healthTexture", "classColor", "smoothBars", "background", "missingHealth", "reducedMaxHealth" },
    bars_resource                = { "resourceBar" },


    display_fading               = { "frameFade", "rangeFade", "rangeCheck", "rangeUpdate", "oor", "fadeDead", "healthFade", "hf" },
    display_pets                 = { "pet" },
    display_tooltips             = { "tooltip" },
    display_visibility           = { "soloMode", "hidePlayerFrame", "restedIndicator" },


    general_fonts                = {},
    general_frame                = { "frame", "permanentMover", "border", "anchor" },
    general_labels               = { "groupLabel" },
    general_pinnedframes         = { "pinnedFrames" },
    general_sorting              = { "sort", "useFrameSort", "selfPosition", "rolePriority", "classPriority" },
    indicators_highlights        = { "selectionHighlight", "hoverHighlight", "aggroHighlight", "aggro" },
    indicators_icons             = { "roleIcon", "leaderIcon", "raidTargetIcon", "readyCheckIcon", "summonIcon", "resurrectionIcon", "phasedIcon", "afkIcon", "vehicleIcon", "raidRoleIcon", "bgCarrierIcon", "combatIcon", "statusIconFont", "statusIconFontSize", "statusIconFontOutline" },
    indicators_personal_targeted = { "personalTargeted" },
    indicators_targetedlist      = { "targetedList" },
}

DF.SectionRegistry = DF.SectionRegistry or {}



for pageId, prefixes in pairs(DF.SECTION_PREFIXES) do
    if DF.SectionRegistry[pageId] == nil then
        DF.SectionRegistry[pageId] = prefixes
    end
end















GUI.WindowDefaults = { width = 700, height = 600, minWidth = 580, minHeight = 440 }





GUI.SelectedMode = "party"

local C_ACCENT = GUI.Colors.accent
local C_RAID   = GUI.Colors.raid






local function GetThemeColorFor(isRaid)
    if isRaid then return C_RAID else return C_ACCENT end
end
GUI.GetThemeColorFor = GetThemeColorFor











local function GetThemeColor()
    return GUI:GetAccent()
end
GUI.GetThemeColor = GetThemeColor


GUI:SetAccent(GetThemeColorFor(false))













GUI.GlobalAccent = { r = 0.25, g = 0.78, b = 0.85, a = 1 }
GUI.GlobalPages = {
    general_settings      = true,
    general_integrations  = true,
    general_fonts         = true,
    general_nicknames     = true,
    display_classcolors   = true,
    auras_filterdesigner  = true,
    debug_console         = true,
}
GUI.GlobalView = false

function GUI.IsGlobalPage(name)
    return name ~= nil and GUI.GlobalPages[name] == true
end











GUI.ProfilesPages = {
    profiles_manage       = true,
    profiles_spec         = true,
    profiles_auto         = true,
    profiles_clickcast    = true,
    profiles_importexport = true,
    profiles_changed      = true,
}
GUI.ProfilesView = false

function GUI.IsProfilesPage(name)
    return name ~= nil and GUI.ProfilesPages[name] == true
end







GUI.ProfilesPageAccents = {
    profiles_auto      = function() return GetThemeColorFor(true) end,
    profiles_clickcast = function() return GUI.ClicksAccent or GUI.GlobalAccent end,
}

function GUI.ProfilesAccentFor(page)
    local f = page and GUI.ProfilesPageAccents[page]
    return f and f() or GUI.GlobalAccent
end




function GUI.CurrentAccent(page)
    if GUI.ProfilesView then return GUI.ProfilesAccentFor(page or GUI.CurrentPageName) end

    if GUI.ModuleView and GUI.GetModule then
        local def = GUI:GetModule(GUI.ModuleView)
        local acc = def and def.accent
        if type(acc) == "function" then acc = acc() end
        if acc then return acc end
    end
    if GUI.GlobalView then return GUI.GlobalAccent end
    return GetThemeColorFor(GUI.SelectedMode == "raid")
end





GUI.NewTabs = {
    ["text_designer"] = true,
    ["general_nicknames"] = true,
}






GUI.NewSections = {
}



GUI.pendingSectionBadges = {}

















DF.GUIPageProviders = DF.GUIPageProviders or {}
GUI.ModulePageOwner = GUI.ModulePageOwner or {}
GUI.ModuleView = nil







GUI.AlwaysAccessiblePages = {
    ["general_settings"]             = true,
    ["profiles_manage"]              = true,
    ["profiles_importexport"]        = true,






    ["profiles_changed"]             = true,
    ["debug_console"]                = true,
    ["indicators_targetedlist"]      = true,
    ["indicators_personal_targeted"] = true,
}




local PixelsPerUnit = GUI._priv.PixelsPerUnit
local S = GUI._state







local GAP_SESSION = date and date("%Y-%m-%d %H:%M:%S") or "?"


















local function PixelOffsetOf(v, ppu)
    if not v or not ppu then return nil end
    local px = v * ppu
    return px - math.floor(px + 0.5)
end

local function DescribeFrame(f)

    for _, key in ipairs({ "label", "title", "titleText", "Text", "header" }) do
        local o = f[key]
        if type(o) == "table" and o.GetText then
            local t = o:GetText()
            if t and t ~= "" then return t end
        end
    end
    if f.GetRegions then
        for _, r in ipairs({ f:GetRegions() }) do
            if r.GetObjectType and r:GetObjectType() == "FontString" then
                local t = r:GetText()
                if t and t ~= "" then return t end
            end
        end
    end
    return (f.GetObjectType and f:GetObjectType()) or "Frame"
end









local function CollectBorderedFrames(root, out, depth)
    if not root or depth > 10 then return out end
    for _, child in ipairs({ root:GetChildren() }) do
        if child:IsShown() then
            local bd = child.GetBackdrop and child:GetBackdrop()
            if (bd and bd.edgeFile) or child._pxBorder then out[#out + 1] = child end
            CollectBorderedFrames(child, out, depth + 1)
        end
    end
    return out
end












local function FindTopRowOverlaps(box)
    local out = {}
    local top, bL, bR = box:GetTop(), box:GetLeft(), box:GetRight()
    local parent = box:GetParent()
    if not (top and bL and bR and parent) then return out end

    local band = 1.5 / (PixelsPerUnit(box) or 1)
    for _, sib in ipairs({ parent:GetChildren() }) do
        if sib ~= box and sib.IsShown and sib:IsShown() then
            local sT, sB, sL, sR = sib:GetTop(), sib:GetBottom(), sib:GetLeft(), sib:GetRight()
            if sT and sB and sL and sR
                and sB <= top + band and sT >= top - band
                and sR > bL and sL < bR then
                out[#out + 1] = ("%s(lvl%d)"):format(
                    DescribeFrame(sib):sub(1, 16), sib:GetFrameLevel() or 0)
            end
        end
    end
    return out
end

function GUI.PixelCheck()
    local page, pageName
    for name, p in pairs(GUI.Pages or {}) do
        if p.IsShown and p:IsShown() then page, pageName = p, name; break end
    end
    if not page then
        DF:Say("Pixel check", "no settings page is open", "WARN")
        return
    end

    local ppu = PixelsPerUnit(page)
    if not ppu then
        DF:Say("Pixel check", "scale unresolved — is the window shown?", "WARN")
        return
    end

    local scroll = page.GetVerticalScroll and page:GetVerticalScroll() or 0
    local scrollOff = PixelOffsetOf(scroll, ppu)
    local clipTop = page:GetTop()

    local o = DF:Out("Pixel Check", ("page %s"):format(tostring(pageName)))
    o:Section("Scale")
    o:Field("effective scale", ("%.4f"):format(page:GetEffectiveScale() or 0), "NEUTRAL")
    o:Field("px per unit", ("%.4f"):format(ppu), "NEUTRAL")

    o:Section("Scroll")




    o:Field("offset", ("%.3f  (%.2f px off grid)"):format(scroll, scrollOff or 0), "NEUTRAL")
    o:Line("Off-grid here is expected — nothing quantises the scroll offset.", "NEUTRAL")








    local dPageTop = PixelOffsetOf(page:GetTop(), ppu)
    local dPageBot = PixelOffsetOf(page:GetBottom(), ppu)
    local dPageH   = PixelOffsetOf(page:GetHeight(), ppu)



    local badTop = dPageTop and math.abs(dPageTop) > 0.05
    local badBot = dPageBot and math.abs(dPageBot) > 0.05
    o:Section("Viewport", "the clip edge")
    o:Field("offsets", ("top%+.2f  bot%+.2f  h%+.2f"):format(dPageTop or 0, dPageBot or 0, dPageH or 0),
        (badTop or badBot) and "BAD" or "GOOD")
    if badTop or badBot then
        o:Line(("Clip edge OFF-GRID (%s) — it shaves a partial row off whatever rests against it."):format(
            badTop and (badBot and "top and bottom" or "top") or "bottom"), "BAD")
    end
    local kid = page.child or (page.GetScrollChild and page:GetScrollChild())
    if kid then
        local kppu = PixelsPerUnit(kid) or ppu
        local kidBad = math.abs(PixelOffsetOf(kid:GetTop(), kppu) or 0) > 0.05
        o:Field("scroll child", ("top%+.2f  w%+.2f"):format(
            PixelOffsetOf(kid:GetTop(), kppu) or 0, PixelOffsetOf(kid:GetWidth(), kppu) or 0),
            kidBad and "BAD" or "GOOD")
        if kidBad then
            o:Line("Content is positioned against this, so every box inherits its phase.", "BAD")
        end
    end





    local function KindOf(f)
        if f.LayoutChildren then return "BOX" end
        if f.slider then return "slider" end
        return (f.GetObjectType and f:GetObjectType()) or "frame"
    end

    local frames = CollectBorderedFrames(page.child or page, {}, 0)
    local rows, offGrid, nearClip = {}, 0, 0
    local byKind = {}
    for _, f in ipairs(frames) do
        local top, bottom, h = f:GetTop(), f:GetBottom(), f:GetHeight()
        local fppu = PixelsPerUnit(f) or ppu
        local dTop = PixelOffsetOf(top, fppu)
        local dBot = PixelOffsetOf(bottom, fppu)
        local dH   = PixelOffsetOf(h, fppu)

        local clipGap = (top and clipTop) and ((clipTop - top) * fppu) or nil
        if dTop and math.abs(dTop) > 0.05 then offGrid = offGrid + 1 end
        if clipGap and clipGap > -1.5 and clipGap < 1.5 then nearClip = nearClip + 1 end













        local bdInfo = f.GetBackdrop and f:GetBackdrop()
        local edgeUnits = bdInfo and bdInfo.edgeSize or nil




        local edgePx = edgeUnits and (edgeUnits * fppu) or f._pxDevicePx or nil
        local edgeFrac = edgePx and (edgePx - math.floor(edgePx + 0.5)) or nil




        local borderA
        if f.GetBackdropBorderColor then
            local _, _, _, a = f:GetBackdropBorderColor()
            borderA = a
        end
        local kind = KindOf(f)
        local bad = (dTop and math.abs(dTop) > 0.05) or false
        local k = byKind[kind]
        if not k then k = { n = 0, bad = 0 }; byKind[kind] = k end
        k.n = k.n + 1
        if bad then k.bad = k.bad + 1 end
        rows[#rows + 1] = {
            label = DescribeFrame(f), kind = kind, bad = bad,
            frame = f, level = f.GetFrameLevel and f:GetFrameLevel() or nil,
            dTop = dTop or 0, dBot = dBot or 0,
            dH = dH or 0, clipGap = clipGap,
            edgePx = edgePx, edgeFrac = edgeFrac, alpha = borderA,
            score = math.max(math.abs(dTop or 0),
                             (clipGap and math.abs(clipGap) < 1.5) and 1 or 0),
        }
    end

    table.sort(rows, function(a, b) return a.score > b.score end)
    o:Section("Bordered frames", #rows)
    o:Field("off-grid top", offGrid, offGrid > 0 and "BAD" or "GOOD")
    o:Field("within 1px of the clip edge", nearClip, nearClip > 0 and "WARN" or "GOOD")



    local kindLine = {}
    for kind, k in pairs(byKind) do
        kindLine[#kindLine + 1] = ("%s %d/%d"):format(kind, k.bad, k.n)
    end
    table.sort(kindLine)
    o:Field("by kind (bad/total)", table.concat(kindLine, "  "), "NEUTRAL")

    local function emit(r)
        local flag = ""
        if r.bad then flag = " |cffff6060OFF-GRID|r" end
        if r.clipGap and math.abs(r.clipGap) < 1.5 then flag = flag .. " |cffffaa00AT-CLIP|r" end

        if r.edgeFrac and math.abs(r.edgeFrac) > 0.05 then flag = flag .. " |cffff6060SOFT-EDGE|r" end
        if r.alpha and r.alpha < 0.15 then flag = flag .. " |cffffaa00FAINT|r" end
        print(("    [%s] %-22s top%+.2f bot%+.2f h%+.2f edge=%s a=%s clip=%s%s"):format(
            r.kind:sub(1, 6), r.label:sub(1, 22), r.dTop, r.dBot, r.dH,
            r.edgePx and ("%.2fpx"):format(r.edgePx) or "n/a",
            r.alpha and ("%.2f"):format(r.alpha) or "n/a",
            r.clipGap and ("%.1f"):format(r.clipGap) or "n/a", flag))
    end



    local boxes = 0
    for _, r in ipairs(rows) do if r.kind == "BOX" then boxes = boxes + 1 end end
    if boxes > 0 then
        o:Section("Section boxes", boxes .. " — the outlines around each section")
        local shown = 0
        for _, r in ipairs(rows) do
            if r.kind == "BOX" and shown < 10 then
                emit(r)


                local over = r.frame and FindTopRowOverlaps(r.frame) or {}
                if #over > 0 then
                    print(("           |cffff6060^ COVERED BY:|r %s  (box is lvl%s)")
                        :format(table.concat(over, ", "), tostring(r.level)))
                end
                shown = shown + 1
            end
        end
    else
        o:Section("Section boxes")
        o:Line("None found on this page.", "WARN")
    end

    o:Section("Worst overall")
    o:Line("topOff/botOff/heightOff are px from the grid; clip is px below the viewport top.", "NEUTRAL")
    for i = 1, math.min(#rows, 10) do emit(rows[i]) end
    print("  |cff808080Read: OFF-GRID = geometry. SOFT-EDGE = the edge is a fractional number of device px wide, so it bleeds into the next row -- a box can be a perfect 0.00 and still lose its border this way. FAINT = so little alpha that any split is invisible.|r")
    print("  |cff808080Nothing is corrected at runtime any more. Every widget gets its whole-pixel numbers from its FACTORY at construction (nudging them afterwards is what made chained button rows drift), so an off-grid row after a scale change is expected and is not a bug. What still matters here is SOFT-EDGE and FAINT.|r")





    DandersFramesDebugDB = DandersFramesDebugDB or {}
    if DandersFramesDebugDB.pixelSession ~= GAP_SESSION then
        DandersFramesDebugDB.pixelcheck = nil
        DandersFramesDebugDB.pixelSession = GAP_SESSION
    end
    DandersFramesDebugDB.pixelcheck = DandersFramesDebugDB.pixelcheck or {}
    local pdump = {
        when = date("%Y-%m-%d %H:%M:%S"),
        ppu = ppu, scroll = scroll,
        viewTop = dPageTop, viewBot = dPageBot, viewH = dPageH,
        rows = {},
    }
    for i, r in ipairs(rows) do
        pdump.rows[i] = {
            label = tostring(r.label):sub(1, 40), kind = r.kind,
            dTop = r.dTop, dBot = r.dBot, dH = r.dH,
            edgePx = r.edgePx, alpha = r.alpha, clipGap = r.clipGap,
            level = r.level,


            top = r.frame and r.frame:GetTop() or nil,
            bottom = r.frame and r.frame:GetBottom() or nil,
            height = r.frame and r.frame:GetHeight() or nil,
            width = r.frame and r.frame:GetWidth() or nil,
            points = r.frame and r.frame:GetNumPoints() or nil,
        }
    end



    local key, n = tostring(pageName), 1
    while DandersFramesDebugDB.pixelcheck[key] do
        n = n + 1
        key = ("%s #%d"):format(tostring(pageName), n)
    end
    DandersFramesDebugDB.pixelcheck[key] = pdump
    print(("  |cff00ff00saved|r %d rows to DandersFramesDebugDB.pixelcheck[\"%s\"] -- |cffffcc00/reload to flush.|r")
        :format(#rows, key))
end

























function GUI.NavProbe(seconds)
    local container = GUI.tabContainer
    if not (container and container:IsVisible()) then
        DF:Say("the settings window is not open.")
        return
    end
    local ppu = PixelsPerUnit(container) or 1



    local rows = {}
    for _, catName in ipairs(GUI.CategoryOrder or {}) do
        local cat = GUI.Categories and GUI.Categories[catName]
        if cat and cat:IsShown() then
            rows[#rows + 1] = { f = cat, label = "[" .. tostring(catName) .. "]" }
            for _, btn in ipairs(cat.children or {}) do
                if btn:IsShown() then
                    rows[#rows + 1] = { f = btn, label = DescribeFrame(btn) }
                end
            end
        end
    end

    local o = DF:Out("Nav Probe")
    o:Section("Rows")
    o:Field("visible", #rows, #rows > 0 and "GOOD" or "WARN")
    o:Field("px per unit", ("%.4f"):format(ppu), "NEUTRAL")







    local chain, node = {}, container
    while node and #chain < 6 do
        local t = node:GetTop()
        chain[#chain + 1] = ("%s top%+.2f"):format(
            (node.GetObjectType and node:GetObjectType() or "?"):sub(1, 6),
            PixelOffsetOf(t, PixelsPerUnit(node) or ppu) or 0)
        node = node:GetParent()
    end
    print("  chain (row -> window): " .. table.concat(chain, " | "))




    local overlaps, bands = 0, 0
    for i, r in ipairs(rows) do
        local f = r.f
        local top, bot, h = f:GetTop(), f:GetBottom(), f:GetHeight()
        local dTop = PixelOffsetOf(top, ppu) or 0
        local dH = PixelOffsetOf(h, ppu) or 0
        local gap
        if i > 1 then
            local prevBot = rows[i - 1].f:GetBottom()
            if prevBot and top then gap = (prevBot - top) * ppu end
        end
        local flag = ""
        if gap and gap < -0.05 then flag = " |cffff6060OVERLAPS ABOVE|r"; overlaps = overlaps + 1
        elseif gap and gap > 1.05 then flag = " |cffffaa00DEAD BAND|r"; bands = bands + 1 end
        if math.abs(dTop) > 0.05 or math.abs(dH) > 0.05 then
            flag = flag .. " |cffffaa00OFF-GRID|r"
        end
        print(("    %-24s top%+.2f h%+.2f gap=%s lvl%d%s"):format(
            r.label:sub(1, 24), dTop, dH,
            gap and ("%.2fpx"):format(gap) or "n/a",
            f:GetFrameLevel() or 0, flag))
    end
    print(("  %d overlapping rows, %d dead bands between rows"):format(overlaps, bands))


    S.navTrace = S.navTrace or CreateFrame("Frame")
    S.navTrace:SetScript("OnUpdate", nil)
    local dur = tonumber(seconds) or 8
    local elapsed, frames, events = 0, 0, 0
    local lastLit, lastFocus = nil, nil
    print(("  |cff00ff00tracing for %ds|r -- sweep the cursor across the nav list now."):format(dur))

    S.navTrace:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        frames = frames + 1







        local lit = {}
        local hl = GUI.navHover
        if hl and hl:IsShown() and hl.owner then
            local _, _, _, a = hl:GetBackdropColor()
            if a and a > 0.01 then
                for _, r in ipairs(rows) do
                    if r.f == hl.owner then lit[#lit + 1] = r.label:sub(1, 18) break end
                end
            end
        end
        local litKey = table.concat(lit, "+")



        local focus = "-"
        local foci = GetMouseFoci and GetMouseFoci()
        local top = (foci and foci[1]) or (GetMouseFocus and GetMouseFocus())
        if top then
            for _, r in ipairs(rows) do if r.f == top then focus = r.label:sub(1, 18) break end end
            if focus == "-" then
                focus = "<" .. ((top.GetObjectType and top:GetObjectType()) or "?") .. ">"
            end
        end

        if litKey ~= lastLit or focus ~= lastFocus then
            events = events + 1
            if events <= 120 then
                print(("    f%-5d t=%.3f  lit=%-24s focus=%s%s"):format(
                    frames, elapsed,
                    (litKey ~= "" and litKey or "(none)"),
                    focus,
                    (#lit > 1) and " |cffff6060TWO LIT|r"
                        or ((litKey == "" and focus ~= "-") and " |cffffaa00FOCUS BUT UNLIT|r" or "")))
            end
            lastLit, lastFocus = litKey, focus
        end

        if elapsed >= dur then
            S.navTrace:SetScript("OnUpdate", nil)
            print(("  |cff00ff00navprobe done|r -- %d frames, %d state changes%s"):format(
                frames, events, events > 120 and " (first 120 shown)" or ""))
            print("  |cff808080Read: one enter + one leave per row = clean, look elsewhere. Repeated flips inside one crossing = focus thrash. TWO LIT = a stale plate. lit=(none) with focus on a row = the handler did not fire.|r")
        end
    end)
end


























local function ContentExtent(f)
    local top, bottom
    local function acc(o)
        if not o or not o.IsShown or not o:IsShown() then return end







        if o.GetObjectType and o:GetObjectType() == "FontString" then
            local s = o:GetText()
            if s == nil or s == "" then return end
        end
        if o.GetAlpha and (o:GetAlpha() or 1) <= 0.01 then return end
        local t, b = o:GetTop(), o:GetBottom()
        if t and b then
            top = (top and math.max(top, t)) or t
            bottom = (bottom and math.min(bottom, b)) or b
        end
    end
    if f.GetRegions then for _, r in ipairs({ f:GetRegions() }) do acc(r) end end
    if f.GetChildren then for _, c in ipairs({ f:GetChildren() }) do acc(c) end end
    return top, bottom
end



local function CollectGroups(root, out, depth)
    if not root or (depth or 0) > 8 then return out end
    if root.groupChildren and root.IsShown and root:IsShown() then out[#out + 1] = root end
    if root.GetChildren then
        for _, c in ipairs({ root:GetChildren() }) do
            if c.IsShown and c:IsShown() then CollectGroups(c, out, (depth or 0) + 1) end
        end
    end
    return out
end

function GUI.GapCheck(mode)
    if mode == "clear" then
        DandersFramesDebugDB = DandersFramesDebugDB or {}
        DandersFramesDebugDB.gapcheck = nil
        DF:Say("saved capture cleared (/reload to flush).")
        return
    end

    local page, pageName
    for name, p in pairs(GUI.Pages or {}) do
        if p.IsShown and p:IsShown() then page, pageName = p, name break end
    end
    if not page then
        DF:Say("Gap check", "no settings page is open", "WARN")
        return
    end

    local groups = CollectGroups(page.child or page, {}, 0)
    local rows, byKind, pairs_, nRows = {}, {}, {}, 0

    for _, group in ipairs(groups) do
        local prev
        for _, entry in ipairs(group.groupChildren or {}) do
            local w = entry.widget
            if w and w.IsShown and w:IsShown() and entry.height then
                local slotTop = w:GetTop()
                local cTop, cBot = ContentExtent(w)
                if slotTop and cTop and cBot then




                    local slotBot = slotTop - entry.height
                    local kind = w.rowKind or (w.LayoutChildren and "group")
                        or (w.GetObjectType and w:GetObjectType()) or "?"
                    local r = {
                        kind    = kind,
                        label   = (w.GetText and w:GetText()) or (w.Text and w.Text.GetText and w.Text:GetText()) or kind,
                        slot    = entry.height,
                        content = cTop - cBot,
                        padTop  = slotTop - cTop,
                        padBot  = cBot - slotBot,






                        cTop    = cTop,
                        cBot    = cBot,



                        slotTop  = slotTop,
                        tight    = w._rowTightened or false,
                        nextKind = w._rowNextKind,
                    }
                    nRows = nRows + 1
                    rows[#rows + 1] = r

                    local k = byKind[kind]
                    if not k then k = { n = 0, slot = 0, content = 0, padTop = 0, padBot = 0 } byKind[kind] = k end
                    k.n, k.slot, k.content = k.n + 1, k.slot + r.slot, k.content + r.content
                    k.padTop, k.padBot = k.padTop + r.padTop, k.padBot + r.padBot




                    if prev then
                        local gap = prev.cBot - r.cTop
                        local key = ("%s -> %s"):format(prev.kind, kind)
                        local p = pairs_[key]
                        if not p then p = { n = 0, sum = 0, min = gap, max = gap } pairs_[key] = p end
                        p.n, p.sum = p.n + 1, p.sum + gap
                        p.min, p.max = math.min(p.min, gap), math.max(p.max, gap)
                    end
                    prev = r
                end
            end
        end
    end

    if nRows == 0 then
        local o = DF:Out("Gap Check", "page " .. tostring(pageName))
        o:Line("No measurable rows — is everything collapsed?", "WARN")
        o:Siblings("gapcheck")
        return
    end

    local o = DF:Out("Gap Check", "page " .. tostring(pageName))
    o:Section("Measured", "UI units")
    o:Field("groups", #groups, "NEUTRAL")
    o:Field("rows", nRows, "NEUTRAL")

    o:Section("Per kind")
    o:Line("slot is what RowHeight hands out; content is what it actually draws.", "NEUTRAL")
    local kinds = {}
    for kind in pairs(byKind) do kinds[#kinds + 1] = kind end
    table.sort(kinds, function(a, b) return (byKind[a].padBot / byKind[a].n) > (byKind[b].padBot / byKind[b].n) end)
    for _, kind in ipairs(kinds) do
        local k = byKind[kind]
        print(("    %-12s n=%-3d slot %5.1f  content %5.1f  padTop %4.1f  |cffffcc00padBottom %4.1f|r")
            :format(kind, k.n, k.slot / k.n, k.content / k.n, k.padTop / k.n, k.padBot / k.n))
    end





    local tightened, compactRows, breakers = 0, 0, {}
    for _, r in ipairs(rows) do
        if GUI.RowCompact[r.kind] then
            compactRows = compactRows + 1
            if r.tight then
                tightened = tightened + 1
            elseif r.nextKind then
                breakers[r.nextKind] = (breakers[r.nextKind] or 0) + 1
            end
        end
    end
    if compactRows > 0 then
        local why = {}
        for k, n in pairs(breakers) do why[#why + 1] = ("%s x%d"):format(k, n) end
        table.sort(why)
        print(("  compact-run tightening: |cffffcc00%d/%d|r compact rows closed up%s")
            :format(tightened, compactRows,
                #why > 0 and ("  |cff808080(run broken by: %s)|r"):format(table.concat(why, ", ")) or ""))
    end

    print("  gaps between stacked rows (padBottom above + padTop below) -- widest first:")
    local keys = {}
    for key in pairs(pairs_) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b) return (pairs_[a].sum / pairs_[a].n) > (pairs_[b].sum / pairs_[b].n) end)
    for _, key in ipairs(keys) do
        local p = pairs_[key]
        local avg = p.sum / p.n



        local spread = (p.max - p.min > 0.5)
            and ("  |cffff6060varies %.1f..%.1f|r"):format(p.min, p.max) or ""
        print(("    %6.1f  %-26s x%d%s"):format(avg, key, p.n, spread))
    end

    if mode == "all" then
        print("  every row, in layout order:")
        for _, r in ipairs(rows) do
            print(("    %-12s %-22s slot %5.1f  content %5.1f  padTop %4.1f  padBottom %4.1f")
                :format(r.kind, tostring(r.label):sub(1, 22), r.slot, r.content, r.padTop, r.padBot))
        end
    end













    DandersFramesDebugDB = DandersFramesDebugDB or {}
    DandersFramesDebugDB.gapcheck = DandersFramesDebugDB.gapcheck or {}






    if DandersFramesDebugDB.gapSession ~= GAP_SESSION then
        wipe(DandersFramesDebugDB.gapcheck)
        DandersFramesDebugDB.gapSession = GAP_SESSION
    end
    local dump = { when = date("%Y-%m-%d %H:%M:%S"), rows = {} }
    if page.GetEffectiveScale then dump.scale = page:GetEffectiveScale() end
    for i, r in ipairs(rows) do
        dump.rows[i] = {
            kind = r.kind, label = tostring(r.label):sub(1, 40),
            slot = r.slot, content = r.content,
            padTop = r.padTop, padBot = r.padBot,
            cTop = r.cTop, cBot = r.cBot,
            slotTop = r.slotTop, tight = r.tight, nextKind = r.nextKind,
        }
    end
    DandersFramesDebugDB.gapcheck[tostring(pageName)] = dump

    local nPages = 0
    for _ in pairs(DandersFramesDebugDB.gapcheck) do nPages = nPages + 1 end
    print(("  |cff00ff00saved|r %d rows to DandersFramesDebugDB.gapcheck[\"%s\"] -- %d page(s) captured. |cffffcc00Visit the pages you care about, then /reload to flush.|r")
        :format(#rows, tostring(pageName), nPages))
    print("  |cff808080Read: padBottom is the slack under a row -- the knob is GUI.RowHeight[kind], and slot - content IS that slack. A kind sorting to the top of the first list is over-spaced; one near zero is cramped. In the second list, 'varies' means the gap is not coming from RowHeight alone. Add 'all' for every row, 'clear' to wipe the saved capture.|r")
end
















function DF:GUIPerf(action)
    action = action and action:lower() or "report"



    if not (DF.DebugActive and DF:DebugActive("PERF")) then
        DF:Say("GUI hook perf", "PERF logging is off — enable it in the debug console or output goes nowhere", "WARN")
    end
    if action == "start" then
        GUI:PerfStart()
        DF:Say("GUI hook perf", "RECORDING", "GOOD")
        DF:Say("Drag a slider, then: " .. DF:CmdPath("guiperf") .. " stop")
    elseif action == "stop" then
        GUI:PerfStop()
        DF:Say("GUI hook perf", "STOPPED", "NEUTRAL")
        GUI:PerfReport()
    elseif action == "report" then
        GUI:PerfReport()
    else
        DF:Err("guiperf: expected start, stop or report.")
    end
end







local function PromptPresetName(message, default, acceptLabel, callback)
    GUI:PromptName({
        title       = L["Template Name"],
        message     = message,
        default     = default,
        acceptLabel = acceptLabel,
        onAccept    = callback,
    })
end

local function ConfirmDeletePreset(kind, name, onDone)
    DF:ShowPopupAlert({
        title   = L["Delete Template"],
        message = format(L["Delete template \"%s\"? Anything using it reverts to Default."], name),
        buttons = {
            {
                label = L["Delete"],
                onClick = function()
                    if DF.DeleteDesignerPreset then
                        DF:DeleteDesignerPreset(kind, name)
                        if onDone then onDone() end
                    end
                end,
            },
            { label = L["Cancel"] },
        },
    })
end




GUI._priv.PromptPresetName   = PromptPresetName
GUI._priv.ConfirmDeletePreset = ConfirmDeletePreset




GUI._priv.OUTLINE_FLAG_ORDER = { "NONE", "OUTLINE", "THICKOUTLINE", "MONOCHROME", "MONOCHROME, OUTLINE", "MONOCHROME, THICKOUTLINE" }








DF:RegisterDebugSlash("DFOVERRIDEDEBUG", "Force-show every override marker and reset button", true, "/dfoverridedebug")
SlashCmdList["DFOVERRIDEDEBUG"] = function()
    local S = GUI._state
    S.overrideDebugMode = not S.overrideDebugMode
    DF:Say("Override debug mode " .. (S.overrideDebugMode and "ENABLED" or "DISABLED"))
    GUI:RefreshAllOverrideIndicators()
end




function GUI.RefreshAllOverrideIndicators()
    return LibStub("DandersUI-1.0").RefreshAllOverrideIndicators(GUI)
end
