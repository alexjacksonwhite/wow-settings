












local DF = DandersFrames
local Profiler = DF.Profiler
local format = string.format
local max = math.max
local ipairs = ipairs

local CommaNumber   = Profiler.CommaNumber
local FormatMs      = Profiler.FormatMs
local FormatUs      = Profiler.FormatUs
local FormatBytes   = Profiler.FormatBytes
local FormatPeak    = Profiler.FormatPeak
local FormatElapsed = Profiler.FormatElapsed


local profilerFrame = nil
local dataRows = {}
local headerTexts = {}
local UpdateUI





local ROW_HEIGHT = 18
local MAX_ROWS = 30
local FRAME_WIDTH = 786
local CONTENT_LEFT = 10
local CONTENT_RIGHT = -10
local HEADER_Y = -66
local DATA_START_Y = -86


local COLUMNS = {
    { key = "name",  label = "Function",  width = 210, align = "LEFT" },
    { key = "calls", label = "Calls",     width = 54,  align = "RIGHT" },
    { key = "total", label = "Total ms",  width = 60,  align = "RIGHT" },



    { key = "selfMs", label = "Self ms",  width = 62,  align = "RIGHT" },
    { key = "avg",   label = "Avg us",    width = 52,  align = "RIGHT" },
    { key = "max",   label = "Max us",    width = 52,  align = "RIGHT" },
    { key = "peak",  label = "Peak/tk",   width = 52,  align = "RIGHT" },
    { key = "mem",   label = "Bytes",     width = 56,  align = "RIGHT" },
    { key = "pct",   label = "%",         width = 46,  align = "RIGHT" },
}

local CONTENT_WIDTH = 0
for _, col in ipairs(COLUMNS) do
    CONTENT_WIDTH = CONTENT_WIDTH + col.width + 4
end

local function UpdateColumnHeaders()
    for _, col in ipairs(COLUMNS) do
        local label = col.label
        if Profiler.sortColumn == col.key then
            label = label .. (Profiler.sortDesc and " v" or " ^")
        end
        if headerTexts[col.key] then
            headerTexts[col.key]:SetText(label)
        end
    end
end

local function CreateRow(parent, index)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("LEFT", parent, "LEFT", CONTENT_LEFT, 0)
    row:SetPoint("RIGHT", parent, "RIGHT", CONTENT_RIGHT, 0)


    row.bg = row:CreateTexture(nil, "BACKGROUND", nil, 0)
    row.bg:SetAllPoints()
    row.bg:SetColorTexture(index % 2 == 0 and 0.13 or 0.08, index % 2 == 0 and 0.13 or 0.08, index % 2 == 0 and 0.13 or 0.08, 1)


    row.pctBar = row:CreateTexture(nil, "BACKGROUND", nil, 1)
    row.pctBar:SetPoint("LEFT")
    row.pctBar:SetHeight(ROW_HEIGHT)
    row.pctBar:SetWidth(1)
    row.pctBar:Hide()


    row.cols = {}
    local xOffset = 2
    for _, col in ipairs(COLUMNS) do
        local fs = row:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
        fs:SetJustifyH(col.align)
        fs:SetPoint("LEFT", row, "LEFT", xOffset, 0)
        fs:SetWidth(col.width)
        row.cols[col.key] = fs
        xOffset = xOffset + col.width + 4
    end

    row:Hide()
    return row
end


UpdateUI = function()
    if not profilerFrame or not profilerFrame:IsShown() then return end

    local elapsed = Profiler:GetElapsedSeconds()
    local totalCalls = Profiler:GetTotalCalls()
    local grandTotal = Profiler:GetGrandTotalMs()


    if Profiler.active then
        profilerFrame.statusText:SetText(format(
            "|cff00ff00Recording|r  %s  |  %s calls  |  %sms CPU",
            FormatElapsed(elapsed), CommaNumber(totalCalls), FormatMs(grandTotal)
        ))
        profilerFrame.toggleBtn:SetText("Stop")
    else
        if totalCalls > 0 then
            local combatTag = Profiler.combatAuto and "  |  |cff00ff00Combat Armed|r" or ""
            profilerFrame.statusText:SetText(format(
                "|cffff4444Stopped|r  %s  |  %s calls  |  %sms CPU%s",
                FormatElapsed(elapsed), CommaNumber(totalCalls), FormatMs(grandTotal), combatTag
            ))
        else
            local combatTag = Profiler.combatAuto and "|cff00ff00Combat Armed|r  Waiting for combat..." or "|cff888888Ready|r  Press Start to begin profiling"
            profilerFrame.statusText:SetText(combatTag)
        end
        profilerFrame.toggleBtn:SetText("Start")
    end


    local results = Profiler:GetSortedResults()

    for i = 1, MAX_ROWS do
        local row = dataRows[i]
        if not row then break end

        local r = results[i]
        if r then

            local cr, cg, cb
            local barR, barG, barB
            if r.pct >= 25 then
                cr, cg, cb = 1, 0.5, 0.5
                barR, barG, barB = 0.5, 0.15, 0.15
            elseif r.pct >= 10 then
                cr, cg, cb = 1, 1, 0.6
                barR, barG, barB = 0.4, 0.4, 0.1
            else
                cr, cg, cb = 0.7, 0.9, 0.7
                barR, barG, barB = 0.15, 0.35, 0.15
            end


            local barWidth = max(1, (CONTENT_WIDTH - 4) * (r.pct / 100))
            row.pctBar:SetWidth(barWidth)
            row.pctBar:SetColorTexture(barR, barG, barB, 0.35)
            row.pctBar:Show()

            row.cols.name:SetText(r.name)
            row.cols.name:SetTextColor(cr, cg, cb)

            row.cols.calls:SetText(CommaNumber(r.calls))
            row.cols.calls:SetTextColor(0.8, 0.8, 0.8)

            row.cols.total:SetText(FormatMs(r.total))
            row.cols.total:SetTextColor(0.8, 0.8, 0.8)


            row.cols.selfMs:SetText(FormatMs(r.selfMs or 0))
            row.cols.selfMs:SetTextColor(0.95, 0.95, 0.8)

            row.cols.avg:SetText(FormatUs(r.avg))
            row.cols.avg:SetTextColor(0.7, 0.7, 0.7)

            row.cols.max:SetText(FormatUs(r.max))
            row.cols.max:SetTextColor(0.7, 0.7, 0.7)

            row.cols.peak:SetText(FormatPeak(r.peak))


            if r.peak >= 20 then
                row.cols.peak:SetTextColor(1, 0.85, 0.4)
            else
                row.cols.peak:SetTextColor(0.7, 0.7, 0.7)
            end

            row.cols.mem:SetText(FormatBytes(r.mem))

            if r.mem >= 1024 then
                row.cols.mem:SetTextColor(1, 0.5, 0.5)
            elseif r.mem >= 256 then
                row.cols.mem:SetTextColor(1, 0.85, 0.4)
            else
                row.cols.mem:SetTextColor(0.7, 0.7, 0.7)
            end

            row.cols.pct:SetText(format("%.1f%%", r.pct))
            row.cols.pct:SetTextColor(cr, cg, cb)

            row:Show()
        else
            row:Hide()
        end
    end


    if profilerFrame.combatBtn then
        if Profiler.combatAuto then
            profilerFrame.combatBtn:SetText("|cff00ff00Combat|r")
        else
            profilerFrame.combatBtn:SetText("Combat")
        end
    end


    if profilerFrame.splitBtn then
        if Profiler.splitByFrame then
            profilerFrame.splitBtn:SetText("|cff00ff00Split|r")
        else
            profilerFrame.splitBtn:SetText("Split")
        end
    end


    if profilerFrame.viewBtn then
        if Profiler.viewMode == "events" then
            profilerFrame.viewBtn:SetText("|cff00ff00Events|r")
        elseif Profiler.viewMode == "updates" then
            profilerFrame.viewBtn:SetText("|cff00ff00OnUpdate|r")
        else
            profilerFrame.viewBtn:SetText("Functions")
        end
    end
end
Profiler.UpdateUI = UpdateUI


function Profiler:CreateUI()
    if profilerFrame then
        profilerFrame:Show()
        return
    end






    if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then
        return
    end


    local f = CreateFrame("Frame", "DFProfilerFrame", UIParent, "BackdropTemplate")






    f:SetSize(FRAME_WIDTH, DATA_START_Y * -1 + MAX_ROWS * ROW_HEIGHT + 80)
    f:SetPoint("CENTER", 0, 50)



    DF.GUI:CreatePanelBackdrop(f)
    f:SetFrameStrata("HIGH")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    profilerFrame = f
    Profiler.frame = f



    local title = f:CreateFontString(nil, "OVERLAY", "DFFontNormalLarge")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("Profiler")
    do
        local tc = DF.GUI.GetThemeColor and DF.GUI.GetThemeColor()
        if tc then title:SetTextColor(tc.r, tc.g, tc.b) end
    end



    local closeBtn = DF.GUI:CreateCloseButton(f, {
        onClick = function() f:Hide() end,
        tooltip = "Close",
    })
    closeBtn:SetPoint("TOPRIGHT", -6, -6)


    f.statusText = f:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    f.statusText:SetPoint("TOPLEFT", 12, -32)
    f.statusText:SetJustifyH("LEFT")
    f.statusText:SetText("|cff888888Ready|r  Press Start to begin profiling")


    local btnY = -46
    local btnH = 20
    local btnW = 68

    f.toggleBtn = CreateFrame("Button", nil, f, "BackdropTemplate")
    DF.GUI:StyleButton(f.toggleBtn, { width = btnW, height = btnH, text = "Start" })
    f.toggleBtn:SetPoint("TOPLEFT", 10, btnY)
    f.toggleBtn:SetScript("OnClick", function()
        Profiler:Toggle()
        UpdateUI()
        UpdateColumnHeaders()
    end)

    local resetBtn = CreateFrame("Button", nil, f, "BackdropTemplate")
    DF.GUI:StyleButton(resetBtn, { width = btnW, height = btnH, text = "Reset" })
    resetBtn:SetPoint("LEFT", f.toggleBtn, "RIGHT", 4, 0)
    resetBtn:SetScript("OnClick", function()
        Profiler:Reset()
        UpdateUI()
    end)

    local printBtn = CreateFrame("Button", nil, f, "BackdropTemplate")
    DF.GUI:StyleButton(printBtn, { width = 88, height = btnH, text = "Print to Chat" })
    printBtn:SetPoint("LEFT", resetBtn, "RIGHT", 4, 0)
    printBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    printBtn:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            Profiler:PrintSummary()
        else
            Profiler:PrintResults()
        end
    end)
    printBtn:SetScript("OnEnter", function(self)
        DF.GUI:ShowTooltip(self, {
            title = "Print to Chat",
            lines = {
                "Left-click: dump the current view (functions/events/onupdate)",
                "Right-click: print Top 5 across all categories (summary)",
            },
        })
    end)
    printBtn:SetScript("OnLeave", function() DF.GUI:HideTooltip() end)


    local durationInput = CreateFrame("EditBox", nil, f, "BackdropTemplate")
    durationInput:SetSize(36, btnH)
    durationInput:SetPoint("LEFT", printBtn, "RIGHT", 12, 0)
    DF.GUI:CreateElementBackdrop(durationInput, {
        bgColor     = { 0.1, 0.1, 0.1, 1 },
        borderColor = { 0.4, 0.4, 0.4, 1 },
    })
    durationInput:SetFontObject(DFFontHighlightSmall)
    durationInput:SetJustifyH("CENTER")
    durationInput:SetAutoFocus(false)
    durationInput:SetNumeric(true)
    durationInput:SetMaxLetters(4)
    durationInput:SetText("30")

    durationInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    durationInput:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        local dur = tonumber(self:GetText()) or 30
        if dur < 1 then dur = 1 end
        Profiler:QuickProfile(dur)
        UpdateUI()
        UpdateColumnHeaders()
    end)


    local runBtn = CreateFrame("Button", nil, f, "BackdropTemplate")
    DF.GUI:StyleButton(runBtn, { width = 48, height = btnH, text = "s Run" })
    runBtn:SetPoint("LEFT", durationInput, "RIGHT", 2, 0)
    runBtn:SetScript("OnClick", function()
        durationInput:ClearFocus()
        local dur = tonumber(durationInput:GetText()) or 30
        if dur < 1 then dur = 1 end
        Profiler:QuickProfile(dur)
        UpdateUI()
        UpdateColumnHeaders()
    end)


    f.combatBtn = CreateFrame("Button", nil, f, "BackdropTemplate")


    DF.GUI:StyleButton(f.combatBtn, { width = 78, height = btnH, text = "" })
    f.combatBtn:SetPoint("LEFT", runBtn, "RIGHT", 8, 0)
    local function UpdateCombatBtnText()
        if Profiler.combatAuto then
            f.combatBtn:SetText("|cff00ff00Combat|r")
        else
            f.combatBtn:SetText("Combat")
        end
    end
    f.combatBtn:SetScript("OnClick", function()
        Profiler:SetCombatAuto(not Profiler.combatAuto)
        UpdateCombatBtnText()
        UpdateUI()
    end)
    f.combatBtn:SetScript("OnEnter", function(self)
        DF.GUI:ShowTooltip(self, {
            title = "Combat Auto-Profile",
            lines = { Profiler.combatAuto
                and { text = "ON: Profiling starts on combat, stops + prints on combat end.",
                      color = { 0, 1, 0 } }
                or  "OFF: Click to enable automatic combat profiling." },
        })
    end)
    f.combatBtn:SetScript("OnLeave", function() DF.GUI:HideTooltip() end)
    UpdateCombatBtnText()


    f.viewBtn = CreateFrame("Button", nil, f, "BackdropTemplate")


    DF.GUI:StyleButton(f.viewBtn, { width = 82, height = btnH, text = "" })
    f.viewBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -84, btnY)
    local VIEW_LABELS = {
        functions = "Functions",
        events    = "|cff00ff00Events|r",
        updates   = "|cff00ff00OnUpdate|r",
    }
    local VIEW_NEXT = {
        functions = "events",
        events    = "updates",
        updates   = "functions",
    }
    local function UpdateViewBtnText()
        f.viewBtn:SetText(VIEW_LABELS[Profiler.viewMode] or "Functions")
    end
    f.viewBtn:SetScript("OnClick", function()
        Profiler.viewMode = VIEW_NEXT[Profiler.viewMode] or "functions"
        UpdateViewBtnText()
        UpdateUI()
        UpdateColumnHeaders()
    end)
    f.viewBtn:SetScript("OnEnter", function(self)
        DF.GUI:ShowTooltip(self, {
            title = "View Mode",
            lines = {
                "Click to cycle: Functions → Events → OnUpdate.",
                "Functions: time per DF method",
                "Events: time per WoW event (UNIT_AURA, etc.)",
                "OnUpdate: time per OnUpdate handler (every-frame ticks)",
            },
        })
    end)
    f.viewBtn:SetScript("OnLeave", function() DF.GUI:HideTooltip() end)
    UpdateViewBtnText()


    f.splitBtn = CreateFrame("Button", nil, f, "BackdropTemplate")


    DF.GUI:StyleButton(f.splitBtn, { width = 50, height = btnH, text = "" })
    f.splitBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -28, btnY)
    local function UpdateSplitBtnText()
        if Profiler.splitByFrame then
            f.splitBtn:SetText("|cff00ff00Split|r")
        else
            f.splitBtn:SetText("Split")
        end
    end
    f.splitBtn:SetScript("OnClick", function()
        Profiler.splitByFrame = not Profiler.splitByFrame
        UpdateSplitBtnText()
        UpdateUI()
    end)
    f.splitBtn:SetScript("OnEnter", function(self)
        DF.GUI:ShowTooltip(self, {
            title = "Split by Frame Type",
            lines = { Profiler.splitByFrame
                and { text = "ON: Showing per-type breakdown (Party, Raid, HL-Party, HL-Raid).",
                      color = { 0, 1, 0 } }
                or  "OFF: Click to split results by frame type." },
        })
    end)
    f.splitBtn:SetScript("OnLeave", function() DF.GUI:HideTooltip() end)
    UpdateSplitBtnText()




















    local UpdateHookBanner











    local hookBanner = DF.GUI:CreateInfoBanner(f, { dismissKey = "profiler_hooks", notice = true, tone = "caution" })
    hookBanner:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 10, 6)
    hookBanner:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 6)
    f.hookBanner = hookBanner

    local hookCheckbox = CreateFrame("CheckButton", nil, hookBanner, "BackdropTemplate")
    hookCheckbox:SetPoint("RIGHT", -6, 0)
    DF.GUI:StyleCheckButton(hookCheckbox)
    hookCheckbox:SetChecked(self.onUpdateHookEnabled)
    hookCheckbox:SetScript("OnClick", function(cb)
        if not DandersFramesDB_v2 then DandersFramesDB_v2 = {} end
        local newState = cb:GetChecked()
        DandersFramesDB_v2.profilerOnUpdateHook = newState
        if newState == self.onUpdateHookEnabled then

            UpdateHookBanner()
        else
            hookBanner:SetTone("caution")
            hookBanner:SetText(newState
                and "OnUpdate tracking will be ON after /rl."
                or  "OnUpdate tracking will be OFF after /rl.")
        end
    end)
    hookCheckbox:SetScript("OnEnter", function(cb)
        DF.GUI:ShowTooltip(cb, {
            title = "Track OnUpdate handlers",
            lines = {
                "Hooks SetScript so the profiler can see every OnUpdate a DF frame installs. This is the data source for the OnUpdate tab — with it off, that tab is empty.",
                "Applies at load only, so a /rl is required either way.",
            },
        })
    end)
    hookCheckbox:SetScript("OnLeave", function() DF.GUI:HideTooltip() end)

    local hookLabel = hookBanner:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    hookLabel:SetPoint("RIGHT", hookCheckbox, "LEFT", -2, 0)
    hookLabel:SetText("Track OnUpdate")




    hookBanner.body:ClearAllPoints()
    hookBanner.body:SetPoint("TOPLEFT", hookBanner.icon, "TOPRIGHT", 8, -5)
    hookBanner.body:SetPoint("RIGHT", hookLabel, "LEFT", -10, 0)



    function UpdateHookBanner()
        if self.onUpdateHookEnabled then
            hookBanner:SetTone("info")
            hookBanner:SetText("OnUpdate tracking is on.")
        else
            hookBanner:SetTone("caution")
            hookBanner:SetText("OnUpdate tracking is off — the OnUpdate tab will be empty.")
        end
        hookCheckbox:SetChecked(DandersFramesDB_v2 and DandersFramesDB_v2.profilerOnUpdateHook or false)
        hookBanner:Show()
    end
    UpdateHookBanner()


    local xOffset = CONTENT_LEFT + 2
    for _, col in ipairs(COLUMNS) do
        local hdr = CreateFrame("Button", nil, f)
        hdr:SetHeight(18)
        hdr:SetPoint("TOPLEFT", f, "TOPLEFT", xOffset, HEADER_Y)
        hdr:SetWidth(col.width)

        local text = hdr:CreateFontString(nil, "OVERLAY", "DFFontNormalSmall")
        text:SetAllPoints()
        text:SetJustifyH(col.align)
        text:SetTextColor(0.5, 0.75, 1.0)

        local label = col.label
        if Profiler.sortColumn == col.key then
            label = label .. (Profiler.sortDesc and " v" or " ^")
        end
        text:SetText(label)
        headerTexts[col.key] = text


        local colKey = col.key
        hdr:SetScript("OnClick", function()
            if Profiler.sortColumn == colKey then
                Profiler.sortDesc = not Profiler.sortDesc
            else
                Profiler.sortColumn = colKey
                Profiler.sortDesc = true
            end
            UpdateColumnHeaders()
            UpdateUI()
        end)
        hdr:SetScript("OnEnter", function() text:SetTextColor(0.8, 1.0, 1.0) end)
        hdr:SetScript("OnLeave", function() text:SetTextColor(0.5, 0.75, 1.0) end)

        xOffset = xOffset + col.width + 4
    end


    local divider = f:CreateTexture(nil, "ARTWORK")
    divider:SetColorTexture(0.3, 0.3, 0.3, 0.6)
    divider:SetHeight(1)
    divider:SetPoint("TOPLEFT", f, "TOPLEFT", CONTENT_LEFT, HEADER_Y - 18)
    divider:SetPoint("TOPRIGHT", f, "TOPRIGHT", CONTENT_RIGHT, HEADER_Y - 18)


    for i = 1, MAX_ROWS do
        local row = CreateRow(f, i)
        row:SetPoint("TOP", f, "TOP", 0, DATA_START_Y - (i - 1) * ROW_HEIGHT)
        dataRows[i] = row
    end




    local infoLabel = f:CreateFontString(nil, "OVERLAY", "DFFontHighlightSmall")
    infoLabel:SetPoint("BOTTOMLEFT", f.hookBanner, "TOPLEFT", 2, 6)
    infoLabel:SetTextColor(0.4, 0.4, 0.4)
    infoLabel:SetJustifyH("LEFT")


    infoLabel:SetText(
        "Total = inclusive (counts nested profiled calls)  |  Self = excludes them — this is what % ranks, and % sums to 100\n" ..
        "Peak/tk = max calls in one frame  |  Bytes = avg alloc per call  |  wrapper overhead subtracted; a row cheaper than it reads 0.00, not below zero")


    f.elapsed = 0
    f:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = self.elapsed + elapsed
        if self.elapsed < 0.5 then return end
        self.elapsed = 0
        UpdateUI()
    end)

    UpdateUI()
end

function Profiler:ToggleUI()
    if profilerFrame and profilerFrame:IsShown() then
        profilerFrame:Hide()
    else
        self:CreateUI()
    end
end
